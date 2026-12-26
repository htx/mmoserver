-- Things that only members of a side may put on (docs/FACTIONS.md, "What only members may wear"), written by
-- tools/reference/faction_parks_sql.py: edit that, not this. A zone reads them when it starts.
-- Safe to run twice; without it everybody may wear everything.
USE swganh;

CREATE TABLE IF NOT EXISTS wear_rules (
  item_type INT(10) UNSIGNED NOT NULL PRIMARY KEY COMMENT 'item_types',
  side ENUM('rebel', 'imperial') NOT NULL,
  status ENUM('combatant', 'special_forces') NOT NULL COMMENT 'combatant: Special Forces too',
  stays_on TINYINT(1) UNSIGNED NOT NULL DEFAULT 0 COMMENT '0: comes off when the status is over; 1: only can''t be put on again',
  source VARCHAR(128) NOT NULL DEFAULT ''
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

INSERT IGNORE INTO wear_rules (item_type, side, status, stays_on, source) VALUES
  (525, 'rebel', 'combatant', 0, 'Publish 14 (9 March 2005): coverts can wear armor'),
  (531, 'imperial', 'combatant', 0, 'Publish 14 (9 March 2005): coverts can wear armor'),
  (532, 'rebel', 'combatant', 0, 'Publish 14 (9 March 2005): coverts can wear armor'),
  (632, 'imperial', 'special_forces', 0, 'the client: a declared member; a player''s report of 2004'),
  (658, 'imperial', 'combatant', 0, 'Publish 14 (9 March 2005): coverts can wear armor'),
  (691, 'imperial', 'special_forces', 0, 'the client: a declared member; a player''s report of 2004'),
  (714, 'imperial', 'combatant', 0, 'Publish 14 (9 March 2005): coverts can wear armor'),
  (717, 'imperial', 'combatant', 0, 'Publish 14 (9 March 2005): coverts can wear armor'),
  (774, 'rebel', 'combatant', 1, 'swganh wiki: Combatant or Special Forces; Publish 12: backpacks stay on'),
  (786, 'imperial', 'special_forces', 0, '2004 guide p. 167: uniforms only while Special Forces'),
  (795, 'rebel', 'combatant', 0, 'Publish 14 (9 March 2005): coverts can wear armor'),
  (829, 'imperial', 'combatant', 0, 'Publish 14 (9 March 2005): coverts can wear armor'),
  (853, 'imperial', 'combatant', 0, 'Publish 14 (9 March 2005): coverts can wear armor'),
  (963, 'imperial', 'combatant', 0, 'Publish 14 (9 March 2005): coverts can wear armor'),
  (969, 'rebel', 'combatant', 0, 'Publish 14 (9 March 2005): coverts can wear armor'),
  (988, 'rebel', 'special_forces', 0, 'the client: a declared member; a player''s report of 2004'),
  (995, 'rebel', 'combatant', 0, 'Publish 14 (9 March 2005): coverts can wear armor'),
  (1032, 'imperial', 'special_forces', 0, 'the client: a declared member; a player''s report of 2004'),
  (1046, 'imperial', 'special_forces', 0, 'the client: a declared member; a player''s report of 2004'),
  (1062, 'imperial', 'special_forces', 0, 'the client: a declared member; a player''s report of 2004'),
  (1117, 'imperial', 'combatant', 0, 'Publish 14 (9 March 2005): coverts can wear armor'),
  (1148, 'rebel', 'combatant', 0, 'Publish 14 (9 March 2005): coverts can wear armor'),
  (1228, 'imperial', 'combatant', 0, 'Publish 14 (9 March 2005): coverts can wear armor'),
  (1266, 'imperial', 'combatant', 0, 'Publish 14 (9 March 2005): coverts can wear armor'),
  (1273, 'rebel', 'combatant', 0, 'Publish 14 (9 March 2005): coverts can wear armor');

