#!/usr/bin/env python3
"""Exercise signed cache lookup with an ephemeral development signing key."""
import argparse
import importlib.machinery
import importlib.util
import json
import os
from pathlib import Path
import shutil
import subprocess
import tempfile

loader = importlib.machinery.SourceFileLoader(
    "kitty_kernel", str(Path(__file__).resolve().parents[1] / "scripts/kitty-kernel"))
spec = importlib.util.spec_from_loader(loader.name, loader)
kitty = importlib.util.module_from_spec(spec)
loader.exec_module(kitty)

parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument("bundle", type=Path)
args = parser.parse_args()
source = args.bundle.resolve()
manifest = json.loads((source / "manifest.json").read_text())
identity = manifest["build"]
parent = kitty.output_dir("build/kernel/cache-test")
with tempfile.TemporaryDirectory(dir=parent) as scratch:
    root = Path(scratch)
    kitty.ROOT = root
    kitty.KERNEL = root / "kernel"
    keys = kitty.output_dir("kernel/keys")
    public_key = keys / "local-package.pem"
    signing_key = root / "ephemeral.pem"
    previous_umask = os.umask(0o077)
    try:
        subprocess.run(["openssl", "genpkey", "-algorithm", "ED25519", "-out", signing_key],
                       check=True)
    finally:
        os.umask(previous_umask)
    subprocess.run(["openssl", "pkey", "-in", signing_key, "-pubout", "-out", public_key],
                   check=True)
    bundle = root / "releases/kernel" / identity["kernelrelease"] / source.name
    shutil.copytree(source, bundle, copy_function=os.link)
    config_output = root / "build/kernel/cache-testernel/variants" / source.name
    try:
        kitty.cached_package(config_output, identity, required=True)
    except ValueError:
        pass
    else:
        raise SystemExit("Unsigned cache entry was accepted")
    subprocess.run(["openssl", "pkeyutl", "-sign", "-inkey", signing_key, "-rawin",
                    "-in", bundle / "manifest.json", "-out", bundle / "manifest.json.sig"],
                   check=True)
    if not kitty.cached_package(config_output, identity, required=True):
        raise SystemExit("Signed compatible cache entry was rejected")
    for wrong in ({**identity, "config_sha256": "invalid"},
                  {**identity, "commit": "invalid"}):
        try:
            kitty.cached_package(config_output, wrong, required=True)
        except ValueError:
            pass
        else:
            raise SystemExit("Incompatible cache entry was accepted")
    archive = next(bundle.glob("*.tar.gz"))
    archive.unlink()
    archive.write_bytes(b"corrupted archive")
    try:
        kitty.cached_package(config_output, identity, required=True)
    except ValueError:
        pass
    else:
        raise SystemExit("Corrupt cache entry was accepted")
print("PASS signed cache lookup, wrong config/revision, unsigned entry and corrupt archive")
