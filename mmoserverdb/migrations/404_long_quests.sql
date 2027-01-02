-- The longer stories (docs/LONG_QUESTS.md): Borvo the Hutt's jobs, Huff Darklighter's after them, and the Zicx bug bomb. Written by
-- tools/reference/long_quests_sql.py: edit that, not this. Who they are and where they stand, what they say (keys of the client's texts), what they want
-- done and what they pay. data/script/quests/jobs.cs does the jobs, data/script/quests/zicx the bomb.
--
-- Needs migrations 250, 256 and 403. Safe to run twice; without it they have nothing to say.
USE swganh;

CREATE TABLE IF NOT EXISTS quest_giver_wants (
  giver_id INT(10) UNSIGNED NOT NULL PRIMARY KEY,
  item_family INT(11) NOT NULL,
  item_type INT(11) NOT NULL COMMENT 'what one has to have with him before this giver talks about his first job',
  takes TINYINT(1) UNSIGNED NOT NULL DEFAULT 0 COMMENT '1: he keeps it'
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COMMENT='jobs: who wants to see a thing first';

-- things
INSERT IGNORE INTO item_types (id, object_string, stf_name, stf_file, stf_detail_name, stf_detail_file, bazaar_category, equipSlots, equipRestrictions, complete, b_isSitable, container) VALUES
  (10111, 'object/tangible/loot/quest/shared_huff_quest_borvos_money.iff', 'huff_quest_borvos_money', 'item_n', 'huff_quest_borvos_money', 'item_d', 8205, '0', 0, 'No', 0, 0),
  (10112, 'object/tangible/loot/quest/shared_huff_quest_corsec_badge.iff', 'huff_quest_corsec_badge', 'item_n', 'huff_quest_corsec_badge', 'item_d', 8205, '0', 0, 'No', 0, 0),
  (10113, 'object/tangible/loot/quest/shared_huff_quest_top_secret_documents.iff', 'huff_quest_top_secret_documents', 'item_n', 'huff_quest_top_secret_documents', 'item_d', 8205, '0', 0, 'No', 0, 0),
  (10114, 'object/tangible/loot/misc/shared_keepsakes.iff', 'keepsakes', 'item_n', 'keepsakes', 'item_d', 8205, '0', 0, 'No', 0, 0),
  (10115, 'object/tangible/loot/quest/shared_frn_quest_krayt_skull_01.iff', 'krayt_skull_01', 'item_n', 'krayt_skull_01', 'item_d', 8205, '0', 0, 'No', 0, 0),
  (10116, 'object/tangible/loot/quest/shared_quest_item_goru_calling_card.iff', 'zicx_calling_card', 'item_n', 'zicx_calling_card', 'item_d', 8205, '0', 0, 'No', 0, 0),
  (10117, 'object/tangible/loot/quest/shared_quest_item_zicx_bug_jar.iff', 'zicx_bug_jar', 'item_n', 'zicx_bug_jar', 'item_d', 8205, '0', 0, 'No', 0, 0),
  (10118, 'object/tangible/loot/quest/shared_quest_item_sarlacc_bile_jar.iff', 'zicx_sarlacc_bile', 'item_n', 'zicx_sarlacc_bile', 'item_d', 8205, '0', 0, 'No', 0, 0),
  (10119, 'object/tangible/loot/quest/shared_quest_item_zicx_spice_jar.iff', 'zicx_spice_jar', 'item_n', 'zicx_spice_jar', 'item_d', 8205, '0', 0, 'No', 0, 0);

INSERT IGNORE INTO item_family_attribute_defaults (item_type_id, attribute_id, family_id, attribute_value, attribute_value_max, attribute_order, attribute_type)
  SELECT v.id, a.id, 9, v.value, '', IF(a.name = 'volume', 3, 5), 0 FROM (
    SELECT 10111 AS id, 'volume' AS name, '1' AS value
    UNION ALL SELECT 10111, 'original_name', '@item_n:huff_quest_borvos_money'
    UNION ALL SELECT 10112, 'volume', '1'
    UNION ALL SELECT 10112, 'original_name', '@item_n:huff_quest_corsec_badge'
    UNION ALL SELECT 10113, 'volume', '1'
    UNION ALL SELECT 10113, 'original_name', '@item_n:huff_quest_top_secret_documents'
    UNION ALL SELECT 10114, 'volume', '1'
    UNION ALL SELECT 10114, 'original_name', '@item_n:keepsakes'
    UNION ALL SELECT 10115, 'volume', '1'
    UNION ALL SELECT 10115, 'original_name', '@item_n:krayt_skull_01'
    UNION ALL SELECT 10116, 'volume', '1'
    UNION ALL SELECT 10116, 'original_name', '@item_n:zicx_calling_card'
    UNION ALL SELECT 10117, 'volume', '1'
    UNION ALL SELECT 10117, 'original_name', '@item_n:zicx_bug_jar'
    UNION ALL SELECT 10118, 'volume', '1'
    UNION ALL SELECT 10118, 'original_name', '@item_n:zicx_sarlacc_bile'
    UNION ALL SELECT 10119, 'volume', '1'
    UNION ALL SELECT 10119, 'original_name', '@item_n:zicx_spice_jar'
  ) v INNER JOIN attributes a ON (a.name = v.name);

-- Borvo's present, "an old gun settlers used on Tatooine": as other Tusken rifles, but Huff knows it
INSERT IGNORE INTO item_types SELECT 10120, object_string, stf_name, stf_file, stf_detail_name, stf_detail_file, bazaar_category, equipSlots, equipRestrictions, complete, b_isSitable, container FROM item_types WHERE id = 2355;
INSERT INTO item_family_attribute_defaults (family_id, item_type_id, attribute_id, attribute_value, attribute_value_max, attribute_order, attribute_type)
  SELECT d.family_id, 10120, d.attribute_id, d.attribute_value, d.attribute_value_max, d.attribute_order, d.attribute_type FROM item_family_attribute_defaults d
   WHERE d.item_type_id = 2355 AND d.family_id = 10 AND NOT EXISTS (SELECT 1 FROM item_family_attribute_defaults e WHERE e.item_type_id = 10120 AND e.family_id = 10 AND e.attribute_id = d.attribute_id);

-- whom the jobs are about; the rest of what they are is that of the kind they go by
DROP TEMPORARY TABLE IF EXISTS giver_people;
CREATE TEMPORARY TABLE giver_people (id BIGINT PRIMARY KEY, base BIGINT, model VARCHAR(128), name VARCHAR(64), level INT, ham_min INT, ham_max INT, damage_min INT, damage_max INT, xp INT, grp VARCHAR(64)) DEFAULT CHARSET=utf8;
INSERT INTO giver_people VALUES
  (25801, 12109, 'object/mobile/shared_dressed_borvos_mercenary.iff', NULL, 1, 3000, 3000, 27, 35, 3, NULL),
  (25802, 11204, 'object/mobile/shared_dressed_borvos_thug.iff', 'borvos_thug', 11, 990, 1200, 120, 130, 430, 'rogue CorSec'),
  (25803, 11204, 'object/mobile/shared_dressed_noble_fat_human_male_02.iff', 'commoner', 9, 680, 830, 80, 90, 292, 'Aldalad'),
  (25804, 11204, 'object/mobile/shared_dressed_corsec_detective_human_male_01.iff', 'corsec_detective', 13, 1500, 1900, 130, 140, 610, 'rogue CorSec'),
  (25805, 12111, 'object/mobile/shared_dressed_imperial_officer_m_3.iff', 'imperial_sergeant', 14, 2000, 2400, 150, 160, 714, 'Imperial'),
  (25806, 11204, 'object/mobile/shared_dressed_borvos_champion.iff', 'borvos_champion', 14, 2000, 2400, 150, 160, 714, 'Partner'),
  (25807, 12109, 'object/mobile/shared_dressed_commoner_old_human_male_02.iff', NULL, 1, 3000, 3000, 27, 35, 3, NULL),
  (25808, 12109, 'object/mobile/shared_dressed_commoner_naboo_human_female_02.iff', NULL, 1, 3000, 3000, 27, 35, 3, NULL),
  (25809, 11204, 'object/mobile/shared_dressed_tatooine_trandoshan_slaver.iff', 'slaver', 14, 2000, 2400, 150, 160, 714, 'Slaver'),
  (25810, 10029, NULL, NULL, 13, 1500, 1900, 130, 140, 610, 'Valarian'),
  (25811, 12109, 'object/mobile/shared_dressed_commoner_naboo_twilek_female_01.iff', NULL, 1, 3000, 3000, 27, 35, 3, NULL);

INSERT IGNORE INTO non_persistent_npcs (id, family, species_id, loot_group_id, type, stf_variable_id, stf_file_id, level, faction, posture, moodID, state, scale)
  SELECT p.id, n.family, n.species_id, n.loot_group_id, IFNULL(p.model, n.type), IFNULL(p.name, n.stf_variable_id), n.stf_file_id, p.level, n.faction, n.posture, n.moodID, n.state, n.scale
    FROM giver_people p INNER JOIN non_persistent_npcs n ON (n.id = p.base);
INSERT INTO non_persistent_npc_attributes (npc_id, attribute_id, value, `order`)
  SELECT p.id, a.attribute_id, CASE t.name WHEN 'creature_ham_min' THEN p.ham_min WHEN 'creature_ham_max' THEN p.ham_max WHEN 'creature_damage_min' THEN p.damage_min WHEN 'creature_damage_max' THEN p.damage_max
         WHEN 'creature_xp' THEN p.xp WHEN 'creature_faction_points' THEN GREATEST(1, FLOOR(p.ham_max / 100)) WHEN 'creature_social_group' THEN IFNULL(p.grp, a.value)
         WHEN 'creature_is_aggressive' THEN 0 WHEN 'creature_is_roaming' THEN 0 WHEN 'stalking' THEN 0
         ELSE IF(t.name IN ('creature_health', 'creature_action', 'creature_mind', 'creature_constitution', 'creature_focus', 'creature_quickness', 'creature_stamina', 'creature_strength', 'creature_willpower'), FLOOR((p.ham_min + p.ham_max) / 2), a.value) END, a.`order`
    FROM giver_people p INNER JOIN non_persistent_npc_attributes a ON (a.npc_id = p.base) INNER JOIN attributes t ON (t.id = a.attribute_id)
   WHERE NOT EXISTS (SELECT 1 FROM non_persistent_npc_attributes b WHERE b.npc_id = p.id);
DROP TEMPORARY TABLE giver_people;

-- what the givers say
INSERT IGNORE INTO conversations (id, description) VALUES
  (3141, 'jobs: borvo, guard'),
  (3142, 'jobs: borvo, captain'),
  (3143, 'jobs: borvo, borvo'),
  (3144, 'jobs: huff, huff_guard'),
  (3145, 'jobs: huff, huff'),
  (3146, 'jobs: zicx_jowir, jowir'),
  (3147, 'jobs: zicx_palu, palu');

INSERT IGNORE INTO conversation_options (id, customText, stf_file, stf_variable, event, pageLink) VALUES
  (470001, NULL, 'epic_quest/krayt_skull/borvo_guard', 'player_1_1', 47, 2),
  (470002, NULL, 'epic_quest/krayt_skull/borvo_guard', 'player_2_1', 0, 3),
  (470003, NULL, 'epic_quest/krayt_skull/borvo_guard', 'player_3_1', 0, 4),
  (470004, NULL, 'epic_quest/krayt_skull/borvo_guard', 'player_1_1', 47, 2),
  (470005, NULL, 'epic_quest/krayt_skull/borvo_guard', 'player_2_1', 0, 3),
  (470006, NULL, 'epic_quest/krayt_skull/borvo_guard', 'player_sorry_1', 0, 22),
  (470007, NULL, 'epic_quest/krayt_skull/borvo_guard', 'player_reset_1', 48, 24),
  (470008, NULL, 'epic_quest/krayt_skull/borvo_guard', 'player_1_2', 47, 9),
  (470009, NULL, 'epic_quest/krayt_skull/borvo_guard', 'player_2_2', 0, 10),
  (470010, NULL, 'epic_quest/krayt_skull/borvo_guard', 'player_3_2', 0, 11),
  (470011, NULL, 'epic_quest/krayt_skull/borvo_guard', 'player_1_2', 47, 9),
  (470012, NULL, 'epic_quest/krayt_skull/borvo_guard', 'player_2_2', 0, 10),
  (470013, NULL, 'epic_quest/krayt_skull/borvo_guard', 'player_sorry_2', 0, 23),
  (470014, NULL, 'epic_quest/krayt_skull/borvo_guard', 'player_reset_2', 48, 25),
  (470015, NULL, 'static_npc/default_dialog', 'player_quit', 50, 19),
  (470016, NULL, 'static_npc/default_dialog', 'player_continue', 0, 20),
  (470017, NULL, 'epic_quest/krayt_skull/corsec_captain', 'player_1_1', 47, 2),
  (470018, NULL, 'epic_quest/krayt_skull/corsec_captain', 'player_2_1', 0, 3),
  (470019, NULL, 'epic_quest/krayt_skull/corsec_captain', 'player_3_1', 0, 4),
  (470020, NULL, 'epic_quest/krayt_skull/corsec_captain', 'player_1_1', 47, 2),
  (470021, NULL, 'epic_quest/krayt_skull/corsec_captain', 'player_2_1', 0, 3),
  (470022, NULL, 'epic_quest/krayt_skull/corsec_captain', 'player_sorry_1', 0, 22),
  (470023, NULL, 'epic_quest/krayt_skull/corsec_captain', 'player_reset_1', 48, 24),
  (470024, NULL, 'epic_quest/krayt_skull/corsec_captain', 'player_1_2', 47, 9),
  (470025, NULL, 'epic_quest/krayt_skull/corsec_captain', 'player_2_2', 0, 10),
  (470026, NULL, 'epic_quest/krayt_skull/corsec_captain', 'player_3_2', 0, 11),
  (470027, NULL, 'epic_quest/krayt_skull/corsec_captain', 'player_1_2', 47, 9),
  (470028, NULL, 'epic_quest/krayt_skull/corsec_captain', 'player_2_2', 0, 10),
  (470029, NULL, 'epic_quest/krayt_skull/corsec_captain', 'player_sorry_2', 0, 23),
  (470030, NULL, 'epic_quest/krayt_skull/corsec_captain', 'player_reset_2', 48, 25),
  (470031, NULL, 'static_npc/default_dialog', 'player_quit', 50, 19),
  (470032, NULL, 'static_npc/default_dialog', 'player_continue', 0, 20),
  (470033, NULL, 'epic_quest/krayt_skull/corsec_captain', 'player_sorry_2', 0, 23),
  (470034, NULL, 'epic_quest/krayt_skull/corsec_captain', 'player_reset_2', 48, 25),
  (470035, NULL, 'epic_quest/krayt_skull/borvo_the_hutt', 'player_1_1', 47, 2),
  (470036, NULL, 'epic_quest/krayt_skull/borvo_the_hutt', 'player_2_1', 0, 3),
  (470037, NULL, 'epic_quest/krayt_skull/borvo_the_hutt', 'player_3_1', 0, 4),
  (470038, NULL, 'epic_quest/krayt_skull/borvo_the_hutt', 'player_1_1', 47, 2),
  (470039, NULL, 'epic_quest/krayt_skull/borvo_the_hutt', 'player_2_1', 0, 3),
  (470040, NULL, 'epic_quest/krayt_skull/borvo_the_hutt', 'player_sorry_1', 0, 22),
  (470041, NULL, 'epic_quest/krayt_skull/borvo_the_hutt', 'player_reset_1', 48, 24),
  (470042, NULL, 'epic_quest/krayt_skull/borvo_the_hutt', 'player_1_2', 47, 9),
  (470043, NULL, 'epic_quest/krayt_skull/borvo_the_hutt', 'player_2_2', 0, 10),
  (470044, NULL, 'epic_quest/krayt_skull/borvo_the_hutt', 'player_3_2', 0, 11),
  (470045, NULL, 'epic_quest/krayt_skull/borvo_the_hutt', 'player_1_2', 47, 9),
  (470046, NULL, 'epic_quest/krayt_skull/borvo_the_hutt', 'player_2_2', 0, 10),
  (470047, NULL, 'epic_quest/krayt_skull/borvo_the_hutt', 'player_sorry_2', 0, 23),
  (470048, NULL, 'epic_quest/krayt_skull/borvo_the_hutt', 'player_reset_2', 48, 25),
  (470049, NULL, 'static_npc/default_dialog', 'player_quit', 50, 19),
  (470050, NULL, 'static_npc/default_dialog', 'player_continue', 0, 20),
  (470051, NULL, 'epic_quest/krayt_skull/borvo_the_hutt', 'player_sorry_2', 0, 23),
  (470052, NULL, 'epic_quest/krayt_skull/borvo_the_hutt', 'player_reset_2', 48, 25),
  (470053, NULL, 'epic_quest/krayt_skull/huff_guard', 'player_1_1', 47, 2),
  (470054, NULL, 'epic_quest/krayt_skull/huff_guard', 'player_2_1', 0, 3),
  (470055, NULL, 'epic_quest/krayt_skull/huff_guard', 'player_3_1', 0, 4),
  (470056, NULL, 'epic_quest/krayt_skull/huff_guard', 'player_1_1', 47, 2),
  (470057, NULL, 'epic_quest/krayt_skull/huff_guard', 'player_2_1', 0, 3),
  (470058, NULL, 'epic_quest/krayt_skull/huff_guard', 'player_sorry_1', 0, 15),
  (470059, NULL, 'epic_quest/krayt_skull/huff_guard', 'player_reset_1', 48, 16),
  (470060, NULL, 'static_npc/default_dialog', 'player_quit', 50, 12),
  (470061, NULL, 'static_npc/default_dialog', 'player_continue', 0, 13),
  (470062, NULL, 'epic_quest/krayt_skull/huff_darklighter', 'player_1_1', 47, 2),
  (470063, NULL, 'epic_quest/krayt_skull/huff_darklighter', 'player_2_1', 0, 3),
  (470064, NULL, 'epic_quest/krayt_skull/huff_darklighter', 'player_3_1', 0, 4),
  (470065, NULL, 'epic_quest/krayt_skull/huff_darklighter', 'player_1_1', 47, 2),
  (470066, NULL, 'epic_quest/krayt_skull/huff_darklighter', 'player_2_1', 0, 3),
  (470067, NULL, 'epic_quest/krayt_skull/huff_darklighter', 'player_sorry_1', 0, 22),
  (470068, NULL, 'epic_quest/krayt_skull/huff_darklighter', 'player_reset_1', 48, 24),
  (470069, NULL, 'epic_quest/krayt_skull/huff_darklighter', 'player_1_2', 47, 9),
  (470070, NULL, 'epic_quest/krayt_skull/huff_darklighter', 'player_2_2', 0, 10),
  (470071, NULL, 'epic_quest/krayt_skull/huff_darklighter', 'player_3_2', 0, 11),
  (470072, NULL, 'epic_quest/krayt_skull/huff_darklighter', 'player_1_2', 47, 9),
  (470073, NULL, 'epic_quest/krayt_skull/huff_darklighter', 'player_2_2', 0, 10),
  (470074, NULL, 'epic_quest/krayt_skull/huff_darklighter', 'player_sorry_2', 0, 23),
  (470075, NULL, 'epic_quest/krayt_skull/huff_darklighter', 'player_reset_2', 48, 25),
  (470076, NULL, 'static_npc/default_dialog', 'player_quit', 50, 19),
  (470077, NULL, 'static_npc/default_dialog', 'player_continue', 0, 20),
  (470078, NULL, 'spawning/static_npc/tato_zicx_jowir', 'player_1_1', 47, 2),
  (470079, NULL, 'spawning/static_npc/tato_zicx_jowir', 'player_2_1', 0, 3),
  (470080, NULL, 'spawning/static_npc/tato_zicx_jowir', 'player_3_1', 0, 4),
  (470081, NULL, 'spawning/static_npc/tato_zicx_jowir', 'player_1_1', 47, 2),
  (470082, NULL, 'spawning/static_npc/tato_zicx_jowir', 'player_2_1', 0, 3),
  (470083, NULL, 'spawning/static_npc/tato_zicx_jowir', 'player_sorry', 0, 15),
  (470084, NULL, 'spawning/static_npc/tato_zicx_jowir', 'player_reset', 48, 16),
  (470085, NULL, 'static_npc/default_dialog', 'player_quit', 50, 12),
  (470086, NULL, 'static_npc/default_dialog', 'player_continue', 0, 13),
  (470087, NULL, 'spawning/static_npc/tato_zicx_jowir', 'player_sorry', 0, 15),
  (470088, NULL, 'spawning/static_npc/tato_zicx_jowir', 'player_reset', 48, 16),
  (470089, NULL, 'spawning/static_npc/tato_zicx_palu', 'player_1_1', 47, 2),
  (470090, NULL, 'spawning/static_npc/tato_zicx_palu', 'player_2_1', 0, 3),
  (470091, NULL, 'spawning/static_npc/tato_zicx_palu', 'player_3_1', 0, 4),
  (470092, NULL, 'spawning/static_npc/tato_zicx_palu', 'player_1_1', 47, 2),
  (470093, NULL, 'spawning/static_npc/tato_zicx_palu', 'player_2_1', 0, 3),
  (470094, NULL, 'spawning/static_npc/tato_zicx_palu', 'player_sorry', 0, 15),
  (470095, NULL, 'spawning/static_npc/tato_zicx_palu', 'player_reset', 48, 16),
  (470096, NULL, 'static_npc/default_dialog', 'player_quit', 50, 12),
  (470097, NULL, 'static_npc/default_dialog', 'player_continue', 0, 13);

INSERT IGNORE INTO conversation_option_batches (id, option_id) VALUES
  (470001, 470001),
  (470001, 470002),
  (470001, 470003),
  (470004, 470004),
  (470004, 470005),
  (470006, 470006),
  (470006, 470007),
  (470008, 470008),
  (470008, 470009),
  (470008, 470010),
  (470011, 470011),
  (470011, 470012),
  (470013, 470013),
  (470013, 470014),
  (470015, 470015),
  (470015, 470016),
  (470017, 470017),
  (470017, 470018),
  (470017, 470019),
  (470020, 470020),
  (470020, 470021),
  (470022, 470022),
  (470022, 470023),
  (470024, 470024),
  (470024, 470025),
  (470024, 470026),
  (470027, 470027),
  (470027, 470028),
  (470029, 470029),
  (470029, 470030),
  (470031, 470031),
  (470031, 470032),
  (470033, 470033),
  (470033, 470034),
  (470035, 470035),
  (470035, 470036),
  (470035, 470037),
  (470038, 470038),
  (470038, 470039),
  (470040, 470040),
  (470040, 470041),
  (470042, 470042),
  (470042, 470043),
  (470042, 470044),
  (470045, 470045),
  (470045, 470046),
  (470047, 470047),
  (470047, 470048),
  (470049, 470049),
  (470049, 470050),
  (470051, 470051),
  (470051, 470052),
  (470053, 470053),
  (470053, 470054),
  (470053, 470055),
  (470056, 470056),
  (470056, 470057),
  (470058, 470058),
  (470058, 470059),
  (470060, 470060),
  (470060, 470061),
  (470062, 470062),
  (470062, 470063),
  (470062, 470064),
  (470065, 470065),
  (470065, 470066),
  (470067, 470067),
  (470067, 470068),
  (470069, 470069),
  (470069, 470070),
  (470069, 470071),
  (470072, 470072),
  (470072, 470073),
  (470074, 470074),
  (470074, 470075),
  (470076, 470076),
  (470076, 470077),
  (470078, 470078),
  (470078, 470079),
  (470078, 470080),
  (470081, 470081),
  (470081, 470082),
  (470083, 470083),
  (470083, 470084),
  (470085, 470085),
  (470085, 470086),
  (470087, 470087),
  (470087, 470088),
  (470089, 470089),
  (470089, 470090),
  (470089, 470091),
  (470092, 470092),
  (470092, 470093),
  (470094, 470094),
  (470094, 470095),
  (470096, 470096),
  (470096, 470097);

INSERT IGNORE INTO conversation_pages (conversation_id, page, customText, stfFile, stfVariable, option_batch, animation) VALUES
  (3141, 1, '', 'epic_quest/krayt_skull/borvo_guard', 'npc_1_1', 470001, 0),
  (3141, 2, '', 'epic_quest/krayt_skull/borvo_guard', 'npc_2_1', 0, 0),
  (3141, 3, '', 'epic_quest/krayt_skull/borvo_guard', 'npc_3_1', 0, 0),
  (3141, 4, '', 'epic_quest/krayt_skull/borvo_guard', 'npc_4_1', 470004, 0),
  (3141, 5, '', 'epic_quest/krayt_skull/borvo_guard', 'npc_work_1', 470006, 0),
  (3141, 6, '', 'epic_quest/krayt_skull/borvo_guard', 'npc_failure_1', 0, 0),
  (3141, 7, '', 'epic_quest/krayt_skull/borvo_guard', 'npc_reward_1', 0, 0),
  (3141, 8, '', 'epic_quest/krayt_skull/borvo_guard', 'npc_1_2', 470008, 0),
  (3141, 9, '', 'epic_quest/krayt_skull/borvo_guard', 'npc_2_2', 0, 0),
  (3141, 10, '', 'epic_quest/krayt_skull/borvo_guard', 'npc_3_2', 0, 0),
  (3141, 11, '', 'epic_quest/krayt_skull/borvo_guard', 'npc_4_2', 470011, 0),
  (3141, 12, '', 'epic_quest/krayt_skull/borvo_guard', 'npc_work_2', 470013, 0),
  (3141, 13, '', 'epic_quest/krayt_skull/borvo_guard', 'npc_1_2', 470008, 0),
  (3141, 14, '', 'epic_quest/krayt_skull/borvo_guard', 'npc_reward_2', 0, 0),
  (3141, 15, '', 'epic_quest/krayt_skull/borvo_guard', 'notyet', 0, 0),
  (3141, 16, '', 'epic_quest/krayt_skull/borvo_guard', 'next', 0, 0),
  (3141, 17, '', 'epic_quest/krayt_skull/borvo_guard', 'notyet', 0, 0),
  (3141, 18, '', 'static_npc/default_dialog', 'quit_quest', 470015, 0),
  (3141, 19, '', 'static_npc/default_dialog', 'npc_quit', 0, 0),
  (3141, 20, '', 'static_npc/default_dialog', 'npc_continue', 0, 0),
  (3141, 21, '', 'epic_quest/krayt_skull/borvo_guard', 'notyet', 0, 0),
  (3141, 22, '', 'epic_quest/krayt_skull/borvo_guard', 'npc_backtowork_1', 0, 0),
  (3141, 23, '', 'epic_quest/krayt_skull/borvo_guard', 'npc_backtowork_2', 0, 0),
  (3141, 24, '', 'epic_quest/krayt_skull/borvo_guard', 'npc_reset_1', 0, 0),
  (3141, 25, '', 'epic_quest/krayt_skull/borvo_guard', 'npc_reset_2', 0, 0),
  (3142, 1, '', 'epic_quest/krayt_skull/corsec_captain', 'npc_1_1', 470017, 0),
  (3142, 2, '', 'epic_quest/krayt_skull/corsec_captain', 'npc_2_1', 0, 0),
  (3142, 3, '', 'epic_quest/krayt_skull/corsec_captain', 'npc_3_1', 0, 0),
  (3142, 4, '', 'epic_quest/krayt_skull/corsec_captain', 'npc_4_1', 470020, 0),
  (3142, 5, '', 'epic_quest/krayt_skull/corsec_captain', 'npc_work_1', 470022, 0),
  (3142, 6, '', 'epic_quest/krayt_skull/corsec_captain', 'npc_failure_1', 0, 0),
  (3142, 7, '', 'epic_quest/krayt_skull/corsec_captain', 'npc_reward_1', 0, 0),
  (3142, 8, '', 'epic_quest/krayt_skull/corsec_captain', 'npc_1_2', 470024, 0),
  (3142, 9, '', 'epic_quest/krayt_skull/corsec_captain', 'npc_2_2', 0, 0),
  (3142, 10, '', 'epic_quest/krayt_skull/corsec_captain', 'npc_3_2', 0, 0),
  (3142, 11, '', 'epic_quest/krayt_skull/corsec_captain', 'npc_4_2', 470027, 0),
  (3142, 12, '', 'epic_quest/krayt_skull/corsec_captain', 'npc_work_2', 470029, 0),
  (3142, 13, '', 'epic_quest/krayt_skull/corsec_captain', 'npc_failure_2', 0, 0),
  (3142, 14, '', 'epic_quest/krayt_skull/corsec_captain', 'npc_reward_2', 0, 0),
  (3142, 15, '', 'epic_quest/krayt_skull/corsec_captain', 'notyet', 0, 0),
  (3142, 16, '', 'epic_quest/krayt_skull/corsec_captain', 'next', 0, 0),
  (3142, 17, '', 'epic_quest/krayt_skull/corsec_captain', 'notyet', 0, 0),
  (3142, 18, '', 'static_npc/default_dialog', 'quit_quest', 470031, 0),
  (3142, 19, '', 'static_npc/default_dialog', 'npc_quit', 0, 0),
  (3142, 20, '', 'static_npc/default_dialog', 'npc_continue', 0, 0),
  (3142, 21, '', 'epic_quest/krayt_skull/corsec_captain', 'notyet', 0, 0),
  (3142, 22, '', 'epic_quest/krayt_skull/corsec_captain', 'npc_backtowork_1', 0, 0),
  (3142, 23, '', 'epic_quest/krayt_skull/corsec_captain', 'npc_backtowork_2', 0, 0),
  (3142, 24, '', 'epic_quest/krayt_skull/corsec_captain', 'npc_reset_1', 0, 0),
  (3142, 25, '', 'epic_quest/krayt_skull/corsec_captain', 'npc_reset_2', 0, 0),
  (3142, 26, '', 'epic_quest/krayt_skull/corsec_captain', 'notit_2', 470033, 0),
  (3143, 1, '', 'epic_quest/krayt_skull/borvo_the_hutt', 'npc_1_1', 470035, 0),
  (3143, 2, '', 'epic_quest/krayt_skull/borvo_the_hutt', 'npc_2_1', 0, 0),
  (3143, 3, '', 'epic_quest/krayt_skull/borvo_the_hutt', 'npc_3_1', 0, 0),
  (3143, 4, '', 'epic_quest/krayt_skull/borvo_the_hutt', 'npc_4_1', 470038, 0),
  (3143, 5, '', 'epic_quest/krayt_skull/borvo_the_hutt', 'npc_work_1', 470040, 0),
  (3143, 6, '', 'epic_quest/krayt_skull/borvo_the_hutt', 'npc_1_1', 470035, 0),
  (3143, 7, '', 'epic_quest/krayt_skull/borvo_the_hutt', 'npc_reward_1', 0, 0),
  (3143, 8, '', 'epic_quest/krayt_skull/borvo_the_hutt', 'npc_1_2', 470042, 0),
  (3143, 9, '', 'epic_quest/krayt_skull/borvo_the_hutt', 'npc_2_2', 0, 0),
  (3143, 10, '', 'epic_quest/krayt_skull/borvo_the_hutt', 'npc_3_2', 0, 0),
  (3143, 11, '', 'epic_quest/krayt_skull/borvo_the_hutt', 'npc_4_2', 470045, 0),
  (3143, 12, '', 'epic_quest/krayt_skull/borvo_the_hutt', 'npc_work_2', 470047, 0),
  (3143, 13, '', 'epic_quest/krayt_skull/borvo_the_hutt', 'npc_1_2', 470042, 0),
  (3143, 14, '', 'epic_quest/krayt_skull/borvo_the_hutt', 'npc_reward_2', 0, 0),
  (3143, 15, '', 'epic_quest/krayt_skull/borvo_the_hutt', 'notyet', 0, 0),
  (3143, 16, '', 'epic_quest/krayt_skull/borvo_the_hutt', 'next', 0, 0),
  (3143, 17, '', 'epic_quest/krayt_skull/borvo_the_hutt', 'notyet', 0, 0),
  (3143, 18, '', 'static_npc/default_dialog', 'quit_quest', 470049, 0),
  (3143, 19, '', 'static_npc/default_dialog', 'npc_quit', 0, 0),
  (3143, 20, '', 'static_npc/default_dialog', 'npc_continue', 0, 0),
  (3143, 21, '', 'epic_quest/krayt_skull/borvo_the_hutt', 'notyet', 0, 0),
  (3143, 22, '', 'epic_quest/krayt_skull/borvo_the_hutt', 'npc_backtowork_1', 0, 0),
  (3143, 23, '', 'epic_quest/krayt_skull/borvo_the_hutt', 'npc_backtowork_2', 0, 0),
  (3143, 24, '', 'epic_quest/krayt_skull/borvo_the_hutt', 'npc_reset_1', 0, 0),
  (3143, 25, '', 'epic_quest/krayt_skull/borvo_the_hutt', 'npc_reset_2', 0, 0),
  (3143, 26, '', 'epic_quest/krayt_skull/borvo_the_hutt', 'notit_2', 470051, 0),
  (3144, 1, '', 'epic_quest/krayt_skull/huff_guard', 'npc_1_1', 470053, 0),
  (3144, 2, '', 'epic_quest/krayt_skull/huff_guard', 'npc_2_1', 0, 0),
  (3144, 3, '', 'epic_quest/krayt_skull/huff_guard', 'npc_3_1', 0, 0),
  (3144, 4, '', 'epic_quest/krayt_skull/huff_guard', 'npc_4_1', 470056, 0),
  (3144, 5, '', 'epic_quest/krayt_skull/huff_guard', 'npc_work_1', 470058, 0),
  (3144, 6, '', 'epic_quest/krayt_skull/huff_guard', 'npc_failure_1', 0, 0),
  (3144, 7, '', 'epic_quest/krayt_skull/huff_guard', 'npc_reward_1', 0, 0),
  (3144, 8, '', 'epic_quest/krayt_skull/huff_guard', 'notyet', 0, 0),
  (3144, 9, '', 'epic_quest/krayt_skull/huff_guard', 'next', 0, 0),
  (3144, 10, '', 'epic_quest/krayt_skull/huff_guard', 'notyet', 0, 0),
  (3144, 11, '', 'static_npc/default_dialog', 'quit_quest', 470060, 0),
  (3144, 12, '', 'static_npc/default_dialog', 'npc_quit', 0, 0),
  (3144, 13, '', 'static_npc/default_dialog', 'npc_continue', 0, 0),
  (3144, 14, '', 'epic_quest/krayt_skull/huff_guard', 'notyet', 0, 0),
  (3144, 15, '', 'epic_quest/krayt_skull/huff_guard', 'npc_backtowork_1', 0, 0),
  (3144, 16, '', 'epic_quest/krayt_skull/huff_guard', 'npc_reset_1', 0, 0),
  (3145, 1, '', 'epic_quest/krayt_skull/huff_darklighter', 'npc_1_1', 470062, 0),
  (3145, 2, '', 'epic_quest/krayt_skull/huff_darklighter', 'npc_2_1', 0, 0),
  (3145, 3, '', 'epic_quest/krayt_skull/huff_darklighter', 'npc_3_1', 0, 0),
  (3145, 4, '', 'epic_quest/krayt_skull/huff_darklighter', 'npc_4_1', 470065, 0),
  (3145, 5, '', 'epic_quest/krayt_skull/huff_darklighter', 'npc_work_1', 470067, 0),
  (3145, 6, '', 'epic_quest/krayt_skull/huff_darklighter', 'npc_failure_1', 0, 0),
  (3145, 7, '', 'epic_quest/krayt_skull/huff_darklighter', 'npc_reward_1', 0, 0),
  (3145, 8, '', 'epic_quest/krayt_skull/huff_darklighter', 'npc_1_2', 470069, 0),
  (3145, 9, '', 'epic_quest/krayt_skull/huff_darklighter', 'npc_2_2', 0, 0),
  (3145, 10, '', 'epic_quest/krayt_skull/huff_darklighter', 'npc_3_2', 0, 0),
  (3145, 11, '', 'epic_quest/krayt_skull/huff_darklighter', 'npc_4_2', 470072, 0),
  (3145, 12, '', 'epic_quest/krayt_skull/huff_darklighter', 'npc_work_2', 470074, 0),
  (3145, 13, '', 'epic_quest/krayt_skull/huff_darklighter', 'npc_failure_2', 0, 0),
  (3145, 14, '', 'epic_quest/krayt_skull/huff_darklighter', 'npc_reward_2', 0, 0),
  (3145, 15, '', 'epic_quest/krayt_skull/huff_darklighter', 'notyet', 0, 0),
  (3145, 16, '', 'epic_quest/krayt_skull/huff_darklighter', 'next', 0, 0),
  (3145, 17, '', 'epic_quest/krayt_skull/huff_darklighter', 'notyet', 0, 0),
  (3145, 18, '', 'static_npc/default_dialog', 'quit_quest', 470076, 0),
  (3145, 19, '', 'static_npc/default_dialog', 'npc_quit', 0, 0),
  (3145, 20, '', 'static_npc/default_dialog', 'npc_continue', 0, 0),
  (3145, 21, '', 'epic_quest/krayt_skull/huff_darklighter', 'notyet', 0, 0),
  (3145, 22, '', 'epic_quest/krayt_skull/huff_darklighter', 'npc_backtowork_1', 0, 0),
  (3145, 23, '', 'epic_quest/krayt_skull/huff_darklighter', 'npc_backtowork_2', 0, 0),
  (3145, 24, '', 'epic_quest/krayt_skull/huff_darklighter', 'npc_reset_1', 0, 0),
  (3145, 25, '', 'epic_quest/krayt_skull/huff_darklighter', 'npc_reset_2', 0, 0),
  (3146, 1, '', 'spawning/static_npc/tato_zicx_jowir', 'npc_1_1', 470078, 0),
  (3146, 2, '', 'spawning/static_npc/tato_zicx_jowir', 'npc_2_1', 0, 0),
  (3146, 3, '', 'spawning/static_npc/tato_zicx_jowir', 'npc_3_1', 0, 0),
  (3146, 4, '', 'spawning/static_npc/tato_zicx_jowir', 'npc_4_1', 470081, 0),
  (3146, 5, '', 'spawning/static_npc/tato_zicx_jowir', 'npc_work_1', 470083, 0),
  (3146, 6, '', 'spawning/static_npc/tato_zicx_jowir', 'npc_failure_1', 0, 0),
  (3146, 7, '', 'spawning/static_npc/tato_zicx_jowir', 'npc_reward_1', 0, 0),
  (3146, 8, '', 'spawning/static_npc/tato_zicx_jowir', 'notyet', 0, 0),
  (3146, 9, '', 'spawning/static_npc/tato_zicx_jowir', 'next', 0, 0),
  (3146, 10, '', 'spawning/static_npc/tato_zicx_jowir', 'notyet', 0, 0),
  (3146, 11, '', 'static_npc/default_dialog', 'quit_quest', 470085, 0),
  (3146, 12, '', 'static_npc/default_dialog', 'npc_quit', 0, 0),
  (3146, 13, '', 'static_npc/default_dialog', 'npc_continue', 0, 0),
  (3146, 14, '', 'spawning/static_npc/tato_zicx_jowir', 'notyet', 0, 0),
  (3146, 15, '', 'spawning/static_npc/tato_zicx_jowir', 'npc_backtowork_1', 0, 0),
  (3146, 16, '', 'spawning/static_npc/tato_zicx_jowir', 'npc_reset', 0, 0),
  (3146, 17, '', 'spawning/static_npc/tato_zicx_jowir', 'notit_1', 470087, 0),
  (3147, 1, '', 'spawning/static_npc/tato_zicx_palu', 'npc_1_1', 470089, 0),
  (3147, 2, '', 'spawning/static_npc/tato_zicx_palu', 'npc_2_1', 0, 0),
  (3147, 3, '', 'spawning/static_npc/tato_zicx_palu', 'npc_3_1', 0, 0),
  (3147, 4, '', 'spawning/static_npc/tato_zicx_palu', 'npc_4_1', 470092, 0),
  (3147, 5, '', 'spawning/static_npc/tato_zicx_palu', 'npc_work_1', 470094, 0),
  (3147, 6, '', 'spawning/static_npc/tato_zicx_palu', 'npc_failure_1', 0, 0),
  (3147, 7, '', 'spawning/static_npc/tato_zicx_palu', 'npc_reward_1', 0, 0),
  (3147, 8, '', 'spawning/static_npc/tato_zicx_palu', 'notyet', 0, 0),
  (3147, 9, '', 'spawning/static_npc/tato_zicx_palu', 'next', 0, 0),
  (3147, 10, '', 'spawning/static_npc/tato_zicx_palu', 'notyet', 0, 0),
  (3147, 11, '', 'static_npc/default_dialog', 'quit_quest', 470096, 0),
  (3147, 12, '', 'static_npc/default_dialog', 'npc_quit', 0, 0),
  (3147, 13, '', 'static_npc/default_dialog', 'npc_continue', 0, 0),
  (3147, 14, '', 'spawning/static_npc/tato_zicx_palu', 'notyet', 0, 0),
  (3147, 15, '', 'spawning/static_npc/tato_zicx_palu', 'npc_backtowork_1', 0, 0),
  (3147, 16, '', 'spawning/static_npc/tato_zicx_palu', 'npc_reset', 0, 0);

INSERT IGNORE INTO conversations (id, description) VALUES
  (3161, 'the Zicx bug bomb: goru');

INSERT IGNORE INTO conversation_options (id, customText, stf_file, stf_variable, event, pageLink) VALUES
  (475001, '', 'epic_quest/zicx_bug_bomb/rori_goru_rainstealer', 'what_thugs', 0, 2),
  (475002, '', 'epic_quest/zicx_bug_bomb/rori_goru_rainstealer', 'make_me_a_bomb', 0, 3),
  (475003, '', 'epic_quest/zicx_bug_bomb/rori_goru_rainstealer', 'just_passing', 0, 4),
  (475004, '', 'epic_quest/zicx_bug_bomb/rori_goru_rainstealer', 'make_me_a_bomb', 0, 3),
  (475005, '', 'epic_quest/zicx_bug_bomb/rori_goru_rainstealer', 'just_passing', 0, 4),
  (475006, '', 'epic_quest/zicx_bug_bomb/rori_goru_rainstealer', 'where_is_jowir', 0, 5),
  (475007, '', 'epic_quest/zicx_bug_bomb/rori_goru_rainstealer', 'sarlacc_bile', 0, 6),
  (475008, '', 'epic_quest/zicx_bug_bomb/rori_goru_rainstealer', 'on_my_way', 301, 7),
  (475009, '', 'epic_quest/zicx_bug_bomb/rori_goru_rainstealer', 'what_weapon', 0, 8),
  (475010, '', 'epic_quest/zicx_bug_bomb/rori_goru_rainstealer', 'sounds_good', 301, 9),
  (475011, '', 'epic_quest/zicx_bug_bomb/rori_goru_rainstealer', 'still_passing', 0, 10),
  (475012, '', 'epic_quest/zicx_bug_bomb/rori_goru_rainstealer', 'sarlacc_bile', 0, 6),
  (475013, '', 'epic_quest/zicx_bug_bomb/rori_goru_rainstealer', 'on_my_way', 301, 7),
  (475014, '', 'epic_quest/zicx_bug_bomb/rori_goru_rainstealer', 'where_is_jowir', 0, 5),
  (475015, '', 'epic_quest/zicx_bug_bomb/rori_goru_rainstealer', 'on_my_way', 301, 7),
  (475016, '', 'epic_quest/zicx_bug_bomb/rori_goru_rainstealer', 'sounds_good', 301, 9),
  (475017, '', 'epic_quest/zicx_bug_bomb/rori_goru_rainstealer', 'no_thanks', 0, 12),
  (475018, '', 'epic_quest/zicx_bug_bomb/rori_goru_rainstealer', 'yes_please', 0, 3),
  (475019, '', 'epic_quest/zicx_bug_bomb/rori_goru_rainstealer', 'no_thanks', 0, 12),
  (475020, '', 'epic_quest/zicx_bug_bomb/rori_goru_rainstealer', 'need_more_time', 0, 21),
  (475021, '', 'epic_quest/zicx_bug_bomb/rori_goru_rainstealer', 'need_help', 0, 22),
  (475022, '', 'epic_quest/zicx_bug_bomb/rori_goru_rainstealer', 'i_quit', 302, 23),
  (475023, '', 'epic_quest/zicx_bug_bomb/rori_goru_rainstealer', 'where_is_jowir', 0, 25),
  (475024, '', 'epic_quest/zicx_bug_bomb/rori_goru_rainstealer', 'sarlacc_bile', 0, 26),
  (475025, '', 'epic_quest/zicx_bug_bomb/rori_goru_rainstealer', 'sarlacc_bile', 0, 26),
  (475026, '', 'epic_quest/zicx_bug_bomb/rori_goru_rainstealer', 'where_is_jowir', 0, 25),
  (475027, '', 'epic_quest/zicx_bug_bomb/rori_goru_rainstealer', 'ill_get_bile', 0, 21),
  (475028, '', 'epic_quest/zicx_bug_bomb/rori_goru_rainstealer', 'sarlacc_bile', 0, 26),
  (475029, '', 'epic_quest/zicx_bug_bomb/rori_goru_rainstealer', 'ill_get_bugs', 0, 21),
  (475030, '', 'epic_quest/zicx_bug_bomb/rori_goru_rainstealer', 'where_is_jowir', 0, 25),
  (475031, '', 'epic_quest/zicx_bug_bomb/rori_goru_rainstealer', 'ill_get_bile', 0, 21),
  (475032, '', 'epic_quest/zicx_bug_bomb/rori_goru_rainstealer', 'sarlacc_bile', 0, 26),
  (475033, '', 'epic_quest/zicx_bug_bomb/rori_goru_rainstealer', 'i_quit', 302, 23),
  (475034, '', 'epic_quest/zicx_bug_bomb/rori_goru_rainstealer', 'ill_get_bugs', 0, 21),
  (475035, '', 'epic_quest/zicx_bug_bomb/rori_goru_rainstealer', 'where_is_jowir', 0, 25),
  (475036, '', 'epic_quest/zicx_bug_bomb/rori_goru_rainstealer', 'i_quit', 302, 23),
  (475037, '', 'epic_quest/zicx_bug_bomb/rori_goru_rainstealer', 'gimme_the_bomb', 303, 42);

INSERT IGNORE INTO conversation_option_batches (id, option_id) VALUES
  (475001, 475001),
  (475001, 475002),
  (475001, 475003),
  (475002, 475004),
  (475002, 475005),
  (475003, 475006),
  (475003, 475007),
  (475003, 475008),
  (475004, 475009),
  (475004, 475010),
  (475004, 475011),
  (475005, 475012),
  (475005, 475013),
  (475006, 475014),
  (475006, 475015),
  (475007, 475016),
  (475007, 475017),
  (475008, 475018),
  (475008, 475019),
  (475009, 475020),
  (475009, 475021),
  (475009, 475022),
  (475010, 475023),
  (475010, 475024),
  (475011, 475025),
  (475012, 475026),
  (475013, 475027),
  (475013, 475028),
  (475014, 475029),
  (475014, 475030),
  (475015, 475031),
  (475015, 475032),
  (475015, 475033),
  (475016, 475034),
  (475016, 475035),
  (475016, 475036),
  (475017, 475037);

INSERT IGNORE INTO conversation_pages (conversation_id, page, customText, stfFile, stfVariable, option_batch, animation) VALUES
  (3161, 1, '', 'epic_quest/zicx_bug_bomb/rori_goru_rainstealer', 'omg_dont_kill_me', 475001, 0),
  (3161, 2, '', 'epic_quest/zicx_bug_bomb/rori_goru_rainstealer', 'all_thugs', 475002, 0),
  (3161, 3, '', 'epic_quest/zicx_bug_bomb/rori_goru_rainstealer', 'bombs_are_cool', 475003, 0),
  (3161, 4, '', 'epic_quest/zicx_bug_bomb/rori_goru_rainstealer', 'dont_tell_anyone', 475004, 0),
  (3161, 5, '', 'epic_quest/zicx_bug_bomb/rori_goru_rainstealer', 'in_wayfar', 475005, 0),
  (3161, 6, '', 'epic_quest/zicx_bug_bomb/rori_goru_rainstealer', 'no_idea', 475006, 0),
  (3161, 7, '', 'epic_quest/zicx_bug_bomb/rori_goru_rainstealer', 'good_luck', 0, 0),
  (3161, 8, '', 'epic_quest/zicx_bug_bomb/rori_goru_rainstealer', 'zicx_bomb', 475007, 0),
  (3161, 9, '', 'epic_quest/zicx_bug_bomb/rori_goru_rainstealer', 'see_jowir', 0, 0),
  (3161, 10, '', 'epic_quest/zicx_bug_bomb/rori_goru_rainstealer', 'dont_say_nothing', 0, 0),
  (3161, 11, '', 'epic_quest/zicx_bug_bomb/rori_goru_rainstealer', 'change_your_mind', 475008, 0),
  (3161, 12, '', 'epic_quest/zicx_bug_bomb/rori_goru_rainstealer', 'go_away_then', 0, 0),
  (3161, 20, '', 'epic_quest/zicx_bug_bomb/rori_goru_rainstealer', 'are_you_done', 475009, 0),
  (3161, 21, '', 'epic_quest/zicx_bug_bomb/rori_goru_rainstealer', 'hurry_up', 0, 0),
  (3161, 22, '', 'epic_quest/zicx_bug_bomb/rori_goru_rainstealer', 'more_info', 475010, 0),
  (3161, 23, '', 'epic_quest/zicx_bug_bomb/rori_goru_rainstealer', 'fine_quit_then', 0, 0),
  (3161, 24, '', 'epic_quest/zicx_bug_bomb/rori_goru_rainstealer', 'what_is_this', 0, 0),
  (3161, 25, '', 'epic_quest/zicx_bug_bomb/rori_goru_rainstealer', 'in_wayfar', 475011, 0),
  (3161, 26, '', 'epic_quest/zicx_bug_bomb/rori_goru_rainstealer', 'no_idea', 475012, 0),
  (3161, 30, '', 'epic_quest/zicx_bug_bomb/rori_goru_rainstealer', 'bring_me_the_bile', 475013, 0),
  (3161, 31, '', 'epic_quest/zicx_bug_bomb/rori_goru_rainstealer', 'bring_me_the_bugs', 475014, 0),
  (3161, 32, '', 'epic_quest/zicx_bug_bomb/rori_goru_rainstealer', 'get_the_bile', 475015, 0),
  (3161, 33, '', 'epic_quest/zicx_bug_bomb/rori_goru_rainstealer', 'get_the_bugs', 475016, 0),
  (3161, 40, '', 'epic_quest/zicx_bug_bomb/rori_goru_rainstealer', 'give_a_minute', 0, 0),
  (3161, 41, '', 'epic_quest/zicx_bug_bomb/rori_goru_rainstealer', 'good_work', 475017, 0),
  (3161, 42, '', 'epic_quest/zicx_bug_bomb/rori_goru_rainstealer', 'heres_your_bomb', 0, 0),
  (3161, 43, '', 'epic_quest/zicx_bug_bomb/rori_goru_rainstealer', 'please_begone', 0, 0);

-- where they stand: the number of who was there already stays
INSERT IGNORE INTO persistent_npcs (id, parentId, family, type, firstName, lastName, posture, moodId, state, cl, faction, oX, oY, oZ, oW, x, y, z, planet_id, stf_variable_id, stf_file_id, scale) VALUES
  (47513170001, 119, 13, 'object/mobile/shared_dressed_borvos_soldier.iff', 'Borvo''s', 'guard', 0, 0, 0, 1, 1, 0, 0.7071, 0, 0.7071, -24.9, -0.9, 2.6, 5, 'commoner', 'mob/creature_names', 1),
  (47513170003, 1855463, 13, 'object/mobile/shared_dressed_corsec_captain_human_male_01.iff', 'Thale', 'Dustrunner', 0, 0, 0, 1, 1, 0, 0.0, 0, 1.0, 0, 3.1, -10, 0, 'commoner', 'mob/creature_names', 1),
  (47513170005, 0, 13, 'object/mobile/shared_dressed_mercenary_messanger_hum_m.iff', 'Huff''s', 'guard', 0, 0, 0, 1, 1, 0, 0.0, 0, 1.0, -693, 5, -6732, 8, 'commoner', 'mob/creature_names', 1),
  (47513170007, 1845354, 13, 'object/mobile/shared_huff_darklighter.iff', 'Huff', 'Darklighter', 0, 0, 0, 1, 1, 0, 0.7071, 0, 0.7071, 3.2, 0.5, -2.5, 8, 'commoner', 'mob/creature_names', 1),
  (47513170009, 0, 13, 'object/mobile/shared_dressed_jowir_arlensa.iff', 'Jowir', 'Ar''Lensa', 0, 0, 0, 1, 1, 0, 1.0, 0, 0.0, -5249, 75, -6551, 8, 'commoner', 'mob/creature_names', 1);

UPDATE persistent_npcs SET family = 13 WHERE id IN (47513082001, 47513077001, 47513083405);

DELETE v FROM persistent_npc_attributes v INNER JOIN attributes a ON (a.id = v.attribute_id AND a.name = 'no_chat') WHERE v.npc_id IN (47513082001, 47513077001, 47513083405);

INSERT INTO persistent_npc_attributes (npc_id, attribute_id, value, `order`)
  SELECT v.owner, a.id, v.value, 0 FROM (
    SELECT 47513170001 AS owner, 'base_conversation' AS name, '3141' AS value
    UNION ALL SELECT 47513170003, 'base_conversation', '3142'
    UNION ALL SELECT 47513082001, 'base_conversation', '3143'
    UNION ALL SELECT 47513170005, 'base_conversation', '3144'
    UNION ALL SELECT 47513170007, 'base_conversation', '3145'
    UNION ALL SELECT 47513170009, 'base_conversation', '3146'
    UNION ALL SELECT 47513077001, 'base_conversation', '3147'
    UNION ALL SELECT 47513083405, 'base_conversation', '3161'
    UNION ALL SELECT 47513170001, 'quest_sign', '1'
    UNION ALL SELECT 47513170003, 'quest_sign', '1'
    UNION ALL SELECT 47513082001, 'quest_sign', '1'
    UNION ALL SELECT 47513170005, 'quest_sign', '1'
    UNION ALL SELECT 47513170007, 'quest_sign', '1'
    UNION ALL SELECT 47513170009, 'quest_sign', '1'
    UNION ALL SELECT 47513077001, 'quest_sign', '1'
    UNION ALL SELECT 47513083405, 'quest_sign', '1'
  ) v INNER JOIN attributes a ON (a.name = v.name)
  WHERE NOT EXISTS (SELECT 1 FROM persistent_npc_attributes t WHERE t.npc_id = v.owner AND t.attribute_id = a.id);

-- the jobs and what they pay
INSERT IGNORE INTO quest_series (series, planet_id, faction, standing, building_id, x, y, z, home_name, keeper_conversation, done_message, members, keeper_partly, keeper_stranger, single, needs, nearest, furthest, keeper_quest, keeper_over) VALUES
  ('borvo', 5, '', 0, 108, 4875, 3.8, -4591, 'Borvo the Hutt', 0, 'static_completion_message', 0, 0, 0, 1, '', 500, 1100, '', 0),
  ('huff', 8, '', 0, 1845352, -698, 5, -6749, 'Huff Darklighter', 0, 'static_completion_message', 0, 0, 0, 1, 'borvo', 500, 1100, '', 0),
  ('zicx_jowir', 8, '', 0, 47513170009, -5249, 75, -6551, 'Jowir Ar''Lensa', 0, 'static_completion_message', 0, 0, 0, 1, '', 300, 700, '', 0),
  ('zicx_palu', 8, '', 0, 47513077001, -5049, 75, -6585, 'Palu Zerk', 0, 'static_completion_message', 0, 0, 0, 1, 'zicx_jowir', 300, 700, '', 0);

INSERT IGNORE INTO quest_givers (giver_id, series, place, conversation_id, text_file, planet_id, building_id, x, y, z, home_name) VALUES
  (1901, 'borvo', 1, 3141, 'epic_quest/krayt_skull/borvo_guard', 5, 0, 0, 0, 0, ''),
  (1902, 'borvo', 2, 3142, 'epic_quest/krayt_skull/corsec_captain', 0, 1855460, -210, 28, -4580, 'CorSec Captain'),
  (1903, 'borvo', 3, 3143, 'epic_quest/krayt_skull/borvo_the_hutt', 5, 0, 0, 0, 0, ''),
  (1904, 'huff', 1, 3144, 'epic_quest/krayt_skull/huff_guard', 8, 0, 0, 0, 0, ''),
  (1905, 'huff', 2, 3145, 'epic_quest/krayt_skull/huff_darklighter', 8, 0, 0, 0, 0, ''),
  (1906, 'zicx_jowir', 1, 3146, 'spawning/static_npc/tato_zicx_jowir', 8, 0, 0, 0, 0, ''),
  (1907, 'zicx_palu', 1, 3147, 'spawning/static_npc/tato_zicx_palu', 8, 0, 0, 0, 0, '');

INSERT IGNORE INTO quest_giver_wants (giver_id, item_family, item_type, takes) VALUES
  (1902, 9, 10112, 1),
  (1903, 9, 10111, 1),
  (1904, 10, 10120, 0),
  (1905, 10, 10120, 1),
  (1906, 9, 10116, 1);

INSERT IGNORE INTO quest_definitions (quest_id, name) VALUES
  (13041, 'borvo_guard_1'),
  (13042, 'borvo_guard_2'),
  (13043, 'borvo_captain_1'),
  (13044, 'borvo_captain_2'),
  (13045, 'borvo_borvo_1'),
  (13046, 'borvo_borvo_2'),
  (13047, 'huff_huff_guard_1'),
  (13048, 'huff_huff_1'),
  (13049, 'huff_huff_2'),
  (13050, 'zicx_jowir_jowir_1'),
  (13051, 'zicx_palu_palu_1'),
  (13061, 'zicx_bomb');

INSERT IGNORE INTO quest_jobs (quest_id, giver_id, number, kind, target, target_name, helper, helpers, all_die, speaks, stranger, brings_family, brings_type, carries_family, carries_type, waypoint, seconds, other, others, waits, not_it, not_it_page, says_arrived, back, more, at_x, at_z) VALUES
  (13041, 1901, 1, 'escort', 25801, 'Dagorel', 0, 0, 0, 1, 'dontknowyou_1', 0, 0, 0, 0, 'Dagorel', 0, 0, 0, 0, '', 0, 0, 'Borvo the Hutt', 0, NULL, NULL),
  (13042, 1901, 2, 'kill', 25802, 'Frangee', 0, 0, 0, 1, '', 0, 0, 0, 0, 'Frangee', 0, 0, 0, 0, '', 0, 0, 'Borvo the Hutt', 0, NULL, NULL),
  (13043, 1902, 1, 'kill', 25803, 'Aldalad', 0, 0, 0, 1, '', 0, 0, 0, 0, 'Aldalad', 0, 0, 0, 0, '', 0, 0, 'CorSec Captain', 0, NULL, NULL),
  (13044, 1902, 2, 'take', 25804, 'Detective Maerzen', 10209, 2, 0, 1, '', 9, 10111, 0, 0, 'Detective Maerzen', 0, 0, 0, 0, '', 26, 0, 'CorSec Captain', 0, NULL, NULL),
  (13045, 1903, 1, 'kill', 25805, 'Imperial hunters', 12110, 3, 1, 1, '', 0, 0, 0, 0, 'Imperial hunters', 0, 0, 0, 0, '', 0, 0, 'Borvo the Hutt', 0, NULL, NULL),
  (13046, 1903, 2, 'take', 25806, 'Borvo''s old partner', 0, 0, 0, 1, '', 9, 10114, 0, 0, 'Borvo''s old partner', 0, 0, 0, 0, '', 26, 0, 'Borvo the Hutt', 0, NULL, NULL),
  (13047, 1904, 1, 'deliver', 25807, 'Mr. Darklighter''s friend', 0, 0, 0, 1, 'dontknowyou_1', 0, 0, 9, 10113, 'Mr. Darklighter''s friend', 0, 0, 0, 0, 'gotowork', 0, 0, 'Huff Darklighter', 0, NULL, NULL),
  (13048, 1905, 1, 'escort', 25808, 'Huff''s niece', 0, 0, 0, 1, 'dontknowyou_1', 0, 0, 0, 0, 'Huff''s niece', 0, 0, 0, 0, '', 0, 0, 'Huff Darklighter', 0, NULL, NULL),
  (13049, 1905, 2, 'kill', 25809, 'Jabba''s slaver', 0, 0, 0, 1, '', 0, 0, 0, 0, 'Jabba''s slaver', 0, 0, 0, 0, '', 0, 0, 'Huff Darklighter', 0, NULL, NULL),
  (13050, 1906, 1, 'take', 25810, 'Valarian''s thieves', 10028, 2, 0, 1, '', 9, 10119, 0, 0, '@spawning/static_npc/tato_zicx_jowir:waypoint_name_1', 0, 7043, 2, 0, '', 17, 0, '@spawning/static_npc/tato_zicx_jowir:return_waypoint_name_1', 0, NULL, NULL),
  (13051, 1907, 1, 'escort', 25811, 'Feinu', 10027, 1, 0, 1, 'dontknowyou_1', 0, 0, 0, 0, '@spawning/static_npc/tato_zicx_palu:waypoint_name_1', 0, 7046, 3, 0, '', 0, 1, '@spawning/static_npc/tato_zicx_palu:return_waypoint_name_1', 1, NULL, NULL);

INSERT IGNORE INTO quest_rewards (quest_id, step, place, kind, what, item_family, item_type, amount) VALUES
  (13041, 2, 0, 'credits', '', 0, 0, 100),
  (13042, 2, 10, 'item', '', 9, 10112, 1),
  (13044, 2, 10, 'item', '', 9, 10111, 1),
  (13045, 2, 0, 'credits', '', 0, 0, 100),
  (13046, 2, 10, 'item', '', 10, 10120, 1),
  (13048, 2, 0, 'credits', '', 0, 0, 500),
  (13049, 2, 10, 'item', '', 9, 10115, 1),
  (13050, 2, 0, 'credits', '', 0, 0, 100),
  (13050, 2, 10, 'item', '', 9, 10117, 1),
  (13051, 2, 0, 'credits', '', 0, 0, 100),
  (13051, 2, 10, 'item', '', 7, 934, 1),
  (13061, 2, 0, 'item', '', 10, 2750, 1);

INSERT INTO config_zone_scripts (planet_id, file, priority)
  SELECT 6, 'script/quests/zicx/bomb.cs', 0 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM config_zone_scripts WHERE planet_id = 6 AND file = 'script/quests/zicx/bomb.cs');

INSERT INTO config_zone_scripts (planet_id, file, priority)
  SELECT 8, 'script/quests/zicx/bomb.cs', 0 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM config_zone_scripts WHERE planet_id = 8 AND file = 'script/quests/zicx/bomb.cs');

