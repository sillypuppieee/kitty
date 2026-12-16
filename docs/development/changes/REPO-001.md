# REPO-001 Build a pinned Gentoo repository companion

Recorded 16 December 2026. The live image can attach an ext4 companion containing the Gentoo profiles, eclasses and ebuilds from Git revision `ed2bff5fa42317729f08c98b8b4925611f09e16c`. The builder archives that exact revision and creates the filesystem in the workspace. The released disk has a SHA-256 receipt.

The ext4 check and exact artifact checksum passed. Peak storage was estimated at 2 GiB before the build. Revert the builder commit to remove this build entry point. The previously released ISO remains separately available. [Build output](evidence/kitty-live-repository/build.log) · [Checksum validation](evidence/kitty-live-repository/integrity.log)
