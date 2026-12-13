# Workspace storage retention

The default Balanced policy monitors the workspace filesystem and distinguishes generated, verified intermediates from source trees, releases and evidence. Set thresholds and profile budgets in config/storage.toml. The default thresholds are 20 GiB for review, 15 GiB for eligible cleanup, 10 GiB to restrict new storage-intensive builds and 5 GiB to pause additional builds.

```fish
tools/kitty-clean --audit
tools/kitty-clean --dry-run --json
tools/kitty-clean --safe
tools/kitty-clean --report
tools/kitty-clean --status
```

Minimal reclaims sealed intermediates and caches as soon as their evidence is verified. Balanced keeps recent caches within the configured count and size. Under pressure, it reclaims sealed linker scratch and older over-budget caches. Development retains more recent caches and keeps linker intermediates. Archive selects sealed work for a separately approved external destination. The utility requires a distinct filesystem and verifies the archive before removal. This workspace currently has no mounted external storage, so no archive transaction has been run here.

## Enrollment and evidence

A subsystem claims a fresh location under build using --claim and an explicit subsystem and artifact kind. Hold the common shared storage lock during build lifetimes. The kernel uses its own pipeline lock, which cleanup also acquires before deleting. Read-only audits remain available during builds. Verify and seal each completed result with an ownership receipt. A seal specification includes an ID, subsystem, kind, verified state, Git revision, exact target paths, technical reason, reproduction instructions, and separate evidence paths for build, configuration, tests, source, packages, documentation and reproduction. Include any applicable benchmarks, screenshots and debug artifacts. A changed target or altered preservation evidence invalidates the receipt.

Kernel smoke tests seal only the known large linker scratch files after both the completed build and matching package have passed. Source worktrees, signing keys, logs and current build outputs remain outside cleanup. The original and resolved config and optional module inventory are copied to the reproduction area. The build manifest, logs, package files, source patch series and serial/image evidence are validated outside the cleanup paths.

To archive verified results, explicitly select a mounted, approved destination with --archive --destination. The tool retains an archive and checksum at that destination and a transaction record in the workspace. Kbuild paths are recorded, so restore an archived directory at its original path before resuming it. On filesystems without native Linux file metadata, use the tar archive as the preservation unit.

The utility does not enroll existing paths based on timestamps. Canonical sources and the uploaded old config stay protected. A duplicate downloaded archive is only a candidate once it is in a claimed staging directory and the verified canonical copy is recorded as preservation evidence. A successful comparison image without a verified release bundle remains ineligible for automatic cleanup.
