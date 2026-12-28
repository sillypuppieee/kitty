# KAT v1.01.0-dev · Multi-source package integration

[User guide](KAT-MULTI-SOURCE.md) · [Guest procedures](changes/evidence/kat-v1.01.0/README.md) · [Machine-readable checkpoint](changes/KAT-V1.01.0.json)

The [baseline](changes/evidence/kat-v1.01.0/baseline.log) is Kitty r106, Portage 3.0.84. The first README reconciliation is the commit immediately after that baseline. The independent native history adds [public identity](../../kitty/package-manager/patches/0030-kat-public-version.patch) and [reviewed source integration](../../kitty/package-manager/patches/0031-reviewed-source-candidates.patch). Both patches reproduce the [native tree exactly](changes/evidence/kat-v1.01.0/replay.log). The [rebuilt stage](changes/evidence/kat-v1.01.0/identity.log) reports v1.01.0-dev. Numeric comparison puts a development build before the matching final version.

## What the tests establish

| Source | Inputs and translation | Native lifecycle |
| --- | --- | --- |
| Gentoo and approved overlays | Existing resolver, short names and pinned snapshots | [Six comparisons](changes/evidence/kat-v1.01.0/resolver.log) and [staged update, resume and output checks](changes/evidence/kat-v1.01.0/staged.log) passed |
| Arch | Pinned official which PKGBUILD, static configure and make phases, BLAKE2b and SHA-256 | [2.23 to 2.26](changes/evidence/kat-v1.01.0/arch-which.log) installed, executable, ownership, receipt and GPKG passed. Further Arch update pending |
| Approved upstream | Pinned GNU release and administrator descriptor | [Hello 2.10](changes/evidence/kat-v1.01.0/upstream-hello.log) ran, entered world, reinstalled from GPKG and unmerged. [GNU which](changes/evidence/kat-v1.01.0/upstream-which.log) upgraded 2.25 to 2.26 with a live .kat edit, then restored 2.25 with the edit archived |
| AUR | Live metadata. Restricted paired .SRCINFO and PKGBUILD parser. paru refused for unsupported options, hello offered MD5 only | Installation and update unverified |
| Debian | [Signed release verification](changes/evidence/kat-v1.01.0/debian-signature.log), Sources.xz and archive pins. Hello requires Debian patches and debhelper rules | Translation blocked, no installation |
| Fedora | Static spec subset. Real which macros and patches require manual translation | Installation and update unverified |

[Provider review](changes/evidence/kat-v1.01.0/provider-review.log) records the actual refusals. The local approval digest binds the reviewed inputs, generated ebuild, dependency mappings and Manifest. Administrator approval is required before publication. Old records continue to work. A temporary overlay and read-only distfile directory feed the existing native resolver. An installed KAT_SOURCE receipt binds reuse to the same recipe. The cache and approval must remain available to reopen the source. Builds use the normal Portage account and isolation features.

Offline bounds are 64 policy entries, 96 requests, ten graph levels, 16 generated versions, 32 MiB per archive, 64 MiB expanded per archive, 10,000 members and 128 MiB of compressed archives per transaction. The native solver handles keyword, licence, mask and dependency decisions. The development renderer targets ~amd64. Branches for other architectures, arbitrary shell, foreign install scripts, VCS checkouts and Rust dependency vendoring remain unsupported.

[Fastfetch preparation](changes/evidence/kat-v1.01.0/permissions.log) passed in the private migration guest with the workspace owned by the invoking user, /root at 0700, userpriv and sandbox active. The first two trials exposed a masked testing keyword and missing /dev/fd. The fixture now selects that exact version and provides the guest descriptor links and a Portage-owned distfile cache. Unprivileged inspection and dry-run import passed. Direct preparation without Portage rights refused cleanly.

## Development checklist

- [x] Reconcile README first and preserve the r106 baseline. Keep the existing workspace permission edits separate.
- [x] Build native extensions and install the KAT development payload in a temporary stage. Test numeric ordering, offline tamper refusal, unsafe archives, cache misses, provider collision, native masks, recursive mapping, cycles and cleanup. [27 focused tests](changes/evidence/kat-v1.01.0/unit.log) and [three history checks](changes/evidence/kat-v1.01.0/history.log) passed.
- [x] Replay the two patches. Run the pinned generator, legacy discovery, repository and five display tests. Run real offline installation and recovery in QEMU. Verify the original executable after recovery.
- [x] Verify the legacy updater with existing r105 and r106 pins, repeated invocation, registry preservation, migration rollback and independent recovery after forced verification failure. [Legacy test extracts](changes/evidence/kat-v1.01.0/legacy.log)
- [ ] Extend approved metadata retrieval and template coverage. Map signed Debian patch and control files, implement the required Fedora spec phases and obtain a strong, reviewable AUR source. Repeat the full executable, ownership and GPKG checks for each.
- [ ] Demonstrate real missing transitive sources with mixed constraints, graph alternatives, slots, USE conflicts and ambiguous native mappings. Test changed and missing approvals during resume, external world updates, cache concurrency, same-version source reinstalls with a modified package and provenance after binary recovery. Exercise explicit Kitty Source rebase and compare its result.
- [ ] Validate the final pinned build in clean guests. Carry the release value from kat_release.py into KAT_PUBLIC_VERSION and export KAT_PACKAGE from the actual package revision. Verify the candidate upgrade twice and force a failed verification. Only then prepare a release ebuild, archive, Manifest, named bundle and checksum. Keep r106 for users pending those results.
- [x] Reconcile README last for this partial checkpoint and recheck links before committing.

The native fixture peak estimate was 6 GiB plus a separately scheduled 3 GiB permission disk. The read-only space audit and build pins are retained with the evidence. No host package transaction, migration, tag or upload took place.
