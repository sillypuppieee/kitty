# ThinkPad E14 Gen 3 AMD

The starting point is the copied 7.3.4 `old kernel config/configs/kittybox.config`, SHA-256 `5c7cf56e57f2c428b8a18de88478cf79a3467d1861651ae45eeb818ec91fab5e`. The new build uses verified 7.3.8 source. The original config and its copied build directory are retained.

| Area | Selection and purpose |
| --- | --- |
| Boot and recovery | EFI stub, GPT, NVMe, ext4, VFAT, early devtmpfs, USB xHCI/storage, generic HID and laptop keyboard/trackpad are built in. The observed root filesystem is ext4 on the SK hynix NVMe drive. |
| Daily networking | MT7921E Wi-Fi, cfg80211/mac80211, USB MediaTek Bluetooth and Realtek R8169 Ethernet are built in. Include the supplied dracut firmware fragment in the Kitty initramfs. The audited host has all nine referenced files. |
| Graphics and audio | AMDGPU is a module, with AMD display core enabled. SimpleDRM is built in for the firmware display. HDA/Realtek/HDMI and Renoir SOF stay modular to preserve driver and firmware recovery options. PipeWire and Mesa are userspace dependencies. Steam may need both 32-bit and 64-bit Mesa Vulkan libraries. |
| Laptop controls | AMD P-state with the inherited active mode, schedutil, IOMMU, suspend, battery and thermal support. ThinkPad hotkeys/backlight, ACPI video and USB-C alt mode detection remain modular. |
| Gaming | Keep 32-bit x86 execution, namespaces, seccomp and futex support. Built-in uinput, UHID and HIDRAW provide input interfaces. Xbox/rumble, Nintendo, PlayStation, Sony and Steam controller drivers remain modules. Keep the inherited 1000 Hz setting and dynamic preemption. |
| Peripherals | UVC webcam is built in. USB audio, UAS, exFAT/NTFS, DHCP/tethering interfaces and common USB Ethernet drivers remain available as modules. DSLR PTP uses a userspace camera driver such as libgphoto2 over USB. |
| Memory | zram, LZ4HC support, zswap, swap, memory cgroups and PSI are built in. Userspace chooses compression, backing swap and activation. The kernel does not set up the host's swap. |
| Pruning | Use the observed module list as pruning input, then explicitly restore controller, dock, storage, firewall and other fallback features. Remove unrelated Wi-Fi families, Intel display and Intel KVM from this profile. Keep file systems and defenses selected in the original unless explicitly reviewed. |
| Compiler | Keep standard AMD64 instruction generation so a build on a different machine remains usable and QEMU can validate the same binary. The old host-native CPU setting was cleared. Retain mitigation, module-signing and BPF support. Disable UBSAN and KUnit for this workstation profile. |

Observed identifiers include MT7921 PCI 14c3:7961, Bluetooth USB 0489:e0cd, R8169 PCI 10ec:8168, Lucienne GPU 1002:164c, an integrated UVC camera and Elantech PS/2 trackpad and TrackPoint. Lenovo lists multiple hardware configurations, so host-observed IDs drive the profile. [Lenovo platform specifications](https://psrefstuff.lenovo.com/syspool/Sys/PDF/ThinkPad/ThinkPad_E14_Gen_3_AMD/ThinkPad_E14_Gen_3_AMD_Spec.html)

Built-in device probes can race root mounting if firmware is only on the real root. The [firmware fragment](../configs/thinkpad-e14-gen3-dracut.conf) supplies the MediaTek and Realtek blobs and signed regulatory data in the initramfs. No firmware blobs are embedded in the kernel image. [Kernel firmware documentation](https://kernel.org/doc/html/v5.19/driver-api/firmware/direct-fs-lookup.html)

## Wi-Fi after installing the precompiled kernel

The ThinkPad MT7921 PCIe adapter uses the built-in `mt7921e` driver. On 21 December 2026, the user confirmed that Wi-Fi was restored on the physical laptop after rebuilding the Kitty 7.3.8 initramfs with MediaTek firmware included. Run this after installing the precompiled kernel and modules, with the target boot filesystem mounted.

```bash
sudo dracut --force --kver 7.3.8 \
  --include /lib/firmware/mediatek /lib/firmware/mediatek \
  /boot/initramfs-7.3.8.img
```

Boot Kitty 7.3.8 using that initramfs. If Wi-Fi still fails, inspect the running kernel with `sudo dmesg | grep -Ei 'mt7921|mt76|firmware'`. The supplied dracut fragment also lists the firmware needed for Bluetooth, Ethernet and regulatory data, but those devices still need independent physical validation.

Valve documents unprivileged user namespace requirements for supported Steam runtime sandbox setups. Kitty retains kernel support for them and leaves runtime security policy in userspace. [Valve Steam Runtime notes](https://github.com/ValveSoftware/steam-runtime/blob/master/doc/steamlinuxruntime-known-issues.md)

## Reproduce the build

```fish
set profile --profile thinkpad-e14-gen3 --revision 2 \
    --base-config 'old kernel config/configs/kittybox.config' \
    --module-inventory kernel/configs/thinkpad-e14-gen3.modules
kernel/scripts/kitty-kernel build $profile
kernel/scripts/kitty-kernel test $profile --screenshot
kernel/scripts/kitty-kernel package $profile
```

The ThinkPad profile uses numerical releases by default after the isolated identity VM passed. Use `--no-kitty-identity` consistently to select the previous suffix style. The OVMF guest checks EFI, an emulated NVMe device with an ext4 read, zram, zswap, PSI, uinput, and a real 32-bit ELF executable. Physical Wi-Fi was confirmed by the user after the initramfs fix. USB hardware, Bluetooth, GPU acceleration, sleep and Steam gameplay still require testing on the laptop. Build, package, test and screenshot outputs stay in the workspace.

See the [configuration change log](../../docs/development/changes/THINKPAD-CONFIG.md) for detailed before/after records.
