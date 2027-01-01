-- The Corellian Corvette (docs/CORVETTE.md), written by tools/reference/corvette_sql.py: edit that, not this. What those say who send one there and fly one there and
-- who are prisoners there (keys of the client's texts), the papers to look for, who is aboard the three kinds of ship and where, the landspeeder AV-21, whose schematic is
-- the reward. data/script/quests/corvette does the rest, in the copies of migration 392.
--
-- Needs migrations 240, 243, 367, 381 and 392. Safe to run twice; without it the givers have nothing to say and nobody gets there.
USE swganh;

-- who is there
INSERT IGNORE INTO non_persistent_npcs (id, family, species_id, loot_group_id, type, stf_variable_id, stf_file_id, level, faction, posture, moodID, state, scale) VALUES
  (25601, 8, 1, 1, 'object/mobile/shared_dressed_corvette_imperial_velso.iff', 'human_base_male', 'npc_name', 1, 1, 0, 0, 0, 1),
  (25602, 8, 1, 1, 'object/mobile/shared_dressed_corvette_imperial_darkstone.iff', 'human_base_male', 'npc_name', 1, 1, 0, 0, 0, 1),
  (25603, 8, 1, 1, 'object/mobile/shared_dressed_lieutenant_lance.iff', 'human_base_male', 'npc_name', 1, 1, 0, 0, 0, 1),
  (25604, 8, 1, 1, 'object/mobile/shared_dressed_imperial_officer_m.iff', 'pilot', 'mob/creature_names', 1, 1, 0, 0, 0, 1),
  (25605, 8, 1, 1, 'object/mobile/shared_klaatu.iff', 'klaatu', 'mob/creature_names', 1, 1, 0, 0, 0, 1),
  (25606, 8, 1, 1, 'object/mobile/shared_dressed_rebel_pilot_human_male_01.iff', 'prisoner', 'mob/creature_names', 1, 1, 0, 0, 0, 1),
  (25607, 8, 1, 1, 'object/mobile/shared_dressed_rebel_crewman_human_male_01.iff', 'prisoner', 'mob/creature_names', 1, 1, 0, 0, 0, 1),
  (25608, 8, 1, 1, 'object/mobile/shared_dressed_rebel_crewman_human_female_01.iff', 'prisoner', 'mob/creature_names', 1, 1, 0, 0, 0, 1),
  (25609, 8, 1, 1, 'object/mobile/shared_warren_scientist_s01.iff', 'prisoner', 'mob/creature_names', 1, 1, 0, 0, 0, 1),
  (25610, 8, 1, 1, 'object/mobile/shared_dressed_imperial_soldier_m.iff', 'prisoner', 'mob/creature_names', 1, 1, 0, 0, 0, 1),
  (25611, 8, 1, 1, 'object/mobile/shared_dressed_imperial_officer_m_2.iff', 'prisoner', 'mob/creature_names', 1, 1, 0, 0, 0, 1),
  (25612, 8, 1, 1, 'object/mobile/shared_dressed_criminal_assassin_human_male_01.iff', 'prisoner', 'mob/creature_names', 1, 1, 0, 0, 0, 1),
  (25613, 8, 1, 1, 'object/mobile/shared_dressed_criminal_smuggler_human_male_01.iff', 'prisoner', 'mob/creature_names', 1, 1, 0, 0, 0, 1),
  (25614, 8, 1, 1, 'object/mobile/shared_dressed_criminal_thug_rodian_male_01.iff', 'prisoner', 'mob/creature_names', 1, 1, 0, 0, 0, 1),
  (25615, 8, 1, 1, 'object/mobile/shared_r4.iff', 'r4', 'mob/creature_names', 1, 1, 0, 0, 0, 1),
  (25616, 8, 1, 1, 'object/mobile/shared_3po_protocol_droid.iff', 'protocol_droid_3po', 'mob/creature_names', 1, 1, 0, 0, 0, 1),
  (25617, 8, 1, 1, 'object/mobile/shared_dressed_corsec_pilot_human_male_01.iff', 'corsec_cadet_aggro', 'mob/creature_names', 71, 1, 0, 0, 0, 1),
  (25618, 8, 1, 1, 'object/mobile/shared_dressed_corsec_officer_human_male_01.iff', 'corsec_trooper_aggro', 'mob/creature_names', 86, 1, 0, 0, 0, 1),
  (25619, 8, 1, 1, 'object/mobile/shared_dressed_corsec_officer_human_female_01.iff', 'corsec_sergeant_aggro', 'mob/creature_names', 96, 1, 0, 0, 0, 1),
  (25620, 8, 1, 1, 'object/mobile/shared_dressed_corsec_detective_human_female_01.iff', 'corsec_agent_aggro', 'mob/creature_names', 105, 1, 0, 0, 0, 1),
  (25621, 8, 1, 1, 'object/mobile/shared_dressed_corsec_detective_human_male_01.iff', 'corsec_detective_aggro', 'mob/creature_names', 120, 1, 0, 0, 0, 1),
  (25622, 8, 1, 1, 'object/mobile/shared_dressed_corsec_officer_human_male_01.iff', 'corsec_master_sergeant_aggro', 'mob/creature_names', 140, 1, 0, 0, 0, 1),
  (25623, 8, 1, 1, 'object/mobile/shared_dressed_corsec_captain_human_female_01.iff', 'corsec_lieutenant_aggro', 'mob/creature_names', 160, 1, 0, 0, 0, 1),
  (25624, 8, 1, 1, 'object/mobile/shared_dressed_corsec_captain_human_male_01.iff', 'corsec_captain_aggro', 'mob/creature_names', 171, 1, 0, 0, 0, 1),
  (25625, 8, 1, 1, 'object/mobile/shared_dressed_corsec_captain_human_male_01.iff', 'corsec_major_aggro', 'mob/creature_names', 181, 1, 0, 0, 0, 1),
  (25626, 8, 1, 1, 'object/mobile/shared_dressed_corsec_captain_human_male_01.iff', 'corsec_chief_aggro', 'mob/creature_names', 200, 1, 0, 0, 0, 1),
  (25627, 8, 1, 1, 'object/mobile/shared_dressed_corsec_captain_human_male_01.iff', 'corsec_commissioner_aggro', 'mob/creature_names', 226, 1, 0, 0, 0, 1),
  (25628, 8, 1, 1, 'object/mobile/shared_battle_droid.iff', 'corsec_battle_droid', 'mob/creature_names', 134, 1, 0, 0, 0, 1),
  (25629, 8, 1, 1, 'object/mobile/shared_super_battle_droid.iff', 'corsec_super_battle_droid', 'mob/creature_names', 199, 1, 0, 0, 0, 1),
  (25630, 8, 1, 1, 'object/mobile/shared_dressed_stormtrooper_black_grey.iff', 'stormtrooper_novatrooper_cadet', 'mob/creature_names', 72, 3, 0, 0, 0, 1),
  (25631, 8, 1, 1, 'object/mobile/shared_dressed_stormtrooper_black_gold.iff', 'stormtrooper_novatrooper', 'mob/creature_names', 97, 3, 0, 0, 0, 1),
  (25632, 8, 1, 1, 'object/mobile/shared_dressed_stormtrooper_black_white.iff', 'stormtrooper_novatrooper_medic', 'mob/creature_names', 107, 3, 0, 0, 0, 1),
  (25633, 8, 1, 1, 'object/mobile/shared_dressed_stormtrooper_captain_black_gold.iff', 'stormtrooper_novatrooper_captain', 'mob/creature_names', 142, 3, 0, 0, 0, 1),
  (25634, 8, 1, 1, 'object/mobile/shared_dressed_stormtrooper_squad_leader_black_gold.iff', 'stormtrooper_novatrooper_elite', 'mob/creature_names', 162, 3, 0, 0, 0, 1),
  (25635, 8, 1, 1, 'object/mobile/shared_dressed_stormtrooper_commander_black_gold.iff', 'stormtrooper_novatrooper_elite_commander', 'mob/creature_names', 201, 3, 0, 0, 0, 1),
  (25636, 8, 1, 1, 'object/mobile/shared_dressed_stormtrooper_commander_black_black.iff', 'stormtrooper_dark_trooper_novatrooper', 'mob/creature_names', 228, 3, 0, 0, 0, 1),
  (25637, 8, 1, 1, 'object/mobile/shared_battle_droid.iff', 'battle_droid', 'mob/creature_names', 134, 3, 0, 0, 0, 1),
  (25638, 8, 1, 1, 'object/mobile/shared_super_battle_droid.iff', 'imperial_super_battle_droid', 'mob/creature_names', 199, 3, 0, 0, 0, 1),
  (25639, 8, 1, 1, 'object/mobile/shared_dressed_rebel_crewman_human_male_02.iff', 'corvette_rebel_ensign', 'mob/creature_names', 72, 2, 0, 0, 0, 1),
  (25640, 8, 1, 1, 'object/mobile/shared_dressed_rebel_crewman_human_female_02.iff', 'corvette_rebel_sailor', 'mob/creature_names', 86, 2, 0, 0, 0, 1),
  (25641, 8, 1, 1, 'object/mobile/shared_dressed_rebel_crewman_human_male_03.iff', 'corvette_rebel_engineer', 'mob/creature_names', 96, 2, 0, 0, 0, 1),
  (25642, 8, 1, 1, 'object/mobile/shared_dressed_rebel_corvette_commando_human_male_01.iff', 'corvette_rebel_commando', 'mob/creature_names', 107, 2, 0, 0, 0, 1),
  (25643, 8, 1, 1, 'object/mobile/shared_dressed_rebel_corvette_commando_human_female_01.iff', 'corvette_rebel_mate', 'mob/creature_names', 120, 2, 0, 0, 0, 1),
  (25644, 8, 1, 1, 'object/mobile/shared_dressed_rebel_lieutenant_colonel_human_male_01.iff', 'corvette_rebel_commandant', 'mob/creature_names', 151, 2, 0, 0, 0, 1),
  (25645, 8, 1, 1, 'object/mobile/shared_dressed_rebel_brigadier_general_moncal_female.iff', 'corvette_rebel_commodore', 'mob/creature_names', 181, 2, 0, 0, 0, 1),
  (25646, 8, 1, 1, 'object/mobile/shared_dressed_rebel_general_moncal_male_01.iff', 'corvette_rebel_rear_admiral', 'mob/creature_names', 200, 2, 0, 0, 0, 1),
  (25647, 8, 1, 1, 'object/mobile/shared_dressed_rebel_high_general_moncal_male_01.iff', 'corvette_rebel_admiral', 'mob/creature_names', 226, 2, 0, 0, 0, 1),
  (25648, 8, 1, 1, 'object/mobile/shared_dressed_rebel_corvette_commando_rodian_male_01.iff', 'corvette_rebel_commando', 'mob/creature_names', 107, 2, 0, 0, 0, 1),
  (25649, 8, 1, 1, 'object/mobile/shared_battle_droid.iff', 'battle_droid', 'mob/creature_names', 134, 2, 0, 0, 0, 1),
  (25650, 8, 1, 1, 'object/mobile/shared_super_battle_droid.iff', 'rebel_super_battle_droid', 'mob/creature_names', 199, 2, 0, 0, 0, 1);

INSERT IGNORE INTO non_persistent_npc_attributes (npc_id, attribute_id, value, `order`)
  SELECT v.id, a.id, v.value, 0 FROM (
    SELECT 25601 AS id, 'creature_health' AS name, '3000' AS value
    UNION ALL SELECT 25601, 'creature_action', '3000'
    UNION ALL SELECT 25601, 'creature_mind', '3000'
    UNION ALL SELECT 25601, 'creature_constitution', '3000'
    UNION ALL SELECT 25601, 'creature_focus', '3000'
    UNION ALL SELECT 25601, 'creature_quickness', '3000'
    UNION ALL SELECT 25601, 'creature_stamina', '3000'
    UNION ALL SELECT 25601, 'creature_strength', '3000'
    UNION ALL SELECT 25601, 'creature_willpower', '3000'
    UNION ALL SELECT 25601, 'creature_ham_min', '3000'
    UNION ALL SELECT 25601, 'creature_ham_max', '3000'
    UNION ALL SELECT 25601, 'creature_is_roaming', '0'
    UNION ALL SELECT 25601, 'creature_is_aggressive', '0'
    UNION ALL SELECT 25601, 'base_conversation', '2996'
    UNION ALL SELECT 25602, 'creature_health', '3000'
    UNION ALL SELECT 25602, 'creature_action', '3000'
    UNION ALL SELECT 25602, 'creature_mind', '3000'
    UNION ALL SELECT 25602, 'creature_constitution', '3000'
    UNION ALL SELECT 25602, 'creature_focus', '3000'
    UNION ALL SELECT 25602, 'creature_quickness', '3000'
    UNION ALL SELECT 25602, 'creature_stamina', '3000'
    UNION ALL SELECT 25602, 'creature_strength', '3000'
    UNION ALL SELECT 25602, 'creature_willpower', '3000'
    UNION ALL SELECT 25602, 'creature_ham_min', '3000'
    UNION ALL SELECT 25602, 'creature_ham_max', '3000'
    UNION ALL SELECT 25602, 'creature_is_roaming', '0'
    UNION ALL SELECT 25602, 'creature_is_aggressive', '0'
    UNION ALL SELECT 25602, 'base_conversation', '2995'
    UNION ALL SELECT 25603, 'creature_health', '3000'
    UNION ALL SELECT 25603, 'creature_action', '3000'
    UNION ALL SELECT 25603, 'creature_mind', '3000'
    UNION ALL SELECT 25603, 'creature_constitution', '3000'
    UNION ALL SELECT 25603, 'creature_focus', '3000'
    UNION ALL SELECT 25603, 'creature_quickness', '3000'
    UNION ALL SELECT 25603, 'creature_stamina', '3000'
    UNION ALL SELECT 25603, 'creature_strength', '3000'
    UNION ALL SELECT 25603, 'creature_willpower', '3000'
    UNION ALL SELECT 25603, 'creature_ham_min', '3000'
    UNION ALL SELECT 25603, 'creature_ham_max', '3000'
    UNION ALL SELECT 25603, 'creature_is_roaming', '0'
    UNION ALL SELECT 25603, 'creature_is_aggressive', '0'
    UNION ALL SELECT 25603, 'base_conversation', '3000'
    UNION ALL SELECT 25604, 'creature_health', '3000'
    UNION ALL SELECT 25604, 'creature_action', '3000'
    UNION ALL SELECT 25604, 'creature_mind', '3000'
    UNION ALL SELECT 25604, 'creature_constitution', '3000'
    UNION ALL SELECT 25604, 'creature_focus', '3000'
    UNION ALL SELECT 25604, 'creature_quickness', '3000'
    UNION ALL SELECT 25604, 'creature_stamina', '3000'
    UNION ALL SELECT 25604, 'creature_strength', '3000'
    UNION ALL SELECT 25604, 'creature_willpower', '3000'
    UNION ALL SELECT 25604, 'creature_ham_min', '3000'
    UNION ALL SELECT 25604, 'creature_ham_max', '3000'
    UNION ALL SELECT 25604, 'creature_is_roaming', '0'
    UNION ALL SELECT 25604, 'creature_is_aggressive', '0'
    UNION ALL SELECT 25604, 'base_conversation', '3001'
    UNION ALL SELECT 25605, 'creature_health', '3000'
    UNION ALL SELECT 25605, 'creature_action', '3000'
    UNION ALL SELECT 25605, 'creature_mind', '3000'
    UNION ALL SELECT 25605, 'creature_constitution', '3000'
    UNION ALL SELECT 25605, 'creature_focus', '3000'
    UNION ALL SELECT 25605, 'creature_quickness', '3000'
    UNION ALL SELECT 25605, 'creature_stamina', '3000'
    UNION ALL SELECT 25605, 'creature_strength', '3000'
    UNION ALL SELECT 25605, 'creature_willpower', '3000'
    UNION ALL SELECT 25605, 'creature_ham_min', '3000'
    UNION ALL SELECT 25605, 'creature_ham_max', '3000'
    UNION ALL SELECT 25605, 'creature_is_roaming', '0'
    UNION ALL SELECT 25605, 'creature_is_aggressive', '0'
    UNION ALL SELECT 25605, 'base_conversation', '3002'
    UNION ALL SELECT 25606, 'creature_health', '3000'
    UNION ALL SELECT 25606, 'creature_action', '3000'
    UNION ALL SELECT 25606, 'creature_mind', '3000'
    UNION ALL SELECT 25606, 'creature_constitution', '3000'
    UNION ALL SELECT 25606, 'creature_focus', '3000'
    UNION ALL SELECT 25606, 'creature_quickness', '3000'
    UNION ALL SELECT 25606, 'creature_stamina', '3000'
    UNION ALL SELECT 25606, 'creature_strength', '3000'
    UNION ALL SELECT 25606, 'creature_willpower', '3000'
    UNION ALL SELECT 25606, 'creature_ham_min', '3000'
    UNION ALL SELECT 25606, 'creature_ham_max', '3000'
    UNION ALL SELECT 25606, 'creature_is_roaming', '0'
    UNION ALL SELECT 25606, 'creature_is_aggressive', '0'
    UNION ALL SELECT 25606, 'base_conversation', '3003'
    UNION ALL SELECT 25607, 'creature_health', '3000'
    UNION ALL SELECT 25607, 'creature_action', '3000'
    UNION ALL SELECT 25607, 'creature_mind', '3000'
    UNION ALL SELECT 25607, 'creature_constitution', '3000'
    UNION ALL SELECT 25607, 'creature_focus', '3000'
    UNION ALL SELECT 25607, 'creature_quickness', '3000'
    UNION ALL SELECT 25607, 'creature_stamina', '3000'
    UNION ALL SELECT 25607, 'creature_strength', '3000'
    UNION ALL SELECT 25607, 'creature_willpower', '3000'
    UNION ALL SELECT 25607, 'creature_ham_min', '3000'
    UNION ALL SELECT 25607, 'creature_ham_max', '3000'
    UNION ALL SELECT 25607, 'creature_is_roaming', '0'
    UNION ALL SELECT 25607, 'creature_is_aggressive', '0'
    UNION ALL SELECT 25607, 'base_conversation', '3006'
    UNION ALL SELECT 25608, 'creature_health', '3000'
    UNION ALL SELECT 25608, 'creature_action', '3000'
    UNION ALL SELECT 25608, 'creature_mind', '3000'
    UNION ALL SELECT 25608, 'creature_constitution', '3000'
    UNION ALL SELECT 25608, 'creature_focus', '3000'
    UNION ALL SELECT 25608, 'creature_quickness', '3000'
    UNION ALL SELECT 25608, 'creature_stamina', '3000'
    UNION ALL SELECT 25608, 'creature_strength', '3000'
    UNION ALL SELECT 25608, 'creature_willpower', '3000'
    UNION ALL SELECT 25608, 'creature_ham_min', '3000'
    UNION ALL SELECT 25608, 'creature_ham_max', '3000'
    UNION ALL SELECT 25608, 'creature_is_roaming', '0'
    UNION ALL SELECT 25608, 'creature_is_aggressive', '0'
    UNION ALL SELECT 25608, 'base_conversation', '3007'
    UNION ALL SELECT 25609, 'creature_health', '3000'
    UNION ALL SELECT 25609, 'creature_action', '3000'
    UNION ALL SELECT 25609, 'creature_mind', '3000'
    UNION ALL SELECT 25609, 'creature_constitution', '3000'
    UNION ALL SELECT 25609, 'creature_focus', '3000'
    UNION ALL SELECT 25609, 'creature_quickness', '3000'
    UNION ALL SELECT 25609, 'creature_stamina', '3000'
    UNION ALL SELECT 25609, 'creature_strength', '3000'
    UNION ALL SELECT 25609, 'creature_willpower', '3000'
    UNION ALL SELECT 25609, 'creature_ham_min', '3000'
    UNION ALL SELECT 25609, 'creature_ham_max', '3000'
    UNION ALL SELECT 25609, 'creature_is_roaming', '0'
    UNION ALL SELECT 25609, 'creature_is_aggressive', '0'
    UNION ALL SELECT 25609, 'base_conversation', '3004'
    UNION ALL SELECT 25610, 'creature_health', '3000'
    UNION ALL SELECT 25610, 'creature_action', '3000'
    UNION ALL SELECT 25610, 'creature_mind', '3000'
    UNION ALL SELECT 25610, 'creature_constitution', '3000'
    UNION ALL SELECT 25610, 'creature_focus', '3000'
    UNION ALL SELECT 25610, 'creature_quickness', '3000'
    UNION ALL SELECT 25610, 'creature_stamina', '3000'
    UNION ALL SELECT 25610, 'creature_strength', '3000'
    UNION ALL SELECT 25610, 'creature_willpower', '3000'
    UNION ALL SELECT 25610, 'creature_ham_min', '3000'
    UNION ALL SELECT 25610, 'creature_ham_max', '3000'
    UNION ALL SELECT 25610, 'creature_is_roaming', '0'
    UNION ALL SELECT 25610, 'creature_is_aggressive', '0'
    UNION ALL SELECT 25610, 'base_conversation', '3008'
    UNION ALL SELECT 25611, 'creature_health', '3000'
    UNION ALL SELECT 25611, 'creature_action', '3000'
    UNION ALL SELECT 25611, 'creature_mind', '3000'
    UNION ALL SELECT 25611, 'creature_constitution', '3000'
    UNION ALL SELECT 25611, 'creature_focus', '3000'
    UNION ALL SELECT 25611, 'creature_quickness', '3000'
    UNION ALL SELECT 25611, 'creature_stamina', '3000'
    UNION ALL SELECT 25611, 'creature_strength', '3000'
    UNION ALL SELECT 25611, 'creature_willpower', '3000'
    UNION ALL SELECT 25611, 'creature_ham_min', '3000'
    UNION ALL SELECT 25611, 'creature_ham_max', '3000'
    UNION ALL SELECT 25611, 'creature_is_roaming', '0'
    UNION ALL SELECT 25611, 'creature_is_aggressive', '0'
    UNION ALL SELECT 25611, 'base_conversation', '3009'
    UNION ALL SELECT 25612, 'creature_health', '3000'
    UNION ALL SELECT 25612, 'creature_action', '3000'
    UNION ALL SELECT 25612, 'creature_mind', '3000'
    UNION ALL SELECT 25612, 'creature_constitution', '3000'
    UNION ALL SELECT 25612, 'creature_focus', '3000'
    UNION ALL SELECT 25612, 'creature_quickness', '3000'
    UNION ALL SELECT 25612, 'creature_stamina', '3000'
    UNION ALL SELECT 25612, 'creature_strength', '3000'
    UNION ALL SELECT 25612, 'creature_willpower', '3000'
    UNION ALL SELECT 25612, 'creature_ham_min', '3000'
    UNION ALL SELECT 25612, 'creature_ham_max', '3000'
    UNION ALL SELECT 25612, 'creature_is_roaming', '0'
    UNION ALL SELECT 25612, 'creature_is_aggressive', '0'
    UNION ALL SELECT 25612, 'base_conversation', '3005'
    UNION ALL SELECT 25613, 'creature_health', '3000'
    UNION ALL SELECT 25613, 'creature_action', '3000'
    UNION ALL SELECT 25613, 'creature_mind', '3000'
    UNION ALL SELECT 25613, 'creature_constitution', '3000'
    UNION ALL SELECT 25613, 'creature_focus', '3000'
    UNION ALL SELECT 25613, 'creature_quickness', '3000'
    UNION ALL SELECT 25613, 'creature_stamina', '3000'
    UNION ALL SELECT 25613, 'creature_strength', '3000'
    UNION ALL SELECT 25613, 'creature_willpower', '3000'
    UNION ALL SELECT 25613, 'creature_ham_min', '3000'
    UNION ALL SELECT 25613, 'creature_ham_max', '3000'
    UNION ALL SELECT 25613, 'creature_is_roaming', '0'
    UNION ALL SELECT 25613, 'creature_is_aggressive', '0'
    UNION ALL SELECT 25613, 'base_conversation', '3010'
    UNION ALL SELECT 25614, 'creature_health', '3000'
    UNION ALL SELECT 25614, 'creature_action', '3000'
    UNION ALL SELECT 25614, 'creature_mind', '3000'
    UNION ALL SELECT 25614, 'creature_constitution', '3000'
    UNION ALL SELECT 25614, 'creature_focus', '3000'
    UNION ALL SELECT 25614, 'creature_quickness', '3000'
    UNION ALL SELECT 25614, 'creature_stamina', '3000'
    UNION ALL SELECT 25614, 'creature_strength', '3000'
    UNION ALL SELECT 25614, 'creature_willpower', '3000'
    UNION ALL SELECT 25614, 'creature_ham_min', '3000'
    UNION ALL SELECT 25614, 'creature_ham_max', '3000'
    UNION ALL SELECT 25614, 'creature_is_roaming', '0'
    UNION ALL SELECT 25614, 'creature_is_aggressive', '0'
    UNION ALL SELECT 25614, 'base_conversation', '3011'
    UNION ALL SELECT 25615, 'creature_health', '3000'
    UNION ALL SELECT 25615, 'creature_action', '3000'
    UNION ALL SELECT 25615, 'creature_mind', '3000'
    UNION ALL SELECT 25615, 'creature_constitution', '3000'
    UNION ALL SELECT 25615, 'creature_focus', '3000'
    UNION ALL SELECT 25615, 'creature_quickness', '3000'
    UNION ALL SELECT 25615, 'creature_stamina', '3000'
    UNION ALL SELECT 25615, 'creature_strength', '3000'
    UNION ALL SELECT 25615, 'creature_willpower', '3000'
    UNION ALL SELECT 25615, 'creature_ham_min', '3000'
    UNION ALL SELECT 25615, 'creature_ham_max', '3000'
    UNION ALL SELECT 25615, 'creature_is_roaming', '0'
    UNION ALL SELECT 25615, 'creature_is_aggressive', '0'
    UNION ALL SELECT 25616, 'creature_health', '3000'
    UNION ALL SELECT 25616, 'creature_action', '3000'
    UNION ALL SELECT 25616, 'creature_mind', '3000'
    UNION ALL SELECT 25616, 'creature_constitution', '3000'
    UNION ALL SELECT 25616, 'creature_focus', '3000'
    UNION ALL SELECT 25616, 'creature_quickness', '3000'
    UNION ALL SELECT 25616, 'creature_stamina', '3000'
    UNION ALL SELECT 25616, 'creature_strength', '3000'
    UNION ALL SELECT 25616, 'creature_willpower', '3000'
    UNION ALL SELECT 25616, 'creature_ham_min', '3000'
    UNION ALL SELECT 25616, 'creature_ham_max', '3000'
    UNION ALL SELECT 25616, 'creature_is_roaming', '0'
    UNION ALL SELECT 25616, 'creature_is_aggressive', '0'
    UNION ALL SELECT 25617, 'creature_health', '13500'
    UNION ALL SELECT 25617, 'creature_action', '13500'
    UNION ALL SELECT 25617, 'creature_mind', '13500'
    UNION ALL SELECT 25617, 'creature_constitution', '13500'
    UNION ALL SELECT 25617, 'creature_focus', '13500'
    UNION ALL SELECT 25617, 'creature_quickness', '13500'
    UNION ALL SELECT 25617, 'creature_stamina', '13500'
    UNION ALL SELECT 25617, 'creature_strength', '13500'
    UNION ALL SELECT 25617, 'creature_willpower', '13500'
    UNION ALL SELECT 25617, 'creature_ham_min', '12000'
    UNION ALL SELECT 25617, 'creature_ham_max', '15000'
    UNION ALL SELECT 25617, 'creature_is_roaming', '0'
    UNION ALL SELECT 25617, 'creature_is_aggressive', '1'
    UNION ALL SELECT 25617, 'creature_damage_min', '495'
    UNION ALL SELECT 25617, 'creature_damage_max', '700'
    UNION ALL SELECT 25617, 'creature_tohit', '70'
    UNION ALL SELECT 25617, 'creature_xp', '6839'
    UNION ALL SELECT 25617, 'creature_social_group', 'CorSec'
    UNION ALL SELECT 25617, 'creature_group_assist', '1'
    UNION ALL SELECT 25617, 'Pack', '1'
    UNION ALL SELECT 25617, 'killer', '1'
    UNION ALL SELECT 25617, 'creature_attack_range', '12'
    UNION ALL SELECT 25617, 'armor_rating', 'Light'
    UNION ALL SELECT 25617, 'cat_armor_effectiveness.armor_eff_elemental_acid', '25'
    UNION ALL SELECT 25617, 'cat_armor_special_protection.armor_eff_blast', '30'
    UNION ALL SELECT 25617, 'cat_armor_special_protection.armor_eff_elemental_cold', '80'
    UNION ALL SELECT 25617, 'cat_armor_special_protection.armor_eff_elemental_electrical', '30'
    UNION ALL SELECT 25617, 'cat_armor_special_protection.armor_eff_energy', '35'
    UNION ALL SELECT 25617, 'cat_armor_effectiveness.armor_eff_elemental_heat', '25'
    UNION ALL SELECT 25617, 'cat_armor_special_protection.armor_eff_kinetic', '35'
    UNION ALL SELECT 25617, 'cat_armor_vulnerability.armor_eff_restraint', '-'
    UNION ALL SELECT 25617, 'cat_armor_special_protection.armor_eff_stun', '35'
    UNION ALL SELECT 25617, 'creature_weapon', 'object/weapon/ranged/carbine/shared_carbine_dh17.iff'
    UNION ALL SELECT 25617, 'creature_damage_max_range', '50'
    UNION ALL SELECT 25617, 'creature_humanoid', '1'
    UNION ALL SELECT 25618, 'creature_health', '14500'
    UNION ALL SELECT 25618, 'creature_action', '14500'
    UNION ALL SELECT 25618, 'creature_mind', '14500'
    UNION ALL SELECT 25618, 'creature_constitution', '14500'
    UNION ALL SELECT 25618, 'creature_focus', '14500'
    UNION ALL SELECT 25618, 'creature_quickness', '14500'
    UNION ALL SELECT 25618, 'creature_stamina', '14500'
    UNION ALL SELECT 25618, 'creature_strength', '14500'
    UNION ALL SELECT 25618, 'creature_willpower', '14500'
    UNION ALL SELECT 25618, 'creature_ham_min', '13000'
    UNION ALL SELECT 25618, 'creature_ham_max', '16000'
    UNION ALL SELECT 25618, 'creature_is_roaming', '0'
    UNION ALL SELECT 25618, 'creature_is_aggressive', '1'
    UNION ALL SELECT 25618, 'creature_damage_min', '570'
    UNION ALL SELECT 25618, 'creature_damage_max', '850'
    UNION ALL SELECT 25618, 'creature_tohit', '70'
    UNION ALL SELECT 25618, 'creature_xp', '8223'
    UNION ALL SELECT 25618, 'creature_social_group', 'CorSec'
    UNION ALL SELECT 25618, 'creature_group_assist', '1'
    UNION ALL SELECT 25618, 'Pack', '1'
    UNION ALL SELECT 25618, 'killer', '1'
    UNION ALL SELECT 25618, 'creature_attack_range', '12'
    UNION ALL SELECT 25618, 'armor_rating', 'Light'
    UNION ALL SELECT 25618, 'cat_armor_effectiveness.armor_eff_elemental_acid', '40'
    UNION ALL SELECT 25618, 'cat_armor_special_protection.armor_eff_blast', '30'
    UNION ALL SELECT 25618, 'cat_armor_special_protection.armor_eff_elemental_cold', '80'
    UNION ALL SELECT 25618, 'cat_armor_special_protection.armor_eff_elemental_electrical', '30'
    UNION ALL SELECT 25618, 'cat_armor_special_protection.armor_eff_energy', '45'
    UNION ALL SELECT 25618, 'cat_armor_effectiveness.armor_eff_elemental_heat', '40'
    UNION ALL SELECT 25618, 'cat_armor_special_protection.armor_eff_kinetic', '45'
    UNION ALL SELECT 25618, 'cat_armor_vulnerability.armor_eff_restraint', '-'
    UNION ALL SELECT 25618, 'cat_armor_special_protection.armor_eff_stun', '35'
    UNION ALL SELECT 25618, 'creature_weapon', 'object/weapon/ranged/carbine/shared_carbine_dh17.iff'
    UNION ALL SELECT 25618, 'creature_damage_max_range', '50'
    UNION ALL SELECT 25618, 'creature_humanoid', '1'
    UNION ALL SELECT 25619, 'creature_health', '22500'
    UNION ALL SELECT 25619, 'creature_action', '22500'
    UNION ALL SELECT 25619, 'creature_mind', '22500'
    UNION ALL SELECT 25619, 'creature_constitution', '22500'
    UNION ALL SELECT 25619, 'creature_focus', '22500'
    UNION ALL SELECT 25619, 'creature_quickness', '22500'
    UNION ALL SELECT 25619, 'creature_stamina', '22500'
    UNION ALL SELECT 25619, 'creature_strength', '22500'
    UNION ALL SELECT 25619, 'creature_willpower', '22500'
    UNION ALL SELECT 25619, 'creature_ham_min', '20000'
    UNION ALL SELECT 25619, 'creature_ham_max', '25000'
    UNION ALL SELECT 25619, 'creature_is_roaming', '0'
    UNION ALL SELECT 25619, 'creature_is_aggressive', '1'
    UNION ALL SELECT 25619, 'creature_damage_min', '620'
    UNION ALL SELECT 25619, 'creature_damage_max', '950'
    UNION ALL SELECT 25619, 'creature_tohit', '78'
    UNION ALL SELECT 25619, 'creature_xp', '9150'
    UNION ALL SELECT 25619, 'creature_social_group', 'CorSec'
    UNION ALL SELECT 25619, 'creature_group_assist', '1'
    UNION ALL SELECT 25619, 'Pack', '1'
    UNION ALL SELECT 25619, 'killer', '1'
    UNION ALL SELECT 25619, 'creature_attack_range', '12'
    UNION ALL SELECT 25619, 'armor_rating', 'Medium'
    UNION ALL SELECT 25619, 'cat_armor_effectiveness.armor_eff_elemental_acid', '45'
    UNION ALL SELECT 25619, 'cat_armor_special_protection.armor_eff_blast', '30'
    UNION ALL SELECT 25619, 'cat_armor_special_protection.armor_eff_elemental_cold', '80'
    UNION ALL SELECT 25619, 'cat_armor_special_protection.armor_eff_elemental_electrical', '30'
    UNION ALL SELECT 25619, 'cat_armor_special_protection.armor_eff_energy', '45'
    UNION ALL SELECT 25619, 'cat_armor_effectiveness.armor_eff_elemental_heat', '45'
    UNION ALL SELECT 25619, 'cat_armor_special_protection.armor_eff_kinetic', '45'
    UNION ALL SELECT 25619, 'cat_armor_vulnerability.armor_eff_restraint', '-'
    UNION ALL SELECT 25619, 'cat_armor_special_protection.armor_eff_stun', '35'
    UNION ALL SELECT 25619, 'creature_weapon', 'object/weapon/ranged/carbine/shared_carbine_dh17.iff'
    UNION ALL SELECT 25619, 'creature_damage_max_range', '50'
    UNION ALL SELECT 25619, 'creature_humanoid', '1'
    UNION ALL SELECT 25620, 'creature_health', '32500'
    UNION ALL SELECT 25620, 'creature_action', '32500'
    UNION ALL SELECT 25620, 'creature_mind', '32500'
    UNION ALL SELECT 25620, 'creature_constitution', '32500'
    UNION ALL SELECT 25620, 'creature_focus', '32500'
    UNION ALL SELECT 25620, 'creature_quickness', '32500'
    UNION ALL SELECT 25620, 'creature_stamina', '32500'
    UNION ALL SELECT 25620, 'creature_strength', '32500'
    UNION ALL SELECT 25620, 'creature_willpower', '32500'
    UNION ALL SELECT 25620, 'creature_ham_min', '29000'
    UNION ALL SELECT 25620, 'creature_ham_max', '36000'
    UNION ALL SELECT 25620, 'creature_is_roaming', '0'
    UNION ALL SELECT 25620, 'creature_is_aggressive', '1'
    UNION ALL SELECT 25620, 'creature_damage_min', '670'
    UNION ALL SELECT 25620, 'creature_damage_max', '1050'
    UNION ALL SELECT 25620, 'creature_tohit', '78'
    UNION ALL SELECT 25620, 'creature_xp', '9987'
    UNION ALL SELECT 25620, 'creature_social_group', 'CorSec'
    UNION ALL SELECT 25620, 'creature_group_assist', '1'
    UNION ALL SELECT 25620, 'Pack', '1'
    UNION ALL SELECT 25620, 'killer', '1'
    UNION ALL SELECT 25620, 'creature_attack_range', '12'
    UNION ALL SELECT 25620, 'armor_rating', 'Medium'
    UNION ALL SELECT 25620, 'cat_armor_effectiveness.armor_eff_elemental_acid', '5'
    UNION ALL SELECT 25620, 'cat_armor_special_protection.armor_eff_blast', '30'
    UNION ALL SELECT 25620, 'cat_armor_special_protection.armor_eff_elemental_cold', '80'
    UNION ALL SELECT 25620, 'cat_armor_special_protection.armor_eff_elemental_electrical', '30'
    UNION ALL SELECT 25620, 'cat_armor_special_protection.armor_eff_energy', '45'
    UNION ALL SELECT 25620, 'cat_armor_effectiveness.armor_eff_elemental_heat', '5'
    UNION ALL SELECT 25620, 'cat_armor_special_protection.armor_eff_kinetic', '45'
    UNION ALL SELECT 25620, 'cat_armor_vulnerability.armor_eff_restraint', '-'
    UNION ALL SELECT 25620, 'cat_armor_special_protection.armor_eff_stun', '35'
    UNION ALL SELECT 25620, 'creature_weapon', 'object/weapon/ranged/carbine/shared_carbine_dh17.iff'
    UNION ALL SELECT 25620, 'creature_damage_max_range', '50'
    UNION ALL SELECT 25620, 'creature_humanoid', '1'
    UNION ALL SELECT 25621, 'creature_health', '49000'
    UNION ALL SELECT 25621, 'creature_action', '49000'
    UNION ALL SELECT 25621, 'creature_mind', '49000'
    UNION ALL SELECT 25621, 'creature_constitution', '49000'
    UNION ALL SELECT 25621, 'creature_focus', '49000'
    UNION ALL SELECT 25621, 'creature_quickness', '49000'
    UNION ALL SELECT 25621, 'creature_stamina', '49000'
    UNION ALL SELECT 25621, 'creature_strength', '49000'
    UNION ALL SELECT 25621, 'creature_willpower', '49000'
    UNION ALL SELECT 25621, 'creature_ham_min', '44000'
    UNION ALL SELECT 25621, 'creature_ham_max', '54000'
    UNION ALL SELECT 25621, 'creature_is_roaming', '0'
    UNION ALL SELECT 25621, 'creature_is_aggressive', '1'
    UNION ALL SELECT 25621, 'creature_damage_min', '745'
    UNION ALL SELECT 25621, 'creature_damage_max', '1200'
    UNION ALL SELECT 25621, 'creature_tohit', '82'
    UNION ALL SELECT 25621, 'creature_xp', '11390'
    UNION ALL SELECT 25621, 'creature_social_group', 'CorSec'
    UNION ALL SELECT 25621, 'creature_group_assist', '1'
    UNION ALL SELECT 25621, 'Pack', '1'
    UNION ALL SELECT 25621, 'killer', '1'
    UNION ALL SELECT 25621, 'creature_attack_range', '12'
    UNION ALL SELECT 25621, 'armor_rating', 'Medium'
    UNION ALL SELECT 25621, 'cat_armor_effectiveness.armor_eff_elemental_acid', '15'
    UNION ALL SELECT 25621, 'cat_armor_special_protection.armor_eff_blast', '30'
    UNION ALL SELECT 25621, 'cat_armor_special_protection.armor_eff_elemental_cold', '80'
    UNION ALL SELECT 25621, 'cat_armor_special_protection.armor_eff_elemental_electrical', '30'
    UNION ALL SELECT 25621, 'cat_armor_special_protection.armor_eff_energy', '50'
    UNION ALL SELECT 25621, 'cat_armor_effectiveness.armor_eff_elemental_heat', '15'
    UNION ALL SELECT 25621, 'cat_armor_special_protection.armor_eff_kinetic', '50'
    UNION ALL SELECT 25621, 'cat_armor_vulnerability.armor_eff_restraint', '-'
    UNION ALL SELECT 25621, 'cat_armor_special_protection.armor_eff_stun', '35'
    UNION ALL SELECT 25621, 'creature_weapon', 'object/weapon/ranged/rifle/shared_rifle_t21.iff'
    UNION ALL SELECT 25621, 'creature_damage_max_range', '64'
    UNION ALL SELECT 25621, 'creature_humanoid', '1'
    UNION ALL SELECT 25622, 'creature_health', '75500'
    UNION ALL SELECT 25622, 'creature_action', '75500'
    UNION ALL SELECT 25622, 'creature_mind', '75500'
    UNION ALL SELECT 25622, 'creature_constitution', '75500'
    UNION ALL SELECT 25622, 'creature_focus', '75500'
    UNION ALL SELECT 25622, 'creature_quickness', '75500'
    UNION ALL SELECT 25622, 'creature_stamina', '75500'
    UNION ALL SELECT 25622, 'creature_strength', '75500'
    UNION ALL SELECT 25622, 'creature_willpower', '75500'
    UNION ALL SELECT 25622, 'creature_ham_min', '68000'
    UNION ALL SELECT 25622, 'creature_ham_max', '83000'
    UNION ALL SELECT 25622, 'creature_is_roaming', '0'
    UNION ALL SELECT 25622, 'creature_is_aggressive', '1'
    UNION ALL SELECT 25622, 'creature_damage_min', '845'
    UNION ALL SELECT 25622, 'creature_damage_max', '1400'
    UNION ALL SELECT 25622, 'creature_tohit', '82'
    UNION ALL SELECT 25622, 'creature_xp', '13273'
    UNION ALL SELECT 25622, 'creature_social_group', 'CorSec'
    UNION ALL SELECT 25622, 'creature_group_assist', '1'
    UNION ALL SELECT 25622, 'Pack', '1'
    UNION ALL SELECT 25622, 'killer', '1'
    UNION ALL SELECT 25622, 'creature_attack_range', '12'
    UNION ALL SELECT 25622, 'armor_rating', 'Medium'
    UNION ALL SELECT 25622, 'cat_armor_effectiveness.armor_eff_elemental_acid', '25'
    UNION ALL SELECT 25622, 'cat_armor_special_protection.armor_eff_blast', '30'
    UNION ALL SELECT 25622, 'cat_armor_special_protection.armor_eff_elemental_cold', '80'
    UNION ALL SELECT 25622, 'cat_armor_special_protection.armor_eff_elemental_electrical', '30'
    UNION ALL SELECT 25622, 'cat_armor_special_protection.armor_eff_energy', '50'
    UNION ALL SELECT 25622, 'cat_armor_effectiveness.armor_eff_elemental_heat', '25'
    UNION ALL SELECT 25622, 'cat_armor_special_protection.armor_eff_kinetic', '50'
    UNION ALL SELECT 25622, 'cat_armor_vulnerability.armor_eff_restraint', '-'
    UNION ALL SELECT 25622, 'cat_armor_special_protection.armor_eff_stun', '35'
    UNION ALL SELECT 25622, 'creature_weapon', 'object/weapon/ranged/rifle/shared_rifle_t21.iff'
    UNION ALL SELECT 25622, 'creature_damage_max_range', '64'
    UNION ALL SELECT 25622, 'creature_humanoid', '1'
    UNION ALL SELECT 25623, 'creature_health', '105500'
    UNION ALL SELECT 25623, 'creature_action', '105500'
    UNION ALL SELECT 25623, 'creature_mind', '105500'
    UNION ALL SELECT 25623, 'creature_constitution', '105500'
    UNION ALL SELECT 25623, 'creature_focus', '105500'
    UNION ALL SELECT 25623, 'creature_quickness', '105500'
    UNION ALL SELECT 25623, 'creature_stamina', '105500'
    UNION ALL SELECT 25623, 'creature_strength', '105500'
    UNION ALL SELECT 25623, 'creature_willpower', '105500'
    UNION ALL SELECT 25623, 'creature_ham_min', '95000'
    UNION ALL SELECT 25623, 'creature_ham_max', '116000'
    UNION ALL SELECT 25623, 'creature_is_roaming', '0'
    UNION ALL SELECT 25623, 'creature_is_aggressive', '1'
    UNION ALL SELECT 25623, 'creature_damage_min', '945'
    UNION ALL SELECT 25623, 'creature_damage_max', '1600'
    UNION ALL SELECT 25623, 'creature_tohit', '86'
    UNION ALL SELECT 25623, 'creature_xp', '15170'
    UNION ALL SELECT 25623, 'creature_social_group', 'CorSec'
    UNION ALL SELECT 25623, 'creature_group_assist', '1'
    UNION ALL SELECT 25623, 'Pack', '1'
    UNION ALL SELECT 25623, 'killer', '1'
    UNION ALL SELECT 25623, 'creature_attack_range', '12'
    UNION ALL SELECT 25623, 'armor_rating', 'Medium'
    UNION ALL SELECT 25623, 'cat_armor_effectiveness.armor_eff_elemental_acid', '35'
    UNION ALL SELECT 25623, 'cat_armor_special_protection.armor_eff_blast', '30'
    UNION ALL SELECT 25623, 'cat_armor_special_protection.armor_eff_elemental_cold', '80'
    UNION ALL SELECT 25623, 'cat_armor_special_protection.armor_eff_elemental_electrical', '30'
    UNION ALL SELECT 25623, 'cat_armor_special_protection.armor_eff_energy', '55'
    UNION ALL SELECT 25623, 'cat_armor_effectiveness.armor_eff_elemental_heat', '35'
    UNION ALL SELECT 25623, 'cat_armor_special_protection.armor_eff_kinetic', '55'
    UNION ALL SELECT 25623, 'cat_armor_vulnerability.armor_eff_restraint', '-'
    UNION ALL SELECT 25623, 'cat_armor_special_protection.armor_eff_stun', '35'
    UNION ALL SELECT 25623, 'creature_weapon', 'object/weapon/ranged/rifle/shared_rifle_t21.iff'
    UNION ALL SELECT 25623, 'creature_damage_max_range', '64'
    UNION ALL SELECT 25623, 'creature_humanoid', '1'
    UNION ALL SELECT 25624, 'creature_health', '122000'
    UNION ALL SELECT 25624, 'creature_action', '122000'
    UNION ALL SELECT 25624, 'creature_mind', '122000'
    UNION ALL SELECT 25624, 'creature_constitution', '122000'
    UNION ALL SELECT 25624, 'creature_focus', '122000'
    UNION ALL SELECT 25624, 'creature_quickness', '122000'
    UNION ALL SELECT 25624, 'creature_stamina', '122000'
    UNION ALL SELECT 25624, 'creature_strength', '122000'
    UNION ALL SELECT 25624, 'creature_willpower', '122000'
    UNION ALL SELECT 25624, 'creature_ham_min', '110000'
    UNION ALL SELECT 25624, 'creature_ham_max', '134000'
    UNION ALL SELECT 25624, 'creature_is_roaming', '0'
    UNION ALL SELECT 25624, 'creature_is_aggressive', '1'
    UNION ALL SELECT 25624, 'creature_damage_min', '995'
    UNION ALL SELECT 25624, 'creature_damage_max', '1700'
    UNION ALL SELECT 25624, 'creature_tohit', '86'
    UNION ALL SELECT 25624, 'creature_xp', '16220'
    UNION ALL SELECT 25624, 'creature_social_group', 'CorSec'
    UNION ALL SELECT 25624, 'creature_group_assist', '1'
    UNION ALL SELECT 25624, 'Pack', '1'
    UNION ALL SELECT 25624, 'killer', '1'
    UNION ALL SELECT 25624, 'creature_attack_range', '12'
    UNION ALL SELECT 25624, 'armor_rating', 'Medium'
    UNION ALL SELECT 25624, 'cat_armor_effectiveness.armor_eff_elemental_acid', '35'
    UNION ALL SELECT 25624, 'cat_armor_special_protection.armor_eff_blast', '30'
    UNION ALL SELECT 25624, 'cat_armor_special_protection.armor_eff_elemental_cold', '80'
    UNION ALL SELECT 25624, 'cat_armor_special_protection.armor_eff_elemental_electrical', '30'
    UNION ALL SELECT 25624, 'cat_armor_special_protection.armor_eff_energy', '65'
    UNION ALL SELECT 25624, 'cat_armor_effectiveness.armor_eff_elemental_heat', '35'
    UNION ALL SELECT 25624, 'cat_armor_special_protection.armor_eff_kinetic', '65'
    UNION ALL SELECT 25624, 'cat_armor_vulnerability.armor_eff_restraint', '-'
    UNION ALL SELECT 25624, 'cat_armor_special_protection.armor_eff_stun', '35'
    UNION ALL SELECT 25624, 'creature_weapon', 'object/weapon/ranged/rifle/shared_rifle_t21.iff'
    UNION ALL SELECT 25624, 'creature_damage_max_range', '64'
    UNION ALL SELECT 25624, 'creature_humanoid', '1'
    UNION ALL SELECT 25625, 'creature_health', '140000'
    UNION ALL SELECT 25625, 'creature_action', '140000'
    UNION ALL SELECT 25625, 'creature_mind', '140000'
    UNION ALL SELECT 25625, 'creature_constitution', '140000'
    UNION ALL SELECT 25625, 'creature_focus', '140000'
    UNION ALL SELECT 25625, 'creature_quickness', '140000'
    UNION ALL SELECT 25625, 'creature_stamina', '140000'
    UNION ALL SELECT 25625, 'creature_strength', '140000'
    UNION ALL SELECT 25625, 'creature_willpower', '140000'
    UNION ALL SELECT 25625, 'creature_ham_min', '126000'
    UNION ALL SELECT 25625, 'creature_ham_max', '154000'
    UNION ALL SELECT 25625, 'creature_is_roaming', '0'
    UNION ALL SELECT 25625, 'creature_is_aggressive', '1'
    UNION ALL SELECT 25625, 'creature_damage_min', '1045'
    UNION ALL SELECT 25625, 'creature_damage_max', '1800'
    UNION ALL SELECT 25625, 'creature_tohit', '86'
    UNION ALL SELECT 25625, 'creature_xp', '17178'
    UNION ALL SELECT 25625, 'creature_social_group', 'CorSec'
    UNION ALL SELECT 25625, 'creature_group_assist', '1'
    UNION ALL SELECT 25625, 'Pack', '1'
    UNION ALL SELECT 25625, 'killer', '1'
    UNION ALL SELECT 25625, 'creature_attack_range', '12'
    UNION ALL SELECT 25625, 'armor_rating', 'Medium'
    UNION ALL SELECT 25625, 'cat_armor_effectiveness.armor_eff_elemental_acid', '40'
    UNION ALL SELECT 25625, 'cat_armor_special_protection.armor_eff_blast', '30'
    UNION ALL SELECT 25625, 'cat_armor_special_protection.armor_eff_elemental_cold', '80'
    UNION ALL SELECT 25625, 'cat_armor_special_protection.armor_eff_elemental_electrical', '30'
    UNION ALL SELECT 25625, 'cat_armor_special_protection.armor_eff_energy', '65'
    UNION ALL SELECT 25625, 'cat_armor_effectiveness.armor_eff_elemental_heat', '40'
    UNION ALL SELECT 25625, 'cat_armor_special_protection.armor_eff_kinetic', '65'
    UNION ALL SELECT 25625, 'cat_armor_vulnerability.armor_eff_restraint', '-'
    UNION ALL SELECT 25625, 'cat_armor_special_protection.armor_eff_stun', '35'
    UNION ALL SELECT 25625, 'creature_weapon', 'object/weapon/ranged/rifle/shared_rifle_t21.iff'
    UNION ALL SELECT 25625, 'creature_damage_max_range', '64'
    UNION ALL SELECT 25625, 'creature_humanoid', '1'
    UNION ALL SELECT 25626, 'creature_health', '177500'
    UNION ALL SELECT 25626, 'creature_action', '177500'
    UNION ALL SELECT 25626, 'creature_mind', '177500'
    UNION ALL SELECT 25626, 'creature_constitution', '177500'
    UNION ALL SELECT 25626, 'creature_focus', '177500'
    UNION ALL SELECT 25626, 'creature_quickness', '177500'
    UNION ALL SELECT 25626, 'creature_stamina', '177500'
    UNION ALL SELECT 25626, 'creature_strength', '177500'
    UNION ALL SELECT 25626, 'creature_willpower', '177500'
    UNION ALL SELECT 25626, 'creature_ham_min', '160000'
    UNION ALL SELECT 25626, 'creature_ham_max', '195000'
    UNION ALL SELECT 25626, 'creature_is_roaming', '0'
    UNION ALL SELECT 25626, 'creature_is_aggressive', '1'
    UNION ALL SELECT 25626, 'creature_damage_min', '1145'
    UNION ALL SELECT 25626, 'creature_damage_max', '2000'
    UNION ALL SELECT 25626, 'creature_tohit', '90'
    UNION ALL SELECT 25626, 'creature_xp', '19008'
    UNION ALL SELECT 25626, 'creature_social_group', 'CorSec'
    UNION ALL SELECT 25626, 'creature_group_assist', '1'
    UNION ALL SELECT 25626, 'Pack', '1'
    UNION ALL SELECT 25626, 'killer', '1'
    UNION ALL SELECT 25626, 'creature_attack_range', '12'
    UNION ALL SELECT 25626, 'armor_rating', 'Heavy'
    UNION ALL SELECT 25626, 'cat_armor_effectiveness.armor_eff_elemental_acid', '45'
    UNION ALL SELECT 25626, 'cat_armor_special_protection.armor_eff_blast', '30'
    UNION ALL SELECT 25626, 'cat_armor_special_protection.armor_eff_elemental_cold', '80'
    UNION ALL SELECT 25626, 'cat_armor_special_protection.armor_eff_elemental_electrical', '30'
    UNION ALL SELECT 25626, 'cat_armor_special_protection.armor_eff_energy', '75'
    UNION ALL SELECT 25626, 'cat_armor_effectiveness.armor_eff_elemental_heat', '45'
    UNION ALL SELECT 25626, 'cat_armor_special_protection.armor_eff_kinetic', '75'
    UNION ALL SELECT 25626, 'cat_armor_vulnerability.armor_eff_restraint', '-'
    UNION ALL SELECT 25626, 'cat_armor_special_protection.armor_eff_stun', '35'
    UNION ALL SELECT 25626, 'creature_weapon', 'object/weapon/ranged/rifle/shared_rifle_t21.iff'
    UNION ALL SELECT 25626, 'creature_damage_max_range', '64'
    UNION ALL SELECT 25626, 'creature_humanoid', '1'
    UNION ALL SELECT 25627, 'creature_health', '231000'
    UNION ALL SELECT 25627, 'creature_action', '231000'
    UNION ALL SELECT 25627, 'creature_mind', '231000'
    UNION ALL SELECT 25627, 'creature_constitution', '231000'
    UNION ALL SELECT 25627, 'creature_focus', '231000'
    UNION ALL SELECT 25627, 'creature_quickness', '231000'
    UNION ALL SELECT 25627, 'creature_stamina', '231000'
    UNION ALL SELECT 25627, 'creature_strength', '231000'
    UNION ALL SELECT 25627, 'creature_willpower', '231000'
    UNION ALL SELECT 25627, 'creature_ham_min', '208000'
    UNION ALL SELECT 25627, 'creature_ham_max', '254000'
    UNION ALL SELECT 25627, 'creature_is_roaming', '0'
    UNION ALL SELECT 25627, 'creature_is_aggressive', '1'
    UNION ALL SELECT 25627, 'creature_damage_min', '1270'
    UNION ALL SELECT 25627, 'creature_damage_max', '2250'
    UNION ALL SELECT 25627, 'creature_tohit', '90'
    UNION ALL SELECT 25627, 'creature_xp', '21533'
    UNION ALL SELECT 25627, 'creature_social_group', 'CorSec'
    UNION ALL SELECT 25627, 'creature_group_assist', '1'
    UNION ALL SELECT 25627, 'Pack', '1'
    UNION ALL SELECT 25627, 'killer', '1'
    UNION ALL SELECT 25627, 'creature_attack_range', '12'
    UNION ALL SELECT 25627, 'armor_rating', 'Heavy'
    UNION ALL SELECT 25627, 'cat_armor_effectiveness.armor_eff_elemental_acid', '10'
    UNION ALL SELECT 25627, 'cat_armor_special_protection.armor_eff_blast', '30'
    UNION ALL SELECT 25627, 'cat_armor_special_protection.armor_eff_elemental_cold', '80'
    UNION ALL SELECT 25627, 'cat_armor_special_protection.armor_eff_elemental_electrical', '30'
    UNION ALL SELECT 25627, 'cat_armor_special_protection.armor_eff_energy', '85'
    UNION ALL SELECT 25627, 'cat_armor_effectiveness.armor_eff_elemental_heat', '10'
    UNION ALL SELECT 25627, 'cat_armor_special_protection.armor_eff_kinetic', '85'
    UNION ALL SELECT 25627, 'cat_armor_vulnerability.armor_eff_restraint', '-'
    UNION ALL SELECT 25627, 'cat_armor_special_protection.armor_eff_stun', '35'
    UNION ALL SELECT 25627, 'creature_weapon', 'object/weapon/ranged/rifle/shared_rifle_t21.iff'
    UNION ALL SELECT 25627, 'creature_damage_max_range', '64'
    UNION ALL SELECT 25627, 'creature_humanoid', '1'
    UNION ALL SELECT 25628, 'creature_health', '62000'
    UNION ALL SELECT 25628, 'creature_action', '62000'
    UNION ALL SELECT 25628, 'creature_mind', '62000'
    UNION ALL SELECT 25628, 'creature_constitution', '62000'
    UNION ALL SELECT 25628, 'creature_focus', '62000'
    UNION ALL SELECT 25628, 'creature_quickness', '62000'
    UNION ALL SELECT 25628, 'creature_stamina', '62000'
    UNION ALL SELECT 25628, 'creature_strength', '62000'
    UNION ALL SELECT 25628, 'creature_willpower', '62000'
    UNION ALL SELECT 25628, 'creature_ham_min', '56000'
    UNION ALL SELECT 25628, 'creature_ham_max', '68000'
    UNION ALL SELECT 25628, 'creature_is_roaming', '0'
    UNION ALL SELECT 25628, 'creature_is_aggressive', '1'
    UNION ALL SELECT 25628, 'creature_damage_min', '795'
    UNION ALL SELECT 25628, 'creature_damage_max', '1300'
    UNION ALL SELECT 25628, 'creature_tohit', '82'
    UNION ALL SELECT 25628, 'creature_xp', '12612'
    UNION ALL SELECT 25628, 'creature_social_group', 'CorSec'
    UNION ALL SELECT 25628, 'creature_group_assist', '1'
    UNION ALL SELECT 25628, 'Pack', '1'
    UNION ALL SELECT 25628, 'killer', '1'
    UNION ALL SELECT 25628, 'creature_attack_range', '10'
    UNION ALL SELECT 25628, 'armor_rating', 'Medium'
    UNION ALL SELECT 25628, 'cat_armor_special_protection.armor_eff_elemental_acid', '40'
    UNION ALL SELECT 25628, 'cat_armor_special_protection.armor_eff_blast', '100'
    UNION ALL SELECT 25628, 'cat_armor_special_protection.armor_eff_elemental_cold', '100'
    UNION ALL SELECT 25628, 'cat_armor_special_protection.armor_eff_elemental_electrical', '25'
    UNION ALL SELECT 25628, 'cat_armor_special_protection.armor_eff_energy', '75'
    UNION ALL SELECT 25628, 'cat_armor_special_protection.armor_eff_elemental_heat', '60'
    UNION ALL SELECT 25628, 'cat_armor_special_protection.armor_eff_kinetic', '75'
    UNION ALL SELECT 25628, 'cat_armor_vulnerability.armor_eff_restraint', '-'
    UNION ALL SELECT 25628, 'cat_armor_special_protection.armor_eff_stun', '85'
    UNION ALL SELECT 25628, 'creature_weapon', 'object/weapon/ranged/droid/shared_droid_droideka_ranged.iff'
    UNION ALL SELECT 25628, 'creature_damage_max_range', '50'
    UNION ALL SELECT 25629, 'creature_health', '149000'
    UNION ALL SELECT 25629, 'creature_action', '149000'
    UNION ALL SELECT 25629, 'creature_mind', '149000'
    UNION ALL SELECT 25629, 'creature_constitution', '149000'
    UNION ALL SELECT 25629, 'creature_focus', '149000'
    UNION ALL SELECT 25629, 'creature_quickness', '149000'
    UNION ALL SELECT 25629, 'creature_stamina', '149000'
    UNION ALL SELECT 25629, 'creature_strength', '149000'
    UNION ALL SELECT 25629, 'creature_willpower', '149000'
    UNION ALL SELECT 25629, 'creature_ham_min', '134000'
    UNION ALL SELECT 25629, 'creature_ham_max', '164000'
    UNION ALL SELECT 25629, 'creature_is_roaming', '0'
    UNION ALL SELECT 25629, 'creature_is_aggressive', '1'
    UNION ALL SELECT 25629, 'creature_damage_min', '1245'
    UNION ALL SELECT 25629, 'creature_damage_max', '2200'
    UNION ALL SELECT 25629, 'creature_tohit', '90'
    UNION ALL SELECT 25629, 'creature_xp', '18911'
    UNION ALL SELECT 25629, 'creature_social_group', 'CorSec'
    UNION ALL SELECT 25629, 'creature_group_assist', '1'
    UNION ALL SELECT 25629, 'Pack', '1'
    UNION ALL SELECT 25629, 'killer', '1'
    UNION ALL SELECT 25629, 'creature_attack_range', '10'
    UNION ALL SELECT 25629, 'armor_rating', 'Medium'
    UNION ALL SELECT 25629, 'cat_armor_special_protection.armor_eff_elemental_acid', '40'
    UNION ALL SELECT 25629, 'cat_armor_special_protection.armor_eff_blast', '100'
    UNION ALL SELECT 25629, 'cat_armor_special_protection.armor_eff_elemental_cold', '100'
    UNION ALL SELECT 25629, 'cat_armor_special_protection.armor_eff_elemental_electrical', '25'
    UNION ALL SELECT 25629, 'cat_armor_special_protection.armor_eff_energy', '95'
    UNION ALL SELECT 25629, 'cat_armor_special_protection.armor_eff_elemental_heat', '60'
    UNION ALL SELECT 25629, 'cat_armor_special_protection.armor_eff_kinetic', '85'
    UNION ALL SELECT 25629, 'cat_armor_vulnerability.armor_eff_restraint', '-'
    UNION ALL SELECT 25629, 'cat_armor_special_protection.armor_eff_stun', '85'
    UNION ALL SELECT 25629, 'creature_weapon', 'object/weapon/ranged/droid/shared_droid_droideka_ranged.iff'
    UNION ALL SELECT 25629, 'creature_damage_max_range', '50'
    UNION ALL SELECT 25630, 'creature_health', '13500'
    UNION ALL SELECT 25630, 'creature_action', '13500'
    UNION ALL SELECT 25630, 'creature_mind', '13500'
    UNION ALL SELECT 25630, 'creature_constitution', '13500'
    UNION ALL SELECT 25630, 'creature_focus', '13500'
    UNION ALL SELECT 25630, 'creature_quickness', '13500'
    UNION ALL SELECT 25630, 'creature_stamina', '13500'
    UNION ALL SELECT 25630, 'creature_strength', '13500'
    UNION ALL SELECT 25630, 'creature_willpower', '13500'
    UNION ALL SELECT 25630, 'creature_ham_min', '12000'
    UNION ALL SELECT 25630, 'creature_ham_max', '15000'
    UNION ALL SELECT 25630, 'creature_is_roaming', '0'
    UNION ALL SELECT 25630, 'creature_is_aggressive', '1'
    UNION ALL SELECT 25630, 'creature_damage_min', '495'
    UNION ALL SELECT 25630, 'creature_damage_max', '700'
    UNION ALL SELECT 25630, 'creature_tohit', '70'
    UNION ALL SELECT 25630, 'creature_xp', '6931'
    UNION ALL SELECT 25630, 'creature_social_group', 'Imperial'
    UNION ALL SELECT 25630, 'creature_group_assist', '1'
    UNION ALL SELECT 25630, 'Pack', '1'
    UNION ALL SELECT 25630, 'killer', '1'
    UNION ALL SELECT 25630, 'creature_attack_range', '12'
    UNION ALL SELECT 25630, 'armor_rating', 'Light'
    UNION ALL SELECT 25630, 'cat_armor_special_protection.armor_eff_elemental_acid', '30'
    UNION ALL SELECT 25630, 'cat_armor_special_protection.armor_eff_blast', '80'
    UNION ALL SELECT 25630, 'cat_armor_effectiveness.armor_eff_elemental_cold', '30'
    UNION ALL SELECT 25630, 'cat_armor_effectiveness.armor_eff_elemental_electrical', '30'
    UNION ALL SELECT 25630, 'cat_armor_special_protection.armor_eff_energy', '35'
    UNION ALL SELECT 25630, 'cat_armor_special_protection.armor_eff_elemental_heat', '30'
    UNION ALL SELECT 25630, 'cat_armor_special_protection.armor_eff_kinetic', '40'
    UNION ALL SELECT 25630, 'cat_armor_vulnerability.armor_eff_restraint', '-'
    UNION ALL SELECT 25630, 'cat_armor_special_protection.armor_eff_stun', '45'
    UNION ALL SELECT 25630, 'creature_weapon', 'object/weapon/ranged/carbine/shared_carbine_e11.iff'
    UNION ALL SELECT 25630, 'creature_damage_max_range', '50'
    UNION ALL SELECT 25630, 'creature_humanoid', '1'
    UNION ALL SELECT 25631, 'creature_health', '22500'
    UNION ALL SELECT 25631, 'creature_action', '22500'
    UNION ALL SELECT 25631, 'creature_mind', '22500'
    UNION ALL SELECT 25631, 'creature_constitution', '22500'
    UNION ALL SELECT 25631, 'creature_focus', '22500'
    UNION ALL SELECT 25631, 'creature_quickness', '22500'
    UNION ALL SELECT 25631, 'creature_stamina', '22500'
    UNION ALL SELECT 25631, 'creature_strength', '22500'
    UNION ALL SELECT 25631, 'creature_willpower', '22500'
    UNION ALL SELECT 25631, 'creature_ham_min', '20000'
    UNION ALL SELECT 25631, 'creature_ham_max', '25000'
    UNION ALL SELECT 25631, 'creature_is_roaming', '0'
    UNION ALL SELECT 25631, 'creature_is_aggressive', '1'
    UNION ALL SELECT 25631, 'creature_damage_min', '620'
    UNION ALL SELECT 25631, 'creature_damage_max', '950'
    UNION ALL SELECT 25631, 'creature_tohit', '78'
    UNION ALL SELECT 25631, 'creature_xp', '9243'
    UNION ALL SELECT 25631, 'creature_social_group', 'Imperial'
    UNION ALL SELECT 25631, 'creature_group_assist', '1'
    UNION ALL SELECT 25631, 'Pack', '1'
    UNION ALL SELECT 25631, 'killer', '1'
    UNION ALL SELECT 25631, 'creature_attack_range', '12'
    UNION ALL SELECT 25631, 'armor_rating', 'Medium'
    UNION ALL SELECT 25631, 'cat_armor_special_protection.armor_eff_elemental_acid', '30'
    UNION ALL SELECT 25631, 'cat_armor_special_protection.armor_eff_blast', '80'
    UNION ALL SELECT 25631, 'cat_armor_effectiveness.armor_eff_elemental_cold', '5'
    UNION ALL SELECT 25631, 'cat_armor_effectiveness.armor_eff_elemental_electrical', '5'
    UNION ALL SELECT 25631, 'cat_armor_special_protection.armor_eff_energy', '35'
    UNION ALL SELECT 25631, 'cat_armor_special_protection.armor_eff_elemental_heat', '30'
    UNION ALL SELECT 25631, 'cat_armor_special_protection.armor_eff_kinetic', '40'
    UNION ALL SELECT 25631, 'cat_armor_vulnerability.armor_eff_restraint', '-'
    UNION ALL SELECT 25631, 'cat_armor_special_protection.armor_eff_stun', '45'
    UNION ALL SELECT 25631, 'creature_weapon', 'object/weapon/ranged/carbine/shared_carbine_e11.iff'
    UNION ALL SELECT 25631, 'creature_damage_max_range', '50'
    UNION ALL SELECT 25631, 'creature_humanoid', '1'
    UNION ALL SELECT 25632, 'creature_health', '32500'
    UNION ALL SELECT 25632, 'creature_action', '32500'
    UNION ALL SELECT 25632, 'creature_mind', '32500'
    UNION ALL SELECT 25632, 'creature_constitution', '32500'
    UNION ALL SELECT 25632, 'creature_focus', '32500'
    UNION ALL SELECT 25632, 'creature_quickness', '32500'
    UNION ALL SELECT 25632, 'creature_stamina', '32500'
    UNION ALL SELECT 25632, 'creature_strength', '32500'
    UNION ALL SELECT 25632, 'creature_willpower', '32500'
    UNION ALL SELECT 25632, 'creature_ham_min', '29000'
    UNION ALL SELECT 25632, 'creature_ham_max', '36000'
    UNION ALL SELECT 25632, 'creature_is_roaming', '0'
    UNION ALL SELECT 25632, 'creature_is_aggressive', '1'
    UNION ALL SELECT 25632, 'creature_damage_min', '670'
    UNION ALL SELECT 25632, 'creature_damage_max', '1050'
    UNION ALL SELECT 25632, 'creature_tohit', '78'
    UNION ALL SELECT 25632, 'creature_xp', '10174'
    UNION ALL SELECT 25632, 'creature_social_group', 'Imperial'
    UNION ALL SELECT 25632, 'creature_group_assist', '1'
    UNION ALL SELECT 25632, 'Pack', '1'
    UNION ALL SELECT 25632, 'killer', '1'
    UNION ALL SELECT 25632, 'creature_attack_range', '12'
    UNION ALL SELECT 25632, 'armor_rating', 'Medium'
    UNION ALL SELECT 25632, 'cat_armor_special_protection.armor_eff_elemental_acid', '30'
    UNION ALL SELECT 25632, 'cat_armor_special_protection.armor_eff_blast', '80'
    UNION ALL SELECT 25632, 'cat_armor_effectiveness.armor_eff_elemental_cold', '10'
    UNION ALL SELECT 25632, 'cat_armor_effectiveness.armor_eff_elemental_electrical', '10'
    UNION ALL SELECT 25632, 'cat_armor_special_protection.armor_eff_energy', '35'
    UNION ALL SELECT 25632, 'cat_armor_special_protection.armor_eff_elemental_heat', '30'
    UNION ALL SELECT 25632, 'cat_armor_special_protection.armor_eff_kinetic', '40'
    UNION ALL SELECT 25632, 'cat_armor_vulnerability.armor_eff_restraint', '-'
    UNION ALL SELECT 25632, 'cat_armor_special_protection.armor_eff_stun', '45'
    UNION ALL SELECT 25632, 'creature_weapon', 'object/weapon/ranged/carbine/shared_carbine_e11.iff'
    UNION ALL SELECT 25632, 'creature_damage_max_range', '50'
    UNION ALL SELECT 25632, 'creature_humanoid', '1'
    UNION ALL SELECT 25633, 'creature_health', '75500'
    UNION ALL SELECT 25633, 'creature_action', '75500'
    UNION ALL SELECT 25633, 'creature_mind', '75500'
    UNION ALL SELECT 25633, 'creature_constitution', '75500'
    UNION ALL SELECT 25633, 'creature_focus', '75500'
    UNION ALL SELECT 25633, 'creature_quickness', '75500'
    UNION ALL SELECT 25633, 'creature_stamina', '75500'
    UNION ALL SELECT 25633, 'creature_strength', '75500'
    UNION ALL SELECT 25633, 'creature_willpower', '75500'
    UNION ALL SELECT 25633, 'creature_ham_min', '68000'
    UNION ALL SELECT 25633, 'creature_ham_max', '83000'
    UNION ALL SELECT 25633, 'creature_is_roaming', '0'
    UNION ALL SELECT 25633, 'creature_is_aggressive', '1'
    UNION ALL SELECT 25633, 'creature_damage_min', '845'
    UNION ALL SELECT 25633, 'creature_damage_max', '1400'
    UNION ALL SELECT 25633, 'creature_tohit', '82'
    UNION ALL SELECT 25633, 'creature_xp', '13462'
    UNION ALL SELECT 25633, 'creature_social_group', 'Imperial'
    UNION ALL SELECT 25633, 'creature_group_assist', '1'
    UNION ALL SELECT 25633, 'Pack', '1'
    UNION ALL SELECT 25633, 'killer', '1'
    UNION ALL SELECT 25633, 'creature_attack_range', '12'
    UNION ALL SELECT 25633, 'armor_rating', 'Medium'
    UNION ALL SELECT 25633, 'cat_armor_special_protection.armor_eff_elemental_acid', '30'
    UNION ALL SELECT 25633, 'cat_armor_special_protection.armor_eff_blast', '80'
    UNION ALL SELECT 25633, 'cat_armor_effectiveness.armor_eff_elemental_cold', '25'
    UNION ALL SELECT 25633, 'cat_armor_effectiveness.armor_eff_elemental_electrical', '25'
    UNION ALL SELECT 25633, 'cat_armor_special_protection.armor_eff_energy', '50'
    UNION ALL SELECT 25633, 'cat_armor_special_protection.armor_eff_elemental_heat', '30'
    UNION ALL SELECT 25633, 'cat_armor_special_protection.armor_eff_kinetic', '60'
    UNION ALL SELECT 25633, 'cat_armor_vulnerability.armor_eff_restraint', '-'
    UNION ALL SELECT 25633, 'cat_armor_special_protection.armor_eff_stun', '45'
    UNION ALL SELECT 25633, 'creature_weapon', 'object/weapon/ranged/rifle/shared_rifle_e11.iff'
    UNION ALL SELECT 25633, 'creature_damage_max_range', '50'
    UNION ALL SELECT 25633, 'creature_humanoid', '1'
    UNION ALL SELECT 25634, 'creature_health', '105500'
    UNION ALL SELECT 25634, 'creature_action', '105500'
    UNION ALL SELECT 25634, 'creature_mind', '105500'
    UNION ALL SELECT 25634, 'creature_constitution', '105500'
    UNION ALL SELECT 25634, 'creature_focus', '105500'
    UNION ALL SELECT 25634, 'creature_quickness', '105500'
    UNION ALL SELECT 25634, 'creature_stamina', '105500'
    UNION ALL SELECT 25634, 'creature_strength', '105500'
    UNION ALL SELECT 25634, 'creature_willpower', '105500'
    UNION ALL SELECT 25634, 'creature_ham_min', '95000'
    UNION ALL SELECT 25634, 'creature_ham_max', '116000'
    UNION ALL SELECT 25634, 'creature_is_roaming', '0'
    UNION ALL SELECT 25634, 'creature_is_aggressive', '1'
    UNION ALL SELECT 25634, 'creature_damage_min', '945'
    UNION ALL SELECT 25634, 'creature_damage_max', '1600'
    UNION ALL SELECT 25634, 'creature_tohit', '86'
    UNION ALL SELECT 25634, 'creature_xp', '15360'
    UNION ALL SELECT 25634, 'creature_social_group', 'Imperial'
    UNION ALL SELECT 25634, 'creature_group_assist', '1'
    UNION ALL SELECT 25634, 'Pack', '1'
    UNION ALL SELECT 25634, 'killer', '1'
    UNION ALL SELECT 25634, 'creature_attack_range', '12'
    UNION ALL SELECT 25634, 'armor_rating', 'Medium'
    UNION ALL SELECT 25634, 'cat_armor_special_protection.armor_eff_elemental_acid', '30'
    UNION ALL SELECT 25634, 'cat_armor_special_protection.armor_eff_blast', '80'
    UNION ALL SELECT 25634, 'cat_armor_effectiveness.armor_eff_elemental_cold', '35'
    UNION ALL SELECT 25634, 'cat_armor_effectiveness.armor_eff_elemental_electrical', '35'
    UNION ALL SELECT 25634, 'cat_armor_special_protection.armor_eff_energy', '65'
    UNION ALL SELECT 25634, 'cat_armor_special_protection.armor_eff_elemental_heat', '30'
    UNION ALL SELECT 25634, 'cat_armor_special_protection.armor_eff_kinetic', '65'
    UNION ALL SELECT 25634, 'cat_armor_vulnerability.armor_eff_restraint', '-'
    UNION ALL SELECT 25634, 'cat_armor_special_protection.armor_eff_stun', '45'
    UNION ALL SELECT 25634, 'creature_weapon', 'object/weapon/ranged/rifle/shared_rifle_e11.iff'
    UNION ALL SELECT 25634, 'creature_damage_max_range', '50'
    UNION ALL SELECT 25634, 'creature_humanoid', '1'
    UNION ALL SELECT 25635, 'creature_health', '177500'
    UNION ALL SELECT 25635, 'creature_action', '177500'
    UNION ALL SELECT 25635, 'creature_mind', '177500'
    UNION ALL SELECT 25635, 'creature_constitution', '177500'
    UNION ALL SELECT 25635, 'creature_focus', '177500'
    UNION ALL SELECT 25635, 'creature_quickness', '177500'
    UNION ALL SELECT 25635, 'creature_stamina', '177500'
    UNION ALL SELECT 25635, 'creature_strength', '177500'
    UNION ALL SELECT 25635, 'creature_willpower', '177500'
    UNION ALL SELECT 25635, 'creature_ham_min', '160000'
    UNION ALL SELECT 25635, 'creature_ham_max', '195000'
    UNION ALL SELECT 25635, 'creature_is_roaming', '0'
    UNION ALL SELECT 25635, 'creature_is_aggressive', '1'
    UNION ALL SELECT 25635, 'creature_damage_min', '1145'
    UNION ALL SELECT 25635, 'creature_damage_max', '2000'
    UNION ALL SELECT 25635, 'creature_tohit', '90'
    UNION ALL SELECT 25635, 'creature_xp', '19104'
    UNION ALL SELECT 25635, 'creature_social_group', 'Imperial'
    UNION ALL SELECT 25635, 'creature_group_assist', '1'
    UNION ALL SELECT 25635, 'Pack', '1'
    UNION ALL SELECT 25635, 'killer', '1'
    UNION ALL SELECT 25635, 'creature_attack_range', '12'
    UNION ALL SELECT 25635, 'armor_rating', 'Heavy'
    UNION ALL SELECT 25635, 'cat_armor_special_protection.armor_eff_elemental_acid', '30'
    UNION ALL SELECT 25635, 'cat_armor_special_protection.armor_eff_blast', '80'
    UNION ALL SELECT 25635, 'cat_armor_effectiveness.armor_eff_elemental_cold', '5'
    UNION ALL SELECT 25635, 'cat_armor_effectiveness.armor_eff_elemental_electrical', '5'
    UNION ALL SELECT 25635, 'cat_armor_special_protection.armor_eff_energy', '75'
    UNION ALL SELECT 25635, 'cat_armor_special_protection.armor_eff_elemental_heat', '30'
    UNION ALL SELECT 25635, 'cat_armor_special_protection.armor_eff_kinetic', '60'
    UNION ALL SELECT 25635, 'cat_armor_vulnerability.armor_eff_restraint', '-'
    UNION ALL SELECT 25635, 'cat_armor_special_protection.armor_eff_stun', '45'
    UNION ALL SELECT 25635, 'creature_weapon', 'object/weapon/ranged/rifle/shared_rifle_e11.iff'
    UNION ALL SELECT 25635, 'creature_damage_max_range', '50'
    UNION ALL SELECT 25635, 'creature_humanoid', '1'
    UNION ALL SELECT 25636, 'creature_health', '231000'
    UNION ALL SELECT 25636, 'creature_action', '231000'
    UNION ALL SELECT 25636, 'creature_mind', '231000'
    UNION ALL SELECT 25636, 'creature_constitution', '231000'
    UNION ALL SELECT 25636, 'creature_focus', '231000'
    UNION ALL SELECT 25636, 'creature_quickness', '231000'
    UNION ALL SELECT 25636, 'creature_stamina', '231000'
    UNION ALL SELECT 25636, 'creature_strength', '231000'
    UNION ALL SELECT 25636, 'creature_willpower', '231000'
    UNION ALL SELECT 25636, 'creature_ham_min', '208000'
    UNION ALL SELECT 25636, 'creature_ham_max', '254000'
    UNION ALL SELECT 25636, 'creature_is_roaming', '0'
    UNION ALL SELECT 25636, 'creature_is_aggressive', '1'
    UNION ALL SELECT 25636, 'creature_damage_min', '1270'
    UNION ALL SELECT 25636, 'creature_damage_max', '2250'
    UNION ALL SELECT 25636, 'creature_tohit', '90'
    UNION ALL SELECT 25636, 'creature_xp', '21728'
    UNION ALL SELECT 25636, 'creature_social_group', 'Imperial'
    UNION ALL SELECT 25636, 'creature_group_assist', '1'
    UNION ALL SELECT 25636, 'Pack', '1'
    UNION ALL SELECT 25636, 'killer', '1'
    UNION ALL SELECT 25636, 'creature_attack_range', '12'
    UNION ALL SELECT 25636, 'armor_rating', 'Heavy'
    UNION ALL SELECT 25636, 'cat_armor_special_protection.armor_eff_elemental_acid', '90'
    UNION ALL SELECT 25636, 'cat_armor_special_protection.armor_eff_blast', '80'
    UNION ALL SELECT 25636, 'cat_armor_effectiveness.armor_eff_elemental_cold', '10'
    UNION ALL SELECT 25636, 'cat_armor_effectiveness.armor_eff_elemental_electrical', '10'
    UNION ALL SELECT 25636, 'cat_armor_special_protection.armor_eff_energy', '85'
    UNION ALL SELECT 25636, 'cat_armor_special_protection.armor_eff_elemental_heat', '30'
    UNION ALL SELECT 25636, 'cat_armor_special_protection.armor_eff_kinetic', '95'
    UNION ALL SELECT 25636, 'cat_armor_vulnerability.armor_eff_restraint', '-'
    UNION ALL SELECT 25636, 'cat_armor_special_protection.armor_eff_stun', '45'
    UNION ALL SELECT 25636, 'creature_weapon', 'object/weapon/ranged/rifle/shared_rifle_e11.iff'
    UNION ALL SELECT 25636, 'creature_damage_max_range', '50'
    UNION ALL SELECT 25636, 'creature_humanoid', '1'
    UNION ALL SELECT 25637, 'creature_health', '62000'
    UNION ALL SELECT 25637, 'creature_action', '62000'
    UNION ALL SELECT 25637, 'creature_mind', '62000'
    UNION ALL SELECT 25637, 'creature_constitution', '62000'
    UNION ALL SELECT 25637, 'creature_focus', '62000'
    UNION ALL SELECT 25637, 'creature_quickness', '62000'
    UNION ALL SELECT 25637, 'creature_stamina', '62000'
    UNION ALL SELECT 25637, 'creature_strength', '62000'
    UNION ALL SELECT 25637, 'creature_willpower', '62000'
    UNION ALL SELECT 25637, 'creature_ham_min', '56000'
    UNION ALL SELECT 25637, 'creature_ham_max', '68000'
    UNION ALL SELECT 25637, 'creature_is_roaming', '0'
    UNION ALL SELECT 25637, 'creature_is_aggressive', '1'
    UNION ALL SELECT 25637, 'creature_damage_min', '795'
    UNION ALL SELECT 25637, 'creature_damage_max', '1300'
    UNION ALL SELECT 25637, 'creature_tohit', '82'
    UNION ALL SELECT 25637, 'creature_xp', '12612'
    UNION ALL SELECT 25637, 'creature_social_group', 'Imperial'
    UNION ALL SELECT 25637, 'creature_group_assist', '1'
    UNION ALL SELECT 25637, 'Pack', '1'
    UNION ALL SELECT 25637, 'killer', '1'
    UNION ALL SELECT 25637, 'creature_attack_range', '10'
    UNION ALL SELECT 25637, 'armor_rating', 'Medium'
    UNION ALL SELECT 25637, 'cat_armor_special_protection.armor_eff_elemental_acid', '40'
    UNION ALL SELECT 25637, 'cat_armor_special_protection.armor_eff_blast', '100'
    UNION ALL SELECT 25637, 'cat_armor_special_protection.armor_eff_elemental_cold', '100'
    UNION ALL SELECT 25637, 'cat_armor_special_protection.armor_eff_elemental_electrical', '25'
    UNION ALL SELECT 25637, 'cat_armor_special_protection.armor_eff_energy', '75'
    UNION ALL SELECT 25637, 'cat_armor_special_protection.armor_eff_elemental_heat', '60'
    UNION ALL SELECT 25637, 'cat_armor_special_protection.armor_eff_kinetic', '75'
    UNION ALL SELECT 25637, 'cat_armor_vulnerability.armor_eff_restraint', '-'
    UNION ALL SELECT 25637, 'cat_armor_special_protection.armor_eff_stun', '85'
    UNION ALL SELECT 25637, 'creature_weapon', 'object/weapon/ranged/droid/shared_droid_droideka_ranged.iff'
    UNION ALL SELECT 25637, 'creature_damage_max_range', '50'
    UNION ALL SELECT 25638, 'creature_health', '149000'
    UNION ALL SELECT 25638, 'creature_action', '149000'
    UNION ALL SELECT 25638, 'creature_mind', '149000'
    UNION ALL SELECT 25638, 'creature_constitution', '149000'
    UNION ALL SELECT 25638, 'creature_focus', '149000'
    UNION ALL SELECT 25638, 'creature_quickness', '149000'
    UNION ALL SELECT 25638, 'creature_stamina', '149000'
    UNION ALL SELECT 25638, 'creature_strength', '149000'
    UNION ALL SELECT 25638, 'creature_willpower', '149000'
    UNION ALL SELECT 25638, 'creature_ham_min', '134000'
    UNION ALL SELECT 25638, 'creature_ham_max', '164000'
    UNION ALL SELECT 25638, 'creature_is_roaming', '0'
    UNION ALL SELECT 25638, 'creature_is_aggressive', '1'
    UNION ALL SELECT 25638, 'creature_damage_min', '1245'
    UNION ALL SELECT 25638, 'creature_damage_max', '2200'
    UNION ALL SELECT 25638, 'creature_tohit', '90'
    UNION ALL SELECT 25638, 'creature_xp', '18911'
    UNION ALL SELECT 25638, 'creature_social_group', 'Imperial'
    UNION ALL SELECT 25638, 'creature_group_assist', '1'
    UNION ALL SELECT 25638, 'Pack', '1'
    UNION ALL SELECT 25638, 'killer', '1'
    UNION ALL SELECT 25638, 'creature_attack_range', '10'
    UNION ALL SELECT 25638, 'armor_rating', 'Medium'
    UNION ALL SELECT 25638, 'cat_armor_special_protection.armor_eff_elemental_acid', '40'
    UNION ALL SELECT 25638, 'cat_armor_special_protection.armor_eff_blast', '100'
    UNION ALL SELECT 25638, 'cat_armor_special_protection.armor_eff_elemental_cold', '100'
    UNION ALL SELECT 25638, 'cat_armor_special_protection.armor_eff_elemental_electrical', '25'
    UNION ALL SELECT 25638, 'cat_armor_special_protection.armor_eff_energy', '95'
    UNION ALL SELECT 25638, 'cat_armor_special_protection.armor_eff_elemental_heat', '60'
    UNION ALL SELECT 25638, 'cat_armor_special_protection.armor_eff_kinetic', '85'
    UNION ALL SELECT 25638, 'cat_armor_vulnerability.armor_eff_restraint', '-'
    UNION ALL SELECT 25638, 'cat_armor_special_protection.armor_eff_stun', '85'
    UNION ALL SELECT 25638, 'creature_weapon', 'object/weapon/ranged/droid/shared_droid_droideka_ranged.iff'
    UNION ALL SELECT 25638, 'creature_damage_max_range', '50'
    UNION ALL SELECT 25639, 'creature_health', '13500'
    UNION ALL SELECT 25639, 'creature_action', '13500'
    UNION ALL SELECT 25639, 'creature_mind', '13500'
    UNION ALL SELECT 25639, 'creature_constitution', '13500'
    UNION ALL SELECT 25639, 'creature_focus', '13500'
    UNION ALL SELECT 25639, 'creature_quickness', '13500'
    UNION ALL SELECT 25639, 'creature_stamina', '13500'
    UNION ALL SELECT 25639, 'creature_strength', '13500'
    UNION ALL SELECT 25639, 'creature_willpower', '13500'
    UNION ALL SELECT 25639, 'creature_ham_min', '12000'
    UNION ALL SELECT 25639, 'creature_ham_max', '15000'
    UNION ALL SELECT 25639, 'creature_is_roaming', '0'
    UNION ALL SELECT 25639, 'creature_is_aggressive', '1'
    UNION ALL SELECT 25639, 'creature_damage_min', '495'
    UNION ALL SELECT 25639, 'creature_damage_max', '700'
    UNION ALL SELECT 25639, 'creature_tohit', '70'
    UNION ALL SELECT 25639, 'creature_xp', '6931'
    UNION ALL SELECT 25639, 'creature_social_group', 'Rebel'
    UNION ALL SELECT 25639, 'creature_group_assist', '1'
    UNION ALL SELECT 25639, 'Pack', '1'
    UNION ALL SELECT 25639, 'killer', '1'
    UNION ALL SELECT 25639, 'creature_attack_range', '12'
    UNION ALL SELECT 25639, 'armor_rating', 'Light'
    UNION ALL SELECT 25639, 'cat_armor_special_protection.armor_eff_elemental_acid', '80'
    UNION ALL SELECT 25639, 'cat_armor_effectiveness.armor_eff_blast', '25'
    UNION ALL SELECT 25639, 'cat_armor_special_protection.armor_eff_elemental_cold', '30'
    UNION ALL SELECT 25639, 'cat_armor_special_protection.armor_eff_elemental_electrical', '30'
    UNION ALL SELECT 25639, 'cat_armor_special_protection.armor_eff_energy', '35'
    UNION ALL SELECT 25639, 'cat_armor_effectiveness.armor_eff_elemental_heat', '25'
    UNION ALL SELECT 25639, 'cat_armor_special_protection.armor_eff_kinetic', '45'
    UNION ALL SELECT 25639, 'cat_armor_vulnerability.armor_eff_restraint', '-'
    UNION ALL SELECT 25639, 'cat_armor_special_protection.armor_eff_stun', '65'
    UNION ALL SELECT 25639, 'creature_weapon', 'object/weapon/ranged/carbine/shared_carbine_dh17.iff'
    UNION ALL SELECT 25639, 'creature_damage_max_range', '50'
    UNION ALL SELECT 25639, 'creature_humanoid', '1'
    UNION ALL SELECT 25640, 'creature_health', '14500'
    UNION ALL SELECT 25640, 'creature_action', '14500'
    UNION ALL SELECT 25640, 'creature_mind', '14500'
    UNION ALL SELECT 25640, 'creature_constitution', '14500'
    UNION ALL SELECT 25640, 'creature_focus', '14500'
    UNION ALL SELECT 25640, 'creature_quickness', '14500'
    UNION ALL SELECT 25640, 'creature_stamina', '14500'
    UNION ALL SELECT 25640, 'creature_strength', '14500'
    UNION ALL SELECT 25640, 'creature_willpower', '14500'
    UNION ALL SELECT 25640, 'creature_ham_min', '13000'
    UNION ALL SELECT 25640, 'creature_ham_max', '16000'
    UNION ALL SELECT 25640, 'creature_is_roaming', '0'
    UNION ALL SELECT 25640, 'creature_is_aggressive', '1'
    UNION ALL SELECT 25640, 'creature_damage_min', '570'
    UNION ALL SELECT 25640, 'creature_damage_max', '850'
    UNION ALL SELECT 25640, 'creature_tohit', '70'
    UNION ALL SELECT 25640, 'creature_xp', '8223'
    UNION ALL SELECT 25640, 'creature_social_group', 'Rebel'
    UNION ALL SELECT 25640, 'creature_group_assist', '1'
    UNION ALL SELECT 25640, 'Pack', '1'
    UNION ALL SELECT 25640, 'killer', '1'
    UNION ALL SELECT 25640, 'creature_attack_range', '12'
    UNION ALL SELECT 25640, 'armor_rating', 'Light'
    UNION ALL SELECT 25640, 'cat_armor_special_protection.armor_eff_elemental_acid', '80'
    UNION ALL SELECT 25640, 'cat_armor_effectiveness.armor_eff_blast', '25'
    UNION ALL SELECT 25640, 'cat_armor_special_protection.armor_eff_elemental_cold', '30'
    UNION ALL SELECT 25640, 'cat_armor_special_protection.armor_eff_elemental_electrical', '30'
    UNION ALL SELECT 25640, 'cat_armor_special_protection.armor_eff_energy', '35'
    UNION ALL SELECT 25640, 'cat_armor_effectiveness.armor_eff_elemental_heat', '25'
    UNION ALL SELECT 25640, 'cat_armor_special_protection.armor_eff_kinetic', '45'
    UNION ALL SELECT 25640, 'cat_armor_vulnerability.armor_eff_restraint', '-'
    UNION ALL SELECT 25640, 'cat_armor_special_protection.armor_eff_stun', '65'
    UNION ALL SELECT 25640, 'creature_weapon', 'object/weapon/ranged/carbine/shared_carbine_dh17.iff'
    UNION ALL SELECT 25640, 'creature_damage_max_range', '50'
    UNION ALL SELECT 25640, 'creature_humanoid', '1'
    UNION ALL SELECT 25641, 'creature_health', '22500'
    UNION ALL SELECT 25641, 'creature_action', '22500'
    UNION ALL SELECT 25641, 'creature_mind', '22500'
    UNION ALL SELECT 25641, 'creature_constitution', '22500'
    UNION ALL SELECT 25641, 'creature_focus', '22500'
    UNION ALL SELECT 25641, 'creature_quickness', '22500'
    UNION ALL SELECT 25641, 'creature_stamina', '22500'
    UNION ALL SELECT 25641, 'creature_strength', '22500'
    UNION ALL SELECT 25641, 'creature_willpower', '22500'
    UNION ALL SELECT 25641, 'creature_ham_min', '20000'
    UNION ALL SELECT 25641, 'creature_ham_max', '25000'
    UNION ALL SELECT 25641, 'creature_is_roaming', '0'
    UNION ALL SELECT 25641, 'creature_is_aggressive', '1'
    UNION ALL SELECT 25641, 'creature_damage_min', '620'
    UNION ALL SELECT 25641, 'creature_damage_max', '950'
    UNION ALL SELECT 25641, 'creature_tohit', '78'
    UNION ALL SELECT 25641, 'creature_xp', '9150'
    UNION ALL SELECT 25641, 'creature_social_group', 'Rebel'
    UNION ALL SELECT 25641, 'creature_group_assist', '1'
    UNION ALL SELECT 25641, 'Pack', '1'
    UNION ALL SELECT 25641, 'killer', '1'
    UNION ALL SELECT 25641, 'creature_attack_range', '12'
    UNION ALL SELECT 25641, 'armor_rating', 'Medium'
    UNION ALL SELECT 25641, 'cat_armor_special_protection.armor_eff_elemental_acid', '80'
    UNION ALL SELECT 25641, 'cat_armor_effectiveness.armor_eff_blast', '25'
    UNION ALL SELECT 25641, 'cat_armor_special_protection.armor_eff_elemental_cold', '30'
    UNION ALL SELECT 25641, 'cat_armor_special_protection.armor_eff_elemental_electrical', '30'
    UNION ALL SELECT 25641, 'cat_armor_special_protection.armor_eff_energy', '35'
    UNION ALL SELECT 25641, 'cat_armor_effectiveness.armor_eff_elemental_heat', '25'
    UNION ALL SELECT 25641, 'cat_armor_special_protection.armor_eff_kinetic', '45'
    UNION ALL SELECT 25641, 'cat_armor_vulnerability.armor_eff_restraint', '-'
    UNION ALL SELECT 25641, 'cat_armor_special_protection.armor_eff_stun', '65'
    UNION ALL SELECT 25641, 'creature_weapon', 'object/weapon/ranged/carbine/shared_carbine_dh17.iff'
    UNION ALL SELECT 25641, 'creature_damage_max_range', '50'
    UNION ALL SELECT 25641, 'creature_humanoid', '1'
    UNION ALL SELECT 25642, 'creature_health', '32500'
    UNION ALL SELECT 25642, 'creature_action', '32500'
    UNION ALL SELECT 25642, 'creature_mind', '32500'
    UNION ALL SELECT 25642, 'creature_constitution', '32500'
    UNION ALL SELECT 25642, 'creature_focus', '32500'
    UNION ALL SELECT 25642, 'creature_quickness', '32500'
    UNION ALL SELECT 25642, 'creature_stamina', '32500'
    UNION ALL SELECT 25642, 'creature_strength', '32500'
    UNION ALL SELECT 25642, 'creature_willpower', '32500'
    UNION ALL SELECT 25642, 'creature_ham_min', '29000'
    UNION ALL SELECT 25642, 'creature_ham_max', '36000'
    UNION ALL SELECT 25642, 'creature_is_roaming', '0'
    UNION ALL SELECT 25642, 'creature_is_aggressive', '1'
    UNION ALL SELECT 25642, 'creature_damage_min', '670'
    UNION ALL SELECT 25642, 'creature_damage_max', '1050'
    UNION ALL SELECT 25642, 'creature_tohit', '78'
    UNION ALL SELECT 25642, 'creature_xp', '10174'
    UNION ALL SELECT 25642, 'creature_social_group', 'Rebel'
    UNION ALL SELECT 25642, 'creature_group_assist', '1'
    UNION ALL SELECT 25642, 'Pack', '1'
    UNION ALL SELECT 25642, 'killer', '1'
    UNION ALL SELECT 25642, 'creature_attack_range', '12'
    UNION ALL SELECT 25642, 'armor_rating', 'Medium'
    UNION ALL SELECT 25642, 'cat_armor_special_protection.armor_eff_elemental_acid', '80'
    UNION ALL SELECT 25642, 'cat_armor_effectiveness.armor_eff_blast', '25'
    UNION ALL SELECT 25642, 'cat_armor_special_protection.armor_eff_elemental_cold', '30'
    UNION ALL SELECT 25642, 'cat_armor_special_protection.armor_eff_elemental_electrical', '30'
    UNION ALL SELECT 25642, 'cat_armor_special_protection.armor_eff_energy', '45'
    UNION ALL SELECT 25642, 'cat_armor_effectiveness.armor_eff_elemental_heat', '25'
    UNION ALL SELECT 25642, 'cat_armor_special_protection.armor_eff_kinetic', '45'
    UNION ALL SELECT 25642, 'cat_armor_vulnerability.armor_eff_restraint', '-'
    UNION ALL SELECT 25642, 'cat_armor_special_protection.armor_eff_stun', '65'
    UNION ALL SELECT 25642, 'creature_weapon', 'object/weapon/ranged/carbine/shared_carbine_dh17.iff'
    UNION ALL SELECT 25642, 'creature_damage_max_range', '50'
    UNION ALL SELECT 25642, 'creature_humanoid', '1'
    UNION ALL SELECT 25643, 'creature_health', '49000'
    UNION ALL SELECT 25643, 'creature_action', '49000'
    UNION ALL SELECT 25643, 'creature_mind', '49000'
    UNION ALL SELECT 25643, 'creature_constitution', '49000'
    UNION ALL SELECT 25643, 'creature_focus', '49000'
    UNION ALL SELECT 25643, 'creature_quickness', '49000'
    UNION ALL SELECT 25643, 'creature_stamina', '49000'
    UNION ALL SELECT 25643, 'creature_strength', '49000'
    UNION ALL SELECT 25643, 'creature_willpower', '49000'
    UNION ALL SELECT 25643, 'creature_ham_min', '44000'
    UNION ALL SELECT 25643, 'creature_ham_max', '54000'
    UNION ALL SELECT 25643, 'creature_is_roaming', '0'
    UNION ALL SELECT 25643, 'creature_is_aggressive', '1'
    UNION ALL SELECT 25643, 'creature_damage_min', '745'
    UNION ALL SELECT 25643, 'creature_damage_max', '1200'
    UNION ALL SELECT 25643, 'creature_tohit', '82'
    UNION ALL SELECT 25643, 'creature_xp', '11390'
    UNION ALL SELECT 25643, 'creature_social_group', 'Rebel'
    UNION ALL SELECT 25643, 'creature_group_assist', '1'
    UNION ALL SELECT 25643, 'Pack', '1'
    UNION ALL SELECT 25643, 'killer', '1'
    UNION ALL SELECT 25643, 'creature_attack_range', '12'
    UNION ALL SELECT 25643, 'armor_rating', 'Medium'
    UNION ALL SELECT 25643, 'cat_armor_special_protection.armor_eff_elemental_acid', '80'
    UNION ALL SELECT 25643, 'cat_armor_effectiveness.armor_eff_blast', '25'
    UNION ALL SELECT 25643, 'cat_armor_special_protection.armor_eff_elemental_cold', '30'
    UNION ALL SELECT 25643, 'cat_armor_special_protection.armor_eff_elemental_electrical', '30'
    UNION ALL SELECT 25643, 'cat_armor_special_protection.armor_eff_energy', '50'
    UNION ALL SELECT 25643, 'cat_armor_effectiveness.armor_eff_elemental_heat', '25'
    UNION ALL SELECT 25643, 'cat_armor_special_protection.armor_eff_kinetic', '50'
    UNION ALL SELECT 25643, 'cat_armor_vulnerability.armor_eff_restraint', '-'
    UNION ALL SELECT 25643, 'cat_armor_special_protection.armor_eff_stun', '65'
    UNION ALL SELECT 25643, 'creature_weapon', 'object/weapon/ranged/carbine/shared_carbine_dh17.iff'
    UNION ALL SELECT 25643, 'creature_damage_max_range', '50'
    UNION ALL SELECT 25643, 'creature_humanoid', '1'
    UNION ALL SELECT 25644, 'creature_health', '90000'
    UNION ALL SELECT 25644, 'creature_action', '90000'
    UNION ALL SELECT 25644, 'creature_mind', '90000'
    UNION ALL SELECT 25644, 'creature_constitution', '90000'
    UNION ALL SELECT 25644, 'creature_focus', '90000'
    UNION ALL SELECT 25644, 'creature_quickness', '90000'
    UNION ALL SELECT 25644, 'creature_stamina', '90000'
    UNION ALL SELECT 25644, 'creature_strength', '90000'
    UNION ALL SELECT 25644, 'creature_willpower', '90000'
    UNION ALL SELECT 25644, 'creature_ham_min', '81000'
    UNION ALL SELECT 25644, 'creature_ham_max', '99000'
    UNION ALL SELECT 25644, 'creature_is_roaming', '0'
    UNION ALL SELECT 25644, 'creature_is_aggressive', '1'
    UNION ALL SELECT 25644, 'creature_damage_min', '895'
    UNION ALL SELECT 25644, 'creature_damage_max', '1500'
    UNION ALL SELECT 25644, 'creature_tohit', '86'
    UNION ALL SELECT 25644, 'creature_xp', '14314'
    UNION ALL SELECT 25644, 'creature_social_group', 'Rebel'
    UNION ALL SELECT 25644, 'creature_group_assist', '1'
    UNION ALL SELECT 25644, 'Pack', '1'
    UNION ALL SELECT 25644, 'killer', '1'
    UNION ALL SELECT 25644, 'creature_attack_range', '12'
    UNION ALL SELECT 25644, 'armor_rating', 'Medium'
    UNION ALL SELECT 25644, 'cat_armor_special_protection.armor_eff_elemental_acid', '80'
    UNION ALL SELECT 25644, 'cat_armor_effectiveness.armor_eff_blast', '30'
    UNION ALL SELECT 25644, 'cat_armor_special_protection.armor_eff_elemental_cold', '30'
    UNION ALL SELECT 25644, 'cat_armor_special_protection.armor_eff_elemental_electrical', '30'
    UNION ALL SELECT 25644, 'cat_armor_special_protection.armor_eff_energy', '65'
    UNION ALL SELECT 25644, 'cat_armor_effectiveness.armor_eff_elemental_heat', '30'
    UNION ALL SELECT 25644, 'cat_armor_special_protection.armor_eff_kinetic', '50'
    UNION ALL SELECT 25644, 'cat_armor_vulnerability.armor_eff_restraint', '-'
    UNION ALL SELECT 25644, 'cat_armor_special_protection.armor_eff_stun', '65'
    UNION ALL SELECT 25644, 'creature_weapon', 'object/weapon/ranged/rifle/shared_rifle_t21.iff'
    UNION ALL SELECT 25644, 'creature_damage_max_range', '64'
    UNION ALL SELECT 25644, 'creature_humanoid', '1'
    UNION ALL SELECT 25645, 'creature_health', '140000'
    UNION ALL SELECT 25645, 'creature_action', '140000'
    UNION ALL SELECT 25645, 'creature_mind', '140000'
    UNION ALL SELECT 25645, 'creature_constitution', '140000'
    UNION ALL SELECT 25645, 'creature_focus', '140000'
    UNION ALL SELECT 25645, 'creature_quickness', '140000'
    UNION ALL SELECT 25645, 'creature_stamina', '140000'
    UNION ALL SELECT 25645, 'creature_strength', '140000'
    UNION ALL SELECT 25645, 'creature_willpower', '140000'
    UNION ALL SELECT 25645, 'creature_ham_min', '126000'
    UNION ALL SELECT 25645, 'creature_ham_max', '154000'
    UNION ALL SELECT 25645, 'creature_is_roaming', '0'
    UNION ALL SELECT 25645, 'creature_is_aggressive', '1'
    UNION ALL SELECT 25645, 'creature_damage_min', '1045'
    UNION ALL SELECT 25645, 'creature_damage_max', '1800'
    UNION ALL SELECT 25645, 'creature_tohit', '86'
    UNION ALL SELECT 25645, 'creature_xp', '17178'
    UNION ALL SELECT 25645, 'creature_social_group', 'Rebel'
    UNION ALL SELECT 25645, 'creature_group_assist', '1'
    UNION ALL SELECT 25645, 'Pack', '1'
    UNION ALL SELECT 25645, 'killer', '1'
    UNION ALL SELECT 25645, 'creature_attack_range', '12'
    UNION ALL SELECT 25645, 'armor_rating', 'Medium'
    UNION ALL SELECT 25645, 'cat_armor_special_protection.armor_eff_elemental_acid', '80'
    UNION ALL SELECT 25645, 'cat_armor_effectiveness.armor_eff_blast', '40'
    UNION ALL SELECT 25645, 'cat_armor_special_protection.armor_eff_elemental_cold', '30'
    UNION ALL SELECT 25645, 'cat_armor_special_protection.armor_eff_elemental_electrical', '30'
    UNION ALL SELECT 25645, 'cat_armor_special_protection.armor_eff_energy', '75'
    UNION ALL SELECT 25645, 'cat_armor_effectiveness.armor_eff_elemental_heat', '40'
    UNION ALL SELECT 25645, 'cat_armor_special_protection.armor_eff_kinetic', '65'
    UNION ALL SELECT 25645, 'cat_armor_vulnerability.armor_eff_restraint', '-'
    UNION ALL SELECT 25645, 'cat_armor_special_protection.armor_eff_stun', '65'
    UNION ALL SELECT 25645, 'creature_weapon', 'object/weapon/ranged/rifle/shared_rifle_t21.iff'
    UNION ALL SELECT 25645, 'creature_damage_max_range', '64'
    UNION ALL SELECT 25645, 'creature_humanoid', '1'
    UNION ALL SELECT 25646, 'creature_health', '177500'
    UNION ALL SELECT 25646, 'creature_action', '177500'
    UNION ALL SELECT 25646, 'creature_mind', '177500'
    UNION ALL SELECT 25646, 'creature_constitution', '177500'
    UNION ALL SELECT 25646, 'creature_focus', '177500'
    UNION ALL SELECT 25646, 'creature_quickness', '177500'
    UNION ALL SELECT 25646, 'creature_stamina', '177500'
    UNION ALL SELECT 25646, 'creature_strength', '177500'
    UNION ALL SELECT 25646, 'creature_willpower', '177500'
    UNION ALL SELECT 25646, 'creature_ham_min', '160000'
    UNION ALL SELECT 25646, 'creature_ham_max', '195000'
    UNION ALL SELECT 25646, 'creature_is_roaming', '0'
    UNION ALL SELECT 25646, 'creature_is_aggressive', '1'
    UNION ALL SELECT 25646, 'creature_damage_min', '1145'
    UNION ALL SELECT 25646, 'creature_damage_max', '2000'
    UNION ALL SELECT 25646, 'creature_tohit', '90'
    UNION ALL SELECT 25646, 'creature_xp', '19008'
    UNION ALL SELECT 25646, 'creature_social_group', 'Rebel'
    UNION ALL SELECT 25646, 'creature_group_assist', '1'
    UNION ALL SELECT 25646, 'Pack', '1'
    UNION ALL SELECT 25646, 'killer', '1'
    UNION ALL SELECT 25646, 'creature_attack_range', '12'
    UNION ALL SELECT 25646, 'armor_rating', 'Heavy'
    UNION ALL SELECT 25646, 'cat_armor_special_protection.armor_eff_elemental_acid', '80'
    UNION ALL SELECT 25646, 'cat_armor_effectiveness.armor_eff_blast', '45'
    UNION ALL SELECT 25646, 'cat_armor_special_protection.armor_eff_elemental_cold', '30'
    UNION ALL SELECT 25646, 'cat_armor_special_protection.armor_eff_elemental_electrical', '30'
    UNION ALL SELECT 25646, 'cat_armor_special_protection.armor_eff_energy', '75'
    UNION ALL SELECT 25646, 'cat_armor_effectiveness.armor_eff_elemental_heat', '45'
    UNION ALL SELECT 25646, 'cat_armor_special_protection.armor_eff_kinetic', '70'
    UNION ALL SELECT 25646, 'cat_armor_vulnerability.armor_eff_restraint', '-'
    UNION ALL SELECT 25646, 'cat_armor_special_protection.armor_eff_stun', '65'
    UNION ALL SELECT 25646, 'creature_weapon', 'object/weapon/ranged/rifle/shared_rifle_t21.iff'
    UNION ALL SELECT 25646, 'creature_damage_max_range', '64'
    UNION ALL SELECT 25646, 'creature_humanoid', '1'
    UNION ALL SELECT 25647, 'creature_health', '231000'
    UNION ALL SELECT 25647, 'creature_action', '231000'
    UNION ALL SELECT 25647, 'creature_mind', '231000'
    UNION ALL SELECT 25647, 'creature_constitution', '231000'
    UNION ALL SELECT 25647, 'creature_focus', '231000'
    UNION ALL SELECT 25647, 'creature_quickness', '231000'
    UNION ALL SELECT 25647, 'creature_stamina', '231000'
    UNION ALL SELECT 25647, 'creature_strength', '231000'
    UNION ALL SELECT 25647, 'creature_willpower', '231000'
    UNION ALL SELECT 25647, 'creature_ham_min', '208000'
    UNION ALL SELECT 25647, 'creature_ham_max', '254000'
    UNION ALL SELECT 25647, 'creature_is_roaming', '0'
    UNION ALL SELECT 25647, 'creature_is_aggressive', '1'
    UNION ALL SELECT 25647, 'creature_damage_min', '1270'
    UNION ALL SELECT 25647, 'creature_damage_max', '2250'
    UNION ALL SELECT 25647, 'creature_tohit', '90'
    UNION ALL SELECT 25647, 'creature_xp', '21533'
    UNION ALL SELECT 25647, 'creature_social_group', 'Rebel'
    UNION ALL SELECT 25647, 'creature_group_assist', '1'
    UNION ALL SELECT 25647, 'Pack', '1'
    UNION ALL SELECT 25647, 'killer', '1'
    UNION ALL SELECT 25647, 'creature_attack_range', '12'
    UNION ALL SELECT 25647, 'armor_rating', 'Heavy'
    UNION ALL SELECT 25647, 'cat_armor_special_protection.armor_eff_elemental_acid', '80'
    UNION ALL SELECT 25647, 'cat_armor_effectiveness.armor_eff_blast', '45'
    UNION ALL SELECT 25647, 'cat_armor_special_protection.armor_eff_elemental_cold', '30'
    UNION ALL SELECT 25647, 'cat_armor_special_protection.armor_eff_elemental_electrical', '30'
    UNION ALL SELECT 25647, 'cat_armor_special_protection.armor_eff_energy', '90'
    UNION ALL SELECT 25647, 'cat_armor_effectiveness.armor_eff_elemental_heat', '45'
    UNION ALL SELECT 25647, 'cat_armor_special_protection.armor_eff_kinetic', '80'
    UNION ALL SELECT 25647, 'cat_armor_vulnerability.armor_eff_restraint', '-'
    UNION ALL SELECT 25647, 'cat_armor_special_protection.armor_eff_stun', '65'
    UNION ALL SELECT 25647, 'creature_weapon', 'object/weapon/ranged/rifle/shared_rifle_t21.iff'
    UNION ALL SELECT 25647, 'creature_damage_max_range', '64'
    UNION ALL SELECT 25647, 'creature_humanoid', '1'
    UNION ALL SELECT 25648, 'creature_health', '32500'
    UNION ALL SELECT 25648, 'creature_action', '32500'
    UNION ALL SELECT 25648, 'creature_mind', '32500'
    UNION ALL SELECT 25648, 'creature_constitution', '32500'
    UNION ALL SELECT 25648, 'creature_focus', '32500'
    UNION ALL SELECT 25648, 'creature_quickness', '32500'
    UNION ALL SELECT 25648, 'creature_stamina', '32500'
    UNION ALL SELECT 25648, 'creature_strength', '32500'
    UNION ALL SELECT 25648, 'creature_willpower', '32500'
    UNION ALL SELECT 25648, 'creature_ham_min', '29000'
    UNION ALL SELECT 25648, 'creature_ham_max', '36000'
    UNION ALL SELECT 25648, 'creature_is_roaming', '0'
    UNION ALL SELECT 25648, 'creature_is_aggressive', '1'
    UNION ALL SELECT 25648, 'creature_damage_min', '670'
    UNION ALL SELECT 25648, 'creature_damage_max', '1050'
    UNION ALL SELECT 25648, 'creature_tohit', '78'
    UNION ALL SELECT 25648, 'creature_xp', '10174'
    UNION ALL SELECT 25648, 'creature_social_group', 'Rebel'
    UNION ALL SELECT 25648, 'creature_group_assist', '1'
    UNION ALL SELECT 25648, 'Pack', '1'
    UNION ALL SELECT 25648, 'killer', '1'
    UNION ALL SELECT 25648, 'creature_attack_range', '12'
    UNION ALL SELECT 25648, 'armor_rating', 'Medium'
    UNION ALL SELECT 25648, 'cat_armor_special_protection.armor_eff_elemental_acid', '80'
    UNION ALL SELECT 25648, 'cat_armor_effectiveness.armor_eff_blast', '25'
    UNION ALL SELECT 25648, 'cat_armor_special_protection.armor_eff_elemental_cold', '30'
    UNION ALL SELECT 25648, 'cat_armor_special_protection.armor_eff_elemental_electrical', '30'
    UNION ALL SELECT 25648, 'cat_armor_special_protection.armor_eff_energy', '45'
    UNION ALL SELECT 25648, 'cat_armor_effectiveness.armor_eff_elemental_heat', '25'
    UNION ALL SELECT 25648, 'cat_armor_special_protection.armor_eff_kinetic', '45'
    UNION ALL SELECT 25648, 'cat_armor_vulnerability.armor_eff_restraint', '-'
    UNION ALL SELECT 25648, 'cat_armor_special_protection.armor_eff_stun', '65'
    UNION ALL SELECT 25648, 'creature_weapon', 'object/weapon/ranged/carbine/shared_carbine_dh17.iff'
    UNION ALL SELECT 25648, 'creature_damage_max_range', '50'
    UNION ALL SELECT 25648, 'creature_humanoid', '1'
    UNION ALL SELECT 25649, 'creature_health', '62000'
    UNION ALL SELECT 25649, 'creature_action', '62000'
    UNION ALL SELECT 25649, 'creature_mind', '62000'
    UNION ALL SELECT 25649, 'creature_constitution', '62000'
    UNION ALL SELECT 25649, 'creature_focus', '62000'
    UNION ALL SELECT 25649, 'creature_quickness', '62000'
    UNION ALL SELECT 25649, 'creature_stamina', '62000'
    UNION ALL SELECT 25649, 'creature_strength', '62000'
    UNION ALL SELECT 25649, 'creature_willpower', '62000'
    UNION ALL SELECT 25649, 'creature_ham_min', '56000'
    UNION ALL SELECT 25649, 'creature_ham_max', '68000'
    UNION ALL SELECT 25649, 'creature_is_roaming', '0'
    UNION ALL SELECT 25649, 'creature_is_aggressive', '1'
    UNION ALL SELECT 25649, 'creature_damage_min', '795'
    UNION ALL SELECT 25649, 'creature_damage_max', '1300'
    UNION ALL SELECT 25649, 'creature_tohit', '82'
    UNION ALL SELECT 25649, 'creature_xp', '12612'
    UNION ALL SELECT 25649, 'creature_social_group', 'Rebel'
    UNION ALL SELECT 25649, 'creature_group_assist', '1'
    UNION ALL SELECT 25649, 'Pack', '1'
    UNION ALL SELECT 25649, 'killer', '1'
    UNION ALL SELECT 25649, 'creature_attack_range', '10'
    UNION ALL SELECT 25649, 'armor_rating', 'Medium'
    UNION ALL SELECT 25649, 'cat_armor_special_protection.armor_eff_elemental_acid', '40'
    UNION ALL SELECT 25649, 'cat_armor_special_protection.armor_eff_blast', '100'
    UNION ALL SELECT 25649, 'cat_armor_special_protection.armor_eff_elemental_cold', '100'
    UNION ALL SELECT 25649, 'cat_armor_special_protection.armor_eff_elemental_electrical', '25'
    UNION ALL SELECT 25649, 'cat_armor_special_protection.armor_eff_energy', '75'
    UNION ALL SELECT 25649, 'cat_armor_special_protection.armor_eff_elemental_heat', '60'
    UNION ALL SELECT 25649, 'cat_armor_special_protection.armor_eff_kinetic', '75'
    UNION ALL SELECT 25649, 'cat_armor_vulnerability.armor_eff_restraint', '-'
    UNION ALL SELECT 25649, 'cat_armor_special_protection.armor_eff_stun', '85'
    UNION ALL SELECT 25649, 'creature_weapon', 'object/weapon/ranged/droid/shared_droid_droideka_ranged.iff'
    UNION ALL SELECT 25649, 'creature_damage_max_range', '50'
    UNION ALL SELECT 25650, 'creature_health', '149000'
    UNION ALL SELECT 25650, 'creature_action', '149000'
    UNION ALL SELECT 25650, 'creature_mind', '149000'
    UNION ALL SELECT 25650, 'creature_constitution', '149000'
    UNION ALL SELECT 25650, 'creature_focus', '149000'
    UNION ALL SELECT 25650, 'creature_quickness', '149000'
    UNION ALL SELECT 25650, 'creature_stamina', '149000'
    UNION ALL SELECT 25650, 'creature_strength', '149000'
    UNION ALL SELECT 25650, 'creature_willpower', '149000'
    UNION ALL SELECT 25650, 'creature_ham_min', '134000'
    UNION ALL SELECT 25650, 'creature_ham_max', '164000'
    UNION ALL SELECT 25650, 'creature_is_roaming', '0'
    UNION ALL SELECT 25650, 'creature_is_aggressive', '1'
    UNION ALL SELECT 25650, 'creature_damage_min', '1245'
    UNION ALL SELECT 25650, 'creature_damage_max', '2200'
    UNION ALL SELECT 25650, 'creature_tohit', '90'
    UNION ALL SELECT 25650, 'creature_xp', '18911'
    UNION ALL SELECT 25650, 'creature_social_group', 'Rebel'
    UNION ALL SELECT 25650, 'creature_group_assist', '1'
    UNION ALL SELECT 25650, 'Pack', '1'
    UNION ALL SELECT 25650, 'killer', '1'
    UNION ALL SELECT 25650, 'creature_attack_range', '10'
    UNION ALL SELECT 25650, 'armor_rating', 'Medium'
    UNION ALL SELECT 25650, 'cat_armor_special_protection.armor_eff_elemental_acid', '40'
    UNION ALL SELECT 25650, 'cat_armor_special_protection.armor_eff_blast', '100'
    UNION ALL SELECT 25650, 'cat_armor_special_protection.armor_eff_elemental_cold', '100'
    UNION ALL SELECT 25650, 'cat_armor_special_protection.armor_eff_elemental_electrical', '25'
    UNION ALL SELECT 25650, 'cat_armor_special_protection.armor_eff_energy', '95'
    UNION ALL SELECT 25650, 'cat_armor_special_protection.armor_eff_elemental_heat', '60'
    UNION ALL SELECT 25650, 'cat_armor_special_protection.armor_eff_kinetic', '85'
    UNION ALL SELECT 25650, 'cat_armor_vulnerability.armor_eff_restraint', '-'
    UNION ALL SELECT 25650, 'cat_armor_special_protection.armor_eff_stun', '85'
    UNION ALL SELECT 25650, 'creature_weapon', 'object/weapon/ranged/droid/shared_droid_droideka_ranged.iff'
    UNION ALL SELECT 25650, 'creature_damage_max_range', '50'
  ) v INNER JOIN attributes a ON (a.name = v.name);

-- things
INSERT IGNORE INTO item_types (id, object_string, stf_name, stf_file, stf_detail_name, stf_detail_file, bazaar_category, equipSlots, equipRestrictions, complete, b_isSitable, container) VALUES
  (9901, 'object/tangible/loot/dungeon/corellian_corvette/shared_rebel_rescue_intel.iff', 'rebel_rescue_intel', 'item_n', 'rebel_rescue_intel', 'item_d', 8205, '0', 0, 'No', 0, 0),
  (9902, 'object/tangible/loot/dungeon/corellian_corvette/shared_rebel_rescue_filler01.iff', 'rebel_rescue_filler01', 'item_n', 'rebel_rescue_filler01', 'item_d', 8205, '0', 0, 'No', 0, 0),
  (9903, 'object/tangible/loot/dungeon/corellian_corvette/shared_rebel_rescue_filler02.iff', 'rebel_rescue_filler02', 'item_n', 'rebel_rescue_filler02', 'item_d', 8205, '0', 0, 'No', 0, 0),
  (9904, 'object/tangible/loot/dungeon/corellian_corvette/shared_rebel_destroy_intel.iff', 'rebel_destroy_intel', 'item_n', 'rebel_destroy_intel', 'item_d', 8205, '0', 0, 'No', 0, 0),
  (9905, 'object/tangible/loot/dungeon/corellian_corvette/shared_rebel_destroy_filler01.iff', 'rebel_destroy_filler01', 'item_n', 'rebel_destroy_filler01', 'item_d', 8205, '0', 0, 'No', 0, 0),
  (9906, 'object/tangible/loot/dungeon/corellian_corvette/shared_rebel_destroy_filler02.iff', 'rebel_destroy_filler02', 'item_n', 'rebel_destroy_filler02', 'item_d', 8205, '0', 0, 'No', 0, 0),
  (9907, 'object/tangible/loot/dungeon/corellian_corvette/shared_rebel_assassin_intel.iff', 'rebel_assassin_intel', 'item_n', 'rebel_assassin_intel', 'item_d', 8205, '0', 0, 'No', 0, 0),
  (9908, 'object/tangible/loot/dungeon/corellian_corvette/shared_rebel_assassin_filler01.iff', 'rebel_assassin_filler01', 'item_n', 'rebel_assassin_filler01', 'item_d', 8205, '0', 0, 'No', 0, 0),
  (9909, 'object/tangible/loot/dungeon/corellian_corvette/shared_rebel_assassin_filler02.iff', 'rebel_assassin_filler02', 'item_n', 'rebel_assassin_filler02', 'item_d', 8205, '0', 0, 'No', 0, 0),
  (9910, 'object/tangible/loot/dungeon/corellian_corvette/shared_imperial_rescue_intel.iff', 'imperial_rescue_intel', 'item_n', 'imperial_rescue_intel', 'item_d', 8205, '0', 0, 'No', 0, 0),
  (9911, 'object/tangible/loot/dungeon/corellian_corvette/shared_imperial_rescue_filler01.iff', 'imperial_rescue_filler01', 'item_n', 'imperial_rescue_filler01', 'item_d', 8205, '0', 0, 'No', 0, 0),
  (9912, 'object/tangible/loot/dungeon/corellian_corvette/shared_imperial_rescue_filler02.iff', 'imperial_rescue_filler02', 'item_n', 'imperial_rescue_filler02', 'item_d', 8205, '0', 0, 'No', 0, 0),
  (9913, 'object/tangible/loot/dungeon/corellian_corvette/shared_imperial_destroy_intel.iff', 'imperial_destroy_intel', 'item_n', 'imperial_destroy_intel', 'item_d', 8205, '0', 0, 'No', 0, 0),
  (9914, 'object/tangible/loot/dungeon/corellian_corvette/shared_imperial_destroy_filler01.iff', 'imperial_destroy_filler01', 'item_n', 'imperial_destroy_filler01', 'item_d', 8205, '0', 0, 'No', 0, 0),
  (9915, 'object/tangible/loot/dungeon/corellian_corvette/shared_imperial_destroy_filler02.iff', 'imperial_destroy_filler02', 'item_n', 'imperial_destroy_filler02', 'item_d', 8205, '0', 0, 'No', 0, 0),
  (9916, 'object/tangible/loot/dungeon/corellian_corvette/shared_imperial_assassin_intel.iff', 'imperial_assassin_intel', 'item_n', 'imperial_assassin_intel', 'item_d', 8205, '0', 0, 'No', 0, 0),
  (9917, 'object/tangible/loot/dungeon/corellian_corvette/shared_imperial_assassin_filler01.iff', 'imperial_assassin_filler01', 'item_n', 'imperial_assassin_filler01', 'item_d', 8205, '0', 0, 'No', 0, 0),
  (9918, 'object/tangible/loot/dungeon/corellian_corvette/shared_imperial_assassin_filler02.iff', 'imperial_assassin_filler02', 'item_n', 'imperial_assassin_filler02', 'item_d', 8205, '0', 0, 'No', 0, 0),
  (9919, 'object/tangible/loot/dungeon/corellian_corvette/shared_neutral_rescue_intel.iff', 'neutral_rescue_intel', 'item_n', 'neutral_rescue_intel', 'item_d', 8205, '0', 0, 'No', 0, 0),
  (9920, 'object/tangible/loot/dungeon/corellian_corvette/shared_neutral_rescue_filler01.iff', 'neutral_rescue_filler01', 'item_n', 'neutral_rescue_filler01', 'item_d', 8205, '0', 0, 'No', 0, 0),
  (9921, 'object/tangible/loot/dungeon/corellian_corvette/shared_neutral_rescue_filler02.iff', 'neutral_rescue_filler02', 'item_n', 'neutral_rescue_filler02', 'item_d', 8205, '0', 0, 'No', 0, 0),
  (9922, 'object/tangible/loot/dungeon/corellian_corvette/shared_neutral_destroy_intel.iff', 'neutral_destroy_intel', 'item_n', 'neutral_destroy_intel', 'item_d', 8205, '0', 0, 'No', 0, 0),
  (9923, 'object/tangible/loot/dungeon/corellian_corvette/shared_neutral_destroy_filler01.iff', 'neutral_destroy_filler01', 'item_n', 'neutral_destroy_filler01', 'item_d', 8205, '0', 0, 'No', 0, 0),
  (9924, 'object/tangible/loot/dungeon/corellian_corvette/shared_neutral_destroy_filler02.iff', 'neutral_destroy_filler02', 'item_n', 'neutral_destroy_filler02', 'item_d', 8205, '0', 0, 'No', 0, 0),
  (9925, 'object/tangible/loot/dungeon/corellian_corvette/shared_neutral_assassin_intel.iff', 'neutral_assassin_intel', 'item_n', 'neutral_assassin_intel', 'item_d', 8205, '0', 0, 'No', 0, 0),
  (9926, 'object/tangible/loot/dungeon/corellian_corvette/shared_neutral_assassin_filler01.iff', 'neutral_assassin_filler01', 'item_n', 'neutral_assassin_filler01', 'item_d', 8205, '0', 0, 'No', 0, 0),
  (9927, 'object/tangible/loot/dungeon/corellian_corvette/shared_neutral_assassin_filler02.iff', 'neutral_assassin_filler02', 'item_n', 'neutral_assassin_filler02', 'item_d', 8205, '0', 0, 'No', 0, 0),
  (9928, 'object/tangible/travel/travel_ticket/shared_dungeon_ticket.iff', 'dungeon_ticket', 'dungeon/space_dungeon', 'dungeon_ticket_d', 'dungeon/space_dungeon', 8205, '0', 0, 'No', 0, 0),
  (9929, 'object/tangible/loot/dungeon/corellian_corvette/shared_bootdisk.iff', 'corvette_bootdisk_4', 'item_n', 'corvette_bootdisk_4', 'item_d', 8205, '0', 0, 'No', 0, 0),
  (9930, 'object/tangible/dungeon/shared_droid_maint_module.iff', 'corvette_droid_maint_module', 'obj_n', 'corvette_droid_maint_module', 'obj_d', 8205, '0', 0, 'No', 0, 0),
  (9931, 'object/tangible/loot/loot_schematic/shared_corellian_corvette_landspeeder_av21_schematic.iff', 'landspeeder_av21_schematic', 'craft_item_ingredients_n', 'landspeeder_av21_schematic', 'craft_item_ingredients_d', 8205, '0', 0, 'No', 0, 0);

INSERT IGNORE INTO item_family_attribute_defaults (item_type_id, attribute_id, family_id, attribute_value, attribute_value_max, attribute_order, attribute_type)
  SELECT v.id, a.id, 9, v.value, '', IF(a.name = 'volume', 3, 5), 0 FROM (
    SELECT 9901 AS id, 'volume' AS name, '1' AS value
    UNION ALL SELECT 9901, 'original_name', '@item_n:rebel_rescue_intel'
    UNION ALL SELECT 9901, 'no_trade', '1'
    UNION ALL SELECT 9902, 'volume', '1'
    UNION ALL SELECT 9902, 'original_name', '@item_n:rebel_rescue_filler01'
    UNION ALL SELECT 9902, 'no_trade', '1'
    UNION ALL SELECT 9903, 'volume', '1'
    UNION ALL SELECT 9903, 'original_name', '@item_n:rebel_rescue_filler02'
    UNION ALL SELECT 9903, 'no_trade', '1'
    UNION ALL SELECT 9904, 'volume', '1'
    UNION ALL SELECT 9904, 'original_name', '@item_n:rebel_destroy_intel'
    UNION ALL SELECT 9904, 'no_trade', '1'
    UNION ALL SELECT 9905, 'volume', '1'
    UNION ALL SELECT 9905, 'original_name', '@item_n:rebel_destroy_filler01'
    UNION ALL SELECT 9905, 'no_trade', '1'
    UNION ALL SELECT 9906, 'volume', '1'
    UNION ALL SELECT 9906, 'original_name', '@item_n:rebel_destroy_filler02'
    UNION ALL SELECT 9906, 'no_trade', '1'
    UNION ALL SELECT 9907, 'volume', '1'
    UNION ALL SELECT 9907, 'original_name', '@item_n:rebel_assassin_intel'
    UNION ALL SELECT 9907, 'no_trade', '1'
    UNION ALL SELECT 9908, 'volume', '1'
    UNION ALL SELECT 9908, 'original_name', '@item_n:rebel_assassin_filler01'
    UNION ALL SELECT 9908, 'no_trade', '1'
    UNION ALL SELECT 9909, 'volume', '1'
    UNION ALL SELECT 9909, 'original_name', '@item_n:rebel_assassin_filler02'
    UNION ALL SELECT 9909, 'no_trade', '1'
    UNION ALL SELECT 9910, 'volume', '1'
    UNION ALL SELECT 9910, 'original_name', '@item_n:imperial_rescue_intel'
    UNION ALL SELECT 9910, 'no_trade', '1'
    UNION ALL SELECT 9911, 'volume', '1'
    UNION ALL SELECT 9911, 'original_name', '@item_n:imperial_rescue_filler01'
    UNION ALL SELECT 9911, 'no_trade', '1'
    UNION ALL SELECT 9912, 'volume', '1'
    UNION ALL SELECT 9912, 'original_name', '@item_n:imperial_rescue_filler02'
    UNION ALL SELECT 9912, 'no_trade', '1'
    UNION ALL SELECT 9913, 'volume', '1'
    UNION ALL SELECT 9913, 'original_name', '@item_n:imperial_destroy_intel'
    UNION ALL SELECT 9913, 'no_trade', '1'
    UNION ALL SELECT 9914, 'volume', '1'
    UNION ALL SELECT 9914, 'original_name', '@item_n:imperial_destroy_filler01'
    UNION ALL SELECT 9914, 'no_trade', '1'
    UNION ALL SELECT 9915, 'volume', '1'
    UNION ALL SELECT 9915, 'original_name', '@item_n:imperial_destroy_filler02'
    UNION ALL SELECT 9915, 'no_trade', '1'
    UNION ALL SELECT 9916, 'volume', '1'
    UNION ALL SELECT 9916, 'original_name', '@item_n:imperial_assassin_intel'
    UNION ALL SELECT 9916, 'no_trade', '1'
    UNION ALL SELECT 9917, 'volume', '1'
    UNION ALL SELECT 9917, 'original_name', '@item_n:imperial_assassin_filler01'
    UNION ALL SELECT 9917, 'no_trade', '1'
    UNION ALL SELECT 9918, 'volume', '1'
    UNION ALL SELECT 9918, 'original_name', '@item_n:imperial_assassin_filler02'
    UNION ALL SELECT 9918, 'no_trade', '1'
    UNION ALL SELECT 9919, 'volume', '1'
    UNION ALL SELECT 9919, 'original_name', '@item_n:neutral_rescue_intel'
    UNION ALL SELECT 9919, 'no_trade', '1'
    UNION ALL SELECT 9920, 'volume', '1'
    UNION ALL SELECT 9920, 'original_name', '@item_n:neutral_rescue_filler01'
    UNION ALL SELECT 9920, 'no_trade', '1'
    UNION ALL SELECT 9921, 'volume', '1'
    UNION ALL SELECT 9921, 'original_name', '@item_n:neutral_rescue_filler02'
    UNION ALL SELECT 9921, 'no_trade', '1'
    UNION ALL SELECT 9922, 'volume', '1'
    UNION ALL SELECT 9922, 'original_name', '@item_n:neutral_destroy_intel'
    UNION ALL SELECT 9922, 'no_trade', '1'
    UNION ALL SELECT 9923, 'volume', '1'
    UNION ALL SELECT 9923, 'original_name', '@item_n:neutral_destroy_filler01'
    UNION ALL SELECT 9923, 'no_trade', '1'
    UNION ALL SELECT 9924, 'volume', '1'
    UNION ALL SELECT 9924, 'original_name', '@item_n:neutral_destroy_filler02'
    UNION ALL SELECT 9924, 'no_trade', '1'
    UNION ALL SELECT 9925, 'volume', '1'
    UNION ALL SELECT 9925, 'original_name', '@item_n:neutral_assassin_intel'
    UNION ALL SELECT 9925, 'no_trade', '1'
    UNION ALL SELECT 9926, 'volume', '1'
    UNION ALL SELECT 9926, 'original_name', '@item_n:neutral_assassin_filler01'
    UNION ALL SELECT 9926, 'no_trade', '1'
    UNION ALL SELECT 9927, 'volume', '1'
    UNION ALL SELECT 9927, 'original_name', '@item_n:neutral_assassin_filler02'
    UNION ALL SELECT 9927, 'no_trade', '1'
    UNION ALL SELECT 9928, 'volume', '1'
    UNION ALL SELECT 9928, 'original_name', '@dungeon/space_dungeon:dungeon_ticket'
    UNION ALL SELECT 9928, 'no_trade', '1'
    UNION ALL SELECT 9929, 'volume', '1'
    UNION ALL SELECT 9929, 'original_name', '@item_n:corvette_bootdisk_4'
    UNION ALL SELECT 9929, 'no_trade', '1'
    UNION ALL SELECT 9930, 'volume', '1'
    UNION ALL SELECT 9930, 'original_name', '@obj_n:corvette_droid_maint_module'
    UNION ALL SELECT 9930, 'no_trade', '1'
    UNION ALL SELECT 9931, 'volume', '1'
    UNION ALL SELECT 9931, 'original_name', '@craft_item_ingredients_n:landspeeder_av21_schematic'
    UNION ALL SELECT 9931, 'skill_required', '@skl_n:crafting_artisan_master'
    UNION ALL SELECT 9931, 'counter_uses_remaining', '1'
  ) v INNER JOIN attributes a ON (a.name = v.name);

-- the speeder's power plant and its deed: each as one that is there
INSERT IGNORE INTO item_types (id, object_string, stf_name, stf_file, stf_detail_name, stf_detail_file, bazaar_category, equipSlots, equipRestrictions, complete, b_isSitable, container)
  SELECT 9932, 'object/tangible/component/vehicle/shared_veh_power_plant_av21.iff', 'power_plant_av21', 'craft_item_ingredients_n', 'power_plant_av21', 'craft_item_ingredients_d', t.bazaar_category, t.equipSlots, t.equipRestrictions, t.complete, t.b_isSitable, t.container FROM item_types t
   WHERE t.object_string = 'object/tangible/component/weapon/shared_corvette_rifle_barrel.iff' AND t.id < 9901 ORDER BY t.id LIMIT 1;
INSERT IGNORE INTO item_family_attribute_defaults (family_id, item_type_id, attribute_id, attribute_value, attribute_value_max, attribute_order, attribute_type)
  SELECT d.family_id, 9932, d.attribute_id, IF(a.name = 'original_name', '@craft_item_ingredients_n:power_plant_av21', d.attribute_value), d.attribute_value_max, d.attribute_order, d.attribute_type
    FROM item_family_attribute_defaults d INNER JOIN attributes a ON (a.id = d.attribute_id)
   WHERE d.item_type_id = (SELECT MIN(id) FROM item_types WHERE object_string = 'object/tangible/component/weapon/shared_corvette_rifle_barrel.iff');

INSERT IGNORE INTO item_types (id, object_string, stf_name, stf_file, stf_detail_name, stf_detail_file, bazaar_category, equipSlots, equipRestrictions, complete, b_isSitable, container)
  SELECT 9933, 'object/tangible/deed/vehicle_deed/shared_landspeeder_av21_deed.iff', 'landspeeder_av21', 'pet_deed', 'landspeeder_av21', 'pet_deed', t.bazaar_category, t.equipSlots, t.equipRestrictions, t.complete, t.b_isSitable, t.container FROM item_types t
   WHERE t.object_string = 'object/tangible/deed/vehicle_deed/shared_landspeeder_x34_deed.iff' AND t.id < 9901 ORDER BY t.id LIMIT 1;
INSERT IGNORE INTO item_family_attribute_defaults (family_id, item_type_id, attribute_id, attribute_value, attribute_value_max, attribute_order, attribute_type)
  SELECT d.family_id, 9933, d.attribute_id, IF(a.name = 'original_name', '@pet_deed:landspeeder_av21', d.attribute_value), d.attribute_value_max, d.attribute_order, d.attribute_type
    FROM item_family_attribute_defaults d INNER JOIN attributes a ON (a.id = d.attribute_id)
   WHERE d.item_type_id = (SELECT MIN(id) FROM item_types WHERE object_string = 'object/tangible/deed/vehicle_deed/shared_landspeeder_x34_deed.iff');

-- how the AV-21 is made: as the X-34, and the power plant that only the corvette has. Who has learned it can make one: reconstructed.
-- What is reckoned with it is the X-34's, under a number of its own: by that the zone knows a schematic
INSERT IGNORE INTO draft_weights (id, assembly_batch_id, experiment_batch_id, craft_batch_id)
  SELECT 1850, w.assembly_batch_id, w.experiment_batch_id, w.craft_batch_id FROM draft_schematics d INNER JOIN draft_weights w ON (w.id = d.weightsbatch_id)
   WHERE d.object_string = 'object/draft_schematic/vehicle/civilian/landspeeder_x34.iff';
INSERT IGNORE INTO draft_schematics (object_string, group_id, weightsbatch_id, complexity, datasize, done, experience, status, subCategory, craftEnabled)
  SELECT 'object/draft_schematic/vehicle/civilian/landspeeder_av21.iff', 275, 1850, d.complexity, d.datasize, d.done, 1890, d.status, d.subCategory, d.craftEnabled FROM draft_schematics d
   WHERE d.object_string = 'object/draft_schematic/vehicle/civilian/landspeeder_x34.iff';
INSERT IGNORE INTO schem_crc (crc, object_string, name) VALUES (2632559466, 'object/draft_schematic/vehicle/civilian/landspeeder_av21.iff', 'landspeeder_av21');
INSERT IGNORE INTO draft_schematic_item_link (schematic_id, item_family, item_type) VALUES (2632559466, 15, 9933);
INSERT IGNORE INTO draft_schematic_manufacture_defaults (schematic_id, attribute_id, attribute_value, attribute_order)
  SELECT 2632559466, m.attribute_id, IF(m.attribute_id = 20, '1890', m.attribute_value), m.attribute_order FROM draft_schematic_manufacture_defaults m
   WHERE m.schematic_id = 3178368929 AND NOT EXISTS (SELECT 1 FROM draft_schematic_manufacture_defaults h WHERE h.schematic_id = 2632559466 AND h.attribute_id = m.attribute_id);
INSERT IGNORE INTO draft_slots (id, component_file, component_name, resource_name, amount, optional, `type`) VALUES
  (30601, 'craft_item_ingredients_n', 'power_plant_av21', 'object/tangible/component/vehicle/shared_veh_power_plant_av21.iff', 1, 0, 5);
-- until now it had three slots that took nothing
DELETE s FROM draft_schematics_slots s INNER JOIN draft_slots d ON (d.id = s.draft_slot_id) WHERE s.schematic_id = 2632559466 AND d.resource_name IS NULL AND d.amount = 0;
INSERT INTO draft_schematics_slots (schematic_id, draft_slot_id)
  SELECT v.schematic, v.slot FROM (SELECT 2632559466 AS schematic, draft_slot_id AS slot FROM draft_schematics_slots WHERE schematic_id = 3178368929 UNION ALL SELECT 2632559466, 30601) v
   WHERE NOT EXISTS (SELECT 1 FROM draft_schematics_slots h WHERE h.schematic_id = v.schematic AND h.draft_slot_id = v.slot) ORDER BY v.slot;
INSERT IGNORE INTO learnable_schematics (schematic, skill_id, uses, factory, assembly_mod, experiment_mod)
  SELECT 2632559466, s.skill_id, 1, 0, 25, 26 FROM skills s WHERE s.skill_name = 'crafting_artisan_master';
INSERT IGNORE INTO schematic_items (item_type_id, schematic) VALUES (9931, 2632559466);

INSERT IGNORE INTO conversations (id, description) VALUES
  (2991, 'the Corvette: tallon'),
  (2992, 'the Corvette: crowley'),
  (2993, 'the Corvette: pashna'),
  (2994, 'the Corvette: sabol'),
  (2995, 'the Corvette: darkstone'),
  (2996, 'the Corvette: velso'),
  (2997, 'the Corvette: bronell'),
  (2998, 'the Corvette: mc brain'),
  (2999, 'the Corvette: yondalla'),
  (3000, 'the Corvette: rebel pilot'),
  (3001, 'the Corvette: imperial pilot'),
  (3002, 'the Corvette: neutral pilot'),
  (3003, 'the Corvette: ian'),
  (3004, 'the Corvette: bledsoe'),
  (3005, 'the Corvette: vledmo'),
  (3006, 'the Corvette: rebel prisoner'),
  (3007, 'the Corvette: rebel prisoner2'),
  (3008, 'the Corvette: imperial prisoner'),
  (3009, 'the Corvette: imperial prisoner2'),
  (3010, 'the Corvette: neutral prisoner'),
  (3011, 'the Corvette: neutral prisoner2');

INSERT IGNORE INTO conversation_options (id, customText, stf_file, stf_variable, event, pageLink) VALUES
  (312001, '', 'conversation/corvette_tallon_rebel1', 's_1944f1e6', 0, 2),
  (312002, '', 'conversation/corvette_tallon_rebel1', 's_d6695e83', 0, 3),
  (312003, '', 'conversation/corvette_tallon_rebel1', 's_a5591c27', 301, 4),
  (312004, '', 'conversation/corvette_tallon_rebel1', 's_4440ce87', 0, 5),
  (312005, '', 'conversation/corvette_tallon_rebel1', 's_4d865d46', 0, 21),
  (312006, '', 'conversation/corvette_tallon_rebel1', 's_3925fbc0', 0, 22),
  (312007, '', 'conversation/corvette_tallon_rebel1', 's_e70aed96', 302, 26),
  (312008, '', 'conversation/corvette_tallon_rebel1', 's_135bf1fb', 303, 35),
  (312009, '', 'conversation/corvette_tallon_rebel1', 's_9b6fd578', 304, 30),
  (312010, '', 'conversation/corvette_tallon_rebel1', 's_b0e6356e', 305, 30),
  (312011, '', 'conversation/corvette_tallon_rebel1', 's_a128e067', 0, 27),
  (312012, '', 'conversation/corvette_tallon_rebel1', 's_151358aa', 0, 23),
  (312013, '', 'conversation/corvette_tallon_rebel1', 's_3410977a', 0, 24),
  (312014, '', 'conversation/corvette_tallon_rebel1', 's_57214562', 0, 25),
  (312015, '', 'conversation/corvette_tallon_rebel1', 's_3410977a', 0, 24),
  (312016, '', 'conversation/corvette_tallon_rebel1', 's_57214562', 0, 25),
  (312017, '', 'conversation/corvette_tallon_rebel1', 's_a128e067', 0, 27),
  (312018, '', 'conversation/corvette_tallon_rebel1', 's_151358aa', 0, 23),
  (312019, '', 'conversation/corvette_tallon_rebel1', 's_57214562', 0, 25),
  (312020, '', 'conversation/corvette_tallon_rebel1', 's_a128e067', 0, 27),
  (312021, '', 'conversation/corvette_tallon_rebel1', 's_151358aa', 0, 23),
  (312022, '', 'conversation/corvette_tallon_rebel1', 's_3410977a', 0, 24),
  (312023, '', 'conversation/corvette_tallon_rebel1', 's_a128e067', 0, 27),
  (312024, '', 'conversation/corvette_tallon_rebel1', 's_135bf1fb', 303, 35),
  (312025, '', 'conversation/corvette_tallon_rebel1', 's_9b6fd578', 304, 30),
  (312026, '', 'conversation/corvette_tallon_rebel1', 's_b0e6356e', 305, 30),
  (312027, '', 'conversation/corvette_tallon_rebel1', 's_a128e067', 0, 27),
  (312028, '', 'conversation/corvette_tallon_rebel1', 's_60c4f974', 0, 41),
  (312029, '', 'conversation/corvette_tallon_rebel1', 's_2f26b4c4', 0, 44),
  (312030, '', 'conversation/corvette_tallon_rebel1', 's_67499366', 0, 42),
  (312031, '', 'conversation/corvette_tallon_rebel1', 's_60c4f974', 0, 41),
  (312032, '', 'conversation/corvette_tallon_rebel1', 's_2f26b4c4', 0, 44),
  (312033, '', 'conversation/corvette_tallon_rebel1', 's_e70aed96', 0, 50),
  (312034, '', 'conversation/corvette_tallon_rebel1', 's_9b6fd578', 304, 45),
  (312035, '', 'conversation/corvette_tallon_rebel1', 's_b0e6356e', 305, 45),
  (312036, '', 'conversation/corvette_tallon_rebel1', 's_9b6fd578', 304, 45),
  (312037, '', 'conversation/corvette_tallon_rebel1', 's_b0e6356e', 305, 45),
  (312038, '', 'conversation/corvette_tallon_rebel1', 's_67499366', 0, 42),
  (312039, '', 'conversation/corvette_tallon_rebel1', 's_b0da26cf', 302, 51),
  (312040, '', 'conversation/corvette_tallon_rebel1', 's_4440ce87', 0, 52),
  (312041, '', 'conversation/corvette_tallon_rebel1', 's_d938179c', 306, 61),
  (312042, '', 'conversation/corvette_tallon_rebel1', 's_60bce77f', 0, 62),
  (312043, '', 'conversation/corvette_crowley_rebel1', 's_59f5cee6', 0, 2),
  (312044, '', 'conversation/corvette_crowley_rebel1', 's_df8ea53', 0, 3),
  (312045, '', 'conversation/corvette_crowley_rebel1', 's_a5591c27', 301, 4),
  (312046, '', 'conversation/corvette_crowley_rebel1', 's_b6a784f4', 0, 5),
  (312047, '', 'conversation/corvette_crowley_rebel1', 's_74a0348d', 0, 3),
  (312048, '', 'conversation/corvette_crowley_rebel1', 's_b30bd73c', 0, 21),
  (312049, '', 'conversation/corvette_crowley_rebel1', 's_4fa93758', 0, 22),
  (312050, '', 'conversation/corvette_crowley_rebel1', 's_d5084988', 302, 26),
  (312051, '', 'conversation/corvette_crowley_rebel1', 's_7cfd3686', 303, 35),
  (312052, '', 'conversation/corvette_crowley_rebel1', 's_710a8214', 304, 30),
  (312053, '', 'conversation/corvette_crowley_rebel1', 's_d4a6b26', 305, 30),
  (312054, '', 'conversation/corvette_crowley_rebel1', 's_a128e067', 0, 27),
  (312055, '', 'conversation/corvette_crowley_rebel1', 's_c6392194', 0, 23),
  (312056, '', 'conversation/corvette_crowley_rebel1', 's_aec5e53e', 0, 24),
  (312057, '', 'conversation/corvette_crowley_rebel1', 's_eb5ae08', 0, 25),
  (312058, '', 'conversation/corvette_crowley_rebel1', 's_aec5e53e', 0, 24),
  (312059, '', 'conversation/corvette_crowley_rebel1', 's_eb5ae08', 0, 25),
  (312060, '', 'conversation/corvette_crowley_rebel1', 's_a128e067', 0, 27),
  (312061, '', 'conversation/corvette_crowley_rebel1', 's_c6392194', 0, 23),
  (312062, '', 'conversation/corvette_crowley_rebel1', 's_eb5ae08', 0, 25),
  (312063, '', 'conversation/corvette_crowley_rebel1', 's_a128e067', 0, 27),
  (312064, '', 'conversation/corvette_crowley_rebel1', 's_c6392194', 0, 23),
  (312065, '', 'conversation/corvette_crowley_rebel1', 's_aec5e53e', 0, 24),
  (312066, '', 'conversation/corvette_crowley_rebel1', 's_a128e067', 0, 27),
  (312067, '', 'conversation/corvette_crowley_rebel1', 's_7cfd3686', 303, 35),
  (312068, '', 'conversation/corvette_crowley_rebel1', 's_710a8214', 304, 30),
  (312069, '', 'conversation/corvette_crowley_rebel1', 's_d4a6b26', 305, 30),
  (312070, '', 'conversation/corvette_crowley_rebel1', 's_a128e067', 0, 27),
  (312071, '', 'conversation/corvette_crowley_rebel1', 's_298e244f', 0, 41),
  (312072, '', 'conversation/corvette_crowley_rebel1', 's_2f26b4c4', 0, 44),
  (312073, '', 'conversation/corvette_crowley_rebel1', 's_b0bbc0c3', 0, 42),
  (312074, '', 'conversation/corvette_crowley_rebel1', 's_298e244f', 0, 41),
  (312075, '', 'conversation/corvette_crowley_rebel1', 's_2f26b4c4', 0, 44),
  (312076, '', 'conversation/corvette_crowley_rebel1', 's_d5084988', 0, 50),
  (312077, '', 'conversation/corvette_crowley_rebel1', 's_710a8214', 304, 45),
  (312078, '', 'conversation/corvette_crowley_rebel1', 's_d4a6b26', 305, 45),
  (312079, '', 'conversation/corvette_crowley_rebel1', 's_710a8214', 304, 45),
  (312080, '', 'conversation/corvette_crowley_rebel1', 's_d4a6b26', 305, 45),
  (312081, '', 'conversation/corvette_crowley_rebel1', 's_b0bbc0c3', 0, 42),
  (312082, '', 'conversation/corvette_crowley_rebel1', 's_b4b735ef', 302, 51),
  (312083, '', 'conversation/corvette_crowley_rebel1', 's_b0bbc0c3', 0, 52),
  (312084, '', 'conversation/corvette_crowley_rebel1', 's_36e1dfe9', 306, 61),
  (312085, '', 'conversation/corvette_crowley_rebel1', 's_823e1fa', 0, 62),
  (312086, '', 'conversation/corvette_pashna_rebel1', 's_d3412303', 0, 2),
  (312087, '', 'conversation/corvette_pashna_rebel1', 's_e10e18f5', 0, 2),
  (312088, '', 'conversation/corvette_pashna_rebel1', 's_36cb0506', 0, 3),
  (312089, '', 'conversation/corvette_pashna_rebel1', 's_ba7150b1', 0, 4),
  (312090, '', 'conversation/corvette_pashna_rebel1', 's_436d636d', 0, 5),
  (312091, '', 'conversation/corvette_pashna_rebel1', 's_a5591c27', 301, 6),
  (312092, '', 'conversation/corvette_pashna_rebel1', 's_f7e9bbb3', 0, 7),
  (312093, '', 'conversation/corvette_pashna_rebel1', 's_b89af325', 0, 8),
  (312094, '', 'conversation/corvette_pashna_rebel1', 's_aa504b9e', 0, 21),
  (312095, '', 'conversation/corvette_pashna_rebel1', 's_278c1c25', 0, 22),
  (312096, '', 'conversation/corvette_pashna_rebel1', 's_1729866a', 302, 26),
  (312097, '', 'conversation/corvette_pashna_rebel1', 's_bb2081d2', 303, 35),
  (312098, '', 'conversation/corvette_pashna_rebel1', 's_8b325a7c', 304, 30),
  (312099, '', 'conversation/corvette_pashna_rebel1', 's_f62f461c', 305, 30),
  (312100, '', 'conversation/corvette_pashna_rebel1', 's_a128e067', 0, 27),
  (312101, '', 'conversation/corvette_pashna_rebel1', 's_26d40ca6', 0, 23),
  (312102, '', 'conversation/corvette_pashna_rebel1', 's_2534c3e3', 0, 24),
  (312103, '', 'conversation/corvette_pashna_rebel1', 's_98df29e5', 0, 25),
  (312104, '', 'conversation/corvette_pashna_rebel1', 's_2534c3e3', 0, 24),
  (312105, '', 'conversation/corvette_pashna_rebel1', 's_98df29e5', 0, 25),
  (312106, '', 'conversation/corvette_pashna_rebel1', 's_a128e067', 0, 27),
  (312107, '', 'conversation/corvette_pashna_rebel1', 's_26d40ca6', 0, 23),
  (312108, '', 'conversation/corvette_pashna_rebel1', 's_98df29e5', 0, 25),
  (312109, '', 'conversation/corvette_pashna_rebel1', 's_a128e067', 0, 27),
  (312110, '', 'conversation/corvette_pashna_rebel1', 's_26d40ca6', 0, 23),
  (312111, '', 'conversation/corvette_pashna_rebel1', 's_2534c3e3', 0, 24),
  (312112, '', 'conversation/corvette_pashna_rebel1', 's_a128e067', 0, 27),
  (312113, '', 'conversation/corvette_pashna_rebel1', 's_bb2081d2', 303, 35),
  (312114, '', 'conversation/corvette_pashna_rebel1', 's_8b325a7c', 304, 30),
  (312115, '', 'conversation/corvette_pashna_rebel1', 's_f62f461c', 305, 30),
  (312116, '', 'conversation/corvette_pashna_rebel1', 's_a128e067', 0, 27),
  (312117, '', 'conversation/corvette_pashna_rebel1', 's_60c4f974', 0, 41),
  (312118, '', 'conversation/corvette_pashna_rebel1', 's_2f26b4c4', 0, 44),
  (312119, '', 'conversation/corvette_pashna_rebel1', 's_6992624d', 0, 43),
  (312120, '', 'conversation/corvette_pashna_rebel1', 's_60c4f974', 0, 41),
  (312121, '', 'conversation/corvette_pashna_rebel1', 's_2f26b4c4', 0, 44),
  (312122, '', 'conversation/corvette_pashna_rebel1', 's_32abdf15', 0, 50),
  (312123, '', 'conversation/corvette_pashna_rebel1', 's_8b325a7c', 304, 45),
  (312124, '', 'conversation/corvette_pashna_rebel1', 's_f62f461c', 305, 45),
  (312125, '', 'conversation/corvette_pashna_rebel1', 's_8b325a7c', 304, 45),
  (312126, '', 'conversation/corvette_pashna_rebel1', 's_f62f461c', 305, 45),
  (312127, '', 'conversation/corvette_pashna_rebel1', 's_6992624d', 0, 42),
  (312128, '', 'conversation/corvette_pashna_rebel1', 's_ffef947e', 302, 51),
  (312129, '', 'conversation/corvette_pashna_rebel1', 's_7cd62c6d', 0, 52),
  (312130, '', 'conversation/corvette_pashna_rebel1', 's_cb13589', 306, 61),
  (312131, '', 'conversation/corvette_pashna_rebel1', 's_615637f6', 0, 62),
  (312132, '', 'conversation/corvette_sabol_imperial1', 's_3098b584', 0, 2),
  (312133, '', 'conversation/corvette_sabol_imperial1', 's_4c16d4f', 0, 3),
  (312134, '', 'conversation/corvette_sabol_imperial1', 's_683de974', 0, 4),
  (312135, '', 'conversation/corvette_sabol_imperial1', 's_d143f357', 0, 5),
  (312136, '', 'conversation/corvette_sabol_imperial1', 's_1f9dab05', 0, 6),
  (312137, '', 'conversation/corvette_sabol_imperial1', 's_a11b6dbf', 0, 7),
  (312138, '', 'conversation/corvette_sabol_imperial1', 's_b9bb7669', 0, 8),
  (312139, '', 'conversation/corvette_sabol_imperial1', 's_edb0a2f5', 0, 7),
  (312140, '', 'conversation/corvette_sabol_imperial1', 's_a5591c27', 301, 9),
  (312141, '', 'conversation/corvette_sabol_imperial1', 's_df8ea53', 0, 10),
  (312142, '', 'conversation/corvette_sabol_imperial1', 's_3955e427', 0, 21),
  (312143, '', 'conversation/corvette_sabol_imperial1', 's_3882c2ff', 0, 23),
  (312144, '', 'conversation/corvette_sabol_imperial1', 's_930c6037', 0, 24),
  (312145, '', 'conversation/corvette_sabol_imperial1', 's_62aa89fb', 0, 25),
  (312146, '', 'conversation/corvette_sabol_imperial1', 's_5fd624ee', 302, 26),
  (312147, '', 'conversation/corvette_sabol_imperial1', 's_a0cc7541', 303, 35),
  (312148, '', 'conversation/corvette_sabol_imperial1', 's_3565de4e', 304, 30),
  (312149, '', 'conversation/corvette_sabol_imperial1', 's_56ede5d3', 305, 30),
  (312150, '', 'conversation/corvette_sabol_imperial1', 's_a128e067', 0, 27),
  (312151, '', 'conversation/corvette_sabol_imperial1', 's_3882c2ff', 0, 23),
  (312152, '', 'conversation/corvette_sabol_imperial1', 's_930c6037', 0, 24),
  (312153, '', 'conversation/corvette_sabol_imperial1', 's_62aa89fb', 0, 25),
  (312154, '', 'conversation/corvette_sabol_imperial1', 's_930c6037', 0, 24),
  (312155, '', 'conversation/corvette_sabol_imperial1', 's_62aa89fb', 0, 25),
  (312156, '', 'conversation/corvette_sabol_imperial1', 's_a128e067', 0, 27),
  (312157, '', 'conversation/corvette_sabol_imperial1', 's_3882c2ff', 0, 23),
  (312158, '', 'conversation/corvette_sabol_imperial1', 's_62aa89fb', 0, 25),
  (312159, '', 'conversation/corvette_sabol_imperial1', 's_a128e067', 0, 27),
  (312160, '', 'conversation/corvette_sabol_imperial1', 's_3882c2ff', 0, 23),
  (312161, '', 'conversation/corvette_sabol_imperial1', 's_930c6037', 0, 24),
  (312162, '', 'conversation/corvette_sabol_imperial1', 's_a128e067', 0, 27),
  (312163, '', 'conversation/corvette_sabol_imperial1', 's_a0cc7541', 303, 35),
  (312164, '', 'conversation/corvette_sabol_imperial1', 's_3565de4e', 304, 30),
  (312165, '', 'conversation/corvette_sabol_imperial1', 's_56ede5d3', 305, 30),
  (312166, '', 'conversation/corvette_sabol_imperial1', 's_a128e067', 0, 22),
  (312167, '', 'conversation/corvette_sabol_imperial1', 's_60c4f974', 0, 41),
  (312168, '', 'conversation/corvette_sabol_imperial1', 's_2f26b4c4', 0, 44),
  (312169, '', 'conversation/corvette_sabol_imperial1', 's_d112b46e', 0, 42),
  (312170, '', 'conversation/corvette_sabol_imperial1', 's_60c4f974', 0, 41),
  (312171, '', 'conversation/corvette_sabol_imperial1', 's_2f26b4c4', 0, 44),
  (312172, '', 'conversation/corvette_sabol_imperial1', 's_5fd624ee', 0, 50),
  (312173, '', 'conversation/corvette_sabol_imperial1', 's_3565de4e', 304, 45),
  (312174, '', 'conversation/corvette_sabol_imperial1', 's_56ede5d3', 305, 45),
  (312175, '', 'conversation/corvette_sabol_imperial1', 's_3565de4e', 304, 45),
  (312176, '', 'conversation/corvette_sabol_imperial1', 's_56ede5d3', 305, 45),
  (312177, '', 'conversation/corvette_sabol_imperial1', 's_d112b46e', 0, 42),
  (312178, '', 'conversation/corvette_sabol_imperial1', 's_c8e527a1', 302, 51),
  (312179, '', 'conversation/corvette_sabol_imperial1', 's_c36f888', 0, 52),
  (312180, '', 'conversation/corvette_sabol_imperial1', 's_6f43c8f7', 306, 61),
  (312181, '', 'conversation/corvette_sabol_imperial1', 's_be293abc', 0, 62),
  (312182, '', 'conversation/corvette_colonel_imperial1', 's_df607c49', 0, 2),
  (312183, '', 'conversation/corvette_colonel_imperial1', 's_5200ce80', 0, 3),
  (312184, '', 'conversation/corvette_colonel_imperial1', 's_1944f1e6', 0, 4),
  (312185, '', 'conversation/corvette_colonel_imperial1', 's_4fd6735c', 0, 5),
  (312186, '', 'conversation/corvette_colonel_imperial1', 's_157ef5eb', 0, 3),
  (312187, '', 'conversation/corvette_colonel_imperial1', 's_a5591c27', 301, 6),
  (312188, '', 'conversation/corvette_colonel_imperial1', 's_2a8874c3', 0, 3),
  (312189, '', 'conversation/corvette_colonel_imperial1', 's_a38773c1', 0, 7),
  (312190, '', 'conversation/corvette_colonel_imperial1', 's_a5591c27', 301, 6),
  (312191, '', 'conversation/corvette_colonel_imperial1', 's_2a8874c3', 0, 3),
  (312192, '', 'conversation/corvette_colonel_imperial1', 's_a38773c1', 0, 7),
  (312193, '', 'conversation/corvette_colonel_imperial1', 's_1b0601e4', 0, 21),
  (312194, '', 'conversation/corvette_colonel_imperial1', 's_458f152b', 0, 23),
  (312195, '', 'conversation/corvette_colonel_imperial1', 's_41506e32', 0, 24),
  (312196, '', 'conversation/corvette_colonel_imperial1', 's_f2177029', 0, 25),
  (312197, '', 'conversation/corvette_colonel_imperial1', 's_5dad02b', 302, 26),
  (312198, '', 'conversation/corvette_colonel_imperial1', 's_5bc1d51e', 303, 35),
  (312199, '', 'conversation/corvette_colonel_imperial1', 's_c2f40cdd', 304, 30),
  (312200, '', 'conversation/corvette_colonel_imperial1', 's_e6ef1e0c', 305, 30),
  (312201, '', 'conversation/corvette_colonel_imperial1', 's_a128e067', 0, 27),
  (312202, '', 'conversation/corvette_colonel_imperial1', 's_41506e32', 0, 24),
  (312203, '', 'conversation/corvette_colonel_imperial1', 's_f2177029', 0, 25),
  (312204, '', 'conversation/corvette_colonel_imperial1', 's_a128e067', 0, 27),
  (312205, '', 'conversation/corvette_colonel_imperial1', 's_458f152b', 0, 23),
  (312206, '', 'conversation/corvette_colonel_imperial1', 's_f2177029', 0, 25),
  (312207, '', 'conversation/corvette_colonel_imperial1', 's_a128e067', 0, 27),
  (312208, '', 'conversation/corvette_colonel_imperial1', 's_458f152b', 0, 23),
  (312209, '', 'conversation/corvette_colonel_imperial1', 's_41506e32', 0, 24),
  (312210, '', 'conversation/corvette_colonel_imperial1', 's_a128e067', 0, 27),
  (312211, '', 'conversation/corvette_colonel_imperial1', 's_5bc1d51e', 303, 35),
  (312212, '', 'conversation/corvette_colonel_imperial1', 's_c2f40cdd', 304, 30),
  (312213, '', 'conversation/corvette_colonel_imperial1', 's_e6ef1e0c', 305, 30),
  (312214, '', 'conversation/corvette_colonel_imperial1', 's_a128e067', 0, 27),
  (312215, '', 'conversation/corvette_colonel_imperial1', 's_60c4f974', 0, 41),
  (312216, '', 'conversation/corvette_colonel_imperial1', 's_2f26b4c4', 0, 44),
  (312217, '', 'conversation/corvette_colonel_imperial1', 's_61a71fef', 0, 42),
  (312218, '', 'conversation/corvette_colonel_imperial1', 's_60c4f974', 0, 41),
  (312219, '', 'conversation/corvette_colonel_imperial1', 's_2f26b4c4', 0, 44),
  (312220, '', 'conversation/corvette_colonel_imperial1', 's_d5ab67dd', 0, 50),
  (312221, '', 'conversation/corvette_colonel_imperial1', 's_c2f40cdd', 304, 45),
  (312222, '', 'conversation/corvette_colonel_imperial1', 's_e6ef1e0c', 305, 45),
  (312223, '', 'conversation/corvette_colonel_imperial1', 's_c2f40cdd', 304, 45),
  (312224, '', 'conversation/corvette_colonel_imperial1', 's_e6ef1e0c', 305, 45),
  (312225, '', 'conversation/corvette_colonel_imperial1', 's_61a71fef', 0, 42),
  (312226, '', 'conversation/corvette_colonel_imperial1', 's_dd109d64', 302, 51),
  (312227, '', 'conversation/corvette_colonel_imperial1', 's_7a2a05c4', 0, 52),
  (312228, '', 'conversation/corvette_colonel_imperial1', 's_21550a19', 306, 61),
  (312229, '', 'conversation/corvette_colonel_imperial1', 's_a38773c1', 0, 62),
  (312230, '', 'conversation/corvette_velso_imperial_destroy', 's_757e4a85', 0, 2),
  (312231, '', 'conversation/corvette_velso_imperial_destroy', 's_823dca3f', 0, 3),
  (312232, '', 'conversation/corvette_velso_imperial_destroy', 's_1be45010', 0, 4),
  (312233, '', 'conversation/corvette_velso_imperial_destroy', 's_31c5707e', 0, 8),
  (312234, '', 'conversation/corvette_velso_imperial_destroy', 's_d5fd52c1', 0, 9),
  (312235, '', 'conversation/corvette_velso_imperial_destroy', 's_ed8d835e', 0, 5),
  (312236, '', 'conversation/corvette_velso_imperial_destroy', 's_31c5707e', 0, 8),
  (312237, '', 'conversation/corvette_velso_imperial_destroy', 's_b1606a2a', 0, 6),
  (312238, '', 'conversation/corvette_velso_imperial_destroy', 's_31c5707e', 0, 8),
  (312239, '', 'conversation/corvette_velso_imperial_destroy', 's_8b2cc767', 301, 7),
  (312240, '', 'conversation/corvette_velso_imperial_destroy', 's_31c5707e', 0, 8),
  (312241, '', 'conversation/corvette_velso_imperial_destroy', 's_6e1e63ff', 0, 21),
  (312242, '', 'conversation/corvette_velso_imperial_destroy', 's_9495da35', 0, 22),
  (312243, '', 'conversation/corvette_velso_imperial_destroy', 's_547609c8', 302, 26),
  (312244, '', 'conversation/corvette_velso_imperial_destroy', 's_5dc3f73a', 303, 35),
  (312245, '', 'conversation/corvette_velso_imperial_destroy', 's_5b38e8f5', 304, 30),
  (312246, '', 'conversation/corvette_velso_imperial_destroy', 's_88da44a4', 305, 30),
  (312247, '', 'conversation/corvette_velso_imperial_destroy', 's_e60ca0aa', 0, 27),
  (312248, '', 'conversation/corvette_velso_imperial_destroy', 's_1be45010', 0, 23),
  (312249, '', 'conversation/corvette_velso_imperial_destroy', 's_ed8d835e', 0, 24),
  (312250, '', 'conversation/corvette_velso_imperial_destroy', 's_b1606a2a', 0, 25),
  (312251, '', 'conversation/corvette_velso_imperial_destroy', 's_e60ca0aa', 0, 27),
  (312252, '', 'conversation/corvette_velso_imperial_destroy', 's_ed8d835e', 0, 24),
  (312253, '', 'conversation/corvette_velso_imperial_destroy', 's_b1606a2a', 0, 25),
  (312254, '', 'conversation/corvette_velso_imperial_destroy', 's_e60ca0aa', 0, 27),
  (312255, '', 'conversation/corvette_velso_imperial_destroy', 's_b1606a2a', 0, 25),
  (312256, '', 'conversation/corvette_velso_imperial_destroy', 's_e60ca0aa', 0, 27),
  (312257, '', 'conversation/corvette_velso_imperial_destroy', 's_ed8d835e', 0, 24),
  (312258, '', 'conversation/corvette_velso_imperial_destroy', 's_e60ca0aa', 0, 27),
  (312259, '', 'conversation/corvette_velso_imperial_destroy', 's_5dc3f73a', 303, 35),
  (312260, '', 'conversation/corvette_velso_imperial_destroy', 's_5b38e8f5', 304, 30),
  (312261, '', 'conversation/corvette_velso_imperial_destroy', 's_88da44a4', 305, 30),
  (312262, '', 'conversation/corvette_velso_imperial_destroy', 's_e60ca0aa', 0, 27),
  (312263, '', 'conversation/corvette_velso_imperial_destroy', 's_566ff600', 0, 43),
  (312264, '', 'conversation/corvette_velso_imperial_destroy', 's_af39813', 0, 41),
  (312265, '', 'conversation/corvette_velso_imperial_destroy', 's_cd8ede71', 0, 44),
  (312266, '', 'conversation/corvette_velso_imperial_destroy', 's_8b2cc767', 0, 42),
  (312267, '', 'conversation/corvette_velso_imperial_destroy', 's_af39813', 0, 41),
  (312268, '', 'conversation/corvette_velso_imperial_destroy', 's_cd8ede71', 0, 44),
  (312269, '', 'conversation/corvette_velso_imperial_destroy', 's_a1e2f8b6', 0, 50),
  (312270, '', 'conversation/corvette_velso_imperial_destroy', 's_5b38e8f5', 304, 45),
  (312271, '', 'conversation/corvette_velso_imperial_destroy', 's_88da44a4', 305, 45),
  (312272, '', 'conversation/corvette_velso_imperial_destroy', 's_5b38e8f5', 304, 45),
  (312273, '', 'conversation/corvette_velso_imperial_destroy', 's_88da44a4', 305, 45),
  (312274, '', 'conversation/corvette_velso_imperial_destroy', 's_8b2cc767', 0, 42),
  (312275, '', 'conversation/corvette_velso_imperial_destroy', 's_a4929123', 302, 51),
  (312276, '', 'conversation/corvette_velso_imperial_destroy', 's_b99cf73b', 0, 52),
  (312277, '', 'conversation/corvette_velso_imperial_destroy', 's_b384a269', 306, 61),
  (312278, '', 'conversation/corvette_velso_imperial_destroy', 's_5aca4872', 0, 62),
  (312279, '', 'conversation/corvette_bronell_neutral_assassin', 's_d62f7d90', 0, 2),
  (312280, '', 'conversation/corvette_bronell_neutral_assassin', 's_bd40a944', 0, 3),
  (312281, '', 'conversation/corvette_bronell_neutral_assassin', 's_24dbc07d', 0, 4),
  (312282, '', 'conversation/corvette_bronell_neutral_assassin', 's_85bcb083', 0, 5),
  (312283, '', 'conversation/corvette_bronell_neutral_assassin', 's_eece1fb8', 0, 6),
  (312284, '', 'conversation/corvette_bronell_neutral_assassin', 's_85bcb083', 0, 5),
  (312285, '', 'conversation/corvette_bronell_neutral_assassin', 's_76e2b2f6', 301, 11),
  (312286, '', 'conversation/corvette_bronell_neutral_assassin', 's_9b8c1f57', 0, 7),
  (312287, '', 'conversation/corvette_bronell_neutral_assassin', 's_12eb211c', 0, 5),
  (312288, '', 'conversation/corvette_bronell_neutral_assassin', 's_94bc6e8f', 0, 8),
  (312289, '', 'conversation/corvette_bronell_neutral_assassin', 's_2ad476a3', 0, 9),
  (312290, '', 'conversation/corvette_bronell_neutral_assassin', 's_ba696f5d', 0, 10),
  (312291, '', 'conversation/corvette_bronell_neutral_assassin', 's_76e2b2f6', 301, 11),
  (312292, '', 'conversation/corvette_bronell_neutral_assassin', 's_2ad476a3', 0, 9),
  (312293, '', 'conversation/corvette_bronell_neutral_assassin', 's_ba696f5d', 0, 10),
  (312294, '', 'conversation/corvette_bronell_neutral_assassin', 's_76e2b2f6', 301, 11),
  (312295, '', 'conversation/corvette_bronell_neutral_assassin', 's_94bc6e8f', 0, 8),
  (312296, '', 'conversation/corvette_bronell_neutral_assassin', 's_ba696f5d', 0, 10),
  (312297, '', 'conversation/corvette_bronell_neutral_assassin', 's_76e2b2f6', 301, 11),
  (312298, '', 'conversation/corvette_bronell_neutral_assassin', 's_94bc6e8f', 0, 8),
  (312299, '', 'conversation/corvette_bronell_neutral_assassin', 's_2ad476a3', 0, 9),
  (312300, '', 'conversation/corvette_bronell_neutral_assassin', 's_76e2b2f6', 301, 11),
  (312301, '', 'conversation/corvette_bronell_neutral_assassin', 's_f5dcf8ec', 0, 21),
  (312302, '', 'conversation/corvette_bronell_neutral_assassin', 's_9b8c1f57', 0, 22),
  (312303, '', 'conversation/corvette_bronell_neutral_assassin', 's_c5ae9239', 0, 27),
  (312304, '', 'conversation/corvette_bronell_neutral_assassin', 's_79855d10', 302, 26),
  (312305, '', 'conversation/corvette_bronell_neutral_assassin', 's_465d7ab2', 303, 35),
  (312306, '', 'conversation/corvette_bronell_neutral_assassin', 's_3f04cefb', 304, 30),
  (312307, '', 'conversation/corvette_bronell_neutral_assassin', 's_fecfb00f', 305, 30),
  (312308, '', 'conversation/corvette_bronell_neutral_assassin', 's_c5ae9239', 0, 27),
  (312309, '', 'conversation/corvette_bronell_neutral_assassin', 's_94bc6e8f', 0, 23),
  (312310, '', 'conversation/corvette_bronell_neutral_assassin', 's_2ad476a3', 0, 24),
  (312311, '', 'conversation/corvette_bronell_neutral_assassin', 's_ba696f5d', 0, 25),
  (312312, '', 'conversation/corvette_bronell_neutral_assassin', 's_c5ae9239', 0, 27),
  (312313, '', 'conversation/corvette_bronell_neutral_assassin', 's_2ad476a3', 0, 24),
  (312314, '', 'conversation/corvette_bronell_neutral_assassin', 's_ba696f5d', 0, 25),
  (312315, '', 'conversation/corvette_bronell_neutral_assassin', 's_c5ae9239', 0, 27),
  (312316, '', 'conversation/corvette_bronell_neutral_assassin', 's_94bc6e8f', 0, 23),
  (312317, '', 'conversation/corvette_bronell_neutral_assassin', 's_ba696f5d', 0, 25),
  (312318, '', 'conversation/corvette_bronell_neutral_assassin', 's_c5ae9239', 0, 27),
  (312319, '', 'conversation/corvette_bronell_neutral_assassin', 's_94bc6e8f', 0, 23),
  (312320, '', 'conversation/corvette_bronell_neutral_assassin', 's_2ad476a3', 0, 24),
  (312321, '', 'conversation/corvette_bronell_neutral_assassin', 's_c5ae9239', 0, 27),
  (312322, '', 'conversation/corvette_bronell_neutral_assassin', 's_465d7ab2', 303, 35),
  (312323, '', 'conversation/corvette_bronell_neutral_assassin', 's_3f04cefb', 304, 30),
  (312324, '', 'conversation/corvette_bronell_neutral_assassin', 's_fecfb00f', 305, 30),
  (312325, '', 'conversation/corvette_bronell_neutral_assassin', 's_c5ae9239', 0, 27),
  (312326, '', 'conversation/corvette_bronell_neutral_assassin', 's_3c2e92a', 0, 41),
  (312327, '', 'conversation/corvette_bronell_neutral_assassin', 's_d27dcffe', 0, 44),
  (312328, '', 'conversation/corvette_bronell_neutral_assassin', 's_2972f7c', 0, 43),
  (312329, '', 'conversation/corvette_bronell_neutral_assassin', 's_d27dcffe', 0, 44),
  (312330, '', 'conversation/corvette_bronell_neutral_assassin', 's_4a365e4b', 0, 50),
  (312331, '', 'conversation/corvette_bronell_neutral_assassin', 's_3f04cefb', 304, 45),
  (312332, '', 'conversation/corvette_bronell_neutral_assassin', 's_fecfb00f', 305, 45),
  (312333, '', 'conversation/corvette_bronell_neutral_assassin', 's_3f04cefb', 304, 45),
  (312334, '', 'conversation/corvette_bronell_neutral_assassin', 's_fecfb00f', 305, 45),
  (312335, '', 'conversation/corvette_bronell_neutral_assassin', 's_2972f7c', 0, 43),
  (312336, '', 'conversation/corvette_bronell_neutral_assassin', 's_a4929123', 302, 51),
  (312337, '', 'conversation/corvette_bronell_neutral_assassin', 's_bdde1d3a', 0, 52),
  (312338, '', 'conversation/corvette_bronell_neutral_assassin', 's_b5022ce5', 306, 61),
  (312339, '', 'conversation/corvette_bronell_neutral_assassin', 's_ffc988c3', 0, 62),
  (312340, '', 'conversation/corvette_bruce_neutral_destroy', 's_574dc833', 0, 2),
  (312341, '', 'conversation/corvette_bruce_neutral_destroy', 's_b6988a9c', 0, 3),
  (312342, '', 'conversation/corvette_bruce_neutral_destroy', 's_9dae0fe3', 0, 4),
  (312343, '', 'conversation/corvette_bruce_neutral_destroy', 's_369d526d', 0, 3),
  (312344, '', 'conversation/corvette_bruce_neutral_destroy', 's_d6cf9803', 0, 5),
  (312345, '', 'conversation/corvette_bruce_neutral_destroy', 's_77455336', 0, 3),
  (312346, '', 'conversation/corvette_bruce_neutral_destroy', 's_47a242b', 0, 6),
  (312347, '', 'conversation/corvette_bruce_neutral_destroy', 's_77455336', 0, 3),
  (312348, '', 'conversation/corvette_bruce_neutral_destroy', 's_7f2cdc', 0, 7),
  (312349, '', 'conversation/corvette_bruce_neutral_destroy', 's_77455336', 0, 3),
  (312350, '', 'conversation/corvette_bruce_neutral_destroy', 's_65ecd99d', 301, 8),
  (312351, '', 'conversation/corvette_bruce_neutral_destroy', 's_77455336', 0, 3),
  (312352, '', 'conversation/corvette_bruce_neutral_destroy', 's_ca5faf1b', 0, 21),
  (312353, '', 'conversation/corvette_bruce_neutral_destroy', 's_8bd8c49d', 0, 22),
  (312354, '', 'conversation/corvette_bruce_neutral_destroy', 's_283ba480', 302, 26),
  (312355, '', 'conversation/corvette_bruce_neutral_destroy', 's_3e583623', 303, 35),
  (312356, '', 'conversation/corvette_bruce_neutral_destroy', 's_d3f9d91d', 304, 30),
  (312357, '', 'conversation/corvette_bruce_neutral_destroy', 's_90650308', 305, 30),
  (312358, '', 'conversation/corvette_bruce_neutral_destroy', 's_7e619810', 0, 27),
  (312359, '', 'conversation/corvette_bruce_neutral_destroy', 's_d6cf9803', 0, 23),
  (312360, '', 'conversation/corvette_bruce_neutral_destroy', 's_47a242b', 0, 24),
  (312361, '', 'conversation/corvette_bruce_neutral_destroy', 's_7f2cdc', 0, 25),
  (312362, '', 'conversation/corvette_bruce_neutral_destroy', 's_47a242b', 0, 24),
  (312363, '', 'conversation/corvette_bruce_neutral_destroy', 's_7f2cdc', 0, 25),
  (312364, '', 'conversation/corvette_bruce_neutral_destroy', 's_7e619810', 0, 27),
  (312365, '', 'conversation/corvette_bruce_neutral_destroy', 's_7f2cdc', 0, 25),
  (312366, '', 'conversation/corvette_bruce_neutral_destroy', 's_7e619810', 0, 27),
  (312367, '', 'conversation/corvette_bruce_neutral_destroy', 's_7e619810', 0, 27),
  (312368, '', 'conversation/corvette_bruce_neutral_destroy', 's_3e583623', 303, 35),
  (312369, '', 'conversation/corvette_bruce_neutral_destroy', 's_d3f9d91d', 304, 30),
  (312370, '', 'conversation/corvette_bruce_neutral_destroy', 's_90650308', 305, 30),
  (312371, '', 'conversation/corvette_bruce_neutral_destroy', 's_7e619810', 0, 27),
  (312372, '', 'conversation/corvette_bruce_neutral_destroy', 's_77928d48', 0, 42),
  (312373, '', 'conversation/corvette_bruce_neutral_destroy', 's_3bfca8b3', 0, 44),
  (312374, '', 'conversation/corvette_bruce_neutral_destroy', 's_77928d48', 0, 42),
  (312375, '', 'conversation/corvette_bruce_neutral_destroy', 's_2972f7c', 0, 41),
  (312376, '', 'conversation/corvette_bruce_neutral_destroy', 's_3bfca8b3', 0, 44),
  (312377, '', 'conversation/corvette_bruce_neutral_destroy', 's_dc1051b', 0, 50),
  (312378, '', 'conversation/corvette_bruce_neutral_destroy', 's_d3f9d91d', 304, 45),
  (312379, '', 'conversation/corvette_bruce_neutral_destroy', 's_90650308', 305, 45),
  (312380, '', 'conversation/corvette_bruce_neutral_destroy', 's_d3f9d91d', 304, 45),
  (312381, '', 'conversation/corvette_bruce_neutral_destroy', 's_90650308', 305, 45),
  (312382, '', 'conversation/corvette_bruce_neutral_destroy', 's_77928d48', 0, 42),
  (312383, '', 'conversation/corvette_bruce_neutral_destroy', 's_a4929123', 302, 51),
  (312384, '', 'conversation/corvette_bruce_neutral_destroy', 's_d036761d', 0, 52),
  (312385, '', 'conversation/corvette_bruce_neutral_destroy', 's_e61c9f7a', 306, 61),
  (312386, '', 'conversation/corvette_bruce_neutral_destroy', 's_a2329c74', 0, 62),
  (312387, '', 'conversation/corvette_yondalla_neutral_rescue', 's_dfb8d44e', 0, 2),
  (312388, '', 'conversation/corvette_yondalla_neutral_rescue', 's_259d132f', 0, 3),
  (312389, '', 'conversation/corvette_yondalla_neutral_rescue', 's_f9acd930', 0, 4),
  (312390, '', 'conversation/corvette_yondalla_neutral_rescue', 's_3dfd3c32', 0, 3),
  (312391, '', 'conversation/corvette_yondalla_neutral_rescue', 's_fa7b5bf6', 0, 5),
  (312392, '', 'conversation/corvette_yondalla_neutral_rescue', 's_998ee768', 0, 3),
  (312393, '', 'conversation/corvette_yondalla_neutral_rescue', 's_7837378f', 0, 6),
  (312394, '', 'conversation/corvette_yondalla_neutral_rescue', 's_998ee768', 0, 3),
  (312395, '', 'conversation/corvette_yondalla_neutral_rescue', 's_f7147ad', 301, 7),
  (312396, '', 'conversation/corvette_yondalla_neutral_rescue', 's_998ee768', 0, 3),
  (312397, '', 'conversation/corvette_yondalla_neutral_rescue', 's_aa693144', 0, 21),
  (312398, '', 'conversation/corvette_yondalla_neutral_rescue', 's_51573633', 0, 22),
  (312399, '', 'conversation/corvette_yondalla_neutral_rescue', 's_ec881702', 302, 26),
  (312400, '', 'conversation/corvette_yondalla_neutral_rescue', 's_a9be41f8', 303, 35),
  (312401, '', 'conversation/corvette_yondalla_neutral_rescue', 's_58879de3', 304, 30),
  (312402, '', 'conversation/corvette_yondalla_neutral_rescue', 's_2a00185a', 305, 30),
  (312403, '', 'conversation/corvette_yondalla_neutral_rescue', 's_6919fb6b', 0, 27),
  (312404, '', 'conversation/corvette_yondalla_neutral_rescue', 's_f9acd930', 0, 23),
  (312405, '', 'conversation/corvette_yondalla_neutral_rescue', 's_fa7b5bf6', 0, 24),
  (312406, '', 'conversation/corvette_yondalla_neutral_rescue', 's_7837378f', 0, 25),
  (312407, '', 'conversation/corvette_yondalla_neutral_rescue', 's_fa7b5bf6', 0, 24),
  (312408, '', 'conversation/corvette_yondalla_neutral_rescue', 's_7837378f', 0, 25),
  (312409, '', 'conversation/corvette_yondalla_neutral_rescue', 's_6919fb6b', 0, 27),
  (312410, '', 'conversation/corvette_yondalla_neutral_rescue', 's_7837378f', 0, 25),
  (312411, '', 'conversation/corvette_yondalla_neutral_rescue', 's_6919fb6b', 0, 27),
  (312412, '', 'conversation/corvette_yondalla_neutral_rescue', 's_6919fb6b', 0, 27),
  (312413, '', 'conversation/corvette_yondalla_neutral_rescue', 's_a9be41f8', 303, 35),
  (312414, '', 'conversation/corvette_yondalla_neutral_rescue', 's_58879de3', 304, 30),
  (312415, '', 'conversation/corvette_yondalla_neutral_rescue', 's_2a00185a', 305, 30),
  (312416, '', 'conversation/corvette_yondalla_neutral_rescue', 's_6919fb6b', 0, 27),
  (312417, '', 'conversation/corvette_yondalla_neutral_rescue', 's_92ca8435', 0, 42),
  (312418, '', 'conversation/corvette_yondalla_neutral_rescue', 's_4e2be81c', 0, 44),
  (312419, '', 'conversation/corvette_yondalla_neutral_rescue', 's_2972f7c', 0, 41),
  (312420, '', 'conversation/corvette_yondalla_neutral_rescue', 's_4e2be81c', 0, 44),
  (312421, '', 'conversation/corvette_yondalla_neutral_rescue', 's_5dc4acd', 0, 50),
  (312422, '', 'conversation/corvette_yondalla_neutral_rescue', 's_58879de3', 304, 45),
  (312423, '', 'conversation/corvette_yondalla_neutral_rescue', 's_2a00185a', 305, 45),
  (312424, '', 'conversation/corvette_yondalla_neutral_rescue', 's_58879de3', 304, 45),
  (312425, '', 'conversation/corvette_yondalla_neutral_rescue', 's_2a00185a', 305, 45),
  (312426, '', 'conversation/corvette_yondalla_neutral_rescue', 's_2972f7c', 0, 41),
  (312427, '', 'conversation/corvette_yondalla_neutral_rescue', 's_a4929123', 302, 51),
  (312428, '', 'conversation/corvette_yondalla_neutral_rescue', 's_3e2c6672', 0, 52),
  (312429, '', 'conversation/corvette_yondalla_neutral_rescue', 's_9fb0ad73', 306, 61),
  (312430, '', 'conversation/corvette_yondalla_neutral_rescue', 's_c8d78390', 0, 62),
  (312431, '', 'conversation/corvette_rebel_pilot', 's_1a003c0e', 0, 2),
  (312432, '', 'conversation/corvette_rebel_pilot', 's_6e257495', 0, 3),
  (312433, '', 'conversation/corvette_rebel_pilot', 's_1ab00f5e', 308, 4),
  (312434, '', 'conversation/corvette_rebel_pilot', 's_1a71d76e', 0, 8),
  (312435, '', 'conversation/corvette_rebel_pilot', 's_62aa5014', 307, 9),
  (312436, '', 'conversation/corvette_rebel_pilot', 's_e851c3db', 0, 10),
  (312437, '', 'conversation/corvette_imperial_pilot', 's_a7ad2e69', 0, 2),
  (312438, '', 'conversation/corvette_imperial_pilot', 's_1a71d76e', 0, 3),
  (312439, '', 'conversation/corvette_imperial_pilot', 's_1ab00f5e', 308, 4),
  (312440, '', 'conversation/corvette_imperial_pilot', 's_1a71d76e', 0, 8),
  (312441, '', 'conversation/corvette_imperial_pilot', 's_62aa5014', 307, 9),
  (312442, '', 'conversation/corvette_imperial_pilot', 's_d553beb4', 0, 10),
  (312443, '', 'conversation/corvette_neutral_pilot', 's_4fb4580f', 0, 2),
  (312444, '', 'conversation/corvette_neutral_pilot', 's_facfb7c0', 0, 3),
  (312445, '', 'conversation/corvette_neutral_pilot', 's_1ab00f5e', 308, 4),
  (312446, '', 'conversation/corvette_neutral_pilot', 's_1a71d76e', 0, 8),
  (312447, '', 'conversation/corvette_neutral_pilot', 's_62aa5014', 307, 9),
  (312448, '', 'conversation/corvette_neutral_pilot', 's_d553beb4', 0, 10),
  (312449, '', 'conversation/corvette_ian_rebel_rescue_target', 's_2960a6e2', 0, 2),
  (312450, '', 'conversation/corvette_ian_rebel_rescue_target', 's_9b4d81d1', 0, 3),
  (312451, '', 'conversation/corvette_bledsoe_imperial_rescue_target', 's_7dbf5a70', 0, 2),
  (312452, '', 'conversation/corvette_bledsoe_imperial_rescue_target', 's_5128536b', 0, 3),
  (312453, '', 'conversation/corvette_bledsoe_imperial_rescue_target', 's_da7cd509', 0, 4),
  (312454, '', 'conversation/corvette_bledsoe_imperial_rescue_target', 's_8bc64ef3', 0, 5),
  (312455, '', 'conversation/corvette_vledmo_neutral_rescue_target', 's_3d453e53', 0, 2),
  (312456, '', 'conversation/corvette_vledmo_neutral_rescue_target', 's_4751b5d0', 0, 3);

INSERT IGNORE INTO conversation_option_batches (id, option_id) VALUES
  (312001, 312001),
  (312001, 312002),
  (312002, 312003),
  (312002, 312004),
  (312003, 312005),
  (312003, 312006),
  (312003, 312007),
  (312004, 312008),
  (312004, 312009),
  (312004, 312010),
  (312004, 312011),
  (312005, 312012),
  (312005, 312013),
  (312005, 312014),
  (312006, 312015),
  (312006, 312016),
  (312006, 312017),
  (312007, 312018),
  (312007, 312019),
  (312007, 312020),
  (312008, 312021),
  (312008, 312022),
  (312008, 312023),
  (312009, 312024),
  (312009, 312025),
  (312009, 312026),
  (312009, 312027),
  (312010, 312028),
  (312010, 312029),
  (312011, 312030),
  (312011, 312031),
  (312011, 312032),
  (312011, 312033),
  (312012, 312034),
  (312012, 312035),
  (312013, 312036),
  (312013, 312037),
  (312013, 312038),
  (312014, 312039),
  (312014, 312040),
  (312015, 312041),
  (312015, 312042),
  (312016, 312043),
  (312016, 312044),
  (312017, 312045),
  (312017, 312046),
  (312017, 312047),
  (312018, 312048),
  (312018, 312049),
  (312018, 312050),
  (312019, 312051),
  (312019, 312052),
  (312019, 312053),
  (312019, 312054),
  (312020, 312055),
  (312020, 312056),
  (312020, 312057),
  (312021, 312058),
  (312021, 312059),
  (312021, 312060),
  (312022, 312061),
  (312022, 312062),
  (312022, 312063),
  (312023, 312064),
  (312023, 312065),
  (312023, 312066),
  (312024, 312067),
  (312024, 312068),
  (312024, 312069),
  (312024, 312070),
  (312025, 312071),
  (312025, 312072),
  (312026, 312073),
  (312026, 312074),
  (312026, 312075),
  (312026, 312076),
  (312027, 312077),
  (312027, 312078),
  (312028, 312079),
  (312028, 312080),
  (312028, 312081),
  (312029, 312082),
  (312029, 312083),
  (312030, 312084),
  (312030, 312085),
  (312031, 312086),
  (312031, 312087),
  (312031, 312088),
  (312032, 312089),
  (312032, 312090),
  (312033, 312091),
  (312033, 312092),
  (312034, 312093),
  (312035, 312094),
  (312035, 312095),
  (312035, 312096),
  (312036, 312097),
  (312036, 312098),
  (312036, 312099),
  (312036, 312100),
  (312037, 312101),
  (312037, 312102),
  (312037, 312103),
  (312038, 312104),
  (312038, 312105),
  (312038, 312106),
  (312039, 312107),
  (312039, 312108),
  (312039, 312109),
  (312040, 312110),
  (312040, 312111),
  (312040, 312112),
  (312041, 312113),
  (312041, 312114),
  (312041, 312115),
  (312041, 312116),
  (312042, 312117),
  (312042, 312118),
  (312043, 312119),
  (312043, 312120),
  (312043, 312121),
  (312043, 312122),
  (312044, 312123),
  (312044, 312124),
  (312045, 312125),
  (312045, 312126),
  (312045, 312127),
  (312046, 312128),
  (312046, 312129),
  (312047, 312130),
  (312047, 312131),
  (312048, 312132),
  (312048, 312133),
  (312049, 312134),
  (312049, 312135),
  (312050, 312136),
  (312050, 312137),
  (312051, 312138),
  (312051, 312139),
  (312052, 312140),
  (312052, 312141),
  (312053, 312142),
  (312053, 312143),
  (312053, 312144),
  (312053, 312145),
  (312053, 312146),
  (312054, 312147),
  (312054, 312148),
  (312054, 312149),
  (312054, 312150),
  (312055, 312151),
  (312055, 312152),
  (312055, 312153),
  (312056, 312154),
  (312056, 312155),
  (312056, 312156),
  (312057, 312157),
  (312057, 312158),
  (312057, 312159),
  (312058, 312160),
  (312058, 312161),
  (312058, 312162),
  (312059, 312163),
  (312059, 312164),
  (312059, 312165),
  (312059, 312166),
  (312060, 312167),
  (312060, 312168),
  (312061, 312169),
  (312061, 312170),
  (312061, 312171),
  (312061, 312172),
  (312062, 312173),
  (312062, 312174),
  (312063, 312175),
  (312063, 312176),
  (312063, 312177),
  (312064, 312178),
  (312064, 312179),
  (312065, 312180),
  (312065, 312181),
  (312066, 312182),
  (312066, 312183),
  (312067, 312184),
  (312067, 312185),
  (312067, 312186),
  (312068, 312187),
  (312068, 312188),
  (312068, 312189),
  (312069, 312190),
  (312069, 312191),
  (312069, 312192),
  (312070, 312193),
  (312070, 312194),
  (312070, 312195),
  (312070, 312196),
  (312070, 312197),
  (312071, 312198),
  (312071, 312199),
  (312071, 312200),
  (312071, 312201),
  (312072, 312202),
  (312072, 312203),
  (312072, 312204),
  (312073, 312205),
  (312073, 312206),
  (312073, 312207),
  (312074, 312208),
  (312074, 312209),
  (312074, 312210),
  (312075, 312211),
  (312075, 312212),
  (312075, 312213),
  (312075, 312214),
  (312076, 312215),
  (312076, 312216),
  (312077, 312217),
  (312077, 312218),
  (312077, 312219),
  (312077, 312220),
  (312078, 312221),
  (312078, 312222),
  (312079, 312223),
  (312079, 312224),
  (312079, 312225),
  (312080, 312226),
  (312080, 312227),
  (312081, 312228),
  (312081, 312229),
  (312082, 312230),
  (312082, 312231),
  (312083, 312232),
  (312083, 312233),
  (312083, 312234),
  (312084, 312235),
  (312084, 312236),
  (312085, 312237),
  (312085, 312238),
  (312086, 312239),
  (312086, 312240),
  (312087, 312241),
  (312087, 312242),
  (312087, 312243),
  (312088, 312244),
  (312088, 312245),
  (312088, 312246),
  (312088, 312247),
  (312089, 312248),
  (312089, 312249),
  (312089, 312250),
  (312089, 312251),
  (312090, 312252),
  (312090, 312253),
  (312090, 312254),
  (312091, 312255),
  (312091, 312256),
  (312092, 312257),
  (312092, 312258),
  (312093, 312259),
  (312093, 312260),
  (312093, 312261),
  (312093, 312262),
  (312094, 312263),
  (312094, 312264),
  (312094, 312265),
  (312095, 312266),
  (312095, 312267),
  (312095, 312268),
  (312095, 312269),
  (312096, 312270),
  (312096, 312271),
  (312097, 312272),
  (312097, 312273),
  (312097, 312274),
  (312098, 312275),
  (312098, 312276),
  (312099, 312277),
  (312099, 312278),
  (312100, 312279),
  (312100, 312280),
  (312101, 312281),
  (312101, 312282),
  (312102, 312283),
  (312102, 312284),
  (312103, 312285),
  (312103, 312286),
  (312103, 312287),
  (312104, 312288),
  (312104, 312289),
  (312104, 312290),
  (312104, 312291),
  (312105, 312292),
  (312105, 312293),
  (312105, 312294),
  (312106, 312295),
  (312106, 312296),
  (312106, 312297),
  (312107, 312298),
  (312107, 312299),
  (312107, 312300),
  (312108, 312301),
  (312108, 312302),
  (312108, 312303),
  (312108, 312304),
  (312109, 312305),
  (312109, 312306),
  (312109, 312307),
  (312109, 312308),
  (312110, 312309),
  (312110, 312310),
  (312110, 312311),
  (312110, 312312),
  (312111, 312313),
  (312111, 312314),
  (312111, 312315),
  (312112, 312316),
  (312112, 312317),
  (312112, 312318),
  (312113, 312319),
  (312113, 312320),
  (312113, 312321),
  (312114, 312322),
  (312114, 312323),
  (312114, 312324),
  (312114, 312325),
  (312115, 312326),
  (312115, 312327),
  (312116, 312328),
  (312116, 312329),
  (312116, 312330),
  (312117, 312331),
  (312117, 312332),
  (312118, 312333),
  (312118, 312334),
  (312118, 312335),
  (312119, 312336),
  (312119, 312337),
  (312120, 312338),
  (312120, 312339),
  (312121, 312340),
  (312121, 312341),
  (312122, 312342),
  (312122, 312343),
  (312123, 312344),
  (312123, 312345),
  (312124, 312346),
  (312124, 312347),
  (312125, 312348),
  (312125, 312349),
  (312126, 312350),
  (312126, 312351),
  (312127, 312352),
  (312127, 312353),
  (312127, 312354),
  (312128, 312355),
  (312128, 312356),
  (312128, 312357),
  (312128, 312358),
  (312129, 312359),
  (312129, 312360),
  (312129, 312361),
  (312130, 312362),
  (312130, 312363),
  (312130, 312364),
  (312131, 312365),
  (312131, 312366),
  (312132, 312367),
  (312133, 312368),
  (312133, 312369),
  (312133, 312370),
  (312133, 312371),
  (312134, 312372),
  (312134, 312373),
  (312135, 312374),
  (312135, 312375),
  (312135, 312376),
  (312135, 312377),
  (312136, 312378),
  (312136, 312379),
  (312137, 312380),
  (312137, 312381),
  (312137, 312382),
  (312138, 312383),
  (312138, 312384),
  (312139, 312385),
  (312139, 312386),
  (312140, 312387),
  (312140, 312388),
  (312141, 312389),
  (312141, 312390),
  (312142, 312391),
  (312142, 312392),
  (312143, 312393),
  (312143, 312394),
  (312144, 312395),
  (312144, 312396),
  (312145, 312397),
  (312145, 312398),
  (312145, 312399),
  (312146, 312400),
  (312146, 312401),
  (312146, 312402),
  (312146, 312403),
  (312147, 312404),
  (312147, 312405),
  (312147, 312406),
  (312148, 312407),
  (312148, 312408),
  (312148, 312409),
  (312149, 312410),
  (312149, 312411),
  (312150, 312412),
  (312151, 312413),
  (312151, 312414),
  (312151, 312415),
  (312151, 312416),
  (312152, 312417),
  (312152, 312418),
  (312153, 312419),
  (312153, 312420),
  (312153, 312421),
  (312154, 312422),
  (312154, 312423),
  (312155, 312424),
  (312155, 312425),
  (312155, 312426),
  (312156, 312427),
  (312156, 312428),
  (312157, 312429),
  (312157, 312430),
  (312158, 312431),
  (312158, 312432),
  (312159, 312433),
  (312159, 312434),
  (312160, 312435),
  (312160, 312436),
  (312161, 312437),
  (312161, 312438),
  (312162, 312439),
  (312162, 312440),
  (312163, 312441),
  (312163, 312442),
  (312164, 312443),
  (312164, 312444),
  (312165, 312445),
  (312165, 312446),
  (312166, 312447),
  (312166, 312448),
  (312167, 312449),
  (312167, 312450),
  (312168, 312451),
  (312168, 312452),
  (312169, 312453),
  (312169, 312454),
  (312170, 312455),
  (312170, 312456);

INSERT IGNORE INTO conversation_pages (conversation_id, page, customText, stfFile, stfVariable, option_batch, animation) VALUES
  (2991, 1, '', 'conversation/corvette_tallon_rebel1', 's_f85a3545', 312001, 0),
  (2991, 2, '', 'conversation/corvette_tallon_rebel1', 's_94007006', 312002, 0),
  (2991, 3, '', 'conversation/corvette_tallon_rebel1', 's_93fcbaae', 0, 0),
  (2991, 4, '', 'conversation/corvette_tallon_rebel1', 's_d50be1f6', 0, 0),
  (2991, 5, '', 'conversation/corvette_tallon_rebel1', 's_a24d8ba0', 0, 0),
  (2991, 20, '', 'conversation/corvette_tallon_rebel1', 's_953e3f2c', 312003, 0),
  (2991, 21, '', 'conversation/corvette_tallon_rebel1', 's_75b09ea1', 312004, 0),
  (2991, 22, '', 'conversation/corvette_tallon_rebel1', 's_57504441', 312005, 0),
  (2991, 23, '', 'conversation/corvette_tallon_rebel1', 's_a073eacd', 312006, 0),
  (2991, 24, '', 'conversation/corvette_tallon_rebel1', 's_439048cf', 312007, 0),
  (2991, 25, '', 'conversation/corvette_tallon_rebel1', 's_e1aa98dd', 312008, 0),
  (2991, 26, '', 'conversation/corvette_tallon_rebel1', 's_abd76541', 0, 0),
  (2991, 27, '', 'conversation/corvette_tallon_rebel1', 's_daf0c91a', 0, 0),
  (2991, 30, '', 'conversation/corvette_tallon_rebel1', 's_b2503658', 312009, 0),
  (2991, 35, '', 'conversation/corvette_tallon_rebel1', 's_62379ba', 312010, 0),
  (2991, 40, '', 'conversation/corvette_tallon_rebel1', 's_7860ffca', 312011, 0),
  (2991, 41, '', 'conversation/corvette_tallon_rebel1', 's_49139b6', 0, 0),
  (2991, 42, '', 'conversation/corvette_tallon_rebel1', 's_7cea4aed', 0, 0),
  (2991, 44, '', 'conversation/corvette_tallon_rebel1', 's_8b512dfa', 312012, 0),
  (2991, 45, '', 'conversation/corvette_tallon_rebel1', 's_581c3ef2', 312013, 0),
  (2991, 50, '', 'conversation/corvette_tallon_rebel1', 's_b0f80f89', 312014, 0),
  (2991, 51, '', 'conversation/corvette_tallon_rebel1', 's_303462a1', 0, 0),
  (2991, 52, '', 'conversation/corvette_tallon_rebel1', 's_90b2e0c5', 0, 0),
  (2991, 60, '', 'conversation/corvette_tallon_rebel1', 's_5f61380e', 312015, 0),
  (2991, 61, '', 'conversation/corvette_tallon_rebel1', 's_ae9868f4', 0, 0),
  (2991, 62, '', 'conversation/corvette_tallon_rebel1', 's_80747fa2', 0, 0),
  (2991, 65, '', 'conversation/corvette_tallon_rebel1', 's_5f449362', 0, 0),
  (2991, 70, '', 'conversation/corvette_tallon_rebel1', 's_2dd3860f', 0, 0),
  (2991, 80, '', 'conversation/corvette_tallon_rebel1', 's_3e144812', 0, 0),
  (2991, 81, '', 'conversation/corvette_tallon_rebel1', 's_71f656a9', 0, 0),
  (2992, 1, '', 'conversation/corvette_crowley_rebel1', 's_84bd3f49', 312016, 0),
  (2992, 2, '', 'conversation/corvette_crowley_rebel1', 's_e77661bc', 312017, 0),
  (2992, 3, '', 'conversation/corvette_crowley_rebel1', 's_762ce016', 0, 0),
  (2992, 4, '', 'conversation/corvette_crowley_rebel1', 's_71aabcdc', 0, 0),
  (2992, 5, '', 'conversation/corvette_crowley_rebel1', 's_a539245b', 0, 0),
  (2992, 20, '', 'conversation/corvette_crowley_rebel1', 's_a4965b23', 312018, 0),
  (2992, 21, '', 'conversation/corvette_crowley_rebel1', 's_16205aba', 312019, 0),
  (2992, 22, '', 'conversation/corvette_crowley_rebel1', 's_dd846d25', 312020, 0),
  (2992, 23, '', 'conversation/corvette_crowley_rebel1', 's_fa42cc8d', 312021, 0),
  (2992, 24, '', 'conversation/corvette_crowley_rebel1', 's_2621fdc0', 312022, 0),
  (2992, 25, '', 'conversation/corvette_crowley_rebel1', 's_7ed78a88', 312023, 0),
  (2992, 26, '', 'conversation/corvette_crowley_rebel1', 's_cb6caf3', 0, 0),
  (2992, 27, '', 'conversation/corvette_crowley_rebel1', 's_da09e61c', 0, 0),
  (2992, 30, '', 'conversation/corvette_crowley_rebel1', 's_9dc63a4b', 312024, 0),
  (2992, 35, '', 'conversation/corvette_crowley_rebel1', 's_397c5f6d', 312025, 0),
  (2992, 40, '', 'conversation/corvette_crowley_rebel1', 's_bcc53c45', 312026, 0),
  (2992, 41, '', 'conversation/corvette_crowley_rebel1', 's_2373d61a', 0, 0),
  (2992, 42, '', 'conversation/corvette_crowley_rebel1', 's_908f0d55', 0, 0),
  (2992, 44, '', 'conversation/corvette_crowley_rebel1', 's_3bd032cd', 312027, 0),
  (2992, 45, '', 'conversation/corvette_crowley_rebel1', 's_9dc63a4b', 312028, 0),
  (2992, 50, '', 'conversation/corvette_crowley_rebel1', 's_fb051f63', 312029, 0),
  (2992, 51, '', 'conversation/corvette_crowley_rebel1', 's_c03449c4', 0, 0),
  (2992, 52, '', 'conversation/corvette_crowley_rebel1', 's_1b28b4c', 0, 0),
  (2992, 60, '', 'conversation/corvette_crowley_rebel1', 's_729d86e2', 312030, 0),
  (2992, 61, '', 'conversation/corvette_crowley_rebel1', 's_44a0326c', 0, 0),
  (2992, 62, '', 'conversation/corvette_crowley_rebel1', 's_a539245b', 0, 0),
  (2992, 65, '', 'conversation/corvette_crowley_rebel1', 's_d3c9d7bc', 0, 0),
  (2992, 70, '', 'conversation/corvette_crowley_rebel1', 's_2c449c28', 0, 0),
  (2992, 80, '', 'conversation/corvette_crowley_rebel1', 's_c55f8e77', 0, 0),
  (2992, 81, '', 'conversation/corvette_crowley_rebel1', 's_b155820c', 0, 0),
  (2993, 1, '', 'conversation/corvette_pashna_rebel1', 's_bbd30f60', 312031, 0),
  (2993, 2, '', 'conversation/corvette_pashna_rebel1', 's_77da0881', 312032, 0),
  (2993, 3, '', 'conversation/corvette_pashna_rebel1', 's_fe450b8a', 0, 0),
  (2993, 4, '', 'conversation/corvette_pashna_rebel1', 's_73f241bd', 312033, 0),
  (2993, 5, '', 'conversation/corvette_pashna_rebel1', 's_7384b0d4', 312034, 0),
  (2993, 6, '', 'conversation/corvette_pashna_rebel1', 's_ffb796fa', 0, 0),
  (2993, 7, '', 'conversation/corvette_pashna_rebel1', 's_cc2ec42b', 0, 0),
  (2993, 8, '', 'conversation/corvette_pashna_rebel1', 's_8f4b486e', 0, 0),
  (2993, 20, '', 'conversation/corvette_pashna_rebel1', 's_c26ad0e8', 312035, 0),
  (2993, 21, '', 'conversation/corvette_pashna_rebel1', 's_9463a903', 312036, 0),
  (2993, 22, '', 'conversation/corvette_pashna_rebel1', 's_89df7355', 312037, 0),
  (2993, 23, '', 'conversation/corvette_pashna_rebel1', 's_e92b0e11', 312038, 0),
  (2993, 24, '', 'conversation/corvette_pashna_rebel1', 's_a1ce5a7c', 312039, 0),
  (2993, 25, '', 'conversation/corvette_pashna_rebel1', 's_fe36e67a', 312040, 0),
  (2993, 26, '', 'conversation/corvette_pashna_rebel1', 's_29542d1b', 0, 0),
  (2993, 27, '', 'conversation/corvette_pashna_rebel1', 's_697542b9', 0, 0),
  (2993, 30, '', 'conversation/corvette_pashna_rebel1', 's_b0c99345', 312041, 0),
  (2993, 35, '', 'conversation/corvette_pashna_rebel1', 's_1cce61b2', 312042, 0),
  (2993, 40, '', 'conversation/corvette_pashna_rebel1', 's_2f662226', 312043, 0),
  (2993, 41, '', 'conversation/corvette_pashna_rebel1', 's_aaee7ac8', 0, 0),
  (2993, 42, '', 'conversation/corvette_pashna_rebel1', 's_49437190', 0, 0),
  (2993, 43, '', 'conversation/corvette_pashna_rebel1', 's_47eb05e', 0, 0),
  (2993, 44, '', 'conversation/corvette_pashna_rebel1', 's_ffa3808c', 312044, 0),
  (2993, 45, '', 'conversation/corvette_pashna_rebel1', 's_b0c99345', 312045, 0),
  (2993, 50, '', 'conversation/corvette_pashna_rebel1', 's_2d18a202', 312046, 0),
  (2993, 51, '', 'conversation/corvette_pashna_rebel1', 's_2be3fa16', 0, 0),
  (2993, 52, '', 'conversation/corvette_pashna_rebel1', 's_eccf8e31', 0, 0),
  (2993, 60, '', 'conversation/corvette_pashna_rebel1', 's_fd5fb0cf', 312047, 0),
  (2993, 61, '', 'conversation/corvette_pashna_rebel1', 's_5b812563', 0, 0),
  (2993, 62, '', 'conversation/corvette_pashna_rebel1', 's_8a5c56ae', 0, 0),
  (2993, 65, '', 'conversation/corvette_pashna_rebel1', 's_2a4d0c46', 0, 0),
  (2993, 70, '', 'conversation/corvette_pashna_rebel1', 's_ecc372ff', 0, 0),
  (2993, 80, '', 'conversation/corvette_pashna_rebel1', 's_dbef483d', 0, 0),
  (2993, 81, '', 'conversation/corvette_pashna_rebel1', 's_ed0270a5', 0, 0),
  (2994, 1, '', 'conversation/corvette_sabol_imperial1', 's_145e07df', 312048, 0),
  (2994, 2, '', 'conversation/corvette_sabol_imperial1', 's_1e7ac1df', 312049, 0),
  (2994, 3, '', 'conversation/corvette_sabol_imperial1', 's_229f193e', 0, 0),
  (2994, 4, '', 'conversation/corvette_sabol_imperial1', 's_f7d97fec', 312050, 0),
  (2994, 5, '', 'conversation/corvette_sabol_imperial1', 's_6289b734', 0, 0),
  (2994, 6, '', 'conversation/corvette_sabol_imperial1', 's_963fc82f', 312051, 0),
  (2994, 7, '', 'conversation/corvette_sabol_imperial1', 's_f60e408a', 0, 0),
  (2994, 8, '', 'conversation/corvette_sabol_imperial1', 's_3e470c42', 312052, 0),
  (2994, 9, '', 'conversation/corvette_sabol_imperial1', 's_7fdf3bed', 0, 0),
  (2994, 10, '', 'conversation/corvette_sabol_imperial1', 's_fdcee9b7', 0, 0),
  (2994, 20, '', 'conversation/corvette_sabol_imperial1', 's_214dc2b7', 312053, 0),
  (2994, 21, '', 'conversation/corvette_sabol_imperial1', 's_e139d89b', 312054, 0),
  (2994, 22, '', 'conversation/corvette_sabol_imperial1', 's_29dd35da', 312055, 0),
  (2994, 23, '', 'conversation/corvette_sabol_imperial1', 's_b687be9', 312056, 0),
  (2994, 24, '', 'conversation/corvette_sabol_imperial1', 's_ba8810ed', 312057, 0),
  (2994, 25, '', 'conversation/corvette_sabol_imperial1', 's_c23e3bbe', 312058, 0),
  (2994, 26, '', 'conversation/corvette_sabol_imperial1', 's_1bb4597', 0, 0),
  (2994, 27, '', 'conversation/corvette_sabol_imperial1', 's_424889c8', 0, 0),
  (2994, 30, '', 'conversation/corvette_sabol_imperial1', 's_63bcc509', 312059, 0),
  (2994, 35, '', 'conversation/corvette_sabol_imperial1', 's_60956d9a', 312060, 0),
  (2994, 40, '', 'conversation/corvette_sabol_imperial1', 's_eeb7ec64', 312061, 0),
  (2994, 41, '', 'conversation/corvette_sabol_imperial1', 's_550eac58', 0, 0),
  (2994, 42, '', 'conversation/corvette_sabol_imperial1', 's_9caa2380', 0, 0),
  (2994, 44, '', 'conversation/corvette_sabol_imperial1', 's_a33382c5', 312062, 0),
  (2994, 45, '', 'conversation/corvette_sabol_imperial1', 's_63bcc509', 312063, 0),
  (2994, 50, '', 'conversation/corvette_sabol_imperial1', 's_4142af45', 312064, 0),
  (2994, 51, '', 'conversation/corvette_sabol_imperial1', 's_e24b66e7', 0, 0),
  (2994, 52, '', 'conversation/corvette_sabol_imperial1', 's_a7150449', 0, 0),
  (2994, 60, '', 'conversation/corvette_sabol_imperial1', 's_afa2913f', 312065, 0),
  (2994, 61, '', 'conversation/corvette_sabol_imperial1', 's_ed80aff5', 0, 0),
  (2994, 62, '', 'conversation/corvette_sabol_imperial1', 's_1accfb99', 0, 0),
  (2994, 65, '', 'conversation/corvette_sabol_imperial1', 's_759b9766', 0, 0),
  (2994, 70, '', 'conversation/corvette_sabol_imperial1', 's_74947555', 0, 0),
  (2994, 80, '', 'conversation/corvette_sabol_imperial1', 's_1dcd7b46', 0, 0),
  (2994, 81, '', 'conversation/corvette_sabol_imperial1', 's_69693bca', 0, 0),
  (2995, 1, '', 'conversation/corvette_colonel_imperial1', 's_979b7ad4', 312066, 0),
  (2995, 2, '', 'conversation/corvette_colonel_imperial1', 's_a5e941d1', 312067, 0),
  (2995, 3, '', 'conversation/corvette_colonel_imperial1', 's_74edd9cc', 0, 0),
  (2995, 4, '', 'conversation/corvette_colonel_imperial1', 's_ec42069a', 312068, 0),
  (2995, 5, '', 'conversation/corvette_colonel_imperial1', 's_a342e94c', 312069, 0),
  (2995, 6, '', 'conversation/corvette_colonel_imperial1', 's_2a973e2d', 0, 0),
  (2995, 7, '', 'conversation/corvette_colonel_imperial1', 's_28586fd5', 0, 0),
  (2995, 20, '', 'conversation/corvette_colonel_imperial1', 's_18d01770', 312070, 0),
  (2995, 21, '', 'conversation/corvette_colonel_imperial1', 's_3c50285d', 312071, 0),
  (2995, 23, '', 'conversation/corvette_colonel_imperial1', 's_56fe6ddb', 312072, 0),
  (2995, 24, '', 'conversation/corvette_colonel_imperial1', 's_3b10534d', 312073, 0),
  (2995, 25, '', 'conversation/corvette_colonel_imperial1', 's_fc068f1e', 312074, 0),
  (2995, 26, '', 'conversation/corvette_colonel_imperial1', 's_bcecb501', 0, 0),
  (2995, 27, '', 'conversation/corvette_colonel_imperial1', 's_33656cd3', 0, 0),
  (2995, 30, '', 'conversation/corvette_colonel_imperial1', 's_adecb4e7', 312075, 0),
  (2995, 35, '', 'conversation/corvette_colonel_imperial1', 's_e6e45415', 312076, 0),
  (2995, 40, '', 'conversation/corvette_colonel_imperial1', 's_5c4b594c', 312077, 0),
  (2995, 41, '', 'conversation/corvette_colonel_imperial1', 's_4002f794', 0, 0),
  (2995, 42, '', 'conversation/corvette_colonel_imperial1', 's_bd942cc0', 0, 0),
  (2995, 44, '', 'conversation/corvette_colonel_imperial1', 's_ffa3808c', 312078, 0),
  (2995, 45, '', 'conversation/corvette_colonel_imperial1', 's_adecb4e7', 312079, 0),
  (2995, 50, '', 'conversation/corvette_colonel_imperial1', 's_80d92f17', 312080, 0),
  (2995, 51, '', 'conversation/corvette_colonel_imperial1', 's_180bc00a', 0, 0),
  (2995, 52, '', 'conversation/corvette_colonel_imperial1', 's_f769f479', 0, 0),
  (2995, 60, '', 'conversation/corvette_colonel_imperial1', 's_c48932d', 312081, 0),
  (2995, 61, '', 'conversation/corvette_colonel_imperial1', 's_81ff39a5', 0, 0),
  (2995, 62, '', 'conversation/corvette_colonel_imperial1', 's_dc4a40d6', 0, 0),
  (2995, 65, '', 'conversation/corvette_colonel_imperial1', 's_8e06b4e8', 0, 0),
  (2995, 70, '', 'conversation/corvette_colonel_imperial1', 's_33f4749f', 0, 0),
  (2995, 80, '', 'conversation/corvette_colonel_imperial1', 's_684f9e1', 0, 0),
  (2995, 81, '', 'conversation/corvette_colonel_imperial1', 's_d630c3b6', 0, 0),
  (2996, 1, '', 'conversation/corvette_velso_imperial_destroy', 's_477d6952', 312082, 0),
  (2996, 2, '', 'conversation/corvette_velso_imperial_destroy', 's_36c480be', 312083, 0),
  (2996, 3, '', 'conversation/corvette_velso_imperial_destroy', 's_27825c70', 0, 0),
  (2996, 4, '', 'conversation/corvette_velso_imperial_destroy', 's_32084dfe', 312084, 0),
  (2996, 5, '', 'conversation/corvette_velso_imperial_destroy', 's_b68e2c66', 312085, 0),
  (2996, 6, '', 'conversation/corvette_velso_imperial_destroy', 's_e5e44e1d', 312086, 0),
  (2996, 7, '', 'conversation/corvette_velso_imperial_destroy', 's_160e282', 0, 0),
  (2996, 8, '', 'conversation/corvette_velso_imperial_destroy', 's_f0bafd8b', 0, 0),
  (2996, 9, '', 'conversation/corvette_velso_imperial_destroy', 's_d521e0c0', 0, 0),
  (2996, 20, '', 'conversation/corvette_velso_imperial_destroy', 's_ce1a4a29', 312087, 0),
  (2996, 21, '', 'conversation/corvette_velso_imperial_destroy', 's_52d6b1d', 312088, 0),
  (2996, 22, '', 'conversation/corvette_velso_imperial_destroy', 's_524ad772', 312089, 0),
  (2996, 23, '', 'conversation/corvette_velso_imperial_destroy', 's_32084dfe', 312090, 0),
  (2996, 24, '', 'conversation/corvette_velso_imperial_destroy', 's_b68e2c66', 312091, 0),
  (2996, 25, '', 'conversation/corvette_velso_imperial_destroy', 's_e5e44e1d', 312092, 0),
  (2996, 26, '', 'conversation/corvette_velso_imperial_destroy', 's_640dac0a', 0, 0),
  (2996, 27, '', 'conversation/corvette_velso_imperial_destroy', 's_9ddd4bc7', 0, 0),
  (2996, 30, '', 'conversation/corvette_velso_imperial_destroy', 's_29a2b68d', 312093, 0),
  (2996, 35, '', 'conversation/corvette_velso_imperial_destroy', 's_95397df3', 312094, 0),
  (2996, 40, '', 'conversation/corvette_velso_imperial_destroy', 's_105e0ec6', 312095, 0),
  (2996, 41, '', 'conversation/corvette_velso_imperial_destroy', 's_c159261e', 0, 0),
  (2996, 42, '', 'conversation/corvette_velso_imperial_destroy', 's_8d72ccd0', 0, 0),
  (2996, 43, '', 'conversation/corvette_velso_imperial_destroy', 's_9e916cc9', 0, 0),
  (2996, 44, '', 'conversation/corvette_velso_imperial_destroy', 's_65cd8f5e', 312096, 0),
  (2996, 45, '', 'conversation/corvette_velso_imperial_destroy', 's_988cb045', 312097, 0),
  (2996, 50, '', 'conversation/corvette_velso_imperial_destroy', 's_5b578f0d', 312098, 0),
  (2996, 51, '', 'conversation/corvette_velso_imperial_destroy', 's_f0bafd8b', 0, 0),
  (2996, 52, '', 'conversation/corvette_velso_imperial_destroy', 's_8d72ccd0', 0, 0),
  (2996, 60, '', 'conversation/corvette_velso_imperial_destroy', 's_446ba9d', 312099, 0),
  (2996, 61, '', 'conversation/corvette_velso_imperial_destroy', 's_2b546273', 0, 0),
  (2996, 62, '', 'conversation/corvette_velso_imperial_destroy', 's_fc34951f', 0, 0),
  (2996, 65, '', 'conversation/corvette_velso_imperial_destroy', 's_131222b8', 0, 0),
  (2996, 70, '', 'conversation/corvette_velso_imperial_destroy', 's_3d6658e8', 0, 0),
  (2996, 80, '', 'conversation/corvette_velso_imperial_destroy', 's_cc45dddf', 0, 0),
  (2996, 81, '', 'conversation/corvette_velso_imperial_destroy', 's_59e77066', 0, 0),
  (2997, 1, '', 'conversation/corvette_bronell_neutral_assassin', 's_8c30ea7c', 312100, 0),
  (2997, 2, '', 'conversation/corvette_bronell_neutral_assassin', 's_bef20f69', 312101, 0),
  (2997, 3, '', 'conversation/corvette_bronell_neutral_assassin', 's_969790d9', 0, 0),
  (2997, 4, '', 'conversation/corvette_bronell_neutral_assassin', 's_560a7d6e', 312102, 0),
  (2997, 5, '', 'conversation/corvette_bronell_neutral_assassin', 's_ecc1d177', 0, 0),
  (2997, 6, '', 'conversation/corvette_bronell_neutral_assassin', 's_832183d2', 312103, 0),
  (2997, 7, '', 'conversation/corvette_bronell_neutral_assassin', 's_f9bdde1d', 312104, 0),
  (2997, 8, '', 'conversation/corvette_bronell_neutral_assassin', 's_f7203ef1', 312105, 0),
  (2997, 9, '', 'conversation/corvette_bronell_neutral_assassin', 's_469c9070', 312106, 0),
  (2997, 10, '', 'conversation/corvette_bronell_neutral_assassin', 's_e1341a5c', 312107, 0),
  (2997, 11, '', 'conversation/corvette_bronell_neutral_assassin', 's_502c2a8d', 0, 0),
  (2997, 20, '', 'conversation/corvette_bronell_neutral_assassin', 's_491ecf2b', 312108, 0),
  (2997, 21, '', 'conversation/corvette_bronell_neutral_assassin', 's_dcf8e793', 312109, 0),
  (2997, 22, '', 'conversation/corvette_bronell_neutral_assassin', 's_f9bdde1d', 312110, 0),
  (2997, 23, '', 'conversation/corvette_bronell_neutral_assassin', 's_f7203ef1', 312111, 0),
  (2997, 24, '', 'conversation/corvette_bronell_neutral_assassin', 's_469c9070', 312112, 0),
  (2997, 25, '', 'conversation/corvette_bronell_neutral_assassin', 's_e1341a5c', 312113, 0),
  (2997, 26, '', 'conversation/corvette_bronell_neutral_assassin', 's_88ef705e', 0, 0),
  (2997, 27, '', 'conversation/corvette_bronell_neutral_assassin', 's_ce8f15d7', 0, 0),
  (2997, 30, '', 'conversation/corvette_bronell_neutral_assassin', 's_e9499aa6', 312114, 0),
  (2997, 35, '', 'conversation/corvette_bronell_neutral_assassin', 's_c79b5a4b', 312115, 0),
  (2997, 40, '', 'conversation/corvette_bronell_neutral_assassin', 's_6f1692bf', 312116, 0),
  (2997, 41, '', 'conversation/corvette_bronell_neutral_assassin', 's_c1d18ea0', 0, 0),
  (2997, 43, '', 'conversation/corvette_bronell_neutral_assassin', 's_3ffc96c6', 0, 0),
  (2997, 44, '', 'conversation/corvette_bronell_neutral_assassin', 's_6333f589', 312117, 0),
  (2997, 45, '', 'conversation/corvette_bronell_neutral_assassin', 's_8c845e29', 312118, 0),
  (2997, 50, '', 'conversation/corvette_bronell_neutral_assassin', 's_f8c79456', 312119, 0),
  (2997, 51, '', 'conversation/corvette_bronell_neutral_assassin', 's_ecc1d177', 0, 0),
  (2997, 52, '', 'conversation/corvette_bronell_neutral_assassin', 's_b1e7cb8c', 0, 0),
  (2997, 60, '', 'conversation/corvette_bronell_neutral_assassin', 's_1779cf3b', 312120, 0),
  (2997, 61, '', 'conversation/corvette_bronell_neutral_assassin', 's_249447d6', 0, 0),
  (2997, 62, '', 'conversation/corvette_bronell_neutral_assassin', 's_44fa5eb9', 0, 0),
  (2997, 65, '', 'conversation/corvette_bronell_neutral_assassin', 's_73f00073', 0, 0),
  (2997, 70, '', 'conversation/corvette_bronell_neutral_assassin', 's_dc53bb6d', 0, 0),
  (2997, 80, '', 'conversation/corvette_bronell_neutral_assassin', 's_382a91bd', 0, 0),
  (2997, 81, '', 'conversation/corvette_bronell_neutral_assassin', 's_382a91bd', 0, 0),
  (2998, 1, '', 'conversation/corvette_bruce_neutral_destroy', 's_f7dab98e', 312121, 0),
  (2998, 2, '', 'conversation/corvette_bruce_neutral_destroy', 's_f87d1b5b', 312122, 0),
  (2998, 3, '', 'conversation/corvette_bruce_neutral_destroy', 's_d725eac', 0, 0),
  (2998, 4, '', 'conversation/corvette_bruce_neutral_destroy', 's_65c58ea3', 312123, 0),
  (2998, 5, '', 'conversation/corvette_bruce_neutral_destroy', 's_5d72e2a5', 312124, 0),
  (2998, 6, '', 'conversation/corvette_bruce_neutral_destroy', 's_bb218f7b', 312125, 0),
  (2998, 7, '', 'conversation/corvette_bruce_neutral_destroy', 's_7f918abd', 312126, 0),
  (2998, 8, '', 'conversation/corvette_bruce_neutral_destroy', 's_c58b6642', 0, 0),
  (2998, 20, '', 'conversation/corvette_bruce_neutral_destroy', 's_cfec2ce3', 312127, 0),
  (2998, 21, '', 'conversation/corvette_bruce_neutral_destroy', 's_14963f17', 312128, 0),
  (2998, 22, '', 'conversation/corvette_bruce_neutral_destroy', 's_dea1004c', 312129, 0),
  (2998, 23, '', 'conversation/corvette_bruce_neutral_destroy', 's_5d72e2a5', 312130, 0),
  (2998, 24, '', 'conversation/corvette_bruce_neutral_destroy', 's_bb218f7b', 312131, 0),
  (2998, 25, '', 'conversation/corvette_bruce_neutral_destroy', 's_7f918abd', 312132, 0),
  (2998, 26, '', 'conversation/corvette_bruce_neutral_destroy', 's_ed430e90', 0, 0),
  (2998, 27, '', 'conversation/corvette_bruce_neutral_destroy', 's_7a77d96c', 0, 0),
  (2998, 30, '', 'conversation/corvette_bruce_neutral_destroy', 's_269fe8a6', 312133, 0),
  (2998, 35, '', 'conversation/corvette_bruce_neutral_destroy', 's_3da0d379', 312134, 0),
  (2998, 40, '', 'conversation/corvette_bruce_neutral_destroy', 's_28c81b92', 312135, 0),
  (2998, 41, '', 'conversation/corvette_bruce_neutral_destroy', 's_224ca617', 0, 0),
  (2998, 42, '', 'conversation/corvette_bruce_neutral_destroy', 's_adbdb619', 0, 0),
  (2998, 44, '', 'conversation/corvette_bruce_neutral_destroy', 's_68f1fe27', 312136, 0),
  (2998, 45, '', 'conversation/corvette_bruce_neutral_destroy', 's_c866c945', 312137, 0),
  (2998, 50, '', 'conversation/corvette_bruce_neutral_destroy', 's_21328697', 312138, 0),
  (2998, 51, '', 'conversation/corvette_bruce_neutral_destroy', 's_a5cbd64e', 0, 0),
  (2998, 52, '', 'conversation/corvette_bruce_neutral_destroy', 's_20f0bac1', 0, 0),
  (2998, 60, '', 'conversation/corvette_bruce_neutral_destroy', 's_2a75ee0f', 312139, 0),
  (2998, 61, '', 'conversation/corvette_bruce_neutral_destroy', 's_40e26fa7', 0, 0),
  (2998, 62, '', 'conversation/corvette_bruce_neutral_destroy', 's_557298a9', 0, 0),
  (2998, 65, '', 'conversation/corvette_bruce_neutral_destroy', 's_4af1600f', 0, 0),
  (2998, 70, '', 'conversation/corvette_bruce_neutral_destroy', 's_1ffa4e4b', 0, 0),
  (2998, 80, '', 'conversation/corvette_bruce_neutral_destroy', 's_33849d1f', 0, 0),
  (2998, 81, '', 'conversation/corvette_bruce_neutral_destroy', 's_33849d1f', 0, 0),
  (2999, 1, '', 'conversation/corvette_yondalla_neutral_rescue', 's_f5664125', 312140, 0),
  (2999, 2, '', 'conversation/corvette_yondalla_neutral_rescue', 's_2bdf5b50', 312141, 0),
  (2999, 3, '', 'conversation/corvette_yondalla_neutral_rescue', 's_fa7bc000', 0, 0),
  (2999, 4, '', 'conversation/corvette_yondalla_neutral_rescue', 's_d0344ca8', 312142, 0),
  (2999, 5, '', 'conversation/corvette_yondalla_neutral_rescue', 's_7952bf9c', 312143, 0),
  (2999, 6, '', 'conversation/corvette_yondalla_neutral_rescue', 's_fd1dd7d9', 312144, 0),
  (2999, 7, '', 'conversation/corvette_yondalla_neutral_rescue', 's_541c41dc', 0, 0),
  (2999, 20, '', 'conversation/corvette_yondalla_neutral_rescue', 's_e248445b', 312145, 0),
  (2999, 21, '', 'conversation/corvette_yondalla_neutral_rescue', 's_7bf4c415', 312146, 0),
  (2999, 22, '', 'conversation/corvette_yondalla_neutral_rescue', 's_dc0cdd5d', 312147, 0),
  (2999, 23, '', 'conversation/corvette_yondalla_neutral_rescue', 's_d0344ca8', 312148, 0),
  (2999, 24, '', 'conversation/corvette_yondalla_neutral_rescue', 's_7952bf9c', 312149, 0),
  (2999, 25, '', 'conversation/corvette_yondalla_neutral_rescue', 's_fd1dd7d9', 312150, 0),
  (2999, 26, '', 'conversation/corvette_yondalla_neutral_rescue', 's_2b741d06', 0, 0),
  (2999, 27, '', 'conversation/corvette_yondalla_neutral_rescue', 's_fdc18de4', 0, 0),
  (2999, 30, '', 'conversation/corvette_yondalla_neutral_rescue', 's_c0031bea', 312151, 0),
  (2999, 35, '', 'conversation/corvette_yondalla_neutral_rescue', 's_562787e1', 312152, 0),
  (2999, 40, '', 'conversation/corvette_yondalla_neutral_rescue', 's_9fe2c46a', 312153, 0),
  (2999, 41, '', 'conversation/corvette_yondalla_neutral_rescue', 's_b5494314', 0, 0),
  (2999, 42, '', 'conversation/corvette_yondalla_neutral_rescue', 's_86991d8f', 0, 0),
  (2999, 44, '', 'conversation/corvette_yondalla_neutral_rescue', 's_c2bb14db', 312154, 0),
  (2999, 45, '', 'conversation/corvette_yondalla_neutral_rescue', 's_b82fdb5a', 312155, 0),
  (2999, 50, '', 'conversation/corvette_yondalla_neutral_rescue', 's_49b0321c', 312156, 0),
  (2999, 51, '', 'conversation/corvette_yondalla_neutral_rescue', 's_54c95fe4', 0, 0),
  (2999, 52, '', 'conversation/corvette_yondalla_neutral_rescue', 's_4d118a1d', 0, 0),
  (2999, 60, '', 'conversation/corvette_yondalla_neutral_rescue', 's_b13f163d', 312157, 0),
  (2999, 61, '', 'conversation/corvette_yondalla_neutral_rescue', 's_7e1ef500', 0, 0),
  (2999, 62, '', 'conversation/corvette_yondalla_neutral_rescue', 's_fe8eb1aa', 0, 0),
  (2999, 65, '', 'conversation/corvette_yondalla_neutral_rescue', 's_7604ad47', 0, 0),
  (2999, 70, '', 'conversation/corvette_yondalla_neutral_rescue', 's_310d2ff3', 0, 0),
  (2999, 80, '', 'conversation/corvette_yondalla_neutral_rescue', 's_14b16106', 0, 0),
  (2999, 81, '', 'conversation/corvette_yondalla_neutral_rescue', 's_14b16106', 0, 0),
  (3000, 1, '', 'conversation/corvette_rebel_pilot', 's_669e781c', 312158, 0),
  (3000, 2, '', 'conversation/corvette_rebel_pilot', 's_e2aa2143', 312159, 0),
  (3000, 3, '', 'conversation/corvette_rebel_pilot', 's_c1674c48', 0, 0),
  (3000, 8, '', 'conversation/corvette_rebel_pilot', 's_29e528c6', 0, 0),
  (3000, 4, '', 'conversation/corvette_rebel_pilot', 's_4816807a', 312160, 0),
  (3000, 5, '', 'conversation/corvette_rebel_pilot', 's_a538ed35', 0, 0),
  (3000, 9, '', 'conversation/corvette_rebel_pilot', 's_52a4b87d', 0, 0),
  (3000, 10, '', 'conversation/corvette_rebel_pilot', 's_35e19d9c', 0, 0),
  (3000, 11, '', 'conversation/corvette_rebel_pilot', 's_7c51b25', 0, 0),
  (3000, 6, '', 'conversation/corvette_rebel_pilot', 's_808bd5e8', 0, 0),
  (3000, 7, '', 'conversation/corvette_rebel_pilot', 's_221a046', 0, 0),
  (3000, 12, '', 'conversation/corvette_rebel_pilot', 's_84d3ed4b', 0, 0),
  (3000, 13, '', 'conversation/corvette_rebel_pilot', 's_e1cf0c03', 0, 0),
  (3001, 1, '', 'conversation/corvette_imperial_pilot', 's_e1b151c2', 312161, 0),
  (3001, 2, '', 'conversation/corvette_imperial_pilot', 's_6cca850b', 312162, 0),
  (3001, 3, '', 'conversation/corvette_imperial_pilot', 's_3fa1e397', 0, 0),
  (3001, 8, '', 'conversation/corvette_imperial_pilot', 's_8bb955f8', 0, 0),
  (3001, 4, '', 'conversation/corvette_imperial_pilot', 's_500c4dc0', 312163, 0),
  (3001, 5, '', 'conversation/corvette_imperial_pilot', 's_37545a64', 0, 0),
  (3001, 9, '', 'conversation/corvette_imperial_pilot', 's_fbc421e2', 0, 0),
  (3001, 10, '', 'conversation/corvette_imperial_pilot', 's_b5aa0f29', 0, 0),
  (3001, 11, '', 'conversation/corvette_imperial_pilot', 's_7c51b25', 0, 0),
  (3001, 6, '', 'conversation/corvette_imperial_pilot', 's_db4a97a9', 0, 0),
  (3001, 7, '', 'conversation/corvette_imperial_pilot', 's_d5421c5c', 0, 0),
  (3001, 12, '', 'conversation/corvette_imperial_pilot', 's_dd163c95', 0, 0),
  (3001, 13, '', 'conversation/corvette_imperial_pilot', 's_4044790f', 0, 0),
  (3002, 1, '', 'conversation/corvette_neutral_pilot', 's_1e10bbe3', 312164, 0),
  (3002, 2, '', 'conversation/corvette_neutral_pilot', 's_fc033618', 312165, 0),
  (3002, 3, '', 'conversation/corvette_neutral_pilot', 's_ba55259a', 0, 0),
  (3002, 8, '', 'conversation/corvette_neutral_pilot', 's_f0008c9b', 0, 0),
  (3002, 4, '', 'conversation/corvette_neutral_pilot', 's_c4c8b476', 312166, 0),
  (3002, 5, '', 'conversation/corvette_neutral_pilot', 's_f2d8c3c4', 0, 0),
  (3002, 9, '', 'conversation/corvette_neutral_pilot', 's_801d58df', 0, 0),
  (3002, 10, '', 'conversation/corvette_neutral_pilot', 's_18d816d4', 0, 0),
  (3002, 11, '', 'conversation/corvette_neutral_pilot', 's_6423c2d5', 0, 0),
  (3003, 1, '', 'conversation/corvette_ian_rebel_rescue_target', 's_7ed61042', 312167, 0),
  (3003, 2, '', 'conversation/corvette_ian_rebel_rescue_target', 's_3764c8de', 0, 0),
  (3003, 3, '', 'conversation/corvette_ian_rebel_rescue_target', 's_4f0f61e', 0, 0),
  (3003, 9, '', 'conversation/corvette_ian_rebel_rescue_target', 's_9447b2d6', 0, 0),
  (3004, 1, '', 'conversation/corvette_bledsoe_imperial_rescue_target', 's_5b99b059', 312168, 0),
  (3004, 2, '', 'conversation/corvette_bledsoe_imperial_rescue_target', 's_715b64d7', 0, 0),
  (3004, 3, '', 'conversation/corvette_bledsoe_imperial_rescue_target', 's_855a26e7', 312169, 0),
  (3004, 4, '', 'conversation/corvette_bledsoe_imperial_rescue_target', 's_2a121860', 0, 0),
  (3004, 5, '', 'conversation/corvette_bledsoe_imperial_rescue_target', 's_86216dc2', 0, 0),
  (3004, 9, '', 'conversation/corvette_bledsoe_imperial_rescue_target', 's_339b706e', 0, 0),
  (3005, 1, '', 'conversation/corvette_vledmo_neutral_rescue_target', 's_c5413576', 312170, 0),
  (3005, 2, '', 'conversation/corvette_vledmo_neutral_rescue_target', 's_3a6b92ce', 0, 0),
  (3005, 3, '', 'conversation/corvette_vledmo_neutral_rescue_target', 's_ecd754dd', 0, 0),
  (3005, 9, '', 'conversation/corvette_vledmo_neutral_rescue_target', 's_46770350', 0, 0),
  (3006, 1, '', 'conversation/corvette_rebel_prisoner', 's_64954a77', 0, 0),
  (3006, 9, '', 'conversation/corvette_rebel_prisoner', 's_4bc31f77', 0, 0),
  (3007, 1, '', 'conversation/corvette_rebel_prisoner_02', 's_fc440e0b', 0, 0),
  (3007, 9, '', 'conversation/corvette_rebel_prisoner_02', 's_ecc17e1', 0, 0),
  (3008, 1, '', 'conversation/corvette_imperial_prisoner', 's_e7ffc2e8', 0, 0),
  (3008, 9, '', 'conversation/corvette_imperial_prisoner', 's_b3de17b8', 0, 0),
  (3009, 1, '', 'conversation/corvette_imperial_prisoner_02', 's_9b0874b1', 0, 0),
  (3009, 9, '', 'conversation/corvette_imperial_prisoner_02', 's_a8dab33a', 0, 0),
  (3010, 1, '', 'conversation/corvette_neutral_prisoner', 's_940601d4', 0, 0),
  (3010, 9, '', 'conversation/corvette_neutral_prisoner', 's_fa08a772', 0, 0),
  (3011, 1, '', 'conversation/corvette_neutral_prisoner_02', 's_941cfab3', 0, 0),
  (3011, 9, '', 'conversation/corvette_neutral_prisoner_02', 's_169c1160', 0, 0);

-- those who stand there already have something to say now
UPDATE persistent_npcs SET family = 13 WHERE id IN (47513085191, 47513084561, 47513084269, 47513075763, 47513078767, 47513078783, 47513077043);

INSERT IGNORE INTO persistent_npc_attributes (npc_id, attribute_id, value, `order`)
  SELECT v.id, a.id, v.value, 0 FROM (
    SELECT 47513085191 AS id, 'base_conversation' AS name, '2991' AS value
    UNION ALL SELECT 47513084561, 'base_conversation', '2992'
    UNION ALL SELECT 47513084269, 'base_conversation', '2993'
    UNION ALL SELECT 47513075763, 'base_conversation', '2994'
    UNION ALL SELECT 47513078767, 'base_conversation', '2997'
    UNION ALL SELECT 47513078783, 'base_conversation', '2998'
    UNION ALL SELECT 47513077043, 'base_conversation', '2999'
  ) v INNER JOIN attributes a ON (a.name = v.name);

-- three jobs for each side, as often as one likes: 1 the papers, 2 the ship, 3 the reward; and what a wrong paper brings
INSERT IGNORE INTO quest_definitions (quest_id, name, repeatable, wait_seconds) VALUES
  (12871, 'corvette_rebel_rescue', 1, 0),
  (12872, 'corvette_rebel_destroy', 1, 0),
  (12873, 'corvette_rebel_assassin', 1, 0),
  (12874, 'corvette_imperial_rescue', 1, 0),
  (12875, 'corvette_imperial_destroy', 1, 0),
  (12876, 'corvette_imperial_assassin', 1, 0),
  (12877, 'corvette_neutral_rescue', 1, 0),
  (12878, 'corvette_neutral_destroy', 1, 0),
  (12879, 'corvette_neutral_assassin', 1, 0),
  (12880, 'corvette_papers_rebel', 1, 0),
  (12881, 'corvette_papers_imperial', 1, 0),
  (12882, 'corvette_papers_neutral', 1, 0);

-- the landspeeder's schematic; the badge is given when one leaves the ship. How much for a wrong paper: our own choice
INSERT IGNORE INTO quest_rewards (quest_id, step, place, kind, what, item_family, item_type, amount, one_of, chosen) VALUES
  (12871, 3, 0, 'item', '', 9, 9931, 1, 0, 0),
  (12872, 3, 0, 'item', '', 9, 9931, 1, 0, 0),
  (12873, 3, 0, 'item', '', 9, 9931, 1, 0, 0),
  (12874, 3, 0, 'item', '', 9, 9931, 1, 0, 0),
  (12875, 3, 0, 'item', '', 9, 9931, 1, 0, 0),
  (12876, 3, 0, 'item', '', 9, 9931, 1, 0, 0),
  (12877, 3, 0, 'item', '', 9, 9931, 1, 0, 0),
  (12878, 3, 0, 'item', '', 9, 9931, 1, 0, 0),
  (12879, 3, 0, 'item', '', 9, 9931, 1, 0, 0),
  (12880, 1, 0, 'faction', 'rebel', 0, 0, 100, 0, 0),
  (12881, 1, 0, 'faction', 'imperial', 0, 0, 100, 0, 0),
  (12882, 1, 0, 'credits', '', 0, 0, 1000, 0, 0);

CREATE TABLE IF NOT EXISTS dungeon_people (
  dungeon VARCHAR(40) NOT NULL,
  place SMALLINT UNSIGNED NOT NULL,
  room SMALLINT UNSIGNED NOT NULL,
  npc_id BIGINT UNSIGNED NOT NULL COMMENT 'non_persistent_npcs.id',
  part VARCHAR(20) NOT NULL DEFAULT '' COMMENT 'what the script knows him by',
  x FLOAT NOT NULL,
  y FLOAT NOT NULL,
  z FLOAT NOT NULL,
  PRIMARY KEY (dungeon, place)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci COMMENT='who is in a dungeon when a group comes in, by the room''s own measure';

-- who stands where: reconstructed
INSERT IGNORE INTO dungeon_people (dungeon, place, room, npc_id, part, x, y, z) VALUES
  ('corvette_neutral', 1, 2, 25617, '', -11.5, 0.0, -0.5),
  ('corvette_neutral', 2, 2, 25618, '', -9.2, 0.0, 0.2),
  ('corvette_neutral', 3, 3, 25617, '', -0.5, 0.0, 16.5),
  ('corvette_neutral', 4, 3, 25618, '', 0.0, 0.0, 18.8),
  ('corvette_neutral', 5, 4, 25617, '', -10.0, 0.0, 15.8),
  ('corvette_neutral', 6, 5, 25618, '', 3.5, 0.0, 18.1),
  ('corvette_neutral', 7, 6, 25617, '', -3.7, 0.0, 41.5),
  ('corvette_neutral', 8, 6, 25618, '', -6.0, 0.0, 40.8),
  ('corvette_neutral', 9, 7, 25618, '', -7.5, 0.0, 50.5),
  ('corvette_neutral', 10, 7, 25619, '', -5.2, 0.0, 51.2),
  ('corvette_neutral', 11, 7, 25617, '', -7.0, 0.0, 52.8),
  ('corvette_neutral', 12, 7, 25618, '', 11.5, 0.0, 55.5),
  ('corvette_neutral', 13, 7, 25617, '', 13.8, 0.0, 56.2),
  ('corvette_neutral', 14, 10, 25618, '', 20.5, 0.0, 12.8),
  ('corvette_neutral', 15, 11, 25617, '', 10.1, 0.0, 2.5),
  ('corvette_neutral', 16, 11, 25618, '', 11.9, 0.0, 0.9),
  ('corvette_neutral', 17, 12, 25618, '', 9.5, 0.0, 16.5),
  ('corvette_neutral', 18, 13, 25619, '', -9.9, 0.0, -13.7),
  ('corvette_neutral', 19, 14, 25618, '', 19.5, 0.0, -17.7),
  ('corvette_neutral', 20, 17, 25619, '', 4.5, 0.0, -28.5),
  ('corvette_neutral', 21, 17, 25618, '', 5.0, 0.0, -26.2),
  ('corvette_neutral', 22, 20, 25619, '', -0.9, 12.0, -21.9),
  ('corvette_neutral', 23, 20, 25618, '', -2.7, 12.0, -20.3),
  ('corvette_neutral', 24, 20, 25619, '', -2.9, 12.0, -1.9),
  ('corvette_neutral', 25, 21, 25620, '', 3.5, 12.0, -5.9),
  ('corvette_neutral', 26, 21, 25621, '', 1.7, 12.0, -4.3),
  ('corvette_neutral', 27, 22, 25629, '', 3.5, 12.0, 6.6),
  ('corvette_neutral', 28, 22, 25629, '', 4.5, 12.0, 8.8),
  ('corvette_neutral', 29, 22, 25626, 'officer', 1.6, 12.0, 11.2),
  ('corvette_neutral', 30, 23, 25620, '', 7.5, 15.0, 35.2),
  ('corvette_neutral', 31, 24, 25628, '', -26.5, -12.0, -59.5),
  ('corvette_neutral', 32, 24, 25628, '', -24.2, -12.0, -58.8),
  ('corvette_neutral', 33, 24, 25621, '', 3.0, 0.0, -36.5),
  ('corvette_neutral', 34, 24, 25620, '', -3.0, 0.0, -36.0),
  ('corvette_neutral', 35, 24, 25629, '', -26.5, -12.0, -40.5),
  ('corvette_neutral', 36, 24, 25629, '', -24.2, -12.0, -39.8),
  ('corvette_neutral', 37, 24, 25628, '', 17.5, -12.0, -58.5),
  ('corvette_neutral', 38, 24, 25628, '', 19.8, -12.0, -57.8),
  ('corvette_neutral', 39, 24, 25629, '', 26.5, -12.0, -40.5),
  ('corvette_neutral', 40, 24, 25629, '', 28.8, -12.0, -39.8),
  ('corvette_neutral', 41, 25, 25628, '', 24.5, -12.0, -26.5),
  ('corvette_neutral', 42, 26, 25628, '', -26.9, -12.0, -29.5),
  ('corvette_neutral', 43, 27, 25621, '', 7.5, -6.7, -38.9),
  ('corvette_neutral', 44, 27, 25620, '', 8.0, -6.7, -36.6),
  ('corvette_neutral', 45, 32, 25618, '', 12.5, -12.0, -4.9),
  ('corvette_neutral', 46, 32, 25619, '', 14.8, -12.0, -4.2),
  ('corvette_neutral', 47, 33, 25618, '', 6.1, -12.0, 3.1),
  ('corvette_neutral', 48, 33, 25619, '', 8.4, -12.0, 3.8),
  ('corvette_neutral', 49, 33, 25621, '', 6.6, -12.0, 5.4),
  ('corvette_neutral', 50, 35, 25620, '', 3.1, -12.0, -23.9),
  ('corvette_neutral', 51, 36, 25621, '', -7.5, -12.0, -25.9),
  ('corvette_neutral', 52, 37, 25618, '', -14.5, -12.0, -3.9),
  ('corvette_neutral', 53, 37, 25619, '', -12.7, -12.0, -5.5),
  ('corvette_neutral', 54, 40, 25620, '', -1.2, -12.0, 51.2),
  ('corvette_neutral', 55, 40, 25621, '', 1.1, -12.0, 51.9),
  ('corvette_neutral', 56, 40, 25622, '', -0.7, -12.0, 53.5),
  ('corvette_neutral', 57, 43, 25620, '', 20.3, -12.0, 56.6),
  ('corvette_neutral', 58, 44, 25621, '', -20.9, -12.0, 55.6),
  ('corvette_neutral', 59, 45, 25623, '', 19.8, -12.0, 66.5),
  ('corvette_neutral', 60, 45, 25622, '', 22.1, -12.0, 67.2),
  ('corvette_neutral', 61, 46, 25623, '', -20.2, -12.0, 66.5),
  ('corvette_neutral', 62, 46, 25622, '', -17.9, -12.0, 67.2),
  ('corvette_neutral', 63, 47, 25628, '', -4.2, -12.0, 70.5),
  ('corvette_neutral', 64, 47, 25628, '', -3.7, -12.0, 72.8),
  ('corvette_neutral', 65, 49, 25629, '', 20.4, -12.0, 51.2),
  ('corvette_neutral', 66, 49, 25629, '', 22.3, -12.0, 53.2),
  ('corvette_neutral', 67, 52, 25623, '', -0.2, -12.0, 82.5),
  ('corvette_neutral', 68, 52, 25622, '', 0.3, -12.0, 84.8),
  ('corvette_neutral', 69, 53, 25623, '', -17.9, -12.0, 113.5),
  ('corvette_neutral', 70, 53, 25622, '', -16.1, -12.0, 111.9),
  ('corvette_neutral', 71, 54, 25623, '', 9.1, -12.0, 118.5),
  ('corvette_neutral', 72, 54, 25622, '', 11.4, -12.0, 119.2),
  ('corvette_neutral', 73, 54, 25623, '', -1.9, -12.0, 117.5),
  ('corvette_neutral', 74, 54, 25622, '', 0.4, -12.0, 118.2),
  ('corvette_neutral', 75, 54, 25624, '', -8.9, -12.0, 119.5),
  ('corvette_neutral', 76, 55, 25625, '', -7.9, -12.0, 132.5),
  ('corvette_neutral', 77, 55, 25624, '', -5.6, -12.0, 133.2),
  ('corvette_neutral', 78, 58, 25623, '', 0.3, -24.0, 88.5),
  ('corvette_neutral', 79, 58, 25622, '', -0.2, -24.0, 86.2),
  ('corvette_neutral', 80, 58, 25628, '', 0.3, -24.0, 107.5),
  ('corvette_neutral', 81, 60, 25625, '', 3.2, -27.0, 76.2),
  ('corvette_neutral', 82, 61, 25623, '', -15.9, 0.0, 111.1),
  ('corvette_neutral', 83, 61, 25622, '', -17.7, 0.0, 112.7),
  ('corvette_neutral', 84, 62, 25624, '', -0.5, 0.0, 126.5),
  ('corvette_neutral', 85, 62, 25625, '', 0.0, 0.0, 128.8),
  ('corvette_neutral', 86, 64, 25624, '', 5.5, 0.0, 127.1),
  ('corvette_neutral', 87, 64, 25625, '', 7.8, 0.0, 127.8),
  ('corvette_neutral', 88, 65, 25626, 'officer', -5.9, 0.0, 128.1),
  ('corvette_neutral', 89, 65, 25624, '', -3.6, 0.0, 128.8),
  ('corvette_neutral', 90, 65, 25625, '', -5.4, 0.0, 130.4),
  ('corvette_neutral', 91, 65, 25624, '', -7.7, 0.0, 129.7),
  ('corvette_neutral', 92, 66, 25625, '', 1.5, 0.0, 148.5),
  ('corvette_neutral', 93, 66, 25624, '', 3.8, 0.0, 149.2),
  ('corvette_neutral', 94, 66, 25627, '', -0.3, 0.0, 150.1),
  ('corvette_rebel', 1, 2, 25630, '', -11.5, 0.0, -0.5),
  ('corvette_rebel', 2, 2, 25630, '', -9.2, 0.0, 0.2),
  ('corvette_rebel', 3, 3, 25630, '', -0.5, 0.0, 16.5),
  ('corvette_rebel', 4, 3, 25630, '', 0.0, 0.0, 18.8),
  ('corvette_rebel', 5, 4, 25630, '', -10.0, 0.0, 15.8),
  ('corvette_rebel', 6, 5, 25630, '', 3.5, 0.0, 18.1),
  ('corvette_rebel', 7, 6, 25630, '', -3.7, 0.0, 41.5),
  ('corvette_rebel', 8, 6, 25630, '', -6.0, 0.0, 40.8),
  ('corvette_rebel', 9, 7, 25631, '', -7.5, 0.0, 50.5),
  ('corvette_rebel', 10, 7, 25631, '', -5.2, 0.0, 51.2),
  ('corvette_rebel', 11, 7, 25630, '', -7.0, 0.0, 52.8),
  ('corvette_rebel', 12, 7, 25630, '', 11.5, 0.0, 55.5),
  ('corvette_rebel', 13, 7, 25630, '', 13.8, 0.0, 56.2),
  ('corvette_rebel', 14, 10, 25630, '', 20.5, 0.0, 12.8),
  ('corvette_rebel', 15, 11, 25630, '', 10.1, 0.0, 2.5),
  ('corvette_rebel', 16, 11, 25631, '', 11.9, 0.0, 0.9),
  ('corvette_rebel', 17, 12, 25630, '', 9.5, 0.0, 16.5),
  ('corvette_rebel', 18, 13, 25631, '', -9.9, 0.0, -13.7),
  ('corvette_rebel', 19, 14, 25631, '', 19.5, 0.0, -17.7),
  ('corvette_rebel', 20, 17, 25631, '', 4.5, 0.0, -28.5),
  ('corvette_rebel', 21, 17, 25631, '', 5.0, 0.0, -26.2),
  ('corvette_rebel', 22, 20, 25631, '', -0.9, 12.0, -21.9),
  ('corvette_rebel', 23, 20, 25631, '', -2.7, 12.0, -20.3),
  ('corvette_rebel', 24, 20, 25631, '', -2.9, 12.0, -1.9),
  ('corvette_rebel', 25, 21, 25632, '', 3.5, 12.0, -5.9),
  ('corvette_rebel', 26, 21, 25631, '', 1.7, 12.0, -4.3),
  ('corvette_rebel', 27, 22, 25638, '', 3.5, 12.0, 6.6),
  ('corvette_rebel', 28, 22, 25638, '', 4.5, 12.0, 8.8),
  ('corvette_rebel', 29, 22, 25635, 'officer', 1.6, 12.0, 11.2),
  ('corvette_rebel', 30, 23, 25632, '', 7.5, 15.0, 35.2),
  ('corvette_rebel', 31, 24, 25637, '', -26.5, -12.0, -59.5),
  ('corvette_rebel', 32, 24, 25637, '', -24.2, -12.0, -58.8),
  ('corvette_rebel', 33, 24, 25631, '', 3.0, 0.0, -36.5),
  ('corvette_rebel', 34, 24, 25632, '', -3.0, 0.0, -36.0),
  ('corvette_rebel', 35, 24, 25638, '', -26.5, -12.0, -40.5),
  ('corvette_rebel', 36, 24, 25638, '', -24.2, -12.0, -39.8),
  ('corvette_rebel', 37, 24, 25637, '', 17.5, -12.0, -58.5),
  ('corvette_rebel', 38, 24, 25637, '', 19.8, -12.0, -57.8),
  ('corvette_rebel', 39, 24, 25638, '', 26.5, -12.0, -40.5),
  ('corvette_rebel', 40, 24, 25638, '', 28.8, -12.0, -39.8),
  ('corvette_rebel', 41, 25, 25637, '', 24.5, -12.0, -26.5),
  ('corvette_rebel', 42, 26, 25637, '', -26.9, -12.0, -29.5),
  ('corvette_rebel', 43, 27, 25631, '', 7.5, -6.7, -38.9),
  ('corvette_rebel', 44, 27, 25632, '', 8.0, -6.7, -36.6),
  ('corvette_rebel', 45, 32, 25631, '', 12.5, -12.0, -4.9),
  ('corvette_rebel', 46, 32, 25631, '', 14.8, -12.0, -4.2),
  ('corvette_rebel', 47, 33, 25631, '', 6.1, -12.0, 3.1),
  ('corvette_rebel', 48, 33, 25631, '', 8.4, -12.0, 3.8),
  ('corvette_rebel', 49, 33, 25631, '', 6.6, -12.0, 5.4),
  ('corvette_rebel', 50, 35, 25632, '', 3.1, -12.0, -23.9),
  ('corvette_rebel', 51, 36, 25631, '', -7.5, -12.0, -25.9),
  ('corvette_rebel', 52, 37, 25631, '', -14.5, -12.0, -3.9),
  ('corvette_rebel', 53, 37, 25631, '', -12.7, -12.0, -5.5),
  ('corvette_rebel', 54, 40, 25632, '', -1.2, -12.0, 51.2),
  ('corvette_rebel', 55, 40, 25631, '', 1.1, -12.0, 51.9),
  ('corvette_rebel', 56, 40, 25633, '', -0.7, -12.0, 53.5),
  ('corvette_rebel', 57, 43, 25632, '', 20.3, -12.0, 56.6),
  ('corvette_rebel', 58, 44, 25631, '', -20.9, -12.0, 55.6),
  ('corvette_rebel', 59, 45, 25633, '', 19.8, -12.0, 66.5),
  ('corvette_rebel', 60, 45, 25633, '', 22.1, -12.0, 67.2),
  ('corvette_rebel', 61, 46, 25633, '', -20.2, -12.0, 66.5),
  ('corvette_rebel', 62, 46, 25633, '', -17.9, -12.0, 67.2),
  ('corvette_rebel', 63, 47, 25637, '', -4.2, -12.0, 70.5),
  ('corvette_rebel', 64, 47, 25637, '', -3.7, -12.0, 72.8),
  ('corvette_rebel', 65, 49, 25638, '', 20.4, -12.0, 51.2),
  ('corvette_rebel', 66, 49, 25638, '', 22.3, -12.0, 53.2),
  ('corvette_rebel', 67, 52, 25633, '', -0.2, -12.0, 82.5),
  ('corvette_rebel', 68, 52, 25633, '', 0.3, -12.0, 84.8),
  ('corvette_rebel', 69, 53, 25633, '', -17.9, -12.0, 113.5),
  ('corvette_rebel', 70, 53, 25633, '', -16.1, -12.0, 111.9),
  ('corvette_rebel', 71, 54, 25633, '', 9.1, -12.0, 118.5),
  ('corvette_rebel', 72, 54, 25633, '', 11.4, -12.0, 119.2),
  ('corvette_rebel', 73, 54, 25633, '', -1.9, -12.0, 117.5),
  ('corvette_rebel', 74, 54, 25633, '', 0.4, -12.0, 118.2),
  ('corvette_rebel', 75, 54, 25634, '', -8.9, -12.0, 119.5),
  ('corvette_rebel', 76, 55, 25634, '', -7.9, -12.0, 132.5),
  ('corvette_rebel', 77, 55, 25634, '', -5.6, -12.0, 133.2),
  ('corvette_rebel', 78, 58, 25633, '', 0.3, -24.0, 88.5),
  ('corvette_rebel', 79, 58, 25633, '', -0.2, -24.0, 86.2),
  ('corvette_rebel', 80, 58, 25637, '', 0.3, -24.0, 107.5),
  ('corvette_rebel', 81, 60, 25634, '', 3.2, -27.0, 76.2),
  ('corvette_rebel', 82, 61, 25633, '', -15.9, 0.0, 111.1),
  ('corvette_rebel', 83, 61, 25633, '', -17.7, 0.0, 112.7),
  ('corvette_rebel', 84, 62, 25634, '', -0.5, 0.0, 126.5),
  ('corvette_rebel', 85, 62, 25634, '', 0.0, 0.0, 128.8),
  ('corvette_rebel', 86, 64, 25634, '', 5.5, 0.0, 127.1),
  ('corvette_rebel', 87, 64, 25634, '', 7.8, 0.0, 127.8),
  ('corvette_rebel', 88, 65, 25635, 'officer', -5.9, 0.0, 128.1),
  ('corvette_rebel', 89, 65, 25634, '', -3.6, 0.0, 128.8),
  ('corvette_rebel', 90, 65, 25634, '', -5.4, 0.0, 130.4),
  ('corvette_rebel', 91, 65, 25634, '', -7.7, 0.0, 129.7),
  ('corvette_rebel', 92, 66, 25634, '', 1.5, 0.0, 148.5),
  ('corvette_rebel', 93, 66, 25634, '', 3.8, 0.0, 149.2),
  ('corvette_rebel', 94, 66, 25636, '', -0.3, 0.0, 150.1),
  ('corvette_imperial', 1, 2, 25639, '', -11.5, 0.0, -0.5),
  ('corvette_imperial', 2, 2, 25640, '', -9.2, 0.0, 0.2),
  ('corvette_imperial', 3, 3, 25639, '', -0.5, 0.0, 16.5),
  ('corvette_imperial', 4, 3, 25640, '', 0.0, 0.0, 18.8),
  ('corvette_imperial', 5, 4, 25639, '', -10.0, 0.0, 15.8),
  ('corvette_imperial', 6, 5, 25640, '', 3.5, 0.0, 18.1),
  ('corvette_imperial', 7, 6, 25639, '', -3.7, 0.0, 41.5),
  ('corvette_imperial', 8, 6, 25640, '', -6.0, 0.0, 40.8),
  ('corvette_imperial', 9, 7, 25640, '', -7.5, 0.0, 50.5),
  ('corvette_imperial', 10, 7, 25641, '', -5.2, 0.0, 51.2),
  ('corvette_imperial', 11, 7, 25639, '', -7.0, 0.0, 52.8),
  ('corvette_imperial', 12, 7, 25640, '', 11.5, 0.0, 55.5),
  ('corvette_imperial', 13, 7, 25639, '', 13.8, 0.0, 56.2),
  ('corvette_imperial', 14, 10, 25640, '', 20.5, 0.0, 12.8),
  ('corvette_imperial', 15, 11, 25639, '', 10.1, 0.0, 2.5),
  ('corvette_imperial', 16, 11, 25640, '', 11.9, 0.0, 0.9),
  ('corvette_imperial', 17, 12, 25640, '', 9.5, 0.0, 16.5),
  ('corvette_imperial', 18, 13, 25641, '', -9.9, 0.0, -13.7),
  ('corvette_imperial', 19, 14, 25640, '', 19.5, 0.0, -17.7),
  ('corvette_imperial', 20, 17, 25641, '', 4.5, 0.0, -28.5),
  ('corvette_imperial', 21, 17, 25640, '', 5.0, 0.0, -26.2),
  ('corvette_imperial', 22, 20, 25641, '', -0.9, 12.0, -21.9),
  ('corvette_imperial', 23, 20, 25640, '', -2.7, 12.0, -20.3),
  ('corvette_imperial', 24, 20, 25641, '', -2.9, 12.0, -1.9),
  ('corvette_imperial', 25, 21, 25642, '', 3.5, 12.0, -5.9),
  ('corvette_imperial', 26, 21, 25643, '', 1.7, 12.0, -4.3),
  ('corvette_imperial', 27, 22, 25650, '', 3.5, 12.0, 6.6),
  ('corvette_imperial', 28, 22, 25650, '', 4.5, 12.0, 8.8),
  ('corvette_imperial', 29, 22, 25646, 'officer', 1.6, 12.0, 11.2),
  ('corvette_imperial', 30, 23, 25648, '', 7.5, 15.0, 35.2),
  ('corvette_imperial', 31, 24, 25649, '', -26.5, -12.0, -59.5),
  ('corvette_imperial', 32, 24, 25649, '', -24.2, -12.0, -58.8),
  ('corvette_imperial', 33, 24, 25642, '', 3.0, 0.0, -36.5),
  ('corvette_imperial', 34, 24, 25643, '', -3.0, 0.0, -36.0),
  ('corvette_imperial', 35, 24, 25650, '', -26.5, -12.0, -40.5),
  ('corvette_imperial', 36, 24, 25650, '', -24.2, -12.0, -39.8),
  ('corvette_imperial', 37, 24, 25649, '', 17.5, -12.0, -58.5),
  ('corvette_imperial', 38, 24, 25649, '', 19.8, -12.0, -57.8),
  ('corvette_imperial', 39, 24, 25650, '', 26.5, -12.0, -40.5),
  ('corvette_imperial', 40, 24, 25650, '', 28.8, -12.0, -39.8),
  ('corvette_imperial', 41, 25, 25649, '', 24.5, -12.0, -26.5),
  ('corvette_imperial', 42, 26, 25649, '', -26.9, -12.0, -29.5),
  ('corvette_imperial', 43, 27, 25648, '', 7.5, -6.7, -38.9),
  ('corvette_imperial', 44, 27, 25642, '', 8.0, -6.7, -36.6),
  ('corvette_imperial', 45, 32, 25640, '', 12.5, -12.0, -4.9),
  ('corvette_imperial', 46, 32, 25641, '', 14.8, -12.0, -4.2),
  ('corvette_imperial', 47, 33, 25640, '', 6.1, -12.0, 3.1),
  ('corvette_imperial', 48, 33, 25641, '', 8.4, -12.0, 3.8),
  ('corvette_imperial', 49, 33, 25643, '', 6.6, -12.0, 5.4),
  ('corvette_imperial', 50, 35, 25648, '', 3.1, -12.0, -23.9),
  ('corvette_imperial', 51, 36, 25642, '', -7.5, -12.0, -25.9),
  ('corvette_imperial', 52, 37, 25640, '', -14.5, -12.0, -3.9),
  ('corvette_imperial', 53, 37, 25641, '', -12.7, -12.0, -5.5),
  ('corvette_imperial', 54, 40, 25643, '', -1.2, -12.0, 51.2),
  ('corvette_imperial', 55, 40, 25648, '', 1.1, -12.0, 51.9),
  ('corvette_imperial', 56, 40, 25644, '', -0.7, -12.0, 53.5),
  ('corvette_imperial', 57, 43, 25642, '', 20.3, -12.0, 56.6),
  ('corvette_imperial', 58, 44, 25643, '', -20.9, -12.0, 55.6),
  ('corvette_imperial', 59, 45, 25644, '', 19.8, -12.0, 66.5),
  ('corvette_imperial', 60, 45, 25644, '', 22.1, -12.0, 67.2),
  ('corvette_imperial', 61, 46, 25644, '', -20.2, -12.0, 66.5),
  ('corvette_imperial', 62, 46, 25644, '', -17.9, -12.0, 67.2),
  ('corvette_imperial', 63, 47, 25649, '', -4.2, -12.0, 70.5),
  ('corvette_imperial', 64, 47, 25649, '', -3.7, -12.0, 72.8),
  ('corvette_imperial', 65, 49, 25650, '', 20.4, -12.0, 51.2),
  ('corvette_imperial', 66, 49, 25650, '', 22.3, -12.0, 53.2),
  ('corvette_imperial', 67, 52, 25644, '', -0.2, -12.0, 82.5),
  ('corvette_imperial', 68, 52, 25644, '', 0.3, -12.0, 84.8),
  ('corvette_imperial', 69, 53, 25644, '', -17.9, -12.0, 113.5),
  ('corvette_imperial', 70, 53, 25644, '', -16.1, -12.0, 111.9),
  ('corvette_imperial', 71, 54, 25644, '', 9.1, -12.0, 118.5),
  ('corvette_imperial', 72, 54, 25644, '', 11.4, -12.0, 119.2),
  ('corvette_imperial', 73, 54, 25644, '', -1.9, -12.0, 117.5),
  ('corvette_imperial', 74, 54, 25644, '', 0.4, -12.0, 118.2),
  ('corvette_imperial', 75, 54, 25645, '', -8.9, -12.0, 119.5),
  ('corvette_imperial', 76, 55, 25645, '', -7.9, -12.0, 132.5),
  ('corvette_imperial', 77, 55, 25645, '', -5.6, -12.0, 133.2),
  ('corvette_imperial', 78, 58, 25644, '', 0.3, -24.0, 88.5),
  ('corvette_imperial', 79, 58, 25644, '', -0.2, -24.0, 86.2),
  ('corvette_imperial', 80, 58, 25649, '', 0.3, -24.0, 107.5),
  ('corvette_imperial', 81, 60, 25645, '', 3.2, -27.0, 76.2),
  ('corvette_imperial', 82, 61, 25644, '', -15.9, 0.0, 111.1),
  ('corvette_imperial', 83, 61, 25644, '', -17.7, 0.0, 112.7),
  ('corvette_imperial', 84, 62, 25645, '', -0.5, 0.0, 126.5),
  ('corvette_imperial', 85, 62, 25645, '', 0.0, 0.0, 128.8),
  ('corvette_imperial', 86, 64, 25645, '', 5.5, 0.0, 127.1),
  ('corvette_imperial', 87, 64, 25645, '', 7.8, 0.0, 127.8),
  ('corvette_imperial', 88, 65, 25646, 'officer', -5.9, 0.0, 128.1),
  ('corvette_imperial', 89, 65, 25645, '', -3.6, 0.0, 128.8),
  ('corvette_imperial', 90, 65, 25645, '', -5.4, 0.0, 130.4),
  ('corvette_imperial', 91, 65, 25645, '', -7.7, 0.0, 129.7),
  ('corvette_imperial', 92, 66, 25645, '', 1.5, 0.0, 148.5),
  ('corvette_imperial', 93, 66, 25645, '', 3.8, 0.0, 149.2),
  ('corvette_imperial', 94, 66, 25647, '', -0.3, 0.0, 150.1);

INSERT INTO config_zone_scripts (planet_id, file, priority)
  SELECT 0, 'script/quests/corvette/corvette.cs', 0 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM config_zone_scripts WHERE planet_id = 0 AND file = 'script/quests/corvette/corvette.cs');

INSERT INTO config_zone_scripts (planet_id, file, priority)
  SELECT 1, 'script/quests/corvette/corvette.cs', 0 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM config_zone_scripts WHERE planet_id = 1 AND file = 'script/quests/corvette/corvette.cs');

INSERT INTO config_zone_scripts (planet_id, file, priority)
  SELECT 2, 'script/quests/corvette/corvette.cs', 0 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM config_zone_scripts WHERE planet_id = 2 AND file = 'script/quests/corvette/corvette.cs');

INSERT INTO config_zone_scripts (planet_id, file, priority)
  SELECT 3, 'script/quests/corvette/corvette.cs', 0 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM config_zone_scripts WHERE planet_id = 3 AND file = 'script/quests/corvette/corvette.cs');

INSERT INTO config_zone_scripts (planet_id, file, priority)
  SELECT 4, 'script/quests/corvette/corvette.cs', 0 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM config_zone_scripts WHERE planet_id = 4 AND file = 'script/quests/corvette/corvette.cs');

INSERT INTO config_zone_scripts (planet_id, file, priority)
  SELECT 5, 'script/quests/corvette/corvette.cs', 0 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM config_zone_scripts WHERE planet_id = 5 AND file = 'script/quests/corvette/corvette.cs');

INSERT INTO config_zone_scripts (planet_id, file, priority)
  SELECT 6, 'script/quests/corvette/corvette.cs', 0 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM config_zone_scripts WHERE planet_id = 6 AND file = 'script/quests/corvette/corvette.cs');

INSERT INTO config_zone_scripts (planet_id, file, priority)
  SELECT 7, 'script/quests/corvette/corvette.cs', 0 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM config_zone_scripts WHERE planet_id = 7 AND file = 'script/quests/corvette/corvette.cs');

INSERT INTO config_zone_scripts (planet_id, file, priority)
  SELECT 8, 'script/quests/corvette/corvette.cs', 0 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM config_zone_scripts WHERE planet_id = 8 AND file = 'script/quests/corvette/corvette.cs');

INSERT INTO config_zone_scripts (planet_id, file, priority)
  SELECT 9, 'script/quests/corvette/corvette.cs', 0 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM config_zone_scripts WHERE planet_id = 9 AND file = 'script/quests/corvette/corvette.cs');

INSERT INTO config_zone_scripts (planet_id, file, priority)
  SELECT 31, 'script/quests/corvette/corvette.cs', 0 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM config_zone_scripts WHERE planet_id = 31 AND file = 'script/quests/corvette/corvette.cs');

