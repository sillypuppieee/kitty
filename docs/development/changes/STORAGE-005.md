# Older build cleanup · 19 December 2026

The [stage 004 comparison](evidence/storage-iso-duplicates/v1-stage-004-proof.log) matched both generated files to their preserved ISO members. The balanced [preview](evidence/storage-older-builds/iso-preview.log) and [cleanup](evidence/storage-older-builds/iso-cleanup.log) agreed on 712,639,162 bytes. Free space rose from 3.83 to 4.49 GiB. [Both retained ISO checksums passed](evidence/storage-older-builds/iso-check.log).

The [transaction](evidence/storage-older-builds/iso-transaction.json) contains the restore instructions. Extract the named members from the stage 004 ISO using bsdtar and compare with the [original hashes](evidence/storage-iso-duplicates/v1-stage-004-embedded.sha256). Stage 001 has no local release ISO to verify against and remains untouched.
