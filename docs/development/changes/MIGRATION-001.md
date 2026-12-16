# MIGRATION-001 Gentoo to KAT migration and rollback

Recorded 16 December 2026. The migration script resolves and installs the Kitty overlay's `sys-apps/portage` package through Gentoo's package manager. The package supplies `kat` and the compatible `emerge` entry point. The script defaults to a read-only plan, requires approval before applying, saves a native GPKG of the installed package and verifies its checksum before rollback. Rollback can run through an independent Portage executable.

The source archive builder reproduces the Manifest-pinned distfile from downstream commit `a17e1ed68dce8326575180a500fd8ede727fb106`. The overlay uses a locally provided distfile. Configure a trusted Kitty overlay and make the reviewed archive available in Portage's `DISTDIR` before applying. A temporary independent engine is required if the installed engine is unavailable. The migration covers package management. Distribution branding and kernel deployment have their own installation paths.

`scripts/testing/kitty-migration` passed in an unprivileged disposable root extracted from a signature-verified Gentoo stage. The test installed KAT, deliberately replaced the stage's `emerge` with a failing command, then restored stock `sys-apps/portage-3.0.83-r1::gentoo` using the independent engine. Gentoo's package database reported the restored version, `kat` was removed with the package, and `make.conf` matched its original checksum. [Raw terminal output](evidence/kitty-migration/transaction.log)

To undo the migration, use `scripts/portage-to-cat.sh --rollback --engine /absolute/path/to/independent/emerge` with the original recovery state directory. Review the migration's explicit confirmation before making a change.
