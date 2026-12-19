# Kitty V1 acceptance matrix

The status applies only to the environment named here. [Detailed package manager results](PACKAGE-MANAGER-FEATURES.md) · [Current checkpoint](V1-CHECKPOINT.md)

| Feature | Status | Evidence or remaining test |
| --- | --- | --- |
| KAT r103, first boot and native system identity | Verified in an installed build | [Stage 005 live UEFI guest](changes/ISO-006.md) |
| System migration, kernel retention and independent recovery | Verified in an installed build | [Disposable Gentoo root](changes/MIGRATION-005.md) |
| Source workspaces, ordered tweaks and scoped USE | Verified in an installed build | [Provenance](changes/SOURCE-011.md) and [flag resolution](changes/SOURCE-012.md) in staging |
| System, source and tweak comparisons | Tested | [Versioned fixtures](changes/DIFF-001.md) |
| Repository companion | Integrated | [Stage 004 package transaction](LIVE-REPOSITORY.md). Stage 005 used no companion. |
| Kernel source package | In development | [Module preparation](changes/KERNEL-PKG-001.md). Full compile and install remain open. |
| Persistent target installation and fallback boot | Verified in QEMU | [Persistent OpenRC boots and previous-kernel rescue](changes/TARGET-001.md) |
| Physical ThinkPad acceptance | Blocked | Requires physical hardware testing outside the development VM |
| Graphical management and experimental sandbox | Deferred | [Roadmap](MASTER-ROADMAP.md) |
