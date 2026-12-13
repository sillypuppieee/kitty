# SOURCE-006 Scoped compiler, optimisation and linker choices

Recorded 13 December 2026. Native source commit `bf7ce9c`. The .kat build table now validates fixed compiler, optimisation and linker choices in addition to make concurrency. KAT checks the requested executables, applies the settings only to the selected package, and leaves unrelated package settings and make.conf intact. The isolated Kitty Source build uses the same native environment logic. Existing flags outside the explicitly selected optimisation or linker option are preserved.

The installed fixture compiled and ran with GCC, `-O1`, BFD and three make jobs, then confirmed the source baseline output. Arbitrary compiler flags, USE changes inside a modification and build-system-specific options remain open. [Raw native test](evidence/kat-toolchain/transaction.log)

Rollback by disabling the modification or reverting the native source commit and omitting patch 0012.
