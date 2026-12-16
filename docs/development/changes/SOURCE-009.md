# SOURCE-009 Test source modifications and inspect workspace status

Recorded 16 December 2026. `kitty-source status --workspace DIR` displays prepared provenance, the baseline tree and working changes. `kitty-source test FILE.kat` prepares and checks the exact source baseline, applies the tweak in temporary build storage, and runs Portage's compile and test phases. The test command requires the ebuild test phase to have run successfully before reporting a pass.

The staged source test printed the edited file, compiled and tested it, and verified that the installed executable still reported its original value. The existing build, activation and restoration sequence then passed. Roll back by reverting the project commit. [Raw terminal output](evidence/kitty-source-test/transaction.log)
