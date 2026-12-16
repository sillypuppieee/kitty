# Fastfetch branding in Kitty

The development ISO already places the mascot and pink Fastfetch configuration at the system level. The ISO builder rewrites the development logo path to `/usr/share/kitty/kitty-mascot.txt` and installs the config at `/etc/fastfetch/config.jsonc`. Fastfetch searches that directory when it is installed. A personal Fastfetch config can take precedence.

The render smoke test used the exact packaged config and mascot. It checked the system-config search path and displayed the mascot with the configured colour. [Raw output](changes/evidence/kitty-fastfetch-branding/render.log)

A Kitty Application Tweak can add a distro ID and built-in logo to the Fastfetch source. Use an exact package version and prepared Git baseline, export the source change into a `.kat` file, and test it before enabling it in KAT. Enabled changes appear in the local modification list and package provenance. [Kitty Source workflow](KAT-FORMAT.md)

Upstream inclusion would make the built-in branding available from standard Fastfetch builds outside Kitty.
