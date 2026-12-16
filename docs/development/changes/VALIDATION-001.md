# VALIDATION-001 Replay and exercise the V1 development candidate

Recorded 16 December 2026. Replaying the 24 downstream patches on the pristine Portage base produced the exact tested Git tree for KAT 25f66479350c9d86cd1ff57e18f3316b26d2997c. The staged registry, compiler and memory recovery, source and binary selection, completions and package-specific USE checks passed. [Patch replay](evidence/kat-patch-replay/replay.log)

The tracked KAT live image booted under UEFI with QEMU's EPYC-v3 CPU model. The first-boot wizard applied its settings, and Portage reported Kitty's r101 package from the live database. [EPYC serial output](evidence/kitty-iso-epyc/serial.log)

The installed KAT adapter queried the public AUR endpoint for paru in a disposable stage and returned the live metadata while retaining the normal unresolved package status. The network-enabled run succeeded after the default sandbox could not resolve the endpoint. [Native AUR output](evidence/kitty-live-providers/native.log)

The checksums passed for the exact numerical kernel packages, the native Portage distfile and media payload, and the development ISO. [Kernel](evidence/kitty-release-integrity/kernel.log) · [Portage](evidence/kitty-release-integrity/portage.log) · [ISO](evidence/kitty-release-integrity/iso.log)

Zsh 5.9.2 was built from the Gentoo Manifest-pinned source. It loaded the installed completion and produced the expected KAT dashboard flag. [Zsh runtime output](evidence/kat-zsh-completions/transaction.log)
