#!/usr/bin/env python3
"""Write the ships that shipwrights draw and chassis dealers build (migration 290_ship_chassis.sql).

    python3 -I tools/reference/ship_chassis_sql.py <extracted folder> > mmoserverdb/migrations/290_ship_chassis.sql

<extracted folder> has the client's object/ship/player, for the certificates (`tools/client/tre.py extract`). How each hull turns, gains speed
and how much of its engine's speed it reaches is from the ships' pages on the game's wiki; hull and mass are those of the blueprints
(the schematics of the server's tables), here only their middle. Reconstructed: the dealers' fees but the first, how much a hull makes of
its engine's turning (1 for a Y-wing, 1.25 for the light ones as in migration 289, those between by how fast they begin to turn), how big a ship is for a
bolt, and the B-wing, whose page has no numbers.
"""

import os
import re
import sys

# kit: what its device is called (space_item_n), how strong a pilot has to be (the wiki's tiers 0 to 5), size in m, speed, gain and
# brake (m/s2), pitch, yaw and roll (degrees/s2), hull, mass
SHIPS = {
    "z95": ("z95_pcd", 0, 9, .95, 50, 50, 600, 600, 300, 1475, 12000),
    "tie_light_duty": ("tie_light_duty_pcd", 0, 7, .95, 50, 50, 600, 600, 300, 1475, 12000),
    "hutt_light_s01": ("hutt_light_pcd", 0, 7, .95, 50, 50, 600, 600, 300, 1475, 12000),
    "hutt_light_s02": ("hutt_light_s02_pcd", 0, 7, .95, 50, 50, 600, 600, 300, 1475, 12000),
    "hutt_medium_s01": ("hutt_medium_s01_pcd", 1, 12, .95, 30, 35, 300, 300, 150, 2475, 85000),
    "hutt_medium_s02": ("hutt_medium_s02_pcd", 1, 12, .95, 30, 35, 300, 300, 150, 2475, 85000),
    "ywing": ("ywing_pcd", 1, 11, .90, 25, 30, 80, 80, 40, 3000, 150000),
    "tiefighter": ("tiefighter_pcd", 1, 7, .98, 50, 50, 500, 500, 250, 1375, 20000),
    "blacksun_light_s01": ("blacksun_light_pcd", 2, 8, 1, 40, 50, 400, 400, 200, 1675, 40000),
    "blacksun_light_s02": ("blacksun_light_pcd", 2, 8, 1, 40, 50, 400, 400, 200, 1675, 40000),
    "blacksun_light_s03": ("blacksun_light_pcd", 2, 8, 1, 40, 50, 400, 400, 200, 1675, 40000),
    "blacksun_light_s04": ("blacksun_light_pcd", 2, 8, 1, 40, 50, 400, 400, 200, 1675, 40000),
    "hutt_heavy_s01": ("hutt_heavy_s01_pcd", 2, 14, .92, 35, 35, 100, 100, 50, 3000, 110000),
    "hutt_heavy_s02": ("hutt_heavy_s02_pcd", 2, 14, .92, 35, 35, 100, 100, 50, 3000, 110000),
    "ywing_longprobe": ("ywing_longprobe_pcd", 2, 11, .90, 25, 30, 100, 100, 50, 2500, 170000),
    "tie_in": ("tie_in_pcd", 2, 7, .97, 40, 60, 300, 300, 200, 1850, 40000),
    "blacksun_medium_s01": ("blacksun_medium_pcd", 3, 13, .95, 35, 35, 200, 200, 100, 1850, 95000),
    "blacksun_medium_s02": ("blacksun_medium_pcd", 3, 13, .95, 35, 35, 200, 200, 100, 1850, 95000),
    "blacksun_medium_s03": ("blacksun_medium_pcd", 3, 13, .95, 35, 35, 200, 200, 100, 1850, 95000),
    "blacksun_medium_s04": ("blacksun_medium_pcd", 3, 13, .95, 35, 35, 200, 200, 100, 1850, 95000),
    "xwing": ("test_xwing_pcd", 3, 9, .95, 25, 30, 300, 200, 150, 1850, 100000),
    "tiebomber": ("tiebomber_pcd", 3, 10, .95, 30, 30, 80, 80, 40, 3000, 190000),
    "tieinterceptor": ("tieinterceptor_pcd", 3, 8, 1, 40, 60, 300, 300, 150, 2000, 50000),
    "blacksun_heavy_s01": ("blacksun_heavy_pcd", 4, 15, .97, 40, 40, 100, 100, 50, 3100, 190000),
    "blacksun_heavy_s02": ("blacksun_heavy_pcd", 4, 15, .97, 40, 40, 100, 100, 50, 3100, 190000),
    "blacksun_heavy_s03": ("blacksun_heavy_pcd", 4, 15, .97, 40, 40, 100, 100, 50, 3100, 190000),
    "blacksun_heavy_s04": ("blacksun_heavy_pcd", 4, 15, .97, 40, 40, 100, 100, 50, 3100, 190000),
    "awing": ("awing_pcd", 4, 7, 1, 40, 60, 250, 250, 125, 1850, 65000),
    "tieadvanced": ("tieadvanced_pcd", 4, 8, 1, 40, 60, 300, 300, 150, 2000, 65000),
    "tieaggressor": ("tieaggressor_pcd", 4, 9, .95, 20, 30, 200, 150, 100, 2350, 120000),
    "bwing": ("bwing_pcd", 5, 13, .90, 35, 35, 100, 100, 50, 3500, 240000),
    "tieoppressor": ("tieoppressor_pcd", 5, 10, .90, 35, 35, 100, 100, 50, 3000, 170000),
    "hutt_turret_ship": ("hutt_turret_ship_pcd", 5, 14, .92, 35, 35, 100, 100, 50, 3500, 210000),
}
FEES = (10000, 20000, 35000, 50000, 75000, 100000)
TOKENS = {"hutt_light_s01": "hutt_light"}                   # blueprints that are called otherwise


def text(value):
    return "'" + value.replace("'", "''") + "'"


def main():
    if len(sys.argv) != 2:
        print(__doc__)
        sys.exit(1)
    print("""-- The ships that shipwrights draw and chassis dealers build (docs/SPACE.md, "Dealers"). Written by tools/reference/ship_chassis_sql.py, which says where
-- its numbers are from: edit that, not this. Without the ships with rooms (YT-1300, YKL-37R, VT-49), which nobody can walk about in yet.
--
-- Needs migration 289. Safe to run twice.
USE swganh;
""")
    kits, blueprints = [], []
    for name, (device, tier, radius, speed, gain, brake, pitch, yaw, roll, hull, mass) in SHIPS.items():
        with open(os.path.join(sys.argv[1], "object/ship/player/shared_player_%s.iff" % name), "rb") as f:
            certificate = re.search(rb"cert_starships_\w+", f.read())[0].decode()
        kits.append("(%s, %s, %s, %s, %s, 'space_ship', %s, %d, %d, %s, 1, 0, %d, %g, %g, %g, %g, %g, %g, %g)" % (
            text(name), text("player_" + name), text("object/ship/player/shared_player_%s.iff" % name), text("object/intangible/ship/shared_%s_pcd.iff" % name), text(device),
            text("player_" + name), hull, radius, text(certificate), mass, speed, round(1 + 0.25 * (yaw - 80) / 520, 2), gain, brake, yaw, pitch, roll))
        blueprints.append("(%s, %s, %d)" % (text("object/tangible/ship/components/chassis/shared_%s_chassis_token.iff" % TOKENS.get(name, name)), text(name), FEES[tier]))
    print("REPLACE INTO ship_kits (kit, chassis, model, device_model, device_name, name_file, name_key, hull, radius, certificate, hyperdrive, starter, max_mass, speed_share, turn_share, "
          "gain, brake, yaw_gain, pitch_gain, roll_gain) VALUES\n  %s;" % ",\n  ".join(kits))
    print("""
CREATE TABLE IF NOT EXISTS ship_blueprints (
  model VARCHAR(128) NOT NULL COMMENT 'item_types.object_string',
  kit VARCHAR(40) NOT NULL,
  fee INT UNSIGNED NOT NULL COMMENT 'what a dealer takes for building it',
  PRIMARY KEY (model)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;
REPLACE INTO ship_blueprints (model, kit, fee) VALUES\n  %s;""" % ",\n  ".join(blueprints))
    print("""
-- The blueprints that shipwrights make are of the family of ships' things (26); what each of them starts with stood under another one.
UPDATE IGNORE item_family_attribute_defaults d INNER JOIN item_types t ON (t.id = d.item_type_id) SET d.family_id = 26
 WHERE d.family_id = 13 AND t.object_string LIKE 'object/tangible/ship/components/chassis/%';""")
    print("""
-- A ship from a set of blueprints that is in an inventory, and the blueprints are gone: the ship's number, or 0.
DROP FUNCTION IF EXISTS sf_ShipFromBlueprint;
DELIMITER $$
CREATE FUNCTION sf_ShipFromBlueprint(owner_id BIGINT(20) UNSIGNED, thing BIGINT(20) UNSIGNED, inventory BIGINT(20) UNSIGNED, at_planet INT, at_port VARCHAR(64)) RETURNS BIGINT(20) UNSIGNED SQL SECURITY INVOKER
BEGIN
  DECLARE of_kit VARCHAR(40) DEFAULT NULL;
  DECLARE new_ship BIGINT(20) UNSIGNED DEFAULT 0;
  DECLARE new_hull, new_mass DOUBLE DEFAULT NULL;
  SELECT b.kit FROM items i INNER JOIN item_types t ON (t.id = i.item_type) INNER JOIN ship_blueprints b ON (b.model = t.object_string) WHERE i.id = thing AND i.parent_id = inventory INTO of_kit;
  IF of_kit IS NULL THEN
    RETURN 0;
  END IF;
  SELECT MAX(IF(a.name = 'hp', CAST(v.value AS DOUBLE), NULL)), MAX(IF(a.name = 'massmax', CAST(v.value AS DOUBLE), NULL)) FROM item_attributes v INNER JOIN attributes a ON (a.id = v.attribute_id)
   WHERE v.item_id = thing INTO new_hull, new_mass;
  SET new_ship = sf_ShipCreate(owner_id, of_kit, at_planet, at_port);
  IF new_ship > 0 THEN
    UPDATE ships SET max_hull = new_hull, max_mass = new_mass, hull = IFNULL(new_hull, hull) WHERE id = new_ship;
    DELETE FROM item_attributes WHERE item_id = thing;
    DELETE FROM items WHERE id = thing;
  END IF;
  RETURN new_ship;
END $$
DELIMITER ;""")


if __name__ == "__main__":
    main()
