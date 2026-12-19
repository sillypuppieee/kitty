# Open V1 acceptance questions

| Area | Evidence still needed |
| --- | --- |
| Persistent installation | [QEMU disk boot and rescue passed](changes/TARGET-001.md). Physical EFI and the intended machine’s actual settings remain untested. |
| Kernel | The source ebuild reached [module preparation](changes/KERNEL-PKG-001.md). A full compile, staged install, target initramfs and physical device testing remain open. |
| Package changes | Repeat compatible and conflicting updates on real application versions. Record source identity, build overrides and the installed package after each operation. |
| Recovery | Exercise a verified remote replacement and failure cases with missing or incompatible archives. Keep credentials and private recovery payloads outside the logs. |
| Timing and providers | Obtain comparable machine measurements and broaden approved live provider tests. Distinguish measurements from imported and inferred timings. |

See the [V1 checkpoint](V1-CHECKPOINT.md) for the tested boundaries and the [next steps](MASTER-NEXT-STEPS.md) for the next run.
