"""The files of a client as it sees them: the archives its .cfg names, the highest priority first."""
import glob
import os
import re
import struct
import sys

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "client"))
import tre                  # noqa: E402

SEARCH = re.compile(r'^\s*search(Tree|TOC)_\d+_(\d+)\s*=\s*"?([^"\r\n]+?)"?\s*$', re.I)
TOC_HEADER = struct.Struct("<4s4sBBBB6I")
TOC_ENTRY = struct.Struct("<BBHIIIII")


class Toc:
    """A .toc: one list of the files in many archives (the later clients)."""

    def __init__(self, path):
        folder = os.path.dirname(path)
        with open(path, "rb") as f:
            (magic, version, toc_packed, names_packed, _, _, count, toc_size, names_size, names_plain, trees,
             trees_size) = TOC_HEADER.unpack(f.read(TOC_HEADER.size))
            if magic != b" COT" or version != b"1000":
                raise ValueError("%s is not a table of contents this tool can read" % path)
            on_disk = {name.lower(): name for name in os.listdir(folder)}
            names = f.read(trees_size).split(b"\0")[:trees]
            self.trees = [on_disk.get(n.decode("ascii").lower()) and os.path.join(folder, on_disk[n.decode("ascii").lower()]) for n in names]
            plain = count * TOC_ENTRY.size
            toc = tre._inflate(f.read(toc_size if toc_packed else plain), toc_packed and 2, plain)
            size = names_plain if names_packed else names_size
            strings = tre._inflate(f.read(names_size), names_packed and 2, size)
        self.entries, at = {}, 0
        for i in range(count):
            packed, _, tree, _, name_length, offset, length, packed_length = TOC_ENTRY.unpack_from(toc, i * TOC_ENTRY.size)
            name = strings[at:at + name_length].decode("latin-1").lower()
            at += name_length + 1
            if length and offset and tree < len(self.trees) and self.trees[tree]:
                self.entries[name] = (length, offset, packed, packed_length, self.trees[tree])

    def read(self, name):
        length, offset, packed, packed_length, path = self.entries[name]
        with open(path, "rb") as f:
            f.seek(offset)
            return tre._inflate(f.read(packed_length if packed else length), packed and 2, length)


class Client:
    def __init__(self, folder, cfg=None, above=()):
        """cfg: the file with the search lines. above: more archives, the last winning (a pack this one is built on)."""
        self.cfg = cfg or self._find_cfg(folder)
        with open(self.cfg, encoding="latin-1") as f:
            self.cfg_text = f.read()
        on_disk = {name.lower(): os.path.join(folder, name) for name in os.listdir(folder)}
        found = []
        for index, line in enumerate(self.cfg_text.splitlines()):
            m = SEARCH.match(line)
            if m:
                name = m.group(3).replace("\\", "/").rsplit("/", 1)[-1]
                found.append((-int(m.group(2)), index, m.group(1).lower(), name))
        self.highest = max((-f[0] for f in found), default=0)
        self.sources = [tre.Archive(path) for path in reversed(above)]
        for _, _, kind, name in sorted(found):
            path = on_disk.get(name.lower())
            if path is None:
                raise SystemExit("%s names %s, which is not in %s" % (self.cfg, name, folder))
            self.sources.append(Toc(path) if kind == "toc" else tre.Archive(path))

    @staticmethod
    def _find_cfg(folder):
        found = []
        for path in sorted(glob.glob(os.path.join(folder, "*.cfg"))):
            with open(path, encoding="latin-1") as f:
                if any(SEARCH.match(line) for line in f):
                    found.append(path)
        if len(found) != 1:
            raise SystemExit("%s has %d .cfg files with searchTree lines%s; name the right one with --cfg"
                             % (folder, len(found), ": " + ", ".join(map(os.path.basename, found)) if found else ""))
        return found[0]

    def read(self, name):
        """The file's bytes, or None when the client has none of that name."""
        for source in self.sources:
            if name in source.entries:
                return source.read(name) if source.entries[name][0] else None
        return None
