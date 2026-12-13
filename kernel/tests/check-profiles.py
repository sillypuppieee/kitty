#!/usr/bin/env python3
"""Validate the shipped profile matrix against the pinned Kconfig graph."""
import argparse
import importlib.machinery
import importlib.util
import json
from pathlib import Path
import subprocess
from types import SimpleNamespace

loader = importlib.machinery.SourceFileLoader(
    "kitty_kernel", str(Path(__file__).resolve().parents[1] / "scripts/kitty-kernel"))
spec = importlib.util.spec_from_loader(loader.name, loader)
kitty = importlib.util.module_from_spec(spec)
loader.exec_module(kitty)

parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument("--compiler", choices=["gcc", "clang"], default="gcc")
parser.add_argument("--profile", choices=kitty.PROFILES, action="append")
parser.add_argument("--legacy-release", action="store_true", help="check the previous suffix style")
args = parser.parse_args()
release = kitty.verify(json.loads(kitty.PIN.read_text()))
logs = kitty.output_dir("logs/kernel/profile-matrix")
source = kitty.source_tree(release, logs / "source.log")
if not args.legacy_release:
    source = kitty.identity_tree(source, logs / "source.log")
failed = False
for profile in args.profile or kitty.PROFILES:
    for diagnostics in (None, False) if profile == "virtual-machine" else (None,):
        try:
            requested = SimpleNamespace(profile=profile, compiler=args.compiler,
                                        diagnostics=diagnostics, revision=1, fragment=[],
                                        kitty_identity=not args.legacy_release)
            log = logs / f"{profile}-{args.compiler}-{diagnostics}.log"
            out, maker, env, config = kitty.configure(requested, release, source, log)
            if diagnostics is False:
                kitty.run([*maker, "init/main.o"], log, env=env)
                if b"Kitty boot diagnostics" in (out / "init/main.o").read_bytes():
                    raise ValueError("disabled boot diagnostic is still present in init/main.o")
            print(f"PASS {profile} {args.compiler} diagnostics={diagnostics} {out.name}", flush=True)
        except (OSError, ValueError, RuntimeError, subprocess.SubprocessError) as exc:
            failed = True
            print(f"FAIL {profile} {args.compiler} diagnostics={diagnostics} {exc}", flush=True)
raise SystemExit(int(failed))
