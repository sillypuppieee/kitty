# Offline repository bootstrap for the Kitty live image

The repository companion provides the Gentoo profiles, eclasses, and ebuilds from commit `ed2bff5fa42317729f08c98b8b4925611f09e16c`. It uses ext4 so the Kitty 7.3.8 kernel can mount it through its built-in storage drivers. Use the matching SHA-256 receipt to verify the image before attaching it.

```bash
scripts/build/kitty-repository-disk
cd releases/iso
sha256sum --strict -c kitty-gentoo-repository-ed2bff5fa42317729f08c98b8b4925611f09e16c.ext4.sha256
```

In the live environment, identify the companion by its filesystem label and mount it read-only. This makes the Gentoo profile and ebuilds available to the packaged KAT command. Use the Kitty live shell for these commands.

```bash
blkid -L KITTY_GENTOO
mkdir -p /var/db/repos/gentoo
mount -o ro LABEL=KITTY_GENTOO /var/db/repos/gentoo
portageq get_repo_path / gentoo
kat --pretend --oneshot sys-libs/zlib
```

The companion contains repository metadata and build recipes. Package archives and source distfiles require a configured source or a suitable local cache. The snapshot is fixed to the documented revision.

The QEMU harness accepts the companion as a read-only virtio disk and runs an installation test in the guest's RAM filesystem.

```bash
KITTY_VM_REPOSITORY_DISK="$PWD/releases/iso/kitty-gentoo-repository-ed2bff5fa42317729f08c98b8b4925611f09e16c.ext4" \
  scripts/testing/kitty-iso releases/iso/kitty-development-amd64-v1-stage-005.iso
```

The complete harness passed under UEFI. It mounted the pinned repository read-only, built and installed a package linked against the installed zlib, confirmed native ownership, ran the executable, and removed the package. [Stage 004 transcript](changes/evidence/kitty-live-repository/serial.log)

On 19 December 2026, [stage 005](changes/evidence/kitty-stage005-repository/uefi.log) passed the same transaction with networking disabled. Both input checksums passed. The installed-system checks emitted missing Gentoo repository warnings before the companion was mounted. After the read-only mount, the guest checked the pinned revision, installed the test package through KAT, verified ownership, printed zlib 1.4 and confirmed the executable disappeared after removal. The companion remains separate from the ISO.
