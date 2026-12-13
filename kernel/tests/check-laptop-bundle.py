#!/usr/bin/env python3
"""Validate a packaged laptop kernel against the exact completed Kbuild output."""
import argparse
import hashlib
import json
import re
import shutil
import subprocess
import struct
import tarfile
import tempfile
from pathlib import Path, PurePosixPath

parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument("bundle", type=Path)
parser.add_argument("output", type=Path)
args = parser.parse_args()
bundle, out = args.bundle.resolve(), args.output.resolve()
manifest = json.loads((bundle / "manifest.json").read_text())
metadata = json.loads((out / "built.json").read_text())
release = (out / "include/config/kernel.release").read_text().strip()

if manifest["build"] != metadata or metadata["kernelrelease"] != release:
    raise SystemExit("Bundle and Kbuild output describe different variants")
if not re.fullmatch(r"\d+\.\d+\.\d+", release):
    raise SystemExit(f"Expected a numerical release, got {release}")

subprocess.run(["sha256sum", "--strict", "-c", "SHA256SUMS"], cwd=bundle, check=True)


def sha(path):
    with path.open("rb") as stream:
        return hashlib.file_digest(stream, "sha256").hexdigest()


for name, entry in manifest["files"].items():
    archive = bundle / name
    if entry != {"sha256": sha(archive), "bytes": archive.stat().st_size}:
        raise SystemExit(f"Archive metadata did not match {name}")
    kind = name.removeprefix(release + "-").removesuffix(".tar.gz")
    expected = manifest["file_index"][kind]
    checked = set()
    with tarfile.open(archive, "r:gz") as tar:
        for member in tar:
            if member.isdir():
                continue
            relative = str(PurePosixPath(member.name))
            if relative not in expected or relative in checked:
                raise SystemExit(f"Unexpected or duplicate member {relative} in {name}")
            wanted = expected[relative]
            if member.issym():
                actual = {"symlink": member.linkname}
            elif member.isfile() or member.islnk():
                with tar.extractfile(member) as stream:
                    actual = {"sha256": hashlib.file_digest(stream, "sha256").hexdigest(),
                              "bytes": member.size}
            else:
                raise SystemExit(f"Unsupported archive member type for {relative}")
            if actual != wanted:
                raise SystemExit(f"Archive member differs from file index: {name}:{relative}")
            checked.add(relative)
    if checked != expected.keys():
        raise SystemExit(f"Archive is missing members listed in its file index: {name}")
    print(f"{kind}: verified {len(checked)} file and symlink entries")

image_files = manifest["file_index"]["image"]
if image_files[f"vmlinuz-{release}"]["sha256"] != sha(out / "arch/x86/boot/bzImage"):
    raise SystemExit("Packaged image does not match compiled image")
if image_files[f"config-{release}"]["sha256"] != sha(out / ".config"):
    raise SystemExit("Packaged config does not match compiled config")

module_index = manifest["file_index"]["modules"]
packaged = [name for name in module_index
            if re.fullmatch(r"amdgpu\.ko(?:\.(?:xz|zst|gz))?", PurePosixPath(name).name)]
if len(packaged) != 1:
    raise SystemExit(f"Expected exactly one packaged AMDGPU module: {packaged}")
module_path = PurePosixPath(packaged[0])
with tempfile.TemporaryDirectory(dir=out.parent, prefix="module-check-") as directory:
    module = Path(directory) / module_path.name
    with tarfile.open(bundle / f"{release}-modules.tar.gz", "r:gz") as tar:
        with tar.extractfile(f"./{module_path}") as entry, module.open("wb") as target:
            shutil.copyfileobj(entry, target)
    vermagic = subprocess.check_output(["modinfo", "-F", "vermagic", module], text=True).strip()
    if not vermagic.split() or vermagic.split()[0] != release:
        raise SystemExit(f"Packaged AMDGPU module has mismatched vermagic: {vermagic}")
    print(f"Packaged AMDGPU vermagic: {vermagic}")
    if manifest["module_signing"]:
        magic = b"~Module signature appended~\n"
        if module.suffix != ".ko":
            decoder = {".xz": "xz", ".gz": "gzip", ".zst": "zstd"}[module.suffix]
            uncompressed = Path(directory) / "amdgpu.ko"
            with uncompressed.open("wb") as output:
                subprocess.run([decoder, "-dc", module], stdout=output, check=True)
            module = uncompressed
        cert = out / "certs/signing_key.x509"
        if not cert.is_file():
            raise SystemExit("The build's public signing certificate is unavailable")
        signature = Path(directory) / "signature.der"
        certificate = Path(directory) / "signer.pem"
        with module.open("rb") as stream:
            offset = stream.seek(-12 - len(magic), 2)
            fields = struct.unpack(">8BI", stream.read(12))
            if stream.read() != magic or fields[2] != 2 or not 0 < fields[-1] < offset:
                raise SystemExit("Packaged AMDGPU module has no valid PKCS#7 trailer")
            length = fields[-1]
            unsigned_bytes = offset - length
            stream.seek(unsigned_bytes)
            signature.write_bytes(stream.read(length))
        subprocess.run(["openssl", "x509", "-inform", "DER", "-in", cert,
                        "-out", certificate], check=True)
        # Verify the exact detached payload with a seekable file for ML-DSA.
        # Only truncate the extracted scratch copy, after saving the signature.
        with module.open("r+b") as stream:
            stream.truncate(unsigned_bytes)
        subprocess.run(["openssl", "cms", "-verify", "-binary", "-inform", "DER",
                        "-in", signature, "-content", module, "-certfile",
                        certificate, "-nointern", "-noverify"],
                       stdout=subprocess.DEVNULL, check=True)
        print(f"Packaged AMDGPU signature verified against certificate SHA-256 {sha(cert)}")
bits = (out / "modules.builtin").read_text().splitlines()
for driver in ("mt7921e.ko", "btusb.ko", "r8169.ko", "nvme.ko"):
    if not any(PurePosixPath(entry).name == driver for entry in bits):
        raise SystemExit(f"Expected {driver} to be compiled into the image")
print(f"PASS exact {release} image and config, AMDGPU vermagic and four built-in drivers")
