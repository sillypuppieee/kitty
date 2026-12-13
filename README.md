# Kitty

An independently maintained, highly configurable,
source-based Linux distribution bootstrapped using Gentoo.

## Project objectives

- Independent downstream Linux kernel.
- Extensively modified Portage package manager.
- Interactive package configuration.
- Intelligent source and binary selection.
- Per-package toolchain preferences.
- Adaptive resource management.
- Independent package repositories.
- Reproducible release infrastructure.
- OpenRC-based initial system.
- User-controlled optimisation.

## Upstream infrastructure

The upstream directory contains reference checkouts.

Preserve upstream attribution and licence notices.

Create downstream development branches before modifying
upstream source code.

## Source archives

Downloaded archives are stored under sources.

Locally generated SHA256 checksums establish file identity,
but do not establish upstream authenticity.

Verify release signatures using trusted upstream keys
before compiling downloaded sources.

GitHub-generated source archives may omit submodules,
generated files and bundled dependencies.

## Toolchain compatibility

The latest individual upstream releases are not guaranteed
to form a compatible bootstrap toolchain.

Use a coherent, tested version set for production builds.

## Build safety

Never install experimental packages directly onto the host.

Use isolated build roots, staged installations and virtual
machines.

Do not extract Gentoo stage archives onto the host root.

## Current status

Kitty has a signed upstream source baseline, a downstream patch series,
a rootless build pipeline, and tested QEMU boot profiles. The ThinkPad
release checkpoint records the kernel, modules, package checks and
compatibility results separately.

The Portage overlay remains experimental. Full distro integration and
physical laptop validation are tracked in the development checkpoints.

## Kitty kernel development

The [kernel engineering guide](kernel/documentation/README.md) covers verified sources, profiles, builds, packages and QEMU testing. The [development status](docs/development/KERNEL-STATUS.md) records the current results.

## Current development checkpoints

- [ThinkPad E14 Gen 3 hardware profile](kernel/documentation/THINKPAD-E14-GEN3.md)
- [Kitty identity and compatibility](kernel/documentation/IDENTITY.md)
- [Reviewable change history](docs/development/changes/README.md)
