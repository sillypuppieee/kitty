# Kitty Application Tweaks format

A version 1 `.kat` document is a UTF-8 TOML file without a byte-order mark. The `[patch]` table contains one `unified` string. TOML escaping defines its boundaries, so patch content can contain TOML-looking source lines. Exporters may write multiline strings or escape newlines in a basic string.

Required fields are `kat.format` (integer 1), `kat.name`, `package.atom` (fully qualified), `package.version`, `package.repository`, `package.baseline` (a Git tree object ID), and `patch.unified`. Optional text fields are `kat.description` and `kat.author`. V1 applies to an exact package version. Optional `package.source_sha256` is a table of upstream distfile names and SHA-256 digests. The Git tree identity covers relative paths and Git-tracked file contents and modes for the prepared baseline.

The patch uses standard Git unified diff with `a/` and `b/` file prefixes. V1 accepts text additions, removals and changes. Binary payloads, executable-mode changes, symlinks, submodules and rename/copy metadata are rejected. Use a deletion and addition for a textual rename. Unknown fields and future format versions are rejected explicitly. Optional package build overrides use the validated `[build]` table described below.

Inspection parses data without executing the contents. Git checks patch applicability against a clean exact baseline before an import. A valid document and an applicable patch provide no assurance about the safety of the modified code.

## Prepared workspace commands

The current `kitty-source` entry point works on an existing Git workspace prepared for the exact application version. `open --workspace DIR` prints the root, `edit --workspace DIR` opens it with VISUAL or EDITOR, and `diff --workspace DIR` shows changes against HEAD. Stage new source files in Git before export. Untracked files are excluded.

Export with `kitty-source export category/package --version VERSION --repository REPO --workspace DIR --output change.kat`. Use `inspect change.kat` to read metadata and changed-file statistics. Use `import change.kat --workspace DIR --dry-run` to check an exact clean baseline, or omit dry-run to apply and stage the change for review. These commands do not build or activate a package. Automatic installed-source retrieval, version updates, and KAT package build integration remain separate work.

## Installed package workflow

1. Run `kitty-source prepare PACKAGE --workspace DIR` to prepare the current repository ebuild for one installed package version through Portage and create a Git baseline. Reused distfiles and patch application remain under Portage. The workspace records the installed repository and USE metadata. The prepared source reflects the current repository and configuration, which can differ from those used to build the original installed package.
2. Edit DIR and export the change with the exact version and repository. Run `kitty-source build change.kat --output-dir NEW_DIR` to prepare the ebuild again, verify the baseline, apply the text patch and run Portage's build, test, staging and GPKG phases. This does not install the package.
3. Run `kitty-source apply NEW_DIR --backup-dir NEW_BACKUP_DIR` with package management privileges to save the installed package with quickpkg before KAT prompts to activate the verified local GPKG. `kitty-source restore NEW_BACKUP_DIR` prompts to reinstall that backup. Use `--yes` for explicit noninteractive authorization.

Recovery covers the saved package payload. Protected configuration, service state and user data are outside this package backup. Activation uses normal Portage binary compatibility and integrity checks. The modification registry below applies registered files to future compatible source builds.

Use `kitty-source enable change.kat` to register one exact-baseline modification for the package, `kitty-source list` to list active registrations, or `kitty-source disable category/package` to retain a disabled copy. KAT applies registered files after Portage's normal source preparation and filters ordinary binary candidates for those packages. If the version or prepared baseline has changed, KAT reports the conflict. `KITTY_STANDARD=1` explicitly opts out for one transaction.

An optional `[build]` table accepts `make_jobs` from 1 through 256. Export it with `kitty-source export ... --jobs NUMBER`. A valid override-only document can omit the patch table. The exact prepared baseline still applies, and the override changes only the package's MAKEOPTS. The same table supports compiler (gcc or clang), optimization (0, 1, 2, 3, s or g), and linker (bfd or lld). Other override fields are rejected.

For a future version, use `kitty-source prepare =category/package-VERSION::repo --available --workspace NEW_DIR`, then `kitty-source rebase old.kat --workspace NEW_DIR --output new.kat`. This checks applicability and produces a separate bundle for review before changing the registration or installed package.

Inspect provenance and working changes with `kitty-source status --workspace DIR`. Use `kitty-source test change.kat` to run the declared ebuild test phase against the exact patched baseline before installing.

Use enable FILE.kat --order N to register additional modifications from order 1 through 9999. An existing unnumbered tweak is applied first. Kitty Source lists the numbered tweaks and accepts disable PACKAGE --order N to deactivate one while retaining a copy. Ordered modifications require the same prepared baseline. Conflicts stop the build. Use combine FILE1.kat FILE2.kat --workspace DIR --output combined.kat to export a compatible series as one file.

A build table can include a use array of enabled and disabled IUSE flags, for example ["vulkan", "-debug"]. Export with repeated --use FLAG arguments and spell a negative flag as --use=-debug. KAT resolves dependencies with the package-specific overrides. Explicit administrator settings and Portage masks and forces retain priority. An isolated Kitty Source build reports dependencies that need installation before proceeding.

Native modified GPKGs and installed package metadata record the ordered SHA-256, baseline and build settings for each applied tweak. The local bundle also records these values with the package checksum.

After rebase, test and build the candidate with the available-version option. Use the resulting GPKG bundle with apply to activate it. Kitty Source snapshots the version currently installed in the same slot. Use restore with that backup to roll back, or use Kitty Recover with an explicit installed selector to preserve the candidate package as part of the recovery archive. Review and enable the rebased registration before using it for ordinary future upgrades.

### Updating versioned source directories

When an archive changes its top directory from `name-oldversion` to `name-newversion`, `kitty-source rebase` can retarget the patch if every affected path is inside that old directory, the old directory is absent and the new one is present. It applies the hunks in a temporary Git index and generates a fresh diff. The source checkout stays clean. Missing context still fails. Inspect the result before replacing the registration.

```bash
kitty-source prepare '=sys-apps/which-2.26::which-test' --available --workspace ./which-next
kitty-source rebase old.kat --workspace ./which-next --output new.kat
kitty-source inspect new.kat
```

The example uses the disposable repository in `scripts/testing/kitty-which-update`. Keep the original registration until the candidate has passed review.
