-- The ships that shipwrights draw and chassis dealers build (docs/SPACE.md, "Dealers"). Written by tools/reference/ship_chassis_sql.py, which says where
-- its numbers are from: edit that, not this. Without the ships with rooms (YT-1300, YKL-37R, VT-49), which nobody can walk about in yet.
--
-- Needs migration 289. Safe to run twice.
USE swganh;

REPLACE INTO ship_kits (kit, chassis, model, device_model, device_name, name_file, name_key, hull, radius, certificate, hyperdrive, starter, max_mass, speed_share, turn_share, gain, brake, yaw_gain, pitch_gain, roll_gain) VALUES
  ('z95', 'player_z95', 'object/ship/player/shared_player_z95.iff', 'object/intangible/ship/shared_z95_pcd.iff', 'z95_pcd', 'space_ship', 'player_z95', 1475, 9, 'cert_starships_z95headhunter', 1, 0, 12000, 0.95, 1.25, 50, 50, 600, 600, 300),
  ('tie_light_duty', 'player_tie_light_duty', 'object/ship/player/shared_player_tie_light_duty.iff', 'object/intangible/ship/shared_tie_light_duty_pcd.iff', 'tie_light_duty_pcd', 'space_ship', 'player_tie_light_duty', 1475, 7, 'cert_starships_tiefighterlight', 1, 0, 12000, 0.95, 1.25, 50, 50, 600, 600, 300),
  ('hutt_light_s01', 'player_hutt_light_s01', 'object/ship/player/shared_player_hutt_light_s01.iff', 'object/intangible/ship/shared_hutt_light_s01_pcd.iff', 'hutt_light_pcd', 'space_ship', 'player_hutt_light_s01', 1475, 7, 'cert_starships_lighthuttfighter', 1, 0, 12000, 0.95, 1.25, 50, 50, 600, 600, 300),
  ('hutt_light_s02', 'player_hutt_light_s02', 'object/ship/player/shared_player_hutt_light_s02.iff', 'object/intangible/ship/shared_hutt_light_s02_pcd.iff', 'hutt_light_s02_pcd', 'space_ship', 'player_hutt_light_s02', 1475, 7, 'cert_starships_lighthuttfighter', 1, 0, 12000, 0.95, 1.25, 50, 50, 600, 600, 300),
  ('hutt_medium_s01', 'player_hutt_medium_s01', 'object/ship/player/shared_player_hutt_medium_s01.iff', 'object/intangible/ship/shared_hutt_medium_s01_pcd.iff', 'hutt_medium_s01_pcd', 'space_ship', 'player_hutt_medium_s01', 2475, 12, 'cert_starships_mediumhuttfighter', 1, 0, 85000, 0.95, 1.11, 30, 35, 300, 300, 150),
  ('hutt_medium_s02', 'player_hutt_medium_s02', 'object/ship/player/shared_player_hutt_medium_s02.iff', 'object/intangible/ship/shared_hutt_medium_s02_pcd.iff', 'hutt_medium_s02_pcd', 'space_ship', 'player_hutt_medium_s02', 2475, 12, 'cert_starships_mediumhuttfighter', 1, 0, 85000, 0.95, 1.11, 30, 35, 300, 300, 150),
  ('ywing', 'player_ywing', 'object/ship/player/shared_player_ywing.iff', 'object/intangible/ship/shared_ywing_pcd.iff', 'ywing_pcd', 'space_ship', 'player_ywing', 3000, 11, 'cert_starships_ywing', 1, 0, 150000, 0.9, 1, 25, 30, 80, 80, 40),
  ('tiefighter', 'player_tiefighter', 'object/ship/player/shared_player_tiefighter.iff', 'object/intangible/ship/shared_tiefighter_pcd.iff', 'tiefighter_pcd', 'space_ship', 'player_tiefighter', 1375, 7, 'cert_starships_tiefighter', 1, 0, 20000, 0.98, 1.2, 50, 50, 500, 500, 250),
  ('blacksun_light_s01', 'player_blacksun_light_s01', 'object/ship/player/shared_player_blacksun_light_s01.iff', 'object/intangible/ship/shared_blacksun_light_s01_pcd.iff', 'blacksun_light_pcd', 'space_ship', 'player_blacksun_light_s01', 1675, 8, 'cert_starships_lightblacksunfighter', 1, 0, 40000, 1, 1.15, 40, 50, 400, 400, 200),
  ('blacksun_light_s02', 'player_blacksun_light_s02', 'object/ship/player/shared_player_blacksun_light_s02.iff', 'object/intangible/ship/shared_blacksun_light_s02_pcd.iff', 'blacksun_light_pcd', 'space_ship', 'player_blacksun_light_s02', 1675, 8, 'cert_starships_lightblacksunfighter', 1, 0, 40000, 1, 1.15, 40, 50, 400, 400, 200),
  ('blacksun_light_s03', 'player_blacksun_light_s03', 'object/ship/player/shared_player_blacksun_light_s03.iff', 'object/intangible/ship/shared_blacksun_light_s03_pcd.iff', 'blacksun_light_pcd', 'space_ship', 'player_blacksun_light_s03', 1675, 8, 'cert_starships_lightblacksunfighter', 1, 0, 40000, 1, 1.15, 40, 50, 400, 400, 200),
  ('blacksun_light_s04', 'player_blacksun_light_s04', 'object/ship/player/shared_player_blacksun_light_s04.iff', 'object/intangible/ship/shared_blacksun_light_s04_pcd.iff', 'blacksun_light_pcd', 'space_ship', 'player_blacksun_light_s04', 1675, 8, 'cert_starships_lightblacksunfighter', 1, 0, 40000, 1, 1.15, 40, 50, 400, 400, 200),
  ('hutt_heavy_s01', 'player_hutt_heavy_s01', 'object/ship/player/shared_player_hutt_heavy_s01.iff', 'object/intangible/ship/shared_hutt_heavy_s01_pcd.iff', 'hutt_heavy_s01_pcd', 'space_ship', 'player_hutt_heavy_s01', 3000, 14, 'cert_starships_heavyhuttfighter', 1, 0, 110000, 0.92, 1.01, 35, 35, 100, 100, 50),
  ('hutt_heavy_s02', 'player_hutt_heavy_s02', 'object/ship/player/shared_player_hutt_heavy_s02.iff', 'object/intangible/ship/shared_hutt_heavy_s02_pcd.iff', 'hutt_heavy_s02_pcd', 'space_ship', 'player_hutt_heavy_s02', 3000, 14, 'cert_starships_heavyhuttfighter', 1, 0, 110000, 0.92, 1.01, 35, 35, 100, 100, 50),
  ('ywing_longprobe', 'player_ywing_longprobe', 'object/ship/player/shared_player_ywing_longprobe.iff', 'object/intangible/ship/shared_ywing_longprobe_pcd.iff', 'ywing_longprobe_pcd', 'space_ship', 'player_ywing_longprobe', 2500, 11, 'cert_starships_ywinglongprobe', 1, 0, 170000, 0.9, 1.01, 25, 30, 100, 100, 50),
  ('tie_in', 'player_tie_in', 'object/ship/player/shared_player_tie_in.iff', 'object/intangible/ship/shared_tie_in_pcd.iff', 'tie_in_pcd', 'space_ship', 'player_tie_in', 1850, 7, 'cert_starships_tiefighterin', 1, 0, 40000, 0.97, 1.11, 40, 60, 300, 300, 200),
  ('blacksun_medium_s01', 'player_blacksun_medium_s01', 'object/ship/player/shared_player_blacksun_medium_s01.iff', 'object/intangible/ship/shared_blacksun_medium_s01_pcd.iff', 'blacksun_medium_pcd', 'space_ship', 'player_blacksun_medium_s01', 1850, 13, 'cert_starships_mediumblacksunfighter', 1, 0, 95000, 0.95, 1.06, 35, 35, 200, 200, 100),
  ('blacksun_medium_s02', 'player_blacksun_medium_s02', 'object/ship/player/shared_player_blacksun_medium_s02.iff', 'object/intangible/ship/shared_blacksun_medium_s02_pcd.iff', 'blacksun_medium_pcd', 'space_ship', 'player_blacksun_medium_s02', 1850, 13, 'cert_starships_mediumblacksunfighter', 1, 0, 95000, 0.95, 1.06, 35, 35, 200, 200, 100),
  ('blacksun_medium_s03', 'player_blacksun_medium_s03', 'object/ship/player/shared_player_blacksun_medium_s03.iff', 'object/intangible/ship/shared_blacksun_medium_s03_pcd.iff', 'blacksun_medium_pcd', 'space_ship', 'player_blacksun_medium_s03', 1850, 13, 'cert_starships_mediumblacksunfighter', 1, 0, 95000, 0.95, 1.06, 35, 35, 200, 200, 100),
  ('blacksun_medium_s04', 'player_blacksun_medium_s04', 'object/ship/player/shared_player_blacksun_medium_s04.iff', 'object/intangible/ship/shared_blacksun_medium_s04_pcd.iff', 'blacksun_medium_pcd', 'space_ship', 'player_blacksun_medium_s04', 1850, 13, 'cert_starships_mediumblacksunfighter', 1, 0, 95000, 0.95, 1.06, 35, 35, 200, 200, 100),
  ('xwing', 'player_xwing', 'object/ship/player/shared_player_xwing.iff', 'object/intangible/ship/shared_xwing_pcd.iff', 'test_xwing_pcd', 'space_ship', 'player_xwing', 1850, 9, 'cert_starships_xwing', 1, 0, 100000, 0.95, 1.06, 25, 30, 200, 300, 150),
  ('tiebomber', 'player_tiebomber', 'object/ship/player/shared_player_tiebomber.iff', 'object/intangible/ship/shared_tiebomber_pcd.iff', 'tiebomber_pcd', 'space_ship', 'player_tiebomber', 3000, 10, 'cert_starships_tiebomber', 1, 0, 190000, 0.95, 1, 30, 30, 80, 80, 40),
  ('tieinterceptor', 'player_tieinterceptor', 'object/ship/player/shared_player_tieinterceptor.iff', 'object/intangible/ship/shared_tieinterceptor_pcd.iff', 'tieinterceptor_pcd', 'space_ship', 'player_tieinterceptor', 2000, 8, 'cert_starships_tieinterceptor', 1, 0, 50000, 1, 1.11, 40, 60, 300, 300, 150),
  ('blacksun_heavy_s01', 'player_blacksun_heavy_s01', 'object/ship/player/shared_player_blacksun_heavy_s01.iff', 'object/intangible/ship/shared_blacksun_heavy_s01_pcd.iff', 'blacksun_heavy_pcd', 'space_ship', 'player_blacksun_heavy_s01', 3100, 15, 'cert_starships_heavyblacksunfighter', 1, 0, 190000, 0.97, 1.01, 40, 40, 100, 100, 50),
  ('blacksun_heavy_s02', 'player_blacksun_heavy_s02', 'object/ship/player/shared_player_blacksun_heavy_s02.iff', 'object/intangible/ship/shared_blacksun_heavy_s02_pcd.iff', 'blacksun_heavy_pcd', 'space_ship', 'player_blacksun_heavy_s02', 3100, 15, 'cert_starships_heavyblacksunfighter', 1, 0, 190000, 0.97, 1.01, 40, 40, 100, 100, 50),
  ('blacksun_heavy_s03', 'player_blacksun_heavy_s03', 'object/ship/player/shared_player_blacksun_heavy_s03.iff', 'object/intangible/ship/shared_blacksun_heavy_s03_pcd.iff', 'blacksun_heavy_pcd', 'space_ship', 'player_blacksun_heavy_s03', 3100, 15, 'cert_starships_heavyblacksunfighter', 1, 0, 190000, 0.97, 1.01, 40, 40, 100, 100, 50),
  ('blacksun_heavy_s04', 'player_blacksun_heavy_s04', 'object/ship/player/shared_player_blacksun_heavy_s04.iff', 'object/intangible/ship/shared_blacksun_heavy_s04_pcd.iff', 'blacksun_heavy_pcd', 'space_ship', 'player_blacksun_heavy_s04', 3100, 15, 'cert_starships_heavyblacksunfighter', 1, 0, 190000, 0.97, 1.01, 40, 40, 100, 100, 50),
  ('awing', 'player_awing', 'object/ship/player/shared_player_awing.iff', 'object/intangible/ship/shared_awing_pcd.iff', 'awing_pcd', 'space_ship', 'player_awing', 1850, 7, 'cert_starships_awing', 1, 0, 65000, 1, 1.08, 40, 60, 250, 250, 125),
  ('tieadvanced', 'player_tieadvanced', 'object/ship/player/shared_player_tieadvanced.iff', 'object/intangible/ship/shared_tieadvanced_pcd.iff', 'tieadvanced_pcd', 'space_ship', 'player_tieadvanced', 2000, 8, 'cert_starships_tieadvanced', 1, 0, 65000, 1, 1.11, 40, 60, 300, 300, 150),
  ('tieaggressor', 'player_tieaggressor', 'object/ship/player/shared_player_tieaggressor.iff', 'object/intangible/ship/shared_tieaggressor_pcd.iff', 'tieaggressor_pcd', 'space_ship', 'player_tieaggressor', 2350, 9, 'cert_starships_tieadvanced', 1, 0, 120000, 0.95, 1.03, 20, 30, 150, 200, 100),
  ('bwing', 'player_bwing', 'object/ship/player/shared_player_bwing.iff', 'object/intangible/ship/shared_bwing_pcd.iff', 'bwing_pcd', 'space_ship', 'player_bwing', 3500, 13, 'cert_starships_bwing', 1, 0, 240000, 0.9, 1.01, 35, 35, 100, 100, 50),
  ('tieoppressor', 'player_tieoppressor', 'object/ship/player/shared_player_tieoppressor.iff', 'object/intangible/ship/shared_tieoppressor_pcd.iff', 'tieoppressor_pcd', 'space_ship', 'player_tieoppressor', 3000, 10, 'cert_starships_tieoppressor', 1, 0, 170000, 0.9, 1.01, 35, 35, 100, 100, 50),
  ('hutt_turret_ship', 'player_hutt_turret_ship', 'object/ship/player/shared_player_hutt_turret_ship.iff', 'object/intangible/ship/shared_hutt_turret_ship_pcd.iff', 'hutt_turret_ship_pcd', 'space_ship', 'player_hutt_turret_ship', 3500, 14, 'cert_starships_hutt_turret_ship', 1, 0, 210000, 0.92, 1.01, 35, 35, 100, 100, 50);

CREATE TABLE IF NOT EXISTS ship_blueprints (
  model VARCHAR(128) NOT NULL COMMENT 'item_types.object_string',
  kit VARCHAR(40) NOT NULL,
  fee INT UNSIGNED NOT NULL COMMENT 'what a dealer takes for building it',
  PRIMARY KEY (model)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;
REPLACE INTO ship_blueprints (model, kit, fee) VALUES
  ('object/tangible/ship/components/chassis/shared_z95_chassis_token.iff', 'z95', 10000),
  ('object/tangible/ship/components/chassis/shared_tie_light_duty_chassis_token.iff', 'tie_light_duty', 10000),
  ('object/tangible/ship/components/chassis/shared_hutt_light_chassis_token.iff', 'hutt_light_s01', 10000),
  ('object/tangible/ship/components/chassis/shared_hutt_light_s02_chassis_token.iff', 'hutt_light_s02', 10000),
  ('object/tangible/ship/components/chassis/shared_hutt_medium_s01_chassis_token.iff', 'hutt_medium_s01', 20000),
  ('object/tangible/ship/components/chassis/shared_hutt_medium_s02_chassis_token.iff', 'hutt_medium_s02', 20000),
  ('object/tangible/ship/components/chassis/shared_ywing_chassis_token.iff', 'ywing', 20000),
  ('object/tangible/ship/components/chassis/shared_tiefighter_chassis_token.iff', 'tiefighter', 20000),
  ('object/tangible/ship/components/chassis/shared_blacksun_light_s01_chassis_token.iff', 'blacksun_light_s01', 35000),
  ('object/tangible/ship/components/chassis/shared_blacksun_light_s02_chassis_token.iff', 'blacksun_light_s02', 35000),
  ('object/tangible/ship/components/chassis/shared_blacksun_light_s03_chassis_token.iff', 'blacksun_light_s03', 35000),
  ('object/tangible/ship/components/chassis/shared_blacksun_light_s04_chassis_token.iff', 'blacksun_light_s04', 35000),
  ('object/tangible/ship/components/chassis/shared_hutt_heavy_s01_chassis_token.iff', 'hutt_heavy_s01', 35000),
  ('object/tangible/ship/components/chassis/shared_hutt_heavy_s02_chassis_token.iff', 'hutt_heavy_s02', 35000),
  ('object/tangible/ship/components/chassis/shared_ywing_longprobe_chassis_token.iff', 'ywing_longprobe', 35000),
  ('object/tangible/ship/components/chassis/shared_tie_in_chassis_token.iff', 'tie_in', 35000),
  ('object/tangible/ship/components/chassis/shared_blacksun_medium_s01_chassis_token.iff', 'blacksun_medium_s01', 50000),
  ('object/tangible/ship/components/chassis/shared_blacksun_medium_s02_chassis_token.iff', 'blacksun_medium_s02', 50000),
  ('object/tangible/ship/components/chassis/shared_blacksun_medium_s03_chassis_token.iff', 'blacksun_medium_s03', 50000),
  ('object/tangible/ship/components/chassis/shared_blacksun_medium_s04_chassis_token.iff', 'blacksun_medium_s04', 50000),
  ('object/tangible/ship/components/chassis/shared_xwing_chassis_token.iff', 'xwing', 50000),
  ('object/tangible/ship/components/chassis/shared_tiebomber_chassis_token.iff', 'tiebomber', 50000),
  ('object/tangible/ship/components/chassis/shared_tieinterceptor_chassis_token.iff', 'tieinterceptor', 50000),
  ('object/tangible/ship/components/chassis/shared_blacksun_heavy_s01_chassis_token.iff', 'blacksun_heavy_s01', 75000),
  ('object/tangible/ship/components/chassis/shared_blacksun_heavy_s02_chassis_token.iff', 'blacksun_heavy_s02', 75000),
  ('object/tangible/ship/components/chassis/shared_blacksun_heavy_s03_chassis_token.iff', 'blacksun_heavy_s03', 75000),
  ('object/tangible/ship/components/chassis/shared_blacksun_heavy_s04_chassis_token.iff', 'blacksun_heavy_s04', 75000),
  ('object/tangible/ship/components/chassis/shared_awing_chassis_token.iff', 'awing', 75000),
  ('object/tangible/ship/components/chassis/shared_tieadvanced_chassis_token.iff', 'tieadvanced', 75000),
  ('object/tangible/ship/components/chassis/shared_tieaggressor_chassis_token.iff', 'tieaggressor', 75000),
  ('object/tangible/ship/components/chassis/shared_bwing_chassis_token.iff', 'bwing', 100000),
  ('object/tangible/ship/components/chassis/shared_tieoppressor_chassis_token.iff', 'tieoppressor', 100000),
  ('object/tangible/ship/components/chassis/shared_hutt_turret_ship_chassis_token.iff', 'hutt_turret_ship', 100000);

-- The blueprints that shipwrights make are of the family of ships' things (26); what each of them starts with stood under another one.
UPDATE IGNORE item_family_attribute_defaults d INNER JOIN item_types t ON (t.id = d.item_type_id) SET d.family_id = 26
 WHERE d.family_id = 13 AND t.object_string LIKE 'object/tangible/ship/components/chassis/%';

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
DELIMITER ;
