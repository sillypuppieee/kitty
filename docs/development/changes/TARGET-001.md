# Persistent ext4 target and previous-kernel rescue

On 19 December 2026, an unprivileged user namespace assembled the signed OpenRC stage and the verified stage 005 package overlay into a private 3 GiB ext4 disk. Both kernel and module archives passed checksum verification. OVMF booted a separate read-only FAT boot disk with GRUB. No live ISO, host disk, writable firmware or network was attached.

- [First boot](evidence/kitty-target/FIRST.log) reached SysV init and OpenRC on the writable ext4 root. The wizard created its receipt. The installed system verifier and Git ran successfully.
- [Second boot](evidence/kitty-target/PERSISTED.log) read back manual recovery and verified make.conf, world and the first-boot receipt byte for byte. It selected the previous kernel for the next boot.
- [Rescue](evidence/kitty-target/FALLBACK.log) ran 7.3.8-kitty.1, mounted the same root and ran its Bash, Git, OpenRC and checksum tools. The boot flag was cleared. The [offline filesystem check](evidence/kitty-target/final-fsck.log) passed after journal replay. [Disk hashes](evidence/kitty-target/disk.sha256)

## Problems found

The [early GRUB parser](evidence/kitty-target/grub-early.log) rejected menu syntax. The normal parser now loads a memory disk. The original test [expected a nonempty receipt](evidence/kitty-target/empty-receipt.log) but the wizard intentionally touches a zero-byte marker. [Journal replay](evidence/kitty-target/journal-replay.log) reverted the first offline fixture correction. Replaying the journal before the correction resolved it. The [previous minimal kernel](evidence/kitty-target/no-script-loader.log) lacks CONFIG_BINFMT_SCRIPT. Its separate compiled init now runs rescue checks against the real disk. This validates previous-kernel rescue only. The two ordinary boots used 7.3.8.

The VM reported missing wireless regulatory data, a clock-setting error and a missing early /run mount. OpenRC mounted /run. This disk is a test fixture with automatic acceptance commands, separate boot media and the stage 005 tools. It is unsuitable for installation on a physical machine. It does not validate a physical EFI entry, a full normal boot of the previous kernel or the user's current Gentoo configuration.

## Replay

Run `scripts/testing/kitty-target target-NNN` with an unused numeric suffix after checking storage. The original run used target-001. The final rescue test used `scripts/testing/kitty-target target-001 --fallback` after the second boot. The staged images and test logs are under `build/installer/target-001/`. Preserve this disk and the original signed inputs.
