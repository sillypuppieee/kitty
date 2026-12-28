# Kitty

*Maximum control. Optional suffering.*

---

`kitty:# cat ./Readme.md`

Kitty is a highly configurable, source-based operating system derived from Gentoo, developed as a personal operating system with the freedom for others to use, modify and contribute to it.

Kitty retains the underlying architecture and philosophy of Gentoo while introducing subtle improvements to package management, software modification, compilation and system maintenance.

**Kitty V1 · 21 December 2026** The [stage 005 ISO](docs/development/changes/ISO-006.md) and [persistent installation and rescue boot](docs/development/changes/TARGET-001.md) passed in QEMU. [Physical checks](docs/development/changes/evidence/kitty-physical-migration/installed.log) confirmed the userspace migration on the ThinkPad. Post-migration reboot, physical rollback and several device tests remain open. [V1 checkpoint](docs/development/V1-CHECKPOINT.md)

**In development · KAT v1.01.0-dev** KAT built GNU which from an Arch recipe and GNU Hello from a reviewed upstream release in offline QEMU guests. The latest packaged revision is r106. [Development checkpoint and evidence](docs/development/KAT-V1.01.0.md)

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

The ThinkPad E14 Gen 3 AMD ran the Kitty kernel during the physical userspace checks. Wi-Fi worked after the [MediaTek initramfs fix](kernel/documentation/THINKPAD-E14-GEN3.md). Bluetooth, suspend, brightness, HDMI audio and graphics workloads still need hardware acceptance.

---

`kitty:# cat ./package-manager/README.md`

# KAT

KAT is Kitty's native package manager, developed from a downstream implementation of Portage (currently based on Portage 3.0.84).

KAT installs `kat` as the main package command and includes a compatibility entry point for existing Portage scripts. It uses Gentoo ebuilds, eclasses, package metadata and native GPKG binary packages.

**3.0.84-r106** shows enabled `.kat` files before asking you to install and reapplies them on compatible source upgrades. [Release notes and checks](docs/development/changes/KAT-R106.md).

**3.0.84-r105** adds readable transaction plans, compiler output modes and a live build display. For a preview, run `kat -pv --output=compact app-arch/gzip`. [Release notes and test results](docs/development/changes/KAT-R105.md).

### Build output

    sudo kat -av mesa --output=auto
    sudo kat -av mesa --output=compact
    sudo kat -av mesa --output=live
    sudo kat -av mesa --output=full
    sudo kat -av mesa --output=quiet

On an interactive terminal, `auto` scrolls short builds and updates a single line in place from 100 known steps. Use `compact` for one action per line, `live` for the stationary view, `quiet` for diagnostics and essential progress, or `full` for original output. Redirected builds default to full output. Set `KAT_DEFAULT_OPTS="--output=auto --output-threshold=150 --output-scroll=auto"` in `make.conf` to change the defaults. Set `NO_COLOR=1` to disable KAT colours.

### Discover a package

Try `kat -pv firefox` to preview a native package. KAT checks active repositories and [approved optional repositories](docs/development/changes/KAT-R104.md). An approved pinned Git snapshot can be reused offline, including during updates and [resumed builds](docs/development/changes/PKG-023.md).

For missing names, the current [AUR and upstream configuration](docs/development/changes/PKG-012.md) can display metadata. A [live AUR lookup](docs/development/changes/evidence/kitty-live-providers/native.log) returned paru. The [reviewed ebuild generator](docs/development/changes/SOURCE-007.md) built a Make fixture from a pinned source archive.

### Reviewed source packages · development builds

    kitty:# kat --version
    KAT — Kitty Package Manager
    Version: v1.01.0-dev

On a development guest with an approved local catalogue, inspect a release before building it.

    kat --kat-inspect=summary hello
    kat --kat-inspect=recipe --kat-provider=upstream '=app-misc/hello-2.10'
    kat --kat-inspect=json hello
    kat --kat-provider=upstream '=app-misc/hello-2.10'

An ordinary package request still checks native repositories first. The development build reads administrator-pinned recipes and archives offline. KAT verifies the approved inputs, generates a temporary repository and hands the ebuild and dependencies to Portage. You can see the provider in the transaction and the recipe in the installed package's KAT_SOURCE file. Your existing repository and metadata settings still work. See the [setup, review and recovery guide](docs/development/KAT-MULTI-SOURCE.md).

The [GNU which test](docs/development/changes/evidence/kat-v1.01.0/upstream-which.log) took a real .kat help-text edit from 2.25 to 2.26. Kitty Source reopened the verified source, Kitty Diff showed the edit and Kitty Recover restored the stock executable and archived the patch. [GNU Hello](docs/development/changes/evidence/kat-v1.01.0/upstream-hello.log) also passed a binary reinstall and removal. AUR, Debian and Fedora recipes still need conversion work. KAT currently requires local inputs for these builds.

### Install an update

The following workflow applies to reviewed releases. The development build has no update bundle yet. The release helper checks the public version against the native source pin. New public bundles use the KAT version while legacy archives keep their revision names. The updater verifies the installed identity and checks the previous version again on rollback. [Staged r106 upgrade and recovery](docs/development/changes/evidence/kat-v1.01.0/legacy.log)

From the prepared checkout or an extracted update bundle, run `sudo ./scripts/kitty-update-kat --auto`. The updater saves a rollback package, checks the installed revision, help and a preview, and restores the prior package on verification failure. Omit `--auto` for a confirmation prompt. Run `kat --version` to view the downstream source revision.

After a new KAT revision passes validation, run `./scripts/kitty-release-kat` as the developer. It builds the GitHub archive and checksum, then automatically runs the updater using available sudo authorisation. Use `--bundle-only` for packaging alone. [Release workflow](docs/development/changes/KAT-R105.md#release-workflow).

Approved repositories still activate for a single transaction with `kat widget` or `kat widget::workshop`. [Repository configuration](docs/development/changes/KAT-R104.md#approve-a-repository-once).

## Usage

    sudo kat firefox
    sudo kat -avk www-client/firefox
    sudo kat -avuDN @world
    sudo kat --sync
    sudo kat --depclean
    sudo kat --resume

These illustrate Gentoo-style usage; not every command or real-world workload has been independently validated.

## Implemented and tested

- Native `kat` command, shell completions and `man kat`.
- Source, binary and automatic package selection, including native GPKG installation, binary compatibility checks and source fallback.
- Structured transaction journals, live compilation stages and a terminal dashboard.
- Interactive package selection when a short name is ambiguous.
- Interactive binary recommendations and hardware-aware compilation estimates with confidence information.
- Automatic activation of approved local and pinned Git repositories for short names and full package atoms.
- Approved USE, licence and testing-keyword corrections; explicit user policy is respected.
- Package-scoped compiler, optimisation, linker and make-job settings.
- Adaptive source-job scheduling, bounded memory-pressure retries and an approved compiler fallback.
- Active .kat modifications applied during normal source builds, with baseline checks and compatible carry-forward on upgrades.
- External provider metadata discovery and reviewed ebuild generation.

See the [feature matrix](docs/development/PACKAGE-MANAGER-FEATURES.md) and [change records](docs/development/changes/README.md) for evidence and limitations. Tests primarily cover isolated fixtures rather than a complete desktop workload.

## Still in development

- Broader real-world dependency, update and third-party compatibility testing.
- ThinkPad compilation measurements and a real hardware timing corpus.
- KAT v1.01.0 provider coverage, mixed dependency graphs, source resume, world updates and release validation.
- More comprehensive recovery, progress reporting and shell completions.
- Wider migration testing, including physical reboot and independent rollback.

Automation remains optional and independently configurable. KAT must not bypass package integrity, dependency or user policy checks.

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

KAT uses local measurements and approved timing datasets to estimate source work. It shows an unknown estimate when measurements are missing. [Timing evidence](docs/development/changes/PKG-020.md).

Binary packages must satisfy the relevant compatibility requirements before being recommended.

---

`kitty:# cat ./kitty-source/README.md`

Kitty Source is a native software modification framework for preparing, editing, building and restoring packages through Gentoo's existing build infrastructure.

The staged implementation can identify an installed package, prepare its repository source in a Git workspace, export a source modification, build a native GPKG and activate it after saving a package backup.

## Example workflow

    kitty-source prepare category/package --workspace work
    kitty-source edit --workspace work
    kitty-source export category/package --version VERSION --repository REPO --workspace work --output change.kat
    kitty-source inspect change.kat
    kitty-source build change.kat --output-dir build-result
    sudo kitty-source apply build-result --backup-dir backup

Substitute the actual package, version and repository. Stage new source files in Git before exporting. The prepared repository source may differ from the source originally used to build an installed package.

## Persistent modifications

    sudo kitty-source enable change.kat
    kitty-source list
    sudo kitty-source disable category/package

Preview a reinstall with `sudo kat --pretend --oneshot app-misc/fastfetch`. Look for **KAT local modification**, the registration path and **Reapply** or **Carry forward**. With `--ask` this appears before the confirmation prompt. Private files need administrator access for a full preview.

Once enabled, KAT uses the saved .kat automatically for source reinstalls and compatible upgrades from the same repository. KAT checks the prepared source before compiling. If the patch conflicts or an installed modification has lost its registration, KAT stops the replacement. Keep the original file and use `kitty-source rebase` to prepare a separate copy for review when needed. [Compatibility rules](docs/development/KAT-FORMAT.md#active-modifications).

The KAT updater saves a copy of `/etc/portage/kitty-modifications/` alongside its rollback package and compares the directory after the upgrade.

Self-customisation has also been exercised: an isolated KAT package was modified, built, installed and restored. This did not replace the live system's package manager.

See the [format and workflow specification](docs/development/KAT-FORMAT.md).

---

`kitty:# cat ./formats/kat`

# Kitty Application Tweaks

`.kat` is Kitty's native package **modification** format. It is not a binary package format: Gentoo GPKG remains the native binary packaging format.

Version 1 is a UTF-8 TOML document containing an exact package version, repository, prepared Git tree identity and either a unified source patch or validated package-scoped build overrides.

An illustrative override-only document (replace the example baseline with the actual prepared Git tree identity):

    [kat]
    format = 1
    name = "Custom build preferences"

    [package]
    atom = "app-misc/example"
    version = "1.0"
    repository = "gentoo"
    baseline = "0000000000000000000000000000000000000000"

    [build]
    compiler = "gcc"
    optimization = "1"
    linker = "bfd"
    make_jobs = 3

Use `kitty-source export` to generate real bundles. Text modifications use a unified Git diff in `patch.unified`.

## Implemented

- Versioned parsing, inspection, export and import.
- Exact source baseline and package compatibility checks.
- Optional source archive digests.
- Package-scoped compiler, optimisation, linker and make-job overrides.
- Ordered source modifications, package-specific USE overrides and installed GPKG provenance.
- Explicit conflict reporting and non-destructive cross-version rebase checks.
- Preservation of modification files during recovery.

Use `kitty-source enable change.kat --order 10` to register a numbered tweak. A conflicting patch needs review against the new source.

A valid patch is not proof that modified source code is safe. Review third-party modifications before applying or compiling them.

[Read the formal v1 format specification](docs/development/KAT-FORMAT.md).

---

`kitty:# cat ./kitty-diff/README.md`

Kitty Diff provides read-only comparisons of versioned system inventories, prepared Git workspaces and validated .kat documents.

The comparison fixtures cover added, removed and changed packages, tracked configuration hashes, source changes and modification differences. Home directories are excluded from system inventories, and configuration contents are represented by hashes rather than copied into comparison reports.

    kitty-diff --help

Comparisons require an identifiable matching baseline. Inventories also record kernel releases, registered tweaks and installed build settings. Automatic baseline acquisition and broader ownership audits remain open.

[Implementation and test evidence](docs/development/changes/DIFF-001.md).

---

`kitty:# cat ./kitty-recover/README.md`

Kitty Recover archives a modified implementation and restores a compatible standard package without unnecessarily discarding the user's development work.

Staged tests have restored an original executable from a local GPKG while preserving modified package data, source and .kat files. Recovery can also archive and deactivate a registered modification after a successful replacement.

A separate test deliberately broke the KAT command and used an isolated pristine Portage engine to archive and restore a package using the existing package database. This does not require a second permanently installed package manager.

    kitty-recover --help

Recovery currently covers package payloads and available development artifacts, not an entire filesystem snapshot, service state or user data.

Replacing and registering a broken system-wide package manager, public network recovery and full offline disaster recovery still need validation. [Pinned loopback HTTPS recovery](docs/development/changes/evidence/kitty-remote/verified.log) passed with Git.

- [Package restoration evidence](docs/development/changes/RECOVERY-001.md)
- [Temporary stock Portage recovery evidence](docs/development/changes/RECOVERY-002.md)

---

`kitty:# cat ./configuration/README.md`

Kitty is intended to retain a conventional Gentoo-style manual installation process.

The initial `kitty-config` terminal preference wizard is implemented and tested in an isolated stage. It previews or writes KAT package mode, progress, recovery and binary recommendation preferences while preserving unrelated make.conf settings.

    kitty-config --help

The [first-boot wizard](docs/development/changes/ISO-004.md) also ran in QEMU. More compiler and resource preferences, shell and editor selection, and optional software collections remain development goals. All configuration should remain manually editable.

A graphical installer, graphical package manager and graphical system control centre are not current project objectives.

[Configuration implementation and evidence](docs/development/changes/CONFIG-001.md).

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

`kitty:# cat ./docs/development/FASTFETCH-BRANDING.md`

Kitty maintains its own distribution identity and mascot.

Kitty packages the [Fastfetch configuration](kitty/branding/etc/fastfetch/config.jsonc) and [mascot](kitty/branding/usr/share/kitty/kitty-mascot.txt) from the system branding tree. A separate Kitty-native system information application is also planned.

The creator's personal visual configuration will be maintained separately through dotfiles.

Users remain free to modify their desktop, colours, fonts, terminal and system appearance.

---

`kitty:# tree ./roadmap`

    Legend: {
        [/] Implemented / tested in documented scope
        [~] Partially implemented or validated
        [?] Planned / not yet validated
        [>] Active development
        [-] Deferred
    }

    Foundation: {
        [/] Project Identity and Philosophy
        [/] Git Infrastructure
        [/] Verified Bootstrap Sources
        [/] Development Documentation
        [/] Isolated Builds and QEMU Testing
    }

    Kernel: {
        [/] Verified Upstream Source and Downstream Build
        [/] Custom Configuration and Identity
        [/] Rootless Compilation and Packaging
        [/] QEMU Boot and External Module Validation
        [/] ThinkPad Kernel Build
        [~] Physical ThinkPad Checks and Wi-Fi
    }

    KAT: {
        [/] Native Downstream Engine and Executable
        [/] Portage Script Compatibility
        [/] Source / Binary / Automatic Installation
        [/] GPKG Compatibility and Source Fallback
        [/] Structured Events and Terminal Dashboard
        [/] Interactive Binary and Package Selection
        [/] Approved Local Overlay Fallback
        [/] Pinned Optional Repository Snapshots
        [/] Approved USE / Licence / Keyword Policy
        [/] Package-Scoped Toolchain and Job Settings
        [/] Adaptive Scheduling and Bounded Recovery
        [/] Active .kat Integration
        [~] Hardware-Aware Compilation Estimates
        [~] External Provider Discovery and Ebuild Generation
        [~] Broader Portage Compatibility
        [/] Bash, Fish and Zsh Completions
        [/] ThinkPad Userspace Migration
        [>] Multi-source Package Integration · v1.01.0-dev
    }

    Base System: {
        [/] Verified Gentoo OpenRC Bootstrap Foundation
        [/] Bootable amd64 Development ISO
        [/] QEMU UEFI Boot and Checksum Validation
        [/] Native Tool Entry Points on Live Media
        [/] First-Boot Preferences in QEMU
        [/] Installed Distribution Branding
        [~] Physical Migration and Device Checks
        [?] Secure Boot Validation
        [/] Persistent VM Installation and Rescue Boot
        [?] Physical Post-Migration Reboot and Rollback
        [?] Optional Metapackages
        [?] Independent Bootstrap Generation
    }

    Kitty Source and .kat: {
        [/] Installed Package Identification and Preparation
        [/] Prepared Git Workspaces and Editor Integration
        [/] Version 1 Format / Import / Export / Inspection
        [/] Native GPKG Build / Activation / Backup
        [/] Ordered Active Modifications and GPKG Provenance
        [/] Exact Baseline and Conflict Checks
        [/] Package-Specific Build Overrides
        [/] Explicit Cross-Version Rebase Checks
        [/] Isolated KAT Self-Customisation and Restoration
        [/] Compatible Source Upgrades and Reinstalls
        [~] Manual Conflict Review and Broader Build Overrides
    }

    Kitty Diff and Recover: {
        [/] Versioned System / Git / .kat Comparisons
        [/] Local GPKG Archival and Restoration
        [/] Preservation of Modified Source and .kat Files
        [~] Recovery with Temporary Stock Portage
        [?] Automatic Source Baseline Acquisition
        [/] Temporary Stock Engine and Disposable Userspace Rollback
        [?] Physical Package Manager Recovery
        [~] Loopback HTTPS Recovery and Public Endpoint Testing
    }

    Personal Environment: {
        [/] Mascot Selection
        [/] Personal Fastfetch Configuration
        [~] Existing ui-soundd Project
        [?] Native ui-soundd Implementation
        [/] Installed Fastfetch Assets and Mascot Rendering
        [?] Standalone Kitty System Information Tool
        [?] Personal Desktop / Shell / Dotfile Integration
    }

    Future Development: {
        [-] Kitty Sandbox
        [-] Experimental Package Environments
        [-] Parallel Software Installations
        [-] Hardware Watchdog
        [-] System Snapshots
        [-] Unified System Diagnostics and Management
        [-] Dynamic System Optimisation
        [-] Gaming Integration
        [-] Extended Hardware Validation / ARM64
        [-] Project Website
    }

---

`kitty:# cat ./development/current`

## Development checkpoint · 28 December 2026

Kitty V1 completed its documented milestones on 21 December. See the [acceptance record](docs/development/V1-CHECKPOINT.md) for the scope of each test. The ThinkPad userspace checks verified Kitty identity, kernel, OpenRC, baselayout, KAT and installed branding. The [Fastfetch tweak](docs/development/changes/evidence/kitty-fastfetch-272/summary.log) rendered the native logo. The optional Fish prompt has a separate test history.

### Remaining validation

- Confirm reboot and rollback on the physical target, then exercise the remaining device checks.
- Broaden real application, timing, provider and recovery tests.
- Complete the production release audit before assigning a production tag.

### In-place Gentoo migration

The migration tool preserves the installed package database, configuration and package selection while replacing Portage with KAT under the same package identity. The disposable test restored stock userspace after a controlled KAT failure and retained both kernels. The physical ThinkPad successfully completed userspace migration. Physical rollback remains unverified. [Migration scope and prerequisites](docs/development/GENTOO-MIGRATION.md)

See the [ISO tooling evidence](docs/development/changes/ISO-002.md), [bootstrap status](docs/development/BOOTSTRAP-STATUS.md) and [package manager feature matrix](docs/development/PACKAGE-MANAGER-FEATURES.md).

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
- [.kat format and source workflows](docs/development/KAT-FORMAT.md)
- [Bootable development image and tooling](docs/development/changes/ISO-002.md)
- [Bootstrap status](docs/development/BOOTSTRAP-STATUS.md)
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
