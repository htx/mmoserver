-- Bio-engineers (docs/BIO_ENGINEER.md): samples of DNA, templates made of them, the 69 creatures they can make, and the skill mods
-- in their tissues. Which DNA a creature has is in migration 353.
--
-- Needs migration 351. Run it together with the new ZoneServer: an older one leaves pets made of a deed in the database and does no harm to
-- them; a new one without these tables says so in its log, and nothing can be sampled. Safe to run twice: numbers that were changed stay.
USE swganh;

CREATE TABLE IF NOT EXISTS dna_settings (
  name VARCHAR(32) NOT NULL PRIMARY KEY,
  value DOUBLE NOT NULL,
  source VARCHAR(255) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

-- "Guide": players' guides of 2004 and 2005. "Wiki" is the swganh wiki. "Reconstructed": it fits what players told.
INSERT IGNORE INTO dna_settings (name, value, source) VALUES
  ('sample_seconds', 10, 'how long it takes; guide (their macros wait for 11)'),
  ('sample_reach', 16, 'metres; the client''s command table'),
  ('sample_item', 9201, 'item_types: the sample of very low quality, the others follow'),
  ('sample_level', 20, 'with this and the next: the highest level there are samples of; reconstructed: 75 with a skill of 100, a novice (15) up to 30, 40 to 45 with 45, 50 to 55 with 60'),
  ('sample_level_skill', 0.55, 'levels more for each point of skill; reconstructed'),
  ('sample_most', 95, 'percent, for the smallest; wiki: there is always some chance to fail'),
  ('sample_least', 10, 'percent, at the highest level; wiki'),
  ('sample_curve', 3, 'how late it falls from the one to the other; reconstructed'),
  ('sample_deed_points', 50, 'experience for a sample of a clone''s deed; wiki'),
  ('death_again', 5, 'percent more for each sample of the same creature that it dies (10 for a master the first time, wiki); reconstructed: "3 to 6 samples"'),
  ('anger', 25, 'percent that it attacks; reconstructed, with the next two: the wiki has 16 to 17'),
  ('anger_skill', 0.1, 'less for each point of skill; notes of publish 3: "more consistent with skill level"'),
  ('anger_again', 10, 'more for each sample of the same creature; notes of publish 3: "and times sampled"'),
  ('quality_0', -14, 'very low: so much are a sample''s figures away from the creature''s, 1 to 1000; players'' measurements'),
  ('quality_1', -10, 'low; players'' measurements'),
  ('quality_2', -5, 'below average; between the others'),
  ('quality_3', 0, 'average; between the others'),
  ('quality_4', 5, 'above average; between the others'),
  ('quality_5', 9, 'high; players'' measurements'),
  ('quality_6', 14, 'very high; players'' measurements'),
  ('quality_spread', 5, 'more or less; players'' measurements'),
  ('body_spread', 7, 'percent more or less of hardiness, dexterity and intellect: no two of a kind are alike; players'' measurements'),
  ('clone_quality', 0.97, 'of a clone''s figures, before that: "the sample will have lower stats than the creature it came from"; reconstructed'),
  ('template_least', 60, 'percent of what a template can become, after a bad assembly; guide'),
  ('template_most', 85, 'the same after the best; guide'),
  ('attack_0', 15, 'percent that a special attack or the ranged one comes through, from a sample of very low quality; reconstructed: "very reliably" with a very high one'),
  ('attack_1', 30, 'low; reconstructed'),
  ('attack_2', 45, 'below average; reconstructed'),
  ('attack_3', 60, 'average; reconstructed'),
  ('attack_4', 75, 'above average; reconstructed'),
  ('attack_5', 88, 'high; reconstructed'),
  ('attack_6', 96, 'very high; reconstructed'),
  ('clone_luck', 1, 'percent more or less of health and damage for each step of the assembly''s result; guide: "final combine randomizes this a bit"'),
  ('clone_pools', 100, 'percent more or less health, action and mind for all clones; how they compare with the creatures here is in dna_levels'),
  ('clone_damage', 100, 'the same for their damage'),
  ('clone_most', 140, 'percent of what the creatures of its level have here on average: a clone has no more health or damage; 0: no limit'),
  ('level_base', -5.3, 'the level of a clone comes from its figures; notes of publish 5. The weights are fitted to clones that players described'),
  ('level_pool', 0.45, 'for each 1000 of health, action and mind, on average'),
  ('level_damage', 4.5, 'for each 100 of damage'),
  ('level_tohit', 37.3, 'for a chance to hit of 1.0'),
  ('level_armor', 7.3, 'for light armour'),
  ('level_resist_main', 7.3, 'for 100 percent against kinetic or energy'),
  ('level_resist', 1.6, 'for 100 percent against one of the others'),
  ('level_vulnerable', 0.5, 'less for each it is vulnerable to'),
  ('train_dependability', 2, 'percent more for each 100 of a clone''s dependability that it understands a new command; reconstructed'),
  ('cloth_most', 25, 'the highest skill mod that tissues give a piece of clothing; wiki'),
  ('cloth_mods', 6, 'how many different ones; guide');

-- The creatures here have the figures of the guides of 2003 and, up to level 11, 2004. In December 2003 all of them were made stronger or
-- their levels changed, and clones after them. So that a clone is as strong as a creature of its level here: how much of a clone's figures of
-- 2004 it gets, in percent, and what ours have on average. For clones as they were: 100 percent everywhere and `clone_most` 0.
CREATE TABLE IF NOT EXISTS dna_levels (
  level INT(11) NOT NULL PRIMARY KEY,
  pools FLOAT NOT NULL COMMENT 'percent',
  damage FLOAT NOT NULL COMMENT 'percent',
  pool FLOAT NOT NULL COMMENT 'health, action or mind of the creatures here',
  hit FLOAT NOT NULL COMMENT 'their least damage'
) ENGINE=InnoDB DEFAULT CHARSET=utf8;
INSERT IGNORE INTO dna_levels (level, pools, damage, pool, hit) VALUES
  (1, 100, 100, 100, 35), (5, 100, 100, 200, 50), (8, 100, 100, 450, 70), (10, 100, 80, 900, 75), (12, 84, 60, 1100, 75), (14, 60, 50, 1300, 75),
  (16, 52, 48, 1400, 80), (20, 41, 52, 1800, 95), (25, 39, 55, 2900, 125), (30, 38, 54, 3400, 150), (35, 43, 55, 4100, 170), (40, 48, 60, 4800, 200),
  (50, 52, 65, 5900, 257), (60, 54, 65, 6500, 290), (75, 55, 65, 8000, 360);

-- For a sample, by the creature's level ("DNA Sampling Experience", swganh wiki).
CREATE TABLE IF NOT EXISTS dna_experience (
  level INT(11) NOT NULL PRIMARY KEY,
  points INT(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8;
INSERT IGNORE INTO dna_experience (level, points) VALUES
  (1, 52), (2, 60), (3, 68), (4, 76), (5, 84), (6, 92), (7, 101), (8, 110), (9, 119), (10, 129), (11, 138), (12, 148), (13, 158), 
  (14, 168), (15, 178), (16, 189), (17, 199), (18, 210), (19, 221), (20, 232), (21, 243), (22, 254), (23, 265), (24, 276), (25, 287), 
  (26, 299), (27, 310), (28, 322), (29, 334), (30, 346), (31, 358), (32, 370), (33, 382), (34, 394), (35, 406), (36, 418), (37, 430), 
  (38, 442), (39, 455), (40, 468), (41, 480), (42, 493), (43, 505), (44, 518), (45, 531), (46, 544), (47, 557), (48, 570), (49, 583), 
  (50, 596), (51, 609), (52, 622), (53, 635), (54, 648), (55, 662), (56, 676), (57, 690), (58, 704), (59, 718), (60, 732), (61, 746), 
  (62, 760), (63, 774), (64, 788), (65, 803), (66, 817), (67, 832), (68, 847), (69, 862), (70, 877), (71, 892), (72, 907), (73, 922), 
  (74, 937), (75, 952);

CREATE TABLE IF NOT EXISTS dna_creatures (
  kind BIGINT(20) UNSIGNED NOT NULL PRIMARY KEY COMMENT 'non_persistent_npcs',
  hardiness FLOAT NOT NULL COMMENT 'of an average sample, 1 to 1000, like the next nine',
  fortitude FLOAT NOT NULL,
  dexterity FLOAT NOT NULL,
  endurance FLOAT NOT NULL,
  intellect FLOAT NOT NULL,
  cleverness FLOAT NOT NULL,
  dependability FLOAT NOT NULL,
  courage FLOAT NOT NULL,
  fierceness FLOAT NOT NULL,
  power FLOAT NOT NULL,
  kinetic INT(11) NOT NULL COMMENT 'percent, below 0: vulnerable, like the next seven',
  energy INT(11) NOT NULL,
  blast INT(11) NOT NULL,
  stun INT(11) NOT NULL,
  elemental_heat INT(11) NOT NULL,
  elemental_cold INT(11) NOT NULL,
  elemental_acid INT(11) NOT NULL,
  elemental_electrical INT(11) NOT NULL,
  specials INT(11) NOT NULL DEFAULT 0 COMMENT 'which of them are special protections, a bit each, the first is 1',
  armored TINYINT(3) UNSIGNED NOT NULL DEFAULT 0 COMMENT '1: light armour',
  ranged TINYINT(3) UNSIGNED NOT NULL DEFAULT 0,
  attack_1 VARCHAR(32) NOT NULL DEFAULT '' COMMENT 'as the client shows it',
  attack_2 VARCHAR(32) NOT NULL DEFAULT ''
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

CREATE TABLE IF NOT EXISTS dna_skins (
  deed INT(11) UNSIGNED NOT NULL PRIMARY KEY COMMENT 'item_types',
  kind BIGINT(20) UNSIGNED NOT NULL COMMENT 'pet_kinds',
  least_level INT(11) NOT NULL COMMENT 'guide, like the other two',
  aggressive TINYINT(3) UNSIGNED NOT NULL,
  ranged TINYINT(3) UNSIGNED NOT NULL COMMENT '1: its kind attacks from afar, so a clone can'
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

-- The clones as creatures of their own, as the client has them. Written by tools/reference/bio_engineer_sql.py. What each one is like comes from
-- its deed; the lines below are only what a creature needs to be loaded.
INSERT IGNORE INTO non_persistent_npcs (id, family, species_id, loot_group_id, type, stf_variable_id, stf_file_id, level, faction, posture, moodID, state, scale) VALUES
  (23001, 8, 1, 1, 'object/mobile/shared_angler_hue.iff', 'bio_engineered_angler', 'mob/creature_names', 2, 1, 0, 0, 0, 1),
  (23002, 8, 1, 1, 'object/mobile/shared_bageraset_hue.iff', 'bio_engineered_bageraset', 'mob/creature_names', 5, 1, 0, 0, 0, 1),
  (23003, 8, 1, 1, 'object/mobile/shared_bantha_hue.iff', 'bio_engineered_bantha', 'mob/creature_names', 5, 1, 0, 0, 0, 1),
  (23004, 8, 1, 1, 'object/mobile/shared_bearded_jax_hue.iff', 'bio_engineered_bearded_jax', 'mob/creature_names', 2, 1, 0, 0, 0, 1),
  (23005, 8, 1, 1, 'object/mobile/shared_blurrg_hue.iff', 'bio_engineered_blurrg', 'mob/creature_names', 5, 1, 0, 0, 0, 1),
  (23006, 8, 1, 1, 'object/mobile/shared_boar_wolf_hue.iff', 'bio_engineered_boar_wolf', 'mob/creature_names', 2, 1, 0, 0, 0, 1),
  (23007, 8, 1, 1, 'object/mobile/shared_bocatt_hue.iff', 'bio_engineered_bocatt', 'mob/creature_names', 2, 1, 0, 0, 0, 1),
  (23008, 8, 1, 1, 'object/mobile/shared_bol_hue.iff', 'bio_engineered_bol', 'mob/creature_names', 5, 1, 0, 0, 0, 1),
  (23009, 8, 1, 1, 'object/mobile/shared_bolle_bol_hue.iff', 'bio_engineered_bolle_bol', 'mob/creature_names', 5, 1, 0, 0, 0, 1),
  (23010, 8, 1, 1, 'object/mobile/shared_bolma_hue.iff', 'bio_engineered_bolma', 'mob/creature_names', 5, 1, 0, 0, 0, 1),
  (23011, 8, 1, 1, 'object/mobile/shared_bordok_hue.iff', 'bio_engineered_bordok', 'mob/creature_names', 5, 1, 0, 0, 0, 1),
  (23012, 8, 1, 1, 'object/mobile/shared_brackaset_hue.iff', 'bio_engineered_brackaset', 'mob/creature_names', 5, 1, 0, 0, 0, 1),
  (23013, 8, 1, 1, 'object/mobile/shared_carrion_spat_hue.iff', 'bio_engineered_carrion_spat', 'mob/creature_names', 5, 1, 0, 0, 0, 1),
  (23014, 8, 1, 1, 'object/mobile/shared_choku_hue.iff', 'bio_engineered_choku', 'mob/creature_names', 2, 1, 0, 0, 0, 1),
  (23015, 8, 1, 1, 'object/mobile/shared_cu_pa_hue.iff', 'bio_engineered_cu_pa', 'mob/creature_names', 5, 1, 0, 0, 0, 1),
  (23016, 8, 1, 1, 'object/mobile/shared_dalyrake_hue.iff', 'bio_engineered_dalyrake', 'mob/creature_names', 5, 1, 0, 0, 0, 1),
  (23017, 8, 1, 1, 'object/mobile/shared_dewback_hue.iff', 'bio_engineered_dewback', 'mob/creature_names', 5, 1, 0, 0, 0, 1),
  (23018, 8, 1, 1, 'object/mobile/shared_dune_lizard_hue.iff', 'bio_engineered_dune_lizard', 'mob/creature_names', 5, 1, 0, 0, 0, 1),
  (23019, 8, 1, 1, 'object/mobile/shared_durni_hue.iff', 'bio_engineered_durni', 'mob/creature_names', 2, 1, 0, 0, 0, 1),
  (23020, 8, 1, 1, 'object/mobile/shared_eopie_hue.iff', 'bio_engineered_eopie', 'mob/creature_names', 2, 1, 0, 0, 0, 1),
  (23021, 8, 1, 1, 'object/mobile/shared_falumpaset_hue.iff', 'bio_engineered_falumpaset', 'mob/creature_names', 5, 1, 0, 0, 0, 1),
  (23022, 8, 1, 1, 'object/mobile/shared_fambaa_hue.iff', 'bio_engineered_fambaa', 'mob/creature_names', 30, 1, 0, 0, 0, 1),
  (23023, 8, 1, 1, 'object/mobile/shared_gnort_hue.iff', 'bio_engineered_gnort', 'mob/creature_names', 2, 1, 0, 0, 0, 1),
  (23024, 8, 1, 1, 'object/mobile/shared_graul_hue.iff', 'bio_engineered_graul', 'mob/creature_names', 25, 1, 0, 0, 0, 1),
  (23025, 8, 1, 1, 'object/mobile/shared_gronda_hue.iff', 'bio_engineered_gronda', 'mob/creature_names', 15, 1, 0, 0, 0, 1),
  (23026, 8, 1, 1, 'object/mobile/shared_gualama_hue.iff', 'bio_engineered_gualama', 'mob/creature_names', 5, 1, 0, 0, 0, 1),
  (23027, 8, 1, 1, 'object/mobile/shared_guf_drolg_hue.iff', 'bio_engineered_guf_drolg', 'mob/creature_names', 5, 1, 0, 0, 0, 1),
  (23028, 8, 1, 1, 'object/mobile/shared_gurnaset_hue.iff', 'bio_engineered_gurnaset', 'mob/creature_names', 5, 1, 0, 0, 0, 1),
  (23029, 8, 1, 1, 'object/mobile/shared_tusk_cat_hue.iff', 'bio_engineered_tusk_cat', 'mob/creature_names', 5, 1, 0, 0, 0, 1),
  (23030, 8, 1, 1, 'object/mobile/shared_gurreck_hue.iff', 'bio_engineered_gurreck', 'mob/creature_names', 5, 1, 0, 0, 0, 1),
  (23031, 8, 1, 1, 'object/mobile/shared_hermit_spider_hue.iff', 'bio_engineered_hermit_spider', 'mob/creature_names', 2, 1, 0, 0, 0, 1),
  (23032, 8, 1, 1, 'object/mobile/shared_huf_dun_hue.iff', 'bio_engineered_huf_dun', 'mob/creature_names', 10, 1, 0, 0, 0, 1),
  (23033, 8, 1, 1, 'object/mobile/shared_huurton_hue.iff', 'bio_engineered_huurton', 'mob/creature_names', 2, 1, 0, 0, 0, 1),
  (23034, 8, 1, 1, 'object/mobile/shared_ikopi_hue.iff', 'bio_engineered_ikopi', 'mob/creature_names', 5, 1, 0, 0, 0, 1),
  (23035, 8, 1, 1, 'object/mobile/shared_kaadu_hue.iff', 'bio_engineered_kaadu', 'mob/creature_names', 5, 1, 0, 0, 0, 1),
  (23036, 8, 1, 1, 'object/mobile/shared_murra_hue.iff', 'bio_engineered_murra', 'mob/creature_names', 5, 1, 0, 0, 0, 1),
  (23037, 8, 1, 1, 'object/mobile/shared_kima_hue.iff', 'bio_engineered_kima', 'mob/creature_names', 2, 1, 0, 0, 0, 1),
  (23038, 8, 1, 1, 'object/mobile/shared_kimogila_hue.iff', 'bio_engineered_kimogila', 'mob/creature_names', 40, 1, 0, 0, 0, 1),
  (23039, 8, 1, 1, 'object/mobile/shared_kliknik_hue.iff', 'bio_engineered_kliknik', 'mob/creature_names', 15, 1, 0, 0, 0, 1),
  (23040, 8, 1, 1, 'object/mobile/shared_krahbu_hue.iff', 'bio_engineered_krahbu', 'mob/creature_names', 2, 1, 0, 0, 0, 1),
  (23041, 8, 1, 1, 'object/mobile/shared_kusak_hue.iff', 'bio_engineered_kusak', 'mob/creature_names', 2, 1, 0, 0, 0, 1),
  (23042, 8, 1, 1, 'object/mobile/shared_kwi_hue.iff', 'bio_engineered_kwi', 'mob/creature_names', 5, 1, 0, 0, 0, 1),
  (23043, 8, 1, 1, 'object/mobile/shared_langlatch_hue.iff', 'bio_engineered_langlatch', 'mob/creature_names', 2, 1, 0, 0, 0, 1),
  (23044, 8, 1, 1, 'object/mobile/shared_malkloc_hue.iff', 'bio_engineered_malkloc', 'mob/creature_names', 20, 1, 0, 0, 0, 1),
  (23045, 8, 1, 1, 'object/mobile/shared_mawgax_hue.iff', 'bio_engineered_mawgax', 'mob/creature_names', 5, 1, 0, 0, 0, 1),
  (23046, 8, 1, 1, 'object/mobile/shared_merek_hue.iff', 'bio_engineered_merek', 'mob/creature_names', 25, 1, 0, 0, 0, 1),
  (23047, 8, 1, 1, 'object/mobile/shared_mott_hue.iff', 'bio_engineered_mott', 'mob/creature_names', 2, 1, 0, 0, 0, 1),
  (23048, 8, 1, 1, 'object/mobile/shared_narglatch_hue.iff', 'bio_engineered_narglatch', 'mob/creature_names', 5, 1, 0, 0, 0, 1),
  (23049, 8, 1, 1, 'object/mobile/shared_piket_hue.iff', 'bio_engineered_piket', 'mob/creature_names', 25, 1, 0, 0, 0, 1),
  (23050, 8, 1, 1, 'object/mobile/shared_pugoriss_hue.iff', 'bio_engineered_pugoriss', 'mob/creature_names', 5, 1, 0, 0, 0, 1),
  (23051, 8, 1, 1, 'object/mobile/shared_rancor_hue.iff', 'bio_engineered_rancor', 'mob/creature_names', 35, 1, 0, 0, 0, 1),
  (23052, 8, 1, 1, 'object/mobile/shared_roba_hue.iff', 'bio_engineered_roba', 'mob/creature_names', 2, 1, 0, 0, 0, 1),
  (23053, 8, 1, 1, 'object/mobile/shared_ronto_hue.iff', 'bio_engineered_ronto', 'mob/creature_names', 15, 1, 0, 0, 0, 1),
  (23054, 8, 1, 1, 'object/mobile/shared_corellian_sand_panther_hue.iff', 'bio_engineered_sand_panther', 'mob/creature_names', 10, 1, 0, 0, 0, 1),
  (23055, 8, 1, 1, 'object/mobile/shared_sharnaff_hue.iff', 'bio_engineered_sharnaff', 'mob/creature_names', 25, 1, 0, 0, 0, 1),
  (23056, 8, 1, 1, 'object/mobile/shared_shear_mite_hue.iff', 'bio_engineered_shear_mite', 'mob/creature_names', 2, 1, 0, 0, 0, 1),
  (23057, 8, 1, 1, 'object/mobile/shared_corellian_slice_hound_hue.iff', 'bio_engineered_slice_hound', 'mob/creature_names', 2, 1, 0, 0, 0, 1),
  (23058, 8, 1, 1, 'object/mobile/shared_snorbal_hue.iff', 'bio_engineered_snorbal', 'mob/creature_names', 15, 1, 0, 0, 0, 1),
  (23059, 8, 1, 1, 'object/mobile/shared_squall_hue.iff', 'bio_engineered_squall', 'mob/creature_names', 2, 1, 0, 0, 0, 1),
  (23060, 8, 1, 1, 'object/mobile/shared_swirl_prong_hue.iff', 'bio_engineered_swirl_prong', 'mob/creature_names', 2, 1, 0, 0, 0, 1),
  (23061, 8, 1, 1, 'object/mobile/shared_thune_hue.iff', 'bio_engineered_thune', 'mob/creature_names', 15, 1, 0, 0, 0, 1),
  (23062, 8, 1, 1, 'object/mobile/shared_torton_hue.iff', 'bio_engineered_torton', 'mob/creature_names', 20, 1, 0, 0, 0, 1),
  (23063, 8, 1, 1, 'object/mobile/shared_tybis_hue.iff', 'bio_engineered_tybis', 'mob/creature_names', 15, 1, 0, 0, 0, 1),
  (23064, 8, 1, 1, 'object/mobile/shared_veermok_hue.iff', 'bio_engineered_veermok', 'mob/creature_names', 10, 1, 0, 0, 0, 1),
  (23065, 8, 1, 1, 'object/mobile/shared_verne_hue.iff', 'bio_engineered_verne', 'mob/creature_names', 5, 1, 0, 0, 0, 1),
  (23066, 8, 1, 1, 'object/mobile/shared_vesp_hue.iff', 'bio_engineered_vesp', 'mob/creature_names', 15, 1, 0, 0, 0, 1),
  (23067, 8, 1, 1, 'object/mobile/shared_vir_vur_hue.iff', 'bio_engineered_vir_vur', 'mob/creature_names', 2, 1, 0, 0, 0, 1),
  (23068, 8, 1, 1, 'object/mobile/shared_woolamander_hue.iff', 'bio_engineered_woolamander', 'mob/creature_names', 10, 1, 0, 0, 0, 1),
  (23069, 8, 1, 1, 'object/mobile/shared_zucca_boar_hue.iff', 'bio_engineered_zucca_boar', 'mob/creature_names', 5, 1, 0, 0, 0, 1);

INSERT IGNORE INTO non_persistent_npc_attributes (npc_id, attribute_id, value, `order`)
  SELECT n.id, a.id, d.value, 0 FROM non_persistent_npcs n JOIN
    (SELECT 'creature_ham_min' AS name, '500' AS value UNION ALL SELECT 'creature_ham_max', '500' UNION ALL SELECT 'creature_health', '500' UNION ALL SELECT 'creature_action', '500'
     UNION ALL SELECT 'creature_mind', '500' UNION ALL SELECT 'creature_strength', '500' UNION ALL SELECT 'creature_constitution', '500' UNION ALL SELECT 'creature_quickness', '500'
     UNION ALL SELECT 'creature_stamina', '500' UNION ALL SELECT 'creature_focus', '500' UNION ALL SELECT 'creature_willpower', '500' UNION ALL SELECT 'creature_tohit', '30'
     UNION ALL SELECT 'creature_damage_min', '30' UNION ALL SELECT 'creature_damage_max', '40' UNION ALL SELECT 'creature_xp', '0' UNION ALL SELECT 'killer', '0' UNION ALL SELECT 'stalking', '0'
     UNION ALL SELECT 'tamable', '0' UNION ALL SELECT 'Pack', '0' UNION ALL SELECT 'Herd', '0' UNION ALL SELECT 'creature_is_roaming', '0') d
  JOIN attributes a ON a.name = CONVERT(d.name USING utf8) COLLATE utf8_general_ci
  WHERE n.id BETWEEN 23001 AND 23069 AND NOT EXISTS (SELECT 1 FROM non_persistent_npc_attributes o WHERE o.npc_id = n.id AND o.attribute_id = a.id);

INSERT IGNORE INTO pet_kinds (kind, name, device, babies, speed, size) VALUES
  (23001, 'an angler', 'angler_hue', 0, 7.4, 1),
  (23002, 'a bageraset', 'bageraset_hue', 0, 7.4, 1),
  (23003, 'a bantha', 'bantha_hue', 0, 7.4, 1),
  (23004, 'a bearded jax', 'bearded_jax_hue', 0, 7.4, 1),
  (23005, 'a blurrg', 'blurrg_hue', 0, 7.4, 1),
  (23006, 'a boar wolf', 'boar_wolf_hue', 0, 12.8, 1),
  (23007, 'a bocatt', 'bocatt_hue', 0, 12.8, 1),
  (23008, 'a bol', 'bol_hue', 0, 7.4, 1),
  (23009, 'a bolle bol', 'bolle_bol_hue', 0, 7.4, 1),
  (23010, 'a bolma', 'bolma_hue', 0, 7.4, 1),
  (23011, 'a bordok', 'bordok_hue', 0, 7.4, 1),
  (23012, 'a brackaset', 'brackaset_hue', 0, 7.4, 1),
  (23013, 'a carrion spat', 'carrion_spat_hue', 0, 7.4, 1),
  (23014, 'a choku', 'choku_hue', 0, 7.4, 1),
  (23015, 'a cu pa', 'cu_pa_hue', 0, 7.4, 1),
  (23016, 'a dalyrake', 'dalyrake_hue', 0, 7.4, 1),
  (23017, 'a dewback', 'dewback_hue', 0, 7.4, 1),
  (23018, 'a dune lizard', 'dune_lizard_hue', 0, 7.4, 1),
  (23019, 'a durni', 'durni_hue', 0, 7.4, 1),
  (23020, 'an eopie', 'eopie_hue', 0, 7.4, 1),
  (23021, 'a falumpaset', 'falumpaset_hue', 0, 7.4, 1),
  (23022, 'a fambaa', 'fambaa_hue', 0, 7.4, 1),
  (23023, 'a gnort', 'gnort_hue', 0, 7.4, 1),
  (23024, 'a graul', 'graul_hue', 0, 7.4, 1),
  (23025, 'a gronda', 'gronda_hue', 0, 7.4, 1),
  (23026, 'a gualama', 'gualama_hue', 0, 7.4, 1),
  (23027, 'a guf drolg', 'guf_drolg_hue', 0, 7.4, 1),
  (23028, 'a gurnaset', 'gurnaset_hue', 0, 7.4, 1),
  (23029, 'a gurrcat', 'tusk_cat_hue', 0, 12.8, 1),
  (23030, 'a gurreck', 'gurreck_hue', 0, 7.4, 1),
  (23031, 'a hermit spider', 'hermit_spider_hue', 0, 7.4, 1),
  (23032, 'a huf dun', 'huf_dun_hue', 0, 7.4, 1),
  (23033, 'a huurton', 'huurton_hue', 0, 7.4, 1),
  (23034, 'an ikopi', 'ikopi_hue', 0, 7.4, 1),
  (23035, 'a kaadu', 'kaadu_hue', 0, 7.4, 1),
  (23036, 'a kahmurra', 'murra_hue', 0, 7.4, 1),
  (23037, 'a kima', 'kima_hue', 0, 7.4, 1),
  (23038, 'a kimogila', 'kimogila_hue', 0, 7.4, 1),
  (23039, 'a kliknik', 'kliknik_hue', 0, 7.4, 1),
  (23040, 'a krahbu', 'krahbu_hue', 0, 7.4, 1),
  (23041, 'a kusak', 'kusak_hue', 0, 12.8, 1),
  (23042, 'a kwi', 'kwi_hue', 0, 7.4, 1),
  (23043, 'a langlatch', 'langlatch_hue', 0, 12.8, 1),
  (23044, 'a malkloc', 'malkloc_hue', 0, 7.4, 1),
  (23045, 'a mawgax', 'mawgax_hue', 0, 7.4, 1),
  (23046, 'a merek', 'merek_hue', 0, 7.4, 1),
  (23047, 'a mott', 'mott_hue', 0, 7.4, 1),
  (23048, 'a narglatch', 'narglatch_hue', 0, 12.8, 1),
  (23049, 'a piket', 'piket_hue', 0, 7.4, 1),
  (23050, 'a pugoriss', 'pugoriss_hue', 0, 7.4, 1),
  (23051, 'a rancor', 'rancor_hue', 0, 7.4, 1),
  (23052, 'a roba', 'roba_hue', 0, 7.4, 1),
  (23053, 'a ronto', 'ronto_hue', 0, 7.4, 1),
  (23054, 'a razor cat', 'corellian_sand_panther_hue', 0, 12.8, 1),
  (23055, 'a sharnaff', 'sharnaff_hue', 0, 7.4, 1),
  (23056, 'a shear mite', 'shear_mite_hue', 0, 7.4, 1),
  (23057, 'a slice hound', 'corellian_slice_hound_hue', 0, 12.8, 1),
  (23058, 'a snorbal', 'snorbal_hue', 0, 7.4, 1),
  (23059, 'a squall', 'squall_hue', 0, 7.4, 1),
  (23060, 'a swirl prong', 'swirl_prong_hue', 0, 7.4, 1),
  (23061, 'a thune', 'thune_hue', 0, 7.4, 1),
  (23062, 'a torton', 'torton_hue', 0, 7.4, 1),
  (23063, 'a tybis', 'tybis_hue', 0, 7.4, 1),
  (23064, 'a veermok', 'veermok_hue', 0, 7.4, 1),
  (23065, 'a verne', 'verne_hue', 0, 7.4, 1),
  (23066, 'a vesp', 'vesp_hue', 0, 7.4, 1),
  (23067, 'a vir vur', 'vir_vur_hue', 0, 7.4, 1),
  (23068, 'a woolamander', 'woolamander_hue', 0, 7.4, 1),
  (23069, 'a zucca boar', 'zucca_boar_hue', 0, 7.4, 1);

INSERT IGNORE INTO dna_skins (deed, kind, least_level, aggressive, ranged) VALUES
  (1617, 23001, 2, 1, 1),
  (1618, 23002, 5, 0, 1),
  (1619, 23003, 5, 0, 0),
  (1620, 23004, 2, 0, 0),
  (1621, 23005, 5, 0, 1),
  (1622, 23006, 2, 1, 0),
  (1623, 23007, 2, 1, 1),
  (1624, 23008, 5, 0, 0),
  (1625, 23009, 5, 0, 1),
  (1626, 23010, 5, 0, 0),
  (1627, 23011, 5, 1, 0),
  (1628, 23012, 5, 0, 0),
  (1629, 23013, 5, 0, 0),
  (1630, 23014, 2, 1, 0),
  (1631, 23015, 5, 0, 1),
  (1632, 23016, 5, 0, 1),
  (1659, 23017, 5, 0, 0),
  (1660, 23018, 5, 1, 1),
  (1661, 23019, 2, 0, 0),
  (1662, 23020, 2, 0, 0),
  (1663, 23021, 5, 0, 0),
  (1664, 23022, 30, 0, 0),
  (1665, 23023, 2, 0, 0),
  (1666, 23024, 25, 1, 0),
  (1667, 23025, 15, 0, 0),
  (1668, 23026, 5, 0, 0),
  (1669, 23027, 5, 0, 0),
  (1670, 23028, 5, 0, 0),
  (1671, 23029, 5, 0, 0),
  (1672, 23030, 5, 0, 0),
  (1673, 23031, 2, 0, 1),
  (1674, 23032, 10, 0, 0),
  (1675, 23033, 2, 1, 0),
  (1676, 23034, 5, 0, 0),
  (1677, 23035, 5, 0, 0),
  (1678, 23036, 5, 0, 0),
  (1679, 23037, 2, 0, 0),
  (1680, 23038, 40, 1, 1),
  (1681, 23039, 15, 1, 1),
  (1682, 23040, 2, 0, 0),
  (1683, 23041, 2, 1, 0),
  (1684, 23042, 5, 0, 1),
  (1685, 23043, 2, 1, 0),
  (1686, 23044, 20, 0, 0),
  (1687, 23045, 5, 0, 0),
  (1688, 23046, 25, 0, 1),
  (1689, 23047, 2, 0, 0),
  (1690, 23048, 5, 1, 0),
  (1691, 23049, 25, 0, 0),
  (1692, 23050, 5, 0, 0),
  (1693, 23051, 35, 1, 0),
  (1694, 23052, 2, 0, 0),
  (1695, 23053, 15, 0, 0),
  (1696, 23054, 10, 0, 0),
  (1697, 23055, 25, 0, 0),
  (1698, 23056, 2, 1, 1),
  (1699, 23057, 2, 0, 0),
  (1700, 23058, 15, 0, 0),
  (1701, 23059, 2, 0, 1),
  (1702, 23060, 2, 0, 0),
  (1703, 23061, 15, 0, 0),
  (1704, 23062, 20, 0, 0),
  (1705, 23063, 15, 0, 0),
  (1706, 23064, 10, 0, 0),
  (1707, 23065, 5, 0, 0),
  (1708, 23066, 15, 1, 1),
  (1709, 23067, 2, 0, 0),
  (1710, 23068, 10, 1, 0),
  (1711, 23069, 5, 0, 0);

-- Those that attack on sight in the wild also kill whoever they have brought down.
INSERT IGNORE INTO non_persistent_npc_attributes (npc_id, attribute_id, value, `order`)
  SELECT s.kind, a.id, '1', 0 FROM dna_skins s JOIN attributes a ON a.name = 'creature_is_aggressive' WHERE s.aggressive = 1
    AND NOT EXISTS (SELECT 1 FROM non_persistent_npc_attributes o WHERE o.npc_id = s.kind AND o.attribute_id = a.id);
UPDATE non_persistent_npc_attributes v JOIN attributes a ON a.id = v.attribute_id AND a.name = 'killer' JOIN dna_skins s ON s.kind = v.npc_id SET v.value = s.aggressive;

-- Samples. ------------------------------------------------------------------------------------------------------------------

INSERT IGNORE INTO item_types (id, object_string, stf_name, stf_file, stf_detail_name, stf_detail_file, bazaar_category, equipSlots, equipRestrictions, complete, b_isSitable, container) VALUES
  (9201, 'object/tangible/component/dna/shared_dna_sample_very_low.iff', 'very_low_quality_dna', 'craft_dna_components_n', 'very_low_quality_dna', 'craft_dna_components_d', 262154, 0, 0, 'No', 0, 0),
  (9202, 'object/tangible/component/dna/shared_dna_sample_low.iff', 'low_quality_dna', 'craft_dna_components_n', 'low_quality_dna', 'craft_dna_components_d', 262154, 0, 0, 'No', 0, 0),
  (9203, 'object/tangible/component/dna/shared_dna_sample_below_average.iff', 'below_average_quality_dna', 'craft_dna_components_n', 'below_average_quality_dna', 'craft_dna_components_d', 262154, 0, 0, 'No', 0, 0),
  (9204, 'object/tangible/component/dna/shared_dna_sample_average.iff', 'average_quality_dna', 'craft_dna_components_n', 'average_quality_dna', 'craft_dna_components_d', 262154, 0, 0, 'No', 0, 0),
  (9205, 'object/tangible/component/dna/shared_dna_sample_above_average.iff', 'above_average_quality_dna', 'craft_dna_components_n', 'above_average_quality_dna', 'craft_dna_components_d', 262154, 0, 0, 'No', 0, 0),
  (9206, 'object/tangible/component/dna/shared_dna_sample_high.iff', 'high_quality_dna', 'craft_dna_components_n', 'high_quality_dna', 'craft_dna_components_d', 262154, 0, 0, 'No', 0, 0),
  (9207, 'object/tangible/component/dna/shared_dna_sample_very_high.iff', 'very_high_quality_dna', 'craft_dna_components_n', 'very_high_quality_dna', 'craft_dna_components_d', 262154, 0, 0, 'No', 0, 0);
INSERT IGNORE INTO item_family_attribute_defaults (family_id, item_type_id, attribute_id, attribute_value, attribute_value_max, attribute_order, attribute_type) VALUES
  (13, 9201, 1, '1', '', 2, 0), (13, 9201, 566, '@craft_dna_components_n:very_low_quality_dna', '', 1, 2),
  (13, 9202, 1, '1', '', 2, 0), (13, 9202, 566, '@craft_dna_components_n:low_quality_dna', '', 1, 2),
  (13, 9203, 1, '1', '', 2, 0), (13, 9203, 566, '@craft_dna_components_n:below_average_quality_dna', '', 1, 2),
  (13, 9204, 1, '1', '', 2, 0), (13, 9204, 566, '@craft_dna_components_n:average_quality_dna', '', 1, 2),
  (13, 9205, 1, '1', '', 2, 0), (13, 9205, 566, '@craft_dna_components_n:above_average_quality_dna', '', 1, 2),
  (13, 9206, 1, '1', '', 2, 0), (13, 9206, 566, '@craft_dna_components_n:high_quality_dna', '', 1, 2),
  (13, 9207, 1, '1', '', 2, 0), (13, 9207, 566, '@craft_dna_components_n:very_high_quality_dna', '', 1, 2);

-- What is written on things and never shown: a sample's special protections; a clone's template, for samples of it.
INSERT IGNORE INTO attributes (name, internal, attribute_internal_description) VALUES
  ('dna_special', 1, ''), ('dna_profile', 1, ''),
  ('cat_skill_mod_bonus.@stat_n:tame_non_aggro', 0, ''), ('cat_skill_mod_bonus.@stat_n:tame_aggro', 0, ''), ('cat_skill_mod_bonus.@stat_n:mask_scent', 0, '');
INSERT IGNORE INTO attributes (name, internal, attribute_internal_description)
  SELECT CONCAT(c.category, '.armor_eff_', r.resist), 0, '' FROM
    (SELECT 'cat_armor_effectiveness' AS category UNION ALL SELECT 'cat_armor_special_protection' UNION ALL SELECT 'cat_armor_vulnerability') c,
    (SELECT 'kinetic' AS resist UNION ALL SELECT 'energy' UNION ALL SELECT 'blast' UNION ALL SELECT 'stun' UNION ALL SELECT 'elemental_heat' UNION ALL SELECT 'elemental_cold'
     UNION ALL SELECT 'elemental_acid' UNION ALL SELECT 'elemental_electrical') r;

-- Their schematics. ---------------------------------------------------------------------------------------------------------

-- 36 creatures asked for a sample or for a template that doesn't exist where the client wants the generic one: they couldn't be made.
UPDATE draft_slots d JOIN draft_schematics_slots l ON l.draft_slot_id = d.id JOIN schem_crc c ON c.crc = l.schematic_id
  SET d.resource_name = 'object/tangible/component/dna/shared_dna_template_generic.iff'
  WHERE c.object_string LIKE 'object/draft_schematic/bio_engineer/creature/%' AND d.component_name = 'dna_template';
-- No tissue fitted into synthetic cloth.
UPDATE draft_slots d JOIN draft_schematics_slots l ON l.draft_slot_id = d.id JOIN schem_crc c ON c.crc = l.schematic_id
  SET d.resource_name = 'object/tangible/component/bio/shared_base_bio_component_clothing_casual.iff'
  WHERE c.name = 'clothing_synthetic_cloth' AND d.component_name = 'enhancement';
-- What goes into them, as the swganh wiki and players' guides have it: advanced parts fit where plain ones are asked for, not the other way round.
UPDATE draft_slots d JOIN draft_schematics_slots l ON l.draft_slot_id = d.id JOIN schem_crc c ON c.crc = l.schematic_id
  SET d.resource_name = REPLACE(d.resource_name, '_advanced.iff', '.iff')
  WHERE c.name IN ('pet_vitapack_a', 'pet_vitapack_c') AND d.component_name IN ('delivery_medium', 'drug_strength_compound');
UPDATE draft_slots d JOIN draft_schematics_slots l ON l.draft_slot_id = d.id JOIN schem_crc c ON c.crc = l.schematic_id
  SET d.resource_name = 'object/tangible/component/weapon/shared_chemical_dispersion_mechanism_advanced.iff'
  WHERE c.name = 'pet_stimpack_c' AND d.component_name = 'drug_duration_compound';
UPDATE draft_slots d JOIN draft_schematics_slots l ON l.draft_slot_id = d.id JOIN schem_crc c ON c.crc = l.schematic_id
  SET d.resource_name = 'meat_reptillian', d.amount = 20
  WHERE c.name = 'bio_component_clothing_field_cover' AND d.component_name = 'light_reactive_chemicals';

-- Complexity and experience as in the client's schematics. "Crafting Generic DNA Templates" brings experience in sampling (wiki).
UPDATE draft_schematics SET complexity = 21 WHERE object_string = 'object/draft_schematic/bio_engineer/bio_component/bio_component_clothing_field_camo.iff' AND complexity = 22;
UPDATE draft_schematics SET complexity = 26 WHERE object_string = 'object/draft_schematic/bio_engineer/bio_component/bio_component_clothing_field_camo_2.iff' AND complexity = 27;
UPDATE draft_schematic_manufacture_defaults d JOIN schem_crc c ON c.crc = d.schematic_id SET d.attribute_value = 225 WHERE c.name = 'creature_hermit_spider' AND d.attribute_id = 20;
UPDATE draft_schematic_manufacture_defaults d JOIN schem_crc c ON c.crc = d.schematic_id SET d.attribute_value = 3 WHERE c.name = 'dna_template_generic' AND d.attribute_id = 21;

-- Melee defence of the toughened fibres: 1 to 3, in the client.
UPDATE draft_craft_item_attribute_link l JOIN draft_craft_batches b ON b.list_id = l.list_id JOIN draft_schematics s ON s.weightsbatch_id = b.id JOIN attributes a ON a.id = l.item_attribute
  SET l.attribute_max = 3 WHERE s.object_string LIKE '%/bio_component_clothing_field_defense.iff' AND a.name = 'mod_val_five';
-- "20% flavor, 50% overall quality, 30% potential energy" for all tissues (wiki); pet stimpacks' charges by quality and unit toughness, as the client is told.
UPDATE draft_craft_attribute_weights w JOIN draft_craft_batches b ON b.list_id = w.id JOIN draft_schematics s ON s.weightsbatch_id = b.id
  SET w.distribution = CASE w.type WHEN 5 THEN 2 WHEN 7 THEN 3 ELSE 5 END WHERE s.object_string LIKE 'object/draft_schematic/bio_engineer/bio_component/%' AND w.type IN (5, 7, 8);
UPDATE draft_experiment_lists w JOIN draft_experiment_batches b ON b.list_id = w.id JOIN draft_schematics s ON s.weightsbatch_id = b.id
  SET w.distribution = CASE w.datatype WHEN 5 THEN 2 WHEN 7 THEN 3 ELSE 5 END WHERE s.object_string LIKE 'object/draft_schematic/bio_engineer/bio_component/%' AND w.datatype IN (5, 7, 8);
UPDATE draft_craft_attribute_weights w JOIN draft_craft_batches b ON b.list_id = w.id JOIN draft_schematics s ON s.weightsbatch_id = b.id
  JOIN draft_craft_item_attribute_link l ON l.list_id = b.list_id JOIN attributes a ON a.id = l.item_attribute
  SET w.type = 10 WHERE s.object_string LIKE 'object/draft_schematic/bio_engineer/utilities/pet_stimpack_%' AND a.name = 'charges' AND w.type = 7;

-- The skills that teach most of them bring no skill mod: assembly was a matter of artisans, and there were no points to experiment with.
CREATE TABLE IF NOT EXISTS schematic_experiment_mods (
  schematic_group INT(11) UNSIGNED NOT NULL PRIMARY KEY,
  skillmod_id INT(11) UNSIGNED NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8;
INSERT IGNORE INTO schematic_assembly_mods (schematic_group, skillmod_id)
  SELECT DISTINCT s.group_id, 108 FROM draft_schematics s WHERE s.object_string LIKE 'object/draft_schematic/bio_engineer/%';
INSERT IGNORE INTO schematic_experiment_mods (schematic_group, skillmod_id)
  SELECT DISTINCT s.group_id, 109 FROM draft_schematics s WHERE s.object_string LIKE 'object/draft_schematic/bio_engineer/%';

-- "You will get the option to choose a customized color for your creature": the palettes of the client's bodies (tools/client/crafting_colors_sql.py).
DELETE FROM draft_schematic_customization WHERE batchId IN (SELECT s.weightsbatch_id FROM draft_schematics s WHERE s.object_string LIKE 'object/draft_schematic/bio_engineer/creature/%');
INSERT INTO draft_schematic_customization (attribute, cust_attribute, palette_size, default_value, batchId) VALUES
  ('private/index_color_1', 2, 31, 0, 63),  -- creature_angler, creature_spider.pal
  ('private/index_color_1', 2, 31, 0, 64),  -- creature_bageraset, creature_camel_earthtones.pal
  ('private/index_color_1', 2, 31, 16, 65),  -- creature_bantha, creature_bantha_earthtones.pal
  ('private/index_color_1', 2, 95, 0, 66),  -- creature_bearded_jax, creature_bearded_jax.pal
  ('private/index_color_2', 1, 1, 0, 66),  -- creature_bearded_jax, white.pal
  ('private/index_color_1', 2, 31, 0, 67),  -- creature_blurrg, creature_tauntaun.pal
  ('private/index_color_1', 2, 31, 0, 68),  -- creature_boar_wolf, creature_zucca_boar_earthtones.pal
  ('private/index_color_1', 2, 31, 0, 69),  -- creature_bocatt, creature_dune_lizard_earthtones.pal
  ('private/index_color_1', 2, 31, 0, 70),  -- creature_bol, creature_dewback.pal
  ('private/index_color_1', 2, 31, 0, 71),  -- creature_bolle_bol, creature_giraffe.pal
  ('private/index_color_1', 2, 31, 0, 72),  -- creature_bolma, creature_dewback.pal
  ('private/index_color_1', 2, 31, 1, 73),  -- creature_bordok, creature_horse.pal
  ('private/index_color_1', 2, 31, 0, 74),  -- creature_brackaset, creature_camel_earthtones.pal
  ('private/index_color_1', 2, 31, 1, 75),  -- creature_carrion_spat, creature_kaadu.pal
  ('private/index_color_1', 2, 31, 1, 76),  -- creature_choku, creature_canine.pal
  ('private/index_color_1', 2, 31, 0, 77),  -- creature_cu_pa, creature_tauntaun.pal
  ('private/index_color_1', 2, 31, 1, 78),  -- creature_dalyrake, creature_insect_mantis.pal
  ('private/index_color_1', 2, 31, 0, 79),  -- creature_dewback, creature_dewback.pal
  ('private/index_color_1', 2, 31, 0, 80),  -- creature_dune_lizard, creature_dune_lizard_earthtones.pal
  ('private/index_color_1', 2, 31, 0, 81),  -- creature_durni, creature_rabbit.pal
  ('private/index_color_1', 2, 31, 0, 82),  -- creature_eopie, creature_camel_earthtones.pal
  ('private/index_color_1', 2, 31, 0, 83),  -- creature_falumpaset, creature_camel_earthtones.pal
  ('private/index_color_1', 2, 31, 13, 84),  -- creature_fambaa, creature_fambaa.pal
  ('private/index_color_1', 2, 31, 0, 85),  -- creature_gnort, creature_rabbit.pal
  ('private/index_color_1', 2, 31, 0, 86),  -- creature_graul, creature_rancor.pal
  ('private/index_color_1', 2, 31, 0, 87),  -- creature_gronda, creature_elephant.pal
  ('private/index_color_1', 2, 31, 1, 88),  -- creature_gualama, creature_horse.pal
  ('private/index_color_1', 2, 31, 0, 89),  -- creature_guf_drolg, creature_dewback.pal
  ('private/index_color_1', 2, 31, 0, 90),  -- creature_gurnaset, creature_camel_earthtones.pal
  ('private/index_color_1', 2, 31, 1, 91),  -- creature_gurrcat, creature_cat_predatory.pal
  ('private/index_color_1', 2, 31, 1, 92),  -- creature_gurreck, creature_cat_predatory.pal
  ('private/index_color_1', 2, 31, 0, 93),  -- creature_hermit_spider, creature_spider.pal
  ('private/index_color_1', 2, 31, 0, 94),  -- creature_huf_dun, creature_fambaa.pal
  ('private/index_color_1', 2, 31, 1, 95),  -- creature_huurton, creature_canine.pal
  ('private/index_color_1', 2, 31, 0, 96),  -- creature_ikopi, creature_goat.pal
  ('private/index_color_1', 2, 31, 1, 97),  -- creature_kaadu, creature_kaadu.pal
  ('private/index_color_1', 2, 31, 0, 98),  -- creature_kahmurra, creature_goat.pal
  ('private/index_color_1', 2, 95, 0, 99),  -- creature_kima, creature_bearded_jax.pal
  ('private/index_color_1', 2, 31, 1, 100),  -- creature_kimogila, creature_lizard_giant.pal
  ('private/index_color_1', 2, 31, 1, 101),  -- creature_kliknik, creature_insect_mantis.pal
  ('private/index_color_1', 2, 31, 1, 102),  -- creature_krahbu, creature_horse.pal
  ('private/index_color_1', 2, 31, 1, 103),  -- creature_kusak, creature_canine.pal
  ('private/index_color_1', 2, 31, 0, 104),  -- creature_kwi, creature_tauntaun.pal
  ('private/index_color_1', 2, 95, 0, 105),  -- creature_langlatch, creature_langlatch.pal
  ('private/index_color_1', 2, 31, 0, 106),  -- creature_malkloc, creature_fambaa.pal
  ('private/index_color_1', 2, 31, 1, 107),  -- creature_mawgax, creature_kaadu.pal
  ('private/index_color_1', 2, 31, 1, 108),  -- creature_merek, creature_insect_mantis.pal
  ('private/index_color_1', 2, 31, 0, 109),  -- creature_mott, creature_zucca_boar_earthtones.pal
  ('private/index_color_1', 2, 31, 1, 110),  -- creature_narglatch, creature_cat_predatory.pal
  ('private/index_color_1', 2, 31, 0, 111),  -- creature_piket, creature_giraffe.pal
  ('private/index_color_1', 2, 31, 1, 112),  -- creature_pugoriss, creature_kaadu.pal
  ('private/index_color_1', 2, 31, 23, 113),  -- creature_rancor, creature_rancor.pal
  ('private/index_color_1', 2, 31, 0, 114),  -- creature_roba, creature_zucca_boar_earthtones.pal
  ('private/index_color_1', 2, 31, 15, 115),  -- creature_ronto, creature_giraffe.pal
  ('private/index_color_1', 2, 31, 1, 116),  -- creature_sand_panther, creature_cat_predatory.pal
  ('private/index_color_1', 2, 31, 0, 117),  -- creature_sharnaff, creature_giraffe.pal
  ('private/index_color_1', 2, 31, 0, 118),  -- creature_shear_mite, creature_spider.pal
  ('private/index_color_1', 2, 31, 1, 119),  -- creature_slice_hound, creature_canine.pal
  ('private/index_color_1', 2, 31, 0, 120),  -- creature_snorbal, creature_elephant.pal
  ('private/index_color_1', 2, 31, 0, 121),  -- creature_squall, creature_rabbit.pal
  ('private/index_color_1', 2, 31, 0, 122),  -- creature_swirl_prong, creature_goat.pal
  ('private/index_color_1', 2, 31, 0, 123),  -- creature_thune, creature_elephant.pal
  ('private/index_color_1', 2, 31, 0, 124),  -- creature_torton, creature_fambaa.pal
  ('private/index_color_1', 2, 31, 1, 125),  -- creature_tybis, creature_horse.pal
  ('private/index_color_2', 1, 31, 0, 126),  -- creature_veermok, creature_veermok.pal
  ('private/index_color_1', 2, 31, 0, 127),  -- creature_verne, creature_goat.pal
  ('private/index_color_1', 2, 31, 0, 128),  -- creature_vesp, creature_dune_lizard_earthtones.pal
  ('private/index_color_1', 2, 31, 0, 129),  -- creature_vir_vur, creature_rabbit.pal
  ('private/index_color_1', 2, 31, 1, 130),  -- creature_woolamander, creature_simian_monkey.pal
  ('private/index_color_1', 2, 31, 0, 131);  -- creature_zucca_boar, creature_zucca_boar_earthtones.pal

-- What people take from animals without a fight (docs/SCOUT.md): some of the bio-engineers' things are made of milk and eggs. ----------
INSERT IGNORE INTO scout_settings (name, value, source) VALUES
  ('milk_range', 5, 'metres; guide (the wiki has 3)'),
  ('milk_seconds', 7, 'between two messages, of which there are four; wiki'),
  ('milk_least', 2.8, 'units for each level: 2 to 4 were seen (wiki), and 40 percent more since publish 13.1'),
  ('milk_most', 5.6, 'the same, at most'),
  ('lair_searchable', 75, 'percent of the lairs of animals; wiki'),
  ('lair_range', 6, 'metres; wiki'),
  ('lair_eggs', 75, 'percent that there are some; reconstructed'),
  ('lair_eggs_least', 8, 'units; wiki'),
  ('lair_eggs_most', 17, 'units; wiki');

-- Things and deeds. All of it or nothing: a function is part of its caller's transaction. -------------------------------------------

DROP FUNCTION IF EXISTS sf_ThingWithLines;
DROP FUNCTION IF EXISTS sf_DnaOfDeed;
DROP FUNCTION IF EXISTS sf_PetOfDeed;

DELIMITER $$

-- A thing of its kind with these lines, [{"name": "...", "value": "..."}], for somebody's inventory: its id, or -7 for a line the server doesn't know.
CREATE FUNCTION sf_ThingWithLines(family_ INT(11), type_ INT(11), parent_ BIGINT(20) UNSIGNED, lines_ TEXT CHARSET utf8) RETURNS BIGINT(20) SQL SECURITY INVOKER
BEGIN
  DECLARE thing BIGINT(20) DEFAULT NULL;
  DECLARE known, place INT DEFAULT 0;
  DECLARE line INT DEFAULT NULL;
  SELECT COUNT(DISTINCT a.id) INTO known FROM JSON_TABLE(lines_, '$[*]' COLUMNS (name VARCHAR(255) PATH '$.name')) c
    INNER JOIN attributes a ON a.name = CONVERT(c.name USING utf8) COLLATE utf8_general_ci;
  IF known <> JSON_LENGTH(lines_) THEN
    RETURN -7;
  END IF;
  SET thing = sf_DefaultItemCreate(family_, type_, parent_, 0, 99, 0, 0, 0, '');
  -- One after the other: an INSERT ... SELECT would keep the table's counter to itself.
  WHILE place < known DO
    SELECT a.id INTO line FROM attributes a WHERE a.name = CONVERT(JSON_VALUE(lines_, CONCAT('$[', place, '].name')) USING utf8) COLLATE utf8_general_ci;
    INSERT INTO item_attributes (item_id, attribute_id, value, `order`) VALUES (thing, line, JSON_VALUE(lines_, CONCAT('$[', place, '].value')), 10 + place);
    SET place = place + 1;
  END WHILE;
  RETURN thing;
END $$

-- A sample of a deed that lies in his inventory (type_ 0: he got none), and the deed is gone if gone_. The sample's id, 0 without one, -1 no such deed.
CREATE FUNCTION sf_DnaOfDeed(deed_ BIGINT(20) UNSIGNED, who_ BIGINT(20) UNSIGNED, type_ INT(11), lines_ TEXT CHARSET utf8, gone_ INT) RETURNS BIGINT(20) SQL SECURITY INVOKER
BEGIN
  DECLARE there INT DEFAULT 0;
  DECLARE made BIGINT(20) DEFAULT 0;
  SELECT COUNT(*) INTO there FROM items i INNER JOIN dna_skins s ON s.deed = i.item_type WHERE i.id = deed_ AND i.parent_id = who_ + 1 FOR UPDATE;
  IF there = 0 THEN
    RETURN -1;
  END IF;
  IF type_ > 0 THEN
    SET made = sf_ThingWithLines(13, type_, who_ + 1, lines_);
  END IF;
  IF gone_ <> 0 THEN
    DELETE FROM item_attributes WHERE item_id = deed_;
    DELETE FROM item_customization WHERE id = deed_;
    DELETE FROM items WHERE id = deed_;
  END IF;
  RETURN made;
END $$

-- The pet of a deed that lies in his inventory, for his datapad, and the deed is gone: its number, -1 no such deed, -2 he has as many as he can.
CREATE FUNCTION sf_PetOfDeed(deed_ BIGINT(20) UNSIGNED, who_ BIGINT(20) UNSIGNED, kind_ BIGINT(20) UNSIGNED, own_ TEXT CHARSET utf8, now_ BIGINT(20), most_ INT) RETURNS BIGINT(20) SQL SECURITY INVOKER
BEGIN
  DECLARE there INT DEFAULT 0;
  DECLARE made BIGINT(20) DEFAULT 0;
  DECLARE first_color, second_color INT DEFAULT NULL;
  SELECT COUNT(*) INTO there FROM items i INNER JOIN dna_skins s ON s.deed = i.item_type AND s.kind = kind_ WHERE i.id = deed_ AND i.parent_id = who_ + 1 FOR UPDATE;
  IF there = 0 THEN
    RETURN -1;
  END IF;
  -- 511 is how the first colour of a palette is written there
  SELECT IF(MAX(c.`2`) = 511, 0, NULLIF(MAX(c.`2`), 0)), IF(MAX(c.`1`) = 511, 0, NULLIF(MAX(c.`1`), 0)) INTO first_color, second_color FROM item_customization c WHERE c.id = deed_;
  SET made = sf_PetCreate(who_, kind_, CONCAT(own_, IF(first_color IS NULL, '', CONCAT(';color1=', first_color)), IF(second_color IS NULL, '', CONCAT(';color2=', second_color))), now_, most_);
  IF made > 0 THEN
    DELETE FROM item_attributes WHERE item_id = deed_;
    DELETE FROM item_customization WHERE id = deed_;
    DELETE FROM items WHERE id = deed_;
  END IF;
  RETURN made;
END $$

DELIMITER ;
