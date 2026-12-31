-- The Geonosian laboratory on Yavin IV (docs/GEONOSIAN_LAB.md), written by tools/reference/laboratory_sql.py: edit that, not this. What its people say
-- (keys of the client's texts), its keys and relics, who is in its rooms and what they carry. data/script/quests/laboratory does the rest.
--
-- Needs migrations 230, 240, 243, 367 and 375. Safe to run twice; without it the laboratory is empty but for the acklay, and stands open.
USE swganh;

-- who is there
INSERT IGNORE INTO non_persistent_npcs (id, family, species_id, loot_group_id, type, stf_variable_id, stf_file_id, level, faction, posture, moodID, state, scale) VALUES
  (25351, 8, 1, 1, 'object/mobile/shared_warren_insane_comp_sci.iff', 'geonosian_scientist_human_female', 'mob/creature_names', 1, 1, 0, 0, 0, 1),
  (25352, 8, 1, 1, 'object/mobile/shared_dressed_geonosian_commoner_02.iff', 'geonosian_tech_assistant', 'mob/creature_names', 1, 1, 0, 0, 0, 1),
  (25353, 8, 1, 1, 'object/mobile/shared_dressed_geonosian_commoner_01.iff', 'geonosian_worker', 'mob/creature_names', 1, 1, 0, 0, 0, 1),
  (25354, 8, 1, 1, 'object/mobile/shared_dressed_geonosian_scientist_02.iff', 'geonosian_tech_assistant', 'mob/creature_names', 1, 1, 0, 0, 0, 1),
  (25355, 8, 1, 1, 'object/mobile/shared_dressed_geonosian_commoner_01.iff', 'geonosian_tech_assistant', 'mob/creature_names', 1, 1, 0, 0, 0, 1),
  (25356, 8, 1, 1, 'object/mobile/shared_dressed_doctor_trainer_human_female_01.iff', 'geonosian_scientist_human_female', 'mob/creature_names', 1, 1, 0, 0, 0, 1),
  (25357, 8, 1, 1, 'object/mobile/shared_warren_scientist_s01.iff', 'geonosian_scientist_human_female', 'mob/creature_names', 1, 1, 0, 0, 0, 1),
  (25358, 8, 1, 1, 'object/mobile/shared_warren_research_scientist.iff', 'geonosian_scientist_human_female', 'mob/creature_names', 1, 1, 0, 0, 0, 1),
  (25359, 8, 1, 1, 'object/mobile/shared_warren_scientist_s02.iff', 'geonosian_scientist_human_female', 'mob/creature_names', 1, 1, 0, 0, 0, 1),
  (25360, 8, 1, 1, 'object/mobile/shared_dressed_geonosian_scientist_01.iff', 'geonosian_scientist', 'mob/creature_names', 1, 1, 0, 0, 0, 1),
  (25361, 8, 1, 1, 'object/mobile/shared_dressed_geonosian_commoner_02.iff', 'geonosian_worker', 'mob/creature_names', 1, 1, 0, 0, 0, 1),
  (25362, 8, 1, 1, 'object/mobile/shared_warren_scientist_s01.iff', 'geonosian_scientist_human_female', 'mob/creature_names', 1, 1, 0, 0, 0, 1),
  (25363, 8, 1, 1, 'object/mobile/shared_dressed_imperial_officer_m.iff', 'commoner', 'mob/creature_names', 1, 1, 0, 0, 0, 1),
  (25364, 8, 1, 1, 'object/mobile/shared_dressed_commoner_naboo_human_female_01.iff', 'commoner', 'mob/creature_names', 1, 1, 0, 0, 0, 1),
  (25365, 8, 1, 1, 'object/mobile/shared_dressed_commoner_old_human_male_01.iff', 'miner', 'mob/creature_names', 1, 1, 0, 0, 0, 1),
  (25366, 7, 1, 1, 'object/tangible/newbie_tutorial/shared_debris.iff', 'newbie_tutorial_debris', 'container_name', 1, 1, 0, 0, 0, 1),
  (25367, 7, 1, 1, 'object/tangible/newbie_tutorial/shared_debris.iff', 'newbie_tutorial_debris', 'container_name', 1, 1, 0, 0, 0, 1),
  (25368, 8, 1, 1, 'object/mobile/shared_dressed_geonosian_warrior_01.iff', 'geonosian_crazed_guard', 'mob/creature_names', 60, 1, 0, 0, 0, 1),
  (25369, 8, 1, 1, 'object/mobile/shared_dressed_geonosian_warrior_02.iff', 'geonosian_crazed_guard', 'mob/creature_names', 60, 1, 0, 0, 0, 1),
  (25370, 8, 1, 1, 'object/mobile/shared_dressed_geonosian_warrior_03.iff', 'geonosian_crazed_guard', 'mob/creature_names', 60, 1, 0, 0, 0, 1),
  (25371, 8, 1, 1, 'object/mobile/shared_dressed_mercenary_strong_hum_m.iff', 'geonosian_human_security_force', 'mob/creature_names', 66, 1, 0, 0, 0, 1),
  (25372, 8, 1, 1, 'object/mobile/shared_dressed_mercenary_strong_hum_f.iff', 'geonosian_human_security_force', 'mob/creature_names', 66, 1, 0, 0, 0, 1),
  (25373, 8, 1, 1, 'object/mobile/shared_dressed_mercenary_strong_tran_m.iff', 'geonosian_human_security_force', 'mob/creature_names', 66, 1, 0, 0, 0, 1),
  (25374, 8, 1, 1, 'object/mobile/shared_dressed_geonosian_scientist_01.iff', 'geonosian_scientist', 'mob/creature_names', 48, 1, 0, 0, 0, 1),
  (25375, 8, 1, 1, 'object/mobile/shared_dressed_geonosian_scientist_02.iff', 'geonosian_scientist', 'mob/creature_names', 48, 1, 0, 0, 0, 1),
  (25376, 8, 1, 1, 'object/mobile/shared_dressed_geonosian_commoner_01.iff', 'geonosian_tech_assistant', 'mob/creature_names', 48, 1, 0, 0, 0, 1),
  (25377, 8, 1, 1, 'object/mobile/shared_dressed_geonosian_commoner_02.iff', 'geonosian_tech_assistant', 'mob/creature_names', 48, 1, 0, 0, 0, 1),
  (25378, 8, 1, 1, 'object/mobile/shared_dressed_imperial_officer_m.iff', 'geonosian_imperial_observer', 'mob/creature_names', 53, 1, 0, 0, 0, 1),
  (25379, 8, 1, 1, 'object/mobile/shared_droideka.iff', 'geonosian_droideka_crazed', 'mob/creature_names', 86, 1, 0, 0, 0, 1),
  (25380, 8, 1, 1, 'object/mobile/shared_probot.iff', 'geonosian_security_probot', 'mob/creature_names', 60, 1, 0, 0, 0, 1),
  (25381, 8, 1, 1, 'object/mobile/shared_kwi_hue.iff', 'geonosian_enhanced_kwi', 'mob/creature_names', 106, 1, 0, 0, 0, 1),
  (25382, 8, 1, 1, 'object/mobile/shared_gaping_spider_hue.iff', 'geonosian_gaping_spider_fire', 'mob/creature_names', 108, 1, 0, 0, 0, 1),
  (25383, 8, 1, 1, 'object/mobile/shared_kliknik_hue.iff', 'geonosian_kliknik_force_weak', 'mob/creature_names', 94, 1, 0, 0, 0, 1),
  (25384, 8, 1, 1, 'object/mobile/shared_kliknik_hue.iff', 'geonosian_kliknik_force_strong', 'mob/creature_names', 109, 1, 0, 0, 0, 1);

INSERT IGNORE INTO non_persistent_npc_attributes (npc_id, attribute_id, value, `order`)
  SELECT v.id, a.id, v.value, 0 FROM (
    SELECT 25351 AS id, 'creature_health' AS name, '3000' AS value
    UNION ALL SELECT 25351, 'creature_action', '3000'
    UNION ALL SELECT 25351, 'creature_mind', '3000'
    UNION ALL SELECT 25351, 'creature_constitution', '3000'
    UNION ALL SELECT 25351, 'creature_focus', '3000'
    UNION ALL SELECT 25351, 'creature_quickness', '3000'
    UNION ALL SELECT 25351, 'creature_stamina', '3000'
    UNION ALL SELECT 25351, 'creature_strength', '3000'
    UNION ALL SELECT 25351, 'creature_willpower', '3000'
    UNION ALL SELECT 25351, 'creature_ham_min', '3000'
    UNION ALL SELECT 25351, 'creature_ham_max', '3000'
    UNION ALL SELECT 25351, 'creature_is_roaming', '0'
    UNION ALL SELECT 25351, 'creature_is_aggressive', '0'
    UNION ALL SELECT 25351, 'base_conversation', '2921'
    UNION ALL SELECT 25352, 'creature_health', '3000'
    UNION ALL SELECT 25352, 'creature_action', '3000'
    UNION ALL SELECT 25352, 'creature_mind', '3000'
    UNION ALL SELECT 25352, 'creature_constitution', '3000'
    UNION ALL SELECT 25352, 'creature_focus', '3000'
    UNION ALL SELECT 25352, 'creature_quickness', '3000'
    UNION ALL SELECT 25352, 'creature_stamina', '3000'
    UNION ALL SELECT 25352, 'creature_strength', '3000'
    UNION ALL SELECT 25352, 'creature_willpower', '3000'
    UNION ALL SELECT 25352, 'creature_ham_min', '3000'
    UNION ALL SELECT 25352, 'creature_ham_max', '3000'
    UNION ALL SELECT 25352, 'creature_is_roaming', '0'
    UNION ALL SELECT 25352, 'creature_is_aggressive', '0'
    UNION ALL SELECT 25352, 'base_conversation', '2922'
    UNION ALL SELECT 25353, 'creature_health', '3000'
    UNION ALL SELECT 25353, 'creature_action', '3000'
    UNION ALL SELECT 25353, 'creature_mind', '3000'
    UNION ALL SELECT 25353, 'creature_constitution', '3000'
    UNION ALL SELECT 25353, 'creature_focus', '3000'
    UNION ALL SELECT 25353, 'creature_quickness', '3000'
    UNION ALL SELECT 25353, 'creature_stamina', '3000'
    UNION ALL SELECT 25353, 'creature_strength', '3000'
    UNION ALL SELECT 25353, 'creature_willpower', '3000'
    UNION ALL SELECT 25353, 'creature_ham_min', '3000'
    UNION ALL SELECT 25353, 'creature_ham_max', '3000'
    UNION ALL SELECT 25353, 'creature_is_roaming', '0'
    UNION ALL SELECT 25353, 'creature_is_aggressive', '0'
    UNION ALL SELECT 25353, 'base_conversation', '2923'
    UNION ALL SELECT 25354, 'creature_health', '3000'
    UNION ALL SELECT 25354, 'creature_action', '3000'
    UNION ALL SELECT 25354, 'creature_mind', '3000'
    UNION ALL SELECT 25354, 'creature_constitution', '3000'
    UNION ALL SELECT 25354, 'creature_focus', '3000'
    UNION ALL SELECT 25354, 'creature_quickness', '3000'
    UNION ALL SELECT 25354, 'creature_stamina', '3000'
    UNION ALL SELECT 25354, 'creature_strength', '3000'
    UNION ALL SELECT 25354, 'creature_willpower', '3000'
    UNION ALL SELECT 25354, 'creature_ham_min', '3000'
    UNION ALL SELECT 25354, 'creature_ham_max', '3000'
    UNION ALL SELECT 25354, 'creature_is_roaming', '0'
    UNION ALL SELECT 25354, 'creature_is_aggressive', '0'
    UNION ALL SELECT 25354, 'base_conversation', '2924'
    UNION ALL SELECT 25355, 'creature_health', '3000'
    UNION ALL SELECT 25355, 'creature_action', '3000'
    UNION ALL SELECT 25355, 'creature_mind', '3000'
    UNION ALL SELECT 25355, 'creature_constitution', '3000'
    UNION ALL SELECT 25355, 'creature_focus', '3000'
    UNION ALL SELECT 25355, 'creature_quickness', '3000'
    UNION ALL SELECT 25355, 'creature_stamina', '3000'
    UNION ALL SELECT 25355, 'creature_strength', '3000'
    UNION ALL SELECT 25355, 'creature_willpower', '3000'
    UNION ALL SELECT 25355, 'creature_ham_min', '3000'
    UNION ALL SELECT 25355, 'creature_ham_max', '3000'
    UNION ALL SELECT 25355, 'creature_is_roaming', '0'
    UNION ALL SELECT 25355, 'creature_is_aggressive', '0'
    UNION ALL SELECT 25355, 'base_conversation', '2925'
    UNION ALL SELECT 25356, 'creature_health', '3000'
    UNION ALL SELECT 25356, 'creature_action', '3000'
    UNION ALL SELECT 25356, 'creature_mind', '3000'
    UNION ALL SELECT 25356, 'creature_constitution', '3000'
    UNION ALL SELECT 25356, 'creature_focus', '3000'
    UNION ALL SELECT 25356, 'creature_quickness', '3000'
    UNION ALL SELECT 25356, 'creature_stamina', '3000'
    UNION ALL SELECT 25356, 'creature_strength', '3000'
    UNION ALL SELECT 25356, 'creature_willpower', '3000'
    UNION ALL SELECT 25356, 'creature_ham_min', '3000'
    UNION ALL SELECT 25356, 'creature_ham_max', '3000'
    UNION ALL SELECT 25356, 'creature_is_roaming', '0'
    UNION ALL SELECT 25356, 'creature_is_aggressive', '0'
    UNION ALL SELECT 25356, 'base_conversation', '2926'
    UNION ALL SELECT 25357, 'creature_health', '3000'
    UNION ALL SELECT 25357, 'creature_action', '3000'
    UNION ALL SELECT 25357, 'creature_mind', '3000'
    UNION ALL SELECT 25357, 'creature_constitution', '3000'
    UNION ALL SELECT 25357, 'creature_focus', '3000'
    UNION ALL SELECT 25357, 'creature_quickness', '3000'
    UNION ALL SELECT 25357, 'creature_stamina', '3000'
    UNION ALL SELECT 25357, 'creature_strength', '3000'
    UNION ALL SELECT 25357, 'creature_willpower', '3000'
    UNION ALL SELECT 25357, 'creature_ham_min', '3000'
    UNION ALL SELECT 25357, 'creature_ham_max', '3000'
    UNION ALL SELECT 25357, 'creature_is_roaming', '0'
    UNION ALL SELECT 25357, 'creature_is_aggressive', '0'
    UNION ALL SELECT 25357, 'base_conversation', '2927'
    UNION ALL SELECT 25358, 'creature_health', '3000'
    UNION ALL SELECT 25358, 'creature_action', '3000'
    UNION ALL SELECT 25358, 'creature_mind', '3000'
    UNION ALL SELECT 25358, 'creature_constitution', '3000'
    UNION ALL SELECT 25358, 'creature_focus', '3000'
    UNION ALL SELECT 25358, 'creature_quickness', '3000'
    UNION ALL SELECT 25358, 'creature_stamina', '3000'
    UNION ALL SELECT 25358, 'creature_strength', '3000'
    UNION ALL SELECT 25358, 'creature_willpower', '3000'
    UNION ALL SELECT 25358, 'creature_ham_min', '3000'
    UNION ALL SELECT 25358, 'creature_ham_max', '3000'
    UNION ALL SELECT 25358, 'creature_is_roaming', '0'
    UNION ALL SELECT 25358, 'creature_is_aggressive', '0'
    UNION ALL SELECT 25358, 'base_conversation', '2928'
    UNION ALL SELECT 25359, 'creature_health', '3000'
    UNION ALL SELECT 25359, 'creature_action', '3000'
    UNION ALL SELECT 25359, 'creature_mind', '3000'
    UNION ALL SELECT 25359, 'creature_constitution', '3000'
    UNION ALL SELECT 25359, 'creature_focus', '3000'
    UNION ALL SELECT 25359, 'creature_quickness', '3000'
    UNION ALL SELECT 25359, 'creature_stamina', '3000'
    UNION ALL SELECT 25359, 'creature_strength', '3000'
    UNION ALL SELECT 25359, 'creature_willpower', '3000'
    UNION ALL SELECT 25359, 'creature_ham_min', '3000'
    UNION ALL SELECT 25359, 'creature_ham_max', '3000'
    UNION ALL SELECT 25359, 'creature_is_roaming', '0'
    UNION ALL SELECT 25359, 'creature_is_aggressive', '0'
    UNION ALL SELECT 25359, 'base_conversation', '2929'
    UNION ALL SELECT 25360, 'creature_health', '3000'
    UNION ALL SELECT 25360, 'creature_action', '3000'
    UNION ALL SELECT 25360, 'creature_mind', '3000'
    UNION ALL SELECT 25360, 'creature_constitution', '3000'
    UNION ALL SELECT 25360, 'creature_focus', '3000'
    UNION ALL SELECT 25360, 'creature_quickness', '3000'
    UNION ALL SELECT 25360, 'creature_stamina', '3000'
    UNION ALL SELECT 25360, 'creature_strength', '3000'
    UNION ALL SELECT 25360, 'creature_willpower', '3000'
    UNION ALL SELECT 25360, 'creature_ham_min', '3000'
    UNION ALL SELECT 25360, 'creature_ham_max', '3000'
    UNION ALL SELECT 25360, 'creature_is_roaming', '0'
    UNION ALL SELECT 25360, 'creature_is_aggressive', '0'
    UNION ALL SELECT 25360, 'base_conversation', '2930'
    UNION ALL SELECT 25361, 'creature_health', '3000'
    UNION ALL SELECT 25361, 'creature_action', '3000'
    UNION ALL SELECT 25361, 'creature_mind', '3000'
    UNION ALL SELECT 25361, 'creature_constitution', '3000'
    UNION ALL SELECT 25361, 'creature_focus', '3000'
    UNION ALL SELECT 25361, 'creature_quickness', '3000'
    UNION ALL SELECT 25361, 'creature_stamina', '3000'
    UNION ALL SELECT 25361, 'creature_strength', '3000'
    UNION ALL SELECT 25361, 'creature_willpower', '3000'
    UNION ALL SELECT 25361, 'creature_ham_min', '3000'
    UNION ALL SELECT 25361, 'creature_ham_max', '3000'
    UNION ALL SELECT 25361, 'creature_is_roaming', '0'
    UNION ALL SELECT 25361, 'creature_is_aggressive', '0'
    UNION ALL SELECT 25362, 'creature_health', '3000'
    UNION ALL SELECT 25362, 'creature_action', '3000'
    UNION ALL SELECT 25362, 'creature_mind', '3000'
    UNION ALL SELECT 25362, 'creature_constitution', '3000'
    UNION ALL SELECT 25362, 'creature_focus', '3000'
    UNION ALL SELECT 25362, 'creature_quickness', '3000'
    UNION ALL SELECT 25362, 'creature_stamina', '3000'
    UNION ALL SELECT 25362, 'creature_strength', '3000'
    UNION ALL SELECT 25362, 'creature_willpower', '3000'
    UNION ALL SELECT 25362, 'creature_ham_min', '3000'
    UNION ALL SELECT 25362, 'creature_ham_max', '3000'
    UNION ALL SELECT 25362, 'creature_is_roaming', '0'
    UNION ALL SELECT 25362, 'creature_is_aggressive', '0'
    UNION ALL SELECT 25363, 'creature_health', '3000'
    UNION ALL SELECT 25363, 'creature_action', '3000'
    UNION ALL SELECT 25363, 'creature_mind', '3000'
    UNION ALL SELECT 25363, 'creature_constitution', '3000'
    UNION ALL SELECT 25363, 'creature_focus', '3000'
    UNION ALL SELECT 25363, 'creature_quickness', '3000'
    UNION ALL SELECT 25363, 'creature_stamina', '3000'
    UNION ALL SELECT 25363, 'creature_strength', '3000'
    UNION ALL SELECT 25363, 'creature_willpower', '3000'
    UNION ALL SELECT 25363, 'creature_ham_min', '3000'
    UNION ALL SELECT 25363, 'creature_ham_max', '3000'
    UNION ALL SELECT 25363, 'creature_is_roaming', '0'
    UNION ALL SELECT 25363, 'creature_is_aggressive', '0'
    UNION ALL SELECT 25363, 'base_conversation', '2931'
    UNION ALL SELECT 25364, 'creature_health', '3000'
    UNION ALL SELECT 25364, 'creature_action', '3000'
    UNION ALL SELECT 25364, 'creature_mind', '3000'
    UNION ALL SELECT 25364, 'creature_constitution', '3000'
    UNION ALL SELECT 25364, 'creature_focus', '3000'
    UNION ALL SELECT 25364, 'creature_quickness', '3000'
    UNION ALL SELECT 25364, 'creature_stamina', '3000'
    UNION ALL SELECT 25364, 'creature_strength', '3000'
    UNION ALL SELECT 25364, 'creature_willpower', '3000'
    UNION ALL SELECT 25364, 'creature_ham_min', '3000'
    UNION ALL SELECT 25364, 'creature_ham_max', '3000'
    UNION ALL SELECT 25364, 'creature_is_roaming', '0'
    UNION ALL SELECT 25364, 'creature_is_aggressive', '0'
    UNION ALL SELECT 25364, 'base_conversation', '2932'
    UNION ALL SELECT 25365, 'creature_health', '3000'
    UNION ALL SELECT 25365, 'creature_action', '3000'
    UNION ALL SELECT 25365, 'creature_mind', '3000'
    UNION ALL SELECT 25365, 'creature_constitution', '3000'
    UNION ALL SELECT 25365, 'creature_focus', '3000'
    UNION ALL SELECT 25365, 'creature_quickness', '3000'
    UNION ALL SELECT 25365, 'creature_stamina', '3000'
    UNION ALL SELECT 25365, 'creature_strength', '3000'
    UNION ALL SELECT 25365, 'creature_willpower', '3000'
    UNION ALL SELECT 25365, 'creature_ham_min', '3000'
    UNION ALL SELECT 25365, 'creature_ham_max', '3000'
    UNION ALL SELECT 25365, 'creature_is_roaming', '0'
    UNION ALL SELECT 25365, 'creature_is_aggressive', '0'
    UNION ALL SELECT 25365, 'base_conversation', '2933'
    UNION ALL SELECT 25366, 'creature_health', '3000'
    UNION ALL SELECT 25366, 'creature_action', '3000'
    UNION ALL SELECT 25366, 'creature_mind', '3000'
    UNION ALL SELECT 25366, 'creature_constitution', '0'
    UNION ALL SELECT 25366, 'creature_focus', '3000'
    UNION ALL SELECT 25366, 'creature_quickness', '3000'
    UNION ALL SELECT 25366, 'creature_stamina', '3000'
    UNION ALL SELECT 25366, 'creature_strength', '0'
    UNION ALL SELECT 25366, 'creature_willpower', '3000'
    UNION ALL SELECT 25366, 'creature_ham_min', '3000'
    UNION ALL SELECT 25366, 'creature_ham_max', '3000'
    UNION ALL SELECT 25366, 'creature_is_roaming', '0'
    UNION ALL SELECT 25366, 'creature_is_aggressive', '0'
    UNION ALL SELECT 25366, 'creature_xp', '0'
    UNION ALL SELECT 25366, 'armor_rating', 'None'
    UNION ALL SELECT 25367, 'creature_health', '6000'
    UNION ALL SELECT 25367, 'creature_action', '6000'
    UNION ALL SELECT 25367, 'creature_mind', '6000'
    UNION ALL SELECT 25367, 'creature_constitution', '0'
    UNION ALL SELECT 25367, 'creature_focus', '6000'
    UNION ALL SELECT 25367, 'creature_quickness', '6000'
    UNION ALL SELECT 25367, 'creature_stamina', '6000'
    UNION ALL SELECT 25367, 'creature_strength', '0'
    UNION ALL SELECT 25367, 'creature_willpower', '6000'
    UNION ALL SELECT 25367, 'creature_ham_min', '6000'
    UNION ALL SELECT 25367, 'creature_ham_max', '6000'
    UNION ALL SELECT 25367, 'creature_is_roaming', '0'
    UNION ALL SELECT 25367, 'creature_is_aggressive', '0'
    UNION ALL SELECT 25367, 'creature_xp', '0'
    UNION ALL SELECT 25367, 'armor_rating', 'None'
    UNION ALL SELECT 25368, 'creature_health', '12200'
    UNION ALL SELECT 25368, 'creature_action', '12200'
    UNION ALL SELECT 25368, 'creature_mind', '12200'
    UNION ALL SELECT 25368, 'creature_constitution', '12200'
    UNION ALL SELECT 25368, 'creature_focus', '12200'
    UNION ALL SELECT 25368, 'creature_quickness', '12200'
    UNION ALL SELECT 25368, 'creature_stamina', '12200'
    UNION ALL SELECT 25368, 'creature_strength', '12200'
    UNION ALL SELECT 25368, 'creature_willpower', '12200'
    UNION ALL SELECT 25368, 'creature_ham_min', '11000'
    UNION ALL SELECT 25368, 'creature_ham_max', '13400'
    UNION ALL SELECT 25368, 'creature_is_roaming', '0'
    UNION ALL SELECT 25368, 'creature_is_aggressive', '1'
    UNION ALL SELECT 25368, 'creature_damage_min', '440'
    UNION ALL SELECT 25368, 'creature_damage_max', '580'
    UNION ALL SELECT 25368, 'creature_tohit', '58'
    UNION ALL SELECT 25368, 'creature_xp', '5700'
    UNION ALL SELECT 25368, 'creature_social_group', 'Geonosian Laboratory'
    UNION ALL SELECT 25368, 'creature_group_assist', '1'
    UNION ALL SELECT 25368, 'Pack', '1'
    UNION ALL SELECT 25368, 'killer', '1'
    UNION ALL SELECT 25368, 'creature_attack_range', '16'
    UNION ALL SELECT 25368, 'armor_rating', 'Light'
    UNION ALL SELECT 25368, 'cat_armor_effectiveness.armor_eff_elemental_acid', '20'
    UNION ALL SELECT 25368, 'cat_armor_effectiveness.armor_eff_blast', '20'
    UNION ALL SELECT 25368, 'cat_armor_effectiveness.armor_eff_elemental_cold', '20'
    UNION ALL SELECT 25368, 'cat_armor_effectiveness.armor_eff_elemental_electrical', '20'
    UNION ALL SELECT 25368, 'cat_armor_special_protection.armor_eff_energy', '30'
    UNION ALL SELECT 25368, 'cat_armor_effectiveness.armor_eff_elemental_heat', '20'
    UNION ALL SELECT 25368, 'cat_armor_special_protection.armor_eff_kinetic', '30'
    UNION ALL SELECT 25368, 'cat_armor_vulnerability.armor_eff_restraint', '-'
    UNION ALL SELECT 25368, 'cat_armor_vulnerability.armor_eff_stun', '-'
    UNION ALL SELECT 25368, 'creature_weapon', 'object/weapon/ranged/pistol/shared_pistol_geonosian_sonic_blaster_loot.iff'
    UNION ALL SELECT 25368, 'creature_damage_max_range', '50'
    UNION ALL SELECT 25368, 'creature_humanoid', '1'
    UNION ALL SELECT 25369, 'creature_health', '12200'
    UNION ALL SELECT 25369, 'creature_action', '12200'
    UNION ALL SELECT 25369, 'creature_mind', '12200'
    UNION ALL SELECT 25369, 'creature_constitution', '12200'
    UNION ALL SELECT 25369, 'creature_focus', '12200'
    UNION ALL SELECT 25369, 'creature_quickness', '12200'
    UNION ALL SELECT 25369, 'creature_stamina', '12200'
    UNION ALL SELECT 25369, 'creature_strength', '12200'
    UNION ALL SELECT 25369, 'creature_willpower', '12200'
    UNION ALL SELECT 25369, 'creature_ham_min', '11000'
    UNION ALL SELECT 25369, 'creature_ham_max', '13400'
    UNION ALL SELECT 25369, 'creature_is_roaming', '0'
    UNION ALL SELECT 25369, 'creature_is_aggressive', '1'
    UNION ALL SELECT 25369, 'creature_damage_min', '440'
    UNION ALL SELECT 25369, 'creature_damage_max', '580'
    UNION ALL SELECT 25369, 'creature_tohit', '58'
    UNION ALL SELECT 25369, 'creature_xp', '5700'
    UNION ALL SELECT 25369, 'creature_social_group', 'Geonosian Laboratory'
    UNION ALL SELECT 25369, 'creature_group_assist', '1'
    UNION ALL SELECT 25369, 'Pack', '1'
    UNION ALL SELECT 25369, 'killer', '1'
    UNION ALL SELECT 25369, 'creature_attack_range', '16'
    UNION ALL SELECT 25369, 'armor_rating', 'Light'
    UNION ALL SELECT 25369, 'cat_armor_effectiveness.armor_eff_elemental_acid', '20'
    UNION ALL SELECT 25369, 'cat_armor_effectiveness.armor_eff_blast', '20'
    UNION ALL SELECT 25369, 'cat_armor_effectiveness.armor_eff_elemental_cold', '20'
    UNION ALL SELECT 25369, 'cat_armor_effectiveness.armor_eff_elemental_electrical', '20'
    UNION ALL SELECT 25369, 'cat_armor_special_protection.armor_eff_energy', '30'
    UNION ALL SELECT 25369, 'cat_armor_effectiveness.armor_eff_elemental_heat', '20'
    UNION ALL SELECT 25369, 'cat_armor_special_protection.armor_eff_kinetic', '30'
    UNION ALL SELECT 25369, 'cat_armor_vulnerability.armor_eff_restraint', '-'
    UNION ALL SELECT 25369, 'cat_armor_vulnerability.armor_eff_stun', '-'
    UNION ALL SELECT 25369, 'creature_weapon', 'object/weapon/ranged/pistol/shared_pistol_geonosian_sonic_blaster_loot.iff'
    UNION ALL SELECT 25369, 'creature_damage_max_range', '50'
    UNION ALL SELECT 25369, 'creature_humanoid', '1'
    UNION ALL SELECT 25370, 'creature_health', '12200'
    UNION ALL SELECT 25370, 'creature_action', '12200'
    UNION ALL SELECT 25370, 'creature_mind', '12200'
    UNION ALL SELECT 25370, 'creature_constitution', '12200'
    UNION ALL SELECT 25370, 'creature_focus', '12200'
    UNION ALL SELECT 25370, 'creature_quickness', '12200'
    UNION ALL SELECT 25370, 'creature_stamina', '12200'
    UNION ALL SELECT 25370, 'creature_strength', '12200'
    UNION ALL SELECT 25370, 'creature_willpower', '12200'
    UNION ALL SELECT 25370, 'creature_ham_min', '11000'
    UNION ALL SELECT 25370, 'creature_ham_max', '13400'
    UNION ALL SELECT 25370, 'creature_is_roaming', '0'
    UNION ALL SELECT 25370, 'creature_is_aggressive', '1'
    UNION ALL SELECT 25370, 'creature_damage_min', '440'
    UNION ALL SELECT 25370, 'creature_damage_max', '580'
    UNION ALL SELECT 25370, 'creature_tohit', '58'
    UNION ALL SELECT 25370, 'creature_xp', '5700'
    UNION ALL SELECT 25370, 'creature_social_group', 'Geonosian Laboratory'
    UNION ALL SELECT 25370, 'creature_group_assist', '1'
    UNION ALL SELECT 25370, 'Pack', '1'
    UNION ALL SELECT 25370, 'killer', '1'
    UNION ALL SELECT 25370, 'creature_attack_range', '16'
    UNION ALL SELECT 25370, 'armor_rating', 'Light'
    UNION ALL SELECT 25370, 'cat_armor_effectiveness.armor_eff_elemental_acid', '20'
    UNION ALL SELECT 25370, 'cat_armor_effectiveness.armor_eff_blast', '20'
    UNION ALL SELECT 25370, 'cat_armor_effectiveness.armor_eff_elemental_cold', '20'
    UNION ALL SELECT 25370, 'cat_armor_effectiveness.armor_eff_elemental_electrical', '20'
    UNION ALL SELECT 25370, 'cat_armor_special_protection.armor_eff_energy', '30'
    UNION ALL SELECT 25370, 'cat_armor_effectiveness.armor_eff_elemental_heat', '20'
    UNION ALL SELECT 25370, 'cat_armor_special_protection.armor_eff_kinetic', '30'
    UNION ALL SELECT 25370, 'cat_armor_vulnerability.armor_eff_restraint', '-'
    UNION ALL SELECT 25370, 'cat_armor_vulnerability.armor_eff_stun', '-'
    UNION ALL SELECT 25370, 'creature_weapon', 'object/weapon/ranged/pistol/shared_pistol_geonosian_sonic_blaster_loot.iff'
    UNION ALL SELECT 25370, 'creature_damage_max_range', '50'
    UNION ALL SELECT 25370, 'creature_humanoid', '1'
    UNION ALL SELECT 25371, 'creature_health', '13000'
    UNION ALL SELECT 25371, 'creature_action', '13000'
    UNION ALL SELECT 25371, 'creature_mind', '13000'
    UNION ALL SELECT 25371, 'creature_constitution', '13000'
    UNION ALL SELECT 25371, 'creature_focus', '13000'
    UNION ALL SELECT 25371, 'creature_quickness', '13000'
    UNION ALL SELECT 25371, 'creature_stamina', '13000'
    UNION ALL SELECT 25371, 'creature_strength', '13000'
    UNION ALL SELECT 25371, 'creature_willpower', '13000'
    UNION ALL SELECT 25371, 'creature_ham_min', '12000'
    UNION ALL SELECT 25371, 'creature_ham_max', '14000'
    UNION ALL SELECT 25371, 'creature_is_roaming', '0'
    UNION ALL SELECT 25371, 'creature_is_aggressive', '1'
    UNION ALL SELECT 25371, 'creature_damage_min', '470'
    UNION ALL SELECT 25371, 'creature_damage_max', '650'
    UNION ALL SELECT 25371, 'creature_tohit', '65'
    UNION ALL SELECT 25371, 'creature_xp', '6380'
    UNION ALL SELECT 25371, 'creature_social_group', 'Geonosian Laboratory'
    UNION ALL SELECT 25371, 'creature_group_assist', '1'
    UNION ALL SELECT 25371, 'Pack', '1'
    UNION ALL SELECT 25371, 'killer', '1'
    UNION ALL SELECT 25371, 'creature_attack_range', '16'
    UNION ALL SELECT 25371, 'armor_rating', 'Light'
    UNION ALL SELECT 25371, 'cat_armor_effectiveness.armor_eff_elemental_acid', '20'
    UNION ALL SELECT 25371, 'cat_armor_effectiveness.armor_eff_blast', '20'
    UNION ALL SELECT 25371, 'cat_armor_effectiveness.armor_eff_elemental_cold', '20'
    UNION ALL SELECT 25371, 'cat_armor_effectiveness.armor_eff_elemental_electrical', '20'
    UNION ALL SELECT 25371, 'cat_armor_special_protection.armor_eff_energy', '40'
    UNION ALL SELECT 25371, 'cat_armor_effectiveness.armor_eff_elemental_heat', '20'
    UNION ALL SELECT 25371, 'cat_armor_special_protection.armor_eff_kinetic', '40'
    UNION ALL SELECT 25371, 'cat_armor_vulnerability.armor_eff_restraint', '-'
    UNION ALL SELECT 25371, 'cat_armor_vulnerability.armor_eff_stun', '-'
    UNION ALL SELECT 25371, 'creature_weapon', 'object/weapon/ranged/carbine/shared_carbine_dh17.iff'
    UNION ALL SELECT 25371, 'creature_damage_max_range', '50'
    UNION ALL SELECT 25371, 'creature_humanoid', '1'
    UNION ALL SELECT 25372, 'creature_health', '13000'
    UNION ALL SELECT 25372, 'creature_action', '13000'
    UNION ALL SELECT 25372, 'creature_mind', '13000'
    UNION ALL SELECT 25372, 'creature_constitution', '13000'
    UNION ALL SELECT 25372, 'creature_focus', '13000'
    UNION ALL SELECT 25372, 'creature_quickness', '13000'
    UNION ALL SELECT 25372, 'creature_stamina', '13000'
    UNION ALL SELECT 25372, 'creature_strength', '13000'
    UNION ALL SELECT 25372, 'creature_willpower', '13000'
    UNION ALL SELECT 25372, 'creature_ham_min', '12000'
    UNION ALL SELECT 25372, 'creature_ham_max', '14000'
    UNION ALL SELECT 25372, 'creature_is_roaming', '0'
    UNION ALL SELECT 25372, 'creature_is_aggressive', '1'
    UNION ALL SELECT 25372, 'creature_damage_min', '470'
    UNION ALL SELECT 25372, 'creature_damage_max', '650'
    UNION ALL SELECT 25372, 'creature_tohit', '65'
    UNION ALL SELECT 25372, 'creature_xp', '6380'
    UNION ALL SELECT 25372, 'creature_social_group', 'Geonosian Laboratory'
    UNION ALL SELECT 25372, 'creature_group_assist', '1'
    UNION ALL SELECT 25372, 'Pack', '1'
    UNION ALL SELECT 25372, 'killer', '1'
    UNION ALL SELECT 25372, 'creature_attack_range', '16'
    UNION ALL SELECT 25372, 'armor_rating', 'Light'
    UNION ALL SELECT 25372, 'cat_armor_effectiveness.armor_eff_elemental_acid', '20'
    UNION ALL SELECT 25372, 'cat_armor_effectiveness.armor_eff_blast', '20'
    UNION ALL SELECT 25372, 'cat_armor_effectiveness.armor_eff_elemental_cold', '20'
    UNION ALL SELECT 25372, 'cat_armor_effectiveness.armor_eff_elemental_electrical', '20'
    UNION ALL SELECT 25372, 'cat_armor_special_protection.armor_eff_energy', '40'
    UNION ALL SELECT 25372, 'cat_armor_effectiveness.armor_eff_elemental_heat', '20'
    UNION ALL SELECT 25372, 'cat_armor_special_protection.armor_eff_kinetic', '40'
    UNION ALL SELECT 25372, 'cat_armor_vulnerability.armor_eff_restraint', '-'
    UNION ALL SELECT 25372, 'cat_armor_vulnerability.armor_eff_stun', '-'
    UNION ALL SELECT 25372, 'creature_weapon', 'object/weapon/ranged/carbine/shared_carbine_dh17.iff'
    UNION ALL SELECT 25372, 'creature_damage_max_range', '50'
    UNION ALL SELECT 25372, 'creature_humanoid', '1'
    UNION ALL SELECT 25373, 'creature_health', '13000'
    UNION ALL SELECT 25373, 'creature_action', '13000'
    UNION ALL SELECT 25373, 'creature_mind', '13000'
    UNION ALL SELECT 25373, 'creature_constitution', '13000'
    UNION ALL SELECT 25373, 'creature_focus', '13000'
    UNION ALL SELECT 25373, 'creature_quickness', '13000'
    UNION ALL SELECT 25373, 'creature_stamina', '13000'
    UNION ALL SELECT 25373, 'creature_strength', '13000'
    UNION ALL SELECT 25373, 'creature_willpower', '13000'
    UNION ALL SELECT 25373, 'creature_ham_min', '12000'
    UNION ALL SELECT 25373, 'creature_ham_max', '14000'
    UNION ALL SELECT 25373, 'creature_is_roaming', '0'
    UNION ALL SELECT 25373, 'creature_is_aggressive', '1'
    UNION ALL SELECT 25373, 'creature_damage_min', '470'
    UNION ALL SELECT 25373, 'creature_damage_max', '650'
    UNION ALL SELECT 25373, 'creature_tohit', '65'
    UNION ALL SELECT 25373, 'creature_xp', '6380'
    UNION ALL SELECT 25373, 'creature_social_group', 'Geonosian Laboratory'
    UNION ALL SELECT 25373, 'creature_group_assist', '1'
    UNION ALL SELECT 25373, 'Pack', '1'
    UNION ALL SELECT 25373, 'killer', '1'
    UNION ALL SELECT 25373, 'creature_attack_range', '16'
    UNION ALL SELECT 25373, 'armor_rating', 'Light'
    UNION ALL SELECT 25373, 'cat_armor_effectiveness.armor_eff_elemental_acid', '20'
    UNION ALL SELECT 25373, 'cat_armor_effectiveness.armor_eff_blast', '20'
    UNION ALL SELECT 25373, 'cat_armor_effectiveness.armor_eff_elemental_cold', '20'
    UNION ALL SELECT 25373, 'cat_armor_effectiveness.armor_eff_elemental_electrical', '20'
    UNION ALL SELECT 25373, 'cat_armor_special_protection.armor_eff_energy', '40'
    UNION ALL SELECT 25373, 'cat_armor_effectiveness.armor_eff_elemental_heat', '20'
    UNION ALL SELECT 25373, 'cat_armor_special_protection.armor_eff_kinetic', '40'
    UNION ALL SELECT 25373, 'cat_armor_vulnerability.armor_eff_restraint', '-'
    UNION ALL SELECT 25373, 'cat_armor_vulnerability.armor_eff_stun', '-'
    UNION ALL SELECT 25373, 'creature_weapon', 'object/weapon/ranged/carbine/shared_carbine_dh17.iff'
    UNION ALL SELECT 25373, 'creature_damage_max_range', '50'
    UNION ALL SELECT 25373, 'creature_humanoid', '1'
    UNION ALL SELECT 25374, 'creature_health', '11100'
    UNION ALL SELECT 25374, 'creature_action', '11100'
    UNION ALL SELECT 25374, 'creature_mind', '11100'
    UNION ALL SELECT 25374, 'creature_constitution', '11100'
    UNION ALL SELECT 25374, 'creature_focus', '11100'
    UNION ALL SELECT 25374, 'creature_quickness', '11100'
    UNION ALL SELECT 25374, 'creature_stamina', '11100'
    UNION ALL SELECT 25374, 'creature_strength', '11100'
    UNION ALL SELECT 25374, 'creature_willpower', '11100'
    UNION ALL SELECT 25374, 'creature_ham_min', '10000'
    UNION ALL SELECT 25374, 'creature_ham_max', '12200'
    UNION ALL SELECT 25374, 'creature_is_roaming', '0'
    UNION ALL SELECT 25374, 'creature_is_aggressive', '1'
    UNION ALL SELECT 25374, 'creature_damage_min', '385'
    UNION ALL SELECT 25374, 'creature_damage_max', '480'
    UNION ALL SELECT 25374, 'creature_tohit', '49'
    UNION ALL SELECT 25374, 'creature_xp', '4643'
    UNION ALL SELECT 25374, 'creature_social_group', 'Geonosian Laboratory'
    UNION ALL SELECT 25374, 'creature_group_assist', '1'
    UNION ALL SELECT 25374, 'Pack', '1'
    UNION ALL SELECT 25374, 'killer', '1'
    UNION ALL SELECT 25374, 'creature_attack_range', '16'
    UNION ALL SELECT 25374, 'armor_rating', 'Light'
    UNION ALL SELECT 25374, 'cat_armor_vulnerability.armor_eff_elemental_acid', '-'
    UNION ALL SELECT 25374, 'cat_armor_vulnerability.armor_eff_blast', '-'
    UNION ALL SELECT 25374, 'cat_armor_effectiveness.armor_eff_elemental_cold', '0'
    UNION ALL SELECT 25374, 'cat_armor_special_protection.armor_eff_elemental_electrical', '30'
    UNION ALL SELECT 25374, 'cat_armor_special_protection.armor_eff_energy', '15'
    UNION ALL SELECT 25374, 'cat_armor_special_protection.armor_eff_elemental_heat', '65'
    UNION ALL SELECT 25374, 'cat_armor_special_protection.armor_eff_kinetic', '15'
    UNION ALL SELECT 25374, 'cat_armor_vulnerability.armor_eff_restraint', '-'
    UNION ALL SELECT 25374, 'cat_armor_effectiveness.armor_eff_stun', '0'
    UNION ALL SELECT 25374, 'creature_weapon', 'object/weapon/ranged/pistol/shared_pistol_geonosian_sonic_blaster_loot.iff'
    UNION ALL SELECT 25374, 'creature_damage_max_range', '50'
    UNION ALL SELECT 25374, 'creature_humanoid', '1'
    UNION ALL SELECT 25375, 'creature_health', '11100'
    UNION ALL SELECT 25375, 'creature_action', '11100'
    UNION ALL SELECT 25375, 'creature_mind', '11100'
    UNION ALL SELECT 25375, 'creature_constitution', '11100'
    UNION ALL SELECT 25375, 'creature_focus', '11100'
    UNION ALL SELECT 25375, 'creature_quickness', '11100'
    UNION ALL SELECT 25375, 'creature_stamina', '11100'
    UNION ALL SELECT 25375, 'creature_strength', '11100'
    UNION ALL SELECT 25375, 'creature_willpower', '11100'
    UNION ALL SELECT 25375, 'creature_ham_min', '10000'
    UNION ALL SELECT 25375, 'creature_ham_max', '12200'
    UNION ALL SELECT 25375, 'creature_is_roaming', '0'
    UNION ALL SELECT 25375, 'creature_is_aggressive', '1'
    UNION ALL SELECT 25375, 'creature_damage_min', '385'
    UNION ALL SELECT 25375, 'creature_damage_max', '480'
    UNION ALL SELECT 25375, 'creature_tohit', '49'
    UNION ALL SELECT 25375, 'creature_xp', '4643'
    UNION ALL SELECT 25375, 'creature_social_group', 'Geonosian Laboratory'
    UNION ALL SELECT 25375, 'creature_group_assist', '1'
    UNION ALL SELECT 25375, 'Pack', '1'
    UNION ALL SELECT 25375, 'killer', '1'
    UNION ALL SELECT 25375, 'creature_attack_range', '16'
    UNION ALL SELECT 25375, 'armor_rating', 'Light'
    UNION ALL SELECT 25375, 'cat_armor_vulnerability.armor_eff_elemental_acid', '-'
    UNION ALL SELECT 25375, 'cat_armor_vulnerability.armor_eff_blast', '-'
    UNION ALL SELECT 25375, 'cat_armor_effectiveness.armor_eff_elemental_cold', '0'
    UNION ALL SELECT 25375, 'cat_armor_special_protection.armor_eff_elemental_electrical', '30'
    UNION ALL SELECT 25375, 'cat_armor_special_protection.armor_eff_energy', '15'
    UNION ALL SELECT 25375, 'cat_armor_special_protection.armor_eff_elemental_heat', '65'
    UNION ALL SELECT 25375, 'cat_armor_special_protection.armor_eff_kinetic', '15'
    UNION ALL SELECT 25375, 'cat_armor_vulnerability.armor_eff_restraint', '-'
    UNION ALL SELECT 25375, 'cat_armor_effectiveness.armor_eff_stun', '0'
    UNION ALL SELECT 25375, 'creature_weapon', 'object/weapon/ranged/pistol/shared_pistol_geonosian_sonic_blaster_loot.iff'
    UNION ALL SELECT 25375, 'creature_damage_max_range', '50'
    UNION ALL SELECT 25375, 'creature_humanoid', '1'
    UNION ALL SELECT 25376, 'creature_health', '11100'
    UNION ALL SELECT 25376, 'creature_action', '11100'
    UNION ALL SELECT 25376, 'creature_mind', '11100'
    UNION ALL SELECT 25376, 'creature_constitution', '11100'
    UNION ALL SELECT 25376, 'creature_focus', '11100'
    UNION ALL SELECT 25376, 'creature_quickness', '11100'
    UNION ALL SELECT 25376, 'creature_stamina', '11100'
    UNION ALL SELECT 25376, 'creature_strength', '11100'
    UNION ALL SELECT 25376, 'creature_willpower', '11100'
    UNION ALL SELECT 25376, 'creature_ham_min', '10000'
    UNION ALL SELECT 25376, 'creature_ham_max', '12200'
    UNION ALL SELECT 25376, 'creature_is_roaming', '0'
    UNION ALL SELECT 25376, 'creature_is_aggressive', '1'
    UNION ALL SELECT 25376, 'creature_damage_min', '385'
    UNION ALL SELECT 25376, 'creature_damage_max', '480'
    UNION ALL SELECT 25376, 'creature_tohit', '49'
    UNION ALL SELECT 25376, 'creature_xp', '4643'
    UNION ALL SELECT 25376, 'creature_social_group', 'Geonosian Laboratory'
    UNION ALL SELECT 25376, 'creature_group_assist', '1'
    UNION ALL SELECT 25376, 'Pack', '1'
    UNION ALL SELECT 25376, 'killer', '1'
    UNION ALL SELECT 25376, 'creature_attack_range', '16'
    UNION ALL SELECT 25376, 'armor_rating', 'Light'
    UNION ALL SELECT 25376, 'cat_armor_vulnerability.armor_eff_elemental_acid', '-'
    UNION ALL SELECT 25376, 'cat_armor_vulnerability.armor_eff_blast', '-'
    UNION ALL SELECT 25376, 'cat_armor_effectiveness.armor_eff_elemental_cold', '0'
    UNION ALL SELECT 25376, 'cat_armor_special_protection.armor_eff_elemental_electrical', '30'
    UNION ALL SELECT 25376, 'cat_armor_special_protection.armor_eff_energy', '15'
    UNION ALL SELECT 25376, 'cat_armor_special_protection.armor_eff_elemental_heat', '65'
    UNION ALL SELECT 25376, 'cat_armor_special_protection.armor_eff_kinetic', '15'
    UNION ALL SELECT 25376, 'cat_armor_vulnerability.armor_eff_restraint', '-'
    UNION ALL SELECT 25376, 'cat_armor_effectiveness.armor_eff_stun', '0'
    UNION ALL SELECT 25376, 'creature_weapon', 'object/weapon/ranged/pistol/shared_pistol_geonosian_sonic_blaster_loot.iff'
    UNION ALL SELECT 25376, 'creature_damage_max_range', '50'
    UNION ALL SELECT 25376, 'creature_humanoid', '1'
    UNION ALL SELECT 25377, 'creature_health', '11100'
    UNION ALL SELECT 25377, 'creature_action', '11100'
    UNION ALL SELECT 25377, 'creature_mind', '11100'
    UNION ALL SELECT 25377, 'creature_constitution', '11100'
    UNION ALL SELECT 25377, 'creature_focus', '11100'
    UNION ALL SELECT 25377, 'creature_quickness', '11100'
    UNION ALL SELECT 25377, 'creature_stamina', '11100'
    UNION ALL SELECT 25377, 'creature_strength', '11100'
    UNION ALL SELECT 25377, 'creature_willpower', '11100'
    UNION ALL SELECT 25377, 'creature_ham_min', '10000'
    UNION ALL SELECT 25377, 'creature_ham_max', '12200'
    UNION ALL SELECT 25377, 'creature_is_roaming', '0'
    UNION ALL SELECT 25377, 'creature_is_aggressive', '1'
    UNION ALL SELECT 25377, 'creature_damage_min', '385'
    UNION ALL SELECT 25377, 'creature_damage_max', '480'
    UNION ALL SELECT 25377, 'creature_tohit', '49'
    UNION ALL SELECT 25377, 'creature_xp', '4643'
    UNION ALL SELECT 25377, 'creature_social_group', 'Geonosian Laboratory'
    UNION ALL SELECT 25377, 'creature_group_assist', '1'
    UNION ALL SELECT 25377, 'Pack', '1'
    UNION ALL SELECT 25377, 'killer', '1'
    UNION ALL SELECT 25377, 'creature_attack_range', '16'
    UNION ALL SELECT 25377, 'armor_rating', 'Light'
    UNION ALL SELECT 25377, 'cat_armor_vulnerability.armor_eff_elemental_acid', '-'
    UNION ALL SELECT 25377, 'cat_armor_vulnerability.armor_eff_blast', '-'
    UNION ALL SELECT 25377, 'cat_armor_effectiveness.armor_eff_elemental_cold', '0'
    UNION ALL SELECT 25377, 'cat_armor_special_protection.armor_eff_elemental_electrical', '30'
    UNION ALL SELECT 25377, 'cat_armor_special_protection.armor_eff_energy', '15'
    UNION ALL SELECT 25377, 'cat_armor_special_protection.armor_eff_elemental_heat', '65'
    UNION ALL SELECT 25377, 'cat_armor_special_protection.armor_eff_kinetic', '15'
    UNION ALL SELECT 25377, 'cat_armor_vulnerability.armor_eff_restraint', '-'
    UNION ALL SELECT 25377, 'cat_armor_effectiveness.armor_eff_stun', '0'
    UNION ALL SELECT 25377, 'creature_weapon', 'object/weapon/ranged/pistol/shared_pistol_geonosian_sonic_blaster_loot.iff'
    UNION ALL SELECT 25377, 'creature_damage_max_range', '50'
    UNION ALL SELECT 25377, 'creature_humanoid', '1'
    UNION ALL SELECT 25378, 'creature_health', '12000'
    UNION ALL SELECT 25378, 'creature_action', '12000'
    UNION ALL SELECT 25378, 'creature_mind', '12000'
    UNION ALL SELECT 25378, 'creature_constitution', '12000'
    UNION ALL SELECT 25378, 'creature_focus', '12000'
    UNION ALL SELECT 25378, 'creature_quickness', '12000'
    UNION ALL SELECT 25378, 'creature_stamina', '12000'
    UNION ALL SELECT 25378, 'creature_strength', '12000'
    UNION ALL SELECT 25378, 'creature_willpower', '12000'
    UNION ALL SELECT 25378, 'creature_ham_min', '11000'
    UNION ALL SELECT 25378, 'creature_ham_max', '13000'
    UNION ALL SELECT 25378, 'creature_is_roaming', '0'
    UNION ALL SELECT 25378, 'creature_is_aggressive', '1'
    UNION ALL SELECT 25378, 'creature_damage_min', '415'
    UNION ALL SELECT 25378, 'creature_damage_max', '540'
    UNION ALL SELECT 25378, 'creature_tohit', '54'
    UNION ALL SELECT 25378, 'creature_xp', '5190'
    UNION ALL SELECT 25378, 'creature_social_group', 'Geonosian Laboratory'
    UNION ALL SELECT 25378, 'creature_group_assist', '1'
    UNION ALL SELECT 25378, 'Pack', '1'
    UNION ALL SELECT 25378, 'killer', '1'
    UNION ALL SELECT 25378, 'creature_attack_range', '16'
    UNION ALL SELECT 25378, 'armor_rating', 'Light'
    UNION ALL SELECT 25378, 'cat_armor_effectiveness.armor_eff_elemental_acid', '0'
    UNION ALL SELECT 25378, 'cat_armor_effectiveness.armor_eff_blast', '0'
    UNION ALL SELECT 25378, 'cat_armor_effectiveness.armor_eff_elemental_cold', '0'
    UNION ALL SELECT 25378, 'cat_armor_effectiveness.armor_eff_elemental_electrical', '0'
    UNION ALL SELECT 25378, 'cat_armor_effectiveness.armor_eff_energy', '0'
    UNION ALL SELECT 25378, 'cat_armor_effectiveness.armor_eff_elemental_heat', '0'
    UNION ALL SELECT 25378, 'cat_armor_effectiveness.armor_eff_kinetic', '0'
    UNION ALL SELECT 25378, 'cat_armor_effectiveness.armor_eff_restraint', '0'
    UNION ALL SELECT 25378, 'cat_armor_effectiveness.armor_eff_stun', '0'
    UNION ALL SELECT 25378, 'creature_weapon', 'object/weapon/ranged/pistol/shared_pistol_dl44.iff'
    UNION ALL SELECT 25378, 'creature_damage_max_range', '50'
    UNION ALL SELECT 25378, 'creature_humanoid', '1'
    UNION ALL SELECT 25379, 'creature_health', '15500'
    UNION ALL SELECT 25379, 'creature_action', '15500'
    UNION ALL SELECT 25379, 'creature_mind', '15500'
    UNION ALL SELECT 25379, 'creature_constitution', '15500'
    UNION ALL SELECT 25379, 'creature_focus', '15500'
    UNION ALL SELECT 25379, 'creature_quickness', '15500'
    UNION ALL SELECT 25379, 'creature_stamina', '15500'
    UNION ALL SELECT 25379, 'creature_strength', '15500'
    UNION ALL SELECT 25379, 'creature_willpower', '15500'
    UNION ALL SELECT 25379, 'creature_ham_min', '14000'
    UNION ALL SELECT 25379, 'creature_ham_max', '17000'
    UNION ALL SELECT 25379, 'creature_is_roaming', '0'
    UNION ALL SELECT 25379, 'creature_is_aggressive', '1'
    UNION ALL SELECT 25379, 'creature_damage_min', '595'
    UNION ALL SELECT 25379, 'creature_damage_max', '900'
    UNION ALL SELECT 25379, 'creature_tohit', '81'
    UNION ALL SELECT 25379, 'creature_xp', '8223'
    UNION ALL SELECT 25379, 'creature_social_group', 'Geonosian Laboratory'
    UNION ALL SELECT 25379, 'creature_group_assist', '1'
    UNION ALL SELECT 25379, 'Pack', '1'
    UNION ALL SELECT 25379, 'killer', '1'
    UNION ALL SELECT 25379, 'creature_attack_range', '16'
    UNION ALL SELECT 25379, 'armor_rating', 'Medium'
    UNION ALL SELECT 25379, 'cat_armor_effectiveness.armor_eff_elemental_acid', '40'
    UNION ALL SELECT 25379, 'cat_armor_special_protection.armor_eff_blast', '10'
    UNION ALL SELECT 25379, 'cat_armor_special_protection.armor_eff_elemental_cold', '25'
    UNION ALL SELECT 25379, 'cat_armor_vulnerability.armor_eff_elemental_electrical', '-'
    UNION ALL SELECT 25379, 'cat_armor_special_protection.armor_eff_energy', '55'
    UNION ALL SELECT 25379, 'cat_armor_special_protection.armor_eff_elemental_heat', '25'
    UNION ALL SELECT 25379, 'cat_armor_special_protection.armor_eff_kinetic', '40'
    UNION ALL SELECT 25379, 'cat_armor_vulnerability.armor_eff_restraint', '-'
    UNION ALL SELECT 25379, 'cat_armor_effectiveness.armor_eff_stun', '40'
    UNION ALL SELECT 25379, 'creature_weapon', 'object/weapon/ranged/droid/shared_droid_droideka_ranged.iff'
    UNION ALL SELECT 25379, 'creature_damage_max_range', '50'
    UNION ALL SELECT 25380, 'creature_health', '10000'
    UNION ALL SELECT 25380, 'creature_action', '10000'
    UNION ALL SELECT 25380, 'creature_mind', '10000'
    UNION ALL SELECT 25380, 'creature_constitution', '10000'
    UNION ALL SELECT 25380, 'creature_focus', '10000'
    UNION ALL SELECT 25380, 'creature_quickness', '10000'
    UNION ALL SELECT 25380, 'creature_stamina', '10000'
    UNION ALL SELECT 25380, 'creature_strength', '10000'
    UNION ALL SELECT 25380, 'creature_willpower', '10000'
    UNION ALL SELECT 25380, 'creature_ham_min', '9000'
    UNION ALL SELECT 25380, 'creature_ham_max', '11000'
    UNION ALL SELECT 25380, 'creature_is_roaming', '0'
    UNION ALL SELECT 25380, 'creature_is_aggressive', '1'
    UNION ALL SELECT 25380, 'creature_damage_min', '400'
    UNION ALL SELECT 25380, 'creature_damage_max', '520'
    UNION ALL SELECT 25380, 'creature_tohit', '58'
    UNION ALL SELECT 25380, 'creature_xp', '5700'
    UNION ALL SELECT 25380, 'creature_social_group', 'Geonosian Laboratory'
    UNION ALL SELECT 25380, 'creature_group_assist', '1'
    UNION ALL SELECT 25380, 'Pack', '1'
    UNION ALL SELECT 25380, 'killer', '1'
    UNION ALL SELECT 25380, 'creature_attack_range', '16'
    UNION ALL SELECT 25380, 'armor_rating', 'Light'
    UNION ALL SELECT 25380, 'cat_armor_effectiveness.armor_eff_elemental_acid', '20'
    UNION ALL SELECT 25380, 'cat_armor_effectiveness.armor_eff_blast', '20'
    UNION ALL SELECT 25380, 'cat_armor_effectiveness.armor_eff_elemental_cold', '20'
    UNION ALL SELECT 25380, 'cat_armor_vulnerability.armor_eff_elemental_electrical', '-'
    UNION ALL SELECT 25380, 'cat_armor_special_protection.armor_eff_energy', '30'
    UNION ALL SELECT 25380, 'cat_armor_effectiveness.armor_eff_elemental_heat', '20'
    UNION ALL SELECT 25380, 'cat_armor_special_protection.armor_eff_kinetic', '30'
    UNION ALL SELECT 25380, 'cat_armor_vulnerability.armor_eff_restraint', '-'
    UNION ALL SELECT 25380, 'cat_armor_vulnerability.armor_eff_stun', '-'
    UNION ALL SELECT 25380, 'creature_weapon', 'object/weapon/ranged/droid/shared_droid_droideka_ranged.iff'
    UNION ALL SELECT 25380, 'creature_damage_max_range', '50'
    UNION ALL SELECT 25381, 'creature_health', '30000'
    UNION ALL SELECT 25381, 'creature_action', '30000'
    UNION ALL SELECT 25381, 'creature_mind', '30000'
    UNION ALL SELECT 25381, 'creature_constitution', '30000'
    UNION ALL SELECT 25381, 'creature_focus', '30000'
    UNION ALL SELECT 25381, 'creature_quickness', '30000'
    UNION ALL SELECT 25381, 'creature_stamina', '30000'
    UNION ALL SELECT 25381, 'creature_strength', '30000'
    UNION ALL SELECT 25381, 'creature_willpower', '30000'
    UNION ALL SELECT 25381, 'creature_ham_min', '27000'
    UNION ALL SELECT 25381, 'creature_ham_max', '33000'
    UNION ALL SELECT 25381, 'creature_is_roaming', '0'
    UNION ALL SELECT 25381, 'creature_is_aggressive', '1'
    UNION ALL SELECT 25381, 'creature_damage_min', '690'
    UNION ALL SELECT 25381, 'creature_damage_max', '1090'
    UNION ALL SELECT 25381, 'creature_tohit', '55'
    UNION ALL SELECT 25381, 'creature_xp', '37300'
    UNION ALL SELECT 25381, 'creature_social_group', 'Enhanced kwi'
    UNION ALL SELECT 25381, 'creature_group_assist', '1'
    UNION ALL SELECT 25381, 'Pack', '1'
    UNION ALL SELECT 25381, 'killer', '1'
    UNION ALL SELECT 25381, 'creature_attack_range', '5'
    UNION ALL SELECT 25381, 'armor_rating', 'Medium'
    UNION ALL SELECT 25381, 'cat_armor_effectiveness.armor_eff_elemental_acid', '5'
    UNION ALL SELECT 25381, 'cat_armor_effectiveness.armor_eff_blast', '5'
    UNION ALL SELECT 25381, 'cat_armor_effectiveness.armor_eff_elemental_cold', '5'
    UNION ALL SELECT 25381, 'cat_armor_effectiveness.armor_eff_elemental_electrical', '5'
    UNION ALL SELECT 25381, 'cat_armor_special_protection.armor_eff_energy', '40'
    UNION ALL SELECT 25381, 'cat_armor_special_protection.armor_eff_elemental_heat', '40'
    UNION ALL SELECT 25381, 'cat_armor_special_protection.armor_eff_kinetic', '40'
    UNION ALL SELECT 25381, 'cat_armor_effectiveness.armor_eff_restraint', '5'
    UNION ALL SELECT 25381, 'cat_armor_effectiveness.armor_eff_stun', '5'
    UNION ALL SELECT 25381, 'spec_atk_1', 'Stunning Strike'
    UNION ALL SELECT 25381, 'spec_atk_2', 'Intimidation Attack'
    UNION ALL SELECT 25381, 'stalking', '0'
    UNION ALL SELECT 25381, 'tamable', '0'
    UNION ALL SELECT 25381, 'Herd', '0'
    UNION ALL SELECT 25381, 'res_bone', 'Animal Bone'
    UNION ALL SELECT 25381, 'creature_bone_qty', '441'
    UNION ALL SELECT 25381, 'res_hide', 'Leathery Hide'
    UNION ALL SELECT 25381, 'creature_hide_qty', '441'
    UNION ALL SELECT 25381, 'res_meat', 'Herbivore Meat'
    UNION ALL SELECT 25381, 'creature_meat_qty', '441'
    UNION ALL SELECT 25382, 'creature_health', '35500'
    UNION ALL SELECT 25382, 'creature_action', '35500'
    UNION ALL SELECT 25382, 'creature_mind', '35500'
    UNION ALL SELECT 25382, 'creature_constitution', '35500'
    UNION ALL SELECT 25382, 'creature_focus', '35500'
    UNION ALL SELECT 25382, 'creature_quickness', '35500'
    UNION ALL SELECT 25382, 'creature_stamina', '35500'
    UNION ALL SELECT 25382, 'creature_strength', '35500'
    UNION ALL SELECT 25382, 'creature_willpower', '35500'
    UNION ALL SELECT 25382, 'creature_ham_min', '32000'
    UNION ALL SELECT 25382, 'creature_ham_max', '39000'
    UNION ALL SELECT 25382, 'creature_is_roaming', '0'
    UNION ALL SELECT 25382, 'creature_is_aggressive', '1'
    UNION ALL SELECT 25382, 'creature_damage_min', '715'
    UNION ALL SELECT 25382, 'creature_damage_max', '1140'
    UNION ALL SELECT 25382, 'creature_tohit', '55'
    UNION ALL SELECT 25382, 'creature_xp', '38500'
    UNION ALL SELECT 25382, 'creature_social_group', 'Enhanced gaping spider'
    UNION ALL SELECT 25382, 'creature_group_assist', '1'
    UNION ALL SELECT 25382, 'Pack', '1'
    UNION ALL SELECT 25382, 'killer', '1'
    UNION ALL SELECT 25382, 'creature_attack_range', '5'
    UNION ALL SELECT 25382, 'armor_rating', 'Medium'
    UNION ALL SELECT 25382, 'cat_armor_effectiveness.armor_eff_elemental_acid', '10'
    UNION ALL SELECT 25382, 'cat_armor_vulnerability.armor_eff_blast', '-'
    UNION ALL SELECT 25382, 'cat_armor_vulnerability.armor_eff_elemental_cold', '-'
    UNION ALL SELECT 25382, 'cat_armor_effectiveness.armor_eff_elemental_electrical', '10'
    UNION ALL SELECT 25382, 'cat_armor_effectiveness.armor_eff_energy', '10'
    UNION ALL SELECT 25382, 'cat_armor_special_protection.armor_eff_elemental_heat', '95'
    UNION ALL SELECT 25382, 'cat_armor_special_protection.armor_eff_kinetic', '50'
    UNION ALL SELECT 25382, 'cat_armor_effectiveness.armor_eff_restraint', '10'
    UNION ALL SELECT 25382, 'cat_armor_effectiveness.armor_eff_stun', '10'
    UNION ALL SELECT 25382, 'spec_atk_1', 'Strong Poison'
    UNION ALL SELECT 25382, 'spec_atk_2', 'Stunning Strike'
    UNION ALL SELECT 25382, 'stalking', '0'
    UNION ALL SELECT 25382, 'tamable', '0'
    UNION ALL SELECT 25382, 'Herd', '0'
    UNION ALL SELECT 25382, 'res_meat', 'Insect Meat'
    UNION ALL SELECT 25382, 'creature_meat_qty', '453'
    UNION ALL SELECT 25383, 'creature_health', '24500'
    UNION ALL SELECT 25383, 'creature_action', '24500'
    UNION ALL SELECT 25383, 'creature_mind', '24500'
    UNION ALL SELECT 25383, 'creature_constitution', '24500'
    UNION ALL SELECT 25383, 'creature_focus', '24500'
    UNION ALL SELECT 25383, 'creature_quickness', '24500'
    UNION ALL SELECT 25383, 'creature_stamina', '24500'
    UNION ALL SELECT 25383, 'creature_strength', '24500'
    UNION ALL SELECT 25383, 'creature_willpower', '24500'
    UNION ALL SELECT 25383, 'creature_ham_min', '22000'
    UNION ALL SELECT 25383, 'creature_ham_max', '27000'
    UNION ALL SELECT 25383, 'creature_is_roaming', '0'
    UNION ALL SELECT 25383, 'creature_is_aggressive', '1'
    UNION ALL SELECT 25383, 'creature_damage_min', '610'
    UNION ALL SELECT 25383, 'creature_damage_max', '930'
    UNION ALL SELECT 25383, 'creature_tohit', '55'
    UNION ALL SELECT 25383, 'creature_xp', '30100'
    UNION ALL SELECT 25383, 'creature_social_group', 'Enhanced kliknik'
    UNION ALL SELECT 25383, 'creature_group_assist', '1'
    UNION ALL SELECT 25383, 'Pack', '1'
    UNION ALL SELECT 25383, 'killer', '1'
    UNION ALL SELECT 25383, 'creature_attack_range', '5'
    UNION ALL SELECT 25383, 'armor_rating', 'Medium'
    UNION ALL SELECT 25383, 'cat_armor_effectiveness.armor_eff_elemental_acid', '0'
    UNION ALL SELECT 25383, 'cat_armor_effectiveness.armor_eff_blast', '0'
    UNION ALL SELECT 25383, 'cat_armor_vulnerability.armor_eff_elemental_cold', '-'
    UNION ALL SELECT 25383, 'cat_armor_effectiveness.armor_eff_elemental_electrical', '0'
    UNION ALL SELECT 25383, 'cat_armor_special_protection.armor_eff_energy', '35'
    UNION ALL SELECT 25383, 'cat_armor_special_protection.armor_eff_elemental_heat', '95'
    UNION ALL SELECT 25383, 'cat_armor_special_protection.armor_eff_kinetic', '35'
    UNION ALL SELECT 25383, 'cat_armor_effectiveness.armor_eff_restraint', '0'
    UNION ALL SELECT 25383, 'cat_armor_effectiveness.armor_eff_stun', '0'
    UNION ALL SELECT 25383, 'spec_atk_1', 'Stunning Strike'
    UNION ALL SELECT 25383, 'spec_atk_2', 'Area Attack'
    UNION ALL SELECT 25383, 'stalking', '0'
    UNION ALL SELECT 25383, 'tamable', '0'
    UNION ALL SELECT 25383, 'Herd', '0'
    UNION ALL SELECT 25383, 'res_hide', 'Scaley Hide'
    UNION ALL SELECT 25383, 'creature_hide_qty', '368'
    UNION ALL SELECT 25383, 'res_meat', 'Carnivore Meat'
    UNION ALL SELECT 25383, 'creature_meat_qty', '368'
    UNION ALL SELECT 25384, 'creature_health', '38000'
    UNION ALL SELECT 25384, 'creature_action', '38000'
    UNION ALL SELECT 25384, 'creature_mind', '38000'
    UNION ALL SELECT 25384, 'creature_constitution', '38000'
    UNION ALL SELECT 25384, 'creature_focus', '38000'
    UNION ALL SELECT 25384, 'creature_quickness', '38000'
    UNION ALL SELECT 25384, 'creature_stamina', '38000'
    UNION ALL SELECT 25384, 'creature_strength', '38000'
    UNION ALL SELECT 25384, 'creature_willpower', '38000'
    UNION ALL SELECT 25384, 'creature_ham_min', '34000'
    UNION ALL SELECT 25384, 'creature_ham_max', '42000'
    UNION ALL SELECT 25384, 'creature_is_roaming', '0'
    UNION ALL SELECT 25384, 'creature_is_aggressive', '1'
    UNION ALL SELECT 25384, 'creature_damage_min', '675'
    UNION ALL SELECT 25384, 'creature_damage_max', '1060'
    UNION ALL SELECT 25384, 'creature_tohit', '55'
    UNION ALL SELECT 25384, 'creature_xp', '39100'
    UNION ALL SELECT 25384, 'creature_social_group', 'Enhanced kliknik'
    UNION ALL SELECT 25384, 'creature_group_assist', '1'
    UNION ALL SELECT 25384, 'Pack', '1'
    UNION ALL SELECT 25384, 'killer', '1'
    UNION ALL SELECT 25384, 'creature_attack_range', '5'
    UNION ALL SELECT 25384, 'armor_rating', 'Medium'
    UNION ALL SELECT 25384, 'cat_armor_effectiveness.armor_eff_elemental_acid', '10'
    UNION ALL SELECT 25384, 'cat_armor_effectiveness.armor_eff_blast', '10'
    UNION ALL SELECT 25384, 'cat_armor_vulnerability.armor_eff_elemental_cold', '-'
    UNION ALL SELECT 25384, 'cat_armor_effectiveness.armor_eff_elemental_electrical', '10'
    UNION ALL SELECT 25384, 'cat_armor_special_protection.armor_eff_energy', '40'
    UNION ALL SELECT 25384, 'cat_armor_special_protection.armor_eff_elemental_heat', '95'
    UNION ALL SELECT 25384, 'cat_armor_special_protection.armor_eff_kinetic', '40'
    UNION ALL SELECT 25384, 'cat_armor_effectiveness.armor_eff_restraint', '10'
    UNION ALL SELECT 25384, 'cat_armor_effectiveness.armor_eff_stun', '10'
    UNION ALL SELECT 25384, 'spec_atk_1', 'Stunning Strike'
    UNION ALL SELECT 25384, 'spec_atk_2', 'Area Attack'
    UNION ALL SELECT 25384, 'stalking', '0'
    UNION ALL SELECT 25384, 'tamable', '0'
    UNION ALL SELECT 25384, 'Herd', '0'
    UNION ALL SELECT 25384, 'res_hide', 'Scaley Hide'
    UNION ALL SELECT 25384, 'creature_hide_qty', '459'
    UNION ALL SELECT 25384, 'res_meat', 'Carnivore Meat'
    UNION ALL SELECT 25384, 'creature_meat_qty', '459'
  ) v INNER JOIN attributes a ON (a.name = v.name);

-- things
INSERT IGNORE INTO item_types (id, object_string, stf_name, stf_file, stf_detail_name, stf_detail_file, bazaar_category, equipSlots, equipRestrictions, complete, b_isSitable, container) VALUES
  (9731, 'object/tangible/loot/dungeon/geonosian_mad_bunker/shared_passkey.iff', 'biogenic_passkey', 'item_n', 'biogenic_passkey', 'item_d', 8205, '0', 0, 'No', 0, 0),
  (9732, 'object/tangible/loot/dungeon/geonosian_mad_bunker/shared_engineering_datapad.iff', 'biogenic_engineering_datapad', 'item_n', 'biogenic_engineering_datapad', 'item_d', 8205, '0', 0, 'No', 0, 0),
  (9733, 'object/tangible/loot/dungeon/geonosian_mad_bunker/shared_engineering_key.iff', 'biogenic_engineering_key', 'item_n', 'biogenic_engineering_key', 'item_d', 8205, '0', 0, 'No', 0, 0),
  (9734, 'object/tangible/loot/dungeon/geonosian_mad_bunker/shared_relic_gbb_chemical_tab.iff', 'relic_gbb_chemical_tab', 'item_n', 'relic_gbb_chemical_tab', 'item_d', 8205, '0', 0, 'No', 0, 0),
  (9735, 'object/tangible/loot/dungeon/geonosian_mad_bunker/shared_relic_gbb_data_tab.iff', 'relic_gbb_data_tab', 'item_n', 'relic_gbb_data_tab', 'item_d', 8205, '0', 0, 'No', 0, 0),
  (9736, 'object/tangible/loot/dungeon/geonosian_mad_bunker/shared_relic_gbb_honey_carafe.iff', 'relic_gbb_honey_carafe', 'item_n', 'relic_gbb_honey_carafe', 'item_d', 8205, '0', 0, 'No', 0, 0),
  (9737, 'object/tangible/loot/dungeon/geonosian_mad_bunker/shared_relic_gbb_ration_kit.iff', 'relic_gbb_ration_kit', 'item_n', 'relic_gbb_ration_kit', 'item_d', 8205, '0', 0, 'No', 0, 0),
  (9738, 'object/tangible/loot/dungeon/geonosian_mad_bunker/shared_relic_gbb_small_ball.iff', 'relic_gbb_small_ball', 'item_n', 'relic_gbb_small_ball', 'item_d', 8205, '0', 0, 'No', 0, 0),
  (9739, 'object/tangible/loot/dungeon/geonosian_mad_bunker/shared_relic_gbb_spice_container.iff', 'relic_gbb_spice_container', 'item_n', 'relic_gbb_spice_container', 'item_d', 8205, '0', 0, 'No', 0, 0),
  (9740, 'object/tangible/loot/dungeon/geonosian_mad_bunker/shared_relic_gbb_tech_kit.iff', 'relic_gbb_tech_kit', 'item_n', 'relic_gbb_tech_kit', 'item_d', 8205, '0', 0, 'No', 0, 0);

INSERT IGNORE INTO item_family_attribute_defaults (item_type_id, attribute_id, family_id, attribute_value, attribute_value_max, attribute_order, attribute_type)
  SELECT v.id, a.id, 9, v.value, '', IF(a.name = 'volume', 3, 5), 0 FROM (
    SELECT 9731 AS id, 'volume' AS name, '1' AS value
    UNION ALL SELECT 9731, 'original_name', '@item_n:biogenic_passkey'
    UNION ALL SELECT 9732, 'volume', '1'
    UNION ALL SELECT 9732, 'original_name', '@item_n:biogenic_engineering_datapad'
    UNION ALL SELECT 9733, 'volume', '1'
    UNION ALL SELECT 9733, 'original_name', '@item_n:biogenic_engineering_key'
    UNION ALL SELECT 9734, 'volume', '1'
    UNION ALL SELECT 9734, 'original_name', '@item_n:relic_gbb_chemical_tab'
    UNION ALL SELECT 9735, 'volume', '1'
    UNION ALL SELECT 9735, 'original_name', '@item_n:relic_gbb_data_tab'
    UNION ALL SELECT 9736, 'volume', '1'
    UNION ALL SELECT 9736, 'original_name', '@item_n:relic_gbb_honey_carafe'
    UNION ALL SELECT 9737, 'volume', '1'
    UNION ALL SELECT 9737, 'original_name', '@item_n:relic_gbb_ration_kit'
    UNION ALL SELECT 9738, 'volume', '1'
    UNION ALL SELECT 9738, 'original_name', '@item_n:relic_gbb_small_ball'
    UNION ALL SELECT 9739, 'volume', '1'
    UNION ALL SELECT 9739, 'original_name', '@item_n:relic_gbb_spice_container'
    UNION ALL SELECT 9740, 'volume', '1'
    UNION ALL SELECT 9740, 'original_name', '@item_n:relic_gbb_tech_kit'
  ) v INNER JOIN attributes a ON (a.name = v.name);

-- parts for crafters, out of the animals
INSERT IGNORE INTO item_types (id, object_string, stf_name, stf_file, stf_detail_name, stf_detail_file, bazaar_category, equipSlots, equipRestrictions, complete, b_isSitable, container) VALUES
  (9741, 'object/tangible/component/weapon/shared_acklay_bone_reinforcement_core.iff', 'acklay_bone_reinforcement_core', 'craft_weapon_ingredients_n', 'acklay_bone_reinforcement_core', 'craft_weapon_ingredients_d', 262152, '0', 0, 'No', 0, 0),
  (9742, 'object/tangible/component/armor/shared_armor_segment_padded_acklay.iff', 'armor_segment_padded_acklay', 'craft_clothing_ingredients_n', 'armor_segment_padded_acklay', 'craft_clothing_ingredients_d', 262145, '0', 0, 'No', 0, 0),
  (9743, 'object/tangible/component/munition/shared_acklay_venom.iff', 'acklay_venom', 'craft_munition_ingredients_n', 'acklay_venom', 'craft_munition_ingredients_d', 262150, '0', 0, 'No', 0, 0),
  (9744, 'object/tangible/component/armor/shared_armor_segment_chitin_kliknick.iff', 'armor_segment_chitin_kliknick', 'craft_clothing_ingredients_n', 'armor_segement_chitin_kliknick', 'craft_clothing_ingredients_d', 262145, '0', 0, 'No', 0, 0),
  (9745, 'object/tangible/component/armor/shared_armor_segment_chitin_kliknick_adv.iff', 'armor_segment_chitin_kliknick_adv', 'craft_armor_ingredients_n', 'armor_segment_chitin_kliknick_adv', 'craft_armor_ingredients_d', 262145, '0', 0, 'No', 0, 0),
  (9746, 'object/tangible/component/munition/shared_kliknick_gland.iff', 'kliknick_gland', 'craft_munition_ingredients_n', 'kliknick_gland', 'craft_munition_ingredients_d', 262150, '0', 0, 'No', 0, 0),
  (9747, 'object/tangible/component/weapon/shared_spider_spine.iff', 'spider_fang', 'craft_weapon_ingredients_n', 'spider_fang', 'craft_weapon_ingredients_d', 262153, '0', 0, 'No', 0, 0),
  (9748, 'object/tangible/component/chemistry/shared_spider_venom.iff', 'spider_venom', 'craft_chemical_ingredients_n', 'spider_venom', 'craft_chemical_ingredients_d', 262146, '0', 0, 'No', 0, 0);

INSERT IGNORE INTO item_family_attribute_defaults (item_type_id, attribute_id, family_id, attribute_value, attribute_value_max, attribute_order, attribute_type)
  SELECT v.id, a.id, 13, v.value, '', IF(a.name = 'volume', 3, 5), 0 FROM (
    SELECT 9741 AS id, 'volume' AS name, '1' AS value
    UNION ALL SELECT 9741, 'original_name', '@craft_weapon_ingredients_n:acklay_bone_reinforcement_core'
    UNION ALL SELECT 9741, 'mindamage', '65'
    UNION ALL SELECT 9741, 'maxdamage', '65'
    UNION ALL SELECT 9742, 'volume', '1'
    UNION ALL SELECT 9742, 'original_name', '@craft_clothing_ingredients_n:armor_segment_padded_acklay'
    UNION ALL SELECT 9742, 'armor_effectiveness', '11'
    UNION ALL SELECT 9742, 'armor_integrity', '15000'
    UNION ALL SELECT 9742, 'cat_armor_special_protection.armor_eff_energy', '10%'
    UNION ALL SELECT 9742, 'cat_armor_special_protection.armor_eff_elemental_heat', '10%'
    UNION ALL SELECT 9743, 'volume', '1'
    UNION ALL SELECT 9743, 'original_name', '@craft_munition_ingredients_n:acklay_venom'
    UNION ALL SELECT 9744, 'volume', '1'
    UNION ALL SELECT 9744, 'original_name', '@craft_clothing_ingredients_n:armor_segment_chitin_kliknick'
    UNION ALL SELECT 9744, 'armor_effectiveness', '3'
    UNION ALL SELECT 9744, 'armor_integrity', '500'
    UNION ALL SELECT 9744, 'armor_health_encumbrance', '-7'
    UNION ALL SELECT 9744, 'armor_action_encumbrance', '-7'
    UNION ALL SELECT 9744, 'armor_mind_encumbrance', '-7'
    UNION ALL SELECT 9745, 'volume', '1'
    UNION ALL SELECT 9745, 'original_name', '@craft_armor_ingredients_n:armor_segment_chitin_kliknick_adv'
    UNION ALL SELECT 9745, 'armor_effectiveness', '16'
    UNION ALL SELECT 9745, 'armor_integrity', '6550'
    UNION ALL SELECT 9745, 'armor_health_encumbrance', '-18'
    UNION ALL SELECT 9745, 'armor_action_encumbrance', '-8'
    UNION ALL SELECT 9745, 'armor_mind_encumbrance', '-10'
    UNION ALL SELECT 9746, 'volume', '1'
    UNION ALL SELECT 9746, 'original_name', '@craft_munition_ingredients_n:kliknick_gland'
    UNION ALL SELECT 9746, 'mindamage', '20'
    UNION ALL SELECT 9746, 'maxdamage', '50'
    UNION ALL SELECT 9746, 'woundchance', '10'
    UNION ALL SELECT 9747, 'volume', '1'
    UNION ALL SELECT 9747, 'original_name', '@craft_weapon_ingredients_n:spider_fang'
    UNION ALL SELECT 9747, 'maxdamage', '15'
    UNION ALL SELECT 9747, 'attackspeed', '-1'
    UNION ALL SELECT 9747, 'attackhealthcost', '-4'
    UNION ALL SELECT 9748, 'volume', '1'
    UNION ALL SELECT 9748, 'original_name', '@craft_chemical_ingredients_n:spider_venom'
    UNION ALL SELECT 9748, 'power', '90'
  ) v INNER JOIN attributes a ON (a.name = v.name);

-- Things that are there since migration 243, and what they add (weaponsmiths' lists of 2004, swganh wiki).
INSERT IGNORE INTO item_family_attribute_defaults (family_id, item_type_id, attribute_id, attribute_value, attribute_value_max, attribute_order, attribute_type)
  SELECT 13, i.id, a.id, v.value, '', 5, 0 FROM (
    SELECT 'object/tangible/component/weapon/shared_geonosian_sword_core.iff' AS template, 'mindamage' AS name, '25' AS value
    UNION ALL SELECT 'object/tangible/component/weapon/shared_geonosian_sword_core.iff', 'maxdamage', '25'
    UNION ALL SELECT 'object/tangible/component/weapon/shared_geonosian_sword_core.iff', 'attackspeed', '-4'
    UNION ALL SELECT 'object/tangible/component/weapon/shared_geonosian_sword_core.iff', 'woundchance', '10'
    UNION ALL SELECT 'object/tangible/component/weapon/shared_geonosian_sword_core.iff', 'midrangemod', '20'
    UNION ALL SELECT 'object/tangible/component/weapon/shared_geonosian_sword_core.iff', 'attackhealthcost', '10'
    UNION ALL SELECT 'object/tangible/component/weapon/shared_geonosian_sword_core.iff', 'attackactioncost', '10'
    UNION ALL SELECT 'object/tangible/component/weapon/shared_geonosian_sword_core.iff', 'attackmindcost', '10'
    UNION ALL SELECT 'object/tangible/component/weapon/shared_geonosian_reinforcement_core.iff', 'mindamage', '25'
    UNION ALL SELECT 'object/tangible/component/weapon/shared_geonosian_reinforcement_core.iff', 'maxdamage', '25'
    UNION ALL SELECT 'object/tangible/component/weapon/shared_geonosian_reinforcement_core.iff', 'attackspeed', '-4'
    UNION ALL SELECT 'object/tangible/component/weapon/shared_geonosian_reinforcement_core.iff', 'woundchance', '10'
    UNION ALL SELECT 'object/tangible/component/weapon/shared_geonosian_reinforcement_core.iff', 'midrangemod', '20'
    UNION ALL SELECT 'object/tangible/component/weapon/shared_geonosian_reinforcement_core.iff', 'attackhealthcost', '10'
    UNION ALL SELECT 'object/tangible/component/weapon/shared_geonosian_reinforcement_core.iff', 'attackactioncost', '10'
    UNION ALL SELECT 'object/tangible/component/weapon/shared_geonosian_reinforcement_core.iff', 'attackmindcost', '10'
    UNION ALL SELECT 'object/tangible/component/weapon/shared_geonosian_power_cube_red.iff', 'attackhealthcost', '-4'
    UNION ALL SELECT 'object/tangible/component/weapon/shared_geonosian_power_cube_red.iff', 'attackactioncost', '-4'
    UNION ALL SELECT 'object/tangible/component/weapon/shared_geonosian_power_cube_red.iff', 'attackmindcost', '-4'
  ) v INNER JOIN item_types i ON (i.object_string = v.template) INNER JOIN attributes a ON (a.name = v.name);

INSERT IGNORE INTO conversations (id, description) VALUES
  (2921, 'the Geonosian laboratory: madman'),
  (2922, 'the Geonosian laboratory: security'),
  (2923, 'the Geonosian laboratory: digger'),
  (2924, 'the Geonosian laboratory: engineer'),
  (2925, 'the Geonosian laboratory: assistant'),
  (2926, 'the Geonosian laboratory: scientist'),
  (2927, 'the Geonosian laboratory: lab one'),
  (2928, 'the Geonosian laboratory: lab two'),
  (2929, 'the Geonosian laboratory: guilty'),
  (2930, 'the Geonosian laboratory: dying'),
  (2931, 'the Geonosian laboratory: imperial herald'),
  (2932, 'the Geonosian laboratory: rebel herald'),
  (2933, 'the Geonosian laboratory: miner');

INSERT IGNORE INTO conversation_options (id, customText, stf_file, stf_variable, event, pageLink) VALUES
  (308001, '', 'conversation/biogenic_crazyguy', 's_f6dd63d', 0, 2),
  (308002, '', 'conversation/biogenic_crazyguy', 's_5d16248c', 0, 3),
  (308003, '', 'conversation/biogenic_crazyguy', 's_e5f4a149', 0, 4),
  (308004, '', 'conversation/biogenic_crazyguy', 's_e34d6272', 0, 5),
  (308005, '', 'conversation/biogenic_crazyguy', 's_564ba87', 0, 6),
  (308006, '', 'conversation/biogenic_crazyguy', 's_c182d8fb', 0, 7),
  (308007, '', 'conversation/biogenic_crazyguy', 's_9c653067', 0, 6),
  (308008, '', 'conversation/biogenic_crazyguy', 's_a8cf80a2', 0, 7),
  (308009, '', 'conversation/biogenic_crazyguy', 's_d87072f3', 0, 8),
  (308010, '', 'conversation/biogenic_crazyguy', 's_be321a24', 0, 7),
  (308011, '', 'conversation/biogenic_crazyguy', 's_64bc92a0', 0, 8),
  (308012, '', 'conversation/biogenic_crazyguy', 's_70a572af', 0, 7),
  (308013, '', 'conversation/biogenic_crazyguy', 's_1c8bddbb', 0, 10),
  (308014, '', 'conversation/biogenic_crazyguy', 's_64bc92a0', 0, 8),
  (308015, '', 'conversation/biogenic_crazyguy', 's_a8cf80a2', 0, 7),
  (308016, '', 'conversation/biogenic_crazyguy', 's_e1fbb5ed', 0, 9),
  (308017, '', 'conversation/biogenic_crazyguy', 's_daa5a74d', 0, 7),
  (308018, '', 'conversation/biogenic_crazyguy', 's_1c8bddbb', 0, 10),
  (308019, '', 'conversation/biogenic_crazyguy', 's_20413fbf', 0, 7),
  (308020, '', 'conversation/biogenic_crazyguy', 's_fd7a670e', 0, 11),
  (308021, '', 'conversation/biogenic_crazyguy', 's_d5e04dc5', 0, 12),
  (308022, '', 'conversation/biogenic_crazyguy', 's_3157939', 0, 7),
  (308023, '', 'conversation/biogenic_crazyguy', 's_6b830d', 0, 13),
  (308024, '', 'conversation/biogenic_crazyguy', 's_fd7a670e', 0, 11),
  (308025, '', 'conversation/biogenic_crazyguy', 's_f0a82cfa', 0, 7),
  (308026, '', 'conversation/biogenic_crazyguy', 's_a64c5d9e', 0, 21),
  (308027, '', 'conversation/biogenic_crazyguy', 's_9499432', 0, 7),
  (308028, '', 'conversation/biogenic_crazyguy', 's_cc90aebb', 0, 7),
  (308029, '', 'conversation/biogenic_securitytech', 's_a35c0e94', 0, 2),
  (308030, '', 'conversation/biogenic_securitytech', 's_d7b11a2', 0, 2),
  (308031, '', 'conversation/biogenic_securitytech', 's_55b3a778', 0, 3),
  (308032, '', 'conversation/biogenic_securitytech', 's_367aaeab', 0, 4),
  (308033, '', 'conversation/biogenic_securitytech', 's_2ba5e1a3', 0, 3),
  (308034, '', 'conversation/biogenic_securitytech', 's_c9c438be', 0, 9),
  (308035, '', 'conversation/biogenic_securitytech', 's_e8b00610', 0, 4),
  (308036, '', 'conversation/biogenic_securitytech', 's_bdace841', 0, 5),
  (308037, '', 'conversation/biogenic_securitytech', 's_77c97efc', 0, 6),
  (308038, '', 'conversation/biogenic_securitytech', 's_28594fa2', 0, 7),
  (308039, '', 'conversation/biogenic_securitytech', 's_db64ccb5', 0, 4),
  (308040, '', 'conversation/biogenic_securitytech', 's_c9c438be', 0, 9),
  (308041, '', 'conversation/biogenic_securitytech', 's_77c97efc', 0, 6),
  (308042, '', 'conversation/biogenic_securitytech', 's_28594fa2', 0, 7),
  (308043, '', 'conversation/biogenic_securitytech', 's_83dc19a', 0, 8),
  (308044, '', 'conversation/biogenic_securitytech', 's_2ea369ee', 0, 12),
  (308045, '', 'conversation/biogenic_securitytech', 's_83dc19a', 0, 8),
  (308046, '', 'conversation/biogenic_securitytech', 's_3f226fbc', 0, 13),
  (308047, '', 'conversation/biogenic_securitytech', 's_8cd04dbf', 0, 10),
  (308048, '', 'conversation/biogenic_securitytech', 's_1ea74b0a', 0, 9),
  (308049, '', 'conversation/biogenic_securitytech', 's_4a0eda9c', 0, 13),
  (308050, '', 'conversation/biogenic_securitytech', 's_8cd04dbf', 0, 10),
  (308051, '', 'conversation/biogenic_securitytech', 's_77c97efc', 0, 6),
  (308052, '', 'conversation/biogenic_securitytech', 's_28594fa2', 0, 7),
  (308053, '', 'conversation/biogenic_securitytech', 's_1ea74b0a', 0, 11),
  (308054, '', 'conversation/biogenic_securitytech', 's_1ea74b0a', 0, 11),
  (308055, '', 'conversation/biogenic_securitytech', 's_e32d6faf', 0, 14),
  (308056, '', 'conversation/biogenic_securitytech', 's_4a0eda9c', 0, 13),
  (308057, '', 'conversation/biogenic_securitytech', 's_8cd04dbf', 0, 10),
  (308058, '', 'conversation/biogenic_securitytech', 's_e32d6faf', 0, 14),
  (308059, '', 'conversation/biogenic_securitytech', 's_4a0eda9c', 0, 13),
  (308060, '', 'conversation/biogenic_securitytech', 's_2ea369ee', 0, 12),
  (308061, '', 'conversation/biogenic_securitytech', 's_a57fff7e', 0, 21),
  (308062, '', 'conversation/biogenic_securitytech', 's_4bf538ac', 0, 10),
  (308063, '', 'conversation/biogenic_securitytech', 's_4e67874f', 0, 11),
  (308064, '', 'conversation/biogenic_securitytech', 's_5147321f', 0, 13),
  (308065, '', 'conversation/biogenic_construction', 's_e4b06f76', 0, 2),
  (308066, '', 'conversation/biogenic_construction', 's_355bc632', 0, 3),
  (308067, '', 'conversation/biogenic_construction', 's_5fe23666', 0, 4),
  (308068, '', 'conversation/biogenic_construction', 's_355bc632', 0, 3),
  (308069, '', 'conversation/biogenic_construction', 's_c30b797d', 0, 5),
  (308070, '', 'conversation/biogenic_construction', 's_c30b797d', 0, 5),
  (308071, '', 'conversation/biogenic_construction', 's_e4b06f76', 0, 5),
  (308072, '', 'conversation/biogenic_construction', 's_add15db6', 0, 6),
  (308073, '', 'conversation/biogenic_construction', 's_82e89d37', 0, 6),
  (308074, '', 'conversation/biogenic_construction', 's_add15db6', 0, 6),
  (308075, '', 'conversation/biogenic_engineertech', 's_428087e9', 0, 2),
  (308076, '', 'conversation/biogenic_engineertech', 's_56fde3ca', 0, 3),
  (308077, '', 'conversation/biogenic_engineertech', 's_99c2fa91', 0, 2),
  (308078, '', 'conversation/biogenic_engineertech', 's_9d6ccb86', 0, 9),
  (308079, '', 'conversation/biogenic_engineertech', 's_30c757f6', 0, 4),
  (308080, '', 'conversation/biogenic_engineertech', 's_a767cb3c', 0, 7),
  (308081, '', 'conversation/biogenic_engineertech', 's_926a3bb3', 0, 9),
  (308082, '', 'conversation/biogenic_engineertech', 's_30c757f6', 0, 4),
  (308083, '', 'conversation/biogenic_engineertech', 's_dc2e08dd', 0, 7),
  (308084, '', 'conversation/biogenic_engineertech', 's_bf0dd8c0', 0, 9),
  (308085, '', 'conversation/biogenic_engineertech', 's_dd67013', 0, 5),
  (308086, '', 'conversation/biogenic_engineertech', 's_a767cb3c', 0, 7),
  (308087, '', 'conversation/biogenic_engineertech', 's_eb038dde', 0, 6),
  (308088, '', 'conversation/biogenic_engineertech', 's_a767cb3c', 0, 7),
  (308089, '', 'conversation/biogenic_engineertech', 's_c1eda1a3', 0, 9),
  (308090, '', 'conversation/biogenic_engineertech', 's_d2de343f', 0, 8),
  (308091, '', 'conversation/biogenic_engineertech', 's_bf0dd8c0', 0, 10),
  (308092, '', 'conversation/biogenic_engineertech', 's_d2de343f', 0, 8),
  (308093, '', 'conversation/biogenic_engineertech', 's_d7f1b726', 0, 11),
  (308094, '', 'conversation/biogenic_engineertech', 's_bf0dd8c0', 0, 10),
  (308095, '', 'conversation/biogenic_engineertech', 's_df0aaba0', 0, 12),
  (308096, '', 'conversation/biogenic_engineertech', 's_b3d8b98a', 0, 11),
  (308097, '', 'conversation/biogenic_engineertech', 's_b3d8b98a', 0, 11),
  (308098, '', 'conversation/biogenic_engineertech', 's_a7b6a9c7', 305, 21),
  (308099, '', 'conversation/biogenic_engineertech', 's_da5959ed', 305, 22),
  (308100, '', 'conversation/biogenic_engineertech', 's_cd2b08bc', 0, 23),
  (308101, '', 'conversation/biogenic_engineertech', 's_df0aaba0', 0, 24),
  (308102, '', 'conversation/biogenic_engineertech', 's_cd2b08bc', 0, 23),
  (308103, '', 'conversation/biogenic_engineertech', 's_cd2b08bc', 0, 23),
  (308104, '', 'conversation/biogenic_engineertech', 's_27707b65', 0, 31),
  (308105, '', 'conversation/biogenic_assistant', 's_ea2d9bb0', 0, 2),
  (308106, '', 'conversation/biogenic_assistant', 's_82bc35bf', 0, 3),
  (308107, '', 'conversation/biogenic_assistant', 's_89ca9e86', 304, 6),
  (308108, '', 'conversation/biogenic_assistant', 's_81b17df9', 0, 9),
  (308109, '', 'conversation/biogenic_assistant', 's_82bc35bf', 0, 3),
  (308110, '', 'conversation/biogenic_assistant', 's_761ee240', 304, 5),
  (308111, '', 'conversation/biogenic_assistant', 's_eeaf9e0b', 0, 9),
  (308112, '', 'conversation/biogenic_assistant', 's_ea2d9bb0', 0, 2),
  (308113, '', 'conversation/biogenic_assistant', 's_950188fd', 0, 4),
  (308114, '', 'conversation/biogenic_assistant', 's_81b17df9', 0, 9),
  (308115, '', 'conversation/biogenic_assistant', 's_33eb85b5', 304, 7),
  (308116, '', 'conversation/biogenic_assistant', 's_eeaf9e0b', 0, 9),
  (308117, '', 'conversation/biogenic_assistant', 's_457410bd', 0, 10),
  (308118, '', 'conversation/biogenic_assistant', 's_457410bd', 0, 10),
  (308119, '', 'conversation/biogenic_assistant', 's_114e560', 0, 10),
  (308120, '', 'conversation/biogenic_assistant', 's_457410bd', 0, 10),
  (308121, '', 'conversation/biogenic_scientist_human', 's_dc4694a0', 0, 2),
  (308122, '', 'conversation/biogenic_scientist_human', 's_3c5b4784', 0, 3),
  (308123, '', 'conversation/biogenic_scientist_human', 's_e79d7d15', 0, 2),
  (308124, '', 'conversation/biogenic_scientist_human', 's_1c8bddbb', 307, 4),
  (308125, '', 'conversation/biogenic_scientist_human', 's_7516dec7', 0, 5),
  (308126, '', 'conversation/biogenic_scientist_human', 's_1c8bddbb', 307, 4),
  (308127, '', 'conversation/biogenic_scientist_human', 's_46b9a9b7', 0, 6),
  (308128, '', 'conversation/biogenic_scientist_human', 's_f891f03f', 0, 7),
  (308129, '', 'conversation/biogenic_scientist_human', 's_4136c2df', 0, 7),
  (308130, '', 'conversation/biogenic_scientist_human', 's_e79d7d15', 307, 7),
  (308131, '', 'conversation/biogenic_scientist_human', 's_c28dc6ef', 0, 6),
  (308132, '', 'conversation/biogenic_scientist_human', 's_259e4732', 0, 8),
  (308133, '', 'conversation/biogenic_scientist_human', 's_a2a14f83', 0, 9),
  (308134, '', 'conversation/biogenic_scientist_human', 's_259e4732', 0, 8),
  (308135, '', 'conversation/biogenic_scientist_human', 's_a2a14f83', 0, 9),
  (308136, '', 'conversation/biogenic_scientist_generic_01', 's_e2ab2c6d', 0, 2),
  (308137, '', 'conversation/biogenic_scientist_generic_01', 's_cc366e42', 0, 3),
  (308138, '', 'conversation/biogenic_scientist_generic_01', 's_4f78511c', 0, 7),
  (308139, '', 'conversation/biogenic_scientist_generic_01', 's_431dec6f', 0, 5),
  (308140, '', 'conversation/biogenic_scientist_generic_01', 's_a5b3f77', 0, 4),
  (308141, '', 'conversation/biogenic_scientist_generic_01', 's_4d153d91', 0, 7),
  (308142, '', 'conversation/biogenic_scientist_generic_01', 's_e2ab2c6d', 0, 2),
  (308143, '', 'conversation/biogenic_scientist_generic_01', 's_1e9bb201', 0, 5),
  (308144, '', 'conversation/biogenic_scientist_generic_01', 's_432d5b3d', 0, 6),
  (308145, '', 'conversation/biogenic_scientist_generic_02', 's_138d31dc', 0, 2),
  (308146, '', 'conversation/biogenic_scientist_generic_02', 's_f2a471b5', 0, 3),
  (308147, '', 'conversation/biogenic_scientist_generic_02', 's_8da0f5e3', 0, 4),
  (308148, '', 'conversation/biogenic_scientist_generic_02', 's_f89f44ba', 0, 5),
  (308149, '', 'conversation/biogenic_scientist_generic_02', 's_787513b2', 0, 6),
  (308150, '', 'conversation/biogenic_scientist_generic_02', 's_3cfc62f2', 0, 2),
  (308151, '', 'conversation/biogenic_scientist_generic_02', 's_8da0f5e3', 0, 4),
  (308152, '', 'conversation/biogenic_scientist_generic_02', 's_ff058355', 0, 2),
  (308153, '', 'conversation/biogenic_scientist_generic_02', 's_a31ce3f3', 0, 7),
  (308154, '', 'conversation/biogenic_scientist_generic_03', 's_87bb58ec', 0, 2),
  (308155, '', 'conversation/biogenic_scientist_generic_03', 's_e82d7c74', 0, 3),
  (308156, '', 'conversation/biogenic_scientist_generic_03', 's_95fa4e8', 0, 6),
  (308157, '', 'conversation/biogenic_scientist_generic_03', 's_5b104c75', 0, 4),
  (308158, '', 'conversation/biogenic_scientist_generic_03', 's_b4e9b11d', 0, 5),
  (308159, '', 'conversation/biogenic_scientist_generic_03', 's_5b104c75', 0, 4),
  (308160, '', 'conversation/biogenic_scientist_generic_03', 's_b4e9b11d', 0, 5),
  (308161, '', 'conversation/biogenic_scientist_generic_03', 's_5b104c75', 0, 4),
  (308162, '', 'conversation/biogenic_scientist_geonosian', 's_f612da3', 0, 2),
  (308163, '', 'conversation/biogenic_scientist_geonosian', 's_720b306c', 0, 3),
  (308164, '', 'conversation/biogenic_scientist_geonosian', 's_4c6bb27a', 308, 5),
  (308165, '', 'conversation/biogenic_scientist_geonosian', 's_52a88e99', 308, 5),
  (308166, '', 'conversation/biogenic_scientist_geonosian', 's_4c6bb27a', 308, 5),
  (308167, '', 'conversation/biogenic_scientist_geonosian', 's_52a88e99', 308, 5),
  (308168, '', 'conversation/biogenic_scientist_geonosian', 's_ab9b9023', 0, 0),
  (308169, '', 'conversation/biogenic_herald_02', 's_d029dd34', 0, 2),
  (308170, '', 'conversation/biogenic_herald_02', 's_66a4dded', 0, 6),
  (308171, '', 'conversation/biogenic_herald_02', 's_8d4bd762', 0, 3),
  (308172, '', 'conversation/biogenic_herald_02', 's_657f5904', 0, 7),
  (308173, '', 'conversation/biogenic_herald_02', 's_d736fda3', 0, 4),
  (308174, '', 'conversation/biogenic_herald_02', 's_edb238bc', 0, 4),
  (308175, '', 'conversation/biogenic_herald_02', 's_373c8ad', 0, 5),
  (308176, '', 'conversation/biogenic_herald_02', 's_678d7eec', 0, 8),
  (308177, '', 'conversation/biogenic_herald_02', 's_9326b612', 0, 9),
  (308178, '', 'conversation/biogenic_herald_02', 's_9288900f', 0, 9),
  (308179, '', 'conversation/biogenic_herald_03', 's_c2f063ae', 0, 2),
  (308180, '', 'conversation/biogenic_herald_03', 's_e35ee05f', 0, 7),
  (308181, '', 'conversation/biogenic_herald_03', 's_9e41444d', 0, 3),
  (308182, '', 'conversation/biogenic_herald_03', 's_f8365ece', 0, 4),
  (308183, '', 'conversation/biogenic_herald_03', 's_b3ba542c', 0, 7),
  (308184, '', 'conversation/biogenic_herald_03', 's_f8365ece', 0, 4),
  (308185, '', 'conversation/biogenic_herald_03', 's_2b10b66c', 0, 5),
  (308186, '', 'conversation/biogenic_herald_03', 's_1b751405', 0, 6),
  (308187, '', 'conversation/biogenic_herald_dealer', 's_321d898b', 0, 2),
  (308188, '', 'conversation/biogenic_herald_dealer', 's_e13e9abc', 0, 7),
  (308189, '', 'conversation/biogenic_herald_dealer', 's_e4e38e80', 0, 20),
  (308190, '', 'conversation/biogenic_herald_dealer', 's_b1be0157', 0, 3),
  (308191, '', 'conversation/biogenic_herald_dealer', 's_7828a8aa', 0, 5),
  (308192, '', 'conversation/biogenic_herald_dealer', 's_1f5ef4a0', 0, 4),
  (308193, '', 'conversation/biogenic_herald_dealer', 's_aa4a4ec4', 0, 6),
  (308194, '', 'conversation/biogenic_herald_dealer', 's_7828a8aa', 0, 5),
  (308195, '', 'conversation/biogenic_herald_dealer', 's_aa4a4ec4', 0, 6),
  (308196, '', 'conversation/biogenic_herald_dealer', 's_e13e9abc', 0, 7),
  (308197, '', 'conversation/biogenic_herald_dealer', 's_7828a8aa', 0, 5),
  (308198, '', 'conversation/biogenic_herald_dealer', 's_5c031163', 0, 20),
  (308199, '', 'conversation/biogenic_herald_dealer', 's_c0036582', 0, 8),
  (308200, '', 'conversation/biogenic_herald_dealer', 's_674fdb0a', 0, 9),
  (308201, '', 'conversation/biogenic_herald_dealer', 's_d78255c2', 0, 20),
  (308202, '', 'conversation/biogenic_herald_dealer', 's_7828a8aa', 0, 5),
  (308203, '', 'conversation/biogenic_herald_dealer', 's_d78255c2', 0, 20),
  (308204, '', 'conversation/biogenic_herald_dealer', 's_61f5ac3', 0, 10),
  (308205, '', 'conversation/biogenic_herald_dealer', 's_2608508b', 0, 20),
  (308206, '', 'conversation/biogenic_herald_dealer', 's_6ecc5ef7', 0, 11),
  (308207, '', 'conversation/biogenic_herald_dealer', 's_53fdb2c3', 0, 20),
  (308208, '', 'conversation/biogenic_herald_dealer', 's_6ecc5ef7', 0, 11),
  (308209, '', 'conversation/biogenic_herald_dealer', 's_53fdb2c3', 0, 20),
  (308210, '', 'conversation/biogenic_herald_dealer', 's_8d32acbf', 0, 11),
  (308211, '', 'conversation/biogenic_herald_dealer', 's_53fdb2c3', 0, 20),
  (308212, '', 'conversation/biogenic_herald_dealer', 's_e00ac98e', 0, 12),
  (308213, '', 'conversation/biogenic_herald_dealer', 's_72308e43', 0, 13),
  (308214, '', 'conversation/biogenic_herald_dealer', 's_1fc825af', 301, 15),
  (308215, '', 'conversation/biogenic_herald_dealer', 's_490e56dd', 0, 20),
  (308216, '', 'conversation/biogenic_herald_dealer', 's_113ae28f', 301, 14),
  (308217, '', 'conversation/biogenic_herald_dealer', 's_894992c6', 303, 16),
  (308218, '', 'conversation/biogenic_herald_dealer', 's_9c48be16', 0, 19),
  (308219, '', 'conversation/biogenic_herald_dealer', 's_52beeae8', 302, 0),
  (308220, '', 'conversation/biogenic_herald_dealer', 's_2b7c5c5a', 0, 17),
  (308221, '', 'conversation/biogenic_herald_dealer', 's_520ae1e7', 303, 16),
  (308222, '', 'conversation/biogenic_herald_dealer', 's_93f3969d', 0, 19),
  (308223, '', 'conversation/biogenic_herald_dealer', 's_113ae28f', 301, 14);

INSERT IGNORE INTO conversation_option_batches (id, option_id) VALUES
  (308001, 308001),
  (308001, 308002),
  (308001, 308003),
  (308002, 308004),
  (308002, 308005),
  (308002, 308006),
  (308003, 308007),
  (308003, 308008),
  (308004, 308009),
  (308004, 308010),
  (308005, 308011),
  (308005, 308012),
  (308006, 308013),
  (308006, 308014),
  (308006, 308015),
  (308007, 308016),
  (308007, 308017),
  (308008, 308018),
  (308008, 308019),
  (308009, 308020),
  (308009, 308021),
  (308009, 308022),
  (308010, 308023),
  (308011, 308024),
  (308011, 308025),
  (308012, 308026),
  (308012, 308027),
  (308013, 308028),
  (308014, 308029),
  (308014, 308030),
  (308014, 308031),
  (308014, 308032),
  (308015, 308033),
  (308015, 308034),
  (308015, 308035),
  (308016, 308036),
  (308016, 308037),
  (308016, 308038),
  (308016, 308039),
  (308017, 308040),
  (308017, 308041),
  (308017, 308042),
  (308018, 308043),
  (308018, 308044),
  (308019, 308045),
  (308019, 308046),
  (308020, 308047),
  (308020, 308048),
  (308020, 308049),
  (308021, 308050),
  (308021, 308051),
  (308021, 308052),
  (308021, 308053),
  (308022, 308054),
  (308022, 308055),
  (308022, 308056),
  (308023, 308057),
  (308023, 308058),
  (308023, 308059),
  (308024, 308060),
  (308025, 308061),
  (308025, 308062),
  (308025, 308063),
  (308025, 308064),
  (308026, 308065),
  (308026, 308066),
  (308026, 308067),
  (308027, 308068),
  (308027, 308069),
  (308028, 308070),
  (308028, 308071),
  (308029, 308072),
  (308030, 308073),
  (308030, 308074),
  (308031, 308075),
  (308031, 308076),
  (308031, 308077),
  (308031, 308078),
  (308032, 308079),
  (308032, 308080),
  (308032, 308081),
  (308033, 308082),
  (308033, 308083),
  (308033, 308084),
  (308034, 308085),
  (308034, 308086),
  (308035, 308087),
  (308035, 308088),
  (308035, 308089),
  (308036, 308090),
  (308036, 308091),
  (308037, 308092),
  (308037, 308093),
  (308037, 308094),
  (308038, 308095),
  (308038, 308096),
  (308039, 308097),
  (308040, 308098),
  (308040, 308099),
  (308041, 308100),
  (308042, 308101),
  (308042, 308102),
  (308043, 308103),
  (308044, 308104),
  (308045, 308105),
  (308045, 308106),
  (308045, 308107),
  (308045, 308108),
  (308046, 308109),
  (308046, 308110),
  (308046, 308111),
  (308047, 308112),
  (308047, 308113),
  (308047, 308114),
  (308048, 308115),
  (308048, 308116),
  (308049, 308117),
  (308050, 308118),
  (308050, 308119),
  (308051, 308120),
  (308052, 308121),
  (308052, 308122),
  (308052, 308123),
  (308053, 308124),
  (308053, 308125),
  (308054, 308126),
  (308054, 308127),
  (308055, 308128),
  (308055, 308129),
  (308056, 308130),
  (308056, 308131),
  (308057, 308132),
  (308057, 308133),
  (308058, 308134),
  (308058, 308135),
  (308059, 308136),
  (308059, 308137),
  (308059, 308138),
  (308060, 308139),
  (308060, 308140),
  (308060, 308141),
  (308061, 308142),
  (308062, 308143),
  (308062, 308144),
  (308063, 308145),
  (308063, 308146),
  (308063, 308147),
  (308064, 308148),
  (308064, 308149),
  (308065, 308150),
  (308065, 308151),
  (308066, 308152),
  (308066, 308153),
  (308067, 308154),
  (308067, 308155),
  (308067, 308156),
  (308068, 308157),
  (308068, 308158),
  (308069, 308159),
  (308069, 308160),
  (308070, 308161),
  (308071, 308162),
  (308071, 308163),
  (308072, 308164),
  (308072, 308165),
  (308073, 308166),
  (308073, 308167),
  (308074, 308168),
  (308075, 308169),
  (308075, 308170),
  (308076, 308171),
  (308076, 308172),
  (308077, 308173),
  (308077, 308174),
  (308078, 308175),
  (308079, 308176),
  (308080, 308177),
  (308080, 308178),
  (308081, 308179),
  (308081, 308180),
  (308082, 308181),
  (308082, 308182),
  (308082, 308183),
  (308083, 308184),
  (308084, 308185),
  (308085, 308186),
  (308086, 308187),
  (308086, 308188),
  (308086, 308189),
  (308087, 308190),
  (308087, 308191),
  (308087, 308192),
  (308087, 308193),
  (308088, 308194),
  (308088, 308195),
  (308088, 308196),
  (308089, 308197),
  (308089, 308198),
  (308090, 308199),
  (308090, 308200),
  (308090, 308201),
  (308091, 308202),
  (308091, 308203),
  (308092, 308204),
  (308092, 308205),
  (308093, 308206),
  (308093, 308207),
  (308094, 308208),
  (308094, 308209),
  (308095, 308210),
  (308095, 308211),
  (308096, 308212),
  (308097, 308213),
  (308097, 308214),
  (308097, 308215),
  (308098, 308216),
  (308098, 308217),
  (308098, 308218),
  (308099, 308219),
  (308099, 308220),
  (308100, 308221),
  (308100, 308222),
  (308101, 308223);

INSERT IGNORE INTO conversation_pages (conversation_id, page, customText, stfFile, stfVariable, option_batch, animation) VALUES
  (2921, 1, '', 'conversation/biogenic_crazyguy', 's_80c190c3', 308001, 0),
  (2921, 2, '', 'conversation/biogenic_crazyguy', 's_1c4a552c', 308002, 0),
  (2921, 3, '', 'conversation/biogenic_crazyguy', 's_74fbbad2', 308003, 0),
  (2921, 4, '', 'conversation/biogenic_crazyguy', 's_a9f69fb7', 308004, 0),
  (2921, 5, '', 'conversation/biogenic_crazyguy', 's_3e250a', 308005, 0),
  (2921, 6, '', 'conversation/biogenic_crazyguy', 's_14b63e24', 308006, 0),
  (2921, 7, '', 'conversation/biogenic_crazyguy', 's_23bcaf58', 0, 0),
  (2921, 8, '', 'conversation/biogenic_crazyguy', 's_469eaf3a', 308007, 0),
  (2921, 9, '', 'conversation/biogenic_crazyguy', 's_d166b780', 308008, 0),
  (2921, 10, '', 'conversation/biogenic_crazyguy', 's_3a0e3163', 308009, 0),
  (2921, 11, '', 'conversation/biogenic_crazyguy', 's_68d073fe', 308010, 0),
  (2921, 12, '', 'conversation/biogenic_crazyguy', 's_91c86ae2', 308011, 0),
  (2921, 13, '', 'conversation/biogenic_crazyguy', 's_1300ed43', 0, 0),
  (2921, 20, '', 'conversation/biogenic_crazyguy', 's_4e52ced2', 308012, 0),
  (2921, 21, '', 'conversation/biogenic_crazyguy', 's_91c86ae2', 308013, 0),
  (2922, 1, '', 'conversation/biogenic_securitytech', 's_7df9e17e', 308014, 0),
  (2922, 2, '', 'conversation/biogenic_securitytech', 's_5b2ec95c', 308015, 0),
  (2922, 3, '', 'conversation/biogenic_securitytech', 's_f6349bd9', 308016, 0),
  (2922, 4, '', 'conversation/biogenic_securitytech', 's_3605064', 0, 0),
  (2922, 5, '', 'conversation/biogenic_securitytech', 's_164b2134', 308017, 0),
  (2922, 6, '', 'conversation/biogenic_securitytech', 's_2066c897', 308018, 0),
  (2922, 7, '', 'conversation/biogenic_securitytech', 's_b49b50a8', 308019, 0),
  (2922, 8, '', 'conversation/biogenic_securitytech', 's_914ffdda', 308020, 0),
  (2922, 9, '', 'conversation/biogenic_securitytech', 's_6738bb52', 308021, 0),
  (2922, 10, '', 'conversation/biogenic_securitytech', 's_8913cdec', 308022, 0),
  (2922, 11, '', 'conversation/biogenic_securitytech', 's_54c04cd6', 308023, 0),
  (2922, 12, '', 'conversation/biogenic_securitytech', 's_802edca9', 0, 0),
  (2922, 13, '', 'conversation/biogenic_securitytech', 's_d8be16a3', 0, 0),
  (2922, 14, '', 'conversation/biogenic_securitytech', 's_19aa7018', 308024, 0),
  (2922, 20, '', 'conversation/biogenic_securitytech', 's_71d4af18', 308025, 0),
  (2922, 21, '', 'conversation/biogenic_securitytech', 's_6dcc098c', 0, 0),
  (2923, 1, '', 'conversation/biogenic_construction', 's_1df6adfc', 308026, 0),
  (2923, 2, '', 'conversation/biogenic_construction', 's_eb771a95', 308027, 0),
  (2923, 3, '', 'conversation/biogenic_construction', 's_75118515', 308028, 0),
  (2923, 4, '', 'conversation/biogenic_construction', 's_23041b9a', 308029, 0),
  (2923, 5, '', 'conversation/biogenic_construction', 's_1d440dae', 308030, 0),
  (2923, 6, '', 'conversation/biogenic_construction', 's_c1d58076', 0, 0),
  (2923, 20, '', 'conversation/biogenic_construction', 's_dc2d689c', 0, 0),
  (2924, 1, '', 'conversation/biogenic_engineertech', 's_3d90816', 308031, 0),
  (2924, 2, '', 'conversation/biogenic_engineertech', 's_5fe76a83', 308032, 0),
  (2924, 3, '', 'conversation/biogenic_engineertech', 's_6569e789', 308033, 0),
  (2924, 4, '', 'conversation/biogenic_engineertech', 's_347a730', 308034, 0),
  (2924, 5, '', 'conversation/biogenic_engineertech', 's_1615f465', 308035, 0),
  (2924, 6, '', 'conversation/biogenic_engineertech', 's_5933b1d0', 308036, 0),
  (2924, 7, '', 'conversation/biogenic_engineertech', 's_9541ca42', 308037, 0),
  (2924, 8, '', 'conversation/biogenic_engineertech', 's_aa71d09d', 308038, 0),
  (2924, 9, '', 'conversation/biogenic_engineertech', 's_69a2ad00', 0, 0),
  (2924, 10, '', 'conversation/biogenic_engineertech', 's_94350653', 0, 0),
  (2924, 11, '', 'conversation/biogenic_engineertech', 's_e61f6f04', 0, 0),
  (2924, 12, '', 'conversation/biogenic_engineertech', 's_f8f36834', 308039, 0),
  (2924, 20, '', 'conversation/biogenic_engineertech', 's_2c2921ad', 308040, 0),
  (2924, 21, '', 'conversation/biogenic_engineertech', 's_c8edf6a4', 308041, 0),
  (2924, 22, '', 'conversation/biogenic_engineertech', 's_a3101911', 308042, 0),
  (2924, 23, '', 'conversation/biogenic_engineertech', 's_b8cdda4', 0, 0),
  (2924, 24, '', 'conversation/biogenic_engineertech', 's_f8f36834', 308043, 0),
  (2924, 30, '', 'conversation/biogenic_engineertech', 's_2c2921ad', 308044, 0),
  (2924, 31, '', 'conversation/biogenic_engineertech', 's_76e305ae', 0, 0),
  (2924, 40, '', 'conversation/biogenic_engineertech', 's_8c024a43', 0, 0),
  (2925, 1, '', 'conversation/biogenic_assistant', 's_7dfa7256', 308045, 0),
  (2925, 2, '', 'conversation/biogenic_assistant', 's_c3bd7233', 308046, 0),
  (2925, 3, '', 'conversation/biogenic_assistant', 's_255de7f7', 308047, 0),
  (2925, 4, '', 'conversation/biogenic_assistant', 's_be849f7b', 308048, 0),
  (2925, 5, '', 'conversation/biogenic_assistant', 's_c251c56d', 308049, 0),
  (2925, 6, '', 'conversation/biogenic_assistant', 's_d8a95d57', 308050, 0),
  (2925, 7, '', 'conversation/biogenic_assistant', 's_b856cb2e', 308051, 0),
  (2925, 9, '', 'conversation/biogenic_assistant', 's_aa495893', 0, 0),
  (2925, 10, '', 'conversation/biogenic_assistant', 's_4b2c2992', 0, 0),
  (2925, 20, '', 'conversation/biogenic_assistant', 's_b5c70166', 0, 0),
  (2925, 30, '', 'conversation/biogenic_assistant', 's_25e7c7e7', 0, 0),
  (2926, 1, '', 'conversation/biogenic_scientist_human', 's_ba27cb12', 308052, 0),
  (2926, 2, '', 'conversation/biogenic_scientist_human', 's_d080da0e', 308053, 0),
  (2926, 3, '', 'conversation/biogenic_scientist_human', 's_7e89fa19', 308054, 0),
  (2926, 4, '', 'conversation/biogenic_scientist_human', 's_ce30b8e3', 308055, 0),
  (2926, 5, '', 'conversation/biogenic_scientist_human', 's_e2c55073', 308056, 0),
  (2926, 6, '', 'conversation/biogenic_scientist_human', 's_b076c975', 308057, 0),
  (2926, 7, '', 'conversation/biogenic_scientist_human', 's_5044c295', 308058, 0),
  (2926, 8, '', 'conversation/biogenic_scientist_human', 's_976331da', 0, 0),
  (2926, 9, '', 'conversation/biogenic_scientist_human', 's_37a3f14d', 0, 0),
  (2926, 20, '', 'conversation/biogenic_scientist_human', 's_6fc909ee', 0, 0),
  (2927, 1, '', 'conversation/biogenic_scientist_generic_01', 's_9acbce38', 308059, 0),
  (2927, 2, '', 'conversation/biogenic_scientist_generic_01', 's_4d2b85dc', 308060, 0),
  (2927, 3, '', 'conversation/biogenic_scientist_generic_01', 's_28b15c94', 308061, 0),
  (2927, 4, '', 'conversation/biogenic_scientist_generic_01', 's_c6a7e0ad', 308062, 0),
  (2927, 5, '', 'conversation/biogenic_scientist_generic_01', 's_6cabcaaf', 0, 0),
  (2927, 6, '', 'conversation/biogenic_scientist_generic_01', 's_295ff7c4', 0, 0),
  (2927, 7, '', 'conversation/biogenic_scientist_generic_01', 's_a1480651', 0, 0),
  (2927, 20, '', 'conversation/biogenic_scientist_generic_01', 's_7c08824f', 0, 0),
  (2928, 1, '', 'conversation/biogenic_scientist_generic_02', 's_25dab86a', 308063, 0),
  (2928, 2, '', 'conversation/biogenic_scientist_generic_02', 's_ab3423ac', 308064, 0),
  (2928, 3, '', 'conversation/biogenic_scientist_generic_02', 's_c0da7db8', 308065, 0),
  (2928, 4, '', 'conversation/biogenic_scientist_generic_02', 's_4a7c5f71', 308066, 0),
  (2928, 5, '', 'conversation/biogenic_scientist_generic_02', 's_729e1a36', 0, 0),
  (2928, 6, '', 'conversation/biogenic_scientist_generic_02', 's_fe7a5e25', 0, 0),
  (2928, 7, '', 'conversation/biogenic_scientist_generic_02', 's_7394ff2a', 0, 0),
  (2928, 20, '', 'conversation/biogenic_scientist_generic_02', 's_1efc7a3c', 0, 0),
  (2929, 1, '', 'conversation/biogenic_scientist_generic_03', 's_fda0157f', 308067, 0),
  (2929, 2, '', 'conversation/biogenic_scientist_generic_03', 's_611a9cf7', 308068, 0),
  (2929, 3, '', 'conversation/biogenic_scientist_generic_03', 's_64f42fb0', 308069, 0),
  (2929, 4, '', 'conversation/biogenic_scientist_generic_03', 's_aed85251', 0, 0),
  (2929, 5, '', 'conversation/biogenic_scientist_generic_03', 's_a55d1241', 308070, 0),
  (2929, 6, '', 'conversation/biogenic_scientist_generic_03', 's_5a0551a4', 0, 0),
  (2929, 20, '', 'conversation/biogenic_scientist_generic_03', 's_b5665d3a', 0, 0),
  (2930, 1, '', 'conversation/biogenic_scientist_geonosian', 's_a59fc522', 308071, 0),
  (2930, 2, '', 'conversation/biogenic_scientist_geonosian', 's_3b597458', 308072, 0),
  (2930, 3, '', 'conversation/biogenic_scientist_geonosian', 's_7ddd5bf5', 308073, 0),
  (2930, 5, '', 'conversation/biogenic_scientist_geonosian', 's_30d18e8f', 308074, 0),
  (2930, 20, '', 'conversation/biogenic_scientist_geonosian', 's_5d99d708', 0, 0),
  (2931, 1, '', 'conversation/biogenic_herald_02', 's_9c1f1aa9', 308075, 0),
  (2931, 2, '', 'conversation/biogenic_herald_02', 's_16124dd5', 308076, 0),
  (2931, 3, '', 'conversation/biogenic_herald_02', 's_86248d8c', 308077, 0),
  (2931, 4, '', 'conversation/biogenic_herald_02', 's_c6f4650', 308078, 0),
  (2931, 5, '', 'conversation/biogenic_herald_02', 's_978ff349', 308079, 0),
  (2931, 6, '', 'conversation/biogenic_herald_02', 's_40cc2c96', 0, 0),
  (2931, 7, '', 'conversation/biogenic_herald_02', 's_87f743f', 0, 0),
  (2931, 8, '', 'conversation/biogenic_herald_02', 's_ee774a3d', 308080, 0),
  (2931, 9, '', 'conversation/biogenic_herald_02', 's_8f9bb5cc', 0, 0),
  (2931, 20, '', 'conversation/biogenic_herald_02', 's_41db0c1b', 0, 0),
  (2932, 1, '', 'conversation/biogenic_herald_03', 's_569d6129', 308081, 0),
  (2932, 2, '', 'conversation/biogenic_herald_03', 's_7fd67d96', 308082, 0),
  (2932, 3, '', 'conversation/biogenic_herald_03', 's_2991cadd', 308083, 0),
  (2932, 4, '', 'conversation/biogenic_herald_03', 's_1711fd92', 308084, 0),
  (2932, 5, '', 'conversation/biogenic_herald_03', 's_d6d8b3ab', 308085, 0),
  (2932, 6, '', 'conversation/biogenic_herald_03', 's_5ea784e0', 0, 0),
  (2932, 7, '', 'conversation/biogenic_herald_03', 's_8ae9c189', 0, 0),
  (2932, 20, '', 'conversation/biogenic_herald_03', 's_ededde72', 0, 0),
  (2933, 1, '', 'conversation/biogenic_herald_dealer', 's_ca3bfa0f', 308086, 0),
  (2933, 2, '', 'conversation/biogenic_herald_dealer', 's_3dc0cd9d', 308087, 0),
  (2933, 3, '', 'conversation/biogenic_herald_dealer', 's_bbf0856c', 308088, 0),
  (2933, 4, '', 'conversation/biogenic_herald_dealer', 's_e998f1ae', 308089, 0),
  (2933, 5, '', 'conversation/biogenic_herald_dealer', 's_827f01ce', 308090, 0),
  (2933, 6, '', 'conversation/biogenic_herald_dealer', 's_ac44ebc8', 308091, 0),
  (2933, 7, '', 'conversation/biogenic_herald_dealer', 's_2688b2a3', 308092, 0),
  (2933, 8, '', 'conversation/biogenic_herald_dealer', 's_12f0f46', 308093, 0),
  (2933, 9, '', 'conversation/biogenic_herald_dealer', 's_a70cda4', 308094, 0),
  (2933, 10, '', 'conversation/biogenic_herald_dealer', 's_5b67bd', 308095, 0),
  (2933, 11, '', 'conversation/biogenic_herald_dealer', 's_86db3ca8', 308096, 0),
  (2933, 12, '', 'conversation/biogenic_herald_dealer', 's_83b0842f', 308097, 0),
  (2933, 13, '', 'conversation/biogenic_herald_dealer', 's_1945c2e', 308098, 0),
  (2933, 14, '', 'conversation/biogenic_herald_dealer', 's_b9c59c4a', 0, 0),
  (2933, 15, '', 'conversation/biogenic_herald_dealer', 's_ec4e1fe', 0, 0),
  (2933, 16, '', 'conversation/biogenic_herald_dealer', 's_8a046130', 308099, 0),
  (2933, 17, '', 'conversation/biogenic_herald_dealer', 's_ce4b0ac8', 0, 0),
  (2933, 18, '', 'conversation/biogenic_herald_dealer', 's_46aee9', 308100, 0),
  (2933, 19, '', 'conversation/biogenic_herald_dealer', 's_f2d5ae08', 308101, 0),
  (2933, 20, '', 'conversation/biogenic_herald_dealer', 's_188c477d', 0, 0);

-- the plans of the DXR-6, once for each; and who has heard of the cave
INSERT IGNORE INTO quest_definitions (quest_id, name, repeatable, wait_seconds) VALUES
  (12851, 'laboratory_plans', 0, 0),
  (12852, 'laboratory_cave', 0, 0);

INSERT IGNORE INTO quest_rewards (quest_id, step, place, kind, what, item_family, item_type, amount, one_of, chosen) VALUES
  (12851, 1, 0, 'item', '', 9, (SELECT MIN(id) FROM item_types WHERE object_string = 'object/tangible/loot/loot_schematic/shared_geonosian_tenloss_dxr6_schematic.iff'), 1, 0, 0);

-- what they carry
INSERT IGNORE INTO loot_pool_items (pool, item_type_id, item_family, weight) VALUES
  ('lab_cubes', (SELECT MIN(id) FROM item_types WHERE object_string = 'object/tangible/component/weapon/shared_geonosian_power_cube.iff'), 13, 1),
  ('lab_cubes', (SELECT MIN(id) FROM item_types WHERE object_string = 'object/tangible/component/weapon/shared_geonosian_power_cube_green.iff'), 13, 1),
  ('lab_cubes', (SELECT MIN(id) FROM item_types WHERE object_string = 'object/tangible/component/weapon/shared_geonosian_power_cube_red.iff'), 13, 1),
  ('lab_cubes', (SELECT MIN(id) FROM item_types WHERE object_string = 'object/tangible/component/weapon/shared_geonosian_power_cube_yellow.iff'), 13, 1),
  ('lab_cores', (SELECT MIN(id) FROM item_types WHERE object_string = 'object/tangible/component/weapon/shared_geonosian_sword_core.iff'), 13, 1),
  ('lab_cores', (SELECT MIN(id) FROM item_types WHERE object_string = 'object/tangible/component/weapon/shared_geonosian_reinforcement_core.iff'), 13, 1),
  ('lab_cores', (SELECT MIN(id) FROM item_types WHERE object_string = 'object/tangible/component/weapon/shared_geonosian_solidifying_agent.iff'), 13, 1),
  ('lab_schematics', (SELECT MIN(id) FROM item_types WHERE object_string = 'object/tangible/loot/loot_schematic/shared_geonosian_sonic_blaster_schematic.iff'), 9, 1),
  ('lab_schematics', (SELECT MIN(id) FROM item_types WHERE object_string = 'object/tangible/loot/loot_schematic/shared_geonosian_sword_core_schematic.iff'), 9, 1),
  ('lab_schematics', (SELECT MIN(id) FROM item_types WHERE object_string = 'object/tangible/loot/loot_schematic/shared_geonosian_reinforcement_core_schematic.iff'), 9, 1),
  ('lab_guard_schematics', (SELECT MIN(id) FROM item_types WHERE object_string = 'object/tangible/loot/loot_schematic/shared_geonosian_sword_core_schematic.iff'), 9, 1),
  ('lab_guard_schematics', (SELECT MIN(id) FROM item_types WHERE object_string = 'object/tangible/loot/loot_schematic/shared_geonosian_reinforcement_core_schematic.iff'), 9, 1),
  ('lab_arms', (SELECT MIN(id) FROM item_types WHERE object_string = 'object/weapon/ranged/pistol/shared_pistol_geonosian_sonic_blaster_loot.iff'), 10, 1),
  ('lab_relics', 9734, 9, 1),
  ('lab_relics', 9735, 9, 1),
  ('lab_relics', 9736, 9, 1),
  ('lab_relics', 9737, 9, 1),
  ('lab_relics', 9738, 9, 1),
  ('lab_relics', 9739, 9, 1),
  ('lab_relics', 9740, 9, 1),
  ('lab_kwi', (SELECT MIN(id) FROM item_types WHERE object_string = 'object/tangible/food/spice/shared_spice_kwi_boost.iff'), 6, 1),
  ('lab_kliknik', (SELECT MIN(id) FROM item_types WHERE object_string = 'object/tangible/food/spice/shared_spice_kliknik_boost.iff'), 6, 2),
  ('lab_kliknik', 9744, 13, 2),
  ('lab_kliknik', 9745, 13, 1),
  ('lab_kliknik', 9746, 13, 2),
  ('lab_spider', 9747, 13, 1),
  ('lab_spider', 9748, 13, 1),
  ('lab_acklay', 9741, 13, 1),
  ('lab_acklay', 9742, 13, 1),
  ('lab_acklay', 9743, 13, 1);

INSERT IGNORE INTO loot_rules (id, pool, npc_match, chance_first, chance_more, max_items, exceptional, legendary, mods, social_group, level_from, level_to, source) VALUES
  (3801, 'lab_cubes', 'geonosian_droideka_crazed', 0.4, 0.6, 9, NULL, NULL, 0, '', 0, 65535, 'who, and 2 to 9 at a time: swganh wiki, Looted Melee Weapon Component Listing; the chance: our own choice'),
  (3802, 'lab_cubes', 'geonosian_crazed_guard', 0.25, 0.6, 9, NULL, NULL, 0, '', 0, 65535, 'who, and 2 to 9 at a time: swganh wiki, Looted Melee Weapon Component Listing; the chance: our own choice'),
  (3803, 'lab_cubes', 'geonosian_human_security_force', 0.25, 0.6, 9, NULL, NULL, 0, '', 0, 65535, 'who, and 2 to 9 at a time: swganh wiki, Looted Melee Weapon Component Listing; the chance: our own choice'),
  (3804, 'lab_cores', 'geonosian_crazed_guard', 0.08, 0, 1, NULL, NULL, 0, '', 0, 65535, 'who: swganh wiki, their looted parts and schematics; the chance: our own choice'),
  (3805, 'lab_cores', 'geonosian_human_security_force', 0.08, 0, 1, NULL, NULL, 0, '', 0, 65535, 'who: swganh wiki, their looted parts and schematics; the chance: our own choice'),
  (3806, 'lab_schematics', 'geonosian_human_security_force', 0.03, 0, 1, NULL, NULL, 0, '', 0, 65535, 'who: swganh wiki, their looted parts and schematics; the chance: our own choice'),
  (3807, 'lab_guard_schematics', 'geonosian_crazed_guard', 0.03, 0, 1, NULL, NULL, 0, '', 0, 65535, 'who: swganh wiki, their looted parts and schematics; the chance: our own choice'),
  (3808, 'lab_arms', 'geonosian_crazed_guard', 0.04, 0, 1, NULL, NULL, 0, '', 0, 65535, 'who: swganh wiki, their looted parts and schematics; the chance: our own choice'),
  (3809, 'lab_arms', 'geonosian_human_security_force', 0.04, 0, 1, NULL, NULL, 0, '', 0, 65535, 'who: swganh wiki, their looted parts and schematics; the chance: our own choice'),
  (3810, 'lab_relics', 'geonosian_crazed_guard', 0.2, 0, 1, NULL, NULL, 0, '', 0, 65535, 'our own choice'),
  (3811, 'lab_relics', 'geonosian_scientist', 0.3, 0, 1, NULL, NULL, 0, '', 0, 65535, 'our own choice'),
  (3812, 'lab_relics', 'geonosian_tech_assistant', 0.3, 0, 1, NULL, NULL, 0, '', 0, 65535, 'our own choice'),
  (3813, 'lab_kwi', 'geonosian_enhanced_kwi', 0.15, 0, 1, NULL, NULL, 0, '', 0, 65535, 'what: the client''s descriptions; the chance: our own choice'),
  (3814, 'lab_kliknik', 'geonosian_kliknik_force%', 0.15, 0, 1, NULL, NULL, 0, '', 0, 65535, 'what: the client''s descriptions, swganh wiki; the chance: our own choice'),
  (3815, 'lab_spider', 'geonosian_gaping_spider_fire', 0.15, 0, 1, NULL, NULL, 0, '', 0, 65535, 'who: swganh wiki, their looted parts and schematics; the chance: our own choice'),
  (3816, 'lab_acklay', 'geonosian_acklay_bunker_boss', 1, 0.3, 3, NULL, NULL, 0, '', 0, 65535, 'who: swganh wiki, their looted parts and schematics; the chance: our own choice');

-- what the miner at the outpost buys; the price is our own choice
INSERT IGNORE INTO junk_items (item_type_id, buyer, price, only_looted, name) VALUES
  (9734, 'geonosian', 250, 0, 'Chemical Ampule'),
  (9735, 'geonosian', 250, 0, 'Data Device'),
  (9736, 'geonosian', 250, 0, 'Royal Honey Carafe'),
  (9737, 'geonosian', 250, 0, 'Geonosian Rations'),
  (9738, 'geonosian', 250, 0, 'Small Ball'),
  (9739, 'geonosian', 250, 0, 'Spice Container'),
  (9740, 'geonosian', 250, 0, 'Geonosian Technical Kit');

-- He would notice whoever stands before his door and come out through it: our own choice.
INSERT IGNORE INTO non_persistent_npc_attributes (npc_id, attribute_id, value, `order`)
  SELECT v.id, a.id, v.value, 0 FROM (
    SELECT 25155 AS id, 'creature_attack_range' AS name, '40' AS value
  ) v INNER JOIN attributes a ON (a.name = v.name);

-- who stands where: reconstructed
-- the old keys of these tables point to tables that nothing fills any more (docs/SPAWNS.md)
SET @park_checks = @@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS = 0;

INSERT IGNORE INTO creature_groups (id, creature_group_id, creature_id) VALUES
  (30501, 30501, 25368),
  (30502, 30501, 25369),
  (30503, 30501, 25370),
  (30504, 30502, 25368),
  (30505, 30502, 25369),
  (30506, 30502, 25370),
  (30507, 30503, 25379),
  (30508, 30504, 25371),
  (30509, 30504, 25372),
  (30510, 30504, 25373),
  (30511, 30505, 25381),
  (30512, 30506, 25382),
  (30513, 30507, 25376),
  (30514, 30507, 25377),
  (30515, 30508, 25374),
  (30516, 30508, 25375),
  (30517, 30509, 25381),
  (30518, 30510, 25371),
  (30519, 30510, 25372),
  (30520, 30510, 25373),
  (30521, 30511, 25382),
  (30522, 30512, 25380),
  (30523, 30513, 25374),
  (30524, 30513, 25375),
  (30525, 30513, 25376),
  (30526, 30513, 25377),
  (30527, 30514, 25378),
  (30528, 30515, 25383),
  (30529, 30516, 25383),
  (30530, 30517, 25376),
  (30531, 30517, 25377),
  (30532, 30518, 25384),
  (30533, 30519, 25384);

INSERT IGNORE INTO lair_templates (id, lair_object_string, stf_name, stf_file, stf_detail_name, stf_detail_file) VALUES
  (30501, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30502, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30503, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30504, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30505, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30506, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30507, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30508, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30509, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30510, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30511, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30512, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30513, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30514, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30515, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30516, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30517, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30518, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30519, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30520, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30521, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30522, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30523, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30524, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30525, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30526, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30527, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30528, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30529, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30530, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30531, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30532, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30533, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30534, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30535, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30536, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30537, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30538, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30539, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30540, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30541, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30542, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30543, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30544, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30545, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30546, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30547, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30548, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30549, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30550, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30551, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30552, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30553, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30554, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30555, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30556, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30557, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30558, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30559, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30560, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30561, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', ''),
  (30562, 'object/tangible/lair/base/shared_objective_banner_generic_1.iff', 'global_outlaw_neutral_none', 'lair_n', '', '');

INSERT IGNORE INTO lairs (id, creature_spawn_region, family, faction, lair_template, creature_group, count, spawn_x, spawn_y, spawn_z, spawn_dir_Y, spawn_dir_W) VALUES
  (30501, 810, 9, 1, 30501, 30501, 1, 2.9, 10.3, 8.2, 1, 0),
  (30502, 810, 9, 1, 30502, 30502, 1, 36.0, 8.3, -25.9, 1, 0),
  (30503, 810, 9, 1, 30503, 30503, 1, 2.0, 1.9, -26.9, 1, 0),
  (30504, 810, 9, 1, 30504, 30504, 1, -39.0, -18.0, -34.5, 1, 0),
  (30505, 810, 9, 1, 30505, 30502, 1, -40.0, -18.0, -45.5, 1, 0),
  (30506, 810, 9, 1, 30506, 30505, 1, -73.5, -19.0, -34.5, 1, 0),
  (30507, 810, 9, 1, 30507, 30506, 1, -76.5, -18.9, -39.5, 1, 0),
  (30508, 810, 9, 1, 30508, 30506, 1, -70.5, -19.2, -39.5, 1, 0),
  (30509, 810, 9, 1, 30509, 30503, 1, -103.3, -18.0, -71.5, 1, 0),
  (30510, 810, 9, 1, 30510, 30507, 1, -131.3, -18.0, -34.5, 1, 0),
  (30511, 810, 9, 1, 30511, 30508, 1, -131.3, -18.0, -57.5, 1, 0),
  (30512, 810, 9, 1, 30512, 30503, 1, -75.9, -17.8, -79.5, 1, 0),
  (30513, 810, 9, 1, 30513, 30506, 1, -72.5, -22.3, -110.5, 1, 0),
  (30514, 810, 9, 1, 30514, 30506, 1, -52.5, -22.3, -110.5, 1, 0),
  (30515, 810, 9, 1, 30515, 30509, 1, -133.2, -21.5, -108.8, 1, 0),
  (30516, 810, 9, 1, 30516, 30501, 1, -113.2, -22.2, -111.8, 1, 0),
  (30517, 810, 9, 1, 30517, 30510, 1, -92.2, -22.2, -111.8, 1, 0),
  (30518, 810, 9, 1, 30518, 30501, 1, -131.2, -22.1, -89.5, 1, 0),
  (30519, 810, 9, 1, 30519, 30505, 1, -39.5, -22.1, -99.0, 1, 0),
  (30520, 810, 9, 1, 30520, 30511, 1, -3.5, -30.2, -98.7, 1, 0),
  (30521, 810, 9, 1, 30521, 30512, 1, 23.5, -30.1, -97.0, 1, 0),
  (30522, 810, 9, 1, 30522, 30506, 1, 22.7, -31.8, -85.5, 1, 0),
  (30523, 810, 9, 1, 30523, 30513, 1, 33.7, -31.2, -79.5, 1, 0),
  (30524, 810, 9, 1, 30524, 30503, 1, -61.9, -21.8, -122.5, 1, 0),
  (30525, 810, 9, 1, 30525, 30502, 1, -47.5, -21.8, -157.9, 1, 0),
  (30526, 810, 9, 1, 30526, 30514, 1, -20.5, -22.0, -116.5, 1, 0),
  (30527, 810, 9, 1, 30527, 30509, 1, -20.5, -23.0, -153.7, 1, 0),
  (30528, 810, 9, 1, 30528, 30515, 1, -27.5, -23.4, -166.7, 1, 0),
  (30529, 810, 9, 1, 30529, 30504, 1, -75.5, -22.0, -158.5, 1, 0),
  (30530, 810, 9, 1, 30530, 30504, 1, -78.5, -22.0, -155.5, 1, 0),
  (30531, 810, 9, 1, 30531, 30505, 1, -78.5, -22.0, -175.3, 1, 0),
  (30532, 810, 9, 1, 30532, 30505, 1, -103.5, -26.0, -180.5, 1, 0),
  (30533, 810, 9, 1, 30533, 30505, 1, -104.5, -32.2, -200.5, 1, 0),
  (30534, 810, 9, 1, 30534, 30506, 1, -102.5, -33.8, -227.9, 1, 0),
  (30535, 810, 9, 1, 30535, 30503, 1, -84.5, -33.8, -227.9, 1, 0),
  (30536, 810, 9, 1, 30536, 30506, 1, -70.5, -33.8, -228.5, 1, 0),
  (30537, 810, 9, 1, 30537, 30516, 1, -58.0, -34.0, -281.1, 1, 0),
  (30538, 810, 9, 1, 30538, 30508, 1, -74.0, -34.0, -281.1, 1, 0),
  (30539, 810, 9, 1, 30539, 30511, 1, -125.5, -34.0, -252.5, 1, 0),
  (30540, 810, 9, 1, 30540, 30515, 1, -142.0, -34.0, -197.5, 1, 0),
  (30541, 810, 9, 1, 30541, 30517, 1, -142.0, -34.0, -182.5, 1, 0),
  (30542, 810, 9, 1, 30542, 30511, 1, -137.6, -34.1, -311.5, 1, 0),
  (30543, 810, 9, 1, 30543, 30515, 1, -135.6, -33.8, -299.5, 1, 0),
  (30544, 810, 9, 1, 30544, 30506, 1, -139.6, -34.2, -339.5, 1, 0),
  (30545, 810, 9, 1, 30545, 30505, 1, -132.6, -34.0, -320.5, 1, 0),
  (30546, 810, 9, 1, 30546, 30515, 1, -155.0, -33.8, -375.6, 1, 0),
  (30547, 810, 9, 1, 30547, 30511, 1, -151.0, -33.6, -356.6, 1, 0),
  (30548, 810, 9, 1, 30548, 30516, 1, -141.0, -33.6, -388.6, 1, 0),
  (30549, 810, 9, 1, 30549, 30518, 1, -91.5, -34.2, -372.5, 1, 0),
  (30550, 810, 9, 1, 30550, 30518, 1, -85.5, -33.3, -348.5, 1, 0),
  (30551, 810, 9, 1, 30551, 30519, 1, -77.5, -33.7, -387.5, 1, 0),
  (30552, 810, 9, 1, 30552, 30506, 1, -73.2, -33.8, -405.5, 1, 0),
  (30553, 810, 9, 1, 30553, 30501, 1, -55.2, -34.0, -409.5, 1, 0),
  (30554, 810, 9, 1, 30554, 30503, 1, -25.0, -34.1, -418.1, 1, 0),
  (30555, 810, 9, 1, 30555, 30518, 1, 2.5, -34.0, -413.3, 1, 0),
  (30556, 810, 9, 1, 30556, 30509, 1, 4.5, -33.0, -386.3, 1, 0),
  (30557, 810, 9, 1, 30557, 30515, 1, 4.5, -33.0, -367.3, 1, 0),
  (30558, 810, 9, 1, 30558, 30506, 1, 18.5, -34.0, -400.3, 1, 0),
  (30559, 810, 9, 1, 30559, 30502, 1, 21.5, -34.0, -355.3, 1, 0),
  (30560, 810, 9, 1, 30560, 30515, 1, 67.5, -33.9, -329.5, 1, 0),
  (30561, 810, 9, 1, 30561, 30511, 1, 85.5, -34.0, -348.5, 1, 0),
  (30562, 810, 9, 1, 30562, 30519, 1, 107.5, -34.0, -331.5, 1, 0);

INSERT IGNORE INTO lair_attributes (id, lair_id, attribute_id, value, `order`)
  SELECT v.line, v.lair, a.id, v.value, 0 FROM (
    SELECT 210001 AS line, 30501 AS lair, 'lair_cell' AS name, '1627781' AS value
    UNION ALL SELECT 210002, 30501, 'lair_slot_positions', '2.9,10.3,8.2;5.2,9.8,8.9'
    UNION ALL SELECT 210003, 30501, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 210004, 30501, 'lair_fix_position', '1'
    UNION ALL SELECT 210005, 30501, 'lair_invisible', '1'
    UNION ALL SELECT 210006, 30501, 'lair_wave_size', '2'
    UNION ALL SELECT 210007, 30501, 'lair_passive_waves', '3'
    UNION ALL SELECT 210008, 30501, 'lair_respawn_delay', '600000'
    UNION ALL SELECT 210009, 30501, 'lair_creatures_respawn_delay', '600000'
    UNION ALL SELECT 210010, 30501, 'creature_xp', '0'
    UNION ALL SELECT 210011, 30501, 'creature_health', '1000'
    UNION ALL SELECT 210012, 30501, 'creature_strength', '1000'
    UNION ALL SELECT 210013, 30501, 'creature_constitution', '1000'
    UNION ALL SELECT 210014, 30502, 'lair_cell', '1627783'
    UNION ALL SELECT 210015, 30502, 'lair_slot_positions', '36.0,8.3,-25.9'
    UNION ALL SELECT 210016, 30502, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 210017, 30502, 'lair_fix_position', '1'
    UNION ALL SELECT 210018, 30502, 'lair_invisible', '1'
    UNION ALL SELECT 210019, 30502, 'lair_wave_size', '1'
    UNION ALL SELECT 210020, 30502, 'lair_passive_waves', '3'
    UNION ALL SELECT 210021, 30502, 'lair_respawn_delay', '600000'
    UNION ALL SELECT 210022, 30502, 'lair_creatures_respawn_delay', '600000'
    UNION ALL SELECT 210023, 30502, 'creature_xp', '0'
    UNION ALL SELECT 210024, 30502, 'creature_health', '1000'
    UNION ALL SELECT 210025, 30502, 'creature_strength', '1000'
    UNION ALL SELECT 210026, 30502, 'creature_constitution', '1000'
    UNION ALL SELECT 210027, 30503, 'lair_cell', '1627783'
    UNION ALL SELECT 210028, 30503, 'lair_slot_positions', '2.0,1.9,-26.9'
    UNION ALL SELECT 210029, 30503, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 210030, 30503, 'lair_fix_position', '1'
    UNION ALL SELECT 210031, 30503, 'lair_invisible', '1'
    UNION ALL SELECT 210032, 30503, 'lair_wave_size', '1'
    UNION ALL SELECT 210033, 30503, 'lair_passive_waves', '3'
    UNION ALL SELECT 210034, 30503, 'lair_respawn_delay', '600000'
    UNION ALL SELECT 210035, 30503, 'lair_creatures_respawn_delay', '600000'
    UNION ALL SELECT 210036, 30503, 'creature_xp', '0'
    UNION ALL SELECT 210037, 30503, 'creature_health', '1000'
    UNION ALL SELECT 210038, 30503, 'creature_strength', '1000'
    UNION ALL SELECT 210039, 30503, 'creature_constitution', '1000'
    UNION ALL SELECT 210040, 30504, 'lair_cell', '1627785'
    UNION ALL SELECT 210041, 30504, 'lair_slot_positions', '-39.0,-18.0,-34.5;-38.5,-18.0,-32.2'
    UNION ALL SELECT 210042, 30504, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 210043, 30504, 'lair_fix_position', '1'
    UNION ALL SELECT 210044, 30504, 'lair_invisible', '1'
    UNION ALL SELECT 210045, 30504, 'lair_wave_size', '2'
    UNION ALL SELECT 210046, 30504, 'lair_passive_waves', '3'
    UNION ALL SELECT 210047, 30504, 'lair_respawn_delay', '600000'
    UNION ALL SELECT 210048, 30504, 'lair_creatures_respawn_delay', '600000'
    UNION ALL SELECT 210049, 30504, 'creature_xp', '0'
    UNION ALL SELECT 210050, 30504, 'creature_health', '1000'
    UNION ALL SELECT 210051, 30504, 'creature_strength', '1000'
    UNION ALL SELECT 210052, 30504, 'creature_constitution', '1000'
    UNION ALL SELECT 210053, 30505, 'lair_cell', '1627785'
    UNION ALL SELECT 210054, 30505, 'lair_slot_positions', '-40.0,-18.0,-45.5'
    UNION ALL SELECT 210055, 30505, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 210056, 30505, 'lair_fix_position', '1'
    UNION ALL SELECT 210057, 30505, 'lair_invisible', '1'
    UNION ALL SELECT 210058, 30505, 'lair_wave_size', '1'
    UNION ALL SELECT 210059, 30505, 'lair_passive_waves', '3'
    UNION ALL SELECT 210060, 30505, 'lair_respawn_delay', '600000'
    UNION ALL SELECT 210061, 30505, 'lair_creatures_respawn_delay', '600000'
    UNION ALL SELECT 210062, 30505, 'creature_xp', '0'
    UNION ALL SELECT 210063, 30505, 'creature_health', '1000'
    UNION ALL SELECT 210064, 30505, 'creature_strength', '1000'
    UNION ALL SELECT 210065, 30505, 'creature_constitution', '1000'
    UNION ALL SELECT 210066, 30506, 'lair_cell', '1627788'
    UNION ALL SELECT 210067, 30506, 'lair_slot_positions', '-73.5,-19.0,-34.5'
    UNION ALL SELECT 210068, 30506, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 210069, 30506, 'lair_fix_position', '1'
    UNION ALL SELECT 210070, 30506, 'lair_invisible', '1'
    UNION ALL SELECT 210071, 30506, 'lair_wave_size', '1'
    UNION ALL SELECT 210072, 30506, 'lair_passive_waves', '3'
    UNION ALL SELECT 210073, 30506, 'lair_respawn_delay', '600000'
    UNION ALL SELECT 210074, 30506, 'lair_creatures_respawn_delay', '600000'
    UNION ALL SELECT 210075, 30506, 'creature_xp', '0'
    UNION ALL SELECT 210076, 30506, 'creature_health', '1000'
    UNION ALL SELECT 210077, 30506, 'creature_strength', '1000'
    UNION ALL SELECT 210078, 30506, 'creature_constitution', '1000'
    UNION ALL SELECT 210079, 30507, 'lair_cell', '1627788'
    UNION ALL SELECT 210080, 30507, 'lair_slot_positions', '-76.5,-18.9,-39.5'
    UNION ALL SELECT 210081, 30507, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 210082, 30507, 'lair_fix_position', '1'
    UNION ALL SELECT 210083, 30507, 'lair_invisible', '1'
    UNION ALL SELECT 210084, 30507, 'lair_wave_size', '1'
    UNION ALL SELECT 210085, 30507, 'lair_passive_waves', '3'
    UNION ALL SELECT 210086, 30507, 'lair_respawn_delay', '3600000'
    UNION ALL SELECT 210087, 30507, 'lair_creatures_respawn_delay', '3600000'
    UNION ALL SELECT 210088, 30507, 'creature_xp', '0'
    UNION ALL SELECT 210089, 30507, 'creature_health', '1000'
    UNION ALL SELECT 210090, 30507, 'creature_strength', '1000'
    UNION ALL SELECT 210091, 30507, 'creature_constitution', '1000'
    UNION ALL SELECT 210092, 30508, 'lair_cell', '1627788'
    UNION ALL SELECT 210093, 30508, 'lair_slot_positions', '-70.5,-19.2,-39.5'
    UNION ALL SELECT 210094, 30508, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 210095, 30508, 'lair_fix_position', '1'
    UNION ALL SELECT 210096, 30508, 'lair_invisible', '1'
    UNION ALL SELECT 210097, 30508, 'lair_wave_size', '1'
    UNION ALL SELECT 210098, 30508, 'lair_passive_waves', '3'
    UNION ALL SELECT 210099, 30508, 'lair_respawn_delay', '3600000'
    UNION ALL SELECT 210100, 30508, 'lair_creatures_respawn_delay', '3600000'
    UNION ALL SELECT 210101, 30508, 'creature_xp', '0'
    UNION ALL SELECT 210102, 30508, 'creature_health', '1000'
    UNION ALL SELECT 210103, 30508, 'creature_strength', '1000'
    UNION ALL SELECT 210104, 30508, 'creature_constitution', '1000'
    UNION ALL SELECT 210105, 30509, 'lair_cell', '1627789'
    UNION ALL SELECT 210106, 30509, 'lair_slot_positions', '-103.3,-18.0,-71.5'
    UNION ALL SELECT 210107, 30509, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 210108, 30509, 'lair_fix_position', '1'
    UNION ALL SELECT 210109, 30509, 'lair_invisible', '1'
    UNION ALL SELECT 210110, 30509, 'lair_wave_size', '1'
    UNION ALL SELECT 210111, 30509, 'lair_passive_waves', '3'
    UNION ALL SELECT 210112, 30509, 'lair_respawn_delay', '600000'
    UNION ALL SELECT 210113, 30509, 'lair_creatures_respawn_delay', '600000'
    UNION ALL SELECT 210114, 30509, 'creature_xp', '0'
    UNION ALL SELECT 210115, 30509, 'creature_health', '1000'
    UNION ALL SELECT 210116, 30509, 'creature_strength', '1000'
    UNION ALL SELECT 210117, 30509, 'creature_constitution', '1000'
    UNION ALL SELECT 210118, 30510, 'lair_cell', '1627790'
    UNION ALL SELECT 210119, 30510, 'lair_slot_positions', '-131.3,-18.0,-34.5;-129.0,-18.0,-33.8'
    UNION ALL SELECT 210120, 30510, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 210121, 30510, 'lair_fix_position', '1'
    UNION ALL SELECT 210122, 30510, 'lair_invisible', '1'
    UNION ALL SELECT 210123, 30510, 'lair_wave_size', '2'
    UNION ALL SELECT 210124, 30510, 'lair_passive_waves', '3'
    UNION ALL SELECT 210125, 30510, 'lair_respawn_delay', '600000'
    UNION ALL SELECT 210126, 30510, 'lair_creatures_respawn_delay', '600000'
    UNION ALL SELECT 210127, 30510, 'creature_xp', '0'
    UNION ALL SELECT 210128, 30510, 'creature_health', '1000'
    UNION ALL SELECT 210129, 30510, 'creature_strength', '1000'
    UNION ALL SELECT 210130, 30510, 'creature_constitution', '1000'
    UNION ALL SELECT 210131, 30511, 'lair_cell', '1627790'
    UNION ALL SELECT 210132, 30511, 'lair_slot_positions', '-131.3,-18.0,-57.5'
    UNION ALL SELECT 210133, 30511, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 210134, 30511, 'lair_fix_position', '1'
    UNION ALL SELECT 210135, 30511, 'lair_invisible', '1'
    UNION ALL SELECT 210136, 30511, 'lair_wave_size', '1'
    UNION ALL SELECT 210137, 30511, 'lair_passive_waves', '3'
    UNION ALL SELECT 210138, 30511, 'lair_respawn_delay', '600000'
    UNION ALL SELECT 210139, 30511, 'lair_creatures_respawn_delay', '600000'
    UNION ALL SELECT 210140, 30511, 'creature_xp', '0'
    UNION ALL SELECT 210141, 30511, 'creature_health', '1000'
    UNION ALL SELECT 210142, 30511, 'creature_strength', '1000'
    UNION ALL SELECT 210143, 30511, 'creature_constitution', '1000'
    UNION ALL SELECT 210144, 30512, 'lair_cell', '1627791'
    UNION ALL SELECT 210145, 30512, 'lair_slot_positions', '-75.9,-17.8,-79.5'
    UNION ALL SELECT 210146, 30512, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 210147, 30512, 'lair_fix_position', '1'
    UNION ALL SELECT 210148, 30512, 'lair_invisible', '1'
    UNION ALL SELECT 210149, 30512, 'lair_wave_size', '1'
    UNION ALL SELECT 210150, 30512, 'lair_passive_waves', '3'
    UNION ALL SELECT 210151, 30512, 'lair_respawn_delay', '600000'
    UNION ALL SELECT 210152, 30512, 'lair_creatures_respawn_delay', '600000'
    UNION ALL SELECT 210153, 30512, 'creature_xp', '0'
    UNION ALL SELECT 210154, 30512, 'creature_health', '1000'
    UNION ALL SELECT 210155, 30512, 'creature_strength', '1000'
    UNION ALL SELECT 210156, 30512, 'creature_constitution', '1000'
    UNION ALL SELECT 210157, 30513, 'lair_cell', '1627792'
    UNION ALL SELECT 210158, 30513, 'lair_slot_positions', '-72.5,-22.3,-110.5'
    UNION ALL SELECT 210159, 30513, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 210160, 30513, 'lair_fix_position', '1'
    UNION ALL SELECT 210161, 30513, 'lair_invisible', '1'
    UNION ALL SELECT 210162, 30513, 'lair_wave_size', '1'
    UNION ALL SELECT 210163, 30513, 'lair_passive_waves', '3'
    UNION ALL SELECT 210164, 30513, 'lair_respawn_delay', '3600000'
    UNION ALL SELECT 210165, 30513, 'lair_creatures_respawn_delay', '3600000'
    UNION ALL SELECT 210166, 30513, 'creature_xp', '0'
    UNION ALL SELECT 210167, 30513, 'creature_health', '1000'
    UNION ALL SELECT 210168, 30513, 'creature_strength', '1000'
    UNION ALL SELECT 210169, 30513, 'creature_constitution', '1000'
    UNION ALL SELECT 210170, 30514, 'lair_cell', '1627792'
    UNION ALL SELECT 210171, 30514, 'lair_slot_positions', '-52.5,-22.3,-110.5'
    UNION ALL SELECT 210172, 30514, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 210173, 30514, 'lair_fix_position', '1'
    UNION ALL SELECT 210174, 30514, 'lair_invisible', '1'
    UNION ALL SELECT 210175, 30514, 'lair_wave_size', '1'
    UNION ALL SELECT 210176, 30514, 'lair_passive_waves', '3'
    UNION ALL SELECT 210177, 30514, 'lair_respawn_delay', '3600000'
    UNION ALL SELECT 210178, 30514, 'lair_creatures_respawn_delay', '3600000'
    UNION ALL SELECT 210179, 30514, 'creature_xp', '0'
    UNION ALL SELECT 210180, 30514, 'creature_health', '1000'
    UNION ALL SELECT 210181, 30514, 'creature_strength', '1000'
    UNION ALL SELECT 210182, 30514, 'creature_constitution', '1000'
    UNION ALL SELECT 210183, 30515, 'lair_cell', '1627793'
    UNION ALL SELECT 210184, 30515, 'lair_slot_positions', '-133.2,-21.5,-108.8;-130.9,-21.7,-108.1'
    UNION ALL SELECT 210185, 30515, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 210186, 30515, 'lair_fix_position', '1'
    UNION ALL SELECT 210187, 30515, 'lair_invisible', '1'
    UNION ALL SELECT 210188, 30515, 'lair_wave_size', '2'
    UNION ALL SELECT 210189, 30515, 'lair_passive_waves', '3'
    UNION ALL SELECT 210190, 30515, 'lair_respawn_delay', '600000'
    UNION ALL SELECT 210191, 30515, 'lair_creatures_respawn_delay', '600000'
    UNION ALL SELECT 210192, 30515, 'creature_xp', '0'
    UNION ALL SELECT 210193, 30515, 'creature_health', '1000'
    UNION ALL SELECT 210194, 30515, 'creature_strength', '1000'
    UNION ALL SELECT 210195, 30515, 'creature_constitution', '1000'
    UNION ALL SELECT 210196, 30516, 'lair_cell', '1627793'
    UNION ALL SELECT 210197, 30516, 'lair_slot_positions', '-113.2,-22.2,-111.8;-110.9,-22.3,-111.1'
    UNION ALL SELECT 210198, 30516, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 210199, 30516, 'lair_fix_position', '1'
    UNION ALL SELECT 210200, 30516, 'lair_invisible', '1'
    UNION ALL SELECT 210201, 30516, 'lair_wave_size', '2'
    UNION ALL SELECT 210202, 30516, 'lair_passive_waves', '3'
    UNION ALL SELECT 210203, 30516, 'lair_respawn_delay', '600000'
    UNION ALL SELECT 210204, 30516, 'lair_creatures_respawn_delay', '600000'
    UNION ALL SELECT 210205, 30516, 'creature_xp', '0'
    UNION ALL SELECT 210206, 30516, 'creature_health', '1000'
    UNION ALL SELECT 210207, 30516, 'creature_strength', '1000'
    UNION ALL SELECT 210208, 30516, 'creature_constitution', '1000'
    UNION ALL SELECT 210209, 30517, 'lair_cell', '1627793'
    UNION ALL SELECT 210210, 30517, 'lair_slot_positions', '-92.2,-22.2,-111.8'
    UNION ALL SELECT 210211, 30517, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 210212, 30517, 'lair_fix_position', '1'
    UNION ALL SELECT 210213, 30517, 'lair_invisible', '1'
    UNION ALL SELECT 210214, 30517, 'lair_wave_size', '1'
    UNION ALL SELECT 210215, 30517, 'lair_passive_waves', '3'
    UNION ALL SELECT 210216, 30517, 'lair_respawn_delay', '600000'
    UNION ALL SELECT 210217, 30517, 'lair_creatures_respawn_delay', '600000'
    UNION ALL SELECT 210218, 30517, 'creature_xp', '0'
    UNION ALL SELECT 210219, 30517, 'creature_health', '1000'
    UNION ALL SELECT 210220, 30517, 'creature_strength', '1000'
    UNION ALL SELECT 210221, 30517, 'creature_constitution', '1000'
    UNION ALL SELECT 210222, 30518, 'lair_cell', '1627794'
    UNION ALL SELECT 210223, 30518, 'lair_slot_positions', '-131.2,-22.1,-89.5;-128.9,-22.1,-88.8'
    UNION ALL SELECT 210224, 30518, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 210225, 30518, 'lair_fix_position', '1'
    UNION ALL SELECT 210226, 30518, 'lair_invisible', '1'
    UNION ALL SELECT 210227, 30518, 'lair_wave_size', '2'
    UNION ALL SELECT 210228, 30518, 'lair_passive_waves', '3'
    UNION ALL SELECT 210229, 30518, 'lair_respawn_delay', '600000'
    UNION ALL SELECT 210230, 30518, 'lair_creatures_respawn_delay', '600000'
    UNION ALL SELECT 210231, 30518, 'creature_xp', '0'
    UNION ALL SELECT 210232, 30518, 'creature_health', '1000'
    UNION ALL SELECT 210233, 30518, 'creature_strength', '1000'
    UNION ALL SELECT 210234, 30518, 'creature_constitution', '1000'
    UNION ALL SELECT 210235, 30519, 'lair_cell', '1627795'
    UNION ALL SELECT 210236, 30519, 'lair_slot_positions', '-39.5,-22.1,-99.0'
    UNION ALL SELECT 210237, 30519, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 210238, 30519, 'lair_fix_position', '1'
    UNION ALL SELECT 210239, 30519, 'lair_invisible', '1'
    UNION ALL SELECT 210240, 30519, 'lair_wave_size', '1'
    UNION ALL SELECT 210241, 30519, 'lair_passive_waves', '3'
    UNION ALL SELECT 210242, 30519, 'lair_respawn_delay', '600000'
    UNION ALL SELECT 210243, 30519, 'lair_creatures_respawn_delay', '600000'
    UNION ALL SELECT 210244, 30519, 'creature_xp', '0'
    UNION ALL SELECT 210245, 30519, 'creature_health', '1000'
    UNION ALL SELECT 210246, 30519, 'creature_strength', '1000'
    UNION ALL SELECT 210247, 30519, 'creature_constitution', '1000'
    UNION ALL SELECT 210248, 30520, 'lair_cell', '1627796'
    UNION ALL SELECT 210249, 30520, 'lair_slot_positions', '-3.5,-30.2,-98.7;-1.2,-30.3,-98.0'
    UNION ALL SELECT 210250, 30520, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 210251, 30520, 'lair_fix_position', '1'
    UNION ALL SELECT 210252, 30520, 'lair_invisible', '1'
    UNION ALL SELECT 210253, 30520, 'lair_wave_size', '2'
    UNION ALL SELECT 210254, 30520, 'lair_passive_waves', '3'
    UNION ALL SELECT 210255, 30520, 'lair_respawn_delay', '3600000'
    UNION ALL SELECT 210256, 30520, 'lair_creatures_respawn_delay', '3600000'
    UNION ALL SELECT 210257, 30520, 'creature_xp', '0'
    UNION ALL SELECT 210258, 30520, 'creature_health', '1000'
    UNION ALL SELECT 210259, 30520, 'creature_strength', '1000'
    UNION ALL SELECT 210260, 30520, 'creature_constitution', '1000'
    UNION ALL SELECT 210261, 30521, 'lair_cell', '1627797'
    UNION ALL SELECT 210262, 30521, 'lair_slot_positions', '23.5,-30.1,-97.0'
    UNION ALL SELECT 210263, 30521, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 210264, 30521, 'lair_fix_position', '1'
    UNION ALL SELECT 210265, 30521, 'lair_invisible', '1'
    UNION ALL SELECT 210266, 30521, 'lair_wave_size', '1'
    UNION ALL SELECT 210267, 30521, 'lair_passive_waves', '3'
    UNION ALL SELECT 210268, 30521, 'lair_respawn_delay', '600000'
    UNION ALL SELECT 210269, 30521, 'lair_creatures_respawn_delay', '600000'
    UNION ALL SELECT 210270, 30521, 'creature_xp', '0'
    UNION ALL SELECT 210271, 30521, 'creature_health', '1000'
    UNION ALL SELECT 210272, 30521, 'creature_strength', '1000'
    UNION ALL SELECT 210273, 30521, 'creature_constitution', '1000'
    UNION ALL SELECT 210274, 30522, 'lair_cell', '1627798'
    UNION ALL SELECT 210275, 30522, 'lair_slot_positions', '22.7,-31.8,-85.5'
    UNION ALL SELECT 210276, 30522, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 210277, 30522, 'lair_fix_position', '1'
    UNION ALL SELECT 210278, 30522, 'lair_invisible', '1'
    UNION ALL SELECT 210279, 30522, 'lair_wave_size', '1'
    UNION ALL SELECT 210280, 30522, 'lair_passive_waves', '3'
    UNION ALL SELECT 210281, 30522, 'lair_respawn_delay', '3600000'
    UNION ALL SELECT 210282, 30522, 'lair_creatures_respawn_delay', '3600000'
    UNION ALL SELECT 210283, 30522, 'creature_xp', '0'
    UNION ALL SELECT 210284, 30522, 'creature_health', '1000'
    UNION ALL SELECT 210285, 30522, 'creature_strength', '1000'
    UNION ALL SELECT 210286, 30522, 'creature_constitution', '1000'
    UNION ALL SELECT 210287, 30523, 'lair_cell', '1627798'
    UNION ALL SELECT 210288, 30523, 'lair_slot_positions', '33.7,-31.2,-79.5;36.0,-30.9,-78.8'
    UNION ALL SELECT 210289, 30523, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 210290, 30523, 'lair_fix_position', '1'
    UNION ALL SELECT 210291, 30523, 'lair_invisible', '1'
    UNION ALL SELECT 210292, 30523, 'lair_wave_size', '2'
    UNION ALL SELECT 210293, 30523, 'lair_passive_waves', '3'
    UNION ALL SELECT 210294, 30523, 'lair_respawn_delay', '600000'
    UNION ALL SELECT 210295, 30523, 'lair_creatures_respawn_delay', '600000'
    UNION ALL SELECT 210296, 30523, 'creature_xp', '0'
    UNION ALL SELECT 210297, 30523, 'creature_health', '1000'
    UNION ALL SELECT 210298, 30523, 'creature_strength', '1000'
    UNION ALL SELECT 210299, 30523, 'creature_constitution', '1000'
    UNION ALL SELECT 210300, 30524, 'lair_cell', '1627799'
    UNION ALL SELECT 210301, 30524, 'lair_slot_positions', '-61.9,-21.8,-122.5'
    UNION ALL SELECT 210302, 30524, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 210303, 30524, 'lair_fix_position', '1'
    UNION ALL SELECT 210304, 30524, 'lair_invisible', '1'
    UNION ALL SELECT 210305, 30524, 'lair_wave_size', '1'
    UNION ALL SELECT 210306, 30524, 'lair_passive_waves', '3'
    UNION ALL SELECT 210307, 30524, 'lair_respawn_delay', '600000'
    UNION ALL SELECT 210308, 30524, 'lair_creatures_respawn_delay', '600000'
    UNION ALL SELECT 210309, 30524, 'creature_xp', '0'
    UNION ALL SELECT 210310, 30524, 'creature_health', '1000'
    UNION ALL SELECT 210311, 30524, 'creature_strength', '1000'
    UNION ALL SELECT 210312, 30524, 'creature_constitution', '1000'
    UNION ALL SELECT 210313, 30525, 'lair_cell', '1627800'
    UNION ALL SELECT 210314, 30525, 'lair_slot_positions', '-47.5,-21.8,-157.9'
    UNION ALL SELECT 210315, 30525, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 210316, 30525, 'lair_fix_position', '1'
    UNION ALL SELECT 210317, 30525, 'lair_invisible', '1'
    UNION ALL SELECT 210318, 30525, 'lair_wave_size', '1'
    UNION ALL SELECT 210319, 30525, 'lair_passive_waves', '3'
    UNION ALL SELECT 210320, 30525, 'lair_respawn_delay', '600000'
    UNION ALL SELECT 210321, 30525, 'lair_creatures_respawn_delay', '600000'
    UNION ALL SELECT 210322, 30525, 'creature_xp', '0'
    UNION ALL SELECT 210323, 30525, 'creature_health', '1000'
    UNION ALL SELECT 210324, 30525, 'creature_strength', '1000'
    UNION ALL SELECT 210325, 30525, 'creature_constitution', '1000'
    UNION ALL SELECT 210326, 30526, 'lair_cell', '1627802'
    UNION ALL SELECT 210327, 30526, 'lair_slot_positions', '-20.5,-22.0,-116.5'
    UNION ALL SELECT 210328, 30526, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 210329, 30526, 'lair_fix_position', '1'
    UNION ALL SELECT 210330, 30526, 'lair_invisible', '1'
    UNION ALL SELECT 210331, 30526, 'lair_wave_size', '1'
    UNION ALL SELECT 210332, 30526, 'lair_passive_waves', '3'
    UNION ALL SELECT 210333, 30526, 'lair_respawn_delay', '600000'
    UNION ALL SELECT 210334, 30526, 'lair_creatures_respawn_delay', '600000'
    UNION ALL SELECT 210335, 30526, 'creature_xp', '0'
    UNION ALL SELECT 210336, 30526, 'creature_health', '1000'
    UNION ALL SELECT 210337, 30526, 'creature_strength', '1000'
    UNION ALL SELECT 210338, 30526, 'creature_constitution', '1000'
    UNION ALL SELECT 210339, 30527, 'lair_cell', '1627803'
    UNION ALL SELECT 210340, 30527, 'lair_slot_positions', '-20.5,-23.0,-153.7;-18.2,-22.6,-153.0'
    UNION ALL SELECT 210341, 30527, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 210342, 30527, 'lair_fix_position', '1'
    UNION ALL SELECT 210343, 30527, 'lair_invisible', '1'
    UNION ALL SELECT 210344, 30527, 'lair_wave_size', '2'
    UNION ALL SELECT 210345, 30527, 'lair_passive_waves', '3'
    UNION ALL SELECT 210346, 30527, 'lair_respawn_delay', '600000'
    UNION ALL SELECT 210347, 30527, 'lair_creatures_respawn_delay', '600000'
    UNION ALL SELECT 210348, 30527, 'creature_xp', '0'
    UNION ALL SELECT 210349, 30527, 'creature_health', '1000'
    UNION ALL SELECT 210350, 30527, 'creature_strength', '1000'
    UNION ALL SELECT 210351, 30527, 'creature_constitution', '1000'
    UNION ALL SELECT 210352, 30528, 'lair_cell', '1627803'
    UNION ALL SELECT 210353, 30528, 'lair_slot_positions', '-27.5,-23.4,-166.7;-27.0,-23.7,-164.4'
    UNION ALL SELECT 210354, 30528, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 210355, 30528, 'lair_fix_position', '1'
    UNION ALL SELECT 210356, 30528, 'lair_invisible', '1'
    UNION ALL SELECT 210357, 30528, 'lair_wave_size', '2'
    UNION ALL SELECT 210358, 30528, 'lair_passive_waves', '3'
    UNION ALL SELECT 210359, 30528, 'lair_respawn_delay', '600000'
    UNION ALL SELECT 210360, 30528, 'lair_creatures_respawn_delay', '600000'
    UNION ALL SELECT 210361, 30528, 'creature_xp', '0'
    UNION ALL SELECT 210362, 30528, 'creature_health', '1000'
    UNION ALL SELECT 210363, 30528, 'creature_strength', '1000'
    UNION ALL SELECT 210364, 30528, 'creature_constitution', '1000'
    UNION ALL SELECT 210365, 30529, 'lair_cell', '1627805'
    UNION ALL SELECT 210366, 30529, 'lair_slot_positions', '-75.5,-22.0,-158.5;-73.2,-22.0,-157.8'
    UNION ALL SELECT 210367, 30529, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 210368, 30529, 'lair_fix_position', '1'
    UNION ALL SELECT 210369, 30529, 'lair_invisible', '1'
    UNION ALL SELECT 210370, 30529, 'lair_wave_size', '2'
    UNION ALL SELECT 210371, 30529, 'lair_passive_waves', '3'
    UNION ALL SELECT 210372, 30529, 'lair_respawn_delay', '600000'
    UNION ALL SELECT 210373, 30529, 'lair_creatures_respawn_delay', '600000'
    UNION ALL SELECT 210374, 30529, 'creature_xp', '0'
    UNION ALL SELECT 210375, 30529, 'creature_health', '1000'
    UNION ALL SELECT 210376, 30529, 'creature_strength', '1000'
    UNION ALL SELECT 210377, 30529, 'creature_constitution', '1000'
    UNION ALL SELECT 210378, 30530, 'lair_cell', '1627805'
    UNION ALL SELECT 210379, 30530, 'lair_slot_positions', '-78.5,-22.0,-155.5;-76.2,-22.0,-154.8'
    UNION ALL SELECT 210380, 30530, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 210381, 30530, 'lair_fix_position', '1'
    UNION ALL SELECT 210382, 30530, 'lair_invisible', '1'
    UNION ALL SELECT 210383, 30530, 'lair_wave_size', '2'
    UNION ALL SELECT 210384, 30530, 'lair_passive_waves', '3'
    UNION ALL SELECT 210385, 30530, 'lair_respawn_delay', '600000'
    UNION ALL SELECT 210386, 30530, 'lair_creatures_respawn_delay', '600000'
    UNION ALL SELECT 210387, 30530, 'creature_xp', '0'
    UNION ALL SELECT 210388, 30530, 'creature_health', '1000'
    UNION ALL SELECT 210389, 30530, 'creature_strength', '1000'
    UNION ALL SELECT 210390, 30530, 'creature_constitution', '1000'
    UNION ALL SELECT 210391, 30531, 'lair_cell', '1627806'
    UNION ALL SELECT 210392, 30531, 'lair_slot_positions', '-78.5,-22.0,-175.3'
    UNION ALL SELECT 210393, 30531, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 210394, 30531, 'lair_fix_position', '1'
    UNION ALL SELECT 210395, 30531, 'lair_invisible', '1'
    UNION ALL SELECT 210396, 30531, 'lair_wave_size', '1'
    UNION ALL SELECT 210397, 30531, 'lair_passive_waves', '3'
    UNION ALL SELECT 210398, 30531, 'lair_respawn_delay', '600000'
    UNION ALL SELECT 210399, 30531, 'lair_creatures_respawn_delay', '600000'
    UNION ALL SELECT 210400, 30531, 'creature_xp', '0'
    UNION ALL SELECT 210401, 30531, 'creature_health', '1000'
    UNION ALL SELECT 210402, 30531, 'creature_strength', '1000'
    UNION ALL SELECT 210403, 30531, 'creature_constitution', '1000'
    UNION ALL SELECT 210404, 30532, 'lair_cell', '1627807'
    UNION ALL SELECT 210405, 30532, 'lair_slot_positions', '-103.5,-26.0,-180.5'
    UNION ALL SELECT 210406, 30532, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 210407, 30532, 'lair_fix_position', '1'
    UNION ALL SELECT 210408, 30532, 'lair_invisible', '1'
    UNION ALL SELECT 210409, 30532, 'lair_wave_size', '1'
    UNION ALL SELECT 210410, 30532, 'lair_passive_waves', '3'
    UNION ALL SELECT 210411, 30532, 'lair_respawn_delay', '600000'
    UNION ALL SELECT 210412, 30532, 'lair_creatures_respawn_delay', '600000'
    UNION ALL SELECT 210413, 30532, 'creature_xp', '0'
    UNION ALL SELECT 210414, 30532, 'creature_health', '1000'
    UNION ALL SELECT 210415, 30532, 'creature_strength', '1000'
    UNION ALL SELECT 210416, 30532, 'creature_constitution', '1000'
    UNION ALL SELECT 210417, 30533, 'lair_cell', '1627807'
    UNION ALL SELECT 210418, 30533, 'lair_slot_positions', '-104.5,-32.2,-200.5'
    UNION ALL SELECT 210419, 30533, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 210420, 30533, 'lair_fix_position', '1'
    UNION ALL SELECT 210421, 30533, 'lair_invisible', '1'
    UNION ALL SELECT 210422, 30533, 'lair_wave_size', '1'
    UNION ALL SELECT 210423, 30533, 'lair_passive_waves', '3'
    UNION ALL SELECT 210424, 30533, 'lair_respawn_delay', '600000'
    UNION ALL SELECT 210425, 30533, 'lair_creatures_respawn_delay', '600000'
    UNION ALL SELECT 210426, 30533, 'creature_xp', '0'
    UNION ALL SELECT 210427, 30533, 'creature_health', '1000'
    UNION ALL SELECT 210428, 30533, 'creature_strength', '1000'
    UNION ALL SELECT 210429, 30533, 'creature_constitution', '1000'
    UNION ALL SELECT 210430, 30534, 'lair_cell', '1627809'
    UNION ALL SELECT 210431, 30534, 'lair_slot_positions', '-102.5,-33.8,-227.9'
    UNION ALL SELECT 210432, 30534, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 210433, 30534, 'lair_fix_position', '1'
    UNION ALL SELECT 210434, 30534, 'lair_invisible', '1'
    UNION ALL SELECT 210435, 30534, 'lair_wave_size', '1'
    UNION ALL SELECT 210436, 30534, 'lair_passive_waves', '3'
    UNION ALL SELECT 210437, 30534, 'lair_respawn_delay', '3600000'
    UNION ALL SELECT 210438, 30534, 'lair_creatures_respawn_delay', '3600000'
    UNION ALL SELECT 210439, 30534, 'creature_xp', '0'
    UNION ALL SELECT 210440, 30534, 'creature_health', '1000'
    UNION ALL SELECT 210441, 30534, 'creature_strength', '1000'
    UNION ALL SELECT 210442, 30534, 'creature_constitution', '1000'
    UNION ALL SELECT 210443, 30535, 'lair_cell', '1627809'
    UNION ALL SELECT 210444, 30535, 'lair_slot_positions', '-84.5,-33.8,-227.9'
    UNION ALL SELECT 210445, 30535, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 210446, 30535, 'lair_fix_position', '1'
    UNION ALL SELECT 210447, 30535, 'lair_invisible', '1'
    UNION ALL SELECT 210448, 30535, 'lair_wave_size', '1'
    UNION ALL SELECT 210449, 30535, 'lair_passive_waves', '3'
    UNION ALL SELECT 210450, 30535, 'lair_respawn_delay', '600000'
    UNION ALL SELECT 210451, 30535, 'lair_creatures_respawn_delay', '600000'
    UNION ALL SELECT 210452, 30535, 'creature_xp', '0'
    UNION ALL SELECT 210453, 30535, 'creature_health', '1000'
    UNION ALL SELECT 210454, 30535, 'creature_strength', '1000'
    UNION ALL SELECT 210455, 30535, 'creature_constitution', '1000'
    UNION ALL SELECT 210456, 30536, 'lair_cell', '1627810'
    UNION ALL SELECT 210457, 30536, 'lair_slot_positions', '-70.5,-33.8,-228.5'
    UNION ALL SELECT 210458, 30536, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 210459, 30536, 'lair_fix_position', '1'
    UNION ALL SELECT 210460, 30536, 'lair_invisible', '1'
    UNION ALL SELECT 210461, 30536, 'lair_wave_size', '1'
    UNION ALL SELECT 210462, 30536, 'lair_passive_waves', '3'
    UNION ALL SELECT 210463, 30536, 'lair_respawn_delay', '3600000'
    UNION ALL SELECT 210464, 30536, 'lair_creatures_respawn_delay', '3600000'
    UNION ALL SELECT 210465, 30536, 'creature_xp', '0'
    UNION ALL SELECT 210466, 30536, 'creature_health', '1000'
    UNION ALL SELECT 210467, 30536, 'creature_strength', '1000'
    UNION ALL SELECT 210468, 30536, 'creature_constitution', '1000'
    UNION ALL SELECT 210469, 30537, 'lair_cell', '1627812'
    UNION ALL SELECT 210470, 30537, 'lair_slot_positions', '-58.0,-34.0,-281.1'
    UNION ALL SELECT 210471, 30537, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 210472, 30537, 'lair_fix_position', '1'
    UNION ALL SELECT 210473, 30537, 'lair_invisible', '1'
    UNION ALL SELECT 210474, 30537, 'lair_wave_size', '1'
    UNION ALL SELECT 210475, 30537, 'lair_passive_waves', '3'
    UNION ALL SELECT 210476, 30537, 'lair_respawn_delay', '600000'
    UNION ALL SELECT 210477, 30537, 'lair_creatures_respawn_delay', '600000'
    UNION ALL SELECT 210478, 30537, 'creature_xp', '0'
    UNION ALL SELECT 210479, 30537, 'creature_health', '1000'
    UNION ALL SELECT 210480, 30537, 'creature_strength', '1000'
    UNION ALL SELECT 210481, 30537, 'creature_constitution', '1000'
    UNION ALL SELECT 210482, 30538, 'lair_cell', '1627812'
    UNION ALL SELECT 210483, 30538, 'lair_slot_positions', '-74.0,-34.0,-281.1'
    UNION ALL SELECT 210484, 30538, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 210485, 30538, 'lair_fix_position', '1'
    UNION ALL SELECT 210486, 30538, 'lair_invisible', '1'
    UNION ALL SELECT 210487, 30538, 'lair_wave_size', '1'
    UNION ALL SELECT 210488, 30538, 'lair_passive_waves', '3'
    UNION ALL SELECT 210489, 30538, 'lair_respawn_delay', '600000'
    UNION ALL SELECT 210490, 30538, 'lair_creatures_respawn_delay', '600000'
    UNION ALL SELECT 210491, 30538, 'creature_xp', '0'
    UNION ALL SELECT 210492, 30538, 'creature_health', '1000'
    UNION ALL SELECT 210493, 30538, 'creature_strength', '1000'
    UNION ALL SELECT 210494, 30538, 'creature_constitution', '1000'
    UNION ALL SELECT 210495, 30539, 'lair_cell', '1627813'
    UNION ALL SELECT 210496, 30539, 'lair_slot_positions', '-125.5,-34.0,-252.5;-125.0,-34.0,-250.2'
    UNION ALL SELECT 210497, 30539, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 210498, 30539, 'lair_fix_position', '1'
    UNION ALL SELECT 210499, 30539, 'lair_invisible', '1'
    UNION ALL SELECT 210500, 30539, 'lair_wave_size', '2'
    UNION ALL SELECT 210501, 30539, 'lair_passive_waves', '3'
    UNION ALL SELECT 210502, 30539, 'lair_respawn_delay', '3600000'
    UNION ALL SELECT 210503, 30539, 'lair_creatures_respawn_delay', '3600000'
    UNION ALL SELECT 210504, 30539, 'creature_xp', '0'
    UNION ALL SELECT 210505, 30539, 'creature_health', '1000'
    UNION ALL SELECT 210506, 30539, 'creature_strength', '1000'
    UNION ALL SELECT 210507, 30539, 'creature_constitution', '1000'
    UNION ALL SELECT 210508, 30540, 'lair_cell', '1627815'
    UNION ALL SELECT 210509, 30540, 'lair_slot_positions', '-142.0,-34.0,-197.5;-139.7,-34.0,-196.8'
    UNION ALL SELECT 210510, 30540, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 210511, 30540, 'lair_fix_position', '1'
    UNION ALL SELECT 210512, 30540, 'lair_invisible', '1'
    UNION ALL SELECT 210513, 30540, 'lair_wave_size', '2'
    UNION ALL SELECT 210514, 30540, 'lair_passive_waves', '3'
    UNION ALL SELECT 210515, 30540, 'lair_respawn_delay', '600000'
    UNION ALL SELECT 210516, 30540, 'lair_creatures_respawn_delay', '600000'
    UNION ALL SELECT 210517, 30540, 'creature_xp', '0'
    UNION ALL SELECT 210518, 30540, 'creature_health', '1000'
    UNION ALL SELECT 210519, 30540, 'creature_strength', '1000'
    UNION ALL SELECT 210520, 30540, 'creature_constitution', '1000'
    UNION ALL SELECT 210521, 30541, 'lair_cell', '1627815'
    UNION ALL SELECT 210522, 30541, 'lair_slot_positions', '-142.0,-34.0,-182.5'
    UNION ALL SELECT 210523, 30541, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 210524, 30541, 'lair_fix_position', '1'
    UNION ALL SELECT 210525, 30541, 'lair_invisible', '1'
    UNION ALL SELECT 210526, 30541, 'lair_wave_size', '1'
    UNION ALL SELECT 210527, 30541, 'lair_passive_waves', '3'
    UNION ALL SELECT 210528, 30541, 'lair_respawn_delay', '600000'
    UNION ALL SELECT 210529, 30541, 'lair_creatures_respawn_delay', '600000'
    UNION ALL SELECT 210530, 30541, 'creature_xp', '0'
    UNION ALL SELECT 210531, 30541, 'creature_health', '1000'
    UNION ALL SELECT 210532, 30541, 'creature_strength', '1000'
    UNION ALL SELECT 210533, 30541, 'creature_constitution', '1000'
    UNION ALL SELECT 210534, 30542, 'lair_cell', '1627817'
    UNION ALL SELECT 210535, 30542, 'lair_slot_positions', '-137.6,-34.1,-311.5;-135.3,-33.8,-310.8'
    UNION ALL SELECT 210536, 30542, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 210537, 30542, 'lair_fix_position', '1'
    UNION ALL SELECT 210538, 30542, 'lair_invisible', '1'
    UNION ALL SELECT 210539, 30542, 'lair_wave_size', '2'
    UNION ALL SELECT 210540, 30542, 'lair_passive_waves', '3'
    UNION ALL SELECT 210541, 30542, 'lair_respawn_delay', '3600000'
    UNION ALL SELECT 210542, 30542, 'lair_creatures_respawn_delay', '3600000'
    UNION ALL SELECT 210543, 30542, 'creature_xp', '0'
    UNION ALL SELECT 210544, 30542, 'creature_health', '1000'
    UNION ALL SELECT 210545, 30542, 'creature_strength', '1000'
    UNION ALL SELECT 210546, 30542, 'creature_constitution', '1000'
    UNION ALL SELECT 210547, 30543, 'lair_cell', '1627817'
    UNION ALL SELECT 210548, 30543, 'lair_slot_positions', '-135.6,-33.8,-299.5;-133.3,-34.0,-298.8'
    UNION ALL SELECT 210549, 30543, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 210550, 30543, 'lair_fix_position', '1'
    UNION ALL SELECT 210551, 30543, 'lair_invisible', '1'
    UNION ALL SELECT 210552, 30543, 'lair_wave_size', '2'
    UNION ALL SELECT 210553, 30543, 'lair_passive_waves', '3'
    UNION ALL SELECT 210554, 30543, 'lair_respawn_delay', '600000'
    UNION ALL SELECT 210555, 30543, 'lair_creatures_respawn_delay', '600000'
    UNION ALL SELECT 210556, 30543, 'creature_xp', '0'
    UNION ALL SELECT 210557, 30543, 'creature_health', '1000'
    UNION ALL SELECT 210558, 30543, 'creature_strength', '1000'
    UNION ALL SELECT 210559, 30543, 'creature_constitution', '1000'
    UNION ALL SELECT 210560, 30544, 'lair_cell', '1627817'
    UNION ALL SELECT 210561, 30544, 'lair_slot_positions', '-139.6,-34.2,-339.5'
    UNION ALL SELECT 210562, 30544, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 210563, 30544, 'lair_fix_position', '1'
    UNION ALL SELECT 210564, 30544, 'lair_invisible', '1'
    UNION ALL SELECT 210565, 30544, 'lair_wave_size', '1'
    UNION ALL SELECT 210566, 30544, 'lair_passive_waves', '3'
    UNION ALL SELECT 210567, 30544, 'lair_respawn_delay', '3600000'
    UNION ALL SELECT 210568, 30544, 'lair_creatures_respawn_delay', '3600000'
    UNION ALL SELECT 210569, 30544, 'creature_xp', '0'
    UNION ALL SELECT 210570, 30544, 'creature_health', '1000'
    UNION ALL SELECT 210571, 30544, 'creature_strength', '1000'
    UNION ALL SELECT 210572, 30544, 'creature_constitution', '1000'
    UNION ALL SELECT 210573, 30545, 'lair_cell', '1627817'
    UNION ALL SELECT 210574, 30545, 'lair_slot_positions', '-132.6,-34.0,-320.5'
    UNION ALL SELECT 210575, 30545, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 210576, 30545, 'lair_fix_position', '1'
    UNION ALL SELECT 210577, 30545, 'lair_invisible', '1'
    UNION ALL SELECT 210578, 30545, 'lair_wave_size', '1'
    UNION ALL SELECT 210579, 30545, 'lair_passive_waves', '3'
    UNION ALL SELECT 210580, 30545, 'lair_respawn_delay', '600000'
    UNION ALL SELECT 210581, 30545, 'lair_creatures_respawn_delay', '600000'
    UNION ALL SELECT 210582, 30545, 'creature_xp', '0'
    UNION ALL SELECT 210583, 30545, 'creature_health', '1000'
    UNION ALL SELECT 210584, 30545, 'creature_strength', '1000'
    UNION ALL SELECT 210585, 30545, 'creature_constitution', '1000'
    UNION ALL SELECT 210586, 30546, 'lair_cell', '1627818'
    UNION ALL SELECT 210587, 30546, 'lair_slot_positions', '-155.0,-33.8,-375.6;-152.8,-34.0,-374.9'
    UNION ALL SELECT 210588, 30546, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 210589, 30546, 'lair_fix_position', '1'
    UNION ALL SELECT 210590, 30546, 'lair_invisible', '1'
    UNION ALL SELECT 210591, 30546, 'lair_wave_size', '2'
    UNION ALL SELECT 210592, 30546, 'lair_passive_waves', '3'
    UNION ALL SELECT 210593, 30546, 'lair_respawn_delay', '600000'
    UNION ALL SELECT 210594, 30546, 'lair_creatures_respawn_delay', '600000'
    UNION ALL SELECT 210595, 30546, 'creature_xp', '0'
    UNION ALL SELECT 210596, 30546, 'creature_health', '1000'
    UNION ALL SELECT 210597, 30546, 'creature_strength', '1000'
    UNION ALL SELECT 210598, 30546, 'creature_constitution', '1000'
    UNION ALL SELECT 210599, 30547, 'lair_cell', '1627818'
    UNION ALL SELECT 210600, 30547, 'lair_slot_positions', '-151.0,-33.6,-356.6;-148.8,-33.6,-355.9'
    UNION ALL SELECT 210601, 30547, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 210602, 30547, 'lair_fix_position', '1'
    UNION ALL SELECT 210603, 30547, 'lair_invisible', '1'
    UNION ALL SELECT 210604, 30547, 'lair_wave_size', '2'
    UNION ALL SELECT 210605, 30547, 'lair_passive_waves', '3'
    UNION ALL SELECT 210606, 30547, 'lair_respawn_delay', '3600000'
    UNION ALL SELECT 210607, 30547, 'lair_creatures_respawn_delay', '3600000'
    UNION ALL SELECT 210608, 30547, 'creature_xp', '0'
    UNION ALL SELECT 210609, 30547, 'creature_health', '1000'
    UNION ALL SELECT 210610, 30547, 'creature_strength', '1000'
    UNION ALL SELECT 210611, 30547, 'creature_constitution', '1000'
    UNION ALL SELECT 210612, 30548, 'lair_cell', '1627818'
    UNION ALL SELECT 210613, 30548, 'lair_slot_positions', '-141.0,-33.6,-388.6'
    UNION ALL SELECT 210614, 30548, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 210615, 30548, 'lair_fix_position', '1'
    UNION ALL SELECT 210616, 30548, 'lair_invisible', '1'
    UNION ALL SELECT 210617, 30548, 'lair_wave_size', '1'
    UNION ALL SELECT 210618, 30548, 'lair_passive_waves', '3'
    UNION ALL SELECT 210619, 30548, 'lair_respawn_delay', '600000'
    UNION ALL SELECT 210620, 30548, 'lair_creatures_respawn_delay', '600000'
    UNION ALL SELECT 210621, 30548, 'creature_xp', '0'
    UNION ALL SELECT 210622, 30548, 'creature_health', '1000'
    UNION ALL SELECT 210623, 30548, 'creature_strength', '1000'
    UNION ALL SELECT 210624, 30548, 'creature_constitution', '1000'
    UNION ALL SELECT 210625, 30549, 'lair_cell', '1627819'
    UNION ALL SELECT 210626, 30549, 'lair_slot_positions', '-91.5,-34.2,-372.5;-89.2,-34.0,-371.8'
    UNION ALL SELECT 210627, 30549, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 210628, 30549, 'lair_fix_position', '1'
    UNION ALL SELECT 210629, 30549, 'lair_invisible', '1'
    UNION ALL SELECT 210630, 30549, 'lair_wave_size', '2'
    UNION ALL SELECT 210631, 30549, 'lair_passive_waves', '3'
    UNION ALL SELECT 210632, 30549, 'lair_respawn_delay', '600000'
    UNION ALL SELECT 210633, 30549, 'lair_creatures_respawn_delay', '600000'
    UNION ALL SELECT 210634, 30549, 'creature_xp', '0'
    UNION ALL SELECT 210635, 30549, 'creature_health', '1000'
    UNION ALL SELECT 210636, 30549, 'creature_strength', '1000'
    UNION ALL SELECT 210637, 30549, 'creature_constitution', '1000'
    UNION ALL SELECT 210638, 30550, 'lair_cell', '1627819'
    UNION ALL SELECT 210639, 30550, 'lair_slot_positions', '-85.5,-33.3,-348.5;-83.2,-33.7,-347.8'
    UNION ALL SELECT 210640, 30550, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 210641, 30550, 'lair_fix_position', '1'
    UNION ALL SELECT 210642, 30550, 'lair_invisible', '1'
    UNION ALL SELECT 210643, 30550, 'lair_wave_size', '2'
    UNION ALL SELECT 210644, 30550, 'lair_passive_waves', '3'
    UNION ALL SELECT 210645, 30550, 'lair_respawn_delay', '600000'
    UNION ALL SELECT 210646, 30550, 'lair_creatures_respawn_delay', '600000'
    UNION ALL SELECT 210647, 30550, 'creature_xp', '0'
    UNION ALL SELECT 210648, 30550, 'creature_health', '1000'
    UNION ALL SELECT 210649, 30550, 'creature_strength', '1000'
    UNION ALL SELECT 210650, 30550, 'creature_constitution', '1000'
    UNION ALL SELECT 210651, 30551, 'lair_cell', '1627819'
    UNION ALL SELECT 210652, 30551, 'lair_slot_positions', '-77.5,-33.7,-387.5'
    UNION ALL SELECT 210653, 30551, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 210654, 30551, 'lair_fix_position', '1'
    UNION ALL SELECT 210655, 30551, 'lair_invisible', '1'
    UNION ALL SELECT 210656, 30551, 'lair_wave_size', '1'
    UNION ALL SELECT 210657, 30551, 'lair_passive_waves', '3'
    UNION ALL SELECT 210658, 30551, 'lair_respawn_delay', '600000'
    UNION ALL SELECT 210659, 30551, 'lair_creatures_respawn_delay', '600000'
    UNION ALL SELECT 210660, 30551, 'creature_xp', '0'
    UNION ALL SELECT 210661, 30551, 'creature_health', '1000'
    UNION ALL SELECT 210662, 30551, 'creature_strength', '1000'
    UNION ALL SELECT 210663, 30551, 'creature_constitution', '1000'
    UNION ALL SELECT 210664, 30552, 'lair_cell', '1627820'
    UNION ALL SELECT 210665, 30552, 'lair_slot_positions', '-73.2,-33.8,-405.5'
    UNION ALL SELECT 210666, 30552, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 210667, 30552, 'lair_fix_position', '1'
    UNION ALL SELECT 210668, 30552, 'lair_invisible', '1'
    UNION ALL SELECT 210669, 30552, 'lair_wave_size', '1'
    UNION ALL SELECT 210670, 30552, 'lair_passive_waves', '3'
    UNION ALL SELECT 210671, 30552, 'lair_respawn_delay', '3600000'
    UNION ALL SELECT 210672, 30552, 'lair_creatures_respawn_delay', '3600000'
    UNION ALL SELECT 210673, 30552, 'creature_xp', '0'
    UNION ALL SELECT 210674, 30552, 'creature_health', '1000'
    UNION ALL SELECT 210675, 30552, 'creature_strength', '1000'
    UNION ALL SELECT 210676, 30552, 'creature_constitution', '1000'
    UNION ALL SELECT 210677, 30553, 'lair_cell', '1627820'
    UNION ALL SELECT 210678, 30553, 'lair_slot_positions', '-55.2,-34.0,-409.5;-52.9,-34.1,-408.8'
    UNION ALL SELECT 210679, 30553, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 210680, 30553, 'lair_fix_position', '1'
    UNION ALL SELECT 210681, 30553, 'lair_invisible', '1'
    UNION ALL SELECT 210682, 30553, 'lair_wave_size', '2'
    UNION ALL SELECT 210683, 30553, 'lair_passive_waves', '3'
    UNION ALL SELECT 210684, 30553, 'lair_respawn_delay', '600000'
    UNION ALL SELECT 210685, 30553, 'lair_creatures_respawn_delay', '600000'
    UNION ALL SELECT 210686, 30553, 'creature_xp', '0'
    UNION ALL SELECT 210687, 30553, 'creature_health', '1000'
    UNION ALL SELECT 210688, 30553, 'creature_strength', '1000'
    UNION ALL SELECT 210689, 30553, 'creature_constitution', '1000'
    UNION ALL SELECT 210690, 30554, 'lair_cell', '1627821'
    UNION ALL SELECT 210691, 30554, 'lair_slot_positions', '-25.0,-34.1,-418.1'
    UNION ALL SELECT 210692, 30554, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 210693, 30554, 'lair_fix_position', '1'
    UNION ALL SELECT 210694, 30554, 'lair_invisible', '1'
    UNION ALL SELECT 210695, 30554, 'lair_wave_size', '1'
    UNION ALL SELECT 210696, 30554, 'lair_passive_waves', '3'
    UNION ALL SELECT 210697, 30554, 'lair_respawn_delay', '600000'
    UNION ALL SELECT 210698, 30554, 'lair_creatures_respawn_delay', '600000'
    UNION ALL SELECT 210699, 30554, 'creature_xp', '0'
    UNION ALL SELECT 210700, 30554, 'creature_health', '1000'
    UNION ALL SELECT 210701, 30554, 'creature_strength', '1000'
    UNION ALL SELECT 210702, 30554, 'creature_constitution', '1000'
    UNION ALL SELECT 210703, 30555, 'lair_cell', '1627822'
    UNION ALL SELECT 210704, 30555, 'lair_slot_positions', '2.5,-34.0,-413.3;4.8,-34.0,-412.6'
    UNION ALL SELECT 210705, 30555, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 210706, 30555, 'lair_fix_position', '1'
    UNION ALL SELECT 210707, 30555, 'lair_invisible', '1'
    UNION ALL SELECT 210708, 30555, 'lair_wave_size', '2'
    UNION ALL SELECT 210709, 30555, 'lair_passive_waves', '3'
    UNION ALL SELECT 210710, 30555, 'lair_respawn_delay', '600000'
    UNION ALL SELECT 210711, 30555, 'lair_creatures_respawn_delay', '600000'
    UNION ALL SELECT 210712, 30555, 'creature_xp', '0'
    UNION ALL SELECT 210713, 30555, 'creature_health', '1000'
    UNION ALL SELECT 210714, 30555, 'creature_strength', '1000'
    UNION ALL SELECT 210715, 30555, 'creature_constitution', '1000'
    UNION ALL SELECT 210716, 30556, 'lair_cell', '1627822'
    UNION ALL SELECT 210717, 30556, 'lair_slot_positions', '4.5,-33.0,-386.3;6.8,-33.0,-385.6'
    UNION ALL SELECT 210718, 30556, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 210719, 30556, 'lair_fix_position', '1'
    UNION ALL SELECT 210720, 30556, 'lair_invisible', '1'
    UNION ALL SELECT 210721, 30556, 'lair_wave_size', '2'
    UNION ALL SELECT 210722, 30556, 'lair_passive_waves', '3'
    UNION ALL SELECT 210723, 30556, 'lair_respawn_delay', '600000'
    UNION ALL SELECT 210724, 30556, 'lair_creatures_respawn_delay', '600000'
    UNION ALL SELECT 210725, 30556, 'creature_xp', '0'
    UNION ALL SELECT 210726, 30556, 'creature_health', '1000'
    UNION ALL SELECT 210727, 30556, 'creature_strength', '1000'
    UNION ALL SELECT 210728, 30556, 'creature_constitution', '1000'
    UNION ALL SELECT 210729, 30557, 'lair_cell', '1627822'
    UNION ALL SELECT 210730, 30557, 'lair_slot_positions', '4.5,-33.0,-367.3;6.8,-33.0,-366.6'
    UNION ALL SELECT 210731, 30557, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 210732, 30557, 'lair_fix_position', '1'
    UNION ALL SELECT 210733, 30557, 'lair_invisible', '1'
    UNION ALL SELECT 210734, 30557, 'lair_wave_size', '2'
    UNION ALL SELECT 210735, 30557, 'lair_passive_waves', '3'
    UNION ALL SELECT 210736, 30557, 'lair_respawn_delay', '600000'
    UNION ALL SELECT 210737, 30557, 'lair_creatures_respawn_delay', '600000'
    UNION ALL SELECT 210738, 30557, 'creature_xp', '0'
    UNION ALL SELECT 210739, 30557, 'creature_health', '1000'
    UNION ALL SELECT 210740, 30557, 'creature_strength', '1000'
    UNION ALL SELECT 210741, 30557, 'creature_constitution', '1000'
    UNION ALL SELECT 210742, 30558, 'lair_cell', '1627822'
    UNION ALL SELECT 210743, 30558, 'lair_slot_positions', '18.5,-34.0,-400.3'
    UNION ALL SELECT 210744, 30558, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 210745, 30558, 'lair_fix_position', '1'
    UNION ALL SELECT 210746, 30558, 'lair_invisible', '1'
    UNION ALL SELECT 210747, 30558, 'lair_wave_size', '1'
    UNION ALL SELECT 210748, 30558, 'lair_passive_waves', '3'
    UNION ALL SELECT 210749, 30558, 'lair_respawn_delay', '3600000'
    UNION ALL SELECT 210750, 30558, 'lair_creatures_respawn_delay', '3600000'
    UNION ALL SELECT 210751, 30558, 'creature_xp', '0'
    UNION ALL SELECT 210752, 30558, 'creature_health', '1000'
    UNION ALL SELECT 210753, 30558, 'creature_strength', '1000'
    UNION ALL SELECT 210754, 30558, 'creature_constitution', '1000'
    UNION ALL SELECT 210755, 30559, 'lair_cell', '1627822'
    UNION ALL SELECT 210756, 30559, 'lair_slot_positions', '21.5,-34.0,-355.3'
    UNION ALL SELECT 210757, 30559, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 210758, 30559, 'lair_fix_position', '1'
    UNION ALL SELECT 210759, 30559, 'lair_invisible', '1'
    UNION ALL SELECT 210760, 30559, 'lair_wave_size', '1'
    UNION ALL SELECT 210761, 30559, 'lair_passive_waves', '3'
    UNION ALL SELECT 210762, 30559, 'lair_respawn_delay', '600000'
    UNION ALL SELECT 210763, 30559, 'lair_creatures_respawn_delay', '600000'
    UNION ALL SELECT 210764, 30559, 'creature_xp', '0'
    UNION ALL SELECT 210765, 30559, 'creature_health', '1000'
    UNION ALL SELECT 210766, 30559, 'creature_strength', '1000'
    UNION ALL SELECT 210767, 30559, 'creature_constitution', '1000'
    UNION ALL SELECT 210768, 30560, 'lair_cell', '1627823'
    UNION ALL SELECT 210769, 30560, 'lair_slot_positions', '67.5,-33.9,-329.5;69.8,-34.0,-328.8'
    UNION ALL SELECT 210770, 30560, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 210771, 30560, 'lair_fix_position', '1'
    UNION ALL SELECT 210772, 30560, 'lair_invisible', '1'
    UNION ALL SELECT 210773, 30560, 'lair_wave_size', '2'
    UNION ALL SELECT 210774, 30560, 'lair_passive_waves', '3'
    UNION ALL SELECT 210775, 30560, 'lair_respawn_delay', '600000'
    UNION ALL SELECT 210776, 30560, 'lair_creatures_respawn_delay', '600000'
    UNION ALL SELECT 210777, 30560, 'creature_xp', '0'
    UNION ALL SELECT 210778, 30560, 'creature_health', '1000'
    UNION ALL SELECT 210779, 30560, 'creature_strength', '1000'
    UNION ALL SELECT 210780, 30560, 'creature_constitution', '1000'
    UNION ALL SELECT 210781, 30561, 'lair_cell', '1627823'
    UNION ALL SELECT 210782, 30561, 'lair_slot_positions', '85.5,-34.0,-348.5;87.8,-34.0,-347.8'
    UNION ALL SELECT 210783, 30561, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 210784, 30561, 'lair_fix_position', '1'
    UNION ALL SELECT 210785, 30561, 'lair_invisible', '1'
    UNION ALL SELECT 210786, 30561, 'lair_wave_size', '2'
    UNION ALL SELECT 210787, 30561, 'lair_passive_waves', '3'
    UNION ALL SELECT 210788, 30561, 'lair_respawn_delay', '3600000'
    UNION ALL SELECT 210789, 30561, 'lair_creatures_respawn_delay', '3600000'
    UNION ALL SELECT 210790, 30561, 'creature_xp', '0'
    UNION ALL SELECT 210791, 30561, 'creature_health', '1000'
    UNION ALL SELECT 210792, 30561, 'creature_strength', '1000'
    UNION ALL SELECT 210793, 30561, 'creature_constitution', '1000'
    UNION ALL SELECT 210794, 30562, 'lair_cell', '1627823'
    UNION ALL SELECT 210795, 30562, 'lair_slot_positions', '107.5,-34.0,-331.5'
    UNION ALL SELECT 210796, 30562, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 210797, 30562, 'lair_fix_position', '1'
    UNION ALL SELECT 210798, 30562, 'lair_invisible', '1'
    UNION ALL SELECT 210799, 30562, 'lair_wave_size', '1'
    UNION ALL SELECT 210800, 30562, 'lair_passive_waves', '3'
    UNION ALL SELECT 210801, 30562, 'lair_respawn_delay', '600000'
    UNION ALL SELECT 210802, 30562, 'lair_creatures_respawn_delay', '600000'
    UNION ALL SELECT 210803, 30562, 'creature_xp', '0'
    UNION ALL SELECT 210804, 30562, 'creature_health', '1000'
    UNION ALL SELECT 210805, 30562, 'creature_strength', '1000'
    UNION ALL SELECT 210806, 30562, 'creature_constitution', '1000'
  ) v INNER JOIN attributes a ON (a.name = v.name);

SET FOREIGN_KEY_CHECKS = @park_checks;

INSERT INTO config_zone_scripts (planet_id, file, priority)
  SELECT 9, 'script/quests/laboratory/laboratory.cs', 0 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM config_zone_scripts WHERE planet_id = 9 AND file = 'script/quests/laboratory/laboratory.cs');

INSERT INTO config_zone_scripts (planet_id, file, priority)
  SELECT 5, 'script/quests/laboratory/laboratory.cs', 0 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM config_zone_scripts WHERE planet_id = 5 AND file = 'script/quests/laboratory/laboratory.cs');

INSERT INTO config_zone_scripts (planet_id, file, priority)
  SELECT 0, 'script/quests/laboratory/laboratory.cs', 0 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM config_zone_scripts WHERE planet_id = 0 AND file = 'script/quests/laboratory/laboratory.cs');

