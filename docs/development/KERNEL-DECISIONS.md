# Kernel engineering decisions

- Preserve the signed archive and its pristine Git tag. Generate one Kitty tree per upstream version and use a linked worktree for upstream comparisons.
- Keep the runtime patch to an opt-in release marker emitted beside the Linux banner. It identifies an early-boot image before userspace. Removing the patch or disabling KITTY_BOOT_DIAGNOSTICS reverts its behavior. The patch creates no ABI. It emits one static release string, with the same access controls as the existing Linux banner. Retest both states and check for a single expected marker when enabled.
- Use upstream defconfig for broad hardware profiles and allnoconfig with explicit requirements for the VM and minimal targets.
- Fix the Kbuild timestamp, build user, host and sequence. Segregate outputs by source, revision, compiler, and profile requests. Use Kbuild's native GCC/Binutils and LLVM modes.
- Start with conservative j-levels derived from available RAM, cgroups and CPU affinity. Collect elapsed build history to estimate future matching builds.
- Create staged development tarballs for standalone use. The Gentoo ebuild uses the kernel-build eclass for package tracking and native GPKG generation.
- Keep source and package trust independent. Verify the upstream source with the pinned kernel.org fingerprint. Accept cache entries only with a trusted local package public key and matching signed metadata.
