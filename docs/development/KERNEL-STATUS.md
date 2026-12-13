# Kitty kernel status

Initial development checkpoint, 13 December 2026.

| Area | Result |
| --- | --- |
| Source trust | Linux 7.3.8 archive verified with Greg Kroah-Hartman's kernel.org fingerprint. Gentoo stage3 and its signed DIGESTS verified independently with the installed release key. |
| Git and patch | Imported pristine upstream tag and a separate Kitty branch. Applied and built the boot diagnostic patch. |
| Configuration | Validated stock AMD64-derived fragments for generic, desktop, laptop, gaming, low-memory, hardened, server, debug, AMD and Intel. Also validated minimal and VM profiles. |
| Toolchain | GCC 16.2.1 and Binutils 2.47 compiled the VM kernel. Clang 22.1.8 passed VM configuration. |
| Compilation | Built Linux 7.3.8-kitty.1 with five jobs. Initial clean image and modules completed in about 230 seconds. An incremental resume completed in 4.6 seconds and produced an image matching the packaged SHA-256. |
| Packages | Staged image, debug, module, module-development and exported header archives. SHA256SUMS verified for all five. An external test module built with the packaged module-development tree and had matching vermagic. |
| Boot | Confirmed QEMU TCG boot, serial output, release, PID 1, memory, filesystem checks, VirtIO ext4 mount and file read, network interface enumeration, module load and poweroff. Confirmed the diagnostic marker is present in the enabled boot and absent in a separately compiled disabled boot. |
| Performance | The median for three equivalent TCG runs was 1.42 s for Kitty and 1.57 s for the upstream comparison. Both images were 4,031,488 bytes. The timing includes emulator startup, guest checks and shutdown. Three runs are insufficient to infer a performance change. |
| Local cache | Tested signature acceptance and rejection of unsigned, corrupt and incompatible bundles with an ephemeral Ed25519 key. |
| Gentoo | Initial EAPI 8 source overlay and distfile Manifest. Shell syntax, patch parity and the isolated signature phase passed. The full Portage unpack command stalled inside the isolated root and was interrupted. Native build and GPKG lifecycle remain open. |
| Update | Verified offline discovery, fetch/reuse and candidate configuration from the verified snapshot. Direct DNS prevented live kernel.org fetch testing. |
| Release | Local development candidates only. Stable tagging and production signing are pending. |

## Provenance and inventory

- Pristine Git commit d289ca2f63765ef56ae39e79ca66cb92b980cfff is tagged upstream/v7.3.8. Kitty's patch commit is edde14f542f898ff4e43089b651c60f8de3867d8 on kitty/development.
- Linux archive SHA-256 is 92e118f37ec9971bb20f91144cc5907fac4af7899f60109681ce2462e0e22eec. The exact URLs and detached signature hash appear in the [source pin](../../kernel/manifests/upstream.json).
- The Gentoo AMD64 OpenRC stage3 is dated 6 December 2026. Its archive SHA-256 is 96b41a94054de38082c7e39292c26d50a9854d130f472bc28b001646338009b5 and matches the signed checksum. Stage3 signer fingerprint is 534E4209AB49EEE1C19D96162C44695DB9F6043D.
- The [inventory](../../kernel/manifests/inventory.json) includes the existing source archives, manifests, and nested Git repositories including Gentoo, Portage, Catalyst, Yay and Paru, with branch and commit identities. The original reference checkouts had clean status. The root metadata mount did not expose a Git repo. Compression checks passed on 62 archives. Other archive hashes are local records. Existing compiler downloads are independent source releases whose joint compatibility has not been established.
- The existing tar-1.35.tar.xz.part is incomplete by filename and has a separately downloaded complete candidate. Keep both until an explicit cleanup decision. No exact SHA-256 duplicates appeared in the bootstrap inventory.
- Read-only host inspection confirmed the ThinkPad E14 Gen 3 with Ryzen 5 5500U, 12 logical CPUs, approximately 6.6 GiB RAM, configured zram and swap, and approximately 27 GiB free at the initial audit. QEMU 11.1.2 is installed and /dev/kvm was absent.

## Commands and evidence

```fish
kernel/scripts/kitty-kernel inventory --check-archives --json
kernel/scripts/kitty-kernel verify --json
kernel/scripts/kitty-kernel fetch --offline --json
kernel/scripts/kitty-kernel update --check --offline --json
kernel/scripts/kitty-kernel build --profile virtual-machine --jobs 5 --json
kernel/scripts/kitty-kernel package --profile virtual-machine --json
kernel/scripts/kitty-kernel test --profile virtual-machine --json
kernel/scripts/kitty-kernel benchmark --profile virtual-machine --json
python3 kernel/tests/check-profiles.py
python3 kernel/tests/check-cache.py releases/kernel/7.3.8-kitty.1/00dfcea641098cf31950
```

The initial record classified Kconfig-generated files as incremental build artifacts. The code and the three clean image build records now use actual build state.

The exact enabled VM variant is 00dfcea641098cf31950. Its config SHA-256 is 7c4127be049f96f314e989e6b08bd3697d6796443c111aef17acf6a7fa60c430.

- [Build record](../../logs/kernel/131226/13-47-24-g2ltwan_/build.json) and [compiled image](../../build/kernel/variants/00dfcea641098cf31950/arch/x86/boot/bzImage).
- [Package manifest](../../releases/kernel/7.3.8-kitty.1/00dfcea641098cf31950/manifest.json) and [archive checksums](../../releases/kernel/7.3.8-kitty.1/00dfcea641098cf31950/SHA256SUMS).
- [Enabled diagnostic serial log](../../logs/kernel/virtio-ext4-00dfcea641098cf31950/serial-1.log), [comparison benchmark and local release record](../../kernel/manifests/release-7.3.8-kitty.1.json), [disabled diagnostic serial log](../../logs/kernel/virtio-ext4-4beaf77505409b455fc5/serial-1.log), and [first failed boot](../../logs/kernel/131226/13-52-19-iokbj4we/serial-1.log). That boot hit an AVX instruction in the host-built static libc. The runner uses the TCG max CPU model to provide the required guest instruction support.
- [Profile checks](../../logs/kernel/profile-validation.log), [configuration rejection checks](../../logs/kernel/config-rejection.log), [Clang checks](../../logs/kernel/profile-clang.log), [module-development check](../../build/kernel/audit/extmod.log), [Portage signature phase](../../build/portage/audit/isolated-signature-phase.log) and [signed cache check](../../logs/kernel/cache-validation.log).

## Workspace changes

- README.md and .gitignore reference the new tooling and exclude generated nested source trees and local cache trust material.
- kernel/scripts/kitty-kernel adds the build, source, resource, configuration, package and test commands.
- kernel/configs/*.conf supplies 12 composable profiles. kernel/patches/series and kernel/patches/diagnostics/0001-boot-release-marker.patch define the kernel delta.
- kernel/keys/gregkh.gpg and kernel/manifests/{inventory,upstream,release-7.3.8-kitty.1}.json record source trust material and provenance.
- kernel/tests/{check-cache.py,check-profiles.py,guest-init.c} implement acceptance checks and guest PID 1.
- kernel/documentation/README.md and the five KERNEL documents under docs/development explain usage, decisions, status, issues and continuation.
- repositories/official/{metadata/layout.conf,profiles/repo_name,profiles/categories,sys-kernel/kitty-kernel} defines the initial Portage overlay.
- Generated sources, logs, build products and local release bundles live under kernel/source, build, logs/kernel and releases/kernel.

## ThinkPad and identity checkpoint

[ThinkPad profile and workload decisions](../../kernel/documentation/THINKPAD-E14-GEN3.md), [Kitty identity compatibility](../../kernel/documentation/IDENTITY.md), and [atomic history with per-symbol logs](changes/README.md) cover the later hardware and identity work. Numerical releases are now the Kitty default. Older suffix-bearing examples describe archived comparison builds. The original verification, benchmark, and package results remain reference evidence for the earlier release.
