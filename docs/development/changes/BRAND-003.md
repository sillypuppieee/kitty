# BRAND-003 Native installed distribution identity

Recorded on 17 December 2026 at 13:44 UTC. The official repository contains a downstream `sys-apps/baselayout-2.18-r100` based on Gentoo's original 2.18-r1 recipe at commit `ed2bff5fa42317729f08c98b8b4925611f09e16c`. The source archive passed the BLAKE2B and SHA-512 checks in the inherited upstream Manifest.

The recipe uses the existing branding eclass to produce `NAME=Kitty`, `PRETTY_NAME=Kitty`, `ID=kitty`, `ID_LIKE=gentoo` and development version `1.0-dev`. The ID_LIKE field preserves distribution detection compatibility. Portage retains ownership of the system identity files and the established `/etc/os-release` symlink. The login issue files use Kitty, and the compatibility path `/etc/gentoo-release` reports the Kitty base system. The original Gentoo copyright, source and layout logic remain in the recipe.

The disposable-root test installed the package and confirmed identity, ownership and the original symlink. It then restored the original native GPKG, verified the original os-release checksum and issue contents and checked make.conf, fstab and system account files. The initial rollback test revealed that quickpkg excludes issue files with `--include-config=n`. The test now uses `--include-config=y` in a private recovery directory and verifies the archive checksum before restoration. [Passing raw output](evidence/kitty-baselayout/verified-transaction.log)

The [downstream patch](../../../patches/baselayout/0001-kitty-baselayout-identity.patch) reconstructs the recipe from the pinned original. Retrieve the commit with `git log -1 --format=%H -- docs/development/changes/BRAND-003.md`. Restore the archived stock baselayout package to reverse the staged installation.
