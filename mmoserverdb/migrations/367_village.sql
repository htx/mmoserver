-- The Village and the way to it (docs/VILLAGE.md), written by tools/reference/village_sql.py: edit that, not this. Who is asked by the old
-- man, the people and the enemies, what they say (keys of the client's texts), the things, the quests of the four phases with the client's
-- journal, and the clock of the phases. data/script/jedi does the rest.
--
-- Needs migrations 230 and 240. Safe to run twice; without it nobody hears of the Force.
USE swganh;

CREATE TABLE IF NOT EXISTS jedi_settings (
  name VARCHAR(40) NOT NULL PRIMARY KEY,
  value BIGINT NOT NULL,
  source VARCHAR(400) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci COMMENT='read every minute';

CREATE TABLE IF NOT EXISTS village_phase (
  id TINYINT UNSIGNED NOT NULL PRIMARY KEY,
  number INT UNSIGNED NOT NULL COMMENT 'counts on for ever: 0 is the first of the four, 4 the first again',
  begun_at BIGINT UNSIGNED NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci COMMENT='one row; sf_VillagePhase lets it go on';
INSERT IGNORE INTO village_phase (id, number, begun_at) VALUES (1, 0, UNIX_TIMESTAMP());

CREATE TABLE IF NOT EXISTS character_force_path (
  character_id BIGINT(20) UNSIGNED NOT NULL PRIMARY KEY,
  eligible_at BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT 'since then the old man looks for him; 0: not yet',
  visit_at BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT 'the next visit, by whomever, comes after that',
  CONSTRAINT fk_force_path_character FOREIGN KEY (character_id) REFERENCES characters (id) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;

CREATE TABLE IF NOT EXISTS character_force_professions (
  character_id BIGINT(20) UNSIGNED NOT NULL,
  place TINYINT UNSIGNED NOT NULL,
  badge_id INT(11) UNSIGNED NOT NULL COMMENT 'of the master',
  PRIMARY KEY (character_id, place),
  UNIQUE KEY uk_force_professions (character_id, badge_id),
  CONSTRAINT fk_force_professions_character FOREIGN KEY (character_id) REFERENCES characters (id) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci COMMENT='jedi_settings.hologrind: secret';

CREATE TABLE IF NOT EXISTS force_experience (
  force_type VARCHAR(32) NOT NULL,
  xp_type VARCHAR(64) NOT NULL,
  ratio INT UNSIGNED NOT NULL COMMENT 'so many for one',
  PRIMARY KEY (force_type, xp_type)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci COMMENT='what Paemos turns into what';

-- Each contribution to what the crafters of the second and third phase build together.
CREATE TABLE IF NOT EXISTS village_contributions (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
  phase INT UNSIGNED NOT NULL COMMENT 'village_phase.number',
  character_id BIGINT(20) UNSIGNED NOT NULL,
  part VARCHAR(40) NOT NULL,
  item_id BIGINT(20) UNSIGNED NOT NULL,
  quality FLOAT NOT NULL COMMENT '0 to 1',
  UNIQUE KEY uk_contributions_item (item_id),
  KEY ix_contributions_phase (phase, character_id),
  CONSTRAINT fk_contributions_character FOREIGN KEY (character_id) REFERENCES characters (id) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;

CREATE TABLE IF NOT EXISTS village_prizes (
  phase INT UNSIGNED NOT NULL,
  character_id BIGINT(20) UNSIGNED NOT NULL,
  uses INT UNSIGNED NOT NULL,
  given TINYINT(1) UNSIGNED NOT NULL DEFAULT 0,
  PRIMARY KEY (phase, character_id),
  CONSTRAINT fk_prizes_character FOREIGN KEY (character_id) REFERENCES characters (id) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci COMMENT='the best crafters of a phase; given out when they are met';

-- Rows of the client's journal (datatables/player/quests) that a quest shows: at a step, or with 0 as long as he is on it. Those of the
-- steps behind him are completed, and all when it is done.
CREATE TABLE IF NOT EXISTS quest_journal_rows (
  quest_id INT(10) UNSIGNED NOT NULL,
  step INT NOT NULL,
  journal_row SMALLINT(5) UNSIGNED NOT NULL,
  PRIMARY KEY (quest_id, step, journal_row)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;

INSERT IGNORE INTO jedi_settings (name, value, source) VALUES
  ('hologrind', 0, '1: nobody needs badges; each character has a secret list of professions, and mastering all of them makes the old man come'),
  ('professions', 5, 'how many are on that list; holocrons name all but the last'),
  ('badges_master', 1, 'players'' guides, August to December 2004'),
  ('badges_content', 2, 'The guides say 5, of the theme parks of Jabba, Nym and both sides, the two of the Warren and nine of the Corvette. As long as a character can only earn two of them here (Jabba''s and his side''s), 2: our own choice'),
  ('badges_exploration_jedi', 3, 'players'' guides, August to December 2004'),
  ('badges_exploration_dangerous', 2, 'players'' guides, August to December 2004'),
  ('badges_exploration_easy', 5, 'players'' guides, August to December 2004'),
  ('visit_least_seconds', 3600, 'Reconstructed: how long until the old man, or the ones who are after the crystal, come'),
  ('visit_most_seconds', 259200, 'within three days: players'' guides, September to December 2004'),
  ('visit_stays_seconds', 180, 'Reconstructed: how long the old man waits to be spoken to'),
  ('phase_seconds', 1814400, 'three weeks: players'' guides, September to December 2004'),
  ('raid_seconds', 3600, 'the last phase: the Shadows come for an hour (players'' guide, 2 December 2004)'),
  ('raid_pause_seconds', 1800, 'and then there is half an hour of peace (players'' guide, 2 December 2004; another says every two hours)'),
  ('camps_a_day', 3, 'how many camps Dageerin knows before one has to come back the next day (players'' guides)'),
  ('day_seconds', 86400, '24 hours: players'' guides'),
  ('crafters', 100, 'Reconstructed: how many can work on the defenses, or the shields, in one phase; that there was a limit is in the guides'),
  ('commander_seconds', 3600, 'less than an hour until the poison has done its work: client, fs_quest_village.stf'),
  ('shield_seconds', 3600, 'Reconstructed: how long a shield stays down'),
  ('exit_branches', 6, 'client, jedi_spam.stf (revoke_force_sensitive)');

-- players' guide, 2 December 2004
INSERT IGNORE INTO force_experience (force_type, xp_type, ratio) VALUES
  ('fs_combat', 'bountyhunter', 1),
  ('fs_combat', 'combat_general', 3),
  ('fs_combat', 'squadleader', 90),
  ('fs_combat', 'combat_meleespecialize_onehand', 30),
  ('fs_combat', 'combat_meleespecialize_polearm', 30),
  ('fs_combat', 'combat_meleespecialize_twohand', 30),
  ('fs_combat', 'combat_meleespecialize_unarmed', 30),
  ('fs_combat', 'combat_rangedspecialize_carbine', 30),
  ('fs_combat', 'combat_rangedspecialize_pistol', 30),
  ('fs_combat', 'combat_rangedspecialize_rifle', 30),
  ('fs_combat', 'combat_rangedspecialize_heavy', 30),
  ('fs_reflex', 'bountyhunter', 1),
  ('fs_reflex', 'combat_general', 3),
  ('fs_reflex', 'squadleader', 90),
  ('fs_reflex', 'combat_meleespecialize_onehand', 30),
  ('fs_reflex', 'combat_meleespecialize_polearm', 30),
  ('fs_reflex', 'combat_meleespecialize_twohand', 30),
  ('fs_reflex', 'combat_meleespecialize_unarmed', 30),
  ('fs_reflex', 'combat_rangedspecialize_carbine', 30),
  ('fs_reflex', 'combat_rangedspecialize_pistol', 30),
  ('fs_reflex', 'combat_rangedspecialize_rifle', 30),
  ('fs_reflex', 'combat_rangedspecialize_heavy', 30),
  ('fs_senses', 'bio_engineer_dna_harvesting', 3),
  ('fs_senses', 'political', 3),
  ('fs_senses', 'slicing', 3),
  ('fs_senses', 'merchant', 4),
  ('fs_senses', 'camp', 5),
  ('fs_senses', 'imagedesigner', 7),
  ('fs_senses', 'scout', 8),
  ('fs_senses', 'creaturehandler', 9),
  ('fs_senses', 'dance', 10),
  ('fs_senses', 'music', 10),
  ('fs_senses', 'entertainer_healing', 10),
  ('fs_senses', 'resource_harvesting_inorganic', 10),
  ('fs_senses', 'medical', 10),
  ('fs_senses', 'trapping', 25),
  ('fs_crafting', 'crafting_bio_engineer_creature', 4),
  ('fs_crafting', 'crafting_general', 8),
  ('fs_crafting', 'crafting_structure_general', 35),
  ('fs_crafting', 'crafting_clothing_armor', 5),
  ('fs_crafting', 'crafting_clothing_general', 5),
  ('fs_crafting', 'crafting_droid_general', 5),
  ('fs_crafting', 'crafting_food_general', 5),
  ('fs_crafting', 'crafting_medicine_general', 5),
  ('fs_crafting', 'crafting_spice', 5),
  ('fs_crafting', 'crafting_weapons_general', 5);

-- who is there
INSERT IGNORE INTO non_persistent_npcs (id, family, species_id, loot_group_id, type, stf_variable_id, stf_file_id, level, faction, posture, moodID, state, scale) VALUES
  (25001, 8, 1, 1, 'object/mobile/shared_dressed_fs_village_oldman.iff', 'fs_intro_oldman', 'mob/creature_names', 1, 1, 0, 0, 0, 1),
  (25002, 8, 1, 1, 'object/mobile/shared_dressed_fs_village_intro_woman.iff', 'fs_intro_female', 'mob/creature_names', 1, 1, 0, 0, 0, 1),
  (25003, 8, 1, 1, 'object/mobile/shared_dressed_fs_village_elder.iff', 'fs_villager_elder', 'mob/creature_names', 1, 1, 0, 0, 0, 1),
  (25004, 8, 1, 1, 'object/mobile/shared_dressed_fs_village_elder.iff', 'fs_villager_elder', 'mob/creature_names', 1, 1, 0, 0, 0, 1),
  (25005, 8, 1, 1, 'object/mobile/shared_dressed_fs_village_elder.iff', 'fs_villager_elder', 'mob/creature_names', 1, 1, 0, 0, 0, 1),
  (25006, 8, 1, 1, 'object/mobile/shared_dressed_fs_village_elder.iff', 'fs_villager_elder', 'mob/creature_names', 1, 1, 0, 0, 0, 1),
  (25007, 8, 1, 1, 'object/mobile/shared_dressed_fs_village_elder.iff', 'fs_villager_elder', 'mob/creature_names', 1, 1, 0, 0, 0, 1),
  (25008, 8, 1, 1, 'object/mobile/shared_dressed_fs_converter.iff', 'fs_villager_convert', 'mob/creature_names', 1, 1, 0, 0, 0, 1),
  (25009, 8, 1, 1, 'object/mobile/shared_dressed_fs_trainer.iff', 'trainer_fs', 'mob/creature_names', 1, 1, 0, 0, 0, 1),
  (25010, 8, 1, 1, 'object/mobile/shared_dressed_fs_village_captain.iff', 'fs_villager_captain', 'mob/creature_names', 1, 1, 0, 0, 0, 1),
  (25011, 8, 1, 1, 'object/mobile/shared_dressed_fs_village_captain.iff', 'fs_villager_captain', 'mob/creature_names', 1, 1, 0, 0, 0, 1),
  (25012, 8, 1, 1, 'object/mobile/shared_dressed_fs_village_captain.iff', 'fs_villager_captain', 'mob/creature_names', 1, 1, 0, 0, 0, 1),
  (25013, 8, 1, 1, 'object/mobile/shared_dressed_fs_village_captain.iff', 'fs_villager_captain', 'mob/creature_names', 1, 1, 0, 0, 0, 1),
  (25014, 8, 1, 1, 'object/mobile/shared_dressed_fs_village_whip.iff', 'whip', 'mob/creature_names', 1, 1, 0, 0, 0, 1),
  (25015, 8, 1, 1, 'object/mobile/shared_dressed_fs_village_medic.iff', 'fs_villager_medic', 'mob/creature_names', 1, 1, 0, 0, 0, 1),
  (25016, 8, 1, 1, 'object/mobile/shared_dressed_fs_village_medic.iff', 'fs_villager_medic', 'mob/creature_names', 1, 1, 0, 0, 0, 1),
  (25017, 8, 1, 1, 'object/mobile/shared_21b_surgical_droid.iff', 'fs_surgical_droid_21b', 'mob/creature_names', 1, 1, 0, 0, 0, 1),
  (25018, 8, 1, 1, 'object/mobile/shared_dressed_fs_village_quharek.iff', 'quharek', 'mob/creature_names', 1, 1, 0, 0, 0, 1),
  (25019, 8, 1, 1, 'object/mobile/shared_dressed_fs_village_quharek.iff', 'quharek', 'mob/creature_names', 1, 1, 0, 0, 0, 1),
  (25020, 8, 1, 1, 'object/mobile/shared_dressed_fs_village_quharek.iff', 'quharek', 'mob/creature_names', 1, 1, 0, 0, 0, 1),
  (25021, 8, 1, 1, 'object/mobile/shared_dressed_fs_village_quharek.iff', 'quharek', 'mob/creature_names', 1, 1, 0, 0, 0, 1),
  (25022, 8, 1, 1, 'object/mobile/shared_cll8_binary_load_lifter.iff', 'qtqc', 'npc_name', 1, 1, 0, 0, 0, 1),
  (25023, 8, 1, 1, 'object/mobile/shared_cll8_binary_load_lifter.iff', 'qtqc', 'npc_name', 1, 1, 0, 0, 0, 1),
  (25024, 8, 1, 1, 'object/mobile/shared_dressed_fs_village_sad.iff', 'fs_villager_sad1', 'mob/creature_names', 1, 1, 0, 0, 0, 1),
  (25025, 8, 1, 1, 'object/mobile/shared_dressed_fs_village_sad.iff', 'fs_villager_sad2', 'mob/creature_names', 1, 1, 0, 0, 0, 1),
  (25026, 8, 1, 1, 'object/mobile/shared_dressed_fs_village_surveyor.iff', 'fs_villager_surveyor', 'mob/creature_names', 1, 1, 0, 0, 0, 1),
  (25027, 8, 1, 1, 'object/mobile/shared_dressed_commoner_fat_human_male_01.iff', 'fs_villager_engineer', 'mob/creature_names', 1, 1, 0, 0, 0, 1),
  (25028, 8, 1, 1, 'object/mobile/shared_dressed_commoner_old_human_male_02.iff', 'quest_gadget_specialist', 'mob/creature_names', 1, 1, 0, 0, 0, 1),
  (25029, 8, 1, 1, 'object/mobile/shared_dressed_fs_village_farmer.iff', 'fs_villager_farmer', 'mob/creature_names', 1, 1, 0, 0, 0, 1),
  (25030, 8, 1, 1, 'object/mobile/shared_dressed_commoner_old_human_male_01.iff', 'fs_villager_male', 'mob/creature_names', 1, 1, 0, 0, 0, 1),
  (25031, 8, 1, 1, 'object/mobile/shared_dressed_commoner_naboo_human_female_01.iff', 'fs_villager_female', 'mob/creature_names', 1, 1, 0, 0, 0, 1),
  (25032, 8, 1, 1, 'object/mobile/shared_dressed_commoner_naboo_twilek_female_01.iff', 'fs_villager_female', 'mob/creature_names', 1, 1, 0, 0, 0, 1),
  (25033, 8, 1, 1, 'object/mobile/shared_dressed_commoner_naboo_moncal_male_01.iff', 'fs_villager_male', 'mob/creature_names', 1, 1, 0, 0, 0, 1),
  (25034, 8, 1, 1, 'object/mobile/shared_dressed_commoner_naboo_zabrak_male_01.iff', 'fs_villager_male', 'mob/creature_names', 1, 1, 0, 0, 0, 1),
  (25035, 8, 1, 1, 'object/mobile/shared_dressed_commoner_naboo_bothan_female_01.iff', 'fs_villager_female', 'mob/creature_names', 1, 1, 0, 0, 0, 1),
  (25036, 8, 1, 1, 'object/mobile/shared_dressed_commoner_naboo_human_male_01.iff', 'fs_villager_wounded', 'mob/creature_names', 1, 1, 0, 0, 0, 1),
  (25037, 8, 1, 1, 'object/mobile/shared_dressed_commoner_naboo_moncal_male_02.iff', 'fs_villager_wounded', 'mob/creature_names', 1, 1, 0, 0, 0, 1),
  (25038, 8, 1, 1, 'object/mobile/shared_dressed_commoner_naboo_human_male_01.iff', 'fs_villager_male', 'mob/creature_names', 1, 1, 0, 0, 0, 1),
  (25039, 8, 1, 1, 'object/mobile/shared_dressed_commoner_naboo_human_female_01.iff', 'fs_villager_female', 'mob/creature_names', 1, 1, 0, 0, 0, 1),
  (25040, 8, 1, 1, 'object/mobile/shared_mouse_droid.iff', 'fs_villager_generic', 'mob/creature_names', 1, 1, 0, 0, 0, 1),
  (25041, 8, 1, 1, 'object/mobile/shared_dressed_sith_shadow_hum_m_01.iff', 'shadow_punk', 'mob/creature_names', 10, 1, 0, 0, 0, 1),
  (25042, 8, 1, 1, 'object/mobile/shared_dressed_sith_shadow_rodian_m_01.iff', 'shadow_punk', 'mob/creature_names', 10, 1, 0, 0, 0, 1),
  (25043, 8, 1, 1, 'object/mobile/shared_dressed_sith_shadow_zab_m_01.iff', 'shadow_punk', 'mob/creature_names', 10, 1, 0, 0, 0, 1),
  (25044, 8, 1, 1, 'object/mobile/shared_dressed_sith_shadow_aqualish_m_01.iff', 'shadow_punk', 'mob/creature_names', 10, 1, 0, 0, 0, 1),
  (25045, 8, 1, 1, 'object/mobile/shared_dressed_sith_shadow_hum_m_02.iff', 'shadow_outlaw', 'mob/creature_names', 15, 1, 0, 0, 0, 1),
  (25046, 8, 1, 1, 'object/mobile/shared_dressed_sith_shadow_rodian_f_01.iff', 'shadow_outlaw', 'mob/creature_names', 15, 1, 0, 0, 0, 1),
  (25047, 8, 1, 1, 'object/mobile/shared_dressed_sith_shadow_nikto_m_01.iff', 'shadow_outlaw', 'mob/creature_names', 15, 1, 0, 0, 0, 1),
  (25048, 8, 1, 1, 'object/mobile/shared_dressed_sith_shadow_trn_m_01.iff', 'shadow_outlaw', 'mob/creature_names', 15, 1, 0, 0, 0, 1),
  (25049, 8, 1, 1, 'object/mobile/shared_dressed_sith_shadow_hum_m_03.iff', 'shadow_pirate', 'mob/creature_names', 30, 1, 0, 0, 0, 1),
  (25050, 8, 1, 1, 'object/mobile/shared_dressed_sith_shadow_zab_m_02.iff', 'shadow_pirate', 'mob/creature_names', 30, 1, 0, 0, 0, 1),
  (25051, 8, 1, 1, 'object/mobile/shared_dressed_sith_shadow_aqualish_m_02.iff', 'shadow_pirate', 'mob/creature_names', 30, 1, 0, 0, 0, 1),
  (25052, 8, 1, 1, 'object/mobile/shared_dressed_sith_shadow_trn_m_02.iff', 'shadow_pirate', 'mob/creature_names', 30, 1, 0, 0, 0, 1),
  (25053, 8, 1, 1, 'object/mobile/shared_dressed_sith_shadow_hum_m_nco.iff', 'shadow_nco', 'mob/creature_names', 80, 1, 0, 0, 0, 1),
  (25054, 8, 1, 1, 'object/mobile/shared_dressed_sith_shadow_nikto_m_nco.iff', 'shadow_nco', 'mob/creature_names', 80, 1, 0, 0, 0, 1),
  (25055, 8, 1, 1, 'object/mobile/shared_dressed_sith_shadow_zab_f_nco.iff', 'shadow_nco', 'mob/creature_names', 80, 1, 0, 0, 0, 1),
  (25056, 8, 1, 1, 'object/mobile/shared_dressed_sith_shadow_hum_f_01.iff', 'shadow_outlaw_nonaggro', 'mob/creature_names', 60, 1, 0, 0, 0, 1),
  (25057, 8, 1, 1, 'object/mobile/shared_dressed_sith_shadow_rodian_m_02.iff', 'shadow_outlaw_nonaggro', 'mob/creature_names', 60, 1, 0, 0, 0, 1),
  (25058, 8, 1, 1, 'object/mobile/shared_dressed_sith_shadow_nikto_m_02.iff', 'shadow_outlaw_nonaggro', 'mob/creature_names', 60, 1, 0, 0, 0, 1),
  (25059, 8, 1, 1, 'object/mobile/shared_dressed_sith_shadow_zab_f_01.iff', 'shadow_outlaw_nonaggro', 'mob/creature_names', 60, 1, 0, 0, 0, 1),
  (25060, 8, 1, 1, 'object/mobile/shared_dressed_sith_shadow_hum_f_02.iff', 'shadow_pirate_nonaggro', 'mob/creature_names', 85, 1, 0, 0, 0, 1),
  (25061, 8, 1, 1, 'object/mobile/shared_dressed_sith_shadow_zab_m_03.iff', 'shadow_pirate_nonaggro', 'mob/creature_names', 85, 1, 0, 0, 0, 1),
  (25062, 8, 1, 1, 'object/mobile/shared_dressed_sith_shadow_aqualish_f_01.iff', 'shadow_pirate_nonaggro', 'mob/creature_names', 85, 1, 0, 0, 0, 1),
  (25063, 8, 1, 1, 'object/mobile/shared_dressed_sith_shadow_trn_m_03.iff', 'shadow_pirate_nonaggro', 'mob/creature_names', 85, 1, 0, 0, 0, 1),
  (25064, 8, 1, 1, 'object/mobile/shared_dressed_sith_shadow_hum_f_03.iff', 'shadow_thug_nonaggro', 'mob/creature_names', 100, 1, 0, 0, 0, 1),
  (25065, 8, 1, 1, 'object/mobile/shared_dressed_sith_shadow_nikto_m_03.iff', 'shadow_thug_nonaggro', 'mob/creature_names', 100, 1, 0, 0, 0, 1),
  (25066, 8, 1, 1, 'object/mobile/shared_dressed_sith_shadow_aqualish_f_02.iff', 'shadow_thug_nonaggro', 'mob/creature_names', 100, 1, 0, 0, 0, 1),
  (25067, 8, 1, 1, 'object/mobile/shared_dressed_sith_shadow_zab_f_02.iff', 'shadow_thug_nonaggro', 'mob/creature_names', 100, 1, 0, 0, 0, 1),
  (25068, 8, 1, 1, 'object/mobile/shared_dressed_sith_shadow_trn_f_01.iff', 'shadow_mercenary', 'mob/creature_names', 77, 1, 0, 0, 0, 1),
  (25069, 8, 1, 1, 'object/mobile/shared_dressed_sith_shadow_rodian_f_02.iff', 'shadow_mercenary', 'mob/creature_names', 77, 1, 0, 0, 0, 1),
  (25070, 8, 1, 1, 'object/mobile/shared_dressed_sith_shadow_hum_m_nco.iff', 'shadow_mercenary_nofaction', 'mob/creature_names', 60, 1, 0, 0, 0, 1),
  (25071, 8, 1, 1, 'object/mobile/shared_dressed_fs_village_enemy_mellichae.iff', 'mellichae', 'mob/creature_names', 85, 1, 0, 0, 0, 1),
  (25072, 8, 1, 1, 'object/mobile/shared_dressed_fs_village_enemy_daktar.iff', 'daktar_bloodmoon', 'mob/creature_names', 80, 1, 0, 0, 0, 1),
  (25073, 7, 1, 1, 'object/tangible/jedi/shared_power_shrine.iff', 'power_shrine_n', 'quest/force_sensitive/utils', 1, 1, 0, 0, 0, 1),
  (25074, 7, 1, 1, 'object/tangible/jedi/shared_power_shrine_red.iff', 'power_shrine_n', 'quest/force_sensitive/utils', 1, 1, 0, 0, 0, 1);

INSERT IGNORE INTO non_persistent_npc_attributes (npc_id, attribute_id, value, `order`)
  SELECT v.id, a.id, v.value, 0 FROM (
    SELECT 25001 AS id, 'creature_health' AS name, '3000' AS value
    UNION ALL SELECT 25001, 'creature_action', '3000'
    UNION ALL SELECT 25001, 'creature_mind', '3000'
    UNION ALL SELECT 25001, 'creature_constitution', '3000'
    UNION ALL SELECT 25001, 'creature_focus', '3000'
    UNION ALL SELECT 25001, 'creature_quickness', '3000'
    UNION ALL SELECT 25001, 'creature_stamina', '3000'
    UNION ALL SELECT 25001, 'creature_strength', '3000'
    UNION ALL SELECT 25001, 'creature_willpower', '3000'
    UNION ALL SELECT 25001, 'creature_ham_min', '3000'
    UNION ALL SELECT 25001, 'creature_ham_max', '3000'
    UNION ALL SELECT 25001, 'creature_is_roaming', '0'
    UNION ALL SELECT 25001, 'creature_is_aggressive', '0'
    UNION ALL SELECT 25001, 'base_conversation', '2811'
    UNION ALL SELECT 25002, 'creature_health', '3000'
    UNION ALL SELECT 25002, 'creature_action', '3000'
    UNION ALL SELECT 25002, 'creature_mind', '3000'
    UNION ALL SELECT 25002, 'creature_constitution', '3000'
    UNION ALL SELECT 25002, 'creature_focus', '3000'
    UNION ALL SELECT 25002, 'creature_quickness', '3000'
    UNION ALL SELECT 25002, 'creature_stamina', '3000'
    UNION ALL SELECT 25002, 'creature_strength', '3000'
    UNION ALL SELECT 25002, 'creature_willpower', '3000'
    UNION ALL SELECT 25002, 'creature_ham_min', '3000'
    UNION ALL SELECT 25002, 'creature_ham_max', '3000'
    UNION ALL SELECT 25002, 'creature_is_roaming', '0'
    UNION ALL SELECT 25002, 'creature_is_aggressive', '0'
    UNION ALL SELECT 25002, 'base_conversation', '2812'
    UNION ALL SELECT 25003, 'creature_health', '3000'
    UNION ALL SELECT 25003, 'creature_action', '3000'
    UNION ALL SELECT 25003, 'creature_mind', '3000'
    UNION ALL SELECT 25003, 'creature_constitution', '3000'
    UNION ALL SELECT 25003, 'creature_focus', '3000'
    UNION ALL SELECT 25003, 'creature_quickness', '3000'
    UNION ALL SELECT 25003, 'creature_stamina', '3000'
    UNION ALL SELECT 25003, 'creature_strength', '3000'
    UNION ALL SELECT 25003, 'creature_willpower', '3000'
    UNION ALL SELECT 25003, 'creature_ham_min', '3000'
    UNION ALL SELECT 25003, 'creature_ham_max', '3000'
    UNION ALL SELECT 25003, 'creature_is_roaming', '0'
    UNION ALL SELECT 25003, 'creature_is_aggressive', '0'
    UNION ALL SELECT 25003, 'base_conversation', '2813'
    UNION ALL SELECT 25004, 'creature_health', '3000'
    UNION ALL SELECT 25004, 'creature_action', '3000'
    UNION ALL SELECT 25004, 'creature_mind', '3000'
    UNION ALL SELECT 25004, 'creature_constitution', '3000'
    UNION ALL SELECT 25004, 'creature_focus', '3000'
    UNION ALL SELECT 25004, 'creature_quickness', '3000'
    UNION ALL SELECT 25004, 'creature_stamina', '3000'
    UNION ALL SELECT 25004, 'creature_strength', '3000'
    UNION ALL SELECT 25004, 'creature_willpower', '3000'
    UNION ALL SELECT 25004, 'creature_ham_min', '3000'
    UNION ALL SELECT 25004, 'creature_ham_max', '3000'
    UNION ALL SELECT 25004, 'creature_is_roaming', '0'
    UNION ALL SELECT 25004, 'creature_is_aggressive', '0'
    UNION ALL SELECT 25004, 'base_conversation', '2814'
    UNION ALL SELECT 25005, 'creature_health', '3000'
    UNION ALL SELECT 25005, 'creature_action', '3000'
    UNION ALL SELECT 25005, 'creature_mind', '3000'
    UNION ALL SELECT 25005, 'creature_constitution', '3000'
    UNION ALL SELECT 25005, 'creature_focus', '3000'
    UNION ALL SELECT 25005, 'creature_quickness', '3000'
    UNION ALL SELECT 25005, 'creature_stamina', '3000'
    UNION ALL SELECT 25005, 'creature_strength', '3000'
    UNION ALL SELECT 25005, 'creature_willpower', '3000'
    UNION ALL SELECT 25005, 'creature_ham_min', '3000'
    UNION ALL SELECT 25005, 'creature_ham_max', '3000'
    UNION ALL SELECT 25005, 'creature_is_roaming', '0'
    UNION ALL SELECT 25005, 'creature_is_aggressive', '0'
    UNION ALL SELECT 25005, 'base_conversation', '2815'
    UNION ALL SELECT 25006, 'creature_health', '3000'
    UNION ALL SELECT 25006, 'creature_action', '3000'
    UNION ALL SELECT 25006, 'creature_mind', '3000'
    UNION ALL SELECT 25006, 'creature_constitution', '3000'
    UNION ALL SELECT 25006, 'creature_focus', '3000'
    UNION ALL SELECT 25006, 'creature_quickness', '3000'
    UNION ALL SELECT 25006, 'creature_stamina', '3000'
    UNION ALL SELECT 25006, 'creature_strength', '3000'
    UNION ALL SELECT 25006, 'creature_willpower', '3000'
    UNION ALL SELECT 25006, 'creature_ham_min', '3000'
    UNION ALL SELECT 25006, 'creature_ham_max', '3000'
    UNION ALL SELECT 25006, 'creature_is_roaming', '0'
    UNION ALL SELECT 25006, 'creature_is_aggressive', '0'
    UNION ALL SELECT 25006, 'base_conversation', '2816'
    UNION ALL SELECT 25007, 'creature_health', '3000'
    UNION ALL SELECT 25007, 'creature_action', '3000'
    UNION ALL SELECT 25007, 'creature_mind', '3000'
    UNION ALL SELECT 25007, 'creature_constitution', '3000'
    UNION ALL SELECT 25007, 'creature_focus', '3000'
    UNION ALL SELECT 25007, 'creature_quickness', '3000'
    UNION ALL SELECT 25007, 'creature_stamina', '3000'
    UNION ALL SELECT 25007, 'creature_strength', '3000'
    UNION ALL SELECT 25007, 'creature_willpower', '3000'
    UNION ALL SELECT 25007, 'creature_ham_min', '3000'
    UNION ALL SELECT 25007, 'creature_ham_max', '3000'
    UNION ALL SELECT 25007, 'creature_is_roaming', '0'
    UNION ALL SELECT 25007, 'creature_is_aggressive', '0'
    UNION ALL SELECT 25007, 'base_conversation', '2817'
    UNION ALL SELECT 25008, 'creature_health', '3000'
    UNION ALL SELECT 25008, 'creature_action', '3000'
    UNION ALL SELECT 25008, 'creature_mind', '3000'
    UNION ALL SELECT 25008, 'creature_constitution', '3000'
    UNION ALL SELECT 25008, 'creature_focus', '3000'
    UNION ALL SELECT 25008, 'creature_quickness', '3000'
    UNION ALL SELECT 25008, 'creature_stamina', '3000'
    UNION ALL SELECT 25008, 'creature_strength', '3000'
    UNION ALL SELECT 25008, 'creature_willpower', '3000'
    UNION ALL SELECT 25008, 'creature_ham_min', '3000'
    UNION ALL SELECT 25008, 'creature_ham_max', '3000'
    UNION ALL SELECT 25008, 'creature_is_roaming', '0'
    UNION ALL SELECT 25008, 'creature_is_aggressive', '0'
    UNION ALL SELECT 25008, 'base_conversation', '2818'
    UNION ALL SELECT 25009, 'creature_health', '3000'
    UNION ALL SELECT 25009, 'creature_action', '3000'
    UNION ALL SELECT 25009, 'creature_mind', '3000'
    UNION ALL SELECT 25009, 'creature_constitution', '3000'
    UNION ALL SELECT 25009, 'creature_focus', '3000'
    UNION ALL SELECT 25009, 'creature_quickness', '3000'
    UNION ALL SELECT 25009, 'creature_stamina', '3000'
    UNION ALL SELECT 25009, 'creature_strength', '3000'
    UNION ALL SELECT 25009, 'creature_willpower', '3000'
    UNION ALL SELECT 25009, 'creature_ham_min', '3000'
    UNION ALL SELECT 25009, 'creature_ham_max', '3000'
    UNION ALL SELECT 25009, 'creature_is_roaming', '0'
    UNION ALL SELECT 25009, 'creature_is_aggressive', '0'
    UNION ALL SELECT 25009, 'base_conversation', '2819'
    UNION ALL SELECT 25010, 'creature_health', '3000'
    UNION ALL SELECT 25010, 'creature_action', '3000'
    UNION ALL SELECT 25010, 'creature_mind', '3000'
    UNION ALL SELECT 25010, 'creature_constitution', '3000'
    UNION ALL SELECT 25010, 'creature_focus', '3000'
    UNION ALL SELECT 25010, 'creature_quickness', '3000'
    UNION ALL SELECT 25010, 'creature_stamina', '3000'
    UNION ALL SELECT 25010, 'creature_strength', '3000'
    UNION ALL SELECT 25010, 'creature_willpower', '3000'
    UNION ALL SELECT 25010, 'creature_ham_min', '3000'
    UNION ALL SELECT 25010, 'creature_ham_max', '3000'
    UNION ALL SELECT 25010, 'creature_is_roaming', '0'
    UNION ALL SELECT 25010, 'creature_is_aggressive', '0'
    UNION ALL SELECT 25010, 'base_conversation', '2820'
    UNION ALL SELECT 25011, 'creature_health', '3000'
    UNION ALL SELECT 25011, 'creature_action', '3000'
    UNION ALL SELECT 25011, 'creature_mind', '3000'
    UNION ALL SELECT 25011, 'creature_constitution', '3000'
    UNION ALL SELECT 25011, 'creature_focus', '3000'
    UNION ALL SELECT 25011, 'creature_quickness', '3000'
    UNION ALL SELECT 25011, 'creature_stamina', '3000'
    UNION ALL SELECT 25011, 'creature_strength', '3000'
    UNION ALL SELECT 25011, 'creature_willpower', '3000'
    UNION ALL SELECT 25011, 'creature_ham_min', '3000'
    UNION ALL SELECT 25011, 'creature_ham_max', '3000'
    UNION ALL SELECT 25011, 'creature_is_roaming', '0'
    UNION ALL SELECT 25011, 'creature_is_aggressive', '0'
    UNION ALL SELECT 25011, 'base_conversation', '2825'
    UNION ALL SELECT 25012, 'creature_health', '3000'
    UNION ALL SELECT 25012, 'creature_action', '3000'
    UNION ALL SELECT 25012, 'creature_mind', '3000'
    UNION ALL SELECT 25012, 'creature_constitution', '3000'
    UNION ALL SELECT 25012, 'creature_focus', '3000'
    UNION ALL SELECT 25012, 'creature_quickness', '3000'
    UNION ALL SELECT 25012, 'creature_stamina', '3000'
    UNION ALL SELECT 25012, 'creature_strength', '3000'
    UNION ALL SELECT 25012, 'creature_willpower', '3000'
    UNION ALL SELECT 25012, 'creature_ham_min', '3000'
    UNION ALL SELECT 25012, 'creature_ham_max', '3000'
    UNION ALL SELECT 25012, 'creature_is_roaming', '0'
    UNION ALL SELECT 25012, 'creature_is_aggressive', '0'
    UNION ALL SELECT 25012, 'base_conversation', '2833'
    UNION ALL SELECT 25013, 'creature_health', '3000'
    UNION ALL SELECT 25013, 'creature_action', '3000'
    UNION ALL SELECT 25013, 'creature_mind', '3000'
    UNION ALL SELECT 25013, 'creature_constitution', '3000'
    UNION ALL SELECT 25013, 'creature_focus', '3000'
    UNION ALL SELECT 25013, 'creature_quickness', '3000'
    UNION ALL SELECT 25013, 'creature_stamina', '3000'
    UNION ALL SELECT 25013, 'creature_strength', '3000'
    UNION ALL SELECT 25013, 'creature_willpower', '3000'
    UNION ALL SELECT 25013, 'creature_ham_min', '3000'
    UNION ALL SELECT 25013, 'creature_ham_max', '3000'
    UNION ALL SELECT 25013, 'creature_is_roaming', '0'
    UNION ALL SELECT 25013, 'creature_is_aggressive', '0'
    UNION ALL SELECT 25013, 'base_conversation', '2834'
    UNION ALL SELECT 25014, 'creature_health', '3000'
    UNION ALL SELECT 25014, 'creature_action', '3000'
    UNION ALL SELECT 25014, 'creature_mind', '3000'
    UNION ALL SELECT 25014, 'creature_constitution', '3000'
    UNION ALL SELECT 25014, 'creature_focus', '3000'
    UNION ALL SELECT 25014, 'creature_quickness', '3000'
    UNION ALL SELECT 25014, 'creature_stamina', '3000'
    UNION ALL SELECT 25014, 'creature_strength', '3000'
    UNION ALL SELECT 25014, 'creature_willpower', '3000'
    UNION ALL SELECT 25014, 'creature_ham_min', '3000'
    UNION ALL SELECT 25014, 'creature_ham_max', '3000'
    UNION ALL SELECT 25014, 'creature_is_roaming', '0'
    UNION ALL SELECT 25014, 'creature_is_aggressive', '0'
    UNION ALL SELECT 25014, 'base_conversation', '2821'
    UNION ALL SELECT 25015, 'creature_health', '3000'
    UNION ALL SELECT 25015, 'creature_action', '3000'
    UNION ALL SELECT 25015, 'creature_mind', '3000'
    UNION ALL SELECT 25015, 'creature_constitution', '3000'
    UNION ALL SELECT 25015, 'creature_focus', '3000'
    UNION ALL SELECT 25015, 'creature_quickness', '3000'
    UNION ALL SELECT 25015, 'creature_stamina', '3000'
    UNION ALL SELECT 25015, 'creature_strength', '3000'
    UNION ALL SELECT 25015, 'creature_willpower', '3000'
    UNION ALL SELECT 25015, 'creature_ham_min', '3000'
    UNION ALL SELECT 25015, 'creature_ham_max', '3000'
    UNION ALL SELECT 25015, 'creature_is_roaming', '0'
    UNION ALL SELECT 25015, 'creature_is_aggressive', '0'
    UNION ALL SELECT 25015, 'base_conversation', '2822'
    UNION ALL SELECT 25016, 'creature_health', '3000'
    UNION ALL SELECT 25016, 'creature_action', '3000'
    UNION ALL SELECT 25016, 'creature_mind', '3000'
    UNION ALL SELECT 25016, 'creature_constitution', '3000'
    UNION ALL SELECT 25016, 'creature_focus', '3000'
    UNION ALL SELECT 25016, 'creature_quickness', '3000'
    UNION ALL SELECT 25016, 'creature_stamina', '3000'
    UNION ALL SELECT 25016, 'creature_strength', '3000'
    UNION ALL SELECT 25016, 'creature_willpower', '3000'
    UNION ALL SELECT 25016, 'creature_ham_min', '3000'
    UNION ALL SELECT 25016, 'creature_ham_max', '3000'
    UNION ALL SELECT 25016, 'creature_is_roaming', '0'
    UNION ALL SELECT 25016, 'creature_is_aggressive', '0'
    UNION ALL SELECT 25016, 'base_conversation', '2835'
    UNION ALL SELECT 25017, 'creature_health', '3000'
    UNION ALL SELECT 25017, 'creature_action', '3000'
    UNION ALL SELECT 25017, 'creature_mind', '3000'
    UNION ALL SELECT 25017, 'creature_constitution', '3000'
    UNION ALL SELECT 25017, 'creature_focus', '3000'
    UNION ALL SELECT 25017, 'creature_quickness', '3000'
    UNION ALL SELECT 25017, 'creature_stamina', '3000'
    UNION ALL SELECT 25017, 'creature_strength', '3000'
    UNION ALL SELECT 25017, 'creature_willpower', '3000'
    UNION ALL SELECT 25017, 'creature_ham_min', '3000'
    UNION ALL SELECT 25017, 'creature_ham_max', '3000'
    UNION ALL SELECT 25017, 'creature_is_roaming', '0'
    UNION ALL SELECT 25017, 'creature_is_aggressive', '0'
    UNION ALL SELECT 25017, 'base_conversation', '2823'
    UNION ALL SELECT 25018, 'creature_health', '3000'
    UNION ALL SELECT 25018, 'creature_action', '3000'
    UNION ALL SELECT 25018, 'creature_mind', '3000'
    UNION ALL SELECT 25018, 'creature_constitution', '3000'
    UNION ALL SELECT 25018, 'creature_focus', '3000'
    UNION ALL SELECT 25018, 'creature_quickness', '3000'
    UNION ALL SELECT 25018, 'creature_stamina', '3000'
    UNION ALL SELECT 25018, 'creature_strength', '3000'
    UNION ALL SELECT 25018, 'creature_willpower', '3000'
    UNION ALL SELECT 25018, 'creature_ham_min', '3000'
    UNION ALL SELECT 25018, 'creature_ham_max', '3000'
    UNION ALL SELECT 25018, 'creature_is_roaming', '0'
    UNION ALL SELECT 25018, 'creature_is_aggressive', '0'
    UNION ALL SELECT 25018, 'base_conversation', '2824'
    UNION ALL SELECT 25019, 'creature_health', '3000'
    UNION ALL SELECT 25019, 'creature_action', '3000'
    UNION ALL SELECT 25019, 'creature_mind', '3000'
    UNION ALL SELECT 25019, 'creature_constitution', '3000'
    UNION ALL SELECT 25019, 'creature_focus', '3000'
    UNION ALL SELECT 25019, 'creature_quickness', '3000'
    UNION ALL SELECT 25019, 'creature_stamina', '3000'
    UNION ALL SELECT 25019, 'creature_strength', '3000'
    UNION ALL SELECT 25019, 'creature_willpower', '3000'
    UNION ALL SELECT 25019, 'creature_ham_min', '3000'
    UNION ALL SELECT 25019, 'creature_ham_max', '3000'
    UNION ALL SELECT 25019, 'creature_is_roaming', '0'
    UNION ALL SELECT 25019, 'creature_is_aggressive', '0'
    UNION ALL SELECT 25019, 'base_conversation', '2829'
    UNION ALL SELECT 25020, 'creature_health', '3000'
    UNION ALL SELECT 25020, 'creature_action', '3000'
    UNION ALL SELECT 25020, 'creature_mind', '3000'
    UNION ALL SELECT 25020, 'creature_constitution', '3000'
    UNION ALL SELECT 25020, 'creature_focus', '3000'
    UNION ALL SELECT 25020, 'creature_quickness', '3000'
    UNION ALL SELECT 25020, 'creature_stamina', '3000'
    UNION ALL SELECT 25020, 'creature_strength', '3000'
    UNION ALL SELECT 25020, 'creature_willpower', '3000'
    UNION ALL SELECT 25020, 'creature_ham_min', '3000'
    UNION ALL SELECT 25020, 'creature_ham_max', '3000'
    UNION ALL SELECT 25020, 'creature_is_roaming', '0'
    UNION ALL SELECT 25020, 'creature_is_aggressive', '0'
    UNION ALL SELECT 25020, 'base_conversation', '2830'
    UNION ALL SELECT 25021, 'creature_health', '3000'
    UNION ALL SELECT 25021, 'creature_action', '3000'
    UNION ALL SELECT 25021, 'creature_mind', '3000'
    UNION ALL SELECT 25021, 'creature_constitution', '3000'
    UNION ALL SELECT 25021, 'creature_focus', '3000'
    UNION ALL SELECT 25021, 'creature_quickness', '3000'
    UNION ALL SELECT 25021, 'creature_stamina', '3000'
    UNION ALL SELECT 25021, 'creature_strength', '3000'
    UNION ALL SELECT 25021, 'creature_willpower', '3000'
    UNION ALL SELECT 25021, 'creature_ham_min', '3000'
    UNION ALL SELECT 25021, 'creature_ham_max', '3000'
    UNION ALL SELECT 25021, 'creature_is_roaming', '0'
    UNION ALL SELECT 25021, 'creature_is_aggressive', '0'
    UNION ALL SELECT 25021, 'base_conversation', '2839'
    UNION ALL SELECT 25022, 'creature_health', '3000'
    UNION ALL SELECT 25022, 'creature_action', '3000'
    UNION ALL SELECT 25022, 'creature_mind', '3000'
    UNION ALL SELECT 25022, 'creature_constitution', '3000'
    UNION ALL SELECT 25022, 'creature_focus', '3000'
    UNION ALL SELECT 25022, 'creature_quickness', '3000'
    UNION ALL SELECT 25022, 'creature_stamina', '3000'
    UNION ALL SELECT 25022, 'creature_strength', '3000'
    UNION ALL SELECT 25022, 'creature_willpower', '3000'
    UNION ALL SELECT 25022, 'creature_ham_min', '3000'
    UNION ALL SELECT 25022, 'creature_ham_max', '3000'
    UNION ALL SELECT 25022, 'creature_is_roaming', '0'
    UNION ALL SELECT 25022, 'creature_is_aggressive', '0'
    UNION ALL SELECT 25022, 'base_conversation', '2831'
    UNION ALL SELECT 25023, 'creature_health', '3000'
    UNION ALL SELECT 25023, 'creature_action', '3000'
    UNION ALL SELECT 25023, 'creature_mind', '3000'
    UNION ALL SELECT 25023, 'creature_constitution', '3000'
    UNION ALL SELECT 25023, 'creature_focus', '3000'
    UNION ALL SELECT 25023, 'creature_quickness', '3000'
    UNION ALL SELECT 25023, 'creature_stamina', '3000'
    UNION ALL SELECT 25023, 'creature_strength', '3000'
    UNION ALL SELECT 25023, 'creature_willpower', '3000'
    UNION ALL SELECT 25023, 'creature_ham_min', '3000'
    UNION ALL SELECT 25023, 'creature_ham_max', '3000'
    UNION ALL SELECT 25023, 'creature_is_roaming', '0'
    UNION ALL SELECT 25023, 'creature_is_aggressive', '0'
    UNION ALL SELECT 25023, 'base_conversation', '2832'
    UNION ALL SELECT 25024, 'creature_health', '3000'
    UNION ALL SELECT 25024, 'creature_action', '3000'
    UNION ALL SELECT 25024, 'creature_mind', '3000'
    UNION ALL SELECT 25024, 'creature_constitution', '3000'
    UNION ALL SELECT 25024, 'creature_focus', '3000'
    UNION ALL SELECT 25024, 'creature_quickness', '3000'
    UNION ALL SELECT 25024, 'creature_stamina', '3000'
    UNION ALL SELECT 25024, 'creature_strength', '3000'
    UNION ALL SELECT 25024, 'creature_willpower', '3000'
    UNION ALL SELECT 25024, 'creature_ham_min', '3000'
    UNION ALL SELECT 25024, 'creature_ham_max', '3000'
    UNION ALL SELECT 25024, 'creature_is_roaming', '0'
    UNION ALL SELECT 25024, 'creature_is_aggressive', '0'
    UNION ALL SELECT 25024, 'base_conversation', '2826'
    UNION ALL SELECT 25025, 'creature_health', '3000'
    UNION ALL SELECT 25025, 'creature_action', '3000'
    UNION ALL SELECT 25025, 'creature_mind', '3000'
    UNION ALL SELECT 25025, 'creature_constitution', '3000'
    UNION ALL SELECT 25025, 'creature_focus', '3000'
    UNION ALL SELECT 25025, 'creature_quickness', '3000'
    UNION ALL SELECT 25025, 'creature_stamina', '3000'
    UNION ALL SELECT 25025, 'creature_strength', '3000'
    UNION ALL SELECT 25025, 'creature_willpower', '3000'
    UNION ALL SELECT 25025, 'creature_ham_min', '3000'
    UNION ALL SELECT 25025, 'creature_ham_max', '3000'
    UNION ALL SELECT 25025, 'creature_is_roaming', '0'
    UNION ALL SELECT 25025, 'creature_is_aggressive', '0'
    UNION ALL SELECT 25025, 'base_conversation', '2827'
    UNION ALL SELECT 25026, 'creature_health', '3000'
    UNION ALL SELECT 25026, 'creature_action', '3000'
    UNION ALL SELECT 25026, 'creature_mind', '3000'
    UNION ALL SELECT 25026, 'creature_constitution', '3000'
    UNION ALL SELECT 25026, 'creature_focus', '3000'
    UNION ALL SELECT 25026, 'creature_quickness', '3000'
    UNION ALL SELECT 25026, 'creature_stamina', '3000'
    UNION ALL SELECT 25026, 'creature_strength', '3000'
    UNION ALL SELECT 25026, 'creature_willpower', '3000'
    UNION ALL SELECT 25026, 'creature_ham_min', '3000'
    UNION ALL SELECT 25026, 'creature_ham_max', '3000'
    UNION ALL SELECT 25026, 'creature_is_roaming', '0'
    UNION ALL SELECT 25026, 'creature_is_aggressive', '0'
    UNION ALL SELECT 25026, 'base_conversation', '2828'
    UNION ALL SELECT 25027, 'creature_health', '3000'
    UNION ALL SELECT 25027, 'creature_action', '3000'
    UNION ALL SELECT 25027, 'creature_mind', '3000'
    UNION ALL SELECT 25027, 'creature_constitution', '3000'
    UNION ALL SELECT 25027, 'creature_focus', '3000'
    UNION ALL SELECT 25027, 'creature_quickness', '3000'
    UNION ALL SELECT 25027, 'creature_stamina', '3000'
    UNION ALL SELECT 25027, 'creature_strength', '3000'
    UNION ALL SELECT 25027, 'creature_willpower', '3000'
    UNION ALL SELECT 25027, 'creature_ham_min', '3000'
    UNION ALL SELECT 25027, 'creature_ham_max', '3000'
    UNION ALL SELECT 25027, 'creature_is_roaming', '0'
    UNION ALL SELECT 25027, 'creature_is_aggressive', '0'
    UNION ALL SELECT 25027, 'base_conversation', '2836'
    UNION ALL SELECT 25028, 'creature_health', '3000'
    UNION ALL SELECT 25028, 'creature_action', '3000'
    UNION ALL SELECT 25028, 'creature_mind', '3000'
    UNION ALL SELECT 25028, 'creature_constitution', '3000'
    UNION ALL SELECT 25028, 'creature_focus', '3000'
    UNION ALL SELECT 25028, 'creature_quickness', '3000'
    UNION ALL SELECT 25028, 'creature_stamina', '3000'
    UNION ALL SELECT 25028, 'creature_strength', '3000'
    UNION ALL SELECT 25028, 'creature_willpower', '3000'
    UNION ALL SELECT 25028, 'creature_ham_min', '3000'
    UNION ALL SELECT 25028, 'creature_ham_max', '3000'
    UNION ALL SELECT 25028, 'creature_is_roaming', '0'
    UNION ALL SELECT 25028, 'creature_is_aggressive', '0'
    UNION ALL SELECT 25028, 'base_conversation', '2837'
    UNION ALL SELECT 25029, 'creature_health', '3000'
    UNION ALL SELECT 25029, 'creature_action', '3000'
    UNION ALL SELECT 25029, 'creature_mind', '3000'
    UNION ALL SELECT 25029, 'creature_constitution', '3000'
    UNION ALL SELECT 25029, 'creature_focus', '3000'
    UNION ALL SELECT 25029, 'creature_quickness', '3000'
    UNION ALL SELECT 25029, 'creature_stamina', '3000'
    UNION ALL SELECT 25029, 'creature_strength', '3000'
    UNION ALL SELECT 25029, 'creature_willpower', '3000'
    UNION ALL SELECT 25029, 'creature_ham_min', '3000'
    UNION ALL SELECT 25029, 'creature_ham_max', '3000'
    UNION ALL SELECT 25029, 'creature_is_roaming', '0'
    UNION ALL SELECT 25029, 'creature_is_aggressive', '0'
    UNION ALL SELECT 25029, 'base_conversation', '2844'
    UNION ALL SELECT 25030, 'creature_health', '3000'
    UNION ALL SELECT 25030, 'creature_action', '3000'
    UNION ALL SELECT 25030, 'creature_mind', '3000'
    UNION ALL SELECT 25030, 'creature_constitution', '3000'
    UNION ALL SELECT 25030, 'creature_focus', '3000'
    UNION ALL SELECT 25030, 'creature_quickness', '3000'
    UNION ALL SELECT 25030, 'creature_stamina', '3000'
    UNION ALL SELECT 25030, 'creature_strength', '3000'
    UNION ALL SELECT 25030, 'creature_willpower', '3000'
    UNION ALL SELECT 25030, 'creature_ham_min', '3000'
    UNION ALL SELECT 25030, 'creature_ham_max', '3000'
    UNION ALL SELECT 25030, 'creature_is_roaming', '0'
    UNION ALL SELECT 25030, 'creature_is_aggressive', '0'
    UNION ALL SELECT 25030, 'base_conversation', '2840'
    UNION ALL SELECT 25031, 'creature_health', '3000'
    UNION ALL SELECT 25031, 'creature_action', '3000'
    UNION ALL SELECT 25031, 'creature_mind', '3000'
    UNION ALL SELECT 25031, 'creature_constitution', '3000'
    UNION ALL SELECT 25031, 'creature_focus', '3000'
    UNION ALL SELECT 25031, 'creature_quickness', '3000'
    UNION ALL SELECT 25031, 'creature_stamina', '3000'
    UNION ALL SELECT 25031, 'creature_strength', '3000'
    UNION ALL SELECT 25031, 'creature_willpower', '3000'
    UNION ALL SELECT 25031, 'creature_ham_min', '3000'
    UNION ALL SELECT 25031, 'creature_ham_max', '3000'
    UNION ALL SELECT 25031, 'creature_is_roaming', '0'
    UNION ALL SELECT 25031, 'creature_is_aggressive', '0'
    UNION ALL SELECT 25031, 'base_conversation', '2841'
    UNION ALL SELECT 25032, 'creature_health', '3000'
    UNION ALL SELECT 25032, 'creature_action', '3000'
    UNION ALL SELECT 25032, 'creature_mind', '3000'
    UNION ALL SELECT 25032, 'creature_constitution', '3000'
    UNION ALL SELECT 25032, 'creature_focus', '3000'
    UNION ALL SELECT 25032, 'creature_quickness', '3000'
    UNION ALL SELECT 25032, 'creature_stamina', '3000'
    UNION ALL SELECT 25032, 'creature_strength', '3000'
    UNION ALL SELECT 25032, 'creature_willpower', '3000'
    UNION ALL SELECT 25032, 'creature_ham_min', '3000'
    UNION ALL SELECT 25032, 'creature_ham_max', '3000'
    UNION ALL SELECT 25032, 'creature_is_roaming', '0'
    UNION ALL SELECT 25032, 'creature_is_aggressive', '0'
    UNION ALL SELECT 25032, 'base_conversation', '2842'
    UNION ALL SELECT 25033, 'creature_health', '3000'
    UNION ALL SELECT 25033, 'creature_action', '3000'
    UNION ALL SELECT 25033, 'creature_mind', '3000'
    UNION ALL SELECT 25033, 'creature_constitution', '3000'
    UNION ALL SELECT 25033, 'creature_focus', '3000'
    UNION ALL SELECT 25033, 'creature_quickness', '3000'
    UNION ALL SELECT 25033, 'creature_stamina', '3000'
    UNION ALL SELECT 25033, 'creature_strength', '3000'
    UNION ALL SELECT 25033, 'creature_willpower', '3000'
    UNION ALL SELECT 25033, 'creature_ham_min', '3000'
    UNION ALL SELECT 25033, 'creature_ham_max', '3000'
    UNION ALL SELECT 25033, 'creature_is_roaming', '0'
    UNION ALL SELECT 25033, 'creature_is_aggressive', '0'
    UNION ALL SELECT 25033, 'base_conversation', '2843'
    UNION ALL SELECT 25034, 'creature_health', '3000'
    UNION ALL SELECT 25034, 'creature_action', '3000'
    UNION ALL SELECT 25034, 'creature_mind', '3000'
    UNION ALL SELECT 25034, 'creature_constitution', '3000'
    UNION ALL SELECT 25034, 'creature_focus', '3000'
    UNION ALL SELECT 25034, 'creature_quickness', '3000'
    UNION ALL SELECT 25034, 'creature_stamina', '3000'
    UNION ALL SELECT 25034, 'creature_strength', '3000'
    UNION ALL SELECT 25034, 'creature_willpower', '3000'
    UNION ALL SELECT 25034, 'creature_ham_min', '3000'
    UNION ALL SELECT 25034, 'creature_ham_max', '3000'
    UNION ALL SELECT 25034, 'creature_is_roaming', '0'
    UNION ALL SELECT 25034, 'creature_is_aggressive', '0'
    UNION ALL SELECT 25035, 'creature_health', '3000'
    UNION ALL SELECT 25035, 'creature_action', '3000'
    UNION ALL SELECT 25035, 'creature_mind', '3000'
    UNION ALL SELECT 25035, 'creature_constitution', '3000'
    UNION ALL SELECT 25035, 'creature_focus', '3000'
    UNION ALL SELECT 25035, 'creature_quickness', '3000'
    UNION ALL SELECT 25035, 'creature_stamina', '3000'
    UNION ALL SELECT 25035, 'creature_strength', '3000'
    UNION ALL SELECT 25035, 'creature_willpower', '3000'
    UNION ALL SELECT 25035, 'creature_ham_min', '3000'
    UNION ALL SELECT 25035, 'creature_ham_max', '3000'
    UNION ALL SELECT 25035, 'creature_is_roaming', '0'
    UNION ALL SELECT 25035, 'creature_is_aggressive', '0'
    UNION ALL SELECT 25036, 'creature_health', '3000'
    UNION ALL SELECT 25036, 'creature_action', '3000'
    UNION ALL SELECT 25036, 'creature_mind', '3000'
    UNION ALL SELECT 25036, 'creature_constitution', '3000'
    UNION ALL SELECT 25036, 'creature_focus', '3000'
    UNION ALL SELECT 25036, 'creature_quickness', '3000'
    UNION ALL SELECT 25036, 'creature_stamina', '3000'
    UNION ALL SELECT 25036, 'creature_strength', '3000'
    UNION ALL SELECT 25036, 'creature_willpower', '3000'
    UNION ALL SELECT 25036, 'creature_ham_min', '3000'
    UNION ALL SELECT 25036, 'creature_ham_max', '3000'
    UNION ALL SELECT 25036, 'creature_is_roaming', '0'
    UNION ALL SELECT 25036, 'creature_is_aggressive', '0'
    UNION ALL SELECT 25037, 'creature_health', '3000'
    UNION ALL SELECT 25037, 'creature_action', '3000'
    UNION ALL SELECT 25037, 'creature_mind', '3000'
    UNION ALL SELECT 25037, 'creature_constitution', '3000'
    UNION ALL SELECT 25037, 'creature_focus', '3000'
    UNION ALL SELECT 25037, 'creature_quickness', '3000'
    UNION ALL SELECT 25037, 'creature_stamina', '3000'
    UNION ALL SELECT 25037, 'creature_strength', '3000'
    UNION ALL SELECT 25037, 'creature_willpower', '3000'
    UNION ALL SELECT 25037, 'creature_ham_min', '3000'
    UNION ALL SELECT 25037, 'creature_ham_max', '3000'
    UNION ALL SELECT 25037, 'creature_is_roaming', '0'
    UNION ALL SELECT 25037, 'creature_is_aggressive', '0'
    UNION ALL SELECT 25038, 'creature_health', '3000'
    UNION ALL SELECT 25038, 'creature_action', '3000'
    UNION ALL SELECT 25038, 'creature_mind', '3000'
    UNION ALL SELECT 25038, 'creature_constitution', '3000'
    UNION ALL SELECT 25038, 'creature_focus', '3000'
    UNION ALL SELECT 25038, 'creature_quickness', '3000'
    UNION ALL SELECT 25038, 'creature_stamina', '3000'
    UNION ALL SELECT 25038, 'creature_strength', '3000'
    UNION ALL SELECT 25038, 'creature_willpower', '3000'
    UNION ALL SELECT 25038, 'creature_ham_min', '3000'
    UNION ALL SELECT 25038, 'creature_ham_max', '3000'
    UNION ALL SELECT 25038, 'creature_is_roaming', '0'
    UNION ALL SELECT 25038, 'creature_is_aggressive', '0'
    UNION ALL SELECT 25038, 'base_conversation', '2838'
    UNION ALL SELECT 25039, 'creature_health', '3000'
    UNION ALL SELECT 25039, 'creature_action', '3000'
    UNION ALL SELECT 25039, 'creature_mind', '3000'
    UNION ALL SELECT 25039, 'creature_constitution', '3000'
    UNION ALL SELECT 25039, 'creature_focus', '3000'
    UNION ALL SELECT 25039, 'creature_quickness', '3000'
    UNION ALL SELECT 25039, 'creature_stamina', '3000'
    UNION ALL SELECT 25039, 'creature_strength', '3000'
    UNION ALL SELECT 25039, 'creature_willpower', '3000'
    UNION ALL SELECT 25039, 'creature_ham_min', '3000'
    UNION ALL SELECT 25039, 'creature_ham_max', '3000'
    UNION ALL SELECT 25039, 'creature_is_roaming', '0'
    UNION ALL SELECT 25039, 'creature_is_aggressive', '0'
    UNION ALL SELECT 25039, 'base_conversation', '2838'
    UNION ALL SELECT 25040, 'creature_health', '3000'
    UNION ALL SELECT 25040, 'creature_action', '3000'
    UNION ALL SELECT 25040, 'creature_mind', '3000'
    UNION ALL SELECT 25040, 'creature_constitution', '3000'
    UNION ALL SELECT 25040, 'creature_focus', '3000'
    UNION ALL SELECT 25040, 'creature_quickness', '3000'
    UNION ALL SELECT 25040, 'creature_stamina', '3000'
    UNION ALL SELECT 25040, 'creature_strength', '3000'
    UNION ALL SELECT 25040, 'creature_willpower', '3000'
    UNION ALL SELECT 25040, 'creature_ham_min', '3000'
    UNION ALL SELECT 25040, 'creature_ham_max', '3000'
    UNION ALL SELECT 25040, 'creature_is_roaming', '0'
    UNION ALL SELECT 25040, 'creature_is_aggressive', '0'
    UNION ALL SELECT 25041, 'creature_health', '1000'
    UNION ALL SELECT 25041, 'creature_action', '1000'
    UNION ALL SELECT 25041, 'creature_mind', '1000'
    UNION ALL SELECT 25041, 'creature_constitution', '1000'
    UNION ALL SELECT 25041, 'creature_focus', '1000'
    UNION ALL SELECT 25041, 'creature_quickness', '1000'
    UNION ALL SELECT 25041, 'creature_stamina', '1000'
    UNION ALL SELECT 25041, 'creature_strength', '1000'
    UNION ALL SELECT 25041, 'creature_willpower', '1000'
    UNION ALL SELECT 25041, 'creature_ham_min', '900'
    UNION ALL SELECT 25041, 'creature_ham_max', '1100'
    UNION ALL SELECT 25041, 'creature_is_roaming', '0'
    UNION ALL SELECT 25041, 'creature_is_aggressive', '1'
    UNION ALL SELECT 25041, 'creature_damage_min', '60'
    UNION ALL SELECT 25041, 'creature_damage_max', '80'
    UNION ALL SELECT 25041, 'creature_tohit', '26'
    UNION ALL SELECT 25041, 'creature_xp', '356'
    UNION ALL SELECT 25041, 'creature_social_group', 'Sith Shadows'
    UNION ALL SELECT 25041, 'creature_group_assist', '1'
    UNION ALL SELECT 25041, 'Pack', '1'
    UNION ALL SELECT 25041, 'creature_weapon', 'object/weapon/ranged/carbine/shared_carbine_dh17.iff'
    UNION ALL SELECT 25041, 'creature_humanoid', '1'
    UNION ALL SELECT 25041, 'killer', '1'
    UNION ALL SELECT 25041, 'creature_damage_max_range', '50'
    UNION ALL SELECT 25042, 'creature_health', '1000'
    UNION ALL SELECT 25042, 'creature_action', '1000'
    UNION ALL SELECT 25042, 'creature_mind', '1000'
    UNION ALL SELECT 25042, 'creature_constitution', '1000'
    UNION ALL SELECT 25042, 'creature_focus', '1000'
    UNION ALL SELECT 25042, 'creature_quickness', '1000'
    UNION ALL SELECT 25042, 'creature_stamina', '1000'
    UNION ALL SELECT 25042, 'creature_strength', '1000'
    UNION ALL SELECT 25042, 'creature_willpower', '1000'
    UNION ALL SELECT 25042, 'creature_ham_min', '900'
    UNION ALL SELECT 25042, 'creature_ham_max', '1100'
    UNION ALL SELECT 25042, 'creature_is_roaming', '0'
    UNION ALL SELECT 25042, 'creature_is_aggressive', '1'
    UNION ALL SELECT 25042, 'creature_damage_min', '60'
    UNION ALL SELECT 25042, 'creature_damage_max', '80'
    UNION ALL SELECT 25042, 'creature_tohit', '26'
    UNION ALL SELECT 25042, 'creature_xp', '356'
    UNION ALL SELECT 25042, 'creature_social_group', 'Sith Shadows'
    UNION ALL SELECT 25042, 'creature_group_assist', '1'
    UNION ALL SELECT 25042, 'Pack', '1'
    UNION ALL SELECT 25042, 'creature_weapon', 'object/weapon/ranged/carbine/shared_carbine_dh17.iff'
    UNION ALL SELECT 25042, 'creature_humanoid', '1'
    UNION ALL SELECT 25042, 'killer', '1'
    UNION ALL SELECT 25042, 'creature_damage_max_range', '50'
    UNION ALL SELECT 25043, 'creature_health', '1000'
    UNION ALL SELECT 25043, 'creature_action', '1000'
    UNION ALL SELECT 25043, 'creature_mind', '1000'
    UNION ALL SELECT 25043, 'creature_constitution', '1000'
    UNION ALL SELECT 25043, 'creature_focus', '1000'
    UNION ALL SELECT 25043, 'creature_quickness', '1000'
    UNION ALL SELECT 25043, 'creature_stamina', '1000'
    UNION ALL SELECT 25043, 'creature_strength', '1000'
    UNION ALL SELECT 25043, 'creature_willpower', '1000'
    UNION ALL SELECT 25043, 'creature_ham_min', '900'
    UNION ALL SELECT 25043, 'creature_ham_max', '1100'
    UNION ALL SELECT 25043, 'creature_is_roaming', '0'
    UNION ALL SELECT 25043, 'creature_is_aggressive', '1'
    UNION ALL SELECT 25043, 'creature_damage_min', '60'
    UNION ALL SELECT 25043, 'creature_damage_max', '80'
    UNION ALL SELECT 25043, 'creature_tohit', '26'
    UNION ALL SELECT 25043, 'creature_xp', '356'
    UNION ALL SELECT 25043, 'creature_social_group', 'Sith Shadows'
    UNION ALL SELECT 25043, 'creature_group_assist', '1'
    UNION ALL SELECT 25043, 'Pack', '1'
    UNION ALL SELECT 25043, 'creature_weapon', 'object/weapon/ranged/carbine/shared_carbine_dh17.iff'
    UNION ALL SELECT 25043, 'creature_humanoid', '1'
    UNION ALL SELECT 25043, 'killer', '1'
    UNION ALL SELECT 25043, 'creature_damage_max_range', '50'
    UNION ALL SELECT 25044, 'creature_health', '1000'
    UNION ALL SELECT 25044, 'creature_action', '1000'
    UNION ALL SELECT 25044, 'creature_mind', '1000'
    UNION ALL SELECT 25044, 'creature_constitution', '1000'
    UNION ALL SELECT 25044, 'creature_focus', '1000'
    UNION ALL SELECT 25044, 'creature_quickness', '1000'
    UNION ALL SELECT 25044, 'creature_stamina', '1000'
    UNION ALL SELECT 25044, 'creature_strength', '1000'
    UNION ALL SELECT 25044, 'creature_willpower', '1000'
    UNION ALL SELECT 25044, 'creature_ham_min', '900'
    UNION ALL SELECT 25044, 'creature_ham_max', '1100'
    UNION ALL SELECT 25044, 'creature_is_roaming', '0'
    UNION ALL SELECT 25044, 'creature_is_aggressive', '1'
    UNION ALL SELECT 25044, 'creature_damage_min', '60'
    UNION ALL SELECT 25044, 'creature_damage_max', '80'
    UNION ALL SELECT 25044, 'creature_tohit', '26'
    UNION ALL SELECT 25044, 'creature_xp', '356'
    UNION ALL SELECT 25044, 'creature_social_group', 'Sith Shadows'
    UNION ALL SELECT 25044, 'creature_group_assist', '1'
    UNION ALL SELECT 25044, 'Pack', '1'
    UNION ALL SELECT 25044, 'creature_weapon', 'object/weapon/ranged/carbine/shared_carbine_dh17.iff'
    UNION ALL SELECT 25044, 'creature_humanoid', '1'
    UNION ALL SELECT 25044, 'killer', '1'
    UNION ALL SELECT 25044, 'creature_damage_max_range', '50'
    UNION ALL SELECT 25045, 'creature_health', '2500'
    UNION ALL SELECT 25045, 'creature_action', '2500'
    UNION ALL SELECT 25045, 'creature_mind', '2500'
    UNION ALL SELECT 25045, 'creature_constitution', '2500'
    UNION ALL SELECT 25045, 'creature_focus', '2500'
    UNION ALL SELECT 25045, 'creature_quickness', '2500'
    UNION ALL SELECT 25045, 'creature_stamina', '2500'
    UNION ALL SELECT 25045, 'creature_strength', '2500'
    UNION ALL SELECT 25045, 'creature_willpower', '2500'
    UNION ALL SELECT 25045, 'creature_ham_min', '2200'
    UNION ALL SELECT 25045, 'creature_ham_max', '2800'
    UNION ALL SELECT 25045, 'creature_is_roaming', '0'
    UNION ALL SELECT 25045, 'creature_is_aggressive', '1'
    UNION ALL SELECT 25045, 'creature_damage_min', '130'
    UNION ALL SELECT 25045, 'creature_damage_max', '150'
    UNION ALL SELECT 25045, 'creature_tohit', '30'
    UNION ALL SELECT 25045, 'creature_xp', '1210'
    UNION ALL SELECT 25045, 'creature_social_group', 'Sith Shadows'
    UNION ALL SELECT 25045, 'creature_group_assist', '1'
    UNION ALL SELECT 25045, 'Pack', '1'
    UNION ALL SELECT 25045, 'creature_weapon', 'object/weapon/ranged/carbine/shared_carbine_dh17.iff'
    UNION ALL SELECT 25045, 'creature_humanoid', '1'
    UNION ALL SELECT 25045, 'killer', '1'
    UNION ALL SELECT 25045, 'creature_damage_max_range', '50'
    UNION ALL SELECT 25046, 'creature_health', '2500'
    UNION ALL SELECT 25046, 'creature_action', '2500'
    UNION ALL SELECT 25046, 'creature_mind', '2500'
    UNION ALL SELECT 25046, 'creature_constitution', '2500'
    UNION ALL SELECT 25046, 'creature_focus', '2500'
    UNION ALL SELECT 25046, 'creature_quickness', '2500'
    UNION ALL SELECT 25046, 'creature_stamina', '2500'
    UNION ALL SELECT 25046, 'creature_strength', '2500'
    UNION ALL SELECT 25046, 'creature_willpower', '2500'
    UNION ALL SELECT 25046, 'creature_ham_min', '2200'
    UNION ALL SELECT 25046, 'creature_ham_max', '2800'
    UNION ALL SELECT 25046, 'creature_is_roaming', '0'
    UNION ALL SELECT 25046, 'creature_is_aggressive', '1'
    UNION ALL SELECT 25046, 'creature_damage_min', '130'
    UNION ALL SELECT 25046, 'creature_damage_max', '150'
    UNION ALL SELECT 25046, 'creature_tohit', '30'
    UNION ALL SELECT 25046, 'creature_xp', '1210'
    UNION ALL SELECT 25046, 'creature_social_group', 'Sith Shadows'
    UNION ALL SELECT 25046, 'creature_group_assist', '1'
    UNION ALL SELECT 25046, 'Pack', '1'
    UNION ALL SELECT 25046, 'creature_weapon', 'object/weapon/ranged/carbine/shared_carbine_dh17.iff'
    UNION ALL SELECT 25046, 'creature_humanoid', '1'
    UNION ALL SELECT 25046, 'killer', '1'
    UNION ALL SELECT 25046, 'creature_damage_max_range', '50'
    UNION ALL SELECT 25047, 'creature_health', '2500'
    UNION ALL SELECT 25047, 'creature_action', '2500'
    UNION ALL SELECT 25047, 'creature_mind', '2500'
    UNION ALL SELECT 25047, 'creature_constitution', '2500'
    UNION ALL SELECT 25047, 'creature_focus', '2500'
    UNION ALL SELECT 25047, 'creature_quickness', '2500'
    UNION ALL SELECT 25047, 'creature_stamina', '2500'
    UNION ALL SELECT 25047, 'creature_strength', '2500'
    UNION ALL SELECT 25047, 'creature_willpower', '2500'
    UNION ALL SELECT 25047, 'creature_ham_min', '2200'
    UNION ALL SELECT 25047, 'creature_ham_max', '2800'
    UNION ALL SELECT 25047, 'creature_is_roaming', '0'
    UNION ALL SELECT 25047, 'creature_is_aggressive', '1'
    UNION ALL SELECT 25047, 'creature_damage_min', '130'
    UNION ALL SELECT 25047, 'creature_damage_max', '150'
    UNION ALL SELECT 25047, 'creature_tohit', '30'
    UNION ALL SELECT 25047, 'creature_xp', '1210'
    UNION ALL SELECT 25047, 'creature_social_group', 'Sith Shadows'
    UNION ALL SELECT 25047, 'creature_group_assist', '1'
    UNION ALL SELECT 25047, 'Pack', '1'
    UNION ALL SELECT 25047, 'creature_weapon', 'object/weapon/ranged/carbine/shared_carbine_dh17.iff'
    UNION ALL SELECT 25047, 'creature_humanoid', '1'
    UNION ALL SELECT 25047, 'killer', '1'
    UNION ALL SELECT 25047, 'creature_damage_max_range', '50'
    UNION ALL SELECT 25048, 'creature_health', '2500'
    UNION ALL SELECT 25048, 'creature_action', '2500'
    UNION ALL SELECT 25048, 'creature_mind', '2500'
    UNION ALL SELECT 25048, 'creature_constitution', '2500'
    UNION ALL SELECT 25048, 'creature_focus', '2500'
    UNION ALL SELECT 25048, 'creature_quickness', '2500'
    UNION ALL SELECT 25048, 'creature_stamina', '2500'
    UNION ALL SELECT 25048, 'creature_strength', '2500'
    UNION ALL SELECT 25048, 'creature_willpower', '2500'
    UNION ALL SELECT 25048, 'creature_ham_min', '2200'
    UNION ALL SELECT 25048, 'creature_ham_max', '2800'
    UNION ALL SELECT 25048, 'creature_is_roaming', '0'
    UNION ALL SELECT 25048, 'creature_is_aggressive', '1'
    UNION ALL SELECT 25048, 'creature_damage_min', '130'
    UNION ALL SELECT 25048, 'creature_damage_max', '150'
    UNION ALL SELECT 25048, 'creature_tohit', '30'
    UNION ALL SELECT 25048, 'creature_xp', '1210'
    UNION ALL SELECT 25048, 'creature_social_group', 'Sith Shadows'
    UNION ALL SELECT 25048, 'creature_group_assist', '1'
    UNION ALL SELECT 25048, 'Pack', '1'
    UNION ALL SELECT 25048, 'creature_weapon', 'object/weapon/ranged/carbine/shared_carbine_dh17.iff'
    UNION ALL SELECT 25048, 'creature_humanoid', '1'
    UNION ALL SELECT 25048, 'killer', '1'
    UNION ALL SELECT 25048, 'creature_damage_max_range', '50'
    UNION ALL SELECT 25049, 'creature_health', '8200'
    UNION ALL SELECT 25049, 'creature_action', '8200'
    UNION ALL SELECT 25049, 'creature_mind', '8200'
    UNION ALL SELECT 25049, 'creature_constitution', '8200'
    UNION ALL SELECT 25049, 'creature_focus', '8200'
    UNION ALL SELECT 25049, 'creature_quickness', '8200'
    UNION ALL SELECT 25049, 'creature_stamina', '8200'
    UNION ALL SELECT 25049, 'creature_strength', '8200'
    UNION ALL SELECT 25049, 'creature_willpower', '8200'
    UNION ALL SELECT 25049, 'creature_ham_min', '7400'
    UNION ALL SELECT 25049, 'creature_ham_max', '9000'
    UNION ALL SELECT 25049, 'creature_is_roaming', '0'
    UNION ALL SELECT 25049, 'creature_is_aggressive', '1'
    UNION ALL SELECT 25049, 'creature_damage_min', '280'
    UNION ALL SELECT 25049, 'creature_damage_max', '290'
    UNION ALL SELECT 25049, 'creature_tohit', '38'
    UNION ALL SELECT 25049, 'creature_xp', '4169'
    UNION ALL SELECT 25049, 'creature_social_group', 'Sith Shadows'
    UNION ALL SELECT 25049, 'creature_group_assist', '1'
    UNION ALL SELECT 25049, 'Pack', '1'
    UNION ALL SELECT 25049, 'creature_weapon', 'object/weapon/ranged/carbine/shared_carbine_dh17.iff'
    UNION ALL SELECT 25049, 'creature_humanoid', '1'
    UNION ALL SELECT 25049, 'killer', '1'
    UNION ALL SELECT 25049, 'creature_damage_max_range', '50'
    UNION ALL SELECT 25049, 'cat_armor_effectiveness.armor_eff_elemental_acid', '10'
    UNION ALL SELECT 25049, 'cat_armor_effectiveness.armor_eff_blast', '10'
    UNION ALL SELECT 25049, 'cat_armor_effectiveness.armor_eff_elemental_cold', '10'
    UNION ALL SELECT 25049, 'cat_armor_effectiveness.armor_eff_elemental_electrical', '10'
    UNION ALL SELECT 25049, 'cat_armor_effectiveness.armor_eff_energy', '10'
    UNION ALL SELECT 25049, 'cat_armor_effectiveness.armor_eff_elemental_heat', '10'
    UNION ALL SELECT 25049, 'cat_armor_effectiveness.armor_eff_kinetic', '10'
    UNION ALL SELECT 25049, 'cat_armor_effectiveness.armor_eff_stun', '10'
    UNION ALL SELECT 25050, 'creature_health', '8200'
    UNION ALL SELECT 25050, 'creature_action', '8200'
    UNION ALL SELECT 25050, 'creature_mind', '8200'
    UNION ALL SELECT 25050, 'creature_constitution', '8200'
    UNION ALL SELECT 25050, 'creature_focus', '8200'
    UNION ALL SELECT 25050, 'creature_quickness', '8200'
    UNION ALL SELECT 25050, 'creature_stamina', '8200'
    UNION ALL SELECT 25050, 'creature_strength', '8200'
    UNION ALL SELECT 25050, 'creature_willpower', '8200'
    UNION ALL SELECT 25050, 'creature_ham_min', '7400'
    UNION ALL SELECT 25050, 'creature_ham_max', '9000'
    UNION ALL SELECT 25050, 'creature_is_roaming', '0'
    UNION ALL SELECT 25050, 'creature_is_aggressive', '1'
    UNION ALL SELECT 25050, 'creature_damage_min', '280'
    UNION ALL SELECT 25050, 'creature_damage_max', '290'
    UNION ALL SELECT 25050, 'creature_tohit', '38'
    UNION ALL SELECT 25050, 'creature_xp', '4169'
    UNION ALL SELECT 25050, 'creature_social_group', 'Sith Shadows'
    UNION ALL SELECT 25050, 'creature_group_assist', '1'
    UNION ALL SELECT 25050, 'Pack', '1'
    UNION ALL SELECT 25050, 'creature_weapon', 'object/weapon/ranged/carbine/shared_carbine_dh17.iff'
    UNION ALL SELECT 25050, 'creature_humanoid', '1'
    UNION ALL SELECT 25050, 'killer', '1'
    UNION ALL SELECT 25050, 'creature_damage_max_range', '50'
    UNION ALL SELECT 25050, 'cat_armor_effectiveness.armor_eff_elemental_acid', '10'
    UNION ALL SELECT 25050, 'cat_armor_effectiveness.armor_eff_blast', '10'
    UNION ALL SELECT 25050, 'cat_armor_effectiveness.armor_eff_elemental_cold', '10'
    UNION ALL SELECT 25050, 'cat_armor_effectiveness.armor_eff_elemental_electrical', '10'
    UNION ALL SELECT 25050, 'cat_armor_effectiveness.armor_eff_energy', '10'
    UNION ALL SELECT 25050, 'cat_armor_effectiveness.armor_eff_elemental_heat', '10'
    UNION ALL SELECT 25050, 'cat_armor_effectiveness.armor_eff_kinetic', '10'
    UNION ALL SELECT 25050, 'cat_armor_effectiveness.armor_eff_stun', '10'
    UNION ALL SELECT 25051, 'creature_health', '8200'
    UNION ALL SELECT 25051, 'creature_action', '8200'
    UNION ALL SELECT 25051, 'creature_mind', '8200'
    UNION ALL SELECT 25051, 'creature_constitution', '8200'
    UNION ALL SELECT 25051, 'creature_focus', '8200'
    UNION ALL SELECT 25051, 'creature_quickness', '8200'
    UNION ALL SELECT 25051, 'creature_stamina', '8200'
    UNION ALL SELECT 25051, 'creature_strength', '8200'
    UNION ALL SELECT 25051, 'creature_willpower', '8200'
    UNION ALL SELECT 25051, 'creature_ham_min', '7400'
    UNION ALL SELECT 25051, 'creature_ham_max', '9000'
    UNION ALL SELECT 25051, 'creature_is_roaming', '0'
    UNION ALL SELECT 25051, 'creature_is_aggressive', '1'
    UNION ALL SELECT 25051, 'creature_damage_min', '280'
    UNION ALL SELECT 25051, 'creature_damage_max', '290'
    UNION ALL SELECT 25051, 'creature_tohit', '38'
    UNION ALL SELECT 25051, 'creature_xp', '4169'
    UNION ALL SELECT 25051, 'creature_social_group', 'Sith Shadows'
    UNION ALL SELECT 25051, 'creature_group_assist', '1'
    UNION ALL SELECT 25051, 'Pack', '1'
    UNION ALL SELECT 25051, 'creature_weapon', 'object/weapon/ranged/carbine/shared_carbine_dh17.iff'
    UNION ALL SELECT 25051, 'creature_humanoid', '1'
    UNION ALL SELECT 25051, 'killer', '1'
    UNION ALL SELECT 25051, 'creature_damage_max_range', '50'
    UNION ALL SELECT 25051, 'cat_armor_effectiveness.armor_eff_elemental_acid', '10'
    UNION ALL SELECT 25051, 'cat_armor_effectiveness.armor_eff_blast', '10'
    UNION ALL SELECT 25051, 'cat_armor_effectiveness.armor_eff_elemental_cold', '10'
    UNION ALL SELECT 25051, 'cat_armor_effectiveness.armor_eff_elemental_electrical', '10'
    UNION ALL SELECT 25051, 'cat_armor_effectiveness.armor_eff_energy', '10'
    UNION ALL SELECT 25051, 'cat_armor_effectiveness.armor_eff_elemental_heat', '10'
    UNION ALL SELECT 25051, 'cat_armor_effectiveness.armor_eff_kinetic', '10'
    UNION ALL SELECT 25051, 'cat_armor_effectiveness.armor_eff_stun', '10'
    UNION ALL SELECT 25052, 'creature_health', '8200'
    UNION ALL SELECT 25052, 'creature_action', '8200'
    UNION ALL SELECT 25052, 'creature_mind', '8200'
    UNION ALL SELECT 25052, 'creature_constitution', '8200'
    UNION ALL SELECT 25052, 'creature_focus', '8200'
    UNION ALL SELECT 25052, 'creature_quickness', '8200'
    UNION ALL SELECT 25052, 'creature_stamina', '8200'
    UNION ALL SELECT 25052, 'creature_strength', '8200'
    UNION ALL SELECT 25052, 'creature_willpower', '8200'
    UNION ALL SELECT 25052, 'creature_ham_min', '7400'
    UNION ALL SELECT 25052, 'creature_ham_max', '9000'
    UNION ALL SELECT 25052, 'creature_is_roaming', '0'
    UNION ALL SELECT 25052, 'creature_is_aggressive', '1'
    UNION ALL SELECT 25052, 'creature_damage_min', '280'
    UNION ALL SELECT 25052, 'creature_damage_max', '290'
    UNION ALL SELECT 25052, 'creature_tohit', '38'
    UNION ALL SELECT 25052, 'creature_xp', '4169'
    UNION ALL SELECT 25052, 'creature_social_group', 'Sith Shadows'
    UNION ALL SELECT 25052, 'creature_group_assist', '1'
    UNION ALL SELECT 25052, 'Pack', '1'
    UNION ALL SELECT 25052, 'creature_weapon', 'object/weapon/ranged/carbine/shared_carbine_dh17.iff'
    UNION ALL SELECT 25052, 'creature_humanoid', '1'
    UNION ALL SELECT 25052, 'killer', '1'
    UNION ALL SELECT 25052, 'creature_damage_max_range', '50'
    UNION ALL SELECT 25052, 'cat_armor_effectiveness.armor_eff_elemental_acid', '10'
    UNION ALL SELECT 25052, 'cat_armor_effectiveness.armor_eff_blast', '10'
    UNION ALL SELECT 25052, 'cat_armor_effectiveness.armor_eff_elemental_cold', '10'
    UNION ALL SELECT 25052, 'cat_armor_effectiveness.armor_eff_elemental_electrical', '10'
    UNION ALL SELECT 25052, 'cat_armor_effectiveness.armor_eff_energy', '10'
    UNION ALL SELECT 25052, 'cat_armor_effectiveness.armor_eff_elemental_heat', '10'
    UNION ALL SELECT 25052, 'cat_armor_effectiveness.armor_eff_kinetic', '10'
    UNION ALL SELECT 25052, 'cat_armor_effectiveness.armor_eff_stun', '10'
    UNION ALL SELECT 25053, 'creature_health', '13000'
    UNION ALL SELECT 25053, 'creature_action', '13000'
    UNION ALL SELECT 25053, 'creature_mind', '13000'
    UNION ALL SELECT 25053, 'creature_constitution', '13000'
    UNION ALL SELECT 25053, 'creature_focus', '13000'
    UNION ALL SELECT 25053, 'creature_quickness', '13000'
    UNION ALL SELECT 25053, 'creature_stamina', '13000'
    UNION ALL SELECT 25053, 'creature_strength', '13000'
    UNION ALL SELECT 25053, 'creature_willpower', '13000'
    UNION ALL SELECT 25053, 'creature_ham_min', '12000'
    UNION ALL SELECT 25053, 'creature_ham_max', '14000'
    UNION ALL SELECT 25053, 'creature_is_roaming', '0'
    UNION ALL SELECT 25053, 'creature_is_aggressive', '1'
    UNION ALL SELECT 25053, 'creature_damage_min', '560'
    UNION ALL SELECT 25053, 'creature_damage_max', '780'
    UNION ALL SELECT 25053, 'creature_tohit', '62'
    UNION ALL SELECT 25053, 'creature_xp', '13500'
    UNION ALL SELECT 25053, 'creature_social_group', 'Sith Shadows'
    UNION ALL SELECT 25053, 'creature_group_assist', '1'
    UNION ALL SELECT 25053, 'Pack', '1'
    UNION ALL SELECT 25053, 'creature_weapon', 'object/weapon/ranged/carbine/shared_carbine_dh17.iff'
    UNION ALL SELECT 25053, 'creature_humanoid', '1'
    UNION ALL SELECT 25053, 'killer', '1'
    UNION ALL SELECT 25053, 'creature_damage_max_range', '50'
    UNION ALL SELECT 25053, 'cat_armor_effectiveness.armor_eff_elemental_acid', '70'
    UNION ALL SELECT 25053, 'cat_armor_effectiveness.armor_eff_blast', '70'
    UNION ALL SELECT 25053, 'cat_armor_effectiveness.armor_eff_elemental_cold', '70'
    UNION ALL SELECT 25053, 'cat_armor_effectiveness.armor_eff_elemental_electrical', '70'
    UNION ALL SELECT 25053, 'cat_armor_effectiveness.armor_eff_energy', '70'
    UNION ALL SELECT 25053, 'cat_armor_effectiveness.armor_eff_elemental_heat', '70'
    UNION ALL SELECT 25053, 'cat_armor_effectiveness.armor_eff_kinetic', '70'
    UNION ALL SELECT 25053, 'cat_armor_effectiveness.armor_eff_stun', '70'
    UNION ALL SELECT 25054, 'creature_health', '13000'
    UNION ALL SELECT 25054, 'creature_action', '13000'
    UNION ALL SELECT 25054, 'creature_mind', '13000'
    UNION ALL SELECT 25054, 'creature_constitution', '13000'
    UNION ALL SELECT 25054, 'creature_focus', '13000'
    UNION ALL SELECT 25054, 'creature_quickness', '13000'
    UNION ALL SELECT 25054, 'creature_stamina', '13000'
    UNION ALL SELECT 25054, 'creature_strength', '13000'
    UNION ALL SELECT 25054, 'creature_willpower', '13000'
    UNION ALL SELECT 25054, 'creature_ham_min', '12000'
    UNION ALL SELECT 25054, 'creature_ham_max', '14000'
    UNION ALL SELECT 25054, 'creature_is_roaming', '0'
    UNION ALL SELECT 25054, 'creature_is_aggressive', '1'
    UNION ALL SELECT 25054, 'creature_damage_min', '560'
    UNION ALL SELECT 25054, 'creature_damage_max', '780'
    UNION ALL SELECT 25054, 'creature_tohit', '62'
    UNION ALL SELECT 25054, 'creature_xp', '13500'
    UNION ALL SELECT 25054, 'creature_social_group', 'Sith Shadows'
    UNION ALL SELECT 25054, 'creature_group_assist', '1'
    UNION ALL SELECT 25054, 'Pack', '1'
    UNION ALL SELECT 25054, 'creature_weapon', 'object/weapon/ranged/carbine/shared_carbine_dh17.iff'
    UNION ALL SELECT 25054, 'creature_humanoid', '1'
    UNION ALL SELECT 25054, 'killer', '1'
    UNION ALL SELECT 25054, 'creature_damage_max_range', '50'
    UNION ALL SELECT 25054, 'cat_armor_effectiveness.armor_eff_elemental_acid', '70'
    UNION ALL SELECT 25054, 'cat_armor_effectiveness.armor_eff_blast', '70'
    UNION ALL SELECT 25054, 'cat_armor_effectiveness.armor_eff_elemental_cold', '70'
    UNION ALL SELECT 25054, 'cat_armor_effectiveness.armor_eff_elemental_electrical', '70'
    UNION ALL SELECT 25054, 'cat_armor_effectiveness.armor_eff_energy', '70'
    UNION ALL SELECT 25054, 'cat_armor_effectiveness.armor_eff_elemental_heat', '70'
    UNION ALL SELECT 25054, 'cat_armor_effectiveness.armor_eff_kinetic', '70'
    UNION ALL SELECT 25054, 'cat_armor_effectiveness.armor_eff_stun', '70'
    UNION ALL SELECT 25055, 'creature_health', '13000'
    UNION ALL SELECT 25055, 'creature_action', '13000'
    UNION ALL SELECT 25055, 'creature_mind', '13000'
    UNION ALL SELECT 25055, 'creature_constitution', '13000'
    UNION ALL SELECT 25055, 'creature_focus', '13000'
    UNION ALL SELECT 25055, 'creature_quickness', '13000'
    UNION ALL SELECT 25055, 'creature_stamina', '13000'
    UNION ALL SELECT 25055, 'creature_strength', '13000'
    UNION ALL SELECT 25055, 'creature_willpower', '13000'
    UNION ALL SELECT 25055, 'creature_ham_min', '12000'
    UNION ALL SELECT 25055, 'creature_ham_max', '14000'
    UNION ALL SELECT 25055, 'creature_is_roaming', '0'
    UNION ALL SELECT 25055, 'creature_is_aggressive', '1'
    UNION ALL SELECT 25055, 'creature_damage_min', '560'
    UNION ALL SELECT 25055, 'creature_damage_max', '780'
    UNION ALL SELECT 25055, 'creature_tohit', '62'
    UNION ALL SELECT 25055, 'creature_xp', '13500'
    UNION ALL SELECT 25055, 'creature_social_group', 'Sith Shadows'
    UNION ALL SELECT 25055, 'creature_group_assist', '1'
    UNION ALL SELECT 25055, 'Pack', '1'
    UNION ALL SELECT 25055, 'creature_weapon', 'object/weapon/ranged/carbine/shared_carbine_dh17.iff'
    UNION ALL SELECT 25055, 'creature_humanoid', '1'
    UNION ALL SELECT 25055, 'killer', '1'
    UNION ALL SELECT 25055, 'creature_damage_max_range', '50'
    UNION ALL SELECT 25055, 'cat_armor_effectiveness.armor_eff_elemental_acid', '70'
    UNION ALL SELECT 25055, 'cat_armor_effectiveness.armor_eff_blast', '70'
    UNION ALL SELECT 25055, 'cat_armor_effectiveness.armor_eff_elemental_cold', '70'
    UNION ALL SELECT 25055, 'cat_armor_effectiveness.armor_eff_elemental_electrical', '70'
    UNION ALL SELECT 25055, 'cat_armor_effectiveness.armor_eff_energy', '70'
    UNION ALL SELECT 25055, 'cat_armor_effectiveness.armor_eff_elemental_heat', '70'
    UNION ALL SELECT 25055, 'cat_armor_effectiveness.armor_eff_kinetic', '70'
    UNION ALL SELECT 25055, 'cat_armor_effectiveness.armor_eff_stun', '70'
    UNION ALL SELECT 25056, 'creature_health', '13000'
    UNION ALL SELECT 25056, 'creature_action', '13000'
    UNION ALL SELECT 25056, 'creature_mind', '13000'
    UNION ALL SELECT 25056, 'creature_constitution', '13000'
    UNION ALL SELECT 25056, 'creature_focus', '13000'
    UNION ALL SELECT 25056, 'creature_quickness', '13000'
    UNION ALL SELECT 25056, 'creature_stamina', '13000'
    UNION ALL SELECT 25056, 'creature_strength', '13000'
    UNION ALL SELECT 25056, 'creature_willpower', '13000'
    UNION ALL SELECT 25056, 'creature_ham_min', '12000'
    UNION ALL SELECT 25056, 'creature_ham_max', '14000'
    UNION ALL SELECT 25056, 'creature_is_roaming', '0'
    UNION ALL SELECT 25056, 'creature_is_aggressive', '1'
    UNION ALL SELECT 25056, 'creature_damage_min', '450'
    UNION ALL SELECT 25056, 'creature_damage_max', '600'
    UNION ALL SELECT 25056, 'creature_tohit', '55'
    UNION ALL SELECT 25056, 'creature_xp', '11500'
    UNION ALL SELECT 25056, 'creature_social_group', 'Sith Shadows'
    UNION ALL SELECT 25056, 'creature_group_assist', '1'
    UNION ALL SELECT 25056, 'Pack', '1'
    UNION ALL SELECT 25056, 'creature_weapon', 'object/weapon/ranged/carbine/shared_carbine_dh17.iff'
    UNION ALL SELECT 25056, 'creature_humanoid', '1'
    UNION ALL SELECT 25056, 'killer', '1'
    UNION ALL SELECT 25056, 'creature_damage_max_range', '50'
    UNION ALL SELECT 25056, 'cat_armor_effectiveness.armor_eff_elemental_acid', '60'
    UNION ALL SELECT 25056, 'cat_armor_effectiveness.armor_eff_blast', '60'
    UNION ALL SELECT 25056, 'cat_armor_effectiveness.armor_eff_elemental_cold', '60'
    UNION ALL SELECT 25056, 'cat_armor_effectiveness.armor_eff_elemental_electrical', '60'
    UNION ALL SELECT 25056, 'cat_armor_effectiveness.armor_eff_energy', '60'
    UNION ALL SELECT 25056, 'cat_armor_effectiveness.armor_eff_elemental_heat', '60'
    UNION ALL SELECT 25056, 'cat_armor_effectiveness.armor_eff_kinetic', '60'
    UNION ALL SELECT 25056, 'cat_armor_effectiveness.armor_eff_stun', '60'
    UNION ALL SELECT 25057, 'creature_health', '13000'
    UNION ALL SELECT 25057, 'creature_action', '13000'
    UNION ALL SELECT 25057, 'creature_mind', '13000'
    UNION ALL SELECT 25057, 'creature_constitution', '13000'
    UNION ALL SELECT 25057, 'creature_focus', '13000'
    UNION ALL SELECT 25057, 'creature_quickness', '13000'
    UNION ALL SELECT 25057, 'creature_stamina', '13000'
    UNION ALL SELECT 25057, 'creature_strength', '13000'
    UNION ALL SELECT 25057, 'creature_willpower', '13000'
    UNION ALL SELECT 25057, 'creature_ham_min', '12000'
    UNION ALL SELECT 25057, 'creature_ham_max', '14000'
    UNION ALL SELECT 25057, 'creature_is_roaming', '0'
    UNION ALL SELECT 25057, 'creature_is_aggressive', '1'
    UNION ALL SELECT 25057, 'creature_damage_min', '450'
    UNION ALL SELECT 25057, 'creature_damage_max', '600'
    UNION ALL SELECT 25057, 'creature_tohit', '55'
    UNION ALL SELECT 25057, 'creature_xp', '11500'
    UNION ALL SELECT 25057, 'creature_social_group', 'Sith Shadows'
    UNION ALL SELECT 25057, 'creature_group_assist', '1'
    UNION ALL SELECT 25057, 'Pack', '1'
    UNION ALL SELECT 25057, 'creature_weapon', 'object/weapon/ranged/carbine/shared_carbine_dh17.iff'
    UNION ALL SELECT 25057, 'creature_humanoid', '1'
    UNION ALL SELECT 25057, 'killer', '1'
    UNION ALL SELECT 25057, 'creature_damage_max_range', '50'
    UNION ALL SELECT 25057, 'cat_armor_effectiveness.armor_eff_elemental_acid', '60'
    UNION ALL SELECT 25057, 'cat_armor_effectiveness.armor_eff_blast', '60'
    UNION ALL SELECT 25057, 'cat_armor_effectiveness.armor_eff_elemental_cold', '60'
    UNION ALL SELECT 25057, 'cat_armor_effectiveness.armor_eff_elemental_electrical', '60'
    UNION ALL SELECT 25057, 'cat_armor_effectiveness.armor_eff_energy', '60'
    UNION ALL SELECT 25057, 'cat_armor_effectiveness.armor_eff_elemental_heat', '60'
    UNION ALL SELECT 25057, 'cat_armor_effectiveness.armor_eff_kinetic', '60'
    UNION ALL SELECT 25057, 'cat_armor_effectiveness.armor_eff_stun', '60'
    UNION ALL SELECT 25058, 'creature_health', '13000'
    UNION ALL SELECT 25058, 'creature_action', '13000'
    UNION ALL SELECT 25058, 'creature_mind', '13000'
    UNION ALL SELECT 25058, 'creature_constitution', '13000'
    UNION ALL SELECT 25058, 'creature_focus', '13000'
    UNION ALL SELECT 25058, 'creature_quickness', '13000'
    UNION ALL SELECT 25058, 'creature_stamina', '13000'
    UNION ALL SELECT 25058, 'creature_strength', '13000'
    UNION ALL SELECT 25058, 'creature_willpower', '13000'
    UNION ALL SELECT 25058, 'creature_ham_min', '12000'
    UNION ALL SELECT 25058, 'creature_ham_max', '14000'
    UNION ALL SELECT 25058, 'creature_is_roaming', '0'
    UNION ALL SELECT 25058, 'creature_is_aggressive', '1'
    UNION ALL SELECT 25058, 'creature_damage_min', '450'
    UNION ALL SELECT 25058, 'creature_damage_max', '600'
    UNION ALL SELECT 25058, 'creature_tohit', '55'
    UNION ALL SELECT 25058, 'creature_xp', '11500'
    UNION ALL SELECT 25058, 'creature_social_group', 'Sith Shadows'
    UNION ALL SELECT 25058, 'creature_group_assist', '1'
    UNION ALL SELECT 25058, 'Pack', '1'
    UNION ALL SELECT 25058, 'creature_weapon', 'object/weapon/ranged/carbine/shared_carbine_dh17.iff'
    UNION ALL SELECT 25058, 'creature_humanoid', '1'
    UNION ALL SELECT 25058, 'killer', '1'
    UNION ALL SELECT 25058, 'creature_damage_max_range', '50'
    UNION ALL SELECT 25058, 'cat_armor_effectiveness.armor_eff_elemental_acid', '60'
    UNION ALL SELECT 25058, 'cat_armor_effectiveness.armor_eff_blast', '60'
    UNION ALL SELECT 25058, 'cat_armor_effectiveness.armor_eff_elemental_cold', '60'
    UNION ALL SELECT 25058, 'cat_armor_effectiveness.armor_eff_elemental_electrical', '60'
    UNION ALL SELECT 25058, 'cat_armor_effectiveness.armor_eff_energy', '60'
    UNION ALL SELECT 25058, 'cat_armor_effectiveness.armor_eff_elemental_heat', '60'
    UNION ALL SELECT 25058, 'cat_armor_effectiveness.armor_eff_kinetic', '60'
    UNION ALL SELECT 25058, 'cat_armor_effectiveness.armor_eff_stun', '60'
    UNION ALL SELECT 25059, 'creature_health', '13000'
    UNION ALL SELECT 25059, 'creature_action', '13000'
    UNION ALL SELECT 25059, 'creature_mind', '13000'
    UNION ALL SELECT 25059, 'creature_constitution', '13000'
    UNION ALL SELECT 25059, 'creature_focus', '13000'
    UNION ALL SELECT 25059, 'creature_quickness', '13000'
    UNION ALL SELECT 25059, 'creature_stamina', '13000'
    UNION ALL SELECT 25059, 'creature_strength', '13000'
    UNION ALL SELECT 25059, 'creature_willpower', '13000'
    UNION ALL SELECT 25059, 'creature_ham_min', '12000'
    UNION ALL SELECT 25059, 'creature_ham_max', '14000'
    UNION ALL SELECT 25059, 'creature_is_roaming', '0'
    UNION ALL SELECT 25059, 'creature_is_aggressive', '1'
    UNION ALL SELECT 25059, 'creature_damage_min', '450'
    UNION ALL SELECT 25059, 'creature_damage_max', '600'
    UNION ALL SELECT 25059, 'creature_tohit', '55'
    UNION ALL SELECT 25059, 'creature_xp', '11500'
    UNION ALL SELECT 25059, 'creature_social_group', 'Sith Shadows'
    UNION ALL SELECT 25059, 'creature_group_assist', '1'
    UNION ALL SELECT 25059, 'Pack', '1'
    UNION ALL SELECT 25059, 'creature_weapon', 'object/weapon/ranged/carbine/shared_carbine_dh17.iff'
    UNION ALL SELECT 25059, 'creature_humanoid', '1'
    UNION ALL SELECT 25059, 'killer', '1'
    UNION ALL SELECT 25059, 'creature_damage_max_range', '50'
    UNION ALL SELECT 25059, 'cat_armor_effectiveness.armor_eff_elemental_acid', '60'
    UNION ALL SELECT 25059, 'cat_armor_effectiveness.armor_eff_blast', '60'
    UNION ALL SELECT 25059, 'cat_armor_effectiveness.armor_eff_elemental_cold', '60'
    UNION ALL SELECT 25059, 'cat_armor_effectiveness.armor_eff_elemental_electrical', '60'
    UNION ALL SELECT 25059, 'cat_armor_effectiveness.armor_eff_energy', '60'
    UNION ALL SELECT 25059, 'cat_armor_effectiveness.armor_eff_elemental_heat', '60'
    UNION ALL SELECT 25059, 'cat_armor_effectiveness.armor_eff_kinetic', '60'
    UNION ALL SELECT 25059, 'cat_armor_effectiveness.armor_eff_stun', '60'
    UNION ALL SELECT 25060, 'creature_health', '15000'
    UNION ALL SELECT 25060, 'creature_action', '15000'
    UNION ALL SELECT 25060, 'creature_mind', '15000'
    UNION ALL SELECT 25060, 'creature_constitution', '15000'
    UNION ALL SELECT 25060, 'creature_focus', '15000'
    UNION ALL SELECT 25060, 'creature_quickness', '15000'
    UNION ALL SELECT 25060, 'creature_stamina', '15000'
    UNION ALL SELECT 25060, 'creature_strength', '15000'
    UNION ALL SELECT 25060, 'creature_willpower', '15000'
    UNION ALL SELECT 25060, 'creature_ham_min', '14000'
    UNION ALL SELECT 25060, 'creature_ham_max', '16000'
    UNION ALL SELECT 25060, 'creature_is_roaming', '0'
    UNION ALL SELECT 25060, 'creature_is_aggressive', '1'
    UNION ALL SELECT 25060, 'creature_damage_min', '580'
    UNION ALL SELECT 25060, 'creature_damage_max', '800'
    UNION ALL SELECT 25060, 'creature_tohit', '64'
    UNION ALL SELECT 25060, 'creature_xp', '14300'
    UNION ALL SELECT 25060, 'creature_social_group', 'Sith Shadows'
    UNION ALL SELECT 25060, 'creature_group_assist', '1'
    UNION ALL SELECT 25060, 'Pack', '1'
    UNION ALL SELECT 25060, 'creature_weapon', 'object/weapon/ranged/carbine/shared_carbine_dh17.iff'
    UNION ALL SELECT 25060, 'creature_humanoid', '1'
    UNION ALL SELECT 25060, 'killer', '1'
    UNION ALL SELECT 25060, 'creature_damage_max_range', '50'
    UNION ALL SELECT 25060, 'cat_armor_effectiveness.armor_eff_elemental_acid', '60'
    UNION ALL SELECT 25060, 'cat_armor_effectiveness.armor_eff_blast', '60'
    UNION ALL SELECT 25060, 'cat_armor_effectiveness.armor_eff_elemental_cold', '60'
    UNION ALL SELECT 25060, 'cat_armor_effectiveness.armor_eff_elemental_electrical', '60'
    UNION ALL SELECT 25060, 'cat_armor_effectiveness.armor_eff_energy', '60'
    UNION ALL SELECT 25060, 'cat_armor_effectiveness.armor_eff_elemental_heat', '60'
    UNION ALL SELECT 25060, 'cat_armor_effectiveness.armor_eff_kinetic', '60'
    UNION ALL SELECT 25060, 'cat_armor_effectiveness.armor_eff_stun', '60'
    UNION ALL SELECT 25061, 'creature_health', '15000'
    UNION ALL SELECT 25061, 'creature_action', '15000'
    UNION ALL SELECT 25061, 'creature_mind', '15000'
    UNION ALL SELECT 25061, 'creature_constitution', '15000'
    UNION ALL SELECT 25061, 'creature_focus', '15000'
    UNION ALL SELECT 25061, 'creature_quickness', '15000'
    UNION ALL SELECT 25061, 'creature_stamina', '15000'
    UNION ALL SELECT 25061, 'creature_strength', '15000'
    UNION ALL SELECT 25061, 'creature_willpower', '15000'
    UNION ALL SELECT 25061, 'creature_ham_min', '14000'
    UNION ALL SELECT 25061, 'creature_ham_max', '16000'
    UNION ALL SELECT 25061, 'creature_is_roaming', '0'
    UNION ALL SELECT 25061, 'creature_is_aggressive', '1'
    UNION ALL SELECT 25061, 'creature_damage_min', '580'
    UNION ALL SELECT 25061, 'creature_damage_max', '800'
    UNION ALL SELECT 25061, 'creature_tohit', '64'
    UNION ALL SELECT 25061, 'creature_xp', '14300'
    UNION ALL SELECT 25061, 'creature_social_group', 'Sith Shadows'
    UNION ALL SELECT 25061, 'creature_group_assist', '1'
    UNION ALL SELECT 25061, 'Pack', '1'
    UNION ALL SELECT 25061, 'creature_weapon', 'object/weapon/ranged/carbine/shared_carbine_dh17.iff'
    UNION ALL SELECT 25061, 'creature_humanoid', '1'
    UNION ALL SELECT 25061, 'killer', '1'
    UNION ALL SELECT 25061, 'creature_damage_max_range', '50'
    UNION ALL SELECT 25061, 'cat_armor_effectiveness.armor_eff_elemental_acid', '60'
    UNION ALL SELECT 25061, 'cat_armor_effectiveness.armor_eff_blast', '60'
    UNION ALL SELECT 25061, 'cat_armor_effectiveness.armor_eff_elemental_cold', '60'
    UNION ALL SELECT 25061, 'cat_armor_effectiveness.armor_eff_elemental_electrical', '60'
    UNION ALL SELECT 25061, 'cat_armor_effectiveness.armor_eff_energy', '60'
    UNION ALL SELECT 25061, 'cat_armor_effectiveness.armor_eff_elemental_heat', '60'
    UNION ALL SELECT 25061, 'cat_armor_effectiveness.armor_eff_kinetic', '60'
    UNION ALL SELECT 25061, 'cat_armor_effectiveness.armor_eff_stun', '60'
    UNION ALL SELECT 25062, 'creature_health', '15000'
    UNION ALL SELECT 25062, 'creature_action', '15000'
    UNION ALL SELECT 25062, 'creature_mind', '15000'
    UNION ALL SELECT 25062, 'creature_constitution', '15000'
    UNION ALL SELECT 25062, 'creature_focus', '15000'
    UNION ALL SELECT 25062, 'creature_quickness', '15000'
    UNION ALL SELECT 25062, 'creature_stamina', '15000'
    UNION ALL SELECT 25062, 'creature_strength', '15000'
    UNION ALL SELECT 25062, 'creature_willpower', '15000'
    UNION ALL SELECT 25062, 'creature_ham_min', '14000'
    UNION ALL SELECT 25062, 'creature_ham_max', '16000'
    UNION ALL SELECT 25062, 'creature_is_roaming', '0'
    UNION ALL SELECT 25062, 'creature_is_aggressive', '1'
    UNION ALL SELECT 25062, 'creature_damage_min', '580'
    UNION ALL SELECT 25062, 'creature_damage_max', '800'
    UNION ALL SELECT 25062, 'creature_tohit', '64'
    UNION ALL SELECT 25062, 'creature_xp', '14300'
    UNION ALL SELECT 25062, 'creature_social_group', 'Sith Shadows'
    UNION ALL SELECT 25062, 'creature_group_assist', '1'
    UNION ALL SELECT 25062, 'Pack', '1'
    UNION ALL SELECT 25062, 'creature_weapon', 'object/weapon/ranged/carbine/shared_carbine_dh17.iff'
    UNION ALL SELECT 25062, 'creature_humanoid', '1'
    UNION ALL SELECT 25062, 'killer', '1'
    UNION ALL SELECT 25062, 'creature_damage_max_range', '50'
    UNION ALL SELECT 25062, 'cat_armor_effectiveness.armor_eff_elemental_acid', '60'
    UNION ALL SELECT 25062, 'cat_armor_effectiveness.armor_eff_blast', '60'
    UNION ALL SELECT 25062, 'cat_armor_effectiveness.armor_eff_elemental_cold', '60'
    UNION ALL SELECT 25062, 'cat_armor_effectiveness.armor_eff_elemental_electrical', '60'
    UNION ALL SELECT 25062, 'cat_armor_effectiveness.armor_eff_energy', '60'
    UNION ALL SELECT 25062, 'cat_armor_effectiveness.armor_eff_elemental_heat', '60'
    UNION ALL SELECT 25062, 'cat_armor_effectiveness.armor_eff_kinetic', '60'
    UNION ALL SELECT 25062, 'cat_armor_effectiveness.armor_eff_stun', '60'
    UNION ALL SELECT 25063, 'creature_health', '15000'
    UNION ALL SELECT 25063, 'creature_action', '15000'
    UNION ALL SELECT 25063, 'creature_mind', '15000'
    UNION ALL SELECT 25063, 'creature_constitution', '15000'
    UNION ALL SELECT 25063, 'creature_focus', '15000'
    UNION ALL SELECT 25063, 'creature_quickness', '15000'
    UNION ALL SELECT 25063, 'creature_stamina', '15000'
    UNION ALL SELECT 25063, 'creature_strength', '15000'
    UNION ALL SELECT 25063, 'creature_willpower', '15000'
    UNION ALL SELECT 25063, 'creature_ham_min', '14000'
    UNION ALL SELECT 25063, 'creature_ham_max', '16000'
    UNION ALL SELECT 25063, 'creature_is_roaming', '0'
    UNION ALL SELECT 25063, 'creature_is_aggressive', '1'
    UNION ALL SELECT 25063, 'creature_damage_min', '580'
    UNION ALL SELECT 25063, 'creature_damage_max', '800'
    UNION ALL SELECT 25063, 'creature_tohit', '64'
    UNION ALL SELECT 25063, 'creature_xp', '14300'
    UNION ALL SELECT 25063, 'creature_social_group', 'Sith Shadows'
    UNION ALL SELECT 25063, 'creature_group_assist', '1'
    UNION ALL SELECT 25063, 'Pack', '1'
    UNION ALL SELECT 25063, 'creature_weapon', 'object/weapon/ranged/carbine/shared_carbine_dh17.iff'
    UNION ALL SELECT 25063, 'creature_humanoid', '1'
    UNION ALL SELECT 25063, 'killer', '1'
    UNION ALL SELECT 25063, 'creature_damage_max_range', '50'
    UNION ALL SELECT 25063, 'cat_armor_effectiveness.armor_eff_elemental_acid', '60'
    UNION ALL SELECT 25063, 'cat_armor_effectiveness.armor_eff_blast', '60'
    UNION ALL SELECT 25063, 'cat_armor_effectiveness.armor_eff_elemental_cold', '60'
    UNION ALL SELECT 25063, 'cat_armor_effectiveness.armor_eff_elemental_electrical', '60'
    UNION ALL SELECT 25063, 'cat_armor_effectiveness.armor_eff_energy', '60'
    UNION ALL SELECT 25063, 'cat_armor_effectiveness.armor_eff_elemental_heat', '60'
    UNION ALL SELECT 25063, 'cat_armor_effectiveness.armor_eff_kinetic', '60'
    UNION ALL SELECT 25063, 'cat_armor_effectiveness.armor_eff_stun', '60'
    UNION ALL SELECT 25064, 'creature_health', '50000'
    UNION ALL SELECT 25064, 'creature_action', '50000'
    UNION ALL SELECT 25064, 'creature_mind', '50000'
    UNION ALL SELECT 25064, 'creature_constitution', '50000'
    UNION ALL SELECT 25064, 'creature_focus', '50000'
    UNION ALL SELECT 25064, 'creature_quickness', '50000'
    UNION ALL SELECT 25064, 'creature_stamina', '50000'
    UNION ALL SELECT 25064, 'creature_strength', '50000'
    UNION ALL SELECT 25064, 'creature_willpower', '50000'
    UNION ALL SELECT 25064, 'creature_ham_min', '47000'
    UNION ALL SELECT 25064, 'creature_ham_max', '53000'
    UNION ALL SELECT 25064, 'creature_is_roaming', '0'
    UNION ALL SELECT 25064, 'creature_is_aggressive', '1'
    UNION ALL SELECT 25064, 'creature_damage_min', '750'
    UNION ALL SELECT 25064, 'creature_damage_max', '1150'
    UNION ALL SELECT 25064, 'creature_tohit', '75'
    UNION ALL SELECT 25064, 'creature_xp', '24000'
    UNION ALL SELECT 25064, 'creature_social_group', 'Sith Shadows'
    UNION ALL SELECT 25064, 'creature_group_assist', '1'
    UNION ALL SELECT 25064, 'Pack', '1'
    UNION ALL SELECT 25064, 'creature_weapon', 'object/weapon/ranged/rifle/shared_rifle_t21.iff'
    UNION ALL SELECT 25064, 'creature_humanoid', '1'
    UNION ALL SELECT 25064, 'killer', '1'
    UNION ALL SELECT 25064, 'creature_damage_max_range', '64'
    UNION ALL SELECT 25064, 'cat_armor_effectiveness.armor_eff_elemental_acid', '80'
    UNION ALL SELECT 25064, 'cat_armor_effectiveness.armor_eff_blast', '80'
    UNION ALL SELECT 25064, 'cat_armor_effectiveness.armor_eff_elemental_cold', '80'
    UNION ALL SELECT 25064, 'cat_armor_effectiveness.armor_eff_elemental_electrical', '80'
    UNION ALL SELECT 25064, 'cat_armor_effectiveness.armor_eff_energy', '80'
    UNION ALL SELECT 25064, 'cat_armor_effectiveness.armor_eff_elemental_heat', '80'
    UNION ALL SELECT 25064, 'cat_armor_effectiveness.armor_eff_kinetic', '80'
    UNION ALL SELECT 25064, 'cat_armor_effectiveness.armor_eff_stun', '80'
    UNION ALL SELECT 25065, 'creature_health', '50000'
    UNION ALL SELECT 25065, 'creature_action', '50000'
    UNION ALL SELECT 25065, 'creature_mind', '50000'
    UNION ALL SELECT 25065, 'creature_constitution', '50000'
    UNION ALL SELECT 25065, 'creature_focus', '50000'
    UNION ALL SELECT 25065, 'creature_quickness', '50000'
    UNION ALL SELECT 25065, 'creature_stamina', '50000'
    UNION ALL SELECT 25065, 'creature_strength', '50000'
    UNION ALL SELECT 25065, 'creature_willpower', '50000'
    UNION ALL SELECT 25065, 'creature_ham_min', '47000'
    UNION ALL SELECT 25065, 'creature_ham_max', '53000'
    UNION ALL SELECT 25065, 'creature_is_roaming', '0'
    UNION ALL SELECT 25065, 'creature_is_aggressive', '1'
    UNION ALL SELECT 25065, 'creature_damage_min', '750'
    UNION ALL SELECT 25065, 'creature_damage_max', '1150'
    UNION ALL SELECT 25065, 'creature_tohit', '75'
    UNION ALL SELECT 25065, 'creature_xp', '24000'
    UNION ALL SELECT 25065, 'creature_social_group', 'Sith Shadows'
    UNION ALL SELECT 25065, 'creature_group_assist', '1'
    UNION ALL SELECT 25065, 'Pack', '1'
    UNION ALL SELECT 25065, 'creature_weapon', 'object/weapon/ranged/rifle/shared_rifle_t21.iff'
    UNION ALL SELECT 25065, 'creature_humanoid', '1'
    UNION ALL SELECT 25065, 'killer', '1'
    UNION ALL SELECT 25065, 'creature_damage_max_range', '64'
    UNION ALL SELECT 25065, 'cat_armor_effectiveness.armor_eff_elemental_acid', '80'
    UNION ALL SELECT 25065, 'cat_armor_effectiveness.armor_eff_blast', '80'
    UNION ALL SELECT 25065, 'cat_armor_effectiveness.armor_eff_elemental_cold', '80'
    UNION ALL SELECT 25065, 'cat_armor_effectiveness.armor_eff_elemental_electrical', '80'
    UNION ALL SELECT 25065, 'cat_armor_effectiveness.armor_eff_energy', '80'
    UNION ALL SELECT 25065, 'cat_armor_effectiveness.armor_eff_elemental_heat', '80'
    UNION ALL SELECT 25065, 'cat_armor_effectiveness.armor_eff_kinetic', '80'
    UNION ALL SELECT 25065, 'cat_armor_effectiveness.armor_eff_stun', '80'
    UNION ALL SELECT 25066, 'creature_health', '50000'
    UNION ALL SELECT 25066, 'creature_action', '50000'
    UNION ALL SELECT 25066, 'creature_mind', '50000'
    UNION ALL SELECT 25066, 'creature_constitution', '50000'
    UNION ALL SELECT 25066, 'creature_focus', '50000'
    UNION ALL SELECT 25066, 'creature_quickness', '50000'
    UNION ALL SELECT 25066, 'creature_stamina', '50000'
    UNION ALL SELECT 25066, 'creature_strength', '50000'
    UNION ALL SELECT 25066, 'creature_willpower', '50000'
    UNION ALL SELECT 25066, 'creature_ham_min', '47000'
    UNION ALL SELECT 25066, 'creature_ham_max', '53000'
    UNION ALL SELECT 25066, 'creature_is_roaming', '0'
    UNION ALL SELECT 25066, 'creature_is_aggressive', '1'
    UNION ALL SELECT 25066, 'creature_damage_min', '750'
    UNION ALL SELECT 25066, 'creature_damage_max', '1150'
    UNION ALL SELECT 25066, 'creature_tohit', '75'
    UNION ALL SELECT 25066, 'creature_xp', '24000'
    UNION ALL SELECT 25066, 'creature_social_group', 'Sith Shadows'
    UNION ALL SELECT 25066, 'creature_group_assist', '1'
    UNION ALL SELECT 25066, 'Pack', '1'
    UNION ALL SELECT 25066, 'creature_weapon', 'object/weapon/ranged/rifle/shared_rifle_t21.iff'
    UNION ALL SELECT 25066, 'creature_humanoid', '1'
    UNION ALL SELECT 25066, 'killer', '1'
    UNION ALL SELECT 25066, 'creature_damage_max_range', '64'
    UNION ALL SELECT 25066, 'cat_armor_effectiveness.armor_eff_elemental_acid', '80'
    UNION ALL SELECT 25066, 'cat_armor_effectiveness.armor_eff_blast', '80'
    UNION ALL SELECT 25066, 'cat_armor_effectiveness.armor_eff_elemental_cold', '80'
    UNION ALL SELECT 25066, 'cat_armor_effectiveness.armor_eff_elemental_electrical', '80'
    UNION ALL SELECT 25066, 'cat_armor_effectiveness.armor_eff_energy', '80'
    UNION ALL SELECT 25066, 'cat_armor_effectiveness.armor_eff_elemental_heat', '80'
    UNION ALL SELECT 25066, 'cat_armor_effectiveness.armor_eff_kinetic', '80'
    UNION ALL SELECT 25066, 'cat_armor_effectiveness.armor_eff_stun', '80'
    UNION ALL SELECT 25067, 'creature_health', '50000'
    UNION ALL SELECT 25067, 'creature_action', '50000'
    UNION ALL SELECT 25067, 'creature_mind', '50000'
    UNION ALL SELECT 25067, 'creature_constitution', '50000'
    UNION ALL SELECT 25067, 'creature_focus', '50000'
    UNION ALL SELECT 25067, 'creature_quickness', '50000'
    UNION ALL SELECT 25067, 'creature_stamina', '50000'
    UNION ALL SELECT 25067, 'creature_strength', '50000'
    UNION ALL SELECT 25067, 'creature_willpower', '50000'
    UNION ALL SELECT 25067, 'creature_ham_min', '47000'
    UNION ALL SELECT 25067, 'creature_ham_max', '53000'
    UNION ALL SELECT 25067, 'creature_is_roaming', '0'
    UNION ALL SELECT 25067, 'creature_is_aggressive', '1'
    UNION ALL SELECT 25067, 'creature_damage_min', '750'
    UNION ALL SELECT 25067, 'creature_damage_max', '1150'
    UNION ALL SELECT 25067, 'creature_tohit', '75'
    UNION ALL SELECT 25067, 'creature_xp', '24000'
    UNION ALL SELECT 25067, 'creature_social_group', 'Sith Shadows'
    UNION ALL SELECT 25067, 'creature_group_assist', '1'
    UNION ALL SELECT 25067, 'Pack', '1'
    UNION ALL SELECT 25067, 'creature_weapon', 'object/weapon/ranged/rifle/shared_rifle_t21.iff'
    UNION ALL SELECT 25067, 'creature_humanoid', '1'
    UNION ALL SELECT 25067, 'killer', '1'
    UNION ALL SELECT 25067, 'creature_damage_max_range', '64'
    UNION ALL SELECT 25067, 'cat_armor_effectiveness.armor_eff_elemental_acid', '80'
    UNION ALL SELECT 25067, 'cat_armor_effectiveness.armor_eff_blast', '80'
    UNION ALL SELECT 25067, 'cat_armor_effectiveness.armor_eff_elemental_cold', '80'
    UNION ALL SELECT 25067, 'cat_armor_effectiveness.armor_eff_elemental_electrical', '80'
    UNION ALL SELECT 25067, 'cat_armor_effectiveness.armor_eff_energy', '80'
    UNION ALL SELECT 25067, 'cat_armor_effectiveness.armor_eff_elemental_heat', '80'
    UNION ALL SELECT 25067, 'cat_armor_effectiveness.armor_eff_kinetic', '80'
    UNION ALL SELECT 25067, 'cat_armor_effectiveness.armor_eff_stun', '80'
    UNION ALL SELECT 25068, 'creature_health', '14000'
    UNION ALL SELECT 25068, 'creature_action', '14000'
    UNION ALL SELECT 25068, 'creature_mind', '14000'
    UNION ALL SELECT 25068, 'creature_constitution', '14000'
    UNION ALL SELECT 25068, 'creature_focus', '14000'
    UNION ALL SELECT 25068, 'creature_quickness', '14000'
    UNION ALL SELECT 25068, 'creature_stamina', '14000'
    UNION ALL SELECT 25068, 'creature_strength', '14000'
    UNION ALL SELECT 25068, 'creature_willpower', '14000'
    UNION ALL SELECT 25068, 'creature_ham_min', '13000'
    UNION ALL SELECT 25068, 'creature_ham_max', '15000'
    UNION ALL SELECT 25068, 'creature_is_roaming', '0'
    UNION ALL SELECT 25068, 'creature_is_aggressive', '1'
    UNION ALL SELECT 25068, 'creature_damage_min', '550'
    UNION ALL SELECT 25068, 'creature_damage_max', '760'
    UNION ALL SELECT 25068, 'creature_tohit', '62'
    UNION ALL SELECT 25068, 'creature_xp', '13000'
    UNION ALL SELECT 25068, 'creature_social_group', 'Sith Shadows'
    UNION ALL SELECT 25068, 'creature_group_assist', '1'
    UNION ALL SELECT 25068, 'Pack', '1'
    UNION ALL SELECT 25068, 'creature_weapon', 'object/weapon/ranged/carbine/shared_carbine_dh17.iff'
    UNION ALL SELECT 25068, 'creature_humanoid', '1'
    UNION ALL SELECT 25068, 'killer', '1'
    UNION ALL SELECT 25068, 'creature_damage_max_range', '50'
    UNION ALL SELECT 25068, 'cat_armor_effectiveness.armor_eff_elemental_acid', '60'
    UNION ALL SELECT 25068, 'cat_armor_effectiveness.armor_eff_blast', '60'
    UNION ALL SELECT 25068, 'cat_armor_effectiveness.armor_eff_elemental_cold', '60'
    UNION ALL SELECT 25068, 'cat_armor_effectiveness.armor_eff_elemental_electrical', '60'
    UNION ALL SELECT 25068, 'cat_armor_effectiveness.armor_eff_energy', '60'
    UNION ALL SELECT 25068, 'cat_armor_effectiveness.armor_eff_elemental_heat', '60'
    UNION ALL SELECT 25068, 'cat_armor_effectiveness.armor_eff_kinetic', '60'
    UNION ALL SELECT 25068, 'cat_armor_effectiveness.armor_eff_stun', '60'
    UNION ALL SELECT 25069, 'creature_health', '14000'
    UNION ALL SELECT 25069, 'creature_action', '14000'
    UNION ALL SELECT 25069, 'creature_mind', '14000'
    UNION ALL SELECT 25069, 'creature_constitution', '14000'
    UNION ALL SELECT 25069, 'creature_focus', '14000'
    UNION ALL SELECT 25069, 'creature_quickness', '14000'
    UNION ALL SELECT 25069, 'creature_stamina', '14000'
    UNION ALL SELECT 25069, 'creature_strength', '14000'
    UNION ALL SELECT 25069, 'creature_willpower', '14000'
    UNION ALL SELECT 25069, 'creature_ham_min', '13000'
    UNION ALL SELECT 25069, 'creature_ham_max', '15000'
    UNION ALL SELECT 25069, 'creature_is_roaming', '0'
    UNION ALL SELECT 25069, 'creature_is_aggressive', '1'
    UNION ALL SELECT 25069, 'creature_damage_min', '550'
    UNION ALL SELECT 25069, 'creature_damage_max', '760'
    UNION ALL SELECT 25069, 'creature_tohit', '62'
    UNION ALL SELECT 25069, 'creature_xp', '13000'
    UNION ALL SELECT 25069, 'creature_social_group', 'Sith Shadows'
    UNION ALL SELECT 25069, 'creature_group_assist', '1'
    UNION ALL SELECT 25069, 'Pack', '1'
    UNION ALL SELECT 25069, 'creature_weapon', 'object/weapon/ranged/carbine/shared_carbine_dh17.iff'
    UNION ALL SELECT 25069, 'creature_humanoid', '1'
    UNION ALL SELECT 25069, 'killer', '1'
    UNION ALL SELECT 25069, 'creature_damage_max_range', '50'
    UNION ALL SELECT 25069, 'cat_armor_effectiveness.armor_eff_elemental_acid', '60'
    UNION ALL SELECT 25069, 'cat_armor_effectiveness.armor_eff_blast', '60'
    UNION ALL SELECT 25069, 'cat_armor_effectiveness.armor_eff_elemental_cold', '60'
    UNION ALL SELECT 25069, 'cat_armor_effectiveness.armor_eff_elemental_electrical', '60'
    UNION ALL SELECT 25069, 'cat_armor_effectiveness.armor_eff_energy', '60'
    UNION ALL SELECT 25069, 'cat_armor_effectiveness.armor_eff_elemental_heat', '60'
    UNION ALL SELECT 25069, 'cat_armor_effectiveness.armor_eff_kinetic', '60'
    UNION ALL SELECT 25069, 'cat_armor_effectiveness.armor_eff_stun', '60'
    UNION ALL SELECT 25070, 'creature_health', '13000'
    UNION ALL SELECT 25070, 'creature_action', '13000'
    UNION ALL SELECT 25070, 'creature_mind', '13000'
    UNION ALL SELECT 25070, 'creature_constitution', '13000'
    UNION ALL SELECT 25070, 'creature_focus', '13000'
    UNION ALL SELECT 25070, 'creature_quickness', '13000'
    UNION ALL SELECT 25070, 'creature_stamina', '13000'
    UNION ALL SELECT 25070, 'creature_strength', '13000'
    UNION ALL SELECT 25070, 'creature_willpower', '13000'
    UNION ALL SELECT 25070, 'creature_ham_min', '12000'
    UNION ALL SELECT 25070, 'creature_ham_max', '14000'
    UNION ALL SELECT 25070, 'creature_is_roaming', '0'
    UNION ALL SELECT 25070, 'creature_is_aggressive', '0'
    UNION ALL SELECT 25070, 'creature_damage_min', '450'
    UNION ALL SELECT 25070, 'creature_damage_max', '600'
    UNION ALL SELECT 25070, 'creature_tohit', '55'
    UNION ALL SELECT 25070, 'creature_xp', '0'
    UNION ALL SELECT 25070, 'creature_social_group', 'Sith Shadows'
    UNION ALL SELECT 25070, 'creature_group_assist', '1'
    UNION ALL SELECT 25070, 'Pack', '1'
    UNION ALL SELECT 25070, 'creature_weapon', 'object/weapon/ranged/pistol/shared_pistol_dl44.iff'
    UNION ALL SELECT 25070, 'creature_humanoid', '1'
    UNION ALL SELECT 25070, 'killer', '1'
    UNION ALL SELECT 25070, 'creature_damage_max_range', '50'
    UNION ALL SELECT 25071, 'creature_health', '55000'
    UNION ALL SELECT 25071, 'creature_action', '55000'
    UNION ALL SELECT 25071, 'creature_mind', '55000'
    UNION ALL SELECT 25071, 'creature_constitution', '55000'
    UNION ALL SELECT 25071, 'creature_focus', '55000'
    UNION ALL SELECT 25071, 'creature_quickness', '55000'
    UNION ALL SELECT 25071, 'creature_stamina', '55000'
    UNION ALL SELECT 25071, 'creature_strength', '55000'
    UNION ALL SELECT 25071, 'creature_willpower', '55000'
    UNION ALL SELECT 25071, 'creature_ham_min', '52000'
    UNION ALL SELECT 25071, 'creature_ham_max', '58000'
    UNION ALL SELECT 25071, 'creature_is_roaming', '0'
    UNION ALL SELECT 25071, 'creature_is_aggressive', '1'
    UNION ALL SELECT 25071, 'creature_damage_min', '700'
    UNION ALL SELECT 25071, 'creature_damage_max', '1000'
    UNION ALL SELECT 25071, 'creature_tohit', '75'
    UNION ALL SELECT 25071, 'creature_xp', '26000'
    UNION ALL SELECT 25071, 'creature_social_group', 'Sith Shadows'
    UNION ALL SELECT 25071, 'creature_group_assist', '1'
    UNION ALL SELECT 25071, 'Pack', '1'
    UNION ALL SELECT 25071, 'creature_weapon', 'object/weapon/melee/sword/shared_sword_lightsaber_vader.iff'
    UNION ALL SELECT 25071, 'creature_humanoid', '1'
    UNION ALL SELECT 25071, 'killer', '1'
    UNION ALL SELECT 25071, 'creature_damage_max_range', '5'
    UNION ALL SELECT 25071, 'cat_armor_effectiveness.armor_eff_elemental_acid', '80'
    UNION ALL SELECT 25071, 'cat_armor_effectiveness.armor_eff_blast', '80'
    UNION ALL SELECT 25071, 'cat_armor_effectiveness.armor_eff_elemental_cold', '80'
    UNION ALL SELECT 25071, 'cat_armor_effectiveness.armor_eff_elemental_electrical', '80'
    UNION ALL SELECT 25071, 'cat_armor_effectiveness.armor_eff_energy', '80'
    UNION ALL SELECT 25071, 'cat_armor_effectiveness.armor_eff_elemental_heat', '80'
    UNION ALL SELECT 25071, 'cat_armor_effectiveness.armor_eff_kinetic', '80'
    UNION ALL SELECT 25071, 'cat_armor_effectiveness.armor_eff_stun', '80'
    UNION ALL SELECT 25072, 'creature_health', '25000'
    UNION ALL SELECT 25072, 'creature_action', '25000'
    UNION ALL SELECT 25072, 'creature_mind', '25000'
    UNION ALL SELECT 25072, 'creature_constitution', '25000'
    UNION ALL SELECT 25072, 'creature_focus', '25000'
    UNION ALL SELECT 25072, 'creature_quickness', '25000'
    UNION ALL SELECT 25072, 'creature_stamina', '25000'
    UNION ALL SELECT 25072, 'creature_strength', '25000'
    UNION ALL SELECT 25072, 'creature_willpower', '25000'
    UNION ALL SELECT 25072, 'creature_ham_min', '24000'
    UNION ALL SELECT 25072, 'creature_ham_max', '26000'
    UNION ALL SELECT 25072, 'creature_is_roaming', '0'
    UNION ALL SELECT 25072, 'creature_is_aggressive', '1'
    UNION ALL SELECT 25072, 'creature_damage_min', '600'
    UNION ALL SELECT 25072, 'creature_damage_max', '850'
    UNION ALL SELECT 25072, 'creature_tohit', '68'
    UNION ALL SELECT 25072, 'creature_xp', '16000'
    UNION ALL SELECT 25072, 'creature_social_group', 'Sith Shadows'
    UNION ALL SELECT 25072, 'creature_group_assist', '1'
    UNION ALL SELECT 25072, 'Pack', '1'
    UNION ALL SELECT 25072, 'creature_weapon', 'object/weapon/ranged/rifle/shared_rifle_t21.iff'
    UNION ALL SELECT 25072, 'creature_humanoid', '1'
    UNION ALL SELECT 25072, 'killer', '1'
    UNION ALL SELECT 25072, 'creature_damage_max_range', '64'
    UNION ALL SELECT 25072, 'cat_armor_effectiveness.armor_eff_elemental_acid', '80'
    UNION ALL SELECT 25072, 'cat_armor_effectiveness.armor_eff_blast', '80'
    UNION ALL SELECT 25072, 'cat_armor_effectiveness.armor_eff_elemental_cold', '80'
    UNION ALL SELECT 25072, 'cat_armor_effectiveness.armor_eff_elemental_electrical', '80'
    UNION ALL SELECT 25072, 'cat_armor_effectiveness.armor_eff_energy', '80'
    UNION ALL SELECT 25072, 'cat_armor_effectiveness.armor_eff_elemental_heat', '80'
    UNION ALL SELECT 25072, 'cat_armor_effectiveness.armor_eff_kinetic', '80'
    UNION ALL SELECT 25072, 'cat_armor_effectiveness.armor_eff_stun', '80'
    UNION ALL SELECT 25073, 'creature_health', '40000'
    UNION ALL SELECT 25073, 'creature_action', '40000'
    UNION ALL SELECT 25073, 'creature_mind', '40000'
    UNION ALL SELECT 25073, 'creature_constitution', '40000'
    UNION ALL SELECT 25073, 'creature_focus', '40000'
    UNION ALL SELECT 25073, 'creature_quickness', '40000'
    UNION ALL SELECT 25073, 'creature_stamina', '40000'
    UNION ALL SELECT 25073, 'creature_strength', '40000'
    UNION ALL SELECT 25073, 'creature_willpower', '40000'
    UNION ALL SELECT 25073, 'creature_ham_min', '40000'
    UNION ALL SELECT 25073, 'creature_ham_max', '40000'
    UNION ALL SELECT 25073, 'creature_is_roaming', '0'
    UNION ALL SELECT 25073, 'creature_is_aggressive', '0'
    UNION ALL SELECT 25073, 'creature_xp', '0'
    UNION ALL SELECT 25074, 'creature_health', '40000'
    UNION ALL SELECT 25074, 'creature_action', '40000'
    UNION ALL SELECT 25074, 'creature_mind', '40000'
    UNION ALL SELECT 25074, 'creature_constitution', '40000'
    UNION ALL SELECT 25074, 'creature_focus', '40000'
    UNION ALL SELECT 25074, 'creature_quickness', '40000'
    UNION ALL SELECT 25074, 'creature_stamina', '40000'
    UNION ALL SELECT 25074, 'creature_strength', '40000'
    UNION ALL SELECT 25074, 'creature_willpower', '40000'
    UNION ALL SELECT 25074, 'creature_ham_min', '40000'
    UNION ALL SELECT 25074, 'creature_ham_max', '40000'
    UNION ALL SELECT 25074, 'creature_is_roaming', '0'
    UNION ALL SELECT 25074, 'creature_is_aggressive', '0'
    UNION ALL SELECT 25074, 'creature_xp', '0'
  ) v INNER JOIN attributes a ON (a.name = v.name);

INSERT IGNORE INTO attributes (name, internal, attribute_internal_description) VALUES
  ('ready_at', 1, 'A focused crystal: before this time (seconds since 1970) it does nothing'),
  ('camp_letter', 1, 'Which of the Shadows'' camps it belongs to'),
  ('plant_data', 1, 'An Aurilian plant: what it has and what it likes'),
  ('plant_size', 1, 'An Aurilian plant: how far it has grown'),
  ('core_wires', 1, 'A computer core: how it is wired'),
  ('core_answer', 1, 'A computer core: how it should be'),
  ('core_tested', 1, 'A computer core: how often it was tested'),
  ('fs_tracking_device_assembly_bracket_01', 0, 'A loot kit: this part is in'),
  ('fs_tracking_device_assembly_bracket_02', 0, 'A loot kit: this part is in'),
  ('fs_tracking_device_assembly_bracket_03', 0, 'A loot kit: this part is in'),
  ('fs_tracking_device_case_01', 0, 'A loot kit: this part is in'),
  ('fs_tracking_device_case_02', 0, 'A loot kit: this part is in'),
  ('fs_tracking_device_case_03', 0, 'A loot kit: this part is in'),
  ('fs_tracking_device_control_unit', 0, 'A loot kit: this part is in'),
  ('fs_tracking_device_energy_distributor', 0, 'A loot kit: this part is in'),
  ('fs_tracking_device_memory_module', 0, 'A loot kit: this part is in'),
  ('fs_tracking_device_sensor_suite', 0, 'A loot kit: this part is in'),
  ('color', 0, 'The colour of a lightsaber crystal');

-- things
INSERT IGNORE INTO item_types (id, object_string, stf_name, stf_file, stf_detail_name, stf_detail_file, bazaar_category, equipSlots, equipRestrictions, complete, b_isSitable, container) VALUES
  (9301, 'object/tangible/loot/quest/force_sensitive/sharred_force_crystal.iff', 'crystal_name', 'quest/force_sensitive/intro', 'crystal_detail', 'quest/force_sensitive/intro', 8205, '0', 0, 'No', 0, 0),
  (9302, 'object/tangible/loot/quest/force_sensitive/sharred_waypoint_datapad.iff', 'waypoint_datapad_name', 'quest/force_sensitive/intro', 'datapad_detail', 'quest/force_sensitive/intro', 8205, '0', 0, 'No', 0, 0),
  (9303, 'object/tangible/loot/quest/force_sensitive/shared_theater_datapad.iff', 'datapad_name', 'quest/force_sensitive/intro', 'datapad_detail', 'quest/force_sensitive/intro', 8205, '0', 0, 'No', 0, 0),
  (9304, 'object/tangible/jedi/shared_jedi_holocron_light.iff', 'holocron_light', 'item_n', 'holocron_light', 'item_d', 8205, '0', 0, 'No', 0, 0),
  (9305, 'object/tangible/jedi/shared_jedi_holocron_dark.iff', 'holocron_dark', 'item_n', 'holocron_dark', 'item_d', 8205, '0', 0, 'No', 0, 0),
  (9306, 'object/tangible/item/quest/force_sensitive/shared_fs_village_bannerpole_s01.iff', 'fs_village_bannerpole_s01_n', 'quest/force_sensitive/fs_patrol', 'fs_village_bannerpole_s01_d', 'quest/force_sensitive/fs_patrol', 8205, '0', 0, 'No', 0, 0),
  (9307, 'object/tangible/item/quest/force_sensitive/shared_fs_sculpture_1.iff', 'fs_sculpture_1', 'item_n', 'fs_sculpture_1', 'item_d', 8205, '0', 0, 'No', 0, 0),
  (9308, 'object/tangible/item/quest/force_sensitive/shared_fs_sculpture_2.iff', 'fs_sculpture_2', 'item_n', 'fs_sculpture_2', 'item_d', 8205, '0', 0, 'No', 0, 0),
  (9309, 'object/tangible/item/quest/force_sensitive/shared_fs_sculpture_3.iff', 'fs_sculpture_3', 'item_n', 'fs_sculpture_3', 'item_d', 8205, '0', 0, 'No', 0, 0),
  (9310, 'object/tangible/item/quest/force_sensitive/shared_fs_sculpture_4.iff', 'fs_sculpture_4', 'item_n', 'fs_sculpture_4', 'item_d', 8205, '0', 0, 'No', 0, 0),
  (9311, 'object/tangible/wearables/necklace/shared_necklace_ice_pendant.iff', 'necklace_ice_pendant', 'wearables_name', 'necklace_ice_pendant', 'wearables_detail', 16777228, '0', 0, 'No', 0, 0),
  (9312, 'object/tangible/item/quest/force_sensitive/shared_fs_buff_item.iff', 'fs_buff_item', 'item_n', 'fs_buff_item', 'item_d', 8205, '0', 0, 'No', 0, 0),
  (9313, 'object/tangible/item/quest/force_sensitive/shared_fs_buff_item.iff', 'fs_buff_item', 'item_n', 'fs_buff_item', 'item_d', 8205, '0', 0, 'No', 0, 0),
  (9315, 'object/tangible/skill_buff/shared_skill_buff_ranged_defense.iff', 'ranged_defense', 'skill_buff_n', 'ranged_defense', 'skill_buff_d', 8205, '0', 0, 'No', 0, 0),
  (9316, 'object/tangible/item/quest/force_sensitive/shared_bacta_tank.iff', 'bacta_tank_n', 'quest/force_sensitive/fs_medic', 'bacta_tank_d', 'quest/force_sensitive/fs_medic', 8205, '0', 0, 'No', 0, 0),
  (9317, 'object/tangible/item/quest/force_sensitive/shared_fs_mellichae_cyborg_arm.iff', 'fs_mellichae_cyborg_arm', 'item_n', 'fs_mellichae_cyborg_arm', 'item_d', 8205, '0', 0, 'No', 0, 0),
  (9318, 'object/tangible/loot/plant_grow/shared_plant_stage_1.iff', 'plant_stage_1', 'plant_grow', 'plant_stage_1_d', 'plant_grow', 8205, '0', 0, 'No', 0, 0),
  (9319, 'object/tangible/loot/plant_grow/shared_plant_stage_2.iff', 'plant_stage_2', 'plant_grow', 'plant_stage_2_d', 'plant_grow', 8205, '0', 0, 'No', 0, 0),
  (9320, 'object/tangible/loot/plant_grow/shared_plant_stage_3.iff', 'plant_stage_3', 'plant_grow', 'plant_stage_3_d', 'plant_grow', 8205, '0', 0, 'No', 0, 0),
  (9321, 'object/tangible/loot/plant_grow/shared_plant_stage_dead.iff', 'plant_stage_dead', 'plant_grow', 'plant_stage_dead_d', 'plant_grow', 8205, '0', 0, 'No', 0, 0),
  (9322, 'object/tangible/item/plant/shared_force_melon.iff', 'force_melon', 'food_name', 'force_melon', 'food_detail', 8205, '0', 0, 'No', 0, 0),
  (9323, 'object/tangible/powerup/weapon/fs_quest_sad/shared_melee_speed_quest.iff', 'weapon_melee_speed_quest', 'powerup_n', 'weapon_melee_speed_quest', 'powerup_d', 8205, '0', 0, 'No', 0, 0),
  (9324, 'object/tangible/loot/quest/shared_endrine.iff', 'endrine', 'item_n', 'endrine', 'item_d', 8205, '0', 0, 'No', 0, 0),
  (9325, 'object/tangible/loot/quest/shared_rudic.iff', 'rudic', 'item_n', 'rudic', 'item_d', 8205, '0', 0, 'No', 0, 0),
  (9326, 'object/tangible/loot/quest/shared_ardanium_ii.iff', 'ardanium_ii', 'item_n', 'ardanium_ii', 'item_d', 8205, '0', 0, 'No', 0, 0),
  (9327, 'object/tangible/loot/quest/shared_ostrine.iff', 'ostrine', 'item_n', 'ostrine', 'item_d', 8205, '0', 0, 'No', 0, 0),
  (9328, 'object/tangible/loot/quest/shared_wind_crystal.iff', 'wind_crystal', 'item_n', 'wind_crystal', 'item_d', 8205, '0', 0, 'No', 0, 0),
  (9329, 'object/tangible/item/quest/force_sensitive/shared_fs_reflex_supply_crate.iff', 'fs_reflex_supply_crate', 'quest_item_n', 'fs_reflex_supply_crate', 'quest_item_d', 8205, '0', 0, 'No', 0, 0),
  (9330, 'object/tangible/loot/quest/force_sensitive/shared_camp_frequency_datapad.iff', 'frequency_datapad_name', 'fs_quest_village', 'frequency_datapad_detail', 'fs_quest_village', 8205, '0', 0, 'No', 0, 0),
  (9331, 'object/tangible/loot/quest/force_sensitive/shared_camp_waypoint_datapad.iff', 'waypoint_datapad_name', 'fs_quest_village', 'waypoint_datapad_detail', 'fs_quest_village', 8205, '0', 0, 'No', 0, 0),
  (9332, 'object/tangible/loot/quest/force_sensitive/shared_camp_remote.iff', 'remote_name', 'fs_quest_village', 'remote_detail', 'fs_quest_village', 8205, '0', 0, 'No', 0, 0),
  (9333, 'object/tangible/item/quest/force_sensitive/shared_fs_craft_puzzle_config_processor.iff', 'fs_craft_puzzle_config_processor', 'quest_item_n', 'fs_craft_puzzle_config_processor', 'quest_item_d', 8205, '0', 0, 'No', 0, 0),
  (9334, 'object/tangible/item/quest/force_sensitive/shared_fs_craft_puzzle_gyro_receiver.iff', 'fs_craft_puzzle_gyro_receiver', 'quest_item_n', 'fs_craft_puzzle_gyro_receiver', 'quest_item_d', 8205, '0', 0, 'No', 0, 0),
  (9335, 'object/tangible/item/quest/force_sensitive/shared_fs_craft_puzzle_signal_amp.iff', 'fs_craft_puzzle_signal_amp', 'quest_item_n', 'fs_craft_puzzle_signal_amp', 'quest_item_d', 8205, '0', 0, 'No', 0, 0),
  (9336, 'object/tangible/item/quest/force_sensitive/shared_fs_craft_puzzle_solid_state_array.iff', 'fs_craft_puzzle_solid_state_array', 'quest_item_n', 'fs_craft_puzzle_solid_state_array', 'quest_item_d', 8205, '0', 0, 'No', 0, 0),
  (9337, 'object/tangible/loot/collectible/kits/shared_fs_tracking_device_kit.iff', 'fs_tracking_device_kit', 'collectible_loot_items_n', 'fs_tracking_device_kit', 'collectible_loot_items_d', 8205, '0', 0, 'No', 0, 0),
  (9338, 'object/tangible/loot/collectible/collectible_rewards/shared_fs_tracking_device.iff', 'fs_tracking_device', 'collectible_loot_items_n', 'fs_tracking_device', 'collectible_loot_items_d', 8205, '0', 0, 'No', 0, 0),
  (9339, 'object/tangible/item/quest/force_sensitive/shared_fs_crafting4_computer_core.iff', 'fs_crafting4_computer_core', 'quest_item_n', 'fs_crafting4_computer_core', 'quest_item_d', 8205, '0', 0, 'No', 0, 0),
  (9340, 'object/tangible/mission/shared_mission_datadisk.iff', 'data_geiger_counter', 'item_n', 'data_geiger_counter', 'item_d', 8205, '0', 0, 'No', 0, 0),
  (9341, 'object/tangible/item/quest/force_sensitive/shared_fs_craft_puzzle_config_processor.iff', 'fs_craft_puzzle_config_processor', 'quest_item_n', 'fs_craft_puzzle_config_processor', 'quest_item_d', 8205, '0', 0, 'No', 0, 0),
  (9342, 'object/tangible/item/quest/force_sensitive/shared_fs_craft_puzzle_gyro_receiver.iff', 'fs_craft_puzzle_gyro_receiver', 'quest_item_n', 'fs_craft_puzzle_gyro_receiver', 'quest_item_d', 8205, '0', 0, 'No', 0, 0),
  (9343, 'object/tangible/item/quest/force_sensitive/shared_fs_craft_puzzle_signal_amp.iff', 'fs_craft_puzzle_signal_amp', 'quest_item_n', 'fs_craft_puzzle_signal_amp', 'quest_item_d', 8205, '0', 0, 'No', 0, 0),
  (9344, 'object/tangible/item/quest/force_sensitive/shared_fs_craft_puzzle_solid_state_array.iff', 'fs_craft_puzzle_solid_state_array', 'quest_item_n', 'fs_craft_puzzle_solid_state_array', 'quest_item_d', 8205, '0', 0, 'No', 0, 0),
  (9345, 'object/tangible/item/quest/force_sensitive/shared_fs_medic_puzzle_heal_pack.iff', 'fs_medic_puzzle_heal_pack', 'medicine_name', 'fs_medic_puzzle_heal_pack', 'medicine_detail', 8205, '0', 0, 'No', 0, 0),
  (9346, 'object/tangible/component/structure/shared_refined_endrine.iff', 'refined_endrine', 'community_crafting_n', 'refined_endrine', 'community_crafting_d', 8205, '0', 0, 'No', 0, 0),
  (9347, 'object/tangible/component/structure/shared_refined_rudic.iff', 'refined_rudic', 'community_crafting_n', 'refined_rudic', 'community_crafting_d', 8205, '0', 0, 'No', 0, 0),
  (9348, 'object/tangible/component/structure/shared_refined_ardanium_ii.iff', 'refined_ardanium_ii', 'community_crafting_n', 'refined_ardanium_ii', 'community_crafting_d', 8205, '0', 0, 'No', 0, 0),
  (9349, 'object/tangible/component/structure/shared_reinforced_wall_module.iff', 'reinforced_wall_module', 'community_crafting_n', 'reinforced_wall_module', 'community_crafting_d', 8205, '0', 0, 'No', 0, 0),
  (9350, 'object/tangible/component/structure/shared_lightweight_turret.iff', 'lightweight_turret', 'community_crafting_n', 'lightweight_turret', 'community_crafting_d', 8205, '0', 0, 'No', 0, 0),
  (9351, 'object/tangible/component/structure/shared_lightweight_turret_hardware.iff', 'lightweight_turret_hardware', 'community_crafting_n', 'lightweight_turret_hardware', 'community_crafting_d', 8205, '0', 0, 'No', 0, 0),
  (9352, 'object/tangible/component/structure/shared_lightweight_turret_electronics.iff', 'lightweight_turret_electronics', 'community_crafting_n', 'lightweight_turret_electronics', 'community_crafting_d', 8205, '0', 0, 'No', 0, 0),
  (9353, 'object/tangible/component/chemistry/shared_endrost.iff', 'endrost', 'community_crafting_n', 'endrost', 'community_crafting_d', 8205, '0', 0, 'No', 0, 0),
  (9354, 'object/tangible/component/structure/shared_shield_housing.iff', 'shield_housing', 'community_crafting_n', 'shield_housing', 'community_crafting_d', 8205, '0', 0, 'No', 0, 0),
  (9355, 'object/tangible/component/structure/shared_power_supply.iff', 'power_supply', 'community_crafting_n', 'power_supply', 'community_crafting_d', 8205, '0', 0, 'No', 0, 0),
  (9356, 'object/tangible/component/structure/shared_unit_computer.iff', 'unit_computer', 'community_crafting_n', 'unit_computer', 'community_crafting_d', 8205, '0', 0, 'No', 0, 0),
  (9357, 'object/tangible/component/structure/shared_regulator.iff', 'regulator', 'community_crafting_n', 'regulator', 'community_crafting_d', 8205, '0', 0, 'No', 0, 0),
  (9358, 'object/tangible/component/structure/shared_connections.iff', 'connections', 'community_crafting_n', 'connections', 'community_crafting_d', 8205, '0', 0, 'No', 0, 0),
  (9359, 'object/tangible/component/structure/shared_primary_computer.iff', 'primary_computer', 'community_crafting_n', 'primary_computer', 'community_crafting_d', 8205, '0', 0, 'No', 0, 0),
  (9360, 'object/tangible/crafting/station/shared_jedi_tool.iff', 'jedi_tool_name', 'crafting', 'jedi_tool_name', 'crafting_detail', 8205, '0', 0, 'No', 0, 0),
  (9361, 'object/tangible/component/weapon/lightsaber/shared_lightsaber_module_force_crystal.iff', 'force_crystal', 'craft_weapon_ingredients_n', 'force_crystal', 'craft_weapon_ingredients_d', 8205, '0', 0, 'No', 0, 0),
  (9362, 'object/tangible/component/weapon/lightsaber/shared_lightsaber_module_force_crystal.iff', 'force_crystal', 'craft_weapon_ingredients_n', 'force_crystal', 'craft_weapon_ingredients_d', 8205, '0', 0, 'No', 0, 0),
  (9363, 'object/tangible/component/weapon/lightsaber/shared_lightsaber_module_force_crystal.iff', 'force_crystal', 'craft_weapon_ingredients_n', 'force_crystal', 'craft_weapon_ingredients_d', 8205, '0', 0, 'No', 0, 0),
  (9364, 'object/tangible/component/weapon/lightsaber/shared_lightsaber_module_force_crystal.iff', 'force_crystal', 'craft_weapon_ingredients_n', 'force_crystal', 'craft_weapon_ingredients_d', 8205, '0', 0, 'No', 0, 0),
  (9365, 'object/tangible/component/weapon/lightsaber/shared_lightsaber_module_force_crystal.iff', 'force_crystal', 'craft_weapon_ingredients_n', 'force_crystal', 'craft_weapon_ingredients_d', 8205, '0', 0, 'No', 0, 0),
  (9366, 'object/tangible/component/weapon/lightsaber/shared_lightsaber_module_force_crystal.iff', 'force_crystal', 'craft_weapon_ingredients_n', 'force_crystal', 'craft_weapon_ingredients_d', 8205, '0', 0, 'No', 0, 0),
  (9367, 'object/tangible/component/weapon/lightsaber/shared_lightsaber_module_force_crystal.iff', 'force_crystal', 'craft_weapon_ingredients_n', 'force_crystal', 'craft_weapon_ingredients_d', 8205, '0', 0, 'No', 0, 0),
  (9368, 'object/tangible/component/weapon/lightsaber/shared_lightsaber_module_force_crystal.iff', 'force_crystal', 'craft_weapon_ingredients_n', 'force_crystal', 'craft_weapon_ingredients_d', 8205, '0', 0, 'No', 0, 0),
  (9369, 'object/tangible/component/weapon/lightsaber/shared_lightsaber_module_force_crystal.iff', 'force_crystal', 'craft_weapon_ingredients_n', 'force_crystal', 'craft_weapon_ingredients_d', 8205, '0', 0, 'No', 0, 0),
  (9370, 'object/tangible/component/weapon/lightsaber/shared_lightsaber_module_force_crystal.iff', 'force_crystal', 'craft_weapon_ingredients_n', 'force_crystal', 'craft_weapon_ingredients_d', 8205, '0', 0, 'No', 0, 0),
  (9371, 'object/tangible/component/weapon/lightsaber/shared_lightsaber_module_force_crystal.iff', 'force_crystal', 'craft_weapon_ingredients_n', 'force_crystal', 'craft_weapon_ingredients_d', 8205, '0', 0, 'No', 0, 0),
  (9372, 'object/tangible/component/weapon/lightsaber/shared_lightsaber_module_force_crystal.iff', 'force_crystal', 'craft_weapon_ingredients_n', 'force_crystal', 'craft_weapon_ingredients_d', 8205, '0', 0, 'No', 0, 0),
  (9373, 'object/tangible/component/weapon/lightsaber/shared_lightsaber_module_force_crystal.iff', 'force_crystal', 'craft_weapon_ingredients_n', 'force_crystal', 'craft_weapon_ingredients_d', 8205, '0', 0, 'No', 0, 0),
  (9374, 'object/tangible/component/weapon/lightsaber/shared_lightsaber_module_force_crystal.iff', 'force_crystal', 'craft_weapon_ingredients_n', 'force_crystal', 'craft_weapon_ingredients_d', 8205, '0', 0, 'No', 0, 0),
  (9375, 'object/tangible/component/weapon/lightsaber/shared_lightsaber_module_force_crystal.iff', 'force_crystal', 'craft_weapon_ingredients_n', 'force_crystal', 'craft_weapon_ingredients_d', 8205, '0', 0, 'No', 0, 0),
  (9376, 'object/tangible/component/weapon/lightsaber/shared_lightsaber_module_force_crystal.iff', 'force_crystal', 'craft_weapon_ingredients_n', 'force_crystal', 'craft_weapon_ingredients_d', 8205, '0', 0, 'No', 0, 0),
  (9377, 'object/tangible/component/weapon/lightsaber/shared_lightsaber_module_force_crystal.iff', 'force_crystal', 'craft_weapon_ingredients_n', 'force_crystal', 'craft_weapon_ingredients_d', 8205, '0', 0, 'No', 0, 0),
  (9378, 'object/tangible/component/weapon/lightsaber/shared_lightsaber_module_force_crystal.iff', 'force_crystal', 'craft_weapon_ingredients_n', 'force_crystal', 'craft_weapon_ingredients_d', 8205, '0', 0, 'No', 0, 0),
  (9379, 'object/tangible/component/weapon/lightsaber/shared_lightsaber_module_force_crystal.iff', 'force_crystal', 'craft_weapon_ingredients_n', 'force_crystal', 'craft_weapon_ingredients_d', 8205, '0', 0, 'No', 0, 0),
  (9380, 'object/tangible/loot/collectible/collectible_parts/shared_fs_tracking_device_assembly_bracket_01.iff', 'fs_tracking_device_assembly_bracket_01', 'collectible_loot_items_n', 'fs_tracking_device_assembly_bracket_01', 'collectible_loot_items_d', 8203, '0', 0, 'No', 0, 0),
  (9381, 'object/tangible/loot/collectible/collectible_parts/shared_fs_tracking_device_assembly_bracket_02.iff', 'fs_tracking_device_assembly_bracket_02', 'collectible_loot_items_n', 'fs_tracking_device_assembly_bracket_02', 'collectible_loot_items_d', 8203, '0', 0, 'No', 0, 0),
  (9382, 'object/tangible/loot/collectible/collectible_parts/shared_fs_tracking_device_assembly_bracket_03.iff', 'fs_tracking_device_assembly_bracket_03', 'collectible_loot_items_n', 'fs_tracking_device_assembly_bracket_03', 'collectible_loot_items_d', 8203, '0', 0, 'No', 0, 0),
  (9383, 'object/tangible/loot/collectible/collectible_parts/shared_fs_tracking_device_case_01.iff', 'fs_tracking_device_case_01', 'collectible_loot_items_n', 'fs_tracking_device_case_01', 'collectible_loot_items_d', 8203, '0', 0, 'No', 0, 0),
  (9384, 'object/tangible/loot/collectible/collectible_parts/shared_fs_tracking_device_case_02.iff', 'fs_tracking_device_case_02', 'collectible_loot_items_n', 'fs_tracking_device_case_02', 'collectible_loot_items_d', 8203, '0', 0, 'No', 0, 0),
  (9385, 'object/tangible/loot/collectible/collectible_parts/shared_fs_tracking_device_case_03.iff', 'fs_tracking_device_case_03', 'collectible_loot_items_n', 'fs_tracking_device_case_03', 'collectible_loot_items_d', 8203, '0', 0, 'No', 0, 0);

INSERT IGNORE INTO item_family_attribute_defaults (item_type_id, attribute_id, family_id, attribute_value, attribute_value_max, attribute_order, attribute_type)
  SELECT v.id, a.id, CASE WHEN v.id = 9311 THEN 7 WHEN v.id IN (9346, 9347, 9348, 9349, 9350, 9351, 9352, 9353, 9354, 9355, 9356, 9357, 9358, 9359) THEN 13 ELSE 9 END, v.value, '', IF(a.name = 'volume', 3, 5), 0 FROM (
    SELECT 9301 AS id, 'volume' AS name, '1' AS value
    UNION ALL SELECT 9301, 'original_name', '@quest/force_sensitive/intro:crystal_name'
    UNION ALL SELECT 9301, 'no_trade', '1'
    UNION ALL SELECT 9302, 'volume', '1'
    UNION ALL SELECT 9302, 'original_name', '@quest/force_sensitive/intro:waypoint_datapad_name'
    UNION ALL SELECT 9302, 'no_trade', '1'
    UNION ALL SELECT 9303, 'volume', '1'
    UNION ALL SELECT 9303, 'original_name', '@quest/force_sensitive/intro:datapad_name'
    UNION ALL SELECT 9303, 'no_trade', '1'
    UNION ALL SELECT 9304, 'volume', '1'
    UNION ALL SELECT 9304, 'original_name', '@item_n:holocron_light'
    UNION ALL SELECT 9305, 'volume', '1'
    UNION ALL SELECT 9305, 'original_name', '@item_n:holocron_dark'
    UNION ALL SELECT 9306, 'volume', '1'
    UNION ALL SELECT 9306, 'original_name', '@quest/force_sensitive/fs_patrol:fs_village_bannerpole_s01_n'
    UNION ALL SELECT 9307, 'volume', '1'
    UNION ALL SELECT 9307, 'original_name', '@item_n:fs_sculpture_1'
    UNION ALL SELECT 9308, 'volume', '1'
    UNION ALL SELECT 9308, 'original_name', '@item_n:fs_sculpture_2'
    UNION ALL SELECT 9309, 'volume', '1'
    UNION ALL SELECT 9309, 'original_name', '@item_n:fs_sculpture_3'
    UNION ALL SELECT 9310, 'volume', '1'
    UNION ALL SELECT 9310, 'original_name', '@item_n:fs_sculpture_4'
    UNION ALL SELECT 9311, 'volume', '1'
    UNION ALL SELECT 9311, 'original_name', '@wearables_name:necklace_ice_pendant'
    UNION ALL SELECT 9311, 'cat_skill_mod_bonus.@stat_n:combat_medicine_experimentation', '5'
    UNION ALL SELECT 9311, 'equipped', '0'
    UNION ALL SELECT 9311, 'condition', '1000/1000'
    UNION ALL SELECT 9311, 'insured', '0'
    UNION ALL SELECT 9312, 'volume', '1'
    UNION ALL SELECT 9312, 'original_name', '@item_n:fs_buff_item'
    UNION ALL SELECT 9312, 'ready_at', '0'
    UNION ALL SELECT 9313, 'volume', '1'
    UNION ALL SELECT 9313, 'original_name', '@item_n:fs_buff_item'
    UNION ALL SELECT 9313, 'ready_at', '0'
    UNION ALL SELECT 9315, 'volume', '1'
    UNION ALL SELECT 9315, 'original_name', '@skill_buff_n:ranged_defense'
    UNION ALL SELECT 9315, 'counter_uses_remaining', '5'
    UNION ALL SELECT 9316, 'volume', '1'
    UNION ALL SELECT 9316, 'original_name', '@quest/force_sensitive/fs_medic:bacta_tank_n'
    UNION ALL SELECT 9317, 'volume', '1'
    UNION ALL SELECT 9317, 'original_name', '@item_n:fs_mellichae_cyborg_arm'
    UNION ALL SELECT 9318, 'volume', '1'
    UNION ALL SELECT 9318, 'original_name', '@plant_grow:plant_stage_1'
    UNION ALL SELECT 9318, 'plant_data', ''
    UNION ALL SELECT 9318, 'plant_size', '0'
    UNION ALL SELECT 9319, 'volume', '1'
    UNION ALL SELECT 9319, 'original_name', '@plant_grow:plant_stage_2'
    UNION ALL SELECT 9319, 'plant_data', ''
    UNION ALL SELECT 9319, 'plant_size', '0'
    UNION ALL SELECT 9320, 'volume', '1'
    UNION ALL SELECT 9320, 'original_name', '@plant_grow:plant_stage_3'
    UNION ALL SELECT 9320, 'plant_data', ''
    UNION ALL SELECT 9320, 'plant_size', '0'
    UNION ALL SELECT 9321, 'volume', '1'
    UNION ALL SELECT 9321, 'original_name', '@plant_grow:plant_stage_dead'
    UNION ALL SELECT 9322, 'volume', '1'
    UNION ALL SELECT 9322, 'original_name', '@food_name:force_melon'
    UNION ALL SELECT 9323, 'volume', '1'
    UNION ALL SELECT 9323, 'original_name', '@powerup_n:weapon_melee_speed_quest'
    UNION ALL SELECT 9323, 'counter_uses_remaining', '500'
    UNION ALL SELECT 9324, 'volume', '1'
    UNION ALL SELECT 9324, 'original_name', '@item_n:endrine'
    UNION ALL SELECT 9324, 'res_malleability', '640'
    UNION ALL SELECT 9324, 'res_quality', '700'
    UNION ALL SELECT 9324, 'res_toughness', '720'
    UNION ALL SELECT 9325, 'volume', '1'
    UNION ALL SELECT 9325, 'original_name', '@item_n:rudic'
    UNION ALL SELECT 9325, 'res_conductivity', '710'
    UNION ALL SELECT 9325, 'res_decay_resist', '650'
    UNION ALL SELECT 9325, 'res_quality', '700'
    UNION ALL SELECT 9325, 'res_shock_resistance', '680'
    UNION ALL SELECT 9326, 'volume', '1'
    UNION ALL SELECT 9326, 'original_name', '@item_n:ardanium_ii'
    UNION ALL SELECT 9326, 'res_potential_energy', '760'
    UNION ALL SELECT 9326, 'res_quality', '700'
    UNION ALL SELECT 9327, 'volume', '1'
    UNION ALL SELECT 9327, 'original_name', '@item_n:ostrine'
    UNION ALL SELECT 9327, 'res_malleability', '600'
    UNION ALL SELECT 9327, 'res_quality', '690'
    UNION ALL SELECT 9327, 'res_conductivity', '640'
    UNION ALL SELECT 9328, 'volume', '1'
    UNION ALL SELECT 9328, 'original_name', '@item_n:wind_crystal'
    UNION ALL SELECT 9328, 'res_potential_energy', '800'
    UNION ALL SELECT 9328, 'res_quality', '720'
    UNION ALL SELECT 9328, 'res_malleability', '500'
    UNION ALL SELECT 9329, 'volume', '1'
    UNION ALL SELECT 9329, 'original_name', '@quest_item_n:fs_reflex_supply_crate'
    UNION ALL SELECT 9329, 'no_trade', '1'
    UNION ALL SELECT 9330, 'volume', '1'
    UNION ALL SELECT 9330, 'original_name', '@fs_quest_village:frequency_datapad_name'
    UNION ALL SELECT 9330, 'no_trade', '1'
    UNION ALL SELECT 9330, 'camp_letter', '0'
    UNION ALL SELECT 9331, 'volume', '1'
    UNION ALL SELECT 9331, 'original_name', '@fs_quest_village:waypoint_datapad_name'
    UNION ALL SELECT 9331, 'no_trade', '1'
    UNION ALL SELECT 9331, 'camp_letter', '0'
    UNION ALL SELECT 9332, 'volume', '1'
    UNION ALL SELECT 9332, 'original_name', '@fs_quest_village:remote_name'
    UNION ALL SELECT 9332, 'no_trade', '1'
    UNION ALL SELECT 9332, 'camp_letter', '0'
    UNION ALL SELECT 9333, 'volume', '1'
    UNION ALL SELECT 9333, 'original_name', '@quest_item_n:fs_craft_puzzle_config_processor'
    UNION ALL SELECT 9333, 'no_trade', '1'
    UNION ALL SELECT 9334, 'volume', '1'
    UNION ALL SELECT 9334, 'original_name', '@quest_item_n:fs_craft_puzzle_gyro_receiver'
    UNION ALL SELECT 9334, 'no_trade', '1'
    UNION ALL SELECT 9335, 'volume', '1'
    UNION ALL SELECT 9335, 'original_name', '@quest_item_n:fs_craft_puzzle_signal_amp'
    UNION ALL SELECT 9335, 'no_trade', '1'
    UNION ALL SELECT 9336, 'volume', '1'
    UNION ALL SELECT 9336, 'original_name', '@quest_item_n:fs_craft_puzzle_solid_state_array'
    UNION ALL SELECT 9336, 'no_trade', '1'
    UNION ALL SELECT 9337, 'volume', '1'
    UNION ALL SELECT 9337, 'original_name', '@collectible_loot_items_n:fs_tracking_device_kit'
    UNION ALL SELECT 9337, 'contents', '0/10'
    UNION ALL SELECT 9337, 'fs_tracking_device_assembly_bracket_01', 'No'
    UNION ALL SELECT 9337, 'fs_tracking_device_assembly_bracket_02', 'No'
    UNION ALL SELECT 9337, 'fs_tracking_device_assembly_bracket_03', 'No'
    UNION ALL SELECT 9337, 'fs_tracking_device_case_01', 'No'
    UNION ALL SELECT 9337, 'fs_tracking_device_case_02', 'No'
    UNION ALL SELECT 9337, 'fs_tracking_device_case_03', 'No'
    UNION ALL SELECT 9337, 'fs_tracking_device_control_unit', 'No'
    UNION ALL SELECT 9337, 'fs_tracking_device_energy_distributor', 'No'
    UNION ALL SELECT 9337, 'fs_tracking_device_memory_module', 'No'
    UNION ALL SELECT 9337, 'fs_tracking_device_sensor_suite', 'No'
    UNION ALL SELECT 9338, 'volume', '1'
    UNION ALL SELECT 9338, 'original_name', '@collectible_loot_items_n:fs_tracking_device'
    UNION ALL SELECT 9338, 'no_trade', '1'
    UNION ALL SELECT 9339, 'volume', '1'
    UNION ALL SELECT 9339, 'original_name', '@quest_item_n:fs_crafting4_computer_core'
    UNION ALL SELECT 9339, 'no_trade', '1'
    UNION ALL SELECT 9339, 'core_wires', ''
    UNION ALL SELECT 9339, 'core_answer', ''
    UNION ALL SELECT 9339, 'core_tested', ''
    UNION ALL SELECT 9340, 'volume', '1'
    UNION ALL SELECT 9340, 'original_name', '@item_n:data_geiger_counter'
    UNION ALL SELECT 9340, 'no_trade', '1'
    UNION ALL SELECT 9341, 'volume', '1'
    UNION ALL SELECT 9341, 'original_name', '@quest_item_n:fs_craft_puzzle_config_processor'
    UNION ALL SELECT 9342, 'volume', '1'
    UNION ALL SELECT 9342, 'original_name', '@quest_item_n:fs_craft_puzzle_gyro_receiver'
    UNION ALL SELECT 9343, 'volume', '1'
    UNION ALL SELECT 9343, 'original_name', '@quest_item_n:fs_craft_puzzle_signal_amp'
    UNION ALL SELECT 9344, 'volume', '1'
    UNION ALL SELECT 9344, 'original_name', '@quest_item_n:fs_craft_puzzle_solid_state_array'
    UNION ALL SELECT 9345, 'volume', '1'
    UNION ALL SELECT 9345, 'original_name', '@medicine_name:fs_medic_puzzle_heal_pack'
    UNION ALL SELECT 9346, 'volume', '1'
    UNION ALL SELECT 9346, 'original_name', '@community_crafting_n:refined_endrine'
    UNION ALL SELECT 9347, 'volume', '1'
    UNION ALL SELECT 9347, 'original_name', '@community_crafting_n:refined_rudic'
    UNION ALL SELECT 9348, 'volume', '1'
    UNION ALL SELECT 9348, 'original_name', '@community_crafting_n:refined_ardanium_ii'
    UNION ALL SELECT 9349, 'volume', '1'
    UNION ALL SELECT 9349, 'original_name', '@community_crafting_n:reinforced_wall_module'
    UNION ALL SELECT 9350, 'volume', '1'
    UNION ALL SELECT 9350, 'original_name', '@community_crafting_n:lightweight_turret'
    UNION ALL SELECT 9351, 'volume', '1'
    UNION ALL SELECT 9351, 'original_name', '@community_crafting_n:lightweight_turret_hardware'
    UNION ALL SELECT 9352, 'volume', '1'
    UNION ALL SELECT 9352, 'original_name', '@community_crafting_n:lightweight_turret_electronics'
    UNION ALL SELECT 9353, 'volume', '1'
    UNION ALL SELECT 9353, 'original_name', '@community_crafting_n:endrost'
    UNION ALL SELECT 9354, 'volume', '1'
    UNION ALL SELECT 9354, 'original_name', '@community_crafting_n:shield_housing'
    UNION ALL SELECT 9355, 'volume', '1'
    UNION ALL SELECT 9355, 'original_name', '@community_crafting_n:power_supply'
    UNION ALL SELECT 9356, 'volume', '1'
    UNION ALL SELECT 9356, 'original_name', '@community_crafting_n:unit_computer'
    UNION ALL SELECT 9357, 'volume', '1'
    UNION ALL SELECT 9357, 'original_name', '@community_crafting_n:regulator'
    UNION ALL SELECT 9358, 'volume', '1'
    UNION ALL SELECT 9358, 'original_name', '@community_crafting_n:connections'
    UNION ALL SELECT 9359, 'volume', '1'
    UNION ALL SELECT 9359, 'original_name', '@community_crafting_n:primary_computer'
    UNION ALL SELECT 9360, 'volume', '1'
    UNION ALL SELECT 9360, 'original_name', '@crafting:jedi_tool_name'
    UNION ALL SELECT 9360, 'counter_uses_remaining', '5'
    UNION ALL SELECT 9361, 'volume', '1'
    UNION ALL SELECT 9361, 'original_name', '@craft_weapon_ingredients_n:force_crystal'
    UNION ALL SELECT 9361, 'color', '@jedi_spam:saber_color_12'
    UNION ALL SELECT 9362, 'volume', '1'
    UNION ALL SELECT 9362, 'original_name', '@craft_weapon_ingredients_n:force_crystal'
    UNION ALL SELECT 9362, 'color', '@jedi_spam:saber_color_13'
    UNION ALL SELECT 9363, 'volume', '1'
    UNION ALL SELECT 9363, 'original_name', '@craft_weapon_ingredients_n:force_crystal'
    UNION ALL SELECT 9363, 'color', '@jedi_spam:saber_color_14'
    UNION ALL SELECT 9364, 'volume', '1'
    UNION ALL SELECT 9364, 'original_name', '@craft_weapon_ingredients_n:force_crystal'
    UNION ALL SELECT 9364, 'color', '@jedi_spam:saber_color_15'
    UNION ALL SELECT 9365, 'volume', '1'
    UNION ALL SELECT 9365, 'original_name', '@craft_weapon_ingredients_n:force_crystal'
    UNION ALL SELECT 9365, 'color', '@jedi_spam:saber_color_16'
    UNION ALL SELECT 9366, 'volume', '1'
    UNION ALL SELECT 9366, 'original_name', '@craft_weapon_ingredients_n:force_crystal'
    UNION ALL SELECT 9366, 'color', '@jedi_spam:saber_color_17'
    UNION ALL SELECT 9367, 'volume', '1'
    UNION ALL SELECT 9367, 'original_name', '@craft_weapon_ingredients_n:force_crystal'
    UNION ALL SELECT 9367, 'color', '@jedi_spam:saber_color_18'
    UNION ALL SELECT 9368, 'volume', '1'
    UNION ALL SELECT 9368, 'original_name', '@craft_weapon_ingredients_n:force_crystal'
    UNION ALL SELECT 9368, 'color', '@jedi_spam:saber_color_19'
    UNION ALL SELECT 9369, 'volume', '1'
    UNION ALL SELECT 9369, 'original_name', '@craft_weapon_ingredients_n:force_crystal'
    UNION ALL SELECT 9369, 'color', '@jedi_spam:saber_color_20'
    UNION ALL SELECT 9370, 'volume', '1'
    UNION ALL SELECT 9370, 'original_name', '@craft_weapon_ingredients_n:force_crystal'
    UNION ALL SELECT 9370, 'color', '@jedi_spam:saber_color_21'
    UNION ALL SELECT 9371, 'volume', '1'
    UNION ALL SELECT 9371, 'original_name', '@craft_weapon_ingredients_n:force_crystal'
    UNION ALL SELECT 9371, 'color', '@jedi_spam:saber_color_22'
    UNION ALL SELECT 9372, 'volume', '1'
    UNION ALL SELECT 9372, 'original_name', '@craft_weapon_ingredients_n:force_crystal'
    UNION ALL SELECT 9372, 'color', '@jedi_spam:saber_color_23'
    UNION ALL SELECT 9373, 'volume', '1'
    UNION ALL SELECT 9373, 'original_name', '@craft_weapon_ingredients_n:force_crystal'
    UNION ALL SELECT 9373, 'color', '@jedi_spam:saber_color_24'
    UNION ALL SELECT 9374, 'volume', '1'
    UNION ALL SELECT 9374, 'original_name', '@craft_weapon_ingredients_n:force_crystal'
    UNION ALL SELECT 9374, 'color', '@jedi_spam:saber_color_25'
    UNION ALL SELECT 9375, 'volume', '1'
    UNION ALL SELECT 9375, 'original_name', '@craft_weapon_ingredients_n:force_crystal'
    UNION ALL SELECT 9375, 'color', '@jedi_spam:saber_color_26'
    UNION ALL SELECT 9376, 'volume', '1'
    UNION ALL SELECT 9376, 'original_name', '@craft_weapon_ingredients_n:force_crystal'
    UNION ALL SELECT 9376, 'color', '@jedi_spam:saber_color_27'
    UNION ALL SELECT 9377, 'volume', '1'
    UNION ALL SELECT 9377, 'original_name', '@craft_weapon_ingredients_n:force_crystal'
    UNION ALL SELECT 9377, 'color', '@jedi_spam:saber_color_28'
    UNION ALL SELECT 9378, 'volume', '1'
    UNION ALL SELECT 9378, 'original_name', '@craft_weapon_ingredients_n:force_crystal'
    UNION ALL SELECT 9378, 'color', '@jedi_spam:saber_color_29'
    UNION ALL SELECT 9379, 'volume', '1'
    UNION ALL SELECT 9379, 'original_name', '@craft_weapon_ingredients_n:force_crystal'
    UNION ALL SELECT 9379, 'color', '@jedi_spam:saber_color_30'
    UNION ALL SELECT 9380, 'volume', '1'
    UNION ALL SELECT 9380, 'original_name', '@collectible_loot_items_n:fs_tracking_device_assembly_bracket_01'
    UNION ALL SELECT 9381, 'volume', '1'
    UNION ALL SELECT 9381, 'original_name', '@collectible_loot_items_n:fs_tracking_device_assembly_bracket_02'
    UNION ALL SELECT 9382, 'volume', '1'
    UNION ALL SELECT 9382, 'original_name', '@collectible_loot_items_n:fs_tracking_device_assembly_bracket_03'
    UNION ALL SELECT 9383, 'volume', '1'
    UNION ALL SELECT 9383, 'original_name', '@collectible_loot_items_n:fs_tracking_device_case_01'
    UNION ALL SELECT 9384, 'volume', '1'
    UNION ALL SELECT 9384, 'original_name', '@collectible_loot_items_n:fs_tracking_device_case_02'
    UNION ALL SELECT 9385, 'volume', '1'
    UNION ALL SELECT 9385, 'original_name', '@collectible_loot_items_n:fs_tracking_device_case_03'
  ) v INNER JOIN attributes a ON (a.name = v.name);

-- what people say: 300 + n is event n of village_talks.py
INSERT IGNORE INTO conversation_event_types (id, description) VALUES
  (301, 'the Village: 1, what it is says the talk''s script'),
  (302, 'the Village: 2, what it is says the talk''s script'),
  (303, 'the Village: 3, what it is says the talk''s script'),
  (304, 'the Village: 4, what it is says the talk''s script'),
  (305, 'the Village: 5, what it is says the talk''s script'),
  (306, 'the Village: 6, what it is says the talk''s script'),
  (307, 'the Village: 7, what it is says the talk''s script'),
  (308, 'the Village: 8, what it is says the talk''s script'),
  (309, 'the Village: 9, what it is says the talk''s script'),
  (310, 'the Village: 10, what it is says the talk''s script'),
  (311, 'the Village: 11, what it is says the talk''s script'),
  (312, 'the Village: 12, what it is says the talk''s script'),
  (313, 'the Village: 13, what it is says the talk''s script'),
  (314, 'the Village: 14, what it is says the talk''s script'),
  (315, 'the Village: 15, what it is says the talk''s script'),
  (316, 'the Village: 16, what it is says the talk''s script'),
  (317, 'the Village: 17, what it is says the talk''s script'),
  (318, 'the Village: 18, what it is says the talk''s script'),
  (319, 'the Village: 19, what it is says the talk''s script'),
  (320, 'the Village: 20, what it is says the talk''s script'),
  (321, 'the Village: 21, what it is says the talk''s script'),
  (322, 'the Village: 22, what it is says the talk''s script'),
  (323, 'the Village: 23, what it is says the talk''s script'),
  (324, 'the Village: 24, what it is says the talk''s script'),
  (325, 'the Village: 25, what it is says the talk''s script'),
  (326, 'the Village: 26, what it is says the talk''s script'),
  (327, 'the Village: 27, what it is says the talk''s script'),
  (328, 'the Village: 28, what it is says the talk''s script'),
  (329, 'the Village: 29, what it is says the talk''s script'),
  (330, 'the Village: 30, what it is says the talk''s script'),
  (331, 'the Village: 31, what it is says the talk''s script'),
  (332, 'the Village: 32, what it is says the talk''s script'),
  (333, 'the Village: 33, what it is says the talk''s script'),
  (334, 'the Village: 34, what it is says the talk''s script'),
  (335, 'the Village: 35, what it is says the talk''s script'),
  (336, 'the Village: 36, what it is says the talk''s script'),
  (337, 'the Village: 37, what it is says the talk''s script'),
  (338, 'the Village: 38, what it is says the talk''s script'),
  (339, 'the Village: 39, what it is says the talk''s script'),
  (340, 'the Village: 40, what it is says the talk''s script');

INSERT IGNORE INTO conversations (id, description) VALUES
  (2811, 'the Village: old man'),
  (2812, 'the Village: woman'),
  (2813, 'the Village: elder'),
  (2814, 'the Village: elder 1'),
  (2815, 'the Village: elder 2'),
  (2816, 'the Village: elder 3'),
  (2817, 'the Village: elder 4'),
  (2818, 'the Village: paemos'),
  (2819, 'the Village: noldan'),
  (2820, 'the Village: patrol'),
  (2821, 'the Village: whip'),
  (2822, 'the Village: sivarra'),
  (2823, 'the Village: droid'),
  (2824, 'the Village: quharek'),
  (2825, 'the Village: sarguillo 2'),
  (2826, 'the Village: dageerin'),
  (2827, 'the Village: dageerin 2'),
  (2828, 'the Village: eozlin'),
  (2829, 'the Village: foreman 2'),
  (2830, 'the Village: foreman 3'),
  (2831, 'the Village: lifter 2'),
  (2832, 'the Village: lifter 3'),
  (2833, 'the Village: commanders'),
  (2834, 'the Village: assault'),
  (2835, 'the Village: support'),
  (2836, 'the Village: engineer'),
  (2837, 'the Village: gadgets'),
  (2838, 'the Village: prisoner'),
  (2839, 'the Village: quharek 4'),
  (2840, 'the Village: father'),
  (2841, 'the Village: planter'),
  (2842, 'the Village: child'),
  (2843, 'the Village: trader'),
  (2844, 'the Village: farmer');

INSERT IGNORE INTO conversation_options (id, customText, stf_file, stf_variable, event, pageLink) VALUES
  (304001, '', 'conversation/fs_intro_oldman_initial', 's_501448da', 0, 2),
  (304002, '', 'conversation/fs_intro_oldman_initial', 's_fb9e0b93', 302, 6),
  (304003, '', 'conversation/fs_intro_oldman_initial', 's_a3291a29', 0, 3),
  (304004, '', 'conversation/fs_intro_oldman_initial', 's_6b88daf2', 0, 4),
  (304005, '', 'conversation/fs_intro_oldman_initial', 's_b81ceeb4', 301, 5),
  (304006, '', 'conversation/fs_intro_oldman_initial', 's_c6f70929', 302, 7),
  (304007, '', 'conversation/fs_intro_oldman_initial', 's_fbd984c8', 0, 11),
  (304008, '', 'conversation/fs_intro_oldman_initial', 's_9641e6e', 303, 12),
  (304009, '', 'conversation/fs_intro_oldman_initial', 's_477068d1', 304, 13),
  (304010, '', 'conversation/fs_intro_oldman_initial', 's_e0a90395', 304, 14),
  (304011, '', 'conversation/fs_woman', 's_827a56fe', 301, 2),
  (304012, '', 'conversation/village_elder', 's_fb95fc83', 0, 2),
  (304013, '', 'conversation/village_elder', 's_85e90557', 301, 91),
  (304014, '', 'conversation/village_elder', 's_a9e1f5c2', 0, 3),
  (304015, '', 'conversation/village_elder', 's_d931cb17', 0, 4),
  (304016, '', 'conversation/village_elder', 's_efefc64f', 0, 5),
  (304017, '', 'conversation/village_elder_1', 's_e477ab86', 0, 2),
  (304018, '', 'conversation/village_elder_1', 's_5357267d', 0, 3),
  (304019, '', 'conversation/village_elder_1', 's_55273aaf', 0, 4),
  (304020, '', 'conversation/village_elder_1', 's_9dc8bf5d', 301, 91),
  (304021, '', 'conversation/village_elder_1', 's_f8ff425b', 0, 6),
  (304022, '', 'conversation/village_elder_1', 's_f0e7a84', 0, 5),
  (304023, '', 'conversation/village_elder_1', 's_a43672b0', 0, 5),
  (304024, '', 'conversation/village_elder_1', 's_83ac5888', 0, 7),
  (304025, '', 'conversation/village_elder_1', 's_854985e0', 0, 8),
  (304026, '', 'conversation/village_elder_1', 's_2eaf06cc', 0, 9),
  (304027, '', 'conversation/village_elder_1', 's_858f16f4', 0, 10),
  (304028, '', 'conversation/village_elder_1', 's_22163d24', 0, 8),
  (304029, '', 'conversation/village_elder_1', 's_3c6f20b4', 0, 11),
  (304030, '', 'conversation/village_elder_2', 's_8caad960', 0, 2),
  (304031, '', 'conversation/village_elder_2', 's_5e0af20b', 0, 3),
  (304032, '', 'conversation/village_elder_2', 's_9dc8bf5d', 301, 91),
  (304033, '', 'conversation/village_elder_2', 's_cc6522f9', 0, 4),
  (304034, '', 'conversation/village_elder_2', 's_c7c2a3b0', 0, 5),
  (304035, '', 'conversation/village_elder_2', 's_70509760', 0, 9),
  (304036, '', 'conversation/village_elder_2', 's_4ecdf473', 0, 10),
  (304037, '', 'conversation/village_elder_2', 's_9940e942', 0, 10),
  (304038, '', 'conversation/village_elder_2', 's_5bdbe99a', 0, 8),
  (304039, '', 'conversation/village_elder_2', 's_1607b22e', 0, 7),
  (304040, '', 'conversation/village_elder_3', 's_32705167', 0, 2),
  (304041, '', 'conversation/village_elder_3', 's_78eeb91e', 0, 3),
  (304042, '', 'conversation/village_elder_3', 's_afcc98d2', 0, 4),
  (304043, '', 'conversation/village_elder_3', 's_9dc8bf5d', 301, 91),
  (304044, '', 'conversation/village_elder_3', 's_6857cea2', 0, 6),
  (304045, '', 'conversation/village_elder_3', 's_5d8d739e', 0, 5),
  (304046, '', 'conversation/village_elder_3', 's_cf4025df', 0, 8),
  (304047, '', 'conversation/village_elder_3', 's_e1b39e83', 0, 9),
  (304048, '', 'conversation/village_elder_3', 's_6aefa2ce', 0, 7),
  (304049, '', 'conversation/village_elder_4', 's_a098d669', 0, 2),
  (304050, '', 'conversation/village_elder_4', 's_e5a75b57', 0, 3),
  (304051, '', 'conversation/village_elder_4', 's_aba5c1a8', 0, 4),
  (304052, '', 'conversation/village_elder_4', 's_9dc8bf5d', 301, 91),
  (304053, '', 'conversation/village_elder_4', 's_de1f69ee', 0, 4),
  (304054, '', 'conversation/village_elder_4', 's_17446822', 0, 7),
  (304055, '', 'conversation/village_elder_4', 's_4d4da25b', 0, 5),
  (304056, '', 'conversation/village_elder_4', 's_97092ac2', 0, 6),
  (304057, '', 'conversation/village_elder_4', 's_f24ae96', 0, 7),
  (304058, '', 'conversation/village_elder_4', 's_17446822', 0, 8),
  (304059, '', 'conversation/fs_experience_converter', 's_69a7c6ca', 306, 3),
  (304060, '', 'conversation/fs_experience_converter', 's_76fa10e4', 301, 4),
  (304061, '', 'conversation/fs_experience_converter', 's_2734c210', 302, 4),
  (304062, '', 'conversation/fs_experience_converter', 's_73ab6ff4', 303, 4),
  (304063, '', 'conversation/fs_experience_converter', 's_968c3ff6', 304, 4),
  (304064, '', 'conversation/fs_experience_converter', 's_e4c01185', 305, 5),
  (304065, '', 'skill_teacher', 'opt1_1', 301, 2),
  (304066, '', 'skill_teacher', 'opt1_2', 302, 3),
  (304067, '', 'skill_teacher', 'back', 0, 1),
  (304068, '', 'conversation/fs_patrol_quest_start', 's_240c8c9d', 0, 2),
  (304069, '', 'conversation/fs_patrol_quest_start', 's_60a74f25', 0, 5),
  (304070, '', 'conversation/fs_patrol_quest_start', 's_ec2d9d88', 301, 3),
  (304071, '', 'conversation/fs_patrol_quest_start', 's_764478e7', 0, 4),
  (304072, '', 'conversation/fs_patrol_quest_start', 's_d33566f3', 0, 7),
  (304073, '', 'conversation/fs_patrol_quest_start', 's_4c695dbd', 0, 8),
  (304074, '', 'conversation/fs_patrol_quest_start', 's_d70dba34', 302, 9),
  (304075, '', 'conversation/fs_patrol_quest_start', 's_6d3ed33b', 303, 11),
  (304076, '', 'conversation/fs_patrol_quest_start', 's_199a175c', 304, 12),
  (304077, '', 'conversation/fs_patrol_quest_start', 's_d6695e83', 0, 16),
  (304078, '', 'conversation/village_whip', 's_7b35cfbc', 0, 2),
  (304079, '', 'conversation/village_whip', 's_a1ba7ed2', 0, 2),
  (304080, '', 'conversation/village_whip', 's_edb238bc', 0, 3),
  (304081, '', 'conversation/village_whip', 's_551d5a8f', 0, 4),
  (304082, '', 'conversation/village_whip', 's_dc446bf8', 0, 3),
  (304083, '', 'conversation/village_whip', 's_a767cb3c', 0, 5),
  (304084, '', 'conversation/village_whip', 's_8dace66', 0, 10),
  (304085, '', 'conversation/village_whip', 's_1dac49d2', 0, 10),
  (304086, '', 'conversation/village_whip', 's_91bf5d37', 0, 6),
  (304087, '', 'conversation/village_whip', 's_bf15feab', 0, 7),
  (304088, '', 'conversation/village_whip', 's_9129fd1b', 0, 9),
  (304089, '', 'conversation/village_whip', 's_22d4c864', 0, 8),
  (304090, '', 'conversation/village_whip', 's_54d57caf', 0, 9),
  (304091, '', 'conversation/village_whip', 's_d18b8c00', 0, 6),
  (304092, '', 'conversation/village_whip', 's_d7ce4a0d', 0, 9),
  (304093, '', 'conversation/village_whip', 's_d38b8e62', 301, 11),
  (304094, '', 'conversation/village_whip', 's_2fdb8fbd', 0, 9),
  (304095, '', 'conversation/village_whip', 's_24aab8ee', 0, 0),
  (304096, '', 'conversation/village_whip', 's_7b35cfbc', 0, 41),
  (304097, '', 'conversation/village_whip', 's_77e48d5b', 0, 41),
  (304098, '', 'conversation/village_whip', 's_a1ba7ed2', 0, 42),
  (304099, '', 'conversation/village_whip', 's_5d0073c6', 0, 10),
  (304100, '', 'conversation/village_whip', 's_a767cb3c', 0, 43),
  (304101, '', 'conversation/village_whip', 's_33b9135e', 0, 10),
  (304102, '', 'conversation/village_whip', 's_22d4c864', 0, 44),
  (304103, '', 'conversation/village_whip', 's_d29a29d0', 0, 47),
  (304104, '', 'conversation/village_whip', 's_d9ea288b', 0, 45),
  (304105, '', 'conversation/village_whip', 's_54d57caf', 0, 47),
  (304106, '', 'conversation/village_whip', 's_34ea67b6', 301, 46),
  (304107, '', 'conversation/village_whip', 's_2fdb8fbd', 0, 47),
  (304108, '', 'conversation/village_whip', 's_dcf4498e', 302, 50),
  (304109, '', 'conversation/fs_medic_puzzle_head_medic', 's_1024d197', 0, 2),
  (304110, '', 'conversation/fs_medic_puzzle_head_medic', 's_3228a43d', 0, 3),
  (304111, '', 'conversation/fs_medic_puzzle_head_medic', 's_cc64464a', 0, 4),
  (304112, '', 'conversation/fs_medic_puzzle_head_medic', 's_69ab9125', 0, 7),
  (304113, '', 'conversation/fs_medic_puzzle_head_medic', 's_7857c2a9', 301, 5),
  (304114, '', 'conversation/fs_medic_puzzle_head_medic', 's_2e7eb20b', 0, 7),
  (304115, '', 'conversation/fs_medic_puzzle_head_medic', 's_d17142db', 0, 6),
  (304116, '', 'conversation/fs_medic_puzzle_head_medic', 's_c4682ea6', 0, 8),
  (304117, '', 'conversation/fs_medic_puzzle_head_medic', 's_3c93827f', 0, 8),
  (304118, '', 'conversation/fs_medic_puzzle_head_medic', 's_86129116', 302, 12),
  (304119, '', 'conversation/fs_medic_puzzle_head_medic', 's_69ab9125', 0, 13),
  (304120, '', 'conversation/fs_medic_puzzle_sick01', 's_12ec68a8', 301, 2),
  (304121, '', 'conversation/fs_medic_puzzle_sick01', 's_a4d284b1', 0, 3),
  (304122, '', 'conversation/fs_medic_puzzle_sick01', 's_67e6df55', 0, 0),
  (304123, '', 'conversation/fs_medic_puzzle_sick01', 's_67e6df55', 0, 6),
  (304124, '', 'conversation/fs_medic_puzzle_sick01', 's_b9b27823', 0, 3),
  (304125, '', 'conversation/village_quharek', 's_4beb938f', 0, 2),
  (304126, '', 'conversation/village_quharek', 's_f474ed78', 0, 3),
  (304127, '', 'conversation/village_quharek', 's_8abf86da', 0, 4),
  (304128, '', 'conversation/village_quharek', 's_c9f1dbdc', 0, 5),
  (304129, '', 'conversation/village_quharek', 's_9ae334e4', 0, 6),
  (304130, '', 'conversation/village_quharek', 's_75cdc0ad', 0, 7),
  (304131, '', 'conversation/village_quharek', 's_ac061a6f', 0, 8),
  (304132, '', 'conversation/village_quharek', 's_a4a9c8e0', 0, 7),
  (304133, '', 'conversation/village_quharek', 's_8459377a', 301, 9),
  (304134, '', 'conversation/village_sarguillo_2', 's_55d76f7', 0, 2),
  (304135, '', 'conversation/village_sarguillo_2', 's_c96d6885', 0, 3),
  (304136, '', 'conversation/village_sarguillo_2', 's_59b666a8', 0, 4),
  (304137, '', 'conversation/fs_quests_sad_conv', 's_b84b366c', 0, 2),
  (304138, '', 'conversation/fs_quests_sad_conv', 's_45d6d31e', 0, 3),
  (304139, '', 'conversation/fs_quests_sad_conv', 's_52917b0d', 0, 4),
  (304140, '', 'conversation/fs_quests_sad_conv', 's_faedbf19', 301, 5),
  (304141, '', 'conversation/fs_quests_sad_conv', 's_8909d6f9', 0, 3),
  (304142, '', 'conversation/fs_quests_sad_conv', 's_1adbadc4', 302, 16),
  (304143, '', 'conversation/fs_quests_sad_conv', 's_e1175f92', 0, 3),
  (304144, '', 'conversation/fs_quests_sad2_conv', 's_b84b366c', 0, 2),
  (304145, '', 'conversation/fs_quests_sad2_conv', 's_45d6d31e', 0, 3),
  (304146, '', 'conversation/fs_quests_sad2_conv', 's_4ae25b38', 0, 4),
  (304147, '', 'conversation/fs_quests_sad2_conv', 's_faedbf19', 301, 5),
  (304148, '', 'conversation/fs_quests_sad2_conv', 's_8909d6f9', 0, 3),
  (304149, '', 'conversation/fs_quests_sad2_conv', 's_1adbadc4', 302, 16),
  (304150, '', 'conversation/fs_quests_sad2_conv', 's_e1175f92', 0, 3),
  (304151, '', 'quest/force_sensitive/fs_survey', 'explain', 0, 2),
  (304152, '', 'quest/force_sensitive/fs_survey', 'no_task', 0, 3),
  (304153, '', 'quest/force_sensitive/fs_survey', 'sure', 0, 4),
  (304154, '', 'quest/force_sensitive/fs_survey', 'special_question', 0, 5),
  (304155, '', 'quest/force_sensitive/fs_survey', 'yes_task', 301, 7),
  (304156, '', 'conversation/quharek_phase_2', 's_955b2ddb', 301, 2),
  (304157, '', 'conversation/quharek_phase_2', 's_baf57f52', 0, 30),
  (304158, '', 'conversation/quharek_phase_2', 's_99347a8f', 0, 3),
  (304159, '', 'conversation/quharek_phase_2', 's_e25e215d', 0, 5),
  (304160, '', 'conversation/quharek_phase_2', 's_4f68f375', 302, 4),
  (304161, '', 'conversation/quharek_phase_2', 's_f9d5461c', 0, 5),
  (304162, '', 'conversation/quharek_phase_2', 's_ff02a401', 305, 0),
  (304163, '', 'conversation/quharek_phase_2', 's_39019ea3', 0, 31),
  (304164, '', 'conversation/quharek_phase_2', 's_c57c793', 0, 32),
  (304165, '', 'conversation/quharek_phase_2', 's_a489b2f6', 310, 0),
  (304166, '', 'conversation/quharek_phase_2', 's_2a94bc85', 311, 0),
  (304167, '', 'conversation/quharek_phase_2', 's_ca02afa6', 312, 0),
  (304168, '', 'conversation/quharek_phase_2', 's_87a5e151', 313, 0),
  (304169, '', 'conversation/quharek_phase_2', 's_36cd5966', 314, 0),
  (304170, '', 'conversation/quharek_phase_2', 's_574683dc', 315, 0),
  (304171, '', 'conversation/quharek_phase_2', 's_a489b2f6', 320, 0),
  (304172, '', 'conversation/quharek_phase_2', 's_2a94bc85', 321, 0),
  (304173, '', 'conversation/quharek_phase_2', 's_ca02afa6', 322, 0),
  (304174, '', 'conversation/quharek_phase_2', 's_87a5e151', 323, 0),
  (304175, '', 'conversation/quharek_phase_2', 's_36cd5966', 324, 0),
  (304176, '', 'conversation/quharek_phase_2', 's_574683dc', 325, 0),
  (304177, '', 'conversation/quharek_phase_3', 's_955b2ddb', 301, 2),
  (304178, '', 'conversation/quharek_phase_3', 's_c266e38f', 0, 30),
  (304179, '', 'conversation/quharek_phase_3', 's_99347a8f', 0, 3),
  (304180, '', 'conversation/quharek_phase_3', 's_e25e215d', 0, 5),
  (304181, '', 'conversation/quharek_phase_3', 's_4f68f375', 302, 4),
  (304182, '', 'conversation/quharek_phase_3', 's_f9d5461c', 0, 5),
  (304183, '', 'conversation/quharek_phase_3', 's_ff02a401', 305, 0),
  (304184, '', 'conversation/quharek_phase_3', 's_39019ea3', 0, 31),
  (304185, '', 'conversation/quharek_phase_3', 's_c57c793', 0, 32),
  (304186, '', 'conversation/quharek_phase_3', 's_a489b2f6', 310, 0),
  (304187, '', 'conversation/quharek_phase_3', 's_f580c83d', 311, 0),
  (304188, '', 'conversation/quharek_phase_3', 's_b200fa3f', 312, 0),
  (304189, '', 'conversation/quharek_phase_3', 's_c61bebb1', 313, 0),
  (304190, '', 'conversation/quharek_phase_3', 's_75024256', 314, 0),
  (304191, '', 'conversation/quharek_phase_3', 's_10aecfa1', 315, 0),
  (304192, '', 'conversation/quharek_phase_3', 's_1ccf69c4', 316, 0),
  (304193, '', 'conversation/quharek_phase_3', 's_e9fef768', 317, 0),
  (304194, '', 'conversation/quharek_phase_3', 's_a489b2f6', 320, 0),
  (304195, '', 'conversation/quharek_phase_3', 's_f580c83d', 321, 0),
  (304196, '', 'conversation/quharek_phase_3', 's_b200fa3f', 322, 0),
  (304197, '', 'conversation/quharek_phase_3', 's_c61bebb1', 323, 0),
  (304198, '', 'conversation/quharek_phase_3', 's_75024256', 324, 0),
  (304199, '', 'conversation/quharek_phase_3', 's_10aecfa1', 325, 0),
  (304200, '', 'conversation/quharek_phase_3', 's_1ccf69c4', 326, 0),
  (304201, '', 'conversation/quharek_phase_3', 's_e9fef768', 327, 0),
  (304202, '', 'conversation/qtqc_phase_2', 's_3a6af75d', 301, 2),
  (304203, '', 'conversation/qtqc_phase_2', 's_ebcb651f', 302, 3),
  (304204, '', 'conversation/qtqc_phase_2', 's_baf57f52', 0, 30),
  (304205, '', 'conversation/qtqc_phase_2', 's_2ce1f012', 303, 4),
  (304206, '', 'conversation/qtqc_phase_2', 's_adcf90d8', 0, 8),
  (304207, '', 'conversation/qtqc_phase_2', 's_20141151', 0, 9),
  (304208, '', 'conversation/qtqc_phase_2', 's_ff02a401', 305, 0),
  (304209, '', 'conversation/qtqc_phase_2', 's_39019ea3', 0, 31),
  (304210, '', 'conversation/qtqc_phase_2', 's_c57c793', 0, 32),
  (304211, '', 'conversation/qtqc_phase_2', 's_a489b2f6', 310, 0),
  (304212, '', 'conversation/qtqc_phase_2', 's_2a94bc85', 311, 0),
  (304213, '', 'conversation/qtqc_phase_2', 's_ca02afa6', 312, 0),
  (304214, '', 'conversation/qtqc_phase_2', 's_87a5e151', 313, 0),
  (304215, '', 'conversation/qtqc_phase_2', 's_36cd5966', 314, 0),
  (304216, '', 'conversation/qtqc_phase_2', 's_574683dc', 315, 0),
  (304217, '', 'conversation/qtqc_phase_2', 's_a489b2f6', 320, 0),
  (304218, '', 'conversation/qtqc_phase_2', 's_2a94bc85', 321, 0),
  (304219, '', 'conversation/qtqc_phase_2', 's_ca02afa6', 322, 0),
  (304220, '', 'conversation/qtqc_phase_2', 's_87a5e151', 323, 0),
  (304221, '', 'conversation/qtqc_phase_2', 's_36cd5966', 324, 0),
  (304222, '', 'conversation/qtqc_phase_2', 's_574683dc', 325, 0),
  (304223, '', 'conversation/qtqc_phase_3', 's_cbc4b5f7', 301, 2),
  (304224, '', 'conversation/qtqc_phase_3', 's_5f230d28', 302, 3),
  (304225, '', 'conversation/qtqc_phase_3', 's_c266e38f', 0, 30),
  (304226, '', 'conversation/qtqc_phase_3', 's_2ce1f012', 303, 4),
  (304227, '', 'conversation/qtqc_phase_3', 's_adcf90d8', 0, 8),
  (304228, '', 'conversation/qtqc_phase_3', 's_20141151', 0, 9),
  (304229, '', 'conversation/qtqc_phase_3', 's_ff02a401', 305, 0),
  (304230, '', 'conversation/qtqc_phase_3', 's_39019ea3', 0, 31),
  (304231, '', 'conversation/qtqc_phase_3', 's_c57c793', 0, 32),
  (304232, '', 'conversation/qtqc_phase_3', 's_a489b2f6', 310, 0),
  (304233, '', 'conversation/qtqc_phase_3', 's_f580c83d', 311, 0),
  (304234, '', 'conversation/qtqc_phase_3', 's_b200fa3f', 312, 0),
  (304235, '', 'conversation/qtqc_phase_3', 's_c61bebb1', 313, 0),
  (304236, '', 'conversation/qtqc_phase_3', 's_75024256', 314, 0),
  (304237, '', 'conversation/qtqc_phase_3', 's_10aecfa1', 315, 0),
  (304238, '', 'conversation/qtqc_phase_3', 's_1ccf69c4', 316, 0),
  (304239, '', 'conversation/qtqc_phase_3', 's_e9fef768', 317, 0),
  (304240, '', 'conversation/qtqc_phase_3', 's_a489b2f6', 320, 0),
  (304241, '', 'conversation/qtqc_phase_3', 's_f580c83d', 321, 0),
  (304242, '', 'conversation/qtqc_phase_3', 's_b200fa3f', 322, 0),
  (304243, '', 'conversation/qtqc_phase_3', 's_c61bebb1', 323, 0),
  (304244, '', 'conversation/qtqc_phase_3', 's_75024256', 324, 0),
  (304245, '', 'conversation/qtqc_phase_3', 's_10aecfa1', 325, 0),
  (304246, '', 'conversation/qtqc_phase_3', 's_1ccf69c4', 326, 0),
  (304247, '', 'conversation/qtqc_phase_3', 's_e9fef768', 327, 0),
  (304248, '', 'conversation/combat_quest_p3', 's_43c7c81c', 0, 2),
  (304249, '', 'conversation/combat_quest_p3', 's_ab0e6060', 0, 13),
  (304250, '', 'conversation/combat_quest_p3', 's_a48b66a0', 0, 3),
  (304251, '', 'conversation/combat_quest_p3', 's_5604a3fb', 0, 12),
  (304252, '', 'conversation/combat_quest_p3', 's_52917b0d', 301, 4),
  (304253, '', 'conversation/combat_quest_p3', 's_6c565018', 0, 12),
  (304254, '', 'conversation/combat_quest_p3', 's_527934ce', 0, 5),
  (304255, '', 'conversation/combat_quest_p3', 's_8767a129', 0, 7),
  (304256, '', 'conversation/combat_quest_p3', 's_dd3cd5d7', 0, 6),
  (304257, '', 'conversation/combat_quest_p3', 's_206a4b9b', 0, 13),
  (304258, '', 'conversation/combat_quest_p3', 's_de9f3fb3', 0, 8),
  (304259, '', 'conversation/combat_quest_p3', 's_9bd673a6', 0, 9),
  (304260, '', 'conversation/combat_quest_p3', 's_d403b674', 302, 11),
  (304261, '', 'conversation/combat_quest_p3', 's_5d6c3f37', 303, 14),
  (304262, '', 'conversation/combat_quest_p3', 's_f3864fa4', 0, 4),
  (304263, '', 'conversation/defend_the_village', 's_6e8bed18', 301, 2),
  (304264, '', 'conversation/defend_the_village', 's_95fe56b2', 302, 2),
  (304265, '', 'conversation/defend_the_village', 's_64cad97c', 0, 9),
  (304266, '', 'conversation/defend_the_village', 's_c382b2d0', 0, 3),
  (304267, '', 'conversation/defend_the_village', 's_a30c1a53', 303, 6),
  (304268, '', 'conversation/defend_the_village', 's_f9a0517', 303, 6),
  (304269, '', 'conversation/defend_the_village', 's_ed6ed8a4', 0, 4),
  (304270, '', 'conversation/defend_the_village', 's_2b2d70cd', 0, 5),
  (304271, '', 'conversation/fs_combat_healing_quest', 's_8fddaea0', 0, 2),
  (304272, '', 'conversation/fs_combat_healing_quest', 's_d4d1a11f', 0, 3),
  (304273, '', 'conversation/fs_combat_healing_quest', 's_25b83816', 301, 4),
  (304274, '', 'conversation/fs_combat_healing_quest', 's_5d4f7fdb', 0, 5),
  (304275, '', 'conversation/fs_combat_healing_quest', 's_67e6df55', 0, 7),
  (304276, '', 'conversation/fs_combat_healing_quest', 's_aa2e6c00', 302, 10),
  (304277, '', 'conversation/fs_combat_healing_quest', 's_2e7fd1c', 0, 11),
  (304278, '', 'conversation/fs_phase4_chief_engineer', 's_59f5cee6', 0, 2),
  (304279, '', 'conversation/fs_phase4_chief_engineer', 's_eac5593c', 0, 12),
  (304280, '', 'conversation/fs_phase4_chief_engineer', 's_61fa9d29', 0, 3),
  (304281, '', 'conversation/fs_phase4_chief_engineer', 's_94925b50', 0, 12),
  (304282, '', 'conversation/fs_phase4_chief_engineer', 's_7f1492c', 0, 4),
  (304283, '', 'conversation/fs_phase4_chief_engineer', 's_a69082f1', 0, 12),
  (304284, '', 'conversation/fs_phase4_chief_engineer', 's_8e1d9e8a', 301, 5),
  (304285, '', 'conversation/fs_phase4_chief_engineer', 's_85cf8e18', 0, 13),
  (304286, '', 'conversation/fs_phase4_chief_engineer', 's_f75c2f80', 302, 6),
  (304287, '', 'conversation/fs_phase4_chief_engineer', 's_7f1e8a0c', 303, 6),
  (304288, '', 'conversation/fs_phase4_chief_engineer', 's_59f634d7', 304, 6),
  (304289, '', 'conversation/fs_phase4_chief_engineer', 's_69b44245', 0, 7),
  (304290, '', 'conversation/fs_phase4_chief_engineer', 's_a2e520b8', 0, 9),
  (304291, '', 'conversation/fs_phase4_chief_engineer', 's_c7baf80c', 0, 14),
  (304292, '', 'conversation/fs_phase4_chief_engineer', 's_bab2829b', 0, 15),
  (304293, '', 'conversation/fs_phase4_chief_engineer', 's_7496bddd', 0, 16),
  (304294, '', 'conversation/fs_phase4_chief_engineer', 's_e3e36f42', 305, 10),
  (304295, '', 'conversation/fs_phase4_chief_engineer', 's_5542b04b', 0, 7),
  (304296, '', 'conversation/fs_phase4_chief_engineer', 's_121666b3', 306, 17),
  (304297, '', 'conversation/fs_phase4_chief_engineer', 's_4294034a', 0, 18),
  (304298, '', 'conversation/fs_phase4_chief_engineer', 's_4136c2df', 307, 19),
  (304299, '', 'conversation/fs_phase4_chief_engineer', 's_6516bd5a', 307, 19),
  (304300, '', 'conversation/fs_phase4_chief_engineer', 's_ff872480', 301, 5),
  (304301, '', 'conversation/fs_phase4_chief_engineer', 's_174ddced', 0, 12),
  (304302, '', 'conversation/fs_gadget_specialist', 's_79fe19ed', 0, 2),
  (304303, '', 'conversation/fs_gadget_specialist', 's_5542b04b', 0, 12),
  (304304, '', 'conversation/fs_gadget_specialist', 's_85bd3ae2', 0, 3),
  (304305, '', 'conversation/fs_gadget_specialist', 's_55082d0b', 0, 11),
  (304306, '', 'conversation/fs_gadget_specialist', 's_a1dd9b9e', 0, 4),
  (304307, '', 'conversation/fs_gadget_specialist', 's_be1b8c5a', 0, 5),
  (304308, '', 'conversation/fs_gadget_specialist', 's_4d7434d2', 0, 10),
  (304309, '', 'conversation/fs_gadget_specialist', 's_fff0f4f2', 0, 6),
  (304310, '', 'conversation/fs_gadget_specialist', 's_46bdeee4', 0, 10),
  (304311, '', 'conversation/fs_gadget_specialist', 's_b9f237f', 0, 7),
  (304312, '', 'conversation/fs_gadget_specialist', 's_a8749106', 301, 8),
  (304313, '', 'conversation/fs_gadget_specialist', 's_8fe6a678', 0, 9),
  (304314, '', 'conversation/fs_gadget_specialist', 's_c7baf80c', 0, 17),
  (304315, '', 'conversation/fs_gadget_specialist', 's_bab2829b', 0, 18),
  (304316, '', 'conversation/fs_gadget_specialist', 's_7f396fce', 0, 19),
  (304317, '', 'conversation/fs_gadget_specialist', 's_b867b2e4', 0, 20),
  (304318, '', 'conversation/fs_gadget_specialist', 's_fe739220', 0, 21),
  (304319, '', 'conversation/quharek_phase_4', 's_30920b89', 0, 2),
  (304320, '', 'conversation/quharek_phase_4', 's_c9211a00', 0, 3),
  (304321, '', 'conversation/quharek_phase_4', 's_8a61b230', 0, 4),
  (304322, '', 'conversation/quharek_phase_4', 's_46847c8d', 0, 5),
  (304323, '', 'conversation/quharek_phase_4', 's_f3f4fde4', 0, 6),
  (304324, '', 'conversation/fs_village_convo3_m', 's_ce4f7c2b', 0, 2),
  (304325, '', 'conversation/fs_village_convo3_m', 's_351f9414', 0, 3),
  (304326, '', 'conversation/fs_village_convo3_m', 's_29e5bb06', 0, 12),
  (304327, '', 'conversation/fs_village_convo3_m', 's_f7ae6df2', 0, 11),
  (304328, '', 'conversation/fs_village_convo3_m', 's_30d6ee6', 0, 4),
  (304329, '', 'conversation/fs_village_convo3_m', 's_76a2d8f9', 0, 5),
  (304330, '', 'conversation/fs_village_convo3_m', 's_2b466883', 0, 6),
  (304331, '', 'conversation/fs_village_convo3_m', 's_da63f16c', 0, 7),
  (304332, '', 'conversation/fs_village_convo3_m', 's_d3683f06', 0, 8),
  (304333, '', 'conversation/fs_village_convo3_m', 's_cf2480fb', 0, 9),
  (304334, '', 'conversation/fs_village_convo3_m', 's_d652c1bf', 0, 10),
  (304335, '', 'conversation/fs_village_convo3_m', 's_538ba7a9', 0, 11),
  (304336, '', 'conversation/fs_village_convo3_m', 's_e14b17f4', 0, 8),
  (304337, '', 'conversation/fs_village_convo3_m', 's_21fd07e3', 0, 10),
  (304338, '', 'conversation/fs_village_convo3_m', 's_e1ee18d4', 0, 12),
  (304339, '', 'conversation/fs_village_convo4_f', 's_34b7d87e', 0, 2),
  (304340, '', 'conversation/fs_village_convo4_f', 's_3f5944d5', 0, 3),
  (304341, '', 'conversation/fs_village_convo5_f', 's_f8f7c983', 0, 2),
  (304342, '', 'conversation/fs_village_convo5_f', 's_f4998e85', 0, 3),
  (304343, '', 'conversation/fs_village_convo5_f', 's_e6772f13', 0, 4),
  (304344, '', 'conversation/fs_village_convo5_f', 's_5f65644b', 0, 5),
  (304345, '', 'conversation/fs_village_convo5_f', 's_409c13d6', 0, 9),
  (304346, '', 'conversation/fs_village_convo5_f', 's_66242968', 0, 10),
  (304347, '', 'conversation/fs_village_convo5_f', 's_1aebf838', 0, 11),
  (304348, '', 'conversation/fs_village_convo5_f', 's_5f65644b', 0, 6),
  (304349, '', 'conversation/fs_village_convo5_f', 's_6bbd64da', 0, 7),
  (304350, '', 'conversation/fs_village_convo5_f', 's_71d67ffc', 0, 8),
  (304351, '', 'conversation/fs_village_convo5_f', 's_c4ca664e', 0, 12),
  (304352, '', 'conversation/fs_village_convo5_f', 's_126e325b', 0, 13),
  (304353, '', 'conversation/fs_village_convo5_f', 's_f04bc948', 0, 14),
  (304354, '', 'conversation/fs_village_convo5_f', 's_98eb2667', 0, 15),
  (304355, '', 'conversation/fs_village_convo5_f', 's_63df3a78', 0, 16),
  (304356, '', 'conversation/fs_village_convo5_f', 's_3b00b466', 0, 17),
  (304357, '', 'conversation/fs_village_convo6_m', 's_564850b4', 0, 2),
  (304358, '', 'conversation/fs_village_convo6_m', 's_8ce975f3', 0, 3),
  (304359, '', 'conversation/fs_village_convo6_m', 's_f39a113e', 0, 4),
  (304360, '', 'conversation/fs_village_convo6_m', 's_223add4d', 0, 5),
  (304361, '', 'conversation/fs_village_convo6_m', 's_bf977dc7', 0, 6),
  (304362, '', 'conversation/fs_village_convo6_m', 's_60109f4d', 0, 7),
  (304363, '', 'conversation/fs_village_convo6_m', 's_9cb8cd84', 0, 8),
  (304364, '', 'conversation/fs_village_convo6_m', 's_a3809553', 0, 9),
  (304365, '', 'conversation/fs_village_convo6_m', 's_abaeae10', 0, 10),
  (304366, '', 'conversation/fs_village_convo6_m', 's_cd1f47c5', 0, 11),
  (304367, '', 'conversation/fs_village_convo6_m', 's_34f24948', 0, 12),
  (304368, '', 'conversation/fs_village_convo6_m', 's_9d65b97c', 0, 12),
  (304369, '', 'conversation/fs_village_convo7', 's_2c9520b6', 0, 2),
  (304370, '', 'conversation/fs_village_convo7', 's_c7fdb62e', 0, 3),
  (304371, '', 'conversation/fs_village_convo7', 's_52cf32e2', 0, 4),
  (304372, '', 'conversation/fs_village_convo7', 's_a232b8a1', 0, 5),
  (304373, '', 'conversation/fs_village_convo7', 's_ecdfe4b4', 0, 6),
  (304374, '', 'conversation/fs_village_convo7', 's_c031923', 0, 7),
  (304375, '', 'conversation/fs_village_convo7', 's_af8eece8', 0, 7),
  (304376, '', 'conversation/fs_village_convo7', 's_e00ac98e', 0, 8),
  (304377, '', 'conversation/fs_village_convo7', 's_9f2c88cd', 0, 9),
  (304378, '', 'conversation/fs_village_convo7', 's_76887815', 0, 11),
  (304379, '', 'conversation/fs_village_convo7', 's_77e48d5b', 0, 10),
  (304380, '', 'conversation/fs_village_convo7', 's_1bb44cf9', 0, 10);

INSERT IGNORE INTO conversation_option_batches (id, option_id) VALUES
  (304001, 304001),
  (304001, 304002),
  (304002, 304003),
  (304002, 304004),
  (304003, 304005),
  (304003, 304006),
  (304004, 304005),
  (304004, 304006),
  (304005, 304007),
  (304005, 304008),
  (304005, 304009),
  (304006, 304008),
  (304006, 304009),
  (304007, 304007),
  (304007, 304010),
  (304008, 304011),
  (304009, 304012),
  (304009, 304013),
  (304010, 304014),
  (304010, 304015),
  (304010, 304016),
  (304011, 304017),
  (304011, 304018),
  (304011, 304019),
  (304011, 304020),
  (304012, 304021),
  (304012, 304018),
  (304013, 304022),
  (304013, 304023),
  (304014, 304018),
  (304014, 304023),
  (304015, 304024),
  (304015, 304025),
  (304015, 304026),
  (304015, 304027),
  (304016, 304028),
  (304016, 304026),
  (304016, 304027),
  (304017, 304029),
  (304018, 304030),
  (304018, 304031),
  (304018, 304032),
  (304019, 304033),
  (304020, 304034),
  (304020, 304035),
  (304020, 304036),
  (304021, 304037),
  (304021, 304038),
  (304021, 304034),
  (304022, 304039),
  (304023, 304038),
  (304023, 304034),
  (304024, 304040),
  (304024, 304041),
  (304024, 304042),
  (304024, 304043),
  (304025, 304042),
  (304025, 304044),
  (304026, 304042),
  (304026, 304044),
  (304027, 304045),
  (304027, 304046),
  (304027, 304047),
  (304028, 304048),
  (304028, 304044),
  (304029, 304049),
  (304029, 304050),
  (304029, 304051),
  (304029, 304052),
  (304030, 304053),
  (304030, 304054),
  (304031, 304053),
  (304032, 304055),
  (304032, 304056),
  (304032, 304057),
  (304032, 304058),
  (304033, 304059),
  (304033, 304060),
  (304033, 304061),
  (304033, 304062),
  (304033, 304063),
  (304033, 304064),
  (304034, 304065),
  (304034, 304066),
  (304035, 304067),
  (304036, 304068),
  (304036, 304069),
  (304037, 304070),
  (304037, 304071),
  (304038, 304072),
  (304038, 304073),
  (304039, 304074),
  (304039, 304073),
  (304040, 304075),
  (304041, 304074),
  (304042, 304076),
  (304042, 304077),
  (304043, 304078),
  (304043, 304079),
  (304044, 304080),
  (304044, 304081),
  (304044, 304082),
  (304045, 304083),
  (304045, 304084),
  (304046, 304080),
  (304046, 304085),
  (304047, 304086),
  (304047, 304087),
  (304047, 304088),
  (304048, 304089),
  (304048, 304090),
  (304049, 304091),
  (304049, 304092),
  (304050, 304093),
  (304050, 304094),
  (304051, 304095),
  (304052, 304096),
  (304052, 304097),
  (304053, 304098),
  (304053, 304099),
  (304054, 304100),
  (304054, 304101),
  (304055, 304102),
  (304055, 304103),
  (304056, 304104),
  (304056, 304105),
  (304057, 304106),
  (304057, 304107),
  (304058, 304095),
  (304058, 304108),
  (304059, 304109),
  (304059, 304110),
  (304060, 304111),
  (304060, 304112),
  (304061, 304113),
  (304061, 304114),
  (304062, 304115),
  (304062, 304116),
  (304063, 304117),
  (304064, 304118),
  (304064, 304119),
  (304065, 304118),
  (304065, 304119),
  (304066, 304120),
  (304066, 304121),
  (304067, 304122),
  (304068, 304123),
  (304069, 304124),
  (304070, 304125),
  (304070, 304126),
  (304071, 304127),
  (304071, 304128),
  (304072, 304129),
  (304072, 304130),
  (304073, 304131),
  (304073, 304132),
  (304074, 304133),
  (304074, 304132),
  (304075, 304134),
  (304076, 304135),
  (304077, 304136),
  (304078, 304137),
  (304078, 304138),
  (304079, 304139),
  (304079, 304138),
  (304080, 304140),
  (304080, 304141),
  (304081, 304142),
  (304081, 304143),
  (304082, 304142),
  (304082, 304143),
  (304083, 304142),
  (304083, 304143),
  (304084, 304142),
  (304084, 304143),
  (304085, 304142),
  (304085, 304143),
  (304086, 304142),
  (304086, 304143),
  (304087, 304142),
  (304087, 304143),
  (304088, 304144),
  (304088, 304145),
  (304089, 304146),
  (304089, 304145),
  (304090, 304147),
  (304090, 304148),
  (304091, 304149),
  (304091, 304150),
  (304092, 304149),
  (304092, 304150),
  (304093, 304149),
  (304093, 304150),
  (304094, 304149),
  (304094, 304150),
  (304095, 304149),
  (304095, 304150),
  (304096, 304149),
  (304096, 304150),
  (304097, 304149),
  (304097, 304150),
  (304098, 304151),
  (304098, 304152),
  (304099, 304153),
  (304099, 304152),
  (304100, 304154),
  (304100, 304152),
  (304101, 304155),
  (304101, 304152),
  (304102, 304155),
  (304102, 304152),
  (304103, 304156),
  (304103, 304157),
  (304104, 304158),
  (304104, 304159),
  (304105, 304160),
  (304105, 304161),
  (304106, 304157),
  (304107, 304157),
  (304108, 304162),
  (304108, 304163),
  (304108, 304164),
  (304109, 304165),
  (304109, 304166),
  (304109, 304167),
  (304109, 304168),
  (304109, 304169),
  (304109, 304170),
  (304110, 304171),
  (304110, 304172),
  (304110, 304173),
  (304110, 304174),
  (304110, 304175),
  (304110, 304176),
  (304111, 304177),
  (304111, 304178),
  (304112, 304179),
  (304112, 304180),
  (304113, 304181),
  (304113, 304182),
  (304114, 304178),
  (304115, 304178),
  (304116, 304183),
  (304116, 304184),
  (304116, 304185),
  (304117, 304186),
  (304117, 304187),
  (304117, 304188),
  (304117, 304189),
  (304117, 304190),
  (304117, 304191),
  (304117, 304192),
  (304117, 304193),
  (304118, 304194),
  (304118, 304195),
  (304118, 304196),
  (304118, 304197),
  (304118, 304198),
  (304118, 304199),
  (304118, 304200),
  (304118, 304201),
  (304119, 304202),
  (304119, 304203),
  (304119, 304204),
  (304119, 304205),
  (304119, 304206),
  (304120, 304207),
  (304121, 304208),
  (304121, 304209),
  (304121, 304210),
  (304122, 304211),
  (304122, 304212),
  (304122, 304213),
  (304122, 304214),
  (304122, 304215),
  (304122, 304216),
  (304123, 304217),
  (304123, 304218),
  (304123, 304219),
  (304123, 304220),
  (304123, 304221),
  (304123, 304222),
  (304124, 304223),
  (304124, 304224),
  (304124, 304225),
  (304124, 304226),
  (304124, 304227),
  (304125, 304228),
  (304126, 304229),
  (304126, 304230),
  (304126, 304231),
  (304127, 304232),
  (304127, 304233),
  (304127, 304234),
  (304127, 304235),
  (304127, 304236),
  (304127, 304237),
  (304127, 304238),
  (304127, 304239),
  (304128, 304240),
  (304128, 304241),
  (304128, 304242),
  (304128, 304243),
  (304128, 304244),
  (304128, 304245),
  (304128, 304246),
  (304128, 304247),
  (304129, 304248),
  (304129, 304249),
  (304130, 304250),
  (304130, 304251),
  (304131, 304252),
  (304131, 304253),
  (304132, 304254),
  (304132, 304255),
  (304133, 304256),
  (304133, 304255),
  (304134, 304255),
  (304134, 304257),
  (304135, 304258),
  (304135, 304259),
  (304136, 304259),
  (304136, 304257),
  (304137, 304258),
  (304137, 304257),
  (304138, 304260),
  (304138, 304261),
  (304138, 304262),
  (304138, 304257),
  (304139, 304263),
  (304139, 304264),
  (304139, 304265),
  (304140, 304266),
  (304140, 304267),
  (304141, 304268),
  (304141, 304269),
  (304142, 304267),
  (304142, 304270),
  (304143, 304271),
  (304143, 304272),
  (304144, 304273),
  (304144, 304274),
  (304145, 304275),
  (304146, 304276),
  (304146, 304277),
  (304147, 304278),
  (304147, 304279),
  (304148, 304280),
  (304148, 304281),
  (304149, 304282),
  (304149, 304283),
  (304150, 304284),
  (304150, 304285),
  (304151, 304286),
  (304151, 304287),
  (304151, 304288),
  (304151, 304289),
  (304152, 304290),
  (304152, 304291),
  (304152, 304292),
  (304152, 304293),
  (304152, 304294),
  (304152, 304295),
  (304153, 304286),
  (304153, 304287),
  (304153, 304288),
  (304154, 304296),
  (304154, 304297),
  (304155, 304298),
  (304156, 304299),
  (304157, 304300),
  (304157, 304301),
  (304158, 304302),
  (304158, 304303),
  (304159, 304304),
  (304159, 304305),
  (304160, 304306),
  (304161, 304307),
  (304161, 304308),
  (304162, 304309),
  (304162, 304310),
  (304163, 304311),
  (304164, 304312),
  (304164, 304313),
  (304165, 304312),
  (304165, 304313),
  (304166, 304314),
  (304166, 304315),
  (304166, 304316),
  (304166, 304317),
  (304166, 304318),
  (304166, 304303),
  (304167, 304319),
  (304167, 304320),
  (304168, 304321),
  (304168, 304322),
  (304168, 304320),
  (304169, 304323),
  (304170, 304324),
  (304170, 304325),
  (304170, 304326),
  (304171, 304327),
  (304171, 304325),
  (304172, 304328),
  (304172, 304329),
  (304173, 304330),
  (304173, 304331),
  (304174, 304332),
  (304174, 304333),
  (304175, 304334),
  (304175, 304335),
  (304176, 304336),
  (304176, 304337),
  (304177, 304338),
  (304178, 304339),
  (304178, 304340),
  (304179, 304341),
  (304179, 304342),
  (304179, 304343),
  (304179, 304344),
  (304180, 304345),
  (304180, 304346),
  (304181, 304347),
  (304181, 304348),
  (304182, 304349),
  (304182, 304350),
  (304183, 304351),
  (304183, 304350),
  (304184, 304352),
  (304184, 304353),
  (304185, 304354),
  (304185, 304355),
  (304186, 304356),
  (304187, 304357),
  (304187, 304358),
  (304187, 304359),
  (304188, 304360),
  (304188, 304361),
  (304189, 304362),
  (304189, 304363),
  (304190, 304364),
  (304190, 304365),
  (304191, 304366),
  (304192, 304366),
  (304193, 304367),
  (304193, 304368),
  (304194, 304369),
  (304194, 304370),
  (304194, 304371),
  (304195, 304371),
  (304195, 304370),
  (304196, 304372),
  (304196, 304373),
  (304197, 304374),
  (304197, 304375),
  (304198, 304373),
  (304199, 304376),
  (304200, 304377),
  (304200, 304378),
  (304201, 304379),
  (304201, 304380);

INSERT IGNORE INTO conversation_pages (conversation_id, page, customText, stfFile, stfVariable, option_batch, animation) VALUES
  (2811, 1, '', 'conversation/fs_intro_oldman_initial', 's_de9da426', 304001, 0),
  (2811, 2, '', 'conversation/fs_intro_oldman_initial', 's_7f8604a5', 304002, 0),
  (2811, 3, '', 'conversation/fs_intro_oldman_initial', 's_cf55fe01', 304003, 0),
  (2811, 4, '', 'conversation/fs_intro_oldman_initial', 's_eb24a286', 304004, 0),
  (2811, 5, '', 'conversation/fs_intro_oldman_initial', 's_3aab754', 0, 0),
  (2811, 6, '', 'conversation/fs_intro_oldman_initial', 's_419f8694', 0, 0),
  (2811, 7, '', 'conversation/fs_intro_oldman_initial', 's_83e20fb8', 0, 0),
  (2811, 8, '', 'conversation/fs_intro_oldman_initial', 's_c7146ea8', 0, 0),
  (2811, 10, '', 'conversation/fs_intro_oldman_initial', 's_958f442', 304005, 0),
  (2811, 11, '', 'conversation/fs_intro_oldman_initial', 's_31a054f9', 304006, 0),
  (2811, 12, '', 'conversation/fs_intro_oldman_initial', 's_f5c5ace0', 0, 0),
  (2811, 13, '', 'conversation/fs_intro_oldman_initial', 's_383079e', 304007, 0),
  (2811, 14, '', 'conversation/fs_intro_oldman_initial', 's_ac22e1a3', 0, 0),
  (2812, 1, '', 'conversation/fs_woman', 's_b46f1e5e', 304008, 0),
  (2812, 2, '', 'conversation/fs_woman', 's_c76aeb53', 0, 0),
  (2812, 3, '', 'conversation/fs_woman', 's_e87eb378', 0, 0),
  (2813, 1, '', 'conversation/village_elder', 's_688b65', 304009, 0),
  (2813, 2, '', 'conversation/village_elder', 's_4dfe3937', 304010, 0),
  (2813, 3, '', 'conversation/village_elder', 's_7d804cc7', 0, 0),
  (2813, 4, '', 'conversation/village_elder', 's_ba08eb80', 0, 0),
  (2813, 5, '', 'conversation/village_elder', 's_7f56b89c', 0, 0),
  (2813, 90, '', 'conversation/village_elder', 's_199fe2af', 0, 0),
  (2813, 91, '', 'conversation/village_elder', 's_bdd3bae5', 0, 0),
  (2814, 1, '', 'conversation/village_elder_1', 's_72752682', 304011, 0),
  (2814, 2, '', 'conversation/village_elder_1', 's_9ce75ab2', 304012, 0),
  (2814, 3, '', 'conversation/village_elder_1', 's_455d6edc', 304013, 0),
  (2814, 4, '', 'conversation/village_elder_1', 's_b6101821', 304014, 0),
  (2814, 5, '', 'conversation/village_elder_1', 's_f0d5416', 304015, 0),
  (2814, 6, '', 'conversation/village_elder_1', 's_ded598ce', 304016, 0),
  (2814, 7, '', 'conversation/village_elder_1', 's_ab969608', 0, 0),
  (2814, 8, '', 'conversation/village_elder_1', 's_47f6c42', 0, 0),
  (2814, 9, '', 'conversation/village_elder_1', 's_7587a16a', 0, 0),
  (2814, 10, '', 'conversation/village_elder_1', 's_959b429b', 304017, 0),
  (2814, 11, '', 'conversation/village_elder_1', 's_43fe619a', 0, 0),
  (2814, 90, '', 'conversation/village_elder_1', 's_199fe2af', 0, 0),
  (2814, 91, '', 'conversation/village_elder_1', 's_bdd3bae5', 0, 0),
  (2815, 1, '', 'conversation/village_elder_2', 's_5d7558d4', 304018, 0),
  (2815, 2, '', 'conversation/village_elder_2', 's_96bf47c1', 304019, 0),
  (2815, 3, '', 'conversation/village_elder_2', 's_bd4cef4a', 304020, 0),
  (2815, 4, '', 'conversation/village_elder_2', 's_c3add11e', 304021, 0),
  (2815, 5, '', 'conversation/village_elder_2', 's_c8f614a1', 304022, 0),
  (2815, 6, '', 'conversation/village_elder_2', 's_1414eb3a', 304023, 0),
  (2815, 7, '', 'conversation/village_elder_2', 's_70a99316', 0, 0),
  (2815, 8, '', 'conversation/village_elder_2', 's_57c6f33', 0, 0),
  (2815, 9, '', 'conversation/village_elder_2', 's_a601e626', 0, 0),
  (2815, 10, '', 'conversation/village_elder_2', 's_7471e00a', 0, 0),
  (2815, 90, '', 'conversation/village_elder_2', 's_199fe2af', 0, 0),
  (2815, 91, '', 'conversation/village_elder_2', 's_bdd3bae5', 0, 0),
  (2816, 1, '', 'conversation/village_elder_3', 's_b77f095d', 304024, 0),
  (2816, 2, '', 'conversation/village_elder_3', 's_cc50daed', 304025, 0),
  (2816, 3, '', 'conversation/village_elder_3', 's_4d973713', 304026, 0),
  (2816, 4, '', 'conversation/village_elder_3', 's_893aaeea', 304027, 0),
  (2816, 5, '', 'conversation/village_elder_3', 's_f5d9b5d4', 304028, 0),
  (2816, 6, '', 'conversation/village_elder_3', 's_6acff81', 0, 0),
  (2816, 7, '', 'conversation/village_elder_3', 's_ac2de13b', 0, 0),
  (2816, 8, '', 'conversation/village_elder_3', 's_abd57d77', 0, 0),
  (2816, 9, '', 'conversation/village_elder_3', 's_efa47d4e', 0, 0),
  (2816, 90, '', 'conversation/village_elder_3', 's_199fe2af', 0, 0),
  (2816, 91, '', 'conversation/village_elder_3', 's_bdd3bae5', 0, 0),
  (2817, 1, '', 'conversation/village_elder_4', 's_8aa931e3', 304029, 0),
  (2817, 2, '', 'conversation/village_elder_4', 's_d1431da3', 304030, 0),
  (2817, 3, '', 'conversation/village_elder_4', 's_448b67d0', 304031, 0),
  (2817, 4, '', 'conversation/village_elder_4', 's_12b92ec4', 304032, 0),
  (2817, 5, '', 'conversation/village_elder_4', 's_8c109ae0', 0, 0),
  (2817, 6, '', 'conversation/village_elder_4', 's_48fd623', 0, 0),
  (2817, 7, '', 'conversation/village_elder_4', 's_ae755ac3', 0, 0),
  (2817, 8, '', 'conversation/village_elder_4', 's_e0741a0c', 0, 0),
  (2817, 90, '', 'conversation/village_elder_4', 's_199fe2af', 0, 0),
  (2817, 91, '', 'conversation/village_elder_4', 's_bdd3bae5', 0, 0),
  (2818, 1, '', 'conversation/fs_experience_converter', 's_962f82a6', 304033, 0),
  (2818, 2, '', 'conversation/fs_experience_converter', 's_37fbfae6', 0, 0),
  (2818, 3, '', 'conversation/fs_experience_converter', 's_433c2a58', 0, 0),
  (2818, 4, '', 'conversation/fs_experience_converter', 's_7542cfea', 0, 0),
  (2818, 5, '', 'conversation/fs_experience_converter', 's_7abe0196', 0, 0),
  (2819, 1, '', 'skill_teacher', 'trainer_fs', 304034, 0),
  (2819, 2, '', 'skill_teacher', 'msg2_1', 0, 0),
  (2819, 3, '', 'skill_teacher', 'msg2_2', 0, 0),
  (2819, 4, '', 'skill_teacher', 'error_empty_category', 304035, 0),
  (2819, 5, '', 'skill_teacher', 'no_qualify', 0, 0),
  (2820, 1, '', 'conversation/fs_patrol_quest_start', 's_b76cc5ed', 304036, 0),
  (2820, 2, '', 'conversation/fs_patrol_quest_start', 's_2248d7ad', 304037, 0),
  (2820, 3, '', 'conversation/fs_patrol_quest_start', 's_9ec72704', 0, 0),
  (2820, 4, '', 'conversation/fs_patrol_quest_start', 's_e0c9cc07', 0, 0),
  (2820, 5, '', 'conversation/fs_patrol_quest_start', 's_1485495', 0, 0),
  (2820, 6, '', 'conversation/fs_patrol_quest_start', 's_9e38953b', 304038, 0),
  (2820, 7, '', 'conversation/fs_patrol_quest_start', 's_cbbe47bb', 304039, 0),
  (2820, 8, '', 'conversation/fs_patrol_quest_start', 's_649f5207', 0, 0),
  (2820, 9, '', 'conversation/fs_patrol_quest_start', 's_61dc9e2d', 0, 0),
  (2820, 10, '', 'conversation/fs_patrol_quest_start', 's_4b5df4f5', 304040, 0),
  (2820, 11, '', 'conversation/fs_patrol_quest_start', 's_1b5216d5', 0, 0),
  (2820, 12, '', 'conversation/fs_patrol_quest_start', 's_2872b835', 0, 0),
  (2820, 13, '', 'conversation/fs_patrol_quest_start', 's_1f1e059', 0, 0),
  (2820, 14, '', 'conversation/fs_patrol_quest_start', 's_491ce1ad', 304041, 0),
  (2820, 15, '', 'conversation/fs_patrol_quest_start', 's_fb116507', 304042, 0),
  (2820, 16, '', 'conversation/fs_patrol_quest_start', 's_fa12949a', 0, 0),
  (2820, 17, '', 'conversation/fs_patrol_quest_start', 's_13f339fe', 0, 0),
  (2820, 18, '', 'conversation/fs_patrol_quest_start', 's_7d744b43', 0, 0),
  (2820, 19, '', 'conversation/fs_patrol_quest_start', 's_37871f01', 0, 0),
  (2820, 20, '', 'conversation/fs_patrol_quest_start', 's_5f2a0dac', 0, 0),
  (2820, 21, '', 'conversation/fs_patrol_quest_start', 's_ebd8c749', 0, 0),
  (2821, 1, '', 'conversation/village_whip', 's_74140308', 304043, 0),
  (2821, 2, '', 'conversation/village_whip', 's_40681425', 304044, 0),
  (2821, 3, '', 'conversation/village_whip', 's_e9a9130f', 304045, 0),
  (2821, 4, '', 'conversation/village_whip', 's_9359f893', 304046, 0),
  (2821, 5, '', 'conversation/village_whip', 's_dc8490a', 304047, 0),
  (2821, 6, '', 'conversation/village_whip', 's_8ccc4e47', 304048, 0),
  (2821, 7, '', 'conversation/village_whip', 's_7e76f08e', 304049, 0),
  (2821, 8, '', 'conversation/village_whip', 's_eefb2830', 304050, 0),
  (2821, 9, '', 'conversation/village_whip', 's_6bd93e78', 0, 0),
  (2821, 10, '', 'conversation/village_whip', 's_c2db6878', 0, 0),
  (2821, 11, '', 'conversation/village_whip', 's_3e543459', 0, 0),
  (2821, 12, '', 'conversation/village_whip', 's_ea9470bd', 304051, 0),
  (2821, 13, '', 'conversation/village_whip', 's_6862142d', 0, 0),
  (2821, 14, '', 'conversation/village_whip', 's_4d0a11ef', 0, 0),
  (2821, 15, '', 'conversation/village_whip', 's_ab0312ab', 0, 0),
  (2821, 16, '', 'conversation/village_whip', 's_ccc7b5db', 0, 0),
  (2821, 17, '', 'conversation/village_whip', 's_bfdaca25', 0, 0),
  (2821, 18, '', 'conversation/village_whip', 's_de007d6', 0, 0),
  (2821, 19, '', 'conversation/village_whip', 's_455e077f', 0, 0),
  (2821, 20, '', 'conversation/village_whip', 's_3c9eddca', 0, 0),
  (2821, 21, '', 'conversation/village_whip', 's_e46c2ff7', 0, 0),
  (2821, 22, '', 'conversation/village_whip', 's_32360540', 0, 0),
  (2821, 40, '', 'conversation/village_whip', 's_35ee8c91', 304052, 0),
  (2821, 41, '', 'conversation/village_whip', 's_550396aa', 304053, 0),
  (2821, 42, '', 'conversation/village_whip', 's_5d4ac8af', 304054, 0),
  (2821, 43, '', 'conversation/village_whip', 's_6fb14c74', 304055, 0),
  (2821, 44, '', 'conversation/village_whip', 's_e591b8a3', 304056, 0),
  (2821, 45, '', 'conversation/village_whip', 's_eefb2830', 304057, 0),
  (2821, 46, '', 'conversation/village_whip', 's_edfab808', 0, 0),
  (2821, 47, '', 'conversation/village_whip', 's_321d7941', 0, 0),
  (2821, 48, '', 'conversation/village_whip', 's_ed25aceb', 304058, 0),
  (2821, 49, '', 'conversation/village_whip', 's_cc5225b7', 0, 0),
  (2821, 50, '', 'conversation/village_whip', 's_e780d201', 0, 0),
  (2821, 51, '', 'conversation/village_whip', 's_af518049', 0, 0),
  (2821, 52, '', 'conversation/village_whip', 's_a984d976', 0, 0),
  (2821, 53, '', 'conversation/village_whip', 's_bfc5a85d', 0, 0),
  (2822, 1, '', 'conversation/fs_medic_puzzle_head_medic', 's_d46bb0c5', 304059, 0),
  (2822, 2, '', 'conversation/fs_medic_puzzle_head_medic', 's_1718c6ed', 304060, 0),
  (2822, 3, '', 'conversation/fs_medic_puzzle_head_medic', 's_db216f5', 0, 0),
  (2822, 4, '', 'conversation/fs_medic_puzzle_head_medic', 's_728f65ee', 304061, 0),
  (2822, 5, '', 'conversation/fs_medic_puzzle_head_medic', 's_94d417d1', 304062, 0),
  (2822, 6, '', 'conversation/fs_medic_puzzle_head_medic', 's_17db6d3c', 304063, 0),
  (2822, 7, '', 'conversation/fs_medic_puzzle_head_medic', 's_41e66cca', 0, 0),
  (2822, 8, '', 'conversation/fs_medic_puzzle_head_medic', 's_d08f8eb6', 0, 0),
  (2822, 9, '', 'conversation/fs_medic_puzzle_head_medic', 's_2fee0236', 0, 0),
  (2822, 10, '', 'conversation/fs_medic_puzzle_head_medic', 's_fc604056', 0, 0),
  (2822, 11, '', 'conversation/fs_medic_puzzle_head_medic', 's_ddb49891', 304064, 0),
  (2822, 12, '', 'conversation/fs_medic_puzzle_head_medic', 's_464f7bf4', 0, 0),
  (2822, 13, '', 'conversation/fs_medic_puzzle_head_medic', 's_bef6939f', 0, 0),
  (2822, 14, '', 'conversation/fs_medic_puzzle_head_medic', 's_a7afcfea', 0, 0),
  (2822, 15, '', 'conversation/fs_medic_puzzle_head_medic', 's_e15eb34d', 304065, 0),
  (2822, 16, '', 'conversation/fs_medic_puzzle_head_medic', 's_cc506105', 0, 0),
  (2822, 17, '', 'conversation/fs_medic_puzzle_head_medic', 's_3496f642', 0, 0),
  (2822, 18, '', 'conversation/fs_medic_puzzle_head_medic', 's_47a32bb0', 0, 0),
  (2822, 19, '', 'conversation/fs_medic_puzzle_head_medic', 's_8a54510d', 0, 0),
  (2822, 20, '', 'conversation/fs_medic_puzzle_head_medic', 's_3b984995', 0, 0),
  (2822, 21, '', 'conversation/fs_medic_puzzle_head_medic', 's_36b08dde', 0, 0),
  (2823, 1, '', 'conversation/fs_medic_puzzle_sick01', 's_95bc25f3', 304066, 0),
  (2823, 2, '', 'conversation/fs_medic_puzzle_sick01', 's_3904c58', 304067, 0),
  (2823, 3, '', 'conversation/fs_medic_puzzle_sick01', 's_1d567ce1', 0, 0),
  (2823, 4, '', 'conversation/fs_medic_puzzle_sick01', 's_bf4eec78', 304068, 0),
  (2823, 5, '', 'conversation/fs_medic_puzzle_sick01', 's_fa8f35d7', 304069, 0),
  (2823, 6, '', 'conversation/fs_medic_puzzle_sick01', 's_95a8553f', 0, 0),
  (2824, 1, '', 'conversation/village_quharek', 's_ebabb0f8', 304070, 0),
  (2824, 2, '', 'conversation/village_quharek', 's_b2dd509a', 304071, 0),
  (2824, 3, '', 'conversation/village_quharek', 's_5ec4a1e', 0, 0),
  (2824, 4, '', 'conversation/village_quharek', 's_9cdcc110', 304072, 0),
  (2824, 5, '', 'conversation/village_quharek', 's_8d878ba7', 0, 0),
  (2824, 6, '', 'conversation/village_quharek', 's_27808b0b', 304073, 0),
  (2824, 7, '', 'conversation/village_quharek', 's_52acc0', 0, 0),
  (2824, 8, '', 'conversation/village_quharek', 's_e26f0607', 304074, 0),
  (2824, 9, '', 'conversation/village_quharek', 's_1b7f8e6d', 0, 0),
  (2824, 10, '', 'conversation/village_quharek', 's_16cc0ae1', 0, 0),
  (2824, 11, '', 'conversation/village_quharek', 's_be3bc184', 0, 0),
  (2824, 12, '', 'conversation/village_quharek', 's_faf1fbe4', 0, 0),
  (2824, 13, '', 'conversation/village_quharek', 's_f1a421d', 0, 0),
  (2824, 14, '', 'conversation/village_quharek', 's_6a934b47', 0, 0),
  (2824, 15, '', 'conversation/village_quharek', 's_e05cc4d4', 0, 0),
  (2824, 16, '', 'conversation/village_quharek', 's_fae10418', 0, 0),
  (2825, 1, '', 'conversation/village_sarguillo_2', 's_ffe08b69', 304075, 0),
  (2825, 2, '', 'conversation/village_sarguillo_2', 's_1cf74704', 304076, 0),
  (2825, 3, '', 'conversation/village_sarguillo_2', 's_7c5b4636', 304077, 0),
  (2825, 4, '', 'conversation/village_sarguillo_2', 's_ee7d6b1f', 0, 0),
  (2826, 1, '', 'conversation/fs_quests_sad_conv', 's_b3f0b662', 304078, 0),
  (2826, 2, '', 'conversation/fs_quests_sad_conv', 's_bc39cbe0', 304079, 0),
  (2826, 3, '', 'conversation/fs_quests_sad_conv', 's_253d75eb', 0, 0),
  (2826, 4, '', 'conversation/fs_quests_sad_conv', 's_14c652fd', 304080, 0),
  (2826, 5, '', 'conversation/fs_quests_sad_conv', 's_f163f1df', 0, 0),
  (2826, 6, '', 'conversation/fs_quests_sad_conv', 's_71c49afd', 0, 0),
  (2826, 7, '', 'conversation/fs_quests_sad_conv', 's_86aa30ad', 0, 0),
  (2826, 8, '', 'conversation/fs_quests_sad_conv', 's_45e3060a', 0, 0),
  (2826, 9, '', 'conversation/fs_quests_sad_conv', 's_21cb22af', 0, 0),
  (2826, 10, '', 'conversation/fs_quests_sad_conv', 's_be2a8162', 0, 0),
  (2826, 11, '', 'conversation/fs_quests_sad_conv', 's_ce50d249', 0, 0),
  (2826, 12, '', 'conversation/fs_quests_sad_conv', 's_e874c8c5', 0, 0),
  (2826, 13, '', 'conversation/fs_quests_sad_conv', 's_23720024', 0, 0),
  (2826, 14, '', 'conversation/fs_quests_sad_conv', 's_ad5c1b56', 0, 0),
  (2826, 15, '', 'conversation/fs_quests_sad_conv', 's_a4ab4cd7', 0, 0),
  (2826, 22, '', 'conversation/fs_quests_sad_conv', 's_511b214d', 304081, 0),
  (2826, 23, '', 'conversation/fs_quests_sad_conv', 's_ceb13feb', 304082, 0),
  (2826, 24, '', 'conversation/fs_quests_sad_conv', 's_e549bc85', 304083, 0),
  (2826, 25, '', 'conversation/fs_quests_sad_conv', 's_ae82a454', 304084, 0),
  (2826, 26, '', 'conversation/fs_quests_sad_conv', 's_b1cf9ec4', 304085, 0),
  (2826, 27, '', 'conversation/fs_quests_sad_conv', 's_ace5dd74', 304086, 0),
  (2826, 28, '', 'conversation/fs_quests_sad_conv', 's_744e165e', 304087, 0),
  (2826, 16, '', 'conversation/fs_quests_sad_conv', 's_8903f2e3', 0, 0),
  (2827, 1, '', 'conversation/fs_quests_sad2_conv', 's_ec95030', 304088, 0),
  (2827, 2, '', 'conversation/fs_quests_sad2_conv', 's_1d03bd79', 304089, 0),
  (2827, 3, '', 'conversation/fs_quests_sad2_conv', 's_253d75eb', 0, 0),
  (2827, 4, '', 'conversation/fs_quests_sad2_conv', 's_b39e716', 304090, 0),
  (2827, 5, '', 'conversation/fs_quests_sad2_conv', 's_eabbdaa6', 0, 0),
  (2827, 6, '', 'conversation/fs_quests_sad2_conv', 's_5a1fb6b3', 0, 0),
  (2827, 7, '', 'conversation/fs_quests_sad2_conv', 's_86aa30ad', 0, 0),
  (2827, 8, '', 'conversation/fs_quests_sad2_conv', 's_45e3060a', 0, 0),
  (2827, 9, '', 'conversation/fs_quests_sad2_conv', 's_47d40828', 0, 0),
  (2827, 10, '', 'conversation/fs_quests_sad2_conv', 's_be2a8162', 0, 0),
  (2827, 11, '', 'conversation/fs_quests_sad2_conv', 's_ce50d249', 0, 0),
  (2827, 12, '', 'conversation/fs_quests_sad2_conv', 's_e874c8c5', 0, 0),
  (2827, 13, '', 'conversation/fs_quests_sad2_conv', 's_23720024', 0, 0),
  (2827, 14, '', 'conversation/fs_quests_sad2_conv', 's_ad5c1b56', 0, 0),
  (2827, 15, '', 'conversation/fs_quests_sad2_conv', 's_e188a139', 0, 0),
  (2827, 22, '', 'conversation/fs_quests_sad2_conv', 's_6649d643', 304091, 0),
  (2827, 23, '', 'conversation/fs_quests_sad2_conv', 's_f1ccb161', 304092, 0),
  (2827, 24, '', 'conversation/fs_quests_sad2_conv', 's_f62934bc', 304093, 0),
  (2827, 25, '', 'conversation/fs_quests_sad2_conv', 's_b1cf9ec4', 304094, 0),
  (2827, 26, '', 'conversation/fs_quests_sad2_conv', 's_f88c54a', 304095, 0),
  (2827, 27, '', 'conversation/fs_quests_sad2_conv', 's_873e5003', 304096, 0),
  (2827, 28, '', 'conversation/fs_quests_sad2_conv', 's_f4afc95c', 304097, 0),
  (2827, 16, '', 'conversation/fs_quests_sad2_conv', 's_1bb0236f', 0, 0),
  (2828, 1, '', 'quest/force_sensitive/fs_survey', 'want_task', 304098, 0),
  (2828, 2, '', 'quest/force_sensitive/fs_survey', 'explanation', 304099, 0),
  (2828, 3, '', 'quest/force_sensitive/fs_survey', 'too_bad', 0, 0),
  (2828, 4, '', 'quest/force_sensitive/fs_survey', 'last_piece', 304100, 0),
  (2828, 5, '', 'quest/force_sensitive/fs_survey', 'special_answer_2', 304101, 0),
  (2828, 6, '', 'quest/force_sensitive/fs_survey', 'special_answer_3', 304102, 0),
  (2828, 7, '', 'quest/force_sensitive/fs_survey', 'sample_for_aluminum', 0, 0),
  (2828, 8, '', 'quest/force_sensitive/fs_survey', 'sample_for_iron', 0, 0),
  (2828, 9, '', 'quest/force_sensitive/fs_survey', 'sample_for_gemstone', 0, 0),
  (2828, 10, '', 'quest/force_sensitive/fs_survey', 'sample_for_energy', 0, 0),
  (2828, 11, '', 'quest/force_sensitive/fs_survey', 'sample_for_ore', 0, 0),
  (2828, 12, '', 'quest/force_sensitive/fs_survey', 'sample_for_copper', 0, 0),
  (2828, 13, '', 'quest/force_sensitive/fs_survey', 'sample_for_steel', 0, 0),
  (2828, 14, '', 'quest/force_sensitive/fs_survey', 'sample_for_gas', 0, 0),
  (2828, 15, '', 'quest/force_sensitive/fs_survey', 'thanks', 0, 0),
  (2828, 16, '', 'quest/force_sensitive/fs_survey', 'wrong_phase', 0, 0),
  (2828, 17, '', 'quest/force_sensitive/fs_survey', 'youre_busy', 0, 0),
  (2828, 18, '', 'quest/force_sensitive/fs_survey', 'no_skill', 0, 0),
  (2829, 1, '', 'conversation/quharek_phase_2', 's_c1dac897', 304103, 0),
  (2829, 2, '', 'conversation/quharek_phase_2', 's_cf89ace1', 304104, 0),
  (2829, 3, '', 'conversation/quharek_phase_2', 's_a9474f4a', 304105, 0),
  (2829, 4, '', 'conversation/quharek_phase_2', 's_e0c642e', 0, 0),
  (2829, 5, '', 'conversation/quharek_phase_2', 's_6f1f7b10', 0, 0),
  (2829, 6, '', 'conversation/quharek_phase_2', 's_a1a54741', 0, 0),
  (2829, 7, '', 'conversation/quharek_phase_2', 's_ef01f5ee', 0, 0),
  (2829, 8, '', 'conversation/quharek_phase_2', 's_15c7f70f', 304106, 0),
  (2829, 9, '', 'conversation/quharek_phase_2', 's_da07ca0e', 304107, 0),
  (2829, 30, '', 'conversation/quharek_phase_2', 's_261bbc0d', 304108, 0),
  (2829, 31, '', 'conversation/quharek_phase_2', 's_4ccd023a', 304109, 0),
  (2829, 32, '', 'conversation/quharek_phase_2', 's_4ccd023a', 304110, 0),
  (2829, 33, '', 'conversation/quharek_phase_2', 's_bc2ccc0e', 0, 0),
  (2830, 1, '', 'conversation/quharek_phase_3', 's_c1dac897', 304111, 0),
  (2830, 2, '', 'conversation/quharek_phase_3', 's_6c81c99f', 304112, 0),
  (2830, 3, '', 'conversation/quharek_phase_3', 's_a9474f4a', 304113, 0),
  (2830, 4, '', 'conversation/quharek_phase_3', 's_e0c642e', 0, 0),
  (2830, 5, '', 'conversation/quharek_phase_3', 's_6f1f7b10', 0, 0),
  (2830, 6, '', 'conversation/quharek_phase_3', 's_a1a54741', 0, 0),
  (2830, 7, '', 'conversation/quharek_phase_3', 's_ef01f5ee', 0, 0),
  (2830, 8, '', 'conversation/quharek_phase_3', 's_ed69bd0c', 304114, 0),
  (2830, 9, '', 'conversation/quharek_phase_3', 's_be53a473', 304115, 0),
  (2830, 30, '', 'conversation/quharek_phase_3', 's_261bbc0d', 304116, 0),
  (2830, 31, '', 'conversation/quharek_phase_3', 's_4ccd023a', 304117, 0),
  (2830, 32, '', 'conversation/quharek_phase_3', 's_4ccd023a', 304118, 0),
  (2830, 33, '', 'conversation/quharek_phase_3', 's_bc2ccc0e', 0, 0),
  (2831, 1, '', 'conversation/qtqc_phase_2', 's_67afc98f', 304119, 0),
  (2831, 2, '', 'conversation/qtqc_phase_2', 's_6ef148af', 0, 0),
  (2831, 3, '', 'conversation/qtqc_phase_2', 's_739cd87c', 0, 0),
  (2831, 4, '', 'conversation/qtqc_phase_2', 's_bf623b9', 0, 0),
  (2831, 5, '', 'conversation/qtqc_phase_2', 's_9750fd54', 0, 0),
  (2831, 6, '', 'conversation/qtqc_phase_2', 's_74be10c7', 0, 0),
  (2831, 7, '', 'conversation/qtqc_phase_2', 's_31b4836a', 0, 0),
  (2831, 8, '', 'conversation/qtqc_phase_2', 's_4f3fd2ab', 304120, 0),
  (2831, 9, '', 'conversation/qtqc_phase_2', 's_cdaf165d', 0, 0),
  (2831, 30, '', 'conversation/qtqc_phase_2', 's_261bbc0d', 304121, 0),
  (2831, 31, '', 'conversation/qtqc_phase_2', 's_4ccd023a', 304122, 0),
  (2831, 32, '', 'conversation/qtqc_phase_2', 's_4ccd023a', 304123, 0),
  (2831, 33, '', 'conversation/qtqc_phase_2', 's_bc2ccc0e', 0, 0),
  (2832, 1, '', 'conversation/qtqc_phase_3', 's_67afc98f', 304124, 0),
  (2832, 2, '', 'conversation/qtqc_phase_3', 's_f273532d', 0, 0),
  (2832, 3, '', 'conversation/qtqc_phase_3', 's_739cd87c', 0, 0),
  (2832, 4, '', 'conversation/qtqc_phase_3', 's_bf623b9', 0, 0),
  (2832, 5, '', 'conversation/qtqc_phase_3', 's_9750fd54', 0, 0),
  (2832, 6, '', 'conversation/qtqc_phase_3', 's_74be10c7', 0, 0),
  (2832, 7, '', 'conversation/qtqc_phase_3', 's_31b4836a', 0, 0),
  (2832, 8, '', 'conversation/qtqc_phase_3', 's_27509fa0', 304125, 0),
  (2832, 9, '', 'conversation/qtqc_phase_3', 's_eb275f76', 0, 0),
  (2832, 30, '', 'conversation/qtqc_phase_3', 's_261bbc0d', 304126, 0),
  (2832, 31, '', 'conversation/qtqc_phase_3', 's_4ccd023a', 304127, 0),
  (2832, 32, '', 'conversation/qtqc_phase_3', 's_4ccd023a', 304128, 0),
  (2832, 33, '', 'conversation/qtqc_phase_3', 's_bc2ccc0e', 0, 0),
  (2833, 1, '', 'conversation/combat_quest_p3', 's_822aed71', 304129, 0),
  (2833, 2, '', 'conversation/combat_quest_p3', 's_1b62f30b', 304130, 0),
  (2833, 3, '', 'conversation/combat_quest_p3', 's_b8a984d3', 304131, 0),
  (2833, 4, '', 'conversation/combat_quest_p3', 's_e4a148f5', 304132, 0),
  (2833, 5, '', 'conversation/combat_quest_p3', 's_7481097c', 304133, 0),
  (2833, 6, '', 'conversation/combat_quest_p3', 's_ae1194d7', 304134, 0),
  (2833, 7, '', 'conversation/combat_quest_p3', 's_2a5da4e9', 304135, 0),
  (2833, 8, '', 'conversation/combat_quest_p3', 's_3804b036', 304136, 0),
  (2833, 9, '', 'conversation/combat_quest_p3', 's_97bc1b9', 304137, 0),
  (2833, 10, '', 'conversation/combat_quest_p3', 's_822aed71', 304138, 0),
  (2833, 11, '', 'conversation/combat_quest_p3', 's_c012ae2b', 0, 0),
  (2833, 12, '', 'conversation/combat_quest_p3', 's_50cdfefd', 0, 0),
  (2833, 13, '', 'conversation/combat_quest_p3', 's_54db1a8e', 0, 0),
  (2833, 14, '', 'conversation/combat_quest_p3', 's_51775d2e', 0, 0),
  (2833, 15, '', 'conversation/combat_quest_p3', 's_5ee8eee8', 0, 0),
  (2833, 16, '', 'conversation/combat_quest_p3', 's_476f5295', 0, 0),
  (2833, 17, '', 'conversation/combat_quest_p3', 's_2c9f72e9', 0, 0),
  (2834, 1, '', 'conversation/defend_the_village', 's_d2fe23af', 304139, 0),
  (2834, 2, '', 'conversation/defend_the_village', 's_cb3652f', 304140, 0),
  (2834, 3, '', 'conversation/defend_the_village', 's_ee72ef65', 304141, 0),
  (2834, 4, '', 'conversation/defend_the_village', 's_2647addd', 304142, 0),
  (2834, 5, '', 'conversation/defend_the_village', 's_982a066f', 0, 0),
  (2834, 6, '', 'conversation/defend_the_village', 's_db99c818', 0, 0),
  (2834, 7, '', 'conversation/defend_the_village', 's_c9be571d', 0, 0),
  (2834, 8, '', 'conversation/defend_the_village', 's_1a9b1371', 0, 0),
  (2834, 9, '', 'conversation/defend_the_village', 's_918a48b8', 0, 0),
  (2834, 10, '', 'conversation/defend_the_village', 's_41ea5583', 0, 0),
  (2834, 11, '', 'conversation/defend_the_village', 's_a2665c7f', 0, 0),
  (2835, 1, '', 'conversation/fs_combat_healing_quest', 's_7ed32afc', 304143, 0),
  (2835, 2, '', 'conversation/fs_combat_healing_quest', 's_ad2d5f2b', 304144, 0),
  (2835, 3, '', 'conversation/fs_combat_healing_quest', 's_df4917e', 0, 0),
  (2835, 4, '', 'conversation/fs_combat_healing_quest', 's_1f0513d3', 0, 0),
  (2835, 5, '', 'conversation/fs_combat_healing_quest', 's_8c663fab', 0, 0),
  (2835, 6, '', 'conversation/fs_combat_healing_quest', 's_e6d3592a', 304145, 0),
  (2835, 7, '', 'conversation/fs_combat_healing_quest', 's_e734fdf3', 0, 0),
  (2835, 8, '', 'conversation/fs_combat_healing_quest', 's_8d7b6d3', 0, 0),
  (2835, 9, '', 'conversation/fs_combat_healing_quest', 's_6a7931f2', 304146, 0),
  (2835, 10, '', 'conversation/fs_combat_healing_quest', 's_3fd56843', 0, 0),
  (2835, 11, '', 'conversation/fs_combat_healing_quest', 's_671a071f', 0, 0),
  (2835, 12, '', 'conversation/fs_combat_healing_quest', 's_5b948c11', 0, 0),
  (2835, 13, '', 'conversation/fs_combat_healing_quest', 's_7263868e', 0, 0),
  (2835, 14, '', 'conversation/fs_combat_healing_quest', 's_14e60463', 0, 0),
  (2835, 15, '', 'conversation/fs_combat_healing_quest', 's_5b2d3e0f', 0, 0),
  (2835, 16, '', 'conversation/fs_combat_healing_quest', 's_48b1807b', 0, 0),
  (2835, 17, '', 'conversation/fs_combat_healing_quest', 's_a7b82bb9', 0, 0),
  (2836, 1, '', 'conversation/fs_phase4_chief_engineer', 's_cbc96768', 304147, 0),
  (2836, 2, '', 'conversation/fs_phase4_chief_engineer', 's_1a960799', 304148, 0),
  (2836, 3, '', 'conversation/fs_phase4_chief_engineer', 's_bf01c6a4', 304149, 0),
  (2836, 4, '', 'conversation/fs_phase4_chief_engineer', 's_e0f6c467', 304150, 0),
  (2836, 5, '', 'conversation/fs_phase4_chief_engineer', 's_b69a10cf', 304151, 0),
  (2836, 6, '', 'conversation/fs_phase4_chief_engineer', 's_dd8b435', 0, 0),
  (2836, 7, '', 'conversation/fs_phase4_chief_engineer', 's_d38355d4', 0, 0),
  (2836, 8, '', 'conversation/fs_phase4_chief_engineer', 's_6c741657', 304152, 0),
  (2836, 9, '', 'conversation/fs_phase4_chief_engineer', 's_29622c26', 304153, 0),
  (2836, 10, '', 'conversation/fs_phase4_chief_engineer', 's_64391455', 304154, 0),
  (2836, 11, '', 'conversation/fs_phase4_chief_engineer', 's_50191de0', 0, 0),
  (2836, 12, '', 'conversation/fs_phase4_chief_engineer', 's_dc34bd9c', 0, 0),
  (2836, 13, '', 'conversation/fs_phase4_chief_engineer', 's_3196d2e0', 0, 0),
  (2836, 14, '', 'conversation/fs_phase4_chief_engineer', 's_4bcdc402', 0, 0),
  (2836, 15, '', 'conversation/fs_phase4_chief_engineer', 's_65f76975', 0, 0),
  (2836, 16, '', 'conversation/fs_phase4_chief_engineer', 's_f9732f00', 0, 0),
  (2836, 17, '', 'conversation/fs_phase4_chief_engineer', 's_860baf7e', 304155, 0),
  (2836, 18, '', 'conversation/fs_phase4_chief_engineer', 's_742ff942', 0, 0),
  (2836, 19, '', 'conversation/fs_phase4_chief_engineer', 's_8b482724', 0, 0),
  (2836, 20, '', 'conversation/fs_phase4_chief_engineer', 's_bce29099', 0, 0),
  (2836, 21, '', 'conversation/fs_phase4_chief_engineer', 's_ec479e11', 304156, 0),
  (2836, 22, '', 'conversation/fs_phase4_chief_engineer', 's_199cece6', 0, 0),
  (2836, 23, '', 'conversation/fs_phase4_chief_engineer', 's_9caa26f9', 0, 0),
  (2836, 24, '', 'conversation/fs_phase4_chief_engineer', 's_5062e892', 304157, 0),
  (2836, 25, '', 'conversation/fs_phase4_chief_engineer', 's_e77051e7', 0, 0),
  (2837, 1, '', 'conversation/fs_gadget_specialist', 's_5a562246', 304158, 0),
  (2837, 2, '', 'conversation/fs_gadget_specialist', 's_b49f7181', 304159, 0),
  (2837, 3, '', 'conversation/fs_gadget_specialist', 's_4389624e', 304160, 0),
  (2837, 4, '', 'conversation/fs_gadget_specialist', 's_be68030a', 304161, 0),
  (2837, 5, '', 'conversation/fs_gadget_specialist', 's_e5c058a8', 304162, 0),
  (2837, 6, '', 'conversation/fs_gadget_specialist', 's_e79d337', 304163, 0),
  (2837, 7, '', 'conversation/fs_gadget_specialist', 's_bdedc5e2', 304164, 0),
  (2837, 8, '', 'conversation/fs_gadget_specialist', 's_bdcd33ef', 0, 0),
  (2837, 9, '', 'conversation/fs_gadget_specialist', 's_6d9d310', 0, 0),
  (2837, 10, '', 'conversation/fs_gadget_specialist', 's_533919fc', 0, 0),
  (2837, 11, '', 'conversation/fs_gadget_specialist', 's_3d8991fc', 0, 0),
  (2837, 12, '', 'conversation/fs_gadget_specialist', 's_1283cb1c', 0, 0),
  (2837, 13, '', 'conversation/fs_gadget_specialist', 's_7045a2d7', 304165, 0),
  (2837, 14, '', 'conversation/fs_gadget_specialist', 's_b518079a', 0, 0),
  (2837, 15, '', 'conversation/fs_gadget_specialist', 's_faaeb65f', 0, 0),
  (2837, 16, '', 'conversation/fs_gadget_specialist', 's_5a562246', 304166, 0),
  (2837, 17, '', 'conversation/fs_gadget_specialist', 's_4bcdc402', 0, 0),
  (2837, 18, '', 'conversation/fs_gadget_specialist', 's_65f76975', 0, 0),
  (2837, 19, '', 'conversation/fs_gadget_specialist', 's_f9732f00', 0, 0),
  (2837, 20, '', 'conversation/fs_gadget_specialist', 's_70253663', 0, 0),
  (2837, 21, '', 'conversation/fs_gadget_specialist', 's_d8a8c77e', 0, 0),
  (2838, 1, '', 'conversation/fs_reflex1_prisoner', 's_2a6f5720', 0, 0),
  (2838, 2, '', 'conversation/fs_reflex1_prisoner', 's_e9ddb716', 0, 0),
  (2838, 3, '', 'conversation/fs_reflex1_prisoner', 's_f77ac89f', 0, 0),
  (2838, 4, '', 'conversation/fs_reflex1_prisoner', 's_e4480cdc', 0, 0),
  (2838, 5, '', 'conversation/fs_reflex1_prisoner', 's_1150de7c', 0, 0),
  (2838, 6, '', 'conversation/fs_reflex1_prisoner', 's_780bc309', 0, 0),
  (2839, 1, '', 'conversation/quharek_phase_4', 's_c3af3465', 304167, 0),
  (2839, 2, '', 'conversation/quharek_phase_4', 's_1fcf4289', 304168, 0),
  (2839, 3, '', 'conversation/quharek_phase_4', 's_55ff471a', 304169, 0),
  (2839, 4, '', 'conversation/quharek_phase_4', 's_4909db59', 0, 0),
  (2839, 5, '', 'conversation/quharek_phase_4', 's_3a5501aa', 0, 0),
  (2839, 6, '', 'conversation/quharek_phase_4', 's_cae55dfb', 0, 0),
  (2840, 1, '', 'conversation/fs_village_convo3_m', 's_a6600b37', 304170, 0),
  (2840, 2, '', 'conversation/fs_village_convo3_m', 's_9cabeaee', 304171, 0),
  (2840, 3, '', 'conversation/fs_village_convo3_m', 's_c2be1811', 304172, 0),
  (2840, 4, '', 'conversation/fs_village_convo3_m', 's_93ec538d', 304173, 0),
  (2840, 5, '', 'conversation/fs_village_convo3_m', 's_3d31f978', 304174, 0),
  (2840, 6, '', 'conversation/fs_village_convo3_m', 's_4ac0f748', 304175, 0),
  (2840, 7, '', 'conversation/fs_village_convo3_m', 's_671177b7', 304176, 0),
  (2840, 8, '', 'conversation/fs_village_convo3_m', 's_bf567533', 0, 0),
  (2840, 9, '', 'conversation/fs_village_convo3_m', 's_60c9d96a', 304177, 0),
  (2840, 10, '', 'conversation/fs_village_convo3_m', 's_69bb013d', 0, 0),
  (2840, 11, '', 'conversation/fs_village_convo3_m', 's_a9268707', 0, 0),
  (2840, 12, '', 'conversation/fs_village_convo3_m', 's_5cca5b41', 0, 0),
  (2841, 1, '', 'conversation/fs_village_convo4_f', 's_21bb400d', 304178, 0),
  (2841, 2, '', 'conversation/fs_village_convo4_f', 's_c3a7b9e4', 0, 0),
  (2841, 3, '', 'conversation/fs_village_convo4_f', 's_62809d8c', 0, 0),
  (2842, 1, '', 'conversation/fs_village_convo5_f', 's_55a1b0c', 304179, 0),
  (2842, 2, '', 'conversation/fs_village_convo5_f', 's_f02cea2', 0, 0),
  (2842, 3, '', 'conversation/fs_village_convo5_f', 's_38f5722b', 0, 0),
  (2842, 4, '', 'conversation/fs_village_convo5_f', 's_ef3f73aa', 304180, 0),
  (2842, 5, '', 'conversation/fs_village_convo5_f', 's_afe7471', 304181, 0),
  (2842, 6, '', 'conversation/fs_village_convo5_f', 's_fb77af66', 304182, 0),
  (2842, 7, '', 'conversation/fs_village_convo5_f', 's_de00afa9', 304183, 0),
  (2842, 8, '', 'conversation/fs_village_convo5_f', 's_42584442', 0, 0),
  (2842, 9, '', 'conversation/fs_village_convo5_f', 's_38602b56', 304184, 0),
  (2842, 10, '', 'conversation/fs_village_convo5_f', 's_97efc39d', 304185, 0),
  (2842, 11, '', 'conversation/fs_village_convo5_f', 's_900f01d1', 0, 0),
  (2842, 12, '', 'conversation/fs_village_convo5_f', 's_1c688d82', 0, 0),
  (2842, 13, '', 'conversation/fs_village_convo5_f', 's_eca871b0', 0, 0),
  (2842, 14, '', 'conversation/fs_village_convo5_f', 's_6d6ef87a', 0, 0),
  (2842, 15, '', 'conversation/fs_village_convo5_f', 's_df5087e7', 304186, 0),
  (2842, 16, '', 'conversation/fs_village_convo5_f', 's_a78b5781', 0, 0),
  (2842, 17, '', 'conversation/fs_village_convo5_f', 's_cb9faa', 0, 0),
  (2843, 1, '', 'conversation/fs_village_convo6_m', 's_98f1d36', 304187, 0),
  (2843, 2, '', 'conversation/fs_village_convo6_m', 's_af4a93c0', 304188, 0),
  (2843, 3, '', 'conversation/fs_village_convo6_m', 's_d59bf8d6', 304189, 0),
  (2843, 4, '', 'conversation/fs_village_convo6_m', 's_6e0cc829', 0, 0),
  (2843, 5, '', 'conversation/fs_village_convo6_m', 's_2370af8f', 304190, 0),
  (2843, 6, '', 'conversation/fs_village_convo6_m', 's_2d2307c4', 304191, 0),
  (2843, 7, '', 'conversation/fs_village_convo6_m', 's_b86c2d97', 0, 0),
  (2843, 8, '', 'conversation/fs_village_convo6_m', 's_b1b21b87', 304192, 0),
  (2843, 9, '', 'conversation/fs_village_convo6_m', 's_fd4a5d92', 304193, 0),
  (2843, 10, '', 'conversation/fs_village_convo6_m', 's_51724d30', 0, 0),
  (2843, 11, '', 'conversation/fs_village_convo6_m', 's_c743096f', 0, 0),
  (2843, 12, '', 'conversation/fs_village_convo6_m', 's_7e6f0d3e', 0, 0),
  (2844, 1, '', 'conversation/fs_village_convo7', 's_6cf0908b', 304194, 0),
  (2844, 2, '', 'conversation/fs_village_convo7', 's_a9fdde5e', 304195, 0),
  (2844, 3, '', 'conversation/fs_village_convo7', 's_76ef710f', 304196, 0),
  (2844, 4, '', 'conversation/fs_village_convo7', 's_20f19cdd', 304197, 0),
  (2844, 5, '', 'conversation/fs_village_convo7', 's_50b2b480', 304198, 0),
  (2844, 6, '', 'conversation/fs_village_convo7', 's_d948941a', 0, 0),
  (2844, 7, '', 'conversation/fs_village_convo7', 's_bc23678f', 304199, 0),
  (2844, 8, '', 'conversation/fs_village_convo7', 's_c24ab601', 304200, 0),
  (2844, 9, '', 'conversation/fs_village_convo7', 's_5d7bd117', 304201, 0),
  (2844, 10, '', 'conversation/fs_village_convo7', 's_bf08330a', 0, 0),
  (2844, 11, '', 'conversation/fs_village_convo7', 's_fb0e2a0', 0, 0);

-- the quests, their rows in the client's journal, and what they bring
INSERT IGNORE INTO quest_definitions (quest_id, name, repeatable, wait_seconds) VALUES
  (12801, 'fs_intro', 0, 0),
  (12802, 'fs_exit', 0, 0),
  (12803, 'fs_patrol', 0, 0),
  (12804, 'fs_patrol_more', 0, 0),
  (12805, 'fs_rescue', 0, 0),
  (12806, 'fs_medicine', 0, 0),
  (12807, 'fs_medicine_2', 0, 0),
  (12808, 'fs_medicine_3', 0, 0),
  (12809, 'fs_array', 0, 0),
  (12810, 'fs_raid', 0, 0),
  (12811, 'fs_supplies', 0, 0),
  (12812, 'fs_survey', 0, 0),
  (12813, 'fs_defenses', 0, 0),
  (12814, 'fs_commander', 0, 0),
  (12815, 'fs_commander_team', 0, 0),
  (12816, 'fs_raid_2', 0, 0),
  (12817, 'fs_survey_2', 0, 0),
  (12818, 'fs_shields', 0, 0),
  (12819, 'fs_assault', 0, 0),
  (12820, 'fs_assault_2', 0, 0),
  (12821, 'fs_support', 0, 0),
  (12822, 'fs_support_2', 0, 0),
  (12823, 'fs_core', 0, 0);

INSERT IGNORE INTO quest_journal_rows (quest_id, step, journal_row) VALUES
  (12801, 1, 74),
  (12801, 2, 126),
  (12801, 3, 169),
  (12801, 4, 75),
  (12801, 5, 175),
  (12801, 6, 77),
  (12801, 6, 78),
  (12802, 1, 117),
  (12802, 2, 116),
  (12803, 0, 164),
  (12803, 1, 81),
  (12803, 2, 82),
  (12803, 3, 83),
  (12803, 4, 84),
  (12803, 5, 85),
  (12803, 6, 86),
  (12803, 7, 87),
  (12803, 8, 88),
  (12803, 9, 89),
  (12803, 10, 90),
  (12803, 1000, 178),
  (12804, 0, 164),
  (12804, 1, 91),
  (12804, 2, 92),
  (12804, 3, 93),
  (12804, 4, 94),
  (12804, 5, 95),
  (12804, 6, 96),
  (12804, 7, 97),
  (12804, 8, 98),
  (12804, 9, 99),
  (12804, 10, 100),
  (12804, 1000, 178),
  (12805, 0, 56),
  (12805, 1, 57),
  (12805, 2, 58),
  (12805, 3, 59),
  (12805, 3, 60),
  (12805, 4, 57),
  (12805, 5, 58),
  (12805, 6, 59),
  (12805, 6, 60),
  (12805, 7, 57),
  (12805, 8, 58),
  (12805, 9, 59),
  (12805, 9, 60),
  (12805, 10, 57),
  (12805, 11, 58),
  (12805, 12, 59),
  (12805, 12, 60),
  (12805, 13, 57),
  (12805, 14, 58),
  (12805, 15, 59),
  (12805, 15, 60),
  (12805, 1000, 61),
  (12806, 1, 51),
  (12807, 1, 51),
  (12807, 2, 52),
  (12808, 1, 51),
  (12808, 2, 53),
  (12808, 1000, 179),
  (12809, 0, 70),
  (12809, 1, 71),
  (12809, 2, 72),
  (12809, 3, 73),
  (12809, 1000, 186),
  (12810, 0, 15),
  (12810, 1, 16),
  (12810, 2, 17),
  (12810, 3, 18),
  (12810, 4, 19),
  (12810, 5, 20),
  (12810, 6, 21),
  (12810, 7, 22),
  (12810, 8, 23),
  (12810, 9, 24),
  (12810, 10, 25),
  (12810, 11, 26),
  (12810, 12, 27),
  (12810, 13, 28),
  (12810, 14, 29),
  (12810, 15, 30),
  (12810, 16, 31),
  (12810, 1000, 181),
  (12811, 0, 63),
  (12811, 1, 64),
  (12811, 2, 65),
  (12811, 3, 66),
  (12811, 4, 64),
  (12811, 5, 65),
  (12811, 6, 66),
  (12811, 7, 64),
  (12811, 8, 65),
  (12811, 9, 66),
  (12811, 10, 64),
  (12811, 11, 65),
  (12811, 12, 66),
  (12811, 13, 64),
  (12811, 14, 65),
  (12811, 15, 66),
  (12811, 1000, 67),
  (12812, 0, 129),
  (12812, 1, 130),
  (12812, 2, 131),
  (12812, 3, 132),
  (12812, 4, 133),
  (12812, 5, 134),
  (12812, 6, 135),
  (12812, 7, 136),
  (12812, 8, 137),
  (12813, 0, 173),
  (12813, 1, 171),
  (12813, 2, 54),
  (12814, 0, 109),
  (12814, 2, 110),
  (12814, 3, 111),
  (12814, 4, 113),
  (12814, 1000, 115),
  (12816, 0, 33),
  (12816, 1, 34),
  (12816, 2, 35),
  (12816, 3, 36),
  (12816, 4, 37),
  (12816, 5, 38),
  (12816, 6, 39),
  (12816, 7, 40),
  (12816, 8, 41),
  (12816, 9, 42),
  (12816, 10, 43),
  (12816, 11, 44),
  (12816, 12, 45),
  (12816, 13, 46),
  (12816, 14, 47),
  (12816, 15, 48),
  (12816, 16, 49),
  (12816, 1000, 182),
  (12817, 0, 138),
  (12817, 1, 139),
  (12817, 2, 140),
  (12817, 3, 141),
  (12817, 4, 142),
  (12817, 5, 143),
  (12817, 6, 144),
  (12817, 7, 145),
  (12817, 8, 146),
  (12818, 0, 174),
  (12818, 1, 172),
  (12818, 2, 55),
  (12819, 0, 103),
  (12819, 1, 104),
  (12819, 1, 105),
  (12819, 1000, 127),
  (12820, 0, 168),
  (12820, 1, 107),
  (12820, 1, 108),
  (12820, 1000, 128),
  (12821, 1, 101),
  (12822, 1, 101),
  (12822, 2, 102),
  (12822, 1000, 180),
  (12823, 0, 118),
  (12823, 1, 119),
  (12823, 2, 120),
  (12823, 3, 121),
  (12823, 4, 122),
  (12823, 5, 123),
  (12823, 6, 124),
  (12823, 7, 125),
  (12823, 1000, 185);

INSERT IGNORE INTO quest_rewards (quest_id, step, place, kind, what, item_family, item_type, amount, one_of, chosen) VALUES
  (12804, 10, 0, 'item', '', 9, 9306, 1, 0, 0),
  (12805, 15, 0, 'item', '', 9, 9309, 1, 0, 0),
  (12807, 2, 0, 'item', '', 7, 9311, 1, 0, 0),
  (12808, 2, 0, 'item', '', 9, 9318, 1, 0, 0),
  (12809, 3, 0, 'item', '', 9, 9310, 1, 0, 0),
  (12810, 16, 0, 'item', '', 9, 9323, 1, 0, 0),
  (12811, 15, 0, 'item', '', 9, 9312, 1, 0, 0),
  (12812, 1, 0, 'item', '', 9, 9324, 1, 0, 0),
  (12812, 2, 0, 'item', '', 9, 9325, 1, 0, 0),
  (12812, 3, 0, 'item', '', 9, 9326, 1, 0, 0),
  (12812, 4, 0, 'item', '', 9, 9327, 1, 0, 0),
  (12812, 5, 0, 'item', '', 9, 9324, 1, 0, 0),
  (12812, 6, 0, 'item', '', 9, 9325, 1, 0, 0),
  (12812, 7, 0, 'item', '', 9, 9327, 1, 0, 0),
  (12812, 8, 0, 'item', '', 1, 9, 1, 0, 0),
  (12814, 4, 0, 'item', '', 9, 9361, 1, 1, 1),
  (12814, 4, 1, 'item', '', 9, 9362, 1, 1, 1),
  (12814, 4, 2, 'item', '', 9, 9363, 1, 1, 1),
  (12814, 4, 3, 'item', '', 9, 9364, 1, 1, 1),
  (12814, 4, 4, 'item', '', 9, 9365, 1, 1, 1),
  (12814, 4, 5, 'item', '', 9, 9366, 1, 1, 1),
  (12814, 4, 6, 'item', '', 9, 9367, 1, 1, 1),
  (12814, 4, 7, 'item', '', 9, 9368, 1, 1, 1),
  (12814, 4, 8, 'item', '', 9, 9369, 1, 1, 1),
  (12814, 4, 9, 'item', '', 9, 9370, 1, 1, 1),
  (12814, 4, 10, 'item', '', 9, 9371, 1, 1, 1),
  (12814, 4, 11, 'item', '', 9, 9372, 1, 1, 1),
  (12814, 4, 12, 'item', '', 9, 9373, 1, 1, 1),
  (12814, 4, 13, 'item', '', 9, 9374, 1, 1, 1),
  (12814, 4, 14, 'item', '', 9, 9375, 1, 1, 1),
  (12814, 4, 15, 'item', '', 9, 9376, 1, 1, 1),
  (12814, 4, 16, 'item', '', 9, 9377, 1, 1, 1),
  (12814, 4, 17, 'item', '', 9, 9378, 1, 1, 1),
  (12814, 4, 18, 'item', '', 9, 9379, 1, 1, 1),
  (12815, 1, 0, 'item', '', 9, 9313, 1, 0, 0),
  (12816, 16, 0, 'item', '', 9, 9315, 1, 0, 0),
  (12817, 1, 0, 'item', '', 9, 9324, 1, 0, 0),
  (12817, 2, 0, 'item', '', 9, 9328, 1, 0, 0),
  (12817, 3, 0, 'item', '', 9, 9326, 1, 0, 0),
  (12817, 4, 0, 'item', '', 9, 9327, 1, 0, 0),
  (12817, 5, 0, 'item', '', 9, 9325, 1, 0, 0),
  (12817, 6, 0, 'item', '', 9, 9325, 1, 0, 0),
  (12817, 7, 0, 'item', '', 9, 9324, 1, 0, 0),
  (12817, 8, 0, 'item', '', 1, 9, 1, 0, 0),
  (12819, 1, 0, 'item', '', 9, 9307, 1, 0, 0),
  (12822, 2, 0, 'item', '', 9, 9316, 1, 0, 0),
  (12823, 7, 0, 'item', '', 9, 9308, 1, 0, 0);

-- what all Shadows can have; and holocrons, which the Force's own have now and then (wiki: who had them; how often is our own choice)
INSERT IGNORE INTO loot_pool_items (pool, item_type_id, item_family, weight) VALUES
  ('aurilian', 9324, 9, 3),
  ('aurilian', 9325, 9, 3),
  ('aurilian', 9326, 9, 3),
  ('aurilian', 9327, 9, 2),
  ('aurilian', 9328, 9, 2),
  ('holocron', 9304, 9, 1),
  ('holocron', 9305, 9, 1);

-- the looted parts of the satellite tracking device: from any NPC that has those of the other kits
INSERT IGNORE INTO loot_pool_items (pool, item_type_id, item_family, weight) VALUES
  ('kit_parts', 9380, 9, 1),
  ('kit_parts', 9381, 9, 1),
  ('kit_parts', 9382, 9, 1),
  ('kit_parts', 9383, 9, 1),
  ('kit_parts', 9384, 9, 1),
  ('kit_parts', 9385, 9, 1);

-- the kit makes the tracking device when all of them are in
INSERT IGNORE INTO loot_kit_parts (kit_type, slot, part_type) VALUES
  (9337, 'fs_tracking_device_assembly_bracket_01', 9380),
  (9337, 'fs_tracking_device_assembly_bracket_02', 9381),
  (9337, 'fs_tracking_device_assembly_bracket_03', 9382),
  (9337, 'fs_tracking_device_case_01', 9383),
  (9337, 'fs_tracking_device_case_02', 9384),
  (9337, 'fs_tracking_device_case_03', 9385),
  (9337, 'fs_tracking_device_control_unit', (SELECT MIN(id) FROM item_types WHERE object_string = 'object/tangible/component/item/shared_electronic_control_unit.iff')),
  (9337, 'fs_tracking_device_energy_distributor', (SELECT MIN(id) FROM item_types WHERE object_string = 'object/tangible/component/item/shared_electronic_energy_distributor.iff')),
  (9337, 'fs_tracking_device_memory_module', (SELECT MIN(id) FROM item_types WHERE object_string = 'object/tangible/component/item/shared_electronics_memory_module.iff')),
  (9337, 'fs_tracking_device_sensor_suite', (SELECT MIN(id) FROM item_types WHERE object_string = 'object/tangible/component/item/shared_micro_sensor_suite.iff'));

INSERT IGNORE INTO loot_kit_results (kit_type, result_type) VALUES
  (9337, 9338);

INSERT IGNORE INTO loot_rules (id, pool, npc_match, chance_first, chance_more, max_items, exceptional, legendary, mods, social_group, level_from, level_to, source) VALUES
  (3671, 'aurilian', 'humanoid', 0.7, 0.35, 3, NULL, NULL, 0, 'Sith Shadows', 0, 65535, 'what: players'' guides, December 2004; how often: our own choice'),
  (3672, 'holocron', '%force_sensitive%', 0.05, 0, 1, NULL, NULL, 0, '', 0, 65535, 'who: swganh wiki, Holocron; how often: our own choice'),
  (3673, 'holocron', '%force_crystal_hunter%', 0.05, 0, 1, NULL, NULL, 0, '', 0, 65535, 'who: swganh wiki, Holocron; how often: our own choice'),
  (3674, 'holocron', '%dark_jedi%', 0.1, 0, 1, NULL, NULL, 0, '', 0, 65535, 'our own choice'),
  (3675, 'holocron', '%force_drifter%', 0.05, 0, 1, NULL, NULL, 0, '', 0, 65535, 'who: swganh wiki, Holocron; how often: our own choice');

-- /checkForceStatus: it tells the script, which is in every zone because of it. The base data has the command, without a script.
UPDATE command_table SET scripthook = 'script/jedi/path.cs' WHERE commandname = 'checkForceStatus';
INSERT INTO command_table (id, commandname, characterability, deny_in_states, scripthook, failscripthook, commandgroup, maxrangetotarget, addtocombatqueue, healthcost, actioncost,
    mindcost, accuracy_bonus, forcecost, forcecost_multiplier, cbt_spam, deny_in_locomotion, attacker_end_posture)
  SELECT MAX(id) + 1, 'checkForceStatus', '', 0, 'script/jedi/path.cs', '', 0, 0, 0, 0, 0, 0, 0, 0, 0, '', 0, '' FROM command_table
  HAVING NOT EXISTS (SELECT 1 FROM command_table WHERE commandname = 'checkForceStatus');

INSERT INTO config_zone_scripts (planet_id, file, priority)
  SELECT 2, 'script/jedi/village.cs', 0 FROM DUAL
   WHERE NOT EXISTS (SELECT 1 FROM config_zone_scripts WHERE file = 'script/jedi/village.cs');

DROP FUNCTION IF EXISTS `sf_VillagePhase`;
DROP FUNCTION IF EXISTS `sf_ForceConvert`;
DROP FUNCTION IF EXISTS `sf_VillageContribute`;

DELIMITER $$

CREATE FUNCTION `sf_VillagePhase`() RETURNS varchar(64) CHARSET utf8 SQL SECURITY INVOKER
BEGIN

--
-- The Village's clock (docs/VILLAGE.md): lets the phases that are over go by, and gives "number begun_at length". Every zone asks for it;
-- whoever asks first after the end of a phase begins the next, so it goes on whichever zones run, and after a time without any.
--

  DECLARE length BIGINT DEFAULT 1814400;
  DECLARE now BIGINT DEFAULT UNIX_TIMESTAMP();
  DECLARE answer VARCHAR(64) CHARSET utf8 DEFAULT '';

  DECLARE CONTINUE HANDLER FOR NOT FOUND BEGIN END;

  SELECT GREATEST(s.value, 10) INTO length FROM jedi_settings s WHERE s.name = 'phase_seconds';
  UPDATE village_phase p SET p.number = p.number + FLOOR((now - p.begun_at) / length), p.begun_at = p.begun_at + FLOOR((now - p.begun_at) / length) * length
   WHERE p.id = 1 AND p.begun_at + length <= now;
  SELECT CONCAT(p.number, ' ', p.begun_at, ' ', length) INTO answer FROM village_phase p WHERE p.id = 1 FOR UPDATE;     -- as it is now: another zone may just have changed it

  RETURN answer;

END $$

CREATE FUNCTION `sf_ForceConvert`(who BIGINT(20) UNSIGNED, from_type VARCHAR(64) CHARSET utf8 COLLATE utf8_general_ci, amount INT, into_type VARCHAR(64) CHARSET utf8 COLLATE utf8_general_ci) RETURNS varchar(64) CHARSET utf8 SQL SECURITY INVOKER
BEGIN

--
-- Turns experience of a profession into experience of the Force (force_experience): both or neither. Only as much as makes whole ones, and as
-- fits under the limit. Gives "taken given", or "0 0" with nothing changed.
--

  DECLARE each_one INT DEFAULT 0;
  DECLARE from_id INT DEFAULT NULL;
  DECLARE into_id INT DEFAULT NULL;
  DECLARE most BIGINT DEFAULT 0;
  DECLARE has BIGINT DEFAULT 0;
  DECLARE had BIGINT DEFAULT 0;
  DECLARE gives BIGINT DEFAULT 0;

  DECLARE CONTINUE HANDLER FOR NOT FOUND BEGIN END;

  SELECT f.ratio INTO each_one FROM force_experience f WHERE f.force_type = into_type AND f.xp_type = from_type;
  SELECT x.id INTO from_id FROM xp_types x WHERE x.xp_type = from_type;
  SELECT x.id, x.def_cap INTO into_id, most FROM xp_types x WHERE x.xp_type = into_type;
  IF each_one < 1 OR from_id IS NULL OR into_id IS NULL THEN
    RETURN '0 0';
  END IF;

  INSERT INTO character_xp (character_id, xp_id, value) VALUES (who, into_id, 0) ON DUPLICATE KEY UPDATE value = value;
  SELECT c.value INTO has FROM character_xp c WHERE c.character_id = who AND c.xp_id = from_id FOR UPDATE;
  SELECT c.value INTO had FROM character_xp c WHERE c.character_id = who AND c.xp_id = into_id FOR UPDATE;
  SET gives = LEAST(FLOOR(LEAST(amount, has) / each_one), most - had);
  IF gives < 1 THEN
    RETURN '0 0';
  END IF;
  UPDATE character_xp c SET c.value = c.value + IF(c.xp_id = into_id, gives, -gives * each_one) WHERE c.character_id = who AND c.xp_id IN (from_id, into_id);

  RETURN CONCAT(gives * each_one, ' ', gives);

END $$

CREATE FUNCTION `sf_VillageContribute`(who BIGINT(20) UNSIGNED, phase_now INT UNSIGNED, part_name VARCHAR(40) CHARSET utf8 COLLATE utf8_general_ci, item BIGINT(20) UNSIGNED, how_good FLOAT) RETURNS int(11) SQL SECURITY INVOKER
BEGIN

--
-- A crafter gives one of his things to the Village's project: it is gone and counted, both or neither. Gives how many he has given in this
-- phase by now, or -1: it isn't in his inventory (any more).
--

  DECLARE given INT DEFAULT 0;

  DELETE FROM items WHERE id = item AND parent_id = who + 1;
  IF ROW_COUNT() < 1 THEN
    RETURN -1;
  END IF;
  INSERT INTO village_contributions (phase, character_id, part, item_id, quality) VALUES (phase_now, who, part_name, item, how_good);
  SELECT COUNT(*) INTO given FROM village_contributions c WHERE c.phase = phase_now AND c.character_id = who;

  RETURN given;

END $$

DELIMITER ;

