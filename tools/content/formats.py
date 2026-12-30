"""Write what tools/client reads: archives (.tre), datatables, string files and the list of the object templates' names.

Formats as read from the client's own files (docs/CONTENT.md).
"""
import hashlib
import os
import re
import struct
import sys
import zlib

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "client"))
import datatable            # noqa: E402

HEADER = struct.Struct("<4s4s7I")
ENTRY = struct.Struct("<6I")
STORED, DEFLATED = 0, 2


def _crc_table():
    table = []
    for i in range(256):
        c = i << 24
        for _ in range(8):
            c = ((c << 1) ^ 0x04C11DB7) & 0xFFFFFFFF if c & 0x80000000 else (c << 1) & 0xFFFFFFFF
        table.append(c)
    return table


_CRC = _crc_table()


def crc(text):
    """The client's checksum of a name."""
    c = 0xFFFFFFFF
    for byte in text.encode("ascii"):
        c = _CRC[(c >> 24) ^ byte] ^ ((c << 8) & 0xFFFFFFFF)
    return c ^ 0xFFFFFFFF


# ---------- archives ----------

def write_tre(path, files):
    """An archive of {name: content}: bytes, the path of a file to read, or None, which hides the file in the archives below."""
    names = sorted(files, key=lambda name: (crc(name), name))
    toc, sums, strings, where = bytearray(), bytearray(), bytearray(), HEADER.size
    with open(path, "wb") as out:
        out.write(bytes(HEADER.size))
        for name in names:
            plain = content(files[name])
            packed = zlib.compress(plain, 6) if plain else b""
            smaller = len(packed) < len(plain)
            stored = packed if smaller else plain
            toc += ENTRY.pack(crc(name), len(plain), where if plain else 0, DEFLATED if smaller else STORED, len(packed) if smaller else 0, len(strings))
            sums += hashlib.md5(stored).digest()
            strings += name.encode("ascii") + b"\0"
            out.write(stored)
            where += len(stored)
        packed_toc, packed_strings = zlib.compress(bytes(toc), 6), zlib.compress(bytes(strings), 6)
        out.write(packed_toc + packed_strings + sums)
        out.seek(0)
        out.write(HEADER.pack(b"EERT", b"5000", len(names), where, DEFLATED, len(packed_toc), DEFLATED, len(packed_strings), len(strings)))


def content(value):
    if isinstance(value, str):
        with open(value, "rb") as f:
            return f.read()
    return value or b""


# ---------- iff ----------

def chunk(tag, body):
    return tag.encode("ascii") + struct.pack(">I", len(body)) + body


def form(kind, *parts):
    return chunk("FORM", kind.encode("ascii") + b"".join(parts))


def check_iff(data):
    """Whether the sizes in it add up."""
    def walk(pos, end):
        while pos < end:
            if end - pos < 8:
                return False
            size = struct.unpack_from(">I", data, pos + 4)[0]
            if pos + 8 + size > end or (data[pos:pos + 4] == b"FORM" and not walk(pos + 12, pos + 8 + size)):
                return False
            pos += 8 + size
        return pos == end
    return data[:4] == b"FORM" and walk(0, len(data))


# ---------- datatables ----------

EMPTY = "<empty>"


class Table:
    """A datatable whose rows can be added to and changed."""

    def __init__(self, data):
        b, e = datatable.find(data, 0, len(data), ["TYPE"])
        self.types = [t.decode("latin-1") for t in data[b:e].split(b"\0")[:-1]]
        self.columns, _ = datatable.parse(data)
        b, e = datatable.find(data, 0, len(data), ["ROWS"])
        count, pos, self.rows = struct.unpack_from("<I", data, b)[0], b + 4, []
        for _ in range(count):
            row = []
            for kind in self.types:
                if kind[0].lower() == "s":
                    end = data.index(b"\0", pos)
                    row.append(data[pos:end + 1])
                    pos = end + 1
                else:
                    row.append(data[pos:pos + 4])       # as it is: a float must not change by being read
                    pos += 4
            self.rows.append(row)

    def _pack(self, column, text):
        """A cell as written in a pack's table; '' is the column's default."""
        kind = self.types[column]
        m = re.match(r"^([a-zA-Z])(?:\(([^)]*)\))?(?:\[([^\]]*)\])?", kind)
        letter, choices, default = m.group(1).lower(), m.group(2), m.group(3)
        if text == "" and default is not None:
            text = default
        if text == EMPTY:
            text = ""
        try:
            if letter == "s":
                return text.encode("latin-1") + b"\0"
            if letter == "f":
                return struct.pack("<f", float(text or 0))
            if letter == "h":
                return struct.pack("<I", crc(text) if text else 0)
            if letter == "e" and choices is not None and not re.match(r"^-?\d+$", text or "0"):
                named = dict(c.split("=", 1) for c in choices.split(",") if "=" in c)
                if text not in named:
                    raise ValueError("'%s' is none of %s" % (text, ", ".join(named)))
                text = named[text]
            if letter in "ibe":
                return struct.pack("<i", int({"true": "1", "false": "0"}.get(text.lower(), text) or 0))
        except (ValueError, UnicodeEncodeError) as error:
            raise ValueError("column '%s' (%s): %s" % (self.columns[column], kind, error)) from None
        raise ValueError("column '%s' has a type this tool can't write: %s" % (self.columns[column], kind))

    def merge(self, columns, rows, keys):
        """Changes the rows with the same keys and adds the others. Returns how many of each.

        An empty cell leaves what the row has, or is the column's default in a new row; EMPTY is an empty text.
        """
        for name in list(columns) + list(keys):
            if name not in self.columns:
                raise ValueError("there is no column '%s'; it has %s" % (name, ", ".join(self.columns)))
        at = [self.columns.index(name) for name in columns]
        for key in keys:
            if key not in columns:
                raise ValueError("the key column '%s' is missing" % key)
        key_at = [self.columns.index(name) for name in keys]
        index = {}
        for row in self.rows:
            index.setdefault(tuple(row[i] for i in key_at), row)
        changed = added = 0
        for cells in rows:
            if len(cells) != len(columns):
                raise ValueError("a row has %d cells instead of %d: %s" % (len(cells), len(columns), ",".join(cells)))
            given = {i: self._pack(i, text) for i, text in zip(at, cells) if text != "" or i in key_at}
            row = index.get(tuple(given[i] for i in key_at))
            if row is None:
                row = [given[i] if i in given else self._pack(i, "") for i in range(len(self.columns))]
                self.rows.append(row)
                index[tuple(row[i] for i in key_at)] = row
                added += 1
            else:
                for i, cell in given.items():
                    row[i] = cell
                changed += 1
        return changed, added

    def bytes(self):
        columns = struct.pack("<I", len(self.columns)) + b"".join(c.encode("latin-1") + b"\0" for c in self.columns)
        types = b"".join(t.encode("latin-1") + b"\0" for t in self.types)
        rows = struct.pack("<I", len(self.rows)) + b"".join(b"".join(row) for row in self.rows)
        return form("DTII", form("0001", chunk("COLS", columns), chunk("TYPE", types), chunk("ROWS", rows)))


# ---------- string files ----------

class Strings:
    """A string file (.stf) whose texts can be added to and changed."""

    def __init__(self, data=None):
        self.version, self.next, self.texts, self.names = 1, 1, {}, {}
        if data is None:
            return
        magic, self.version, self.next, count = struct.unpack_from("<IBII", data, 0)
        if magic != 0xABCD:
            raise ValueError("not a string file")
        pos = 13
        for _ in range(count):
            number, check, length = struct.unpack_from("<III", data, pos)
            self.texts[number] = (check, data[pos + 12:pos + 12 + length * 2])
            pos += 12 + length * 2
        for _ in range(count):
            number, length = struct.unpack_from("<II", data, pos)
            self.names[data[pos + 8:pos + 8 + length].decode("ascii")] = number
            pos += 8 + length

    def set(self, name, text):
        if not re.match(r"^[a-z0-9_+\-.:]+$", name):
            raise ValueError("'%s' can't be the name of a text (small letters, digits and _)" % name)
        number = self.names.get(name)
        if number is None:
            number = self.next
            self.next += 1
            self.names[name] = number
        self.texts[number] = (0xFFFFFFFF, text.encode("utf-16-le"))

    def bytes(self):
        out = bytearray(struct.pack("<IBII", 0xABCD, self.version, self.next, len(self.texts)))
        for number in sorted(self.texts):
            check, text = self.texts[number]
            out += struct.pack("<III", number, check, len(text) // 2) + text
        for name in sorted(self.names):
            out += struct.pack("<II", self.names[name], len(name)) + name.encode("ascii")
        return bytes(out)


# ---------- names of object templates ----------

class Names:
    """misc/object_template_crc_string_table.iff: the client finds an object's template by the checksum of its name."""

    def __init__(self, data):
        b, e = datatable.find(data, 0, len(data), ["STRT"])
        starts = struct.unpack_from("<%dI" % ((e - b) // 4), data, b)
        b, _ = datatable.find(data, 0, len(data), ["STNG"])
        self.names = {data[b + s:data.index(b"\0", b + s)].decode("ascii") for s in starts}

    def bytes(self):
        ordered = sorted(self.names, key=crc)
        starts, strings = [], bytearray()
        for name in ordered:
            starts.append(len(strings))
            strings += name.encode("ascii") + b"\0"
        count = len(ordered)
        return form("CSTB", form("0000", chunk("DATA", struct.pack("<I", count)), chunk("CRCT", struct.pack("<%dI" % count, *(crc(n) for n in ordered))),
                                 chunk("STRT", struct.pack("<%dI" % count, *starts)), chunk("STNG", bytes(strings))))


# ---------- new object templates ----------

TEXT_PARAMETERS = {"objectName", "detailedDescription", "lookAtText"}       # file:name of a text
FILE_PARAMETERS = {"appearanceFilename", "portalLayoutFilename", "clientDataFile"}


def derived_template(parent_name, parent, values):
    """An object template that is its parent but for the values given ({parameter: text})."""
    def level(pos, end):
        parts = [(tag, b, e) for tag, b, e in datatable.chunks(parent, pos, end)]
        version = next(tag[5:] for tag, _, _ in parts if re.match(r"^FORM:\d{4}$", tag))
        inner = next(((tag[5:], b, e) for tag, b, e in parts if re.match(r"^FORM:S[A-Z]{3}$", tag)), None)
        given = [] if inner else sorted(values.items())
        body = [chunk("PCNT", struct.pack("<I", len(given)))] + [chunk("XXXX", name.encode("ascii") + b"\0" + _parameter(name, text)) for name, text in given]
        out = [form("DERV", chunk("XXXX", parent_name.encode("ascii") + b"\0")), form(version, *body)]
        if inner:
            out.append(form(inner[0], *level(inner[1], inner[2])))
        return out
    try:
        (tag, begin, end), = datatable.chunks(parent, 0, len(parent))
        return form(tag[5:], *level(begin, end))
    except (StopIteration, ValueError, UnicodeDecodeError):
        raise ValueError("%s is not an object template" % parent_name) from None


def _parameter(name, text):
    if name in TEXT_PARAMETERS:
        file, _, key = text.partition(":")
        return b"\x01\x01" + file.encode("ascii") + b"\0\x01" + key.encode("ascii") + b"\0"
    return b"\x01" + text.encode("ascii") + b"\0"
