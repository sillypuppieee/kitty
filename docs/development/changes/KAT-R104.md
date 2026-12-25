# KAT update · 3.0.84-r104

25 December 2026 · Kitty package `sys-apps/portage-3.0.84-r104::kitty`

## What changed

KAT now finds approved repositories when you enter a short package name.
For example, `kat widget`, `kat '=widget-2'` and `kat widget::workshop`
can all activate the repository that provides `app-misc/widget`. An
unqualified name keeps its existing provider when an active repository
already satisfies the request. Use the repository suffix to select a
specific source.

The native executable is `kat`. Run `kat --help` or `man kat` for usage.
KAT now uses its own name in resolver errors, suggested commands, build
progress, terminal titles, status output, configuration examples and manuals.
Existing scripts can still use the compatibility executable. Portage log
paths, transaction records and configuration keys retain their established
names so existing tools can read them.

## Upgrade an existing Kitty install

Use the prepared checkout or extract `kitty-kat-r104-update.tar.gz` from
the release and enter its `kitty-kat-r104` directory. Run the following
command from that directory.

```sh
sudo ./scripts/kitty-update-kat
```

The helper accepts Kitty revisions r100 through r103 in a writable local
`kitty` repository. It checks the installed version and the installed package files,
verifies both Manifest digests, then stages the archive, Manifest entry and
ebuild. KAT shows the package plan and asks for confirmation before installing.
Declining keeps the staged files available for a later attempt. The helper
selects only the r104 package and leaves the world selection intact.

After installation, `kat --version` shows the downstream source revision.
Use `portageq best_version / sys-apps/portage` to check the ebuild revision.
The expected result is `sys-apps/portage-3.0.84-r104`.

## Approve a repository once

For a local repository with `workshop` in `profiles/repo_name`, add this
section to `/etc/portage/kitty-repositories.toml`. Adjust the location and
masters to match the repository. Each master must already be active.

```toml
[repositories.workshop]
location = "/var/db/repos/workshop"
masters = ["gentoo"]
```

For an optional Git repository, use a separate entry with an HTTPS URL or
an absolute Git path, its reviewed 40-character commit ID and a list of
category/package names. Replace the example values before use.

```toml
[repositories.preview]
git_url = "https://example.org/preview.git"
revision = "0123456789abcdef0123456789abcdef01234567"
packages = ["app-misc/widget"]
masters = ["gentoo"]
```

KAT checks local directories and the declared Git package lists. It enables
matching approved repositories for the current transaction and restores the
previous configuration afterwards. `kat --pretend widget` can use a local
tree or a cached checkout. A first install from a pinned Git source needs
a real transaction to fetch the approved revision. The resolver still
checks visibility, masks and dependencies. Discovery covers requested
packages and recorded sources for updates and resumes. A dependency found
only in another optional repository may need an explicit package request.

Remove the catalog entry to withdraw approval. For an interrupted build,
restore its recorded source and revision before running `kat --resume`.

## Packaging and verification

Source revision `3da36e1d0631d04c84a5c289aa7759c33bb13107` is recorded in the
[r104 ebuild](../../../repositories/official/sys-apps/portage/portage-3.0.84-r104.ebuild).
[Patch 0027](../../../kitty/package-manager/patches/0027-kat-automatic-repositories.patch)
follows patch 0026 in the downstream series. Replaying it against the previous
tree produced the [same Git tree](evidence/kat-r104/replay.log).

The source archive is `kat-3da36e1d0631d04c84a5c289aa7759c33bb13107.tar.gz`.
Its SHA-256 is `611ed85d91ab1c6f002e13cb5a031b317eadefe120412eaf056ae0e30f8e2328`. From a development checkout containing
the pinned KAT Git history, rebuild it with the following commands.

```sh
mkdir -p releases/portage/kat-1.0.0-dev
scripts/build/kitty-kat-distfile "$PWD/releases/portage/kat-1.0.0-dev" r104
python3 kitty/package-manager/tests/test_emerge.py -v
```

For GitHub, publish `kitty-kat-r104-update.tar.gz` and its SHA-256 receipt
as release assets. The [recorded SHA-256](evidence/kat-r104/kitty-kat-r104-update.tar.gz.sha256)
identifies the tested bundle. It contains the helper, reviewed source archive,
ebuild, package files and Manifest. Git ignores the local `releases/` directory.
A checkout containing only the tracked files needs the source archive above
in `releases/portage/kat-1.0.0-dev/`.

The linked build and migration logs omit repetitive file listings and
terminal colour codes.

Estimated peak storage was 2 GiB for incremental testing and 3 GiB for
migration. The [storage audit](evidence/kat-r104/space.log) reported 112.76 GiB free.

- [Six offline tests](evidence/kat-r104/offline.log) covered short names,
  exact versions, repository selectors, active source precedence, configuration
  preservation, command identity and resolver exit codes.
- [Staged install](evidence/kat-r104/stage.log) checked the manual, native
  command, pinned Git installation by short name, offline cache reuse,
  updates, revision mismatch refusal and successful resume.
- [Migration and rollback](evidence/kat-r104/migration.log) installed r104
  from stock Portage in a disposable root, preserved make.conf, injected a
  controlled engine failure and restored the original package manager.
- [Diskless QEMU boot](evidence/kat-r104/vm.log) loaded the staged KAT
  modules on the Kitty kernel, printed version and usage, and expanded a
  versioned short name against a pinned repository inventory.
- [Upgrade test](evidence/kat-r104/upgrade.log) exercised the release
  helper against r103, checked both archive digests and the installed
  manual, repeated the update and verified rollback. Reproduce it with
  `KITTY_KAT_UPGRADE=1 scripts/testing/kitty-migration migration-001`
  using the verified offline stage and both pinned source archives.
