-- The Death Watch bunker on Endor (docs/DEATH_WATCH.md), written by tools/reference/bunker_sql.py: edit that, not this. What its people say (keys of the
-- client's texts), its keys, parts and jetpack, who is in its rooms and what they carry, the Black Sun in the open. data/script/quests/bunker does the rest.
--
-- Needs migrations 230, 240, 243, 367 and 380. Safe to run twice; without it the bunker is empty and stands open, and Boba Fett has nothing to say.
USE swganh;

-- who is there
INSERT IGNORE INTO non_persistent_npcs (id, family, species_id, loot_group_id, type, stf_variable_id, stf_file_id, level, faction, posture, moodID, state, scale) VALUES
  (25501, 8, 1, 1, 'object/mobile/shared_dressed_kobola_miner_human_male_01.iff', 'death_watch_miner', 'mob/creature_names', 1, 1, 0, 0, 0, 1),
  (25502, 8, 1, 1, 'object/mobile/shared_dressed_spice_collective_miner_human_male_01.iff', 'death_watch_miner', 'mob/creature_names', 60, 1, 0, 0, 0, 1),
  (25503, 8, 1, 1, 'object/mobile/shared_21b_surgical_droid.iff', 'surgical_droid_21b', 'mob/creature_names', 1, 1, 0, 0, 0, 1),
  (25504, 8, 1, 1, 'object/mobile/shared_wed_treadwell.iff', 'wed_treadwell', 'mob/creature_names', 1, 1, 0, 0, 0, 1),
  (25505, 8, 1, 1, 'object/mobile/shared_dressed_commoner_artisan_sullustan_male_01.iff', 'death_watch_technician', 'mob/creature_names', 1, 1, 0, 0, 0, 1),
  (25506, 8, 1, 1, 'object/mobile/shared_warren_scientist_s01.iff', 'death_watch_scientist', 'mob/creature_names', 1, 1, 0, 0, 0, 1),
  (25507, 8, 1, 1, 'object/mobile/shared_dressed_commoner_tatooine_devaronian_male_03.iff', 'commoner', 'mob/creature_names', 1, 1, 0, 0, 0, 1),
  (25508, 8, 1, 1, 'object/mobile/shared_warren_research_scientist.iff', 'death_watch_scientist', 'mob/creature_names', 1, 1, 0, 0, 0, 1),
  (25509, 8, 1, 1, 'object/mobile/shared_dressed_kobola_miner_human_male_01.iff', 'death_watch_miner', 'mob/creature_names', 1, 1, 0, 0, 0, 1),
  (25510, 8, 1, 1, 'object/mobile/shared_r2.iff', 'r2', 'mob/creature_names', 1, 1, 0, 0, 0, 1),
  (25511, 8, 1, 1, 'object/mobile/shared_mouse_droid.iff', 'mouse_droid', 'mob/creature_names', 1, 1, 0, 0, 0, 1),
  (25512, 8, 1, 1, 'object/mobile/shared_wed_treadwell.iff', 'wed_treadwell', 'mob/creature_names', 60, 1, 0, 0, 0, 1),
  (25513, 8, 1, 1, 'object/mobile/shared_wed_treadwell.iff', 'wed_treadwell', 'mob/creature_names', 1, 1, 0, 0, 0, 1),
  (25514, 8, 1, 1, 'object/mobile/shared_wed_treadwell.iff', 'wed_treadwell', 'mob/creature_names', 1, 1, 0, 0, 0, 1),
  (25515, 8, 1, 1, 'object/mobile/shared_dressed_death_watch_silver.iff', 'mand_bunker_dthwatch_silver', 'mob/creature_names', 178, 1, 0, 0, 0, 1),
  (25516, 8, 1, 1, 'object/mobile/shared_dressed_death_watch_silver.iff', 'mand_bunker_dthwatch_silver', 'mob/creature_names', 178, 1, 0, 0, 0, 1),
  (25517, 8, 1, 1, 'object/mobile/shared_dressed_death_watch_silver.iff', 'mand_bunker_dthwatch_silver', 'mob/creature_names', 178, 1, 0, 0, 0, 1),
  (25518, 8, 1, 1, 'object/mobile/shared_dressed_death_watch_red.iff', 'mand_bunker_dthwatch_red', 'mob/creature_names', 121, 1, 0, 0, 0, 1),
  (25519, 8, 1, 1, 'object/mobile/shared_dressed_death_watch_grey.iff', 'mand_bunker_dthwatch_grey', 'mob/creature_names', 152, 1, 0, 0, 0, 1),
  (25520, 8, 1, 1, 'object/mobile/shared_dressed_death_watch_silver.iff', 'mand_bunker_dthwatch_silver', 'mob/creature_names', 178, 1, 0, 0, 0, 1),
  (25521, 8, 1, 1, 'object/mobile/shared_death_watch_s_battle_droid.iff', 'mand_bunker_super_battle_droid', 'mob/creature_names', 228, 1, 0, 0, 0, 1),
  (25522, 8, 1, 1, 'object/mobile/shared_death_watch_battle_droid.iff', 'mand_bunker_battle_droid', 'mob/creature_names', 134, 1, 0, 0, 0, 1),
  (25523, 8, 1, 1, 'object/mobile/shared_death_watch_battle_droid_02.iff', 'mand_bunker_battle_droid', 'mob/creature_names', 134, 1, 0, 0, 0, 1),
  (25524, 8, 1, 1, 'object/mobile/shared_death_watch_battle_droid_03.iff', 'mand_bunker_battle_droid', 'mob/creature_names', 134, 1, 0, 0, 0, 1),
  (25525, 8, 1, 1, 'object/mobile/shared_death_watch_s_battle_droid_02.iff', 'mand_bunker_super_battle_droid', 'mob/creature_names', 228, 1, 0, 0, 0, 1),
  (25526, 8, 1, 1, 'object/mobile/shared_dressed_death_watch_gold.iff', 'mand_bunker_dthwatch_gold', 'mob/creature_names', 221, 1, 0, 0, 0, 1),
  (25527, 8, 1, 1, 'object/mobile/shared_dressed_black_sun_thug.iff', 'mand_bunker_blksun_thug_int', 'mob/creature_names', 86, 1, 0, 0, 0, 1),
  (25528, 8, 1, 1, 'object/mobile/shared_dressed_black_sun_henchman.iff', 'mand_bunker_blksun_henchman_int', 'mob/creature_names', 76, 1, 0, 0, 0, 1),
  (25529, 8, 1, 1, 'object/mobile/shared_dressed_black_sun_guard.iff', 'mand_bunker_blksun_guard_int', 'mob/creature_names', 96, 1, 0, 0, 0, 1),
  (25530, 8, 1, 1, 'object/mobile/shared_dressed_black_sun_assassin.iff', 'mand_bunker_blksun_assassin_int', 'mob/creature_names', 107, 1, 0, 0, 0, 1),
  (25531, 8, 1, 1, 'object/mobile/shared_quenker_hue.iff', 'death_watch_quenker', 'mob/creature_names', 102, 1, 0, 0, 0, 1),
  (25532, 8, 1, 1, 'object/mobile/shared_dressed_black_sun_thug.iff', 'mand_bunker_blksun_thug', 'mob/creature_names', 86, 1, 0, 0, 0, 1),
  (25533, 8, 1, 1, 'object/mobile/shared_dressed_black_sun_henchman.iff', 'mand_bunker_blksun_henchman', 'mob/creature_names', 76, 1, 0, 0, 0, 1),
  (25534, 8, 1, 1, 'object/mobile/shared_dressed_black_sun_guard.iff', 'mand_bunker_blksun_guard', 'mob/creature_names', 96, 1, 0, 0, 0, 1),
  (25535, 8, 1, 1, 'object/mobile/shared_dressed_black_sun_assassin.iff', 'mand_bunker_blksun_assassin', 'mob/creature_names', 107, 1, 0, 0, 0, 1);

INSERT IGNORE INTO non_persistent_npc_attributes (npc_id, attribute_id, value, `order`)
  SELECT v.id, a.id, v.value, 0 FROM (
    SELECT 25501 AS id, 'creature_health' AS name, '3000' AS value
    UNION ALL SELECT 25501, 'creature_action', '3000'
    UNION ALL SELECT 25501, 'creature_mind', '3000'
    UNION ALL SELECT 25501, 'creature_constitution', '3000'
    UNION ALL SELECT 25501, 'creature_focus', '3000'
    UNION ALL SELECT 25501, 'creature_quickness', '3000'
    UNION ALL SELECT 25501, 'creature_stamina', '3000'
    UNION ALL SELECT 25501, 'creature_strength', '3000'
    UNION ALL SELECT 25501, 'creature_willpower', '3000'
    UNION ALL SELECT 25501, 'creature_ham_min', '3000'
    UNION ALL SELECT 25501, 'creature_ham_max', '3000'
    UNION ALL SELECT 25501, 'creature_is_roaming', '0'
    UNION ALL SELECT 25501, 'creature_is_aggressive', '0'
    UNION ALL SELECT 25501, 'base_conversation', '2961'
    UNION ALL SELECT 25502, 'creature_health', '10000'
    UNION ALL SELECT 25502, 'creature_action', '10000'
    UNION ALL SELECT 25502, 'creature_mind', '10000'
    UNION ALL SELECT 25502, 'creature_constitution', '10000'
    UNION ALL SELECT 25502, 'creature_focus', '10000'
    UNION ALL SELECT 25502, 'creature_quickness', '10000'
    UNION ALL SELECT 25502, 'creature_stamina', '10000'
    UNION ALL SELECT 25502, 'creature_strength', '10000'
    UNION ALL SELECT 25502, 'creature_willpower', '10000'
    UNION ALL SELECT 25502, 'creature_ham_min', '9000'
    UNION ALL SELECT 25502, 'creature_ham_max', '11000'
    UNION ALL SELECT 25502, 'creature_is_roaming', '0'
    UNION ALL SELECT 25502, 'creature_is_aggressive', '0'
    UNION ALL SELECT 25502, 'creature_damage_min', '300'
    UNION ALL SELECT 25502, 'creature_damage_max', '420'
    UNION ALL SELECT 25502, 'creature_tohit', '55'
    UNION ALL SELECT 25502, 'creature_xp', '0'
    UNION ALL SELECT 25502, 'creature_social_group', 'Alum Miners'
    UNION ALL SELECT 25502, 'creature_group_assist', '1'
    UNION ALL SELECT 25502, 'Pack', '1'
    UNION ALL SELECT 25502, 'killer', '1'
    UNION ALL SELECT 25502, 'creature_attack_range', '12'
    UNION ALL SELECT 25502, 'armor_rating', 'None'
    UNION ALL SELECT 25502, 'cat_armor_vulnerability.armor_eff_elemental_acid', '-'
    UNION ALL SELECT 25502, 'cat_armor_effectiveness.armor_eff_blast', '0'
    UNION ALL SELECT 25502, 'cat_armor_effectiveness.armor_eff_elemental_cold', '0'
    UNION ALL SELECT 25502, 'cat_armor_effectiveness.armor_eff_elemental_electrical', '0'
    UNION ALL SELECT 25502, 'cat_armor_effectiveness.armor_eff_energy', '0'
    UNION ALL SELECT 25502, 'cat_armor_effectiveness.armor_eff_elemental_heat', '0'
    UNION ALL SELECT 25502, 'cat_armor_effectiveness.armor_eff_kinetic', '0'
    UNION ALL SELECT 25502, 'cat_armor_vulnerability.armor_eff_restraint', '-'
    UNION ALL SELECT 25502, 'cat_armor_effectiveness.armor_eff_stun', '0'
    UNION ALL SELECT 25502, 'base_conversation', '2962'
    UNION ALL SELECT 25503, 'creature_health', '3000'
    UNION ALL SELECT 25503, 'creature_action', '3000'
    UNION ALL SELECT 25503, 'creature_mind', '3000'
    UNION ALL SELECT 25503, 'creature_constitution', '3000'
    UNION ALL SELECT 25503, 'creature_focus', '3000'
    UNION ALL SELECT 25503, 'creature_quickness', '3000'
    UNION ALL SELECT 25503, 'creature_stamina', '3000'
    UNION ALL SELECT 25503, 'creature_strength', '3000'
    UNION ALL SELECT 25503, 'creature_willpower', '3000'
    UNION ALL SELECT 25503, 'creature_ham_min', '3000'
    UNION ALL SELECT 25503, 'creature_ham_max', '3000'
    UNION ALL SELECT 25503, 'creature_is_roaming', '0'
    UNION ALL SELECT 25503, 'creature_is_aggressive', '0'
    UNION ALL SELECT 25503, 'base_conversation', '2963'
    UNION ALL SELECT 25504, 'creature_health', '3000'
    UNION ALL SELECT 25504, 'creature_action', '3000'
    UNION ALL SELECT 25504, 'creature_mind', '3000'
    UNION ALL SELECT 25504, 'creature_constitution', '3000'
    UNION ALL SELECT 25504, 'creature_focus', '3000'
    UNION ALL SELECT 25504, 'creature_quickness', '3000'
    UNION ALL SELECT 25504, 'creature_stamina', '3000'
    UNION ALL SELECT 25504, 'creature_strength', '3000'
    UNION ALL SELECT 25504, 'creature_willpower', '3000'
    UNION ALL SELECT 25504, 'creature_ham_min', '3000'
    UNION ALL SELECT 25504, 'creature_ham_max', '3000'
    UNION ALL SELECT 25504, 'creature_is_roaming', '0'
    UNION ALL SELECT 25504, 'creature_is_aggressive', '0'
    UNION ALL SELECT 25504, 'base_conversation', '2964'
    UNION ALL SELECT 25505, 'creature_health', '3000'
    UNION ALL SELECT 25505, 'creature_action', '3000'
    UNION ALL SELECT 25505, 'creature_mind', '3000'
    UNION ALL SELECT 25505, 'creature_constitution', '3000'
    UNION ALL SELECT 25505, 'creature_focus', '3000'
    UNION ALL SELECT 25505, 'creature_quickness', '3000'
    UNION ALL SELECT 25505, 'creature_stamina', '3000'
    UNION ALL SELECT 25505, 'creature_strength', '3000'
    UNION ALL SELECT 25505, 'creature_willpower', '3000'
    UNION ALL SELECT 25505, 'creature_ham_min', '3000'
    UNION ALL SELECT 25505, 'creature_ham_max', '3000'
    UNION ALL SELECT 25505, 'creature_is_roaming', '0'
    UNION ALL SELECT 25505, 'creature_is_aggressive', '0'
    UNION ALL SELECT 25505, 'base_conversation', '2965'
    UNION ALL SELECT 25506, 'creature_health', '3000'
    UNION ALL SELECT 25506, 'creature_action', '3000'
    UNION ALL SELECT 25506, 'creature_mind', '3000'
    UNION ALL SELECT 25506, 'creature_constitution', '3000'
    UNION ALL SELECT 25506, 'creature_focus', '3000'
    UNION ALL SELECT 25506, 'creature_quickness', '3000'
    UNION ALL SELECT 25506, 'creature_stamina', '3000'
    UNION ALL SELECT 25506, 'creature_strength', '3000'
    UNION ALL SELECT 25506, 'creature_willpower', '3000'
    UNION ALL SELECT 25506, 'creature_ham_min', '3000'
    UNION ALL SELECT 25506, 'creature_ham_max', '3000'
    UNION ALL SELECT 25506, 'creature_is_roaming', '0'
    UNION ALL SELECT 25506, 'creature_is_aggressive', '0'
    UNION ALL SELECT 25506, 'base_conversation', '2966'
    UNION ALL SELECT 25507, 'creature_health', '3000'
    UNION ALL SELECT 25507, 'creature_action', '3000'
    UNION ALL SELECT 25507, 'creature_mind', '3000'
    UNION ALL SELECT 25507, 'creature_constitution', '3000'
    UNION ALL SELECT 25507, 'creature_focus', '3000'
    UNION ALL SELECT 25507, 'creature_quickness', '3000'
    UNION ALL SELECT 25507, 'creature_stamina', '3000'
    UNION ALL SELECT 25507, 'creature_strength', '3000'
    UNION ALL SELECT 25507, 'creature_willpower', '3000'
    UNION ALL SELECT 25507, 'creature_ham_min', '3000'
    UNION ALL SELECT 25507, 'creature_ham_max', '3000'
    UNION ALL SELECT 25507, 'creature_is_roaming', '0'
    UNION ALL SELECT 25507, 'creature_is_aggressive', '0'
    UNION ALL SELECT 25507, 'base_conversation', '2968'
    UNION ALL SELECT 25508, 'creature_health', '3000'
    UNION ALL SELECT 25508, 'creature_action', '3000'
    UNION ALL SELECT 25508, 'creature_mind', '3000'
    UNION ALL SELECT 25508, 'creature_constitution', '3000'
    UNION ALL SELECT 25508, 'creature_focus', '3000'
    UNION ALL SELECT 25508, 'creature_quickness', '3000'
    UNION ALL SELECT 25508, 'creature_stamina', '3000'
    UNION ALL SELECT 25508, 'creature_strength', '3000'
    UNION ALL SELECT 25508, 'creature_willpower', '3000'
    UNION ALL SELECT 25508, 'creature_ham_min', '3000'
    UNION ALL SELECT 25508, 'creature_ham_max', '3000'
    UNION ALL SELECT 25508, 'creature_is_roaming', '0'
    UNION ALL SELECT 25508, 'creature_is_aggressive', '0'
    UNION ALL SELECT 25508, 'base_conversation', '2969'
    UNION ALL SELECT 25509, 'creature_health', '3000'
    UNION ALL SELECT 25509, 'creature_action', '3000'
    UNION ALL SELECT 25509, 'creature_mind', '3000'
    UNION ALL SELECT 25509, 'creature_constitution', '3000'
    UNION ALL SELECT 25509, 'creature_focus', '3000'
    UNION ALL SELECT 25509, 'creature_quickness', '3000'
    UNION ALL SELECT 25509, 'creature_stamina', '3000'
    UNION ALL SELECT 25509, 'creature_strength', '3000'
    UNION ALL SELECT 25509, 'creature_willpower', '3000'
    UNION ALL SELECT 25509, 'creature_ham_min', '3000'
    UNION ALL SELECT 25509, 'creature_ham_max', '3000'
    UNION ALL SELECT 25509, 'creature_is_roaming', '0'
    UNION ALL SELECT 25509, 'creature_is_aggressive', '0'
    UNION ALL SELECT 25510, 'creature_health', '3000'
    UNION ALL SELECT 25510, 'creature_action', '3000'
    UNION ALL SELECT 25510, 'creature_mind', '3000'
    UNION ALL SELECT 25510, 'creature_constitution', '3000'
    UNION ALL SELECT 25510, 'creature_focus', '3000'
    UNION ALL SELECT 25510, 'creature_quickness', '3000'
    UNION ALL SELECT 25510, 'creature_stamina', '3000'
    UNION ALL SELECT 25510, 'creature_strength', '3000'
    UNION ALL SELECT 25510, 'creature_willpower', '3000'
    UNION ALL SELECT 25510, 'creature_ham_min', '3000'
    UNION ALL SELECT 25510, 'creature_ham_max', '3000'
    UNION ALL SELECT 25510, 'creature_is_roaming', '0'
    UNION ALL SELECT 25510, 'creature_is_aggressive', '0'
    UNION ALL SELECT 25511, 'creature_health', '3000'
    UNION ALL SELECT 25511, 'creature_action', '3000'
    UNION ALL SELECT 25511, 'creature_mind', '3000'
    UNION ALL SELECT 25511, 'creature_constitution', '3000'
    UNION ALL SELECT 25511, 'creature_focus', '3000'
    UNION ALL SELECT 25511, 'creature_quickness', '3000'
    UNION ALL SELECT 25511, 'creature_stamina', '3000'
    UNION ALL SELECT 25511, 'creature_strength', '3000'
    UNION ALL SELECT 25511, 'creature_willpower', '3000'
    UNION ALL SELECT 25511, 'creature_ham_min', '3000'
    UNION ALL SELECT 25511, 'creature_ham_max', '3000'
    UNION ALL SELECT 25511, 'creature_is_roaming', '0'
    UNION ALL SELECT 25511, 'creature_is_aggressive', '0'
    UNION ALL SELECT 25512, 'creature_health', '40000'
    UNION ALL SELECT 25512, 'creature_action', '40000'
    UNION ALL SELECT 25512, 'creature_mind', '40000'
    UNION ALL SELECT 25512, 'creature_constitution', '40000'
    UNION ALL SELECT 25512, 'creature_focus', '40000'
    UNION ALL SELECT 25512, 'creature_quickness', '40000'
    UNION ALL SELECT 25512, 'creature_stamina', '40000'
    UNION ALL SELECT 25512, 'creature_strength', '40000'
    UNION ALL SELECT 25512, 'creature_willpower', '40000'
    UNION ALL SELECT 25512, 'creature_ham_min', '40000'
    UNION ALL SELECT 25512, 'creature_ham_max', '40000'
    UNION ALL SELECT 25512, 'creature_is_roaming', '0'
    UNION ALL SELECT 25512, 'creature_is_aggressive', '0'
    UNION ALL SELECT 25512, 'creature_social_group', 'Alum Miners'
    UNION ALL SELECT 25512, 'creature_xp', '0'
    UNION ALL SELECT 25512, 'armor_rating', 'Light'
    UNION ALL SELECT 25513, 'creature_health', '3000'
    UNION ALL SELECT 25513, 'creature_action', '3000'
    UNION ALL SELECT 25513, 'creature_mind', '3000'
    UNION ALL SELECT 25513, 'creature_constitution', '3000'
    UNION ALL SELECT 25513, 'creature_focus', '3000'
    UNION ALL SELECT 25513, 'creature_quickness', '3000'
    UNION ALL SELECT 25513, 'creature_stamina', '3000'
    UNION ALL SELECT 25513, 'creature_strength', '3000'
    UNION ALL SELECT 25513, 'creature_willpower', '3000'
    UNION ALL SELECT 25513, 'creature_ham_min', '3000'
    UNION ALL SELECT 25513, 'creature_ham_max', '3000'
    UNION ALL SELECT 25513, 'creature_is_roaming', '0'
    UNION ALL SELECT 25513, 'creature_is_aggressive', '0'
    UNION ALL SELECT 25514, 'creature_health', '3000'
    UNION ALL SELECT 25514, 'creature_action', '3000'
    UNION ALL SELECT 25514, 'creature_mind', '3000'
    UNION ALL SELECT 25514, 'creature_constitution', '3000'
    UNION ALL SELECT 25514, 'creature_focus', '3000'
    UNION ALL SELECT 25514, 'creature_quickness', '3000'
    UNION ALL SELECT 25514, 'creature_stamina', '3000'
    UNION ALL SELECT 25514, 'creature_strength', '3000'
    UNION ALL SELECT 25514, 'creature_willpower', '3000'
    UNION ALL SELECT 25514, 'creature_ham_min', '3000'
    UNION ALL SELECT 25514, 'creature_ham_max', '3000'
    UNION ALL SELECT 25514, 'creature_is_roaming', '0'
    UNION ALL SELECT 25514, 'creature_is_aggressive', '0'
    UNION ALL SELECT 25515, 'creature_health', '175000'
    UNION ALL SELECT 25515, 'creature_action', '175000'
    UNION ALL SELECT 25515, 'creature_mind', '175000'
    UNION ALL SELECT 25515, 'creature_constitution', '175000'
    UNION ALL SELECT 25515, 'creature_focus', '175000'
    UNION ALL SELECT 25515, 'creature_quickness', '175000'
    UNION ALL SELECT 25515, 'creature_stamina', '175000'
    UNION ALL SELECT 25515, 'creature_strength', '175000'
    UNION ALL SELECT 25515, 'creature_willpower', '175000'
    UNION ALL SELECT 25515, 'creature_ham_min', '158000'
    UNION ALL SELECT 25515, 'creature_ham_max', '192000'
    UNION ALL SELECT 25515, 'creature_is_roaming', '0'
    UNION ALL SELECT 25515, 'creature_is_aggressive', '1'
    UNION ALL SELECT 25515, 'creature_damage_min', '1020'
    UNION ALL SELECT 25515, 'creature_damage_max', '1750'
    UNION ALL SELECT 25515, 'creature_tohit', '85'
    UNION ALL SELECT 25515, 'creature_xp', '16794'
    UNION ALL SELECT 25515, 'creature_social_group', 'Death Watch'
    UNION ALL SELECT 25515, 'creature_group_assist', '1'
    UNION ALL SELECT 25515, 'Pack', '1'
    UNION ALL SELECT 25515, 'killer', '1'
    UNION ALL SELECT 25515, 'creature_attack_range', '12'
    UNION ALL SELECT 25515, 'armor_rating', 'Medium'
    UNION ALL SELECT 25515, 'cat_armor_special_protection.armor_eff_elemental_acid', '100'
    UNION ALL SELECT 25515, 'cat_armor_special_protection.armor_eff_blast', '90'
    UNION ALL SELECT 25515, 'cat_armor_special_protection.armor_eff_elemental_cold', '45'
    UNION ALL SELECT 25515, 'cat_armor_special_protection.armor_eff_elemental_electrical', '45'
    UNION ALL SELECT 25515, 'cat_armor_special_protection.armor_eff_energy', '75'
    UNION ALL SELECT 25515, 'cat_armor_special_protection.armor_eff_elemental_heat', '80'
    UNION ALL SELECT 25515, 'cat_armor_special_protection.armor_eff_kinetic', '75'
    UNION ALL SELECT 25515, 'cat_armor_vulnerability.armor_eff_restraint', '-'
    UNION ALL SELECT 25515, 'cat_armor_special_protection.armor_eff_stun', '70'
    UNION ALL SELECT 25515, 'creature_weapon', 'object/weapon/ranged/rifle/shared_rifle_t21.iff'
    UNION ALL SELECT 25515, 'creature_damage_max_range', '64'
    UNION ALL SELECT 25515, 'creature_humanoid', '1'
    UNION ALL SELECT 25516, 'creature_health', '200000'
    UNION ALL SELECT 25516, 'creature_action', '200000'
    UNION ALL SELECT 25516, 'creature_mind', '200000'
    UNION ALL SELECT 25516, 'creature_constitution', '200000'
    UNION ALL SELECT 25516, 'creature_focus', '200000'
    UNION ALL SELECT 25516, 'creature_quickness', '200000'
    UNION ALL SELECT 25516, 'creature_stamina', '200000'
    UNION ALL SELECT 25516, 'creature_strength', '200000'
    UNION ALL SELECT 25516, 'creature_willpower', '200000'
    UNION ALL SELECT 25516, 'creature_ham_min', '180000'
    UNION ALL SELECT 25516, 'creature_ham_max', '220000'
    UNION ALL SELECT 25516, 'creature_is_roaming', '0'
    UNION ALL SELECT 25516, 'creature_is_aggressive', '1'
    UNION ALL SELECT 25516, 'creature_damage_min', '1020'
    UNION ALL SELECT 25516, 'creature_damage_max', '1750'
    UNION ALL SELECT 25516, 'creature_tohit', '85'
    UNION ALL SELECT 25516, 'creature_xp', '16794'
    UNION ALL SELECT 25516, 'creature_social_group', 'Death Watch'
    UNION ALL SELECT 25516, 'creature_group_assist', '1'
    UNION ALL SELECT 25516, 'Pack', '1'
    UNION ALL SELECT 25516, 'killer', '1'
    UNION ALL SELECT 25516, 'creature_attack_range', '12'
    UNION ALL SELECT 25516, 'armor_rating', 'Medium'
    UNION ALL SELECT 25516, 'cat_armor_special_protection.armor_eff_elemental_acid', '100'
    UNION ALL SELECT 25516, 'cat_armor_special_protection.armor_eff_blast', '90'
    UNION ALL SELECT 25516, 'cat_armor_special_protection.armor_eff_elemental_cold', '45'
    UNION ALL SELECT 25516, 'cat_armor_special_protection.armor_eff_elemental_electrical', '45'
    UNION ALL SELECT 25516, 'cat_armor_special_protection.armor_eff_energy', '75'
    UNION ALL SELECT 25516, 'cat_armor_special_protection.armor_eff_elemental_heat', '80'
    UNION ALL SELECT 25516, 'cat_armor_special_protection.armor_eff_kinetic', '75'
    UNION ALL SELECT 25516, 'cat_armor_vulnerability.armor_eff_restraint', '-'
    UNION ALL SELECT 25516, 'cat_armor_special_protection.armor_eff_stun', '70'
    UNION ALL SELECT 25516, 'creature_weapon', 'object/weapon/ranged/rifle/shared_rifle_t21.iff'
    UNION ALL SELECT 25516, 'creature_damage_max_range', '64'
    UNION ALL SELECT 25516, 'creature_humanoid', '1'
    UNION ALL SELECT 25517, 'creature_health', '200000'
    UNION ALL SELECT 25517, 'creature_action', '200000'
    UNION ALL SELECT 25517, 'creature_mind', '200000'
    UNION ALL SELECT 25517, 'creature_constitution', '200000'
    UNION ALL SELECT 25517, 'creature_focus', '200000'
    UNION ALL SELECT 25517, 'creature_quickness', '200000'
    UNION ALL SELECT 25517, 'creature_stamina', '200000'
    UNION ALL SELECT 25517, 'creature_strength', '200000'
    UNION ALL SELECT 25517, 'creature_willpower', '200000'
    UNION ALL SELECT 25517, 'creature_ham_min', '180000'
    UNION ALL SELECT 25517, 'creature_ham_max', '220000'
    UNION ALL SELECT 25517, 'creature_is_roaming', '0'
    UNION ALL SELECT 25517, 'creature_is_aggressive', '1'
    UNION ALL SELECT 25517, 'creature_damage_min', '1020'
    UNION ALL SELECT 25517, 'creature_damage_max', '1750'
    UNION ALL SELECT 25517, 'creature_tohit', '85'
    UNION ALL SELECT 25517, 'creature_xp', '16794'
    UNION ALL SELECT 25517, 'creature_social_group', 'Death Watch'
    UNION ALL SELECT 25517, 'creature_group_assist', '1'
    UNION ALL SELECT 25517, 'Pack', '1'
    UNION ALL SELECT 25517, 'killer', '1'
    UNION ALL SELECT 25517, 'creature_attack_range', '12'
    UNION ALL SELECT 25517, 'armor_rating', 'Medium'
    UNION ALL SELECT 25517, 'cat_armor_special_protection.armor_eff_elemental_acid', '100'
    UNION ALL SELECT 25517, 'cat_armor_special_protection.armor_eff_blast', '90'
    UNION ALL SELECT 25517, 'cat_armor_special_protection.armor_eff_elemental_cold', '45'
    UNION ALL SELECT 25517, 'cat_armor_special_protection.armor_eff_elemental_electrical', '45'
    UNION ALL SELECT 25517, 'cat_armor_special_protection.armor_eff_energy', '75'
    UNION ALL SELECT 25517, 'cat_armor_special_protection.armor_eff_elemental_heat', '80'
    UNION ALL SELECT 25517, 'cat_armor_special_protection.armor_eff_kinetic', '75'
    UNION ALL SELECT 25517, 'cat_armor_vulnerability.armor_eff_restraint', '-'
    UNION ALL SELECT 25517, 'cat_armor_special_protection.armor_eff_stun', '70'
    UNION ALL SELECT 25517, 'creature_weapon', 'object/weapon/ranged/rifle/shared_rifle_t21.iff'
    UNION ALL SELECT 25517, 'creature_damage_max_range', '64'
    UNION ALL SELECT 25517, 'creature_humanoid', '1'
    UNION ALL SELECT 25518, 'creature_health', '49000'
    UNION ALL SELECT 25518, 'creature_action', '49000'
    UNION ALL SELECT 25518, 'creature_mind', '49000'
    UNION ALL SELECT 25518, 'creature_constitution', '49000'
    UNION ALL SELECT 25518, 'creature_focus', '49000'
    UNION ALL SELECT 25518, 'creature_quickness', '49000'
    UNION ALL SELECT 25518, 'creature_stamina', '49000'
    UNION ALL SELECT 25518, 'creature_strength', '49000'
    UNION ALL SELECT 25518, 'creature_willpower', '49000'
    UNION ALL SELECT 25518, 'creature_ham_min', '44000'
    UNION ALL SELECT 25518, 'creature_ham_max', '54000'
    UNION ALL SELECT 25518, 'creature_is_roaming', '0'
    UNION ALL SELECT 25518, 'creature_is_aggressive', '1'
    UNION ALL SELECT 25518, 'creature_damage_min', '745'
    UNION ALL SELECT 25518, 'creature_damage_max', '1200'
    UNION ALL SELECT 25518, 'creature_tohit', '80'
    UNION ALL SELECT 25518, 'creature_xp', '11390'
    UNION ALL SELECT 25518, 'creature_social_group', 'Death Watch'
    UNION ALL SELECT 25518, 'creature_group_assist', '1'
    UNION ALL SELECT 25518, 'Pack', '1'
    UNION ALL SELECT 25518, 'killer', '1'
    UNION ALL SELECT 25518, 'creature_attack_range', '12'
    UNION ALL SELECT 25518, 'armor_rating', 'Medium'
    UNION ALL SELECT 25518, 'cat_armor_special_protection.armor_eff_elemental_acid', '100'
    UNION ALL SELECT 25518, 'cat_armor_special_protection.armor_eff_blast', '70'
    UNION ALL SELECT 25518, 'cat_armor_special_protection.armor_eff_elemental_cold', '30'
    UNION ALL SELECT 25518, 'cat_armor_special_protection.armor_eff_elemental_electrical', '30'
    UNION ALL SELECT 25518, 'cat_armor_special_protection.armor_eff_energy', '55'
    UNION ALL SELECT 25518, 'cat_armor_special_protection.armor_eff_elemental_heat', '60'
    UNION ALL SELECT 25518, 'cat_armor_special_protection.armor_eff_kinetic', '55'
    UNION ALL SELECT 25518, 'cat_armor_vulnerability.armor_eff_restraint', '-'
    UNION ALL SELECT 25518, 'cat_armor_special_protection.armor_eff_stun', '40'
    UNION ALL SELECT 25518, 'creature_weapon', 'object/weapon/ranged/carbine/shared_carbine_dh17.iff'
    UNION ALL SELECT 25518, 'creature_damage_max_range', '50'
    UNION ALL SELECT 25518, 'creature_humanoid', '1'
    UNION ALL SELECT 25519, 'creature_health', '90000'
    UNION ALL SELECT 25519, 'creature_action', '90000'
    UNION ALL SELECT 25519, 'creature_mind', '90000'
    UNION ALL SELECT 25519, 'creature_constitution', '90000'
    UNION ALL SELECT 25519, 'creature_focus', '90000'
    UNION ALL SELECT 25519, 'creature_quickness', '90000'
    UNION ALL SELECT 25519, 'creature_stamina', '90000'
    UNION ALL SELECT 25519, 'creature_strength', '90000'
    UNION ALL SELECT 25519, 'creature_willpower', '90000'
    UNION ALL SELECT 25519, 'creature_ham_min', '81000'
    UNION ALL SELECT 25519, 'creature_ham_max', '99000'
    UNION ALL SELECT 25519, 'creature_is_roaming', '0'
    UNION ALL SELECT 25519, 'creature_is_aggressive', '1'
    UNION ALL SELECT 25519, 'creature_damage_min', '895'
    UNION ALL SELECT 25519, 'creature_damage_max', '1500'
    UNION ALL SELECT 25519, 'creature_tohit', '85'
    UNION ALL SELECT 25519, 'creature_xp', '14314'
    UNION ALL SELECT 25519, 'creature_social_group', 'Death Watch'
    UNION ALL SELECT 25519, 'creature_group_assist', '1'
    UNION ALL SELECT 25519, 'Pack', '1'
    UNION ALL SELECT 25519, 'killer', '1'
    UNION ALL SELECT 25519, 'creature_attack_range', '12'
    UNION ALL SELECT 25519, 'armor_rating', 'Medium'
    UNION ALL SELECT 25519, 'cat_armor_special_protection.armor_eff_elemental_acid', '100'
    UNION ALL SELECT 25519, 'cat_armor_special_protection.armor_eff_blast', '70'
    UNION ALL SELECT 25519, 'cat_armor_special_protection.armor_eff_elemental_cold', '35'
    UNION ALL SELECT 25519, 'cat_armor_special_protection.armor_eff_elemental_electrical', '35'
    UNION ALL SELECT 25519, 'cat_armor_special_protection.armor_eff_energy', '65'
    UNION ALL SELECT 25519, 'cat_armor_special_protection.armor_eff_elemental_heat', '60'
    UNION ALL SELECT 25519, 'cat_armor_special_protection.armor_eff_kinetic', '65'
    UNION ALL SELECT 25519, 'cat_armor_vulnerability.armor_eff_restraint', '-'
    UNION ALL SELECT 25519, 'cat_armor_special_protection.armor_eff_stun', '50'
    UNION ALL SELECT 25519, 'creature_weapon', 'object/weapon/ranged/rifle/shared_rifle_t21.iff'
    UNION ALL SELECT 25519, 'creature_damage_max_range', '64'
    UNION ALL SELECT 25519, 'creature_humanoid', '1'
    UNION ALL SELECT 25520, 'creature_health', '131000'
    UNION ALL SELECT 25520, 'creature_action', '131000'
    UNION ALL SELECT 25520, 'creature_mind', '131000'
    UNION ALL SELECT 25520, 'creature_constitution', '131000'
    UNION ALL SELECT 25520, 'creature_focus', '131000'
    UNION ALL SELECT 25520, 'creature_quickness', '131000'
    UNION ALL SELECT 25520, 'creature_stamina', '131000'
    UNION ALL SELECT 25520, 'creature_strength', '131000'
    UNION ALL SELECT 25520, 'creature_willpower', '131000'
    UNION ALL SELECT 25520, 'creature_ham_min', '118000'
    UNION ALL SELECT 25520, 'creature_ham_max', '144000'
    UNION ALL SELECT 25520, 'creature_is_roaming', '0'
    UNION ALL SELECT 25520, 'creature_is_aggressive', '1'
    UNION ALL SELECT 25520, 'creature_damage_min', '1020'
    UNION ALL SELECT 25520, 'creature_damage_max', '1750'
    UNION ALL SELECT 25520, 'creature_tohit', '85'
    UNION ALL SELECT 25520, 'creature_xp', '16794'
    UNION ALL SELECT 25520, 'creature_social_group', 'Death Watch'
    UNION ALL SELECT 25520, 'creature_group_assist', '1'
    UNION ALL SELECT 25520, 'Pack', '1'
    UNION ALL SELECT 25520, 'killer', '1'
    UNION ALL SELECT 25520, 'creature_attack_range', '12'
    UNION ALL SELECT 25520, 'armor_rating', 'Medium'
    UNION ALL SELECT 25520, 'cat_armor_special_protection.armor_eff_elemental_acid', '100'
    UNION ALL SELECT 25520, 'cat_armor_special_protection.armor_eff_blast', '90'
    UNION ALL SELECT 25520, 'cat_armor_special_protection.armor_eff_elemental_cold', '45'
    UNION ALL SELECT 25520, 'cat_armor_special_protection.armor_eff_elemental_electrical', '45'
    UNION ALL SELECT 25520, 'cat_armor_special_protection.armor_eff_energy', '75'
    UNION ALL SELECT 25520, 'cat_armor_special_protection.armor_eff_elemental_heat', '80'
    UNION ALL SELECT 25520, 'cat_armor_special_protection.armor_eff_kinetic', '75'
    UNION ALL SELECT 25520, 'cat_armor_vulnerability.armor_eff_restraint', '-'
    UNION ALL SELECT 25520, 'cat_armor_special_protection.armor_eff_stun', '70'
    UNION ALL SELECT 25520, 'creature_weapon', 'object/weapon/ranged/rifle/shared_rifle_t21.iff'
    UNION ALL SELECT 25520, 'creature_damage_max_range', '64'
    UNION ALL SELECT 25520, 'creature_humanoid', '1'
    UNION ALL SELECT 25521, 'creature_health', '231000'
    UNION ALL SELECT 25521, 'creature_action', '231000'
    UNION ALL SELECT 25521, 'creature_mind', '231000'
    UNION ALL SELECT 25521, 'creature_constitution', '231000'
    UNION ALL SELECT 25521, 'creature_focus', '231000'
    UNION ALL SELECT 25521, 'creature_quickness', '231000'
    UNION ALL SELECT 25521, 'creature_stamina', '231000'
    UNION ALL SELECT 25521, 'creature_strength', '231000'
    UNION ALL SELECT 25521, 'creature_willpower', '231000'
    UNION ALL SELECT 25521, 'creature_ham_min', '208000'
    UNION ALL SELECT 25521, 'creature_ham_max', '254000'
    UNION ALL SELECT 25521, 'creature_is_roaming', '0'
    UNION ALL SELECT 25521, 'creature_is_aggressive', '1'
    UNION ALL SELECT 25521, 'creature_damage_min', '1270'
    UNION ALL SELECT 25521, 'creature_damage_max', '2250'
    UNION ALL SELECT 25521, 'creature_tohit', '90'
    UNION ALL SELECT 25521, 'creature_xp', '21630'
    UNION ALL SELECT 25521, 'creature_social_group', 'Death Watch'
    UNION ALL SELECT 25521, 'creature_group_assist', '1'
    UNION ALL SELECT 25521, 'Pack', '1'
    UNION ALL SELECT 25521, 'killer', '1'
    UNION ALL SELECT 25521, 'creature_attack_range', '10'
    UNION ALL SELECT 25521, 'armor_rating', 'Heavy'
    UNION ALL SELECT 25521, 'cat_armor_special_protection.armor_eff_elemental_acid', '40'
    UNION ALL SELECT 25521, 'cat_armor_special_protection.armor_eff_blast', '100'
    UNION ALL SELECT 25521, 'cat_armor_special_protection.armor_eff_elemental_cold', '100'
    UNION ALL SELECT 25521, 'cat_armor_special_protection.armor_eff_elemental_electrical', '25'
    UNION ALL SELECT 25521, 'cat_armor_special_protection.armor_eff_energy', '95'
    UNION ALL SELECT 25521, 'cat_armor_special_protection.armor_eff_elemental_heat', '60'
    UNION ALL SELECT 25521, 'cat_armor_special_protection.armor_eff_kinetic', '85'
    UNION ALL SELECT 25521, 'cat_armor_vulnerability.armor_eff_restraint', '-'
    UNION ALL SELECT 25521, 'cat_armor_special_protection.armor_eff_stun', '85'
    UNION ALL SELECT 25521, 'creature_weapon', 'object/weapon/ranged/droid/shared_droid_droideka_ranged.iff'
    UNION ALL SELECT 25521, 'creature_damage_max_range', '50'
    UNION ALL SELECT 25522, 'creature_health', '62000'
    UNION ALL SELECT 25522, 'creature_action', '62000'
    UNION ALL SELECT 25522, 'creature_mind', '62000'
    UNION ALL SELECT 25522, 'creature_constitution', '62000'
    UNION ALL SELECT 25522, 'creature_focus', '62000'
    UNION ALL SELECT 25522, 'creature_quickness', '62000'
    UNION ALL SELECT 25522, 'creature_stamina', '62000'
    UNION ALL SELECT 25522, 'creature_strength', '62000'
    UNION ALL SELECT 25522, 'creature_willpower', '62000'
    UNION ALL SELECT 25522, 'creature_ham_min', '56000'
    UNION ALL SELECT 25522, 'creature_ham_max', '68000'
    UNION ALL SELECT 25522, 'creature_is_roaming', '0'
    UNION ALL SELECT 25522, 'creature_is_aggressive', '1'
    UNION ALL SELECT 25522, 'creature_damage_min', '795'
    UNION ALL SELECT 25522, 'creature_damage_max', '1300'
    UNION ALL SELECT 25522, 'creature_tohit', '80'
    UNION ALL SELECT 25522, 'creature_xp', '12612'
    UNION ALL SELECT 25522, 'creature_social_group', 'Death Watch'
    UNION ALL SELECT 25522, 'creature_group_assist', '1'
    UNION ALL SELECT 25522, 'Pack', '1'
    UNION ALL SELECT 25522, 'killer', '1'
    UNION ALL SELECT 25522, 'creature_attack_range', '10'
    UNION ALL SELECT 25522, 'armor_rating', 'Medium'
    UNION ALL SELECT 25522, 'cat_armor_special_protection.armor_eff_elemental_acid', '40'
    UNION ALL SELECT 25522, 'cat_armor_special_protection.armor_eff_blast', '100'
    UNION ALL SELECT 25522, 'cat_armor_special_protection.armor_eff_elemental_cold', '100'
    UNION ALL SELECT 25522, 'cat_armor_special_protection.armor_eff_elemental_electrical', '25'
    UNION ALL SELECT 25522, 'cat_armor_special_protection.armor_eff_energy', '75'
    UNION ALL SELECT 25522, 'cat_armor_special_protection.armor_eff_elemental_heat', '60'
    UNION ALL SELECT 25522, 'cat_armor_special_protection.armor_eff_kinetic', '75'
    UNION ALL SELECT 25522, 'cat_armor_vulnerability.armor_eff_restraint', '-'
    UNION ALL SELECT 25522, 'cat_armor_special_protection.armor_eff_stun', '85'
    UNION ALL SELECT 25522, 'creature_weapon', 'object/weapon/ranged/carbine/shared_carbine_dh17.iff'
    UNION ALL SELECT 25522, 'creature_damage_max_range', '50'
    UNION ALL SELECT 25523, 'creature_health', '62000'
    UNION ALL SELECT 25523, 'creature_action', '62000'
    UNION ALL SELECT 25523, 'creature_mind', '62000'
    UNION ALL SELECT 25523, 'creature_constitution', '62000'
    UNION ALL SELECT 25523, 'creature_focus', '62000'
    UNION ALL SELECT 25523, 'creature_quickness', '62000'
    UNION ALL SELECT 25523, 'creature_stamina', '62000'
    UNION ALL SELECT 25523, 'creature_strength', '62000'
    UNION ALL SELECT 25523, 'creature_willpower', '62000'
    UNION ALL SELECT 25523, 'creature_ham_min', '56000'
    UNION ALL SELECT 25523, 'creature_ham_max', '68000'
    UNION ALL SELECT 25523, 'creature_is_roaming', '0'
    UNION ALL SELECT 25523, 'creature_is_aggressive', '1'
    UNION ALL SELECT 25523, 'creature_damage_min', '795'
    UNION ALL SELECT 25523, 'creature_damage_max', '1300'
    UNION ALL SELECT 25523, 'creature_tohit', '80'
    UNION ALL SELECT 25523, 'creature_xp', '12612'
    UNION ALL SELECT 25523, 'creature_social_group', 'Death Watch'
    UNION ALL SELECT 25523, 'creature_group_assist', '1'
    UNION ALL SELECT 25523, 'Pack', '1'
    UNION ALL SELECT 25523, 'killer', '1'
    UNION ALL SELECT 25523, 'creature_attack_range', '10'
    UNION ALL SELECT 25523, 'armor_rating', 'Medium'
    UNION ALL SELECT 25523, 'cat_armor_special_protection.armor_eff_elemental_acid', '40'
    UNION ALL SELECT 25523, 'cat_armor_special_protection.armor_eff_blast', '100'
    UNION ALL SELECT 25523, 'cat_armor_special_protection.armor_eff_elemental_cold', '100'
    UNION ALL SELECT 25523, 'cat_armor_special_protection.armor_eff_elemental_electrical', '25'
    UNION ALL SELECT 25523, 'cat_armor_special_protection.armor_eff_energy', '75'
    UNION ALL SELECT 25523, 'cat_armor_special_protection.armor_eff_elemental_heat', '60'
    UNION ALL SELECT 25523, 'cat_armor_special_protection.armor_eff_kinetic', '75'
    UNION ALL SELECT 25523, 'cat_armor_vulnerability.armor_eff_restraint', '-'
    UNION ALL SELECT 25523, 'cat_armor_special_protection.armor_eff_stun', '85'
    UNION ALL SELECT 25523, 'creature_weapon', 'object/weapon/ranged/carbine/shared_carbine_dh17.iff'
    UNION ALL SELECT 25523, 'creature_damage_max_range', '50'
    UNION ALL SELECT 25524, 'creature_health', '62000'
    UNION ALL SELECT 25524, 'creature_action', '62000'
    UNION ALL SELECT 25524, 'creature_mind', '62000'
    UNION ALL SELECT 25524, 'creature_constitution', '62000'
    UNION ALL SELECT 25524, 'creature_focus', '62000'
    UNION ALL SELECT 25524, 'creature_quickness', '62000'
    UNION ALL SELECT 25524, 'creature_stamina', '62000'
    UNION ALL SELECT 25524, 'creature_strength', '62000'
    UNION ALL SELECT 25524, 'creature_willpower', '62000'
    UNION ALL SELECT 25524, 'creature_ham_min', '56000'
    UNION ALL SELECT 25524, 'creature_ham_max', '68000'
    UNION ALL SELECT 25524, 'creature_is_roaming', '0'
    UNION ALL SELECT 25524, 'creature_is_aggressive', '1'
    UNION ALL SELECT 25524, 'creature_damage_min', '795'
    UNION ALL SELECT 25524, 'creature_damage_max', '1300'
    UNION ALL SELECT 25524, 'creature_tohit', '80'
    UNION ALL SELECT 25524, 'creature_xp', '12612'
    UNION ALL SELECT 25524, 'creature_social_group', 'Death Watch'
    UNION ALL SELECT 25524, 'creature_group_assist', '1'
    UNION ALL SELECT 25524, 'Pack', '1'
    UNION ALL SELECT 25524, 'killer', '1'
    UNION ALL SELECT 25524, 'creature_attack_range', '10'
    UNION ALL SELECT 25524, 'armor_rating', 'Medium'
    UNION ALL SELECT 25524, 'cat_armor_special_protection.armor_eff_elemental_acid', '40'
    UNION ALL SELECT 25524, 'cat_armor_special_protection.armor_eff_blast', '100'
    UNION ALL SELECT 25524, 'cat_armor_special_protection.armor_eff_elemental_cold', '100'
    UNION ALL SELECT 25524, 'cat_armor_special_protection.armor_eff_elemental_electrical', '25'
    UNION ALL SELECT 25524, 'cat_armor_special_protection.armor_eff_energy', '75'
    UNION ALL SELECT 25524, 'cat_armor_special_protection.armor_eff_elemental_heat', '60'
    UNION ALL SELECT 25524, 'cat_armor_special_protection.armor_eff_kinetic', '75'
    UNION ALL SELECT 25524, 'cat_armor_vulnerability.armor_eff_restraint', '-'
    UNION ALL SELECT 25524, 'cat_armor_special_protection.armor_eff_stun', '85'
    UNION ALL SELECT 25524, 'creature_weapon', 'object/weapon/ranged/carbine/shared_carbine_dh17.iff'
    UNION ALL SELECT 25524, 'creature_damage_max_range', '50'
    UNION ALL SELECT 25525, 'creature_health', '231000'
    UNION ALL SELECT 25525, 'creature_action', '231000'
    UNION ALL SELECT 25525, 'creature_mind', '231000'
    UNION ALL SELECT 25525, 'creature_constitution', '231000'
    UNION ALL SELECT 25525, 'creature_focus', '231000'
    UNION ALL SELECT 25525, 'creature_quickness', '231000'
    UNION ALL SELECT 25525, 'creature_stamina', '231000'
    UNION ALL SELECT 25525, 'creature_strength', '231000'
    UNION ALL SELECT 25525, 'creature_willpower', '231000'
    UNION ALL SELECT 25525, 'creature_ham_min', '208000'
    UNION ALL SELECT 25525, 'creature_ham_max', '254000'
    UNION ALL SELECT 25525, 'creature_is_roaming', '0'
    UNION ALL SELECT 25525, 'creature_is_aggressive', '1'
    UNION ALL SELECT 25525, 'creature_damage_min', '1270'
    UNION ALL SELECT 25525, 'creature_damage_max', '2250'
    UNION ALL SELECT 25525, 'creature_tohit', '90'
    UNION ALL SELECT 25525, 'creature_xp', '21630'
    UNION ALL SELECT 25525, 'creature_social_group', 'Death Watch'
    UNION ALL SELECT 25525, 'creature_group_assist', '1'
    UNION ALL SELECT 25525, 'Pack', '1'
    UNION ALL SELECT 25525, 'killer', '1'
    UNION ALL SELECT 25525, 'creature_attack_range', '10'
    UNION ALL SELECT 25525, 'armor_rating', 'Heavy'
    UNION ALL SELECT 25525, 'cat_armor_special_protection.armor_eff_elemental_acid', '40'
    UNION ALL SELECT 25525, 'cat_armor_special_protection.armor_eff_blast', '100'
    UNION ALL SELECT 25525, 'cat_armor_special_protection.armor_eff_elemental_cold', '100'
    UNION ALL SELECT 25525, 'cat_armor_special_protection.armor_eff_elemental_electrical', '25'
    UNION ALL SELECT 25525, 'cat_armor_special_protection.armor_eff_energy', '95'
    UNION ALL SELECT 25525, 'cat_armor_special_protection.armor_eff_elemental_heat', '60'
    UNION ALL SELECT 25525, 'cat_armor_special_protection.armor_eff_kinetic', '85'
    UNION ALL SELECT 25525, 'cat_armor_vulnerability.armor_eff_restraint', '-'
    UNION ALL SELECT 25525, 'cat_armor_special_protection.armor_eff_stun', '85'
    UNION ALL SELECT 25525, 'creature_weapon', 'object/weapon/ranged/droid/shared_droid_droideka_ranged.iff'
    UNION ALL SELECT 25525, 'creature_damage_max_range', '50'
    UNION ALL SELECT 25526, 'creature_health', '220000'
    UNION ALL SELECT 25526, 'creature_action', '220000'
    UNION ALL SELECT 25526, 'creature_mind', '220000'
    UNION ALL SELECT 25526, 'creature_constitution', '220000'
    UNION ALL SELECT 25526, 'creature_focus', '220000'
    UNION ALL SELECT 25526, 'creature_quickness', '220000'
    UNION ALL SELECT 25526, 'creature_stamina', '220000'
    UNION ALL SELECT 25526, 'creature_strength', '220000'
    UNION ALL SELECT 25526, 'creature_willpower', '220000'
    UNION ALL SELECT 25526, 'creature_ham_min', '198000'
    UNION ALL SELECT 25526, 'creature_ham_max', '242000'
    UNION ALL SELECT 25526, 'creature_is_roaming', '0'
    UNION ALL SELECT 25526, 'creature_is_aggressive', '1'
    UNION ALL SELECT 25526, 'creature_damage_min', '1245'
    UNION ALL SELECT 25526, 'creature_damage_max', '2200'
    UNION ALL SELECT 25526, 'creature_tohit', '90'
    UNION ALL SELECT 25526, 'creature_xp', '20948'
    UNION ALL SELECT 25526, 'creature_social_group', 'Death Watch'
    UNION ALL SELECT 25526, 'creature_group_assist', '1'
    UNION ALL SELECT 25526, 'Pack', '1'
    UNION ALL SELECT 25526, 'killer', '1'
    UNION ALL SELECT 25526, 'creature_attack_range', '16'
    UNION ALL SELECT 25526, 'armor_rating', 'Heavy'
    UNION ALL SELECT 25526, 'cat_armor_special_protection.armor_eff_elemental_acid', '100'
    UNION ALL SELECT 25526, 'cat_armor_special_protection.armor_eff_blast', '90'
    UNION ALL SELECT 25526, 'cat_armor_special_protection.armor_eff_elemental_cold', '45'
    UNION ALL SELECT 25526, 'cat_armor_special_protection.armor_eff_elemental_electrical', '45'
    UNION ALL SELECT 25526, 'cat_armor_special_protection.armor_eff_energy', '80'
    UNION ALL SELECT 25526, 'cat_armor_special_protection.armor_eff_elemental_heat', '80'
    UNION ALL SELECT 25526, 'cat_armor_special_protection.armor_eff_kinetic', '80'
    UNION ALL SELECT 25526, 'cat_armor_vulnerability.armor_eff_restraint', '-'
    UNION ALL SELECT 25526, 'cat_armor_special_protection.armor_eff_stun', '70'
    UNION ALL SELECT 25526, 'creature_weapon', 'object/weapon/ranged/rifle/shared_rifle_t21.iff'
    UNION ALL SELECT 25526, 'creature_damage_max_range', '64'
    UNION ALL SELECT 25526, 'creature_humanoid', '1'
    UNION ALL SELECT 25527, 'creature_health', '14500'
    UNION ALL SELECT 25527, 'creature_action', '14500'
    UNION ALL SELECT 25527, 'creature_mind', '14500'
    UNION ALL SELECT 25527, 'creature_constitution', '14500'
    UNION ALL SELECT 25527, 'creature_focus', '14500'
    UNION ALL SELECT 25527, 'creature_quickness', '14500'
    UNION ALL SELECT 25527, 'creature_stamina', '14500'
    UNION ALL SELECT 25527, 'creature_strength', '14500'
    UNION ALL SELECT 25527, 'creature_willpower', '14500'
    UNION ALL SELECT 25527, 'creature_ham_min', '13000'
    UNION ALL SELECT 25527, 'creature_ham_max', '16000'
    UNION ALL SELECT 25527, 'creature_is_roaming', '0'
    UNION ALL SELECT 25527, 'creature_is_aggressive', '1'
    UNION ALL SELECT 25527, 'creature_damage_min', '570'
    UNION ALL SELECT 25527, 'creature_damage_max', '850'
    UNION ALL SELECT 25527, 'creature_tohit', '70'
    UNION ALL SELECT 25527, 'creature_xp', '8130'
    UNION ALL SELECT 25527, 'creature_social_group', 'Death Watch'
    UNION ALL SELECT 25527, 'creature_group_assist', '1'
    UNION ALL SELECT 25527, 'Pack', '1'
    UNION ALL SELECT 25527, 'killer', '1'
    UNION ALL SELECT 25527, 'creature_attack_range', '12'
    UNION ALL SELECT 25527, 'armor_rating', 'Light'
    UNION ALL SELECT 25527, 'cat_armor_special_protection.armor_eff_elemental_acid', '35'
    UNION ALL SELECT 25527, 'cat_armor_special_protection.armor_eff_blast', '60'
    UNION ALL SELECT 25527, 'cat_armor_special_protection.armor_eff_elemental_cold', '55'
    UNION ALL SELECT 25527, 'cat_armor_special_protection.armor_eff_elemental_electrical', '70'
    UNION ALL SELECT 25527, 'cat_armor_special_protection.armor_eff_energy', '40'
    UNION ALL SELECT 25527, 'cat_armor_special_protection.armor_eff_elemental_heat', '35'
    UNION ALL SELECT 25527, 'cat_armor_special_protection.armor_eff_kinetic', '40'
    UNION ALL SELECT 25527, 'cat_armor_vulnerability.armor_eff_restraint', '-'
    UNION ALL SELECT 25527, 'cat_armor_special_protection.armor_eff_stun', '40'
    UNION ALL SELECT 25527, 'creature_weapon', 'object/weapon/ranged/pistol/shared_pistol_dl44.iff'
    UNION ALL SELECT 25527, 'creature_damage_max_range', '50'
    UNION ALL SELECT 25527, 'creature_humanoid', '1'
    UNION ALL SELECT 25528, 'creature_health', '13500'
    UNION ALL SELECT 25528, 'creature_action', '13500'
    UNION ALL SELECT 25528, 'creature_mind', '13500'
    UNION ALL SELECT 25528, 'creature_constitution', '13500'
    UNION ALL SELECT 25528, 'creature_focus', '13500'
    UNION ALL SELECT 25528, 'creature_quickness', '13500'
    UNION ALL SELECT 25528, 'creature_stamina', '13500'
    UNION ALL SELECT 25528, 'creature_strength', '13500'
    UNION ALL SELECT 25528, 'creature_willpower', '13500'
    UNION ALL SELECT 25528, 'creature_ham_min', '12000'
    UNION ALL SELECT 25528, 'creature_ham_max', '15000'
    UNION ALL SELECT 25528, 'creature_is_roaming', '0'
    UNION ALL SELECT 25528, 'creature_is_aggressive', '1'
    UNION ALL SELECT 25528, 'creature_damage_min', '520'
    UNION ALL SELECT 25528, 'creature_damage_max', '750'
    UNION ALL SELECT 25528, 'creature_tohit', '65'
    UNION ALL SELECT 25528, 'creature_xp', '7207'
    UNION ALL SELECT 25528, 'creature_social_group', 'Death Watch'
    UNION ALL SELECT 25528, 'creature_group_assist', '1'
    UNION ALL SELECT 25528, 'Pack', '1'
    UNION ALL SELECT 25528, 'killer', '1'
    UNION ALL SELECT 25528, 'creature_attack_range', '12'
    UNION ALL SELECT 25528, 'armor_rating', 'Light'
    UNION ALL SELECT 25528, 'cat_armor_special_protection.armor_eff_elemental_acid', '25'
    UNION ALL SELECT 25528, 'cat_armor_special_protection.armor_eff_blast', '50'
    UNION ALL SELECT 25528, 'cat_armor_special_protection.armor_eff_elemental_cold', '45'
    UNION ALL SELECT 25528, 'cat_armor_special_protection.armor_eff_elemental_electrical', '60'
    UNION ALL SELECT 25528, 'cat_armor_special_protection.armor_eff_energy', '35'
    UNION ALL SELECT 25528, 'cat_armor_special_protection.armor_eff_elemental_heat', '25'
    UNION ALL SELECT 25528, 'cat_armor_special_protection.armor_eff_kinetic', '35'
    UNION ALL SELECT 25528, 'cat_armor_vulnerability.armor_eff_restraint', '-'
    UNION ALL SELECT 25528, 'cat_armor_special_protection.armor_eff_stun', '30'
    UNION ALL SELECT 25528, 'creature_weapon', 'object/weapon/ranged/carbine/shared_carbine_dh17.iff'
    UNION ALL SELECT 25528, 'creature_damage_max_range', '50'
    UNION ALL SELECT 25528, 'creature_humanoid', '1'
    UNION ALL SELECT 25529, 'creature_health', '22500'
    UNION ALL SELECT 25529, 'creature_action', '22500'
    UNION ALL SELECT 25529, 'creature_mind', '22500'
    UNION ALL SELECT 25529, 'creature_constitution', '22500'
    UNION ALL SELECT 25529, 'creature_focus', '22500'
    UNION ALL SELECT 25529, 'creature_quickness', '22500'
    UNION ALL SELECT 25529, 'creature_stamina', '22500'
    UNION ALL SELECT 25529, 'creature_strength', '22500'
    UNION ALL SELECT 25529, 'creature_willpower', '22500'
    UNION ALL SELECT 25529, 'creature_ham_min', '20000'
    UNION ALL SELECT 25529, 'creature_ham_max', '25000'
    UNION ALL SELECT 25529, 'creature_is_roaming', '0'
    UNION ALL SELECT 25529, 'creature_is_aggressive', '1'
    UNION ALL SELECT 25529, 'creature_damage_min', '620'
    UNION ALL SELECT 25529, 'creature_damage_max', '950'
    UNION ALL SELECT 25529, 'creature_tohit', '75'
    UNION ALL SELECT 25529, 'creature_xp', '9057'
    UNION ALL SELECT 25529, 'creature_social_group', 'Death Watch'
    UNION ALL SELECT 25529, 'creature_group_assist', '1'
    UNION ALL SELECT 25529, 'Pack', '1'
    UNION ALL SELECT 25529, 'killer', '1'
    UNION ALL SELECT 25529, 'creature_attack_range', '12'
    UNION ALL SELECT 25529, 'armor_rating', 'Medium'
    UNION ALL SELECT 25529, 'cat_armor_special_protection.armor_eff_elemental_acid', '35'
    UNION ALL SELECT 25529, 'cat_armor_special_protection.armor_eff_blast', '60'
    UNION ALL SELECT 25529, 'cat_armor_special_protection.armor_eff_elemental_cold', '55'
    UNION ALL SELECT 25529, 'cat_armor_special_protection.armor_eff_elemental_electrical', '70'
    UNION ALL SELECT 25529, 'cat_armor_special_protection.armor_eff_energy', '40'
    UNION ALL SELECT 25529, 'cat_armor_special_protection.armor_eff_elemental_heat', '35'
    UNION ALL SELECT 25529, 'cat_armor_special_protection.armor_eff_kinetic', '40'
    UNION ALL SELECT 25529, 'cat_armor_vulnerability.armor_eff_restraint', '-'
    UNION ALL SELECT 25529, 'cat_armor_special_protection.armor_eff_stun', '40'
    UNION ALL SELECT 25529, 'creature_weapon', 'object/weapon/ranged/carbine/shared_carbine_dh17.iff'
    UNION ALL SELECT 25529, 'creature_damage_max_range', '50'
    UNION ALL SELECT 25529, 'creature_humanoid', '1'
    UNION ALL SELECT 25530, 'creature_health', '32500'
    UNION ALL SELECT 25530, 'creature_action', '32500'
    UNION ALL SELECT 25530, 'creature_mind', '32500'
    UNION ALL SELECT 25530, 'creature_constitution', '32500'
    UNION ALL SELECT 25530, 'creature_focus', '32500'
    UNION ALL SELECT 25530, 'creature_quickness', '32500'
    UNION ALL SELECT 25530, 'creature_stamina', '32500'
    UNION ALL SELECT 25530, 'creature_strength', '32500'
    UNION ALL SELECT 25530, 'creature_willpower', '32500'
    UNION ALL SELECT 25530, 'creature_ham_min', '29000'
    UNION ALL SELECT 25530, 'creature_ham_max', '36000'
    UNION ALL SELECT 25530, 'creature_is_roaming', '0'
    UNION ALL SELECT 25530, 'creature_is_aggressive', '1'
    UNION ALL SELECT 25530, 'creature_damage_min', '670'
    UNION ALL SELECT 25530, 'creature_damage_max', '1050'
    UNION ALL SELECT 25530, 'creature_tohit', '80'
    UNION ALL SELECT 25530, 'creature_xp', '10081'
    UNION ALL SELECT 25530, 'creature_social_group', 'Death Watch'
    UNION ALL SELECT 25530, 'creature_group_assist', '1'
    UNION ALL SELECT 25530, 'Pack', '1'
    UNION ALL SELECT 25530, 'killer', '1'
    UNION ALL SELECT 25530, 'creature_attack_range', '12'
    UNION ALL SELECT 25530, 'armor_rating', 'Medium'
    UNION ALL SELECT 25530, 'cat_armor_special_protection.armor_eff_elemental_acid', '55'
    UNION ALL SELECT 25530, 'cat_armor_special_protection.armor_eff_blast', '70'
    UNION ALL SELECT 25530, 'cat_armor_special_protection.armor_eff_elemental_cold', '75'
    UNION ALL SELECT 25530, 'cat_armor_special_protection.armor_eff_elemental_electrical', '80'
    UNION ALL SELECT 25530, 'cat_armor_special_protection.armor_eff_energy', '55'
    UNION ALL SELECT 25530, 'cat_armor_special_protection.armor_eff_elemental_heat', '45'
    UNION ALL SELECT 25530, 'cat_armor_special_protection.armor_eff_kinetic', '55'
    UNION ALL SELECT 25530, 'cat_armor_vulnerability.armor_eff_restraint', '-'
    UNION ALL SELECT 25530, 'cat_armor_special_protection.armor_eff_stun', '45'
    UNION ALL SELECT 25530, 'creature_weapon', 'object/weapon/ranged/rifle/shared_rifle_t21.iff'
    UNION ALL SELECT 25530, 'creature_damage_max_range', '64'
    UNION ALL SELECT 25530, 'creature_humanoid', '1'
    UNION ALL SELECT 25531, 'creature_health', '27000'
    UNION ALL SELECT 25531, 'creature_action', '27000'
    UNION ALL SELECT 25531, 'creature_mind', '27000'
    UNION ALL SELECT 25531, 'creature_constitution', '27000'
    UNION ALL SELECT 25531, 'creature_focus', '27000'
    UNION ALL SELECT 25531, 'creature_quickness', '27000'
    UNION ALL SELECT 25531, 'creature_stamina', '27000'
    UNION ALL SELECT 25531, 'creature_strength', '27000'
    UNION ALL SELECT 25531, 'creature_willpower', '27000'
    UNION ALL SELECT 25531, 'creature_ham_min', '24000'
    UNION ALL SELECT 25531, 'creature_ham_max', '30000'
    UNION ALL SELECT 25531, 'creature_is_roaming', '0'
    UNION ALL SELECT 25531, 'creature_is_aggressive', '1'
    UNION ALL SELECT 25531, 'creature_damage_min', '645'
    UNION ALL SELECT 25531, 'creature_damage_max', '1000'
    UNION ALL SELECT 25531, 'creature_tohit', '55'
    UNION ALL SELECT 25531, 'creature_xp', '34900'
    UNION ALL SELECT 25531, 'creature_social_group', 'Mine Rats'
    UNION ALL SELECT 25531, 'creature_group_assist', '1'
    UNION ALL SELECT 25531, 'Pack', '1'
    UNION ALL SELECT 25531, 'killer', '1'
    UNION ALL SELECT 25531, 'creature_attack_range', '8'
    UNION ALL SELECT 25531, 'armor_rating', 'Medium'
    UNION ALL SELECT 25531, 'cat_armor_special_protection.armor_eff_elemental_acid', '100'
    UNION ALL SELECT 25531, 'cat_armor_special_protection.armor_eff_blast', '80'
    UNION ALL SELECT 25531, 'cat_armor_special_protection.armor_eff_elemental_cold', '35'
    UNION ALL SELECT 25531, 'cat_armor_special_protection.armor_eff_elemental_electrical', '35'
    UNION ALL SELECT 25531, 'cat_armor_special_protection.armor_eff_energy', '55'
    UNION ALL SELECT 25531, 'cat_armor_special_protection.armor_eff_elemental_heat', '35'
    UNION ALL SELECT 25531, 'cat_armor_special_protection.armor_eff_kinetic', '55'
    UNION ALL SELECT 25531, 'cat_armor_effectiveness.armor_eff_restraint', '5'
    UNION ALL SELECT 25531, 'cat_armor_special_protection.armor_eff_stun', '35'
    UNION ALL SELECT 25531, 'spec_atk_1', 'Intimidation Attack'
    UNION ALL SELECT 25531, 'spec_atk_2', 'Knockdown Attack'
    UNION ALL SELECT 25532, 'creature_health', '14500'
    UNION ALL SELECT 25532, 'creature_action', '14500'
    UNION ALL SELECT 25532, 'creature_mind', '14500'
    UNION ALL SELECT 25532, 'creature_constitution', '14500'
    UNION ALL SELECT 25532, 'creature_focus', '14500'
    UNION ALL SELECT 25532, 'creature_quickness', '14500'
    UNION ALL SELECT 25532, 'creature_stamina', '14500'
    UNION ALL SELECT 25532, 'creature_strength', '14500'
    UNION ALL SELECT 25532, 'creature_willpower', '14500'
    UNION ALL SELECT 25532, 'creature_ham_min', '13000'
    UNION ALL SELECT 25532, 'creature_ham_max', '16000'
    UNION ALL SELECT 25532, 'creature_is_roaming', '0'
    UNION ALL SELECT 25532, 'creature_is_aggressive', '1'
    UNION ALL SELECT 25532, 'creature_damage_min', '570'
    UNION ALL SELECT 25532, 'creature_damage_max', '850'
    UNION ALL SELECT 25532, 'creature_tohit', '70'
    UNION ALL SELECT 25532, 'creature_xp', '8130'
    UNION ALL SELECT 25532, 'creature_social_group', 'Black Sun'
    UNION ALL SELECT 25532, 'creature_group_assist', '1'
    UNION ALL SELECT 25532, 'Pack', '1'
    UNION ALL SELECT 25532, 'killer', '1'
    UNION ALL SELECT 25532, 'creature_attack_range', '24'
    UNION ALL SELECT 25532, 'armor_rating', 'Light'
    UNION ALL SELECT 25532, 'cat_armor_special_protection.armor_eff_elemental_acid', '35'
    UNION ALL SELECT 25532, 'cat_armor_special_protection.armor_eff_blast', '60'
    UNION ALL SELECT 25532, 'cat_armor_special_protection.armor_eff_elemental_cold', '55'
    UNION ALL SELECT 25532, 'cat_armor_special_protection.armor_eff_elemental_electrical', '70'
    UNION ALL SELECT 25532, 'cat_armor_special_protection.armor_eff_energy', '40'
    UNION ALL SELECT 25532, 'cat_armor_special_protection.armor_eff_elemental_heat', '35'
    UNION ALL SELECT 25532, 'cat_armor_special_protection.armor_eff_kinetic', '40'
    UNION ALL SELECT 25532, 'cat_armor_vulnerability.armor_eff_restraint', '-'
    UNION ALL SELECT 25532, 'cat_armor_special_protection.armor_eff_stun', '40'
    UNION ALL SELECT 25532, 'creature_weapon', 'object/weapon/ranged/pistol/shared_pistol_dl44.iff'
    UNION ALL SELECT 25532, 'creature_damage_max_range', '50'
    UNION ALL SELECT 25532, 'creature_humanoid', '1'
    UNION ALL SELECT 25533, 'creature_health', '13500'
    UNION ALL SELECT 25533, 'creature_action', '13500'
    UNION ALL SELECT 25533, 'creature_mind', '13500'
    UNION ALL SELECT 25533, 'creature_constitution', '13500'
    UNION ALL SELECT 25533, 'creature_focus', '13500'
    UNION ALL SELECT 25533, 'creature_quickness', '13500'
    UNION ALL SELECT 25533, 'creature_stamina', '13500'
    UNION ALL SELECT 25533, 'creature_strength', '13500'
    UNION ALL SELECT 25533, 'creature_willpower', '13500'
    UNION ALL SELECT 25533, 'creature_ham_min', '12000'
    UNION ALL SELECT 25533, 'creature_ham_max', '15000'
    UNION ALL SELECT 25533, 'creature_is_roaming', '0'
    UNION ALL SELECT 25533, 'creature_is_aggressive', '1'
    UNION ALL SELECT 25533, 'creature_damage_min', '520'
    UNION ALL SELECT 25533, 'creature_damage_max', '750'
    UNION ALL SELECT 25533, 'creature_tohit', '65'
    UNION ALL SELECT 25533, 'creature_xp', '7207'
    UNION ALL SELECT 25533, 'creature_social_group', 'Black Sun'
    UNION ALL SELECT 25533, 'creature_group_assist', '1'
    UNION ALL SELECT 25533, 'Pack', '1'
    UNION ALL SELECT 25533, 'killer', '1'
    UNION ALL SELECT 25533, 'creature_attack_range', '24'
    UNION ALL SELECT 25533, 'armor_rating', 'Light'
    UNION ALL SELECT 25533, 'cat_armor_special_protection.armor_eff_elemental_acid', '25'
    UNION ALL SELECT 25533, 'cat_armor_special_protection.armor_eff_blast', '50'
    UNION ALL SELECT 25533, 'cat_armor_special_protection.armor_eff_elemental_cold', '45'
    UNION ALL SELECT 25533, 'cat_armor_special_protection.armor_eff_elemental_electrical', '60'
    UNION ALL SELECT 25533, 'cat_armor_special_protection.armor_eff_energy', '35'
    UNION ALL SELECT 25533, 'cat_armor_special_protection.armor_eff_elemental_heat', '25'
    UNION ALL SELECT 25533, 'cat_armor_special_protection.armor_eff_kinetic', '35'
    UNION ALL SELECT 25533, 'cat_armor_vulnerability.armor_eff_restraint', '-'
    UNION ALL SELECT 25533, 'cat_armor_special_protection.armor_eff_stun', '30'
    UNION ALL SELECT 25533, 'creature_weapon', 'object/weapon/ranged/carbine/shared_carbine_dh17.iff'
    UNION ALL SELECT 25533, 'creature_damage_max_range', '50'
    UNION ALL SELECT 25533, 'creature_humanoid', '1'
    UNION ALL SELECT 25534, 'creature_health', '22500'
    UNION ALL SELECT 25534, 'creature_action', '22500'
    UNION ALL SELECT 25534, 'creature_mind', '22500'
    UNION ALL SELECT 25534, 'creature_constitution', '22500'
    UNION ALL SELECT 25534, 'creature_focus', '22500'
    UNION ALL SELECT 25534, 'creature_quickness', '22500'
    UNION ALL SELECT 25534, 'creature_stamina', '22500'
    UNION ALL SELECT 25534, 'creature_strength', '22500'
    UNION ALL SELECT 25534, 'creature_willpower', '22500'
    UNION ALL SELECT 25534, 'creature_ham_min', '20000'
    UNION ALL SELECT 25534, 'creature_ham_max', '25000'
    UNION ALL SELECT 25534, 'creature_is_roaming', '0'
    UNION ALL SELECT 25534, 'creature_is_aggressive', '1'
    UNION ALL SELECT 25534, 'creature_damage_min', '620'
    UNION ALL SELECT 25534, 'creature_damage_max', '950'
    UNION ALL SELECT 25534, 'creature_tohit', '75'
    UNION ALL SELECT 25534, 'creature_xp', '9057'
    UNION ALL SELECT 25534, 'creature_social_group', 'Black Sun'
    UNION ALL SELECT 25534, 'creature_group_assist', '1'
    UNION ALL SELECT 25534, 'Pack', '1'
    UNION ALL SELECT 25534, 'killer', '1'
    UNION ALL SELECT 25534, 'creature_attack_range', '24'
    UNION ALL SELECT 25534, 'armor_rating', 'Medium'
    UNION ALL SELECT 25534, 'cat_armor_special_protection.armor_eff_elemental_acid', '35'
    UNION ALL SELECT 25534, 'cat_armor_special_protection.armor_eff_blast', '60'
    UNION ALL SELECT 25534, 'cat_armor_special_protection.armor_eff_elemental_cold', '55'
    UNION ALL SELECT 25534, 'cat_armor_special_protection.armor_eff_elemental_electrical', '70'
    UNION ALL SELECT 25534, 'cat_armor_special_protection.armor_eff_energy', '40'
    UNION ALL SELECT 25534, 'cat_armor_special_protection.armor_eff_elemental_heat', '35'
    UNION ALL SELECT 25534, 'cat_armor_special_protection.armor_eff_kinetic', '40'
    UNION ALL SELECT 25534, 'cat_armor_vulnerability.armor_eff_restraint', '-'
    UNION ALL SELECT 25534, 'cat_armor_special_protection.armor_eff_stun', '40'
    UNION ALL SELECT 25534, 'creature_weapon', 'object/weapon/ranged/carbine/shared_carbine_dh17.iff'
    UNION ALL SELECT 25534, 'creature_damage_max_range', '50'
    UNION ALL SELECT 25534, 'creature_humanoid', '1'
    UNION ALL SELECT 25535, 'creature_health', '32500'
    UNION ALL SELECT 25535, 'creature_action', '32500'
    UNION ALL SELECT 25535, 'creature_mind', '32500'
    UNION ALL SELECT 25535, 'creature_constitution', '32500'
    UNION ALL SELECT 25535, 'creature_focus', '32500'
    UNION ALL SELECT 25535, 'creature_quickness', '32500'
    UNION ALL SELECT 25535, 'creature_stamina', '32500'
    UNION ALL SELECT 25535, 'creature_strength', '32500'
    UNION ALL SELECT 25535, 'creature_willpower', '32500'
    UNION ALL SELECT 25535, 'creature_ham_min', '29000'
    UNION ALL SELECT 25535, 'creature_ham_max', '36000'
    UNION ALL SELECT 25535, 'creature_is_roaming', '0'
    UNION ALL SELECT 25535, 'creature_is_aggressive', '1'
    UNION ALL SELECT 25535, 'creature_damage_min', '670'
    UNION ALL SELECT 25535, 'creature_damage_max', '1050'
    UNION ALL SELECT 25535, 'creature_tohit', '80'
    UNION ALL SELECT 25535, 'creature_xp', '10081'
    UNION ALL SELECT 25535, 'creature_social_group', 'Black Sun'
    UNION ALL SELECT 25535, 'creature_group_assist', '1'
    UNION ALL SELECT 25535, 'Pack', '1'
    UNION ALL SELECT 25535, 'killer', '1'
    UNION ALL SELECT 25535, 'creature_attack_range', '24'
    UNION ALL SELECT 25535, 'armor_rating', 'Medium'
    UNION ALL SELECT 25535, 'cat_armor_special_protection.armor_eff_elemental_acid', '55'
    UNION ALL SELECT 25535, 'cat_armor_special_protection.armor_eff_blast', '70'
    UNION ALL SELECT 25535, 'cat_armor_special_protection.armor_eff_elemental_cold', '75'
    UNION ALL SELECT 25535, 'cat_armor_special_protection.armor_eff_elemental_electrical', '80'
    UNION ALL SELECT 25535, 'cat_armor_special_protection.armor_eff_energy', '55'
    UNION ALL SELECT 25535, 'cat_armor_special_protection.armor_eff_elemental_heat', '45'
    UNION ALL SELECT 25535, 'cat_armor_special_protection.armor_eff_kinetic', '55'
    UNION ALL SELECT 25535, 'cat_armor_vulnerability.armor_eff_restraint', '-'
    UNION ALL SELECT 25535, 'cat_armor_special_protection.armor_eff_stun', '45'
    UNION ALL SELECT 25535, 'creature_weapon', 'object/weapon/ranged/rifle/shared_rifle_t21.iff'
    UNION ALL SELECT 25535, 'creature_damage_max_range', '64'
    UNION ALL SELECT 25535, 'creature_humanoid', '1'
  ) v INNER JOIN attributes a ON (a.name = v.name);

INSERT IGNORE INTO attributes (name, internal, attribute_internal_description) VALUES
  ('watch_battery', 1, 'The Death Watch bunker: 1, the battery was taken off its dead finder');

-- things
INSERT IGNORE INTO item_types (id, object_string, stf_name, stf_file, stf_detail_name, stf_detail_file, bazaar_category, equipSlots, equipRestrictions, complete, b_isSitable, container) VALUES
  (9801, 'object/tangible/dungeon/death_watch_bunker/shared_passkey_hall.iff', 'passkey_hall', 'dungeon/death_watch', 'passkey_hall_d', 'dungeon/death_watch', 8205, '0', 0, 'No', 0, 0),
  (9802, 'object/tangible/dungeon/death_watch_bunker/shared_passkey_storage.iff', 'passkey_storage', 'dungeon/death_watch', 'passkey_storage_d', 'dungeon/death_watch', 8205, '0', 0, 'No', 0, 0),
  (9803, 'object/tangible/dungeon/death_watch_bunker/shared_passkey_mine.iff', 'passkey_mine', 'dungeon/death_watch', 'passkey_mine_d', 'dungeon/death_watch', 8205, '0', 0, 'No', 0, 0),
  (9804, 'object/tangible/dungeon/death_watch_bunker/shared_crazed_miner_medicine.iff', 'crazed_miner_medicine', 'dungeon/death_watch', 'crazed_miner_medicine_d', 'dungeon/death_watch', 8205, '0', 0, 'No', 0, 0),
  (9805, 'object/tangible/dungeon/death_watch_bunker/shared_drill_battery.iff', 'drill_battery', 'dungeon/death_watch', 'drill_battery_d', 'dungeon/death_watch', 8205, '0', 0, 'No', 0, 0),
  (9806, 'object/tangible/dungeon/death_watch_bunker/shared_drill_battery_clean.iff', 'drill_battery', 'dungeon/death_watch', 'drill_battery_clean_d', 'dungeon/death_watch', 8205, '0', 0, 'No', 0, 0),
  (9807, 'object/tangible/dungeon/death_watch_bunker/shared_filter.iff', 'filter', 'dungeon/death_watch', 'filter_d', 'dungeon/death_watch', 8205, '0', 0, 'No', 0, 0),
  (9808, 'object/tangible/dungeon/death_watch_bunker/shared_gel_packet.iff', 'gel_packet', 'dungeon/death_watch', 'gel_packet_d', 'dungeon/death_watch', 8205, '0', 0, 'No', 0, 0),
  (9809, 'object/tangible/dungeon/death_watch_bunker/shared_enhanced_filter.iff', 'enhanced_filter', 'dungeon/death_watch', 'enhanced_filter_d', 'dungeon/death_watch', 8205, '0', 0, 'No', 0, 0),
  (9810, 'object/tangible/loot/dungeon/death_watch_bunker/shared_mining_drill_reward.iff', 'alum_reward', 'item_n', 'alum_reward', 'item_d', 8205, '0', 0, 'No', 0, 0),
  (9811, 'object/tangible/loot/dungeon/death_watch_bunker/shared_binary_liquid.iff', 'binary_liquid', 'item_n', 'binary_liquid', 'item_d', 8205, '0', 0, 'No', 0, 0),
  (9812, 'object/tangible/loot/dungeon/death_watch_bunker/shared_emulsion_protection.iff', 'emulsion_protector', 'item_n', 'emulsion_protector', 'item_d', 8205, '0', 0, 'No', 0, 0),
  (9813, 'object/tangible/loot/dungeon/death_watch_bunker/shared_blood_vial.iff', 'blood_vial', 'item_n', 'blood_vial', 'item_d', 8205, '0', 0, 'No', 0, 0),
  (9814, 'object/tangible/loot/dungeon/death_watch_bunker/shared_ducted_fan.iff', 'jetpack_ducted_fan', 'item_n', 'jetpack_ducted_fan', 'item_d', 8205, '0', 0, 'No', 0, 0),
  (9815, 'object/tangible/loot/dungeon/death_watch_bunker/shared_fuel_dispersion_unit.iff', 'jetpack_fuel_dispersion_unit', 'item_n', 'jetpack_fuel_dispersion_unit', 'item_d', 8205, '0', 0, 'No', 0, 0),
  (9816, 'object/tangible/loot/dungeon/death_watch_bunker/shared_fuel_injector_tank.iff', 'jetpack_injector_tank', 'item_n', 'jetpack_injector_tank', 'item_d', 8205, '0', 0, 'No', 0, 0),
  (9817, 'object/tangible/loot/dungeon/death_watch_bunker/shared_jetpack_base.iff', 'jetpack_base', 'item_n', 'jetpack_base', 'item_d', 8205, '0', 0, 'No', 0, 0),
  (9818, 'object/tangible/loot/dungeon/death_watch_bunker/shared_jetpack_stabilizer.iff', 'jetpack_stabilizer', 'item_n', 'jetpack_stabilizer', 'item_d', 8205, '0', 0, 'No', 0, 0),
  (9819, 'object/tangible/loot/dungeon/death_watch_bunker/shared_art_crate.iff', 'art_crate', 'item_n', 'art_crate', 'item_d', 8205, '0', 0, 'No', 0, 0),
  (9820, 'object/tangible/loot/dungeon/death_watch_bunker/shared_viewscreen_s1.iff', 'viewscreen_s1', 'item_n', 'viewscreen_s1', 'item_d', 8205, '0', 0, 'No', 0, 0),
  (9821, 'object/tangible/loot/dungeon/death_watch_bunker/shared_viewscreen_s2.iff', 'viewscreen_s2', 'item_n', 'viewscreen_s2', 'item_d', 8205, '0', 0, 'No', 0, 0);

INSERT IGNORE INTO item_family_attribute_defaults (item_type_id, attribute_id, family_id, attribute_value, attribute_value_max, attribute_order, attribute_type)
  SELECT v.id, a.id, 9, v.value, '', IF(a.name = 'volume', 3, 5), 0 FROM (
    SELECT 9801 AS id, 'volume' AS name, '1' AS value
    UNION ALL SELECT 9801, 'original_name', '@dungeon/death_watch:passkey_hall'
    UNION ALL SELECT 9802, 'volume', '1'
    UNION ALL SELECT 9802, 'original_name', '@dungeon/death_watch:passkey_storage'
    UNION ALL SELECT 9803, 'volume', '1'
    UNION ALL SELECT 9803, 'original_name', '@dungeon/death_watch:passkey_mine'
    UNION ALL SELECT 9804, 'volume', '1'
    UNION ALL SELECT 9804, 'original_name', '@dungeon/death_watch:crazed_miner_medicine'
    UNION ALL SELECT 9805, 'volume', '1'
    UNION ALL SELECT 9805, 'original_name', '@dungeon/death_watch:drill_battery'
    UNION ALL SELECT 9806, 'volume', '1'
    UNION ALL SELECT 9806, 'original_name', '@dungeon/death_watch:drill_battery'
    UNION ALL SELECT 9807, 'volume', '1'
    UNION ALL SELECT 9807, 'original_name', '@dungeon/death_watch:filter'
    UNION ALL SELECT 9808, 'volume', '1'
    UNION ALL SELECT 9808, 'original_name', '@dungeon/death_watch:gel_packet'
    UNION ALL SELECT 9809, 'volume', '1'
    UNION ALL SELECT 9809, 'original_name', '@dungeon/death_watch:enhanced_filter'
    UNION ALL SELECT 9810, 'volume', '1'
    UNION ALL SELECT 9810, 'original_name', '@item_n:alum_reward'
    UNION ALL SELECT 9811, 'volume', '1'
    UNION ALL SELECT 9811, 'original_name', '@item_n:binary_liquid'
    UNION ALL SELECT 9812, 'volume', '1'
    UNION ALL SELECT 9812, 'original_name', '@item_n:emulsion_protector'
    UNION ALL SELECT 9813, 'volume', '1'
    UNION ALL SELECT 9813, 'original_name', '@item_n:blood_vial'
    UNION ALL SELECT 9813, 'no_trade', '1'
    UNION ALL SELECT 9814, 'volume', '1'
    UNION ALL SELECT 9814, 'original_name', '@item_n:jetpack_ducted_fan'
    UNION ALL SELECT 9815, 'volume', '1'
    UNION ALL SELECT 9815, 'original_name', '@item_n:jetpack_fuel_dispersion_unit'
    UNION ALL SELECT 9816, 'volume', '1'
    UNION ALL SELECT 9816, 'original_name', '@item_n:jetpack_injector_tank'
    UNION ALL SELECT 9817, 'volume', '1'
    UNION ALL SELECT 9817, 'original_name', '@item_n:jetpack_base'
    UNION ALL SELECT 9818, 'volume', '1'
    UNION ALL SELECT 9818, 'original_name', '@item_n:jetpack_stabilizer'
    UNION ALL SELECT 9819, 'volume', '1'
    UNION ALL SELECT 9819, 'original_name', '@item_n:art_crate'
    UNION ALL SELECT 9820, 'volume', '1'
    UNION ALL SELECT 9820, 'original_name', '@item_n:viewscreen_s1'
    UNION ALL SELECT 9821, 'volume', '1'
    UNION ALL SELECT 9821, 'original_name', '@item_n:viewscreen_s2'
  ) v INNER JOIN attributes a ON (a.name = v.name);

INSERT IGNORE INTO item_family_attribute_defaults (item_type_id, attribute_id, family_id, attribute_value, attribute_value_max, attribute_order, attribute_type)
  SELECT v.id, a.id, 9, v.value, '', 6, 0 FROM (
    SELECT 9805 AS id, 'watch_battery' AS name, '0' AS value
  ) v INNER JOIN attributes a ON (a.name = v.name);

-- a rebreather with the new filter in it, and the deed of the jetpack: each as one that is there
INSERT IGNORE INTO item_types (id, object_string, stf_name, stf_file, stf_detail_name, stf_detail_file, bazaar_category, equipSlots, equipRestrictions, complete, b_isSitable, container)
  SELECT 9822, 'object/tangible/wearables/goggles/shared_rebreather.iff', 'rebreather', 'wearables_name', 'enhanced_filter_d', 'dungeon/death_watch', t.bazaar_category, t.equipSlots, t.equipRestrictions, t.complete, t.b_isSitable, t.container FROM item_types t
   WHERE t.object_string = 'object/tangible/wearables/goggles/shared_rebreather.iff' AND t.id < 9801 ORDER BY t.id LIMIT 1;
INSERT IGNORE INTO item_family_attribute_defaults (family_id, item_type_id, attribute_id, attribute_value, attribute_value_max, attribute_order, attribute_type)
  SELECT d.family_id, 9822, d.attribute_id, IF(a.name = 'original_name', '@wearables_name:rebreather', d.attribute_value), d.attribute_value_max, d.attribute_order, d.attribute_type
    FROM item_family_attribute_defaults d INNER JOIN attributes a ON (a.id = d.attribute_id)
   WHERE d.item_type_id = (SELECT MIN(id) FROM item_types WHERE object_string = 'object/tangible/wearables/goggles/shared_rebreather.iff');

INSERT IGNORE INTO item_types (id, object_string, stf_name, stf_file, stf_detail_name, stf_detail_file, bazaar_category, equipSlots, equipRestrictions, complete, b_isSitable, container)
  SELECT 9823, 'object/tangible/deed/vehicle_deed/shared_jetpack_deed.iff', 'jetpack', 'monster_name', 'jetpack', 'monster_detail', t.bazaar_category, t.equipSlots, t.equipRestrictions, t.complete, t.b_isSitable, t.container FROM item_types t
   WHERE t.object_string = 'object/tangible/deed/vehicle_deed/shared_speederbike_deed.iff' AND t.id < 9801 ORDER BY t.id LIMIT 1;
INSERT IGNORE INTO item_family_attribute_defaults (family_id, item_type_id, attribute_id, attribute_value, attribute_value_max, attribute_order, attribute_type)
  SELECT d.family_id, 9823, d.attribute_id, IF(a.name = 'original_name', '@monster_name:jetpack', d.attribute_value), d.attribute_value_max, d.attribute_order, d.attribute_type
    FROM item_family_attribute_defaults d INNER JOIN attributes a ON (a.id = d.attribute_id)
   WHERE d.item_type_id = (SELECT MIN(id) FROM item_types WHERE object_string = 'object/tangible/deed/vehicle_deed/shared_speederbike_deed.iff');

-- two lines of the jetpack had no value, and no vehicle could be made of its deed for that alone
UPDATE vehicle_type_attributes SET attribute_value = '' WHERE attribute_value IS NULL;

INSERT IGNORE INTO conversations (id, description) VALUES
  (2961, 'the Death Watch bunker: foreman'),
  (2962, 'the Death Watch bunker: haldo'),
  (2963, 'the Death Watch bunker: medical droid'),
  (2964, 'the Death Watch bunker: treadwell'),
  (2965, 'the Death Watch bunker: technician'),
  (2966, 'the Death Watch bunker: scientist'),
  (2967, 'the Death Watch bunker: imperial herald'),
  (2968, 'the Death Watch bunker: rebel herald'),
  (2969, 'the Death Watch bunker: prisoner'),
  (2970, 'the Death Watch bunker: boba fett');

INSERT IGNORE INTO conversation_options (id, customText, stf_file, stf_variable, event, pageLink) VALUES
  (310001, '', 'conversation/death_watch_foreman', 's_637e6c80', 0, 2),
  (310002, '', 'conversation/death_watch_foreman', 's_7d2eea07', 0, 3),
  (310003, '', 'conversation/death_watch_foreman', 's_57097d43', 0, 3),
  (310004, '', 'conversation/death_watch_foreman', 's_7d2eea07', 0, 3),
  (310005, '', 'conversation/death_watch_foreman', 's_1c4d0bbb', 0, 4),
  (310006, '', 'conversation/death_watch_foreman', 's_7d65b570', 0, 5),
  (310007, '', 'conversation/death_watch_foreman', 's_7d65b570', 0, 5),
  (310008, '', 'conversation/death_watch_foreman', 's_2de77a24', 0, 6),
  (310009, '', 'conversation/death_watch_foreman', 's_968923c1', 0, 8),
  (310010, '', 'conversation/death_watch_foreman', 's_687ef712', 0, 7),
  (310011, '', 'conversation/death_watch_foreman', 's_54ee97f2', 0, 13),
  (310012, '', 'conversation/death_watch_foreman', 's_19ecd0cd', 0, 9),
  (310013, '', 'conversation/death_watch_foreman', 's_2236f9d7', 0, 10),
  (310014, '', 'conversation/death_watch_foreman', 's_8bbe4b84', 0, 11),
  (310015, '', 'conversation/death_watch_foreman', 's_82599d96', 0, 6),
  (310016, '', 'conversation/death_watch_foreman', 's_4e099c6a', 0, 7),
  (310017, '', 'conversation/death_watch_foreman', 's_8bbe4b84', 0, 11),
  (310018, '', 'conversation/death_watch_foreman', 's_2236f9d7', 0, 10),
  (310019, '', 'conversation/death_watch_foreman', 's_f501c596', 0, 13),
  (310020, '', 'conversation/death_watch_foreman', 's_6c1f32dd', 0, 12),
  (310021, '', 'conversation/death_watch_foreman', 's_8bbe4b84', 0, 11),
  (310022, '', 'conversation/death_watch_foreman', 's_71ad5afa', 0, 13),
  (310023, '', 'conversation/death_watch_foreman', 's_26fa42a7', 301, 14),
  (310024, '', 'conversation/death_watch_foreman', 's_1265571c', 0, 15),
  (310025, '', 'conversation/death_watch_foreman', 's_f501c596', 0, 13),
  (310026, '', 'conversation/death_watch_foreman', 's_ce027a15', 301, 14),
  (310027, '', 'conversation/death_watch_foreman', 's_71ad5afa', 0, 13),
  (310028, '', 'conversation/death_watch_foreman', 's_f73c5ae7', 0, 12),
  (310029, '', 'conversation/death_watch_foreman', 's_26fa42a7', 301, 14),
  (310030, '', 'conversation/death_watch_foreman', 's_baac9005', 0, 13),
  (310031, '', 'conversation/death_watch_foreman', 's_26fa42a7', 301, 14),
  (310032, '', 'conversation/death_watch_foreman', 's_f2b532b6', 0, 7),
  (310033, '', 'conversation/death_watch_foreman', 's_54ee97f2', 0, 17),
  (310034, '', 'conversation/death_watch_foreman', 's_c825f420', 0, 21),
  (310035, '', 'conversation/death_watch_foreman', 's_f73c5ae7', 0, 22),
  (310036, '', 'conversation/death_watch_foreman', 's_c825f420', 0, 21),
  (310037, '', 'conversation/death_watch_foreman', 's_5dbddef', 0, 33),
  (310038, '', 'conversation/death_watch_foreman', 's_bdb717fb', 0, 34),
  (310039, '', 'conversation/death_watch_foreman', 's_d62e85a9', 0, 32),
  (310040, '', 'conversation/death_watch_foreman', 's_5dbddef', 0, 33),
  (310041, '', 'conversation/death_watch_foreman', 's_bdb717fb', 0, 34),
  (310042, '', 'conversation/death_watch_foreman', 's_b5a845f9', 302, 36),
  (310043, '', 'conversation/death_watch_foreman', 's_728cbacc', 0, 35),
  (310044, '', 'conversation/death_watch_foreman', 's_a618b93a', 0, 38),
  (310045, '', 'conversation/death_watch_foreman', 's_b5a845f9', 302, 36),
  (310046, '', 'conversation/death_watch_foreman', 's_7fe1c6d7', 0, 35),
  (310047, '', 'conversation/death_watch_foreman', 's_a618b93a', 0, 38),
  (310048, '', 'conversation/death_watch_foreman', 's_6204ccac', 302, 36),
  (310049, '', 'conversation/death_watch_foreman', 's_4d8102d5', 302, 36),
  (310050, '', 'conversation/death_watch_foreman', 's_a618b93a', 0, 38),
  (310051, '', 'conversation/death_watch_foreman', 's_dd657c44', 0, 37),
  (310052, '', 'conversation/death_watch_foreman', 's_9bea7011', 0, 37),
  (310053, '', 'conversation/death_watch_foreman', 's_145fd34', 0, 41),
  (310054, '', 'conversation/death_watch_foreman', 's_5dbddef', 0, 36),
  (310055, '', 'conversation/death_watch_foreman', 's_44bb7cbc', 303, 51),
  (310056, '', 'conversation/death_watch_foreman', 's_83d1549d', 0, 52),
  (310057, '', 'conversation/death_watch_foreman', 's_b491aba5', 0, 53),
  (310058, '', 'conversation/death_watch_foreman', 's_d4b1da9f', 304, 56),
  (310059, '', 'conversation/death_watch_foreman', 's_5597accd', 0, 55),
  (310060, '', 'conversation/death_watch_foreman', 's_3055077f', 0, 58),
  (310061, '', 'conversation/death_watch_foreman', 's_83d1549d', 0, 52),
  (310062, '', 'conversation/death_watch_foreman', 's_d4b1da9f', 304, 56),
  (310063, '', 'conversation/death_watch_foreman', 's_c04f0d0d', 0, 57),
  (310064, '', 'conversation/death_watch_foreman', 's_3055077f', 0, 58),
  (310065, '', 'conversation/death_watch_foreman', 's_d4b1da9f', 304, 56),
  (310066, '', 'conversation/death_watch_foreman', 's_3055077f', 0, 58),
  (310067, '', 'conversation/death_watch_foreman', 's_83d1549d', 0, 52),
  (310068, '', 'conversation/death_watch_foreman', 's_b491aba5', 0, 53),
  (310069, '', 'conversation/death_watch_foreman', 's_e55f453d', 0, 61),
  (310070, '', 'conversation/death_watch_foreman', 's_b99aaac2', 0, 58),
  (310071, '', 'conversation/death_watch_foreman', 's_dbf0d0f9', 305, 73),
  (310072, '', 'conversation/death_watch_foreman', 's_ed0d4e5a', 0, 72),
  (310073, '', 'conversation/death_watch_foreman', 's_dbf0d0f9', 305, 73),
  (310074, '', 'conversation/death_watch_foreman', 's_dbf0d0f9', 306, 81),
  (310075, '', 'conversation/death_watch_insane_miner', 's_3fb7180e', 0, 2),
  (310076, '', 'conversation/death_watch_insane_miner', 's_7c3e9069', 307, 3),
  (310077, '', 'conversation/death_watch_insane_miner', 's_4fe1bc67', 307, 3),
  (310078, '', 'conversation/death_watch_insane_miner', 's_16968d33', 308, 4),
  (310079, '', 'conversation/death_watch_insane_miner', 's_7c3e9069', 307, 3),
  (310080, '', 'conversation/death_watch_insane_miner', 's_42a2316b', 309, 6),
  (310081, '', 'conversation/death_watch_insane_miner', 's_7c83bd45', 0, 7),
  (310082, '', 'conversation/death_watch_insane_miner', 's_7c3e9069', 307, 3),
  (310083, '', 'conversation/death_watch_medical_droid', 's_ab36bcfc', 310, 2),
  (310084, '', 'conversation/death_watch_medical_droid', 's_82d3782a', 0, 3),
  (310085, '', 'conversation/death_watch_treadwell', 's_4fcd015f', 311, 2),
  (310086, '', 'conversation/death_watch_treadwell', 's_8e9e4ef9', 0, 2),
  (310087, '', 'conversation/death_watch_technician', 's_bb1676fc', 0, 2),
  (310088, '', 'conversation/death_watch_technician', 's_1cc2ceff', 0, 3),
  (310089, '', 'conversation/death_watch_technician', 's_cbf95857', 0, 9),
  (310090, '', 'conversation/death_watch_technician', 's_a0c1a32f', 0, 4),
  (310091, '', 'conversation/death_watch_technician', 's_406a4ae2', 0, 5),
  (310092, '', 'conversation/death_watch_technician', 's_d7a232dc', 0, 3),
  (310093, '', 'conversation/death_watch_technician', 's_c4446dd7', 0, 6),
  (310094, '', 'conversation/death_watch_technician', 's_a0c1a32f', 0, 4),
  (310095, '', 'conversation/death_watch_technician', 's_bd5476c4', 0, 7),
  (310096, '', 'conversation/death_watch_technician', 's_72f8ec3a', 0, 8),
  (310097, '', 'conversation/death_watch_technician', 's_bd5476c4', 0, 7),
  (310098, '', 'conversation/death_watch_technician', 's_72f8ec3a', 0, 8),
  (310099, '', 'conversation/death_watch_technician', 's_a0c1a32f', 0, 4),
  (310100, '', 'conversation/death_watch_technician', 's_17aa7854', 312, 10),
  (310101, '', 'conversation/death_watch_technician', 's_1a05844b', 0, 9),
  (310102, '', 'conversation/death_watch_technician', 's_7d875e15', 316, 15),
  (310103, '', 'conversation/death_watch_technician', 's_3bc0260c', 0, 9),
  (310104, '', 'conversation/death_watch_technician', 's_373533eb', 312, 15),
  (310105, '', 'conversation/death_watch_technician', 's_1a05844b', 0, 9),
  (310106, '', 'conversation/death_watch_scientist', 's_5c9a6921', 0, 2),
  (310107, '', 'conversation/death_watch_scientist', 's_499c388b', 0, 3),
  (310108, '', 'conversation/death_watch_scientist', 's_504b2f50', 0, 4),
  (310109, '', 'conversation/death_watch_scientist', 's_e7b6a48e', 0, 5),
  (310110, '', 'conversation/death_watch_scientist', 's_63e494d6', 0, 5),
  (310111, '', 'conversation/death_watch_scientist', 's_2313ac9e', 0, 6),
  (310112, '', 'conversation/death_watch_scientist', 's_e7b6a48e', 0, 5),
  (310113, '', 'conversation/death_watch_scientist', 's_6462ee3d', 0, 7),
  (310114, '', 'conversation/death_watch_scientist', 's_e7b6a48e', 0, 5),
  (310115, '', 'conversation/death_watch_scientist', 's_6462ee3d', 0, 7),
  (310116, '', 'conversation/death_watch_scientist', 's_be3bfbe9', 0, 10),
  (310117, '', 'conversation/death_watch_scientist', 's_378814dd', 0, 20),
  (310118, '', 'conversation/death_watch_scientist', 's_1a745122', 0, 30),
  (310119, '', 'conversation/death_watch_scientist', 's_6789e90e', 0, 11),
  (310120, '', 'conversation/death_watch_scientist', 's_58a0e26', 0, 12),
  (310121, '', 'conversation/death_watch_scientist', 's_e11df8ba', 0, 13),
  (310122, '', 'conversation/death_watch_scientist', 's_8d3d9470', 0, 14),
  (310123, '', 'conversation/death_watch_scientist', 's_6789e90e', 0, 21),
  (310124, '', 'conversation/death_watch_scientist', 's_58a0e26', 0, 22),
  (310125, '', 'conversation/death_watch_scientist', 's_e11df8ba', 0, 23),
  (310126, '', 'conversation/death_watch_scientist', 's_8d3d9470', 0, 14),
  (310127, '', 'conversation/death_watch_scientist', 's_6789e90e', 0, 31),
  (310128, '', 'conversation/death_watch_scientist', 's_58a0e26', 0, 32),
  (310129, '', 'conversation/death_watch_scientist', 's_e11df8ba', 0, 13),
  (310130, '', 'conversation/death_watch_imperial_herald', 's_6decea2a', 313, 2),
  (310131, '', 'conversation/death_watch_imperial_herald', 's_ecc5dd3c', 0, 3),
  (310132, '', 'conversation/death_watch_imperial_herald', 's_43908466', 0, 4),
  (310133, '', 'conversation/death_watch_imperial_herald', 's_8107be6d', 0, 5),
  (310134, '', 'conversation/death_watch_imperial_herald', 's_e62fc90c', 0, 7),
  (310135, '', 'conversation/death_watch_imperial_herald', 's_210b4c5b', 313, 8),
  (310136, '', 'conversation/death_watch_imperial_herald', 's_6405e2a0', 0, 5),
  (310137, '', 'conversation/death_watch_imperial_herald', 's_210b4c5b', 313, 8),
  (310138, '', 'conversation/death_watch_imperial_herald', 's_f61ed984', 0, 6),
  (310139, '', 'conversation/death_watch_imperial_herald', 's_b6b25f13', 0, 9),
  (310140, '', 'conversation/death_watch_imperial_herald', 's_4f1e472e', 314, 11),
  (310141, '', 'conversation/death_watch_imperial_herald', 's_dc839e59', 0, 12),
  (310142, '', 'conversation/death_watch_imperial_herald', 's_5bc39fc9', 0, 13),
  (310143, '', 'conversation/death_watch_imperial_herald', 's_55aa1278', 0, 14),
  (310144, '', 'conversation/death_watch_imperial_herald', 's_f70821a3', 315, 15),
  (310145, '', 'conversation/death_watch_imperial_herald', 's_aaed8520', 0, 9),
  (310146, '', 'conversation/death_watch_rebel_herald', 's_62104343', 0, 2),
  (310147, '', 'conversation/death_watch_rebel_herald', 's_a0822589', 0, 2),
  (310148, '', 'conversation/death_watch_rebel_herald', 's_938e28a4', 0, 5),
  (310149, '', 'conversation/death_watch_rebel_herald', 's_823eed0c', 313, 3),
  (310150, '', 'conversation/death_watch_rebel_herald', 's_6f2c6f44', 0, 4),
  (310151, '', 'conversation/death_watch_rebel_herald', 's_4f240e90', 0, 5),
  (310152, '', 'conversation/death_watch_rebel_herald', 's_5c3cdba4', 313, 3),
  (310153, '', 'conversation/death_watch_rebel_herald', 's_4f240e90', 0, 5),
  (310154, '', 'conversation/death_watch_rebel_herald', 's_9b06da0', 314, 11),
  (310155, '', 'conversation/death_watch_rebel_herald', 's_dc839e59', 0, 12),
  (310156, '', 'conversation/death_watch_rebel_herald', 's_28f5f7c5', 0, 13),
  (310157, '', 'conversation/death_watch_rebel_herald', 's_8d495981', 0, 14),
  (310158, '', 'conversation/death_watch_rebel_herald', 's_f70821a3', 315, 15),
  (310159, '', 'conversation/death_watch_rebel_herald', 's_c1c188ab', 0, 16),
  (310160, '', 'conversation/death_watch_rebel_herald', 's_c1c188ab', 0, 16),
  (310161, '', 'conversation/boba_fett', 's_ab11aabd', 0, 5),
  (310162, '', 'conversation/boba_fett', 's_515da73f', 0, 2),
  (310163, '', 'conversation/boba_fett', 's_783590a2', 0, 3),
  (310164, '', 'conversation/boba_fett', 's_ab11aabd', 0, 5),
  (310165, '', 'conversation/boba_fett', 's_783590a2', 0, 3),
  (310166, '', 'conversation/boba_fett', 's_ab11aabd', 0, 5),
  (310167, '', 'conversation/boba_fett', 's_f215b084', 0, 4),
  (310168, '', 'conversation/boba_fett', 's_4c801419', 0, 6),
  (310169, '', 'conversation/boba_fett', 's_1122d80a', 0, 21),
  (310170, '', 'conversation/boba_fett', 's_ab11aabd', 0, 5);

INSERT IGNORE INTO conversation_option_batches (id, option_id) VALUES
  (310001, 310001),
  (310001, 310002),
  (310002, 310003),
  (310002, 310004),
  (310003, 310005),
  (310003, 310006),
  (310004, 310007),
  (310005, 310008),
  (310005, 310009),
  (310006, 310010),
  (310006, 310011),
  (310007, 310012),
  (310007, 310013),
  (310007, 310014),
  (310008, 310015),
  (310008, 310016),
  (310009, 310017),
  (310009, 310018),
  (310009, 310019),
  (310010, 310020),
  (310010, 310021),
  (310010, 310022),
  (310011, 310023),
  (310011, 310024),
  (310011, 310025),
  (310012, 310026),
  (310012, 310027),
  (310013, 310028),
  (310013, 310029),
  (310013, 310030),
  (310014, 310031),
  (310014, 310032),
  (310014, 310033),
  (310015, 310034),
  (310015, 310035),
  (310016, 310036),
  (310017, 310037),
  (310017, 310038),
  (310018, 310039),
  (310019, 310040),
  (310019, 310041),
  (310020, 310042),
  (310020, 310043),
  (310020, 310044),
  (310021, 310045),
  (310021, 310046),
  (310021, 310047),
  (310022, 310048),
  (310022, 310049),
  (310022, 310050),
  (310023, 310051),
  (310023, 310052),
  (310024, 310053),
  (310024, 310054),
  (310025, 310055),
  (310026, 310056),
  (310026, 310057),
  (310027, 310058),
  (310027, 310059),
  (310027, 310060),
  (310028, 310061),
  (310029, 310062),
  (310029, 310063),
  (310029, 310064),
  (310030, 310065),
  (310030, 310066),
  (310031, 310067),
  (310031, 310068),
  (310032, 310069),
  (310032, 310070),
  (310033, 310071),
  (310033, 310072),
  (310034, 310073),
  (310035, 310074),
  (310036, 310075),
  (310036, 310076),
  (310036, 310077),
  (310037, 310078),
  (310037, 310079),
  (310038, 310080),
  (310038, 310081),
  (310038, 310082),
  (310039, 310083),
  (310039, 310084),
  (310040, 310085),
  (310040, 310086),
  (310041, 310087),
  (310041, 310088),
  (310041, 310089),
  (310042, 310090),
  (310042, 310091),
  (310042, 310092),
  (310043, 310093),
  (310043, 310094),
  (310044, 310095),
  (310044, 310096),
  (310045, 310097),
  (310045, 310098),
  (310046, 310099),
  (310047, 310100),
  (310047, 310101),
  (310048, 310102),
  (310048, 310103),
  (310049, 310104),
  (310049, 310105),
  (310050, 310106),
  (310050, 310107),
  (310051, 310108),
  (310051, 310109),
  (310052, 310110),
  (310053, 310111),
  (310053, 310112),
  (310054, 310113),
  (310055, 310114),
  (310055, 310115),
  (310056, 310116),
  (310056, 310117),
  (310056, 310118),
  (310057, 310119),
  (310058, 310120),
  (310059, 310121),
  (310060, 310122),
  (310061, 310123),
  (310062, 310124),
  (310063, 310125),
  (310064, 310126),
  (310065, 310127),
  (310066, 310128),
  (310067, 310129),
  (310068, 310130),
  (310068, 310131),
  (310068, 310132),
  (310068, 310133),
  (310069, 310134),
  (310070, 310135),
  (310070, 310136),
  (310071, 310137),
  (310071, 310138),
  (310072, 310139),
  (310073, 310140),
  (310073, 310141),
  (310073, 310142),
  (310073, 310143),
  (310073, 310144),
  (310074, 310145),
  (310075, 310146),
  (310075, 310147),
  (310075, 310148),
  (310076, 310149),
  (310076, 310150),
  (310076, 310151),
  (310077, 310152),
  (310077, 310153),
  (310078, 310154),
  (310078, 310155),
  (310078, 310156),
  (310078, 310157),
  (310078, 310158),
  (310079, 310159),
  (310080, 310160),
  (310081, 310161),
  (310081, 310162),
  (310081, 310163),
  (310082, 310164),
  (310082, 310165),
  (310083, 310166),
  (310084, 310167),
  (310084, 310168),
  (310085, 310169),
  (310086, 310170);

INSERT IGNORE INTO conversation_pages (conversation_id, page, customText, stfFile, stfVariable, option_batch, animation) VALUES
  (2961, 1, '', 'conversation/death_watch_foreman', 's_8dc6968d', 310001, 0),
  (2961, 2, '', 'conversation/death_watch_foreman', 's_81b8b95b', 310002, 0),
  (2961, 3, '', 'conversation/death_watch_foreman', 's_dd6f26cc', 310003, 0),
  (2961, 4, '', 'conversation/death_watch_foreman', 's_e83ca277', 310004, 0),
  (2961, 5, '', 'conversation/death_watch_foreman', 's_7a654750', 310005, 0),
  (2961, 6, '', 'conversation/death_watch_foreman', 's_1fe41c46', 310006, 0),
  (2961, 7, '', 'conversation/death_watch_foreman', 's_c2d12633', 310007, 0),
  (2961, 8, '', 'conversation/death_watch_foreman', 's_b75a73ed', 310008, 0),
  (2961, 9, '', 'conversation/death_watch_foreman', 's_645da2b5', 310009, 0),
  (2961, 10, '', 'conversation/death_watch_foreman', 's_45d9624a', 310010, 0),
  (2961, 11, '', 'conversation/death_watch_foreman', 's_471cd71d', 310011, 0),
  (2961, 12, '', 'conversation/death_watch_foreman', 's_d1b18b50', 310012, 0),
  (2961, 13, '', 'conversation/death_watch_foreman', 's_d8f6c63f', 0, 0),
  (2961, 14, '', 'conversation/death_watch_foreman', 's_de774e37', 0, 0),
  (2961, 15, '', 'conversation/death_watch_foreman', 's_c7f1e2ee', 310013, 0),
  (2961, 16, '', 'conversation/death_watch_foreman', 's_1511575f', 310014, 0),
  (2961, 17, '', 'conversation/death_watch_foreman', 's_8f36c784', 0, 0),
  (2961, 18, '', 'conversation/death_watch_foreman', 's_d9db9b00', 0, 0),
  (2961, 20, '', 'conversation/death_watch_foreman', 's_4f17ac67', 310015, 0),
  (2961, 21, '', 'conversation/death_watch_foreman', 's_fb5cf4cd', 0, 0),
  (2961, 22, '', 'conversation/death_watch_foreman', 's_44557f4a', 310016, 0),
  (2961, 30, '', 'conversation/death_watch_foreman', 's_27b9acbc', 310017, 0),
  (2961, 31, '', 'conversation/death_watch_foreman', 's_3310d1b6', 310018, 0),
  (2961, 32, '', 'conversation/death_watch_foreman', 's_9b4dd6c7', 310019, 0),
  (2961, 33, '', 'conversation/death_watch_foreman', 's_d1eff807', 310020, 0),
  (2961, 34, '', 'conversation/death_watch_foreman', 's_9cf7119e', 310021, 0),
  (2961, 35, '', 'conversation/death_watch_foreman', 's_51b7892e', 310022, 0),
  (2961, 36, '', 'conversation/death_watch_foreman', 's_bc5213a', 310023, 0),
  (2961, 37, '', 'conversation/death_watch_foreman', 's_787e689e', 0, 0),
  (2961, 38, '', 'conversation/death_watch_foreman', 's_579c9bc5', 0, 0),
  (2961, 40, '', 'conversation/death_watch_foreman', 's_7b9dc7c7', 310024, 0),
  (2961, 41, '', 'conversation/death_watch_foreman', 's_3b67f1eb', 0, 0),
  (2961, 50, '', 'conversation/death_watch_foreman', 's_dd7c0dd3', 310025, 0),
  (2961, 51, '', 'conversation/death_watch_foreman', 's_286d283f', 310026, 0),
  (2961, 52, '', 'conversation/death_watch_foreman', 's_e5e9e886', 310027, 0),
  (2961, 53, '', 'conversation/death_watch_foreman', 's_8deeb761', 310028, 0),
  (2961, 55, '', 'conversation/death_watch_foreman', 's_b4feb773', 310029, 0),
  (2961, 56, '', 'conversation/death_watch_foreman', 's_262e7b86', 0, 0),
  (2961, 57, '', 'conversation/death_watch_foreman', 's_95879f15', 310030, 0),
  (2961, 58, '', 'conversation/death_watch_foreman', 's_23cbff5d', 0, 0),
  (2961, 59, '', 'conversation/death_watch_foreman', 's_286d283f', 310031, 0),
  (2961, 60, '', 'conversation/death_watch_foreman', 's_4af1601a', 310032, 0),
  (2961, 61, '', 'conversation/death_watch_foreman', 's_6b8a415c', 0, 0),
  (2961, 70, '', 'conversation/death_watch_foreman', 's_1b208070', 310033, 0),
  (2961, 72, '', 'conversation/death_watch_foreman', 's_95879f15', 310034, 0),
  (2961, 73, '', 'conversation/death_watch_foreman', 's_18426338', 0, 0),
  (2961, 74, '', 'conversation/death_watch_foreman', 's_52f3e83e', 0, 0),
  (2961, 80, '', 'conversation/death_watch_foreman', 's_e1dd8e6e', 310035, 0),
  (2961, 81, '', 'conversation/death_watch_foreman', 's_63fae5b4', 0, 0),
  (2961, 82, '', 'conversation/death_watch_foreman', 's_5af847c7', 0, 0),
  (2961, 83, '', 'conversation/death_watch_foreman', 's_1d1d45a9', 0, 0),
  (2962, 1, '', 'conversation/death_watch_insane_miner', 's_21632dd', 310036, 0),
  (2962, 2, '', 'conversation/death_watch_insane_miner', 's_87bb258b', 310037, 0),
  (2962, 3, '', 'conversation/death_watch_insane_miner', 's_99f3d3be', 0, 0),
  (2962, 4, '', 'conversation/death_watch_insane_miner', 's_2ff0df5', 0, 0),
  (2962, 5, '', 'conversation/death_watch_insane_miner', 's_ce67a12e', 310038, 0),
  (2962, 6, '', 'conversation/death_watch_insane_miner', 's_e810685f', 0, 0),
  (2962, 7, '', 'conversation/death_watch_insane_miner', 's_2efed805', 0, 0),
  (2962, 8, '', 'conversation/death_watch_insane_miner', 's_c2b7bf76', 0, 0),
  (2963, 1, '', 'conversation/death_watch_medical_droid', 's_22f2cc9b', 310039, 0),
  (2963, 2, '', 'conversation/death_watch_medical_droid', 's_6a6a070d', 0, 0),
  (2963, 3, '', 'conversation/death_watch_medical_droid', 's_52a263b9', 0, 0),
  (2963, 4, '', 'conversation/death_watch_medical_droid', 's_46d286cc', 0, 0),
  (2964, 1, '', 'conversation/death_watch_treadwell', 's_9208410d', 310040, 0),
  (2964, 2, '', 'conversation/death_watch_treadwell', 's_9208410d', 0, 0),
  (2965, 1, '', 'conversation/death_watch_technician', 's_8b67f49d', 310041, 0),
  (2965, 2, '', 'conversation/death_watch_technician', 's_f7d4b8be', 310042, 0),
  (2965, 3, '', 'conversation/death_watch_technician', 's_25e933d3', 310043, 0),
  (2965, 4, '', 'conversation/death_watch_technician', 's_a8fb8b64', 310044, 0),
  (2965, 5, '', 'conversation/death_watch_technician', 's_bb18b90f', 310045, 0),
  (2965, 6, '', 'conversation/death_watch_technician', 's_45ae332c', 310046, 0),
  (2965, 7, '', 'conversation/death_watch_technician', 's_c74f6e65', 310047, 0),
  (2965, 8, '', 'conversation/death_watch_technician', 's_fc578c95', 0, 0),
  (2965, 9, '', 'conversation/death_watch_technician', 's_aad4d52', 0, 0),
  (2965, 10, '', 'conversation/death_watch_technician', 's_fe84832a', 0, 0),
  (2965, 11, '', 'conversation/death_watch_technician', 's_1fb416ce', 0, 0),
  (2965, 12, '', 'conversation/death_watch_technician', 's_cba682eb', 0, 0),
  (2965, 13, '', 'conversation/death_watch_technician', 's_bd52a08a', 310048, 0),
  (2965, 14, '', 'conversation/death_watch_technician', 's_32b29b58', 0, 0),
  (2965, 15, '', 'conversation/death_watch_technician', 's_9a8c12bc', 0, 0),
  (2965, 16, '', 'conversation/death_watch_technician', 's_3cab69e3', 310049, 0),
  (2965, 17, '', 'conversation/death_watch_technician', 's_33381eda', 0, 0),
  (2966, 1, '', 'conversation/death_watch_scientist', 's_66da3f03', 310050, 0),
  (2966, 2, '', 'conversation/death_watch_scientist', 's_6a31dcdf', 310051, 0),
  (2966, 3, '', 'conversation/death_watch_scientist', 's_aabf00d1', 310052, 0),
  (2966, 4, '', 'conversation/death_watch_scientist', 's_8ea92d7b', 310053, 0),
  (2966, 5, '', 'conversation/death_watch_scientist', 's_ac332e1a', 310054, 0),
  (2966, 6, '', 'conversation/death_watch_scientist', 's_e45dce3', 310055, 0),
  (2966, 7, '', 'conversation/death_watch_scientist', 's_8a0630b2', 310056, 0),
  (2966, 10, '', 'conversation/death_watch_scientist', 's_e32f0a5b', 310057, 0),
  (2966, 11, '', 'conversation/death_watch_scientist', 's_c8dd74ed', 310058, 0),
  (2966, 12, '', 'conversation/death_watch_scientist', 's_a7d1b9b8', 310059, 0),
  (2966, 13, '', 'conversation/death_watch_scientist', 's_76196af', 310060, 0),
  (2966, 14, '', 'conversation/death_watch_scientist', 's_2f08b49c', 0, 0),
  (2966, 20, '', 'conversation/death_watch_scientist', 's_25d8aa7d', 310061, 0),
  (2966, 21, '', 'conversation/death_watch_scientist', 's_c8dd74ed', 310062, 0),
  (2966, 22, '', 'conversation/death_watch_scientist', 's_ef0cca06', 310063, 0),
  (2966, 23, '', 'conversation/death_watch_scientist', 's_14718ef0', 310064, 0),
  (2966, 30, '', 'conversation/death_watch_scientist', 's_59959987', 310065, 0),
  (2966, 31, '', 'conversation/death_watch_scientist', 's_c8dd74ed', 310066, 0),
  (2966, 32, '', 'conversation/death_watch_scientist', 's_4b6c9d58', 310067, 0),
  (2967, 1, '', 'conversation/death_watch_imperial_herald', 's_527f9e64', 310068, 0),
  (2967, 2, '', 'conversation/death_watch_imperial_herald', 's_126d6e08', 310069, 0),
  (2967, 3, '', 'conversation/death_watch_imperial_herald', 's_1b104a9f', 310070, 0),
  (2967, 4, '', 'conversation/death_watch_imperial_herald', 's_622c3f31', 310071, 0),
  (2967, 5, '', 'conversation/death_watch_imperial_herald', 's_71f459c7', 0, 0),
  (2967, 6, '', 'conversation/death_watch_imperial_herald', 's_2979d13', 0, 0),
  (2967, 7, '', 'conversation/death_watch_imperial_herald', 's_732f795f', 0, 0),
  (2967, 8, '', 'conversation/death_watch_imperial_herald', 's_e478107c', 310072, 0),
  (2967, 9, '', 'conversation/death_watch_imperial_herald', 's_406804c7', 0, 0),
  (2967, 10, '', 'conversation/death_watch_imperial_herald', 's_1a897bb0', 310073, 0),
  (2967, 11, '', 'conversation/death_watch_imperial_herald', 's_2c258e47', 0, 0),
  (2967, 12, '', 'conversation/death_watch_imperial_herald', 's_382404f', 0, 0),
  (2967, 13, '', 'conversation/death_watch_imperial_herald', 's_16f71658', 310074, 0),
  (2967, 14, '', 'conversation/death_watch_imperial_herald', 's_4e028860', 0, 0),
  (2967, 15, '', 'conversation/death_watch_imperial_herald', 's_79b531ae', 0, 0),
  (2967, 20, '', 'conversation/death_watch_imperial_herald', 's_b2cb2cbf', 0, 0),
  (2967, 30, '', 'conversation/death_watch_imperial_herald', 's_d441c51a', 0, 0),
  (2968, 1, '', 'conversation/death_watch_rebel_herald', 's_940cb841', 310075, 0),
  (2968, 2, '', 'conversation/death_watch_rebel_herald', 's_aa852a2c', 310076, 0),
  (2968, 3, '', 'conversation/death_watch_rebel_herald', 's_f4474b2c', 0, 0),
  (2968, 4, '', 'conversation/death_watch_rebel_herald', 's_7089401b', 310077, 0),
  (2968, 5, '', 'conversation/death_watch_rebel_herald', 's_afdd35a1', 0, 0),
  (2968, 10, '', 'conversation/death_watch_rebel_herald', 's_8361bfd1', 310078, 0),
  (2968, 11, '', 'conversation/death_watch_rebel_herald', 's_37b46abd', 0, 0),
  (2968, 12, '', 'conversation/death_watch_rebel_herald', 's_e99ef1de', 0, 0),
  (2968, 13, '', 'conversation/death_watch_rebel_herald', 's_2d06d9f7', 310079, 0),
  (2968, 14, '', 'conversation/death_watch_rebel_herald', 's_37890704', 310080, 0),
  (2968, 15, '', 'conversation/death_watch_rebel_herald', 's_88a6fa7d', 0, 0),
  (2968, 16, '', 'conversation/death_watch_rebel_herald', 's_2d4bb338', 0, 0),
  (2968, 20, '', 'conversation/death_watch_rebel_herald', 's_f0d30da9', 0, 0),
  (2968, 30, '', 'conversation/death_watch_rebel_herald', 's_95369855', 0, 0),
  (2969, 1, '', 'conversation/death_watch_rescue_scientist', 's_d3b5ac87', 0, 0),
  (2969, 2, '', 'conversation/death_watch_rescue_scientist', 's_b4b8c363', 0, 0),
  (2969, 3, '', 'conversation/death_watch_rescue_scientist', 's_bbc873d5', 0, 0),
  (2970, 1, '', 'conversation/boba_fett', 's_8e66f1ea', 310081, 0),
  (2970, 2, '', 'conversation/boba_fett', 's_6ad7d226', 310082, 0),
  (2970, 3, '', 'conversation/boba_fett', 's_76956672', 310083, 0),
  (2970, 4, '', 'conversation/boba_fett', 's_262c1b3f', 0, 0),
  (2970, 5, '', 'conversation/boba_fett', 's_d586da5f', 310084, 0),
  (2970, 6, '', 'conversation/boba_fett', 's_58de331a', 0, 0),
  (2970, 20, '', 'conversation/boba_fett', 's_3c8497c', 310085, 0),
  (2970, 21, '', 'conversation/boba_fett', 's_8e66f1ea', 310086, 0),
  (2970, 30, '', 'conversation/boba_fett', 's_4386e081', 0, 0);

-- those who stand there already have something to say now
UPDATE persistent_npcs SET family = 13 WHERE id IN (47513078675, 47513075873);
UPDATE persistent_npcs SET firstName = 'Commander', lastName = 'D''krn' WHERE id = 47513075873;

INSERT IGNORE INTO persistent_npc_attributes (npc_id, attribute_id, value, `order`)
  SELECT v.id, a.id, v.value, 0 FROM (
    SELECT 47513078675 AS id, 'base_conversation' AS name, '2970' AS value
    UNION ALL SELECT 47513075873, 'base_conversation', '2967'
  ) v INNER JOIN attributes a ON (a.name = v.name);

-- Boba Fett's word, the foreman's battery and pumps, his mineral every three days, the blood, the scientist
INSERT IGNORE INTO quest_definitions (quest_id, name, repeatable, wait_seconds) VALUES
  (12861, 'watch_leave', 0, 0),
  (12862, 'watch_foreman', 0, 0),
  (12863, 'watch_alum', 1, 259200),
  (12864, 'watch_blood', 0, 0),
  (12865, 'watch_rescue', 0, 0);

INSERT IGNORE INTO quest_rewards (quest_id, step, place, kind, what, item_family, item_type, amount, one_of, chosen) VALUES
  (12862, 5, 0, 'item', '', 9, 9810, 1, 0, 0),
  (12863, 1, 0, 'item', '', 9, 9810, 1, 0, 0),
  (12864, 1, 0, 'faction', 'imperial', 0, 0, 500, 0, 0),
  (12865, 1, 0, 'item', '', 9, 9820, 1, 0, 0),
  (12865, 2, 0, 'faction', 'rebel', 0, 0, 500, 0, 0);

-- what they carry
INSERT IGNORE INTO loot_pool_items (pool, item_type_id, item_family, weight) VALUES
  ('watch_stabilizer', 9818, 9, 1),
  ('watch_blood', 9813, 9, 1),
  ('watch_liquids', 9811, 9, 1),
  ('watch_liquids', 9812, 9, 1),
  ('watch_gel', 9808, 9, 1),
  ('watch_jetpack', 9814, 9, 1),
  ('watch_jetpack', 9815, 9, 1),
  ('watch_jetpack', 9816, 9, 1),
  ('watch_odds', 9819, 9, 1),
  ('watch_odds', 9820, 9, 1),
  ('watch_odds', 9821, 9, 1),
  ('watch_schematics', (SELECT MIN(id) FROM item_types WHERE object_string = 'object/tangible/loot/loot_schematic/shared_death_watch_pistol_de10_schematic.iff'), 9, 1),
  ('watch_schematics', (SELECT MIN(id) FROM item_types WHERE object_string = 'object/tangible/loot/loot_schematic/shared_death_watch_executioners_hack_schematic.iff'), 9, 1),
  ('watch_schematics', (SELECT MIN(id) FROM item_types WHERE object_string = 'object/tangible/loot/dungeon/death_watch_bunker/shared_pistol_de10_barrel.iff'), 13, 2),
  ('watch_rebreather', (SELECT MIN(id) FROM item_types WHERE object_string = 'object/tangible/wearables/goggles/shared_rebreather.iff'), 7, 1),
  ('bounty_hunter', (SELECT MIN(id) FROM item_types WHERE object_string = 'object/tangible/wearables/armor/bounty_hunter/shared_armor_bounty_hunter_helmet.iff'), 7, 1),
  ('bounty_hunter', (SELECT MIN(id) FROM item_types WHERE object_string = 'object/tangible/wearables/armor/bounty_hunter/shared_armor_bounty_hunter_bracer_l.iff'), 7, 1),
  ('bounty_hunter', (SELECT MIN(id) FROM item_types WHERE object_string = 'object/tangible/wearables/armor/bounty_hunter/shared_armor_bounty_hunter_bracer_r.iff'), 7, 1),
  ('bounty_hunter', (SELECT MIN(id) FROM item_types WHERE object_string = 'object/tangible/wearables/armor/bounty_hunter/shared_armor_bounty_hunter_chest_plate.iff'), 7, 1),
  ('bounty_hunter', (SELECT MIN(id) FROM item_types WHERE object_string = 'object/tangible/wearables/armor/bounty_hunter/shared_armor_bounty_hunter_bicep_l.iff'), 7, 1),
  ('bounty_hunter', (SELECT MIN(id) FROM item_types WHERE object_string = 'object/tangible/wearables/armor/bounty_hunter/shared_armor_bounty_hunter_bicep_r.iff'), 7, 1),
  ('bounty_hunter', (SELECT MIN(id) FROM item_types WHERE object_string = 'object/tangible/wearables/armor/bounty_hunter/shared_armor_bounty_hunter_boots.iff'), 7, 1),
  ('bounty_hunter', (SELECT MIN(id) FROM item_types WHERE object_string = 'object/tangible/wearables/armor/bounty_hunter/shared_armor_bounty_hunter_leggings.iff'), 7, 1),
  ('bounty_hunter', (SELECT MIN(id) FROM item_types WHERE object_string = 'object/tangible/wearables/armor/bounty_hunter/shared_armor_bounty_hunter_gloves.iff'), 7, 1),
  ('bounty_hunter', (SELECT MIN(id) FROM item_types WHERE object_string = 'object/tangible/wearables/armor/bounty_hunter/shared_armor_bounty_hunter_belt.iff'), 7, 1),
  ('jetpack_base', 9817, 9, 1);

INSERT IGNORE INTO loot_rules (id, pool, npc_match, chance_first, chance_more, max_items, exceptional, legendary, mods, social_group, level_from, level_to, source) VALUES
  (3851, 'watch_stabilizer', 'mand_bunker_dthwatch_gold', 1, 0.2, 2, NULL, NULL, 0, '', 0, 65535, 'Publish 10; players'' guides, December 2004: always, two seen'),
  (3852, 'watch_blood', 'mand_bunker_dthwatch_gold', 1, 0, 1, NULL, NULL, 0, '', 0, 65535, 'players'' guides, December 2004'),
  (3853, 'watch_liquids', 'mand_bunker_dthwatch_gold', 0.01, 0, 1, NULL, NULL, 0, '', 0, 65535, 'players'' guides, December 2004: 1 percent'),
  (3854, 'watch_liquids', 'mand_bunker_dthwatch_silver', 0.01, 0, 1, NULL, NULL, 0, '', 0, 65535, 'players'' guides, December 2004: 1 percent'),
  (3855, 'watch_liquids', 'mand_bunker_dthwatch_grey', 0.01, 0, 1, NULL, NULL, 0, '', 0, 65535, 'players'' guides, December 2004: 1 percent'),
  (3856, 'watch_liquids', 'mand_bunker_dthwatch_red', 0.005, 0, 1, NULL, NULL, 0, '', 0, 65535, 'who: swganh wiki, players'' guides; the chance: our own choice'),
  (3857, 'watch_gel', 'mand_bunker_dthwatch_silver', 0.05, 0, 1, NULL, NULL, 0, '', 0, 65535, 'who: swganh wiki, players'' guides; the chance: our own choice'),
  (3858, 'watch_gel', 'mand_bunker_dthwatch_grey', 0.05, 0, 1, NULL, NULL, 0, '', 0, 65535, 'who: swganh wiki, players'' guides; the chance: our own choice'),
  (3859, 'watch_gel', 'mand_bunker_dthwatch_red', 0.05, 0, 1, NULL, NULL, 0, '', 0, 65535, 'who: swganh wiki, players'' guides; the chance: our own choice'),
  (3860, 'watch_jetpack', 'mand_bunker_dthwatch_silver', 0.02, 0, 1, NULL, NULL, 0, '', 0, 65535, 'who: swganh wiki, players'' guides; the chance: our own choice'),
  (3861, 'watch_jetpack', 'mand_bunker_dthwatch_grey', 0.02, 0, 1, NULL, NULL, 0, '', 0, 65535, 'who: swganh wiki, players'' guides; the chance: our own choice'),
  (3862, 'watch_jetpack', 'mand_bunker_dthwatch_red', 0.02, 0, 1, NULL, NULL, 0, '', 0, 65535, 'who: swganh wiki, players'' guides; the chance: our own choice'),
  (3863, 'watch_jetpack', 'mand_bunker_blksun_%_int', 0.01, 0, 1, NULL, NULL, 0, '', 0, 65535, 'who: swganh wiki, players'' guides; the chance: our own choice'),
  (3864, 'watch_odds', 'mand_bunker_dthwatch_%', 0.05, 0, 1, NULL, NULL, 0, '', 0, 65535, 'who: swganh wiki, players'' guides; the chance: our own choice'),
  (3865, 'watch_odds', 'mand_bunker_blksun_%_int', 0.05, 0, 1, NULL, NULL, 0, '', 0, 65535, 'who: swganh wiki, players'' guides; the chance: our own choice'),
  (3866, 'watch_schematics', 'mand_bunker_blksun_%', 0.01, 0, 1, NULL, NULL, 0, '', 0, 65535, 'who: swganh wiki, players'' guides; the chance: our own choice'),
  (3867, 'watch_schematics', 'mand_bunker_dthwatch_silver', 0.01, 0, 1, NULL, NULL, 0, '', 0, 65535, 'who: swganh wiki, players'' guides; the chance: our own choice'),
  (3868, 'watch_rebreather', 'mand_bunker_super_battle_droid', 0.02, 0, 1, NULL, NULL, 0, '', 0, 65535, 'who: swganh wiki, players'' guides; the chance: our own choice'),
  (3869, 'bounty_hunter', 'humanoid', 0.05, 0, 1, NULL, NULL, 0, 'Black Sun', 0, 65535, 'who: swganh wiki, players'' guides; the chance: our own choice'),
  (3870, 'jetpack_base', 'humanoid', 0.002, 0, 1, NULL, NULL, 0, 'Black Sun', 0, 65535, 'game wiki: 1 in 500');

-- their plain names: an exceptional piece has one of its own made of it; dealers in arms buy them. The price is our own choice
INSERT IGNORE INTO junk_items (item_type_id, buyer, price, only_looted, name) VALUES
  ((SELECT MIN(id) FROM item_types WHERE object_string = 'object/tangible/wearables/armor/bounty_hunter/shared_armor_bounty_hunter_helmet.iff'), 'arms', 175, 1, 'Bounty Hunter Helmet'),
  ((SELECT MIN(id) FROM item_types WHERE object_string = 'object/tangible/wearables/armor/bounty_hunter/shared_armor_bounty_hunter_bracer_l.iff'), 'arms', 175, 1, 'Bounty Hunter Left Bracer'),
  ((SELECT MIN(id) FROM item_types WHERE object_string = 'object/tangible/wearables/armor/bounty_hunter/shared_armor_bounty_hunter_bracer_r.iff'), 'arms', 175, 1, 'Bounty Hunter Right Bracer'),
  ((SELECT MIN(id) FROM item_types WHERE object_string = 'object/tangible/wearables/armor/bounty_hunter/shared_armor_bounty_hunter_chest_plate.iff'), 'arms', 175, 1, 'Bounty Hunter Chest Plate'),
  ((SELECT MIN(id) FROM item_types WHERE object_string = 'object/tangible/wearables/armor/bounty_hunter/shared_armor_bounty_hunter_bicep_l.iff'), 'arms', 175, 1, 'Bounty Hunter Left Bicep'),
  ((SELECT MIN(id) FROM item_types WHERE object_string = 'object/tangible/wearables/armor/bounty_hunter/shared_armor_bounty_hunter_bicep_r.iff'), 'arms', 175, 1, 'Bounty Hunter Right Bicep'),
  ((SELECT MIN(id) FROM item_types WHERE object_string = 'object/tangible/wearables/armor/bounty_hunter/shared_armor_bounty_hunter_boots.iff'), 'arms', 175, 1, 'Bounty Hunter Boots'),
  ((SELECT MIN(id) FROM item_types WHERE object_string = 'object/tangible/wearables/armor/bounty_hunter/shared_armor_bounty_hunter_leggings.iff'), 'arms', 175, 1, 'Bounty Hunter Leggings'),
  ((SELECT MIN(id) FROM item_types WHERE object_string = 'object/tangible/wearables/armor/bounty_hunter/shared_armor_bounty_hunter_gloves.iff'), 'arms', 175, 1, 'Bounty Hunter Gloves'),
  ((SELECT MIN(id) FROM item_types WHERE object_string = 'object/tangible/wearables/armor/bounty_hunter/shared_armor_bounty_hunter_belt.iff'), 'arms', 175, 1, 'Bounty Hunter Belt'),
  ((SELECT MIN(id) FROM item_types WHERE object_string = 'object/weapon/ranged/pistol/shared_pistol_geonosian_sonic_blaster_loot.iff'), 'arms', 175, 1, 'Geonosian Sonic Blaster');

-- who stands where: reconstructed
-- the old keys of these tables point to tables that nothing fills any more (docs/SPAWNS.md)
SET @park_checks = @@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS = 0;

INSERT IGNORE INTO creature_groups (id, creature_group_id, creature_id) VALUES
  (30901, 30901, 25522),
  (30902, 30901, 25523),
  (30903, 30901, 25524),
  (30904, 30902, 25521),
  (30905, 30902, 25525),
  (30906, 30903, 25527),
  (30907, 30903, 25528),
  (30908, 30903, 25529),
  (30909, 30904, 25527),
  (30910, 30905, 25522),
  (30911, 30905, 25523),
  (30912, 30905, 25524),
  (30913, 30906, 25527),
  (30914, 30906, 25528),
  (30915, 30907, 25529),
  (30916, 30907, 25530),
  (30917, 30908, 25518),
  (30918, 30909, 25529),
  (30919, 30909, 25528),
  (30920, 30910, 25530),
  (30921, 30911, 25518),
  (30922, 30911, 25519),
  (30923, 30912, 25529),
  (30924, 30913, 25519),
  (30925, 30914, 25518),
  (30926, 30915, 25526),
  (30927, 30915, 25520),
  (30928, 30916, 25519),
  (30929, 30917, 25531),
  (30930, 30918, 25531),
  (30931, 30919, 25521),
  (30932, 30919, 25525);

INSERT IGNORE INTO lair_templates (id, lair_object_string, stf_name, stf_file, stf_detail_name, stf_detail_file) VALUES
  (30901, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30902, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30903, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30904, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30905, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30906, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30907, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30908, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30909, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30910, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30911, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30912, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30913, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30914, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30915, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30916, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30917, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30918, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30919, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30920, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30921, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30922, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30923, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30924, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30925, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30926, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30927, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30928, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30929, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30930, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30931, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30932, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30933, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30934, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30935, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30936, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30937, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30938, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30939, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30940, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30941, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30942, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30943, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30944, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30945, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30946, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30947, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30948, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30949, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30950, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30951, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30952, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30953, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30954, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30955, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30956, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30957, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30958, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30959, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30960, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30961, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30962, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30963, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30964, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30965, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30966, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30967, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30968, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30969, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30970, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30971, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30972, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30973, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30974, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30975, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30976, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30977, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30978, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30979, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30980, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30981, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30982, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30983, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30984, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30985, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30986, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30987, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30988, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30989, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30990, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30991, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30992, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30993, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', '');

INSERT IGNORE INTO lairs (id, creature_spawn_region, family, faction, lair_template, creature_group, count, spawn_x, spawn_y, spawn_z, spawn_dir_Y, spawn_dir_W) VALUES
  (30901, 805, 9, 1, 30901, 30901, 1, -32.0, -12.0, -7.5, 1, 0),
  (30902, 805, 9, 1, 30902, 30902, 1, -18.5, -12.0, 28.5, 1, 0),
  (30903, 805, 9, 1, 30903, 30903, 1, -41.5, -18.8, 30.5, 1, 0),
  (30904, 805, 9, 1, 30904, 30904, 1, -2.5, -12.0, 30.5, 1, 0),
  (30905, 805, 9, 1, 30905, 30901, 1, -71.3, -20.0, 23.5, 1, 0),
  (30906, 805, 9, 1, 30906, 30901, 1, -57.3, -20.0, 38.5, 1, 0),
  (30907, 805, 9, 1, 30907, 30905, 1, -75.5, -20.0, 53.5, 1, 0),
  (30908, 805, 9, 1, 30908, 30905, 1, -75.5, -20.0, -6.5, 1, 0),
  (30909, 805, 9, 1, 30909, 30906, 1, -126.0, -20.0, -25.5, 1, 0),
  (30910, 805, 9, 1, 30910, 30907, 1, -126.0, -20.0, -53.5, 1, 0),
  (30911, 805, 9, 1, 30911, 30902, 1, -88.5, -20.0, -81.5, 1, 0),
  (30912, 805, 9, 1, 30912, 30901, 1, -74.5, -20.0, -95.5, 1, 0),
  (30913, 805, 9, 1, 30913, 30908, 1, -65.5, -20.0, -76.5, 1, 0),
  (30914, 805, 9, 1, 30914, 30905, 1, -105.0, -20.0, -100.5, 1, 0),
  (30915, 805, 9, 1, 30915, 30905, 1, -93.5, -20.0, -112.0, 1, 0),
  (30916, 805, 9, 1, 30916, 30902, 1, -74.0, -20.0, -41.5, 1, 0),
  (30917, 805, 9, 1, 30917, 30905, 1, -38.0, -20.0, -41.5, 1, 0),
  (30918, 805, 9, 1, 30918, 30909, 1, -7.0, -20.0, -41.5, 1, 0),
  (30919, 805, 9, 1, 30919, 30910, 1, -56.0, -20.0, -41.5, 1, 0),
  (30920, 805, 9, 1, 30920, 30911, 1, -1.3, -20.0, -55.5, 1, 0),
  (30921, 805, 9, 1, 30921, 30912, 1, -1.3, -20.0, -78.5, 1, 0),
  (30922, 805, 9, 1, 30922, 30906, 1, 22.5, -20.0, -40.5, 1, 0),
  (30923, 805, 9, 1, 30923, 30905, 1, -4.3, -24.0, -110.0, 1, 0),
  (30924, 805, 9, 1, 30924, 30902, 1, -28.3, -30.2, -113.0, 1, 0),
  (30925, 805, 9, 1, 30925, 30905, 1, 6.5, -28.0, -57.3, 1, 0),
  (30926, 805, 9, 1, 30926, 30902, 1, 33.5, -28.0, -55.3, 1, 0),
  (30927, 805, 9, 1, 30927, 30907, 1, -3.5, -32.0, -38.3, 1, 0),
  (30928, 805, 9, 1, 30928, 30902, 1, 9.5, -31.9, -85.3, 1, 0),
  (30929, 805, 9, 1, 30929, 30905, 1, 71.5, -32.0, -99.3, 1, 0),
  (30930, 805, 9, 1, 30930, 30913, 1, 69.7, -32.0, -88.5, 1, 0),
  (30931, 805, 9, 1, 30931, 30901, 1, 84.5, -32.0, -98.3, 1, 0),
  (30932, 805, 9, 1, 30932, 30914, 1, 92.5, -32.0, -80.3, 1, 0),
  (30933, 805, 9, 1, 30933, 30914, 1, 93.5, -32.0, -67.5, 1, 0),
  (30934, 805, 9, 1, 30934, 30910, 1, 111.5, -32.0, -87.3, 1, 0),
  (30935, 805, 9, 1, 30935, 30905, 1, -8.3, -52.0, -131.5, 1, 0),
  (30936, 805, 9, 1, 30936, 30902, 1, 13.7, -52.0, -143.5, 1, 0),
  (30937, 805, 9, 1, 30937, 30911, 1, -28.0, -52.0, -166.1, 1, 0),
  (30938, 805, 9, 1, 30938, 30902, 1, -19.3, -52.0, -95.5, 1, 0),
  (30939, 805, 9, 1, 30939, 30905, 1, -2.3, -52.0, -89.5, 1, 0),
  (30940, 805, 9, 1, 30940, 30902, 1, 25.5, -60.0, -174.3, 1, 0),
  (30941, 805, 9, 1, 30941, 30901, 1, 26.0, -64.0, -137.5, 1, 0),
  (30942, 805, 9, 1, 30942, 30902, 1, 40.0, -64.0, -151.5, 1, 0),
  (30943, 805, 9, 1, 30943, 30902, 1, 113.5, -67.8, -164.5, 1, 0),
  (30944, 805, 9, 1, 30944, 30915, 1, 106.0, -68.0, -192.3, 1, 0),
  (30945, 805, 9, 1, 30945, 30902, 1, 123.0, -68.0, -183.3, 1, 0),
  (30946, 805, 9, 1, 30946, 30916, 1, 113.5, -64.0, -103.5, 1, 0),
  (30947, 805, 9, 1, 30947, 30917, 1, -62.9, -59.8, -181.5, 1, 0),
  (30948, 805, 9, 1, 30948, 30905, 1, -42.9, -59.8, -186.5, 1, 0),
  (30949, 805, 9, 1, 30949, 30914, 1, -25.9, -59.8, -180.5, 1, 0),
  (30950, 805, 9, 1, 30950, 30918, 1, -39.6, -59.8, -204.6, 1, 0),
  (30951, 805, 9, 1, 30951, 30917, 1, -15.0, -60.1, -277.8, 1, 0),
  (30952, 805, 9, 1, 30952, 30918, 1, -14.0, -60.2, -258.8, 1, 0),
  (30953, 805, 9, 1, 30953, 30902, 1, -14.0, -60.0, -238.8, 1, 0),
  (30954, 805, 9, 1, 30954, 30917, 1, 15.5, -61.1, -296.1, 1, 0),
  (30955, 805, 9, 1, 30955, 30905, 1, -42.5, -59.8, -296.6, 1, 0),
  (30956, 805, 9, 1, 30956, 30915, 1, -156.5, -60.1, -316.2, 1, 0),
  (30957, 805, 9, 1, 30957, 30902, 1, -136.5, -60.1, -319.2, 1, 0),
  (30958, 805, 9, 1, 30958, 30902, 1, -128.5, -59.7, -379.2, 1, 0),
  (30959, 805, 9, 1, 30959, 30902, 1, -127.5, -60.2, -361.2, 1, 0),
  (30960, 805, 9, 1, 30960, 30913, 1, -127.5, -60.2, -342.2, 1, 0),
  (30961, 805, 9, 1, 30961, 30901, 1, -127.5, -59.9, -303.2, 1, 0),
  (30962, 805, 9, 1, 30962, 30917, 1, -118.5, -60.2, -320.2, 1, 0),
  (30963, 805, 9, 1, 30963, 30918, 1, -83.5, -59.8, -216.9, 1, 0),
  (30964, 805, 9, 1, 30964, 30917, 1, -94.5, -59.8, -217.5, 1, 0),
  (30965, 805, 9, 1, 30965, 30918, 1, -123.6, -59.8, -214.9, 1, 0),
  (30966, 805, 9, 1, 30966, 30917, 1, -128.5, -60.0, -145.5, 1, 0),
  (30967, 805, 9, 1, 30967, 30907, 1, -126.5, -60.0, -164.5, 1, 0),
  (30968, 805, 9, 1, 30968, 30917, 1, -95.5, -60.1, -145.5, 1, 0),
  (30969, 805, 9, 1, 30969, 30914, 1, -147.6, -59.8, -146.5, 1, 0),
  (30970, 805, 9, 1, 30970, 30917, 1, -150.4, -60.0, -181.3, 1, 0),
  (30971, 805, 9, 1, 30971, 30902, 1, -151.5, -60.0, -106.5, 1, 0),
  (30972, 805, 9, 1, 30972, 30905, 1, -178.5, -59.8, -121.5, 1, 0),
  (30973, 805, 9, 1, 30973, 30902, 1, -222.5, -60.0, -124.5, 1, 0),
  (30974, 805, 9, 1, 30974, 30918, 1, -177.4, -60.0, -139.3, 1, 0),
  (30975, 805, 9, 1, 30975, 30917, 1, -211.0, -60.1, -195.9, 1, 0),
  (30976, 805, 9, 1, 30976, 30918, 1, -210.0, -60.2, -176.9, 1, 0),
  (30977, 805, 9, 1, 30977, 30905, 1, -210.0, -60.0, -155.9, 1, 0),
  (30978, 805, 9, 1, 30978, 30902, 1, -224.5, -60.0, -220.5, 1, 0),
  (30979, 805, 9, 1, 30979, 30918, 1, -174.5, -59.8, -217.5, 1, 0),
  (30980, 805, 9, 1, 30980, 30917, 1, -184.6, -60.4, -248.5, 1, 0),
  (30981, 805, 9, 1, 30981, 30902, 1, -180.6, -60.2, -266.5, 1, 0),
  (30982, 805, 9, 1, 30982, 30918, 1, -173.6, -59.8, -314.6, 1, 0),
  (30983, 805, 9, 1, 30983, 30914, 1, -173.6, -59.8, -296.6, 1, 0),
  (30984, 805, 9, 1, 30984, 30919, 1, -14.0, -32.0, -97.0, 1, 0),
  (30985, 805, 9, 1, 30985, 30913, 1, -28.0, -32.0, -80.0, 1, 0),
  (30986, 805, 9, 1, 30986, 30901, 1, 35.0, -32.0, -105.0, 1, 0),
  (30987, 805, 9, 1, 30987, 30914, 1, 50.4, -32.0, -115.3, 1, 0),
  (30988, 805, 9, 1, 30988, 30908, 1, 35.0, -52.0, -135.0, 1, 0),
  (30989, 805, 9, 1, 30989, 30902, 1, 50.0, -52.0, -130.0, 1, 0),
  (30990, 805, 9, 1, 30990, 30905, 1, 55.0, -52.0, -112.0, 1, 0),
  (30991, 805, 9, 1, 30991, 30901, 1, 85.0, -64.0, -125.0, 1, 0),
  (30992, 805, 9, 1, 30992, 30905, 1, 104.0, -64.0, -140.0, 1, 0),
  (30993, 805, 9, 1, 30993, 30902, 1, 88.0, -64.0, -145.0, 1, 0);

INSERT IGNORE INTO lair_attributes (id, lair_id, attribute_id, value, `order`)
  SELECT v.line, v.lair, a.id, v.value, 0 FROM (
    SELECT 215001 AS line, 30901 AS lair, 'lair_cell' AS name, '5996315' AS value
    UNION ALL SELECT 215002, 30901, 'lair_slot_positions', '-32.0,-12.0,-7.5;-29.7,-12.0,-6.8'
    UNION ALL SELECT 215003, 30901, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 215004, 30901, 'lair_fix_position', '1'
    UNION ALL SELECT 215005, 30901, 'lair_invisible', '1'
    UNION ALL SELECT 215006, 30901, 'lair_wave_size', '2'
    UNION ALL SELECT 215007, 30901, 'lair_passive_waves', '3'
    UNION ALL SELECT 215008, 30901, 'lair_respawn_delay', '240000'
    UNION ALL SELECT 215009, 30901, 'lair_creatures_respawn_delay', '240000'
    UNION ALL SELECT 215010, 30901, 'creature_xp', '0'
    UNION ALL SELECT 215011, 30901, 'creature_health', '1000'
    UNION ALL SELECT 215012, 30901, 'creature_strength', '1000'
    UNION ALL SELECT 215013, 30901, 'creature_constitution', '1000'
    UNION ALL SELECT 215014, 30902, 'lair_cell', '5996317'
    UNION ALL SELECT 215015, 30902, 'lair_slot_positions', '-18.5,-12.0,28.5'
    UNION ALL SELECT 215016, 30902, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 215017, 30902, 'lair_fix_position', '1'
    UNION ALL SELECT 215018, 30902, 'lair_invisible', '1'
    UNION ALL SELECT 215019, 30902, 'lair_wave_size', '1'
    UNION ALL SELECT 215020, 30902, 'lair_passive_waves', '3'
    UNION ALL SELECT 215021, 30902, 'lair_respawn_delay', '240000'
    UNION ALL SELECT 215022, 30902, 'lair_creatures_respawn_delay', '240000'
    UNION ALL SELECT 215023, 30902, 'creature_xp', '0'
    UNION ALL SELECT 215024, 30902, 'creature_health', '1000'
    UNION ALL SELECT 215025, 30902, 'creature_strength', '1000'
    UNION ALL SELECT 215026, 30902, 'creature_constitution', '1000'
    UNION ALL SELECT 215027, 30903, 'lair_cell', '5996317'
    UNION ALL SELECT 215028, 30903, 'lair_slot_positions', '-41.5,-18.8,30.5;-39.2,-17.6,31.2;-43.3,-19.6,32.1'
    UNION ALL SELECT 215029, 30903, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 215030, 30903, 'lair_fix_position', '1'
    UNION ALL SELECT 215031, 30903, 'lair_invisible', '1'
    UNION ALL SELECT 215032, 30903, 'lair_wave_size', '3'
    UNION ALL SELECT 215033, 30903, 'lair_passive_waves', '3'
    UNION ALL SELECT 215034, 30903, 'lair_respawn_delay', '240000'
    UNION ALL SELECT 215035, 30903, 'lair_creatures_respawn_delay', '240000'
    UNION ALL SELECT 215036, 30903, 'creature_xp', '0'
    UNION ALL SELECT 215037, 30903, 'creature_health', '1000'
    UNION ALL SELECT 215038, 30903, 'creature_strength', '1000'
    UNION ALL SELECT 215039, 30903, 'creature_constitution', '1000'
    UNION ALL SELECT 215040, 30904, 'lair_cell', '5996318'
    UNION ALL SELECT 215041, 30904, 'lair_slot_positions', '-2.5,-12.0,30.5;-0.2,-12.0,31.2'
    UNION ALL SELECT 215042, 30904, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 215043, 30904, 'lair_fix_position', '1'
    UNION ALL SELECT 215044, 30904, 'lair_invisible', '1'
    UNION ALL SELECT 215045, 30904, 'lair_wave_size', '2'
    UNION ALL SELECT 215046, 30904, 'lair_passive_waves', '3'
    UNION ALL SELECT 215047, 30904, 'lair_respawn_delay', '240000'
    UNION ALL SELECT 215048, 30904, 'lair_creatures_respawn_delay', '240000'
    UNION ALL SELECT 215049, 30904, 'creature_xp', '0'
    UNION ALL SELECT 215050, 30904, 'creature_health', '1000'
    UNION ALL SELECT 215051, 30904, 'creature_strength', '1000'
    UNION ALL SELECT 215052, 30904, 'creature_constitution', '1000'
    UNION ALL SELECT 215053, 30905, 'lair_cell', '5996319'
    UNION ALL SELECT 215054, 30905, 'lair_slot_positions', '-71.3,-20.0,23.5;-69.0,-20.0,24.2'
    UNION ALL SELECT 215055, 30905, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 215056, 30905, 'lair_fix_position', '1'
    UNION ALL SELECT 215057, 30905, 'lair_invisible', '1'
    UNION ALL SELECT 215058, 30905, 'lair_wave_size', '2'
    UNION ALL SELECT 215059, 30905, 'lair_passive_waves', '3'
    UNION ALL SELECT 215060, 30905, 'lair_respawn_delay', '240000'
    UNION ALL SELECT 215061, 30905, 'lair_creatures_respawn_delay', '240000'
    UNION ALL SELECT 215062, 30905, 'creature_xp', '0'
    UNION ALL SELECT 215063, 30905, 'creature_health', '1000'
    UNION ALL SELECT 215064, 30905, 'creature_strength', '1000'
    UNION ALL SELECT 215065, 30905, 'creature_constitution', '1000'
    UNION ALL SELECT 215066, 30906, 'lair_cell', '5996319'
    UNION ALL SELECT 215067, 30906, 'lair_slot_positions', '-57.3,-20.0,38.5;-55.0,-20.0,39.2'
    UNION ALL SELECT 215068, 30906, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 215069, 30906, 'lair_fix_position', '1'
    UNION ALL SELECT 215070, 30906, 'lair_invisible', '1'
    UNION ALL SELECT 215071, 30906, 'lair_wave_size', '2'
    UNION ALL SELECT 215072, 30906, 'lair_passive_waves', '3'
    UNION ALL SELECT 215073, 30906, 'lair_respawn_delay', '240000'
    UNION ALL SELECT 215074, 30906, 'lair_creatures_respawn_delay', '240000'
    UNION ALL SELECT 215075, 30906, 'creature_xp', '0'
    UNION ALL SELECT 215076, 30906, 'creature_health', '1000'
    UNION ALL SELECT 215077, 30906, 'creature_strength', '1000'
    UNION ALL SELECT 215078, 30906, 'creature_constitution', '1000'
    UNION ALL SELECT 215079, 30907, 'lair_cell', '5996320'
    UNION ALL SELECT 215080, 30907, 'lair_slot_positions', '-75.5,-20.0,53.5'
    UNION ALL SELECT 215081, 30907, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 215082, 30907, 'lair_fix_position', '1'
    UNION ALL SELECT 215083, 30907, 'lair_invisible', '1'
    UNION ALL SELECT 215084, 30907, 'lair_wave_size', '1'
    UNION ALL SELECT 215085, 30907, 'lair_passive_waves', '3'
    UNION ALL SELECT 215086, 30907, 'lair_respawn_delay', '240000'
    UNION ALL SELECT 215087, 30907, 'lair_creatures_respawn_delay', '240000'
    UNION ALL SELECT 215088, 30907, 'creature_xp', '0'
    UNION ALL SELECT 215089, 30907, 'creature_health', '1000'
    UNION ALL SELECT 215090, 30907, 'creature_strength', '1000'
    UNION ALL SELECT 215091, 30907, 'creature_constitution', '1000'
    UNION ALL SELECT 215092, 30908, 'lair_cell', '5996321'
    UNION ALL SELECT 215093, 30908, 'lair_slot_positions', '-75.5,-20.0,-6.5'
    UNION ALL SELECT 215094, 30908, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 215095, 30908, 'lair_fix_position', '1'
    UNION ALL SELECT 215096, 30908, 'lair_invisible', '1'
    UNION ALL SELECT 215097, 30908, 'lair_wave_size', '1'
    UNION ALL SELECT 215098, 30908, 'lair_passive_waves', '3'
    UNION ALL SELECT 215099, 30908, 'lair_respawn_delay', '240000'
    UNION ALL SELECT 215100, 30908, 'lair_creatures_respawn_delay', '240000'
    UNION ALL SELECT 215101, 30908, 'creature_xp', '0'
    UNION ALL SELECT 215102, 30908, 'creature_health', '1000'
    UNION ALL SELECT 215103, 30908, 'creature_strength', '1000'
    UNION ALL SELECT 215104, 30908, 'creature_constitution', '1000'
    UNION ALL SELECT 215105, 30909, 'lair_cell', '5996324'
    UNION ALL SELECT 215106, 30909, 'lair_slot_positions', '-126.0,-20.0,-25.5;-123.7,-20.0,-24.8'
    UNION ALL SELECT 215107, 30909, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 215108, 30909, 'lair_fix_position', '1'
    UNION ALL SELECT 215109, 30909, 'lair_invisible', '1'
    UNION ALL SELECT 215110, 30909, 'lair_wave_size', '2'
    UNION ALL SELECT 215111, 30909, 'lair_passive_waves', '3'
    UNION ALL SELECT 215112, 30909, 'lair_respawn_delay', '240000'
    UNION ALL SELECT 215113, 30909, 'lair_creatures_respawn_delay', '240000'
    UNION ALL SELECT 215114, 30909, 'creature_xp', '0'
    UNION ALL SELECT 215115, 30909, 'creature_health', '1000'
    UNION ALL SELECT 215116, 30909, 'creature_strength', '1000'
    UNION ALL SELECT 215117, 30909, 'creature_constitution', '1000'
    UNION ALL SELECT 215118, 30910, 'lair_cell', '5996325'
    UNION ALL SELECT 215119, 30910, 'lair_slot_positions', '-126.0,-20.0,-53.5;-123.7,-20.0,-52.8'
    UNION ALL SELECT 215120, 30910, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 215121, 30910, 'lair_fix_position', '1'
    UNION ALL SELECT 215122, 30910, 'lair_invisible', '1'
    UNION ALL SELECT 215123, 30910, 'lair_wave_size', '2'
    UNION ALL SELECT 215124, 30910, 'lair_passive_waves', '3'
    UNION ALL SELECT 215125, 30910, 'lair_respawn_delay', '240000'
    UNION ALL SELECT 215126, 30910, 'lair_creatures_respawn_delay', '240000'
    UNION ALL SELECT 215127, 30910, 'creature_xp', '0'
    UNION ALL SELECT 215128, 30910, 'creature_health', '1000'
    UNION ALL SELECT 215129, 30910, 'creature_strength', '1000'
    UNION ALL SELECT 215130, 30910, 'creature_constitution', '1000'
    UNION ALL SELECT 215131, 30911, 'lair_cell', '5996326'
    UNION ALL SELECT 215132, 30911, 'lair_slot_positions', '-88.5,-20.0,-81.5'
    UNION ALL SELECT 215133, 30911, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 215134, 30911, 'lair_fix_position', '1'
    UNION ALL SELECT 215135, 30911, 'lair_invisible', '1'
    UNION ALL SELECT 215136, 30911, 'lair_wave_size', '1'
    UNION ALL SELECT 215137, 30911, 'lair_passive_waves', '3'
    UNION ALL SELECT 215138, 30911, 'lair_respawn_delay', '240000'
    UNION ALL SELECT 215139, 30911, 'lair_creatures_respawn_delay', '240000'
    UNION ALL SELECT 215140, 30911, 'creature_xp', '0'
    UNION ALL SELECT 215141, 30911, 'creature_health', '1000'
    UNION ALL SELECT 215142, 30911, 'creature_strength', '1000'
    UNION ALL SELECT 215143, 30911, 'creature_constitution', '1000'
    UNION ALL SELECT 215144, 30912, 'lair_cell', '5996326'
    UNION ALL SELECT 215145, 30912, 'lair_slot_positions', '-74.5,-20.0,-95.5;-72.2,-20.0,-94.8'
    UNION ALL SELECT 215146, 30912, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 215147, 30912, 'lair_fix_position', '1'
    UNION ALL SELECT 215148, 30912, 'lair_invisible', '1'
    UNION ALL SELECT 215149, 30912, 'lair_wave_size', '2'
    UNION ALL SELECT 215150, 30912, 'lair_passive_waves', '3'
    UNION ALL SELECT 215151, 30912, 'lair_respawn_delay', '240000'
    UNION ALL SELECT 215152, 30912, 'lair_creatures_respawn_delay', '240000'
    UNION ALL SELECT 215153, 30912, 'creature_xp', '0'
    UNION ALL SELECT 215154, 30912, 'creature_health', '1000'
    UNION ALL SELECT 215155, 30912, 'creature_strength', '1000'
    UNION ALL SELECT 215156, 30912, 'creature_constitution', '1000'
    UNION ALL SELECT 215157, 30913, 'lair_cell', '5996327'
    UNION ALL SELECT 215158, 30913, 'lair_slot_positions', '-65.5,-20.0,-76.5;-63.2,-20.0,-75.8'
    UNION ALL SELECT 215159, 30913, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 215160, 30913, 'lair_fix_position', '1'
    UNION ALL SELECT 215161, 30913, 'lair_invisible', '1'
    UNION ALL SELECT 215162, 30913, 'lair_wave_size', '2'
    UNION ALL SELECT 215163, 30913, 'lair_passive_waves', '3'
    UNION ALL SELECT 215164, 30913, 'lair_respawn_delay', '240000'
    UNION ALL SELECT 215165, 30913, 'lair_creatures_respawn_delay', '240000'
    UNION ALL SELECT 215166, 30913, 'creature_xp', '0'
    UNION ALL SELECT 215167, 30913, 'creature_health', '1000'
    UNION ALL SELECT 215168, 30913, 'creature_strength', '1000'
    UNION ALL SELECT 215169, 30913, 'creature_constitution', '1000'
    UNION ALL SELECT 215170, 30914, 'lair_cell', '5996328'
    UNION ALL SELECT 215171, 30914, 'lair_slot_positions', '-105.0,-20.0,-100.5'
    UNION ALL SELECT 215172, 30914, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 215173, 30914, 'lair_fix_position', '1'
    UNION ALL SELECT 215174, 30914, 'lair_invisible', '1'
    UNION ALL SELECT 215175, 30914, 'lair_wave_size', '1'
    UNION ALL SELECT 215176, 30914, 'lair_passive_waves', '3'
    UNION ALL SELECT 215177, 30914, 'lair_respawn_delay', '240000'
    UNION ALL SELECT 215178, 30914, 'lair_creatures_respawn_delay', '240000'
    UNION ALL SELECT 215179, 30914, 'creature_xp', '0'
    UNION ALL SELECT 215180, 30914, 'creature_health', '1000'
    UNION ALL SELECT 215181, 30914, 'creature_strength', '1000'
    UNION ALL SELECT 215182, 30914, 'creature_constitution', '1000'
    UNION ALL SELECT 215183, 30915, 'lair_cell', '5996329'
    UNION ALL SELECT 215184, 30915, 'lair_slot_positions', '-93.5,-20.0,-112.0'
    UNION ALL SELECT 215185, 30915, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 215186, 30915, 'lair_fix_position', '1'
    UNION ALL SELECT 215187, 30915, 'lair_invisible', '1'
    UNION ALL SELECT 215188, 30915, 'lair_wave_size', '1'
    UNION ALL SELECT 215189, 30915, 'lair_passive_waves', '3'
    UNION ALL SELECT 215190, 30915, 'lair_respawn_delay', '240000'
    UNION ALL SELECT 215191, 30915, 'lair_creatures_respawn_delay', '240000'
    UNION ALL SELECT 215192, 30915, 'creature_xp', '0'
    UNION ALL SELECT 215193, 30915, 'creature_health', '1000'
    UNION ALL SELECT 215194, 30915, 'creature_strength', '1000'
    UNION ALL SELECT 215195, 30915, 'creature_constitution', '1000'
    UNION ALL SELECT 215196, 30916, 'lair_cell', '5996330'
    UNION ALL SELECT 215197, 30916, 'lair_slot_positions', '-74.0,-20.0,-41.5'
    UNION ALL SELECT 215198, 30916, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 215199, 30916, 'lair_fix_position', '1'
    UNION ALL SELECT 215200, 30916, 'lair_invisible', '1'
    UNION ALL SELECT 215201, 30916, 'lair_wave_size', '1'
    UNION ALL SELECT 215202, 30916, 'lair_passive_waves', '3'
    UNION ALL SELECT 215203, 30916, 'lair_respawn_delay', '240000'
    UNION ALL SELECT 215204, 30916, 'lair_creatures_respawn_delay', '240000'
    UNION ALL SELECT 215205, 30916, 'creature_xp', '0'
    UNION ALL SELECT 215206, 30916, 'creature_health', '1000'
    UNION ALL SELECT 215207, 30916, 'creature_strength', '1000'
    UNION ALL SELECT 215208, 30916, 'creature_constitution', '1000'
    UNION ALL SELECT 215209, 30917, 'lair_cell', '5996330'
    UNION ALL SELECT 215210, 30917, 'lair_slot_positions', '-38.0,-20.0,-41.5'
    UNION ALL SELECT 215211, 30917, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 215212, 30917, 'lair_fix_position', '1'
    UNION ALL SELECT 215213, 30917, 'lair_invisible', '1'
    UNION ALL SELECT 215214, 30917, 'lair_wave_size', '1'
    UNION ALL SELECT 215215, 30917, 'lair_passive_waves', '3'
    UNION ALL SELECT 215216, 30917, 'lair_respawn_delay', '240000'
    UNION ALL SELECT 215217, 30917, 'lair_creatures_respawn_delay', '240000'
    UNION ALL SELECT 215218, 30917, 'creature_xp', '0'
    UNION ALL SELECT 215219, 30917, 'creature_health', '1000'
    UNION ALL SELECT 215220, 30917, 'creature_strength', '1000'
    UNION ALL SELECT 215221, 30917, 'creature_constitution', '1000'
    UNION ALL SELECT 215222, 30918, 'lair_cell', '5996330'
    UNION ALL SELECT 215223, 30918, 'lair_slot_positions', '-7.0,-20.0,-41.5;-4.7,-20.0,-40.8'
    UNION ALL SELECT 215224, 30918, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 215225, 30918, 'lair_fix_position', '1'
    UNION ALL SELECT 215226, 30918, 'lair_invisible', '1'
    UNION ALL SELECT 215227, 30918, 'lair_wave_size', '2'
    UNION ALL SELECT 215228, 30918, 'lair_passive_waves', '3'
    UNION ALL SELECT 215229, 30918, 'lair_respawn_delay', '240000'
    UNION ALL SELECT 215230, 30918, 'lair_creatures_respawn_delay', '240000'
    UNION ALL SELECT 215231, 30918, 'creature_xp', '0'
    UNION ALL SELECT 215232, 30918, 'creature_health', '1000'
    UNION ALL SELECT 215233, 30918, 'creature_strength', '1000'
    UNION ALL SELECT 215234, 30918, 'creature_constitution', '1000'
    UNION ALL SELECT 215235, 30919, 'lair_cell', '5996330'
    UNION ALL SELECT 215236, 30919, 'lair_slot_positions', '-56.0,-20.0,-41.5'
    UNION ALL SELECT 215237, 30919, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 215238, 30919, 'lair_fix_position', '1'
    UNION ALL SELECT 215239, 30919, 'lair_invisible', '1'
    UNION ALL SELECT 215240, 30919, 'lair_wave_size', '1'
    UNION ALL SELECT 215241, 30919, 'lair_passive_waves', '3'
    UNION ALL SELECT 215242, 30919, 'lair_respawn_delay', '240000'
    UNION ALL SELECT 215243, 30919, 'lair_creatures_respawn_delay', '240000'
    UNION ALL SELECT 215244, 30919, 'creature_xp', '0'
    UNION ALL SELECT 215245, 30919, 'creature_health', '1000'
    UNION ALL SELECT 215246, 30919, 'creature_strength', '1000'
    UNION ALL SELECT 215247, 30919, 'creature_constitution', '1000'
    UNION ALL SELECT 215248, 30920, 'lair_cell', '5996332'
    UNION ALL SELECT 215249, 30920, 'lair_slot_positions', '-1.3,-20.0,-55.5;1.0,-20.0,-54.8'
    UNION ALL SELECT 215250, 30920, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 215251, 30920, 'lair_fix_position', '1'
    UNION ALL SELECT 215252, 30920, 'lair_invisible', '1'
    UNION ALL SELECT 215253, 30920, 'lair_wave_size', '2'
    UNION ALL SELECT 215254, 30920, 'lair_passive_waves', '3'
    UNION ALL SELECT 215255, 30920, 'lair_respawn_delay', '240000'
    UNION ALL SELECT 215256, 30920, 'lair_creatures_respawn_delay', '240000'
    UNION ALL SELECT 215257, 30920, 'creature_xp', '0'
    UNION ALL SELECT 215258, 30920, 'creature_health', '1000'
    UNION ALL SELECT 215259, 30920, 'creature_strength', '1000'
    UNION ALL SELECT 215260, 30920, 'creature_constitution', '1000'
    UNION ALL SELECT 215261, 30921, 'lair_cell', '5996332'
    UNION ALL SELECT 215262, 30921, 'lair_slot_positions', '-1.3,-20.0,-78.5'
    UNION ALL SELECT 215263, 30921, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 215264, 30921, 'lair_fix_position', '1'
    UNION ALL SELECT 215265, 30921, 'lair_invisible', '1'
    UNION ALL SELECT 215266, 30921, 'lair_wave_size', '1'
    UNION ALL SELECT 215267, 30921, 'lair_passive_waves', '3'
    UNION ALL SELECT 215268, 30921, 'lair_respawn_delay', '240000'
    UNION ALL SELECT 215269, 30921, 'lair_creatures_respawn_delay', '240000'
    UNION ALL SELECT 215270, 30921, 'creature_xp', '0'
    UNION ALL SELECT 215271, 30921, 'creature_health', '1000'
    UNION ALL SELECT 215272, 30921, 'creature_strength', '1000'
    UNION ALL SELECT 215273, 30921, 'creature_constitution', '1000'
    UNION ALL SELECT 215274, 30922, 'lair_cell', '5996333'
    UNION ALL SELECT 215275, 30922, 'lair_slot_positions', '22.5,-20.0,-40.5;24.8,-20.0,-39.8'
    UNION ALL SELECT 215276, 30922, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 215277, 30922, 'lair_fix_position', '1'
    UNION ALL SELECT 215278, 30922, 'lair_invisible', '1'
    UNION ALL SELECT 215279, 30922, 'lair_wave_size', '2'
    UNION ALL SELECT 215280, 30922, 'lair_passive_waves', '3'
    UNION ALL SELECT 215281, 30922, 'lair_respawn_delay', '240000'
    UNION ALL SELECT 215282, 30922, 'lair_creatures_respawn_delay', '240000'
    UNION ALL SELECT 215283, 30922, 'creature_xp', '0'
    UNION ALL SELECT 215284, 30922, 'creature_health', '1000'
    UNION ALL SELECT 215285, 30922, 'creature_strength', '1000'
    UNION ALL SELECT 215286, 30922, 'creature_constitution', '1000'
    UNION ALL SELECT 215287, 30923, 'lair_cell', '5996334'
    UNION ALL SELECT 215288, 30923, 'lair_slot_positions', '-4.3,-24.0,-110.0'
    UNION ALL SELECT 215289, 30923, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 215290, 30923, 'lair_fix_position', '1'
    UNION ALL SELECT 215291, 30923, 'lair_invisible', '1'
    UNION ALL SELECT 215292, 30923, 'lair_wave_size', '1'
    UNION ALL SELECT 215293, 30923, 'lair_passive_waves', '3'
    UNION ALL SELECT 215294, 30923, 'lair_respawn_delay', '240000'
    UNION ALL SELECT 215295, 30923, 'lair_creatures_respawn_delay', '240000'
    UNION ALL SELECT 215296, 30923, 'creature_xp', '0'
    UNION ALL SELECT 215297, 30923, 'creature_health', '1000'
    UNION ALL SELECT 215298, 30923, 'creature_strength', '1000'
    UNION ALL SELECT 215299, 30923, 'creature_constitution', '1000'
    UNION ALL SELECT 215300, 30924, 'lair_cell', '5996334'
    UNION ALL SELECT 215301, 30924, 'lair_slot_positions', '-28.3,-30.2,-113.0'
    UNION ALL SELECT 215302, 30924, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 215303, 30924, 'lair_fix_position', '1'
    UNION ALL SELECT 215304, 30924, 'lair_invisible', '1'
    UNION ALL SELECT 215305, 30924, 'lair_wave_size', '1'
    UNION ALL SELECT 215306, 30924, 'lair_passive_waves', '3'
    UNION ALL SELECT 215307, 30924, 'lair_respawn_delay', '240000'
    UNION ALL SELECT 215308, 30924, 'lair_creatures_respawn_delay', '240000'
    UNION ALL SELECT 215309, 30924, 'creature_xp', '0'
    UNION ALL SELECT 215310, 30924, 'creature_health', '1000'
    UNION ALL SELECT 215311, 30924, 'creature_strength', '1000'
    UNION ALL SELECT 215312, 30924, 'creature_constitution', '1000'
    UNION ALL SELECT 215313, 30925, 'lair_cell', '5996336'
    UNION ALL SELECT 215314, 30925, 'lair_slot_positions', '6.5,-28.0,-57.3'
    UNION ALL SELECT 215315, 30925, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 215316, 30925, 'lair_fix_position', '1'
    UNION ALL SELECT 215317, 30925, 'lair_invisible', '1'
    UNION ALL SELECT 215318, 30925, 'lair_wave_size', '1'
    UNION ALL SELECT 215319, 30925, 'lair_passive_waves', '3'
    UNION ALL SELECT 215320, 30925, 'lair_respawn_delay', '240000'
    UNION ALL SELECT 215321, 30925, 'lair_creatures_respawn_delay', '240000'
    UNION ALL SELECT 215322, 30925, 'creature_xp', '0'
    UNION ALL SELECT 215323, 30925, 'creature_health', '1000'
    UNION ALL SELECT 215324, 30925, 'creature_strength', '1000'
    UNION ALL SELECT 215325, 30925, 'creature_constitution', '1000'
    UNION ALL SELECT 215326, 30926, 'lair_cell', '5996336'
    UNION ALL SELECT 215327, 30926, 'lair_slot_positions', '33.5,-28.0,-55.3'
    UNION ALL SELECT 215328, 30926, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 215329, 30926, 'lair_fix_position', '1'
    UNION ALL SELECT 215330, 30926, 'lair_invisible', '1'
    UNION ALL SELECT 215331, 30926, 'lair_wave_size', '1'
    UNION ALL SELECT 215332, 30926, 'lair_passive_waves', '3'
    UNION ALL SELECT 215333, 30926, 'lair_respawn_delay', '240000'
    UNION ALL SELECT 215334, 30926, 'lair_creatures_respawn_delay', '240000'
    UNION ALL SELECT 215335, 30926, 'creature_xp', '0'
    UNION ALL SELECT 215336, 30926, 'creature_health', '1000'
    UNION ALL SELECT 215337, 30926, 'creature_strength', '1000'
    UNION ALL SELECT 215338, 30926, 'creature_constitution', '1000'
    UNION ALL SELECT 215339, 30927, 'lair_cell', '5996335'
    UNION ALL SELECT 215340, 30927, 'lair_slot_positions', '-3.5,-32.0,-38.3;-1.2,-32.0,-37.6'
    UNION ALL SELECT 215341, 30927, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 215342, 30927, 'lair_fix_position', '1'
    UNION ALL SELECT 215343, 30927, 'lair_invisible', '1'
    UNION ALL SELECT 215344, 30927, 'lair_wave_size', '2'
    UNION ALL SELECT 215345, 30927, 'lair_passive_waves', '3'
    UNION ALL SELECT 215346, 30927, 'lair_respawn_delay', '240000'
    UNION ALL SELECT 215347, 30927, 'lair_creatures_respawn_delay', '240000'
    UNION ALL SELECT 215348, 30927, 'creature_xp', '0'
    UNION ALL SELECT 215349, 30927, 'creature_health', '1000'
    UNION ALL SELECT 215350, 30927, 'creature_strength', '1000'
    UNION ALL SELECT 215351, 30927, 'creature_constitution', '1000'
    UNION ALL SELECT 215352, 30928, 'lair_cell', '5996337'
    UNION ALL SELECT 215353, 30928, 'lair_slot_positions', '9.5,-31.9,-85.3'
    UNION ALL SELECT 215354, 30928, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 215355, 30928, 'lair_fix_position', '1'
    UNION ALL SELECT 215356, 30928, 'lair_invisible', '1'
    UNION ALL SELECT 215357, 30928, 'lair_wave_size', '1'
    UNION ALL SELECT 215358, 30928, 'lair_passive_waves', '3'
    UNION ALL SELECT 215359, 30928, 'lair_respawn_delay', '240000'
    UNION ALL SELECT 215360, 30928, 'lair_creatures_respawn_delay', '240000'
    UNION ALL SELECT 215361, 30928, 'creature_xp', '0'
    UNION ALL SELECT 215362, 30928, 'creature_health', '1000'
    UNION ALL SELECT 215363, 30928, 'creature_strength', '1000'
    UNION ALL SELECT 215364, 30928, 'creature_constitution', '1000'
    UNION ALL SELECT 215365, 30929, 'lair_cell', '5996339'
    UNION ALL SELECT 215366, 30929, 'lair_slot_positions', '71.5,-32.0,-99.3'
    UNION ALL SELECT 215367, 30929, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 215368, 30929, 'lair_fix_position', '1'
    UNION ALL SELECT 215369, 30929, 'lair_invisible', '1'
    UNION ALL SELECT 215370, 30929, 'lair_wave_size', '1'
    UNION ALL SELECT 215371, 30929, 'lair_passive_waves', '3'
    UNION ALL SELECT 215372, 30929, 'lair_respawn_delay', '240000'
    UNION ALL SELECT 215373, 30929, 'lair_creatures_respawn_delay', '240000'
    UNION ALL SELECT 215374, 30929, 'creature_xp', '0'
    UNION ALL SELECT 215375, 30929, 'creature_health', '1000'
    UNION ALL SELECT 215376, 30929, 'creature_strength', '1000'
    UNION ALL SELECT 215377, 30929, 'creature_constitution', '1000'
    UNION ALL SELECT 215378, 30930, 'lair_cell', '5996340'
    UNION ALL SELECT 215379, 30930, 'lair_slot_positions', '69.7,-32.0,-88.5'
    UNION ALL SELECT 215380, 30930, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 215381, 30930, 'lair_fix_position', '1'
    UNION ALL SELECT 215382, 30930, 'lair_invisible', '1'
    UNION ALL SELECT 215383, 30930, 'lair_wave_size', '1'
    UNION ALL SELECT 215384, 30930, 'lair_passive_waves', '3'
    UNION ALL SELECT 215385, 30930, 'lair_respawn_delay', '240000'
    UNION ALL SELECT 215386, 30930, 'lair_creatures_respawn_delay', '240000'
    UNION ALL SELECT 215387, 30930, 'creature_xp', '0'
    UNION ALL SELECT 215388, 30930, 'creature_health', '1000'
    UNION ALL SELECT 215389, 30930, 'creature_strength', '1000'
    UNION ALL SELECT 215390, 30930, 'creature_constitution', '1000'
    UNION ALL SELECT 215391, 30931, 'lair_cell', '5996342'
    UNION ALL SELECT 215392, 30931, 'lair_slot_positions', '84.5,-32.0,-98.3;86.8,-32.0,-97.6'
    UNION ALL SELECT 215393, 30931, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 215394, 30931, 'lair_fix_position', '1'
    UNION ALL SELECT 215395, 30931, 'lair_invisible', '1'
    UNION ALL SELECT 215396, 30931, 'lair_wave_size', '2'
    UNION ALL SELECT 215397, 30931, 'lair_passive_waves', '3'
    UNION ALL SELECT 215398, 30931, 'lair_respawn_delay', '240000'
    UNION ALL SELECT 215399, 30931, 'lair_creatures_respawn_delay', '240000'
    UNION ALL SELECT 215400, 30931, 'creature_xp', '0'
    UNION ALL SELECT 215401, 30931, 'creature_health', '1000'
    UNION ALL SELECT 215402, 30931, 'creature_strength', '1000'
    UNION ALL SELECT 215403, 30931, 'creature_constitution', '1000'
    UNION ALL SELECT 215404, 30932, 'lair_cell', '5996342'
    UNION ALL SELECT 215405, 30932, 'lair_slot_positions', '92.5,-32.0,-80.3'
    UNION ALL SELECT 215406, 30932, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 215407, 30932, 'lair_fix_position', '1'
    UNION ALL SELECT 215408, 30932, 'lair_invisible', '1'
    UNION ALL SELECT 215409, 30932, 'lair_wave_size', '1'
    UNION ALL SELECT 215410, 30932, 'lair_passive_waves', '3'
    UNION ALL SELECT 215411, 30932, 'lair_respawn_delay', '240000'
    UNION ALL SELECT 215412, 30932, 'lair_creatures_respawn_delay', '240000'
    UNION ALL SELECT 215413, 30932, 'creature_xp', '0'
    UNION ALL SELECT 215414, 30932, 'creature_health', '1000'
    UNION ALL SELECT 215415, 30932, 'creature_strength', '1000'
    UNION ALL SELECT 215416, 30932, 'creature_constitution', '1000'
    UNION ALL SELECT 215417, 30933, 'lair_cell', '5996343'
    UNION ALL SELECT 215418, 30933, 'lair_slot_positions', '93.5,-32.0,-67.5'
    UNION ALL SELECT 215419, 30933, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 215420, 30933, 'lair_fix_position', '1'
    UNION ALL SELECT 215421, 30933, 'lair_invisible', '1'
    UNION ALL SELECT 215422, 30933, 'lair_wave_size', '1'
    UNION ALL SELECT 215423, 30933, 'lair_passive_waves', '3'
    UNION ALL SELECT 215424, 30933, 'lair_respawn_delay', '240000'
    UNION ALL SELECT 215425, 30933, 'lair_creatures_respawn_delay', '240000'
    UNION ALL SELECT 215426, 30933, 'creature_xp', '0'
    UNION ALL SELECT 215427, 30933, 'creature_health', '1000'
    UNION ALL SELECT 215428, 30933, 'creature_strength', '1000'
    UNION ALL SELECT 215429, 30933, 'creature_constitution', '1000'
    UNION ALL SELECT 215430, 30934, 'lair_cell', '5996344'
    UNION ALL SELECT 215431, 30934, 'lair_slot_positions', '111.5,-32.0,-87.3'
    UNION ALL SELECT 215432, 30934, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 215433, 30934, 'lair_fix_position', '1'
    UNION ALL SELECT 215434, 30934, 'lair_invisible', '1'
    UNION ALL SELECT 215435, 30934, 'lair_wave_size', '1'
    UNION ALL SELECT 215436, 30934, 'lair_passive_waves', '3'
    UNION ALL SELECT 215437, 30934, 'lair_respawn_delay', '240000'
    UNION ALL SELECT 215438, 30934, 'lair_creatures_respawn_delay', '240000'
    UNION ALL SELECT 215439, 30934, 'creature_xp', '0'
    UNION ALL SELECT 215440, 30934, 'creature_health', '1000'
    UNION ALL SELECT 215441, 30934, 'creature_strength', '1000'
    UNION ALL SELECT 215442, 30934, 'creature_constitution', '1000'
    UNION ALL SELECT 215443, 30935, 'lair_cell', '5996345'
    UNION ALL SELECT 215444, 30935, 'lair_slot_positions', '-8.3,-52.0,-131.5'
    UNION ALL SELECT 215445, 30935, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 215446, 30935, 'lair_fix_position', '1'
    UNION ALL SELECT 215447, 30935, 'lair_invisible', '1'
    UNION ALL SELECT 215448, 30935, 'lair_wave_size', '1'
    UNION ALL SELECT 215449, 30935, 'lair_passive_waves', '3'
    UNION ALL SELECT 215450, 30935, 'lair_respawn_delay', '240000'
    UNION ALL SELECT 215451, 30935, 'lair_creatures_respawn_delay', '240000'
    UNION ALL SELECT 215452, 30935, 'creature_xp', '0'
    UNION ALL SELECT 215453, 30935, 'creature_health', '1000'
    UNION ALL SELECT 215454, 30935, 'creature_strength', '1000'
    UNION ALL SELECT 215455, 30935, 'creature_constitution', '1000'
    UNION ALL SELECT 215456, 30936, 'lair_cell', '5996345'
    UNION ALL SELECT 215457, 30936, 'lair_slot_positions', '13.7,-52.0,-143.5'
    UNION ALL SELECT 215458, 30936, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 215459, 30936, 'lair_fix_position', '1'
    UNION ALL SELECT 215460, 30936, 'lair_invisible', '1'
    UNION ALL SELECT 215461, 30936, 'lair_wave_size', '1'
    UNION ALL SELECT 215462, 30936, 'lair_passive_waves', '3'
    UNION ALL SELECT 215463, 30936, 'lair_respawn_delay', '240000'
    UNION ALL SELECT 215464, 30936, 'lair_creatures_respawn_delay', '240000'
    UNION ALL SELECT 215465, 30936, 'creature_xp', '0'
    UNION ALL SELECT 215466, 30936, 'creature_health', '1000'
    UNION ALL SELECT 215467, 30936, 'creature_strength', '1000'
    UNION ALL SELECT 215468, 30936, 'creature_constitution', '1000'
    UNION ALL SELECT 215469, 30937, 'lair_cell', '5996378'
    UNION ALL SELECT 215470, 30937, 'lair_slot_positions', '-28.0,-52.0,-166.1;-25.7,-52.0,-165.4'
    UNION ALL SELECT 215471, 30937, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 215472, 30937, 'lair_fix_position', '1'
    UNION ALL SELECT 215473, 30937, 'lair_invisible', '1'
    UNION ALL SELECT 215474, 30937, 'lair_wave_size', '2'
    UNION ALL SELECT 215475, 30937, 'lair_passive_waves', '3'
    UNION ALL SELECT 215476, 30937, 'lair_respawn_delay', '240000'
    UNION ALL SELECT 215477, 30937, 'lair_creatures_respawn_delay', '240000'
    UNION ALL SELECT 215478, 30937, 'creature_xp', '0'
    UNION ALL SELECT 215479, 30937, 'creature_health', '1000'
    UNION ALL SELECT 215480, 30937, 'creature_strength', '1000'
    UNION ALL SELECT 215481, 30937, 'creature_constitution', '1000'
    UNION ALL SELECT 215482, 30938, 'lair_cell', '5996379'
    UNION ALL SELECT 215483, 30938, 'lair_slot_positions', '-19.3,-52.0,-95.5'
    UNION ALL SELECT 215484, 30938, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 215485, 30938, 'lair_fix_position', '1'
    UNION ALL SELECT 215486, 30938, 'lair_invisible', '1'
    UNION ALL SELECT 215487, 30938, 'lair_wave_size', '1'
    UNION ALL SELECT 215488, 30938, 'lair_passive_waves', '3'
    UNION ALL SELECT 215489, 30938, 'lair_respawn_delay', '240000'
    UNION ALL SELECT 215490, 30938, 'lair_creatures_respawn_delay', '240000'
    UNION ALL SELECT 215491, 30938, 'creature_xp', '0'
    UNION ALL SELECT 215492, 30938, 'creature_health', '1000'
    UNION ALL SELECT 215493, 30938, 'creature_strength', '1000'
    UNION ALL SELECT 215494, 30938, 'creature_constitution', '1000'
    UNION ALL SELECT 215495, 30939, 'lair_cell', '5996379'
    UNION ALL SELECT 215496, 30939, 'lair_slot_positions', '-2.3,-52.0,-89.5'
    UNION ALL SELECT 215497, 30939, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 215498, 30939, 'lair_fix_position', '1'
    UNION ALL SELECT 215499, 30939, 'lair_invisible', '1'
    UNION ALL SELECT 215500, 30939, 'lair_wave_size', '1'
    UNION ALL SELECT 215501, 30939, 'lair_passive_waves', '3'
    UNION ALL SELECT 215502, 30939, 'lair_respawn_delay', '240000'
    UNION ALL SELECT 215503, 30939, 'lair_creatures_respawn_delay', '240000'
    UNION ALL SELECT 215504, 30939, 'creature_xp', '0'
    UNION ALL SELECT 215505, 30939, 'creature_health', '1000'
    UNION ALL SELECT 215506, 30939, 'creature_strength', '1000'
    UNION ALL SELECT 215507, 30939, 'creature_constitution', '1000'
    UNION ALL SELECT 215508, 30940, 'lair_cell', '5996346'
    UNION ALL SELECT 215509, 30940, 'lair_slot_positions', '25.5,-60.0,-174.3'
    UNION ALL SELECT 215510, 30940, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 215511, 30940, 'lair_fix_position', '1'
    UNION ALL SELECT 215512, 30940, 'lair_invisible', '1'
    UNION ALL SELECT 215513, 30940, 'lair_wave_size', '1'
    UNION ALL SELECT 215514, 30940, 'lair_passive_waves', '3'
    UNION ALL SELECT 215515, 30940, 'lair_respawn_delay', '240000'
    UNION ALL SELECT 215516, 30940, 'lair_creatures_respawn_delay', '240000'
    UNION ALL SELECT 215517, 30940, 'creature_xp', '0'
    UNION ALL SELECT 215518, 30940, 'creature_health', '1000'
    UNION ALL SELECT 215519, 30940, 'creature_strength', '1000'
    UNION ALL SELECT 215520, 30940, 'creature_constitution', '1000'
    UNION ALL SELECT 215521, 30941, 'lair_cell', '5996347'
    UNION ALL SELECT 215522, 30941, 'lair_slot_positions', '26.0,-64.0,-137.5;28.3,-64.0,-136.8'
    UNION ALL SELECT 215523, 30941, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 215524, 30941, 'lair_fix_position', '1'
    UNION ALL SELECT 215525, 30941, 'lair_invisible', '1'
    UNION ALL SELECT 215526, 30941, 'lair_wave_size', '2'
    UNION ALL SELECT 215527, 30941, 'lair_passive_waves', '3'
    UNION ALL SELECT 215528, 30941, 'lair_respawn_delay', '240000'
    UNION ALL SELECT 215529, 30941, 'lair_creatures_respawn_delay', '240000'
    UNION ALL SELECT 215530, 30941, 'creature_xp', '0'
    UNION ALL SELECT 215531, 30941, 'creature_health', '1000'
    UNION ALL SELECT 215532, 30941, 'creature_strength', '1000'
    UNION ALL SELECT 215533, 30941, 'creature_constitution', '1000'
    UNION ALL SELECT 215534, 30942, 'lair_cell', '5996347'
    UNION ALL SELECT 215535, 30942, 'lair_slot_positions', '40.0,-64.0,-151.5'
    UNION ALL SELECT 215536, 30942, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 215537, 30942, 'lair_fix_position', '1'
    UNION ALL SELECT 215538, 30942, 'lair_invisible', '1'
    UNION ALL SELECT 215539, 30942, 'lair_wave_size', '1'
    UNION ALL SELECT 215540, 30942, 'lair_passive_waves', '3'
    UNION ALL SELECT 215541, 30942, 'lair_respawn_delay', '240000'
    UNION ALL SELECT 215542, 30942, 'lair_creatures_respawn_delay', '240000'
    UNION ALL SELECT 215543, 30942, 'creature_xp', '0'
    UNION ALL SELECT 215544, 30942, 'creature_health', '1000'
    UNION ALL SELECT 215545, 30942, 'creature_strength', '1000'
    UNION ALL SELECT 215546, 30942, 'creature_constitution', '1000'
    UNION ALL SELECT 215547, 30943, 'lair_cell', '5996350'
    UNION ALL SELECT 215548, 30943, 'lair_slot_positions', '113.5,-67.8,-164.5'
    UNION ALL SELECT 215549, 30943, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 215550, 30943, 'lair_fix_position', '1'
    UNION ALL SELECT 215551, 30943, 'lair_invisible', '1'
    UNION ALL SELECT 215552, 30943, 'lair_wave_size', '1'
    UNION ALL SELECT 215553, 30943, 'lair_passive_waves', '3'
    UNION ALL SELECT 215554, 30943, 'lair_respawn_delay', '240000'
    UNION ALL SELECT 215555, 30943, 'lair_creatures_respawn_delay', '240000'
    UNION ALL SELECT 215556, 30943, 'creature_xp', '0'
    UNION ALL SELECT 215557, 30943, 'creature_health', '1000'
    UNION ALL SELECT 215558, 30943, 'creature_strength', '1000'
    UNION ALL SELECT 215559, 30943, 'creature_constitution', '1000'
    UNION ALL SELECT 215560, 30944, 'lair_cell', '5996351'
    UNION ALL SELECT 215561, 30944, 'lair_slot_positions', '106.0,-68.0,-192.3;108.3,-68.0,-191.6;106.5,-68.0,-190.0'
    UNION ALL SELECT 215562, 30944, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 215563, 30944, 'lair_fix_position', '1'
    UNION ALL SELECT 215564, 30944, 'lair_invisible', '1'
    UNION ALL SELECT 215565, 30944, 'lair_wave_size', '3'
    UNION ALL SELECT 215566, 30944, 'lair_passive_waves', '3'
    UNION ALL SELECT 215567, 30944, 'lair_respawn_delay', '240000'
    UNION ALL SELECT 215568, 30944, 'lair_creatures_respawn_delay', '240000'
    UNION ALL SELECT 215569, 30944, 'creature_xp', '0'
    UNION ALL SELECT 215570, 30944, 'creature_health', '1000'
    UNION ALL SELECT 215571, 30944, 'creature_strength', '1000'
    UNION ALL SELECT 215572, 30944, 'creature_constitution', '1000'
    UNION ALL SELECT 215573, 30945, 'lair_cell', '5996351'
    UNION ALL SELECT 215574, 30945, 'lair_slot_positions', '123.0,-68.0,-183.3'
    UNION ALL SELECT 215575, 30945, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 215576, 30945, 'lair_fix_position', '1'
    UNION ALL SELECT 215577, 30945, 'lair_invisible', '1'
    UNION ALL SELECT 215578, 30945, 'lair_wave_size', '1'
    UNION ALL SELECT 215579, 30945, 'lair_passive_waves', '3'
    UNION ALL SELECT 215580, 30945, 'lair_respawn_delay', '240000'
    UNION ALL SELECT 215581, 30945, 'lair_creatures_respawn_delay', '240000'
    UNION ALL SELECT 215582, 30945, 'creature_xp', '0'
    UNION ALL SELECT 215583, 30945, 'creature_health', '1000'
    UNION ALL SELECT 215584, 30945, 'creature_strength', '1000'
    UNION ALL SELECT 215585, 30945, 'creature_constitution', '1000'
    UNION ALL SELECT 215586, 30946, 'lair_cell', '5996349'
    UNION ALL SELECT 215587, 30946, 'lair_slot_positions', '113.5,-64.0,-103.5;115.8,-64.0,-102.8'
    UNION ALL SELECT 215588, 30946, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 215589, 30946, 'lair_fix_position', '1'
    UNION ALL SELECT 215590, 30946, 'lair_invisible', '1'
    UNION ALL SELECT 215591, 30946, 'lair_wave_size', '2'
    UNION ALL SELECT 215592, 30946, 'lair_passive_waves', '3'
    UNION ALL SELECT 215593, 30946, 'lair_respawn_delay', '240000'
    UNION ALL SELECT 215594, 30946, 'lair_creatures_respawn_delay', '240000'
    UNION ALL SELECT 215595, 30946, 'creature_xp', '0'
    UNION ALL SELECT 215596, 30946, 'creature_health', '1000'
    UNION ALL SELECT 215597, 30946, 'creature_strength', '1000'
    UNION ALL SELECT 215598, 30946, 'creature_constitution', '1000'
    UNION ALL SELECT 215599, 30947, 'lair_cell', '5996352'
    UNION ALL SELECT 215600, 30947, 'lair_slot_positions', '-62.9,-59.8,-181.5;-60.6,-59.8,-180.8'
    UNION ALL SELECT 215601, 30947, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 215602, 30947, 'lair_fix_position', '1'
    UNION ALL SELECT 215603, 30947, 'lair_invisible', '1'
    UNION ALL SELECT 215604, 30947, 'lair_wave_size', '2'
    UNION ALL SELECT 215605, 30947, 'lair_passive_waves', '3'
    UNION ALL SELECT 215606, 30947, 'lair_respawn_delay', '240000'
    UNION ALL SELECT 215607, 30947, 'lair_creatures_respawn_delay', '240000'
    UNION ALL SELECT 215608, 30947, 'creature_xp', '0'
    UNION ALL SELECT 215609, 30947, 'creature_health', '1000'
    UNION ALL SELECT 215610, 30947, 'creature_strength', '1000'
    UNION ALL SELECT 215611, 30947, 'creature_constitution', '1000'
    UNION ALL SELECT 215612, 30948, 'lair_cell', '5996352'
    UNION ALL SELECT 215613, 30948, 'lair_slot_positions', '-42.9,-59.8,-186.5'
    UNION ALL SELECT 215614, 30948, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 215615, 30948, 'lair_fix_position', '1'
    UNION ALL SELECT 215616, 30948, 'lair_invisible', '1'
    UNION ALL SELECT 215617, 30948, 'lair_wave_size', '1'
    UNION ALL SELECT 215618, 30948, 'lair_passive_waves', '3'
    UNION ALL SELECT 215619, 30948, 'lair_respawn_delay', '240000'
    UNION ALL SELECT 215620, 30948, 'lair_creatures_respawn_delay', '240000'
    UNION ALL SELECT 215621, 30948, 'creature_xp', '0'
    UNION ALL SELECT 215622, 30948, 'creature_health', '1000'
    UNION ALL SELECT 215623, 30948, 'creature_strength', '1000'
    UNION ALL SELECT 215624, 30948, 'creature_constitution', '1000'
    UNION ALL SELECT 215625, 30949, 'lair_cell', '5996352'
    UNION ALL SELECT 215626, 30949, 'lair_slot_positions', '-25.9,-59.8,-180.5'
    UNION ALL SELECT 215627, 30949, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 215628, 30949, 'lair_fix_position', '1'
    UNION ALL SELECT 215629, 30949, 'lair_invisible', '1'
    UNION ALL SELECT 215630, 30949, 'lair_wave_size', '1'
    UNION ALL SELECT 215631, 30949, 'lair_passive_waves', '3'
    UNION ALL SELECT 215632, 30949, 'lair_respawn_delay', '240000'
    UNION ALL SELECT 215633, 30949, 'lair_creatures_respawn_delay', '240000'
    UNION ALL SELECT 215634, 30949, 'creature_xp', '0'
    UNION ALL SELECT 215635, 30949, 'creature_health', '1000'
    UNION ALL SELECT 215636, 30949, 'creature_strength', '1000'
    UNION ALL SELECT 215637, 30949, 'creature_constitution', '1000'
    UNION ALL SELECT 215638, 30950, 'lair_cell', '5996353'
    UNION ALL SELECT 215639, 30950, 'lair_slot_positions', '-39.6,-59.8,-204.6'
    UNION ALL SELECT 215640, 30950, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 215641, 30950, 'lair_fix_position', '1'
    UNION ALL SELECT 215642, 30950, 'lair_invisible', '1'
    UNION ALL SELECT 215643, 30950, 'lair_wave_size', '1'
    UNION ALL SELECT 215644, 30950, 'lair_passive_waves', '3'
    UNION ALL SELECT 215645, 30950, 'lair_respawn_delay', '240000'
    UNION ALL SELECT 215646, 30950, 'lair_creatures_respawn_delay', '240000'
    UNION ALL SELECT 215647, 30950, 'creature_xp', '0'
    UNION ALL SELECT 215648, 30950, 'creature_health', '1000'
    UNION ALL SELECT 215649, 30950, 'creature_strength', '1000'
    UNION ALL SELECT 215650, 30950, 'creature_constitution', '1000'
    UNION ALL SELECT 215651, 30951, 'lair_cell', '5996354'
    UNION ALL SELECT 215652, 30951, 'lair_slot_positions', '-15.0,-60.1,-277.8;-12.7,-59.9,-277.1'
    UNION ALL SELECT 215653, 30951, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 215654, 30951, 'lair_fix_position', '1'
    UNION ALL SELECT 215655, 30951, 'lair_invisible', '1'
    UNION ALL SELECT 215656, 30951, 'lair_wave_size', '2'
    UNION ALL SELECT 215657, 30951, 'lair_passive_waves', '3'
    UNION ALL SELECT 215658, 30951, 'lair_respawn_delay', '240000'
    UNION ALL SELECT 215659, 30951, 'lair_creatures_respawn_delay', '240000'
    UNION ALL SELECT 215660, 30951, 'creature_xp', '0'
    UNION ALL SELECT 215661, 30951, 'creature_health', '1000'
    UNION ALL SELECT 215662, 30951, 'creature_strength', '1000'
    UNION ALL SELECT 215663, 30951, 'creature_constitution', '1000'
    UNION ALL SELECT 215664, 30952, 'lair_cell', '5996354'
    UNION ALL SELECT 215665, 30952, 'lair_slot_positions', '-14.0,-60.2,-258.8'
    UNION ALL SELECT 215666, 30952, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 215667, 30952, 'lair_fix_position', '1'
    UNION ALL SELECT 215668, 30952, 'lair_invisible', '1'
    UNION ALL SELECT 215669, 30952, 'lair_wave_size', '1'
    UNION ALL SELECT 215670, 30952, 'lair_passive_waves', '3'
    UNION ALL SELECT 215671, 30952, 'lair_respawn_delay', '240000'
    UNION ALL SELECT 215672, 30952, 'lair_creatures_respawn_delay', '240000'
    UNION ALL SELECT 215673, 30952, 'creature_xp', '0'
    UNION ALL SELECT 215674, 30952, 'creature_health', '1000'
    UNION ALL SELECT 215675, 30952, 'creature_strength', '1000'
    UNION ALL SELECT 215676, 30952, 'creature_constitution', '1000'
    UNION ALL SELECT 215677, 30953, 'lair_cell', '5996354'
    UNION ALL SELECT 215678, 30953, 'lair_slot_positions', '-14.0,-60.0,-238.8'
    UNION ALL SELECT 215679, 30953, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 215680, 30953, 'lair_fix_position', '1'
    UNION ALL SELECT 215681, 30953, 'lair_invisible', '1'
    UNION ALL SELECT 215682, 30953, 'lair_wave_size', '1'
    UNION ALL SELECT 215683, 30953, 'lair_passive_waves', '3'
    UNION ALL SELECT 215684, 30953, 'lair_respawn_delay', '240000'
    UNION ALL SELECT 215685, 30953, 'lair_creatures_respawn_delay', '240000'
    UNION ALL SELECT 215686, 30953, 'creature_xp', '0'
    UNION ALL SELECT 215687, 30953, 'creature_health', '1000'
    UNION ALL SELECT 215688, 30953, 'creature_strength', '1000'
    UNION ALL SELECT 215689, 30953, 'creature_constitution', '1000'
    UNION ALL SELECT 215690, 30954, 'lair_cell', '5996355'
    UNION ALL SELECT 215691, 30954, 'lair_slot_positions', '15.5,-61.1,-296.1;17.8,-61.5,-295.4'
    UNION ALL SELECT 215692, 30954, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 215693, 30954, 'lair_fix_position', '1'
    UNION ALL SELECT 215694, 30954, 'lair_invisible', '1'
    UNION ALL SELECT 215695, 30954, 'lair_wave_size', '2'
    UNION ALL SELECT 215696, 30954, 'lair_passive_waves', '3'
    UNION ALL SELECT 215697, 30954, 'lair_respawn_delay', '240000'
    UNION ALL SELECT 215698, 30954, 'lair_creatures_respawn_delay', '240000'
    UNION ALL SELECT 215699, 30954, 'creature_xp', '0'
    UNION ALL SELECT 215700, 30954, 'creature_health', '1000'
    UNION ALL SELECT 215701, 30954, 'creature_strength', '1000'
    UNION ALL SELECT 215702, 30954, 'creature_constitution', '1000'
    UNION ALL SELECT 215703, 30955, 'lair_cell', '5996356'
    UNION ALL SELECT 215704, 30955, 'lair_slot_positions', '-42.5,-59.8,-296.6'
    UNION ALL SELECT 215705, 30955, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 215706, 30955, 'lair_fix_position', '1'
    UNION ALL SELECT 215707, 30955, 'lair_invisible', '1'
    UNION ALL SELECT 215708, 30955, 'lair_wave_size', '1'
    UNION ALL SELECT 215709, 30955, 'lair_passive_waves', '3'
    UNION ALL SELECT 215710, 30955, 'lair_respawn_delay', '240000'
    UNION ALL SELECT 215711, 30955, 'lair_creatures_respawn_delay', '240000'
    UNION ALL SELECT 215712, 30955, 'creature_xp', '0'
    UNION ALL SELECT 215713, 30955, 'creature_health', '1000'
    UNION ALL SELECT 215714, 30955, 'creature_strength', '1000'
    UNION ALL SELECT 215715, 30955, 'creature_constitution', '1000'
    UNION ALL SELECT 215716, 30956, 'lair_cell', '5996357'
    UNION ALL SELECT 215717, 30956, 'lair_slot_positions', '-156.5,-60.1,-316.2;-154.2,-60.0,-315.5;-156.0,-60.1,-313.8'
    UNION ALL SELECT 215718, 30956, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 215719, 30956, 'lair_fix_position', '1'
    UNION ALL SELECT 215720, 30956, 'lair_invisible', '1'
    UNION ALL SELECT 215721, 30956, 'lair_wave_size', '3'
    UNION ALL SELECT 215722, 30956, 'lair_passive_waves', '3'
    UNION ALL SELECT 215723, 30956, 'lair_respawn_delay', '240000'
    UNION ALL SELECT 215724, 30956, 'lair_creatures_respawn_delay', '240000'
    UNION ALL SELECT 215725, 30956, 'creature_xp', '0'
    UNION ALL SELECT 215726, 30956, 'creature_health', '1000'
    UNION ALL SELECT 215727, 30956, 'creature_strength', '1000'
    UNION ALL SELECT 215728, 30956, 'creature_constitution', '1000'
    UNION ALL SELECT 215729, 30957, 'lair_cell', '5996357'
    UNION ALL SELECT 215730, 30957, 'lair_slot_positions', '-136.5,-60.1,-319.2'
    UNION ALL SELECT 215731, 30957, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 215732, 30957, 'lair_fix_position', '1'
    UNION ALL SELECT 215733, 30957, 'lair_invisible', '1'
    UNION ALL SELECT 215734, 30957, 'lair_wave_size', '1'
    UNION ALL SELECT 215735, 30957, 'lair_passive_waves', '3'
    UNION ALL SELECT 215736, 30957, 'lair_respawn_delay', '240000'
    UNION ALL SELECT 215737, 30957, 'lair_creatures_respawn_delay', '240000'
    UNION ALL SELECT 215738, 30957, 'creature_xp', '0'
    UNION ALL SELECT 215739, 30957, 'creature_health', '1000'
    UNION ALL SELECT 215740, 30957, 'creature_strength', '1000'
    UNION ALL SELECT 215741, 30957, 'creature_constitution', '1000'
    UNION ALL SELECT 215742, 30958, 'lair_cell', '5996357'
    UNION ALL SELECT 215743, 30958, 'lair_slot_positions', '-128.5,-59.7,-379.2'
    UNION ALL SELECT 215744, 30958, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 215745, 30958, 'lair_fix_position', '1'
    UNION ALL SELECT 215746, 30958, 'lair_invisible', '1'
    UNION ALL SELECT 215747, 30958, 'lair_wave_size', '1'
    UNION ALL SELECT 215748, 30958, 'lair_passive_waves', '3'
    UNION ALL SELECT 215749, 30958, 'lair_respawn_delay', '240000'
    UNION ALL SELECT 215750, 30958, 'lair_creatures_respawn_delay', '240000'
    UNION ALL SELECT 215751, 30958, 'creature_xp', '0'
    UNION ALL SELECT 215752, 30958, 'creature_health', '1000'
    UNION ALL SELECT 215753, 30958, 'creature_strength', '1000'
    UNION ALL SELECT 215754, 30958, 'creature_constitution', '1000'
    UNION ALL SELECT 215755, 30959, 'lair_cell', '5996357'
    UNION ALL SELECT 215756, 30959, 'lair_slot_positions', '-127.5,-60.2,-361.2'
    UNION ALL SELECT 215757, 30959, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 215758, 30959, 'lair_fix_position', '1'
    UNION ALL SELECT 215759, 30959, 'lair_invisible', '1'
    UNION ALL SELECT 215760, 30959, 'lair_wave_size', '1'
    UNION ALL SELECT 215761, 30959, 'lair_passive_waves', '3'
    UNION ALL SELECT 215762, 30959, 'lair_respawn_delay', '240000'
    UNION ALL SELECT 215763, 30959, 'lair_creatures_respawn_delay', '240000'
    UNION ALL SELECT 215764, 30959, 'creature_xp', '0'
    UNION ALL SELECT 215765, 30959, 'creature_health', '1000'
    UNION ALL SELECT 215766, 30959, 'creature_strength', '1000'
    UNION ALL SELECT 215767, 30959, 'creature_constitution', '1000'
    UNION ALL SELECT 215768, 30960, 'lair_cell', '5996357'
    UNION ALL SELECT 215769, 30960, 'lair_slot_positions', '-127.5,-60.2,-342.2'
    UNION ALL SELECT 215770, 30960, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 215771, 30960, 'lair_fix_position', '1'
    UNION ALL SELECT 215772, 30960, 'lair_invisible', '1'
    UNION ALL SELECT 215773, 30960, 'lair_wave_size', '1'
    UNION ALL SELECT 215774, 30960, 'lair_passive_waves', '3'
    UNION ALL SELECT 215775, 30960, 'lair_respawn_delay', '240000'
    UNION ALL SELECT 215776, 30960, 'lair_creatures_respawn_delay', '240000'
    UNION ALL SELECT 215777, 30960, 'creature_xp', '0'
    UNION ALL SELECT 215778, 30960, 'creature_health', '1000'
    UNION ALL SELECT 215779, 30960, 'creature_strength', '1000'
    UNION ALL SELECT 215780, 30960, 'creature_constitution', '1000'
    UNION ALL SELECT 215781, 30961, 'lair_cell', '5996357'
    UNION ALL SELECT 215782, 30961, 'lair_slot_positions', '-127.5,-59.9,-303.2;-125.2,-59.9,-302.5'
    UNION ALL SELECT 215783, 30961, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 215784, 30961, 'lair_fix_position', '1'
    UNION ALL SELECT 215785, 30961, 'lair_invisible', '1'
    UNION ALL SELECT 215786, 30961, 'lair_wave_size', '2'
    UNION ALL SELECT 215787, 30961, 'lair_passive_waves', '3'
    UNION ALL SELECT 215788, 30961, 'lair_respawn_delay', '240000'
    UNION ALL SELECT 215789, 30961, 'lair_creatures_respawn_delay', '240000'
    UNION ALL SELECT 215790, 30961, 'creature_xp', '0'
    UNION ALL SELECT 215791, 30961, 'creature_health', '1000'
    UNION ALL SELECT 215792, 30961, 'creature_strength', '1000'
    UNION ALL SELECT 215793, 30961, 'creature_constitution', '1000'
    UNION ALL SELECT 215794, 30962, 'lair_cell', '5996357'
    UNION ALL SELECT 215795, 30962, 'lair_slot_positions', '-118.5,-60.2,-320.2;-116.2,-60.1,-319.5'
    UNION ALL SELECT 215796, 30962, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 215797, 30962, 'lair_fix_position', '1'
    UNION ALL SELECT 215798, 30962, 'lair_invisible', '1'
    UNION ALL SELECT 215799, 30962, 'lair_wave_size', '2'
    UNION ALL SELECT 215800, 30962, 'lair_passive_waves', '3'
    UNION ALL SELECT 215801, 30962, 'lair_respawn_delay', '240000'
    UNION ALL SELECT 215802, 30962, 'lair_creatures_respawn_delay', '240000'
    UNION ALL SELECT 215803, 30962, 'creature_xp', '0'
    UNION ALL SELECT 215804, 30962, 'creature_health', '1000'
    UNION ALL SELECT 215805, 30962, 'creature_strength', '1000'
    UNION ALL SELECT 215806, 30962, 'creature_constitution', '1000'
    UNION ALL SELECT 215807, 30963, 'lair_cell', '5996358'
    UNION ALL SELECT 215808, 30963, 'lair_slot_positions', '-83.5,-59.8,-216.9'
    UNION ALL SELECT 215809, 30963, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 215810, 30963, 'lair_fix_position', '1'
    UNION ALL SELECT 215811, 30963, 'lair_invisible', '1'
    UNION ALL SELECT 215812, 30963, 'lair_wave_size', '1'
    UNION ALL SELECT 215813, 30963, 'lair_passive_waves', '3'
    UNION ALL SELECT 215814, 30963, 'lair_respawn_delay', '240000'
    UNION ALL SELECT 215815, 30963, 'lair_creatures_respawn_delay', '240000'
    UNION ALL SELECT 215816, 30963, 'creature_xp', '0'
    UNION ALL SELECT 215817, 30963, 'creature_health', '1000'
    UNION ALL SELECT 215818, 30963, 'creature_strength', '1000'
    UNION ALL SELECT 215819, 30963, 'creature_constitution', '1000'
    UNION ALL SELECT 215820, 30964, 'lair_cell', '5996359'
    UNION ALL SELECT 215821, 30964, 'lair_slot_positions', '-94.5,-59.8,-217.5;-92.2,-59.8,-216.8'
    UNION ALL SELECT 215822, 30964, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 215823, 30964, 'lair_fix_position', '1'
    UNION ALL SELECT 215824, 30964, 'lair_invisible', '1'
    UNION ALL SELECT 215825, 30964, 'lair_wave_size', '2'
    UNION ALL SELECT 215826, 30964, 'lair_passive_waves', '3'
    UNION ALL SELECT 215827, 30964, 'lair_respawn_delay', '240000'
    UNION ALL SELECT 215828, 30964, 'lair_creatures_respawn_delay', '240000'
    UNION ALL SELECT 215829, 30964, 'creature_xp', '0'
    UNION ALL SELECT 215830, 30964, 'creature_health', '1000'
    UNION ALL SELECT 215831, 30964, 'creature_strength', '1000'
    UNION ALL SELECT 215832, 30964, 'creature_constitution', '1000'
    UNION ALL SELECT 215833, 30965, 'lair_cell', '5996360'
    UNION ALL SELECT 215834, 30965, 'lair_slot_positions', '-123.6,-59.8,-214.9'
    UNION ALL SELECT 215835, 30965, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 215836, 30965, 'lair_fix_position', '1'
    UNION ALL SELECT 215837, 30965, 'lair_invisible', '1'
    UNION ALL SELECT 215838, 30965, 'lair_wave_size', '1'
    UNION ALL SELECT 215839, 30965, 'lair_passive_waves', '3'
    UNION ALL SELECT 215840, 30965, 'lair_respawn_delay', '240000'
    UNION ALL SELECT 215841, 30965, 'lair_creatures_respawn_delay', '240000'
    UNION ALL SELECT 215842, 30965, 'creature_xp', '0'
    UNION ALL SELECT 215843, 30965, 'creature_health', '1000'
    UNION ALL SELECT 215844, 30965, 'creature_strength', '1000'
    UNION ALL SELECT 215845, 30965, 'creature_constitution', '1000'
    UNION ALL SELECT 215846, 30966, 'lair_cell', '5996361'
    UNION ALL SELECT 215847, 30966, 'lair_slot_positions', '-128.5,-60.0,-145.5;-126.2,-60.2,-144.8'
    UNION ALL SELECT 215848, 30966, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 215849, 30966, 'lair_fix_position', '1'
    UNION ALL SELECT 215850, 30966, 'lair_invisible', '1'
    UNION ALL SELECT 215851, 30966, 'lair_wave_size', '2'
    UNION ALL SELECT 215852, 30966, 'lair_passive_waves', '3'
    UNION ALL SELECT 215853, 30966, 'lair_respawn_delay', '240000'
    UNION ALL SELECT 215854, 30966, 'lair_creatures_respawn_delay', '240000'
    UNION ALL SELECT 215855, 30966, 'creature_xp', '0'
    UNION ALL SELECT 215856, 30966, 'creature_health', '1000'
    UNION ALL SELECT 215857, 30966, 'creature_strength', '1000'
    UNION ALL SELECT 215858, 30966, 'creature_constitution', '1000'
    UNION ALL SELECT 215859, 30967, 'lair_cell', '5996361'
    UNION ALL SELECT 215860, 30967, 'lair_slot_positions', '-126.5,-60.0,-164.5;-124.2,-59.9,-163.8'
    UNION ALL SELECT 215861, 30967, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 215862, 30967, 'lair_fix_position', '1'
    UNION ALL SELECT 215863, 30967, 'lair_invisible', '1'
    UNION ALL SELECT 215864, 30967, 'lair_wave_size', '2'
    UNION ALL SELECT 215865, 30967, 'lair_passive_waves', '3'
    UNION ALL SELECT 215866, 30967, 'lair_respawn_delay', '240000'
    UNION ALL SELECT 215867, 30967, 'lair_creatures_respawn_delay', '240000'
    UNION ALL SELECT 215868, 30967, 'creature_xp', '0'
    UNION ALL SELECT 215869, 30967, 'creature_health', '1000'
    UNION ALL SELECT 215870, 30967, 'creature_strength', '1000'
    UNION ALL SELECT 215871, 30967, 'creature_constitution', '1000'
    UNION ALL SELECT 215872, 30968, 'lair_cell', '5996362'
    UNION ALL SELECT 215873, 30968, 'lair_slot_positions', '-95.5,-60.1,-145.5;-93.2,-59.9,-144.8'
    UNION ALL SELECT 215874, 30968, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 215875, 30968, 'lair_fix_position', '1'
    UNION ALL SELECT 215876, 30968, 'lair_invisible', '1'
    UNION ALL SELECT 215877, 30968, 'lair_wave_size', '2'
    UNION ALL SELECT 215878, 30968, 'lair_passive_waves', '3'
    UNION ALL SELECT 215879, 30968, 'lair_respawn_delay', '240000'
    UNION ALL SELECT 215880, 30968, 'lair_creatures_respawn_delay', '240000'
    UNION ALL SELECT 215881, 30968, 'creature_xp', '0'
    UNION ALL SELECT 215882, 30968, 'creature_health', '1000'
    UNION ALL SELECT 215883, 30968, 'creature_strength', '1000'
    UNION ALL SELECT 215884, 30968, 'creature_constitution', '1000'
    UNION ALL SELECT 215885, 30969, 'lair_cell', '5996363'
    UNION ALL SELECT 215886, 30969, 'lair_slot_positions', '-147.6,-59.8,-146.5'
    UNION ALL SELECT 215887, 30969, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 215888, 30969, 'lair_fix_position', '1'
    UNION ALL SELECT 215889, 30969, 'lair_invisible', '1'
    UNION ALL SELECT 215890, 30969, 'lair_wave_size', '1'
    UNION ALL SELECT 215891, 30969, 'lair_passive_waves', '3'
    UNION ALL SELECT 215892, 30969, 'lair_respawn_delay', '240000'
    UNION ALL SELECT 215893, 30969, 'lair_creatures_respawn_delay', '240000'
    UNION ALL SELECT 215894, 30969, 'creature_xp', '0'
    UNION ALL SELECT 215895, 30969, 'creature_health', '1000'
    UNION ALL SELECT 215896, 30969, 'creature_strength', '1000'
    UNION ALL SELECT 215897, 30969, 'creature_constitution', '1000'
    UNION ALL SELECT 215898, 30970, 'lair_cell', '5996364'
    UNION ALL SELECT 215899, 30970, 'lair_slot_positions', '-150.4,-60.0,-181.3;-148.1,-60.0,-180.6'
    UNION ALL SELECT 215900, 30970, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 215901, 30970, 'lair_fix_position', '1'
    UNION ALL SELECT 215902, 30970, 'lair_invisible', '1'
    UNION ALL SELECT 215903, 30970, 'lair_wave_size', '2'
    UNION ALL SELECT 215904, 30970, 'lair_passive_waves', '3'
    UNION ALL SELECT 215905, 30970, 'lair_respawn_delay', '240000'
    UNION ALL SELECT 215906, 30970, 'lair_creatures_respawn_delay', '240000'
    UNION ALL SELECT 215907, 30970, 'creature_xp', '0'
    UNION ALL SELECT 215908, 30970, 'creature_health', '1000'
    UNION ALL SELECT 215909, 30970, 'creature_strength', '1000'
    UNION ALL SELECT 215910, 30970, 'creature_constitution', '1000'
    UNION ALL SELECT 215911, 30971, 'lair_cell', '5996365'
    UNION ALL SELECT 215912, 30971, 'lair_slot_positions', '-151.5,-60.0,-106.5'
    UNION ALL SELECT 215913, 30971, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 215914, 30971, 'lair_fix_position', '1'
    UNION ALL SELECT 215915, 30971, 'lair_invisible', '1'
    UNION ALL SELECT 215916, 30971, 'lair_wave_size', '1'
    UNION ALL SELECT 215917, 30971, 'lair_passive_waves', '3'
    UNION ALL SELECT 215918, 30971, 'lair_respawn_delay', '240000'
    UNION ALL SELECT 215919, 30971, 'lair_creatures_respawn_delay', '240000'
    UNION ALL SELECT 215920, 30971, 'creature_xp', '0'
    UNION ALL SELECT 215921, 30971, 'creature_health', '1000'
    UNION ALL SELECT 215922, 30971, 'creature_strength', '1000'
    UNION ALL SELECT 215923, 30971, 'creature_constitution', '1000'
    UNION ALL SELECT 215924, 30972, 'lair_cell', '5996366'
    UNION ALL SELECT 215925, 30972, 'lair_slot_positions', '-178.5,-59.8,-121.5'
    UNION ALL SELECT 215926, 30972, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 215927, 30972, 'lair_fix_position', '1'
    UNION ALL SELECT 215928, 30972, 'lair_invisible', '1'
    UNION ALL SELECT 215929, 30972, 'lair_wave_size', '1'
    UNION ALL SELECT 215930, 30972, 'lair_passive_waves', '3'
    UNION ALL SELECT 215931, 30972, 'lair_respawn_delay', '240000'
    UNION ALL SELECT 215932, 30972, 'lair_creatures_respawn_delay', '240000'
    UNION ALL SELECT 215933, 30972, 'creature_xp', '0'
    UNION ALL SELECT 215934, 30972, 'creature_health', '1000'
    UNION ALL SELECT 215935, 30972, 'creature_strength', '1000'
    UNION ALL SELECT 215936, 30972, 'creature_constitution', '1000'
    UNION ALL SELECT 215937, 30973, 'lair_cell', '5996367'
    UNION ALL SELECT 215938, 30973, 'lair_slot_positions', '-222.5,-60.0,-124.5'
    UNION ALL SELECT 215939, 30973, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 215940, 30973, 'lair_fix_position', '1'
    UNION ALL SELECT 215941, 30973, 'lair_invisible', '1'
    UNION ALL SELECT 215942, 30973, 'lair_wave_size', '1'
    UNION ALL SELECT 215943, 30973, 'lair_passive_waves', '3'
    UNION ALL SELECT 215944, 30973, 'lair_respawn_delay', '240000'
    UNION ALL SELECT 215945, 30973, 'lair_creatures_respawn_delay', '240000'
    UNION ALL SELECT 215946, 30973, 'creature_xp', '0'
    UNION ALL SELECT 215947, 30973, 'creature_health', '1000'
    UNION ALL SELECT 215948, 30973, 'creature_strength', '1000'
    UNION ALL SELECT 215949, 30973, 'creature_constitution', '1000'
    UNION ALL SELECT 215950, 30974, 'lair_cell', '5996369'
    UNION ALL SELECT 215951, 30974, 'lair_slot_positions', '-177.4,-60.0,-139.3'
    UNION ALL SELECT 215952, 30974, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 215953, 30974, 'lair_fix_position', '1'
    UNION ALL SELECT 215954, 30974, 'lair_invisible', '1'
    UNION ALL SELECT 215955, 30974, 'lair_wave_size', '1'
    UNION ALL SELECT 215956, 30974, 'lair_passive_waves', '3'
    UNION ALL SELECT 215957, 30974, 'lair_respawn_delay', '240000'
    UNION ALL SELECT 215958, 30974, 'lair_creatures_respawn_delay', '240000'
    UNION ALL SELECT 215959, 30974, 'creature_xp', '0'
    UNION ALL SELECT 215960, 30974, 'creature_health', '1000'
    UNION ALL SELECT 215961, 30974, 'creature_strength', '1000'
    UNION ALL SELECT 215962, 30974, 'creature_constitution', '1000'
    UNION ALL SELECT 215963, 30975, 'lair_cell', '5996372'
    UNION ALL SELECT 215964, 30975, 'lair_slot_positions', '-211.0,-60.1,-195.9;-208.7,-59.9,-195.2'
    UNION ALL SELECT 215965, 30975, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 215966, 30975, 'lair_fix_position', '1'
    UNION ALL SELECT 215967, 30975, 'lair_invisible', '1'
    UNION ALL SELECT 215968, 30975, 'lair_wave_size', '2'
    UNION ALL SELECT 215969, 30975, 'lair_passive_waves', '3'
    UNION ALL SELECT 215970, 30975, 'lair_respawn_delay', '240000'
    UNION ALL SELECT 215971, 30975, 'lair_creatures_respawn_delay', '240000'
    UNION ALL SELECT 215972, 30975, 'creature_xp', '0'
    UNION ALL SELECT 215973, 30975, 'creature_health', '1000'
    UNION ALL SELECT 215974, 30975, 'creature_strength', '1000'
    UNION ALL SELECT 215975, 30975, 'creature_constitution', '1000'
    UNION ALL SELECT 215976, 30976, 'lair_cell', '5996372'
    UNION ALL SELECT 215977, 30976, 'lair_slot_positions', '-210.0,-60.2,-176.9'
    UNION ALL SELECT 215978, 30976, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 215979, 30976, 'lair_fix_position', '1'
    UNION ALL SELECT 215980, 30976, 'lair_invisible', '1'
    UNION ALL SELECT 215981, 30976, 'lair_wave_size', '1'
    UNION ALL SELECT 215982, 30976, 'lair_passive_waves', '3'
    UNION ALL SELECT 215983, 30976, 'lair_respawn_delay', '240000'
    UNION ALL SELECT 215984, 30976, 'lair_creatures_respawn_delay', '240000'
    UNION ALL SELECT 215985, 30976, 'creature_xp', '0'
    UNION ALL SELECT 215986, 30976, 'creature_health', '1000'
    UNION ALL SELECT 215987, 30976, 'creature_strength', '1000'
    UNION ALL SELECT 215988, 30976, 'creature_constitution', '1000'
    UNION ALL SELECT 215989, 30977, 'lair_cell', '5996372'
    UNION ALL SELECT 215990, 30977, 'lair_slot_positions', '-210.0,-60.0,-155.9'
    UNION ALL SELECT 215991, 30977, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 215992, 30977, 'lair_fix_position', '1'
    UNION ALL SELECT 215993, 30977, 'lair_invisible', '1'
    UNION ALL SELECT 215994, 30977, 'lair_wave_size', '1'
    UNION ALL SELECT 215995, 30977, 'lair_passive_waves', '3'
    UNION ALL SELECT 215996, 30977, 'lair_respawn_delay', '240000'
    UNION ALL SELECT 215997, 30977, 'lair_creatures_respawn_delay', '240000'
    UNION ALL SELECT 215998, 30977, 'creature_xp', '0'
    UNION ALL SELECT 215999, 30977, 'creature_health', '1000'
    UNION ALL SELECT 216000, 30977, 'creature_strength', '1000'
    UNION ALL SELECT 216001, 30977, 'creature_constitution', '1000'
    UNION ALL SELECT 216002, 30978, 'lair_cell', '5996373'
    UNION ALL SELECT 216003, 30978, 'lair_slot_positions', '-224.5,-60.0,-220.5'
    UNION ALL SELECT 216004, 30978, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 216005, 30978, 'lair_fix_position', '1'
    UNION ALL SELECT 216006, 30978, 'lair_invisible', '1'
    UNION ALL SELECT 216007, 30978, 'lair_wave_size', '1'
    UNION ALL SELECT 216008, 30978, 'lair_passive_waves', '3'
    UNION ALL SELECT 216009, 30978, 'lair_respawn_delay', '240000'
    UNION ALL SELECT 216010, 30978, 'lair_creatures_respawn_delay', '240000'
    UNION ALL SELECT 216011, 30978, 'creature_xp', '0'
    UNION ALL SELECT 216012, 30978, 'creature_health', '1000'
    UNION ALL SELECT 216013, 30978, 'creature_strength', '1000'
    UNION ALL SELECT 216014, 30978, 'creature_constitution', '1000'
    UNION ALL SELECT 216015, 30979, 'lair_cell', '5996375'
    UNION ALL SELECT 216016, 30979, 'lair_slot_positions', '-174.5,-59.8,-217.5'
    UNION ALL SELECT 216017, 30979, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 216018, 30979, 'lair_fix_position', '1'
    UNION ALL SELECT 216019, 30979, 'lair_invisible', '1'
    UNION ALL SELECT 216020, 30979, 'lair_wave_size', '1'
    UNION ALL SELECT 216021, 30979, 'lair_passive_waves', '3'
    UNION ALL SELECT 216022, 30979, 'lair_respawn_delay', '240000'
    UNION ALL SELECT 216023, 30979, 'lair_creatures_respawn_delay', '240000'
    UNION ALL SELECT 216024, 30979, 'creature_xp', '0'
    UNION ALL SELECT 216025, 30979, 'creature_health', '1000'
    UNION ALL SELECT 216026, 30979, 'creature_strength', '1000'
    UNION ALL SELECT 216027, 30979, 'creature_constitution', '1000'
    UNION ALL SELECT 216028, 30980, 'lair_cell', '5996376'
    UNION ALL SELECT 216029, 30980, 'lair_slot_positions', '-184.6,-60.4,-248.5;-182.3,-60.4,-247.8'
    UNION ALL SELECT 216030, 30980, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 216031, 30980, 'lair_fix_position', '1'
    UNION ALL SELECT 216032, 30980, 'lair_invisible', '1'
    UNION ALL SELECT 216033, 30980, 'lair_wave_size', '2'
    UNION ALL SELECT 216034, 30980, 'lair_passive_waves', '3'
    UNION ALL SELECT 216035, 30980, 'lair_respawn_delay', '240000'
    UNION ALL SELECT 216036, 30980, 'lair_creatures_respawn_delay', '240000'
    UNION ALL SELECT 216037, 30980, 'creature_xp', '0'
    UNION ALL SELECT 216038, 30980, 'creature_health', '1000'
    UNION ALL SELECT 216039, 30980, 'creature_strength', '1000'
    UNION ALL SELECT 216040, 30980, 'creature_constitution', '1000'
    UNION ALL SELECT 216041, 30981, 'lair_cell', '5996376'
    UNION ALL SELECT 216042, 30981, 'lair_slot_positions', '-180.6,-60.2,-266.5'
    UNION ALL SELECT 216043, 30981, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 216044, 30981, 'lair_fix_position', '1'
    UNION ALL SELECT 216045, 30981, 'lair_invisible', '1'
    UNION ALL SELECT 216046, 30981, 'lair_wave_size', '1'
    UNION ALL SELECT 216047, 30981, 'lair_passive_waves', '3'
    UNION ALL SELECT 216048, 30981, 'lair_respawn_delay', '240000'
    UNION ALL SELECT 216049, 30981, 'lair_creatures_respawn_delay', '240000'
    UNION ALL SELECT 216050, 30981, 'creature_xp', '0'
    UNION ALL SELECT 216051, 30981, 'creature_health', '1000'
    UNION ALL SELECT 216052, 30981, 'creature_strength', '1000'
    UNION ALL SELECT 216053, 30981, 'creature_constitution', '1000'
    UNION ALL SELECT 216054, 30982, 'lair_cell', '5996377'
    UNION ALL SELECT 216055, 30982, 'lair_slot_positions', '-173.6,-59.8,-314.6'
    UNION ALL SELECT 216056, 30982, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 216057, 30982, 'lair_fix_position', '1'
    UNION ALL SELECT 216058, 30982, 'lair_invisible', '1'
    UNION ALL SELECT 216059, 30982, 'lair_wave_size', '1'
    UNION ALL SELECT 216060, 30982, 'lair_passive_waves', '3'
    UNION ALL SELECT 216061, 30982, 'lair_respawn_delay', '240000'
    UNION ALL SELECT 216062, 30982, 'lair_creatures_respawn_delay', '240000'
    UNION ALL SELECT 216063, 30982, 'creature_xp', '0'
    UNION ALL SELECT 216064, 30982, 'creature_health', '1000'
    UNION ALL SELECT 216065, 30982, 'creature_strength', '1000'
    UNION ALL SELECT 216066, 30982, 'creature_constitution', '1000'
    UNION ALL SELECT 216067, 30983, 'lair_cell', '5996377'
    UNION ALL SELECT 216068, 30983, 'lair_slot_positions', '-173.6,-59.8,-296.6'
    UNION ALL SELECT 216069, 30983, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 216070, 30983, 'lair_fix_position', '1'
    UNION ALL SELECT 216071, 30983, 'lair_invisible', '1'
    UNION ALL SELECT 216072, 30983, 'lair_wave_size', '1'
    UNION ALL SELECT 216073, 30983, 'lair_passive_waves', '3'
    UNION ALL SELECT 216074, 30983, 'lair_respawn_delay', '240000'
    UNION ALL SELECT 216075, 30983, 'lair_creatures_respawn_delay', '240000'
    UNION ALL SELECT 216076, 30983, 'creature_xp', '0'
    UNION ALL SELECT 216077, 30983, 'creature_health', '1000'
    UNION ALL SELECT 216078, 30983, 'creature_strength', '1000'
    UNION ALL SELECT 216079, 30983, 'creature_constitution', '1000'
    UNION ALL SELECT 216080, 30984, 'lair_cell', '5996331'
    UNION ALL SELECT 216081, 30984, 'lair_slot_positions', '-14.0,-32.0,-97.0;-12.0,-32.0,-92.0'
    UNION ALL SELECT 216082, 30984, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 216083, 30984, 'lair_fix_position', '1'
    UNION ALL SELECT 216084, 30984, 'lair_invisible', '1'
    UNION ALL SELECT 216085, 30984, 'lair_wave_size', '2'
    UNION ALL SELECT 216086, 30984, 'lair_passive_waves', '3'
    UNION ALL SELECT 216087, 30984, 'lair_respawn_delay', '240000'
    UNION ALL SELECT 216088, 30984, 'lair_creatures_respawn_delay', '240000'
    UNION ALL SELECT 216089, 30984, 'creature_xp', '0'
    UNION ALL SELECT 216090, 30984, 'creature_health', '1000'
    UNION ALL SELECT 216091, 30984, 'creature_strength', '1000'
    UNION ALL SELECT 216092, 30984, 'creature_constitution', '1000'
    UNION ALL SELECT 216093, 30985, 'lair_cell', '5996331'
    UNION ALL SELECT 216094, 30985, 'lair_slot_positions', '-28.0,-32.0,-80.0'
    UNION ALL SELECT 216095, 30985, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 216096, 30985, 'lair_fix_position', '1'
    UNION ALL SELECT 216097, 30985, 'lair_invisible', '1'
    UNION ALL SELECT 216098, 30985, 'lair_wave_size', '1'
    UNION ALL SELECT 216099, 30985, 'lair_passive_waves', '3'
    UNION ALL SELECT 216100, 30985, 'lair_respawn_delay', '240000'
    UNION ALL SELECT 216101, 30985, 'lair_creatures_respawn_delay', '240000'
    UNION ALL SELECT 216102, 30985, 'creature_xp', '0'
    UNION ALL SELECT 216103, 30985, 'creature_health', '1000'
    UNION ALL SELECT 216104, 30985, 'creature_strength', '1000'
    UNION ALL SELECT 216105, 30985, 'creature_constitution', '1000'
    UNION ALL SELECT 216106, 30986, 'lair_cell', '5996338'
    UNION ALL SELECT 216107, 30986, 'lair_slot_positions', '35.0,-32.0,-105.0;45.0,-32.0,-105.0'
    UNION ALL SELECT 216108, 30986, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 216109, 30986, 'lair_fix_position', '1'
    UNION ALL SELECT 216110, 30986, 'lair_invisible', '1'
    UNION ALL SELECT 216111, 30986, 'lair_wave_size', '2'
    UNION ALL SELECT 216112, 30986, 'lair_passive_waves', '3'
    UNION ALL SELECT 216113, 30986, 'lair_respawn_delay', '240000'
    UNION ALL SELECT 216114, 30986, 'lair_creatures_respawn_delay', '240000'
    UNION ALL SELECT 216115, 30986, 'creature_xp', '0'
    UNION ALL SELECT 216116, 30986, 'creature_health', '1000'
    UNION ALL SELECT 216117, 30986, 'creature_strength', '1000'
    UNION ALL SELECT 216118, 30986, 'creature_constitution', '1000'
    UNION ALL SELECT 216119, 30987, 'lair_cell', '5996338'
    UNION ALL SELECT 216120, 30987, 'lair_slot_positions', '50.4,-32.0,-115.3'
    UNION ALL SELECT 216121, 30987, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 216122, 30987, 'lair_fix_position', '1'
    UNION ALL SELECT 216123, 30987, 'lair_invisible', '1'
    UNION ALL SELECT 216124, 30987, 'lair_wave_size', '1'
    UNION ALL SELECT 216125, 30987, 'lair_passive_waves', '3'
    UNION ALL SELECT 216126, 30987, 'lair_respawn_delay', '240000'
    UNION ALL SELECT 216127, 30987, 'lair_creatures_respawn_delay', '240000'
    UNION ALL SELECT 216128, 30987, 'creature_xp', '0'
    UNION ALL SELECT 216129, 30987, 'creature_health', '1000'
    UNION ALL SELECT 216130, 30987, 'creature_strength', '1000'
    UNION ALL SELECT 216131, 30987, 'creature_constitution', '1000'
    UNION ALL SELECT 216132, 30988, 'lair_cell', '5996338'
    UNION ALL SELECT 216133, 30988, 'lair_slot_positions', '35.0,-52.0,-135.0;37.5,-52.0,-134.0'
    UNION ALL SELECT 216134, 30988, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 216135, 30988, 'lair_fix_position', '1'
    UNION ALL SELECT 216136, 30988, 'lair_invisible', '1'
    UNION ALL SELECT 216137, 30988, 'lair_wave_size', '2'
    UNION ALL SELECT 216138, 30988, 'lair_passive_waves', '3'
    UNION ALL SELECT 216139, 30988, 'lair_respawn_delay', '240000'
    UNION ALL SELECT 216140, 30988, 'lair_creatures_respawn_delay', '240000'
    UNION ALL SELECT 216141, 30988, 'creature_xp', '0'
    UNION ALL SELECT 216142, 30988, 'creature_health', '1000'
    UNION ALL SELECT 216143, 30988, 'creature_strength', '1000'
    UNION ALL SELECT 216144, 30988, 'creature_constitution', '1000'
    UNION ALL SELECT 216145, 30989, 'lair_cell', '5996338'
    UNION ALL SELECT 216146, 30989, 'lair_slot_positions', '50.0,-52.0,-130.0'
    UNION ALL SELECT 216147, 30989, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 216148, 30989, 'lair_fix_position', '1'
    UNION ALL SELECT 216149, 30989, 'lair_invisible', '1'
    UNION ALL SELECT 216150, 30989, 'lair_wave_size', '1'
    UNION ALL SELECT 216151, 30989, 'lair_passive_waves', '3'
    UNION ALL SELECT 216152, 30989, 'lair_respawn_delay', '240000'
    UNION ALL SELECT 216153, 30989, 'lair_creatures_respawn_delay', '240000'
    UNION ALL SELECT 216154, 30989, 'creature_xp', '0'
    UNION ALL SELECT 216155, 30989, 'creature_health', '1000'
    UNION ALL SELECT 216156, 30989, 'creature_strength', '1000'
    UNION ALL SELECT 216157, 30989, 'creature_constitution', '1000'
    UNION ALL SELECT 216158, 30990, 'lair_cell', '5996338'
    UNION ALL SELECT 216159, 30990, 'lair_slot_positions', '55.0,-52.0,-112.0'
    UNION ALL SELECT 216160, 30990, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 216161, 30990, 'lair_fix_position', '1'
    UNION ALL SELECT 216162, 30990, 'lair_invisible', '1'
    UNION ALL SELECT 216163, 30990, 'lair_wave_size', '1'
    UNION ALL SELECT 216164, 30990, 'lair_passive_waves', '3'
    UNION ALL SELECT 216165, 30990, 'lair_respawn_delay', '240000'
    UNION ALL SELECT 216166, 30990, 'lair_creatures_respawn_delay', '240000'
    UNION ALL SELECT 216167, 30990, 'creature_xp', '0'
    UNION ALL SELECT 216168, 30990, 'creature_health', '1000'
    UNION ALL SELECT 216169, 30990, 'creature_strength', '1000'
    UNION ALL SELECT 216170, 30990, 'creature_constitution', '1000'
    UNION ALL SELECT 216171, 30991, 'lair_cell', '5996348'
    UNION ALL SELECT 216172, 30991, 'lair_slot_positions', '85.0,-64.0,-125.0;100.0,-64.0,-120.0'
    UNION ALL SELECT 216173, 30991, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 216174, 30991, 'lair_fix_position', '1'
    UNION ALL SELECT 216175, 30991, 'lair_invisible', '1'
    UNION ALL SELECT 216176, 30991, 'lair_wave_size', '2'
    UNION ALL SELECT 216177, 30991, 'lair_passive_waves', '3'
    UNION ALL SELECT 216178, 30991, 'lair_respawn_delay', '240000'
    UNION ALL SELECT 216179, 30991, 'lair_creatures_respawn_delay', '240000'
    UNION ALL SELECT 216180, 30991, 'creature_xp', '0'
    UNION ALL SELECT 216181, 30991, 'creature_health', '1000'
    UNION ALL SELECT 216182, 30991, 'creature_strength', '1000'
    UNION ALL SELECT 216183, 30991, 'creature_constitution', '1000'
    UNION ALL SELECT 216184, 30992, 'lair_cell', '5996348'
    UNION ALL SELECT 216185, 30992, 'lair_slot_positions', '104.0,-64.0,-140.0'
    UNION ALL SELECT 216186, 30992, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 216187, 30992, 'lair_fix_position', '1'
    UNION ALL SELECT 216188, 30992, 'lair_invisible', '1'
    UNION ALL SELECT 216189, 30992, 'lair_wave_size', '1'
    UNION ALL SELECT 216190, 30992, 'lair_passive_waves', '3'
    UNION ALL SELECT 216191, 30992, 'lair_respawn_delay', '240000'
    UNION ALL SELECT 216192, 30992, 'lair_creatures_respawn_delay', '240000'
    UNION ALL SELECT 216193, 30992, 'creature_xp', '0'
    UNION ALL SELECT 216194, 30992, 'creature_health', '1000'
    UNION ALL SELECT 216195, 30992, 'creature_strength', '1000'
    UNION ALL SELECT 216196, 30992, 'creature_constitution', '1000'
    UNION ALL SELECT 216197, 30993, 'lair_cell', '5996348'
    UNION ALL SELECT 216198, 30993, 'lair_slot_positions', '88.0,-64.0,-145.0'
    UNION ALL SELECT 216199, 30993, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 216200, 30993, 'lair_fix_position', '1'
    UNION ALL SELECT 216201, 30993, 'lair_invisible', '1'
    UNION ALL SELECT 216202, 30993, 'lair_wave_size', '1'
    UNION ALL SELECT 216203, 30993, 'lair_passive_waves', '3'
    UNION ALL SELECT 216204, 30993, 'lair_respawn_delay', '240000'
    UNION ALL SELECT 216205, 30993, 'lair_creatures_respawn_delay', '240000'
    UNION ALL SELECT 216206, 30993, 'creature_xp', '0'
    UNION ALL SELECT 216207, 30993, 'creature_health', '1000'
    UNION ALL SELECT 216208, 30993, 'creature_strength', '1000'
    UNION ALL SELECT 216209, 30993, 'creature_constitution', '1000'
  ) v INNER JOIN attributes a ON (a.name = v.name);

SET FOREIGN_KEY_CHECKS = @park_checks;

-- who stands where: reconstructed
-- the old keys of these tables point to tables that nothing fills any more (docs/SPAWNS.md)
SET @park_checks = @@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS = 0;

INSERT IGNORE INTO creature_groups (id, creature_group_id, creature_id) VALUES
  (31101, 31101, 25532),
  (31102, 31101, 25533),
  (31103, 31101, 25534),
  (31104, 31101, 25535),
  (31105, 31102, 25532),
  (31106, 31102, 25533),
  (31107, 31102, 25534),
  (31108, 31102, 25535),
  (31109, 31103, 25532),
  (31110, 31103, 25533),
  (31111, 31103, 25534),
  (31112, 31103, 25535);

INSERT IGNORE INTO lair_templates (id, lair_object_string, stf_name, stf_file, stf_detail_name, stf_detail_file) VALUES
  (31101, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31102, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31103, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31104, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31105, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', '');

INSERT IGNORE INTO lairs (id, creature_spawn_region, family, faction, lair_template, creature_group, count, spawn_x, spawn_y, spawn_z, spawn_dir_Y, spawn_dir_W) VALUES
  (31101, 805, 9, 1, 31101, 31101, 1, 3286.1, 14.3, -1524.0, 1, 0),
  (31102, 805, 9, 1, 31102, 31102, 1, 4369.5, 160.3, -3333.3, 1, 0),
  (31103, 805, 9, 1, 31103, 31101, 1, 2607.8, 16.2, -4278.7, 1, 0),
  (31104, 805, 9, 1, 31104, 31101, 1, 5286.3, 82.4, -382.8, 1, 0),
  (31105, 805, 9, 1, 31105, 31103, 1, -4090.9, 13.1, 4877.8, 1, 0);

INSERT IGNORE INTO lair_attributes (id, lair_id, attribute_id, value, `order`)
  SELECT v.line, v.lair, a.id, v.value, 0 FROM (
    SELECT 218001 AS line, 31101 AS lair, 'lair_creatures_max_spawn_distance' AS name, '5' AS value
    UNION ALL SELECT 218002, 31101, 'lair_fix_position', '1'
    UNION ALL SELECT 218003, 31101, 'lair_invisible', '1'
    UNION ALL SELECT 218004, 31101, 'lair_wave_size', '4'
    UNION ALL SELECT 218005, 31101, 'lair_passive_waves', '3'
    UNION ALL SELECT 218006, 31101, 'lair_respawn_delay', '600000'
    UNION ALL SELECT 218007, 31101, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 218008, 31101, 'creature_xp', '0'
    UNION ALL SELECT 218009, 31101, 'creature_health', '1000'
    UNION ALL SELECT 218010, 31101, 'creature_strength', '1000'
    UNION ALL SELECT 218011, 31101, 'creature_constitution', '1000'
    UNION ALL SELECT 218012, 31102, 'lair_creatures_max_spawn_distance', '5'
    UNION ALL SELECT 218013, 31102, 'lair_fix_position', '1'
    UNION ALL SELECT 218014, 31102, 'lair_invisible', '1'
    UNION ALL SELECT 218015, 31102, 'lair_wave_size', '5'
    UNION ALL SELECT 218016, 31102, 'lair_passive_waves', '3'
    UNION ALL SELECT 218017, 31102, 'lair_respawn_delay', '600000'
    UNION ALL SELECT 218018, 31102, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 218019, 31102, 'creature_xp', '0'
    UNION ALL SELECT 218020, 31102, 'creature_health', '1000'
    UNION ALL SELECT 218021, 31102, 'creature_strength', '1000'
    UNION ALL SELECT 218022, 31102, 'creature_constitution', '1000'
    UNION ALL SELECT 218023, 31103, 'lair_creatures_max_spawn_distance', '5'
    UNION ALL SELECT 218024, 31103, 'lair_fix_position', '1'
    UNION ALL SELECT 218025, 31103, 'lair_invisible', '1'
    UNION ALL SELECT 218026, 31103, 'lair_wave_size', '4'
    UNION ALL SELECT 218027, 31103, 'lair_passive_waves', '3'
    UNION ALL SELECT 218028, 31103, 'lair_respawn_delay', '600000'
    UNION ALL SELECT 218029, 31103, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 218030, 31103, 'creature_xp', '0'
    UNION ALL SELECT 218031, 31103, 'creature_health', '1000'
    UNION ALL SELECT 218032, 31103, 'creature_strength', '1000'
    UNION ALL SELECT 218033, 31103, 'creature_constitution', '1000'
    UNION ALL SELECT 218034, 31104, 'lair_creatures_max_spawn_distance', '5'
    UNION ALL SELECT 218035, 31104, 'lair_fix_position', '1'
    UNION ALL SELECT 218036, 31104, 'lair_invisible', '1'
    UNION ALL SELECT 218037, 31104, 'lair_wave_size', '4'
    UNION ALL SELECT 218038, 31104, 'lair_passive_waves', '3'
    UNION ALL SELECT 218039, 31104, 'lair_respawn_delay', '600000'
    UNION ALL SELECT 218040, 31104, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 218041, 31104, 'creature_xp', '0'
    UNION ALL SELECT 218042, 31104, 'creature_health', '1000'
    UNION ALL SELECT 218043, 31104, 'creature_strength', '1000'
    UNION ALL SELECT 218044, 31104, 'creature_constitution', '1000'
    UNION ALL SELECT 218045, 31105, 'lair_creatures_max_spawn_distance', '5'
    UNION ALL SELECT 218046, 31105, 'lair_fix_position', '1'
    UNION ALL SELECT 218047, 31105, 'lair_invisible', '1'
    UNION ALL SELECT 218048, 31105, 'lair_wave_size', '3'
    UNION ALL SELECT 218049, 31105, 'lair_passive_waves', '3'
    UNION ALL SELECT 218050, 31105, 'lair_respawn_delay', '600000'
    UNION ALL SELECT 218051, 31105, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 218052, 31105, 'creature_xp', '0'
    UNION ALL SELECT 218053, 31105, 'creature_health', '1000'
    UNION ALL SELECT 218054, 31105, 'creature_strength', '1000'
    UNION ALL SELECT 218055, 31105, 'creature_constitution', '1000'
  ) v INNER JOIN attributes a ON (a.name = v.name);

SET FOREIGN_KEY_CHECKS = @park_checks;

-- who stands where: reconstructed
-- the old keys of these tables point to tables that nothing fills any more (docs/SPAWNS.md)
SET @park_checks = @@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS = 0;

INSERT IGNORE INTO creature_groups (id, creature_group_id, creature_id) VALUES
  (31121, 31121, 25532),
  (31122, 31121, 25533),
  (31123, 31121, 25534),
  (31124, 31121, 25535),
  (31125, 31122, 25532),
  (31126, 31122, 25533),
  (31127, 31122, 25534),
  (31128, 31122, 25535),
  (31129, 31123, 25532),
  (31130, 31123, 25533),
  (31131, 31123, 25534),
  (31132, 31123, 25535);

INSERT IGNORE INTO lair_templates (id, lair_object_string, stf_name, stf_file, stf_detail_name, stf_detail_file) VALUES
  (31121, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31122, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31123, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (31124, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', '');

INSERT IGNORE INTO lairs (id, creature_spawn_region, family, faction, lair_template, creature_group, count, spawn_x, spawn_y, spawn_z, spawn_dir_Y, spawn_dir_W) VALUES
  (31121, 810, 9, 1, 31121, 31121, 1, -6352.2, 287.8, 221.9, 1, 0),
  (31122, 810, 9, 1, 31122, 31122, 1, -5911.3, 229.5, 151.0, 1, 0),
  (31123, 810, 9, 1, 31123, 31123, 1, 4245.0, 184.5, -4296.0, 1, 0),
  (31124, 810, 9, 1, 31124, 31121, 1, -5492.2, 103.5, 4621.3, 1, 0);

INSERT IGNORE INTO lair_attributes (id, lair_id, attribute_id, value, `order`)
  SELECT v.line, v.lair, a.id, v.value, 0 FROM (
    SELECT 218401 AS line, 31121 AS lair, 'lair_creatures_max_spawn_distance' AS name, '5' AS value
    UNION ALL SELECT 218402, 31121, 'lair_fix_position', '1'
    UNION ALL SELECT 218403, 31121, 'lair_invisible', '1'
    UNION ALL SELECT 218404, 31121, 'lair_wave_size', '4'
    UNION ALL SELECT 218405, 31121, 'lair_passive_waves', '3'
    UNION ALL SELECT 218406, 31121, 'lair_respawn_delay', '600000'
    UNION ALL SELECT 218407, 31121, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 218408, 31121, 'creature_xp', '0'
    UNION ALL SELECT 218409, 31121, 'creature_health', '1000'
    UNION ALL SELECT 218410, 31121, 'creature_strength', '1000'
    UNION ALL SELECT 218411, 31121, 'creature_constitution', '1000'
    UNION ALL SELECT 218412, 31122, 'lair_creatures_max_spawn_distance', '5'
    UNION ALL SELECT 218413, 31122, 'lair_fix_position', '1'
    UNION ALL SELECT 218414, 31122, 'lair_invisible', '1'
    UNION ALL SELECT 218415, 31122, 'lair_wave_size', '3'
    UNION ALL SELECT 218416, 31122, 'lair_passive_waves', '3'
    UNION ALL SELECT 218417, 31122, 'lair_respawn_delay', '600000'
    UNION ALL SELECT 218418, 31122, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 218419, 31122, 'creature_xp', '0'
    UNION ALL SELECT 218420, 31122, 'creature_health', '1000'
    UNION ALL SELECT 218421, 31122, 'creature_strength', '1000'
    UNION ALL SELECT 218422, 31122, 'creature_constitution', '1000'
    UNION ALL SELECT 218423, 31123, 'lair_creatures_max_spawn_distance', '5'
    UNION ALL SELECT 218424, 31123, 'lair_fix_position', '1'
    UNION ALL SELECT 218425, 31123, 'lair_invisible', '1'
    UNION ALL SELECT 218426, 31123, 'lair_wave_size', '5'
    UNION ALL SELECT 218427, 31123, 'lair_passive_waves', '3'
    UNION ALL SELECT 218428, 31123, 'lair_respawn_delay', '600000'
    UNION ALL SELECT 218429, 31123, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 218430, 31123, 'creature_xp', '0'
    UNION ALL SELECT 218431, 31123, 'creature_health', '1000'
    UNION ALL SELECT 218432, 31123, 'creature_strength', '1000'
    UNION ALL SELECT 218433, 31123, 'creature_constitution', '1000'
    UNION ALL SELECT 218434, 31124, 'lair_creatures_max_spawn_distance', '5'
    UNION ALL SELECT 218435, 31124, 'lair_fix_position', '1'
    UNION ALL SELECT 218436, 31124, 'lair_invisible', '1'
    UNION ALL SELECT 218437, 31124, 'lair_wave_size', '4'
    UNION ALL SELECT 218438, 31124, 'lair_passive_waves', '3'
    UNION ALL SELECT 218439, 31124, 'lair_respawn_delay', '600000'
    UNION ALL SELECT 218440, 31124, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 218441, 31124, 'creature_xp', '0'
    UNION ALL SELECT 218442, 31124, 'creature_health', '1000'
    UNION ALL SELECT 218443, 31124, 'creature_strength', '1000'
    UNION ALL SELECT 218444, 31124, 'creature_constitution', '1000'
  ) v INNER JOIN attributes a ON (a.name = v.name);

SET FOREIGN_KEY_CHECKS = @park_checks;

-- who stands where: reconstructed
-- the old keys of these tables point to tables that nothing fills any more (docs/SPAWNS.md)
SET @park_checks = @@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS = 0;

INSERT IGNORE INTO creature_groups (id, creature_group_id, creature_id) VALUES
  (31141, 31141, 25532),
  (31142, 31141, 25533),
  (31143, 31141, 25534),
  (31144, 31141, 25535);

INSERT IGNORE INTO lair_templates (id, lair_object_string, stf_name, stf_file, stf_detail_name, stf_detail_file) VALUES
  (31141, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', '');

INSERT IGNORE INTO lairs (id, creature_spawn_region, family, faction, lair_template, creature_group, count, spawn_x, spawn_y, spawn_z, spawn_dir_Y, spawn_dir_W) VALUES
  (31141, 804, 9, 1, 31141, 31141, 1, -6125.5, 128.2, 42.8, 1, 0);

INSERT IGNORE INTO lair_attributes (id, lair_id, attribute_id, value, `order`)
  SELECT v.line, v.lair, a.id, v.value, 0 FROM (
    SELECT 218801 AS line, 31141 AS lair, 'lair_creatures_max_spawn_distance' AS name, '5' AS value
    UNION ALL SELECT 218802, 31141, 'lair_fix_position', '1'
    UNION ALL SELECT 218803, 31141, 'lair_invisible', '1'
    UNION ALL SELECT 218804, 31141, 'lair_wave_size', '4'
    UNION ALL SELECT 218805, 31141, 'lair_passive_waves', '3'
    UNION ALL SELECT 218806, 31141, 'lair_respawn_delay', '600000'
    UNION ALL SELECT 218807, 31141, 'lair_creatures_respawn_delay', '120000'
    UNION ALL SELECT 218808, 31141, 'creature_xp', '0'
    UNION ALL SELECT 218809, 31141, 'creature_health', '1000'
    UNION ALL SELECT 218810, 31141, 'creature_strength', '1000'
    UNION ALL SELECT 218811, 31141, 'creature_constitution', '1000'
  ) v INNER JOIN attributes a ON (a.name = v.name);

SET FOREIGN_KEY_CHECKS = @park_checks;

INSERT INTO config_zone_scripts (planet_id, file, priority)
  SELECT 3, 'script/quests/bunker/bunker.cs', 0 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM config_zone_scripts WHERE planet_id = 3 AND file = 'script/quests/bunker/bunker.cs');

INSERT INTO config_zone_scripts (planet_id, file, priority)
  SELECT 8, 'script/quests/bunker/bunker.cs', 0 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM config_zone_scripts WHERE planet_id = 8 AND file = 'script/quests/bunker/bunker.cs');

