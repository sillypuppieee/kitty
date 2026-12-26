# SPDX-License-Identifier: GPL-2.0-only
"""Offline compiler records, fragmented reads, diagnostics and terminal capabilities."""
from pathlib import Path
import os
import sys
import unittest
from unittest.mock import patch

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "source/lib"))
from _emerge import kat_output as ui


class Presentation(unittest.TestCase):
    def setUp(self):
        ui.configure({})

    def view(self, mode="compact"):
        return ui.BuildView("app-test/fixture-1", {"ABI": "amd64", "MAKEOPTS": "-j8"},
                            "/tmp/fixture.log", mode)

    def test_backends(self):
        cases = [
            ("[4/100] cc -Wall -c 'src/my file.c' -o src/z.o", "CC", "src/my file.c"),
            ("[4/100] Compiling C++ object src/foo.cpp.o", "CXX", "src/foo.cpp.o"),
            ("[ 44%] Building CXX object src/libs.cpp.o", "CXX", "src/libs.cpp.o"),
            ("  CC      arch/x86/kernel/time.o", "CC", "arch/x86/kernel/time.o"),
            ("clang -c test.S -o test.o", "AS", "test.S"),
            ("ccache x86_64-pc-linux-gnu-g++ -o lib.so a.o b.o", "LINK", "lib.so"),
            ("ar rcs libfoo.a abc.o", "AR", "libfoo.a"),
            ("ld -r -o merged.o part.o", "LD", "merged.o"),
            ("rustc --crate-type lib src/lib.rs", "RUSTC", "src/lib.rs"),
            ("Compiling libc v0.2.1", "RUSTC", "libc v0.2.1"),
            ("checking for zlib... yes", "CONFIG", "checking for zlib... yes"),
            ("[2/5] Generating include/foo.h", "GEN", "include/foo.h"),
            ("ctest --output-on-failure", "TEST", "--output-on-failure"),
            ("strip -s bin/tool", "STRIP", "bin/tool"),
            ("install -m 755 foo /usr/bin/foo", "INSTALL", "/usr/bin/foo"),
            ("cp -a src foo", "COPY", "foo"),
            ("patch -p1 -i path/fix.patch", "PATCH", "path/fix.patch"),
        ]
        for line, action, target in cases:
            with self.subTest(line=line):
                result = ui.parse_action(line)
                self.assertIsNotNone(result)
                self.assertEqual(result[0], action)
                self.assertIn(target, result[1])

    def test_auto_and_resizing(self):
        with patch.object(ui, "interactive", True), patch.object(ui, "width", return_value=66):
            for count in (99, 100, 101):
                view = self.view("auto")
                result = view.feed(f"[1/{count}] gcc -O3 -c src/foo.c\n".encode())
                self.assertEqual(b"\033[2K" in result, count >= 100)
                self.assertNotIn(b"-O3", result)
                if count >= 100:
                    with patch.object(ui, "width", return_value=28):
                        end = view.feed(f"[{count}/{count}] CC src/very-long-file-name.c\n".encode())
                        self.assertIn(b"100.0%", end)
                        self.assertLessEqual(len(end.split(b"\033[2K")[-1]), 28)
                        self.assertTrue(view.finish(130).startswith(b"\r\033[2K"))
            view = self.view("live")
            unknown = view.feed(b"CC src/z.o\n")
            self.assertNotIn(b"%", unknown)
            self.assertNotIn(b"left", unknown)
            self.assertIn(b"src/z.o", unknown)
            self.assertIn(b"warning: visible", view.feed(b"warning: visible\n"))

    def test_modes_and_large_stream(self):
        raw = b"[1/1200] gcc -DDETAIL -c dir/a.c -o x.o\n"
        self.assertEqual(self.view("full").feed(raw), raw)
        for selected in ui.MODES:
            view = self.view(selected)
            for n in range(1, 1201):
                chunk = f"[{n}/1200] g++ -Wextra -c dir{n}/a.cpp -o {n}.o\n".encode()
                terminal = view.feed(chunk[:13]) + view.feed(chunk[13:])
                if selected == "full":
                    self.assertEqual(terminal, chunk)
                elif selected != "quiet":
                    self.assertIn(f"dir{n}/a.cpp".encode(), terminal)
            self.assertLessEqual(len(view.recent), 6)
            self.assertLessEqual(len(view.raw_tail), 4)
            self.assertEqual(view.feed(b"unknown output\n"), b"unknown output\n")

    def test_multilib_reset(self):
        view = self.view()
        self.assertIn(b"[40/101]", view.feed(b"[40/101] CC abi64/z.o\n"))
        self.assertIn(b"[1/50]", view.feed(b"[1/50] CC abi32/z.o\n"))
        self.assertEqual(len(view.recent), 1)
        self.assertIn(b"abi32/z.o", view.feed(b"[2/50] CC abi32/z.o\n"))
        self.assertNotIn(b"101",view.finish(0))

    def test_diagnostics_and_exit(self):
        for status in (1, 2, 130, -15):
            view = self.view("quiet")
            command = b"clang -DPRIVATE_FLAG=2 -c src/fail.c\n"
            output = view.feed(command)
            warning = b"x.c:4: warning: duplicate\n"
            output += view.feed(warning * 350)
            self.assertEqual(output.count(warning), 1)
            self.assertEqual(view.warning_count, 350)
            trace = b"ld: undefined reference to foo\n  note: called here\nCC keep-this-context.o\n"
            self.assertEqual(view.feed(trace), trace)
            summary = view.finish(status)
            self.assertIn(command, summary)
            self.assertIn(b"/tmp/fixture.log", summary)
            self.assertIn(f"exit {status}".encode(), summary)

    def test_non_tty_and_color(self):
        with patch.dict(os.environ, {"TERM":"xterm-256color","COLORTERM":"truecolor"}, clear=True):
            with patch('sys.stdout.isatty', return_value=True), patch('sys.stderr.isatty', return_value=True):
                ui.configure({})
                self.assertIn("232;166;202", ui.style("KAT"))
                self.assertIn("222;146;188", ui.style("kat","secondary"))
                os.environ["NO_COLOR"]="1"
                ui.configure({})
                self.assertEqual("kat",ui.style("kat"))
            with patch('sys.stdout.isatty', return_value=False):
                ui.configure({})
                self.assertEqual(ui.mode,"full")
                ui.configure({"--output":"live"})
                self.assertNotIn(b"\x1b",self.view(ui.mode).feed(b"[1/120] CC src/x.c\n"))

    def test_unknown_and_split_bytes(self):
        view = self.view()
        for data in (b"message: \xff\n", b"ninja: no work to do.\n", b"[88/90] unknown -o foo\n",
                     b"[5/2] CC test.o\n", b"a" * 70000 + b"\n"):
            self.assertEqual(view.feed(data), data)
        self.assertEqual(view.feed(b"press enter? "), b"press enter? ")
        self.assertEqual(view.feed(b"\n"), b"\n")
        self.assertEqual(view.feed(b"last incomplete"), b"")
        self.assertIn(b"last incomplete",view.finish(130))

    def test_binary_and_summary(self):
        self.assertNotIn("left",ui.transfer("x",10,None,0))
        self.assertIn("MiB/s",ui.transfer("x",1048576,2097152,1))
        ui.plan["dev-test/fixture-1"]=("Upgrade","Remote binary")
        ui.observe("package_job_completed",{"package":"dev-test/fixture-1"})
        ui.plan["app-test/other-1"]=("Install","Source")
        report=ui.observe("transaction_finished",{"exit_status":1,"elapsed_seconds":4})
        self.assertIn("Upgraded",report)
        self.assertIn("Remote binary",report)
        self.assertIn("No completion recorded: app-test/other-1",report)


if __name__ == "__main__":
    unittest.main()
