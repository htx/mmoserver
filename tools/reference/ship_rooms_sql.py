#!/usr/bin/env python3
"""Write the ships one can walk about in: their rooms and what stands in them (migration 300_ship_rooms.sql).

    python3 -I tools/reference/ship_rooms_sql.py > mmoserverdb/migrations/300_ship_rooms.sql

The rooms and their numbers are those of the client's portal layouts (appearance/yt1300.pob, ykl37r.pob, vt49.pob), the things are its
templates (object/tangible/shipcontrol, object/tangible/ship/interior_components). No client file says where they stand. In the YT-1300 that was
measured in the game's later version, whose layout is the same file. In the other two it is reconstructed from what the client has: the pilot's
view into hyperspace (cockpit/*.iff), which stands between and behind the chairs, the consoles, the floors and the round shafts of the ladders. The panels
of the ships' parts hang where a wall is flat and free over the floor (those of the YT-1300 that were not measured, too).
How the ships fly is from their pages on the game's wiki, hull and mass are the middle of their schematics.
"""

import math

ROOMS = {
    "player_yt1300": ("hall1", "cockpit", "lounge", "hall4", "storage5", "storage6", "turretaccess"),
    "player_ykl37r": ("cockpit", "airlock", "hallport", "hallmid", "hallsb", "engineering", "hallfore", "storage", "cabin", "turretaccess"),
    "player_decimator": ("cockpit", "storage2", "storage3", "lounge"),
}

# kind: number (common::ShipFixture), template, its name
KINDS = {
    "pilot": (1, "shipcontrol/shared_shipcontrol_falcon", "space/space_item", "shipcontrol_falcon"),
    "operations": (2, "shipcontrol/shared_shipoperations_falcon", "space/space_item", "shipoperations_falcon"),
    "turrets": (3, "shipcontrol/shared_turretcontrol_falcon", "space/space_item", "turretcontrol_falcon"),
    "turrets_low": (3, "shipcontrol/shared_turretcontrol_vt49", "space/space_item", "turretcontrol_falcon"),
    "terminal": (4, "terminal/shared_terminal_pob_ship", "space/space_interaction", "terminal_pob_ship"),
    "hatch": (5, "ship/interior_components/shared_escape_pod_hatch", "space/space_item", "escape_pod"),
    "entrance": (6, "", "", ""),            # where who comes aboard stands
    "chair": (7, "furniture/space/shared_frn_chair_falcon_passenger_s02", "frn_n", "frn_chair"),
    # a part of the ship, by its slot
    "reactor": (9, "ship/interior_components/shared_reactor_interior", "space/space_item", "reactor_interior_n", 0),
    "engine": (9, "ship/interior_components/shared_engine_interior", "space/space_item", "engine_interior_n", 1),
    "shield": (9, "ship/interior_components/shared_shield_generator_interior", "space/space_item", "shield_generator_interior_n", 2),
    "capacitor": (9, "ship/interior_components/shared_capacitor_interior", "space/space_item", "capacitor_interior_n", 6),
    # another panel's template, which looks the same: the client doesn't find the picture of the booster's
    "booster": (9, "ship/interior_components/shared_hull_access_interior", "space/space_item", "booster_kit_interior_n", 7),
    "droid": (9, "ship/interior_components/shared_droid_interface_interior", "space/space_item", "droid_interface_interior_n", 8),
    "weapon0": (9, "ship/interior_components/shared_weapon_interior", "space/space_item", "weapon_interior_n", 12),
    "weapon1": (9, "ship/interior_components/shared_weapon_interior", "space/space_item", "weapon_interior_n", 13),
    "launcher": (9, "ship/interior_components/shared_missile_launcher_interior", "space/space_item", "missile_launcher_interior_n", 14),
    "hull": (9, "ship/interior_components/shared_hull_access_interior", "space/space_item", "hull_access_interior_n", 111),
}

SOUTH, EAST, WEST, NORTH = (0, 1, 0, 0), (0, .707, 0, .707), (0, -.707, 0, .707), (0, 0, 0, 1)     # which way the front looks: -z, +x, -x, +z

# what, room, x, y, z, rotation x y z w or degrees, for a seat: where somebody stands who gets up
THINGS = {
    "player_yt1300": (
        ("pilot", 2, 12.26, .14, 12.55, NORTH, (12.5, .14, 11.4)), ("operations", 2, 13.56, .14, 12.45, NORTH, (13.3, .14, 11.4)), ("chair", 2, 11.81, .14, 10.48, NORTH), ("chair", 2, 13.99, .14, 10.49, NORTH),
        ("entrance", 1, 12.6, -.35, 7.5, NORTH), ("turrets", 7, -3.28, -.3, .02, WEST, (-5.4, -1.6, 0)), ("terminal", 4, -9.94, -1.66, 1.72, EAST), ("hatch", 1, 11.61, -.59, 1.02, SOUTH),
        ("reactor", 6, 8.61, -.24, -9.87, (-.26, -.28, .66, .65)), ("engine", 5, -8.64, -.05, -9.85, (.27, .27, .65, .65)), ("shield", 3, 2.48, -.44, 11.7, SOUTH),
        ("capacitor", 6, 3.47, -.15, -2.01, SOUTH), ("weapon0", 5, -4.48, .04, -2.04, (.71, .71, .01, .01)),
        ("booster", 5, -12.02, .01, -2, 180), ("weapon1", 5, -4.2, -.21, -11.47, 300), ("droid", 3, -4.05, -.5, 10.73, 90), ("launcher", 6, 12.58, -.35, -3.46, 285), ("hull", 1, 13.7, -.25, -.08, 270)),
    "player_ykl37r": (
        ("pilot", 1, -17.8, -1.87, 3.55, NORTH, (-17.6, -1.87, 2.5)), ("operations", 1, -16.5, -1.87, 3.55, NORTH, (-16.7, -1.87, 2.5)), ("entrance", 1, -17.15, -1.87, 1.4, NORTH), ("turrets_low", 10, 0, -.95, 1.18, SOUTH, (0, -1.77, -2)),
        ("terminal", 4, 3.5, -1.77, -2.72, SOUTH), ("hatch", 2, -18.69, -1.25, -6.8, WEST),
        ("reactor", 6, .49, -.45, -10.25, 0), ("engine", 6, -2.51, -.45, -10.25, 0), ("booster", 6, 2.99, -.45, -10.25, 0), ("shield", 6, 2.99, -.45, -5.48, 180), ("capacitor", 6, -2.51, -.45, -5.48, 180),
        ("droid", 4, 3.99, -.42, -5.07, 0), ("hull", 4, -4.01, -.42, -5.08, 0), ("weapon0", 10, -1.8, -.42, -.8, 90), ("weapon1", 10, 1.8, -.9, -.8, 270), ("launcher", 7, -5.45, -.42, 3.95, 90)),
    "player_decimator": (
        ("pilot", 1, -.7, 3.37, 5.15, NORTH, (-.6, 2.87, 3.8)), ("operations", 1, .7, 3.37, 5.15, NORTH, (.6, 2.87, 3.8)), ("entrance", 1, 0, 2.87, 2.6, NORTH), ("turrets_low", 1, 0, 4.25, -7.5, NORTH, (0, 2.87, -5.4)),
        ("terminal", 1, -4.95, 2.87, -3, EAST), ("hatch", 2, 8.73, -.55, 0, EAST),
        ("reactor", 2, -7.42, -.15, -4.27, 0), ("engine", 2, 6.58, -.15, -4.27, 0), ("booster", 2, 6.58, -.15, 2.04, 180), ("capacitor", 2, -7.42, -.15, 2.04, 180), ("shield", 2, -.92, -.55, 9.2, 180),
        ("hull", 2, 2.08, -.55, 9.2, 180), ("droid", 4, .12, -1.51, 20.2, 0), ("launcher", 3, 3.72, -1.22, 19.78, 180), ("weapon0", 1, -3.24, 3.72, .45, 180), ("weapon1", 1, 2.76, 3.72, .45, 180)),
}

# kit: its device, the name of its certificate, hull
SHIPS = {"yt1300": ("yt1300_pcd", "cert_starships_yt1300"), "ykl37r": ("ykl37r_pcd", "cert_starships_ykl37r"), "decimator": ("decimator_pcd", "cert_starships_decimator")}


def main():
    def text(value):
        return "'" + value + "'"

    print("""-- Ships one can walk about in: YT-1300, YKL-37R and VT-49 Decimator (docs/SPACE.md, "Ships with rooms"). Written by tools/reference/ship_rooms_sql.py, which says where
-- its numbers are from: edit that, not this.
--
-- Needs migration 299 and the ZoneServer of the same day. Safe to run twice.
USE swganh;

CREATE TABLE IF NOT EXISTS ship_rooms (
  chassis VARCHAR(40) NOT NULL COMMENT 'ship_kits.chassis',
  number TINYINT UNSIGNED NOT NULL COMMENT 'of the cell in the client''s portal layout',
  name VARCHAR(40) NOT NULL,
  PRIMARY KEY (chassis, number)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;
DELETE FROM ship_rooms;
INSERT INTO ship_rooms (chassis, number, name) VALUES""")
    print(",\n".join("  " + ", ".join("(%s, %d, %s)" % (text(c), n, text(r)) for n, r in enumerate(rooms, 1)) for c, rooms in ROOMS.items()) + ";")
    print("""
CREATE TABLE IF NOT EXISTS ship_fixtures (
  chassis VARCHAR(40) NOT NULL,
  number TINYINT UNSIGNED NOT NULL,
  room TINYINT UNSIGNED NOT NULL,
  kind TINYINT UNSIGNED NOT NULL COMMENT '1 pilot, 2 operations, 3 ladder to the turrets, 4 terminal, 5 escape pod, 6 where one comes in, 7 chair, 9 a part of the ship',
  slot TINYINT UNSIGNED NOT NULL COMMENT 'of a part: ship_slots.slot, 111 the hull',
  model VARCHAR(128) NOT NULL,
  name_file VARCHAR(40) NOT NULL,
  name_key VARCHAR(40) NOT NULL,
  x FLOAT NOT NULL, y FLOAT NOT NULL, z FLOAT NOT NULL COMMENT 'in the ship',
  qx FLOAT NOT NULL, qy FLOAT NOT NULL, qz FLOAT NOT NULL, qw FLOAT NOT NULL,
  stand_x FLOAT NOT NULL, stand_y FLOAT NOT NULL, stand_z FLOAT NOT NULL COMMENT 'where somebody is who gets up from there',
  PRIMARY KEY (chassis, number)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;
DELETE FROM ship_fixtures;
INSERT INTO ship_fixtures (chassis, number, room, kind, slot, model, name_file, name_key, x, y, z, qx, qy, qz, qw, stand_x, stand_y, stand_z) VALUES""")
    rows = []
    for chassis, things in THINGS.items():
        for number, (what, room, x, y, z, turned, *stand) in enumerate(things, 1):
            kind, model, file, key, *slot = KINDS[what]
            if not isinstance(turned, tuple):       # degrees: which way the front looks
                turned = (0, math.sin(math.radians(turned) / 2), 0, math.cos(math.radians(turned) / 2))
            rows.append("  (%s, %d, %d, %d, %d, %s, %s, %s, %g, %g, %g, %g, %g, %g, %g, %g, %g, %g)" % (
                (text(chassis), number, room, kind, slot[0] if slot else 0, text("object/tangible/%s.iff" % model if model else ""), text(file), text(key), x, y, z) + turned + (stand[0] if stand else (x, y, z))))
    print(",\n".join(rows) + ";")
    print("""
REPLACE INTO ship_kits (kit, chassis, model, device_model, device_name, name_file, name_key, hull, radius, certificate, hyperdrive, starter, max_mass, speed_share, turn_share, gain, brake, yaw_gain, pitch_gain, roll_gain) VALUES""")
    print(",\n".join("  (%s, 'player_%s', 'object/ship/player/shared_player_%s.iff', 'object/intangible/ship/shared_%s_pcd.iff', %s, 'space_ship', 'player_%s', 3700, %d, %s, 1, 0, 5000000, 0.8, 1, 5, 5, 50, 50, 37.5)" % (
        text(kit), kit, kit, kit, text(device), kit, {"yt1300": 18, "ykl37r": 24, "decimator": 24}[kit], text(certificate)) for kit, (device, certificate) in SHIPS.items()) + ";")
    print("""-- The most that a dealer takes, as for the other ships of the last pilots' skill.
REPLACE INTO ship_blueprints (model, kit, fee) VALUES""")
    print(",\n".join("  ('object/tangible/ship/components/chassis/shared_%s_chassis_token.iff', '%s', 100000)" % (kit, kit) for kit in SHIPS) + ";")
    print("""-- The YKL-37R's blueprints could come out with a tenth of the mass: a digit was missing.
UPDATE draft_craft_item_attribute_link l INNER JOIN draft_craft_batches b ON (b.list_id = l.list_id) INNER JOIN draft_weights w ON (w.craft_batch_id = b.id)
   INNER JOIN draft_schematics d ON (d.weightsbatch_id = w.id AND d.object_string = 'object/draft_schematic/space/chassis/ykl37r.iff') INNER JOIN attributes a ON (a.id = l.item_attribute AND a.name = 'massmax')
   SET l.attribute_min = 4995000;""")


if __name__ == "__main__":
    main()
