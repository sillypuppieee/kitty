# Kitty kernel engineering guide

Run from the workspace root with Python 3.12 or newer on Linux. Use the upstream dependency list in Documentation/process/changes.rst from the verified source tree. The smoke runner also requires GCC with static libc, QEMU and mkfs.ext4.

```fish
kernel/scripts/kitty-kernel doctor
kernel/scripts/kitty-kernel verify
kernel/scripts/kitty-kernel toolchain check
kernel/scripts/kitty-kernel build --profile virtual-machine
kernel/scripts/kitty-kernel package --profile virtual-machine
kernel/scripts/kitty-kernel test --profile virtual-machine
kernel/scripts/kitty-kernel status --json
```

Generated source trees live under kernel/source. Kbuild writes to build/kernel/variants, temporary installs to build/staging/kernel, and package bundles to releases/kernel. Logs capture subprocess output, variant summaries and serial output. Use the same variant options with `resume` after interruption. Use fewer `--jobs` when compiler exits indicate memory pressure. `clean --dry-run` lists output variants. The numeric interactive menu uses plain text.

## Source and updates

The [pinned manifest](../manifests/upstream.json) records kernel.org release URLs, the date and archive and detached-signature digests. GnuPG verifies the decompressed tar stream. The trusted signer fingerprint comes from kernel.org. The bundled minimal key contains the primary public key and self-certified identity obtained from Greg Kroah-Hartman's GitHub public key export. Review the full upstream key for revocations and rotate the allowlist deliberately when signers change. [Kernel.org signing reference](https://www.kernel.org/signature.html)

- `update --check` queries release metadata. Add `--offline` to read the older bootstrap snapshot.
- `fetch --json > build/kernel/candidate.json` downloads and verifies the discovered archive. Add `--offline` to use the release snapshot and existing archives.
- Pass `--candidate build/kernel/candidate.json` to configure, build, package and test against a separate candidate. Review patch applicability and compare saved configurations with upstream's scripts/diffconfig.
- In the generated repository, the upstream tag preserves the import and kitty/development holds the downstream commit. Use a separate worktree and branch for experiments. Export reviewed changes to the ordered patch series. A changed or dirty source tree is rejected. Preserve that checkout in a separate location before re-importing or testing a changed series.
- Promote a tested candidate by deliberately updating the pin and tagging the reviewed commit. Keep previous verified artifacts for rollback.

## Profiles and toolchains

| Profile | Intent |
| --- | --- |
| minimal | Serial and built-in initramfs target with basic virtual filesystems. |
| virtual-machine | Minimal plus VirtIO block and network, ext4 and a modular dummy test driver. |
| generic | Upstream AMD64 defconfig plus AMDGPU, Intel graphics, storage, virtualization and networking. |
| desktop | Generic plus simple DRM and USB sound. |
| laptop | Generic plus ThinkPad, battery, suspend, USB-C and MT7921 Wi-Fi. |
| amd, intel | Laptop plus vendor-specific P-state and temperature monitoring. |
| low-memory | Generic plus zram and zswap. Configure devices and swap from userspace. |
| hardened | Generic plus memory initialization, lockdown support and module signing options. |
| gaming | Desktop plus full preemption and a 1000 Hz tick. |
| server | Generic plus bonding and VLAN support. |
| debug | Generic plus DWARF debug info and Magic SysRq. |

Use `--fragment path/to/options.conf` to add explicit settings. The CLI rejects conflicting requests and reports settings that Kconfig rejects. `--compiler clang` selects LLVM tools through Kbuild. Optional Rust requires matching upstream minimums, bindgen and enabled Kconfig dependencies. Put alternate compatible tool installations on PATH. The generic configuration targets AMD64 without host-specific compiler tuning.

The ThinkPad E14 Gen 3 audit found a Ryzen 5 5500U, AMD Lucienne graphics, an MT7921 PCIe wireless card, Realtek RTL8111 Ethernet, NVMe and AMD HDA audio. Package AMDGPU and MediaTek firmware separately. Some audio configurations need additional firmware. Keep wireless regulatory data in userspace, and include firmware in the boot initramfs only if the selected hardware needs it early.

The audited release requires GCC 8.1 or newer or LLVM 17.0.1 or newer, and GNU Binutils 2.30 or newer when using GNU linking. Rust support on x86 needs rustc 1.85 or newer and bindgen 0.71.1 or newer. The installed GCC/Binutils and LLVM versions passed upstream probes. The Rust compiler is present and bindgen was unavailable. VM and hardened configs enable x86 address randomization, strong stack protection and strict executable mappings. Production module enforcement, signing keys, trusted boot and wider hardware mitigations need platform-specific release testing.

## Packaging and verification

The development bundle contains image/config/System.map/licences, UAPI headers, modules, a prepared external-module build tree and the vmlinux symbol image. The module tree links to the prepared tree at its packaged location. Manifest and SHA256SUMS cover archive identity. The manifest also records source, toolchain, configuration, ABI and staged file digests. Kitty images and modules use the numerical upstream release. The Kitty revision and variant live in metadata. The historical suffix scheme remains available with --no-kitty-identity.

For a local cache entry, put the trusted Ed25519 public key PEM at kernel/keys/local-package.pem and the detached manifest.json.sig beside the bundle manifest. Sign the manifest with OpenSSL pkeyutl in sign mode with -rawin. Keep private keys outside the source repository. `build --mode cache` requires an exact signed match, `--mode smart` attempts cache reuse and otherwise builds, and `--mode source` uses Kbuild. The standalone packages use a workspace-specific tarball format. The [source overlay](../../repositories/official/sys-kernel/kitty-kernel) delegates source builds and module preparation to Gentoo's kernel-build eclass and can produce native GPKG packages through Portage in an isolated environment.

## QEMU and measurements

The initial userspace is a repository-owned static C program packaged into CPIO with Kbuild's initramfs tool. The guest uses a regular-file ext4 disk image attached as a read-only VirtIO block device and an isolated virtual network hub. It mounts the disk and checks a file read. The runner checks configuration, release, guest execution, memory, proc/sysfs/devtmpfs/tmpfs, virtual storage and network detection, module loading and controlled shutdown. Each run has a 120-second timeout and serial capture. The minimal profile exercises the initramfs subset. Use `--no-diagnostics` to build and test a VM without the downstream log message.

`benchmark` repeats the smoke boot three times and records elapsed time from QEMU launch through shutdown, image size and guest available memory. Use `build --upstream-baseline` and `benchmark --upstream-baseline` to collect corresponding upstream measurements. The upstream image carries an extra baseline release suffix to isolate its module ABI. Build-time estimates use measured history. Download and packaging estimates remain open. Consult [measured status](../../docs/development/KERNEL-STATUS.md) before distributing a kernel.
