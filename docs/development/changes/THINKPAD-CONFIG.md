# KITTY-CONFIG-001 — ThinkPad hardware and workstation profile

- Recorded at 2026-12-13T14:15:19Z.
- Workspace commit `454bbdc8ccb892cded0c5b2ddd3815276a312ee3`.
- Old configuration `old kernel config/configs/kittybox.config` (7.3.4-gentoo). Replacement is the resolved 7.3.8 configuration for variant `2563bf05f00e5cea302b`.
- Changed files include the ThinkPad Kconfig fragment and observed module inventory, workspace-only firmware instructions, the CLI's migration/import workflow, and the EFI/NVMe guest checks.
- Dependency order is verified Linux source, migration via olddefconfig, optional localmodconfig using the recorded snapshot, explicit profile merge, strict olddefconfig and syncconfig, then build and tests. Gentoo-only symbols dropped by upstream Kconfig are recorded in base-config-migration.json.
- The [complete machine-readable record](thinkpad-config.json) preserves each original and replacement value. The [text diff](../../../build/kernel/thinkpad-audit/changes.diff) gives the Kbuild diff format.

| Change group | Technical purpose | Tradeoff and dependency |
| --- | --- | --- |
| Observed-module pruning | Remove modules that weren't observed in the laptop inventory and aren't pinned by the profile or required by Kconfig. This is the largest reduction in the build. | Hardware absent at audit can need extra modules. The explicit profile restores common controllers, USB docks, storage, networking, and fallback filesystems. |
| Built-in early boot and daily hardware | Put NVMe, ext4, FAT, input, MT7921 Wi-Fi, MediaTek Bluetooth, Ethernet, webcam, zram and virtual input in the kernel image. | Early probes need a matching initramfs firmware set. Firmware stays outside the image. |
| Recovery-sensitive modules | Keep AMDGPU, HDA/HDMI audio, SOF, ACPI video/hotkeys and USB-C roles modular. | Allows userspace to load firmware and supports changing or temporarily withholding individual drivers during diagnosis. |
| Gaming and desktop prerequisites | Retain IA32 emulation, namespaces, seccomp, futex and DMA-buf synchronization. Add mainstream controller modules and virtual input. | Userspace still supplies Steam/Proton, Vulkan and PipeWire. Physical peripheral checks outside the VM remain open. |
| Memory and portable optimization | Keep 1000 Hz, dynamic preemption, AMD P-state active mode, zram, zswap and PSI. Use standard AMD64 instruction generation and omit UBSAN and KUnit. | No FPS or latency improvement has been measured. Mitigations, BPF and module signing stay enabled. |
| Import migration | Replace the obsolete Gentoo temporary signing-key path with the Kbuild default. Record missing distro-specific settings. | Module signing uses a build-specific key, so deploy the exact matching modules and keep private keys in the ignored build tree. |

Validation used strict Kconfig resolution, the original SHA-256, an as/ld-built 32-bit executable, and a firmware presence check. The resolved config has 166 modular symbols and 2,435 enabled boolean/built-in symbols. The original has 4,860 modular and 3,068 enabled boolean/built-in symbols. These are configuration counts rather than installed module-file counts.

To roll back, select the previous kernel and its matching modules, or rebuild from the original file without the ThinkPad profile and pruning inventory. The copied base file was not modified.

## KITTY-CONFIG-002 — Stock base prerequisites

- 2026-12-13T14:24:04Z, commit `8af71da3a8eda42e19ac82b8fed6332613853e26`. Changed kernel/configs/thinkpad-e14-gen3.conf.
- Declared MODULE_SIG and MODULE_SIG_ALL as built in, and SND_HDA_CODEC_REALTEK and SND_HDA_CODEC_HDMI as modules. The imported build already resolved these exact values. Stock defconfig previously omitted them, so the signing-key and codec child requests were rejected.
- This enables the same parent features and keeps codecs modular with either starting config. The Kbuild default certificate path can generate a test key, so use the matching module set. Review the stock-profile configuration pass in its [terminal log](../../../build/kernel/thinkpad-audit/stock-profile-retest.log).
- Roll back by using the preceding imported configuration or restoring the previous fragment. The imported result remains available under its original variant hash.

## KITTY-TEST-002 — Userspace compatibility probes

- 2026-12-13T14:23:29Z, commit `67858870c7e7c98d187b17ba9a6ba31b4b98f0b4`. Changed kernel/tests/guest-init.c.
- Added guest-only seccomp inspection and an unprivileged-user-namespace syscall in a child after dropping UID/GID. This tests kernel interfaces used by Steam and Flatpak without changing host policy. The sections also exercise a real 32-bit ELF, zram, zswap, PSI and uinput. GCC warning-clean compilation passed. Runtime status is in the serial log when the VM completes.
- Roll back the test commit to use the preceding EFI/NVMe test without those two interface checks.
