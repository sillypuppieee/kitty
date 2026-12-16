# RECOVERY-003 Archive and deactivate the recovered package's active modification

Recorded 16 December 2026. Recovery now finds the active registration using the package atom from the exact replacement selector, saves its bytes with the recovery archive, and deactivates it after a successful native binary install. If the registration changes during installation, recovery reports the installed replacement and leaves the changed registration in place. The recovery transcript preserves output bytes.

The staged self-customisation test restored the original executable, proved the archived registration was byte-identical, and confirmed that the active registration was gone. Roll back by reverting this commit. An archived registration can be reviewed and re-enabled explicitly. [Raw terminal output](evidence/kitty-recover-registry/transaction.log)
