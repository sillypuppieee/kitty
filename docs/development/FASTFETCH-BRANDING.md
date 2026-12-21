# Fastfetch branding in Kitty

Edit the [configuration](../../kitty/branding/etc/fastfetch/config.jsonc) and [mascot](../../kitty/branding/usr/share/kitty/kitty-mascot.txt) in `kitty/branding/`. Only the `etc/` and `usr/` subdirectories belong in the system image. The [artwork](../../kitty/branding/assets/ascii-cat-logo.jpg) and local backups stay outside the installed tree.

Kitty tools releases 1.0_pre2 through 1.0_pre5 use pinned source trees with their original archive paths. Keep those paths for checksum verification. Use the new paths for the next source release.

The development ISO places the mascot and pink Fastfetch configuration at the system level. The config points to `/usr/share/kitty/kitty-mascot.txt` and installs at `/etc/fastfetch/config.jsonc`. Fastfetch searches that directory when it is installed. A personal Fastfetch config can take precedence.

The render smoke test used the exact packaged config and mascot. It checked the system-config search path and displayed the mascot with the configured colour. [Raw output](changes/evidence/kitty-fastfetch-branding/render.log)

The `sys-apps/kitty-tools::kitty` package installs the same assets. In the disposable root, an ordinary Fastfetch invocation used the system configuration and rendered the mascot. Portage retained a pre-existing administrator configuration during a second install and removal. [Native package evidence](changes/TOOLS-001.md)

A Kitty Application Tweak can add a distro ID and built-in logo to the Fastfetch source. Use an exact package version and prepared Git baseline, export the source change into a `.kat` file, and test it before enabling it in KAT. Enabled changes appear in the local modification list and package provenance. [Kitty Source workflow](KAT-FORMAT.md)

Upstream inclusion would make the built-in branding available from standard Fastfetch builds outside Kitty.

## Native Kitty logo for Fastfetch 2.72.0

The [Kitty branding tweak](../../patches/fastfetch/kitty-branding-2.72.0-kat.kat) implements the mascot and pink colours using the exact Gentoo-prepared source tree. The compiled binary selected the logo through the installed Kitty OS ID, including when using the system configuration.

```bash
sudo kitty-source disable app-misc/fastfetch # only if the previous tweak is enabled
sudo kitty-source enable patches/fastfetch/kitty-branding-2.72.0-kat.kat
sudo kat --oneshot --usepkg=n '=app-misc/fastfetch-2.72.0::gentoo'
fastfetch
```

The revised tweak prefers the Kitty system configuration automatically when the operating system ID is Kitty. Explicit `--config` and `--config none` retain their usual behavior. On other distributions or when the Kitty system config is missing, Fastfetch uses its existing search rules. The [default configuration tests](changes/evidence/kitty-fastfetch-272/default-config-checks.log) passed with the existing personal config in place.

The latest tweak also prints the Portage-compatible package count as `kat` when the OS ID is Kitty. The existing format placeholders and JSON fields remain compatible. The [physical package count check](changes/evidence/kitty-fastfetch-272/kat-label.log) passed using the locally compiled Fastfetch binary.
