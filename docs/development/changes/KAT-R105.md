# KAT terminal and compiler output · 3.0.84-r105

26 December 2026 · `sys-apps/portage-3.0.84-r105::kitty` · downstream `7c37b34`

## Reading a transaction

Preview an install with `kat -pv --output=compact app-arch/gzip`. The plan lists
the package, version change, action and method. Verbose output includes the
full atom, repository, slot and configuration details. Use `--tree` for
dependency order or `--output=full` for the traditional detail view. The
resolver supplies conflicts, USE recommendations, download sizes and binary
compatibility reasons. Time estimates identify how many source jobs have
timing data. Jobs without history contribute no invented duration.

The final summary uses recorded completions, observed warnings and elapsed
time. On failure, check the exit status, package log and entries with no
completion event. Automatic activation of approved repositories still works
with short names and explicit repository qualifiers.

## Compiler display

| Option | Behaviour |
| --- | --- |
| `--output=auto` | Interactive default. Scroll below 100 known steps and update in place from 100. |
| `--output=compact` | Show a short action and path per recognised command. |
| `--output=live` | Refresh a stationary status line up to eight times a second. Show recent actions, elapsed time and diagnostics. |
| `--output=full` | Stream original compiler output. Default for redirection. |
| `--output=quiet` | Suppress routine action lines. Keep diagnostics and unrecognised output. |

Use `kat -av mesa --output=live` for a foreground package build. Persist
preferences in `/etc/portage/make.conf`, for example

```sh
KAT_DEFAULT_OPTS="--output=auto --output-threshold=150 --output-scroll=auto"
```

With automatic mode, `--output-scroll=always` keeps recognised actions
scrolling and `--output-scroll=never` requests live progress even for short
builds. The threshold accepts positive integers. Non-interactive explicit
live output falls back to compact. Concurrent package jobs use the existing
scheduler display. `NO_COLOR` disables KAT styling. On capable terminals the
primary and secondary colours are `#E8A6CA` and `#DE92BC`.

The formatter reads the terminal copy of build output. Configured defaults
appear separately from observed compiler drivers. Use full mode or the raw
build log for exact per-file flags. Normal Portage log retention applies.
KAT folds repeated compiler warnings and shows a recent command history,
phase exit status and build log on failure. With parallel commands the
history can include work from other jobs. Unknown commands pass through.

Progress uses reported totals. Unmeasured actions show activity. A changed
total or a restarted counter resets the estimate. The display labels recent
actions because compiler output alone cannot identify every active worker.
Cached and remote binaries use resolver metadata. Transfer rates require
observed file growth. An upstream `-bin` suffix is a naming hint only.

## Install on an existing Kitty system

From the prepared checkout or the extracted `kitty-kat-r105` directory, run

```sh
sudo ./scripts/kitty-update-kat --auto
kat --version
portageq best_version / sys-apps/portage
kat --pretend --output=compact app-arch/gzip
```

Expect the downstream revision above and package revision r105. The updater
selects the newest local ebuild, checks the archive against both Manifest
digests and preserves conflicting files. It requires an installed Kitty
package manager and writable Kitty repository. Omit `--auto` to review
the plan interactively. Re-running a successful update verifies the install.

Before replacing KAT, the script saves a GPKG, independent Python engine,
version and checksums in `/var/lib/kitty/kat-updates/update.*/`. It checks
the package version, source pin, help and an exact package preview. A failed
post-install check triggers restoration using the saved engine and package.

## Release workflow

Budget 3 GiB for the incremental stage, fixtures and diskless VM. Review
`tools/kitty-clean --dry-run` first. In a prepared workspace with the native
source branch and verified disposable stages, run the regression checks
as a regular user.

```sh
python3 kitty/package-manager/tests/test_kat_output.py
scripts/testing/portage-stage build
scripts/testing/portage-stage kat-output
KITTY_KAT_UPGRADE=1 scripts/testing/kitty-migration migration-001
KITTY_KAT_UPGRADE=rollback scripts/testing/kitty-migration migration-001
```

Once validation passes, run `scripts/kitty-release-kat` as a regular user.
It verifies the checkout and release digests, creates the update archive
and SHA-256 sidecar, then invokes the updater with `sudo -n` and `--auto`.
If authentication is required, run the install command above locally.
Use `scripts/kitty-release-kat --bundle-only` to prepare GitHub assets
independently. Attach both files from `releases/portage/kat-1.0.0-dev/`
to the release. Verify with `sha256sum -c kitty-kat-r105-update.tar.gz.sha256`
in the download directory before extraction.

## Validation and scope

- 17 offline tests passed across compiler presentation, resolver behaviour
  and timing history. The fixtures cover resizing, interrupted output,
  99/100/101 steps, multilib resets, duplicate warnings, linker errors,
  split input, colour control, transfer rates and large compiler streams.
- A disposable root compiled and ran a small C program in all five modes,
  with 104 synthetic compiler records per build. Raw logs retained the
  commands. A forced failure preserved the diagnostic, command and exit.
  Short names, pinned repository updates, resume, local binary creation,
  installation, incompatible USE rejection and automatic retry passed.
- The disposable migration test upgraded r104 to r105, verified an idempotent
  repeat and tested migration rollback. A second run forced a post-install
  verification failure and restored r104 from the updater backup.
- A diskless QEMU guest checked the installed modules, revision, compact and
  live rendering and interruption cleanup. Large builds and remote transfers
  used fixtures. The guest exercised display code only. Live host deployment
  requires local sudo authentication.

See the regression logs in `docs/development/changes/evidence/kat-r105/`.
The exported patch replayed on r104 produces the tree recorded in `replay.log`.
