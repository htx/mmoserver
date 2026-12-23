#!/usr/bin/env python3
"""Write the migration with the ground structures take, from the client.

    python3 -I tools/client/footprints_sql.py <client folder> [--archives LIST] > migration.sql

A shared object template may name a footprint (structureFootprintFileName, a
.sfp file: which 8 m lots the structure takes) and a radius nobody may build
in (noBuildRadius: lairs, camps, some rocks and flagpoles). Both are inherited
from the base templates. The client refuses a placement by them, and with this
table (structure_footprints) the zone server does too.

A .sfp, as read from the Publish 14 client's files: FORM FOOT / FORM 0000 with
INFO (width, height, the pivot's column and row, the row counted from the
lowest z (int32), two tolerances in metres (float), the second is the one
used), optionally DATA (int32 x0, z0, x1, z1: the columns and rows whose slope
counts, both ends included) and PRNT, a NUL-terminated string per row, the
first with the highest z: F the structure, H kept free around it, '.' anyone's.
"""

import os
import struct
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import scenery  # noqa: E402
import tre  # noqa: E402

HEAD = """\
-- The ground structures take, and how far from some things nobody may build:
-- the zone server checks a placement by them, and keeps lairs away from
-- structures (docs/SPAWNS.md, KNOWN_ISSUES #72). From the Publish 14 client's own
-- object templates and footprint files, written by
-- tools/client/footprints_sql.py.
--
-- width, height: in lots of 8 m. pivot_x, pivot_z: the lot the structure's
-- position is in, from the lowest x and z. tolerance: metres between the
-- highest and the lowest ground. slope_*: the columns and rows whose ground
-- counts for that, both ends included, row 0 the first. lots: the rows, the
-- first with the highest z, separated by "/": F the structure, H kept free
-- around it, "." anyone's. Empty: it takes no ground. no_build_radius: metres.
CREATE TABLE IF NOT EXISTS swganh.structure_footprints (
  template VARCHAR(128) NOT NULL,
  width TINYINT UNSIGNED NOT NULL DEFAULT 0,
  height TINYINT UNSIGNED NOT NULL DEFAULT 0,
  pivot_x TINYINT UNSIGNED NOT NULL DEFAULT 0,
  pivot_z TINYINT UNSIGNED NOT NULL DEFAULT 0,
  tolerance FLOAT NOT NULL DEFAULT 0,
  slope_x0 TINYINT UNSIGNED NOT NULL DEFAULT 0,
  slope_z0 TINYINT UNSIGNED NOT NULL DEFAULT 0,
  slope_x1 TINYINT UNSIGNED NOT NULL DEFAULT 0,
  slope_z1 TINYINT UNSIGNED NOT NULL DEFAULT 0,
  lots VARCHAR(512) NOT NULL DEFAULT '',
  no_build_radius FLOAT NOT NULL DEFAULT 0,
  PRIMARY KEY (template)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;

"""


def number(name, key, read):
    """A template's float property `key`, following its base templates."""
    key = key.encode() + b"\0"
    seen = set()
    while name and name not in seen:
        seen.add(name)
        try:
            data = read(name)
        except KeyError:
            return 0.0
        at = data.find(key)
        if at >= 0 and data[at + len(key)] == 1:
            # a sign follows (added to the base's value or not), then the value
            return struct.unpack("<f", data[at + len(key) + 2:at + len(key) + 6])[0]
        derv = data.find(b"DERV")
        x = data.find(b"XXXX", derv) if derv >= 0 else -1
        name = data[x + 8:data.find(b"\0", x + 8)].decode("latin1") if x >= 0 else None
    return 0.0


def footprint(d):
    """(width, height, pivot x, pivot z, tolerance, slope box, rows) of a .sfp."""
    top = next(scenery.chunks(d, 0, len(d)))
    version = next(scenery.chunks(d, top[2], top[3]))
    parts = {t: d[b:e] for t, _, b, e in scenery.chunks(d, version[2], version[3])}
    width, height, pivot_x, pivot_z, _, tolerance = struct.unpack("<4i2f", parts["INFO"][:24])
    box = struct.unpack("<4i", parts["DATA"][:16]) if "DATA" in parts else (0, 0, width - 1, height - 1)
    rows = [r.decode("latin1").upper() for r in parts["PRNT"].split(b"\0")[:height]]
    return width, height, pivot_x, pivot_z, tolerance, box, rows


def main(argv):
    argv, archives = tre.split_archives_option(argv)
    if len(argv) != 1:
        print(__doc__)
        return 2
    client = tre.Client(argv[0], archives)
    grounds, circles = [], {}
    for name in client.names("object/*/shared_*.iff"):
        file = (scenery.template_property(name, "structureFootprintFileName", client.read) or "").lower().replace("\\", "/")
        radius = number(name, "noBuildRadius", client.read)
        if file in client.files:
            width, height, px, pz, tolerance, box, rows = footprint(client.read(file))
            grounds.append("('%s', %d, %d, %d, %d, %g, %d, %d, %d, %d, '%s', %g)"
                           % ((name, width, height, px, pz, tolerance) + tuple(box) + ("/".join(rows), radius)))
        elif radius > 0:
            circles.setdefault(radius, []).append(name)
    sys.stdout.write(HEAD)
    sys.stdout.write("REPLACE INTO swganh.structure_footprints (template, width, height, pivot_x, pivot_z, tolerance,\n"
                     "  slope_x0, slope_z0, slope_x1, slope_z1, lots, no_build_radius) VALUES\n" + ",\n".join(grounds) + ";\n")
    sys.stdout.write("\n-- Nothing but a circle: lairs, camps and other places, rocks, flagpoles.\n"
                     "REPLACE INTO swganh.structure_footprints (template, no_build_radius) VALUES\n"
                     + ",\n".join("('%s', %g)" % (n, r) for r in sorted(circles) for n in circles[r]) + ";\n")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
