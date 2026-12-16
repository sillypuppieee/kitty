# REPO-002 Build and run a package from the booted live image

Recorded 16 December 2026. The UEFI guest mounted the pinned Gentoo companion read-only. KAT resolved, built, and installed the zlib-linked package from the local test overlay. Portage confirmed its installed repository and the executable reported zlib `1.4`.

The full harness reached its 600-second limit after the installed application ran, during the unmerge countdown. The install and execution passed. Removal and the final harness marker require the rerun with a 900-second deadline and no removal countdown. [Exact VM transcript](evidence/kitty-live-repository/install-serial.log)
