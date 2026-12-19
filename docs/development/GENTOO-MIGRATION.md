# Gentoo-to-Kitty migration

Use a disposable amd64 Gentoo root with working Portage. The local Kitty overlay must be approved, with verified distfiles available for the packages in the plan. Keep an independent stock Portage installation with working `emerge` and `quickpkg` available outside the packages being replaced. The tested configuration uses an OpenRC stage and a pinned Gentoo repository. No host installation is required.

## Review the scope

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
