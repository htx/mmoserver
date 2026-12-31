-- The councils of the Jedi (docs/JEDI.md, "The enclaves", "The ranks"), written by tools/reference/councils_sql.py: edit that, not this. Who belongs to them and with which
-- rank, votes and challenges, the robes, and who stands in the enclaves. data/script/jedi/councils.cs and enclaves.cs do the rest.
--
-- Needs migrations 253, 256, 367, 369 and 375. Safe to run twice; without it there are no councils, and the trials of a knight end with a title.
USE swganh;

CREATE TABLE IF NOT EXISTS council_members (
  character_id BIGINT(20) UNSIGNED NOT NULL,
  side TINYINT UNSIGNED NOT NULL COMMENT '1 light, 2 dark',
  `rank` TINYINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '0 to 11; his skills follow it',
  joined_at BIGINT(20) NOT NULL DEFAULT 0 COMMENT 'seconds since 1970, as all times here',
  duty_at BIGINT(20) NOT NULL DEFAULT 0 COMMENT 'when his rank costs experience again',
  demoted_at BIGINT(20) NOT NULL DEFAULT 0 COMMENT 'when he has demoted somebody last',
  challenged_at BIGINT(20) NOT NULL DEFAULT 0 COMMENT 'when he has called for a vote of no confidence last',
  PRIMARY KEY (character_id), KEY seats (side, `rank`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci COMMENT='The knights of both councils';

CREATE TABLE IF NOT EXISTS council_dues (
  id BIGINT(20) UNSIGNED NOT NULL AUTO_INCREMENT,
  character_id BIGINT(20) UNSIGNED NOT NULL,
  experience INT NOT NULL DEFAULT 0 COMMENT 'of the ranks, that he gets or loses',
  subject VARCHAR(80) NOT NULL DEFAULT '' COMMENT 'of a mail, "file:key"; empty: none',
  body VARCHAR(80) NOT NULL DEFAULT '' COMMENT '"file:key"',
  target VARCHAR(80) NOT NULL DEFAULT '' COMMENT 'its %TT',
  you VARCHAR(80) NOT NULL DEFAULT '' COMMENT 'its %TU',
  other VARCHAR(80) NOT NULL DEFAULT '' COMMENT 'its %TO: a text, or "@file:key"',
  number INT NOT NULL DEFAULT 0 COMMENT 'its %DI',
  created_at BIGINT(20) NOT NULL DEFAULT 0,
  PRIMARY KEY (id), KEY who (character_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci COMMENT='What a knight gets as soon as he is in the game';

CREATE TABLE IF NOT EXISTS council_votes (
  side TINYINT UNSIGNED NOT NULL,
  `rank` TINYINT UNSIGNED NOT NULL,
  phase TINYINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '1 petitions, 2 voting, 3 those who have won can accept',
  ends_at BIGINT(20) NOT NULL DEFAULT 0,
  PRIMARY KEY (side, `rank`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci COMMENT='What is going on for the places of a rank; no row: nothing';

CREATE TABLE IF NOT EXISTS council_petitions (
  character_id BIGINT(20) UNSIGNED NOT NULL,
  side TINYINT UNSIGNED NOT NULL,
  `rank` TINYINT UNSIGNED NOT NULL,
  votes INT NOT NULL DEFAULT 0,
  won TINYINT(1) NOT NULL DEFAULT 0 COMMENT '1: he can accept, 2: he can as soon as there is a place',
  PRIMARY KEY (character_id), KEY vote (side, `rank`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci COMMENT='Who wants to have the next rank';

CREATE TABLE IF NOT EXISTS council_ballots (
  vote INT UNSIGNED NOT NULL COMMENT 'side x 100 + rank; or 1000 + a challenge',
  voter_id BIGINT(20) UNSIGNED NOT NULL,
  PRIMARY KEY (vote, voter_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci COMMENT='Who has voted already';

CREATE TABLE IF NOT EXISTS council_challenges (
  id INT UNSIGNED NOT NULL AUTO_INCREMENT,
  side TINYINT UNSIGNED NOT NULL COMMENT '1: a vote of no confidence, 2: in the arena',
  `rank` TINYINT UNSIGNED NOT NULL COMMENT 'the one that is challenged',
  challenger_id BIGINT(20) UNSIGNED NOT NULL,
  target_id BIGINT(20) UNSIGNED NOT NULL DEFAULT 0 COMMENT 'the member it is about; in the arena: who has accepted',
  ends_at BIGINT(20) NOT NULL,
  votes_for INT NOT NULL DEFAULT 0,
  votes_against INT NOT NULL DEFAULT 0,
  PRIMARY KEY (id), KEY open (side, `rank`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci COMMENT='Challenges that aren''t decided yet';

CREATE TABLE IF NOT EXISTS council_scores (
  `rank` TINYINT UNSIGNED NOT NULL,
  score INT NOT NULL DEFAULT 0 COMMENT '0, or less for each period without enough of an answer',
  issued INT NOT NULL DEFAULT 0 COMMENT 'challenges in this period',
  answered INT NOT NULL DEFAULT 0,
  PRIMARY KEY (`rank`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci COMMENT='How the ranks of the dark council meet their challenges';

CREATE TABLE IF NOT EXISTS council_kills (
  killer_id BIGINT(20) UNSIGNED NOT NULL,
  victim_id BIGINT(20) UNSIGNED NOT NULL,
  killed_at BIGINT(20) NOT NULL,
  PRIMARY KEY (killer_id, victim_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci COMMENT='Whom somebody has had rank experience for already';

DROP FUNCTION IF EXISTS `sf_CouncilTake`;

DELIMITER $$

CREATE FUNCTION `sf_CouncilTake`(who BIGINT(20) UNSIGNED, wanted INT, places INT) RETURNS tinyint(1) SQL SECURITY INVOKER
BEGIN

--
-- Takes the place in the next rank that he has won. 1: it is his now; 0: he hasn't won it, has another rank meanwhile, or there is no place, and nothing has changed.
--

  DECLARE his_side INT DEFAULT NULL;
  DECLARE taken INT DEFAULT 0;

  SELECT m.side INTO his_side FROM council_members m INNER JOIN council_petitions p ON (p.character_id = m.character_id AND p.side = m.side)
   WHERE m.character_id = who AND m.`rank` = wanted - 1 AND p.`rank` = wanted AND p.won > 0 FOR UPDATE;
  IF his_side IS NULL THEN
    RETURN 0;
  END IF;
  SELECT COUNT(*) INTO taken FROM council_members m WHERE m.side = his_side AND m.`rank` = wanted FOR UPDATE;
  IF taken >= places THEN
    RETURN 0;
  END IF;
  UPDATE council_members SET `rank` = wanted, duty_at = UNIX_TIMESTAMP() + 86400 WHERE character_id = who;
  DELETE FROM council_petitions WHERE character_id = who;

  RETURN 1;

END $$

DELIMITER ;

DROP FUNCTION IF EXISTS `sf_CouncilFall`;

DELIMITER $$

CREATE FUNCTION `sf_CouncilFall`(who BIGINT(20) UNSIGNED, was INT, falls_to INT) RETURNS tinyint(1) SQL SECURITY INVOKER
BEGIN

--
-- Another rank than he has, without asking for a place: demoted, or by the arena. 1: done; 0: he hasn't got that rank any more. What he had asked for or won is over,
-- and so is a vote against him.
--

  UPDATE council_members SET `rank` = falls_to WHERE character_id = who AND `rank` = was;
  IF ROW_COUNT() < 1 THEN
    RETURN 0;
  END IF;
  DELETE FROM council_petitions WHERE character_id = who;

  RETURN 1;

END $$

DELIMITER ;

DROP FUNCTION IF EXISTS `sf_CouncilDue`;

DELIMITER $$

CREATE FUNCTION `sf_CouncilDue`(due BIGINT(20) UNSIGNED) RETURNS tinyint(1) SQL SECURITY INVOKER
BEGIN

--
-- Takes one of council_dues away. 1: it was there, and is to be given now, by who has asked; 0: somebody else has given it.
--

  DELETE FROM council_dues WHERE id = due;

  RETURN ROW_COUNT() > 0;

END $$

DELIMITER ;

DROP FUNCTION IF EXISTS `sf_CouncilVote`;

DELIMITER $$

CREATE FUNCTION `sf_CouncilVote`(ballot INT UNSIGNED, voter BIGINT(20) UNSIGNED) RETURNS tinyint(1) SQL SECURITY INVOKER
BEGIN

--
-- One vote for each: 1, he hadn't voted there yet; 0, he had.
--

  INSERT IGNORE INTO council_ballots (vote, voter_id) VALUES (ballot, voter);

  RETURN ROW_COUNT() > 0;

END $$

DELIMITER ;

-- who is there
INSERT IGNORE INTO non_persistent_npcs (id, family, species_id, loot_group_id, type, stf_variable_id, stf_file_id, level, faction, posture, moodID, state, scale) VALUES
  (25171, 8, 1, 1, 'object/mobile/shared_dressed_jedi_trainer_old_human_male_01.iff', 'commoner', 'mob/creature_names', 1, 1, 0, 0, 0, 1),
  (25172, 8, 1, 1, 'object/mobile/shared_dressed_jedi_trainer_nikto_male_01.iff', 'commoner', 'mob/creature_names', 1, 1, 0, 0, 0, 1),
  (25173, 8, 1, 1, 'object/mobile/shared_dressed_jedi_trainer_twilek_female_01.iff', 'light_jedi_sentinel', 'mob/creature_names', 300, 1, 0, 0, 0, 1),
  (25174, 8, 1, 1, 'object/mobile/shared_dressed_dark_jedi_human_male_01.iff', 'dark_jedi_sentinel', 'mob/creature_names', 300, 1, 0, 0, 0, 1);

INSERT IGNORE INTO non_persistent_npc_attributes (npc_id, attribute_id, value, `order`)
  SELECT v.id, a.id, v.value, 0 FROM (
    SELECT 25171 AS id, 'creature_health' AS name, '3000' AS value
    UNION ALL SELECT 25171, 'creature_action', '3000'
    UNION ALL SELECT 25171, 'creature_mind', '3000'
    UNION ALL SELECT 25171, 'creature_constitution', '3000'
    UNION ALL SELECT 25171, 'creature_focus', '3000'
    UNION ALL SELECT 25171, 'creature_quickness', '3000'
    UNION ALL SELECT 25171, 'creature_stamina', '3000'
    UNION ALL SELECT 25171, 'creature_strength', '3000'
    UNION ALL SELECT 25171, 'creature_willpower', '3000'
    UNION ALL SELECT 25171, 'creature_ham_min', '3000'
    UNION ALL SELECT 25171, 'creature_ham_max', '3000'
    UNION ALL SELECT 25171, 'creature_is_roaming', '0'
    UNION ALL SELECT 25171, 'creature_is_aggressive', '0'
    UNION ALL SELECT 25172, 'creature_health', '3000'
    UNION ALL SELECT 25172, 'creature_action', '3000'
    UNION ALL SELECT 25172, 'creature_mind', '3000'
    UNION ALL SELECT 25172, 'creature_constitution', '3000'
    UNION ALL SELECT 25172, 'creature_focus', '3000'
    UNION ALL SELECT 25172, 'creature_quickness', '3000'
    UNION ALL SELECT 25172, 'creature_stamina', '3000'
    UNION ALL SELECT 25172, 'creature_strength', '3000'
    UNION ALL SELECT 25172, 'creature_willpower', '3000'
    UNION ALL SELECT 25172, 'creature_ham_min', '3000'
    UNION ALL SELECT 25172, 'creature_ham_max', '3000'
    UNION ALL SELECT 25172, 'creature_is_roaming', '0'
    UNION ALL SELECT 25172, 'creature_is_aggressive', '0'
    UNION ALL SELECT 25173, 'creature_health', '1229000'
    UNION ALL SELECT 25173, 'creature_action', '1229000'
    UNION ALL SELECT 25173, 'creature_mind', '1229000'
    UNION ALL SELECT 25173, 'creature_constitution', '1229000'
    UNION ALL SELECT 25173, 'creature_focus', '1229000'
    UNION ALL SELECT 25173, 'creature_quickness', '1229000'
    UNION ALL SELECT 25173, 'creature_stamina', '1229000'
    UNION ALL SELECT 25173, 'creature_strength', '1229000'
    UNION ALL SELECT 25173, 'creature_willpower', '1229000'
    UNION ALL SELECT 25173, 'creature_ham_min', '1106000'
    UNION ALL SELECT 25173, 'creature_ham_max', '1352000'
    UNION ALL SELECT 25173, 'creature_is_roaming', '0'
    UNION ALL SELECT 25173, 'creature_is_aggressive', '0'
    UNION ALL SELECT 25173, 'creature_damage_min', '2645'
    UNION ALL SELECT 25173, 'creature_damage_max', '5000'
    UNION ALL SELECT 25173, 'creature_tohit', '100'
    UNION ALL SELECT 25173, 'creature_xp', '45'
    UNION ALL SELECT 25173, 'creature_weapon', 'object/weapon/melee/sword/shared_sword_lightsaber_vader.iff'
    UNION ALL SELECT 25173, 'creature_humanoid', '1'
    UNION ALL SELECT 25173, 'killer', '1'
    UNION ALL SELECT 25173, 'creature_group_assist', '1'
    UNION ALL SELECT 25173, 'creature_damage_max_range', '5'
    UNION ALL SELECT 25173, 'armor_rating', 'Heavy'
    UNION ALL SELECT 25173, 'cat_armor_special_protection.armor_eff_elemental_acid', '95'
    UNION ALL SELECT 25173, 'cat_armor_special_protection.armor_eff_blast', '95'
    UNION ALL SELECT 25173, 'cat_armor_special_protection.armor_eff_elemental_cold', '95'
    UNION ALL SELECT 25173, 'cat_armor_special_protection.armor_eff_elemental_electrical', '95'
    UNION ALL SELECT 25173, 'cat_armor_special_protection.armor_eff_energy', '95'
    UNION ALL SELECT 25173, 'cat_armor_special_protection.armor_eff_elemental_heat', '95'
    UNION ALL SELECT 25173, 'cat_armor_special_protection.armor_eff_kinetic', '95'
    UNION ALL SELECT 25173, 'cat_armor_vulnerability.armor_eff_restraint', '-'
    UNION ALL SELECT 25173, 'cat_armor_special_protection.armor_eff_stun', '95'
    UNION ALL SELECT 25174, 'creature_health', '1229000'
    UNION ALL SELECT 25174, 'creature_action', '1229000'
    UNION ALL SELECT 25174, 'creature_mind', '1229000'
    UNION ALL SELECT 25174, 'creature_constitution', '1229000'
    UNION ALL SELECT 25174, 'creature_focus', '1229000'
    UNION ALL SELECT 25174, 'creature_quickness', '1229000'
    UNION ALL SELECT 25174, 'creature_stamina', '1229000'
    UNION ALL SELECT 25174, 'creature_strength', '1229000'
    UNION ALL SELECT 25174, 'creature_willpower', '1229000'
    UNION ALL SELECT 25174, 'creature_ham_min', '1106000'
    UNION ALL SELECT 25174, 'creature_ham_max', '1352000'
    UNION ALL SELECT 25174, 'creature_is_roaming', '0'
    UNION ALL SELECT 25174, 'creature_is_aggressive', '0'
    UNION ALL SELECT 25174, 'creature_damage_min', '2645'
    UNION ALL SELECT 25174, 'creature_damage_max', '5000'
    UNION ALL SELECT 25174, 'creature_tohit', '100'
    UNION ALL SELECT 25174, 'creature_xp', '45'
    UNION ALL SELECT 25174, 'creature_weapon', 'object/weapon/melee/sword/shared_sword_lightsaber_vader.iff'
    UNION ALL SELECT 25174, 'creature_humanoid', '1'
    UNION ALL SELECT 25174, 'killer', '1'
    UNION ALL SELECT 25174, 'creature_group_assist', '1'
    UNION ALL SELECT 25174, 'creature_damage_max_range', '5'
    UNION ALL SELECT 25174, 'armor_rating', 'Heavy'
    UNION ALL SELECT 25174, 'cat_armor_special_protection.armor_eff_elemental_acid', '95'
    UNION ALL SELECT 25174, 'cat_armor_special_protection.armor_eff_blast', '95'
    UNION ALL SELECT 25174, 'cat_armor_special_protection.armor_eff_elemental_cold', '95'
    UNION ALL SELECT 25174, 'cat_armor_special_protection.armor_eff_elemental_electrical', '95'
    UNION ALL SELECT 25174, 'cat_armor_special_protection.armor_eff_energy', '95'
    UNION ALL SELECT 25174, 'cat_armor_special_protection.armor_eff_elemental_heat', '95'
    UNION ALL SELECT 25174, 'cat_armor_special_protection.armor_eff_kinetic', '95'
    UNION ALL SELECT 25174, 'cat_armor_vulnerability.armor_eff_restraint', '-'
    UNION ALL SELECT 25174, 'cat_armor_special_protection.armor_eff_stun', '95'
  ) v INNER JOIN attributes a ON (a.name = v.name);

-- the sentinels fight for their council's side
UPDATE non_persistent_npcs SET faction = 2 WHERE id = 25173;
UPDATE non_persistent_npcs SET faction = 3 WHERE id = 25174;

-- The robes: who may wear them, "+10 regen bonus from Jedi Robes", and none of them wears out or can be given away.
INSERT IGNORE INTO item_family_attribute_defaults (family_id, item_type_id, attribute_id, attribute_value, attribute_value_max, attribute_order, attribute_type)
  SELECT 7, t.id, a.id, CASE a.name WHEN 'skill_required' THEN '@skl_n:force_rank_light_novice' WHEN 'jedi_robe_regen' THEN '10' ELSE '1' END, '', 7, 0 FROM item_types t
    INNER JOIN attributes a ON (a.name IN ('skill_required', 'jedi_robe_regen', 'no_wear', 'no_trade')) WHERE t.object_string = 'object/tangible/wearables/robe/shared_robe_jedi_light_s01.iff';
INSERT IGNORE INTO item_family_attribute_defaults (family_id, item_type_id, attribute_id, attribute_value, attribute_value_max, attribute_order, attribute_type)
  SELECT 7, t.id, a.id, CASE a.name WHEN 'skill_required' THEN '@skl_n:force_rank_light_rank_01' WHEN 'jedi_robe_regen' THEN '10' ELSE '1' END, '', 7, 0 FROM item_types t
    INNER JOIN attributes a ON (a.name IN ('skill_required', 'jedi_robe_regen', 'no_wear', 'no_trade')) WHERE t.object_string = 'object/tangible/wearables/robe/shared_robe_jedi_light_s02.iff';
INSERT IGNORE INTO item_family_attribute_defaults (family_id, item_type_id, attribute_id, attribute_value, attribute_value_max, attribute_order, attribute_type)
  SELECT 7, t.id, a.id, CASE a.name WHEN 'skill_required' THEN '@skl_n:force_rank_light_rank_05' WHEN 'jedi_robe_regen' THEN '10' ELSE '1' END, '', 7, 0 FROM item_types t
    INNER JOIN attributes a ON (a.name IN ('skill_required', 'jedi_robe_regen', 'no_wear', 'no_trade')) WHERE t.object_string = 'object/tangible/wearables/robe/shared_robe_jedi_light_s03.iff';
INSERT IGNORE INTO item_family_attribute_defaults (family_id, item_type_id, attribute_id, attribute_value, attribute_value_max, attribute_order, attribute_type)
  SELECT 7, t.id, a.id, CASE a.name WHEN 'skill_required' THEN '@skl_n:force_rank_light_rank_08' WHEN 'jedi_robe_regen' THEN '10' ELSE '1' END, '', 7, 0 FROM item_types t
    INNER JOIN attributes a ON (a.name IN ('skill_required', 'jedi_robe_regen', 'no_wear', 'no_trade')) WHERE t.object_string = 'object/tangible/wearables/robe/shared_robe_jedi_light_s04.iff';
INSERT IGNORE INTO item_family_attribute_defaults (family_id, item_type_id, attribute_id, attribute_value, attribute_value_max, attribute_order, attribute_type)
  SELECT 7, t.id, a.id, CASE a.name WHEN 'skill_required' THEN '@skl_n:force_rank_light_rank_10' WHEN 'jedi_robe_regen' THEN '10' ELSE '1' END, '', 7, 0 FROM item_types t
    INNER JOIN attributes a ON (a.name IN ('skill_required', 'jedi_robe_regen', 'no_wear', 'no_trade')) WHERE t.object_string = 'object/tangible/wearables/robe/shared_robe_jedi_light_s05.iff';
INSERT IGNORE INTO item_family_attribute_defaults (family_id, item_type_id, attribute_id, attribute_value, attribute_value_max, attribute_order, attribute_type)
  SELECT 7, t.id, a.id, CASE a.name WHEN 'skill_required' THEN '@skl_n:force_rank_dark_novice' WHEN 'jedi_robe_regen' THEN '10' ELSE '1' END, '', 7, 0 FROM item_types t
    INNER JOIN attributes a ON (a.name IN ('skill_required', 'jedi_robe_regen', 'no_wear', 'no_trade')) WHERE t.object_string = 'object/tangible/wearables/robe/shared_robe_jedi_dark_s01.iff';
INSERT IGNORE INTO item_family_attribute_defaults (family_id, item_type_id, attribute_id, attribute_value, attribute_value_max, attribute_order, attribute_type)
  SELECT 7, t.id, a.id, CASE a.name WHEN 'skill_required' THEN '@skl_n:force_rank_dark_rank_01' WHEN 'jedi_robe_regen' THEN '10' ELSE '1' END, '', 7, 0 FROM item_types t
    INNER JOIN attributes a ON (a.name IN ('skill_required', 'jedi_robe_regen', 'no_wear', 'no_trade')) WHERE t.object_string = 'object/tangible/wearables/robe/shared_robe_jedi_dark_s02.iff';
INSERT IGNORE INTO item_family_attribute_defaults (family_id, item_type_id, attribute_id, attribute_value, attribute_value_max, attribute_order, attribute_type)
  SELECT 7, t.id, a.id, CASE a.name WHEN 'skill_required' THEN '@skl_n:force_rank_dark_rank_05' WHEN 'jedi_robe_regen' THEN '10' ELSE '1' END, '', 7, 0 FROM item_types t
    INNER JOIN attributes a ON (a.name IN ('skill_required', 'jedi_robe_regen', 'no_wear', 'no_trade')) WHERE t.object_string = 'object/tangible/wearables/robe/shared_robe_jedi_dark_s03.iff';
INSERT IGNORE INTO item_family_attribute_defaults (family_id, item_type_id, attribute_id, attribute_value, attribute_value_max, attribute_order, attribute_type)
  SELECT 7, t.id, a.id, CASE a.name WHEN 'skill_required' THEN '@skl_n:force_rank_dark_rank_08' WHEN 'jedi_robe_regen' THEN '10' ELSE '1' END, '', 7, 0 FROM item_types t
    INNER JOIN attributes a ON (a.name IN ('skill_required', 'jedi_robe_regen', 'no_wear', 'no_trade')) WHERE t.object_string = 'object/tangible/wearables/robe/shared_robe_jedi_dark_s04.iff';
INSERT IGNORE INTO item_family_attribute_defaults (family_id, item_type_id, attribute_id, attribute_value, attribute_value_max, attribute_order, attribute_type)
  SELECT 7, t.id, a.id, CASE a.name WHEN 'skill_required' THEN '@skl_n:force_rank_dark_rank_10' WHEN 'jedi_robe_regen' THEN '10' ELSE '1' END, '', 7, 0 FROM item_types t
    INNER JOIN attributes a ON (a.name IN ('skill_required', 'jedi_robe_regen', 'no_wear', 'no_trade')) WHERE t.object_string = 'object/tangible/wearables/robe/shared_robe_jedi_dark_s05.iff';

-- The padawan's says so in the same way now ("Required Skill"), also those that somebody has.
UPDATE item_family_attribute_defaults f INNER JOIN attributes a ON (a.id = f.attribute_id AND a.name = 'skill_required') SET f.attribute_value = '@skl_n:force_title_jedi_rank_02' WHERE f.attribute_value = 'force_title_jedi_rank_02';
UPDATE item_attributes v INNER JOIN attributes a ON (a.id = v.attribute_id AND a.name = 'skill_required') SET v.value = '@skl_n:force_title_jedi_rank_02' WHERE v.value = 'force_title_jedi_rank_02';

INSERT IGNORE INTO jedi_settings (name, value, source) VALUES
  ('council_petition_seconds', 86400, 'from the first petition for a place until it is voted on: "after 1 day of open petitioning", players'' guide, January 2005'),
  ('council_vote_seconds', 86400, 'voting: "have 1 day to vote", the same'),
  ('council_accept_seconds', 86400, '"given 1 day to accept the promotion", the same'),
  ('council_petitions', 20, 'who can petition for one rank at the same time; our own choice'),
  ('council_duty_seconds', 86400, 'how often a rank costs experience: each day (client, force_rank)'),
  ('council_duty', 100, 'experience for each rank then: "FRS Maintenance Cost = rank x 100", the same guide'),
  ('council_missed_vote', 100, 'for each rank of the vote, of whoever hasn''t voted; our own choice'),
  ('council_demote_seconds', 86400, 'between two whom one demotes; our own choice'),
  ('council_demote_cost', 1000, 'for each rank of the demoted; our own choice'),
  ('council_confidence_seconds', 86400, 'a vote of no confidence is open; our own choice'),
  ('council_confidence_again_seconds', 604800, '"a player can only issue one challenge a week", the same guide'),
  ('council_confidence_cost', 1000, 'for each rank: client, force_rank (the guide has 2,000 in all)'),
  ('council_confidence_most', 10, 'such votes at the same time in a council; our own choice'),
  ('council_answer_seconds', 3600, '"the rank you are challenging has 60 minutes to answer": client, pvp_rating'),
  ('council_period_seconds', 108000, '"a challenge period (which occurs once every 30 hours)": the same'),
  ('council_closed_seconds', 21600, 'at its end, in which the arena is closed; our own choice'),
  ('council_score', 8, 'at so many points less than nothing a rank is demoted: the same'),
  ('council_lost_challenge', 1000, 'for each rank, what a challenger loses who is beaten or not there; our own choice'),
  ('council_kill', 750, 'rank experience of a kill among the lowest: "around 750 Rank XP", February 2005'),
  ('council_kill_rank', 250, 'more for each rank of the dead; our own choice'),
  ('council_kill_most', 5000, '"the cap of 5,000 per kill", the same'),
  ('council_kill_again_seconds', 259200, 'until the same one counts again, if nobody else did meanwhile: "3 days", the same guide'),
  ('council_kill_list', 20, 'or so many others: "bumping"; the number is our own choice');

-- /showCouncilRank tells the scripts of the Jedi, which /checkForceStatus starts in every zone (migration 367).
UPDATE command_table SET scripthook = 'script/jedi/path.cs' WHERE commandname = 'showCouncilRank';
