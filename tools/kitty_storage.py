"""Project-owned build retention. Receipts are deliberately separate from artifacts."""
import argparse
from contextlib import contextmanager
import datetime as dt
import fcntl
import hashlib
import json
import os
from pathlib import Path
import shlex
import shutil
import subprocess
import sys
import tarfile
import tempfile
import tomllib

ROOT = Path(__file__).resolve().parents[1]
GIB = 1024 ** 3
REGISTRY = Path("build/storage-registry")
EVIDENCE = {"build", "test", "configuration", "source", "reproduction", "package", "documentation"}
KINDS = {"temporary", "intermediate", "incremental"}
PROFILES = ("minimal", "balanced", "development", "archive")


def timestamp():
    return dt.datetime.now(dt.timezone.utc).isoformat()


def sha(path):
    with path.open("rb") as stream:
        return hashlib.file_digest(stream, "sha256").hexdigest()


def write_json(path, data):
    with tempfile.NamedTemporaryFile(mode="w", dir=path.parent, delete=False) as stream:
        json.dump(data, stream, indent=2, sort_keys=True)
        stream.write("\n")
    os.replace(stream.name, path)


def checked(root, name, *, generated=False):
    relative = Path(name)
    if relative.is_absolute() or not relative.parts or ".." in relative.parts:
        raise ValueError(f"Unsafe workspace path: {name}")
    if generated and (relative.parts[0] != "build" or len(relative.parts) < 3
                      or relative.is_relative_to(REGISTRY)):
        raise ValueError(f"Cleanup target must be a claimed build artifact: {name}")
    path = root
    for part in relative.parts:
        path /= part
        if path.is_symlink() or path.is_mount():
            raise ValueError(f"Protected symlink or mount: {path}")
    if not path.resolve().is_relative_to(root):
        raise ValueError(f"Outside workspace: {path}")
    return path


def plant(root, name):
    path = checked(root, name)
    path.mkdir(parents=True, exist_ok=True)
    return path


def policy(root):
    with checked(root, "config/storage.toml").open("rb") as stream:
        config = tomllib.load(stream)
    levels = config["thresholds"]
    values = [levels[key] for key in ("pause_gib", "restrict_gib", "automatic_gib", "review_gib")]
    if config["profile"] not in PROFILES or not 0 < values[0] < values[1] < values[2] < values[3]:
        raise ValueError("Invalid retention profile or storage thresholds")
    return config


@contextmanager
def locked(root, *, kernel=False, shared=False):
    """Acquire kernel first to match the build pipeline's lock ordering."""
    operation = (fcntl.LOCK_SH if shared else fcntl.LOCK_EX) | fcntl.LOCK_NB
    root_lock = checked(root, REGISTRY / "active.lock")
    plant(root, REGISTRY)
    if kernel:
        plant(root, "build/kernel")
        kernel_lock = checked(root, "build/kernel/pipeline.lock")
        with kernel_lock.open("a") as guard:
            fcntl.flock(guard, operation)
            with root_lock.open("a") as handle:
                fcntl.flock(handle, operation)
                yield
    else:
        with root_lock.open("a") as handle:
            fcntl.flock(handle, operation)
            yield


def verified_file(root, name, target):
    evidence = checked(root, name)
    if evidence == target or evidence.is_relative_to(target):
        raise ValueError(f"Evidence would be removed with its target: {evidence}")
    if not evidence.is_file():
        raise ValueError(f"Evidence is absent: {evidence}")
    return evidence


def inspect_target(root, name):
    target = checked(root, name, generated=True)
    if not target.exists():
        raise ValueError("Already absent")
    try:
        return target, payload_info(target)
    except OSError as exc:
        raise ValueError(f"Cannot inspect {target}: {exc}") from exc



def payload_info(target):
    size = 0
    signature = hashlib.sha256()

    def inspect(path):
        nonlocal size
        if path.is_symlink() or path.is_mount() or protected_name(path):
            raise ValueError(f"Protected artifact entry: {path}")
        info = path.stat()
        if not path.is_dir():
            if not path.is_file():
                raise ValueError(f"Unsupported artifact entry: {path}")
            size += info.st_size
        signature.update(repr((str(path.relative_to(target)), info.st_dev, info.st_ino,
                               info.st_size, info.st_mtime_ns, info.st_ctime_ns)).encode())

    inspect(target)
    if target.is_dir():
        for directory, dirs, files in os.walk(target, followlinks=False):
            dirs.sort()
            for name in dirs + sorted(files):
                inspect(Path(directory) / name)
    return size, signature.hexdigest()


def protected_name(path):
    return (path.name in (".git", ".gitmodules", "HEAD")
            or path.suffix.lower() in {".pem", ".key", ".p12", ".pfx", ".log", ".md", ".png"}
            or "signing_key" in path.name.lower())


def claim(root, name, subsystem, kind):
    target = checked(root, name, generated=True)
    if not re_subsystem(subsystem) or kind not in KINDS:
        raise ValueError("Invalid subsystem or artifact type")
    if not target.parent.is_dir():
        raise ValueError("Create the designated build parent before claiming a directory")
    target.mkdir(exist_ok=False)
    owner = {"type": "Kitty build directory", "subsystem": subsystem, "kind": kind,
             "path": str(target.relative_to(root)), "claimed": timestamp(),
             "inode": target.stat().st_ino}
    write_json(target / ".kitty-owner.json", owner)
    return owner


def re_subsystem(name):
    return bool(name) and all(c.isascii() and (c.isalnum() or c in "-_") for c in name)


def owner_claim(root, target, subsystem, kind):
    """Check the claim of a complete build directory or one explicit output file."""
    if target.is_dir():
        directory = target
    else:
        if target.name == ".kitty-owner.json":
            raise ValueError("The build ownership marker is protected")
        directory = None
        for parent in target.parents:
            if parent == root / "build" or not parent.is_relative_to(root / "build"):
                break
            marker = parent / ".kitty-owner.json"
            if marker.exists() or marker.is_symlink():
                directory = parent
                break
        if directory is None:
            raise ValueError(f"No ownership claim for generated file: {target}")
    relative = str(directory.relative_to(root))
    marker = checked(root, Path(relative) / ".kitty-owner.json")
    owner = json.loads(marker.read_text())
    if (owner["type"] != "Kitty build directory" or owner["path"] != relative
            or owner["subsystem"] != subsystem or owner["kind"] != kind
            or owner["inode"] != directory.stat().st_ino):
        raise ValueError(f"Ownership claim does not match: {directory}")
    return {"path": relative, "inode": owner["inode"], "marker_sha256": sha(marker)}


def seal(root, spec, *, kernel_intermediate=False):
    if (spec["state"] != "verified" or not spec["revision"] or not spec["reproduce"]
            or not re_subsystem(spec["id"]) or not re_subsystem(spec["subsystem"])):
        raise ValueError("Cleanup receipt needs validation, revision, reproduction, and stable identifiers")
    if spec["kind"] not in KINDS or not spec["paths"] or not EVIDENCE <= spec["evidence"].keys():
        raise ValueError("Cleanup receipt lacks required targets or preservation evidence")
    file_hashes = spec.get("file_sha256", {})
    if not isinstance(file_hashes, dict) or any(
            name not in spec["paths"] or not isinstance(digest, str)
            or len(digest) != 64 or set(digest) - set("0123456789abcdef")
            for name, digest in file_hashes.items()):
        raise ValueError("Invalid preserved output checksum")
    items = []
    for name in spec["paths"]:
        target, (size, fingerprint) = inspect_target(root, name)
        if kernel_intermediate:
            if (spec["subsystem"] != "kernel" or target.parent.parent != root / "build/kernel/variants"
                    or target.name not in ("vmlinux.o", "vmlinux.unstripped", ".tmp_vmlinux1")
                    or not (target.parent / "built.json").is_file()):
                raise ValueError(f"Not a completed kernel linker intermediate: {target}")
        else:
            owner = owner_claim(root, target, spec["subsystem"], spec["kind"])
        for claimed in items:
            previous = Path(claimed["path"])
            if Path(name).is_relative_to(previous) or previous.is_relative_to(Path(name)):
                raise ValueError(f"Overlapping cleanup paths: {name}, {previous}")
        item = {"path": name, "bytes": size, "inode": target.stat().st_ino,
                "device": target.stat().st_dev, "fingerprint": fingerprint}
        if not kernel_intermediate:
            item["owner"] = owner
        expected = file_hashes.get(name)
        if expected is not None:
            if not target.is_file() or sha(target) != expected:
                raise ValueError(f"Output differs from its preserved checksum: {target}")
            item["sha256"] = expected
        items.append(item)
    evidence = {}
    for label, names in spec["evidence"].items():
        if not isinstance(names, list) or not names:
            raise ValueError(f"Missing preservation evidence: {label}")
        evidence[label] = []
        for name in names:
            for item in items:
                file = verified_file(root, name, checked(root, item["path"], generated=True))
            evidence[label].append({"path": name, "sha256": sha(file)})
    receipt = {**spec, "schema": 1, "sealed": timestamp(), "items": items, "evidence": evidence}
    store = plant(root, REGISTRY / "receipts")
    dest = store / (spec["id"] + ".json")
    if dest.exists():
        raise ValueError(f"Cleanup receipt already exists: {spec['id']}")
    write_json(dest, receipt)
    return receipt


def verify_receipt(root, receipt):
    if receipt["schema"] != 1 or receipt["state"] != "verified" or not EVIDENCE <= receipt["evidence"].keys():
        raise ValueError("Unsupported or incomplete cleanup receipt")
    registered = [(item, checked(root, item["path"], generated=True)) for item in receipt["items"]]
    if not any(path.exists() for _, path in registered):
        return []
    for items in receipt["evidence"].values():
        for item in items:
            evidence = checked(root, item["path"])
            if not evidence.is_file() or sha(evidence) != item["sha256"]:
                raise ValueError(f"Preservation evidence changed or is unavailable: {evidence}")
    candidates = []
    for item, path in registered:
        if not path.exists():
            continue
        path, (size, fingerprint) = inspect_target(root, item["path"])
        if "owner" in item and owner_claim(root, path, receipt["subsystem"], receipt["kind"]) != item["owner"]:
            raise ValueError(f"Ownership claim changed after approval: {path}")
        info = path.stat()
        if ((size, info.st_ino, info.st_dev, fingerprint)
                != (item["bytes"], item["inode"], item["device"], item["fingerprint"])):
            raise ValueError(f"Target changed after approval: {path}")
        if "sha256" in item and (not path.is_file() or sha(path) != item["sha256"]):
            raise ValueError(f"Output checksum changed after approval: {path}")
        for items in receipt["evidence"].values():
            for evidence in items:
                verified_file(root, evidence["path"], path)
        candidates.append((path, size))
    return candidates


def receipts(root):
    store = plant(root, REGISTRY / "receipts")
    accepted, rejected = [], []
    for path in store.glob("*.json"):
        if not path.is_file() or path.is_symlink():
            rejected.append({"id": path.stem, "reason": "Receipt is not a regular file"})
            continue
        try:
            contents = json.loads(path.read_text())
            if not isinstance(contents, dict) or contents.get("id") != path.stem:
                raise ValueError("Receipt identifier does not match its filename")
            accepted.append(contents)
        except (ValueError, OSError) as exc:
            rejected.append({"id": path.stem, "reason": f"Invalid receipt: {exc}"})
    return sorted(accepted, key=lambda item: item.get("sealed", ""), reverse=True), rejected


def inventory(root, config, profile):
    free = shutil.disk_usage(root).free
    levels = config["thresholds"]
    known, skipped = receipts(root)
    plan = []
    cache_count = 0
    cache_size = 0
    for receipt in known:
        try:
            items = verify_receipt(root, receipt)
        except (KeyError, TypeError, ValueError, OSError) as exc:
            skipped.append({"id": receipt["id"], "reason": str(exc)})
            continue
        if not items:
            continue
        kind = receipt["kind"]
        keep = profile == "archive" or kind == "temporary" or profile == "minimal"
        if profile == "balanced" and free < levels["automatic_gib"] * GIB and kind == "intermediate":
            keep = True
        if profile in ("balanced", "development") and kind == "incremental":
            budget = config[profile]
            size = sum(count for _, count in items)
            within_budget = (cache_count < budget["keep_recent"]
                             and cache_size + size <= budget["cache_budget_gib"] * GIB)
            if within_budget:
                cache_count += 1
                cache_size += size
            keep = not within_budget and free < levels["automatic_gib"] * GIB
        if not keep:
            skipped.append({"id": receipt["id"], "paths": [str(path.relative_to(root)) for path, _ in items],
                            "reason": f"Retained by the {profile} profile"})
            continue
        plan.append({"receipt": receipt, "items": items})
    return free, plan, skipped


def report(root, mode, profile, free, entries, skipped, removed):
    lines = [{"id": group["receipt"]["id"], "revision": group["receipt"]["revision"],
              "reason": group["receipt"]["reason"], "reproduce": group["receipt"]["reproduce"],
              "preserved": group["receipt"]["evidence"],
              "paths": [{"path": str(path.relative_to(root)), "bytes": size}
                        for path, size in group["items"]]}
             for group in entries]
    available = shutil.disk_usage(root).free
    data = {"at": timestamp(), "action": mode, "profile": profile,
            "eligible": lines, "skipped": skipped, "removed": removed,
            "verified": "Evidence hash and registered ownership checked for listed candidates",
            "original_eligible_bytes": sum(row["bytes"] for section in lines for row in section["paths"]),
            "protected": ["sources and Git history", "active and unregistered builds", "releases",
                          "logs and screenshots", "signing keys", "user files and host systems"],
            "free_before_bytes": free, "free_after_bytes": available,
            "filesystem_used_bytes": shutil.disk_usage(root).used,
            "removed_bytes": sum(item["bytes"] for item in removed),
            "filesystem_delta_bytes": available - free if removed else 0}
    if mode in ("safe", "archive"):
        folder = plant(root, "logs/storage")
        name = dt.datetime.now(dt.timezone.utc).strftime("%Y%m%dT%H%M%S.%fZ")
        write_json(folder / f"{name}.json", data)
        markdown = [f"# Kitty storage transaction {name}", "",
                    f"Mode: {mode}. Profile: {profile}.",
                    f"Free bytes before: {free}. After: {available}.",
                    f"Removed artifact bytes: {data['removed_bytes']}.", "", "## Removed", ""]
        markdown += [f"- {item['path']} ({item['bytes']} bytes), receipt {item['id']}, {item['reason']}"
                     for item in removed]
        markdown += ["", "## Skipped", ""] + [f"- {item['id']}: {item['reason']}" for item in skipped]
        markdown += ["", f"See [{name}.json]({name}.json) for commits, verified evidence and rebuild commands."]
        (folder / f"{name}.md").write_text("\n".join(markdown) + "\n")
    return data


def relocate(root, target, destination, receipt):
    destination = destination.resolve(strict=True)
    if (not destination.is_dir() or destination.is_relative_to(root)
            or destination.stat().st_dev == root.stat().st_dev):
        raise ValueError("Archive destination must be a directory on a separate filesystem")
    prefix = receipt["id"] + "-" + target.name
    archive = destination / (prefix + ".tar")
    if archive.exists() or archive.is_symlink():
        raise ValueError(f"Archive destination already exists: {archive}")
    with tempfile.NamedTemporaryFile(dir=destination, suffix=".tar") as pending:
        with tarfile.open(pending.name, "w") as tar:
            tar.add(target, arcname=target.name)
        with tarfile.open(pending.name) as tar:
            for member in tar:
                if member.isdir():
                    continue
                entry = Path(member.name)
                original = target.parent / entry
                if not original.is_relative_to(target) or not member.isfile():
                    raise ValueError("Unexpected archived member")
                with tar.extractfile(member) as stream:
                    if hashlib.file_digest(stream, "sha256").hexdigest() != sha(original):
                        raise ValueError(f"Archive checksum failed: {entry}")
        digest = sha(Path(pending.name))
        # Publish without replacing a concurrently created archive.
        os.link(pending.name, archive)
    check = destination / (prefix + ".sha256")
    with check.open("x") as stream:
        stream.write(f"{digest}  {archive.name}\n")
    return {"archive": str(archive), "sha256": digest}


def manage(root, mode, profile=None, destination=None):
    config = policy(root)
    profile = profile or config["profile"]
    if mode == "archive" and destination is None:
        raise ValueError("--archive requires an explicitly selected external --destination")
    if mode == "archive":
        profile = "archive"
    try:
        with locked(root, kernel=mode in ("safe", "archive"), shared=mode not in ("safe", "archive")):
            free, entries, skipped = inventory(root, config, profile)
            initial = list(entries)
            removed = []
            if mode == "safe" and profile == "archive":
                skipped.append({"id": "archive-policy", "reason": "Explicit --archive and destination required"})
            if mode == "archive" or mode == "safe" and profile != "archive":
                failures = []
                for group in entries:
                    receipt = group["receipt"]
                    try:
                        for path, size in verify_receipt(root, receipt):
                            before = payload_info(path)
                            saved = relocate(root, path, destination, receipt) if mode == "archive" else {}
                            if payload_info(path) != before:
                                raise ValueError(f"Target changed while preparing removal: {path}")
                            if path.is_dir():
                                if not shutil.rmtree.avoids_symlink_attacks:
                                    raise ValueError("Recursive deletion lacks symlink protection")
                                shutil.rmtree(path)
                            else:
                                path.unlink()
                            removed.append({"id": receipt["id"], "path": str(path.relative_to(root)),
                                            "bytes": size, "reason": receipt["reason"], **saved})
                    except (ValueError, OSError) as exc:
                        failures.append({"id": receipt["id"], "reason": str(exc)})
                skipped += failures
            return report(root, mode, profile, free, initial, skipped, removed)
    except BlockingIOError:
        return report(root, mode, profile, shutil.disk_usage(root).free, [],
                      [{"id": "active-build-lock", "reason": "Build or retention operation is active"}], [])


def kernel_milestone(root, out, build, test, logs, arguments):
    """Seal the kernel's large linker scratch files after the package and guest are verified."""
    release = build["kernelrelease"]
    bundle = checked(root, Path("releases/kernel") / release / out.name)
    manifest = json.loads((bundle / "manifest.json").read_text())
    if manifest["build"] != build or not test.get("package_integrity") or test.get("image_only"):
        raise ValueError("A successfully tested matching package is required for kernel retention")
    chosen = []
    for path in (root / "logs/kernel").rglob("build.json"):
        record = json.loads(path.read_text())
        if (record.get("result") == "success"
                and all(record.get(field) == build[field]
                        for field in ("commit", "config_sha256", "kernelrelease"))):
            chosen.append(path)
    if not chosen:
        raise ValueError("No completed compilation record exists outside this kernel output")
    build_log = max(chosen, key=lambda path: path.stat().st_mtime)
    targets = [path for name in ("vmlinux.o", "vmlinux.unstripped", ".tmp_vmlinux1")
               if (path := out / name).is_file()]
    if not targets:
        return None
    identity = "kernel-" + out.name
    store = plant(root, REGISTRY / "receipts")
    with locked(root, kernel=True):
        if (store / (identity + ".json")).exists():
            return None
        preserve = plant(root, REGISTRY / "reproduction" / out.name)
        configs = []
        for name in (".config", "base.config", "kitty.config", "base-config-migration.json",
                     "module-inventory.txt", "configuration.json"):
            path = out / name
            if path.is_file():
                copy = preserve / name
                shutil.copy2(path, copy)
                configs.append(copy)
        sidecars = []
        for name in ("configuration.log", "environment.log", "compilation.log", "modules.log"):
            path = build_log.parent / name
            if path.is_file():
                sidecars.append(path)
        test_sidecars = [logs / "summary.json"]
        for run in test["runs"]:
            test_sidecars.append(root / run["serial"])
            if run.get("screenshot"):
                test_sidecars.append(root / run["screenshot"])
        reproduction = preserve / "reproduction.json"
        build_args = [arg for arg in arguments if arg not in ("--screenshot", "--image-only")]
        write_json(reproduction, {
            "workspace_command": shlex.join(["kernel/scripts/kitty-kernel", "build", *build_args]),
            "original_test_arguments": arguments, "build": build,
            "note": "Use the preserved config and optional base/module inventory with the recorded source revision.",
        })
        assets = {
            "build": [build_log, *sidecars], "test": test_sidecars, "configuration": configs,
            "source": [root / "kernel/manifests/upstream.json", root / "kernel/patches/series",
                       root / "kernel/patches/diagnostics/0001-boot-release-marker.patch"],
            "reproduction": [reproduction],
            "package": [bundle / "manifest.json", bundle / "SHA256SUMS",
                        *(bundle / name for name in manifest["files"])],
            "documentation": [root / "kernel/documentation/README.md",
                              root / "docs/development/KERNEL-STATUS.md"],
        }
        if build["requested"].get("CONFIG_KITTY_BRANDING") == "y":
            assets["source"] += [root / "kernel/patches/series.identity",
                                 root / "kernel/patches/branding/0002-kitty-boot-identity.patch"]
        spec = {"id": identity, "subsystem": "kernel", "kind": "intermediate", "state": "verified",
                "revision": build["commit"], "reproduce": str(reproduction.relative_to(root)),
                "reason": "Temporary linker inputs can be rebuilt from the verified staged release inputs",
                "paths": [str(path.relative_to(root)) for path in targets],
                "evidence": {key: [str(path.relative_to(root)) for path in paths]
                             for key, paths in assets.items()}}
        seal(root, spec, kernel_intermediate=True)
    config = policy(root)
    if config["profile"] == "minimal" or shutil.disk_usage(root).free < config["thresholds"]["automatic_gib"] * GIB:
        return manage(root, "safe")
    return None


def preflight(root, small):
    config = policy(root)
    free = shutil.disk_usage(root).free
    if free < config["thresholds"]["automatic_gib"] * GIB:
        manage(root, "safe")
        free = shutil.disk_usage(root).free
    peak = config["build"]["small_peak_gib" if small else "full_peak_gib"]
    reserve = config["build"]["reserve_gib"]
    limit = config["thresholds"]
    if free < limit["pause_gib"] * GIB or (
            free < limit["restrict_gib"] * GIB and not small) or free < (peak + reserve) * GIB:
        raise ValueError(f"New build paused: {free // GIB} GiB available, "
                         f"planned peak {peak} GiB plus {reserve} GiB reserve")


def workspace_status(root, config, *, sizes=False):
    free = shutil.disk_usage(root).free / GIB
    levels = config["thresholds"]
    states = [("pause_gib", "pause new builds"), ("restrict_gib", "restrict storage-intensive builds"),
              ("automatic_gib", "automatic retention cleanup"), ("review_gib", "review")]
    state = next((label for limit, label in states if free < levels[limit]), "normal")
    directories = []
    for path in sorted((root / "build/kernel/variants").glob("*")):
        if path.is_dir() and not path.is_symlink():
            directories.append({"path": str(path.relative_to(root)),
                                "build_record": "completed" if (path / "built.json").is_file()
                                else "incomplete",
                                "retention": "protected unless a verified receipt lists the artifact"})
    protected = ["kernel/source", "releases", "logs", "old kernel config", "kernel/history.git"]
    if sizes:
        paths = [root / entry["path"] for entry in directories]
        paths += [root / name for name in protected if (root / name).exists()]
        if paths:
            measured = subprocess.run(["du", "-s", "-B1", "--", *paths], text=True,
                                      capture_output=True, check=False)
            totals = {}
            for line in measured.stdout.splitlines():
                size, separator, name = line.partition("\t")
                if separator and size.isdigit():
                    totals[str(Path(name).relative_to(root))] = int(size)
            for entry in directories:
                entry["storage_bytes"] = totals.get(entry["path"])
            storage = {name: totals.get(name) for name in protected}
        else:
            storage = {}
    else:
        storage = {}
    records = sorted((root / "logs/storage").glob("*.json"))
    return {"state": state, "protected_storage_bytes": storage, "thresholds": levels, "kernel_variants": directories,
            "latest_transaction": str(records[-1].relative_to(root)) if records else None}


def print_report(data):
    rose = "\033[38;5;211m" if sys.stdout.isatty() and "NO_COLOR" not in os.environ else ""
    reset = "\033[0m" if rose else ""
    print(f"{rose}Kitty storage · {data['profile']}{reset}")
    print(f"Free {data['free_before_bytes'] / GIB:.2f} → {data['free_after_bytes'] / GIB:.2f} GiB")
    print(f"Eligible {data['original_eligible_bytes']} bytes. Removed {data['removed_bytes']} bytes.")
    if "state" in data:
        print(f"Capacity policy: {data['state']}")
    if data.get("latest_transaction"):
        print("Latest transaction: " + data["latest_transaction"])
    for entry in data["eligible"]:
        for item in entry["paths"]:
            print(f"  eligible {item['path']} ({item['bytes']} bytes) · {entry['id']}")
    total = sum(len(entry["paths"]) for entry in data["eligible"])
    for index, item in enumerate(data["removed"], 1):
        print(f"  {100 * index // total}% removed {item['path']}")
    for skip in data["skipped"]:
        print(f"  skipped {skip['id']} · {skip['reason']}")
    print("Protected: " + ", ".join(data["protected"]))
    print(data["verified"])


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    modes = parser.add_mutually_exclusive_group(required=True)
    for name in ("audit", "dry-run", "safe", "report", "archive", "status"):
        modes.add_argument("--" + name, dest="mode", action="store_const", const=name)
    modes.add_argument("--claim", type=Path)
    modes.add_argument("--seal", type=Path)
    parser.add_argument("--subsystem")
    parser.add_argument("--kind", choices=sorted(KINDS), default="temporary")
    parser.add_argument("--profile", choices=PROFILES)
    parser.add_argument("--destination", type=Path)
    parser.add_argument("--json", action="store_true")
    args = parser.parse_args()
    try:
        if args.claim is not None:
            with locked(ROOT, kernel=True):
                result = claim(ROOT, str(args.claim), args.subsystem or "", args.kind)
        elif args.seal is not None:
            with locked(ROOT, kernel=True):
                result = seal(ROOT, json.loads(args.seal.read_text()))
        else:
            result = manage(ROOT, args.mode, args.profile, args.destination)
            if args.mode in ("audit", "report", "status"):
                result.update(workspace_status(ROOT, policy(ROOT), sizes=args.mode == "audit"))
        if args.json or args.claim is not None or args.seal is not None:
            print(json.dumps(result, indent=2, sort_keys=True))
        else:
            print_report(result)
    except (ValueError, KeyError, OSError, tarfile.TarError) as exc:
        parser.exit(1, f"kitty-clean: {exc}\n")
