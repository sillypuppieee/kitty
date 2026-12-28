# Kitty change history

- [KAT v1.01.0-dev](../KAT-V1.01.0.md) adds reviewed native source candidates and installed provenance. [Development record](KAT-V1.01.0.json).

- [KAT r106](KAT-R106.md) restores the .kat notice before confirmation and keeps compatible modifications on upgrades.
- [KAT r105](KAT-R105.md) adds compiler views, transaction summaries and a tested update and recovery script.
- [ThinkPad configuration rationale](THINKPAD-CONFIG.md) and [per-symbol changes in JSON](thinkpad-config.json).
- [Identity, compatibility and test capture](IDENTITY.md) and [identity changes in JSON](identity.json).
- [ThinkPad test screenshots and exact serial logs](THINKPAD-TESTS.md) and [runtime change records in JSON](runtime-milestones.json).
- [Storage monitoring and relocation inventory](STORAGE.md).
- The original source and boot diagnostic patch remain in the signed upstream workflow. The [identity patch series](../../../kernel/patches/series.identity) adds a separate boot brand. Individual test directories retain the complete serial file and emulator logs.
- [Verified ThinkPad release provenance](../../../kernel/manifests/release-7.3.8-thinkpad.json).

## Git history

New project milestones are committed on the workspace branch. The independent changes branch in kernel/history.git also records related source, configuration and validation commits. Its bundle provides a local review history. Use scripts/build/kitty-public-history to export the current project branch with historical workspace-only files filtered out.

```fish
git bundle verify kernel/kitty-changes.bundle
git fetch kernel/kitty-changes.bundle refs/heads/changes:refs/heads/kitty-changes-review
git log --oneline kitty-changes-review
```

Use your normal repository to review and integrate the commits. Files that already exist in your repository can produce add/add conflicts because the review branch began without the root's Git metadata. The history bundle does not include the uploaded old kernel sources, build products, private signing keys, or firmware.
