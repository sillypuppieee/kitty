# Kitty package manager feature completion

| Feature | State | Evidence or remaining scope |
| --- | --- | --- |
| Reviewed sources and version identity | Development stage and selected QEMU installs | [Arch which, upstream Hello and .kat recovery](KAT-V1.01.0.md). AUR, Debian and Fedora acceptance open. |
| Transaction plan and compiler views | Verified in a disposable installation | All five modes, native C build, diagnostics, raw logs, binary package, retry and rollback. [r105](changes/KAT-R105.md) |
| Native KAT entry point and version provenance | Verified in an installed build | Native command, diagnostics, status and installed manual. [r104](changes/KAT-R104.md) |
| Automatic repository activation | Verified in an installed build | Local directories and pinned Git inventories support short, versioned and repository-qualified names. [r104](changes/KAT-R104.md) |
| Pinned optional Git repositories | Verified in an installed build | Exact approved snapshot fetch, offline reuse, world update reactivation, a real package update and interrupted-build resume passed. A changed pin preserved the pending checkpoint until the original revision was restored, even with a competing source. [PKG-014](changes/PKG-014.md) · [PKG-022](changes/PKG-022.md) · [PKG-023](changes/PKG-023.md) |
| AUR and approved upstream metadata | Tested | Pinned RPC response and tamper rejection passed. Live AUR metadata was verified. Automatic native ebuild conversion remains open. [PKG-012](changes/PKG-012.md) |
| Native ebuild generation | Verified in an installed build | The generated Make ebuild built a C application from a pinned archive. [SOURCE-007](changes/SOURCE-007.md) |
| Approved USE corrections | Verified in an installed build | A staged install re-resolved with an approved flag and respected an explicit denial. [PKG-011](changes/PKG-011.md) |
| Licence approvals and testing keywords | Verified in an installed build | The resolver installed after both exact approvals. [PKG-013](changes/PKG-013.md) |
| Memory-pressure failure recovery and package checkpoints | Verified in an installed build | Assisted and automatic serial retry preserve completed jobs and the configured workdir. [PKG-008](changes/PKG-008.md) |
| Compiler fallback | Verified in an installed build | One approved clean GCC retry succeeded with permanent configuration intact. Additional recovery actions are open. [PKG-017](changes/PKG-017.md) |
| Source, binary and automatic package selection | Verified in an installed build | Native GPKG installation, USE compatibility rejection and source fallback. [PKG-006](changes/PKG-006.md) |
| Interactive binary choice and source timing table | Verified in an installed build | Pseudo-terminal accept and decline tested with mixed source and binary jobs. [PKG-007](changes/PKG-007.md) |
| Hardware-aware estimates, pinned timing datasets and confidence | Tested | Staged exact timing and binary decisions verified. Cross-hardware import uses isolated test data. [PKG-008](changes/PKG-008.md) |
| Adaptive scheduling | Verified in an installed build | A memory reserve deferred a second source job. ThinkPad workload measurements remain open. [PKG-016](changes/PKG-016.md) |
| Live resolver, ebuild stages and job count display | Verified in an installed build | [PKG-004](changes/PKG-004.md) |
| Default terminal dashboard | Verified in an installed build | The PTY showed live package job completion and phase. Native Ninja step counts also passed a source merge test. [PKG-015](changes/PKG-015.md), [PKG-018](changes/PKG-018.md) |
| Transaction event logging and saved-journal renderer | Tested | Native event emission also verified in an installed build. |
| Kitty Application Tweaks text round trip | Tested | Prepared Git workspaces support export, inspect, dry-run and import. [SOURCE-001](changes/SOURCE-001.md) |
| Kitty Source native package build, activation and backup | Verified in an installed build | Compiled fixture changed executable output and restored the original package. [SOURCE-002](changes/SOURCE-002.md) |
| Persistent Kitty Source modifications | Verified in a disposable installation | Reapply at reinstall, carry compatible changes across upgrades, stop on a missing registration or conflicting hunk. [r106](changes/KAT-R106.md) |
| Versioned system, source and .kat comparisons | Tested | Inventory, Git diff, and tweak format fixtures. [DIFF-001](changes/DIFF-001.md) |
| Archive a modified package and restore a local GPKG | Verified in an installed build | Recovery through emerge preserved the broken build and restored the working package. [RECOVERY-001](changes/RECOVERY-001.md) |
| Independent recovery of a broken package manager | Partially exercised | Temporary pristine Portage restored a fixture with a deliberately broken KAT command. Independent tools archived broken KAT and restored the stock package. [RECOVERY-002](changes/RECOVERY-002.md), [MIGRATION-002](changes/MIGRATION-002.md) |
| Recover active modification registrations | Verified in an installed build | The active registration was archived byte-for-byte and deactivated after native replacement. [RECOVERY-003](changes/RECOVERY-003.md) |
| KAT self-customisation | Verified in an installed build | A parallel KAT package was modified, rebuilt, installed and restored. [SOURCE-008](changes/SOURCE-008.md) |
| Explicit Kitty Source tests and workspace status | Verified in an installed build | Compiled and passed the ebuild test against the modified source. [SOURCE-009](changes/SOURCE-009.md) |
| Gentoo-to-KAT migration and rollback | Verified in a disposable Gentoo root | Installed migration, deliberate KAT failure and independent userspace rollback passed with kernel retention. [MIGRATION-005](changes/MIGRATION-005.md) |
| First-boot preferences | Verified under UEFI | The wizard applied its selections, and Portage read them back. [ISO-004](changes/ISO-004.md) |
| Ordered tweaks and native package provenance | Verified in an installed build | Compatible changes merged, conflicting edits stopped the build, and exact tweak digests survived packaging. [SOURCE-011](changes/SOURCE-011.md) |
| Package-scoped USE | Verified in an installed build | Native resolution installed the conditional dependency and respected administrator settings. [SOURCE-012](changes/SOURCE-012.md) |
| Bash, Fish and Zsh completions | Verified in all three shell runtimes | Zsh loaded the installed function and returned the expected dashboard flag. [PKG-019](changes/PKG-019.md) |
| Measured real source jobs | Verified in a staged run | Five zlib builds produced a high-confidence local estimate. [PKG-020](changes/PKG-020.md) |
| Rebase a versioned source directory | Verified in a disposable root | [GNU which 2.23 to 2.26, stale registration rejection and rollback](changes/evidence/kitty-which/run-3.log) |
| Pinned HTTPS recovery | Verified in a disposable root | [Git restored after corruption, four download failures rejected](changes/evidence/kitty-remote/verified.log) |
| One-file Gentoo migration | Verified in a disposable root | [Interactive apply, deliberate failure and stock userspace restoration](changes/evidence/kitty-onefile/final.log) |
