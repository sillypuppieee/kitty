# Kitty V1 acceptance matrix

The status applies only to the environment named here. [Detailed package manager results](PACKAGE-MANAGER-FEATURES.md) · [Current checkpoint](V1-CHECKPOINT.md)

| Feature | Status | Evidence or remaining test |
| --- | --- | --- |
| KAT v1.01.0-dev | Disposable guest only | [Reviewed recipes and remaining gates](KAT-V1.01.0.md) |
| KAT r103, first boot and native system identity | Verified in an installed build | [Stage 005 live UEFI guest](changes/ISO-006.md) |
| System migration, kernel retention and independent recovery | Verified in an installed build | [Disposable Gentoo root](changes/MIGRATION-005.md) |
| Source workspaces, ordered tweaks and scoped USE | Verified in an installed build | [Provenance](changes/SOURCE-011.md) and [flag resolution](changes/SOURCE-012.md) in staging |
| System, source and tweak comparisons | Tested | [Versioned fixtures](changes/DIFF-001.md) |
| Repository companion | Verified in QEMU | [Stage 004 and 005 offline transactions](LIVE-REPOSITORY.md). |
| Kernel source package | Verified in staging | [Compile, install retry and diskless script boot](changes/KERNEL-PKG-003.md). Fresh GPKG deployment remains open. |
| Persistent target installation and fallback boot | Verified in QEMU | [Persistent OpenRC boots and previous-kernel rescue](changes/TARGET-001.md) |
| Physical ThinkPad acceptance | Blocked | Requires physical hardware testing outside the development VM |
| Graphical management and experimental sandbox | Deferred | [Roadmap](MASTER-ROADMAP.md) |
