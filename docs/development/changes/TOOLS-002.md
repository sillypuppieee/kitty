# TOOLS-002 Deliver the combined migration as the installed command

Recorded 17 December 2026 at 13:55 UTC. The `sys-apps/kitty-tools-1.0_pre3` package archives the validated migration script and its documentation from Git tree `40008fc59183b240a45b048b814ea3fc71835622`. The previous development distfile and recipe remain reproducible.

The real package installation test confirmed that the installed `kitty-migrate --help` exposes `--system`, the other tools remain usable, and Fastfetch still respects administrator configuration protection. The full system test installed the new tools package with KAT r102 and used the installed `kitty-migrate` command for verification and independent rollback, including removal of the tools package itself. The original identity and configuration file checksums passed afterward. [Raw tools test](evidence/kitty-tools-package/native-system-command.log) · [Native command migration and rollback](evidence/kitty-system-migration/native-command.log)

Retrieve the commit with `git log -1 --format=%H -- docs/development/changes/TOOLS-002.md`. The previous 1.0_pre2 package remains available for rollback.
