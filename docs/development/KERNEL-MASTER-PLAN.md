# Kitty kernel master plan

1. Audit the bootstrap workspace, record archive identities and establish source trust.
2. Import a pristine Git baseline and apply an independently reviewable Kitty patch series.
3. Resolve composable AMD64 profiles, check toolchains and compile the VM profile in an isolated output directory.
4. Stage and verify kernel, modules, headers, module-development files and debug artifacts.
5. Boot the built image under rootless QEMU and require the guest checks and poweroff.
6. Validate the Gentoo source overlay and GPKG workflow in a disposable environment.
7. Benchmark against the upstream worktree, validate physical hardware and review release candidates before signing or promoting.

See [status](KERNEL-STATUS.md), [decisions](KERNEL-DECISIONS.md), [issues](KERNEL-ISSUES.md), [next steps](KERNEL-NEXT-STEPS.md) and the [engineering guide](../../kernel/documentation/README.md).
