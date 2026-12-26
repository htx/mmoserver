-- The quest "Hero of Tatooine" (docs/HERO_OF_TATOOINE.md), written by tools/reference/hero_sql.py: edit
-- that, not this. The hermit in the Squill Cave, the people, things and places of the four marks, what
-- they say (keys of the client's texts), who lives in the two caves, and the rewards.
-- data/script/quests/hero_of_tatooine.cs does the rest.
--
-- Needs migrations 230, 240 and 245. Safe to run twice; without it there is no such quest.
USE swganh;

INSERT IGNORE INTO attributes (name, internal, attribute_internal_description) VALUES
  ('no_trade', 1, 'It can''t be given away: not traded or sold, and nobody else takes it out of a bag or house'),
  ('no_trade_owner', 1, 'Whose it is (character id), for what can''t be given away: set when he moves it first'),
  ('no_wear', 1, 'Clothes and jewelry that last for ever: no wear from dying, nothing to insure'),
  ('lair_replaces_at_once', 1, 'A lair''s creature is replaced as soon as it dies, not when its corpse has gone'),
  ('restore_ready', 1, 'The Mark of the Hero: before this time (seconds since 1970) it restores nobody');

-- who is there
INSERT IGNORE INTO non_persistent_npcs (id, family, species_id, loot_group_id, type, stf_variable_id, stf_file_id, level, faction, posture, moodID, state, scale) VALUES
  (13001, 8, 1, 1, 'object/mobile/shared_dressed_quest_farmer.iff', 'quest_hero_of_tatooine_farmer', 'mob/creature_names', 1, 1, 0, 0, 0, 1),
  (13002, 8, 1, 1, 'object/mobile/shared_dressed_quest_farmer_wife.iff', 'quest_hero_of_tatooine_farmer_wife', 'mob/creature_names', 1, 1, 0, 0, 0, 1),
  (13003, 8, 1, 1, 'object/mobile/shared_dressed_quest_farmer_child.iff', 'quest_hero_of_tatooine_farmer_daughter', 'mob/creature_names', 1, 1, 0, 0, 0, 1),
  (13004, 8, 1, 1, 'object/mobile/shared_dressed_quest_liar_bh.iff', 'quest_hero_of_tatooine_liar_bounty_hunter', 'mob/creature_names', 1, 1, 0, 0, 0, 1),
  (13005, 8, 1, 1, 'object/mobile/shared_dressed_quest_liar_01.iff', 'quest_hero_of_tatooine_liar_bounty_hunter', 'mob/creature_names', 1, 1, 0, 0, 0, 1),
  (13006, 8, 1, 1, 'object/mobile/shared_dressed_quest_liar_02.iff', 'quest_hero_of_tatooine_liar_bounty_hunter', 'mob/creature_names', 1, 1, 0, 0, 0, 1),
  (13007, 8, 1, 1, 'object/mobile/shared_dressed_criminal_smuggler_human_male_01.iff', 'quest_hero_of_tatooine_liar_bounty_hunter', 'mob/creature_names', 1, 1, 0, 0, 0, 1),
  (13008, 8, 1, 1, 'object/mobile/shared_zucca_boar.iff', 'quest_hero_of_tatooine_ferocious_beast', 'mob/creature_names', 40, 1, 0, 0, 0, 1),
  (13009, 8, 1, 1, 'object/mobile/shared_dressed_pirate_leader_of_tatooine.iff', 'quest_hero_of_tatooine_pirate_leader', 'mob/creature_names', 43, 1, 0, 0, 0, 1),
  (13010, 8, 1, 1, 'object/mobile/shared_dressed_criminal_pirate_human_male_01.iff', 'quest_hero_of_tatooine_pirate', 'mob/creature_names', 22, 1, 0, 0, 0, 1),
  (13011, 8, 1, 1, 'object/mobile/shared_dressed_farmer_wife_of_tatooine.iff', 'quest_hero_of_tatooine_wife', 'mob/creature_names', 1, 1, 0, 0, 0, 1),
  (13012, 8, 1, 1, 'object/mobile/shared_dressed_farmer_husband_of_tatooine.iff', 'quest_hero_of_tatooine_husband', 'mob/creature_names', 1, 1, 0, 0, 0, 1),
  (13013, 8, 1, 1, 'object/mobile/shared_dressed_stormtrooper_m.iff', 'stormtrooper', 'mob/creature_names', 1, 1, 0, 0, 0, 1),
  (13014, 8, 1, 1, 'object/mobile/shared_dressed_criminal_pirate_human_male_01.iff', 'quest_hero_of_tatooine_pirate', 'mob/creature_names', 1, 1, 0, 0, 0, 1),
  (13015, 8, 1, 1, 'object/mobile/shared_mountain_squill.iff', 'young_mountain_squill', 'mob/creature_names', 10, 1, 0, 0, 0, 1),
  (13016, 8, 1, 1, 'object/mobile/shared_mountain_squill.iff', 'mountain_squill_hunter', 'mob/creature_names', 22, 1, 0, 0, 0, 1),
  (13017, 8, 1, 1, 'object/mobile/shared_mountain_squill.iff', 'female_mountain_squill', 'mob/creature_names', 34, 1, 0, 0, 0, 1),
  (13018, 8, 1, 1, 'object/mobile/shared_mountain_squill.iff', 'mountain_squill', 'mob/creature_names', 34, 1, 0, 0, 0, 1),
  (13019, 8, 1, 1, 'object/mobile/shared_mountain_squill.iff', 'mountain_squill_guardian', 'mob/creature_names', 40, 1, 0, 0, 0, 1),
  (13020, 8, 1, 1, 'object/mobile/shared_mountain_squill.iff', 'malignant_squill', 'mob/creature_names', 50, 1, 0, 0, 0, 1),
  (13021, 8, 1, 1, 'object/mobile/shared_dressed_sennex_pirate_05.iff', 'sennex_lookout', 'mob/creature_names', 16, 1, 0, 0, 0, 1),
  (13022, 8, 1, 1, 'object/mobile/shared_dressed_sennex_pirate_06.iff', 'sennex_warder', 'mob/creature_names', 18, 1, 0, 0, 0, 1),
  (13023, 8, 1, 1, 'object/mobile/shared_dressed_sennex_pirate_07.iff', 'sennex_slaver', 'mob/creature_names', 20, 1, 0, 0, 0, 1),
  (13024, 8, 1, 1, 'object/mobile/shared_dressed_sennex_pirate_10.iff', 'sennex_hunter', 'mob/creature_names', 22, 1, 0, 0, 0, 1),
  (13025, 8, 1, 1, 'object/mobile/shared_dressed_sennex_pirate_11.iff', 'sennex_guard', 'mob/creature_names', 26, 1, 0, 0, 0, 1),
  (13026, 8, 1, 1, 'object/mobile/shared_dressed_sennex_pirate_12.iff', 'sennex_slavemaster', 'mob/creature_names', 30, 1, 0, 0, 0, 1),
  (13027, 8, 1, 1, 'object/mobile/shared_rock_beetle.iff', 'rock_beetle', 'mob/creature_names', 13, 1, 0, 0, 0, 1);

INSERT IGNORE INTO non_persistent_npc_attributes (npc_id, attribute_id, value, `order`)
  SELECT v.npc, a.id, v.value, 0 FROM (
    SELECT 13001 AS npc, 'creature_health' AS name, '3000' AS value
    UNION ALL SELECT 13001, 'creature_action', '3000'
    UNION ALL SELECT 13001, 'creature_mind', '3000'
    UNION ALL SELECT 13001, 'creature_constitution', '3000'
    UNION ALL SELECT 13001, 'creature_focus', '3000'
    UNION ALL SELECT 13001, 'creature_quickness', '3000'
    UNION ALL SELECT 13001, 'creature_stamina', '3000'
    UNION ALL SELECT 13001, 'creature_strength', '3000'
    UNION ALL SELECT 13001, 'creature_willpower', '3000'
    UNION ALL SELECT 13001, 'creature_ham_min', '3000'
    UNION ALL SELECT 13001, 'creature_ham_max', '3000'
    UNION ALL SELECT 13001, 'creature_is_roaming', '0'
    UNION ALL SELECT 13001, 'creature_is_aggressive', '0'
    UNION ALL SELECT 13001, 'base_conversation', '202'
    UNION ALL SELECT 13002, 'creature_health', '3000'
    UNION ALL SELECT 13002, 'creature_action', '3000'
    UNION ALL SELECT 13002, 'creature_mind', '3000'
    UNION ALL SELECT 13002, 'creature_constitution', '3000'
    UNION ALL SELECT 13002, 'creature_focus', '3000'
    UNION ALL SELECT 13002, 'creature_quickness', '3000'
    UNION ALL SELECT 13002, 'creature_stamina', '3000'
    UNION ALL SELECT 13002, 'creature_strength', '3000'
    UNION ALL SELECT 13002, 'creature_willpower', '3000'
    UNION ALL SELECT 13002, 'creature_ham_min', '3000'
    UNION ALL SELECT 13002, 'creature_ham_max', '3000'
    UNION ALL SELECT 13002, 'creature_is_roaming', '0'
    UNION ALL SELECT 13002, 'creature_is_aggressive', '0'
    UNION ALL SELECT 13002, 'base_conversation', '203'
    UNION ALL SELECT 13003, 'creature_health', '3000'
    UNION ALL SELECT 13003, 'creature_action', '3000'
    UNION ALL SELECT 13003, 'creature_mind', '3000'
    UNION ALL SELECT 13003, 'creature_constitution', '3000'
    UNION ALL SELECT 13003, 'creature_focus', '3000'
    UNION ALL SELECT 13003, 'creature_quickness', '3000'
    UNION ALL SELECT 13003, 'creature_stamina', '3000'
    UNION ALL SELECT 13003, 'creature_strength', '3000'
    UNION ALL SELECT 13003, 'creature_willpower', '3000'
    UNION ALL SELECT 13003, 'creature_ham_min', '3000'
    UNION ALL SELECT 13003, 'creature_ham_max', '3000'
    UNION ALL SELECT 13003, 'creature_is_roaming', '0'
    UNION ALL SELECT 13003, 'creature_is_aggressive', '0'
    UNION ALL SELECT 13004, 'creature_health', '3000'
    UNION ALL SELECT 13004, 'creature_action', '3000'
    UNION ALL SELECT 13004, 'creature_mind', '3000'
    UNION ALL SELECT 13004, 'creature_constitution', '3000'
    UNION ALL SELECT 13004, 'creature_focus', '3000'
    UNION ALL SELECT 13004, 'creature_quickness', '3000'
    UNION ALL SELECT 13004, 'creature_stamina', '3000'
    UNION ALL SELECT 13004, 'creature_strength', '3000'
    UNION ALL SELECT 13004, 'creature_willpower', '3000'
    UNION ALL SELECT 13004, 'creature_ham_min', '3000'
    UNION ALL SELECT 13004, 'creature_ham_max', '3000'
    UNION ALL SELECT 13004, 'creature_is_roaming', '0'
    UNION ALL SELECT 13004, 'creature_is_aggressive', '0'
    UNION ALL SELECT 13004, 'base_conversation', '204'
    UNION ALL SELECT 13005, 'creature_health', '3000'
    UNION ALL SELECT 13005, 'creature_action', '3000'
    UNION ALL SELECT 13005, 'creature_mind', '3000'
    UNION ALL SELECT 13005, 'creature_constitution', '3000'
    UNION ALL SELECT 13005, 'creature_focus', '3000'
    UNION ALL SELECT 13005, 'creature_quickness', '3000'
    UNION ALL SELECT 13005, 'creature_stamina', '3000'
    UNION ALL SELECT 13005, 'creature_strength', '3000'
    UNION ALL SELECT 13005, 'creature_willpower', '3000'
    UNION ALL SELECT 13005, 'creature_ham_min', '3000'
    UNION ALL SELECT 13005, 'creature_ham_max', '3000'
    UNION ALL SELECT 13005, 'creature_is_roaming', '0'
    UNION ALL SELECT 13005, 'creature_is_aggressive', '0'
    UNION ALL SELECT 13005, 'base_conversation', '205'
    UNION ALL SELECT 13006, 'creature_health', '3000'
    UNION ALL SELECT 13006, 'creature_action', '3000'
    UNION ALL SELECT 13006, 'creature_mind', '3000'
    UNION ALL SELECT 13006, 'creature_constitution', '3000'
    UNION ALL SELECT 13006, 'creature_focus', '3000'
    UNION ALL SELECT 13006, 'creature_quickness', '3000'
    UNION ALL SELECT 13006, 'creature_stamina', '3000'
    UNION ALL SELECT 13006, 'creature_strength', '3000'
    UNION ALL SELECT 13006, 'creature_willpower', '3000'
    UNION ALL SELECT 13006, 'creature_ham_min', '3000'
    UNION ALL SELECT 13006, 'creature_ham_max', '3000'
    UNION ALL SELECT 13006, 'creature_is_roaming', '0'
    UNION ALL SELECT 13006, 'creature_is_aggressive', '0'
    UNION ALL SELECT 13006, 'base_conversation', '205'
    UNION ALL SELECT 13007, 'creature_health', '3000'
    UNION ALL SELECT 13007, 'creature_action', '3000'
    UNION ALL SELECT 13007, 'creature_mind', '3000'
    UNION ALL SELECT 13007, 'creature_constitution', '3000'
    UNION ALL SELECT 13007, 'creature_focus', '3000'
    UNION ALL SELECT 13007, 'creature_quickness', '3000'
    UNION ALL SELECT 13007, 'creature_stamina', '3000'
    UNION ALL SELECT 13007, 'creature_strength', '3000'
    UNION ALL SELECT 13007, 'creature_willpower', '3000'
    UNION ALL SELECT 13007, 'creature_ham_min', '3000'
    UNION ALL SELECT 13007, 'creature_ham_max', '3000'
    UNION ALL SELECT 13007, 'creature_is_roaming', '0'
    UNION ALL SELECT 13007, 'creature_is_aggressive', '0'
    UNION ALL SELECT 13007, 'base_conversation', '205'
    UNION ALL SELECT 13008, 'creature_health', '9550'
    UNION ALL SELECT 13008, 'creature_action', '9550'
    UNION ALL SELECT 13008, 'creature_mind', '9550'
    UNION ALL SELECT 13008, 'creature_constitution', '9550'
    UNION ALL SELECT 13008, 'creature_focus', '9550'
    UNION ALL SELECT 13008, 'creature_quickness', '9550'
    UNION ALL SELECT 13008, 'creature_stamina', '9550'
    UNION ALL SELECT 13008, 'creature_strength', '9550'
    UNION ALL SELECT 13008, 'creature_willpower', '9550'
    UNION ALL SELECT 13008, 'creature_ham_min', '9100'
    UNION ALL SELECT 13008, 'creature_ham_max', '10000'
    UNION ALL SELECT 13008, 'creature_is_roaming', '1'
    UNION ALL SELECT 13008, 'creature_is_aggressive', '0'
    UNION ALL SELECT 13008, 'creature_damage_min', '325'
    UNION ALL SELECT 13008, 'creature_damage_max', '360'
    UNION ALL SELECT 13008, 'creature_tohit', '42'
    UNION ALL SELECT 13008, 'creature_xp', '6839'
    UNION ALL SELECT 13008, 'creature_social_group', 'boar'
    UNION ALL SELECT 13008, 'creature_group_assist', '0'
    UNION ALL SELECT 13008, 'Pack', '0'
    UNION ALL SELECT 13008, 'creature_roaming_delay', '30000'
    UNION ALL SELECT 13008, 'creature_roaming_speed', '1.0'
    UNION ALL SELECT 13008, 'creature_roaming_max_distance', '20.0'
    UNION ALL SELECT 13008, 'res_meat', 'Herbivore Meat'
    UNION ALL SELECT 13008, 'creature_meat_qty', '60'
    UNION ALL SELECT 13008, 'res_hide', 'Leathery Hide'
    UNION ALL SELECT 13008, 'creature_hide_qty', '45'
    UNION ALL SELECT 13008, 'res_bone', 'Animal Bone'
    UNION ALL SELECT 13008, 'creature_bone_qty', '40'
    UNION ALL SELECT 13009, 'creature_health', '10700'
    UNION ALL SELECT 13009, 'creature_action', '10700'
    UNION ALL SELECT 13009, 'creature_mind', '10700'
    UNION ALL SELECT 13009, 'creature_constitution', '10700'
    UNION ALL SELECT 13009, 'creature_focus', '10700'
    UNION ALL SELECT 13009, 'creature_quickness', '10700'
    UNION ALL SELECT 13009, 'creature_stamina', '10700'
    UNION ALL SELECT 13009, 'creature_strength', '10700'
    UNION ALL SELECT 13009, 'creature_willpower', '10700'
    UNION ALL SELECT 13009, 'creature_ham_min', '9600'
    UNION ALL SELECT 13009, 'creature_ham_max', '11800'
    UNION ALL SELECT 13009, 'creature_is_roaming', '0'
    UNION ALL SELECT 13009, 'creature_is_aggressive', '1'
    UNION ALL SELECT 13009, 'creature_damage_min', '365'
    UNION ALL SELECT 13009, 'creature_damage_max', '440'
    UNION ALL SELECT 13009, 'creature_tohit', '46'
    UNION ALL SELECT 13009, 'creature_xp', '4279'
    UNION ALL SELECT 13009, 'creature_social_group', 'Pirate'
    UNION ALL SELECT 13009, 'creature_group_assist', '1'
    UNION ALL SELECT 13009, 'Pack', '1'
    UNION ALL SELECT 13009, 'creature_weapon', 'object/weapon/ranged/rifle/shared_rifle_t21.iff'
    UNION ALL SELECT 13009, 'creature_damage_max_range', '64'
    UNION ALL SELECT 13009, 'creature_humanoid', '1'
    UNION ALL SELECT 13009, 'killer', '1'
    UNION ALL SELECT 13009, 'base_conversation', '206'
    UNION ALL SELECT 13009, 'cat_armor_effectiveness.armor_eff_elemental_acid', '30'
    UNION ALL SELECT 13009, 'cat_armor_effectiveness.armor_eff_blast', '30'
    UNION ALL SELECT 13009, 'cat_armor_special_protection.armor_eff_elemental_electrical', '40'
    UNION ALL SELECT 13009, 'cat_armor_special_protection.armor_eff_energy', '15'
    UNION ALL SELECT 13009, 'cat_armor_special_protection.armor_eff_elemental_heat', '40'
    UNION ALL SELECT 13009, 'cat_armor_special_protection.armor_eff_kinetic', '10'
    UNION ALL SELECT 13010, 'creature_health', '5000'
    UNION ALL SELECT 13010, 'creature_action', '5000'
    UNION ALL SELECT 13010, 'creature_mind', '5000'
    UNION ALL SELECT 13010, 'creature_constitution', '5000'
    UNION ALL SELECT 13010, 'creature_focus', '5000'
    UNION ALL SELECT 13010, 'creature_quickness', '5000'
    UNION ALL SELECT 13010, 'creature_stamina', '5000'
    UNION ALL SELECT 13010, 'creature_strength', '5000'
    UNION ALL SELECT 13010, 'creature_willpower', '5000'
    UNION ALL SELECT 13010, 'creature_ham_min', '4500'
    UNION ALL SELECT 13010, 'creature_ham_max', '5500'
    UNION ALL SELECT 13010, 'creature_is_roaming', '0'
    UNION ALL SELECT 13010, 'creature_is_aggressive', '1'
    UNION ALL SELECT 13010, 'creature_damage_min', '210'
    UNION ALL SELECT 13010, 'creature_damage_max', '220'
    UNION ALL SELECT 13010, 'creature_tohit', '35'
    UNION ALL SELECT 13010, 'creature_xp', '2370'
    UNION ALL SELECT 13010, 'creature_social_group', 'Pirate'
    UNION ALL SELECT 13010, 'creature_group_assist', '1'
    UNION ALL SELECT 13010, 'Pack', '1'
    UNION ALL SELECT 13010, 'creature_weapon', 'object/weapon/ranged/carbine/shared_carbine_dh17.iff'
    UNION ALL SELECT 13010, 'creature_damage_max_range', '50'
    UNION ALL SELECT 13010, 'creature_humanoid', '1'
    UNION ALL SELECT 13011, 'creature_health', '3000'
    UNION ALL SELECT 13011, 'creature_action', '3000'
    UNION ALL SELECT 13011, 'creature_mind', '3000'
    UNION ALL SELECT 13011, 'creature_constitution', '3000'
    UNION ALL SELECT 13011, 'creature_focus', '3000'
    UNION ALL SELECT 13011, 'creature_quickness', '3000'
    UNION ALL SELECT 13011, 'creature_stamina', '3000'
    UNION ALL SELECT 13011, 'creature_strength', '3000'
    UNION ALL SELECT 13011, 'creature_willpower', '3000'
    UNION ALL SELECT 13011, 'creature_ham_min', '3000'
    UNION ALL SELECT 13011, 'creature_ham_max', '3000'
    UNION ALL SELECT 13011, 'creature_is_roaming', '0'
    UNION ALL SELECT 13011, 'creature_is_aggressive', '0'
    UNION ALL SELECT 13011, 'base_conversation', '207'
    UNION ALL SELECT 13012, 'creature_health', '3000'
    UNION ALL SELECT 13012, 'creature_action', '3000'
    UNION ALL SELECT 13012, 'creature_mind', '3000'
    UNION ALL SELECT 13012, 'creature_constitution', '3000'
    UNION ALL SELECT 13012, 'creature_focus', '3000'
    UNION ALL SELECT 13012, 'creature_quickness', '3000'
    UNION ALL SELECT 13012, 'creature_stamina', '3000'
    UNION ALL SELECT 13012, 'creature_strength', '3000'
    UNION ALL SELECT 13012, 'creature_willpower', '3000'
    UNION ALL SELECT 13012, 'creature_ham_min', '3000'
    UNION ALL SELECT 13012, 'creature_ham_max', '3000'
    UNION ALL SELECT 13012, 'creature_is_roaming', '0'
    UNION ALL SELECT 13012, 'creature_is_aggressive', '0'
    UNION ALL SELECT 13013, 'creature_health', '3000'
    UNION ALL SELECT 13013, 'creature_action', '3000'
    UNION ALL SELECT 13013, 'creature_mind', '3000'
    UNION ALL SELECT 13013, 'creature_constitution', '3000'
    UNION ALL SELECT 13013, 'creature_focus', '3000'
    UNION ALL SELECT 13013, 'creature_quickness', '3000'
    UNION ALL SELECT 13013, 'creature_stamina', '3000'
    UNION ALL SELECT 13013, 'creature_strength', '3000'
    UNION ALL SELECT 13013, 'creature_willpower', '3000'
    UNION ALL SELECT 13013, 'creature_ham_min', '3000'
    UNION ALL SELECT 13013, 'creature_ham_max', '3000'
    UNION ALL SELECT 13013, 'creature_is_roaming', '0'
    UNION ALL SELECT 13013, 'creature_is_aggressive', '0'
    UNION ALL SELECT 13014, 'creature_health', '3000'
    UNION ALL SELECT 13014, 'creature_action', '3000'
    UNION ALL SELECT 13014, 'creature_mind', '3000'
    UNION ALL SELECT 13014, 'creature_constitution', '3000'
    UNION ALL SELECT 13014, 'creature_focus', '3000'
    UNION ALL SELECT 13014, 'creature_quickness', '3000'
    UNION ALL SELECT 13014, 'creature_stamina', '3000'
    UNION ALL SELECT 13014, 'creature_strength', '3000'
    UNION ALL SELECT 13014, 'creature_willpower', '3000'
    UNION ALL SELECT 13014, 'creature_ham_min', '3000'
    UNION ALL SELECT 13014, 'creature_ham_max', '3000'
    UNION ALL SELECT 13014, 'creature_is_roaming', '0'
    UNION ALL SELECT 13014, 'creature_is_aggressive', '0'
    UNION ALL SELECT 13015, 'creature_health', '900'
    UNION ALL SELECT 13015, 'creature_action', '900'
    UNION ALL SELECT 13015, 'creature_mind', '900'
    UNION ALL SELECT 13015, 'creature_constitution', '900'
    UNION ALL SELECT 13015, 'creature_focus', '900'
    UNION ALL SELECT 13015, 'creature_quickness', '900'
    UNION ALL SELECT 13015, 'creature_stamina', '900'
    UNION ALL SELECT 13015, 'creature_strength', '900'
    UNION ALL SELECT 13015, 'creature_willpower', '900'
    UNION ALL SELECT 13015, 'creature_ham_min', '810'
    UNION ALL SELECT 13015, 'creature_ham_max', '990'
    UNION ALL SELECT 13015, 'creature_is_roaming', '0'
    UNION ALL SELECT 13015, 'creature_is_aggressive', '1'
    UNION ALL SELECT 13015, 'creature_damage_min', '90'
    UNION ALL SELECT 13015, 'creature_damage_max', '110'
    UNION ALL SELECT 13015, 'creature_tohit', '28'
    UNION ALL SELECT 13015, 'creature_xp', '356'
    UNION ALL SELECT 13015, 'creature_social_group', 'Mountain Squill'
    UNION ALL SELECT 13015, 'creature_group_assist', '1'
    UNION ALL SELECT 13015, 'Pack', '1'
    UNION ALL SELECT 13015, 'creature_attack_range', '16'
    UNION ALL SELECT 13015, 'cat_armor_effectiveness.armor_eff_blast', '10'
    UNION ALL SELECT 13015, 'cat_armor_effectiveness.armor_eff_energy', '10'
    UNION ALL SELECT 13015, 'cat_armor_effectiveness.armor_eff_elemental_heat', '10'
    UNION ALL SELECT 13015, 'cat_armor_effectiveness.armor_eff_kinetic', '10'
    UNION ALL SELECT 13015, 'res_meat', 'Carnivore Meat'
    UNION ALL SELECT 13015, 'creature_meat_qty', '14'
    UNION ALL SELECT 13015, 'res_hide', 'Leathery Hide'
    UNION ALL SELECT 13015, 'creature_hide_qty', '14'
    UNION ALL SELECT 13015, 'res_bone', 'Animal Bone'
    UNION ALL SELECT 13015, 'creature_bone_qty', '14'
    UNION ALL SELECT 13016, 'creature_health', '6550'
    UNION ALL SELECT 13016, 'creature_action', '6550'
    UNION ALL SELECT 13016, 'creature_mind', '6550'
    UNION ALL SELECT 13016, 'creature_constitution', '6550'
    UNION ALL SELECT 13016, 'creature_focus', '6550'
    UNION ALL SELECT 13016, 'creature_quickness', '6550'
    UNION ALL SELECT 13016, 'creature_stamina', '6550'
    UNION ALL SELECT 13016, 'creature_strength', '6550'
    UNION ALL SELECT 13016, 'creature_willpower', '6550'
    UNION ALL SELECT 13016, 'creature_ham_min', '5900'
    UNION ALL SELECT 13016, 'creature_ham_max', '7200'
    UNION ALL SELECT 13016, 'creature_is_roaming', '0'
    UNION ALL SELECT 13016, 'creature_is_aggressive', '1'
    UNION ALL SELECT 13016, 'creature_damage_min', '210'
    UNION ALL SELECT 13016, 'creature_damage_max', '220'
    UNION ALL SELECT 13016, 'creature_tohit', '35'
    UNION ALL SELECT 13016, 'creature_xp', '2370'
    UNION ALL SELECT 13016, 'creature_social_group', 'Mountain Squill'
    UNION ALL SELECT 13016, 'creature_group_assist', '1'
    UNION ALL SELECT 13016, 'Pack', '1'
    UNION ALL SELECT 13016, 'creature_attack_range', '16'
    UNION ALL SELECT 13016, 'spec_atk_1', 'Intimidation Attack'
    UNION ALL SELECT 13016, 'cat_armor_effectiveness.armor_eff_blast', '10'
    UNION ALL SELECT 13016, 'cat_armor_effectiveness.armor_eff_elemental_heat', '10'
    UNION ALL SELECT 13016, 'cat_armor_special_protection.armor_eff_energy', '35'
    UNION ALL SELECT 13016, 'cat_armor_special_protection.armor_eff_kinetic', '35'
    UNION ALL SELECT 13016, 'res_meat', 'Carnivore Meat'
    UNION ALL SELECT 13016, 'creature_meat_qty', '43'
    UNION ALL SELECT 13016, 'res_hide', 'Leathery Hide'
    UNION ALL SELECT 13016, 'creature_hide_qty', '43'
    UNION ALL SELECT 13016, 'res_bone', 'Animal Bone'
    UNION ALL SELECT 13016, 'creature_bone_qty', '43'
    UNION ALL SELECT 13016, 'stalking', '1'
    UNION ALL SELECT 13017, 'creature_health', '9550'
    UNION ALL SELECT 13017, 'creature_action', '9550'
    UNION ALL SELECT 13017, 'creature_mind', '9550'
    UNION ALL SELECT 13017, 'creature_constitution', '9550'
    UNION ALL SELECT 13017, 'creature_focus', '9550'
    UNION ALL SELECT 13017, 'creature_quickness', '9550'
    UNION ALL SELECT 13017, 'creature_stamina', '9550'
    UNION ALL SELECT 13017, 'creature_strength', '9550'
    UNION ALL SELECT 13017, 'creature_willpower', '9550'
    UNION ALL SELECT 13017, 'creature_ham_min', '8600'
    UNION ALL SELECT 13017, 'creature_ham_max', '10500'
    UNION ALL SELECT 13017, 'creature_is_roaming', '0'
    UNION ALL SELECT 13017, 'creature_is_aggressive', '1'
    UNION ALL SELECT 13017, 'creature_damage_min', '305'
    UNION ALL SELECT 13017, 'creature_damage_max', '320'
    UNION ALL SELECT 13017, 'creature_tohit', '40'
    UNION ALL SELECT 13017, 'creature_xp', '5183'
    UNION ALL SELECT 13017, 'creature_social_group', 'Mountain Squill'
    UNION ALL SELECT 13017, 'creature_group_assist', '1'
    UNION ALL SELECT 13017, 'Pack', '1'
    UNION ALL SELECT 13017, 'creature_attack_range', '16'
    UNION ALL SELECT 13017, 'spec_atk_1', 'Blind Attack'
    UNION ALL SELECT 13017, 'spec_atk_2', 'Stun Attack'
    UNION ALL SELECT 13017, 'cat_armor_effectiveness.armor_eff_elemental_acid', '20'
    UNION ALL SELECT 13017, 'cat_armor_effectiveness.armor_eff_blast', '20'
    UNION ALL SELECT 13017, 'cat_armor_effectiveness.armor_eff_elemental_cold', '20'
    UNION ALL SELECT 13017, 'cat_armor_effectiveness.armor_eff_elemental_electrical', '20'
    UNION ALL SELECT 13017, 'cat_armor_special_protection.armor_eff_energy', '45'
    UNION ALL SELECT 13017, 'cat_armor_special_protection.armor_eff_kinetic', '30'
    UNION ALL SELECT 13017, 'res_meat', 'Carnivore Meat'
    UNION ALL SELECT 13017, 'creature_meat_qty', '81'
    UNION ALL SELECT 13017, 'res_hide', 'Leathery Hide'
    UNION ALL SELECT 13017, 'creature_hide_qty', '81'
    UNION ALL SELECT 13017, 'res_bone', 'Animal Bone'
    UNION ALL SELECT 13017, 'creature_bone_qty', '81'
    UNION ALL SELECT 13018, 'creature_health', '9700'
    UNION ALL SELECT 13018, 'creature_action', '9700'
    UNION ALL SELECT 13018, 'creature_mind', '9700'
    UNION ALL SELECT 13018, 'creature_constitution', '9700'
    UNION ALL SELECT 13018, 'creature_focus', '9700'
    UNION ALL SELECT 13018, 'creature_quickness', '9700'
    UNION ALL SELECT 13018, 'creature_stamina', '9700'
    UNION ALL SELECT 13018, 'creature_strength', '9700'
    UNION ALL SELECT 13018, 'creature_willpower', '9700'
    UNION ALL SELECT 13018, 'creature_ham_min', '8700'
    UNION ALL SELECT 13018, 'creature_ham_max', '10700'
    UNION ALL SELECT 13018, 'creature_is_roaming', '0'
    UNION ALL SELECT 13018, 'creature_is_aggressive', '1'
    UNION ALL SELECT 13018, 'creature_damage_min', '315'
    UNION ALL SELECT 13018, 'creature_damage_max', '340'
    UNION ALL SELECT 13018, 'creature_tohit', '41'
    UNION ALL SELECT 13018, 'creature_xp', '5183'
    UNION ALL SELECT 13018, 'creature_social_group', 'Mountain Squill'
    UNION ALL SELECT 13018, 'creature_group_assist', '0'
    UNION ALL SELECT 13018, 'Pack', '0'
    UNION ALL SELECT 13018, 'creature_attack_range', '16'
    UNION ALL SELECT 13018, 'spec_atk_1', 'Blind Attack'
    UNION ALL SELECT 13018, 'spec_atk_2', 'Intimidation Attack'
    UNION ALL SELECT 13018, 'cat_armor_effectiveness.armor_eff_elemental_acid', '30'
    UNION ALL SELECT 13018, 'cat_armor_effectiveness.armor_eff_blast', '30'
    UNION ALL SELECT 13018, 'cat_armor_effectiveness.armor_eff_elemental_cold', '30'
    UNION ALL SELECT 13018, 'cat_armor_effectiveness.armor_eff_elemental_electrical', '30'
    UNION ALL SELECT 13018, 'cat_armor_effectiveness.armor_eff_energy', '30'
    UNION ALL SELECT 13018, 'cat_armor_effectiveness.armor_eff_kinetic', '30'
    UNION ALL SELECT 13018, 'res_meat', 'Carnivore Meat'
    UNION ALL SELECT 13018, 'creature_meat_qty', '81'
    UNION ALL SELECT 13018, 'res_hide', 'Leathery Hide'
    UNION ALL SELECT 13018, 'creature_hide_qty', '81'
    UNION ALL SELECT 13018, 'res_bone', 'Animal Bone'
    UNION ALL SELECT 13018, 'creature_bone_qty', '81'
    UNION ALL SELECT 13018, 'stalking', '1'
    UNION ALL SELECT 13019, 'creature_health', '9900'
    UNION ALL SELECT 13019, 'creature_action', '9900'
    UNION ALL SELECT 13019, 'creature_mind', '9900'
    UNION ALL SELECT 13019, 'creature_constitution', '9900'
    UNION ALL SELECT 13019, 'creature_focus', '9900'
    UNION ALL SELECT 13019, 'creature_quickness', '9900'
    UNION ALL SELECT 13019, 'creature_stamina', '9900'
    UNION ALL SELECT 13019, 'creature_strength', '9900'
    UNION ALL SELECT 13019, 'creature_willpower', '9900'
    UNION ALL SELECT 13019, 'creature_ham_min', '8900'
    UNION ALL SELECT 13019, 'creature_ham_max', '10900'
    UNION ALL SELECT 13019, 'creature_is_roaming', '0'
    UNION ALL SELECT 13019, 'creature_is_aggressive', '1'
    UNION ALL SELECT 13019, 'creature_damage_min', '325'
    UNION ALL SELECT 13019, 'creature_damage_max', '360'
    UNION ALL SELECT 13019, 'creature_tohit', '42'
    UNION ALL SELECT 13019, 'creature_xp', '6839'
    UNION ALL SELECT 13019, 'creature_social_group', 'Mountain Squill'
    UNION ALL SELECT 13019, 'creature_group_assist', '1'
    UNION ALL SELECT 13019, 'Pack', '1'
    UNION ALL SELECT 13019, 'creature_attack_range', '16'
    UNION ALL SELECT 13019, 'spec_atk_1', 'Intimidation Attack'
    UNION ALL SELECT 13019, 'spec_atk_2', 'Knockdown Attack'
    UNION ALL SELECT 13019, 'cat_armor_effectiveness.armor_eff_elemental_acid', '25'
    UNION ALL SELECT 13019, 'cat_armor_effectiveness.armor_eff_blast', '25'
    UNION ALL SELECT 13019, 'cat_armor_effectiveness.armor_eff_elemental_cold', '25'
    UNION ALL SELECT 13019, 'cat_armor_effectiveness.armor_eff_elemental_electrical', '25'
    UNION ALL SELECT 13019, 'cat_armor_special_protection.armor_eff_energy', '60'
    UNION ALL SELECT 13019, 'cat_armor_special_protection.armor_eff_kinetic', '60'
    UNION ALL SELECT 13019, 'res_meat', 'Carnivore Meat'
    UNION ALL SELECT 13019, 'creature_meat_qty', '103'
    UNION ALL SELECT 13019, 'res_hide', 'Leathery Hide'
    UNION ALL SELECT 13019, 'creature_hide_qty', '103'
    UNION ALL SELECT 13019, 'res_bone', 'Animal Bone'
    UNION ALL SELECT 13019, 'creature_bone_qty', '103'
    UNION ALL SELECT 13020, 'creature_health', '10300'
    UNION ALL SELECT 13020, 'creature_action', '10300'
    UNION ALL SELECT 13020, 'creature_mind', '10300'
    UNION ALL SELECT 13020, 'creature_constitution', '10300'
    UNION ALL SELECT 13020, 'creature_focus', '10300'
    UNION ALL SELECT 13020, 'creature_quickness', '10300'
    UNION ALL SELECT 13020, 'creature_stamina', '10300'
    UNION ALL SELECT 13020, 'creature_strength', '10300'
    UNION ALL SELECT 13020, 'creature_willpower', '10300'
    UNION ALL SELECT 13020, 'creature_ham_min', '9300'
    UNION ALL SELECT 13020, 'creature_ham_max', '11300'
    UNION ALL SELECT 13020, 'creature_is_roaming', '0'
    UNION ALL SELECT 13020, 'creature_is_aggressive', '1'
    UNION ALL SELECT 13020, 'creature_damage_min', '420'
    UNION ALL SELECT 13020, 'creature_damage_max', '550'
    UNION ALL SELECT 13020, 'creature_tohit', '50'
    UNION ALL SELECT 13020, 'creature_xp', '9955'
    UNION ALL SELECT 13020, 'creature_social_group', 'Mountain Squill'
    UNION ALL SELECT 13020, 'creature_group_assist', '1'
    UNION ALL SELECT 13020, 'Pack', '1'
    UNION ALL SELECT 13020, 'creature_attack_range', '16'
    UNION ALL SELECT 13020, 'spec_atk_1', 'Mild Disease Attack'
    UNION ALL SELECT 13020, 'spec_atk_2', 'Stun Attack'
    UNION ALL SELECT 13020, 'cat_armor_effectiveness.armor_eff_elemental_acid', '5'
    UNION ALL SELECT 13020, 'cat_armor_effectiveness.armor_eff_elemental_electrical', '5'
    UNION ALL SELECT 13020, 'cat_armor_effectiveness.armor_eff_energy', '5'
    UNION ALL SELECT 13020, 'cat_armor_effectiveness.armor_eff_elemental_heat', '5'
    UNION ALL SELECT 13020, 'cat_armor_effectiveness.armor_eff_kinetic', '5'
    UNION ALL SELECT 13020, 'cat_armor_effectiveness.armor_eff_stun', '5'
    UNION ALL SELECT 13020, 'cat_armor_special_protection.armor_eff_blast', '10'
    UNION ALL SELECT 13020, 'cat_armor_special_protection.armor_eff_elemental_cold', '100'
    UNION ALL SELECT 13020, 'res_meat', 'Carnivore Meat'
    UNION ALL SELECT 13020, 'creature_meat_qty', '143'
    UNION ALL SELECT 13020, 'res_hide', 'Leathery Hide'
    UNION ALL SELECT 13020, 'creature_hide_qty', '143'
    UNION ALL SELECT 13020, 'res_bone', 'Animal Bone'
    UNION ALL SELECT 13020, 'creature_bone_qty', '143'
    UNION ALL SELECT 13020, 'killer', '1'
    UNION ALL SELECT 13020, 'stalking', '1'
    UNION ALL SELECT 13021, 'creature_health', '3000'
    UNION ALL SELECT 13021, 'creature_action', '3000'
    UNION ALL SELECT 13021, 'creature_mind', '3000'
    UNION ALL SELECT 13021, 'creature_constitution', '3000'
    UNION ALL SELECT 13021, 'creature_focus', '3000'
    UNION ALL SELECT 13021, 'creature_quickness', '3000'
    UNION ALL SELECT 13021, 'creature_stamina', '3000'
    UNION ALL SELECT 13021, 'creature_strength', '3000'
    UNION ALL SELECT 13021, 'creature_willpower', '3000'
    UNION ALL SELECT 13021, 'creature_ham_min', '2700'
    UNION ALL SELECT 13021, 'creature_ham_max', '3300'
    UNION ALL SELECT 13021, 'creature_is_roaming', '0'
    UNION ALL SELECT 13021, 'creature_is_aggressive', '1'
    UNION ALL SELECT 13021, 'creature_damage_min', '150'
    UNION ALL SELECT 13021, 'creature_damage_max', '160'
    UNION ALL SELECT 13021, 'creature_tohit', '40'
    UNION ALL SELECT 13021, 'creature_xp', '1355'
    UNION ALL SELECT 13021, 'creature_social_group', 'Sennex'
    UNION ALL SELECT 13021, 'creature_group_assist', '1'
    UNION ALL SELECT 13021, 'Pack', '1'
    UNION ALL SELECT 13021, 'creature_weapon', 'object/weapon/ranged/pistol/shared_pistol_dl44.iff'
    UNION ALL SELECT 13021, 'creature_damage_max_range', '50'
    UNION ALL SELECT 13021, 'creature_humanoid', '1'
    UNION ALL SELECT 13021, 'creature_attack_range', '16'
    UNION ALL SELECT 13021, 'killer', '1'
    UNION ALL SELECT 13022, 'creature_health', '4000'
    UNION ALL SELECT 13022, 'creature_action', '4000'
    UNION ALL SELECT 13022, 'creature_mind', '4000'
    UNION ALL SELECT 13022, 'creature_constitution', '4000'
    UNION ALL SELECT 13022, 'creature_focus', '4000'
    UNION ALL SELECT 13022, 'creature_quickness', '4000'
    UNION ALL SELECT 13022, 'creature_stamina', '4000'
    UNION ALL SELECT 13022, 'creature_strength', '4000'
    UNION ALL SELECT 13022, 'creature_willpower', '4000'
    UNION ALL SELECT 13022, 'creature_ham_min', '3600'
    UNION ALL SELECT 13022, 'creature_ham_max', '4400'
    UNION ALL SELECT 13022, 'creature_is_roaming', '0'
    UNION ALL SELECT 13022, 'creature_is_aggressive', '1'
    UNION ALL SELECT 13022, 'creature_damage_min', '170'
    UNION ALL SELECT 13022, 'creature_damage_max', '180'
    UNION ALL SELECT 13022, 'creature_tohit', '40'
    UNION ALL SELECT 13022, 'creature_xp', '1659'
    UNION ALL SELECT 13022, 'creature_social_group', 'Sennex'
    UNION ALL SELECT 13022, 'creature_group_assist', '1'
    UNION ALL SELECT 13022, 'Pack', '1'
    UNION ALL SELECT 13022, 'creature_weapon', 'object/weapon/ranged/carbine/shared_carbine_dh17.iff'
    UNION ALL SELECT 13022, 'creature_damage_max_range', '50'
    UNION ALL SELECT 13022, 'creature_humanoid', '1'
    UNION ALL SELECT 13022, 'creature_attack_range', '16'
    UNION ALL SELECT 13022, 'killer', '1'
    UNION ALL SELECT 13023, 'creature_health', '5000'
    UNION ALL SELECT 13023, 'creature_action', '5000'
    UNION ALL SELECT 13023, 'creature_mind', '5000'
    UNION ALL SELECT 13023, 'creature_constitution', '5000'
    UNION ALL SELECT 13023, 'creature_focus', '5000'
    UNION ALL SELECT 13023, 'creature_quickness', '5000'
    UNION ALL SELECT 13023, 'creature_stamina', '5000'
    UNION ALL SELECT 13023, 'creature_strength', '5000'
    UNION ALL SELECT 13023, 'creature_willpower', '5000'
    UNION ALL SELECT 13023, 'creature_ham_min', '4500'
    UNION ALL SELECT 13023, 'creature_ham_max', '5500'
    UNION ALL SELECT 13023, 'creature_is_roaming', '0'
    UNION ALL SELECT 13023, 'creature_is_aggressive', '1'
    UNION ALL SELECT 13023, 'creature_damage_min', '190'
    UNION ALL SELECT 13023, 'creature_damage_max', '200'
    UNION ALL SELECT 13023, 'creature_tohit', '40'
    UNION ALL SELECT 13023, 'creature_xp', '1997'
    UNION ALL SELECT 13023, 'creature_social_group', 'Sennex'
    UNION ALL SELECT 13023, 'creature_group_assist', '1'
    UNION ALL SELECT 13023, 'Pack', '1'
    UNION ALL SELECT 13023, 'creature_weapon', 'object/weapon/ranged/carbine/shared_carbine_dh17.iff'
    UNION ALL SELECT 13023, 'creature_damage_max_range', '50'
    UNION ALL SELECT 13023, 'creature_humanoid', '1'
    UNION ALL SELECT 13023, 'creature_attack_range', '16'
    UNION ALL SELECT 13023, 'killer', '1'
    UNION ALL SELECT 13024, 'creature_health', '6000'
    UNION ALL SELECT 13024, 'creature_action', '6000'
    UNION ALL SELECT 13024, 'creature_mind', '6000'
    UNION ALL SELECT 13024, 'creature_constitution', '6000'
    UNION ALL SELECT 13024, 'creature_focus', '6000'
    UNION ALL SELECT 13024, 'creature_quickness', '6000'
    UNION ALL SELECT 13024, 'creature_stamina', '6000'
    UNION ALL SELECT 13024, 'creature_strength', '6000'
    UNION ALL SELECT 13024, 'creature_willpower', '6000'
    UNION ALL SELECT 13024, 'creature_ham_min', '5400'
    UNION ALL SELECT 13024, 'creature_ham_max', '6600'
    UNION ALL SELECT 13024, 'creature_is_roaming', '0'
    UNION ALL SELECT 13024, 'creature_is_aggressive', '1'
    UNION ALL SELECT 13024, 'creature_damage_min', '210'
    UNION ALL SELECT 13024, 'creature_damage_max', '220'
    UNION ALL SELECT 13024, 'creature_tohit', '40'
    UNION ALL SELECT 13024, 'creature_xp', '2370'
    UNION ALL SELECT 13024, 'creature_social_group', 'Sennex'
    UNION ALL SELECT 13024, 'creature_group_assist', '1'
    UNION ALL SELECT 13024, 'Pack', '1'
    UNION ALL SELECT 13024, 'creature_weapon', 'object/weapon/ranged/rifle/shared_rifle_t21.iff'
    UNION ALL SELECT 13024, 'creature_damage_max_range', '64'
    UNION ALL SELECT 13024, 'creature_humanoid', '1'
    UNION ALL SELECT 13024, 'creature_attack_range', '16'
    UNION ALL SELECT 13024, 'killer', '1'
    UNION ALL SELECT 13025, 'creature_health', '7200'
    UNION ALL SELECT 13025, 'creature_action', '7200'
    UNION ALL SELECT 13025, 'creature_mind', '7200'
    UNION ALL SELECT 13025, 'creature_constitution', '7200'
    UNION ALL SELECT 13025, 'creature_focus', '7200'
    UNION ALL SELECT 13025, 'creature_quickness', '7200'
    UNION ALL SELECT 13025, 'creature_stamina', '7200'
    UNION ALL SELECT 13025, 'creature_strength', '7200'
    UNION ALL SELECT 13025, 'creature_willpower', '7200'
    UNION ALL SELECT 13025, 'creature_ham_min', '6500'
    UNION ALL SELECT 13025, 'creature_ham_max', '7900'
    UNION ALL SELECT 13025, 'creature_is_roaming', '0'
    UNION ALL SELECT 13025, 'creature_is_aggressive', '1'
    UNION ALL SELECT 13025, 'creature_damage_min', '240'
    UNION ALL SELECT 13025, 'creature_damage_max', '250'
    UNION ALL SELECT 13025, 'creature_tohit', '40'
    UNION ALL SELECT 13025, 'creature_xp', '3223'
    UNION ALL SELECT 13025, 'creature_social_group', 'Sennex'
    UNION ALL SELECT 13025, 'creature_group_assist', '1'
    UNION ALL SELECT 13025, 'Pack', '1'
    UNION ALL SELECT 13025, 'creature_weapon', 'object/weapon/ranged/carbine/shared_carbine_dh17.iff'
    UNION ALL SELECT 13025, 'creature_damage_max_range', '50'
    UNION ALL SELECT 13025, 'creature_humanoid', '1'
    UNION ALL SELECT 13025, 'creature_attack_range', '16'
    UNION ALL SELECT 13025, 'killer', '1'
    UNION ALL SELECT 13026, 'creature_health', '8200'
    UNION ALL SELECT 13026, 'creature_action', '8200'
    UNION ALL SELECT 13026, 'creature_mind', '8200'
    UNION ALL SELECT 13026, 'creature_constitution', '8200'
    UNION ALL SELECT 13026, 'creature_focus', '8200'
    UNION ALL SELECT 13026, 'creature_quickness', '8200'
    UNION ALL SELECT 13026, 'creature_stamina', '8200'
    UNION ALL SELECT 13026, 'creature_strength', '8200'
    UNION ALL SELECT 13026, 'creature_willpower', '8200'
    UNION ALL SELECT 13026, 'creature_ham_min', '7400'
    UNION ALL SELECT 13026, 'creature_ham_max', '9000'
    UNION ALL SELECT 13026, 'creature_is_roaming', '0'
    UNION ALL SELECT 13026, 'creature_is_aggressive', '1'
    UNION ALL SELECT 13026, 'creature_damage_min', '280'
    UNION ALL SELECT 13026, 'creature_damage_max', '290'
    UNION ALL SELECT 13026, 'creature_tohit', '40'
    UNION ALL SELECT 13026, 'creature_xp', '4169'
    UNION ALL SELECT 13026, 'creature_social_group', 'Sennex'
    UNION ALL SELECT 13026, 'creature_group_assist', '1'
    UNION ALL SELECT 13026, 'Pack', '1'
    UNION ALL SELECT 13026, 'creature_weapon', 'object/weapon/ranged/pistol/shared_pistol_dl44.iff'
    UNION ALL SELECT 13026, 'creature_damage_max_range', '50'
    UNION ALL SELECT 13026, 'creature_humanoid', '1'
    UNION ALL SELECT 13026, 'creature_attack_range', '16'
    UNION ALL SELECT 13026, 'killer', '1'
  ) v INNER JOIN attributes a ON (a.name = v.name);

-- the cave's beetles are rock beetles that see no further than its walls
INSERT IGNORE INTO non_persistent_npc_attributes (npc_id, attribute_id, value, `order`)
  SELECT 13027, v.attribute_id, IF(a.name = 'creature_is_aggressive', '1', v.value), v.`order` FROM non_persistent_npc_attributes v INNER JOIN attributes a ON (a.id = v.attribute_id)
   WHERE v.npc_id = 5022
  UNION ALL SELECT 13027, a.id, '16', 0 FROM attributes a WHERE a.name = 'creature_attack_range';

-- things: none of them can be given away
INSERT IGNORE INTO item_types (id, object_string, stf_name, stf_file, stf_detail_name, stf_detail_file, bazaar_category, equipSlots, equipRestrictions, complete, b_isSitable, container) VALUES
  (5001, 'object/tangible/loot/quest/hero_of_tatooine/shared_squill_skull.iff', 'squill_skull', 'item_n', 'squill_skull', 'item_d', 8205, '0', 0, 'No', 0, 0),
  (5002, 'object/tangible/item/quest/hero_of_tatooine/shared_explosives.iff', 'hero_of_tatooine_explosives', 'quest_item_n', 'hero_of_tatooine_explosives', 'quest_item_d', 8205, '0', 0, 'No', 0, 0),
  (5003, 'object/tangible/loot/quest/hero_of_tatooine/shared_mark_altruism.iff', 'hero_of_tatooine_mark_altruism', 'quest_item_n', 'hero_of_tatooine_mark_altruism', 'quest_item_d', 8205, '0', 0, 'No', 0, 0),
  (5004, 'object/tangible/loot/quest/hero_of_tatooine/shared_mark_courage.iff', 'hero_of_tatooine_mark_courage', 'quest_item_n', 'hero_of_tatooine_mark_courage', 'quest_item_d', 8205, '0', 0, 'No', 0, 0),
  (5005, 'object/tangible/loot/quest/hero_of_tatooine/shared_mark_honor.iff', 'hero_of_tatooine_mark_honor', 'quest_item_n', 'hero_of_tatooine_mark_honor', 'quest_item_d', 8205, '0', 0, 'No', 0, 0),
  (5006, 'object/tangible/loot/quest/hero_of_tatooine/shared_mark_intellect.iff', 'hero_of_tatooine_mark_intellect', 'quest_item_n', 'hero_of_tatooine_mark_intellect', 'quest_item_d', 8205, '0', 0, 'No', 0, 0);

INSERT IGNORE INTO item_family_attribute_defaults (family_id, item_type_id, attribute_id, attribute_value, attribute_value_max, attribute_order, attribute_type)
  SELECT v.family, v.type, a.id, v.value, '', v.place, 0 FROM (
    SELECT 9 AS family, 5001 AS type, 'volume' AS name, '1' AS value, 3 AS place
    UNION ALL SELECT 9, 5002, 'volume', '1', 3
    UNION ALL SELECT 9, 5003, 'volume', '1', 3
    UNION ALL SELECT 9, 5004, 'volume', '1', 3
    UNION ALL SELECT 9, 5005, 'volume', '1', 3
    UNION ALL SELECT 9, 5006, 'volume', '1', 3
    UNION ALL SELECT 9, 5001, 'no_trade', '1', 0
    UNION ALL SELECT 9, 5002, 'no_trade', '1', 0
    UNION ALL SELECT 9, 5003, 'no_trade', '1', 0
    UNION ALL SELECT 9, 5004, 'no_trade', '1', 0
    UNION ALL SELECT 9, 5005, 'no_trade', '1', 0
    UNION ALL SELECT 9, 5006, 'no_trade', '1', 0
    UNION ALL SELECT 7, 1135, 'no_trade', '1', 0
    UNION ALL SELECT 7, 1135, 'counter_uses_remaining', '50', 10
    UNION ALL SELECT 7, 1135, 'restore_ready', '0', 0
    UNION ALL SELECT 7, 1135, 'no_wear', '1', 0
  ) v INNER JOIN attributes a ON (a.name = v.name);

-- the talks. Their pages are found by their place: no number may be missing
INSERT IGNORE INTO conversation_event_types (id, description) VALUES
  (101, 'hero of Tatooine: Task'),
  (102, 'hero of Tatooine: Skull'),
  (103, 'hero of Tatooine: Hero'),
  (104, 'hero of Tatooine: Owed'),
  (105, 'hero of Tatooine: Pay'),
  (106, 'hero of Tatooine: TooPoor'),
  (107, 'hero of Tatooine: Rescue'),
  (108, 'hero of Tatooine: CaveAgain'),
  (109, 'hero of Tatooine: GiveUp'),
  (110, 'hero of Tatooine: Follow'),
  (111, 'hero of Tatooine: Wait'),
  (112, 'hero of Tatooine: Help'),
  (113, 'hero of Tatooine: NoHelp'),
  (114, 'hero of Tatooine: KnowsIt'),
  (115, 'hero of Tatooine: Equipment'),
  (116, 'hero of Tatooine: Others'),
  (117, 'hero of Tatooine: Bye'),
  (118, 'hero of Tatooine: Pirates'),
  (119, 'hero of Tatooine: Fight'),
  (120, 'hero of Tatooine: Watch'),
  (121, 'hero of Tatooine: Tell'),
  (122, 'hero of Tatooine: Distract'),
  (123, 'hero of Tatooine: PrisonersYes'),
  (124, 'hero of Tatooine: PrisonersNo');

INSERT IGNORE INTO conversations (id, description) VALUES
  (201, 'Hero of Tatooine: the hermit'),
  (202, 'Hero of Tatooine: the moisture farmer'),
  (203, 'Hero of Tatooine: the farmer''s wife'),
  (204, 'Hero of Tatooine: the bounty hunter'),
  (205, 'Hero of Tatooine: the smugglers'),
  (206, 'Hero of Tatooine: the pirate leader'),
  (207, 'Hero of Tatooine: the rancher''s wife'),
  (208, 'Hero of Tatooine: the intercom');

INSERT IGNORE INTO conversation_options (id, customText, stf_file, stf_variable, event, pageLink) VALUES
  (6001, NULL, 'conversation/quest_hero_of_tatooine_hermit', 's_1bb7b1eb', 0, 2),
  (6002, NULL, 'conversation/quest_hero_of_tatooine_hermit', 's_e9bd97f9', 0, 3),
  (6003, NULL, 'conversation/quest_hero_of_tatooine_hermit', 's_2d0b6a', 0, 4),
  (6004, NULL, 'conversation/quest_hero_of_tatooine_hermit', 's_2d0b6a', 0, 4),
  (6005, NULL, 'conversation/quest_hero_of_tatooine_hermit', 's_f297414', 0, 5),
  (6006, NULL, 'conversation/quest_hero_of_tatooine_hermit', 's_8bfb7334', 0, 6),
  (6007, NULL, 'conversation/quest_hero_of_tatooine_hermit', 's_55937d94', 0, 7),
  (6008, NULL, 'conversation/quest_hero_of_tatooine_hermit', 's_7abf0913', 0, 8),
  (6009, NULL, 'conversation/quest_hero_of_tatooine_hermit', 's_8ecd39ce', 0, 9),
  (6010, NULL, 'conversation/quest_hero_of_tatooine_hermit', 's_66270434', 0, 10),
  (6011, NULL, 'conversation/quest_hero_of_tatooine_hermit', 's_8ecd39ce', 0, 9),
  (6012, NULL, 'conversation/quest_hero_of_tatooine_hermit', 's_7abf0913', 0, 8),
  (6013, NULL, 'conversation/quest_hero_of_tatooine_hermit', 's_9b634554', 0, 10),
  (6014, NULL, 'conversation/quest_hero_of_tatooine_hermit', 's_9b634554', 0, 11),
  (6015, NULL, 'conversation/quest_hero_of_tatooine_hermit', 's_da196589', 0, 13),
  (6016, NULL, 'conversation/quest_hero_of_tatooine_hermit', 's_d111fbf4', 101, 12),
  (6017, NULL, 'conversation/quest_hero_of_tatooine_hermit', 's_da196589', 0, 13),
  (6018, NULL, 'conversation/quest_hero_of_tatooine_hermit', 's_af540d0', 102, 16),
  (6019, NULL, 'conversation/quest_hero_of_tatooine_hermit', 's_cc62685c', 0, 15),
  (6020, NULL, 'conversation/quest_hero_of_tatooine_hermit', 's_da196589', 0, 13),
  (6021, NULL, 'conversation/quest_hero_of_tatooine_hermit', 's_d111fbf4', 0, 12),
  (6022, NULL, 'conversation/quest_hero_of_tatooine_hermit', 's_669b88aa', 0, 17),
  (6023, NULL, 'conversation/quest_hero_of_tatooine_hermit', 's_50c6e23d', 0, 18),
  (6024, NULL, 'conversation/quest_hero_of_tatooine_hermit', 's_920f731c', 0, 19),
  (6025, NULL, 'conversation/quest_hero_of_tatooine_hermit', 's_cb535214', 0, 20),
  (6026, NULL, 'conversation/quest_hero_of_tatooine_hermit', 's_cbb8634f', 0, 21),
  (6027, NULL, 'conversation/quest_hero_of_tatooine_hermit', 's_d86dc24', 0, 22),
  (6028, NULL, 'conversation/quest_hero_of_tatooine_hermit', 's_503d468c', 0, 23),
  (6029, NULL, 'conversation/quest_hero_of_tatooine_hermit', 's_d86dc24', 0, 22),
  (6030, NULL, 'conversation/quest_hero_of_tatooine_hermit', 's_503d468c', 0, 23),
  (6031, NULL, 'conversation/quest_hero_of_tatooine_hermit', 's_cf3b7067', 0, 22),
  (6032, NULL, 'conversation/quest_hero_of_tatooine_hermit', 's_1bb3475f', 0, 23),
  (6033, NULL, 'conversation/quest_hero_of_tatooine_hermit', 's_da196589', 0, 13),
  (6034, NULL, 'conversation/quest_hero_of_tatooine_hermit', 's_48bfa35f', 103, 26),
  (6035, NULL, 'conversation/quest_hero_of_tatooine_hermit', 's_da196589', 0, 13),
  (6036, NULL, 'conversation/quest_hero_of_tatooine_hermit', 's_b9b27823', 104, 29),
  (6037, NULL, 'conversation/quest_hero_of_tatooine_hermit', 's_cfb883ed', 0, 32),
  (6038, NULL, 'conversation/quest_hero_of_tatooine_hermit', 's_cd2c070a', 0, 32),
  (6039, NULL, 'conversation/quest_hero_of_tatooine_farmer', 's_17089ea4', 0, 3),
  (6040, NULL, 'conversation/quest_hero_of_tatooine_farmer', 's_7c31a6a3', 108, 4),
  (6041, NULL, 'conversation/quest_hero_of_tatooine_farmer', 's_2fdb8fbd', 109, 5),
  (6042, NULL, 'conversation/quest_hero_of_tatooine_farmer', 's_fb52d10a', 0, 6),
  (6043, NULL, 'conversation/quest_hero_of_tatooine_farmer', 's_9e0bb613', 0, 10),
  (6044, NULL, 'conversation/quest_hero_of_tatooine_farmer', 's_ba7f35a5', 0, 10),
  (6045, NULL, 'conversation/quest_hero_of_tatooine_farmer', 's_cdbae137', 0, 5),
  (6046, NULL, 'conversation/quest_hero_of_tatooine_farmer', 's_28fe80fc', 0, 11),
  (6047, NULL, 'conversation/quest_hero_of_tatooine_farmer', 's_9930ca3d', 0, 12),
  (6048, NULL, 'conversation/quest_hero_of_tatooine_farmer', 's_b7068b53', 0, 13),
  (6049, NULL, 'conversation/quest_hero_of_tatooine_farmer', 's_c4fbf8c5', 0, 14),
  (6050, NULL, 'conversation/quest_hero_of_tatooine_farmer', 's_ca776e30', 0, 16),
  (6051, NULL, 'conversation/quest_hero_of_tatooine_farmer', 's_46d3276e', 0, 5),
  (6052, NULL, 'conversation/quest_hero_of_tatooine_farmer', 's_53fb3746', 0, 17),
  (6053, NULL, 'conversation/quest_hero_of_tatooine_farmer', 's_9930ca3d', 0, 12),
  (6054, NULL, 'conversation/quest_hero_of_tatooine_farmer', 's_c6144200', 0, 13),
  (6055, NULL, 'conversation/quest_hero_of_tatooine_farmer', 's_f4a9d6e8', 0, 14),
  (6056, NULL, 'conversation/quest_hero_of_tatooine_farmer', 's_cf9c96f0', 0, 15),
  (6057, NULL, 'conversation/quest_hero_of_tatooine_farmer', 's_c1d778b6', 0, 18),
  (6058, NULL, 'conversation/quest_hero_of_tatooine_farmer', 's_c6144200', 0, 13),
  (6059, NULL, 'conversation/quest_hero_of_tatooine_farmer', 's_f4a9d6e8', 0, 14),
  (6060, NULL, 'conversation/quest_hero_of_tatooine_farmer', 's_cf9c96f0', 0, 15),
  (6061, NULL, 'conversation/quest_hero_of_tatooine_farmer', 's_b658a801', 0, 5),
  (6062, NULL, 'conversation/quest_hero_of_tatooine_farmer', 's_f7d18c26', 0, 14),
  (6063, NULL, 'conversation/quest_hero_of_tatooine_farmer', 's_a6faa65a', 0, 12),
  (6064, NULL, 'conversation/quest_hero_of_tatooine_farmer', 's_cf9c96f0', 0, 15),
  (6065, NULL, 'conversation/quest_hero_of_tatooine_farmer', 's_b658a801', 0, 5),
  (6066, NULL, 'conversation/quest_hero_of_tatooine_farmer', 's_12d39d30', 0, 13),
  (6067, NULL, 'conversation/quest_hero_of_tatooine_farmer', 's_a6faa65a', 0, 12),
  (6068, NULL, 'conversation/quest_hero_of_tatooine_farmer', 's_cf9c96f0', 0, 15),
  (6069, NULL, 'conversation/quest_hero_of_tatooine_farmer', 's_b658a801', 0, 5),
  (6070, NULL, 'conversation/quest_hero_of_tatooine_farmer', 's_c1d778b6', 0, 18),
  (6071, NULL, 'conversation/quest_hero_of_tatooine_farmer', 's_2f051629', 0, 20),
  (6072, NULL, 'conversation/quest_hero_of_tatooine_farmer', 's_4b28f5f9', 0, 5),
  (6073, NULL, 'conversation/quest_hero_of_tatooine_farmer', 's_9930ca3d', 0, 12),
  (6074, NULL, 'conversation/quest_hero_of_tatooine_farmer', 's_c6144200', 0, 13),
  (6075, NULL, 'conversation/quest_hero_of_tatooine_farmer', 's_f4a9d6e8', 0, 14),
  (6076, NULL, 'conversation/quest_hero_of_tatooine_farmer', 's_cf9c96f0', 0, 15),
  (6077, NULL, 'conversation/quest_hero_of_tatooine_farmer', 's_5cdaed70', 105, 19),
  (6078, NULL, 'conversation/quest_hero_of_tatooine_farmer', 's_2e1d6626', 106, 21),
  (6079, NULL, 'conversation/quest_hero_of_tatooine_farmer', 's_d5adc7c6', 0, 20),
  (6080, NULL, 'conversation/quest_hero_of_tatooine_farmer', 's_53686a92', 107, 22),
  (6081, NULL, 'conversation/quest_hero_of_tatooine_farmer', 's_c5196416', 0, 5),
  (6082, NULL, 'conversation/quest_hero_of_tatooine_farmer', 's_2f051629', 0, 20),
  (6083, NULL, 'conversation/quest_hero_of_tatooine_farmer', 's_fb52d10a', 0, 6),
  (6084, NULL, 'conversation/quest_hero_of_tatooine_mother', 's_d28e075c', 0, 2),
  (6085, NULL, 'conversation/quest_hero_of_tatooine_mother', 's_9fe4df0a', 0, 3),
  (6086, NULL, 'conversation/quest_hero_of_tatooine_mother', 's_8beec89f', 110, 5),
  (6087, NULL, 'conversation/quest_hero_of_tatooine_mother', 's_7d25e81f', 111, 6),
  (6088, NULL, 'conversation/quest_hero_of_tatooine_mother', 's_8de4e85c', 0, 2),
  (6089, NULL, 'conversation/quest_hero_of_tatooine_mother', 's_9fe4df0a', 0, 4),
  (6090, NULL, 'conversation/quest_hero_of_tatooine_mother', 's_8de4e85c', 0, 2),
  (6091, NULL, 'conversation/quest_hero_of_tatooine_mother', 's_5e328776', 110, 5),
  (6092, NULL, 'conversation/quest_hero_of_tatooine_mother', 's_7d25e81f', 111, 6),
  (6093, NULL, 'conversation/quest_hero_of_tatooine_mother', 's_da196589', 0, 9),
  (6094, NULL, 'conversation/quest_hero_of_tatooine_bounty_hunter', 's_1b0651f8', 114, 5),
  (6095, NULL, 'conversation/quest_hero_of_tatooine_bounty_hunter', 's_69cdbab1', 0, 4),
  (6096, NULL, 'conversation/quest_hero_of_tatooine_bounty_hunter', 's_5e244342', 113, 6),
  (6097, NULL, 'conversation/quest_hero_of_tatooine_bounty_hunter', 's_775eed34', 0, 9),
  (6098, NULL, 'conversation/quest_hero_of_tatooine_bounty_hunter', 's_b8f4813d', 0, 10),
  (6099, NULL, 'conversation/quest_hero_of_tatooine_bounty_hunter', 's_12afde00', 0, 11),
  (6100, NULL, 'conversation/quest_hero_of_tatooine_bounty_hunter', 's_3769e5f8', 0, 21),
  (6101, NULL, 'conversation/quest_hero_of_tatooine_bounty_hunter', 's_d3412303', 0, 13),
  (6102, NULL, 'conversation/quest_hero_of_tatooine_bounty_hunter', 's_a49ad86c', 0, 12),
  (6103, NULL, 'conversation/quest_hero_of_tatooine_bounty_hunter', 's_d3412303', 0, 13),
  (6104, NULL, 'conversation/quest_hero_of_tatooine_bounty_hunter', 's_5fdaa4bb', 0, 12),
  (6105, NULL, 'conversation/quest_hero_of_tatooine_bounty_hunter', 's_eaa5c299', 0, 14),
  (6106, NULL, 'conversation/quest_hero_of_tatooine_bounty_hunter', 's_df981c5e', 0, 15),
  (6107, NULL, 'conversation/quest_hero_of_tatooine_bounty_hunter', 's_922dd166', 0, 16),
  (6108, NULL, 'conversation/quest_hero_of_tatooine_bounty_hunter', 's_239b0909', 0, 12),
  (6109, NULL, 'conversation/quest_hero_of_tatooine_bounty_hunter', 's_df981c5e', 0, 15),
  (6110, NULL, 'conversation/quest_hero_of_tatooine_bounty_hunter', 's_922dd166', 0, 16),
  (6111, NULL, 'conversation/quest_hero_of_tatooine_bounty_hunter', 's_3ece0ca2', 0, 17),
  (6112, NULL, 'conversation/quest_hero_of_tatooine_bounty_hunter', 's_dd6f7e', 0, 12),
  (6113, NULL, 'conversation/quest_hero_of_tatooine_bounty_hunter', 's_1fa16fd3', 0, 18),
  (6114, NULL, 'conversation/quest_hero_of_tatooine_bounty_hunter', 's_dce437b6', 0, 19),
  (6115, NULL, 'conversation/quest_hero_of_tatooine_bounty_hunter', 's_239b0909', 0, 12),
  (6116, NULL, 'conversation/quest_hero_of_tatooine_bounty_hunter', 's_df981c5e', 0, 15),
  (6117, NULL, 'conversation/quest_hero_of_tatooine_bounty_hunter', 's_dce437b6', 0, 19),
  (6118, NULL, 'conversation/quest_hero_of_tatooine_bounty_hunter', 's_402e3e9a', 0, 12),
  (6119, NULL, 'conversation/quest_hero_of_tatooine_bounty_hunter', 's_dce437b6', 0, 19),
  (6120, NULL, 'conversation/quest_hero_of_tatooine_bounty_hunter', 's_7cf16bce', 0, 20),
  (6121, NULL, 'conversation/quest_hero_of_tatooine_bounty_hunter', 's_dce437b6', 0, 19),
  (6122, NULL, 'conversation/quest_hero_of_tatooine_bounty_hunter', 's_dd6f7e', 0, 12),
  (6123, NULL, 'conversation/quest_hero_of_tatooine_bounty_hunter', 's_47482ee2', 0, 22),
  (6124, NULL, 'conversation/quest_hero_of_tatooine_bounty_hunter', 's_7cf16bce', 0, 20),
  (6125, NULL, 'conversation/quest_hero_of_tatooine_bounty_hunter', 's_369a8bff', 112, 23),
  (6126, NULL, 'conversation/quest_hero_of_tatooine_bounty_hunter', 's_402e3e9a', 0, 12),
  (6127, NULL, 'quest/hero_of_tatooine/intellect_liar', 'response_0', 115, 13),
  (6128, NULL, 'quest/hero_of_tatooine/intellect_liar', 'response_1', 116, 25),
  (6129, NULL, 'quest/hero_of_tatooine/intellect_liar', 'response_2', 117, 43),
  (6130, NULL, 'conversation/quest_hero_of_tatooine_pirate_leader', 's_446af42e', 0, 2),
  (6131, NULL, 'conversation/quest_hero_of_tatooine_pirate_leader', 's_48566ef9', 0, 3),
  (6132, NULL, 'conversation/quest_hero_of_tatooine_pirate_leader', 's_a6c6f57b', 119, 6),
  (6133, NULL, 'conversation/quest_hero_of_tatooine_pirate_leader', 's_d57d668a', 118, 4),
  (6134, NULL, 'conversation/quest_hero_of_tatooine_pirate_leader', 's_abc7e09d', 119, 7),
  (6135, NULL, 'conversation/quest_hero_of_tatooine_pirate_leader', 's_446af42e', 0, 2),
  (6136, NULL, 'conversation/quest_hero_of_tatooine_pirate_leader', 's_34bde7db', 118, 5),
  (6137, NULL, 'conversation/quest_hero_of_tatooine_pirate_leader', 's_da25a2d9', 119, 8),
  (6138, NULL, 'conversation/quest_hero_of_tatooine_wife', 's_84ee73da', 0, 4),
  (6139, NULL, 'conversation/quest_hero_of_tatooine_wife', 's_e83ad536', 0, 5),
  (6140, NULL, 'conversation/quest_hero_of_tatooine_wife', 's_f6c25472', 0, 6),
  (6141, NULL, 'conversation/quest_hero_of_tatooine_wife', 's_210b4c5b', 120, 7),
  (6142, NULL, 'conversation/quest_hero_of_tatooine_wife', 's_c5a33502', 120, 7),
  (6143, NULL, 'conversation/quest_hero_of_tatooine_wife', 's_1ecfff90', 0, 8),
  (6144, NULL, 'conversation/quest_hero_of_tatooine_wife', 's_e45adc31', 0, 8),
  (6145, NULL, 'conversation/quest_hero_of_tatooine_wife', 's_37c0824f', 0, 10),
  (6146, NULL, 'conversation/quest_hero_of_tatooine_wife', 's_e83ad536', 0, 5),
  (6147, NULL, 'conversation/quest_hero_of_tatooine_wife', 's_ea1b59c', 121, 13),
  (6148, NULL, 'conversation/quest_hero_of_tatooine_wife', 's_f74cb815', 122, 14),
  (6149, NULL, 'conversation/quest_hero_of_tatooine_wife', 's_abec95a3', 122, 15),
  (6150, NULL, 'conversation/quest_hero_of_tatooine_box', 's_46ea9e29', 0, 2),
  (6151, NULL, 'conversation/quest_hero_of_tatooine_box', 's_46d11795', 0, 3),
  (6152, NULL, 'conversation/quest_hero_of_tatooine_box', 's_d22d9b89', 123, 4),
  (6153, NULL, 'conversation/quest_hero_of_tatooine_box', 's_19cc687c', 124, 5),
  (6154, NULL, 'conversation/quest_hero_of_tatooine_box', 's_46ea9e29', 0, 2),
  (6155, NULL, 'conversation/quest_hero_of_tatooine_box', 's_46d11795', 0, 7);

INSERT IGNORE INTO conversation_option_batches (id, option_id) VALUES
  (6001, 6001),
  (6002, 6002),
  (6002, 6003),
  (6004, 6004),
  (6005, 6005),
  (6006, 6006),
  (6006, 6007),
  (6008, 6008),
  (6008, 6009),
  (6010, 6010),
  (6010, 6011),
  (6012, 6012),
  (6012, 6013),
  (6014, 6014),
  (6014, 6015),
  (6016, 6016),
  (6016, 6017),
  (6018, 6018),
  (6018, 6019),
  (6018, 6020),
  (6021, 6021),
  (6022, 6022),
  (6022, 6023),
  (6022, 6024),
  (6022, 6025),
  (6022, 6026),
  (6022, 6027),
  (6028, 6028),
  (6028, 6029),
  (6030, 6030),
  (6030, 6031),
  (6032, 6032),
  (6032, 6033),
  (6034, 6034),
  (6034, 6035),
  (6036, 6036),
  (6037, 6037),
  (6037, 6038),
  (6039, 6039),
  (6039, 6040),
  (6039, 6041),
  (6042, 6042),
  (6043, 6043),
  (6043, 6044),
  (6043, 6045),
  (6046, 6046),
  (6046, 6047),
  (6046, 6048),
  (6046, 6049),
  (6046, 6050),
  (6046, 6051),
  (6052, 6052),
  (6052, 6053),
  (6052, 6054),
  (6052, 6055),
  (6052, 6056),
  (6057, 6057),
  (6057, 6058),
  (6057, 6059),
  (6057, 6060),
  (6057, 6061),
  (6062, 6062),
  (6062, 6063),
  (6062, 6064),
  (6062, 6065),
  (6066, 6066),
  (6066, 6067),
  (6066, 6068),
  (6066, 6069),
  (6070, 6070),
  (6070, 6071),
  (6070, 6072),
  (6073, 6073),
  (6073, 6074),
  (6073, 6075),
  (6073, 6076),
  (6077, 6077),
  (6077, 6078),
  (6077, 6079),
  (6080, 6080),
  (6080, 6081),
  (6082, 6082),
  (6082, 6083),
  (6084, 6084),
  (6084, 6085),
  (6086, 6086),
  (6086, 6087),
  (6088, 6088),
  (6088, 6089),
  (6090, 6090),
  (6091, 6091),
  (6091, 6092),
  (6091, 6093),
  (6094, 6094),
  (6094, 6095),
  (6094, 6096),
  (6097, 6097),
  (6097, 6098),
  (6097, 6099),
  (6097, 6100),
  (6101, 6101),
  (6101, 6102),
  (6103, 6103),
  (6103, 6104),
  (6105, 6105),
  (6105, 6106),
  (6105, 6107),
  (6105, 6108),
  (6109, 6109),
  (6109, 6110),
  (6109, 6111),
  (6109, 6112),
  (6113, 6113),
  (6113, 6114),
  (6113, 6115),
  (6116, 6116),
  (6116, 6117),
  (6116, 6118),
  (6119, 6119),
  (6119, 6120),
  (6121, 6121),
  (6121, 6122),
  (6123, 6123),
  (6123, 6124),
  (6125, 6125),
  (6125, 6126),
  (6127, 6127),
  (6127, 6128),
  (6127, 6129),
  (6130, 6130),
  (6130, 6131),
  (6130, 6132),
  (6133, 6133),
  (6133, 6134),
  (6135, 6135),
  (6135, 6136),
  (6135, 6137),
  (6138, 6138),
  (6138, 6139),
  (6138, 6140),
  (6141, 6141),
  (6141, 6142),
  (6141, 6143),
  (6141, 6144),
  (6145, 6145),
  (6145, 6146),
  (6147, 6147),
  (6147, 6148),
  (6149, 6149),
  (6150, 6150),
  (6150, 6151),
  (6152, 6152),
  (6152, 6153),
  (6154, 6154),
  (6154, 6155);

INSERT IGNORE INTO conversation_pages (conversation_id, page, customText, stfFile, stfVariable, option_batch, animation) VALUES
  (201, 1, '', 'conversation/quest_hero_of_tatooine_hermit', 's_48a263f0', 6001, 0),
  (201, 2, '', 'conversation/quest_hero_of_tatooine_hermit', 's_b2929fdf', 6002, 0),
  (201, 3, '', 'conversation/quest_hero_of_tatooine_hermit', 's_2a85c56b', 6004, 0),
  (201, 4, '', 'conversation/quest_hero_of_tatooine_hermit', 's_d2a7ff43', 6005, 0),
  (201, 5, '', 'conversation/quest_hero_of_tatooine_hermit', 's_d38cc2cb', 6006, 0),
  (201, 6, '', 'conversation/quest_hero_of_tatooine_hermit', 's_66fbfd08', 6008, 0),
  (201, 7, '', 'conversation/quest_hero_of_tatooine_hermit', 's_d22f1e74', 0, 0),
  (201, 8, '', 'conversation/quest_hero_of_tatooine_hermit', 's_342ec337', 6010, 0),
  (201, 9, '', 'conversation/quest_hero_of_tatooine_hermit', 's_6cd88f7f', 6012, 0),
  (201, 10, '', 'conversation/quest_hero_of_tatooine_hermit', 's_96a66dea', 6014, 0),
  (201, 11, '', 'conversation/quest_hero_of_tatooine_hermit', 's_4fcf6919', 6016, 0),
  (201, 12, '', 'conversation/quest_hero_of_tatooine_hermit', 's_599bebab', 0, 0),
  (201, 13, '', 'conversation/quest_hero_of_tatooine_hermit', 's_6441a2a6', 0, 0),
  (201, 14, '', 'conversation/quest_hero_of_tatooine_hermit', 's_2a82993c', 6018, 0),
  (201, 15, '', 'conversation/quest_hero_of_tatooine_hermit', 's_c6825098', 6021, 0),
  (201, 16, '', 'conversation/quest_hero_of_tatooine_hermit', 's_bbb8e096', 6022, 0),
  (201, 17, '', 'conversation/quest_hero_of_tatooine_hermit', 's_5e7d1e16', 6028, 0),
  (201, 18, '', 'conversation/quest_hero_of_tatooine_hermit', 's_856de06c', 6028, 0),
  (201, 19, '', 'conversation/quest_hero_of_tatooine_hermit', 's_f9a4e3e3', 6028, 0),
  (201, 20, '', 'conversation/quest_hero_of_tatooine_hermit', 's_96fd32c3', 6028, 0),
  (201, 21, '', 'conversation/quest_hero_of_tatooine_hermit', 's_1f8abb5f', 6030, 0),
  (201, 22, '', 'conversation/quest_hero_of_tatooine_hermit', 's_a5bd2f51', 0, 0),
  (201, 23, '', 'conversation/quest_hero_of_tatooine_hermit', 's_194db552', 6022, 0),
  (201, 24, '', 'conversation/quest_hero_of_tatooine_hermit', 's_f013aca1', 6032, 0),
  (201, 25, '', 'conversation/quest_hero_of_tatooine_hermit', 's_59283967', 6034, 0),
  (201, 26, '', 'conversation/quest_hero_of_tatooine_hermit', 's_579bac17', 0, 0),
  (201, 27, '', 'conversation/quest_hero_of_tatooine_hermit', 's_ab4620a6', 0, 0),
  (201, 28, '', 'conversation/quest_hero_of_tatooine_hermit', 's_63076377', 6036, 0),
  (201, 29, '', 'conversation/quest_hero_of_tatooine_hermit', 's_db6d4167', 0, 0),
  (201, 30, '', 'conversation/quest_hero_of_tatooine_hermit', 's_5ff9d2ec', 0, 0),
  (201, 31, '', 'conversation/quest_hero_of_tatooine_hermit', 's_7adceec5', 6037, 0),
  (201, 32, '', 'conversation/quest_hero_of_tatooine_hermit', 's_e0ab34b6', 0, 0),
  (202, 1, '', 'conversation/quest_hero_of_tatooine_farmer', 's_7f1f06ba', 0, 0),
  (202, 2, '', 'conversation/quest_hero_of_tatooine_farmer', 's_ab3e1351', 6039, 0),
  (202, 3, '', 'conversation/quest_hero_of_tatooine_farmer', 's_8c9c92a', 0, 0),
  (202, 4, '', 'conversation/quest_hero_of_tatooine_farmer', 's_916b0cc0', 0, 0),
  (202, 5, '', 'conversation/quest_hero_of_tatooine_farmer', 's_cadf41fb', 6042, 0),
  (202, 6, '', 'conversation/quest_hero_of_tatooine_farmer', 's_29e0b99d', 0, 0),
  (202, 7, '', 'conversation/quest_hero_of_tatooine_farmer', 's_22e3a3', 0, 0),
  (202, 8, '', 'conversation/quest_hero_of_tatooine_farmer', 's_da11deae', 0, 0),
  (202, 9, '', 'conversation/quest_hero_of_tatooine_farmer', 's_4de6ecbe', 6043, 0),
  (202, 10, '', 'conversation/quest_hero_of_tatooine_farmer', 's_91139d19', 6046, 0),
  (202, 11, '', 'conversation/quest_hero_of_tatooine_farmer', 's_f26c1a9', 6052, 0),
  (202, 12, '', 'conversation/quest_hero_of_tatooine_farmer', 's_bed5a497', 6057, 0),
  (202, 13, '', 'conversation/quest_hero_of_tatooine_farmer', 's_31e2a586', 6062, 0),
  (202, 14, '', 'conversation/quest_hero_of_tatooine_farmer', 's_b394e1eb', 6066, 0),
  (202, 15, '', 'conversation/quest_hero_of_tatooine_farmer', 's_5a04437', 6070, 0),
  (202, 16, '', 'conversation/quest_hero_of_tatooine_farmer', 's_7d7b9050', 6073, 0),
  (202, 17, '', 'conversation/quest_hero_of_tatooine_farmer', 's_8e117483', 6073, 0),
  (202, 18, '', 'conversation/quest_hero_of_tatooine_farmer', 's_545b2c24', 6077, 0),
  (202, 19, '', 'conversation/quest_hero_of_tatooine_farmer', 's_27d7b600', 0, 0),
  (202, 20, '', 'conversation/quest_hero_of_tatooine_farmer', 's_498b2572', 6080, 0),
  (202, 21, '', 'conversation/quest_hero_of_tatooine_farmer', 's_9ead1175', 6082, 0),
  (202, 22, '', 'conversation/quest_hero_of_tatooine_farmer', 's_3abf0d9c', 0, 0),
  (202, 23, '', 'conversation/quest_hero_of_tatooine_farmer', 's_f4d0be1e', 0, 0),
  (203, 1, '', 'conversation/quest_hero_of_tatooine_mother', 's_76752ac6', 6084, 0),
  (203, 2, '', 'conversation/quest_hero_of_tatooine_mother', 's_8892a744', 6086, 0),
  (203, 3, '', 'conversation/quest_hero_of_tatooine_mother', 's_ecd319b', 6088, 0),
  (203, 4, '', 'conversation/quest_hero_of_tatooine_mother', 's_e72f8b74', 6090, 0),
  (203, 5, '', 'conversation/quest_hero_of_tatooine_mother', 's_877ce91a', 0, 0),
  (203, 6, '', 'conversation/quest_hero_of_tatooine_mother', 's_cd1765f7', 0, 0),
  (203, 7, '', 'conversation/quest_hero_of_tatooine_mother', 's_d0294ce0', 6091, 0),
  (203, 8, '', 'conversation/quest_hero_of_tatooine_mother', 's_76752ac6', 0, 0),
  (203, 9, '', 'conversation/quest_hero_of_tatooine_mother', 's_6441a2a6', 0, 0),
  (204, 1, '', 'conversation/quest_hero_of_tatooine_bounty_hunter', 's_b932a57a', 0, 0),
  (204, 2, '', 'conversation/quest_hero_of_tatooine_bounty_hunter', 's_29ecd548', 0, 0),
  (204, 3, '', 'conversation/quest_hero_of_tatooine_bounty_hunter', 's_faaf7075', 6094, 0),
  (204, 4, '', 'conversation/quest_hero_of_tatooine_bounty_hunter', 's_cd33dbbc', 0, 0),
  (204, 5, '', 'conversation/quest_hero_of_tatooine_bounty_hunter', 's_fc5b59e0', 0, 0),
  (204, 6, '', 'conversation/quest_hero_of_tatooine_bounty_hunter', 's_86c02324', 0, 0),
  (204, 7, '', 'conversation/quest_hero_of_tatooine_bounty_hunter', 's_df879e', 0, 0),
  (204, 8, '', 'conversation/quest_hero_of_tatooine_bounty_hunter', 's_bd2c41cb', 6097, 0),
  (204, 9, '', 'conversation/quest_hero_of_tatooine_bounty_hunter', 's_60d63ec8', 6101, 0),
  (204, 10, '', 'conversation/quest_hero_of_tatooine_bounty_hunter', 's_dec94c0f', 6103, 0),
  (204, 11, '', 'conversation/quest_hero_of_tatooine_bounty_hunter', 's_7eb6abbe', 6101, 0),
  (204, 12, '', 'conversation/quest_hero_of_tatooine_bounty_hunter', 's_624a9b6f', 0, 0),
  (204, 13, '', 'conversation/quest_hero_of_tatooine_bounty_hunter', 's_250df636', 6105, 0),
  (204, 14, '', 'conversation/quest_hero_of_tatooine_bounty_hunter', 's_b8bf2aa9', 6109, 0),
  (204, 15, '', 'conversation/quest_hero_of_tatooine_bounty_hunter', 's_ffdc10ae', 6113, 0),
  (204, 16, '', 'conversation/quest_hero_of_tatooine_bounty_hunter', 's_d9ec1dc4', 6116, 0),
  (204, 17, '', 'conversation/quest_hero_of_tatooine_bounty_hunter', 's_659bb141', 6119, 0),
  (204, 18, '', 'conversation/quest_hero_of_tatooine_bounty_hunter', 's_bebac1d7', 6121, 0),
  (204, 19, '', 'conversation/quest_hero_of_tatooine_bounty_hunter', 's_806d4263', 6123, 0),
  (204, 20, '', 'conversation/quest_hero_of_tatooine_bounty_hunter', 's_54e633f8', 0, 0),
  (204, 21, '', 'conversation/quest_hero_of_tatooine_bounty_hunter', 's_1892fb83', 0, 0),
  (204, 22, '', 'conversation/quest_hero_of_tatooine_bounty_hunter', 's_254a92c6', 6125, 0),
  (204, 23, '', 'conversation/quest_hero_of_tatooine_bounty_hunter', 's_44f4df', 0, 0),
  (205, 1, '', 'quest/hero_of_tatooine/intellect_liar', 'greeting_0', 6127, 0),
  (205, 2, '', 'quest/hero_of_tatooine/intellect_liar', 'greeting_1', 6127, 0),
  (205, 3, '', 'quest/hero_of_tatooine/intellect_liar', 'greeting_2', 6127, 0),
  (205, 4, '', 'quest/hero_of_tatooine/intellect_liar', 'greeting_3', 6127, 0),
  (205, 5, '', 'quest/hero_of_tatooine/intellect_liar', 'greeting_4', 6127, 0),
  (205, 6, '', 'quest/hero_of_tatooine/intellect_liar', 'greeting_5', 6127, 0),
  (205, 7, '', 'quest/hero_of_tatooine/intellect_liar', 'greeting_6', 6127, 0),
  (205, 8, '', 'quest/hero_of_tatooine/intellect_liar', 'greeting_7', 6127, 0),
  (205, 9, '', 'quest/hero_of_tatooine/intellect_liar', 'greeting_8', 6127, 0),
  (205, 10, '', 'quest/hero_of_tatooine/intellect_liar', 'greeting_9', 6127, 0),
  (205, 11, '', 'quest/hero_of_tatooine/intellect_liar', 'greeting_10', 6127, 0),
  (205, 12, '', 'quest/hero_of_tatooine/intellect_liar', 'greeting_11', 6127, 0),
  (205, 13, '', 'quest/hero_of_tatooine/intellect_liar', 'equipment_0', 6127, 0),
  (205, 14, '', 'quest/hero_of_tatooine/intellect_liar', 'equipment_1', 6127, 0),
  (205, 15, '', 'quest/hero_of_tatooine/intellect_liar', 'equipment_2', 6127, 0),
  (205, 16, '', 'quest/hero_of_tatooine/intellect_liar', 'equipment_3', 6127, 0),
  (205, 17, '', 'quest/hero_of_tatooine/intellect_liar', 'equipment_4', 6127, 0),
  (205, 18, '', 'quest/hero_of_tatooine/intellect_liar', 'equipment_5', 6127, 0),
  (205, 19, '', 'quest/hero_of_tatooine/intellect_liar', 'equipment_6', 6127, 0),
  (205, 20, '', 'quest/hero_of_tatooine/intellect_liar', 'equipment_7', 6127, 0),
  (205, 21, '', 'quest/hero_of_tatooine/intellect_liar', 'equipment_8', 6127, 0),
  (205, 22, '', 'quest/hero_of_tatooine/intellect_liar', 'equipment_9', 6127, 0),
  (205, 23, '', 'quest/hero_of_tatooine/intellect_liar', 'equipment_10', 6127, 0),
  (205, 24, '', 'quest/hero_of_tatooine/intellect_liar', 'equipment_11', 6127, 0),
  (205, 25, '', 'quest/hero_of_tatooine/intellect_liar', 'others_0_0', 6127, 0),
  (205, 26, '', 'quest/hero_of_tatooine/intellect_liar', 'others_0_1', 6127, 0),
  (205, 27, '', 'quest/hero_of_tatooine/intellect_liar', 'others_0_2', 6127, 0),
  (205, 28, '', 'quest/hero_of_tatooine/intellect_liar', 'others_1_0', 6127, 0),
  (205, 29, '', 'quest/hero_of_tatooine/intellect_liar', 'others_1_1', 6127, 0),
  (205, 30, '', 'quest/hero_of_tatooine/intellect_liar', 'others_1_2', 6127, 0),
  (205, 31, '', 'quest/hero_of_tatooine/intellect_liar', 'others_2_0', 6127, 0),
  (205, 32, '', 'quest/hero_of_tatooine/intellect_liar', 'others_2_1', 6127, 0),
  (205, 33, '', 'quest/hero_of_tatooine/intellect_liar', 'others_2_2', 6127, 0),
  (205, 34, '', 'quest/hero_of_tatooine/intellect_liar', 'others_3_0', 6127, 0),
  (205, 35, '', 'quest/hero_of_tatooine/intellect_liar', 'others_3_1', 6127, 0),
  (205, 36, '', 'quest/hero_of_tatooine/intellect_liar', 'others_3_2', 6127, 0),
  (205, 37, '', 'quest/hero_of_tatooine/intellect_liar', 'others_4_0', 6127, 0),
  (205, 38, '', 'quest/hero_of_tatooine/intellect_liar', 'others_4_1', 6127, 0),
  (205, 39, '', 'quest/hero_of_tatooine/intellect_liar', 'others_4_2', 6127, 0),
  (205, 40, '', 'quest/hero_of_tatooine/intellect_liar', 'others_5_0', 6127, 0),
  (205, 41, '', 'quest/hero_of_tatooine/intellect_liar', 'others_5_1', 6127, 0),
  (205, 42, '', 'quest/hero_of_tatooine/intellect_liar', 'others_5_2', 6127, 0),
  (205, 43, '', 'quest/hero_of_tatooine/intellect_liar', 'bye_0', 0, 0),
  (205, 44, '', 'quest/hero_of_tatooine/intellect_liar', 'bye_1', 0, 0),
  (205, 45, '', 'quest/hero_of_tatooine/intellect_liar', 'bye_2', 0, 0),
  (205, 46, '', 'quest/hero_of_tatooine/intellect_liar', 'bye_3', 0, 0),
  (205, 47, '', 'quest/hero_of_tatooine/intellect_liar', 'bye_4', 0, 0),
  (205, 48, '', 'quest/hero_of_tatooine/intellect_liar', 'bye_5', 0, 0),
  (205, 49, '', 'quest/hero_of_tatooine/intellect_liar', 'bye_6', 0, 0),
  (205, 50, '', 'quest/hero_of_tatooine/intellect_liar', 'bye_7', 0, 0),
  (205, 51, '', 'quest/hero_of_tatooine/intellect_liar', 'bye_8', 0, 0),
  (205, 52, '', 'quest/hero_of_tatooine/intellect_liar', 'bye_9', 0, 0),
  (205, 53, '', 'quest/hero_of_tatooine/intellect_liar', 'bye_10', 0, 0),
  (205, 54, '', 'quest/hero_of_tatooine/intellect_liar', 'bye_11', 0, 0),
  (206, 1, '', 'conversation/quest_hero_of_tatooine_pirate_leader', 's_7557e310', 6130, 0),
  (206, 2, '', 'conversation/quest_hero_of_tatooine_pirate_leader', 's_256d8f99', 6133, 0),
  (206, 3, '', 'conversation/quest_hero_of_tatooine_pirate_leader', 's_4575b29e', 6135, 0),
  (206, 4, '', 'conversation/quest_hero_of_tatooine_pirate_leader', 's_543c2619', 0, 0),
  (206, 5, '', 'conversation/quest_hero_of_tatooine_pirate_leader', 's_e30e7484', 0, 0),
  (206, 6, '', 'conversation/quest_hero_of_tatooine_pirate_leader', 's_5a3d905f', 0, 0),
  (206, 7, '', 'conversation/quest_hero_of_tatooine_pirate_leader', 's_cacfa6a2', 0, 0),
  (206, 8, '', 'conversation/quest_hero_of_tatooine_pirate_leader', 's_d9706ae2', 0, 0),
  (207, 1, '', 'conversation/quest_hero_of_tatooine_wife', 's_b8584429', 0, 0),
  (207, 2, '', 'conversation/quest_hero_of_tatooine_wife', 's_c74cdffb', 0, 0),
  (207, 3, '', 'conversation/quest_hero_of_tatooine_wife', 's_82bd1b20', 6138, 0),
  (207, 4, '', 'conversation/quest_hero_of_tatooine_wife', 's_aebcaa68', 6141, 0),
  (207, 5, '', 'conversation/quest_hero_of_tatooine_wife', 's_6422820b', 0, 0),
  (207, 6, '', 'conversation/quest_hero_of_tatooine_wife', 's_f26b5d58', 0, 0),
  (207, 7, '', 'conversation/quest_hero_of_tatooine_wife', 's_83da2e04', 0, 0),
  (207, 8, '', 'conversation/quest_hero_of_tatooine_wife', 's_18dbba11', 0, 0),
  (207, 9, '', 'conversation/quest_hero_of_tatooine_wife', 's_43f5726a', 6145, 0),
  (207, 10, '', 'conversation/quest_hero_of_tatooine_wife', 's_50587782', 6141, 0),
  (207, 11, '', 'conversation/quest_hero_of_tatooine_wife', 's_7ee07d1c', 0, 0),
  (207, 12, '', 'conversation/quest_hero_of_tatooine_wife', 's_3220d628', 6147, 0),
  (207, 13, '', 'conversation/quest_hero_of_tatooine_wife', 's_63f6701b', 0, 0),
  (207, 14, '', 'conversation/quest_hero_of_tatooine_wife', 's_8ad6289', 6149, 0),
  (207, 15, '', 'conversation/quest_hero_of_tatooine_wife', 's_2622df9f', 0, 0),
  (208, 1, '', 'conversation/quest_hero_of_tatooine_box', 's_cf46030c', 6150, 0),
  (208, 2, '', 'conversation/quest_hero_of_tatooine_box', 's_83c7eb4e', 6152, 0),
  (208, 3, '', 'conversation/quest_hero_of_tatooine_box', 's_31845b51', 0, 0),
  (208, 4, '', 'conversation/quest_hero_of_tatooine_box', 's_68f8b129', 0, 0),
  (208, 5, '', 'conversation/quest_hero_of_tatooine_box', 's_e601f570', 0, 0),
  (208, 6, '', 'conversation/quest_hero_of_tatooine_box', 's_e606ff8b', 6154, 0),
  (208, 7, '', 'conversation/quest_hero_of_tatooine_box', 's_8ce1bb85', 0, 0);

-- the hermit at the bottom of the Squill Cave (10, -218)
INSERT IGNORE INTO persistent_npcs (id, parentId, family, type, firstName, lastName, posture, moodId, state, cl, faction, oX, oY, oZ, oW, x, y, z, planet_id, stf_variable_id, stf_file_id, scale) VALUES
  (47513091101, 7125586, 13, 'object/mobile/shared_dressed_hermit_of_tatooine.iff', '', '', 0, 0, 0, 1, 1, 0, -0.2588, 0, 0.9659, 36.4, -69.07, -102.1, 8, 'quest_hero_of_tatooine_hermit', 'mob/creature_names', 1);

INSERT IGNORE INTO persistent_npc_attributes (npc_id, attribute_id, value, `order`)
  SELECT 47513091101, a.id, IF(a.name = 'quest_sign', '1', '201'), 0 FROM attributes a WHERE a.name IN ('base_conversation', 'quest_sign');

-- the caves: who stands where is reconstructed
-- the old keys of these tables point to tables that nothing fills any more
SET @hero_checks = @@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS = 0;

INSERT IGNORE INTO creature_groups (id, creature_group_id, creature_id) VALUES
  (5001, 8001, 13015),
  (5002, 8002, 13015),
  (5003, 8003, 13015),
  (5004, 8003, 13016),
  (5005, 8004, 13016),
  (5006, 8005, 13016),
  (5007, 8005, 13017),
  (5008, 8006, 13017),
  (5009, 8007, 13016),
  (5010, 8008, 13017),
  (5011, 8008, 13018),
  (5012, 8009, 13018),
  (5013, 8010, 13018),
  (5014, 8010, 13019),
  (5015, 8011, 13018),
  (5016, 8011, 13017),
  (5017, 8012, 13019),
  (5018, 8013, 13019),
  (5019, 8014, 13019),
  (5020, 8014, 13018),
  (5021, 8015, 13020),
  (5022, 8016, 13021),
  (5023, 8017, 13021),
  (5024, 8018, 13021),
  (5025, 8018, 13022),
  (5026, 8018, 13025),
  (5027, 8019, 13023),
  (5028, 8019, 13022),
  (5029, 8020, 13022),
  (5030, 8021, 13025),
  (5031, 8022, 13025),
  (5032, 8022, 13024),
  (5033, 8023, 13024),
  (5034, 8023, 13022),
  (5035, 8024, 13023),
  (5036, 8025, 13026),
  (5037, 8025, 13025),
  (5038, 8026, 13024),
  (5039, 8027, 13026),
  (5040, 8028, 13027),
  (5041, 8029, 13027);

INSERT IGNORE INTO lair_templates (id, lair_object_string, stf_name, stf_file, stf_detail_name, stf_detail_file) VALUES
  (8001, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (8002, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (8003, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (8004, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (8005, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (8006, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (8007, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (8008, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (8009, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (8010, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (8011, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (8012, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (8013, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (8014, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (8015, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (8016, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (8017, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (8018, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (8019, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (8020, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (8021, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (8022, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (8023, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (8024, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (8025, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (8026, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (8027, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (8028, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (8029, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (8030, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (8031, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (8032, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (8033, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (8034, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (8035, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (8036, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (8037, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (8038, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (8039, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (8040, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (8041, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (8042, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (8043, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (8044, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (8045, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (8046, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (8047, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (8048, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (8049, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (8050, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (8051, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (8052, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (8053, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (8054, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (8055, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (8056, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (8057, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (8058, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (8059, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (8060, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (8061, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (8062, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', '');

INSERT IGNORE INTO lairs (id, creature_spawn_region, family, faction, lair_template, creature_group, count, spawn_x, spawn_y, spawn_z, spawn_dir_Y, spawn_dir_W) VALUES
  (8001, 801, 9, 1, 8001, 8001, 1, 1.2, -20.4, -15.1, 1, 0),
  (8002, 801, 9, 1, 8002, 8002, 1, -0.8, -10.3, 2.9, 1, 0),
  (8003, 801, 9, 1, 8003, 8003, 1, -23.2, -29.7, -23.1, 1, 0),
  (8004, 801, 9, 1, 8004, 8004, 1, -13.2, -30.6, -45.1, 1, 0),
  (8005, 801, 9, 1, 8005, 8001, 1, -41.2, -33.9, -13.1, 1, 0),
  (8006, 801, 9, 1, 8006, 8004, 1, -44.6, -30.0, -44.4, 1, 0),
  (8007, 801, 9, 1, 8007, 8005, 1, -64.4, -45.0, -20.2, 1, 0),
  (8008, 801, 9, 1, 8008, 8006, 1, -77.2, -46.8, -60.9, 1, 0),
  (8009, 801, 9, 1, 8009, 8007, 1, -67.2, -30.5, -44.9, 1, 0),
  (8010, 801, 9, 1, 8010, 8008, 1, -97.6, -51.7, -60.9, 1, 0),
  (8011, 801, 9, 1, 8011, 8009, 1, -139.6, -49.5, -60.9, 1, 0),
  (8012, 801, 9, 1, 8012, 8008, 1, -162.8, -49.8, -44.9, 1, 0),
  (8013, 801, 9, 1, 8013, 8010, 1, -80.0, -71.9, -113.8, 1, 0),
  (8014, 801, 9, 1, 8014, 8009, 1, -102.0, -70.0, -113.8, 1, 0),
  (8015, 801, 9, 1, 8015, 8006, 1, -167.2, -49.6, -63.7, 1, 0),
  (8016, 801, 9, 1, 8016, 8009, 1, -169.2, -49.7, -83.7, 1, 0),
  (8017, 801, 9, 1, 8017, 8009, 1, -133.4, -53.9, -84.9, 1, 0),
  (8018, 801, 9, 1, 8018, 8006, 1, -111.4, -54.5, -84.9, 1, 0),
  (8019, 801, 9, 1, 8019, 8011, 1, -171.8, -53.6, -114.6, 1, 0),
  (8020, 801, 9, 1, 8020, 8007, 1, -82.0, -57.5, -80.2, 1, 0),
  (8021, 801, 9, 1, 8021, 8006, 1, -115.1, -58.5, -30.5, 1, 0),
  (8022, 801, 9, 1, 8022, 8007, 1, -134.4, -57.6, -24.9, 1, 0),
  (8023, 801, 9, 1, 8023, 8001, 1, 17.9, -22.9, -24.9, 1, 0),
  (8024, 801, 9, 1, 8024, 8007, 1, 15.9, -33.4, -54.9, 1, 0),
  (8025, 801, 9, 1, 8025, 8005, 1, 7.9, -67.1, -70.5, 1, 0),
  (8026, 801, 9, 1, 8026, 8004, 1, -12.1, -35.0, -70.5, 1, 0),
  (8027, 801, 9, 1, 8027, 8007, 1, -27.4, -35.8, -70.9, 1, 0),
  (8028, 801, 9, 1, 8028, 8006, 1, -21.1, -43.6, -92.5, 1, 0),
  (8029, 801, 9, 1, 8029, 8011, 1, -51.1, -49.0, -102.5, 1, 0),
  (8030, 801, 9, 1, 8030, 8009, 1, -27.1, -68.1, -108.5, 1, 0),
  (8031, 801, 9, 1, 8031, 8006, 1, -131.3, -54.5, -116.9, 1, 0),
  (8032, 801, 9, 1, 8032, 8009, 1, -106.4, -67.0, -136.8, 1, 0),
  (8033, 801, 9, 1, 8033, 8010, 1, -49.8, -68.3, -135.5, 1, 0),
  (8034, 801, 9, 1, 8034, 8012, 1, -77.8, -67.3, -135.5, 1, 0),
  (8035, 801, 9, 1, 8035, 8008, 1, 0.0, -71.1, -108.6, 1, 0),
  (8036, 801, 9, 1, 8036, 8007, 1, 4.0, -68.0, -88.6, 1, 0),
  (8037, 801, 9, 1, 8037, 8013, 1, -49.2, -66.8, -181.6, 1, 0),
  (8038, 801, 9, 1, 8038, 8014, 1, -79.2, -66.0, -183.6, 1, 0),
  (8039, 801, 9, 1, 8039, 8012, 1, -65.2, -65.7, -157.6, 1, 0),
  (8040, 801, 9, 1, 8040, 8013, 1, -54.0, -66.1, -210.9, 1, 0),
  (8041, 801, 9, 1, 8041, 8015, 1, -63.5, -66.4, -236.0, 1, 0),
  (8042, 801, 9, 1, 8042, 8016, 1, -10.1, -7.0, -7.4, 1, 0),
  (8043, 801, 9, 1, 8043, 8017, 1, 21.9, -27.8, -9.4, 1, 0),
  (8044, 801, 9, 1, 8044, 8018, 1, 49.2, -48.0, -19.5, 1, 0),
  (8045, 801, 9, 1, 8045, 8019, 1, 47.2, -48.3, -61.5, 1, 0),
  (8046, 801, 9, 1, 8046, 8020, 1, 25.2, -42.8, -67.5, 1, 0),
  (8047, 801, 9, 1, 8047, 8021, 1, 53.2, -68.0, -43.5, 1, 0),
  (8048, 801, 9, 1, 8048, 8022, 1, 79.4, -70.3, -43.7, 1, 0),
  (8049, 801, 9, 1, 8049, 8023, 1, 87.4, -62.3, -17.7, 1, 0),
  (8050, 801, 9, 1, 8050, 8024, 1, 67.4, -56.7, -13.7, 1, 0),
  (8051, 801, 9, 1, 8051, 8025, 1, 70.4, -75.1, -62.4, 1, 0),
  (8052, 801, 9, 1, 8052, 8024, 1, 90.4, -76.7, -62.4, 1, 0),
  (8053, 801, 9, 1, 8053, 8026, 1, 83.9, -78.0, -96.2, 1, 0),
  (8054, 801, 9, 1, 8054, 8020, 1, 93.9, -66.2, -116.2, 1, 0),
  (8055, 801, 9, 1, 8055, 8024, 1, 62.8, -66.5, -133.9, 1, 0),
  (8056, 801, 9, 1, 8056, 8027, 1, 86.3, -66.8, -138.0, 1, 0),
  (8057, 801, 9, 1, 8057, 8020, 1, 138.1, -67.3, -92.3, 1, 0),
  (8058, 801, 9, 1, 8058, 8016, 1, 140.1, -66.5, -122.3, 1, 0),
  (8059, 801, 9, 1, 8059, 8028, 1, 51.1, -48.9, -101.4, 1, 0),
  (8060, 801, 9, 1, 8060, 8029, 1, 51.1, -51.3, -81.4, 1, 0),
  (8061, 801, 9, 1, 8061, 8028, 1, 87.9, -46.4, -112.2, 1, 0),
  (8062, 801, 9, 1, 8062, 8029, 1, 91.0, -46.4, -134.0, 1, 0);

INSERT IGNORE INTO lair_attributes (id, lair_id, attribute_id, value, `order`)
  SELECT v.id, v.lair, a.id, v.value, 0 FROM (
    SELECT 120001 AS id, 8001 AS lair, 'lair_cell' AS name, '7125560' AS value
    UNION ALL SELECT 120002, 8001, 'lair_fix_position', '1'
    UNION ALL SELECT 120003, 8001, 'lair_invisible', '1'
    UNION ALL SELECT 120004, 8001, 'lair_wave_size', '2'
    UNION ALL SELECT 120005, 8001, 'lair_passive_waves', '3'
    UNION ALL SELECT 120006, 8001, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 120007, 8001, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 120008, 8001, 'lair_creatures_respawn_delay', '300000'
    UNION ALL SELECT 120009, 8001, 'lair_slot_positions', '0.3,-20.4,-15.1;2.1,-20.4,-15.1'
    UNION ALL SELECT 120010, 8001, 'creature_xp', '0'
    UNION ALL SELECT 120011, 8001, 'creature_health', '1000'
    UNION ALL SELECT 120012, 8001, 'creature_strength', '1000'
    UNION ALL SELECT 120013, 8001, 'creature_constitution', '1000'
    UNION ALL SELECT 120014, 8002, 'lair_cell', '7125560'
    UNION ALL SELECT 120015, 8002, 'lair_fix_position', '1'
    UNION ALL SELECT 120016, 8002, 'lair_invisible', '1'
    UNION ALL SELECT 120017, 8002, 'lair_wave_size', '1'
    UNION ALL SELECT 120018, 8002, 'lair_passive_waves', '3'
    UNION ALL SELECT 120019, 8002, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 120020, 8002, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 120021, 8002, 'lair_creatures_respawn_delay', '300000'
    UNION ALL SELECT 120022, 8002, 'lair_slot_positions', '-0.8,-10.3,2.9'
    UNION ALL SELECT 120023, 8002, 'creature_xp', '0'
    UNION ALL SELECT 120024, 8002, 'creature_health', '1000'
    UNION ALL SELECT 120025, 8002, 'creature_strength', '1000'
    UNION ALL SELECT 120026, 8002, 'creature_constitution', '1000'
    UNION ALL SELECT 120027, 8003, 'lair_cell', '7125561'
    UNION ALL SELECT 120028, 8003, 'lair_fix_position', '1'
    UNION ALL SELECT 120029, 8003, 'lair_invisible', '1'
    UNION ALL SELECT 120030, 8003, 'lair_wave_size', '3'
    UNION ALL SELECT 120031, 8003, 'lair_passive_waves', '3'
    UNION ALL SELECT 120032, 8003, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 120033, 8003, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 120034, 8003, 'lair_creatures_respawn_delay', '300000'
    UNION ALL SELECT 120035, 8003, 'lair_slot_positions', '-25.0,-29.7,-23.1;-23.2,-29.7,-23.1;-21.4,-29.7,-23.1'
    UNION ALL SELECT 120036, 8003, 'creature_xp', '0'
    UNION ALL SELECT 120037, 8003, 'creature_health', '1000'
    UNION ALL SELECT 120038, 8003, 'creature_strength', '1000'
    UNION ALL SELECT 120039, 8003, 'creature_constitution', '1000'
    UNION ALL SELECT 120040, 8004, 'lair_cell', '7125561'
    UNION ALL SELECT 120041, 8004, 'lair_fix_position', '1'
    UNION ALL SELECT 120042, 8004, 'lair_invisible', '1'
    UNION ALL SELECT 120043, 8004, 'lair_wave_size', '2'
    UNION ALL SELECT 120044, 8004, 'lair_passive_waves', '3'
    UNION ALL SELECT 120045, 8004, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 120046, 8004, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 120047, 8004, 'lair_creatures_respawn_delay', '300000'
    UNION ALL SELECT 120048, 8004, 'lair_slot_positions', '-14.1,-30.6,-45.1;-12.3,-30.6,-45.1'
    UNION ALL SELECT 120049, 8004, 'creature_xp', '0'
    UNION ALL SELECT 120050, 8004, 'creature_health', '1000'
    UNION ALL SELECT 120051, 8004, 'creature_strength', '1000'
    UNION ALL SELECT 120052, 8004, 'creature_constitution', '1000'
    UNION ALL SELECT 120053, 8005, 'lair_cell', '7125561'
    UNION ALL SELECT 120054, 8005, 'lair_fix_position', '1'
    UNION ALL SELECT 120055, 8005, 'lair_invisible', '1'
    UNION ALL SELECT 120056, 8005, 'lair_wave_size', '2'
    UNION ALL SELECT 120057, 8005, 'lair_passive_waves', '3'
    UNION ALL SELECT 120058, 8005, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 120059, 8005, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 120060, 8005, 'lair_creatures_respawn_delay', '300000'
    UNION ALL SELECT 120061, 8005, 'lair_slot_positions', '-42.1,-33.9,-13.1;-40.3,-33.9,-13.1'
    UNION ALL SELECT 120062, 8005, 'creature_xp', '0'
    UNION ALL SELECT 120063, 8005, 'creature_health', '1000'
    UNION ALL SELECT 120064, 8005, 'creature_strength', '1000'
    UNION ALL SELECT 120065, 8005, 'creature_constitution', '1000'
    UNION ALL SELECT 120066, 8006, 'lair_cell', '7125562'
    UNION ALL SELECT 120067, 8006, 'lair_fix_position', '1'
    UNION ALL SELECT 120068, 8006, 'lair_invisible', '1'
    UNION ALL SELECT 120069, 8006, 'lair_wave_size', '2'
    UNION ALL SELECT 120070, 8006, 'lair_passive_waves', '3'
    UNION ALL SELECT 120071, 8006, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 120072, 8006, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 120073, 8006, 'lair_creatures_respawn_delay', '300000'
    UNION ALL SELECT 120074, 8006, 'lair_slot_positions', '-45.5,-30.0,-44.4;-43.7,-30.0,-44.4'
    UNION ALL SELECT 120075, 8006, 'creature_xp', '0'
    UNION ALL SELECT 120076, 8006, 'creature_health', '1000'
    UNION ALL SELECT 120077, 8006, 'creature_strength', '1000'
    UNION ALL SELECT 120078, 8006, 'creature_constitution', '1000'
    UNION ALL SELECT 120079, 8007, 'lair_cell', '7125563'
    UNION ALL SELECT 120080, 8007, 'lair_fix_position', '1'
    UNION ALL SELECT 120081, 8007, 'lair_invisible', '1'
    UNION ALL SELECT 120082, 8007, 'lair_wave_size', '2'
    UNION ALL SELECT 120083, 8007, 'lair_passive_waves', '3'
    UNION ALL SELECT 120084, 8007, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 120085, 8007, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 120086, 8007, 'lair_creatures_respawn_delay', '300000'
    UNION ALL SELECT 120087, 8007, 'lair_slot_positions', '-65.3,-45.0,-20.2;-63.5,-45.0,-20.2'
    UNION ALL SELECT 120088, 8007, 'creature_xp', '0'
    UNION ALL SELECT 120089, 8007, 'creature_health', '1000'
    UNION ALL SELECT 120090, 8007, 'creature_strength', '1000'
    UNION ALL SELECT 120091, 8007, 'creature_constitution', '1000'
    UNION ALL SELECT 120092, 8008, 'lair_cell', '7125564'
    UNION ALL SELECT 120093, 8008, 'lair_fix_position', '1'
    UNION ALL SELECT 120094, 8008, 'lair_invisible', '1'
    UNION ALL SELECT 120095, 8008, 'lair_wave_size', '1'
    UNION ALL SELECT 120096, 8008, 'lair_passive_waves', '3'
    UNION ALL SELECT 120097, 8008, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 120098, 8008, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 120099, 8008, 'lair_creatures_respawn_delay', '300000'
    UNION ALL SELECT 120100, 8008, 'lair_slot_positions', '-77.2,-46.8,-60.9'
    UNION ALL SELECT 120101, 8008, 'creature_xp', '0'
    UNION ALL SELECT 120102, 8008, 'creature_health', '1000'
    UNION ALL SELECT 120103, 8008, 'creature_strength', '1000'
    UNION ALL SELECT 120104, 8008, 'creature_constitution', '1000'
    UNION ALL SELECT 120105, 8009, 'lair_cell', '7125564'
    UNION ALL SELECT 120106, 8009, 'lair_fix_position', '1'
    UNION ALL SELECT 120107, 8009, 'lair_invisible', '1'
    UNION ALL SELECT 120108, 8009, 'lair_wave_size', '1'
    UNION ALL SELECT 120109, 8009, 'lair_passive_waves', '3'
    UNION ALL SELECT 120110, 8009, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 120111, 8009, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 120112, 8009, 'lair_creatures_respawn_delay', '300000'
    UNION ALL SELECT 120113, 8009, 'lair_slot_positions', '-67.2,-30.5,-44.9'
    UNION ALL SELECT 120114, 8009, 'creature_xp', '0'
    UNION ALL SELECT 120115, 8009, 'creature_health', '1000'
    UNION ALL SELECT 120116, 8009, 'creature_strength', '1000'
    UNION ALL SELECT 120117, 8009, 'creature_constitution', '1000'
    UNION ALL SELECT 120118, 8010, 'lair_cell', '7125565'
    UNION ALL SELECT 120119, 8010, 'lair_fix_position', '1'
    UNION ALL SELECT 120120, 8010, 'lair_invisible', '1'
    UNION ALL SELECT 120121, 8010, 'lair_wave_size', '2'
    UNION ALL SELECT 120122, 8010, 'lair_passive_waves', '3'
    UNION ALL SELECT 120123, 8010, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 120124, 8010, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 120125, 8010, 'lair_creatures_respawn_delay', '300000'
    UNION ALL SELECT 120126, 8010, 'lair_slot_positions', '-98.5,-51.7,-60.9;-96.7,-51.7,-60.9'
    UNION ALL SELECT 120127, 8010, 'creature_xp', '0'
    UNION ALL SELECT 120128, 8010, 'creature_health', '1000'
    UNION ALL SELECT 120129, 8010, 'creature_strength', '1000'
    UNION ALL SELECT 120130, 8010, 'creature_constitution', '1000'
    UNION ALL SELECT 120131, 8011, 'lair_cell', '7125565'
    UNION ALL SELECT 120132, 8011, 'lair_fix_position', '1'
    UNION ALL SELECT 120133, 8011, 'lair_invisible', '1'
    UNION ALL SELECT 120134, 8011, 'lair_wave_size', '1'
    UNION ALL SELECT 120135, 8011, 'lair_passive_waves', '3'
    UNION ALL SELECT 120136, 8011, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 120137, 8011, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 120138, 8011, 'lair_creatures_respawn_delay', '300000'
    UNION ALL SELECT 120139, 8011, 'lair_slot_positions', '-139.6,-49.5,-60.9'
    UNION ALL SELECT 120140, 8011, 'creature_xp', '0'
    UNION ALL SELECT 120141, 8011, 'creature_health', '1000'
    UNION ALL SELECT 120142, 8011, 'creature_strength', '1000'
    UNION ALL SELECT 120143, 8011, 'creature_constitution', '1000'
    UNION ALL SELECT 120144, 8012, 'lair_cell', '7125567'
    UNION ALL SELECT 120145, 8012, 'lair_fix_position', '1'
    UNION ALL SELECT 120146, 8012, 'lair_invisible', '1'
    UNION ALL SELECT 120147, 8012, 'lair_wave_size', '2'
    UNION ALL SELECT 120148, 8012, 'lair_passive_waves', '3'
    UNION ALL SELECT 120149, 8012, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 120150, 8012, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 120151, 8012, 'lair_creatures_respawn_delay', '300000'
    UNION ALL SELECT 120152, 8012, 'lair_slot_positions', '-163.7,-49.8,-44.9;-161.9,-49.8,-44.9'
    UNION ALL SELECT 120153, 8012, 'creature_xp', '0'
    UNION ALL SELECT 120154, 8012, 'creature_health', '1000'
    UNION ALL SELECT 120155, 8012, 'creature_strength', '1000'
    UNION ALL SELECT 120156, 8012, 'creature_constitution', '1000'
    UNION ALL SELECT 120157, 8013, 'lair_cell', '7125568'
    UNION ALL SELECT 120158, 8013, 'lair_fix_position', '1'
    UNION ALL SELECT 120159, 8013, 'lair_invisible', '1'
    UNION ALL SELECT 120160, 8013, 'lair_wave_size', '2'
    UNION ALL SELECT 120161, 8013, 'lair_passive_waves', '3'
    UNION ALL SELECT 120162, 8013, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 120163, 8013, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 120164, 8013, 'lair_creatures_respawn_delay', '300000'
    UNION ALL SELECT 120165, 8013, 'lair_slot_positions', '-80.9,-71.9,-113.8;-79.1,-71.9,-113.8'
    UNION ALL SELECT 120166, 8013, 'creature_xp', '0'
    UNION ALL SELECT 120167, 8013, 'creature_health', '1000'
    UNION ALL SELECT 120168, 8013, 'creature_strength', '1000'
    UNION ALL SELECT 120169, 8013, 'creature_constitution', '1000'
    UNION ALL SELECT 120170, 8014, 'lair_cell', '7125568'
    UNION ALL SELECT 120171, 8014, 'lair_fix_position', '1'
    UNION ALL SELECT 120172, 8014, 'lair_invisible', '1'
    UNION ALL SELECT 120173, 8014, 'lair_wave_size', '1'
    UNION ALL SELECT 120174, 8014, 'lair_passive_waves', '3'
    UNION ALL SELECT 120175, 8014, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 120176, 8014, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 120177, 8014, 'lair_creatures_respawn_delay', '300000'
    UNION ALL SELECT 120178, 8014, 'lair_slot_positions', '-102.0,-70.0,-113.8'
    UNION ALL SELECT 120179, 8014, 'creature_xp', '0'
    UNION ALL SELECT 120180, 8014, 'creature_health', '1000'
    UNION ALL SELECT 120181, 8014, 'creature_strength', '1000'
    UNION ALL SELECT 120182, 8014, 'creature_constitution', '1000'
    UNION ALL SELECT 120183, 8015, 'lair_cell', '7125569'
    UNION ALL SELECT 120184, 8015, 'lair_fix_position', '1'
    UNION ALL SELECT 120185, 8015, 'lair_invisible', '1'
    UNION ALL SELECT 120186, 8015, 'lair_wave_size', '1'
    UNION ALL SELECT 120187, 8015, 'lair_passive_waves', '3'
    UNION ALL SELECT 120188, 8015, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 120189, 8015, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 120190, 8015, 'lair_creatures_respawn_delay', '300000'
    UNION ALL SELECT 120191, 8015, 'lair_slot_positions', '-167.2,-49.6,-63.7'
    UNION ALL SELECT 120192, 8015, 'creature_xp', '0'
    UNION ALL SELECT 120193, 8015, 'creature_health', '1000'
    UNION ALL SELECT 120194, 8015, 'creature_strength', '1000'
    UNION ALL SELECT 120195, 8015, 'creature_constitution', '1000'
    UNION ALL SELECT 120196, 8016, 'lair_cell', '7125569'
    UNION ALL SELECT 120197, 8016, 'lair_fix_position', '1'
    UNION ALL SELECT 120198, 8016, 'lair_invisible', '1'
    UNION ALL SELECT 120199, 8016, 'lair_wave_size', '1'
    UNION ALL SELECT 120200, 8016, 'lair_passive_waves', '3'
    UNION ALL SELECT 120201, 8016, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 120202, 8016, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 120203, 8016, 'lair_creatures_respawn_delay', '300000'
    UNION ALL SELECT 120204, 8016, 'lair_slot_positions', '-169.2,-49.7,-83.7'
    UNION ALL SELECT 120205, 8016, 'creature_xp', '0'
    UNION ALL SELECT 120206, 8016, 'creature_health', '1000'
    UNION ALL SELECT 120207, 8016, 'creature_strength', '1000'
    UNION ALL SELECT 120208, 8016, 'creature_constitution', '1000'
    UNION ALL SELECT 120209, 8017, 'lair_cell', '7125570'
    UNION ALL SELECT 120210, 8017, 'lair_fix_position', '1'
    UNION ALL SELECT 120211, 8017, 'lair_invisible', '1'
    UNION ALL SELECT 120212, 8017, 'lair_wave_size', '1'
    UNION ALL SELECT 120213, 8017, 'lair_passive_waves', '3'
    UNION ALL SELECT 120214, 8017, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 120215, 8017, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 120216, 8017, 'lair_creatures_respawn_delay', '300000'
    UNION ALL SELECT 120217, 8017, 'lair_slot_positions', '-133.4,-53.9,-84.9'
    UNION ALL SELECT 120218, 8017, 'creature_xp', '0'
    UNION ALL SELECT 120219, 8017, 'creature_health', '1000'
    UNION ALL SELECT 120220, 8017, 'creature_strength', '1000'
    UNION ALL SELECT 120221, 8017, 'creature_constitution', '1000'
    UNION ALL SELECT 120222, 8018, 'lair_cell', '7125570'
    UNION ALL SELECT 120223, 8018, 'lair_fix_position', '1'
    UNION ALL SELECT 120224, 8018, 'lair_invisible', '1'
    UNION ALL SELECT 120225, 8018, 'lair_wave_size', '1'
    UNION ALL SELECT 120226, 8018, 'lair_passive_waves', '3'
    UNION ALL SELECT 120227, 8018, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 120228, 8018, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 120229, 8018, 'lair_creatures_respawn_delay', '300000'
    UNION ALL SELECT 120230, 8018, 'lair_slot_positions', '-111.4,-54.5,-84.9'
    UNION ALL SELECT 120231, 8018, 'creature_xp', '0'
    UNION ALL SELECT 120232, 8018, 'creature_health', '1000'
    UNION ALL SELECT 120233, 8018, 'creature_strength', '1000'
    UNION ALL SELECT 120234, 8018, 'creature_constitution', '1000'
    UNION ALL SELECT 120235, 8019, 'lair_cell', '7125571'
    UNION ALL SELECT 120236, 8019, 'lair_fix_position', '1'
    UNION ALL SELECT 120237, 8019, 'lair_invisible', '1'
    UNION ALL SELECT 120238, 8019, 'lair_wave_size', '2'
    UNION ALL SELECT 120239, 8019, 'lair_passive_waves', '3'
    UNION ALL SELECT 120240, 8019, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 120241, 8019, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 120242, 8019, 'lair_creatures_respawn_delay', '300000'
    UNION ALL SELECT 120243, 8019, 'lair_slot_positions', '-172.7,-53.6,-114.6;-170.9,-53.6,-114.6'
    UNION ALL SELECT 120244, 8019, 'creature_xp', '0'
    UNION ALL SELECT 120245, 8019, 'creature_health', '1000'
    UNION ALL SELECT 120246, 8019, 'creature_strength', '1000'
    UNION ALL SELECT 120247, 8019, 'creature_constitution', '1000'
    UNION ALL SELECT 120248, 8020, 'lair_cell', '7125573'
    UNION ALL SELECT 120249, 8020, 'lair_fix_position', '1'
    UNION ALL SELECT 120250, 8020, 'lair_invisible', '1'
    UNION ALL SELECT 120251, 8020, 'lair_wave_size', '1'
    UNION ALL SELECT 120252, 8020, 'lair_passive_waves', '3'
    UNION ALL SELECT 120253, 8020, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 120254, 8020, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 120255, 8020, 'lair_creatures_respawn_delay', '300000'
    UNION ALL SELECT 120256, 8020, 'lair_slot_positions', '-82.0,-57.5,-80.2'
    UNION ALL SELECT 120257, 8020, 'creature_xp', '0'
    UNION ALL SELECT 120258, 8020, 'creature_health', '1000'
    UNION ALL SELECT 120259, 8020, 'creature_strength', '1000'
    UNION ALL SELECT 120260, 8020, 'creature_constitution', '1000'
    UNION ALL SELECT 120261, 8021, 'lair_cell', '7125575'
    UNION ALL SELECT 120262, 8021, 'lair_fix_position', '1'
    UNION ALL SELECT 120263, 8021, 'lair_invisible', '1'
    UNION ALL SELECT 120264, 8021, 'lair_wave_size', '1'
    UNION ALL SELECT 120265, 8021, 'lair_passive_waves', '3'
    UNION ALL SELECT 120266, 8021, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 120267, 8021, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 120268, 8021, 'lair_creatures_respawn_delay', '300000'
    UNION ALL SELECT 120269, 8021, 'lair_slot_positions', '-115.1,-58.5,-30.5'
    UNION ALL SELECT 120270, 8021, 'creature_xp', '0'
    UNION ALL SELECT 120271, 8021, 'creature_health', '1000'
    UNION ALL SELECT 120272, 8021, 'creature_strength', '1000'
    UNION ALL SELECT 120273, 8021, 'creature_constitution', '1000'
    UNION ALL SELECT 120274, 8022, 'lair_cell', '7125577'
    UNION ALL SELECT 120275, 8022, 'lair_fix_position', '1'
    UNION ALL SELECT 120276, 8022, 'lair_invisible', '1'
    UNION ALL SELECT 120277, 8022, 'lair_wave_size', '1'
    UNION ALL SELECT 120278, 8022, 'lair_passive_waves', '3'
    UNION ALL SELECT 120279, 8022, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 120280, 8022, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 120281, 8022, 'lair_creatures_respawn_delay', '300000'
    UNION ALL SELECT 120282, 8022, 'lair_slot_positions', '-134.4,-57.6,-24.9'
    UNION ALL SELECT 120283, 8022, 'creature_xp', '0'
    UNION ALL SELECT 120284, 8022, 'creature_health', '1000'
    UNION ALL SELECT 120285, 8022, 'creature_strength', '1000'
    UNION ALL SELECT 120286, 8022, 'creature_constitution', '1000'
    UNION ALL SELECT 120287, 8023, 'lair_cell', '7125578'
    UNION ALL SELECT 120288, 8023, 'lair_fix_position', '1'
    UNION ALL SELECT 120289, 8023, 'lair_invisible', '1'
    UNION ALL SELECT 120290, 8023, 'lair_wave_size', '2'
    UNION ALL SELECT 120291, 8023, 'lair_passive_waves', '3'
    UNION ALL SELECT 120292, 8023, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 120293, 8023, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 120294, 8023, 'lair_creatures_respawn_delay', '300000'
    UNION ALL SELECT 120295, 8023, 'lair_slot_positions', '17.0,-22.9,-24.9;18.8,-22.9,-24.9'
    UNION ALL SELECT 120296, 8023, 'creature_xp', '0'
    UNION ALL SELECT 120297, 8023, 'creature_health', '1000'
    UNION ALL SELECT 120298, 8023, 'creature_strength', '1000'
    UNION ALL SELECT 120299, 8023, 'creature_constitution', '1000'
    UNION ALL SELECT 120300, 8024, 'lair_cell', '7125578'
    UNION ALL SELECT 120301, 8024, 'lair_fix_position', '1'
    UNION ALL SELECT 120302, 8024, 'lair_invisible', '1'
    UNION ALL SELECT 120303, 8024, 'lair_wave_size', '1'
    UNION ALL SELECT 120304, 8024, 'lair_passive_waves', '3'
    UNION ALL SELECT 120305, 8024, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 120306, 8024, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 120307, 8024, 'lair_creatures_respawn_delay', '300000'
    UNION ALL SELECT 120308, 8024, 'lair_slot_positions', '15.9,-33.4,-54.9'
    UNION ALL SELECT 120309, 8024, 'creature_xp', '0'
    UNION ALL SELECT 120310, 8024, 'creature_health', '1000'
    UNION ALL SELECT 120311, 8024, 'creature_strength', '1000'
    UNION ALL SELECT 120312, 8024, 'creature_constitution', '1000'
    UNION ALL SELECT 120313, 8025, 'lair_cell', '7125579'
    UNION ALL SELECT 120314, 8025, 'lair_fix_position', '1'
    UNION ALL SELECT 120315, 8025, 'lair_invisible', '1'
    UNION ALL SELECT 120316, 8025, 'lair_wave_size', '2'
    UNION ALL SELECT 120317, 8025, 'lair_passive_waves', '3'
    UNION ALL SELECT 120318, 8025, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 120319, 8025, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 120320, 8025, 'lair_creatures_respawn_delay', '300000'
    UNION ALL SELECT 120321, 8025, 'lair_slot_positions', '7.0,-67.1,-70.5;8.8,-67.1,-70.5'
    UNION ALL SELECT 120322, 8025, 'creature_xp', '0'
    UNION ALL SELECT 120323, 8025, 'creature_health', '1000'
    UNION ALL SELECT 120324, 8025, 'creature_strength', '1000'
    UNION ALL SELECT 120325, 8025, 'creature_constitution', '1000'
    UNION ALL SELECT 120326, 8026, 'lair_cell', '7125579'
    UNION ALL SELECT 120327, 8026, 'lair_fix_position', '1'
    UNION ALL SELECT 120328, 8026, 'lair_invisible', '1'
    UNION ALL SELECT 120329, 8026, 'lair_wave_size', '2'
    UNION ALL SELECT 120330, 8026, 'lair_passive_waves', '3'
    UNION ALL SELECT 120331, 8026, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 120332, 8026, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 120333, 8026, 'lair_creatures_respawn_delay', '300000'
    UNION ALL SELECT 120334, 8026, 'lair_slot_positions', '-13.0,-35.0,-70.5;-11.2,-35.0,-70.5'
    UNION ALL SELECT 120335, 8026, 'creature_xp', '0'
    UNION ALL SELECT 120336, 8026, 'creature_health', '1000'
    UNION ALL SELECT 120337, 8026, 'creature_strength', '1000'
    UNION ALL SELECT 120338, 8026, 'creature_constitution', '1000'
    UNION ALL SELECT 120339, 8027, 'lair_cell', '7125580'
    UNION ALL SELECT 120340, 8027, 'lair_fix_position', '1'
    UNION ALL SELECT 120341, 8027, 'lair_invisible', '1'
    UNION ALL SELECT 120342, 8027, 'lair_wave_size', '1'
    UNION ALL SELECT 120343, 8027, 'lair_passive_waves', '3'
    UNION ALL SELECT 120344, 8027, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 120345, 8027, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 120346, 8027, 'lair_creatures_respawn_delay', '300000'
    UNION ALL SELECT 120347, 8027, 'lair_slot_positions', '-27.4,-35.8,-70.9'
    UNION ALL SELECT 120348, 8027, 'creature_xp', '0'
    UNION ALL SELECT 120349, 8027, 'creature_health', '1000'
    UNION ALL SELECT 120350, 8027, 'creature_strength', '1000'
    UNION ALL SELECT 120351, 8027, 'creature_constitution', '1000'
    UNION ALL SELECT 120352, 8028, 'lair_cell', '7125581'
    UNION ALL SELECT 120353, 8028, 'lair_fix_position', '1'
    UNION ALL SELECT 120354, 8028, 'lair_invisible', '1'
    UNION ALL SELECT 120355, 8028, 'lair_wave_size', '1'
    UNION ALL SELECT 120356, 8028, 'lair_passive_waves', '3'
    UNION ALL SELECT 120357, 8028, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 120358, 8028, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 120359, 8028, 'lair_creatures_respawn_delay', '300000'
    UNION ALL SELECT 120360, 8028, 'lair_slot_positions', '-21.1,-43.6,-92.5'
    UNION ALL SELECT 120361, 8028, 'creature_xp', '0'
    UNION ALL SELECT 120362, 8028, 'creature_health', '1000'
    UNION ALL SELECT 120363, 8028, 'creature_strength', '1000'
    UNION ALL SELECT 120364, 8028, 'creature_constitution', '1000'
    UNION ALL SELECT 120365, 8029, 'lair_cell', '7125581'
    UNION ALL SELECT 120366, 8029, 'lair_fix_position', '1'
    UNION ALL SELECT 120367, 8029, 'lair_invisible', '1'
    UNION ALL SELECT 120368, 8029, 'lair_wave_size', '2'
    UNION ALL SELECT 120369, 8029, 'lair_passive_waves', '3'
    UNION ALL SELECT 120370, 8029, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 120371, 8029, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 120372, 8029, 'lair_creatures_respawn_delay', '300000'
    UNION ALL SELECT 120373, 8029, 'lair_slot_positions', '-52.0,-49.0,-102.5;-50.2,-49.0,-102.5'
    UNION ALL SELECT 120374, 8029, 'creature_xp', '0'
    UNION ALL SELECT 120375, 8029, 'creature_health', '1000'
    UNION ALL SELECT 120376, 8029, 'creature_strength', '1000'
    UNION ALL SELECT 120377, 8029, 'creature_constitution', '1000'
    UNION ALL SELECT 120378, 8030, 'lair_cell', '7125581'
    UNION ALL SELECT 120379, 8030, 'lair_fix_position', '1'
    UNION ALL SELECT 120380, 8030, 'lair_invisible', '1'
    UNION ALL SELECT 120381, 8030, 'lair_wave_size', '1'
    UNION ALL SELECT 120382, 8030, 'lair_passive_waves', '3'
    UNION ALL SELECT 120383, 8030, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 120384, 8030, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 120385, 8030, 'lair_creatures_respawn_delay', '300000'
    UNION ALL SELECT 120386, 8030, 'lair_slot_positions', '-27.1,-68.1,-108.5'
    UNION ALL SELECT 120387, 8030, 'creature_xp', '0'
    UNION ALL SELECT 120388, 8030, 'creature_health', '1000'
    UNION ALL SELECT 120389, 8030, 'creature_strength', '1000'
    UNION ALL SELECT 120390, 8030, 'creature_constitution', '1000'
    UNION ALL SELECT 120391, 8031, 'lair_cell', '7125582'
    UNION ALL SELECT 120392, 8031, 'lair_fix_position', '1'
    UNION ALL SELECT 120393, 8031, 'lair_invisible', '1'
    UNION ALL SELECT 120394, 8031, 'lair_wave_size', '1'
    UNION ALL SELECT 120395, 8031, 'lair_passive_waves', '3'
    UNION ALL SELECT 120396, 8031, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 120397, 8031, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 120398, 8031, 'lair_creatures_respawn_delay', '300000'
    UNION ALL SELECT 120399, 8031, 'lair_slot_positions', '-131.3,-54.5,-116.9'
    UNION ALL SELECT 120400, 8031, 'creature_xp', '0'
    UNION ALL SELECT 120401, 8031, 'creature_health', '1000'
    UNION ALL SELECT 120402, 8031, 'creature_strength', '1000'
    UNION ALL SELECT 120403, 8031, 'creature_constitution', '1000'
    UNION ALL SELECT 120404, 8032, 'lair_cell', '7125583'
    UNION ALL SELECT 120405, 8032, 'lair_fix_position', '1'
    UNION ALL SELECT 120406, 8032, 'lair_invisible', '1'
    UNION ALL SELECT 120407, 8032, 'lair_wave_size', '1'
    UNION ALL SELECT 120408, 8032, 'lair_passive_waves', '3'
    UNION ALL SELECT 120409, 8032, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 120410, 8032, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 120411, 8032, 'lair_creatures_respawn_delay', '300000'
    UNION ALL SELECT 120412, 8032, 'lair_slot_positions', '-106.4,-67.0,-136.8'
    UNION ALL SELECT 120413, 8032, 'creature_xp', '0'
    UNION ALL SELECT 120414, 8032, 'creature_health', '1000'
    UNION ALL SELECT 120415, 8032, 'creature_strength', '1000'
    UNION ALL SELECT 120416, 8032, 'creature_constitution', '1000'
    UNION ALL SELECT 120417, 8033, 'lair_cell', '7125584'
    UNION ALL SELECT 120418, 8033, 'lair_fix_position', '1'
    UNION ALL SELECT 120419, 8033, 'lair_invisible', '1'
    UNION ALL SELECT 120420, 8033, 'lair_wave_size', '2'
    UNION ALL SELECT 120421, 8033, 'lair_passive_waves', '3'
    UNION ALL SELECT 120422, 8033, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 120423, 8033, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 120424, 8033, 'lair_creatures_respawn_delay', '300000'
    UNION ALL SELECT 120425, 8033, 'lair_slot_positions', '-50.7,-68.3,-135.5;-48.9,-68.3,-135.5'
    UNION ALL SELECT 120426, 8033, 'creature_xp', '0'
    UNION ALL SELECT 120427, 8033, 'creature_health', '1000'
    UNION ALL SELECT 120428, 8033, 'creature_strength', '1000'
    UNION ALL SELECT 120429, 8033, 'creature_constitution', '1000'
    UNION ALL SELECT 120430, 8034, 'lair_cell', '7125584'
    UNION ALL SELECT 120431, 8034, 'lair_fix_position', '1'
    UNION ALL SELECT 120432, 8034, 'lair_invisible', '1'
    UNION ALL SELECT 120433, 8034, 'lair_wave_size', '1'
    UNION ALL SELECT 120434, 8034, 'lair_passive_waves', '3'
    UNION ALL SELECT 120435, 8034, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 120436, 8034, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 120437, 8034, 'lair_creatures_respawn_delay', '300000'
    UNION ALL SELECT 120438, 8034, 'lair_slot_positions', '-77.8,-67.3,-135.5'
    UNION ALL SELECT 120439, 8034, 'creature_xp', '0'
    UNION ALL SELECT 120440, 8034, 'creature_health', '1000'
    UNION ALL SELECT 120441, 8034, 'creature_strength', '1000'
    UNION ALL SELECT 120442, 8034, 'creature_constitution', '1000'
    UNION ALL SELECT 120443, 8035, 'lair_cell', '7125585'
    UNION ALL SELECT 120444, 8035, 'lair_fix_position', '1'
    UNION ALL SELECT 120445, 8035, 'lair_invisible', '1'
    UNION ALL SELECT 120446, 8035, 'lair_wave_size', '2'
    UNION ALL SELECT 120447, 8035, 'lair_passive_waves', '3'
    UNION ALL SELECT 120448, 8035, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 120449, 8035, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 120450, 8035, 'lair_creatures_respawn_delay', '300000'
    UNION ALL SELECT 120451, 8035, 'lair_slot_positions', '-0.9,-71.1,-108.6;0.9,-71.1,-108.6'
    UNION ALL SELECT 120452, 8035, 'creature_xp', '0'
    UNION ALL SELECT 120453, 8035, 'creature_health', '1000'
    UNION ALL SELECT 120454, 8035, 'creature_strength', '1000'
    UNION ALL SELECT 120455, 8035, 'creature_constitution', '1000'
    UNION ALL SELECT 120456, 8036, 'lair_cell', '7125585'
    UNION ALL SELECT 120457, 8036, 'lair_fix_position', '1'
    UNION ALL SELECT 120458, 8036, 'lair_invisible', '1'
    UNION ALL SELECT 120459, 8036, 'lair_wave_size', '1'
    UNION ALL SELECT 120460, 8036, 'lair_passive_waves', '3'
    UNION ALL SELECT 120461, 8036, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 120462, 8036, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 120463, 8036, 'lair_creatures_respawn_delay', '300000'
    UNION ALL SELECT 120464, 8036, 'lair_slot_positions', '4.0,-68.0,-88.6'
    UNION ALL SELECT 120465, 8036, 'creature_xp', '0'
    UNION ALL SELECT 120466, 8036, 'creature_health', '1000'
    UNION ALL SELECT 120467, 8036, 'creature_strength', '1000'
    UNION ALL SELECT 120468, 8036, 'creature_constitution', '1000'
    UNION ALL SELECT 120469, 8037, 'lair_cell', '7125587'
    UNION ALL SELECT 120470, 8037, 'lair_fix_position', '1'
    UNION ALL SELECT 120471, 8037, 'lair_invisible', '1'
    UNION ALL SELECT 120472, 8037, 'lair_wave_size', '2'
    UNION ALL SELECT 120473, 8037, 'lair_passive_waves', '3'
    UNION ALL SELECT 120474, 8037, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 120475, 8037, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 120476, 8037, 'lair_creatures_respawn_delay', '300000'
    UNION ALL SELECT 120477, 8037, 'lair_slot_positions', '-50.1,-66.8,-181.6;-48.3,-66.8,-181.6'
    UNION ALL SELECT 120478, 8037, 'creature_xp', '0'
    UNION ALL SELECT 120479, 8037, 'creature_health', '1000'
    UNION ALL SELECT 120480, 8037, 'creature_strength', '1000'
    UNION ALL SELECT 120481, 8037, 'creature_constitution', '1000'
    UNION ALL SELECT 120482, 8038, 'lair_cell', '7125587'
    UNION ALL SELECT 120483, 8038, 'lair_fix_position', '1'
    UNION ALL SELECT 120484, 8038, 'lair_invisible', '1'
    UNION ALL SELECT 120485, 8038, 'lair_wave_size', '2'
    UNION ALL SELECT 120486, 8038, 'lair_passive_waves', '3'
    UNION ALL SELECT 120487, 8038, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 120488, 8038, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 120489, 8038, 'lair_creatures_respawn_delay', '300000'
    UNION ALL SELECT 120490, 8038, 'lair_slot_positions', '-80.1,-66.0,-183.6;-78.3,-66.0,-183.6'
    UNION ALL SELECT 120491, 8038, 'creature_xp', '0'
    UNION ALL SELECT 120492, 8038, 'creature_health', '1000'
    UNION ALL SELECT 120493, 8038, 'creature_strength', '1000'
    UNION ALL SELECT 120494, 8038, 'creature_constitution', '1000'
    UNION ALL SELECT 120495, 8039, 'lair_cell', '7125587'
    UNION ALL SELECT 120496, 8039, 'lair_fix_position', '1'
    UNION ALL SELECT 120497, 8039, 'lair_invisible', '1'
    UNION ALL SELECT 120498, 8039, 'lair_wave_size', '1'
    UNION ALL SELECT 120499, 8039, 'lair_passive_waves', '3'
    UNION ALL SELECT 120500, 8039, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 120501, 8039, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 120502, 8039, 'lair_creatures_respawn_delay', '300000'
    UNION ALL SELECT 120503, 8039, 'lair_slot_positions', '-65.2,-65.7,-157.6'
    UNION ALL SELECT 120504, 8039, 'creature_xp', '0'
    UNION ALL SELECT 120505, 8039, 'creature_health', '1000'
    UNION ALL SELECT 120506, 8039, 'creature_strength', '1000'
    UNION ALL SELECT 120507, 8039, 'creature_constitution', '1000'
    UNION ALL SELECT 120508, 8040, 'lair_cell', '7125588'
    UNION ALL SELECT 120509, 8040, 'lair_fix_position', '1'
    UNION ALL SELECT 120510, 8040, 'lair_invisible', '1'
    UNION ALL SELECT 120511, 8040, 'lair_wave_size', '2'
    UNION ALL SELECT 120512, 8040, 'lair_passive_waves', '3'
    UNION ALL SELECT 120513, 8040, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 120514, 8040, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 120515, 8040, 'lair_creatures_respawn_delay', '300000'
    UNION ALL SELECT 120516, 8040, 'lair_slot_positions', '-54.9,-66.1,-210.9;-53.1,-66.1,-210.9'
    UNION ALL SELECT 120517, 8040, 'creature_xp', '0'
    UNION ALL SELECT 120518, 8040, 'creature_health', '1000'
    UNION ALL SELECT 120519, 8040, 'creature_strength', '1000'
    UNION ALL SELECT 120520, 8040, 'creature_constitution', '1000'
    UNION ALL SELECT 120521, 8041, 'lair_cell', '7125588'
    UNION ALL SELECT 120522, 8041, 'lair_fix_position', '1'
    UNION ALL SELECT 120523, 8041, 'lair_invisible', '1'
    UNION ALL SELECT 120524, 8041, 'lair_wave_size', '1'
    UNION ALL SELECT 120525, 8041, 'lair_passive_waves', '3'
    UNION ALL SELECT 120526, 8041, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 120527, 8041, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 120528, 8041, 'lair_creatures_respawn_delay', '300000'
    UNION ALL SELECT 120529, 8041, 'lair_slot_positions', '-63.5,-66.4,-236.0'
    UNION ALL SELECT 120530, 8041, 'creature_xp', '0'
    UNION ALL SELECT 120531, 8041, 'creature_health', '1000'
    UNION ALL SELECT 120532, 8041, 'creature_strength', '1000'
    UNION ALL SELECT 120533, 8041, 'creature_constitution', '1000'
    UNION ALL SELECT 120534, 8042, 'lair_cell', '5995565'
    UNION ALL SELECT 120535, 8042, 'lair_fix_position', '1'
    UNION ALL SELECT 120536, 8042, 'lair_invisible', '1'
    UNION ALL SELECT 120537, 8042, 'lair_wave_size', '1'
    UNION ALL SELECT 120538, 8042, 'lair_passive_waves', '3'
    UNION ALL SELECT 120539, 8042, 'lair_respawn_delay', '20000'
    UNION ALL SELECT 120540, 8042, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 120541, 8042, 'lair_creatures_respawn_delay', '20000'
    UNION ALL SELECT 120542, 8042, 'lair_slot_positions', '-10.1,-7.0,-7.4'
    UNION ALL SELECT 120543, 8042, 'creature_xp', '0'
    UNION ALL SELECT 120544, 8042, 'creature_health', '1000'
    UNION ALL SELECT 120545, 8042, 'creature_strength', '1000'
    UNION ALL SELECT 120546, 8042, 'creature_constitution', '1000'
    UNION ALL SELECT 120547, 8042, 'lair_replaces_at_once', '1'
    UNION ALL SELECT 120548, 8043, 'lair_cell', '5995565'
    UNION ALL SELECT 120549, 8043, 'lair_fix_position', '1'
    UNION ALL SELECT 120550, 8043, 'lair_invisible', '1'
    UNION ALL SELECT 120551, 8043, 'lair_wave_size', '2'
    UNION ALL SELECT 120552, 8043, 'lair_passive_waves', '3'
    UNION ALL SELECT 120553, 8043, 'lair_respawn_delay', '20000'
    UNION ALL SELECT 120554, 8043, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 120555, 8043, 'lair_creatures_respawn_delay', '20000'
    UNION ALL SELECT 120556, 8043, 'lair_slot_positions', '21.0,-27.8,-9.4;22.8,-27.8,-9.4'
    UNION ALL SELECT 120557, 8043, 'creature_xp', '0'
    UNION ALL SELECT 120558, 8043, 'creature_health', '1000'
    UNION ALL SELECT 120559, 8043, 'creature_strength', '1000'
    UNION ALL SELECT 120560, 8043, 'creature_constitution', '1000'
    UNION ALL SELECT 120561, 8043, 'lair_replaces_at_once', '1'
    UNION ALL SELECT 120562, 8044, 'lair_cell', '5995566'
    UNION ALL SELECT 120563, 8044, 'lair_fix_position', '1'
    UNION ALL SELECT 120564, 8044, 'lair_invisible', '1'
    UNION ALL SELECT 120565, 8044, 'lair_wave_size', '3'
    UNION ALL SELECT 120566, 8044, 'lair_passive_waves', '3'
    UNION ALL SELECT 120567, 8044, 'lair_respawn_delay', '20000'
    UNION ALL SELECT 120568, 8044, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 120569, 8044, 'lair_creatures_respawn_delay', '20000'
    UNION ALL SELECT 120570, 8044, 'lair_slot_positions', '47.4,-48.0,-19.5;49.2,-48.0,-19.5;51.0,-48.0,-19.5'
    UNION ALL SELECT 120571, 8044, 'creature_xp', '0'
    UNION ALL SELECT 120572, 8044, 'creature_health', '1000'
    UNION ALL SELECT 120573, 8044, 'creature_strength', '1000'
    UNION ALL SELECT 120574, 8044, 'creature_constitution', '1000'
    UNION ALL SELECT 120575, 8044, 'lair_replaces_at_once', '1'
    UNION ALL SELECT 120576, 8045, 'lair_cell', '5995566'
    UNION ALL SELECT 120577, 8045, 'lair_fix_position', '1'
    UNION ALL SELECT 120578, 8045, 'lair_invisible', '1'
    UNION ALL SELECT 120579, 8045, 'lair_wave_size', '2'
    UNION ALL SELECT 120580, 8045, 'lair_passive_waves', '3'
    UNION ALL SELECT 120581, 8045, 'lair_respawn_delay', '20000'
    UNION ALL SELECT 120582, 8045, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 120583, 8045, 'lair_creatures_respawn_delay', '20000'
    UNION ALL SELECT 120584, 8045, 'lair_slot_positions', '46.3,-48.3,-61.5;48.1,-48.3,-61.5'
    UNION ALL SELECT 120585, 8045, 'creature_xp', '0'
    UNION ALL SELECT 120586, 8045, 'creature_health', '1000'
    UNION ALL SELECT 120587, 8045, 'creature_strength', '1000'
    UNION ALL SELECT 120588, 8045, 'creature_constitution', '1000'
    UNION ALL SELECT 120589, 8045, 'lair_replaces_at_once', '1'
    UNION ALL SELECT 120590, 8046, 'lair_cell', '5995566'
    UNION ALL SELECT 120591, 8046, 'lair_fix_position', '1'
    UNION ALL SELECT 120592, 8046, 'lair_invisible', '1'
    UNION ALL SELECT 120593, 8046, 'lair_wave_size', '1'
    UNION ALL SELECT 120594, 8046, 'lair_passive_waves', '3'
    UNION ALL SELECT 120595, 8046, 'lair_respawn_delay', '20000'
    UNION ALL SELECT 120596, 8046, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 120597, 8046, 'lair_creatures_respawn_delay', '20000'
    UNION ALL SELECT 120598, 8046, 'lair_slot_positions', '25.2,-42.8,-67.5'
    UNION ALL SELECT 120599, 8046, 'creature_xp', '0'
    UNION ALL SELECT 120600, 8046, 'creature_health', '1000'
    UNION ALL SELECT 120601, 8046, 'creature_strength', '1000'
    UNION ALL SELECT 120602, 8046, 'creature_constitution', '1000'
    UNION ALL SELECT 120603, 8046, 'lair_replaces_at_once', '1'
    UNION ALL SELECT 120604, 8047, 'lair_cell', '5995566'
    UNION ALL SELECT 120605, 8047, 'lair_fix_position', '1'
    UNION ALL SELECT 120606, 8047, 'lair_invisible', '1'
    UNION ALL SELECT 120607, 8047, 'lair_wave_size', '1'
    UNION ALL SELECT 120608, 8047, 'lair_passive_waves', '3'
    UNION ALL SELECT 120609, 8047, 'lair_respawn_delay', '30000'
    UNION ALL SELECT 120610, 8047, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 120611, 8047, 'lair_creatures_respawn_delay', '30000'
    UNION ALL SELECT 120612, 8047, 'lair_slot_positions', '53.2,-68.0,-43.5'
    UNION ALL SELECT 120613, 8047, 'creature_xp', '0'
    UNION ALL SELECT 120614, 8047, 'creature_health', '1000'
    UNION ALL SELECT 120615, 8047, 'creature_strength', '1000'
    UNION ALL SELECT 120616, 8047, 'creature_constitution', '1000'
    UNION ALL SELECT 120617, 8047, 'lair_replaces_at_once', '1'
    UNION ALL SELECT 120618, 8048, 'lair_cell', '5995567'
    UNION ALL SELECT 120619, 8048, 'lair_fix_position', '1'
    UNION ALL SELECT 120620, 8048, 'lair_invisible', '1'
    UNION ALL SELECT 120621, 8048, 'lair_wave_size', '2'
    UNION ALL SELECT 120622, 8048, 'lair_passive_waves', '3'
    UNION ALL SELECT 120623, 8048, 'lair_respawn_delay', '30000'
    UNION ALL SELECT 120624, 8048, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 120625, 8048, 'lair_creatures_respawn_delay', '30000'
    UNION ALL SELECT 120626, 8048, 'lair_slot_positions', '78.5,-70.3,-43.7;80.3,-70.3,-43.7'
    UNION ALL SELECT 120627, 8048, 'creature_xp', '0'
    UNION ALL SELECT 120628, 8048, 'creature_health', '1000'
    UNION ALL SELECT 120629, 8048, 'creature_strength', '1000'
    UNION ALL SELECT 120630, 8048, 'creature_constitution', '1000'
    UNION ALL SELECT 120631, 8048, 'lair_replaces_at_once', '1'
    UNION ALL SELECT 120632, 8049, 'lair_cell', '5995567'
    UNION ALL SELECT 120633, 8049, 'lair_fix_position', '1'
    UNION ALL SELECT 120634, 8049, 'lair_invisible', '1'
    UNION ALL SELECT 120635, 8049, 'lair_wave_size', '2'
    UNION ALL SELECT 120636, 8049, 'lair_passive_waves', '3'
    UNION ALL SELECT 120637, 8049, 'lair_respawn_delay', '30000'
    UNION ALL SELECT 120638, 8049, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 120639, 8049, 'lair_creatures_respawn_delay', '30000'
    UNION ALL SELECT 120640, 8049, 'lair_slot_positions', '86.5,-62.3,-17.7;88.3,-62.3,-17.7'
    UNION ALL SELECT 120641, 8049, 'creature_xp', '0'
    UNION ALL SELECT 120642, 8049, 'creature_health', '1000'
    UNION ALL SELECT 120643, 8049, 'creature_strength', '1000'
    UNION ALL SELECT 120644, 8049, 'creature_constitution', '1000'
    UNION ALL SELECT 120645, 8049, 'lair_replaces_at_once', '1'
    UNION ALL SELECT 120646, 8050, 'lair_cell', '5995567'
    UNION ALL SELECT 120647, 8050, 'lair_fix_position', '1'
    UNION ALL SELECT 120648, 8050, 'lair_invisible', '1'
    UNION ALL SELECT 120649, 8050, 'lair_wave_size', '1'
    UNION ALL SELECT 120650, 8050, 'lair_passive_waves', '3'
    UNION ALL SELECT 120651, 8050, 'lair_respawn_delay', '30000'
    UNION ALL SELECT 120652, 8050, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 120653, 8050, 'lair_creatures_respawn_delay', '30000'
    UNION ALL SELECT 120654, 8050, 'lair_slot_positions', '67.4,-56.7,-13.7'
    UNION ALL SELECT 120655, 8050, 'creature_xp', '0'
    UNION ALL SELECT 120656, 8050, 'creature_health', '1000'
    UNION ALL SELECT 120657, 8050, 'creature_strength', '1000'
    UNION ALL SELECT 120658, 8050, 'creature_constitution', '1000'
    UNION ALL SELECT 120659, 8050, 'lair_replaces_at_once', '1'
    UNION ALL SELECT 120660, 8051, 'lair_cell', '5995568'
    UNION ALL SELECT 120661, 8051, 'lair_fix_position', '1'
    UNION ALL SELECT 120662, 8051, 'lair_invisible', '1'
    UNION ALL SELECT 120663, 8051, 'lair_wave_size', '2'
    UNION ALL SELECT 120664, 8051, 'lair_passive_waves', '3'
    UNION ALL SELECT 120665, 8051, 'lair_respawn_delay', '45000'
    UNION ALL SELECT 120666, 8051, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 120667, 8051, 'lair_creatures_respawn_delay', '45000'
    UNION ALL SELECT 120668, 8051, 'lair_slot_positions', '69.5,-75.1,-62.4;71.3,-75.1,-62.4'
    UNION ALL SELECT 120669, 8051, 'creature_xp', '0'
    UNION ALL SELECT 120670, 8051, 'creature_health', '1000'
    UNION ALL SELECT 120671, 8051, 'creature_strength', '1000'
    UNION ALL SELECT 120672, 8051, 'creature_constitution', '1000'
    UNION ALL SELECT 120673, 8051, 'lair_replaces_at_once', '1'
    UNION ALL SELECT 120674, 8052, 'lair_cell', '5995568'
    UNION ALL SELECT 120675, 8052, 'lair_fix_position', '1'
    UNION ALL SELECT 120676, 8052, 'lair_invisible', '1'
    UNION ALL SELECT 120677, 8052, 'lair_wave_size', '1'
    UNION ALL SELECT 120678, 8052, 'lair_passive_waves', '3'
    UNION ALL SELECT 120679, 8052, 'lair_respawn_delay', '45000'
    UNION ALL SELECT 120680, 8052, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 120681, 8052, 'lair_creatures_respawn_delay', '45000'
    UNION ALL SELECT 120682, 8052, 'lair_slot_positions', '90.4,-76.7,-62.4'
    UNION ALL SELECT 120683, 8052, 'creature_xp', '0'
    UNION ALL SELECT 120684, 8052, 'creature_health', '1000'
    UNION ALL SELECT 120685, 8052, 'creature_strength', '1000'
    UNION ALL SELECT 120686, 8052, 'creature_constitution', '1000'
    UNION ALL SELECT 120687, 8052, 'lair_replaces_at_once', '1'
    UNION ALL SELECT 120688, 8053, 'lair_cell', '5995569'
    UNION ALL SELECT 120689, 8053, 'lair_fix_position', '1'
    UNION ALL SELECT 120690, 8053, 'lair_invisible', '1'
    UNION ALL SELECT 120691, 8053, 'lair_wave_size', '1'
    UNION ALL SELECT 120692, 8053, 'lair_passive_waves', '3'
    UNION ALL SELECT 120693, 8053, 'lair_respawn_delay', '60000'
    UNION ALL SELECT 120694, 8053, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 120695, 8053, 'lair_creatures_respawn_delay', '60000'
    UNION ALL SELECT 120696, 8053, 'lair_slot_positions', '83.9,-78.0,-96.2'
    UNION ALL SELECT 120697, 8053, 'creature_xp', '0'
    UNION ALL SELECT 120698, 8053, 'creature_health', '1000'
    UNION ALL SELECT 120699, 8053, 'creature_strength', '1000'
    UNION ALL SELECT 120700, 8053, 'creature_constitution', '1000'
    UNION ALL SELECT 120701, 8053, 'lair_replaces_at_once', '1'
    UNION ALL SELECT 120702, 8054, 'lair_cell', '5995569'
    UNION ALL SELECT 120703, 8054, 'lair_fix_position', '1'
    UNION ALL SELECT 120704, 8054, 'lair_invisible', '1'
    UNION ALL SELECT 120705, 8054, 'lair_wave_size', '1'
    UNION ALL SELECT 120706, 8054, 'lair_passive_waves', '3'
    UNION ALL SELECT 120707, 8054, 'lair_respawn_delay', '60000'
    UNION ALL SELECT 120708, 8054, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 120709, 8054, 'lair_creatures_respawn_delay', '60000'
    UNION ALL SELECT 120710, 8054, 'lair_slot_positions', '93.9,-66.2,-116.2'
    UNION ALL SELECT 120711, 8054, 'creature_xp', '0'
    UNION ALL SELECT 120712, 8054, 'creature_health', '1000'
    UNION ALL SELECT 120713, 8054, 'creature_strength', '1000'
    UNION ALL SELECT 120714, 8054, 'creature_constitution', '1000'
    UNION ALL SELECT 120715, 8054, 'lair_replaces_at_once', '1'
    UNION ALL SELECT 120716, 8055, 'lair_cell', '5995570'
    UNION ALL SELECT 120717, 8055, 'lair_fix_position', '1'
    UNION ALL SELECT 120718, 8055, 'lair_invisible', '1'
    UNION ALL SELECT 120719, 8055, 'lair_wave_size', '1'
    UNION ALL SELECT 120720, 8055, 'lair_passive_waves', '3'
    UNION ALL SELECT 120721, 8055, 'lair_respawn_delay', '60000'
    UNION ALL SELECT 120722, 8055, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 120723, 8055, 'lair_creatures_respawn_delay', '60000'
    UNION ALL SELECT 120724, 8055, 'lair_slot_positions', '62.8,-66.5,-133.9'
    UNION ALL SELECT 120725, 8055, 'creature_xp', '0'
    UNION ALL SELECT 120726, 8055, 'creature_health', '1000'
    UNION ALL SELECT 120727, 8055, 'creature_strength', '1000'
    UNION ALL SELECT 120728, 8055, 'creature_constitution', '1000'
    UNION ALL SELECT 120729, 8055, 'lair_replaces_at_once', '1'
    UNION ALL SELECT 120730, 8056, 'lair_cell', '5995571'
    UNION ALL SELECT 120731, 8056, 'lair_fix_position', '1'
    UNION ALL SELECT 120732, 8056, 'lair_invisible', '1'
    UNION ALL SELECT 120733, 8056, 'lair_wave_size', '1'
    UNION ALL SELECT 120734, 8056, 'lair_passive_waves', '3'
    UNION ALL SELECT 120735, 8056, 'lair_respawn_delay', '120000'
    UNION ALL SELECT 120736, 8056, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 120737, 8056, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 120738, 8056, 'lair_slot_positions', '86.3,-66.8,-138.0'
    UNION ALL SELECT 120739, 8056, 'creature_xp', '0'
    UNION ALL SELECT 120740, 8056, 'creature_health', '1000'
    UNION ALL SELECT 120741, 8056, 'creature_strength', '1000'
    UNION ALL SELECT 120742, 8056, 'creature_constitution', '1000'
    UNION ALL SELECT 120743, 8056, 'lair_replaces_at_once', '1'
    UNION ALL SELECT 120744, 8057, 'lair_cell', '5995572'
    UNION ALL SELECT 120745, 8057, 'lair_fix_position', '1'
    UNION ALL SELECT 120746, 8057, 'lair_invisible', '1'
    UNION ALL SELECT 120747, 8057, 'lair_wave_size', '1'
    UNION ALL SELECT 120748, 8057, 'lair_passive_waves', '3'
    UNION ALL SELECT 120749, 8057, 'lair_respawn_delay', '120000'
    UNION ALL SELECT 120750, 8057, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 120751, 8057, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 120752, 8057, 'lair_slot_positions', '138.1,-67.3,-92.3'
    UNION ALL SELECT 120753, 8057, 'creature_xp', '0'
    UNION ALL SELECT 120754, 8057, 'creature_health', '1000'
    UNION ALL SELECT 120755, 8057, 'creature_strength', '1000'
    UNION ALL SELECT 120756, 8057, 'creature_constitution', '1000'
    UNION ALL SELECT 120757, 8057, 'lair_replaces_at_once', '1'
    UNION ALL SELECT 120758, 8058, 'lair_cell', '5995572'
    UNION ALL SELECT 120759, 8058, 'lair_fix_position', '1'
    UNION ALL SELECT 120760, 8058, 'lair_invisible', '1'
    UNION ALL SELECT 120761, 8058, 'lair_wave_size', '1'
    UNION ALL SELECT 120762, 8058, 'lair_passive_waves', '3'
    UNION ALL SELECT 120763, 8058, 'lair_respawn_delay', '120000'
    UNION ALL SELECT 120764, 8058, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 120765, 8058, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 120766, 8058, 'lair_slot_positions', '140.1,-66.5,-122.3'
    UNION ALL SELECT 120767, 8058, 'creature_xp', '0'
    UNION ALL SELECT 120768, 8058, 'creature_health', '1000'
    UNION ALL SELECT 120769, 8058, 'creature_strength', '1000'
    UNION ALL SELECT 120770, 8058, 'creature_constitution', '1000'
    UNION ALL SELECT 120771, 8058, 'lair_replaces_at_once', '1'
    UNION ALL SELECT 120772, 8059, 'lair_cell', '5995574'
    UNION ALL SELECT 120773, 8059, 'lair_fix_position', '1'
    UNION ALL SELECT 120774, 8059, 'lair_invisible', '1'
    UNION ALL SELECT 120775, 8059, 'lair_wave_size', '2'
    UNION ALL SELECT 120776, 8059, 'lair_passive_waves', '3'
    UNION ALL SELECT 120777, 8059, 'lair_respawn_delay', '60000'
    UNION ALL SELECT 120778, 8059, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 120779, 8059, 'lair_creatures_respawn_delay', '60000'
    UNION ALL SELECT 120780, 8059, 'lair_slot_positions', '50.2,-48.9,-101.4;52.0,-48.9,-101.4'
    UNION ALL SELECT 120781, 8059, 'creature_xp', '0'
    UNION ALL SELECT 120782, 8059, 'creature_health', '1000'
    UNION ALL SELECT 120783, 8059, 'creature_strength', '1000'
    UNION ALL SELECT 120784, 8059, 'creature_constitution', '1000'
    UNION ALL SELECT 120785, 8059, 'lair_replaces_at_once', '1'
    UNION ALL SELECT 120786, 8060, 'lair_cell', '5995574'
    UNION ALL SELECT 120787, 8060, 'lair_fix_position', '1'
    UNION ALL SELECT 120788, 8060, 'lair_invisible', '1'
    UNION ALL SELECT 120789, 8060, 'lair_wave_size', '1'
    UNION ALL SELECT 120790, 8060, 'lair_passive_waves', '3'
    UNION ALL SELECT 120791, 8060, 'lair_respawn_delay', '60000'
    UNION ALL SELECT 120792, 8060, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 120793, 8060, 'lair_creatures_respawn_delay', '60000'
    UNION ALL SELECT 120794, 8060, 'lair_slot_positions', '51.1,-51.3,-81.4'
    UNION ALL SELECT 120795, 8060, 'creature_xp', '0'
    UNION ALL SELECT 120796, 8060, 'creature_health', '1000'
    UNION ALL SELECT 120797, 8060, 'creature_strength', '1000'
    UNION ALL SELECT 120798, 8060, 'creature_constitution', '1000'
    UNION ALL SELECT 120799, 8060, 'lair_replaces_at_once', '1'
    UNION ALL SELECT 120800, 8061, 'lair_cell', '5995569'
    UNION ALL SELECT 120801, 8061, 'lair_fix_position', '1'
    UNION ALL SELECT 120802, 8061, 'lair_invisible', '1'
    UNION ALL SELECT 120803, 8061, 'lair_wave_size', '2'
    UNION ALL SELECT 120804, 8061, 'lair_passive_waves', '3'
    UNION ALL SELECT 120805, 8061, 'lair_respawn_delay', '60000'
    UNION ALL SELECT 120806, 8061, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 120807, 8061, 'lair_creatures_respawn_delay', '60000'
    UNION ALL SELECT 120808, 8061, 'lair_slot_positions', '87.0,-46.4,-112.2;88.8,-46.4,-112.2'
    UNION ALL SELECT 120809, 8061, 'creature_xp', '0'
    UNION ALL SELECT 120810, 8061, 'creature_health', '1000'
    UNION ALL SELECT 120811, 8061, 'creature_strength', '1000'
    UNION ALL SELECT 120812, 8061, 'creature_constitution', '1000'
    UNION ALL SELECT 120813, 8061, 'lair_replaces_at_once', '1'
    UNION ALL SELECT 120814, 8062, 'lair_cell', '5995575'
    UNION ALL SELECT 120815, 8062, 'lair_fix_position', '1'
    UNION ALL SELECT 120816, 8062, 'lair_invisible', '1'
    UNION ALL SELECT 120817, 8062, 'lair_wave_size', '1'
    UNION ALL SELECT 120818, 8062, 'lair_passive_waves', '3'
    UNION ALL SELECT 120819, 8062, 'lair_respawn_delay', '60000'
    UNION ALL SELECT 120820, 8062, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 120821, 8062, 'lair_creatures_respawn_delay', '60000'
    UNION ALL SELECT 120822, 8062, 'lair_slot_positions', '91.0,-46.4,-134.0'
    UNION ALL SELECT 120823, 8062, 'creature_xp', '0'
    UNION ALL SELECT 120824, 8062, 'creature_health', '1000'
    UNION ALL SELECT 120825, 8062, 'creature_strength', '1000'
    UNION ALL SELECT 120826, 8062, 'creature_constitution', '1000'
    UNION ALL SELECT 120827, 8062, 'lair_replaces_at_once', '1'
  ) v INNER JOIN attributes a ON (a.name = v.name);

SET FOREIGN_KEY_CHECKS = @hero_checks;

-- the hermit's quest and the four marks: each can be done before or after his, in any order
INSERT IGNORE INTO quest_definitions (quest_id, name) VALUES
  (201, 'hero_hermit'),
  (202, 'hero_altruism'),
  (203, 'hero_intellect'),
  (204, 'hero_courage'),
  (205, 'hero_honor');

INSERT IGNORE INTO quest_rewards (quest_id, step, place, kind, what, item_family, item_type, amount) VALUES
  (201, 2, 0, 'badge', 'poi_heromark', 0, 0, 1),
  (201, 3, 0, 'item', '', 7, 1135, 1),
  (202, 1, 0, 'badge', 'poi_factoryliberation', 0, 0, 1),
  (202, 2, 0, 'item', '', 9, 5003, 1),
  (203, 1, 0, 'badge', 'poi_twoliars', 0, 0, 1),
  (203, 2, 0, 'item', '', 9, 5006, 1),
  (204, 1, 0, 'badge', 'poi_rabidbeast', 0, 0, 1),
  (204, 2, 0, 'item', '', 9, 5004, 1),
  (205, 2, 0, 'badge', 'poi_prisonbreak', 0, 0, 1),
  (205, 3, 0, 'item', '', 9, 5005, 1);

-- Who is met somewhere on the planet, at one place at a time: how long they stay, and how long it takes until they
-- are somewhere else. Players of 2004 looked for days; the times are our own choice, a server sets them here.
CREATE TABLE IF NOT EXISTS quest_wanderers (
  name VARCHAR(32) NOT NULL PRIMARY KEY,
  planet_id INT(10) UNSIGNED NOT NULL,
  stays_seconds INT(10) UNSIGNED NOT NULL COMMENT 'longer if somebody is busy with them',
  next_from_seconds INT(10) UNSIGNED NOT NULL COMMENT 'after they have gone: at least so long',
  next_to_seconds INT(10) UNSIGNED NOT NULL COMMENT '... and at most'
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

CREATE TABLE IF NOT EXISTS quest_wanderer_places (
  name VARCHAR(32) NOT NULL COMMENT 'quest_wanderers',
  x FLOAT NOT NULL,
  z FLOAT NOT NULL,
  PRIMARY KEY (name, x, z)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

INSERT IGNORE INTO quest_wanderers (name, planet_id, stays_seconds, next_from_seconds, next_to_seconds) VALUES
  ('hero_farmer', 8, 2700, 600, 1200),
  ('hero_smugglers', 8, 2700, 600, 1200),
  ('hero_boar', 8, 2700, 600, 1200),
  ('hero_pirates', 8, 2700, 600, 1200);

INSERT IGNORE INTO quest_wanderer_places (name, x, z) VALUES
  ('hero_farmer', -483, 2355),
  ('hero_farmer', -495, 4540),
  ('hero_farmer', -1080, -2803),
  ('hero_farmer', 729, -1695),
  ('hero_farmer', 820, 1925),
  ('hero_farmer', 997, 1830),
  ('hero_farmer', 1003, 1240),
  ('hero_farmer', 1244, 1406),
  ('hero_farmer', 1525, 1210),
  ('hero_farmer', 1839, 966),
  ('hero_farmer', 2123, 1291),
  ('hero_farmer', 2141, 691),
  ('hero_farmer', 2168, 1293),
  ('hero_farmer', 2371, 1072),
  ('hero_farmer', 2437, 1421),
  ('hero_farmer', 2439, 1294),
  ('hero_farmer', 2470, 1394),
  ('hero_farmer', 2478, 687),
  ('hero_farmer', 2488, 1676),
  ('hero_farmer', 2494, 1714),
  ('hero_farmer', 2511, 1357),
  ('hero_farmer', 2545, 1741),
  ('hero_farmer', 2555, 1174),
  ('hero_farmer', 2560, 1324),
  ('hero_farmer', 2570, 1164),
  ('hero_farmer', 2778, 1507),
  ('hero_farmer', 2847, 1290),
  ('hero_farmer', 3196, 1272),
  ('hero_farmer', 3303, 1107),
  ('hero_farmer', 3640, -44),
  ('hero_farmer', 4352, -3642),
  ('hero_farmer', 4549, -275),
  ('hero_farmer', 5100, 800),
  ('hero_farmer', 5377, -524),
  ('hero_farmer', 5838, -1199),
  ('hero_farmer', 5878, -853),
  ('hero_smugglers', 58, -5373),
  ('hero_smugglers', -1364, -3641),
  ('hero_smugglers', 3483, -4644),
  ('hero_smugglers', 1544, 3123),
  ('hero_smugglers', -2892, 2200),
  ('hero_smugglers', 3795, 2388),
  ('hero_smugglers', -5120, -6580),
  ('hero_boar', -860, 5090),
  ('hero_boar', -140, 4734),
  ('hero_boar', -159, 5040),
  ('hero_boar', -500, 4600),
  ('hero_boar', -581, 4982),
  ('hero_boar', -695, 4506),
  ('hero_boar', -730, 5160),
  ('hero_boar', -861, 4557),
  ('hero_boar', -883, 5341),
  ('hero_boar', -1059, 4984),
  ('hero_boar', -1264, 5379),
  ('hero_boar', 16, 4068),
  ('hero_boar', 197, 5428),
  ('hero_boar', -880, 5488),
  ('hero_boar', -994, 5400),
  ('hero_boar', -536, 4844),
  ('hero_boar', -958, 4664),
  ('hero_boar', -886, 5359),
  ('hero_boar', -1023, 5214),
  ('hero_boar', -318, 4477),
  ('hero_boar', -443, 4970),
  ('hero_boar', -1183, 4647),
  ('hero_boar', -575, 4985),
  ('hero_boar', -1618, 5272),
  ('hero_boar', -97, 5025),
  ('hero_boar', -471, 4715),
  ('hero_boar', -991, 5887),
  ('hero_boar', -998, 5240),
  ('hero_boar', -533, 4314),
  ('hero_boar', -1131, 6185),
  ('hero_pirates', 1082, -6247),
  ('hero_pirates', 2587, -5134),
  ('hero_pirates', 2749, -5156),
  ('hero_pirates', 4091, -4310),
  ('hero_pirates', 4531, -3910),
  ('hero_pirates', 4650, -3860),
  ('hero_pirates', 4835, -4845),
  ('hero_pirates', 5513, -5362),
  ('hero_pirates', 5680, -4131),
  ('hero_pirates', 5727, -5483),
  ('hero_pirates', 5800, -4792),
  ('hero_pirates', 5946, -5233),
  ('hero_pirates', 5966, -5224),
  ('hero_pirates', 6192, -4235),
  ('hero_pirates', 6390, -5220),
  ('hero_pirates', 6453, -4346),
  ('hero_pirates', 6355, -5110),
  ('hero_pirates', 5064, -4558),
  ('hero_pirates', 6540, -5372),
  ('hero_pirates', 4467, -5192),
  ('hero_pirates', 5267, -4349),
  ('hero_pirates', 6377, -4623),
  ('hero_pirates', 5912, -5135),
  ('hero_pirates', 4704, -4399),
  ('hero_pirates', 4612, -3969),
  ('hero_pirates', 4614, -4978),
  ('hero_pirates', 6337, -5325),
  ('hero_pirates', 4373, -3956),
  ('hero_pirates', 5930, -5933),
  ('hero_pirates', 6144, -4800);

INSERT INTO config_zone_scripts (planet_id, file, priority)
  SELECT 8, 'script/quests/hero_of_tatooine.cs', 0 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM config_zone_scripts WHERE planet_id = 8 AND file = 'script/quests/hero_of_tatooine.cs');
