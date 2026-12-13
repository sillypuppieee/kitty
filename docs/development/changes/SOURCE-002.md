# SOURCE-002 Prepare, build, activate and restore a modified installed package

Recorded on 13 December 2026. Project commit subject is “Build and restore native packages from Kitty Source modifications”.

`kitty/source/kitty-source` previously required an existing prepared tree and had no package activation. It resolves a unique installed package through Portage, locates the corresponding current repository ebuild, and runs the unpack and prepare phases in a dedicated temporary build directory. It records package provenance and a Git baseline in the requested workspace. Before building a modification, the exact version, repository and freshly prepared baseline must match. Portage compiles, tests, stages and packages the modified sources into a native GPKG. Apply snapshots the installed package with quickpkg, validates the local bundle and uses KAT for installation. Restore verifies and installs the backup through KAT. No kernel configuration symbols changed.

The disposable-stage harness uses a read-only local Git executable for fixture operations because the stage did not contain Git. The namespace disables nested userfetch for the offline fixture because the sandbox does not permit its supplementary group operation. Production build flags are unaffected.

Validation used `scripts/testing/portage-stage transaction source` and `scripts/testing/kitty-source-format`. The round trip covers an installed source package, preparation by short name, text patch export and import, GPKG build, KAT activation, and restoration of the original package. [Raw staging evidence](evidence/kitty-source-prepare/)

Rollback by reverting the project change. Existing Git workspaces and saved GPKG backups remain usable. Runtime state, protected configuration files, and user data are outside the package payload backup. Automatic reapplication across updates remains pending.
