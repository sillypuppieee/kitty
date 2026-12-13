# Kitty

*Maximum control. Optional suffering.*

---

`kitty:# cat ./Readme.md`

Kitty is a highly configurable, source-based Linux distribution derived from Gentoo, developed as a personal operating system with the freedom for others to use, modify and contribute to it.

Kitty retains the underlying architecture and philosophy of Gentoo while introducing subtle improvements to package management, software modification, compilation and system maintenance.

Kitty is currently in active development.

---

`kitty:# cat ./Philosophy`

Kitty follows the philosophy that complete control over an operating system should not require unnecessary inconvenience.

Every downstream modification should justify its existence. Automation should be available where beneficial, without removing the ability to perform the same operations manually.

Software should remain accessible, understandable and modifiable, regardless of whether it is an ordinary application or an essential system component.

Users should be able to interact with their operating system as deeply as they wish.

Kitty does not aim to make every decision for the user. It aims to make those decisions easier to exercise.

---

`kitty:# cat ./why_does_kitty_exist`

Kitty was created as a hobbyist project, using Gentoo as the foundation for a personalised, performance-oriented operating system.

The project originated from a desire to retain Gentoo's flexibility while improving aspects of its implementation that introduce unnecessary inconvenience during everyday use.

Kitty aims to reduce the separation between using software and developing software.

Installing an application should not prevent its source code from being easily accessible. Modifying an application should not require manually reconstructing its entire packaging infrastructure.

Breaking a modified application should not require discarding the work that caused the failure.

Kitty is developed primarily around the requirements of its creator, with the freedom for other users to configure it according to their own preferences.

---

`kitty:# Goals`

- Source-first operating system.
- Complete user-controlled customisation.
- Performance-oriented development.
- Minimal default installation.
- Optional intelligent automation.
- Terminal-first system administration.
- Transparent software modification.
- Persistent downstream patches.
- Straightforward compilation troubleshooting.
- Native package-specific build configuration.
- Independence from upstream infrastructure where beneficial.
- Reproducible development and testing.
- Security and stability without unnecessary restrictions.
- No unnecessary graphical management utilities.

---

`kitty:# uname -r`

    7.3.8

`kitty:# cat ./kernel/README.md`

Kitty maintains its own downstream kernel, based on signature-verified upstream Linux source.

The initial kernel configuration is designed around the Lenovo ThinkPad E14 Gen 3 AMD, prioritising performance, responsiveness, hardware compatibility and resource efficiency.

Current development includes:

- Downstream kernel source modifications.
- Custom kernel identification.
- Clean numerical release identifiers.
- Reduced unnecessary modular functionality.
- Built-in essential hardware support.
- Separate development and release configurations.
- Rootless compilation infrastructure.
- Kernel and module packaging.
- Automated QEMU boot testing.
- External module compilation.
- Filesystem and security functionality validation.

The kernel has successfully booted within QEMU.

Physical ThinkPad validation remains outstanding.

---

`kitty:# cat ./package-manager/README.md`

# KAT

KAT is Kitty's planned native package manager, developed from an extensively modified implementation of Portage.

KAT retains the underlying package management architecture of Gentoo while introducing configurable improvements to dependency resolution, source selection, compilation, troubleshooting and software modification.

The modified Portage implementation is currently operational within isolated development environments. Migration to the native KAT identity remains planned.

## Intended usage

    sudo kat firefox
    sudo kat -avk www-client/firefox
    sudo kat -avuDN @world
    sudo kat --sync
    sudo kat --depclean
    sudo kat --resume

Existing Portage arguments, package configuration and dependency management conventions will remain supported.

Users will retain the ability to operate KAT using conventional Gentoo-style workflows.

## Current functionality

- Native downstream Portage implementation.
- Structured package transaction events.
- Live compilation phase reporting.
- Source-only package selection.
- Binary-only package selection.
- Automatic source and binary selection.
- Binary compatibility validation.
- Automatic source fallback for incompatible binaries.
- Approved local overlay discovery.
- Temporary repository activation.
- Interactive binary recommendations.
- Local compilation duration measurements.
- Native binary package installation and removal.

## Current development

- Hardware-aware compilation benchmark library.
- Compilation estimates using comparable hardware.
- Estimate confidence classifications.
- Intelligent compilation failure diagnosis.
- Temporary package-specific build settings.
- Compilation resumption.
- Automatic USE flag troubleshooting.

## Planned functionality

- Native KAT executable and identity.
- External package discovery adapters.
- Intelligent repository management.
- Configurable licence and keyword resolution.
- Per-package compiler preferences.
- Adaptive compilation resource management.
- Configurable automatic recovery.
- Improved terminal presentation.
- Persistent compilation progress indicators.
- Native shell completions.
- Integration with Kitty Source.
- Integration with the `.kat` modification format.

Automation will remain optional and independently configurable.

---

`kitty:# cat ./package-manager/installation-preview`

    KAT / INSTALLATION PLAN

    Package       Est. source build    Method
    zlib          12s                  Source
    openssl       3m                   Source
    mesa          24m                  Binary
    firefox       1h 42m               Binary
    llvm          2h 18m               Binary

    Use recommended binaries? [y/N]

Illustrative terminal output.

Actual compilation estimates will use available local measurements and compatible external benchmark data.

KAT will distinguish between measured, inferred and unknown compilation durations.

Binary packages must satisfy the relevant compatibility requirements before being recommended.

---

`kitty:# cat ./kitty-source/README.md`

Kitty Source is a planned native software modification framework.

Its purpose is to provide direct access to the source code of installed applications, allowing users to edit, compile, test and replace software without unnecessarily duplicating the existing package management infrastructure.

Kitty Source will reuse source archives previously downloaded by KAT wherever possible.

## Intended usage

    kitty-source open fastfetch
    kitty-source edit fastfetch
    kitty-source build fastfetch
    kitty-source test fastfetch
    kitty-source apply fastfetch

## Goals

- Direct access to installed package source.
- Reuse of cached source archives.
- Persistent source development workspaces.
- User-selected editor integration.
- Native package compilation.
- Local source modification tracking.
- Package-managed installation of modified software.
- Modification persistence across package updates.
- Compatibility with existing build infrastructure.
- Support for modifying Kitty's own components.

Personal modifications will remain independent of upstream repositories and developers.

---

`kitty:# cat ./formats/kat`

# Kitty Application Tweaks

`.kat` is Kitty's planned native software modification format.

The format will allow users to distribute, import and maintain source modifications without distributing an entire modified source tree.

A `.kat` file may contain source patches, package metadata, compiler preferences, USE flags and package-specific compilation settings.

## Example

    [kat]
    format = 1
    name = Custom application

    [package]
    atom = app-misc/example
    baseline = kitty

    [build]
    compiler = clang
    makeopts = -j6

    [patch]
    --- a/src/main.c
    +++ b/src/main.c
    @@ -10,1 +10,1 @@
    - printf("Welcome");
    + printf("Welcome to Kitty");

The above representation is conceptual. The formal `.kat` specification remains planned.

## Intended usage

    kitty-source export fastfetch --output custom.kat
    kitty-source inspect custom.kat
    kitty-source import custom.kat

## Goals

- Human-readable modification files.
- Standard unified source diffs.
- Package-specific build overrides.
- Version and source compatibility validation.
- Multiple independent modifications.
- Modification conflict detection.
- Native KAT integration.
- Modification persistence across updates.
- Portable and shareable source customisation.

---

`kitty:# cat ./kitty-diff/README.md`

Kitty Diff is a planned utility for comparing operating system configurations and software implementations.

Users will be able to compare their installation against stock Kitty, as well as compare individual packages against original upstream source.

## Intended usage

    kitty-diff system
    kitty-diff fastfetch --upstream
    kitty-diff fastfetch --gentoo
    kitty-diff fastfetch --kitty
    kitty-diff fastfetch --local
    kitty-diff first.kat second.kat

Kitty Diff will distinguish between upstream, Gentoo, Kitty and personal modifications.

Comparisons will use identifiable source baselines rather than attempting to reconstruct original source from installed binaries.

---

`kitty:# cat ./kitty-recover/README.md`

Kitty Recover is a planned terminal-based software replacement and archival utility.

If a modified application becomes unusable, Kitty Recover will retrieve a compatible standard implementation while preserving the broken implementation for manual investigation.

If KAT itself becomes unusable, Kitty Recover will independently retrieve and bootstrap a compatible standard Portage implementation.

Standard Portage will not be installed redundantly during normal operation.

## Intended recovery process

    kitty:# kitty-recover

    Identify affected software.
    Archive broken implementation.
    Retrieve standard replacement.
    Verify replacement.
    Restore package functionality.
    Report recovery archive location.

Recovery archives will retain available modified source, binaries, configuration, `.kat` files and diagnostic information.

The user remains responsible for manually debugging their broken modifications.

Internet connectivity is the user's responsibility.

Automatic network repair and dedicated offline recovery infrastructure are not planned.

---

`kitty:# cat ./configuration/README.md`

Kitty will retain a conventional Gentoo-style manual installation process.

Following installation, a planned first-boot configuration wizard will allow users to personalise the operating system.

## Configuration options

- Package management defaults.
- Binary package recommendations.
- Automatic troubleshooting policies.
- Repository discovery preferences.
- Compilation resource limits.
- Compiler preferences.
- Shell and editor selection.
- Optional software collections.
- Source modification preferences.

All configuration will remain manually editable.

A graphical installer, graphical package manager and graphical system control centre are not current project objectives.

---

`kitty:# cat ./desktop/README.md`

Kitty is intended to remain desktop-independent by default.

The standard installation will provide a minimal, development-ready environment rather than imposing an entire desktop configuration.

The creator's personal installation will be documented separately.

## Personal environment

- Hyprland.
- Kitty terminal emulator.
- Fish.
- Fastfetch.
- PipeWire.
- WirePlumber.
- Personal dotfiles.
- Native ui-soundd.

Optional metapackages will provide convenient installation of related software.

Personal configurations will not be mandatory for other users.

---

`kitty:# cat ./ui-soundd/README.md`

The existing [ui-soundd](https://github.com/svizidal-dev/ui-soundd/) project provides lightweight desktop event sound functionality.

A native implementation is planned for optional integration into Kitty.

The existing shell-script implementation will serve as the functional reference.

## Planned improvements

- Native event monitoring.
- Reduced subprocess overhead.
- Improved audio playback.
- Direct desktop IPC integration.
- Improved device event monitoring.
- Configuration hot reloading.
- Event deduplication.
- Reliable graphical-session integration.

The existing straightforward configuration philosophy will be retained.

---

`kitty:# cat ./branding/README.md`

Kitty maintains its own distribution identity and mascot.

Fastfetch branding will be integrated through package-managed configuration and system-wide assets.

The creator's personal visual configuration will be maintained separately through dotfiles.

Users remain free to modify their desktop, colours, fonts, terminal and system appearance.

---

`kitty:# tree ./roadmap`

    Legend: {
        [/] Complete / Validated
        [~] Partially implemented
        [?] Planned
        [>] Active development
        [O] Blocked
        [-] Deferred
    }

    Foundation: {
        [/] Project Identity
        [/] Project Philosophy
        [/] Git Infrastructure
        [/] Verified Bootstrap Sources
        [/] Development Documentation
        [/] Automated Storage Management
        [/] Isolated Development Environment
        [/] Automated QEMU Testing
    }

    Kernel: {
        [/] Verified Upstream Source
        [/] Downstream Source Tree
        [/] Custom Kernel Configuration
        [/] Kernel Identity
        [/] Rootless Compilation
        [/] Kernel Packaging
        [/] Module Packaging
        [/] QEMU Boot Validation
        [/] External Module Validation
        [/] ThinkPad Kernel Build
        [?] Physical Hardware Validation
    }

    KAT: {
        [/] Native Downstream Portage Build
        [/] Structured Transaction Events
        [/] Compilation Phase Reporting
        [/] Source Installation
        [/] Binary Installation
        [/] Automatic Source/Binary Selection
        [/] Binary Compatibility Validation
        [/] Approved Local Repository Fallback
        [/] Temporary Repository Activation
        [/] Interactive Binary Recommendations
        [/] Local Compilation History
        [>] Hardware-Aware Benchmark Library
        [>] Compilation Failure Diagnosis
        [>] Temporary Build Overrides
        [>] Intelligent Compilation Recovery
        [>] Automatic USE Flag Troubleshooting
        [?] External Repository Discovery
        [?] Adaptive Compilation Scheduling
        [?] Native KAT Identity
        [?] Native KAT Executable
        [?] Final Terminal Interface
        [?] Native Shell Completions
        [?] .kat Integration
    }

    Base System: {
        [/] Verified Gentoo Bootstrap Foundation
        [~] Toolchain Source Acquisition
        [~] Distribution Branding
        [?] Standalone Kitty Root Filesystem
        [?] OpenRC System Integration
        [?] Development-Ready Base Installation
        [?] First Bootable ISO
        [?] Manual Installation Validation
        [?] First-Boot Configuration Wizard
        [?] Optional Metapackages
        [?] Independent Bootstrap Generation
    }

    Kitty Source: {
        [?] Installed Package Identification
        [?] Source Archive Reuse
        [?] Source Preparation
        [?] Persistent Development Workspaces
        [?] Editor Integration
        [?] Native Compilation
        [?] Package Modification Activation
        [?] Local Modification Inventory
        [?] Modification Persistence
        [?] Self-Customisation
    }

    Kitty Application Tweaks: {
        [/] Format Identity
        [?] Formal .kat Specification
        [?] Format Parser
        [?] Modification Inspection
        [?] Automatic Modification Generation
        [?] Import / Export
        [?] Source Patch Validation
        [?] Package-Specific Build Overrides
        [?] Multiple Modification Support
        [?] Modification Conflict Detection
        [?] Native KAT Integration
        [?] Patch-Aware Package Updates
    }

    Kitty Diff: {
        [?] Stock System Comparison
        [?] Upstream Source Comparison
        [?] Gentoo Source Comparison
        [?] Kitty Source Comparison
        [?] Personal Modification Comparison
        [?] .kat File Comparison
    }

    Kitty Recover: {
        [?] Independent Recovery Wizard
        [?] Broken Software Archival
        [?] Standard Portage Bootstrap
        [?] Package Database Preservation
        [?] Standard Software Replacement
        [?] Modification Deactivation
        [?] Recovery Validation
        [?] Repaired Software Reintegration
    }

    Personal Environment: {
        [/] Mascot Selection
        [/] Personal Fastfetch Configuration
        [~] Existing ui-soundd Project
        [?] Native ui-soundd Implementation
        [?] Installed Branding Integration
        [?] Hyprland Integration
        [?] Fish Integration
        [?] Kitty Terminal Integration
        [?] Personal Metapackage
        [?] Documented ThinkPad Configuration
        [?] Personal Dotfiles
    }

    Future Development: {
        [-] Kitty Sandbox
        [-] Experimental Package Environments
        [-] Parallel Software Installations
        [-] Hardware Watchdog
        [-] System Snapshots
        [-] Unified System Diagnostics
        [-] Unified System Management
        [-] Dynamic System Optimisation
        [-] Gaming Integration
        [-] Extended Hardware Validation
        [-] ARM64 Support
        [-] Project Website
    }

---

`kitty:# cat ./development/current`

Current development is focused on completing the downstream package manager, establishing its native KAT identity and assembling the first standalone Kitty operating system.

The immediate milestone is a genuinely bootable Kitty development ISO.

The existing kernel and package manager have been validated independently within isolated environments. Full distribution integration and physical hardware validation remain outstanding.

The complete V1 specification has been established, including KAT, Kitty Source, the `.kat` format, Kitty Diff, Kitty Recover and first-boot configuration.

Features are implemented incrementally and validated before being considered complete.

---

`kitty:# cat ./development/upstream`

The upstream directory contains reference source checkouts.

Preserve upstream attribution, copyright and licence notices.

Create downstream development branches before modifying upstream source code.

Kitty retains established upstream components where they remain beneficial.

Independence is pursued where it provides practical improvements rather than as an arbitrary objective.

---

`kitty:# cat ./development/sources`

Downloaded source archives are stored under sources.

Locally generated SHA256 checksums establish file identity but do not establish upstream authenticity.

Verify release signatures using trusted upstream keys before compiling downloaded sources.

GitHub-generated source archives may omit submodules, generated files and bundled dependencies.

---

`kitty:# cat ./development/toolchain`

The latest individual upstream releases are not guaranteed to form a compatible bootstrap toolchain.

Use coherent, tested toolchain versions for system builds.

Record relevant compiler configurations, source revisions and compilation settings.

Optimisation decisions should be supported by genuine measurements where practical.

---

`kitty:# cat ./development/safety`

Never install experimental packages directly onto the development host without explicit authorisation.

Use isolated build roots, staged installations and virtual machines.

Do not extract Gentoo stage archives onto the host root.

Preserve existing working implementations before testing potentially disruptive modifications.

Do not remove source modifications, recovery archives or required development evidence during routine cleanup.

---

`kitty:# ls ./documentation`

- [Kernel engineering guide](kernel/documentation/README.md)
- [Kernel development status](docs/development/KERNEL-STATUS.md)
- [ThinkPad E14 Gen 3 hardware profile](kernel/documentation/THINKPAD-E14-GEN3.md)
- [Kitty identity and compatibility](kernel/documentation/IDENTITY.md)
- [Package manager feature matrix](docs/development/PACKAGE-MANAGER-FEATURES.md)
- [Reviewable change history](docs/development/changes/README.md)

---

`kitty:# cat ./contributing`

Kitty is a creator-led hobbyist project.

Suggestions, bug reports and appropriate source contributions are welcome through the project's established contribution mechanisms once publicly available.

Downstream modifications should have a clearly documented purpose.

Contributions should preserve upstream attribution, maintain compatibility where appropriate and include relevant testing.

Kitty is not intended to become a commercial distribution.

---

`kitty:# exit`

*Maximum control. Optional suffering.*