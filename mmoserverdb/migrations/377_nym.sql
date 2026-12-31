-- Nym's theme park on Lok (docs/NYM.md), written by tools/reference/nym_sql.py: edit that, not this. What his people say (keys of the client's
-- texts), what he wants, the quest that keeps how far one is, and who is in the pirates' cave, the mine and the laboratory.
-- data/script/quests/nym does the rest.
--
-- Needs migrations 230, 240 and 367. Safe to run twice; without it Nym, Jinkins and Kole have nothing to say.
USE swganh;

-- who is there
INSERT IGNORE INTO non_persistent_npcs (id, family, species_id, loot_group_id, type, stf_variable_id, stf_file_id, level, faction, posture, moodID, state, scale) VALUES
  (25201, 8, 1, 1, 'object/mobile/shared_dressed_commoner_tatooine_devaronian_male_03.iff', 'gambler', 'mob/creature_names', 1, 1, 0, 0, 0, 1),
  (25202, 8, 1, 1, 'object/mobile/shared_dressed_criminal_slicer_human_male_01.iff', 'slicer', 'mob/creature_names', 1, 1, 0, 0, 0, 1),
  (25203, 8, 1, 1, 'object/mobile/shared_dressed_commoner_artisan_sullustan_male_01.iff', 'miner', 'mob/creature_names', 1, 1, 0, 0, 0, 1),
  (25204, 8, 1, 1, 'object/mobile/shared_dressed_criminal_pirate_human_male_01.iff', 'slp_pirate', 'mob/creature_names', 11, 1, 0, 0, 0, 1),
  (25205, 8, 1, 1, 'object/mobile/shared_dressed_criminal_pirate_human_female_01.iff', 'slp_pirate', 'mob/creature_names', 11, 1, 0, 0, 0, 1),
  (25206, 8, 1, 1, 'object/mobile/shared_dressed_criminal_pirate_human_male_01.iff', 'slp_armsman', 'mob/creature_names', 12, 1, 0, 0, 0, 1),
  (25207, 8, 1, 1, 'object/mobile/shared_dressed_criminal_pirate_human_female_01.iff', 'slp_cutthroat', 'mob/creature_names', 11, 1, 0, 0, 0, 1),
  (25208, 8, 1, 1, 'object/mobile/shared_dressed_criminal_pirate_human_male_01.iff', 'slp_privateer', 'mob/creature_names', 14, 1, 0, 0, 0, 1),
  (25209, 8, 1, 1, 'object/mobile/shared_giant_veermok.iff', 'veermok_guard_cave', 'mob/creature_names', 21, 1, 0, 0, 0, 1),
  (25210, 8, 1, 1, 'object/mobile/shared_dressed_kobola_miner_human_male_01.iff', 'enraged_miner', 'mob/creature_names', 9, 1, 0, 0, 0, 1),
  (25211, 8, 1, 1, 'object/mobile/shared_dressed_spice_collective_miner_human_female_01.iff', 'enraged_miner', 'mob/creature_names', 9, 1, 0, 0, 0, 1),
  (25212, 8, 1, 1, 'object/mobile/shared_dressed_spice_collective_miner_human_male_01.iff', 'enraged_miner', 'mob/creature_names', 9, 1, 0, 0, 0, 1),
  (25213, 8, 1, 1, 'object/mobile/shared_droideka.iff', 'droideka_weak', 'mob/creature_names', 20, 1, 0, 0, 0, 1),
  (25214, 8, 1, 1, 'object/mobile/shared_droideka.iff', 'droideka_strong', 'mob/creature_names', 40, 1, 0, 0, 0, 1),
  (25215, 8, 1, 1, 'object/mobile/shared_warren_scientist_s01.iff', 'scientist', 'mob/creature_names', 4, 1, 0, 0, 0, 1),
  (25216, 8, 1, 1, 'object/mobile/shared_warren_scientist_s02.iff', 'scientist', 'mob/creature_names', 4, 1, 0, 0, 0, 1),
  (25217, 8, 1, 1, 'object/mobile/shared_dressed_mercenary_messanger_hum_m.iff', 'mercenary', 'mob/creature_names', 5, 1, 0, 0, 0, 1);

INSERT IGNORE INTO non_persistent_npc_attributes (npc_id, attribute_id, value, `order`)
  SELECT v.id, a.id, v.value, 0 FROM (
    SELECT 25201 AS id, 'creature_health' AS name, '3000' AS value
    UNION ALL SELECT 25201, 'creature_action', '3000'
    UNION ALL SELECT 25201, 'creature_mind', '3000'
    UNION ALL SELECT 25201, 'creature_constitution', '3000'
    UNION ALL SELECT 25201, 'creature_focus', '3000'
    UNION ALL SELECT 25201, 'creature_quickness', '3000'
    UNION ALL SELECT 25201, 'creature_stamina', '3000'
    UNION ALL SELECT 25201, 'creature_strength', '3000'
    UNION ALL SELECT 25201, 'creature_willpower', '3000'
    UNION ALL SELECT 25201, 'creature_ham_min', '3000'
    UNION ALL SELECT 25201, 'creature_ham_max', '3000'
    UNION ALL SELECT 25201, 'creature_is_roaming', '0'
    UNION ALL SELECT 25201, 'creature_is_aggressive', '0'
    UNION ALL SELECT 25201, 'base_conversation', '2906'
    UNION ALL SELECT 25202, 'creature_health', '3000'
    UNION ALL SELECT 25202, 'creature_action', '3000'
    UNION ALL SELECT 25202, 'creature_mind', '3000'
    UNION ALL SELECT 25202, 'creature_constitution', '3000'
    UNION ALL SELECT 25202, 'creature_focus', '3000'
    UNION ALL SELECT 25202, 'creature_quickness', '3000'
    UNION ALL SELECT 25202, 'creature_stamina', '3000'
    UNION ALL SELECT 25202, 'creature_strength', '3000'
    UNION ALL SELECT 25202, 'creature_willpower', '3000'
    UNION ALL SELECT 25202, 'creature_ham_min', '3000'
    UNION ALL SELECT 25202, 'creature_ham_max', '3000'
    UNION ALL SELECT 25202, 'creature_is_roaming', '0'
    UNION ALL SELECT 25202, 'creature_is_aggressive', '0'
    UNION ALL SELECT 25202, 'base_conversation', '2907'
    UNION ALL SELECT 25203, 'creature_health', '3000'
    UNION ALL SELECT 25203, 'creature_action', '3000'
    UNION ALL SELECT 25203, 'creature_mind', '3000'
    UNION ALL SELECT 25203, 'creature_constitution', '3000'
    UNION ALL SELECT 25203, 'creature_focus', '3000'
    UNION ALL SELECT 25203, 'creature_quickness', '3000'
    UNION ALL SELECT 25203, 'creature_stamina', '3000'
    UNION ALL SELECT 25203, 'creature_strength', '3000'
    UNION ALL SELECT 25203, 'creature_willpower', '3000'
    UNION ALL SELECT 25203, 'creature_ham_min', '3000'
    UNION ALL SELECT 25203, 'creature_ham_max', '3000'
    UNION ALL SELECT 25203, 'creature_is_roaming', '0'
    UNION ALL SELECT 25203, 'creature_is_aggressive', '0'
    UNION ALL SELECT 25204, 'creature_health', '1095'
    UNION ALL SELECT 25204, 'creature_action', '1095'
    UNION ALL SELECT 25204, 'creature_mind', '1095'
    UNION ALL SELECT 25204, 'creature_constitution', '1095'
    UNION ALL SELECT 25204, 'creature_focus', '1095'
    UNION ALL SELECT 25204, 'creature_quickness', '1095'
    UNION ALL SELECT 25204, 'creature_stamina', '1095'
    UNION ALL SELECT 25204, 'creature_strength', '1095'
    UNION ALL SELECT 25204, 'creature_willpower', '1095'
    UNION ALL SELECT 25204, 'creature_ham_min', '990'
    UNION ALL SELECT 25204, 'creature_ham_max', '1200'
    UNION ALL SELECT 25204, 'creature_is_roaming', '0'
    UNION ALL SELECT 25204, 'creature_is_aggressive', '1'
    UNION ALL SELECT 25204, 'creature_damage_min', '120'
    UNION ALL SELECT 25204, 'creature_damage_max', '130'
    UNION ALL SELECT 25204, 'creature_tohit', '29'
    UNION ALL SELECT 25204, 'creature_xp', '356'
    UNION ALL SELECT 25204, 'creature_social_group', 'Pirate'
    UNION ALL SELECT 25204, 'creature_group_assist', '1'
    UNION ALL SELECT 25204, 'Pack', '1'
    UNION ALL SELECT 25204, 'killer', '1'
    UNION ALL SELECT 25204, 'creature_attack_range', '16'
    UNION ALL SELECT 25204, 'cat_armor_effectiveness.armor_eff_elemental_acid', '25'
    UNION ALL SELECT 25204, 'cat_armor_effectiveness.armor_eff_blast', '25'
    UNION ALL SELECT 25204, 'cat_armor_effectiveness.armor_eff_elemental_cold', '25'
    UNION ALL SELECT 25204, 'cat_armor_effectiveness.armor_eff_elemental_electrical', '25'
    UNION ALL SELECT 25204, 'cat_armor_effectiveness.armor_eff_energy', '25'
    UNION ALL SELECT 25204, 'cat_armor_effectiveness.armor_eff_elemental_heat', '60'
    UNION ALL SELECT 25204, 'cat_armor_effectiveness.armor_eff_kinetic', '25'
    UNION ALL SELECT 25204, 'cat_armor_effectiveness.armor_eff_stun', '25'
    UNION ALL SELECT 25204, 'creature_weapon', 'object/weapon/ranged/carbine/shared_carbine_dh17.iff'
    UNION ALL SELECT 25204, 'creature_humanoid', '1'
    UNION ALL SELECT 25204, 'creature_damage_max_range', '50'
    UNION ALL SELECT 25205, 'creature_health', '1095'
    UNION ALL SELECT 25205, 'creature_action', '1095'
    UNION ALL SELECT 25205, 'creature_mind', '1095'
    UNION ALL SELECT 25205, 'creature_constitution', '1095'
    UNION ALL SELECT 25205, 'creature_focus', '1095'
    UNION ALL SELECT 25205, 'creature_quickness', '1095'
    UNION ALL SELECT 25205, 'creature_stamina', '1095'
    UNION ALL SELECT 25205, 'creature_strength', '1095'
    UNION ALL SELECT 25205, 'creature_willpower', '1095'
    UNION ALL SELECT 25205, 'creature_ham_min', '990'
    UNION ALL SELECT 25205, 'creature_ham_max', '1200'
    UNION ALL SELECT 25205, 'creature_is_roaming', '0'
    UNION ALL SELECT 25205, 'creature_is_aggressive', '1'
    UNION ALL SELECT 25205, 'creature_damage_min', '120'
    UNION ALL SELECT 25205, 'creature_damage_max', '130'
    UNION ALL SELECT 25205, 'creature_tohit', '29'
    UNION ALL SELECT 25205, 'creature_xp', '356'
    UNION ALL SELECT 25205, 'creature_social_group', 'Pirate'
    UNION ALL SELECT 25205, 'creature_group_assist', '1'
    UNION ALL SELECT 25205, 'Pack', '1'
    UNION ALL SELECT 25205, 'killer', '1'
    UNION ALL SELECT 25205, 'creature_attack_range', '16'
    UNION ALL SELECT 25205, 'cat_armor_effectiveness.armor_eff_elemental_acid', '25'
    UNION ALL SELECT 25205, 'cat_armor_effectiveness.armor_eff_blast', '25'
    UNION ALL SELECT 25205, 'cat_armor_effectiveness.armor_eff_elemental_cold', '25'
    UNION ALL SELECT 25205, 'cat_armor_effectiveness.armor_eff_elemental_electrical', '25'
    UNION ALL SELECT 25205, 'cat_armor_effectiveness.armor_eff_energy', '25'
    UNION ALL SELECT 25205, 'cat_armor_effectiveness.armor_eff_elemental_heat', '60'
    UNION ALL SELECT 25205, 'cat_armor_effectiveness.armor_eff_kinetic', '25'
    UNION ALL SELECT 25205, 'cat_armor_effectiveness.armor_eff_stun', '25'
    UNION ALL SELECT 25205, 'creature_weapon', 'object/weapon/ranged/pistol/shared_pistol_dl44.iff'
    UNION ALL SELECT 25205, 'creature_humanoid', '1'
    UNION ALL SELECT 25205, 'creature_damage_max_range', '50'
    UNION ALL SELECT 25206, 'creature_health', '1200'
    UNION ALL SELECT 25206, 'creature_action', '1200'
    UNION ALL SELECT 25206, 'creature_mind', '1200'
    UNION ALL SELECT 25206, 'creature_constitution', '1200'
    UNION ALL SELECT 25206, 'creature_focus', '1200'
    UNION ALL SELECT 25206, 'creature_quickness', '1200'
    UNION ALL SELECT 25206, 'creature_stamina', '1200'
    UNION ALL SELECT 25206, 'creature_strength', '1200'
    UNION ALL SELECT 25206, 'creature_willpower', '1200'
    UNION ALL SELECT 25206, 'creature_ham_min', '1100'
    UNION ALL SELECT 25206, 'creature_ham_max', '1300'
    UNION ALL SELECT 25206, 'creature_is_roaming', '0'
    UNION ALL SELECT 25206, 'creature_is_aggressive', '1'
    UNION ALL SELECT 25206, 'creature_damage_min', '130'
    UNION ALL SELECT 25206, 'creature_damage_max', '140'
    UNION ALL SELECT 25206, 'creature_tohit', '30'
    UNION ALL SELECT 25206, 'creature_xp', '430'
    UNION ALL SELECT 25206, 'creature_social_group', 'Pirate'
    UNION ALL SELECT 25206, 'creature_group_assist', '1'
    UNION ALL SELECT 25206, 'Pack', '1'
    UNION ALL SELECT 25206, 'killer', '1'
    UNION ALL SELECT 25206, 'creature_attack_range', '16'
    UNION ALL SELECT 25206, 'cat_armor_effectiveness.armor_eff_elemental_acid', '25'
    UNION ALL SELECT 25206, 'cat_armor_effectiveness.armor_eff_blast', '25'
    UNION ALL SELECT 25206, 'cat_armor_effectiveness.armor_eff_elemental_cold', '25'
    UNION ALL SELECT 25206, 'cat_armor_effectiveness.armor_eff_elemental_electrical', '25'
    UNION ALL SELECT 25206, 'cat_armor_effectiveness.armor_eff_energy', '25'
    UNION ALL SELECT 25206, 'cat_armor_effectiveness.armor_eff_elemental_heat', '60'
    UNION ALL SELECT 25206, 'cat_armor_effectiveness.armor_eff_kinetic', '25'
    UNION ALL SELECT 25206, 'cat_armor_effectiveness.armor_eff_stun', '25'
    UNION ALL SELECT 25206, 'creature_weapon', 'object/weapon/ranged/rifle/shared_rifle_t21.iff'
    UNION ALL SELECT 25206, 'creature_humanoid', '1'
    UNION ALL SELECT 25206, 'creature_damage_max_range', '64'
    UNION ALL SELECT 25207, 'creature_health', '1095'
    UNION ALL SELECT 25207, 'creature_action', '1095'
    UNION ALL SELECT 25207, 'creature_mind', '1095'
    UNION ALL SELECT 25207, 'creature_constitution', '1095'
    UNION ALL SELECT 25207, 'creature_focus', '1095'
    UNION ALL SELECT 25207, 'creature_quickness', '1095'
    UNION ALL SELECT 25207, 'creature_stamina', '1095'
    UNION ALL SELECT 25207, 'creature_strength', '1095'
    UNION ALL SELECT 25207, 'creature_willpower', '1095'
    UNION ALL SELECT 25207, 'creature_ham_min', '990'
    UNION ALL SELECT 25207, 'creature_ham_max', '1200'
    UNION ALL SELECT 25207, 'creature_is_roaming', '0'
    UNION ALL SELECT 25207, 'creature_is_aggressive', '1'
    UNION ALL SELECT 25207, 'creature_damage_min', '120'
    UNION ALL SELECT 25207, 'creature_damage_max', '130'
    UNION ALL SELECT 25207, 'creature_tohit', '29'
    UNION ALL SELECT 25207, 'creature_xp', '356'
    UNION ALL SELECT 25207, 'creature_social_group', 'Pirate'
    UNION ALL SELECT 25207, 'creature_group_assist', '1'
    UNION ALL SELECT 25207, 'Pack', '1'
    UNION ALL SELECT 25207, 'killer', '1'
    UNION ALL SELECT 25207, 'creature_attack_range', '16'
    UNION ALL SELECT 25207, 'cat_armor_effectiveness.armor_eff_elemental_acid', '25'
    UNION ALL SELECT 25207, 'cat_armor_effectiveness.armor_eff_blast', '25'
    UNION ALL SELECT 25207, 'cat_armor_effectiveness.armor_eff_elemental_cold', '25'
    UNION ALL SELECT 25207, 'cat_armor_effectiveness.armor_eff_elemental_electrical', '25'
    UNION ALL SELECT 25207, 'cat_armor_effectiveness.armor_eff_energy', '25'
    UNION ALL SELECT 25207, 'cat_armor_effectiveness.armor_eff_elemental_heat', '60'
    UNION ALL SELECT 25207, 'cat_armor_effectiveness.armor_eff_kinetic', '25'
    UNION ALL SELECT 25207, 'cat_armor_effectiveness.armor_eff_stun', '25'
    UNION ALL SELECT 25207, 'creature_weapon', 'object/weapon/melee/sword/shared_sword_02.iff'
    UNION ALL SELECT 25207, 'creature_humanoid', '1'
    UNION ALL SELECT 25207, 'creature_damage_max_range', '5'
    UNION ALL SELECT 25208, 'creature_health', '2000'
    UNION ALL SELECT 25208, 'creature_action', '2000'
    UNION ALL SELECT 25208, 'creature_mind', '2000'
    UNION ALL SELECT 25208, 'creature_constitution', '2000'
    UNION ALL SELECT 25208, 'creature_focus', '2000'
    UNION ALL SELECT 25208, 'creature_quickness', '2000'
    UNION ALL SELECT 25208, 'creature_stamina', '2000'
    UNION ALL SELECT 25208, 'creature_strength', '2000'
    UNION ALL SELECT 25208, 'creature_willpower', '2000'
    UNION ALL SELECT 25208, 'creature_ham_min', '1800'
    UNION ALL SELECT 25208, 'creature_ham_max', '2200'
    UNION ALL SELECT 25208, 'creature_is_roaming', '0'
    UNION ALL SELECT 25208, 'creature_is_aggressive', '1'
    UNION ALL SELECT 25208, 'creature_damage_min', '140'
    UNION ALL SELECT 25208, 'creature_damage_max', '150'
    UNION ALL SELECT 25208, 'creature_tohit', '31'
    UNION ALL SELECT 25208, 'creature_xp', '750'
    UNION ALL SELECT 25208, 'creature_social_group', 'Pirate'
    UNION ALL SELECT 25208, 'creature_group_assist', '1'
    UNION ALL SELECT 25208, 'Pack', '1'
    UNION ALL SELECT 25208, 'killer', '1'
    UNION ALL SELECT 25208, 'creature_attack_range', '16'
    UNION ALL SELECT 25208, 'cat_armor_effectiveness.armor_eff_elemental_acid', '25'
    UNION ALL SELECT 25208, 'cat_armor_effectiveness.armor_eff_blast', '25'
    UNION ALL SELECT 25208, 'cat_armor_effectiveness.armor_eff_elemental_cold', '25'
    UNION ALL SELECT 25208, 'cat_armor_effectiveness.armor_eff_elemental_electrical', '25'
    UNION ALL SELECT 25208, 'cat_armor_effectiveness.armor_eff_energy', '25'
    UNION ALL SELECT 25208, 'cat_armor_effectiveness.armor_eff_elemental_heat', '60'
    UNION ALL SELECT 25208, 'cat_armor_effectiveness.armor_eff_kinetic', '25'
    UNION ALL SELECT 25208, 'cat_armor_effectiveness.armor_eff_stun', '25'
    UNION ALL SELECT 25208, 'creature_weapon', 'object/weapon/ranged/carbine/shared_carbine_dh17.iff'
    UNION ALL SELECT 25208, 'creature_humanoid', '1'
    UNION ALL SELECT 25208, 'creature_damage_max_range', '50'
    UNION ALL SELECT 25209, 'creature_health', '4500'
    UNION ALL SELECT 25209, 'creature_action', '4500'
    UNION ALL SELECT 25209, 'creature_mind', '4500'
    UNION ALL SELECT 25209, 'creature_constitution', '4500'
    UNION ALL SELECT 25209, 'creature_focus', '4500'
    UNION ALL SELECT 25209, 'creature_quickness', '4500'
    UNION ALL SELECT 25209, 'creature_stamina', '4500'
    UNION ALL SELECT 25209, 'creature_strength', '4500'
    UNION ALL SELECT 25209, 'creature_willpower', '4500'
    UNION ALL SELECT 25209, 'creature_ham_min', '4000'
    UNION ALL SELECT 25209, 'creature_ham_max', '5000'
    UNION ALL SELECT 25209, 'creature_is_roaming', '0'
    UNION ALL SELECT 25209, 'creature_is_aggressive', '1'
    UNION ALL SELECT 25209, 'creature_damage_min', '190'
    UNION ALL SELECT 25209, 'creature_damage_max', '200'
    UNION ALL SELECT 25209, 'creature_tohit', '34'
    UNION ALL SELECT 25209, 'creature_xp', '2100'
    UNION ALL SELECT 25209, 'creature_social_group', 'Pirate'
    UNION ALL SELECT 25209, 'creature_group_assist', '1'
    UNION ALL SELECT 25209, 'Pack', '1'
    UNION ALL SELECT 25209, 'killer', '1'
    UNION ALL SELECT 25209, 'creature_attack_range', '16'
    UNION ALL SELECT 25209, 'spec_atk_1', 'Stun Attack'
    UNION ALL SELECT 25210, 'creature_health', '755'
    UNION ALL SELECT 25210, 'creature_action', '755'
    UNION ALL SELECT 25210, 'creature_mind', '755'
    UNION ALL SELECT 25210, 'creature_constitution', '755'
    UNION ALL SELECT 25210, 'creature_focus', '755'
    UNION ALL SELECT 25210, 'creature_quickness', '755'
    UNION ALL SELECT 25210, 'creature_stamina', '755'
    UNION ALL SELECT 25210, 'creature_strength', '755'
    UNION ALL SELECT 25210, 'creature_willpower', '755'
    UNION ALL SELECT 25210, 'creature_ham_min', '680'
    UNION ALL SELECT 25210, 'creature_ham_max', '830'
    UNION ALL SELECT 25210, 'creature_is_roaming', '0'
    UNION ALL SELECT 25210, 'creature_is_aggressive', '1'
    UNION ALL SELECT 25210, 'creature_damage_min', '80'
    UNION ALL SELECT 25210, 'creature_damage_max', '90'
    UNION ALL SELECT 25210, 'creature_tohit', '27'
    UNION ALL SELECT 25210, 'creature_xp', '356'
    UNION ALL SELECT 25210, 'creature_social_group', 'Miner'
    UNION ALL SELECT 25210, 'creature_group_assist', '1'
    UNION ALL SELECT 25210, 'Pack', '1'
    UNION ALL SELECT 25210, 'killer', '1'
    UNION ALL SELECT 25210, 'creature_attack_range', '16'
    UNION ALL SELECT 25210, 'cat_armor_effectiveness.armor_eff_elemental_acid', '5'
    UNION ALL SELECT 25210, 'cat_armor_effectiveness.armor_eff_blast', '5'
    UNION ALL SELECT 25210, 'cat_armor_effectiveness.armor_eff_elemental_cold', '5'
    UNION ALL SELECT 25210, 'cat_armor_effectiveness.armor_eff_elemental_electrical', '5'
    UNION ALL SELECT 25210, 'cat_armor_effectiveness.armor_eff_energy', '5'
    UNION ALL SELECT 25210, 'cat_armor_effectiveness.armor_eff_elemental_heat', '5'
    UNION ALL SELECT 25210, 'cat_armor_effectiveness.armor_eff_kinetic', '5'
    UNION ALL SELECT 25210, 'cat_armor_effectiveness.armor_eff_stun', '5'
    UNION ALL SELECT 25210, 'creature_weapon', 'object/weapon/ranged/pistol/shared_pistol_dl44.iff'
    UNION ALL SELECT 25210, 'creature_humanoid', '1'
    UNION ALL SELECT 25210, 'creature_damage_max_range', '50'
    UNION ALL SELECT 25211, 'creature_health', '755'
    UNION ALL SELECT 25211, 'creature_action', '755'
    UNION ALL SELECT 25211, 'creature_mind', '755'
    UNION ALL SELECT 25211, 'creature_constitution', '755'
    UNION ALL SELECT 25211, 'creature_focus', '755'
    UNION ALL SELECT 25211, 'creature_quickness', '755'
    UNION ALL SELECT 25211, 'creature_stamina', '755'
    UNION ALL SELECT 25211, 'creature_strength', '755'
    UNION ALL SELECT 25211, 'creature_willpower', '755'
    UNION ALL SELECT 25211, 'creature_ham_min', '680'
    UNION ALL SELECT 25211, 'creature_ham_max', '830'
    UNION ALL SELECT 25211, 'creature_is_roaming', '0'
    UNION ALL SELECT 25211, 'creature_is_aggressive', '1'
    UNION ALL SELECT 25211, 'creature_damage_min', '80'
    UNION ALL SELECT 25211, 'creature_damage_max', '90'
    UNION ALL SELECT 25211, 'creature_tohit', '27'
    UNION ALL SELECT 25211, 'creature_xp', '356'
    UNION ALL SELECT 25211, 'creature_social_group', 'Miner'
    UNION ALL SELECT 25211, 'creature_group_assist', '1'
    UNION ALL SELECT 25211, 'Pack', '1'
    UNION ALL SELECT 25211, 'killer', '1'
    UNION ALL SELECT 25211, 'creature_attack_range', '16'
    UNION ALL SELECT 25211, 'cat_armor_effectiveness.armor_eff_elemental_acid', '5'
    UNION ALL SELECT 25211, 'cat_armor_effectiveness.armor_eff_blast', '5'
    UNION ALL SELECT 25211, 'cat_armor_effectiveness.armor_eff_elemental_cold', '5'
    UNION ALL SELECT 25211, 'cat_armor_effectiveness.armor_eff_elemental_electrical', '5'
    UNION ALL SELECT 25211, 'cat_armor_effectiveness.armor_eff_energy', '5'
    UNION ALL SELECT 25211, 'cat_armor_effectiveness.armor_eff_elemental_heat', '5'
    UNION ALL SELECT 25211, 'cat_armor_effectiveness.armor_eff_kinetic', '5'
    UNION ALL SELECT 25211, 'cat_armor_effectiveness.armor_eff_stun', '5'
    UNION ALL SELECT 25211, 'creature_weapon', 'object/weapon/melee/sword/shared_sword_02.iff'
    UNION ALL SELECT 25211, 'creature_humanoid', '1'
    UNION ALL SELECT 25211, 'creature_damage_max_range', '5'
    UNION ALL SELECT 25212, 'creature_health', '755'
    UNION ALL SELECT 25212, 'creature_action', '755'
    UNION ALL SELECT 25212, 'creature_mind', '755'
    UNION ALL SELECT 25212, 'creature_constitution', '755'
    UNION ALL SELECT 25212, 'creature_focus', '755'
    UNION ALL SELECT 25212, 'creature_quickness', '755'
    UNION ALL SELECT 25212, 'creature_stamina', '755'
    UNION ALL SELECT 25212, 'creature_strength', '755'
    UNION ALL SELECT 25212, 'creature_willpower', '755'
    UNION ALL SELECT 25212, 'creature_ham_min', '680'
    UNION ALL SELECT 25212, 'creature_ham_max', '830'
    UNION ALL SELECT 25212, 'creature_is_roaming', '0'
    UNION ALL SELECT 25212, 'creature_is_aggressive', '1'
    UNION ALL SELECT 25212, 'creature_damage_min', '80'
    UNION ALL SELECT 25212, 'creature_damage_max', '90'
    UNION ALL SELECT 25212, 'creature_tohit', '27'
    UNION ALL SELECT 25212, 'creature_xp', '356'
    UNION ALL SELECT 25212, 'creature_social_group', 'Miner'
    UNION ALL SELECT 25212, 'creature_group_assist', '1'
    UNION ALL SELECT 25212, 'Pack', '1'
    UNION ALL SELECT 25212, 'killer', '1'
    UNION ALL SELECT 25212, 'creature_attack_range', '16'
    UNION ALL SELECT 25212, 'cat_armor_effectiveness.armor_eff_elemental_acid', '5'
    UNION ALL SELECT 25212, 'cat_armor_effectiveness.armor_eff_blast', '5'
    UNION ALL SELECT 25212, 'cat_armor_effectiveness.armor_eff_elemental_cold', '5'
    UNION ALL SELECT 25212, 'cat_armor_effectiveness.armor_eff_elemental_electrical', '5'
    UNION ALL SELECT 25212, 'cat_armor_effectiveness.armor_eff_energy', '5'
    UNION ALL SELECT 25212, 'cat_armor_effectiveness.armor_eff_elemental_heat', '5'
    UNION ALL SELECT 25212, 'cat_armor_effectiveness.armor_eff_kinetic', '5'
    UNION ALL SELECT 25212, 'cat_armor_effectiveness.armor_eff_stun', '5'
    UNION ALL SELECT 25212, 'creature_weapon', 'object/weapon/ranged/carbine/shared_carbine_dh17.iff'
    UNION ALL SELECT 25212, 'creature_humanoid', '1'
    UNION ALL SELECT 25212, 'creature_damage_max_range', '50'
    UNION ALL SELECT 25213, 'creature_health', '3900'
    UNION ALL SELECT 25213, 'creature_action', '3900'
    UNION ALL SELECT 25213, 'creature_mind', '3900'
    UNION ALL SELECT 25213, 'creature_constitution', '3900'
    UNION ALL SELECT 25213, 'creature_focus', '3900'
    UNION ALL SELECT 25213, 'creature_quickness', '3900'
    UNION ALL SELECT 25213, 'creature_stamina', '3900'
    UNION ALL SELECT 25213, 'creature_strength', '3900'
    UNION ALL SELECT 25213, 'creature_willpower', '3900'
    UNION ALL SELECT 25213, 'creature_ham_min', '3500'
    UNION ALL SELECT 25213, 'creature_ham_max', '4300'
    UNION ALL SELECT 25213, 'creature_is_roaming', '0'
    UNION ALL SELECT 25213, 'creature_is_aggressive', '1'
    UNION ALL SELECT 25213, 'creature_damage_min', '200'
    UNION ALL SELECT 25213, 'creature_damage_max', '210'
    UNION ALL SELECT 25213, 'creature_tohit', '32'
    UNION ALL SELECT 25213, 'creature_xp', '1600'
    UNION ALL SELECT 25213, 'creature_social_group', 'Droideka'
    UNION ALL SELECT 25213, 'creature_group_assist', '1'
    UNION ALL SELECT 25213, 'Pack', '1'
    UNION ALL SELECT 25213, 'killer', '1'
    UNION ALL SELECT 25213, 'creature_attack_range', '16'
    UNION ALL SELECT 25213, 'cat_armor_effectiveness.armor_eff_elemental_acid', '20'
    UNION ALL SELECT 25213, 'cat_armor_effectiveness.armor_eff_blast', '20'
    UNION ALL SELECT 25213, 'cat_armor_effectiveness.armor_eff_elemental_cold', '20'
    UNION ALL SELECT 25213, 'cat_armor_effectiveness.armor_eff_elemental_electrical', '20'
    UNION ALL SELECT 25213, 'cat_armor_effectiveness.armor_eff_energy', '20'
    UNION ALL SELECT 25213, 'cat_armor_effectiveness.armor_eff_elemental_heat', '20'
    UNION ALL SELECT 25213, 'cat_armor_effectiveness.armor_eff_kinetic', '20'
    UNION ALL SELECT 25213, 'cat_armor_effectiveness.armor_eff_stun', '20'
    UNION ALL SELECT 25213, 'creature_weapon', 'object/weapon/ranged/droid/shared_droid_droideka_ranged.iff'
    UNION ALL SELECT 25213, 'creature_humanoid', '1'
    UNION ALL SELECT 25213, 'creature_damage_max_range', '50'
    UNION ALL SELECT 25214, 'creature_health', '10000'
    UNION ALL SELECT 25214, 'creature_action', '10000'
    UNION ALL SELECT 25214, 'creature_mind', '10000'
    UNION ALL SELECT 25214, 'creature_constitution', '10000'
    UNION ALL SELECT 25214, 'creature_focus', '10000'
    UNION ALL SELECT 25214, 'creature_quickness', '10000'
    UNION ALL SELECT 25214, 'creature_stamina', '10000'
    UNION ALL SELECT 25214, 'creature_strength', '10000'
    UNION ALL SELECT 25214, 'creature_willpower', '10000'
    UNION ALL SELECT 25214, 'creature_ham_min', '9500'
    UNION ALL SELECT 25214, 'creature_ham_max', '10500'
    UNION ALL SELECT 25214, 'creature_is_roaming', '0'
    UNION ALL SELECT 25214, 'creature_is_aggressive', '1'
    UNION ALL SELECT 25214, 'creature_damage_min', '325'
    UNION ALL SELECT 25214, 'creature_damage_max', '360'
    UNION ALL SELECT 25214, 'creature_tohit', '42'
    UNION ALL SELECT 25214, 'creature_xp', '6839'
    UNION ALL SELECT 25214, 'creature_social_group', 'Droideka'
    UNION ALL SELECT 25214, 'creature_group_assist', '1'
    UNION ALL SELECT 25214, 'Pack', '1'
    UNION ALL SELECT 25214, 'killer', '1'
    UNION ALL SELECT 25214, 'creature_attack_range', '16'
    UNION ALL SELECT 25214, 'cat_armor_effectiveness.armor_eff_elemental_acid', '25'
    UNION ALL SELECT 25214, 'cat_armor_effectiveness.armor_eff_blast', '25'
    UNION ALL SELECT 25214, 'cat_armor_effectiveness.armor_eff_elemental_cold', '25'
    UNION ALL SELECT 25214, 'cat_armor_effectiveness.armor_eff_elemental_electrical', '25'
    UNION ALL SELECT 25214, 'cat_armor_effectiveness.armor_eff_energy', '25'
    UNION ALL SELECT 25214, 'cat_armor_effectiveness.armor_eff_elemental_heat', '25'
    UNION ALL SELECT 25214, 'cat_armor_effectiveness.armor_eff_kinetic', '25'
    UNION ALL SELECT 25214, 'cat_armor_effectiveness.armor_eff_stun', '25'
    UNION ALL SELECT 25214, 'creature_weapon', 'object/weapon/ranged/droid/shared_droid_droideka_ranged.iff'
    UNION ALL SELECT 25214, 'creature_humanoid', '1'
    UNION ALL SELECT 25214, 'creature_damage_max_range', '50'
    UNION ALL SELECT 25215, 'creature_health', '125'
    UNION ALL SELECT 25215, 'creature_action', '125'
    UNION ALL SELECT 25215, 'creature_mind', '125'
    UNION ALL SELECT 25215, 'creature_constitution', '125'
    UNION ALL SELECT 25215, 'creature_focus', '125'
    UNION ALL SELECT 25215, 'creature_quickness', '125'
    UNION ALL SELECT 25215, 'creature_stamina', '125'
    UNION ALL SELECT 25215, 'creature_strength', '125'
    UNION ALL SELECT 25215, 'creature_willpower', '125'
    UNION ALL SELECT 25215, 'creature_ham_min', '110'
    UNION ALL SELECT 25215, 'creature_ham_max', '140'
    UNION ALL SELECT 25215, 'creature_is_roaming', '0'
    UNION ALL SELECT 25215, 'creature_is_aggressive', '0'
    UNION ALL SELECT 25215, 'creature_damage_min', '40'
    UNION ALL SELECT 25215, 'creature_damage_max', '45'
    UNION ALL SELECT 25215, 'creature_tohit', '24'
    UNION ALL SELECT 25215, 'creature_xp', '62'
    UNION ALL SELECT 25215, 'creature_social_group', 'Scientist'
    UNION ALL SELECT 25215, 'creature_group_assist', '1'
    UNION ALL SELECT 25215, 'Pack', '1'
    UNION ALL SELECT 25215, 'killer', '0'
    UNION ALL SELECT 25215, 'creature_attack_range', '16'
    UNION ALL SELECT 25216, 'creature_health', '125'
    UNION ALL SELECT 25216, 'creature_action', '125'
    UNION ALL SELECT 25216, 'creature_mind', '125'
    UNION ALL SELECT 25216, 'creature_constitution', '125'
    UNION ALL SELECT 25216, 'creature_focus', '125'
    UNION ALL SELECT 25216, 'creature_quickness', '125'
    UNION ALL SELECT 25216, 'creature_stamina', '125'
    UNION ALL SELECT 25216, 'creature_strength', '125'
    UNION ALL SELECT 25216, 'creature_willpower', '125'
    UNION ALL SELECT 25216, 'creature_ham_min', '110'
    UNION ALL SELECT 25216, 'creature_ham_max', '140'
    UNION ALL SELECT 25216, 'creature_is_roaming', '0'
    UNION ALL SELECT 25216, 'creature_is_aggressive', '0'
    UNION ALL SELECT 25216, 'creature_damage_min', '40'
    UNION ALL SELECT 25216, 'creature_damage_max', '45'
    UNION ALL SELECT 25216, 'creature_tohit', '24'
    UNION ALL SELECT 25216, 'creature_xp', '62'
    UNION ALL SELECT 25216, 'creature_social_group', 'Scientist'
    UNION ALL SELECT 25216, 'creature_group_assist', '1'
    UNION ALL SELECT 25216, 'Pack', '1'
    UNION ALL SELECT 25216, 'killer', '0'
    UNION ALL SELECT 25216, 'creature_attack_range', '16'
    UNION ALL SELECT 25217, 'creature_health', '155'
    UNION ALL SELECT 25217, 'creature_action', '155'
    UNION ALL SELECT 25217, 'creature_mind', '155'
    UNION ALL SELECT 25217, 'creature_constitution', '155'
    UNION ALL SELECT 25217, 'creature_focus', '155'
    UNION ALL SELECT 25217, 'creature_quickness', '155'
    UNION ALL SELECT 25217, 'creature_stamina', '155'
    UNION ALL SELECT 25217, 'creature_strength', '155'
    UNION ALL SELECT 25217, 'creature_willpower', '155'
    UNION ALL SELECT 25217, 'creature_ham_min', '140'
    UNION ALL SELECT 25217, 'creature_ham_max', '170'
    UNION ALL SELECT 25217, 'creature_is_roaming', '0'
    UNION ALL SELECT 25217, 'creature_is_aggressive', '0'
    UNION ALL SELECT 25217, 'creature_damage_min', '45'
    UNION ALL SELECT 25217, 'creature_damage_max', '50'
    UNION ALL SELECT 25217, 'creature_tohit', '25'
    UNION ALL SELECT 25217, 'creature_xp', '85'
    UNION ALL SELECT 25217, 'creature_social_group', 'mercenary'
    UNION ALL SELECT 25217, 'creature_group_assist', '1'
    UNION ALL SELECT 25217, 'Pack', '1'
    UNION ALL SELECT 25217, 'killer', '0'
    UNION ALL SELECT 25217, 'creature_attack_range', '16'
    UNION ALL SELECT 25217, 'creature_weapon', 'object/weapon/ranged/pistol/shared_pistol_dl44.iff'
    UNION ALL SELECT 25217, 'creature_humanoid', '1'
    UNION ALL SELECT 25217, 'creature_damage_max_range', '50'
  ) v INNER JOIN attributes a ON (a.name = v.name);

-- as those that are there already, except for what is said here
CREATE TEMPORARY TABLE new_kinds (id INT UNSIGNED NOT NULL PRIMARY KEY, like_name VARCHAR(80) NOT NULL, like_level INT NOT NULL, model VARCHAR(160) NOT NULL, name VARCHAR(80) NOT NULL, level INT NOT NULL)
  DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;
CREATE TEMPORARY TABLE new_values (id INT UNSIGNED NOT NULL, name VARCHAR(80) NOT NULL, value VARCHAR(255) NOT NULL, PRIMARY KEY (id, name)) DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;
INSERT INTO new_kinds VALUES
  (25231, 'mercenary_weak', 34, 'object/mobile/shared_dressed_mercenary_weak_hum_m.iff', 'mercenary_weak', 34),
  (25232, 'mercenary_weak', 34, 'object/mobile/shared_dressed_mercenary_weak_rod_m.iff', 'mercenary_weak', 34),
  (25233, 'mercenary_strong', 36, 'object/mobile/shared_dressed_mercenary_strong_hum_f.iff', 'mercenary_strong', 36),
  (25234, 'mercenary_elite', 38, 'object/mobile/shared_dressed_mercenary_elite_nikto_m.iff', 'mercenary_elite', 38),
  (25235, 'mercenary_destroyer', 38, 'object/mobile/shared_dressed_mercenary_destroyer_wee_m.iff', 'mercenary_destroyer', 38),
  (25236, 'mercenary_commander', 40, 'object/mobile/shared_dressed_mercenary_commander_zab_m.iff', 'mercenary_commander', 40),
  (25237, 'mercenary_warlord', 45, 'object/mobile/shared_dressed_mercenary_warlord_hum_m.iff', 'mercenary_warlord', 45),
  (25238, 'crazed_gurk_destroyer', 43, 'object/mobile/shared_gurk.iff', 'crazed_gurk_destroyer', 43),
  (25239, 'kusak_mauler', 22, 'object/mobile/shared_kusak.iff', 'kusak_mauler', 22);
INSERT INTO new_values VALUES
  (25231, 'creature_attack_range', '16'),
  (25231, 'creature_is_roaming', '0'),
  (25231, 'creature_group_assist', '1'),
  (25231, 'Pack', '1'),
  (25232, 'creature_attack_range', '16'),
  (25232, 'creature_is_roaming', '0'),
  (25232, 'creature_group_assist', '1'),
  (25232, 'Pack', '1'),
  (25233, 'creature_attack_range', '16'),
  (25233, 'creature_is_roaming', '0'),
  (25233, 'creature_group_assist', '1'),
  (25233, 'Pack', '1'),
  (25234, 'creature_attack_range', '16'),
  (25234, 'creature_is_roaming', '0'),
  (25234, 'creature_group_assist', '1'),
  (25234, 'Pack', '1'),
  (25235, 'creature_attack_range', '16'),
  (25235, 'creature_is_roaming', '0'),
  (25235, 'creature_group_assist', '1'),
  (25235, 'Pack', '1'),
  (25236, 'creature_attack_range', '16'),
  (25236, 'creature_is_roaming', '0'),
  (25236, 'creature_group_assist', '1'),
  (25236, 'Pack', '1'),
  (25237, 'creature_attack_range', '16'),
  (25237, 'creature_is_roaming', '0'),
  (25237, 'creature_group_assist', '1'),
  (25237, 'Pack', '1'),
  (25238, 'creature_attack_range', '16'),
  (25238, 'creature_is_roaming', '0'),
  (25238, 'creature_group_assist', '1'),
  (25238, 'Pack', '1'),
  (25238, 'creature_is_aggressive', '1'),
  (25239, 'creature_attack_range', '16'),
  (25239, 'creature_is_roaming', '0'),
  (25239, 'creature_group_assist', '1'),
  (25239, 'Pack', '1'),
  (25239, 'creature_is_aggressive', '1');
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

-- things
INSERT IGNORE INTO item_types (id, object_string, stf_name, stf_file, stf_detail_name, stf_detail_file, bazaar_category, equipSlots, equipRestrictions, complete, b_isSitable, container) VALUES
  (9701, 'object/tangible/loot/quest/shared_nym_droid_memory_chip.iff', 'nym_memory_chip', 'item_n', 'nym_memory_chip', 'item_d', 8205, '0', 0, 'No', 0, 0),
  (9702, 'object/tangible/loot/quest/shared_nym_filtered_gas.iff', 'nym_filtered_gas', 'item_n', 'nym_filtered_gas', 'item_d', 8205, '0', 0, 'No', 0, 0),
  (9703, 'object/tangible/loot/quest/shared_nym_hard_drive.iff', 'nym_hard_drive', 'item_n', 'nym_hard_drive', 'item_d', 8205, '0', 0, 'No', 0, 0),
  (9704, 'object/tangible/loot/quest/shared_nym_imggc.iff', 'nym_imggc', 'item_n', 'nym_imggc', 'item_d', 8205, '0', 0, 'No', 0, 0);

INSERT IGNORE INTO item_family_attribute_defaults (item_type_id, attribute_id, family_id, attribute_value, attribute_value_max, attribute_order, attribute_type)
  SELECT v.id, a.id, 9, v.value, '', IF(a.name = 'volume', 3, 5), 0 FROM (
    SELECT 9701 AS id, 'volume' AS name, '1' AS value
    UNION ALL SELECT 9701, 'original_name', '@item_n:nym_memory_chip'
    UNION ALL SELECT 9702, 'volume', '1'
    UNION ALL SELECT 9702, 'original_name', '@item_n:nym_filtered_gas'
    UNION ALL SELECT 9703, 'volume', '1'
    UNION ALL SELECT 9703, 'original_name', '@item_n:nym_hard_drive'
    UNION ALL SELECT 9704, 'volume', '1'
    UNION ALL SELECT 9704, 'original_name', '@item_n:nym_imggc'
  ) v INNER JOIN attributes a ON (a.name = v.name);

INSERT IGNORE INTO conversations (id, description) VALUES
  (2901, 'Nym''s theme park: jinkins'),
  (2902, 'Nym''s theme park: kole'),
  (2903, 'Nym''s theme park: nym'),
  (2904, 'Nym''s theme park: choster'),
  (2905, 'Nym''s theme park: moore'),
  (2906, 'Nym''s theme park: foxx'),
  (2907, 'Nym''s theme park: faulk');

INSERT IGNORE INTO conversation_options (id, customText, stf_file, stf_variable, event, pageLink) VALUES
  (306001, '', 'celebrity/jinkins', 'who_are_you', 0, 2),
  (306002, '', 'celebrity/jinkins', 'tell_me_quest', 304, 3),
  (306003, '', 'celebrity/jinkins', 'who_is_nym', 0, 4),
  (306004, '', 'celebrity/jinkins', 'who_is_kole', 0, 5),
  (306005, '', 'celebrity/jinkins', 'tell_me_quest', 304, 3),
  (306006, '', 'celebrity/jinkins', 'who_is_nym', 0, 4),
  (306007, '', 'celebrity/jinkins', 'who_is_kole', 0, 5),
  (306008, '', 'celebrity/jinkins', 'distress_call', 0, 6),
  (306009, '', 'celebrity/jinkins', 'who_is_kole', 0, 5),
  (306010, '', 'celebrity/jinkins', 'tell_me_quest', 304, 3),
  (306011, '', 'celebrity/jinkins', 'who_is_nym', 0, 4),
  (306012, '', 'celebrity/jinkins', 'tell_me_quest', 304, 3),
  (306013, '', 'celebrity/jinkins', 'droid_memory', 0, 7),
  (306014, '', 'celebrity/jinkins', 'ill_get_memory', 301, 8),
  (306015, '', 'celebrity/jinkins', 'sulfur_lake_pirates', 0, 9),
  (306016, '', 'celebrity/jinkins', 'sulfur_lake_pirates', 0, 9),
  (306017, '', 'celebrity/jinkins', 'anything_else', 0, 12),
  (306018, '', 'celebrity/jinkins', 'whos_the_guy', 0, 10),
  (306019, '', 'celebrity/jinkins', 'ill_get_memory', 301, 8),
  (306020, '', 'celebrity/jinkins', 'ill_see_the_guy', 302, 11),
  (306021, '', 'celebrity/jinkins', 'ill_get_memory', 301, 8),
  (306022, '', 'celebrity/jinkins', 'ill_get_memory', 301, 8),
  (306023, '', 'celebrity/jinkins', 'anything_else', 0, 12),
  (306024, '', 'celebrity/jinkins', 'tell_me_quest', 304, 3),
  (306025, '', 'celebrity/jinkins', 'who_is_nym', 0, 4),
  (306026, '', 'celebrity/jinkins', 'who_is_kole', 0, 5),
  (306027, '', 'celebrity/jinkins', 'tell_me_quest', 304, 3),
  (306028, '', 'celebrity/jinkins', 'who_is_nym', 0, 4),
  (306029, '', 'celebrity/jinkins', 'tell_me_quest', 304, 3),
  (306030, '', 'celebrity/jinkins', 'who_is_kole', 0, 5),
  (306031, '', 'celebrity/jinkins', 'tell_me_quest', 304, 3),
  (306032, '', 'celebrity/jinkins', 'yes', 303, 21),
  (306033, '', 'celebrity/jinkins', 'no', 0, 23),
  (306034, '', 'celebrity/jinkins', 'tell_me_again', 0, 24),
  (306035, '', 'celebrity/jinkins', 'what_now', 0, 25),
  (306036, '', 'celebrity/jinkins', 'see_ya', 0, 26),
  (306037, '', 'celebrity/jinkins', 'sulfur_lake_pirates', 0, 9),
  (306038, '', 'celebrity/jinkins', 'anything_else', 0, 12),
  (306039, '', 'celebrity/jinkins', 'what_now', 0, 25),
  (306040, '', 'celebrity/jinkins', 'see_ya', 0, 26),
  (306041, '', 'celebrity/jinkins', 'what_now', 0, 32),
  (306042, '', 'celebrity/jinkins', 'see_ya', 0, 26),
  (306043, '', 'celebrity/kole', 'who_are_you', 0, 2),
  (306044, '', 'celebrity/kole', 'tell_me_quest', 304, 3),
  (306045, '', 'celebrity/kole', 'tell_me_quest', 304, 3),
  (306046, '', 'celebrity/kole', 'who_is_nym', 0, 4),
  (306047, '', 'celebrity/kole', 'who_is_jinkins', 0, 5),
  (306048, '', 'celebrity/kole', 'dangerous_gas', 0, 6),
  (306049, '', 'celebrity/kole', 'probe_droid', 0, 8),
  (306050, '', 'celebrity/kole', 'ill_get_gas', 301, 13),
  (306051, '', 'celebrity/kole', 'who_is_jinkins', 0, 5),
  (306052, '', 'celebrity/kole', 'tell_me_quest', 304, 3),
  (306053, '', 'celebrity/kole', 'who_is_nym', 0, 4),
  (306054, '', 'celebrity/kole', 'tell_me_quest', 304, 3),
  (306055, '', 'celebrity/kole', 'mining_facility', 0, 7),
  (306056, '', 'celebrity/kole', 'probe_droid', 0, 8),
  (306057, '', 'celebrity/kole', 'ill_get_gas', 301, 13),
  (306058, '', 'celebrity/kole', 'probe_droid', 0, 8),
  (306059, '', 'celebrity/kole', 'ill_get_gas', 301, 13),
  (306060, '', 'celebrity/kole', 'imperial_involvement', 0, 9),
  (306061, '', 'celebrity/kole', 'ill_get_gas', 301, 13),
  (306062, '', 'celebrity/kole', 'resigned_officer', 0, 10),
  (306063, '', 'celebrity/kole', 'ill_see_imperial', 302, 11),
  (306064, '', 'celebrity/kole', 'ill_get_gas', 301, 13),
  (306065, '', 'celebrity/kole', 'ill_see_imperial', 302, 11),
  (306066, '', 'celebrity/kole', 'ill_get_gas', 301, 13),
  (306067, '', 'celebrity/kole', 'ill_get_gas', 301, 13),
  (306068, '', 'celebrity/kole', 'anything_else', 0, 12),
  (306069, '', 'celebrity/kole', 'dangerous_gas', 0, 6),
  (306070, '', 'celebrity/kole', 'probe_droid', 0, 8),
  (306071, '', 'celebrity/kole', 'anything_else', 0, 12),
  (306072, '', 'celebrity/kole', 'who_is_jinkins', 0, 5),
  (306073, '', 'celebrity/kole', 'what_now', 0, 15),
  (306074, '', 'celebrity/kole', 'tell_me_quest', 304, 3),
  (306075, '', 'celebrity/kole', 'who_is_nym', 0, 4),
  (306076, '', 'celebrity/kole', 'who_is_jinkins', 0, 5),
  (306077, '', 'celebrity/kole', 'yes', 303, 21),
  (306078, '', 'celebrity/kole', 'no', 0, 23),
  (306079, '', 'celebrity/kole', 'tell_me_again', 0, 24),
  (306080, '', 'celebrity/kole', 'what_now', 0, 25),
  (306081, '', 'celebrity/kole', 'see_ya', 0, 26),
  (306082, '', 'celebrity/kole', 'dangerous_gas', 0, 6),
  (306083, '', 'celebrity/kole', 'probe_droid', 0, 8),
  (306084, '', 'celebrity/kole', 'anything_else', 0, 12),
  (306085, '', 'celebrity/kole', 'what_now', 0, 31),
  (306086, '', 'celebrity/kole', 'see_ya', 0, 26),
  (306087, '', 'celebrity/nym', 'quienne_esta', 0, 2),
  (306088, '', 'celebrity/nym', 'tell_me_quest', 0, 3),
  (306089, '', 'celebrity/nym', 'tell_me_quest', 0, 3),
  (306090, '', 'celebrity/nym', 'who_is_kole', 0, 4),
  (306091, '', 'celebrity/nym', 'who_is_jinkins', 0, 5),
  (306092, '', 'celebrity/nym', 'jinkins_story', 319, 6),
  (306093, '', 'celebrity/nym', 'koles_story', 320, 7),
  (306094, '', 'celebrity/nym', 'imggcu', 304, 10),
  (306095, '', 'celebrity/nym', 'who_is_jinkins', 0, 5),
  (306096, '', 'celebrity/nym', 'tell_me_quest', 0, 3),
  (306097, '', 'celebrity/nym', 'who_is_kole', 0, 4),
  (306098, '', 'celebrity/nym', 'tell_me_quest', 0, 3),
  (306099, '', 'celebrity/nym', 'ill_see_jinkins', 0, 8),
  (306100, '', 'celebrity/nym', 'koles_story', 320, 7),
  (306101, '', 'celebrity/nym', 'ill_see_kole', 0, 9),
  (306102, '', 'celebrity/nym', 'jinkins_story', 319, 6),
  (306103, '', 'celebrity/nym', 'ill_go_lab', 301, 13),
  (306104, '', 'celebrity/nym', 'imperial_bribe', 0, 11),
  (306105, '', 'celebrity/nym', 'ill_see_officer', 302, 12),
  (306106, '', 'celebrity/nym', 'ill_go_lab', 301, 13),
  (306107, '', 'celebrity/nym', 'ill_go_lab', 301, 13),
  (306108, '', 'celebrity/nym', 'ill_see_jinkins', 319, 8),
  (306109, '', 'celebrity/nym', 'ill_see_kole', 320, 9),
  (306110, '', 'celebrity/nym', 'tell_me_quest', 0, 3),
  (306111, '', 'celebrity/nym', 'who_is_kole', 0, 4),
  (306112, '', 'celebrity/nym', 'who_is_jinkins', 0, 5),
  (306113, '', 'celebrity/nym', 'working_on_it', 0, 22),
  (306114, '', 'celebrity/nym', 'tell_me_again', 0, 23),
  (306115, '', 'celebrity/nym', 'working_on_it', 0, 22),
  (306116, '', 'celebrity/nym', 'tell_me_again', 0, 23),
  (306117, '', 'celebrity/nym', 'imggcu', 0, 24),
  (306118, '', 'celebrity/nym', 'imperial_bribe', 0, 11),
  (306119, '', 'celebrity/nym', 'working_on_it', 0, 22),
  (306120, '', 'celebrity/nym', 'who_is_kole', 0, 31),
  (306121, '', 'celebrity/nym', 'who_is_jinkins', 0, 32),
  (306122, '', 'celebrity/lok_engineer', 'jinkins_sent_me', 0, 3),
  (306123, '', 'celebrity/lok_engineer', 'who_are_you', 0, 2),
  (306124, '', 'celebrity/lok_engineer', 'jinkins_sent_me', 0, 3),
  (306125, '', 'celebrity/lok_engineer', 'talk_pirates', 0, 4),
  (306126, '', 'celebrity/lok_engineer', 'talk_engineer', 0, 6),
  (306127, '', 'celebrity/lok_engineer', 'hate_pirates', 0, 5),
  (306128, '', 'celebrity/lok_engineer', 'talk_engineer', 0, 6),
  (306129, '', 'celebrity/lok_engineer', 'talk_engineer', 0, 6),
  (306130, '', 'celebrity/lok_engineer', 'i_will_help', 0, 11),
  (306131, '', 'celebrity/lok_engineer', 'defenses', 0, 7),
  (306132, '', 'celebrity/lok_engineer', 'i_will_help', 0, 11),
  (306133, '', 'celebrity/lok_engineer', 'color_defense', 0, 8),
  (306134, '', 'celebrity/lok_engineer', 'math_defense', 0, 9),
  (306135, '', 'celebrity/lok_engineer', 'other_defense', 0, 10),
  (306136, '', 'celebrity/lok_engineer', 'math_defense', 0, 9),
  (306137, '', 'celebrity/lok_engineer', 'other_defense', 0, 10),
  (306138, '', 'celebrity/lok_engineer', 'i_will_help', 0, 11),
  (306139, '', 'celebrity/lok_engineer', 'color_defense', 0, 8),
  (306140, '', 'celebrity/lok_engineer', 'other_defense', 0, 10),
  (306141, '', 'celebrity/lok_engineer', 'i_will_help', 0, 11),
  (306142, '', 'celebrity/lok_engineer', 'color_defense', 0, 8),
  (306143, '', 'celebrity/lok_engineer', 'math_defense', 0, 9),
  (306144, '', 'celebrity/lok_engineer', 'i_will_help', 0, 11),
  (306145, '', 'celebrity/lok_engineer', 'ask_about_defenses', 0, 13),
  (306146, '', 'celebrity/lok_engineer', 'who_are_you_2', 0, 14),
  (306147, '', 'celebrity/lok_engineer', 'color_defense', 0, 8),
  (306148, '', 'celebrity/lok_engineer', 'math_defense', 0, 9),
  (306149, '', 'celebrity/lok_engineer', 'other_defense', 0, 10),
  (306150, '', 'celebrity/imperial_bribe', 'who_are_you', 0, 2),
  (306151, '', 'celebrity/imperial_bribe', 'perhaps_bribe', 0, 3),
  (306152, '', 'celebrity/imperial_bribe', 'perhaps_bribe', 0, 3),
  (306153, '', 'celebrity/imperial_bribe', 'end_convo', 0, 15),
  (306154, '', 'celebrity/imperial_bribe', 'give_50', 305, 4),
  (306155, '', 'celebrity/imperial_bribe', 'give_100', 306, 12),
  (306156, '', 'celebrity/imperial_bribe', 'end_convo', 0, 15),
  (306157, '', 'celebrity/imperial_bribe', 'short_base_info', 0, 5),
  (306158, '', 'celebrity/imperial_bribe', 'short_droideka_info', 0, 6),
  (306159, '', 'celebrity/imperial_bribe', 'end_convo', 0, 15),
  (306160, '', 'celebrity/imperial_bribe', 'tell_me_more_base', 0, 7),
  (306161, '', 'celebrity/imperial_bribe', 'short_droideka_info', 0, 6),
  (306162, '', 'celebrity/imperial_bribe', 'end_convo', 0, 15),
  (306163, '', 'celebrity/imperial_bribe', 'tell_me_more_droideka', 0, 8),
  (306164, '', 'celebrity/imperial_bribe', 'short_base_info', 0, 5),
  (306165, '', 'celebrity/imperial_bribe', 'end_convo', 0, 15),
  (306166, '', 'celebrity/imperial_bribe', 'add_100_bribe', 307, 9),
  (306167, '', 'celebrity/imperial_bribe', 'end_convo', 0, 15),
  (306168, '', 'celebrity/imperial_bribe', 'add_100_bribe', 307, 10),
  (306169, '', 'celebrity/imperial_bribe', 'end_convo', 0, 15),
  (306170, '', 'celebrity/imperial_bribe', 'anymore_base', 0, 11),
  (306171, '', 'celebrity/imperial_bribe', 'short_droideka_info', 0, 6),
  (306172, '', 'celebrity/imperial_bribe', 'end_convo', 0, 15),
  (306173, '', 'celebrity/imperial_bribe', 'anymore_droideka', 0, 16),
  (306174, '', 'celebrity/imperial_bribe', 'short_base_info', 0, 5),
  (306175, '', 'celebrity/imperial_bribe', 'end_convo', 0, 15),
  (306176, '', 'celebrity/imperial_bribe', 'short_droideka_info', 0, 6),
  (306177, '', 'celebrity/imperial_bribe', 'end_convo', 0, 15),
  (306178, '', 'celebrity/imperial_bribe', 'tell_me_base', 0, 13),
  (306179, '', 'celebrity/imperial_bribe', 'tell_me_droideka', 0, 14),
  (306180, '', 'celebrity/imperial_bribe', 'end_convo', 0, 15),
  (306181, '', 'celebrity/imperial_bribe', 'tell_me_droideka', 0, 14),
  (306182, '', 'celebrity/imperial_bribe', 'end_convo', 0, 15),
  (306183, '', 'celebrity/imperial_bribe', 'tell_me_base', 0, 13),
  (306184, '', 'celebrity/imperial_bribe', 'end_convo', 0, 15),
  (306185, '', 'celebrity/imperial_bribe', 'short_base_info', 0, 5),
  (306186, '', 'celebrity/imperial_bribe', 'end_convo', 0, 15),
  (306187, '', 'celebrity/lok_gambler', 'play_a_game', 0, 4),
  (306188, '', 'celebrity/lok_gambler', 'tell_me_something', 0, 2),
  (306189, '', 'celebrity/lok_gambler', 'talk_nym', 0, 3),
  (306190, '', 'celebrity/lok_gambler', 'sure', 0, 4),
  (306191, '', 'celebrity/lok_gambler', 'no_games', 0, 6),
  (306192, '', 'celebrity/lok_gambler', 'play_a_game', 0, 4),
  (306193, '', 'celebrity/lok_gambler', 'tell_me_something', 0, 2),
  (306194, '', 'celebrity/lok_gambler', 'what_game', 0, 5),
  (306195, '', 'celebrity/lok_gambler', 'sure_lets_play', 0, 7),
  (306196, '', 'celebrity/lok_gambler', 'no_thanks', 0, 6),
  (306197, '', 'celebrity/lok_gambler', 'game_rules', 0, 22),
  (306198, '', 'celebrity/lok_gambler', 'sure_lets_play', 0, 7),
  (306199, '', 'celebrity/lok_gambler', 'no_games', 0, 6),
  (306200, '', 'celebrity/lok_gambler', 'bet_made_5', 308, 8),
  (306201, '', 'celebrity/lok_gambler', 'bet_made_10', 309, 8),
  (306202, '', 'celebrity/lok_gambler', 'bet_made_50', 310, 8),
  (306203, '', 'celebrity/lok_gambler', 'no_thanks', 0, 6),
  (306204, '', 'celebrity/lok_gambler', 'thermal_detonator', 311, 8),
  (306205, '', 'celebrity/lok_gambler', 'sarlacc', 312, 8),
  (306206, '', 'celebrity/lok_gambler', 'bounty_hunter', 313, 8),
  (306207, '', 'celebrity/lok_gambler', 'play_again', 0, 7),
  (306208, '', 'celebrity/lok_gambler', 'leaving', 0, 23),
  (306209, '', 'celebrity/lok_gambler', 'play_again', 0, 7),
  (306210, '', 'celebrity/lok_gambler', 'leaving', 0, 23),
  (306211, '', 'celebrity/lok_gambler', 'play_again', 0, 7),
  (306212, '', 'celebrity/lok_gambler', 'leaving', 0, 23),
  (306213, '', 'celebrity/lok_gambler', 'play_again', 0, 7),
  (306214, '', 'celebrity/lok_gambler', 'leaving', 0, 23),
  (306215, '', 'celebrity/lok_gambler', 'play_again', 0, 7),
  (306216, '', 'celebrity/lok_gambler', 'leaving', 0, 23),
  (306217, '', 'celebrity/lok_gambler', 'play_again', 0, 7),
  (306218, '', 'celebrity/lok_gambler', 'leaving', 0, 23),
  (306219, '', 'celebrity/lok_gambler', 'play_again', 0, 7),
  (306220, '', 'celebrity/lok_gambler', 'leaving', 0, 23),
  (306221, '', 'celebrity/lok_gambler', 'sure_lets_play', 0, 7),
  (306222, '', 'celebrity/lok_gambler', 'tell_me_more', 0, 17),
  (306223, '', 'celebrity/lok_gambler', 'hard_drive_where', 0, 20),
  (306224, '', 'celebrity/lok_gambler', 'imggcu_where', 0, 21),
  (306225, '', 'celebrity/lok_gambler', 'leaving', 0, 23),
  (306226, '', 'celebrity/lok_gambler', 'other_dangers', 0, 18),
  (306227, '', 'celebrity/lok_gambler', 'hard_drive_where', 0, 20),
  (306228, '', 'celebrity/lok_gambler', 'imggcu_where', 0, 21),
  (306229, '', 'celebrity/lok_gambler', 'leaving', 0, 23),
  (306230, '', 'celebrity/lok_gambler', 'hard_drive_where', 0, 20),
  (306231, '', 'celebrity/lok_gambler', 'imggcu_where', 0, 21),
  (306232, '', 'celebrity/lok_gambler', 'leaving', 0, 23),
  (306233, '', 'celebrity/lok_gambler', 'other_dangers', 0, 18),
  (306234, '', 'celebrity/lok_gambler', 'hard_drive_where', 0, 20),
  (306235, '', 'celebrity/lok_gambler', 'imggcu_where', 0, 21),
  (306236, '', 'celebrity/lok_gambler', 'leaving', 0, 23),
  (306237, '', 'celebrity/lok_gambler', 'imggcu_where', 0, 21),
  (306238, '', 'celebrity/lok_gambler', 'other_dangers', 0, 18),
  (306239, '', 'celebrity/lok_gambler', 'leaving', 0, 23),
  (306240, '', 'celebrity/lok_gambler', 'hard_drive_where', 0, 20),
  (306241, '', 'celebrity/lok_gambler', 'other_dangers', 0, 18),
  (306242, '', 'celebrity/lok_gambler', 'leaving', 0, 23),
  (306243, '', 'celebrity/lok_gambler', 'sure', 0, 7),
  (306244, '', 'celebrity/lok_gambler', 'no_games', 0, 6),
  (306245, '', 'celebrity/lok_hacker', 'helpful', 0, 6),
  (306246, '', 'celebrity/lok_hacker', 'what_are_you_doing', 0, 2),
  (306247, '', 'celebrity/lok_hacker', 'who_are_you', 0, 3),
  (306248, '', 'celebrity/lok_hacker', 'going_away', 0, 5),
  (306249, '', 'celebrity/lok_hacker', 'what_do_you_need', 0, 4),
  (306250, '', 'celebrity/lok_hacker', 'who_are_you', 0, 3),
  (306251, '', 'celebrity/lok_hacker', 'going_away', 0, 5),
  (306252, '', 'celebrity/lok_hacker', 'what_do_you_need', 0, 4),
  (306253, '', 'celebrity/lok_hacker', 'going_away', 0, 5),
  (306254, '', 'celebrity/lok_hacker', 'helpful', 0, 6),
  (306255, '', 'celebrity/lok_hacker', 'going_away', 0, 5),
  (306256, '', 'celebrity/lok_hacker', 'codec', 314, 11),
  (306257, '', 'celebrity/lok_hacker', 'rewire', 315, 12),
  (306258, '', 'celebrity/lok_hacker', 'defender', 316, 13),
  (306259, '', 'celebrity/lok_hacker', 'purple', 318, 17),
  (306260, '', 'celebrity/lok_hacker', 'brown', 318, 17),
  (306261, '', 'celebrity/lok_hacker', 'orange', 317, 14),
  (306262, '', 'celebrity/lok_hacker', 'two_twenty', 318, 18),
  (306263, '', 'celebrity/lok_hacker', 'seven_twenty', 317, 15),
  (306264, '', 'celebrity/lok_hacker', 'nine', 318, 18),
  (306265, '', 'celebrity/lok_hacker', 'bad_joke', 318, 19),
  (306266, '', 'celebrity/lok_hacker', 'wrong_joke', 318, 19),
  (306267, '', 'celebrity/lok_hacker', 'punchline', 317, 16),
  (306268, '', 'celebrity/lok_hacker', 'codec_2', 314, 11),
  (306269, '', 'celebrity/lok_hacker', 'rewire_2', 315, 12),
  (306270, '', 'celebrity/lok_hacker', 'defender_2', 316, 13),
  (306271, '', 'celebrity/lok_hacker', 'codec_2', 314, 11),
  (306272, '', 'celebrity/lok_hacker', 'rewire_2', 315, 12),
  (306273, '', 'celebrity/lok_hacker', 'defender_2', 316, 13),
  (306274, '', 'celebrity/lok_hacker', 'codec_2', 314, 11),
  (306275, '', 'celebrity/lok_hacker', 'rewire_2', 315, 12),
  (306276, '', 'celebrity/lok_hacker', 'defender_2', 316, 13),
  (306277, '', 'celebrity/lok_hacker', 'codec_2', 314, 11),
  (306278, '', 'celebrity/lok_hacker', 'rewire_2', 315, 12),
  (306279, '', 'celebrity/lok_hacker', 'defender_2', 316, 13),
  (306280, '', 'celebrity/lok_hacker', 'codec_2', 314, 11),
  (306281, '', 'celebrity/lok_hacker', 'rewire_2', 315, 12),
  (306282, '', 'celebrity/lok_hacker', 'defender_2', 316, 13),
  (306283, '', 'celebrity/lok_hacker', 'codec_2', 314, 11),
  (306284, '', 'celebrity/lok_hacker', 'rewire_2', 315, 12),
  (306285, '', 'celebrity/lok_hacker', 'defender_2', 316, 13),
  (306286, '', 'celebrity/lok_hacker', 'right', 0, 22);

INSERT IGNORE INTO conversation_option_batches (id, option_id) VALUES
  (306001, 306001),
  (306001, 306002),
  (306001, 306003),
  (306001, 306004),
  (306002, 306005),
  (306002, 306006),
  (306002, 306007),
  (306003, 306008),
  (306004, 306009),
  (306004, 306010),
  (306005, 306011),
  (306005, 306012),
  (306006, 306013),
  (306007, 306014),
  (306007, 306015),
  (306008, 306016),
  (306008, 306017),
  (306009, 306018),
  (306009, 306019),
  (306010, 306020),
  (306010, 306021),
  (306011, 306022),
  (306011, 306023),
  (306012, 306024),
  (306012, 306025),
  (306012, 306026),
  (306013, 306027),
  (306013, 306028),
  (306014, 306029),
  (306014, 306030),
  (306015, 306031),
  (306016, 306032),
  (306016, 306033),
  (306016, 306034),
  (306017, 306035),
  (306017, 306036),
  (306018, 306037),
  (306018, 306038),
  (306019, 306039),
  (306019, 306040),
  (306020, 306041),
  (306020, 306042),
  (306021, 306043),
  (306021, 306044),
  (306022, 306045),
  (306022, 306046),
  (306022, 306047),
  (306023, 306048),
  (306023, 306049),
  (306023, 306050),
  (306024, 306051),
  (306024, 306052),
  (306025, 306053),
  (306025, 306054),
  (306026, 306055),
  (306026, 306056),
  (306026, 306057),
  (306027, 306058),
  (306027, 306059),
  (306028, 306060),
  (306028, 306061),
  (306029, 306062),
  (306029, 306063),
  (306029, 306064),
  (306030, 306065),
  (306030, 306066),
  (306031, 306067),
  (306031, 306068),
  (306032, 306069),
  (306032, 306070),
  (306032, 306071),
  (306033, 306072),
  (306033, 306073),
  (306034, 306074),
  (306034, 306075),
  (306034, 306076),
  (306035, 306077),
  (306035, 306078),
  (306035, 306079),
  (306036, 306080),
  (306036, 306081),
  (306037, 306082),
  (306037, 306083),
  (306037, 306084),
  (306038, 306085),
  (306038, 306086),
  (306039, 306087),
  (306039, 306088),
  (306040, 306089),
  (306040, 306090),
  (306040, 306091),
  (306041, 306092),
  (306041, 306093),
  (306041, 306094),
  (306042, 306095),
  (306042, 306096),
  (306043, 306097),
  (306043, 306098),
  (306044, 306099),
  (306044, 306100),
  (306045, 306101),
  (306045, 306102),
  (306046, 306103),
  (306046, 306104),
  (306047, 306105),
  (306047, 306106),
  (306048, 306107),
  (306049, 306108),
  (306049, 306109),
  (306050, 306110),
  (306050, 306111),
  (306050, 306112),
  (306051, 306113),
  (306051, 306114),
  (306052, 306115),
  (306052, 306116),
  (306053, 306117),
  (306054, 306118),
  (306054, 306119),
  (306055, 306120),
  (306055, 306121),
  (306056, 306122),
  (306056, 306123),
  (306057, 306124),
  (306058, 306125),
  (306058, 306126),
  (306059, 306127),
  (306059, 306128),
  (306060, 306129),
  (306060, 306130),
  (306061, 306131),
  (306061, 306132),
  (306062, 306133),
  (306062, 306134),
  (306062, 306135),
  (306063, 306136),
  (306063, 306137),
  (306063, 306138),
  (306064, 306139),
  (306064, 306140),
  (306064, 306141),
  (306065, 306142),
  (306065, 306143),
  (306065, 306144),
  (306066, 306145),
  (306066, 306146),
  (306067, 306147),
  (306067, 306148),
  (306067, 306149),
  (306068, 306150),
  (306068, 306151),
  (306069, 306152),
  (306069, 306153),
  (306070, 306154),
  (306070, 306155),
  (306070, 306156),
  (306071, 306157),
  (306071, 306158),
  (306071, 306159),
  (306072, 306160),
  (306072, 306161),
  (306072, 306162),
  (306073, 306163),
  (306073, 306164),
  (306073, 306165),
  (306074, 306166),
  (306074, 306167),
  (306075, 306168),
  (306075, 306169),
  (306076, 306170),
  (306076, 306171),
  (306076, 306172),
  (306077, 306173),
  (306077, 306174),
  (306077, 306175),
  (306078, 306176),
  (306078, 306177),
  (306079, 306178),
  (306079, 306179),
  (306079, 306180),
  (306080, 306181),
  (306080, 306182),
  (306081, 306183),
  (306081, 306184),
  (306082, 306185),
  (306082, 306186),
  (306083, 306187),
  (306083, 306188),
  (306083, 306189),
  (306084, 306190),
  (306084, 306191),
  (306085, 306192),
  (306085, 306193),
  (306086, 306194),
  (306086, 306195),
  (306086, 306196),
  (306087, 306197),
  (306087, 306198),
  (306087, 306199),
  (306088, 306200),
  (306088, 306201),
  (306088, 306202),
  (306088, 306203),
  (306089, 306204),
  (306089, 306205),
  (306089, 306206),
  (306090, 306207),
  (306090, 306208),
  (306091, 306209),
  (306091, 306210),
  (306092, 306211),
  (306092, 306212),
  (306093, 306213),
  (306093, 306214),
  (306094, 306215),
  (306094, 306216),
  (306095, 306217),
  (306095, 306218),
  (306096, 306219),
  (306096, 306220),
  (306097, 306221),
  (306097, 306222),
  (306097, 306223),
  (306097, 306224),
  (306097, 306225),
  (306098, 306226),
  (306098, 306227),
  (306098, 306228),
  (306098, 306229),
  (306099, 306230),
  (306099, 306231),
  (306099, 306232),
  (306100, 306233),
  (306100, 306234),
  (306100, 306235),
  (306100, 306236),
  (306101, 306237),
  (306101, 306238),
  (306101, 306239),
  (306102, 306240),
  (306102, 306241),
  (306102, 306242),
  (306103, 306243),
  (306103, 306244),
  (306104, 306245),
  (306104, 306246),
  (306104, 306247),
  (306104, 306248),
  (306105, 306249),
  (306105, 306250),
  (306105, 306251),
  (306106, 306252),
  (306106, 306253),
  (306107, 306254),
  (306107, 306255),
  (306108, 306256),
  (306108, 306257),
  (306108, 306258),
  (306109, 306259),
  (306109, 306260),
  (306109, 306261),
  (306110, 306262),
  (306110, 306263),
  (306110, 306264),
  (306111, 306265),
  (306111, 306266),
  (306111, 306267),
  (306112, 306268),
  (306112, 306269),
  (306112, 306270),
  (306113, 306271),
  (306113, 306272),
  (306113, 306273),
  (306114, 306274),
  (306114, 306275),
  (306114, 306276),
  (306115, 306277),
  (306115, 306278),
  (306115, 306279),
  (306116, 306280),
  (306116, 306281),
  (306116, 306282),
  (306117, 306283),
  (306117, 306284),
  (306117, 306285),
  (306118, 306286);

INSERT IGNORE INTO conversation_pages (conversation_id, page, customText, stfFile, stfVariable, option_batch, animation) VALUES
  (2901, 1, '', 'celebrity/jinkins', 'first_time_hello', 306001, 0),
  (2901, 2, '', 'celebrity/jinkins', 'i_am_jinkins', 306002, 0),
  (2901, 3, '', 'celebrity/jinkins', 'quest_info', 306003, 0),
  (2901, 4, '', 'celebrity/jinkins', 'nym_is_boss', 306004, 0),
  (2901, 5, '', 'celebrity/jinkins', 'kole_is_friend', 306005, 0),
  (2901, 6, '', 'celebrity/jinkins', 'crashed_ship', 306006, 0),
  (2901, 7, '', 'celebrity/jinkins', 'imperial_info', 306007, 0),
  (2901, 8, '', 'celebrity/jinkins', 'heres_droid_memory', 306008, 0),
  (2901, 9, '', 'celebrity/jinkins', 'pirate_info', 306009, 0),
  (2901, 10, '', 'celebrity/jinkins', 'deals_with_pirates', 306010, 0),
  (2901, 11, '', 'celebrity/jinkins', 'heres_the_guy', 306011, 0),
  (2901, 12, '', 'celebrity/jinkins', 'you_know_all', 0, 0),
  (2901, 13, '', 'celebrity/jinkins', 'hello_again', 306012, 0),
  (2901, 14, '', 'celebrity/jinkins', 'hello_kole', 306013, 0),
  (2901, 15, '', 'celebrity/jinkins', 'hello_nym', 306014, 0),
  (2901, 16, '', 'celebrity/jinkins', 'hello_all', 306015, 0),
  (2901, 20, '', 'celebrity/jinkins', 'you_got_memory', 306016, 0),
  (2901, 21, '', 'celebrity/jinkins', 'gave_brain', 306017, 0),
  (2901, 22, '', 'celebrity/jinkins', 'whats_this', 0, 0),
  (2901, 23, '', 'celebrity/jinkins', 'get_back_to_work', 0, 0),
  (2901, 24, '', 'celebrity/jinkins', 'quest_info_again', 306018, 0),
  (2901, 25, '', 'celebrity/jinkins', 'talk_to_kole', 0, 0),
  (2901, 26, '', 'celebrity/jinkins', 'good_bye', 0, 0),
  (2901, 30, '', 'celebrity/jinkins', 'good_work', 306019, 0),
  (2901, 31, '', 'celebrity/jinkins', 'good_work', 306020, 0),
  (2901, 32, '', 'celebrity/jinkins', 'talk_to_nym', 0, 0),
  (2902, 1, '', 'celebrity/kole', 'first_time_hello', 306021, 0),
  (2902, 2, '', 'celebrity/kole', 'im_kole', 306022, 0),
  (2902, 3, '', 'celebrity/kole', 'quest_info', 306023, 0),
  (2902, 4, '', 'celebrity/kole', 'nym_is_chief', 306024, 0),
  (2902, 5, '', 'celebrity/kole', 'jinkins_is_friend', 306025, 0),
  (2902, 6, '', 'celebrity/kole', 'miners', 306026, 0),
  (2902, 7, '', 'celebrity/kole', 'gas_info', 306027, 0),
  (2902, 8, '', 'celebrity/kole', 'droid_info', 306028, 0),
  (2902, 9, '', 'celebrity/kole', 'imperial_stuff', 306029, 0),
  (2902, 10, '', 'celebrity/kole', 'officer_info', 306030, 0),
  (2902, 11, '', 'celebrity/kole', 'here_is_imperial', 306031, 0),
  (2902, 12, '', 'celebrity/kole', 'not_really', 0, 0),
  (2902, 13, '', 'celebrity/kole', 'here_is_gas', 306032, 0),
  (2902, 14, '', 'celebrity/kole', 'quest_tease', 306033, 0),
  (2902, 15, '', 'celebrity/kole', 'talk_to_jinkins', 0, 0),
  (2902, 16, '', 'celebrity/kole', 'hello_again', 306034, 0),
  (2902, 20, '', 'celebrity/kole', 'bring_gas', 306035, 0),
  (2902, 21, '', 'celebrity/kole', 'gave_gas', 306036, 0),
  (2902, 22, '', 'celebrity/kole', 'whats_this', 0, 0),
  (2902, 23, '', 'celebrity/kole', 'get_back_to_work', 0, 0),
  (2902, 24, '', 'celebrity/kole', 'quest_info_again', 306037, 0),
  (2902, 25, '', 'celebrity/kole', 'talk_to_nym', 0, 0),
  (2902, 26, '', 'celebrity/kole', 'good_bye', 0, 0),
  (2902, 30, '', 'celebrity/kole', 'good_work', 306038, 0),
  (2902, 31, '', 'celebrity/kole', 'youre_done', 0, 0),
  (2903, 1, '', 'celebrity/nym', 'first_time_hello', 306039, 0),
  (2903, 2, '', 'celebrity/nym', 'yo_es_nym', 306040, 0),
  (2903, 3, '', 'celebrity/nym', 'quest_info', 306041, 0),
  (2903, 4, '', 'celebrity/nym', 'kole_is', 306042, 0),
  (2903, 5, '', 'celebrity/nym', 'jinkins_is', 306043, 0),
  (2903, 6, '', 'celebrity/nym', 'jinkins_quest_info', 306044, 0),
  (2903, 7, '', 'celebrity/nym', 'kole_quest_info', 306045, 0),
  (2903, 8, '', 'celebrity/nym', 'something_funny_jinkins', 0, 0),
  (2903, 9, '', 'celebrity/nym', 'something_funny_kole', 0, 0),
  (2903, 10, '', 'celebrity/nym', 'lab_info', 306046, 0),
  (2903, 11, '', 'celebrity/nym', 'retired_officer', 306047, 0),
  (2903, 12, '', 'celebrity/nym', 'go_to_officer', 306048, 0),
  (2903, 13, '', 'celebrity/nym', 'go_lab', 0, 0),
  (2903, 14, '', 'celebrity/nym', 'help_others', 306049, 0),
  (2903, 15, '', 'celebrity/nym', 'hello_again', 306050, 0),
  (2903, 20, '', 'celebrity/nym', 'wheres_drive', 306051, 0),
  (2903, 21, '', 'celebrity/nym', 'wheres_imggcu', 306052, 0),
  (2903, 22, '', 'celebrity/nym', 'get_to_it_chief', 0, 0),
  (2903, 23, '', 'celebrity/nym', 'quest_info_again', 306053, 0),
  (2903, 24, '', 'celebrity/nym', 'lab_info', 306054, 0),
  (2903, 25, '', 'celebrity/nym', 'now_drive', 0, 0),
  (2903, 26, '', 'celebrity/nym', 'now_imggcu', 0, 0),
  (2903, 27, '', 'celebrity/nym', 'your_the_best', 0, 0),
  (2903, 30, '', 'celebrity/nym', 'youre_done', 306055, 0),
  (2903, 31, '', 'celebrity/nym', 'kole_is', 0, 0),
  (2903, 32, '', 'celebrity/nym', 'jinkins_is', 0, 0),
  (2904, 1, '', 'celebrity/lok_engineer', 'hello', 306056, 0),
  (2904, 2, '', 'celebrity/lok_engineer', 'just_a_guy', 306057, 0),
  (2904, 3, '', 'celebrity/lok_engineer', 'i_know_jinkins', 306058, 0),
  (2904, 4, '', 'celebrity/lok_engineer', 'sulfur_lake_pirates', 306059, 0),
  (2904, 5, '', 'celebrity/lok_engineer', 'pirates_fired', 306060, 0),
  (2904, 6, '', 'celebrity/lok_engineer', 'security_system', 306061, 0),
  (2904, 7, '', 'celebrity/lok_engineer', 'which_defense', 306062, 0),
  (2904, 8, '', 'celebrity/lok_engineer', 'pirate_artist', 306063, 0),
  (2904, 9, '', 'celebrity/lok_engineer', 'sequential_numbers', 306064, 0),
  (2904, 10, '', 'celebrity/lok_engineer', 'pirate_joker', 306065, 0),
  (2904, 11, '', 'celebrity/lok_engineer', 'good_luck', 0, 0),
  (2904, 12, '', 'celebrity/lok_engineer', 'more_questions', 306066, 0),
  (2904, 13, '', 'celebrity/lok_engineer', 'which_defense_2', 306067, 0),
  (2904, 14, '', 'celebrity/lok_engineer', 'go_away_dude', 0, 0),
  (2905, 1, '', 'celebrity/imperial_bribe', 'leave_me_alone', 306068, 0),
  (2905, 2, '', 'celebrity/imperial_bribe', 'nunya', 306069, 0),
  (2905, 3, '', 'celebrity/imperial_bribe', 'what_you_got', 306070, 0),
  (2905, 4, '', 'celebrity/imperial_bribe', 'medium_info', 306071, 0),
  (2905, 5, '', 'celebrity/imperial_bribe', 'short_base_story', 306072, 0),
  (2905, 6, '', 'celebrity/imperial_bribe', 'short_droideka_story', 306073, 0),
  (2905, 7, '', 'celebrity/imperial_bribe', 'need_more_money', 306074, 0),
  (2905, 8, '', 'celebrity/imperial_bribe', 'need_more_cash', 306075, 0),
  (2905, 9, '', 'celebrity/imperial_bribe', 'end_base_info', 306076, 0),
  (2905, 10, '', 'celebrity/imperial_bribe', 'end_droideka_info', 306077, 0),
  (2905, 11, '', 'celebrity/imperial_bribe', 'no_more_base', 306078, 0),
  (2905, 12, '', 'celebrity/imperial_bribe', 'the_good_stuff', 306079, 0),
  (2905, 13, '', 'celebrity/imperial_bribe', 'base_story_long', 306080, 0),
  (2905, 14, '', 'celebrity/imperial_bribe', 'droideka_story_long', 306081, 0),
  (2905, 15, '', 'celebrity/imperial_bribe', 'thats_all', 0, 0),
  (2905, 16, '', 'celebrity/imperial_bribe', 'no_more_droideka', 306082, 0),
  (2905, 17, '', 'celebrity/imperial_bribe', 'you_got_nothing', 0, 0),
  (2906, 1, '', 'celebrity/lok_gambler', 'nym_sent_you', 306083, 0),
  (2906, 2, '', 'celebrity/lok_gambler', 'games_first', 306084, 0),
  (2906, 3, '', 'celebrity/lok_gambler', 'nym_rules', 306085, 0),
  (2906, 4, '', 'celebrity/lok_gambler', 'play_game', 306086, 0),
  (2906, 5, '', 'celebrity/lok_gambler', 'explain_game', 306087, 0),
  (2906, 6, '', 'celebrity/lok_gambler', 'too_bad', 0, 0),
  (2906, 7, '', 'celebrity/lok_gambler', 'bet_how_much', 306088, 0),
  (2906, 8, '', 'celebrity/lok_gambler', 'begin_game', 306089, 0),
  (2906, 9, '', 'celebrity/lok_gambler', 'tie', 306090, 0),
  (2906, 10, '', 'celebrity/lok_gambler', 'you_win_td', 306091, 0),
  (2906, 11, '', 'celebrity/lok_gambler', 'you_win_s', 306092, 0),
  (2906, 12, '', 'celebrity/lok_gambler', 'you_win_bh', 306093, 0),
  (2906, 13, '', 'celebrity/lok_gambler', 'you_lose_td', 306094, 0),
  (2906, 14, '', 'celebrity/lok_gambler', 'you_lose_s', 306095, 0),
  (2906, 15, '', 'celebrity/lok_gambler', 'you_lose_bh', 306096, 0),
  (2906, 16, '', 'celebrity/lok_gambler', 'begin_game_five_wins', 306097, 0),
  (2906, 17, '', 'celebrity/lok_gambler', 'lab_stuff', 306098, 0),
  (2906, 18, '', 'celebrity/lok_gambler', 'other_dangers_info', 306099, 0),
  (2906, 19, '', 'celebrity/lok_gambler', 'lab_info', 306100, 0),
  (2906, 20, '', 'celebrity/lok_gambler', 'hard_drive_loc', 306101, 0),
  (2906, 21, '', 'celebrity/lok_gambler', 'imggcu_loc', 306102, 0),
  (2906, 22, '', 'celebrity/lok_gambler', 'explain_rules', 306103, 0),
  (2906, 23, '', 'celebrity/lok_gambler', 'good_luck', 0, 0),
  (2907, 1, '', 'celebrity/lok_hacker', 'help_me_hack', 306104, 0),
  (2907, 2, '', 'celebrity/lok_hacker', 'hacking', 306105, 0),
  (2907, 3, '', 'celebrity/lok_hacker', 'faulk', 306106, 0),
  (2907, 4, '', 'celebrity/lok_hacker', 'cant_solve', 306107, 0),
  (2907, 5, '', 'celebrity/lok_hacker', 'jerk', 0, 0),
  (2907, 6, '', 'celebrity/lok_hacker', 'explain', 306108, 0),
  (2907, 11, '', 'celebrity/lok_hacker', 'color_codes', 306109, 0),
  (2907, 12, '', 'celebrity/lok_hacker', 'math_problem', 306110, 0),
  (2907, 13, '', 'celebrity/lok_hacker', 'joke', 306111, 0),
  (2907, 14, '', 'celebrity/lok_hacker', 'right_color', 306112, 0),
  (2907, 15, '', 'celebrity/lok_hacker', 'right_answer', 306113, 0),
  (2907, 16, '', 'celebrity/lok_hacker', 'right_joke', 306114, 0),
  (2907, 17, '', 'celebrity/lok_hacker', 'wrong_color', 306115, 0),
  (2907, 18, '', 'celebrity/lok_hacker', 'wrong_answer', 306116, 0),
  (2907, 19, '', 'celebrity/lok_hacker', 'not_funny', 306117, 0),
  (2907, 20, '', 'celebrity/lok_hacker', 'success', 0, 0),
  (2907, 21, '', 'celebrity/lok_hacker', 'doors_open', 306118, 0),
  (2907, 22, '', 'celebrity/lok_hacker', 'go_man_go', 0, 0);

-- those who stand there already have something to say now; the hermit is a Twi'lek (picture in the game's wiki)
UPDATE persistent_npcs SET family = 13 WHERE id IN (47513083209, 47513083211, 47513083213, 47513083279, 47513083251);
UPDATE persistent_npcs SET type = 'object/mobile/shared_dressed_commoner_old_twilek_male_01.iff' WHERE id = 47513083279;

INSERT IGNORE INTO persistent_npc_attributes (npc_id, attribute_id, value, `order`)
  SELECT v.id, a.id, v.value, 0 FROM (
    SELECT 47513083209 AS id, 'base_conversation' AS name, '2903' AS value
    UNION ALL SELECT 47513083209, 'quest_sign', '1'
    UNION ALL SELECT 47513083211, 'base_conversation', '2902'
    UNION ALL SELECT 47513083211, 'quest_sign', '1'
    UNION ALL SELECT 47513083213, 'base_conversation', '2901'
    UNION ALL SELECT 47513083213, 'quest_sign', '1'
    UNION ALL SELECT 47513083279, 'base_conversation', '2904'
    UNION ALL SELECT 47513083251, 'base_conversation', '2905'
  ) v INNER JOIN attributes a ON (a.name = v.name);

-- how far one is, and what Nym pays
INSERT IGNORE INTO quest_definitions (quest_id, name, repeatable, wait_seconds) VALUES
  (12841, 'nym_theme_park', 0, 0);

INSERT IGNORE INTO quest_rewards (quest_id, step, place, kind, what, item_family, item_type, amount, one_of, chosen) VALUES
  (12841, 8, 0, 'item', '', 10, (SELECT MIN(id) FROM item_types WHERE object_string = 'object/weapon/ranged/carbine/shared_carbine_nym_slugthrower.iff'), 1, 0, 0),
  (12841, 8, 1, 'badge', 'bdg_thm_park_nym_badge', 0, 0, 1, 0, 0);

-- who stands where: reconstructed
-- the old keys of these tables point to tables that nothing fills any more (docs/SPAWNS.md)
SET @park_checks = @@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS = 0;

INSERT IGNORE INTO creature_groups (id, creature_group_id, creature_id) VALUES
  (30201, 30201, 25204),
  (30202, 30201, 25205),
  (30203, 30202, 25204),
  (30204, 30202, 25205),
  (30205, 30202, 25206),
  (30206, 30203, 25204),
  (30207, 30203, 25205),
  (30208, 30203, 25207),
  (30209, 30204, 25204),
  (30210, 30204, 25205),
  (30211, 30204, 25206),
  (30212, 30205, 25209),
  (30213, 30206, 25208),
  (30214, 30206, 25207),
  (30215, 30207, 25208),
  (30216, 30207, 25204),
  (30217, 30207, 25205),
  (30218, 30208, 25208),
  (30219, 30208, 25204),
  (30220, 30208, 25205),
  (30221, 30208, 25207),
  (30222, 30209, 25204),
  (30223, 30209, 25205),
  (30224, 30209, 25206),
  (30225, 30209, 25207),
  (30226, 30210, 25208),
  (30227, 30210, 25204),
  (30228, 30210, 25205),
  (30229, 30211, 25204),
  (30230, 30211, 25205),
  (30231, 30212, 25206),
  (30232, 30212, 25207),
  (30233, 30213, 25210),
  (30234, 30213, 25211),
  (30235, 30213, 25212),
  (30236, 30214, 25210),
  (30237, 30214, 25211),
  (30238, 30214, 25212),
  (30239, 30215, 25213),
  (30240, 30216, 25213),
  (30241, 30216, 25210),
  (30242, 30216, 25211),
  (30243, 30216, 25212),
  (30244, 30217, 25214),
  (30245, 30218, 25215),
  (30246, 30218, 25216),
  (30247, 30219, 25231),
  (30248, 30219, 25232),
  (30249, 30219, 25233),
  (30250, 30220, 25234),
  (30251, 30220, 25235),
  (30252, 30220, 25231),
  (30253, 30220, 25232),
  (30254, 30220, 25233),
  (30255, 30221, 25215),
  (30256, 30221, 25216),
  (30257, 30222, 25236),
  (30258, 30222, 25215),
  (30259, 30222, 25216),
  (30260, 30223, 25236),
  (30261, 30224, 25238),
  (30262, 30224, 25239),
  (30263, 30225, 25231),
  (30264, 30225, 25232),
  (30265, 30225, 25233),
  (30266, 30225, 25234),
  (30267, 30225, 25235),
  (30268, 30226, 25234),
  (30269, 30226, 25235),
  (30270, 30227, 25237);

INSERT IGNORE INTO lair_templates (id, lair_object_string, stf_name, stf_file, stf_detail_name, stf_detail_file) VALUES
  (30201, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30202, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30203, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30204, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30205, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30206, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30207, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30208, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30209, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30210, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30211, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30212, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30213, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30214, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30215, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30216, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30217, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30218, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30219, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30220, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30221, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30222, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30223, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30224, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30225, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30226, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30227, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30228, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30229, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30230, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30231, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30232, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30233, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30234, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30235, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30236, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30237, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30238, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30239, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30240, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30241, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30242, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30243, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30244, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30245, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30246, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30247, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30248, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30249, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30250, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30251, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30252, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30253, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30254, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30255, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30256, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30257, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30258, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30259, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30260, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30261, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30262, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30263, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30264, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30265, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30266, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30267, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30268, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', '');

INSERT IGNORE INTO lairs (id, creature_spawn_region, family, faction, lair_template, creature_group, count, spawn_x, spawn_y, spawn_z, spawn_dir_Y, spawn_dir_W) VALUES
  (30201, 806, 9, 1, 30201, 30201, 1, -1.3, -21.3, -15.6, 1, 0),
  (30202, 806, 9, 1, 30202, 30202, 1, -41.7, -34.4, -11.6, 1, 0),
  (30203, 806, 9, 1, 30203, 30203, 1, -49.1, -30.1, -42.9, 1, 0),
  (30204, 806, 9, 1, 30204, 30204, 1, -80.7, -47.2, -67.4, 1, 0),
  (30205, 806, 9, 1, 30205, 30205, 1, -72.7, -30.3, -43.4, 1, 0),
  (30206, 806, 9, 1, 30206, 30204, 1, -96.5, -70.6, -107.3, 1, 0),
  (30207, 806, 9, 1, 30207, 30205, 1, -77.5, -71.5, -107.3, 1, 0),
  (30208, 806, 9, 1, 30208, 30202, 1, -46.3, -69.2, -116.0, 1, 0),
  (30209, 806, 9, 1, 30209, 30206, 1, -78.3, -67.4, -134.0, 1, 0),
  (30210, 806, 9, 1, 30210, 30202, 1, -84.7, -65.5, -196.1, 1, 0),
  (30211, 806, 9, 1, 30211, 30207, 1, -84.7, -66.4, -174.1, 1, 0),
  (30212, 806, 9, 1, 30212, 30208, 1, -64.5, -66.2, -235.4, 1, 0),
  (30213, 806, 9, 1, 30213, 30203, 1, -70.9, -46.7, -31.7, 1, 0),
  (30214, 806, 9, 1, 30214, 30204, 1, -143.1, -49.7, -63.4, 1, 0),
  (30215, 806, 9, 1, 30215, 30201, 1, -168.3, -50.1, -44.4, 1, 0),
  (30216, 806, 9, 1, 30216, 30209, 1, -174.7, -49.7, -89.2, 1, 0),
  (30217, 806, 9, 1, 30217, 30201, 1, -142.9, -53.8, -89.4, 1, 0),
  (30218, 806, 9, 1, 30218, 30210, 1, -145.3, -53.9, -119.1, 1, 0),
  (30219, 806, 9, 1, 30219, 30203, 1, -81.5, -57.8, -41.7, 1, 0),
  (30220, 806, 9, 1, 30220, 30204, 1, -120.6, -57.9, -30.0, 1, 0),
  (30221, 806, 9, 1, 30221, 30201, 1, -134.9, -57.6, -24.4, 1, 0),
  (30222, 806, 9, 1, 30222, 30211, 1, 16.4, -21.6, -21.4, 1, 0),
  (30223, 806, 9, 1, 30223, 30202, 1, -15.6, -35.0, -73.0, 1, 0),
  (30224, 806, 9, 1, 30224, 30211, 1, -30.9, -38.6, -80.4, 1, 0),
  (30225, 806, 9, 1, 30225, 30204, 1, -58.6, -51.8, -112.0, 1, 0),
  (30226, 806, 9, 1, 30226, 30201, 1, -43.6, -46.3, -98.0, 1, 0),
  (30227, 806, 9, 1, 30227, 30203, 1, -105.9, -67.0, -135.3, 1, 0),
  (30228, 806, 9, 1, 30228, 30202, 1, -15.5, -67.8, -112.1, 1, 0),
  (30229, 806, 9, 1, 30229, 30205, 1, 0.5, -67.9, -88.1, 1, 0),
  (30230, 806, 9, 1, 30230, 30210, 1, 24.5, -67.0, -75.7, 1, 0),
  (30231, 806, 9, 1, 30231, 30212, 1, 25.5, -68.1, -96.7, 1, 0),
  (30232, 806, 9, 1, 30232, 30213, 1, 0.2, -13.3, -6.5, 1, 0),
  (30233, 806, 9, 1, 30233, 30213, 1, -9.6, -31.1, -30.8, 1, 0),
  (30234, 806, 9, 1, 30234, 30214, 1, -12.7, -40.7, -79.5, 1, 0),
  (30235, 806, 9, 1, 30235, 30215, 1, -9.7, -40.3, -58.5, 1, 0),
  (30236, 806, 9, 1, 30236, 30214, 1, 20.0, -46.1, -103.6, 1, 0),
  (30237, 806, 9, 1, 30237, 30213, 1, 35.0, -45.7, -60.6, 1, 0),
  (30238, 806, 9, 1, 30238, 30214, 1, -9.4, -45.5, -146.3, 1, 0),
  (30239, 806, 9, 1, 30239, 30214, 1, -1.4, -44.6, -127.3, 1, 0),
  (30240, 806, 9, 1, 30240, 30213, 1, -28.0, -65.0, -180.8, 1, 0),
  (30241, 806, 9, 1, 30241, 30214, 1, -22.0, -63.6, -257.0, 1, 0),
  (30242, 806, 9, 1, 30242, 30213, 1, -20.0, -64.5, -221.0, 1, 0),
  (30243, 806, 9, 1, 30243, 30214, 1, -123.5, -69.9, -187.3, 1, 0),
  (30244, 806, 9, 1, 30244, 30216, 1, -123.5, -70.0, -149.3, 1, 0),
  (30245, 806, 9, 1, 30245, 30213, 1, -76.0, -68.8, -101.8, 1, 0),
  (30246, 806, 9, 1, 30246, 30214, 1, -56.3, -91.2, -149.2, 1, 0),
  (30247, 806, 9, 1, 30247, 30214, 1, -101.4, -100.3, -120.5, 1, 0),
  (30248, 806, 9, 1, 30248, 30215, 1, -85.4, -101.0, -107.5, 1, 0),
  (30249, 806, 9, 1, 30249, 30217, 1, -3.8, 0.2, 0.0, 1, 0),
  (30250, 806, 9, 1, 30250, 30218, 1, -16.0, -12.0, 43.5, 1, 0),
  (30251, 806, 9, 1, 30251, 30219, 1, 0.0, -12.0, 28.5, 1, 0),
  (30252, 806, 9, 1, 30252, 30220, 1, 0.0, -12.0, 56.5, 1, 0),
  (30253, 806, 9, 1, 30253, 30220, 1, -73.7, -20.0, 27.5, 1, 0),
  (30254, 806, 9, 1, 30254, 30221, 1, -73.7, -20.0, 57.5, 1, 0),
  (30255, 806, 9, 1, 30255, 30215, 1, -54.7, -20.0, 65.5, 1, 0),
  (30256, 806, 9, 1, 30256, 30219, 1, -74.7, -20.0, 11.8, 1, 0),
  (30257, 806, 9, 1, 30257, 30222, 1, -74.7, -20.0, 79.5, 1, 0),
  (30258, 806, 9, 1, 30258, 30220, 1, 34.2, -12.0, 46.5, 1, 0),
  (30259, 806, 9, 1, 30259, 30223, 1, 47.0, -12.0, 81.5, 1, 0),
  (30260, 806, 9, 1, 30260, 30224, 1, 47.0, -12.0, 57.5, 1, 0),
  (30261, 806, 9, 1, 30261, 30225, 1, 15.3, -20.0, 121.5, 1, 0),
  (30262, 806, 9, 1, 30262, 30218, 1, 17.3, -20.0, 142.5, 1, 0),
  (30263, 806, 9, 1, 30263, 30215, 1, 33.3, -20.0, 131.5, 1, 0),
  (30264, 806, 9, 1, 30264, 30225, 1, 20.0, -12.0, -0.2, 1, 0),
  (30265, 806, 9, 1, 30265, 30219, 1, -20.0, -20.0, -0.2, 1, 0),
  (30266, 806, 9, 1, 30266, 30226, 1, -30.8, -20.0, 17.5, 1, 0),
  (30267, 806, 9, 1, 30267, 30220, 1, -34.7, -20.0, 99.5, 1, 0),
  (30268, 806, 9, 1, 30268, 30227, 1, -34.7, -20.0, 118.5, 1, 0);

INSERT IGNORE INTO lair_attributes (id, lair_id, attribute_id, value, `order`)
  SELECT v.line, v.lair, a.id, v.value, 0 FROM (
    SELECT 205001 AS line, 30201 AS lair, 'lair_cell' AS name, '5126309' AS value
    UNION ALL SELECT 205002, 30201, 'lair_slot_positions', '-1.3,-21.3,-15.6;1.0,-20.4,-14.9'
    UNION ALL SELECT 205003, 30201, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 205004, 30201, 'lair_fix_position', '1'
    UNION ALL SELECT 205005, 30201, 'lair_invisible', '1'
    UNION ALL SELECT 205006, 30201, 'lair_wave_size', '2'
    UNION ALL SELECT 205007, 30201, 'lair_passive_waves', '3'
    UNION ALL SELECT 205008, 30201, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 205009, 30201, 'lair_creatures_respawn_delay', '300000'
    UNION ALL SELECT 205010, 30201, 'creature_xp', '0'
    UNION ALL SELECT 205011, 30201, 'creature_health', '1000'
    UNION ALL SELECT 205012, 30201, 'creature_strength', '1000'
    UNION ALL SELECT 205013, 30201, 'creature_constitution', '1000'
    UNION ALL SELECT 205014, 30202, 'lair_cell', '5126310'
    UNION ALL SELECT 205015, 30202, 'lair_slot_positions', '-41.7,-34.4,-11.6;-39.4,-33.5,-10.9;-41.2,-34.7,-9.3'
    UNION ALL SELECT 205016, 30202, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 205017, 30202, 'lair_fix_position', '1'
    UNION ALL SELECT 205018, 30202, 'lair_invisible', '1'
    UNION ALL SELECT 205019, 30202, 'lair_wave_size', '3'
    UNION ALL SELECT 205020, 30202, 'lair_passive_waves', '3'
    UNION ALL SELECT 205021, 30202, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 205022, 30202, 'lair_creatures_respawn_delay', '300000'
    UNION ALL SELECT 205023, 30202, 'creature_xp', '0'
    UNION ALL SELECT 205024, 30202, 'creature_health', '1000'
    UNION ALL SELECT 205025, 30202, 'creature_strength', '1000'
    UNION ALL SELECT 205026, 30202, 'creature_constitution', '1000'
    UNION ALL SELECT 205027, 30203, 'lair_cell', '5126311'
    UNION ALL SELECT 205028, 30203, 'lair_slot_positions', '-49.1,-30.1,-42.9;-46.8,-29.9,-42.2'
    UNION ALL SELECT 205029, 30203, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 205030, 30203, 'lair_fix_position', '1'
    UNION ALL SELECT 205031, 30203, 'lair_invisible', '1'
    UNION ALL SELECT 205032, 30203, 'lair_wave_size', '2'
    UNION ALL SELECT 205033, 30203, 'lair_passive_waves', '3'
    UNION ALL SELECT 205034, 30203, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 205035, 30203, 'lair_creatures_respawn_delay', '300000'
    UNION ALL SELECT 205036, 30203, 'creature_xp', '0'
    UNION ALL SELECT 205037, 30203, 'creature_health', '1000'
    UNION ALL SELECT 205038, 30203, 'creature_strength', '1000'
    UNION ALL SELECT 205039, 30203, 'creature_constitution', '1000'
    UNION ALL SELECT 205040, 30204, 'lair_cell', '5126313'
    UNION ALL SELECT 205041, 30204, 'lair_slot_positions', '-80.7,-47.2,-67.4;-78.4,-47.2,-66.7'
    UNION ALL SELECT 205042, 30204, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 205043, 30204, 'lair_fix_position', '1'
    UNION ALL SELECT 205044, 30204, 'lair_invisible', '1'
    UNION ALL SELECT 205045, 30204, 'lair_wave_size', '2'
    UNION ALL SELECT 205046, 30204, 'lair_passive_waves', '3'
    UNION ALL SELECT 205047, 30204, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 205048, 30204, 'lair_creatures_respawn_delay', '300000'
    UNION ALL SELECT 205049, 30204, 'creature_xp', '0'
    UNION ALL SELECT 205050, 30204, 'creature_health', '1000'
    UNION ALL SELECT 205051, 30204, 'creature_strength', '1000'
    UNION ALL SELECT 205052, 30204, 'creature_constitution', '1000'
    UNION ALL SELECT 205053, 30205, 'lair_cell', '5126313'
    UNION ALL SELECT 205054, 30205, 'lair_slot_positions', '-72.7,-30.3,-43.4'
    UNION ALL SELECT 205055, 30205, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 205056, 30205, 'lair_fix_position', '1'
    UNION ALL SELECT 205057, 30205, 'lair_invisible', '1'
    UNION ALL SELECT 205058, 30205, 'lair_wave_size', '1'
    UNION ALL SELECT 205059, 30205, 'lair_passive_waves', '3'
    UNION ALL SELECT 205060, 30205, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 205061, 30205, 'lair_creatures_respawn_delay', '300000'
    UNION ALL SELECT 205062, 30205, 'creature_xp', '0'
    UNION ALL SELECT 205063, 30205, 'creature_health', '1000'
    UNION ALL SELECT 205064, 30205, 'creature_strength', '1000'
    UNION ALL SELECT 205065, 30205, 'creature_constitution', '1000'
    UNION ALL SELECT 205066, 30206, 'lair_cell', '5126317'
    UNION ALL SELECT 205067, 30206, 'lair_slot_positions', '-96.5,-70.6,-107.3;-94.2,-70.9,-106.6'
    UNION ALL SELECT 205068, 30206, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 205069, 30206, 'lair_fix_position', '1'
    UNION ALL SELECT 205070, 30206, 'lair_invisible', '1'
    UNION ALL SELECT 205071, 30206, 'lair_wave_size', '2'
    UNION ALL SELECT 205072, 30206, 'lair_passive_waves', '3'
    UNION ALL SELECT 205073, 30206, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 205074, 30206, 'lair_creatures_respawn_delay', '300000'
    UNION ALL SELECT 205075, 30206, 'creature_xp', '0'
    UNION ALL SELECT 205076, 30206, 'creature_health', '1000'
    UNION ALL SELECT 205077, 30206, 'creature_strength', '1000'
    UNION ALL SELECT 205078, 30206, 'creature_constitution', '1000'
    UNION ALL SELECT 205079, 30207, 'lair_cell', '5126317'
    UNION ALL SELECT 205080, 30207, 'lair_slot_positions', '-77.5,-71.5,-107.3'
    UNION ALL SELECT 205081, 30207, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 205082, 30207, 'lair_fix_position', '1'
    UNION ALL SELECT 205083, 30207, 'lair_invisible', '1'
    UNION ALL SELECT 205084, 30207, 'lair_wave_size', '1'
    UNION ALL SELECT 205085, 30207, 'lair_passive_waves', '3'
    UNION ALL SELECT 205086, 30207, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 205087, 30207, 'lair_creatures_respawn_delay', '300000'
    UNION ALL SELECT 205088, 30207, 'creature_xp', '0'
    UNION ALL SELECT 205089, 30207, 'creature_health', '1000'
    UNION ALL SELECT 205090, 30207, 'creature_strength', '1000'
    UNION ALL SELECT 205091, 30207, 'creature_constitution', '1000'
    UNION ALL SELECT 205092, 30208, 'lair_cell', '5126333'
    UNION ALL SELECT 205093, 30208, 'lair_slot_positions', '-46.3,-69.2,-116.0;-44.0,-69.0,-115.3;-45.7,-68.6,-113.7'
    UNION ALL SELECT 205094, 30208, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 205095, 30208, 'lair_fix_position', '1'
    UNION ALL SELECT 205096, 30208, 'lair_invisible', '1'
    UNION ALL SELECT 205097, 30208, 'lair_wave_size', '3'
    UNION ALL SELECT 205098, 30208, 'lair_passive_waves', '3'
    UNION ALL SELECT 205099, 30208, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 205100, 30208, 'lair_creatures_respawn_delay', '300000'
    UNION ALL SELECT 205101, 30208, 'creature_xp', '0'
    UNION ALL SELECT 205102, 30208, 'creature_health', '1000'
    UNION ALL SELECT 205103, 30208, 'creature_strength', '1000'
    UNION ALL SELECT 205104, 30208, 'creature_constitution', '1000'
    UNION ALL SELECT 205105, 30209, 'lair_cell', '5126333'
    UNION ALL SELECT 205106, 30209, 'lair_slot_positions', '-78.3,-67.4,-134.0;-76.0,-67.0,-133.3'
    UNION ALL SELECT 205107, 30209, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 205108, 30209, 'lair_fix_position', '1'
    UNION ALL SELECT 205109, 30209, 'lair_invisible', '1'
    UNION ALL SELECT 205110, 30209, 'lair_wave_size', '2'
    UNION ALL SELECT 205111, 30209, 'lair_passive_waves', '3'
    UNION ALL SELECT 205112, 30209, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 205113, 30209, 'lair_creatures_respawn_delay', '300000'
    UNION ALL SELECT 205114, 30209, 'creature_xp', '0'
    UNION ALL SELECT 205115, 30209, 'creature_health', '1000'
    UNION ALL SELECT 205116, 30209, 'creature_strength', '1000'
    UNION ALL SELECT 205117, 30209, 'creature_constitution', '1000'
    UNION ALL SELECT 205118, 30210, 'lair_cell', '5126336'
    UNION ALL SELECT 205119, 30210, 'lair_slot_positions', '-84.7,-65.5,-196.1;-82.5,-65.9,-195.4;-84.2,-65.9,-193.7'
    UNION ALL SELECT 205120, 30210, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 205121, 30210, 'lair_fix_position', '1'
    UNION ALL SELECT 205122, 30210, 'lair_invisible', '1'
    UNION ALL SELECT 205123, 30210, 'lair_wave_size', '3'
    UNION ALL SELECT 205124, 30210, 'lair_passive_waves', '3'
    UNION ALL SELECT 205125, 30210, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 205126, 30210, 'lair_creatures_respawn_delay', '300000'
    UNION ALL SELECT 205127, 30210, 'creature_xp', '0'
    UNION ALL SELECT 205128, 30210, 'creature_health', '1000'
    UNION ALL SELECT 205129, 30210, 'creature_strength', '1000'
    UNION ALL SELECT 205130, 30210, 'creature_constitution', '1000'
    UNION ALL SELECT 205131, 30211, 'lair_cell', '5126336'
    UNION ALL SELECT 205132, 30211, 'lair_slot_positions', '-84.7,-66.4,-174.1;-82.5,-66.3,-173.4'
    UNION ALL SELECT 205133, 30211, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 205134, 30211, 'lair_fix_position', '1'
    UNION ALL SELECT 205135, 30211, 'lair_invisible', '1'
    UNION ALL SELECT 205136, 30211, 'lair_wave_size', '2'
    UNION ALL SELECT 205137, 30211, 'lair_passive_waves', '3'
    UNION ALL SELECT 205138, 30211, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 205139, 30211, 'lair_creatures_respawn_delay', '300000'
    UNION ALL SELECT 205140, 30211, 'creature_xp', '0'
    UNION ALL SELECT 205141, 30211, 'creature_health', '1000'
    UNION ALL SELECT 205142, 30211, 'creature_strength', '1000'
    UNION ALL SELECT 205143, 30211, 'creature_constitution', '1000'
    UNION ALL SELECT 205144, 30212, 'lair_cell', '5126337'
    UNION ALL SELECT 205145, 30212, 'lair_slot_positions', '-64.5,-66.2,-235.4;-62.2,-66.2,-234.7;-64.0,-65.6,-233.0'
    UNION ALL SELECT 205146, 30212, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 205147, 30212, 'lair_fix_position', '1'
    UNION ALL SELECT 205148, 30212, 'lair_invisible', '1'
    UNION ALL SELECT 205149, 30212, 'lair_wave_size', '3'
    UNION ALL SELECT 205150, 30212, 'lair_passive_waves', '3'
    UNION ALL SELECT 205151, 30212, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 205152, 30212, 'lair_creatures_respawn_delay', '300000'
    UNION ALL SELECT 205153, 30212, 'creature_xp', '0'
    UNION ALL SELECT 205154, 30212, 'creature_health', '1000'
    UNION ALL SELECT 205155, 30212, 'creature_strength', '1000'
    UNION ALL SELECT 205156, 30212, 'creature_constitution', '1000'
    UNION ALL SELECT 205157, 30213, 'lair_cell', '5126312'
    UNION ALL SELECT 205158, 30213, 'lair_slot_positions', '-70.9,-46.7,-31.7;-68.6,-46.6,-31.0'
    UNION ALL SELECT 205159, 30213, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 205160, 30213, 'lair_fix_position', '1'
    UNION ALL SELECT 205161, 30213, 'lair_invisible', '1'
    UNION ALL SELECT 205162, 30213, 'lair_wave_size', '2'
    UNION ALL SELECT 205163, 30213, 'lair_passive_waves', '3'
    UNION ALL SELECT 205164, 30213, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 205165, 30213, 'lair_creatures_respawn_delay', '300000'
    UNION ALL SELECT 205166, 30213, 'creature_xp', '0'
    UNION ALL SELECT 205167, 30213, 'creature_health', '1000'
    UNION ALL SELECT 205168, 30213, 'creature_strength', '1000'
    UNION ALL SELECT 205169, 30213, 'creature_constitution', '1000'
    UNION ALL SELECT 205170, 30214, 'lair_cell', '5126314'
    UNION ALL SELECT 205171, 30214, 'lair_slot_positions', '-143.1,-49.7,-63.4;-140.8,-49.6,-62.7'
    UNION ALL SELECT 205172, 30214, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 205173, 30214, 'lair_fix_position', '1'
    UNION ALL SELECT 205174, 30214, 'lair_invisible', '1'
    UNION ALL SELECT 205175, 30214, 'lair_wave_size', '2'
    UNION ALL SELECT 205176, 30214, 'lair_passive_waves', '3'
    UNION ALL SELECT 205177, 30214, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 205178, 30214, 'lair_creatures_respawn_delay', '300000'
    UNION ALL SELECT 205179, 30214, 'creature_xp', '0'
    UNION ALL SELECT 205180, 30214, 'creature_health', '1000'
    UNION ALL SELECT 205181, 30214, 'creature_strength', '1000'
    UNION ALL SELECT 205182, 30214, 'creature_constitution', '1000'
    UNION ALL SELECT 205183, 30215, 'lair_cell', '5126316'
    UNION ALL SELECT 205184, 30215, 'lair_slot_positions', '-168.3,-50.1,-44.4;-166.0,-49.9,-43.7'
    UNION ALL SELECT 205185, 30215, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 205186, 30215, 'lair_fix_position', '1'
    UNION ALL SELECT 205187, 30215, 'lair_invisible', '1'
    UNION ALL SELECT 205188, 30215, 'lair_wave_size', '2'
    UNION ALL SELECT 205189, 30215, 'lair_passive_waves', '3'
    UNION ALL SELECT 205190, 30215, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 205191, 30215, 'lair_creatures_respawn_delay', '300000'
    UNION ALL SELECT 205192, 30215, 'creature_xp', '0'
    UNION ALL SELECT 205193, 30215, 'creature_health', '1000'
    UNION ALL SELECT 205194, 30215, 'creature_strength', '1000'
    UNION ALL SELECT 205195, 30215, 'creature_constitution', '1000'
    UNION ALL SELECT 205196, 30216, 'lair_cell', '5126318'
    UNION ALL SELECT 205197, 30216, 'lair_slot_positions', '-174.7,-49.7,-89.2;-172.4,-49.7,-88.5;-174.1,-49.8,-86.9'
    UNION ALL SELECT 205198, 30216, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 205199, 30216, 'lair_fix_position', '1'
    UNION ALL SELECT 205200, 30216, 'lair_invisible', '1'
    UNION ALL SELECT 205201, 30216, 'lair_wave_size', '3'
    UNION ALL SELECT 205202, 30216, 'lair_passive_waves', '3'
    UNION ALL SELECT 205203, 30216, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 205204, 30216, 'lair_creatures_respawn_delay', '300000'
    UNION ALL SELECT 205205, 30216, 'creature_xp', '0'
    UNION ALL SELECT 205206, 30216, 'creature_health', '1000'
    UNION ALL SELECT 205207, 30216, 'creature_strength', '1000'
    UNION ALL SELECT 205208, 30216, 'creature_constitution', '1000'
    UNION ALL SELECT 205209, 30217, 'lair_cell', '5126319'
    UNION ALL SELECT 205210, 30217, 'lair_slot_positions', '-142.9,-53.8,-89.4;-140.6,-54.0,-88.7'
    UNION ALL SELECT 205211, 30217, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 205212, 30217, 'lair_fix_position', '1'
    UNION ALL SELECT 205213, 30217, 'lair_invisible', '1'
    UNION ALL SELECT 205214, 30217, 'lair_wave_size', '2'
    UNION ALL SELECT 205215, 30217, 'lair_passive_waves', '3'
    UNION ALL SELECT 205216, 30217, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 205217, 30217, 'lair_creatures_respawn_delay', '300000'
    UNION ALL SELECT 205218, 30217, 'creature_xp', '0'
    UNION ALL SELECT 205219, 30217, 'creature_health', '1000'
    UNION ALL SELECT 205220, 30217, 'creature_strength', '1000'
    UNION ALL SELECT 205221, 30217, 'creature_constitution', '1000'
    UNION ALL SELECT 205222, 30218, 'lair_cell', '5126320'
    UNION ALL SELECT 205223, 30218, 'lair_slot_positions', '-145.3,-53.9,-119.1;-143.0,-53.7,-118.4;-144.8,-53.6,-116.7'
    UNION ALL SELECT 205224, 30218, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 205225, 30218, 'lair_fix_position', '1'
    UNION ALL SELECT 205226, 30218, 'lair_invisible', '1'
    UNION ALL SELECT 205227, 30218, 'lair_wave_size', '3'
    UNION ALL SELECT 205228, 30218, 'lair_passive_waves', '3'
    UNION ALL SELECT 205229, 30218, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 205230, 30218, 'lair_creatures_respawn_delay', '300000'
    UNION ALL SELECT 205231, 30218, 'creature_xp', '0'
    UNION ALL SELECT 205232, 30218, 'creature_health', '1000'
    UNION ALL SELECT 205233, 30218, 'creature_strength', '1000'
    UNION ALL SELECT 205234, 30218, 'creature_constitution', '1000'
    UNION ALL SELECT 205235, 30219, 'lair_cell', '5126322'
    UNION ALL SELECT 205236, 30219, 'lair_slot_positions', '-81.5,-57.8,-41.7;-79.2,-58.1,-41.0'
    UNION ALL SELECT 205237, 30219, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 205238, 30219, 'lair_fix_position', '1'
    UNION ALL SELECT 205239, 30219, 'lair_invisible', '1'
    UNION ALL SELECT 205240, 30219, 'lair_wave_size', '2'
    UNION ALL SELECT 205241, 30219, 'lair_passive_waves', '3'
    UNION ALL SELECT 205242, 30219, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 205243, 30219, 'lair_creatures_respawn_delay', '300000'
    UNION ALL SELECT 205244, 30219, 'creature_xp', '0'
    UNION ALL SELECT 205245, 30219, 'creature_health', '1000'
    UNION ALL SELECT 205246, 30219, 'creature_strength', '1000'
    UNION ALL SELECT 205247, 30219, 'creature_constitution', '1000'
    UNION ALL SELECT 205248, 30220, 'lair_cell', '5126324'
    UNION ALL SELECT 205249, 30220, 'lair_slot_positions', '-120.6,-57.9,-30.0;-118.3,-58.1,-29.3'
    UNION ALL SELECT 205250, 30220, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 205251, 30220, 'lair_fix_position', '1'
    UNION ALL SELECT 205252, 30220, 'lair_invisible', '1'
    UNION ALL SELECT 205253, 30220, 'lair_wave_size', '2'
    UNION ALL SELECT 205254, 30220, 'lair_passive_waves', '3'
    UNION ALL SELECT 205255, 30220, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 205256, 30220, 'lair_creatures_respawn_delay', '300000'
    UNION ALL SELECT 205257, 30220, 'creature_xp', '0'
    UNION ALL SELECT 205258, 30220, 'creature_health', '1000'
    UNION ALL SELECT 205259, 30220, 'creature_strength', '1000'
    UNION ALL SELECT 205260, 30220, 'creature_constitution', '1000'
    UNION ALL SELECT 205261, 30221, 'lair_cell', '5126326'
    UNION ALL SELECT 205262, 30221, 'lair_slot_positions', '-134.9,-57.6,-24.4;-132.6,-57.5,-23.7'
    UNION ALL SELECT 205263, 30221, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 205264, 30221, 'lair_fix_position', '1'
    UNION ALL SELECT 205265, 30221, 'lair_invisible', '1'
    UNION ALL SELECT 205266, 30221, 'lair_wave_size', '2'
    UNION ALL SELECT 205267, 30221, 'lair_passive_waves', '3'
    UNION ALL SELECT 205268, 30221, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 205269, 30221, 'lair_creatures_respawn_delay', '300000'
    UNION ALL SELECT 205270, 30221, 'creature_xp', '0'
    UNION ALL SELECT 205271, 30221, 'creature_health', '1000'
    UNION ALL SELECT 205272, 30221, 'creature_strength', '1000'
    UNION ALL SELECT 205273, 30221, 'creature_constitution', '1000'
    UNION ALL SELECT 205274, 30222, 'lair_cell', '5126327'
    UNION ALL SELECT 205275, 30222, 'lair_slot_positions', '16.4,-21.6,-21.4'
    UNION ALL SELECT 205276, 30222, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 205277, 30222, 'lair_fix_position', '1'
    UNION ALL SELECT 205278, 30222, 'lair_invisible', '1'
    UNION ALL SELECT 205279, 30222, 'lair_wave_size', '1'
    UNION ALL SELECT 205280, 30222, 'lair_passive_waves', '3'
    UNION ALL SELECT 205281, 30222, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 205282, 30222, 'lair_creatures_respawn_delay', '300000'
    UNION ALL SELECT 205283, 30222, 'creature_xp', '0'
    UNION ALL SELECT 205284, 30222, 'creature_health', '1000'
    UNION ALL SELECT 205285, 30222, 'creature_strength', '1000'
    UNION ALL SELECT 205286, 30222, 'creature_constitution', '1000'
    UNION ALL SELECT 205287, 30223, 'lair_cell', '5126328'
    UNION ALL SELECT 205288, 30223, 'lair_slot_positions', '-15.6,-35.0,-73.0;-13.3,-35.0,-72.3;-15.1,-35.1,-70.6'
    UNION ALL SELECT 205289, 30223, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 205290, 30223, 'lair_fix_position', '1'
    UNION ALL SELECT 205291, 30223, 'lair_invisible', '1'
    UNION ALL SELECT 205292, 30223, 'lair_wave_size', '3'
    UNION ALL SELECT 205293, 30223, 'lair_passive_waves', '3'
    UNION ALL SELECT 205294, 30223, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 205295, 30223, 'lair_creatures_respawn_delay', '300000'
    UNION ALL SELECT 205296, 30223, 'creature_xp', '0'
    UNION ALL SELECT 205297, 30223, 'creature_health', '1000'
    UNION ALL SELECT 205298, 30223, 'creature_strength', '1000'
    UNION ALL SELECT 205299, 30223, 'creature_constitution', '1000'
    UNION ALL SELECT 205300, 30224, 'lair_cell', '5126329'
    UNION ALL SELECT 205301, 30224, 'lair_slot_positions', '-30.9,-38.6,-80.4'
    UNION ALL SELECT 205302, 30224, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 205303, 30224, 'lair_fix_position', '1'
    UNION ALL SELECT 205304, 30224, 'lair_invisible', '1'
    UNION ALL SELECT 205305, 30224, 'lair_wave_size', '1'
    UNION ALL SELECT 205306, 30224, 'lair_passive_waves', '3'
    UNION ALL SELECT 205307, 30224, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 205308, 30224, 'lair_creatures_respawn_delay', '300000'
    UNION ALL SELECT 205309, 30224, 'creature_xp', '0'
    UNION ALL SELECT 205310, 30224, 'creature_health', '1000'
    UNION ALL SELECT 205311, 30224, 'creature_strength', '1000'
    UNION ALL SELECT 205312, 30224, 'creature_constitution', '1000'
    UNION ALL SELECT 205313, 30225, 'lair_cell', '5126330'
    UNION ALL SELECT 205314, 30225, 'lair_slot_positions', '-58.6,-51.8,-112.0;-56.3,-50.9,-111.3'
    UNION ALL SELECT 205315, 30225, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 205316, 30225, 'lair_fix_position', '1'
    UNION ALL SELECT 205317, 30225, 'lair_invisible', '1'
    UNION ALL SELECT 205318, 30225, 'lair_wave_size', '2'
    UNION ALL SELECT 205319, 30225, 'lair_passive_waves', '3'
    UNION ALL SELECT 205320, 30225, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 205321, 30225, 'lair_creatures_respawn_delay', '300000'
    UNION ALL SELECT 205322, 30225, 'creature_xp', '0'
    UNION ALL SELECT 205323, 30225, 'creature_health', '1000'
    UNION ALL SELECT 205324, 30225, 'creature_strength', '1000'
    UNION ALL SELECT 205325, 30225, 'creature_constitution', '1000'
    UNION ALL SELECT 205326, 30226, 'lair_cell', '5126330'
    UNION ALL SELECT 205327, 30226, 'lair_slot_positions', '-43.6,-46.3,-98.0;-41.3,-45.5,-97.3'
    UNION ALL SELECT 205328, 30226, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 205329, 30226, 'lair_fix_position', '1'
    UNION ALL SELECT 205330, 30226, 'lair_invisible', '1'
    UNION ALL SELECT 205331, 30226, 'lair_wave_size', '2'
    UNION ALL SELECT 205332, 30226, 'lair_passive_waves', '3'
    UNION ALL SELECT 205333, 30226, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 205334, 30226, 'lair_creatures_respawn_delay', '300000'
    UNION ALL SELECT 205335, 30226, 'creature_xp', '0'
    UNION ALL SELECT 205336, 30226, 'creature_health', '1000'
    UNION ALL SELECT 205337, 30226, 'creature_strength', '1000'
    UNION ALL SELECT 205338, 30226, 'creature_constitution', '1000'
    UNION ALL SELECT 205339, 30227, 'lair_cell', '5126332'
    UNION ALL SELECT 205340, 30227, 'lair_slot_positions', '-105.9,-67.0,-135.3;-103.6,-66.9,-134.5'
    UNION ALL SELECT 205341, 30227, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 205342, 30227, 'lair_fix_position', '1'
    UNION ALL SELECT 205343, 30227, 'lair_invisible', '1'
    UNION ALL SELECT 205344, 30227, 'lair_wave_size', '2'
    UNION ALL SELECT 205345, 30227, 'lair_passive_waves', '3'
    UNION ALL SELECT 205346, 30227, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 205347, 30227, 'lair_creatures_respawn_delay', '300000'
    UNION ALL SELECT 205348, 30227, 'creature_xp', '0'
    UNION ALL SELECT 205349, 30227, 'creature_health', '1000'
    UNION ALL SELECT 205350, 30227, 'creature_strength', '1000'
    UNION ALL SELECT 205351, 30227, 'creature_constitution', '1000'
    UNION ALL SELECT 205352, 30228, 'lair_cell', '5126334'
    UNION ALL SELECT 205353, 30228, 'lair_slot_positions', '-15.5,-67.8,-112.1;-13.2,-68.1,-111.4;-15.0,-67.8,-109.8'
    UNION ALL SELECT 205354, 30228, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 205355, 30228, 'lair_fix_position', '1'
    UNION ALL SELECT 205356, 30228, 'lair_invisible', '1'
    UNION ALL SELECT 205357, 30228, 'lair_wave_size', '3'
    UNION ALL SELECT 205358, 30228, 'lair_passive_waves', '3'
    UNION ALL SELECT 205359, 30228, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 205360, 30228, 'lair_creatures_respawn_delay', '300000'
    UNION ALL SELECT 205361, 30228, 'creature_xp', '0'
    UNION ALL SELECT 205362, 30228, 'creature_health', '1000'
    UNION ALL SELECT 205363, 30228, 'creature_strength', '1000'
    UNION ALL SELECT 205364, 30228, 'creature_constitution', '1000'
    UNION ALL SELECT 205365, 30229, 'lair_cell', '5126334'
    UNION ALL SELECT 205366, 30229, 'lair_slot_positions', '0.5,-67.9,-88.1'
    UNION ALL SELECT 205367, 30229, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 205368, 30229, 'lair_fix_position', '1'
    UNION ALL SELECT 205369, 30229, 'lair_invisible', '1'
    UNION ALL SELECT 205370, 30229, 'lair_wave_size', '1'
    UNION ALL SELECT 205371, 30229, 'lair_passive_waves', '3'
    UNION ALL SELECT 205372, 30229, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 205373, 30229, 'lair_creatures_respawn_delay', '300000'
    UNION ALL SELECT 205374, 30229, 'creature_xp', '0'
    UNION ALL SELECT 205375, 30229, 'creature_health', '1000'
    UNION ALL SELECT 205376, 30229, 'creature_strength', '1000'
    UNION ALL SELECT 205377, 30229, 'creature_constitution', '1000'
    UNION ALL SELECT 205378, 30230, 'lair_cell', '5126335'
    UNION ALL SELECT 205379, 30230, 'lair_slot_positions', '24.5,-67.0,-75.7;26.8,-66.9,-74.9;25.0,-66.7,-73.3'
    UNION ALL SELECT 205380, 30230, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 205381, 30230, 'lair_fix_position', '1'
    UNION ALL SELECT 205382, 30230, 'lair_invisible', '1'
    UNION ALL SELECT 205383, 30230, 'lair_wave_size', '3'
    UNION ALL SELECT 205384, 30230, 'lair_passive_waves', '3'
    UNION ALL SELECT 205385, 30230, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 205386, 30230, 'lair_creatures_respawn_delay', '300000'
    UNION ALL SELECT 205387, 30230, 'creature_xp', '0'
    UNION ALL SELECT 205388, 30230, 'creature_health', '1000'
    UNION ALL SELECT 205389, 30230, 'creature_strength', '1000'
    UNION ALL SELECT 205390, 30230, 'creature_constitution', '1000'
    UNION ALL SELECT 205391, 30231, 'lair_cell', '5126335'
    UNION ALL SELECT 205392, 30231, 'lair_slot_positions', '25.5,-68.1,-96.7;27.8,-68.2,-95.9'
    UNION ALL SELECT 205393, 30231, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 205394, 30231, 'lair_fix_position', '1'
    UNION ALL SELECT 205395, 30231, 'lair_invisible', '1'
    UNION ALL SELECT 205396, 30231, 'lair_wave_size', '2'
    UNION ALL SELECT 205397, 30231, 'lair_passive_waves', '3'
    UNION ALL SELECT 205398, 30231, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 205399, 30231, 'lair_creatures_respawn_delay', '300000'
    UNION ALL SELECT 205400, 30231, 'creature_xp', '0'
    UNION ALL SELECT 205401, 30231, 'creature_health', '1000'
    UNION ALL SELECT 205402, 30231, 'creature_strength', '1000'
    UNION ALL SELECT 205403, 30231, 'creature_constitution', '1000'
    UNION ALL SELECT 205404, 30232, 'lair_cell', '5645585'
    UNION ALL SELECT 205405, 30232, 'lair_slot_positions', '0.2,-13.3,-6.5;2.5,-13.3,-5.8'
    UNION ALL SELECT 205406, 30232, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 205407, 30232, 'lair_fix_position', '1'
    UNION ALL SELECT 205408, 30232, 'lair_invisible', '1'
    UNION ALL SELECT 205409, 30232, 'lair_wave_size', '2'
    UNION ALL SELECT 205410, 30232, 'lair_passive_waves', '3'
    UNION ALL SELECT 205411, 30232, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 205412, 30232, 'lair_creatures_respawn_delay', '300000'
    UNION ALL SELECT 205413, 30232, 'creature_xp', '0'
    UNION ALL SELECT 205414, 30232, 'creature_health', '1000'
    UNION ALL SELECT 205415, 30232, 'creature_strength', '1000'
    UNION ALL SELECT 205416, 30232, 'creature_constitution', '1000'
    UNION ALL SELECT 205417, 30233, 'lair_cell', '5645586'
    UNION ALL SELECT 205418, 30233, 'lair_slot_positions', '-9.6,-31.1,-30.8;-7.3,-30.6,-30.1'
    UNION ALL SELECT 205419, 30233, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 205420, 30233, 'lair_fix_position', '1'
    UNION ALL SELECT 205421, 30233, 'lair_invisible', '1'
    UNION ALL SELECT 205422, 30233, 'lair_wave_size', '2'
    UNION ALL SELECT 205423, 30233, 'lair_passive_waves', '3'
    UNION ALL SELECT 205424, 30233, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 205425, 30233, 'lair_creatures_respawn_delay', '300000'
    UNION ALL SELECT 205426, 30233, 'creature_xp', '0'
    UNION ALL SELECT 205427, 30233, 'creature_health', '1000'
    UNION ALL SELECT 205428, 30233, 'creature_strength', '1000'
    UNION ALL SELECT 205429, 30233, 'creature_constitution', '1000'
    UNION ALL SELECT 205430, 30234, 'lair_cell', '5645587'
    UNION ALL SELECT 205431, 30234, 'lair_slot_positions', '-12.7,-40.7,-79.5;-10.4,-40.5,-78.8;-12.1,-40.8,-77.2'
    UNION ALL SELECT 205432, 30234, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 205433, 30234, 'lair_fix_position', '1'
    UNION ALL SELECT 205434, 30234, 'lair_invisible', '1'
    UNION ALL SELECT 205435, 30234, 'lair_wave_size', '3'
    UNION ALL SELECT 205436, 30234, 'lair_passive_waves', '3'
    UNION ALL SELECT 205437, 30234, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 205438, 30234, 'lair_creatures_respawn_delay', '300000'
    UNION ALL SELECT 205439, 30234, 'creature_xp', '0'
    UNION ALL SELECT 205440, 30234, 'creature_health', '1000'
    UNION ALL SELECT 205441, 30234, 'creature_strength', '1000'
    UNION ALL SELECT 205442, 30234, 'creature_constitution', '1000'
    UNION ALL SELECT 205443, 30235, 'lair_cell', '5645587'
    UNION ALL SELECT 205444, 30235, 'lair_slot_positions', '-9.7,-40.3,-58.5'
    UNION ALL SELECT 205445, 30235, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 205446, 30235, 'lair_fix_position', '1'
    UNION ALL SELECT 205447, 30235, 'lair_invisible', '1'
    UNION ALL SELECT 205448, 30235, 'lair_wave_size', '1'
    UNION ALL SELECT 205449, 30235, 'lair_passive_waves', '3'
    UNION ALL SELECT 205450, 30235, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 205451, 30235, 'lair_creatures_respawn_delay', '300000'
    UNION ALL SELECT 205452, 30235, 'creature_xp', '0'
    UNION ALL SELECT 205453, 30235, 'creature_health', '1000'
    UNION ALL SELECT 205454, 30235, 'creature_strength', '1000'
    UNION ALL SELECT 205455, 30235, 'creature_constitution', '1000'
    UNION ALL SELECT 205456, 30236, 'lair_cell', '5645588'
    UNION ALL SELECT 205457, 30236, 'lair_slot_positions', '20.0,-46.1,-103.6;22.2,-45.8,-102.9;20.5,-45.6,-101.3'
    UNION ALL SELECT 205458, 30236, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 205459, 30236, 'lair_fix_position', '1'
    UNION ALL SELECT 205460, 30236, 'lair_invisible', '1'
    UNION ALL SELECT 205461, 30236, 'lair_wave_size', '3'
    UNION ALL SELECT 205462, 30236, 'lair_passive_waves', '3'
    UNION ALL SELECT 205463, 30236, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 205464, 30236, 'lair_creatures_respawn_delay', '300000'
    UNION ALL SELECT 205465, 30236, 'creature_xp', '0'
    UNION ALL SELECT 205466, 30236, 'creature_health', '1000'
    UNION ALL SELECT 205467, 30236, 'creature_strength', '1000'
    UNION ALL SELECT 205468, 30236, 'creature_constitution', '1000'
    UNION ALL SELECT 205469, 30237, 'lair_cell', '5645588'
    UNION ALL SELECT 205470, 30237, 'lair_slot_positions', '35.0,-45.7,-60.6;37.2,-45.8,-59.9'
    UNION ALL SELECT 205471, 30237, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 205472, 30237, 'lair_fix_position', '1'
    UNION ALL SELECT 205473, 30237, 'lair_invisible', '1'
    UNION ALL SELECT 205474, 30237, 'lair_wave_size', '2'
    UNION ALL SELECT 205475, 30237, 'lair_passive_waves', '3'
    UNION ALL SELECT 205476, 30237, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 205477, 30237, 'lair_creatures_respawn_delay', '300000'
    UNION ALL SELECT 205478, 30237, 'creature_xp', '0'
    UNION ALL SELECT 205479, 30237, 'creature_health', '1000'
    UNION ALL SELECT 205480, 30237, 'creature_strength', '1000'
    UNION ALL SELECT 205481, 30237, 'creature_constitution', '1000'
    UNION ALL SELECT 205482, 30238, 'lair_cell', '5645589'
    UNION ALL SELECT 205483, 30238, 'lair_slot_positions', '-9.4,-45.5,-146.3;-7.1,-45.5,-145.5;-8.9,-45.0,-143.9'
    UNION ALL SELECT 205484, 30238, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 205485, 30238, 'lair_fix_position', '1'
    UNION ALL SELECT 205486, 30238, 'lair_invisible', '1'
    UNION ALL SELECT 205487, 30238, 'lair_wave_size', '3'
    UNION ALL SELECT 205488, 30238, 'lair_passive_waves', '3'
    UNION ALL SELECT 205489, 30238, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 205490, 30238, 'lair_creatures_respawn_delay', '300000'
    UNION ALL SELECT 205491, 30238, 'creature_xp', '0'
    UNION ALL SELECT 205492, 30238, 'creature_health', '1000'
    UNION ALL SELECT 205493, 30238, 'creature_strength', '1000'
    UNION ALL SELECT 205494, 30238, 'creature_constitution', '1000'
    UNION ALL SELECT 205495, 30239, 'lair_cell', '5645589'
    UNION ALL SELECT 205496, 30239, 'lair_slot_positions', '-1.4,-44.6,-127.3;0.9,-44.6,-126.5;-0.9,-44.8,-124.9'
    UNION ALL SELECT 205497, 30239, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 205498, 30239, 'lair_fix_position', '1'
    UNION ALL SELECT 205499, 30239, 'lair_invisible', '1'
    UNION ALL SELECT 205500, 30239, 'lair_wave_size', '3'
    UNION ALL SELECT 205501, 30239, 'lair_passive_waves', '3'
    UNION ALL SELECT 205502, 30239, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 205503, 30239, 'lair_creatures_respawn_delay', '300000'
    UNION ALL SELECT 205504, 30239, 'creature_xp', '0'
    UNION ALL SELECT 205505, 30239, 'creature_health', '1000'
    UNION ALL SELECT 205506, 30239, 'creature_strength', '1000'
    UNION ALL SELECT 205507, 30239, 'creature_constitution', '1000'
    UNION ALL SELECT 205508, 30240, 'lair_cell', '5645590'
    UNION ALL SELECT 205509, 30240, 'lair_slot_positions', '-28.0,-65.0,-180.8;-25.7,-64.7,-180.1'
    UNION ALL SELECT 205510, 30240, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 205511, 30240, 'lair_fix_position', '1'
    UNION ALL SELECT 205512, 30240, 'lair_invisible', '1'
    UNION ALL SELECT 205513, 30240, 'lair_wave_size', '2'
    UNION ALL SELECT 205514, 30240, 'lair_passive_waves', '3'
    UNION ALL SELECT 205515, 30240, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 205516, 30240, 'lair_creatures_respawn_delay', '300000'
    UNION ALL SELECT 205517, 30240, 'creature_xp', '0'
    UNION ALL SELECT 205518, 30240, 'creature_health', '1000'
    UNION ALL SELECT 205519, 30240, 'creature_strength', '1000'
    UNION ALL SELECT 205520, 30240, 'creature_constitution', '1000'
    UNION ALL SELECT 205521, 30241, 'lair_cell', '5645591'
    UNION ALL SELECT 205522, 30241, 'lair_slot_positions', '-22.0,-63.6,-257.0;-19.7,-63.9,-256.3;-21.5,-64.1,-254.7'
    UNION ALL SELECT 205523, 30241, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 205524, 30241, 'lair_fix_position', '1'
    UNION ALL SELECT 205525, 30241, 'lair_invisible', '1'
    UNION ALL SELECT 205526, 30241, 'lair_wave_size', '3'
    UNION ALL SELECT 205527, 30241, 'lair_passive_waves', '3'
    UNION ALL SELECT 205528, 30241, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 205529, 30241, 'lair_creatures_respawn_delay', '300000'
    UNION ALL SELECT 205530, 30241, 'creature_xp', '0'
    UNION ALL SELECT 205531, 30241, 'creature_health', '1000'
    UNION ALL SELECT 205532, 30241, 'creature_strength', '1000'
    UNION ALL SELECT 205533, 30241, 'creature_constitution', '1000'
    UNION ALL SELECT 205534, 30242, 'lair_cell', '5645591'
    UNION ALL SELECT 205535, 30242, 'lair_slot_positions', '-20.0,-64.5,-221.0;-17.7,-64.8,-220.3'
    UNION ALL SELECT 205536, 30242, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 205537, 30242, 'lair_fix_position', '1'
    UNION ALL SELECT 205538, 30242, 'lair_invisible', '1'
    UNION ALL SELECT 205539, 30242, 'lair_wave_size', '2'
    UNION ALL SELECT 205540, 30242, 'lair_passive_waves', '3'
    UNION ALL SELECT 205541, 30242, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 205542, 30242, 'lair_creatures_respawn_delay', '300000'
    UNION ALL SELECT 205543, 30242, 'creature_xp', '0'
    UNION ALL SELECT 205544, 30242, 'creature_health', '1000'
    UNION ALL SELECT 205545, 30242, 'creature_strength', '1000'
    UNION ALL SELECT 205546, 30242, 'creature_constitution', '1000'
    UNION ALL SELECT 205547, 30243, 'lair_cell', '5645592'
    UNION ALL SELECT 205548, 30243, 'lair_slot_positions', '-123.5,-69.9,-187.3;-121.2,-69.8,-186.5;-123.0,-69.9,-184.9'
    UNION ALL SELECT 205549, 30243, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 205550, 30243, 'lair_fix_position', '1'
    UNION ALL SELECT 205551, 30243, 'lair_invisible', '1'
    UNION ALL SELECT 205552, 30243, 'lair_wave_size', '3'
    UNION ALL SELECT 205553, 30243, 'lair_passive_waves', '3'
    UNION ALL SELECT 205554, 30243, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 205555, 30243, 'lair_creatures_respawn_delay', '300000'
    UNION ALL SELECT 205556, 30243, 'creature_xp', '0'
    UNION ALL SELECT 205557, 30243, 'creature_health', '1000'
    UNION ALL SELECT 205558, 30243, 'creature_strength', '1000'
    UNION ALL SELECT 205559, 30243, 'creature_constitution', '1000'
    UNION ALL SELECT 205560, 30244, 'lair_cell', '5645592'
    UNION ALL SELECT 205561, 30244, 'lair_slot_positions', '-123.5,-70.0,-149.3;-121.2,-70.5,-148.5'
    UNION ALL SELECT 205562, 30244, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 205563, 30244, 'lair_fix_position', '1'
    UNION ALL SELECT 205564, 30244, 'lair_invisible', '1'
    UNION ALL SELECT 205565, 30244, 'lair_wave_size', '2'
    UNION ALL SELECT 205566, 30244, 'lair_passive_waves', '3'
    UNION ALL SELECT 205567, 30244, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 205568, 30244, 'lair_creatures_respawn_delay', '300000'
    UNION ALL SELECT 205569, 30244, 'creature_xp', '0'
    UNION ALL SELECT 205570, 30244, 'creature_health', '1000'
    UNION ALL SELECT 205571, 30244, 'creature_strength', '1000'
    UNION ALL SELECT 205572, 30244, 'creature_constitution', '1000'
    UNION ALL SELECT 205573, 30245, 'lair_cell', '5645593'
    UNION ALL SELECT 205574, 30245, 'lair_slot_positions', '-76.0,-68.8,-101.8;-73.7,-69.0,-101.1'
    UNION ALL SELECT 205575, 30245, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 205576, 30245, 'lair_fix_position', '1'
    UNION ALL SELECT 205577, 30245, 'lair_invisible', '1'
    UNION ALL SELECT 205578, 30245, 'lair_wave_size', '2'
    UNION ALL SELECT 205579, 30245, 'lair_passive_waves', '3'
    UNION ALL SELECT 205580, 30245, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 205581, 30245, 'lair_creatures_respawn_delay', '300000'
    UNION ALL SELECT 205582, 30245, 'creature_xp', '0'
    UNION ALL SELECT 205583, 30245, 'creature_health', '1000'
    UNION ALL SELECT 205584, 30245, 'creature_strength', '1000'
    UNION ALL SELECT 205585, 30245, 'creature_constitution', '1000'
    UNION ALL SELECT 205586, 30246, 'lair_cell', '5645594'
    UNION ALL SELECT 205587, 30246, 'lair_slot_positions', '-56.3,-91.2,-149.2;-54.0,-90.2,-148.5;-55.8,-91.1,-146.9'
    UNION ALL SELECT 205588, 30246, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 205589, 30246, 'lair_fix_position', '1'
    UNION ALL SELECT 205590, 30246, 'lair_invisible', '1'
    UNION ALL SELECT 205591, 30246, 'lair_wave_size', '3'
    UNION ALL SELECT 205592, 30246, 'lair_passive_waves', '3'
    UNION ALL SELECT 205593, 30246, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 205594, 30246, 'lair_creatures_respawn_delay', '300000'
    UNION ALL SELECT 205595, 30246, 'creature_xp', '0'
    UNION ALL SELECT 205596, 30246, 'creature_health', '1000'
    UNION ALL SELECT 205597, 30246, 'creature_strength', '1000'
    UNION ALL SELECT 205598, 30246, 'creature_constitution', '1000'
    UNION ALL SELECT 205599, 30247, 'lair_cell', '5645595'
    UNION ALL SELECT 205600, 30247, 'lair_slot_positions', '-101.4,-100.3,-120.5;-99.1,-101.0,-119.8;-100.9,-100.2,-118.1'
    UNION ALL SELECT 205601, 30247, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 205602, 30247, 'lair_fix_position', '1'
    UNION ALL SELECT 205603, 30247, 'lair_invisible', '1'
    UNION ALL SELECT 205604, 30247, 'lair_wave_size', '3'
    UNION ALL SELECT 205605, 30247, 'lair_passive_waves', '3'
    UNION ALL SELECT 205606, 30247, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 205607, 30247, 'lair_creatures_respawn_delay', '300000'
    UNION ALL SELECT 205608, 30247, 'creature_xp', '0'
    UNION ALL SELECT 205609, 30247, 'creature_health', '1000'
    UNION ALL SELECT 205610, 30247, 'creature_strength', '1000'
    UNION ALL SELECT 205611, 30247, 'creature_constitution', '1000'
    UNION ALL SELECT 205612, 30248, 'lair_cell', '5645595'
    UNION ALL SELECT 205613, 30248, 'lair_slot_positions', '-85.4,-101.0,-107.5'
    UNION ALL SELECT 205614, 30248, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 205615, 30248, 'lair_fix_position', '1'
    UNION ALL SELECT 205616, 30248, 'lair_invisible', '1'
    UNION ALL SELECT 205617, 30248, 'lair_wave_size', '1'
    UNION ALL SELECT 205618, 30248, 'lair_passive_waves', '3'
    UNION ALL SELECT 205619, 30248, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 205620, 30248, 'lair_creatures_respawn_delay', '300000'
    UNION ALL SELECT 205621, 30248, 'creature_xp', '0'
    UNION ALL SELECT 205622, 30248, 'creature_health', '1000'
    UNION ALL SELECT 205623, 30248, 'creature_strength', '1000'
    UNION ALL SELECT 205624, 30248, 'creature_constitution', '1000'
    UNION ALL SELECT 205625, 30249, 'lair_cell', '5126272'
    UNION ALL SELECT 205626, 30249, 'lair_slot_positions', '-3.8,0.2,0.0'
    UNION ALL SELECT 205627, 30249, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 205628, 30249, 'lair_fix_position', '1'
    UNION ALL SELECT 205629, 30249, 'lair_invisible', '1'
    UNION ALL SELECT 205630, 30249, 'lair_wave_size', '1'
    UNION ALL SELECT 205631, 30249, 'lair_passive_waves', '3'
    UNION ALL SELECT 205632, 30249, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 205633, 30249, 'lair_creatures_respawn_delay', '300000'
    UNION ALL SELECT 205634, 30249, 'creature_xp', '0'
    UNION ALL SELECT 205635, 30249, 'creature_health', '1000'
    UNION ALL SELECT 205636, 30249, 'creature_strength', '1000'
    UNION ALL SELECT 205637, 30249, 'creature_constitution', '1000'
    UNION ALL SELECT 205638, 30250, 'lair_cell', '5126275'
    UNION ALL SELECT 205639, 30250, 'lair_slot_positions', '-16.0,-12.0,43.5;-13.7,-12.0,44.2'
    UNION ALL SELECT 205640, 30250, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 205641, 30250, 'lair_fix_position', '1'
    UNION ALL SELECT 205642, 30250, 'lair_invisible', '1'
    UNION ALL SELECT 205643, 30250, 'lair_wave_size', '2'
    UNION ALL SELECT 205644, 30250, 'lair_passive_waves', '3'
    UNION ALL SELECT 205645, 30250, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 205646, 30250, 'lair_creatures_respawn_delay', '300000'
    UNION ALL SELECT 205647, 30250, 'creature_xp', '0'
    UNION ALL SELECT 205648, 30250, 'creature_health', '1000'
    UNION ALL SELECT 205649, 30250, 'creature_strength', '1000'
    UNION ALL SELECT 205650, 30250, 'creature_constitution', '1000'
    UNION ALL SELECT 205651, 30251, 'lair_cell', '5126275'
    UNION ALL SELECT 205652, 30251, 'lair_slot_positions', '0.0,-12.0,28.5;2.3,-12.0,29.2'
    UNION ALL SELECT 205653, 30251, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 205654, 30251, 'lair_fix_position', '1'
    UNION ALL SELECT 205655, 30251, 'lair_invisible', '1'
    UNION ALL SELECT 205656, 30251, 'lair_wave_size', '2'
    UNION ALL SELECT 205657, 30251, 'lair_passive_waves', '3'
    UNION ALL SELECT 205658, 30251, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 205659, 30251, 'lair_creatures_respawn_delay', '300000'
    UNION ALL SELECT 205660, 30251, 'creature_xp', '0'
    UNION ALL SELECT 205661, 30251, 'creature_health', '1000'
    UNION ALL SELECT 205662, 30251, 'creature_strength', '1000'
    UNION ALL SELECT 205663, 30251, 'creature_constitution', '1000'
    UNION ALL SELECT 205664, 30252, 'lair_cell', '5126275'
    UNION ALL SELECT 205665, 30252, 'lair_slot_positions', '0.0,-12.0,56.5;2.3,-12.0,57.2'
    UNION ALL SELECT 205666, 30252, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 205667, 30252, 'lair_fix_position', '1'
    UNION ALL SELECT 205668, 30252, 'lair_invisible', '1'
    UNION ALL SELECT 205669, 30252, 'lair_wave_size', '2'
    UNION ALL SELECT 205670, 30252, 'lair_passive_waves', '3'
    UNION ALL SELECT 205671, 30252, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 205672, 30252, 'lair_creatures_respawn_delay', '300000'
    UNION ALL SELECT 205673, 30252, 'creature_xp', '0'
    UNION ALL SELECT 205674, 30252, 'creature_health', '1000'
    UNION ALL SELECT 205675, 30252, 'creature_strength', '1000'
    UNION ALL SELECT 205676, 30252, 'creature_constitution', '1000'
    UNION ALL SELECT 205677, 30253, 'lair_cell', '5126277'
    UNION ALL SELECT 205678, 30253, 'lair_slot_positions', '-73.7,-20.0,27.5;-71.4,-20.0,28.2'
    UNION ALL SELECT 205679, 30253, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 205680, 30253, 'lair_fix_position', '1'
    UNION ALL SELECT 205681, 30253, 'lair_invisible', '1'
    UNION ALL SELECT 205682, 30253, 'lair_wave_size', '2'
    UNION ALL SELECT 205683, 30253, 'lair_passive_waves', '3'
    UNION ALL SELECT 205684, 30253, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 205685, 30253, 'lair_creatures_respawn_delay', '300000'
    UNION ALL SELECT 205686, 30253, 'creature_xp', '0'
    UNION ALL SELECT 205687, 30253, 'creature_health', '1000'
    UNION ALL SELECT 205688, 30253, 'creature_strength', '1000'
    UNION ALL SELECT 205689, 30253, 'creature_constitution', '1000'
    UNION ALL SELECT 205690, 30254, 'lair_cell', '5126277'
    UNION ALL SELECT 205691, 30254, 'lair_slot_positions', '-73.7,-20.0,57.5;-71.4,-20.0,58.2;-73.2,-20.0,59.8'
    UNION ALL SELECT 205692, 30254, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 205693, 30254, 'lair_fix_position', '1'
    UNION ALL SELECT 205694, 30254, 'lair_invisible', '1'
    UNION ALL SELECT 205695, 30254, 'lair_wave_size', '3'
    UNION ALL SELECT 205696, 30254, 'lair_passive_waves', '3'
    UNION ALL SELECT 205697, 30254, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 205698, 30254, 'lair_creatures_respawn_delay', '300000'
    UNION ALL SELECT 205699, 30254, 'creature_xp', '0'
    UNION ALL SELECT 205700, 30254, 'creature_health', '1000'
    UNION ALL SELECT 205701, 30254, 'creature_strength', '1000'
    UNION ALL SELECT 205702, 30254, 'creature_constitution', '1000'
    UNION ALL SELECT 205703, 30255, 'lair_cell', '5126277'
    UNION ALL SELECT 205704, 30255, 'lair_slot_positions', '-54.7,-20.0,65.5'
    UNION ALL SELECT 205705, 30255, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 205706, 30255, 'lair_fix_position', '1'
    UNION ALL SELECT 205707, 30255, 'lair_invisible', '1'
    UNION ALL SELECT 205708, 30255, 'lair_wave_size', '1'
    UNION ALL SELECT 205709, 30255, 'lair_passive_waves', '3'
    UNION ALL SELECT 205710, 30255, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 205711, 30255, 'lair_creatures_respawn_delay', '300000'
    UNION ALL SELECT 205712, 30255, 'creature_xp', '0'
    UNION ALL SELECT 205713, 30255, 'creature_health', '1000'
    UNION ALL SELECT 205714, 30255, 'creature_strength', '1000'
    UNION ALL SELECT 205715, 30255, 'creature_constitution', '1000'
    UNION ALL SELECT 205716, 30256, 'lair_cell', '5126278'
    UNION ALL SELECT 205717, 30256, 'lair_slot_positions', '-74.7,-20.0,11.8;-72.4,-20.0,12.5'
    UNION ALL SELECT 205718, 30256, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 205719, 30256, 'lair_fix_position', '1'
    UNION ALL SELECT 205720, 30256, 'lair_invisible', '1'
    UNION ALL SELECT 205721, 30256, 'lair_wave_size', '2'
    UNION ALL SELECT 205722, 30256, 'lair_passive_waves', '3'
    UNION ALL SELECT 205723, 30256, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 205724, 30256, 'lair_creatures_respawn_delay', '300000'
    UNION ALL SELECT 205725, 30256, 'creature_xp', '0'
    UNION ALL SELECT 205726, 30256, 'creature_health', '1000'
    UNION ALL SELECT 205727, 30256, 'creature_strength', '1000'
    UNION ALL SELECT 205728, 30256, 'creature_constitution', '1000'
    UNION ALL SELECT 205729, 30257, 'lair_cell', '5126279'
    UNION ALL SELECT 205730, 30257, 'lair_slot_positions', '-74.7,-20.0,79.5;-72.4,-20.0,80.2'
    UNION ALL SELECT 205731, 30257, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 205732, 30257, 'lair_fix_position', '1'
    UNION ALL SELECT 205733, 30257, 'lair_invisible', '1'
    UNION ALL SELECT 205734, 30257, 'lair_wave_size', '2'
    UNION ALL SELECT 205735, 30257, 'lair_passive_waves', '3'
    UNION ALL SELECT 205736, 30257, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 205737, 30257, 'lair_creatures_respawn_delay', '300000'
    UNION ALL SELECT 205738, 30257, 'creature_xp', '0'
    UNION ALL SELECT 205739, 30257, 'creature_health', '1000'
    UNION ALL SELECT 205740, 30257, 'creature_strength', '1000'
    UNION ALL SELECT 205741, 30257, 'creature_constitution', '1000'
    UNION ALL SELECT 205742, 30258, 'lair_cell', '5126280'
    UNION ALL SELECT 205743, 30258, 'lair_slot_positions', '34.2,-12.0,46.5;36.5,-12.0,47.2'
    UNION ALL SELECT 205744, 30258, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 205745, 30258, 'lair_fix_position', '1'
    UNION ALL SELECT 205746, 30258, 'lair_invisible', '1'
    UNION ALL SELECT 205747, 30258, 'lair_wave_size', '2'
    UNION ALL SELECT 205748, 30258, 'lair_passive_waves', '3'
    UNION ALL SELECT 205749, 30258, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 205750, 30258, 'lair_creatures_respawn_delay', '300000'
    UNION ALL SELECT 205751, 30258, 'creature_xp', '0'
    UNION ALL SELECT 205752, 30258, 'creature_health', '1000'
    UNION ALL SELECT 205753, 30258, 'creature_strength', '1000'
    UNION ALL SELECT 205754, 30258, 'creature_constitution', '1000'
    UNION ALL SELECT 205755, 30259, 'lair_cell', '5126281'
    UNION ALL SELECT 205756, 30259, 'lair_slot_positions', '47.0,-12.0,81.5'
    UNION ALL SELECT 205757, 30259, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 205758, 30259, 'lair_fix_position', '1'
    UNION ALL SELECT 205759, 30259, 'lair_invisible', '1'
    UNION ALL SELECT 205760, 30259, 'lair_wave_size', '1'
    UNION ALL SELECT 205761, 30259, 'lair_passive_waves', '3'
    UNION ALL SELECT 205762, 30259, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 205763, 30259, 'lair_creatures_respawn_delay', '300000'
    UNION ALL SELECT 205764, 30259, 'creature_xp', '0'
    UNION ALL SELECT 205765, 30259, 'creature_health', '1000'
    UNION ALL SELECT 205766, 30259, 'creature_strength', '1000'
    UNION ALL SELECT 205767, 30259, 'creature_constitution', '1000'
    UNION ALL SELECT 205768, 30260, 'lair_cell', '5126282'
    UNION ALL SELECT 205769, 30260, 'lair_slot_positions', '47.0,-12.0,57.5;54.0,-12.0,58.2'
    UNION ALL SELECT 205770, 30260, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 205771, 30260, 'lair_fix_position', '1'
    UNION ALL SELECT 205772, 30260, 'lair_invisible', '1'
    UNION ALL SELECT 205773, 30260, 'lair_wave_size', '2'
    UNION ALL SELECT 205774, 30260, 'lair_passive_waves', '3'
    UNION ALL SELECT 205775, 30260, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 205776, 30260, 'lair_creatures_respawn_delay', '300000'
    UNION ALL SELECT 205777, 30260, 'creature_xp', '0'
    UNION ALL SELECT 205778, 30260, 'creature_health', '1000'
    UNION ALL SELECT 205779, 30260, 'creature_strength', '1000'
    UNION ALL SELECT 205780, 30260, 'creature_constitution', '1000'
    UNION ALL SELECT 205781, 30261, 'lair_cell', '5126283'
    UNION ALL SELECT 205782, 30261, 'lair_slot_positions', '15.3,-20.0,121.5;17.6,-20.0,122.2;15.8,-20.0,123.8'
    UNION ALL SELECT 205783, 30261, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 205784, 30261, 'lair_fix_position', '1'
    UNION ALL SELECT 205785, 30261, 'lair_invisible', '1'
    UNION ALL SELECT 205786, 30261, 'lair_wave_size', '3'
    UNION ALL SELECT 205787, 30261, 'lair_passive_waves', '3'
    UNION ALL SELECT 205788, 30261, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 205789, 30261, 'lair_creatures_respawn_delay', '300000'
    UNION ALL SELECT 205790, 30261, 'creature_xp', '0'
    UNION ALL SELECT 205791, 30261, 'creature_health', '1000'
    UNION ALL SELECT 205792, 30261, 'creature_strength', '1000'
    UNION ALL SELECT 205793, 30261, 'creature_constitution', '1000'
    UNION ALL SELECT 205794, 30262, 'lair_cell', '5126283'
    UNION ALL SELECT 205795, 30262, 'lair_slot_positions', '17.3,-20.0,142.5;19.6,-20.0,143.2'
    UNION ALL SELECT 205796, 30262, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 205797, 30262, 'lair_fix_position', '1'
    UNION ALL SELECT 205798, 30262, 'lair_invisible', '1'
    UNION ALL SELECT 205799, 30262, 'lair_wave_size', '2'
    UNION ALL SELECT 205800, 30262, 'lair_passive_waves', '3'
    UNION ALL SELECT 205801, 30262, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 205802, 30262, 'lair_creatures_respawn_delay', '300000'
    UNION ALL SELECT 205803, 30262, 'creature_xp', '0'
    UNION ALL SELECT 205804, 30262, 'creature_health', '1000'
    UNION ALL SELECT 205805, 30262, 'creature_strength', '1000'
    UNION ALL SELECT 205806, 30262, 'creature_constitution', '1000'
    UNION ALL SELECT 205807, 30263, 'lair_cell', '5126283'
    UNION ALL SELECT 205808, 30263, 'lair_slot_positions', '33.3,-20.0,131.5'
    UNION ALL SELECT 205809, 30263, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 205810, 30263, 'lair_fix_position', '1'
    UNION ALL SELECT 205811, 30263, 'lair_invisible', '1'
    UNION ALL SELECT 205812, 30263, 'lair_wave_size', '1'
    UNION ALL SELECT 205813, 30263, 'lair_passive_waves', '3'
    UNION ALL SELECT 205814, 30263, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 205815, 30263, 'lair_creatures_respawn_delay', '300000'
    UNION ALL SELECT 205816, 30263, 'creature_xp', '0'
    UNION ALL SELECT 205817, 30263, 'creature_health', '1000'
    UNION ALL SELECT 205818, 30263, 'creature_strength', '1000'
    UNION ALL SELECT 205819, 30263, 'creature_constitution', '1000'
    UNION ALL SELECT 205820, 30264, 'lair_cell', '5126284'
    UNION ALL SELECT 205821, 30264, 'lair_slot_positions', '20.0,-12.0,-0.2;22.3,-12.0,0.5;20.5,-12.0,2.1'
    UNION ALL SELECT 205822, 30264, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 205823, 30264, 'lair_fix_position', '1'
    UNION ALL SELECT 205824, 30264, 'lair_invisible', '1'
    UNION ALL SELECT 205825, 30264, 'lair_wave_size', '3'
    UNION ALL SELECT 205826, 30264, 'lair_passive_waves', '3'
    UNION ALL SELECT 205827, 30264, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 205828, 30264, 'lair_creatures_respawn_delay', '300000'
    UNION ALL SELECT 205829, 30264, 'creature_xp', '0'
    UNION ALL SELECT 205830, 30264, 'creature_health', '1000'
    UNION ALL SELECT 205831, 30264, 'creature_strength', '1000'
    UNION ALL SELECT 205832, 30264, 'creature_constitution', '1000'
    UNION ALL SELECT 205833, 30265, 'lair_cell', '5126286'
    UNION ALL SELECT 205834, 30265, 'lair_slot_positions', '-20.0,-20.0,-0.2;-17.7,-20.0,0.5'
    UNION ALL SELECT 205835, 30265, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 205836, 30265, 'lair_fix_position', '1'
    UNION ALL SELECT 205837, 30265, 'lair_invisible', '1'
    UNION ALL SELECT 205838, 30265, 'lair_wave_size', '2'
    UNION ALL SELECT 205839, 30265, 'lair_passive_waves', '3'
    UNION ALL SELECT 205840, 30265, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 205841, 30265, 'lair_creatures_respawn_delay', '300000'
    UNION ALL SELECT 205842, 30265, 'creature_xp', '0'
    UNION ALL SELECT 205843, 30265, 'creature_health', '1000'
    UNION ALL SELECT 205844, 30265, 'creature_strength', '1000'
    UNION ALL SELECT 205845, 30265, 'creature_constitution', '1000'
    UNION ALL SELECT 205846, 30266, 'lair_cell', '5126288'
    UNION ALL SELECT 205847, 30266, 'lair_slot_positions', '-30.8,-20.0,17.5'
    UNION ALL SELECT 205848, 30266, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 205849, 30266, 'lair_fix_position', '1'
    UNION ALL SELECT 205850, 30266, 'lair_invisible', '1'
    UNION ALL SELECT 205851, 30266, 'lair_wave_size', '1'
    UNION ALL SELECT 205852, 30266, 'lair_passive_waves', '3'
    UNION ALL SELECT 205853, 30266, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 205854, 30266, 'lair_creatures_respawn_delay', '300000'
    UNION ALL SELECT 205855, 30266, 'creature_xp', '0'
    UNION ALL SELECT 205856, 30266, 'creature_health', '1000'
    UNION ALL SELECT 205857, 30266, 'creature_strength', '1000'
    UNION ALL SELECT 205858, 30266, 'creature_constitution', '1000'
    UNION ALL SELECT 205859, 30267, 'lair_cell', '5126289'
    UNION ALL SELECT 205860, 30267, 'lair_slot_positions', '-34.7,-20.0,99.5;-32.4,-20.0,100.2'
    UNION ALL SELECT 205861, 30267, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 205862, 30267, 'lair_fix_position', '1'
    UNION ALL SELECT 205863, 30267, 'lair_invisible', '1'
    UNION ALL SELECT 205864, 30267, 'lair_wave_size', '2'
    UNION ALL SELECT 205865, 30267, 'lair_passive_waves', '3'
    UNION ALL SELECT 205866, 30267, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 205867, 30267, 'lair_creatures_respawn_delay', '300000'
    UNION ALL SELECT 205868, 30267, 'creature_xp', '0'
    UNION ALL SELECT 205869, 30267, 'creature_health', '1000'
    UNION ALL SELECT 205870, 30267, 'creature_strength', '1000'
    UNION ALL SELECT 205871, 30267, 'creature_constitution', '1000'
    UNION ALL SELECT 205872, 30268, 'lair_cell', '5126289'
    UNION ALL SELECT 205873, 30268, 'lair_slot_positions', '-34.7,-20.0,118.5'
    UNION ALL SELECT 205874, 30268, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 205875, 30268, 'lair_fix_position', '1'
    UNION ALL SELECT 205876, 30268, 'lair_invisible', '1'
    UNION ALL SELECT 205877, 30268, 'lair_wave_size', '1'
    UNION ALL SELECT 205878, 30268, 'lair_passive_waves', '3'
    UNION ALL SELECT 205879, 30268, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 205880, 30268, 'lair_creatures_respawn_delay', '300000'
    UNION ALL SELECT 205881, 30268, 'creature_xp', '0'
    UNION ALL SELECT 205882, 30268, 'creature_health', '1000'
    UNION ALL SELECT 205883, 30268, 'creature_strength', '1000'
    UNION ALL SELECT 205884, 30268, 'creature_constitution', '1000'
  ) v INNER JOIN attributes a ON (a.name = v.name);

SET FOREIGN_KEY_CHECKS = @park_checks;

INSERT INTO config_zone_scripts (planet_id, file, priority)
  SELECT 4, 'script/quests/nym/park.cs', 0 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM config_zone_scripts WHERE planet_id = 4 AND file = 'script/quests/nym/park.cs');

