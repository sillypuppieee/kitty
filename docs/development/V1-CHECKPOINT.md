# Kitty V1 development checkpoint

Updated 16 December 2026. The current development ISO, kitty-development-amd64-v1-stage-004.iso, reached a UEFI shell with both the default QEMU CPU and EPYC-v3, ran the first-boot wizard, and read the resulting settings through Portage. [Boot evidence and screenshot](changes/ISO-005.md)

| V1 area | Evidence | Remaining work |
| --- | --- | --- |
| KAT and Portage compatibility | KAT and emerge share one engine. Stock Gentoo installed the tracked KAT package and independently rolled back after a controlled engine failure. [Migration](changes/MIGRATION-002.md) | The validated migration package and live image now carry the current downstream KAT revision. |
| Package policy, timing and recovery | Compatible binary selection, approved policy and temporary recovery passed staged tests. Five actual zlib source builds validated the local timing library. [Feature matrix](PACKAGE-MANAGER-FEATURES.md) | The live AUR adapter passed. Gather comparable measurements from more machines and broaden provider coverage. |
| Kitty Source and native tweaks | Prepared workspaces, explicit tests, ordered changes, conflict rejection, rebase and package recovery passed stage checks. [Format and workflow](KAT-FORMAT.md) | Exercise compatible updates on real applications and expand build-system settings with scoped tests. |
| System and source comparisons | Versioned inventory and Git and tweak comparisons passed. [Kitty Diff](changes/DIFF-001.md) | The baseline now also tracks kernel releases, installed package build settings and registered tweaks. |
| Recovery | The migration saved the failing KAT package and restored stock Portage. [Recovery evidence](changes/MIGRATION-002.md) | Exercise recovery with more software and remote replacements. |
| First boot, minimal base and branding | OpenRC reports Kitty, and the terminal wizard writes native package-manager preferences. The matching module archive sits on the media with its checksum. [Live image](changes/ISO-005.md) | A pinned Gentoo companion mounted read-only and Portage located the repository in the guest. KAT built, installed and ran a zlib-linked package in the guest. The full harness rerun is verifying removal. [Repository companion](LIVE-REPOSITORY.md) |
| ThinkPad kernel | Release 7.3.8, compiled modules, EFI and NVMe VM checks, package integrity and AMDGPU module signature passed. [ThinkPad tests](changes/THINKPAD-TESTS.md) | Validate physical Wi-Fi, Bluetooth, suspend, brightness, HDMI audio, Vulkan and gaming, DSLR and USB, and memory pressure. |
| Release and evidence | Local checksums, machine-readable change records, raw terminal output, screenshots and downstream patches are available. | Complete remaining acceptance tests before assigning a production tag. |
