#!/usr/bin/env python3
"""Write which commands nobody can give aboard a ship with rooms (migration 301_aboard_ships.sql).

    python3 -I tools/client/aboard_commands_sql.py <extracted folder> > mmoserverdb/migrations/301_aboard_ships.sql

<extracted folder> has the client's datatables/command and datatables/space, taken out of your own
Publish 14 client with `tools/client/tre.py extract`: its command_table.iff has
a column for each state somebody is in (S:shipInterior), ship_turret.iff has
the turrets.
"""

import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import datatable  # noqa: E402


def main():
    if len(sys.argv) != 2:
        print(__doc__)
        sys.exit(1)
    denied = set()
    for name in ("command_table", "command_table_ground"):
        columns, rows = datatable.read(os.path.join(sys.argv[1], "datatables/command/%s.iff" % name))
        denied |= {row[0] for row in rows if not row[columns.index("S:shipInterior")]}
    lines = [""]
    for name in sorted(denied, key=str.lower):
        word = "'%s', " % name.strip()
        if len(lines[-1]) + len(word) > 170:
            lines.append("")
        lines[-1] += word
    turrets = ["('%s', %d, %g, %g, %g, %g)" % ((row[0], 12 + row[1]) + tuple(row[2:6])) for row in datatable.read(os.path.join(sys.argv[1], "datatables/space/ship_turret.iff"))[1]]
    print("""-- Who is aboard a ship that isn't his own, who may do what there, and what nobody can do while he is in one (docs/SPACE.md, "Ships with rooms"). Written by
-- tools/client/aboard_commands_sql.py, the commands from the client's own table: edit that, not this.
--
-- Needs migration 300. Safe to run twice.
USE swganh;

-- A row while he is a guest. He himself is at the starport the ship came from, for the database: there he is when he logs in again.
CREATE TABLE IF NOT EXISTS ship_passengers (
  character_id BIGINT(20) UNSIGNED NOT NULL PRIMARY KEY,
  ship_id BIGINT(20) UNSIGNED NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8;
-- The lists of a ship's terminal, like a house's. The owner is on none of them.
CREATE TABLE IF NOT EXISTS ship_access (
  ship_id BIGINT(20) UNSIGNED NOT NULL,
  list VARCHAR(8) NOT NULL COMMENT 'ADMIN, ENTRY, BAN',
  character_id BIGINT(20) UNSIGNED NOT NULL,
  PRIMARY KEY (ship_id, list, character_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

-- Which places for weapons are turrets: only a gunner fires those. How far they turn, in degrees, up is negative.
CREATE TABLE IF NOT EXISTS ship_turrets (
  chassis VARCHAR(40) NOT NULL,
  slot TINYINT UNSIGNED NOT NULL,
  min_yaw FLOAT NOT NULL,
  max_yaw FLOAT NOT NULL,
  min_pitch FLOAT NOT NULL,
  max_pitch FLOAT NOT NULL,
  PRIMARY KEY (chassis, slot)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;
REPLACE INTO ship_turrets (chassis, slot, min_yaw, max_yaw, min_pitch, max_pitch) VALUES
  %s;

DELETE FROM command_table WHERE id BETWEEN 2158 AND 2160;
INSERT INTO command_table (id, commandname, characterability, deny_in_states, scripthook, failscripthook, commandgroup, maxrangetotarget, addtocombatqueue, healthcost, actioncost,
    mindcost, accuracy_bonus, forcecost, forcecost_multiplier, cbt_spam, deny_in_locomotion, attacker_end_posture) VALUES
  (2158, 'pilotship', '', 0, '', '', 0, 0, 0, 0, 0, 0, 0, 0, 0, '', 0, ''),
  (2159, 'unpilotship', '', 0, '', '', 0, 0, 0, 0, 0, 0, 0, 0, 0, '', 0, ''),
  (2160, 'leavestation', '', 0, '', '', 0, 0, 0, 0, 0, 0, 0, 0, 0, '', 0, '');

-- What a fighter's pilot can't do the pilot of a ship with rooms can't either.
UPDATE command_table SET deny_in_states = deny_in_states | CAST(0x200000000 AS UNSIGNED) WHERE deny_in_states & 0x20000000 <> 0;
UPDATE command_table SET deny_in_states = deny_in_states | CAST(0x100000000 AS UNSIGNED) WHERE commandname IN (
  %s);""" % (",\n  ".join(turrets), "\n  ".join(line.rstrip() for line in lines).rstrip(",")))


if __name__ == "__main__":
    main()
