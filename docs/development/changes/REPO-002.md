# REPO-002 Build and run a package from the booted live image

Recorded 16 December 2026. The UEFI guest mounted the pinned Gentoo companion read-only. KAT resolved, built, and installed the zlib-linked package from the local test overlay. Portage confirmed its installed repository and the executable reported zlib `1.4`.

The initial harness reached its 600-second limit during the unmerge countdown. The complete rerun with a 900-second deadline and no countdown passed on 16 December. KAT reported 100% and 454 seconds for the installation. The application printed zlib `1.4`, Portage confirmed ownership, and the unmerge removed the executable. The guest emitted `KITTY_SHELL_VERIFIED` and the harness exited successfully. [Complete raw VM transcript](evidence/kitty-live-repository/serial.log) · [Initial transcript](evidence/kitty-live-repository/install-serial.log)
