-- The Nightsisters' rancor cave on Dathomir (docs/NIGHTSISTER_CAVE.md), written by tools/reference/nightsister_cave_sql.py: edit that, not this. Who is
-- in its rooms, Axkva Min and Grovo, and what they carry. data/script/quests/nightsisters does the rest.
--
-- Needs migrations 243 and 381. Safe to run twice; without it the cave is empty.
USE swganh;

-- as those that are there already, except for what is said here
CREATE TEMPORARY TABLE new_kinds (id INT UNSIGNED NOT NULL PRIMARY KEY, like_name VARCHAR(80) NOT NULL, like_level INT NOT NULL, model VARCHAR(160) NOT NULL, name VARCHAR(80) NOT NULL, level INT NOT NULL)
  DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;
CREATE TEMPORARY TABLE new_values (id INT UNSIGNED NOT NULL, name VARCHAR(80) NOT NULL, value VARCHAR(255) NOT NULL, PRIMARY KEY (id, name)) DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;
INSERT INTO new_kinds VALUES
  (25761, 'nightsister_elder', 278, 'object/mobile/shared_dressed_dathomir_nightsister_axkva.iff', 'axkva_min', 278),
  (25762, 'nightsister_protector', 120, 'object/mobile/shared_dressed_dathomir_nightsister_protector.iff', 'nightsister_protector', 120),
  (25763, 'nightsister_spell_weaver', 100, 'object/mobile/shared_dressed_dathomir_nightsister_spellweaver.iff', 'nightsister_spell_weaver', 100),
  (25764, 'enraged_rancor', 80, 'object/mobile/shared_nsister_rancor_grovo.iff', 'grovo', 80),
  (25765, 'enraged_rancor', 80, 'object/mobile/shared_rancor.iff', 'nightsister_enraged_rancor', 80),
  (25766, 'bull_rancor', 65, 'object/mobile/shared_bull_rancor.iff', 'nightsister_bull_rancor', 65),
  (25767, 'ancient_bull_rancor', 98, 'object/mobile/shared_bull_rancor.iff', 'ancient_bull_rancor', 98);
INSERT INTO new_values VALUES
  (25761, 'creature_ham_min', '425000'),
  (25761, 'creature_ham_max', '500000'),
  (25761, 'creature_health', '462500'),
  (25761, 'creature_action', '462500'),
  (25761, 'creature_mind', '462500'),
  (25761, 'cat_armor_special_protection.armor_eff_elemental_heat', '100'),
  (25761, 'cat_armor_special_protection.armor_eff_elemental_cold', '100'),
  (25761, 'cat_armor_special_protection.armor_eff_elemental_electrical', '100'),
  (25761, 'cat_armor_special_protection.armor_eff_elemental_acid', '100'),
  (25761, 'cat_armor_special_protection.armor_eff_stun', '100'),
  (25761, 'cat_armor_special_protection.armor_eff_kinetic', '100'),
  (25761, 'cat_armor_effectiveness.armor_eff_energy', '35'),
  (25761, 'cat_armor_effectiveness.armor_eff_blast', '35'),
  (25761, 'creature_attack_range', '24'),
  (25761, 'creature_is_roaming', '0'),
  (25762, 'creature_is_aggressive', '1'),
  (25762, 'creature_is_roaming', '0'),
  (25762, 'creature_ham_min', '40000'),
  (25762, 'creature_ham_max', '50000'),
  (25762, 'creature_health', '45000'),
  (25762, 'creature_action', '45000'),
  (25762, 'creature_mind', '45000'),
  (25762, 'cat_armor_special_protection.armor_eff_elemental_heat', '100'),
  (25762, 'cat_armor_special_protection.armor_eff_elemental_cold', '100'),
  (25762, 'cat_armor_special_protection.armor_eff_elemental_electrical', '100'),
  (25762, 'cat_armor_special_protection.armor_eff_elemental_acid', '100'),
  (25762, 'cat_armor_special_protection.armor_eff_stun', '100'),
  (25762, 'cat_armor_special_protection.armor_eff_energy', '100'),
  (25762, 'cat_armor_effectiveness.armor_eff_kinetic', '15'),
  (25762, 'cat_armor_effectiveness.armor_eff_blast', '15'),
  (25762, 'armor_rating', 'Medium'),
  (25762, 'creature_attack_range', '20'),
  (25763, 'creature_is_aggressive', '1'),
  (25763, 'creature_is_roaming', '0'),
  (25763, 'creature_ham_min', '25000'),
  (25763, 'creature_ham_max', '28000'),
  (25763, 'creature_health', '26500'),
  (25763, 'creature_action', '26500'),
  (25763, 'creature_mind', '26500'),
  (25763, 'cat_armor_special_protection.armor_eff_elemental_heat', '100'),
  (25763, 'cat_armor_special_protection.armor_eff_elemental_cold', '100'),
  (25763, 'cat_armor_special_protection.armor_eff_elemental_electrical', '100'),
  (25763, 'cat_armor_special_protection.armor_eff_elemental_acid', '100'),
  (25763, 'cat_armor_special_protection.armor_eff_stun', '100'),
  (25763, 'cat_armor_special_protection.armor_eff_energy', '100'),
  (25763, 'cat_armor_effectiveness.armor_eff_kinetic', '5'),
  (25763, 'cat_armor_effectiveness.armor_eff_blast', '5'),
  (25763, 'armor_rating', 'Medium'),
  (25764, 'creature_ham_min', '12000'),
  (25764, 'creature_ham_max', '13000'),
  (25764, 'creature_health', '12500'),
  (25764, 'creature_action', '12500'),
  (25764, 'creature_mind', '12500'),
  (25764, 'cat_armor_special_protection.armor_eff_elemental_heat', '100'),
  (25764, 'cat_armor_special_protection.armor_eff_elemental_cold', '100'),
  (25764, 'cat_armor_special_protection.armor_eff_elemental_electrical', '100'),
  (25764, 'cat_armor_special_protection.armor_eff_energy', '60'),
  (25764, 'cat_armor_effectiveness.armor_eff_kinetic', '25'),
  (25764, 'cat_armor_effectiveness.armor_eff_blast', '25'),
  (25764, 'cat_armor_effectiveness.armor_eff_stun', '25'),
  (25764, 'cat_armor_effectiveness.armor_eff_elemental_acid', '25'),
  (25764, 'armor_rating', 'Light'),
  (25764, 'creature_social_group', 'Nightsister'),
  (25764, 'creature_is_roaming', '0'),
  (25765, 'creature_social_group', 'Nightsister'),
  (25765, 'creature_is_roaming', '0'),
  (25766, 'creature_social_group', 'Nightsister'),
  (25766, 'creature_is_roaming', '0'),
  (25767, 'creature_social_group', 'Nightsister'),
  (25767, 'creature_is_roaming', '0');
INSERT IGNORE INTO non_persistent_npcs (id, family, species_id, loot_group_id, type, stf_variable_id, stf_file_id, level, faction, posture, moodID, state, scale)
  SELECT k.id, n.family, n.species_id, n.loot_group_id, k.model, k.name, 'mob/creature_names', k.level, n.faction, n.posture, n.moodID, n.state, n.scale
    FROM new_kinds k INNER JOIN non_persistent_npcs n ON (n.id = (SELECT MIN(o.id) FROM non_persistent_npcs o WHERE o.stf_variable_id = k.like_name AND o.level = k.like_level));
INSERT IGNORE INTO non_persistent_npc_attributes (npc_id, attribute_id, value, `order`)
  SELECT v.id, a.id, v.value, 0 FROM new_values v INNER JOIN attributes a ON (a.name = v.name);
INSERT IGNORE INTO non_persistent_npc_attributes (npc_id, attribute_id, value, `order`)
  SELECT k.id, o.attribute_id, o.value, o.`order` FROM new_kinds k INNER JOIN non_persistent_npc_attributes o
      ON (o.npc_id = (SELECT MIN(n.id) FROM non_persistent_npcs n WHERE n.stf_variable_id = k.like_name AND n.level = k.like_level))
   WHERE NOT EXISTS (SELECT 1 FROM non_persistent_npc_attributes h WHERE h.npc_id = k.id AND h.attribute_id = o.attribute_id);
DROP TEMPORARY TABLE new_values;
DROP TEMPORARY TABLE new_kinds;

UPDATE non_persistent_npcs SET stf_file_id = 'monster_name' WHERE id = 25764;

-- what Axkva Min carries
INSERT IGNORE INTO loot_pool_items (pool, item_type_id, item_family, weight) VALUES
  ('axkva_schematic', (SELECT MIN(id) FROM item_types WHERE object_string = 'object/tangible/loot/quest/shared_lance_nightsister_schematic.iff'), 9, 1),
  ('axkva_unit', (SELECT MIN(id) FROM item_types WHERE object_string = 'object/tangible/component/weapon/shared_vibro_unit_nightsister.iff'), 13, 1);

INSERT IGNORE INTO loot_rules (id, pool, npc_match, chance_first, chance_more, max_items, exceptional, legendary, mods, social_group, level_from, level_to, source) VALUES
  (3881, 'axkva_schematic', 'axkva_min', 0.25, 0, 1, NULL, NULL, 0, '', 0, 65535, 'who: swganh wiki, Looted Schematic Listing and Looted Melee Weapon Component Listing; rarely: the game''s wiki; the chance: our own choice'),
  (3882, 'axkva_unit', 'axkva_min', 0.4, 0, 1, NULL, NULL, 0, '', 0, 65535, 'who: swganh wiki, Looted Schematic Listing and Looted Melee Weapon Component Listing; rarely: the game''s wiki; the chance: our own choice');

-- who stands where: reconstructed
-- the old keys of these tables point to tables that nothing fills any more (docs/SPAWNS.md)
SET @park_checks = @@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS = 0;

INSERT IGNORE INTO creature_groups (id, creature_group_id, creature_id) VALUES
  (31951, 31951, 10602),
  (31952, 31952, 10605),
  (31953, 31952, 10603),
  (31954, 31953, 10603),
  (31955, 31954, 25763),
  (31956, 31955, 25766),
  (31957, 31956, 25765),
  (31958, 31957, 25762),
  (31959, 31958, 10603),
  (31960, 31959, 25767),
  (31961, 31960, 25764);

INSERT IGNORE INTO lair_templates (id, lair_object_string, stf_name, stf_file, stf_detail_name, stf_detail_file) VALUES
  (31951, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31952, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31953, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31954, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31955, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31956, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31957, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31958, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31959, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31960, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31961, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31962, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31963, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31964, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31965, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31966, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31967, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31968, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31969, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31970, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31971, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31972, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', '');

INSERT IGNORE INTO lairs (id, creature_spawn_region, family, faction, lair_template, creature_group, count, spawn_x, spawn_y, spawn_z, spawn_dir_Y, spawn_dir_W) VALUES
  (31951, 804, 9, 1, 31951, 31951, 1, 7.9, -22.1, -20.3, 1, 0),
  (31952, 804, 9, 1, 31952, 31952, 1, -3.2, -40.4, -72.0, 1, 0),
  (31953, 804, 9, 1, 31953, 31953, 1, 24.8, -44.8, -52.0, 1, 0),
  (31954, 804, 9, 1, 31954, 31953, 1, 34.5, -45.4, -59.1, 1, 0),
  (31955, 804, 9, 1, 31955, 31954, 1, 19.5, -46.1, -105.1, 1, 0),
  (31956, 804, 9, 1, 31956, 31952, 1, 14.1, -45.8, -127.8, 1, 0),
  (31957, 804, 9, 1, 31957, 31955, 1, 70.1, -57.8, -179.8, 1, 0),
  (31958, 804, 9, 1, 31958, 31956, 1, 67.1, -45.4, -121.8, 1, 0),
  (31959, 804, 9, 1, 31959, 31957, 1, 22.1, -61.3, -181.8, 1, 0),
  (31960, 804, 9, 1, 31960, 31957, 1, -6.5, -64.3, -178.3, 1, 0),
  (31961, 804, 9, 1, 31961, 31952, 1, -14.5, -64.6, -221.5, 1, 0),
  (31962, 804, 9, 1, 31962, 31954, 1, -20.5, -63.4, -259.5, 1, 0),
  (31963, 804, 9, 1, 31963, 31958, 1, -53.0, -70.4, -179.8, 1, 0),
  (31964, 804, 9, 1, 31964, 31956, 1, -98.0, -69.6, -96.8, 1, 0),
  (31965, 804, 9, 1, 31965, 31955, 1, -123.0, -70.0, -174.8, 1, 0),
  (31966, 804, 9, 1, 31966, 31957, 1, -85.0, -101.0, -144.8, 1, 0),
  (31967, 804, 9, 1, 31967, 31956, 1, -68.5, -68.6, -100.3, 1, 0),
  (31968, 804, 9, 1, 31968, 31955, 1, -58.5, -68.9, -94.3, 1, 0),
  (31969, 804, 9, 1, 31969, 31959, 1, -19.8, -79.6, -144.7, 1, 0),
  (31970, 804, 9, 1, 31970, 31957, 1, -58.8, -91.7, -151.7, 1, 0),
  (31971, 804, 9, 1, 31971, 31957, 1, -89.9, -102.3, -116.0, 1, 0),
  (31972, 804, 9, 1, 31972, 31960, 1, -82.9, -99.4, -89.0, 1, 0);

INSERT IGNORE INTO lair_attributes (id, lair_id, attribute_id, value, `order`)
  SELECT v.line, v.lair, a.id, v.value, 0 FROM (
    SELECT 230001 AS line, 31951 AS lair, 'lair_cell' AS name, '4115620' AS value
    UNION ALL SELECT 230002, 31951, 'lair_slot_positions', '7.9,-22.1,-20.3;7.9,-20.9,-18.3'
    UNION ALL SELECT 230003, 31951, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 230004, 31951, 'lair_fix_position', '1'
    UNION ALL SELECT 230005, 31951, 'lair_invisible', '1'
    UNION ALL SELECT 230006, 31951, 'lair_wave_size', '2'
    UNION ALL SELECT 230007, 31951, 'lair_passive_waves', '3'
    UNION ALL SELECT 230008, 31951, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 230009, 31951, 'lair_creatures_respawn_delay', '180000'
    UNION ALL SELECT 230010, 31951, 'lair_sight', '20'
    UNION ALL SELECT 230011, 31951, 'creature_xp', '0'
    UNION ALL SELECT 230012, 31951, 'creature_health', '1000'
    UNION ALL SELECT 230013, 31951, 'creature_strength', '1000'
    UNION ALL SELECT 230014, 31951, 'creature_constitution', '1000'
    UNION ALL SELECT 230015, 31952, 'lair_cell', '4115621'
    UNION ALL SELECT 230016, 31952, 'lair_slot_positions', '-3.2,-40.4,-72.0;-6.2,-40.3,-76.0'
    UNION ALL SELECT 230017, 31952, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 230018, 31952, 'lair_fix_position', '1'
    UNION ALL SELECT 230019, 31952, 'lair_invisible', '1'
    UNION ALL SELECT 230020, 31952, 'lair_wave_size', '2'
    UNION ALL SELECT 230021, 31952, 'lair_passive_waves', '3'
    UNION ALL SELECT 230022, 31952, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 230023, 31952, 'lair_creatures_respawn_delay', '180000'
    UNION ALL SELECT 230024, 31952, 'lair_sight', '20'
    UNION ALL SELECT 230025, 31952, 'creature_xp', '0'
    UNION ALL SELECT 230026, 31952, 'creature_health', '1000'
    UNION ALL SELECT 230027, 31952, 'creature_strength', '1000'
    UNION ALL SELECT 230028, 31952, 'creature_constitution', '1000'
    UNION ALL SELECT 230029, 31953, 'lair_cell', '4115621'
    UNION ALL SELECT 230030, 31953, 'lair_slot_positions', '24.8,-44.8,-52.0'
    UNION ALL SELECT 230031, 31953, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 230032, 31953, 'lair_fix_position', '1'
    UNION ALL SELECT 230033, 31953, 'lair_invisible', '1'
    UNION ALL SELECT 230034, 31953, 'lair_wave_size', '1'
    UNION ALL SELECT 230035, 31953, 'lair_passive_waves', '3'
    UNION ALL SELECT 230036, 31953, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 230037, 31953, 'lair_creatures_respawn_delay', '180000'
    UNION ALL SELECT 230038, 31953, 'lair_sight', '20'
    UNION ALL SELECT 230039, 31953, 'creature_xp', '0'
    UNION ALL SELECT 230040, 31953, 'creature_health', '1000'
    UNION ALL SELECT 230041, 31953, 'creature_strength', '1000'
    UNION ALL SELECT 230042, 31953, 'creature_constitution', '1000'
    UNION ALL SELECT 230043, 31954, 'lair_cell', '4115622'
    UNION ALL SELECT 230044, 31954, 'lair_slot_positions', '34.5,-45.4,-59.1'
    UNION ALL SELECT 230045, 31954, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 230046, 31954, 'lair_fix_position', '1'
    UNION ALL SELECT 230047, 31954, 'lair_invisible', '1'
    UNION ALL SELECT 230048, 31954, 'lair_wave_size', '1'
    UNION ALL SELECT 230049, 31954, 'lair_passive_waves', '3'
    UNION ALL SELECT 230050, 31954, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 230051, 31954, 'lair_creatures_respawn_delay', '180000'
    UNION ALL SELECT 230052, 31954, 'lair_sight', '20'
    UNION ALL SELECT 230053, 31954, 'creature_xp', '0'
    UNION ALL SELECT 230054, 31954, 'creature_health', '1000'
    UNION ALL SELECT 230055, 31954, 'creature_strength', '1000'
    UNION ALL SELECT 230056, 31954, 'creature_constitution', '1000'
    UNION ALL SELECT 230057, 31955, 'lair_cell', '4115622'
    UNION ALL SELECT 230058, 31955, 'lair_slot_positions', '19.5,-46.1,-105.1'
    UNION ALL SELECT 230059, 31955, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 230060, 31955, 'lair_fix_position', '1'
    UNION ALL SELECT 230061, 31955, 'lair_invisible', '1'
    UNION ALL SELECT 230062, 31955, 'lair_wave_size', '1'
    UNION ALL SELECT 230063, 31955, 'lair_passive_waves', '3'
    UNION ALL SELECT 230064, 31955, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 230065, 31955, 'lair_creatures_respawn_delay', '180000'
    UNION ALL SELECT 230066, 31955, 'lair_sight', '20'
    UNION ALL SELECT 230067, 31955, 'creature_xp', '0'
    UNION ALL SELECT 230068, 31955, 'creature_health', '1000'
    UNION ALL SELECT 230069, 31955, 'creature_strength', '1000'
    UNION ALL SELECT 230070, 31955, 'creature_constitution', '1000'
    UNION ALL SELECT 230071, 31956, 'lair_cell', '4115623'
    UNION ALL SELECT 230072, 31956, 'lair_slot_positions', '14.1,-45.8,-127.8;17.1,-45.4,-123.8'
    UNION ALL SELECT 230073, 31956, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 230074, 31956, 'lair_fix_position', '1'
    UNION ALL SELECT 230075, 31956, 'lair_invisible', '1'
    UNION ALL SELECT 230076, 31956, 'lair_wave_size', '2'
    UNION ALL SELECT 230077, 31956, 'lair_passive_waves', '3'
    UNION ALL SELECT 230078, 31956, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 230079, 31956, 'lair_creatures_respawn_delay', '180000'
    UNION ALL SELECT 230080, 31956, 'lair_sight', '20'
    UNION ALL SELECT 230081, 31956, 'creature_xp', '0'
    UNION ALL SELECT 230082, 31956, 'creature_health', '1000'
    UNION ALL SELECT 230083, 31956, 'creature_strength', '1000'
    UNION ALL SELECT 230084, 31956, 'creature_constitution', '1000'
    UNION ALL SELECT 230085, 31957, 'lair_cell', '4115623'
    UNION ALL SELECT 230086, 31957, 'lair_slot_positions', '70.1,-57.8,-179.8'
    UNION ALL SELECT 230087, 31957, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 230088, 31957, 'lair_fix_position', '1'
    UNION ALL SELECT 230089, 31957, 'lair_invisible', '1'
    UNION ALL SELECT 230090, 31957, 'lair_wave_size', '1'
    UNION ALL SELECT 230091, 31957, 'lair_passive_waves', '3'
    UNION ALL SELECT 230092, 31957, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 230093, 31957, 'lair_creatures_respawn_delay', '180000'
    UNION ALL SELECT 230094, 31957, 'lair_sight', '20'
    UNION ALL SELECT 230095, 31957, 'creature_xp', '0'
    UNION ALL SELECT 230096, 31957, 'creature_health', '1000'
    UNION ALL SELECT 230097, 31957, 'creature_strength', '1000'
    UNION ALL SELECT 230098, 31957, 'creature_constitution', '1000'
    UNION ALL SELECT 230099, 31958, 'lair_cell', '4115623'
    UNION ALL SELECT 230100, 31958, 'lair_slot_positions', '67.1,-45.4,-121.8'
    UNION ALL SELECT 230101, 31958, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 230102, 31958, 'lair_fix_position', '1'
    UNION ALL SELECT 230103, 31958, 'lair_invisible', '1'
    UNION ALL SELECT 230104, 31958, 'lair_wave_size', '1'
    UNION ALL SELECT 230105, 31958, 'lair_passive_waves', '3'
    UNION ALL SELECT 230106, 31958, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 230107, 31958, 'lair_creatures_respawn_delay', '180000'
    UNION ALL SELECT 230108, 31958, 'lair_sight', '20'
    UNION ALL SELECT 230109, 31958, 'creature_xp', '0'
    UNION ALL SELECT 230110, 31958, 'creature_health', '1000'
    UNION ALL SELECT 230111, 31958, 'creature_strength', '1000'
    UNION ALL SELECT 230112, 31958, 'creature_constitution', '1000'
    UNION ALL SELECT 230113, 31959, 'lair_cell', '4115623'
    UNION ALL SELECT 230114, 31959, 'lair_slot_positions', '22.1,-61.3,-181.8'
    UNION ALL SELECT 230115, 31959, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 230116, 31959, 'lair_fix_position', '1'
    UNION ALL SELECT 230117, 31959, 'lair_invisible', '1'
    UNION ALL SELECT 230118, 31959, 'lair_wave_size', '1'
    UNION ALL SELECT 230119, 31959, 'lair_passive_waves', '3'
    UNION ALL SELECT 230120, 31959, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 230121, 31959, 'lair_creatures_respawn_delay', '180000'
    UNION ALL SELECT 230122, 31959, 'lair_sight', '20'
    UNION ALL SELECT 230123, 31959, 'creature_xp', '0'
    UNION ALL SELECT 230124, 31959, 'creature_health', '1000'
    UNION ALL SELECT 230125, 31959, 'creature_strength', '1000'
    UNION ALL SELECT 230126, 31959, 'creature_constitution', '1000'
    UNION ALL SELECT 230127, 31960, 'lair_cell', '4115624'
    UNION ALL SELECT 230128, 31960, 'lair_slot_positions', '-6.5,-64.3,-178.3'
    UNION ALL SELECT 230129, 31960, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 230130, 31960, 'lair_fix_position', '1'
    UNION ALL SELECT 230131, 31960, 'lair_invisible', '1'
    UNION ALL SELECT 230132, 31960, 'lair_wave_size', '1'
    UNION ALL SELECT 230133, 31960, 'lair_passive_waves', '3'
    UNION ALL SELECT 230134, 31960, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 230135, 31960, 'lair_creatures_respawn_delay', '180000'
    UNION ALL SELECT 230136, 31960, 'lair_sight', '20'
    UNION ALL SELECT 230137, 31960, 'creature_xp', '0'
    UNION ALL SELECT 230138, 31960, 'creature_health', '1000'
    UNION ALL SELECT 230139, 31960, 'creature_strength', '1000'
    UNION ALL SELECT 230140, 31960, 'creature_constitution', '1000'
    UNION ALL SELECT 230141, 31961, 'lair_cell', '4115625'
    UNION ALL SELECT 230142, 31961, 'lair_slot_positions', '-14.5,-64.6,-221.5;-11.5,-63.7,-225.5'
    UNION ALL SELECT 230143, 31961, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 230144, 31961, 'lair_fix_position', '1'
    UNION ALL SELECT 230145, 31961, 'lair_invisible', '1'
    UNION ALL SELECT 230146, 31961, 'lair_wave_size', '2'
    UNION ALL SELECT 230147, 31961, 'lair_passive_waves', '3'
    UNION ALL SELECT 230148, 31961, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 230149, 31961, 'lair_creatures_respawn_delay', '180000'
    UNION ALL SELECT 230150, 31961, 'lair_sight', '20'
    UNION ALL SELECT 230151, 31961, 'creature_xp', '0'
    UNION ALL SELECT 230152, 31961, 'creature_health', '1000'
    UNION ALL SELECT 230153, 31961, 'creature_strength', '1000'
    UNION ALL SELECT 230154, 31961, 'creature_constitution', '1000'
    UNION ALL SELECT 230155, 31962, 'lair_cell', '4115625'
    UNION ALL SELECT 230156, 31962, 'lair_slot_positions', '-20.5,-63.4,-259.5'
    UNION ALL SELECT 230157, 31962, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 230158, 31962, 'lair_fix_position', '1'
    UNION ALL SELECT 230159, 31962, 'lair_invisible', '1'
    UNION ALL SELECT 230160, 31962, 'lair_wave_size', '1'
    UNION ALL SELECT 230161, 31962, 'lair_passive_waves', '3'
    UNION ALL SELECT 230162, 31962, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 230163, 31962, 'lair_creatures_respawn_delay', '180000'
    UNION ALL SELECT 230164, 31962, 'lair_sight', '20'
    UNION ALL SELECT 230165, 31962, 'creature_xp', '0'
    UNION ALL SELECT 230166, 31962, 'creature_health', '1000'
    UNION ALL SELECT 230167, 31962, 'creature_strength', '1000'
    UNION ALL SELECT 230168, 31962, 'creature_constitution', '1000'
    UNION ALL SELECT 230169, 31963, 'lair_cell', '4115626'
    UNION ALL SELECT 230170, 31963, 'lair_slot_positions', '-53.0,-70.4,-179.8;-57.0,-71.1,-182.8'
    UNION ALL SELECT 230171, 31963, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 230172, 31963, 'lair_fix_position', '1'
    UNION ALL SELECT 230173, 31963, 'lair_invisible', '1'
    UNION ALL SELECT 230174, 31963, 'lair_wave_size', '2'
    UNION ALL SELECT 230175, 31963, 'lair_passive_waves', '3'
    UNION ALL SELECT 230176, 31963, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 230177, 31963, 'lair_creatures_respawn_delay', '180000'
    UNION ALL SELECT 230178, 31963, 'lair_sight', '20'
    UNION ALL SELECT 230179, 31963, 'creature_xp', '0'
    UNION ALL SELECT 230180, 31963, 'creature_health', '1000'
    UNION ALL SELECT 230181, 31963, 'creature_strength', '1000'
    UNION ALL SELECT 230182, 31963, 'creature_constitution', '1000'
    UNION ALL SELECT 230183, 31964, 'lair_cell', '4115626'
    UNION ALL SELECT 230184, 31964, 'lair_slot_positions', '-98.0,-69.6,-96.8'
    UNION ALL SELECT 230185, 31964, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 230186, 31964, 'lair_fix_position', '1'
    UNION ALL SELECT 230187, 31964, 'lair_invisible', '1'
    UNION ALL SELECT 230188, 31964, 'lair_wave_size', '1'
    UNION ALL SELECT 230189, 31964, 'lair_passive_waves', '3'
    UNION ALL SELECT 230190, 31964, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 230191, 31964, 'lair_creatures_respawn_delay', '180000'
    UNION ALL SELECT 230192, 31964, 'lair_sight', '20'
    UNION ALL SELECT 230193, 31964, 'creature_xp', '0'
    UNION ALL SELECT 230194, 31964, 'creature_health', '1000'
    UNION ALL SELECT 230195, 31964, 'creature_strength', '1000'
    UNION ALL SELECT 230196, 31964, 'creature_constitution', '1000'
    UNION ALL SELECT 230197, 31965, 'lair_cell', '4115626'
    UNION ALL SELECT 230198, 31965, 'lair_slot_positions', '-123.0,-70.0,-174.8'
    UNION ALL SELECT 230199, 31965, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 230200, 31965, 'lair_fix_position', '1'
    UNION ALL SELECT 230201, 31965, 'lair_invisible', '1'
    UNION ALL SELECT 230202, 31965, 'lair_wave_size', '1'
    UNION ALL SELECT 230203, 31965, 'lair_passive_waves', '3'
    UNION ALL SELECT 230204, 31965, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 230205, 31965, 'lair_creatures_respawn_delay', '180000'
    UNION ALL SELECT 230206, 31965, 'lair_sight', '20'
    UNION ALL SELECT 230207, 31965, 'creature_xp', '0'
    UNION ALL SELECT 230208, 31965, 'creature_health', '1000'
    UNION ALL SELECT 230209, 31965, 'creature_strength', '1000'
    UNION ALL SELECT 230210, 31965, 'creature_constitution', '1000'
    UNION ALL SELECT 230211, 31966, 'lair_cell', '4115626'
    UNION ALL SELECT 230212, 31966, 'lair_slot_positions', '-85.0,-101.0,-144.8'
    UNION ALL SELECT 230213, 31966, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 230214, 31966, 'lair_fix_position', '1'
    UNION ALL SELECT 230215, 31966, 'lair_invisible', '1'
    UNION ALL SELECT 230216, 31966, 'lair_wave_size', '1'
    UNION ALL SELECT 230217, 31966, 'lair_passive_waves', '3'
    UNION ALL SELECT 230218, 31966, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 230219, 31966, 'lair_creatures_respawn_delay', '180000'
    UNION ALL SELECT 230220, 31966, 'lair_sight', '20'
    UNION ALL SELECT 230221, 31966, 'creature_xp', '0'
    UNION ALL SELECT 230222, 31966, 'creature_health', '1000'
    UNION ALL SELECT 230223, 31966, 'creature_strength', '1000'
    UNION ALL SELECT 230224, 31966, 'creature_constitution', '1000'
    UNION ALL SELECT 230225, 31967, 'lair_cell', '4115627'
    UNION ALL SELECT 230226, 31967, 'lair_slot_positions', '-68.5,-68.6,-100.3'
    UNION ALL SELECT 230227, 31967, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 230228, 31967, 'lair_fix_position', '1'
    UNION ALL SELECT 230229, 31967, 'lair_invisible', '1'
    UNION ALL SELECT 230230, 31967, 'lair_wave_size', '1'
    UNION ALL SELECT 230231, 31967, 'lair_passive_waves', '3'
    UNION ALL SELECT 230232, 31967, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 230233, 31967, 'lair_creatures_respawn_delay', '180000'
    UNION ALL SELECT 230234, 31967, 'lair_sight', '20'
    UNION ALL SELECT 230235, 31967, 'creature_xp', '0'
    UNION ALL SELECT 230236, 31967, 'creature_health', '1000'
    UNION ALL SELECT 230237, 31967, 'creature_strength', '1000'
    UNION ALL SELECT 230238, 31967, 'creature_constitution', '1000'
    UNION ALL SELECT 230239, 31968, 'lair_cell', '4115627'
    UNION ALL SELECT 230240, 31968, 'lair_slot_positions', '-58.5,-68.9,-94.3'
    UNION ALL SELECT 230241, 31968, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 230242, 31968, 'lair_fix_position', '1'
    UNION ALL SELECT 230243, 31968, 'lair_invisible', '1'
    UNION ALL SELECT 230244, 31968, 'lair_wave_size', '1'
    UNION ALL SELECT 230245, 31968, 'lair_passive_waves', '3'
    UNION ALL SELECT 230246, 31968, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 230247, 31968, 'lair_creatures_respawn_delay', '180000'
    UNION ALL SELECT 230248, 31968, 'lair_sight', '20'
    UNION ALL SELECT 230249, 31968, 'creature_xp', '0'
    UNION ALL SELECT 230250, 31968, 'creature_health', '1000'
    UNION ALL SELECT 230251, 31968, 'creature_strength', '1000'
    UNION ALL SELECT 230252, 31968, 'creature_constitution', '1000'
    UNION ALL SELECT 230253, 31969, 'lair_cell', '4115628'
    UNION ALL SELECT 230254, 31969, 'lair_slot_positions', '-19.8,-79.6,-144.7'
    UNION ALL SELECT 230255, 31969, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 230256, 31969, 'lair_fix_position', '1'
    UNION ALL SELECT 230257, 31969, 'lair_invisible', '1'
    UNION ALL SELECT 230258, 31969, 'lair_wave_size', '1'
    UNION ALL SELECT 230259, 31969, 'lair_passive_waves', '3'
    UNION ALL SELECT 230260, 31969, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 230261, 31969, 'lair_creatures_respawn_delay', '180000'
    UNION ALL SELECT 230262, 31969, 'lair_sight', '20'
    UNION ALL SELECT 230263, 31969, 'creature_xp', '0'
    UNION ALL SELECT 230264, 31969, 'creature_health', '1000'
    UNION ALL SELECT 230265, 31969, 'creature_strength', '1000'
    UNION ALL SELECT 230266, 31969, 'creature_constitution', '1000'
    UNION ALL SELECT 230267, 31970, 'lair_cell', '4115628'
    UNION ALL SELECT 230268, 31970, 'lair_slot_positions', '-58.8,-91.7,-151.7'
    UNION ALL SELECT 230269, 31970, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 230270, 31970, 'lair_fix_position', '1'
    UNION ALL SELECT 230271, 31970, 'lair_invisible', '1'
    UNION ALL SELECT 230272, 31970, 'lair_wave_size', '1'
    UNION ALL SELECT 230273, 31970, 'lair_passive_waves', '3'
    UNION ALL SELECT 230274, 31970, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 230275, 31970, 'lair_creatures_respawn_delay', '180000'
    UNION ALL SELECT 230276, 31970, 'lair_sight', '20'
    UNION ALL SELECT 230277, 31970, 'creature_xp', '0'
    UNION ALL SELECT 230278, 31970, 'creature_health', '1000'
    UNION ALL SELECT 230279, 31970, 'creature_strength', '1000'
    UNION ALL SELECT 230280, 31970, 'creature_constitution', '1000'
    UNION ALL SELECT 230281, 31971, 'lair_cell', '4115629'
    UNION ALL SELECT 230282, 31971, 'lair_slot_positions', '-89.9,-102.3,-116.0'
    UNION ALL SELECT 230283, 31971, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 230284, 31971, 'lair_fix_position', '1'
    UNION ALL SELECT 230285, 31971, 'lair_invisible', '1'
    UNION ALL SELECT 230286, 31971, 'lair_wave_size', '1'
    UNION ALL SELECT 230287, 31971, 'lair_passive_waves', '3'
    UNION ALL SELECT 230288, 31971, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 230289, 31971, 'lair_creatures_respawn_delay', '180000'
    UNION ALL SELECT 230290, 31971, 'lair_sight', '20'
    UNION ALL SELECT 230291, 31971, 'creature_xp', '0'
    UNION ALL SELECT 230292, 31971, 'creature_health', '1000'
    UNION ALL SELECT 230293, 31971, 'creature_strength', '1000'
    UNION ALL SELECT 230294, 31971, 'creature_constitution', '1000'
    UNION ALL SELECT 230295, 31972, 'lair_cell', '4115629'
    UNION ALL SELECT 230296, 31972, 'lair_slot_positions', '-82.9,-99.4,-89.0'
    UNION ALL SELECT 230297, 31972, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 230298, 31972, 'lair_fix_position', '1'
    UNION ALL SELECT 230299, 31972, 'lair_invisible', '1'
    UNION ALL SELECT 230300, 31972, 'lair_wave_size', '1'
    UNION ALL SELECT 230301, 31972, 'lair_passive_waves', '3'
    UNION ALL SELECT 230302, 31972, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 230303, 31972, 'lair_creatures_respawn_delay', '180000'
    UNION ALL SELECT 230304, 31972, 'lair_sight', '20'
    UNION ALL SELECT 230305, 31972, 'creature_xp', '0'
    UNION ALL SELECT 230306, 31972, 'creature_health', '1000'
    UNION ALL SELECT 230307, 31972, 'creature_strength', '1000'
    UNION ALL SELECT 230308, 31972, 'creature_constitution', '1000'
  ) v INNER JOIN attributes a ON (a.name = v.name);

SET FOREIGN_KEY_CHECKS = @park_checks;

INSERT INTO config_zone_scripts (planet_id, file, priority)
  SELECT 2, 'script/quests/nightsisters/cave.cs', 0 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM config_zone_scripts WHERE planet_id = 2 AND file = 'script/quests/nightsisters/cave.cs');

