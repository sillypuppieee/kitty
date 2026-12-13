# SOURCE-007 Generate a reviewed native ebuild

Recorded 2026-12-13T21:24:24+00:00. Commit reference `See the atomic changes-branch commit that introduced this record`.

No reviewed native ebuild generator. Generate Make, Meson or CMake ebuild from a pinned source descriptor.

`scripts/testing/portage-stage generate-ebuild` passed. The Make fixture compiled and installed a C program. A rejected digest left no package directory. Meson and CMake output were not exercised by this installation. [Raw terminal output](evidence/kitty-ebuild/transaction.log)

Revert the corresponding project history commit and remove any generated test ebuild from the local overlay.

[Machine-readable change record](SOURCE-007.json)
