-- The six swoop races (docs/RACES.md), written by tools/reference/races_sql.py: edit that, not this. The droids who keep the time, what they say (keys
-- of the client's texts), the checkpoints, and the tables of times and records. data/script/races does the rest.
--
-- Safe to run twice; without it there are no races.
USE swganh;

CREATE TABLE IF NOT EXISTS race_tracks (
  track VARCHAR(16) NOT NULL PRIMARY KEY,
  planet_id INT(10) UNSIGNED NOT NULL,
  conversation_id INT(10) UNSIGNED NOT NULL,
  droid INT(10) UNSIGNED NOT NULL COMMENT 'who keeps the time (non_persistent_npcs)',
  badge VARCHAR(64) NOT NULL,
  words VARCHAR(16) NOT NULL DEFAULT '' COMMENT 'how the names of its checkpoints begin in theme_park/racing/racing'
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COMMENT='races: the tracks';

CREATE TABLE IF NOT EXISTS race_checkpoints (
  track VARCHAR(16) NOT NULL,
  number TINYINT(3) UNSIGNED NOT NULL COMMENT 'in their order, the first is 0; the last is the finish line',
  x FLOAT NOT NULL,
  z FLOAT NOT NULL,
  radius FLOAT NOT NULL DEFAULT 20 COMMENT 'how near one has to come',
  PRIMARY KEY (track, number)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COMMENT='races: where they lead';

CREATE TABLE IF NOT EXISTS race_times (
  track VARCHAR(16) NOT NULL,
  character_id BIGINT(20) UNSIGNED NOT NULL,
  seconds DOUBLE NOT NULL COMMENT 'his best',
  PRIMARY KEY (track, character_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COMMENT='races: everybody''s best time';

CREATE TABLE IF NOT EXISTS race_records (
  track VARCHAR(16) NOT NULL,
  day DATE NOT NULL,
  character_id BIGINT(20) UNSIGNED NOT NULL,
  name VARCHAR(64) NOT NULL,
  seconds DOUBLE NOT NULL,
  PRIMARY KEY (track, day)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COMMENT='races: the best of each day';

-- who is there
INSERT IGNORE INTO non_persistent_npcs (id, family, species_id, loot_group_id, type, stf_variable_id, stf_file_id, level, faction, posture, moodID, state, scale) VALUES
  (25831, 8, 1, 1, 'object/mobile/shared_3po_protocol_droid_silver.iff', 'protocol_droid_3po_silver', 'mob/creature_names', 1, 1, 0, 0, 0, 1),
  (25832, 8, 1, 1, 'object/mobile/shared_3po_protocol_droid_silver.iff', 'protocol_droid_3po_silver', 'mob/creature_names', 1, 1, 0, 0, 0, 1),
  (25833, 8, 1, 1, 'object/mobile/shared_3po_protocol_droid_silver.iff', 'protocol_droid_3po_silver', 'mob/creature_names', 1, 1, 0, 0, 0, 1),
  (25834, 8, 1, 1, 'object/mobile/shared_3po_protocol_droid_silver.iff', 'protocol_droid_3po_silver', 'mob/creature_names', 1, 1, 0, 0, 0, 1),
  (25835, 8, 1, 1, 'object/mobile/shared_3po_protocol_droid_silver.iff', 'protocol_droid_3po_silver', 'mob/creature_names', 1, 1, 0, 0, 0, 1),
  (25836, 8, 1, 1, 'object/mobile/shared_3po_protocol_droid_silver.iff', 'protocol_droid_3po_silver', 'mob/creature_names', 1, 1, 0, 0, 0, 1);

INSERT IGNORE INTO non_persistent_npc_attributes (npc_id, attribute_id, value, `order`)
  SELECT v.id, a.id, v.value, 0 FROM (
    SELECT 25831 AS id, 'creature_health' AS name, '3000' AS value
    UNION ALL SELECT 25831, 'creature_action', '3000'
    UNION ALL SELECT 25831, 'creature_mind', '3000'
    UNION ALL SELECT 25831, 'creature_constitution', '3000'
    UNION ALL SELECT 25831, 'creature_focus', '3000'
    UNION ALL SELECT 25831, 'creature_quickness', '3000'
    UNION ALL SELECT 25831, 'creature_stamina', '3000'
    UNION ALL SELECT 25831, 'creature_strength', '3000'
    UNION ALL SELECT 25831, 'creature_willpower', '3000'
    UNION ALL SELECT 25831, 'creature_ham_min', '3000'
    UNION ALL SELECT 25831, 'creature_ham_max', '3000'
    UNION ALL SELECT 25831, 'creature_is_roaming', '0'
    UNION ALL SELECT 25831, 'creature_is_aggressive', '0'
    UNION ALL SELECT 25831, 'base_conversation', '3171'
    UNION ALL SELECT 25832, 'creature_health', '3000'
    UNION ALL SELECT 25832, 'creature_action', '3000'
    UNION ALL SELECT 25832, 'creature_mind', '3000'
    UNION ALL SELECT 25832, 'creature_constitution', '3000'
    UNION ALL SELECT 25832, 'creature_focus', '3000'
    UNION ALL SELECT 25832, 'creature_quickness', '3000'
    UNION ALL SELECT 25832, 'creature_stamina', '3000'
    UNION ALL SELECT 25832, 'creature_strength', '3000'
    UNION ALL SELECT 25832, 'creature_willpower', '3000'
    UNION ALL SELECT 25832, 'creature_ham_min', '3000'
    UNION ALL SELECT 25832, 'creature_ham_max', '3000'
    UNION ALL SELECT 25832, 'creature_is_roaming', '0'
    UNION ALL SELECT 25832, 'creature_is_aggressive', '0'
    UNION ALL SELECT 25832, 'base_conversation', '3172'
    UNION ALL SELECT 25833, 'creature_health', '3000'
    UNION ALL SELECT 25833, 'creature_action', '3000'
    UNION ALL SELECT 25833, 'creature_mind', '3000'
    UNION ALL SELECT 25833, 'creature_constitution', '3000'
    UNION ALL SELECT 25833, 'creature_focus', '3000'
    UNION ALL SELECT 25833, 'creature_quickness', '3000'
    UNION ALL SELECT 25833, 'creature_stamina', '3000'
    UNION ALL SELECT 25833, 'creature_strength', '3000'
    UNION ALL SELECT 25833, 'creature_willpower', '3000'
    UNION ALL SELECT 25833, 'creature_ham_min', '3000'
    UNION ALL SELECT 25833, 'creature_ham_max', '3000'
    UNION ALL SELECT 25833, 'creature_is_roaming', '0'
    UNION ALL SELECT 25833, 'creature_is_aggressive', '0'
    UNION ALL SELECT 25833, 'base_conversation', '3173'
    UNION ALL SELECT 25834, 'creature_health', '3000'
    UNION ALL SELECT 25834, 'creature_action', '3000'
    UNION ALL SELECT 25834, 'creature_mind', '3000'
    UNION ALL SELECT 25834, 'creature_constitution', '3000'
    UNION ALL SELECT 25834, 'creature_focus', '3000'
    UNION ALL SELECT 25834, 'creature_quickness', '3000'
    UNION ALL SELECT 25834, 'creature_stamina', '3000'
    UNION ALL SELECT 25834, 'creature_strength', '3000'
    UNION ALL SELECT 25834, 'creature_willpower', '3000'
    UNION ALL SELECT 25834, 'creature_ham_min', '3000'
    UNION ALL SELECT 25834, 'creature_ham_max', '3000'
    UNION ALL SELECT 25834, 'creature_is_roaming', '0'
    UNION ALL SELECT 25834, 'creature_is_aggressive', '0'
    UNION ALL SELECT 25834, 'base_conversation', '3174'
    UNION ALL SELECT 25835, 'creature_health', '3000'
    UNION ALL SELECT 25835, 'creature_action', '3000'
    UNION ALL SELECT 25835, 'creature_mind', '3000'
    UNION ALL SELECT 25835, 'creature_constitution', '3000'
    UNION ALL SELECT 25835, 'creature_focus', '3000'
    UNION ALL SELECT 25835, 'creature_quickness', '3000'
    UNION ALL SELECT 25835, 'creature_stamina', '3000'
    UNION ALL SELECT 25835, 'creature_strength', '3000'
    UNION ALL SELECT 25835, 'creature_willpower', '3000'
    UNION ALL SELECT 25835, 'creature_ham_min', '3000'
    UNION ALL SELECT 25835, 'creature_ham_max', '3000'
    UNION ALL SELECT 25835, 'creature_is_roaming', '0'
    UNION ALL SELECT 25835, 'creature_is_aggressive', '0'
    UNION ALL SELECT 25835, 'base_conversation', '3175'
    UNION ALL SELECT 25836, 'creature_health', '3000'
    UNION ALL SELECT 25836, 'creature_action', '3000'
    UNION ALL SELECT 25836, 'creature_mind', '3000'
    UNION ALL SELECT 25836, 'creature_constitution', '3000'
    UNION ALL SELECT 25836, 'creature_focus', '3000'
    UNION ALL SELECT 25836, 'creature_quickness', '3000'
    UNION ALL SELECT 25836, 'creature_stamina', '3000'
    UNION ALL SELECT 25836, 'creature_strength', '3000'
    UNION ALL SELECT 25836, 'creature_willpower', '3000'
    UNION ALL SELECT 25836, 'creature_ham_min', '3000'
    UNION ALL SELECT 25836, 'creature_ham_max', '3000'
    UNION ALL SELECT 25836, 'creature_is_roaming', '0'
    UNION ALL SELECT 25836, 'creature_is_aggressive', '0'
    UNION ALL SELECT 25836, 'base_conversation', '3176'
  ) v INNER JOIN attributes a ON (a.name = v.name);

INSERT IGNORE INTO race_tracks (track, planet_id, conversation_id, droid, badge, words) VALUES
  ('lok', 4, 3171, 25831, 'bdg_racing_lok_marathon', 'lok_'),
  ('nashal', 7, 3172, 25832, 'bdg_racing_nashal_river', 'nashal_'),
  ('narmle', 6, 3173, 25833, 'bdg_racing_narmle_memorial', 'narmle_'),
  ('keren', 5, 3174, 25834, 'bdg_racing_keren_city', 'keren_'),
  ('mosespa', 8, 3175, 25835, 'bdg_racing_mos_espa', ''),
  ('agrilat', 0, 3176, 25836, 'bdg_racing_agrilat_swamp', 'agrilat_');

INSERT IGNORE INTO race_checkpoints (track, number, x, z, radius) VALUES
  ('lok', 0, 946, 4634, 25),
  ('lok', 1, 1065, 3156, 25),
  ('lok', 2, 3828, -532, 25),
  ('lok', 3, 3337, -2425, 25),
  ('lok', 4, 3364, -3819, 25),
  ('lok', 5, 2962, -4546, 25),
  ('lok', 6, 3080, -4671, 25),
  ('lok', 7, 3009, -4798, 25),
  ('lok', 8, 2893, -4782, 25),
  ('lok', 9, 2744, -4458, 25),
  ('lok', 10, 509, -2924, 25),
  ('lok', 11, -497, -624, 25),
  ('lok', 12, 427, 705, 25),
  ('lok', 13, 838, 2738, 25),
  ('lok', 14, -19, 4059, 25),
  ('lok', 15, -26, 4558, 25),
  ('lok', 16, 275, 5073, 25),
  ('lok', 17, 630, 5055, 25),
  ('nashal', 0, 3787, 4764, 20),
  ('nashal', 1, 3485, 4556, 20),
  ('nashal', 2, 3042, 4565, 20),
  ('nashal', 3, 2248, 5169, 20),
  ('nashal', 4, 1839, 4966, 20),
  ('nashal', 5, 1583, 5062, 20),
  ('nashal', 6, 1499, 4802, 20),
  ('nashal', 7, 1485, 4366, 20),
  ('nashal', 8, 2248, 3905, 20),
  ('nashal', 9, 1886, 3211, 20),
  ('nashal', 10, 2448, 2457, 20),
  ('nashal', 11, 2841, 2923, 20),
  ('nashal', 12, 3670, 3475, 20),
  ('nashal', 13, 4129, 3652, 20),
  ('nashal', 14, 4511, 4054, 20),
  ('nashal', 15, 4529, 4831, 20),
  ('nashal', 16, 4199, 5286, 20),
  ('narmle', 0, -4987, -2417, 12),
  ('narmle', 1, -5031, -2425, 12),
  ('narmle', 2, -5081, -2393, 12),
  ('narmle', 3, -5172, -2398, 12),
  ('narmle', 4, -5222, -2317, 12),
  ('narmle', 5, -5149, -2286, 12),
  ('narmle', 6, -5114, -2254, 12),
  ('narmle', 7, -5148, -2274, 12),
  ('narmle', 8, -5186, -2216, 12),
  ('narmle', 9, -5328, -2093, 12),
  ('narmle', 10, -5441, -2098, 12),
  ('narmle', 11, -5529, -2137, 12),
  ('narmle', 12, -5475, -2348, 12),
  ('narmle', 13, -4995, -2484, 12),
  ('narmle', 14, -5205, -2614, 12),
  ('narmle', 15, -4975, -2227, 12),
  ('keren', 0, 1523, 2732, 14),
  ('keren', 1, 1614, 2704, 14),
  ('keren', 2, 1858, 2705, 14),
  ('keren', 3, 1925, 2709, 14),
  ('keren', 4, 1808, 2512, 14),
  ('keren', 5, 1899, 2616, 14),
  ('keren', 6, 1987, 2679, 14),
  ('keren', 7, 1991, 2799, 14),
  ('keren', 8, 1819, 2812, 14),
  ('keren', 9, 1667, 2785, 14),
  ('keren', 10, 1396, 2686, 14),
  ('mosespa', 0, 1915, 4792, 35),
  ('mosespa', 1, 1515, 4957, 35),
  ('mosespa', 2, 1285, 5438, 35),
  ('mosespa', 3, 661, 5438, 35),
  ('mosespa', 4, 132, 5304, 35),
  ('mosespa', 5, -444, 5091, 35),
  ('mosespa', 6, -695, 4835, 35),
  ('mosespa', 7, -802, 4338, 35),
  ('mosespa', 8, -743, 3986, 35),
  ('mosespa', 9, 52, 4093, 35),
  ('mosespa', 10, 565, 4285, 35),
  ('mosespa', 11, 885, 3842, 35),
  ('mosespa', 12, 1307, 4456, 35),
  ('mosespa', 13, 1600, 4328, 35),
  ('mosespa', 14, 2102, 4344, 35),
  ('mosespa', 15, 2380, 5000, 35),
  ('agrilat', 0, 1499, 4739, 35),
  ('agrilat', 1, 1324, 5023, 35),
  ('agrilat', 2, 1014, 5079, 35),
  ('agrilat', 3, 808, 4959, 35),
  ('agrilat', 4, 573, 4373, 35),
  ('agrilat', 5, 606, 4231, 35),
  ('agrilat', 6, 677, 3921, 35),
  ('agrilat', 7, 961, 3764, 35),
  ('agrilat', 8, 894, 4268, 35),
  ('agrilat', 9, 1051, 4638, 35),
  ('agrilat', 10, 1290, 4201, 35),
  ('agrilat', 11, 1566, 4645, 35),
  ('agrilat', 12, 1749, 4545, 35),
  ('agrilat', 13, 1680, 4700, 35);

INSERT IGNORE INTO conversations (id, description) VALUES
  (3171, 'the race droid of: lok'),
  (3172, 'the race droid of: nashal'),
  (3173, 'the race droid of: narmle'),
  (3174, 'the race droid of: keren'),
  (3175, 'the race droid of: mosespa'),
  (3176, 'the race droid of: agrilat');

INSERT IGNORE INTO conversation_options (id, customText, stf_file, stf_variable, event, pageLink) VALUES
  (480001, '', 'conversation/racing_lok', 's_dffdee4b', 0, 20),
  (480002, '', 'conversation/racing_lok', 's_e460e3d3', 0, 3),
  (480003, '', 'conversation/racing_lok', 's_1736e216', 0, 2),
  (480004, '', 'conversation/racing_lok', 's_2492930f', 304, 13),
  (480005, '', 'conversation/racing_lok', 's_dffdee4b', 0, 20),
  (480006, '', 'conversation/racing_lok', 's_e460e3d3', 0, 3),
  (480007, '', 'conversation/racing_lok', 's_dffdee4b', 0, 20),
  (480008, '', 'conversation/racing_lok', 's_1736e216', 0, 2),
  (480009, '', 'conversation/racing_lok', 's_ed644123', 0, 23),
  (480010, '', 'conversation/racing_lok', 's_838e4ffb', 303, 12),
  (480011, '', 'conversation/racing_lok', 's_2492930f', 304, 13),
  (480012, '', 'conversation/racing_lok', 's_59d4e0ee', 0, 14),
  (480013, '', 'conversation/racing_lok', 's_fbd55d9d', 0, 11),
  (480014, '', 'conversation/racing_lok', 's_31168968', 305, 15),
  (480015, '', 'conversation/racing_lok', 's_5014ede5', 0, 16),
  (480016, '', 'conversation/racing_lok', 's_2528fad7', 301, 21),
  (480017, '', 'conversation/racing_lok', 's_262e8687', 0, 22),
  (480018, '', 'conversation/racing_lok', 's_2528fad7', 301, 21),
  (480019, '', 'conversation/racing_lok', 's_145d0a85', 0, 22),
  (480020, '', 'conversation/racing_lok', 's_d900d1be', 302, 31),
  (480021, '', 'conversation/racing_nashal', 's_dffdee4b', 0, 20),
  (480022, '', 'conversation/racing_nashal', 's_e460e3d3', 0, 3),
  (480023, '', 'conversation/racing_nashal', 's_1736e216', 0, 2),
  (480024, '', 'conversation/racing_nashal', 's_2492930f', 304, 13),
  (480025, '', 'conversation/racing_nashal', 's_dffdee4b', 0, 20),
  (480026, '', 'conversation/racing_nashal', 's_e460e3d3', 0, 3),
  (480027, '', 'conversation/racing_nashal', 's_dffdee4b', 0, 20),
  (480028, '', 'conversation/racing_nashal', 's_1736e216', 0, 2),
  (480029, '', 'conversation/racing_nashal', 's_ed644123', 0, 23),
  (480030, '', 'conversation/racing_nashal', 's_838e4ffb', 303, 12),
  (480031, '', 'conversation/racing_nashal', 's_2492930f', 304, 13),
  (480032, '', 'conversation/racing_nashal', 's_59d4e0ee', 0, 14),
  (480033, '', 'conversation/racing_nashal', 's_fbd55d9d', 0, 11),
  (480034, '', 'conversation/racing_nashal', 's_31168968', 305, 15),
  (480035, '', 'conversation/racing_nashal', 's_5014ede5', 0, 16),
  (480036, '', 'conversation/racing_nashal', 's_2528fad7', 301, 21),
  (480037, '', 'conversation/racing_nashal', 's_262e8687', 0, 22),
  (480038, '', 'conversation/racing_nashal', 's_2528fad7', 301, 21),
  (480039, '', 'conversation/racing_nashal', 's_145d0a85', 0, 22),
  (480040, '', 'conversation/racing_nashal', 's_d900d1be', 302, 31),
  (480041, '', 'conversation/racing_narmle', 's_dffdee4b', 0, 20),
  (480042, '', 'conversation/racing_narmle', 's_e460e3d3', 0, 3),
  (480043, '', 'conversation/racing_narmle', 's_1736e216', 0, 2),
  (480044, '', 'conversation/racing_narmle', 's_2492930f', 304, 13),
  (480045, '', 'conversation/racing_narmle', 's_dffdee4b', 0, 20),
  (480046, '', 'conversation/racing_narmle', 's_e460e3d3', 0, 3),
  (480047, '', 'conversation/racing_narmle', 's_dffdee4b', 0, 20),
  (480048, '', 'conversation/racing_narmle', 's_1736e216', 0, 2),
  (480049, '', 'conversation/racing_narmle', 's_ed644123', 0, 23),
  (480050, '', 'conversation/racing_narmle', 's_838e4ffb', 303, 12),
  (480051, '', 'conversation/racing_narmle', 's_2492930f', 304, 13),
  (480052, '', 'conversation/racing_narmle', 's_59d4e0ee', 0, 14),
  (480053, '', 'conversation/racing_narmle', 's_fbd55d9d', 0, 11),
  (480054, '', 'conversation/racing_narmle', 's_31168968', 305, 15),
  (480055, '', 'conversation/racing_narmle', 's_5014ede5', 0, 16),
  (480056, '', 'conversation/racing_narmle', 's_2528fad7', 301, 21),
  (480057, '', 'conversation/racing_narmle', 's_262e8687', 0, 22),
  (480058, '', 'conversation/racing_narmle', 's_2528fad7', 301, 21),
  (480059, '', 'conversation/racing_narmle', 's_145d0a85', 0, 22),
  (480060, '', 'conversation/racing_narmle', 's_d900d1be', 302, 31),
  (480061, '', 'conversation/racing_keren', 's_dffdee4b', 0, 20),
  (480062, '', 'conversation/racing_keren', 's_e460e3d3', 0, 3),
  (480063, '', 'conversation/racing_keren', 's_1736e216', 0, 2),
  (480064, '', 'conversation/racing_keren', 's_2492930f', 304, 13),
  (480065, '', 'conversation/racing_keren', 's_dffdee4b', 0, 20),
  (480066, '', 'conversation/racing_keren', 's_e460e3d3', 0, 3),
  (480067, '', 'conversation/racing_keren', 's_dffdee4b', 0, 20),
  (480068, '', 'conversation/racing_keren', 's_1736e216', 0, 2),
  (480069, '', 'conversation/racing_keren', 's_ed644123', 0, 23),
  (480070, '', 'conversation/racing_keren', 's_838e4ffb', 303, 12),
  (480071, '', 'conversation/racing_keren', 's_2492930f', 304, 13),
  (480072, '', 'conversation/racing_keren', 's_59d4e0ee', 0, 14),
  (480073, '', 'conversation/racing_keren', 's_fbd55d9d', 0, 11),
  (480074, '', 'conversation/racing_keren', 's_31168968', 305, 15),
  (480075, '', 'conversation/racing_keren', 's_5014ede5', 0, 16),
  (480076, '', 'conversation/racing_keren', 's_2528fad7', 301, 21),
  (480077, '', 'conversation/racing_keren', 's_262e8687', 0, 22),
  (480078, '', 'conversation/racing_keren', 's_2528fad7', 301, 21),
  (480079, '', 'conversation/racing_keren', 's_145d0a85', 0, 22),
  (480080, '', 'conversation/racing_keren', 's_d900d1be', 302, 31),
  (480081, '', 'conversation/racing_mosespa', 's_dffdee4b', 0, 20),
  (480082, '', 'conversation/racing_mosespa', 's_e460e3d3', 0, 3),
  (480083, '', 'conversation/racing_mosespa', 's_1736e216', 0, 2),
  (480084, '', 'conversation/racing_mosespa', 's_2492930f', 304, 13),
  (480085, '', 'conversation/racing_mosespa', 's_dffdee4b', 0, 20),
  (480086, '', 'conversation/racing_mosespa', 's_e460e3d3', 0, 3),
  (480087, '', 'conversation/racing_mosespa', 's_dffdee4b', 0, 20),
  (480088, '', 'conversation/racing_mosespa', 's_1736e216', 0, 2),
  (480089, '', 'conversation/racing_mosespa', 's_ed644123', 0, 23),
  (480090, '', 'conversation/racing_mosespa', 's_838e4ffb', 303, 12),
  (480091, '', 'conversation/racing_mosespa', 's_2492930f', 304, 13),
  (480092, '', 'conversation/racing_mosespa', 's_59d4e0ee', 0, 14),
  (480093, '', 'conversation/racing_mosespa', 's_fbd55d9d', 0, 11),
  (480094, '', 'conversation/racing_mosespa', 's_31168968', 305, 15),
  (480095, '', 'conversation/racing_mosespa', 's_5014ede5', 0, 16),
  (480096, '', 'conversation/racing_mosespa', 's_2528fad7', 301, 21),
  (480097, '', 'conversation/racing_mosespa', 's_262e8687', 0, 22),
  (480098, '', 'conversation/racing_mosespa', 's_2528fad7', 301, 21),
  (480099, '', 'conversation/racing_mosespa', 's_145d0a85', 0, 22),
  (480100, '', 'conversation/racing_mosespa', 's_d900d1be', 302, 31),
  (480101, '', 'conversation/racing_agrilat', 's_dffdee4b', 0, 20),
  (480102, '', 'conversation/racing_agrilat', 's_e460e3d3', 0, 3),
  (480103, '', 'conversation/racing_agrilat', 's_1736e216', 0, 2),
  (480104, '', 'conversation/racing_agrilat', 's_2492930f', 304, 13),
  (480105, '', 'conversation/racing_agrilat', 's_dffdee4b', 0, 20),
  (480106, '', 'conversation/racing_agrilat', 's_e460e3d3', 0, 3),
  (480107, '', 'conversation/racing_agrilat', 's_dffdee4b', 0, 20),
  (480108, '', 'conversation/racing_agrilat', 's_1736e216', 0, 2),
  (480109, '', 'conversation/racing_agrilat', 's_ed644123', 0, 23),
  (480110, '', 'conversation/racing_agrilat', 's_838e4ffb', 303, 12),
  (480111, '', 'conversation/racing_agrilat', 's_2492930f', 304, 13),
  (480112, '', 'conversation/racing_agrilat', 's_59d4e0ee', 0, 14),
  (480113, '', 'conversation/racing_agrilat', 's_fbd55d9d', 0, 11),
  (480114, '', 'conversation/racing_agrilat', 's_31168968', 305, 15),
  (480115, '', 'conversation/racing_agrilat', 's_5014ede5', 0, 16),
  (480116, '', 'conversation/racing_agrilat', 's_2528fad7', 301, 21),
  (480117, '', 'conversation/racing_agrilat', 's_262e8687', 0, 22),
  (480118, '', 'conversation/racing_agrilat', 's_2528fad7', 301, 21),
  (480119, '', 'conversation/racing_agrilat', 's_145d0a85', 0, 22),
  (480120, '', 'conversation/racing_agrilat', 's_d900d1be', 302, 31);

INSERT IGNORE INTO conversation_option_batches (id, option_id) VALUES
  (480001, 480001),
  (480001, 480002),
  (480001, 480003),
  (480001, 480004),
  (480002, 480005),
  (480002, 480006),
  (480003, 480007),
  (480003, 480008),
  (480004, 480009),
  (480004, 480010),
  (480004, 480011),
  (480004, 480012),
  (480004, 480013),
  (480005, 480014),
  (480005, 480015),
  (480006, 480016),
  (480006, 480017),
  (480007, 480018),
  (480007, 480019),
  (480008, 480020),
  (480009, 480021),
  (480009, 480022),
  (480009, 480023),
  (480009, 480024),
  (480010, 480025),
  (480010, 480026),
  (480011, 480027),
  (480011, 480028),
  (480012, 480029),
  (480012, 480030),
  (480012, 480031),
  (480012, 480032),
  (480012, 480033),
  (480013, 480034),
  (480013, 480035),
  (480014, 480036),
  (480014, 480037),
  (480015, 480038),
  (480015, 480039),
  (480016, 480040),
  (480017, 480041),
  (480017, 480042),
  (480017, 480043),
  (480017, 480044),
  (480018, 480045),
  (480018, 480046),
  (480019, 480047),
  (480019, 480048),
  (480020, 480049),
  (480020, 480050),
  (480020, 480051),
  (480020, 480052),
  (480020, 480053),
  (480021, 480054),
  (480021, 480055),
  (480022, 480056),
  (480022, 480057),
  (480023, 480058),
  (480023, 480059),
  (480024, 480060),
  (480025, 480061),
  (480025, 480062),
  (480025, 480063),
  (480025, 480064),
  (480026, 480065),
  (480026, 480066),
  (480027, 480067),
  (480027, 480068),
  (480028, 480069),
  (480028, 480070),
  (480028, 480071),
  (480028, 480072),
  (480028, 480073),
  (480029, 480074),
  (480029, 480075),
  (480030, 480076),
  (480030, 480077),
  (480031, 480078),
  (480031, 480079),
  (480032, 480080),
  (480033, 480081),
  (480033, 480082),
  (480033, 480083),
  (480033, 480084),
  (480034, 480085),
  (480034, 480086),
  (480035, 480087),
  (480035, 480088),
  (480036, 480089),
  (480036, 480090),
  (480036, 480091),
  (480036, 480092),
  (480036, 480093),
  (480037, 480094),
  (480037, 480095),
  (480038, 480096),
  (480038, 480097),
  (480039, 480098),
  (480039, 480099),
  (480040, 480100),
  (480041, 480101),
  (480041, 480102),
  (480041, 480103),
  (480041, 480104),
  (480042, 480105),
  (480042, 480106),
  (480043, 480107),
  (480043, 480108),
  (480044, 480109),
  (480044, 480110),
  (480044, 480111),
  (480044, 480112),
  (480044, 480113),
  (480045, 480114),
  (480045, 480115),
  (480046, 480116),
  (480046, 480117),
  (480047, 480118),
  (480047, 480119),
  (480048, 480120);

INSERT IGNORE INTO conversation_pages (conversation_id, page, customText, stfFile, stfVariable, option_batch, animation) VALUES
  (3171, 1, '', 'conversation/racing_lok', 's_55824ba', 480001, 0),
  (3171, 2, '', 'conversation/racing_lok', 's_392149e8', 480002, 0),
  (3171, 3, '', 'conversation/racing_lok', 's_4b4fb2b7', 480003, 0),
  (3171, 10, '', 'conversation/racing_lok', 's_48072ab3', 480004, 0),
  (3171, 11, '', 'conversation/racing_lok', 's_8bc77434', 0, 0),
  (3171, 12, '', 'conversation/racing_lok', 's_371b3f4', 0, 0),
  (3171, 13, '', 'conversation/racing_lok', 's_d459b94a', 0, 0),
  (3171, 14, '', 'conversation/racing_lok', 's_27aa48e0', 480005, 0),
  (3171, 15, '', 'conversation/racing_lok', 's_f9faa915', 0, 0),
  (3171, 16, '', 'conversation/racing_lok', 's_4c21202f', 0, 0),
  (3171, 20, '', 'conversation/racing_lok', 's_d24f3595', 480006, 0),
  (3171, 21, '', 'conversation/racing_lok', 's_b2acc217', 0, 0),
  (3171, 22, '', 'conversation/racing_lok', 's_c0918d6', 0, 0),
  (3171, 23, '', 'conversation/racing_lok', 's_1cd82216', 480007, 0),
  (3171, 30, '', 'conversation/racing_lok', 's_6a5b9858', 480008, 0),
  (3171, 31, '', 'conversation/racing_lok', 's_4aa68942', 0, 0),
  (3171, 32, '', 'conversation/racing_lok', 's_891e1f6', 0, 0),
  (3172, 1, '', 'conversation/racing_nashal', 's_8643c312', 480009, 0),
  (3172, 2, '', 'conversation/racing_nashal', 's_f1970106', 480010, 0),
  (3172, 3, '', 'conversation/racing_nashal', 's_4b4fb2b7', 480011, 0),
  (3172, 10, '', 'conversation/racing_nashal', 's_48072ab3', 480012, 0),
  (3172, 11, '', 'conversation/racing_nashal', 's_8bc77434', 0, 0),
  (3172, 12, '', 'conversation/racing_nashal', 's_371b3f4', 0, 0),
  (3172, 13, '', 'conversation/racing_nashal', 's_d459b94a', 0, 0),
  (3172, 14, '', 'conversation/racing_nashal', 's_27aa48e0', 480013, 0),
  (3172, 15, '', 'conversation/racing_nashal', 's_f9faa915', 0, 0),
  (3172, 16, '', 'conversation/racing_nashal', 's_4c21202f', 0, 0),
  (3172, 20, '', 'conversation/racing_nashal', 's_d24f3595', 480014, 0),
  (3172, 21, '', 'conversation/racing_nashal', 's_b2acc217', 0, 0),
  (3172, 22, '', 'conversation/racing_nashal', 's_c0918d6', 0, 0),
  (3172, 23, '', 'conversation/racing_nashal', 's_1cd82216', 480015, 0),
  (3172, 30, '', 'conversation/racing_nashal', 's_6a5b9858', 480016, 0),
  (3172, 31, '', 'conversation/racing_nashal', 's_6441a2a6', 0, 0),
  (3172, 32, '', 'conversation/racing_nashal', 's_891e1f6', 0, 0),
  (3173, 1, '', 'conversation/racing_narmle', 's_3a139108', 480017, 0),
  (3173, 2, '', 'conversation/racing_narmle', 's_6ea32c0e', 480018, 0),
  (3173, 3, '', 'conversation/racing_narmle', 's_4b4fb2b7', 480019, 0),
  (3173, 10, '', 'conversation/racing_narmle', 's_48072ab3', 480020, 0),
  (3173, 11, '', 'conversation/racing_narmle', 's_8bc77434', 0, 0),
  (3173, 12, '', 'conversation/racing_narmle', 's_371b3f4', 0, 0),
  (3173, 13, '', 'conversation/racing_narmle', 's_d459b94a', 0, 0),
  (3173, 14, '', 'conversation/racing_narmle', 's_27aa48e0', 480021, 0),
  (3173, 15, '', 'conversation/racing_narmle', 's_f9faa915', 0, 0),
  (3173, 16, '', 'conversation/racing_narmle', 's_4c21202f', 0, 0),
  (3173, 20, '', 'conversation/racing_narmle', 's_d24f3595', 480022, 0),
  (3173, 21, '', 'conversation/racing_narmle', 's_b2acc217', 0, 0),
  (3173, 22, '', 'conversation/racing_narmle', 's_c0918d6', 0, 0),
  (3173, 23, '', 'conversation/racing_narmle', 's_1cd82216', 480023, 0),
  (3173, 30, '', 'conversation/racing_narmle', 's_6a5b9858', 480024, 0),
  (3173, 31, '', 'conversation/racing_narmle', 's_4aa68942', 0, 0),
  (3173, 32, '', 'conversation/racing_narmle', 's_891e1f6', 0, 0),
  (3174, 1, '', 'conversation/racing_keren', 's_46163ea3', 480025, 0),
  (3174, 2, '', 'conversation/racing_keren', 's_ba9eff79', 480026, 0),
  (3174, 3, '', 'conversation/racing_keren', 's_4b4fb2b7', 480027, 0),
  (3174, 10, '', 'conversation/racing_keren', 's_48072ab3', 480028, 0),
  (3174, 11, '', 'conversation/racing_keren', 's_8bc77434', 0, 0),
  (3174, 12, '', 'conversation/racing_keren', 's_371b3f4', 0, 0),
  (3174, 13, '', 'conversation/racing_keren', 's_d459b94a', 0, 0),
  (3174, 14, '', 'conversation/racing_keren', 's_27aa48e0', 480029, 0),
  (3174, 15, '', 'conversation/racing_keren', 's_f9faa915', 0, 0),
  (3174, 16, '', 'conversation/racing_keren', 's_4c21202f', 0, 0),
  (3174, 20, '', 'conversation/racing_keren', 's_d24f3595', 480030, 0),
  (3174, 21, '', 'conversation/racing_keren', 's_b2acc217', 0, 0),
  (3174, 22, '', 'conversation/racing_keren', 's_c0918d6', 0, 0),
  (3174, 23, '', 'conversation/racing_keren', 's_1cd82216', 480031, 0),
  (3174, 30, '', 'conversation/racing_keren', 's_6a5b9858', 480032, 0),
  (3174, 31, '', 'conversation/racing_keren', 's_4aa68942', 0, 0),
  (3174, 32, '', 'conversation/racing_keren', 's_891e1f6', 0, 0),
  (3175, 1, '', 'conversation/racing_mosespa', 's_e0de16cc', 480033, 0),
  (3175, 2, '', 'conversation/racing_mosespa', 's_cea50112', 480034, 0),
  (3175, 3, '', 'conversation/racing_mosespa', 's_4b4fb2b7', 480035, 0),
  (3175, 10, '', 'conversation/racing_mosespa', 's_48072ab3', 480036, 0),
  (3175, 11, '', 'conversation/racing_mosespa', 's_8bc77434', 0, 0),
  (3175, 12, '', 'conversation/racing_mosespa', 's_371b3f4', 0, 0),
  (3175, 13, '', 'conversation/racing_mosespa', 's_d459b94a', 0, 0),
  (3175, 14, '', 'conversation/racing_mosespa', 's_27aa48e0', 480037, 0),
  (3175, 15, '', 'conversation/racing_mosespa', 's_f9faa915', 0, 0),
  (3175, 16, '', 'conversation/racing_mosespa', 's_4c21202f', 0, 0),
  (3175, 20, '', 'conversation/racing_mosespa', 's_d24f3595', 480038, 0),
  (3175, 21, '', 'conversation/racing_mosespa', 's_b2acc217', 0, 0),
  (3175, 22, '', 'conversation/racing_mosespa', 's_c0918d6', 0, 0),
  (3175, 23, '', 'conversation/racing_mosespa', 's_1cd82216', 480039, 0),
  (3175, 30, '', 'conversation/racing_mosespa', 's_6a5b9858', 480040, 0),
  (3175, 31, '', 'conversation/racing_mosespa', 's_4aa68942', 0, 0),
  (3175, 32, '', 'conversation/racing_mosespa', 's_891e1f6', 0, 0),
  (3176, 1, '', 'conversation/racing_agrilat', 's_1e9a4eea', 480041, 0),
  (3176, 2, '', 'conversation/racing_agrilat', 's_f6b2a28e', 480042, 0),
  (3176, 3, '', 'conversation/racing_agrilat', 's_4b4fb2b7', 480043, 0),
  (3176, 10, '', 'conversation/racing_agrilat', 's_48072ab3', 480044, 0),
  (3176, 11, '', 'conversation/racing_agrilat', 's_8bc77434', 0, 0),
  (3176, 12, '', 'conversation/racing_agrilat', 's_371b3f4', 0, 0),
  (3176, 13, '', 'conversation/racing_agrilat', 's_d459b94a', 0, 0),
  (3176, 14, '', 'conversation/racing_agrilat', 's_27aa48e0', 480045, 0),
  (3176, 15, '', 'conversation/racing_agrilat', 's_f9faa915', 0, 0),
  (3176, 16, '', 'conversation/racing_agrilat', 's_4c21202f', 0, 0),
  (3176, 20, '', 'conversation/racing_agrilat', 's_d24f3595', 480046, 0),
  (3176, 21, '', 'conversation/racing_agrilat', 's_b2acc217', 0, 0),
  (3176, 22, '', 'conversation/racing_agrilat', 's_c0918d6', 0, 0),
  (3176, 23, '', 'conversation/racing_agrilat', 's_1cd82216', 480047, 0),
  (3176, 30, '', 'conversation/racing_agrilat', 's_6a5b9858', 480048, 0),
  (3176, 31, '', 'conversation/racing_agrilat', 's_4aa68942', 0, 0),
  (3176, 32, '', 'conversation/racing_agrilat', 's_891e1f6', 0, 0);

INSERT INTO config_zone_scripts (planet_id, file, priority)
  SELECT 0, 'script/races/races.cs', 0 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM config_zone_scripts WHERE planet_id = 0 AND file = 'script/races/races.cs');

INSERT INTO config_zone_scripts (planet_id, file, priority)
  SELECT 4, 'script/races/races.cs', 0 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM config_zone_scripts WHERE planet_id = 4 AND file = 'script/races/races.cs');

INSERT INTO config_zone_scripts (planet_id, file, priority)
  SELECT 5, 'script/races/races.cs', 0 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM config_zone_scripts WHERE planet_id = 5 AND file = 'script/races/races.cs');

INSERT INTO config_zone_scripts (planet_id, file, priority)
  SELECT 6, 'script/races/races.cs', 0 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM config_zone_scripts WHERE planet_id = 6 AND file = 'script/races/races.cs');

INSERT INTO config_zone_scripts (planet_id, file, priority)
  SELECT 7, 'script/races/races.cs', 0 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM config_zone_scripts WHERE planet_id = 7 AND file = 'script/races/races.cs');

INSERT INTO config_zone_scripts (planet_id, file, priority)
  SELECT 8, 'script/races/races.cs', 0 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM config_zone_scripts WHERE planet_id = 8 AND file = 'script/races/races.cs');

