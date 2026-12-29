#!/usr/bin/env python3
"""Write what else stands in the ships one can walk about in (docs/SPACE.md, "Ships with rooms").

    python3 -I tools/reference/ship_inside_sql.py loot     > mmoserverdb/migrations/342_loot_box.sql
    python3 -I tools/reference/ship_inside_sql.py conduits > mmoserverdb/migrations/343_conduits.sql

In the YT-1300 the places were measured in the game's later version, whose layout is the same file, as those in ship_rooms_sql.py. In the other two they
are reconstructed: the box is free on the floor of a storage room (the client's floors, appearance/collision/ykl37r_r8_*, vt49_r2_*), and each conduit hangs over the panel of its part, as the YT-1300's capacitor has it; the walls are flat there.
"""

import sys

BOX = "object/tangible/container/drum/shared_pob_ship_loot_box.iff"
BOX_TYPE = 9113     # item_types.id, data/script and SpaceRooms.cpp know it
EAST = (0, .707, 0, .707)
FIRST = {"loot": 40, "conduits": 50}    # ship_fixtures.number: after those of migration 300
SOUTH, NORTH = (0, 1, 0, 0), (0, 0, 0, 1)
CONDUIT = "object/tangible/ship/interior_components/shared_plasma_conduit_interior.iff"

# room, x, y, z, rotation x y z w
LOOT = {
    "player_yt1300": (5, -10.53, -1.70, -2.68, (0, .65, 0, .76)),
    "player_ykl37r": (8, -2.13, -1.77, 5.41, EAST),
    "player_decimator": (2, -7.54, -1.5, -1.07, EAST),
}

# the part (ship_slots.slot), name, room, x, y, z, rotation
CONDUITS = {
    "player_yt1300": (
        (0, "conduit_reactor", 6, 2.04, -.40, -7.10, (.01, -.01, .71, -.71)), (0, "conduit_reactor", 3, -2.57, -1.03, 13.45, SOUTH), (0, "conduit_reactor", 2, 10.94, .52, 10.51, (0, .71, 0, .71)),
        (1, "conduit_engine", 5, -2.10, -.34, -7.17, (-.02, -.04, .69, .72)), (1, "conduit_engine", 3, -.12, -1.03, 13.46, (-.71, .71, 0, 0)), (1, "conduit_engine", 2, 14.86, .52, 10.62, (0, -.71, 0, .71)),
        (2, "conduit_shield_0", 3, 3.33, -.01, 2.84, NORTH), (6, "conduit_capacitor", 6, 3.51, .61, -2.00, SOUTH), (6, "conduit_capacitor", 4, -6.43, 1.63, -.02, (-.40, .59, -.40, -.59))),
    "player_ykl37r": (
        (0, "conduit_reactor", 6, .49, .31, -10.25, NORTH), (1, "conduit_engine", 6, -2.51, .31, -10.25, NORTH), (2, "conduit_shield_0", 6, 2.99, .31, -5.48, SOUTH), (6, "conduit_capacitor", 6, -2.51, .31, -5.48, SOUTH)),
    "player_decimator": (
        (0, "conduit_reactor", 2, -7.42, .61, -4.27, NORTH), (1, "conduit_engine", 2, 6.58, .61, -4.27, NORTH), (2, "conduit_shield_0", 2, -.92, .21, 9.2, SOUTH), (6, "conduit_capacitor", 2, -7.42, .61, 2.04, SOUTH)),
}


def text(value):
    return "'" + value.replace("'", "''") + "'"


def fixtures(what, rows):
    """'rows': chassis, room, kind, slot, model, name, place, rotation."""
    first, seen = FIRST[what], {}
    print("DELETE FROM ship_fixtures WHERE number BETWEEN %d AND %d;" % (first, first + 9))
    print("INSERT INTO ship_fixtures (chassis, number, room, kind, slot, model, name_file, name_key, x, y, z, qx, qy, qz, qw, stand_x, stand_y, stand_z) VALUES")
    lines = []
    for chassis, room, kind, slot, model, name, place, turned in rows:
        number = seen[chassis] = seen.get(chassis, first - 1) + 1
        lines.append("  (%s, %d, %d, %d, %d, %s, %s, %s, %s)" % (text(chassis), number, room, kind, slot, text(model), text("space/space_item" if name else ""), text(name),
                                                                 ", ".join("%g" % v for v in (*place, *turned, *place))))
    print(",\n".join(lines) + ";")


def loot():
    print("""-- The loot box of ships one can walk about in (docs/SPACE.md, "Ships with rooms"): what is found in space goes into it. Written by tools/reference/ship_inside_sql.py, which
-- says where its numbers are from: edit that, not this.
--
-- Needs migration 303. Safe to run twice.
USE swganh;

-- 75 things: the volume of the client's template. (Not REPLACE: that takes every box there is along, and what is in it.)
INSERT INTO item_types (id, object_string, stf_name, stf_file, stf_detail_name, stf_detail_file, bazaar_category, equipSlots, equipRestrictions, complete, b_isSitable, container) VALUES
  (%d, %s, 'pob_loot', 'space/space_interaction', 'pob_loot', 'space/space_interaction', 0, '0', 0, 'No', 0, 75)
  ON DUPLICATE KEY UPDATE object_string = VALUES(object_string), stf_name = VALUES(stf_name), stf_file = VALUES(stf_file), stf_detail_name = VALUES(stf_detail_name), stf_detail_file = VALUES(stf_detail_file), bazaar_category = VALUES(bazaar_category), equipSlots = VALUES(equipSlots), equipRestrictions = VALUES(equipRestrictions), complete = VALUES(complete), b_isSitable = VALUES(b_isSitable), container = VALUES(container);
""" % (BOX_TYPE, text(BOX)))
    fixtures("loot", [(chassis, room, 12, 0, "", "", (x, y, z), turned) for chassis, (room, x, y, z, turned) in LOOT.items()])
    print("""
-- A ship's own box, in the room its plan has for it; it is made when the ship is entered for the first time. 0: this ship has none.
DROP FUNCTION IF EXISTS sf_ShipLootBox;
DELIMITER $$
CREATE FUNCTION sf_ShipLootBox(of_ship BIGINT(20) UNSIGNED, of_chassis VARCHAR(40)) RETURNS BIGINT(20) UNSIGNED SQL SECURITY INVOKER
BEGIN
  DECLARE box, cell BIGINT(20) UNSIGNED DEFAULT 0;
  DECLARE at_room INT DEFAULT 0;
  SELECT IFNULL(MIN(i.id), 0) FROM items i INNER JOIN structure_cells c ON (c.id = i.parent_id) WHERE c.parent_id = of_ship AND i.item_type = %d INTO box;
  SELECT IFNULL(MAX(room), 0) FROM ship_fixtures WHERE chassis = of_chassis AND kind = 12 INTO at_room;
  SELECT IFNULL(MAX(v.id), 0) FROM (SELECT id, ROW_NUMBER() OVER (ORDER BY id) AS number FROM structure_cells WHERE parent_id = of_ship) v WHERE v.number = at_room INTO cell;
  IF cell = 0 THEN
    RETURN 0;
  END IF;
  IF box > 0 THEN
    -- where the plan has it now
    UPDATE items i INNER JOIN ship_fixtures f ON (f.chassis = of_chassis AND f.kind = 12) SET i.parent_id = cell, i.x = f.x, i.y = f.y, i.z = f.z, i.oX = f.qx, i.oY = f.qy, i.oZ = f.qz, i.oW = f.qw WHERE i.id = box;
    RETURN box;
  END IF;
  INSERT INTO items (parent_id, item_family, item_type, privateowner_id, x, y, z, oX, oY, oZ, oW)
    SELECT cell, 5, %d, 0, x, y, z, qx, qy, qz, qw FROM ship_fixtures WHERE chassis = of_chassis AND kind = 12;
  RETURN LAST_INSERT_ID();
END $$
DELIMITER ;""" % (BOX_TYPE, BOX_TYPE))


def conduits():
    print("""-- Plasma conduits in the ships one can walk about in (docs/SPACE.md, "Damage inside a ship"): they burst when their part is hit. Written by tools/reference/ship_inside_sql.py,
-- which says where its numbers are from: edit that, not this.
--
-- Needs migration 300, and the ZoneServer of the same day. Safe to run twice.
USE swganh;
""")
    fixtures("conduits", [(chassis, room, 13, slot, CONDUIT, name, (x, y, z), turned) for chassis, all_of_it in CONDUITS.items() for slot, name, room, x, y, z, turned in all_of_it])


if __name__ == "__main__":
    if len(sys.argv) != 2 or sys.argv[1] not in ("loot", "conduits"):
        sys.exit(__doc__)
    globals()[sys.argv[1]]()
