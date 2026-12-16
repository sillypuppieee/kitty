# BRAND-002 Make the Fastfetch configuration portable

Recorded on 16 December 2026 at 21:18 UTC. The canonical Fastfetch config now references the installed mascot in `/usr/share/kitty`. The ISO builder installs the configuration directly. Both image and native package builds can share those exact bytes, and the source configuration carries the public installation path.

The validation compares the new source against the previous builder's transformed output. It parses the JSON configuration and checks that the configured logo selects the installed file. No rebuild is required to compare the existing image's config bytes. [Raw terminal output](evidence/kitty-fastfetch-branding/portable-config.log)

Retrieve the commit with `git log -1 --format=%H -- docs/development/changes/BRAND-002.md`. Revert it to restore the previous builder transformation.
