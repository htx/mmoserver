#!/usr/bin/env python3
"""Which parts of a crafted thing can be coloured, as rows of draft_schematic_customization (migration 202; KNOWN_ISSUES #171).

    python3 -I tools/client/tre.py extract <client folder> 'customization/*' <out folder>
    python3 -I tools/client/tre.py extract <client folder> 'object/tangible/*' <out folder>
    python3 -I tools/client/tre.py extract <client folder> 'palette/*' <out folder>
    mariadb -N swganh -e "SELECT weightsbatch_id, object_string FROM draft_schematics WHERE subCategory = 2 ORDER BY 1" > schematics.tsv
    mariadb -N swganh -e "SELECT l.schematic_id, t.object_string FROM draft_schematic_item_link l JOIN item_types t ON t.id = l.item_type" > items.tsv
    python3 -I tools/client/crafting_colors_sql.py <out folder> schematics.tsv items.tsv

A thing's template names its appearance, and customization/asset_customization_manager.iff what can be changed of that
appearance and of all it is made of: for each variable its palette and the colour it has by itself. Which of them is
index_color_1 and which 2 is in customization_id_manager.iff. palette_size is the number of the palette's last colour.
index_color_0 is left out: its palette (white.pal) has nothing but white. Schematics whose thing has no colours are listed
at the end.
"""
import collections
import os
import struct
import sys

PRIVATE = "/private/index_color_"
WHITE = PRIVATE + "0"


def crc(text):
    """The client's checksum of a path."""
    value = 0xFFFFFFFF
    for byte in text.lower().encode("latin-1"):
        value ^= byte << 24
        for _ in range(8):
            value = (value << 1 ^ (0x04C11DB7 if value & 0x80000000 else 0)) & 0xFFFFFFFF
    return value ^ 0xFFFFFFFF


def chunks(data, at=0, end=None):
    """All chunks of an iff file, whatever forms they are in."""
    end = len(data) if end is None else end
    while at + 8 <= end:
        tag, size = data[at:at + 4], struct.unpack_from(">I", data, at + 4)[0]
        if tag == b"FORM":
            yield from chunks(data, at + 12, at + 8 + size)
        else:
            yield tag, data[at + 8:at + 8 + size]
        at += 8 + size


class Assets:
    """customization/asset_customization_manager.iff; the numbers in it count from 1."""

    def __init__(self, path):
        part = dict(chunks(open(path, "rb").read()))
        numbers = lambda tag, form: [n for n, in struct.iter_unpack("<" + form, part[tag])]
        name = lambda at: part[b"NAME"][at:part[b"NAME"].index(b"\0", at)].decode("latin-1")
        self.palettes = [name(at) for at in numbers(b"PNOF", "H")]
        self.variables = [name(at) for at in numbers(b"VNOF", "H")]
        self.defaults = numbers(b"DEFV", "i")
        self.ranges = numbers(b"RTYP", "H")
        self.uses = list(struct.iter_unpack("<BBB", part[b"UCMP"]))
        self.used = numbers(b"ULST", "H")
        self.links = numbers(b"LLST", "H")
        index = lambda tag: {asset: (first, count) for asset, first, count in struct.iter_unpack("<HHB", part[tag])}
        self.used_by, self.linked_by = index(b"UIDX"), index(b"LIDX")
        self.assets = dict(struct.iter_unpack("<IH", part[b"CIDX"]))

    def colors(self, path):
        """{variable: (palette, its own colour)}; the first one of each name counts."""
        found = {}

        def look(asset, depth=0):
            first, count = self.used_by.get(asset, (0, 0))
            for use in self.used[first:first + count]:
                variable, kind, default = self.uses[use - 1]
                kind = self.ranges[kind - 1]
                if kind & 0x8000 and self.variables[variable - 1].startswith(PRIVATE):
                    found.setdefault(self.variables[variable - 1], (self.palettes[(kind & 0x7FFF) - 1], self.defaults[default - 1]))
            first, count = self.linked_by.get(asset, (0, 0))
            for other in self.links[first:first + count] if depth < 16 else ():
                look(other, depth + 1)

        look(self.assets.get(crc(path), 0))
        return found


def appearance(root, path):
    """appearanceFilename, from the first template that has one."""
    while path and os.path.exists(os.path.join(root, path)):
        data = open(os.path.join(root, path), "rb").read()
        base = None
        for tag, value in chunks(data):
            name, _, value = value.partition(b"\0")
            if tag == b"XXXX" and name == b"appearanceFilename" and value[:1] == b"\1" and len(value) > 2:
                return value[1:].split(b"\0")[0].decode("latin-1")
            if tag == b"XXXX" and base is None and name.endswith(b".iff"):
                base = name.decode("latin-1")
        path = base
    return None


def size(root, palette):
    """How many colours are in it."""
    return struct.unpack_from("<H", open(os.path.join(root, palette), "rb").read(), 22)[0]


def main():
    if len(sys.argv) != 4:
        sys.exit(__doc__)
    root = sys.argv[1]
    assets = Assets(os.path.join(root, "customization/asset_customization_manager.iff"))
    ids = next(value for tag, value in chunks(open(os.path.join(root, "customization/customization_id_manager.iff"), "rb").read()) if tag == b"DATA")
    ids = {name.decode("latin-1"): number for number, name in split(ids)}
    items = dict((int(number), path) for number, path in (line.rstrip("\n").split("\t") for line in open(sys.argv[3])))

    rows, without = [], collections.defaultdict(list)
    for line in open(sys.argv[2]):
        batch, schematic = line.rstrip("\n").split("\t")
        shared = lambda path: "/shared_".join(path.rsplit("/", 1))
        item = items.get(crc(shared(schematic)))
        looks = item and appearance(root, item if "/shared_" in item else shared(item))
        colors = assets.colors(looks) if looks else {}
        for variable in sorted(set(colors) - {WHITE}):
            palette, default = colors[variable]
            rows.append((variable[1:], ids[variable], size(root, palette) - 1, default, int(batch), schematic, palette))
        if not colors:
            without["it isn't linked to a thing" if not item else "its thing has no model" if not looks else "no colours"].append(schematic)
    for n, (variable, number, colors, default, batch, schematic, palette) in enumerate(rows):
        print(f"  ('{variable}', {number}, {colors}, {default}, {batch}){',' if n < len(rows) - 1 else ';'}  -- {os.path.basename(schematic)[:-4]}, {os.path.basename(palette)}")
    for why, those in without.items():
        print(f"-- {why}: {', '.join(os.path.basename(path)[:-4] for path in those)}")


def split(data):
    at = 0
    while at < len(data):
        end = data.index(b"\0", at + 2)
        yield struct.unpack_from("<H", data, at)[0], data[at + 2:end]
        at = end + 1


if __name__ == "__main__":
    main()
