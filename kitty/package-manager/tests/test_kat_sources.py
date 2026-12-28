# SPDX-License-Identifier: GPL-2.0-only
"""Pure provider policy and review checks, no network or installed package DB."""
from contextlib import contextmanager
import gzip
import hashlib
import io
import json
import os
from pathlib import Path
import sys
import tarfile
import tempfile
import unittest
from unittest.mock import Mock, patch
from types import SimpleNamespace

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "source/lib"))
from _emerge import kat_sources as engine
from _emerge.kat_release import VERSION, version_key
from _emerge.kat_recipes import translate


def compressed(rows):
    buffer = io.BytesIO()
    with tarfile.open(fileobj=buffer, mode="w") as archive:
        for path, kind, data in rows:
            item = tarfile.TarInfo(path)
            item.type = kind
            item.size = len(data)
            archive.addfile(item, io.BytesIO(data))
    return gzip.compress(buffer.getvalue(), mtime=0)


class Candidate(unittest.TestCase):
    def setUp(self):
        folder = tempfile.TemporaryDirectory()
        self.addCleanup(folder.cleanup)
        self.store = Path(folder.name)
        self.archive = compressed([("leaf-1/configure", tarfile.REGTYPE, b"fixture")])
        self.row = dict(atom="app-test/leaf", project="leaf", provider="upstream",
                        revision="immutable", version="1", origin="https://example.org/leaf/review",
                        url="https://example.org/leaf/leaf-1.tar.gz", sha256=self.pin(self.archive))
        self.spec = ('atom="app-test/leaf"\nversion="1"\nurl="' + self.row["url"] +
                     '"\nsha256="' + self.row["sha256"] + '"\nlicense="MIT"\nbuild_system="configure"\n'
                     'source_directory="leaf-1"\ndependencies=["app-shells/bash"]\n')
        self.row["recipe_sha256"] = self.pin(self.spec.encode())

    def pin(self, content):
        digest = hashlib.sha256(content).hexdigest()
        (self.store / digest).write_bytes(content)
        return digest

    def inspect(self, **updates):
        return engine.inspect_candidate(dict(self.row, **updates), self.store)[0]

    def test_public_identity(self):
        self.assertTrue(VERSION.endswith("-dev"))
        self.assertLess(version_key("v1.01.2"), version_key("v1.01.11"))
        self.assertLess(version_key("v1.01.0-dev"), version_key("v1.01.0"))
        self.assertLess(version_key("v1.09.15"), version_key("v1.10.0"))
        for invalid in ("1.01.0", "v1.1.0", "v1.00.01", "v01.01.0", "v1.04.0;touch"):
            with self.assertRaises(ValueError):
                version_key(invalid)

    def test_review_binds_recipe_revision_and_mapping(self):
        item = self.inspect()
        self.assertFalse(item["approved"])
        self.assertTrue(self.inspect(approval=item["approval"])["approved"])
        self.assertFalse(self.inspect(approval=item["approval"], revision="republished")["approved"])
        self.assertEqual(item["ebuild"], self.inspect()["ebuild"])
        self.assertIn("app-shells/bash", item["ebuild"])
        self.assertIn("BLAKE2B", item["manifest"])
        self.assertIn("SHA512", item["manifest"])

    def test_review_is_offline_and_does_not_publish(self):
        before = set(self.store.iterdir())
        with patch("socket.socket", side_effect=AssertionError("network")):
            self.inspect()
            self.assertEqual(before, set(self.store.iterdir()))
        self.assertEqual(len(list(engine._targets("=leaf-1", [self.row]))), 1)
        for request in ("leaf::private", "=leaf-2", "@world", "!leaf", "app-test/other", "leaf[bad]"):
            self.assertFalse(list(engine._targets(request, [self.row])))

    def test_archive_paths_and_types(self):
        for name, typ in (("/tmp/foo", tarfile.REGTYPE), ("leaf-1/../foo", tarfile.REGTYPE),
                          ("leaf-1/evil", tarfile.SYMTYPE), ("leaf-1/evil", tarfile.LNKTYPE),
                          ("leaf-1/.git/config", tarfile.REGTYPE), ("leaf-1/node", tarfile.CHRTYPE),
                          ("leaf-1/configure", tarfile.REGTYPE)):
            archive = compressed([("leaf-1/configure", tarfile.REGTYPE, b"x"), (name, typ, b"")])
            with self.subTest(name=name, kind=typ), self.assertRaises(ValueError):
                engine._layout(archive, "leaf-1", "gz")

    def test_cache_integrity(self):
        content = self.store / self.row["sha256"]
        content.write_bytes(b"substitution")
        with self.assertRaisesRegex(ValueError, "integrity"):
            self.inspect()
        content.rename(self.store / "elsewhere")
        with self.assertRaisesRegex(ValueError, "cache"):
            self.inspect()
        content.symlink_to("elsewhere")
        with self.assertRaises(OSError):
            self.inspect()

    def test_refuse_untrusted_fields(self):
        for content in ('dependencies=["dev-test/evil;id"]', 'dependencies=["../pkg"]',
                        'patches=["ignored.diff"]', 'dependencies=["!app-test/a"]'):
            spec = self.spec.split("dependencies=")[0] + content
            with self.assertRaises(ValueError):
                self.inspect(recipe_sha256=self.pin(spec.encode()))
        for url in ("http://example.org/p", "https://bad.example/a$(id)", "https://user:pass@host/s",
                    "https://example.org/../pkg", "https://[::1]/secret"):
            with self.assertRaises(ValueError):
                self.inspect(origin=url)

    def test_native_mask_and_ambiguity(self):
        native = Mock()
        native.xmatch.return_value = ["app-test/leaf-1"]
        self.assertTrue(engine._native_match(native, engine.Atom("app-test/leaf"), False))
        requested = Mock(action=None, args=["app-test/leaf"], opts={})
        requested.target_config.trees = {"porttree":Mock(dbapi=native), "vartree":Mock(dbapi=Mock())}
        requested.target_config.trees["vartree"].dbapi.match.return_value = []
        self.assertEqual(engine.resolve_sources(requested, [self.row], self.store), {})
        native.xmatch.return_value = []
        with self.assertRaisesRegex(ValueError, "kat-provider"):
            engine.resolve_sources(requested, [self.row, dict(self.row, provider="arch")], self.store)
        with self.assertRaisesRegex(ValueError, "review"):
            engine.resolve_sources(requested, [self.row], self.store)

    def approved(self, **changes):
        return dict(self.row, **changes, approval=self.inspect(**changes)["approval"])

    def graph(self, *args):
        native = Mock(categories=[])
        native.xmatch.return_value = []
        native.getRepositories.return_value = ["gentoo"]
        native.cp_list.return_value = ["present"]
        installed = Mock()
        installed.match.return_value = []
        installed.cp_list.return_value = []
        target = SimpleNamespace(settings={"ARCH": "amd64"}, trees={
            "porttree": Mock(dbapi=native), "vartree": Mock(dbapi=installed),
        })
        return SimpleNamespace(target_config=target, args=args, opts={}), native, installed

    def test_offline_recursive_mapping(self):
        config, native, _ = self.graph("leaf")
        requirement = self.spec.replace("leaf", "stem").replace("app-shells/bash", "app-test/leaf")
        # Both packages use the same reviewed source tree for this solver test.
        requirement = requirement.replace('source_directory="stem-1"', 'source_directory="leaf-1"')
        requirement = requirement.replace("example.org/stem/stem", "example.org/leaf/leaf")
        parent = self.approved(atom="app-test/stem", project="stem", recipe_sha256=self.pin(requirement.encode()))
        config.args = ["stem"]
        native.cp_list.side_effect = lambda cp: ["app-shells/bash-5"] if cp == "app-shells/bash" else []
        with self.assertRaisesRegex(ValueError, "unmapped requirement"):
            engine.resolve_sources(config, [parent], self.store)
        chosen = engine.resolve_sources(config, [parent, self.approved()], self.store)
        self.assertEqual(list(chosen), ["app-test/stem-1", "app-test/leaf-1"])
        cycle = self.spec.replace("app-shells/bash", "app-test/stem")
        with self.assertRaisesRegex(ValueError, "cycle"):
            engine.resolve_sources(config, [parent, self.approved(recipe_sha256=self.pin(cycle.encode()))], self.store)

    def test_installed_provider_and_same_version_drift(self):
        config, native, installed = self.graph("leaf")
        installed.match.return_value = ["app-test/leaf-1"]
        installed.aux_get.return_value = ["kat-upstream"]
        receipt = self.store / "KAT_SOURCE"
        installed.getpath.return_value = str(receipt)
        row = self.approved()
        config.opts["--kat-provider"] = "arch"
        with self.assertRaisesRegex(ValueError, "another installed source"):
            engine.resolve_sources(config, [row], self.store)
        config.opts.clear()
        with self.assertRaisesRegex(ValueError, "missing installed"):
            engine.resolve_sources(config, [row], self.store)
        receipt.write_text(json.dumps(self.inspect()))
        native.xmatch.return_value = ["app-test/leaf-1"]
        self.assertIn("app-test/leaf-1", engine.resolve_sources(config, [row], self.store))
        with self.assertRaisesRegex(ValueError, "digest changed"):
            engine.resolve_sources(config, [self.approved(revision="modified")], self.store)

    def test_selection_and_isolation(self):
        config, native, _ = self.graph("leaf")
        row = self.approved(priority=9)
        chosen = engine.resolve_sources(config, [row, dict(self.row, provider="arch")], self.store)
        self.assertEqual(chosen["app-test/leaf-1"][0]["repository"], "kat-upstream")
        with self.assertRaisesRegex(ValueError, "conflicting"):
            engine.resolve_sources(config, [row, self.approved(revision="modified")], self.store)
        with self.assertRaisesRegex(ValueError, "network-sandbox"):
            engine.require_isolation(SimpleNamespace(features={"userpriv", "usersandbox", "sandbox"}))
        with self.assertRaisesRegex(ValueError, "already in use"):
            native.getRepositories.return_value = ["kat-upstream"]
            engine.resolve_sources(config, [row], self.store)

    def test_snapshot_environment_cleanup(self):
        record = self.inspect()
        env = {"PORTAGE_REPOSITORIES": "original", "PORTAGE_RO_DISTDIRS": "/shared"}
        with patch.dict(os.environ, env), patch("tempfile.tempdir", str(self.store)):
            settings = Mock()
            settings.repositories.config_string.return_value = "[gentoo]"
            settings.get.return_value = "/shared"
            with self.assertRaisesRegex(RuntimeError, "cancelled"):
                with engine.active_snapshot({record["cpv"]: (record, self.archive)}, settings):
                    dist = Path(os.environ["PORTAGE_RO_DISTDIRS"].split()[0])
                    self.assertTrue(dist.is_dir())
                    raise RuntimeError("cancelled")
            self.assertFalse(dist.exists())
            for key, value in env.items():
                self.assertEqual(os.environ[key], value)

    def test_no_shell_evaluation(self):
        for provider, recipe in (("arch", b"pkgname=leaf\npkgver=$(id)\n"),
                                 ("aur", b"pkgbase = leaf\npkgname = foo\npkgname = leaf\n"),
                                 ("fedora", b"Name: leaf\n%pre\n/bin/false\n")):
            with self.assertRaises((ValueError, KeyError)), patch("subprocess.run", side_effect=AssertionError):
                translate(dict(self.row, provider=provider), recipe, self.archive)

    def test_generated_permissions_and_provenance(self):
        record = self.inspect()
        base = self.store / "candidate"
        base.mkdir()
        repo = engine.publish({record["cpv"]:(record, self.archive)}, base)["kat-upstream"]
        path = repo / self.row["atom"]
        self.assertEqual((path / "leaf-1.ebuild").read_text(), record["ebuild"])
        self.assertEqual((path / "Manifest").read_text(), record["manifest"])
        self.assertEqual(json.loads((path / "leaf-1.kat.json").read_text())["approval"], record["approval"])
        self.assertEqual((base / "distfiles" / record["source_file"]).read_bytes(), self.archive)


if __name__ == "__main__":
    unittest.main()
