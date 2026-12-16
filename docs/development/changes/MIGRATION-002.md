# MIGRATION-002 Preserve the failed KAT package during rollback

Recorded 16 December 2026. A rollback from a completed migration now uses independent quickpkg to save the installed KAT package before stock Portage replaces it. The recovery directory holds both the original stock package and the archived downstream package, each with a SHA-256 receipt.

The staged test deliberately broke both the active command and the installed Portage Python module. Independent quickpkg archived KAT and the separate engine restored stock Portage. The archived KAT package checksum passed, the restored engine ran and `make.conf` matched. [Raw migration output](evidence/kitty-migration-archive/transaction.log)

Provide `--snapshot-tool /absolute/path/to/quickpkg` when quickpkg is outside the independent engine's directory. Revert this commit to restore the earlier rollback procedure.
