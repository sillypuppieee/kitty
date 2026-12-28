# Kitty package manager status

**v1.01.0-dev** compiled two real packages from reviewed inputs in offline guests. [Scope and evidence](KAT-V1.01.0.md). The latest packaged revision is r106.

**r106** shows active Kitty Source modifications before confirmation and checks older patches against prepared source on upgrades. [Changes and verification](changes/KAT-R106.md).

**26 December 2026 · r105** adds transaction plans, five compiler views and a verified update with automatic rollback. [Release notes and validation](changes/KAT-R105.md).

**25 December 2026 · r104** adds short-name lookup for approved repositories and installs the native `kat` manual. See the [configuration, release notes and validation logs](changes/KAT-R104.md).

On 13 December 2026, the pristine Portage checkout passed its version smoke test and dependency suite (242 reported, 166 skipped). Inspection focused on the emerge entry point, startup options, global updates and resolver dispatch.

The first downstream patch adds a separate opt-in JSON Lines stream with a transaction ID, timestamps, elapsed time and exit status. The offline tests cover version output parity, dependency order and missing-package failure. Console comparisons normalize only the resolver's elapsed-time field. Evidence files preserve the original merged terminal streams and original event bytes.

- [Raw terminal output and event journals](changes/evidence/portage-events/)
- [Implementation change record](changes/PKG-001.md)
- [Machine-readable change record](changes/package-manager.json)

No package installation build is active. The workspace had 12.53 GiB available at the close of offline testing. No external filesystem was mounted in the build environment. The staged installation, failure recovery and benchmarks have not run.

A subsequent verified kernel cleanup raised available space to 18.32 GiB, above the earlier 16.5 GiB estimate. Recheck capacity before provisioning the disposable installation root. [Cleanup record](changes/STORAGE.md)

## Installed stage validation

Gentoo's OpenRC archive passed signature verification. Bubblewrap isolated a workspace stage with the host root outside the namespace and the Gentoo repository mounted read-only. Meson compiled Portage 3.0.84 with its native modules, and the installed executable passed version, plan, install and unmerge tests for one offline fixture. The package database entry and installed file were checked. The stage is retained under `build/portage/staging-001`. [Change and evidence](changes/PKG-002.md)

The first terminal adapter renders saved journals in plain, quiet and JSON modes. It distinguishes completed failures from interrupted invocations with no finish event. [Renderer evidence](changes/PKG-003.md)

## Native Kitty preview 1

Portage 3.0.84 now includes an opt-in `--kitty-progress` flag in the installed native executable. The staged fixture displayed dependency planning, setup and install phase transitions, and the scheduler's completed-job count. Both preview archives passed their published SHA-256 checks and the extracted payload matched the tested build. Approximately 16.97 GiB remained after packaging. Provider selection, adaptive scheduling, time estimates and hardware benchmarking remain outstanding. [Change record](changes/PKG-004.md)

Approved local overlays activate for otherwise absent explicit atoms. The installed stage passed plan, source merge and unmerge. Development used the existing stage without a new preview archive. [Change and raw evidence](changes/PKG-005.md) · [Feature matrix](PACKAGE-MANAGER-FEATURES.md)

Native package modes and ordered install-plan events are verified. The disposable stage produced and installed a native GPKG, confirmed binary-only rejection for incompatible USE flags and observed automatic source fallback. [PKG-006](changes/PKG-006.md)

The installed build now offers interactive compatible binaries for large jobs and shows a package, source-time estimate and method table. The mixed-job pseudo-terminal test passed both acceptance and decline. [PKG-007](changes/PKG-007.md)

Hardware-aware median estimates and one bounded memory-pressure recovery are integrated into downstream emerge. The staged recovery preserved the completed dependency, reused the configured work directory, reran only the failed package at lower concurrency and verified the make.conf hash. [PKG-008](changes/PKG-008.md)

KAT is now installed as the primary Kitty package command in the disposable stage and has its own help and build provenance. The installed emerge compatibility executable loads the same engine. KAT passed a staged fixture merge using a short package name. [Identity validation](changes/PKG-009.md)
