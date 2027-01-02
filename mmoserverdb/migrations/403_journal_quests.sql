-- Twelve quests on the ground that the client's journal has (docs/JOURNAL_QUESTS.md), written by tools/reference/journal_sql.py: edit that, not this.
-- Who gives them and who else speaks, what they say (keys of the client's texts), the camps, what is paid, and their three missions in space.
-- data/script/quests/journal does the rest.
--
-- Needs migrations 338, 360 and 401. Safe to run twice; without it their people have nothing to say.
USE swganh;

-- who is there
INSERT IGNORE INTO non_persistent_npcs (id, family, species_id, loot_group_id, type, stf_variable_id, stf_file_id, level, faction, posture, moodID, state, scale) VALUES
  (25771, 8, 1, 1, 'object/mobile/shared_dressed_rebel_first_lieutenant_bothan_male_01.iff', 'rebel_first_lieutenant', 'mob/creature_names', 1, 1, 0, 0, 0, 1),
  (25772, 8, 1, 1, 'object/mobile/shared_dressed_imperial_officer_m_4.iff', 'imperial_army_captain', 'mob/creature_names', 1, 1, 0, 0, 0, 1),
  (25773, 8, 1, 1, 'object/mobile/shared_dressed_medic_trainer_02.iff', 'commoner', 'mob/creature_names', 1, 1, 0, 0, 0, 1),
  (25774, 8, 1, 1, 'object/mobile/shared_dressed_commoner_naboo_human_female_04.iff', 'commoner', 'mob/creature_names', 1, 1, 0, 0, 0, 1),
  (25775, 8, 1, 1, 'object/mobile/shared_warren_scientist_s01.iff', 'scientist', 'mob/creature_names', 1, 1, 0, 0, 0, 1),
  (25776, 8, 1, 1, 'object/mobile/shared_dressed_imperial_officer_m_2.iff', 'imperial_army_captain', 'mob/creature_names', 1, 1, 0, 0, 0, 1),
  (25777, 8, 1, 1, 'object/mobile/shared_dressed_imperial_officer_m_5.iff', 'imperial_army_captain', 'mob/creature_names', 1, 1, 0, 0, 0, 1),
  (25778, 8, 1, 1, 'object/mobile/shared_dressed_rebel_brigadier_general_bith_male.iff', 'rebel_colonel', 'mob/creature_names', 1, 1, 0, 0, 0, 1),
  (25779, 8, 1, 1, 'object/mobile/shared_dressed_stranded_imperial_officer.iff', 'commoner', 'mob/creature_names', 1, 1, 0, 0, 0, 1),
  (25780, 8, 1, 1, 'object/mobile/shared_dressed_rebel_lieutenant_colonel_human_male_01.iff', 'commoner', 'mob/creature_names', 1, 1, 0, 0, 0, 1),
  (25781, 8, 1, 1, 'object/mobile/shared_dressed_commoner_naboo_human_female_05.iff', 'scientist', 'mob/creature_names', 1, 1, 0, 0, 0, 1),
  (25782, 8, 1, 1, 'object/mobile/shared_dressed_noble_fat_human_male_01.iff', 'commoner', 'mob/creature_names', 1, 1, 0, 0, 0, 1),
  (25783, 8, 1, 1, 'object/mobile/shared_dressed_mercenary_weak_hum_m.iff', 'mercenary_hireling', 'mob/creature_names', 12, 1, 0, 0, 0, 1),
  (25784, 8, 1, 1, 'object/mobile/shared_dressed_mercenary_weak_hum_m.iff', 'mercenary_hireling', 'mob/creature_names', 12, 1, 0, 0, 0, 1);

INSERT IGNORE INTO non_persistent_npc_attributes (npc_id, attribute_id, value, `order`)
  SELECT v.id, a.id, v.value, 0 FROM (
    SELECT 25771 AS id, 'creature_health' AS name, '3000' AS value
    UNION ALL SELECT 25771, 'creature_action', '3000'
    UNION ALL SELECT 25771, 'creature_mind', '3000'
    UNION ALL SELECT 25771, 'creature_constitution', '3000'
    UNION ALL SELECT 25771, 'creature_focus', '3000'
    UNION ALL SELECT 25771, 'creature_quickness', '3000'
    UNION ALL SELECT 25771, 'creature_stamina', '3000'
    UNION ALL SELECT 25771, 'creature_strength', '3000'
    UNION ALL SELECT 25771, 'creature_willpower', '3000'
    UNION ALL SELECT 25771, 'creature_ham_min', '3000'
    UNION ALL SELECT 25771, 'creature_ham_max', '3000'
    UNION ALL SELECT 25771, 'creature_is_roaming', '0'
    UNION ALL SELECT 25771, 'creature_is_aggressive', '0'
    UNION ALL SELECT 25771, 'base_conversation', '3116'
    UNION ALL SELECT 25772, 'creature_health', '3000'
    UNION ALL SELECT 25772, 'creature_action', '3000'
    UNION ALL SELECT 25772, 'creature_mind', '3000'
    UNION ALL SELECT 25772, 'creature_constitution', '3000'
    UNION ALL SELECT 25772, 'creature_focus', '3000'
    UNION ALL SELECT 25772, 'creature_quickness', '3000'
    UNION ALL SELECT 25772, 'creature_stamina', '3000'
    UNION ALL SELECT 25772, 'creature_strength', '3000'
    UNION ALL SELECT 25772, 'creature_willpower', '3000'
    UNION ALL SELECT 25772, 'creature_ham_min', '3000'
    UNION ALL SELECT 25772, 'creature_ham_max', '3000'
    UNION ALL SELECT 25772, 'creature_is_roaming', '0'
    UNION ALL SELECT 25772, 'creature_is_aggressive', '0'
    UNION ALL SELECT 25772, 'base_conversation', '3117'
    UNION ALL SELECT 25773, 'creature_health', '3000'
    UNION ALL SELECT 25773, 'creature_action', '3000'
    UNION ALL SELECT 25773, 'creature_mind', '3000'
    UNION ALL SELECT 25773, 'creature_constitution', '3000'
    UNION ALL SELECT 25773, 'creature_focus', '3000'
    UNION ALL SELECT 25773, 'creature_quickness', '3000'
    UNION ALL SELECT 25773, 'creature_stamina', '3000'
    UNION ALL SELECT 25773, 'creature_strength', '3000'
    UNION ALL SELECT 25773, 'creature_willpower', '3000'
    UNION ALL SELECT 25773, 'creature_ham_min', '3000'
    UNION ALL SELECT 25773, 'creature_ham_max', '3000'
    UNION ALL SELECT 25773, 'creature_is_roaming', '0'
    UNION ALL SELECT 25773, 'creature_is_aggressive', '0'
    UNION ALL SELECT 25773, 'base_conversation', '3118'
    UNION ALL SELECT 25774, 'creature_health', '3000'
    UNION ALL SELECT 25774, 'creature_action', '3000'
    UNION ALL SELECT 25774, 'creature_mind', '3000'
    UNION ALL SELECT 25774, 'creature_constitution', '3000'
    UNION ALL SELECT 25774, 'creature_focus', '3000'
    UNION ALL SELECT 25774, 'creature_quickness', '3000'
    UNION ALL SELECT 25774, 'creature_stamina', '3000'
    UNION ALL SELECT 25774, 'creature_strength', '3000'
    UNION ALL SELECT 25774, 'creature_willpower', '3000'
    UNION ALL SELECT 25774, 'creature_ham_min', '3000'
    UNION ALL SELECT 25774, 'creature_ham_max', '3000'
    UNION ALL SELECT 25774, 'creature_is_roaming', '0'
    UNION ALL SELECT 25774, 'creature_is_aggressive', '0'
    UNION ALL SELECT 25774, 'base_conversation', '3119'
    UNION ALL SELECT 25775, 'creature_health', '3000'
    UNION ALL SELECT 25775, 'creature_action', '3000'
    UNION ALL SELECT 25775, 'creature_mind', '3000'
    UNION ALL SELECT 25775, 'creature_constitution', '3000'
    UNION ALL SELECT 25775, 'creature_focus', '3000'
    UNION ALL SELECT 25775, 'creature_quickness', '3000'
    UNION ALL SELECT 25775, 'creature_stamina', '3000'
    UNION ALL SELECT 25775, 'creature_strength', '3000'
    UNION ALL SELECT 25775, 'creature_willpower', '3000'
    UNION ALL SELECT 25775, 'creature_ham_min', '3000'
    UNION ALL SELECT 25775, 'creature_ham_max', '3000'
    UNION ALL SELECT 25775, 'creature_is_roaming', '0'
    UNION ALL SELECT 25775, 'creature_is_aggressive', '0'
    UNION ALL SELECT 25775, 'base_conversation', '3120'
    UNION ALL SELECT 25776, 'creature_health', '3000'
    UNION ALL SELECT 25776, 'creature_action', '3000'
    UNION ALL SELECT 25776, 'creature_mind', '3000'
    UNION ALL SELECT 25776, 'creature_constitution', '3000'
    UNION ALL SELECT 25776, 'creature_focus', '3000'
    UNION ALL SELECT 25776, 'creature_quickness', '3000'
    UNION ALL SELECT 25776, 'creature_stamina', '3000'
    UNION ALL SELECT 25776, 'creature_strength', '3000'
    UNION ALL SELECT 25776, 'creature_willpower', '3000'
    UNION ALL SELECT 25776, 'creature_ham_min', '3000'
    UNION ALL SELECT 25776, 'creature_ham_max', '3000'
    UNION ALL SELECT 25776, 'creature_is_roaming', '0'
    UNION ALL SELECT 25776, 'creature_is_aggressive', '0'
    UNION ALL SELECT 25776, 'base_conversation', '3104'
    UNION ALL SELECT 25777, 'creature_health', '3000'
    UNION ALL SELECT 25777, 'creature_action', '3000'
    UNION ALL SELECT 25777, 'creature_mind', '3000'
    UNION ALL SELECT 25777, 'creature_constitution', '3000'
    UNION ALL SELECT 25777, 'creature_focus', '3000'
    UNION ALL SELECT 25777, 'creature_quickness', '3000'
    UNION ALL SELECT 25777, 'creature_stamina', '3000'
    UNION ALL SELECT 25777, 'creature_strength', '3000'
    UNION ALL SELECT 25777, 'creature_willpower', '3000'
    UNION ALL SELECT 25777, 'creature_ham_min', '3000'
    UNION ALL SELECT 25777, 'creature_ham_max', '3000'
    UNION ALL SELECT 25777, 'creature_is_roaming', '0'
    UNION ALL SELECT 25777, 'creature_is_aggressive', '0'
    UNION ALL SELECT 25777, 'base_conversation', '3106'
    UNION ALL SELECT 25778, 'creature_health', '3000'
    UNION ALL SELECT 25778, 'creature_action', '3000'
    UNION ALL SELECT 25778, 'creature_mind', '3000'
    UNION ALL SELECT 25778, 'creature_constitution', '3000'
    UNION ALL SELECT 25778, 'creature_focus', '3000'
    UNION ALL SELECT 25778, 'creature_quickness', '3000'
    UNION ALL SELECT 25778, 'creature_stamina', '3000'
    UNION ALL SELECT 25778, 'creature_strength', '3000'
    UNION ALL SELECT 25778, 'creature_willpower', '3000'
    UNION ALL SELECT 25778, 'creature_ham_min', '3000'
    UNION ALL SELECT 25778, 'creature_ham_max', '3000'
    UNION ALL SELECT 25778, 'creature_is_roaming', '0'
    UNION ALL SELECT 25778, 'creature_is_aggressive', '0'
    UNION ALL SELECT 25778, 'base_conversation', '3103'
    UNION ALL SELECT 25779, 'creature_health', '3000'
    UNION ALL SELECT 25779, 'creature_action', '3000'
    UNION ALL SELECT 25779, 'creature_mind', '3000'
    UNION ALL SELECT 25779, 'creature_constitution', '3000'
    UNION ALL SELECT 25779, 'creature_focus', '3000'
    UNION ALL SELECT 25779, 'creature_quickness', '3000'
    UNION ALL SELECT 25779, 'creature_stamina', '3000'
    UNION ALL SELECT 25779, 'creature_strength', '3000'
    UNION ALL SELECT 25779, 'creature_willpower', '3000'
    UNION ALL SELECT 25779, 'creature_ham_min', '3000'
    UNION ALL SELECT 25779, 'creature_ham_max', '3000'
    UNION ALL SELECT 25779, 'creature_is_roaming', '0'
    UNION ALL SELECT 25779, 'creature_is_aggressive', '0'
    UNION ALL SELECT 25779, 'base_conversation', '3102'
    UNION ALL SELECT 25780, 'creature_health', '3000'
    UNION ALL SELECT 25780, 'creature_action', '3000'
    UNION ALL SELECT 25780, 'creature_mind', '3000'
    UNION ALL SELECT 25780, 'creature_constitution', '3000'
    UNION ALL SELECT 25780, 'creature_focus', '3000'
    UNION ALL SELECT 25780, 'creature_quickness', '3000'
    UNION ALL SELECT 25780, 'creature_stamina', '3000'
    UNION ALL SELECT 25780, 'creature_strength', '3000'
    UNION ALL SELECT 25780, 'creature_willpower', '3000'
    UNION ALL SELECT 25780, 'creature_ham_min', '3000'
    UNION ALL SELECT 25780, 'creature_ham_max', '3000'
    UNION ALL SELECT 25780, 'creature_is_roaming', '0'
    UNION ALL SELECT 25780, 'creature_is_aggressive', '0'
    UNION ALL SELECT 25780, 'base_conversation', '3105'
    UNION ALL SELECT 25781, 'creature_health', '3000'
    UNION ALL SELECT 25781, 'creature_action', '3000'
    UNION ALL SELECT 25781, 'creature_mind', '3000'
    UNION ALL SELECT 25781, 'creature_constitution', '3000'
    UNION ALL SELECT 25781, 'creature_focus', '3000'
    UNION ALL SELECT 25781, 'creature_quickness', '3000'
    UNION ALL SELECT 25781, 'creature_stamina', '3000'
    UNION ALL SELECT 25781, 'creature_strength', '3000'
    UNION ALL SELECT 25781, 'creature_willpower', '3000'
    UNION ALL SELECT 25781, 'creature_ham_min', '3000'
    UNION ALL SELECT 25781, 'creature_ham_max', '3000'
    UNION ALL SELECT 25781, 'creature_is_roaming', '0'
    UNION ALL SELECT 25781, 'creature_is_aggressive', '0'
    UNION ALL SELECT 25781, 'base_conversation', '3107'
    UNION ALL SELECT 25782, 'creature_health', '3000'
    UNION ALL SELECT 25782, 'creature_action', '3000'
    UNION ALL SELECT 25782, 'creature_mind', '3000'
    UNION ALL SELECT 25782, 'creature_constitution', '3000'
    UNION ALL SELECT 25782, 'creature_focus', '3000'
    UNION ALL SELECT 25782, 'creature_quickness', '3000'
    UNION ALL SELECT 25782, 'creature_stamina', '3000'
    UNION ALL SELECT 25782, 'creature_strength', '3000'
    UNION ALL SELECT 25782, 'creature_willpower', '3000'
    UNION ALL SELECT 25782, 'creature_ham_min', '3000'
    UNION ALL SELECT 25782, 'creature_ham_max', '3000'
    UNION ALL SELECT 25782, 'creature_is_roaming', '0'
    UNION ALL SELECT 25782, 'creature_is_aggressive', '0'
    UNION ALL SELECT 25782, 'base_conversation', '3112'
    UNION ALL SELECT 25783, 'creature_health', '1300'
    UNION ALL SELECT 25783, 'creature_action', '1300'
    UNION ALL SELECT 25783, 'creature_mind', '1300'
    UNION ALL SELECT 25783, 'creature_constitution', '1300'
    UNION ALL SELECT 25783, 'creature_focus', '1300'
    UNION ALL SELECT 25783, 'creature_quickness', '1300'
    UNION ALL SELECT 25783, 'creature_stamina', '1300'
    UNION ALL SELECT 25783, 'creature_strength', '1300'
    UNION ALL SELECT 25783, 'creature_willpower', '1300'
    UNION ALL SELECT 25783, 'creature_ham_min', '1200'
    UNION ALL SELECT 25783, 'creature_ham_max', '1400'
    UNION ALL SELECT 25783, 'creature_is_roaming', '0'
    UNION ALL SELECT 25783, 'creature_is_aggressive', '1'
    UNION ALL SELECT 25783, 'creature_damage_min', '130'
    UNION ALL SELECT 25783, 'creature_damage_max', '140'
    UNION ALL SELECT 25783, 'creature_tohit', '30'
    UNION ALL SELECT 25783, 'creature_xp', '747'
    UNION ALL SELECT 25783, 'creature_social_group', 'hirelings imperial'
    UNION ALL SELECT 25783, 'creature_group_assist', '1'
    UNION ALL SELECT 25783, 'Pack', '1'
    UNION ALL SELECT 25783, 'creature_weapon', 'object/weapon/ranged/carbine/shared_carbine_dh17.iff'
    UNION ALL SELECT 25783, 'creature_humanoid', '1'
    UNION ALL SELECT 25783, 'creature_damage_max_range', '50'
    UNION ALL SELECT 25783, 'killer', '0'
    UNION ALL SELECT 25784, 'creature_health', '1300'
    UNION ALL SELECT 25784, 'creature_action', '1300'
    UNION ALL SELECT 25784, 'creature_mind', '1300'
    UNION ALL SELECT 25784, 'creature_constitution', '1300'
    UNION ALL SELECT 25784, 'creature_focus', '1300'
    UNION ALL SELECT 25784, 'creature_quickness', '1300'
    UNION ALL SELECT 25784, 'creature_stamina', '1300'
    UNION ALL SELECT 25784, 'creature_strength', '1300'
    UNION ALL SELECT 25784, 'creature_willpower', '1300'
    UNION ALL SELECT 25784, 'creature_ham_min', '1200'
    UNION ALL SELECT 25784, 'creature_ham_max', '1400'
    UNION ALL SELECT 25784, 'creature_is_roaming', '0'
    UNION ALL SELECT 25784, 'creature_is_aggressive', '1'
    UNION ALL SELECT 25784, 'creature_damage_min', '130'
    UNION ALL SELECT 25784, 'creature_damage_max', '140'
    UNION ALL SELECT 25784, 'creature_tohit', '30'
    UNION ALL SELECT 25784, 'creature_xp', '747'
    UNION ALL SELECT 25784, 'creature_social_group', 'hirelings rebel'
    UNION ALL SELECT 25784, 'creature_group_assist', '1'
    UNION ALL SELECT 25784, 'Pack', '1'
    UNION ALL SELECT 25784, 'creature_weapon', 'object/weapon/ranged/pistol/shared_pistol_dl44.iff'
    UNION ALL SELECT 25784, 'creature_humanoid', '1'
    UNION ALL SELECT 25784, 'creature_damage_max_range', '50'
    UNION ALL SELECT 25784, 'killer', '0'
  ) v INNER JOIN attributes a ON (a.name = v.name);

-- things
INSERT IGNORE INTO item_types (id, object_string, stf_name, stf_file, stf_detail_name, stf_detail_file, bazaar_category, equipSlots, equipRestrictions, complete, b_isSitable, container) VALUES
  (10101, 'object/tangible/mission/quest_item/shared_syren1_locked_data.iff', 'syren1_locked_datapad', 'item_n', 'syren1_locked_datapad', 'item_d', 8205, '0', 0, 'No', 0, 0),
  (10102, 'object/tangible/mission/quest_item/shared_syren1_spice.iff', 'syren1_spice_sample', 'item_n', 'syren1_spice_sample', 'item_d', 8205, '0', 0, 'No', 0, 0),
  (10103, 'object/tangible/mission/quest_item/shared_syren1_warning.iff', 'syren1_warning', 'item_n', 'syren1_warning', 'item_d', 8205, '0', 0, 'No', 0, 0),
  (10104, 'object/tangible/mission/quest_item/shared_syren2_blacksun_base.iff', 'syren2_datapad', 'item_n', 'syren2_datapad', 'item_d', 8205, '0', 0, 'No', 0, 0);

INSERT IGNORE INTO item_family_attribute_defaults (item_type_id, attribute_id, family_id, attribute_value, attribute_value_max, attribute_order, attribute_type)
  SELECT v.id, a.id, 9, v.value, '', IF(a.name = 'volume', 3, 5), 0 FROM (
    SELECT 10101 AS id, 'volume' AS name, '1' AS value
    UNION ALL SELECT 10101, 'original_name', '@item_n:syren1_locked_datapad'
    UNION ALL SELECT 10102, 'volume', '1'
    UNION ALL SELECT 10102, 'original_name', '@item_n:syren1_spice_sample'
    UNION ALL SELECT 10103, 'volume', '1'
    UNION ALL SELECT 10103, 'original_name', '@item_n:syren1_warning'
    UNION ALL SELECT 10104, 'volume', '1'
    UNION ALL SELECT 10104, 'original_name', '@item_n:syren2_datapad'
  ) v INNER JOIN attributes a ON (a.name = v.name);

INSERT IGNORE INTO conversations (id, description) VALUES
  (3101, 'the journal: jom'),
  (3102, 'the journal: imperial defector'),
  (3103, 'the journal: teslo'),
  (3104, 'the journal: jaek'),
  (3105, 'the journal: rebel defector'),
  (3106, 'the journal: allard'),
  (3107, 'the journal: risha'),
  (3108, 'the journal: gerak'),
  (3109, 'the journal: droid'),
  (3110, 'the journal: selan'),
  (3111, 'the journal: amarent'),
  (3112, 'the journal: valance'),
  (3113, 'the journal: ceth'),
  (3114, 'the journal: acun'),
  (3115, 'the journal: tyla'),
  (3116, 'the journal: veega'),
  (3117, 'the journal: jevan'),
  (3118, 'the journal: vang'),
  (3119, 'the journal: kaila'),
  (3120, 'the journal: tovar');

INSERT IGNORE INTO conversation_options (id, customText, stf_file, stf_variable, event, pageLink) VALUES
  (461001, '', 'conversation/c_impdefector_jom', 's_552', 0, 554),
  (461002, '', 'conversation/c_impdefector_jom', 's_564', 301, 566),
  (461003, '', 'conversation/c_impdefector_jom', 's_568', 0, 570),
  (461004, '', 'conversation/c_impdefector_jom', 's_556', 301, 558),
  (461005, '', 'conversation/c_impdefector_jom', 's_560', 0, 562),
  (461006, '', 'conversation/c_impdefector_jom', 's_576', 0, 578),
  (461007, '', 'conversation/c_impdefector_jom', 's_580', 301, 582),
  (461008, '', 'conversation/c_impdefector_jom', 's_584', 0, 586),
  (461009, '', 'conversation/c_impdefector_jom', 's_592', 301, 594),
  (461010, '', 'conversation/c_impdefector_jom', 's_596', 0, 598),
  (461011, '', 'conversation/c_impdefector_def', 's_60', 0, 62),
  (461012, '', 'conversation/c_impdefector_def', 's_64', 0, 66),
  (461013, '', 'conversation/c_impdefector_def', 's_68', 302, 70),
  (461014, '', 'conversation/c_impdefector_teslo', 's_55', 0, 57),
  (461015, '', 'conversation/c_impdefector_teslo', 's_67', 0, 69),
  (461016, '', 'conversation/c_impdefector_teslo', 's_59', 303, 61),
  (461017, '', 'conversation/c_impdefector_teslo', 's_63', 0, 65),
  (461018, '', 'conversation/c_impdefector_teslo', 's_71', 303, 73),
  (461019, '', 'conversation/c_impdefector_teslo', 's_75', 0, 77),
  (461020, '', 'conversation/c_rebdefector_jaek', 's_498', 0, 500),
  (461021, '', 'conversation/c_rebdefector_jaek', 's_510', 301, 512),
  (461022, '', 'conversation/c_rebdefector_jaek', 's_514', 0, 516),
  (461023, '', 'conversation/c_rebdefector_jaek', 's_502', 301, 504),
  (461024, '', 'conversation/c_rebdefector_jaek', 's_506', 0, 508),
  (461025, '', 'conversation/c_rebdefector_jaek', 's_522', 0, 524),
  (461026, '', 'conversation/c_rebdefector_jaek', 's_526', 301, 528),
  (461027, '', 'conversation/c_rebdefector_jaek', 's_530', 0, 532),
  (461028, '', 'conversation/c_rebdefector_jaek', 's_538', 301, 540),
  (461029, '', 'conversation/c_rebdefector_jaek', 's_542', 0, 544),
  (461030, '', 'conversation/c_rebdefector_def', 's_802', 0, 804),
  (461031, '', 'conversation/c_rebdefector_def', 's_806', 0, 808),
  (461032, '', 'conversation/c_rebdefector_def', 's_810', 302, 812),
  (461033, '', 'conversation/c_rebdefector_allard', 's_852', 0, 854),
  (461034, '', 'conversation/c_rebdefector_allard', 's_864', 0, 866),
  (461035, '', 'conversation/c_rebdefector_allard', 's_856', 303, 858),
  (461036, '', 'conversation/c_rebdefector_allard', 's_860', 0, 862),
  (461037, '', 'conversation/c_rebdefector_allard', 's_868', 303, 870),
  (461038, '', 'conversation/c_rebdefector_allard', 's_872', 0, 874),
  (461039, '', 'conversation/lf_killmite', 's_161', 0, 164),
  (461040, '', 'conversation/lf_killmite', 's_183', 0, 185),
  (461041, '', 'conversation/lf_killmite', 's_177', 0, 180),
  (461042, '', 'conversation/lf_killmite', 's_167', 301, 169),
  (461043, '', 'conversation/lf_killmite', 's_172', 301, 175),
  (461044, '', 'conversation/lf_killmite', 's_161', 0, 164),
  (461045, '', 'conversation/lf_killmite', 's_177', 0, 180),
  (461046, '', 'conversation/lf_killmite', 's_207', 0, 209),
  (461047, '', 'conversation/lf_killmite', 's_212', 305, 215),
  (461048, '', 'conversation/lf_killmite', 's_191', 0, 193),
  (461049, '', 'conversation/lf_killmite', 's_212', 305, 215),
  (461050, '', 'conversation/lf_killmite', 's_196', 306, 199),
  (461051, '', 'conversation/lf_killmite', 's_201', 307, 204),
  (461052, '', 'conversation/lf_safetyquestgiver', 's_111', 0, 113),
  (461053, '', 'conversation/lf_safetyquestgiver', 's_123', 0, 125),
  (461054, '', 'conversation/lf_safetyquestgiver', 's_138', 0, 142),
  (461055, '', 'conversation/lf_safetyquestgiver', 's_115', 301, 117),
  (461056, '', 'conversation/lf_safetyquestgiver', 's_119', 0, 121),
  (461057, '', 'conversation/lf_safetyquestgiver', 's_127', 301, 129),
  (461058, '', 'conversation/lf_safetyquestgiver', 's_131', 0, 134),
  (461059, '', 'conversation/lf_safetyquestgiver', 's_146', 301, 150),
  (461060, '', 'conversation/lf_safetyquestgiver', 's_154', 0, 158),
  (461061, '', 'conversation/lf_safetyquestgiver', 's_174', 0, 178),
  (461062, '', 'conversation/lf_safetyquestgiver', 's_166', 304, 170),
  (461063, '', 'conversation/lf_safetyquestgiver', 's_174', 0, 178),
  (461064, '', 'conversation/lf_safetyquestgiver', 's_186', 301, 190),
  (461065, '', 'conversation/lf_safetyquestgiver', 's_194', 0, 198),
  (461066, '', 'conversation/lf_safetyquestgiver', 's_206', 0, 210),
  (461067, '', 'conversation/lf_safetyquestgiver', 's_214', 304, 218),
  (461068, '', 'conversation/lf_safetyquestgiver', 's_206', 0, 210),
  (461069, '', 'conversation/lf_safetyquestgiver', 's_226', 0, 230),
  (461070, '', 'conversation/lf_safetyquestgiver', 's_249', 0, 252),
  (461071, '', 'conversation/lf_safetyquestgiver', 's_265', 0, 230),
  (461072, '', 'conversation/lf_safetyquestgiver', 's_233', 0, 236),
  (461073, '', 'conversation/lf_safetyquestgiver', 's_249', 0, 252),
  (461074, '', 'conversation/lf_safetyquestgiver', 's_238', 301, 241),
  (461075, '', 'conversation/lf_safetyquestgiver', 's_244', 0, 246),
  (461076, '', 'conversation/lf_safetyquestgiver', 's_254', 301, 257),
  (461077, '', 'conversation/lf_safetyquestgiver', 's_260', 0, 262),
  (461078, '', 'conversation/lf_safetyquestgiver', 's_270', 0, 273),
  (461079, '', 'conversation/lf_safetyquestgiver', 's_284', 305, 288),
  (461080, '', 'conversation/lf_safetyquestgiver', 's_276', 304, 280),
  (461081, '', 'conversation/lf_safetyquestgiver', 's_270', 0, 273),
  (461082, '', 'conversation/lf_safetyquestgiver', 's_296', 0, 300),
  (461083, '', 'conversation/lf_safetyquestgiver', 's_320', 0, 324),
  (461084, '', 'conversation/lf_safetyquestgiver', 's_304', 301, 308),
  (461085, '', 'conversation/lf_safetyquestgiver', 's_312', 0, 316),
  (461086, '', 'conversation/lf_safetyquestgiver', 's_328', 301, 332),
  (461087, '', 'conversation/lf_safetyquestgiver', 's_336', 0, 340),
  (461088, '', 'conversation/lf_safetyquestgiver', 's_344', 0, 346),
  (461089, '', 'conversation/lf_safetyquestgiver', 's_352', 305, 354),
  (461090, '', 'conversation/lf_safetyquestgiver', 's_348', 304, 350),
  (461091, '', 'conversation/lf_safetyquestgiver', 's_344', 0, 346),
  (461092, '', 'conversation/lf_safetyquestgiver', 's_358', 301, 360),
  (461093, '', 'conversation/lf_safetyquestgiver', 's_362', 301, 364),
  (461094, '', 'conversation/lf_safetyquestgiver', 's_388', 0, 390),
  (461095, '', 'conversation/lf_safetyquestgiver', 's_392', 305, 394),
  (461096, '', 'conversation/lf_safetyquestgiver', 's_368', 304, 370),
  (461097, '', 'conversation/lf_safetyquestgiver', 's_372', 0, 374),
  (461098, '', 'conversation/lf_safetyquestgiver', 's_376', 0, 378),
  (461099, '', 'conversation/lf_safetyquestgiver', 's_388', 0, 390),
  (461100, '', 'conversation/lf_safetyquestgiver', 's_384', 304, 386),
  (461101, '', 'conversation/lf_safetyquestgiver', 's_380', 304, 382),
  (461102, '', 'conversation/lf_safetyquestgiver', 's_384', 304, 386),
  (461103, '', 'conversation/c_ddroid_droid', 's_54', 0, 56),
  (461104, '', 'conversation/c_ddroid_droid', 's_94', 301, 96),
  (461105, '', 'conversation/c_ddroid_droid', 's_98', 0, 100),
  (461106, '', 'conversation/c_ddroid_droid', 's_102', 0, 104),
  (461107, '', 'conversation/c_ddroid_droid', 's_58', 0, 60),
  (461108, '', 'conversation/c_ddroid_droid', 's_74', 0, 76),
  (461109, '', 'conversation/c_ddroid_droid', 's_90', 0, 92),
  (461110, '', 'conversation/c_ddroid_droid', 's_62', 0, 64),
  (461111, '', 'conversation/c_ddroid_droid', 's_66', 301, 68),
  (461112, '', 'conversation/c_ddroid_droid', 's_70', 0, 72),
  (461113, '', 'conversation/c_ddroid_droid', 's_78', 0, 80),
  (461114, '', 'conversation/c_ddroid_droid', 's_86', 0, 88),
  (461115, '', 'conversation/c_ddroid_droid', 's_82', 301, 84),
  (461116, '', 'conversation/c_ddroid_droid', 's_54', 0, 56),
  (461117, '', 'conversation/c_ddroid_droid', 's_94', 301, 96),
  (461118, '', 'conversation/c_ddroid_droid', 's_136', 0, 138),
  (461119, '', 'conversation/c_ddroid_droid', 's_140', 0, 142),
  (461120, '', 'conversation/c_ddroid_droid', 's_108', 0, 110),
  (461121, '', 'conversation/c_ddroid_droid', 's_112', 0, 114),
  (461122, '', 'conversation/c_ddroid_droid', 's_116', 0, 118),
  (461123, '', 'conversation/c_ddroid_droid', 's_120', 315, 122),
  (461124, '', 'conversation/c_ddroid_droid', 's_124', 315, 126),
  (461125, '', 'conversation/c_ddroid_droid', 's_128', 0, 130),
  (461126, '', 'conversation/c_ddroid_droid', 's_132', 315, 134),
  (461127, '', 'conversation/c_ddroid_selan', 's_215', 0, 219),
  (461128, '', 'conversation/c_ddroid_selan', 's_223', 0, 227),
  (461129, '', 'conversation/c_ddroid_selan', 's_231', 308, 235),
  (461130, '', 'conversation/c_ddroid_amarent', 's_281', 0, 283),
  (461131, '', 'conversation/c_ddroid_amarent', 's_301', 0, 303),
  (461132, '', 'conversation/c_ddroid_amarent', 's_281', 0, 2283),
  (461133, '', 'conversation/c_ddroid_amarent', 's_301', 0, 303),
  (461134, '', 'conversation/c_ddroid_amarent', 's_301', 0, 303),
  (461135, '', 'conversation/c_ddroid_amarent', 's_285', 0, 287),
  (461136, '', 'conversation/c_ddroid_amarent', 's_301', 0, 303),
  (461137, '', 'conversation/c_ddroid_amarent', 's_289', 309, 291),
  (461138, '', 'conversation/c_ddroid_amarent', 's_293', 0, 295),
  (461139, '', 'conversation/c_ddroid_amarent', 's_297', 309, 299),
  (461140, '', 'conversation/c_ddroid_amarent', 's_305', 310, 307),
  (461141, '', 'conversation/c_ddroid_amarent', 's_309', 311, 311),
  (461142, '', 'conversation/c_ddroid_amarent', 's_316', 305, 317),
  (461143, '', 'conversation/c_ddroid_valance', 's_1172', 312, 1174),
  (461144, '', 'conversation/c_ddroid_valance', 's_1176', 312, 1178),
  (461145, '', 'conversation/c_ddroid_valance', 's_1182', 0, 1184),
  (461146, '', 'conversation/c_ddroid_valance', 's_1182', 0, 1184),
  (461147, '', 'conversation/c_ddroid_valance', 's_1182', 0, 1184),
  (461148, '', 'conversation/c_ddroid_valance', 's_1186', 0, 1188),
  (461149, '', 'conversation/c_ddroid_valance', 's_1190', 0, 1192),
  (461150, '', 'conversation/c_ddroid_valance', 's_1194', 0, 1196),
  (461151, '', 'conversation/c_ddroid_valance', 's_1206', 301, 1208),
  (461152, '', 'conversation/c_ddroid_valance', 's_1210', 0, 1212),
  (461153, '', 'conversation/c_ddroid_valance', 's_1198', 301, 1200),
  (461154, '', 'conversation/c_ddroid_valance', 's_1202', 0, 1204),
  (461155, '', 'conversation/c_ddroid_valance', 's_1230', 0, 1232),
  (461156, '', 'conversation/c_ddroid_valance', 's_1216', 314, 1218),
  (461157, '', 'conversation/c_ddroid_valance', 's_1230', 0, 1232),
  (461158, '', 'conversation/c_ddroid_valance', 's_1216', 314, 1220),
  (461159, '', 'conversation/c_ddroid_valance', 's_1230', 0, 1232),
  (461160, '', 'conversation/c_ddroid_valance', 's_1222', 313, 1224),
  (461161, '', 'conversation/c_ddroid_valance', 's_1226', 0, 1228),
  (461162, '', 'conversation/c_ddroid_valance', 's_1256', 313, 1258),
  (461163, '', 'conversation/c_ddroid_valance', 's_1260', 0, 1262),
  (461164, '', 'conversation/c_ddroid_valance', 's_1236', 0, 1238),
  (461165, '', 'conversation/c_ddroid_valance', 's_1248', 0, 1250),
  (461166, '', 'conversation/c_ddroid_valance', 's_1240', 316, 1242),
  (461167, '', 'conversation/c_ddroid_valance', 's_1244', 0, 1246),
  (461168, '', 'conversation/c_ddroid_valance', 's_1266', 0, 1268),
  (461169, '', 'conversation/c_sink_imp', 's_1338', 0, 1340),
  (461170, '', 'conversation/c_sink_imp', 's_1346', 0, 1348),
  (461171, '', 'conversation/c_sink_imp', 's_1342', 301, 1344),
  (461172, '', 'conversation/c_sink_imp', 's_1346', 0, 1348),
  (461173, '', 'conversation/c_sink_imp', 's_1352', 0, 1354),
  (461174, '', 'conversation/c_sink_imp', 's_1356', 0, 1358),
  (461175, '', 'conversation/c_sink_imp', 's_1372', 317, 1374),
  (461176, '', 'conversation/c_sink_imp', 's_1376', 0, 1378),
  (461177, '', 'conversation/c_sink_imp', 's_1360', 0, 1362),
  (461178, '', 'conversation/c_sink_imp', 's_1376', 0, 1378),
  (461179, '', 'conversation/c_sink_imp', 's_1364', 317, 1366),
  (461180, '', 'conversation/c_sink_imp', 's_1368', 0, 1370),
  (461181, '', 'conversation/c_sink_imp', 's_1382', 305, 1384),
  (461182, '', 'conversation/c_sink_imp', 's_1388', 0, 1390),
  (461183, '', 'conversation/c_sink_imp', 's_1392', 0, 1394),
  (461184, '', 'conversation/c_sink_imp', 's_1396', 0, 1398),
  (461185, '', 'conversation/c_sink_imp', 's_1392', 0, 1394),
  (461186, '', 'conversation/c_sink_imp', 's_1396', 0, 3398),
  (461187, '', 'conversation/c_sink_imp', 's_1392', 0, 1394),
  (461188, '', 'conversation/c_sink_imp', 's_1404', 318, 1406),
  (461189, '', 'conversation/c_sink_imp', 's_1400', 313, 1402),
  (461190, '', 'conversation/c_sink_imp', 's_1404', 318, 1406),
  (461191, '', 'conversation/c_sink_imp', 's_1410', 0, 1412),
  (461192, '', 'conversation/c_sink_imp', 's_1414', 313, 1416),
  (461193, '', 'conversation/c_sink_imp', 's_1418', 0, 1420),
  (461194, '', 'conversation/c_sink_imp', 's_1410', 0, 1412),
  (461195, '', 'conversation/c_sink_imp', 's_1422', 318, 1424),
  (461196, '', 'conversation/c_sink_imp', 's_1426', 318, 1428),
  (461197, '', 'conversation/c_sink_imp', 's_1432', 0, 1434),
  (461198, '', 'conversation/c_sink_reb', 's_1118', 0, 1120),
  (461199, '', 'conversation/c_sink_reb', 's_1126', 0, 1128),
  (461200, '', 'conversation/c_sink_reb', 's_1122', 301, 1124),
  (461201, '', 'conversation/c_sink_reb', 's_1126', 0, 1128),
  (461202, '', 'conversation/c_sink_reb', 's_1132', 0, 1134),
  (461203, '', 'conversation/c_sink_reb', 's_1136', 0, 1138),
  (461204, '', 'conversation/c_sink_reb', 's_1156', 317, 1158),
  (461205, '', 'conversation/c_sink_reb', 's_1140', 0, 1142),
  (461206, '', 'conversation/c_sink_reb', 's_1144', 0, 1146),
  (461207, '', 'conversation/c_sink_reb', 's_1148', 0, 1150),
  (461208, '', 'conversation/c_sink_reb', 's_1156', 317, 1158),
  (461209, '', 'conversation/c_sink_reb', 's_1152', 0, 1154),
  (461210, '', 'conversation/c_sink_reb', 's_1166', 305, 1168),
  (461211, '', 'conversation/c_sink_reb', 's_1172', 0, 1174),
  (461212, '', 'conversation/c_sink_reb', 's_1176', 0, 1178),
  (461213, '', 'conversation/c_sink_reb', 's_1180', 0, 1182),
  (461214, '', 'conversation/c_sink_reb', 's_1176', 0, 1178),
  (461215, '', 'conversation/c_sink_reb', 's_1180', 0, 3182),
  (461216, '', 'conversation/c_sink_reb', 's_1176', 0, 1178),
  (461217, '', 'conversation/c_sink_reb', 's_1188', 318, 1190),
  (461218, '', 'conversation/c_sink_reb', 's_1184', 313, 1186),
  (461219, '', 'conversation/c_sink_reb', 's_1188', 318, 1190),
  (461220, '', 'conversation/c_sink_reb', 's_1194', 0, 1196),
  (461221, '', 'conversation/c_sink_reb', 's_1198', 313, 1200),
  (461222, '', 'conversation/c_sink_reb', 's_1202', 0, 1204),
  (461223, '', 'conversation/c_sink_reb', 's_1194', 0, 1196),
  (461224, '', 'conversation/c_sink_reb', 's_1206', 318, 1208),
  (461225, '', 'conversation/c_sink_reb', 's_1210', 318, 1212),
  (461226, '', 'conversation/c_sink_reb', 's_1216', 0, 1218),
  (461227, '', 'conversation/c_story1_1_neu_quest', 's_384', 0, 386),
  (461228, '', 'conversation/c_story1_1_neu_quest', 's_396', 301, 398),
  (461229, '', 'conversation/c_story1_1_neu_quest', 's_400', 0, 402),
  (461230, '', 'conversation/c_story1_1_neu_quest', 's_388', 301, 390),
  (461231, '', 'conversation/c_story1_1_neu_quest', 's_392', 0, 394),
  (461232, '', 'conversation/c_story1_1_neu_quest', 's_406', 0, 408),
  (461233, '', 'conversation/c_story1_1_neu_quest', 's_430', 0, 432),
  (461234, '', 'conversation/c_story1_1_neu_quest', 's_434', 305, 436),
  (461235, '', 'conversation/c_story1_1_neu_quest', 's_410', 0, 412),
  (461236, '', 'conversation/c_story1_1_neu_quest', 's_434', 305, 436),
  (461237, '', 'conversation/c_story1_1_neu_quest', 's_414', 0, 416),
  (461238, '', 'conversation/c_story1_1_neu_quest', 's_418', 0, 420),
  (461239, '', 'conversation/c_story1_1_neu_quest', 's_422', 320, 424),
  (461240, '', 'conversation/c_story1_1_neu_quest', 's_426', 0, 428),
  (461241, '', 'conversation/c_story1_1_neu_quest', 's_442', 0, 444),
  (461242, '', 'conversation/c_story1_1_neu_quest', 's_454', 321, 456),
  (461243, '', 'conversation/c_story1_1_neu_quest', 's_458', 0, 460),
  (461244, '', 'conversation/c_story1_1_neu_quest', 's_446', 321, 448),
  (461245, '', 'conversation/c_story1_1_neu_quest', 's_450', 0, 452),
  (461246, '', 'conversation/c_story1_1_neu_quest', 's_454', 321, 456),
  (461247, '', 'conversation/c_story1_1_neu_quest', 's_458', 0, 460),
  (461248, '', 'conversation/c_story1_1_neu_quest', 's_454', 321, 456),
  (461249, '', 'conversation/c_story1_1_neu_quest', 's_458', 0, 460),
  (461250, '', 'conversation/c_story1_1_reb_quest', 's_163', 0, 165),
  (461251, '', 'conversation/c_story1_1_reb_quest', 's_185', 301, 187),
  (461252, '', 'conversation/c_story1_1_reb_quest', 's_189', 0, 191),
  (461253, '', 'conversation/c_story1_1_reb_quest', 's_167', 301, 169),
  (461254, '', 'conversation/c_story1_1_reb_quest', 's_171', 0, 183),
  (461255, '', 'conversation/c_story1_1_reb_quest', 's_195', 0, 197),
  (461256, '', 'conversation/c_story1_1_reb_quest', 's_229', 0, 233),
  (461257, '', 'conversation/c_story1_1_reb_quest', 's_237', 305, 241),
  (461258, '', 'conversation/c_story1_1_reb_quest', 's_199', 0, 201),
  (461259, '', 'conversation/c_story1_1_reb_quest', 's_237', 305, 241),
  (461260, '', 'conversation/c_story1_1_reb_quest', 's_203', 0, 205),
  (461261, '', 'conversation/c_story1_1_reb_quest', 's_216', 320, 218),
  (461262, '', 'conversation/c_story1_1_reb_quest', 's_207', 0, 209),
  (461263, '', 'conversation/c_story1_1_reb_quest', 's_216', 320, 218),
  (461264, '', 'conversation/c_story1_1_reb_quest', 's_211', 320, 213),
  (461265, '', 'conversation/c_story1_1_reb_quest', 's_221', 0, 225),
  (461266, '', 'conversation/c_story1_1_reb_quest', 's_253', 0, 257),
  (461267, '', 'conversation/c_story1_1_reb_quest', 's_277', 321, 281),
  (461268, '', 'conversation/c_story1_1_reb_quest', 's_285', 0, 289),
  (461269, '', 'conversation/c_story1_1_reb_quest', 's_261', 321, 265),
  (461270, '', 'conversation/c_story1_1_reb_quest', 's_269', 0, 273),
  (461271, '', 'conversation/c_story1_1_reb_quest', 's_277', 321, 281),
  (461272, '', 'conversation/c_story1_1_reb_quest', 's_285', 0, 289),
  (461273, '', 'conversation/c_story1_1_reb_quest', 's_277', 321, 281),
  (461274, '', 'conversation/c_story1_1_reb_quest', 's_285', 0, 289),
  (461275, '', 'conversation/c_story1_1_imp_quest', 's_230', 0, 232),
  (461276, '', 'conversation/c_story1_1_imp_quest', 's_242', 301, 244),
  (461277, '', 'conversation/c_story1_1_imp_quest', 's_246', 0, 248),
  (461278, '', 'conversation/c_story1_1_imp_quest', 's_234', 301, 236),
  (461279, '', 'conversation/c_story1_1_imp_quest', 's_238', 0, 240),
  (461280, '', 'conversation/c_story1_1_imp_quest', 's_252', 0, 254),
  (461281, '', 'conversation/c_story1_1_imp_quest', 's_276', 0, 278),
  (461282, '', 'conversation/c_story1_1_imp_quest', 's_280', 305, 282),
  (461283, '', 'conversation/c_story1_1_imp_quest', 's_256', 0, 258),
  (461284, '', 'conversation/c_story1_1_imp_quest', 's_280', 305, 282),
  (461285, '', 'conversation/c_story1_1_imp_quest', 's_260', 0, 262),
  (461286, '', 'conversation/c_story1_1_imp_quest', 's_264', 0, 266),
  (461287, '', 'conversation/c_story1_1_imp_quest', 's_268', 320, 270),
  (461288, '', 'conversation/c_story1_1_imp_quest', 's_272', 0, 274),
  (461289, '', 'conversation/c_story1_1_imp_quest', 's_288', 0, 290),
  (461290, '', 'conversation/c_story1_1_imp_quest', 's_300', 321, 302),
  (461291, '', 'conversation/c_story1_1_imp_quest', 's_304', 0, 306),
  (461292, '', 'conversation/c_story1_1_imp_quest', 's_292', 321, 294),
  (461293, '', 'conversation/c_story1_1_imp_quest', 's_296', 0, 298),
  (461294, '', 'conversation/c_story1_1_imp_quest', 's_300', 321, 302),
  (461295, '', 'conversation/c_story1_1_imp_quest', 's_304', 0, 306),
  (461296, '', 'conversation/c_story1_1_imp_quest', 's_300', 321, 302),
  (461297, '', 'conversation/c_story1_1_imp_quest', 's_304', 0, 306),
  (461298, '', 'conversation/c_story1_1_doc', 's_720', 0, 722),
  (461299, '', 'conversation/c_story1_1_doc', 's_724', 0, 726),
  (461300, '', 'conversation/c_story1_1_doc', 's_732', 0, 734),
  (461301, '', 'conversation/c_story1_1_doc', 's_728', 319, 730),
  (461302, '', 'conversation/c_story1_1_doc', 's_736', 319, 738),
  (461303, '', 'conversation/c_story1_2_mole', 's_31', 0, 33),
  (461304, '', 'conversation/c_story1_2_mole', 's_41', 0, 43),
  (461305, '', 'conversation/c_story1_2_mole', 's_27', 322, 29),
  (461306, '', 'conversation/c_story1_2_mole', 's_31', 0, 33),
  (461307, '', 'conversation/c_story1_2_mole', 's_41', 0, 43),
  (461308, '', 'conversation/c_story1_2_chemist', 's_40', 0, 42),
  (461309, '', 'conversation/c_story1_2_chemist', 's_38', 0, 39),
  (461310, '', 'conversation/c_story1_2_chemist', 's_96', 0, 100),
  (461311, '', 'conversation/c_story1_2_chemist', 's_98', 0, 102),
  (461312, '', 'conversation/c_story1_2_chemist', 's_104', 0, 106),
  (461313, '', 'conversation/c_story1_2_chemist', 's_108', 0, 106),
  (461314, '', 'conversation/c_story1_2_chemist', 's_110', 323, 116),
  (461315, '', 'conversation/c_story1_2_chemist', 's_112', 323, 118),
  (461316, '', 'conversation/c_story1_2_chemist', 's_114', 323, 120);

INSERT IGNORE INTO conversation_option_batches (id, option_id) VALUES
  (315001, 461001),
  (315001, 461002),
  (315001, 461003),
  (315002, 461004),
  (315002, 461005),
  (315003, 461006),
  (315004, 461007),
  (315004, 461008),
  (315005, 461009),
  (315005, 461010),
  (315006, 461011),
  (315007, 461012),
  (315008, 461013),
  (315009, 461014),
  (315009, 461015),
  (315010, 461016),
  (315010, 461017),
  (315011, 461018),
  (315011, 461019),
  (315012, 461020),
  (315012, 461021),
  (315012, 461022),
  (315013, 461023),
  (315013, 461024),
  (315014, 461025),
  (315015, 461026),
  (315015, 461027),
  (315016, 461028),
  (315016, 461029),
  (315017, 461030),
  (315018, 461031),
  (315019, 461032),
  (315020, 461033),
  (315020, 461034),
  (315021, 461035),
  (315021, 461036),
  (315022, 461037),
  (315022, 461038),
  (315023, 461039),
  (315023, 461040),
  (315023, 461041),
  (315024, 461042),
  (315024, 461043),
  (315025, 461044),
  (315025, 461045),
  (315026, 461046),
  (315026, 461047),
  (315027, 461048),
  (315027, 461049),
  (315028, 461050),
  (315028, 461051),
  (315029, 461052),
  (315029, 461053),
  (315029, 461054),
  (315030, 461055),
  (315030, 461056),
  (315031, 461057),
  (315031, 461058),
  (315032, 461059),
  (315032, 461060),
  (315033, 461061),
  (315034, 461062),
  (315034, 461063),
  (315035, 461064),
  (315035, 461065),
  (315036, 461066),
  (315037, 461067),
  (315037, 461068),
  (315038, 461069),
  (315038, 461070),
  (315038, 461071),
  (315039, 461072),
  (315039, 461073),
  (315040, 461074),
  (315040, 461075),
  (315041, 461076),
  (315041, 461077),
  (315042, 461078),
  (315042, 461079),
  (315043, 461080),
  (315043, 461081),
  (315044, 461082),
  (315044, 461083),
  (315045, 461084),
  (315045, 461085),
  (315046, 461086),
  (315046, 461087),
  (315047, 461088),
  (315047, 461089),
  (315048, 461090),
  (315048, 461091),
  (315049, 461092),
  (315049, 461093),
  (315050, 461094),
  (315050, 461095),
  (315051, 461096),
  (315051, 461097),
  (315051, 461098),
  (315051, 461099),
  (315052, 461100),
  (315053, 461101),
  (315053, 461102),
  (315054, 461103),
  (315054, 461104),
  (315054, 461105),
  (315054, 461106),
  (315055, 461107),
  (315055, 461108),
  (315055, 461109),
  (315056, 461110),
  (315057, 461111),
  (315057, 461112),
  (315058, 461113),
  (315058, 461114),
  (315059, 461115),
  (315060, 461116),
  (315060, 461117),
  (315061, 461118),
  (315061, 461119),
  (315062, 461120),
  (315063, 461121),
  (315064, 461122),
  (315065, 461123),
  (315065, 461124),
  (315065, 461125),
  (315066, 461126),
  (315067, 461127),
  (315068, 461128),
  (315069, 461129),
  (315070, 461130),
  (315070, 461131),
  (315071, 461132),
  (315071, 461133),
  (315072, 461134),
  (315073, 461135),
  (315073, 461136),
  (315074, 461137),
  (315074, 461138),
  (315075, 461139),
  (315076, 461140),
  (315076, 461141),
  (315077, 461142),
  (315078, 461143),
  (315078, 461144),
  (315079, 461145),
  (315080, 461146),
  (315081, 461147),
  (315082, 461148),
  (315083, 461149),
  (315084, 461150),
  (315084, 461151),
  (315084, 461152),
  (315085, 461153),
  (315085, 461154),
  (315086, 461155),
  (315087, 461156),
  (315087, 461157),
  (315088, 461158),
  (315088, 461159),
  (315089, 461160),
  (315089, 461161),
  (315090, 461162),
  (315090, 461163),
  (315091, 461164),
  (315091, 461165),
  (315092, 461166),
  (315092, 461167),
  (315093, 461168),
  (315094, 461169),
  (315094, 461170),
  (315095, 461171),
  (315095, 461172),
  (315096, 461173),
  (315097, 461174),
  (315097, 461175),
  (315097, 461176),
  (315098, 461177),
  (315098, 461178),
  (315099, 461179),
  (315099, 461180),
  (315100, 461181),
  (315101, 461182),
  (315101, 461183),
  (315102, 461184),
  (315102, 461185),
  (315103, 461186),
  (315103, 461187),
  (315104, 461188),
  (315105, 461189),
  (315105, 461190),
  (315106, 461191),
  (315106, 461192),
  (315107, 461193),
  (315107, 461194),
  (315108, 461195),
  (315108, 461196),
  (315109, 461197),
  (315110, 461198),
  (315110, 461199),
  (315111, 461200),
  (315111, 461201),
  (315112, 461202),
  (315113, 461203),
  (315113, 461204),
  (315114, 461205),
  (315115, 461206),
  (315116, 461207),
  (315117, 461208),
  (315117, 461209),
  (315118, 461210),
  (315119, 461211),
  (315119, 461212),
  (315120, 461213),
  (315120, 461214),
  (315121, 461215),
  (315121, 461216),
  (315122, 461217),
  (315123, 461218),
  (315123, 461219),
  (315124, 461220),
  (315124, 461221),
  (315125, 461222),
  (315125, 461223),
  (315126, 461224),
  (315126, 461225),
  (315127, 461226),
  (315128, 461227),
  (315128, 461228),
  (315128, 461229),
  (315129, 461230),
  (315129, 461231),
  (315130, 461232),
  (315130, 461233),
  (315130, 461234),
  (315131, 461235),
  (315131, 461236),
  (315132, 461237),
  (315133, 461238),
  (315134, 461239),
  (315134, 461240),
  (315135, 461241),
  (315135, 461242),
  (315135, 461243),
  (315136, 461244),
  (315136, 461245),
  (315137, 461246),
  (315137, 461247),
  (315138, 461248),
  (315138, 461249),
  (315139, 461250),
  (315139, 461251),
  (315139, 461252),
  (315140, 461253),
  (315140, 461254),
  (315141, 461255),
  (315141, 461256),
  (315141, 461257),
  (315142, 461258),
  (315142, 461259),
  (315143, 461260),
  (315143, 461261),
  (315144, 461262),
  (315144, 461263),
  (315145, 461264),
  (315145, 461265),
  (315146, 461266),
  (315146, 461267),
  (315146, 461268),
  (315147, 461269),
  (315147, 461270),
  (315148, 461271),
  (315148, 461272),
  (315149, 461273),
  (315149, 461274),
  (315150, 461275),
  (315150, 461276),
  (315150, 461277),
  (315151, 461278),
  (315151, 461279),
  (315152, 461280),
  (315152, 461281),
  (315152, 461282),
  (315153, 461283),
  (315153, 461284),
  (315154, 461285),
  (315155, 461286),
  (315156, 461287),
  (315156, 461288),
  (315157, 461289),
  (315157, 461290),
  (315157, 461291),
  (315158, 461292),
  (315158, 461293),
  (315159, 461294),
  (315159, 461295),
  (315160, 461296),
  (315160, 461297),
  (315161, 461298),
  (315162, 461299),
  (315162, 461300),
  (315163, 461301),
  (315164, 461302),
  (315165, 461303),
  (315165, 461304),
  (315166, 461305),
  (315166, 461306),
  (315166, 461307),
  (315167, 461308),
  (315167, 461309),
  (315168, 461310),
  (315169, 461311),
  (315170, 461312),
  (315171, 461313),
  (315172, 461314),
  (315172, 461315),
  (315172, 461316);

INSERT IGNORE INTO conversation_pages (conversation_id, page, customText, stfFile, stfVariable, option_batch, animation) VALUES
  (3101, 550, '', 'conversation/c_impdefector_jom', 's_550', 315001, 0),
  (3101, 554, '', 'conversation/c_impdefector_jom', 's_554', 315002, 0),
  (3101, 572, '', 'conversation/c_impdefector_jom', 's_572', 0, 0),
  (3101, 574, '', 'conversation/c_impdefector_jom', 's_574', 315003, 0),
  (3101, 578, '', 'conversation/c_impdefector_jom', 's_578', 315004, 0),
  (3101, 588, '', 'conversation/c_impdefector_jom', 's_588', 0, 0),
  (3101, 590, '', 'conversation/c_impdefector_jom', 's_590', 315005, 0),
  (3101, 600, '', 'conversation/c_impdefector_jom', 's_600', 0, 0),
  (3101, 558, '', 'conversation/c_impdefector_jom', 's_558', 0, 0),
  (3101, 562, '', 'conversation/c_impdefector_jom', 's_562', 0, 0),
  (3101, 566, '', 'conversation/c_impdefector_jom', 's_566', 0, 0),
  (3101, 570, '', 'conversation/c_impdefector_jom', 's_570', 0, 0),
  (3101, 582, '', 'conversation/c_impdefector_jom', 's_582', 0, 0),
  (3101, 586, '', 'conversation/c_impdefector_jom', 's_586', 0, 0),
  (3101, 594, '', 'conversation/c_impdefector_jom', 's_594', 0, 0),
  (3101, 598, '', 'conversation/c_impdefector_jom', 's_598', 0, 0),
  (3102, 58, '', 'conversation/c_impdefector_def', 's_58', 315006, 0),
  (3102, 62, '', 'conversation/c_impdefector_def', 's_62', 315007, 0),
  (3102, 66, '', 'conversation/c_impdefector_def', 's_66', 315008, 0),
  (3102, 72, '', 'conversation/c_impdefector_def', 's_72', 0, 0),
  (3102, 74, '', 'conversation/c_impdefector_def', 's_74', 0, 0),
  (3102, 70, '', 'conversation/c_impdefector_def', 's_70', 0, 0),
  (3103, 53, '', 'conversation/c_impdefector_teslo', 's_53', 315009, 0),
  (3103, 57, '', 'conversation/c_impdefector_teslo', 's_57', 315010, 0),
  (3103, 69, '', 'conversation/c_impdefector_teslo', 's_69', 315011, 0),
  (3103, 79, '', 'conversation/c_impdefector_teslo', 's_79', 0, 0),
  (3103, 61, '', 'conversation/c_impdefector_teslo', 's_61', 0, 0),
  (3103, 65, '', 'conversation/c_impdefector_teslo', 's_65', 0, 0),
  (3103, 73, '', 'conversation/c_impdefector_teslo', 's_73', 0, 0),
  (3103, 77, '', 'conversation/c_impdefector_teslo', 's_77', 0, 0),
  (3104, 496, '', 'conversation/c_rebdefector_jaek', 's_496', 315012, 0),
  (3104, 500, '', 'conversation/c_rebdefector_jaek', 's_500', 315013, 0),
  (3104, 518, '', 'conversation/c_rebdefector_jaek', 's_518', 0, 0),
  (3104, 520, '', 'conversation/c_rebdefector_jaek', 's_520', 315014, 0),
  (3104, 524, '', 'conversation/c_rebdefector_jaek', 's_524', 315015, 0),
  (3104, 534, '', 'conversation/c_rebdefector_jaek', 's_534', 0, 0),
  (3104, 536, '', 'conversation/c_rebdefector_jaek', 's_536', 315016, 0),
  (3104, 546, '', 'conversation/c_rebdefector_jaek', 's_546', 0, 0),
  (3104, 504, '', 'conversation/c_rebdefector_jaek', 's_504', 0, 0),
  (3104, 508, '', 'conversation/c_rebdefector_jaek', 's_508', 0, 0),
  (3104, 512, '', 'conversation/c_rebdefector_jaek', 's_512', 0, 0),
  (3104, 516, '', 'conversation/c_rebdefector_jaek', 's_516', 0, 0),
  (3104, 528, '', 'conversation/c_rebdefector_jaek', 's_528', 0, 0),
  (3104, 532, '', 'conversation/c_rebdefector_jaek', 's_532', 0, 0),
  (3104, 540, '', 'conversation/c_rebdefector_jaek', 's_540', 0, 0),
  (3104, 544, '', 'conversation/c_rebdefector_jaek', 's_544', 0, 0),
  (3105, 800, '', 'conversation/c_rebdefector_def', 's_800', 315017, 0),
  (3105, 804, '', 'conversation/c_rebdefector_def', 's_804', 315018, 0),
  (3105, 808, '', 'conversation/c_rebdefector_def', 's_808', 315019, 0),
  (3105, 814, '', 'conversation/c_rebdefector_def', 's_814', 0, 0),
  (3105, 816, '', 'conversation/c_rebdefector_def', 's_816', 0, 0),
  (3105, 812, '', 'conversation/c_rebdefector_def', 's_812', 0, 0),
  (3106, 850, '', 'conversation/c_rebdefector_allard', 's_850', 315020, 0),
  (3106, 854, '', 'conversation/c_rebdefector_allard', 's_854', 315021, 0),
  (3106, 866, '', 'conversation/c_rebdefector_allard', 's_866', 315022, 0),
  (3106, 876, '', 'conversation/c_rebdefector_allard', 's_876', 0, 0),
  (3106, 858, '', 'conversation/c_rebdefector_allard', 's_858', 0, 0),
  (3106, 862, '', 'conversation/c_rebdefector_allard', 's_862', 0, 0),
  (3106, 870, '', 'conversation/c_rebdefector_allard', 's_870', 0, 0),
  (3106, 874, '', 'conversation/c_rebdefector_allard', 's_874', 0, 0),
  (3107, 159, '', 'conversation/lf_killmite', 's_159', 315023, 0),
  (3107, 164, '', 'conversation/lf_killmite', 's_164', 315024, 0),
  (3107, 185, '', 'conversation/lf_killmite', 's_185', 315025, 0),
  (3107, 188, '', 'conversation/lf_killmite', 's_188', 315026, 0),
  (3107, 2188, '', 'conversation/lf_killmite', 's_188', 315027, 0),
  (3107, 193, '', 'conversation/lf_killmite', 's_193', 315028, 0),
  (3107, 217, '', 'conversation/lf_killmite', 's_217', 0, 0),
  (3107, 169, '', 'conversation/lf_killmite', 's_169', 0, 0),
  (3107, 175, '', 'conversation/lf_killmite', 's_175', 0, 0),
  (3107, 180, '', 'conversation/lf_killmite', 's_180', 0, 0),
  (3107, 199, '', 'conversation/lf_killmite', 's_199', 0, 0),
  (3107, 204, '', 'conversation/lf_killmite', 's_204', 0, 0),
  (3107, 209, '', 'conversation/lf_killmite', 's_209', 0, 0),
  (3107, 215, '', 'conversation/lf_killmite', 's_215', 0, 0),
  (3108, 109, '', 'conversation/lf_safetyquestgiver', 's_109', 315029, 0),
  (3108, 113, '', 'conversation/lf_safetyquestgiver', 's_113', 315030, 0),
  (3108, 125, '', 'conversation/lf_safetyquestgiver', 's_125', 315031, 0),
  (3108, 142, '', 'conversation/lf_safetyquestgiver', 's_142', 315032, 0),
  (3108, 162, '', 'conversation/lf_safetyquestgiver', 's_162', 315033, 0),
  (3108, 2162, '', 'conversation/lf_safetyquestgiver', 's_162', 315034, 0),
  (3108, 182, '', 'conversation/lf_safetyquestgiver', 's_182', 315035, 0),
  (3108, 202, '', 'conversation/lf_safetyquestgiver', 's_202', 315036, 0),
  (3108, 2202, '', 'conversation/lf_safetyquestgiver', 's_202', 315037, 0),
  (3108, 222, '', 'conversation/lf_safetyquestgiver', 's_222', 315038, 0),
  (3108, 230, '', 'conversation/lf_safetyquestgiver', 's_230', 315039, 0),
  (3108, 236, '', 'conversation/lf_safetyquestgiver', 's_236', 315040, 0),
  (3108, 252, '', 'conversation/lf_safetyquestgiver', 's_252', 315041, 0),
  (3108, 268, '', 'conversation/lf_safetyquestgiver', 's_268', 315042, 0),
  (3108, 2268, '', 'conversation/lf_safetyquestgiver', 's_268', 315043, 0),
  (3108, 292, '', 'conversation/lf_safetyquestgiver', 's_292', 315044, 0),
  (3108, 300, '', 'conversation/lf_safetyquestgiver', 's_300', 315045, 0),
  (3108, 324, '', 'conversation/lf_safetyquestgiver', 's_324', 315046, 0),
  (3108, 342, '', 'conversation/lf_safetyquestgiver', 's_342', 315047, 0),
  (3108, 2342, '', 'conversation/lf_safetyquestgiver', 's_342', 315048, 0),
  (3108, 356, '', 'conversation/lf_safetyquestgiver', 's_356', 315049, 0),
  (3108, 366, '', 'conversation/lf_safetyquestgiver', 's_366', 315050, 0),
  (3108, 2366, '', 'conversation/lf_safetyquestgiver', 's_366', 315051, 0),
  (3108, 374, '', 'conversation/lf_safetyquestgiver', 's_374', 315052, 0),
  (3108, 378, '', 'conversation/lf_safetyquestgiver', 's_378', 315053, 0),
  (3108, 396, '', 'conversation/lf_safetyquestgiver', 's_396', 0, 0),
  (3108, 117, '', 'conversation/lf_safetyquestgiver', 's_117', 0, 0),
  (3108, 121, '', 'conversation/lf_safetyquestgiver', 's_121', 0, 0),
  (3108, 129, '', 'conversation/lf_safetyquestgiver', 's_129', 0, 0),
  (3108, 134, '', 'conversation/lf_safetyquestgiver', 's_134', 0, 0),
  (3108, 150, '', 'conversation/lf_safetyquestgiver', 's_150', 0, 0),
  (3108, 158, '', 'conversation/lf_safetyquestgiver', 's_158', 0, 0),
  (3108, 170, '', 'conversation/lf_safetyquestgiver', 's_170', 0, 0),
  (3108, 178, '', 'conversation/lf_safetyquestgiver', 's_178', 0, 0),
  (3108, 190, '', 'conversation/lf_safetyquestgiver', 's_190', 0, 0),
  (3108, 198, '', 'conversation/lf_safetyquestgiver', 's_198', 0, 0),
  (3108, 210, '', 'conversation/lf_safetyquestgiver', 's_210', 0, 0),
  (3108, 218, '', 'conversation/lf_safetyquestgiver', 's_218', 0, 0),
  (3108, 241, '', 'conversation/lf_safetyquestgiver', 's_241', 0, 0),
  (3108, 246, '', 'conversation/lf_safetyquestgiver', 's_246', 0, 0),
  (3108, 257, '', 'conversation/lf_safetyquestgiver', 's_257', 0, 0),
  (3108, 262, '', 'conversation/lf_safetyquestgiver', 's_262', 0, 0),
  (3108, 273, '', 'conversation/lf_safetyquestgiver', 's_273', 0, 0),
  (3108, 280, '', 'conversation/lf_safetyquestgiver', 's_280', 0, 0),
  (3108, 288, '', 'conversation/lf_safetyquestgiver', 's_288', 0, 0),
  (3108, 308, '', 'conversation/lf_safetyquestgiver', 's_308', 0, 0),
  (3108, 316, '', 'conversation/lf_safetyquestgiver', 's_316', 0, 0),
  (3108, 332, '', 'conversation/lf_safetyquestgiver', 's_332', 0, 0),
  (3108, 340, '', 'conversation/lf_safetyquestgiver', 's_340', 0, 0),
  (3108, 346, '', 'conversation/lf_safetyquestgiver', 's_346', 0, 0),
  (3108, 350, '', 'conversation/lf_safetyquestgiver', 's_350', 0, 0),
  (3108, 354, '', 'conversation/lf_safetyquestgiver', 's_354', 0, 0),
  (3108, 360, '', 'conversation/lf_safetyquestgiver', 's_360', 0, 0),
  (3108, 364, '', 'conversation/lf_safetyquestgiver', 's_364', 0, 0),
  (3108, 370, '', 'conversation/lf_safetyquestgiver', 's_370', 0, 0),
  (3108, 382, '', 'conversation/lf_safetyquestgiver', 's_382', 0, 0),
  (3108, 386, '', 'conversation/lf_safetyquestgiver', 's_386', 0, 0),
  (3108, 390, '', 'conversation/lf_safetyquestgiver', 's_390', 0, 0),
  (3108, 394, '', 'conversation/lf_safetyquestgiver', 's_394', 0, 0),
  (3109, 52, '', 'conversation/c_ddroid_droid', 's_52', 315054, 0),
  (3109, 56, '', 'conversation/c_ddroid_droid', 's_56', 315055, 0),
  (3109, 60, '', 'conversation/c_ddroid_droid', 's_60', 315056, 0),
  (3109, 64, '', 'conversation/c_ddroid_droid', 's_64', 315057, 0),
  (3109, 76, '', 'conversation/c_ddroid_droid', 's_76', 315058, 0),
  (3109, 80, '', 'conversation/c_ddroid_droid', 's_80', 315059, 0),
  (3109, 100, '', 'conversation/c_ddroid_droid', 's_100', 315060, 0),
  (3109, 106, '', 'conversation/c_ddroid_droid', 's_106', 315061, 0),
  (3109, 2106, '', 'conversation/c_ddroid_droid', 's_106', 315062, 0),
  (3109, 110, '', 'conversation/c_ddroid_droid', 's_110', 315063, 0),
  (3109, 114, '', 'conversation/c_ddroid_droid', 's_114', 315064, 0),
  (3109, 118, '', 'conversation/c_ddroid_droid', 's_118', 315065, 0),
  (3109, 130, '', 'conversation/c_ddroid_droid', 's_130', 315066, 0),
  (3109, 144, '', 'conversation/c_ddroid_droid', 's_144', 0, 0),
  (3109, 68, '', 'conversation/c_ddroid_droid', 's_68', 0, 0),
  (3109, 72, '', 'conversation/c_ddroid_droid', 's_72', 0, 0),
  (3109, 84, '', 'conversation/c_ddroid_droid', 's_84', 0, 0),
  (3109, 88, '', 'conversation/c_ddroid_droid', 's_88', 0, 0),
  (3109, 92, '', 'conversation/c_ddroid_droid', 's_92', 0, 0),
  (3109, 96, '', 'conversation/c_ddroid_droid', 's_96', 0, 0),
  (3109, 104, '', 'conversation/c_ddroid_droid', 's_104', 0, 0),
  (3109, 122, '', 'conversation/c_ddroid_droid', 's_122', 0, 0),
  (3109, 126, '', 'conversation/c_ddroid_droid', 's_126', 0, 0),
  (3109, 134, '', 'conversation/c_ddroid_droid', 's_134', 0, 0),
  (3109, 138, '', 'conversation/c_ddroid_droid', 's_138', 0, 0),
  (3109, 142, '', 'conversation/c_ddroid_droid', 's_142', 0, 0),
  (3110, 211, '', 'conversation/c_ddroid_selan', 's_211', 315067, 0),
  (3110, 219, '', 'conversation/c_ddroid_selan', 's_219', 315068, 0),
  (3110, 227, '', 'conversation/c_ddroid_selan', 's_227', 315069, 0),
  (3110, 239, '', 'conversation/c_ddroid_selan', 's_239', 0, 0),
  (3110, 235, '', 'conversation/c_ddroid_selan', 's_235', 0, 0),
  (3111, 279, '', 'conversation/c_ddroid_amarent', 's_279', 315070, 0),
  (3111, 2279, '', 'conversation/c_ddroid_amarent', 's_279', 315071, 0),
  (3111, 283, '', 'conversation/c_ddroid_amarent', 's_283', 315072, 0),
  (3111, 2283, '', 'conversation/c_ddroid_amarent', 's_283', 315073, 0),
  (3111, 287, '', 'conversation/c_ddroid_amarent', 's_287', 315074, 0),
  (3111, 295, '', 'conversation/c_ddroid_amarent', 's_295', 315075, 0),
  (3111, 303, '', 'conversation/c_ddroid_amarent', 's_303', 315076, 0),
  (3111, 315, '', 'conversation/c_ddroid_amarent', 's_315', 315077, 0),
  (3111, 24, '', 'conversation/c_ddroid_amarent', 's_24', 0, 0),
  (3111, 313, '', 'conversation/c_ddroid_amarent', 's_313', 0, 0),
  (3111, 291, '', 'conversation/c_ddroid_amarent', 's_291', 0, 0),
  (3111, 299, '', 'conversation/c_ddroid_amarent', 's_299', 0, 0),
  (3111, 307, '', 'conversation/c_ddroid_amarent', 's_307', 0, 0),
  (3111, 311, '', 'conversation/c_ddroid_amarent', 's_311', 0, 0),
  (3111, 317, '', 'conversation/c_ddroid_amarent', 's_317', 0, 0),
  (3112, 1170, '', 'conversation/c_ddroid_valance', 's_1170', 315078, 0),
  (3112, 1174, '', 'conversation/c_ddroid_valance', 's_1174', 315079, 0),
  (3112, 1178, '', 'conversation/c_ddroid_valance', 's_1178', 315080, 0),
  (3112, 1180, '', 'conversation/c_ddroid_valance', 's_1180', 315081, 0),
  (3112, 1184, '', 'conversation/c_ddroid_valance', 's_1184', 315082, 0),
  (3112, 1188, '', 'conversation/c_ddroid_valance', 's_1188', 315083, 0),
  (3112, 1192, '', 'conversation/c_ddroid_valance', 's_1192', 315084, 0),
  (3112, 1196, '', 'conversation/c_ddroid_valance', 's_1196', 315085, 0),
  (3112, 1252, '', 'conversation/c_ddroid_valance', 's_1252', 0, 0),
  (3112, 1214, '', 'conversation/c_ddroid_valance', 's_1214', 315086, 0),
  (3112, 2214, '', 'conversation/c_ddroid_valance', 's_1214', 315087, 0),
  (3112, 3214, '', 'conversation/c_ddroid_valance', 's_1214', 315088, 0),
  (3112, 1220, '', 'conversation/c_ddroid_valance', 's_1220', 315089, 0),
  (3112, 1254, '', 'conversation/c_ddroid_valance', 's_1254', 315090, 0),
  (3112, 1234, '', 'conversation/c_ddroid_valance', 's_1234', 315091, 0),
  (3112, 1238, '', 'conversation/c_ddroid_valance', 's_1238', 315092, 0),
  (3112, 1264, '', 'conversation/c_ddroid_valance', 's_1264', 315093, 0),
  (3112, 1269, '', 'conversation/c_ddroid_valance', 's_1269', 0, 0),
  (3112, 1200, '', 'conversation/c_ddroid_valance', 's_1200', 0, 0),
  (3112, 1204, '', 'conversation/c_ddroid_valance', 's_1204', 0, 0),
  (3112, 1208, '', 'conversation/c_ddroid_valance', 's_1208', 0, 0),
  (3112, 1212, '', 'conversation/c_ddroid_valance', 's_1212', 0, 0),
  (3112, 1218, '', 'conversation/c_ddroid_valance', 's_1218', 0, 0),
  (3112, 1224, '', 'conversation/c_ddroid_valance', 's_1224', 0, 0),
  (3112, 1228, '', 'conversation/c_ddroid_valance', 's_1228', 0, 0),
  (3112, 1232, '', 'conversation/c_ddroid_valance', 's_1232', 0, 0),
  (3112, 1242, '', 'conversation/c_ddroid_valance', 's_1242', 0, 0),
  (3112, 1246, '', 'conversation/c_ddroid_valance', 's_1246', 0, 0),
  (3112, 1250, '', 'conversation/c_ddroid_valance', 's_1250', 0, 0),
  (3112, 1258, '', 'conversation/c_ddroid_valance', 's_1258', 0, 0),
  (3112, 1262, '', 'conversation/c_ddroid_valance', 's_1262', 0, 0),
  (3112, 1268, '', 'conversation/c_ddroid_valance', 's_1268', 0, 0),
  (3113, 1332, '', 'conversation/c_sink_imp', 's_1332', 0, 0),
  (3113, 1334, '', 'conversation/c_sink_imp', 's_1334', 0, 0),
  (3113, 1336, '', 'conversation/c_sink_imp', 's_1336', 315094, 0),
  (3113, 1340, '', 'conversation/c_sink_imp', 's_1340', 315095, 0),
  (3113, 1350, '', 'conversation/c_sink_imp', 's_1350', 315096, 0),
  (3113, 1354, '', 'conversation/c_sink_imp', 's_1354', 315097, 0),
  (3113, 1358, '', 'conversation/c_sink_imp', 's_1358', 315098, 0),
  (3113, 1362, '', 'conversation/c_sink_imp', 's_1362', 315099, 0),
  (3113, 1380, '', 'conversation/c_sink_imp', 's_1380', 315100, 0),
  (3113, 1386, '', 'conversation/c_sink_imp', 's_1386', 315101, 0),
  (3113, 2386, '', 'conversation/c_sink_imp', 's_1386', 315102, 0),
  (3113, 3386, '', 'conversation/c_sink_imp', 's_1386', 315103, 0),
  (3113, 1398, '', 'conversation/c_sink_imp', 's_1398', 315104, 0),
  (3113, 3398, '', 'conversation/c_sink_imp', 's_1398', 315105, 0),
  (3113, 1408, '', 'conversation/c_sink_imp', 's_1408', 315106, 0),
  (3113, 2408, '', 'conversation/c_sink_imp', 's_1408', 315107, 0),
  (3113, 1420, '', 'conversation/c_sink_imp', 's_1420', 315108, 0),
  (3113, 1430, '', 'conversation/c_sink_imp', 's_1430', 315109, 0),
  (3113, 1344, '', 'conversation/c_sink_imp', 's_1344', 0, 0),
  (3113, 1348, '', 'conversation/c_sink_imp', 's_1348', 0, 0),
  (3113, 1366, '', 'conversation/c_sink_imp', 's_1366', 0, 0),
  (3113, 1370, '', 'conversation/c_sink_imp', 's_1370', 0, 0),
  (3113, 1374, '', 'conversation/c_sink_imp', 's_1374', 0, 0),
  (3113, 1378, '', 'conversation/c_sink_imp', 's_1378', 0, 0),
  (3113, 1384, '', 'conversation/c_sink_imp', 's_1384', 0, 0),
  (3113, 1390, '', 'conversation/c_sink_imp', 's_1390', 0, 0),
  (3113, 1394, '', 'conversation/c_sink_imp', 's_1394', 0, 0),
  (3113, 1402, '', 'conversation/c_sink_imp', 's_1402', 0, 0),
  (3113, 1406, '', 'conversation/c_sink_imp', 's_1406', 0, 0),
  (3113, 1412, '', 'conversation/c_sink_imp', 's_1412', 0, 0),
  (3113, 1416, '', 'conversation/c_sink_imp', 's_1416', 0, 0),
  (3113, 1424, '', 'conversation/c_sink_imp', 's_1424', 0, 0),
  (3113, 1428, '', 'conversation/c_sink_imp', 's_1428', 0, 0),
  (3113, 1434, '', 'conversation/c_sink_imp', 's_1434', 0, 0),
  (3114, 1112, '', 'conversation/c_sink_reb', 's_1112', 0, 0),
  (3114, 1114, '', 'conversation/c_sink_reb', 's_1114', 0, 0),
  (3114, 1116, '', 'conversation/c_sink_reb', 's_1116', 315110, 0),
  (3114, 1120, '', 'conversation/c_sink_reb', 's_1120', 315111, 0),
  (3114, 1130, '', 'conversation/c_sink_reb', 's_1130', 315112, 0),
  (3114, 1134, '', 'conversation/c_sink_reb', 's_1134', 315113, 0),
  (3114, 1138, '', 'conversation/c_sink_reb', 's_1138', 315114, 0),
  (3114, 1142, '', 'conversation/c_sink_reb', 's_1142', 315115, 0),
  (3114, 1146, '', 'conversation/c_sink_reb', 's_1146', 315116, 0),
  (3114, 1150, '', 'conversation/c_sink_reb', 's_1150', 315117, 0),
  (3114, 1164, '', 'conversation/c_sink_reb', 's_1164', 315118, 0),
  (3114, 1170, '', 'conversation/c_sink_reb', 's_1170', 315119, 0),
  (3114, 2170, '', 'conversation/c_sink_reb', 's_1170', 315120, 0),
  (3114, 3170, '', 'conversation/c_sink_reb', 's_1170', 315121, 0),
  (3114, 1182, '', 'conversation/c_sink_reb', 's_1182', 315122, 0),
  (3114, 3182, '', 'conversation/c_sink_reb', 's_1182', 315123, 0),
  (3114, 1192, '', 'conversation/c_sink_reb', 's_1192', 315124, 0),
  (3114, 2192, '', 'conversation/c_sink_reb', 's_1192', 315125, 0),
  (3114, 1204, '', 'conversation/c_sink_reb', 's_1204', 315126, 0),
  (3114, 1214, '', 'conversation/c_sink_reb', 's_1214', 315127, 0),
  (3114, 1124, '', 'conversation/c_sink_reb', 's_1124', 0, 0),
  (3114, 1128, '', 'conversation/c_sink_reb', 's_1128', 0, 0),
  (3114, 1154, '', 'conversation/c_sink_reb', 's_1154', 0, 0),
  (3114, 1158, '', 'conversation/c_sink_reb', 's_1158', 0, 0),
  (3114, 1168, '', 'conversation/c_sink_reb', 's_1168', 0, 0),
  (3114, 1174, '', 'conversation/c_sink_reb', 's_1174', 0, 0),
  (3114, 1178, '', 'conversation/c_sink_reb', 's_1178', 0, 0),
  (3114, 1186, '', 'conversation/c_sink_reb', 's_1186', 0, 0),
  (3114, 1190, '', 'conversation/c_sink_reb', 's_1190', 0, 0),
  (3114, 1196, '', 'conversation/c_sink_reb', 's_1196', 0, 0),
  (3114, 1200, '', 'conversation/c_sink_reb', 's_1200', 0, 0),
  (3114, 1208, '', 'conversation/c_sink_reb', 's_1208', 0, 0),
  (3114, 1212, '', 'conversation/c_sink_reb', 's_1212', 0, 0),
  (3114, 1218, '', 'conversation/c_sink_reb', 's_1218', 0, 0),
  (3115, 374, '', 'conversation/c_story1_1_neu_quest', 's_374', 0, 0),
  (3115, 376, '', 'conversation/c_story1_1_neu_quest', 's_376', 0, 0),
  (3115, 378, '', 'conversation/c_story1_1_neu_quest', 's_378', 0, 0),
  (3115, 380, '', 'conversation/c_story1_1_neu_quest', 's_380', 0, 0),
  (3115, 382, '', 'conversation/c_story1_1_neu_quest', 's_382', 315128, 0),
  (3115, 386, '', 'conversation/c_story1_1_neu_quest', 's_386', 315129, 0),
  (3115, 404, '', 'conversation/c_story1_1_neu_quest', 's_404', 315130, 0),
  (3115, 2404, '', 'conversation/c_story1_1_neu_quest', 's_404', 315131, 0),
  (3115, 412, '', 'conversation/c_story1_1_neu_quest', 's_412', 315132, 0),
  (3115, 416, '', 'conversation/c_story1_1_neu_quest', 's_416', 315133, 0),
  (3115, 420, '', 'conversation/c_story1_1_neu_quest', 's_420', 315134, 0),
  (3115, 438, '', 'conversation/c_story1_1_neu_quest', 's_438', 0, 0),
  (3115, 440, '', 'conversation/c_story1_1_neu_quest', 's_440', 315135, 0),
  (3115, 444, '', 'conversation/c_story1_1_neu_quest', 's_444', 315136, 0),
  (3115, 462, '', 'conversation/c_story1_1_neu_quest', 's_462', 315137, 0),
  (3115, 464, '', 'conversation/c_story1_1_neu_quest', 's_464', 315138, 0),
  (3115, 466, '', 'conversation/c_story1_1_neu_quest', 's_466', 0, 0),
  (3115, 390, '', 'conversation/c_story1_1_neu_quest', 's_390', 0, 0),
  (3115, 394, '', 'conversation/c_story1_1_neu_quest', 's_394', 0, 0),
  (3115, 398, '', 'conversation/c_story1_1_neu_quest', 's_398', 0, 0),
  (3115, 402, '', 'conversation/c_story1_1_neu_quest', 's_402', 0, 0),
  (3115, 408, '', 'conversation/c_story1_1_neu_quest', 's_408', 0, 0),
  (3115, 424, '', 'conversation/c_story1_1_neu_quest', 's_424', 0, 0),
  (3115, 428, '', 'conversation/c_story1_1_neu_quest', 's_428', 0, 0),
  (3115, 432, '', 'conversation/c_story1_1_neu_quest', 's_432', 0, 0),
  (3115, 436, '', 'conversation/c_story1_1_neu_quest', 's_436', 0, 0),
  (3115, 448, '', 'conversation/c_story1_1_neu_quest', 's_448', 0, 0),
  (3115, 452, '', 'conversation/c_story1_1_neu_quest', 's_452', 0, 0),
  (3115, 456, '', 'conversation/c_story1_1_neu_quest', 's_456', 0, 0),
  (3115, 460, '', 'conversation/c_story1_1_neu_quest', 's_460', 0, 0),
  (3116, 153, '', 'conversation/c_story1_1_reb_quest', 's_153', 0, 0),
  (3116, 155, '', 'conversation/c_story1_1_reb_quest', 's_155', 0, 0),
  (3116, 157, '', 'conversation/c_story1_1_reb_quest', 's_157', 0, 0),
  (3116, 159, '', 'conversation/c_story1_1_reb_quest', 's_159', 0, 0),
  (3116, 161, '', 'conversation/c_story1_1_reb_quest', 's_161', 315139, 0),
  (3116, 165, '', 'conversation/c_story1_1_reb_quest', 's_165', 315140, 0),
  (3116, 193, '', 'conversation/c_story1_1_reb_quest', 's_193', 315141, 0),
  (3116, 2193, '', 'conversation/c_story1_1_reb_quest', 's_193', 315142, 0),
  (3116, 201, '', 'conversation/c_story1_1_reb_quest', 's_201', 315143, 0),
  (3116, 205, '', 'conversation/c_story1_1_reb_quest', 's_205', 315144, 0),
  (3116, 209, '', 'conversation/c_story1_1_reb_quest', 's_209', 315145, 0),
  (3116, 245, '', 'conversation/c_story1_1_reb_quest', 's_245', 0, 0),
  (3116, 249, '', 'conversation/c_story1_1_reb_quest', 's_249', 315146, 0),
  (3116, 257, '', 'conversation/c_story1_1_reb_quest', 's_257', 315147, 0),
  (3116, 293, '', 'conversation/c_story1_1_reb_quest', 's_293', 315148, 0),
  (3116, 297, '', 'conversation/c_story1_1_reb_quest', 's_297', 315149, 0),
  (3116, 301, '', 'conversation/c_story1_1_reb_quest', 's_301', 0, 0),
  (3116, 169, '', 'conversation/c_story1_1_reb_quest', 's_169', 0, 0),
  (3116, 183, '', 'conversation/c_story1_1_reb_quest', 's_183', 0, 0),
  (3116, 187, '', 'conversation/c_story1_1_reb_quest', 's_187', 0, 0),
  (3116, 191, '', 'conversation/c_story1_1_reb_quest', 's_191', 0, 0),
  (3116, 197, '', 'conversation/c_story1_1_reb_quest', 's_197', 0, 0),
  (3116, 213, '', 'conversation/c_story1_1_reb_quest', 's_213', 0, 0),
  (3116, 218, '', 'conversation/c_story1_1_reb_quest', 's_218', 0, 0),
  (3116, 225, '', 'conversation/c_story1_1_reb_quest', 's_225', 0, 0),
  (3116, 233, '', 'conversation/c_story1_1_reb_quest', 's_233', 0, 0),
  (3116, 241, '', 'conversation/c_story1_1_reb_quest', 's_241', 0, 0),
  (3116, 265, '', 'conversation/c_story1_1_reb_quest', 's_265', 0, 0),
  (3116, 273, '', 'conversation/c_story1_1_reb_quest', 's_273', 0, 0),
  (3116, 281, '', 'conversation/c_story1_1_reb_quest', 's_281', 0, 0),
  (3116, 289, '', 'conversation/c_story1_1_reb_quest', 's_289', 0, 0),
  (3117, 219, '', 'conversation/c_story1_1_imp_quest', 's_219', 0, 0),
  (3117, 222, '', 'conversation/c_story1_1_imp_quest', 's_222', 0, 0),
  (3117, 224, '', 'conversation/c_story1_1_imp_quest', 's_224', 0, 0),
  (3117, 226, '', 'conversation/c_story1_1_imp_quest', 's_226', 0, 0),
  (3117, 228, '', 'conversation/c_story1_1_imp_quest', 's_228', 315150, 0),
  (3117, 232, '', 'conversation/c_story1_1_imp_quest', 's_232', 315151, 0),
  (3117, 250, '', 'conversation/c_story1_1_imp_quest', 's_250', 315152, 0),
  (3117, 2250, '', 'conversation/c_story1_1_imp_quest', 's_250', 315153, 0),
  (3117, 258, '', 'conversation/c_story1_1_imp_quest', 's_258', 315154, 0),
  (3117, 262, '', 'conversation/c_story1_1_imp_quest', 's_262', 315155, 0),
  (3117, 266, '', 'conversation/c_story1_1_imp_quest', 's_266', 315156, 0),
  (3117, 284, '', 'conversation/c_story1_1_imp_quest', 's_284', 0, 0),
  (3117, 286, '', 'conversation/c_story1_1_imp_quest', 's_286', 315157, 0),
  (3117, 290, '', 'conversation/c_story1_1_imp_quest', 's_290', 315158, 0),
  (3117, 308, '', 'conversation/c_story1_1_imp_quest', 's_308', 315159, 0),
  (3117, 310, '', 'conversation/c_story1_1_imp_quest', 's_310', 315160, 0),
  (3117, 312, '', 'conversation/c_story1_1_imp_quest', 's_312', 0, 0),
  (3117, 236, '', 'conversation/c_story1_1_imp_quest', 's_236', 0, 0),
  (3117, 240, '', 'conversation/c_story1_1_imp_quest', 's_240', 0, 0),
  (3117, 244, '', 'conversation/c_story1_1_imp_quest', 's_244', 0, 0),
  (3117, 248, '', 'conversation/c_story1_1_imp_quest', 's_248', 0, 0),
  (3117, 254, '', 'conversation/c_story1_1_imp_quest', 's_254', 0, 0),
  (3117, 270, '', 'conversation/c_story1_1_imp_quest', 's_270', 0, 0),
  (3117, 274, '', 'conversation/c_story1_1_imp_quest', 's_274', 0, 0),
  (3117, 278, '', 'conversation/c_story1_1_imp_quest', 's_278', 0, 0),
  (3117, 282, '', 'conversation/c_story1_1_imp_quest', 's_282', 0, 0),
  (3117, 294, '', 'conversation/c_story1_1_imp_quest', 's_294', 0, 0),
  (3117, 298, '', 'conversation/c_story1_1_imp_quest', 's_298', 0, 0),
  (3117, 302, '', 'conversation/c_story1_1_imp_quest', 's_302', 0, 0),
  (3117, 306, '', 'conversation/c_story1_1_imp_quest', 's_306', 0, 0),
  (3118, 718, '', 'conversation/c_story1_1_doc', 's_718', 315161, 0),
  (3118, 722, '', 'conversation/c_story1_1_doc', 's_722', 315162, 0),
  (3118, 726, '', 'conversation/c_story1_1_doc', 's_726', 315163, 0),
  (3118, 734, '', 'conversation/c_story1_1_doc', 's_734', 315164, 0),
  (3118, 740, '', 'conversation/c_story1_1_doc', 's_740', 0, 0),
  (3118, 742, '', 'conversation/c_story1_1_doc', 's_742', 0, 0),
  (3118, 730, '', 'conversation/c_story1_1_doc', 's_730', 0, 0),
  (3118, 738, '', 'conversation/c_story1_1_doc', 's_738', 0, 0),
  (3119, 25, '', 'conversation/c_story1_2_mole', 's_25', 315165, 0),
  (3119, 2025, '', 'conversation/c_story1_2_mole', 's_25', 315166, 0),
  (3119, 29, '', 'conversation/c_story1_2_mole', 's_29', 0, 0),
  (3119, 33, '', 'conversation/c_story1_2_mole', 's_33', 0, 0),
  (3119, 43, '', 'conversation/c_story1_2_mole', 's_43', 0, 0),
  (3120, 4, '', 'conversation/c_story1_2_chemist', 's_4', 315167, 0),
  (3120, 42, '', 'conversation/c_story1_2_chemist', 's_42', 315168, 0),
  (3120, 39, '', 'conversation/c_story1_2_chemist', 's_39', 315169, 0),
  (3120, 100, '', 'conversation/c_story1_2_chemist', 's_100', 315170, 0),
  (3120, 102, '', 'conversation/c_story1_2_chemist', 's_102', 315171, 0),
  (3120, 106, '', 'conversation/c_story1_2_chemist', 's_106', 315172, 0),
  (3120, 116, '', 'conversation/c_story1_2_chemist', 's_116', 0, 0),
  (3120, 118, '', 'conversation/c_story1_2_chemist', 's_118', 0, 0),
  (3120, 120, '', 'conversation/c_story1_2_chemist', 's_120', 0, 0);

-- those who stand there already have something to say now
UPDATE persistent_npcs SET family = 13 WHERE id IN (47513075773, 47513079875, 47513080795, 47513081889, 47513082057, 47513084845, 47513085079, 47513085203);

DELETE v FROM persistent_npc_attributes v INNER JOIN attributes a ON (a.id = v.attribute_id AND a.name = 'no_chat') WHERE v.npc_id IN (47513075773, 47513079875, 47513080795, 47513081889, 47513082057, 47513084845, 47513085079, 47513085203);

INSERT IGNORE INTO persistent_npc_attributes (npc_id, attribute_id, value, `order`)
  SELECT v.id, a.id, v.value, 0 FROM (
    SELECT 47513075773 AS id, 'base_conversation' AS name, '3108' AS value
    UNION ALL SELECT 47513075773, 'quest_sign', '1'
    UNION ALL SELECT 47513079875, 'base_conversation', '3113'
    UNION ALL SELECT 47513079875, 'quest_sign', '1'
    UNION ALL SELECT 47513080795, 'base_conversation', '3115'
    UNION ALL SELECT 47513080795, 'quest_sign', '1'
    UNION ALL SELECT 47513081889, 'base_conversation', '3109'
    UNION ALL SELECT 47513081889, 'quest_sign', '1'
    UNION ALL SELECT 47513082057, 'base_conversation', '3110'
    UNION ALL SELECT 47513084845, 'base_conversation', '3111'
    UNION ALL SELECT 47513085079, 'base_conversation', '3114'
    UNION ALL SELECT 47513085079, 'quest_sign', '1'
    UNION ALL SELECT 47513085203, 'base_conversation', '3101'
    UNION ALL SELECT 47513085203, 'quest_sign', '1'
  ) v INNER JOIN attributes a ON (a.name = v.name);

-- the Binayre's ships, as others of their type
CREATE TEMPORARY TABLE as_others SELECT * FROM ship_kits WHERE kit = 'l_hidden_daggers_killer_tier2';
UPDATE as_others SET kit = 'binayre_black_jack_tier2';
UPDATE as_others SET name_key = 'binyare_black_jack';
INSERT IGNORE INTO ship_kits SELECT * FROM as_others;
DROP TEMPORARY TABLE as_others;
CREATE TEMPORARY TABLE as_others SELECT * FROM ship_kit_parts WHERE kit = 'l_hidden_daggers_killer_tier2';
UPDATE as_others SET kit = 'binayre_black_jack_tier2';
INSERT IGNORE INTO ship_kit_parts SELECT * FROM as_others;
DROP TEMPORARY TABLE as_others;
CREATE TEMPORARY TABLE as_others SELECT * FROM space_npcs WHERE kit = 'l_hidden_daggers_killer_tier2';
UPDATE as_others SET kit = 'binayre_black_jack_tier2';
INSERT IGNORE INTO space_npcs SELECT * FROM as_others;
DROP TEMPORARY TABLE as_others;
CREATE TEMPORARY TABLE as_others SELECT * FROM ship_kits WHERE kit = 'bestine_pirate_tier1';
UPDATE as_others SET kit = 'binayre_raider_tier1';
UPDATE as_others SET name_key = 'binyare_raider_rookie';
INSERT IGNORE INTO ship_kits SELECT * FROM as_others;
DROP TEMPORARY TABLE as_others;
CREATE TEMPORARY TABLE as_others SELECT * FROM ship_kit_parts WHERE kit = 'bestine_pirate_tier1';
UPDATE as_others SET kit = 'binayre_raider_tier1';
INSERT IGNORE INTO ship_kit_parts SELECT * FROM as_others;
DROP TEMPORARY TABLE as_others;
CREATE TEMPORARY TABLE as_others SELECT * FROM space_npcs WHERE kit = 'bestine_pirate_tier1';
UPDATE as_others SET kit = 'binayre_raider_tier1';
INSERT IGNORE INTO space_npcs SELECT * FROM as_others;
DROP TEMPORARY TABLE as_others;

-- the quests and what they pay
INSERT IGNORE INTO quest_definitions (quest_id, name, repeatable, wait_seconds, journal_list) VALUES
  (13001, 'lf_safety1', 0, 0, 'quest/lf_safety1'),
  (13002, 'lf_safety2', 0, 0, 'quest/lf_safety2'),
  (13003, 'lf_safety3', 0, 0, 'quest/lf_safety3'),
  (13004, 'lf_safety4', 0, 0, 'quest/lf_safety4'),
  (13005, 'lf_safety5', 0, 0, 'quest/lf_safety5'),
  (13006, 'lf_deadmite', 0, 0, 'quest/lf_deadmite'),
  (13007, 'lf_deadmite_queen', 0, 0, NULL),
  (13008, 'lf_deadmite_soldier', 0, 0, NULL),
  (13009, 'lf_deadmite_giant', 0, 0, NULL),
  (13010, 'lf_deadmite_worker', 0, 0, NULL),
  (13011, 'lf_deadmite_hatchling', 0, 0, NULL),
  (13012, 'c_darndroid1', 0, 0, 'quest/c_darndroid1'),
  (13013, 'c_darndroid2', 0, 0, 'quest/c_darndroid2'),
  (13014, 'c_darndroid2_minion', 0, 0, NULL),
  (13015, 'c_darndroid2_smugglers', 0, 0, NULL),
  (13016, 'c_darndroid2_initiates', 0, 0, NULL),
  (13017, 'c_impdefector', 1, 0, 'quest/c_impdefector'),
  (13018, 'c_rebdefector', 1, 0, 'quest/c_rebdefector'),
  (13019, 'c_sink_imp', 1, 3600, 'quest/c_sink_imp'),
  (13020, 'c_sink_reb', 1, 3600, 'quest/c_sink_reb'),
  (13021, 'c_story1_1_neu', 0, 0, 'quest/c_story1_1_neu'),
  (13022, 'c_story1_1_imp', 0, 0, 'quest/c_story1_1_imp'),
  (13023, 'c_story1_1_reb', 0, 0, 'quest/c_story1_1_reb'),
  (13024, 'c_story1_2_neu', 0, 0, 'quest/c_story1_2_neu'),
  (13025, 'c_story1_2_imp', 0, 0, 'quest/c_story1_2_imp'),
  (13026, 'c_story1_2_reb', 0, 0, 'quest/c_story1_2_reb');

INSERT IGNORE INTO quest_rewards (quest_id, step, place, kind, what, item_family, item_type, amount, one_of, chosen) VALUES
  (13001, 1, 0, 'bank', '', 0, 0, 250, 0, 0),
  (13002, 1, 0, 'bank', '', 0, 0, 250, 0, 0),
  (13003, 1, 0, 'bank', '', 0, 0, 500, 0, 0),
  (13004, 1, 0, 'bank', '', 0, 0, 500, 0, 0),
  (13005, 1, 0, 'bank', '', 0, 0, 2000, 0, 0),
  (13005, 2, 0, 'item', '', 25, 1972, 1, 0, 0),
  (13006, 3, 0, 'item', '', 9, (SELECT MIN(id) FROM item_types WHERE object_string = 'object/tangible/loot/loot_schematic/shared_diagnostic_screen_schematic.iff'), 1, 1, 1),
  (13006, 3, 1, 'item', '', 22, 1770, 3, 1, 1),
  (13007, 1, 0, 'bank', '', 0, 0, 2000, 0, 0),
  (13008, 1, 0, 'bank', '', 0, 0, 2000, 0, 0),
  (13009, 1, 0, 'bank', '', 0, 0, 1500, 0, 0),
  (13010, 1, 0, 'bank', '', 0, 0, 1200, 0, 0),
  (13011, 1, 0, 'bank', '', 0, 0, 1000, 0, 0),
  (13012, 5, 0, 'experience', 'combat_general', 0, 0, 1000, 0, 0),
  (13012, 5, 1, 'faction', 'townsperson', 0, 0, 50, 0, 0),
  (13012, 5, 2, 'bank', '', 0, 0, 3000, 0, 0),
  (13012, 5, 3, 'item', '', 9, (SELECT MIN(id) FROM item_types WHERE object_string = 'object/tangible/loot/collectible/collectible_parts/shared_blue_rug_adhesive.iff'), 1, 0, 0),
  (13013, 5, 0, 'experience', 'combat_general', 0, 0, 1000, 0, 0),
  (13013, 5, 1, 'faction', 'townsperson', 0, 0, 50, 0, 0),
  (13013, 5, 2, 'bank', '', 0, 0, 1000, 0, 0),
  (13013, 5, 3, 'item', '', 9, (SELECT MIN(id) FROM item_types WHERE object_string = 'object/tangible/loot/loot_schematic/shared_droid_head_schematic.iff'), 1, 0, 0),
  (13014, 1, 0, 'bank', '', 0, 0, 2000, 0, 0),
  (13015, 1, 0, 'bank', '', 0, 0, 1500, 0, 0),
  (13016, 1, 0, 'bank', '', 0, 0, 1000, 0, 0),
  (13017, 3, 0, 'bank', '', 0, 0, 5000, 0, 0),
  (13017, 3, 1, 'faction', 'rebel', 0, 0, 100, 0, 0),
  (13017, 3, 2, 'faction', 'imperial', 0, 0, -100, 0, 0),
  (13018, 3, 0, 'bank', '', 0, 0, 5000, 0, 0),
  (13018, 3, 1, 'faction', 'imperial', 0, 0, 100, 0, 0),
  (13018, 3, 2, 'faction', 'rebel', 0, 0, -100, 0, 0),
  (13019, 2, 0, 'bank', '', 0, 0, 1000, 0, 0),
  (13019, 2, 1, 'faction', 'imperial', 0, 0, 25, 0, 0),
  (13019, 4, 0, 'bank', '', 0, 0, 5000, 0, 0),
  (13019, 4, 1, 'faction', 'imperial', 0, 0, 100, 0, 0),
  (13020, 2, 0, 'bank', '', 0, 0, 1000, 0, 0),
  (13020, 2, 1, 'faction', 'rebel', 0, 0, 25, 0, 0),
  (13020, 4, 0, 'bank', '', 0, 0, 5000, 0, 0),
  (13020, 4, 1, 'faction', 'rebel', 0, 0, 100, 0, 0),
  (13024, 4, 0, 'bank', '', 0, 0, 5000, 0, 0),
  (13024, 4, 1, 'item', '', 9, (SELECT MIN(id) FROM item_types WHERE object_string = 'object/tangible/loot/loot_schematic/shared_shisa_schematic.iff'), 1, 0, 0),
  (13025, 4, 0, 'faction', 'imperial', 0, 0, 100, 0, 0),
  (13025, 4, 1, 'bank', '', 0, 0, 5000, 0, 0),
  (13025, 4, 2, 'item', '', 9, (SELECT MIN(id) FROM item_types WHERE object_string = 'object/tangible/loot/loot_schematic/shared_shisa_schematic.iff'), 1, 0, 0),
  (13026, 4, 0, 'faction', 'rebel', 0, 0, 100, 0, 0),
  (13026, 4, 1, 'bank', '', 0, 0, 5000, 0, 0),
  (13026, 4, 2, 'item', '', 9, (SELECT MIN(id) FROM item_types WHERE object_string = 'object/tangible/loot/loot_schematic/shared_shisa_schematic.iff'), 1, 0, 0);

-- in space
INSERT IGNORE INTO quest_definitions (quest_id, name, repeatable, wait_seconds, journal_list) VALUES
  (13027, 'spacequest/assassinate/c_darndroidspace', 1, 0, 'spacequest/assassinate/c_darndroidspace'),
  (13028, 'spacequest/assassinate/c_sink_imp_space', 1, 0, 'spacequest/assassinate/c_sink_imp_space'),
  (13029, 'spacequest/assassinate/c_sink_reb_space', 1, 0, 'spacequest/assassinate/c_sink_reb_space');

INSERT IGNORE INTO space_missions (mission, kind, zone, next, again, goal, attackers, pause_seconds, prey, words, cargo, seconds, to_zone, pay, waves) VALUES
  ('spacequest/assassinate/c_darndroidspace', 'assassinate', 'space_corellia', '', '', 1, 2, 30, '', 'quest_update failed_escape* arrival_phase_1* arrival_phase_2* assassinate_success* escort_remaining escort_wiped_out', '', 0, '', 0, 0),
  ('spacequest/assassinate/c_sink_imp_space', 'assassinate', 'space_corellia', '', '', 1, 2, 30, '', 'quest_update failed_escape* arrival_phase_1* arrival_phase_2* assassinate_success* escort_remaining escort_wiped_out', '', 0, '', 0, 0),
  ('spacequest/assassinate/c_sink_reb_space', 'assassinate', 'space_corellia', '', '', 1, 2, 30, '', 'quest_update failed_escape* arrival_phase_1* arrival_phase_2* assassinate_success* escort_remaining escort_wiped_out', '', 0, '', 0, 0);

INSERT IGNORE INTO space_mission_points (mission, number, x, y, z) VALUES
  ('spacequest/assassinate/c_darndroidspace', 1, 2960, -2360, -3120),
  ('spacequest/assassinate/c_darndroidspace', 2, 2500, -1970, -670),
  ('spacequest/assassinate/c_darndroidspace', 3, 4100, -2020, 1380),
  ('spacequest/assassinate/c_darndroidspace', 4, 5900, -3830, 2170),
  ('spacequest/assassinate/c_darndroidspace', 5, 5200, -2580, 3960),
  ('spacequest/assassinate/c_sink_imp_space', 1, 3260, -2360, -3520),
  ('spacequest/assassinate/c_sink_imp_space', 2, 2800, -1970, -1070),
  ('spacequest/assassinate/c_sink_imp_space', 3, 4400, -2020, 980),
  ('spacequest/assassinate/c_sink_imp_space', 4, 6200, -3830, 1770),
  ('spacequest/assassinate/c_sink_imp_space', 5, 5500, -2580, 3560),
  ('spacequest/assassinate/c_sink_reb_space', 1, 3560, -2360, -3920),
  ('spacequest/assassinate/c_sink_reb_space', 2, 3100, -1970, -1470),
  ('spacequest/assassinate/c_sink_reb_space', 3, 4700, -2020, 580),
  ('spacequest/assassinate/c_sink_reb_space', 4, 6500, -3830, 1370),
  ('spacequest/assassinate/c_sink_reb_space', 5, 5800, -2580, 3160);

INSERT IGNORE INTO space_mission_ships (mission, wave, role, kit, ships) VALUES
  ('spacequest/assassinate/c_darndroidspace', 1, 'target', 'l_blacksun_transport_tier3', 1),
  ('spacequest/assassinate/c_darndroidspace', 1, 'guard', 'blacksun_fighter_s01_tier1', 3),
  ('spacequest/assassinate/c_darndroidspace', 1, 'guard', 'blacksun_bomber_s01_tier1', 2),
  ('spacequest/assassinate/c_sink_imp_space', 1, 'target', 'binayre_black_jack_tier2', 1),
  ('spacequest/assassinate/c_sink_imp_space', 1, 'guard', 'binayre_raider_tier1', 4),
  ('spacequest/assassinate/c_sink_reb_space', 1, 'target', 'l_hidden_daggers_killer_tier2', 1),
  ('spacequest/assassinate/c_sink_reb_space', 1, 'guard', 'hidden_daggers_enforcer_tier1', 3);

-- who stands where: reconstructed
-- the old keys of these tables point to tables that nothing fills any more (docs/SPAWNS.md)
SET @park_checks = @@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS = 0;

INSERT IGNORE INTO creature_groups (id, creature_group_id, creature_id) VALUES
  (32001, 32001, 19511),
  (32002, 32002, 19513),
  (32003, 32003, 19511);

INSERT IGNORE INTO lair_templates (id, lair_object_string, stf_name, stf_file, stf_detail_name, stf_detail_file) VALUES
  (32001, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (32002, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (32003, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (32004, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (32005, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', '');

INSERT IGNORE INTO lairs (id, creature_spawn_region, family, faction, lair_template, creature_group, count, spawn_x, spawn_y, spawn_z, spawn_dir_Y, spawn_dir_W) VALUES
  (32001, 801, 9, 1, 32001, 32001, 1, 1145.0, 0.0, -3920.0, 1, 0),
  (32002, 801, 9, 1, 32002, 32001, 1, 1620.0, 0.0, -4240.0, 1, 0),
  (32003, 801, 9, 1, 32003, 32001, 1, 1632.0, 0.0, -4234.0, 1, 0),
  (32004, 801, 9, 1, 32004, 32002, 1, 2090.0, 0.0, -3650.0, 1, 0),
  (32005, 801, 9, 1, 32005, 32003, 1, 2102.0, 0.0, -3644.0, 1, 0);

INSERT IGNORE INTO lair_attributes (id, lair_id, attribute_id, value, `order`)
  SELECT v.line, v.lair, a.id, v.value, 0 FROM (
    SELECT 231001 AS line, 32001 AS lair, 'lair_creatures_max_spawn_distance' AS name, '5' AS value
    UNION ALL SELECT 231002, 32001, 'lair_fix_position', '1'
    UNION ALL SELECT 231003, 32001, 'lair_invisible', '1'
    UNION ALL SELECT 231004, 32001, 'lair_wave_size', '4'
    UNION ALL SELECT 231005, 32001, 'lair_passive_waves', '3'
    UNION ALL SELECT 231006, 32001, 'lair_respawn_delay', '180000'
    UNION ALL SELECT 231007, 32001, 'lair_creatures_respawn_delay', '60000'
    UNION ALL SELECT 231008, 32001, 'creature_xp', '0'
    UNION ALL SELECT 231009, 32001, 'creature_health', '1000'
    UNION ALL SELECT 231010, 32001, 'creature_strength', '1000'
    UNION ALL SELECT 231011, 32001, 'creature_constitution', '1000'
    UNION ALL SELECT 231012, 32002, 'lair_creatures_max_spawn_distance', '5'
    UNION ALL SELECT 231013, 32002, 'lair_fix_position', '1'
    UNION ALL SELECT 231014, 32002, 'lair_invisible', '1'
    UNION ALL SELECT 231015, 32002, 'lair_wave_size', '4'
    UNION ALL SELECT 231016, 32002, 'lair_passive_waves', '3'
    UNION ALL SELECT 231017, 32002, 'lair_respawn_delay', '180000'
    UNION ALL SELECT 231018, 32002, 'lair_creatures_respawn_delay', '60000'
    UNION ALL SELECT 231019, 32002, 'creature_xp', '0'
    UNION ALL SELECT 231020, 32002, 'creature_health', '1000'
    UNION ALL SELECT 231021, 32002, 'creature_strength', '1000'
    UNION ALL SELECT 231022, 32002, 'creature_constitution', '1000'
    UNION ALL SELECT 231023, 32003, 'lair_creatures_max_spawn_distance', '5'
    UNION ALL SELECT 231024, 32003, 'lair_fix_position', '1'
    UNION ALL SELECT 231025, 32003, 'lair_invisible', '1'
    UNION ALL SELECT 231026, 32003, 'lair_wave_size', '4'
    UNION ALL SELECT 231027, 32003, 'lair_passive_waves', '3'
    UNION ALL SELECT 231028, 32003, 'lair_respawn_delay', '180000'
    UNION ALL SELECT 231029, 32003, 'lair_creatures_respawn_delay', '60000'
    UNION ALL SELECT 231030, 32003, 'creature_xp', '0'
    UNION ALL SELECT 231031, 32003, 'creature_health', '1000'
    UNION ALL SELECT 231032, 32003, 'creature_strength', '1000'
    UNION ALL SELECT 231033, 32003, 'creature_constitution', '1000'
    UNION ALL SELECT 231034, 32004, 'lair_creatures_max_spawn_distance', '5'
    UNION ALL SELECT 231035, 32004, 'lair_fix_position', '1'
    UNION ALL SELECT 231036, 32004, 'lair_invisible', '1'
    UNION ALL SELECT 231037, 32004, 'lair_wave_size', '1'
    UNION ALL SELECT 231038, 32004, 'lair_passive_waves', '3'
    UNION ALL SELECT 231039, 32004, 'lair_respawn_delay', '180000'
    UNION ALL SELECT 231040, 32004, 'lair_creatures_respawn_delay', '60000'
    UNION ALL SELECT 231041, 32004, 'creature_xp', '0'
    UNION ALL SELECT 231042, 32004, 'creature_health', '1000'
    UNION ALL SELECT 231043, 32004, 'creature_strength', '1000'
    UNION ALL SELECT 231044, 32004, 'creature_constitution', '1000'
    UNION ALL SELECT 231045, 32005, 'lair_creatures_max_spawn_distance', '5'
    UNION ALL SELECT 231046, 32005, 'lair_fix_position', '1'
    UNION ALL SELECT 231047, 32005, 'lair_invisible', '1'
    UNION ALL SELECT 231048, 32005, 'lair_wave_size', '2'
    UNION ALL SELECT 231049, 32005, 'lair_passive_waves', '3'
    UNION ALL SELECT 231050, 32005, 'lair_respawn_delay', '180000'
    UNION ALL SELECT 231051, 32005, 'lair_creatures_respawn_delay', '60000'
    UNION ALL SELECT 231052, 32005, 'creature_xp', '0'
    UNION ALL SELECT 231053, 32005, 'creature_health', '1000'
    UNION ALL SELECT 231054, 32005, 'creature_strength', '1000'
    UNION ALL SELECT 231055, 32005, 'creature_constitution', '1000'
  ) v INNER JOIN attributes a ON (a.name = v.name);

SET FOREIGN_KEY_CHECKS = @park_checks;

-- who stands where: reconstructed
-- the old keys of these tables point to tables that nothing fills any more (docs/SPAWNS.md)
SET @park_checks = @@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS = 0;

INSERT IGNORE INTO creature_groups (id, creature_group_id, creature_id) VALUES
  (32006, 32006, 19504),
  (32007, 32007, 19505),
  (32008, 32008, 25752),
  (32009, 32009, 19504),
  (32010, 32010, 19505),
  (32011, 32011, 7803),
  (32012, 32011, 7802),
  (32013, 32012, 7803),
  (32014, 32012, 7802),
  (32015, 32013, 11608),
  (32016, 32013, 7803);

INSERT IGNORE INTO lair_templates (id, lair_object_string, stf_name, stf_file, stf_detail_name, stf_detail_file) VALUES
  (32006, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (32007, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (32008, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (32009, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (32010, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (32011, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (32012, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (32013, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (32014, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (32015, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (32016, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', '');

INSERT IGNORE INTO lairs (id, creature_spawn_region, family, faction, lair_template, creature_group, count, spawn_x, spawn_y, spawn_z, spawn_dir_Y, spawn_dir_W) VALUES
  (32006, 809, 9, 1, 32006, 32006, 1, -2375.0, 0.0, 2050.0, 1, 0),
  (32007, 809, 9, 1, 32007, 32007, 1, -2363.0, 0.0, 2056.0, 1, 0),
  (32008, 809, 9, 1, 32008, 32008, 1, -2385.0, 0.0, 2059.0, 1, 0),
  (32009, 809, 9, 1, 32009, 32009, 1, 5385.0, 0.0, 5655.0, 1, 0),
  (32010, 809, 9, 1, 32010, 32009, 1, 5397.0, 0.0, 5661.0, 1, 0),
  (32011, 809, 9, 1, 32011, 32010, 1, 5375.0, 0.0, 5664.0, 1, 0),
  (32012, 809, 9, 1, 32012, 32007, 1, 5389.0, 0.0, 5642.0, 1, 0),
  (32013, 809, 9, 1, 32013, 32008, 1, 5373.0, 0.0, 5648.0, 1, 0),
  (32014, 809, 9, 1, 32014, 32011, 1, -1622.0, 0.0, 618.0, 1, 0),
  (32015, 809, 9, 1, 32015, 32012, 1, -1610.0, 0.0, 624.0, 1, 0),
  (32016, 809, 9, 1, 32016, 32013, 1, -1632.0, 0.0, 627.0, 1, 0);

INSERT IGNORE INTO lair_attributes (id, lair_id, attribute_id, value, `order`)
  SELECT v.line, v.lair, a.id, v.value, 0 FROM (
    SELECT 231056 AS line, 32006 AS lair, 'lair_creatures_max_spawn_distance' AS name, '5' AS value
    UNION ALL SELECT 231057, 32006, 'lair_fix_position', '1'
    UNION ALL SELECT 231058, 32006, 'lair_invisible', '1'
    UNION ALL SELECT 231059, 32006, 'lair_wave_size', '3'
    UNION ALL SELECT 231060, 32006, 'lair_passive_waves', '3'
    UNION ALL SELECT 231061, 32006, 'lair_respawn_delay', '180000'
    UNION ALL SELECT 231062, 32006, 'lair_creatures_respawn_delay', '60000'
    UNION ALL SELECT 231063, 32006, 'creature_xp', '0'
    UNION ALL SELECT 231064, 32006, 'creature_health', '1000'
    UNION ALL SELECT 231065, 32006, 'creature_strength', '1000'
    UNION ALL SELECT 231066, 32006, 'creature_constitution', '1000'
    UNION ALL SELECT 231067, 32007, 'lair_creatures_max_spawn_distance', '5'
    UNION ALL SELECT 231068, 32007, 'lair_fix_position', '1'
    UNION ALL SELECT 231069, 32007, 'lair_invisible', '1'
    UNION ALL SELECT 231070, 32007, 'lair_wave_size', '2'
    UNION ALL SELECT 231071, 32007, 'lair_passive_waves', '3'
    UNION ALL SELECT 231072, 32007, 'lair_respawn_delay', '180000'
    UNION ALL SELECT 231073, 32007, 'lair_creatures_respawn_delay', '60000'
    UNION ALL SELECT 231074, 32007, 'creature_xp', '0'
    UNION ALL SELECT 231075, 32007, 'creature_health', '1000'
    UNION ALL SELECT 231076, 32007, 'creature_strength', '1000'
    UNION ALL SELECT 231077, 32007, 'creature_constitution', '1000'
    UNION ALL SELECT 231078, 32008, 'lair_creatures_max_spawn_distance', '5'
    UNION ALL SELECT 231079, 32008, 'lair_fix_position', '1'
    UNION ALL SELECT 231080, 32008, 'lair_invisible', '1'
    UNION ALL SELECT 231081, 32008, 'lair_wave_size', '1'
    UNION ALL SELECT 231082, 32008, 'lair_passive_waves', '3'
    UNION ALL SELECT 231083, 32008, 'lair_respawn_delay', '180000'
    UNION ALL SELECT 231084, 32008, 'lair_creatures_respawn_delay', '60000'
    UNION ALL SELECT 231085, 32008, 'creature_xp', '0'
    UNION ALL SELECT 231086, 32008, 'creature_health', '1000'
    UNION ALL SELECT 231087, 32008, 'creature_strength', '1000'
    UNION ALL SELECT 231088, 32008, 'creature_constitution', '1000'
    UNION ALL SELECT 231089, 32009, 'lair_creatures_max_spawn_distance', '5'
    UNION ALL SELECT 231090, 32009, 'lair_fix_position', '1'
    UNION ALL SELECT 231091, 32009, 'lair_invisible', '1'
    UNION ALL SELECT 231092, 32009, 'lair_wave_size', '4'
    UNION ALL SELECT 231093, 32009, 'lair_passive_waves', '3'
    UNION ALL SELECT 231094, 32009, 'lair_respawn_delay', '180000'
    UNION ALL SELECT 231095, 32009, 'lair_creatures_respawn_delay', '60000'
    UNION ALL SELECT 231096, 32009, 'creature_xp', '0'
    UNION ALL SELECT 231097, 32009, 'creature_health', '1000'
    UNION ALL SELECT 231098, 32009, 'creature_strength', '1000'
    UNION ALL SELECT 231099, 32009, 'creature_constitution', '1000'
    UNION ALL SELECT 231100, 32010, 'lair_creatures_max_spawn_distance', '5'
    UNION ALL SELECT 231101, 32010, 'lair_fix_position', '1'
    UNION ALL SELECT 231102, 32010, 'lair_invisible', '1'
    UNION ALL SELECT 231103, 32010, 'lair_wave_size', '4'
    UNION ALL SELECT 231104, 32010, 'lair_passive_waves', '3'
    UNION ALL SELECT 231105, 32010, 'lair_respawn_delay', '180000'
    UNION ALL SELECT 231106, 32010, 'lair_creatures_respawn_delay', '60000'
    UNION ALL SELECT 231107, 32010, 'creature_xp', '0'
    UNION ALL SELECT 231108, 32010, 'creature_health', '1000'
    UNION ALL SELECT 231109, 32010, 'creature_strength', '1000'
    UNION ALL SELECT 231110, 32010, 'creature_constitution', '1000'
    UNION ALL SELECT 231111, 32011, 'lair_creatures_max_spawn_distance', '5'
    UNION ALL SELECT 231112, 32011, 'lair_fix_position', '1'
    UNION ALL SELECT 231113, 32011, 'lair_invisible', '1'
    UNION ALL SELECT 231114, 32011, 'lair_wave_size', '3'
    UNION ALL SELECT 231115, 32011, 'lair_passive_waves', '3'
    UNION ALL SELECT 231116, 32011, 'lair_respawn_delay', '180000'
    UNION ALL SELECT 231117, 32011, 'lair_creatures_respawn_delay', '60000'
    UNION ALL SELECT 231118, 32011, 'creature_xp', '0'
    UNION ALL SELECT 231119, 32011, 'creature_health', '1000'
    UNION ALL SELECT 231120, 32011, 'creature_strength', '1000'
    UNION ALL SELECT 231121, 32011, 'creature_constitution', '1000'
    UNION ALL SELECT 231122, 32012, 'lair_creatures_max_spawn_distance', '5'
    UNION ALL SELECT 231123, 32012, 'lair_fix_position', '1'
    UNION ALL SELECT 231124, 32012, 'lair_invisible', '1'
    UNION ALL SELECT 231125, 32012, 'lair_wave_size', '2'
    UNION ALL SELECT 231126, 32012, 'lair_passive_waves', '3'
    UNION ALL SELECT 231127, 32012, 'lair_respawn_delay', '180000'
    UNION ALL SELECT 231128, 32012, 'lair_creatures_respawn_delay', '60000'
    UNION ALL SELECT 231129, 32012, 'creature_xp', '0'
    UNION ALL SELECT 231130, 32012, 'creature_health', '1000'
    UNION ALL SELECT 231131, 32012, 'creature_strength', '1000'
    UNION ALL SELECT 231132, 32012, 'creature_constitution', '1000'
    UNION ALL SELECT 231133, 32013, 'lair_creatures_max_spawn_distance', '5'
    UNION ALL SELECT 231134, 32013, 'lair_fix_position', '1'
    UNION ALL SELECT 231135, 32013, 'lair_invisible', '1'
    UNION ALL SELECT 231136, 32013, 'lair_wave_size', '1'
    UNION ALL SELECT 231137, 32013, 'lair_passive_waves', '3'
    UNION ALL SELECT 231138, 32013, 'lair_respawn_delay', '180000'
    UNION ALL SELECT 231139, 32013, 'lair_creatures_respawn_delay', '60000'
    UNION ALL SELECT 231140, 32013, 'creature_xp', '0'
    UNION ALL SELECT 231141, 32013, 'creature_health', '1000'
    UNION ALL SELECT 231142, 32013, 'creature_strength', '1000'
    UNION ALL SELECT 231143, 32013, 'creature_constitution', '1000'
    UNION ALL SELECT 231144, 32014, 'lair_creatures_max_spawn_distance', '5'
    UNION ALL SELECT 231145, 32014, 'lair_fix_position', '1'
    UNION ALL SELECT 231146, 32014, 'lair_invisible', '1'
    UNION ALL SELECT 231147, 32014, 'lair_wave_size', '4'
    UNION ALL SELECT 231148, 32014, 'lair_passive_waves', '3'
    UNION ALL SELECT 231149, 32014, 'lair_respawn_delay', '180000'
    UNION ALL SELECT 231150, 32014, 'lair_creatures_respawn_delay', '60000'
    UNION ALL SELECT 231151, 32014, 'creature_xp', '0'
    UNION ALL SELECT 231152, 32014, 'creature_health', '1000'
    UNION ALL SELECT 231153, 32014, 'creature_strength', '1000'
    UNION ALL SELECT 231154, 32014, 'creature_constitution', '1000'
    UNION ALL SELECT 231155, 32015, 'lair_creatures_max_spawn_distance', '5'
    UNION ALL SELECT 231156, 32015, 'lair_fix_position', '1'
    UNION ALL SELECT 231157, 32015, 'lair_invisible', '1'
    UNION ALL SELECT 231158, 32015, 'lair_wave_size', '3'
    UNION ALL SELECT 231159, 32015, 'lair_passive_waves', '3'
    UNION ALL SELECT 231160, 32015, 'lair_respawn_delay', '180000'
    UNION ALL SELECT 231161, 32015, 'lair_creatures_respawn_delay', '60000'
    UNION ALL SELECT 231162, 32015, 'creature_xp', '0'
    UNION ALL SELECT 231163, 32015, 'creature_health', '1000'
    UNION ALL SELECT 231164, 32015, 'creature_strength', '1000'
    UNION ALL SELECT 231165, 32015, 'creature_constitution', '1000'
    UNION ALL SELECT 231166, 32016, 'lair_creatures_max_spawn_distance', '5'
    UNION ALL SELECT 231167, 32016, 'lair_fix_position', '1'
    UNION ALL SELECT 231168, 32016, 'lair_invisible', '1'
    UNION ALL SELECT 231169, 32016, 'lair_wave_size', '3'
    UNION ALL SELECT 231170, 32016, 'lair_passive_waves', '3'
    UNION ALL SELECT 231171, 32016, 'lair_respawn_delay', '180000'
    UNION ALL SELECT 231172, 32016, 'lair_creatures_respawn_delay', '60000'
    UNION ALL SELECT 231173, 32016, 'creature_xp', '0'
    UNION ALL SELECT 231174, 32016, 'creature_health', '1000'
    UNION ALL SELECT 231175, 32016, 'creature_strength', '1000'
    UNION ALL SELECT 231176, 32016, 'creature_constitution', '1000'
  ) v INNER JOIN attributes a ON (a.name = v.name);

SET FOREIGN_KEY_CHECKS = @park_checks;

-- who stands where: reconstructed
-- the old keys of these tables point to tables that nothing fills any more (docs/SPAWNS.md)
SET @park_checks = @@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS = 0;

INSERT IGNORE INTO creature_groups (id, creature_group_id, creature_id) VALUES
  (32017, 32017, 10231),
  (32018, 32018, 10232),
  (32019, 32018, 10231),
  (32020, 32019, 10233),
  (32021, 32019, 10232);

INSERT IGNORE INTO lair_templates (id, lair_object_string, stf_name, stf_file, stf_detail_name, stf_detail_file) VALUES
  (32017, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (32018, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (32019, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', '');

INSERT IGNORE INTO lairs (id, creature_spawn_region, family, faction, lair_template, creature_group, count, spawn_x, spawn_y, spawn_z, spawn_dir_Y, spawn_dir_W) VALUES
  (32017, 802, 9, 1, 32017, 32017, 1, -4737.0, 0.0, -1519.0, 1, 0),
  (32018, 802, 9, 1, 32018, 32018, 1, -4725.0, 0.0, -1513.0, 1, 0),
  (32019, 802, 9, 1, 32019, 32019, 1, -4747.0, 0.0, -1510.0, 1, 0);

INSERT IGNORE INTO lair_attributes (id, lair_id, attribute_id, value, `order`)
  SELECT v.line, v.lair, a.id, v.value, 0 FROM (
    SELECT 231177 AS line, 32017 AS lair, 'lair_creatures_max_spawn_distance' AS name, '5' AS value
    UNION ALL SELECT 231178, 32017, 'lair_fix_position', '1'
    UNION ALL SELECT 231179, 32017, 'lair_invisible', '1'
    UNION ALL SELECT 231180, 32017, 'lair_wave_size', '4'
    UNION ALL SELECT 231181, 32017, 'lair_passive_waves', '3'
    UNION ALL SELECT 231182, 32017, 'lair_respawn_delay', '180000'
    UNION ALL SELECT 231183, 32017, 'lair_creatures_respawn_delay', '60000'
    UNION ALL SELECT 231184, 32017, 'creature_xp', '0'
    UNION ALL SELECT 231185, 32017, 'creature_health', '1000'
    UNION ALL SELECT 231186, 32017, 'creature_strength', '1000'
    UNION ALL SELECT 231187, 32017, 'creature_constitution', '1000'
    UNION ALL SELECT 231188, 32018, 'lair_creatures_max_spawn_distance', '5'
    UNION ALL SELECT 231189, 32018, 'lair_fix_position', '1'
    UNION ALL SELECT 231190, 32018, 'lair_invisible', '1'
    UNION ALL SELECT 231191, 32018, 'lair_wave_size', '3'
    UNION ALL SELECT 231192, 32018, 'lair_passive_waves', '3'
    UNION ALL SELECT 231193, 32018, 'lair_respawn_delay', '180000'
    UNION ALL SELECT 231194, 32018, 'lair_creatures_respawn_delay', '60000'
    UNION ALL SELECT 231195, 32018, 'creature_xp', '0'
    UNION ALL SELECT 231196, 32018, 'creature_health', '1000'
    UNION ALL SELECT 231197, 32018, 'creature_strength', '1000'
    UNION ALL SELECT 231198, 32018, 'creature_constitution', '1000'
    UNION ALL SELECT 231199, 32019, 'lair_creatures_max_spawn_distance', '5'
    UNION ALL SELECT 231200, 32019, 'lair_fix_position', '1'
    UNION ALL SELECT 231201, 32019, 'lair_invisible', '1'
    UNION ALL SELECT 231202, 32019, 'lair_wave_size', '3'
    UNION ALL SELECT 231203, 32019, 'lair_passive_waves', '3'
    UNION ALL SELECT 231204, 32019, 'lair_respawn_delay', '180000'
    UNION ALL SELECT 231205, 32019, 'lair_creatures_respawn_delay', '60000'
    UNION ALL SELECT 231206, 32019, 'creature_xp', '0'
    UNION ALL SELECT 231207, 32019, 'creature_health', '1000'
    UNION ALL SELECT 231208, 32019, 'creature_strength', '1000'
    UNION ALL SELECT 231209, 32019, 'creature_constitution', '1000'
  ) v INNER JOIN attributes a ON (a.name = v.name);

SET FOREIGN_KEY_CHECKS = @park_checks;

INSERT INTO config_zone_scripts (planet_id, file, priority)
  SELECT 0, 'script/quests/journal/journal.cs', 0 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM config_zone_scripts WHERE planet_id = 0 AND file = 'script/quests/journal/journal.cs');

INSERT INTO config_zone_scripts (planet_id, file, priority)
  SELECT 1, 'script/quests/journal/journal.cs', 0 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM config_zone_scripts WHERE planet_id = 1 AND file = 'script/quests/journal/journal.cs');

INSERT INTO config_zone_scripts (planet_id, file, priority)
  SELECT 2, 'script/quests/journal/journal.cs', 0 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM config_zone_scripts WHERE planet_id = 2 AND file = 'script/quests/journal/journal.cs');

INSERT INTO config_zone_scripts (planet_id, file, priority)
  SELECT 3, 'script/quests/journal/journal.cs', 0 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM config_zone_scripts WHERE planet_id = 3 AND file = 'script/quests/journal/journal.cs');

INSERT INTO config_zone_scripts (planet_id, file, priority)
  SELECT 4, 'script/quests/journal/journal.cs', 0 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM config_zone_scripts WHERE planet_id = 4 AND file = 'script/quests/journal/journal.cs');

INSERT INTO config_zone_scripts (planet_id, file, priority)
  SELECT 5, 'script/quests/journal/journal.cs', 0 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM config_zone_scripts WHERE planet_id = 5 AND file = 'script/quests/journal/journal.cs');

INSERT INTO config_zone_scripts (planet_id, file, priority)
  SELECT 6, 'script/quests/journal/journal.cs', 0 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM config_zone_scripts WHERE planet_id = 6 AND file = 'script/quests/journal/journal.cs');

INSERT INTO config_zone_scripts (planet_id, file, priority)
  SELECT 7, 'script/quests/journal/journal.cs', 0 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM config_zone_scripts WHERE planet_id = 7 AND file = 'script/quests/journal/journal.cs');

INSERT INTO config_zone_scripts (planet_id, file, priority)
  SELECT 8, 'script/quests/journal/journal.cs', 0 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM config_zone_scripts WHERE planet_id = 8 AND file = 'script/quests/journal/journal.cs');

INSERT INTO config_zone_scripts (planet_id, file, priority)
  SELECT 9, 'script/quests/journal/journal.cs', 0 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM config_zone_scripts WHERE planet_id = 9 AND file = 'script/quests/journal/journal.cs');

