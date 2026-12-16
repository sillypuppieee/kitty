# SOURCE-013 Build, test and restore a newer modified source release

Recorded 16 December 2026. Kitty Source rebased onto available source but built only the installed version. Backup selection assumed matching versions. Build and test the exact available release, snapshot the installed slot before activation, and support a distinct installed selector during recovery.

The newer package must pass native Portage dependency and binary integrity checks before activation.

The candidate was tested and packaged while the working version stayed installed. Native activation installed version 2, then recovery archived it and restored version 1. [Raw terminal output](evidence/kat-update-recover/transaction.log)

Revert the project commit or use the preserved previous package and source.
