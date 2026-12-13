# Kitty engineering instructions

Preserve signed source archives, pristine upstream Git references, Kitty patches, and user edits. Do development and testing without privileges and inside this workspace. Use staged installs and VM tests. Keep the host kernel, bootloader, EFI partition, swap configuration, and package database outside development operations.

## Storage and retention

Use tools/kitty-clean for a read-only audit or an eligible-artifact cleanup. The policy in config/storage.toml sets the thresholds and profiles. Record the estimated peak for new subsystem builds. Under the configured reserve, prioritize recovery and do not start an additional large build. Keep ongoing compilation and its source, signing keys, configs, outputs, and logs protected.

- Keep canonical source checkouts and source changes in Git. Share Git object storage through worktrees where practical and use independently named out-of-tree build directories.
- Claim a new generated directory under build with kitty-clean --claim build/<subsystem>/<variant> --subsystem <subsystem> --kind <kind> before populating it. Keep the shared kitty_storage.locked workspace lock held for non-kernel build lifetimes so cleanup cannot race an active build. The kernel uses its own pipeline lock.
- Seal verified, reproducible outputs. Keep commands, source identity, original and resolved configs, full test and compilation logs, documentation, package checksums, and any needed benchmark, screenshot and debug evidence in separate locations. Receipts require explicit preservation evidence.
- Keep user files, development evidence, release or recovery packages, source modifications, and signing keys. An unclaimed or ambiguous path requires a separate approval decision. Do not infer cleanup eligibility from age or directory name.
- Run kitty-clean --dry-run to review candidates. kitty-clean --safe follows the configured retention policy and writes permanent audit records. Use --archive --destination only with explicit approval for that destination.
- Apply this policy to kernel, Portage, toolchain, repository, installer and future subsystem dossiers. No Portage build phase starts until its estimated peak fits the available filesystem capacity.
