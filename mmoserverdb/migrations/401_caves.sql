-- The caves, bunkers and temples of the planets that stood empty have their people and animals (docs/SPAWNS.md, "The caves and bunkers of the
-- planets"), written by tools/reference/caves_sql.py: edit that, not this. No scripts: lairs that nobody sees, one for each group.
--
-- Needs migration 360. Safe to run twice; without it the places are empty.
USE swganh;

-- as those that are there already, except for what is said here
CREATE TEMPORARY TABLE new_kinds (id INT UNSIGNED NOT NULL PRIMARY KEY, like_name VARCHAR(80) NOT NULL, like_level INT NOT NULL, model VARCHAR(160) NOT NULL, name VARCHAR(80) NOT NULL, level INT NOT NULL)
  DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;
CREATE TEMPORARY TABLE new_values (id INT UNSIGNED NOT NULL, name VARCHAR(80) NOT NULL, value VARCHAR(255) NOT NULL, PRIMARY KEY (id, name)) DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;
INSERT INTO new_kinds VALUES
  (25701, 'gaping_spider_hunter', 44, 'object/mobile/shared_gaping_spider.iff', 'cave_gaping_spider', 26),
  (25702, 'gaping_spider_hunter', 44, 'object/mobile/shared_gaping_spider.iff', 'cave_gaping_spider_hunter', 45),
  (25703, 'gaping_spider_recluse', 44, 'object/mobile/shared_gaping_spider_recluse.iff', 'cave_gaping_spider_recluse', 45),
  (25704, 'gaping_spider_queen', 47, 'object/mobile/shared_gaping_spider_queen.iff', 'cave_gaping_spider_queen', 42),
  (25705, 'gaping_spider_recluse', 44, 'object/mobile/shared_gaping_spider_recluse.iff', 'cave_gaping_spider_recluse_queen', 66),
  (25706, 'nightsister_initiate', 50, 'object/mobile/shared_dressed_dathomir_spider_nightsister_initiate.iff', 'spider_nightsister_initiate', 50),
  (25707, 'nightsister_sentry', 20, 'object/mobile/shared_dressed_dathomir_spider_nightsister_guardian.iff', 'spider_nightsister_sentry', 20),
  (25708, 'nightsister_ranger', 75, 'object/mobile/shared_dressed_dathomir_spider_nightsister_crawler.iff', 'spider_nightsister_crawler', 75),
  (25709, 'nightsister_rancor_tamer', 75, 'object/mobile/shared_dressed_dathomir_spider_nightsister_web_dancer.iff', 'spider_nightsister_web_dancer', 75),
  (25710, 'nightsister_stalker', 85, 'object/mobile/shared_dressed_dathomir_spider_nightsister_stalker.iff', 'spider_nightsister_stalker', 85),
  (25711, 'nightsister_stalker', 85, 'object/mobile/shared_dressed_dathomir_spider_nightsister_sentinel.iff', 'spider_nightsister_sentinel', 85),
  (25712, 'nightsister_spell_weaver', 100, 'object/mobile/shared_dressed_dathomir_spider_nightsister_spellweaver.iff', 'spider_nightsister_spell_weaver', 100),
  (25713, 'nightsister_protector', 120, 'object/mobile/shared_dressed_dathomir_spider_nightsister_protector.iff', 'spider_nightsister_protector', 120),
  (25714, 'nightsister_protector', 120, 'object/mobile/shared_dressed_dathomir_spider_nightsister_elder.iff', 'spider_nightsister_elder', 120),
  (25715, 'giant_decay_mite_hatchling', 7, 'object/mobile/shared_decay_mite.iff', 'giant_decay_mite_harvester', 9),
  (25716, 'giant_decay_mite_hatchling', 7, 'object/mobile/shared_decay_mite.iff', 'giant_decay_mite_protector', 11),
  (25717, 'giant_decay_mite_hatchling', 7, 'object/mobile/shared_decay_mite.iff', 'giant_decay_mite_soldier', 14),
  (25718, 'giant_decay_mite_hatchling', 7, 'object/mobile/shared_decay_mite.iff', 'giant_decay_mite_sentry', 16),
  (25719, 'giant_decay_mite_hatchling', 7, 'object/mobile/shared_decay_mite.iff', 'giant_decay_mite_royal_guardian', 20),
  (25720, 'giant_decay_mite_hatchling', 7, 'object/mobile/shared_decay_mite.iff', 'giant_decay_mite_queen', 22),
  (25721, 'fynock', 12, 'object/mobile/shared_fynock.iff', 'giant_fynock', 42),
  (25722, 'torton', 24, 'object/mobile/shared_shallow_torton.iff', 'torton_pygmy_juvenile', 9),
  (25723, 'torton', 24, 'object/mobile/shared_shallow_torton.iff', 'torton_pygmy_adolescent', 14),
  (25724, 'torton', 24, 'object/mobile/shared_shallow_torton.iff', 'torton_pygmy_adult', 17),
  (25725, 'torton', 24, 'object/mobile/shared_shallow_torton.iff', 'torton_pygmy_protector', 20),
  (25726, 'torton', 24, 'object/mobile/shared_shallow_torton.iff', 'torton_pygmy_mature', 23),
  (25727, 'torton', 24, 'object/mobile/shared_shallow_torton.iff', 'torton_pygmy_matriarch', 26),
  (25728, 'great_borgle', 14, 'object/mobile/shared_borgle.iff', 'borgle_harvester', 10),
  (25729, 'great_borgle', 14, 'object/mobile/shared_borgle.iff', 'borgle_protector', 12),
  (25730, 'great_borgle', 14, 'object/mobile/shared_great_borgle.iff', 'borgle_matriarch', 13),
  (25731, 'mutant_bark_mite_hatchling', 10, 'object/mobile/shared_bark_mite.iff', 'mutant_bark_mite_worker', 9),
  (25732, 'mutant_bark_mite_hatchling', 10, 'object/mobile/shared_bark_mite.iff', 'mutant_bark_mite_giant', 17),
  (25733, 'mutant_bark_mite_hatchling', 10, 'object/mobile/shared_bark_mite.iff', 'mutant_bark_mite_soldier', 22),
  (25734, 'mutant_bark_mite_hatchling', 10, 'object/mobile/shared_gnarled_bark_mite_queen.iff', 'mutant_bark_mite_queen', 32),
  (25735, 'mutated_kahmurra', 26, 'object/mobile/shared_mutated_kahmurra.iff', 'genetically_enhanced_kahmurra', 30),
  (25736, 'mutated_kahmurra', 26, 'object/mobile/shared_mutated_kahmurra.iff', 'frenzied_kahmurra', 33),
  (25737, 'mutated_kahmurra', 26, 'object/mobile/shared_mutated_kahmurra.iff', 'rabid_mutant_kahmurra', 40),
  (25738, 'scientist', 4, 'object/mobile/shared_dressed_bioengineer_trainer_01.iff', 'kahmurra_bio_engineer', 5),
  (25739, 'narglatch', 22, 'object/mobile/shared_woolamander.iff', 'stunted_woolamander', 18),
  (25740, 'narglatch', 22, 'object/mobile/shared_woolamander.iff', 'woolamander', 24),
  (25741, 'narglatch', 22, 'object/mobile/shared_woolamander.iff', 'woolamander_harvester', 33),
  (25742, 'narglatch', 22, 'object/mobile/shared_woolamander.iff', 'woolamander_reaper', 45),
  (25743, 'narglatch', 22, 'object/mobile/shared_woolamander.iff', 'woolamander_harrower', 50),
  (25744, 'lord_nyax_visionary', 29, 'object/mobile/shared_dressed_lord_nyax.iff', 'lord_nyax', 32),
  (25745, 'jabba_enforcer', 10, 'object/mobile/shared_gamorrean.iff', 'gamorrean_guard', 10),
  (25746, 'naboo_pirate', 10, 'object/mobile/shared_dressed_criminal_pirate_human_male_01.iff', 'naboo_pirate_armsman', 11),
  (25747, 'naboo_pirate', 10, 'object/mobile/shared_dressed_criminal_pirate_human_female_01.iff', 'naboo_pirate_lieutenant', 14),
  (25748, 'naboo_pirate', 10, 'object/mobile/shared_dressed_criminal_pirate_human_male_01.iff', 'naboo_dread_pirate', 20),
  (25749, 'narglatch', 22, 'object/mobile/shared_narglatch.iff', 'narglatch_hunter', 24),
  (25750, 'narglatch', 22, 'object/mobile/shared_narglatch.iff', 'narglatch_guardian', 26),
  (25751, 'narglatch_female', 23, 'object/mobile/shared_narglatch_female.iff', 'narglatch_matriarch', 26),
  (25752, 'black_sun_smuggler', 18, 'object/mobile/shared_dressed_black_sun_guard.iff', 'black_sun_minion', 20),
  (25753, 'imperial_trooper', 12, 'object/mobile/shared_dressed_imperial_officer_m_3.iff', 'imperial_noncom', 13),
  (25754, 'imperial_trooper', 12, 'object/mobile/shared_dressed_imperial_soldier_m.iff', 'imperial_corporal', 13);
INSERT INTO new_values VALUES
  (25701, 'creature_ham_min', '7200'),
  (25701, 'creature_ham_max', '8800'),
  (25701, 'creature_health', '8000'),
  (25701, 'creature_action', '8000'),
  (25701, 'creature_mind', '8000'),
  (25701, 'creature_damage_min', '240'),
  (25701, 'creature_damage_max', '250'),
  (25701, 'creature_tohit', '36'),
  (25701, 'creature_xp', '3223'),
  (25701, 'creature_social_group', 'Spider Nightsister'),
  (25701, 'creature_is_aggressive', '1'),
  (25701, 'killer', '1'),
  (25701, 'stalking', '1'),
  (25701, 'creature_group_assist', '1'),
  (25701, 'Pack', '1'),
  (25701, 'tamable', '0'),
  (25702, 'creature_ham_min', '9700'),
  (25702, 'creature_ham_max', '11900'),
  (25702, 'creature_health', '10800'),
  (25702, 'creature_action', '10800'),
  (25702, 'creature_mind', '10800'),
  (25702, 'creature_damage_min', '370'),
  (25702, 'creature_damage_max', '450'),
  (25702, 'creature_tohit', '45'),
  (25702, 'creature_xp', '8341'),
  (25702, 'creature_social_group', 'Spider Nightsister'),
  (25702, 'creature_is_aggressive', '1'),
  (25702, 'killer', '1'),
  (25702, 'stalking', '1'),
  (25702, 'creature_group_assist', '1'),
  (25702, 'Pack', '1'),
  (25702, 'tamable', '0'),
  (25703, 'creature_ham_min', '9700'),
  (25703, 'creature_ham_max', '11900'),
  (25703, 'creature_health', '10800'),
  (25703, 'creature_action', '10800'),
  (25703, 'creature_mind', '10800'),
  (25703, 'creature_damage_min', '370'),
  (25703, 'creature_damage_max', '450'),
  (25703, 'creature_tohit', '45'),
  (25703, 'creature_xp', '8341'),
  (25703, 'creature_social_group', 'Spider Nightsister'),
  (25703, 'creature_is_aggressive', '1'),
  (25703, 'killer', '1'),
  (25703, 'stalking', '1'),
  (25703, 'creature_group_assist', '1'),
  (25703, 'Pack', '1'),
  (25703, 'tamable', '0'),
  (25704, 'creature_ham_min', '9100'),
  (25704, 'creature_ham_max', '11100'),
  (25704, 'creature_health', '10100'),
  (25704, 'creature_action', '10100'),
  (25704, 'creature_mind', '10100'),
  (25704, 'creature_damage_min', '355'),
  (25704, 'creature_damage_max', '420'),
  (25704, 'creature_tohit', '43'),
  (25704, 'creature_xp', '7440'),
  (25704, 'creature_social_group', 'Spider Nightsister'),
  (25704, 'creature_is_aggressive', '1'),
  (25704, 'killer', '1'),
  (25704, 'stalking', '1'),
  (25704, 'creature_group_assist', '1'),
  (25704, 'Pack', '1'),
  (25704, 'tamable', '0'),
  (25705, 'creature_ham_min', '24000'),
  (25705, 'creature_ham_max', '29000'),
  (25705, 'creature_health', '26500'),
  (25705, 'creature_action', '26500'),
  (25705, 'creature_mind', '26500'),
  (25705, 'creature_damage_min', '470'),
  (25705, 'creature_damage_max', '650'),
  (25705, 'creature_tohit', '52'),
  (25705, 'creature_xp', '31834'),
  (25705, 'creature_social_group', 'Spider Nightsister'),
  (25705, 'creature_is_aggressive', '1'),
  (25705, 'killer', '1'),
  (25705, 'stalking', '1'),
  (25705, 'creature_group_assist', '1'),
  (25705, 'Pack', '1'),
  (25705, 'tamable', '0'),
  (25706, 'creature_social_group', 'Spider Nightsister'),
  (25706, 'creature_is_aggressive', '1'),
  (25706, 'killer', '1'),
  (25707, 'creature_social_group', 'Spider Nightsister'),
  (25707, 'creature_is_aggressive', '1'),
  (25707, 'killer', '1'),
  (25708, 'creature_social_group', 'Spider Nightsister'),
  (25708, 'creature_is_aggressive', '1'),
  (25708, 'killer', '1'),
  (25709, 'creature_social_group', 'Spider Nightsister'),
  (25709, 'creature_is_aggressive', '1'),
  (25709, 'killer', '1'),
  (25710, 'creature_social_group', 'Spider Nightsister'),
  (25710, 'creature_is_aggressive', '1'),
  (25710, 'killer', '1'),
  (25711, 'creature_social_group', 'Spider Nightsister'),
  (25711, 'creature_is_aggressive', '1'),
  (25711, 'killer', '1'),
  (25711, 'stalking', '0'),
  (25712, 'creature_social_group', 'Spider Nightsister'),
  (25712, 'creature_is_aggressive', '1'),
  (25712, 'killer', '1'),
  (25713, 'creature_social_group', 'Spider Nightsister'),
  (25713, 'creature_is_aggressive', '1'),
  (25713, 'killer', '1'),
  (25714, 'creature_social_group', 'Spider Nightsister'),
  (25714, 'creature_is_aggressive', '1'),
  (25714, 'killer', '1'),
  (25714, 'creature_ham_min', '37000'),
  (25714, 'creature_ham_max', '45000'),
  (25714, 'creature_health', '41000'),
  (25714, 'creature_action', '41000'),
  (25714, 'creature_mind', '41000'),
  (25715, 'creature_ham_min', '680'),
  (25715, 'creature_ham_max', '830'),
  (25715, 'creature_health', '755'),
  (25715, 'creature_action', '755'),
  (25715, 'creature_mind', '755'),
  (25715, 'creature_damage_min', '80'),
  (25715, 'creature_damage_max', '90'),
  (25715, 'creature_tohit', '27'),
  (25715, 'creature_xp', '292'),
  (25715, 'creature_social_group', 'Decay Mite'),
  (25715, 'creature_is_aggressive', '0'),
  (25715, 'killer', '0'),
  (25715, 'stalking', '0'),
  (25715, 'creature_group_assist', '1'),
  (25715, 'Pack', '1'),
  (25715, 'tamable', '0'),
  (25716, 'creature_ham_min', '990'),
  (25716, 'creature_ham_max', '1200'),
  (25716, 'creature_health', '1095'),
  (25716, 'creature_action', '1095'),
  (25716, 'creature_mind', '1095'),
  (25716, 'creature_damage_min', '120'),
  (25716, 'creature_damage_max', '130'),
  (25716, 'creature_tohit', '29'),
  (25716, 'creature_xp', '430'),
  (25716, 'creature_social_group', 'Decay Mite'),
  (25716, 'creature_is_aggressive', '0'),
  (25716, 'killer', '0'),
  (25716, 'stalking', '0'),
  (25716, 'creature_group_assist', '1'),
  (25716, 'Pack', '1'),
  (25716, 'tamable', '0'),
  (25717, 'creature_ham_min', '2000'),
  (25717, 'creature_ham_max', '2400'),
  (25717, 'creature_health', '2200'),
  (25717, 'creature_action', '2200'),
  (25717, 'creature_mind', '2200'),
  (25717, 'creature_damage_min', '150'),
  (25717, 'creature_damage_max', '160'),
  (25717, 'creature_tohit', '30'),
  (25717, 'creature_xp', '1061'),
  (25717, 'creature_social_group', 'Decay Mite'),
  (25717, 'creature_is_aggressive', '1'),
  (25717, 'killer', '0'),
  (25717, 'stalking', '0'),
  (25717, 'creature_group_assist', '1'),
  (25717, 'Pack', '1'),
  (25717, 'tamable', '0'),
  (25718, 'creature_ham_min', '2900'),
  (25718, 'creature_ham_max', '3500'),
  (25718, 'creature_health', '3200'),
  (25718, 'creature_action', '3200'),
  (25718, 'creature_mind', '3200'),
  (25718, 'creature_damage_min', '170'),
  (25718, 'creature_damage_max', '180'),
  (25718, 'creature_tohit', '31'),
  (25718, 'creature_xp', '1325'),
  (25718, 'creature_social_group', 'Decay Mite'),
  (25718, 'creature_is_aggressive', '1'),
  (25718, 'killer', '0'),
  (25718, 'stalking', '0'),
  (25718, 'creature_group_assist', '1'),
  (25718, 'Pack', '1'),
  (25718, 'tamable', '0'),
  (25719, 'creature_ham_min', '5000'),
  (25719, 'creature_ham_max', '6100'),
  (25719, 'creature_health', '5550'),
  (25719, 'creature_action', '5550'),
  (25719, 'creature_mind', '5550'),
  (25719, 'creature_damage_min', '190'),
  (25719, 'creature_damage_max', '200'),
  (25719, 'creature_tohit', '33'),
  (25719, 'creature_xp', '1997'),
  (25719, 'creature_social_group', 'Decay Mite'),
  (25719, 'creature_is_aggressive', '1'),
  (25719, 'killer', '0'),
  (25719, 'stalking', '0'),
  (25719, 'creature_group_assist', '1'),
  (25719, 'Pack', '1'),
  (25719, 'tamable', '0'),
  (25720, 'creature_ham_min', '8850'),
  (25720, 'creature_ham_max', '10800'),
  (25720, 'creature_health', '9825'),
  (25720, 'creature_action', '9825'),
  (25720, 'creature_mind', '9825'),
  (25720, 'creature_damage_min', '200'),
  (25720, 'creature_damage_max', '210'),
  (25720, 'creature_tohit', '35'),
  (25720, 'creature_xp', '3555'),
  (25720, 'creature_social_group', 'Decay Mite'),
  (25720, 'creature_is_aggressive', '1'),
  (25720, 'killer', '0'),
  (25720, 'stalking', '0'),
  (25720, 'creature_group_assist', '1'),
  (25720, 'Pack', '1'),
  (25720, 'tamable', '0'),
  (25721, 'creature_ham_min', '9100'),
  (25721, 'creature_ham_max', '11100'),
  (25721, 'creature_health', '10100'),
  (25721, 'creature_action', '10100'),
  (25721, 'creature_mind', '10100'),
  (25721, 'creature_damage_min', '355'),
  (25721, 'creature_damage_max', '420'),
  (25721, 'creature_tohit', '43'),
  (25721, 'creature_xp', '7440'),
  (25721, 'creature_social_group', 'fynock'),
  (25721, 'creature_is_aggressive', '1'),
  (25721, 'killer', '1'),
  (25721, 'stalking', '0'),
  (25721, 'creature_group_assist', '1'),
  (25721, 'Pack', '1'),
  (25721, 'tamable', '0'),
  (25722, 'creature_ham_min', '680'),
  (25722, 'creature_ham_max', '830'),
  (25722, 'creature_health', '755'),
  (25722, 'creature_action', '755'),
  (25722, 'creature_mind', '755'),
  (25722, 'creature_damage_min', '80'),
  (25722, 'creature_damage_max', '90'),
  (25722, 'creature_tohit', '27'),
  (25722, 'creature_xp', '292'),
  (25722, 'creature_social_group', 'torton'),
  (25722, 'creature_is_aggressive', '0'),
  (25722, 'killer', '0'),
  (25722, 'stalking', '0'),
  (25722, 'creature_group_assist', '1'),
  (25722, 'Pack', '1'),
  (25722, 'tamable', '0'),
  (25723, 'creature_ham_min', '2000'),
  (25723, 'creature_ham_max', '2400'),
  (25723, 'creature_health', '2200'),
  (25723, 'creature_action', '2200'),
  (25723, 'creature_mind', '2200'),
  (25723, 'creature_damage_min', '150'),
  (25723, 'creature_damage_max', '160'),
  (25723, 'creature_tohit', '30'),
  (25723, 'creature_xp', '1061'),
  (25723, 'creature_social_group', 'torton'),
  (25723, 'creature_is_aggressive', '1'),
  (25723, 'killer', '0'),
  (25723, 'stalking', '0'),
  (25723, 'creature_group_assist', '1'),
  (25723, 'Pack', '1'),
  (25723, 'tamable', '0'),
  (25724, 'creature_ham_min', '3500'),
  (25724, 'creature_ham_max', '4300'),
  (25724, 'creature_health', '3900'),
  (25724, 'creature_action', '3900'),
  (25724, 'creature_mind', '3900'),
  (25724, 'creature_damage_min', '170'),
  (25724, 'creature_damage_max', '180'),
  (25724, 'creature_tohit', '32'),
  (25724, 'creature_xp', '1502'),
  (25724, 'creature_social_group', 'torton'),
  (25724, 'creature_is_aggressive', '1'),
  (25724, 'killer', '0'),
  (25724, 'stalking', '0'),
  (25724, 'creature_group_assist', '1'),
  (25724, 'Pack', '1'),
  (25724, 'tamable', '0'),
  (25725, 'creature_ham_min', '5000'),
  (25725, 'creature_ham_max', '6100'),
  (25725, 'creature_health', '5550'),
  (25725, 'creature_action', '5550'),
  (25725, 'creature_mind', '5550'),
  (25725, 'creature_damage_min', '190'),
  (25725, 'creature_damage_max', '200'),
  (25725, 'creature_tohit', '33'),
  (25725, 'creature_xp', '1997'),
  (25725, 'creature_social_group', 'torton'),
  (25725, 'creature_is_aggressive', '1'),
  (25725, 'killer', '1'),
  (25725, 'stalking', '0'),
  (25725, 'creature_group_assist', '1'),
  (25725, 'Pack', '1'),
  (25725, 'tamable', '0'),
  (25726, 'creature_ham_min', '5900'),
  (25726, 'creature_ham_max', '7200'),
  (25726, 'creature_health', '6550'),
  (25726, 'creature_action', '6550'),
  (25726, 'creature_mind', '6550'),
  (25726, 'creature_damage_min', '200'),
  (25726, 'creature_damage_max', '210'),
  (25726, 'creature_tohit', '35'),
  (25726, 'creature_xp', '2370'),
  (25726, 'creature_social_group', 'torton'),
  (25726, 'creature_is_aggressive', '1'),
  (25726, 'killer', '1'),
  (25726, 'stalking', '0'),
  (25726, 'creature_group_assist', '1'),
  (25726, 'Pack', '1'),
  (25726, 'tamable', '0'),
  (25727, 'creature_ham_min', '7200'),
  (25727, 'creature_ham_max', '8800'),
  (25727, 'creature_health', '8000'),
  (25727, 'creature_action', '8000'),
  (25727, 'creature_mind', '8000'),
  (25727, 'creature_damage_min', '240'),
  (25727, 'creature_damage_max', '250'),
  (25727, 'creature_tohit', '36'),
  (25727, 'creature_xp', '3223'),
  (25727, 'creature_social_group', 'torton'),
  (25727, 'creature_is_aggressive', '1'),
  (25727, 'killer', '1'),
  (25727, 'stalking', '0'),
  (25727, 'creature_group_assist', '1'),
  (25727, 'Pack', '1'),
  (25727, 'tamable', '0'),
  (25728, 'creature_ham_min', '810'),
  (25728, 'creature_ham_max', '990'),
  (25728, 'creature_health', '900'),
  (25728, 'creature_action', '900'),
  (25728, 'creature_mind', '900'),
  (25728, 'creature_damage_min', '90'),
  (25728, 'creature_damage_max', '110'),
  (25728, 'creature_tohit', '28'),
  (25728, 'creature_xp', '356'),
  (25728, 'creature_social_group', 'Borgle'),
  (25728, 'creature_is_aggressive', '0'),
  (25728, 'killer', '0'),
  (25728, 'stalking', '0'),
  (25728, 'creature_group_assist', '1'),
  (25728, 'Pack', '1'),
  (25728, 'tamable', '0'),
  (25729, 'creature_ham_min', '1200'),
  (25729, 'creature_ham_max', '1400'),
  (25729, 'creature_health', '1300'),
  (25729, 'creature_action', '1300'),
  (25729, 'creature_mind', '1300'),
  (25729, 'creature_damage_min', '130'),
  (25729, 'creature_damage_max', '140'),
  (25729, 'creature_tohit', '30'),
  (25729, 'creature_xp', '747'),
  (25729, 'creature_social_group', 'Borgle'),
  (25729, 'creature_is_aggressive', '1'),
  (25729, 'killer', '0'),
  (25729, 'stalking', '0'),
  (25729, 'creature_group_assist', '1'),
  (25729, 'Pack', '1'),
  (25729, 'tamable', '0'),
  (25730, 'creature_ham_min', '3000'),
  (25730, 'creature_ham_max', '3800'),
  (25730, 'creature_health', '3400'),
  (25730, 'creature_action', '3400'),
  (25730, 'creature_mind', '3400'),
  (25730, 'creature_damage_min', '140'),
  (25730, 'creature_damage_max', '150'),
  (25730, 'creature_tohit', '30'),
  (25730, 'creature_xp', '1930'),
  (25730, 'creature_social_group', 'Borgle'),
  (25730, 'creature_is_aggressive', '1'),
  (25730, 'killer', '1'),
  (25730, 'stalking', '0'),
  (25730, 'creature_group_assist', '1'),
  (25730, 'Pack', '1'),
  (25730, 'tamable', '0'),
  (25731, 'creature_ham_min', '680'),
  (25731, 'creature_ham_max', '830'),
  (25731, 'creature_health', '755'),
  (25731, 'creature_action', '755'),
  (25731, 'creature_mind', '755'),
  (25731, 'creature_damage_min', '80'),
  (25731, 'creature_damage_max', '90'),
  (25731, 'creature_tohit', '27'),
  (25731, 'creature_xp', '292'),
  (25731, 'creature_social_group', 'Mutant Bark Mite'),
  (25731, 'creature_is_aggressive', '1'),
  (25731, 'killer', '1'),
  (25731, 'stalking', '0'),
  (25731, 'creature_group_assist', '1'),
  (25731, 'Pack', '1'),
  (25731, 'tamable', '0'),
  (25732, 'creature_ham_min', '3500'),
  (25732, 'creature_ham_max', '4300'),
  (25732, 'creature_health', '3900'),
  (25732, 'creature_action', '3900'),
  (25732, 'creature_mind', '3900'),
  (25732, 'creature_damage_min', '170'),
  (25732, 'creature_damage_max', '180'),
  (25732, 'creature_tohit', '32'),
  (25732, 'creature_xp', '1502'),
  (25732, 'creature_social_group', 'Mutant Bark Mite'),
  (25732, 'creature_is_aggressive', '1'),
  (25732, 'killer', '1'),
  (25732, 'stalking', '0'),
  (25732, 'creature_group_assist', '1'),
  (25732, 'Pack', '1'),
  (25732, 'tamable', '0'),
  (25733, 'creature_ham_min', '5900'),
  (25733, 'creature_ham_max', '7200'),
  (25733, 'creature_health', '6550'),
  (25733, 'creature_action', '6550'),
  (25733, 'creature_mind', '6550'),
  (25733, 'creature_damage_min', '200'),
  (25733, 'creature_damage_max', '210'),
  (25733, 'creature_tohit', '35'),
  (25733, 'creature_xp', '2370'),
  (25733, 'creature_social_group', 'Mutant Bark Mite'),
  (25733, 'creature_is_aggressive', '1'),
  (25733, 'killer', '1'),
  (25733, 'stalking', '0'),
  (25733, 'creature_group_assist', '1'),
  (25733, 'Pack', '1'),
  (25733, 'tamable', '0'),
  (25734, 'creature_ham_min', '8400'),
  (25734, 'creature_ham_max', '10200'),
  (25734, 'creature_health', '9300'),
  (25734, 'creature_action', '9300'),
  (25734, 'creature_mind', '9300'),
  (25734, 'creature_damage_min', '290'),
  (25734, 'creature_damage_max', '300'),
  (25734, 'creature_tohit', '39'),
  (25734, 'creature_xp', '4169'),
  (25734, 'creature_social_group', 'Mutant Bark Mite'),
  (25734, 'creature_is_aggressive', '1'),
  (25734, 'killer', '1'),
  (25734, 'stalking', '0'),
  (25734, 'creature_group_assist', '1'),
  (25734, 'Pack', '1'),
  (25734, 'tamable', '0'),
  (25735, 'creature_ham_min', '8400'),
  (25735, 'creature_ham_max', '10200'),
  (25735, 'creature_health', '9300'),
  (25735, 'creature_action', '9300'),
  (25735, 'creature_mind', '9300'),
  (25735, 'creature_damage_min', '290'),
  (25735, 'creature_damage_max', '300'),
  (25735, 'creature_tohit', '39'),
  (25735, 'creature_xp', '4169'),
  (25735, 'creature_social_group', 'kahmurra'),
  (25735, 'creature_is_aggressive', '1'),
  (25735, 'killer', '1'),
  (25735, 'stalking', '0'),
  (25735, 'creature_group_assist', '1'),
  (25735, 'Pack', '1'),
  (25735, 'tamable', '0'),
  (25736, 'creature_ham_min', '8800'),
  (25736, 'creature_ham_max', '10700'),
  (25736, 'creature_health', '9750'),
  (25736, 'creature_action', '9750'),
  (25736, 'creature_mind', '9750'),
  (25736, 'creature_damage_min', '310'),
  (25736, 'creature_damage_max', '320'),
  (25736, 'creature_tohit', '40'),
  (25736, 'creature_xp', '4924'),
  (25736, 'creature_social_group', 'kahmurra'),
  (25736, 'creature_is_aggressive', '1'),
  (25736, 'killer', '1'),
  (25736, 'stalking', '0'),
  (25736, 'creature_group_assist', '1'),
  (25736, 'Pack', '1'),
  (25736, 'tamable', '0'),
  (25737, 'creature_ham_min', '9300'),
  (25737, 'creature_ham_max', '11300'),
  (25737, 'creature_health', '10300'),
  (25737, 'creature_action', '10300'),
  (25737, 'creature_mind', '10300'),
  (25737, 'creature_damage_min', '340'),
  (25737, 'creature_damage_max', '400'),
  (25737, 'creature_tohit', '42'),
  (25737, 'creature_xp', '6748'),
  (25737, 'creature_social_group', 'kahmurra'),
  (25737, 'creature_is_aggressive', '1'),
  (25737, 'killer', '1'),
  (25737, 'stalking', '0'),
  (25737, 'creature_group_assist', '1'),
  (25737, 'Pack', '1'),
  (25737, 'tamable', '0'),
  (25738, 'creature_ham_min', '140'),
  (25738, 'creature_ham_max', '170'),
  (25738, 'creature_health', '155'),
  (25738, 'creature_action', '155'),
  (25738, 'creature_mind', '155'),
  (25738, 'creature_damage_min', '45'),
  (25738, 'creature_damage_max', '50'),
  (25738, 'creature_tohit', '25'),
  (25738, 'creature_xp', '85'),
  (25738, 'creature_social_group', 'kahmurra'),
  (25738, 'creature_is_aggressive', '0'),
  (25738, 'creature_weapon', 'object/weapon/ranged/pistol/shared_pistol_dl44.iff'),
  (25738, 'creature_damage_max_range', '50'),
  (25738, 'creature_humanoid', '1'),
  (25738, 'creature_group_assist', '1'),
  (25738, 'Pack', '1'),
  (25738, 'killer', '0'),
  (25739, 'creature_ham_min', '4100'),
  (25739, 'creature_ham_max', '5000'),
  (25739, 'creature_health', '4550'),
  (25739, 'creature_action', '4550'),
  (25739, 'creature_mind', '4550'),
  (25739, 'creature_damage_min', '170'),
  (25739, 'creature_damage_max', '180'),
  (25739, 'creature_tohit', '32'),
  (25739, 'creature_xp', '1612'),
  (25739, 'creature_social_group', 'woolamander'),
  (25739, 'creature_is_aggressive', '1'),
  (25739, 'killer', '0'),
  (25739, 'stalking', '0'),
  (25739, 'creature_group_assist', '1'),
  (25739, 'Pack', '1'),
  (25739, 'tamable', '0'),
  (25740, 'creature_ham_min', '6300'),
  (25740, 'creature_ham_max', '7700'),
  (25740, 'creature_health', '7000'),
  (25740, 'creature_action', '7000'),
  (25740, 'creature_mind', '7000'),
  (25740, 'creature_damage_min', '220'),
  (25740, 'creature_damage_max', '230'),
  (25740, 'creature_tohit', '35'),
  (25740, 'creature_xp', '2779'),
  (25740, 'creature_social_group', 'woolamander'),
  (25740, 'creature_is_aggressive', '1'),
  (25740, 'killer', '0'),
  (25740, 'stalking', '0'),
  (25740, 'creature_group_assist', '1'),
  (25740, 'Pack', '1'),
  (25740, 'tamable', '0'),
  (25741, 'creature_ham_min', '8800'),
  (25741, 'creature_ham_max', '10700'),
  (25741, 'creature_health', '9750'),
  (25741, 'creature_action', '9750'),
  (25741, 'creature_mind', '9750'),
  (25741, 'creature_damage_min', '310'),
  (25741, 'creature_damage_max', '320'),
  (25741, 'creature_tohit', '40'),
  (25741, 'creature_xp', '4924'),
  (25741, 'creature_social_group', 'woolamander'),
  (25741, 'creature_is_aggressive', '1'),
  (25741, 'killer', '0'),
  (25741, 'stalking', '0'),
  (25741, 'creature_group_assist', '1'),
  (25741, 'Pack', '1'),
  (25741, 'tamable', '0'),
  (25742, 'creature_ham_min', '9700'),
  (25742, 'creature_ham_max', '11900'),
  (25742, 'creature_health', '10800'),
  (25742, 'creature_action', '10800'),
  (25742, 'creature_mind', '10800'),
  (25742, 'creature_damage_min', '370'),
  (25742, 'creature_damage_max', '450'),
  (25742, 'creature_tohit', '45'),
  (25742, 'creature_xp', '8341'),
  (25742, 'creature_social_group', 'woolamander'),
  (25742, 'creature_is_aggressive', '1'),
  (25742, 'killer', '1'),
  (25742, 'stalking', '0'),
  (25742, 'creature_group_assist', '1'),
  (25742, 'Pack', '1'),
  (25742, 'tamable', '0'),
  (25743, 'creature_ham_min', '10000'),
  (25743, 'creature_ham_max', '12000'),
  (25743, 'creature_health', '11000'),
  (25743, 'creature_action', '11000'),
  (25743, 'creature_mind', '11000'),
  (25743, 'creature_damage_min', '395'),
  (25743, 'creature_damage_max', '500'),
  (25743, 'creature_tohit', '46'),
  (25743, 'creature_xp', '9955'),
  (25743, 'creature_social_group', 'woolamander'),
  (25743, 'creature_is_aggressive', '1'),
  (25743, 'killer', '1'),
  (25743, 'stalking', '0'),
  (25743, 'creature_group_assist', '1'),
  (25743, 'Pack', '1'),
  (25743, 'tamable', '0'),
  (25744, 'creature_ham_min', '25200'),
  (25744, 'creature_ham_max', '30600'),
  (25744, 'creature_health', '27900'),
  (25744, 'creature_action', '27900'),
  (25744, 'creature_mind', '27900'),
  (25744, 'creature_damage_min', '290'),
  (25744, 'creature_damage_max', '300'),
  (25744, 'creature_tohit', '39'),
  (25744, 'creature_xp', '12507'),
  (25744, 'creature_social_group', 'followers of Lord Nyax'),
  (25744, 'creature_is_aggressive', '1'),
  (25744, 'creature_weapon', 'object/weapon/ranged/rifle/shared_rifle_t21.iff'),
  (25744, 'creature_damage_max_range', '64'),
  (25744, 'creature_humanoid', '1'),
  (25744, 'creature_group_assist', '1'),
  (25744, 'Pack', '1'),
  (25744, 'killer', '1'),
  (25745, 'creature_ham_min', '810'),
  (25745, 'creature_ham_max', '990'),
  (25745, 'creature_health', '900'),
  (25745, 'creature_action', '900'),
  (25745, 'creature_mind', '900'),
  (25745, 'creature_damage_min', '90'),
  (25745, 'creature_damage_max', '110'),
  (25745, 'creature_tohit', '28'),
  (25745, 'creature_xp', '356'),
  (25745, 'creature_social_group', 'Jabba'),
  (25745, 'creature_is_aggressive', '0'),
  (25745, 'creature_weapon', 'object/weapon/melee/sword/shared_sword_02.iff'),
  (25745, 'creature_damage_max_range', '5'),
  (25745, 'creature_humanoid', '1'),
  (25745, 'creature_group_assist', '1'),
  (25745, 'Pack', '1'),
  (25745, 'killer', '0'),
  (25746, 'creature_ham_min', '990'),
  (25746, 'creature_ham_max', '1200'),
  (25746, 'creature_health', '1095'),
  (25746, 'creature_action', '1095'),
  (25746, 'creature_mind', '1095'),
  (25746, 'creature_damage_min', '120'),
  (25746, 'creature_damage_max', '130'),
  (25746, 'creature_tohit', '29'),
  (25746, 'creature_xp', '430'),
  (25746, 'creature_social_group', 'Naboo Pirates'),
  (25746, 'creature_is_aggressive', '1'),
  (25746, 'creature_weapon', 'object/weapon/ranged/rifle/shared_rifle_t21.iff'),
  (25746, 'creature_damage_max_range', '64'),
  (25746, 'creature_humanoid', '1'),
  (25746, 'creature_group_assist', '1'),
  (25746, 'Pack', '1'),
  (25746, 'killer', '1'),
  (25747, 'creature_ham_min', '2000'),
  (25747, 'creature_ham_max', '2400'),
  (25747, 'creature_health', '2200'),
  (25747, 'creature_action', '2200'),
  (25747, 'creature_mind', '2200'),
  (25747, 'creature_damage_min', '150'),
  (25747, 'creature_damage_max', '160'),
  (25747, 'creature_tohit', '30'),
  (25747, 'creature_xp', '1061'),
  (25747, 'creature_social_group', 'Naboo Pirates'),
  (25747, 'creature_is_aggressive', '1'),
  (25747, 'creature_weapon', 'object/weapon/ranged/carbine/shared_carbine_dh17.iff'),
  (25747, 'creature_damage_max_range', '50'),
  (25747, 'creature_humanoid', '1'),
  (25747, 'creature_group_assist', '1'),
  (25747, 'Pack', '1'),
  (25747, 'killer', '1'),
  (25748, 'creature_ham_min', '7500'),
  (25748, 'creature_ham_max', '9150'),
  (25748, 'creature_health', '8325'),
  (25748, 'creature_action', '8325'),
  (25748, 'creature_mind', '8325'),
  (25748, 'creature_damage_min', '190'),
  (25748, 'creature_damage_max', '200'),
  (25748, 'creature_tohit', '33'),
  (25748, 'creature_xp', '2995'),
  (25748, 'creature_social_group', 'Naboo Pirates'),
  (25748, 'creature_is_aggressive', '1'),
  (25748, 'creature_weapon', 'object/weapon/ranged/carbine/shared_carbine_dh17.iff'),
  (25748, 'creature_damage_max_range', '50'),
  (25748, 'creature_humanoid', '1'),
  (25748, 'creature_group_assist', '1'),
  (25748, 'Pack', '1'),
  (25748, 'killer', '1'),
  (25749, 'creature_ham_min', '6300'),
  (25749, 'creature_ham_max', '7700'),
  (25749, 'creature_health', '7000'),
  (25749, 'creature_action', '7000'),
  (25749, 'creature_mind', '7000'),
  (25749, 'creature_damage_min', '220'),
  (25749, 'creature_damage_max', '230'),
  (25749, 'creature_tohit', '35'),
  (25749, 'creature_xp', '2779'),
  (25749, 'creature_social_group', 'langlatch'),
  (25749, 'creature_is_aggressive', '1'),
  (25749, 'killer', '1'),
  (25749, 'stalking', '1'),
  (25749, 'creature_group_assist', '1'),
  (25749, 'Pack', '1'),
  (25749, 'tamable', '0'),
  (25750, 'creature_ham_min', '7200'),
  (25750, 'creature_ham_max', '8800'),
  (25750, 'creature_health', '8000'),
  (25750, 'creature_action', '8000'),
  (25750, 'creature_mind', '8000'),
  (25750, 'creature_damage_min', '240'),
  (25750, 'creature_damage_max', '250'),
  (25750, 'creature_tohit', '36'),
  (25750, 'creature_xp', '3223'),
  (25750, 'creature_social_group', 'langlatch'),
  (25750, 'creature_is_aggressive', '1'),
  (25750, 'killer', '1'),
  (25750, 'stalking', '1'),
  (25750, 'creature_group_assist', '1'),
  (25750, 'Pack', '1'),
  (25750, 'tamable', '0'),
  (25751, 'creature_ham_min', '10800'),
  (25751, 'creature_ham_max', '13200'),
  (25751, 'creature_health', '12000'),
  (25751, 'creature_action', '12000'),
  (25751, 'creature_mind', '12000'),
  (25751, 'creature_damage_min', '240'),
  (25751, 'creature_damage_max', '250'),
  (25751, 'creature_tohit', '36'),
  (25751, 'creature_xp', '4834'),
  (25751, 'creature_social_group', 'langlatch'),
  (25751, 'creature_is_aggressive', '1'),
  (25751, 'killer', '1'),
  (25751, 'stalking', '1'),
  (25751, 'creature_group_assist', '1'),
  (25751, 'Pack', '1'),
  (25751, 'tamable', '0'),
  (25752, 'creature_ham_min', '5000'),
  (25752, 'creature_ham_max', '6100'),
  (25752, 'creature_health', '5550'),
  (25752, 'creature_action', '5550'),
  (25752, 'creature_mind', '5550'),
  (25752, 'creature_damage_min', '190'),
  (25752, 'creature_damage_max', '200'),
  (25752, 'creature_tohit', '33'),
  (25752, 'creature_xp', '1997'),
  (25752, 'creature_social_group', 'Mummer Gang'),
  (25752, 'creature_is_aggressive', '1'),
  (25752, 'creature_weapon', 'object/weapon/ranged/carbine/shared_carbine_dh17.iff'),
  (25752, 'creature_damage_max_range', '50'),
  (25752, 'creature_humanoid', '1'),
  (25752, 'creature_group_assist', '1'),
  (25752, 'Pack', '1'),
  (25752, 'killer', '1'),
  (25753, 'creature_ham_min', '1500'),
  (25753, 'creature_ham_max', '1900'),
  (25753, 'creature_health', '1700'),
  (25753, 'creature_action', '1700'),
  (25753, 'creature_mind', '1700'),
  (25753, 'creature_damage_min', '140'),
  (25753, 'creature_damage_max', '150'),
  (25753, 'creature_tohit', '30'),
  (25753, 'creature_xp', '965'),
  (25753, 'creature_social_group', 'Imperial'),
  (25753, 'creature_is_aggressive', '0'),
  (25753, 'creature_weapon', 'object/weapon/ranged/carbine/shared_carbine_dh17.iff'),
  (25753, 'creature_damage_max_range', '50'),
  (25753, 'creature_humanoid', '1'),
  (25753, 'creature_group_assist', '1'),
  (25753, 'Pack', '1'),
  (25753, 'killer', '0'),
  (25754, 'creature_ham_min', '1500'),
  (25754, 'creature_ham_max', '1900'),
  (25754, 'creature_health', '1700'),
  (25754, 'creature_action', '1700'),
  (25754, 'creature_mind', '1700'),
  (25754, 'creature_damage_min', '140'),
  (25754, 'creature_damage_max', '150'),
  (25754, 'creature_tohit', '30'),
  (25754, 'creature_xp', '965'),
  (25754, 'creature_social_group', 'Imperial'),
  (25754, 'creature_is_aggressive', '0'),
  (25754, 'creature_weapon', 'object/weapon/ranged/carbine/shared_carbine_dh17.iff'),
  (25754, 'creature_damage_max_range', '50'),
  (25754, 'creature_humanoid', '1'),
  (25754, 'creature_group_assist', '1'),
  (25754, 'Pack', '1'),
  (25754, 'killer', '0');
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

INSERT IGNORE INTO attributes (name, internal, attribute_internal_description) VALUES
  ('lair_sight', 1, 'how near somebody has to come to be noticed by its creatures, in metres; without it their own');

-- corellia: corsec_base, afarathu_cave, drall_cave, nyax_bunker
-- who stands where: reconstructed
-- the old keys of these tables point to tables that nothing fills any more (docs/SPAWNS.md)
SET @park_checks = @@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS = 0;

INSERT IGNORE INTO creature_groups (id, creature_group_id, creature_id) VALUES
  (31201, 31201, 10209),
  (31202, 31202, 10209),
  (31203, 31202, 7105),
  (31204, 31203, 10210),
  (31205, 31203, 10209),
  (31206, 31204, 10210),
  (31207, 31204, 7105),
  (31208, 31205, 10211),
  (31209, 31205, 10210),
  (31210, 31206, 10211),
  (31211, 31206, 10210),
  (31212, 31207, 7102),
  (31213, 31208, 7103),
  (31214, 31208, 7104),
  (31215, 31209, 7104),
  (31216, 31209, 7102),
  (31217, 31210, 7104),
  (31218, 31210, 7101),
  (31219, 31211, 7101),
  (31220, 31211, 7104),
  (31221, 31212, 7101),
  (31222, 31213, 10204),
  (31223, 31213, 7101),
  (31224, 31214, 10214),
  (31225, 31215, 7109),
  (31226, 31215, 7108),
  (31227, 31216, 10214),
  (31228, 31216, 7108),
  (31229, 31217, 10216),
  (31230, 31217, 7108),
  (31231, 31218, 10216),
  (31232, 31219, 10218),
  (31233, 31219, 10216),
  (31234, 31219, 7108),
  (31235, 31220, 10219),
  (31236, 31221, 10216),
  (31237, 31222, 10218),
  (31238, 31223, 7139),
  (31239, 31224, 10239),
  (31240, 31224, 7139),
  (31241, 31225, 10239),
  (31242, 31225, 10240),
  (31243, 31226, 10240),
  (31244, 31227, 10241),
  (31245, 31227, 10242),
  (31246, 31228, 10243),
  (31247, 31228, 10242),
  (31248, 31229, 25744),
  (31249, 31230, 10243),
  (31250, 31231, 10244);

INSERT IGNORE INTO lair_templates (id, lair_object_string, stf_name, stf_file, stf_detail_name, stf_detail_file) VALUES
  (31201, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31202, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31203, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31204, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31205, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31206, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31207, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31208, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31209, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31210, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31211, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31212, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31213, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31214, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31215, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31216, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31217, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31218, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31219, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31220, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31221, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31222, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31223, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31224, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31225, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31226, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31227, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31228, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31229, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31230, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31231, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31232, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31233, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31234, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31235, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31236, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31237, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31238, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31239, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31240, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31241, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31242, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31243, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31244, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31245, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31246, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31247, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31248, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31249, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31250, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31251, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31252, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31253, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31254, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31255, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31256, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31257, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31258, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31259, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', '');

INSERT IGNORE INTO lairs (id, creature_spawn_region, family, faction, lair_template, creature_group, count, spawn_x, spawn_y, spawn_z, spawn_dir_Y, spawn_dir_W) VALUES
  (31201, 802, 9, 1, 31201, 31201, 1, -3.2, 0.2, 2.5, 1, 0),
  (31202, 802, 9, 1, 31202, 31202, 1, 3.2, 0.2, -4.0, 1, 0),
  (31203, 802, 9, 1, 31203, 31201, 1, 3.0, -3.2, 4.0, 1, 0),
  (31204, 802, 9, 1, 31204, 31203, 1, -4.0, -10.2, -5.5, 1, 0),
  (31205, 802, 9, 1, 31205, 31204, 1, -2.5, -13.8, 6.5, 1, 0),
  (31206, 802, 9, 1, 31206, 31203, 1, 5.5, -13.8, 8.5, 1, 0),
  (31207, 802, 9, 1, 31207, 31204, 1, 1.0, -20.8, -3.0, 1, 0),
  (31208, 802, 9, 1, 31208, 31205, 1, 1.0, -20.7, 5.5, 1, 0),
  (31209, 802, 9, 1, 31209, 31206, 1, 0.5, -20.8, 17.7, 1, 0),
  (31210, 802, 9, 1, 31210, 31205, 1, 4.5, -20.8, 28.7, 1, 0),
  (31211, 802, 9, 1, 31211, 31207, 1, 6.9, -24.2, -27.3, 1, 0),
  (31212, 802, 9, 1, 31212, 31208, 1, -4.2, -40.3, -81.0, 1, 0),
  (31213, 802, 9, 1, 31213, 31209, 1, 64.5, -56.5, -73.1, 1, 0),
  (31214, 802, 9, 1, 31214, 31210, 1, 18.5, -46.0, -103.1, 1, 0),
  (31215, 802, 9, 1, 31215, 31208, 1, 22.1, -45.7, -115.8, 1, 0),
  (31216, 802, 9, 1, 31216, 31209, 1, 71.1, -57.9, -179.8, 1, 0),
  (31217, 802, 9, 1, 31217, 31210, 1, 19.1, -62.9, -169.8, 1, 0),
  (31218, 802, 9, 1, 31218, 31208, 1, 71.1, -46.8, -128.8, 1, 0),
  (31219, 802, 9, 1, 31219, 31211, 1, 10.5, -63.6, -182.3, 1, 0),
  (31220, 802, 9, 1, 31220, 31212, 1, -13.5, -63.8, -224.5, 1, 0),
  (31221, 802, 9, 1, 31221, 31211, 1, -92.0, -73.3, -172.8, 1, 0),
  (31222, 802, 9, 1, 31222, 31212, 1, -84.0, -70.2, -89.8, 1, 0),
  (31223, 802, 9, 1, 31223, 31211, 1, -122.0, -69.9, -126.8, 1, 0),
  (31224, 802, 9, 1, 31224, 31212, 1, -51.0, -70.3, -192.8, 1, 0),
  (31225, 802, 9, 1, 31225, 31213, 1, -78.5, -68.8, -102.3, 1, 0),
  (31226, 802, 9, 1, 31226, 31211, 1, -72.5, -70.1, -92.3, 1, 0),
  (31227, 802, 9, 1, 31227, 31212, 1, -67.5, -68.3, -106.3, 1, 0),
  (31228, 802, 9, 1, 31228, 31211, 1, -38.8, -82.3, -149.7, 1, 0),
  (31229, 802, 9, 1, 31229, 31212, 1, -98.9, -99.7, -110.0, 1, 0),
  (31230, 802, 9, 1, 31230, 31214, 1, 54.2, -68.0, -46.5, 1, 0),
  (31231, 802, 9, 1, 31231, 31215, 1, 43.2, -46.8, -5.5, 1, 0),
  (31232, 802, 9, 1, 31232, 31216, 1, 71.4, -70.5, -42.7, 1, 0),
  (31233, 802, 9, 1, 31233, 31217, 1, 92.4, -61.7, -8.7, 1, 0),
  (31234, 802, 9, 1, 31234, 31216, 1, 87.4, -76.5, -68.4, 1, 0),
  (31235, 802, 9, 1, 31235, 31217, 1, 62.4, -76.6, -87.4, 1, 0),
  (31236, 802, 9, 1, 31236, 31216, 1, 90.9, -46.5, -105.2, 1, 0),
  (31237, 802, 9, 1, 31237, 31218, 1, 55.8, -73.8, -107.9, 1, 0),
  (31238, 802, 9, 1, 31238, 31219, 1, 75.3, -65.9, -141.0, 1, 0),
  (31239, 802, 9, 1, 31239, 31218, 1, 132.1, -66.4, -98.3, 1, 0),
  (31240, 802, 9, 1, 31240, 31219, 1, 155.1, -65.6, -125.3, 1, 0),
  (31241, 802, 9, 1, 31241, 31220, 1, 169.2, -66.8, -95.1, 1, 0),
  (31242, 802, 9, 1, 31242, 31221, 1, 180.2, -66.0, -99.1, 1, 0),
  (31243, 802, 9, 1, 31243, 31222, 1, 160.2, -66.9, -97.1, 1, 0),
  (31244, 802, 9, 1, 31244, 31217, 1, 52.1, -49.1, -99.4, 1, 0),
  (31245, 802, 9, 1, 31245, 31218, 1, 73.2, -45.7, -138.4, 1, 0),
  (31246, 802, 9, 1, 31246, 31223, 1, 0.6, 0.2, 3.5, 1, 0),
  (31247, 802, 9, 1, 31247, 31224, 1, -2.5, 0.2, -4.0, 1, 0),
  (31248, 802, 9, 1, 31248, 31223, 1, -3.0, -3.2, 4.0, 1, 0),
  (31249, 802, 9, 1, 31249, 31225, 1, 4.5, -6.8, -4.2, 1, 0),
  (31250, 802, 9, 1, 31250, 31226, 1, -3.0, -13.8, -18.0, 1, 0),
  (31251, 802, 9, 1, 31251, 31225, 1, -1.5, -13.7, 4.5, 1, 0),
  (31252, 802, 9, 1, 31252, 31226, 1, -4.5, -13.7, -11.5, 1, 0),
  (31253, 802, 9, 1, 31253, 31227, 1, 5.5, -13.8, 13.2, 1, 0),
  (31254, 802, 9, 1, 31254, 31228, 1, -5.5, -13.8, 13.2, 1, 0),
  (31255, 802, 9, 1, 31255, 31227, 1, 15.8, -13.8, 4.8, 1, 0),
  (31256, 802, 9, 1, 31256, 31228, 1, 15.8, -13.8, 14.8, 1, 0),
  (31257, 802, 9, 1, 31257, 31229, 1, 13.8, -13.8, -15.5, 1, 0),
  (31258, 802, 9, 1, 31258, 31230, 1, 15.8, -13.8, -5.5, 1, 0),
  (31259, 802, 9, 1, 31259, 31231, 1, 18.8, -11.5, -20.5, 1, 0);

INSERT IGNORE INTO lair_attributes (id, lair_id, attribute_id, value, `order`)
  SELECT v.line, v.lair, a.id, v.value, 0 FROM (
    SELECT 220001 AS line, 31201 AS lair, 'lair_cell' AS name, '1855722' AS value
    UNION ALL SELECT 220002, 31201, 'lair_slot_positions', '-3.2,0.2,2.5;-4.2,0.2,0.5'
    UNION ALL SELECT 220003, 31201, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 220004, 31201, 'lair_fix_position', '1'
    UNION ALL SELECT 220005, 31201, 'lair_invisible', '1'
    UNION ALL SELECT 220006, 31201, 'lair_wave_size', '2'
    UNION ALL SELECT 220007, 31201, 'lair_passive_waves', '3'
    UNION ALL SELECT 220008, 31201, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 220009, 31201, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 220010, 31201, 'lair_sight', '16'
    UNION ALL SELECT 220011, 31201, 'creature_xp', '0'
    UNION ALL SELECT 220012, 31201, 'creature_health', '1000'
    UNION ALL SELECT 220013, 31201, 'creature_strength', '1000'
    UNION ALL SELECT 220014, 31201, 'creature_constitution', '1000'
    UNION ALL SELECT 220015, 31202, 'lair_cell', '1855723'
    UNION ALL SELECT 220016, 31202, 'lair_slot_positions', '3.2,0.2,-4.0;1.2,0.2,-4.0'
    UNION ALL SELECT 220017, 31202, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 220018, 31202, 'lair_fix_position', '1'
    UNION ALL SELECT 220019, 31202, 'lair_invisible', '1'
    UNION ALL SELECT 220020, 31202, 'lair_wave_size', '2'
    UNION ALL SELECT 220021, 31202, 'lair_passive_waves', '3'
    UNION ALL SELECT 220022, 31202, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 220023, 31202, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 220024, 31202, 'lair_sight', '16'
    UNION ALL SELECT 220025, 31202, 'creature_xp', '0'
    UNION ALL SELECT 220026, 31202, 'creature_health', '1000'
    UNION ALL SELECT 220027, 31202, 'creature_strength', '1000'
    UNION ALL SELECT 220028, 31202, 'creature_constitution', '1000'
    UNION ALL SELECT 220029, 31203, 'lair_cell', '1855724'
    UNION ALL SELECT 220030, 31203, 'lair_slot_positions', '3.0,-3.2,4.0;1.0,-4.0,5.0'
    UNION ALL SELECT 220031, 31203, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 220032, 31203, 'lair_fix_position', '1'
    UNION ALL SELECT 220033, 31203, 'lair_invisible', '1'
    UNION ALL SELECT 220034, 31203, 'lair_wave_size', '2'
    UNION ALL SELECT 220035, 31203, 'lair_passive_waves', '3'
    UNION ALL SELECT 220036, 31203, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 220037, 31203, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 220038, 31203, 'lair_sight', '16'
    UNION ALL SELECT 220039, 31203, 'creature_xp', '0'
    UNION ALL SELECT 220040, 31203, 'creature_health', '1000'
    UNION ALL SELECT 220041, 31203, 'creature_strength', '1000'
    UNION ALL SELECT 220042, 31203, 'creature_constitution', '1000'
    UNION ALL SELECT 220043, 31204, 'lair_cell', '1855725'
    UNION ALL SELECT 220044, 31204, 'lair_slot_positions', '-4.0,-10.2,-5.5;-2.0,-10.9,-5.5'
    UNION ALL SELECT 220045, 31204, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 220046, 31204, 'lair_fix_position', '1'
    UNION ALL SELECT 220047, 31204, 'lair_invisible', '1'
    UNION ALL SELECT 220048, 31204, 'lair_wave_size', '2'
    UNION ALL SELECT 220049, 31204, 'lair_passive_waves', '3'
    UNION ALL SELECT 220050, 31204, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 220051, 31204, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 220052, 31204, 'lair_sight', '16'
    UNION ALL SELECT 220053, 31204, 'creature_xp', '0'
    UNION ALL SELECT 220054, 31204, 'creature_health', '1000'
    UNION ALL SELECT 220055, 31204, 'creature_strength', '1000'
    UNION ALL SELECT 220056, 31204, 'creature_constitution', '1000'
    UNION ALL SELECT 220057, 31205, 'lair_cell', '1855727'
    UNION ALL SELECT 220058, 31205, 'lair_slot_positions', '-2.5,-13.8,6.5;-4.5,-13.8,6.5;-0.5,-13.8,6.5'
    UNION ALL SELECT 220059, 31205, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 220060, 31205, 'lair_fix_position', '1'
    UNION ALL SELECT 220061, 31205, 'lair_invisible', '1'
    UNION ALL SELECT 220062, 31205, 'lair_wave_size', '3'
    UNION ALL SELECT 220063, 31205, 'lair_passive_waves', '3'
    UNION ALL SELECT 220064, 31205, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 220065, 31205, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 220066, 31205, 'lair_sight', '16'
    UNION ALL SELECT 220067, 31205, 'creature_xp', '0'
    UNION ALL SELECT 220068, 31205, 'creature_health', '1000'
    UNION ALL SELECT 220069, 31205, 'creature_strength', '1000'
    UNION ALL SELECT 220070, 31205, 'creature_constitution', '1000'
    UNION ALL SELECT 220071, 31206, 'lair_cell', '1855727'
    UNION ALL SELECT 220072, 31206, 'lair_slot_positions', '5.5,-13.8,8.5;3.5,-13.8,8.5'
    UNION ALL SELECT 220073, 31206, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 220074, 31206, 'lair_fix_position', '1'
    UNION ALL SELECT 220075, 31206, 'lair_invisible', '1'
    UNION ALL SELECT 220076, 31206, 'lair_wave_size', '2'
    UNION ALL SELECT 220077, 31206, 'lair_passive_waves', '3'
    UNION ALL SELECT 220078, 31206, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 220079, 31206, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 220080, 31206, 'lair_sight', '16'
    UNION ALL SELECT 220081, 31206, 'creature_xp', '0'
    UNION ALL SELECT 220082, 31206, 'creature_health', '1000'
    UNION ALL SELECT 220083, 31206, 'creature_strength', '1000'
    UNION ALL SELECT 220084, 31206, 'creature_constitution', '1000'
    UNION ALL SELECT 220085, 31207, 'lair_cell', '1855728'
    UNION ALL SELECT 220086, 31207, 'lair_slot_positions', '1.0,-20.8,-3.0;-1.0,-20.1,-4.0;1.0,-20.8,-1.0'
    UNION ALL SELECT 220087, 31207, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 220088, 31207, 'lair_fix_position', '1'
    UNION ALL SELECT 220089, 31207, 'lair_invisible', '1'
    UNION ALL SELECT 220090, 31207, 'lair_wave_size', '3'
    UNION ALL SELECT 220091, 31207, 'lair_passive_waves', '3'
    UNION ALL SELECT 220092, 31207, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 220093, 31207, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 220094, 31207, 'lair_sight', '16'
    UNION ALL SELECT 220095, 31207, 'creature_xp', '0'
    UNION ALL SELECT 220096, 31207, 'creature_health', '1000'
    UNION ALL SELECT 220097, 31207, 'creature_strength', '1000'
    UNION ALL SELECT 220098, 31207, 'creature_constitution', '1000'
    UNION ALL SELECT 220099, 31208, 'lair_cell', '1855729'
    UNION ALL SELECT 220100, 31208, 'lair_slot_positions', '1.0,-20.7,5.5;-1.0,-20.7,5.5;3.0,-20.7,5.5'
    UNION ALL SELECT 220101, 31208, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 220102, 31208, 'lair_fix_position', '1'
    UNION ALL SELECT 220103, 31208, 'lair_invisible', '1'
    UNION ALL SELECT 220104, 31208, 'lair_wave_size', '3'
    UNION ALL SELECT 220105, 31208, 'lair_passive_waves', '3'
    UNION ALL SELECT 220106, 31208, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 220107, 31208, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 220108, 31208, 'lair_sight', '16'
    UNION ALL SELECT 220109, 31208, 'creature_xp', '0'
    UNION ALL SELECT 220110, 31208, 'creature_health', '1000'
    UNION ALL SELECT 220111, 31208, 'creature_strength', '1000'
    UNION ALL SELECT 220112, 31208, 'creature_constitution', '1000'
    UNION ALL SELECT 220113, 31209, 'lair_cell', '1855730'
    UNION ALL SELECT 220114, 31209, 'lair_slot_positions', '0.5,-20.8,17.7;-1.5,-20.8,17.7;-0.5,-20.8,19.7;2.5,-20.8,18.7'
    UNION ALL SELECT 220115, 31209, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 220116, 31209, 'lair_fix_position', '1'
    UNION ALL SELECT 220117, 31209, 'lair_invisible', '1'
    UNION ALL SELECT 220118, 31209, 'lair_wave_size', '4'
    UNION ALL SELECT 220119, 31209, 'lair_passive_waves', '3'
    UNION ALL SELECT 220120, 31209, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 220121, 31209, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 220122, 31209, 'lair_sight', '16'
    UNION ALL SELECT 220123, 31209, 'creature_xp', '0'
    UNION ALL SELECT 220124, 31209, 'creature_health', '1000'
    UNION ALL SELECT 220125, 31209, 'creature_strength', '1000'
    UNION ALL SELECT 220126, 31209, 'creature_constitution', '1000'
    UNION ALL SELECT 220127, 31210, 'lair_cell', '1855730'
    UNION ALL SELECT 220128, 31210, 'lair_slot_positions', '4.5,-20.8,28.7;6.5,-20.8,28.7;5.5,-20.8,26.7'
    UNION ALL SELECT 220129, 31210, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 220130, 31210, 'lair_fix_position', '1'
    UNION ALL SELECT 220131, 31210, 'lair_invisible', '1'
    UNION ALL SELECT 220132, 31210, 'lair_wave_size', '3'
    UNION ALL SELECT 220133, 31210, 'lair_passive_waves', '3'
    UNION ALL SELECT 220134, 31210, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 220135, 31210, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 220136, 31210, 'lair_sight', '16'
    UNION ALL SELECT 220137, 31210, 'creature_xp', '0'
    UNION ALL SELECT 220138, 31210, 'creature_health', '1000'
    UNION ALL SELECT 220139, 31210, 'creature_strength', '1000'
    UNION ALL SELECT 220140, 31210, 'creature_constitution', '1000'
    UNION ALL SELECT 220141, 31211, 'lair_cell', '6035621'
    UNION ALL SELECT 220142, 31211, 'lair_slot_positions', '6.9,-24.2,-27.3;8.9,-23.9,-27.3'
    UNION ALL SELECT 220143, 31211, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 220144, 31211, 'lair_fix_position', '1'
    UNION ALL SELECT 220145, 31211, 'lair_invisible', '1'
    UNION ALL SELECT 220146, 31211, 'lair_wave_size', '2'
    UNION ALL SELECT 220147, 31211, 'lair_passive_waves', '3'
    UNION ALL SELECT 220148, 31211, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 220149, 31211, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 220150, 31211, 'lair_sight', '16'
    UNION ALL SELECT 220151, 31211, 'creature_xp', '0'
    UNION ALL SELECT 220152, 31211, 'creature_health', '1000'
    UNION ALL SELECT 220153, 31211, 'creature_strength', '1000'
    UNION ALL SELECT 220154, 31211, 'creature_constitution', '1000'
    UNION ALL SELECT 220155, 31212, 'lair_cell', '6035622'
    UNION ALL SELECT 220156, 31212, 'lair_slot_positions', '-4.2,-40.3,-81.0;-4.2,-40.4,-79.0;-2.2,-40.4,-80.0'
    UNION ALL SELECT 220157, 31212, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 220158, 31212, 'lair_fix_position', '1'
    UNION ALL SELECT 220159, 31212, 'lair_invisible', '1'
    UNION ALL SELECT 220160, 31212, 'lair_wave_size', '3'
    UNION ALL SELECT 220161, 31212, 'lair_passive_waves', '3'
    UNION ALL SELECT 220162, 31212, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 220163, 31212, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 220164, 31212, 'lair_sight', '16'
    UNION ALL SELECT 220165, 31212, 'creature_xp', '0'
    UNION ALL SELECT 220166, 31212, 'creature_health', '1000'
    UNION ALL SELECT 220167, 31212, 'creature_strength', '1000'
    UNION ALL SELECT 220168, 31212, 'creature_constitution', '1000'
    UNION ALL SELECT 220169, 31213, 'lair_cell', '6035623'
    UNION ALL SELECT 220170, 31213, 'lair_slot_positions', '64.5,-56.5,-73.1;66.5,-56.1,-73.1;62.5,-56.7,-74.1'
    UNION ALL SELECT 220171, 31213, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 220172, 31213, 'lair_fix_position', '1'
    UNION ALL SELECT 220173, 31213, 'lair_invisible', '1'
    UNION ALL SELECT 220174, 31213, 'lair_wave_size', '3'
    UNION ALL SELECT 220175, 31213, 'lair_passive_waves', '3'
    UNION ALL SELECT 220176, 31213, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 220177, 31213, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 220178, 31213, 'lair_sight', '16'
    UNION ALL SELECT 220179, 31213, 'creature_xp', '0'
    UNION ALL SELECT 220180, 31213, 'creature_health', '1000'
    UNION ALL SELECT 220181, 31213, 'creature_strength', '1000'
    UNION ALL SELECT 220182, 31213, 'creature_constitution', '1000'
    UNION ALL SELECT 220183, 31214, 'lair_cell', '6035623'
    UNION ALL SELECT 220184, 31214, 'lair_slot_positions', '18.5,-46.0,-103.1;19.5,-45.6,-101.1'
    UNION ALL SELECT 220185, 31214, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 220186, 31214, 'lair_fix_position', '1'
    UNION ALL SELECT 220187, 31214, 'lair_invisible', '1'
    UNION ALL SELECT 220188, 31214, 'lair_wave_size', '2'
    UNION ALL SELECT 220189, 31214, 'lair_passive_waves', '3'
    UNION ALL SELECT 220190, 31214, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 220191, 31214, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 220192, 31214, 'lair_sight', '16'
    UNION ALL SELECT 220193, 31214, 'creature_xp', '0'
    UNION ALL SELECT 220194, 31214, 'creature_health', '1000'
    UNION ALL SELECT 220195, 31214, 'creature_strength', '1000'
    UNION ALL SELECT 220196, 31214, 'creature_constitution', '1000'
    UNION ALL SELECT 220197, 31215, 'lair_cell', '6035624'
    UNION ALL SELECT 220198, 31215, 'lair_slot_positions', '22.1,-45.7,-115.8;24.1,-46.0,-114.8;21.1,-45.7,-113.8'
    UNION ALL SELECT 220199, 31215, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 220200, 31215, 'lair_fix_position', '1'
    UNION ALL SELECT 220201, 31215, 'lair_invisible', '1'
    UNION ALL SELECT 220202, 31215, 'lair_wave_size', '3'
    UNION ALL SELECT 220203, 31215, 'lair_passive_waves', '3'
    UNION ALL SELECT 220204, 31215, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 220205, 31215, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 220206, 31215, 'lair_sight', '16'
    UNION ALL SELECT 220207, 31215, 'creature_xp', '0'
    UNION ALL SELECT 220208, 31215, 'creature_health', '1000'
    UNION ALL SELECT 220209, 31215, 'creature_strength', '1000'
    UNION ALL SELECT 220210, 31215, 'creature_constitution', '1000'
    UNION ALL SELECT 220211, 31216, 'lair_cell', '6035624'
    UNION ALL SELECT 220212, 31216, 'lair_slot_positions', '71.1,-57.9,-179.8;69.1,-57.7,-179.8;73.1,-58.0,-178.8'
    UNION ALL SELECT 220213, 31216, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 220214, 31216, 'lair_fix_position', '1'
    UNION ALL SELECT 220215, 31216, 'lair_invisible', '1'
    UNION ALL SELECT 220216, 31216, 'lair_wave_size', '3'
    UNION ALL SELECT 220217, 31216, 'lair_passive_waves', '3'
    UNION ALL SELECT 220218, 31216, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 220219, 31216, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 220220, 31216, 'lair_sight', '16'
    UNION ALL SELECT 220221, 31216, 'creature_xp', '0'
    UNION ALL SELECT 220222, 31216, 'creature_health', '1000'
    UNION ALL SELECT 220223, 31216, 'creature_strength', '1000'
    UNION ALL SELECT 220224, 31216, 'creature_constitution', '1000'
    UNION ALL SELECT 220225, 31217, 'lair_cell', '6035624'
    UNION ALL SELECT 220226, 31217, 'lair_slot_positions', '19.1,-62.9,-169.8;19.1,-63.0,-171.8'
    UNION ALL SELECT 220227, 31217, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 220228, 31217, 'lair_fix_position', '1'
    UNION ALL SELECT 220229, 31217, 'lair_invisible', '1'
    UNION ALL SELECT 220230, 31217, 'lair_wave_size', '2'
    UNION ALL SELECT 220231, 31217, 'lair_passive_waves', '3'
    UNION ALL SELECT 220232, 31217, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 220233, 31217, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 220234, 31217, 'lair_sight', '16'
    UNION ALL SELECT 220235, 31217, 'creature_xp', '0'
    UNION ALL SELECT 220236, 31217, 'creature_health', '1000'
    UNION ALL SELECT 220237, 31217, 'creature_strength', '1000'
    UNION ALL SELECT 220238, 31217, 'creature_constitution', '1000'
    UNION ALL SELECT 220239, 31218, 'lair_cell', '6035624'
    UNION ALL SELECT 220240, 31218, 'lair_slot_positions', '71.1,-46.8,-128.8;71.1,-45.8,-126.8;73.1,-45.9,-127.8'
    UNION ALL SELECT 220241, 31218, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 220242, 31218, 'lair_fix_position', '1'
    UNION ALL SELECT 220243, 31218, 'lair_invisible', '1'
    UNION ALL SELECT 220244, 31218, 'lair_wave_size', '3'
    UNION ALL SELECT 220245, 31218, 'lair_passive_waves', '3'
    UNION ALL SELECT 220246, 31218, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 220247, 31218, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 220248, 31218, 'lair_sight', '16'
    UNION ALL SELECT 220249, 31218, 'creature_xp', '0'
    UNION ALL SELECT 220250, 31218, 'creature_health', '1000'
    UNION ALL SELECT 220251, 31218, 'creature_strength', '1000'
    UNION ALL SELECT 220252, 31218, 'creature_constitution', '1000'
    UNION ALL SELECT 220253, 31219, 'lair_cell', '6035625'
    UNION ALL SELECT 220254, 31219, 'lair_slot_positions', '10.5,-63.6,-182.3;10.5,-63.9,-180.3;8.5,-63.8,-182.3'
    UNION ALL SELECT 220255, 31219, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 220256, 31219, 'lair_fix_position', '1'
    UNION ALL SELECT 220257, 31219, 'lair_invisible', '1'
    UNION ALL SELECT 220258, 31219, 'lair_wave_size', '3'
    UNION ALL SELECT 220259, 31219, 'lair_passive_waves', '3'
    UNION ALL SELECT 220260, 31219, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 220261, 31219, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 220262, 31219, 'lair_sight', '16'
    UNION ALL SELECT 220263, 31219, 'creature_xp', '0'
    UNION ALL SELECT 220264, 31219, 'creature_health', '1000'
    UNION ALL SELECT 220265, 31219, 'creature_strength', '1000'
    UNION ALL SELECT 220266, 31219, 'creature_constitution', '1000'
    UNION ALL SELECT 220267, 31220, 'lair_cell', '6035626'
    UNION ALL SELECT 220268, 31220, 'lair_slot_positions', '-13.5,-63.8,-224.5;-13.5,-64.3,-222.5'
    UNION ALL SELECT 220269, 31220, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 220270, 31220, 'lair_fix_position', '1'
    UNION ALL SELECT 220271, 31220, 'lair_invisible', '1'
    UNION ALL SELECT 220272, 31220, 'lair_wave_size', '2'
    UNION ALL SELECT 220273, 31220, 'lair_passive_waves', '3'
    UNION ALL SELECT 220274, 31220, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 220275, 31220, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 220276, 31220, 'lair_sight', '16'
    UNION ALL SELECT 220277, 31220, 'creature_xp', '0'
    UNION ALL SELECT 220278, 31220, 'creature_health', '1000'
    UNION ALL SELECT 220279, 31220, 'creature_strength', '1000'
    UNION ALL SELECT 220280, 31220, 'creature_constitution', '1000'
    UNION ALL SELECT 220281, 31221, 'lair_cell', '6035627'
    UNION ALL SELECT 220282, 31221, 'lair_slot_positions', '-92.0,-73.3,-172.8;-90.0,-73.0,-172.8;-93.0,-73.3,-174.8'
    UNION ALL SELECT 220283, 31221, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 220284, 31221, 'lair_fix_position', '1'
    UNION ALL SELECT 220285, 31221, 'lair_invisible', '1'
    UNION ALL SELECT 220286, 31221, 'lair_wave_size', '3'
    UNION ALL SELECT 220287, 31221, 'lair_passive_waves', '3'
    UNION ALL SELECT 220288, 31221, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 220289, 31221, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 220290, 31221, 'lair_sight', '16'
    UNION ALL SELECT 220291, 31221, 'creature_xp', '0'
    UNION ALL SELECT 220292, 31221, 'creature_health', '1000'
    UNION ALL SELECT 220293, 31221, 'creature_strength', '1000'
    UNION ALL SELECT 220294, 31221, 'creature_constitution', '1000'
    UNION ALL SELECT 220295, 31222, 'lair_cell', '6035627'
    UNION ALL SELECT 220296, 31222, 'lair_slot_positions', '-84.0,-70.2,-89.8;-82.0,-70.2,-89.8'
    UNION ALL SELECT 220297, 31222, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 220298, 31222, 'lair_fix_position', '1'
    UNION ALL SELECT 220299, 31222, 'lair_invisible', '1'
    UNION ALL SELECT 220300, 31222, 'lair_wave_size', '2'
    UNION ALL SELECT 220301, 31222, 'lair_passive_waves', '3'
    UNION ALL SELECT 220302, 31222, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 220303, 31222, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 220304, 31222, 'lair_sight', '16'
    UNION ALL SELECT 220305, 31222, 'creature_xp', '0'
    UNION ALL SELECT 220306, 31222, 'creature_health', '1000'
    UNION ALL SELECT 220307, 31222, 'creature_strength', '1000'
    UNION ALL SELECT 220308, 31222, 'creature_constitution', '1000'
    UNION ALL SELECT 220309, 31223, 'lair_cell', '6035627'
    UNION ALL SELECT 220310, 31223, 'lair_slot_positions', '-122.0,-69.9,-126.8;-124.0,-70.1,-126.8;-122.0,-69.9,-124.8'
    UNION ALL SELECT 220311, 31223, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 220312, 31223, 'lair_fix_position', '1'
    UNION ALL SELECT 220313, 31223, 'lair_invisible', '1'
    UNION ALL SELECT 220314, 31223, 'lair_wave_size', '3'
    UNION ALL SELECT 220315, 31223, 'lair_passive_waves', '3'
    UNION ALL SELECT 220316, 31223, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 220317, 31223, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 220318, 31223, 'lair_sight', '16'
    UNION ALL SELECT 220319, 31223, 'creature_xp', '0'
    UNION ALL SELECT 220320, 31223, 'creature_health', '1000'
    UNION ALL SELECT 220321, 31223, 'creature_strength', '1000'
    UNION ALL SELECT 220322, 31223, 'creature_constitution', '1000'
    UNION ALL SELECT 220323, 31224, 'lair_cell', '6035627'
    UNION ALL SELECT 220324, 31224, 'lair_slot_positions', '-51.0,-70.3,-192.8;-49.0,-70.1,-192.8'
    UNION ALL SELECT 220325, 31224, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 220326, 31224, 'lair_fix_position', '1'
    UNION ALL SELECT 220327, 31224, 'lair_invisible', '1'
    UNION ALL SELECT 220328, 31224, 'lair_wave_size', '2'
    UNION ALL SELECT 220329, 31224, 'lair_passive_waves', '3'
    UNION ALL SELECT 220330, 31224, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 220331, 31224, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 220332, 31224, 'lair_sight', '16'
    UNION ALL SELECT 220333, 31224, 'creature_xp', '0'
    UNION ALL SELECT 220334, 31224, 'creature_health', '1000'
    UNION ALL SELECT 220335, 31224, 'creature_strength', '1000'
    UNION ALL SELECT 220336, 31224, 'creature_constitution', '1000'
    UNION ALL SELECT 220337, 31225, 'lair_cell', '6035628'
    UNION ALL SELECT 220338, 31225, 'lair_slot_positions', '-78.5,-68.8,-102.3;-76.5,-68.6,-102.3;-78.5,-69.2,-100.3;-76.5,-68.0,-104.3'
    UNION ALL SELECT 220339, 31225, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 220340, 31225, 'lair_fix_position', '1'
    UNION ALL SELECT 220341, 31225, 'lair_invisible', '1'
    UNION ALL SELECT 220342, 31225, 'lair_wave_size', '4'
    UNION ALL SELECT 220343, 31225, 'lair_passive_waves', '3'
    UNION ALL SELECT 220344, 31225, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 220345, 31225, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 220346, 31225, 'lair_sight', '16'
    UNION ALL SELECT 220347, 31225, 'creature_xp', '0'
    UNION ALL SELECT 220348, 31225, 'creature_health', '1000'
    UNION ALL SELECT 220349, 31225, 'creature_strength', '1000'
    UNION ALL SELECT 220350, 31225, 'creature_constitution', '1000'
    UNION ALL SELECT 220351, 31226, 'lair_cell', '6035628'
    UNION ALL SELECT 220352, 31226, 'lair_slot_positions', '-72.5,-70.1,-92.3;-70.5,-69.7,-92.3;-72.5,-69.8,-94.3'
    UNION ALL SELECT 220353, 31226, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 220354, 31226, 'lair_fix_position', '1'
    UNION ALL SELECT 220355, 31226, 'lair_invisible', '1'
    UNION ALL SELECT 220356, 31226, 'lair_wave_size', '3'
    UNION ALL SELECT 220357, 31226, 'lair_passive_waves', '3'
    UNION ALL SELECT 220358, 31226, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 220359, 31226, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 220360, 31226, 'lair_sight', '16'
    UNION ALL SELECT 220361, 31226, 'creature_xp', '0'
    UNION ALL SELECT 220362, 31226, 'creature_health', '1000'
    UNION ALL SELECT 220363, 31226, 'creature_strength', '1000'
    UNION ALL SELECT 220364, 31226, 'creature_constitution', '1000'
    UNION ALL SELECT 220365, 31227, 'lair_cell', '6035628'
    UNION ALL SELECT 220366, 31227, 'lair_slot_positions', '-67.5,-68.3,-106.3;-69.5,-68.5,-105.3'
    UNION ALL SELECT 220367, 31227, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 220368, 31227, 'lair_fix_position', '1'
    UNION ALL SELECT 220369, 31227, 'lair_invisible', '1'
    UNION ALL SELECT 220370, 31227, 'lair_wave_size', '2'
    UNION ALL SELECT 220371, 31227, 'lair_passive_waves', '3'
    UNION ALL SELECT 220372, 31227, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 220373, 31227, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 220374, 31227, 'lair_sight', '16'
    UNION ALL SELECT 220375, 31227, 'creature_xp', '0'
    UNION ALL SELECT 220376, 31227, 'creature_health', '1000'
    UNION ALL SELECT 220377, 31227, 'creature_strength', '1000'
    UNION ALL SELECT 220378, 31227, 'creature_constitution', '1000'
    UNION ALL SELECT 220379, 31228, 'lair_cell', '6035629'
    UNION ALL SELECT 220380, 31228, 'lair_slot_positions', '-38.8,-82.3,-149.7;-38.8,-81.8,-147.7;-38.8,-82.4,-151.7'
    UNION ALL SELECT 220381, 31228, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 220382, 31228, 'lair_fix_position', '1'
    UNION ALL SELECT 220383, 31228, 'lair_invisible', '1'
    UNION ALL SELECT 220384, 31228, 'lair_wave_size', '3'
    UNION ALL SELECT 220385, 31228, 'lair_passive_waves', '3'
    UNION ALL SELECT 220386, 31228, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 220387, 31228, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 220388, 31228, 'lair_sight', '16'
    UNION ALL SELECT 220389, 31228, 'creature_xp', '0'
    UNION ALL SELECT 220390, 31228, 'creature_health', '1000'
    UNION ALL SELECT 220391, 31228, 'creature_strength', '1000'
    UNION ALL SELECT 220392, 31228, 'creature_constitution', '1000'
    UNION ALL SELECT 220393, 31229, 'lair_cell', '6035630'
    UNION ALL SELECT 220394, 31229, 'lair_slot_positions', '-98.9,-99.7,-110.0;-97.9,-100.1,-112.0'
    UNION ALL SELECT 220395, 31229, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 220396, 31229, 'lair_fix_position', '1'
    UNION ALL SELECT 220397, 31229, 'lair_invisible', '1'
    UNION ALL SELECT 220398, 31229, 'lair_wave_size', '2'
    UNION ALL SELECT 220399, 31229, 'lair_passive_waves', '3'
    UNION ALL SELECT 220400, 31229, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 220401, 31229, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 220402, 31229, 'lair_sight', '16'
    UNION ALL SELECT 220403, 31229, 'creature_xp', '0'
    UNION ALL SELECT 220404, 31229, 'creature_health', '1000'
    UNION ALL SELECT 220405, 31229, 'creature_strength', '1000'
    UNION ALL SELECT 220406, 31229, 'creature_constitution', '1000'
    UNION ALL SELECT 220407, 31230, 'lair_cell', '4275366'
    UNION ALL SELECT 220408, 31230, 'lair_slot_positions', '54.2,-68.0,-46.5;54.2,-68.1,-44.5'
    UNION ALL SELECT 220409, 31230, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 220410, 31230, 'lair_fix_position', '1'
    UNION ALL SELECT 220411, 31230, 'lair_invisible', '1'
    UNION ALL SELECT 220412, 31230, 'lair_wave_size', '2'
    UNION ALL SELECT 220413, 31230, 'lair_passive_waves', '3'
    UNION ALL SELECT 220414, 31230, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 220415, 31230, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 220416, 31230, 'lair_sight', '16'
    UNION ALL SELECT 220417, 31230, 'creature_xp', '0'
    UNION ALL SELECT 220418, 31230, 'creature_health', '1000'
    UNION ALL SELECT 220419, 31230, 'creature_strength', '1000'
    UNION ALL SELECT 220420, 31230, 'creature_constitution', '1000'
    UNION ALL SELECT 220421, 31231, 'lair_cell', '4275366'
    UNION ALL SELECT 220422, 31231, 'lair_slot_positions', '43.2,-46.8,-5.5;41.2,-46.0,-5.5'
    UNION ALL SELECT 220423, 31231, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 220424, 31231, 'lair_fix_position', '1'
    UNION ALL SELECT 220425, 31231, 'lair_invisible', '1'
    UNION ALL SELECT 220426, 31231, 'lair_wave_size', '2'
    UNION ALL SELECT 220427, 31231, 'lair_passive_waves', '3'
    UNION ALL SELECT 220428, 31231, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 220429, 31231, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 220430, 31231, 'lair_sight', '16'
    UNION ALL SELECT 220431, 31231, 'creature_xp', '0'
    UNION ALL SELECT 220432, 31231, 'creature_health', '1000'
    UNION ALL SELECT 220433, 31231, 'creature_strength', '1000'
    UNION ALL SELECT 220434, 31231, 'creature_constitution', '1000'
    UNION ALL SELECT 220435, 31232, 'lair_cell', '4275367'
    UNION ALL SELECT 220436, 31232, 'lair_slot_positions', '71.4,-70.5,-42.7;73.4,-70.2,-42.7;71.4,-69.6,-40.7'
    UNION ALL SELECT 220437, 31232, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 220438, 31232, 'lair_fix_position', '1'
    UNION ALL SELECT 220439, 31232, 'lair_invisible', '1'
    UNION ALL SELECT 220440, 31232, 'lair_wave_size', '3'
    UNION ALL SELECT 220441, 31232, 'lair_passive_waves', '3'
    UNION ALL SELECT 220442, 31232, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 220443, 31232, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 220444, 31232, 'lair_sight', '16'
    UNION ALL SELECT 220445, 31232, 'creature_xp', '0'
    UNION ALL SELECT 220446, 31232, 'creature_health', '1000'
    UNION ALL SELECT 220447, 31232, 'creature_strength', '1000'
    UNION ALL SELECT 220448, 31232, 'creature_constitution', '1000'
    UNION ALL SELECT 220449, 31233, 'lair_cell', '4275367'
    UNION ALL SELECT 220450, 31233, 'lair_slot_positions', '92.4,-61.7,-8.7;90.4,-61.4,-8.7'
    UNION ALL SELECT 220451, 31233, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 220452, 31233, 'lair_fix_position', '1'
    UNION ALL SELECT 220453, 31233, 'lair_invisible', '1'
    UNION ALL SELECT 220454, 31233, 'lair_wave_size', '2'
    UNION ALL SELECT 220455, 31233, 'lair_passive_waves', '3'
    UNION ALL SELECT 220456, 31233, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 220457, 31233, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 220458, 31233, 'lair_sight', '16'
    UNION ALL SELECT 220459, 31233, 'creature_xp', '0'
    UNION ALL SELECT 220460, 31233, 'creature_health', '1000'
    UNION ALL SELECT 220461, 31233, 'creature_strength', '1000'
    UNION ALL SELECT 220462, 31233, 'creature_constitution', '1000'
    UNION ALL SELECT 220463, 31234, 'lair_cell', '4275368'
    UNION ALL SELECT 220464, 31234, 'lair_slot_positions', '87.4,-76.5,-68.4;87.4,-76.6,-70.4;85.4,-76.4,-68.4'
    UNION ALL SELECT 220465, 31234, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 220466, 31234, 'lair_fix_position', '1'
    UNION ALL SELECT 220467, 31234, 'lair_invisible', '1'
    UNION ALL SELECT 220468, 31234, 'lair_wave_size', '3'
    UNION ALL SELECT 220469, 31234, 'lair_passive_waves', '3'
    UNION ALL SELECT 220470, 31234, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 220471, 31234, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 220472, 31234, 'lair_sight', '16'
    UNION ALL SELECT 220473, 31234, 'creature_xp', '0'
    UNION ALL SELECT 220474, 31234, 'creature_health', '1000'
    UNION ALL SELECT 220475, 31234, 'creature_strength', '1000'
    UNION ALL SELECT 220476, 31234, 'creature_constitution', '1000'
    UNION ALL SELECT 220477, 31235, 'lair_cell', '4275368'
    UNION ALL SELECT 220478, 31235, 'lair_slot_positions', '62.4,-76.6,-87.4;60.4,-76.7,-87.4'
    UNION ALL SELECT 220479, 31235, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 220480, 31235, 'lair_fix_position', '1'
    UNION ALL SELECT 220481, 31235, 'lair_invisible', '1'
    UNION ALL SELECT 220482, 31235, 'lair_wave_size', '2'
    UNION ALL SELECT 220483, 31235, 'lair_passive_waves', '3'
    UNION ALL SELECT 220484, 31235, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 220485, 31235, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 220486, 31235, 'lair_sight', '16'
    UNION ALL SELECT 220487, 31235, 'creature_xp', '0'
    UNION ALL SELECT 220488, 31235, 'creature_health', '1000'
    UNION ALL SELECT 220489, 31235, 'creature_strength', '1000'
    UNION ALL SELECT 220490, 31235, 'creature_constitution', '1000'
    UNION ALL SELECT 220491, 31236, 'lair_cell', '4275369'
    UNION ALL SELECT 220492, 31236, 'lair_slot_positions', '90.9,-46.5,-105.2;88.9,-46.8,-105.2;90.9,-46.6,-107.2'
    UNION ALL SELECT 220493, 31236, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 220494, 31236, 'lair_fix_position', '1'
    UNION ALL SELECT 220495, 31236, 'lair_invisible', '1'
    UNION ALL SELECT 220496, 31236, 'lair_wave_size', '3'
    UNION ALL SELECT 220497, 31236, 'lair_passive_waves', '3'
    UNION ALL SELECT 220498, 31236, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 220499, 31236, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 220500, 31236, 'lair_sight', '16'
    UNION ALL SELECT 220501, 31236, 'creature_xp', '0'
    UNION ALL SELECT 220502, 31236, 'creature_health', '1000'
    UNION ALL SELECT 220503, 31236, 'creature_strength', '1000'
    UNION ALL SELECT 220504, 31236, 'creature_constitution', '1000'
    UNION ALL SELECT 220505, 31237, 'lair_cell', '4275370'
    UNION ALL SELECT 220506, 31237, 'lair_slot_positions', '55.8,-73.8,-107.9;55.8,-74.3,-105.9'
    UNION ALL SELECT 220507, 31237, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 220508, 31237, 'lair_fix_position', '1'
    UNION ALL SELECT 220509, 31237, 'lair_invisible', '1'
    UNION ALL SELECT 220510, 31237, 'lair_wave_size', '2'
    UNION ALL SELECT 220511, 31237, 'lair_passive_waves', '3'
    UNION ALL SELECT 220512, 31237, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 220513, 31237, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 220514, 31237, 'lair_sight', '16'
    UNION ALL SELECT 220515, 31237, 'creature_xp', '0'
    UNION ALL SELECT 220516, 31237, 'creature_health', '1000'
    UNION ALL SELECT 220517, 31237, 'creature_strength', '1000'
    UNION ALL SELECT 220518, 31237, 'creature_constitution', '1000'
    UNION ALL SELECT 220519, 31238, 'lair_cell', '4275371'
    UNION ALL SELECT 220520, 31238, 'lair_slot_positions', '75.3,-65.9,-141.0;77.3,-65.5,-141.0;74.3,-66.4,-139.0'
    UNION ALL SELECT 220521, 31238, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 220522, 31238, 'lair_fix_position', '1'
    UNION ALL SELECT 220523, 31238, 'lair_invisible', '1'
    UNION ALL SELECT 220524, 31238, 'lair_wave_size', '3'
    UNION ALL SELECT 220525, 31238, 'lair_passive_waves', '3'
    UNION ALL SELECT 220526, 31238, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 220527, 31238, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 220528, 31238, 'lair_sight', '16'
    UNION ALL SELECT 220529, 31238, 'creature_xp', '0'
    UNION ALL SELECT 220530, 31238, 'creature_health', '1000'
    UNION ALL SELECT 220531, 31238, 'creature_strength', '1000'
    UNION ALL SELECT 220532, 31238, 'creature_constitution', '1000'
    UNION ALL SELECT 220533, 31239, 'lair_cell', '4275372'
    UNION ALL SELECT 220534, 31239, 'lair_slot_positions', '132.1,-66.4,-98.3;134.1,-66.6,-98.3'
    UNION ALL SELECT 220535, 31239, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 220536, 31239, 'lair_fix_position', '1'
    UNION ALL SELECT 220537, 31239, 'lair_invisible', '1'
    UNION ALL SELECT 220538, 31239, 'lair_wave_size', '2'
    UNION ALL SELECT 220539, 31239, 'lair_passive_waves', '3'
    UNION ALL SELECT 220540, 31239, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 220541, 31239, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 220542, 31239, 'lair_sight', '16'
    UNION ALL SELECT 220543, 31239, 'creature_xp', '0'
    UNION ALL SELECT 220544, 31239, 'creature_health', '1000'
    UNION ALL SELECT 220545, 31239, 'creature_strength', '1000'
    UNION ALL SELECT 220546, 31239, 'creature_constitution', '1000'
    UNION ALL SELECT 220547, 31240, 'lair_cell', '4275372'
    UNION ALL SELECT 220548, 31240, 'lair_slot_positions', '155.1,-65.6,-125.3;155.1,-65.7,-123.3;155.1,-65.5,-127.3'
    UNION ALL SELECT 220549, 31240, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 220550, 31240, 'lair_fix_position', '1'
    UNION ALL SELECT 220551, 31240, 'lair_invisible', '1'
    UNION ALL SELECT 220552, 31240, 'lair_wave_size', '3'
    UNION ALL SELECT 220553, 31240, 'lair_passive_waves', '3'
    UNION ALL SELECT 220554, 31240, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 220555, 31240, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 220556, 31240, 'lair_sight', '16'
    UNION ALL SELECT 220557, 31240, 'creature_xp', '0'
    UNION ALL SELECT 220558, 31240, 'creature_health', '1000'
    UNION ALL SELECT 220559, 31240, 'creature_strength', '1000'
    UNION ALL SELECT 220560, 31240, 'creature_constitution', '1000'
    UNION ALL SELECT 220561, 31241, 'lair_cell', '4275373'
    UNION ALL SELECT 220562, 31241, 'lair_slot_positions', '169.2,-66.8,-95.1'
    UNION ALL SELECT 220563, 31241, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 220564, 31241, 'lair_fix_position', '1'
    UNION ALL SELECT 220565, 31241, 'lair_invisible', '1'
    UNION ALL SELECT 220566, 31241, 'lair_wave_size', '1'
    UNION ALL SELECT 220567, 31241, 'lair_passive_waves', '3'
    UNION ALL SELECT 220568, 31241, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 220569, 31241, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 220570, 31241, 'lair_sight', '16'
    UNION ALL SELECT 220571, 31241, 'creature_xp', '0'
    UNION ALL SELECT 220572, 31241, 'creature_health', '1000'
    UNION ALL SELECT 220573, 31241, 'creature_strength', '1000'
    UNION ALL SELECT 220574, 31241, 'creature_constitution', '1000'
    UNION ALL SELECT 220575, 31242, 'lair_cell', '4275373'
    UNION ALL SELECT 220576, 31242, 'lair_slot_positions', '180.2,-66.0,-99.1'
    UNION ALL SELECT 220577, 31242, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 220578, 31242, 'lair_fix_position', '1'
    UNION ALL SELECT 220579, 31242, 'lair_invisible', '1'
    UNION ALL SELECT 220580, 31242, 'lair_wave_size', '1'
    UNION ALL SELECT 220581, 31242, 'lair_passive_waves', '3'
    UNION ALL SELECT 220582, 31242, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 220583, 31242, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 220584, 31242, 'lair_sight', '16'
    UNION ALL SELECT 220585, 31242, 'creature_xp', '0'
    UNION ALL SELECT 220586, 31242, 'creature_health', '1000'
    UNION ALL SELECT 220587, 31242, 'creature_strength', '1000'
    UNION ALL SELECT 220588, 31242, 'creature_constitution', '1000'
    UNION ALL SELECT 220589, 31243, 'lair_cell', '4275373'
    UNION ALL SELECT 220590, 31243, 'lair_slot_positions', '160.2,-66.9,-97.1;160.2,-67.0,-99.1'
    UNION ALL SELECT 220591, 31243, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 220592, 31243, 'lair_fix_position', '1'
    UNION ALL SELECT 220593, 31243, 'lair_invisible', '1'
    UNION ALL SELECT 220594, 31243, 'lair_wave_size', '2'
    UNION ALL SELECT 220595, 31243, 'lair_passive_waves', '3'
    UNION ALL SELECT 220596, 31243, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 220597, 31243, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 220598, 31243, 'lair_sight', '16'
    UNION ALL SELECT 220599, 31243, 'creature_xp', '0'
    UNION ALL SELECT 220600, 31243, 'creature_health', '1000'
    UNION ALL SELECT 220601, 31243, 'creature_strength', '1000'
    UNION ALL SELECT 220602, 31243, 'creature_constitution', '1000'
    UNION ALL SELECT 220603, 31244, 'lair_cell', '4275374'
    UNION ALL SELECT 220604, 31244, 'lair_slot_positions', '52.1,-49.1,-99.4;53.1,-48.9,-101.4'
    UNION ALL SELECT 220605, 31244, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 220606, 31244, 'lair_fix_position', '1'
    UNION ALL SELECT 220607, 31244, 'lair_invisible', '1'
    UNION ALL SELECT 220608, 31244, 'lair_wave_size', '2'
    UNION ALL SELECT 220609, 31244, 'lair_passive_waves', '3'
    UNION ALL SELECT 220610, 31244, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 220611, 31244, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 220612, 31244, 'lair_sight', '16'
    UNION ALL SELECT 220613, 31244, 'creature_xp', '0'
    UNION ALL SELECT 220614, 31244, 'creature_health', '1000'
    UNION ALL SELECT 220615, 31244, 'creature_strength', '1000'
    UNION ALL SELECT 220616, 31244, 'creature_constitution', '1000'
    UNION ALL SELECT 220617, 31245, 'lair_cell', '4275375'
    UNION ALL SELECT 220618, 31245, 'lair_slot_positions', '73.2,-45.7,-138.4;73.2,-46.0,-136.4'
    UNION ALL SELECT 220619, 31245, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 220620, 31245, 'lair_fix_position', '1'
    UNION ALL SELECT 220621, 31245, 'lair_invisible', '1'
    UNION ALL SELECT 220622, 31245, 'lair_wave_size', '2'
    UNION ALL SELECT 220623, 31245, 'lair_passive_waves', '3'
    UNION ALL SELECT 220624, 31245, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 220625, 31245, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 220626, 31245, 'lair_sight', '16'
    UNION ALL SELECT 220627, 31245, 'creature_xp', '0'
    UNION ALL SELECT 220628, 31245, 'creature_health', '1000'
    UNION ALL SELECT 220629, 31245, 'creature_strength', '1000'
    UNION ALL SELECT 220630, 31245, 'creature_constitution', '1000'
    UNION ALL SELECT 220631, 31246, 'lair_cell', '6035996'
    UNION ALL SELECT 220632, 31246, 'lair_slot_positions', '0.6,0.2,3.5;2.6,0.2,2.5'
    UNION ALL SELECT 220633, 31246, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 220634, 31246, 'lair_fix_position', '1'
    UNION ALL SELECT 220635, 31246, 'lair_invisible', '1'
    UNION ALL SELECT 220636, 31246, 'lair_wave_size', '2'
    UNION ALL SELECT 220637, 31246, 'lair_passive_waves', '3'
    UNION ALL SELECT 220638, 31246, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 220639, 31246, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 220640, 31246, 'lair_sight', '16'
    UNION ALL SELECT 220641, 31246, 'creature_xp', '0'
    UNION ALL SELECT 220642, 31246, 'creature_health', '1000'
    UNION ALL SELECT 220643, 31246, 'creature_strength', '1000'
    UNION ALL SELECT 220644, 31246, 'creature_constitution', '1000'
    UNION ALL SELECT 220645, 31247, 'lair_cell', '6035997'
    UNION ALL SELECT 220646, 31247, 'lair_slot_positions', '-2.5,0.2,-4.0;-4.5,0.2,-4.0'
    UNION ALL SELECT 220647, 31247, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 220648, 31247, 'lair_fix_position', '1'
    UNION ALL SELECT 220649, 31247, 'lair_invisible', '1'
    UNION ALL SELECT 220650, 31247, 'lair_wave_size', '2'
    UNION ALL SELECT 220651, 31247, 'lair_passive_waves', '3'
    UNION ALL SELECT 220652, 31247, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 220653, 31247, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 220654, 31247, 'lair_sight', '16'
    UNION ALL SELECT 220655, 31247, 'creature_xp', '0'
    UNION ALL SELECT 220656, 31247, 'creature_health', '1000'
    UNION ALL SELECT 220657, 31247, 'creature_strength', '1000'
    UNION ALL SELECT 220658, 31247, 'creature_constitution', '1000'
    UNION ALL SELECT 220659, 31248, 'lair_cell', '6035998'
    UNION ALL SELECT 220660, 31248, 'lair_slot_positions', '-3.0,-3.2,4.0;-3.0,-2.2,2.0'
    UNION ALL SELECT 220661, 31248, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 220662, 31248, 'lair_fix_position', '1'
    UNION ALL SELECT 220663, 31248, 'lair_invisible', '1'
    UNION ALL SELECT 220664, 31248, 'lair_wave_size', '2'
    UNION ALL SELECT 220665, 31248, 'lair_passive_waves', '3'
    UNION ALL SELECT 220666, 31248, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 220667, 31248, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 220668, 31248, 'lair_sight', '16'
    UNION ALL SELECT 220669, 31248, 'creature_xp', '0'
    UNION ALL SELECT 220670, 31248, 'creature_health', '1000'
    UNION ALL SELECT 220671, 31248, 'creature_strength', '1000'
    UNION ALL SELECT 220672, 31248, 'creature_constitution', '1000'
    UNION ALL SELECT 220673, 31249, 'lair_cell', '6035999'
    UNION ALL SELECT 220674, 31249, 'lair_slot_positions', '4.5,-6.8,-4.2;4.5,-6.7,-6.2'
    UNION ALL SELECT 220675, 31249, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 220676, 31249, 'lair_fix_position', '1'
    UNION ALL SELECT 220677, 31249, 'lair_invisible', '1'
    UNION ALL SELECT 220678, 31249, 'lair_wave_size', '2'
    UNION ALL SELECT 220679, 31249, 'lair_passive_waves', '3'
    UNION ALL SELECT 220680, 31249, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 220681, 31249, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 220682, 31249, 'lair_sight', '16'
    UNION ALL SELECT 220683, 31249, 'creature_xp', '0'
    UNION ALL SELECT 220684, 31249, 'creature_health', '1000'
    UNION ALL SELECT 220685, 31249, 'creature_strength', '1000'
    UNION ALL SELECT 220686, 31249, 'creature_constitution', '1000'
    UNION ALL SELECT 220687, 31250, 'lair_cell', '6036000'
    UNION ALL SELECT 220688, 31250, 'lair_slot_positions', '-3.0,-13.8,-18.0;-1.0,-13.1,-18.0'
    UNION ALL SELECT 220689, 31250, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 220690, 31250, 'lair_fix_position', '1'
    UNION ALL SELECT 220691, 31250, 'lair_invisible', '1'
    UNION ALL SELECT 220692, 31250, 'lair_wave_size', '2'
    UNION ALL SELECT 220693, 31250, 'lair_passive_waves', '3'
    UNION ALL SELECT 220694, 31250, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 220695, 31250, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 220696, 31250, 'lair_sight', '16'
    UNION ALL SELECT 220697, 31250, 'creature_xp', '0'
    UNION ALL SELECT 220698, 31250, 'creature_health', '1000'
    UNION ALL SELECT 220699, 31250, 'creature_strength', '1000'
    UNION ALL SELECT 220700, 31250, 'creature_constitution', '1000'
    UNION ALL SELECT 220701, 31251, 'lair_cell', '6036001'
    UNION ALL SELECT 220702, 31251, 'lair_slot_positions', '-1.5,-13.7,4.5;-1.5,-13.7,6.5'
    UNION ALL SELECT 220703, 31251, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 220704, 31251, 'lair_fix_position', '1'
    UNION ALL SELECT 220705, 31251, 'lair_invisible', '1'
    UNION ALL SELECT 220706, 31251, 'lair_wave_size', '2'
    UNION ALL SELECT 220707, 31251, 'lair_passive_waves', '3'
    UNION ALL SELECT 220708, 31251, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 220709, 31251, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 220710, 31251, 'lair_sight', '16'
    UNION ALL SELECT 220711, 31251, 'creature_xp', '0'
    UNION ALL SELECT 220712, 31251, 'creature_health', '1000'
    UNION ALL SELECT 220713, 31251, 'creature_strength', '1000'
    UNION ALL SELECT 220714, 31251, 'creature_constitution', '1000'
    UNION ALL SELECT 220715, 31252, 'lair_cell', '6036001'
    UNION ALL SELECT 220716, 31252, 'lair_slot_positions', '-4.5,-13.7,-11.5;-4.5,-13.7,-9.5'
    UNION ALL SELECT 220717, 31252, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 220718, 31252, 'lair_fix_position', '1'
    UNION ALL SELECT 220719, 31252, 'lair_invisible', '1'
    UNION ALL SELECT 220720, 31252, 'lair_wave_size', '2'
    UNION ALL SELECT 220721, 31252, 'lair_passive_waves', '3'
    UNION ALL SELECT 220722, 31252, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 220723, 31252, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 220724, 31252, 'lair_sight', '16'
    UNION ALL SELECT 220725, 31252, 'creature_xp', '0'
    UNION ALL SELECT 220726, 31252, 'creature_health', '1000'
    UNION ALL SELECT 220727, 31252, 'creature_strength', '1000'
    UNION ALL SELECT 220728, 31252, 'creature_constitution', '1000'
    UNION ALL SELECT 220729, 31253, 'lair_cell', '6036002'
    UNION ALL SELECT 220730, 31253, 'lair_slot_positions', '5.5,-13.8,13.2;4.5,-13.8,11.2'
    UNION ALL SELECT 220731, 31253, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 220732, 31253, 'lair_fix_position', '1'
    UNION ALL SELECT 220733, 31253, 'lair_invisible', '1'
    UNION ALL SELECT 220734, 31253, 'lair_wave_size', '2'
    UNION ALL SELECT 220735, 31253, 'lair_passive_waves', '3'
    UNION ALL SELECT 220736, 31253, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 220737, 31253, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 220738, 31253, 'lair_sight', '16'
    UNION ALL SELECT 220739, 31253, 'creature_xp', '0'
    UNION ALL SELECT 220740, 31253, 'creature_health', '1000'
    UNION ALL SELECT 220741, 31253, 'creature_strength', '1000'
    UNION ALL SELECT 220742, 31253, 'creature_constitution', '1000'
    UNION ALL SELECT 220743, 31254, 'lair_cell', '6036002'
    UNION ALL SELECT 220744, 31254, 'lair_slot_positions', '-5.5,-13.8,13.2;-5.5,-13.8,11.2'
    UNION ALL SELECT 220745, 31254, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 220746, 31254, 'lair_fix_position', '1'
    UNION ALL SELECT 220747, 31254, 'lair_invisible', '1'
    UNION ALL SELECT 220748, 31254, 'lair_wave_size', '2'
    UNION ALL SELECT 220749, 31254, 'lair_passive_waves', '3'
    UNION ALL SELECT 220750, 31254, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 220751, 31254, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 220752, 31254, 'lair_sight', '16'
    UNION ALL SELECT 220753, 31254, 'creature_xp', '0'
    UNION ALL SELECT 220754, 31254, 'creature_health', '1000'
    UNION ALL SELECT 220755, 31254, 'creature_strength', '1000'
    UNION ALL SELECT 220756, 31254, 'creature_constitution', '1000'
    UNION ALL SELECT 220757, 31255, 'lair_cell', '6036003'
    UNION ALL SELECT 220758, 31255, 'lair_slot_positions', '15.8,-13.8,4.8;14.8,-13.8,6.8'
    UNION ALL SELECT 220759, 31255, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 220760, 31255, 'lair_fix_position', '1'
    UNION ALL SELECT 220761, 31255, 'lair_invisible', '1'
    UNION ALL SELECT 220762, 31255, 'lair_wave_size', '2'
    UNION ALL SELECT 220763, 31255, 'lair_passive_waves', '3'
    UNION ALL SELECT 220764, 31255, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 220765, 31255, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 220766, 31255, 'lair_sight', '16'
    UNION ALL SELECT 220767, 31255, 'creature_xp', '0'
    UNION ALL SELECT 220768, 31255, 'creature_health', '1000'
    UNION ALL SELECT 220769, 31255, 'creature_strength', '1000'
    UNION ALL SELECT 220770, 31255, 'creature_constitution', '1000'
    UNION ALL SELECT 220771, 31256, 'lair_cell', '6036003'
    UNION ALL SELECT 220772, 31256, 'lair_slot_positions', '15.8,-13.8,14.8;13.8,-13.8,13.8'
    UNION ALL SELECT 220773, 31256, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 220774, 31256, 'lair_fix_position', '1'
    UNION ALL SELECT 220775, 31256, 'lair_invisible', '1'
    UNION ALL SELECT 220776, 31256, 'lair_wave_size', '2'
    UNION ALL SELECT 220777, 31256, 'lair_passive_waves', '3'
    UNION ALL SELECT 220778, 31256, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 220779, 31256, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 220780, 31256, 'lair_sight', '16'
    UNION ALL SELECT 220781, 31256, 'creature_xp', '0'
    UNION ALL SELECT 220782, 31256, 'creature_health', '1000'
    UNION ALL SELECT 220783, 31256, 'creature_strength', '1000'
    UNION ALL SELECT 220784, 31256, 'creature_constitution', '1000'
    UNION ALL SELECT 220785, 31257, 'lair_cell', '6036004'
    UNION ALL SELECT 220786, 31257, 'lair_slot_positions', '13.8,-13.8,-15.5'
    UNION ALL SELECT 220787, 31257, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 220788, 31257, 'lair_fix_position', '1'
    UNION ALL SELECT 220789, 31257, 'lair_invisible', '1'
    UNION ALL SELECT 220790, 31257, 'lair_wave_size', '1'
    UNION ALL SELECT 220791, 31257, 'lair_passive_waves', '3'
    UNION ALL SELECT 220792, 31257, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 220793, 31257, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 220794, 31257, 'lair_sight', '16'
    UNION ALL SELECT 220795, 31257, 'creature_xp', '0'
    UNION ALL SELECT 220796, 31257, 'creature_health', '1000'
    UNION ALL SELECT 220797, 31257, 'creature_strength', '1000'
    UNION ALL SELECT 220798, 31257, 'creature_constitution', '1000'
    UNION ALL SELECT 220799, 31258, 'lair_cell', '6036004'
    UNION ALL SELECT 220800, 31258, 'lair_slot_positions', '15.8,-13.8,-5.5'
    UNION ALL SELECT 220801, 31258, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 220802, 31258, 'lair_fix_position', '1'
    UNION ALL SELECT 220803, 31258, 'lair_invisible', '1'
    UNION ALL SELECT 220804, 31258, 'lair_wave_size', '1'
    UNION ALL SELECT 220805, 31258, 'lair_passive_waves', '3'
    UNION ALL SELECT 220806, 31258, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 220807, 31258, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 220808, 31258, 'lair_sight', '16'
    UNION ALL SELECT 220809, 31258, 'creature_xp', '0'
    UNION ALL SELECT 220810, 31258, 'creature_health', '1000'
    UNION ALL SELECT 220811, 31258, 'creature_strength', '1000'
    UNION ALL SELECT 220812, 31258, 'creature_constitution', '1000'
    UNION ALL SELECT 220813, 31259, 'lair_cell', '6036004'
    UNION ALL SELECT 220814, 31259, 'lair_slot_positions', '18.8,-11.5,-20.5;16.8,-11.5,-20.5'
    UNION ALL SELECT 220815, 31259, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 220816, 31259, 'lair_fix_position', '1'
    UNION ALL SELECT 220817, 31259, 'lair_invisible', '1'
    UNION ALL SELECT 220818, 31259, 'lair_wave_size', '2'
    UNION ALL SELECT 220819, 31259, 'lair_passive_waves', '3'
    UNION ALL SELECT 220820, 31259, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 220821, 31259, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 220822, 31259, 'lair_sight', '16'
    UNION ALL SELECT 220823, 31259, 'creature_xp', '0'
    UNION ALL SELECT 220824, 31259, 'creature_health', '1000'
    UNION ALL SELECT 220825, 31259, 'creature_strength', '1000'
    UNION ALL SELECT 220826, 31259, 'creature_constitution', '1000'
  ) v INNER JOIN attributes a ON (a.name = v.name);

SET FOREIGN_KEY_CHECKS = @park_checks;

-- dantooine: crystal_cave, janta_cave, kunga_cave
-- who stands where: reconstructed
-- the old keys of these tables point to tables that nothing fills any more (docs/SPAWNS.md)
SET @park_checks = @@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS = 0;

INSERT IGNORE INTO creature_groups (id, creature_group_id, creature_id) VALUES
  (31260, 31260, 10405),
  (31261, 31261, 10405),
  (31262, 31262, 10406),
  (31263, 31262, 10405),
  (31264, 31263, 21503),
  (31265, 31264, 10412),
  (31266, 31265, 10414),
  (31267, 31266, 10415),
  (31268, 31266, 10418),
  (31269, 31267, 10416),
  (31270, 31267, 10417),
  (31271, 31268, 10420),
  (31272, 31268, 10422),
  (31273, 31269, 10419),
  (31274, 31269, 10422),
  (31275, 31270, 10422),
  (31276, 31271, 10423),
  (31277, 31272, 10421),
  (31278, 31273, 10424),
  (31279, 31274, 10426),
  (31280, 31275, 10429),
  (31281, 31276, 10431),
  (31282, 31276, 10428),
  (31283, 31277, 10432),
  (31284, 31277, 10434),
  (31285, 31278, 10433),
  (31286, 31278, 10434),
  (31287, 31279, 10430),
  (31288, 31279, 10427),
  (31289, 31280, 10433),
  (31290, 31281, 10432),
  (31291, 31282, 10434),
  (31292, 31283, 10425),
  (31293, 31283, 10424);

INSERT IGNORE INTO lair_templates (id, lair_object_string, stf_name, stf_file, stf_detail_name, stf_detail_file) VALUES
  (31260, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31261, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31262, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31263, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31264, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31265, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31266, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31267, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31268, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31269, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31270, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31271, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31272, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31273, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31274, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31275, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31276, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31277, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31278, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31279, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31280, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31281, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31282, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31283, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31284, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31285, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31286, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31287, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31288, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31289, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31290, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31291, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31292, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31293, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31294, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31295, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31296, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31297, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31298, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31299, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31300, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31301, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31302, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31303, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31304, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31305, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31306, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31307, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31308, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31309, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31310, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31311, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31312, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31313, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31314, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31315, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31316, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31317, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31318, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31319, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31320, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31321, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31322, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31323, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31324, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31325, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31326, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31327, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', '');

INSERT IGNORE INTO lairs (id, creature_spawn_region, family, faction, lair_template, creature_group, count, spawn_x, spawn_y, spawn_z, spawn_dir_Y, spawn_dir_W) VALUES
  (31260, 803, 9, 1, 31260, 31260, 1, 43.2, -46.4, -14.5, 1, 0),
  (31261, 803, 9, 1, 31261, 31261, 1, 22.2, -41.8, -69.5, 1, 0),
  (31262, 803, 9, 1, 31262, 31261, 1, 90.4, -66.4, -35.7, 1, 0),
  (31263, 803, 9, 1, 31263, 31262, 1, 80.4, -76.3, -67.4, 1, 0),
  (31264, 803, 9, 1, 31264, 31261, 1, 81.9, -46.3, -111.2, 1, 0),
  (31265, 803, 9, 1, 31265, 31262, 1, 54.8, -71.1, -115.9, 1, 0),
  (31266, 803, 9, 1, 31266, 31261, 1, 75.3, -65.9, -141.0, 1, 0),
  (31267, 803, 9, 1, 31267, 31262, 1, 114.1, -66.6, -117.3, 1, 0),
  (31268, 803, 9, 1, 31268, 31261, 1, 156.1, -66.5, -95.3, 1, 0),
  (31269, 803, 9, 1, 31269, 31263, 1, 188.2, -65.3, -110.1, 1, 0),
  (31270, 803, 9, 1, 31270, 31262, 1, 49.1, -51.8, -83.4, 1, 0),
  (31271, 803, 9, 1, 31271, 31261, 1, 78.2, -46.6, -140.4, 1, 0),
  (31272, 803, 9, 1, 31272, 31264, 1, 6.9, -23.5, -23.3, 1, 0),
  (31273, 803, 9, 1, 31273, 31265, 1, -8.2, -40.4, -60.0, 1, 0),
  (31274, 803, 9, 1, 31274, 31266, 1, 40.5, -46.6, -85.1, 1, 0),
  (31275, 803, 9, 1, 31275, 31267, 1, 32.5, -44.8, -47.1, 1, 0),
  (31276, 803, 9, 1, 31276, 31265, 1, 52.1, -56.5, -170.8, 1, 0),
  (31277, 803, 9, 1, 31277, 31266, 1, -10.9, -45.0, -129.8, 1, 0),
  (31278, 803, 9, 1, 31278, 31267, 1, 51.1, -47.2, -117.8, 1, 0),
  (31279, 803, 9, 1, 31279, 31265, 1, 25.1, -52.7, -145.8, 1, 0),
  (31280, 803, 9, 1, 31280, 31268, 1, -34.5, -66.5, -180.3, 1, 0),
  (31281, 803, 9, 1, 31281, 31269, 1, -3.5, -65.2, -208.5, 1, 0),
  (31282, 803, 9, 1, 31282, 31270, 1, -85.0, -70.1, -119.8, 1, 0),
  (31283, 803, 9, 1, 31283, 31268, 1, -116.0, -68.8, -205.8, 1, 0),
  (31284, 803, 9, 1, 31284, 31269, 1, -43.0, -69.0, -182.8, 1, 0),
  (31285, 803, 9, 1, 31285, 31270, 1, -123.0, -68.7, -156.8, 1, 0),
  (31286, 803, 9, 1, 31286, 31271, 1, -63.5, -68.2, -105.3, 1, 0),
  (31287, 803, 9, 1, 31287, 31272, 1, -52.5, -68.7, -109.3, 1, 0),
  (31288, 803, 9, 1, 31288, 31270, 1, -67.5, -69.3, -94.3, 1, 0),
  (31289, 803, 9, 1, 31289, 31268, 1, -31.8, -80.3, -150.7, 1, 0),
  (31290, 803, 9, 1, 31290, 31269, 1, -77.9, -100.5, -120.0, 1, 0),
  (31291, 803, 9, 1, 31291, 31273, 1, -25.2, -30.5, -19.1, 1, 0),
  (31292, 803, 9, 1, 31292, 31274, 1, -38.6, -30.4, -45.4, 1, 0),
  (31293, 803, 9, 1, 31293, 31275, 1, -67.4, -46.1, -25.2, 1, 0),
  (31294, 803, 9, 1, 31294, 31276, 1, -77.2, -47.3, -68.9, 1, 0),
  (31295, 803, 9, 1, 31295, 31274, 1, -62.2, -30.8, -39.9, 1, 0),
  (31296, 803, 9, 1, 31296, 31275, 1, -93.6, -50.2, -55.9, 1, 0),
  (31297, 803, 9, 1, 31297, 31276, 1, -144.6, -49.8, -61.9, 1, 0),
  (31298, 803, 9, 1, 31298, 31274, 1, -72.4, -35.9, -91.9, 1, 0),
  (31299, 803, 9, 1, 31299, 31277, 1, -166.8, -50.0, -42.9, 1, 0),
  (31300, 803, 9, 1, 31300, 31278, 1, -86.0, -72.0, -105.8, 1, 0),
  (31301, 803, 9, 1, 31301, 31279, 1, -113.0, -69.7, -117.8, 1, 0),
  (31302, 803, 9, 1, 31302, 31277, 1, -71.0, -37.9, -119.8, 1, 0),
  (31303, 803, 9, 1, 31303, 31278, 1, -169.2, -49.6, -78.7, 1, 0),
  (31304, 803, 9, 1, 31304, 31279, 1, -96.4, -39.1, -87.9, 1, 0),
  (31305, 803, 9, 1, 31305, 31277, 1, -144.4, -54.1, -80.9, 1, 0),
  (31306, 803, 9, 1, 31306, 31280, 1, -142.8, -53.9, -100.6, 1, 0),
  (31307, 803, 9, 1, 31307, 31281, 1, -144.8, -53.4, -111.6, 1, 0),
  (31308, 803, 9, 1, 31308, 31282, 1, -135.8, -54.3, -96.6, 1, 0),
  (31309, 803, 9, 1, 31309, 31278, 1, -89.0, -56.9, -40.2, 1, 0),
  (31310, 803, 9, 1, 31310, 31279, 1, -115.1, -58.1, -27.5, 1, 0),
  (31311, 803, 9, 1, 31311, 31277, 1, -110.5, -43.8, -10.1, 1, 0),
  (31312, 803, 9, 1, 31312, 31278, 1, -137.4, -57.3, -23.9, 1, 0),
  (31313, 803, 9, 1, 31313, 31283, 1, 18.9, -25.0, -30.9, 1, 0),
  (31314, 803, 9, 1, 31314, 31275, 1, -0.1, -35.9, -80.5, 1, 0),
  (31315, 803, 9, 1, 31315, 31276, 1, -30.4, -36.0, -70.9, 1, 0),
  (31316, 803, 9, 1, 31316, 31274, 1, -56.1, -50.5, -103.5, 1, 0),
  (31317, 803, 9, 1, 31317, 31275, 1, -8.1, -44.0, -96.5, 1, 0),
  (31318, 803, 9, 1, 31318, 31279, 1, -121.3, -53.7, -112.9, 1, 0),
  (31319, 803, 9, 1, 31319, 31277, 1, -104.4, -67.0, -133.8, 1, 0),
  (31320, 803, 9, 1, 31320, 31278, 1, -47.8, -70.1, -120.5, 1, 0),
  (31321, 803, 9, 1, 31321, 31276, 1, -12.0, -68.3, -108.6, 1, 0),
  (31322, 803, 9, 1, 31322, 31274, 1, 46.0, -67.3, -68.2, 1, 0),
  (31323, 803, 9, 1, 31323, 31275, 1, 31.0, -69.2, -114.2, 1, 0),
  (31324, 803, 9, 1, 31324, 31279, 1, -83.2, -65.0, -198.6, 1, 0),
  (31325, 803, 9, 1, 31325, 31277, 1, -44.2, -66.6, -154.6, 1, 0),
  (31326, 803, 9, 1, 31326, 31278, 1, -85.2, -65.9, -158.6, 1, 0),
  (31327, 803, 9, 1, 31327, 31279, 1, -55.0, -66.3, -206.9, 1, 0);

INSERT IGNORE INTO lair_attributes (id, lair_id, attribute_id, value, `order`)
  SELECT v.line, v.lair, a.id, v.value, 0 FROM (
    SELECT 220827 AS line, 31260 AS lair, 'lair_cell' AS name, '8535484' AS value
    UNION ALL SELECT 220828, 31260, 'lair_slot_positions', '43.2,-46.4,-14.5'
    UNION ALL SELECT 220829, 31260, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 220830, 31260, 'lair_fix_position', '1'
    UNION ALL SELECT 220831, 31260, 'lair_invisible', '1'
    UNION ALL SELECT 220832, 31260, 'lair_wave_size', '1'
    UNION ALL SELECT 220833, 31260, 'lair_passive_waves', '3'
    UNION ALL SELECT 220834, 31260, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 220835, 31260, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 220836, 31260, 'lair_sight', '16'
    UNION ALL SELECT 220837, 31260, 'creature_xp', '0'
    UNION ALL SELECT 220838, 31260, 'creature_health', '1000'
    UNION ALL SELECT 220839, 31260, 'creature_strength', '1000'
    UNION ALL SELECT 220840, 31260, 'creature_constitution', '1000'
    UNION ALL SELECT 220841, 31261, 'lair_cell', '8535484'
    UNION ALL SELECT 220842, 31261, 'lair_slot_positions', '22.2,-41.8,-69.5;23.2,-42.3,-67.5'
    UNION ALL SELECT 220843, 31261, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 220844, 31261, 'lair_fix_position', '1'
    UNION ALL SELECT 220845, 31261, 'lair_invisible', '1'
    UNION ALL SELECT 220846, 31261, 'lair_wave_size', '2'
    UNION ALL SELECT 220847, 31261, 'lair_passive_waves', '3'
    UNION ALL SELECT 220848, 31261, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 220849, 31261, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 220850, 31261, 'lair_sight', '16'
    UNION ALL SELECT 220851, 31261, 'creature_xp', '0'
    UNION ALL SELECT 220852, 31261, 'creature_health', '1000'
    UNION ALL SELECT 220853, 31261, 'creature_strength', '1000'
    UNION ALL SELECT 220854, 31261, 'creature_constitution', '1000'
    UNION ALL SELECT 220855, 31262, 'lair_cell', '8535485'
    UNION ALL SELECT 220856, 31262, 'lair_slot_positions', '90.4,-66.4,-35.7;90.4,-65.9,-33.7'
    UNION ALL SELECT 220857, 31262, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 220858, 31262, 'lair_fix_position', '1'
    UNION ALL SELECT 220859, 31262, 'lair_invisible', '1'
    UNION ALL SELECT 220860, 31262, 'lair_wave_size', '2'
    UNION ALL SELECT 220861, 31262, 'lair_passive_waves', '3'
    UNION ALL SELECT 220862, 31262, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 220863, 31262, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 220864, 31262, 'lair_sight', '16'
    UNION ALL SELECT 220865, 31262, 'creature_xp', '0'
    UNION ALL SELECT 220866, 31262, 'creature_health', '1000'
    UNION ALL SELECT 220867, 31262, 'creature_strength', '1000'
    UNION ALL SELECT 220868, 31262, 'creature_constitution', '1000'
    UNION ALL SELECT 220869, 31263, 'lair_cell', '8535486'
    UNION ALL SELECT 220870, 31263, 'lair_slot_positions', '80.4,-76.3,-67.4;82.4,-76.2,-67.4'
    UNION ALL SELECT 220871, 31263, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 220872, 31263, 'lair_fix_position', '1'
    UNION ALL SELECT 220873, 31263, 'lair_invisible', '1'
    UNION ALL SELECT 220874, 31263, 'lair_wave_size', '2'
    UNION ALL SELECT 220875, 31263, 'lair_passive_waves', '3'
    UNION ALL SELECT 220876, 31263, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 220877, 31263, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 220878, 31263, 'lair_sight', '16'
    UNION ALL SELECT 220879, 31263, 'creature_xp', '0'
    UNION ALL SELECT 220880, 31263, 'creature_health', '1000'
    UNION ALL SELECT 220881, 31263, 'creature_strength', '1000'
    UNION ALL SELECT 220882, 31263, 'creature_constitution', '1000'
    UNION ALL SELECT 220883, 31264, 'lair_cell', '8535487'
    UNION ALL SELECT 220884, 31264, 'lair_slot_positions', '81.9,-46.3,-111.2;81.9,-46.2,-113.2'
    UNION ALL SELECT 220885, 31264, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 220886, 31264, 'lair_fix_position', '1'
    UNION ALL SELECT 220887, 31264, 'lair_invisible', '1'
    UNION ALL SELECT 220888, 31264, 'lair_wave_size', '2'
    UNION ALL SELECT 220889, 31264, 'lair_passive_waves', '3'
    UNION ALL SELECT 220890, 31264, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 220891, 31264, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 220892, 31264, 'lair_sight', '16'
    UNION ALL SELECT 220893, 31264, 'creature_xp', '0'
    UNION ALL SELECT 220894, 31264, 'creature_health', '1000'
    UNION ALL SELECT 220895, 31264, 'creature_strength', '1000'
    UNION ALL SELECT 220896, 31264, 'creature_constitution', '1000'
    UNION ALL SELECT 220897, 31265, 'lair_cell', '8535488'
    UNION ALL SELECT 220898, 31265, 'lair_slot_positions', '54.8,-71.1,-115.9;56.8,-71.2,-115.9'
    UNION ALL SELECT 220899, 31265, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 220900, 31265, 'lair_fix_position', '1'
    UNION ALL SELECT 220901, 31265, 'lair_invisible', '1'
    UNION ALL SELECT 220902, 31265, 'lair_wave_size', '2'
    UNION ALL SELECT 220903, 31265, 'lair_passive_waves', '3'
    UNION ALL SELECT 220904, 31265, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 220905, 31265, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 220906, 31265, 'lair_sight', '16'
    UNION ALL SELECT 220907, 31265, 'creature_xp', '0'
    UNION ALL SELECT 220908, 31265, 'creature_health', '1000'
    UNION ALL SELECT 220909, 31265, 'creature_strength', '1000'
    UNION ALL SELECT 220910, 31265, 'creature_constitution', '1000'
    UNION ALL SELECT 220911, 31266, 'lair_cell', '8535489'
    UNION ALL SELECT 220912, 31266, 'lair_slot_positions', '75.3,-65.9,-141.0;74.3,-66.4,-139.0'
    UNION ALL SELECT 220913, 31266, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 220914, 31266, 'lair_fix_position', '1'
    UNION ALL SELECT 220915, 31266, 'lair_invisible', '1'
    UNION ALL SELECT 220916, 31266, 'lair_wave_size', '2'
    UNION ALL SELECT 220917, 31266, 'lair_passive_waves', '3'
    UNION ALL SELECT 220918, 31266, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 220919, 31266, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 220920, 31266, 'lair_sight', '16'
    UNION ALL SELECT 220921, 31266, 'creature_xp', '0'
    UNION ALL SELECT 220922, 31266, 'creature_health', '1000'
    UNION ALL SELECT 220923, 31266, 'creature_strength', '1000'
    UNION ALL SELECT 220924, 31266, 'creature_constitution', '1000'
    UNION ALL SELECT 220925, 31267, 'lair_cell', '8535490'
    UNION ALL SELECT 220926, 31267, 'lair_slot_positions', '114.1,-66.6,-117.3;112.1,-66.2,-117.3'
    UNION ALL SELECT 220927, 31267, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 220928, 31267, 'lair_fix_position', '1'
    UNION ALL SELECT 220929, 31267, 'lair_invisible', '1'
    UNION ALL SELECT 220930, 31267, 'lair_wave_size', '2'
    UNION ALL SELECT 220931, 31267, 'lair_passive_waves', '3'
    UNION ALL SELECT 220932, 31267, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 220933, 31267, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 220934, 31267, 'lair_sight', '16'
    UNION ALL SELECT 220935, 31267, 'creature_xp', '0'
    UNION ALL SELECT 220936, 31267, 'creature_health', '1000'
    UNION ALL SELECT 220937, 31267, 'creature_strength', '1000'
    UNION ALL SELECT 220938, 31267, 'creature_constitution', '1000'
    UNION ALL SELECT 220939, 31268, 'lair_cell', '8535490'
    UNION ALL SELECT 220940, 31268, 'lair_slot_positions', '156.1,-66.5,-95.3;156.1,-66.5,-97.3'
    UNION ALL SELECT 220941, 31268, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 220942, 31268, 'lair_fix_position', '1'
    UNION ALL SELECT 220943, 31268, 'lair_invisible', '1'
    UNION ALL SELECT 220944, 31268, 'lair_wave_size', '2'
    UNION ALL SELECT 220945, 31268, 'lair_passive_waves', '3'
    UNION ALL SELECT 220946, 31268, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 220947, 31268, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 220948, 31268, 'lair_sight', '16'
    UNION ALL SELECT 220949, 31268, 'creature_xp', '0'
    UNION ALL SELECT 220950, 31268, 'creature_health', '1000'
    UNION ALL SELECT 220951, 31268, 'creature_strength', '1000'
    UNION ALL SELECT 220952, 31268, 'creature_constitution', '1000'
    UNION ALL SELECT 220953, 31269, 'lair_cell', '8535491'
    UNION ALL SELECT 220954, 31269, 'lair_slot_positions', '188.2,-65.3,-110.1;189.2,-65.8,-108.1'
    UNION ALL SELECT 220955, 31269, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 220956, 31269, 'lair_fix_position', '1'
    UNION ALL SELECT 220957, 31269, 'lair_invisible', '1'
    UNION ALL SELECT 220958, 31269, 'lair_wave_size', '2'
    UNION ALL SELECT 220959, 31269, 'lair_passive_waves', '3'
    UNION ALL SELECT 220960, 31269, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 220961, 31269, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 220962, 31269, 'lair_sight', '16'
    UNION ALL SELECT 220963, 31269, 'creature_xp', '0'
    UNION ALL SELECT 220964, 31269, 'creature_health', '1000'
    UNION ALL SELECT 220965, 31269, 'creature_strength', '1000'
    UNION ALL SELECT 220966, 31269, 'creature_constitution', '1000'
    UNION ALL SELECT 220967, 31270, 'lair_cell', '8535492'
    UNION ALL SELECT 220968, 31270, 'lair_slot_positions', '49.1,-51.8,-83.4;49.1,-51.5,-81.4'
    UNION ALL SELECT 220969, 31270, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 220970, 31270, 'lair_fix_position', '1'
    UNION ALL SELECT 220971, 31270, 'lair_invisible', '1'
    UNION ALL SELECT 220972, 31270, 'lair_wave_size', '2'
    UNION ALL SELECT 220973, 31270, 'lair_passive_waves', '3'
    UNION ALL SELECT 220974, 31270, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 220975, 31270, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 220976, 31270, 'lair_sight', '16'
    UNION ALL SELECT 220977, 31270, 'creature_xp', '0'
    UNION ALL SELECT 220978, 31270, 'creature_health', '1000'
    UNION ALL SELECT 220979, 31270, 'creature_strength', '1000'
    UNION ALL SELECT 220980, 31270, 'creature_constitution', '1000'
    UNION ALL SELECT 220981, 31271, 'lair_cell', '8535493'
    UNION ALL SELECT 220982, 31271, 'lair_slot_positions', '78.2,-46.6,-140.4;77.2,-46.6,-142.4'
    UNION ALL SELECT 220983, 31271, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 220984, 31271, 'lair_fix_position', '1'
    UNION ALL SELECT 220985, 31271, 'lair_invisible', '1'
    UNION ALL SELECT 220986, 31271, 'lair_wave_size', '2'
    UNION ALL SELECT 220987, 31271, 'lair_passive_waves', '3'
    UNION ALL SELECT 220988, 31271, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 220989, 31271, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 220990, 31271, 'lair_sight', '16'
    UNION ALL SELECT 220991, 31271, 'creature_xp', '0'
    UNION ALL SELECT 220992, 31271, 'creature_health', '1000'
    UNION ALL SELECT 220993, 31271, 'creature_strength', '1000'
    UNION ALL SELECT 220994, 31271, 'creature_constitution', '1000'
    UNION ALL SELECT 220995, 31272, 'lair_cell', '529324'
    UNION ALL SELECT 220996, 31272, 'lair_slot_positions', '6.9,-23.5,-23.3;4.9,-23.9,-23.3'
    UNION ALL SELECT 220997, 31272, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 220998, 31272, 'lair_fix_position', '1'
    UNION ALL SELECT 220999, 31272, 'lair_invisible', '1'
    UNION ALL SELECT 221000, 31272, 'lair_wave_size', '2'
    UNION ALL SELECT 221001, 31272, 'lair_passive_waves', '3'
    UNION ALL SELECT 221002, 31272, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 221003, 31272, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 221004, 31272, 'lair_sight', '16'
    UNION ALL SELECT 221005, 31272, 'creature_xp', '0'
    UNION ALL SELECT 221006, 31272, 'creature_health', '1000'
    UNION ALL SELECT 221007, 31272, 'creature_strength', '1000'
    UNION ALL SELECT 221008, 31272, 'creature_constitution', '1000'
    UNION ALL SELECT 221009, 31273, 'lair_cell', '529325'
    UNION ALL SELECT 221010, 31273, 'lair_slot_positions', '-8.2,-40.4,-60.0;-8.2,-40.8,-62.0'
    UNION ALL SELECT 221011, 31273, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 221012, 31273, 'lair_fix_position', '1'
    UNION ALL SELECT 221013, 31273, 'lair_invisible', '1'
    UNION ALL SELECT 221014, 31273, 'lair_wave_size', '2'
    UNION ALL SELECT 221015, 31273, 'lair_passive_waves', '3'
    UNION ALL SELECT 221016, 31273, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 221017, 31273, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 221018, 31273, 'lair_sight', '16'
    UNION ALL SELECT 221019, 31273, 'creature_xp', '0'
    UNION ALL SELECT 221020, 31273, 'creature_health', '1000'
    UNION ALL SELECT 221021, 31273, 'creature_strength', '1000'
    UNION ALL SELECT 221022, 31273, 'creature_constitution', '1000'
    UNION ALL SELECT 221023, 31274, 'lair_cell', '529326'
    UNION ALL SELECT 221024, 31274, 'lair_slot_positions', '40.5,-46.6,-85.1;40.5,-46.6,-83.1;40.5,-46.4,-87.1'
    UNION ALL SELECT 221025, 31274, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 221026, 31274, 'lair_fix_position', '1'
    UNION ALL SELECT 221027, 31274, 'lair_invisible', '1'
    UNION ALL SELECT 221028, 31274, 'lair_wave_size', '3'
    UNION ALL SELECT 221029, 31274, 'lair_passive_waves', '3'
    UNION ALL SELECT 221030, 31274, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 221031, 31274, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 221032, 31274, 'lair_sight', '16'
    UNION ALL SELECT 221033, 31274, 'creature_xp', '0'
    UNION ALL SELECT 221034, 31274, 'creature_health', '1000'
    UNION ALL SELECT 221035, 31274, 'creature_strength', '1000'
    UNION ALL SELECT 221036, 31274, 'creature_constitution', '1000'
    UNION ALL SELECT 221037, 31275, 'lair_cell', '529326'
    UNION ALL SELECT 221038, 31275, 'lair_slot_positions', '32.5,-44.8,-47.1;33.5,-45.2,-49.1'
    UNION ALL SELECT 221039, 31275, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 221040, 31275, 'lair_fix_position', '1'
    UNION ALL SELECT 221041, 31275, 'lair_invisible', '1'
    UNION ALL SELECT 221042, 31275, 'lair_wave_size', '2'
    UNION ALL SELECT 221043, 31275, 'lair_passive_waves', '3'
    UNION ALL SELECT 221044, 31275, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 221045, 31275, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 221046, 31275, 'lair_sight', '16'
    UNION ALL SELECT 221047, 31275, 'creature_xp', '0'
    UNION ALL SELECT 221048, 31275, 'creature_health', '1000'
    UNION ALL SELECT 221049, 31275, 'creature_strength', '1000'
    UNION ALL SELECT 221050, 31275, 'creature_constitution', '1000'
    UNION ALL SELECT 221051, 31276, 'lair_cell', '529327'
    UNION ALL SELECT 221052, 31276, 'lair_slot_positions', '52.1,-56.5,-170.8;54.1,-56.4,-170.8'
    UNION ALL SELECT 221053, 31276, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 221054, 31276, 'lair_fix_position', '1'
    UNION ALL SELECT 221055, 31276, 'lair_invisible', '1'
    UNION ALL SELECT 221056, 31276, 'lair_wave_size', '2'
    UNION ALL SELECT 221057, 31276, 'lair_passive_waves', '3'
    UNION ALL SELECT 221058, 31276, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 221059, 31276, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 221060, 31276, 'lair_sight', '16'
    UNION ALL SELECT 221061, 31276, 'creature_xp', '0'
    UNION ALL SELECT 221062, 31276, 'creature_health', '1000'
    UNION ALL SELECT 221063, 31276, 'creature_strength', '1000'
    UNION ALL SELECT 221064, 31276, 'creature_constitution', '1000'
    UNION ALL SELECT 221065, 31277, 'lair_cell', '529327'
    UNION ALL SELECT 221066, 31277, 'lair_slot_positions', '-10.9,-45.0,-129.8;-8.9,-44.8,-129.8;-12.9,-45.0,-130.8'
    UNION ALL SELECT 221067, 31277, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 221068, 31277, 'lair_fix_position', '1'
    UNION ALL SELECT 221069, 31277, 'lair_invisible', '1'
    UNION ALL SELECT 221070, 31277, 'lair_wave_size', '3'
    UNION ALL SELECT 221071, 31277, 'lair_passive_waves', '3'
    UNION ALL SELECT 221072, 31277, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 221073, 31277, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 221074, 31277, 'lair_sight', '16'
    UNION ALL SELECT 221075, 31277, 'creature_xp', '0'
    UNION ALL SELECT 221076, 31277, 'creature_health', '1000'
    UNION ALL SELECT 221077, 31277, 'creature_strength', '1000'
    UNION ALL SELECT 221078, 31277, 'creature_constitution', '1000'
    UNION ALL SELECT 221079, 31278, 'lair_cell', '529327'
    UNION ALL SELECT 221080, 31278, 'lair_slot_positions', '51.1,-47.2,-117.8;53.1,-46.8,-117.8'
    UNION ALL SELECT 221081, 31278, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 221082, 31278, 'lair_fix_position', '1'
    UNION ALL SELECT 221083, 31278, 'lair_invisible', '1'
    UNION ALL SELECT 221084, 31278, 'lair_wave_size', '2'
    UNION ALL SELECT 221085, 31278, 'lair_passive_waves', '3'
    UNION ALL SELECT 221086, 31278, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 221087, 31278, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 221088, 31278, 'lair_sight', '16'
    UNION ALL SELECT 221089, 31278, 'creature_xp', '0'
    UNION ALL SELECT 221090, 31278, 'creature_health', '1000'
    UNION ALL SELECT 221091, 31278, 'creature_strength', '1000'
    UNION ALL SELECT 221092, 31278, 'creature_constitution', '1000'
    UNION ALL SELECT 221093, 31279, 'lair_cell', '529327'
    UNION ALL SELECT 221094, 31279, 'lair_slot_positions', '25.1,-52.7,-145.8;25.1,-52.0,-143.8'
    UNION ALL SELECT 221095, 31279, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 221096, 31279, 'lair_fix_position', '1'
    UNION ALL SELECT 221097, 31279, 'lair_invisible', '1'
    UNION ALL SELECT 221098, 31279, 'lair_wave_size', '2'
    UNION ALL SELECT 221099, 31279, 'lair_passive_waves', '3'
    UNION ALL SELECT 221100, 31279, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 221101, 31279, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 221102, 31279, 'lair_sight', '16'
    UNION ALL SELECT 221103, 31279, 'creature_xp', '0'
    UNION ALL SELECT 221104, 31279, 'creature_health', '1000'
    UNION ALL SELECT 221105, 31279, 'creature_strength', '1000'
    UNION ALL SELECT 221106, 31279, 'creature_constitution', '1000'
    UNION ALL SELECT 221107, 31280, 'lair_cell', '529328'
    UNION ALL SELECT 221108, 31280, 'lair_slot_positions', '-34.5,-66.5,-180.3;-32.5,-66.1,-180.3'
    UNION ALL SELECT 221109, 31280, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 221110, 31280, 'lair_fix_position', '1'
    UNION ALL SELECT 221111, 31280, 'lair_invisible', '1'
    UNION ALL SELECT 221112, 31280, 'lair_wave_size', '2'
    UNION ALL SELECT 221113, 31280, 'lair_passive_waves', '3'
    UNION ALL SELECT 221114, 31280, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 221115, 31280, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 221116, 31280, 'lair_sight', '16'
    UNION ALL SELECT 221117, 31280, 'creature_xp', '0'
    UNION ALL SELECT 221118, 31280, 'creature_health', '1000'
    UNION ALL SELECT 221119, 31280, 'creature_strength', '1000'
    UNION ALL SELECT 221120, 31280, 'creature_constitution', '1000'
    UNION ALL SELECT 221121, 31281, 'lair_cell', '529329'
    UNION ALL SELECT 221122, 31281, 'lair_slot_positions', '-3.5,-65.2,-208.5;-3.5,-65.6,-210.5'
    UNION ALL SELECT 221123, 31281, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 221124, 31281, 'lair_fix_position', '1'
    UNION ALL SELECT 221125, 31281, 'lair_invisible', '1'
    UNION ALL SELECT 221126, 31281, 'lair_wave_size', '2'
    UNION ALL SELECT 221127, 31281, 'lair_passive_waves', '3'
    UNION ALL SELECT 221128, 31281, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 221129, 31281, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 221130, 31281, 'lair_sight', '16'
    UNION ALL SELECT 221131, 31281, 'creature_xp', '0'
    UNION ALL SELECT 221132, 31281, 'creature_health', '1000'
    UNION ALL SELECT 221133, 31281, 'creature_strength', '1000'
    UNION ALL SELECT 221134, 31281, 'creature_constitution', '1000'
    UNION ALL SELECT 221135, 31282, 'lair_cell', '529330'
    UNION ALL SELECT 221136, 31282, 'lair_slot_positions', '-85.0,-70.1,-119.8;-83.0,-69.8,-118.8'
    UNION ALL SELECT 221137, 31282, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 221138, 31282, 'lair_fix_position', '1'
    UNION ALL SELECT 221139, 31282, 'lair_invisible', '1'
    UNION ALL SELECT 221140, 31282, 'lair_wave_size', '2'
    UNION ALL SELECT 221141, 31282, 'lair_passive_waves', '3'
    UNION ALL SELECT 221142, 31282, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 221143, 31282, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 221144, 31282, 'lair_sight', '16'
    UNION ALL SELECT 221145, 31282, 'creature_xp', '0'
    UNION ALL SELECT 221146, 31282, 'creature_health', '1000'
    UNION ALL SELECT 221147, 31282, 'creature_strength', '1000'
    UNION ALL SELECT 221148, 31282, 'creature_constitution', '1000'
    UNION ALL SELECT 221149, 31283, 'lair_cell', '529330'
    UNION ALL SELECT 221150, 31283, 'lair_slot_positions', '-116.0,-68.8,-205.8;-114.0,-68.9,-205.8'
    UNION ALL SELECT 221151, 31283, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 221152, 31283, 'lair_fix_position', '1'
    UNION ALL SELECT 221153, 31283, 'lair_invisible', '1'
    UNION ALL SELECT 221154, 31283, 'lair_wave_size', '2'
    UNION ALL SELECT 221155, 31283, 'lair_passive_waves', '3'
    UNION ALL SELECT 221156, 31283, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 221157, 31283, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 221158, 31283, 'lair_sight', '16'
    UNION ALL SELECT 221159, 31283, 'creature_xp', '0'
    UNION ALL SELECT 221160, 31283, 'creature_health', '1000'
    UNION ALL SELECT 221161, 31283, 'creature_strength', '1000'
    UNION ALL SELECT 221162, 31283, 'creature_constitution', '1000'
    UNION ALL SELECT 221163, 31284, 'lair_cell', '529330'
    UNION ALL SELECT 221164, 31284, 'lair_slot_positions', '-43.0,-69.0,-182.8;-43.0,-68.4,-180.8'
    UNION ALL SELECT 221165, 31284, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 221166, 31284, 'lair_fix_position', '1'
    UNION ALL SELECT 221167, 31284, 'lair_invisible', '1'
    UNION ALL SELECT 221168, 31284, 'lair_wave_size', '2'
    UNION ALL SELECT 221169, 31284, 'lair_passive_waves', '3'
    UNION ALL SELECT 221170, 31284, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 221171, 31284, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 221172, 31284, 'lair_sight', '16'
    UNION ALL SELECT 221173, 31284, 'creature_xp', '0'
    UNION ALL SELECT 221174, 31284, 'creature_health', '1000'
    UNION ALL SELECT 221175, 31284, 'creature_strength', '1000'
    UNION ALL SELECT 221176, 31284, 'creature_constitution', '1000'
    UNION ALL SELECT 221177, 31285, 'lair_cell', '529330'
    UNION ALL SELECT 221178, 31285, 'lair_slot_positions', '-123.0,-68.7,-156.8;-123.0,-68.5,-158.8'
    UNION ALL SELECT 221179, 31285, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 221180, 31285, 'lair_fix_position', '1'
    UNION ALL SELECT 221181, 31285, 'lair_invisible', '1'
    UNION ALL SELECT 221182, 31285, 'lair_wave_size', '2'
    UNION ALL SELECT 221183, 31285, 'lair_passive_waves', '3'
    UNION ALL SELECT 221184, 31285, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 221185, 31285, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 221186, 31285, 'lair_sight', '16'
    UNION ALL SELECT 221187, 31285, 'creature_xp', '0'
    UNION ALL SELECT 221188, 31285, 'creature_health', '1000'
    UNION ALL SELECT 221189, 31285, 'creature_strength', '1000'
    UNION ALL SELECT 221190, 31285, 'creature_constitution', '1000'
    UNION ALL SELECT 221191, 31286, 'lair_cell', '529331'
    UNION ALL SELECT 221192, 31286, 'lair_slot_positions', '-63.5,-68.2,-105.3'
    UNION ALL SELECT 221193, 31286, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 221194, 31286, 'lair_fix_position', '1'
    UNION ALL SELECT 221195, 31286, 'lair_invisible', '1'
    UNION ALL SELECT 221196, 31286, 'lair_wave_size', '1'
    UNION ALL SELECT 221197, 31286, 'lair_passive_waves', '3'
    UNION ALL SELECT 221198, 31286, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 221199, 31286, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 221200, 31286, 'lair_sight', '16'
    UNION ALL SELECT 221201, 31286, 'creature_xp', '0'
    UNION ALL SELECT 221202, 31286, 'creature_health', '1000'
    UNION ALL SELECT 221203, 31286, 'creature_strength', '1000'
    UNION ALL SELECT 221204, 31286, 'creature_constitution', '1000'
    UNION ALL SELECT 221205, 31287, 'lair_cell', '529331'
    UNION ALL SELECT 221206, 31287, 'lair_slot_positions', '-52.5,-68.7,-109.3'
    UNION ALL SELECT 221207, 31287, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 221208, 31287, 'lair_fix_position', '1'
    UNION ALL SELECT 221209, 31287, 'lair_invisible', '1'
    UNION ALL SELECT 221210, 31287, 'lair_wave_size', '1'
    UNION ALL SELECT 221211, 31287, 'lair_passive_waves', '3'
    UNION ALL SELECT 221212, 31287, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 221213, 31287, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 221214, 31287, 'lair_sight', '16'
    UNION ALL SELECT 221215, 31287, 'creature_xp', '0'
    UNION ALL SELECT 221216, 31287, 'creature_health', '1000'
    UNION ALL SELECT 221217, 31287, 'creature_strength', '1000'
    UNION ALL SELECT 221218, 31287, 'creature_constitution', '1000'
    UNION ALL SELECT 221219, 31288, 'lair_cell', '529331'
    UNION ALL SELECT 221220, 31288, 'lair_slot_positions', '-67.5,-69.3,-94.3;-69.5,-69.5,-94.3'
    UNION ALL SELECT 221221, 31288, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 221222, 31288, 'lair_fix_position', '1'
    UNION ALL SELECT 221223, 31288, 'lair_invisible', '1'
    UNION ALL SELECT 221224, 31288, 'lair_wave_size', '2'
    UNION ALL SELECT 221225, 31288, 'lair_passive_waves', '3'
    UNION ALL SELECT 221226, 31288, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 221227, 31288, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 221228, 31288, 'lair_sight', '16'
    UNION ALL SELECT 221229, 31288, 'creature_xp', '0'
    UNION ALL SELECT 221230, 31288, 'creature_health', '1000'
    UNION ALL SELECT 221231, 31288, 'creature_strength', '1000'
    UNION ALL SELECT 221232, 31288, 'creature_constitution', '1000'
    UNION ALL SELECT 221233, 31289, 'lair_cell', '529332'
    UNION ALL SELECT 221234, 31289, 'lair_slot_positions', '-31.8,-80.3,-150.7;-31.8,-80.2,-148.7'
    UNION ALL SELECT 221235, 31289, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 221236, 31289, 'lair_fix_position', '1'
    UNION ALL SELECT 221237, 31289, 'lair_invisible', '1'
    UNION ALL SELECT 221238, 31289, 'lair_wave_size', '2'
    UNION ALL SELECT 221239, 31289, 'lair_passive_waves', '3'
    UNION ALL SELECT 221240, 31289, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 221241, 31289, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 221242, 31289, 'lair_sight', '16'
    UNION ALL SELECT 221243, 31289, 'creature_xp', '0'
    UNION ALL SELECT 221244, 31289, 'creature_health', '1000'
    UNION ALL SELECT 221245, 31289, 'creature_strength', '1000'
    UNION ALL SELECT 221246, 31289, 'creature_constitution', '1000'
    UNION ALL SELECT 221247, 31290, 'lair_cell', '529333'
    UNION ALL SELECT 221248, 31290, 'lair_slot_positions', '-77.9,-100.5,-120.0;-77.9,-100.3,-118.0'
    UNION ALL SELECT 221249, 31290, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 221250, 31290, 'lair_fix_position', '1'
    UNION ALL SELECT 221251, 31290, 'lair_invisible', '1'
    UNION ALL SELECT 221252, 31290, 'lair_wave_size', '2'
    UNION ALL SELECT 221253, 31290, 'lair_passive_waves', '3'
    UNION ALL SELECT 221254, 31290, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 221255, 31290, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 221256, 31290, 'lair_sight', '16'
    UNION ALL SELECT 221257, 31290, 'creature_xp', '0'
    UNION ALL SELECT 221258, 31290, 'creature_health', '1000'
    UNION ALL SELECT 221259, 31290, 'creature_strength', '1000'
    UNION ALL SELECT 221260, 31290, 'creature_constitution', '1000'
    UNION ALL SELECT 221261, 31291, 'lair_cell', '529375'
    UNION ALL SELECT 221262, 31291, 'lair_slot_positions', '-25.2,-30.5,-19.1;-23.2,-30.4,-19.1'
    UNION ALL SELECT 221263, 31291, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 221264, 31291, 'lair_fix_position', '1'
    UNION ALL SELECT 221265, 31291, 'lair_invisible', '1'
    UNION ALL SELECT 221266, 31291, 'lair_wave_size', '2'
    UNION ALL SELECT 221267, 31291, 'lair_passive_waves', '3'
    UNION ALL SELECT 221268, 31291, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 221269, 31291, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 221270, 31291, 'lair_sight', '16'
    UNION ALL SELECT 221271, 31291, 'creature_xp', '0'
    UNION ALL SELECT 221272, 31291, 'creature_health', '1000'
    UNION ALL SELECT 221273, 31291, 'creature_strength', '1000'
    UNION ALL SELECT 221274, 31291, 'creature_constitution', '1000'
    UNION ALL SELECT 221275, 31292, 'lair_cell', '529376'
    UNION ALL SELECT 221276, 31292, 'lair_slot_positions', '-38.6,-30.4,-45.4;-38.6,-30.0,-47.4'
    UNION ALL SELECT 221277, 31292, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 221278, 31292, 'lair_fix_position', '1'
    UNION ALL SELECT 221279, 31292, 'lair_invisible', '1'
    UNION ALL SELECT 221280, 31292, 'lair_wave_size', '2'
    UNION ALL SELECT 221281, 31292, 'lair_passive_waves', '3'
    UNION ALL SELECT 221282, 31292, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 221283, 31292, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 221284, 31292, 'lair_sight', '16'
    UNION ALL SELECT 221285, 31292, 'creature_xp', '0'
    UNION ALL SELECT 221286, 31292, 'creature_health', '1000'
    UNION ALL SELECT 221287, 31292, 'creature_strength', '1000'
    UNION ALL SELECT 221288, 31292, 'creature_constitution', '1000'
    UNION ALL SELECT 221289, 31293, 'lair_cell', '529377'
    UNION ALL SELECT 221290, 31293, 'lair_slot_positions', '-67.4,-46.1,-25.2;-69.4,-46.4,-25.2'
    UNION ALL SELECT 221291, 31293, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 221292, 31293, 'lair_fix_position', '1'
    UNION ALL SELECT 221293, 31293, 'lair_invisible', '1'
    UNION ALL SELECT 221294, 31293, 'lair_wave_size', '2'
    UNION ALL SELECT 221295, 31293, 'lair_passive_waves', '3'
    UNION ALL SELECT 221296, 31293, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 221297, 31293, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 221298, 31293, 'lair_sight', '16'
    UNION ALL SELECT 221299, 31293, 'creature_xp', '0'
    UNION ALL SELECT 221300, 31293, 'creature_health', '1000'
    UNION ALL SELECT 221301, 31293, 'creature_strength', '1000'
    UNION ALL SELECT 221302, 31293, 'creature_constitution', '1000'
    UNION ALL SELECT 221303, 31294, 'lair_cell', '529378'
    UNION ALL SELECT 221304, 31294, 'lair_slot_positions', '-77.2,-47.3,-68.9;-77.2,-47.2,-66.9'
    UNION ALL SELECT 221305, 31294, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 221306, 31294, 'lair_fix_position', '1'
    UNION ALL SELECT 221307, 31294, 'lair_invisible', '1'
    UNION ALL SELECT 221308, 31294, 'lair_wave_size', '2'
    UNION ALL SELECT 221309, 31294, 'lair_passive_waves', '3'
    UNION ALL SELECT 221310, 31294, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 221311, 31294, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 221312, 31294, 'lair_sight', '16'
    UNION ALL SELECT 221313, 31294, 'creature_xp', '0'
    UNION ALL SELECT 221314, 31294, 'creature_health', '1000'
    UNION ALL SELECT 221315, 31294, 'creature_strength', '1000'
    UNION ALL SELECT 221316, 31294, 'creature_constitution', '1000'
    UNION ALL SELECT 221317, 31295, 'lair_cell', '529378'
    UNION ALL SELECT 221318, 31295, 'lair_slot_positions', '-62.2,-30.8,-39.9;-64.2,-30.8,-39.9'
    UNION ALL SELECT 221319, 31295, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 221320, 31295, 'lair_fix_position', '1'
    UNION ALL SELECT 221321, 31295, 'lair_invisible', '1'
    UNION ALL SELECT 221322, 31295, 'lair_wave_size', '2'
    UNION ALL SELECT 221323, 31295, 'lair_passive_waves', '3'
    UNION ALL SELECT 221324, 31295, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 221325, 31295, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 221326, 31295, 'lair_sight', '16'
    UNION ALL SELECT 221327, 31295, 'creature_xp', '0'
    UNION ALL SELECT 221328, 31295, 'creature_health', '1000'
    UNION ALL SELECT 221329, 31295, 'creature_strength', '1000'
    UNION ALL SELECT 221330, 31295, 'creature_constitution', '1000'
    UNION ALL SELECT 221331, 31296, 'lair_cell', '529379'
    UNION ALL SELECT 221332, 31296, 'lair_slot_positions', '-93.6,-50.2,-55.9;-95.6,-50.9,-55.9'
    UNION ALL SELECT 221333, 31296, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 221334, 31296, 'lair_fix_position', '1'
    UNION ALL SELECT 221335, 31296, 'lair_invisible', '1'
    UNION ALL SELECT 221336, 31296, 'lair_wave_size', '2'
    UNION ALL SELECT 221337, 31296, 'lair_passive_waves', '3'
    UNION ALL SELECT 221338, 31296, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 221339, 31296, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 221340, 31296, 'lair_sight', '16'
    UNION ALL SELECT 221341, 31296, 'creature_xp', '0'
    UNION ALL SELECT 221342, 31296, 'creature_health', '1000'
    UNION ALL SELECT 221343, 31296, 'creature_strength', '1000'
    UNION ALL SELECT 221344, 31296, 'creature_constitution', '1000'
    UNION ALL SELECT 221345, 31297, 'lair_cell', '529379'
    UNION ALL SELECT 221346, 31297, 'lair_slot_positions', '-144.6,-49.8,-61.9;-144.6,-49.7,-63.9'
    UNION ALL SELECT 221347, 31297, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 221348, 31297, 'lair_fix_position', '1'
    UNION ALL SELECT 221349, 31297, 'lair_invisible', '1'
    UNION ALL SELECT 221350, 31297, 'lair_wave_size', '2'
    UNION ALL SELECT 221351, 31297, 'lair_passive_waves', '3'
    UNION ALL SELECT 221352, 31297, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 221353, 31297, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 221354, 31297, 'lair_sight', '16'
    UNION ALL SELECT 221355, 31297, 'creature_xp', '0'
    UNION ALL SELECT 221356, 31297, 'creature_health', '1000'
    UNION ALL SELECT 221357, 31297, 'creature_strength', '1000'
    UNION ALL SELECT 221358, 31297, 'creature_constitution', '1000'
    UNION ALL SELECT 221359, 31298, 'lair_cell', '529380'
    UNION ALL SELECT 221360, 31298, 'lair_slot_positions', '-72.4,-35.9,-91.9;-72.4,-35.1,-89.9'
    UNION ALL SELECT 221361, 31298, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 221362, 31298, 'lair_fix_position', '1'
    UNION ALL SELECT 221363, 31298, 'lair_invisible', '1'
    UNION ALL SELECT 221364, 31298, 'lair_wave_size', '2'
    UNION ALL SELECT 221365, 31298, 'lair_passive_waves', '3'
    UNION ALL SELECT 221366, 31298, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 221367, 31298, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 221368, 31298, 'lair_sight', '16'
    UNION ALL SELECT 221369, 31298, 'creature_xp', '0'
    UNION ALL SELECT 221370, 31298, 'creature_health', '1000'
    UNION ALL SELECT 221371, 31298, 'creature_strength', '1000'
    UNION ALL SELECT 221372, 31298, 'creature_constitution', '1000'
    UNION ALL SELECT 221373, 31299, 'lair_cell', '529381'
    UNION ALL SELECT 221374, 31299, 'lair_slot_positions', '-166.8,-50.0,-42.9;-164.8,-50.0,-41.9'
    UNION ALL SELECT 221375, 31299, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 221376, 31299, 'lair_fix_position', '1'
    UNION ALL SELECT 221377, 31299, 'lair_invisible', '1'
    UNION ALL SELECT 221378, 31299, 'lair_wave_size', '2'
    UNION ALL SELECT 221379, 31299, 'lair_passive_waves', '3'
    UNION ALL SELECT 221380, 31299, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 221381, 31299, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 221382, 31299, 'lair_sight', '16'
    UNION ALL SELECT 221383, 31299, 'creature_xp', '0'
    UNION ALL SELECT 221384, 31299, 'creature_health', '1000'
    UNION ALL SELECT 221385, 31299, 'creature_strength', '1000'
    UNION ALL SELECT 221386, 31299, 'creature_constitution', '1000'
    UNION ALL SELECT 221387, 31300, 'lair_cell', '529382'
    UNION ALL SELECT 221388, 31300, 'lair_slot_positions', '-86.0,-72.0,-105.8;-84.0,-72.2,-105.8'
    UNION ALL SELECT 221389, 31300, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 221390, 31300, 'lair_fix_position', '1'
    UNION ALL SELECT 221391, 31300, 'lair_invisible', '1'
    UNION ALL SELECT 221392, 31300, 'lair_wave_size', '2'
    UNION ALL SELECT 221393, 31300, 'lair_passive_waves', '3'
    UNION ALL SELECT 221394, 31300, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 221395, 31300, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 221396, 31300, 'lair_sight', '16'
    UNION ALL SELECT 221397, 31300, 'creature_xp', '0'
    UNION ALL SELECT 221398, 31300, 'creature_health', '1000'
    UNION ALL SELECT 221399, 31300, 'creature_strength', '1000'
    UNION ALL SELECT 221400, 31300, 'creature_constitution', '1000'
    UNION ALL SELECT 221401, 31301, 'lair_cell', '529382'
    UNION ALL SELECT 221402, 31301, 'lair_slot_positions', '-113.0,-69.7,-117.8;-111.0,-69.8,-117.8'
    UNION ALL SELECT 221403, 31301, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 221404, 31301, 'lair_fix_position', '1'
    UNION ALL SELECT 221405, 31301, 'lair_invisible', '1'
    UNION ALL SELECT 221406, 31301, 'lair_wave_size', '2'
    UNION ALL SELECT 221407, 31301, 'lair_passive_waves', '3'
    UNION ALL SELECT 221408, 31301, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 221409, 31301, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 221410, 31301, 'lair_sight', '16'
    UNION ALL SELECT 221411, 31301, 'creature_xp', '0'
    UNION ALL SELECT 221412, 31301, 'creature_health', '1000'
    UNION ALL SELECT 221413, 31301, 'creature_strength', '1000'
    UNION ALL SELECT 221414, 31301, 'creature_constitution', '1000'
    UNION ALL SELECT 221415, 31302, 'lair_cell', '529382'
    UNION ALL SELECT 221416, 31302, 'lair_slot_positions', '-71.0,-37.9,-119.8;-71.0,-38.1,-117.8'
    UNION ALL SELECT 221417, 31302, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 221418, 31302, 'lair_fix_position', '1'
    UNION ALL SELECT 221419, 31302, 'lair_invisible', '1'
    UNION ALL SELECT 221420, 31302, 'lair_wave_size', '2'
    UNION ALL SELECT 221421, 31302, 'lair_passive_waves', '3'
    UNION ALL SELECT 221422, 31302, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 221423, 31302, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 221424, 31302, 'lair_sight', '16'
    UNION ALL SELECT 221425, 31302, 'creature_xp', '0'
    UNION ALL SELECT 221426, 31302, 'creature_health', '1000'
    UNION ALL SELECT 221427, 31302, 'creature_strength', '1000'
    UNION ALL SELECT 221428, 31302, 'creature_constitution', '1000'
    UNION ALL SELECT 221429, 31303, 'lair_cell', '529383'
    UNION ALL SELECT 221430, 31303, 'lair_slot_positions', '-169.2,-49.6,-78.7;-169.2,-49.7,-80.7'
    UNION ALL SELECT 221431, 31303, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 221432, 31303, 'lair_fix_position', '1'
    UNION ALL SELECT 221433, 31303, 'lair_invisible', '1'
    UNION ALL SELECT 221434, 31303, 'lair_wave_size', '2'
    UNION ALL SELECT 221435, 31303, 'lair_passive_waves', '3'
    UNION ALL SELECT 221436, 31303, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 221437, 31303, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 221438, 31303, 'lair_sight', '16'
    UNION ALL SELECT 221439, 31303, 'creature_xp', '0'
    UNION ALL SELECT 221440, 31303, 'creature_health', '1000'
    UNION ALL SELECT 221441, 31303, 'creature_strength', '1000'
    UNION ALL SELECT 221442, 31303, 'creature_constitution', '1000'
    UNION ALL SELECT 221443, 31304, 'lair_cell', '529384'
    UNION ALL SELECT 221444, 31304, 'lair_slot_positions', '-96.4,-39.1,-87.9;-97.4,-38.8,-89.9'
    UNION ALL SELECT 221445, 31304, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 221446, 31304, 'lair_fix_position', '1'
    UNION ALL SELECT 221447, 31304, 'lair_invisible', '1'
    UNION ALL SELECT 221448, 31304, 'lair_wave_size', '2'
    UNION ALL SELECT 221449, 31304, 'lair_passive_waves', '3'
    UNION ALL SELECT 221450, 31304, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 221451, 31304, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 221452, 31304, 'lair_sight', '16'
    UNION ALL SELECT 221453, 31304, 'creature_xp', '0'
    UNION ALL SELECT 221454, 31304, 'creature_health', '1000'
    UNION ALL SELECT 221455, 31304, 'creature_strength', '1000'
    UNION ALL SELECT 221456, 31304, 'creature_constitution', '1000'
    UNION ALL SELECT 221457, 31305, 'lair_cell', '529384'
    UNION ALL SELECT 221458, 31305, 'lair_slot_positions', '-144.4,-54.1,-80.9;-145.4,-53.7,-78.9'
    UNION ALL SELECT 221459, 31305, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 221460, 31305, 'lair_fix_position', '1'
    UNION ALL SELECT 221461, 31305, 'lair_invisible', '1'
    UNION ALL SELECT 221462, 31305, 'lair_wave_size', '2'
    UNION ALL SELECT 221463, 31305, 'lair_passive_waves', '3'
    UNION ALL SELECT 221464, 31305, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 221465, 31305, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 221466, 31305, 'lair_sight', '16'
    UNION ALL SELECT 221467, 31305, 'creature_xp', '0'
    UNION ALL SELECT 221468, 31305, 'creature_health', '1000'
    UNION ALL SELECT 221469, 31305, 'creature_strength', '1000'
    UNION ALL SELECT 221470, 31305, 'creature_constitution', '1000'
    UNION ALL SELECT 221471, 31306, 'lair_cell', '529385'
    UNION ALL SELECT 221472, 31306, 'lair_slot_positions', '-142.8,-53.9,-100.6'
    UNION ALL SELECT 221473, 31306, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 221474, 31306, 'lair_fix_position', '1'
    UNION ALL SELECT 221475, 31306, 'lair_invisible', '1'
    UNION ALL SELECT 221476, 31306, 'lair_wave_size', '1'
    UNION ALL SELECT 221477, 31306, 'lair_passive_waves', '3'
    UNION ALL SELECT 221478, 31306, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 221479, 31306, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 221480, 31306, 'lair_sight', '16'
    UNION ALL SELECT 221481, 31306, 'creature_xp', '0'
    UNION ALL SELECT 221482, 31306, 'creature_health', '1000'
    UNION ALL SELECT 221483, 31306, 'creature_strength', '1000'
    UNION ALL SELECT 221484, 31306, 'creature_constitution', '1000'
    UNION ALL SELECT 221485, 31307, 'lair_cell', '529385'
    UNION ALL SELECT 221486, 31307, 'lair_slot_positions', '-144.8,-53.4,-111.6'
    UNION ALL SELECT 221487, 31307, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 221488, 31307, 'lair_fix_position', '1'
    UNION ALL SELECT 221489, 31307, 'lair_invisible', '1'
    UNION ALL SELECT 221490, 31307, 'lair_wave_size', '1'
    UNION ALL SELECT 221491, 31307, 'lair_passive_waves', '3'
    UNION ALL SELECT 221492, 31307, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 221493, 31307, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 221494, 31307, 'lair_sight', '16'
    UNION ALL SELECT 221495, 31307, 'creature_xp', '0'
    UNION ALL SELECT 221496, 31307, 'creature_health', '1000'
    UNION ALL SELECT 221497, 31307, 'creature_strength', '1000'
    UNION ALL SELECT 221498, 31307, 'creature_constitution', '1000'
    UNION ALL SELECT 221499, 31308, 'lair_cell', '529385'
    UNION ALL SELECT 221500, 31308, 'lair_slot_positions', '-135.8,-54.3,-96.6;-135.8,-54.0,-98.6'
    UNION ALL SELECT 221501, 31308, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 221502, 31308, 'lair_fix_position', '1'
    UNION ALL SELECT 221503, 31308, 'lair_invisible', '1'
    UNION ALL SELECT 221504, 31308, 'lair_wave_size', '2'
    UNION ALL SELECT 221505, 31308, 'lair_passive_waves', '3'
    UNION ALL SELECT 221506, 31308, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 221507, 31308, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 221508, 31308, 'lair_sight', '16'
    UNION ALL SELECT 221509, 31308, 'creature_xp', '0'
    UNION ALL SELECT 221510, 31308, 'creature_health', '1000'
    UNION ALL SELECT 221511, 31308, 'creature_strength', '1000'
    UNION ALL SELECT 221512, 31308, 'creature_constitution', '1000'
    UNION ALL SELECT 221513, 31309, 'lair_cell', '529387'
    UNION ALL SELECT 221514, 31309, 'lair_slot_positions', '-89.0,-56.9,-40.2;-87.0,-57.1,-40.2'
    UNION ALL SELECT 221515, 31309, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 221516, 31309, 'lair_fix_position', '1'
    UNION ALL SELECT 221517, 31309, 'lair_invisible', '1'
    UNION ALL SELECT 221518, 31309, 'lair_wave_size', '2'
    UNION ALL SELECT 221519, 31309, 'lair_passive_waves', '3'
    UNION ALL SELECT 221520, 31309, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 221521, 31309, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 221522, 31309, 'lair_sight', '16'
    UNION ALL SELECT 221523, 31309, 'creature_xp', '0'
    UNION ALL SELECT 221524, 31309, 'creature_health', '1000'
    UNION ALL SELECT 221525, 31309, 'creature_strength', '1000'
    UNION ALL SELECT 221526, 31309, 'creature_constitution', '1000'
    UNION ALL SELECT 221527, 31310, 'lair_cell', '529389'
    UNION ALL SELECT 221528, 31310, 'lair_slot_positions', '-115.1,-58.1,-27.5;-113.1,-58.2,-27.5'
    UNION ALL SELECT 221529, 31310, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 221530, 31310, 'lair_fix_position', '1'
    UNION ALL SELECT 221531, 31310, 'lair_invisible', '1'
    UNION ALL SELECT 221532, 31310, 'lair_wave_size', '2'
    UNION ALL SELECT 221533, 31310, 'lair_passive_waves', '3'
    UNION ALL SELECT 221534, 31310, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 221535, 31310, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 221536, 31310, 'lair_sight', '16'
    UNION ALL SELECT 221537, 31310, 'creature_xp', '0'
    UNION ALL SELECT 221538, 31310, 'creature_health', '1000'
    UNION ALL SELECT 221539, 31310, 'creature_strength', '1000'
    UNION ALL SELECT 221540, 31310, 'creature_constitution', '1000'
    UNION ALL SELECT 221541, 31311, 'lair_cell', '529390'
    UNION ALL SELECT 221542, 31311, 'lair_slot_positions', '-110.5,-43.8,-10.1;-110.5,-43.7,-12.1'
    UNION ALL SELECT 221543, 31311, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 221544, 31311, 'lair_fix_position', '1'
    UNION ALL SELECT 221545, 31311, 'lair_invisible', '1'
    UNION ALL SELECT 221546, 31311, 'lair_wave_size', '2'
    UNION ALL SELECT 221547, 31311, 'lair_passive_waves', '3'
    UNION ALL SELECT 221548, 31311, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 221549, 31311, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 221550, 31311, 'lair_sight', '16'
    UNION ALL SELECT 221551, 31311, 'creature_xp', '0'
    UNION ALL SELECT 221552, 31311, 'creature_health', '1000'
    UNION ALL SELECT 221553, 31311, 'creature_strength', '1000'
    UNION ALL SELECT 221554, 31311, 'creature_constitution', '1000'
    UNION ALL SELECT 221555, 31312, 'lair_cell', '529391'
    UNION ALL SELECT 221556, 31312, 'lair_slot_positions', '-137.4,-57.3,-23.9;-137.4,-57.2,-25.9'
    UNION ALL SELECT 221557, 31312, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 221558, 31312, 'lair_fix_position', '1'
    UNION ALL SELECT 221559, 31312, 'lair_invisible', '1'
    UNION ALL SELECT 221560, 31312, 'lair_wave_size', '2'
    UNION ALL SELECT 221561, 31312, 'lair_passive_waves', '3'
    UNION ALL SELECT 221562, 31312, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 221563, 31312, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 221564, 31312, 'lair_sight', '16'
    UNION ALL SELECT 221565, 31312, 'creature_xp', '0'
    UNION ALL SELECT 221566, 31312, 'creature_health', '1000'
    UNION ALL SELECT 221567, 31312, 'creature_strength', '1000'
    UNION ALL SELECT 221568, 31312, 'creature_constitution', '1000'
    UNION ALL SELECT 221569, 31313, 'lair_cell', '529392'
    UNION ALL SELECT 221570, 31313, 'lair_slot_positions', '18.9,-25.0,-30.9;18.9,-24.3,-28.9'
    UNION ALL SELECT 221571, 31313, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 221572, 31313, 'lair_fix_position', '1'
    UNION ALL SELECT 221573, 31313, 'lair_invisible', '1'
    UNION ALL SELECT 221574, 31313, 'lair_wave_size', '2'
    UNION ALL SELECT 221575, 31313, 'lair_passive_waves', '3'
    UNION ALL SELECT 221576, 31313, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 221577, 31313, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 221578, 31313, 'lair_sight', '16'
    UNION ALL SELECT 221579, 31313, 'creature_xp', '0'
    UNION ALL SELECT 221580, 31313, 'creature_health', '1000'
    UNION ALL SELECT 221581, 31313, 'creature_strength', '1000'
    UNION ALL SELECT 221582, 31313, 'creature_constitution', '1000'
    UNION ALL SELECT 221583, 31314, 'lair_cell', '529393'
    UNION ALL SELECT 221584, 31314, 'lair_slot_positions', '-0.1,-35.9,-80.5;-2.1,-35.4,-80.5'
    UNION ALL SELECT 221585, 31314, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 221586, 31314, 'lair_fix_position', '1'
    UNION ALL SELECT 221587, 31314, 'lair_invisible', '1'
    UNION ALL SELECT 221588, 31314, 'lair_wave_size', '2'
    UNION ALL SELECT 221589, 31314, 'lair_passive_waves', '3'
    UNION ALL SELECT 221590, 31314, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 221591, 31314, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 221592, 31314, 'lair_sight', '16'
    UNION ALL SELECT 221593, 31314, 'creature_xp', '0'
    UNION ALL SELECT 221594, 31314, 'creature_health', '1000'
    UNION ALL SELECT 221595, 31314, 'creature_strength', '1000'
    UNION ALL SELECT 221596, 31314, 'creature_constitution', '1000'
    UNION ALL SELECT 221597, 31315, 'lair_cell', '529394'
    UNION ALL SELECT 221598, 31315, 'lair_slot_positions', '-30.4,-36.0,-70.9;-28.4,-36.1,-70.9'
    UNION ALL SELECT 221599, 31315, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 221600, 31315, 'lair_fix_position', '1'
    UNION ALL SELECT 221601, 31315, 'lair_invisible', '1'
    UNION ALL SELECT 221602, 31315, 'lair_wave_size', '2'
    UNION ALL SELECT 221603, 31315, 'lair_passive_waves', '3'
    UNION ALL SELECT 221604, 31315, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 221605, 31315, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 221606, 31315, 'lair_sight', '16'
    UNION ALL SELECT 221607, 31315, 'creature_xp', '0'
    UNION ALL SELECT 221608, 31315, 'creature_health', '1000'
    UNION ALL SELECT 221609, 31315, 'creature_strength', '1000'
    UNION ALL SELECT 221610, 31315, 'creature_constitution', '1000'
    UNION ALL SELECT 221611, 31316, 'lair_cell', '529395'
    UNION ALL SELECT 221612, 31316, 'lair_slot_positions', '-56.1,-50.5,-103.5;-55.1,-50.1,-101.5'
    UNION ALL SELECT 221613, 31316, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 221614, 31316, 'lair_fix_position', '1'
    UNION ALL SELECT 221615, 31316, 'lair_invisible', '1'
    UNION ALL SELECT 221616, 31316, 'lair_wave_size', '2'
    UNION ALL SELECT 221617, 31316, 'lair_passive_waves', '3'
    UNION ALL SELECT 221618, 31316, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 221619, 31316, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 221620, 31316, 'lair_sight', '16'
    UNION ALL SELECT 221621, 31316, 'creature_xp', '0'
    UNION ALL SELECT 221622, 31316, 'creature_health', '1000'
    UNION ALL SELECT 221623, 31316, 'creature_strength', '1000'
    UNION ALL SELECT 221624, 31316, 'creature_constitution', '1000'
    UNION ALL SELECT 221625, 31317, 'lair_cell', '529395'
    UNION ALL SELECT 221626, 31317, 'lair_slot_positions', '-8.1,-44.0,-96.5;-7.1,-43.5,-98.5'
    UNION ALL SELECT 221627, 31317, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 221628, 31317, 'lair_fix_position', '1'
    UNION ALL SELECT 221629, 31317, 'lair_invisible', '1'
    UNION ALL SELECT 221630, 31317, 'lair_wave_size', '2'
    UNION ALL SELECT 221631, 31317, 'lair_passive_waves', '3'
    UNION ALL SELECT 221632, 31317, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 221633, 31317, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 221634, 31317, 'lair_sight', '16'
    UNION ALL SELECT 221635, 31317, 'creature_xp', '0'
    UNION ALL SELECT 221636, 31317, 'creature_health', '1000'
    UNION ALL SELECT 221637, 31317, 'creature_strength', '1000'
    UNION ALL SELECT 221638, 31317, 'creature_constitution', '1000'
    UNION ALL SELECT 221639, 31318, 'lair_cell', '529396'
    UNION ALL SELECT 221640, 31318, 'lair_slot_positions', '-121.3,-53.7,-112.9;-123.3,-53.8,-111.9'
    UNION ALL SELECT 221641, 31318, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 221642, 31318, 'lair_fix_position', '1'
    UNION ALL SELECT 221643, 31318, 'lair_invisible', '1'
    UNION ALL SELECT 221644, 31318, 'lair_wave_size', '2'
    UNION ALL SELECT 221645, 31318, 'lair_passive_waves', '3'
    UNION ALL SELECT 221646, 31318, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 221647, 31318, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 221648, 31318, 'lair_sight', '16'
    UNION ALL SELECT 221649, 31318, 'creature_xp', '0'
    UNION ALL SELECT 221650, 31318, 'creature_health', '1000'
    UNION ALL SELECT 221651, 31318, 'creature_strength', '1000'
    UNION ALL SELECT 221652, 31318, 'creature_constitution', '1000'
    UNION ALL SELECT 221653, 31319, 'lair_cell', '529397'
    UNION ALL SELECT 221654, 31319, 'lair_slot_positions', '-104.4,-67.0,-133.8;-104.4,-66.9,-135.8'
    UNION ALL SELECT 221655, 31319, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 221656, 31319, 'lair_fix_position', '1'
    UNION ALL SELECT 221657, 31319, 'lair_invisible', '1'
    UNION ALL SELECT 221658, 31319, 'lair_wave_size', '2'
    UNION ALL SELECT 221659, 31319, 'lair_passive_waves', '3'
    UNION ALL SELECT 221660, 31319, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 221661, 31319, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 221662, 31319, 'lair_sight', '16'
    UNION ALL SELECT 221663, 31319, 'creature_xp', '0'
    UNION ALL SELECT 221664, 31319, 'creature_health', '1000'
    UNION ALL SELECT 221665, 31319, 'creature_strength', '1000'
    UNION ALL SELECT 221666, 31319, 'creature_constitution', '1000'
    UNION ALL SELECT 221667, 31320, 'lair_cell', '529398'
    UNION ALL SELECT 221668, 31320, 'lair_slot_positions', '-47.8,-70.1,-120.5;-47.8,-69.9,-122.5'
    UNION ALL SELECT 221669, 31320, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 221670, 31320, 'lair_fix_position', '1'
    UNION ALL SELECT 221671, 31320, 'lair_invisible', '1'
    UNION ALL SELECT 221672, 31320, 'lair_wave_size', '2'
    UNION ALL SELECT 221673, 31320, 'lair_passive_waves', '3'
    UNION ALL SELECT 221674, 31320, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 221675, 31320, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 221676, 31320, 'lair_sight', '16'
    UNION ALL SELECT 221677, 31320, 'creature_xp', '0'
    UNION ALL SELECT 221678, 31320, 'creature_health', '1000'
    UNION ALL SELECT 221679, 31320, 'creature_strength', '1000'
    UNION ALL SELECT 221680, 31320, 'creature_constitution', '1000'
    UNION ALL SELECT 221681, 31321, 'lair_cell', '529399'
    UNION ALL SELECT 221682, 31321, 'lair_slot_positions', '-12.0,-68.3,-108.6;-13.0,-68.1,-110.6'
    UNION ALL SELECT 221683, 31321, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 221684, 31321, 'lair_fix_position', '1'
    UNION ALL SELECT 221685, 31321, 'lair_invisible', '1'
    UNION ALL SELECT 221686, 31321, 'lair_wave_size', '2'
    UNION ALL SELECT 221687, 31321, 'lair_passive_waves', '3'
    UNION ALL SELECT 221688, 31321, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 221689, 31321, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 221690, 31321, 'lair_sight', '16'
    UNION ALL SELECT 221691, 31321, 'creature_xp', '0'
    UNION ALL SELECT 221692, 31321, 'creature_health', '1000'
    UNION ALL SELECT 221693, 31321, 'creature_strength', '1000'
    UNION ALL SELECT 221694, 31321, 'creature_constitution', '1000'
    UNION ALL SELECT 221695, 31322, 'lair_cell', '529400'
    UNION ALL SELECT 221696, 31322, 'lair_slot_positions', '46.0,-67.3,-68.2;46.0,-67.3,-70.2'
    UNION ALL SELECT 221697, 31322, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 221698, 31322, 'lair_fix_position', '1'
    UNION ALL SELECT 221699, 31322, 'lair_invisible', '1'
    UNION ALL SELECT 221700, 31322, 'lair_wave_size', '2'
    UNION ALL SELECT 221701, 31322, 'lair_passive_waves', '3'
    UNION ALL SELECT 221702, 31322, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 221703, 31322, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 221704, 31322, 'lair_sight', '16'
    UNION ALL SELECT 221705, 31322, 'creature_xp', '0'
    UNION ALL SELECT 221706, 31322, 'creature_health', '1000'
    UNION ALL SELECT 221707, 31322, 'creature_strength', '1000'
    UNION ALL SELECT 221708, 31322, 'creature_constitution', '1000'
    UNION ALL SELECT 221709, 31323, 'lair_cell', '529400'
    UNION ALL SELECT 221710, 31323, 'lair_slot_positions', '31.0,-69.2,-114.2;33.0,-69.3,-114.2'
    UNION ALL SELECT 221711, 31323, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 221712, 31323, 'lair_fix_position', '1'
    UNION ALL SELECT 221713, 31323, 'lair_invisible', '1'
    UNION ALL SELECT 221714, 31323, 'lair_wave_size', '2'
    UNION ALL SELECT 221715, 31323, 'lair_passive_waves', '3'
    UNION ALL SELECT 221716, 31323, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 221717, 31323, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 221718, 31323, 'lair_sight', '16'
    UNION ALL SELECT 221719, 31323, 'creature_xp', '0'
    UNION ALL SELECT 221720, 31323, 'creature_health', '1000'
    UNION ALL SELECT 221721, 31323, 'creature_strength', '1000'
    UNION ALL SELECT 221722, 31323, 'creature_constitution', '1000'
    UNION ALL SELECT 221723, 31324, 'lair_cell', '529401'
    UNION ALL SELECT 221724, 31324, 'lair_slot_positions', '-83.2,-65.0,-198.6;-85.2,-65.0,-198.6'
    UNION ALL SELECT 221725, 31324, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 221726, 31324, 'lair_fix_position', '1'
    UNION ALL SELECT 221727, 31324, 'lair_invisible', '1'
    UNION ALL SELECT 221728, 31324, 'lair_wave_size', '2'
    UNION ALL SELECT 221729, 31324, 'lair_passive_waves', '3'
    UNION ALL SELECT 221730, 31324, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 221731, 31324, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 221732, 31324, 'lair_sight', '16'
    UNION ALL SELECT 221733, 31324, 'creature_xp', '0'
    UNION ALL SELECT 221734, 31324, 'creature_health', '1000'
    UNION ALL SELECT 221735, 31324, 'creature_strength', '1000'
    UNION ALL SELECT 221736, 31324, 'creature_constitution', '1000'
    UNION ALL SELECT 221737, 31325, 'lair_cell', '529401'
    UNION ALL SELECT 221738, 31325, 'lair_slot_positions', '-44.2,-66.6,-154.6;-42.2,-66.2,-154.6'
    UNION ALL SELECT 221739, 31325, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 221740, 31325, 'lair_fix_position', '1'
    UNION ALL SELECT 221741, 31325, 'lair_invisible', '1'
    UNION ALL SELECT 221742, 31325, 'lair_wave_size', '2'
    UNION ALL SELECT 221743, 31325, 'lair_passive_waves', '3'
    UNION ALL SELECT 221744, 31325, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 221745, 31325, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 221746, 31325, 'lair_sight', '16'
    UNION ALL SELECT 221747, 31325, 'creature_xp', '0'
    UNION ALL SELECT 221748, 31325, 'creature_health', '1000'
    UNION ALL SELECT 221749, 31325, 'creature_strength', '1000'
    UNION ALL SELECT 221750, 31325, 'creature_constitution', '1000'
    UNION ALL SELECT 221751, 31326, 'lair_cell', '529401'
    UNION ALL SELECT 221752, 31326, 'lair_slot_positions', '-85.2,-65.9,-158.6;-87.2,-66.1,-159.6'
    UNION ALL SELECT 221753, 31326, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 221754, 31326, 'lair_fix_position', '1'
    UNION ALL SELECT 221755, 31326, 'lair_invisible', '1'
    UNION ALL SELECT 221756, 31326, 'lair_wave_size', '2'
    UNION ALL SELECT 221757, 31326, 'lair_passive_waves', '3'
    UNION ALL SELECT 221758, 31326, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 221759, 31326, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 221760, 31326, 'lair_sight', '16'
    UNION ALL SELECT 221761, 31326, 'creature_xp', '0'
    UNION ALL SELECT 221762, 31326, 'creature_health', '1000'
    UNION ALL SELECT 221763, 31326, 'creature_strength', '1000'
    UNION ALL SELECT 221764, 31326, 'creature_constitution', '1000'
    UNION ALL SELECT 221765, 31327, 'lair_cell', '529402'
    UNION ALL SELECT 221766, 31327, 'lair_slot_positions', '-55.0,-66.3,-206.9;-55.0,-66.2,-208.9'
    UNION ALL SELECT 221767, 31327, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 221768, 31327, 'lair_fix_position', '1'
    UNION ALL SELECT 221769, 31327, 'lair_invisible', '1'
    UNION ALL SELECT 221770, 31327, 'lair_wave_size', '2'
    UNION ALL SELECT 221771, 31327, 'lair_passive_waves', '3'
    UNION ALL SELECT 221772, 31327, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 221773, 31327, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 221774, 31327, 'lair_sight', '16'
    UNION ALL SELECT 221775, 31327, 'creature_xp', '0'
    UNION ALL SELECT 221776, 31327, 'creature_health', '1000'
    UNION ALL SELECT 221777, 31327, 'creature_strength', '1000'
    UNION ALL SELECT 221778, 31327, 'creature_constitution', '1000'
  ) v INNER JOIN attributes a ON (a.name = v.name);

SET FOREIGN_KEY_CHECKS = @park_checks;

-- dathomir: rancor_den, spider_cave, slave_mine
-- who stands where: reconstructed
-- the old keys of these tables point to tables that nothing fills any more (docs/SPAWNS.md)
SET @park_checks = @@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS = 0;

INSERT IGNORE INTO creature_groups (id, creature_group_id, creature_id) VALUES
  (31328, 31328, 5328),
  (31329, 31329, 5328),
  (31330, 31330, 5312),
  (31331, 31331, 5304),
  (31332, 31332, 5306),
  (31333, 31333, 5305),
  (31334, 31334, 25707),
  (31335, 31334, 25706),
  (31336, 31335, 25701),
  (31337, 31336, 25708),
  (31338, 31337, 25702),
  (31339, 31337, 25701),
  (31340, 31337, 3301),
  (31341, 31338, 25711),
  (31342, 31338, 25706),
  (31343, 31339, 25710),
  (31344, 31339, 25709),
  (31345, 31340, 25703),
  (31346, 31341, 25704),
  (31347, 31341, 25701),
  (31348, 31341, 3301),
  (31349, 31342, 25713),
  (31350, 31342, 25709),
  (31351, 31343, 25712),
  (31352, 31343, 25710),
  (31353, 31344, 25705),
  (31354, 31345, 25714),
  (31355, 31346, 25703),
  (31356, 31347, 3301),
  (31357, 31348, 10601),
  (31358, 31348, 10602),
  (31359, 31349, 19560),
  (31360, 31350, 10602),
  (31361, 31350, 19560),
  (31362, 31351, 10604),
  (31363, 31351, 10602),
  (31364, 31352, 10606),
  (31365, 31352, 19560),
  (31366, 31353, 10607),
  (31367, 31353, 10604),
  (31368, 31354, 19556),
  (31369, 31355, 10607),
  (31370, 31356, 10606),
  (31371, 31357, 19560);

INSERT IGNORE INTO lair_templates (id, lair_object_string, stf_name, stf_file, stf_detail_name, stf_detail_file) VALUES
  (31328, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31329, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31330, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31331, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31332, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31333, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31334, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31335, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31336, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31337, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31338, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31339, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31340, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31341, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31342, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31343, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31344, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31345, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31346, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31347, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31348, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31349, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31350, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31351, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31352, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31353, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31354, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31355, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31356, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31357, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31358, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31359, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31360, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31361, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31362, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31363, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31364, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31365, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31366, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31367, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31368, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31369, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31370, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31371, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31372, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31373, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', '');

INSERT IGNORE INTO lairs (id, creature_spawn_region, family, faction, lair_template, creature_group, count, spawn_x, spawn_y, spawn_z, spawn_dir_Y, spawn_dir_W) VALUES
  (31328, 804, 9, 1, 31328, 31328, 1, -28.4, -43.6, -67.5, 1, 0),
  (31329, 804, 9, 1, 31329, 31329, 1, -46.4, -47.1, -8.5, 1, 0),
  (31330, 804, 9, 1, 31330, 31330, 1, -91.8, -67.4, -38.7, 1, 0),
  (31331, 804, 9, 1, 31331, 31331, 1, -74.6, -75.3, -60.4, 1, 0),
  (31332, 804, 9, 1, 31332, 31330, 1, -91.1, -46.5, -117.2, 1, 0),
  (31333, 804, 9, 1, 31333, 31331, 1, -63.3, -66.5, -134.9, 1, 0),
  (31334, 804, 9, 1, 31334, 31332, 1, -88.6, -67.0, -139.0, 1, 0),
  (31335, 804, 9, 1, 31335, 31331, 1, -143.2, -66.6, -96.3, 1, 0),
  (31336, 804, 9, 1, 31336, 31332, 1, -115.2, -66.2, -126.3, 1, 0),
  (31337, 804, 9, 1, 31337, 31333, 1, -184.5, -65.8, -101.1, 1, 0),
  (31338, 804, 9, 1, 31338, 31331, 1, -51.9, -48.5, -105.4, 1, 0),
  (31339, 804, 9, 1, 31339, 31331, 1, -75.9, -46.0, -145.4, 1, 0),
  (31340, 804, 9, 1, 31340, 31334, 1, -11.1, -35.8, -40.3, 1, 0),
  (31341, 804, 9, 1, 31341, 31335, 1, -2.2, -40.7, -75.0, 1, 0),
  (31342, 804, 9, 1, 31342, 31336, 1, 34.5, -45.4, -50.1, 1, 0),
  (31343, 804, 9, 1, 31343, 31337, 1, 35.1, -46.9, -124.8, 1, 0),
  (31344, 804, 9, 1, 31344, 31338, 1, 68.1, -57.7, -181.8, 1, 0),
  (31345, 804, 9, 1, 31345, 31335, 1, -8.9, -45.9, -148.8, 1, 0),
  (31346, 804, 9, 1, 31346, 31336, 1, 21.1, -61.7, -180.8, 1, 0),
  (31347, 804, 9, 1, 31347, 31339, 1, -0.5, -64.2, -182.3, 1, 0),
  (31348, 804, 9, 1, 31348, 31340, 1, -10.5, -65.2, -204.5, 1, 0),
  (31349, 804, 9, 1, 31349, 31341, 1, -74.0, -69.7, -199.8, 1, 0),
  (31350, 804, 9, 1, 31350, 31342, 1, -92.0, -69.3, -89.8, 1, 0),
  (31351, 804, 9, 1, 31351, 31343, 1, -124.0, -69.5, -151.8, 1, 0),
  (31352, 804, 9, 1, 31352, 31339, 1, -68.0, -97.0, -140.8, 1, 0),
  (31353, 804, 9, 1, 31353, 31344, 1, -24.5, -69.0, -104.3, 1, 0),
  (31354, 804, 9, 1, 31354, 31345, 1, -28.5, -69.8, -93.3, 1, 0),
  (31355, 804, 9, 1, 31355, 31346, 1, -13.5, -68.8, -100.3, 1, 0),
  (31356, 804, 9, 1, 31356, 31347, 1, -28.5, -70.7, -115.3, 1, 0),
  (31357, 804, 9, 1, 31357, 31340, 1, -26.8, -79.1, -137.7, 1, 0),
  (31358, 804, 9, 1, 31358, 31341, 1, -92.9, -100.9, -100.0, 1, 0),
  (31359, 804, 9, 1, 31359, 31348, 1, 45.2, -48.0, -66.5, 1, 0),
  (31360, 804, 9, 1, 31360, 31348, 1, 56.2, -50.0, -5.5, 1, 0),
  (31361, 804, 9, 1, 31361, 31349, 1, 89.4, -64.4, -27.7, 1, 0),
  (31362, 804, 9, 1, 31362, 31350, 1, 73.4, -77.3, -89.4, 1, 0),
  (31363, 804, 9, 1, 31363, 31351, 1, 67.9, -46.7, -106.2, 1, 0),
  (31364, 804, 9, 1, 31364, 31352, 1, 52.8, -76.0, -96.9, 1, 0),
  (31365, 804, 9, 1, 31365, 31353, 1, 82.3, -65.8, -140.0, 1, 0),
  (31366, 804, 9, 1, 31366, 31352, 1, 112.1, -66.7, -99.3, 1, 0),
  (31367, 804, 9, 1, 31367, 31353, 1, 154.1, -65.8, -129.3, 1, 0),
  (31368, 804, 9, 1, 31368, 31354, 1, 183.2, -66.1, -96.1, 1, 0),
  (31369, 804, 9, 1, 31369, 31355, 1, 187.2, -65.6, -107.1, 1, 0),
  (31370, 804, 9, 1, 31370, 31356, 1, 172.2, -66.2, -99.1, 1, 0),
  (31371, 804, 9, 1, 31371, 31357, 1, 194.2, -66.5, -97.1, 1, 0),
  (31372, 804, 9, 1, 31372, 31349, 1, 48.1, -48.8, -102.4, 1, 0),
  (31373, 804, 9, 1, 31373, 31352, 1, 76.2, -46.1, -137.4, 1, 0);

INSERT IGNORE INTO lair_attributes (id, lair_id, attribute_id, value, `order`)
  SELECT v.line, v.lair, a.id, v.value, 0 FROM (
    SELECT 221779 AS line, 31328 AS lair, 'lair_cell' AS name, '4335464' AS value
    UNION ALL SELECT 221780, 31328, 'lair_slot_positions', '-28.4,-43.6,-67.5'
    UNION ALL SELECT 221781, 31328, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 221782, 31328, 'lair_fix_position', '1'
    UNION ALL SELECT 221783, 31328, 'lair_invisible', '1'
    UNION ALL SELECT 221784, 31328, 'lair_wave_size', '1'
    UNION ALL SELECT 221785, 31328, 'lair_passive_waves', '3'
    UNION ALL SELECT 221786, 31328, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 221787, 31328, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 221788, 31328, 'lair_sight', '16'
    UNION ALL SELECT 221789, 31328, 'creature_xp', '0'
    UNION ALL SELECT 221790, 31328, 'creature_health', '1000'
    UNION ALL SELECT 221791, 31328, 'creature_strength', '1000'
    UNION ALL SELECT 221792, 31328, 'creature_constitution', '1000'
    UNION ALL SELECT 221793, 31329, 'lair_cell', '4335464'
    UNION ALL SELECT 221794, 31329, 'lair_slot_positions', '-46.4,-47.1,-8.5;-46.4,-47.2,-13.5'
    UNION ALL SELECT 221795, 31329, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 221796, 31329, 'lair_fix_position', '1'
    UNION ALL SELECT 221797, 31329, 'lair_invisible', '1'
    UNION ALL SELECT 221798, 31329, 'lair_wave_size', '2'
    UNION ALL SELECT 221799, 31329, 'lair_passive_waves', '3'
    UNION ALL SELECT 221800, 31329, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 221801, 31329, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 221802, 31329, 'lair_sight', '16'
    UNION ALL SELECT 221803, 31329, 'creature_xp', '0'
    UNION ALL SELECT 221804, 31329, 'creature_health', '1000'
    UNION ALL SELECT 221805, 31329, 'creature_strength', '1000'
    UNION ALL SELECT 221806, 31329, 'creature_constitution', '1000'
    UNION ALL SELECT 221807, 31330, 'lair_cell', '4335465'
    UNION ALL SELECT 221808, 31330, 'lair_slot_positions', '-91.8,-67.4,-38.7'
    UNION ALL SELECT 221809, 31330, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 221810, 31330, 'lair_fix_position', '1'
    UNION ALL SELECT 221811, 31330, 'lair_invisible', '1'
    UNION ALL SELECT 221812, 31330, 'lair_wave_size', '1'
    UNION ALL SELECT 221813, 31330, 'lair_passive_waves', '3'
    UNION ALL SELECT 221814, 31330, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 221815, 31330, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 221816, 31330, 'lair_sight', '16'
    UNION ALL SELECT 221817, 31330, 'creature_xp', '0'
    UNION ALL SELECT 221818, 31330, 'creature_health', '1000'
    UNION ALL SELECT 221819, 31330, 'creature_strength', '1000'
    UNION ALL SELECT 221820, 31330, 'creature_constitution', '1000'
    UNION ALL SELECT 221821, 31331, 'lair_cell', '4335466'
    UNION ALL SELECT 221822, 31331, 'lair_slot_positions', '-74.6,-75.3,-60.4'
    UNION ALL SELECT 221823, 31331, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 221824, 31331, 'lair_fix_position', '1'
    UNION ALL SELECT 221825, 31331, 'lair_invisible', '1'
    UNION ALL SELECT 221826, 31331, 'lair_wave_size', '1'
    UNION ALL SELECT 221827, 31331, 'lair_passive_waves', '3'
    UNION ALL SELECT 221828, 31331, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 221829, 31331, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 221830, 31331, 'lair_sight', '16'
    UNION ALL SELECT 221831, 31331, 'creature_xp', '0'
    UNION ALL SELECT 221832, 31331, 'creature_health', '1000'
    UNION ALL SELECT 221833, 31331, 'creature_strength', '1000'
    UNION ALL SELECT 221834, 31331, 'creature_constitution', '1000'
    UNION ALL SELECT 221835, 31332, 'lair_cell', '4335467'
    UNION ALL SELECT 221836, 31332, 'lair_slot_positions', '-91.1,-46.5,-117.2'
    UNION ALL SELECT 221837, 31332, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 221838, 31332, 'lair_fix_position', '1'
    UNION ALL SELECT 221839, 31332, 'lair_invisible', '1'
    UNION ALL SELECT 221840, 31332, 'lair_wave_size', '1'
    UNION ALL SELECT 221841, 31332, 'lair_passive_waves', '3'
    UNION ALL SELECT 221842, 31332, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 221843, 31332, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 221844, 31332, 'lair_sight', '16'
    UNION ALL SELECT 221845, 31332, 'creature_xp', '0'
    UNION ALL SELECT 221846, 31332, 'creature_health', '1000'
    UNION ALL SELECT 221847, 31332, 'creature_strength', '1000'
    UNION ALL SELECT 221848, 31332, 'creature_constitution', '1000'
    UNION ALL SELECT 221849, 31333, 'lair_cell', '4335468'
    UNION ALL SELECT 221850, 31333, 'lair_slot_positions', '-63.3,-66.5,-134.9'
    UNION ALL SELECT 221851, 31333, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 221852, 31333, 'lair_fix_position', '1'
    UNION ALL SELECT 221853, 31333, 'lair_invisible', '1'
    UNION ALL SELECT 221854, 31333, 'lair_wave_size', '1'
    UNION ALL SELECT 221855, 31333, 'lair_passive_waves', '3'
    UNION ALL SELECT 221856, 31333, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 221857, 31333, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 221858, 31333, 'lair_sight', '16'
    UNION ALL SELECT 221859, 31333, 'creature_xp', '0'
    UNION ALL SELECT 221860, 31333, 'creature_health', '1000'
    UNION ALL SELECT 221861, 31333, 'creature_strength', '1000'
    UNION ALL SELECT 221862, 31333, 'creature_constitution', '1000'
    UNION ALL SELECT 221863, 31334, 'lair_cell', '4335469'
    UNION ALL SELECT 221864, 31334, 'lair_slot_positions', '-88.6,-67.0,-139.0'
    UNION ALL SELECT 221865, 31334, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 221866, 31334, 'lair_fix_position', '1'
    UNION ALL SELECT 221867, 31334, 'lair_invisible', '1'
    UNION ALL SELECT 221868, 31334, 'lair_wave_size', '1'
    UNION ALL SELECT 221869, 31334, 'lair_passive_waves', '3'
    UNION ALL SELECT 221870, 31334, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 221871, 31334, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 221872, 31334, 'lair_sight', '16'
    UNION ALL SELECT 221873, 31334, 'creature_xp', '0'
    UNION ALL SELECT 221874, 31334, 'creature_health', '1000'
    UNION ALL SELECT 221875, 31334, 'creature_strength', '1000'
    UNION ALL SELECT 221876, 31334, 'creature_constitution', '1000'
    UNION ALL SELECT 221877, 31335, 'lair_cell', '4335470'
    UNION ALL SELECT 221878, 31335, 'lair_slot_positions', '-143.2,-66.6,-96.3'
    UNION ALL SELECT 221879, 31335, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 221880, 31335, 'lair_fix_position', '1'
    UNION ALL SELECT 221881, 31335, 'lair_invisible', '1'
    UNION ALL SELECT 221882, 31335, 'lair_wave_size', '1'
    UNION ALL SELECT 221883, 31335, 'lair_passive_waves', '3'
    UNION ALL SELECT 221884, 31335, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 221885, 31335, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 221886, 31335, 'lair_sight', '16'
    UNION ALL SELECT 221887, 31335, 'creature_xp', '0'
    UNION ALL SELECT 221888, 31335, 'creature_health', '1000'
    UNION ALL SELECT 221889, 31335, 'creature_strength', '1000'
    UNION ALL SELECT 221890, 31335, 'creature_constitution', '1000'
    UNION ALL SELECT 221891, 31336, 'lair_cell', '4335470'
    UNION ALL SELECT 221892, 31336, 'lair_slot_positions', '-115.2,-66.2,-126.3'
    UNION ALL SELECT 221893, 31336, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 221894, 31336, 'lair_fix_position', '1'
    UNION ALL SELECT 221895, 31336, 'lair_invisible', '1'
    UNION ALL SELECT 221896, 31336, 'lair_wave_size', '1'
    UNION ALL SELECT 221897, 31336, 'lair_passive_waves', '3'
    UNION ALL SELECT 221898, 31336, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 221899, 31336, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 221900, 31336, 'lair_sight', '16'
    UNION ALL SELECT 221901, 31336, 'creature_xp', '0'
    UNION ALL SELECT 221902, 31336, 'creature_health', '1000'
    UNION ALL SELECT 221903, 31336, 'creature_strength', '1000'
    UNION ALL SELECT 221904, 31336, 'creature_constitution', '1000'
    UNION ALL SELECT 221905, 31337, 'lair_cell', '4335471'
    UNION ALL SELECT 221906, 31337, 'lair_slot_positions', '-184.5,-65.8,-101.1'
    UNION ALL SELECT 221907, 31337, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 221908, 31337, 'lair_fix_position', '1'
    UNION ALL SELECT 221909, 31337, 'lair_invisible', '1'
    UNION ALL SELECT 221910, 31337, 'lair_wave_size', '1'
    UNION ALL SELECT 221911, 31337, 'lair_passive_waves', '3'
    UNION ALL SELECT 221912, 31337, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 221913, 31337, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 221914, 31337, 'lair_sight', '16'
    UNION ALL SELECT 221915, 31337, 'creature_xp', '0'
    UNION ALL SELECT 221916, 31337, 'creature_health', '1000'
    UNION ALL SELECT 221917, 31337, 'creature_strength', '1000'
    UNION ALL SELECT 221918, 31337, 'creature_constitution', '1000'
    UNION ALL SELECT 221919, 31338, 'lair_cell', '4335472'
    UNION ALL SELECT 221920, 31338, 'lair_slot_positions', '-51.9,-48.5,-105.4'
    UNION ALL SELECT 221921, 31338, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 221922, 31338, 'lair_fix_position', '1'
    UNION ALL SELECT 221923, 31338, 'lair_invisible', '1'
    UNION ALL SELECT 221924, 31338, 'lair_wave_size', '1'
    UNION ALL SELECT 221925, 31338, 'lair_passive_waves', '3'
    UNION ALL SELECT 221926, 31338, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 221927, 31338, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 221928, 31338, 'lair_sight', '16'
    UNION ALL SELECT 221929, 31338, 'creature_xp', '0'
    UNION ALL SELECT 221930, 31338, 'creature_health', '1000'
    UNION ALL SELECT 221931, 31338, 'creature_strength', '1000'
    UNION ALL SELECT 221932, 31338, 'creature_constitution', '1000'
    UNION ALL SELECT 221933, 31339, 'lair_cell', '4335473'
    UNION ALL SELECT 221934, 31339, 'lair_slot_positions', '-75.9,-46.0,-145.4'
    UNION ALL SELECT 221935, 31339, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 221936, 31339, 'lair_fix_position', '1'
    UNION ALL SELECT 221937, 31339, 'lair_invisible', '1'
    UNION ALL SELECT 221938, 31339, 'lair_wave_size', '1'
    UNION ALL SELECT 221939, 31339, 'lair_passive_waves', '3'
    UNION ALL SELECT 221940, 31339, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 221941, 31339, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 221942, 31339, 'lair_sight', '16'
    UNION ALL SELECT 221943, 31339, 'creature_xp', '0'
    UNION ALL SELECT 221944, 31339, 'creature_health', '1000'
    UNION ALL SELECT 221945, 31339, 'creature_strength', '1000'
    UNION ALL SELECT 221946, 31339, 'creature_constitution', '1000'
    UNION ALL SELECT 221947, 31340, 'lair_cell', '3695703'
    UNION ALL SELECT 221948, 31340, 'lair_slot_positions', '-11.1,-35.8,-40.3;-10.1,-34.7,-38.3'
    UNION ALL SELECT 221949, 31340, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 221950, 31340, 'lair_fix_position', '1'
    UNION ALL SELECT 221951, 31340, 'lair_invisible', '1'
    UNION ALL SELECT 221952, 31340, 'lair_wave_size', '2'
    UNION ALL SELECT 221953, 31340, 'lair_passive_waves', '3'
    UNION ALL SELECT 221954, 31340, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 221955, 31340, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 221956, 31340, 'lair_sight', '16'
    UNION ALL SELECT 221957, 31340, 'creature_xp', '0'
    UNION ALL SELECT 221958, 31340, 'creature_health', '1000'
    UNION ALL SELECT 221959, 31340, 'creature_strength', '1000'
    UNION ALL SELECT 221960, 31340, 'creature_constitution', '1000'
    UNION ALL SELECT 221961, 31341, 'lair_cell', '3695704'
    UNION ALL SELECT 221962, 31341, 'lair_slot_positions', '-2.2,-40.7,-75.0;-4.2,-40.3,-73.0'
    UNION ALL SELECT 221963, 31341, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 221964, 31341, 'lair_fix_position', '1'
    UNION ALL SELECT 221965, 31341, 'lair_invisible', '1'
    UNION ALL SELECT 221966, 31341, 'lair_wave_size', '2'
    UNION ALL SELECT 221967, 31341, 'lair_passive_waves', '3'
    UNION ALL SELECT 221968, 31341, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 221969, 31341, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 221970, 31341, 'lair_sight', '16'
    UNION ALL SELECT 221971, 31341, 'creature_xp', '0'
    UNION ALL SELECT 221972, 31341, 'creature_health', '1000'
    UNION ALL SELECT 221973, 31341, 'creature_strength', '1000'
    UNION ALL SELECT 221974, 31341, 'creature_constitution', '1000'
    UNION ALL SELECT 221975, 31342, 'lair_cell', '3695705'
    UNION ALL SELECT 221976, 31342, 'lair_slot_positions', '34.5,-45.4,-50.1;32.5,-45.2,-50.1'
    UNION ALL SELECT 221977, 31342, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 221978, 31342, 'lair_fix_position', '1'
    UNION ALL SELECT 221979, 31342, 'lair_invisible', '1'
    UNION ALL SELECT 221980, 31342, 'lair_wave_size', '2'
    UNION ALL SELECT 221981, 31342, 'lair_passive_waves', '3'
    UNION ALL SELECT 221982, 31342, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 221983, 31342, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 221984, 31342, 'lair_sight', '16'
    UNION ALL SELECT 221985, 31342, 'creature_xp', '0'
    UNION ALL SELECT 221986, 31342, 'creature_health', '1000'
    UNION ALL SELECT 221987, 31342, 'creature_strength', '1000'
    UNION ALL SELECT 221988, 31342, 'creature_constitution', '1000'
    UNION ALL SELECT 221989, 31343, 'lair_cell', '3695706'
    UNION ALL SELECT 221990, 31343, 'lair_slot_positions', '35.1,-46.9,-124.8;37.1,-47.2,-126.8;37.1,-46.9,-122.8'
    UNION ALL SELECT 221991, 31343, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 221992, 31343, 'lair_fix_position', '1'
    UNION ALL SELECT 221993, 31343, 'lair_invisible', '1'
    UNION ALL SELECT 221994, 31343, 'lair_wave_size', '3'
    UNION ALL SELECT 221995, 31343, 'lair_passive_waves', '3'
    UNION ALL SELECT 221996, 31343, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 221997, 31343, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 221998, 31343, 'lair_sight', '16'
    UNION ALL SELECT 221999, 31343, 'creature_xp', '0'
    UNION ALL SELECT 222000, 31343, 'creature_health', '1000'
    UNION ALL SELECT 222001, 31343, 'creature_strength', '1000'
    UNION ALL SELECT 222002, 31343, 'creature_constitution', '1000'
    UNION ALL SELECT 222003, 31344, 'lair_cell', '3695706'
    UNION ALL SELECT 222004, 31344, 'lair_slot_positions', '68.1,-57.7,-181.8;70.1,-57.9,-181.8'
    UNION ALL SELECT 222005, 31344, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 222006, 31344, 'lair_fix_position', '1'
    UNION ALL SELECT 222007, 31344, 'lair_invisible', '1'
    UNION ALL SELECT 222008, 31344, 'lair_wave_size', '2'
    UNION ALL SELECT 222009, 31344, 'lair_passive_waves', '3'
    UNION ALL SELECT 222010, 31344, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 222011, 31344, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 222012, 31344, 'lair_sight', '16'
    UNION ALL SELECT 222013, 31344, 'creature_xp', '0'
    UNION ALL SELECT 222014, 31344, 'creature_health', '1000'
    UNION ALL SELECT 222015, 31344, 'creature_strength', '1000'
    UNION ALL SELECT 222016, 31344, 'creature_constitution', '1000'
    UNION ALL SELECT 222017, 31345, 'lair_cell', '3695706'
    UNION ALL SELECT 222018, 31345, 'lair_slot_positions', '-8.9,-45.9,-148.8;-10.9,-46.1,-150.8'
    UNION ALL SELECT 222019, 31345, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 222020, 31345, 'lair_fix_position', '1'
    UNION ALL SELECT 222021, 31345, 'lair_invisible', '1'
    UNION ALL SELECT 222022, 31345, 'lair_wave_size', '2'
    UNION ALL SELECT 222023, 31345, 'lair_passive_waves', '3'
    UNION ALL SELECT 222024, 31345, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 222025, 31345, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 222026, 31345, 'lair_sight', '16'
    UNION ALL SELECT 222027, 31345, 'creature_xp', '0'
    UNION ALL SELECT 222028, 31345, 'creature_health', '1000'
    UNION ALL SELECT 222029, 31345, 'creature_strength', '1000'
    UNION ALL SELECT 222030, 31345, 'creature_constitution', '1000'
    UNION ALL SELECT 222031, 31346, 'lair_cell', '3695706'
    UNION ALL SELECT 222032, 31346, 'lair_slot_positions', '21.1,-61.7,-180.8;23.1,-61.2,-180.8'
    UNION ALL SELECT 222033, 31346, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 222034, 31346, 'lair_fix_position', '1'
    UNION ALL SELECT 222035, 31346, 'lair_invisible', '1'
    UNION ALL SELECT 222036, 31346, 'lair_wave_size', '2'
    UNION ALL SELECT 222037, 31346, 'lair_passive_waves', '3'
    UNION ALL SELECT 222038, 31346, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 222039, 31346, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 222040, 31346, 'lair_sight', '16'
    UNION ALL SELECT 222041, 31346, 'creature_xp', '0'
    UNION ALL SELECT 222042, 31346, 'creature_health', '1000'
    UNION ALL SELECT 222043, 31346, 'creature_strength', '1000'
    UNION ALL SELECT 222044, 31346, 'creature_constitution', '1000'
    UNION ALL SELECT 222045, 31347, 'lair_cell', '3695707'
    UNION ALL SELECT 222046, 31347, 'lair_slot_positions', '-0.5,-64.2,-182.3;1.5,-64.4,-183.3'
    UNION ALL SELECT 222047, 31347, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 222048, 31347, 'lair_fix_position', '1'
    UNION ALL SELECT 222049, 31347, 'lair_invisible', '1'
    UNION ALL SELECT 222050, 31347, 'lair_wave_size', '2'
    UNION ALL SELECT 222051, 31347, 'lair_passive_waves', '3'
    UNION ALL SELECT 222052, 31347, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 222053, 31347, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 222054, 31347, 'lair_sight', '16'
    UNION ALL SELECT 222055, 31347, 'creature_xp', '0'
    UNION ALL SELECT 222056, 31347, 'creature_health', '1000'
    UNION ALL SELECT 222057, 31347, 'creature_strength', '1000'
    UNION ALL SELECT 222058, 31347, 'creature_constitution', '1000'
    UNION ALL SELECT 222059, 31348, 'lair_cell', '3695708'
    UNION ALL SELECT 222060, 31348, 'lair_slot_positions', '-10.5,-65.2,-204.5;-12.5,-65.4,-206.5'
    UNION ALL SELECT 222061, 31348, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 222062, 31348, 'lair_fix_position', '1'
    UNION ALL SELECT 222063, 31348, 'lair_invisible', '1'
    UNION ALL SELECT 222064, 31348, 'lair_wave_size', '2'
    UNION ALL SELECT 222065, 31348, 'lair_passive_waves', '3'
    UNION ALL SELECT 222066, 31348, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 222067, 31348, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 222068, 31348, 'lair_sight', '16'
    UNION ALL SELECT 222069, 31348, 'creature_xp', '0'
    UNION ALL SELECT 222070, 31348, 'creature_health', '1000'
    UNION ALL SELECT 222071, 31348, 'creature_strength', '1000'
    UNION ALL SELECT 222072, 31348, 'creature_constitution', '1000'
    UNION ALL SELECT 222073, 31349, 'lair_cell', '3695709'
    UNION ALL SELECT 222074, 31349, 'lair_slot_positions', '-74.0,-69.7,-199.8;-72.0,-69.6,-197.8;-71.0,-70.0,-200.8'
    UNION ALL SELECT 222075, 31349, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 222076, 31349, 'lair_fix_position', '1'
    UNION ALL SELECT 222077, 31349, 'lair_invisible', '1'
    UNION ALL SELECT 222078, 31349, 'lair_wave_size', '3'
    UNION ALL SELECT 222079, 31349, 'lair_passive_waves', '3'
    UNION ALL SELECT 222080, 31349, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 222081, 31349, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 222082, 31349, 'lair_sight', '16'
    UNION ALL SELECT 222083, 31349, 'creature_xp', '0'
    UNION ALL SELECT 222084, 31349, 'creature_health', '1000'
    UNION ALL SELECT 222085, 31349, 'creature_strength', '1000'
    UNION ALL SELECT 222086, 31349, 'creature_constitution', '1000'
    UNION ALL SELECT 222087, 31350, 'lair_cell', '3695709'
    UNION ALL SELECT 222088, 31350, 'lair_slot_positions', '-92.0,-69.3,-89.8;-90.0,-69.7,-90.8'
    UNION ALL SELECT 222089, 31350, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 222090, 31350, 'lair_fix_position', '1'
    UNION ALL SELECT 222091, 31350, 'lair_invisible', '1'
    UNION ALL SELECT 222092, 31350, 'lair_wave_size', '2'
    UNION ALL SELECT 222093, 31350, 'lair_passive_waves', '3'
    UNION ALL SELECT 222094, 31350, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 222095, 31350, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 222096, 31350, 'lair_sight', '16'
    UNION ALL SELECT 222097, 31350, 'creature_xp', '0'
    UNION ALL SELECT 222098, 31350, 'creature_health', '1000'
    UNION ALL SELECT 222099, 31350, 'creature_strength', '1000'
    UNION ALL SELECT 222100, 31350, 'creature_constitution', '1000'
    UNION ALL SELECT 222101, 31351, 'lair_cell', '3695709'
    UNION ALL SELECT 222102, 31351, 'lair_slot_positions', '-124.0,-69.5,-151.8;-124.0,-69.1,-153.8'
    UNION ALL SELECT 222103, 31351, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 222104, 31351, 'lair_fix_position', '1'
    UNION ALL SELECT 222105, 31351, 'lair_invisible', '1'
    UNION ALL SELECT 222106, 31351, 'lair_wave_size', '2'
    UNION ALL SELECT 222107, 31351, 'lair_passive_waves', '3'
    UNION ALL SELECT 222108, 31351, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 222109, 31351, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 222110, 31351, 'lair_sight', '16'
    UNION ALL SELECT 222111, 31351, 'creature_xp', '0'
    UNION ALL SELECT 222112, 31351, 'creature_health', '1000'
    UNION ALL SELECT 222113, 31351, 'creature_strength', '1000'
    UNION ALL SELECT 222114, 31351, 'creature_constitution', '1000'
    UNION ALL SELECT 222115, 31352, 'lair_cell', '3695709'
    UNION ALL SELECT 222116, 31352, 'lair_slot_positions', '-68.0,-97.0,-140.8;-68.0,-96.8,-142.8'
    UNION ALL SELECT 222117, 31352, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 222118, 31352, 'lair_fix_position', '1'
    UNION ALL SELECT 222119, 31352, 'lair_invisible', '1'
    UNION ALL SELECT 222120, 31352, 'lair_wave_size', '2'
    UNION ALL SELECT 222121, 31352, 'lair_passive_waves', '3'
    UNION ALL SELECT 222122, 31352, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 222123, 31352, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 222124, 31352, 'lair_sight', '16'
    UNION ALL SELECT 222125, 31352, 'creature_xp', '0'
    UNION ALL SELECT 222126, 31352, 'creature_health', '1000'
    UNION ALL SELECT 222127, 31352, 'creature_strength', '1000'
    UNION ALL SELECT 222128, 31352, 'creature_constitution', '1000'
    UNION ALL SELECT 222129, 31353, 'lair_cell', '3695710'
    UNION ALL SELECT 222130, 31353, 'lair_slot_positions', '-24.5,-69.0,-104.3'
    UNION ALL SELECT 222131, 31353, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 222132, 31353, 'lair_fix_position', '1'
    UNION ALL SELECT 222133, 31353, 'lair_invisible', '1'
    UNION ALL SELECT 222134, 31353, 'lair_wave_size', '1'
    UNION ALL SELECT 222135, 31353, 'lair_passive_waves', '3'
    UNION ALL SELECT 222136, 31353, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 222137, 31353, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 222138, 31353, 'lair_sight', '16'
    UNION ALL SELECT 222139, 31353, 'creature_xp', '0'
    UNION ALL SELECT 222140, 31353, 'creature_health', '1000'
    UNION ALL SELECT 222141, 31353, 'creature_strength', '1000'
    UNION ALL SELECT 222142, 31353, 'creature_constitution', '1000'
    UNION ALL SELECT 222143, 31354, 'lair_cell', '3695710'
    UNION ALL SELECT 222144, 31354, 'lair_slot_positions', '-28.5,-69.8,-93.3'
    UNION ALL SELECT 222145, 31354, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 222146, 31354, 'lair_fix_position', '1'
    UNION ALL SELECT 222147, 31354, 'lair_invisible', '1'
    UNION ALL SELECT 222148, 31354, 'lair_wave_size', '1'
    UNION ALL SELECT 222149, 31354, 'lair_passive_waves', '3'
    UNION ALL SELECT 222150, 31354, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 222151, 31354, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 222152, 31354, 'lair_sight', '16'
    UNION ALL SELECT 222153, 31354, 'creature_xp', '0'
    UNION ALL SELECT 222154, 31354, 'creature_health', '1000'
    UNION ALL SELECT 222155, 31354, 'creature_strength', '1000'
    UNION ALL SELECT 222156, 31354, 'creature_constitution', '1000'
    UNION ALL SELECT 222157, 31355, 'lair_cell', '3695710'
    UNION ALL SELECT 222158, 31355, 'lair_slot_positions', '-13.5,-68.8,-100.3'
    UNION ALL SELECT 222159, 31355, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 222160, 31355, 'lair_fix_position', '1'
    UNION ALL SELECT 222161, 31355, 'lair_invisible', '1'
    UNION ALL SELECT 222162, 31355, 'lair_wave_size', '1'
    UNION ALL SELECT 222163, 31355, 'lair_passive_waves', '3'
    UNION ALL SELECT 222164, 31355, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 222165, 31355, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 222166, 31355, 'lair_sight', '16'
    UNION ALL SELECT 222167, 31355, 'creature_xp', '0'
    UNION ALL SELECT 222168, 31355, 'creature_health', '1000'
    UNION ALL SELECT 222169, 31355, 'creature_strength', '1000'
    UNION ALL SELECT 222170, 31355, 'creature_constitution', '1000'
    UNION ALL SELECT 222171, 31356, 'lair_cell', '3695710'
    UNION ALL SELECT 222172, 31356, 'lair_slot_positions', '-28.5,-70.7,-115.3;-26.5,-71.5,-117.3'
    UNION ALL SELECT 222173, 31356, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 222174, 31356, 'lair_fix_position', '1'
    UNION ALL SELECT 222175, 31356, 'lair_invisible', '1'
    UNION ALL SELECT 222176, 31356, 'lair_wave_size', '2'
    UNION ALL SELECT 222177, 31356, 'lair_passive_waves', '3'
    UNION ALL SELECT 222178, 31356, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 222179, 31356, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 222180, 31356, 'lair_sight', '16'
    UNION ALL SELECT 222181, 31356, 'creature_xp', '0'
    UNION ALL SELECT 222182, 31356, 'creature_health', '1000'
    UNION ALL SELECT 222183, 31356, 'creature_strength', '1000'
    UNION ALL SELECT 222184, 31356, 'creature_constitution', '1000'
    UNION ALL SELECT 222185, 31357, 'lair_cell', '3695711'
    UNION ALL SELECT 222186, 31357, 'lair_slot_positions', '-26.8,-79.1,-137.7;-26.8,-79.5,-140.7'
    UNION ALL SELECT 222187, 31357, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 222188, 31357, 'lair_fix_position', '1'
    UNION ALL SELECT 222189, 31357, 'lair_invisible', '1'
    UNION ALL SELECT 222190, 31357, 'lair_wave_size', '2'
    UNION ALL SELECT 222191, 31357, 'lair_passive_waves', '3'
    UNION ALL SELECT 222192, 31357, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 222193, 31357, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 222194, 31357, 'lair_sight', '16'
    UNION ALL SELECT 222195, 31357, 'creature_xp', '0'
    UNION ALL SELECT 222196, 31357, 'creature_health', '1000'
    UNION ALL SELECT 222197, 31357, 'creature_strength', '1000'
    UNION ALL SELECT 222198, 31357, 'creature_constitution', '1000'
    UNION ALL SELECT 222199, 31358, 'lair_cell', '3695712'
    UNION ALL SELECT 222200, 31358, 'lair_slot_positions', '-92.9,-100.9,-100.0;-90.9,-101.0,-102.0;-95.9,-100.7,-100.0'
    UNION ALL SELECT 222201, 31358, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 222202, 31358, 'lair_fix_position', '1'
    UNION ALL SELECT 222203, 31358, 'lair_invisible', '1'
    UNION ALL SELECT 222204, 31358, 'lair_wave_size', '3'
    UNION ALL SELECT 222205, 31358, 'lair_passive_waves', '3'
    UNION ALL SELECT 222206, 31358, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 222207, 31358, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 222208, 31358, 'lair_sight', '16'
    UNION ALL SELECT 222209, 31358, 'creature_xp', '0'
    UNION ALL SELECT 222210, 31358, 'creature_health', '1000'
    UNION ALL SELECT 222211, 31358, 'creature_strength', '1000'
    UNION ALL SELECT 222212, 31358, 'creature_constitution', '1000'
    UNION ALL SELECT 222213, 31359, 'lair_cell', '8575576'
    UNION ALL SELECT 222214, 31359, 'lair_slot_positions', '45.2,-48.0,-66.5;47.2,-48.2,-66.5'
    UNION ALL SELECT 222215, 31359, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 222216, 31359, 'lair_fix_position', '1'
    UNION ALL SELECT 222217, 31359, 'lair_invisible', '1'
    UNION ALL SELECT 222218, 31359, 'lair_wave_size', '2'
    UNION ALL SELECT 222219, 31359, 'lair_passive_waves', '3'
    UNION ALL SELECT 222220, 31359, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 222221, 31359, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 222222, 31359, 'lair_sight', '16'
    UNION ALL SELECT 222223, 31359, 'creature_xp', '0'
    UNION ALL SELECT 222224, 31359, 'creature_health', '1000'
    UNION ALL SELECT 222225, 31359, 'creature_strength', '1000'
    UNION ALL SELECT 222226, 31359, 'creature_constitution', '1000'
    UNION ALL SELECT 222227, 31360, 'lair_cell', '8575576'
    UNION ALL SELECT 222228, 31360, 'lair_slot_positions', '56.2,-50.0,-5.5;54.2,-49.0,-4.5'
    UNION ALL SELECT 222229, 31360, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 222230, 31360, 'lair_fix_position', '1'
    UNION ALL SELECT 222231, 31360, 'lair_invisible', '1'
    UNION ALL SELECT 222232, 31360, 'lair_wave_size', '2'
    UNION ALL SELECT 222233, 31360, 'lair_passive_waves', '3'
    UNION ALL SELECT 222234, 31360, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 222235, 31360, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 222236, 31360, 'lair_sight', '16'
    UNION ALL SELECT 222237, 31360, 'creature_xp', '0'
    UNION ALL SELECT 222238, 31360, 'creature_health', '1000'
    UNION ALL SELECT 222239, 31360, 'creature_strength', '1000'
    UNION ALL SELECT 222240, 31360, 'creature_constitution', '1000'
    UNION ALL SELECT 222241, 31361, 'lair_cell', '8575577'
    UNION ALL SELECT 222242, 31361, 'lair_slot_positions', '89.4,-64.4,-27.7;87.4,-64.7,-27.7;88.4,-65.0,-29.7'
    UNION ALL SELECT 222243, 31361, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 222244, 31361, 'lair_fix_position', '1'
    UNION ALL SELECT 222245, 31361, 'lair_invisible', '1'
    UNION ALL SELECT 222246, 31361, 'lair_wave_size', '3'
    UNION ALL SELECT 222247, 31361, 'lair_passive_waves', '3'
    UNION ALL SELECT 222248, 31361, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 222249, 31361, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 222250, 31361, 'lair_sight', '16'
    UNION ALL SELECT 222251, 31361, 'creature_xp', '0'
    UNION ALL SELECT 222252, 31361, 'creature_health', '1000'
    UNION ALL SELECT 222253, 31361, 'creature_strength', '1000'
    UNION ALL SELECT 222254, 31361, 'creature_constitution', '1000'
    UNION ALL SELECT 222255, 31362, 'lair_cell', '8575578'
    UNION ALL SELECT 222256, 31362, 'lair_slot_positions', '73.4,-77.3,-89.4;73.4,-76.9,-87.4;75.4,-77.0,-88.4'
    UNION ALL SELECT 222257, 31362, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 222258, 31362, 'lair_fix_position', '1'
    UNION ALL SELECT 222259, 31362, 'lair_invisible', '1'
    UNION ALL SELECT 222260, 31362, 'lair_wave_size', '3'
    UNION ALL SELECT 222261, 31362, 'lair_passive_waves', '3'
    UNION ALL SELECT 222262, 31362, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 222263, 31362, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 222264, 31362, 'lair_sight', '16'
    UNION ALL SELECT 222265, 31362, 'creature_xp', '0'
    UNION ALL SELECT 222266, 31362, 'creature_health', '1000'
    UNION ALL SELECT 222267, 31362, 'creature_strength', '1000'
    UNION ALL SELECT 222268, 31362, 'creature_constitution', '1000'
    UNION ALL SELECT 222269, 31363, 'lair_cell', '8575579'
    UNION ALL SELECT 222270, 31363, 'lair_slot_positions', '67.9,-46.7,-106.2;69.9,-46.5,-106.2'
    UNION ALL SELECT 222271, 31363, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 222272, 31363, 'lair_fix_position', '1'
    UNION ALL SELECT 222273, 31363, 'lair_invisible', '1'
    UNION ALL SELECT 222274, 31363, 'lair_wave_size', '2'
    UNION ALL SELECT 222275, 31363, 'lair_passive_waves', '3'
    UNION ALL SELECT 222276, 31363, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 222277, 31363, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 222278, 31363, 'lair_sight', '16'
    UNION ALL SELECT 222279, 31363, 'creature_xp', '0'
    UNION ALL SELECT 222280, 31363, 'creature_health', '1000'
    UNION ALL SELECT 222281, 31363, 'creature_strength', '1000'
    UNION ALL SELECT 222282, 31363, 'creature_constitution', '1000'
    UNION ALL SELECT 222283, 31364, 'lair_cell', '8575580'
    UNION ALL SELECT 222284, 31364, 'lair_slot_positions', '52.8,-76.0,-96.9;50.8,-76.1,-96.9;52.8,-75.6,-98.9;52.8,-76.5,-94.9'
    UNION ALL SELECT 222285, 31364, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 222286, 31364, 'lair_fix_position', '1'
    UNION ALL SELECT 222287, 31364, 'lair_invisible', '1'
    UNION ALL SELECT 222288, 31364, 'lair_wave_size', '4'
    UNION ALL SELECT 222289, 31364, 'lair_passive_waves', '3'
    UNION ALL SELECT 222290, 31364, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 222291, 31364, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 222292, 31364, 'lair_sight', '16'
    UNION ALL SELECT 222293, 31364, 'creature_xp', '0'
    UNION ALL SELECT 222294, 31364, 'creature_health', '1000'
    UNION ALL SELECT 222295, 31364, 'creature_strength', '1000'
    UNION ALL SELECT 222296, 31364, 'creature_constitution', '1000'
    UNION ALL SELECT 222297, 31365, 'lair_cell', '8575581'
    UNION ALL SELECT 222298, 31365, 'lair_slot_positions', '82.3,-65.8,-140.0;82.3,-65.7,-142.0'
    UNION ALL SELECT 222299, 31365, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 222300, 31365, 'lair_fix_position', '1'
    UNION ALL SELECT 222301, 31365, 'lair_invisible', '1'
    UNION ALL SELECT 222302, 31365, 'lair_wave_size', '2'
    UNION ALL SELECT 222303, 31365, 'lair_passive_waves', '3'
    UNION ALL SELECT 222304, 31365, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 222305, 31365, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 222306, 31365, 'lair_sight', '16'
    UNION ALL SELECT 222307, 31365, 'creature_xp', '0'
    UNION ALL SELECT 222308, 31365, 'creature_health', '1000'
    UNION ALL SELECT 222309, 31365, 'creature_strength', '1000'
    UNION ALL SELECT 222310, 31365, 'creature_constitution', '1000'
    UNION ALL SELECT 222311, 31366, 'lair_cell', '8575582'
    UNION ALL SELECT 222312, 31366, 'lair_slot_positions', '112.1,-66.7,-99.3;112.1,-66.6,-97.3;114.1,-66.7,-99.3;112.1,-66.8,-101.3'
    UNION ALL SELECT 222313, 31366, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 222314, 31366, 'lair_fix_position', '1'
    UNION ALL SELECT 222315, 31366, 'lair_invisible', '1'
    UNION ALL SELECT 222316, 31366, 'lair_wave_size', '4'
    UNION ALL SELECT 222317, 31366, 'lair_passive_waves', '3'
    UNION ALL SELECT 222318, 31366, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 222319, 31366, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 222320, 31366, 'lair_sight', '16'
    UNION ALL SELECT 222321, 31366, 'creature_xp', '0'
    UNION ALL SELECT 222322, 31366, 'creature_health', '1000'
    UNION ALL SELECT 222323, 31366, 'creature_strength', '1000'
    UNION ALL SELECT 222324, 31366, 'creature_constitution', '1000'
    UNION ALL SELECT 222325, 31367, 'lair_cell', '8575582'
    UNION ALL SELECT 222326, 31367, 'lair_slot_positions', '154.1,-65.8,-129.3;152.1,-66.1,-129.3'
    UNION ALL SELECT 222327, 31367, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 222328, 31367, 'lair_fix_position', '1'
    UNION ALL SELECT 222329, 31367, 'lair_invisible', '1'
    UNION ALL SELECT 222330, 31367, 'lair_wave_size', '2'
    UNION ALL SELECT 222331, 31367, 'lair_passive_waves', '3'
    UNION ALL SELECT 222332, 31367, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 222333, 31367, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 222334, 31367, 'lair_sight', '16'
    UNION ALL SELECT 222335, 31367, 'creature_xp', '0'
    UNION ALL SELECT 222336, 31367, 'creature_health', '1000'
    UNION ALL SELECT 222337, 31367, 'creature_strength', '1000'
    UNION ALL SELECT 222338, 31367, 'creature_constitution', '1000'
    UNION ALL SELECT 222339, 31368, 'lair_cell', '8575583'
    UNION ALL SELECT 222340, 31368, 'lair_slot_positions', '183.2,-66.1,-96.1'
    UNION ALL SELECT 222341, 31368, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 222342, 31368, 'lair_fix_position', '1'
    UNION ALL SELECT 222343, 31368, 'lair_invisible', '1'
    UNION ALL SELECT 222344, 31368, 'lair_wave_size', '1'
    UNION ALL SELECT 222345, 31368, 'lair_passive_waves', '3'
    UNION ALL SELECT 222346, 31368, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 222347, 31368, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 222348, 31368, 'lair_sight', '16'
    UNION ALL SELECT 222349, 31368, 'creature_xp', '0'
    UNION ALL SELECT 222350, 31368, 'creature_health', '1000'
    UNION ALL SELECT 222351, 31368, 'creature_strength', '1000'
    UNION ALL SELECT 222352, 31368, 'creature_constitution', '1000'
    UNION ALL SELECT 222353, 31369, 'lair_cell', '8575583'
    UNION ALL SELECT 222354, 31369, 'lair_slot_positions', '187.2,-65.6,-107.1'
    UNION ALL SELECT 222355, 31369, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 222356, 31369, 'lair_fix_position', '1'
    UNION ALL SELECT 222357, 31369, 'lair_invisible', '1'
    UNION ALL SELECT 222358, 31369, 'lair_wave_size', '1'
    UNION ALL SELECT 222359, 31369, 'lair_passive_waves', '3'
    UNION ALL SELECT 222360, 31369, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 222361, 31369, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 222362, 31369, 'lair_sight', '16'
    UNION ALL SELECT 222363, 31369, 'creature_xp', '0'
    UNION ALL SELECT 222364, 31369, 'creature_health', '1000'
    UNION ALL SELECT 222365, 31369, 'creature_strength', '1000'
    UNION ALL SELECT 222366, 31369, 'creature_constitution', '1000'
    UNION ALL SELECT 222367, 31370, 'lair_cell', '8575583'
    UNION ALL SELECT 222368, 31370, 'lair_slot_positions', '172.2,-66.2,-99.1'
    UNION ALL SELECT 222369, 31370, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 222370, 31370, 'lair_fix_position', '1'
    UNION ALL SELECT 222371, 31370, 'lair_invisible', '1'
    UNION ALL SELECT 222372, 31370, 'lair_wave_size', '1'
    UNION ALL SELECT 222373, 31370, 'lair_passive_waves', '3'
    UNION ALL SELECT 222374, 31370, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 222375, 31370, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 222376, 31370, 'lair_sight', '16'
    UNION ALL SELECT 222377, 31370, 'creature_xp', '0'
    UNION ALL SELECT 222378, 31370, 'creature_health', '1000'
    UNION ALL SELECT 222379, 31370, 'creature_strength', '1000'
    UNION ALL SELECT 222380, 31370, 'creature_constitution', '1000'
    UNION ALL SELECT 222381, 31371, 'lair_cell', '8575583'
    UNION ALL SELECT 222382, 31371, 'lair_slot_positions', '194.2,-66.5,-97.1;192.2,-66.5,-97.1'
    UNION ALL SELECT 222383, 31371, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 222384, 31371, 'lair_fix_position', '1'
    UNION ALL SELECT 222385, 31371, 'lair_invisible', '1'
    UNION ALL SELECT 222386, 31371, 'lair_wave_size', '2'
    UNION ALL SELECT 222387, 31371, 'lair_passive_waves', '3'
    UNION ALL SELECT 222388, 31371, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 222389, 31371, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 222390, 31371, 'lair_sight', '16'
    UNION ALL SELECT 222391, 31371, 'creature_xp', '0'
    UNION ALL SELECT 222392, 31371, 'creature_health', '1000'
    UNION ALL SELECT 222393, 31371, 'creature_strength', '1000'
    UNION ALL SELECT 222394, 31371, 'creature_constitution', '1000'
    UNION ALL SELECT 222395, 31372, 'lair_cell', '8575584'
    UNION ALL SELECT 222396, 31372, 'lair_slot_positions', '48.1,-48.8,-102.4;48.1,-48.6,-104.4;50.1,-48.7,-103.4'
    UNION ALL SELECT 222397, 31372, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 222398, 31372, 'lair_fix_position', '1'
    UNION ALL SELECT 222399, 31372, 'lair_invisible', '1'
    UNION ALL SELECT 222400, 31372, 'lair_wave_size', '3'
    UNION ALL SELECT 222401, 31372, 'lair_passive_waves', '3'
    UNION ALL SELECT 222402, 31372, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 222403, 31372, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 222404, 31372, 'lair_sight', '16'
    UNION ALL SELECT 222405, 31372, 'creature_xp', '0'
    UNION ALL SELECT 222406, 31372, 'creature_health', '1000'
    UNION ALL SELECT 222407, 31372, 'creature_strength', '1000'
    UNION ALL SELECT 222408, 31372, 'creature_constitution', '1000'
    UNION ALL SELECT 222409, 31373, 'lair_cell', '8575585'
    UNION ALL SELECT 222410, 31373, 'lair_slot_positions', '76.2,-46.1,-137.4;76.2,-46.3,-139.4;78.2,-46.3,-136.4;74.2,-45.9,-137.4'
    UNION ALL SELECT 222411, 31373, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 222412, 31373, 'lair_fix_position', '1'
    UNION ALL SELECT 222413, 31373, 'lair_invisible', '1'
    UNION ALL SELECT 222414, 31373, 'lair_wave_size', '4'
    UNION ALL SELECT 222415, 31373, 'lair_passive_waves', '3'
    UNION ALL SELECT 222416, 31373, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 222417, 31373, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 222418, 31373, 'lair_sight', '16'
    UNION ALL SELECT 222419, 31373, 'creature_xp', '0'
    UNION ALL SELECT 222420, 31373, 'creature_health', '1000'
    UNION ALL SELECT 222421, 31373, 'creature_strength', '1000'
    UNION ALL SELECT 222422, 31373, 'creature_constitution', '1000'
  ) v INNER JOIN attributes a ON (a.name = v.name);

SET FOREIGN_KEY_CHECKS = @park_checks;

-- endor: jinda_cave, korga_cave, marauder_cave
-- who stands where: reconstructed
-- the old keys of these tables point to tables that nothing fills any more (docs/SPAWNS.md)
SET @park_checks = @@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS = 0;

INSERT IGNORE INTO creature_groups (id, creature_group_id, creature_id) VALUES
  (31374, 31374, 7410),
  (31375, 31374, 7411),
  (31376, 31375, 10803),
  (31377, 31375, 10805),
  (31378, 31376, 10807),
  (31379, 31376, 10802),
  (31380, 31377, 10812),
  (31381, 31377, 10813),
  (31382, 31378, 10817),
  (31383, 31379, 10816),
  (31384, 31379, 10817),
  (31385, 31380, 10821),
  (31386, 31380, 10817),
  (31387, 31381, 10822),
  (31388, 31382, 10823),
  (31389, 31383, 10806),
  (31390, 31383, 7411),
  (31391, 31384, 7413),
  (31392, 31384, 7412),
  (31393, 31385, 10871),
  (31394, 31385, 7412),
  (31395, 31386, 10875),
  (31396, 31386, 10874),
  (31397, 31387, 10877),
  (31398, 31387, 10876),
  (31399, 31388, 10882),
  (31400, 31389, 10886),
  (31401, 31389, 10887),
  (31402, 31390, 10884),
  (31403, 31390, 10883),
  (31404, 31391, 10885),
  (31405, 31391, 10884),
  (31406, 31392, 10890),
  (31407, 31393, 10889),
  (31408, 31394, 10884),
  (31409, 31395, 10885),
  (31410, 31396, 10937),
  (31411, 31397, 10936),
  (31412, 31398, 10937),
  (31413, 31398, 10936),
  (31414, 31399, 10938),
  (31415, 31399, 10937),
  (31416, 31400, 10938),
  (31417, 31401, 10939),
  (31418, 31401, 10938),
  (31419, 31402, 10940),
  (31420, 31403, 10941);

INSERT IGNORE INTO lair_templates (id, lair_object_string, stf_name, stf_file, stf_detail_name, stf_detail_file) VALUES
  (31374, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31375, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31376, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31377, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31378, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31379, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31380, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31381, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31382, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31383, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31384, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31385, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31386, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31387, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31388, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31389, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31390, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31391, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31392, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31393, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31394, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31395, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31396, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31397, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31398, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31399, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31400, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31401, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31402, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31403, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31404, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31405, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31406, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31407, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31408, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31409, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31410, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31411, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31412, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31413, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31414, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31415, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31416, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31417, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31418, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31419, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31420, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31421, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31422, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31423, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31424, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31425, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31426, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31427, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31428, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31429, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31430, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31431, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31432, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31433, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31434, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31435, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31436, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31437, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31438, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31439, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31440, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31441, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31442, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31443, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', '');

INSERT IGNORE INTO lairs (id, creature_spawn_region, family, faction, lair_template, creature_group, count, spawn_x, spawn_y, spawn_z, spawn_dir_Y, spawn_dir_W) VALUES
  (31374, 805, 9, 1, 31374, 31374, 1, -23.2, -21.4, -32.1, 1, 0),
  (31375, 805, 9, 1, 31375, 31375, 1, -40.6, -22.3, -45.4, 1, 0),
  (31376, 805, 9, 1, 31376, 31376, 1, -57.4, -33.3, -10.2, 1, 0),
  (31377, 805, 9, 1, 31377, 31377, 1, -64.2, -22.7, -44.9, 1, 0),
  (31378, 805, 9, 1, 31378, 31375, 1, -70.2, -22.8, -74.9, 1, 0),
  (31379, 805, 9, 1, 31379, 31376, 1, -138.6, -41.6, -63.9, 1, 0),
  (31380, 805, 9, 1, 31380, 31377, 1, -87.6, -40.7, -63.9, 1, 0),
  (31381, 805, 9, 1, 31381, 31375, 1, -72.4, -24.9, -83.9, 1, 0),
  (31382, 805, 9, 1, 31382, 31378, 1, -159.8, -42.1, -40.9, 1, 0),
  (31383, 805, 9, 1, 31383, 31379, 1, -105.0, -30.4, -120.8, 1, 0),
  (31384, 805, 9, 1, 31384, 31380, 1, -71.0, -30.0, -103.8, 1, 0),
  (31385, 805, 9, 1, 31385, 31378, 1, -83.0, -29.0, -122.8, 1, 0),
  (31386, 805, 9, 1, 31386, 31379, 1, -168.2, -41.6, -77.7, 1, 0),
  (31387, 805, 9, 1, 31387, 31380, 1, -136.4, -46.1, -84.9, 1, 0),
  (31388, 805, 9, 1, 31388, 31378, 1, -94.4, -46.7, -79.9, 1, 0),
  (31389, 805, 9, 1, 31389, 31381, 1, -167.8, -47.2, -118.6, 1, 0),
  (31390, 805, 9, 1, 31390, 31382, 1, -171.8, -44.6, -107.6, 1, 0),
  (31391, 805, 9, 1, 31391, 31378, 1, -156.8, -48.1, -120.6, 1, 0),
  (31392, 805, 9, 1, 31392, 31379, 1, -81.0, -49.6, -80.2, 1, 0),
  (31393, 805, 9, 1, 31393, 31380, 1, -103.1, -34.1, -29.5, 1, 0),
  (31394, 805, 9, 1, 31394, 31378, 1, -122.5, -40.1, -9.1, 1, 0),
  (31395, 805, 9, 1, 31395, 31379, 1, -137.4, -48.1, -19.9, 1, 0),
  (31396, 805, 9, 1, 31396, 31383, 1, 16.9, -25.0, -53.9, 1, 0),
  (31397, 805, 9, 1, 31397, 31376, 1, -0.1, -59.2, -64.5, 1, 0),
  (31398, 805, 9, 1, 31398, 31377, 1, -24.4, -28.6, -76.9, 1, 0),
  (31399, 805, 9, 1, 31399, 31375, 1, -51.1, -40.5, -97.5, 1, 0),
  (31400, 805, 9, 1, 31400, 31376, 1, -8.1, -36.0, -96.5, 1, 0),
  (31401, 805, 9, 1, 31401, 31380, 1, -126.3, -46.0, -113.9, 1, 0),
  (31402, 805, 9, 1, 31402, 31378, 1, -104.4, -60.2, -129.8, 1, 0),
  (31403, 805, 9, 1, 31403, 31379, 1, -48.8, -60.3, -137.5, 1, 0),
  (31404, 805, 9, 1, 31404, 31377, 1, 1.0, -63.3, -111.6, 1, 0),
  (31405, 805, 9, 1, 31405, 31375, 1, 47.0, -59.2, -69.2, 1, 0),
  (31406, 805, 9, 1, 31406, 31376, 1, 35.0, -61.6, -114.2, 1, 0),
  (31407, 805, 9, 1, 31407, 31380, 1, -63.2, -57.6, -159.6, 1, 0),
  (31408, 805, 9, 1, 31408, 31378, 1, -84.2, -57.3, -197.6, 1, 0),
  (31409, 805, 9, 1, 31409, 31379, 1, -44.2, -57.7, -187.6, 1, 0),
  (31410, 805, 9, 1, 31410, 31380, 1, -53.0, -57.6, -227.9, 1, 0),
  (31411, 805, 9, 1, 31411, 31384, 1, 49.2, -48.2, -23.5, 1, 0),
  (31412, 805, 9, 1, 31412, 31385, 1, 22.2, -42.1, -67.5, 1, 0),
  (31413, 805, 9, 1, 31413, 31386, 1, 94.4, -63.5, -27.7, 1, 0),
  (31414, 805, 9, 1, 31414, 31387, 1, 62.4, -53.1, -10.7, 1, 0),
  (31415, 805, 9, 1, 31415, 31388, 1, 90.4, -75.5, -56.4, 1, 0),
  (31416, 805, 9, 1, 31416, 31386, 1, 67.4, -77.0, -90.4, 1, 0),
  (31417, 805, 9, 1, 31417, 31387, 1, 90.9, -46.6, -114.2, 1, 0),
  (31418, 805, 9, 1, 31418, 31389, 1, 58.8, -68.5, -126.9, 1, 0),
  (31419, 805, 9, 1, 31419, 31390, 1, 83.3, -66.2, -138.0, 1, 0),
  (31420, 805, 9, 1, 31420, 31391, 1, 116.1, -66.5, -114.3, 1, 0),
  (31421, 805, 9, 1, 31421, 31389, 1, 156.1, -66.5, -95.3, 1, 0),
  (31422, 805, 9, 1, 31422, 31392, 1, 175.2, -66.1, -99.1, 1, 0),
  (31423, 805, 9, 1, 31423, 31393, 1, 186.2, -65.8, -103.1, 1, 0),
  (31424, 805, 9, 1, 31424, 31394, 1, 164.2, -66.7, -97.1, 1, 0),
  (31425, 805, 9, 1, 31425, 31395, 1, 183.2, -65.9, -95.1, 1, 0),
  (31426, 805, 9, 1, 31426, 31388, 1, 48.1, -49.4, -97.4, 1, 0),
  (31427, 805, 9, 1, 31427, 31390, 1, 81.2, -46.3, -138.4, 1, 0),
  (31428, 805, 9, 1, 31428, 31396, 1, 56.2, -68.4, -43.5, 1, 0),
  (31429, 805, 9, 1, 31429, 31397, 1, 24.2, -42.3, -69.5, 1, 0),
  (31430, 805, 9, 1, 31430, 31398, 1, 87.4, -62.8, -20.7, 1, 0),
  (31431, 805, 9, 1, 31431, 31399, 1, 73.4, -73.0, -48.7, 1, 0),
  (31432, 805, 9, 1, 31432, 31398, 1, 82.4, -76.1, -60.4, 1, 0),
  (31433, 805, 9, 1, 31433, 31399, 1, 61.4, -76.7, -87.4, 1, 0),
  (31434, 805, 9, 1, 31434, 31398, 1, 92.9, -46.8, -114.2, 1, 0),
  (31435, 805, 9, 1, 31435, 31400, 1, 51.8, -76.3, -95.9, 1, 0),
  (31436, 805, 9, 1, 31436, 31401, 1, 88.3, -67.0, -140.0, 1, 0),
  (31437, 805, 9, 1, 31437, 31400, 1, 152.1, -66.6, -119.3, 1, 0),
  (31438, 805, 9, 1, 31438, 31401, 1, 113.1, -67.2, -87.3, 1, 0),
  (31439, 805, 9, 1, 31439, 31402, 1, 195.2, -66.8, -106.1, 1, 0),
  (31440, 805, 9, 1, 31440, 31403, 1, 184.2, -65.7, -102.1, 1, 0),
  (31441, 805, 9, 1, 31441, 31400, 1, 193.2, -66.3, -95.1, 1, 0),
  (31442, 805, 9, 1, 31442, 31399, 1, 51.1, -51.4, -82.4, 1, 0),
  (31443, 805, 9, 1, 31443, 31400, 1, 74.2, -46.3, -142.4, 1, 0);

INSERT IGNORE INTO lair_attributes (id, lair_id, attribute_id, value, `order`)
  SELECT v.line, v.lair, a.id, v.value, 0 FROM (
    SELECT 222423 AS line, 31374 AS lair, 'lair_cell' AS name, '6016547' AS value
    UNION ALL SELECT 222424, 31374, 'lair_slot_positions', '-23.2,-21.4,-32.1;-21.2,-21.3,-32.1'
    UNION ALL SELECT 222425, 31374, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 222426, 31374, 'lair_fix_position', '1'
    UNION ALL SELECT 222427, 31374, 'lair_invisible', '1'
    UNION ALL SELECT 222428, 31374, 'lair_wave_size', '2'
    UNION ALL SELECT 222429, 31374, 'lair_passive_waves', '3'
    UNION ALL SELECT 222430, 31374, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 222431, 31374, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 222432, 31374, 'lair_sight', '16'
    UNION ALL SELECT 222433, 31374, 'creature_xp', '0'
    UNION ALL SELECT 222434, 31374, 'creature_health', '1000'
    UNION ALL SELECT 222435, 31374, 'creature_strength', '1000'
    UNION ALL SELECT 222436, 31374, 'creature_constitution', '1000'
    UNION ALL SELECT 222437, 31375, 'lair_cell', '6016548'
    UNION ALL SELECT 222438, 31375, 'lair_slot_positions', '-40.6,-22.3,-45.4;-42.6,-22.1,-45.4'
    UNION ALL SELECT 222439, 31375, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 222440, 31375, 'lair_fix_position', '1'
    UNION ALL SELECT 222441, 31375, 'lair_invisible', '1'
    UNION ALL SELECT 222442, 31375, 'lair_wave_size', '2'
    UNION ALL SELECT 222443, 31375, 'lair_passive_waves', '3'
    UNION ALL SELECT 222444, 31375, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 222445, 31375, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 222446, 31375, 'lair_sight', '16'
    UNION ALL SELECT 222447, 31375, 'creature_xp', '0'
    UNION ALL SELECT 222448, 31375, 'creature_health', '1000'
    UNION ALL SELECT 222449, 31375, 'creature_strength', '1000'
    UNION ALL SELECT 222450, 31375, 'creature_constitution', '1000'
    UNION ALL SELECT 222451, 31376, 'lair_cell', '6016549'
    UNION ALL SELECT 222452, 31376, 'lair_slot_positions', '-57.4,-33.3,-10.2;-57.4,-33.0,-8.2'
    UNION ALL SELECT 222453, 31376, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 222454, 31376, 'lair_fix_position', '1'
    UNION ALL SELECT 222455, 31376, 'lair_invisible', '1'
    UNION ALL SELECT 222456, 31376, 'lair_wave_size', '2'
    UNION ALL SELECT 222457, 31376, 'lair_passive_waves', '3'
    UNION ALL SELECT 222458, 31376, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 222459, 31376, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 222460, 31376, 'lair_sight', '16'
    UNION ALL SELECT 222461, 31376, 'creature_xp', '0'
    UNION ALL SELECT 222462, 31376, 'creature_health', '1000'
    UNION ALL SELECT 222463, 31376, 'creature_strength', '1000'
    UNION ALL SELECT 222464, 31376, 'creature_constitution', '1000'
    UNION ALL SELECT 222465, 31377, 'lair_cell', '6016550'
    UNION ALL SELECT 222466, 31377, 'lair_slot_positions', '-64.2,-22.7,-44.9;-66.2,-22.6,-44.9'
    UNION ALL SELECT 222467, 31377, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 222468, 31377, 'lair_fix_position', '1'
    UNION ALL SELECT 222469, 31377, 'lair_invisible', '1'
    UNION ALL SELECT 222470, 31377, 'lair_wave_size', '2'
    UNION ALL SELECT 222471, 31377, 'lair_passive_waves', '3'
    UNION ALL SELECT 222472, 31377, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 222473, 31377, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 222474, 31377, 'lair_sight', '16'
    UNION ALL SELECT 222475, 31377, 'creature_xp', '0'
    UNION ALL SELECT 222476, 31377, 'creature_health', '1000'
    UNION ALL SELECT 222477, 31377, 'creature_strength', '1000'
    UNION ALL SELECT 222478, 31377, 'creature_constitution', '1000'
    UNION ALL SELECT 222479, 31378, 'lair_cell', '6016550'
    UNION ALL SELECT 222480, 31378, 'lair_slot_positions', '-70.2,-22.8,-74.9;-72.2,-22.8,-74.9'
    UNION ALL SELECT 222481, 31378, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 222482, 31378, 'lair_fix_position', '1'
    UNION ALL SELECT 222483, 31378, 'lair_invisible', '1'
    UNION ALL SELECT 222484, 31378, 'lair_wave_size', '2'
    UNION ALL SELECT 222485, 31378, 'lair_passive_waves', '3'
    UNION ALL SELECT 222486, 31378, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 222487, 31378, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 222488, 31378, 'lair_sight', '16'
    UNION ALL SELECT 222489, 31378, 'creature_xp', '0'
    UNION ALL SELECT 222490, 31378, 'creature_health', '1000'
    UNION ALL SELECT 222491, 31378, 'creature_strength', '1000'
    UNION ALL SELECT 222492, 31378, 'creature_constitution', '1000'
    UNION ALL SELECT 222493, 31379, 'lair_cell', '6016551'
    UNION ALL SELECT 222494, 31379, 'lair_slot_positions', '-138.6,-41.6,-63.9;-136.6,-41.6,-63.9'
    UNION ALL SELECT 222495, 31379, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 222496, 31379, 'lair_fix_position', '1'
    UNION ALL SELECT 222497, 31379, 'lair_invisible', '1'
    UNION ALL SELECT 222498, 31379, 'lair_wave_size', '2'
    UNION ALL SELECT 222499, 31379, 'lair_passive_waves', '3'
    UNION ALL SELECT 222500, 31379, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 222501, 31379, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 222502, 31379, 'lair_sight', '16'
    UNION ALL SELECT 222503, 31379, 'creature_xp', '0'
    UNION ALL SELECT 222504, 31379, 'creature_health', '1000'
    UNION ALL SELECT 222505, 31379, 'creature_strength', '1000'
    UNION ALL SELECT 222506, 31379, 'creature_constitution', '1000'
    UNION ALL SELECT 222507, 31380, 'lair_cell', '6016551'
    UNION ALL SELECT 222508, 31380, 'lair_slot_positions', '-87.6,-40.7,-63.9;-89.6,-41.1,-63.9'
    UNION ALL SELECT 222509, 31380, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 222510, 31380, 'lair_fix_position', '1'
    UNION ALL SELECT 222511, 31380, 'lair_invisible', '1'
    UNION ALL SELECT 222512, 31380, 'lair_wave_size', '2'
    UNION ALL SELECT 222513, 31380, 'lair_passive_waves', '3'
    UNION ALL SELECT 222514, 31380, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 222515, 31380, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 222516, 31380, 'lair_sight', '16'
    UNION ALL SELECT 222517, 31380, 'creature_xp', '0'
    UNION ALL SELECT 222518, 31380, 'creature_health', '1000'
    UNION ALL SELECT 222519, 31380, 'creature_strength', '1000'
    UNION ALL SELECT 222520, 31380, 'creature_constitution', '1000'
    UNION ALL SELECT 222521, 31381, 'lair_cell', '6016552'
    UNION ALL SELECT 222522, 31381, 'lair_slot_positions', '-72.4,-24.9,-83.9;-72.4,-25.5,-85.9'
    UNION ALL SELECT 222523, 31381, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 222524, 31381, 'lair_fix_position', '1'
    UNION ALL SELECT 222525, 31381, 'lair_invisible', '1'
    UNION ALL SELECT 222526, 31381, 'lair_wave_size', '2'
    UNION ALL SELECT 222527, 31381, 'lair_passive_waves', '3'
    UNION ALL SELECT 222528, 31381, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 222529, 31381, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 222530, 31381, 'lair_sight', '16'
    UNION ALL SELECT 222531, 31381, 'creature_xp', '0'
    UNION ALL SELECT 222532, 31381, 'creature_health', '1000'
    UNION ALL SELECT 222533, 31381, 'creature_strength', '1000'
    UNION ALL SELECT 222534, 31381, 'creature_constitution', '1000'
    UNION ALL SELECT 222535, 31382, 'lair_cell', '6016553'
    UNION ALL SELECT 222536, 31382, 'lair_slot_positions', '-159.8,-42.1,-40.9;-159.8,-42.1,-42.9'
    UNION ALL SELECT 222537, 31382, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 222538, 31382, 'lair_fix_position', '1'
    UNION ALL SELECT 222539, 31382, 'lair_invisible', '1'
    UNION ALL SELECT 222540, 31382, 'lair_wave_size', '2'
    UNION ALL SELECT 222541, 31382, 'lair_passive_waves', '3'
    UNION ALL SELECT 222542, 31382, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 222543, 31382, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 222544, 31382, 'lair_sight', '16'
    UNION ALL SELECT 222545, 31382, 'creature_xp', '0'
    UNION ALL SELECT 222546, 31382, 'creature_health', '1000'
    UNION ALL SELECT 222547, 31382, 'creature_strength', '1000'
    UNION ALL SELECT 222548, 31382, 'creature_constitution', '1000'
    UNION ALL SELECT 222549, 31383, 'lair_cell', '6016554'
    UNION ALL SELECT 222550, 31383, 'lair_slot_positions', '-105.0,-30.4,-120.8;-105.0,-30.0,-122.8'
    UNION ALL SELECT 222551, 31383, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 222552, 31383, 'lair_fix_position', '1'
    UNION ALL SELECT 222553, 31383, 'lair_invisible', '1'
    UNION ALL SELECT 222554, 31383, 'lair_wave_size', '2'
    UNION ALL SELECT 222555, 31383, 'lair_passive_waves', '3'
    UNION ALL SELECT 222556, 31383, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 222557, 31383, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 222558, 31383, 'lair_sight', '16'
    UNION ALL SELECT 222559, 31383, 'creature_xp', '0'
    UNION ALL SELECT 222560, 31383, 'creature_health', '1000'
    UNION ALL SELECT 222561, 31383, 'creature_strength', '1000'
    UNION ALL SELECT 222562, 31383, 'creature_constitution', '1000'
    UNION ALL SELECT 222563, 31384, 'lair_cell', '6016554'
    UNION ALL SELECT 222564, 31384, 'lair_slot_positions', '-71.0,-30.0,-103.8;-72.0,-30.1,-105.8'
    UNION ALL SELECT 222565, 31384, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 222566, 31384, 'lair_fix_position', '1'
    UNION ALL SELECT 222567, 31384, 'lair_invisible', '1'
    UNION ALL SELECT 222568, 31384, 'lair_wave_size', '2'
    UNION ALL SELECT 222569, 31384, 'lair_passive_waves', '3'
    UNION ALL SELECT 222570, 31384, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 222571, 31384, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 222572, 31384, 'lair_sight', '16'
    UNION ALL SELECT 222573, 31384, 'creature_xp', '0'
    UNION ALL SELECT 222574, 31384, 'creature_health', '1000'
    UNION ALL SELECT 222575, 31384, 'creature_strength', '1000'
    UNION ALL SELECT 222576, 31384, 'creature_constitution', '1000'
    UNION ALL SELECT 222577, 31385, 'lair_cell', '6016554'
    UNION ALL SELECT 222578, 31385, 'lair_slot_positions', '-83.0,-29.0,-122.8;-83.0,-29.4,-120.8'
    UNION ALL SELECT 222579, 31385, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 222580, 31385, 'lair_fix_position', '1'
    UNION ALL SELECT 222581, 31385, 'lair_invisible', '1'
    UNION ALL SELECT 222582, 31385, 'lair_wave_size', '2'
    UNION ALL SELECT 222583, 31385, 'lair_passive_waves', '3'
    UNION ALL SELECT 222584, 31385, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 222585, 31385, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 222586, 31385, 'lair_sight', '16'
    UNION ALL SELECT 222587, 31385, 'creature_xp', '0'
    UNION ALL SELECT 222588, 31385, 'creature_health', '1000'
    UNION ALL SELECT 222589, 31385, 'creature_strength', '1000'
    UNION ALL SELECT 222590, 31385, 'creature_constitution', '1000'
    UNION ALL SELECT 222591, 31386, 'lair_cell', '6016555'
    UNION ALL SELECT 222592, 31386, 'lair_slot_positions', '-168.2,-41.6,-77.7;-168.2,-41.7,-79.7'
    UNION ALL SELECT 222593, 31386, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 222594, 31386, 'lair_fix_position', '1'
    UNION ALL SELECT 222595, 31386, 'lair_invisible', '1'
    UNION ALL SELECT 222596, 31386, 'lair_wave_size', '2'
    UNION ALL SELECT 222597, 31386, 'lair_passive_waves', '3'
    UNION ALL SELECT 222598, 31386, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 222599, 31386, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 222600, 31386, 'lair_sight', '16'
    UNION ALL SELECT 222601, 31386, 'creature_xp', '0'
    UNION ALL SELECT 222602, 31386, 'creature_health', '1000'
    UNION ALL SELECT 222603, 31386, 'creature_strength', '1000'
    UNION ALL SELECT 222604, 31386, 'creature_constitution', '1000'
    UNION ALL SELECT 222605, 31387, 'lair_cell', '6016556'
    UNION ALL SELECT 222606, 31387, 'lair_slot_positions', '-136.4,-46.1,-84.9;-138.4,-46.0,-85.9'
    UNION ALL SELECT 222607, 31387, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 222608, 31387, 'lair_fix_position', '1'
    UNION ALL SELECT 222609, 31387, 'lair_invisible', '1'
    UNION ALL SELECT 222610, 31387, 'lair_wave_size', '2'
    UNION ALL SELECT 222611, 31387, 'lair_passive_waves', '3'
    UNION ALL SELECT 222612, 31387, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 222613, 31387, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 222614, 31387, 'lair_sight', '16'
    UNION ALL SELECT 222615, 31387, 'creature_xp', '0'
    UNION ALL SELECT 222616, 31387, 'creature_health', '1000'
    UNION ALL SELECT 222617, 31387, 'creature_strength', '1000'
    UNION ALL SELECT 222618, 31387, 'creature_constitution', '1000'
    UNION ALL SELECT 222619, 31388, 'lair_cell', '6016556'
    UNION ALL SELECT 222620, 31388, 'lair_slot_positions', '-94.4,-46.7,-79.9;-94.4,-46.7,-81.9'
    UNION ALL SELECT 222621, 31388, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 222622, 31388, 'lair_fix_position', '1'
    UNION ALL SELECT 222623, 31388, 'lair_invisible', '1'
    UNION ALL SELECT 222624, 31388, 'lair_wave_size', '2'
    UNION ALL SELECT 222625, 31388, 'lair_passive_waves', '3'
    UNION ALL SELECT 222626, 31388, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 222627, 31388, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 222628, 31388, 'lair_sight', '16'
    UNION ALL SELECT 222629, 31388, 'creature_xp', '0'
    UNION ALL SELECT 222630, 31388, 'creature_health', '1000'
    UNION ALL SELECT 222631, 31388, 'creature_strength', '1000'
    UNION ALL SELECT 222632, 31388, 'creature_constitution', '1000'
    UNION ALL SELECT 222633, 31389, 'lair_cell', '6016557'
    UNION ALL SELECT 222634, 31389, 'lair_slot_positions', '-167.8,-47.2,-118.6'
    UNION ALL SELECT 222635, 31389, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 222636, 31389, 'lair_fix_position', '1'
    UNION ALL SELECT 222637, 31389, 'lair_invisible', '1'
    UNION ALL SELECT 222638, 31389, 'lair_wave_size', '1'
    UNION ALL SELECT 222639, 31389, 'lair_passive_waves', '3'
    UNION ALL SELECT 222640, 31389, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 222641, 31389, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 222642, 31389, 'lair_sight', '16'
    UNION ALL SELECT 222643, 31389, 'creature_xp', '0'
    UNION ALL SELECT 222644, 31389, 'creature_health', '1000'
    UNION ALL SELECT 222645, 31389, 'creature_strength', '1000'
    UNION ALL SELECT 222646, 31389, 'creature_constitution', '1000'
    UNION ALL SELECT 222647, 31390, 'lair_cell', '6016557'
    UNION ALL SELECT 222648, 31390, 'lair_slot_positions', '-171.8,-44.6,-107.6'
    UNION ALL SELECT 222649, 31390, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 222650, 31390, 'lair_fix_position', '1'
    UNION ALL SELECT 222651, 31390, 'lair_invisible', '1'
    UNION ALL SELECT 222652, 31390, 'lair_wave_size', '1'
    UNION ALL SELECT 222653, 31390, 'lair_passive_waves', '3'
    UNION ALL SELECT 222654, 31390, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 222655, 31390, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 222656, 31390, 'lair_sight', '16'
    UNION ALL SELECT 222657, 31390, 'creature_xp', '0'
    UNION ALL SELECT 222658, 31390, 'creature_health', '1000'
    UNION ALL SELECT 222659, 31390, 'creature_strength', '1000'
    UNION ALL SELECT 222660, 31390, 'creature_constitution', '1000'
    UNION ALL SELECT 222661, 31391, 'lair_cell', '6016557'
    UNION ALL SELECT 222662, 31391, 'lair_slot_positions', '-156.8,-48.1,-120.6;-154.8,-47.6,-119.6'
    UNION ALL SELECT 222663, 31391, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 222664, 31391, 'lair_fix_position', '1'
    UNION ALL SELECT 222665, 31391, 'lair_invisible', '1'
    UNION ALL SELECT 222666, 31391, 'lair_wave_size', '2'
    UNION ALL SELECT 222667, 31391, 'lair_passive_waves', '3'
    UNION ALL SELECT 222668, 31391, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 222669, 31391, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 222670, 31391, 'lair_sight', '16'
    UNION ALL SELECT 222671, 31391, 'creature_xp', '0'
    UNION ALL SELECT 222672, 31391, 'creature_health', '1000'
    UNION ALL SELECT 222673, 31391, 'creature_strength', '1000'
    UNION ALL SELECT 222674, 31391, 'creature_constitution', '1000'
    UNION ALL SELECT 222675, 31392, 'lair_cell', '6016559'
    UNION ALL SELECT 222676, 31392, 'lair_slot_positions', '-81.0,-49.6,-80.2;-82.0,-49.4,-82.2'
    UNION ALL SELECT 222677, 31392, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 222678, 31392, 'lair_fix_position', '1'
    UNION ALL SELECT 222679, 31392, 'lair_invisible', '1'
    UNION ALL SELECT 222680, 31392, 'lair_wave_size', '2'
    UNION ALL SELECT 222681, 31392, 'lair_passive_waves', '3'
    UNION ALL SELECT 222682, 31392, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 222683, 31392, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 222684, 31392, 'lair_sight', '16'
    UNION ALL SELECT 222685, 31392, 'creature_xp', '0'
    UNION ALL SELECT 222686, 31392, 'creature_health', '1000'
    UNION ALL SELECT 222687, 31392, 'creature_strength', '1000'
    UNION ALL SELECT 222688, 31392, 'creature_constitution', '1000'
    UNION ALL SELECT 222689, 31393, 'lair_cell', '6016561'
    UNION ALL SELECT 222690, 31393, 'lair_slot_positions', '-103.1,-34.1,-29.5;-103.1,-34.0,-27.5'
    UNION ALL SELECT 222691, 31393, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 222692, 31393, 'lair_fix_position', '1'
    UNION ALL SELECT 222693, 31393, 'lair_invisible', '1'
    UNION ALL SELECT 222694, 31393, 'lair_wave_size', '2'
    UNION ALL SELECT 222695, 31393, 'lair_passive_waves', '3'
    UNION ALL SELECT 222696, 31393, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 222697, 31393, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 222698, 31393, 'lair_sight', '16'
    UNION ALL SELECT 222699, 31393, 'creature_xp', '0'
    UNION ALL SELECT 222700, 31393, 'creature_health', '1000'
    UNION ALL SELECT 222701, 31393, 'creature_strength', '1000'
    UNION ALL SELECT 222702, 31393, 'creature_constitution', '1000'
    UNION ALL SELECT 222703, 31394, 'lair_cell', '6016562'
    UNION ALL SELECT 222704, 31394, 'lair_slot_positions', '-122.5,-40.1,-9.1;-120.5,-39.3,-9.1'
    UNION ALL SELECT 222705, 31394, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 222706, 31394, 'lair_fix_position', '1'
    UNION ALL SELECT 222707, 31394, 'lair_invisible', '1'
    UNION ALL SELECT 222708, 31394, 'lair_wave_size', '2'
    UNION ALL SELECT 222709, 31394, 'lair_passive_waves', '3'
    UNION ALL SELECT 222710, 31394, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 222711, 31394, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 222712, 31394, 'lair_sight', '16'
    UNION ALL SELECT 222713, 31394, 'creature_xp', '0'
    UNION ALL SELECT 222714, 31394, 'creature_health', '1000'
    UNION ALL SELECT 222715, 31394, 'creature_strength', '1000'
    UNION ALL SELECT 222716, 31394, 'creature_constitution', '1000'
    UNION ALL SELECT 222717, 31395, 'lair_cell', '6016563'
    UNION ALL SELECT 222718, 31395, 'lair_slot_positions', '-137.4,-48.1,-19.9;-137.4,-49.2,-21.9'
    UNION ALL SELECT 222719, 31395, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 222720, 31395, 'lair_fix_position', '1'
    UNION ALL SELECT 222721, 31395, 'lair_invisible', '1'
    UNION ALL SELECT 222722, 31395, 'lair_wave_size', '2'
    UNION ALL SELECT 222723, 31395, 'lair_passive_waves', '3'
    UNION ALL SELECT 222724, 31395, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 222725, 31395, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 222726, 31395, 'lair_sight', '16'
    UNION ALL SELECT 222727, 31395, 'creature_xp', '0'
    UNION ALL SELECT 222728, 31395, 'creature_health', '1000'
    UNION ALL SELECT 222729, 31395, 'creature_strength', '1000'
    UNION ALL SELECT 222730, 31395, 'creature_constitution', '1000'
    UNION ALL SELECT 222731, 31396, 'lair_cell', '6016564'
    UNION ALL SELECT 222732, 31396, 'lair_slot_positions', '16.9,-25.0,-53.9;16.9,-24.3,-51.9'
    UNION ALL SELECT 222733, 31396, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 222734, 31396, 'lair_fix_position', '1'
    UNION ALL SELECT 222735, 31396, 'lair_invisible', '1'
    UNION ALL SELECT 222736, 31396, 'lair_wave_size', '2'
    UNION ALL SELECT 222737, 31396, 'lair_passive_waves', '3'
    UNION ALL SELECT 222738, 31396, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 222739, 31396, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 222740, 31396, 'lair_sight', '16'
    UNION ALL SELECT 222741, 31396, 'creature_xp', '0'
    UNION ALL SELECT 222742, 31396, 'creature_health', '1000'
    UNION ALL SELECT 222743, 31396, 'creature_strength', '1000'
    UNION ALL SELECT 222744, 31396, 'creature_constitution', '1000'
    UNION ALL SELECT 222745, 31397, 'lair_cell', '6016565'
    UNION ALL SELECT 222746, 31397, 'lair_slot_positions', '-0.1,-59.2,-64.5;-2.1,-59.2,-64.5'
    UNION ALL SELECT 222747, 31397, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 222748, 31397, 'lair_fix_position', '1'
    UNION ALL SELECT 222749, 31397, 'lair_invisible', '1'
    UNION ALL SELECT 222750, 31397, 'lair_wave_size', '2'
    UNION ALL SELECT 222751, 31397, 'lair_passive_waves', '3'
    UNION ALL SELECT 222752, 31397, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 222753, 31397, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 222754, 31397, 'lair_sight', '16'
    UNION ALL SELECT 222755, 31397, 'creature_xp', '0'
    UNION ALL SELECT 222756, 31397, 'creature_health', '1000'
    UNION ALL SELECT 222757, 31397, 'creature_strength', '1000'
    UNION ALL SELECT 222758, 31397, 'creature_constitution', '1000'
    UNION ALL SELECT 222759, 31398, 'lair_cell', '6016566'
    UNION ALL SELECT 222760, 31398, 'lair_slot_positions', '-24.4,-28.6,-76.9;-23.4,-29.0,-78.9'
    UNION ALL SELECT 222761, 31398, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 222762, 31398, 'lair_fix_position', '1'
    UNION ALL SELECT 222763, 31398, 'lair_invisible', '1'
    UNION ALL SELECT 222764, 31398, 'lair_wave_size', '2'
    UNION ALL SELECT 222765, 31398, 'lair_passive_waves', '3'
    UNION ALL SELECT 222766, 31398, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 222767, 31398, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 222768, 31398, 'lair_sight', '16'
    UNION ALL SELECT 222769, 31398, 'creature_xp', '0'
    UNION ALL SELECT 222770, 31398, 'creature_health', '1000'
    UNION ALL SELECT 222771, 31398, 'creature_strength', '1000'
    UNION ALL SELECT 222772, 31398, 'creature_constitution', '1000'
    UNION ALL SELECT 222773, 31399, 'lair_cell', '6016567'
    UNION ALL SELECT 222774, 31399, 'lair_slot_positions', '-51.1,-40.5,-97.5;-51.1,-40.3,-95.5'
    UNION ALL SELECT 222775, 31399, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 222776, 31399, 'lair_fix_position', '1'
    UNION ALL SELECT 222777, 31399, 'lair_invisible', '1'
    UNION ALL SELECT 222778, 31399, 'lair_wave_size', '2'
    UNION ALL SELECT 222779, 31399, 'lair_passive_waves', '3'
    UNION ALL SELECT 222780, 31399, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 222781, 31399, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 222782, 31399, 'lair_sight', '16'
    UNION ALL SELECT 222783, 31399, 'creature_xp', '0'
    UNION ALL SELECT 222784, 31399, 'creature_health', '1000'
    UNION ALL SELECT 222785, 31399, 'creature_strength', '1000'
    UNION ALL SELECT 222786, 31399, 'creature_constitution', '1000'
    UNION ALL SELECT 222787, 31400, 'lair_cell', '6016567'
    UNION ALL SELECT 222788, 31400, 'lair_slot_positions', '-8.1,-36.0,-96.5;-10.1,-35.8,-96.5'
    UNION ALL SELECT 222789, 31400, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 222790, 31400, 'lair_fix_position', '1'
    UNION ALL SELECT 222791, 31400, 'lair_invisible', '1'
    UNION ALL SELECT 222792, 31400, 'lair_wave_size', '2'
    UNION ALL SELECT 222793, 31400, 'lair_passive_waves', '3'
    UNION ALL SELECT 222794, 31400, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 222795, 31400, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 222796, 31400, 'lair_sight', '16'
    UNION ALL SELECT 222797, 31400, 'creature_xp', '0'
    UNION ALL SELECT 222798, 31400, 'creature_health', '1000'
    UNION ALL SELECT 222799, 31400, 'creature_strength', '1000'
    UNION ALL SELECT 222800, 31400, 'creature_constitution', '1000'
    UNION ALL SELECT 222801, 31401, 'lair_cell', '6016568'
    UNION ALL SELECT 222802, 31401, 'lair_slot_positions', '-126.3,-46.0,-113.9;-126.3,-45.9,-111.9'
    UNION ALL SELECT 222803, 31401, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 222804, 31401, 'lair_fix_position', '1'
    UNION ALL SELECT 222805, 31401, 'lair_invisible', '1'
    UNION ALL SELECT 222806, 31401, 'lair_wave_size', '2'
    UNION ALL SELECT 222807, 31401, 'lair_passive_waves', '3'
    UNION ALL SELECT 222808, 31401, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 222809, 31401, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 222810, 31401, 'lair_sight', '16'
    UNION ALL SELECT 222811, 31401, 'creature_xp', '0'
    UNION ALL SELECT 222812, 31401, 'creature_health', '1000'
    UNION ALL SELECT 222813, 31401, 'creature_strength', '1000'
    UNION ALL SELECT 222814, 31401, 'creature_constitution', '1000'
    UNION ALL SELECT 222815, 31402, 'lair_cell', '6016569'
    UNION ALL SELECT 222816, 31402, 'lair_slot_positions', '-104.4,-60.2,-129.8;-104.4,-59.5,-131.8'
    UNION ALL SELECT 222817, 31402, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 222818, 31402, 'lair_fix_position', '1'
    UNION ALL SELECT 222819, 31402, 'lair_invisible', '1'
    UNION ALL SELECT 222820, 31402, 'lair_wave_size', '2'
    UNION ALL SELECT 222821, 31402, 'lair_passive_waves', '3'
    UNION ALL SELECT 222822, 31402, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 222823, 31402, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 222824, 31402, 'lair_sight', '16'
    UNION ALL SELECT 222825, 31402, 'creature_xp', '0'
    UNION ALL SELECT 222826, 31402, 'creature_health', '1000'
    UNION ALL SELECT 222827, 31402, 'creature_strength', '1000'
    UNION ALL SELECT 222828, 31402, 'creature_constitution', '1000'
    UNION ALL SELECT 222829, 31403, 'lair_cell', '6016570'
    UNION ALL SELECT 222830, 31403, 'lair_slot_positions', '-48.8,-60.3,-137.5;-48.8,-60.4,-135.5'
    UNION ALL SELECT 222831, 31403, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 222832, 31403, 'lair_fix_position', '1'
    UNION ALL SELECT 222833, 31403, 'lair_invisible', '1'
    UNION ALL SELECT 222834, 31403, 'lair_wave_size', '2'
    UNION ALL SELECT 222835, 31403, 'lair_passive_waves', '3'
    UNION ALL SELECT 222836, 31403, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 222837, 31403, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 222838, 31403, 'lair_sight', '16'
    UNION ALL SELECT 222839, 31403, 'creature_xp', '0'
    UNION ALL SELECT 222840, 31403, 'creature_health', '1000'
    UNION ALL SELECT 222841, 31403, 'creature_strength', '1000'
    UNION ALL SELECT 222842, 31403, 'creature_constitution', '1000'
    UNION ALL SELECT 222843, 31404, 'lair_cell', '6016571'
    UNION ALL SELECT 222844, 31404, 'lair_slot_positions', '1.0,-63.3,-111.6;-1.0,-62.9,-111.6'
    UNION ALL SELECT 222845, 31404, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 222846, 31404, 'lair_fix_position', '1'
    UNION ALL SELECT 222847, 31404, 'lair_invisible', '1'
    UNION ALL SELECT 222848, 31404, 'lair_wave_size', '2'
    UNION ALL SELECT 222849, 31404, 'lair_passive_waves', '3'
    UNION ALL SELECT 222850, 31404, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 222851, 31404, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 222852, 31404, 'lair_sight', '16'
    UNION ALL SELECT 222853, 31404, 'creature_xp', '0'
    UNION ALL SELECT 222854, 31404, 'creature_health', '1000'
    UNION ALL SELECT 222855, 31404, 'creature_strength', '1000'
    UNION ALL SELECT 222856, 31404, 'creature_constitution', '1000'
    UNION ALL SELECT 222857, 31405, 'lair_cell', '6016572'
    UNION ALL SELECT 222858, 31405, 'lair_slot_positions', '47.0,-59.2,-69.2;45.0,-59.5,-68.2'
    UNION ALL SELECT 222859, 31405, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 222860, 31405, 'lair_fix_position', '1'
    UNION ALL SELECT 222861, 31405, 'lair_invisible', '1'
    UNION ALL SELECT 222862, 31405, 'lair_wave_size', '2'
    UNION ALL SELECT 222863, 31405, 'lair_passive_waves', '3'
    UNION ALL SELECT 222864, 31405, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 222865, 31405, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 222866, 31405, 'lair_sight', '16'
    UNION ALL SELECT 222867, 31405, 'creature_xp', '0'
    UNION ALL SELECT 222868, 31405, 'creature_health', '1000'
    UNION ALL SELECT 222869, 31405, 'creature_strength', '1000'
    UNION ALL SELECT 222870, 31405, 'creature_constitution', '1000'
    UNION ALL SELECT 222871, 31406, 'lair_cell', '6016572'
    UNION ALL SELECT 222872, 31406, 'lair_slot_positions', '35.0,-61.6,-114.2;34.0,-61.6,-112.2'
    UNION ALL SELECT 222873, 31406, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 222874, 31406, 'lair_fix_position', '1'
    UNION ALL SELECT 222875, 31406, 'lair_invisible', '1'
    UNION ALL SELECT 222876, 31406, 'lair_wave_size', '2'
    UNION ALL SELECT 222877, 31406, 'lair_passive_waves', '3'
    UNION ALL SELECT 222878, 31406, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 222879, 31406, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 222880, 31406, 'lair_sight', '16'
    UNION ALL SELECT 222881, 31406, 'creature_xp', '0'
    UNION ALL SELECT 222882, 31406, 'creature_health', '1000'
    UNION ALL SELECT 222883, 31406, 'creature_strength', '1000'
    UNION ALL SELECT 222884, 31406, 'creature_constitution', '1000'
    UNION ALL SELECT 222885, 31407, 'lair_cell', '6016573'
    UNION ALL SELECT 222886, 31407, 'lair_slot_positions', '-63.2,-57.6,-159.6;-65.2,-57.6,-159.6'
    UNION ALL SELECT 222887, 31407, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 222888, 31407, 'lair_fix_position', '1'
    UNION ALL SELECT 222889, 31407, 'lair_invisible', '1'
    UNION ALL SELECT 222890, 31407, 'lair_wave_size', '2'
    UNION ALL SELECT 222891, 31407, 'lair_passive_waves', '3'
    UNION ALL SELECT 222892, 31407, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 222893, 31407, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 222894, 31407, 'lair_sight', '16'
    UNION ALL SELECT 222895, 31407, 'creature_xp', '0'
    UNION ALL SELECT 222896, 31407, 'creature_health', '1000'
    UNION ALL SELECT 222897, 31407, 'creature_strength', '1000'
    UNION ALL SELECT 222898, 31407, 'creature_constitution', '1000'
    UNION ALL SELECT 222899, 31408, 'lair_cell', '6016573'
    UNION ALL SELECT 222900, 31408, 'lair_slot_positions', '-84.2,-57.3,-197.6;-86.2,-57.3,-197.6'
    UNION ALL SELECT 222901, 31408, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 222902, 31408, 'lair_fix_position', '1'
    UNION ALL SELECT 222903, 31408, 'lair_invisible', '1'
    UNION ALL SELECT 222904, 31408, 'lair_wave_size', '2'
    UNION ALL SELECT 222905, 31408, 'lair_passive_waves', '3'
    UNION ALL SELECT 222906, 31408, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 222907, 31408, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 222908, 31408, 'lair_sight', '16'
    UNION ALL SELECT 222909, 31408, 'creature_xp', '0'
    UNION ALL SELECT 222910, 31408, 'creature_health', '1000'
    UNION ALL SELECT 222911, 31408, 'creature_strength', '1000'
    UNION ALL SELECT 222912, 31408, 'creature_constitution', '1000'
    UNION ALL SELECT 222913, 31409, 'lair_cell', '6016573'
    UNION ALL SELECT 222914, 31409, 'lair_slot_positions', '-44.2,-57.7,-187.6;-42.2,-57.8,-187.6'
    UNION ALL SELECT 222915, 31409, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 222916, 31409, 'lair_fix_position', '1'
    UNION ALL SELECT 222917, 31409, 'lair_invisible', '1'
    UNION ALL SELECT 222918, 31409, 'lair_wave_size', '2'
    UNION ALL SELECT 222919, 31409, 'lair_passive_waves', '3'
    UNION ALL SELECT 222920, 31409, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 222921, 31409, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 222922, 31409, 'lair_sight', '16'
    UNION ALL SELECT 222923, 31409, 'creature_xp', '0'
    UNION ALL SELECT 222924, 31409, 'creature_health', '1000'
    UNION ALL SELECT 222925, 31409, 'creature_strength', '1000'
    UNION ALL SELECT 222926, 31409, 'creature_constitution', '1000'
    UNION ALL SELECT 222927, 31410, 'lair_cell', '6016574'
    UNION ALL SELECT 222928, 31410, 'lair_slot_positions', '-53.0,-57.6,-227.9;-53.0,-57.4,-229.9'
    UNION ALL SELECT 222929, 31410, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 222930, 31410, 'lair_fix_position', '1'
    UNION ALL SELECT 222931, 31410, 'lair_invisible', '1'
    UNION ALL SELECT 222932, 31410, 'lair_wave_size', '2'
    UNION ALL SELECT 222933, 31410, 'lair_passive_waves', '3'
    UNION ALL SELECT 222934, 31410, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 222935, 31410, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 222936, 31410, 'lair_sight', '16'
    UNION ALL SELECT 222937, 31410, 'creature_xp', '0'
    UNION ALL SELECT 222938, 31410, 'creature_health', '1000'
    UNION ALL SELECT 222939, 31410, 'creature_strength', '1000'
    UNION ALL SELECT 222940, 31410, 'creature_constitution', '1000'
    UNION ALL SELECT 222941, 31411, 'lair_cell', '733361'
    UNION ALL SELECT 222942, 31411, 'lair_slot_positions', '49.2,-48.2,-23.5;48.2,-47.7,-21.5'
    UNION ALL SELECT 222943, 31411, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 222944, 31411, 'lair_fix_position', '1'
    UNION ALL SELECT 222945, 31411, 'lair_invisible', '1'
    UNION ALL SELECT 222946, 31411, 'lair_wave_size', '2'
    UNION ALL SELECT 222947, 31411, 'lair_passive_waves', '3'
    UNION ALL SELECT 222948, 31411, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 222949, 31411, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 222950, 31411, 'lair_sight', '16'
    UNION ALL SELECT 222951, 31411, 'creature_xp', '0'
    UNION ALL SELECT 222952, 31411, 'creature_health', '1000'
    UNION ALL SELECT 222953, 31411, 'creature_strength', '1000'
    UNION ALL SELECT 222954, 31411, 'creature_constitution', '1000'
    UNION ALL SELECT 222955, 31412, 'lair_cell', '733361'
    UNION ALL SELECT 222956, 31412, 'lair_slot_positions', '22.2,-42.1,-67.5;22.2,-42.1,-65.5'
    UNION ALL SELECT 222957, 31412, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 222958, 31412, 'lair_fix_position', '1'
    UNION ALL SELECT 222959, 31412, 'lair_invisible', '1'
    UNION ALL SELECT 222960, 31412, 'lair_wave_size', '2'
    UNION ALL SELECT 222961, 31412, 'lair_passive_waves', '3'
    UNION ALL SELECT 222962, 31412, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 222963, 31412, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 222964, 31412, 'lair_sight', '16'
    UNION ALL SELECT 222965, 31412, 'creature_xp', '0'
    UNION ALL SELECT 222966, 31412, 'creature_health', '1000'
    UNION ALL SELECT 222967, 31412, 'creature_strength', '1000'
    UNION ALL SELECT 222968, 31412, 'creature_constitution', '1000'
    UNION ALL SELECT 222969, 31413, 'lair_cell', '733362'
    UNION ALL SELECT 222970, 31413, 'lair_slot_positions', '94.4,-63.5,-27.7;92.4,-63.8,-27.7'
    UNION ALL SELECT 222971, 31413, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 222972, 31413, 'lair_fix_position', '1'
    UNION ALL SELECT 222973, 31413, 'lair_invisible', '1'
    UNION ALL SELECT 222974, 31413, 'lair_wave_size', '2'
    UNION ALL SELECT 222975, 31413, 'lair_passive_waves', '3'
    UNION ALL SELECT 222976, 31413, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 222977, 31413, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 222978, 31413, 'lair_sight', '16'
    UNION ALL SELECT 222979, 31413, 'creature_xp', '0'
    UNION ALL SELECT 222980, 31413, 'creature_health', '1000'
    UNION ALL SELECT 222981, 31413, 'creature_strength', '1000'
    UNION ALL SELECT 222982, 31413, 'creature_constitution', '1000'
    UNION ALL SELECT 222983, 31414, 'lair_cell', '733362'
    UNION ALL SELECT 222984, 31414, 'lair_slot_positions', '62.4,-53.1,-10.7;61.4,-52.6,-12.7'
    UNION ALL SELECT 222985, 31414, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 222986, 31414, 'lair_fix_position', '1'
    UNION ALL SELECT 222987, 31414, 'lair_invisible', '1'
    UNION ALL SELECT 222988, 31414, 'lair_wave_size', '2'
    UNION ALL SELECT 222989, 31414, 'lair_passive_waves', '3'
    UNION ALL SELECT 222990, 31414, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 222991, 31414, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 222992, 31414, 'lair_sight', '16'
    UNION ALL SELECT 222993, 31414, 'creature_xp', '0'
    UNION ALL SELECT 222994, 31414, 'creature_health', '1000'
    UNION ALL SELECT 222995, 31414, 'creature_strength', '1000'
    UNION ALL SELECT 222996, 31414, 'creature_constitution', '1000'
    UNION ALL SELECT 222997, 31415, 'lair_cell', '733363'
    UNION ALL SELECT 222998, 31415, 'lair_slot_positions', '90.4,-75.5,-56.4;92.4,-74.7,-56.4'
    UNION ALL SELECT 222999, 31415, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 223000, 31415, 'lair_fix_position', '1'
    UNION ALL SELECT 223001, 31415, 'lair_invisible', '1'
    UNION ALL SELECT 223002, 31415, 'lair_wave_size', '2'
    UNION ALL SELECT 223003, 31415, 'lair_passive_waves', '3'
    UNION ALL SELECT 223004, 31415, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 223005, 31415, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 223006, 31415, 'lair_sight', '16'
    UNION ALL SELECT 223007, 31415, 'creature_xp', '0'
    UNION ALL SELECT 223008, 31415, 'creature_health', '1000'
    UNION ALL SELECT 223009, 31415, 'creature_strength', '1000'
    UNION ALL SELECT 223010, 31415, 'creature_constitution', '1000'
    UNION ALL SELECT 223011, 31416, 'lair_cell', '733363'
    UNION ALL SELECT 223012, 31416, 'lair_slot_positions', '67.4,-77.0,-90.4;69.4,-77.2,-90.4'
    UNION ALL SELECT 223013, 31416, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 223014, 31416, 'lair_fix_position', '1'
    UNION ALL SELECT 223015, 31416, 'lair_invisible', '1'
    UNION ALL SELECT 223016, 31416, 'lair_wave_size', '2'
    UNION ALL SELECT 223017, 31416, 'lair_passive_waves', '3'
    UNION ALL SELECT 223018, 31416, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 223019, 31416, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 223020, 31416, 'lair_sight', '16'
    UNION ALL SELECT 223021, 31416, 'creature_xp', '0'
    UNION ALL SELECT 223022, 31416, 'creature_health', '1000'
    UNION ALL SELECT 223023, 31416, 'creature_strength', '1000'
    UNION ALL SELECT 223024, 31416, 'creature_constitution', '1000'
    UNION ALL SELECT 223025, 31417, 'lair_cell', '733364'
    UNION ALL SELECT 223026, 31417, 'lair_slot_positions', '90.9,-46.6,-114.2;90.9,-46.5,-116.2'
    UNION ALL SELECT 223027, 31417, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 223028, 31417, 'lair_fix_position', '1'
    UNION ALL SELECT 223029, 31417, 'lair_invisible', '1'
    UNION ALL SELECT 223030, 31417, 'lair_wave_size', '2'
    UNION ALL SELECT 223031, 31417, 'lair_passive_waves', '3'
    UNION ALL SELECT 223032, 31417, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 223033, 31417, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 223034, 31417, 'lair_sight', '16'
    UNION ALL SELECT 223035, 31417, 'creature_xp', '0'
    UNION ALL SELECT 223036, 31417, 'creature_health', '1000'
    UNION ALL SELECT 223037, 31417, 'creature_strength', '1000'
    UNION ALL SELECT 223038, 31417, 'creature_constitution', '1000'
    UNION ALL SELECT 223039, 31418, 'lair_cell', '733365'
    UNION ALL SELECT 223040, 31418, 'lair_slot_positions', '58.8,-68.5,-126.9;60.8,-68.8,-126.9'
    UNION ALL SELECT 223041, 31418, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 223042, 31418, 'lair_fix_position', '1'
    UNION ALL SELECT 223043, 31418, 'lair_invisible', '1'
    UNION ALL SELECT 223044, 31418, 'lair_wave_size', '2'
    UNION ALL SELECT 223045, 31418, 'lair_passive_waves', '3'
    UNION ALL SELECT 223046, 31418, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 223047, 31418, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 223048, 31418, 'lair_sight', '16'
    UNION ALL SELECT 223049, 31418, 'creature_xp', '0'
    UNION ALL SELECT 223050, 31418, 'creature_health', '1000'
    UNION ALL SELECT 223051, 31418, 'creature_strength', '1000'
    UNION ALL SELECT 223052, 31418, 'creature_constitution', '1000'
    UNION ALL SELECT 223053, 31419, 'lair_cell', '733366'
    UNION ALL SELECT 223054, 31419, 'lair_slot_positions', '83.3,-66.2,-138.0;83.3,-66.0,-140.0'
    UNION ALL SELECT 223055, 31419, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 223056, 31419, 'lair_fix_position', '1'
    UNION ALL SELECT 223057, 31419, 'lair_invisible', '1'
    UNION ALL SELECT 223058, 31419, 'lair_wave_size', '2'
    UNION ALL SELECT 223059, 31419, 'lair_passive_waves', '3'
    UNION ALL SELECT 223060, 31419, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 223061, 31419, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 223062, 31419, 'lair_sight', '16'
    UNION ALL SELECT 223063, 31419, 'creature_xp', '0'
    UNION ALL SELECT 223064, 31419, 'creature_health', '1000'
    UNION ALL SELECT 223065, 31419, 'creature_strength', '1000'
    UNION ALL SELECT 223066, 31419, 'creature_constitution', '1000'
    UNION ALL SELECT 223067, 31420, 'lair_cell', '733367'
    UNION ALL SELECT 223068, 31420, 'lair_slot_positions', '116.1,-66.5,-114.3;114.1,-66.5,-114.3'
    UNION ALL SELECT 223069, 31420, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 223070, 31420, 'lair_fix_position', '1'
    UNION ALL SELECT 223071, 31420, 'lair_invisible', '1'
    UNION ALL SELECT 223072, 31420, 'lair_wave_size', '2'
    UNION ALL SELECT 223073, 31420, 'lair_passive_waves', '3'
    UNION ALL SELECT 223074, 31420, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 223075, 31420, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 223076, 31420, 'lair_sight', '16'
    UNION ALL SELECT 223077, 31420, 'creature_xp', '0'
    UNION ALL SELECT 223078, 31420, 'creature_health', '1000'
    UNION ALL SELECT 223079, 31420, 'creature_strength', '1000'
    UNION ALL SELECT 223080, 31420, 'creature_constitution', '1000'
    UNION ALL SELECT 223081, 31421, 'lair_cell', '733367'
    UNION ALL SELECT 223082, 31421, 'lair_slot_positions', '156.1,-66.5,-95.3;156.1,-66.5,-97.3'
    UNION ALL SELECT 223083, 31421, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 223084, 31421, 'lair_fix_position', '1'
    UNION ALL SELECT 223085, 31421, 'lair_invisible', '1'
    UNION ALL SELECT 223086, 31421, 'lair_wave_size', '2'
    UNION ALL SELECT 223087, 31421, 'lair_passive_waves', '3'
    UNION ALL SELECT 223088, 31421, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 223089, 31421, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 223090, 31421, 'lair_sight', '16'
    UNION ALL SELECT 223091, 31421, 'creature_xp', '0'
    UNION ALL SELECT 223092, 31421, 'creature_health', '1000'
    UNION ALL SELECT 223093, 31421, 'creature_strength', '1000'
    UNION ALL SELECT 223094, 31421, 'creature_constitution', '1000'
    UNION ALL SELECT 223095, 31422, 'lair_cell', '733368'
    UNION ALL SELECT 223096, 31422, 'lair_slot_positions', '175.2,-66.1,-99.1'
    UNION ALL SELECT 223097, 31422, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 223098, 31422, 'lair_fix_position', '1'
    UNION ALL SELECT 223099, 31422, 'lair_invisible', '1'
    UNION ALL SELECT 223100, 31422, 'lair_wave_size', '1'
    UNION ALL SELECT 223101, 31422, 'lair_passive_waves', '3'
    UNION ALL SELECT 223102, 31422, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 223103, 31422, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 223104, 31422, 'lair_sight', '16'
    UNION ALL SELECT 223105, 31422, 'creature_xp', '0'
    UNION ALL SELECT 223106, 31422, 'creature_health', '1000'
    UNION ALL SELECT 223107, 31422, 'creature_strength', '1000'
    UNION ALL SELECT 223108, 31422, 'creature_constitution', '1000'
    UNION ALL SELECT 223109, 31423, 'lair_cell', '733368'
    UNION ALL SELECT 223110, 31423, 'lair_slot_positions', '186.2,-65.8,-103.1'
    UNION ALL SELECT 223111, 31423, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 223112, 31423, 'lair_fix_position', '1'
    UNION ALL SELECT 223113, 31423, 'lair_invisible', '1'
    UNION ALL SELECT 223114, 31423, 'lair_wave_size', '1'
    UNION ALL SELECT 223115, 31423, 'lair_passive_waves', '3'
    UNION ALL SELECT 223116, 31423, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 223117, 31423, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 223118, 31423, 'lair_sight', '16'
    UNION ALL SELECT 223119, 31423, 'creature_xp', '0'
    UNION ALL SELECT 223120, 31423, 'creature_health', '1000'
    UNION ALL SELECT 223121, 31423, 'creature_strength', '1000'
    UNION ALL SELECT 223122, 31423, 'creature_constitution', '1000'
    UNION ALL SELECT 223123, 31424, 'lair_cell', '733368'
    UNION ALL SELECT 223124, 31424, 'lair_slot_positions', '164.2,-66.7,-97.1'
    UNION ALL SELECT 223125, 31424, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 223126, 31424, 'lair_fix_position', '1'
    UNION ALL SELECT 223127, 31424, 'lair_invisible', '1'
    UNION ALL SELECT 223128, 31424, 'lair_wave_size', '1'
    UNION ALL SELECT 223129, 31424, 'lair_passive_waves', '3'
    UNION ALL SELECT 223130, 31424, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 223131, 31424, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 223132, 31424, 'lair_sight', '16'
    UNION ALL SELECT 223133, 31424, 'creature_xp', '0'
    UNION ALL SELECT 223134, 31424, 'creature_health', '1000'
    UNION ALL SELECT 223135, 31424, 'creature_strength', '1000'
    UNION ALL SELECT 223136, 31424, 'creature_constitution', '1000'
    UNION ALL SELECT 223137, 31425, 'lair_cell', '733368'
    UNION ALL SELECT 223138, 31425, 'lair_slot_positions', '183.2,-65.9,-95.1'
    UNION ALL SELECT 223139, 31425, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 223140, 31425, 'lair_fix_position', '1'
    UNION ALL SELECT 223141, 31425, 'lair_invisible', '1'
    UNION ALL SELECT 223142, 31425, 'lair_wave_size', '1'
    UNION ALL SELECT 223143, 31425, 'lair_passive_waves', '3'
    UNION ALL SELECT 223144, 31425, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 223145, 31425, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 223146, 31425, 'lair_sight', '16'
    UNION ALL SELECT 223147, 31425, 'creature_xp', '0'
    UNION ALL SELECT 223148, 31425, 'creature_health', '1000'
    UNION ALL SELECT 223149, 31425, 'creature_strength', '1000'
    UNION ALL SELECT 223150, 31425, 'creature_constitution', '1000'
    UNION ALL SELECT 223151, 31426, 'lair_cell', '733369'
    UNION ALL SELECT 223152, 31426, 'lair_slot_positions', '48.1,-49.4,-97.4;50.1,-49.5,-97.4'
    UNION ALL SELECT 223153, 31426, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 223154, 31426, 'lair_fix_position', '1'
    UNION ALL SELECT 223155, 31426, 'lair_invisible', '1'
    UNION ALL SELECT 223156, 31426, 'lair_wave_size', '2'
    UNION ALL SELECT 223157, 31426, 'lair_passive_waves', '3'
    UNION ALL SELECT 223158, 31426, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 223159, 31426, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 223160, 31426, 'lair_sight', '16'
    UNION ALL SELECT 223161, 31426, 'creature_xp', '0'
    UNION ALL SELECT 223162, 31426, 'creature_health', '1000'
    UNION ALL SELECT 223163, 31426, 'creature_strength', '1000'
    UNION ALL SELECT 223164, 31426, 'creature_constitution', '1000'
    UNION ALL SELECT 223165, 31427, 'lair_cell', '733370'
    UNION ALL SELECT 223166, 31427, 'lair_slot_positions', '81.2,-46.3,-138.4;79.2,-46.4,-138.4'
    UNION ALL SELECT 223167, 31427, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 223168, 31427, 'lair_fix_position', '1'
    UNION ALL SELECT 223169, 31427, 'lair_invisible', '1'
    UNION ALL SELECT 223170, 31427, 'lair_wave_size', '2'
    UNION ALL SELECT 223171, 31427, 'lair_passive_waves', '3'
    UNION ALL SELECT 223172, 31427, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 223173, 31427, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 223174, 31427, 'lair_sight', '16'
    UNION ALL SELECT 223175, 31427, 'creature_xp', '0'
    UNION ALL SELECT 223176, 31427, 'creature_health', '1000'
    UNION ALL SELECT 223177, 31427, 'creature_strength', '1000'
    UNION ALL SELECT 223178, 31427, 'creature_constitution', '1000'
    UNION ALL SELECT 223179, 31428, 'lair_cell', '733398'
    UNION ALL SELECT 223180, 31428, 'lair_slot_positions', '56.2,-68.4,-43.5;54.2,-68.2,-42.5'
    UNION ALL SELECT 223181, 31428, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 223182, 31428, 'lair_fix_position', '1'
    UNION ALL SELECT 223183, 31428, 'lair_invisible', '1'
    UNION ALL SELECT 223184, 31428, 'lair_wave_size', '2'
    UNION ALL SELECT 223185, 31428, 'lair_passive_waves', '3'
    UNION ALL SELECT 223186, 31428, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 223187, 31428, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 223188, 31428, 'lair_sight', '16'
    UNION ALL SELECT 223189, 31428, 'creature_xp', '0'
    UNION ALL SELECT 223190, 31428, 'creature_health', '1000'
    UNION ALL SELECT 223191, 31428, 'creature_strength', '1000'
    UNION ALL SELECT 223192, 31428, 'creature_constitution', '1000'
    UNION ALL SELECT 223193, 31429, 'lair_cell', '733398'
    UNION ALL SELECT 223194, 31429, 'lair_slot_positions', '24.2,-42.3,-69.5;24.2,-42.5,-67.5'
    UNION ALL SELECT 223195, 31429, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 223196, 31429, 'lair_fix_position', '1'
    UNION ALL SELECT 223197, 31429, 'lair_invisible', '1'
    UNION ALL SELECT 223198, 31429, 'lair_wave_size', '2'
    UNION ALL SELECT 223199, 31429, 'lair_passive_waves', '3'
    UNION ALL SELECT 223200, 31429, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 223201, 31429, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 223202, 31429, 'lair_sight', '16'
    UNION ALL SELECT 223203, 31429, 'creature_xp', '0'
    UNION ALL SELECT 223204, 31429, 'creature_health', '1000'
    UNION ALL SELECT 223205, 31429, 'creature_strength', '1000'
    UNION ALL SELECT 223206, 31429, 'creature_constitution', '1000'
    UNION ALL SELECT 223207, 31430, 'lair_cell', '733399'
    UNION ALL SELECT 223208, 31430, 'lair_slot_positions', '87.4,-62.8,-20.7;89.4,-62.5,-19.7'
    UNION ALL SELECT 223209, 31430, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 223210, 31430, 'lair_fix_position', '1'
    UNION ALL SELECT 223211, 31430, 'lair_invisible', '1'
    UNION ALL SELECT 223212, 31430, 'lair_wave_size', '2'
    UNION ALL SELECT 223213, 31430, 'lair_passive_waves', '3'
    UNION ALL SELECT 223214, 31430, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 223215, 31430, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 223216, 31430, 'lair_sight', '16'
    UNION ALL SELECT 223217, 31430, 'creature_xp', '0'
    UNION ALL SELECT 223218, 31430, 'creature_health', '1000'
    UNION ALL SELECT 223219, 31430, 'creature_strength', '1000'
    UNION ALL SELECT 223220, 31430, 'creature_constitution', '1000'
    UNION ALL SELECT 223221, 31431, 'lair_cell', '733399'
    UNION ALL SELECT 223222, 31431, 'lair_slot_positions', '73.4,-73.0,-48.7;73.4,-73.9,-50.7'
    UNION ALL SELECT 223223, 31431, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 223224, 31431, 'lair_fix_position', '1'
    UNION ALL SELECT 223225, 31431, 'lair_invisible', '1'
    UNION ALL SELECT 223226, 31431, 'lair_wave_size', '2'
    UNION ALL SELECT 223227, 31431, 'lair_passive_waves', '3'
    UNION ALL SELECT 223228, 31431, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 223229, 31431, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 223230, 31431, 'lair_sight', '16'
    UNION ALL SELECT 223231, 31431, 'creature_xp', '0'
    UNION ALL SELECT 223232, 31431, 'creature_health', '1000'
    UNION ALL SELECT 223233, 31431, 'creature_strength', '1000'
    UNION ALL SELECT 223234, 31431, 'creature_constitution', '1000'
    UNION ALL SELECT 223235, 31432, 'lair_cell', '733400'
    UNION ALL SELECT 223236, 31432, 'lair_slot_positions', '82.4,-76.1,-60.4;84.4,-76.3,-60.4'
    UNION ALL SELECT 223237, 31432, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 223238, 31432, 'lair_fix_position', '1'
    UNION ALL SELECT 223239, 31432, 'lair_invisible', '1'
    UNION ALL SELECT 223240, 31432, 'lair_wave_size', '2'
    UNION ALL SELECT 223241, 31432, 'lair_passive_waves', '3'
    UNION ALL SELECT 223242, 31432, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 223243, 31432, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 223244, 31432, 'lair_sight', '16'
    UNION ALL SELECT 223245, 31432, 'creature_xp', '0'
    UNION ALL SELECT 223246, 31432, 'creature_health', '1000'
    UNION ALL SELECT 223247, 31432, 'creature_strength', '1000'
    UNION ALL SELECT 223248, 31432, 'creature_constitution', '1000'
    UNION ALL SELECT 223249, 31433, 'lair_cell', '733400'
    UNION ALL SELECT 223250, 31433, 'lair_slot_positions', '61.4,-76.7,-87.4;62.4,-76.5,-85.4'
    UNION ALL SELECT 223251, 31433, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 223252, 31433, 'lair_fix_position', '1'
    UNION ALL SELECT 223253, 31433, 'lair_invisible', '1'
    UNION ALL SELECT 223254, 31433, 'lair_wave_size', '2'
    UNION ALL SELECT 223255, 31433, 'lair_passive_waves', '3'
    UNION ALL SELECT 223256, 31433, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 223257, 31433, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 223258, 31433, 'lair_sight', '16'
    UNION ALL SELECT 223259, 31433, 'creature_xp', '0'
    UNION ALL SELECT 223260, 31433, 'creature_health', '1000'
    UNION ALL SELECT 223261, 31433, 'creature_strength', '1000'
    UNION ALL SELECT 223262, 31433, 'creature_constitution', '1000'
    UNION ALL SELECT 223263, 31434, 'lair_cell', '733401'
    UNION ALL SELECT 223264, 31434, 'lair_slot_positions', '92.9,-46.8,-114.2;91.9,-46.8,-112.2'
    UNION ALL SELECT 223265, 31434, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 223266, 31434, 'lair_fix_position', '1'
    UNION ALL SELECT 223267, 31434, 'lair_invisible', '1'
    UNION ALL SELECT 223268, 31434, 'lair_wave_size', '2'
    UNION ALL SELECT 223269, 31434, 'lair_passive_waves', '3'
    UNION ALL SELECT 223270, 31434, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 223271, 31434, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 223272, 31434, 'lair_sight', '16'
    UNION ALL SELECT 223273, 31434, 'creature_xp', '0'
    UNION ALL SELECT 223274, 31434, 'creature_health', '1000'
    UNION ALL SELECT 223275, 31434, 'creature_strength', '1000'
    UNION ALL SELECT 223276, 31434, 'creature_constitution', '1000'
    UNION ALL SELECT 223277, 31435, 'lair_cell', '733402'
    UNION ALL SELECT 223278, 31435, 'lair_slot_positions', '51.8,-76.3,-95.9;51.8,-76.8,-93.9'
    UNION ALL SELECT 223279, 31435, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 223280, 31435, 'lair_fix_position', '1'
    UNION ALL SELECT 223281, 31435, 'lair_invisible', '1'
    UNION ALL SELECT 223282, 31435, 'lair_wave_size', '2'
    UNION ALL SELECT 223283, 31435, 'lair_passive_waves', '3'
    UNION ALL SELECT 223284, 31435, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 223285, 31435, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 223286, 31435, 'lair_sight', '16'
    UNION ALL SELECT 223287, 31435, 'creature_xp', '0'
    UNION ALL SELECT 223288, 31435, 'creature_health', '1000'
    UNION ALL SELECT 223289, 31435, 'creature_strength', '1000'
    UNION ALL SELECT 223290, 31435, 'creature_constitution', '1000'
    UNION ALL SELECT 223291, 31436, 'lair_cell', '733403'
    UNION ALL SELECT 223292, 31436, 'lair_slot_positions', '88.3,-67.0,-140.0;90.3,-66.8,-141.0'
    UNION ALL SELECT 223293, 31436, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 223294, 31436, 'lair_fix_position', '1'
    UNION ALL SELECT 223295, 31436, 'lair_invisible', '1'
    UNION ALL SELECT 223296, 31436, 'lair_wave_size', '2'
    UNION ALL SELECT 223297, 31436, 'lair_passive_waves', '3'
    UNION ALL SELECT 223298, 31436, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 223299, 31436, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 223300, 31436, 'lair_sight', '16'
    UNION ALL SELECT 223301, 31436, 'creature_xp', '0'
    UNION ALL SELECT 223302, 31436, 'creature_health', '1000'
    UNION ALL SELECT 223303, 31436, 'creature_strength', '1000'
    UNION ALL SELECT 223304, 31436, 'creature_constitution', '1000'
    UNION ALL SELECT 223305, 31437, 'lair_cell', '733404'
    UNION ALL SELECT 223306, 31437, 'lair_slot_positions', '152.1,-66.6,-119.3;150.1,-66.8,-118.3'
    UNION ALL SELECT 223307, 31437, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 223308, 31437, 'lair_fix_position', '1'
    UNION ALL SELECT 223309, 31437, 'lair_invisible', '1'
    UNION ALL SELECT 223310, 31437, 'lair_wave_size', '2'
    UNION ALL SELECT 223311, 31437, 'lair_passive_waves', '3'
    UNION ALL SELECT 223312, 31437, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 223313, 31437, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 223314, 31437, 'lair_sight', '16'
    UNION ALL SELECT 223315, 31437, 'creature_xp', '0'
    UNION ALL SELECT 223316, 31437, 'creature_health', '1000'
    UNION ALL SELECT 223317, 31437, 'creature_strength', '1000'
    UNION ALL SELECT 223318, 31437, 'creature_constitution', '1000'
    UNION ALL SELECT 223319, 31438, 'lair_cell', '733404'
    UNION ALL SELECT 223320, 31438, 'lair_slot_positions', '113.1,-67.2,-87.3;111.1,-67.1,-87.3'
    UNION ALL SELECT 223321, 31438, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 223322, 31438, 'lair_fix_position', '1'
    UNION ALL SELECT 223323, 31438, 'lair_invisible', '1'
    UNION ALL SELECT 223324, 31438, 'lair_wave_size', '2'
    UNION ALL SELECT 223325, 31438, 'lair_passive_waves', '3'
    UNION ALL SELECT 223326, 31438, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 223327, 31438, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 223328, 31438, 'lair_sight', '16'
    UNION ALL SELECT 223329, 31438, 'creature_xp', '0'
    UNION ALL SELECT 223330, 31438, 'creature_health', '1000'
    UNION ALL SELECT 223331, 31438, 'creature_strength', '1000'
    UNION ALL SELECT 223332, 31438, 'creature_constitution', '1000'
    UNION ALL SELECT 223333, 31439, 'lair_cell', '733405'
    UNION ALL SELECT 223334, 31439, 'lair_slot_positions', '195.2,-66.8,-106.1'
    UNION ALL SELECT 223335, 31439, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 223336, 31439, 'lair_fix_position', '1'
    UNION ALL SELECT 223337, 31439, 'lair_invisible', '1'
    UNION ALL SELECT 223338, 31439, 'lair_wave_size', '1'
    UNION ALL SELECT 223339, 31439, 'lair_passive_waves', '3'
    UNION ALL SELECT 223340, 31439, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 223341, 31439, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 223342, 31439, 'lair_sight', '16'
    UNION ALL SELECT 223343, 31439, 'creature_xp', '0'
    UNION ALL SELECT 223344, 31439, 'creature_health', '1000'
    UNION ALL SELECT 223345, 31439, 'creature_strength', '1000'
    UNION ALL SELECT 223346, 31439, 'creature_constitution', '1000'
    UNION ALL SELECT 223347, 31440, 'lair_cell', '733405'
    UNION ALL SELECT 223348, 31440, 'lair_slot_positions', '184.2,-65.7,-102.1'
    UNION ALL SELECT 223349, 31440, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 223350, 31440, 'lair_fix_position', '1'
    UNION ALL SELECT 223351, 31440, 'lair_invisible', '1'
    UNION ALL SELECT 223352, 31440, 'lair_wave_size', '1'
    UNION ALL SELECT 223353, 31440, 'lair_passive_waves', '3'
    UNION ALL SELECT 223354, 31440, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 223355, 31440, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 223356, 31440, 'lair_sight', '16'
    UNION ALL SELECT 223357, 31440, 'creature_xp', '0'
    UNION ALL SELECT 223358, 31440, 'creature_health', '1000'
    UNION ALL SELECT 223359, 31440, 'creature_strength', '1000'
    UNION ALL SELECT 223360, 31440, 'creature_constitution', '1000'
    UNION ALL SELECT 223361, 31441, 'lair_cell', '733405'
    UNION ALL SELECT 223362, 31441, 'lair_slot_positions', '193.2,-66.3,-95.1;193.2,-66.6,-97.1'
    UNION ALL SELECT 223363, 31441, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 223364, 31441, 'lair_fix_position', '1'
    UNION ALL SELECT 223365, 31441, 'lair_invisible', '1'
    UNION ALL SELECT 223366, 31441, 'lair_wave_size', '2'
    UNION ALL SELECT 223367, 31441, 'lair_passive_waves', '3'
    UNION ALL SELECT 223368, 31441, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 223369, 31441, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 223370, 31441, 'lair_sight', '16'
    UNION ALL SELECT 223371, 31441, 'creature_xp', '0'
    UNION ALL SELECT 223372, 31441, 'creature_health', '1000'
    UNION ALL SELECT 223373, 31441, 'creature_strength', '1000'
    UNION ALL SELECT 223374, 31441, 'creature_constitution', '1000'
    UNION ALL SELECT 223375, 31442, 'lair_cell', '733406'
    UNION ALL SELECT 223376, 31442, 'lair_slot_positions', '51.1,-51.4,-82.4;51.1,-50.9,-80.4'
    UNION ALL SELECT 223377, 31442, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 223378, 31442, 'lair_fix_position', '1'
    UNION ALL SELECT 223379, 31442, 'lair_invisible', '1'
    UNION ALL SELECT 223380, 31442, 'lair_wave_size', '2'
    UNION ALL SELECT 223381, 31442, 'lair_passive_waves', '3'
    UNION ALL SELECT 223382, 31442, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 223383, 31442, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 223384, 31442, 'lair_sight', '16'
    UNION ALL SELECT 223385, 31442, 'creature_xp', '0'
    UNION ALL SELECT 223386, 31442, 'creature_health', '1000'
    UNION ALL SELECT 223387, 31442, 'creature_strength', '1000'
    UNION ALL SELECT 223388, 31442, 'creature_constitution', '1000'
    UNION ALL SELECT 223389, 31443, 'lair_cell', '733407'
    UNION ALL SELECT 223390, 31443, 'lair_slot_positions', '74.2,-46.3,-142.4;74.2,-46.1,-140.4'
    UNION ALL SELECT 223391, 31443, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 223392, 31443, 'lair_fix_position', '1'
    UNION ALL SELECT 223393, 31443, 'lair_invisible', '1'
    UNION ALL SELECT 223394, 31443, 'lair_wave_size', '2'
    UNION ALL SELECT 223395, 31443, 'lair_passive_waves', '3'
    UNION ALL SELECT 223396, 31443, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 223397, 31443, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 223398, 31443, 'lair_sight', '16'
    UNION ALL SELECT 223399, 31443, 'creature_xp', '0'
    UNION ALL SELECT 223400, 31443, 'creature_health', '1000'
    UNION ALL SELECT 223401, 31443, 'creature_strength', '1000'
    UNION ALL SELECT 223402, 31443, 'creature_constitution', '1000'
  ) v INNER JOIN attributes a ON (a.name = v.name);

SET FOREIGN_KEY_CHECKS = @park_checks;

-- lok: droid_cave
-- who stands where: reconstructed
-- the old keys of these tables point to tables that nothing fills any more (docs/SPAWNS.md)
SET @park_checks = @@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS = 0;

INSERT IGNORE INTO creature_groups (id, creature_group_id, creature_id) VALUES
  (31444, 31444, 25213),
  (31445, 31445, 25213),
  (31446, 31445, 19538),
  (31447, 31446, 25213),
  (31448, 31447, 19538),
  (31449, 31448, 25214),
  (31450, 31449, 25214),
  (31451, 31449, 25213),
  (31452, 31450, 19538),
  (31453, 31451, 25214);

INSERT IGNORE INTO lair_templates (id, lair_object_string, stf_name, stf_file, stf_detail_name, stf_detail_file) VALUES
  (31444, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31445, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31446, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31447, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31448, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31449, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31450, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31451, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31452, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31453, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31454, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31455, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31456, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31457, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31458, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31459, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31460, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31461, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31462, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31463, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31464, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31465, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31466, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31467, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31468, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31469, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31470, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31471, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31472, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31473, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31474, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31475, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31476, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31477, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31478, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31479, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', '');

INSERT IGNORE INTO lairs (id, creature_spawn_region, family, faction, lair_template, creature_group, count, spawn_x, spawn_y, spawn_z, spawn_dir_Y, spawn_dir_W) VALUES
  (31444, 806, 9, 1, 31444, 31444, 1, -11.2, -30.6, -46.1, 1, 0),
  (31445, 806, 9, 1, 31445, 31445, 1, -51.6, -29.9, -42.4, 1, 0),
  (31446, 806, 9, 1, 31446, 31446, 1, -65.4, -45.3, -19.2, 1, 0),
  (31447, 806, 9, 1, 31447, 31447, 1, -65.2, -30.6, -45.9, 1, 0),
  (31448, 806, 9, 1, 31448, 31445, 1, -78.2, -47.1, -70.9, 1, 0),
  (31449, 806, 9, 1, 31449, 31446, 1, -137.6, -49.4, -56.9, 1, 0),
  (31450, 806, 9, 1, 31450, 31447, 1, -87.6, -48.2, -65.9, 1, 0),
  (31451, 806, 9, 1, 31451, 31445, 1, -72.4, -34.6, -88.9, 1, 0),
  (31452, 806, 9, 1, 31452, 31448, 1, -160.8, -50.0, -39.9, 1, 0),
  (31453, 806, 9, 1, 31453, 31449, 1, -101.0, -38.8, -119.8, 1, 0),
  (31454, 806, 9, 1, 31454, 31447, 1, -71.0, -38.1, -108.8, 1, 0),
  (31455, 806, 9, 1, 31455, 31448, 1, -90.0, -71.5, -104.8, 1, 0),
  (31456, 806, 9, 1, 31456, 31449, 1, -164.2, -49.9, -74.7, 1, 0),
  (31457, 806, 9, 1, 31457, 31447, 1, -107.4, -39.1, -83.9, 1, 0),
  (31458, 806, 9, 1, 31458, 31448, 1, -143.4, -53.9, -90.9, 1, 0),
  (31459, 806, 9, 1, 31459, 31450, 1, -144.8, -53.4, -113.6, 1, 0),
  (31460, 806, 9, 1, 31460, 31451, 1, -143.8, -53.8, -102.6, 1, 0),
  (31461, 806, 9, 1, 31461, 31449, 1, -80.0, -57.9, -43.2, 1, 0),
  (31462, 806, 9, 1, 31462, 31447, 1, -109.1, -58.1, -29.5, 1, 0),
  (31463, 806, 9, 1, 31463, 31448, 1, -111.5, -44.1, -10.1, 1, 0),
  (31464, 806, 9, 1, 31464, 31449, 1, -135.4, -57.5, -24.9, 1, 0),
  (31465, 806, 9, 1, 31465, 31450, 1, 18.9, -28.1, -40.9, 1, 0),
  (31466, 806, 9, 1, 31466, 31446, 1, 1.9, -67.4, -72.5, 1, 0),
  (31467, 806, 9, 1, 31467, 31447, 1, -26.4, -35.3, -63.9, 1, 0),
  (31468, 806, 9, 1, 31468, 31445, 1, -53.1, -49.6, -103.5, 1, 0),
  (31469, 806, 9, 1, 31469, 31446, 1, -11.1, -43.7, -96.5, 1, 0),
  (31470, 806, 9, 1, 31470, 31447, 1, -131.3, -58.3, -127.9, 1, 0),
  (31471, 806, 9, 1, 31471, 31448, 1, -105.4, -67.0, -135.8, 1, 0),
  (31472, 806, 9, 1, 31472, 31449, 1, -47.8, -70.0, -118.5, 1, 0),
  (31473, 806, 9, 1, 31473, 31447, 1, 8.0, -67.1, -80.6, 1, 0),
  (31474, 806, 9, 1, 31474, 31445, 1, 33.0, -67.1, -90.2, 1, 0),
  (31475, 806, 9, 1, 31475, 31446, 1, 48.0, -67.1, -68.2, 1, 0),
  (31476, 806, 9, 1, 31476, 31447, 1, -52.2, -66.3, -157.6, 1, 0),
  (31477, 806, 9, 1, 31477, 31448, 1, -82.2, -65.7, -196.6, 1, 0),
  (31478, 806, 9, 1, 31478, 31449, 1, -85.2, -66.2, -160.6, 1, 0),
  (31479, 806, 9, 1, 31479, 31447, 1, -64.0, -66.3, -237.9, 1, 0);

INSERT IGNORE INTO lair_attributes (id, lair_id, attribute_id, value, `order`)
  SELECT v.line, v.lair, a.id, v.value, 0 FROM (
    SELECT 223403 AS line, 31444 AS lair, 'lair_cell' AS name, '568958' AS value
    UNION ALL SELECT 223404, 31444, 'lair_slot_positions', '-11.2,-30.6,-46.1'
    UNION ALL SELECT 223405, 31444, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 223406, 31444, 'lair_fix_position', '1'
    UNION ALL SELECT 223407, 31444, 'lair_invisible', '1'
    UNION ALL SELECT 223408, 31444, 'lair_wave_size', '1'
    UNION ALL SELECT 223409, 31444, 'lair_passive_waves', '3'
    UNION ALL SELECT 223410, 31444, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 223411, 31444, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 223412, 31444, 'lair_sight', '16'
    UNION ALL SELECT 223413, 31444, 'creature_xp', '0'
    UNION ALL SELECT 223414, 31444, 'creature_health', '1000'
    UNION ALL SELECT 223415, 31444, 'creature_strength', '1000'
    UNION ALL SELECT 223416, 31444, 'creature_constitution', '1000'
    UNION ALL SELECT 223417, 31445, 'lair_cell', '568959'
    UNION ALL SELECT 223418, 31445, 'lair_slot_positions', '-51.6,-29.9,-42.4;-48.6,-30.1,-42.4'
    UNION ALL SELECT 223419, 31445, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 223420, 31445, 'lair_fix_position', '1'
    UNION ALL SELECT 223421, 31445, 'lair_invisible', '1'
    UNION ALL SELECT 223422, 31445, 'lair_wave_size', '2'
    UNION ALL SELECT 223423, 31445, 'lair_passive_waves', '3'
    UNION ALL SELECT 223424, 31445, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 223425, 31445, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 223426, 31445, 'lair_sight', '16'
    UNION ALL SELECT 223427, 31445, 'creature_xp', '0'
    UNION ALL SELECT 223428, 31445, 'creature_health', '1000'
    UNION ALL SELECT 223429, 31445, 'creature_strength', '1000'
    UNION ALL SELECT 223430, 31445, 'creature_constitution', '1000'
    UNION ALL SELECT 223431, 31446, 'lair_cell', '568960'
    UNION ALL SELECT 223432, 31446, 'lair_slot_positions', '-65.4,-45.3,-19.2;-62.4,-44.2,-19.2'
    UNION ALL SELECT 223433, 31446, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 223434, 31446, 'lair_fix_position', '1'
    UNION ALL SELECT 223435, 31446, 'lair_invisible', '1'
    UNION ALL SELECT 223436, 31446, 'lair_wave_size', '2'
    UNION ALL SELECT 223437, 31446, 'lair_passive_waves', '3'
    UNION ALL SELECT 223438, 31446, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 223439, 31446, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 223440, 31446, 'lair_sight', '16'
    UNION ALL SELECT 223441, 31446, 'creature_xp', '0'
    UNION ALL SELECT 223442, 31446, 'creature_health', '1000'
    UNION ALL SELECT 223443, 31446, 'creature_strength', '1000'
    UNION ALL SELECT 223444, 31446, 'creature_constitution', '1000'
    UNION ALL SELECT 223445, 31447, 'lair_cell', '568961'
    UNION ALL SELECT 223446, 31447, 'lair_slot_positions', '-65.2,-30.6,-45.9;-67.2,-30.6,-45.9'
    UNION ALL SELECT 223447, 31447, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 223448, 31447, 'lair_fix_position', '1'
    UNION ALL SELECT 223449, 31447, 'lair_invisible', '1'
    UNION ALL SELECT 223450, 31447, 'lair_wave_size', '2'
    UNION ALL SELECT 223451, 31447, 'lair_passive_waves', '3'
    UNION ALL SELECT 223452, 31447, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 223453, 31447, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 223454, 31447, 'lair_sight', '16'
    UNION ALL SELECT 223455, 31447, 'creature_xp', '0'
    UNION ALL SELECT 223456, 31447, 'creature_health', '1000'
    UNION ALL SELECT 223457, 31447, 'creature_strength', '1000'
    UNION ALL SELECT 223458, 31447, 'creature_constitution', '1000'
    UNION ALL SELECT 223459, 31448, 'lair_cell', '568961'
    UNION ALL SELECT 223460, 31448, 'lair_slot_positions', '-78.2,-47.1,-70.9;-75.2,-47.2,-69.9'
    UNION ALL SELECT 223461, 31448, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 223462, 31448, 'lair_fix_position', '1'
    UNION ALL SELECT 223463, 31448, 'lair_invisible', '1'
    UNION ALL SELECT 223464, 31448, 'lair_wave_size', '2'
    UNION ALL SELECT 223465, 31448, 'lair_passive_waves', '3'
    UNION ALL SELECT 223466, 31448, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 223467, 31448, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 223468, 31448, 'lair_sight', '16'
    UNION ALL SELECT 223469, 31448, 'creature_xp', '0'
    UNION ALL SELECT 223470, 31448, 'creature_health', '1000'
    UNION ALL SELECT 223471, 31448, 'creature_strength', '1000'
    UNION ALL SELECT 223472, 31448, 'creature_constitution', '1000'
    UNION ALL SELECT 223473, 31449, 'lair_cell', '568962'
    UNION ALL SELECT 223474, 31449, 'lair_slot_positions', '-137.6,-49.4,-56.9;-134.6,-49.7,-56.9'
    UNION ALL SELECT 223475, 31449, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 223476, 31449, 'lair_fix_position', '1'
    UNION ALL SELECT 223477, 31449, 'lair_invisible', '1'
    UNION ALL SELECT 223478, 31449, 'lair_wave_size', '2'
    UNION ALL SELECT 223479, 31449, 'lair_passive_waves', '3'
    UNION ALL SELECT 223480, 31449, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 223481, 31449, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 223482, 31449, 'lair_sight', '16'
    UNION ALL SELECT 223483, 31449, 'creature_xp', '0'
    UNION ALL SELECT 223484, 31449, 'creature_health', '1000'
    UNION ALL SELECT 223485, 31449, 'creature_strength', '1000'
    UNION ALL SELECT 223486, 31449, 'creature_constitution', '1000'
    UNION ALL SELECT 223487, 31450, 'lair_cell', '568962'
    UNION ALL SELECT 223488, 31450, 'lair_slot_positions', '-87.6,-48.2,-65.9;-87.6,-48.7,-63.9'
    UNION ALL SELECT 223489, 31450, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 223490, 31450, 'lair_fix_position', '1'
    UNION ALL SELECT 223491, 31450, 'lair_invisible', '1'
    UNION ALL SELECT 223492, 31450, 'lair_wave_size', '2'
    UNION ALL SELECT 223493, 31450, 'lair_passive_waves', '3'
    UNION ALL SELECT 223494, 31450, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 223495, 31450, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 223496, 31450, 'lair_sight', '16'
    UNION ALL SELECT 223497, 31450, 'creature_xp', '0'
    UNION ALL SELECT 223498, 31450, 'creature_health', '1000'
    UNION ALL SELECT 223499, 31450, 'creature_strength', '1000'
    UNION ALL SELECT 223500, 31450, 'creature_constitution', '1000'
    UNION ALL SELECT 223501, 31451, 'lair_cell', '568963'
    UNION ALL SELECT 223502, 31451, 'lair_slot_positions', '-72.4,-34.6,-88.9;-70.4,-33.4,-86.9'
    UNION ALL SELECT 223503, 31451, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 223504, 31451, 'lair_fix_position', '1'
    UNION ALL SELECT 223505, 31451, 'lair_invisible', '1'
    UNION ALL SELECT 223506, 31451, 'lair_wave_size', '2'
    UNION ALL SELECT 223507, 31451, 'lair_passive_waves', '3'
    UNION ALL SELECT 223508, 31451, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 223509, 31451, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 223510, 31451, 'lair_sight', '16'
    UNION ALL SELECT 223511, 31451, 'creature_xp', '0'
    UNION ALL SELECT 223512, 31451, 'creature_health', '1000'
    UNION ALL SELECT 223513, 31451, 'creature_strength', '1000'
    UNION ALL SELECT 223514, 31451, 'creature_constitution', '1000'
    UNION ALL SELECT 223515, 31452, 'lair_cell', '568964'
    UNION ALL SELECT 223516, 31452, 'lair_slot_positions', '-160.8,-50.0,-39.9'
    UNION ALL SELECT 223517, 31452, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 223518, 31452, 'lair_fix_position', '1'
    UNION ALL SELECT 223519, 31452, 'lair_invisible', '1'
    UNION ALL SELECT 223520, 31452, 'lair_wave_size', '1'
    UNION ALL SELECT 223521, 31452, 'lair_passive_waves', '3'
    UNION ALL SELECT 223522, 31452, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 223523, 31452, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 223524, 31452, 'lair_sight', '16'
    UNION ALL SELECT 223525, 31452, 'creature_xp', '0'
    UNION ALL SELECT 223526, 31452, 'creature_health', '1000'
    UNION ALL SELECT 223527, 31452, 'creature_strength', '1000'
    UNION ALL SELECT 223528, 31452, 'creature_constitution', '1000'
    UNION ALL SELECT 223529, 31453, 'lair_cell', '568965'
    UNION ALL SELECT 223530, 31453, 'lair_slot_positions', '-101.0,-38.8,-119.8;-102.0,-39.4,-116.8'
    UNION ALL SELECT 223531, 31453, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 223532, 31453, 'lair_fix_position', '1'
    UNION ALL SELECT 223533, 31453, 'lair_invisible', '1'
    UNION ALL SELECT 223534, 31453, 'lair_wave_size', '2'
    UNION ALL SELECT 223535, 31453, 'lair_passive_waves', '3'
    UNION ALL SELECT 223536, 31453, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 223537, 31453, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 223538, 31453, 'lair_sight', '16'
    UNION ALL SELECT 223539, 31453, 'creature_xp', '0'
    UNION ALL SELECT 223540, 31453, 'creature_health', '1000'
    UNION ALL SELECT 223541, 31453, 'creature_strength', '1000'
    UNION ALL SELECT 223542, 31453, 'creature_constitution', '1000'
    UNION ALL SELECT 223543, 31454, 'lair_cell', '568965'
    UNION ALL SELECT 223544, 31454, 'lair_slot_positions', '-71.0,-38.1,-108.8;-73.0,-38.3,-107.8'
    UNION ALL SELECT 223545, 31454, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 223546, 31454, 'lair_fix_position', '1'
    UNION ALL SELECT 223547, 31454, 'lair_invisible', '1'
    UNION ALL SELECT 223548, 31454, 'lair_wave_size', '2'
    UNION ALL SELECT 223549, 31454, 'lair_passive_waves', '3'
    UNION ALL SELECT 223550, 31454, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 223551, 31454, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 223552, 31454, 'lair_sight', '16'
    UNION ALL SELECT 223553, 31454, 'creature_xp', '0'
    UNION ALL SELECT 223554, 31454, 'creature_health', '1000'
    UNION ALL SELECT 223555, 31454, 'creature_strength', '1000'
    UNION ALL SELECT 223556, 31454, 'creature_constitution', '1000'
    UNION ALL SELECT 223557, 31455, 'lair_cell', '568965'
    UNION ALL SELECT 223558, 31455, 'lair_slot_positions', '-90.0,-71.5,-104.8'
    UNION ALL SELECT 223559, 31455, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 223560, 31455, 'lair_fix_position', '1'
    UNION ALL SELECT 223561, 31455, 'lair_invisible', '1'
    UNION ALL SELECT 223562, 31455, 'lair_wave_size', '1'
    UNION ALL SELECT 223563, 31455, 'lair_passive_waves', '3'
    UNION ALL SELECT 223564, 31455, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 223565, 31455, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 223566, 31455, 'lair_sight', '16'
    UNION ALL SELECT 223567, 31455, 'creature_xp', '0'
    UNION ALL SELECT 223568, 31455, 'creature_health', '1000'
    UNION ALL SELECT 223569, 31455, 'creature_strength', '1000'
    UNION ALL SELECT 223570, 31455, 'creature_constitution', '1000'
    UNION ALL SELECT 223571, 31456, 'lair_cell', '568966'
    UNION ALL SELECT 223572, 31456, 'lair_slot_positions', '-164.2,-49.9,-74.7;-166.2,-49.5,-76.7'
    UNION ALL SELECT 223573, 31456, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 223574, 31456, 'lair_fix_position', '1'
    UNION ALL SELECT 223575, 31456, 'lair_invisible', '1'
    UNION ALL SELECT 223576, 31456, 'lair_wave_size', '2'
    UNION ALL SELECT 223577, 31456, 'lair_passive_waves', '3'
    UNION ALL SELECT 223578, 31456, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 223579, 31456, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 223580, 31456, 'lair_sight', '16'
    UNION ALL SELECT 223581, 31456, 'creature_xp', '0'
    UNION ALL SELECT 223582, 31456, 'creature_health', '1000'
    UNION ALL SELECT 223583, 31456, 'creature_strength', '1000'
    UNION ALL SELECT 223584, 31456, 'creature_constitution', '1000'
    UNION ALL SELECT 223585, 31457, 'lair_cell', '568967'
    UNION ALL SELECT 223586, 31457, 'lair_slot_positions', '-107.4,-39.1,-83.9;-105.4,-38.9,-83.9'
    UNION ALL SELECT 223587, 31457, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 223588, 31457, 'lair_fix_position', '1'
    UNION ALL SELECT 223589, 31457, 'lair_invisible', '1'
    UNION ALL SELECT 223590, 31457, 'lair_wave_size', '2'
    UNION ALL SELECT 223591, 31457, 'lair_passive_waves', '3'
    UNION ALL SELECT 223592, 31457, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 223593, 31457, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 223594, 31457, 'lair_sight', '16'
    UNION ALL SELECT 223595, 31457, 'creature_xp', '0'
    UNION ALL SELECT 223596, 31457, 'creature_health', '1000'
    UNION ALL SELECT 223597, 31457, 'creature_strength', '1000'
    UNION ALL SELECT 223598, 31457, 'creature_constitution', '1000'
    UNION ALL SELECT 223599, 31458, 'lair_cell', '568967'
    UNION ALL SELECT 223600, 31458, 'lair_slot_positions', '-143.4,-53.9,-90.9'
    UNION ALL SELECT 223601, 31458, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 223602, 31458, 'lair_fix_position', '1'
    UNION ALL SELECT 223603, 31458, 'lair_invisible', '1'
    UNION ALL SELECT 223604, 31458, 'lair_wave_size', '1'
    UNION ALL SELECT 223605, 31458, 'lair_passive_waves', '3'
    UNION ALL SELECT 223606, 31458, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 223607, 31458, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 223608, 31458, 'lair_sight', '16'
    UNION ALL SELECT 223609, 31458, 'creature_xp', '0'
    UNION ALL SELECT 223610, 31458, 'creature_health', '1000'
    UNION ALL SELECT 223611, 31458, 'creature_strength', '1000'
    UNION ALL SELECT 223612, 31458, 'creature_constitution', '1000'
    UNION ALL SELECT 223613, 31459, 'lair_cell', '568968'
    UNION ALL SELECT 223614, 31459, 'lair_slot_positions', '-144.8,-53.4,-113.6'
    UNION ALL SELECT 223615, 31459, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 223616, 31459, 'lair_fix_position', '1'
    UNION ALL SELECT 223617, 31459, 'lair_invisible', '1'
    UNION ALL SELECT 223618, 31459, 'lair_wave_size', '1'
    UNION ALL SELECT 223619, 31459, 'lair_passive_waves', '3'
    UNION ALL SELECT 223620, 31459, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 223621, 31459, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 223622, 31459, 'lair_sight', '16'
    UNION ALL SELECT 223623, 31459, 'creature_xp', '0'
    UNION ALL SELECT 223624, 31459, 'creature_health', '1000'
    UNION ALL SELECT 223625, 31459, 'creature_strength', '1000'
    UNION ALL SELECT 223626, 31459, 'creature_constitution', '1000'
    UNION ALL SELECT 223627, 31460, 'lair_cell', '568968'
    UNION ALL SELECT 223628, 31460, 'lair_slot_positions', '-143.8,-53.8,-102.6;-144.8,-53.9,-99.6;-141.8,-54.1,-100.6'
    UNION ALL SELECT 223629, 31460, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 223630, 31460, 'lair_fix_position', '1'
    UNION ALL SELECT 223631, 31460, 'lair_invisible', '1'
    UNION ALL SELECT 223632, 31460, 'lair_wave_size', '3'
    UNION ALL SELECT 223633, 31460, 'lair_passive_waves', '3'
    UNION ALL SELECT 223634, 31460, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 223635, 31460, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 223636, 31460, 'lair_sight', '16'
    UNION ALL SELECT 223637, 31460, 'creature_xp', '0'
    UNION ALL SELECT 223638, 31460, 'creature_health', '1000'
    UNION ALL SELECT 223639, 31460, 'creature_strength', '1000'
    UNION ALL SELECT 223640, 31460, 'creature_constitution', '1000'
    UNION ALL SELECT 223641, 31461, 'lair_cell', '568970'
    UNION ALL SELECT 223642, 31461, 'lair_slot_positions', '-80.0,-57.9,-43.2;-80.0,-58.4,-46.2'
    UNION ALL SELECT 223643, 31461, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 223644, 31461, 'lair_fix_position', '1'
    UNION ALL SELECT 223645, 31461, 'lair_invisible', '1'
    UNION ALL SELECT 223646, 31461, 'lair_wave_size', '2'
    UNION ALL SELECT 223647, 31461, 'lair_passive_waves', '3'
    UNION ALL SELECT 223648, 31461, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 223649, 31461, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 223650, 31461, 'lair_sight', '16'
    UNION ALL SELECT 223651, 31461, 'creature_xp', '0'
    UNION ALL SELECT 223652, 31461, 'creature_health', '1000'
    UNION ALL SELECT 223653, 31461, 'creature_strength', '1000'
    UNION ALL SELECT 223654, 31461, 'creature_constitution', '1000'
    UNION ALL SELECT 223655, 31462, 'lair_cell', '568972'
    UNION ALL SELECT 223656, 31462, 'lair_slot_positions', '-109.1,-58.1,-29.5;-110.1,-58.1,-27.5'
    UNION ALL SELECT 223657, 31462, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 223658, 31462, 'lair_fix_position', '1'
    UNION ALL SELECT 223659, 31462, 'lair_invisible', '1'
    UNION ALL SELECT 223660, 31462, 'lair_wave_size', '2'
    UNION ALL SELECT 223661, 31462, 'lair_passive_waves', '3'
    UNION ALL SELECT 223662, 31462, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 223663, 31462, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 223664, 31462, 'lair_sight', '16'
    UNION ALL SELECT 223665, 31462, 'creature_xp', '0'
    UNION ALL SELECT 223666, 31462, 'creature_health', '1000'
    UNION ALL SELECT 223667, 31462, 'creature_strength', '1000'
    UNION ALL SELECT 223668, 31462, 'creature_constitution', '1000'
    UNION ALL SELECT 223669, 31463, 'lair_cell', '568973'
    UNION ALL SELECT 223670, 31463, 'lair_slot_positions', '-111.5,-44.1,-10.1'
    UNION ALL SELECT 223671, 31463, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 223672, 31463, 'lair_fix_position', '1'
    UNION ALL SELECT 223673, 31463, 'lair_invisible', '1'
    UNION ALL SELECT 223674, 31463, 'lair_wave_size', '1'
    UNION ALL SELECT 223675, 31463, 'lair_passive_waves', '3'
    UNION ALL SELECT 223676, 31463, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 223677, 31463, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 223678, 31463, 'lair_sight', '16'
    UNION ALL SELECT 223679, 31463, 'creature_xp', '0'
    UNION ALL SELECT 223680, 31463, 'creature_health', '1000'
    UNION ALL SELECT 223681, 31463, 'creature_strength', '1000'
    UNION ALL SELECT 223682, 31463, 'creature_constitution', '1000'
    UNION ALL SELECT 223683, 31464, 'lair_cell', '568974'
    UNION ALL SELECT 223684, 31464, 'lair_slot_positions', '-135.4,-57.5,-24.9;-132.4,-57.5,-24.9'
    UNION ALL SELECT 223685, 31464, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 223686, 31464, 'lair_fix_position', '1'
    UNION ALL SELECT 223687, 31464, 'lair_invisible', '1'
    UNION ALL SELECT 223688, 31464, 'lair_wave_size', '2'
    UNION ALL SELECT 223689, 31464, 'lair_passive_waves', '3'
    UNION ALL SELECT 223690, 31464, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 223691, 31464, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 223692, 31464, 'lair_sight', '16'
    UNION ALL SELECT 223693, 31464, 'creature_xp', '0'
    UNION ALL SELECT 223694, 31464, 'creature_health', '1000'
    UNION ALL SELECT 223695, 31464, 'creature_strength', '1000'
    UNION ALL SELECT 223696, 31464, 'creature_constitution', '1000'
    UNION ALL SELECT 223697, 31465, 'lair_cell', '568975'
    UNION ALL SELECT 223698, 31465, 'lair_slot_positions', '18.9,-28.1,-40.9'
    UNION ALL SELECT 223699, 31465, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 223700, 31465, 'lair_fix_position', '1'
    UNION ALL SELECT 223701, 31465, 'lair_invisible', '1'
    UNION ALL SELECT 223702, 31465, 'lair_wave_size', '1'
    UNION ALL SELECT 223703, 31465, 'lair_passive_waves', '3'
    UNION ALL SELECT 223704, 31465, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 223705, 31465, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 223706, 31465, 'lair_sight', '16'
    UNION ALL SELECT 223707, 31465, 'creature_xp', '0'
    UNION ALL SELECT 223708, 31465, 'creature_health', '1000'
    UNION ALL SELECT 223709, 31465, 'creature_strength', '1000'
    UNION ALL SELECT 223710, 31465, 'creature_constitution', '1000'
    UNION ALL SELECT 223711, 31466, 'lair_cell', '568976'
    UNION ALL SELECT 223712, 31466, 'lair_slot_positions', '1.9,-67.4,-72.5;-0.1,-67.2,-74.5'
    UNION ALL SELECT 223713, 31466, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 223714, 31466, 'lair_fix_position', '1'
    UNION ALL SELECT 223715, 31466, 'lair_invisible', '1'
    UNION ALL SELECT 223716, 31466, 'lair_wave_size', '2'
    UNION ALL SELECT 223717, 31466, 'lair_passive_waves', '3'
    UNION ALL SELECT 223718, 31466, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 223719, 31466, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 223720, 31466, 'lair_sight', '16'
    UNION ALL SELECT 223721, 31466, 'creature_xp', '0'
    UNION ALL SELECT 223722, 31466, 'creature_health', '1000'
    UNION ALL SELECT 223723, 31466, 'creature_strength', '1000'
    UNION ALL SELECT 223724, 31466, 'creature_constitution', '1000'
    UNION ALL SELECT 223725, 31467, 'lair_cell', '568977'
    UNION ALL SELECT 223726, 31467, 'lair_slot_positions', '-26.4,-35.3,-63.9;-26.4,-35.3,-65.9'
    UNION ALL SELECT 223727, 31467, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 223728, 31467, 'lair_fix_position', '1'
    UNION ALL SELECT 223729, 31467, 'lair_invisible', '1'
    UNION ALL SELECT 223730, 31467, 'lair_wave_size', '2'
    UNION ALL SELECT 223731, 31467, 'lair_passive_waves', '3'
    UNION ALL SELECT 223732, 31467, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 223733, 31467, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 223734, 31467, 'lair_sight', '16'
    UNION ALL SELECT 223735, 31467, 'creature_xp', '0'
    UNION ALL SELECT 223736, 31467, 'creature_health', '1000'
    UNION ALL SELECT 223737, 31467, 'creature_strength', '1000'
    UNION ALL SELECT 223738, 31467, 'creature_constitution', '1000'
    UNION ALL SELECT 223739, 31468, 'lair_cell', '568978'
    UNION ALL SELECT 223740, 31468, 'lair_slot_positions', '-53.1,-49.6,-103.5;-51.1,-49.2,-105.5'
    UNION ALL SELECT 223741, 31468, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 223742, 31468, 'lair_fix_position', '1'
    UNION ALL SELECT 223743, 31468, 'lair_invisible', '1'
    UNION ALL SELECT 223744, 31468, 'lair_wave_size', '2'
    UNION ALL SELECT 223745, 31468, 'lair_passive_waves', '3'
    UNION ALL SELECT 223746, 31468, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 223747, 31468, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 223748, 31468, 'lair_sight', '16'
    UNION ALL SELECT 223749, 31468, 'creature_xp', '0'
    UNION ALL SELECT 223750, 31468, 'creature_health', '1000'
    UNION ALL SELECT 223751, 31468, 'creature_strength', '1000'
    UNION ALL SELECT 223752, 31468, 'creature_constitution', '1000'
    UNION ALL SELECT 223753, 31469, 'lair_cell', '568978'
    UNION ALL SELECT 223754, 31469, 'lair_slot_positions', '-11.1,-43.7,-96.5;-9.1,-43.7,-94.5'
    UNION ALL SELECT 223755, 31469, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 223756, 31469, 'lair_fix_position', '1'
    UNION ALL SELECT 223757, 31469, 'lair_invisible', '1'
    UNION ALL SELECT 223758, 31469, 'lair_wave_size', '2'
    UNION ALL SELECT 223759, 31469, 'lair_passive_waves', '3'
    UNION ALL SELECT 223760, 31469, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 223761, 31469, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 223762, 31469, 'lair_sight', '16'
    UNION ALL SELECT 223763, 31469, 'creature_xp', '0'
    UNION ALL SELECT 223764, 31469, 'creature_health', '1000'
    UNION ALL SELECT 223765, 31469, 'creature_strength', '1000'
    UNION ALL SELECT 223766, 31469, 'creature_constitution', '1000'
    UNION ALL SELECT 223767, 31470, 'lair_cell', '568979'
    UNION ALL SELECT 223768, 31470, 'lair_slot_positions', '-131.3,-58.3,-127.9;-131.3,-59.0,-129.9'
    UNION ALL SELECT 223769, 31470, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 223770, 31470, 'lair_fix_position', '1'
    UNION ALL SELECT 223771, 31470, 'lair_invisible', '1'
    UNION ALL SELECT 223772, 31470, 'lair_wave_size', '2'
    UNION ALL SELECT 223773, 31470, 'lair_passive_waves', '3'
    UNION ALL SELECT 223774, 31470, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 223775, 31470, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 223776, 31470, 'lair_sight', '16'
    UNION ALL SELECT 223777, 31470, 'creature_xp', '0'
    UNION ALL SELECT 223778, 31470, 'creature_health', '1000'
    UNION ALL SELECT 223779, 31470, 'creature_strength', '1000'
    UNION ALL SELECT 223780, 31470, 'creature_constitution', '1000'
    UNION ALL SELECT 223781, 31471, 'lair_cell', '568980'
    UNION ALL SELECT 223782, 31471, 'lair_slot_positions', '-105.4,-67.0,-135.8'
    UNION ALL SELECT 223783, 31471, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 223784, 31471, 'lair_fix_position', '1'
    UNION ALL SELECT 223785, 31471, 'lair_invisible', '1'
    UNION ALL SELECT 223786, 31471, 'lair_wave_size', '1'
    UNION ALL SELECT 223787, 31471, 'lair_passive_waves', '3'
    UNION ALL SELECT 223788, 31471, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 223789, 31471, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 223790, 31471, 'lair_sight', '16'
    UNION ALL SELECT 223791, 31471, 'creature_xp', '0'
    UNION ALL SELECT 223792, 31471, 'creature_health', '1000'
    UNION ALL SELECT 223793, 31471, 'creature_strength', '1000'
    UNION ALL SELECT 223794, 31471, 'creature_constitution', '1000'
    UNION ALL SELECT 223795, 31472, 'lair_cell', '568981'
    UNION ALL SELECT 223796, 31472, 'lair_slot_positions', '-47.8,-70.0,-118.5;-46.8,-69.7,-121.5'
    UNION ALL SELECT 223797, 31472, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 223798, 31472, 'lair_fix_position', '1'
    UNION ALL SELECT 223799, 31472, 'lair_invisible', '1'
    UNION ALL SELECT 223800, 31472, 'lair_wave_size', '2'
    UNION ALL SELECT 223801, 31472, 'lair_passive_waves', '3'
    UNION ALL SELECT 223802, 31472, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 223803, 31472, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 223804, 31472, 'lair_sight', '16'
    UNION ALL SELECT 223805, 31472, 'creature_xp', '0'
    UNION ALL SELECT 223806, 31472, 'creature_health', '1000'
    UNION ALL SELECT 223807, 31472, 'creature_strength', '1000'
    UNION ALL SELECT 223808, 31472, 'creature_constitution', '1000'
    UNION ALL SELECT 223809, 31473, 'lair_cell', '568982'
    UNION ALL SELECT 223810, 31473, 'lair_slot_positions', '8.0,-67.1,-80.6;6.0,-67.2,-80.6'
    UNION ALL SELECT 223811, 31473, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 223812, 31473, 'lair_fix_position', '1'
    UNION ALL SELECT 223813, 31473, 'lair_invisible', '1'
    UNION ALL SELECT 223814, 31473, 'lair_wave_size', '2'
    UNION ALL SELECT 223815, 31473, 'lair_passive_waves', '3'
    UNION ALL SELECT 223816, 31473, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 223817, 31473, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 223818, 31473, 'lair_sight', '16'
    UNION ALL SELECT 223819, 31473, 'creature_xp', '0'
    UNION ALL SELECT 223820, 31473, 'creature_health', '1000'
    UNION ALL SELECT 223821, 31473, 'creature_strength', '1000'
    UNION ALL SELECT 223822, 31473, 'creature_constitution', '1000'
    UNION ALL SELECT 223823, 31474, 'lair_cell', '568983'
    UNION ALL SELECT 223824, 31474, 'lair_slot_positions', '33.0,-67.1,-90.2;31.0,-66.8,-88.2'
    UNION ALL SELECT 223825, 31474, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 223826, 31474, 'lair_fix_position', '1'
    UNION ALL SELECT 223827, 31474, 'lair_invisible', '1'
    UNION ALL SELECT 223828, 31474, 'lair_wave_size', '2'
    UNION ALL SELECT 223829, 31474, 'lair_passive_waves', '3'
    UNION ALL SELECT 223830, 31474, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 223831, 31474, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 223832, 31474, 'lair_sight', '16'
    UNION ALL SELECT 223833, 31474, 'creature_xp', '0'
    UNION ALL SELECT 223834, 31474, 'creature_health', '1000'
    UNION ALL SELECT 223835, 31474, 'creature_strength', '1000'
    UNION ALL SELECT 223836, 31474, 'creature_constitution', '1000'
    UNION ALL SELECT 223837, 31475, 'lair_cell', '568983'
    UNION ALL SELECT 223838, 31475, 'lair_slot_positions', '48.0,-67.1,-68.2;50.0,-67.0,-70.2'
    UNION ALL SELECT 223839, 31475, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 223840, 31475, 'lair_fix_position', '1'
    UNION ALL SELECT 223841, 31475, 'lair_invisible', '1'
    UNION ALL SELECT 223842, 31475, 'lair_wave_size', '2'
    UNION ALL SELECT 223843, 31475, 'lair_passive_waves', '3'
    UNION ALL SELECT 223844, 31475, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 223845, 31475, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 223846, 31475, 'lair_sight', '16'
    UNION ALL SELECT 223847, 31475, 'creature_xp', '0'
    UNION ALL SELECT 223848, 31475, 'creature_health', '1000'
    UNION ALL SELECT 223849, 31475, 'creature_strength', '1000'
    UNION ALL SELECT 223850, 31475, 'creature_constitution', '1000'
    UNION ALL SELECT 223851, 31476, 'lair_cell', '568984'
    UNION ALL SELECT 223852, 31476, 'lair_slot_positions', '-52.2,-66.3,-157.6;-50.2,-66.4,-157.6'
    UNION ALL SELECT 223853, 31476, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 223854, 31476, 'lair_fix_position', '1'
    UNION ALL SELECT 223855, 31476, 'lair_invisible', '1'
    UNION ALL SELECT 223856, 31476, 'lair_wave_size', '2'
    UNION ALL SELECT 223857, 31476, 'lair_passive_waves', '3'
    UNION ALL SELECT 223858, 31476, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 223859, 31476, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 223860, 31476, 'lair_sight', '16'
    UNION ALL SELECT 223861, 31476, 'creature_xp', '0'
    UNION ALL SELECT 223862, 31476, 'creature_health', '1000'
    UNION ALL SELECT 223863, 31476, 'creature_strength', '1000'
    UNION ALL SELECT 223864, 31476, 'creature_constitution', '1000'
    UNION ALL SELECT 223865, 31477, 'lair_cell', '568984'
    UNION ALL SELECT 223866, 31477, 'lair_slot_positions', '-82.2,-65.7,-196.6'
    UNION ALL SELECT 223867, 31477, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 223868, 31477, 'lair_fix_position', '1'
    UNION ALL SELECT 223869, 31477, 'lair_invisible', '1'
    UNION ALL SELECT 223870, 31477, 'lair_wave_size', '1'
    UNION ALL SELECT 223871, 31477, 'lair_passive_waves', '3'
    UNION ALL SELECT 223872, 31477, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 223873, 31477, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 223874, 31477, 'lair_sight', '16'
    UNION ALL SELECT 223875, 31477, 'creature_xp', '0'
    UNION ALL SELECT 223876, 31477, 'creature_health', '1000'
    UNION ALL SELECT 223877, 31477, 'creature_strength', '1000'
    UNION ALL SELECT 223878, 31477, 'creature_constitution', '1000'
    UNION ALL SELECT 223879, 31478, 'lair_cell', '568984'
    UNION ALL SELECT 223880, 31478, 'lair_slot_positions', '-85.2,-66.2,-160.6;-83.2,-65.8,-162.6'
    UNION ALL SELECT 223881, 31478, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 223882, 31478, 'lair_fix_position', '1'
    UNION ALL SELECT 223883, 31478, 'lair_invisible', '1'
    UNION ALL SELECT 223884, 31478, 'lair_wave_size', '2'
    UNION ALL SELECT 223885, 31478, 'lair_passive_waves', '3'
    UNION ALL SELECT 223886, 31478, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 223887, 31478, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 223888, 31478, 'lair_sight', '16'
    UNION ALL SELECT 223889, 31478, 'creature_xp', '0'
    UNION ALL SELECT 223890, 31478, 'creature_health', '1000'
    UNION ALL SELECT 223891, 31478, 'creature_strength', '1000'
    UNION ALL SELECT 223892, 31478, 'creature_constitution', '1000'
    UNION ALL SELECT 223893, 31479, 'lair_cell', '568985'
    UNION ALL SELECT 223894, 31479, 'lair_slot_positions', '-64.0,-66.3,-237.9;-66.0,-66.0,-237.9'
    UNION ALL SELECT 223895, 31479, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 223896, 31479, 'lair_fix_position', '1'
    UNION ALL SELECT 223897, 31479, 'lair_invisible', '1'
    UNION ALL SELECT 223898, 31479, 'lair_wave_size', '2'
    UNION ALL SELECT 223899, 31479, 'lair_passive_waves', '3'
    UNION ALL SELECT 223900, 31479, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 223901, 31479, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 223902, 31479, 'lair_sight', '16'
    UNION ALL SELECT 223903, 31479, 'creature_xp', '0'
    UNION ALL SELECT 223904, 31479, 'creature_health', '1000'
    UNION ALL SELECT 223905, 31479, 'creature_strength', '1000'
    UNION ALL SELECT 223906, 31479, 'creature_constitution', '1000'
  ) v INNER JOIN attributes a ON (a.name = v.name);

SET FOREIGN_KEY_CHECKS = @park_checks;

-- naboo: pirate_bunker, narglatch_cave, veermok_cave, weapons_research
-- who stands where: reconstructed
-- the old keys of these tables point to tables that nothing fills any more (docs/SPAWNS.md)
SET @park_checks = @@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS = 0;

INSERT IGNORE INTO creature_groups (id, creature_group_id, creature_id) VALUES
  (31480, 31480, 7617),
  (31481, 31481, 7617),
  (31482, 31482, 7617),
  (31483, 31482, 7618),
  (31484, 31483, 25748),
  (31485, 31484, 25747),
  (31486, 31485, 7618),
  (31487, 31486, 7618),
  (31488, 31486, 25746),
  (31489, 31487, 25747),
  (31490, 31487, 7617),
  (31491, 31487, 7618),
  (31492, 31488, 3625),
  (31493, 31489, 5621),
  (31494, 31490, 5621),
  (31495, 31491, 5622),
  (31496, 31491, 3625),
  (31497, 31492, 5622),
  (31498, 31492, 5621),
  (31499, 31493, 25749),
  (31500, 31493, 5621),
  (31501, 31494, 25751),
  (31502, 31495, 25750),
  (31503, 31496, 3639),
  (31504, 31497, 3639),
  (31505, 31498, 5630),
  (31506, 31499, 3639),
  (31507, 31499, 5630),
  (31508, 31500, 5630),
  (31509, 31500, 5629),
  (31510, 31501, 5629),
  (31511, 31502, 5612),
  (31512, 31503, 5601),
  (31513, 31504, 19542),
  (31514, 31505, 14001),
  (31515, 31506, 19539),
  (31516, 31506, 19542),
  (31517, 31507, 25215),
  (31518, 31507, 25216),
  (31519, 31507, 14001),
  (31520, 31508, 14001),
  (31521, 31508, 14002),
  (31522, 31509, 25215),
  (31523, 31509, 25216),
  (31524, 31510, 22425),
  (31525, 31511, 19525),
  (31526, 31512, 14002),
  (31527, 31513, 14001),
  (31528, 31514, 14001);

INSERT IGNORE INTO lair_templates (id, lair_object_string, stf_name, stf_file, stf_detail_name, stf_detail_file) VALUES
  (31480, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31481, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31482, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31483, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31484, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31485, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31486, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31487, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31488, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31489, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31490, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31491, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31492, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31493, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31494, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31495, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31496, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31497, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31498, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31499, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31500, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31501, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31502, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31503, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31504, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31505, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31506, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31507, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31508, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31509, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31510, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31511, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31512, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31513, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31514, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31515, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31516, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31517, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31518, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31519, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31520, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31521, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31522, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31523, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31524, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31525, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31526, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31527, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31528, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31529, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31530, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31531, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31532, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31533, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31534, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31535, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31536, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31537, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31538, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31539, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31540, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31541, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31542, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31543, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31544, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31545, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31546, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31547, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31548, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31549, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31550, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31551, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31552, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31553, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31554, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', '');

INSERT IGNORE INTO lairs (id, creature_spawn_region, family, faction, lair_template, creature_group, count, spawn_x, spawn_y, spawn_z, spawn_dir_Y, spawn_dir_W) VALUES
  (31480, 807, 9, 1, 31480, 31480, 1, -3.2, 0.2, 1.5, 1, 0),
  (31481, 807, 9, 1, 31481, 31481, 1, 3.2, 0.2, -4.0, 1, 0),
  (31482, 807, 9, 1, 31482, 31482, 1, 8.5, -12.0, 32.0, 1, 0),
  (31483, 807, 9, 1, 31483, 31480, 1, 33.5, -12.0, 29.3, 1, 0),
  (31484, 807, 9, 1, 31484, 31482, 1, 2.7, -16.0, 53.0, 1, 0),
  (31485, 807, 9, 1, 31485, 31480, 1, 13.5, -16.0, 80.0, 1, 0),
  (31486, 807, 9, 1, 31486, 31482, 1, -18.5, -16.0, 79.0, 1, 0),
  (31487, 807, 9, 1, 31487, 31480, 1, -0.5, -16.0, 58.0, 1, 0),
  (31488, 807, 9, 1, 31488, 31482, 1, -2.5, -16.0, 74.0, 1, 0),
  (31489, 807, 9, 1, 31489, 31483, 1, 59.5, -16.0, 60.3, 1, 0),
  (31490, 807, 9, 1, 31490, 31484, 1, 63.5, -16.0, 71.3, 1, 0),
  (31491, 807, 9, 1, 31491, 31485, 1, 48.5, -16.0, 57.3, 1, 0),
  (31492, 807, 9, 1, 31492, 31486, 1, 52.5, -16.0, 69.3, 1, 0),
  (31493, 807, 9, 1, 31493, 31487, 1, -39.2, -14.0, 80.0, 1, 0),
  (31494, 807, 9, 1, 31494, 31480, 1, 2.7, 0.0, 0.0, 1, 0),
  (31495, 807, 9, 1, 31495, 31488, 1, 47.2, -47.3, -12.5, 1, 0),
  (31496, 807, 9, 1, 31496, 31489, 1, 25.2, -42.7, -68.5, 1, 0),
  (31497, 807, 9, 1, 31497, 31490, 1, 84.4, -65.3, -29.7, 1, 0),
  (31498, 807, 9, 1, 31498, 31491, 1, 74.4, -60.2, -6.7, 1, 0),
  (31499, 807, 9, 1, 31499, 31490, 1, 63.4, -76.5, -76.4, 1, 0),
  (31500, 807, 9, 1, 31500, 31491, 1, 90.9, -46.5, -105.2, 1, 0),
  (31501, 807, 9, 1, 31501, 31492, 1, 53.8, -73.7, -107.9, 1, 0),
  (31502, 807, 9, 1, 31502, 31493, 1, 73.3, -66.5, -139.0, 1, 0),
  (31503, 807, 9, 1, 31503, 31492, 1, 152.1, -66.4, -117.3, 1, 0),
  (31504, 807, 9, 1, 31504, 31493, 1, 113.1, -67.2, -87.3, 1, 0),
  (31505, 807, 9, 1, 31505, 31494, 1, 189.2, -66.1, -105.1, 1, 0),
  (31506, 807, 9, 1, 31506, 31495, 1, 179.2, -66.1, -99.1, 1, 0),
  (31507, 807, 9, 1, 31507, 31490, 1, 55.1, -48.6, -106.4, 1, 0),
  (31508, 807, 9, 1, 31508, 31492, 1, 79.2, -46.0, -146.4, 1, 0),
  (31509, 807, 9, 1, 31509, 31496, 1, 43.2, -46.9, -60.5, 1, 0),
  (31510, 807, 9, 1, 31510, 31497, 1, 53.2, -48.8, -6.5, 1, 0),
  (31511, 807, 9, 1, 31511, 31498, 1, 92.4, -61.6, -11.7, 1, 0),
  (31512, 807, 9, 1, 31512, 31499, 1, 62.4, -69.0, -37.7, 1, 0),
  (31513, 807, 9, 1, 31513, 31498, 1, 70.4, -75.4, -59.4, 1, 0),
  (31514, 807, 9, 1, 31514, 31499, 1, 88.9, -46.3, -117.2, 1, 0),
  (31515, 807, 9, 1, 31515, 31500, 1, 63.8, -66.9, -132.9, 1, 0),
  (31516, 807, 9, 1, 31516, 31501, 1, 85.3, -66.6, -138.0, 1, 0),
  (31517, 807, 9, 1, 31517, 31500, 1, 130.1, -66.8, -86.3, 1, 0),
  (31518, 807, 9, 1, 31518, 31501, 1, 154.1, -65.9, -126.3, 1, 0),
  (31519, 807, 9, 1, 31519, 31502, 1, 182.2, -65.8, -101.1, 1, 0),
  (31520, 807, 9, 1, 31520, 31503, 1, 171.2, -66.1, -97.1, 1, 0),
  (31521, 807, 9, 1, 31521, 31498, 1, 51.1, -49.3, -98.4, 1, 0),
  (31522, 807, 9, 1, 31522, 31500, 1, 75.2, -46.1, -137.4, 1, 0),
  (31523, 807, 9, 1, 31523, 31504, 1, 3.7, -7.6, 13.0, 1, 0),
  (31524, 807, 9, 1, 31524, 31505, 1, 7.5, -12.0, 68.0, 1, 0),
  (31525, 807, 9, 1, 31525, 31506, 1, 4.5, -12.0, 25.0, 1, 0),
  (31526, 807, 9, 1, 31526, 31507, 1, -17.5, -12.0, 48.0, 1, 0),
  (31527, 807, 9, 1, 31527, 31505, 1, -29.5, -14.4, 46.2, 1, 0),
  (31528, 807, 9, 1, 31528, 31506, 1, -61.2, -20.0, 60.0, 1, 0),
  (31529, 807, 9, 1, 31529, 31507, 1, -73.2, -20.0, 26.0, 1, 0),
  (31530, 807, 9, 1, 31530, 31505, 1, -49.2, -20.0, 33.0, 1, 0),
  (31531, 807, 9, 1, 31531, 31506, 1, -65.2, -20.0, 7.3, 1, 0),
  (31532, 807, 9, 1, 31532, 31507, 1, -55.2, -20.0, 85.0, 1, 0),
  (31533, 807, 9, 1, 31533, 31505, 1, 34.7, -12.0, 46.0, 1, 0),
  (31534, 807, 9, 1, 31534, 31506, 1, 55.5, -12.0, 79.0, 1, 0),
  (31535, 807, 9, 1, 31535, 31507, 1, 45.5, -12.0, 60.0, 1, 0),
  (31536, 807, 9, 1, 31536, 31505, 1, 32.8, -20.0, 118.0, 1, 0),
  (31537, 807, 9, 1, 31537, 31506, 1, 16.8, -20.0, 144.0, 1, 0),
  (31538, 807, 9, 1, 31538, 31507, 1, 39.8, -20.0, 140.0, 1, 0),
  (31539, 807, 9, 1, 31539, 31505, 1, 55.5, -12.0, 12.3, 1, 0),
  (31540, 807, 9, 1, 31540, 31506, 1, 17.5, -12.0, 3.3, 1, 0),
  (31541, 807, 9, 1, 31541, 31507, 1, 29.5, -12.0, 23.3, 1, 0),
  (31542, 807, 9, 1, 31542, 31505, 1, 1.5, -17.1, 2.2, 1, 0),
  (31543, 807, 9, 1, 31543, 31508, 1, -18.5, -20.0, -2.7, 1, 0),
  (31544, 807, 9, 1, 31544, 31509, 1, -29.3, -20.0, 3.2, 1, 0),
  (31545, 807, 9, 1, 31545, 31510, 1, -31.3, -20.0, 67.0, 1, 0),
  (31546, 807, 9, 1, 31546, 31511, 1, -30.3, -20.0, 78.0, 1, 0),
  (31547, 807, 9, 1, 31547, 31512, 1, -30.3, -20.0, 56.0, 1, 0),
  (31548, 807, 9, 1, 31548, 31513, 1, -30.3, -20.0, 62.0, 1, 0),
  (31549, 807, 9, 1, 31549, 31514, 1, -8.2, -20.0, 116.0, 1, 0),
  (31550, 807, 9, 1, 31550, 31508, 1, -36.2, -20.0, 97.0, 1, 0),
  (31551, 807, 9, 1, 31551, 31509, 1, -35.2, -20.0, 122.0, 1, 0),
  (31552, 807, 9, 1, 31552, 31514, 1, -3.3, -20.0, 84.0, 1, 0),
  (31553, 807, 9, 1, 31553, 31506, 1, -1.5, -20.0, 75.0, 1, 0),
  (31554, 807, 9, 1, 31554, 31507, 1, 22.5, -13.3, 71.2, 1, 0);

INSERT IGNORE INTO lair_attributes (id, lair_id, attribute_id, value, `order`)
  SELECT v.line, v.lair, a.id, v.value, 0 FROM (
    SELECT 223907 AS line, 31480 AS lair, 'lair_cell' AS name, '5535565' AS value
    UNION ALL SELECT 223908, 31480, 'lair_slot_positions', '-3.2,0.2,1.5;-3.2,0.2,-0.5'
    UNION ALL SELECT 223909, 31480, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 223910, 31480, 'lair_fix_position', '1'
    UNION ALL SELECT 223911, 31480, 'lair_invisible', '1'
    UNION ALL SELECT 223912, 31480, 'lair_wave_size', '2'
    UNION ALL SELECT 223913, 31480, 'lair_passive_waves', '3'
    UNION ALL SELECT 223914, 31480, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 223915, 31480, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 223916, 31480, 'lair_sight', '16'
    UNION ALL SELECT 223917, 31480, 'creature_xp', '0'
    UNION ALL SELECT 223918, 31480, 'creature_health', '1000'
    UNION ALL SELECT 223919, 31480, 'creature_strength', '1000'
    UNION ALL SELECT 223920, 31480, 'creature_constitution', '1000'
    UNION ALL SELECT 223921, 31481, 'lair_cell', '5535566'
    UNION ALL SELECT 223922, 31481, 'lair_slot_positions', '3.2,0.2,-4.0'
    UNION ALL SELECT 223923, 31481, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 223924, 31481, 'lair_fix_position', '1'
    UNION ALL SELECT 223925, 31481, 'lair_invisible', '1'
    UNION ALL SELECT 223926, 31481, 'lair_wave_size', '1'
    UNION ALL SELECT 223927, 31481, 'lair_passive_waves', '3'
    UNION ALL SELECT 223928, 31481, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 223929, 31481, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 223930, 31481, 'lair_sight', '16'
    UNION ALL SELECT 223931, 31481, 'creature_xp', '0'
    UNION ALL SELECT 223932, 31481, 'creature_health', '1000'
    UNION ALL SELECT 223933, 31481, 'creature_strength', '1000'
    UNION ALL SELECT 223934, 31481, 'creature_constitution', '1000'
    UNION ALL SELECT 223935, 31482, 'lair_cell', '5535567'
    UNION ALL SELECT 223936, 31482, 'lair_slot_positions', '8.5,-12.0,32.0;8.5,-12.0,34.0;10.5,-12.0,31.0'
    UNION ALL SELECT 223937, 31482, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 223938, 31482, 'lair_fix_position', '1'
    UNION ALL SELECT 223939, 31482, 'lair_invisible', '1'
    UNION ALL SELECT 223940, 31482, 'lair_wave_size', '3'
    UNION ALL SELECT 223941, 31482, 'lair_passive_waves', '3'
    UNION ALL SELECT 223942, 31482, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 223943, 31482, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 223944, 31482, 'lair_sight', '16'
    UNION ALL SELECT 223945, 31482, 'creature_xp', '0'
    UNION ALL SELECT 223946, 31482, 'creature_health', '1000'
    UNION ALL SELECT 223947, 31482, 'creature_strength', '1000'
    UNION ALL SELECT 223948, 31482, 'creature_constitution', '1000'
    UNION ALL SELECT 223949, 31483, 'lair_cell', '5535568'
    UNION ALL SELECT 223950, 31483, 'lair_slot_positions', '33.5,-12.0,29.3;32.5,-12.0,27.3'
    UNION ALL SELECT 223951, 31483, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 223952, 31483, 'lair_fix_position', '1'
    UNION ALL SELECT 223953, 31483, 'lair_invisible', '1'
    UNION ALL SELECT 223954, 31483, 'lair_wave_size', '2'
    UNION ALL SELECT 223955, 31483, 'lair_passive_waves', '3'
    UNION ALL SELECT 223956, 31483, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 223957, 31483, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 223958, 31483, 'lair_sight', '16'
    UNION ALL SELECT 223959, 31483, 'creature_xp', '0'
    UNION ALL SELECT 223960, 31483, 'creature_health', '1000'
    UNION ALL SELECT 223961, 31483, 'creature_strength', '1000'
    UNION ALL SELECT 223962, 31483, 'creature_constitution', '1000'
    UNION ALL SELECT 223963, 31484, 'lair_cell', '5535569'
    UNION ALL SELECT 223964, 31484, 'lair_slot_positions', '2.7,-16.0,53.0;3.7,-16.0,51.0;2.7,-15.2,49.0'
    UNION ALL SELECT 223965, 31484, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 223966, 31484, 'lair_fix_position', '1'
    UNION ALL SELECT 223967, 31484, 'lair_invisible', '1'
    UNION ALL SELECT 223968, 31484, 'lair_wave_size', '3'
    UNION ALL SELECT 223969, 31484, 'lair_passive_waves', '3'
    UNION ALL SELECT 223970, 31484, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 223971, 31484, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 223972, 31484, 'lair_sight', '16'
    UNION ALL SELECT 223973, 31484, 'creature_xp', '0'
    UNION ALL SELECT 223974, 31484, 'creature_health', '1000'
    UNION ALL SELECT 223975, 31484, 'creature_strength', '1000'
    UNION ALL SELECT 223976, 31484, 'creature_constitution', '1000'
    UNION ALL SELECT 223977, 31485, 'lair_cell', '5535570'
    UNION ALL SELECT 223978, 31485, 'lair_slot_positions', '13.5,-16.0,80.0;13.5,-16.0,78.0'
    UNION ALL SELECT 223979, 31485, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 223980, 31485, 'lair_fix_position', '1'
    UNION ALL SELECT 223981, 31485, 'lair_invisible', '1'
    UNION ALL SELECT 223982, 31485, 'lair_wave_size', '2'
    UNION ALL SELECT 223983, 31485, 'lair_passive_waves', '3'
    UNION ALL SELECT 223984, 31485, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 223985, 31485, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 223986, 31485, 'lair_sight', '16'
    UNION ALL SELECT 223987, 31485, 'creature_xp', '0'
    UNION ALL SELECT 223988, 31485, 'creature_health', '1000'
    UNION ALL SELECT 223989, 31485, 'creature_strength', '1000'
    UNION ALL SELECT 223990, 31485, 'creature_constitution', '1000'
    UNION ALL SELECT 223991, 31486, 'lair_cell', '5535570'
    UNION ALL SELECT 223992, 31486, 'lair_slot_positions', '-18.5,-16.0,79.0;-18.5,-16.0,81.0;-18.5,-16.0,77.0'
    UNION ALL SELECT 223993, 31486, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 223994, 31486, 'lair_fix_position', '1'
    UNION ALL SELECT 223995, 31486, 'lair_invisible', '1'
    UNION ALL SELECT 223996, 31486, 'lair_wave_size', '3'
    UNION ALL SELECT 223997, 31486, 'lair_passive_waves', '3'
    UNION ALL SELECT 223998, 31486, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 223999, 31486, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 224000, 31486, 'lair_sight', '16'
    UNION ALL SELECT 224001, 31486, 'creature_xp', '0'
    UNION ALL SELECT 224002, 31486, 'creature_health', '1000'
    UNION ALL SELECT 224003, 31486, 'creature_strength', '1000'
    UNION ALL SELECT 224004, 31486, 'creature_constitution', '1000'
    UNION ALL SELECT 224005, 31487, 'lair_cell', '5535570'
    UNION ALL SELECT 224006, 31487, 'lair_slot_positions', '-0.5,-16.0,58.0;-2.5,-16.0,58.0'
    UNION ALL SELECT 224007, 31487, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 224008, 31487, 'lair_fix_position', '1'
    UNION ALL SELECT 224009, 31487, 'lair_invisible', '1'
    UNION ALL SELECT 224010, 31487, 'lair_wave_size', '2'
    UNION ALL SELECT 224011, 31487, 'lair_passive_waves', '3'
    UNION ALL SELECT 224012, 31487, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 224013, 31487, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 224014, 31487, 'lair_sight', '16'
    UNION ALL SELECT 224015, 31487, 'creature_xp', '0'
    UNION ALL SELECT 224016, 31487, 'creature_health', '1000'
    UNION ALL SELECT 224017, 31487, 'creature_strength', '1000'
    UNION ALL SELECT 224018, 31487, 'creature_constitution', '1000'
    UNION ALL SELECT 224019, 31488, 'lair_cell', '5535570'
    UNION ALL SELECT 224020, 31488, 'lair_slot_positions', '-2.5,-16.0,74.0;-2.5,-16.0,72.0;-4.5,-16.0,74.0'
    UNION ALL SELECT 224021, 31488, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 224022, 31488, 'lair_fix_position', '1'
    UNION ALL SELECT 224023, 31488, 'lair_invisible', '1'
    UNION ALL SELECT 224024, 31488, 'lair_wave_size', '3'
    UNION ALL SELECT 224025, 31488, 'lair_passive_waves', '3'
    UNION ALL SELECT 224026, 31488, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 224027, 31488, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 224028, 31488, 'lair_sight', '16'
    UNION ALL SELECT 224029, 31488, 'creature_xp', '0'
    UNION ALL SELECT 224030, 31488, 'creature_health', '1000'
    UNION ALL SELECT 224031, 31488, 'creature_strength', '1000'
    UNION ALL SELECT 224032, 31488, 'creature_constitution', '1000'
    UNION ALL SELECT 224033, 31489, 'lair_cell', '5535571'
    UNION ALL SELECT 224034, 31489, 'lair_slot_positions', '59.5,-16.0,60.3'
    UNION ALL SELECT 224035, 31489, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 224036, 31489, 'lair_fix_position', '1'
    UNION ALL SELECT 224037, 31489, 'lair_invisible', '1'
    UNION ALL SELECT 224038, 31489, 'lair_wave_size', '1'
    UNION ALL SELECT 224039, 31489, 'lair_passive_waves', '3'
    UNION ALL SELECT 224040, 31489, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 224041, 31489, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 224042, 31489, 'lair_sight', '16'
    UNION ALL SELECT 224043, 31489, 'creature_xp', '0'
    UNION ALL SELECT 224044, 31489, 'creature_health', '1000'
    UNION ALL SELECT 224045, 31489, 'creature_strength', '1000'
    UNION ALL SELECT 224046, 31489, 'creature_constitution', '1000'
    UNION ALL SELECT 224047, 31490, 'lair_cell', '5535571'
    UNION ALL SELECT 224048, 31490, 'lair_slot_positions', '63.5,-16.0,71.3'
    UNION ALL SELECT 224049, 31490, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 224050, 31490, 'lair_fix_position', '1'
    UNION ALL SELECT 224051, 31490, 'lair_invisible', '1'
    UNION ALL SELECT 224052, 31490, 'lair_wave_size', '1'
    UNION ALL SELECT 224053, 31490, 'lair_passive_waves', '3'
    UNION ALL SELECT 224054, 31490, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 224055, 31490, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 224056, 31490, 'lair_sight', '16'
    UNION ALL SELECT 224057, 31490, 'creature_xp', '0'
    UNION ALL SELECT 224058, 31490, 'creature_health', '1000'
    UNION ALL SELECT 224059, 31490, 'creature_strength', '1000'
    UNION ALL SELECT 224060, 31490, 'creature_constitution', '1000'
    UNION ALL SELECT 224061, 31491, 'lair_cell', '5535571'
    UNION ALL SELECT 224062, 31491, 'lair_slot_positions', '48.5,-16.0,57.3;47.5,-16.0,59.3'
    UNION ALL SELECT 224063, 31491, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 224064, 31491, 'lair_fix_position', '1'
    UNION ALL SELECT 224065, 31491, 'lair_invisible', '1'
    UNION ALL SELECT 224066, 31491, 'lair_wave_size', '2'
    UNION ALL SELECT 224067, 31491, 'lair_passive_waves', '3'
    UNION ALL SELECT 224068, 31491, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 224069, 31491, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 224070, 31491, 'lair_sight', '16'
    UNION ALL SELECT 224071, 31491, 'creature_xp', '0'
    UNION ALL SELECT 224072, 31491, 'creature_health', '1000'
    UNION ALL SELECT 224073, 31491, 'creature_strength', '1000'
    UNION ALL SELECT 224074, 31491, 'creature_constitution', '1000'
    UNION ALL SELECT 224075, 31492, 'lair_cell', '5535571'
    UNION ALL SELECT 224076, 31492, 'lair_slot_positions', '52.5,-16.0,69.3;52.5,-16.0,71.3;54.5,-16.0,68.3'
    UNION ALL SELECT 224077, 31492, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 224078, 31492, 'lair_fix_position', '1'
    UNION ALL SELECT 224079, 31492, 'lair_invisible', '1'
    UNION ALL SELECT 224080, 31492, 'lair_wave_size', '3'
    UNION ALL SELECT 224081, 31492, 'lair_passive_waves', '3'
    UNION ALL SELECT 224082, 31492, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 224083, 31492, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 224084, 31492, 'lair_sight', '16'
    UNION ALL SELECT 224085, 31492, 'creature_xp', '0'
    UNION ALL SELECT 224086, 31492, 'creature_health', '1000'
    UNION ALL SELECT 224087, 31492, 'creature_strength', '1000'
    UNION ALL SELECT 224088, 31492, 'creature_constitution', '1000'
    UNION ALL SELECT 224089, 31493, 'lair_cell', '5535572'
    UNION ALL SELECT 224090, 31493, 'lair_slot_positions', '-39.2,-14.0,80.0;-39.2,-14.0,82.0;-37.2,-14.0,80.0'
    UNION ALL SELECT 224091, 31493, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 224092, 31493, 'lair_fix_position', '1'
    UNION ALL SELECT 224093, 31493, 'lair_invisible', '1'
    UNION ALL SELECT 224094, 31493, 'lair_wave_size', '3'
    UNION ALL SELECT 224095, 31493, 'lair_passive_waves', '3'
    UNION ALL SELECT 224096, 31493, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 224097, 31493, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 224098, 31493, 'lair_sight', '16'
    UNION ALL SELECT 224099, 31493, 'creature_xp', '0'
    UNION ALL SELECT 224100, 31493, 'creature_health', '1000'
    UNION ALL SELECT 224101, 31493, 'creature_strength', '1000'
    UNION ALL SELECT 224102, 31493, 'creature_constitution', '1000'
    UNION ALL SELECT 224103, 31494, 'lair_cell', '5535573'
    UNION ALL SELECT 224104, 31494, 'lair_slot_positions', '2.7,0.0,0.0;2.7,0.0,2.0'
    UNION ALL SELECT 224105, 31494, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 224106, 31494, 'lair_fix_position', '1'
    UNION ALL SELECT 224107, 31494, 'lair_invisible', '1'
    UNION ALL SELECT 224108, 31494, 'lair_wave_size', '2'
    UNION ALL SELECT 224109, 31494, 'lair_passive_waves', '3'
    UNION ALL SELECT 224110, 31494, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 224111, 31494, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 224112, 31494, 'lair_sight', '16'
    UNION ALL SELECT 224113, 31494, 'creature_xp', '0'
    UNION ALL SELECT 224114, 31494, 'creature_health', '1000'
    UNION ALL SELECT 224115, 31494, 'creature_strength', '1000'
    UNION ALL SELECT 224116, 31494, 'creature_constitution', '1000'
    UNION ALL SELECT 224117, 31495, 'lair_cell', '5285896'
    UNION ALL SELECT 224118, 31495, 'lair_slot_positions', '47.2,-47.3,-12.5;45.2,-47.2,-10.5'
    UNION ALL SELECT 224119, 31495, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 224120, 31495, 'lair_fix_position', '1'
    UNION ALL SELECT 224121, 31495, 'lair_invisible', '1'
    UNION ALL SELECT 224122, 31495, 'lair_wave_size', '2'
    UNION ALL SELECT 224123, 31495, 'lair_passive_waves', '3'
    UNION ALL SELECT 224124, 31495, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 224125, 31495, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 224126, 31495, 'lair_sight', '16'
    UNION ALL SELECT 224127, 31495, 'creature_xp', '0'
    UNION ALL SELECT 224128, 31495, 'creature_health', '1000'
    UNION ALL SELECT 224129, 31495, 'creature_strength', '1000'
    UNION ALL SELECT 224130, 31495, 'creature_constitution', '1000'
    UNION ALL SELECT 224131, 31496, 'lair_cell', '5285896'
    UNION ALL SELECT 224132, 31496, 'lair_slot_positions', '25.2,-42.7,-68.5'
    UNION ALL SELECT 224133, 31496, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 224134, 31496, 'lair_fix_position', '1'
    UNION ALL SELECT 224135, 31496, 'lair_invisible', '1'
    UNION ALL SELECT 224136, 31496, 'lair_wave_size', '1'
    UNION ALL SELECT 224137, 31496, 'lair_passive_waves', '3'
    UNION ALL SELECT 224138, 31496, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 224139, 31496, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 224140, 31496, 'lair_sight', '16'
    UNION ALL SELECT 224141, 31496, 'creature_xp', '0'
    UNION ALL SELECT 224142, 31496, 'creature_health', '1000'
    UNION ALL SELECT 224143, 31496, 'creature_strength', '1000'
    UNION ALL SELECT 224144, 31496, 'creature_constitution', '1000'
    UNION ALL SELECT 224145, 31497, 'lair_cell', '5285897'
    UNION ALL SELECT 224146, 31497, 'lair_slot_positions', '84.4,-65.3,-29.7;86.4,-65.5,-31.7'
    UNION ALL SELECT 224147, 31497, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 224148, 31497, 'lair_fix_position', '1'
    UNION ALL SELECT 224149, 31497, 'lair_invisible', '1'
    UNION ALL SELECT 224150, 31497, 'lair_wave_size', '2'
    UNION ALL SELECT 224151, 31497, 'lair_passive_waves', '3'
    UNION ALL SELECT 224152, 31497, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 224153, 31497, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 224154, 31497, 'lair_sight', '16'
    UNION ALL SELECT 224155, 31497, 'creature_xp', '0'
    UNION ALL SELECT 224156, 31497, 'creature_health', '1000'
    UNION ALL SELECT 224157, 31497, 'creature_strength', '1000'
    UNION ALL SELECT 224158, 31497, 'creature_constitution', '1000'
    UNION ALL SELECT 224159, 31498, 'lair_cell', '5285897'
    UNION ALL SELECT 224160, 31498, 'lair_slot_positions', '74.4,-60.2,-6.7;76.4,-60.4,-4.7;76.4,-61.0,-8.7'
    UNION ALL SELECT 224161, 31498, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 224162, 31498, 'lair_fix_position', '1'
    UNION ALL SELECT 224163, 31498, 'lair_invisible', '1'
    UNION ALL SELECT 224164, 31498, 'lair_wave_size', '3'
    UNION ALL SELECT 224165, 31498, 'lair_passive_waves', '3'
    UNION ALL SELECT 224166, 31498, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 224167, 31498, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 224168, 31498, 'lair_sight', '16'
    UNION ALL SELECT 224169, 31498, 'creature_xp', '0'
    UNION ALL SELECT 224170, 31498, 'creature_health', '1000'
    UNION ALL SELECT 224171, 31498, 'creature_strength', '1000'
    UNION ALL SELECT 224172, 31498, 'creature_constitution', '1000'
    UNION ALL SELECT 224173, 31499, 'lair_cell', '5285898'
    UNION ALL SELECT 224174, 31499, 'lair_slot_positions', '63.4,-76.5,-76.4;60.4,-76.2,-76.4'
    UNION ALL SELECT 224175, 31499, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 224176, 31499, 'lair_fix_position', '1'
    UNION ALL SELECT 224177, 31499, 'lair_invisible', '1'
    UNION ALL SELECT 224178, 31499, 'lair_wave_size', '2'
    UNION ALL SELECT 224179, 31499, 'lair_passive_waves', '3'
    UNION ALL SELECT 224180, 31499, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 224181, 31499, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 224182, 31499, 'lair_sight', '16'
    UNION ALL SELECT 224183, 31499, 'creature_xp', '0'
    UNION ALL SELECT 224184, 31499, 'creature_health', '1000'
    UNION ALL SELECT 224185, 31499, 'creature_strength', '1000'
    UNION ALL SELECT 224186, 31499, 'creature_constitution', '1000'
    UNION ALL SELECT 224187, 31500, 'lair_cell', '5285899'
    UNION ALL SELECT 224188, 31500, 'lair_slot_positions', '90.9,-46.5,-105.2;92.9,-46.1,-103.2;88.9,-47.0,-103.2'
    UNION ALL SELECT 224189, 31500, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 224190, 31500, 'lair_fix_position', '1'
    UNION ALL SELECT 224191, 31500, 'lair_invisible', '1'
    UNION ALL SELECT 224192, 31500, 'lair_wave_size', '3'
    UNION ALL SELECT 224193, 31500, 'lair_passive_waves', '3'
    UNION ALL SELECT 224194, 31500, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 224195, 31500, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 224196, 31500, 'lair_sight', '16'
    UNION ALL SELECT 224197, 31500, 'creature_xp', '0'
    UNION ALL SELECT 224198, 31500, 'creature_health', '1000'
    UNION ALL SELECT 224199, 31500, 'creature_strength', '1000'
    UNION ALL SELECT 224200, 31500, 'creature_constitution', '1000'
    UNION ALL SELECT 224201, 31501, 'lair_cell', '5285900'
    UNION ALL SELECT 224202, 31501, 'lair_slot_positions', '53.8,-73.7,-107.9;51.8,-74.2,-105.9'
    UNION ALL SELECT 224203, 31501, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 224204, 31501, 'lair_fix_position', '1'
    UNION ALL SELECT 224205, 31501, 'lair_invisible', '1'
    UNION ALL SELECT 224206, 31501, 'lair_wave_size', '2'
    UNION ALL SELECT 224207, 31501, 'lair_passive_waves', '3'
    UNION ALL SELECT 224208, 31501, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 224209, 31501, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 224210, 31501, 'lair_sight', '16'
    UNION ALL SELECT 224211, 31501, 'creature_xp', '0'
    UNION ALL SELECT 224212, 31501, 'creature_health', '1000'
    UNION ALL SELECT 224213, 31501, 'creature_strength', '1000'
    UNION ALL SELECT 224214, 31501, 'creature_constitution', '1000'
    UNION ALL SELECT 224215, 31502, 'lair_cell', '5285901'
    UNION ALL SELECT 224216, 31502, 'lair_slot_positions', '73.3,-66.5,-139.0;71.3,-66.6,-137.0'
    UNION ALL SELECT 224217, 31502, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 224218, 31502, 'lair_fix_position', '1'
    UNION ALL SELECT 224219, 31502, 'lair_invisible', '1'
    UNION ALL SELECT 224220, 31502, 'lair_wave_size', '2'
    UNION ALL SELECT 224221, 31502, 'lair_passive_waves', '3'
    UNION ALL SELECT 224222, 31502, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 224223, 31502, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 224224, 31502, 'lair_sight', '16'
    UNION ALL SELECT 224225, 31502, 'creature_xp', '0'
    UNION ALL SELECT 224226, 31502, 'creature_health', '1000'
    UNION ALL SELECT 224227, 31502, 'creature_strength', '1000'
    UNION ALL SELECT 224228, 31502, 'creature_constitution', '1000'
    UNION ALL SELECT 224229, 31503, 'lair_cell', '5285902'
    UNION ALL SELECT 224230, 31503, 'lair_slot_positions', '152.1,-66.4,-117.3;150.1,-66.6,-115.3'
    UNION ALL SELECT 224231, 31503, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 224232, 31503, 'lair_fix_position', '1'
    UNION ALL SELECT 224233, 31503, 'lair_invisible', '1'
    UNION ALL SELECT 224234, 31503, 'lair_wave_size', '2'
    UNION ALL SELECT 224235, 31503, 'lair_passive_waves', '3'
    UNION ALL SELECT 224236, 31503, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 224237, 31503, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 224238, 31503, 'lair_sight', '16'
    UNION ALL SELECT 224239, 31503, 'creature_xp', '0'
    UNION ALL SELECT 224240, 31503, 'creature_health', '1000'
    UNION ALL SELECT 224241, 31503, 'creature_strength', '1000'
    UNION ALL SELECT 224242, 31503, 'creature_constitution', '1000'
    UNION ALL SELECT 224243, 31504, 'lair_cell', '5285902'
    UNION ALL SELECT 224244, 31504, 'lair_slot_positions', '113.1,-67.2,-87.3;115.1,-67.2,-89.3'
    UNION ALL SELECT 224245, 31504, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 224246, 31504, 'lair_fix_position', '1'
    UNION ALL SELECT 224247, 31504, 'lair_invisible', '1'
    UNION ALL SELECT 224248, 31504, 'lair_wave_size', '2'
    UNION ALL SELECT 224249, 31504, 'lair_passive_waves', '3'
    UNION ALL SELECT 224250, 31504, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 224251, 31504, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 224252, 31504, 'lair_sight', '16'
    UNION ALL SELECT 224253, 31504, 'creature_xp', '0'
    UNION ALL SELECT 224254, 31504, 'creature_health', '1000'
    UNION ALL SELECT 224255, 31504, 'creature_strength', '1000'
    UNION ALL SELECT 224256, 31504, 'creature_constitution', '1000'
    UNION ALL SELECT 224257, 31505, 'lair_cell', '5285903'
    UNION ALL SELECT 224258, 31505, 'lair_slot_positions', '189.2,-66.1,-105.1'
    UNION ALL SELECT 224259, 31505, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 224260, 31505, 'lair_fix_position', '1'
    UNION ALL SELECT 224261, 31505, 'lair_invisible', '1'
    UNION ALL SELECT 224262, 31505, 'lair_wave_size', '1'
    UNION ALL SELECT 224263, 31505, 'lair_passive_waves', '3'
    UNION ALL SELECT 224264, 31505, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 224265, 31505, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 224266, 31505, 'lair_sight', '16'
    UNION ALL SELECT 224267, 31505, 'creature_xp', '0'
    UNION ALL SELECT 224268, 31505, 'creature_health', '1000'
    UNION ALL SELECT 224269, 31505, 'creature_strength', '1000'
    UNION ALL SELECT 224270, 31505, 'creature_constitution', '1000'
    UNION ALL SELECT 224271, 31506, 'lair_cell', '5285903'
    UNION ALL SELECT 224272, 31506, 'lair_slot_positions', '179.2,-66.1,-99.1;179.2,-66.1,-96.1'
    UNION ALL SELECT 224273, 31506, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 224274, 31506, 'lair_fix_position', '1'
    UNION ALL SELECT 224275, 31506, 'lair_invisible', '1'
    UNION ALL SELECT 224276, 31506, 'lair_wave_size', '2'
    UNION ALL SELECT 224277, 31506, 'lair_passive_waves', '3'
    UNION ALL SELECT 224278, 31506, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 224279, 31506, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 224280, 31506, 'lair_sight', '16'
    UNION ALL SELECT 224281, 31506, 'creature_xp', '0'
    UNION ALL SELECT 224282, 31506, 'creature_health', '1000'
    UNION ALL SELECT 224283, 31506, 'creature_strength', '1000'
    UNION ALL SELECT 224284, 31506, 'creature_constitution', '1000'
    UNION ALL SELECT 224285, 31507, 'lair_cell', '5285904'
    UNION ALL SELECT 224286, 31507, 'lair_slot_positions', '55.1,-48.6,-106.4;57.1,-47.9,-108.4'
    UNION ALL SELECT 224287, 31507, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 224288, 31507, 'lair_fix_position', '1'
    UNION ALL SELECT 224289, 31507, 'lair_invisible', '1'
    UNION ALL SELECT 224290, 31507, 'lair_wave_size', '2'
    UNION ALL SELECT 224291, 31507, 'lair_passive_waves', '3'
    UNION ALL SELECT 224292, 31507, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 224293, 31507, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 224294, 31507, 'lair_sight', '16'
    UNION ALL SELECT 224295, 31507, 'creature_xp', '0'
    UNION ALL SELECT 224296, 31507, 'creature_health', '1000'
    UNION ALL SELECT 224297, 31507, 'creature_strength', '1000'
    UNION ALL SELECT 224298, 31507, 'creature_constitution', '1000'
    UNION ALL SELECT 224299, 31508, 'lair_cell', '5285905'
    UNION ALL SELECT 224300, 31508, 'lair_slot_positions', '79.2,-46.0,-146.4;81.2,-46.2,-148.4'
    UNION ALL SELECT 224301, 31508, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 224302, 31508, 'lair_fix_position', '1'
    UNION ALL SELECT 224303, 31508, 'lair_invisible', '1'
    UNION ALL SELECT 224304, 31508, 'lair_wave_size', '2'
    UNION ALL SELECT 224305, 31508, 'lair_passive_waves', '3'
    UNION ALL SELECT 224306, 31508, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 224307, 31508, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 224308, 31508, 'lair_sight', '16'
    UNION ALL SELECT 224309, 31508, 'creature_xp', '0'
    UNION ALL SELECT 224310, 31508, 'creature_health', '1000'
    UNION ALL SELECT 224311, 31508, 'creature_strength', '1000'
    UNION ALL SELECT 224312, 31508, 'creature_constitution', '1000'
    UNION ALL SELECT 224313, 31509, 'lair_cell', '4295395'
    UNION ALL SELECT 224314, 31509, 'lair_slot_positions', '43.2,-46.9,-60.5;41.2,-46.3,-61.5'
    UNION ALL SELECT 224315, 31509, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 224316, 31509, 'lair_fix_position', '1'
    UNION ALL SELECT 224317, 31509, 'lair_invisible', '1'
    UNION ALL SELECT 224318, 31509, 'lair_wave_size', '2'
    UNION ALL SELECT 224319, 31509, 'lair_passive_waves', '3'
    UNION ALL SELECT 224320, 31509, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 224321, 31509, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 224322, 31509, 'lair_sight', '16'
    UNION ALL SELECT 224323, 31509, 'creature_xp', '0'
    UNION ALL SELECT 224324, 31509, 'creature_health', '1000'
    UNION ALL SELECT 224325, 31509, 'creature_strength', '1000'
    UNION ALL SELECT 224326, 31509, 'creature_constitution', '1000'
    UNION ALL SELECT 224327, 31510, 'lair_cell', '4295395'
    UNION ALL SELECT 224328, 31510, 'lair_slot_positions', '53.2,-48.8,-6.5'
    UNION ALL SELECT 224329, 31510, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 224330, 31510, 'lair_fix_position', '1'
    UNION ALL SELECT 224331, 31510, 'lair_invisible', '1'
    UNION ALL SELECT 224332, 31510, 'lair_wave_size', '1'
    UNION ALL SELECT 224333, 31510, 'lair_passive_waves', '3'
    UNION ALL SELECT 224334, 31510, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 224335, 31510, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 224336, 31510, 'lair_sight', '16'
    UNION ALL SELECT 224337, 31510, 'creature_xp', '0'
    UNION ALL SELECT 224338, 31510, 'creature_health', '1000'
    UNION ALL SELECT 224339, 31510, 'creature_strength', '1000'
    UNION ALL SELECT 224340, 31510, 'creature_constitution', '1000'
    UNION ALL SELECT 224341, 31511, 'lair_cell', '4295396'
    UNION ALL SELECT 224342, 31511, 'lair_slot_positions', '92.4,-61.6,-11.7;91.4,-61.8,-13.7'
    UNION ALL SELECT 224343, 31511, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 224344, 31511, 'lair_fix_position', '1'
    UNION ALL SELECT 224345, 31511, 'lair_invisible', '1'
    UNION ALL SELECT 224346, 31511, 'lair_wave_size', '2'
    UNION ALL SELECT 224347, 31511, 'lair_passive_waves', '3'
    UNION ALL SELECT 224348, 31511, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 224349, 31511, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 224350, 31511, 'lair_sight', '16'
    UNION ALL SELECT 224351, 31511, 'creature_xp', '0'
    UNION ALL SELECT 224352, 31511, 'creature_health', '1000'
    UNION ALL SELECT 224353, 31511, 'creature_strength', '1000'
    UNION ALL SELECT 224354, 31511, 'creature_constitution', '1000'
    UNION ALL SELECT 224355, 31512, 'lair_cell', '4295396'
    UNION ALL SELECT 224356, 31512, 'lair_slot_positions', '62.4,-69.0,-37.7;60.4,-68.8,-38.7'
    UNION ALL SELECT 224357, 31512, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 224358, 31512, 'lair_fix_position', '1'
    UNION ALL SELECT 224359, 31512, 'lair_invisible', '1'
    UNION ALL SELECT 224360, 31512, 'lair_wave_size', '2'
    UNION ALL SELECT 224361, 31512, 'lair_passive_waves', '3'
    UNION ALL SELECT 224362, 31512, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 224363, 31512, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 224364, 31512, 'lair_sight', '16'
    UNION ALL SELECT 224365, 31512, 'creature_xp', '0'
    UNION ALL SELECT 224366, 31512, 'creature_health', '1000'
    UNION ALL SELECT 224367, 31512, 'creature_strength', '1000'
    UNION ALL SELECT 224368, 31512, 'creature_constitution', '1000'
    UNION ALL SELECT 224369, 31513, 'lair_cell', '4295397'
    UNION ALL SELECT 224370, 31513, 'lair_slot_positions', '70.4,-75.4,-59.4;71.4,-75.4,-57.4'
    UNION ALL SELECT 224371, 31513, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 224372, 31513, 'lair_fix_position', '1'
    UNION ALL SELECT 224373, 31513, 'lair_invisible', '1'
    UNION ALL SELECT 224374, 31513, 'lair_wave_size', '2'
    UNION ALL SELECT 224375, 31513, 'lair_passive_waves', '3'
    UNION ALL SELECT 224376, 31513, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 224377, 31513, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 224378, 31513, 'lair_sight', '16'
    UNION ALL SELECT 224379, 31513, 'creature_xp', '0'
    UNION ALL SELECT 224380, 31513, 'creature_health', '1000'
    UNION ALL SELECT 224381, 31513, 'creature_strength', '1000'
    UNION ALL SELECT 224382, 31513, 'creature_constitution', '1000'
    UNION ALL SELECT 224383, 31514, 'lair_cell', '4295398'
    UNION ALL SELECT 224384, 31514, 'lair_slot_positions', '88.9,-46.3,-117.2;89.9,-46.2,-119.2'
    UNION ALL SELECT 224385, 31514, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 224386, 31514, 'lair_fix_position', '1'
    UNION ALL SELECT 224387, 31514, 'lair_invisible', '1'
    UNION ALL SELECT 224388, 31514, 'lair_wave_size', '2'
    UNION ALL SELECT 224389, 31514, 'lair_passive_waves', '3'
    UNION ALL SELECT 224390, 31514, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 224391, 31514, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 224392, 31514, 'lair_sight', '16'
    UNION ALL SELECT 224393, 31514, 'creature_xp', '0'
    UNION ALL SELECT 224394, 31514, 'creature_health', '1000'
    UNION ALL SELECT 224395, 31514, 'creature_strength', '1000'
    UNION ALL SELECT 224396, 31514, 'creature_constitution', '1000'
    UNION ALL SELECT 224397, 31515, 'lair_cell', '4295399'
    UNION ALL SELECT 224398, 31515, 'lair_slot_positions', '63.8,-66.9,-132.9;65.8,-66.9,-133.9'
    UNION ALL SELECT 224399, 31515, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 224400, 31515, 'lair_fix_position', '1'
    UNION ALL SELECT 224401, 31515, 'lair_invisible', '1'
    UNION ALL SELECT 224402, 31515, 'lair_wave_size', '2'
    UNION ALL SELECT 224403, 31515, 'lair_passive_waves', '3'
    UNION ALL SELECT 224404, 31515, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 224405, 31515, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 224406, 31515, 'lair_sight', '16'
    UNION ALL SELECT 224407, 31515, 'creature_xp', '0'
    UNION ALL SELECT 224408, 31515, 'creature_health', '1000'
    UNION ALL SELECT 224409, 31515, 'creature_strength', '1000'
    UNION ALL SELECT 224410, 31515, 'creature_constitution', '1000'
    UNION ALL SELECT 224411, 31516, 'lair_cell', '4295400'
    UNION ALL SELECT 224412, 31516, 'lair_slot_positions', '85.3,-66.6,-138.0'
    UNION ALL SELECT 224413, 31516, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 224414, 31516, 'lair_fix_position', '1'
    UNION ALL SELECT 224415, 31516, 'lair_invisible', '1'
    UNION ALL SELECT 224416, 31516, 'lair_wave_size', '1'
    UNION ALL SELECT 224417, 31516, 'lair_passive_waves', '3'
    UNION ALL SELECT 224418, 31516, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 224419, 31516, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 224420, 31516, 'lair_sight', '16'
    UNION ALL SELECT 224421, 31516, 'creature_xp', '0'
    UNION ALL SELECT 224422, 31516, 'creature_health', '1000'
    UNION ALL SELECT 224423, 31516, 'creature_strength', '1000'
    UNION ALL SELECT 224424, 31516, 'creature_constitution', '1000'
    UNION ALL SELECT 224425, 31517, 'lair_cell', '4295401'
    UNION ALL SELECT 224426, 31517, 'lair_slot_positions', '130.1,-66.8,-86.3;131.1,-66.9,-88.3'
    UNION ALL SELECT 224427, 31517, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 224428, 31517, 'lair_fix_position', '1'
    UNION ALL SELECT 224429, 31517, 'lair_invisible', '1'
    UNION ALL SELECT 224430, 31517, 'lair_wave_size', '2'
    UNION ALL SELECT 224431, 31517, 'lair_passive_waves', '3'
    UNION ALL SELECT 224432, 31517, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 224433, 31517, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 224434, 31517, 'lair_sight', '16'
    UNION ALL SELECT 224435, 31517, 'creature_xp', '0'
    UNION ALL SELECT 224436, 31517, 'creature_health', '1000'
    UNION ALL SELECT 224437, 31517, 'creature_strength', '1000'
    UNION ALL SELECT 224438, 31517, 'creature_constitution', '1000'
    UNION ALL SELECT 224439, 31518, 'lair_cell', '4295401'
    UNION ALL SELECT 224440, 31518, 'lair_slot_positions', '154.1,-65.9,-126.3'
    UNION ALL SELECT 224441, 31518, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 224442, 31518, 'lair_fix_position', '1'
    UNION ALL SELECT 224443, 31518, 'lair_invisible', '1'
    UNION ALL SELECT 224444, 31518, 'lair_wave_size', '1'
    UNION ALL SELECT 224445, 31518, 'lair_passive_waves', '3'
    UNION ALL SELECT 224446, 31518, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 224447, 31518, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 224448, 31518, 'lair_sight', '16'
    UNION ALL SELECT 224449, 31518, 'creature_xp', '0'
    UNION ALL SELECT 224450, 31518, 'creature_health', '1000'
    UNION ALL SELECT 224451, 31518, 'creature_strength', '1000'
    UNION ALL SELECT 224452, 31518, 'creature_constitution', '1000'
    UNION ALL SELECT 224453, 31519, 'lair_cell', '4295402'
    UNION ALL SELECT 224454, 31519, 'lair_slot_positions', '182.2,-65.8,-101.1'
    UNION ALL SELECT 224455, 31519, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 224456, 31519, 'lair_fix_position', '1'
    UNION ALL SELECT 224457, 31519, 'lair_invisible', '1'
    UNION ALL SELECT 224458, 31519, 'lair_wave_size', '1'
    UNION ALL SELECT 224459, 31519, 'lair_passive_waves', '3'
    UNION ALL SELECT 224460, 31519, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 224461, 31519, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 224462, 31519, 'lair_sight', '16'
    UNION ALL SELECT 224463, 31519, 'creature_xp', '0'
    UNION ALL SELECT 224464, 31519, 'creature_health', '1000'
    UNION ALL SELECT 224465, 31519, 'creature_strength', '1000'
    UNION ALL SELECT 224466, 31519, 'creature_constitution', '1000'
    UNION ALL SELECT 224467, 31520, 'lair_cell', '4295402'
    UNION ALL SELECT 224468, 31520, 'lair_slot_positions', '171.2,-66.1,-97.1;173.2,-66.0,-98.1'
    UNION ALL SELECT 224469, 31520, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 224470, 31520, 'lair_fix_position', '1'
    UNION ALL SELECT 224471, 31520, 'lair_invisible', '1'
    UNION ALL SELECT 224472, 31520, 'lair_wave_size', '2'
    UNION ALL SELECT 224473, 31520, 'lair_passive_waves', '3'
    UNION ALL SELECT 224474, 31520, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 224475, 31520, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 224476, 31520, 'lair_sight', '16'
    UNION ALL SELECT 224477, 31520, 'creature_xp', '0'
    UNION ALL SELECT 224478, 31520, 'creature_health', '1000'
    UNION ALL SELECT 224479, 31520, 'creature_strength', '1000'
    UNION ALL SELECT 224480, 31520, 'creature_constitution', '1000'
    UNION ALL SELECT 224481, 31521, 'lair_cell', '4295403'
    UNION ALL SELECT 224482, 31521, 'lair_slot_positions', '51.1,-49.3,-98.4;52.1,-49.5,-96.4'
    UNION ALL SELECT 224483, 31521, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 224484, 31521, 'lair_fix_position', '1'
    UNION ALL SELECT 224485, 31521, 'lair_invisible', '1'
    UNION ALL SELECT 224486, 31521, 'lair_wave_size', '2'
    UNION ALL SELECT 224487, 31521, 'lair_passive_waves', '3'
    UNION ALL SELECT 224488, 31521, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 224489, 31521, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 224490, 31521, 'lair_sight', '16'
    UNION ALL SELECT 224491, 31521, 'creature_xp', '0'
    UNION ALL SELECT 224492, 31521, 'creature_health', '1000'
    UNION ALL SELECT 224493, 31521, 'creature_strength', '1000'
    UNION ALL SELECT 224494, 31521, 'creature_constitution', '1000'
    UNION ALL SELECT 224495, 31522, 'lair_cell', '4295404'
    UNION ALL SELECT 224496, 31522, 'lair_slot_positions', '75.2,-46.1,-137.4;77.2,-46.3,-138.4'
    UNION ALL SELECT 224497, 31522, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 224498, 31522, 'lair_fix_position', '1'
    UNION ALL SELECT 224499, 31522, 'lair_invisible', '1'
    UNION ALL SELECT 224500, 31522, 'lair_wave_size', '2'
    UNION ALL SELECT 224501, 31522, 'lair_passive_waves', '3'
    UNION ALL SELECT 224502, 31522, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 224503, 31522, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 224504, 31522, 'lair_sight', '16'
    UNION ALL SELECT 224505, 31522, 'creature_xp', '0'
    UNION ALL SELECT 224506, 31522, 'creature_health', '1000'
    UNION ALL SELECT 224507, 31522, 'creature_strength', '1000'
    UNION ALL SELECT 224508, 31522, 'creature_constitution', '1000'
    UNION ALL SELECT 224509, 31523, 'lair_cell', '6335642'
    UNION ALL SELECT 224510, 31523, 'lair_slot_positions', '3.7,-7.6,13.0;3.7,-9.3,15.0'
    UNION ALL SELECT 224511, 31523, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 224512, 31523, 'lair_fix_position', '1'
    UNION ALL SELECT 224513, 31523, 'lair_invisible', '1'
    UNION ALL SELECT 224514, 31523, 'lair_wave_size', '2'
    UNION ALL SELECT 224515, 31523, 'lair_passive_waves', '3'
    UNION ALL SELECT 224516, 31523, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 224517, 31523, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 224518, 31523, 'lair_sight', '16'
    UNION ALL SELECT 224519, 31523, 'creature_xp', '0'
    UNION ALL SELECT 224520, 31523, 'creature_health', '1000'
    UNION ALL SELECT 224521, 31523, 'creature_strength', '1000'
    UNION ALL SELECT 224522, 31523, 'creature_constitution', '1000'
    UNION ALL SELECT 224523, 31524, 'lair_cell', '6335643'
    UNION ALL SELECT 224524, 31524, 'lair_slot_positions', '7.5,-12.0,68.0;7.5,-12.0,66.0'
    UNION ALL SELECT 224525, 31524, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 224526, 31524, 'lair_fix_position', '1'
    UNION ALL SELECT 224527, 31524, 'lair_invisible', '1'
    UNION ALL SELECT 224528, 31524, 'lair_wave_size', '2'
    UNION ALL SELECT 224529, 31524, 'lair_passive_waves', '3'
    UNION ALL SELECT 224530, 31524, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 224531, 31524, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 224532, 31524, 'lair_sight', '16'
    UNION ALL SELECT 224533, 31524, 'creature_xp', '0'
    UNION ALL SELECT 224534, 31524, 'creature_health', '1000'
    UNION ALL SELECT 224535, 31524, 'creature_strength', '1000'
    UNION ALL SELECT 224536, 31524, 'creature_constitution', '1000'
    UNION ALL SELECT 224537, 31525, 'lair_cell', '6335643'
    UNION ALL SELECT 224538, 31525, 'lair_slot_positions', '4.5,-12.0,25.0;6.5,-12.0,25.0;2.5,-12.0,25.0'
    UNION ALL SELECT 224539, 31525, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 224540, 31525, 'lair_fix_position', '1'
    UNION ALL SELECT 224541, 31525, 'lair_invisible', '1'
    UNION ALL SELECT 224542, 31525, 'lair_wave_size', '3'
    UNION ALL SELECT 224543, 31525, 'lair_passive_waves', '3'
    UNION ALL SELECT 224544, 31525, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 224545, 31525, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 224546, 31525, 'lair_sight', '16'
    UNION ALL SELECT 224547, 31525, 'creature_xp', '0'
    UNION ALL SELECT 224548, 31525, 'creature_health', '1000'
    UNION ALL SELECT 224549, 31525, 'creature_strength', '1000'
    UNION ALL SELECT 224550, 31525, 'creature_constitution', '1000'
    UNION ALL SELECT 224551, 31526, 'lair_cell', '6335643'
    UNION ALL SELECT 224552, 31526, 'lair_slot_positions', '-17.5,-12.0,48.0;-17.5,-12.0,50.0;-19.5,-12.0,48.0'
    UNION ALL SELECT 224553, 31526, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 224554, 31526, 'lair_fix_position', '1'
    UNION ALL SELECT 224555, 31526, 'lair_invisible', '1'
    UNION ALL SELECT 224556, 31526, 'lair_wave_size', '3'
    UNION ALL SELECT 224557, 31526, 'lair_passive_waves', '3'
    UNION ALL SELECT 224558, 31526, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 224559, 31526, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 224560, 31526, 'lair_sight', '16'
    UNION ALL SELECT 224561, 31526, 'creature_xp', '0'
    UNION ALL SELECT 224562, 31526, 'creature_health', '1000'
    UNION ALL SELECT 224563, 31526, 'creature_strength', '1000'
    UNION ALL SELECT 224564, 31526, 'creature_constitution', '1000'
    UNION ALL SELECT 224565, 31527, 'lair_cell', '6335644'
    UNION ALL SELECT 224566, 31527, 'lair_slot_positions', '-29.5,-14.4,46.2;-27.5,-13.3,46.2'
    UNION ALL SELECT 224567, 31527, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 224568, 31527, 'lair_fix_position', '1'
    UNION ALL SELECT 224569, 31527, 'lair_invisible', '1'
    UNION ALL SELECT 224570, 31527, 'lair_wave_size', '2'
    UNION ALL SELECT 224571, 31527, 'lair_passive_waves', '3'
    UNION ALL SELECT 224572, 31527, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 224573, 31527, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 224574, 31527, 'lair_sight', '16'
    UNION ALL SELECT 224575, 31527, 'creature_xp', '0'
    UNION ALL SELECT 224576, 31527, 'creature_health', '1000'
    UNION ALL SELECT 224577, 31527, 'creature_strength', '1000'
    UNION ALL SELECT 224578, 31527, 'creature_constitution', '1000'
    UNION ALL SELECT 224579, 31528, 'lair_cell', '6335645'
    UNION ALL SELECT 224580, 31528, 'lair_slot_positions', '-61.2,-20.0,60.0;-61.2,-20.0,58.0;-59.2,-20.0,60.0'
    UNION ALL SELECT 224581, 31528, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 224582, 31528, 'lair_fix_position', '1'
    UNION ALL SELECT 224583, 31528, 'lair_invisible', '1'
    UNION ALL SELECT 224584, 31528, 'lair_wave_size', '3'
    UNION ALL SELECT 224585, 31528, 'lair_passive_waves', '3'
    UNION ALL SELECT 224586, 31528, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 224587, 31528, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 224588, 31528, 'lair_sight', '16'
    UNION ALL SELECT 224589, 31528, 'creature_xp', '0'
    UNION ALL SELECT 224590, 31528, 'creature_health', '1000'
    UNION ALL SELECT 224591, 31528, 'creature_strength', '1000'
    UNION ALL SELECT 224592, 31528, 'creature_constitution', '1000'
    UNION ALL SELECT 224593, 31529, 'lair_cell', '6335645'
    UNION ALL SELECT 224594, 31529, 'lair_slot_positions', '-73.2,-20.0,26.0;-71.2,-20.0,26.0;-72.2,-20.0,24.0'
    UNION ALL SELECT 224595, 31529, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 224596, 31529, 'lair_fix_position', '1'
    UNION ALL SELECT 224597, 31529, 'lair_invisible', '1'
    UNION ALL SELECT 224598, 31529, 'lair_wave_size', '3'
    UNION ALL SELECT 224599, 31529, 'lair_passive_waves', '3'
    UNION ALL SELECT 224600, 31529, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 224601, 31529, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 224602, 31529, 'lair_sight', '16'
    UNION ALL SELECT 224603, 31529, 'creature_xp', '0'
    UNION ALL SELECT 224604, 31529, 'creature_health', '1000'
    UNION ALL SELECT 224605, 31529, 'creature_strength', '1000'
    UNION ALL SELECT 224606, 31529, 'creature_constitution', '1000'
    UNION ALL SELECT 224607, 31530, 'lair_cell', '6335645'
    UNION ALL SELECT 224608, 31530, 'lair_slot_positions', '-49.2,-20.0,33.0;-49.2,-20.0,35.0'
    UNION ALL SELECT 224609, 31530, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 224610, 31530, 'lair_fix_position', '1'
    UNION ALL SELECT 224611, 31530, 'lair_invisible', '1'
    UNION ALL SELECT 224612, 31530, 'lair_wave_size', '2'
    UNION ALL SELECT 224613, 31530, 'lair_passive_waves', '3'
    UNION ALL SELECT 224614, 31530, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 224615, 31530, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 224616, 31530, 'lair_sight', '16'
    UNION ALL SELECT 224617, 31530, 'creature_xp', '0'
    UNION ALL SELECT 224618, 31530, 'creature_health', '1000'
    UNION ALL SELECT 224619, 31530, 'creature_strength', '1000'
    UNION ALL SELECT 224620, 31530, 'creature_constitution', '1000'
    UNION ALL SELECT 224621, 31531, 'lair_cell', '6335646'
    UNION ALL SELECT 224622, 31531, 'lair_slot_positions', '-65.2,-20.0,7.3;-67.2,-20.0,7.3;-65.2,-20.0,9.3'
    UNION ALL SELECT 224623, 31531, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 224624, 31531, 'lair_fix_position', '1'
    UNION ALL SELECT 224625, 31531, 'lair_invisible', '1'
    UNION ALL SELECT 224626, 31531, 'lair_wave_size', '3'
    UNION ALL SELECT 224627, 31531, 'lair_passive_waves', '3'
    UNION ALL SELECT 224628, 31531, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 224629, 31531, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 224630, 31531, 'lair_sight', '16'
    UNION ALL SELECT 224631, 31531, 'creature_xp', '0'
    UNION ALL SELECT 224632, 31531, 'creature_health', '1000'
    UNION ALL SELECT 224633, 31531, 'creature_strength', '1000'
    UNION ALL SELECT 224634, 31531, 'creature_constitution', '1000'
    UNION ALL SELECT 224635, 31532, 'lair_cell', '6335647'
    UNION ALL SELECT 224636, 31532, 'lair_slot_positions', '-55.2,-20.0,85.0;-55.2,-20.0,87.0;-55.2,-20.0,83.0'
    UNION ALL SELECT 224637, 31532, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 224638, 31532, 'lair_fix_position', '1'
    UNION ALL SELECT 224639, 31532, 'lair_invisible', '1'
    UNION ALL SELECT 224640, 31532, 'lair_wave_size', '3'
    UNION ALL SELECT 224641, 31532, 'lair_passive_waves', '3'
    UNION ALL SELECT 224642, 31532, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 224643, 31532, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 224644, 31532, 'lair_sight', '16'
    UNION ALL SELECT 224645, 31532, 'creature_xp', '0'
    UNION ALL SELECT 224646, 31532, 'creature_health', '1000'
    UNION ALL SELECT 224647, 31532, 'creature_strength', '1000'
    UNION ALL SELECT 224648, 31532, 'creature_constitution', '1000'
    UNION ALL SELECT 224649, 31533, 'lair_cell', '6335648'
    UNION ALL SELECT 224650, 31533, 'lair_slot_positions', '34.7,-12.0,46.0;32.7,-12.0,47.0'
    UNION ALL SELECT 224651, 31533, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 224652, 31533, 'lair_fix_position', '1'
    UNION ALL SELECT 224653, 31533, 'lair_invisible', '1'
    UNION ALL SELECT 224654, 31533, 'lair_wave_size', '2'
    UNION ALL SELECT 224655, 31533, 'lair_passive_waves', '3'
    UNION ALL SELECT 224656, 31533, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 224657, 31533, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 224658, 31533, 'lair_sight', '16'
    UNION ALL SELECT 224659, 31533, 'creature_xp', '0'
    UNION ALL SELECT 224660, 31533, 'creature_health', '1000'
    UNION ALL SELECT 224661, 31533, 'creature_strength', '1000'
    UNION ALL SELECT 224662, 31533, 'creature_constitution', '1000'
    UNION ALL SELECT 224663, 31534, 'lair_cell', '6335649'
    UNION ALL SELECT 224664, 31534, 'lair_slot_positions', '55.5,-12.0,79.0;57.5,-12.0,79.0;55.5,-12.0,81.0'
    UNION ALL SELECT 224665, 31534, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 224666, 31534, 'lair_fix_position', '1'
    UNION ALL SELECT 224667, 31534, 'lair_invisible', '1'
    UNION ALL SELECT 224668, 31534, 'lair_wave_size', '3'
    UNION ALL SELECT 224669, 31534, 'lair_passive_waves', '3'
    UNION ALL SELECT 224670, 31534, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 224671, 31534, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 224672, 31534, 'lair_sight', '16'
    UNION ALL SELECT 224673, 31534, 'creature_xp', '0'
    UNION ALL SELECT 224674, 31534, 'creature_health', '1000'
    UNION ALL SELECT 224675, 31534, 'creature_strength', '1000'
    UNION ALL SELECT 224676, 31534, 'creature_constitution', '1000'
    UNION ALL SELECT 224677, 31535, 'lair_cell', '6335650'
    UNION ALL SELECT 224678, 31535, 'lair_slot_positions', '45.5,-12.0,60.0;47.5,-12.0,59.0;44.5,-12.0,58.0'
    UNION ALL SELECT 224679, 31535, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 224680, 31535, 'lair_fix_position', '1'
    UNION ALL SELECT 224681, 31535, 'lair_invisible', '1'
    UNION ALL SELECT 224682, 31535, 'lair_wave_size', '3'
    UNION ALL SELECT 224683, 31535, 'lair_passive_waves', '3'
    UNION ALL SELECT 224684, 31535, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 224685, 31535, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 224686, 31535, 'lair_sight', '16'
    UNION ALL SELECT 224687, 31535, 'creature_xp', '0'
    UNION ALL SELECT 224688, 31535, 'creature_health', '1000'
    UNION ALL SELECT 224689, 31535, 'creature_strength', '1000'
    UNION ALL SELECT 224690, 31535, 'creature_constitution', '1000'
    UNION ALL SELECT 224691, 31536, 'lair_cell', '6335651'
    UNION ALL SELECT 224692, 31536, 'lair_slot_positions', '32.8,-20.0,118.0;34.8,-20.0,118.0'
    UNION ALL SELECT 224693, 31536, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 224694, 31536, 'lair_fix_position', '1'
    UNION ALL SELECT 224695, 31536, 'lair_invisible', '1'
    UNION ALL SELECT 224696, 31536, 'lair_wave_size', '2'
    UNION ALL SELECT 224697, 31536, 'lair_passive_waves', '3'
    UNION ALL SELECT 224698, 31536, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 224699, 31536, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 224700, 31536, 'lair_sight', '16'
    UNION ALL SELECT 224701, 31536, 'creature_xp', '0'
    UNION ALL SELECT 224702, 31536, 'creature_health', '1000'
    UNION ALL SELECT 224703, 31536, 'creature_strength', '1000'
    UNION ALL SELECT 224704, 31536, 'creature_constitution', '1000'
    UNION ALL SELECT 224705, 31537, 'lair_cell', '6335651'
    UNION ALL SELECT 224706, 31537, 'lair_slot_positions', '16.8,-20.0,144.0;14.8,-20.0,144.0;16.8,-20.0,142.0'
    UNION ALL SELECT 224707, 31537, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 224708, 31537, 'lair_fix_position', '1'
    UNION ALL SELECT 224709, 31537, 'lair_invisible', '1'
    UNION ALL SELECT 224710, 31537, 'lair_wave_size', '3'
    UNION ALL SELECT 224711, 31537, 'lair_passive_waves', '3'
    UNION ALL SELECT 224712, 31537, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 224713, 31537, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 224714, 31537, 'lair_sight', '16'
    UNION ALL SELECT 224715, 31537, 'creature_xp', '0'
    UNION ALL SELECT 224716, 31537, 'creature_health', '1000'
    UNION ALL SELECT 224717, 31537, 'creature_strength', '1000'
    UNION ALL SELECT 224718, 31537, 'creature_constitution', '1000'
    UNION ALL SELECT 224719, 31538, 'lair_cell', '6335651'
    UNION ALL SELECT 224720, 31538, 'lair_slot_positions', '39.8,-20.0,140.0;41.8,-20.0,140.0;37.8,-20.0,139.0'
    UNION ALL SELECT 224721, 31538, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 224722, 31538, 'lair_fix_position', '1'
    UNION ALL SELECT 224723, 31538, 'lair_invisible', '1'
    UNION ALL SELECT 224724, 31538, 'lair_wave_size', '3'
    UNION ALL SELECT 224725, 31538, 'lair_passive_waves', '3'
    UNION ALL SELECT 224726, 31538, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 224727, 31538, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 224728, 31538, 'lair_sight', '16'
    UNION ALL SELECT 224729, 31538, 'creature_xp', '0'
    UNION ALL SELECT 224730, 31538, 'creature_health', '1000'
    UNION ALL SELECT 224731, 31538, 'creature_strength', '1000'
    UNION ALL SELECT 224732, 31538, 'creature_constitution', '1000'
    UNION ALL SELECT 224733, 31539, 'lair_cell', '6335652'
    UNION ALL SELECT 224734, 31539, 'lair_slot_positions', '55.5,-12.0,12.3;57.5,-12.0,12.3'
    UNION ALL SELECT 224735, 31539, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 224736, 31539, 'lair_fix_position', '1'
    UNION ALL SELECT 224737, 31539, 'lair_invisible', '1'
    UNION ALL SELECT 224738, 31539, 'lair_wave_size', '2'
    UNION ALL SELECT 224739, 31539, 'lair_passive_waves', '3'
    UNION ALL SELECT 224740, 31539, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 224741, 31539, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 224742, 31539, 'lair_sight', '16'
    UNION ALL SELECT 224743, 31539, 'creature_xp', '0'
    UNION ALL SELECT 224744, 31539, 'creature_health', '1000'
    UNION ALL SELECT 224745, 31539, 'creature_strength', '1000'
    UNION ALL SELECT 224746, 31539, 'creature_constitution', '1000'
    UNION ALL SELECT 224747, 31540, 'lair_cell', '6335652'
    UNION ALL SELECT 224748, 31540, 'lair_slot_positions', '17.5,-12.0,3.3;19.5,-12.0,4.3;17.5,-12.0,1.3'
    UNION ALL SELECT 224749, 31540, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 224750, 31540, 'lair_fix_position', '1'
    UNION ALL SELECT 224751, 31540, 'lair_invisible', '1'
    UNION ALL SELECT 224752, 31540, 'lair_wave_size', '3'
    UNION ALL SELECT 224753, 31540, 'lair_passive_waves', '3'
    UNION ALL SELECT 224754, 31540, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 224755, 31540, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 224756, 31540, 'lair_sight', '16'
    UNION ALL SELECT 224757, 31540, 'creature_xp', '0'
    UNION ALL SELECT 224758, 31540, 'creature_health', '1000'
    UNION ALL SELECT 224759, 31540, 'creature_strength', '1000'
    UNION ALL SELECT 224760, 31540, 'creature_constitution', '1000'
    UNION ALL SELECT 224761, 31541, 'lair_cell', '6335652'
    UNION ALL SELECT 224762, 31541, 'lair_slot_positions', '29.5,-12.0,23.3;27.5,-12.0,24.3;27.5,-12.0,22.3'
    UNION ALL SELECT 224763, 31541, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 224764, 31541, 'lair_fix_position', '1'
    UNION ALL SELECT 224765, 31541, 'lair_invisible', '1'
    UNION ALL SELECT 224766, 31541, 'lair_wave_size', '3'
    UNION ALL SELECT 224767, 31541, 'lair_passive_waves', '3'
    UNION ALL SELECT 224768, 31541, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 224769, 31541, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 224770, 31541, 'lair_sight', '16'
    UNION ALL SELECT 224771, 31541, 'creature_xp', '0'
    UNION ALL SELECT 224772, 31541, 'creature_health', '1000'
    UNION ALL SELECT 224773, 31541, 'creature_strength', '1000'
    UNION ALL SELECT 224774, 31541, 'creature_constitution', '1000'
    UNION ALL SELECT 224775, 31542, 'lair_cell', '6335653'
    UNION ALL SELECT 224776, 31542, 'lair_slot_positions', '1.5,-17.1,2.2;-0.5,-18.2,2.2'
    UNION ALL SELECT 224777, 31542, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 224778, 31542, 'lair_fix_position', '1'
    UNION ALL SELECT 224779, 31542, 'lair_invisible', '1'
    UNION ALL SELECT 224780, 31542, 'lair_wave_size', '2'
    UNION ALL SELECT 224781, 31542, 'lair_passive_waves', '3'
    UNION ALL SELECT 224782, 31542, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 224783, 31542, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 224784, 31542, 'lair_sight', '16'
    UNION ALL SELECT 224785, 31542, 'creature_xp', '0'
    UNION ALL SELECT 224786, 31542, 'creature_health', '1000'
    UNION ALL SELECT 224787, 31542, 'creature_strength', '1000'
    UNION ALL SELECT 224788, 31542, 'creature_constitution', '1000'
    UNION ALL SELECT 224789, 31543, 'lair_cell', '6335654'
    UNION ALL SELECT 224790, 31543, 'lair_slot_positions', '-18.5,-20.0,-2.7;-16.5,-20.0,-2.7'
    UNION ALL SELECT 224791, 31543, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 224792, 31543, 'lair_fix_position', '1'
    UNION ALL SELECT 224793, 31543, 'lair_invisible', '1'
    UNION ALL SELECT 224794, 31543, 'lair_wave_size', '2'
    UNION ALL SELECT 224795, 31543, 'lair_passive_waves', '3'
    UNION ALL SELECT 224796, 31543, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 224797, 31543, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 224798, 31543, 'lair_sight', '16'
    UNION ALL SELECT 224799, 31543, 'creature_xp', '0'
    UNION ALL SELECT 224800, 31543, 'creature_health', '1000'
    UNION ALL SELECT 224801, 31543, 'creature_strength', '1000'
    UNION ALL SELECT 224802, 31543, 'creature_constitution', '1000'
    UNION ALL SELECT 224803, 31544, 'lair_cell', '6335655'
    UNION ALL SELECT 224804, 31544, 'lair_slot_positions', '-29.3,-20.0,3.2;-27.3,-20.0,3.2'
    UNION ALL SELECT 224805, 31544, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 224806, 31544, 'lair_fix_position', '1'
    UNION ALL SELECT 224807, 31544, 'lair_invisible', '1'
    UNION ALL SELECT 224808, 31544, 'lair_wave_size', '2'
    UNION ALL SELECT 224809, 31544, 'lair_passive_waves', '3'
    UNION ALL SELECT 224810, 31544, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 224811, 31544, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 224812, 31544, 'lair_sight', '16'
    UNION ALL SELECT 224813, 31544, 'creature_xp', '0'
    UNION ALL SELECT 224814, 31544, 'creature_health', '1000'
    UNION ALL SELECT 224815, 31544, 'creature_strength', '1000'
    UNION ALL SELECT 224816, 31544, 'creature_constitution', '1000'
    UNION ALL SELECT 224817, 31545, 'lair_cell', '6335656'
    UNION ALL SELECT 224818, 31545, 'lair_slot_positions', '-31.3,-20.0,67.0'
    UNION ALL SELECT 224819, 31545, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 224820, 31545, 'lair_fix_position', '1'
    UNION ALL SELECT 224821, 31545, 'lair_invisible', '1'
    UNION ALL SELECT 224822, 31545, 'lair_wave_size', '1'
    UNION ALL SELECT 224823, 31545, 'lair_passive_waves', '3'
    UNION ALL SELECT 224824, 31545, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 224825, 31545, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 224826, 31545, 'lair_sight', '16'
    UNION ALL SELECT 224827, 31545, 'creature_xp', '0'
    UNION ALL SELECT 224828, 31545, 'creature_health', '1000'
    UNION ALL SELECT 224829, 31545, 'creature_strength', '1000'
    UNION ALL SELECT 224830, 31545, 'creature_constitution', '1000'
    UNION ALL SELECT 224831, 31546, 'lair_cell', '6335656'
    UNION ALL SELECT 224832, 31546, 'lair_slot_positions', '-30.3,-20.0,78.0'
    UNION ALL SELECT 224833, 31546, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 224834, 31546, 'lair_fix_position', '1'
    UNION ALL SELECT 224835, 31546, 'lair_invisible', '1'
    UNION ALL SELECT 224836, 31546, 'lair_wave_size', '1'
    UNION ALL SELECT 224837, 31546, 'lair_passive_waves', '3'
    UNION ALL SELECT 224838, 31546, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 224839, 31546, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 224840, 31546, 'lair_sight', '16'
    UNION ALL SELECT 224841, 31546, 'creature_xp', '0'
    UNION ALL SELECT 224842, 31546, 'creature_health', '1000'
    UNION ALL SELECT 224843, 31546, 'creature_strength', '1000'
    UNION ALL SELECT 224844, 31546, 'creature_constitution', '1000'
    UNION ALL SELECT 224845, 31547, 'lair_cell', '6335656'
    UNION ALL SELECT 224846, 31547, 'lair_slot_positions', '-30.3,-20.0,56.0'
    UNION ALL SELECT 224847, 31547, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 224848, 31547, 'lair_fix_position', '1'
    UNION ALL SELECT 224849, 31547, 'lair_invisible', '1'
    UNION ALL SELECT 224850, 31547, 'lair_wave_size', '1'
    UNION ALL SELECT 224851, 31547, 'lair_passive_waves', '3'
    UNION ALL SELECT 224852, 31547, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 224853, 31547, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 224854, 31547, 'lair_sight', '16'
    UNION ALL SELECT 224855, 31547, 'creature_xp', '0'
    UNION ALL SELECT 224856, 31547, 'creature_health', '1000'
    UNION ALL SELECT 224857, 31547, 'creature_strength', '1000'
    UNION ALL SELECT 224858, 31547, 'creature_constitution', '1000'
    UNION ALL SELECT 224859, 31548, 'lair_cell', '6335656'
    UNION ALL SELECT 224860, 31548, 'lair_slot_positions', '-30.3,-20.0,62.0'
    UNION ALL SELECT 224861, 31548, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 224862, 31548, 'lair_fix_position', '1'
    UNION ALL SELECT 224863, 31548, 'lair_invisible', '1'
    UNION ALL SELECT 224864, 31548, 'lair_wave_size', '1'
    UNION ALL SELECT 224865, 31548, 'lair_passive_waves', '3'
    UNION ALL SELECT 224866, 31548, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 224867, 31548, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 224868, 31548, 'lair_sight', '16'
    UNION ALL SELECT 224869, 31548, 'creature_xp', '0'
    UNION ALL SELECT 224870, 31548, 'creature_health', '1000'
    UNION ALL SELECT 224871, 31548, 'creature_strength', '1000'
    UNION ALL SELECT 224872, 31548, 'creature_constitution', '1000'
    UNION ALL SELECT 224873, 31549, 'lair_cell', '6335657'
    UNION ALL SELECT 224874, 31549, 'lair_slot_positions', '-8.2,-20.0,116.0;-10.2,-20.0,117.0;-10.2,-20.0,115.0'
    UNION ALL SELECT 224875, 31549, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 224876, 31549, 'lair_fix_position', '1'
    UNION ALL SELECT 224877, 31549, 'lair_invisible', '1'
    UNION ALL SELECT 224878, 31549, 'lair_wave_size', '3'
    UNION ALL SELECT 224879, 31549, 'lair_passive_waves', '3'
    UNION ALL SELECT 224880, 31549, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 224881, 31549, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 224882, 31549, 'lair_sight', '16'
    UNION ALL SELECT 224883, 31549, 'creature_xp', '0'
    UNION ALL SELECT 224884, 31549, 'creature_health', '1000'
    UNION ALL SELECT 224885, 31549, 'creature_strength', '1000'
    UNION ALL SELECT 224886, 31549, 'creature_constitution', '1000'
    UNION ALL SELECT 224887, 31550, 'lair_cell', '6335657'
    UNION ALL SELECT 224888, 31550, 'lair_slot_positions', '-36.2,-20.0,97.0;-36.2,-20.0,99.0'
    UNION ALL SELECT 224889, 31550, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 224890, 31550, 'lair_fix_position', '1'
    UNION ALL SELECT 224891, 31550, 'lair_invisible', '1'
    UNION ALL SELECT 224892, 31550, 'lair_wave_size', '2'
    UNION ALL SELECT 224893, 31550, 'lair_passive_waves', '3'
    UNION ALL SELECT 224894, 31550, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 224895, 31550, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 224896, 31550, 'lair_sight', '16'
    UNION ALL SELECT 224897, 31550, 'creature_xp', '0'
    UNION ALL SELECT 224898, 31550, 'creature_health', '1000'
    UNION ALL SELECT 224899, 31550, 'creature_strength', '1000'
    UNION ALL SELECT 224900, 31550, 'creature_constitution', '1000'
    UNION ALL SELECT 224901, 31551, 'lair_cell', '6335657'
    UNION ALL SELECT 224902, 31551, 'lair_slot_positions', '-35.2,-20.0,122.0;-37.2,-20.0,122.0'
    UNION ALL SELECT 224903, 31551, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 224904, 31551, 'lair_fix_position', '1'
    UNION ALL SELECT 224905, 31551, 'lair_invisible', '1'
    UNION ALL SELECT 224906, 31551, 'lair_wave_size', '2'
    UNION ALL SELECT 224907, 31551, 'lair_passive_waves', '3'
    UNION ALL SELECT 224908, 31551, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 224909, 31551, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 224910, 31551, 'lair_sight', '16'
    UNION ALL SELECT 224911, 31551, 'creature_xp', '0'
    UNION ALL SELECT 224912, 31551, 'creature_health', '1000'
    UNION ALL SELECT 224913, 31551, 'creature_strength', '1000'
    UNION ALL SELECT 224914, 31551, 'creature_constitution', '1000'
    UNION ALL SELECT 224915, 31552, 'lair_cell', '6335658'
    UNION ALL SELECT 224916, 31552, 'lair_slot_positions', '-3.3,-20.0,84.0;-3.3,-20.0,82.0;-5.3,-20.0,85.0'
    UNION ALL SELECT 224917, 31552, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 224918, 31552, 'lair_fix_position', '1'
    UNION ALL SELECT 224919, 31552, 'lair_invisible', '1'
    UNION ALL SELECT 224920, 31552, 'lair_wave_size', '3'
    UNION ALL SELECT 224921, 31552, 'lair_passive_waves', '3'
    UNION ALL SELECT 224922, 31552, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 224923, 31552, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 224924, 31552, 'lair_sight', '16'
    UNION ALL SELECT 224925, 31552, 'creature_xp', '0'
    UNION ALL SELECT 224926, 31552, 'creature_health', '1000'
    UNION ALL SELECT 224927, 31552, 'creature_strength', '1000'
    UNION ALL SELECT 224928, 31552, 'creature_constitution', '1000'
    UNION ALL SELECT 224929, 31553, 'lair_cell', '6335659'
    UNION ALL SELECT 224930, 31553, 'lair_slot_positions', '-1.5,-20.0,75.0;-1.5,-20.0,73.0;0.5,-20.0,75.0'
    UNION ALL SELECT 224931, 31553, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 224932, 31553, 'lair_fix_position', '1'
    UNION ALL SELECT 224933, 31553, 'lair_invisible', '1'
    UNION ALL SELECT 224934, 31553, 'lair_wave_size', '3'
    UNION ALL SELECT 224935, 31553, 'lair_passive_waves', '3'
    UNION ALL SELECT 224936, 31553, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 224937, 31553, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 224938, 31553, 'lair_sight', '16'
    UNION ALL SELECT 224939, 31553, 'creature_xp', '0'
    UNION ALL SELECT 224940, 31553, 'creature_health', '1000'
    UNION ALL SELECT 224941, 31553, 'creature_strength', '1000'
    UNION ALL SELECT 224942, 31553, 'creature_constitution', '1000'
    UNION ALL SELECT 224943, 31554, 'lair_cell', '6335660'
    UNION ALL SELECT 224944, 31554, 'lair_slot_positions', '22.5,-13.3,71.2;24.5,-12.2,71.2;20.5,-14.4,71.2'
    UNION ALL SELECT 224945, 31554, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 224946, 31554, 'lair_fix_position', '1'
    UNION ALL SELECT 224947, 31554, 'lair_invisible', '1'
    UNION ALL SELECT 224948, 31554, 'lair_wave_size', '3'
    UNION ALL SELECT 224949, 31554, 'lair_passive_waves', '3'
    UNION ALL SELECT 224950, 31554, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 224951, 31554, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 224952, 31554, 'lair_sight', '16'
    UNION ALL SELECT 224953, 31554, 'creature_xp', '0'
    UNION ALL SELECT 224954, 31554, 'creature_health', '1000'
    UNION ALL SELECT 224955, 31554, 'creature_strength', '1000'
    UNION ALL SELECT 224956, 31554, 'creature_constitution', '1000'
  ) v INNER JOIN attributes a ON (a.name = v.name);

SET FOREIGN_KEY_CHECKS = @park_checks;

-- rori: kobola_mine, cobral_bunker, garyn_bunker, torton_cave, bark_mite_cave, borgle_cave, black_sun_outpost
-- who stands where: reconstructed
-- the old keys of these tables point to tables that nothing fills any more (docs/SPAWNS.md)
SET @park_checks = @@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS = 0;

INSERT IGNORE INTO creature_groups (id, creature_group_id, creature_id) VALUES
  (31555, 31555, 7714),
  (31556, 31556, 7716),
  (31557, 31556, 7714),
  (31558, 31557, 11422),
  (31559, 31557, 7714),
  (31560, 31558, 11422),
  (31561, 31558, 7715),
  (31562, 31559, 11422),
  (31563, 31560, 11423),
  (31564, 31560, 11422),
  (31565, 31561, 11424),
  (31566, 31561, 7714),
  (31567, 31562, 11425),
  (31568, 31563, 11424),
  (31569, 31564, 11423),
  (31570, 31565, 11422),
  (31571, 31566, 11406),
  (31572, 31567, 11407),
  (31573, 31567, 11406),
  (31574, 31568, 11408),
  (31575, 31568, 11409),
  (31576, 31569, 11409),
  (31577, 31570, 11410),
  (31578, 31570, 11409),
  (31579, 31571, 11411),
  (31580, 31571, 11410),
  (31581, 31572, 11413),
  (31582, 31573, 11412),
  (31583, 31574, 11411),
  (31584, 31575, 11410),
  (31585, 31576, 11414),
  (31586, 31576, 11415),
  (31587, 31577, 11415),
  (31588, 31578, 11416),
  (31589, 31578, 7706),
  (31590, 31579, 11417),
  (31591, 31579, 7706),
  (31592, 31580, 11419),
  (31593, 31580, 11418),
  (31594, 31581, 11421),
  (31595, 31582, 11420),
  (31596, 31583, 11419),
  (31597, 31584, 11418),
  (31598, 31585, 25722),
  (31599, 31586, 25723),
  (31600, 31586, 25722),
  (31601, 31587, 25723),
  (31602, 31588, 25724),
  (31603, 31588, 25723),
  (31604, 31589, 25724),
  (31605, 31589, 25725),
  (31606, 31590, 25727),
  (31607, 31591, 25725),
  (31608, 31592, 25726),
  (31609, 31593, 3702),
  (31610, 31594, 3713),
  (31611, 31595, 3701),
  (31612, 31596, 25731),
  (31613, 31596, 3713),
  (31614, 31597, 5713),
  (31615, 31597, 3701),
  (31616, 31598, 25732),
  (31617, 31598, 25731),
  (31618, 31599, 25733),
  (31619, 31599, 25731),
  (31620, 31600, 5711),
  (31621, 31600, 5713),
  (31622, 31601, 25734),
  (31623, 31602, 25732),
  (31624, 31603, 25733),
  (31625, 31604, 3722),
  (31626, 31604, 3723),
  (31627, 31605, 25728),
  (31628, 31605, 3722),
  (31629, 31606, 25729),
  (31630, 31606, 25728),
  (31631, 31607, 5712),
  (31632, 31607, 25729),
  (31633, 31608, 19506),
  (31634, 31608, 25729),
  (31635, 31609, 25730),
  (31636, 31610, 5712),
  (31637, 31611, 19506),
  (31638, 31612, 25729),
  (31639, 31613, 19504),
  (31640, 31614, 19504),
  (31641, 31615, 19504),
  (31642, 31615, 19505),
  (31643, 31616, 19505),
  (31644, 31617, 25752),
  (31645, 31617, 19505),
  (31646, 31617, 19504),
  (31647, 31618, 25752),
  (31648, 31619, 25752);

INSERT IGNORE INTO lair_templates (id, lair_object_string, stf_name, stf_file, stf_detail_name, stf_detail_file) VALUES
  (31555, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31556, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31557, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31558, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31559, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31560, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31561, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31562, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31563, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31564, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31565, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31566, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31567, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31568, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31569, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31570, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31571, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31572, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31573, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31574, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31575, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31576, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31577, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31578, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31579, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31580, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31581, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31582, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31583, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31584, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31585, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31586, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31587, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31588, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31589, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31590, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31591, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31592, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31593, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31594, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31595, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31596, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31597, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31598, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31599, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31600, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31601, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31602, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31603, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31604, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31605, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31606, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31607, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31608, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31609, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31610, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31611, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31612, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31613, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31614, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31615, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31616, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31617, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31618, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31619, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31620, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31621, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31622, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31623, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31624, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31625, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31626, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31627, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31628, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31629, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31630, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31631, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31632, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31633, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31634, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31635, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31636, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31637, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31638, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31639, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31640, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31641, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31642, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31643, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31644, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31645, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31646, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31647, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31648, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31649, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31650, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31651, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31652, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31653, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31654, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31655, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31656, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31657, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31658, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31659, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31660, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31661, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31662, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31663, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31664, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31665, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31666, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31667, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31668, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31669, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31670, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31671, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31672, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31673, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31674, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31675, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31676, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31677, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31678, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31679, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31680, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31681, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31682, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31683, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31684, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', '');

INSERT IGNORE INTO lairs (id, creature_spawn_region, family, faction, lair_template, creature_group, count, spawn_x, spawn_y, spawn_z, spawn_dir_Y, spawn_dir_W) VALUES
  (31555, 808, 9, 1, 31555, 31555, 1, 34.2, -45.1, -68.5, 1, 0),
  (31556, 808, 9, 1, 31556, 31556, 1, 57.2, -50.4, -5.5, 1, 0),
  (31557, 808, 9, 1, 31557, 31557, 1, 73.4, -60.1, -8.7, 1, 0),
  (31558, 808, 9, 1, 31558, 31558, 1, 71.4, -73.4, -49.7, 1, 0),
  (31559, 808, 9, 1, 31559, 31559, 1, 92.4, -76.0, -71.4, 1, 0),
  (31560, 808, 9, 1, 31560, 31557, 1, 62.4, -75.2, -57.4, 1, 0),
  (31561, 808, 9, 1, 31561, 31558, 1, 94.9, -46.8, -113.2, 1, 0),
  (31562, 808, 9, 1, 31562, 31560, 1, 52.8, -73.6, -107.9, 1, 0),
  (31563, 808, 9, 1, 31563, 31561, 1, 91.3, -67.0, -137.0, 1, 0),
  (31564, 808, 9, 1, 31564, 31560, 1, 132.1, -66.7, -109.3, 1, 0),
  (31565, 808, 9, 1, 31565, 31561, 1, 155.1, -65.6, -129.3, 1, 0),
  (31566, 808, 9, 1, 31566, 31562, 1, 189.2, -65.7, -95.1, 1, 0),
  (31567, 808, 9, 1, 31567, 31563, 1, 178.2, -66.1, -99.1, 1, 0),
  (31568, 808, 9, 1, 31568, 31564, 1, 193.2, -66.9, -106.1, 1, 0),
  (31569, 808, 9, 1, 31569, 31565, 1, 185.2, -65.7, -104.1, 1, 0),
  (31570, 808, 9, 1, 31570, 31559, 1, 51.1, -50.9, -80.4, 1, 0),
  (31571, 808, 9, 1, 31571, 31560, 1, 90.2, -46.5, -146.4, 1, 0),
  (31572, 808, 9, 1, 31572, 31566, 1, -3.2, 0.2, 2.5, 1, 0),
  (31573, 808, 9, 1, 31573, 31567, 1, 2.2, 0.2, -4.0, 1, 0),
  (31574, 808, 9, 1, 31574, 31566, 1, 3.0, -3.2, 4.0, 1, 0),
  (31575, 808, 9, 1, 31575, 31568, 1, 3.0, -13.8, -4.5, 1, 0),
  (31576, 808, 9, 1, 31576, 31569, 1, 4.5, -13.8, 6.5, 1, 0),
  (31577, 808, 9, 1, 31577, 31568, 1, -6.5, -13.8, 5.5, 1, 0),
  (31578, 808, 9, 1, 31578, 31570, 1, -6.0, -17.2, -3.0, 1, 0),
  (31579, 808, 9, 1, 31579, 31571, 1, -0.0, -20.7, 9.5, 1, 0),
  (31580, 808, 9, 1, 31580, 31572, 1, 1.5, -20.8, 20.7, 1, 0),
  (31581, 808, 9, 1, 31581, 31573, 1, -2.5, -20.8, 31.7, 1, 0),
  (31582, 808, 9, 1, 31582, 31574, 1, 6.5, -20.8, 28.7, 1, 0),
  (31583, 808, 9, 1, 31583, 31575, 1, -3.5, -20.8, 24.7, 1, 0),
  (31584, 808, 9, 1, 31584, 31576, 1, -2.2, 0.2, 2.5, 1, 0),
  (31585, 808, 9, 1, 31585, 31577, 1, 3.2, 0.2, -4.0, 1, 0),
  (31586, 808, 9, 1, 31586, 31578, 1, 3.0, -3.2, 4.0, 1, 0),
  (31587, 808, 9, 1, 31587, 31579, 1, -3.0, -6.8, -3.2, 1, 0),
  (31588, 808, 9, 1, 31588, 31578, 1, 5.5, -6.8, -14.2, 1, 0),
  (31589, 808, 9, 1, 31589, 31579, 1, -6.5, -6.8, -15.2, 1, 0),
  (31590, 808, 9, 1, 31590, 31578, 1, 4.5, -6.8, -8.2, 1, 0),
  (31591, 808, 9, 1, 31591, 31580, 1, -2.0, -13.8, 7.0, 1, 0),
  (31592, 808, 9, 1, 31592, 31581, 1, -5.5, -13.8, -6.5, 1, 0),
  (31593, 808, 9, 1, 31593, 31582, 1, 2.5, -13.8, -14.5, 1, 0),
  (31594, 808, 9, 1, 31594, 31583, 1, 1.5, -13.8, 1.5, 1, 0),
  (31595, 808, 9, 1, 31595, 31584, 1, -5.5, -13.8, -14.5, 1, 0),
  (31596, 808, 9, 1, 31596, 31585, 1, -8.1, -22.7, -29.3, 1, 0),
  (31597, 808, 9, 1, 31597, 31586, 1, 9.8, -32.9, -69.0, 1, 0),
  (31598, 808, 9, 1, 31598, 31587, 1, 40.5, -38.2, -50.1, 1, 0),
  (31599, 808, 9, 1, 31599, 31586, 1, 67.1, -41.6, -134.8, 1, 0),
  (31600, 808, 9, 1, 31600, 31587, 1, -9.9, -37.0, -131.8, 1, 0),
  (31601, 808, 9, 1, 31601, 31586, 1, 33.1, -51.5, -183.8, 1, 0),
  (31602, 808, 9, 1, 31602, 31588, 1, 2.5, -56.3, -182.3, 1, 0),
  (31603, 808, 9, 1, 31603, 31589, 1, -11.5, -55.6, -227.5, 1, 0),
  (31604, 808, 9, 1, 31604, 31588, 1, -115.0, -61.1, -129.8, 1, 0),
  (31605, 808, 9, 1, 31605, 31589, 1, -50.0, -62.8, -188.8, 1, 0),
  (31606, 808, 9, 1, 31606, 31588, 1, -120.0, -61.6, -200.8, 1, 0),
  (31607, 808, 9, 1, 31607, 31590, 1, -59.5, -62.1, -87.3, 1, 0),
  (31608, 808, 9, 1, 31608, 31591, 1, -48.5, -61.7, -83.3, 1, 0),
  (31609, 808, 9, 1, 31609, 31592, 1, -55.5, -60.6, -98.3, 1, 0),
  (31610, 808, 9, 1, 31610, 31589, 1, -16.8, -70.7, -139.7, 1, 0),
  (31611, 808, 9, 1, 31611, 31588, 1, -84.9, -92.1, -98.0, 1, 0),
  (31612, 808, 9, 1, 31612, 31593, 1, 56.2, -50.1, -9.5, 1, 0),
  (31613, 808, 9, 1, 31613, 31594, 1, 28.2, -43.5, -69.5, 1, 0),
  (31614, 808, 9, 1, 31614, 31595, 1, 70.4, -68.2, -35.7, 1, 0),
  (31615, 808, 9, 1, 31615, 31596, 1, 93.4, -61.2, -7.7, 1, 0),
  (31616, 808, 9, 1, 31616, 31597, 1, 63.4, -76.5, -83.4, 1, 0),
  (31617, 808, 9, 1, 31617, 31595, 1, 93.4, -74.4, -56.4, 1, 0),
  (31618, 808, 9, 1, 31618, 31596, 1, 81.9, -46.6, -109.2, 1, 0),
  (31619, 808, 9, 1, 31619, 31598, 1, 59.8, -67.2, -130.9, 1, 0),
  (31620, 808, 9, 1, 31620, 31599, 1, 76.3, -65.9, -139.0, 1, 0),
  (31621, 808, 9, 1, 31621, 31600, 1, 113.1, -67.2, -90.3, 1, 0),
  (31622, 808, 9, 1, 31622, 31598, 1, 155.1, -65.6, -129.3, 1, 0),
  (31623, 808, 9, 1, 31623, 31599, 1, 117.1, -66.7, -129.3, 1, 0),
  (31624, 808, 9, 1, 31624, 31601, 1, 189.2, -65.7, -95.1, 1, 0),
  (31625, 808, 9, 1, 31625, 31602, 1, 178.2, -66.1, -99.1, 1, 0),
  (31626, 808, 9, 1, 31626, 31603, 1, 192.2, -66.9, -106.1, 1, 0),
  (31627, 808, 9, 1, 31627, 31597, 1, 49.1, -51.5, -91.4, 1, 0),
  (31628, 808, 9, 1, 31628, 31600, 1, 90.2, -47.1, -139.4, 1, 0),
  (31629, 808, 9, 1, 31629, 31604, 1, -11.1, -34.6, -38.3, 1, 0),
  (31630, 808, 9, 1, 31630, 31605, 1, 8.8, -40.8, -62.0, 1, 0),
  (31631, 808, 9, 1, 31631, 31606, 1, 49.5, -46.9, -54.1, 1, 0),
  (31632, 808, 9, 1, 31632, 31605, 1, 50.1, -47.5, -118.8, 1, 0),
  (31633, 808, 9, 1, 31633, 31606, 1, 19.1, -62.4, -180.8, 1, 0),
  (31634, 808, 9, 1, 31634, 31605, 1, -8.9, -44.9, -133.8, 1, 0),
  (31635, 808, 9, 1, 31635, 31606, 1, 74.1, -58.7, -164.8, 1, 0),
  (31636, 808, 9, 1, 31636, 31607, 1, -14.5, -64.1, -183.3, 1, 0),
  (31637, 808, 9, 1, 31637, 31608, 1, -17.5, -65.7, -239.5, 1, 0),
  (31638, 808, 9, 1, 31638, 31607, 1, -103.0, -70.5, -123.8, 1, 0),
  (31639, 808, 9, 1, 31639, 31608, 1, -62.0, -70.2, -201.8, 1, 0),
  (31640, 808, 9, 1, 31640, 31607, 1, -121.0, -69.8, -190.8, 1, 0),
  (31641, 808, 9, 1, 31641, 31608, 1, -72.0, -70.8, -156.8, 1, 0),
  (31642, 808, 9, 1, 31642, 31609, 1, -29.5, -69.7, -99.3, 1, 0),
  (31643, 808, 9, 1, 31643, 31610, 1, -19.5, -69.6, -93.3, 1, 0),
  (31644, 808, 9, 1, 31644, 31611, 1, -40.5, -70.0, -95.3, 1, 0),
  (31645, 808, 9, 1, 31645, 31612, 1, -33.5, -70.4, -110.3, 1, 0),
  (31646, 808, 9, 1, 31646, 31607, 1, -47.8, -87.0, -149.7, 1, 0),
  (31647, 808, 9, 1, 31647, 31608, 1, -82.9, -100.0, -102.0, 1, 0),
  (31648, 808, 9, 1, 31648, 31613, 1, 12.5, -12.0, 33.4, 1, 0),
  (31649, 808, 9, 1, 31649, 31614, 1, 50.5, -12.0, 56.3, 1, 0),
  (31650, 808, 9, 1, 31650, 31613, 1, -2.5, -12.0, 59.0, 1, 0),
  (31651, 808, 9, 1, 31651, 31615, 1, 12.5, -12.0, 99.1, 1, 0),
  (31652, 808, 9, 1, 31652, 31616, 1, -1.4, -12.0, 115.0, 1, 0),
  (31653, 808, 9, 1, 31653, 31615, 1, -11.4, -12.0, 101.1, 1, 0),
  (31654, 808, 9, 1, 31654, 31616, 1, 52.5, -20.0, 110.4, 1, 0),
  (31655, 808, 9, 1, 31655, 31615, 1, 49.8, -20.0, 147.0, 1, 0),
  (31656, 808, 9, 1, 31656, 31616, 1, 83.5, -20.0, 130.2, 1, 0),
  (31657, 808, 9, 1, 31657, 31615, 1, 104.5, -20.0, 146.0, 1, 0),
  (31658, 808, 9, 1, 31658, 31616, 1, 100.5, -20.0, 131.0, 1, 0),
  (31659, 808, 9, 1, 31659, 31615, 1, 103.5, -20.0, 109.0, 1, 0),
  (31660, 808, 9, 1, 31660, 31616, 1, 65.5, -20.0, 115.0, 1, 0),
  (31661, 808, 9, 1, 31661, 31615, 1, 69.5, -20.0, 134.0, 1, 0),
  (31662, 808, 9, 1, 31662, 31616, 1, 39.5, -20.0, 59.1, 1, 0),
  (31663, 808, 9, 1, 31663, 31615, 1, -2.5, -20.0, 58.1, 1, 0),
  (31664, 808, 9, 1, 31664, 31616, 1, 19.5, -20.0, 80.1, 1, 0),
  (31665, 808, 9, 1, 31665, 31615, 1, -6.5, -20.0, 127.0, 1, 0),
  (31666, 808, 9, 1, 31666, 31616, 1, 24.5, -20.0, 108.0, 1, 0),
  (31667, 808, 9, 1, 31667, 31615, 1, -16.5, -20.0, 104.0, 1, 0),
  (31668, 808, 9, 1, 31668, 31616, 1, 14.5, -20.0, 127.0, 1, 0),
  (31669, 808, 9, 1, 31669, 31615, 1, 44.5, -20.0, 36.0, 1, 0),
  (31670, 808, 9, 1, 31670, 31616, 1, 68.5, -20.0, 14.0, 1, 0),
  (31671, 808, 9, 1, 31671, 31615, 1, 65.5, -20.0, 62.0, 1, 0),
  (31672, 808, 9, 1, 31672, 31616, 1, 67.8, -50.0, 40.0, 1, 0),
  (31673, 808, 9, 1, 31673, 31617, 1, 37.5, -50.0, -6.0, 1, 0),
  (31674, 808, 9, 1, 31674, 31615, 1, 38.8, -50.0, 30.0, 1, 0),
  (31675, 808, 9, 1, 31675, 31618, 1, 6.5, -50.0, 53.0, 1, 0),
  (31676, 808, 9, 1, 31676, 31618, 1, 22.5, -50.0, 94.0, 1, 0),
  (31677, 808, 9, 1, 31677, 31617, 1, 30.5, -50.0, 67.0, 1, 0),
  (31678, 808, 9, 1, 31678, 31618, 1, 3.5, -50.0, 73.0, 1, 0),
  (31679, 808, 9, 1, 31679, 31618, 1, -59.1, -50.0, 72.0, 1, 0),
  (31680, 808, 9, 1, 31680, 31617, 1, -135.1, -50.0, 21.0, 1, 0),
  (31681, 808, 9, 1, 31681, 31618, 1, -129.1, -50.0, 87.0, 1, 0),
  (31682, 808, 9, 1, 31682, 31618, 1, -22.1, -50.0, 18.0, 1, 0),
  (31683, 808, 9, 1, 31683, 31617, 1, -30.0, -50.0, -5.0, 1, 0),
  (31684, 808, 9, 1, 31684, 31619, 1, -57.1, -50.0, 121.5, 1, 0);

INSERT IGNORE INTO lair_attributes (id, lair_id, attribute_id, value, `order`)
  SELECT v.line, v.lair, a.id, v.value, 0 FROM (
    SELECT 224957 AS line, 31555 AS lair, 'lair_cell' AS name, '479724' AS value
    UNION ALL SELECT 224958, 31555, 'lair_slot_positions', '34.2,-45.1,-68.5;34.2,-44.9,-66.5;35.2,-45.5,-70.5'
    UNION ALL SELECT 224959, 31555, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 224960, 31555, 'lair_fix_position', '1'
    UNION ALL SELECT 224961, 31555, 'lair_invisible', '1'
    UNION ALL SELECT 224962, 31555, 'lair_wave_size', '3'
    UNION ALL SELECT 224963, 31555, 'lair_passive_waves', '3'
    UNION ALL SELECT 224964, 31555, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 224965, 31555, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 224966, 31555, 'lair_sight', '16'
    UNION ALL SELECT 224967, 31555, 'creature_xp', '0'
    UNION ALL SELECT 224968, 31555, 'creature_health', '1000'
    UNION ALL SELECT 224969, 31555, 'creature_strength', '1000'
    UNION ALL SELECT 224970, 31555, 'creature_constitution', '1000'
    UNION ALL SELECT 224971, 31556, 'lair_cell', '479724'
    UNION ALL SELECT 224972, 31556, 'lair_slot_positions', '57.2,-50.4,-5.5;56.2,-50.1,-7.5'
    UNION ALL SELECT 224973, 31556, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 224974, 31556, 'lair_fix_position', '1'
    UNION ALL SELECT 224975, 31556, 'lair_invisible', '1'
    UNION ALL SELECT 224976, 31556, 'lair_wave_size', '2'
    UNION ALL SELECT 224977, 31556, 'lair_passive_waves', '3'
    UNION ALL SELECT 224978, 31556, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 224979, 31556, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 224980, 31556, 'lair_sight', '16'
    UNION ALL SELECT 224981, 31556, 'creature_xp', '0'
    UNION ALL SELECT 224982, 31556, 'creature_health', '1000'
    UNION ALL SELECT 224983, 31556, 'creature_strength', '1000'
    UNION ALL SELECT 224984, 31556, 'creature_constitution', '1000'
    UNION ALL SELECT 224985, 31557, 'lair_cell', '479725'
    UNION ALL SELECT 224986, 31557, 'lair_slot_positions', '73.4,-60.1,-8.7;73.4,-59.9,-6.7;75.4,-60.7,-8.7'
    UNION ALL SELECT 224987, 31557, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 224988, 31557, 'lair_fix_position', '1'
    UNION ALL SELECT 224989, 31557, 'lair_invisible', '1'
    UNION ALL SELECT 224990, 31557, 'lair_wave_size', '3'
    UNION ALL SELECT 224991, 31557, 'lair_passive_waves', '3'
    UNION ALL SELECT 224992, 31557, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 224993, 31557, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 224994, 31557, 'lair_sight', '16'
    UNION ALL SELECT 224995, 31557, 'creature_xp', '0'
    UNION ALL SELECT 224996, 31557, 'creature_health', '1000'
    UNION ALL SELECT 224997, 31557, 'creature_strength', '1000'
    UNION ALL SELECT 224998, 31557, 'creature_constitution', '1000'
    UNION ALL SELECT 224999, 31558, 'lair_cell', '479725'
    UNION ALL SELECT 225000, 31558, 'lair_slot_positions', '71.4,-73.4,-49.7;73.4,-73.4,-49.7'
    UNION ALL SELECT 225001, 31558, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 225002, 31558, 'lair_fix_position', '1'
    UNION ALL SELECT 225003, 31558, 'lair_invisible', '1'
    UNION ALL SELECT 225004, 31558, 'lair_wave_size', '2'
    UNION ALL SELECT 225005, 31558, 'lair_passive_waves', '3'
    UNION ALL SELECT 225006, 31558, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 225007, 31558, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 225008, 31558, 'lair_sight', '16'
    UNION ALL SELECT 225009, 31558, 'creature_xp', '0'
    UNION ALL SELECT 225010, 31558, 'creature_health', '1000'
    UNION ALL SELECT 225011, 31558, 'creature_strength', '1000'
    UNION ALL SELECT 225012, 31558, 'creature_constitution', '1000'
    UNION ALL SELECT 225013, 31559, 'lair_cell', '479726'
    UNION ALL SELECT 225014, 31559, 'lair_slot_positions', '92.4,-76.0,-71.4;94.4,-75.7,-70.4'
    UNION ALL SELECT 225015, 31559, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 225016, 31559, 'lair_fix_position', '1'
    UNION ALL SELECT 225017, 31559, 'lair_invisible', '1'
    UNION ALL SELECT 225018, 31559, 'lair_wave_size', '2'
    UNION ALL SELECT 225019, 31559, 'lair_passive_waves', '3'
    UNION ALL SELECT 225020, 31559, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 225021, 31559, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 225022, 31559, 'lair_sight', '16'
    UNION ALL SELECT 225023, 31559, 'creature_xp', '0'
    UNION ALL SELECT 225024, 31559, 'creature_health', '1000'
    UNION ALL SELECT 225025, 31559, 'creature_strength', '1000'
    UNION ALL SELECT 225026, 31559, 'creature_constitution', '1000'
    UNION ALL SELECT 225027, 31560, 'lair_cell', '479726'
    UNION ALL SELECT 225028, 31560, 'lair_slot_positions', '62.4,-75.2,-57.4;64.4,-75.3,-57.4;62.4,-75.3,-59.4'
    UNION ALL SELECT 225029, 31560, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 225030, 31560, 'lair_fix_position', '1'
    UNION ALL SELECT 225031, 31560, 'lair_invisible', '1'
    UNION ALL SELECT 225032, 31560, 'lair_wave_size', '3'
    UNION ALL SELECT 225033, 31560, 'lair_passive_waves', '3'
    UNION ALL SELECT 225034, 31560, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 225035, 31560, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 225036, 31560, 'lair_sight', '16'
    UNION ALL SELECT 225037, 31560, 'creature_xp', '0'
    UNION ALL SELECT 225038, 31560, 'creature_health', '1000'
    UNION ALL SELECT 225039, 31560, 'creature_strength', '1000'
    UNION ALL SELECT 225040, 31560, 'creature_constitution', '1000'
    UNION ALL SELECT 225041, 31561, 'lair_cell', '479727'
    UNION ALL SELECT 225042, 31561, 'lair_slot_positions', '94.9,-46.8,-113.2;94.9,-46.7,-115.2'
    UNION ALL SELECT 225043, 31561, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 225044, 31561, 'lair_fix_position', '1'
    UNION ALL SELECT 225045, 31561, 'lair_invisible', '1'
    UNION ALL SELECT 225046, 31561, 'lair_wave_size', '2'
    UNION ALL SELECT 225047, 31561, 'lair_passive_waves', '3'
    UNION ALL SELECT 225048, 31561, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 225049, 31561, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 225050, 31561, 'lair_sight', '16'
    UNION ALL SELECT 225051, 31561, 'creature_xp', '0'
    UNION ALL SELECT 225052, 31561, 'creature_health', '1000'
    UNION ALL SELECT 225053, 31561, 'creature_strength', '1000'
    UNION ALL SELECT 225054, 31561, 'creature_constitution', '1000'
    UNION ALL SELECT 225055, 31562, 'lair_cell', '479728'
    UNION ALL SELECT 225056, 31562, 'lair_slot_positions', '52.8,-73.6,-107.9;52.8,-72.8,-109.9'
    UNION ALL SELECT 225057, 31562, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 225058, 31562, 'lair_fix_position', '1'
    UNION ALL SELECT 225059, 31562, 'lair_invisible', '1'
    UNION ALL SELECT 225060, 31562, 'lair_wave_size', '2'
    UNION ALL SELECT 225061, 31562, 'lair_passive_waves', '3'
    UNION ALL SELECT 225062, 31562, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 225063, 31562, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 225064, 31562, 'lair_sight', '16'
    UNION ALL SELECT 225065, 31562, 'creature_xp', '0'
    UNION ALL SELECT 225066, 31562, 'creature_health', '1000'
    UNION ALL SELECT 225067, 31562, 'creature_strength', '1000'
    UNION ALL SELECT 225068, 31562, 'creature_constitution', '1000'
    UNION ALL SELECT 225069, 31563, 'lair_cell', '479729'
    UNION ALL SELECT 225070, 31563, 'lair_slot_positions', '91.3,-67.0,-137.0;89.3,-67.0,-138.0;93.3,-66.7,-136.0'
    UNION ALL SELECT 225071, 31563, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 225072, 31563, 'lair_fix_position', '1'
    UNION ALL SELECT 225073, 31563, 'lair_invisible', '1'
    UNION ALL SELECT 225074, 31563, 'lair_wave_size', '3'
    UNION ALL SELECT 225075, 31563, 'lair_passive_waves', '3'
    UNION ALL SELECT 225076, 31563, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 225077, 31563, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 225078, 31563, 'lair_sight', '16'
    UNION ALL SELECT 225079, 31563, 'creature_xp', '0'
    UNION ALL SELECT 225080, 31563, 'creature_health', '1000'
    UNION ALL SELECT 225081, 31563, 'creature_strength', '1000'
    UNION ALL SELECT 225082, 31563, 'creature_constitution', '1000'
    UNION ALL SELECT 225083, 31564, 'lair_cell', '479730'
    UNION ALL SELECT 225084, 31564, 'lair_slot_positions', '132.1,-66.7,-109.3;130.1,-66.7,-109.3'
    UNION ALL SELECT 225085, 31564, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 225086, 31564, 'lair_fix_position', '1'
    UNION ALL SELECT 225087, 31564, 'lair_invisible', '1'
    UNION ALL SELECT 225088, 31564, 'lair_wave_size', '2'
    UNION ALL SELECT 225089, 31564, 'lair_passive_waves', '3'
    UNION ALL SELECT 225090, 31564, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 225091, 31564, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 225092, 31564, 'lair_sight', '16'
    UNION ALL SELECT 225093, 31564, 'creature_xp', '0'
    UNION ALL SELECT 225094, 31564, 'creature_health', '1000'
    UNION ALL SELECT 225095, 31564, 'creature_strength', '1000'
    UNION ALL SELECT 225096, 31564, 'creature_constitution', '1000'
    UNION ALL SELECT 225097, 31565, 'lair_cell', '479730'
    UNION ALL SELECT 225098, 31565, 'lair_slot_positions', '155.1,-65.6,-129.3;155.1,-65.5,-127.3;153.1,-66.0,-128.3'
    UNION ALL SELECT 225099, 31565, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 225100, 31565, 'lair_fix_position', '1'
    UNION ALL SELECT 225101, 31565, 'lair_invisible', '1'
    UNION ALL SELECT 225102, 31565, 'lair_wave_size', '3'
    UNION ALL SELECT 225103, 31565, 'lair_passive_waves', '3'
    UNION ALL SELECT 225104, 31565, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 225105, 31565, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 225106, 31565, 'lair_sight', '16'
    UNION ALL SELECT 225107, 31565, 'creature_xp', '0'
    UNION ALL SELECT 225108, 31565, 'creature_health', '1000'
    UNION ALL SELECT 225109, 31565, 'creature_strength', '1000'
    UNION ALL SELECT 225110, 31565, 'creature_constitution', '1000'
    UNION ALL SELECT 225111, 31566, 'lair_cell', '479731'
    UNION ALL SELECT 225112, 31566, 'lair_slot_positions', '189.2,-65.7,-95.1'
    UNION ALL SELECT 225113, 31566, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 225114, 31566, 'lair_fix_position', '1'
    UNION ALL SELECT 225115, 31566, 'lair_invisible', '1'
    UNION ALL SELECT 225116, 31566, 'lair_wave_size', '1'
    UNION ALL SELECT 225117, 31566, 'lair_passive_waves', '3'
    UNION ALL SELECT 225118, 31566, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 225119, 31566, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 225120, 31566, 'lair_sight', '16'
    UNION ALL SELECT 225121, 31566, 'creature_xp', '0'
    UNION ALL SELECT 225122, 31566, 'creature_health', '1000'
    UNION ALL SELECT 225123, 31566, 'creature_strength', '1000'
    UNION ALL SELECT 225124, 31566, 'creature_constitution', '1000'
    UNION ALL SELECT 225125, 31567, 'lair_cell', '479731'
    UNION ALL SELECT 225126, 31567, 'lair_slot_positions', '178.2,-66.1,-99.1'
    UNION ALL SELECT 225127, 31567, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 225128, 31567, 'lair_fix_position', '1'
    UNION ALL SELECT 225129, 31567, 'lair_invisible', '1'
    UNION ALL SELECT 225130, 31567, 'lair_wave_size', '1'
    UNION ALL SELECT 225131, 31567, 'lair_passive_waves', '3'
    UNION ALL SELECT 225132, 31567, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 225133, 31567, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 225134, 31567, 'lair_sight', '16'
    UNION ALL SELECT 225135, 31567, 'creature_xp', '0'
    UNION ALL SELECT 225136, 31567, 'creature_health', '1000'
    UNION ALL SELECT 225137, 31567, 'creature_strength', '1000'
    UNION ALL SELECT 225138, 31567, 'creature_constitution', '1000'
    UNION ALL SELECT 225139, 31568, 'lair_cell', '479731'
    UNION ALL SELECT 225140, 31568, 'lair_slot_positions', '193.2,-66.9,-106.1'
    UNION ALL SELECT 225141, 31568, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 225142, 31568, 'lair_fix_position', '1'
    UNION ALL SELECT 225143, 31568, 'lair_invisible', '1'
    UNION ALL SELECT 225144, 31568, 'lair_wave_size', '1'
    UNION ALL SELECT 225145, 31568, 'lair_passive_waves', '3'
    UNION ALL SELECT 225146, 31568, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 225147, 31568, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 225148, 31568, 'lair_sight', '16'
    UNION ALL SELECT 225149, 31568, 'creature_xp', '0'
    UNION ALL SELECT 225150, 31568, 'creature_health', '1000'
    UNION ALL SELECT 225151, 31568, 'creature_strength', '1000'
    UNION ALL SELECT 225152, 31568, 'creature_constitution', '1000'
    UNION ALL SELECT 225153, 31569, 'lair_cell', '479731'
    UNION ALL SELECT 225154, 31569, 'lair_slot_positions', '185.2,-65.7,-104.1'
    UNION ALL SELECT 225155, 31569, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 225156, 31569, 'lair_fix_position', '1'
    UNION ALL SELECT 225157, 31569, 'lair_invisible', '1'
    UNION ALL SELECT 225158, 31569, 'lair_wave_size', '1'
    UNION ALL SELECT 225159, 31569, 'lair_passive_waves', '3'
    UNION ALL SELECT 225160, 31569, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 225161, 31569, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 225162, 31569, 'lair_sight', '16'
    UNION ALL SELECT 225163, 31569, 'creature_xp', '0'
    UNION ALL SELECT 225164, 31569, 'creature_health', '1000'
    UNION ALL SELECT 225165, 31569, 'creature_strength', '1000'
    UNION ALL SELECT 225166, 31569, 'creature_constitution', '1000'
    UNION ALL SELECT 225167, 31570, 'lair_cell', '479732'
    UNION ALL SELECT 225168, 31570, 'lair_slot_positions', '51.1,-50.9,-80.4;49.1,-50.4,-79.4'
    UNION ALL SELECT 225169, 31570, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 225170, 31570, 'lair_fix_position', '1'
    UNION ALL SELECT 225171, 31570, 'lair_invisible', '1'
    UNION ALL SELECT 225172, 31570, 'lair_wave_size', '2'
    UNION ALL SELECT 225173, 31570, 'lair_passive_waves', '3'
    UNION ALL SELECT 225174, 31570, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 225175, 31570, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 225176, 31570, 'lair_sight', '16'
    UNION ALL SELECT 225177, 31570, 'creature_xp', '0'
    UNION ALL SELECT 225178, 31570, 'creature_health', '1000'
    UNION ALL SELECT 225179, 31570, 'creature_strength', '1000'
    UNION ALL SELECT 225180, 31570, 'creature_constitution', '1000'
    UNION ALL SELECT 225181, 31571, 'lair_cell', '479733'
    UNION ALL SELECT 225182, 31571, 'lair_slot_positions', '90.2,-46.5,-146.4;90.2,-46.3,-148.4'
    UNION ALL SELECT 225183, 31571, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 225184, 31571, 'lair_fix_position', '1'
    UNION ALL SELECT 225185, 31571, 'lair_invisible', '1'
    UNION ALL SELECT 225186, 31571, 'lair_wave_size', '2'
    UNION ALL SELECT 225187, 31571, 'lair_passive_waves', '3'
    UNION ALL SELECT 225188, 31571, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 225189, 31571, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 225190, 31571, 'lair_sight', '16'
    UNION ALL SELECT 225191, 31571, 'creature_xp', '0'
    UNION ALL SELECT 225192, 31571, 'creature_health', '1000'
    UNION ALL SELECT 225193, 31571, 'creature_strength', '1000'
    UNION ALL SELECT 225194, 31571, 'creature_constitution', '1000'
    UNION ALL SELECT 225195, 31572, 'lair_cell', '6055630'
    UNION ALL SELECT 225196, 31572, 'lair_slot_positions', '-3.2,0.2,2.5;-3.2,0.2,0.5'
    UNION ALL SELECT 225197, 31572, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 225198, 31572, 'lair_fix_position', '1'
    UNION ALL SELECT 225199, 31572, 'lair_invisible', '1'
    UNION ALL SELECT 225200, 31572, 'lair_wave_size', '2'
    UNION ALL SELECT 225201, 31572, 'lair_passive_waves', '3'
    UNION ALL SELECT 225202, 31572, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 225203, 31572, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 225204, 31572, 'lair_sight', '16'
    UNION ALL SELECT 225205, 31572, 'creature_xp', '0'
    UNION ALL SELECT 225206, 31572, 'creature_health', '1000'
    UNION ALL SELECT 225207, 31572, 'creature_strength', '1000'
    UNION ALL SELECT 225208, 31572, 'creature_constitution', '1000'
    UNION ALL SELECT 225209, 31573, 'lair_cell', '6055631'
    UNION ALL SELECT 225210, 31573, 'lair_slot_positions', '2.2,0.2,-4.0;0.2,0.2,-4.0'
    UNION ALL SELECT 225211, 31573, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 225212, 31573, 'lair_fix_position', '1'
    UNION ALL SELECT 225213, 31573, 'lair_invisible', '1'
    UNION ALL SELECT 225214, 31573, 'lair_wave_size', '2'
    UNION ALL SELECT 225215, 31573, 'lair_passive_waves', '3'
    UNION ALL SELECT 225216, 31573, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 225217, 31573, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 225218, 31573, 'lair_sight', '16'
    UNION ALL SELECT 225219, 31573, 'creature_xp', '0'
    UNION ALL SELECT 225220, 31573, 'creature_health', '1000'
    UNION ALL SELECT 225221, 31573, 'creature_strength', '1000'
    UNION ALL SELECT 225222, 31573, 'creature_constitution', '1000'
    UNION ALL SELECT 225223, 31574, 'lair_cell', '6055632'
    UNION ALL SELECT 225224, 31574, 'lair_slot_positions', '3.0,-3.2,4.0;4.0,-2.2,2.0'
    UNION ALL SELECT 225225, 31574, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 225226, 31574, 'lair_fix_position', '1'
    UNION ALL SELECT 225227, 31574, 'lair_invisible', '1'
    UNION ALL SELECT 225228, 31574, 'lair_wave_size', '2'
    UNION ALL SELECT 225229, 31574, 'lair_passive_waves', '3'
    UNION ALL SELECT 225230, 31574, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 225231, 31574, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 225232, 31574, 'lair_sight', '16'
    UNION ALL SELECT 225233, 31574, 'creature_xp', '0'
    UNION ALL SELECT 225234, 31574, 'creature_health', '1000'
    UNION ALL SELECT 225235, 31574, 'creature_strength', '1000'
    UNION ALL SELECT 225236, 31574, 'creature_constitution', '1000'
    UNION ALL SELECT 225237, 31575, 'lair_cell', '6055633'
    UNION ALL SELECT 225238, 31575, 'lair_slot_positions', '3.0,-13.8,-4.5;2.0,-13.8,-6.5'
    UNION ALL SELECT 225239, 31575, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 225240, 31575, 'lair_fix_position', '1'
    UNION ALL SELECT 225241, 31575, 'lair_invisible', '1'
    UNION ALL SELECT 225242, 31575, 'lair_wave_size', '2'
    UNION ALL SELECT 225243, 31575, 'lair_passive_waves', '3'
    UNION ALL SELECT 225244, 31575, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 225245, 31575, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 225246, 31575, 'lair_sight', '16'
    UNION ALL SELECT 225247, 31575, 'creature_xp', '0'
    UNION ALL SELECT 225248, 31575, 'creature_health', '1000'
    UNION ALL SELECT 225249, 31575, 'creature_strength', '1000'
    UNION ALL SELECT 225250, 31575, 'creature_constitution', '1000'
    UNION ALL SELECT 225251, 31576, 'lair_cell', '6055635'
    UNION ALL SELECT 225252, 31576, 'lair_slot_positions', '4.5,-13.8,6.5;2.5,-13.8,6.5'
    UNION ALL SELECT 225253, 31576, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 225254, 31576, 'lair_fix_position', '1'
    UNION ALL SELECT 225255, 31576, 'lair_invisible', '1'
    UNION ALL SELECT 225256, 31576, 'lair_wave_size', '2'
    UNION ALL SELECT 225257, 31576, 'lair_passive_waves', '3'
    UNION ALL SELECT 225258, 31576, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 225259, 31576, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 225260, 31576, 'lair_sight', '16'
    UNION ALL SELECT 225261, 31576, 'creature_xp', '0'
    UNION ALL SELECT 225262, 31576, 'creature_health', '1000'
    UNION ALL SELECT 225263, 31576, 'creature_strength', '1000'
    UNION ALL SELECT 225264, 31576, 'creature_constitution', '1000'
    UNION ALL SELECT 225265, 31577, 'lair_cell', '6055635'
    UNION ALL SELECT 225266, 31577, 'lair_slot_positions', '-6.5,-13.8,5.5;-8.5,-13.8,5.5'
    UNION ALL SELECT 225267, 31577, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 225268, 31577, 'lair_fix_position', '1'
    UNION ALL SELECT 225269, 31577, 'lair_invisible', '1'
    UNION ALL SELECT 225270, 31577, 'lair_wave_size', '2'
    UNION ALL SELECT 225271, 31577, 'lair_passive_waves', '3'
    UNION ALL SELECT 225272, 31577, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 225273, 31577, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 225274, 31577, 'lair_sight', '16'
    UNION ALL SELECT 225275, 31577, 'creature_xp', '0'
    UNION ALL SELECT 225276, 31577, 'creature_health', '1000'
    UNION ALL SELECT 225277, 31577, 'creature_strength', '1000'
    UNION ALL SELECT 225278, 31577, 'creature_constitution', '1000'
    UNION ALL SELECT 225279, 31578, 'lair_cell', '6055636'
    UNION ALL SELECT 225280, 31578, 'lair_slot_positions', '-6.0,-17.2,-3.0;-7.0,-16.5,-1.0'
    UNION ALL SELECT 225281, 31578, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 225282, 31578, 'lair_fix_position', '1'
    UNION ALL SELECT 225283, 31578, 'lair_invisible', '1'
    UNION ALL SELECT 225284, 31578, 'lair_wave_size', '2'
    UNION ALL SELECT 225285, 31578, 'lair_passive_waves', '3'
    UNION ALL SELECT 225286, 31578, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 225287, 31578, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 225288, 31578, 'lair_sight', '16'
    UNION ALL SELECT 225289, 31578, 'creature_xp', '0'
    UNION ALL SELECT 225290, 31578, 'creature_health', '1000'
    UNION ALL SELECT 225291, 31578, 'creature_strength', '1000'
    UNION ALL SELECT 225292, 31578, 'creature_constitution', '1000'
    UNION ALL SELECT 225293, 31579, 'lair_cell', '6055637'
    UNION ALL SELECT 225294, 31579, 'lair_slot_positions', '-0.0,-20.7,9.5;-1.0,-20.7,11.5'
    UNION ALL SELECT 225295, 31579, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 225296, 31579, 'lair_fix_position', '1'
    UNION ALL SELECT 225297, 31579, 'lair_invisible', '1'
    UNION ALL SELECT 225298, 31579, 'lair_wave_size', '2'
    UNION ALL SELECT 225299, 31579, 'lair_passive_waves', '3'
    UNION ALL SELECT 225300, 31579, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 225301, 31579, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 225302, 31579, 'lair_sight', '16'
    UNION ALL SELECT 225303, 31579, 'creature_xp', '0'
    UNION ALL SELECT 225304, 31579, 'creature_health', '1000'
    UNION ALL SELECT 225305, 31579, 'creature_strength', '1000'
    UNION ALL SELECT 225306, 31579, 'creature_constitution', '1000'
    UNION ALL SELECT 225307, 31580, 'lair_cell', '6055638'
    UNION ALL SELECT 225308, 31580, 'lair_slot_positions', '1.5,-20.8,20.7'
    UNION ALL SELECT 225309, 31580, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 225310, 31580, 'lair_fix_position', '1'
    UNION ALL SELECT 225311, 31580, 'lair_invisible', '1'
    UNION ALL SELECT 225312, 31580, 'lair_wave_size', '1'
    UNION ALL SELECT 225313, 31580, 'lair_passive_waves', '3'
    UNION ALL SELECT 225314, 31580, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 225315, 31580, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 225316, 31580, 'lair_sight', '16'
    UNION ALL SELECT 225317, 31580, 'creature_xp', '0'
    UNION ALL SELECT 225318, 31580, 'creature_health', '1000'
    UNION ALL SELECT 225319, 31580, 'creature_strength', '1000'
    UNION ALL SELECT 225320, 31580, 'creature_constitution', '1000'
    UNION ALL SELECT 225321, 31581, 'lair_cell', '6055638'
    UNION ALL SELECT 225322, 31581, 'lair_slot_positions', '-2.5,-20.8,31.7'
    UNION ALL SELECT 225323, 31581, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 225324, 31581, 'lair_fix_position', '1'
    UNION ALL SELECT 225325, 31581, 'lair_invisible', '1'
    UNION ALL SELECT 225326, 31581, 'lair_wave_size', '1'
    UNION ALL SELECT 225327, 31581, 'lair_passive_waves', '3'
    UNION ALL SELECT 225328, 31581, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 225329, 31581, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 225330, 31581, 'lair_sight', '16'
    UNION ALL SELECT 225331, 31581, 'creature_xp', '0'
    UNION ALL SELECT 225332, 31581, 'creature_health', '1000'
    UNION ALL SELECT 225333, 31581, 'creature_strength', '1000'
    UNION ALL SELECT 225334, 31581, 'creature_constitution', '1000'
    UNION ALL SELECT 225335, 31582, 'lair_cell', '6055638'
    UNION ALL SELECT 225336, 31582, 'lair_slot_positions', '6.5,-20.8,28.7'
    UNION ALL SELECT 225337, 31582, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 225338, 31582, 'lair_fix_position', '1'
    UNION ALL SELECT 225339, 31582, 'lair_invisible', '1'
    UNION ALL SELECT 225340, 31582, 'lair_wave_size', '1'
    UNION ALL SELECT 225341, 31582, 'lair_passive_waves', '3'
    UNION ALL SELECT 225342, 31582, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 225343, 31582, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 225344, 31582, 'lair_sight', '16'
    UNION ALL SELECT 225345, 31582, 'creature_xp', '0'
    UNION ALL SELECT 225346, 31582, 'creature_health', '1000'
    UNION ALL SELECT 225347, 31582, 'creature_strength', '1000'
    UNION ALL SELECT 225348, 31582, 'creature_constitution', '1000'
    UNION ALL SELECT 225349, 31583, 'lair_cell', '6055638'
    UNION ALL SELECT 225350, 31583, 'lair_slot_positions', '-3.5,-20.8,24.7'
    UNION ALL SELECT 225351, 31583, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 225352, 31583, 'lair_fix_position', '1'
    UNION ALL SELECT 225353, 31583, 'lair_invisible', '1'
    UNION ALL SELECT 225354, 31583, 'lair_wave_size', '1'
    UNION ALL SELECT 225355, 31583, 'lair_passive_waves', '3'
    UNION ALL SELECT 225356, 31583, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 225357, 31583, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 225358, 31583, 'lair_sight', '16'
    UNION ALL SELECT 225359, 31583, 'creature_xp', '0'
    UNION ALL SELECT 225360, 31583, 'creature_health', '1000'
    UNION ALL SELECT 225361, 31583, 'creature_strength', '1000'
    UNION ALL SELECT 225362, 31583, 'creature_constitution', '1000'
    UNION ALL SELECT 225363, 31584, 'lair_cell', '5555842'
    UNION ALL SELECT 225364, 31584, 'lair_slot_positions', '-2.2,0.2,2.5;-0.2,0.2,2.5'
    UNION ALL SELECT 225365, 31584, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 225366, 31584, 'lair_fix_position', '1'
    UNION ALL SELECT 225367, 31584, 'lair_invisible', '1'
    UNION ALL SELECT 225368, 31584, 'lair_wave_size', '2'
    UNION ALL SELECT 225369, 31584, 'lair_passive_waves', '3'
    UNION ALL SELECT 225370, 31584, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 225371, 31584, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 225372, 31584, 'lair_sight', '16'
    UNION ALL SELECT 225373, 31584, 'creature_xp', '0'
    UNION ALL SELECT 225374, 31584, 'creature_health', '1000'
    UNION ALL SELECT 225375, 31584, 'creature_strength', '1000'
    UNION ALL SELECT 225376, 31584, 'creature_constitution', '1000'
    UNION ALL SELECT 225377, 31585, 'lair_cell', '5555843'
    UNION ALL SELECT 225378, 31585, 'lair_slot_positions', '3.2,0.2,-4.0'
    UNION ALL SELECT 225379, 31585, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 225380, 31585, 'lair_fix_position', '1'
    UNION ALL SELECT 225381, 31585, 'lair_invisible', '1'
    UNION ALL SELECT 225382, 31585, 'lair_wave_size', '1'
    UNION ALL SELECT 225383, 31585, 'lair_passive_waves', '3'
    UNION ALL SELECT 225384, 31585, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 225385, 31585, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 225386, 31585, 'lair_sight', '16'
    UNION ALL SELECT 225387, 31585, 'creature_xp', '0'
    UNION ALL SELECT 225388, 31585, 'creature_health', '1000'
    UNION ALL SELECT 225389, 31585, 'creature_strength', '1000'
    UNION ALL SELECT 225390, 31585, 'creature_constitution', '1000'
    UNION ALL SELECT 225391, 31586, 'lair_cell', '5555844'
    UNION ALL SELECT 225392, 31586, 'lair_slot_positions', '3.0,-3.2,4.0;4.0,-2.2,2.0'
    UNION ALL SELECT 225393, 31586, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 225394, 31586, 'lair_fix_position', '1'
    UNION ALL SELECT 225395, 31586, 'lair_invisible', '1'
    UNION ALL SELECT 225396, 31586, 'lair_wave_size', '2'
    UNION ALL SELECT 225397, 31586, 'lair_passive_waves', '3'
    UNION ALL SELECT 225398, 31586, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 225399, 31586, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 225400, 31586, 'lair_sight', '16'
    UNION ALL SELECT 225401, 31586, 'creature_xp', '0'
    UNION ALL SELECT 225402, 31586, 'creature_health', '1000'
    UNION ALL SELECT 225403, 31586, 'creature_strength', '1000'
    UNION ALL SELECT 225404, 31586, 'creature_constitution', '1000'
    UNION ALL SELECT 225405, 31587, 'lair_cell', '5555845'
    UNION ALL SELECT 225406, 31587, 'lair_slot_positions', '-3.0,-6.8,-3.2;-3.0,-6.8,-1.2'
    UNION ALL SELECT 225407, 31587, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 225408, 31587, 'lair_fix_position', '1'
    UNION ALL SELECT 225409, 31587, 'lair_invisible', '1'
    UNION ALL SELECT 225410, 31587, 'lair_wave_size', '2'
    UNION ALL SELECT 225411, 31587, 'lair_passive_waves', '3'
    UNION ALL SELECT 225412, 31587, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 225413, 31587, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 225414, 31587, 'lair_sight', '16'
    UNION ALL SELECT 225415, 31587, 'creature_xp', '0'
    UNION ALL SELECT 225416, 31587, 'creature_health', '1000'
    UNION ALL SELECT 225417, 31587, 'creature_strength', '1000'
    UNION ALL SELECT 225418, 31587, 'creature_constitution', '1000'
    UNION ALL SELECT 225419, 31588, 'lair_cell', '5555846'
    UNION ALL SELECT 225420, 31588, 'lair_slot_positions', '5.5,-6.8,-14.2;3.5,-6.8,-14.2'
    UNION ALL SELECT 225421, 31588, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 225422, 31588, 'lair_fix_position', '1'
    UNION ALL SELECT 225423, 31588, 'lair_invisible', '1'
    UNION ALL SELECT 225424, 31588, 'lair_wave_size', '2'
    UNION ALL SELECT 225425, 31588, 'lair_passive_waves', '3'
    UNION ALL SELECT 225426, 31588, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 225427, 31588, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 225428, 31588, 'lair_sight', '16'
    UNION ALL SELECT 225429, 31588, 'creature_xp', '0'
    UNION ALL SELECT 225430, 31588, 'creature_health', '1000'
    UNION ALL SELECT 225431, 31588, 'creature_strength', '1000'
    UNION ALL SELECT 225432, 31588, 'creature_constitution', '1000'
    UNION ALL SELECT 225433, 31589, 'lair_cell', '5555846'
    UNION ALL SELECT 225434, 31589, 'lair_slot_positions', '-6.5,-6.8,-15.2;-5.5,-6.8,-13.2'
    UNION ALL SELECT 225435, 31589, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 225436, 31589, 'lair_fix_position', '1'
    UNION ALL SELECT 225437, 31589, 'lair_invisible', '1'
    UNION ALL SELECT 225438, 31589, 'lair_wave_size', '2'
    UNION ALL SELECT 225439, 31589, 'lair_passive_waves', '3'
    UNION ALL SELECT 225440, 31589, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 225441, 31589, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 225442, 31589, 'lair_sight', '16'
    UNION ALL SELECT 225443, 31589, 'creature_xp', '0'
    UNION ALL SELECT 225444, 31589, 'creature_health', '1000'
    UNION ALL SELECT 225445, 31589, 'creature_strength', '1000'
    UNION ALL SELECT 225446, 31589, 'creature_constitution', '1000'
    UNION ALL SELECT 225447, 31590, 'lair_cell', '5555847'
    UNION ALL SELECT 225448, 31590, 'lair_slot_positions', '4.5,-6.8,-8.2;6.5,-6.8,-8.2'
    UNION ALL SELECT 225449, 31590, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 225450, 31590, 'lair_fix_position', '1'
    UNION ALL SELECT 225451, 31590, 'lair_invisible', '1'
    UNION ALL SELECT 225452, 31590, 'lair_wave_size', '2'
    UNION ALL SELECT 225453, 31590, 'lair_passive_waves', '3'
    UNION ALL SELECT 225454, 31590, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 225455, 31590, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 225456, 31590, 'lair_sight', '16'
    UNION ALL SELECT 225457, 31590, 'creature_xp', '0'
    UNION ALL SELECT 225458, 31590, 'creature_health', '1000'
    UNION ALL SELECT 225459, 31590, 'creature_strength', '1000'
    UNION ALL SELECT 225460, 31590, 'creature_constitution', '1000'
    UNION ALL SELECT 225461, 31591, 'lair_cell', '5555848'
    UNION ALL SELECT 225462, 31591, 'lair_slot_positions', '-2.0,-13.8,7.0;0.0,-13.1,8.0'
    UNION ALL SELECT 225463, 31591, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 225464, 31591, 'lair_fix_position', '1'
    UNION ALL SELECT 225465, 31591, 'lair_invisible', '1'
    UNION ALL SELECT 225466, 31591, 'lair_wave_size', '2'
    UNION ALL SELECT 225467, 31591, 'lair_passive_waves', '3'
    UNION ALL SELECT 225468, 31591, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 225469, 31591, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 225470, 31591, 'lair_sight', '16'
    UNION ALL SELECT 225471, 31591, 'creature_xp', '0'
    UNION ALL SELECT 225472, 31591, 'creature_health', '1000'
    UNION ALL SELECT 225473, 31591, 'creature_strength', '1000'
    UNION ALL SELECT 225474, 31591, 'creature_constitution', '1000'
    UNION ALL SELECT 225475, 31592, 'lair_cell', '5555849'
    UNION ALL SELECT 225476, 31592, 'lair_slot_positions', '-5.5,-13.8,-6.5'
    UNION ALL SELECT 225477, 31592, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 225478, 31592, 'lair_fix_position', '1'
    UNION ALL SELECT 225479, 31592, 'lair_invisible', '1'
    UNION ALL SELECT 225480, 31592, 'lair_wave_size', '1'
    UNION ALL SELECT 225481, 31592, 'lair_passive_waves', '3'
    UNION ALL SELECT 225482, 31592, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 225483, 31592, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 225484, 31592, 'lair_sight', '16'
    UNION ALL SELECT 225485, 31592, 'creature_xp', '0'
    UNION ALL SELECT 225486, 31592, 'creature_health', '1000'
    UNION ALL SELECT 225487, 31592, 'creature_strength', '1000'
    UNION ALL SELECT 225488, 31592, 'creature_constitution', '1000'
    UNION ALL SELECT 225489, 31593, 'lair_cell', '5555849'
    UNION ALL SELECT 225490, 31593, 'lair_slot_positions', '2.5,-13.8,-14.5'
    UNION ALL SELECT 225491, 31593, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 225492, 31593, 'lair_fix_position', '1'
    UNION ALL SELECT 225493, 31593, 'lair_invisible', '1'
    UNION ALL SELECT 225494, 31593, 'lair_wave_size', '1'
    UNION ALL SELECT 225495, 31593, 'lair_passive_waves', '3'
    UNION ALL SELECT 225496, 31593, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 225497, 31593, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 225498, 31593, 'lair_sight', '16'
    UNION ALL SELECT 225499, 31593, 'creature_xp', '0'
    UNION ALL SELECT 225500, 31593, 'creature_health', '1000'
    UNION ALL SELECT 225501, 31593, 'creature_strength', '1000'
    UNION ALL SELECT 225502, 31593, 'creature_constitution', '1000'
    UNION ALL SELECT 225503, 31594, 'lair_cell', '5555849'
    UNION ALL SELECT 225504, 31594, 'lair_slot_positions', '1.5,-13.8,1.5'
    UNION ALL SELECT 225505, 31594, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 225506, 31594, 'lair_fix_position', '1'
    UNION ALL SELECT 225507, 31594, 'lair_invisible', '1'
    UNION ALL SELECT 225508, 31594, 'lair_wave_size', '1'
    UNION ALL SELECT 225509, 31594, 'lair_passive_waves', '3'
    UNION ALL SELECT 225510, 31594, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 225511, 31594, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 225512, 31594, 'lair_sight', '16'
    UNION ALL SELECT 225513, 31594, 'creature_xp', '0'
    UNION ALL SELECT 225514, 31594, 'creature_health', '1000'
    UNION ALL SELECT 225515, 31594, 'creature_strength', '1000'
    UNION ALL SELECT 225516, 31594, 'creature_constitution', '1000'
    UNION ALL SELECT 225517, 31595, 'lair_cell', '5555849'
    UNION ALL SELECT 225518, 31595, 'lair_slot_positions', '-5.5,-13.8,-14.5'
    UNION ALL SELECT 225519, 31595, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 225520, 31595, 'lair_fix_position', '1'
    UNION ALL SELECT 225521, 31595, 'lair_invisible', '1'
    UNION ALL SELECT 225522, 31595, 'lair_wave_size', '1'
    UNION ALL SELECT 225523, 31595, 'lair_passive_waves', '3'
    UNION ALL SELECT 225524, 31595, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 225525, 31595, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 225526, 31595, 'lair_sight', '16'
    UNION ALL SELECT 225527, 31595, 'creature_xp', '0'
    UNION ALL SELECT 225528, 31595, 'creature_health', '1000'
    UNION ALL SELECT 225529, 31595, 'creature_strength', '1000'
    UNION ALL SELECT 225530, 31595, 'creature_constitution', '1000'
    UNION ALL SELECT 225531, 31596, 'lair_cell', '5095970'
    UNION ALL SELECT 225532, 31596, 'lair_slot_positions', '-8.1,-22.7,-29.3'
    UNION ALL SELECT 225533, 31596, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 225534, 31596, 'lair_fix_position', '1'
    UNION ALL SELECT 225535, 31596, 'lair_invisible', '1'
    UNION ALL SELECT 225536, 31596, 'lair_wave_size', '1'
    UNION ALL SELECT 225537, 31596, 'lair_passive_waves', '3'
    UNION ALL SELECT 225538, 31596, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 225539, 31596, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 225540, 31596, 'lair_sight', '16'
    UNION ALL SELECT 225541, 31596, 'creature_xp', '0'
    UNION ALL SELECT 225542, 31596, 'creature_health', '1000'
    UNION ALL SELECT 225543, 31596, 'creature_strength', '1000'
    UNION ALL SELECT 225544, 31596, 'creature_constitution', '1000'
    UNION ALL SELECT 225545, 31597, 'lair_cell', '5095971'
    UNION ALL SELECT 225546, 31597, 'lair_slot_positions', '9.8,-32.9,-69.0;8.8,-32.9,-66.0'
    UNION ALL SELECT 225547, 31597, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 225548, 31597, 'lair_fix_position', '1'
    UNION ALL SELECT 225549, 31597, 'lair_invisible', '1'
    UNION ALL SELECT 225550, 31597, 'lair_wave_size', '2'
    UNION ALL SELECT 225551, 31597, 'lair_passive_waves', '3'
    UNION ALL SELECT 225552, 31597, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 225553, 31597, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 225554, 31597, 'lair_sight', '16'
    UNION ALL SELECT 225555, 31597, 'creature_xp', '0'
    UNION ALL SELECT 225556, 31597, 'creature_health', '1000'
    UNION ALL SELECT 225557, 31597, 'creature_strength', '1000'
    UNION ALL SELECT 225558, 31597, 'creature_constitution', '1000'
    UNION ALL SELECT 225559, 31598, 'lair_cell', '5095972'
    UNION ALL SELECT 225560, 31598, 'lair_slot_positions', '40.5,-38.2,-50.1;40.5,-37.8,-47.1'
    UNION ALL SELECT 225561, 31598, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 225562, 31598, 'lair_fix_position', '1'
    UNION ALL SELECT 225563, 31598, 'lair_invisible', '1'
    UNION ALL SELECT 225564, 31598, 'lair_wave_size', '2'
    UNION ALL SELECT 225565, 31598, 'lair_passive_waves', '3'
    UNION ALL SELECT 225566, 31598, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 225567, 31598, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 225568, 31598, 'lair_sight', '16'
    UNION ALL SELECT 225569, 31598, 'creature_xp', '0'
    UNION ALL SELECT 225570, 31598, 'creature_health', '1000'
    UNION ALL SELECT 225571, 31598, 'creature_strength', '1000'
    UNION ALL SELECT 225572, 31598, 'creature_constitution', '1000'
    UNION ALL SELECT 225573, 31599, 'lair_cell', '5095973'
    UNION ALL SELECT 225574, 31599, 'lair_slot_positions', '67.1,-41.6,-134.8;66.1,-42.8,-137.8'
    UNION ALL SELECT 225575, 31599, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 225576, 31599, 'lair_fix_position', '1'
    UNION ALL SELECT 225577, 31599, 'lair_invisible', '1'
    UNION ALL SELECT 225578, 31599, 'lair_wave_size', '2'
    UNION ALL SELECT 225579, 31599, 'lair_passive_waves', '3'
    UNION ALL SELECT 225580, 31599, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 225581, 31599, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 225582, 31599, 'lair_sight', '16'
    UNION ALL SELECT 225583, 31599, 'creature_xp', '0'
    UNION ALL SELECT 225584, 31599, 'creature_health', '1000'
    UNION ALL SELECT 225585, 31599, 'creature_strength', '1000'
    UNION ALL SELECT 225586, 31599, 'creature_constitution', '1000'
    UNION ALL SELECT 225587, 31600, 'lair_cell', '5095973'
    UNION ALL SELECT 225588, 31600, 'lair_slot_positions', '-9.9,-37.0,-131.8;-9.9,-36.8,-128.8'
    UNION ALL SELECT 225589, 31600, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 225590, 31600, 'lair_fix_position', '1'
    UNION ALL SELECT 225591, 31600, 'lair_invisible', '1'
    UNION ALL SELECT 225592, 31600, 'lair_wave_size', '2'
    UNION ALL SELECT 225593, 31600, 'lair_passive_waves', '3'
    UNION ALL SELECT 225594, 31600, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 225595, 31600, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 225596, 31600, 'lair_sight', '16'
    UNION ALL SELECT 225597, 31600, 'creature_xp', '0'
    UNION ALL SELECT 225598, 31600, 'creature_health', '1000'
    UNION ALL SELECT 225599, 31600, 'creature_strength', '1000'
    UNION ALL SELECT 225600, 31600, 'creature_constitution', '1000'
    UNION ALL SELECT 225601, 31601, 'lair_cell', '5095973'
    UNION ALL SELECT 225602, 31601, 'lair_slot_positions', '33.1,-51.5,-183.8;30.1,-51.7,-184.8'
    UNION ALL SELECT 225603, 31601, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 225604, 31601, 'lair_fix_position', '1'
    UNION ALL SELECT 225605, 31601, 'lair_invisible', '1'
    UNION ALL SELECT 225606, 31601, 'lair_wave_size', '2'
    UNION ALL SELECT 225607, 31601, 'lair_passive_waves', '3'
    UNION ALL SELECT 225608, 31601, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 225609, 31601, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 225610, 31601, 'lair_sight', '16'
    UNION ALL SELECT 225611, 31601, 'creature_xp', '0'
    UNION ALL SELECT 225612, 31601, 'creature_health', '1000'
    UNION ALL SELECT 225613, 31601, 'creature_strength', '1000'
    UNION ALL SELECT 225614, 31601, 'creature_constitution', '1000'
    UNION ALL SELECT 225615, 31602, 'lair_cell', '5095974'
    UNION ALL SELECT 225616, 31602, 'lair_slot_positions', '2.5,-56.3,-182.3;2.5,-56.1,-179.3'
    UNION ALL SELECT 225617, 31602, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 225618, 31602, 'lair_fix_position', '1'
    UNION ALL SELECT 225619, 31602, 'lair_invisible', '1'
    UNION ALL SELECT 225620, 31602, 'lair_wave_size', '2'
    UNION ALL SELECT 225621, 31602, 'lair_passive_waves', '3'
    UNION ALL SELECT 225622, 31602, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 225623, 31602, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 225624, 31602, 'lair_sight', '16'
    UNION ALL SELECT 225625, 31602, 'creature_xp', '0'
    UNION ALL SELECT 225626, 31602, 'creature_health', '1000'
    UNION ALL SELECT 225627, 31602, 'creature_strength', '1000'
    UNION ALL SELECT 225628, 31602, 'creature_constitution', '1000'
    UNION ALL SELECT 225629, 31603, 'lair_cell', '5095975'
    UNION ALL SELECT 225630, 31603, 'lair_slot_positions', '-11.5,-55.6,-227.5;-8.5,-55.9,-227.5'
    UNION ALL SELECT 225631, 31603, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 225632, 31603, 'lair_fix_position', '1'
    UNION ALL SELECT 225633, 31603, 'lair_invisible', '1'
    UNION ALL SELECT 225634, 31603, 'lair_wave_size', '2'
    UNION ALL SELECT 225635, 31603, 'lair_passive_waves', '3'
    UNION ALL SELECT 225636, 31603, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 225637, 31603, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 225638, 31603, 'lair_sight', '16'
    UNION ALL SELECT 225639, 31603, 'creature_xp', '0'
    UNION ALL SELECT 225640, 31603, 'creature_health', '1000'
    UNION ALL SELECT 225641, 31603, 'creature_strength', '1000'
    UNION ALL SELECT 225642, 31603, 'creature_constitution', '1000'
    UNION ALL SELECT 225643, 31604, 'lair_cell', '5095976'
    UNION ALL SELECT 225644, 31604, 'lair_slot_positions', '-115.0,-61.1,-129.8;-112.0,-61.1,-130.8'
    UNION ALL SELECT 225645, 31604, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 225646, 31604, 'lair_fix_position', '1'
    UNION ALL SELECT 225647, 31604, 'lair_invisible', '1'
    UNION ALL SELECT 225648, 31604, 'lair_wave_size', '2'
    UNION ALL SELECT 225649, 31604, 'lair_passive_waves', '3'
    UNION ALL SELECT 225650, 31604, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 225651, 31604, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 225652, 31604, 'lair_sight', '16'
    UNION ALL SELECT 225653, 31604, 'creature_xp', '0'
    UNION ALL SELECT 225654, 31604, 'creature_health', '1000'
    UNION ALL SELECT 225655, 31604, 'creature_strength', '1000'
    UNION ALL SELECT 225656, 31604, 'creature_constitution', '1000'
    UNION ALL SELECT 225657, 31605, 'lair_cell', '5095976'
    UNION ALL SELECT 225658, 31605, 'lair_slot_positions', '-50.0,-62.8,-188.8;-50.0,-62.5,-191.8'
    UNION ALL SELECT 225659, 31605, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 225660, 31605, 'lair_fix_position', '1'
    UNION ALL SELECT 225661, 31605, 'lair_invisible', '1'
    UNION ALL SELECT 225662, 31605, 'lair_wave_size', '2'
    UNION ALL SELECT 225663, 31605, 'lair_passive_waves', '3'
    UNION ALL SELECT 225664, 31605, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 225665, 31605, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 225666, 31605, 'lair_sight', '16'
    UNION ALL SELECT 225667, 31605, 'creature_xp', '0'
    UNION ALL SELECT 225668, 31605, 'creature_health', '1000'
    UNION ALL SELECT 225669, 31605, 'creature_strength', '1000'
    UNION ALL SELECT 225670, 31605, 'creature_constitution', '1000'
    UNION ALL SELECT 225671, 31606, 'lair_cell', '5095976'
    UNION ALL SELECT 225672, 31606, 'lair_slot_positions', '-120.0,-61.6,-200.8;-119.0,-61.8,-197.8'
    UNION ALL SELECT 225673, 31606, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 225674, 31606, 'lair_fix_position', '1'
    UNION ALL SELECT 225675, 31606, 'lair_invisible', '1'
    UNION ALL SELECT 225676, 31606, 'lair_wave_size', '2'
    UNION ALL SELECT 225677, 31606, 'lair_passive_waves', '3'
    UNION ALL SELECT 225678, 31606, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 225679, 31606, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 225680, 31606, 'lair_sight', '16'
    UNION ALL SELECT 225681, 31606, 'creature_xp', '0'
    UNION ALL SELECT 225682, 31606, 'creature_health', '1000'
    UNION ALL SELECT 225683, 31606, 'creature_strength', '1000'
    UNION ALL SELECT 225684, 31606, 'creature_constitution', '1000'
    UNION ALL SELECT 225685, 31607, 'lair_cell', '5095977'
    UNION ALL SELECT 225686, 31607, 'lair_slot_positions', '-59.5,-62.1,-87.3'
    UNION ALL SELECT 225687, 31607, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 225688, 31607, 'lair_fix_position', '1'
    UNION ALL SELECT 225689, 31607, 'lair_invisible', '1'
    UNION ALL SELECT 225690, 31607, 'lair_wave_size', '1'
    UNION ALL SELECT 225691, 31607, 'lair_passive_waves', '3'
    UNION ALL SELECT 225692, 31607, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 225693, 31607, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 225694, 31607, 'lair_sight', '16'
    UNION ALL SELECT 225695, 31607, 'creature_xp', '0'
    UNION ALL SELECT 225696, 31607, 'creature_health', '1000'
    UNION ALL SELECT 225697, 31607, 'creature_strength', '1000'
    UNION ALL SELECT 225698, 31607, 'creature_constitution', '1000'
    UNION ALL SELECT 225699, 31608, 'lair_cell', '5095977'
    UNION ALL SELECT 225700, 31608, 'lair_slot_positions', '-48.5,-61.7,-83.3'
    UNION ALL SELECT 225701, 31608, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 225702, 31608, 'lair_fix_position', '1'
    UNION ALL SELECT 225703, 31608, 'lair_invisible', '1'
    UNION ALL SELECT 225704, 31608, 'lair_wave_size', '1'
    UNION ALL SELECT 225705, 31608, 'lair_passive_waves', '3'
    UNION ALL SELECT 225706, 31608, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 225707, 31608, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 225708, 31608, 'lair_sight', '16'
    UNION ALL SELECT 225709, 31608, 'creature_xp', '0'
    UNION ALL SELECT 225710, 31608, 'creature_health', '1000'
    UNION ALL SELECT 225711, 31608, 'creature_strength', '1000'
    UNION ALL SELECT 225712, 31608, 'creature_constitution', '1000'
    UNION ALL SELECT 225713, 31609, 'lair_cell', '5095977'
    UNION ALL SELECT 225714, 31609, 'lair_slot_positions', '-55.5,-60.6,-98.3'
    UNION ALL SELECT 225715, 31609, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 225716, 31609, 'lair_fix_position', '1'
    UNION ALL SELECT 225717, 31609, 'lair_invisible', '1'
    UNION ALL SELECT 225718, 31609, 'lair_wave_size', '1'
    UNION ALL SELECT 225719, 31609, 'lair_passive_waves', '3'
    UNION ALL SELECT 225720, 31609, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 225721, 31609, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 225722, 31609, 'lair_sight', '16'
    UNION ALL SELECT 225723, 31609, 'creature_xp', '0'
    UNION ALL SELECT 225724, 31609, 'creature_health', '1000'
    UNION ALL SELECT 225725, 31609, 'creature_strength', '1000'
    UNION ALL SELECT 225726, 31609, 'creature_constitution', '1000'
    UNION ALL SELECT 225727, 31610, 'lair_cell', '5095978'
    UNION ALL SELECT 225728, 31610, 'lair_slot_positions', '-16.8,-70.7,-139.7;-16.8,-70.3,-136.7'
    UNION ALL SELECT 225729, 31610, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 225730, 31610, 'lair_fix_position', '1'
    UNION ALL SELECT 225731, 31610, 'lair_invisible', '1'
    UNION ALL SELECT 225732, 31610, 'lair_wave_size', '2'
    UNION ALL SELECT 225733, 31610, 'lair_passive_waves', '3'
    UNION ALL SELECT 225734, 31610, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 225735, 31610, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 225736, 31610, 'lair_sight', '16'
    UNION ALL SELECT 225737, 31610, 'creature_xp', '0'
    UNION ALL SELECT 225738, 31610, 'creature_health', '1000'
    UNION ALL SELECT 225739, 31610, 'creature_strength', '1000'
    UNION ALL SELECT 225740, 31610, 'creature_constitution', '1000'
    UNION ALL SELECT 225741, 31611, 'lair_cell', '5095979'
    UNION ALL SELECT 225742, 31611, 'lair_slot_positions', '-84.9,-92.1,-98.0;-81.9,-91.7,-99.0'
    UNION ALL SELECT 225743, 31611, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 225744, 31611, 'lair_fix_position', '1'
    UNION ALL SELECT 225745, 31611, 'lair_invisible', '1'
    UNION ALL SELECT 225746, 31611, 'lair_wave_size', '2'
    UNION ALL SELECT 225747, 31611, 'lair_passive_waves', '3'
    UNION ALL SELECT 225748, 31611, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 225749, 31611, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 225750, 31611, 'lair_sight', '16'
    UNION ALL SELECT 225751, 31611, 'creature_xp', '0'
    UNION ALL SELECT 225752, 31611, 'creature_health', '1000'
    UNION ALL SELECT 225753, 31611, 'creature_strength', '1000'
    UNION ALL SELECT 225754, 31611, 'creature_constitution', '1000'
    UNION ALL SELECT 225755, 31612, 'lair_cell', '5095991'
    UNION ALL SELECT 225756, 31612, 'lair_slot_positions', '56.2,-50.1,-9.5;54.2,-49.3,-9.5;58.2,-50.8,-9.5'
    UNION ALL SELECT 225757, 31612, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 225758, 31612, 'lair_fix_position', '1'
    UNION ALL SELECT 225759, 31612, 'lair_invisible', '1'
    UNION ALL SELECT 225760, 31612, 'lair_wave_size', '3'
    UNION ALL SELECT 225761, 31612, 'lair_passive_waves', '3'
    UNION ALL SELECT 225762, 31612, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 225763, 31612, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 225764, 31612, 'lair_sight', '16'
    UNION ALL SELECT 225765, 31612, 'creature_xp', '0'
    UNION ALL SELECT 225766, 31612, 'creature_health', '1000'
    UNION ALL SELECT 225767, 31612, 'creature_strength', '1000'
    UNION ALL SELECT 225768, 31612, 'creature_constitution', '1000'
    UNION ALL SELECT 225769, 31613, 'lair_cell', '5095991'
    UNION ALL SELECT 225770, 31613, 'lair_slot_positions', '28.2,-43.5,-69.5;30.2,-44.1,-69.5'
    UNION ALL SELECT 225771, 31613, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 225772, 31613, 'lair_fix_position', '1'
    UNION ALL SELECT 225773, 31613, 'lair_invisible', '1'
    UNION ALL SELECT 225774, 31613, 'lair_wave_size', '2'
    UNION ALL SELECT 225775, 31613, 'lair_passive_waves', '3'
    UNION ALL SELECT 225776, 31613, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 225777, 31613, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 225778, 31613, 'lair_sight', '16'
    UNION ALL SELECT 225779, 31613, 'creature_xp', '0'
    UNION ALL SELECT 225780, 31613, 'creature_health', '1000'
    UNION ALL SELECT 225781, 31613, 'creature_strength', '1000'
    UNION ALL SELECT 225782, 31613, 'creature_constitution', '1000'
    UNION ALL SELECT 225783, 31614, 'lair_cell', '5095992'
    UNION ALL SELECT 225784, 31614, 'lair_slot_positions', '70.4,-68.2,-35.7;72.4,-67.9,-35.7'
    UNION ALL SELECT 225785, 31614, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 225786, 31614, 'lair_fix_position', '1'
    UNION ALL SELECT 225787, 31614, 'lair_invisible', '1'
    UNION ALL SELECT 225788, 31614, 'lair_wave_size', '2'
    UNION ALL SELECT 225789, 31614, 'lair_passive_waves', '3'
    UNION ALL SELECT 225790, 31614, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 225791, 31614, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 225792, 31614, 'lair_sight', '16'
    UNION ALL SELECT 225793, 31614, 'creature_xp', '0'
    UNION ALL SELECT 225794, 31614, 'creature_health', '1000'
    UNION ALL SELECT 225795, 31614, 'creature_strength', '1000'
    UNION ALL SELECT 225796, 31614, 'creature_constitution', '1000'
    UNION ALL SELECT 225797, 31615, 'lair_cell', '5095992'
    UNION ALL SELECT 225798, 31615, 'lair_slot_positions', '93.4,-61.2,-7.7;91.4,-61.4,-7.7;93.4,-61.7,-9.7'
    UNION ALL SELECT 225799, 31615, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 225800, 31615, 'lair_fix_position', '1'
    UNION ALL SELECT 225801, 31615, 'lair_invisible', '1'
    UNION ALL SELECT 225802, 31615, 'lair_wave_size', '3'
    UNION ALL SELECT 225803, 31615, 'lair_passive_waves', '3'
    UNION ALL SELECT 225804, 31615, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 225805, 31615, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 225806, 31615, 'lair_sight', '16'
    UNION ALL SELECT 225807, 31615, 'creature_xp', '0'
    UNION ALL SELECT 225808, 31615, 'creature_health', '1000'
    UNION ALL SELECT 225809, 31615, 'creature_strength', '1000'
    UNION ALL SELECT 225810, 31615, 'creature_constitution', '1000'
    UNION ALL SELECT 225811, 31616, 'lair_cell', '5095993'
    UNION ALL SELECT 225812, 31616, 'lair_slot_positions', '63.4,-76.5,-83.4;63.4,-76.6,-81.4'
    UNION ALL SELECT 225813, 31616, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 225814, 31616, 'lair_fix_position', '1'
    UNION ALL SELECT 225815, 31616, 'lair_invisible', '1'
    UNION ALL SELECT 225816, 31616, 'lair_wave_size', '2'
    UNION ALL SELECT 225817, 31616, 'lair_passive_waves', '3'
    UNION ALL SELECT 225818, 31616, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 225819, 31616, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 225820, 31616, 'lair_sight', '16'
    UNION ALL SELECT 225821, 31616, 'creature_xp', '0'
    UNION ALL SELECT 225822, 31616, 'creature_health', '1000'
    UNION ALL SELECT 225823, 31616, 'creature_strength', '1000'
    UNION ALL SELECT 225824, 31616, 'creature_constitution', '1000'
    UNION ALL SELECT 225825, 31617, 'lair_cell', '5095993'
    UNION ALL SELECT 225826, 31617, 'lair_slot_positions', '93.4,-74.4,-56.4;91.4,-75.1,-56.4'
    UNION ALL SELECT 225827, 31617, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 225828, 31617, 'lair_fix_position', '1'
    UNION ALL SELECT 225829, 31617, 'lair_invisible', '1'
    UNION ALL SELECT 225830, 31617, 'lair_wave_size', '2'
    UNION ALL SELECT 225831, 31617, 'lair_passive_waves', '3'
    UNION ALL SELECT 225832, 31617, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 225833, 31617, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 225834, 31617, 'lair_sight', '16'
    UNION ALL SELECT 225835, 31617, 'creature_xp', '0'
    UNION ALL SELECT 225836, 31617, 'creature_health', '1000'
    UNION ALL SELECT 225837, 31617, 'creature_strength', '1000'
    UNION ALL SELECT 225838, 31617, 'creature_constitution', '1000'
    UNION ALL SELECT 225839, 31618, 'lair_cell', '5095994'
    UNION ALL SELECT 225840, 31618, 'lair_slot_positions', '81.9,-46.6,-109.2;81.9,-46.9,-107.2;83.9,-46.7,-109.2'
    UNION ALL SELECT 225841, 31618, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 225842, 31618, 'lair_fix_position', '1'
    UNION ALL SELECT 225843, 31618, 'lair_invisible', '1'
    UNION ALL SELECT 225844, 31618, 'lair_wave_size', '3'
    UNION ALL SELECT 225845, 31618, 'lair_passive_waves', '3'
    UNION ALL SELECT 225846, 31618, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 225847, 31618, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 225848, 31618, 'lair_sight', '16'
    UNION ALL SELECT 225849, 31618, 'creature_xp', '0'
    UNION ALL SELECT 225850, 31618, 'creature_health', '1000'
    UNION ALL SELECT 225851, 31618, 'creature_strength', '1000'
    UNION ALL SELECT 225852, 31618, 'creature_constitution', '1000'
    UNION ALL SELECT 225853, 31619, 'lair_cell', '5095995'
    UNION ALL SELECT 225854, 31619, 'lair_slot_positions', '59.8,-67.2,-130.9;60.8,-66.6,-132.9'
    UNION ALL SELECT 225855, 31619, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 225856, 31619, 'lair_fix_position', '1'
    UNION ALL SELECT 225857, 31619, 'lair_invisible', '1'
    UNION ALL SELECT 225858, 31619, 'lair_wave_size', '2'
    UNION ALL SELECT 225859, 31619, 'lair_passive_waves', '3'
    UNION ALL SELECT 225860, 31619, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 225861, 31619, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 225862, 31619, 'lair_sight', '16'
    UNION ALL SELECT 225863, 31619, 'creature_xp', '0'
    UNION ALL SELECT 225864, 31619, 'creature_health', '1000'
    UNION ALL SELECT 225865, 31619, 'creature_strength', '1000'
    UNION ALL SELECT 225866, 31619, 'creature_constitution', '1000'
    UNION ALL SELECT 225867, 31620, 'lair_cell', '5095996'
    UNION ALL SELECT 225868, 31620, 'lair_slot_positions', '76.3,-65.9,-139.0;78.3,-65.6,-139.0;75.3,-65.9,-141.0'
    UNION ALL SELECT 225869, 31620, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 225870, 31620, 'lair_fix_position', '1'
    UNION ALL SELECT 225871, 31620, 'lair_invisible', '1'
    UNION ALL SELECT 225872, 31620, 'lair_wave_size', '3'
    UNION ALL SELECT 225873, 31620, 'lair_passive_waves', '3'
    UNION ALL SELECT 225874, 31620, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 225875, 31620, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 225876, 31620, 'lair_sight', '16'
    UNION ALL SELECT 225877, 31620, 'creature_xp', '0'
    UNION ALL SELECT 225878, 31620, 'creature_health', '1000'
    UNION ALL SELECT 225879, 31620, 'creature_strength', '1000'
    UNION ALL SELECT 225880, 31620, 'creature_constitution', '1000'
    UNION ALL SELECT 225881, 31621, 'lair_cell', '5095997'
    UNION ALL SELECT 225882, 31621, 'lair_slot_positions', '113.1,-67.2,-90.3;113.1,-67.0,-92.3'
    UNION ALL SELECT 225883, 31621, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 225884, 31621, 'lair_fix_position', '1'
    UNION ALL SELECT 225885, 31621, 'lair_invisible', '1'
    UNION ALL SELECT 225886, 31621, 'lair_wave_size', '2'
    UNION ALL SELECT 225887, 31621, 'lair_passive_waves', '3'
    UNION ALL SELECT 225888, 31621, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 225889, 31621, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 225890, 31621, 'lair_sight', '16'
    UNION ALL SELECT 225891, 31621, 'creature_xp', '0'
    UNION ALL SELECT 225892, 31621, 'creature_health', '1000'
    UNION ALL SELECT 225893, 31621, 'creature_strength', '1000'
    UNION ALL SELECT 225894, 31621, 'creature_constitution', '1000'
    UNION ALL SELECT 225895, 31622, 'lair_cell', '5095997'
    UNION ALL SELECT 225896, 31622, 'lair_slot_positions', '155.1,-65.6,-129.3;153.1,-66.0,-129.3'
    UNION ALL SELECT 225897, 31622, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 225898, 31622, 'lair_fix_position', '1'
    UNION ALL SELECT 225899, 31622, 'lair_invisible', '1'
    UNION ALL SELECT 225900, 31622, 'lair_wave_size', '2'
    UNION ALL SELECT 225901, 31622, 'lair_passive_waves', '3'
    UNION ALL SELECT 225902, 31622, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 225903, 31622, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 225904, 31622, 'lair_sight', '16'
    UNION ALL SELECT 225905, 31622, 'creature_xp', '0'
    UNION ALL SELECT 225906, 31622, 'creature_health', '1000'
    UNION ALL SELECT 225907, 31622, 'creature_strength', '1000'
    UNION ALL SELECT 225908, 31622, 'creature_constitution', '1000'
    UNION ALL SELECT 225909, 31623, 'lair_cell', '5095997'
    UNION ALL SELECT 225910, 31623, 'lair_slot_positions', '117.1,-66.7,-129.3;119.1,-66.8,-129.3;115.1,-66.4,-128.3'
    UNION ALL SELECT 225911, 31623, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 225912, 31623, 'lair_fix_position', '1'
    UNION ALL SELECT 225913, 31623, 'lair_invisible', '1'
    UNION ALL SELECT 225914, 31623, 'lair_wave_size', '3'
    UNION ALL SELECT 225915, 31623, 'lair_passive_waves', '3'
    UNION ALL SELECT 225916, 31623, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 225917, 31623, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 225918, 31623, 'lair_sight', '16'
    UNION ALL SELECT 225919, 31623, 'creature_xp', '0'
    UNION ALL SELECT 225920, 31623, 'creature_health', '1000'
    UNION ALL SELECT 225921, 31623, 'creature_strength', '1000'
    UNION ALL SELECT 225922, 31623, 'creature_constitution', '1000'
    UNION ALL SELECT 225923, 31624, 'lair_cell', '5095998'
    UNION ALL SELECT 225924, 31624, 'lair_slot_positions', '189.2,-65.7,-95.1'
    UNION ALL SELECT 225925, 31624, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 225926, 31624, 'lair_fix_position', '1'
    UNION ALL SELECT 225927, 31624, 'lair_invisible', '1'
    UNION ALL SELECT 225928, 31624, 'lair_wave_size', '1'
    UNION ALL SELECT 225929, 31624, 'lair_passive_waves', '3'
    UNION ALL SELECT 225930, 31624, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 225931, 31624, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 225932, 31624, 'lair_sight', '16'
    UNION ALL SELECT 225933, 31624, 'creature_xp', '0'
    UNION ALL SELECT 225934, 31624, 'creature_health', '1000'
    UNION ALL SELECT 225935, 31624, 'creature_strength', '1000'
    UNION ALL SELECT 225936, 31624, 'creature_constitution', '1000'
    UNION ALL SELECT 225937, 31625, 'lair_cell', '5095998'
    UNION ALL SELECT 225938, 31625, 'lair_slot_positions', '178.2,-66.1,-99.1'
    UNION ALL SELECT 225939, 31625, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 225940, 31625, 'lair_fix_position', '1'
    UNION ALL SELECT 225941, 31625, 'lair_invisible', '1'
    UNION ALL SELECT 225942, 31625, 'lair_wave_size', '1'
    UNION ALL SELECT 225943, 31625, 'lair_passive_waves', '3'
    UNION ALL SELECT 225944, 31625, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 225945, 31625, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 225946, 31625, 'lair_sight', '16'
    UNION ALL SELECT 225947, 31625, 'creature_xp', '0'
    UNION ALL SELECT 225948, 31625, 'creature_health', '1000'
    UNION ALL SELECT 225949, 31625, 'creature_strength', '1000'
    UNION ALL SELECT 225950, 31625, 'creature_constitution', '1000'
    UNION ALL SELECT 225951, 31626, 'lair_cell', '5095998'
    UNION ALL SELECT 225952, 31626, 'lair_slot_positions', '192.2,-66.9,-106.1;192.2,-66.9,-104.1'
    UNION ALL SELECT 225953, 31626, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 225954, 31626, 'lair_fix_position', '1'
    UNION ALL SELECT 225955, 31626, 'lair_invisible', '1'
    UNION ALL SELECT 225956, 31626, 'lair_wave_size', '2'
    UNION ALL SELECT 225957, 31626, 'lair_passive_waves', '3'
    UNION ALL SELECT 225958, 31626, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 225959, 31626, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 225960, 31626, 'lair_sight', '16'
    UNION ALL SELECT 225961, 31626, 'creature_xp', '0'
    UNION ALL SELECT 225962, 31626, 'creature_health', '1000'
    UNION ALL SELECT 225963, 31626, 'creature_strength', '1000'
    UNION ALL SELECT 225964, 31626, 'creature_constitution', '1000'
    UNION ALL SELECT 225965, 31627, 'lair_cell', '5095999'
    UNION ALL SELECT 225966, 31627, 'lair_slot_positions', '49.1,-51.5,-91.4;49.1,-50.7,-93.4'
    UNION ALL SELECT 225967, 31627, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 225968, 31627, 'lair_fix_position', '1'
    UNION ALL SELECT 225969, 31627, 'lair_invisible', '1'
    UNION ALL SELECT 225970, 31627, 'lair_wave_size', '2'
    UNION ALL SELECT 225971, 31627, 'lair_passive_waves', '3'
    UNION ALL SELECT 225972, 31627, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 225973, 31627, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 225974, 31627, 'lair_sight', '16'
    UNION ALL SELECT 225975, 31627, 'creature_xp', '0'
    UNION ALL SELECT 225976, 31627, 'creature_health', '1000'
    UNION ALL SELECT 225977, 31627, 'creature_strength', '1000'
    UNION ALL SELECT 225978, 31627, 'creature_constitution', '1000'
    UNION ALL SELECT 225979, 31628, 'lair_cell', '5096000'
    UNION ALL SELECT 225980, 31628, 'lair_slot_positions', '90.2,-47.1,-139.4;88.2,-47.2,-139.4'
    UNION ALL SELECT 225981, 31628, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 225982, 31628, 'lair_fix_position', '1'
    UNION ALL SELECT 225983, 31628, 'lair_invisible', '1'
    UNION ALL SELECT 225984, 31628, 'lair_wave_size', '2'
    UNION ALL SELECT 225985, 31628, 'lair_passive_waves', '3'
    UNION ALL SELECT 225986, 31628, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 225987, 31628, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 225988, 31628, 'lair_sight', '16'
    UNION ALL SELECT 225989, 31628, 'creature_xp', '0'
    UNION ALL SELECT 225990, 31628, 'creature_health', '1000'
    UNION ALL SELECT 225991, 31628, 'creature_strength', '1000'
    UNION ALL SELECT 225992, 31628, 'creature_constitution', '1000'
    UNION ALL SELECT 225993, 31629, 'lair_cell', '5407164'
    UNION ALL SELECT 225994, 31629, 'lair_slot_positions', '-11.1,-34.6,-38.3;-9.1,-34.6,-38.3;-10.1,-33.5,-36.3'
    UNION ALL SELECT 225995, 31629, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 225996, 31629, 'lair_fix_position', '1'
    UNION ALL SELECT 225997, 31629, 'lair_invisible', '1'
    UNION ALL SELECT 225998, 31629, 'lair_wave_size', '3'
    UNION ALL SELECT 225999, 31629, 'lair_passive_waves', '3'
    UNION ALL SELECT 226000, 31629, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 226001, 31629, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 226002, 31629, 'lair_sight', '16'
    UNION ALL SELECT 226003, 31629, 'creature_xp', '0'
    UNION ALL SELECT 226004, 31629, 'creature_health', '1000'
    UNION ALL SELECT 226005, 31629, 'creature_strength', '1000'
    UNION ALL SELECT 226006, 31629, 'creature_constitution', '1000'
    UNION ALL SELECT 226007, 31630, 'lair_cell', '5407165'
    UNION ALL SELECT 226008, 31630, 'lair_slot_positions', '8.8,-40.8,-62.0;8.8,-40.9,-64.0;6.8,-40.7,-62.0'
    UNION ALL SELECT 226009, 31630, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 226010, 31630, 'lair_fix_position', '1'
    UNION ALL SELECT 226011, 31630, 'lair_invisible', '1'
    UNION ALL SELECT 226012, 31630, 'lair_wave_size', '3'
    UNION ALL SELECT 226013, 31630, 'lair_passive_waves', '3'
    UNION ALL SELECT 226014, 31630, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 226015, 31630, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 226016, 31630, 'lair_sight', '16'
    UNION ALL SELECT 226017, 31630, 'creature_xp', '0'
    UNION ALL SELECT 226018, 31630, 'creature_health', '1000'
    UNION ALL SELECT 226019, 31630, 'creature_strength', '1000'
    UNION ALL SELECT 226020, 31630, 'creature_constitution', '1000'
    UNION ALL SELECT 226021, 31631, 'lair_cell', '5407166'
    UNION ALL SELECT 226022, 31631, 'lair_slot_positions', '49.5,-46.9,-54.1;49.5,-47.0,-56.1;47.5,-47.0,-54.1'
    UNION ALL SELECT 226023, 31631, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 226024, 31631, 'lair_fix_position', '1'
    UNION ALL SELECT 226025, 31631, 'lair_invisible', '1'
    UNION ALL SELECT 226026, 31631, 'lair_wave_size', '3'
    UNION ALL SELECT 226027, 31631, 'lair_passive_waves', '3'
    UNION ALL SELECT 226028, 31631, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 226029, 31631, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 226030, 31631, 'lair_sight', '16'
    UNION ALL SELECT 226031, 31631, 'creature_xp', '0'
    UNION ALL SELECT 226032, 31631, 'creature_health', '1000'
    UNION ALL SELECT 226033, 31631, 'creature_strength', '1000'
    UNION ALL SELECT 226034, 31631, 'creature_constitution', '1000'
    UNION ALL SELECT 226035, 31632, 'lair_cell', '5407167'
    UNION ALL SELECT 226036, 31632, 'lair_slot_positions', '50.1,-47.5,-118.8;50.1,-47.1,-116.8;50.1,-47.8,-120.8'
    UNION ALL SELECT 226037, 31632, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 226038, 31632, 'lair_fix_position', '1'
    UNION ALL SELECT 226039, 31632, 'lair_invisible', '1'
    UNION ALL SELECT 226040, 31632, 'lair_wave_size', '3'
    UNION ALL SELECT 226041, 31632, 'lair_passive_waves', '3'
    UNION ALL SELECT 226042, 31632, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 226043, 31632, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 226044, 31632, 'lair_sight', '16'
    UNION ALL SELECT 226045, 31632, 'creature_xp', '0'
    UNION ALL SELECT 226046, 31632, 'creature_health', '1000'
    UNION ALL SELECT 226047, 31632, 'creature_strength', '1000'
    UNION ALL SELECT 226048, 31632, 'creature_constitution', '1000'
    UNION ALL SELECT 226049, 31633, 'lair_cell', '5407167'
    UNION ALL SELECT 226050, 31633, 'lair_slot_positions', '19.1,-62.4,-180.8;20.1,-62.4,-178.8;21.1,-61.7,-180.8'
    UNION ALL SELECT 226051, 31633, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 226052, 31633, 'lair_fix_position', '1'
    UNION ALL SELECT 226053, 31633, 'lair_invisible', '1'
    UNION ALL SELECT 226054, 31633, 'lair_wave_size', '3'
    UNION ALL SELECT 226055, 31633, 'lair_passive_waves', '3'
    UNION ALL SELECT 226056, 31633, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 226057, 31633, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 226058, 31633, 'lair_sight', '16'
    UNION ALL SELECT 226059, 31633, 'creature_xp', '0'
    UNION ALL SELECT 226060, 31633, 'creature_health', '1000'
    UNION ALL SELECT 226061, 31633, 'creature_strength', '1000'
    UNION ALL SELECT 226062, 31633, 'creature_constitution', '1000'
    UNION ALL SELECT 226063, 31634, 'lair_cell', '5407167'
    UNION ALL SELECT 226064, 31634, 'lair_slot_positions', '-8.9,-44.9,-133.8;-10.9,-44.8,-133.8;-8.9,-44.8,-135.8'
    UNION ALL SELECT 226065, 31634, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 226066, 31634, 'lair_fix_position', '1'
    UNION ALL SELECT 226067, 31634, 'lair_invisible', '1'
    UNION ALL SELECT 226068, 31634, 'lair_wave_size', '3'
    UNION ALL SELECT 226069, 31634, 'lair_passive_waves', '3'
    UNION ALL SELECT 226070, 31634, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 226071, 31634, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 226072, 31634, 'lair_sight', '16'
    UNION ALL SELECT 226073, 31634, 'creature_xp', '0'
    UNION ALL SELECT 226074, 31634, 'creature_health', '1000'
    UNION ALL SELECT 226075, 31634, 'creature_strength', '1000'
    UNION ALL SELECT 226076, 31634, 'creature_constitution', '1000'
    UNION ALL SELECT 226077, 31635, 'lair_cell', '5407167'
    UNION ALL SELECT 226078, 31635, 'lair_slot_positions', '74.1,-58.7,-164.8;72.1,-58.6,-164.8;74.1,-58.1,-162.8'
    UNION ALL SELECT 226079, 31635, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 226080, 31635, 'lair_fix_position', '1'
    UNION ALL SELECT 226081, 31635, 'lair_invisible', '1'
    UNION ALL SELECT 226082, 31635, 'lair_wave_size', '3'
    UNION ALL SELECT 226083, 31635, 'lair_passive_waves', '3'
    UNION ALL SELECT 226084, 31635, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 226085, 31635, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 226086, 31635, 'lair_sight', '16'
    UNION ALL SELECT 226087, 31635, 'creature_xp', '0'
    UNION ALL SELECT 226088, 31635, 'creature_health', '1000'
    UNION ALL SELECT 226089, 31635, 'creature_strength', '1000'
    UNION ALL SELECT 226090, 31635, 'creature_constitution', '1000'
    UNION ALL SELECT 226091, 31636, 'lair_cell', '5407168'
    UNION ALL SELECT 226092, 31636, 'lair_slot_positions', '-14.5,-64.1,-183.3;-12.5,-64.0,-183.3;-16.5,-64.0,-183.3'
    UNION ALL SELECT 226093, 31636, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 226094, 31636, 'lair_fix_position', '1'
    UNION ALL SELECT 226095, 31636, 'lair_invisible', '1'
    UNION ALL SELECT 226096, 31636, 'lair_wave_size', '3'
    UNION ALL SELECT 226097, 31636, 'lair_passive_waves', '3'
    UNION ALL SELECT 226098, 31636, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 226099, 31636, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 226100, 31636, 'lair_sight', '16'
    UNION ALL SELECT 226101, 31636, 'creature_xp', '0'
    UNION ALL SELECT 226102, 31636, 'creature_health', '1000'
    UNION ALL SELECT 226103, 31636, 'creature_strength', '1000'
    UNION ALL SELECT 226104, 31636, 'creature_constitution', '1000'
    UNION ALL SELECT 226105, 31637, 'lair_cell', '5407169'
    UNION ALL SELECT 226106, 31637, 'lair_slot_positions', '-17.5,-65.7,-239.5;-17.5,-66.1,-237.5;-18.5,-65.6,-241.5'
    UNION ALL SELECT 226107, 31637, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 226108, 31637, 'lair_fix_position', '1'
    UNION ALL SELECT 226109, 31637, 'lair_invisible', '1'
    UNION ALL SELECT 226110, 31637, 'lair_wave_size', '3'
    UNION ALL SELECT 226111, 31637, 'lair_passive_waves', '3'
    UNION ALL SELECT 226112, 31637, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 226113, 31637, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 226114, 31637, 'lair_sight', '16'
    UNION ALL SELECT 226115, 31637, 'creature_xp', '0'
    UNION ALL SELECT 226116, 31637, 'creature_health', '1000'
    UNION ALL SELECT 226117, 31637, 'creature_strength', '1000'
    UNION ALL SELECT 226118, 31637, 'creature_constitution', '1000'
    UNION ALL SELECT 226119, 31638, 'lair_cell', '5407170'
    UNION ALL SELECT 226120, 31638, 'lair_slot_positions', '-103.0,-70.5,-123.8;-103.0,-70.3,-125.8;-101.0,-70.5,-123.8'
    UNION ALL SELECT 226121, 31638, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 226122, 31638, 'lair_fix_position', '1'
    UNION ALL SELECT 226123, 31638, 'lair_invisible', '1'
    UNION ALL SELECT 226124, 31638, 'lair_wave_size', '3'
    UNION ALL SELECT 226125, 31638, 'lair_passive_waves', '3'
    UNION ALL SELECT 226126, 31638, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 226127, 31638, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 226128, 31638, 'lair_sight', '16'
    UNION ALL SELECT 226129, 31638, 'creature_xp', '0'
    UNION ALL SELECT 226130, 31638, 'creature_health', '1000'
    UNION ALL SELECT 226131, 31638, 'creature_strength', '1000'
    UNION ALL SELECT 226132, 31638, 'creature_constitution', '1000'
    UNION ALL SELECT 226133, 31639, 'lair_cell', '5407170'
    UNION ALL SELECT 226134, 31639, 'lair_slot_positions', '-62.0,-70.2,-201.8;-64.0,-70.3,-201.8;-60.0,-70.0,-200.8'
    UNION ALL SELECT 226135, 31639, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 226136, 31639, 'lair_fix_position', '1'
    UNION ALL SELECT 226137, 31639, 'lair_invisible', '1'
    UNION ALL SELECT 226138, 31639, 'lair_wave_size', '3'
    UNION ALL SELECT 226139, 31639, 'lair_passive_waves', '3'
    UNION ALL SELECT 226140, 31639, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 226141, 31639, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 226142, 31639, 'lair_sight', '16'
    UNION ALL SELECT 226143, 31639, 'creature_xp', '0'
    UNION ALL SELECT 226144, 31639, 'creature_health', '1000'
    UNION ALL SELECT 226145, 31639, 'creature_strength', '1000'
    UNION ALL SELECT 226146, 31639, 'creature_constitution', '1000'
    UNION ALL SELECT 226147, 31640, 'lair_cell', '5407170'
    UNION ALL SELECT 226148, 31640, 'lair_slot_positions', '-121.0,-69.8,-190.8;-121.0,-69.6,-188.8;-123.0,-69.8,-190.8'
    UNION ALL SELECT 226149, 31640, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 226150, 31640, 'lair_fix_position', '1'
    UNION ALL SELECT 226151, 31640, 'lair_invisible', '1'
    UNION ALL SELECT 226152, 31640, 'lair_wave_size', '3'
    UNION ALL SELECT 226153, 31640, 'lair_passive_waves', '3'
    UNION ALL SELECT 226154, 31640, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 226155, 31640, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 226156, 31640, 'lair_sight', '16'
    UNION ALL SELECT 226157, 31640, 'creature_xp', '0'
    UNION ALL SELECT 226158, 31640, 'creature_health', '1000'
    UNION ALL SELECT 226159, 31640, 'creature_strength', '1000'
    UNION ALL SELECT 226160, 31640, 'creature_constitution', '1000'
    UNION ALL SELECT 226161, 31641, 'lair_cell', '5407170'
    UNION ALL SELECT 226162, 31641, 'lair_slot_positions', '-72.0,-70.8,-156.8;-72.0,-70.9,-154.8;-70.0,-70.7,-156.8'
    UNION ALL SELECT 226163, 31641, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 226164, 31641, 'lair_fix_position', '1'
    UNION ALL SELECT 226165, 31641, 'lair_invisible', '1'
    UNION ALL SELECT 226166, 31641, 'lair_wave_size', '3'
    UNION ALL SELECT 226167, 31641, 'lair_passive_waves', '3'
    UNION ALL SELECT 226168, 31641, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 226169, 31641, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 226170, 31641, 'lair_sight', '16'
    UNION ALL SELECT 226171, 31641, 'creature_xp', '0'
    UNION ALL SELECT 226172, 31641, 'creature_health', '1000'
    UNION ALL SELECT 226173, 31641, 'creature_strength', '1000'
    UNION ALL SELECT 226174, 31641, 'creature_constitution', '1000'
    UNION ALL SELECT 226175, 31642, 'lair_cell', '5407171'
    UNION ALL SELECT 226176, 31642, 'lair_slot_positions', '-29.5,-69.7,-99.3'
    UNION ALL SELECT 226177, 31642, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 226178, 31642, 'lair_fix_position', '1'
    UNION ALL SELECT 226179, 31642, 'lair_invisible', '1'
    UNION ALL SELECT 226180, 31642, 'lair_wave_size', '1'
    UNION ALL SELECT 226181, 31642, 'lair_passive_waves', '3'
    UNION ALL SELECT 226182, 31642, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 226183, 31642, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 226184, 31642, 'lair_sight', '16'
    UNION ALL SELECT 226185, 31642, 'creature_xp', '0'
    UNION ALL SELECT 226186, 31642, 'creature_health', '1000'
    UNION ALL SELECT 226187, 31642, 'creature_strength', '1000'
    UNION ALL SELECT 226188, 31642, 'creature_constitution', '1000'
    UNION ALL SELECT 226189, 31643, 'lair_cell', '5407171'
    UNION ALL SELECT 226190, 31643, 'lair_slot_positions', '-19.5,-69.6,-93.3'
    UNION ALL SELECT 226191, 31643, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 226192, 31643, 'lair_fix_position', '1'
    UNION ALL SELECT 226193, 31643, 'lair_invisible', '1'
    UNION ALL SELECT 226194, 31643, 'lair_wave_size', '1'
    UNION ALL SELECT 226195, 31643, 'lair_passive_waves', '3'
    UNION ALL SELECT 226196, 31643, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 226197, 31643, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 226198, 31643, 'lair_sight', '16'
    UNION ALL SELECT 226199, 31643, 'creature_xp', '0'
    UNION ALL SELECT 226200, 31643, 'creature_health', '1000'
    UNION ALL SELECT 226201, 31643, 'creature_strength', '1000'
    UNION ALL SELECT 226202, 31643, 'creature_constitution', '1000'
    UNION ALL SELECT 226203, 31644, 'lair_cell', '5407171'
    UNION ALL SELECT 226204, 31644, 'lair_slot_positions', '-40.5,-70.0,-95.3'
    UNION ALL SELECT 226205, 31644, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 226206, 31644, 'lair_fix_position', '1'
    UNION ALL SELECT 226207, 31644, 'lair_invisible', '1'
    UNION ALL SELECT 226208, 31644, 'lair_wave_size', '1'
    UNION ALL SELECT 226209, 31644, 'lair_passive_waves', '3'
    UNION ALL SELECT 226210, 31644, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 226211, 31644, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 226212, 31644, 'lair_sight', '16'
    UNION ALL SELECT 226213, 31644, 'creature_xp', '0'
    UNION ALL SELECT 226214, 31644, 'creature_health', '1000'
    UNION ALL SELECT 226215, 31644, 'creature_strength', '1000'
    UNION ALL SELECT 226216, 31644, 'creature_constitution', '1000'
    UNION ALL SELECT 226217, 31645, 'lair_cell', '5407171'
    UNION ALL SELECT 226218, 31645, 'lair_slot_positions', '-33.5,-70.4,-110.3'
    UNION ALL SELECT 226219, 31645, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 226220, 31645, 'lair_fix_position', '1'
    UNION ALL SELECT 226221, 31645, 'lair_invisible', '1'
    UNION ALL SELECT 226222, 31645, 'lair_wave_size', '1'
    UNION ALL SELECT 226223, 31645, 'lair_passive_waves', '3'
    UNION ALL SELECT 226224, 31645, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 226225, 31645, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 226226, 31645, 'lair_sight', '16'
    UNION ALL SELECT 226227, 31645, 'creature_xp', '0'
    UNION ALL SELECT 226228, 31645, 'creature_health', '1000'
    UNION ALL SELECT 226229, 31645, 'creature_strength', '1000'
    UNION ALL SELECT 226230, 31645, 'creature_constitution', '1000'
    UNION ALL SELECT 226231, 31646, 'lair_cell', '5407172'
    UNION ALL SELECT 226232, 31646, 'lair_slot_positions', '-47.8,-87.0,-149.7;-45.8,-86.0,-148.7;-49.8,-87.9,-150.7'
    UNION ALL SELECT 226233, 31646, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 226234, 31646, 'lair_fix_position', '1'
    UNION ALL SELECT 226235, 31646, 'lair_invisible', '1'
    UNION ALL SELECT 226236, 31646, 'lair_wave_size', '3'
    UNION ALL SELECT 226237, 31646, 'lair_passive_waves', '3'
    UNION ALL SELECT 226238, 31646, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 226239, 31646, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 226240, 31646, 'lair_sight', '16'
    UNION ALL SELECT 226241, 31646, 'creature_xp', '0'
    UNION ALL SELECT 226242, 31646, 'creature_health', '1000'
    UNION ALL SELECT 226243, 31646, 'creature_strength', '1000'
    UNION ALL SELECT 226244, 31646, 'creature_constitution', '1000'
    UNION ALL SELECT 226245, 31647, 'lair_cell', '5407173'
    UNION ALL SELECT 226246, 31647, 'lair_slot_positions', '-82.9,-100.0,-102.0;-82.9,-99.8,-100.0;-84.9,-100.2,-102.0'
    UNION ALL SELECT 226247, 31647, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 226248, 31647, 'lair_fix_position', '1'
    UNION ALL SELECT 226249, 31647, 'lair_invisible', '1'
    UNION ALL SELECT 226250, 31647, 'lair_wave_size', '3'
    UNION ALL SELECT 226251, 31647, 'lair_passive_waves', '3'
    UNION ALL SELECT 226252, 31647, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 226253, 31647, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 226254, 31647, 'lair_sight', '16'
    UNION ALL SELECT 226255, 31647, 'creature_xp', '0'
    UNION ALL SELECT 226256, 31647, 'creature_health', '1000'
    UNION ALL SELECT 226257, 31647, 'creature_strength', '1000'
    UNION ALL SELECT 226258, 31647, 'creature_constitution', '1000'
    UNION ALL SELECT 226259, 31648, 'lair_cell', '3566202'
    UNION ALL SELECT 226260, 31648, 'lair_slot_positions', '12.5,-12.0,33.4;12.5,-12.0,31.4'
    UNION ALL SELECT 226261, 31648, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 226262, 31648, 'lair_fix_position', '1'
    UNION ALL SELECT 226263, 31648, 'lair_invisible', '1'
    UNION ALL SELECT 226264, 31648, 'lair_wave_size', '2'
    UNION ALL SELECT 226265, 31648, 'lair_passive_waves', '3'
    UNION ALL SELECT 226266, 31648, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 226267, 31648, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 226268, 31648, 'lair_sight', '16'
    UNION ALL SELECT 226269, 31648, 'creature_xp', '0'
    UNION ALL SELECT 226270, 31648, 'creature_health', '1000'
    UNION ALL SELECT 226271, 31648, 'creature_strength', '1000'
    UNION ALL SELECT 226272, 31648, 'creature_constitution', '1000'
    UNION ALL SELECT 226273, 31649, 'lair_cell', '3566205'
    UNION ALL SELECT 226274, 31649, 'lair_slot_positions', '50.5,-12.0,56.3'
    UNION ALL SELECT 226275, 31649, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 226276, 31649, 'lair_fix_position', '1'
    UNION ALL SELECT 226277, 31649, 'lair_invisible', '1'
    UNION ALL SELECT 226278, 31649, 'lair_wave_size', '1'
    UNION ALL SELECT 226279, 31649, 'lair_passive_waves', '3'
    UNION ALL SELECT 226280, 31649, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 226281, 31649, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 226282, 31649, 'lair_sight', '16'
    UNION ALL SELECT 226283, 31649, 'creature_xp', '0'
    UNION ALL SELECT 226284, 31649, 'creature_health', '1000'
    UNION ALL SELECT 226285, 31649, 'creature_strength', '1000'
    UNION ALL SELECT 226286, 31649, 'creature_constitution', '1000'
    UNION ALL SELECT 226287, 31650, 'lair_cell', '3566206'
    UNION ALL SELECT 226288, 31650, 'lair_slot_positions', '-2.5,-12.0,59.0;-4.5,-12.0,59.0'
    UNION ALL SELECT 226289, 31650, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 226290, 31650, 'lair_fix_position', '1'
    UNION ALL SELECT 226291, 31650, 'lair_invisible', '1'
    UNION ALL SELECT 226292, 31650, 'lair_wave_size', '2'
    UNION ALL SELECT 226293, 31650, 'lair_passive_waves', '3'
    UNION ALL SELECT 226294, 31650, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 226295, 31650, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 226296, 31650, 'lair_sight', '16'
    UNION ALL SELECT 226297, 31650, 'creature_xp', '0'
    UNION ALL SELECT 226298, 31650, 'creature_health', '1000'
    UNION ALL SELECT 226299, 31650, 'creature_strength', '1000'
    UNION ALL SELECT 226300, 31650, 'creature_constitution', '1000'
    UNION ALL SELECT 226301, 31651, 'lair_cell', '3566210'
    UNION ALL SELECT 226302, 31651, 'lair_slot_positions', '12.5,-12.0,99.1;12.5,-12.0,101.1'
    UNION ALL SELECT 226303, 31651, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 226304, 31651, 'lair_fix_position', '1'
    UNION ALL SELECT 226305, 31651, 'lair_invisible', '1'
    UNION ALL SELECT 226306, 31651, 'lair_wave_size', '2'
    UNION ALL SELECT 226307, 31651, 'lair_passive_waves', '3'
    UNION ALL SELECT 226308, 31651, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 226309, 31651, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 226310, 31651, 'lair_sight', '16'
    UNION ALL SELECT 226311, 31651, 'creature_xp', '0'
    UNION ALL SELECT 226312, 31651, 'creature_health', '1000'
    UNION ALL SELECT 226313, 31651, 'creature_strength', '1000'
    UNION ALL SELECT 226314, 31651, 'creature_constitution', '1000'
    UNION ALL SELECT 226315, 31652, 'lair_cell', '3566211'
    UNION ALL SELECT 226316, 31652, 'lair_slot_positions', '-1.4,-12.0,115.0;-2.4,-12.0,117.0'
    UNION ALL SELECT 226317, 31652, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 226318, 31652, 'lair_fix_position', '1'
    UNION ALL SELECT 226319, 31652, 'lair_invisible', '1'
    UNION ALL SELECT 226320, 31652, 'lair_wave_size', '2'
    UNION ALL SELECT 226321, 31652, 'lair_passive_waves', '3'
    UNION ALL SELECT 226322, 31652, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 226323, 31652, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 226324, 31652, 'lair_sight', '16'
    UNION ALL SELECT 226325, 31652, 'creature_xp', '0'
    UNION ALL SELECT 226326, 31652, 'creature_health', '1000'
    UNION ALL SELECT 226327, 31652, 'creature_strength', '1000'
    UNION ALL SELECT 226328, 31652, 'creature_constitution', '1000'
    UNION ALL SELECT 226329, 31653, 'lair_cell', '3566212'
    UNION ALL SELECT 226330, 31653, 'lair_slot_positions', '-11.4,-12.0,101.1;-11.4,-12.0,99.1'
    UNION ALL SELECT 226331, 31653, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 226332, 31653, 'lair_fix_position', '1'
    UNION ALL SELECT 226333, 31653, 'lair_invisible', '1'
    UNION ALL SELECT 226334, 31653, 'lair_wave_size', '2'
    UNION ALL SELECT 226335, 31653, 'lair_passive_waves', '3'
    UNION ALL SELECT 226336, 31653, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 226337, 31653, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 226338, 31653, 'lair_sight', '16'
    UNION ALL SELECT 226339, 31653, 'creature_xp', '0'
    UNION ALL SELECT 226340, 31653, 'creature_health', '1000'
    UNION ALL SELECT 226341, 31653, 'creature_strength', '1000'
    UNION ALL SELECT 226342, 31653, 'creature_constitution', '1000'
    UNION ALL SELECT 226343, 31654, 'lair_cell', '3566215'
    UNION ALL SELECT 226344, 31654, 'lair_slot_positions', '52.5,-20.0,110.4;52.5,-20.0,112.4'
    UNION ALL SELECT 226345, 31654, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 226346, 31654, 'lair_fix_position', '1'
    UNION ALL SELECT 226347, 31654, 'lair_invisible', '1'
    UNION ALL SELECT 226348, 31654, 'lair_wave_size', '2'
    UNION ALL SELECT 226349, 31654, 'lair_passive_waves', '3'
    UNION ALL SELECT 226350, 31654, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 226351, 31654, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 226352, 31654, 'lair_sight', '16'
    UNION ALL SELECT 226353, 31654, 'creature_xp', '0'
    UNION ALL SELECT 226354, 31654, 'creature_health', '1000'
    UNION ALL SELECT 226355, 31654, 'creature_strength', '1000'
    UNION ALL SELECT 226356, 31654, 'creature_constitution', '1000'
    UNION ALL SELECT 226357, 31655, 'lair_cell', '3566235'
    UNION ALL SELECT 226358, 31655, 'lair_slot_positions', '49.8,-20.0,147.0;49.8,-20.0,145.0'
    UNION ALL SELECT 226359, 31655, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 226360, 31655, 'lair_fix_position', '1'
    UNION ALL SELECT 226361, 31655, 'lair_invisible', '1'
    UNION ALL SELECT 226362, 31655, 'lair_wave_size', '2'
    UNION ALL SELECT 226363, 31655, 'lair_passive_waves', '3'
    UNION ALL SELECT 226364, 31655, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 226365, 31655, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 226366, 31655, 'lair_sight', '16'
    UNION ALL SELECT 226367, 31655, 'creature_xp', '0'
    UNION ALL SELECT 226368, 31655, 'creature_health', '1000'
    UNION ALL SELECT 226369, 31655, 'creature_strength', '1000'
    UNION ALL SELECT 226370, 31655, 'creature_constitution', '1000'
    UNION ALL SELECT 226371, 31656, 'lair_cell', '3566237'
    UNION ALL SELECT 226372, 31656, 'lair_slot_positions', '83.5,-20.0,130.2;83.5,-20.0,132.2'
    UNION ALL SELECT 226373, 31656, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 226374, 31656, 'lair_fix_position', '1'
    UNION ALL SELECT 226375, 31656, 'lair_invisible', '1'
    UNION ALL SELECT 226376, 31656, 'lair_wave_size', '2'
    UNION ALL SELECT 226377, 31656, 'lair_passive_waves', '3'
    UNION ALL SELECT 226378, 31656, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 226379, 31656, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 226380, 31656, 'lair_sight', '16'
    UNION ALL SELECT 226381, 31656, 'creature_xp', '0'
    UNION ALL SELECT 226382, 31656, 'creature_health', '1000'
    UNION ALL SELECT 226383, 31656, 'creature_strength', '1000'
    UNION ALL SELECT 226384, 31656, 'creature_constitution', '1000'
    UNION ALL SELECT 226385, 31657, 'lair_cell', '3566238'
    UNION ALL SELECT 226386, 31657, 'lair_slot_positions', '104.5,-20.0,146.0;105.5,-20.0,148.0'
    UNION ALL SELECT 226387, 31657, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 226388, 31657, 'lair_fix_position', '1'
    UNION ALL SELECT 226389, 31657, 'lair_invisible', '1'
    UNION ALL SELECT 226390, 31657, 'lair_wave_size', '2'
    UNION ALL SELECT 226391, 31657, 'lair_passive_waves', '3'
    UNION ALL SELECT 226392, 31657, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 226393, 31657, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 226394, 31657, 'lair_sight', '16'
    UNION ALL SELECT 226395, 31657, 'creature_xp', '0'
    UNION ALL SELECT 226396, 31657, 'creature_health', '1000'
    UNION ALL SELECT 226397, 31657, 'creature_strength', '1000'
    UNION ALL SELECT 226398, 31657, 'creature_constitution', '1000'
    UNION ALL SELECT 226399, 31658, 'lair_cell', '3566239'
    UNION ALL SELECT 226400, 31658, 'lair_slot_positions', '100.5,-20.0,131.0;99.5,-20.0,133.0'
    UNION ALL SELECT 226401, 31658, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 226402, 31658, 'lair_fix_position', '1'
    UNION ALL SELECT 226403, 31658, 'lair_invisible', '1'
    UNION ALL SELECT 226404, 31658, 'lair_wave_size', '2'
    UNION ALL SELECT 226405, 31658, 'lair_passive_waves', '3'
    UNION ALL SELECT 226406, 31658, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 226407, 31658, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 226408, 31658, 'lair_sight', '16'
    UNION ALL SELECT 226409, 31658, 'creature_xp', '0'
    UNION ALL SELECT 226410, 31658, 'creature_health', '1000'
    UNION ALL SELECT 226411, 31658, 'creature_strength', '1000'
    UNION ALL SELECT 226412, 31658, 'creature_constitution', '1000'
    UNION ALL SELECT 226413, 31659, 'lair_cell', '3566240'
    UNION ALL SELECT 226414, 31659, 'lair_slot_positions', '103.5,-20.0,109.0;101.5,-20.0,108.0'
    UNION ALL SELECT 226415, 31659, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 226416, 31659, 'lair_fix_position', '1'
    UNION ALL SELECT 226417, 31659, 'lair_invisible', '1'
    UNION ALL SELECT 226418, 31659, 'lair_wave_size', '2'
    UNION ALL SELECT 226419, 31659, 'lair_passive_waves', '3'
    UNION ALL SELECT 226420, 31659, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 226421, 31659, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 226422, 31659, 'lair_sight', '16'
    UNION ALL SELECT 226423, 31659, 'creature_xp', '0'
    UNION ALL SELECT 226424, 31659, 'creature_health', '1000'
    UNION ALL SELECT 226425, 31659, 'creature_strength', '1000'
    UNION ALL SELECT 226426, 31659, 'creature_constitution', '1000'
    UNION ALL SELECT 226427, 31660, 'lair_cell', '3566241'
    UNION ALL SELECT 226428, 31660, 'lair_slot_positions', '65.5,-20.0,115.0;67.5,-20.0,115.0'
    UNION ALL SELECT 226429, 31660, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 226430, 31660, 'lair_fix_position', '1'
    UNION ALL SELECT 226431, 31660, 'lair_invisible', '1'
    UNION ALL SELECT 226432, 31660, 'lair_wave_size', '2'
    UNION ALL SELECT 226433, 31660, 'lair_passive_waves', '3'
    UNION ALL SELECT 226434, 31660, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 226435, 31660, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 226436, 31660, 'lair_sight', '16'
    UNION ALL SELECT 226437, 31660, 'creature_xp', '0'
    UNION ALL SELECT 226438, 31660, 'creature_health', '1000'
    UNION ALL SELECT 226439, 31660, 'creature_strength', '1000'
    UNION ALL SELECT 226440, 31660, 'creature_constitution', '1000'
    UNION ALL SELECT 226441, 31661, 'lair_cell', '3566242'
    UNION ALL SELECT 226442, 31661, 'lair_slot_positions', '69.5,-20.0,134.0;69.5,-20.0,136.0'
    UNION ALL SELECT 226443, 31661, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 226444, 31661, 'lair_fix_position', '1'
    UNION ALL SELECT 226445, 31661, 'lair_invisible', '1'
    UNION ALL SELECT 226446, 31661, 'lair_wave_size', '2'
    UNION ALL SELECT 226447, 31661, 'lair_passive_waves', '3'
    UNION ALL SELECT 226448, 31661, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 226449, 31661, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 226450, 31661, 'lair_sight', '16'
    UNION ALL SELECT 226451, 31661, 'creature_xp', '0'
    UNION ALL SELECT 226452, 31661, 'creature_health', '1000'
    UNION ALL SELECT 226453, 31661, 'creature_strength', '1000'
    UNION ALL SELECT 226454, 31661, 'creature_constitution', '1000'
    UNION ALL SELECT 226455, 31662, 'lair_cell', '3566243'
    UNION ALL SELECT 226456, 31662, 'lair_slot_positions', '39.5,-20.0,59.1;39.5,-20.0,57.1'
    UNION ALL SELECT 226457, 31662, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 226458, 31662, 'lair_fix_position', '1'
    UNION ALL SELECT 226459, 31662, 'lair_invisible', '1'
    UNION ALL SELECT 226460, 31662, 'lair_wave_size', '2'
    UNION ALL SELECT 226461, 31662, 'lair_passive_waves', '3'
    UNION ALL SELECT 226462, 31662, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 226463, 31662, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 226464, 31662, 'lair_sight', '16'
    UNION ALL SELECT 226465, 31662, 'creature_xp', '0'
    UNION ALL SELECT 226466, 31662, 'creature_health', '1000'
    UNION ALL SELECT 226467, 31662, 'creature_strength', '1000'
    UNION ALL SELECT 226468, 31662, 'creature_constitution', '1000'
    UNION ALL SELECT 226469, 31663, 'lair_cell', '3566243'
    UNION ALL SELECT 226470, 31663, 'lair_slot_positions', '-2.5,-20.0,58.1;-2.5,-20.0,60.1'
    UNION ALL SELECT 226471, 31663, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 226472, 31663, 'lair_fix_position', '1'
    UNION ALL SELECT 226473, 31663, 'lair_invisible', '1'
    UNION ALL SELECT 226474, 31663, 'lair_wave_size', '2'
    UNION ALL SELECT 226475, 31663, 'lair_passive_waves', '3'
    UNION ALL SELECT 226476, 31663, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 226477, 31663, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 226478, 31663, 'lair_sight', '16'
    UNION ALL SELECT 226479, 31663, 'creature_xp', '0'
    UNION ALL SELECT 226480, 31663, 'creature_health', '1000'
    UNION ALL SELECT 226481, 31663, 'creature_strength', '1000'
    UNION ALL SELECT 226482, 31663, 'creature_constitution', '1000'
    UNION ALL SELECT 226483, 31664, 'lair_cell', '3566243'
    UNION ALL SELECT 226484, 31664, 'lair_slot_positions', '19.5,-20.0,80.1;21.5,-20.0,80.1'
    UNION ALL SELECT 226485, 31664, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 226486, 31664, 'lair_fix_position', '1'
    UNION ALL SELECT 226487, 31664, 'lair_invisible', '1'
    UNION ALL SELECT 226488, 31664, 'lair_wave_size', '2'
    UNION ALL SELECT 226489, 31664, 'lair_passive_waves', '3'
    UNION ALL SELECT 226490, 31664, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 226491, 31664, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 226492, 31664, 'lair_sight', '16'
    UNION ALL SELECT 226493, 31664, 'creature_xp', '0'
    UNION ALL SELECT 226494, 31664, 'creature_health', '1000'
    UNION ALL SELECT 226495, 31664, 'creature_strength', '1000'
    UNION ALL SELECT 226496, 31664, 'creature_constitution', '1000'
    UNION ALL SELECT 226497, 31665, 'lair_cell', '3566245'
    UNION ALL SELECT 226498, 31665, 'lair_slot_positions', '-6.5,-20.0,127.0;-6.5,-20.0,125.0'
    UNION ALL SELECT 226499, 31665, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 226500, 31665, 'lair_fix_position', '1'
    UNION ALL SELECT 226501, 31665, 'lair_invisible', '1'
    UNION ALL SELECT 226502, 31665, 'lair_wave_size', '2'
    UNION ALL SELECT 226503, 31665, 'lair_passive_waves', '3'
    UNION ALL SELECT 226504, 31665, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 226505, 31665, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 226506, 31665, 'lair_sight', '16'
    UNION ALL SELECT 226507, 31665, 'creature_xp', '0'
    UNION ALL SELECT 226508, 31665, 'creature_health', '1000'
    UNION ALL SELECT 226509, 31665, 'creature_strength', '1000'
    UNION ALL SELECT 226510, 31665, 'creature_constitution', '1000'
    UNION ALL SELECT 226511, 31666, 'lair_cell', '3566245'
    UNION ALL SELECT 226512, 31666, 'lair_slot_positions', '24.5,-20.0,108.0;22.5,-20.0,108.0'
    UNION ALL SELECT 226513, 31666, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 226514, 31666, 'lair_fix_position', '1'
    UNION ALL SELECT 226515, 31666, 'lair_invisible', '1'
    UNION ALL SELECT 226516, 31666, 'lair_wave_size', '2'
    UNION ALL SELECT 226517, 31666, 'lair_passive_waves', '3'
    UNION ALL SELECT 226518, 31666, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 226519, 31666, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 226520, 31666, 'lair_sight', '16'
    UNION ALL SELECT 226521, 31666, 'creature_xp', '0'
    UNION ALL SELECT 226522, 31666, 'creature_health', '1000'
    UNION ALL SELECT 226523, 31666, 'creature_strength', '1000'
    UNION ALL SELECT 226524, 31666, 'creature_constitution', '1000'
    UNION ALL SELECT 226525, 31667, 'lair_cell', '3566245'
    UNION ALL SELECT 226526, 31667, 'lair_slot_positions', '-16.5,-20.0,104.0;-18.5,-20.0,105.0'
    UNION ALL SELECT 226527, 31667, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 226528, 31667, 'lair_fix_position', '1'
    UNION ALL SELECT 226529, 31667, 'lair_invisible', '1'
    UNION ALL SELECT 226530, 31667, 'lair_wave_size', '2'
    UNION ALL SELECT 226531, 31667, 'lair_passive_waves', '3'
    UNION ALL SELECT 226532, 31667, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 226533, 31667, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 226534, 31667, 'lair_sight', '16'
    UNION ALL SELECT 226535, 31667, 'creature_xp', '0'
    UNION ALL SELECT 226536, 31667, 'creature_health', '1000'
    UNION ALL SELECT 226537, 31667, 'creature_strength', '1000'
    UNION ALL SELECT 226538, 31667, 'creature_constitution', '1000'
    UNION ALL SELECT 226539, 31668, 'lair_cell', '3566245'
    UNION ALL SELECT 226540, 31668, 'lair_slot_positions', '14.5,-20.0,127.0;14.5,-20.0,129.0'
    UNION ALL SELECT 226541, 31668, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 226542, 31668, 'lair_fix_position', '1'
    UNION ALL SELECT 226543, 31668, 'lair_invisible', '1'
    UNION ALL SELECT 226544, 31668, 'lair_wave_size', '2'
    UNION ALL SELECT 226545, 31668, 'lair_passive_waves', '3'
    UNION ALL SELECT 226546, 31668, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 226547, 31668, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 226548, 31668, 'lair_sight', '16'
    UNION ALL SELECT 226549, 31668, 'creature_xp', '0'
    UNION ALL SELECT 226550, 31668, 'creature_health', '1000'
    UNION ALL SELECT 226551, 31668, 'creature_strength', '1000'
    UNION ALL SELECT 226552, 31668, 'creature_constitution', '1000'
    UNION ALL SELECT 226553, 31669, 'lair_cell', '3566248'
    UNION ALL SELECT 226554, 31669, 'lair_slot_positions', '44.5,-20.0,36.0;46.5,-20.0,36.0'
    UNION ALL SELECT 226555, 31669, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 226556, 31669, 'lair_fix_position', '1'
    UNION ALL SELECT 226557, 31669, 'lair_invisible', '1'
    UNION ALL SELECT 226558, 31669, 'lair_wave_size', '2'
    UNION ALL SELECT 226559, 31669, 'lair_passive_waves', '3'
    UNION ALL SELECT 226560, 31669, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 226561, 31669, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 226562, 31669, 'lair_sight', '16'
    UNION ALL SELECT 226563, 31669, 'creature_xp', '0'
    UNION ALL SELECT 226564, 31669, 'creature_health', '1000'
    UNION ALL SELECT 226565, 31669, 'creature_strength', '1000'
    UNION ALL SELECT 226566, 31669, 'creature_constitution', '1000'
    UNION ALL SELECT 226567, 31670, 'lair_cell', '3566248'
    UNION ALL SELECT 226568, 31670, 'lair_slot_positions', '68.5,-20.0,14.0;70.5,-20.0,14.0'
    UNION ALL SELECT 226569, 31670, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 226570, 31670, 'lair_fix_position', '1'
    UNION ALL SELECT 226571, 31670, 'lair_invisible', '1'
    UNION ALL SELECT 226572, 31670, 'lair_wave_size', '2'
    UNION ALL SELECT 226573, 31670, 'lair_passive_waves', '3'
    UNION ALL SELECT 226574, 31670, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 226575, 31670, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 226576, 31670, 'lair_sight', '16'
    UNION ALL SELECT 226577, 31670, 'creature_xp', '0'
    UNION ALL SELECT 226578, 31670, 'creature_health', '1000'
    UNION ALL SELECT 226579, 31670, 'creature_strength', '1000'
    UNION ALL SELECT 226580, 31670, 'creature_constitution', '1000'
    UNION ALL SELECT 226581, 31671, 'lair_cell', '3566249'
    UNION ALL SELECT 226582, 31671, 'lair_slot_positions', '65.5,-20.0,62.0;63.5,-20.0,62.0'
    UNION ALL SELECT 226583, 31671, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 226584, 31671, 'lair_fix_position', '1'
    UNION ALL SELECT 226585, 31671, 'lair_invisible', '1'
    UNION ALL SELECT 226586, 31671, 'lair_wave_size', '2'
    UNION ALL SELECT 226587, 31671, 'lair_passive_waves', '3'
    UNION ALL SELECT 226588, 31671, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 226589, 31671, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 226590, 31671, 'lair_sight', '16'
    UNION ALL SELECT 226591, 31671, 'creature_xp', '0'
    UNION ALL SELECT 226592, 31671, 'creature_health', '1000'
    UNION ALL SELECT 226593, 31671, 'creature_strength', '1000'
    UNION ALL SELECT 226594, 31671, 'creature_constitution', '1000'
    UNION ALL SELECT 226595, 31672, 'lair_cell', '3566251'
    UNION ALL SELECT 226596, 31672, 'lair_slot_positions', '67.8,-50.0,40.0;69.8,-50.0,40.0'
    UNION ALL SELECT 226597, 31672, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 226598, 31672, 'lair_fix_position', '1'
    UNION ALL SELECT 226599, 31672, 'lair_invisible', '1'
    UNION ALL SELECT 226600, 31672, 'lair_wave_size', '2'
    UNION ALL SELECT 226601, 31672, 'lair_passive_waves', '3'
    UNION ALL SELECT 226602, 31672, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 226603, 31672, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 226604, 31672, 'lair_sight', '16'
    UNION ALL SELECT 226605, 31672, 'creature_xp', '0'
    UNION ALL SELECT 226606, 31672, 'creature_health', '1000'
    UNION ALL SELECT 226607, 31672, 'creature_strength', '1000'
    UNION ALL SELECT 226608, 31672, 'creature_constitution', '1000'
    UNION ALL SELECT 226609, 31673, 'lair_cell', '3566254'
    UNION ALL SELECT 226610, 31673, 'lair_slot_positions', '37.5,-50.0,-6.0;37.5,-50.0,-8.0;39.5,-50.0,-5.0'
    UNION ALL SELECT 226611, 31673, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 226612, 31673, 'lair_fix_position', '1'
    UNION ALL SELECT 226613, 31673, 'lair_invisible', '1'
    UNION ALL SELECT 226614, 31673, 'lair_wave_size', '3'
    UNION ALL SELECT 226615, 31673, 'lair_passive_waves', '3'
    UNION ALL SELECT 226616, 31673, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 226617, 31673, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 226618, 31673, 'lair_sight', '16'
    UNION ALL SELECT 226619, 31673, 'creature_xp', '0'
    UNION ALL SELECT 226620, 31673, 'creature_health', '1000'
    UNION ALL SELECT 226621, 31673, 'creature_strength', '1000'
    UNION ALL SELECT 226622, 31673, 'creature_constitution', '1000'
    UNION ALL SELECT 226623, 31674, 'lair_cell', '3566255'
    UNION ALL SELECT 226624, 31674, 'lair_slot_positions', '38.8,-50.0,30.0;36.8,-50.0,30.0'
    UNION ALL SELECT 226625, 31674, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 226626, 31674, 'lair_fix_position', '1'
    UNION ALL SELECT 226627, 31674, 'lair_invisible', '1'
    UNION ALL SELECT 226628, 31674, 'lair_wave_size', '2'
    UNION ALL SELECT 226629, 31674, 'lair_passive_waves', '3'
    UNION ALL SELECT 226630, 31674, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 226631, 31674, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 226632, 31674, 'lair_sight', '16'
    UNION ALL SELECT 226633, 31674, 'creature_xp', '0'
    UNION ALL SELECT 226634, 31674, 'creature_health', '1000'
    UNION ALL SELECT 226635, 31674, 'creature_strength', '1000'
    UNION ALL SELECT 226636, 31674, 'creature_constitution', '1000'
    UNION ALL SELECT 226637, 31675, 'lair_cell', '3566257'
    UNION ALL SELECT 226638, 31675, 'lair_slot_positions', '6.5,-50.0,53.0;8.5,-50.0,53.0'
    UNION ALL SELECT 226639, 31675, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 226640, 31675, 'lair_fix_position', '1'
    UNION ALL SELECT 226641, 31675, 'lair_invisible', '1'
    UNION ALL SELECT 226642, 31675, 'lair_wave_size', '2'
    UNION ALL SELECT 226643, 31675, 'lair_passive_waves', '3'
    UNION ALL SELECT 226644, 31675, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 226645, 31675, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 226646, 31675, 'lair_sight', '16'
    UNION ALL SELECT 226647, 31675, 'creature_xp', '0'
    UNION ALL SELECT 226648, 31675, 'creature_health', '1000'
    UNION ALL SELECT 226649, 31675, 'creature_strength', '1000'
    UNION ALL SELECT 226650, 31675, 'creature_constitution', '1000'
    UNION ALL SELECT 226651, 31676, 'lair_cell', '3566257'
    UNION ALL SELECT 226652, 31676, 'lair_slot_positions', '22.5,-50.0,94.0;22.5,-50.0,92.0'
    UNION ALL SELECT 226653, 31676, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 226654, 31676, 'lair_fix_position', '1'
    UNION ALL SELECT 226655, 31676, 'lair_invisible', '1'
    UNION ALL SELECT 226656, 31676, 'lair_wave_size', '2'
    UNION ALL SELECT 226657, 31676, 'lair_passive_waves', '3'
    UNION ALL SELECT 226658, 31676, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 226659, 31676, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 226660, 31676, 'lair_sight', '16'
    UNION ALL SELECT 226661, 31676, 'creature_xp', '0'
    UNION ALL SELECT 226662, 31676, 'creature_health', '1000'
    UNION ALL SELECT 226663, 31676, 'creature_strength', '1000'
    UNION ALL SELECT 226664, 31676, 'creature_constitution', '1000'
    UNION ALL SELECT 226665, 31677, 'lair_cell', '3566257'
    UNION ALL SELECT 226666, 31677, 'lair_slot_positions', '30.5,-50.0,67.0;30.5,-50.0,65.0;28.5,-50.0,67.0'
    UNION ALL SELECT 226667, 31677, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 226668, 31677, 'lair_fix_position', '1'
    UNION ALL SELECT 226669, 31677, 'lair_invisible', '1'
    UNION ALL SELECT 226670, 31677, 'lair_wave_size', '3'
    UNION ALL SELECT 226671, 31677, 'lair_passive_waves', '3'
    UNION ALL SELECT 226672, 31677, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 226673, 31677, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 226674, 31677, 'lair_sight', '16'
    UNION ALL SELECT 226675, 31677, 'creature_xp', '0'
    UNION ALL SELECT 226676, 31677, 'creature_health', '1000'
    UNION ALL SELECT 226677, 31677, 'creature_strength', '1000'
    UNION ALL SELECT 226678, 31677, 'creature_constitution', '1000'
    UNION ALL SELECT 226679, 31678, 'lair_cell', '3566257'
    UNION ALL SELECT 226680, 31678, 'lair_slot_positions', '3.5,-50.0,73.0;3.5,-50.0,75.0'
    UNION ALL SELECT 226681, 31678, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 226682, 31678, 'lair_fix_position', '1'
    UNION ALL SELECT 226683, 31678, 'lair_invisible', '1'
    UNION ALL SELECT 226684, 31678, 'lair_wave_size', '2'
    UNION ALL SELECT 226685, 31678, 'lair_passive_waves', '3'
    UNION ALL SELECT 226686, 31678, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 226687, 31678, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 226688, 31678, 'lair_sight', '16'
    UNION ALL SELECT 226689, 31678, 'creature_xp', '0'
    UNION ALL SELECT 226690, 31678, 'creature_health', '1000'
    UNION ALL SELECT 226691, 31678, 'creature_strength', '1000'
    UNION ALL SELECT 226692, 31678, 'creature_constitution', '1000'
    UNION ALL SELECT 226693, 31679, 'lair_cell', '3566259'
    UNION ALL SELECT 226694, 31679, 'lair_slot_positions', '-59.1,-50.0,72.0;-57.1,-50.0,72.0'
    UNION ALL SELECT 226695, 31679, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 226696, 31679, 'lair_fix_position', '1'
    UNION ALL SELECT 226697, 31679, 'lair_invisible', '1'
    UNION ALL SELECT 226698, 31679, 'lair_wave_size', '2'
    UNION ALL SELECT 226699, 31679, 'lair_passive_waves', '3'
    UNION ALL SELECT 226700, 31679, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 226701, 31679, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 226702, 31679, 'lair_sight', '16'
    UNION ALL SELECT 226703, 31679, 'creature_xp', '0'
    UNION ALL SELECT 226704, 31679, 'creature_health', '1000'
    UNION ALL SELECT 226705, 31679, 'creature_strength', '1000'
    UNION ALL SELECT 226706, 31679, 'creature_constitution', '1000'
    UNION ALL SELECT 226707, 31680, 'lair_cell', '3566259'
    UNION ALL SELECT 226708, 31680, 'lair_slot_positions', '-135.1,-50.0,21.0;-133.1,-50.0,21.0;-137.1,-50.0,22.0'
    UNION ALL SELECT 226709, 31680, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 226710, 31680, 'lair_fix_position', '1'
    UNION ALL SELECT 226711, 31680, 'lair_invisible', '1'
    UNION ALL SELECT 226712, 31680, 'lair_wave_size', '3'
    UNION ALL SELECT 226713, 31680, 'lair_passive_waves', '3'
    UNION ALL SELECT 226714, 31680, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 226715, 31680, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 226716, 31680, 'lair_sight', '16'
    UNION ALL SELECT 226717, 31680, 'creature_xp', '0'
    UNION ALL SELECT 226718, 31680, 'creature_health', '1000'
    UNION ALL SELECT 226719, 31680, 'creature_strength', '1000'
    UNION ALL SELECT 226720, 31680, 'creature_constitution', '1000'
    UNION ALL SELECT 226721, 31681, 'lair_cell', '3566259'
    UNION ALL SELECT 226722, 31681, 'lair_slot_positions', '-129.1,-50.0,87.0;-127.1,-50.0,87.0'
    UNION ALL SELECT 226723, 31681, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 226724, 31681, 'lair_fix_position', '1'
    UNION ALL SELECT 226725, 31681, 'lair_invisible', '1'
    UNION ALL SELECT 226726, 31681, 'lair_wave_size', '2'
    UNION ALL SELECT 226727, 31681, 'lair_passive_waves', '3'
    UNION ALL SELECT 226728, 31681, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 226729, 31681, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 226730, 31681, 'lair_sight', '16'
    UNION ALL SELECT 226731, 31681, 'creature_xp', '0'
    UNION ALL SELECT 226732, 31681, 'creature_health', '1000'
    UNION ALL SELECT 226733, 31681, 'creature_strength', '1000'
    UNION ALL SELECT 226734, 31681, 'creature_constitution', '1000'
    UNION ALL SELECT 226735, 31682, 'lair_cell', '3566259'
    UNION ALL SELECT 226736, 31682, 'lair_slot_positions', '-22.1,-50.0,18.0;-24.1,-50.0,18.0'
    UNION ALL SELECT 226737, 31682, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 226738, 31682, 'lair_fix_position', '1'
    UNION ALL SELECT 226739, 31682, 'lair_invisible', '1'
    UNION ALL SELECT 226740, 31682, 'lair_wave_size', '2'
    UNION ALL SELECT 226741, 31682, 'lair_passive_waves', '3'
    UNION ALL SELECT 226742, 31682, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 226743, 31682, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 226744, 31682, 'lair_sight', '16'
    UNION ALL SELECT 226745, 31682, 'creature_xp', '0'
    UNION ALL SELECT 226746, 31682, 'creature_health', '1000'
    UNION ALL SELECT 226747, 31682, 'creature_strength', '1000'
    UNION ALL SELECT 226748, 31682, 'creature_constitution', '1000'
    UNION ALL SELECT 226749, 31683, 'lair_cell', '3566262'
    UNION ALL SELECT 226750, 31683, 'lair_slot_positions', '-30.0,-50.0,-5.0;-29.0,-50.0,-3.0;-28.0,-50.0,-5.0'
    UNION ALL SELECT 226751, 31683, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 226752, 31683, 'lair_fix_position', '1'
    UNION ALL SELECT 226753, 31683, 'lair_invisible', '1'
    UNION ALL SELECT 226754, 31683, 'lair_wave_size', '3'
    UNION ALL SELECT 226755, 31683, 'lair_passive_waves', '3'
    UNION ALL SELECT 226756, 31683, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 226757, 31683, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 226758, 31683, 'lair_sight', '16'
    UNION ALL SELECT 226759, 31683, 'creature_xp', '0'
    UNION ALL SELECT 226760, 31683, 'creature_health', '1000'
    UNION ALL SELECT 226761, 31683, 'creature_strength', '1000'
    UNION ALL SELECT 226762, 31683, 'creature_constitution', '1000'
    UNION ALL SELECT 226763, 31684, 'lair_cell', '3566263'
    UNION ALL SELECT 226764, 31684, 'lair_slot_positions', '-57.1,-50.0,121.5;-59.1,-50.0,120.5;-56.1,-50.0,119.5;-55.1,-50.0,121.5'
    UNION ALL SELECT 226765, 31684, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 226766, 31684, 'lair_fix_position', '1'
    UNION ALL SELECT 226767, 31684, 'lair_invisible', '1'
    UNION ALL SELECT 226768, 31684, 'lair_wave_size', '4'
    UNION ALL SELECT 226769, 31684, 'lair_passive_waves', '3'
    UNION ALL SELECT 226770, 31684, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 226771, 31684, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 226772, 31684, 'lair_sight', '16'
    UNION ALL SELECT 226773, 31684, 'creature_xp', '0'
    UNION ALL SELECT 226774, 31684, 'creature_health', '1000'
    UNION ALL SELECT 226775, 31684, 'creature_strength', '1000'
    UNION ALL SELECT 226776, 31684, 'creature_constitution', '1000'
  ) v INNER JOIN attributes a ON (a.name = v.name);

SET FOREIGN_KEY_CHECKS = @park_checks;

-- talus: aakuan_cave, aqualish_cave, chunker_bunker, binayre_bunker, kahmurra_lab, fynock_cave, decay_mite_cave, detainment_center, rebel_depot
-- who stands where: reconstructed
-- the old keys of these tables point to tables that nothing fills any more (docs/SPAWNS.md)
SET @park_checks = @@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS = 0;

INSERT IGNORE INTO creature_groups (id, creature_group_id, creature_id) VALUES
  (31685, 31685, 7801),
  (31686, 31686, 11601),
  (31687, 31686, 7801),
  (31688, 31687, 11602),
  (31689, 31687, 11603),
  (31690, 31688, 11601),
  (31691, 31688, 11602),
  (31692, 31689, 11604),
  (31693, 31689, 11605),
  (31694, 31690, 11606),
  (31695, 31690, 11604),
  (31696, 31691, 11606),
  (31697, 31692, 11605),
  (31698, 31693, 11607),
  (31699, 31694, 7817),
  (31700, 31694, 7816),
  (31701, 31695, 7818),
  (31702, 31695, 11620),
  (31703, 31696, 11621),
  (31704, 31696, 7818),
  (31705, 31697, 11622),
  (31706, 31697, 11621),
  (31707, 31698, 11623),
  (31708, 31698, 11624),
  (31709, 31699, 11625),
  (31710, 31699, 11622),
  (31711, 31700, 11626),
  (31712, 31700, 11624),
  (31713, 31700, 11621),
  (31714, 31701, 11628),
  (31715, 31702, 11627),
  (31716, 31703, 11626),
  (31717, 31704, 11625),
  (31718, 31705, 7811),
  (31719, 31705, 7812),
  (31720, 31706, 7813),
  (31721, 31707, 7810),
  (31722, 31707, 7809),
  (31723, 31708, 7812),
  (31724, 31708, 7813),
  (31725, 31708, 7811),
  (31726, 31709, 7805),
  (31727, 31710, 7807),
  (31728, 31711, 7806),
  (31729, 31712, 7808),
  (31730, 31712, 7804),
  (31731, 31713, 7807),
  (31732, 31713, 7809),
  (31733, 31714, 7802),
  (31734, 31715, 7803),
  (31735, 31716, 11608),
  (31736, 31716, 7803),
  (31737, 31717, 11608),
  (31738, 31718, 11609),
  (31739, 31718, 11610),
  (31740, 31719, 11611),
  (31741, 31719, 11609),
  (31742, 31720, 11612),
  (31743, 31721, 11611),
  (31744, 31722, 11610),
  (31745, 31723, 11609),
  (31746, 31724, 25738),
  (31747, 31725, 25738),
  (31748, 31726, 5823),
  (31749, 31726, 25738),
  (31750, 31727, 25735),
  (31751, 31727, 25738),
  (31752, 31728, 25735),
  (31753, 31729, 25736),
  (31754, 31730, 25737),
  (31755, 31731, 5810),
  (31756, 31732, 25721),
  (31757, 31733, 25721),
  (31758, 31734, 25721),
  (31759, 31734, 5810),
  (31760, 31735, 5812),
  (31761, 31736, 3809),
  (31762, 31737, 25715),
  (31763, 31737, 25716),
  (31764, 31738, 25716),
  (31765, 31738, 3809),
  (31766, 31739, 25717),
  (31767, 31739, 25715),
  (31768, 31740, 25717),
  (31769, 31741, 25718),
  (31770, 31741, 25717),
  (31771, 31742, 25718),
  (31772, 31742, 25716),
  (31773, 31742, 25715),
  (31774, 31743, 25720),
  (31775, 31744, 25719),
  (31776, 31745, 19542),
  (31777, 31746, 19542),
  (31778, 31747, 25753),
  (31779, 31747, 19542),
  (31780, 31748, 25754),
  (31781, 31748, 19542),
  (31782, 31749, 19543),
  (31783, 31749, 19542),
  (31784, 31750, 14001),
  (31785, 31751, 19543),
  (31786, 31751, 14001),
  (31787, 31752, 14013),
  (31788, 31752, 14001),
  (31789, 31753, 20628),
  (31790, 31754, 14013),
  (31791, 31755, 19525),
  (31792, 31756, 19577),
  (31793, 31757, 19577),
  (31794, 31758, 19577),
  (31795, 31758, 20907),
  (31796, 31759, 19577),
  (31797, 31759, 19572),
  (31798, 31760, 19573),
  (31799, 31761, 22404),
  (31800, 31761, 19577),
  (31801, 31762, 19574),
  (31802, 31763, 22404),
  (31803, 31764, 22423),
  (31804, 31765, 19592);

INSERT IGNORE INTO lair_templates (id, lair_object_string, stf_name, stf_file, stf_detail_name, stf_detail_file) VALUES
  (31685, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31686, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31687, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31688, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31689, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31690, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31691, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31692, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31693, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31694, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31695, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31696, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31697, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31698, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31699, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31700, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31701, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31702, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31703, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31704, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31705, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31706, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31707, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31708, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31709, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31710, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31711, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31712, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31713, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31714, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31715, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31716, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31717, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31718, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31719, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31720, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31721, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31722, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31723, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31724, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31725, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31726, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31727, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31728, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31729, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31730, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31731, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31732, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31733, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31734, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31735, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31736, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31737, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31738, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31739, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31740, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31741, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31742, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31743, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31744, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31745, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31746, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31747, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31748, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31749, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31750, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31751, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31752, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31753, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31754, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31755, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31756, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31757, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31758, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31759, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31760, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31761, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31762, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31763, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31764, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31765, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31766, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31767, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31768, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31769, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31770, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31771, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31772, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31773, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31774, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31775, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31776, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31777, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31778, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31779, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31780, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31781, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31782, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31783, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31784, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31785, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31786, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31787, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31788, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31789, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31790, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31791, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31792, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31793, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31794, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31795, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31796, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31797, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31798, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31799, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31800, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31801, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31802, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31803, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31804, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31805, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31806, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31807, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31808, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31809, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31810, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31811, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31812, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31813, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31814, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31815, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31816, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31817, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31818, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31819, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31820, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31821, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31822, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31823, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31824, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31825, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31826, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31827, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31828, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31829, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31830, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31831, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31832, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31833, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31834, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31835, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31836, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31837, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31838, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31839, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31840, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31841, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31842, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31843, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31844, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31845, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31846, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31847, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31848, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31849, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31850, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31851, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31852, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31853, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31854, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31855, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31856, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31857, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31858, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31859, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31860, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31861, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31862, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31863, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31864, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31865, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31866, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', '');

INSERT IGNORE INTO lairs (id, creature_spawn_region, family, faction, lair_template, creature_group, count, spawn_x, spawn_y, spawn_z, spawn_dir_Y, spawn_dir_W) VALUES
  (31685, 809, 9, 1, 31685, 31685, 1, 45.2, -47.7, -69.5, 1, 0),
  (31686, 809, 9, 1, 31686, 31686, 1, 57.2, -50.4, -6.5, 1, 0),
  (31687, 809, 9, 1, 31687, 31687, 1, 81.4, -63.4, -18.7, 1, 0),
  (31688, 809, 9, 1, 31688, 31688, 1, 87.4, -72.1, -48.7, 1, 0),
  (31689, 809, 9, 1, 31689, 31687, 1, 94.4, -75.7, -64.4, 1, 0),
  (31690, 809, 9, 1, 31690, 31688, 1, 61.4, -76.7, -87.4, 1, 0),
  (31691, 809, 9, 1, 31691, 31687, 1, 70.9, -77.3, -95.2, 1, 0),
  (31692, 809, 9, 1, 31692, 31689, 1, 60.8, -66.6, -132.9, 1, 0),
  (31693, 809, 9, 1, 31693, 31690, 1, 73.3, -66.5, -139.0, 1, 0),
  (31694, 809, 9, 1, 31694, 31689, 1, 112.1, -66.8, -95.3, 1, 0),
  (31695, 809, 9, 1, 31695, 31690, 1, 154.1, -65.7, -128.3, 1, 0),
  (31696, 809, 9, 1, 31696, 31691, 1, 167.2, -66.6, -99.1, 1, 0),
  (31697, 809, 9, 1, 31697, 31692, 1, 178.2, -66.0, -95.1, 1, 0),
  (31698, 809, 9, 1, 31698, 31693, 1, 160.2, -66.9, -97.1, 1, 0),
  (31699, 809, 9, 1, 31699, 31688, 1, 52.1, -51.2, -83.4, 1, 0),
  (31700, 809, 9, 1, 31700, 31689, 1, 94.2, -46.0, -142.4, 1, 0),
  (31701, 809, 9, 1, 31701, 31694, 1, -10.1, -37.7, -47.3, 1, 0),
  (31702, 809, 9, 1, 31702, 31695, 1, 14.8, -39.9, -80.0, 1, 0),
  (31703, 809, 9, 1, 31703, 31696, 1, 18.5, -46.4, -106.1, 1, 0),
  (31704, 809, 9, 1, 31704, 31697, 1, 62.1, -47.8, -128.8, 1, 0),
  (31705, 809, 9, 1, 31705, 31695, 1, -8.9, -45.5, -145.8, 1, 0),
  (31706, 809, 9, 1, 31706, 31696, 1, 39.1, -57.9, -184.8, 1, 0),
  (31707, 809, 9, 1, 31707, 31697, 1, 21.1, -45.6, -114.8, 1, 0),
  (31708, 809, 9, 1, 31708, 31698, 1, -5.5, -64.2, -178.3, 1, 0),
  (31709, 809, 9, 1, 31709, 31699, 1, -21.5, -64.9, -214.5, 1, 0),
  (31710, 809, 9, 1, 31710, 31700, 1, -120.0, -68.7, -162.8, 1, 0),
  (31711, 809, 9, 1, 31711, 31698, 1, -89.0, -69.7, -89.8, 1, 0),
  (31712, 809, 9, 1, 31712, 31699, 1, -52.0, -70.5, -192.8, 1, 0),
  (31713, 809, 9, 1, 31713, 31700, 1, -68.0, -96.8, -138.8, 1, 0),
  (31714, 809, 9, 1, 31714, 31701, 1, -65.5, -70.4, -87.3, 1, 0),
  (31715, 809, 9, 1, 31715, 31702, 1, -61.5, -68.6, -98.3, 1, 0),
  (31716, 809, 9, 1, 31716, 31703, 1, -54.5, -69.8, -83.3, 1, 0),
  (31717, 809, 9, 1, 31717, 31704, 1, -76.5, -70.4, -91.3, 1, 0),
  (31718, 809, 9, 1, 31718, 31698, 1, -58.8, -92.1, -150.7, 1, 0),
  (31719, 809, 9, 1, 31719, 31699, 1, -101.9, -100.0, -92.0, 1, 0),
  (31720, 809, 9, 1, 31720, 31705, 1, -2.2, 0.2, 2.5, 1, 0),
  (31721, 809, 9, 1, 31721, 31706, 1, 3.2, 0.2, -4.0, 1, 0),
  (31722, 809, 9, 1, 31722, 31707, 1, 1.5, -12.0, 28.0, 1, 0),
  (31723, 809, 9, 1, 31723, 31708, 1, 27.5, -12.0, 34.3, 1, 0),
  (31724, 809, 9, 1, 31724, 31707, 1, 3.7, -16.0, 54.0, 1, 0),
  (31725, 809, 9, 1, 31725, 31708, 1, -9.5, -16.0, 83.0, 1, 0),
  (31726, 809, 9, 1, 31726, 31707, 1, 26.5, -16.0, 79.0, 1, 0),
  (31727, 809, 9, 1, 31727, 31708, 1, 4.5, -16.0, 59.0, 1, 0),
  (31728, 809, 9, 1, 31728, 31707, 1, 8.5, -16.0, 76.0, 1, 0),
  (31729, 809, 9, 1, 31729, 31709, 1, 47.5, -16.0, 80.3, 1, 0),
  (31730, 809, 9, 1, 31730, 31710, 1, 58.5, -16.0, 84.3, 1, 0),
  (31731, 809, 9, 1, 31731, 31711, 1, 51.5, -16.0, 69.3, 1, 0),
  (31732, 809, 9, 1, 31732, 31712, 1, 38.5, -16.0, 78.3, 1, 0),
  (31733, 809, 9, 1, 31733, 31713, 1, -33.2, -14.0, 84.0, 1, 0),
  (31734, 809, 9, 1, 31734, 31705, 1, 2.7, -11.8, 18.0, 1, 0),
  (31735, 809, 9, 1, 31735, 31714, 1, 0.6, 0.2, 3.5, 1, 0),
  (31736, 809, 9, 1, 31736, 31715, 1, -2.5, 0.2, -4.0, 1, 0),
  (31737, 809, 9, 1, 31737, 31714, 1, 4.0, -6.8, 4.0, 1, 0),
  (31738, 809, 9, 1, 31738, 31716, 1, 3.5, -6.8, -1.2, 1, 0),
  (31739, 809, 9, 1, 31739, 31717, 1, -3.0, -13.8, -17.0, 1, 0),
  (31740, 809, 9, 1, 31740, 31716, 1, -1.5, -13.7, -1.5, 1, 0),
  (31741, 809, 9, 1, 31741, 31717, 1, -4.5, -13.7, -11.5, 1, 0),
  (31742, 809, 9, 1, 31742, 31718, 1, -5.5, -13.8, 11.2, 1, 0),
  (31743, 809, 9, 1, 31743, 31719, 1, 9.5, -13.8, 12.2, 1, 0),
  (31744, 809, 9, 1, 31744, 31718, 1, 15.8, -13.8, 12.8, 1, 0),
  (31745, 809, 9, 1, 31745, 31719, 1, 14.8, -13.8, -1.2, 1, 0),
  (31746, 809, 9, 1, 31746, 31720, 1, 16.8, -13.8, -16.5, 1, 0),
  (31747, 809, 9, 1, 31747, 31721, 1, 15.8, -13.8, -5.5, 1, 0),
  (31748, 809, 9, 1, 31748, 31722, 1, 13.8, -13.8, -11.5, 1, 0),
  (31749, 809, 9, 1, 31749, 31723, 1, 18.8, -11.5, -20.5, 1, 0),
  (31750, 809, 9, 1, 31750, 31724, 1, -3.2, 0.2, 2.5, 1, 0),
  (31751, 809, 9, 1, 31751, 31725, 1, 2.2, 0.2, -4.0, 1, 0),
  (31752, 809, 9, 1, 31752, 31724, 1, 3.0, -3.2, 4.0, 1, 0),
  (31753, 809, 9, 1, 31753, 31726, 1, -4.0, -6.8, -3.2, 1, 0),
  (31754, 809, 9, 1, 31754, 31727, 1, 6.5, -6.8, -14.2, 1, 0),
  (31755, 809, 9, 1, 31755, 31728, 1, -5.5, -6.8, -15.2, 1, 0),
  (31756, 809, 9, 1, 31756, 31729, 1, 6.5, -6.8, -4.2, 1, 0),
  (31757, 809, 9, 1, 31757, 31726, 1, 5.0, -10.2, 7.0, 1, 0),
  (31758, 809, 9, 1, 31758, 31730, 1, 0.5, -13.7, -4.5, 1, 0),
  (31759, 809, 9, 1, 31759, 31729, 1, -6.5, -13.8, -13.5, 1, 0),
  (31760, 809, 9, 1, 31760, 31731, 1, 10.9, -15.7, -27.3, 1, 0),
  (31761, 809, 9, 1, 31761, 31732, 1, 19.8, -35.0, -64.0, 1, 0),
  (31762, 809, 9, 1, 31762, 31733, 1, 48.5, -38.1, -62.1, 1, 0),
  (31763, 809, 9, 1, 31763, 31734, 1, 19.5, -38.1, -105.1, 1, 0),
  (31764, 809, 9, 1, 31764, 31732, 1, 68.1, -39.6, -129.8, 1, 0),
  (31765, 809, 9, 1, 31765, 31733, 1, -9.9, -37.6, -147.8, 1, 0),
  (31766, 809, 9, 1, 31766, 31734, 1, 45.1, -48.5, -184.8, 1, 0),
  (31767, 809, 9, 1, 31767, 31732, 1, 27.1, -38.0, -113.8, 1, 0),
  (31768, 809, 9, 1, 31768, 31733, 1, -14.5, -56.1, -180.3, 1, 0),
  (31769, 809, 9, 1, 31769, 31734, 1, -20.5, -57.7, -240.5, 1, 0),
  (31770, 809, 9, 1, 31770, 31732, 1, -66.0, -62.0, -171.8, 1, 0),
  (31771, 809, 9, 1, 31771, 31733, 1, -97.0, -61.5, -94.8, 1, 0),
  (31772, 809, 9, 1, 31772, 31734, 1, -120.0, -61.8, -197.8, 1, 0),
  (31773, 809, 9, 1, 31773, 31732, 1, -124.0, -61.9, -144.8, 1, 0),
  (31774, 809, 9, 1, 31774, 31735, 1, -30.5, -62.0, -103.3, 1, 0),
  (31775, 809, 9, 1, 31775, 31733, 1, -26.5, -62.6, -114.3, 1, 0),
  (31776, 809, 9, 1, 31776, 31733, 1, -24.8, -71.7, -144.7, 1, 0),
  (31777, 809, 9, 1, 31777, 31734, 1, -83.9, -92.6, -106.0, 1, 0),
  (31778, 809, 9, 1, 31778, 31736, 1, 9.9, -15.8, -27.3, 1, 0),
  (31779, 809, 9, 1, 31779, 31737, 1, -2.2, -32.4, -70.0, 1, 0),
  (31780, 809, 9, 1, 31780, 31738, 1, 34.5, -38.1, -105.1, 1, 0),
  (31781, 809, 9, 1, 31781, 31739, 1, 41.5, -38.0, -47.1, 1, 0),
  (31782, 809, 9, 1, 31782, 31737, 1, 48.1, -39.5, -117.8, 1, 0),
  (31783, 809, 9, 1, 31783, 31738, 1, 58.1, -49.6, -184.8, 1, 0),
  (31784, 809, 9, 1, 31784, 31739, 1, -7.9, -38.2, -148.8, 1, 0),
  (31785, 809, 9, 1, 31785, 31737, 1, 76.1, -45.2, -146.8, 1, 0),
  (31786, 809, 9, 1, 31786, 31740, 1, 13.5, -55.3, -185.3, 1, 0),
  (31787, 809, 9, 1, 31787, 31741, 1, -20.5, -55.6, -257.5, 1, 0),
  (31788, 809, 9, 1, 31788, 31742, 1, -78.0, -91.2, -149.8, 1, 0),
  (31789, 809, 9, 1, 31789, 31740, 1, -120.0, -61.6, -199.8, 1, 0),
  (31790, 809, 9, 1, 31790, 31741, 1, -96.0, -61.5, -91.8, 1, 0),
  (31791, 809, 9, 1, 31791, 31742, 1, -61.0, -62.0, -199.8, 1, 0),
  (31792, 809, 9, 1, 31792, 31743, 1, -56.5, -61.9, -89.3, 1, 0),
  (31793, 809, 9, 1, 31793, 31744, 1, -52.5, -61.2, -78.3, 1, 0),
  (31794, 809, 9, 1, 31794, 31740, 1, -67.5, -61.4, -93.3, 1, 0),
  (31795, 809, 9, 1, 31795, 31741, 1, -35.8, -72.6, -142.7, 1, 0),
  (31796, 809, 9, 1, 31796, 31742, 1, -85.9, -92.2, -97.0, 1, 0),
  (31797, 809, 9, 1, 31797, 31745, 1, -2.2, 0.2, 2.5, 1, 0),
  (31798, 809, 9, 1, 31798, 31746, 1, 3.2, 0.2, -4.0, 1, 0),
  (31799, 809, 9, 1, 31799, 31747, 1, 3.5, -9.0, 25.0, 1, 0),
  (31800, 809, 9, 1, 31800, 31748, 1, -37.5, -9.0, 29.6, 1, 0),
  (31801, 809, 9, 1, 31801, 31749, 1, -58.4, -9.0, -1.6, 1, 0),
  (31802, 809, 9, 1, 31802, 31747, 1, -49.4, -9.0, 65.4, 1, 0),
  (31803, 809, 9, 1, 31803, 31748, 1, -93.4, -9.0, 29.4, 1, 0),
  (31804, 809, 9, 1, 31804, 31749, 1, -59.4, -9.0, 39.4, 1, 0),
  (31805, 809, 9, 1, 31805, 31750, 1, 24.6, -17.0, 59.7, 1, 0),
  (31806, 809, 9, 1, 31806, 31747, 1, -11.3, -17.0, 74.3, 1, 0),
  (31807, 809, 9, 1, 31807, 31751, 1, -43.3, -23.0, 153.3, 1, 0),
  (31808, 809, 9, 1, 31808, 31752, 1, 9.7, -23.0, 110.3, 1, 0),
  (31809, 809, 9, 1, 31809, 31748, 1, 10.7, -23.0, 202.3, 1, 0),
  (31810, 809, 9, 1, 31810, 31750, 1, -39.3, -23.0, 204.3, 1, 0),
  (31811, 809, 9, 1, 31811, 31751, 1, 38.0, -23.0, 113.3, 1, 0),
  (31812, 809, 9, 1, 31812, 31752, 1, 38.0, -23.0, 162.3, 1, 0),
  (31813, 809, 9, 1, 31813, 31748, 1, -66.0, -21.0, 151.4, 1, 0),
  (31814, 809, 9, 1, 31814, 31750, 1, -67.0, -23.0, 112.4, 1, 0),
  (31815, 809, 9, 1, 31815, 31751, 1, 54.5, -21.0, 218.9, 1, 0),
  (31816, 809, 9, 1, 31816, 31752, 1, 18.5, -23.0, 218.9, 1, 0),
  (31817, 809, 9, 1, 31817, 31748, 1, -67.0, -21.0, 217.9, 1, 0),
  (31818, 809, 9, 1, 31818, 31750, 1, -98.0, -23.0, 219.9, 1, 0),
  (31819, 809, 9, 1, 31819, 31751, 1, -10.4, -23.0, 237.4, 1, 0),
  (31820, 809, 9, 1, 31820, 31752, 1, 9.6, -23.0, 218.4, 1, 0),
  (31821, 809, 9, 1, 31821, 31748, 1, -78.6, -23.0, 256.4, 1, 0),
  (31822, 809, 9, 1, 31822, 31753, 1, 3.6, -23.0, 270.4, 1, 0),
  (31823, 809, 9, 1, 31823, 31754, 1, 7.6, -23.0, 281.4, 1, 0),
  (31824, 809, 9, 1, 31824, 31755, 1, 7.6, -23.0, 259.4, 1, 0),
  (31825, 809, 9, 1, 31825, 31750, 1, -7.4, -23.0, 274.4, 1, 0),
  (31826, 809, 9, 1, 31826, 31750, 1, 45.7, -23.0, 267.4, 1, 0),
  (31827, 809, 9, 1, 31827, 31751, 1, 42.7, -23.0, 281.4, 1, 0),
  (31828, 809, 9, 1, 31828, 31756, 1, 22.5, -12.0, 23.4, 1, 0),
  (31829, 809, 9, 1, 31829, 31757, 1, 34.5, -12.0, 65.3, 1, 0),
  (31830, 809, 9, 1, 31830, 31756, 1, 5.5, -12.0, 73.0, 1, 0),
  (31831, 809, 9, 1, 31831, 31758, 1, 15.5, -12.0, 104.1, 1, 0),
  (31832, 809, 9, 1, 31832, 31759, 1, 0.6, -12.0, 115.0, 1, 0),
  (31833, 809, 9, 1, 31833, 31760, 1, -15.4, -12.0, 94.1, 1, 0),
  (31834, 809, 9, 1, 31834, 31758, 1, 46.5, -20.0, 106.4, 1, 0),
  (31835, 809, 9, 1, 31835, 31759, 1, 49.8, -20.0, 156.0, 1, 0),
  (31836, 809, 9, 1, 31836, 31760, 1, 84.5, -20.0, 130.2, 1, 0),
  (31837, 809, 9, 1, 31837, 31758, 1, 103.5, -20.0, 156.0, 1, 0),
  (31838, 809, 9, 1, 31838, 31759, 1, 104.5, -20.0, 126.0, 1, 0),
  (31839, 809, 9, 1, 31839, 31760, 1, 96.5, -20.0, 106.0, 1, 0),
  (31840, 809, 9, 1, 31840, 31758, 1, 65.5, -20.0, 115.0, 1, 0),
  (31841, 809, 9, 1, 31841, 31759, 1, 63.5, -20.0, 134.0, 1, 0),
  (31842, 809, 9, 1, 31842, 31760, 1, 22.5, -20.0, 38.1, 1, 0),
  (31843, 809, 9, 1, 31843, 31758, 1, 16.5, -20.0, 79.1, 1, 0),
  (31844, 809, 9, 1, 31844, 31759, 1, -1.5, -20.0, 58.1, 1, 0),
  (31845, 809, 9, 1, 31845, 31760, 1, -10.5, -20.0, 104.0, 1, 0),
  (31846, 809, 9, 1, 31846, 31758, 1, 22.5, -20.0, 128.0, 1, 0),
  (31847, 809, 9, 1, 31847, 31759, 1, 19.5, -20.0, 101.0, 1, 0),
  (31848, 809, 9, 1, 31848, 31760, 1, -4.5, -20.0, 128.0, 1, 0),
  (31849, 809, 9, 1, 31849, 31758, 1, 46.5, -20.0, 38.0, 1, 0),
  (31850, 809, 9, 1, 31850, 31759, 1, 70.5, -20.0, 15.0, 1, 0),
  (31851, 809, 9, 1, 31851, 31760, 1, 68.5, -20.0, 57.0, 1, 0),
  (31852, 809, 9, 1, 31852, 31758, 1, 68.8, -50.0, 58.0, 1, 0),
  (31853, 809, 9, 1, 31853, 31761, 1, 44.5, -50.0, -4.0, 1, 0),
  (31854, 809, 9, 1, 31854, 31759, 1, 34.8, -50.0, 23.0, 1, 0),
  (31855, 809, 9, 1, 31855, 31762, 1, 25.5, -50.0, 79.0, 1, 0),
  (31856, 809, 9, 1, 31856, 31763, 1, 4.5, -50.0, 52.0, 1, 0),
  (31857, 809, 9, 1, 31857, 31761, 1, 3.5, -50.0, 90.0, 1, 0),
  (31858, 809, 9, 1, 31858, 31762, 1, 30.5, -50.0, 58.0, 1, 0),
  (31859, 809, 9, 1, 31859, 31763, 1, -135.1, -50.0, 87.0, 1, 0),
  (31860, 809, 9, 1, 31860, 31761, 1, -29.1, -50.0, 24.0, 1, 0),
  (31861, 809, 9, 1, 31861, 31762, 1, -117.1, -50.0, 20.0, 1, 0),
  (31862, 809, 9, 1, 31862, 31763, 1, -62.1, -50.0, 87.0, 1, 0),
  (31863, 809, 9, 1, 31863, 31761, 1, -40.0, -50.0, 2.0, 1, 0),
  (31864, 809, 9, 1, 31864, 31764, 1, -69.1, -50.0, 117.5, 1, 0),
  (31865, 809, 9, 1, 31865, 31765, 1, -58.1, -50.0, 113.5, 1, 0),
  (31866, 809, 9, 1, 31866, 31763, 1, -61.1, -50.0, 121.5, 1, 0);

INSERT IGNORE INTO lair_attributes (id, lair_id, attribute_id, value, `order`)
  SELECT v.line, v.lair, a.id, v.value, 0 FROM (
    SELECT 226777 AS line, 31685 AS lair, 'lair_cell' AS name, '4255653' AS value
    UNION ALL SELECT 226778, 31685, 'lair_slot_positions', '45.2,-47.7,-69.5;45.2,-48.0,-67.5'
    UNION ALL SELECT 226779, 31685, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 226780, 31685, 'lair_fix_position', '1'
    UNION ALL SELECT 226781, 31685, 'lair_invisible', '1'
    UNION ALL SELECT 226782, 31685, 'lair_wave_size', '2'
    UNION ALL SELECT 226783, 31685, 'lair_passive_waves', '3'
    UNION ALL SELECT 226784, 31685, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 226785, 31685, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 226786, 31685, 'lair_sight', '16'
    UNION ALL SELECT 226787, 31685, 'creature_xp', '0'
    UNION ALL SELECT 226788, 31685, 'creature_health', '1000'
    UNION ALL SELECT 226789, 31685, 'creature_strength', '1000'
    UNION ALL SELECT 226790, 31685, 'creature_constitution', '1000'
    UNION ALL SELECT 226791, 31686, 'lair_cell', '4255653'
    UNION ALL SELECT 226792, 31686, 'lair_slot_positions', '57.2,-50.4,-6.5;57.2,-50.5,-8.5'
    UNION ALL SELECT 226793, 31686, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 226794, 31686, 'lair_fix_position', '1'
    UNION ALL SELECT 226795, 31686, 'lair_invisible', '1'
    UNION ALL SELECT 226796, 31686, 'lair_wave_size', '2'
    UNION ALL SELECT 226797, 31686, 'lair_passive_waves', '3'
    UNION ALL SELECT 226798, 31686, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 226799, 31686, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 226800, 31686, 'lair_sight', '16'
    UNION ALL SELECT 226801, 31686, 'creature_xp', '0'
    UNION ALL SELECT 226802, 31686, 'creature_health', '1000'
    UNION ALL SELECT 226803, 31686, 'creature_strength', '1000'
    UNION ALL SELECT 226804, 31686, 'creature_constitution', '1000'
    UNION ALL SELECT 226805, 31687, 'lair_cell', '4255654'
    UNION ALL SELECT 226806, 31687, 'lair_slot_positions', '81.4,-63.4,-18.7;79.4,-63.3,-18.7'
    UNION ALL SELECT 226807, 31687, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 226808, 31687, 'lair_fix_position', '1'
    UNION ALL SELECT 226809, 31687, 'lair_invisible', '1'
    UNION ALL SELECT 226810, 31687, 'lair_wave_size', '2'
    UNION ALL SELECT 226811, 31687, 'lair_passive_waves', '3'
    UNION ALL SELECT 226812, 31687, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 226813, 31687, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 226814, 31687, 'lair_sight', '16'
    UNION ALL SELECT 226815, 31687, 'creature_xp', '0'
    UNION ALL SELECT 226816, 31687, 'creature_health', '1000'
    UNION ALL SELECT 226817, 31687, 'creature_strength', '1000'
    UNION ALL SELECT 226818, 31687, 'creature_constitution', '1000'
    UNION ALL SELECT 226819, 31688, 'lair_cell', '4255654'
    UNION ALL SELECT 226820, 31688, 'lair_slot_positions', '87.4,-72.1,-48.7;87.4,-70.8,-46.7'
    UNION ALL SELECT 226821, 31688, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 226822, 31688, 'lair_fix_position', '1'
    UNION ALL SELECT 226823, 31688, 'lair_invisible', '1'
    UNION ALL SELECT 226824, 31688, 'lair_wave_size', '2'
    UNION ALL SELECT 226825, 31688, 'lair_passive_waves', '3'
    UNION ALL SELECT 226826, 31688, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 226827, 31688, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 226828, 31688, 'lair_sight', '16'
    UNION ALL SELECT 226829, 31688, 'creature_xp', '0'
    UNION ALL SELECT 226830, 31688, 'creature_health', '1000'
    UNION ALL SELECT 226831, 31688, 'creature_strength', '1000'
    UNION ALL SELECT 226832, 31688, 'creature_constitution', '1000'
    UNION ALL SELECT 226833, 31689, 'lair_cell', '4255655'
    UNION ALL SELECT 226834, 31689, 'lair_slot_positions', '94.4,-75.7,-64.4;92.4,-76.1,-64.4'
    UNION ALL SELECT 226835, 31689, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 226836, 31689, 'lair_fix_position', '1'
    UNION ALL SELECT 226837, 31689, 'lair_invisible', '1'
    UNION ALL SELECT 226838, 31689, 'lair_wave_size', '2'
    UNION ALL SELECT 226839, 31689, 'lair_passive_waves', '3'
    UNION ALL SELECT 226840, 31689, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 226841, 31689, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 226842, 31689, 'lair_sight', '16'
    UNION ALL SELECT 226843, 31689, 'creature_xp', '0'
    UNION ALL SELECT 226844, 31689, 'creature_health', '1000'
    UNION ALL SELECT 226845, 31689, 'creature_strength', '1000'
    UNION ALL SELECT 226846, 31689, 'creature_constitution', '1000'
    UNION ALL SELECT 226847, 31690, 'lair_cell', '4255655'
    UNION ALL SELECT 226848, 31690, 'lair_slot_positions', '61.4,-76.7,-87.4;61.4,-76.8,-89.4'
    UNION ALL SELECT 226849, 31690, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 226850, 31690, 'lair_fix_position', '1'
    UNION ALL SELECT 226851, 31690, 'lair_invisible', '1'
    UNION ALL SELECT 226852, 31690, 'lair_wave_size', '2'
    UNION ALL SELECT 226853, 31690, 'lair_passive_waves', '3'
    UNION ALL SELECT 226854, 31690, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 226855, 31690, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 226856, 31690, 'lair_sight', '16'
    UNION ALL SELECT 226857, 31690, 'creature_xp', '0'
    UNION ALL SELECT 226858, 31690, 'creature_health', '1000'
    UNION ALL SELECT 226859, 31690, 'creature_strength', '1000'
    UNION ALL SELECT 226860, 31690, 'creature_constitution', '1000'
    UNION ALL SELECT 226861, 31691, 'lair_cell', '4255656'
    UNION ALL SELECT 226862, 31691, 'lair_slot_positions', '70.9,-77.3,-95.2;72.9,-77.8,-95.2'
    UNION ALL SELECT 226863, 31691, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 226864, 31691, 'lair_fix_position', '1'
    UNION ALL SELECT 226865, 31691, 'lair_invisible', '1'
    UNION ALL SELECT 226866, 31691, 'lair_wave_size', '2'
    UNION ALL SELECT 226867, 31691, 'lair_passive_waves', '3'
    UNION ALL SELECT 226868, 31691, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 226869, 31691, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 226870, 31691, 'lair_sight', '16'
    UNION ALL SELECT 226871, 31691, 'creature_xp', '0'
    UNION ALL SELECT 226872, 31691, 'creature_health', '1000'
    UNION ALL SELECT 226873, 31691, 'creature_strength', '1000'
    UNION ALL SELECT 226874, 31691, 'creature_constitution', '1000'
    UNION ALL SELECT 226875, 31692, 'lair_cell', '4255657'
    UNION ALL SELECT 226876, 31692, 'lair_slot_positions', '60.8,-66.6,-132.9;62.8,-66.7,-132.9'
    UNION ALL SELECT 226877, 31692, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 226878, 31692, 'lair_fix_position', '1'
    UNION ALL SELECT 226879, 31692, 'lair_invisible', '1'
    UNION ALL SELECT 226880, 31692, 'lair_wave_size', '2'
    UNION ALL SELECT 226881, 31692, 'lair_passive_waves', '3'
    UNION ALL SELECT 226882, 31692, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 226883, 31692, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 226884, 31692, 'lair_sight', '16'
    UNION ALL SELECT 226885, 31692, 'creature_xp', '0'
    UNION ALL SELECT 226886, 31692, 'creature_health', '1000'
    UNION ALL SELECT 226887, 31692, 'creature_strength', '1000'
    UNION ALL SELECT 226888, 31692, 'creature_constitution', '1000'
    UNION ALL SELECT 226889, 31693, 'lair_cell', '4255658'
    UNION ALL SELECT 226890, 31693, 'lair_slot_positions', '73.3,-66.5,-139.0;75.3,-66.1,-139.0'
    UNION ALL SELECT 226891, 31693, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 226892, 31693, 'lair_fix_position', '1'
    UNION ALL SELECT 226893, 31693, 'lair_invisible', '1'
    UNION ALL SELECT 226894, 31693, 'lair_wave_size', '2'
    UNION ALL SELECT 226895, 31693, 'lair_passive_waves', '3'
    UNION ALL SELECT 226896, 31693, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 226897, 31693, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 226898, 31693, 'lair_sight', '16'
    UNION ALL SELECT 226899, 31693, 'creature_xp', '0'
    UNION ALL SELECT 226900, 31693, 'creature_health', '1000'
    UNION ALL SELECT 226901, 31693, 'creature_strength', '1000'
    UNION ALL SELECT 226902, 31693, 'creature_constitution', '1000'
    UNION ALL SELECT 226903, 31694, 'lair_cell', '4255659'
    UNION ALL SELECT 226904, 31694, 'lair_slot_positions', '112.1,-66.8,-95.3;112.1,-66.6,-97.3'
    UNION ALL SELECT 226905, 31694, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 226906, 31694, 'lair_fix_position', '1'
    UNION ALL SELECT 226907, 31694, 'lair_invisible', '1'
    UNION ALL SELECT 226908, 31694, 'lair_wave_size', '2'
    UNION ALL SELECT 226909, 31694, 'lair_passive_waves', '3'
    UNION ALL SELECT 226910, 31694, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 226911, 31694, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 226912, 31694, 'lair_sight', '16'
    UNION ALL SELECT 226913, 31694, 'creature_xp', '0'
    UNION ALL SELECT 226914, 31694, 'creature_health', '1000'
    UNION ALL SELECT 226915, 31694, 'creature_strength', '1000'
    UNION ALL SELECT 226916, 31694, 'creature_constitution', '1000'
    UNION ALL SELECT 226917, 31695, 'lair_cell', '4255659'
    UNION ALL SELECT 226918, 31695, 'lair_slot_positions', '154.1,-65.7,-128.3;152.1,-66.1,-128.3'
    UNION ALL SELECT 226919, 31695, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 226920, 31695, 'lair_fix_position', '1'
    UNION ALL SELECT 226921, 31695, 'lair_invisible', '1'
    UNION ALL SELECT 226922, 31695, 'lair_wave_size', '2'
    UNION ALL SELECT 226923, 31695, 'lair_passive_waves', '3'
    UNION ALL SELECT 226924, 31695, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 226925, 31695, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 226926, 31695, 'lair_sight', '16'
    UNION ALL SELECT 226927, 31695, 'creature_xp', '0'
    UNION ALL SELECT 226928, 31695, 'creature_health', '1000'
    UNION ALL SELECT 226929, 31695, 'creature_strength', '1000'
    UNION ALL SELECT 226930, 31695, 'creature_constitution', '1000'
    UNION ALL SELECT 226931, 31696, 'lair_cell', '4255660'
    UNION ALL SELECT 226932, 31696, 'lair_slot_positions', '167.2,-66.6,-99.1'
    UNION ALL SELECT 226933, 31696, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 226934, 31696, 'lair_fix_position', '1'
    UNION ALL SELECT 226935, 31696, 'lair_invisible', '1'
    UNION ALL SELECT 226936, 31696, 'lair_wave_size', '1'
    UNION ALL SELECT 226937, 31696, 'lair_passive_waves', '3'
    UNION ALL SELECT 226938, 31696, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 226939, 31696, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 226940, 31696, 'lair_sight', '16'
    UNION ALL SELECT 226941, 31696, 'creature_xp', '0'
    UNION ALL SELECT 226942, 31696, 'creature_health', '1000'
    UNION ALL SELECT 226943, 31696, 'creature_strength', '1000'
    UNION ALL SELECT 226944, 31696, 'creature_constitution', '1000'
    UNION ALL SELECT 226945, 31697, 'lair_cell', '4255660'
    UNION ALL SELECT 226946, 31697, 'lair_slot_positions', '178.2,-66.0,-95.1'
    UNION ALL SELECT 226947, 31697, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 226948, 31697, 'lair_fix_position', '1'
    UNION ALL SELECT 226949, 31697, 'lair_invisible', '1'
    UNION ALL SELECT 226950, 31697, 'lair_wave_size', '1'
    UNION ALL SELECT 226951, 31697, 'lair_passive_waves', '3'
    UNION ALL SELECT 226952, 31697, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 226953, 31697, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 226954, 31697, 'lair_sight', '16'
    UNION ALL SELECT 226955, 31697, 'creature_xp', '0'
    UNION ALL SELECT 226956, 31697, 'creature_health', '1000'
    UNION ALL SELECT 226957, 31697, 'creature_strength', '1000'
    UNION ALL SELECT 226958, 31697, 'creature_constitution', '1000'
    UNION ALL SELECT 226959, 31698, 'lair_cell', '4255660'
    UNION ALL SELECT 226960, 31698, 'lair_slot_positions', '160.2,-66.9,-97.1;160.2,-66.8,-95.1'
    UNION ALL SELECT 226961, 31698, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 226962, 31698, 'lair_fix_position', '1'
    UNION ALL SELECT 226963, 31698, 'lair_invisible', '1'
    UNION ALL SELECT 226964, 31698, 'lair_wave_size', '2'
    UNION ALL SELECT 226965, 31698, 'lair_passive_waves', '3'
    UNION ALL SELECT 226966, 31698, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 226967, 31698, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 226968, 31698, 'lair_sight', '16'
    UNION ALL SELECT 226969, 31698, 'creature_xp', '0'
    UNION ALL SELECT 226970, 31698, 'creature_health', '1000'
    UNION ALL SELECT 226971, 31698, 'creature_strength', '1000'
    UNION ALL SELECT 226972, 31698, 'creature_constitution', '1000'
    UNION ALL SELECT 226973, 31699, 'lair_cell', '4255661'
    UNION ALL SELECT 226974, 31699, 'lair_slot_positions', '52.1,-51.2,-83.4;50.1,-51.7,-83.4'
    UNION ALL SELECT 226975, 31699, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 226976, 31699, 'lair_fix_position', '1'
    UNION ALL SELECT 226977, 31699, 'lair_invisible', '1'
    UNION ALL SELECT 226978, 31699, 'lair_wave_size', '2'
    UNION ALL SELECT 226979, 31699, 'lair_passive_waves', '3'
    UNION ALL SELECT 226980, 31699, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 226981, 31699, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 226982, 31699, 'lair_sight', '16'
    UNION ALL SELECT 226983, 31699, 'creature_xp', '0'
    UNION ALL SELECT 226984, 31699, 'creature_health', '1000'
    UNION ALL SELECT 226985, 31699, 'creature_strength', '1000'
    UNION ALL SELECT 226986, 31699, 'creature_constitution', '1000'
    UNION ALL SELECT 226987, 31700, 'lair_cell', '4255662'
    UNION ALL SELECT 226988, 31700, 'lair_slot_positions', '94.2,-46.0,-142.4;92.2,-46.5,-142.4'
    UNION ALL SELECT 226989, 31700, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 226990, 31700, 'lair_fix_position', '1'
    UNION ALL SELECT 226991, 31700, 'lair_invisible', '1'
    UNION ALL SELECT 226992, 31700, 'lair_wave_size', '2'
    UNION ALL SELECT 226993, 31700, 'lair_passive_waves', '3'
    UNION ALL SELECT 226994, 31700, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 226995, 31700, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 226996, 31700, 'lair_sight', '16'
    UNION ALL SELECT 226997, 31700, 'creature_xp', '0'
    UNION ALL SELECT 226998, 31700, 'creature_health', '1000'
    UNION ALL SELECT 226999, 31700, 'creature_strength', '1000'
    UNION ALL SELECT 227000, 31700, 'creature_constitution', '1000'
    UNION ALL SELECT 227001, 31701, 'lair_cell', '4255641'
    UNION ALL SELECT 227002, 31701, 'lair_slot_positions', '-10.1,-37.7,-47.3;-10.1,-37.3,-45.3'
    UNION ALL SELECT 227003, 31701, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 227004, 31701, 'lair_fix_position', '1'
    UNION ALL SELECT 227005, 31701, 'lair_invisible', '1'
    UNION ALL SELECT 227006, 31701, 'lair_wave_size', '2'
    UNION ALL SELECT 227007, 31701, 'lair_passive_waves', '3'
    UNION ALL SELECT 227008, 31701, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 227009, 31701, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 227010, 31701, 'lair_sight', '16'
    UNION ALL SELECT 227011, 31701, 'creature_xp', '0'
    UNION ALL SELECT 227012, 31701, 'creature_health', '1000'
    UNION ALL SELECT 227013, 31701, 'creature_strength', '1000'
    UNION ALL SELECT 227014, 31701, 'creature_constitution', '1000'
    UNION ALL SELECT 227015, 31702, 'lair_cell', '4255642'
    UNION ALL SELECT 227016, 31702, 'lair_slot_positions', '14.8,-39.9,-80.0;14.8,-39.5,-82.0'
    UNION ALL SELECT 227017, 31702, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 227018, 31702, 'lair_fix_position', '1'
    UNION ALL SELECT 227019, 31702, 'lair_invisible', '1'
    UNION ALL SELECT 227020, 31702, 'lair_wave_size', '2'
    UNION ALL SELECT 227021, 31702, 'lair_passive_waves', '3'
    UNION ALL SELECT 227022, 31702, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 227023, 31702, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 227024, 31702, 'lair_sight', '16'
    UNION ALL SELECT 227025, 31702, 'creature_xp', '0'
    UNION ALL SELECT 227026, 31702, 'creature_health', '1000'
    UNION ALL SELECT 227027, 31702, 'creature_strength', '1000'
    UNION ALL SELECT 227028, 31702, 'creature_constitution', '1000'
    UNION ALL SELECT 227029, 31703, 'lair_cell', '4255643'
    UNION ALL SELECT 227030, 31703, 'lair_slot_positions', '18.5,-46.4,-106.1;20.5,-46.1,-107.1;19.5,-46.1,-104.1'
    UNION ALL SELECT 227031, 31703, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 227032, 31703, 'lair_fix_position', '1'
    UNION ALL SELECT 227033, 31703, 'lair_invisible', '1'
    UNION ALL SELECT 227034, 31703, 'lair_wave_size', '3'
    UNION ALL SELECT 227035, 31703, 'lair_passive_waves', '3'
    UNION ALL SELECT 227036, 31703, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 227037, 31703, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 227038, 31703, 'lair_sight', '16'
    UNION ALL SELECT 227039, 31703, 'creature_xp', '0'
    UNION ALL SELECT 227040, 31703, 'creature_health', '1000'
    UNION ALL SELECT 227041, 31703, 'creature_strength', '1000'
    UNION ALL SELECT 227042, 31703, 'creature_constitution', '1000'
    UNION ALL SELECT 227043, 31704, 'lair_cell', '4255644'
    UNION ALL SELECT 227044, 31704, 'lair_slot_positions', '62.1,-47.8,-128.8;60.1,-48.0,-128.8'
    UNION ALL SELECT 227045, 31704, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 227046, 31704, 'lair_fix_position', '1'
    UNION ALL SELECT 227047, 31704, 'lair_invisible', '1'
    UNION ALL SELECT 227048, 31704, 'lair_wave_size', '2'
    UNION ALL SELECT 227049, 31704, 'lair_passive_waves', '3'
    UNION ALL SELECT 227050, 31704, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 227051, 31704, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 227052, 31704, 'lair_sight', '16'
    UNION ALL SELECT 227053, 31704, 'creature_xp', '0'
    UNION ALL SELECT 227054, 31704, 'creature_health', '1000'
    UNION ALL SELECT 227055, 31704, 'creature_strength', '1000'
    UNION ALL SELECT 227056, 31704, 'creature_constitution', '1000'
    UNION ALL SELECT 227057, 31705, 'lair_cell', '4255644'
    UNION ALL SELECT 227058, 31705, 'lair_slot_positions', '-8.9,-45.5,-145.8;-6.9,-45.6,-145.8'
    UNION ALL SELECT 227059, 31705, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 227060, 31705, 'lair_fix_position', '1'
    UNION ALL SELECT 227061, 31705, 'lair_invisible', '1'
    UNION ALL SELECT 227062, 31705, 'lair_wave_size', '2'
    UNION ALL SELECT 227063, 31705, 'lair_passive_waves', '3'
    UNION ALL SELECT 227064, 31705, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 227065, 31705, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 227066, 31705, 'lair_sight', '16'
    UNION ALL SELECT 227067, 31705, 'creature_xp', '0'
    UNION ALL SELECT 227068, 31705, 'creature_health', '1000'
    UNION ALL SELECT 227069, 31705, 'creature_strength', '1000'
    UNION ALL SELECT 227070, 31705, 'creature_constitution', '1000'
    UNION ALL SELECT 227071, 31706, 'lair_cell', '4255644'
    UNION ALL SELECT 227072, 31706, 'lair_slot_positions', '39.1,-57.9,-184.8;37.1,-58.7,-184.8;41.1,-57.3,-184.8'
    UNION ALL SELECT 227073, 31706, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 227074, 31706, 'lair_fix_position', '1'
    UNION ALL SELECT 227075, 31706, 'lair_invisible', '1'
    UNION ALL SELECT 227076, 31706, 'lair_wave_size', '3'
    UNION ALL SELECT 227077, 31706, 'lair_passive_waves', '3'
    UNION ALL SELECT 227078, 31706, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 227079, 31706, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 227080, 31706, 'lair_sight', '16'
    UNION ALL SELECT 227081, 31706, 'creature_xp', '0'
    UNION ALL SELECT 227082, 31706, 'creature_health', '1000'
    UNION ALL SELECT 227083, 31706, 'creature_strength', '1000'
    UNION ALL SELECT 227084, 31706, 'creature_constitution', '1000'
    UNION ALL SELECT 227085, 31707, 'lair_cell', '4255644'
    UNION ALL SELECT 227086, 31707, 'lair_slot_positions', '21.1,-45.6,-114.8;23.1,-45.9,-114.8'
    UNION ALL SELECT 227087, 31707, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 227088, 31707, 'lair_fix_position', '1'
    UNION ALL SELECT 227089, 31707, 'lair_invisible', '1'
    UNION ALL SELECT 227090, 31707, 'lair_wave_size', '2'
    UNION ALL SELECT 227091, 31707, 'lair_passive_waves', '3'
    UNION ALL SELECT 227092, 31707, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 227093, 31707, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 227094, 31707, 'lair_sight', '16'
    UNION ALL SELECT 227095, 31707, 'creature_xp', '0'
    UNION ALL SELECT 227096, 31707, 'creature_health', '1000'
    UNION ALL SELECT 227097, 31707, 'creature_strength', '1000'
    UNION ALL SELECT 227098, 31707, 'creature_constitution', '1000'
    UNION ALL SELECT 227099, 31708, 'lair_cell', '4255645'
    UNION ALL SELECT 227100, 31708, 'lair_slot_positions', '-5.5,-64.2,-178.3;-3.5,-64.0,-178.3'
    UNION ALL SELECT 227101, 31708, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 227102, 31708, 'lair_fix_position', '1'
    UNION ALL SELECT 227103, 31708, 'lair_invisible', '1'
    UNION ALL SELECT 227104, 31708, 'lair_wave_size', '2'
    UNION ALL SELECT 227105, 31708, 'lair_passive_waves', '3'
    UNION ALL SELECT 227106, 31708, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 227107, 31708, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 227108, 31708, 'lair_sight', '16'
    UNION ALL SELECT 227109, 31708, 'creature_xp', '0'
    UNION ALL SELECT 227110, 31708, 'creature_health', '1000'
    UNION ALL SELECT 227111, 31708, 'creature_strength', '1000'
    UNION ALL SELECT 227112, 31708, 'creature_constitution', '1000'
    UNION ALL SELECT 227113, 31709, 'lair_cell', '4255646'
    UNION ALL SELECT 227114, 31709, 'lair_slot_positions', '-21.5,-64.9,-214.5;-19.5,-65.3,-214.5'
    UNION ALL SELECT 227115, 31709, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 227116, 31709, 'lair_fix_position', '1'
    UNION ALL SELECT 227117, 31709, 'lair_invisible', '1'
    UNION ALL SELECT 227118, 31709, 'lair_wave_size', '2'
    UNION ALL SELECT 227119, 31709, 'lair_passive_waves', '3'
    UNION ALL SELECT 227120, 31709, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 227121, 31709, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 227122, 31709, 'lair_sight', '16'
    UNION ALL SELECT 227123, 31709, 'creature_xp', '0'
    UNION ALL SELECT 227124, 31709, 'creature_health', '1000'
    UNION ALL SELECT 227125, 31709, 'creature_strength', '1000'
    UNION ALL SELECT 227126, 31709, 'creature_constitution', '1000'
    UNION ALL SELECT 227127, 31710, 'lair_cell', '4255647'
    UNION ALL SELECT 227128, 31710, 'lair_slot_positions', '-120.0,-68.7,-162.8;-120.0,-68.7,-160.8;-122.0,-68.5,-162.8'
    UNION ALL SELECT 227129, 31710, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 227130, 31710, 'lair_fix_position', '1'
    UNION ALL SELECT 227131, 31710, 'lair_invisible', '1'
    UNION ALL SELECT 227132, 31710, 'lair_wave_size', '3'
    UNION ALL SELECT 227133, 31710, 'lair_passive_waves', '3'
    UNION ALL SELECT 227134, 31710, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 227135, 31710, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 227136, 31710, 'lair_sight', '16'
    UNION ALL SELECT 227137, 31710, 'creature_xp', '0'
    UNION ALL SELECT 227138, 31710, 'creature_health', '1000'
    UNION ALL SELECT 227139, 31710, 'creature_strength', '1000'
    UNION ALL SELECT 227140, 31710, 'creature_constitution', '1000'
    UNION ALL SELECT 227141, 31711, 'lair_cell', '4255647'
    UNION ALL SELECT 227142, 31711, 'lair_slot_positions', '-89.0,-69.7,-89.8;-87.0,-69.9,-89.8'
    UNION ALL SELECT 227143, 31711, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 227144, 31711, 'lair_fix_position', '1'
    UNION ALL SELECT 227145, 31711, 'lair_invisible', '1'
    UNION ALL SELECT 227146, 31711, 'lair_wave_size', '2'
    UNION ALL SELECT 227147, 31711, 'lair_passive_waves', '3'
    UNION ALL SELECT 227148, 31711, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 227149, 31711, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 227150, 31711, 'lair_sight', '16'
    UNION ALL SELECT 227151, 31711, 'creature_xp', '0'
    UNION ALL SELECT 227152, 31711, 'creature_health', '1000'
    UNION ALL SELECT 227153, 31711, 'creature_strength', '1000'
    UNION ALL SELECT 227154, 31711, 'creature_constitution', '1000'
    UNION ALL SELECT 227155, 31712, 'lair_cell', '4255647'
    UNION ALL SELECT 227156, 31712, 'lair_slot_positions', '-52.0,-70.5,-192.8;-52.0,-70.8,-190.8'
    UNION ALL SELECT 227157, 31712, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 227158, 31712, 'lair_fix_position', '1'
    UNION ALL SELECT 227159, 31712, 'lair_invisible', '1'
    UNION ALL SELECT 227160, 31712, 'lair_wave_size', '2'
    UNION ALL SELECT 227161, 31712, 'lair_passive_waves', '3'
    UNION ALL SELECT 227162, 31712, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 227163, 31712, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 227164, 31712, 'lair_sight', '16'
    UNION ALL SELECT 227165, 31712, 'creature_xp', '0'
    UNION ALL SELECT 227166, 31712, 'creature_health', '1000'
    UNION ALL SELECT 227167, 31712, 'creature_strength', '1000'
    UNION ALL SELECT 227168, 31712, 'creature_constitution', '1000'
    UNION ALL SELECT 227169, 31713, 'lair_cell', '4255647'
    UNION ALL SELECT 227170, 31713, 'lair_slot_positions', '-68.0,-96.8,-138.8;-70.0,-97.6,-138.8;-68.0,-97.0,-140.8'
    UNION ALL SELECT 227171, 31713, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 227172, 31713, 'lair_fix_position', '1'
    UNION ALL SELECT 227173, 31713, 'lair_invisible', '1'
    UNION ALL SELECT 227174, 31713, 'lair_wave_size', '3'
    UNION ALL SELECT 227175, 31713, 'lair_passive_waves', '3'
    UNION ALL SELECT 227176, 31713, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 227177, 31713, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 227178, 31713, 'lair_sight', '16'
    UNION ALL SELECT 227179, 31713, 'creature_xp', '0'
    UNION ALL SELECT 227180, 31713, 'creature_health', '1000'
    UNION ALL SELECT 227181, 31713, 'creature_strength', '1000'
    UNION ALL SELECT 227182, 31713, 'creature_constitution', '1000'
    UNION ALL SELECT 227183, 31714, 'lair_cell', '4255648'
    UNION ALL SELECT 227184, 31714, 'lair_slot_positions', '-65.5,-70.4,-87.3'
    UNION ALL SELECT 227185, 31714, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 227186, 31714, 'lair_fix_position', '1'
    UNION ALL SELECT 227187, 31714, 'lair_invisible', '1'
    UNION ALL SELECT 227188, 31714, 'lair_wave_size', '1'
    UNION ALL SELECT 227189, 31714, 'lair_passive_waves', '3'
    UNION ALL SELECT 227190, 31714, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 227191, 31714, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 227192, 31714, 'lair_sight', '16'
    UNION ALL SELECT 227193, 31714, 'creature_xp', '0'
    UNION ALL SELECT 227194, 31714, 'creature_health', '1000'
    UNION ALL SELECT 227195, 31714, 'creature_strength', '1000'
    UNION ALL SELECT 227196, 31714, 'creature_constitution', '1000'
    UNION ALL SELECT 227197, 31715, 'lair_cell', '4255648'
    UNION ALL SELECT 227198, 31715, 'lair_slot_positions', '-61.5,-68.6,-98.3'
    UNION ALL SELECT 227199, 31715, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 227200, 31715, 'lair_fix_position', '1'
    UNION ALL SELECT 227201, 31715, 'lair_invisible', '1'
    UNION ALL SELECT 227202, 31715, 'lair_wave_size', '1'
    UNION ALL SELECT 227203, 31715, 'lair_passive_waves', '3'
    UNION ALL SELECT 227204, 31715, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 227205, 31715, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 227206, 31715, 'lair_sight', '16'
    UNION ALL SELECT 227207, 31715, 'creature_xp', '0'
    UNION ALL SELECT 227208, 31715, 'creature_health', '1000'
    UNION ALL SELECT 227209, 31715, 'creature_strength', '1000'
    UNION ALL SELECT 227210, 31715, 'creature_constitution', '1000'
    UNION ALL SELECT 227211, 31716, 'lair_cell', '4255648'
    UNION ALL SELECT 227212, 31716, 'lair_slot_positions', '-54.5,-69.8,-83.3'
    UNION ALL SELECT 227213, 31716, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 227214, 31716, 'lair_fix_position', '1'
    UNION ALL SELECT 227215, 31716, 'lair_invisible', '1'
    UNION ALL SELECT 227216, 31716, 'lair_wave_size', '1'
    UNION ALL SELECT 227217, 31716, 'lair_passive_waves', '3'
    UNION ALL SELECT 227218, 31716, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 227219, 31716, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 227220, 31716, 'lair_sight', '16'
    UNION ALL SELECT 227221, 31716, 'creature_xp', '0'
    UNION ALL SELECT 227222, 31716, 'creature_health', '1000'
    UNION ALL SELECT 227223, 31716, 'creature_strength', '1000'
    UNION ALL SELECT 227224, 31716, 'creature_constitution', '1000'
    UNION ALL SELECT 227225, 31717, 'lair_cell', '4255648'
    UNION ALL SELECT 227226, 31717, 'lair_slot_positions', '-76.5,-70.4,-91.3'
    UNION ALL SELECT 227227, 31717, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 227228, 31717, 'lair_fix_position', '1'
    UNION ALL SELECT 227229, 31717, 'lair_invisible', '1'
    UNION ALL SELECT 227230, 31717, 'lair_wave_size', '1'
    UNION ALL SELECT 227231, 31717, 'lair_passive_waves', '3'
    UNION ALL SELECT 227232, 31717, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 227233, 31717, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 227234, 31717, 'lair_sight', '16'
    UNION ALL SELECT 227235, 31717, 'creature_xp', '0'
    UNION ALL SELECT 227236, 31717, 'creature_health', '1000'
    UNION ALL SELECT 227237, 31717, 'creature_strength', '1000'
    UNION ALL SELECT 227238, 31717, 'creature_constitution', '1000'
    UNION ALL SELECT 227239, 31718, 'lair_cell', '4255649'
    UNION ALL SELECT 227240, 31718, 'lair_slot_positions', '-58.8,-92.1,-150.7;-56.8,-91.2,-150.7'
    UNION ALL SELECT 227241, 31718, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 227242, 31718, 'lair_fix_position', '1'
    UNION ALL SELECT 227243, 31718, 'lair_invisible', '1'
    UNION ALL SELECT 227244, 31718, 'lair_wave_size', '2'
    UNION ALL SELECT 227245, 31718, 'lair_passive_waves', '3'
    UNION ALL SELECT 227246, 31718, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 227247, 31718, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 227248, 31718, 'lair_sight', '16'
    UNION ALL SELECT 227249, 31718, 'creature_xp', '0'
    UNION ALL SELECT 227250, 31718, 'creature_health', '1000'
    UNION ALL SELECT 227251, 31718, 'creature_strength', '1000'
    UNION ALL SELECT 227252, 31718, 'creature_constitution', '1000'
    UNION ALL SELECT 227253, 31719, 'lair_cell', '4255650'
    UNION ALL SELECT 227254, 31719, 'lair_slot_positions', '-101.9,-100.0,-92.0;-100.9,-99.9,-90.0'
    UNION ALL SELECT 227255, 31719, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 227256, 31719, 'lair_fix_position', '1'
    UNION ALL SELECT 227257, 31719, 'lair_invisible', '1'
    UNION ALL SELECT 227258, 31719, 'lair_wave_size', '2'
    UNION ALL SELECT 227259, 31719, 'lair_passive_waves', '3'
    UNION ALL SELECT 227260, 31719, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 227261, 31719, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 227262, 31719, 'lair_sight', '16'
    UNION ALL SELECT 227263, 31719, 'creature_xp', '0'
    UNION ALL SELECT 227264, 31719, 'creature_health', '1000'
    UNION ALL SELECT 227265, 31719, 'creature_strength', '1000'
    UNION ALL SELECT 227266, 31719, 'creature_constitution', '1000'
    UNION ALL SELECT 227267, 31720, 'lair_cell', '7955553'
    UNION ALL SELECT 227268, 31720, 'lair_slot_positions', '-2.2,0.2,2.5;-4.2,0.2,2.5'
    UNION ALL SELECT 227269, 31720, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 227270, 31720, 'lair_fix_position', '1'
    UNION ALL SELECT 227271, 31720, 'lair_invisible', '1'
    UNION ALL SELECT 227272, 31720, 'lair_wave_size', '2'
    UNION ALL SELECT 227273, 31720, 'lair_passive_waves', '3'
    UNION ALL SELECT 227274, 31720, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 227275, 31720, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 227276, 31720, 'lair_sight', '16'
    UNION ALL SELECT 227277, 31720, 'creature_xp', '0'
    UNION ALL SELECT 227278, 31720, 'creature_health', '1000'
    UNION ALL SELECT 227279, 31720, 'creature_strength', '1000'
    UNION ALL SELECT 227280, 31720, 'creature_constitution', '1000'
    UNION ALL SELECT 227281, 31721, 'lair_cell', '7955554'
    UNION ALL SELECT 227282, 31721, 'lair_slot_positions', '3.2,0.2,-4.0'
    UNION ALL SELECT 227283, 31721, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 227284, 31721, 'lair_fix_position', '1'
    UNION ALL SELECT 227285, 31721, 'lair_invisible', '1'
    UNION ALL SELECT 227286, 31721, 'lair_wave_size', '1'
    UNION ALL SELECT 227287, 31721, 'lair_passive_waves', '3'
    UNION ALL SELECT 227288, 31721, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 227289, 31721, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 227290, 31721, 'lair_sight', '16'
    UNION ALL SELECT 227291, 31721, 'creature_xp', '0'
    UNION ALL SELECT 227292, 31721, 'creature_health', '1000'
    UNION ALL SELECT 227293, 31721, 'creature_strength', '1000'
    UNION ALL SELECT 227294, 31721, 'creature_constitution', '1000'
    UNION ALL SELECT 227295, 31722, 'lair_cell', '7955555'
    UNION ALL SELECT 227296, 31722, 'lair_slot_positions', '1.5,-12.0,28.0;3.5,-12.0,28.0'
    UNION ALL SELECT 227297, 31722, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 227298, 31722, 'lair_fix_position', '1'
    UNION ALL SELECT 227299, 31722, 'lair_invisible', '1'
    UNION ALL SELECT 227300, 31722, 'lair_wave_size', '2'
    UNION ALL SELECT 227301, 31722, 'lair_passive_waves', '3'
    UNION ALL SELECT 227302, 31722, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 227303, 31722, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 227304, 31722, 'lair_sight', '16'
    UNION ALL SELECT 227305, 31722, 'creature_xp', '0'
    UNION ALL SELECT 227306, 31722, 'creature_health', '1000'
    UNION ALL SELECT 227307, 31722, 'creature_strength', '1000'
    UNION ALL SELECT 227308, 31722, 'creature_constitution', '1000'
    UNION ALL SELECT 227309, 31723, 'lair_cell', '7955556'
    UNION ALL SELECT 227310, 31723, 'lair_slot_positions', '27.5,-12.0,34.3;29.5,-12.0,34.3;27.5,-12.0,32.3'
    UNION ALL SELECT 227311, 31723, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 227312, 31723, 'lair_fix_position', '1'
    UNION ALL SELECT 227313, 31723, 'lair_invisible', '1'
    UNION ALL SELECT 227314, 31723, 'lair_wave_size', '3'
    UNION ALL SELECT 227315, 31723, 'lair_passive_waves', '3'
    UNION ALL SELECT 227316, 31723, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 227317, 31723, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 227318, 31723, 'lair_sight', '16'
    UNION ALL SELECT 227319, 31723, 'creature_xp', '0'
    UNION ALL SELECT 227320, 31723, 'creature_health', '1000'
    UNION ALL SELECT 227321, 31723, 'creature_strength', '1000'
    UNION ALL SELECT 227322, 31723, 'creature_constitution', '1000'
    UNION ALL SELECT 227323, 31724, 'lair_cell', '7955557'
    UNION ALL SELECT 227324, 31724, 'lair_slot_positions', '3.7,-16.0,54.0;3.7,-16.0,52.0'
    UNION ALL SELECT 227325, 31724, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 227326, 31724, 'lair_fix_position', '1'
    UNION ALL SELECT 227327, 31724, 'lair_invisible', '1'
    UNION ALL SELECT 227328, 31724, 'lair_wave_size', '2'
    UNION ALL SELECT 227329, 31724, 'lair_passive_waves', '3'
    UNION ALL SELECT 227330, 31724, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 227331, 31724, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 227332, 31724, 'lair_sight', '16'
    UNION ALL SELECT 227333, 31724, 'creature_xp', '0'
    UNION ALL SELECT 227334, 31724, 'creature_health', '1000'
    UNION ALL SELECT 227335, 31724, 'creature_strength', '1000'
    UNION ALL SELECT 227336, 31724, 'creature_constitution', '1000'
    UNION ALL SELECT 227337, 31725, 'lair_cell', '7955558'
    UNION ALL SELECT 227338, 31725, 'lair_slot_positions', '-9.5,-16.0,83.0;-7.5,-16.0,83.0;-11.5,-16.0,83.0'
    UNION ALL SELECT 227339, 31725, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 227340, 31725, 'lair_fix_position', '1'
    UNION ALL SELECT 227341, 31725, 'lair_invisible', '1'
    UNION ALL SELECT 227342, 31725, 'lair_wave_size', '3'
    UNION ALL SELECT 227343, 31725, 'lair_passive_waves', '3'
    UNION ALL SELECT 227344, 31725, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 227345, 31725, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 227346, 31725, 'lair_sight', '16'
    UNION ALL SELECT 227347, 31725, 'creature_xp', '0'
    UNION ALL SELECT 227348, 31725, 'creature_health', '1000'
    UNION ALL SELECT 227349, 31725, 'creature_strength', '1000'
    UNION ALL SELECT 227350, 31725, 'creature_constitution', '1000'
    UNION ALL SELECT 227351, 31726, 'lair_cell', '7955558'
    UNION ALL SELECT 227352, 31726, 'lair_slot_positions', '26.5,-16.0,79.0;24.5,-16.0,79.0'
    UNION ALL SELECT 227353, 31726, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 227354, 31726, 'lair_fix_position', '1'
    UNION ALL SELECT 227355, 31726, 'lair_invisible', '1'
    UNION ALL SELECT 227356, 31726, 'lair_wave_size', '2'
    UNION ALL SELECT 227357, 31726, 'lair_passive_waves', '3'
    UNION ALL SELECT 227358, 31726, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 227359, 31726, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 227360, 31726, 'lair_sight', '16'
    UNION ALL SELECT 227361, 31726, 'creature_xp', '0'
    UNION ALL SELECT 227362, 31726, 'creature_health', '1000'
    UNION ALL SELECT 227363, 31726, 'creature_strength', '1000'
    UNION ALL SELECT 227364, 31726, 'creature_constitution', '1000'
    UNION ALL SELECT 227365, 31727, 'lair_cell', '7955558'
    UNION ALL SELECT 227366, 31727, 'lair_slot_positions', '4.5,-16.0,59.0;4.5,-16.0,57.0;6.5,-16.0,59.0'
    UNION ALL SELECT 227367, 31727, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 227368, 31727, 'lair_fix_position', '1'
    UNION ALL SELECT 227369, 31727, 'lair_invisible', '1'
    UNION ALL SELECT 227370, 31727, 'lair_wave_size', '3'
    UNION ALL SELECT 227371, 31727, 'lair_passive_waves', '3'
    UNION ALL SELECT 227372, 31727, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 227373, 31727, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 227374, 31727, 'lair_sight', '16'
    UNION ALL SELECT 227375, 31727, 'creature_xp', '0'
    UNION ALL SELECT 227376, 31727, 'creature_health', '1000'
    UNION ALL SELECT 227377, 31727, 'creature_strength', '1000'
    UNION ALL SELECT 227378, 31727, 'creature_constitution', '1000'
    UNION ALL SELECT 227379, 31728, 'lair_cell', '7955558'
    UNION ALL SELECT 227380, 31728, 'lair_slot_positions', '8.5,-16.0,76.0;8.5,-16.0,74.0'
    UNION ALL SELECT 227381, 31728, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 227382, 31728, 'lair_fix_position', '1'
    UNION ALL SELECT 227383, 31728, 'lair_invisible', '1'
    UNION ALL SELECT 227384, 31728, 'lair_wave_size', '2'
    UNION ALL SELECT 227385, 31728, 'lair_passive_waves', '3'
    UNION ALL SELECT 227386, 31728, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 227387, 31728, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 227388, 31728, 'lair_sight', '16'
    UNION ALL SELECT 227389, 31728, 'creature_xp', '0'
    UNION ALL SELECT 227390, 31728, 'creature_health', '1000'
    UNION ALL SELECT 227391, 31728, 'creature_strength', '1000'
    UNION ALL SELECT 227392, 31728, 'creature_constitution', '1000'
    UNION ALL SELECT 227393, 31729, 'lair_cell', '7955574'
    UNION ALL SELECT 227394, 31729, 'lair_slot_positions', '47.5,-16.0,80.3'
    UNION ALL SELECT 227395, 31729, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 227396, 31729, 'lair_fix_position', '1'
    UNION ALL SELECT 227397, 31729, 'lair_invisible', '1'
    UNION ALL SELECT 227398, 31729, 'lair_wave_size', '1'
    UNION ALL SELECT 227399, 31729, 'lair_passive_waves', '3'
    UNION ALL SELECT 227400, 31729, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 227401, 31729, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 227402, 31729, 'lair_sight', '16'
    UNION ALL SELECT 227403, 31729, 'creature_xp', '0'
    UNION ALL SELECT 227404, 31729, 'creature_health', '1000'
    UNION ALL SELECT 227405, 31729, 'creature_strength', '1000'
    UNION ALL SELECT 227406, 31729, 'creature_constitution', '1000'
    UNION ALL SELECT 227407, 31730, 'lair_cell', '7955574'
    UNION ALL SELECT 227408, 31730, 'lair_slot_positions', '58.5,-16.0,84.3'
    UNION ALL SELECT 227409, 31730, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 227410, 31730, 'lair_fix_position', '1'
    UNION ALL SELECT 227411, 31730, 'lair_invisible', '1'
    UNION ALL SELECT 227412, 31730, 'lair_wave_size', '1'
    UNION ALL SELECT 227413, 31730, 'lair_passive_waves', '3'
    UNION ALL SELECT 227414, 31730, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 227415, 31730, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 227416, 31730, 'lair_sight', '16'
    UNION ALL SELECT 227417, 31730, 'creature_xp', '0'
    UNION ALL SELECT 227418, 31730, 'creature_health', '1000'
    UNION ALL SELECT 227419, 31730, 'creature_strength', '1000'
    UNION ALL SELECT 227420, 31730, 'creature_constitution', '1000'
    UNION ALL SELECT 227421, 31731, 'lair_cell', '7955574'
    UNION ALL SELECT 227422, 31731, 'lair_slot_positions', '51.5,-16.0,69.3;49.5,-16.0,69.3'
    UNION ALL SELECT 227423, 31731, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 227424, 31731, 'lair_fix_position', '1'
    UNION ALL SELECT 227425, 31731, 'lair_invisible', '1'
    UNION ALL SELECT 227426, 31731, 'lair_wave_size', '2'
    UNION ALL SELECT 227427, 31731, 'lair_passive_waves', '3'
    UNION ALL SELECT 227428, 31731, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 227429, 31731, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 227430, 31731, 'lair_sight', '16'
    UNION ALL SELECT 227431, 31731, 'creature_xp', '0'
    UNION ALL SELECT 227432, 31731, 'creature_health', '1000'
    UNION ALL SELECT 227433, 31731, 'creature_strength', '1000'
    UNION ALL SELECT 227434, 31731, 'creature_constitution', '1000'
    UNION ALL SELECT 227435, 31732, 'lair_cell', '7955574'
    UNION ALL SELECT 227436, 31732, 'lair_slot_positions', '38.5,-16.0,78.3;36.5,-16.0,79.3'
    UNION ALL SELECT 227437, 31732, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 227438, 31732, 'lair_fix_position', '1'
    UNION ALL SELECT 227439, 31732, 'lair_invisible', '1'
    UNION ALL SELECT 227440, 31732, 'lair_wave_size', '2'
    UNION ALL SELECT 227441, 31732, 'lair_passive_waves', '3'
    UNION ALL SELECT 227442, 31732, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 227443, 31732, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 227444, 31732, 'lair_sight', '16'
    UNION ALL SELECT 227445, 31732, 'creature_xp', '0'
    UNION ALL SELECT 227446, 31732, 'creature_health', '1000'
    UNION ALL SELECT 227447, 31732, 'creature_strength', '1000'
    UNION ALL SELECT 227448, 31732, 'creature_constitution', '1000'
    UNION ALL SELECT 227449, 31733, 'lair_cell', '7955575'
    UNION ALL SELECT 227450, 31733, 'lair_slot_positions', '-33.2,-14.0,84.0;-35.2,-14.0,84.0;-33.2,-14.0,82.0'
    UNION ALL SELECT 227451, 31733, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 227452, 31733, 'lair_fix_position', '1'
    UNION ALL SELECT 227453, 31733, 'lair_invisible', '1'
    UNION ALL SELECT 227454, 31733, 'lair_wave_size', '3'
    UNION ALL SELECT 227455, 31733, 'lair_passive_waves', '3'
    UNION ALL SELECT 227456, 31733, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 227457, 31733, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 227458, 31733, 'lair_sight', '16'
    UNION ALL SELECT 227459, 31733, 'creature_xp', '0'
    UNION ALL SELECT 227460, 31733, 'creature_health', '1000'
    UNION ALL SELECT 227461, 31733, 'creature_strength', '1000'
    UNION ALL SELECT 227462, 31733, 'creature_constitution', '1000'
    UNION ALL SELECT 227463, 31734, 'lair_cell', '7955576'
    UNION ALL SELECT 227464, 31734, 'lair_slot_positions', '2.7,-11.8,18.0;2.7,-10.1,16.0'
    UNION ALL SELECT 227465, 31734, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 227466, 31734, 'lair_fix_position', '1'
    UNION ALL SELECT 227467, 31734, 'lair_invisible', '1'
    UNION ALL SELECT 227468, 31734, 'lair_wave_size', '2'
    UNION ALL SELECT 227469, 31734, 'lair_passive_waves', '3'
    UNION ALL SELECT 227470, 31734, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 227471, 31734, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 227472, 31734, 'lair_sight', '16'
    UNION ALL SELECT 227473, 31734, 'creature_xp', '0'
    UNION ALL SELECT 227474, 31734, 'creature_health', '1000'
    UNION ALL SELECT 227475, 31734, 'creature_strength', '1000'
    UNION ALL SELECT 227476, 31734, 'creature_constitution', '1000'
    UNION ALL SELECT 227477, 31735, 'lair_cell', '6075872'
    UNION ALL SELECT 227478, 31735, 'lair_slot_positions', '0.6,0.2,3.5;2.6,0.2,2.5'
    UNION ALL SELECT 227479, 31735, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 227480, 31735, 'lair_fix_position', '1'
    UNION ALL SELECT 227481, 31735, 'lair_invisible', '1'
    UNION ALL SELECT 227482, 31735, 'lair_wave_size', '2'
    UNION ALL SELECT 227483, 31735, 'lair_passive_waves', '3'
    UNION ALL SELECT 227484, 31735, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 227485, 31735, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 227486, 31735, 'lair_sight', '16'
    UNION ALL SELECT 227487, 31735, 'creature_xp', '0'
    UNION ALL SELECT 227488, 31735, 'creature_health', '1000'
    UNION ALL SELECT 227489, 31735, 'creature_strength', '1000'
    UNION ALL SELECT 227490, 31735, 'creature_constitution', '1000'
    UNION ALL SELECT 227491, 31736, 'lair_cell', '6075873'
    UNION ALL SELECT 227492, 31736, 'lair_slot_positions', '-2.5,0.2,-4.0'
    UNION ALL SELECT 227493, 31736, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 227494, 31736, 'lair_fix_position', '1'
    UNION ALL SELECT 227495, 31736, 'lair_invisible', '1'
    UNION ALL SELECT 227496, 31736, 'lair_wave_size', '1'
    UNION ALL SELECT 227497, 31736, 'lair_passive_waves', '3'
    UNION ALL SELECT 227498, 31736, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 227499, 31736, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 227500, 31736, 'lair_sight', '16'
    UNION ALL SELECT 227501, 31736, 'creature_xp', '0'
    UNION ALL SELECT 227502, 31736, 'creature_health', '1000'
    UNION ALL SELECT 227503, 31736, 'creature_strength', '1000'
    UNION ALL SELECT 227504, 31736, 'creature_constitution', '1000'
    UNION ALL SELECT 227505, 31737, 'lair_cell', '6075874'
    UNION ALL SELECT 227506, 31737, 'lair_slot_positions', '4.0,-6.8,4.0;2.0,-6.1,5.0'
    UNION ALL SELECT 227507, 31737, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 227508, 31737, 'lair_fix_position', '1'
    UNION ALL SELECT 227509, 31737, 'lair_invisible', '1'
    UNION ALL SELECT 227510, 31737, 'lair_wave_size', '2'
    UNION ALL SELECT 227511, 31737, 'lair_passive_waves', '3'
    UNION ALL SELECT 227512, 31737, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 227513, 31737, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 227514, 31737, 'lair_sight', '16'
    UNION ALL SELECT 227515, 31737, 'creature_xp', '0'
    UNION ALL SELECT 227516, 31737, 'creature_health', '1000'
    UNION ALL SELECT 227517, 31737, 'creature_strength', '1000'
    UNION ALL SELECT 227518, 31737, 'creature_constitution', '1000'
    UNION ALL SELECT 227519, 31738, 'lair_cell', '6075875'
    UNION ALL SELECT 227520, 31738, 'lair_slot_positions', '3.5,-6.8,-1.2;3.5,-6.8,-3.2'
    UNION ALL SELECT 227521, 31738, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 227522, 31738, 'lair_fix_position', '1'
    UNION ALL SELECT 227523, 31738, 'lair_invisible', '1'
    UNION ALL SELECT 227524, 31738, 'lair_wave_size', '2'
    UNION ALL SELECT 227525, 31738, 'lair_passive_waves', '3'
    UNION ALL SELECT 227526, 31738, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 227527, 31738, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 227528, 31738, 'lair_sight', '16'
    UNION ALL SELECT 227529, 31738, 'creature_xp', '0'
    UNION ALL SELECT 227530, 31738, 'creature_health', '1000'
    UNION ALL SELECT 227531, 31738, 'creature_strength', '1000'
    UNION ALL SELECT 227532, 31738, 'creature_constitution', '1000'
    UNION ALL SELECT 227533, 31739, 'lair_cell', '6075876'
    UNION ALL SELECT 227534, 31739, 'lair_slot_positions', '-3.0,-13.8,-17.0;-3.0,-13.8,-19.0'
    UNION ALL SELECT 227535, 31739, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 227536, 31739, 'lair_fix_position', '1'
    UNION ALL SELECT 227537, 31739, 'lair_invisible', '1'
    UNION ALL SELECT 227538, 31739, 'lair_wave_size', '2'
    UNION ALL SELECT 227539, 31739, 'lair_passive_waves', '3'
    UNION ALL SELECT 227540, 31739, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 227541, 31739, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 227542, 31739, 'lair_sight', '16'
    UNION ALL SELECT 227543, 31739, 'creature_xp', '0'
    UNION ALL SELECT 227544, 31739, 'creature_health', '1000'
    UNION ALL SELECT 227545, 31739, 'creature_strength', '1000'
    UNION ALL SELECT 227546, 31739, 'creature_constitution', '1000'
    UNION ALL SELECT 227547, 31740, 'lair_cell', '6075877'
    UNION ALL SELECT 227548, 31740, 'lair_slot_positions', '-1.5,-13.7,-1.5;-1.5,-13.7,0.5'
    UNION ALL SELECT 227549, 31740, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 227550, 31740, 'lair_fix_position', '1'
    UNION ALL SELECT 227551, 31740, 'lair_invisible', '1'
    UNION ALL SELECT 227552, 31740, 'lair_wave_size', '2'
    UNION ALL SELECT 227553, 31740, 'lair_passive_waves', '3'
    UNION ALL SELECT 227554, 31740, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 227555, 31740, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 227556, 31740, 'lair_sight', '16'
    UNION ALL SELECT 227557, 31740, 'creature_xp', '0'
    UNION ALL SELECT 227558, 31740, 'creature_health', '1000'
    UNION ALL SELECT 227559, 31740, 'creature_strength', '1000'
    UNION ALL SELECT 227560, 31740, 'creature_constitution', '1000'
    UNION ALL SELECT 227561, 31741, 'lair_cell', '6075877'
    UNION ALL SELECT 227562, 31741, 'lair_slot_positions', '-4.5,-13.7,-11.5;-3.5,-13.7,-9.5'
    UNION ALL SELECT 227563, 31741, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 227564, 31741, 'lair_fix_position', '1'
    UNION ALL SELECT 227565, 31741, 'lair_invisible', '1'
    UNION ALL SELECT 227566, 31741, 'lair_wave_size', '2'
    UNION ALL SELECT 227567, 31741, 'lair_passive_waves', '3'
    UNION ALL SELECT 227568, 31741, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 227569, 31741, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 227570, 31741, 'lair_sight', '16'
    UNION ALL SELECT 227571, 31741, 'creature_xp', '0'
    UNION ALL SELECT 227572, 31741, 'creature_health', '1000'
    UNION ALL SELECT 227573, 31741, 'creature_strength', '1000'
    UNION ALL SELECT 227574, 31741, 'creature_constitution', '1000'
    UNION ALL SELECT 227575, 31742, 'lair_cell', '6075878'
    UNION ALL SELECT 227576, 31742, 'lair_slot_positions', '-5.5,-13.8,11.2;-3.5,-13.8,11.2'
    UNION ALL SELECT 227577, 31742, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 227578, 31742, 'lair_fix_position', '1'
    UNION ALL SELECT 227579, 31742, 'lair_invisible', '1'
    UNION ALL SELECT 227580, 31742, 'lair_wave_size', '2'
    UNION ALL SELECT 227581, 31742, 'lair_passive_waves', '3'
    UNION ALL SELECT 227582, 31742, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 227583, 31742, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 227584, 31742, 'lair_sight', '16'
    UNION ALL SELECT 227585, 31742, 'creature_xp', '0'
    UNION ALL SELECT 227586, 31742, 'creature_health', '1000'
    UNION ALL SELECT 227587, 31742, 'creature_strength', '1000'
    UNION ALL SELECT 227588, 31742, 'creature_constitution', '1000'
    UNION ALL SELECT 227589, 31743, 'lair_cell', '6075878'
    UNION ALL SELECT 227590, 31743, 'lair_slot_positions', '9.5,-13.8,12.2;7.5,-13.8,12.2'
    UNION ALL SELECT 227591, 31743, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 227592, 31743, 'lair_fix_position', '1'
    UNION ALL SELECT 227593, 31743, 'lair_invisible', '1'
    UNION ALL SELECT 227594, 31743, 'lair_wave_size', '2'
    UNION ALL SELECT 227595, 31743, 'lair_passive_waves', '3'
    UNION ALL SELECT 227596, 31743, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 227597, 31743, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 227598, 31743, 'lair_sight', '16'
    UNION ALL SELECT 227599, 31743, 'creature_xp', '0'
    UNION ALL SELECT 227600, 31743, 'creature_health', '1000'
    UNION ALL SELECT 227601, 31743, 'creature_strength', '1000'
    UNION ALL SELECT 227602, 31743, 'creature_constitution', '1000'
    UNION ALL SELECT 227603, 31744, 'lair_cell', '6075879'
    UNION ALL SELECT 227604, 31744, 'lair_slot_positions', '15.8,-13.8,12.8;17.8,-13.8,12.8'
    UNION ALL SELECT 227605, 31744, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 227606, 31744, 'lair_fix_position', '1'
    UNION ALL SELECT 227607, 31744, 'lair_invisible', '1'
    UNION ALL SELECT 227608, 31744, 'lair_wave_size', '2'
    UNION ALL SELECT 227609, 31744, 'lair_passive_waves', '3'
    UNION ALL SELECT 227610, 31744, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 227611, 31744, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 227612, 31744, 'lair_sight', '16'
    UNION ALL SELECT 227613, 31744, 'creature_xp', '0'
    UNION ALL SELECT 227614, 31744, 'creature_health', '1000'
    UNION ALL SELECT 227615, 31744, 'creature_strength', '1000'
    UNION ALL SELECT 227616, 31744, 'creature_constitution', '1000'
    UNION ALL SELECT 227617, 31745, 'lair_cell', '6075879'
    UNION ALL SELECT 227618, 31745, 'lair_slot_positions', '14.8,-13.8,-1.2;13.8,-13.8,0.8'
    UNION ALL SELECT 227619, 31745, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 227620, 31745, 'lair_fix_position', '1'
    UNION ALL SELECT 227621, 31745, 'lair_invisible', '1'
    UNION ALL SELECT 227622, 31745, 'lair_wave_size', '2'
    UNION ALL SELECT 227623, 31745, 'lair_passive_waves', '3'
    UNION ALL SELECT 227624, 31745, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 227625, 31745, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 227626, 31745, 'lair_sight', '16'
    UNION ALL SELECT 227627, 31745, 'creature_xp', '0'
    UNION ALL SELECT 227628, 31745, 'creature_health', '1000'
    UNION ALL SELECT 227629, 31745, 'creature_strength', '1000'
    UNION ALL SELECT 227630, 31745, 'creature_constitution', '1000'
    UNION ALL SELECT 227631, 31746, 'lair_cell', '6075880'
    UNION ALL SELECT 227632, 31746, 'lair_slot_positions', '16.8,-13.8,-16.5'
    UNION ALL SELECT 227633, 31746, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 227634, 31746, 'lair_fix_position', '1'
    UNION ALL SELECT 227635, 31746, 'lair_invisible', '1'
    UNION ALL SELECT 227636, 31746, 'lair_wave_size', '1'
    UNION ALL SELECT 227637, 31746, 'lair_passive_waves', '3'
    UNION ALL SELECT 227638, 31746, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 227639, 31746, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 227640, 31746, 'lair_sight', '16'
    UNION ALL SELECT 227641, 31746, 'creature_xp', '0'
    UNION ALL SELECT 227642, 31746, 'creature_health', '1000'
    UNION ALL SELECT 227643, 31746, 'creature_strength', '1000'
    UNION ALL SELECT 227644, 31746, 'creature_constitution', '1000'
    UNION ALL SELECT 227645, 31747, 'lair_cell', '6075880'
    UNION ALL SELECT 227646, 31747, 'lair_slot_positions', '15.8,-13.8,-5.5'
    UNION ALL SELECT 227647, 31747, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 227648, 31747, 'lair_fix_position', '1'
    UNION ALL SELECT 227649, 31747, 'lair_invisible', '1'
    UNION ALL SELECT 227650, 31747, 'lair_wave_size', '1'
    UNION ALL SELECT 227651, 31747, 'lair_passive_waves', '3'
    UNION ALL SELECT 227652, 31747, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 227653, 31747, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 227654, 31747, 'lair_sight', '16'
    UNION ALL SELECT 227655, 31747, 'creature_xp', '0'
    UNION ALL SELECT 227656, 31747, 'creature_health', '1000'
    UNION ALL SELECT 227657, 31747, 'creature_strength', '1000'
    UNION ALL SELECT 227658, 31747, 'creature_constitution', '1000'
    UNION ALL SELECT 227659, 31748, 'lair_cell', '6075880'
    UNION ALL SELECT 227660, 31748, 'lair_slot_positions', '13.8,-13.8,-11.5'
    UNION ALL SELECT 227661, 31748, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 227662, 31748, 'lair_fix_position', '1'
    UNION ALL SELECT 227663, 31748, 'lair_invisible', '1'
    UNION ALL SELECT 227664, 31748, 'lair_wave_size', '1'
    UNION ALL SELECT 227665, 31748, 'lair_passive_waves', '3'
    UNION ALL SELECT 227666, 31748, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 227667, 31748, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 227668, 31748, 'lair_sight', '16'
    UNION ALL SELECT 227669, 31748, 'creature_xp', '0'
    UNION ALL SELECT 227670, 31748, 'creature_health', '1000'
    UNION ALL SELECT 227671, 31748, 'creature_strength', '1000'
    UNION ALL SELECT 227672, 31748, 'creature_constitution', '1000'
    UNION ALL SELECT 227673, 31749, 'lair_cell', '6075880'
    UNION ALL SELECT 227674, 31749, 'lair_slot_positions', '18.8,-11.5,-20.5'
    UNION ALL SELECT 227675, 31749, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 227676, 31749, 'lair_fix_position', '1'
    UNION ALL SELECT 227677, 31749, 'lair_invisible', '1'
    UNION ALL SELECT 227678, 31749, 'lair_wave_size', '1'
    UNION ALL SELECT 227679, 31749, 'lair_passive_waves', '3'
    UNION ALL SELECT 227680, 31749, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 227681, 31749, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 227682, 31749, 'lair_sight', '16'
    UNION ALL SELECT 227683, 31749, 'creature_xp', '0'
    UNION ALL SELECT 227684, 31749, 'creature_health', '1000'
    UNION ALL SELECT 227685, 31749, 'creature_strength', '1000'
    UNION ALL SELECT 227686, 31749, 'creature_constitution', '1000'
    UNION ALL SELECT 227687, 31750, 'lair_cell', '4795358'
    UNION ALL SELECT 227688, 31750, 'lair_slot_positions', '-3.2,0.2,2.5'
    UNION ALL SELECT 227689, 31750, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 227690, 31750, 'lair_fix_position', '1'
    UNION ALL SELECT 227691, 31750, 'lair_invisible', '1'
    UNION ALL SELECT 227692, 31750, 'lair_wave_size', '1'
    UNION ALL SELECT 227693, 31750, 'lair_passive_waves', '3'
    UNION ALL SELECT 227694, 31750, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 227695, 31750, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 227696, 31750, 'lair_sight', '16'
    UNION ALL SELECT 227697, 31750, 'creature_xp', '0'
    UNION ALL SELECT 227698, 31750, 'creature_health', '1000'
    UNION ALL SELECT 227699, 31750, 'creature_strength', '1000'
    UNION ALL SELECT 227700, 31750, 'creature_constitution', '1000'
    UNION ALL SELECT 227701, 31751, 'lair_cell', '4795359'
    UNION ALL SELECT 227702, 31751, 'lair_slot_positions', '2.2,0.2,-4.0;4.2,0.2,-3.0'
    UNION ALL SELECT 227703, 31751, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 227704, 31751, 'lair_fix_position', '1'
    UNION ALL SELECT 227705, 31751, 'lair_invisible', '1'
    UNION ALL SELECT 227706, 31751, 'lair_wave_size', '2'
    UNION ALL SELECT 227707, 31751, 'lair_passive_waves', '3'
    UNION ALL SELECT 227708, 31751, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 227709, 31751, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 227710, 31751, 'lair_sight', '16'
    UNION ALL SELECT 227711, 31751, 'creature_xp', '0'
    UNION ALL SELECT 227712, 31751, 'creature_health', '1000'
    UNION ALL SELECT 227713, 31751, 'creature_strength', '1000'
    UNION ALL SELECT 227714, 31751, 'creature_constitution', '1000'
    UNION ALL SELECT 227715, 31752, 'lair_cell', '4795360'
    UNION ALL SELECT 227716, 31752, 'lair_slot_positions', '3.0,-3.2,4.0'
    UNION ALL SELECT 227717, 31752, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 227718, 31752, 'lair_fix_position', '1'
    UNION ALL SELECT 227719, 31752, 'lair_invisible', '1'
    UNION ALL SELECT 227720, 31752, 'lair_wave_size', '1'
    UNION ALL SELECT 227721, 31752, 'lair_passive_waves', '3'
    UNION ALL SELECT 227722, 31752, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 227723, 31752, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 227724, 31752, 'lair_sight', '16'
    UNION ALL SELECT 227725, 31752, 'creature_xp', '0'
    UNION ALL SELECT 227726, 31752, 'creature_health', '1000'
    UNION ALL SELECT 227727, 31752, 'creature_strength', '1000'
    UNION ALL SELECT 227728, 31752, 'creature_constitution', '1000'
    UNION ALL SELECT 227729, 31753, 'lair_cell', '4795361'
    UNION ALL SELECT 227730, 31753, 'lair_slot_positions', '-4.0,-6.8,-3.2;-4.0,-6.8,-0.2'
    UNION ALL SELECT 227731, 31753, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 227732, 31753, 'lair_fix_position', '1'
    UNION ALL SELECT 227733, 31753, 'lair_invisible', '1'
    UNION ALL SELECT 227734, 31753, 'lair_wave_size', '2'
    UNION ALL SELECT 227735, 31753, 'lair_passive_waves', '3'
    UNION ALL SELECT 227736, 31753, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 227737, 31753, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 227738, 31753, 'lair_sight', '16'
    UNION ALL SELECT 227739, 31753, 'creature_xp', '0'
    UNION ALL SELECT 227740, 31753, 'creature_health', '1000'
    UNION ALL SELECT 227741, 31753, 'creature_strength', '1000'
    UNION ALL SELECT 227742, 31753, 'creature_constitution', '1000'
    UNION ALL SELECT 227743, 31754, 'lair_cell', '4795362'
    UNION ALL SELECT 227744, 31754, 'lair_slot_positions', '6.5,-6.8,-14.2;3.5,-6.8,-14.2'
    UNION ALL SELECT 227745, 31754, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 227746, 31754, 'lair_fix_position', '1'
    UNION ALL SELECT 227747, 31754, 'lair_invisible', '1'
    UNION ALL SELECT 227748, 31754, 'lair_wave_size', '2'
    UNION ALL SELECT 227749, 31754, 'lair_passive_waves', '3'
    UNION ALL SELECT 227750, 31754, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 227751, 31754, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 227752, 31754, 'lair_sight', '16'
    UNION ALL SELECT 227753, 31754, 'creature_xp', '0'
    UNION ALL SELECT 227754, 31754, 'creature_health', '1000'
    UNION ALL SELECT 227755, 31754, 'creature_strength', '1000'
    UNION ALL SELECT 227756, 31754, 'creature_constitution', '1000'
    UNION ALL SELECT 227757, 31755, 'lair_cell', '4795362'
    UNION ALL SELECT 227758, 31755, 'lair_slot_positions', '-5.5,-6.8,-15.2'
    UNION ALL SELECT 227759, 31755, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 227760, 31755, 'lair_fix_position', '1'
    UNION ALL SELECT 227761, 31755, 'lair_invisible', '1'
    UNION ALL SELECT 227762, 31755, 'lair_wave_size', '1'
    UNION ALL SELECT 227763, 31755, 'lair_passive_waves', '3'
    UNION ALL SELECT 227764, 31755, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 227765, 31755, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 227766, 31755, 'lair_sight', '16'
    UNION ALL SELECT 227767, 31755, 'creature_xp', '0'
    UNION ALL SELECT 227768, 31755, 'creature_health', '1000'
    UNION ALL SELECT 227769, 31755, 'creature_strength', '1000'
    UNION ALL SELECT 227770, 31755, 'creature_constitution', '1000'
    UNION ALL SELECT 227771, 31756, 'lair_cell', '4795363'
    UNION ALL SELECT 227772, 31756, 'lair_slot_positions', '6.5,-6.8,-4.2'
    UNION ALL SELECT 227773, 31756, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 227774, 31756, 'lair_fix_position', '1'
    UNION ALL SELECT 227775, 31756, 'lair_invisible', '1'
    UNION ALL SELECT 227776, 31756, 'lair_wave_size', '1'
    UNION ALL SELECT 227777, 31756, 'lair_passive_waves', '3'
    UNION ALL SELECT 227778, 31756, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 227779, 31756, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 227780, 31756, 'lair_sight', '16'
    UNION ALL SELECT 227781, 31756, 'creature_xp', '0'
    UNION ALL SELECT 227782, 31756, 'creature_health', '1000'
    UNION ALL SELECT 227783, 31756, 'creature_strength', '1000'
    UNION ALL SELECT 227784, 31756, 'creature_constitution', '1000'
    UNION ALL SELECT 227785, 31757, 'lair_cell', '4795364'
    UNION ALL SELECT 227786, 31757, 'lair_slot_positions', '5.0,-10.2,7.0;6.0,-8.5,4.0'
    UNION ALL SELECT 227787, 31757, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 227788, 31757, 'lair_fix_position', '1'
    UNION ALL SELECT 227789, 31757, 'lair_invisible', '1'
    UNION ALL SELECT 227790, 31757, 'lair_wave_size', '2'
    UNION ALL SELECT 227791, 31757, 'lair_passive_waves', '3'
    UNION ALL SELECT 227792, 31757, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 227793, 31757, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 227794, 31757, 'lair_sight', '16'
    UNION ALL SELECT 227795, 31757, 'creature_xp', '0'
    UNION ALL SELECT 227796, 31757, 'creature_health', '1000'
    UNION ALL SELECT 227797, 31757, 'creature_strength', '1000'
    UNION ALL SELECT 227798, 31757, 'creature_constitution', '1000'
    UNION ALL SELECT 227799, 31758, 'lair_cell', '4795365'
    UNION ALL SELECT 227800, 31758, 'lair_slot_positions', '0.5,-13.7,-4.5'
    UNION ALL SELECT 227801, 31758, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 227802, 31758, 'lair_fix_position', '1'
    UNION ALL SELECT 227803, 31758, 'lair_invisible', '1'
    UNION ALL SELECT 227804, 31758, 'lair_wave_size', '1'
    UNION ALL SELECT 227805, 31758, 'lair_passive_waves', '3'
    UNION ALL SELECT 227806, 31758, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 227807, 31758, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 227808, 31758, 'lair_sight', '16'
    UNION ALL SELECT 227809, 31758, 'creature_xp', '0'
    UNION ALL SELECT 227810, 31758, 'creature_health', '1000'
    UNION ALL SELECT 227811, 31758, 'creature_strength', '1000'
    UNION ALL SELECT 227812, 31758, 'creature_constitution', '1000'
    UNION ALL SELECT 227813, 31759, 'lair_cell', '4795365'
    UNION ALL SELECT 227814, 31759, 'lair_slot_positions', '-6.5,-13.8,-13.5'
    UNION ALL SELECT 227815, 31759, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 227816, 31759, 'lair_fix_position', '1'
    UNION ALL SELECT 227817, 31759, 'lair_invisible', '1'
    UNION ALL SELECT 227818, 31759, 'lair_wave_size', '1'
    UNION ALL SELECT 227819, 31759, 'lair_passive_waves', '3'
    UNION ALL SELECT 227820, 31759, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 227821, 31759, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 227822, 31759, 'lair_sight', '16'
    UNION ALL SELECT 227823, 31759, 'creature_xp', '0'
    UNION ALL SELECT 227824, 31759, 'creature_health', '1000'
    UNION ALL SELECT 227825, 31759, 'creature_strength', '1000'
    UNION ALL SELECT 227826, 31759, 'creature_constitution', '1000'
    UNION ALL SELECT 227827, 31760, 'lair_cell', '5625517'
    UNION ALL SELECT 227828, 31760, 'lair_slot_positions', '10.9,-15.7,-27.3;9.9,-15.5,-24.3'
    UNION ALL SELECT 227829, 31760, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 227830, 31760, 'lair_fix_position', '1'
    UNION ALL SELECT 227831, 31760, 'lair_invisible', '1'
    UNION ALL SELECT 227832, 31760, 'lair_wave_size', '2'
    UNION ALL SELECT 227833, 31760, 'lair_passive_waves', '3'
    UNION ALL SELECT 227834, 31760, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 227835, 31760, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 227836, 31760, 'lair_sight', '16'
    UNION ALL SELECT 227837, 31760, 'creature_xp', '0'
    UNION ALL SELECT 227838, 31760, 'creature_health', '1000'
    UNION ALL SELECT 227839, 31760, 'creature_strength', '1000'
    UNION ALL SELECT 227840, 31760, 'creature_constitution', '1000'
    UNION ALL SELECT 227841, 31761, 'lair_cell', '5625518'
    UNION ALL SELECT 227842, 31761, 'lair_slot_positions', '19.8,-35.0,-64.0'
    UNION ALL SELECT 227843, 31761, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 227844, 31761, 'lair_fix_position', '1'
    UNION ALL SELECT 227845, 31761, 'lair_invisible', '1'
    UNION ALL SELECT 227846, 31761, 'lair_wave_size', '1'
    UNION ALL SELECT 227847, 31761, 'lair_passive_waves', '3'
    UNION ALL SELECT 227848, 31761, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 227849, 31761, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 227850, 31761, 'lair_sight', '16'
    UNION ALL SELECT 227851, 31761, 'creature_xp', '0'
    UNION ALL SELECT 227852, 31761, 'creature_health', '1000'
    UNION ALL SELECT 227853, 31761, 'creature_strength', '1000'
    UNION ALL SELECT 227854, 31761, 'creature_constitution', '1000'
    UNION ALL SELECT 227855, 31762, 'lair_cell', '5625519'
    UNION ALL SELECT 227856, 31762, 'lair_slot_positions', '48.5,-38.1,-62.1;46.5,-38.3,-60.1'
    UNION ALL SELECT 227857, 31762, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 227858, 31762, 'lair_fix_position', '1'
    UNION ALL SELECT 227859, 31762, 'lair_invisible', '1'
    UNION ALL SELECT 227860, 31762, 'lair_wave_size', '2'
    UNION ALL SELECT 227861, 31762, 'lair_passive_waves', '3'
    UNION ALL SELECT 227862, 31762, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 227863, 31762, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 227864, 31762, 'lair_sight', '16'
    UNION ALL SELECT 227865, 31762, 'creature_xp', '0'
    UNION ALL SELECT 227866, 31762, 'creature_health', '1000'
    UNION ALL SELECT 227867, 31762, 'creature_strength', '1000'
    UNION ALL SELECT 227868, 31762, 'creature_constitution', '1000'
    UNION ALL SELECT 227869, 31763, 'lair_cell', '5625519'
    UNION ALL SELECT 227870, 31763, 'lair_slot_positions', '19.5,-38.1,-105.1;20.5,-37.7,-102.1'
    UNION ALL SELECT 227871, 31763, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 227872, 31763, 'lair_fix_position', '1'
    UNION ALL SELECT 227873, 31763, 'lair_invisible', '1'
    UNION ALL SELECT 227874, 31763, 'lair_wave_size', '2'
    UNION ALL SELECT 227875, 31763, 'lair_passive_waves', '3'
    UNION ALL SELECT 227876, 31763, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 227877, 31763, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 227878, 31763, 'lair_sight', '16'
    UNION ALL SELECT 227879, 31763, 'creature_xp', '0'
    UNION ALL SELECT 227880, 31763, 'creature_health', '1000'
    UNION ALL SELECT 227881, 31763, 'creature_strength', '1000'
    UNION ALL SELECT 227882, 31763, 'creature_constitution', '1000'
    UNION ALL SELECT 227883, 31764, 'lair_cell', '5625520'
    UNION ALL SELECT 227884, 31764, 'lair_slot_positions', '68.1,-39.6,-129.8'
    UNION ALL SELECT 227885, 31764, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 227886, 31764, 'lair_fix_position', '1'
    UNION ALL SELECT 227887, 31764, 'lair_invisible', '1'
    UNION ALL SELECT 227888, 31764, 'lair_wave_size', '1'
    UNION ALL SELECT 227889, 31764, 'lair_passive_waves', '3'
    UNION ALL SELECT 227890, 31764, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 227891, 31764, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 227892, 31764, 'lair_sight', '16'
    UNION ALL SELECT 227893, 31764, 'creature_xp', '0'
    UNION ALL SELECT 227894, 31764, 'creature_health', '1000'
    UNION ALL SELECT 227895, 31764, 'creature_strength', '1000'
    UNION ALL SELECT 227896, 31764, 'creature_constitution', '1000'
    UNION ALL SELECT 227897, 31765, 'lair_cell', '5625520'
    UNION ALL SELECT 227898, 31765, 'lair_slot_positions', '-9.9,-37.6,-147.8;-11.9,-36.9,-145.8'
    UNION ALL SELECT 227899, 31765, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 227900, 31765, 'lair_fix_position', '1'
    UNION ALL SELECT 227901, 31765, 'lair_invisible', '1'
    UNION ALL SELECT 227902, 31765, 'lair_wave_size', '2'
    UNION ALL SELECT 227903, 31765, 'lair_passive_waves', '3'
    UNION ALL SELECT 227904, 31765, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 227905, 31765, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 227906, 31765, 'lair_sight', '16'
    UNION ALL SELECT 227907, 31765, 'creature_xp', '0'
    UNION ALL SELECT 227908, 31765, 'creature_health', '1000'
    UNION ALL SELECT 227909, 31765, 'creature_strength', '1000'
    UNION ALL SELECT 227910, 31765, 'creature_constitution', '1000'
    UNION ALL SELECT 227911, 31766, 'lair_cell', '5625520'
    UNION ALL SELECT 227912, 31766, 'lair_slot_positions', '45.1,-48.5,-184.8;42.1,-48.9,-185.8'
    UNION ALL SELECT 227913, 31766, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 227914, 31766, 'lair_fix_position', '1'
    UNION ALL SELECT 227915, 31766, 'lair_invisible', '1'
    UNION ALL SELECT 227916, 31766, 'lair_wave_size', '2'
    UNION ALL SELECT 227917, 31766, 'lair_passive_waves', '3'
    UNION ALL SELECT 227918, 31766, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 227919, 31766, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 227920, 31766, 'lair_sight', '16'
    UNION ALL SELECT 227921, 31766, 'creature_xp', '0'
    UNION ALL SELECT 227922, 31766, 'creature_health', '1000'
    UNION ALL SELECT 227923, 31766, 'creature_strength', '1000'
    UNION ALL SELECT 227924, 31766, 'creature_constitution', '1000'
    UNION ALL SELECT 227925, 31767, 'lair_cell', '5625520'
    UNION ALL SELECT 227926, 31767, 'lair_slot_positions', '27.1,-38.0,-113.8'
    UNION ALL SELECT 227927, 31767, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 227928, 31767, 'lair_fix_position', '1'
    UNION ALL SELECT 227929, 31767, 'lair_invisible', '1'
    UNION ALL SELECT 227930, 31767, 'lair_wave_size', '1'
    UNION ALL SELECT 227931, 31767, 'lair_passive_waves', '3'
    UNION ALL SELECT 227932, 31767, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 227933, 31767, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 227934, 31767, 'lair_sight', '16'
    UNION ALL SELECT 227935, 31767, 'creature_xp', '0'
    UNION ALL SELECT 227936, 31767, 'creature_health', '1000'
    UNION ALL SELECT 227937, 31767, 'creature_strength', '1000'
    UNION ALL SELECT 227938, 31767, 'creature_constitution', '1000'
    UNION ALL SELECT 227939, 31768, 'lair_cell', '5625521'
    UNION ALL SELECT 227940, 31768, 'lair_slot_positions', '-14.5,-56.1,-180.3;-12.5,-56.1,-182.3'
    UNION ALL SELECT 227941, 31768, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 227942, 31768, 'lair_fix_position', '1'
    UNION ALL SELECT 227943, 31768, 'lair_invisible', '1'
    UNION ALL SELECT 227944, 31768, 'lair_wave_size', '2'
    UNION ALL SELECT 227945, 31768, 'lair_passive_waves', '3'
    UNION ALL SELECT 227946, 31768, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 227947, 31768, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 227948, 31768, 'lair_sight', '16'
    UNION ALL SELECT 227949, 31768, 'creature_xp', '0'
    UNION ALL SELECT 227950, 31768, 'creature_health', '1000'
    UNION ALL SELECT 227951, 31768, 'creature_strength', '1000'
    UNION ALL SELECT 227952, 31768, 'creature_constitution', '1000'
    UNION ALL SELECT 227953, 31769, 'lair_cell', '5625522'
    UNION ALL SELECT 227954, 31769, 'lair_slot_positions', '-20.5,-57.7,-240.5;-17.5,-57.6,-240.5'
    UNION ALL SELECT 227955, 31769, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 227956, 31769, 'lair_fix_position', '1'
    UNION ALL SELECT 227957, 31769, 'lair_invisible', '1'
    UNION ALL SELECT 227958, 31769, 'lair_wave_size', '2'
    UNION ALL SELECT 227959, 31769, 'lair_passive_waves', '3'
    UNION ALL SELECT 227960, 31769, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 227961, 31769, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 227962, 31769, 'lair_sight', '16'
    UNION ALL SELECT 227963, 31769, 'creature_xp', '0'
    UNION ALL SELECT 227964, 31769, 'creature_health', '1000'
    UNION ALL SELECT 227965, 31769, 'creature_strength', '1000'
    UNION ALL SELECT 227966, 31769, 'creature_constitution', '1000'
    UNION ALL SELECT 227967, 31770, 'lair_cell', '5625523'
    UNION ALL SELECT 227968, 31770, 'lair_slot_positions', '-66.0,-62.0,-171.8'
    UNION ALL SELECT 227969, 31770, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 227970, 31770, 'lair_fix_position', '1'
    UNION ALL SELECT 227971, 31770, 'lair_invisible', '1'
    UNION ALL SELECT 227972, 31770, 'lair_wave_size', '1'
    UNION ALL SELECT 227973, 31770, 'lair_passive_waves', '3'
    UNION ALL SELECT 227974, 31770, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 227975, 31770, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 227976, 31770, 'lair_sight', '16'
    UNION ALL SELECT 227977, 31770, 'creature_xp', '0'
    UNION ALL SELECT 227978, 31770, 'creature_health', '1000'
    UNION ALL SELECT 227979, 31770, 'creature_strength', '1000'
    UNION ALL SELECT 227980, 31770, 'creature_constitution', '1000'
    UNION ALL SELECT 227981, 31771, 'lair_cell', '5625523'
    UNION ALL SELECT 227982, 31771, 'lair_slot_positions', '-97.0,-61.5,-94.8;-99.0,-61.4,-96.8'
    UNION ALL SELECT 227983, 31771, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 227984, 31771, 'lair_fix_position', '1'
    UNION ALL SELECT 227985, 31771, 'lair_invisible', '1'
    UNION ALL SELECT 227986, 31771, 'lair_wave_size', '2'
    UNION ALL SELECT 227987, 31771, 'lair_passive_waves', '3'
    UNION ALL SELECT 227988, 31771, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 227989, 31771, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 227990, 31771, 'lair_sight', '16'
    UNION ALL SELECT 227991, 31771, 'creature_xp', '0'
    UNION ALL SELECT 227992, 31771, 'creature_health', '1000'
    UNION ALL SELECT 227993, 31771, 'creature_strength', '1000'
    UNION ALL SELECT 227994, 31771, 'creature_constitution', '1000'
    UNION ALL SELECT 227995, 31772, 'lair_cell', '5625523'
    UNION ALL SELECT 227996, 31772, 'lair_slot_positions', '-120.0,-61.8,-197.8;-122.0,-61.9,-195.8'
    UNION ALL SELECT 227997, 31772, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 227998, 31772, 'lair_fix_position', '1'
    UNION ALL SELECT 227999, 31772, 'lair_invisible', '1'
    UNION ALL SELECT 228000, 31772, 'lair_wave_size', '2'
    UNION ALL SELECT 228001, 31772, 'lair_passive_waves', '3'
    UNION ALL SELECT 228002, 31772, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 228003, 31772, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 228004, 31772, 'lair_sight', '16'
    UNION ALL SELECT 228005, 31772, 'creature_xp', '0'
    UNION ALL SELECT 228006, 31772, 'creature_health', '1000'
    UNION ALL SELECT 228007, 31772, 'creature_strength', '1000'
    UNION ALL SELECT 228008, 31772, 'creature_constitution', '1000'
    UNION ALL SELECT 228009, 31773, 'lair_cell', '5625523'
    UNION ALL SELECT 228010, 31773, 'lair_slot_positions', '-124.0,-61.9,-144.8'
    UNION ALL SELECT 228011, 31773, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 228012, 31773, 'lair_fix_position', '1'
    UNION ALL SELECT 228013, 31773, 'lair_invisible', '1'
    UNION ALL SELECT 228014, 31773, 'lair_wave_size', '1'
    UNION ALL SELECT 228015, 31773, 'lair_passive_waves', '3'
    UNION ALL SELECT 228016, 31773, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 228017, 31773, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 228018, 31773, 'lair_sight', '16'
    UNION ALL SELECT 228019, 31773, 'creature_xp', '0'
    UNION ALL SELECT 228020, 31773, 'creature_health', '1000'
    UNION ALL SELECT 228021, 31773, 'creature_strength', '1000'
    UNION ALL SELECT 228022, 31773, 'creature_constitution', '1000'
    UNION ALL SELECT 228023, 31774, 'lair_cell', '5625524'
    UNION ALL SELECT 228024, 31774, 'lair_slot_positions', '-30.5,-62.0,-103.3'
    UNION ALL SELECT 228025, 31774, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 228026, 31774, 'lair_fix_position', '1'
    UNION ALL SELECT 228027, 31774, 'lair_invisible', '1'
    UNION ALL SELECT 228028, 31774, 'lair_wave_size', '1'
    UNION ALL SELECT 228029, 31774, 'lair_passive_waves', '3'
    UNION ALL SELECT 228030, 31774, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 228031, 31774, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 228032, 31774, 'lair_sight', '16'
    UNION ALL SELECT 228033, 31774, 'creature_xp', '0'
    UNION ALL SELECT 228034, 31774, 'creature_health', '1000'
    UNION ALL SELECT 228035, 31774, 'creature_strength', '1000'
    UNION ALL SELECT 228036, 31774, 'creature_constitution', '1000'
    UNION ALL SELECT 228037, 31775, 'lair_cell', '5625524'
    UNION ALL SELECT 228038, 31775, 'lair_slot_positions', '-26.5,-62.6,-114.3;-24.5,-62.2,-112.3'
    UNION ALL SELECT 228039, 31775, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 228040, 31775, 'lair_fix_position', '1'
    UNION ALL SELECT 228041, 31775, 'lair_invisible', '1'
    UNION ALL SELECT 228042, 31775, 'lair_wave_size', '2'
    UNION ALL SELECT 228043, 31775, 'lair_passive_waves', '3'
    UNION ALL SELECT 228044, 31775, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 228045, 31775, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 228046, 31775, 'lair_sight', '16'
    UNION ALL SELECT 228047, 31775, 'creature_xp', '0'
    UNION ALL SELECT 228048, 31775, 'creature_health', '1000'
    UNION ALL SELECT 228049, 31775, 'creature_strength', '1000'
    UNION ALL SELECT 228050, 31775, 'creature_constitution', '1000'
    UNION ALL SELECT 228051, 31776, 'lair_cell', '5625525'
    UNION ALL SELECT 228052, 31776, 'lair_slot_positions', '-24.8,-71.7,-144.7;-22.8,-71.9,-146.7'
    UNION ALL SELECT 228053, 31776, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 228054, 31776, 'lair_fix_position', '1'
    UNION ALL SELECT 228055, 31776, 'lair_invisible', '1'
    UNION ALL SELECT 228056, 31776, 'lair_wave_size', '2'
    UNION ALL SELECT 228057, 31776, 'lair_passive_waves', '3'
    UNION ALL SELECT 228058, 31776, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 228059, 31776, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 228060, 31776, 'lair_sight', '16'
    UNION ALL SELECT 228061, 31776, 'creature_xp', '0'
    UNION ALL SELECT 228062, 31776, 'creature_health', '1000'
    UNION ALL SELECT 228063, 31776, 'creature_strength', '1000'
    UNION ALL SELECT 228064, 31776, 'creature_constitution', '1000'
    UNION ALL SELECT 228065, 31777, 'lair_cell', '5625526'
    UNION ALL SELECT 228066, 31777, 'lair_slot_positions', '-83.9,-92.6,-106.0;-81.9,-92.5,-108.0'
    UNION ALL SELECT 228067, 31777, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 228068, 31777, 'lair_fix_position', '1'
    UNION ALL SELECT 228069, 31777, 'lair_invisible', '1'
    UNION ALL SELECT 228070, 31777, 'lair_wave_size', '2'
    UNION ALL SELECT 228071, 31777, 'lair_passive_waves', '3'
    UNION ALL SELECT 228072, 31777, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 228073, 31777, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 228074, 31777, 'lair_sight', '16'
    UNION ALL SELECT 228075, 31777, 'creature_xp', '0'
    UNION ALL SELECT 228076, 31777, 'creature_health', '1000'
    UNION ALL SELECT 228077, 31777, 'creature_strength', '1000'
    UNION ALL SELECT 228078, 31777, 'creature_constitution', '1000'
    UNION ALL SELECT 228079, 31778, 'lair_cell', '5625538'
    UNION ALL SELECT 228080, 31778, 'lair_slot_positions', '9.9,-15.8,-27.3;9.9,-15.8,-29.3;7.9,-16.1,-27.3'
    UNION ALL SELECT 228081, 31778, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 228082, 31778, 'lair_fix_position', '1'
    UNION ALL SELECT 228083, 31778, 'lair_invisible', '1'
    UNION ALL SELECT 228084, 31778, 'lair_wave_size', '3'
    UNION ALL SELECT 228085, 31778, 'lair_passive_waves', '3'
    UNION ALL SELECT 228086, 31778, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 228087, 31778, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 228088, 31778, 'lair_sight', '16'
    UNION ALL SELECT 228089, 31778, 'creature_xp', '0'
    UNION ALL SELECT 228090, 31778, 'creature_health', '1000'
    UNION ALL SELECT 228091, 31778, 'creature_strength', '1000'
    UNION ALL SELECT 228092, 31778, 'creature_constitution', '1000'
    UNION ALL SELECT 228093, 31779, 'lair_cell', '5625539'
    UNION ALL SELECT 228094, 31779, 'lair_slot_positions', '-2.2,-32.4,-70.0;-3.2,-32.2,-68.0;-3.2,-32.4,-72.0'
    UNION ALL SELECT 228095, 31779, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 228096, 31779, 'lair_fix_position', '1'
    UNION ALL SELECT 228097, 31779, 'lair_invisible', '1'
    UNION ALL SELECT 228098, 31779, 'lair_wave_size', '3'
    UNION ALL SELECT 228099, 31779, 'lair_passive_waves', '3'
    UNION ALL SELECT 228100, 31779, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 228101, 31779, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 228102, 31779, 'lair_sight', '16'
    UNION ALL SELECT 228103, 31779, 'creature_xp', '0'
    UNION ALL SELECT 228104, 31779, 'creature_health', '1000'
    UNION ALL SELECT 228105, 31779, 'creature_strength', '1000'
    UNION ALL SELECT 228106, 31779, 'creature_constitution', '1000'
    UNION ALL SELECT 228107, 31780, 'lair_cell', '5625540'
    UNION ALL SELECT 228108, 31780, 'lair_slot_positions', '34.5,-38.1,-105.1;33.5,-38.1,-107.1;36.5,-38.1,-105.1'
    UNION ALL SELECT 228109, 31780, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 228110, 31780, 'lair_fix_position', '1'
    UNION ALL SELECT 228111, 31780, 'lair_invisible', '1'
    UNION ALL SELECT 228112, 31780, 'lair_wave_size', '3'
    UNION ALL SELECT 228113, 31780, 'lair_passive_waves', '3'
    UNION ALL SELECT 228114, 31780, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 228115, 31780, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 228116, 31780, 'lair_sight', '16'
    UNION ALL SELECT 228117, 31780, 'creature_xp', '0'
    UNION ALL SELECT 228118, 31780, 'creature_health', '1000'
    UNION ALL SELECT 228119, 31780, 'creature_strength', '1000'
    UNION ALL SELECT 228120, 31780, 'creature_constitution', '1000'
    UNION ALL SELECT 228121, 31781, 'lair_cell', '5625540'
    UNION ALL SELECT 228122, 31781, 'lair_slot_positions', '41.5,-38.0,-47.1;39.5,-37.4,-46.1'
    UNION ALL SELECT 228123, 31781, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 228124, 31781, 'lair_fix_position', '1'
    UNION ALL SELECT 228125, 31781, 'lair_invisible', '1'
    UNION ALL SELECT 228126, 31781, 'lair_wave_size', '2'
    UNION ALL SELECT 228127, 31781, 'lair_passive_waves', '3'
    UNION ALL SELECT 228128, 31781, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 228129, 31781, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 228130, 31781, 'lair_sight', '16'
    UNION ALL SELECT 228131, 31781, 'creature_xp', '0'
    UNION ALL SELECT 228132, 31781, 'creature_health', '1000'
    UNION ALL SELECT 228133, 31781, 'creature_strength', '1000'
    UNION ALL SELECT 228134, 31781, 'creature_constitution', '1000'
    UNION ALL SELECT 228135, 31782, 'lair_cell', '5625541'
    UNION ALL SELECT 228136, 31782, 'lair_slot_positions', '48.1,-39.5,-117.8;48.1,-39.7,-119.8;48.1,-38.9,-115.8'
    UNION ALL SELECT 228137, 31782, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 228138, 31782, 'lair_fix_position', '1'
    UNION ALL SELECT 228139, 31782, 'lair_invisible', '1'
    UNION ALL SELECT 228140, 31782, 'lair_wave_size', '3'
    UNION ALL SELECT 228141, 31782, 'lair_passive_waves', '3'
    UNION ALL SELECT 228142, 31782, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 228143, 31782, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 228144, 31782, 'lair_sight', '16'
    UNION ALL SELECT 228145, 31782, 'creature_xp', '0'
    UNION ALL SELECT 228146, 31782, 'creature_health', '1000'
    UNION ALL SELECT 228147, 31782, 'creature_strength', '1000'
    UNION ALL SELECT 228148, 31782, 'creature_constitution', '1000'
    UNION ALL SELECT 228149, 31783, 'lair_cell', '5625541'
    UNION ALL SELECT 228150, 31783, 'lair_slot_positions', '58.1,-49.6,-184.8;60.1,-49.7,-184.8;56.1,-49.4,-185.8'
    UNION ALL SELECT 228151, 31783, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 228152, 31783, 'lair_fix_position', '1'
    UNION ALL SELECT 228153, 31783, 'lair_invisible', '1'
    UNION ALL SELECT 228154, 31783, 'lair_wave_size', '3'
    UNION ALL SELECT 228155, 31783, 'lair_passive_waves', '3'
    UNION ALL SELECT 228156, 31783, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 228157, 31783, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 228158, 31783, 'lair_sight', '16'
    UNION ALL SELECT 228159, 31783, 'creature_xp', '0'
    UNION ALL SELECT 228160, 31783, 'creature_health', '1000'
    UNION ALL SELECT 228161, 31783, 'creature_strength', '1000'
    UNION ALL SELECT 228162, 31783, 'creature_constitution', '1000'
    UNION ALL SELECT 228163, 31784, 'lair_cell', '5625541'
    UNION ALL SELECT 228164, 31784, 'lair_slot_positions', '-7.9,-38.2,-148.8;-9.9,-37.7,-148.8'
    UNION ALL SELECT 228165, 31784, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 228166, 31784, 'lair_fix_position', '1'
    UNION ALL SELECT 228167, 31784, 'lair_invisible', '1'
    UNION ALL SELECT 228168, 31784, 'lair_wave_size', '2'
    UNION ALL SELECT 228169, 31784, 'lair_passive_waves', '3'
    UNION ALL SELECT 228170, 31784, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 228171, 31784, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 228172, 31784, 'lair_sight', '16'
    UNION ALL SELECT 228173, 31784, 'creature_xp', '0'
    UNION ALL SELECT 228174, 31784, 'creature_health', '1000'
    UNION ALL SELECT 228175, 31784, 'creature_strength', '1000'
    UNION ALL SELECT 228176, 31784, 'creature_constitution', '1000'
    UNION ALL SELECT 228177, 31785, 'lair_cell', '5625541'
    UNION ALL SELECT 228178, 31785, 'lair_slot_positions', '76.1,-45.2,-146.8;76.1,-45.8,-148.8;74.1,-45.8,-147.8'
    UNION ALL SELECT 228179, 31785, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 228180, 31785, 'lair_fix_position', '1'
    UNION ALL SELECT 228181, 31785, 'lair_invisible', '1'
    UNION ALL SELECT 228182, 31785, 'lair_wave_size', '3'
    UNION ALL SELECT 228183, 31785, 'lair_passive_waves', '3'
    UNION ALL SELECT 228184, 31785, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 228185, 31785, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 228186, 31785, 'lair_sight', '16'
    UNION ALL SELECT 228187, 31785, 'creature_xp', '0'
    UNION ALL SELECT 228188, 31785, 'creature_health', '1000'
    UNION ALL SELECT 228189, 31785, 'creature_strength', '1000'
    UNION ALL SELECT 228190, 31785, 'creature_constitution', '1000'
    UNION ALL SELECT 228191, 31786, 'lair_cell', '5625542'
    UNION ALL SELECT 228192, 31786, 'lair_slot_positions', '13.5,-55.3,-185.3;15.5,-54.8,-185.3'
    UNION ALL SELECT 228193, 31786, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 228194, 31786, 'lair_fix_position', '1'
    UNION ALL SELECT 228195, 31786, 'lair_invisible', '1'
    UNION ALL SELECT 228196, 31786, 'lair_wave_size', '2'
    UNION ALL SELECT 228197, 31786, 'lair_passive_waves', '3'
    UNION ALL SELECT 228198, 31786, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 228199, 31786, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 228200, 31786, 'lair_sight', '16'
    UNION ALL SELECT 228201, 31786, 'creature_xp', '0'
    UNION ALL SELECT 228202, 31786, 'creature_health', '1000'
    UNION ALL SELECT 228203, 31786, 'creature_strength', '1000'
    UNION ALL SELECT 228204, 31786, 'creature_constitution', '1000'
    UNION ALL SELECT 228205, 31787, 'lair_cell', '5625543'
    UNION ALL SELECT 228206, 31787, 'lair_slot_positions', '-20.5,-55.6,-257.5;-20.5,-55.4,-259.5'
    UNION ALL SELECT 228207, 31787, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 228208, 31787, 'lair_fix_position', '1'
    UNION ALL SELECT 228209, 31787, 'lair_invisible', '1'
    UNION ALL SELECT 228210, 31787, 'lair_wave_size', '2'
    UNION ALL SELECT 228211, 31787, 'lair_passive_waves', '3'
    UNION ALL SELECT 228212, 31787, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 228213, 31787, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 228214, 31787, 'lair_sight', '16'
    UNION ALL SELECT 228215, 31787, 'creature_xp', '0'
    UNION ALL SELECT 228216, 31787, 'creature_health', '1000'
    UNION ALL SELECT 228217, 31787, 'creature_strength', '1000'
    UNION ALL SELECT 228218, 31787, 'creature_constitution', '1000'
    UNION ALL SELECT 228219, 31788, 'lair_cell', '5625544'
    UNION ALL SELECT 228220, 31788, 'lair_slot_positions', '-78.0,-91.2,-149.8;-78.0,-91.4,-151.8;-79.0,-91.4,-147.8'
    UNION ALL SELECT 228221, 31788, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 228222, 31788, 'lair_fix_position', '1'
    UNION ALL SELECT 228223, 31788, 'lair_invisible', '1'
    UNION ALL SELECT 228224, 31788, 'lair_wave_size', '3'
    UNION ALL SELECT 228225, 31788, 'lair_passive_waves', '3'
    UNION ALL SELECT 228226, 31788, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 228227, 31788, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 228228, 31788, 'lair_sight', '16'
    UNION ALL SELECT 228229, 31788, 'creature_xp', '0'
    UNION ALL SELECT 228230, 31788, 'creature_health', '1000'
    UNION ALL SELECT 228231, 31788, 'creature_strength', '1000'
    UNION ALL SELECT 228232, 31788, 'creature_constitution', '1000'
    UNION ALL SELECT 228233, 31789, 'lair_cell', '5625544'
    UNION ALL SELECT 228234, 31789, 'lair_slot_positions', '-120.0,-61.6,-199.8;-118.0,-61.7,-199.8'
    UNION ALL SELECT 228235, 31789, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 228236, 31789, 'lair_fix_position', '1'
    UNION ALL SELECT 228237, 31789, 'lair_invisible', '1'
    UNION ALL SELECT 228238, 31789, 'lair_wave_size', '2'
    UNION ALL SELECT 228239, 31789, 'lair_passive_waves', '3'
    UNION ALL SELECT 228240, 31789, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 228241, 31789, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 228242, 31789, 'lair_sight', '16'
    UNION ALL SELECT 228243, 31789, 'creature_xp', '0'
    UNION ALL SELECT 228244, 31789, 'creature_health', '1000'
    UNION ALL SELECT 228245, 31789, 'creature_strength', '1000'
    UNION ALL SELECT 228246, 31789, 'creature_constitution', '1000'
    UNION ALL SELECT 228247, 31790, 'lair_cell', '5625544'
    UNION ALL SELECT 228248, 31790, 'lair_slot_positions', '-96.0,-61.5,-91.8;-98.0,-61.4,-91.8'
    UNION ALL SELECT 228249, 31790, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 228250, 31790, 'lair_fix_position', '1'
    UNION ALL SELECT 228251, 31790, 'lair_invisible', '1'
    UNION ALL SELECT 228252, 31790, 'lair_wave_size', '2'
    UNION ALL SELECT 228253, 31790, 'lair_passive_waves', '3'
    UNION ALL SELECT 228254, 31790, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 228255, 31790, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 228256, 31790, 'lair_sight', '16'
    UNION ALL SELECT 228257, 31790, 'creature_xp', '0'
    UNION ALL SELECT 228258, 31790, 'creature_health', '1000'
    UNION ALL SELECT 228259, 31790, 'creature_strength', '1000'
    UNION ALL SELECT 228260, 31790, 'creature_constitution', '1000'
    UNION ALL SELECT 228261, 31791, 'lair_cell', '5625544'
    UNION ALL SELECT 228262, 31791, 'lair_slot_positions', '-61.0,-62.0,-199.8;-59.0,-61.9,-199.8;-63.0,-62.2,-199.8'
    UNION ALL SELECT 228263, 31791, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 228264, 31791, 'lair_fix_position', '1'
    UNION ALL SELECT 228265, 31791, 'lair_invisible', '1'
    UNION ALL SELECT 228266, 31791, 'lair_wave_size', '3'
    UNION ALL SELECT 228267, 31791, 'lair_passive_waves', '3'
    UNION ALL SELECT 228268, 31791, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 228269, 31791, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 228270, 31791, 'lair_sight', '16'
    UNION ALL SELECT 228271, 31791, 'creature_xp', '0'
    UNION ALL SELECT 228272, 31791, 'creature_health', '1000'
    UNION ALL SELECT 228273, 31791, 'creature_strength', '1000'
    UNION ALL SELECT 228274, 31791, 'creature_constitution', '1000'
    UNION ALL SELECT 228275, 31792, 'lair_cell', '5625545'
    UNION ALL SELECT 228276, 31792, 'lair_slot_positions', '-56.5,-61.9,-89.3'
    UNION ALL SELECT 228277, 31792, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 228278, 31792, 'lair_fix_position', '1'
    UNION ALL SELECT 228279, 31792, 'lair_invisible', '1'
    UNION ALL SELECT 228280, 31792, 'lair_wave_size', '1'
    UNION ALL SELECT 228281, 31792, 'lair_passive_waves', '3'
    UNION ALL SELECT 228282, 31792, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 228283, 31792, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 228284, 31792, 'lair_sight', '16'
    UNION ALL SELECT 228285, 31792, 'creature_xp', '0'
    UNION ALL SELECT 228286, 31792, 'creature_health', '1000'
    UNION ALL SELECT 228287, 31792, 'creature_strength', '1000'
    UNION ALL SELECT 228288, 31792, 'creature_constitution', '1000'
    UNION ALL SELECT 228289, 31793, 'lair_cell', '5625545'
    UNION ALL SELECT 228290, 31793, 'lair_slot_positions', '-52.5,-61.2,-78.3;-50.5,-61.3,-78.3;-54.5,-60.5,-77.3'
    UNION ALL SELECT 228291, 31793, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 228292, 31793, 'lair_fix_position', '1'
    UNION ALL SELECT 228293, 31793, 'lair_invisible', '1'
    UNION ALL SELECT 228294, 31793, 'lair_wave_size', '3'
    UNION ALL SELECT 228295, 31793, 'lair_passive_waves', '3'
    UNION ALL SELECT 228296, 31793, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 228297, 31793, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 228298, 31793, 'lair_sight', '16'
    UNION ALL SELECT 228299, 31793, 'creature_xp', '0'
    UNION ALL SELECT 228300, 31793, 'creature_health', '1000'
    UNION ALL SELECT 228301, 31793, 'creature_strength', '1000'
    UNION ALL SELECT 228302, 31793, 'creature_constitution', '1000'
    UNION ALL SELECT 228303, 31794, 'lair_cell', '5625545'
    UNION ALL SELECT 228304, 31794, 'lair_slot_positions', '-67.5,-61.4,-93.3;-66.5,-61.7,-91.3'
    UNION ALL SELECT 228305, 31794, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 228306, 31794, 'lair_fix_position', '1'
    UNION ALL SELECT 228307, 31794, 'lair_invisible', '1'
    UNION ALL SELECT 228308, 31794, 'lair_wave_size', '2'
    UNION ALL SELECT 228309, 31794, 'lair_passive_waves', '3'
    UNION ALL SELECT 228310, 31794, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 228311, 31794, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 228312, 31794, 'lair_sight', '16'
    UNION ALL SELECT 228313, 31794, 'creature_xp', '0'
    UNION ALL SELECT 228314, 31794, 'creature_health', '1000'
    UNION ALL SELECT 228315, 31794, 'creature_strength', '1000'
    UNION ALL SELECT 228316, 31794, 'creature_constitution', '1000'
    UNION ALL SELECT 228317, 31795, 'lair_cell', '5625546'
    UNION ALL SELECT 228318, 31795, 'lair_slot_positions', '-35.8,-72.6,-142.7;-37.8,-73.0,-142.7'
    UNION ALL SELECT 228319, 31795, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 228320, 31795, 'lair_fix_position', '1'
    UNION ALL SELECT 228321, 31795, 'lair_invisible', '1'
    UNION ALL SELECT 228322, 31795, 'lair_wave_size', '2'
    UNION ALL SELECT 228323, 31795, 'lair_passive_waves', '3'
    UNION ALL SELECT 228324, 31795, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 228325, 31795, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 228326, 31795, 'lair_sight', '16'
    UNION ALL SELECT 228327, 31795, 'creature_xp', '0'
    UNION ALL SELECT 228328, 31795, 'creature_health', '1000'
    UNION ALL SELECT 228329, 31795, 'creature_strength', '1000'
    UNION ALL SELECT 228330, 31795, 'creature_constitution', '1000'
    UNION ALL SELECT 228331, 31796, 'lair_cell', '5625547'
    UNION ALL SELECT 228332, 31796, 'lair_slot_positions', '-85.9,-92.2,-97.0;-85.9,-92.3,-99.0;-87.9,-92.4,-97.0'
    UNION ALL SELECT 228333, 31796, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 228334, 31796, 'lair_fix_position', '1'
    UNION ALL SELECT 228335, 31796, 'lair_invisible', '1'
    UNION ALL SELECT 228336, 31796, 'lair_wave_size', '3'
    UNION ALL SELECT 228337, 31796, 'lair_passive_waves', '3'
    UNION ALL SELECT 228338, 31796, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 228339, 31796, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 228340, 31796, 'lair_sight', '16'
    UNION ALL SELECT 228341, 31796, 'creature_xp', '0'
    UNION ALL SELECT 228342, 31796, 'creature_health', '1000'
    UNION ALL SELECT 228343, 31796, 'creature_strength', '1000'
    UNION ALL SELECT 228344, 31796, 'creature_constitution', '1000'
    UNION ALL SELECT 228345, 31797, 'lair_cell', '9686210'
    UNION ALL SELECT 228346, 31797, 'lair_slot_positions', '-2.2,0.2,2.5'
    UNION ALL SELECT 228347, 31797, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 228348, 31797, 'lair_fix_position', '1'
    UNION ALL SELECT 228349, 31797, 'lair_invisible', '1'
    UNION ALL SELECT 228350, 31797, 'lair_wave_size', '1'
    UNION ALL SELECT 228351, 31797, 'lair_passive_waves', '3'
    UNION ALL SELECT 228352, 31797, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 228353, 31797, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 228354, 31797, 'lair_sight', '16'
    UNION ALL SELECT 228355, 31797, 'creature_xp', '0'
    UNION ALL SELECT 228356, 31797, 'creature_health', '1000'
    UNION ALL SELECT 228357, 31797, 'creature_strength', '1000'
    UNION ALL SELECT 228358, 31797, 'creature_constitution', '1000'
    UNION ALL SELECT 228359, 31798, 'lair_cell', '9686211'
    UNION ALL SELECT 228360, 31798, 'lair_slot_positions', '3.2,0.2,-4.0;1.2,0.2,-4.0'
    UNION ALL SELECT 228361, 31798, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 228362, 31798, 'lair_fix_position', '1'
    UNION ALL SELECT 228363, 31798, 'lair_invisible', '1'
    UNION ALL SELECT 228364, 31798, 'lair_wave_size', '2'
    UNION ALL SELECT 228365, 31798, 'lair_passive_waves', '3'
    UNION ALL SELECT 228366, 31798, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 228367, 31798, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 228368, 31798, 'lair_sight', '16'
    UNION ALL SELECT 228369, 31798, 'creature_xp', '0'
    UNION ALL SELECT 228370, 31798, 'creature_health', '1000'
    UNION ALL SELECT 228371, 31798, 'creature_strength', '1000'
    UNION ALL SELECT 228372, 31798, 'creature_constitution', '1000'
    UNION ALL SELECT 228373, 31799, 'lair_cell', '9686212'
    UNION ALL SELECT 228374, 31799, 'lair_slot_positions', '3.5,-9.0,25.0;5.5,-9.0,25.0;2.5,-9.0,23.0'
    UNION ALL SELECT 228375, 31799, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 228376, 31799, 'lair_fix_position', '1'
    UNION ALL SELECT 228377, 31799, 'lair_invisible', '1'
    UNION ALL SELECT 228378, 31799, 'lair_wave_size', '3'
    UNION ALL SELECT 228379, 31799, 'lair_passive_waves', '3'
    UNION ALL SELECT 228380, 31799, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 228381, 31799, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 228382, 31799, 'lair_sight', '16'
    UNION ALL SELECT 228383, 31799, 'creature_xp', '0'
    UNION ALL SELECT 228384, 31799, 'creature_health', '1000'
    UNION ALL SELECT 228385, 31799, 'creature_strength', '1000'
    UNION ALL SELECT 228386, 31799, 'creature_constitution', '1000'
    UNION ALL SELECT 228387, 31800, 'lair_cell', '9686213'
    UNION ALL SELECT 228388, 31800, 'lair_slot_positions', '-37.5,-9.0,29.6;-37.5,-9.0,31.6;-37.5,-9.0,27.6'
    UNION ALL SELECT 228389, 31800, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 228390, 31800, 'lair_fix_position', '1'
    UNION ALL SELECT 228391, 31800, 'lair_invisible', '1'
    UNION ALL SELECT 228392, 31800, 'lair_wave_size', '3'
    UNION ALL SELECT 228393, 31800, 'lair_passive_waves', '3'
    UNION ALL SELECT 228394, 31800, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 228395, 31800, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 228396, 31800, 'lair_sight', '16'
    UNION ALL SELECT 228397, 31800, 'creature_xp', '0'
    UNION ALL SELECT 228398, 31800, 'creature_health', '1000'
    UNION ALL SELECT 228399, 31800, 'creature_strength', '1000'
    UNION ALL SELECT 228400, 31800, 'creature_constitution', '1000'
    UNION ALL SELECT 228401, 31801, 'lair_cell', '9686214'
    UNION ALL SELECT 228402, 31801, 'lair_slot_positions', '-58.4,-9.0,-1.6;-58.4,-9.0,0.4'
    UNION ALL SELECT 228403, 31801, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 228404, 31801, 'lair_fix_position', '1'
    UNION ALL SELECT 228405, 31801, 'lair_invisible', '1'
    UNION ALL SELECT 228406, 31801, 'lair_wave_size', '2'
    UNION ALL SELECT 228407, 31801, 'lair_passive_waves', '3'
    UNION ALL SELECT 228408, 31801, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 228409, 31801, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 228410, 31801, 'lair_sight', '16'
    UNION ALL SELECT 228411, 31801, 'creature_xp', '0'
    UNION ALL SELECT 228412, 31801, 'creature_health', '1000'
    UNION ALL SELECT 228413, 31801, 'creature_strength', '1000'
    UNION ALL SELECT 228414, 31801, 'creature_constitution', '1000'
    UNION ALL SELECT 228415, 31802, 'lair_cell', '9686214'
    UNION ALL SELECT 228416, 31802, 'lair_slot_positions', '-49.4,-9.0,65.4;-49.4,-9.0,67.4;-51.4,-9.0,66.4'
    UNION ALL SELECT 228417, 31802, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 228418, 31802, 'lair_fix_position', '1'
    UNION ALL SELECT 228419, 31802, 'lair_invisible', '1'
    UNION ALL SELECT 228420, 31802, 'lair_wave_size', '3'
    UNION ALL SELECT 228421, 31802, 'lair_passive_waves', '3'
    UNION ALL SELECT 228422, 31802, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 228423, 31802, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 228424, 31802, 'lair_sight', '16'
    UNION ALL SELECT 228425, 31802, 'creature_xp', '0'
    UNION ALL SELECT 228426, 31802, 'creature_health', '1000'
    UNION ALL SELECT 228427, 31802, 'creature_strength', '1000'
    UNION ALL SELECT 228428, 31802, 'creature_constitution', '1000'
    UNION ALL SELECT 228429, 31803, 'lair_cell', '9686214'
    UNION ALL SELECT 228430, 31803, 'lair_slot_positions', '-93.4,-9.0,29.4;-93.4,-9.0,31.4;-93.4,-9.0,27.4'
    UNION ALL SELECT 228431, 31803, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 228432, 31803, 'lair_fix_position', '1'
    UNION ALL SELECT 228433, 31803, 'lair_invisible', '1'
    UNION ALL SELECT 228434, 31803, 'lair_wave_size', '3'
    UNION ALL SELECT 228435, 31803, 'lair_passive_waves', '3'
    UNION ALL SELECT 228436, 31803, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 228437, 31803, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 228438, 31803, 'lair_sight', '16'
    UNION ALL SELECT 228439, 31803, 'creature_xp', '0'
    UNION ALL SELECT 228440, 31803, 'creature_health', '1000'
    UNION ALL SELECT 228441, 31803, 'creature_strength', '1000'
    UNION ALL SELECT 228442, 31803, 'creature_constitution', '1000'
    UNION ALL SELECT 228443, 31804, 'lair_cell', '9686214'
    UNION ALL SELECT 228444, 31804, 'lair_slot_positions', '-59.4,-9.0,39.4;-61.4,-9.0,39.4'
    UNION ALL SELECT 228445, 31804, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 228446, 31804, 'lair_fix_position', '1'
    UNION ALL SELECT 228447, 31804, 'lair_invisible', '1'
    UNION ALL SELECT 228448, 31804, 'lair_wave_size', '2'
    UNION ALL SELECT 228449, 31804, 'lair_passive_waves', '3'
    UNION ALL SELECT 228450, 31804, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 228451, 31804, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 228452, 31804, 'lair_sight', '16'
    UNION ALL SELECT 228453, 31804, 'creature_xp', '0'
    UNION ALL SELECT 228454, 31804, 'creature_health', '1000'
    UNION ALL SELECT 228455, 31804, 'creature_strength', '1000'
    UNION ALL SELECT 228456, 31804, 'creature_constitution', '1000'
    UNION ALL SELECT 228457, 31805, 'lair_cell', '9686215'
    UNION ALL SELECT 228458, 31805, 'lair_slot_positions', '24.6,-17.0,59.7;22.6,-17.0,59.7'
    UNION ALL SELECT 228459, 31805, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 228460, 31805, 'lair_fix_position', '1'
    UNION ALL SELECT 228461, 31805, 'lair_invisible', '1'
    UNION ALL SELECT 228462, 31805, 'lair_wave_size', '2'
    UNION ALL SELECT 228463, 31805, 'lair_passive_waves', '3'
    UNION ALL SELECT 228464, 31805, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 228465, 31805, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 228466, 31805, 'lair_sight', '16'
    UNION ALL SELECT 228467, 31805, 'creature_xp', '0'
    UNION ALL SELECT 228468, 31805, 'creature_health', '1000'
    UNION ALL SELECT 228469, 31805, 'creature_strength', '1000'
    UNION ALL SELECT 228470, 31805, 'creature_constitution', '1000'
    UNION ALL SELECT 228471, 31806, 'lair_cell', '9686216'
    UNION ALL SELECT 228472, 31806, 'lair_slot_positions', '-11.3,-17.0,74.3;-11.3,-17.0,72.3;-9.3,-17.0,74.3'
    UNION ALL SELECT 228473, 31806, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 228474, 31806, 'lair_fix_position', '1'
    UNION ALL SELECT 228475, 31806, 'lair_invisible', '1'
    UNION ALL SELECT 228476, 31806, 'lair_wave_size', '3'
    UNION ALL SELECT 228477, 31806, 'lair_passive_waves', '3'
    UNION ALL SELECT 228478, 31806, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 228479, 31806, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 228480, 31806, 'lair_sight', '16'
    UNION ALL SELECT 228481, 31806, 'creature_xp', '0'
    UNION ALL SELECT 228482, 31806, 'creature_health', '1000'
    UNION ALL SELECT 228483, 31806, 'creature_strength', '1000'
    UNION ALL SELECT 228484, 31806, 'creature_constitution', '1000'
    UNION ALL SELECT 228485, 31807, 'lair_cell', '9686217'
    UNION ALL SELECT 228486, 31807, 'lair_slot_positions', '-43.3,-23.0,153.3;-45.3,-23.0,154.3;-41.3,-23.0,154.3'
    UNION ALL SELECT 228487, 31807, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 228488, 31807, 'lair_fix_position', '1'
    UNION ALL SELECT 228489, 31807, 'lair_invisible', '1'
    UNION ALL SELECT 228490, 31807, 'lair_wave_size', '3'
    UNION ALL SELECT 228491, 31807, 'lair_passive_waves', '3'
    UNION ALL SELECT 228492, 31807, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 228493, 31807, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 228494, 31807, 'lair_sight', '16'
    UNION ALL SELECT 228495, 31807, 'creature_xp', '0'
    UNION ALL SELECT 228496, 31807, 'creature_health', '1000'
    UNION ALL SELECT 228497, 31807, 'creature_strength', '1000'
    UNION ALL SELECT 228498, 31807, 'creature_constitution', '1000'
    UNION ALL SELECT 228499, 31808, 'lair_cell', '9686217'
    UNION ALL SELECT 228500, 31808, 'lair_slot_positions', '9.7,-23.0,110.3;7.7,-23.0,110.3'
    UNION ALL SELECT 228501, 31808, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 228502, 31808, 'lair_fix_position', '1'
    UNION ALL SELECT 228503, 31808, 'lair_invisible', '1'
    UNION ALL SELECT 228504, 31808, 'lair_wave_size', '2'
    UNION ALL SELECT 228505, 31808, 'lair_passive_waves', '3'
    UNION ALL SELECT 228506, 31808, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 228507, 31808, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 228508, 31808, 'lair_sight', '16'
    UNION ALL SELECT 228509, 31808, 'creature_xp', '0'
    UNION ALL SELECT 228510, 31808, 'creature_health', '1000'
    UNION ALL SELECT 228511, 31808, 'creature_strength', '1000'
    UNION ALL SELECT 228512, 31808, 'creature_constitution', '1000'
    UNION ALL SELECT 228513, 31809, 'lair_cell', '9686217'
    UNION ALL SELECT 228514, 31809, 'lair_slot_positions', '10.7,-23.0,202.3;10.7,-23.0,204.3;9.7,-23.0,200.3'
    UNION ALL SELECT 228515, 31809, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 228516, 31809, 'lair_fix_position', '1'
    UNION ALL SELECT 228517, 31809, 'lair_invisible', '1'
    UNION ALL SELECT 228518, 31809, 'lair_wave_size', '3'
    UNION ALL SELECT 228519, 31809, 'lair_passive_waves', '3'
    UNION ALL SELECT 228520, 31809, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 228521, 31809, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 228522, 31809, 'lair_sight', '16'
    UNION ALL SELECT 228523, 31809, 'creature_xp', '0'
    UNION ALL SELECT 228524, 31809, 'creature_health', '1000'
    UNION ALL SELECT 228525, 31809, 'creature_strength', '1000'
    UNION ALL SELECT 228526, 31809, 'creature_constitution', '1000'
    UNION ALL SELECT 228527, 31810, 'lair_cell', '9686217'
    UNION ALL SELECT 228528, 31810, 'lair_slot_positions', '-39.3,-23.0,204.3;-39.3,-23.0,206.3'
    UNION ALL SELECT 228529, 31810, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 228530, 31810, 'lair_fix_position', '1'
    UNION ALL SELECT 228531, 31810, 'lair_invisible', '1'
    UNION ALL SELECT 228532, 31810, 'lair_wave_size', '2'
    UNION ALL SELECT 228533, 31810, 'lair_passive_waves', '3'
    UNION ALL SELECT 228534, 31810, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 228535, 31810, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 228536, 31810, 'lair_sight', '16'
    UNION ALL SELECT 228537, 31810, 'creature_xp', '0'
    UNION ALL SELECT 228538, 31810, 'creature_health', '1000'
    UNION ALL SELECT 228539, 31810, 'creature_strength', '1000'
    UNION ALL SELECT 228540, 31810, 'creature_constitution', '1000'
    UNION ALL SELECT 228541, 31811, 'lair_cell', '9686218'
    UNION ALL SELECT 228542, 31811, 'lair_slot_positions', '38.0,-23.0,113.3;38.0,-23.0,111.3;38.0,-23.0,115.3'
    UNION ALL SELECT 228543, 31811, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 228544, 31811, 'lair_fix_position', '1'
    UNION ALL SELECT 228545, 31811, 'lair_invisible', '1'
    UNION ALL SELECT 228546, 31811, 'lair_wave_size', '3'
    UNION ALL SELECT 228547, 31811, 'lair_passive_waves', '3'
    UNION ALL SELECT 228548, 31811, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 228549, 31811, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 228550, 31811, 'lair_sight', '16'
    UNION ALL SELECT 228551, 31811, 'creature_xp', '0'
    UNION ALL SELECT 228552, 31811, 'creature_health', '1000'
    UNION ALL SELECT 228553, 31811, 'creature_strength', '1000'
    UNION ALL SELECT 228554, 31811, 'creature_constitution', '1000'
    UNION ALL SELECT 228555, 31812, 'lair_cell', '9686218'
    UNION ALL SELECT 228556, 31812, 'lair_slot_positions', '38.0,-23.0,162.3;36.0,-23.0,162.3'
    UNION ALL SELECT 228557, 31812, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 228558, 31812, 'lair_fix_position', '1'
    UNION ALL SELECT 228559, 31812, 'lair_invisible', '1'
    UNION ALL SELECT 228560, 31812, 'lair_wave_size', '2'
    UNION ALL SELECT 228561, 31812, 'lair_passive_waves', '3'
    UNION ALL SELECT 228562, 31812, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 228563, 31812, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 228564, 31812, 'lair_sight', '16'
    UNION ALL SELECT 228565, 31812, 'creature_xp', '0'
    UNION ALL SELECT 228566, 31812, 'creature_health', '1000'
    UNION ALL SELECT 228567, 31812, 'creature_strength', '1000'
    UNION ALL SELECT 228568, 31812, 'creature_constitution', '1000'
    UNION ALL SELECT 228569, 31813, 'lair_cell', '9686219'
    UNION ALL SELECT 228570, 31813, 'lair_slot_positions', '-66.0,-21.0,151.4;-66.0,-21.0,153.4;-67.0,-21.0,149.4'
    UNION ALL SELECT 228571, 31813, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 228572, 31813, 'lair_fix_position', '1'
    UNION ALL SELECT 228573, 31813, 'lair_invisible', '1'
    UNION ALL SELECT 228574, 31813, 'lair_wave_size', '3'
    UNION ALL SELECT 228575, 31813, 'lair_passive_waves', '3'
    UNION ALL SELECT 228576, 31813, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 228577, 31813, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 228578, 31813, 'lair_sight', '16'
    UNION ALL SELECT 228579, 31813, 'creature_xp', '0'
    UNION ALL SELECT 228580, 31813, 'creature_health', '1000'
    UNION ALL SELECT 228581, 31813, 'creature_strength', '1000'
    UNION ALL SELECT 228582, 31813, 'creature_constitution', '1000'
    UNION ALL SELECT 228583, 31814, 'lair_cell', '9686219'
    UNION ALL SELECT 228584, 31814, 'lair_slot_positions', '-67.0,-23.0,112.4;-67.0,-23.0,114.4'
    UNION ALL SELECT 228585, 31814, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 228586, 31814, 'lair_fix_position', '1'
    UNION ALL SELECT 228587, 31814, 'lair_invisible', '1'
    UNION ALL SELECT 228588, 31814, 'lair_wave_size', '2'
    UNION ALL SELECT 228589, 31814, 'lair_passive_waves', '3'
    UNION ALL SELECT 228590, 31814, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 228591, 31814, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 228592, 31814, 'lair_sight', '16'
    UNION ALL SELECT 228593, 31814, 'creature_xp', '0'
    UNION ALL SELECT 228594, 31814, 'creature_health', '1000'
    UNION ALL SELECT 228595, 31814, 'creature_strength', '1000'
    UNION ALL SELECT 228596, 31814, 'creature_constitution', '1000'
    UNION ALL SELECT 228597, 31815, 'lair_cell', '9686220'
    UNION ALL SELECT 228598, 31815, 'lair_slot_positions', '54.5,-21.0,218.9;56.5,-21.0,218.9;53.5,-21.0,220.9'
    UNION ALL SELECT 228599, 31815, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 228600, 31815, 'lair_fix_position', '1'
    UNION ALL SELECT 228601, 31815, 'lair_invisible', '1'
    UNION ALL SELECT 228602, 31815, 'lair_wave_size', '3'
    UNION ALL SELECT 228603, 31815, 'lair_passive_waves', '3'
    UNION ALL SELECT 228604, 31815, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 228605, 31815, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 228606, 31815, 'lair_sight', '16'
    UNION ALL SELECT 228607, 31815, 'creature_xp', '0'
    UNION ALL SELECT 228608, 31815, 'creature_health', '1000'
    UNION ALL SELECT 228609, 31815, 'creature_strength', '1000'
    UNION ALL SELECT 228610, 31815, 'creature_constitution', '1000'
    UNION ALL SELECT 228611, 31816, 'lair_cell', '9686220'
    UNION ALL SELECT 228612, 31816, 'lair_slot_positions', '18.5,-23.0,218.9;18.5,-23.0,220.9'
    UNION ALL SELECT 228613, 31816, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 228614, 31816, 'lair_fix_position', '1'
    UNION ALL SELECT 228615, 31816, 'lair_invisible', '1'
    UNION ALL SELECT 228616, 31816, 'lair_wave_size', '2'
    UNION ALL SELECT 228617, 31816, 'lair_passive_waves', '3'
    UNION ALL SELECT 228618, 31816, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 228619, 31816, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 228620, 31816, 'lair_sight', '16'
    UNION ALL SELECT 228621, 31816, 'creature_xp', '0'
    UNION ALL SELECT 228622, 31816, 'creature_health', '1000'
    UNION ALL SELECT 228623, 31816, 'creature_strength', '1000'
    UNION ALL SELECT 228624, 31816, 'creature_constitution', '1000'
    UNION ALL SELECT 228625, 31817, 'lair_cell', '9686221'
    UNION ALL SELECT 228626, 31817, 'lair_slot_positions', '-67.0,-21.0,217.9;-69.0,-21.0,216.9;-67.0,-21.0,215.9'
    UNION ALL SELECT 228627, 31817, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 228628, 31817, 'lair_fix_position', '1'
    UNION ALL SELECT 228629, 31817, 'lair_invisible', '1'
    UNION ALL SELECT 228630, 31817, 'lair_wave_size', '3'
    UNION ALL SELECT 228631, 31817, 'lair_passive_waves', '3'
    UNION ALL SELECT 228632, 31817, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 228633, 31817, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 228634, 31817, 'lair_sight', '16'
    UNION ALL SELECT 228635, 31817, 'creature_xp', '0'
    UNION ALL SELECT 228636, 31817, 'creature_health', '1000'
    UNION ALL SELECT 228637, 31817, 'creature_strength', '1000'
    UNION ALL SELECT 228638, 31817, 'creature_constitution', '1000'
    UNION ALL SELECT 228639, 31818, 'lair_cell', '9686221'
    UNION ALL SELECT 228640, 31818, 'lair_slot_positions', '-98.0,-23.0,219.9;-99.0,-23.0,217.9'
    UNION ALL SELECT 228641, 31818, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 228642, 31818, 'lair_fix_position', '1'
    UNION ALL SELECT 228643, 31818, 'lair_invisible', '1'
    UNION ALL SELECT 228644, 31818, 'lair_wave_size', '2'
    UNION ALL SELECT 228645, 31818, 'lair_passive_waves', '3'
    UNION ALL SELECT 228646, 31818, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 228647, 31818, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 228648, 31818, 'lair_sight', '16'
    UNION ALL SELECT 228649, 31818, 'creature_xp', '0'
    UNION ALL SELECT 228650, 31818, 'creature_health', '1000'
    UNION ALL SELECT 228651, 31818, 'creature_strength', '1000'
    UNION ALL SELECT 228652, 31818, 'creature_constitution', '1000'
    UNION ALL SELECT 228653, 31819, 'lair_cell', '9686222'
    UNION ALL SELECT 228654, 31819, 'lair_slot_positions', '-10.4,-23.0,237.4;-8.4,-23.0,237.4;-10.4,-23.0,235.4'
    UNION ALL SELECT 228655, 31819, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 228656, 31819, 'lair_fix_position', '1'
    UNION ALL SELECT 228657, 31819, 'lair_invisible', '1'
    UNION ALL SELECT 228658, 31819, 'lair_wave_size', '3'
    UNION ALL SELECT 228659, 31819, 'lair_passive_waves', '3'
    UNION ALL SELECT 228660, 31819, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 228661, 31819, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 228662, 31819, 'lair_sight', '16'
    UNION ALL SELECT 228663, 31819, 'creature_xp', '0'
    UNION ALL SELECT 228664, 31819, 'creature_health', '1000'
    UNION ALL SELECT 228665, 31819, 'creature_strength', '1000'
    UNION ALL SELECT 228666, 31819, 'creature_constitution', '1000'
    UNION ALL SELECT 228667, 31820, 'lair_cell', '9686222'
    UNION ALL SELECT 228668, 31820, 'lair_slot_positions', '9.6,-23.0,218.4;11.6,-23.0,219.4'
    UNION ALL SELECT 228669, 31820, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 228670, 31820, 'lair_fix_position', '1'
    UNION ALL SELECT 228671, 31820, 'lair_invisible', '1'
    UNION ALL SELECT 228672, 31820, 'lair_wave_size', '2'
    UNION ALL SELECT 228673, 31820, 'lair_passive_waves', '3'
    UNION ALL SELECT 228674, 31820, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 228675, 31820, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 228676, 31820, 'lair_sight', '16'
    UNION ALL SELECT 228677, 31820, 'creature_xp', '0'
    UNION ALL SELECT 228678, 31820, 'creature_health', '1000'
    UNION ALL SELECT 228679, 31820, 'creature_strength', '1000'
    UNION ALL SELECT 228680, 31820, 'creature_constitution', '1000'
    UNION ALL SELECT 228681, 31821, 'lair_cell', '9686223'
    UNION ALL SELECT 228682, 31821, 'lair_slot_positions', '-78.6,-23.0,256.4;-78.6,-23.0,258.4;-76.6,-23.0,255.4'
    UNION ALL SELECT 228683, 31821, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 228684, 31821, 'lair_fix_position', '1'
    UNION ALL SELECT 228685, 31821, 'lair_invisible', '1'
    UNION ALL SELECT 228686, 31821, 'lair_wave_size', '3'
    UNION ALL SELECT 228687, 31821, 'lair_passive_waves', '3'
    UNION ALL SELECT 228688, 31821, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 228689, 31821, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 228690, 31821, 'lair_sight', '16'
    UNION ALL SELECT 228691, 31821, 'creature_xp', '0'
    UNION ALL SELECT 228692, 31821, 'creature_health', '1000'
    UNION ALL SELECT 228693, 31821, 'creature_strength', '1000'
    UNION ALL SELECT 228694, 31821, 'creature_constitution', '1000'
    UNION ALL SELECT 228695, 31822, 'lair_cell', '9686224'
    UNION ALL SELECT 228696, 31822, 'lair_slot_positions', '3.6,-23.0,270.4'
    UNION ALL SELECT 228697, 31822, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 228698, 31822, 'lair_fix_position', '1'
    UNION ALL SELECT 228699, 31822, 'lair_invisible', '1'
    UNION ALL SELECT 228700, 31822, 'lair_wave_size', '1'
    UNION ALL SELECT 228701, 31822, 'lair_passive_waves', '3'
    UNION ALL SELECT 228702, 31822, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 228703, 31822, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 228704, 31822, 'lair_sight', '16'
    UNION ALL SELECT 228705, 31822, 'creature_xp', '0'
    UNION ALL SELECT 228706, 31822, 'creature_health', '1000'
    UNION ALL SELECT 228707, 31822, 'creature_strength', '1000'
    UNION ALL SELECT 228708, 31822, 'creature_constitution', '1000'
    UNION ALL SELECT 228709, 31823, 'lair_cell', '9686224'
    UNION ALL SELECT 228710, 31823, 'lair_slot_positions', '7.6,-23.0,281.4'
    UNION ALL SELECT 228711, 31823, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 228712, 31823, 'lair_fix_position', '1'
    UNION ALL SELECT 228713, 31823, 'lair_invisible', '1'
    UNION ALL SELECT 228714, 31823, 'lair_wave_size', '1'
    UNION ALL SELECT 228715, 31823, 'lair_passive_waves', '3'
    UNION ALL SELECT 228716, 31823, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 228717, 31823, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 228718, 31823, 'lair_sight', '16'
    UNION ALL SELECT 228719, 31823, 'creature_xp', '0'
    UNION ALL SELECT 228720, 31823, 'creature_health', '1000'
    UNION ALL SELECT 228721, 31823, 'creature_strength', '1000'
    UNION ALL SELECT 228722, 31823, 'creature_constitution', '1000'
    UNION ALL SELECT 228723, 31824, 'lair_cell', '9686224'
    UNION ALL SELECT 228724, 31824, 'lair_slot_positions', '7.6,-23.0,259.4'
    UNION ALL SELECT 228725, 31824, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 228726, 31824, 'lair_fix_position', '1'
    UNION ALL SELECT 228727, 31824, 'lair_invisible', '1'
    UNION ALL SELECT 228728, 31824, 'lair_wave_size', '1'
    UNION ALL SELECT 228729, 31824, 'lair_passive_waves', '3'
    UNION ALL SELECT 228730, 31824, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 228731, 31824, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 228732, 31824, 'lair_sight', '16'
    UNION ALL SELECT 228733, 31824, 'creature_xp', '0'
    UNION ALL SELECT 228734, 31824, 'creature_health', '1000'
    UNION ALL SELECT 228735, 31824, 'creature_strength', '1000'
    UNION ALL SELECT 228736, 31824, 'creature_constitution', '1000'
    UNION ALL SELECT 228737, 31825, 'lair_cell', '9686224'
    UNION ALL SELECT 228738, 31825, 'lair_slot_positions', '-7.4,-23.0,274.4;-7.4,-23.0,272.4'
    UNION ALL SELECT 228739, 31825, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 228740, 31825, 'lair_fix_position', '1'
    UNION ALL SELECT 228741, 31825, 'lair_invisible', '1'
    UNION ALL SELECT 228742, 31825, 'lair_wave_size', '2'
    UNION ALL SELECT 228743, 31825, 'lair_passive_waves', '3'
    UNION ALL SELECT 228744, 31825, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 228745, 31825, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 228746, 31825, 'lair_sight', '16'
    UNION ALL SELECT 228747, 31825, 'creature_xp', '0'
    UNION ALL SELECT 228748, 31825, 'creature_health', '1000'
    UNION ALL SELECT 228749, 31825, 'creature_strength', '1000'
    UNION ALL SELECT 228750, 31825, 'creature_constitution', '1000'
    UNION ALL SELECT 228751, 31826, 'lair_cell', '9686225'
    UNION ALL SELECT 228752, 31826, 'lair_slot_positions', '45.7,-23.0,267.4;45.7,-23.0,265.4'
    UNION ALL SELECT 228753, 31826, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 228754, 31826, 'lair_fix_position', '1'
    UNION ALL SELECT 228755, 31826, 'lair_invisible', '1'
    UNION ALL SELECT 228756, 31826, 'lair_wave_size', '2'
    UNION ALL SELECT 228757, 31826, 'lair_passive_waves', '3'
    UNION ALL SELECT 228758, 31826, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 228759, 31826, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 228760, 31826, 'lair_sight', '16'
    UNION ALL SELECT 228761, 31826, 'creature_xp', '0'
    UNION ALL SELECT 228762, 31826, 'creature_health', '1000'
    UNION ALL SELECT 228763, 31826, 'creature_strength', '1000'
    UNION ALL SELECT 228764, 31826, 'creature_constitution', '1000'
    UNION ALL SELECT 228765, 31827, 'lair_cell', '9686225'
    UNION ALL SELECT 228766, 31827, 'lair_slot_positions', '42.7,-23.0,281.4;44.7,-23.0,281.4;42.7,-23.0,279.4'
    UNION ALL SELECT 228767, 31827, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 228768, 31827, 'lair_fix_position', '1'
    UNION ALL SELECT 228769, 31827, 'lair_invisible', '1'
    UNION ALL SELECT 228770, 31827, 'lair_wave_size', '3'
    UNION ALL SELECT 228771, 31827, 'lair_passive_waves', '3'
    UNION ALL SELECT 228772, 31827, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 228773, 31827, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 228774, 31827, 'lair_sight', '16'
    UNION ALL SELECT 228775, 31827, 'creature_xp', '0'
    UNION ALL SELECT 228776, 31827, 'creature_health', '1000'
    UNION ALL SELECT 228777, 31827, 'creature_strength', '1000'
    UNION ALL SELECT 228778, 31827, 'creature_constitution', '1000'
    UNION ALL SELECT 228779, 31828, 'lair_cell', '9686140'
    UNION ALL SELECT 228780, 31828, 'lair_slot_positions', '22.5,-12.0,23.4;20.5,-12.0,24.4'
    UNION ALL SELECT 228781, 31828, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 228782, 31828, 'lair_fix_position', '1'
    UNION ALL SELECT 228783, 31828, 'lair_invisible', '1'
    UNION ALL SELECT 228784, 31828, 'lair_wave_size', '2'
    UNION ALL SELECT 228785, 31828, 'lair_passive_waves', '3'
    UNION ALL SELECT 228786, 31828, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 228787, 31828, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 228788, 31828, 'lair_sight', '16'
    UNION ALL SELECT 228789, 31828, 'creature_xp', '0'
    UNION ALL SELECT 228790, 31828, 'creature_health', '1000'
    UNION ALL SELECT 228791, 31828, 'creature_strength', '1000'
    UNION ALL SELECT 228792, 31828, 'creature_constitution', '1000'
    UNION ALL SELECT 228793, 31829, 'lair_cell', '9686143'
    UNION ALL SELECT 228794, 31829, 'lair_slot_positions', '34.5,-12.0,65.3'
    UNION ALL SELECT 228795, 31829, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 228796, 31829, 'lair_fix_position', '1'
    UNION ALL SELECT 228797, 31829, 'lair_invisible', '1'
    UNION ALL SELECT 228798, 31829, 'lair_wave_size', '1'
    UNION ALL SELECT 228799, 31829, 'lair_passive_waves', '3'
    UNION ALL SELECT 228800, 31829, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 228801, 31829, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 228802, 31829, 'lair_sight', '16'
    UNION ALL SELECT 228803, 31829, 'creature_xp', '0'
    UNION ALL SELECT 228804, 31829, 'creature_health', '1000'
    UNION ALL SELECT 228805, 31829, 'creature_strength', '1000'
    UNION ALL SELECT 228806, 31829, 'creature_constitution', '1000'
    UNION ALL SELECT 228807, 31830, 'lair_cell', '9686144'
    UNION ALL SELECT 228808, 31830, 'lair_slot_positions', '5.5,-12.0,73.0;5.5,-12.0,75.0'
    UNION ALL SELECT 228809, 31830, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 228810, 31830, 'lair_fix_position', '1'
    UNION ALL SELECT 228811, 31830, 'lair_invisible', '1'
    UNION ALL SELECT 228812, 31830, 'lair_wave_size', '2'
    UNION ALL SELECT 228813, 31830, 'lair_passive_waves', '3'
    UNION ALL SELECT 228814, 31830, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 228815, 31830, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 228816, 31830, 'lair_sight', '16'
    UNION ALL SELECT 228817, 31830, 'creature_xp', '0'
    UNION ALL SELECT 228818, 31830, 'creature_health', '1000'
    UNION ALL SELECT 228819, 31830, 'creature_strength', '1000'
    UNION ALL SELECT 228820, 31830, 'creature_constitution', '1000'
    UNION ALL SELECT 228821, 31831, 'lair_cell', '9686148'
    UNION ALL SELECT 228822, 31831, 'lair_slot_positions', '15.5,-12.0,104.1;13.5,-12.0,104.1'
    UNION ALL SELECT 228823, 31831, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 228824, 31831, 'lair_fix_position', '1'
    UNION ALL SELECT 228825, 31831, 'lair_invisible', '1'
    UNION ALL SELECT 228826, 31831, 'lair_wave_size', '2'
    UNION ALL SELECT 228827, 31831, 'lair_passive_waves', '3'
    UNION ALL SELECT 228828, 31831, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 228829, 31831, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 228830, 31831, 'lair_sight', '16'
    UNION ALL SELECT 228831, 31831, 'creature_xp', '0'
    UNION ALL SELECT 228832, 31831, 'creature_health', '1000'
    UNION ALL SELECT 228833, 31831, 'creature_strength', '1000'
    UNION ALL SELECT 228834, 31831, 'creature_constitution', '1000'
    UNION ALL SELECT 228835, 31832, 'lair_cell', '9686149'
    UNION ALL SELECT 228836, 31832, 'lair_slot_positions', '0.6,-12.0,115.0;-1.4,-12.0,115.0;0.6,-12.0,117.0'
    UNION ALL SELECT 228837, 31832, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 228838, 31832, 'lair_fix_position', '1'
    UNION ALL SELECT 228839, 31832, 'lair_invisible', '1'
    UNION ALL SELECT 228840, 31832, 'lair_wave_size', '3'
    UNION ALL SELECT 228841, 31832, 'lair_passive_waves', '3'
    UNION ALL SELECT 228842, 31832, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 228843, 31832, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 228844, 31832, 'lair_sight', '16'
    UNION ALL SELECT 228845, 31832, 'creature_xp', '0'
    UNION ALL SELECT 228846, 31832, 'creature_health', '1000'
    UNION ALL SELECT 228847, 31832, 'creature_strength', '1000'
    UNION ALL SELECT 228848, 31832, 'creature_constitution', '1000'
    UNION ALL SELECT 228849, 31833, 'lair_cell', '9686150'
    UNION ALL SELECT 228850, 31833, 'lair_slot_positions', '-15.4,-12.0,94.1;-13.4,-12.0,94.1'
    UNION ALL SELECT 228851, 31833, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 228852, 31833, 'lair_fix_position', '1'
    UNION ALL SELECT 228853, 31833, 'lair_invisible', '1'
    UNION ALL SELECT 228854, 31833, 'lair_wave_size', '2'
    UNION ALL SELECT 228855, 31833, 'lair_passive_waves', '3'
    UNION ALL SELECT 228856, 31833, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 228857, 31833, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 228858, 31833, 'lair_sight', '16'
    UNION ALL SELECT 228859, 31833, 'creature_xp', '0'
    UNION ALL SELECT 228860, 31833, 'creature_health', '1000'
    UNION ALL SELECT 228861, 31833, 'creature_strength', '1000'
    UNION ALL SELECT 228862, 31833, 'creature_constitution', '1000'
    UNION ALL SELECT 228863, 31834, 'lair_cell', '9686153'
    UNION ALL SELECT 228864, 31834, 'lair_slot_positions', '46.5,-20.0,106.4;46.5,-20.0,108.4'
    UNION ALL SELECT 228865, 31834, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 228866, 31834, 'lair_fix_position', '1'
    UNION ALL SELECT 228867, 31834, 'lair_invisible', '1'
    UNION ALL SELECT 228868, 31834, 'lair_wave_size', '2'
    UNION ALL SELECT 228869, 31834, 'lair_passive_waves', '3'
    UNION ALL SELECT 228870, 31834, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 228871, 31834, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 228872, 31834, 'lair_sight', '16'
    UNION ALL SELECT 228873, 31834, 'creature_xp', '0'
    UNION ALL SELECT 228874, 31834, 'creature_health', '1000'
    UNION ALL SELECT 228875, 31834, 'creature_strength', '1000'
    UNION ALL SELECT 228876, 31834, 'creature_constitution', '1000'
    UNION ALL SELECT 228877, 31835, 'lair_cell', '9686155'
    UNION ALL SELECT 228878, 31835, 'lair_slot_positions', '49.8,-20.0,156.0;51.8,-20.0,156.0;48.8,-20.0,154.0'
    UNION ALL SELECT 228879, 31835, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 228880, 31835, 'lair_fix_position', '1'
    UNION ALL SELECT 228881, 31835, 'lair_invisible', '1'
    UNION ALL SELECT 228882, 31835, 'lair_wave_size', '3'
    UNION ALL SELECT 228883, 31835, 'lair_passive_waves', '3'
    UNION ALL SELECT 228884, 31835, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 228885, 31835, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 228886, 31835, 'lair_sight', '16'
    UNION ALL SELECT 228887, 31835, 'creature_xp', '0'
    UNION ALL SELECT 228888, 31835, 'creature_health', '1000'
    UNION ALL SELECT 228889, 31835, 'creature_strength', '1000'
    UNION ALL SELECT 228890, 31835, 'creature_constitution', '1000'
    UNION ALL SELECT 228891, 31836, 'lair_cell', '9686157'
    UNION ALL SELECT 228892, 31836, 'lair_slot_positions', '84.5,-20.0,130.2;83.5,-20.0,128.2'
    UNION ALL SELECT 228893, 31836, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 228894, 31836, 'lair_fix_position', '1'
    UNION ALL SELECT 228895, 31836, 'lair_invisible', '1'
    UNION ALL SELECT 228896, 31836, 'lair_wave_size', '2'
    UNION ALL SELECT 228897, 31836, 'lair_passive_waves', '3'
    UNION ALL SELECT 228898, 31836, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 228899, 31836, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 228900, 31836, 'lair_sight', '16'
    UNION ALL SELECT 228901, 31836, 'creature_xp', '0'
    UNION ALL SELECT 228902, 31836, 'creature_health', '1000'
    UNION ALL SELECT 228903, 31836, 'creature_strength', '1000'
    UNION ALL SELECT 228904, 31836, 'creature_constitution', '1000'
    UNION ALL SELECT 228905, 31837, 'lair_cell', '9686158'
    UNION ALL SELECT 228906, 31837, 'lair_slot_positions', '103.5,-20.0,156.0;103.5,-20.0,154.0'
    UNION ALL SELECT 228907, 31837, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 228908, 31837, 'lair_fix_position', '1'
    UNION ALL SELECT 228909, 31837, 'lair_invisible', '1'
    UNION ALL SELECT 228910, 31837, 'lair_wave_size', '2'
    UNION ALL SELECT 228911, 31837, 'lair_passive_waves', '3'
    UNION ALL SELECT 228912, 31837, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 228913, 31837, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 228914, 31837, 'lair_sight', '16'
    UNION ALL SELECT 228915, 31837, 'creature_xp', '0'
    UNION ALL SELECT 228916, 31837, 'creature_health', '1000'
    UNION ALL SELECT 228917, 31837, 'creature_strength', '1000'
    UNION ALL SELECT 228918, 31837, 'creature_constitution', '1000'
    UNION ALL SELECT 228919, 31838, 'lair_cell', '9686159'
    UNION ALL SELECT 228920, 31838, 'lair_slot_positions', '104.5,-20.0,126.0;102.5,-20.0,126.0;104.5,-20.0,128.0'
    UNION ALL SELECT 228921, 31838, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 228922, 31838, 'lair_fix_position', '1'
    UNION ALL SELECT 228923, 31838, 'lair_invisible', '1'
    UNION ALL SELECT 228924, 31838, 'lair_wave_size', '3'
    UNION ALL SELECT 228925, 31838, 'lair_passive_waves', '3'
    UNION ALL SELECT 228926, 31838, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 228927, 31838, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 228928, 31838, 'lair_sight', '16'
    UNION ALL SELECT 228929, 31838, 'creature_xp', '0'
    UNION ALL SELECT 228930, 31838, 'creature_health', '1000'
    UNION ALL SELECT 228931, 31838, 'creature_strength', '1000'
    UNION ALL SELECT 228932, 31838, 'creature_constitution', '1000'
    UNION ALL SELECT 228933, 31839, 'lair_cell', '9686160'
    UNION ALL SELECT 228934, 31839, 'lair_slot_positions', '96.5,-20.0,106.0;94.5,-20.0,106.0'
    UNION ALL SELECT 228935, 31839, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 228936, 31839, 'lair_fix_position', '1'
    UNION ALL SELECT 228937, 31839, 'lair_invisible', '1'
    UNION ALL SELECT 228938, 31839, 'lair_wave_size', '2'
    UNION ALL SELECT 228939, 31839, 'lair_passive_waves', '3'
    UNION ALL SELECT 228940, 31839, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 228941, 31839, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 228942, 31839, 'lair_sight', '16'
    UNION ALL SELECT 228943, 31839, 'creature_xp', '0'
    UNION ALL SELECT 228944, 31839, 'creature_health', '1000'
    UNION ALL SELECT 228945, 31839, 'creature_strength', '1000'
    UNION ALL SELECT 228946, 31839, 'creature_constitution', '1000'
    UNION ALL SELECT 228947, 31840, 'lair_cell', '9686161'
    UNION ALL SELECT 228948, 31840, 'lair_slot_positions', '65.5,-20.0,115.0;63.5,-20.0,115.0'
    UNION ALL SELECT 228949, 31840, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 228950, 31840, 'lair_fix_position', '1'
    UNION ALL SELECT 228951, 31840, 'lair_invisible', '1'
    UNION ALL SELECT 228952, 31840, 'lair_wave_size', '2'
    UNION ALL SELECT 228953, 31840, 'lair_passive_waves', '3'
    UNION ALL SELECT 228954, 31840, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 228955, 31840, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 228956, 31840, 'lair_sight', '16'
    UNION ALL SELECT 228957, 31840, 'creature_xp', '0'
    UNION ALL SELECT 228958, 31840, 'creature_health', '1000'
    UNION ALL SELECT 228959, 31840, 'creature_strength', '1000'
    UNION ALL SELECT 228960, 31840, 'creature_constitution', '1000'
    UNION ALL SELECT 228961, 31841, 'lair_cell', '9686162'
    UNION ALL SELECT 228962, 31841, 'lair_slot_positions', '63.5,-20.0,134.0;61.5,-20.0,134.0;64.5,-20.0,132.0'
    UNION ALL SELECT 228963, 31841, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 228964, 31841, 'lair_fix_position', '1'
    UNION ALL SELECT 228965, 31841, 'lair_invisible', '1'
    UNION ALL SELECT 228966, 31841, 'lair_wave_size', '3'
    UNION ALL SELECT 228967, 31841, 'lair_passive_waves', '3'
    UNION ALL SELECT 228968, 31841, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 228969, 31841, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 228970, 31841, 'lair_sight', '16'
    UNION ALL SELECT 228971, 31841, 'creature_xp', '0'
    UNION ALL SELECT 228972, 31841, 'creature_health', '1000'
    UNION ALL SELECT 228973, 31841, 'creature_strength', '1000'
    UNION ALL SELECT 228974, 31841, 'creature_constitution', '1000'
    UNION ALL SELECT 228975, 31842, 'lair_cell', '9686163'
    UNION ALL SELECT 228976, 31842, 'lair_slot_positions', '22.5,-20.0,38.1;20.5,-20.0,39.1'
    UNION ALL SELECT 228977, 31842, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 228978, 31842, 'lair_fix_position', '1'
    UNION ALL SELECT 228979, 31842, 'lair_invisible', '1'
    UNION ALL SELECT 228980, 31842, 'lair_wave_size', '2'
    UNION ALL SELECT 228981, 31842, 'lair_passive_waves', '3'
    UNION ALL SELECT 228982, 31842, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 228983, 31842, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 228984, 31842, 'lair_sight', '16'
    UNION ALL SELECT 228985, 31842, 'creature_xp', '0'
    UNION ALL SELECT 228986, 31842, 'creature_health', '1000'
    UNION ALL SELECT 228987, 31842, 'creature_strength', '1000'
    UNION ALL SELECT 228988, 31842, 'creature_constitution', '1000'
    UNION ALL SELECT 228989, 31843, 'lair_cell', '9686163'
    UNION ALL SELECT 228990, 31843, 'lair_slot_positions', '16.5,-20.0,79.1;18.5,-20.0,79.1'
    UNION ALL SELECT 228991, 31843, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 228992, 31843, 'lair_fix_position', '1'
    UNION ALL SELECT 228993, 31843, 'lair_invisible', '1'
    UNION ALL SELECT 228994, 31843, 'lair_wave_size', '2'
    UNION ALL SELECT 228995, 31843, 'lair_passive_waves', '3'
    UNION ALL SELECT 228996, 31843, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 228997, 31843, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 228998, 31843, 'lair_sight', '16'
    UNION ALL SELECT 228999, 31843, 'creature_xp', '0'
    UNION ALL SELECT 229000, 31843, 'creature_health', '1000'
    UNION ALL SELECT 229001, 31843, 'creature_strength', '1000'
    UNION ALL SELECT 229002, 31843, 'creature_constitution', '1000'
    UNION ALL SELECT 229003, 31844, 'lair_cell', '9686163'
    UNION ALL SELECT 229004, 31844, 'lair_slot_positions', '-1.5,-20.0,58.1;-1.5,-20.0,56.1;0.5,-20.0,58.1'
    UNION ALL SELECT 229005, 31844, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 229006, 31844, 'lair_fix_position', '1'
    UNION ALL SELECT 229007, 31844, 'lair_invisible', '1'
    UNION ALL SELECT 229008, 31844, 'lair_wave_size', '3'
    UNION ALL SELECT 229009, 31844, 'lair_passive_waves', '3'
    UNION ALL SELECT 229010, 31844, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 229011, 31844, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 229012, 31844, 'lair_sight', '16'
    UNION ALL SELECT 229013, 31844, 'creature_xp', '0'
    UNION ALL SELECT 229014, 31844, 'creature_health', '1000'
    UNION ALL SELECT 229015, 31844, 'creature_strength', '1000'
    UNION ALL SELECT 229016, 31844, 'creature_constitution', '1000'
    UNION ALL SELECT 229017, 31845, 'lair_cell', '9686165'
    UNION ALL SELECT 229018, 31845, 'lair_slot_positions', '-10.5,-20.0,104.0;-10.5,-20.0,106.0'
    UNION ALL SELECT 229019, 31845, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 229020, 31845, 'lair_fix_position', '1'
    UNION ALL SELECT 229021, 31845, 'lair_invisible', '1'
    UNION ALL SELECT 229022, 31845, 'lair_wave_size', '2'
    UNION ALL SELECT 229023, 31845, 'lair_passive_waves', '3'
    UNION ALL SELECT 229024, 31845, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 229025, 31845, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 229026, 31845, 'lair_sight', '16'
    UNION ALL SELECT 229027, 31845, 'creature_xp', '0'
    UNION ALL SELECT 229028, 31845, 'creature_health', '1000'
    UNION ALL SELECT 229029, 31845, 'creature_strength', '1000'
    UNION ALL SELECT 229030, 31845, 'creature_constitution', '1000'
    UNION ALL SELECT 229031, 31846, 'lair_cell', '9686165'
    UNION ALL SELECT 229032, 31846, 'lair_slot_positions', '22.5,-20.0,128.0;20.5,-20.0,128.0'
    UNION ALL SELECT 229033, 31846, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 229034, 31846, 'lair_fix_position', '1'
    UNION ALL SELECT 229035, 31846, 'lair_invisible', '1'
    UNION ALL SELECT 229036, 31846, 'lair_wave_size', '2'
    UNION ALL SELECT 229037, 31846, 'lair_passive_waves', '3'
    UNION ALL SELECT 229038, 31846, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 229039, 31846, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 229040, 31846, 'lair_sight', '16'
    UNION ALL SELECT 229041, 31846, 'creature_xp', '0'
    UNION ALL SELECT 229042, 31846, 'creature_health', '1000'
    UNION ALL SELECT 229043, 31846, 'creature_strength', '1000'
    UNION ALL SELECT 229044, 31846, 'creature_constitution', '1000'
    UNION ALL SELECT 229045, 31847, 'lair_cell', '9686165'
    UNION ALL SELECT 229046, 31847, 'lair_slot_positions', '19.5,-20.0,101.0;17.5,-20.0,101.0;18.5,-20.0,103.0'
    UNION ALL SELECT 229047, 31847, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 229048, 31847, 'lair_fix_position', '1'
    UNION ALL SELECT 229049, 31847, 'lair_invisible', '1'
    UNION ALL SELECT 229050, 31847, 'lair_wave_size', '3'
    UNION ALL SELECT 229051, 31847, 'lair_passive_waves', '3'
    UNION ALL SELECT 229052, 31847, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 229053, 31847, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 229054, 31847, 'lair_sight', '16'
    UNION ALL SELECT 229055, 31847, 'creature_xp', '0'
    UNION ALL SELECT 229056, 31847, 'creature_health', '1000'
    UNION ALL SELECT 229057, 31847, 'creature_strength', '1000'
    UNION ALL SELECT 229058, 31847, 'creature_constitution', '1000'
    UNION ALL SELECT 229059, 31848, 'lair_cell', '9686165'
    UNION ALL SELECT 229060, 31848, 'lair_slot_positions', '-4.5,-20.0,128.0;-2.5,-20.0,128.0'
    UNION ALL SELECT 229061, 31848, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 229062, 31848, 'lair_fix_position', '1'
    UNION ALL SELECT 229063, 31848, 'lair_invisible', '1'
    UNION ALL SELECT 229064, 31848, 'lair_wave_size', '2'
    UNION ALL SELECT 229065, 31848, 'lair_passive_waves', '3'
    UNION ALL SELECT 229066, 31848, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 229067, 31848, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 229068, 31848, 'lair_sight', '16'
    UNION ALL SELECT 229069, 31848, 'creature_xp', '0'
    UNION ALL SELECT 229070, 31848, 'creature_health', '1000'
    UNION ALL SELECT 229071, 31848, 'creature_strength', '1000'
    UNION ALL SELECT 229072, 31848, 'creature_constitution', '1000'
    UNION ALL SELECT 229073, 31849, 'lair_cell', '9686168'
    UNION ALL SELECT 229074, 31849, 'lair_slot_positions', '46.5,-20.0,38.0;44.5,-20.0,38.0'
    UNION ALL SELECT 229075, 31849, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 229076, 31849, 'lair_fix_position', '1'
    UNION ALL SELECT 229077, 31849, 'lair_invisible', '1'
    UNION ALL SELECT 229078, 31849, 'lair_wave_size', '2'
    UNION ALL SELECT 229079, 31849, 'lair_passive_waves', '3'
    UNION ALL SELECT 229080, 31849, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 229081, 31849, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 229082, 31849, 'lair_sight', '16'
    UNION ALL SELECT 229083, 31849, 'creature_xp', '0'
    UNION ALL SELECT 229084, 31849, 'creature_health', '1000'
    UNION ALL SELECT 229085, 31849, 'creature_strength', '1000'
    UNION ALL SELECT 229086, 31849, 'creature_constitution', '1000'
    UNION ALL SELECT 229087, 31850, 'lair_cell', '9686168'
    UNION ALL SELECT 229088, 31850, 'lair_slot_positions', '70.5,-20.0,15.0;68.5,-20.0,15.0;70.5,-20.0,17.0'
    UNION ALL SELECT 229089, 31850, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 229090, 31850, 'lair_fix_position', '1'
    UNION ALL SELECT 229091, 31850, 'lair_invisible', '1'
    UNION ALL SELECT 229092, 31850, 'lair_wave_size', '3'
    UNION ALL SELECT 229093, 31850, 'lair_passive_waves', '3'
    UNION ALL SELECT 229094, 31850, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 229095, 31850, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 229096, 31850, 'lair_sight', '16'
    UNION ALL SELECT 229097, 31850, 'creature_xp', '0'
    UNION ALL SELECT 229098, 31850, 'creature_health', '1000'
    UNION ALL SELECT 229099, 31850, 'creature_strength', '1000'
    UNION ALL SELECT 229100, 31850, 'creature_constitution', '1000'
    UNION ALL SELECT 229101, 31851, 'lair_cell', '9686169'
    UNION ALL SELECT 229102, 31851, 'lair_slot_positions', '68.5,-20.0,57.0;69.5,-20.0,55.0'
    UNION ALL SELECT 229103, 31851, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 229104, 31851, 'lair_fix_position', '1'
    UNION ALL SELECT 229105, 31851, 'lair_invisible', '1'
    UNION ALL SELECT 229106, 31851, 'lair_wave_size', '2'
    UNION ALL SELECT 229107, 31851, 'lair_passive_waves', '3'
    UNION ALL SELECT 229108, 31851, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 229109, 31851, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 229110, 31851, 'lair_sight', '16'
    UNION ALL SELECT 229111, 31851, 'creature_xp', '0'
    UNION ALL SELECT 229112, 31851, 'creature_health', '1000'
    UNION ALL SELECT 229113, 31851, 'creature_strength', '1000'
    UNION ALL SELECT 229114, 31851, 'creature_constitution', '1000'
    UNION ALL SELECT 229115, 31852, 'lair_cell', '9686171'
    UNION ALL SELECT 229116, 31852, 'lair_slot_positions', '68.8,-50.0,58.0;70.8,-50.0,58.0'
    UNION ALL SELECT 229117, 31852, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 229118, 31852, 'lair_fix_position', '1'
    UNION ALL SELECT 229119, 31852, 'lair_invisible', '1'
    UNION ALL SELECT 229120, 31852, 'lair_wave_size', '2'
    UNION ALL SELECT 229121, 31852, 'lair_passive_waves', '3'
    UNION ALL SELECT 229122, 31852, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 229123, 31852, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 229124, 31852, 'lair_sight', '16'
    UNION ALL SELECT 229125, 31852, 'creature_xp', '0'
    UNION ALL SELECT 229126, 31852, 'creature_health', '1000'
    UNION ALL SELECT 229127, 31852, 'creature_strength', '1000'
    UNION ALL SELECT 229128, 31852, 'creature_constitution', '1000'
    UNION ALL SELECT 229129, 31853, 'lair_cell', '9686174'
    UNION ALL SELECT 229130, 31853, 'lair_slot_positions', '44.5,-50.0,-4.0;42.5,-50.0,-4.0'
    UNION ALL SELECT 229131, 31853, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 229132, 31853, 'lair_fix_position', '1'
    UNION ALL SELECT 229133, 31853, 'lair_invisible', '1'
    UNION ALL SELECT 229134, 31853, 'lair_wave_size', '2'
    UNION ALL SELECT 229135, 31853, 'lair_passive_waves', '3'
    UNION ALL SELECT 229136, 31853, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 229137, 31853, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 229138, 31853, 'lair_sight', '16'
    UNION ALL SELECT 229139, 31853, 'creature_xp', '0'
    UNION ALL SELECT 229140, 31853, 'creature_health', '1000'
    UNION ALL SELECT 229141, 31853, 'creature_strength', '1000'
    UNION ALL SELECT 229142, 31853, 'creature_constitution', '1000'
    UNION ALL SELECT 229143, 31854, 'lair_cell', '9686175'
    UNION ALL SELECT 229144, 31854, 'lair_slot_positions', '34.8,-50.0,23.0;34.8,-50.0,21.0;32.8,-50.0,23.0'
    UNION ALL SELECT 229145, 31854, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 229146, 31854, 'lair_fix_position', '1'
    UNION ALL SELECT 229147, 31854, 'lair_invisible', '1'
    UNION ALL SELECT 229148, 31854, 'lair_wave_size', '3'
    UNION ALL SELECT 229149, 31854, 'lair_passive_waves', '3'
    UNION ALL SELECT 229150, 31854, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 229151, 31854, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 229152, 31854, 'lair_sight', '16'
    UNION ALL SELECT 229153, 31854, 'creature_xp', '0'
    UNION ALL SELECT 229154, 31854, 'creature_health', '1000'
    UNION ALL SELECT 229155, 31854, 'creature_strength', '1000'
    UNION ALL SELECT 229156, 31854, 'creature_constitution', '1000'
    UNION ALL SELECT 229157, 31855, 'lair_cell', '9686177'
    UNION ALL SELECT 229158, 31855, 'lair_slot_positions', '25.5,-50.0,79.0;23.5,-50.0,80.0'
    UNION ALL SELECT 229159, 31855, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 229160, 31855, 'lair_fix_position', '1'
    UNION ALL SELECT 229161, 31855, 'lair_invisible', '1'
    UNION ALL SELECT 229162, 31855, 'lair_wave_size', '2'
    UNION ALL SELECT 229163, 31855, 'lair_passive_waves', '3'
    UNION ALL SELECT 229164, 31855, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 229165, 31855, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 229166, 31855, 'lair_sight', '16'
    UNION ALL SELECT 229167, 31855, 'creature_xp', '0'
    UNION ALL SELECT 229168, 31855, 'creature_health', '1000'
    UNION ALL SELECT 229169, 31855, 'creature_strength', '1000'
    UNION ALL SELECT 229170, 31855, 'creature_constitution', '1000'
    UNION ALL SELECT 229171, 31856, 'lair_cell', '9686177'
    UNION ALL SELECT 229172, 31856, 'lair_slot_positions', '4.5,-50.0,52.0;6.5,-50.0,52.0'
    UNION ALL SELECT 229173, 31856, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 229174, 31856, 'lair_fix_position', '1'
    UNION ALL SELECT 229175, 31856, 'lair_invisible', '1'
    UNION ALL SELECT 229176, 31856, 'lair_wave_size', '2'
    UNION ALL SELECT 229177, 31856, 'lair_passive_waves', '3'
    UNION ALL SELECT 229178, 31856, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 229179, 31856, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 229180, 31856, 'lair_sight', '16'
    UNION ALL SELECT 229181, 31856, 'creature_xp', '0'
    UNION ALL SELECT 229182, 31856, 'creature_health', '1000'
    UNION ALL SELECT 229183, 31856, 'creature_strength', '1000'
    UNION ALL SELECT 229184, 31856, 'creature_constitution', '1000'
    UNION ALL SELECT 229185, 31857, 'lair_cell', '9686177'
    UNION ALL SELECT 229186, 31857, 'lair_slot_positions', '3.5,-50.0,90.0;3.5,-50.0,88.0'
    UNION ALL SELECT 229187, 31857, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 229188, 31857, 'lair_fix_position', '1'
    UNION ALL SELECT 229189, 31857, 'lair_invisible', '1'
    UNION ALL SELECT 229190, 31857, 'lair_wave_size', '2'
    UNION ALL SELECT 229191, 31857, 'lair_passive_waves', '3'
    UNION ALL SELECT 229192, 31857, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 229193, 31857, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 229194, 31857, 'lair_sight', '16'
    UNION ALL SELECT 229195, 31857, 'creature_xp', '0'
    UNION ALL SELECT 229196, 31857, 'creature_health', '1000'
    UNION ALL SELECT 229197, 31857, 'creature_strength', '1000'
    UNION ALL SELECT 229198, 31857, 'creature_constitution', '1000'
    UNION ALL SELECT 229199, 31858, 'lair_cell', '9686177'
    UNION ALL SELECT 229200, 31858, 'lair_slot_positions', '30.5,-50.0,58.0;30.5,-50.0,56.0'
    UNION ALL SELECT 229201, 31858, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 229202, 31858, 'lair_fix_position', '1'
    UNION ALL SELECT 229203, 31858, 'lair_invisible', '1'
    UNION ALL SELECT 229204, 31858, 'lair_wave_size', '2'
    UNION ALL SELECT 229205, 31858, 'lair_passive_waves', '3'
    UNION ALL SELECT 229206, 31858, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 229207, 31858, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 229208, 31858, 'lair_sight', '16'
    UNION ALL SELECT 229209, 31858, 'creature_xp', '0'
    UNION ALL SELECT 229210, 31858, 'creature_health', '1000'
    UNION ALL SELECT 229211, 31858, 'creature_strength', '1000'
    UNION ALL SELECT 229212, 31858, 'creature_constitution', '1000'
    UNION ALL SELECT 229213, 31859, 'lair_cell', '9686179'
    UNION ALL SELECT 229214, 31859, 'lair_slot_positions', '-135.1,-50.0,87.0;-133.1,-50.0,87.0'
    UNION ALL SELECT 229215, 31859, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 229216, 31859, 'lair_fix_position', '1'
    UNION ALL SELECT 229217, 31859, 'lair_invisible', '1'
    UNION ALL SELECT 229218, 31859, 'lair_wave_size', '2'
    UNION ALL SELECT 229219, 31859, 'lair_passive_waves', '3'
    UNION ALL SELECT 229220, 31859, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 229221, 31859, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 229222, 31859, 'lair_sight', '16'
    UNION ALL SELECT 229223, 31859, 'creature_xp', '0'
    UNION ALL SELECT 229224, 31859, 'creature_health', '1000'
    UNION ALL SELECT 229225, 31859, 'creature_strength', '1000'
    UNION ALL SELECT 229226, 31859, 'creature_constitution', '1000'
    UNION ALL SELECT 229227, 31860, 'lair_cell', '9686179'
    UNION ALL SELECT 229228, 31860, 'lair_slot_positions', '-29.1,-50.0,24.0;-29.1,-50.0,26.0'
    UNION ALL SELECT 229229, 31860, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 229230, 31860, 'lair_fix_position', '1'
    UNION ALL SELECT 229231, 31860, 'lair_invisible', '1'
    UNION ALL SELECT 229232, 31860, 'lair_wave_size', '2'
    UNION ALL SELECT 229233, 31860, 'lair_passive_waves', '3'
    UNION ALL SELECT 229234, 31860, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 229235, 31860, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 229236, 31860, 'lair_sight', '16'
    UNION ALL SELECT 229237, 31860, 'creature_xp', '0'
    UNION ALL SELECT 229238, 31860, 'creature_health', '1000'
    UNION ALL SELECT 229239, 31860, 'creature_strength', '1000'
    UNION ALL SELECT 229240, 31860, 'creature_constitution', '1000'
    UNION ALL SELECT 229241, 31861, 'lair_cell', '9686179'
    UNION ALL SELECT 229242, 31861, 'lair_slot_positions', '-117.1,-50.0,20.0;-119.1,-50.0,20.0'
    UNION ALL SELECT 229243, 31861, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 229244, 31861, 'lair_fix_position', '1'
    UNION ALL SELECT 229245, 31861, 'lair_invisible', '1'
    UNION ALL SELECT 229246, 31861, 'lair_wave_size', '2'
    UNION ALL SELECT 229247, 31861, 'lair_passive_waves', '3'
    UNION ALL SELECT 229248, 31861, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 229249, 31861, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 229250, 31861, 'lair_sight', '16'
    UNION ALL SELECT 229251, 31861, 'creature_xp', '0'
    UNION ALL SELECT 229252, 31861, 'creature_health', '1000'
    UNION ALL SELECT 229253, 31861, 'creature_strength', '1000'
    UNION ALL SELECT 229254, 31861, 'creature_constitution', '1000'
    UNION ALL SELECT 229255, 31862, 'lair_cell', '9686179'
    UNION ALL SELECT 229256, 31862, 'lair_slot_positions', '-62.1,-50.0,87.0;-60.1,-50.0,87.0'
    UNION ALL SELECT 229257, 31862, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 229258, 31862, 'lair_fix_position', '1'
    UNION ALL SELECT 229259, 31862, 'lair_invisible', '1'
    UNION ALL SELECT 229260, 31862, 'lair_wave_size', '2'
    UNION ALL SELECT 229261, 31862, 'lair_passive_waves', '3'
    UNION ALL SELECT 229262, 31862, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 229263, 31862, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 229264, 31862, 'lair_sight', '16'
    UNION ALL SELECT 229265, 31862, 'creature_xp', '0'
    UNION ALL SELECT 229266, 31862, 'creature_health', '1000'
    UNION ALL SELECT 229267, 31862, 'creature_strength', '1000'
    UNION ALL SELECT 229268, 31862, 'creature_constitution', '1000'
    UNION ALL SELECT 229269, 31863, 'lair_cell', '9686182'
    UNION ALL SELECT 229270, 31863, 'lair_slot_positions', '-40.0,-50.0,2.0;-42.0,-50.0,2.0'
    UNION ALL SELECT 229271, 31863, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 229272, 31863, 'lair_fix_position', '1'
    UNION ALL SELECT 229273, 31863, 'lair_invisible', '1'
    UNION ALL SELECT 229274, 31863, 'lair_wave_size', '2'
    UNION ALL SELECT 229275, 31863, 'lair_passive_waves', '3'
    UNION ALL SELECT 229276, 31863, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 229277, 31863, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 229278, 31863, 'lair_sight', '16'
    UNION ALL SELECT 229279, 31863, 'creature_xp', '0'
    UNION ALL SELECT 229280, 31863, 'creature_health', '1000'
    UNION ALL SELECT 229281, 31863, 'creature_strength', '1000'
    UNION ALL SELECT 229282, 31863, 'creature_constitution', '1000'
    UNION ALL SELECT 229283, 31864, 'lair_cell', '9686183'
    UNION ALL SELECT 229284, 31864, 'lair_slot_positions', '-69.1,-50.0,117.5'
    UNION ALL SELECT 229285, 31864, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 229286, 31864, 'lair_fix_position', '1'
    UNION ALL SELECT 229287, 31864, 'lair_invisible', '1'
    UNION ALL SELECT 229288, 31864, 'lair_wave_size', '1'
    UNION ALL SELECT 229289, 31864, 'lair_passive_waves', '3'
    UNION ALL SELECT 229290, 31864, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 229291, 31864, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 229292, 31864, 'lair_sight', '16'
    UNION ALL SELECT 229293, 31864, 'creature_xp', '0'
    UNION ALL SELECT 229294, 31864, 'creature_health', '1000'
    UNION ALL SELECT 229295, 31864, 'creature_strength', '1000'
    UNION ALL SELECT 229296, 31864, 'creature_constitution', '1000'
    UNION ALL SELECT 229297, 31865, 'lair_cell', '9686183'
    UNION ALL SELECT 229298, 31865, 'lair_slot_positions', '-58.1,-50.0,113.5'
    UNION ALL SELECT 229299, 31865, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 229300, 31865, 'lair_fix_position', '1'
    UNION ALL SELECT 229301, 31865, 'lair_invisible', '1'
    UNION ALL SELECT 229302, 31865, 'lair_wave_size', '1'
    UNION ALL SELECT 229303, 31865, 'lair_passive_waves', '3'
    UNION ALL SELECT 229304, 31865, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 229305, 31865, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 229306, 31865, 'lair_sight', '16'
    UNION ALL SELECT 229307, 31865, 'creature_xp', '0'
    UNION ALL SELECT 229308, 31865, 'creature_health', '1000'
    UNION ALL SELECT 229309, 31865, 'creature_strength', '1000'
    UNION ALL SELECT 229310, 31865, 'creature_constitution', '1000'
    UNION ALL SELECT 229311, 31866, 'lair_cell', '9686183'
    UNION ALL SELECT 229312, 31866, 'lair_slot_positions', '-61.1,-50.0,121.5;-61.1,-50.0,119.5'
    UNION ALL SELECT 229313, 31866, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 229314, 31866, 'lair_fix_position', '1'
    UNION ALL SELECT 229315, 31866, 'lair_invisible', '1'
    UNION ALL SELECT 229316, 31866, 'lair_wave_size', '2'
    UNION ALL SELECT 229317, 31866, 'lair_passive_waves', '3'
    UNION ALL SELECT 229318, 31866, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 229319, 31866, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 229320, 31866, 'lair_sight', '16'
    UNION ALL SELECT 229321, 31866, 'creature_xp', '0'
    UNION ALL SELECT 229322, 31866, 'creature_health', '1000'
    UNION ALL SELECT 229323, 31866, 'creature_strength', '1000'
    UNION ALL SELECT 229324, 31866, 'creature_constitution', '1000'
  ) v INNER JOIN attributes a ON (a.name = v.name);

SET FOREIGN_KEY_CHECKS = @park_checks;

-- tatooine: hutt_cave
-- who stands where: reconstructed
-- the old keys of these tables point to tables that nothing fills any more (docs/SPAWNS.md)
SET @park_checks = @@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS = 0;

INSERT IGNORE INTO creature_groups (id, creature_group_id, creature_id) VALUES
  (31867, 31867, 7025),
  (31868, 31868, 7025),
  (31869, 31868, 19545),
  (31870, 31869, 7024),
  (31871, 31869, 7025),
  (31872, 31870, 25745),
  (31873, 31870, 19545),
  (31874, 31871, 7026),
  (31875, 31871, 7024),
  (31876, 31871, 7025),
  (31877, 31872, 19545),
  (31878, 31872, 7025),
  (31879, 31873, 25745),
  (31880, 31874, 20044),
  (31881, 31874, 19545),
  (31882, 31875, 19545),
  (31883, 31876, 25745),
  (31884, 31877, 20044);

INSERT IGNORE INTO lair_templates (id, lair_object_string, stf_name, stf_file, stf_detail_name, stf_detail_file) VALUES
  (31867, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31868, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31869, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31870, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31871, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31872, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31873, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31874, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31875, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31876, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31877, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31878, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31879, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31880, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31881, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31882, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31883, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31884, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31885, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31886, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31887, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', '');

INSERT IGNORE INTO lairs (id, creature_spawn_region, family, faction, lair_template, creature_group, count, spawn_x, spawn_y, spawn_z, spawn_dir_Y, spawn_dir_W) VALUES
  (31867, 801, 9, 1, 31867, 31867, 1, 11.9, -21.9, -20.3, 1, 0),
  (31868, 801, 9, 1, 31868, 31868, 1, -6.2, -40.5, -67.0, 1, 0),
  (31869, 801, 9, 1, 31869, 31869, 1, 51.5, -46.6, -54.1, 1, 0),
  (31870, 801, 9, 1, 31870, 31870, 1, 18.5, -46.2, -104.1, 1, 0),
  (31871, 801, 9, 1, 31871, 31871, 1, 33.1, -51.8, -140.8, 1, 0),
  (31872, 801, 9, 1, 31872, 31868, 1, 69.1, -57.7, -179.8, 1, 0),
  (31873, 801, 9, 1, 31873, 31869, 1, -10.9, -45.0, -130.8, 1, 0),
  (31874, 801, 9, 1, 31874, 31870, 1, 71.1, -44.9, -122.8, 1, 0),
  (31875, 801, 9, 1, 31875, 31871, 1, 19.1, -63.1, -173.8, 1, 0),
  (31876, 801, 9, 1, 31876, 31872, 1, 14.5, -63.9, -179.3, 1, 0),
  (31877, 801, 9, 1, 31877, 31873, 1, -13.5, -65.0, -219.5, 1, 0),
  (31878, 801, 9, 1, 31878, 31874, 1, -79.0, -99.4, -159.8, 1, 0),
  (31879, 801, 9, 1, 31879, 31872, 1, -95.0, -69.2, -90.8, 1, 0),
  (31880, 801, 9, 1, 31880, 31873, 1, -119.0, -69.7, -199.8, 1, 0),
  (31881, 801, 9, 1, 31881, 31874, 1, -123.0, -69.3, -133.8, 1, 0),
  (31882, 801, 9, 1, 31882, 31872, 1, -65.0, -70.3, -199.8, 1, 0),
  (31883, 801, 9, 1, 31883, 31875, 1, -23.5, -69.6, -94.3, 1, 0),
  (31884, 801, 9, 1, 31884, 31876, 1, -19.5, -68.7, -105.3, 1, 0),
  (31885, 801, 9, 1, 31885, 31877, 1, -34.5, -70.6, -90.3, 1, 0),
  (31886, 801, 9, 1, 31886, 31873, 1, -30.8, -77.4, -130.7, 1, 0),
  (31887, 801, 9, 1, 31887, 31874, 1, -96.9, -101.1, -95.0, 1, 0);

INSERT IGNORE INTO lair_attributes (id, lair_id, attribute_id, value, `order`)
  SELECT v.line, v.lair, a.id, v.value, 0 FROM (
    SELECT 229325 AS line, 31867 AS lair, 'lair_cell' AS name, '4235586' AS value
    UNION ALL SELECT 229326, 31867, 'lair_slot_positions', '11.9,-21.9,-20.3;11.9,-22.9,-22.3'
    UNION ALL SELECT 229327, 31867, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 229328, 31867, 'lair_fix_position', '1'
    UNION ALL SELECT 229329, 31867, 'lair_invisible', '1'
    UNION ALL SELECT 229330, 31867, 'lair_wave_size', '2'
    UNION ALL SELECT 229331, 31867, 'lair_passive_waves', '3'
    UNION ALL SELECT 229332, 31867, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 229333, 31867, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 229334, 31867, 'lair_sight', '16'
    UNION ALL SELECT 229335, 31867, 'creature_xp', '0'
    UNION ALL SELECT 229336, 31867, 'creature_health', '1000'
    UNION ALL SELECT 229337, 31867, 'creature_strength', '1000'
    UNION ALL SELECT 229338, 31867, 'creature_constitution', '1000'
    UNION ALL SELECT 229339, 31868, 'lair_cell', '4235587'
    UNION ALL SELECT 229340, 31868, 'lair_slot_positions', '-6.2,-40.5,-67.0;-8.2,-40.7,-67.0;-4.2,-40.3,-67.0'
    UNION ALL SELECT 229341, 31868, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 229342, 31868, 'lair_fix_position', '1'
    UNION ALL SELECT 229343, 31868, 'lair_invisible', '1'
    UNION ALL SELECT 229344, 31868, 'lair_wave_size', '3'
    UNION ALL SELECT 229345, 31868, 'lair_passive_waves', '3'
    UNION ALL SELECT 229346, 31868, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 229347, 31868, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 229348, 31868, 'lair_sight', '16'
    UNION ALL SELECT 229349, 31868, 'creature_xp', '0'
    UNION ALL SELECT 229350, 31868, 'creature_health', '1000'
    UNION ALL SELECT 229351, 31868, 'creature_strength', '1000'
    UNION ALL SELECT 229352, 31868, 'creature_constitution', '1000'
    UNION ALL SELECT 229353, 31869, 'lair_cell', '4235588'
    UNION ALL SELECT 229354, 31869, 'lair_slot_positions', '51.5,-46.6,-54.1;49.5,-46.9,-54.1'
    UNION ALL SELECT 229355, 31869, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 229356, 31869, 'lair_fix_position', '1'
    UNION ALL SELECT 229357, 31869, 'lair_invisible', '1'
    UNION ALL SELECT 229358, 31869, 'lair_wave_size', '2'
    UNION ALL SELECT 229359, 31869, 'lair_passive_waves', '3'
    UNION ALL SELECT 229360, 31869, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 229361, 31869, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 229362, 31869, 'lair_sight', '16'
    UNION ALL SELECT 229363, 31869, 'creature_xp', '0'
    UNION ALL SELECT 229364, 31869, 'creature_health', '1000'
    UNION ALL SELECT 229365, 31869, 'creature_strength', '1000'
    UNION ALL SELECT 229366, 31869, 'creature_constitution', '1000'
    UNION ALL SELECT 229367, 31870, 'lair_cell', '4235588'
    UNION ALL SELECT 229368, 31870, 'lair_slot_positions', '18.5,-46.2,-104.1;18.5,-46.4,-106.1'
    UNION ALL SELECT 229369, 31870, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 229370, 31870, 'lair_fix_position', '1'
    UNION ALL SELECT 229371, 31870, 'lair_invisible', '1'
    UNION ALL SELECT 229372, 31870, 'lair_wave_size', '2'
    UNION ALL SELECT 229373, 31870, 'lair_passive_waves', '3'
    UNION ALL SELECT 229374, 31870, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 229375, 31870, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 229376, 31870, 'lair_sight', '16'
    UNION ALL SELECT 229377, 31870, 'creature_xp', '0'
    UNION ALL SELECT 229378, 31870, 'creature_health', '1000'
    UNION ALL SELECT 229379, 31870, 'creature_strength', '1000'
    UNION ALL SELECT 229380, 31870, 'creature_constitution', '1000'
    UNION ALL SELECT 229381, 31871, 'lair_cell', '4235589'
    UNION ALL SELECT 229382, 31871, 'lair_slot_positions', '33.1,-51.8,-140.8;35.1,-51.8,-140.8;33.1,-50.9,-138.8'
    UNION ALL SELECT 229383, 31871, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 229384, 31871, 'lair_fix_position', '1'
    UNION ALL SELECT 229385, 31871, 'lair_invisible', '1'
    UNION ALL SELECT 229386, 31871, 'lair_wave_size', '3'
    UNION ALL SELECT 229387, 31871, 'lair_passive_waves', '3'
    UNION ALL SELECT 229388, 31871, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 229389, 31871, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 229390, 31871, 'lair_sight', '16'
    UNION ALL SELECT 229391, 31871, 'creature_xp', '0'
    UNION ALL SELECT 229392, 31871, 'creature_health', '1000'
    UNION ALL SELECT 229393, 31871, 'creature_strength', '1000'
    UNION ALL SELECT 229394, 31871, 'creature_constitution', '1000'
    UNION ALL SELECT 229395, 31872, 'lair_cell', '4235589'
    UNION ALL SELECT 229396, 31872, 'lair_slot_positions', '69.1,-57.7,-179.8;71.1,-57.9,-179.8;70.1,-57.9,-181.8'
    UNION ALL SELECT 229397, 31872, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 229398, 31872, 'lair_fix_position', '1'
    UNION ALL SELECT 229399, 31872, 'lair_invisible', '1'
    UNION ALL SELECT 229400, 31872, 'lair_wave_size', '3'
    UNION ALL SELECT 229401, 31872, 'lair_passive_waves', '3'
    UNION ALL SELECT 229402, 31872, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 229403, 31872, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 229404, 31872, 'lair_sight', '16'
    UNION ALL SELECT 229405, 31872, 'creature_xp', '0'
    UNION ALL SELECT 229406, 31872, 'creature_health', '1000'
    UNION ALL SELECT 229407, 31872, 'creature_strength', '1000'
    UNION ALL SELECT 229408, 31872, 'creature_constitution', '1000'
    UNION ALL SELECT 229409, 31873, 'lair_cell', '4235589'
    UNION ALL SELECT 229410, 31873, 'lair_slot_positions', '-10.9,-45.0,-130.8;-11.9,-45.1,-128.8'
    UNION ALL SELECT 229411, 31873, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 229412, 31873, 'lair_fix_position', '1'
    UNION ALL SELECT 229413, 31873, 'lair_invisible', '1'
    UNION ALL SELECT 229414, 31873, 'lair_wave_size', '2'
    UNION ALL SELECT 229415, 31873, 'lair_passive_waves', '3'
    UNION ALL SELECT 229416, 31873, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 229417, 31873, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 229418, 31873, 'lair_sight', '16'
    UNION ALL SELECT 229419, 31873, 'creature_xp', '0'
    UNION ALL SELECT 229420, 31873, 'creature_health', '1000'
    UNION ALL SELECT 229421, 31873, 'creature_strength', '1000'
    UNION ALL SELECT 229422, 31873, 'creature_constitution', '1000'
    UNION ALL SELECT 229423, 31874, 'lair_cell', '4235589'
    UNION ALL SELECT 229424, 31874, 'lair_slot_positions', '71.1,-44.9,-122.8;71.1,-45.2,-124.8'
    UNION ALL SELECT 229425, 31874, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 229426, 31874, 'lair_fix_position', '1'
    UNION ALL SELECT 229427, 31874, 'lair_invisible', '1'
    UNION ALL SELECT 229428, 31874, 'lair_wave_size', '2'
    UNION ALL SELECT 229429, 31874, 'lair_passive_waves', '3'
    UNION ALL SELECT 229430, 31874, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 229431, 31874, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 229432, 31874, 'lair_sight', '16'
    UNION ALL SELECT 229433, 31874, 'creature_xp', '0'
    UNION ALL SELECT 229434, 31874, 'creature_health', '1000'
    UNION ALL SELECT 229435, 31874, 'creature_strength', '1000'
    UNION ALL SELECT 229436, 31874, 'creature_constitution', '1000'
    UNION ALL SELECT 229437, 31875, 'lair_cell', '4235589'
    UNION ALL SELECT 229438, 31875, 'lair_slot_positions', '19.1,-63.1,-173.8;21.1,-62.3,-174.8;19.1,-63.1,-175.8'
    UNION ALL SELECT 229439, 31875, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 229440, 31875, 'lair_fix_position', '1'
    UNION ALL SELECT 229441, 31875, 'lair_invisible', '1'
    UNION ALL SELECT 229442, 31875, 'lair_wave_size', '3'
    UNION ALL SELECT 229443, 31875, 'lair_passive_waves', '3'
    UNION ALL SELECT 229444, 31875, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 229445, 31875, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 229446, 31875, 'lair_sight', '16'
    UNION ALL SELECT 229447, 31875, 'creature_xp', '0'
    UNION ALL SELECT 229448, 31875, 'creature_health', '1000'
    UNION ALL SELECT 229449, 31875, 'creature_strength', '1000'
    UNION ALL SELECT 229450, 31875, 'creature_constitution', '1000'
    UNION ALL SELECT 229451, 31876, 'lair_cell', '4235590'
    UNION ALL SELECT 229452, 31876, 'lair_slot_positions', '14.5,-63.9,-179.3;13.5,-63.6,-181.3;12.5,-64.1,-179.3'
    UNION ALL SELECT 229453, 31876, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 229454, 31876, 'lair_fix_position', '1'
    UNION ALL SELECT 229455, 31876, 'lair_invisible', '1'
    UNION ALL SELECT 229456, 31876, 'lair_wave_size', '3'
    UNION ALL SELECT 229457, 31876, 'lair_passive_waves', '3'
    UNION ALL SELECT 229458, 31876, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 229459, 31876, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 229460, 31876, 'lair_sight', '16'
    UNION ALL SELECT 229461, 31876, 'creature_xp', '0'
    UNION ALL SELECT 229462, 31876, 'creature_health', '1000'
    UNION ALL SELECT 229463, 31876, 'creature_strength', '1000'
    UNION ALL SELECT 229464, 31876, 'creature_constitution', '1000'
    UNION ALL SELECT 229465, 31877, 'lair_cell', '4235591'
    UNION ALL SELECT 229466, 31877, 'lair_slot_positions', '-13.5,-65.0,-219.5;-13.5,-65.6,-217.5'
    UNION ALL SELECT 229467, 31877, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 229468, 31877, 'lair_fix_position', '1'
    UNION ALL SELECT 229469, 31877, 'lair_invisible', '1'
    UNION ALL SELECT 229470, 31877, 'lair_wave_size', '2'
    UNION ALL SELECT 229471, 31877, 'lair_passive_waves', '3'
    UNION ALL SELECT 229472, 31877, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 229473, 31877, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 229474, 31877, 'lair_sight', '16'
    UNION ALL SELECT 229475, 31877, 'creature_xp', '0'
    UNION ALL SELECT 229476, 31877, 'creature_health', '1000'
    UNION ALL SELECT 229477, 31877, 'creature_strength', '1000'
    UNION ALL SELECT 229478, 31877, 'creature_constitution', '1000'
    UNION ALL SELECT 229479, 31878, 'lair_cell', '4235592'
    UNION ALL SELECT 229480, 31878, 'lair_slot_positions', '-79.0,-99.4,-159.8;-77.0,-99.5,-159.8'
    UNION ALL SELECT 229481, 31878, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 229482, 31878, 'lair_fix_position', '1'
    UNION ALL SELECT 229483, 31878, 'lair_invisible', '1'
    UNION ALL SELECT 229484, 31878, 'lair_wave_size', '2'
    UNION ALL SELECT 229485, 31878, 'lair_passive_waves', '3'
    UNION ALL SELECT 229486, 31878, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 229487, 31878, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 229488, 31878, 'lair_sight', '16'
    UNION ALL SELECT 229489, 31878, 'creature_xp', '0'
    UNION ALL SELECT 229490, 31878, 'creature_health', '1000'
    UNION ALL SELECT 229491, 31878, 'creature_strength', '1000'
    UNION ALL SELECT 229492, 31878, 'creature_constitution', '1000'
    UNION ALL SELECT 229493, 31879, 'lair_cell', '4235592'
    UNION ALL SELECT 229494, 31879, 'lair_slot_positions', '-95.0,-69.2,-90.8;-93.0,-69.4,-90.8;-94.0,-69.5,-92.8'
    UNION ALL SELECT 229495, 31879, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 229496, 31879, 'lair_fix_position', '1'
    UNION ALL SELECT 229497, 31879, 'lair_invisible', '1'
    UNION ALL SELECT 229498, 31879, 'lair_wave_size', '3'
    UNION ALL SELECT 229499, 31879, 'lair_passive_waves', '3'
    UNION ALL SELECT 229500, 31879, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 229501, 31879, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 229502, 31879, 'lair_sight', '16'
    UNION ALL SELECT 229503, 31879, 'creature_xp', '0'
    UNION ALL SELECT 229504, 31879, 'creature_health', '1000'
    UNION ALL SELECT 229505, 31879, 'creature_strength', '1000'
    UNION ALL SELECT 229506, 31879, 'creature_constitution', '1000'
    UNION ALL SELECT 229507, 31880, 'lair_cell', '4235592'
    UNION ALL SELECT 229508, 31880, 'lair_slot_positions', '-119.0,-69.7,-199.8;-119.0,-69.8,-197.8'
    UNION ALL SELECT 229509, 31880, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 229510, 31880, 'lair_fix_position', '1'
    UNION ALL SELECT 229511, 31880, 'lair_invisible', '1'
    UNION ALL SELECT 229512, 31880, 'lair_wave_size', '2'
    UNION ALL SELECT 229513, 31880, 'lair_passive_waves', '3'
    UNION ALL SELECT 229514, 31880, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 229515, 31880, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 229516, 31880, 'lair_sight', '16'
    UNION ALL SELECT 229517, 31880, 'creature_xp', '0'
    UNION ALL SELECT 229518, 31880, 'creature_health', '1000'
    UNION ALL SELECT 229519, 31880, 'creature_strength', '1000'
    UNION ALL SELECT 229520, 31880, 'creature_constitution', '1000'
    UNION ALL SELECT 229521, 31881, 'lair_cell', '4235592'
    UNION ALL SELECT 229522, 31881, 'lair_slot_positions', '-123.0,-69.3,-133.8;-125.0,-69.3,-133.8'
    UNION ALL SELECT 229523, 31881, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 229524, 31881, 'lair_fix_position', '1'
    UNION ALL SELECT 229525, 31881, 'lair_invisible', '1'
    UNION ALL SELECT 229526, 31881, 'lair_wave_size', '2'
    UNION ALL SELECT 229527, 31881, 'lair_passive_waves', '3'
    UNION ALL SELECT 229528, 31881, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 229529, 31881, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 229530, 31881, 'lair_sight', '16'
    UNION ALL SELECT 229531, 31881, 'creature_xp', '0'
    UNION ALL SELECT 229532, 31881, 'creature_health', '1000'
    UNION ALL SELECT 229533, 31881, 'creature_strength', '1000'
    UNION ALL SELECT 229534, 31881, 'creature_constitution', '1000'
    UNION ALL SELECT 229535, 31882, 'lair_cell', '4235592'
    UNION ALL SELECT 229536, 31882, 'lair_slot_positions', '-65.0,-70.3,-199.8;-65.0,-70.3,-201.8;-63.0,-70.2,-199.8'
    UNION ALL SELECT 229537, 31882, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 229538, 31882, 'lair_fix_position', '1'
    UNION ALL SELECT 229539, 31882, 'lair_invisible', '1'
    UNION ALL SELECT 229540, 31882, 'lair_wave_size', '3'
    UNION ALL SELECT 229541, 31882, 'lair_passive_waves', '3'
    UNION ALL SELECT 229542, 31882, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 229543, 31882, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 229544, 31882, 'lair_sight', '16'
    UNION ALL SELECT 229545, 31882, 'creature_xp', '0'
    UNION ALL SELECT 229546, 31882, 'creature_health', '1000'
    UNION ALL SELECT 229547, 31882, 'creature_strength', '1000'
    UNION ALL SELECT 229548, 31882, 'creature_constitution', '1000'
    UNION ALL SELECT 229549, 31883, 'lair_cell', '4235593'
    UNION ALL SELECT 229550, 31883, 'lair_slot_positions', '-23.5,-69.6,-94.3'
    UNION ALL SELECT 229551, 31883, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 229552, 31883, 'lair_fix_position', '1'
    UNION ALL SELECT 229553, 31883, 'lair_invisible', '1'
    UNION ALL SELECT 229554, 31883, 'lair_wave_size', '1'
    UNION ALL SELECT 229555, 31883, 'lair_passive_waves', '3'
    UNION ALL SELECT 229556, 31883, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 229557, 31883, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 229558, 31883, 'lair_sight', '16'
    UNION ALL SELECT 229559, 31883, 'creature_xp', '0'
    UNION ALL SELECT 229560, 31883, 'creature_health', '1000'
    UNION ALL SELECT 229561, 31883, 'creature_strength', '1000'
    UNION ALL SELECT 229562, 31883, 'creature_constitution', '1000'
    UNION ALL SELECT 229563, 31884, 'lair_cell', '4235593'
    UNION ALL SELECT 229564, 31884, 'lair_slot_positions', '-19.5,-68.7,-105.3'
    UNION ALL SELECT 229565, 31884, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 229566, 31884, 'lair_fix_position', '1'
    UNION ALL SELECT 229567, 31884, 'lair_invisible', '1'
    UNION ALL SELECT 229568, 31884, 'lair_wave_size', '1'
    UNION ALL SELECT 229569, 31884, 'lair_passive_waves', '3'
    UNION ALL SELECT 229570, 31884, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 229571, 31884, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 229572, 31884, 'lair_sight', '16'
    UNION ALL SELECT 229573, 31884, 'creature_xp', '0'
    UNION ALL SELECT 229574, 31884, 'creature_health', '1000'
    UNION ALL SELECT 229575, 31884, 'creature_strength', '1000'
    UNION ALL SELECT 229576, 31884, 'creature_constitution', '1000'
    UNION ALL SELECT 229577, 31885, 'lair_cell', '4235593'
    UNION ALL SELECT 229578, 31885, 'lair_slot_positions', '-34.5,-70.6,-90.3;-32.5,-70.4,-90.3'
    UNION ALL SELECT 229579, 31885, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 229580, 31885, 'lair_fix_position', '1'
    UNION ALL SELECT 229581, 31885, 'lair_invisible', '1'
    UNION ALL SELECT 229582, 31885, 'lair_wave_size', '2'
    UNION ALL SELECT 229583, 31885, 'lair_passive_waves', '3'
    UNION ALL SELECT 229584, 31885, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 229585, 31885, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 229586, 31885, 'lair_sight', '16'
    UNION ALL SELECT 229587, 31885, 'creature_xp', '0'
    UNION ALL SELECT 229588, 31885, 'creature_health', '1000'
    UNION ALL SELECT 229589, 31885, 'creature_strength', '1000'
    UNION ALL SELECT 229590, 31885, 'creature_constitution', '1000'
    UNION ALL SELECT 229591, 31886, 'lair_cell', '4235594'
    UNION ALL SELECT 229592, 31886, 'lair_slot_positions', '-30.8,-77.4,-130.7;-32.8,-77.1,-130.7'
    UNION ALL SELECT 229593, 31886, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 229594, 31886, 'lair_fix_position', '1'
    UNION ALL SELECT 229595, 31886, 'lair_invisible', '1'
    UNION ALL SELECT 229596, 31886, 'lair_wave_size', '2'
    UNION ALL SELECT 229597, 31886, 'lair_passive_waves', '3'
    UNION ALL SELECT 229598, 31886, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 229599, 31886, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 229600, 31886, 'lair_sight', '16'
    UNION ALL SELECT 229601, 31886, 'creature_xp', '0'
    UNION ALL SELECT 229602, 31886, 'creature_health', '1000'
    UNION ALL SELECT 229603, 31886, 'creature_strength', '1000'
    UNION ALL SELECT 229604, 31886, 'creature_constitution', '1000'
    UNION ALL SELECT 229605, 31887, 'lair_cell', '4235595'
    UNION ALL SELECT 229606, 31887, 'lair_slot_positions', '-96.9,-101.1,-95.0;-94.9,-101.0,-95.0'
    UNION ALL SELECT 229607, 31887, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 229608, 31887, 'lair_fix_position', '1'
    UNION ALL SELECT 229609, 31887, 'lair_invisible', '1'
    UNION ALL SELECT 229610, 31887, 'lair_wave_size', '2'
    UNION ALL SELECT 229611, 31887, 'lair_passive_waves', '3'
    UNION ALL SELECT 229612, 31887, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 229613, 31887, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 229614, 31887, 'lair_sight', '16'
    UNION ALL SELECT 229615, 31887, 'creature_xp', '0'
    UNION ALL SELECT 229616, 31887, 'creature_health', '1000'
    UNION ALL SELECT 229617, 31887, 'creature_strength', '1000'
    UNION ALL SELECT 229618, 31887, 'creature_constitution', '1000'
  ) v INNER JOIN attributes a ON (a.name = v.name);

SET FOREIGN_KEY_CHECKS = @park_checks;

-- yavin4: blueleaf_temple, woolamander_palace
-- who stands where: reconstructed
-- the old keys of these tables point to tables that nothing fills any more (docs/SPAWNS.md)
SET @park_checks = @@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS = 0;

INSERT IGNORE INTO creature_groups (id, creature_group_id, creature_id) VALUES
  (31888, 31888, 5910),
  (31889, 31889, 5906),
  (31890, 31890, 5907),
  (31891, 31891, 5904),
  (31892, 31892, 5909),
  (31893, 31892, 5908),
  (31894, 31893, 5905),
  (31895, 31893, 5909),
  (31896, 31894, 25739),
  (31897, 31895, 25740),
  (31898, 31895, 25739),
  (31899, 31896, 25740),
  (31900, 31897, 25743),
  (31901, 31898, 25741),
  (31902, 31899, 25742),
  (31903, 31900, 25741),
  (31904, 31900, 25740),
  (31905, 31900, 25739),
  (31906, 31901, 25742),
  (31907, 31901, 25740);

INSERT IGNORE INTO lair_templates (id, lair_object_string, stf_name, stf_file, stf_detail_name, stf_detail_file) VALUES
  (31888, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31889, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31890, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31891, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31892, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31893, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31894, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31895, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31896, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31897, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31898, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31899, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31900, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31901, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31902, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31903, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31904, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31905, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31906, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31907, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31908, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31909, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', '');

INSERT IGNORE INTO lairs (id, creature_spawn_region, family, faction, lair_template, creature_group, count, spawn_x, spawn_y, spawn_z, spawn_dir_Y, spawn_dir_W) VALUES
  (31888, 810, 9, 1, 31888, 31888, 1, 0.2, -1.3, 35.6, 1, 0),
  (31889, 810, 9, 1, 31889, 31889, 1, 8.3, -37.3, -15.0, 1, 0),
  (31890, 810, 9, 1, 31890, 31890, 1, 12.3, -37.3, -4.0, 1, 0),
  (31891, 810, 9, 1, 31891, 31891, 1, -2.7, -37.3, -11.0, 1, 0),
  (31892, 810, 9, 1, 31892, 31892, 1, 4.3, -37.3, -6.0, 1, 0),
  (31893, 810, 9, 1, 31893, 31893, 1, 14.3, -37.3, -11.0, 1, 0),
  (31894, 810, 9, 1, 31894, 31888, 1, -22.7, -1.3, 14.0, 1, 0),
  (31895, 810, 9, 1, 31895, 31892, 1, 2.3, -37.3, -15.0, 1, 0),
  (31896, 810, 9, 1, 31896, 31893, 1, 8.3, -37.3, -10.0, 1, 0),
  (31897, 810, 9, 1, 31897, 31888, 1, 2.3, -37.3, 15.0, 1, 0),
  (31898, 810, 9, 1, 31898, 31894, 1, 5.0, 2.0, 14.0, 1, 0),
  (31899, 810, 9, 1, 31899, 31895, 1, 12.8, 2.0, 4.8, 1, 0),
  (31900, 810, 9, 1, 31900, 31894, 1, -19.2, 2.0, -1.2, 1, 0),
  (31901, 810, 9, 1, 31901, 31895, 1, 2.8, 2.0, -12.2, 1, 0),
  (31902, 810, 9, 1, 31902, 31896, 1, -27.0, 2.0, 5.0, 1, 0),
  (31903, 810, 9, 1, 31903, 31897, 1, -79.8, 2.0, 22.3, 1, 0),
  (31904, 810, 9, 1, 31904, 31898, 1, -83.8, 2.0, 11.3, 1, 0),
  (31905, 810, 9, 1, 31905, 31899, 1, -68.8, 2.0, 24.3, 1, 0),
  (31906, 810, 9, 1, 31906, 31900, 1, 36.2, 2.0, 1.0, 1, 0),
  (31907, 810, 9, 1, 31907, 31901, 1, 51.0, 2.0, 14.0, 1, 0),
  (31908, 810, 9, 1, 31908, 31896, 1, 70.0, 2.0, 19.0, 1, 0),
  (31909, 810, 9, 1, 31909, 31900, 1, 63.0, 2.0, -10.0, 1, 0);

INSERT IGNORE INTO lair_attributes (id, lair_id, attribute_id, value, `order`)
  SELECT v.line, v.lair, a.id, v.value, 0 FROM (
    SELECT 229619 AS line, 31888 AS lair, 'lair_cell' AS name, '468318' AS value
    UNION ALL SELECT 229620, 31888, 'lair_slot_positions', '0.2,-1.3,35.6;-0.8,-1.3,32.6'
    UNION ALL SELECT 229621, 31888, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 229622, 31888, 'lair_fix_position', '1'
    UNION ALL SELECT 229623, 31888, 'lair_invisible', '1'
    UNION ALL SELECT 229624, 31888, 'lair_wave_size', '2'
    UNION ALL SELECT 229625, 31888, 'lair_passive_waves', '3'
    UNION ALL SELECT 229626, 31888, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 229627, 31888, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 229628, 31888, 'lair_sight', '16'
    UNION ALL SELECT 229629, 31888, 'creature_xp', '0'
    UNION ALL SELECT 229630, 31888, 'creature_health', '1000'
    UNION ALL SELECT 229631, 31888, 'creature_strength', '1000'
    UNION ALL SELECT 229632, 31888, 'creature_constitution', '1000'
    UNION ALL SELECT 229633, 31889, 'lair_cell', '468319'
    UNION ALL SELECT 229634, 31889, 'lair_slot_positions', '8.3,-37.3,-15.0'
    UNION ALL SELECT 229635, 31889, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 229636, 31889, 'lair_fix_position', '1'
    UNION ALL SELECT 229637, 31889, 'lair_invisible', '1'
    UNION ALL SELECT 229638, 31889, 'lair_wave_size', '1'
    UNION ALL SELECT 229639, 31889, 'lair_passive_waves', '3'
    UNION ALL SELECT 229640, 31889, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 229641, 31889, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 229642, 31889, 'lair_sight', '16'
    UNION ALL SELECT 229643, 31889, 'creature_xp', '0'
    UNION ALL SELECT 229644, 31889, 'creature_health', '1000'
    UNION ALL SELECT 229645, 31889, 'creature_strength', '1000'
    UNION ALL SELECT 229646, 31889, 'creature_constitution', '1000'
    UNION ALL SELECT 229647, 31890, 'lair_cell', '468319'
    UNION ALL SELECT 229648, 31890, 'lair_slot_positions', '12.3,-37.3,-4.0'
    UNION ALL SELECT 229649, 31890, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 229650, 31890, 'lair_fix_position', '1'
    UNION ALL SELECT 229651, 31890, 'lair_invisible', '1'
    UNION ALL SELECT 229652, 31890, 'lair_wave_size', '1'
    UNION ALL SELECT 229653, 31890, 'lair_passive_waves', '3'
    UNION ALL SELECT 229654, 31890, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 229655, 31890, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 229656, 31890, 'lair_sight', '16'
    UNION ALL SELECT 229657, 31890, 'creature_xp', '0'
    UNION ALL SELECT 229658, 31890, 'creature_health', '1000'
    UNION ALL SELECT 229659, 31890, 'creature_strength', '1000'
    UNION ALL SELECT 229660, 31890, 'creature_constitution', '1000'
    UNION ALL SELECT 229661, 31891, 'lair_cell', '468319'
    UNION ALL SELECT 229662, 31891, 'lair_slot_positions', '-2.7,-37.3,-11.0;-3.7,-37.3,-8.0'
    UNION ALL SELECT 229663, 31891, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 229664, 31891, 'lair_fix_position', '1'
    UNION ALL SELECT 229665, 31891, 'lair_invisible', '1'
    UNION ALL SELECT 229666, 31891, 'lair_wave_size', '2'
    UNION ALL SELECT 229667, 31891, 'lair_passive_waves', '3'
    UNION ALL SELECT 229668, 31891, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 229669, 31891, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 229670, 31891, 'lair_sight', '16'
    UNION ALL SELECT 229671, 31891, 'creature_xp', '0'
    UNION ALL SELECT 229672, 31891, 'creature_health', '1000'
    UNION ALL SELECT 229673, 31891, 'creature_strength', '1000'
    UNION ALL SELECT 229674, 31891, 'creature_constitution', '1000'
    UNION ALL SELECT 229675, 31892, 'lair_cell', '468319'
    UNION ALL SELECT 229676, 31892, 'lair_slot_positions', '4.3,-37.3,-6.0;1.3,-37.3,-6.0'
    UNION ALL SELECT 229677, 31892, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 229678, 31892, 'lair_fix_position', '1'
    UNION ALL SELECT 229679, 31892, 'lair_invisible', '1'
    UNION ALL SELECT 229680, 31892, 'lair_wave_size', '2'
    UNION ALL SELECT 229681, 31892, 'lair_passive_waves', '3'
    UNION ALL SELECT 229682, 31892, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 229683, 31892, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 229684, 31892, 'lair_sight', '16'
    UNION ALL SELECT 229685, 31892, 'creature_xp', '0'
    UNION ALL SELECT 229686, 31892, 'creature_health', '1000'
    UNION ALL SELECT 229687, 31892, 'creature_strength', '1000'
    UNION ALL SELECT 229688, 31892, 'creature_constitution', '1000'
    UNION ALL SELECT 229689, 31893, 'lair_cell', '468319'
    UNION ALL SELECT 229690, 31893, 'lair_slot_positions', '14.3,-37.3,-11.0;13.3,-37.3,-8.0'
    UNION ALL SELECT 229691, 31893, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 229692, 31893, 'lair_fix_position', '1'
    UNION ALL SELECT 229693, 31893, 'lair_invisible', '1'
    UNION ALL SELECT 229694, 31893, 'lair_wave_size', '2'
    UNION ALL SELECT 229695, 31893, 'lair_passive_waves', '3'
    UNION ALL SELECT 229696, 31893, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 229697, 31893, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 229698, 31893, 'lair_sight', '16'
    UNION ALL SELECT 229699, 31893, 'creature_xp', '0'
    UNION ALL SELECT 229700, 31893, 'creature_health', '1000'
    UNION ALL SELECT 229701, 31893, 'creature_strength', '1000'
    UNION ALL SELECT 229702, 31893, 'creature_constitution', '1000'
    UNION ALL SELECT 229703, 31894, 'lair_cell', '468319'
    UNION ALL SELECT 229704, 31894, 'lair_slot_positions', '-22.7,-1.3,14.0;-22.7,-1.3,17.0'
    UNION ALL SELECT 229705, 31894, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 229706, 31894, 'lair_fix_position', '1'
    UNION ALL SELECT 229707, 31894, 'lair_invisible', '1'
    UNION ALL SELECT 229708, 31894, 'lair_wave_size', '2'
    UNION ALL SELECT 229709, 31894, 'lair_passive_waves', '3'
    UNION ALL SELECT 229710, 31894, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 229711, 31894, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 229712, 31894, 'lair_sight', '16'
    UNION ALL SELECT 229713, 31894, 'creature_xp', '0'
    UNION ALL SELECT 229714, 31894, 'creature_health', '1000'
    UNION ALL SELECT 229715, 31894, 'creature_strength', '1000'
    UNION ALL SELECT 229716, 31894, 'creature_constitution', '1000'
    UNION ALL SELECT 229717, 31895, 'lair_cell', '468319'
    UNION ALL SELECT 229718, 31895, 'lair_slot_positions', '2.3,-37.3,-15.0;2.3,-37.3,-12.0'
    UNION ALL SELECT 229719, 31895, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 229720, 31895, 'lair_fix_position', '1'
    UNION ALL SELECT 229721, 31895, 'lair_invisible', '1'
    UNION ALL SELECT 229722, 31895, 'lair_wave_size', '2'
    UNION ALL SELECT 229723, 31895, 'lair_passive_waves', '3'
    UNION ALL SELECT 229724, 31895, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 229725, 31895, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 229726, 31895, 'lair_sight', '16'
    UNION ALL SELECT 229727, 31895, 'creature_xp', '0'
    UNION ALL SELECT 229728, 31895, 'creature_health', '1000'
    UNION ALL SELECT 229729, 31895, 'creature_strength', '1000'
    UNION ALL SELECT 229730, 31895, 'creature_constitution', '1000'
    UNION ALL SELECT 229731, 31896, 'lair_cell', '468319'
    UNION ALL SELECT 229732, 31896, 'lair_slot_positions', '8.3,-37.3,-10.0;7.3,-37.3,-7.0'
    UNION ALL SELECT 229733, 31896, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 229734, 31896, 'lair_fix_position', '1'
    UNION ALL SELECT 229735, 31896, 'lair_invisible', '1'
    UNION ALL SELECT 229736, 31896, 'lair_wave_size', '2'
    UNION ALL SELECT 229737, 31896, 'lair_passive_waves', '3'
    UNION ALL SELECT 229738, 31896, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 229739, 31896, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 229740, 31896, 'lair_sight', '16'
    UNION ALL SELECT 229741, 31896, 'creature_xp', '0'
    UNION ALL SELECT 229742, 31896, 'creature_health', '1000'
    UNION ALL SELECT 229743, 31896, 'creature_strength', '1000'
    UNION ALL SELECT 229744, 31896, 'creature_constitution', '1000'
    UNION ALL SELECT 229745, 31897, 'lair_cell', '468319'
    UNION ALL SELECT 229746, 31897, 'lair_slot_positions', '2.3,-37.3,15.0;5.3,-37.3,16.0'
    UNION ALL SELECT 229747, 31897, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 229748, 31897, 'lair_fix_position', '1'
    UNION ALL SELECT 229749, 31897, 'lair_invisible', '1'
    UNION ALL SELECT 229750, 31897, 'lair_wave_size', '2'
    UNION ALL SELECT 229751, 31897, 'lair_passive_waves', '3'
    UNION ALL SELECT 229752, 31897, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 229753, 31897, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 229754, 31897, 'lair_sight', '16'
    UNION ALL SELECT 229755, 31897, 'creature_xp', '0'
    UNION ALL SELECT 229756, 31897, 'creature_health', '1000'
    UNION ALL SELECT 229757, 31897, 'creature_strength', '1000'
    UNION ALL SELECT 229758, 31897, 'creature_constitution', '1000'
    UNION ALL SELECT 229759, 31898, 'lair_cell', '3705354'
    UNION ALL SELECT 229760, 31898, 'lair_slot_positions', '5.0,2.0,14.0;7.0,2.0,14.0'
    UNION ALL SELECT 229761, 31898, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 229762, 31898, 'lair_fix_position', '1'
    UNION ALL SELECT 229763, 31898, 'lair_invisible', '1'
    UNION ALL SELECT 229764, 31898, 'lair_wave_size', '2'
    UNION ALL SELECT 229765, 31898, 'lair_passive_waves', '3'
    UNION ALL SELECT 229766, 31898, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 229767, 31898, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 229768, 31898, 'lair_sight', '16'
    UNION ALL SELECT 229769, 31898, 'creature_xp', '0'
    UNION ALL SELECT 229770, 31898, 'creature_health', '1000'
    UNION ALL SELECT 229771, 31898, 'creature_strength', '1000'
    UNION ALL SELECT 229772, 31898, 'creature_constitution', '1000'
    UNION ALL SELECT 229773, 31899, 'lair_cell', '3705355'
    UNION ALL SELECT 229774, 31899, 'lair_slot_positions', '12.8,2.0,4.8;14.8,2.0,5.8'
    UNION ALL SELECT 229775, 31899, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 229776, 31899, 'lair_fix_position', '1'
    UNION ALL SELECT 229777, 31899, 'lair_invisible', '1'
    UNION ALL SELECT 229778, 31899, 'lair_wave_size', '2'
    UNION ALL SELECT 229779, 31899, 'lair_passive_waves', '3'
    UNION ALL SELECT 229780, 31899, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 229781, 31899, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 229782, 31899, 'lair_sight', '16'
    UNION ALL SELECT 229783, 31899, 'creature_xp', '0'
    UNION ALL SELECT 229784, 31899, 'creature_health', '1000'
    UNION ALL SELECT 229785, 31899, 'creature_strength', '1000'
    UNION ALL SELECT 229786, 31899, 'creature_constitution', '1000'
    UNION ALL SELECT 229787, 31900, 'lair_cell', '3705355'
    UNION ALL SELECT 229788, 31900, 'lair_slot_positions', '-19.2,2.0,-1.2;-17.2,2.0,-1.2'
    UNION ALL SELECT 229789, 31900, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 229790, 31900, 'lair_fix_position', '1'
    UNION ALL SELECT 229791, 31900, 'lair_invisible', '1'
    UNION ALL SELECT 229792, 31900, 'lair_wave_size', '2'
    UNION ALL SELECT 229793, 31900, 'lair_passive_waves', '3'
    UNION ALL SELECT 229794, 31900, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 229795, 31900, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 229796, 31900, 'lair_sight', '16'
    UNION ALL SELECT 229797, 31900, 'creature_xp', '0'
    UNION ALL SELECT 229798, 31900, 'creature_health', '1000'
    UNION ALL SELECT 229799, 31900, 'creature_strength', '1000'
    UNION ALL SELECT 229800, 31900, 'creature_constitution', '1000'
    UNION ALL SELECT 229801, 31901, 'lair_cell', '3705355'
    UNION ALL SELECT 229802, 31901, 'lair_slot_positions', '2.8,2.0,-12.2;0.8,2.0,-12.2'
    UNION ALL SELECT 229803, 31901, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 229804, 31901, 'lair_fix_position', '1'
    UNION ALL SELECT 229805, 31901, 'lair_invisible', '1'
    UNION ALL SELECT 229806, 31901, 'lair_wave_size', '2'
    UNION ALL SELECT 229807, 31901, 'lair_passive_waves', '3'
    UNION ALL SELECT 229808, 31901, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 229809, 31901, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 229810, 31901, 'lair_sight', '16'
    UNION ALL SELECT 229811, 31901, 'creature_xp', '0'
    UNION ALL SELECT 229812, 31901, 'creature_health', '1000'
    UNION ALL SELECT 229813, 31901, 'creature_strength', '1000'
    UNION ALL SELECT 229814, 31901, 'creature_constitution', '1000'
    UNION ALL SELECT 229815, 31902, 'lair_cell', '3705356'
    UNION ALL SELECT 229816, 31902, 'lair_slot_positions', '-27.0,2.0,5.0;-25.0,2.0,5.0'
    UNION ALL SELECT 229817, 31902, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 229818, 31902, 'lair_fix_position', '1'
    UNION ALL SELECT 229819, 31902, 'lair_invisible', '1'
    UNION ALL SELECT 229820, 31902, 'lair_wave_size', '2'
    UNION ALL SELECT 229821, 31902, 'lair_passive_waves', '3'
    UNION ALL SELECT 229822, 31902, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 229823, 31902, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 229824, 31902, 'lair_sight', '16'
    UNION ALL SELECT 229825, 31902, 'creature_xp', '0'
    UNION ALL SELECT 229826, 31902, 'creature_health', '1000'
    UNION ALL SELECT 229827, 31902, 'creature_strength', '1000'
    UNION ALL SELECT 229828, 31902, 'creature_constitution', '1000'
    UNION ALL SELECT 229829, 31903, 'lair_cell', '3705359'
    UNION ALL SELECT 229830, 31903, 'lair_slot_positions', '-79.8,2.0,22.3'
    UNION ALL SELECT 229831, 31903, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 229832, 31903, 'lair_fix_position', '1'
    UNION ALL SELECT 229833, 31903, 'lair_invisible', '1'
    UNION ALL SELECT 229834, 31903, 'lair_wave_size', '1'
    UNION ALL SELECT 229835, 31903, 'lair_passive_waves', '3'
    UNION ALL SELECT 229836, 31903, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 229837, 31903, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 229838, 31903, 'lair_sight', '16'
    UNION ALL SELECT 229839, 31903, 'creature_xp', '0'
    UNION ALL SELECT 229840, 31903, 'creature_health', '1000'
    UNION ALL SELECT 229841, 31903, 'creature_strength', '1000'
    UNION ALL SELECT 229842, 31903, 'creature_constitution', '1000'
    UNION ALL SELECT 229843, 31904, 'lair_cell', '3705359'
    UNION ALL SELECT 229844, 31904, 'lair_slot_positions', '-83.8,2.0,11.3'
    UNION ALL SELECT 229845, 31904, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 229846, 31904, 'lair_fix_position', '1'
    UNION ALL SELECT 229847, 31904, 'lair_invisible', '1'
    UNION ALL SELECT 229848, 31904, 'lair_wave_size', '1'
    UNION ALL SELECT 229849, 31904, 'lair_passive_waves', '3'
    UNION ALL SELECT 229850, 31904, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 229851, 31904, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 229852, 31904, 'lair_sight', '16'
    UNION ALL SELECT 229853, 31904, 'creature_xp', '0'
    UNION ALL SELECT 229854, 31904, 'creature_health', '1000'
    UNION ALL SELECT 229855, 31904, 'creature_strength', '1000'
    UNION ALL SELECT 229856, 31904, 'creature_constitution', '1000'
    UNION ALL SELECT 229857, 31905, 'lair_cell', '3705359'
    UNION ALL SELECT 229858, 31905, 'lair_slot_positions', '-68.8,2.0,24.3;-66.8,2.0,24.3'
    UNION ALL SELECT 229859, 31905, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 229860, 31905, 'lair_fix_position', '1'
    UNION ALL SELECT 229861, 31905, 'lair_invisible', '1'
    UNION ALL SELECT 229862, 31905, 'lair_wave_size', '2'
    UNION ALL SELECT 229863, 31905, 'lair_passive_waves', '3'
    UNION ALL SELECT 229864, 31905, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 229865, 31905, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 229866, 31905, 'lair_sight', '16'
    UNION ALL SELECT 229867, 31905, 'creature_xp', '0'
    UNION ALL SELECT 229868, 31905, 'creature_health', '1000'
    UNION ALL SELECT 229869, 31905, 'creature_strength', '1000'
    UNION ALL SELECT 229870, 31905, 'creature_constitution', '1000'
    UNION ALL SELECT 229871, 31906, 'lair_cell', '3705360'
    UNION ALL SELECT 229872, 31906, 'lair_slot_positions', '36.2,2.0,1.0;36.2,2.0,-1.0;36.2,2.0,3.0'
    UNION ALL SELECT 229873, 31906, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 229874, 31906, 'lair_fix_position', '1'
    UNION ALL SELECT 229875, 31906, 'lair_invisible', '1'
    UNION ALL SELECT 229876, 31906, 'lair_wave_size', '3'
    UNION ALL SELECT 229877, 31906, 'lair_passive_waves', '3'
    UNION ALL SELECT 229878, 31906, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 229879, 31906, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 229880, 31906, 'lair_sight', '16'
    UNION ALL SELECT 229881, 31906, 'creature_xp', '0'
    UNION ALL SELECT 229882, 31906, 'creature_health', '1000'
    UNION ALL SELECT 229883, 31906, 'creature_strength', '1000'
    UNION ALL SELECT 229884, 31906, 'creature_constitution', '1000'
    UNION ALL SELECT 229885, 31907, 'lair_cell', '3705361'
    UNION ALL SELECT 229886, 31907, 'lair_slot_positions', '51.0,2.0,14.0;53.0,2.0,13.0'
    UNION ALL SELECT 229887, 31907, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 229888, 31907, 'lair_fix_position', '1'
    UNION ALL SELECT 229889, 31907, 'lair_invisible', '1'
    UNION ALL SELECT 229890, 31907, 'lair_wave_size', '2'
    UNION ALL SELECT 229891, 31907, 'lair_passive_waves', '3'
    UNION ALL SELECT 229892, 31907, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 229893, 31907, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 229894, 31907, 'lair_sight', '16'
    UNION ALL SELECT 229895, 31907, 'creature_xp', '0'
    UNION ALL SELECT 229896, 31907, 'creature_health', '1000'
    UNION ALL SELECT 229897, 31907, 'creature_strength', '1000'
    UNION ALL SELECT 229898, 31907, 'creature_constitution', '1000'
    UNION ALL SELECT 229899, 31908, 'lair_cell', '3705362'
    UNION ALL SELECT 229900, 31908, 'lair_slot_positions', '70.0,2.0,19.0;69.0,2.0,17.0'
    UNION ALL SELECT 229901, 31908, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 229902, 31908, 'lair_fix_position', '1'
    UNION ALL SELECT 229903, 31908, 'lair_invisible', '1'
    UNION ALL SELECT 229904, 31908, 'lair_wave_size', '2'
    UNION ALL SELECT 229905, 31908, 'lair_passive_waves', '3'
    UNION ALL SELECT 229906, 31908, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 229907, 31908, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 229908, 31908, 'lair_sight', '16'
    UNION ALL SELECT 229909, 31908, 'creature_xp', '0'
    UNION ALL SELECT 229910, 31908, 'creature_health', '1000'
    UNION ALL SELECT 229911, 31908, 'creature_strength', '1000'
    UNION ALL SELECT 229912, 31908, 'creature_constitution', '1000'
    UNION ALL SELECT 229913, 31909, 'lair_cell', '3705362'
    UNION ALL SELECT 229914, 31909, 'lair_slot_positions', '63.0,2.0,-10.0;65.0,2.0,-10.0;61.0,2.0,-10.0'
    UNION ALL SELECT 229915, 31909, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 229916, 31909, 'lair_fix_position', '1'
    UNION ALL SELECT 229917, 31909, 'lair_invisible', '1'
    UNION ALL SELECT 229918, 31909, 'lair_wave_size', '3'
    UNION ALL SELECT 229919, 31909, 'lair_passive_waves', '3'
    UNION ALL SELECT 229920, 31909, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 229921, 31909, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 229922, 31909, 'lair_sight', '16'
    UNION ALL SELECT 229923, 31909, 'creature_xp', '0'
    UNION ALL SELECT 229924, 31909, 'creature_health', '1000'
    UNION ALL SELECT 229925, 31909, 'creature_strength', '1000'
    UNION ALL SELECT 229926, 31909, 'creature_constitution', '1000'
  ) v INNER JOIN attributes a ON (a.name = v.name);

SET FOREIGN_KEY_CHECKS = @park_checks;

