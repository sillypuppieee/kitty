# Kitty package manager decisions

- Pin Portage at `d7b29f0a71bf3f61e34e64adfbf8695662c1dc8f`. Maintain downstream work on `kitty/portage-events` and export ordered patches.
- Review yay at `959f0d527e34de63cfba5ff0ec4d6ad6976055c6` and paru at `52aac03c165b25c82fa6ddac2c184cc0c71eb93b` as references for package discovery and review ergonomics. Both reference checkouts carry GPLv3 licence text. The two touched Portage entry points carry GPLv2 licensing. The first Kitty patch uses independently written code.
- Keep normal emerge output compatible. Enable journaling through a caller-provided regular-file descriptor via `KITTY_EVENT_FD`. Treat journal write failure as best effort so it cannot change the emerge result.
- Disable package moves in the synthetic resolver fixture. Upstream can attempt a running-root database lock even under `--pretend`.
- Use the signed Gentoo OpenRC stage as the first native build and compatibility environment. The staged overwrite exercises the installed executable and remains a disposable test environment.
- Reuse Portage's existing scheduler observability callbacks and job counters. Keep the initial display opt-in under `--kitty-progress`. Any later default switch needs testing with real package sets and interactive terminals.
- Offer a binary only after Portage builds a compatible plan. Report the last matching source-job duration as an estimate. The interactive default is No and denial triggers fresh source resolution.
- Timing imports need an administrator-pinned digest. No unverified or fabricated measurements are shipped. Timing estimates remain distinguishable from observed build durations.
- Only one recovery is attempted per transaction. The initial low-risk adjustment is per-package MAKEOPTS and retains Portage's existing dependency and integrity checks.
