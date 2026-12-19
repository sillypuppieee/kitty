#!/usr/bin/env python3
"""Check early script execution across profiles, overrides and packaged configs."""
from pathlib import Path
import runpy
import sys

root = Path(__file__).resolve().parents[2]
kernel = runpy.run_path(str(root / "kernel/scripts/kitty-kernel"))
key = "CONFIG_BINFMT_SCRIPT"
for profile in kernel["PROFILES"]:
    if kernel["profile_settings"](profile, [])[key] != "y":
        raise SystemExit(f"{profile} lacks built-in script support")
    print("PASS", profile, key + "=y")
try:
    kernel["profile_settings"]("minimal", [Path(__file__).with_suffix(".conf")])
except ValueError as error:
    if "Fragment conflict" not in str(error) or key not in str(error):
        raise
    print("PASS disabled override rejected", error)
else:
    raise SystemExit("disabled script loader accepted")
for config in sys.argv[1:]:
    if kernel["settings"](Path(config)).get(key) != "y":
        raise SystemExit(f"FAIL {config} requires {key}=y")
    print("PASS", config, key + "=y")
