# SOURCE-005 Prepare and rebase a modification onto an available version

Recorded 13 December 2026. Project commit subject is “Prepare available versions and check .kat rebases without replacement”.

Kitty Source can prepare an exact visible version from a configured repository without installing it. The rebase command validates prepared-workspace provenance, checks the patch against the new baseline and writes a separate .kat bundle. The original approval and running implementation stay in place. Version-specific optional distfile pins are removed from the new bundle because fresh preparation is verified by the new ebuild's Manifest.

The installed fixture rejected an unapproved v2 update, prepared v2 separately, rebased the v1 patch and successfully dry-ran the v2 bundle. The installed executable retained its v1 modified output. This is an explicit review workflow. KAT does not silently approve a different baseline. [Test evidence](evidence/kat-rebase/transaction.log)

Rollback by reverting this change. Previously emitted bundles remain readable.
