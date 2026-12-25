"""Compare upstream Portage and KAT against the same offline package fixture."""

import json
import os
from pathlib import Path
import re
import subprocess
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[3]
UPSTREAM = ROOT / "upstream/portage/bin/emerge"
DOWNSTREAM = ROOT / "kitty/package-manager/source/bin/kat"


def without_resolver_time(text):
    return re.sub(r"(?m)^Dependency resolution took [0-9.]+ s ",
                  "Dependency resolution took <elapsed> s ", text)


class EmergeParity(unittest.TestCase):
    def setUp(self):
        base = ROOT / "build/package-manager"
        base.mkdir(parents=True, exist_ok=True)
        scratch = tempfile.TemporaryDirectory(prefix="pretend-", dir=base)
        self.addCleanup(scratch.cleanup)
        self.root = Path(scratch.name)
        self.repo = self.root / "repo"
        for folder in ("etc/portage", "home", "tmp", "repo/profiles/default", "repo/metadata"):
            (self.root / folder).mkdir(parents=True)
        (self.repo / "profiles/repo_name").write_text("fixture\n")
        (self.repo / "profiles/categories").write_text("app-test\n")
        (self.repo / "profiles/default/make.defaults").write_text('ARCH="amd64"\n')
        (self.repo / "metadata/layout.conf").write_text("masters =\nthin-manifests = true\n")
        config = self.root / "etc/portage"
        (config / "make.profile").symlink_to(self.repo / "profiles/default")
        (config / "repos.conf").write_text(
            f"[DEFAULT]\nmain-repo = fixture\n[fixture]\nlocation = {self.repo}\nauto-sync = no\n"
        )
        (config / "make.conf").write_text(
            'CHOST="x86_64-pc-linux-gnu"\nACCEPT_KEYWORDS="amd64"\n'
            'FEATURES="-news"\nFETCHCOMMAND="/bin/false"\nRESUMECOMMAND="/bin/false"\n'
        )
        for name, dependencies in (("support", ""), ("example", "app-test/support")):
            package = self.repo / "app-test" / name
            package.mkdir(parents=True)
            (package / f"{name}-1.ebuild").write_text(
                f'EAPI=8\nDESCRIPTION="Kitty offline test {name}"\nSLOT="0"\n'
                f'KEYWORDS="amd64"\nRDEPEND="{dependencies}"\n'
            )
        self.env = {"PATH": os.environ["PATH"], "HOME": str(self.root / "home"),
                    "LC_ALL": "C.UTF-8", "PORTAGE_CONFIGROOT": str(self.root),
                    "ROOT": str(self.root), "SYSROOT": str(self.root),
                    "PORTAGE_TMPDIR": str(self.root / "tmp")}

    def invoke(self, program, arguments, *, journal=False):
        env = dict(self.env)
        with tempfile.TemporaryFile(dir=self.root) as stream:
            if journal:
                env["KITTY_EVENT_FD"] = str(stream.fileno())
            result = subprocess.run([program, "--color=n", *arguments], env=env,
                                    pass_fds=(stream.fileno(),) if journal else (),
                                    stdout=subprocess.PIPE, stderr=subprocess.STDOUT,
                                    timeout=30)
            stream.seek(0)
            raw_events = stream.read()
            events = [json.loads(line) for line in raw_events.splitlines()]
        evidence = os.environ.get("KITTY_TEST_EVIDENCE")
        if evidence:
            destination = Path(evidence)
            label = f"{self._testMethodName}-{'downstream' if program == DOWNSTREAM else 'upstream'}"
            (destination / f"{label}.log").write_bytes(result.stdout)
            if journal:
                (destination / f"{label}.jsonl").write_bytes(raw_events)
        result.stdout = result.stdout.decode("utf-8")
        return result, events

    def test_no_opt_in_preserves_version_output(self):
        upstream, _ = self.invoke(UPSTREAM, ["--version"])
        downstream, events = self.invoke(DOWNSTREAM.with_name("emerge"), ["--version"])
        self.assertEqual(upstream.returncode, 0, upstream.stdout)
        self.assertEqual(upstream.stdout, downstream.stdout)
        self.assertEqual(events, [])

    def test_authoritative_dependency_plan_and_raw_output(self):
        args = ["--pretend", "--package-moves=n", "--autounmask=n", "app-test/example"]
        upstream, _ = self.invoke(UPSTREAM, args)
        downstream, events = self.invoke(DOWNSTREAM, args, journal=True)
        self.assertEqual(upstream.returncode, 0, upstream.stdout)
        self.assertEqual(downstream.returncode, upstream.returncode)
        self.assertIn("app-test/support", downstream.stdout)
        self.assertEqual(without_resolver_time(upstream.stdout),
                         without_resolver_time(downstream.stdout))
        self.assertEqual([event["event"] for event in events],
                         ["transaction_started", "resolution_started", "resolution_finished", "install_plan", "transaction_finished"])
        self.assertEqual(events[0]["transaction"], events[1]["transaction"])
        self.assertEqual(events[2]["exit_status"], 0)
        self.assertEqual(
            [(job["package"], job["method"], job["repository"])
             for job in events[3]["jobs"]],
            [("app-test/support-1", "ebuild", "fixture"),
             ("app-test/example-1", "ebuild", "fixture")],
        )
        self.assertEqual(events[-1]["exit_status"], 0)

    def test_minimal_progress_works_without_journal(self):
        args = ["--pretend", "--package-moves=n", "--autounmask=n",
                "--kitty-progress=minimal", "app-test/example"]
        result, events = self.invoke(DOWNSTREAM, args)
        self.assertEqual(result.returncode, 0, result.stdout)
        self.assertIn("KAT Resolving dependencies", result.stdout)
        self.assertIn("KAT Dependency planning returned status 0", result.stdout)
        self.assertIn("app-test/support", result.stdout)
        self.assertNotIn("\x1b", result.stdout)
        self.assertEqual(events, [])

    def test_kat_command_identity(self):
        for program in (DOWNSTREAM, DOWNSTREAM.with_name("emerge")):
            for argument, status in (("--help", 0), ("--status", 1)):
                result, _ = self.invoke(program, [argument])
                self.assertEqual(result.returncode, status, result.stdout)
                self.assertIn("kat", result.stdout)
                self.assertNotRegex(result.stdout, r"(?i)\bemerge\b")

    def test_approved_overlay_is_transaction_local(self):
        overlay = self.root / "approved"
        for folder in ("profiles", "metadata", "app-test/approved"):
            (overlay / folder).mkdir(parents=True, exist_ok=True)
        (overlay / "profiles/repo_name").write_text("approved-fixture\n")
        (overlay / "profiles/categories").write_text("app-test\n")
        (overlay / "metadata/layout.conf").write_text("masters = fixture\nthin-manifests = true\n")
        (overlay / "app-test/approved/approved-1.ebuild").write_text(
            'EAPI=8\nDESCRIPTION="Approved fixture"\nSLOT="0"\nKEYWORDS="amd64"\n'
        )
        config = self.root / "etc/portage"
        catalog = config / "kitty-repositories.toml"
        catalog.write_text(
            '[repositories.unavailable]\nlocation = "/nonexistent"\n'
            '[repositories.approved-fixture]\n'
            f'location = "{overlay}"\nmasters = ["fixture"]\n'
        )
        original = (config / "repos.conf").read_bytes()
        args = ["--pretend", "--package-moves=n", "--autounmask=n", "--verbose"]
        ordinary, events = self.invoke(DOWNSTREAM, [*args, "app-test/example"], journal=True)
        self.assertEqual(ordinary.returncode, 0, ordinary.stdout)
        self.assertNotIn("repository_activated", [event["event"] for event in events])
        approved, events = self.invoke(DOWNSTREAM, [*args, "app-test/approved"], journal=True)
        self.assertEqual(approved.returncode, 0, approved.stdout)
        self.assertIn("app-test/approved-1", approved.stdout)
        self.assertTrue(any(event.get("repository") == "approved-fixture" for event in events))
        self.assertEqual(original, (config / "repos.conf").read_bytes())
        for target in ("approved", "=approved-1", "approved::approved-fixture"):
            with self.subTest(target=target):
                plan, events = self.invoke(DOWNSTREAM, [*args, target], journal=True)
                self.assertEqual(plan.returncode, 0, plan.stdout)
                self.assertIn("app-test/approved-1", plan.stdout)
                self.assertIn("repository_activated", [event["event"] for event in events])
        self.assertEqual(original, (config / "repos.conf").read_bytes())
        # A common short name must keep resolving to the active repository.
        duplicate = overlay / "app-test/example"
        duplicate.mkdir()
        (duplicate / "example-2.ebuild").write_text(
            (overlay / "app-test/approved/approved-1.ebuild").read_text()
        )
        result, events = self.invoke(DOWNSTREAM, [*args, "example"], journal=True)
        self.assertEqual(result.returncode, 0, result.stdout)
        self.assertIn("app-test/example-1", result.stdout)
        self.assertNotIn("repository_activated", [event["event"] for event in events])
        catalog.unlink()
        unavailable, _ = self.invoke(DOWNSTREAM, [*args, "app-test/approved"])
        self.assertNotEqual(unavailable.returncode, 0)

    def test_unavailable_package_keeps_failure_status(self):
        args = ["--pretend", "--package-moves=n", "--autounmask=n", "app-test/missing"]
        upstream, _ = self.invoke(UPSTREAM, args)
        downstream, events = self.invoke(DOWNSTREAM, args, journal=True)
        self.assertNotEqual(upstream.returncode, 0)
        self.assertIn("app-test/missing", upstream.stdout)
        self.assertNotIn("Traceback", upstream.stdout)
        self.assertEqual(downstream.returncode, upstream.returncode)
        self.assertIn("kat:", downstream.stdout)
        self.assertNotRegex(downstream.stdout, r"\bemerge\b")
        self.assertEqual(without_resolver_time(upstream.stdout.replace("emerge:", "kat:")),
                         without_resolver_time(downstream.stdout))
        self.assertEqual(events[-1]["exit_status"], upstream.returncode)


if __name__ == "__main__":
    unittest.main()
