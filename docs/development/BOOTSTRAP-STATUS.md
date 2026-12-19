# Kitty bootstrap status

The current amd64 development image contains the signed Gentoo OpenRC base, the Kitty 7.3.8 kernel, matching kernel modules on the media, and the native KAT package tracked by Portage. It booted under QEMU UEFI and ran the first-boot configuration wizard. [Boot and package integrity evidence](changes/ISO-006.md)

Gentoo migration and recovery have a separate disposable root test. Stock Portage installed Kitty's current native package. An independent snapshot utility archived the failed KAT installation, and an independent engine restored the original Portage package without changing make.conf. [Migration evidence](changes/MIGRATION-005.md)

The live image runs from RAM. Users can attach or bootstrap repositories after boot. The full [V1 development checkpoint](V1-CHECKPOINT.md) tracks remaining physical hardware and live provider validation.
