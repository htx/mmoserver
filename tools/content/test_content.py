#!/usr/bin/env python3
"""Tests for the content tools, on a small client built here.

    python3 -I tools/content/test_content.py
"""
import contextlib
import io
import json
import os
import struct
import sys
import tempfile
import unittest

sys.dont_write_bytecode = True
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import build                # noqa: E402
import client               # noqa: E402
import formats              # noqa: E402
import tre                  # noqa: E402

BASE = "object/tangible/lamp/shared_lamp.iff"
TABLE = "datatables/things.iff"
TEXTS = "string/en/things.stf"


def table(rows):
    types = b"s\0i[7]\0f\0e(red=1,blue=2)[red]\0b[1]\0"
    body = struct.pack("<I", len(rows)) + b"".join(n.encode() + b"\0" + struct.pack("<ifii", *rest) for n, *rest in rows)
    columns = struct.pack("<I", 5) + b"NAME\0COUNT\0SIZE\0COLOUR\0SHOWN\0"
    return formats.form("DTII", formats.form("0001", formats.chunk("COLS", columns), formats.chunk("TYPE", types), formats.chunk("ROWS", body)))


def template():
    chunk, form = formats.chunk, formats.form
    derived = form("DERV", chunk("XXXX", b"object/tangible/base/shared_base.iff\0"))
    none = chunk("PCNT", struct.pack("<I", 0))
    return form("STOT", derived, form("0007", none), form("SHOT", derived, form("0009", none)))


def names(*known):
    empty = formats.form("CSTB", formats.form("0000", formats.chunk("DATA", b"\0" * 4), formats.chunk("CRCT", b""), formats.chunk("STRT", b""), formats.chunk("STNG", b"")))
    out = formats.Names(empty)
    out.names |= set(known)
    return out.bytes()


class ContentTest(unittest.TestCase):
    def setUp(self):
        self.dir = tempfile.TemporaryDirectory()
        self.client, self.pack, self.out = (os.path.join(self.dir.name, n) for n in ("client", "pack", "out"))
        os.makedirs(self.client)
        texts = formats.Strings()
        texts.set("old", "An old text")
        formats.write_tre(os.path.join(self.client, "old.tre"), {"texture/a.dds": b"old a" * 50, "texture/b.dds": b"b"})
        formats.write_tre(os.path.join(self.client, "new.tre"), {"texture/a.dds": b"new a", "texture/b.dds": None, TABLE: table([("one", 1, 0.1, 1, 0)]),
                                                                TEXTS: texts.bytes(), BASE: template(), build.NAMES: names(BASE)})
        with open(os.path.join(self.client, "live.cfg"), "w") as f:
            f.write("[SharedFile]\n\tmaxSearchPriority=3\n\tsearchTree_00_2=new.tre\n\tsearchTree_00_1=old.tre\n[Other]\n\tx=1\n")
        self.write("pack.json", json.dumps({"name": "mine", "base": "precu"}))

    def tearDown(self):
        self.dir.cleanup()

    def write(self, name, text):
        path = os.path.join(self.pack, name)
        os.makedirs(os.path.dirname(path), exist_ok=True)
        with open(path, "wb") as f:
            f.write(text if isinstance(text, bytes) else text.encode("utf-8"))

    def run_tool(self, *more, command="build", pack=None, out=None):
        said, wrong = io.StringIO(), io.StringIO()
        args = [command, pack or self.pack, "--client", self.client] + (["--out", out or self.out] if command == "build" else []) + list(more)
        with contextlib.redirect_stdout(said), contextlib.redirect_stderr(wrong):
            code = build.main(args)
        return code, said.getvalue() + wrong.getvalue()

    def build(self, *more):
        code, said = self.run_tool(*more)
        self.assertEqual(code, 0, said)
        with open(os.path.join(self.out, "content.json")) as f:
            return json.load(f)

    def seen(self):
        """The client with the pack, by the .cfg the tool wrote."""
        for name in os.listdir(self.out):
            if name.endswith(".tre"):
                with open(os.path.join(self.out, name), "rb") as a, open(os.path.join(self.client, name), "wb") as b:
                    b.write(a.read())
        return client.Client(self.client, os.path.join(self.out, "mine_live.cfg"))

    def fails(self, words):
        code, said = self.run_tool(command="check")
        self.assertEqual(code, 1)
        self.assertIn(words, said)

    def test_archive(self):
        path = os.path.join(self.dir.name, "x.tre")
        files = {"b/long.txt": b"abc" * 1000, "a.bin": os.urandom(300), "gone.txt": None}
        formats.write_tre(path, files)
        archive = tre.Archive(path)
        self.assertEqual({n: archive.read(n) for n in archive.entries}, {n: v or b"" for n, v in files.items()})
        self.assertEqual(list(archive.entries), sorted(files, key=formats.crc))

    def test_crc(self):
        self.assertEqual(formats.crc("object/creature/player/shared_human_male.iff"), 0xAF1DC1A1)

    def test_everything_together(self):
        self.write("files/Texture/A.dds", b"my a")
        self.write("tables/datatables/things.csv", "*NAME,COUNT,SIZE,COLOUR\none,5,,\ntwo,,2.5,blue\n")
        self.write("strings/en/things.csv", "name,text\nnew,\"Größe, 1\"\n")
        self.write("strings/en/mine.csv", "name,text\nlamp,My lamp\n")
        self.write("objects.csv", "template,parent,objectName,appearanceFilename\nobject/tangible/mine/shared_x.iff,%s,mine:lamp,texture/a.dds\n" % BASE)
        listed = self.build()
        self.assertEqual((listed["version"], [a["file"] for a in listed["archives"]]), (1, ["mine_0001.tre"]))
        seen = self.seen()
        self.assertEqual(seen.read("texture/a.dds"), b"my a")
        self.assertEqual(seen.read(TABLE), table([("one", 5, 0.1, 1, 0), ("two", 7, 2.5, 2, 1)]))
        texts = formats.Strings(seen.read(TEXTS))
        self.assertEqual([texts.texts[texts.names[n]][1].decode("utf-16-le") for n in ("old", "new")], ["An old text", "Größe, 1"])
        made = seen.read("object/tangible/mine/shared_x.iff")
        self.assertTrue(formats.check_iff(made))
        self.assertEqual(made.count(BASE.encode()), 2)
        self.assertIn(b"objectName\0\x01\x01mine\0\x01lamp\0", made)
        self.assertEqual(formats.Names(seen.read(build.NAMES)).names, {BASE, "object/tangible/mine/shared_x.iff"})
        self.assertIn("[Other]\n\tx=1", seen.cfg_text)
        self.assertIn("maxSearchPriority=4", seen.cfg_text)

    def test_updates_hold_only_changes(self):
        self.write("files/texture/a.dds", b"my a")
        self.write("files/texture/b.dds", b"my b")
        self.write("files/texture/c.dds", b"my c")
        first = self.build()
        self.assertEqual(self.build(), first)
        self.write("files/texture/c.dds", b"other c")
        os.remove(os.path.join(self.pack, "files/texture/a.dds"))
        os.remove(os.path.join(self.pack, "files/texture/b.dds"))
        second = self.build()
        self.assertEqual((second["version"], second["archives"][0]), (2, first["archives"][0]))
        self.assertEqual(set(tre.Archive(os.path.join(self.out, "mine_0002.tre")).entries), {"texture/a.dds", "texture/b.dds", "texture/c.dds"})
        seen = self.seen()
        # what was taken out of the pack is as the client had it: another file, or hidden
        self.assertEqual([seen.read("texture/%s.dds" % n) for n in "abc"], [b"new a", None, b"other c"])
        full = self.build("--full")
        self.assertEqual((full["version"], [a["file"] for a in full["archives"]]), (3, ["mine_0003.tre"]))
        self.assertEqual([self.seen().read("texture/%s.dds" % n) for n in "abc"], [b"new a", None, b"other c"])

    def test_on_top_of_another(self):
        self.write("tables/datatables/things.csv", "NAME,COUNT\nmine,3\n")
        self.build()
        self.pack, below, self.out = os.path.join(self.dir.name, "second"), self.out, os.path.join(self.dir.name, "out2")
        self.write("pack.json", json.dumps({"name": "second", "base": "precu"}))
        self.write("tables/datatables/things.csv", "NAME,COUNT\nsecond,4\n")
        listed = self.build("--on-top-of", below)
        self.assertEqual((listed["onTopOf"], [a["file"] for a in listed["archives"]]), ("mine", ["mine_0001.tre", "second_0001.tre"]))
        self.assertTrue(os.path.exists(os.path.join(self.out, "mine_0001.tre")))
        self.assertEqual(self.build("--on-top-of", below), listed)
        made = tre.Archive(os.path.join(self.out, "second_0001.tre")).read(TABLE)
        self.assertEqual([row[0] for row in formats.Table(made).rows], [b"one\0", b"mine\0", b"second\0"])
        with open(os.path.join(self.out, "second_live.cfg")) as f:
            found = [m.groups() for m in map(client.SEARCH.match, f) if m]
        self.assertEqual(found[:3], [("Tree", "4", "second_0001.tre"), ("Tree", "3", "mine_0001.tre"), ("Tree", "2", "new.tre")])

    def test_the_one_below_changes(self):
        self.write("tables/datatables/things.csv", "NAME,COUNT\nmine,3\n")
        self.build()
        first, below = self.pack, self.out
        second, out = os.path.join(self.dir.name, "second"), os.path.join(self.dir.name, "out2")
        self.pack, self.out = second, out
        self.write("pack.json", json.dumps({"name": "second", "base": "precu"}))
        self.write("tables/datatables/things.csv", "NAME,COUNT\nsecond,4\n")
        self.build("--on-top-of", below)
        self.pack, self.out = first, below
        self.write("tables/datatables/things.csv", "NAME,COUNT\nmine,9\n")
        self.build()
        self.pack, self.out = second, out
        listed = self.build("--on-top-of", below)
        self.assertEqual((listed["version"], [a["file"] for a in listed["archives"]]), (2, ["mine_0001.tre", "mine_0002.tre", "second_0002.tre"]))
        rows = formats.Table(tre.Archive(os.path.join(out, "second_0002.tre")).read(TABLE)).rows
        self.assertEqual([struct.unpack("<i", row[1])[0] for row in rows], [1, 9, 4])

    def test_mistakes(self):
        self.fails("the pack has no files")
        self.write("files/run.exe", b"MZ")
        self.fails("can't be part of a pack")
        os.remove(os.path.join(self.pack, "files/run.exe"))
        self.write("files/a.iff", b"FORM\0\0\0\x09DATA")
        self.fails("damaged")
        os.remove(os.path.join(self.pack, "files/a.iff"))
        self.write("tables/datatables/things.csv", "NAME,COLOR\nx,red\n")
        self.fails("there is no column 'COLOR'")
        self.write("tables/datatables/things.csv", "NAME,COLOUR\nx,green\n")
        self.fails("'green' is none of red, blue")
        self.write("tables/datatables/things.csv", "NAME,COUNT\nx,many\n")
        self.fails("column 'COUNT'")
        self.write("tables/datatables/things.csv", "NAME,COUNT\nx,1\n")
        self.write("objects.csv", "template,parent,objectName\nobject/tangible/mine/shared_x.iff,%s,things:none\n" % BASE)
        self.fails("there is no text things:none")
        os.remove(os.path.join(self.pack, "objects.csv"))
        self.write("sql/lamp.sql", "SELECT 1;")
        self.fails("sql/lamp.sql has to be named")

    def test_changed_archive_is_noticed(self):
        self.write("files/texture/a.dds", b"my a")
        self.build()
        with open(os.path.join(self.out, "mine_0001.tre"), "ab") as f:
            f.write(b"x")
        code, said = self.run_tool()
        self.assertEqual(code, 1)
        self.assertIn("was changed since it was built", said)


if __name__ == "__main__":
    unittest.main()
