# Gentoo-to-Kitty migration

The current migration command handles the package-manager transition on Gentoo. It installs the Kitty repository's tracked `sys-apps/portage` package with the `kat` executable and the compatible `emerge` entry point. The existing Portage database and settings carry forward. The development test exercised migration and independent rollback in a disposable Gentoo root. [Migration results](changes/MIGRATION-003.md)

The tested prerequisites are an amd64 Gentoo root with working Portage, an administrator-approved Kitty overlay, and the SHA-256-verified KAT source archive in Portage's configured distfiles directory. Prepare an independent stock `emerge` and `quickpkg` for recovery. The local overlay ebuild still uses Portage's Manifest to verify the source during installation.

Use the dry-run plan to review dependencies before migrating a disposable root.

```bash
scripts/portage-to-cat.sh --plan
```

An authorised apply snapshots the stock package as a native GPKG before installing KAT. The rollback command uses the independent tools to archive KAT and restore that stock GPKG. The default state directory is `/var/lib/kitty/migration`. [Rollback evidence](changes/MIGRATION-002.md)

The complete system transition still needs separate staged acceptance for the kernel and boot entry, distribution identity, and the installed Kitty tools. The current development ISO has a verified Kitty kernel and userspace and can boot independently of the Gentoo system. [V1 checkpoint](V1-CHECKPOINT.md)
