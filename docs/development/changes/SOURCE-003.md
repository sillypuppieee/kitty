# SOURCE-003 Active modifications in KAT source builds

Recorded 13 December 2026. Native source commit `1b90571`. Previously source modifications required a manual local GPKG build. `kitty-source enable`, `list` and `disable` now manage one active exact-version patch per package in the Portage configuration root. A native KAT source transaction validates the registered version and repository and displays the modification in its install plan. It excludes ordinary binaries for registered packages. After native preparation, a private Git index checks the exact prepared baseline and the patch before compilation. The system keeps the existing installed package when the proposed version is incompatible.

This change adds `lib/_emerge/kat_modifications.py` and integrates it into the Portage plan, binary filtering and prepare phase. Git is required for builds with active patches. No kernel configuration changed. Use `KITTY_STANDARD=1` on an explicitly requested transaction to bypass modifications, or disable the entry persistently. Multiple active patches, automatic rebasing, and GPKG modification metadata remain open.

The installed stage retained a registered modification through a normal source rebuild with an ordinary binary available. An incompatible version was rejected and the modified executable remained installed. [Raw staging evidence](evidence/kat-registry/transaction.log)

Rollback by disabling the entry, reverting the source commit, or omitting patch 0009.
