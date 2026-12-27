-- Players' droids (docs/DROIDS.md): the models, and one row for every droid that somebody has in a datapad. sf_DroidCreate makes one
-- from a deed.
--
-- Run it together with the new ZoneServer. An older one doesn't notice; a new one without the tables says so in its log and nobody
-- can use a deed. Safe to run twice.
USE swganh;

CREATE TABLE IF NOT EXISTS droid_types (
  deed INT(11) UNSIGNED NOT NULL PRIMARY KEY COMMENT 'item_types',
  device VARCHAR(64) NOT NULL COMMENT 'object/intangible/pet/shared_ ... .iff',
  body VARCHAR(64) NOT NULL COMMENT 'object/creature/npc/droid/crafted/shared_ ... .iff',
  name VARCHAR(64) NOT NULL COMMENT 'droid_name.stf',
  combat TINYINT(3) UNSIGNED NOT NULL COMMENT '0 never fights, 1 fights as it is, 2 astromech, 3 LE repair droid',
  least_pool INT(10) UNSIGNED NOT NULL COMMENT 'health, action and mind at capability level 0',
  most_pool INT(10) UNSIGNED NOT NULL COMMENT 'at level 100',
  advanced TINYINT(1) UNSIGNED NOT NULL,
  talks TINYINT(1) UNSIGNED NOT NULL COMMENT 'can have a personality, and then no name',
  ranged TINYINT(1) UNSIGNED NOT NULL COMMENT 'can attack from afar',
  recharges TINYINT(1) UNSIGNED NOT NULL COMMENT 'a power droid',
  bomb_bonus TINYINT(3) UNSIGNED NOT NULL COMMENT 'for each detonation module',
  frame TINYINT(3) UNSIGNED DEFAULT NULL COMMENT 'its own colour, NULL: has none',
  trim_color TINYINT(3) UNSIGNED DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

-- Templates and colours: the client's. Pools: "Droid Models" on the swganh wiki.
INSERT IGNORE INTO droid_types (deed, device, body, name, combat, least_pool, most_pool, advanced, talks, ranged, recharges, bomb_bonus, frame, trim_color) VALUES
  (1634, '3po_protocol_droid_crafted', '3po_droid', 'po_crafted', 0, 45, 55, 0, 1, 0, 0, 0, NULL, NULL),
  (1633, '3po_protocol_droid_crafted', '3po_droid_advanced', 'po_crafted_advanced', 0, 45, 55, 1, 1, 0, 0, 0, NULL, NULL),
  (1636, 'cll8_binary_load_lifter', 'cll_8_binary_load_lifter', 'cll_8_binary_load_lifter_crafted', 0, 1200, 1400, 0, 0, 0, 0, 0, 33, NULL),
  (1635, 'cll8_binary_load_lifter', 'cll_8_binary_load_lifter_advanced', 'cll_8_binary_load_lifter_crafted_advanced', 0, 1200, 1400, 1, 0, 0, 0, 0, 33, NULL),
  (1638, 'dz70_fugitive_tracker_droid', 'dz_70_fugitive_tracker_droid', 'dz_70_fugitive_tracker_crafted', 1, 800, 3200, 0, 0, 1, 0, 0, 5, NULL),
  (1637, 'dz70_fugitive_tracker_droid', 'dz_70_fugitive_tracker_droid_advanced', 'dz_70_fugitive_tracker_crafted_advanced', 1, 800, 3200, 1, 0, 1, 0, 0, 5, NULL),
  (1640, 'le_repair_droid', 'le_repair_droid', 'le_repair_droid_crafted', 3, 1500, 6000, 0, 1, 0, 0, 0, 28, NULL),
  (1639, 'le_repair_droid', 'le_repair_droid_advanced', 'le_repair_droid_crafted_advanced', 3, 1500, 6000, 1, 1, 0, 0, 0, 28, NULL),
  (1642, 'mouse_droid_crafted', 'mse_6_droid', 'mse_6_crafted', 0, 45, 55, 0, 0, 0, 0, 10, 5, 5),
  (1641, 'mouse_droid_crafted', 'mse_6_droid_advanced', 'mse_6_crafted_advanced', 0, 45, 55, 1, 0, 0, 0, 10, 5, 5),
  (1644, 'eg6_power_droid_crafted', 'eg_6_power_droid', 'eg_6_power_droid_crafted', 0, 45, 55, 0, 0, 0, 1, 0, 5, 22),
  (1643, 'eg6_power_droid_crafted', 'eg_6_power_droid_advanced', 'eg_6_power_droid_crafted_advanced', 0, 45, 55, 1, 0, 0, 1, 0, 5, 22),
  (1646, 'probot', 'imperial_probot', 'imperial_probot_crafted', 1, 800, 3200, 0, 0, 1, 0, 0, 1, NULL),
  (1645, 'probot', 'imperial_probot_advanced', 'imperial_probot_crafted_advanced', 1, 800, 3200, 1, 0, 1, 0, 0, 1, NULL),
  (1648, 'r2_crafted', 'r2_droid', 'r2_crafted', 2, 1125, 4500, 0, 0, 1, 0, 0, 0, 22),
  (1647, 'r2_crafted', 'r2_droid_advanced', 'r2_crafted_advanced', 2, 1125, 4500, 1, 0, 1, 0, 0, 0, 22),
  (1650, 'r3_crafted', 'r3_droid', 'r3_crafted', 2, 1125, 4500, 0, 0, 1, 0, 0, 0, 22),
  (1649, 'r3_crafted', 'r3_droid_advanced', 'r3_crafted_advanced', 2, 1125, 4500, 1, 0, 1, 0, 0, 0, 22),
  (1652, 'r4_crafted', 'r4_droid', 'r4_crafted', 2, 1125, 4500, 0, 0, 1, 0, 0, 0, 22),
  (1651, 'r4_crafted', 'r4_droid_advanced', 'r4_crafted_advanced', 2, 1125, 4500, 1, 0, 1, 0, 0, 0, 22),
  (1654, 'r5_crafted', 'r5_droid', 'r5_crafted', 2, 1125, 4500, 0, 0, 1, 0, 0, 0, 22),
  (1653, 'r5_crafted', 'r5_droid_advanced', 'r5_crafted_advanced', 2, 1125, 4500, 1, 0, 1, 0, 0, 0, 22),
  (1656, '21b_surgical_droid', '2_1b_surgical_droid', 'b_surgical_droid_crafted', 0, 45, 55, 0, 1, 0, 0, 0, 0, 0),
  (1655, '21b_surgical_droid', '2_1b_surgical_droid_advanced', 'b_surgical_droid_crafted_advanced', 0, 45, 55, 1, 1, 0, 0, 0, 0, 0),
  (1658, 'wed_treadwell', 'wed_treadwell_droid', 'wed_treadwell_crafted', 0, 45, 55, 0, 0, 0, 0, 0, 1, NULL),
  (1657, 'wed_treadwell', 'wed_treadwell_droid_advanced', 'wed_treadwell_crafted_advanced', 0, 45, 55, 1, 0, 0, 0, 0, 1, NULL);

-- The zone gives the control device 4398046511104 + 8 * nr as its number, what is called the next one. What lies in its item storage is
-- in a thing of its own (item_types 7301 to 7306), its data in another one (7311 to 7316), both with the device as their parent.
CREATE TABLE IF NOT EXISTS droids (
  nr BIGINT(20) UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
  parent BIGINT(20) UNSIGNED NOT NULL COMMENT 'the datapad',
  type INT(11) UNSIGNED NOT NULL COMMENT 'droid_types',
  parts TEXT NOT NULL COMMENT 'what is built in: the lines of its deed, name=value with ; between them',
  name VARCHAR(40) NOT NULL DEFAULT '' COMMENT 'that it was taught',
  words TEXT DEFAULT NULL COMMENT 'number=word, one a line (obj_attr_n, pet_command_0 ...); NULL: those of a new droid',
  taught VARCHAR(160) NOT NULL DEFAULT '' COMMENT 'the last four words, one a line',
  health INT(11) NOT NULL DEFAULT -1 COMMENT '-1: all of it',
  action INT(11) NOT NULL DEFAULT -1,
  mind INT(11) NOT NULL DEFAULT -1,
  health_wounds INT(10) UNSIGNED NOT NULL DEFAULT 0,
  action_wounds INT(10) UNSIGNED NOT NULL DEFAULT 0,
  mind_wounds INT(10) UNSIGNED NOT NULL DEFAULT 0,
  vitality INT(11) NOT NULL DEFAULT 100,
  most_vitality INT(11) NOT NULL DEFAULT 100,
  power FLOAT NOT NULL DEFAULT 100,
  frame TINYINT(3) UNSIGNED DEFAULT NULL,
  trim_color TINYINT(3) UNSIGNED DEFAULT NULL,
  color_calls INT(11) NOT NULL DEFAULT 2000 COMMENT 'so often its colours last',
  switches INT(10) UNSIGNED NOT NULL DEFAULT 0 COMMENT 'what is on or done (src/ZoneServer/DroidData.h)',
  harvest TINYINT(3) UNSIGNED NOT NULL DEFAULT 0 COMMENT '0 any, 1 meat, 2 hide, 3 bone',
  stimpacks VARCHAR(255) NOT NULL DEFAULT '' COMMENT 'power:uses with ; between them',
  trap_type INT(11) UNSIGNED NOT NULL DEFAULT 0 COMMENT 'item_types',
  traps INT(10) UNSIGNED NOT NULL DEFAULT 0,
  barks VARCHAR(400) NOT NULL DEFAULT '',
  waypoint VARCHAR(400) NOT NULL DEFAULT '' COMMENT 'planet x y z name',
  effects VARCHAR(255) NOT NULL DEFAULT '' COMMENT 'number:seconds of the ten slots',
  tracks VARCHAR(255) NOT NULL DEFAULT '' COMMENT 'performance:instrument',
  structures VARCHAR(255) NOT NULL DEFAULT '' COMMENT 'those it looks after',
  away_until BIGINT(20) UNSIGNED NOT NULL DEFAULT 0 COMMENT 'on a maintenance run, in seconds since 1970',
  KEY parent (parent),
  CONSTRAINT fk_droids_type FOREIGN KEY (type) REFERENCES droid_types (deed)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

-- What the client has for them, with the room its templates give (containerVolumeLimit).
INSERT IGNORE INTO item_types (id, object_string, stf_name, stf_file, stf_detail_name, stf_detail_file, equipSlots, container) VALUES
  (7301, 'object/tangible/inventory/shared_creature_inventory_1.iff', 'inventory', 'item_n', 'inventory', 'item_d', '0', 1),
  (7302, 'object/tangible/inventory/shared_creature_inventory_2.iff', 'inventory', 'item_n', 'inventory', 'item_d', '0', 2),
  (7303, 'object/tangible/inventory/shared_creature_inventory_3.iff', 'inventory', 'item_n', 'inventory', 'item_d', '0', 4),
  (7304, 'object/tangible/inventory/shared_creature_inventory_4.iff', 'inventory', 'item_n', 'inventory', 'item_d', '0', 6),
  (7305, 'object/tangible/inventory/shared_creature_inventory_5.iff', 'inventory', 'item_n', 'inventory', 'item_d', '0', 8),
  (7306, 'object/tangible/inventory/shared_creature_inventory_6.iff', 'inventory', 'item_n', 'inventory', 'item_d', '0', 10),
  (7311, 'object/tangible/datapad/shared_droid_datapad_1.iff', 'datapad', 'item_n', 'datapad', 'item_d', '0', 20),
  (7312, 'object/tangible/datapad/shared_droid_datapad_2.iff', 'datapad', 'item_n', 'datapad', 'item_d', '0', 40),
  (7313, 'object/tangible/datapad/shared_droid_datapad_3.iff', 'datapad', 'item_n', 'datapad', 'item_d', '0', 70),
  (7314, 'object/tangible/datapad/shared_droid_datapad_4.iff', 'datapad', 'item_n', 'datapad', 'item_d', '0', 110),
  (7315, 'object/tangible/datapad/shared_droid_datapad_5.iff', 'datapad', 'item_n', 'datapad', 'item_d', '0', 125),
  (7316, 'object/tangible/datapad/shared_droid_datapad_6.iff', 'datapad', 'item_n', 'datapad', 'item_d', '0', 150);

-- Their commands, by the client's command table: about as free as /tellpet, which is there.
DROP TEMPORARY TABLE IF EXISTS tmp_droid_commands;
CREATE TEMPORARY TABLE tmp_droid_commands AS SELECT * FROM command_table WHERE commandname = 'tellpet';
INSERT INTO tmp_droid_commands SELECT * FROM command_table WHERE commandname = 'tellpet';
INSERT INTO tmp_droid_commands SELECT * FROM command_table WHERE commandname = 'tellpet';
INSERT INTO tmp_droid_commands SELECT * FROM command_table WHERE commandname = 'tellpet';
INSERT INTO tmp_droid_commands SELECT * FROM command_table WHERE commandname = 'tellpet';
SET @n = 0;
UPDATE tmp_droid_commands SET id = 2600 + (@n := @n + 1);
UPDATE tmp_droid_commands SET commandname = ELT(id - 2600, 'detonatedroid', 'requeststimpack', 'healdroiddamage', 'healdroidwound', 'customizedroid');
INSERT IGNORE INTO command_table SELECT * FROM tmp_droid_commands WHERE commandname NOT IN (SELECT commandname FROM (SELECT commandname FROM command_table) there);
DROP TEMPORARY TABLE tmp_droid_commands;

INSERT INTO attributes (name, internal, attribute_internal_description)
  SELECT n.name, 0, '' FROM (SELECT 'examine_repair_energy' name UNION SELECT 'examine_repair_power') n WHERE n.name NOT IN (SELECT name FROM (SELECT name FROM attributes) there);
