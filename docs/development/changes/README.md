# Kitty change history

- [ThinkPad configuration rationale](THINKPAD-CONFIG.md) and [per-symbol changes in JSON](thinkpad-config.json).
- [Identity, compatibility and test capture](IDENTITY.md) and [identity changes in JSON](identity.json).
- [ThinkPad test screenshots and exact serial logs](THINKPAD-TESTS.md) and [runtime change records in JSON](runtime-milestones.json).
- [Storage monitoring and relocation inventory](STORAGE.md).
- The original source and boot diagnostic patch remain in the signed upstream workflow. The [identity patch series](../../../kernel/patches/series.identity) adds a separate boot brand. Individual test directories retain the complete serial file and emulator logs.
- [Verified ThinkPad release provenance](../../../kernel/manifests/release-7.3.8-thinkpad.json).

## Git history

The workspace root does not expose a usable .git directory in this environment. Kernel source changes are in the downstream source repo. Workspace changes are committed atomically on the changes branch of kernel/history.git and exported to [kitty-changes.bundle](../../../kernel/kitty-changes.bundle). The bundle carries a standalone review branch, independent of the GitHub branch you already have checked out.

```fish
git bundle verify kernel/kitty-changes.bundle
git fetch kernel/kitty-changes.bundle refs/heads/changes:refs/heads/kitty-changes-review
git log --oneline kitty-changes-review
```

Use your normal repository to review and integrate the commits. Files that already exist in your repository can produce add/add conflicts because the review branch began without the root's Git metadata. The history bundle does not include the uploaded old kernel sources, build products, private signing keys, or firmware.
