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

    def file_receipt(self, path, digest=None):
        relative = str(path.relative_to(self.root))
        return storage.seal(self.root, {
            "id": "file-output", "subsystem": "fixture", "kind": "temporary",
            "state": "verified", "revision": "fixture revision",
            "reproduce": "disposable file receipt test", "reason": "regenerable output",
            "paths": [relative],
            "file_sha256": {relative: digest} if digest is not None else {},
            "evidence": {label: ["logs/verified.txt"] for label in storage.EVIDENCE},
        })

    def test_remove_only_claimed_output_file(self):
        relative = "build/fixture/mixed"
        storage.claim(self.root, relative, "fixture", "temporary")
        directory = self.root / relative
        output = directory / "generated.bin"
        output.write_bytes(b"reproducible output")
        (directory / "evidence.log").write_text("preserved")
        (directory / "signing_key.pem").write_text("synthetic key fixture")
        (directory / "external").symlink_to(self.root / "logs")
        self.file_receipt(output, storage.sha(output))
        self.assertTrue(output.exists())
        self.assertEqual(len(storage.manage(self.root, "safe")["removed"]), 1)
        self.assertFalse(output.exists())
        self.assertTrue((directory / ".kitty-owner.json").is_file())
        self.assertTrue((directory / "evidence.log").is_file())
        self.assertTrue((directory / "signing_key.pem").is_file())
        self.assertTrue((directory / "external").is_symlink())

    def test_unclaimed_file_cannot_be_sealed(self):
        directory = storage.plant(self.root, "build/fixture/unclaimed")
        output = directory / "user.bin"
        output.write_bytes(b"user file")
        with self.assertRaises(ValueError):
            self.file_receipt(output)
        self.assertTrue(output.exists())

    def test_file_claim_change_blocks_cleanup(self):
        relative = "build/fixture/claimed"
        storage.claim(self.root, relative, "fixture", "temporary")
        directory = self.root / relative
        output = directory / "generated.bin"
        output.write_bytes(b"output")
        self.file_receipt(output)
        marker = directory / ".kitty-owner.json"
        marker.write_text(marker.read_text() + "\n")
        result = storage.manage(self.root, "safe")
        self.assertFalse(result["removed"])
        self.assertTrue(output.exists())
        self.assertIn("Ownership claim changed", result["skipped"][0]["reason"])

    def test_protected_files_cannot_be_sealed(self):
        relative = "build/fixture/protected"
        storage.claim(self.root, relative, "fixture", "temporary")
        directory = self.root / relative
        for name in ("signing_key.pem", "evidence.log", ".kitty-owner.json"):
            path = directory / name
            if not path.exists():
                path.write_text("preserved")
            with self.assertRaises(ValueError):
                self.file_receipt(path)

    def test_wrong_preserved_output_checksum_is_rejected(self):
        relative = "build/fixture/incorrect"
        storage.claim(self.root, relative, "fixture", "temporary")
        output = self.root / relative / "generated.bin"
        output.write_bytes(b"generated")
        with self.assertRaisesRegex(ValueError, "preserved checksum"):
            self.file_receipt(output, "0" * 64)
        self.assertTrue(output.exists())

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
