# Open V1 acceptance questions

| Area | Evidence still needed |
| --- | --- |
| Persistent installation | [QEMU disk boot and rescue passed](changes/TARGET-001.md). Physical EFI and the intended machine’s actual settings remain untested. |
| Kernel | [Source compile, install retry and script init passed](changes/KERNEL-PKG-003.md). Fresh source GPKG deployment, the physical initramfs and device testing remain open. |
| Package changes | GNU which passed upgrade, stale change rejection and rollback. Validate scoped build settings alongside provenance. |
| Recovery | [Loopback HTTPS recovery passed](RECOVERY-HTTPS.md). Test an approved external endpoint when available. Keep credentials and private recovery payloads outside the logs. |
| Timing and providers | Obtain comparable machine measurements and broaden approved live provider tests. Distinguish measurements from imported and inferred timings. |

See the [V1 checkpoint](V1-CHECKPOINT.md) for the tested boundaries and the [next steps](MASTER-NEXT-STEPS.md) for the next run.
