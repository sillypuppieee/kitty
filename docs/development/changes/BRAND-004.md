# BRAND-004 Native OpenRC package branding

Recorded 18 December 2026 at 16:44 UTC. The official repository provides `sys-apps/openrc-0.64.4-r100`, derived from the original Gentoo recipe at repository revision `ed2bff5fa42317729f08c98b8b4925611f09e16c`. The source archive was verified against the upstream Manifest. The existing branding eclass uses Kitty as the default distribution name when compiling OpenRC.

The disposable Gentoo root built and installed the native package and verified the owned OpenRC executable and reported `OpenRC 0.64.4 (Kitty)`. The stock GPKG was then restored. The existing rc.conf, hostname configuration, make.conf, fstab and runlevel symlinks were preserved through installation and rollback. [Raw transaction](evidence/kitty-openrc-package/transaction.log)

The upstream attribution and original dependency and service setup logic remain intact. The [downstream patch](../../../patches/openrc/0001-kitty-openrc-branding.patch) reconstructs the recipe. Retrieve this commit with `git log -1 --format=%H -- docs/development/changes/BRAND-004.md`. Restore the saved stock GPKG to roll back an installation.
