// SPDX-License-Identifier: GPL-2.0-only
#include <fcntl.h>
#include <linux/reboot.h>
#include <linux/sched.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/mman.h>
#include <sys/mount.h>
#include <sys/prctl.h>
#include <sys/reboot.h>
#include <sys/stat.h>
#include <sys/syscall.h>
#include <sys/utsname.h>
#include <sys/wait.h>
#include <unistd.h>

static void require(int condition, const char *check)
{
	if (condition)
		return;
	perror(check);
	fprintf(stderr, "KITTY_TEST_FAIL %s\n", check);
	sync();
	reboot(LINUX_REBOOT_CMD_POWER_OFF);
	for (;;)
		pause();
}

int main(void)
{
	struct utsname info;
	struct stat device;
	char release[128];
	unsigned long memory = 0;
	char line[160];
	const size_t size = 4 * 1024 * 1024;
	volatile unsigned char *pages;
	FILE *expected;
	FILE *meminfo;
	int module;
	int storage;
	char disk_marker[32];

	setbuf(stdout, NULL);
	require(mount("proc", "/proc", "proc", 0, NULL) == 0, "proc");
	require(mount("sysfs", "/sys", "sysfs", 0, NULL) == 0, "sysfs");
	require(mount("devtmpfs", "/dev", "devtmpfs", 0, NULL) == 0, "devtmpfs");
	require(mount("tmpfs", "/tmp", "tmpfs", 0, NULL) == 0, "tmpfs");
	expected = fopen("/expected-release", "r");
	require(expected && fscanf(expected, "%127s", release) == 1, "expected release");
	fclose(expected);
	require(uname(&info) == 0 && strcmp(info.release, release) == 0, "uname release");
	require(strcmp(info.sysname, "Linux") == 0, "Linux UTS compatibility");
	if (access("/identity-test", F_OK) == 0) {
		unsigned int major, minor, patch;
		char extra;
		int name_ok = 0, id_ok = 0, pretty_ok = 0;

		require(sscanf(info.release, "%u.%u.%u%c", &major, &minor, &patch, &extra) == 3,
			"numerical-only release");
		expected = fopen("/etc/os-release", "r");
		require(expected != NULL, "os-release");
		while (fgets(line, sizeof(line), expected)) {
			name_ok |= strcmp(line, "NAME=Kitty\n") == 0;
			id_ok |= strcmp(line, "ID=kitty\n") == 0;
			pretty_ok |= strcmp(line, "PRETTY_NAME=Kitty\n") == 0;
		}
		fclose(expected);
		require(name_ok && id_ok && pretty_ok, "Kitty distro identity");
		expected = fopen("/expected-hostname", "r");
		require(expected && fgets(line, sizeof(line), expected), "expected fallback hostname");
		fclose(expected);
		line[strcspn(line, "\n")] = '\0';
		require(strcmp(info.nodename, line) == 0, "fallback hostname");
		printf("KITTY_EARLY_HOSTNAME %s\n", info.nodename);
		printf("KITTY_IDENTITY_OK Kitty %s %s\n", info.sysname, info.release);
	}
	pages = mmap(NULL, size, PROT_READ | PROT_WRITE, MAP_PRIVATE | MAP_ANONYMOUS, -1, 0);
	require(pages != MAP_FAILED, "mmap");
	for (size_t offset = 0; offset < size; offset += 4096)
		pages[offset] = (unsigned char)(offset / 4096);
	for (size_t offset = 0; offset < size; offset += 4096)
		require(pages[offset] == (unsigned char)(offset / 4096), "page contents");
	munmap((void *)pages, size);
	meminfo = fopen("/proc/meminfo", "r");
	require(meminfo != NULL, "meminfo");
	while (fgets(line, sizeof(line), meminfo))
		if (sscanf(line, "MemAvailable: %lu kB", &memory) == 1)
			break;
	fclose(meminfo);
	printf("KITTY_MEMAVAILABLE_KIB %lu\n", memory);
	const int virtio = access("/virtio-test", F_OK) == 0;
	const int nvme = access("/nvme-test", F_OK) == 0;
	if (nvme) {
		int status;
		pid_t child;

		require(access("/sys/firmware/efi", F_OK) == 0, "EFI boot");
		require(access("/proc/pressure/memory", R_OK) == 0, "memory PSI");
		require(access("/sys/module/zswap/parameters/enabled", R_OK) == 0, "zswap");
		require(access("/sys/class/zram-control/hot_add", R_OK) == 0, "zram");
		require(access("/dev/uinput", F_OK) == 0, "uinput");
		child = fork();
		require(child >= 0, "fork i386 test");
		if (child == 0) {
			execl("/i386-test", "i386-test", (char *)NULL);
			_exit(127);
		}
		require(waitpid(child, &status, 0) == child &&
			WIFEXITED(status) && WEXITSTATUS(status) == 0, "32-bit x86 execution");
		require(prctl(PR_GET_SECCOMP, 0, 0, 0, 0) >= 0, "seccomp");
		child = fork();
		require(child >= 0, "fork user namespace test");
		if (child == 0) {
			if (setgid(65534) || setuid(65534) ||
			    syscall(SYS_unshare, CLONE_NEWUSER) != 0) {
				perror("unprivileged user namespace");
				_exit(1);
			}
			_exit(0);
		}
		require(waitpid(child, &status, 0) == child &&
			WIFEXITED(status) && WEXITSTATUS(status) == 0, "unprivileged user namespace");
		puts("KITTY_THINKPAD_FEATURES_OK efi psi zram zswap uinput i386 seccomp userns");
	}
	if (virtio || nvme) {
		const char *disk = nvme ? "/dev/nvme0n1" : "/dev/vda";
		require(stat(disk, &device) == 0 && S_ISBLK(device.st_mode), "guest block device");
		require(mount(disk, "/mnt", "ext4", MS_RDONLY, NULL) == 0, "mount guest ext4");
		storage = open("/mnt/marker", O_RDONLY);
		const char marker[] = "KITTY_VIRTIO_DISK";
		require(storage >= 0 && read(storage, disk_marker, sizeof(disk_marker)) == sizeof(marker) - 1,
			"read guest ext4 fixture");
		require(memcmp(disk_marker, marker, sizeof(marker) - 1) == 0, "guest ext4 contents");
		close(storage);
		require(umount("/mnt") == 0, "unmount guest ext4");
	}
	if (virtio) {
		require(access("/sys/class/net/eth0", F_OK) == 0, "VirtIO network interface");
		require(access("/sys/fs/ext4", F_OK) == 0, "ext4");
		module = open("/dummy.ko", O_RDONLY);
		require(module >= 0 && syscall(SYS_finit_module, module, "", 0) == 0, "load dummy");
		close(module);
		require(access("/sys/module/dummy", F_OK) == 0, "dummy module");
	}
	if (access("/capture-test", F_OK) == 0) {
		int display = open("/dev/tty0", O_WRONLY);

		require(display >= 0, "VGA console");
		dprintf(display, "\nKitty kernel %s\n", info.release);
		dprintf(display, "EFI and NVMe/ext4 boot checks passed.\n");
		dprintf(display, "32-bit x86, uinput, zram, zswap and memory PSI available.\n");
		dprintf(display, "Seccomp and an unprivileged user namespace passed.\n");
		dprintf(display, "KITTY_TEST_OK %s\n", info.release);
		close(display);
		printf("KITTY_TEST_OK %s\n", info.release);
		sleep(5);
	} else {
		printf("KITTY_TEST_OK %s\n", info.release);
	}
	sync();
	reboot(LINUX_REBOOT_CMD_POWER_OFF);
	require(0, "poweroff");
}
