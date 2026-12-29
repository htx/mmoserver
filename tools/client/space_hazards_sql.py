#!/usr/bin/env python3
"""Write the nebulas and asteroid fields of the systems (docs/SPACE.md, "Nebulas", "Collisions").

    python3 -I tools/client/space_hazards_sql.py <extracted folder> nebulas   > mmoserverdb/migrations/339_nebulas.sql
    python3 -I tools/client/space_hazards_sql.py <extracted folder> asteroids > mmoserverdb/migrations/340_asteroid_fields.sql

<extracted folder> has the client's datatables/space/nebula and datatables/space/asteroidfield, taken out of your own Publish 14 client with
`tools/client/tre.py extract`. Nothing else is stored in the repository.
"""

import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import datatable  # noqa: E402

SYSTEMS = ["space_" + s for s in ("corellia", "dantooine", "dathomir", "endor", "light1", "lok", "naboo", "tatooine", "yavin4")]


def rows(folder, table, system):
    columns, all_rows = datatable.read(os.path.join(folder, "datatables/space/%s/%s.iff" % (table, system)))
    return [dict(zip(columns, r)) for r in all_rows]


def nebulas(folder):
    for system in SYSTEMS:
        for number, n in enumerate(rows(folder, "nebula", system), 1):
            if n["environmentalDamage"] or n["effectReactor"] or n["effectEngine"] or n["effectShields"]:
                sys.exit("%s %s does something the zone knows nothing about" % (system, n["name"]))
            # some have numbers for lightnings, but the client has none to show there
            strikes = n["lightningFrequency"] if n["lightningAppearace"] else 0
            yield system, "%d, '%s', %g, %g, %g, %g, %.4g, %g, %g, %g" % (number, n["name"], n["x"], n["y"], n["z"], n["radius"], strikes, n["lightningDurationMax"], n["lightningDamageMin"], n["lightningDamageMax"])


def fields(folder):
    for system in SYSTEMS:
        number = 0
        for f in rows(folder, "asteroidfield", system):
            place = [f["CenterLocation" + a] for a in "XYZ"]
            # one place in Endor's has only two numbers
            way = [[float(v) for v in p.split(",")] for p in f["SplineControlPoints"].split(":") if p.count(",") == 2] if f["Type"] == 2 else [place, place]
            for a, b in zip(way, way[1:]):
                number += 1
                yield system, "%d, %g, %g, %g, %g, %g, %g, %g" % (number, *a, *b, abs(f["Radius"]))


def insert(table, columns, all_rows):
    # by the systems' names: their numbers are this server's
    print("DELETE FROM %s;" % table)
    for system in SYSTEMS:
        mine = [r for s, r in all_rows if s == system]
        if mine:
            print("INSERT INTO %s (zone, %s)\n  SELECT p.planet_id, v.* FROM planet p, (SELECT %s) v WHERE p.name = '%s';" % (
                table, columns, "\n    UNION ALL SELECT ".join([", ".join("%s AS c%d" % (v.strip(), i) for i, v in enumerate(mine[0].split(",")))] + mine[1:]), system))


NEBULAS = """-- Nebulas (docs/SPACE.md, "Nebulas"): the client's table, as far as the zone needs it. Written by tools/client/space_hazards_sql.py from the Publish 14 client's
-- datatables/space/nebula: edit that, not this.
--
-- Needs migration 335. The ZoneServer needs it from this version on. Safe to run twice.
USE swganh;

CREATE TABLE IF NOT EXISTS space_nebulas (
  zone INT NOT NULL COMMENT 'planet.planet_id',
  number INT NOT NULL COMMENT 'the client''s: its row there, from 1',
  name VARCHAR(40) NOT NULL,
  x FLOAT NOT NULL, y FLOAT NOT NULL, z FLOAT NOT NULL,
  radius FLOAT NOT NULL,
  strikes FLOAT NOT NULL COMMENT 'lightnings a second',
  seconds FLOAT NOT NULL COMMENT 'how long one lasts at most',
  min_damage FLOAT NOT NULL, max_damage FLOAT NOT NULL,
  PRIMARY KEY (zone, number)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;
"""
ASTEROIDS = """-- Asteroid fields (docs/SPACE.md, "Collisions"): where a ship can have met one. Written by tools/client/space_hazards_sql.py from the Publish 14 client's
-- datatables/space/asteroidfield: edit that, not this.
--
-- Needs migration 335. The ZoneServer needs it from this version on. Safe to run twice.
USE swganh;

CREATE TABLE IF NOT EXISTS space_asteroid_fields (
  zone INT NOT NULL COMMENT 'planet.planet_id',
  number INT NOT NULL,
  x FLOAT NOT NULL, y FLOAT NOT NULL, z FLOAT NOT NULL,
  to_x FLOAT NOT NULL COMMENT 'a ball ends where it begins', to_y FLOAT NOT NULL, to_z FLOAT NOT NULL,
  radius FLOAT NOT NULL,
  PRIMARY KEY (zone, number)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;
"""


def main():
    if len(sys.argv) != 3 or sys.argv[2] not in ("nebulas", "asteroids"):
        sys.exit(__doc__)
    if sys.argv[2] == "nebulas":
        print(NEBULAS)
        insert("space_nebulas", "number, name, x, y, z, radius, strikes, seconds, min_damage, max_damage", list(nebulas(sys.argv[1])))
    else:
        print(ASTEROIDS)
        insert("space_asteroid_fields", "number, x, y, z, to_x, to_y, to_z, radius", list(fields(sys.argv[1])))


if __name__ == "__main__":
    main()
