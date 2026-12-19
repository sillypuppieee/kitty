# MIGRATION-005 Native OpenRC and optional kernel migration

The [migration command](../../../scripts/portage-to-cat.sh) now includes an existing OpenRC in `--system`. The optional `--kernel` path adds the numerical ThinkPad package and implies `--system`. The default still changes the package manager alone. See the [operator guide](../GENTOO-MIGRATION.md) before planning a staged migration.

The migration records the native repository selections it adds under the Portage world lock. A previous rollback hit a slot conflict because the Kitty selection still required the downstream Portage package. Recovery now uses the Python package from the checksummed original GPKG to remove those userspace selections even when the installed Python module cannot load. It leaves the kernel selected. [Original conflict](evidence/kitty-system-migration/full-kernel-first.log) · [Direct script recovery](evidence/kitty-system-migration/full-kernel-transaction.log)

## Packaged command

The source commit is `5f07bca7b36caa1a6ad9c973287e7f6ec7ad54e9`. The `kitty-tools-1.0_pre4` archive uses its exact Git tree. Regeneration matched the preserved archive. The package test verified eight native commands, the migration options, a real modification export, Fastfetch defaults and protection of administrator configuration. This isolated tools test binds Git and Fastfetch read-only. The full migration installs Git through Portage. [Archive checks](evidence/kitty-native-system/payload.log) · [Tools test](evidence/kitty-native-system/tools.log)

The [clean media run](evidence/kitty-native-system/media.log) installed KAT r103, baselayout, OpenRC and the new tools, checked a native update plan, exported the working packages and then broke both emerge and the KAT Python module. The installed command used an independent stock engine and snapshot utility to restore Gentoo and the original empty package selection. The export precedes the fault injection and excludes the recovery state.

## Test boundaries

The original [lock contention](evidence/kitty-native-system/kernel.log) occurred before a build was claimed. The [first installed kernel run](evidence/kitty-native-system/installed-kernel.log) reached the rollback assertions, then the outer shell failed because its script changed during execution. The [final rerun](evidence/kitty-native-system/verified-kernel.log) passed. The installed command restored stock Portage, baselayout and OpenRC after the controlled failure. The previous boot files, new 7.3.8 image, source link, configuration hashes and a package selection added after migration all survived. The sandbox denies some Portage child-process socket operations, so the logs include in-process resolver fallback.

Use the preserved private migration state and independent tools for userspace rollback. Keep the previous boot image available. The test disables boot manager integration and initramfs generation, so permanent target boot remains open. Prior tool versions and build inputs are preserved.
