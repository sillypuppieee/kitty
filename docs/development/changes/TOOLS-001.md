# TOOLS-001 Package the Kitty utilities and Fastfetch assets

Recorded on 16 December 2026 at 21:19 UTC. The official overlay now contains `sys-apps/kitty-tools-1.0_pre2`. The package owns eight utilities, including the existing migration script as `kitty-migrate`, the sharing format documentation, and the Fastfetch mascot and configuration.

The distfile builder archives the selected paths from Git tree `0f24058aa3dc4f934a1ca2bf5f0a001e9e9d3de3` with a fixed timestamp. The archive excludes the development workspace and its settings. Portage checks the archive against the BLAKE2B and SHA-512 manifest during installation. The package uses the existing GPL-2 terms for the GPL-marked tools and treats the other bundled content as reserved pending an explicit release licence. Portage protects the administrator's Fastfetch configuration in `/etc`.

`scripts/testing/kitty-tools-package tools-003` installed the package in a disposable Gentoo root and checked native ownership of all installed commands. The test ran each command's help, exported and compared a real `.kat` patch, rendered the mascot via Fastfetch's normal system-config lookup, and removed the package. A second install and removal preserved an administrator-supplied Fastfetch config byte for byte. The harness used an existing Git and Fastfetch executable and isolated the package install with `--nodeps`. [Raw terminal output](evidence/kitty-tools-package/transaction.log)

Retrieve this commit with `git log -1 --format=%H -- docs/development/changes/TOOLS-001.md`. An ordinary Portage unmerge removes the tools. Revert the project commit to remove the package recipe and builder.
