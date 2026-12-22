#!/usr/bin/env python3
"""Generate the migration with the creatures' body sizes (creature_bodies).

    python3 tools/reference/creature_bodies_sql.py <client folder> [--archives LIST] > mmoserverdb/migrations/NNN_creature_bodies.sql

From the client's own object templates (object/mobile/shared_*.iff, and the
players' species): scale (one figure, or a range), collisionRadius and
collisionLength, as each or the template it derives from has them. The client
draws a creature at the scale the server sends, so the server has to know it.
Bodies like a person's (scale 1, radius 0.5, length 1.5) are left out: that is
what the server takes for a model that isn't in the table.
"""
import os
import re
import struct
import sys

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "client"))
import tre  # noqa: E402

KEYS = ("scale", "collisionRadius", "collisionLength")
PERSON = ((1.0, 1.0), 0.5, 1.5)


def value(data):
    """A float parameter: its kind (1 one value, 3 a range), a delta mark, the value(s)."""
    if data[0] == 1:
        return struct.unpack("<f", data[2:6]) * 2
    if data[0] == 3:
        return struct.unpack("<ff", data[2:10])
    return None


def load(client, name, known):
    if name not in known:
        known[name] = {}
        try:
            data = client.read(name)
        except KeyError:
            return known[name]
        found = {}
        base = re.search(rb"DERVXXXX....([\w/]+\.iff)\0", data, re.S)
        if base:
            found.update(load(client, base.group(1).decode(), known))
        for key in KEYS:
            at = re.search(rb"XXXX...." + key.encode() + rb"\0(.{1,10})", data, re.S)
            read = at and value(at.group(1).ljust(10, b"\0"))
            if read:
                found[key] = read
        known[name] = found
    return known[name]


def main(argv):
    argv, archives = tre.split_archives_option(argv)
    if len(argv) != 1:
        sys.exit(__doc__)
    client = tre.Client(argv[0], archives)
    known, rows = {}, []
    for name in sorted(set(client.names("object/mobile/shared_*.iff")) | set(client.names("object/creature/player/shared_*.iff"))):
        found = load(client, name, known)
        low, high = sorted(found.get("scale", (1.0, 1.0)))
        radius = max(found.get("collisionRadius", (0.5, 0.5)))
        length = max(found.get("collisionLength", (1.5, 1.5)))
        if low <= 0 or radius <= 0 or ((low, high), radius, length) == PERSON:
            continue
        rows.append("  ('%s', %.3g, %.3g, %.3g, %.3g)" % (name, low, high, radius, max(length, 2 * radius)))
    print("""-- The size of the creatures' bodies (docs/COMBAT.md, "Where creatures stand"):
-- the scale the client's template gives a model, one figure or a range, and
-- its body's radius and length at scale 1, in metres. The server sent scale 1
-- for all of them, so an eopie was twice its size and a worrt half; and a
-- creature stopped where its middle, not its body, was near its target.
-- Generated from the Publish 14 client by tools/reference/creature_bodies_sql.py;
-- models with a person's body are left out.
CREATE TABLE IF NOT EXISTS swganh.creature_bodies (
  model char(255) NOT NULL PRIMARY KEY,
  scale_min float NOT NULL,
  scale_max float NOT NULL,
  radius float NOT NULL,
  length float NOT NULL
);

REPLACE INTO swganh.creature_bodies (model, scale_min, scale_max, radius, length) VALUES""")
    print(",\n".join(rows) + ";")


if __name__ == "__main__":
    main(sys.argv[1:])
