# KAT r106 · Keep active Kitty Source modifications

26 December 2026 · `sys-apps/portage-3.0.84-r106::kitty` · native revision `7d5ebaa`

## Check an application before reinstalling

Run `kitty-source list` to find the enabled registrations, then preview
the package. For example, use these commands for Fastfetch.

```sh
sudo kat --pretend --oneshot app-misc/fastfetch
sudo kat --ask --oneshot app-misc/fastfetch
```

Look for **KAT local modification** above the confirmation question.
Each entry shows its name, fingerprint, build settings and registry path.
A protected file can be visible to an ordinary user by path alone.
Run the preview with sudo to verify its private contents. Answering **No**
to the main transaction question cancels the merge.

## Reinstalls and upgrades

KAT reads both the original `category/package.kat` and numbered
`category/package.kat.d/NNNN.kat` registrations. Existing format-1
registrations work directly. A file exported to your workspace needs
`sudo kitty-source enable FILE.kat` once to become active.

- **Reapply** means the package still matches the registered version.
  KAT checks the exact prepared tree and any declared distfile pins.
- **Carry forward** means KAT found an older version of the tweak in the
  same repository. Compatibility is checked after source preparation.
  KAT tests all patches in order in a temporary Git index. A versioned
  source directory may change, while the patch context must still match.
  The original .kat keeps its contents and fingerprint.
- A patch conflict aborts that package before installation. Review it
  with `kitty-source rebase` in a separate prepared workspace. KAT also
  checks build flags, source pins and repository identity. Ordinary
  binary packages cannot substitute for a registered source build.
- If installed metadata records changes and the active registration is
  missing, the plan stops unless the user explicitly disabled the changes
  or selected a stock transaction. Restore the original .kat from a saved
  copy before retrying. Installed metadata contains digests and build
  settings. Keep a copy of the original patch for recovery.

## Update KAT

From a prepared checkout or extracted release, run the updater and check
the installed version.

```sh
sudo ./scripts/kitty-update-kat --auto
kat --version
```

The updater snapshots the registry at
`/var/lib/kitty/kat-updates/update.*/kitty-modifications/` before replacing KAT,
then compares it with the active directory before accepting the upgrade.
The release command, local archive verification and rollback workflow are
described in [r105](KAT-R105.md#release-workflow).

## Validation

Estimated peak incremental storage was 3 GiB. The disposable package test
compiled a C executable, declined an interactive reinstall after seeing the
notice, reinstalled with a stock binary available, upgraded to changed
source and reinstalled again. The program retained the modification and
its original registration digest. Removing the registered file blocked
replacement. A deliberately conflicting third version failed during prepare,
and version 2 still ran with its patch. The manual rebase, backup, restore
and compiler override checks also passed.

Five offline tests cover upstream directory changes, ordered failures,
private previews, provenance, baseline, repository, downgrade and pinned
distfile checks. The diskless VM checked the packaged revision and version
selection logic. See [transaction output](evidence/kat-r106/registry.log),
[offline tests](evidence/kat-r106/registry-tests.log) and
[VM output](evidence/kat-r106/vm.log).

The installation fixture used a small test package. The host Fastfetch
registration is private and its source compatibility needs a local build.

The [upgrade fixture](evidence/kat-r106/upgrade.log) installed r105, created a
private format-1 registration, then ran the updater to r106. The backup and
the live registration inside that disposable system both matched the
original byte for byte. A fresh preview displayed the saved job limit. A
second updater run verified the existing install. All eight terminal tests
and six command parity tests also passed.
