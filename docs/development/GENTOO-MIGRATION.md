# Gentoo-to-Kitty migration

Use a disposable amd64 Gentoo root with working Portage. The local Kitty overlay must be approved, with verified distfiles available for the packages in the plan. Keep an independent stock Portage installation with working `emerge` and `quickpkg` available outside the packages being replaced. The tested configuration uses an OpenRC stage and a pinned Gentoo repository. No host installation is required.

## Single-file userspace migration

For an existing Kitty kernel, use `releases/migration/kitty-migrate-userspace-fixed.sh`. The embedded packages match the original tested userspace bundle. On 21 December the physical host plan encountered a Portage metadata permission failure because the temporary repository was under a root-only directory. The revised wrapper allows the Portage group to traverse the temporary parent and read the repository and distfiles. The copied policy and rollback storage retain their private permissions. The user confirmed the revised plan and applied the migration successfully. [Physical installed-system verification](changes/evidence/kitty-physical-migration/installed.log) passed on 21 December 2026. Physical rollback remains untested. Keep a separate trusted copy and a full independent backup. Have bootable rescue media available. The script installs KAT, baselayout, OpenRC and Kitty tools from local manifest-checked archives. Other missing dependencies still use the configured Gentoo sources. It requires stock Gentoo amd64 OpenRC, a working Portage, an executable /var/tmp, a writable distfiles directory and the standard directory layout for repository and package policy. Existing Kitty configuration can block the transition.

From the project root, verify the receipt and review the plan in the intended disposable target.

```bash
(cd releases/migration && sha256sum --strict -c kitty-migrate-userspace-fixed.sh.sha256)
sudo bash releases/migration/kitty-migrate-userspace-fixed.sh --plan
```

Review every package, downgrade, licence and USE change. The rollout is experimental. Use `--apply` only after reviewing the plan and confirming recovery access. It requires an interactive `MIGRATE` confirmation. Use the **same file** with `--verify` or `--rollback`. Rollback prompts for `ROLLBACK` and extracts independent Portage tools from the saved stock GPKG. The matching Python interpreter and working system utilities are essential. The script leaves the kernel and bootloader alone.

The one-file path adds `/var/db/repos/kitty` and three policy files under `/etc/portage`. Rollback disables matching policy files and retains the repository, distfiles, additional dependencies and private backups. If setup stops before the recovery checksums exist, inspect the newly created files and state before retrying. This script cannot recover a machine that cannot boot.

## Developer script and optional kernel scope

```bash
scripts/portage-to-cat.sh --plan
scripts/portage-to-cat.sh --plan --system
scripts/portage-to-cat.sh --plan --kernel
```

The default replaces Portage with its Kitty build, which supplies both `kat` and `emerge`. The `--system` option adds baselayout, Kitty utilities and a branded replacement for an existing OpenRC. It does not switch init systems. The tools package owns `kitty-migrate`, Kitty Source, Kitty Diff, Kitty Recover, the preferences wizard, the ebuild and benchmark tools, and Fastfetch defaults. Generate the local source archives with `scripts/build/kitty-kat-distfile` and `scripts/build/kitty-tools-distfile`. Review the testing keywords, licences and Git dependency in Portage before proceeding.

The `--kernel` option includes `--system` and the numerical ThinkPad binary kernel. Populate its distfiles with `scripts/build/kitty-kernel-distfiles`. Review the target's installkernel hooks, boot filesystem and recovery entry before applying. The staged test disables boot manager hooks and initramfs generation. A successful package check alone cannot establish that a target disk boots.

## Apply and recover in the staged root

Replace `--plan` with `--apply` for the chosen scope and review the confirmation. Non-interactive changes require `--yes`. A new private directory under `/var/lib/kitty/migration` holds the original versions, checksummed GPKGs, status and the exact repository selections added to the world file. Protect these backups as they may include configuration and secrets. Keep the directory for recovery. A repeated apply with all targets present runs verification only.

```bash
kitty-migrate --verify
kat --pretend --update @selected
kitty-migrate --rollback --engine /recovery/bin/emerge --snapshot-tool /recovery/bin/quickpkg
```

Use the original script if the installed command is unavailable. Pass the same `--state-dir` on every call when using a custom location. Verification checks installed packages, command output, identity and, where requested, the packaged kernel image, numerical release and modules. Failure returns a nonzero status. Inspect the status file and package logs before retrying.

Rollback archives the downstream packages and uses the independent engine to restore the originals. It uses stock Portage from the verified backup to remove only the userspace selections added by migration, even if KAT's Python module is broken. Newly introduced tools are removed only when dependency resolution permits. The kernel, its selection and any additional dependencies remain in place. Boot configuration and firmware entries require separate review. See the [V1 checkpoint](V1-CHECKPOINT.md) for acceptance evidence.

## Optional Fish prompt

New userspace migrations can use `releases/migration/kitty-migrate-userspace-prompt.sh`. It preserves the verified embedded package payload and adds the [Kitty Fish prompt](../../kitty/branding/usr/share/fish/vendor_conf.d/kitty-branding.fish). The system vendor file is installed after migration and preserves any existing file at that path. Users opt in with `set -U KITTY_PROMPT 1` in Fish. Restart Fish or source the vendor file to activate it.

The prompt displays the signature at double size in Kitty terminals and normal size elsewhere. Disable it with `set -eU KITTY_PROMPT` and restart Fish. Existing installations can install the vendor file separately. The revised wrapper passed syntax, archive integrity and prompt rendering checks. A full migration using this updated wrapper remains untested.
