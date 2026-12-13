# SOURCE-001 Text modification format and prepared Git workspaces

Recorded on 13 December 2026. Project commit subject is “Add Kitty Source text modification round trip”.

Before this change there was no native modification reader or writer. `kitty/source/kitty-source` now supports open, edit, diff, export, inspect, dry-run import and import for explicitly supplied Git workspaces. `KAT-FORMAT.md` documents the UTF-8 TOML format, exact baseline identity and supported patch operations. No kernel configuration symbols changed. The command uses Python 3.11+ and Git.

Validation used `scripts/testing/kitty-source-format`. It changed a file, added another, removed a third, inspected the export, confirmed dry-run left the target clean, applied the patch onto the exact baseline and rejected traversal. No installed application or package database was changed. Build overrides and automatic source preparation are pending. [Raw transcript](evidence/kitty-source-format/round-trip.log)

Rollback by reverting the project commit. Applied development changes remain Git changes in the user's chosen worktree.
