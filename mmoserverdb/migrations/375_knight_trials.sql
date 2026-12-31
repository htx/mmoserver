-- The trials of a knight (docs/JEDI.md), written by tools/reference/knights_sql.py: edit that, not this. The animals and officers that weren't here yet, where those stand
-- whom one can't meet by chance, and the quest that keeps how far somebody is. data/script/jedi/knights.cs does the rest.
--
-- Needs migrations 253, 256, 265, 360 and 367. Safe to run twice; without it nobody can begin these trials.
USE swganh;

CREATE TEMPORARY TABLE knight_kinds (id INT UNSIGNED NOT NULL PRIMARY KEY, kin VARCHAR(60) NOT NULL, like_id BIGINT UNSIGNED NOT NULL DEFAULT 0, model VARCHAR(120) NOT NULL, name VARCHAR(60) NOT NULL,
  level INT NOT NULL, planet INT NULL COMMENT 'wild ones: where') DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;
CREATE TEMPORARY TABLE knight_lines (npc_id INT UNSIGNED NOT NULL, name VARCHAR(64) NOT NULL, value VARCHAR(64) NOT NULL, PRIMARY KEY (npc_id, name)) DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;

INSERT INTO knight_kinds (id, kin, model, name, level, planet) VALUES
  (25151, 'stintaril_scavenger', 'object/mobile/shared_stintaril_hue.iff', 'stintaril_prowler', 83, 9),
  (25152, 'blurrg', 'object/mobile/shared_blurrg_hue.iff', 'blurrg_raptor', 141, 3),
  (25153, 'peko_peko', 'object/mobile/shared_peko_peko_hue.iff', 'peko_peko_albatross', 155, 5),
  (25154, 'graul', 'object/mobile/shared_graul_hue.iff', 'graul_marauder', 173, 1),
  (25155, 'enraged_kimogila', 'object/mobile/shared_acklay_hue.iff', 'geonosian_acklay_bunker_boss', 157, NULL),
  (25156, 'gaping_spider_queen', 'object/mobile/shared_gaping_spider_recluse_giant_kiin_dray.iff', 'gaping_spider_recluse_giant_kiin_dray', 126, NULL),
  (25157, 'nightsister_spell_weaver', 'object/mobile/shared_dressed_dathomir_nightsister_elder.iff', 'nightsister_elder', 278, NULL),
  (25158, 'storm_commando', 'object/mobile/shared_dressed_imperial_general_m.iff', 'imperial_general', 28, NULL),
  (25159, 'storm_commando', 'object/mobile/shared_dressed_imperial_general_m.iff', 'imperial_high_general', 29, NULL),
  (25160, 'storm_commando', 'object/mobile/shared_dressed_imperial_general_m.iff', 'imperial_surface_marshal', 30, NULL),
  (25161, 'rebel_commando', 'object/mobile/shared_dressed_rebel_general_moncal_male_01.iff', 'rebel_general', 28, NULL),
  (25162, 'rebel_commando', 'object/mobile/shared_dressed_rebel_high_general_human_male_01.iff', 'rebel_high_general', 29, NULL),
  (25163, 'rebel_commando', 'object/mobile/shared_dressed_rebel_surface_marshal_human_male_01.iff', 'rebel_surface_marshal', 30, NULL),
  (25164, 'rebel_commando', 'object/mobile/shared_dressed_rebel_commando_human_male_01.iff', 'rebel_commando', 29, NULL);
INSERT INTO knight_lines VALUES
  (25151, 'creature_ham_min', '12000'), (25151, 'creature_ham_max', '15000'), (25151, 'creature_damage_min', '595'), (25151, 'creature_damage_max', '900'), (25151, 'creature_tohit', '55'),
  (25151, 'creature_xp', '23500'), (25151, 'armor_rating', 'Light'), (25151, 'spec_atk_1', 'Stunning Strike'), (25151, 'creature_is_aggressive', '1'), (25151, 'killer', '1'),
  (25151, 'creature_health', '13500'), (25151, 'creature_action', '13500'), (25151, 'creature_mind', '13500'), (25151, 'cat_armor_effectiveness.armor_eff_elemental_acid', '40'), (25151, 'cat_armor_effectiveness.armor_eff_blast', '40'),
  (25151, 'cat_armor_effectiveness.armor_eff_elemental_cold', '40'), (25151, 'cat_armor_effectiveness.armor_eff_elemental_electrical', '40'), (25151, 'cat_armor_effectiveness.armor_eff_energy', '40'), (25151, 'cat_armor_effectiveness.armor_eff_elemental_heat', '40'), (25151, 'cat_armor_effectiveness.armor_eff_kinetic', '40'),
  (25151, 'cat_armor_effectiveness.armor_eff_restraint', '40'), (25151, 'cat_armor_vulnerability.armor_eff_stun', '-'), (25152, 'creature_ham_min', '62000'), (25152, 'creature_ham_max', '75000'), (25152, 'creature_damage_min', '945'),
  (25152, 'creature_damage_max', '1600'), (25152, 'creature_tohit', '55'), (25152, 'creature_xp', '64500'), (25152, 'armor_rating', 'Medium'), (25152, 'spec_atk_1', 'Stunning Strike'),
  (25152, 'spec_atk_2', 'Blinding Strike'), (25152, 'creature_is_aggressive', '1'), (25152, 'killer', '1'), (25152, 'creature_health', '68500'), (25152, 'creature_action', '68500'),
  (25152, 'creature_mind', '68500'), (25152, 'cat_armor_effectiveness.armor_eff_elemental_acid', '20'), (25152, 'cat_armor_effectiveness.armor_eff_blast', '20'), (25152, 'cat_armor_effectiveness.armor_eff_elemental_cold', '20'), (25152, 'cat_armor_effectiveness.armor_eff_elemental_electrical', '20'),
  (25152, 'cat_armor_effectiveness.armor_eff_energy', '20'), (25152, 'cat_armor_effectiveness.armor_eff_elemental_heat', '20'), (25152, 'cat_armor_effectiveness.armor_eff_kinetic', '20'), (25152, 'cat_armor_effectiveness.armor_eff_restraint', '20'), (25152, 'cat_armor_effectiveness.armor_eff_stun', '20'),
  (25153, 'creature_ham_min', '81000'), (25153, 'creature_ham_max', '99000'), (25153, 'creature_damage_min', '1540'), (25153, 'creature_damage_max', '1550'), (25153, 'creature_tohit', '55'),
  (25153, 'creature_xp', '77300'), (25153, 'armor_rating', 'Medium'), (25153, 'spec_atk_1', 'Area Combo'), (25153, 'spec_atk_2', 'Force Strike'), (25153, 'creature_is_aggressive', '1'),
  (25153, 'killer', '1'), (25153, 'creature_health', '90000'), (25153, 'creature_action', '90000'), (25153, 'creature_mind', '90000'), (25153, 'cat_armor_effectiveness.armor_eff_elemental_acid', '25'),
  (25153, 'cat_armor_special_protection.armor_eff_blast', '30'), (25153, 'cat_armor_special_protection.armor_eff_elemental_cold', '80'), (25153, 'cat_armor_special_protection.armor_eff_elemental_electrical', '90'), (25153, 'cat_armor_special_protection.armor_eff_energy', '80'), (25153, 'cat_armor_special_protection.armor_eff_elemental_heat', '80'),
  (25153, 'cat_armor_special_protection.armor_eff_kinetic', '100'), (25153, 'cat_armor_effectiveness.armor_eff_restraint', '25'), (25153, 'cat_armor_effectiveness.armor_eff_stun', '25'), (25154, 'creature_ham_min', '102000'), (25154, 'creature_ham_max', '125000'),
  (25154, 'creature_damage_min', '1095'), (25154, 'creature_damage_max', '1900'), (25154, 'creature_tohit', '55'), (25154, 'creature_xp', '95000'), (25154, 'armor_rating', 'Medium'),
  (25154, 'spec_atk_1', 'Open Wounds'), (25154, 'spec_atk_2', 'Stunning Strike'), (25154, 'creature_is_aggressive', '1'), (25154, 'killer', '1'), (25154, 'creature_health', '113500'),
  (25154, 'creature_action', '113500'), (25154, 'creature_mind', '113500'), (25154, 'cat_armor_special_protection.armor_eff_elemental_acid', '55'), (25154, 'cat_armor_special_protection.armor_eff_blast', '90'), (25154, 'cat_armor_special_protection.armor_eff_elemental_cold', '90'),
  (25154, 'cat_armor_special_protection.armor_eff_elemental_electrical', '55'), (25154, 'cat_armor_special_protection.armor_eff_energy', '55'), (25154, 'cat_armor_special_protection.armor_eff_elemental_heat', '90'), (25154, 'cat_armor_special_protection.armor_eff_kinetic', '75'), (25154, 'cat_armor_vulnerability.armor_eff_restraint', '-'),
  (25154, 'cat_armor_special_protection.armor_eff_stun', '55'), (25155, 'creature_ham_min', '108000'), (25155, 'creature_ham_max', '132000'), (25155, 'creature_damage_min', '935'), (25155, 'creature_damage_max', '1580'),
  (25155, 'creature_tohit', '55'), (25155, 'creature_xp', '79400'), (25155, 'armor_rating', 'Medium'), (25155, 'spec_atk_1', 'Crippling Strike'), (25155, 'spec_atk_2', 'Area Combo'),
  (25155, 'creature_is_aggressive', '1'), (25155, 'killer', '1'), (25155, 'creature_health', '120000'), (25155, 'creature_action', '120000'), (25155, 'creature_mind', '120000'),
  (25155, 'cat_armor_effectiveness.armor_eff_elemental_acid', '30'), (25155, 'cat_armor_special_protection.armor_eff_blast', '55'), (25155, 'cat_armor_special_protection.armor_eff_elemental_cold', '45'), (25155, 'cat_armor_effectiveness.armor_eff_elemental_electrical', '30'), (25155, 'cat_armor_special_protection.armor_eff_energy', '45'),
  (25155, 'cat_armor_special_protection.armor_eff_elemental_heat', '55'), (25155, 'cat_armor_special_protection.armor_eff_kinetic', '30'), (25155, 'cat_armor_effectiveness.armor_eff_restraint', '30'), (25155, 'cat_armor_effectiveness.armor_eff_stun', '30'), (25155, 'creature_is_roaming', '0'),
  (25156, 'creature_ham_min', '41000'), (25156, 'creature_ham_max', '50000'), (25156, 'creature_damage_min', '830'), (25156, 'creature_damage_max', '1370'), (25156, 'creature_tohit', '55'),
  (25156, 'creature_xp', '49300'), (25156, 'armor_rating', 'Medium'), (25156, 'spec_atk_1', 'Poison Spray'), (25156, 'spec_atk_2', 'Strong Poison'), (25156, 'creature_is_aggressive', '1'),
  (25156, 'killer', '1'), (25156, 'creature_health', '45500'), (25156, 'creature_action', '45500'), (25156, 'creature_mind', '45500'), (25156, 'cat_armor_effectiveness.armor_eff_elemental_acid', '15'),
  (25156, 'cat_armor_special_protection.armor_eff_blast', '35'), (25156, 'cat_armor_special_protection.armor_eff_elemental_cold', '30'), (25156, 'cat_armor_special_protection.armor_eff_elemental_electrical', '30'), (25156, 'cat_armor_special_protection.armor_eff_energy', '55'), (25156, 'cat_armor_special_protection.armor_eff_elemental_heat', '30'),
  (25156, 'cat_armor_special_protection.armor_eff_kinetic', '55'), (25156, 'cat_armor_effectiveness.armor_eff_restraint', '15'), (25156, 'cat_armor_special_protection.armor_eff_stun', '30'), (25156, 'creature_is_roaming', '0'), (25157, 'creature_ham_min', '321000'),
  (25157, 'creature_ham_max', '392000'), (25157, 'creature_damage_min', '1520'), (25157, 'creature_damage_max', '2750'), (25157, 'creature_tohit', '55'), (25157, 'creature_xp', '26654'),
  (25157, 'armor_rating', 'Heavy'), (25157, 'spec_atk_1', 'Crippling Strike'), (25157, 'spec_atk_2', 'Force Strike'), (25157, 'creature_is_aggressive', '1'), (25157, 'killer', '1'),
  (25157, 'creature_health', '356500'), (25157, 'creature_action', '356500'), (25157, 'creature_mind', '356500'), (25157, 'cat_armor_special_protection.armor_eff_elemental_acid', '100'), (25157, 'cat_armor_effectiveness.armor_eff_blast', '25'),
  (25157, 'cat_armor_special_protection.armor_eff_elemental_cold', '100'), (25157, 'cat_armor_special_protection.armor_eff_elemental_electrical', '100'), (25157, 'cat_armor_effectiveness.armor_eff_energy', '25'), (25157, 'cat_armor_special_protection.armor_eff_elemental_heat', '100'), (25157, 'cat_armor_special_protection.armor_eff_kinetic', '100'),
  (25157, 'cat_armor_vulnerability.armor_eff_restraint', '-'), (25157, 'cat_armor_special_protection.armor_eff_stun', '100'), (25157, 'creature_is_roaming', '0'), (25158, 'creature_ham_min', '8200'), (25158, 'creature_ham_max', '10000'),
  (25158, 'creature_damage_min', '270'), (25158, 'creature_damage_max', '280'), (25158, 'creature_tohit', '37'), (25158, 'creature_xp', '2914'), (25158, 'armor_rating', 'None'),
  (25158, 'creature_health', '9100'), (25158, 'creature_action', '9100'), (25158, 'creature_mind', '9100'), (25158, 'cat_armor_special_protection.armor_eff_elemental_acid', '30'), (25158, 'cat_armor_effectiveness.armor_eff_blast', '20'),
  (25158, 'cat_armor_special_protection.armor_eff_elemental_cold', '30'), (25158, 'cat_armor_vulnerability.armor_eff_elemental_electrical', '-'), (25158, 'cat_armor_effectiveness.armor_eff_energy', '20'), (25158, 'cat_armor_vulnerability.armor_eff_elemental_heat', '-'), (25158, 'cat_armor_effectiveness.armor_eff_kinetic', '20'),
  (25158, 'cat_armor_vulnerability.armor_eff_restraint', '-'), (25158, 'cat_armor_vulnerability.armor_eff_stun', '-'), (25159, 'creature_ham_min', '8300'), (25159, 'creature_ham_max', '10100'), (25159, 'creature_damage_min', '280'),
  (25159, 'creature_damage_max', '290'), (25159, 'creature_tohit', '37'), (25159, 'creature_xp', '3005'), (25159, 'armor_rating', 'None'), (25159, 'creature_health', '9200'),
  (25159, 'creature_action', '9200'), (25159, 'creature_mind', '9200'), (25159, 'cat_armor_special_protection.armor_eff_elemental_acid', '35'), (25159, 'cat_armor_effectiveness.armor_eff_blast', '20'), (25159, 'cat_armor_special_protection.armor_eff_elemental_cold', '35'),
  (25159, 'cat_armor_vulnerability.armor_eff_elemental_electrical', '-'), (25159, 'cat_armor_effectiveness.armor_eff_energy', '20'), (25159, 'cat_armor_vulnerability.armor_eff_elemental_heat', '-'), (25159, 'cat_armor_effectiveness.armor_eff_kinetic', '20'), (25159, 'cat_armor_vulnerability.armor_eff_restraint', '-'),
  (25159, 'cat_armor_vulnerability.armor_eff_stun', '-'), (25160, 'creature_ham_min', '8400'), (25160, 'creature_ham_max', '10200'), (25160, 'creature_damage_min', '290'), (25160, 'creature_damage_max', '300'),
  (25160, 'creature_tohit', '37'), (25160, 'creature_xp', '3097'), (25160, 'armor_rating', 'None'), (25160, 'creature_health', '9300'), (25160, 'creature_action', '9300'),
  (25160, 'creature_mind', '9300'), (25160, 'cat_armor_special_protection.armor_eff_elemental_acid', '40'), (25160, 'cat_armor_effectiveness.armor_eff_blast', '20'), (25160, 'cat_armor_special_protection.armor_eff_elemental_cold', '40'), (25160, 'cat_armor_vulnerability.armor_eff_elemental_electrical', '-'),
  (25160, 'cat_armor_effectiveness.armor_eff_energy', '20'), (25160, 'cat_armor_vulnerability.armor_eff_elemental_heat', '-'), (25160, 'cat_armor_effectiveness.armor_eff_kinetic', '20'), (25160, 'cat_armor_vulnerability.armor_eff_restraint', '-'), (25160, 'cat_armor_vulnerability.armor_eff_stun', '-'),
  (25161, 'creature_ham_min', '8200'), (25161, 'creature_ham_max', '10000'), (25161, 'creature_damage_min', '270'), (25161, 'creature_damage_max', '280'), (25161, 'creature_tohit', '37'),
  (25161, 'creature_xp', '2914'), (25161, 'armor_rating', 'None'), (25161, 'creature_health', '9100'), (25161, 'creature_action', '9100'), (25161, 'creature_mind', '9100'),
  (25161, 'cat_armor_vulnerability.armor_eff_elemental_acid', '-'), (25161, 'cat_armor_effectiveness.armor_eff_blast', '15'), (25161, 'cat_armor_vulnerability.armor_eff_elemental_cold', '-'), (25161, 'cat_armor_special_protection.armor_eff_elemental_electrical', '35'), (25161, 'cat_armor_effectiveness.armor_eff_energy', '15'),
  (25161, 'cat_armor_special_protection.armor_eff_elemental_heat', '35'), (25161, 'cat_armor_effectiveness.armor_eff_kinetic', '15'), (25161, 'cat_armor_vulnerability.armor_eff_restraint', '-'), (25161, 'cat_armor_vulnerability.armor_eff_stun', '-'), (25162, 'creature_ham_min', '8300'),
  (25162, 'creature_ham_max', '10100'), (25162, 'creature_damage_min', '280'), (25162, 'creature_damage_max', '290'), (25162, 'creature_tohit', '37'), (25162, 'creature_xp', '3005'),
  (25162, 'armor_rating', 'None'), (25162, 'creature_health', '9200'), (25162, 'creature_action', '9200'), (25162, 'creature_mind', '9200'), (25162, 'cat_armor_vulnerability.armor_eff_elemental_acid', '-'),
  (25162, 'cat_armor_effectiveness.armor_eff_blast', '20'), (25162, 'cat_armor_vulnerability.armor_eff_elemental_cold', '-'), (25162, 'cat_armor_special_protection.armor_eff_elemental_electrical', '35'), (25162, 'cat_armor_effectiveness.armor_eff_energy', '20'), (25162, 'cat_armor_special_protection.armor_eff_elemental_heat', '35'),
  (25162, 'cat_armor_effectiveness.armor_eff_kinetic', '20'), (25162, 'cat_armor_vulnerability.armor_eff_restraint', '-'), (25162, 'cat_armor_vulnerability.armor_eff_stun', '-'), (25163, 'creature_ham_min', '8400'), (25163, 'creature_ham_max', '10200'),
  (25163, 'creature_damage_min', '290'), (25163, 'creature_damage_max', '300'), (25163, 'creature_tohit', '37'), (25163, 'creature_xp', '3097'), (25163, 'armor_rating', 'None'),
  (25163, 'creature_health', '9300'), (25163, 'creature_action', '9300'), (25163, 'creature_mind', '9300'), (25163, 'cat_armor_vulnerability.armor_eff_elemental_acid', '-'), (25163, 'cat_armor_effectiveness.armor_eff_blast', '20'),
  (25163, 'cat_armor_vulnerability.armor_eff_elemental_cold', '-'), (25163, 'cat_armor_special_protection.armor_eff_elemental_electrical', '40'), (25163, 'cat_armor_effectiveness.armor_eff_energy', '20'), (25163, 'cat_armor_special_protection.armor_eff_elemental_heat', '40'), (25163, 'cat_armor_effectiveness.armor_eff_kinetic', '20'),
  (25163, 'cat_armor_vulnerability.armor_eff_restraint', '-'), (25163, 'cat_armor_vulnerability.armor_eff_stun', '-'), (25164, 'creature_ham_min', '8100'), (25164, 'creature_ham_max', '9900'), (25164, 'creature_damage_min', '280'),
  (25164, 'creature_damage_max', '290'), (25164, 'creature_tohit', '37'), (25164, 'creature_xp', '3005'), (25164, 'armor_rating', 'None'), (25164, 'creature_health', '9000'),
  (25164, 'creature_action', '9000'), (25164, 'creature_mind', '9000'), (25164, 'cat_armor_vulnerability.armor_eff_elemental_acid', '-'), (25164, 'cat_armor_effectiveness.armor_eff_blast', '20'), (25164, 'cat_armor_vulnerability.armor_eff_elemental_cold', '-'),
  (25164, 'cat_armor_special_protection.armor_eff_elemental_electrical', '30'), (25164, 'cat_armor_effectiveness.armor_eff_energy', '20'), (25164, 'cat_armor_special_protection.armor_eff_elemental_heat', '30'), (25164, 'cat_armor_effectiveness.armor_eff_kinetic', '20'), (25164, 'cat_armor_vulnerability.armor_eff_restraint', '-'),
  (25164, 'cat_armor_vulnerability.armor_eff_stun', '-');

UPDATE knight_kinds k SET k.like_id = IFNULL((SELECT MIN(n.id) FROM non_persistent_npcs n WHERE n.stf_variable_id = k.kin), 0);
INSERT IGNORE INTO non_persistent_npcs (id, family, species_id, loot_group_id, type, stf_variable_id, stf_file_id, level, faction, posture, moodID, state, scale)
  SELECT k.id, n.family, n.species_id, n.loot_group_id, k.model, k.name, 'mob/creature_names', k.level, n.faction, n.posture, n.moodID, n.state, n.scale
    FROM knight_kinds k INNER JOIN non_persistent_npcs n ON (n.id = k.like_id);
-- all that isn't said here is as with their kin
INSERT IGNORE INTO non_persistent_npc_attributes (npc_id, attribute_id, value, `order`)
  SELECT l.npc_id, a.id, l.value, 0 FROM knight_lines l INNER JOIN attributes a ON (a.name = l.name) INNER JOIN non_persistent_npcs n ON (n.id = l.npc_id);
INSERT IGNORE INTO non_persistent_npc_attributes (npc_id, attribute_id, value, `order`)
  SELECT k.id, v.attribute_id, v.value, v.`order` FROM knight_kinds k INNER JOIN non_persistent_npc_attributes v ON (v.npc_id = k.like_id) INNER JOIN attributes a ON (a.id = v.attribute_id)
   WHERE a.name NOT LIKE 'cat\_armor\_%' AND a.name NOT LIKE 'spec\_atk\_%';

-- Those of the wild come out of lairs like their kin's, one kind of lair more in the planet's area ("wild spawns": guide; how many: ours).
CREATE TEMPORARY TABLE knight_lairs (id INT UNSIGNED NOT NULL PRIMARY KEY, npc_id INT UNSIGNED NOT NULL, like_lair BIGINT UNSIGNED NOT NULL, planet INT NOT NULL, area BIGINT UNSIGNED NOT NULL DEFAULT 0) DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;
INSERT INTO knight_lairs (id, npc_id, like_lair, planet) SELECT k.id + 4961, k.id, MIN(l.id), k.planet FROM knight_kinds k INNER JOIN creature_groups g ON (g.creature_id = k.like_id) INNER JOIN lairs l ON (l.creature_group = g.creature_group_id)
  WHERE k.planet IS NOT NULL GROUP BY k.id, k.planet;
UPDATE knight_lairs b SET b.area = (SELECT l.creature_spawn_region FROM lairs l INNER JOIN spawns s ON (s.id = l.creature_spawn_region) WHERE s.spawn_planet = b.planet GROUP BY l.creature_spawn_region
   ORDER BY COUNT(*) DESC, l.creature_spawn_region LIMIT 1);
INSERT IGNORE INTO lair_templates (id, lair_object_string, stf_name, stf_file, stf_detail_name, stf_detail_file, wild_name)
  SELECT b.id, t.lair_object_string, t.stf_name, t.stf_file, t.stf_detail_name, t.stf_detail_file, t.wild_name FROM knight_lairs b INNER JOIN lairs l ON (l.id = b.like_lair) INNER JOIN lair_templates t ON (t.id = l.lair_template);
-- creature_groups points at a table that isn't there (docs/SPAWNS.md)
SET FOREIGN_KEY_CHECKS = 0;
INSERT IGNORE INTO creature_groups (id, creature_group_id, creature_id) SELECT b.id, b.id, b.npc_id FROM knight_lairs b;
SET FOREIGN_KEY_CHECKS = 1;
INSERT IGNORE INTO lairs (id, creature_spawn_region, family, faction, lair_template, creature_group, count, spawn_x, spawn_y, spawn_z, spawn_dir_Y, spawn_dir_W)
  SELECT b.id, b.area, l.family, l.faction, b.id, b.id, GREATEST(l.count, 2), l.spawn_x, l.spawn_y, l.spawn_z, l.spawn_dir_Y, l.spawn_dir_W FROM knight_lairs b INNER JOIN lairs l ON (l.id = b.like_lair);
INSERT IGNORE INTO lair_attributes (id, lair_id, attribute_id, value, `order`) SELECT v.id, b.id, v.attribute_id, v.value, v.`order` FROM knight_lairs b INNER JOIN lair_attributes v ON (v.lair_id = b.like_lair);

CREATE TABLE IF NOT EXISTS knight_foes (
  id INT UNSIGNED NOT NULL,
  planet_id INT UNSIGNED NOT NULL,
  npc_id BIGINT UNSIGNED NOT NULL COMMENT 'non_persistent_npcs',
  number INT UNSIGNED NOT NULL DEFAULT 1,
  building_id BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '0: in the open, on the ground',
  room INT UNSIGNED NOT NULL DEFAULT 0 COMMENT 'the number of its room',
  x FLOAT NOT NULL, y FLOAT NOT NULL, z FLOAT NOT NULL,
  spread FLOAT NOT NULL DEFAULT 0 COMMENT 'metres around it in which they stand',
  seconds INT UNSIGNED NOT NULL COMMENT 'after its death until there is another one',
  source VARCHAR(200) NOT NULL DEFAULT '',
  PRIMARY KEY (id), KEY planet (planet_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci COMMENT='Who stands around for the trials of a knight';

INSERT IGNORE INTO knight_foes (id, planet_id, npc_id, number, building_id, room, x, y, z, spread, seconds, source) VALUES
  (1, 8, (SELECT MIN(id) FROM non_persistent_npcs WHERE stf_variable_id = 'storm_commando'), 6, 0, 0, -1134, 0, -3890, 45, 300, 'Bestine, the Imperial hilltop bunker: guide; how many, how often: ours'),
  (2, 5, (SELECT MIN(id) FROM non_persistent_npcs WHERE stf_variable_id = 'storm_commando'), 6, 0, 0, 2174, 0, -3700, 60, 300, 'Emperor''s Retreat, the hills: guide; the rest ours'),
  (3, 5, (SELECT MIN(id) FROM non_persistent_npcs WHERE stf_variable_id = 'storm_commando'), 6, 0, 0, 2369, 0, -4110, 60, 300, 'the same'),
  (4, 1, 25164, 6, 0, 0, -6850, 0, 5500, 60, 300, 'the abandoned Rebel base, round the main building: guide; the rest ours'),
  (5, 1, 25164, 5, 0, 0, -6985, 0, 5388, 60, 300, 'the same'),
  (6, 9, 25164, 6, 0, 0, -290, 0, 4800, 60, 300, 'the mining outpost: guide; the rest ours'),
  (7, 0, 25160, 5, 0, 0, 4660, 0, -5784, 60, 900, 'the base near Bela Vistal: guide, with an hour; it belongs to one side here: ours'),
  (8, 0, 25159, 1, 0, 0, 4660, 0, -5784, 60, 900, 'the same'),
  (9, 0, 25158, 2, 0, 0, 4660, 0, -5784, 60, 900, 'the same'),
  (10, 5, 25160, 1, 0, 0, -5490, 0, 90, 80, 900, 'the base near the Lake Retreat: guide'),
  (11, 0, 25163, 5, 0, 0, -6480, 0, 5940, 70, 900, 'the Rebel hideout in the west: ours, since the base near Bela Vistal is the Empire''s here'),
  (12, 0, 25162, 1, 0, 0, -6480, 0, 5940, 70, 900, 'the same'),
  (13, 0, 25161, 2, 0, 0, -6480, 0, 5940, 70, 900, 'the same'),
  (14, 9, 25155, 1, 1627780, 43, 90, -34.5, -325, 0, 7200, 'the Geonosian laboratory''s last cave: guide'),
  (15, 2, 25156, 1, 3695701, 11, -90, -101, -105, 0, 7200, 'the Nightspider cave: guide, after the queen is dead; here it waits for nobody'),
  (16, 2, 25157, 1, 0, 0, -4040, 0, -110, 40, 3600, 'the Nightsister stronghold: guide; how often: ours');

-- how far he is
INSERT IGNORE INTO quest_definitions (quest_id, name, repeatable, wait_seconds) VALUES
  (12832, 'knight_trials', 1, 0);

INSERT IGNORE INTO jedi_settings (name, value, source) VALUES
  ('knight_points', 230, 'skill points in the disciplines and the Force''s branches before the trials of a knight: players'' guide, January 2005'),
  ('knight_branches', 2, 'complete branches of the disciplines, the same');

DROP TEMPORARY TABLE knight_kinds, knight_lines, knight_lairs;
