-- Loot by strength (KNOWN_ISSUES #160, docs/LOOT.md): credits and chances go by the level of the dead one, rules can ask for a
-- social group. Reconstructed, as every row's `source` says; a server tunes them here, and loot_odds shows what comes out.
--
-- Run it together with the new ZoneServer: an older one knows no groups, and would let every humanoid drop what is meant for
-- one group. A new one without this drops as before. Safe to run twice.
USE swganh;

ALTER TABLE loot_rules
  MODIFY npc_match VARCHAR(64) NOT NULL COMMENT 'humanoid, or a LIKE pattern on the name key',
  ADD COLUMN IF NOT EXISTS social_group VARCHAR(64) NOT NULL DEFAULT '' COMMENT 'creature_social_group, in any case; empty: all',
  ADD COLUMN IF NOT EXISTS level_from INT(11) UNSIGNED NOT NULL DEFAULT 0 COMMENT 'loot levels, both ends included',
  ADD COLUMN IF NOT EXISTS level_to INT(11) UNSIGNED NOT NULL DEFAULT 65535,
  ADD COLUMN IF NOT EXISTS source VARCHAR(255) NOT NULL DEFAULT '';

CREATE TABLE IF NOT EXISTS loot_settings (
  name VARCHAR(32) NOT NULL,
  value DOUBLE NOT NULL,
  source VARCHAR(255) NOT NULL,
  PRIMARY KEY (name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;

INSERT IGNORE INTO loot_settings (name, value, source) VALUES
  ('credits_factor', 1, 'all credits times this; 0.5: half as many'),
  ('items_factor', 1, 'all chances of a first thing times this'),
  ('credits_low_level', 30, 'up to this level the mean is the level times credits_low; reconstructed'),
  ('credits_low', 5, 'reconstructed from 22 and 41 at level 5, 53 at 17, 100-140 from a stormtrooper (chat logs on the swganh wiki, players'' posts of 2003)'),
  ('credits_high_level', 80, 'from this level on the mean is the level times credits_high, between the two it rises evenly; reconstructed'),
  ('credits_high', 10, 'reconstructed from 900 at 81, about 1000 at 76-107, 500-3800 at 278 (as credits_low)'),
  ('credits_least', 0.4, 'the least on a body, times the mean; reconstructed from the same'),
  ('credits_most', 1.7, 'the most on a body, times the mean; reconstructed from the same'),
  ('players_share', 50, 'percent of the damage that players must have done, or there is no loot; our own choice'),
  ('sharing_range', 200, 'metres: how near a member of the group must be for a share of the credits; our own choice, as for a mission''s pay (swganh wiki, Grouping)');

-- What every humanoid may have.
CREATE TABLE IF NOT EXISTS loot_bands (
  level_from INT(11) UNSIGNED NOT NULL COMMENT 'loot level; up to the next row''s',
  chance DOUBLE NOT NULL COMMENT 'percent: anything at all',
  second_item DOUBLE NOT NULL COMMENT 'percent: one thing more, if there is one',
  junk INT(11) UNSIGNED NOT NULL COMMENT 'the five pools of loot_pool_items, by weight',
  kit_parts INT(11) UNSIGNED NOT NULL,
  arms INT(11) UNSIGNED NOT NULL,
  finery INT(11) UNSIGNED NOT NULL,
  armor INT(11) UNSIGNED NOT NULL,
  source VARCHAR(255) NOT NULL,
  PRIMARY KEY (level_from)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;

INSERT IGNORE INTO loot_bands (level_from, chance, second_item, junk, kit_parts, arms, finery, armor, source) VALUES
  (1,   20, 10, 45, 25, 12, 14,  4, 'chance: a player''s count, 1 in 5-6 kills (official forums, 21 March 2005); the rest our own choice'),
  (10,  22, 10, 42, 25, 14, 14,  5, 'our own choice: high ones have more useful things, less junk (developers'' chat, 16 November 2004)'),
  (20,  25, 10, 35, 25, 18, 14,  8, 'as 10'),
  (40,  30, 10, 26, 20, 24, 16, 14, 'as 10'),
  (70,  35, 10, 18, 18, 28, 18, 18, 'as 10'),
  (120, 45, 10, 10, 10, 35, 20, 25, 'as 10; no humanoid is that strong yet');

-- It takes the place of these. Whoever adds one of his own gives it a source, and it stays.
DELETE FROM loot_rules WHERE npc_match = 'humanoid' AND pool IN ('junk', 'kit_parts', 'arms', 'finery', 'armor') AND social_group = '' AND source = '';

-- Who has credits; the last row that fits counts. Animals have none ("creatures shouldn't carry guns, ammunition, and money",
-- "In Concept: Loot Revamp" on the game's site, January 2005).
CREATE TABLE IF NOT EXISTS loot_credits (
  id INT(11) UNSIGNED NOT NULL AUTO_INCREMENT,
  npc_match VARCHAR(64) NOT NULL COMMENT 'as in loot_rules',
  social_group VARCHAR(64) NOT NULL DEFAULT '' COMMENT 'as in loot_rules',
  factor DOUBLE NOT NULL COMMENT 'the credits of its level times this; 0: none',
  source VARCHAR(255) NOT NULL,
  PRIMARY KEY (id),
  UNIQUE KEY one_row (npc_match, social_group)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;

INSERT INTO loot_credits (npc_match, social_group, factor, source)
  SELECT n.npc_match, '', 1, n.source FROM (
    SELECT 1 AS place, 'humanoid' AS npc_match, 'a player: they all seem to drop credits since Publish 10.2 (Jedi Revamp FAQ, January 2005)' AS source
    UNION ALL SELECT 2, 'bandit', 'the tutorial''s pirate, who isn''t marked as humanoid') n
  WHERE NOT EXISTS (SELECT 1 FROM loot_credits c WHERE c.npc_match = n.npc_match AND c.social_group = '')
  ORDER BY n.place;

-- Rules that missed some of theirs, by their group now: the juvenile krayt dragon, three of the Force groups, seven bols, two
-- Gungans and the outcast.
UPDATE loot_rules SET npc_match = '%krayt%', social_group = 'krayt dragon', source = 'our own choice' WHERE pool = 'krayt' AND npc_match = '%krayt_dragon%';
UPDATE loot_rules SET npc_match = '%bol%', social_group = 'bol', source = 'our own choice' WHERE pool = 'bol' AND npc_match = '%bol';
UPDATE loot_rules SET npc_match = 'humanoid', social_group = 'Gungan', source = 'the earring: swganh wiki; the chance: our own choice' WHERE pool = 'gungan' AND npc_match = 'gungan%';
UPDATE loot_rules SET npc_match = 'humanoid', social_group = 'force renegade', source = 'who: two players'' guides of 2004; the chance: our own choice' WHERE pool = 'jedi' AND npc_match = 'force_%';
UPDATE loot_rules SET npc_match = 'humanoid', social_group = 'remnants of Kun', chance_first = 0.15, source = 'as force renegade' WHERE pool = 'jedi' AND npc_match = 'dark_side%';
UPDATE loot_rules SET npc_match = 'humanoid', social_group = 'Dantari raiders', source = 'reconstructed (docs/JUNK_DEALERS.md)' WHERE pool = 'jedi' AND npc_match = 'dantari%';
INSERT INTO loot_rules (pool, npc_match, chance_first, chance_more, max_items, social_group, source)
  SELECT 'bol', '%bol%', 0.1, 0, 1, 'bolle bol', 'our own choice' FROM DUAL
    WHERE NOT EXISTS (SELECT 1 FROM loot_rules r WHERE r.pool = 'bol' AND r.social_group = 'bolle bol');
INSERT INTO loot_rules (pool, npc_match, chance_first, chance_more, max_items, social_group, source)
  SELECT 'gungan', 'humanoid', 0.15, 0, 1, 'Gungan Outcast', 'as Gungan' FROM DUAL
    WHERE NOT EXISTS (SELECT 1 FROM loot_rules r WHERE r.pool = 'gungan' AND r.social_group = 'Gungan Outcast');
UPDATE loot_rules SET source = 'our own choice' WHERE source = '' AND pool IN ('voritor', 'thune', 'jawa', 'corsec');
UPDATE loot_rules SET source = 'a smuggler''s count of August 2003 (KNOWN_ISSUES #127); reconstructed' WHERE source = '' AND pool = 'locked_container';

-- The levels of the garrisons, which are printed as level 1.
INSERT INTO attributes (name, internal, attribute_internal_description)
  SELECT 'creature_loot_level', 1, 'The level its loot goes by, instead of the printed one; 0: it carries nothing'
  FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM attributes WHERE name = 'creature_loot_level');
INSERT INTO attributes (name, internal, attribute_internal_description)
  SELECT 'creature_credits_level', 1, 'The level its credits go by, instead of the loot level'
  FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM attributes WHERE name = 'creature_credits_level');

-- Written by tools/reference/loot_levels_sql.py, whose notes say how; reconstructed. The first number is for the things: the level
-- at which our other NPCs are as strong. The second is for the credits: the level the original's had (swganh wiki: stormtrooper
-- 25, dark trooper 35).
CREATE TEMPORARY TABLE tmp_loot_levels (name CHAR(64) NOT NULL PRIMARY KEY, loot INT NOT NULL, credits INT NOT NULL) DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;
INSERT INTO tmp_loot_levels (name, loot, credits) VALUES
  -- 1900 HAM, 150 damage
  ('crackdown_rebel_recruit', 17, 13),
  ('crackdown_rebel_recruit_hard', 17, 13),
  ('crackdown_specialist_noncom', 17, 13),
  -- 2400 HAM, 160 damage
  ('crackdown_comm_operator', 20, 14),
  ('crackdown_imperial_noncom', 20, 14),
  ('crackdown_rebel_cadet_hard', 20, 14),
  ('crackdown_rebel_comm_operator_hard', 20, 14),
  -- 3000 HAM, 170 damage
  ('crackdown_command_security_guard', 21, 15),
  ('crackdown_command_security_guard_hard', 21, 15),
  ('crackdown_rebel_command_security_guard', 21, 15),
  ('crackdown_rebel_command_security_guard_hard', 21, 15),
  ('crackdown_rebel_guardsman', 21, 15),
  ('crackdown_rebel_guardsman_hard', 21, 15),
  -- 3500 HAM, 180 damage
  ('crackdown_imperial_corporal', 25, 16),
  ('crackdown_imperial_medic', 25, 16),
  ('crackdown_imperial_medic_hard', 25, 16),
  ('crackdown_imperial_sergeant', 25, 16),
  ('crackdown_rebel_corporal_hard', 25, 16),
  ('crackdown_rebel_medic_hard', 25, 16),
  ('crackdown_rebel_sergeant', 25, 16),
  ('crackdown_rebel_sergeant_hard', 25, 16),
  -- 4300 HAM, 170 damage
  ('crackdown_imperial_sharpshooter', 32, 15),
  ('crackdown_rebel_sharpshooter_hard', 32, 15),
  -- 5000 HAM, 180 damage
  ('crackdown_imperial_master_sergeant', 33, 18),
  ('crackdown_imperial_master_sergeant_hard', 33, 18),
  ('crackdown_rebel_master_sergeant_hard', 33, 18),
  ('crackdown_rebel_warrant_officer_ii_hard', 33, 18),
  -- 6100 HAM, 200 damage
  ('crackdown_imperial_first_lieutenant', 39, 20),
  ('crackdown_imperial_first_lieutenant_hard', 39, 20),
  ('crackdown_rebel_first_lieutenant_hard', 39, 20),
  -- 6600 HAM, 210 damage
  ('crackdown_imperial_army_captain', 40, 21),
  ('crackdown_rebel_guard_captain', 40, 21),
  ('crackdown_rebel_guard_captain_hard', 40, 21),
  -- 7200 HAM, 280 damage
  ('crackdown_rebel_grenadier_hard', 50, 25),
  ('crackdown_rebel_heavy_trooper_hard', 50, 25),
  ('crackdown_stormtrooper_bombardier', 50, 25),
  -- 7700 HAM, 230 damage
  ('crackdown_scout_trooper', 45, 23),
  -- 8300 HAM, 260 damage
  ('crackdown_stormtrooper_sniper', 49, 24),
  ('crackdown_stormtrooper_sniper_hard', 49, 24),
  -- 8800 HAM, 250 damage
  ('crackdown_rebel_commando', 48, 25),
  ('crackdown_rebel_commando_hard', 48, 25),
  ('crackdown_rebel_rifleman', 48, 25),
  ('crackdown_rebel_rifleman_hard', 48, 25),
  ('crackdown_rebel_soldier', 48, 25),
  ('crackdown_rebel_soldier_hard', 48, 25),
  ('crackdown_sand_trooper', 48, 25),
  ('crackdown_sand_trooper_hard', 48, 25),
  ('crackdown_stormtrooper', 48, 25),
  ('crackdown_stormtrooper_rifleman', 48, 25),
  ('crackdown_swamp_trooper', 48, 25),
  -- 9400 HAM, 300 damage
  ('crackdown_imperial_exterminator', 57, 26),
  -- 9900 HAM, 270 damage
  ('crackdown_rebel_squad_leader', 51, 27),
  ('crackdown_rebel_squad_leader_hard', 51, 27),
  ('crackdown_stormtrooper_squad_leader', 51, 27),
  ('crackdown_stormtrooper_squad_leader_hard', 51, 27),
  -- 10100 HAM, 290 damage
  ('crackdown_rebel_elite_heavy_trooper_hard', 56, 29),
  ('crackdown_rebel_liberator', 56, 29),
  ('crackdown_rebel_liberator_hard', 56, 29),
  ('crackdown_storm_commando', 56, 29),
  ('crackdown_storm_commando_hard', 56, 29),
  ('crackdown_stormtrooper_captain', 56, 29),
  -- 10500 HAM, 320 damage
  ('crackdown_dark_trooper', 60, 35),
  -- 11900 HAM, 450 damage
  ('crackdown_elite_sand_trooper', 85, 45),
  ('crackdown_elite_sand_trooper_hard', 85, 45),
  ('crackdown_rebel_elite_sand_rat_hard', 85, 45),
  -- 14000 HAM, 640 damage
  ('crackdown_elite_dark_trooper', 108, 62),
  ('crackdown_elite_dark_trooper_hard', 108, 62);

INSERT IGNORE INTO non_persistent_npc_attributes (npc_id, attribute_id, value, `order`)
  SELECT n.id, a.id, IF(a.name = 'creature_loot_level', l.loot, l.credits), 99
    FROM tmp_loot_levels l
    INNER JOIN non_persistent_npcs n ON (n.stf_variable_id = l.name AND n.family = 8)
    INNER JOIN attributes a ON (a.name IN ('creature_loot_level', 'creature_credits_level'));
DROP TEMPORARY TABLE tmp_loot_levels;

-- The Imperial patrol's probots fight with weapons, but are droids: nobody saw one carry things or credits.
INSERT IGNORE INTO non_persistent_npc_attributes (npc_id, attribute_id, value, `order`)
  SELECT n.id, a.id, '0', 99 FROM non_persistent_npcs n INNER JOIN attributes a ON (a.name = 'creature_loot_level')
    WHERE n.family = 8 AND n.stf_variable_id LIKE 'imperial_probot%';
