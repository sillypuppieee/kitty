# SPDX-License-Identifier: GPL-2.0-only
"""Check old format-1 registrations on freshly prepared source trees."""
import hashlib
import json
import os
from pathlib import Path
import sys
import tempfile
import unittest
from unittest.mock import patch

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "source/lib"))
from _emerge import kat_modifications as mods


class CarryForward(unittest.TestCase):
    def setUp(self):
        temporary = tempfile.TemporaryDirectory(dir=Path.cwd())
        self.addCleanup(temporary.cleanup)
        root = Path(temporary.name)
        self.env = {
            "PORTAGE_CONFIGROOT": str(root), "CATEGORY": "app-test", "PN": "demo",
            "PF": "demo-2", "PORTAGE_REPO_NAME": "example", "WORKDIR": str(root / "work"),
            "T": str(root / "temp"), "PORTAGE_BUILDDIR": str(root), "DISTDIR": str(root),
        }
        for directory in ("work/demo-2", "temp", "build-info"):
            (root / directory).mkdir(parents=True)
        self.file = root / "work/demo-2/message"
        self.file.write_text("before\n")
        self.registry = root / "etc/portage/kitty-modifications/app-test/demo.kat"
        self.registry.parent.mkdir(parents=True)
        self.receipt = root / "build-info/KITTY_MODIFICATIONS"
        self.diff = """diff --git a/demo-1/message b/demo-1/message
--- a/demo-1/message
+++ b/demo-1/message
@@ -1 +1 @@
-before
+after
"""
        self.document = f"""[kat]
format = 1
name = "Older patch"
[package]
atom = "app-test/demo"
repository = "example"
version = "1"
baseline = "{'a' * 40}"
[patch]
unified = {json.dumps(self.diff)}
"""
        self.registry.write_text(self.document)
        self.registry.chmod(0o600)

    def test_versioned_directory_and_provenance(self):
        original = self.registry.read_bytes()
        mods.apply_prepared(self.env)
        self.assertEqual(self.file.read_text(), "after\n")
        self.assertEqual(self.registry.read_bytes(), original)
        receipt = json.loads(self.receipt.read_text())
        self.assertEqual(receipt["modifications"][0]["sha256"], hashlib.sha256(original).hexdigest())

    def test_context_conflict_leaves_entire_series_unapplied(self):
        series = self.registry.with_suffix(".kat.d")
        series.mkdir()
        (series / "0020.kat").write_text(self.document.replace("-before", "-conflict"))
        with self.assertRaisesRegex(ValueError, "0020.kat"):
            mods.apply_prepared(self.env)
        self.assertEqual(self.file.read_text(), "before\n")
        self.assertFalse(self.receipt.exists())

    def test_exact_version_still_checks_baseline(self):
        self.env["PF"] = "demo-1"
        with self.assertRaisesRegex(ValueError, "baseline"):
            mods.apply_prepared(self.env)
        self.assertEqual(self.file.read_text(), "before\n")

    def test_repository_downgrade_and_pin_guards(self):
        for key, value in [("PORTAGE_REPO_NAME", "other"), ("PF", "demo-0.9")]:
            with patch.dict(self.env, {key: value}), self.assertRaises(ValueError):
                mods.apply_prepared(self.env)
        self.registry.write_text(self.document + '\n[package.source_sha256]\n"demo-1.tar" = "' + "f"*64 + '"\n')
        with self.assertRaisesRegex(ValueError, "distfiles"):
            mods.apply_prepared(self.env)
        self.assertEqual(self.file.read_text(), "before\n")

    def test_private_preview_and_plain_build(self):
        from types import SimpleNamespace
        pkg = SimpleNamespace(operation="merge", root_config=SimpleNamespace(settings=self.env),
                              cp="app-test/demo", cpv="app-test/demo-2")
        with patch.object(os, "access", return_value=False):
            self.assertIn("demo.kat", next(mods.check_plan([pkg], preview=True)))
        with patch.dict(os.environ, {"KITTY_STANDARD":"1"}):
            self.assertEqual(list(mods.check_plan([pkg])), [])
            mods.apply_prepared(self.env)
        self.assertEqual(self.file.read_text(), "before\n")


if __name__ == "__main__":
    unittest.main()
