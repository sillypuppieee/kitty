# Reviewed source packages in KAT

This guide applies to the **v1.01.0-dev** build. Run `kat --version` first.
The last packaged KAT is r106. Use a disposable amd64 Kitty guest for these examples.
The [acceptance queue](KAT-V1.01.0.md) tracks the release gates.

## Choose the source

`kat -pv firefox` uses the normal repositories. Keep approved local and pinned Git
overlays in `/etc/portage/kitty-repositories.toml`. KAT activates them for the
transaction when required. An existing native match, even a masked one, keeps
normal visibility and licence rules. Use a category to resolve ambiguous names.
An existing native install needs explicit provider selection and a requested
version absent from native repositories before switching to an external build.

The new catalogue is offline. Its records reference files by SHA-256 under
`/etc/portage/kitty-sources/`. Keep the existing metadata sections in
`/etc/portage/kitty-providers.toml`. Append one `[[sources]]` table per version.
The configuration directory and policy must belong to root and deny group
and other writes. Protect the cache against replacement too. Never grant a
build user access to write policy. Keep the original objects for recovery.

## Run the GNU Hello example

The [guest policy](changes/evidence/kat-v1.01.0/guest-policy.toml) contains
two real records. Copy **only the Hello table** and omit its `approval`.
The [release descriptor](changes/evidence/kat-v1.01.0/hello-2.10.toml)
records the native atom, licence, source directory, dependencies and build
system. Start in this checkout with a separately authenticated copy of the
GNU archive. Check both files against the reviewed pins. For each file,
use its lowercase SHA-256 as the filename, without an extension.

```sh
spec=docs/development/changes/evidence/kat-v1.01.0/hello-2.10.toml
sha256sum "$spec" hello-2.10.tar.gz
```

Inside the test guest, place the two verified objects in the cache, then inspect
the full inputs, dependencies, generated EAPI 8 ebuild, Manifest and refusal
reasons. Inspection reads local data. The transaction creates a temporary native
repository and removes it on exit.

```sh
kat --kat-inspect=summary hello
kat --kat-inspect=recipe --kat-provider=upstream '=app-misc/hello-2.10'
kat --kat-inspect=json hello
```

Review the source itself, including configure scripts and install rules.
The approval binds the inputs, mapping, provider, generated recipe and Manifest.
A local content pin does not authenticate the publisher. After review, put the
reported digest in `approval = "..."` in that same table. A change of source,
recipe or mapped requirements requires a new review. Keep previous versions
available. Upstream records use administrator-supplied descriptors. Arch uses a
pinned PKGBUILD as data. KAT never sources that file. Community candidates
require additional review and pins. Unsupported recipes stop with a reason.

The generated ebuild uses testing keywords. The test guest enabled only
`=app-misc/hello-2.10 ~amd64` in its package.accept_keywords directory.
Review your guest's native licence, keyword, USE and mask policy. Builds require
a separate Portage account and userpriv, sandbox, usersandbox and network-sandbox.
Keep the guest offline. KAT uses existing build phases, world, installed package
database and optional binary packages.

```sh
kat -pv hello
kat --kat-provider=upstream '=app-misc/hello-2.10'
/usr/bin/hello
cat /var/db/pkg/app-misc/hello-2.10/KAT_SOURCE
kat --pretend --depclean --quiet
kat --usepkgonly --oneshot '=app-misc/hello-2.10'
kat --unmerge app-misc/hello
```

The binary reinstall needs a compatible cached package. The guest built one
with `FEATURES=buildpkg` and `BINPKG_FORMAT=gpkg`. Native dependency
resolution still decides the transaction. Priorities range from −1000 to
1000 and default to zero. A unique higher priority can select a provider for
the same project. Resolve ties explicitly with `--kat-provider`. Use
`--kat-inspect=json` for the complete record of one name or version.
The existing live AUR metadata lookup is separate. New translations consume
administrator-staged objects. There is no automatic external catalogue sync.

## Keep an edit and recover the original

Save a trusted stock GPKG before enabling an edit. The
[upgrade policy](changes/evidence/kat-v1.01.0/upgrade-policy.toml) and
[guest transcript](changes/evidence/kat-v1.01.0/upstream-which.log)
show the exact test inputs, quickpkg command and bundle manifest.
With both versions approved, the guest started from GNU which 2.25.

```sh
kat --kat-provider=upstream '=which-2.25'
kitty-source prepare sys-apps/which --workspace /tmp/old
# Edit the prepared which.c in this new workspace.
kitty-diff source --workspace /tmp/old --baseline HEAD --summary
kitty-source export sys-apps/which --version 2.25 --repository kat-upstream --workspace /tmp/old --output /tmp/old.kat
kitty-source enable /tmp/old.kat
kat -pu sys-apps/which
kat -u sys-apps/which
```

Kitty Source checks the installed receipt against the current approval before
recreating the source repository. Confirm the modification notice, provider
and version in the plan. Keep the original .kat. If it conflicts, prepare
the new exact version with `--available` and the original provider suffix
such as `=sys-apps/which-2.26::kat-upstream`. Review a separate
`kitty-source rebase` output before enabling it. See the [format guide](KAT-FORMAT.md).

The test restored the saved stock 2.25 bundle from a private guest directory.
Use this command only for that matching guest state. It archives and disables
the active tweak after a successful restore.

```sh
kitty-recover restore /tmp/stock --installed-selector '=sys-apps/which-2.26::kat-upstream' --archive-dir /tmp/recovered --yes
```

If a pin is missing, restore the named object and original reviewed policy.
If a digest changed at the same version, compare the installed KAT_SOURCE
receipt and the inspected JSON. Restore the original inputs before retrying.
A lower priority cannot resolve a changed installed pin. Do not delete the
registration to work around a rejected edit. AUR, Debian and Fedora builds,
generated-source resume and complete world updates remain under validation.
