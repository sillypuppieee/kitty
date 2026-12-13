"""Retention safety regression tests using a disposable workspace."""
from pathlib import Path
import shutil
import tempfile
import unittest

import kitty_storage as storage


class RetentionTest(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory(prefix="kitty-clean-test-",
                                           dir=storage.plant(storage.ROOT, "build/storage-tests"))
        self.addCleanup(tmp.cleanup)
        self.root = Path(tmp.name)
        (self.root / "config").mkdir()
        shutil.copy(storage.ROOT / "config/storage.toml", self.root / "config")
        storage.plant(self.root, "build/fixture")
        storage.plant(self.root, "logs")
        (self.root / "logs/verified.txt").write_text("build, artifact and guest assertions passed\n")

    def claim_and_seal(self, name, kind="temporary"):
        relative = f"build/fixture/{name}"
        storage.claim(self.root, relative, "fixture", kind)
        artifact = self.root / relative
        (artifact / "test.o").write_bytes(b"owned fixture payload")
        storage.seal(self.root, {
            "id": name, "subsystem": "fixture", "kind": kind, "state": "verified",
            "revision": "fixture revision", "reproduce": "disposable receipt test",
            "reason": "regenerable test fixture", "paths": [relative],
            "evidence": {label: ["logs/verified.txt"] for label in storage.EVIDENCE},
        })
        return artifact

    def test_dry_run_then_safe(self):
        target = self.claim_and_seal("eligible")
        self.assertEqual(len(storage.manage(self.root, "dry-run")["eligible"]), 1)
        self.assertTrue(target.exists())
        self.assertEqual(len(storage.manage(self.root, "safe")["removed"]), 1)
        self.assertFalse(target.exists())
        self.assertTrue((self.root / "logs/verified.txt").is_file())
        self.assertEqual(len(list((self.root / "logs/storage").glob("*.json"))), 1)

    def test_lock_protects_active_build(self):
        target = self.claim_and_seal("busy")
        with storage.locked(self.root, kernel=True, shared=True):
            result = storage.manage(self.root, "safe")
        self.assertFalse(result["removed"])
        self.assertTrue(target.exists())
        self.assertEqual(result["skipped"][0]["id"], "active-build-lock")

    def test_same_size_modification_blocks_cleanup(self):
        target = self.claim_and_seal("edited")
        (target / "test.o").write_bytes(b"oWned fixture payload")
        result = storage.manage(self.root, "safe")
        self.assertFalse(result["removed"])
        self.assertTrue(target.exists())
        self.assertIn("changed", result["skipped"][0]["reason"])

    def test_modified_evidence_blocks_cleanup(self):
        target = self.claim_and_seal("lost-evidence")
        (self.root / "logs/verified.txt").write_text("test failed")
        self.assertFalse(storage.manage(self.root, "safe")["removed"])
        self.assertTrue(target.exists())

    def test_protect_unclaimed_dirs_and_unsafe_paths(self):
        unowned = storage.plant(self.root, "build/fixture/unclaimed")
        (unowned / "user.bin").write_bytes(b"user files")
        self.assertFalse(storage.manage(self.root, "safe")["removed"])
        self.assertTrue(unowned.exists())
        with self.assertRaises(ValueError):
            storage.checked(self.root, "../outside", generated=True)
        with self.assertRaises(ValueError):
            storage.checked(self.root, "logs/verified.txt", generated=True)
        (self.root / "build/fixture/escape").symlink_to(self.root / "logs")
        with self.assertRaises(ValueError):
            storage.checked(self.root, "build/fixture/escape/verified.txt", generated=True)

    def test_protect_signing_keys(self):
        target = self.claim_and_seal("retained-key")
        (target / "signing_key.pem").write_text("synthetic key fixture")
        result = storage.manage(self.root, "safe")
        self.assertFalse(result["removed"])
        self.assertIn("Protected artifact entry", result["skipped"][0]["reason"])

    def test_archive_needs_external_destination(self):
        target = self.claim_and_seal("archive")
        with self.assertRaises(ValueError):
            storage.manage(self.root, "archive")
        self.assertFalse(storage.manage(self.root, "archive", destination=self.root / "logs")["removed"])
        self.assertTrue(target.exists())

    def test_archive_profile_safe_does_not_remove(self):
        target = self.claim_and_seal("archive-profile")
        self.assertFalse(storage.manage(self.root, "safe", profile="archive",
                                        destination=self.root / "logs")["removed"])
        self.assertTrue(target.exists())


if __name__ == "__main__":
    unittest.main()
