# ThinkPad runtime milestones

The first completed ThinkPad image retained the legacy `7.3.8-kitty.2` suffix. The image-only smoke test exercises its built-in interfaces and storage. This image is comparison evidence for the hardware decisions, separate from the numerical release build. The legacy module compilation was interrupted once the comparison image passed so the requested numerical variant could take priority.

- The test guest booted from OVMF, mounted and read the ext4 fixture on virtual NVMe, executed a real 32-bit x86 program, created an unprivileged user namespace, verified seccomp, and saw uinput, zram, zswap and memory PSI. The boot and controlled poweroff are in the [complete comparison serial transcript](evidence/thinkpad-comparison-serial.log).
- The [comparison screenshot](evidence/thinkpad-comparison.png) is the QEMU framebuffer at the passing milestone. The [exact invocation](evidence/thinkpad-comparison-command.json) and [evidence hashes](evidence/SHA256SUMS) accompany it.
- The [startup failure](evidence/thinkpad-nvme-startup-qemu.log) occurred before boot when QEMU attempted to write a snapshot under read-only /var/tmp. The retry used a dedicated workspace-only disk file.
- The [multithreaded run](evidence/thinkpad-multi-tcg-serial.log) reached guest execution and hit `Oops: int3` immediately after the scheduler clock moved to a stable clock source. The same image passed with two virtual CPUs and single-threaded TCG. No kernel config changed between those two runs. The result is consistent with the known emulation issue. [QEMU issue #4669](https://gitlab.com/qemu-project/qemu/-/work_items/4669)
- The fixture was then updated to use a non-executable stack for its 32-bit probe and include signed regulatory data from the host firmware tree when available. The compatibility workload does not test actual wireless association or physical graphics.

## Numerical release

Resolved build variant `574ab6169f36684d068e` uses the copied Kittybox config, 166 modular Kconfig entries, the Kitty boot banner, numerical kernel release 7.3.8, and the fallback hostname kitty. The full compilation was resumed after prioritizing this variant over the earlier comparison. Packaging and QEMU are chained behind compilation. The exact bundle integrity check is queued behind package creation.

See [machine-readable evidence](runtime-milestones.json) for the specific changes, validation and rollback.

At 14:53 UTC, the numerical image passed the same EFI/NVMe hardware smoke checks. It reported 7.3.8 without a suffix and fallback hostname kitty. The compatibility sysname remained Linux. The raw test confirmed both distribution metadata and secure userspace interfaces before shutdown.

- [Numerical release screenshot](evidence/thinkpad-7.3.8.png)
- [Exact numerical release serial transcript](evidence/thinkpad-7.3.8-serial.log)
- [QEMU command](evidence/thinkpad-7.3.8-command.json)
- Image SHA-256 `c5d69fe5443862ebacf44aede89c3ca43abba4eb7dd6a6230429a1d9b996f6cf`

This was an image-only milestone. Module compilation and exact bundle verification are tracked separately.

## Verified packaged release

The 7.3.8 ThinkPad variant compiled 164 module files. Its six release archives passed checksum verification and per-file index checks. The packaged image and configuration matched the completed build. The packaged AMDGPU module's vermagic identified 7.3.8 and OpenSSL verified its ML-DSA signature against the build's public signing certificate. This is integrity evidence against the exact build, separate from production signing or testing on physical hardware.

- [Final packaged screenshot](evidence/thinkpad-7.3.8-packaged.png)
- [Final packaged raw serial transcript](evidence/thinkpad-7.3.8-packaged-serial.log)
- [Final package verification](evidence/thinkpad-7.3.8-package-integrity.log)
- [Release provenance](../../../kernel/manifests/release-7.3.8-thinkpad.json)

## Physical acceptance evidence

Use the packaged 7.3.8 variant on the ThinkPad E14 Gen 3 AMD. Record the package manifest and `uname -r` with each run so the hardware observations can be tied to the tested kernel.

| Area | Evidence for acceptance |
| --- | --- |
| Wi-Fi and Bluetooth | Associate with an access point and transfer data. Pair a Bluetooth peripheral and confirm it responds. Record the bound drivers and any firmware errors. |
| Suspend and brightness | Complete a suspend and resume cycle, recover networking and input, and verify that the brightness controls change the display. |
| AMD graphics, Vulkan and gaming | Record the renderer reported by `vulkaninfo --summary`. Launch and play a Steam or Proton title and record the title, runtime version, and observed result. |
| HDMI audio and controllers | Play audio through an attached HDMI sink. Confirm input from an attached game controller and record the device class and driver. |
| DSLR and USB storage | Transfer a photo from the DSLR and verify a file read from an attached USB drive. |
| Memory pressure | Record `/proc/pressure/memory`, active swap, and the zram or zswap configuration before and during a representative workload. |

Capture raw terminal output for the command-line observations. Hardware tests requiring interaction can include screenshots of the actual result. Record unavailable equipment or workloads as pending.
