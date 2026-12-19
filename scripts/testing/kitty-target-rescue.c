// SPDX-License-Identifier: GPL-2.0-only
// The earlier VM kernel has ELF support but no script loader.
#include <stdio.h>
#include <stdlib.h>
#include <sys/mount.h>
#include <sys/reboot.h>
#include <sys/wait.h>
#include <unistd.h>

static void stop(const char *reason) {
    perror(reason);
    sync();
    reboot(RB_AUTOBOOT);
    _exit(1);
}

int main(void) {
    if (getpid() != 1) return 1;
    if (mount("devtmpfs", "/dev", "devtmpfs", 0, NULL)) stop("devtmpfs");
    for (int n = 0; n < 30 && access("/dev/vdb", F_OK); n++) sleep(1);
    if (mount("/dev/vdb", "/newroot", "ext4", 0, NULL)) stop("target root");
    if (access("/newroot/etc/kitty-test-target", F_OK)) stop("guest identity");
    if (mount("/dev", "/newroot/dev", NULL, MS_MOVE, NULL)) stop("move dev");
    if (chdir("/newroot") || chroot(".") || chdir("/")) stop("chroot");
    if (mount("proc", "/proc", "proc", 0, NULL)) stop("proc");
    if (mount("sysfs", "/sys", "sysfs", 0, NULL)) stop("sysfs");
    pid_t child = fork();
    if (child == 0) {
        setenv("PATH", "/usr/bin:/bin", 1);
        execl("/usr/bin/bash", "bash", "--noprofile", "--norc", "-exc",
              "test \"$(uname -r)\" = 7.3.8-kitty.1\n"
              "test -d /lib/modules/$(uname -r)\n"
              "test -f /boot/test-fallback\n"
              "sha256sum --strict -c /boot/state.sha256\n"
              "grep -Fx \"ID='kitty'\" /usr/lib/os-release\n"
              "git --version\n"
              "openrc --version\n"
              "unlink /boot/test-fallback\n", (char *)NULL);
        _exit(127);
    }
    int status;
    if (child < 0 || waitpid(child, &status, 0) != child || status) stop("rescue commands");
    sync();
    puts("KITTY_TARGET_FALLBACK");
    fflush(stdout);
    reboot(RB_AUTOBOOT);
    return 1;
}
