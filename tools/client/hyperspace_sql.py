#!/usr/bin/env python3
"""Write the points of the galaxy map (migration 295_hyperspace.sql).

    python3 -I tools/client/hyperspace_sql.py <extracted folder> > mmoserverdb/migrations/295_hyperspace.sql

<extracted folder> has the client's datatables/space/hyperspace, taken out of your own Publish 14 client with
`tools/client/tre.py extract`. Nothing else is stored in the repository.
"""

import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import datatable  # noqa: E402


def main():
    if len(sys.argv) != 2:
        print(__doc__)
        sys.exit(1)
    columns, rows = datatable.read(os.path.join(sys.argv[1], "datatables/space/hyperspace/hyperspace_locations.iff"))
    points = []
    for row in (dict(zip(columns, r)) for r in rows):
        if row["REQUIRED_COMMAND"]:
            sys.exit("%s needs a command: the zone doesn't look at that" % row["HYPERSPACE_POINT_NAME"])
        points.append("('%s', '%s', %g, %g, %g)" % (row["HYPERSPACE_POINT_NAME"], row["SCENE"], float(row["X"]), float(row["Y"]), float(row["Z"])))
    print("""-- Hyperspace (docs/SPACE.md): the points of the client's galaxy map, and where a ship comes out that has jumped to another zone. Written by
-- tools/client/hyperspace_sql.py from the Publish 14 client's datatables/space/hyperspace: edit that, not this.
--
-- Needs migration 289; an older ZoneServer runs with it. Safe to run twice.
USE swganh;

CREATE TABLE IF NOT EXISTS hyperspace_points (
  name VARCHAR(40) NOT NULL COMMENT 'hyperspace_points_n',
  scene VARCHAR(40) NOT NULL COMMENT 'planet.name',
  x FLOAT NOT NULL, y FLOAT NOT NULL, z FLOAT NOT NULL,
  PRIMARY KEY (name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;
REPLACE INTO hyperspace_points (name, scene, x, y, z) VALUES
  %s;

ALTER TABLE ships
  ADD COLUMN IF NOT EXISTS exit_x FLOAT NULL COMMENT 'it is in hyperspace, and comes out here in the zone `flies`; NULL: it isn''t',
  ADD COLUMN IF NOT EXISTS exit_y FLOAT NOT NULL DEFAULT 0,
  ADD COLUMN IF NOT EXISTS exit_z FLOAT NOT NULL DEFAULT 0,
  ADD COLUMN IF NOT EXISTS exit_front FLOAT NOT NULL DEFAULT 0 COMMENT 'what was left of its shields and of the energy for its weapons',
  ADD COLUMN IF NOT EXISTS exit_back FLOAT NOT NULL DEFAULT 0,
  ADD COLUMN IF NOT EXISTS exit_capacitor FLOAT NOT NULL DEFAULT 0;

DELETE FROM command_table WHERE id IN (2152, 2153);
INSERT INTO command_table (id, commandname, characterability, deny_in_states, scripthook, failscripthook, commandgroup, maxrangetotarget, addtocombatqueue, healthcost, actioncost,
    mindcost, accuracy_bonus, forcecost, forcecost_multiplier, cbt_spam, deny_in_locomotion, attacker_end_posture) VALUES
  (2152, 'hyperspace', '', 0, '', '', 0, 0, 0, 0, 0, 0, 0, 0, 0, '', 0, ''),
  (2153, 'aborthyperspace', '', 0, '', '', 0, 0, 0, 0, 0, 0, 0, 0, 0, '', 0, '');""" % ",\n  ".join(points))


if __name__ == "__main__":
    main()
