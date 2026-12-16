# RECOVERY-004 Exercise safe failures during package recovery

Recorded 16 December 2026. The recovery suite exercised successful replacement and registered-tweak preservation. Test a tampered package receipt, an unavailable archive destination and a failed replacement command before the ordinary restore.

The tests use a disposable Gentoo stage.

All three failures returned nonzero. The working payload survived, failed replacement retained an inspectable archive, and the subsequent restore passed. [Raw terminal output](evidence/kitty-recovery-failures/transaction.log)

Revert the project commit and use the preserved earlier stage or release.
