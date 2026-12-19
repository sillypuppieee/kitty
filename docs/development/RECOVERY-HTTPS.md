# Recover a native package over HTTPS

Use an independently trusted SHA-256 digest for the exact manifest bytes. The server must provide `kitty-source-bundle.json` and its relative GPKG path on the same HTTPS origin. Fetch creates a new local directory and verifies the manifest and package before making the bundle available. It rejects redirects. The default download limit is 2 GiB. Override it in bytes with `--max-bytes`.

```bash
kitty-recover fetch "$manifest_url" --manifest-sha256 "$trusted_digest" --output ./verified
kitty-recover inspect ./verified
kitty-recover restore ./verified --archive-dir /var/lib/kitty/recovery
```

Only the final command requests a package replacement. Use independent stock executables through `--engine` and `--snapshot-tool` when the installed engine is broken. If the replacement version differs, supply `--installed-selector` with the exact installed version and repository. A fetch failure exits nonzero without changing the installed package. Restore connectivity or supply a verified local bundle before trying again. Retain the archive and its metadata after any replacement failure.

The [loopback test](changes/evidence/kitty-remote/verified.log) used a temporary trusted certificate and a native Git 2.52.0 package. It exercised HTTPS and package replacement locally. Public hosting and internet availability were outside this test.
