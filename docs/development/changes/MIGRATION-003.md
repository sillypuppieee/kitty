# MIGRATION-003 Validate the migration package against the current downstream revision

Recorded 16 December 2026. The migration overlay selected portage-3.0.84-r100. Install the validated source revision as portage-3.0.84-r101, and export its tracked installed payload for media assembly.

The previous migration recipe and saved stock rollback retain their independent version references.

The disposable Gentoo root installed r101, exported its package database and files, and recovered after both the command and installed module were deliberately broken. [Raw terminal output](evidence/kitty-migration-r101/transaction.log)

Revert the project commit and use the preserved earlier stage or release.
