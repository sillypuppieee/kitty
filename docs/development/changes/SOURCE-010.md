# SOURCE-010 Open source workspaces from installed package names and paths

Recorded 16 December 2026. Package preparation required a separate command and an explicit directory. Resolve installed names and executable ownership through Portage and reopen the same version-specific workspace.

The explicit --workspace workflow still accepts existing Git trees. Ambiguous ownership stops with an error.

`scripts/testing/portage-stage transaction source` passed. The executable path and the package name both resolved to the same prepared workspace. The source test, build, activation and restoration passed. [Raw terminal output](evidence/kitty-source-owner/transaction.log)

Revert the project commit that introduced this record.
