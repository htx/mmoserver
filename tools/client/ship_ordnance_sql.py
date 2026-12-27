#!/usr/bin/env python3
"""Write what the client knows of missiles, countermeasures and wings that open (migration 297_ship_ordnance.sql).

    python3 -I tools/client/ship_ordnance_sql.py <extracted folder> > mmoserverdb/migrations/297_ship_ordnance.sql

<extracted folder> has the client's datatables/space, taken out of your own
Publish 14 client with `tools/client/tre.py extract`. Nothing else is stored
in the repository.
"""

import os
import re
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import datatable  # noqa: E402

FOLDER = "object/tangible/ship/crafted/weapon/missile/shared_"

# How much of its damage a missile does to shields and to armour. The client only says it in words ("very effective against shields, but has no armor
# penetration", "moderately effective against shields and armor", "a hard time penetrating energy shields"); the numbers are ours, by those of ion
# cannons, disruptors and blasters in the shipwrights' schematics (0.75 and 0.25, 0.25 and 0.75, 0.5 and 0.5).
AGAINST = {"concussion": (0.9, 0.1), "proton": (0.5, 0.5), "imagerec": (0.5, 0.5), "seismic": (0.1, 0.9), "spacebomb": (0.75, 0.75)}

HEAD = """-- Missiles, countermeasures and wings that open, as the client knows them (docs/SPACE.md, "Missiles"). Written by tools/client/ship_ordnance_sql.py
-- from the Publish 14 client's tables: edit that, not this.
--
-- Needs migration 280. Safe to run twice.
USE swganh;

CREATE TABLE IF NOT EXISTS ship_missiles (
  id TINYINT UNSIGNED NOT NULL PRIMARY KEY COMMENT 'missile_type_id of the client''s datatables/space/missiles.iff',
  name VARCHAR(40) NOT NULL,
  min_seconds FLOAT NOT NULL COMMENT 'it flies so long at least',
  max_seconds FLOAT NOT NULL,
  speed FLOAT NOT NULL COMMENT 'm/s',
  counter_factor FLOAT NOT NULL COMMENT 'how well countermeasures work on it',
  lock_seconds FLOAT NOT NULL COMMENT 'so long the target has to be before the nose',
  lock_angle FLOAT NOT NULL COMMENT 'degrees off it',
  difficulty FLOAT NOT NULL COMMENT 'what a countermeasure has to be better than'
) ENGINE=InnoDB DEFAULT CHARSET=utf8;
REPLACE INTO ship_missiles (id, name, min_seconds, max_seconds, speed, counter_factor, lock_seconds, lock_angle, difficulty) VALUES
%s;

CREATE TABLE IF NOT EXISTS ship_ammunition (
  model VARCHAR(128) NOT NULL PRIMARY KEY COMMENT 'of a pack: item_types.object_string',
  launcher VARCHAR(64) NOT NULL COMMENT 'ship_components.name: what it is loaded into',
  kind TINYINT UNSIGNED NOT NULL COMMENT 'ship_missiles.id, or countermeasure_type_id of the client''s countermeasures.iff',
  on_shields FLOAT NOT NULL,
  on_armor FLOAT NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8;
REPLACE INTO ship_ammunition (model, launcher, kind, on_shields, on_armor) VALUES
%s;

ALTER TABLE ship_components
  ADD COLUMN IF NOT EXISTS ordnance TINYINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '1: launches missiles, 2: throws countermeasures';
UPDATE ship_components SET ordnance = 1 WHERE name IN (
  %s);
UPDATE ship_components SET ordnance = 2 WHERE name IN (
  %s);

-- Wings that open: these ships of the client have them. Open they make the ship a little slower.
ALTER TABLE ship_kits
  ADD COLUMN IF NOT EXISTS wing_speed FLOAT NULL COMMENT 'its share of its speed with open wings; NULL: it has none that open';
%s
"""


def text(value):
    return "'" + str(value).replace("\\", "\\\\").replace("'", "''") + "'"


def wrapped(words, width=170):
    lines = [""]
    for word in words:
        if len(lines[-1]) + len(word) > width:
            lines.append("")
        lines[-1] += word + ", "
    return "\n  ".join(line.rstrip() for line in lines).rstrip(",")


def main():
    if len(sys.argv) != 2:
        print(__doc__)
        sys.exit(1)

    def table(name):
        columns, rows = datatable.read(os.path.join(sys.argv[1], "datatables/space/%s.iff" % name))
        return [dict(zip(columns, row)) for row in rows]

    missiles, packs = [], []
    for m in table("missiles"):
        if m["name"].startswith("unused"):
            continue
        missiles.append("  (%d, %s, %g, %g, %g, %g, %g, %g, %g)" % (m["missile_type_id"], text(m["name"]), m["min_time"], m["max_time"], m["server_speed"],
                                                                   m["countermeasure_time_factor"], m["target_acquisition_seconds"], m["target_acquisition_angle"],
                                                                   m["countermeasure_difficulty"]))
        made = re.fullmatch(r"player_(\w+)_(mk\d)", m["name"])
        if made:
            packs.append("  (%s, %s, %d, %g, %g)" % ((text("%swpn_%s_missile_%s.iff" % (FOLDER, made[1], made[2])), text("wpn_launcher_%s_%s" % made.groups()), m["missile_type_id"])
                                                     + AGAINST[made[1]]))
    launchers, throwers = [], []
    for w in table("ship_weapon_components"):
        if w["missile"]:
            launchers.append(w["name"])
        elif w["countermeasure"]:
            throwers.append(w["name"])
            made = re.fullmatch(r"countermeasure_(\w+)_launcher", w["name"])
            if made:
                packs.append("  (%s, %s, %d, 0, 0)" % (text("%scountermeasure_%s_pack.iff" % (FOLDER, made[1])), text(w["name"]), w["projectile_index"]))
    wings = {}
    for c in table("ship_chassis"):
        if c["wing_open_speed_factor"] != 1:
            wings.setdefault(c["wing_open_speed_factor"], []).append(c["name"])
    print(HEAD % (",\n".join(missiles), ",\n".join(packs), wrapped([text(n) for n in launchers]), wrapped([text(n) for n in throwers]),
                  "\n".join("UPDATE ship_kits SET wing_speed = %g WHERE chassis IN (\n  %s);" % (share, wrapped([text(n) for n in names])) for share, names in sorted(wings.items()))), end="")


if __name__ == "__main__":
    main()
