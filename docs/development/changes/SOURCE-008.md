# SOURCE-008 Build and restore a self-customised KAT

The staged test builds the real native KAT source with Meson under an isolated package prefix. It prepares a Git workspace, exports a version-output change as a `.kat` file, compiles and installs its native GPKG, checks the modification inventory, and restores the original binary through Kitty Recover. The stage's system package engine remains available throughout.

`scripts/testing/portage-stage self-customisation` passed. Both versions ran from the installed prefix and recovery preserved the modified source and bundle. The fixture uses a parallel package and does not replace `sys-apps/portage`. Revert the fixture commit to remove the test. [Raw terminal output](evidence/kat-self-customisation/transaction.log)
