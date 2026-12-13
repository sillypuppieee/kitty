"""Exercise benchmark matching with disposable SQLite fixtures."""
from pathlib import Path
from types import SimpleNamespace
import hashlib
import sqlite3
import sys
import tempfile
import unittest
from unittest.mock import patch

SOURCE = Path(__file__).resolve().parents[1] / "source/lib"
sys.path.insert(0, str(SOURCE))

from _emerge import kitty_build_history as history


class Settings(dict):
    features = ()


class BuildHistory(unittest.TestCase):
    def setUp(self):
        directory = tempfile.TemporaryDirectory()
        self.addCleanup(directory.cleanup)
        self.root = Path(directory.name)
        (self.root / "var/cache/edb").mkdir(parents=True)
        self.settings = Settings(
            EROOT=str(self.root), CHOST="x86_64-test", CC="cc", CFLAGS="-O2",
            MAKEOPTS="-j8", KITTY_BUILD_STORAGE="nvme", KITTY_BUILD_SCORE_SUITE="fixture",
            KITTY_BUILD_SINGLE_SCORE="100", KITTY_BUILD_MULTI_SCORE="800",
        )
        self.pkg = SimpleNamespace(
            cp="app-test/bench", cpv="app-test/bench-1", repo="fixture",
            use=SimpleNamespace(enabled={"foo"}), root_config=SimpleNamespace(settings=self.settings),
        )
        self.key = ("app-test/bench-1", "fixture", "foo")
        mock = patch.object(history, "_hardware", return_value=("x86_64", "cpu-test", 8, 16))
        mock.start()
        self.addCleanup(mock.stop)

    def test_exact_local_median_discards_outlier(self):
        for value in (10, 11, 12, 13, 200):
            history.record_source_job(self.pkg, value)
        estimate = history.read_source_estimates(self.settings)[self.key]
        self.assertEqual(estimate["seconds"], 11.5)
        self.assertEqual(estimate["samples"], 4)
        self.assertEqual(estimate["basis"], "measured")

    def test_pinned_similar_hardware_and_exact_local_priority(self):
        history.record_source_job(self.pkg, 12)
        original = history._database(self.settings)
        peer = self.root / "peer.sqlite"
        original.rename(peer)
        with sqlite3.connect(peer) as database:
            database.execute("UPDATE source_samples SET cpu = 'peer-cpu', threads = 10, seconds = 15")
        self.settings["KITTY_BUILD_HISTORY_DATASETS"] = (
            f"{peer}@{hashlib.sha256(peer.read_bytes()).hexdigest()}"
        )
        estimate = history.read_source_estimates(self.settings)[self.key]
        self.assertEqual((estimate["basis"], estimate["seconds"]), ("inferred", 15))
        history.record_source_job(self.pkg, 9)
        estimate = history.read_source_estimates(self.settings)[self.key]
        self.assertEqual((estimate["basis"], estimate["seconds"]), ("measured", 9))

    def test_corrupt_database_is_diagnostic_and_nonfatal(self):
        history._database(self.settings).write_bytes(b"not SQLite")
        with self.assertLogs("_emerge.kitty_build_history", "WARNING") as logs:
            self.assertEqual(history.read_source_estimates(self.settings), {})
            history.record_source_job(self.pkg, 10)
        self.assertTrue(any("read failed" in line for line in logs.output))
        self.assertTrue(any("write failed" in line for line in logs.output))


if __name__ == "__main__":
    unittest.main()
