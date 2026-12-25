#!/usr/bin/env python3
"""Check that everything that can drop has a name and a model in the client.

    mariadb swganh < query > drops.tsv
    python3 -I tools/client/loot_check.py <client folder> drops.tsv [--archives LIST]

with the query

    SELECT DISTINCT t.id, t.object_string, t.stf_file, t.stf_name, t.stf_detail_file, t.stf_detail_name
      FROM loot_pool_items p LEFT JOIN item_types t ON t.id = p.item_type_id;

For each type: its template is there, and so are its name in the client's
texts and the files its model is made of (appearance, meshes, shaders and
textures, as far as they name each other). Prints what is missing and ends
with 1 if anything is. A description is missing in the client itself for a
few; that is only said. A new type for the loot tables (docs/LOOT.md) should
pass this first.
"""

import csv
import os
import re
import struct
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import scenery  # noqa: E402
import tre  # noqa: E402

FILES = re.compile(rb"(?:appearance|shader|texture)/[\w/.]+\.(?:apt|cmp|dds|lmg|lod|mgn|msh|sat|sht|skt)", re.I)


def texts(data):
    """{key: text} of a string file."""
    count = struct.unpack_from("<IBII", data, 0)[3]
    pos, by_id, found = 13, {}, {}
    for _ in range(count):
        sid, _crc, length = struct.unpack_from("<III", data, pos)
        by_id[sid] = data[pos + 12:pos + 12 + length * 2].decode("utf-16-le")
        pos += 12 + length * 2
    for _ in range(count):
        sid, length = struct.unpack_from("<II", data, pos)
        found[data[pos + 8:pos + 8 + length].decode("latin-1")] = by_id.get(sid, "")
        pos += 8 + length
    return found


def missing_files(name, client, seen):
    """What a model needs and the client hasn't got."""
    name = name.lower().replace("\\", "/")
    if name in seen:
        return []
    seen.add(name)
    if name not in client.files:
        return [name]
    if name.endswith(".dds"):
        return []
    return [one for file in FILES.findall(client.read(name)) for one in missing_files(file.decode("latin-1"), client, seen)]


def main(argv):
    argv, archives = tre.split_archives_option(argv)
    if len(argv) != 2:
        print(__doc__)
        return 2
    client = tre.Client(argv[0], archives)
    with open(argv[1], newline="") as f:
        rows = list(csv.DictReader(f, delimiter="\t"))
    strings, wrong = {}, 0
    for row in rows:
        problems = []
        template = row["object_string"].lower()
        if template not in client.files:
            problems.append("no template")
        else:
            model = scenery.template_appearance(template, client.read)
            if not model:
                problems.append("no model")
            problems += missing_files(model, client, set()) if model else []
        def text(file, key):
            path = "string/en/%s.stf" % file
            if path not in strings:
                strings[path] = texts(client.read(path)) if path in client.files else {}
            return strings[path].get(key)

        if not text(row["stf_file"], row["stf_name"]):
            problems.append("no name (%s:%s)" % (row["stf_file"], row["stf_name"]))
        wrong += bool(problems)
        if not text(row["stf_detail_file"], row["stf_detail_name"]):
            problems.append("no description")
        if problems:
            print("%s %s: %s" % (row["id"], template, ", ".join(problems)))
    print("%d types, %d without a name or a model" % (len(rows), wrong))
    return 1 if wrong else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
