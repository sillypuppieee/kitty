# Kitty V1 development checkpoint

Updated 19 December 2026. `kitty-development-amd64-v1-stage-005.iso` passed QEMU UEFI boot, first-boot preferences and installed system verification. [Boot evidence and screenshot](changes/ISO-006.md) · [Acceptance matrix](FEATURE-MATRIX.md) · [Next steps](MASTER-NEXT-STEPS.md)

| V1 area | Evidence | Remaining work |
| --- | --- | --- |
| KAT and Portage compatibility | KAT r103 shares its engine with emerge. Installed kitty-migrate 1.0_pre4 restored stock Portage, baselayout and OpenRC after a controlled failure. The new kernel and pre-existing boot files survived. [Migration](changes/MIGRATION-005.md) | Test the migration on a representative machine clone. |
| Package policy, timing and recovery | Compatible binary selection, approved policy and temporary recovery passed staged tests. Five actual zlib source builds validated the local timing library. [Feature matrix](PACKAGE-MANAGER-FEATURES.md) | The live AUR adapter passed. Gather comparable measurements from more machines and broaden provider coverage. |
| Kitty Source and native tweaks | Prepared workspaces, explicit tests, ordered changes, conflict rejection, rebase and package recovery passed stage checks. [Format and workflow](KAT-FORMAT.md) | GNU which passed an update and stock restoration. Expand scoped build-system settings. |
| System and source comparisons | Versioned inventory and Git and tweak comparisons passed. [Kitty Diff](changes/DIFF-001.md) | The baseline now also tracks kernel releases, installed package build settings and registered tweaks. |
| Recovery | The migration saved the failing KAT package and restored stock Portage. [Recovery evidence](changes/MIGRATION-002.md) | Loopback HTTPS recovery restored Git. Public endpoint availability remains untested. |
| First boot, minimal base and branding | Stage 005 verified package-owned KAT, OpenRC, baselayout, Kitty tools and Git, plus four native world selections. [UEFI run](changes/ISO-006.md) · [Offline transactions on stages 004 and 005](LIVE-REPOSITORY.md) | The companion must be mounted for offline package resolution. [Persistent VM boot and rescue passed](changes/TARGET-001.md). |
| ThinkPad kernel | Release 7.3.8, compiled modules, EFI and NVMe VM checks, and exact bundle integrity passed. The source ebuild prepared modules with the numerical release. The native binary package installed and reinstalled the exact release, retained the previous boot image and booted its deployed image under UEFI. Optional external module compilation passed with matching libraries. [ThinkPad tests](changes/THINKPAD-TESTS.md) · [Source ebuild](changes/KERNEL-PKG-001.md) · [Native kernel](changes/KERNEL-PKG-002.md) | [Source compile, staged installation and script init passed](changes/KERNEL-PKG-003.md). Validate the physical initramfs, Wi-Fi, Bluetooth, suspend, brightness, HDMI audio, Vulkan and gaming, DSLR and USB, and memory pressure. |
| Release and evidence | Local checksums, machine-readable change records, raw terminal output, screenshots and downstream patches are available. | Complete remaining acceptance tests before assigning a production tag. |

## Active acceptance runs · 19 December 2026

| Milestone | Implementation | Validation and next action |
| --- | --- | --- |
| Persistent target | Separate FAT boot disk, ext4 root, target initramfs and previous-kernel rescue. | [Two normal boots, persistent preferences, compiled rescue init and offline filesystem check passed](changes/TARGET-001.md). GRUB parser, empty receipt, journal and missing script loader failures are recorded there. Physical boot remains open. |
| Source kernel | `KITTY_FULL_KERNEL=1 scripts/testing/kitty-kernel-ebuild ebuild-005` adds full signed unpack, compile and staged install. | [Compiled and staged 164 modules after correcting debug IUSE and a fixture conflict](changes/KERNEL-PKG-003.md). Both kernels ran Bash as PID 1. The old rescue image still requires compiled init. Run `tools/kitty-clean --dry-run` before further builds. A fresh end-to-end source package run requires 21 GiB free. |
| Application updates | `scripts/testing/kitty-which-update` tests GNU which 2.23 to 2.26. | [Passed in a disposable root](changes/evidence/kitty-which/run-3.log). The first fixture path was wrong, then versioned directories broke rebase. The fix uses a temporary Git index. Stale changes were rejected, 2.26 ran modified and stock 2.23 was restored. Included in the tested 1.0_pre5 migration bundle. |
| Remote recovery | [Pinned HTTPS fetch](RECOVERY-HTTPS.md) and local GPKG restore. | [Loopback TLS and Git restoration passed](changes/evidence/kitty-remote/verified.log). The first run lacked socket access, then Portage required an index. A verified package scan fixed that. Bad pin, size, corruption and offline tests passed. Included in the tested 1.0_pre5 migration bundle. |
| Physical devices | No host changes authorised. | Physical ThinkPad validation remains blocked in the VM environment. |

### Single-file Gentoo transition · verified in a disposable root

The [one-file script](GENTOO-MIGRATION.md) installed KAT r103, baselayout, OpenRC and tools 1.0_pre5. The [final test](changes/evidence/kitty-onefile/final.log) broke KAT and restored stock userspace with the same script. The five configuration hashes matched. Keep the [receipt](changes/evidence/kitty-onefile/kitty-migrate.sh.sha256) and original script. No host migration was performed. Next test on a disposable clone matching the intended machine before an in-place switch.

### Next action after the stage 005 transaction

[UEFI and the offline KAT transaction passed](changes/evidence/kitty-stage005-repository/uefi.log). [Stage 004 cleanup](changes/STORAGE-005.md) recovered 712,639,162 bytes. The subsequent audit reported 4.49 GiB free and zero eligible bytes. Keep new builds paused under the 5 GiB threshold. The next migration test is to run `bash releases/migration/kitty-migrate.sh --plan` as administrator **inside a disposable clone of the intended system** and compare its proposed package changes with the saved package inventory. No matching clone has been supplied. A clean full kernel build needs 21 GiB free. Physical tests, additional provider and timing comparisons and the production release audit remain open.
