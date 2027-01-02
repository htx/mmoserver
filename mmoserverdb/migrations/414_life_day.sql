-- Life Day, as the Wookiees of December 2004 celebrated it (docs/LIFE_DAY.md), written by tools/reference/life_day_sql.py: edit that, not this. Who they are, what
-- they say (keys of the client's texts), the gifts, and when it is. data/script/quests/life_day does the rest.
--
-- Safe to run twice; without it nobody celebrates.
USE swganh;

CREATE TABLE IF NOT EXISTS life_day_settings (
  name VARCHAR(32) NOT NULL PRIMARY KEY,
  value VARCHAR(32) NOT NULL,
  source VARCHAR(255) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci COMMENT='read every ten minutes';

INSERT IGNORE INTO life_day_settings (name, value, source) VALUES
  ('from', '12-15', 'update notes of 15 December 2004; month and day'),
  ('until', '01-07', 'early January 2005: players'' guide; the same day as from: all year'),
  ('account_days', '30', 'client: a part of our community for at least thirty cycles');

-- things
INSERT IGNORE INTO item_types (id, object_string, stf_name, stf_file, stf_detail_name, stf_detail_file, bazaar_category, equipSlots, equipRestrictions, complete, b_isSitable, container) VALUES
  (10201, 'object/tangible/loot/quest/shared_lifeday_orb.iff', 'lifeday_orb', 'wearables_name', 'lifeday_orb', 'wearables_detail', 8205, '0', 0, 'No', 0, 0);

INSERT IGNORE INTO item_family_attribute_defaults (item_type_id, attribute_id, family_id, attribute_value, attribute_value_max, attribute_order, attribute_type)
  SELECT v.id, a.id, 9, v.value, '', IF(a.name = 'volume', 3, 5), 0 FROM (
    SELECT 10201 AS id, 'volume' AS name, '1' AS value
    UNION ALL SELECT 10201, 'original_name', '@wearables_name:lifeday_orb'
  ) v INNER JOIN attributes a ON (a.name = v.name);

-- pictures are furniture
INSERT IGNORE INTO item_types (id, object_string, stf_name, stf_file, stf_detail_name, stf_detail_file, bazaar_category, equipSlots, equipRestrictions, complete, b_isSitable, container) VALUES
  (10202, 'object/tangible/painting/shared_painting_trees_s01.iff', 'painting_trees_s01', 'frn_n', 'painting_trees_s01', 'frn_d', 8203, '0', 0, 'No', 0, 0),
  (10203, 'object/tangible/painting/shared_painting_wookiee_f.iff', 'painting_wookiee_f', 'frn_n', 'painting_wookiee_f', 'frn_d', 8203, '0', 0, 'No', 0, 0),
  (10204, 'object/tangible/painting/shared_painting_wookiee_m.iff', 'painting_wookiee_m', 'frn_n', 'painting_wookiee_m', 'frn_d', 8203, '0', 0, 'No', 0, 0);

INSERT IGNORE INTO item_family_attribute_defaults (item_type_id, attribute_id, family_id, attribute_value, attribute_value_max, attribute_order, attribute_type)
  SELECT v.id, a.id, 5, v.value, '', IF(a.name = 'volume', 3, 5), 0 FROM (
    SELECT 10202 AS id, 'volume' AS name, '1' AS value
    UNION ALL SELECT 10202, 'original_name', '@frn_n:painting_trees_s01'
    UNION ALL SELECT 10203, 'volume', '1'
    UNION ALL SELECT 10203, 'original_name', '@frn_n:painting_wookiee_f'
    UNION ALL SELECT 10204, 'volume', '1'
    UNION ALL SELECT 10204, 'original_name', '@frn_n:painting_wookiee_m'
  ) v INNER JOIN attributes a ON (a.name = v.name);

DROP TEMPORARY TABLE IF EXISTS giver_people;
CREATE TEMPORARY TABLE giver_people (id BIGINT PRIMARY KEY, base BIGINT, model VARCHAR(128), name VARCHAR(64), level INT, ham_min INT, ham_max INT, damage_min INT, damage_max INT, xp INT, grp VARCHAR(64)) DEFAULT CHARSET=utf8;
INSERT INTO giver_people VALUES
  (25881, 12109, 'object/mobile/shared_wookiee_lifeday_male1.iff', NULL, 10, 3000, 3000, 100, 110, 361, NULL),
  (25882, 12109, 'object/mobile/shared_wookiee_lifeday_elder.iff', NULL, 10, 3000, 3000, 100, 110, 361, NULL),
  (25883, 12109, 'object/mobile/shared_wookiee_lifeday_female1.iff', NULL, 10, 3000, 3000, 100, 110, 361, NULL),
  (25884, 12109, 'object/mobile/shared_wookiee_lifeday_male2.iff', NULL, 10, 3000, 3000, 100, 110, 361, NULL),
  (25885, 12109, 'object/mobile/shared_wookiee_lifeday_female2.iff', NULL, 10, 3000, 3000, 100, 110, 361, NULL);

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

INSERT INTO non_persistent_npc_attributes (npc_id, attribute_id, value, `order`)
  SELECT v.owner, a.id, v.value, 0 FROM (
    SELECT 25881 AS owner, 'base_conversation' AS name, '3191' AS value
    UNION ALL SELECT 25882, 'base_conversation', '3192'
    UNION ALL SELECT 25883, 'base_conversation', '3193'
    UNION ALL SELECT 25884, 'base_conversation', '3194'
    UNION ALL SELECT 25885, 'base_conversation', '3195'
  ) v INNER JOIN attributes a ON (a.name = v.name)
  WHERE NOT EXISTS (SELECT 1 FROM non_persistent_npc_attributes t WHERE t.npc_id = v.owner AND t.attribute_id = a.id);

INSERT IGNORE INTO conversations (id, description) VALUES
  (3191, 'Life Day: red'),
  (3192, 'Life Day: elder'),
  (3193, 'Life Day: renewal'),
  (3194, 'Life Day: remembrance'),
  (3195, 'Life Day: origins');

INSERT IGNORE INTO conversation_options (id, customText, stf_file, stf_variable, event, pageLink) VALUES
  (486201, '', 'conversation/lifeday04a', 's_643fa34', 0, 3),
  (486202, '', 'conversation/lifeday04a', 's_20e6f0a5', 301, 4),
  (486203, '', 'conversation/lifeday04a', 's_acf458b4', 0, 5),
  (486204, '', 'conversation/lifeday04a', 's_643fa34', 0, 103),
  (486205, '', 'conversation/lifeday04a', 's_20e6f0a5', 301, 104),
  (486206, '', 'conversation/lifeday04a', 's_acf458b4', 0, 105),
  (486207, '', 'conversation/lifeday04a', 's_20e6f0a5', 301, 6),
  (486208, '', 'conversation/lifeday04a', 's_643fa34', 0, 3),
  (486209, '', 'conversation/lifeday04a', 's_acf458b4', 0, 5),
  (486210, '', 'conversation/lifeday04a', 's_20e6f0a5', 301, 106),
  (486211, '', 'conversation/lifeday04a', 's_643fa34', 0, 103),
  (486212, '', 'conversation/lifeday04a', 's_acf458b4', 0, 105),
  (486213, '', 'conversation/lifeday04a', 's_2a85dd74', 301, 4),
  (486214, '', 'conversation/lifeday04a', 's_20268f64', 0, 5),
  (486215, '', 'conversation/lifeday04a', 's_2a85dd74', 301, 104),
  (486216, '', 'conversation/lifeday04a', 's_20268f64', 0, 105),
  (486217, '', 'conversation/lifeday04a', 's_8fa670', 302, 8),
  (486218, '', 'conversation/lifeday04a', 's_8fa670', 302, 108),
  (486219, '', 'conversation/lifeday04b', 's_8a712dbc', 303, 3),
  (486220, '', 'conversation/lifeday04b', 's_ebbd31aa', 304, 6),
  (486221, '', 'conversation/lifeday04b', 's_6cd2786a', 0, 5),
  (486222, '', 'conversation/lifeday04b', 's_afabf3ac', 307, 8),
  (486223, '', 'conversation/lifeday04b', 's_6cd2786a', 0, 5),
  (486224, '', 'conversation/lifeday04b', 's_352585ec', 305, 10),
  (486225, '', 'conversation/lifeday04b', 's_52645cdc', 306, 8),
  (486226, '', 'conversation/lifeday04b', 's_6cd2786a', 0, 5),
  (486227, '', 'conversation/lifeday04c', 's_b8b7ef2b', 0, 3),
  (486228, '', 'conversation/lifeday04c', 's_8e0ee46c', 0, 4),
  (486229, '', 'conversation/lifeday04c', 's_b8b7ef2b', 0, 103),
  (486230, '', 'conversation/lifeday04c', 's_8e0ee46c', 0, 104),
  (486231, '', 'conversation/lifeday04c', 's_8e0ee46c', 0, 4),
  (486232, '', 'conversation/lifeday04c', 's_9103b44a', 304, 5),
  (486233, '', 'conversation/lifeday04c', 's_8e0ee46c', 0, 104),
  (486234, '', 'conversation/lifeday04c', 's_9103b44a', 304, 105),
  (486235, '', 'conversation/lifeday04c', 's_959f717', 0, 6),
  (486236, '', 'conversation/lifeday04c', 's_9103b44a', 304, 5),
  (486237, '', 'conversation/lifeday04c', 's_959f717', 0, 106),
  (486238, '', 'conversation/lifeday04c', 's_9103b44a', 304, 105),
  (486239, '', 'conversation/lifeday04c', 's_9103b44a', 304, 5),
  (486240, '', 'conversation/lifeday04c', 's_bd5e746e', 304, 7),
  (486241, '', 'conversation/lifeday04c', 's_9103b44a', 304, 105),
  (486242, '', 'conversation/lifeday04c', 's_bd5e746e', 304, 107),
  (486243, '', 'conversation/lifeday04c', 's_7a600ade', 0, 2),
  (486244, '', 'conversation/lifeday04c', 's_554c5307', 0, 9),
  (486245, '', 'conversation/lifeday04c', 's_7a600ade', 0, 102),
  (486246, '', 'conversation/lifeday04c', 's_554c5307', 0, 109),
  (486247, '', 'conversation/lifeday04c', 's_8e0ee46c', 0, 4),
  (486248, '', 'conversation/lifeday04c', 's_bd5e746e', 0, 2),
  (486249, '', 'conversation/lifeday04c', 's_8e0ee46c', 0, 104),
  (486250, '', 'conversation/lifeday04c', 's_bd5e746e', 0, 102),
  (486251, '', 'conversation/lifeday04d', 's_dc4149ee', 0, 3),
  (486252, '', 'conversation/lifeday04d', 's_dc4149ee', 0, 103),
  (486253, '', 'conversation/lifeday04d', 's_775904c7', 0, 4),
  (486254, '', 'conversation/lifeday04d', 's_edb238bc', 304, 5),
  (486255, '', 'conversation/lifeday04d', 's_775904c7', 0, 104),
  (486256, '', 'conversation/lifeday04d', 's_edb238bc', 304, 105),
  (486257, '', 'conversation/lifeday04d', 's_dc4149ee', 304, 6),
  (486258, '', 'conversation/lifeday04d', 's_dc4149ee', 304, 106),
  (486259, '', 'conversation/lifeday04d', 's_611f31c3', 0, 2),
  (486260, '', 'conversation/lifeday04d', 's_a2945896', 0, 8),
  (486261, '', 'conversation/lifeday04d', 's_611f31c3', 0, 102),
  (486262, '', 'conversation/lifeday04d', 's_a2945896', 0, 108),
  (486263, '', 'conversation/lifeday04e', 's_77e48d5b', 0, 3),
  (486264, '', 'conversation/lifeday04e', 's_533ce9b7', 0, 4),
  (486265, '', 'conversation/lifeday04e', 's_77e48d5b', 0, 103),
  (486266, '', 'conversation/lifeday04e', 's_533ce9b7', 0, 104),
  (486267, '', 'conversation/lifeday04e', 's_533ce9b7', 0, 4),
  (486268, '', 'conversation/lifeday04e', 's_f9a62733', 304, 6),
  (486269, '', 'conversation/lifeday04e', 's_533ce9b7', 0, 104),
  (486270, '', 'conversation/lifeday04e', 's_f9a62733', 304, 106),
  (486271, '', 'conversation/lifeday04e', 's_b84f1c5d', 0, 5),
  (486272, '', 'conversation/lifeday04e', 's_f9a62733', 304, 6),
  (486273, '', 'conversation/lifeday04e', 's_b84f1c5d', 0, 105),
  (486274, '', 'conversation/lifeday04e', 's_f9a62733', 304, 106),
  (486275, '', 'conversation/lifeday04e', 's_f9a62733', 304, 6),
  (486276, '', 'conversation/lifeday04e', 's_f9a62733', 304, 106),
  (486277, '', 'conversation/lifeday04e', 's_f4a3b496', 0, 2),
  (486278, '', 'conversation/lifeday04e', 's_9c6c907c', 0, 8),
  (486279, '', 'conversation/lifeday04e', 's_f4a3b496', 0, 102),
  (486280, '', 'conversation/lifeday04e', 's_9c6c907c', 0, 108);

INSERT IGNORE INTO conversation_option_batches (id, option_id) VALUES
  (486201, 486201),
  (486201, 486202),
  (486201, 486203),
  (486202, 486204),
  (486202, 486205),
  (486202, 486206),
  (486203, 486207),
  (486203, 486208),
  (486203, 486209),
  (486204, 486210),
  (486204, 486211),
  (486204, 486212),
  (486205, 486213),
  (486205, 486214),
  (486206, 486215),
  (486206, 486216),
  (486207, 486217),
  (486208, 486218),
  (486209, 486219),
  (486210, 486220),
  (486210, 486221),
  (486211, 486222),
  (486211, 486223),
  (486212, 486224),
  (486212, 486225),
  (486212, 486226),
  (486213, 486227),
  (486213, 486228),
  (486214, 486229),
  (486214, 486230),
  (486215, 486231),
  (486215, 486232),
  (486216, 486233),
  (486216, 486234),
  (486217, 486235),
  (486217, 486236),
  (486218, 486237),
  (486218, 486238),
  (486219, 486239),
  (486219, 486240),
  (486220, 486241),
  (486220, 486242),
  (486221, 486243),
  (486221, 486244),
  (486222, 486245),
  (486222, 486246),
  (486223, 486247),
  (486223, 486248),
  (486224, 486249),
  (486224, 486250),
  (486225, 486251),
  (486226, 486252),
  (486227, 486253),
  (486227, 486254),
  (486228, 486255),
  (486228, 486256),
  (486229, 486257),
  (486230, 486258),
  (486231, 486259),
  (486231, 486260),
  (486232, 486261),
  (486232, 486262),
  (486233, 486263),
  (486233, 486264),
  (486234, 486265),
  (486234, 486266),
  (486235, 486267),
  (486235, 486268),
  (486236, 486269),
  (486236, 486270),
  (486237, 486271),
  (486237, 486272),
  (486238, 486273),
  (486238, 486274),
  (486239, 486275),
  (486240, 486276),
  (486241, 486277),
  (486241, 486278),
  (486242, 486279),
  (486242, 486280);

INSERT IGNORE INTO conversation_pages (conversation_id, page, customText, stfFile, stfVariable, option_batch, animation) VALUES
  (3191, 1, '', 'conversation/lifeday04a', 's_24e9b72b', 486201, 0),
  (3191, 101, '', 'conversation/lifeday04a', 's_ada83d27', 486202, 0),
  (3191, 2, '', 'conversation/lifeday04a', 's_31160b7c', 486203, 0),
  (3191, 102, '', 'conversation/lifeday04a', 's_311837be', 486204, 0),
  (3191, 3, '', 'conversation/lifeday04a', 's_5e6b695f', 486205, 0),
  (3191, 103, '', 'conversation/lifeday04a', 's_50a0c963', 486206, 0),
  (3191, 4, '', 'conversation/lifeday04a', 's_df507d1d', 0, 0),
  (3191, 104, '', 'conversation/lifeday04a', 's_dbcb339', 0, 0),
  (3191, 5, '', 'conversation/lifeday04a', 's_b3b91524', 0, 0),
  (3191, 105, '', 'conversation/lifeday04a', 's_b3f5b52e', 0, 0),
  (3191, 6, '', 'conversation/lifeday04a', 's_22d9b678', 0, 0),
  (3191, 106, '', 'conversation/lifeday04a', 's_f9bf77a0', 0, 0),
  (3191, 7, '', 'conversation/lifeday04a', 's_259ac319', 486207, 0),
  (3191, 107, '', 'conversation/lifeday04a', 's_da120aad', 486208, 0),
  (3191, 8, '', 'conversation/lifeday04a', 's_9f0658fa', 0, 0),
  (3191, 108, '', 'conversation/lifeday04a', 's_1d62f66a', 0, 0),
  (3191, 9, '', 'conversation/lifeday04a', 's_efd79c75', 0, 0),
  (3191, 109, '', 'conversation/lifeday04a', 's_5c9098df', 0, 0),
  (3192, 1, '', 'conversation/lifeday04b', 's_5bd07d67', 0, 0),
  (3192, 2, '', 'conversation/lifeday04b', 's_f0c65663', 486209, 0),
  (3192, 3, '', 'conversation/lifeday04b', 's_d8cde9a', 0, 0),
  (3192, 4, '', 'conversation/lifeday04b', 's_b874dc09', 486210, 0),
  (3192, 5, '', 'conversation/lifeday04b', 's_feeecf48', 0, 0),
  (3192, 6, '', 'conversation/lifeday04b', 's_af9f8883', 486211, 0),
  (3192, 7, '', 'conversation/lifeday04b', 's_b85028af', 0, 0),
  (3192, 8, '', 'conversation/lifeday04b', 's_66b5743f', 0, 0),
  (3192, 9, '', 'conversation/lifeday04b', 's_f0f674e2', 486212, 0),
  (3192, 10, '', 'conversation/lifeday04b', 's_de3b1306', 0, 0),
  (3192, 11, '', 'conversation/lifeday04b', 's_fe83540d', 0, 0),
  (3193, 1, '', 'conversation/lifeday04c', 's_96f85808', 0, 0),
  (3193, 101, '', 'conversation/lifeday04c', 's_98c49a08', 0, 0),
  (3193, 2, '', 'conversation/lifeday04c', 's_c1b5914b', 486213, 0),
  (3193, 102, '', 'conversation/lifeday04c', 's_f25a4a72', 486214, 0),
  (3193, 3, '', 'conversation/lifeday04c', 's_2bd71749', 486215, 0),
  (3193, 103, '', 'conversation/lifeday04c', 's_f34ce8c', 486216, 0),
  (3193, 4, '', 'conversation/lifeday04c', 's_feb80338', 486217, 0),
  (3193, 104, '', 'conversation/lifeday04c', 's_efa923bc', 486218, 0),
  (3193, 5, '', 'conversation/lifeday04c', 's_d84630ef', 0, 0),
  (3193, 105, '', 'conversation/lifeday04c', 's_d7baeead', 0, 0),
  (3193, 6, '', 'conversation/lifeday04c', 's_23ffb59b', 486219, 0),
  (3193, 106, '', 'conversation/lifeday04c', 's_cf3aa2f6', 486220, 0),
  (3193, 7, '', 'conversation/lifeday04c', 's_2461fa4f', 0, 0),
  (3193, 107, '', 'conversation/lifeday04c', 's_4f6d5fb7', 0, 0),
  (3193, 8, '', 'conversation/lifeday04c', 's_68fe76c6', 486221, 0),
  (3193, 108, '', 'conversation/lifeday04c', 's_a60b4b13', 486222, 0),
  (3193, 9, '', 'conversation/lifeday04c', 's_a6dbe2f8', 0, 0),
  (3193, 109, '', 'conversation/lifeday04c', 's_1256a081', 0, 0),
  (3193, 10, '', 'conversation/lifeday04c', 's_7c4a57ee', 486223, 0),
  (3193, 110, '', 'conversation/lifeday04c', 's_801a269f', 486224, 0),
  (3194, 1, '', 'conversation/lifeday04d', 's_207b1ae7', 0, 0),
  (3194, 101, '', 'conversation/lifeday04d', 's_6cdb10e7', 0, 0),
  (3194, 2, '', 'conversation/lifeday04d', 's_d0729692', 486225, 0),
  (3194, 102, '', 'conversation/lifeday04d', 's_a1c6d00b', 486226, 0),
  (3194, 3, '', 'conversation/lifeday04d', 's_4ac9d09b', 486227, 0),
  (3194, 103, '', 'conversation/lifeday04d', 's_bcbad5b7', 486228, 0),
  (3194, 4, '', 'conversation/lifeday04d', 's_1ad349e2', 486229, 0),
  (3194, 104, '', 'conversation/lifeday04d', 's_b13f8480', 486230, 0),
  (3194, 5, '', 'conversation/lifeday04d', 's_be5f7807', 0, 0),
  (3194, 105, '', 'conversation/lifeday04d', 's_9df9f74c', 0, 0),
  (3194, 6, '', 'conversation/lifeday04d', 's_e2e3c7bb', 0, 0),
  (3194, 106, '', 'conversation/lifeday04d', 's_e26d0d6', 0, 0),
  (3194, 7, '', 'conversation/lifeday04d', 's_aec28b7d', 486231, 0),
  (3194, 107, '', 'conversation/lifeday04d', 's_85a86bcd', 486232, 0),
  (3194, 8, '', 'conversation/lifeday04d', 's_2b01ac4', 0, 0),
  (3194, 108, '', 'conversation/lifeday04d', 's_fd38d370', 0, 0),
  (3195, 1, '', 'conversation/lifeday04e', 's_ae4c104', 0, 0),
  (3195, 101, '', 'conversation/lifeday04e', 's_a104d858', 0, 0),
  (3195, 2, '', 'conversation/lifeday04e', 's_ac89961b', 486233, 0),
  (3195, 102, '', 'conversation/lifeday04e', 's_3c9de914', 486234, 0),
  (3195, 3, '', 'conversation/lifeday04e', 's_14a2757a', 486235, 0),
  (3195, 103, '', 'conversation/lifeday04e', 's_2110a567', 486236, 0),
  (3195, 4, '', 'conversation/lifeday04e', 's_522fbbf4', 486237, 0),
  (3195, 104, '', 'conversation/lifeday04e', 's_467df5bd', 486238, 0),
  (3195, 5, '', 'conversation/lifeday04e', 's_9cd35fb9', 486239, 0),
  (3195, 105, '', 'conversation/lifeday04e', 's_cc720b6', 486240, 0),
  (3195, 6, '', 'conversation/lifeday04e', 's_27f05082', 0, 0),
  (3195, 106, '', 'conversation/lifeday04e', 's_29cc9282', 0, 0),
  (3195, 7, '', 'conversation/lifeday04e', 's_2132a975', 486241, 0),
  (3195, 107, '', 'conversation/lifeday04e', 's_187a402b', 486242, 0),
  (3195, 8, '', 'conversation/lifeday04e', 's_44e56600', 0, 0),
  (3195, 108, '', 'conversation/lifeday04e', 's_1cb72c3b', 0, 0);

-- once in a season: not before half a year is over
INSERT IGNORE INTO quest_definitions (quest_id, name, repeatable, wait_seconds) VALUES
  (13111, 'life_day', 1, 15552000);

INSERT IGNORE INTO quest_rewards (quest_id, step, place, kind, what, item_family, item_type, amount, one_of, chosen, bundle) VALUES
  (13111, 4, 0, 'item', '', 9, 10201, 1, 1, 0, 0),
  (13111, 4, 1, 'item', '', 5, 10202, 1, 1, 0, 0),
  (13111, 4, 2, 'item', '', 5, 10203, 1, 1, 0, 0),
  (13111, 4, 3, 'item', '', 5, 10204, 1, 1, 0, 0),
  (13111, 5, 0, 'item', '', 7, 510, 1, 0, 0, 0),
  (13111, 6, 0, 'item', '', 7, 914, 1, 0, 0, 0);

INSERT INTO config_zone_scripts (planet_id, file, priority)
  SELECT 0, 'script/quests/life_day/life_day.cs', 0 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM config_zone_scripts WHERE planet_id = 0 AND file = 'script/quests/life_day/life_day.cs');

INSERT INTO config_zone_scripts (planet_id, file, priority)
  SELECT 2, 'script/quests/life_day/life_day.cs', 0 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM config_zone_scripts WHERE planet_id = 2 AND file = 'script/quests/life_day/life_day.cs');

INSERT INTO config_zone_scripts (planet_id, file, priority)
  SELECT 3, 'script/quests/life_day/life_day.cs', 0 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM config_zone_scripts WHERE planet_id = 3 AND file = 'script/quests/life_day/life_day.cs');

INSERT INTO config_zone_scripts (planet_id, file, priority)
  SELECT 5, 'script/quests/life_day/life_day.cs', 0 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM config_zone_scripts WHERE planet_id = 5 AND file = 'script/quests/life_day/life_day.cs');

INSERT INTO config_zone_scripts (planet_id, file, priority)
  SELECT 8, 'script/quests/life_day/life_day.cs', 0 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM config_zone_scripts WHERE planet_id = 8 AND file = 'script/quests/life_day/life_day.cs');

INSERT INTO config_zone_scripts (planet_id, file, priority)
  SELECT 9, 'script/quests/life_day/life_day.cs', 0 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM config_zone_scripts WHERE planet_id = 9 AND file = 'script/quests/life_day/life_day.cs');

