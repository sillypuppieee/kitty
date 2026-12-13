# KITTY-STORAGE-001 — Release capacity and relocation

Recorded 13 December 2026 at 14:52 UTC. The workspace was on internal NVMe ext4. An earlier snapshot showed 8.8 GiB free. After reclaiming about 3.9 GiB from three regenerable linker intermediates in the superseded comparison build, the monitoring baseline was about 11 GiB. The comparison image, debug image, config, source, screenshot and serial evidence were kept.

The [live disk record](../../../build/kernel/thinkpad-audit/storage-monitor.tsv) samples filesystem-available bytes every 15 seconds while the numeric image, modules, staging and checks run. The package preflight sums the exact build's module and vmlinux input sizes, budgets for staging plus archived files, and records free space and its estimate in a package-run storage.json. It stops before copying artifacts if the available capacity falls below the estimate. Portage remains a separate phase and is on hold.

| Path | Approximate space at audit | Classification |
| --- | --- | --- |
| build/kernel/variants/574ab6169f36684d068e | 6.3 GiB | Active numeric ThinkPad build. Keep in place. |
| build/kernel/variants/2563bf05f00e5cea302b | 2.9 GiB | Inactive comparison output. Candidate for relocation after preserving its test evidence and boot image. |
| build/kernel/variants/79bc1e9ddf33ac47edb1 | 145 MiB | Inactive interrupted identity trial, superseded by the hostname-corrected build. Candidate for relocation. |
| build/kernel/variants/00dfcea641098cf31950, 4beaf77505409b455fc5, 93d5b4d7e15d959eceab, 17dbd2e53d94fdf4e679 | About 1.1 GiB together | Inactive, successful earlier VM and benchmark outputs. Package bundles and evidence are separate and remain protected. |
| old kernel config/build | 1.8 GiB | Original user backup. Keep unchanged. |
| kernel/source, releases/kernel, logs/kernel, docs/development/changes | Protected | Signed-source trees, source modifications, release artifacts and development evidence. |

There was no mounted external storage in the audit. The directories /mnt/artix and /mnt/recovery were directory entries, with no separate mount reported there. Confirm a destination is the intended distinct device before copying. Prefer a filesystem preserving Linux permissions and symlinks. For exFAT or another archive-only destination, save a permission-preserving tar archive and verify its SHA-256 on the destination. Restore an archived Kbuild output to its original absolute path before resuming to keep generated dependency paths consistent.

For a verified mounted external Linux filesystem, a dry-run for the inactive comparison directory can be done with `rsync -aHn --sparse --checksum --itemize-changes` from that directory to a new destination. Verify an actual copy with a second checksum dry-run before considering any local cleanup. No external copy was started.

## KITTY-STORAGE-002 — Permanent retention policy

Commits 04ecad3c7280092bbc30c55864452047f4ce1c6f and 4937fec797a954199ddd40286dd4e45f181617e2 implement the policy and receipt safeguards. Previously the workspace only listed build variants and retained them. The new tools use explicit claims and validated receipts, hashed external evidence, filesystem identity and active-build locks. Eight tests passed against disposable directories, including positive removal, active locks, modified evidence, same-size changes, signing keys, symlinks, unclaimed paths and refusal to archive to the same filesystem. [Test evidence](evidence/retention-tests.log)

New kernel builds check pressure before starting. A successful package-backed kernel test can seal the three known regenerable linker intermediates, leaving the image, config, debugging package, module tree, signing keys and external evidence intact. The normal Balanced policy reclaims these under the 15 GiB threshold. The policy is in AGENTS.md for all future subsystem entry points. The archive workflow has no mounted external destination to test here.

## Completed release and cleanups

The final ThinkPad kernel, modules, package archives and VM evidence were verified. The [capacity samples](evidence/thinkpad-storage-monitor.tsv) reached 5.16 GiB available during packaging. After successful verification, the automatic retention hook reclaimed 3.90 GiB of linker scratch while preserving the built kernel, modules, package, original and resolved configs, signing key, source and evidence. It also reclaimed linker scratch from a revalidated earlier VM bundle. The explicitly verified temporary copy of the packaged AMDGPU module was reclaimed after its byte-for-byte identity was established against the released manifest.

The old detached upstream benchmark-only checkout was clean, used the canonical repository's Git storage, and referenced exactly the signed upstream commit. It was retired using Git's worktree command after checking its saved result and serial logs. The canonical upstream tag, Kitty source trees, generated benchmark image and benchmark evidence remain. The checkout can be recreated by the benchmark command.

No external storage was mounted and no relocation was started. The measured kernel build output, estimated packaging space, expanded Gentoo stage and separate source checkout would jointly exceed available capacity with the configured reserve. Portage development remains paused.

## KITTY-STORAGE-003 — Reclaim redundant kernel files

On 13 December 2026, available space increased from **12.52 GiB to 18.32 GiB**, a gain of **5.81 GiB**. The normal retention audit reported no eligible candidates. This explicit cleanup selected two completed kernel outputs and ran under the kernel pipeline and workspace locks.

| Before | After |
| --- | --- |
| Detached identity checkout at `kernel/source/linux-7.3.8-identity-409e239ecf2f` | Clean checkout retired through Git. Exact commit `7a1b76d1ad1f1a76797d9b79ba53b2a60be2b6e1` retained on `kitty/retained-identity-409e239ecf2f` in the canonical source repository. |
| Comparison output `2563bf05f00e5cea302b` and final output `574ab6169f36684d068e` retained compiled object files | Removed 4,359 and 5,756 generated ELF `.o` files respectively, each with a corresponding Kbuild command file. Excluded certificate assets. |
| `old kernel config/build/.config` and `old kernel config/configs/kittybox.config` held identical bytes | Removed the redundant build copy. The original imported configuration, the distinct baseline and the distinct `.config.old` remain available. |

This trades incremental rebuild speed for space. Run the original Kbuild targets with their saved configuration and toolchain to regenerate the compiler objects. The normal identity build re-creates its worktree from the saved patch series. The retired checkout's exact source also remains accessible through the retained Git ref. To restore the duplicate configuration at its original path, copy `old kernel config/configs/kittybox.config` to `old kernel config/build/.config`.

All six final release archives passed `sha256sum -c SHA256SUMS`. The retained boot and debug images, configurations and serial evidence matched the hashes recorded before cleanup. No upstream archives, signing keys, compiled modules, release packages or test evidence were removed. The reclaimed space clears the earlier 16.5 GiB Portage staging estimate at measurement time. Recheck before starting the staged installation.

[Machine-readable inventory and hashes](evidence/storage-003/cleanup.json) · [Raw cleanup output](evidence/storage-003/terminal.log) · [Post-cleanup checks](evidence/storage-003/verification.log)
