#!/usr/bin/env python3
"""Write the ships' tables (migration 280_ships.sql) from the client's data.

    python3 -I tools/client/ships_sql.py <extracted folder> > mmoserverdb/migrations/280_ships.sql

<extracted folder> has the client's datatables/space and datatables/command,
taken out of your own Publish 14 client with `tools/client/tre.py extract`.
What a chassis has room for and which parts exist is the client's; what a part
is worth is not in the client (migration 281). Nothing else is stored in the
repository.
"""

import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import datatable  # noqa: E402

HEAD = """-- What the client knows of ships (docs/SPACE.md): which chassis has room for what, and all parts. Written by
-- tools/client/ships_sql.py from the Publish 14 client's datatables/space: edit that, not this.
--
-- Safe to run twice. Without migration 281 nobody has a ship.
USE swganh;

CREATE TABLE IF NOT EXISTS ship_slots (
  slot TINYINT UNSIGNED NOT NULL COMMENT 'the number the client''s messages use',
  name VARCHAR(20) NOT NULL,
  PRIMARY KEY (slot)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COMMENT='the places for parts in a ship, in the client''s order';

CREATE TABLE IF NOT EXISTS ship_chassis_slots (
  chassis VARCHAR(40) NOT NULL,
  slot TINYINT UNSIGNED NOT NULL,
  hit_weight SMALLINT UNSIGNED NOT NULL COMMENT 'how often this part is hit, against the others',
  targetable TINYINT UNSIGNED NOT NULL COMMENT 'can be aimed at',
  fits VARCHAR(64) NOT NULL COMMENT 'what goes in: ship_components.fits',
  PRIMARY KEY (chassis, slot)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COMMENT='what a chassis has room for';

CREATE TABLE IF NOT EXISTS ship_components (
  name VARCHAR(64) NOT NULL,
  type VARCHAR(20) NOT NULL,
  model VARCHAR(128) NOT NULL COMMENT 'the part outside of a ship',
  fits VARCHAR(64) NOT NULL,
  projectile TINYINT UNSIGNED NOT NULL DEFAULT 0 COMMENT 'weapons: which bolt',
  reach FLOAT NOT NULL DEFAULT 0 COMMENT 'weapons: metres',
  speed FLOAT NOT NULL DEFAULT 0 COMMENT 'weapons: metres a second',
  special TINYINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '1 missile, 2 countermeasure, 3 mining, 4 tractor',
  PRIMARY KEY (name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COMMENT='all parts of ships';
"""

# commands of the client's space table that the server does (src/ZoneServer/SpaceManager.cpp)
COMMANDS = ["launchIntoSpace", "escapePod", "closeWings", "openWings"]
FIRST_COMMAND = 2150


def table(folder, name):
    columns, rows = datatable.read(os.path.join(folder, name))
    return [dict(zip(columns, row)) for row in rows]


def text(value):
    return "'" + str(value).replace("\\", "\\\\").replace("'", "''") + "'"


def insert(name, columns, rows, per=60):
    out = []
    for i in range(0, len(rows), per):
        out.append("REPLACE INTO %s (%s) VALUES\n  %s;" % (name, ", ".join(columns), ",\n  ".join(
            "(" + ", ".join(row) + ")" for row in rows[i:i + per])))
    return "\n".join(out)


def main():
    if len(sys.argv) != 2:
        print(__doc__)
        sys.exit(1)
    folder = sys.argv[1]

    columns, _ = datatable.read(os.path.join(folder, "datatables/space/ship_chassis.iff"))
    slots = [c[:-len("_hitweight")] for c in columns if c.endswith("_hitweight")]
    print(HEAD)
    print(insert("ship_slots", ["slot", "name"], [[str(i), text(s)] for i, s in enumerate(slots)]))

    rows = []
    for chassis in table(folder, "datatables/space/ship_chassis.iff"):
        for i, slot in enumerate(slots):
            fits = str(chassis[slot] or "").strip()
            if fits:
                rows.append([text(chassis["name"]), str(i), str(int(float(chassis[slot + "_hitweight"]))),
                             str(int(chassis[slot + "_targetable"])), text(fits)])
    print()
    print(insert("ship_chassis_slots", ["chassis", "slot", "hit_weight", "targetable", "fits"], rows, 200))

    weapons = {w["name"]: w for w in table(folder, "datatables/space/ship_weapon_components.iff")}
    rows, seen = [], set()
    for part in table(folder, "datatables/space/ship_components.iff"):
        if part["name"] in seen:
            continue
        seen.add(part["name"])
        w = weapons.get(part["name"], {})
        special = next((n for n, c in enumerate(["missile", "countermeasure", "mining", "tractor"], 1)
                        if int(w.get(c) or 0)), 0)
        rows.append([text(part["name"]), text(part["component_type"]), text(part["shared_object_template"] or ""),
                     text(part["compatibility"] or ""), str(int(w.get("projectile_index") or 0)),
                     "%g" % float(w.get("range") or 0), "%g" % float(w.get("speed") or 0), str(special)])
    print()
    print(insert("ship_components", ["name", "type", "model", "fits", "projectile", "reach", "speed", "special"], rows, 100))
    print()
    print("DELETE FROM command_table WHERE id BETWEEN %d AND %d;" % (FIRST_COMMAND, FIRST_COMMAND + 49))
    print("INSERT INTO command_table (id, commandname, characterability, deny_in_states, scripthook, failscripthook, commandgroup, "
          "maxrangetotarget, addtocombatqueue, healthcost, actioncost, mindcost, accuracy_bonus, forcecost, forcecost_multiplier, "
          "cbt_spam, deny_in_locomotion, attacker_end_posture) VALUES")
    print(",\n".join("  (%d, %s, '', 0, '', '', 0, 0, 0, 0, 0, 0, 0, 0, 0, '', 0, '')" % (FIRST_COMMAND + i, text(c))
                     for i, c in enumerate(COMMANDS)) + ";")


if __name__ == "__main__":
    main()
