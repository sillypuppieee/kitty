# STORAGE-004 Reclaim verified ISO staging duplicates

Recorded 18 December 2026 at 16:39 UTC. A claimed build directory can now seal an individual regular output file. The receipt verifies the enclosing ownership marker, the file identity and fingerprint, its preserved checksum when supplied, and the separate evidence. This allows regular generated files to be reclaimed while preserving neighbouring logs, keys, symlinks and user files.

`scripts/build/kitty-seal-iso-duplicates` verifies the retained ISO checksum, streams each named member through SHA-256, compares it with the staging output, and seals the matched files using the existing retention tool and policy. The four older verified ISO releases were the preservation evidence.

The dry run listed six files with a combined size of 2,163,019,282 bytes. The subsequent safe cleanup removed those six files. Available storage rose from 5.31 to 7.32 GiB. All four retained images passed SHA-256 verification again. The latest stage-004 initramfs, all release images, source and development evidence remain available. Thirteen retention regression tests passed.

- [Regression tests](evidence/storage-file-retention/final-tests.log)
- [Dry run](evidence/storage-file-retention/dry-run.log)
- [Exact cleanup output](evidence/storage-file-retention/cleanup.log)
- [Machine-readable storage transaction](evidence/storage-file-retention/cleanup.json)
- [Retained ISO verification](evidence/storage-file-retention/retained-iso-integrity.log)

Re-create an individual removed staging file by extracting its recorded member from the preserved ISO using `bsdtar -xOf` and comparing the recorded checksum. Retrieve this commit with `git log -1 --format=%H -- docs/development/changes/STORAGE-004.md`. Revert the code commit to roll back the individual-file receipt capability.
