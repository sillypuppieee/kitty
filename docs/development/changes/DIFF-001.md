# DIFF-001 Read-only Kitty comparisons

Recorded 13 December 2026. Project commit subject is “Add versioned system and source comparisons”.

`kitty/diff/kitty-diff` adds versioned system inventories and reports added, removed and changed packages and tracked configuration files. Configuration contents are represented by SHA-256, and home directories are excluded. The command also compares a workspace against an explicit Git baseline and compares two validated .kat documents. It uses Python and Git. No package, host configuration or kernel symbols are changed.

The fixture changed a package inventory and configuration, confirmed sensitive configuration text was absent from the report, and verified Git and .kat differences. Live systems must provide their own matching versioned baseline. Automatic upstream source acquisition and per-package ownership audits remain open. [Raw checks](evidence/kitty-diff/checks.log)

Revert the project commit to remove this interface. Previously saved inventories remain plain JSON.
