# Next V1 acceptance work

1. Use the [current checkpoint](V1-CHECKPOINT.md) to select verified inputs. Audit free space with `tools/kitty-clean --dry-run`. Record peak storage before claiming a fresh variant and hold the workspace lock for the build.
2. [Persistent VM acceptance passed](changes/TARGET-001.md). Test the one-file migration on a disposable clone matching the intended hardware and package configuration before any physical switch.
3. Exercise a compatible update and a rejected conflict on a real application with a registered tweak. Compare installed provenance with the saved baseline and restore from an independent archive.
4. Continue [package manager measurements and recovery](PACKAGE-MANAGER-NEXT-STEPS.md) and [kernel validation](KERNEL-NEXT-STEPS.md). Record physical tests separately.

After each group, retain raw evidence, update the [matrix](FEATURE-MATRIX.md) and checkpoint, and commit the tested changes locally.
