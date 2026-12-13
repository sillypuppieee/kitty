# RECOVERY-001 Archive and restore a package through emerge

Recorded 13 December 2026. Project commit subject is “Archive modified software before restoring a verified local GPKG”.

`kitty/recovery/kitty-recover` verifies an explicitly supplied package bundle, archives the currently installed payload with quickpkg, and records a transaction log and manifest in a private recovery directory. The default engine is emerge. Optional paths preserve the source workspace and modification file in the archive. The stage test restored the original executable through emerge and verified that the modified executable's GPKG, source and .kat survived in the recovery archive. [Raw stage transcript](evidence/kitty-recover/transaction.log)

Recovery accepts a local GPKG with a pinned receipt. It depends on a functioning package engine and quickpkg. Independently obtaining and bootstrapping stock Portage when Portage itself is broken remains pending. The package archive excludes protected configuration and user data. Roll back the tool by reverting this commit. Archive bundles can still be inspected and installed through the existing package tooling.
