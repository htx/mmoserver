-- The trials of a padawan (docs/JEDI.md), written by tools/reference/trials_sql.py: edit that, not this. The people of the trials and what they
-- say (keys of the client's texts), whom they send him after, the quest that keeps how far he is, and the baz nitches of Dathomir, which weren't
-- anywhere. data/script/jedi/trials.cs does the rest.
--
-- Needs migrations 230, 360 and 367. Safe to run twice; without it nobody can begin the trials.
USE swganh;

-- who is there
INSERT IGNORE INTO non_persistent_npcs (id, family, species_id, loot_group_id, type, stf_variable_id, stf_file_id, level, faction, posture, moodID, state, scale) VALUES
  (25101, 8, 1, 1, 'object/mobile/shared_dressed_commoner_naboo_human_male_03.iff', 'commoner', 'mob/creature_names', 1, 1, 0, 0, 0, 1),
  (25102, 8, 1, 1, 'object/mobile/shared_dressed_bestine_artist02.iff', 'commoner', 'mob/creature_names', 1, 1, 0, 0, 0, 1),
  (25103, 8, 1, 1, 'object/mobile/shared_dressed_commoner_naboo_human_female_05.iff', 'commoner', 'mob/creature_names', 1, 1, 0, 0, 0, 1),
  (25104, 8, 1, 1, 'object/mobile/shared_dressed_chef_trainer_human_male_01.iff', 'commoner', 'mob/creature_names', 1, 1, 0, 0, 0, 1),
  (25105, 8, 1, 1, 'object/mobile/shared_dressed_commoner_naboo_zabrak_female_02.iff', 'commoner', 'mob/creature_names', 1, 1, 0, 0, 0, 1),
  (25106, 8, 1, 1, 'object/mobile/shared_dressed_commoner_naboo_moncal_male_01.iff', 'commoner', 'mob/creature_names', 1, 1, 0, 0, 0, 1),
  (25107, 8, 1, 1, 'object/mobile/shared_dressed_commoner_naboo_twilek_female_02.iff', 'commoner', 'mob/creature_names', 1, 1, 0, 0, 0, 1),
  (25108, 8, 1, 1, 'object/mobile/shared_dressed_commoner_old_human_male_01.iff', 'commoner', 'mob/creature_names', 1, 1, 0, 0, 0, 1),
  (25109, 8, 1, 1, 'object/mobile/shared_dressed_fs_village_farmer.iff', 'commoner', 'mob/creature_names', 1, 1, 0, 0, 0, 1),
  (25110, 8, 1, 1, 'object/mobile/shared_dressed_commoner_old_human_male_02.iff', 'commoner', 'mob/creature_names', 1, 1, 0, 0, 0, 1),
  (25111, 8, 1, 1, 'object/mobile/shared_dressed_commoner_naboo_bothan_male_02.iff', 'commoner', 'mob/creature_names', 1, 1, 0, 0, 0, 1),
  (25112, 8, 1, 1, 'object/mobile/shared_dressed_commoner_naboo_human_female_07.iff', 'commoner', 'mob/creature_names', 1, 1, 0, 0, 0, 1),
  (25113, 8, 1, 1, 'object/mobile/shared_dressed_commoner_old_human_female_01.iff', 'commoner', 'mob/creature_names', 1, 1, 0, 0, 0, 1),
  (25114, 8, 1, 1, 'object/mobile/shared_dressed_commoner_artisan_sullustan_male_01.iff', 'commoner', 'mob/creature_names', 1, 1, 0, 0, 0, 1),
  (25115, 8, 1, 1, 'object/mobile/shared_dressed_commoner_tatooine_nikto_male_01.iff', 'commoner', 'mob/creature_names', 1, 1, 0, 0, 0, 1),
  (25116, 8, 1, 1, 'object/mobile/shared_dressed_commoner_fat_twilek_male_01.iff', 'commoner', 'mob/creature_names', 1, 1, 0, 0, 0, 1),
  (25117, 8, 1, 1, 'object/mobile/shared_dressed_commoner_artisan_bith_male_01.iff', 'commoner', 'mob/creature_names', 1, 1, 0, 0, 0, 1),
  (25118, 8, 1, 1, 'object/mobile/shared_dressed_commoner_naboo_bothan_female_02.iff', 'commoner', 'mob/creature_names', 1, 1, 0, 0, 0, 1),
  (25119, 8, 1, 1, 'object/mobile/shared_dressed_commoner_fat_human_male_02.iff', 'commoner', 'mob/creature_names', 1, 1, 0, 0, 0, 1),
  (25120, 8, 1, 1, 'object/mobile/shared_dressed_commoner_tatooine_rodian_male_01.iff', 'commoner', 'mob/creature_names', 1, 1, 0, 0, 0, 1),
  (25121, 8, 1, 1, 'object/mobile/shared_dressed_commoner_naboo_twilek_male_01.iff', 'commoner', 'mob/creature_names', 1, 1, 0, 0, 0, 1),
  (25122, 8, 1, 1, 'object/mobile/shared_gungan_male.iff', 'commoner', 'mob/creature_names', 20, 1, 0, 0, 0, 1),
  (25123, 8, 1, 1, 'object/mobile/shared_dressed_commoner_fat_zabrak_male_01.iff', 'commoner', 'mob/creature_names', 20, 1, 0, 0, 0, 1),
  (25124, 8, 1, 1, 'object/mobile/shared_dressed_criminal_thug_human_male_01.iff', 'commoner', 'mob/creature_names', 30, 1, 0, 0, 0, 1),
  (25125, 8, 1, 1, 'object/mobile/shared_dressed_criminal_thug_human_male_02.iff', 'thug', 'mob/creature_names', 25, 1, 0, 0, 0, 1),
  (25126, 8, 1, 1, 'object/mobile/shared_dressed_criminal_thug_rodian_male_01.iff', 'thug', 'mob/creature_names', 25, 1, 0, 0, 0, 1),
  (25127, 8, 1, 1, 'object/mobile/shared_dressed_criminal_thug_zabrak_male_01.iff', 'thug', 'mob/creature_names', 25, 1, 0, 0, 0, 1),
  (25128, 8, 1, 1, 'object/mobile/shared_corellian_sand_panther.iff', 'sand_panther', 'mob/creature_names', 29, 1, 0, 0, 0, 1),
  (25129, 8, 1, 1, 'object/mobile/shared_sharnaff_bull.iff', 'sharnaff_bull', 'mob/creature_names', 32, 1, 0, 0, 0, 1),
  (25130, 8, 1, 1, 'object/mobile/shared_bloodseeker_mite.iff', 'bloodseeker_mite', 'mob/creature_names', 31, 1, 0, 0, 0, 1);

INSERT IGNORE INTO non_persistent_npc_attributes (npc_id, attribute_id, value, `order`)
  SELECT v.id, a.id, v.value, 0 FROM (
    SELECT 25101 AS id, 'creature_health' AS name, '3000' AS value
    UNION ALL SELECT 25101, 'creature_action', '3000'
    UNION ALL SELECT 25101, 'creature_mind', '3000'
    UNION ALL SELECT 25101, 'creature_constitution', '3000'
    UNION ALL SELECT 25101, 'creature_focus', '3000'
    UNION ALL SELECT 25101, 'creature_quickness', '3000'
    UNION ALL SELECT 25101, 'creature_stamina', '3000'
    UNION ALL SELECT 25101, 'creature_strength', '3000'
    UNION ALL SELECT 25101, 'creature_willpower', '3000'
    UNION ALL SELECT 25101, 'creature_ham_min', '3000'
    UNION ALL SELECT 25101, 'creature_ham_max', '3000'
    UNION ALL SELECT 25101, 'creature_is_roaming', '0'
    UNION ALL SELECT 25101, 'creature_is_aggressive', '0'
    UNION ALL SELECT 25101, 'base_conversation', '2861'
    UNION ALL SELECT 25102, 'creature_health', '3000'
    UNION ALL SELECT 25102, 'creature_action', '3000'
    UNION ALL SELECT 25102, 'creature_mind', '3000'
    UNION ALL SELECT 25102, 'creature_constitution', '3000'
    UNION ALL SELECT 25102, 'creature_focus', '3000'
    UNION ALL SELECT 25102, 'creature_quickness', '3000'
    UNION ALL SELECT 25102, 'creature_stamina', '3000'
    UNION ALL SELECT 25102, 'creature_strength', '3000'
    UNION ALL SELECT 25102, 'creature_willpower', '3000'
    UNION ALL SELECT 25102, 'creature_ham_min', '3000'
    UNION ALL SELECT 25102, 'creature_ham_max', '3000'
    UNION ALL SELECT 25102, 'creature_is_roaming', '0'
    UNION ALL SELECT 25102, 'creature_is_aggressive', '0'
    UNION ALL SELECT 25102, 'base_conversation', '2863'
    UNION ALL SELECT 25103, 'creature_health', '3000'
    UNION ALL SELECT 25103, 'creature_action', '3000'
    UNION ALL SELECT 25103, 'creature_mind', '3000'
    UNION ALL SELECT 25103, 'creature_constitution', '3000'
    UNION ALL SELECT 25103, 'creature_focus', '3000'
    UNION ALL SELECT 25103, 'creature_quickness', '3000'
    UNION ALL SELECT 25103, 'creature_stamina', '3000'
    UNION ALL SELECT 25103, 'creature_strength', '3000'
    UNION ALL SELECT 25103, 'creature_willpower', '3000'
    UNION ALL SELECT 25103, 'creature_ham_min', '3000'
    UNION ALL SELECT 25103, 'creature_ham_max', '3000'
    UNION ALL SELECT 25103, 'creature_is_roaming', '0'
    UNION ALL SELECT 25103, 'creature_is_aggressive', '0'
    UNION ALL SELECT 25103, 'base_conversation', '2865'
    UNION ALL SELECT 25104, 'creature_health', '3000'
    UNION ALL SELECT 25104, 'creature_action', '3000'
    UNION ALL SELECT 25104, 'creature_mind', '3000'
    UNION ALL SELECT 25104, 'creature_constitution', '3000'
    UNION ALL SELECT 25104, 'creature_focus', '3000'
    UNION ALL SELECT 25104, 'creature_quickness', '3000'
    UNION ALL SELECT 25104, 'creature_stamina', '3000'
    UNION ALL SELECT 25104, 'creature_strength', '3000'
    UNION ALL SELECT 25104, 'creature_willpower', '3000'
    UNION ALL SELECT 25104, 'creature_ham_min', '3000'
    UNION ALL SELECT 25104, 'creature_ham_max', '3000'
    UNION ALL SELECT 25104, 'creature_is_roaming', '0'
    UNION ALL SELECT 25104, 'creature_is_aggressive', '0'
    UNION ALL SELECT 25104, 'base_conversation', '2866'
    UNION ALL SELECT 25105, 'creature_health', '3000'
    UNION ALL SELECT 25105, 'creature_action', '3000'
    UNION ALL SELECT 25105, 'creature_mind', '3000'
    UNION ALL SELECT 25105, 'creature_constitution', '3000'
    UNION ALL SELECT 25105, 'creature_focus', '3000'
    UNION ALL SELECT 25105, 'creature_quickness', '3000'
    UNION ALL SELECT 25105, 'creature_stamina', '3000'
    UNION ALL SELECT 25105, 'creature_strength', '3000'
    UNION ALL SELECT 25105, 'creature_willpower', '3000'
    UNION ALL SELECT 25105, 'creature_ham_min', '3000'
    UNION ALL SELECT 25105, 'creature_ham_max', '3000'
    UNION ALL SELECT 25105, 'creature_is_roaming', '0'
    UNION ALL SELECT 25105, 'creature_is_aggressive', '0'
    UNION ALL SELECT 25105, 'base_conversation', '2868'
    UNION ALL SELECT 25106, 'creature_health', '3000'
    UNION ALL SELECT 25106, 'creature_action', '3000'
    UNION ALL SELECT 25106, 'creature_mind', '3000'
    UNION ALL SELECT 25106, 'creature_constitution', '3000'
    UNION ALL SELECT 25106, 'creature_focus', '3000'
    UNION ALL SELECT 25106, 'creature_quickness', '3000'
    UNION ALL SELECT 25106, 'creature_stamina', '3000'
    UNION ALL SELECT 25106, 'creature_strength', '3000'
    UNION ALL SELECT 25106, 'creature_willpower', '3000'
    UNION ALL SELECT 25106, 'creature_ham_min', '3000'
    UNION ALL SELECT 25106, 'creature_ham_max', '3000'
    UNION ALL SELECT 25106, 'creature_is_roaming', '0'
    UNION ALL SELECT 25106, 'creature_is_aggressive', '0'
    UNION ALL SELECT 25106, 'base_conversation', '2869'
    UNION ALL SELECT 25107, 'creature_health', '3000'
    UNION ALL SELECT 25107, 'creature_action', '3000'
    UNION ALL SELECT 25107, 'creature_mind', '3000'
    UNION ALL SELECT 25107, 'creature_constitution', '3000'
    UNION ALL SELECT 25107, 'creature_focus', '3000'
    UNION ALL SELECT 25107, 'creature_quickness', '3000'
    UNION ALL SELECT 25107, 'creature_stamina', '3000'
    UNION ALL SELECT 25107, 'creature_strength', '3000'
    UNION ALL SELECT 25107, 'creature_willpower', '3000'
    UNION ALL SELECT 25107, 'creature_ham_min', '3000'
    UNION ALL SELECT 25107, 'creature_ham_max', '3000'
    UNION ALL SELECT 25107, 'creature_is_roaming', '0'
    UNION ALL SELECT 25107, 'creature_is_aggressive', '0'
    UNION ALL SELECT 25107, 'base_conversation', '2870'
    UNION ALL SELECT 25108, 'creature_health', '3000'
    UNION ALL SELECT 25108, 'creature_action', '3000'
    UNION ALL SELECT 25108, 'creature_mind', '3000'
    UNION ALL SELECT 25108, 'creature_constitution', '3000'
    UNION ALL SELECT 25108, 'creature_focus', '3000'
    UNION ALL SELECT 25108, 'creature_quickness', '3000'
    UNION ALL SELECT 25108, 'creature_stamina', '3000'
    UNION ALL SELECT 25108, 'creature_strength', '3000'
    UNION ALL SELECT 25108, 'creature_willpower', '3000'
    UNION ALL SELECT 25108, 'creature_ham_min', '3000'
    UNION ALL SELECT 25108, 'creature_ham_max', '3000'
    UNION ALL SELECT 25108, 'creature_is_roaming', '0'
    UNION ALL SELECT 25108, 'creature_is_aggressive', '0'
    UNION ALL SELECT 25108, 'base_conversation', '2871'
    UNION ALL SELECT 25109, 'creature_health', '3000'
    UNION ALL SELECT 25109, 'creature_action', '3000'
    UNION ALL SELECT 25109, 'creature_mind', '3000'
    UNION ALL SELECT 25109, 'creature_constitution', '3000'
    UNION ALL SELECT 25109, 'creature_focus', '3000'
    UNION ALL SELECT 25109, 'creature_quickness', '3000'
    UNION ALL SELECT 25109, 'creature_stamina', '3000'
    UNION ALL SELECT 25109, 'creature_strength', '3000'
    UNION ALL SELECT 25109, 'creature_willpower', '3000'
    UNION ALL SELECT 25109, 'creature_ham_min', '3000'
    UNION ALL SELECT 25109, 'creature_ham_max', '3000'
    UNION ALL SELECT 25109, 'creature_is_roaming', '0'
    UNION ALL SELECT 25109, 'creature_is_aggressive', '0'
    UNION ALL SELECT 25109, 'base_conversation', '2874'
    UNION ALL SELECT 25110, 'creature_health', '3000'
    UNION ALL SELECT 25110, 'creature_action', '3000'
    UNION ALL SELECT 25110, 'creature_mind', '3000'
    UNION ALL SELECT 25110, 'creature_constitution', '3000'
    UNION ALL SELECT 25110, 'creature_focus', '3000'
    UNION ALL SELECT 25110, 'creature_quickness', '3000'
    UNION ALL SELECT 25110, 'creature_stamina', '3000'
    UNION ALL SELECT 25110, 'creature_strength', '3000'
    UNION ALL SELECT 25110, 'creature_willpower', '3000'
    UNION ALL SELECT 25110, 'creature_ham_min', '3000'
    UNION ALL SELECT 25110, 'creature_ham_max', '3000'
    UNION ALL SELECT 25110, 'creature_is_roaming', '0'
    UNION ALL SELECT 25110, 'creature_is_aggressive', '0'
    UNION ALL SELECT 25110, 'base_conversation', '2877'
    UNION ALL SELECT 25111, 'creature_health', '3000'
    UNION ALL SELECT 25111, 'creature_action', '3000'
    UNION ALL SELECT 25111, 'creature_mind', '3000'
    UNION ALL SELECT 25111, 'creature_constitution', '3000'
    UNION ALL SELECT 25111, 'creature_focus', '3000'
    UNION ALL SELECT 25111, 'creature_quickness', '3000'
    UNION ALL SELECT 25111, 'creature_stamina', '3000'
    UNION ALL SELECT 25111, 'creature_strength', '3000'
    UNION ALL SELECT 25111, 'creature_willpower', '3000'
    UNION ALL SELECT 25111, 'creature_ham_min', '3000'
    UNION ALL SELECT 25111, 'creature_ham_max', '3000'
    UNION ALL SELECT 25111, 'creature_is_roaming', '0'
    UNION ALL SELECT 25111, 'creature_is_aggressive', '0'
    UNION ALL SELECT 25111, 'base_conversation', '2878'
    UNION ALL SELECT 25112, 'creature_health', '3000'
    UNION ALL SELECT 25112, 'creature_action', '3000'
    UNION ALL SELECT 25112, 'creature_mind', '3000'
    UNION ALL SELECT 25112, 'creature_constitution', '3000'
    UNION ALL SELECT 25112, 'creature_focus', '3000'
    UNION ALL SELECT 25112, 'creature_quickness', '3000'
    UNION ALL SELECT 25112, 'creature_stamina', '3000'
    UNION ALL SELECT 25112, 'creature_strength', '3000'
    UNION ALL SELECT 25112, 'creature_willpower', '3000'
    UNION ALL SELECT 25112, 'creature_ham_min', '3000'
    UNION ALL SELECT 25112, 'creature_ham_max', '3000'
    UNION ALL SELECT 25112, 'creature_is_roaming', '0'
    UNION ALL SELECT 25112, 'creature_is_aggressive', '0'
    UNION ALL SELECT 25112, 'base_conversation', '2879'
    UNION ALL SELECT 25113, 'creature_health', '3000'
    UNION ALL SELECT 25113, 'creature_action', '3000'
    UNION ALL SELECT 25113, 'creature_mind', '3000'
    UNION ALL SELECT 25113, 'creature_constitution', '3000'
    UNION ALL SELECT 25113, 'creature_focus', '3000'
    UNION ALL SELECT 25113, 'creature_quickness', '3000'
    UNION ALL SELECT 25113, 'creature_stamina', '3000'
    UNION ALL SELECT 25113, 'creature_strength', '3000'
    UNION ALL SELECT 25113, 'creature_willpower', '3000'
    UNION ALL SELECT 25113, 'creature_ham_min', '3000'
    UNION ALL SELECT 25113, 'creature_ham_max', '3000'
    UNION ALL SELECT 25113, 'creature_is_roaming', '0'
    UNION ALL SELECT 25113, 'creature_is_aggressive', '0'
    UNION ALL SELECT 25113, 'base_conversation', '2880'
    UNION ALL SELECT 25114, 'creature_health', '3000'
    UNION ALL SELECT 25114, 'creature_action', '3000'
    UNION ALL SELECT 25114, 'creature_mind', '3000'
    UNION ALL SELECT 25114, 'creature_constitution', '3000'
    UNION ALL SELECT 25114, 'creature_focus', '3000'
    UNION ALL SELECT 25114, 'creature_quickness', '3000'
    UNION ALL SELECT 25114, 'creature_stamina', '3000'
    UNION ALL SELECT 25114, 'creature_strength', '3000'
    UNION ALL SELECT 25114, 'creature_willpower', '3000'
    UNION ALL SELECT 25114, 'creature_ham_min', '3000'
    UNION ALL SELECT 25114, 'creature_ham_max', '3000'
    UNION ALL SELECT 25114, 'creature_is_roaming', '0'
    UNION ALL SELECT 25114, 'creature_is_aggressive', '0'
    UNION ALL SELECT 25114, 'base_conversation', '2882'
    UNION ALL SELECT 25115, 'creature_health', '3000'
    UNION ALL SELECT 25115, 'creature_action', '3000'
    UNION ALL SELECT 25115, 'creature_mind', '3000'
    UNION ALL SELECT 25115, 'creature_constitution', '3000'
    UNION ALL SELECT 25115, 'creature_focus', '3000'
    UNION ALL SELECT 25115, 'creature_quickness', '3000'
    UNION ALL SELECT 25115, 'creature_stamina', '3000'
    UNION ALL SELECT 25115, 'creature_strength', '3000'
    UNION ALL SELECT 25115, 'creature_willpower', '3000'
    UNION ALL SELECT 25115, 'creature_ham_min', '3000'
    UNION ALL SELECT 25115, 'creature_ham_max', '3000'
    UNION ALL SELECT 25115, 'creature_is_roaming', '0'
    UNION ALL SELECT 25115, 'creature_is_aggressive', '0'
    UNION ALL SELECT 25115, 'base_conversation', '2883'
    UNION ALL SELECT 25116, 'creature_health', '3000'
    UNION ALL SELECT 25116, 'creature_action', '3000'
    UNION ALL SELECT 25116, 'creature_mind', '3000'
    UNION ALL SELECT 25116, 'creature_constitution', '3000'
    UNION ALL SELECT 25116, 'creature_focus', '3000'
    UNION ALL SELECT 25116, 'creature_quickness', '3000'
    UNION ALL SELECT 25116, 'creature_stamina', '3000'
    UNION ALL SELECT 25116, 'creature_strength', '3000'
    UNION ALL SELECT 25116, 'creature_willpower', '3000'
    UNION ALL SELECT 25116, 'creature_ham_min', '3000'
    UNION ALL SELECT 25116, 'creature_ham_max', '3000'
    UNION ALL SELECT 25116, 'creature_is_roaming', '0'
    UNION ALL SELECT 25116, 'creature_is_aggressive', '0'
    UNION ALL SELECT 25116, 'base_conversation', '2872'
    UNION ALL SELECT 25117, 'creature_health', '3000'
    UNION ALL SELECT 25117, 'creature_action', '3000'
    UNION ALL SELECT 25117, 'creature_mind', '3000'
    UNION ALL SELECT 25117, 'creature_constitution', '3000'
    UNION ALL SELECT 25117, 'creature_focus', '3000'
    UNION ALL SELECT 25117, 'creature_quickness', '3000'
    UNION ALL SELECT 25117, 'creature_stamina', '3000'
    UNION ALL SELECT 25117, 'creature_strength', '3000'
    UNION ALL SELECT 25117, 'creature_willpower', '3000'
    UNION ALL SELECT 25117, 'creature_ham_min', '3000'
    UNION ALL SELECT 25117, 'creature_ham_max', '3000'
    UNION ALL SELECT 25117, 'creature_is_roaming', '0'
    UNION ALL SELECT 25117, 'creature_is_aggressive', '0'
    UNION ALL SELECT 25117, 'base_conversation', '2873'
    UNION ALL SELECT 25118, 'creature_health', '3000'
    UNION ALL SELECT 25118, 'creature_action', '3000'
    UNION ALL SELECT 25118, 'creature_mind', '3000'
    UNION ALL SELECT 25118, 'creature_constitution', '3000'
    UNION ALL SELECT 25118, 'creature_focus', '3000'
    UNION ALL SELECT 25118, 'creature_quickness', '3000'
    UNION ALL SELECT 25118, 'creature_stamina', '3000'
    UNION ALL SELECT 25118, 'creature_strength', '3000'
    UNION ALL SELECT 25118, 'creature_willpower', '3000'
    UNION ALL SELECT 25118, 'creature_ham_min', '3000'
    UNION ALL SELECT 25118, 'creature_ham_max', '3000'
    UNION ALL SELECT 25118, 'creature_is_roaming', '0'
    UNION ALL SELECT 25118, 'creature_is_aggressive', '0'
    UNION ALL SELECT 25118, 'base_conversation', '2875'
    UNION ALL SELECT 25119, 'creature_health', '3000'
    UNION ALL SELECT 25119, 'creature_action', '3000'
    UNION ALL SELECT 25119, 'creature_mind', '3000'
    UNION ALL SELECT 25119, 'creature_constitution', '3000'
    UNION ALL SELECT 25119, 'creature_focus', '3000'
    UNION ALL SELECT 25119, 'creature_quickness', '3000'
    UNION ALL SELECT 25119, 'creature_stamina', '3000'
    UNION ALL SELECT 25119, 'creature_strength', '3000'
    UNION ALL SELECT 25119, 'creature_willpower', '3000'
    UNION ALL SELECT 25119, 'creature_ham_min', '3000'
    UNION ALL SELECT 25119, 'creature_ham_max', '3000'
    UNION ALL SELECT 25119, 'creature_is_roaming', '0'
    UNION ALL SELECT 25119, 'creature_is_aggressive', '0'
    UNION ALL SELECT 25119, 'base_conversation', '2876'
    UNION ALL SELECT 25120, 'creature_health', '3000'
    UNION ALL SELECT 25120, 'creature_action', '3000'
    UNION ALL SELECT 25120, 'creature_mind', '3000'
    UNION ALL SELECT 25120, 'creature_constitution', '3000'
    UNION ALL SELECT 25120, 'creature_focus', '3000'
    UNION ALL SELECT 25120, 'creature_quickness', '3000'
    UNION ALL SELECT 25120, 'creature_stamina', '3000'
    UNION ALL SELECT 25120, 'creature_strength', '3000'
    UNION ALL SELECT 25120, 'creature_willpower', '3000'
    UNION ALL SELECT 25120, 'creature_ham_min', '3000'
    UNION ALL SELECT 25120, 'creature_ham_max', '3000'
    UNION ALL SELECT 25120, 'creature_is_roaming', '0'
    UNION ALL SELECT 25120, 'creature_is_aggressive', '0'
    UNION ALL SELECT 25120, 'base_conversation', '2881'
    UNION ALL SELECT 25121, 'creature_health', '3000'
    UNION ALL SELECT 25121, 'creature_action', '3000'
    UNION ALL SELECT 25121, 'creature_mind', '3000'
    UNION ALL SELECT 25121, 'creature_constitution', '3000'
    UNION ALL SELECT 25121, 'creature_focus', '3000'
    UNION ALL SELECT 25121, 'creature_quickness', '3000'
    UNION ALL SELECT 25121, 'creature_stamina', '3000'
    UNION ALL SELECT 25121, 'creature_strength', '3000'
    UNION ALL SELECT 25121, 'creature_willpower', '3000'
    UNION ALL SELECT 25121, 'creature_ham_min', '3000'
    UNION ALL SELECT 25121, 'creature_ham_max', '3000'
    UNION ALL SELECT 25121, 'creature_is_roaming', '0'
    UNION ALL SELECT 25121, 'creature_is_aggressive', '0'
    UNION ALL SELECT 25121, 'base_conversation', '2864'
    UNION ALL SELECT 25122, 'creature_health', '3900'
    UNION ALL SELECT 25122, 'creature_action', '3900'
    UNION ALL SELECT 25122, 'creature_mind', '3900'
    UNION ALL SELECT 25122, 'creature_constitution', '3900'
    UNION ALL SELECT 25122, 'creature_focus', '3900'
    UNION ALL SELECT 25122, 'creature_quickness', '3900'
    UNION ALL SELECT 25122, 'creature_stamina', '3900'
    UNION ALL SELECT 25122, 'creature_strength', '3900'
    UNION ALL SELECT 25122, 'creature_willpower', '3900'
    UNION ALL SELECT 25122, 'creature_ham_min', '3500'
    UNION ALL SELECT 25122, 'creature_ham_max', '4300'
    UNION ALL SELECT 25122, 'creature_is_roaming', '0'
    UNION ALL SELECT 25122, 'creature_is_aggressive', '0'
    UNION ALL SELECT 25122, 'creature_damage_min', '200'
    UNION ALL SELECT 25122, 'creature_damage_max', '210'
    UNION ALL SELECT 25122, 'creature_tohit', '32'
    UNION ALL SELECT 25122, 'creature_xp', '1600'
    UNION ALL SELECT 25122, 'creature_social_group', ''
    UNION ALL SELECT 25122, 'creature_group_assist', '1'
    UNION ALL SELECT 25122, 'Pack', '1'
    UNION ALL SELECT 25122, 'creature_weapon', 'object/weapon/melee/sword/shared_sword_02.iff'
    UNION ALL SELECT 25122, 'creature_humanoid', '1'
    UNION ALL SELECT 25122, 'killer', '0'
    UNION ALL SELECT 25122, 'creature_damage_max_range', '5'
    UNION ALL SELECT 25122, 'base_conversation', '2862'
    UNION ALL SELECT 25123, 'creature_health', '3900'
    UNION ALL SELECT 25123, 'creature_action', '3900'
    UNION ALL SELECT 25123, 'creature_mind', '3900'
    UNION ALL SELECT 25123, 'creature_constitution', '3900'
    UNION ALL SELECT 25123, 'creature_focus', '3900'
    UNION ALL SELECT 25123, 'creature_quickness', '3900'
    UNION ALL SELECT 25123, 'creature_stamina', '3900'
    UNION ALL SELECT 25123, 'creature_strength', '3900'
    UNION ALL SELECT 25123, 'creature_willpower', '3900'
    UNION ALL SELECT 25123, 'creature_ham_min', '3500'
    UNION ALL SELECT 25123, 'creature_ham_max', '4300'
    UNION ALL SELECT 25123, 'creature_is_roaming', '0'
    UNION ALL SELECT 25123, 'creature_is_aggressive', '0'
    UNION ALL SELECT 25123, 'creature_damage_min', '200'
    UNION ALL SELECT 25123, 'creature_damage_max', '210'
    UNION ALL SELECT 25123, 'creature_tohit', '32'
    UNION ALL SELECT 25123, 'creature_xp', '1600'
    UNION ALL SELECT 25123, 'creature_social_group', ''
    UNION ALL SELECT 25123, 'creature_group_assist', '1'
    UNION ALL SELECT 25123, 'Pack', '1'
    UNION ALL SELECT 25123, 'creature_weapon', 'object/weapon/ranged/pistol/shared_pistol_dl44.iff'
    UNION ALL SELECT 25123, 'creature_humanoid', '1'
    UNION ALL SELECT 25123, 'killer', '0'
    UNION ALL SELECT 25123, 'creature_damage_max_range', '50'
    UNION ALL SELECT 25123, 'base_conversation', '2867'
    UNION ALL SELECT 25124, 'creature_health', '8550'
    UNION ALL SELECT 25124, 'creature_action', '8550'
    UNION ALL SELECT 25124, 'creature_mind', '8550'
    UNION ALL SELECT 25124, 'creature_constitution', '8550'
    UNION ALL SELECT 25124, 'creature_focus', '8550'
    UNION ALL SELECT 25124, 'creature_quickness', '8550'
    UNION ALL SELECT 25124, 'creature_stamina', '8550'
    UNION ALL SELECT 25124, 'creature_strength', '8550'
    UNION ALL SELECT 25124, 'creature_willpower', '8550'
    UNION ALL SELECT 25124, 'creature_ham_min', '7700'
    UNION ALL SELECT 25124, 'creature_ham_max', '9400'
    UNION ALL SELECT 25124, 'creature_is_roaming', '0'
    UNION ALL SELECT 25124, 'creature_is_aggressive', '0'
    UNION ALL SELECT 25124, 'creature_damage_min', '325'
    UNION ALL SELECT 25124, 'creature_damage_max', '360'
    UNION ALL SELECT 25124, 'creature_tohit', '38'
    UNION ALL SELECT 25124, 'creature_xp', '2900'
    UNION ALL SELECT 25124, 'creature_social_group', ''
    UNION ALL SELECT 25124, 'creature_group_assist', '1'
    UNION ALL SELECT 25124, 'Pack', '1'
    UNION ALL SELECT 25124, 'creature_weapon', 'object/weapon/ranged/pistol/shared_pistol_dl44.iff'
    UNION ALL SELECT 25124, 'creature_humanoid', '1'
    UNION ALL SELECT 25124, 'killer', '0'
    UNION ALL SELECT 25124, 'creature_damage_max_range', '50'
    UNION ALL SELECT 25124, 'base_conversation', '2884'
    UNION ALL SELECT 25125, 'creature_health', '6000'
    UNION ALL SELECT 25125, 'creature_action', '6000'
    UNION ALL SELECT 25125, 'creature_mind', '6000'
    UNION ALL SELECT 25125, 'creature_constitution', '6000'
    UNION ALL SELECT 25125, 'creature_focus', '6000'
    UNION ALL SELECT 25125, 'creature_quickness', '6000'
    UNION ALL SELECT 25125, 'creature_stamina', '6000'
    UNION ALL SELECT 25125, 'creature_strength', '6000'
    UNION ALL SELECT 25125, 'creature_willpower', '6000'
    UNION ALL SELECT 25125, 'creature_ham_min', '5400'
    UNION ALL SELECT 25125, 'creature_ham_max', '6600'
    UNION ALL SELECT 25125, 'creature_is_roaming', '0'
    UNION ALL SELECT 25125, 'creature_is_aggressive', '1'
    UNION ALL SELECT 25125, 'creature_damage_min', '240'
    UNION ALL SELECT 25125, 'creature_damage_max', '260'
    UNION ALL SELECT 25125, 'creature_tohit', '35'
    UNION ALL SELECT 25125, 'creature_xp', '2200'
    UNION ALL SELECT 25125, 'creature_social_group', ''
    UNION ALL SELECT 25125, 'creature_group_assist', '1'
    UNION ALL SELECT 25125, 'Pack', '1'
    UNION ALL SELECT 25125, 'creature_weapon', 'object/weapon/ranged/carbine/shared_carbine_dh17.iff'
    UNION ALL SELECT 25125, 'creature_humanoid', '1'
    UNION ALL SELECT 25125, 'killer', '0'
    UNION ALL SELECT 25125, 'creature_damage_max_range', '50'
    UNION ALL SELECT 25126, 'creature_health', '6000'
    UNION ALL SELECT 25126, 'creature_action', '6000'
    UNION ALL SELECT 25126, 'creature_mind', '6000'
    UNION ALL SELECT 25126, 'creature_constitution', '6000'
    UNION ALL SELECT 25126, 'creature_focus', '6000'
    UNION ALL SELECT 25126, 'creature_quickness', '6000'
    UNION ALL SELECT 25126, 'creature_stamina', '6000'
    UNION ALL SELECT 25126, 'creature_strength', '6000'
    UNION ALL SELECT 25126, 'creature_willpower', '6000'
    UNION ALL SELECT 25126, 'creature_ham_min', '5400'
    UNION ALL SELECT 25126, 'creature_ham_max', '6600'
    UNION ALL SELECT 25126, 'creature_is_roaming', '0'
    UNION ALL SELECT 25126, 'creature_is_aggressive', '1'
    UNION ALL SELECT 25126, 'creature_damage_min', '240'
    UNION ALL SELECT 25126, 'creature_damage_max', '260'
    UNION ALL SELECT 25126, 'creature_tohit', '35'
    UNION ALL SELECT 25126, 'creature_xp', '2200'
    UNION ALL SELECT 25126, 'creature_social_group', ''
    UNION ALL SELECT 25126, 'creature_group_assist', '1'
    UNION ALL SELECT 25126, 'Pack', '1'
    UNION ALL SELECT 25126, 'creature_weapon', 'object/weapon/ranged/pistol/shared_pistol_dl44.iff'
    UNION ALL SELECT 25126, 'creature_humanoid', '1'
    UNION ALL SELECT 25126, 'killer', '0'
    UNION ALL SELECT 25126, 'creature_damage_max_range', '50'
    UNION ALL SELECT 25127, 'creature_health', '6000'
    UNION ALL SELECT 25127, 'creature_action', '6000'
    UNION ALL SELECT 25127, 'creature_mind', '6000'
    UNION ALL SELECT 25127, 'creature_constitution', '6000'
    UNION ALL SELECT 25127, 'creature_focus', '6000'
    UNION ALL SELECT 25127, 'creature_quickness', '6000'
    UNION ALL SELECT 25127, 'creature_stamina', '6000'
    UNION ALL SELECT 25127, 'creature_strength', '6000'
    UNION ALL SELECT 25127, 'creature_willpower', '6000'
    UNION ALL SELECT 25127, 'creature_ham_min', '5400'
    UNION ALL SELECT 25127, 'creature_ham_max', '6600'
    UNION ALL SELECT 25127, 'creature_is_roaming', '0'
    UNION ALL SELECT 25127, 'creature_is_aggressive', '1'
    UNION ALL SELECT 25127, 'creature_damage_min', '240'
    UNION ALL SELECT 25127, 'creature_damage_max', '260'
    UNION ALL SELECT 25127, 'creature_tohit', '35'
    UNION ALL SELECT 25127, 'creature_xp', '2200'
    UNION ALL SELECT 25127, 'creature_social_group', ''
    UNION ALL SELECT 25127, 'creature_group_assist', '1'
    UNION ALL SELECT 25127, 'Pack', '1'
    UNION ALL SELECT 25127, 'creature_weapon', 'object/weapon/ranged/carbine/shared_carbine_dh17.iff'
    UNION ALL SELECT 25127, 'creature_humanoid', '1'
    UNION ALL SELECT 25127, 'killer', '0'
    UNION ALL SELECT 25127, 'creature_damage_max_range', '50'
    UNION ALL SELECT 25128, 'creature_health', '8400'
    UNION ALL SELECT 25128, 'creature_action', '8400'
    UNION ALL SELECT 25128, 'creature_mind', '8400'
    UNION ALL SELECT 25128, 'creature_constitution', '8400'
    UNION ALL SELECT 25128, 'creature_focus', '8400'
    UNION ALL SELECT 25128, 'creature_quickness', '8400'
    UNION ALL SELECT 25128, 'creature_stamina', '8400'
    UNION ALL SELECT 25128, 'creature_strength', '8400'
    UNION ALL SELECT 25128, 'creature_willpower', '8400'
    UNION ALL SELECT 25128, 'creature_ham_min', '7600'
    UNION ALL SELECT 25128, 'creature_ham_max', '9200'
    UNION ALL SELECT 25128, 'creature_is_roaming', '0'
    UNION ALL SELECT 25128, 'creature_is_aggressive', '1'
    UNION ALL SELECT 25128, 'creature_damage_min', '300'
    UNION ALL SELECT 25128, 'creature_damage_max', '330'
    UNION ALL SELECT 25128, 'creature_tohit', '38'
    UNION ALL SELECT 25128, 'creature_xp', '2800'
    UNION ALL SELECT 25128, 'killer', '1'
    UNION ALL SELECT 25129, 'creature_health', '8900'
    UNION ALL SELECT 25129, 'creature_action', '8900'
    UNION ALL SELECT 25129, 'creature_mind', '8900'
    UNION ALL SELECT 25129, 'creature_constitution', '8900'
    UNION ALL SELECT 25129, 'creature_focus', '8900'
    UNION ALL SELECT 25129, 'creature_quickness', '8900'
    UNION ALL SELECT 25129, 'creature_stamina', '8900'
    UNION ALL SELECT 25129, 'creature_strength', '8900'
    UNION ALL SELECT 25129, 'creature_willpower', '8900'
    UNION ALL SELECT 25129, 'creature_ham_min', '8000'
    UNION ALL SELECT 25129, 'creature_ham_max', '9800'
    UNION ALL SELECT 25129, 'creature_is_roaming', '0'
    UNION ALL SELECT 25129, 'creature_is_aggressive', '1'
    UNION ALL SELECT 25129, 'creature_damage_min', '330'
    UNION ALL SELECT 25129, 'creature_damage_max', '365'
    UNION ALL SELECT 25129, 'creature_tohit', '39'
    UNION ALL SELECT 25129, 'creature_xp', '3100'
    UNION ALL SELECT 25129, 'killer', '1'
    UNION ALL SELECT 25130, 'creature_health', '8550'
    UNION ALL SELECT 25130, 'creature_action', '8550'
    UNION ALL SELECT 25130, 'creature_mind', '8550'
    UNION ALL SELECT 25130, 'creature_constitution', '8550'
    UNION ALL SELECT 25130, 'creature_focus', '8550'
    UNION ALL SELECT 25130, 'creature_quickness', '8550'
    UNION ALL SELECT 25130, 'creature_stamina', '8550'
    UNION ALL SELECT 25130, 'creature_strength', '8550'
    UNION ALL SELECT 25130, 'creature_willpower', '8550'
    UNION ALL SELECT 25130, 'creature_ham_min', '7700'
    UNION ALL SELECT 25130, 'creature_ham_max', '9400'
    UNION ALL SELECT 25130, 'creature_is_roaming', '0'
    UNION ALL SELECT 25130, 'creature_is_aggressive', '1'
    UNION ALL SELECT 25130, 'creature_damage_min', '325'
    UNION ALL SELECT 25130, 'creature_damage_max', '360'
    UNION ALL SELECT 25130, 'creature_tohit', '39'
    UNION ALL SELECT 25130, 'creature_xp', '3000'
    UNION ALL SELECT 25130, 'killer', '1'
  ) v INNER JOIN attributes a ON (a.name = v.name);

INSERT IGNORE INTO conversations (id, description) VALUES
  (2861, 'the trials: architect'),
  (2862, 'the trials: gungan'),
  (2863, 'the trials: artist'),
  (2864, 'the trials: assistant'),
  (2865, 'the trials: actor'),
  (2866, 'the trials: chef'),
  (2867, 'the trials: pie thief'),
  (2868, 'the trials: baz nitches'),
  (2869, 'the trials: falumpasets'),
  (2870, 'the trials: sludge panthers'),
  (2871, 'the trials: musician'),
  (2872, 'the trials: agent'),
  (2873, 'the trials: friend'),
  (2874, 'the trials: pannaqa'),
  (2875, 'the trials: trader'),
  (2876, 'the trials: shendo'),
  (2877, 'the trials: soldier'),
  (2878, 'the trials: politician'),
  (2879, 'the trials: sister'),
  (2880, 'the trials: mother'),
  (2881, 'the trials: dealer'),
  (2882, 'the trials: surveyor'),
  (2883, 'the trials: racer'),
  (2884, 'the trials: chump');

INSERT IGNORE INTO conversation_options (id, customText, stf_file, stf_variable, event, pageLink) VALUES
  (305001, '', 'conversation/padawan_architect_01', 's_a1ef941b', 301, 2),
  (305002, '', 'conversation/padawan_architect_01', 's_cc9db25e', 302, 3),
  (305003, '', 'conversation/padawan_architect_01', 's_f0d9878f', 304, 21),
  (305004, '', 'conversation/padawan_architect_01', 's_88ac3394', 303, 22),
  (305005, '', 'conversation/padawan_architect_02', 's_17f3f71f', 0, 2),
  (305006, '', 'conversation/padawan_architect_02', 's_55ff5c74', 0, 3),
  (305007, '', 'conversation/padawan_architect_02', 's_7280c4d8', 307, 4),
  (305008, '', 'conversation/padawan_architect_02', 's_5e71d8b7', 305, 0),
  (305009, '', 'conversation/padawan_artist_01', 's_a51658ea', 0, 2),
  (305010, '', 'conversation/padawan_artist_01', 's_81192d80', 302, 9),
  (305011, '', 'conversation/padawan_artist_01', 's_bdf1fbc8', 0, 3),
  (305012, '', 'conversation/padawan_artist_01', 's_f9a16624', 301, 4),
  (305013, '', 'conversation/padawan_artist_01', 's_a2c41722', 303, 22),
  (305014, '', 'conversation/padawan_artist_01', 's_705f9dd1', 0, 24),
  (305015, '', 'conversation/padawan_artist_01', 's_593d8ed6', 0, 21),
  (305016, '', 'conversation/padawan_artist_01', 's_a0e28661', 304, 23),
  (305017, '', 'conversation/padawan_artist_01', 's_d21432e3', 303, 25),
  (305018, '', 'conversation/padawan_artist_02', 's_7fb2178f', 0, 2),
  (305019, '', 'conversation/padawan_artist_02', 's_5439ef9', 0, 3),
  (305020, '', 'conversation/padawan_artist_02', 's_b4b8a975', 0, 4),
  (305021, '', 'conversation/padawan_artist_02', 's_1ed6eefa', 306, 5),
  (305022, '', 'conversation/padawan_artist_02', 's_cb5a9d1b', 0, 6),
  (305023, '', 'conversation/padawan_bad_cat_01', 's_799aee03', 0, 2),
  (305024, '', 'conversation/padawan_bad_cat_01', 's_34fc22c8', 0, 3),
  (305025, '', 'conversation/padawan_bad_cat_01', 's_8b81f489', 301, 5),
  (305026, '', 'conversation/padawan_bad_cat_01', 's_908b3b7a', 0, 6),
  (305027, '', 'conversation/padawan_bad_cat_01', 's_ecd38d6b', 302, 7),
  (305028, '', 'conversation/padawan_bad_cat_01', 's_ff470431', 302, 7),
  (305029, '', 'conversation/padawan_bad_cat_01', 's_d36ab1ec', 301, 8),
  (305030, '', 'conversation/padawan_bad_cat_01', 's_5ffd7e8f', 303, 21),
  (305031, '', 'conversation/padawan_bad_cat_01', 's_6077d5', 0, 22),
  (305032, '', 'conversation/padawan_bad_cat_01', 's_ee242807', 304, 7),
  (305033, '', 'conversation/padawan_chef_01', 's_a7c3aea6', 0, 3),
  (305034, '', 'conversation/padawan_chef_01', 's_1ba9c89d', 0, 2),
  (305035, '', 'conversation/padawan_chef_01', 's_78228c87', 0, 3),
  (305036, '', 'conversation/padawan_chef_01', 's_94e89675', 0, 4),
  (305037, '', 'conversation/padawan_chef_01', 's_9bcbdc35', 302, 5),
  (305038, '', 'conversation/padawan_chef_01', 's_d70dba34', 301, 6),
  (305039, '', 'conversation/padawan_chef_01', 's_4c695dbd', 0, 7),
  (305040, '', 'conversation/padawan_chef_01', 's_4c695dbd', 303, 8),
  (305041, '', 'conversation/padawan_chef_01', 's_7c9388b6', 304, 21),
  (305042, '', 'conversation/padawan_chef_01', 's_53e26aec', 303, 22),
  (305043, '', 'conversation/padawan_chef_01', 's_bc5c7c4a', 0, 23),
  (305044, '', 'conversation/padawan_chef_02', 's_c1e21c08', 0, 2),
  (305045, '', 'conversation/padawan_chef_02', 's_ca28f99d', 307, 3),
  (305046, '', 'conversation/padawan_chef_02', 's_928c6a6a', 305, 4),
  (305047, '', 'conversation/padawan_kill_baz_nitch_01', 's_2313ac9e', 0, 2),
  (305048, '', 'conversation/padawan_kill_baz_nitch_01', 's_983337f5', 301, 3),
  (305049, '', 'conversation/padawan_kill_falumpaset_01', 's_889a3584', 0, 2),
  (305050, '', 'conversation/padawan_kill_falumpaset_01', 's_beb9462d', 0, 3),
  (305051, '', 'conversation/padawan_kill_falumpaset_01', 's_5036f77b', 301, 4),
  (305052, '', 'conversation/padawan_kill_falumpaset_01', 's_f3993d68', 302, 5),
  (305053, '', 'conversation/padawan_kill_falumpaset_01', 's_25c07049', 0, 2),
  (305054, '', 'conversation/padawan_kill_sludge_panther_01', 's_7b35cfbc', 0, 2),
  (305055, '', 'conversation/padawan_kill_sludge_panther_01', 's_c2a10302', 0, 3),
  (305056, '', 'conversation/padawan_kill_sludge_panther_01', 's_16d870fe', 301, 4),
  (305057, '', 'conversation/padawan_old_musician_01', 's_52917b0d', 0, 2),
  (305058, '', 'conversation/padawan_old_musician_01', 's_4f05c224', 302, 9),
  (305059, '', 'conversation/padawan_old_musician_01', 's_150fa11a', 0, 3),
  (305060, '', 'conversation/padawan_old_musician_01', 's_2c577f48', 301, 5),
  (305061, '', 'conversation/padawan_old_musician_01', 's_c2f4a95c', 0, 4),
  (305062, '', 'conversation/padawan_old_musician_01', 's_d23b54d0', 302, 9),
  (305063, '', 'conversation/padawan_old_musician_01', 's_c4a1af2c', 0, 21),
  (305064, '', 'conversation/padawan_old_musician_01', 's_e4475a83', 304, 25),
  (305065, '', 'conversation/padawan_old_musician_01', 's_c53fc924', 0, 22),
  (305066, '', 'conversation/padawan_old_musician_01', 's_d7278b9f', 304, 24),
  (305067, '', 'conversation/padawan_old_musician_01', 's_431c1c58', 0, 31),
  (305068, '', 'conversation/padawan_old_musician_01', 's_64234023', 303, 26),
  (305069, '', 'conversation/padawan_old_musician_01', 's_d7ea1106', 304, 27),
  (305070, '', 'conversation/padawan_old_musician_02', 's_83a3fa55', 0, 2),
  (305071, '', 'conversation/padawan_old_musician_02', 's_71918486', 0, 3),
  (305072, '', 'conversation/padawan_old_musician_02', 's_e9a5dbe', 0, 4),
  (305073, '', 'conversation/padawan_old_musician_02', 's_79a946b4', 305, 7),
  (305074, '', 'conversation/padawan_old_musician_02', 's_3ce5abed', 0, 5),
  (305075, '', 'conversation/padawan_old_musician_02', 's_91a67d52', 305, 7),
  (305076, '', 'conversation/padawan_old_musician_02', 's_cf3cdb9a', 0, 6),
  (305077, '', 'conversation/padawan_old_musician_02', 's_8db3d0fb', 305, 7),
  (305078, '', 'conversation/padawan_old_musician_03', 's_a8d0cb35', 0, 2),
  (305079, '', 'conversation/padawan_old_musician_03', 's_cbc0ca2b', 0, 3),
  (305080, '', 'conversation/padawan_old_musician_03', 's_6be6a4b5', 0, 4),
  (305081, '', 'conversation/padawan_old_musician_03', 's_afbed875', 306, 6),
  (305082, '', 'conversation/padawan_old_musician_03', 's_3585e154', 0, 5),
  (305083, '', 'conversation/padawan_pannaqa_01', 's_dd5fc3e4', 0, 2),
  (305084, '', 'conversation/padawan_pannaqa_01', 's_ad0eb2bb', 302, 9),
  (305085, '', 'conversation/padawan_pannaqa_01', 's_df607c49', 0, 3),
  (305086, '', 'conversation/padawan_pannaqa_01', 's_ed2f6bdb', 302, 9),
  (305087, '', 'conversation/padawan_pannaqa_01', 's_69af28a6', 301, 4),
  (305088, '', 'conversation/padawan_pannaqa_01', 's_fd022a50', 302, 8),
  (305089, '', 'conversation/padawan_pannaqa_01', 's_3a3e0d5d', 303, 21),
  (305090, '', 'conversation/padawan_pannaqa_01', 's_30546869', 0, 22),
  (305091, '', 'conversation/padawan_pannaqa_01', 's_b336be8b', 304, 8),
  (305092, '', 'conversation/padawan_pannaqa_02', 's_afd80a03', 0, 2),
  (305093, '', 'conversation/padawan_pannaqa_02', 's_69850509', 305, 3),
  (305094, '', 'conversation/padawan_pannaqa_03', 's_4cc97351', 0, 3),
  (305095, '', 'conversation/padawan_pannaqa_03', 's_2b0e7d3c', 0, 4),
  (305096, '', 'conversation/padawan_pannaqa_03', 's_7bbf7ffe', 0, 5),
  (305097, '', 'conversation/padawan_pannaqa_03', 's_b7bc9ab', 306, 6),
  (305098, '', 'conversation/padawan_pannaqa_03', 's_1a22a5dc', 306, 7),
  (305099, '', 'conversation/padawan_peoples_soldier_01', 's_df607c49', 0, 2),
  (305100, '', 'conversation/padawan_peoples_soldier_01', 's_209a7c7b', 302, 9),
  (305101, '', 'conversation/padawan_peoples_soldier_01', 's_b84b366c', 0, 3),
  (305102, '', 'conversation/padawan_peoples_soldier_01', 's_2ae116f8', 0, 8),
  (305103, '', 'conversation/padawan_peoples_soldier_01', 's_4e6ee0cd', 302, 9),
  (305104, '', 'conversation/padawan_peoples_soldier_01', 's_464748ae', 301, 5),
  (305105, '', 'conversation/padawan_peoples_soldier_01', 's_9f213941', 0, 4),
  (305106, '', 'conversation/padawan_peoples_soldier_01', 's_41ec1c94', 0, 3),
  (305107, '', 'conversation/padawan_peoples_soldier_01', 's_6b8c7e69', 302, 9),
  (305108, '', 'conversation/padawan_peoples_soldier_01', 's_b9bc27b2', 303, 22),
  (305109, '', 'conversation/padawan_peoples_soldier_01', 's_ddb27082', 0, 21),
  (305110, '', 'conversation/padawan_peoples_soldier_01', 's_209a7c7b', 304, 25),
  (305111, '', 'conversation/padawan_peoples_soldier_01', 's_c7676f2f', 0, 24),
  (305112, '', 'conversation/padawan_politician_01', 's_60ba5013', 0, 2),
  (305113, '', 'conversation/padawan_politician_01', 's_82367ff2', 302, 9),
  (305114, '', 'conversation/padawan_politician_01', 's_6299309e', 301, 3),
  (305115, '', 'conversation/padawan_politician_01', 's_de8ec7cf', 302, 9),
  (305116, '', 'conversation/padawan_politician_01', 's_dc3b8fc5', 303, 21),
  (305117, '', 'conversation/padawan_politician_01', 's_d30e03d9', 0, 22),
  (305118, '', 'conversation/padawan_politician_01', 's_99bdf01', 304, 9),
  (305119, '', 'conversation/padawan_sob_story_01', 's_36a4e374', 0, 2),
  (305120, '', 'conversation/padawan_sob_story_01', 's_f89b1ce4', 0, 3),
  (305121, '', 'conversation/padawan_sob_story_01', 's_d4cfb5b8', 0, 4),
  (305122, '', 'conversation/padawan_sob_story_01', 's_9a6c3b2a', 0, 5),
  (305123, '', 'conversation/padawan_sob_story_01', 's_6845d2f7', 0, 2),
  (305124, '', 'conversation/padawan_sob_story_01', 's_d3249f0b', 302, 9),
  (305125, '', 'conversation/padawan_sob_story_01', 's_5bdbb8de', 301, 6),
  (305126, '', 'conversation/padawan_sob_story_01', 's_94c910a4', 302, 9),
  (305127, '', 'conversation/padawan_sob_story_01', 's_297f30e9', 301, 6),
  (305128, '', 'conversation/padawan_sob_story_01', 's_da7087d0', 303, 21),
  (305129, '', 'conversation/padawan_sob_story_01', 's_e6ae286a', 0, 22),
  (305130, '', 'conversation/padawan_sob_story_01', 's_2438dea0', 304, 23),
  (305131, '', 'conversation/padawan_spice_mom_01', 's_16ec7737', 0, 2),
  (305132, '', 'conversation/padawan_spice_mom_01', 's_d4ade5e3', 302, 9),
  (305133, '', 'conversation/padawan_spice_mom_01', 's_d471cdd', 301, 3),
  (305134, '', 'conversation/padawan_spice_mom_01', 's_42c15c5', 0, 22),
  (305135, '', 'conversation/padawan_spice_mom_01', 's_8a806d30', 304, 23),
  (305136, '', 'conversation/padawan_spice_mom_01', 's_9b2292c8', 0, 31),
  (305137, '', 'conversation/padawan_spice_mom_01', 's_829888a9', 304, 34),
  (305138, '', 'conversation/padawan_spice_mom_01', 's_85da54b7', 0, 32),
  (305139, '', 'conversation/padawan_spice_mom_01', 's_d1aec57f', 0, 33),
  (305140, '', 'conversation/padawan_spice_mom_01', 's_72b6d639', 304, 34),
  (305141, '', 'conversation/padawan_spice_mom_01', 's_a8241eb1', 304, 35),
  (305142, '', 'conversation/padawan_spice_mom_01', 's_1aa2a6e6', 303, 36),
  (305143, '', 'conversation/padawan_spice_mom_02', 's_798612aa', 306, 5),
  (305144, '', 'conversation/padawan_spice_mom_02', 's_1f593aa5', 0, 2),
  (305145, '', 'conversation/padawan_spice_mom_02', 's_6168a073', 0, 3),
  (305146, '', 'conversation/padawan_spice_mom_02', 's_bdb90e46', 306, 5),
  (305147, '', 'conversation/padawan_spice_mom_02', 's_625ba59c', 0, 6),
  (305148, '', 'conversation/padawan_spice_mom_02', 's_ca7eddd3', 0, 7),
  (305149, '', 'conversation/padawan_surveyor_01', 's_80783f21', 0, 2),
  (305150, '', 'conversation/padawan_surveyor_01', 's_e01d4e3a', 302, 9),
  (305151, '', 'conversation/padawan_surveyor_01', 's_df1f4d74', 301, 3),
  (305152, '', 'conversation/padawan_surveyor_01', 's_6f9237a3', 302, 9),
  (305153, '', 'conversation/padawan_surveyor_01', 's_14d76798', 303, 21),
  (305154, '', 'conversation/padawan_surveyor_01', 's_bed3977c', 0, 22),
  (305155, '', 'conversation/padawan_surveyor_01', 's_f78dd868', 304, 23),
  (305156, '', 'conversation/padawan_the_ring_01', 's_7b35cfbc', 0, 3),
  (305157, '', 'conversation/padawan_the_ring_01', 's_9a1d24f0', 0, 2),
  (305158, '', 'conversation/padawan_the_ring_01', 's_8626b2e6', 0, 6),
  (305159, '', 'conversation/padawan_the_ring_01', 's_997d67e4', 0, 4),
  (305160, '', 'conversation/padawan_the_ring_01', 's_7cb3d5a9', 0, 5),
  (305161, '', 'conversation/padawan_the_ring_01', 's_70c10eb', 301, 7),
  (305162, '', 'conversation/padawan_the_ring_01', 's_ea66e5db', 302, 9),
  (305163, '', 'conversation/padawan_the_ring_01', 's_c6898781', 0, 8),
  (305164, '', 'conversation/padawan_the_ring_01', 's_6fd316c5', 305, 21),
  (305165, '', 'conversation/padawan_the_ring_01', 's_1f8ddc7', 303, 22),
  (305166, '', 'conversation/padawan_the_ring_01', 's_3faed3', 0, 23),
  (305167, '', 'conversation/padawan_the_ring_01', 's_5056dd2e', 304, 24),
  (305168, '', 'conversation/padawan_the_ring_01', 's_b7fd7db8', 0, 26),
  (305169, '', 'conversation/padawan_the_ring_01', 's_63fcf51c', 303, 22),
  (305170, '', 'conversation/padawan_the_ring_02', 's_711691ff', 0, 2),
  (305171, '', 'conversation/padawan_the_ring_02', 's_443c85ef', 0, 3),
  (305172, '', 'conversation/padawan_the_ring_02', 's_e4815789', 0, 4),
  (305173, '', 'conversation/padawan_the_ring_02', 's_d38d76e0', 0, 5),
  (305174, '', 'conversation/padawan_the_ring_02', 's_759ab6bb', 0, 5),
  (305175, '', 'conversation/padawan_the_ring_02', 's_157b6369', 307, 6),
  (305176, '', 'conversation/padawan_the_ring_02', 's_8514b7c5', 0, 7),
  (305177, '', 'conversation/padawan_the_ring_02', 's_36ab201c', 307, 6);

INSERT IGNORE INTO conversation_option_batches (id, option_id) VALUES
  (305001, 305001),
  (305001, 305002),
  (305002, 305003),
  (305002, 305004),
  (305003, 305005),
  (305004, 305006),
  (305004, 305007),
  (305005, 305008),
  (305005, 305007),
  (305006, 305007),
  (305007, 305009),
  (305007, 305010),
  (305008, 305011),
  (305008, 305010),
  (305009, 305012),
  (305009, 305010),
  (305010, 305013),
  (305010, 305014),
  (305010, 305015),
  (305010, 305016),
  (305011, 305017),
  (305012, 305018),
  (305013, 305019),
  (305013, 305020),
  (305014, 305021),
  (305014, 305020),
  (305015, 305022),
  (305016, 305021),
  (305017, 305023),
  (305017, 305024),
  (305018, 305025),
  (305018, 305026),
  (305018, 305027),
  (305019, 305026),
  (305019, 305028),
  (305020, 305029),
  (305020, 305027),
  (305021, 305030),
  (305021, 305031),
  (305021, 305032),
  (305022, 305033),
  (305022, 305034),
  (305023, 305035),
  (305024, 305036),
  (305024, 305037),
  (305025, 305038),
  (305025, 305039),
  (305026, 305038),
  (305026, 305040),
  (305027, 305041),
  (305027, 305042),
  (305027, 305043),
  (305028, 305044),
  (305029, 305045),
  (305029, 305046),
  (305030, 305047),
  (305031, 305048),
  (305032, 305049),
  (305032, 305050),
  (305033, 305051),
  (305033, 305052),
  (305034, 305053),
  (305034, 305052),
  (305035, 305054),
  (305036, 305055),
  (305037, 305056),
  (305038, 305057),
  (305038, 305058),
  (305039, 305059),
  (305039, 305058),
  (305040, 305060),
  (305040, 305061),
  (305040, 305062),
  (305041, 305060),
  (305041, 305062),
  (305042, 305063),
  (305042, 305064),
  (305043, 305065),
  (305043, 305066),
  (305044, 305067),
  (305045, 305068),
  (305045, 305069),
  (305046, 305070),
  (305047, 305071),
  (305047, 305072),
  (305048, 305073),
  (305048, 305074),
  (305049, 305073),
  (305049, 305074),
  (305050, 305075),
  (305050, 305076),
  (305051, 305077),
  (305052, 305077),
  (305053, 305078),
  (305054, 305079),
  (305055, 305080),
  (305055, 305081),
  (305056, 305082),
  (305056, 305081),
  (305057, 305081),
  (305058, 305083),
  (305058, 305084),
  (305059, 305085),
  (305059, 305086),
  (305060, 305087),
  (305060, 305088),
  (305061, 305089),
  (305061, 305090),
  (305061, 305091),
  (305062, 305092),
  (305063, 305093),
  (305064, 305094),
  (305065, 305095),
  (305066, 305096),
  (305066, 305097),
  (305067, 305098),
  (305068, 305099),
  (305068, 305100),
  (305069, 305101),
  (305069, 305102),
  (305069, 305103),
  (305070, 305104),
  (305070, 305105),
  (305070, 305100),
  (305071, 305104),
  (305071, 305100),
  (305072, 305106),
  (305072, 305107),
  (305073, 305108),
  (305073, 305109),
  (305073, 305110),
  (305074, 305111),
  (305075, 305112),
  (305075, 305113),
  (305076, 305114),
  (305076, 305115),
  (305077, 305116),
  (305077, 305117),
  (305077, 305118),
  (305078, 305119),
  (305078, 305120),
  (305079, 305121),
  (305079, 305122),
  (305080, 305123),
  (305080, 305124),
  (305081, 305125),
  (305081, 305126),
  (305082, 305127),
  (305082, 305126),
  (305083, 305128),
  (305083, 305129),
  (305083, 305130),
  (305084, 305131),
  (305084, 305132),
  (305085, 305133),
  (305085, 305132),
  (305086, 305134),
  (305086, 305135),
  (305087, 305136),
  (305087, 305135),
  (305088, 305137),
  (305088, 305138),
  (305089, 305139),
  (305089, 305140),
  (305089, 305141),
  (305090, 305142),
  (305090, 305141),
  (305091, 305143),
  (305091, 305144),
  (305091, 305145),
  (305092, 305146),
  (305093, 305143),
  (305094, 305147),
  (305094, 305148),
  (305095, 305149),
  (305095, 305150),
  (305096, 305151),
  (305096, 305152),
  (305097, 305153),
  (305097, 305154),
  (305097, 305155),
  (305098, 305156),
  (305098, 305157),
  (305099, 305156),
  (305100, 305158),
  (305100, 305159),
  (305100, 305160),
  (305101, 305161),
  (305101, 305162),
  (305102, 305163),
  (305103, 305161),
  (305103, 305162),
  (305104, 305158),
  (305104, 305162),
  (305105, 305164),
  (305105, 305165),
  (305105, 305166),
  (305105, 305167),
  (305106, 305168),
  (305107, 305169),
  (305108, 305170),
  (305108, 305171),
  (305109, 305172),
  (305109, 305173),
  (305110, 305170),
  (305111, 305174),
  (305111, 305175),
  (305111, 305176),
  (305112, 305177),
  (305112, 305176);

INSERT IGNORE INTO conversation_pages (conversation_id, page, customText, stfFile, stfVariable, option_batch, animation) VALUES
  (2861, 1, '', 'conversation/padawan_architect_01', 's_7637308a', 305001, 0),
  (2861, 2, '', 'conversation/padawan_architect_01', 's_ea2c487d', 0, 0),
  (2861, 3, '', 'conversation/padawan_architect_01', 's_f2d3daf1', 0, 0),
  (2861, 20, '', 'conversation/padawan_architect_01', 's_91e6aa00', 305002, 0),
  (2861, 21, '', 'conversation/padawan_architect_01', 's_50bf04b1', 0, 0),
  (2861, 22, '', 'conversation/padawan_architect_01', 's_8bf180e7', 0, 0),
  (2861, 50, '', 'conversation/padawan_architect_01', 's_25d34a1e', 0, 0),
  (2862, 1, '', 'conversation/padawan_architect_02', 's_c8e2f57a', 305003, 0),
  (2862, 2, '', 'conversation/padawan_architect_02', 's_a7079eee', 305004, 0),
  (2862, 3, '', 'conversation/padawan_architect_02', 's_d7cc9593', 305005, 0),
  (2862, 4, '', 'conversation/padawan_architect_02', 's_56dcc3ba', 0, 0),
  (2862, 10, '', 'conversation/padawan_architect_02', 's_20c05fd8', 305006, 0),
  (2862, 50, '', 'conversation/padawan_architect_02', 's_26b9a00f', 0, 0),
  (2863, 1, '', 'conversation/padawan_artist_01', 's_28225432', 305007, 0),
  (2863, 2, '', 'conversation/padawan_artist_01', 's_76f9d659', 305008, 0),
  (2863, 3, '', 'conversation/padawan_artist_01', 's_5e1dfbcd', 305009, 0),
  (2863, 4, '', 'conversation/padawan_artist_01', 's_8bed149', 0, 0),
  (2863, 9, '', 'conversation/padawan_artist_01', 's_c4960c85', 0, 0),
  (2863, 20, '', 'conversation/padawan_artist_01', 's_a1ae198d', 305010, 0),
  (2863, 21, '', 'conversation/padawan_artist_01', 's_78bd6c2', 0, 0),
  (2863, 22, '', 'conversation/padawan_artist_01', 's_35c6bce6', 0, 0),
  (2863, 23, '', 'conversation/padawan_artist_01', 's_a95dd416', 0, 0),
  (2863, 24, '', 'conversation/padawan_artist_01', 's_cc45360d', 305011, 0),
  (2863, 25, '', 'conversation/padawan_artist_01', 's_ec321028', 0, 0),
  (2863, 50, '', 'conversation/padawan_artist_01', 's_28225432', 0, 0),
  (2864, 1, '', 'conversation/padawan_artist_02', 's_e00a6a73', 305012, 0),
  (2864, 2, '', 'conversation/padawan_artist_02', 's_5c12a1a9', 305013, 0),
  (2864, 3, '', 'conversation/padawan_artist_02', 's_70d2d7a8', 305014, 0),
  (2864, 4, '', 'conversation/padawan_artist_02', 's_c5493e9b', 305015, 0),
  (2864, 5, '', 'conversation/padawan_artist_02', 's_26360156', 0, 0),
  (2864, 6, '', 'conversation/padawan_artist_02', 's_a54bac2d', 305016, 0),
  (2865, 1, '', 'conversation/padawan_bad_cat_01', 's_93b5b885', 305017, 0),
  (2865, 2, '', 'conversation/padawan_bad_cat_01', 's_913dffdc', 305018, 0),
  (2865, 3, '', 'conversation/padawan_bad_cat_01', 's_1ca2724b', 305019, 0),
  (2865, 5, '', 'conversation/padawan_bad_cat_01', 's_a2b99609', 0, 0),
  (2865, 6, '', 'conversation/padawan_bad_cat_01', 's_5455041', 305020, 0),
  (2865, 7, '', 'conversation/padawan_bad_cat_01', 's_72bfd7f8', 0, 0),
  (2865, 8, '', 'conversation/padawan_bad_cat_01', 's_ddfbf107', 0, 0),
  (2865, 20, '', 'conversation/padawan_bad_cat_01', 's_5b82e205', 305021, 0),
  (2865, 21, '', 'conversation/padawan_bad_cat_01', 's_b4aeaba0', 0, 0),
  (2865, 22, '', 'conversation/padawan_bad_cat_01', 's_d3af9eee', 0, 0),
  (2865, 50, '', 'conversation/padawan_bad_cat_01', 's_6766a3d9', 0, 0),
  (2866, 1, '', 'conversation/padawan_chef_01', 's_58e01006', 305022, 0),
  (2866, 2, '', 'conversation/padawan_chef_01', 's_56b146aa', 305023, 0),
  (2866, 3, '', 'conversation/padawan_chef_01', 's_959fc17d', 305024, 0),
  (2866, 4, '', 'conversation/padawan_chef_01', 's_8a0862a1', 305025, 0),
  (2866, 5, '', 'conversation/padawan_chef_01', 's_8cddb8eb', 0, 0),
  (2866, 6, '', 'conversation/padawan_chef_01', 's_b654720c', 0, 0),
  (2866, 7, '', 'conversation/padawan_chef_01', 's_f68302e8', 305026, 0),
  (2866, 8, '', 'conversation/padawan_chef_01', 's_e15ebf39', 0, 0),
  (2866, 20, '', 'conversation/padawan_chef_01', 's_39d844c', 305027, 0),
  (2866, 21, '', 'conversation/padawan_chef_01', 's_edc10a84', 0, 0),
  (2866, 22, '', 'conversation/padawan_chef_01', 's_9bf6042f', 0, 0),
  (2866, 23, '', 'conversation/padawan_chef_01', 's_d5ab69d1', 0, 0),
  (2866, 50, '', 'conversation/padawan_chef_01', 's_32e459b5', 0, 0),
  (2867, 1, '', 'conversation/padawan_chef_02', 's_35494a44', 305028, 0),
  (2867, 2, '', 'conversation/padawan_chef_02', 's_78cca73a', 305029, 0),
  (2867, 3, '', 'conversation/padawan_chef_02', 's_867ceb54', 0, 0),
  (2867, 4, '', 'conversation/padawan_chef_02', 's_2ad2bbf9', 0, 0),
  (2867, 50, '', 'conversation/padawan_chef_02', 's_7ca121b2', 0, 0),
  (2868, 1, '', 'conversation/padawan_kill_baz_nitch_01', 's_95db8861', 305030, 0),
  (2868, 2, '', 'conversation/padawan_kill_baz_nitch_01', 's_88122b41', 305031, 0),
  (2868, 3, '', 'conversation/padawan_kill_baz_nitch_01', 's_4498c7a3', 0, 0),
  (2868, 20, '', 'conversation/padawan_kill_baz_nitch_01', 's_a8f84c9f', 0, 0),
  (2868, 30, '', 'conversation/padawan_kill_baz_nitch_01', 's_a7c60196', 0, 0),
  (2868, 50, '', 'conversation/padawan_kill_baz_nitch_01', 's_2b2c13e4', 0, 0),
  (2869, 1, '', 'conversation/padawan_kill_falumpaset_01', 's_82761761', 305032, 0),
  (2869, 2, '', 'conversation/padawan_kill_falumpaset_01', 's_6f2a1f67', 305033, 0),
  (2869, 3, '', 'conversation/padawan_kill_falumpaset_01', 's_d4307269', 305034, 0),
  (2869, 4, '', 'conversation/padawan_kill_falumpaset_01', 's_bd13c42d', 0, 0),
  (2869, 5, '', 'conversation/padawan_kill_falumpaset_01', 's_e73e7a7a', 0, 0),
  (2869, 20, '', 'conversation/padawan_kill_falumpaset_01', 's_741c2cf1', 0, 0),
  (2869, 30, '', 'conversation/padawan_kill_falumpaset_01', 's_3d66a959', 0, 0),
  (2869, 50, '', 'conversation/padawan_kill_falumpaset_01', 's_cce54be1', 0, 0),
  (2870, 1, '', 'conversation/padawan_kill_sludge_panther_01', 's_da6f521d', 305035, 0),
  (2870, 2, '', 'conversation/padawan_kill_sludge_panther_01', 's_d35e7542', 305036, 0),
  (2870, 3, '', 'conversation/padawan_kill_sludge_panther_01', 's_3d2465d5', 305037, 0),
  (2870, 4, '', 'conversation/padawan_kill_sludge_panther_01', 's_e49afb37', 0, 0),
  (2870, 20, '', 'conversation/padawan_kill_sludge_panther_01', 's_54cde3f2', 0, 0),
  (2870, 30, '', 'conversation/padawan_kill_sludge_panther_01', 's_acb29829', 0, 0),
  (2870, 50, '', 'conversation/padawan_kill_sludge_panther_01', 's_dfb295ef', 0, 0),
  (2871, 1, '', 'conversation/padawan_old_musician_01', 's_dbc1ba26', 305038, 0),
  (2871, 2, '', 'conversation/padawan_old_musician_01', 's_d27dbab', 305039, 0),
  (2871, 3, '', 'conversation/padawan_old_musician_01', 's_6aa99fbc', 305040, 0),
  (2871, 4, '', 'conversation/padawan_old_musician_01', 's_6b726d18', 305041, 0),
  (2871, 5, '', 'conversation/padawan_old_musician_01', 's_5027198', 0, 0),
  (2871, 9, '', 'conversation/padawan_old_musician_01', 's_189e6456', 0, 0),
  (2871, 20, '', 'conversation/padawan_old_musician_01', 's_f6fe45ba', 305042, 0),
  (2871, 21, '', 'conversation/padawan_old_musician_01', 's_a80877a1', 0, 0),
  (2871, 22, '', 'conversation/padawan_old_musician_01', 's_9fe9d850', 0, 0),
  (2871, 24, '', 'conversation/padawan_old_musician_01', 's_42d4547', 0, 0),
  (2871, 25, '', 'conversation/padawan_old_musician_01', 's_246ed1c7', 0, 0),
  (2871, 26, '', 'conversation/padawan_old_musician_01', 's_2d855cc6', 0, 0),
  (2871, 27, '', 'conversation/padawan_old_musician_01', 's_6386bdac', 0, 0),
  (2871, 28, '', 'conversation/padawan_old_musician_01', 's_f6fe45ba', 305043, 0),
  (2871, 30, '', 'conversation/padawan_old_musician_01', 's_f2a197da', 305044, 0),
  (2871, 31, '', 'conversation/padawan_old_musician_01', 's_d6d1e61d', 305045, 0),
  (2871, 50, '', 'conversation/padawan_old_musician_01', 's_7a8dee0a', 0, 0),
  (2872, 1, '', 'conversation/padawan_old_musician_02', 's_cefcce06', 305046, 0),
  (2872, 2, '', 'conversation/padawan_old_musician_02', 's_8593cffc', 305047, 0),
  (2872, 3, '', 'conversation/padawan_old_musician_02', 's_c8ad3417', 305048, 0),
  (2872, 4, '', 'conversation/padawan_old_musician_02', 's_d920c8d', 305049, 0),
  (2872, 5, '', 'conversation/padawan_old_musician_02', 's_bdb08f0b', 305050, 0),
  (2872, 6, '', 'conversation/padawan_old_musician_02', 's_b38f136f', 305051, 0),
  (2872, 7, '', 'conversation/padawan_old_musician_02', 's_c7b21593', 0, 0),
  (2872, 10, '', 'conversation/padawan_old_musician_02', 's_58a6b3', 305052, 0),
  (2872, 50, '', 'conversation/padawan_old_musician_02', 's_5d25f30f', 0, 0),
  (2873, 1, '', 'conversation/padawan_old_musician_03', 's_16e413e5', 305053, 0),
  (2873, 2, '', 'conversation/padawan_old_musician_03', 's_8da4188a', 305054, 0),
  (2873, 3, '', 'conversation/padawan_old_musician_03', 's_a25995cf', 305055, 0),
  (2873, 4, '', 'conversation/padawan_old_musician_03', 's_8dc8e232', 305056, 0),
  (2873, 5, '', 'conversation/padawan_old_musician_03', 's_285ac110', 305057, 0),
  (2873, 6, '', 'conversation/padawan_old_musician_03', 's_77c9e846', 0, 0),
  (2873, 50, '', 'conversation/padawan_old_musician_03', 's_4ef8ad4d', 0, 0),
  (2874, 1, '', 'conversation/padawan_pannaqa_01', 's_41aab3ed', 305058, 0),
  (2874, 2, '', 'conversation/padawan_pannaqa_01', 's_53c84ebd', 305059, 0),
  (2874, 3, '', 'conversation/padawan_pannaqa_01', 's_194a6a4b', 305060, 0),
  (2874, 4, '', 'conversation/padawan_pannaqa_01', 's_52da7aa', 0, 0),
  (2874, 8, '', 'conversation/padawan_pannaqa_01', 's_24a1738d', 0, 0),
  (2874, 9, '', 'conversation/padawan_pannaqa_01', 's_72d5a837', 0, 0),
  (2874, 20, '', 'conversation/padawan_pannaqa_01', 's_6d11135b', 305061, 0),
  (2874, 21, '', 'conversation/padawan_pannaqa_01', 's_42e0a11e', 0, 0),
  (2874, 22, '', 'conversation/padawan_pannaqa_01', 's_bbfeec70', 0, 0),
  (2874, 50, '', 'conversation/padawan_pannaqa_01', 's_1843ab7e', 0, 0),
  (2875, 1, '', 'conversation/padawan_pannaqa_02', 's_e03f6fd1', 305062, 0),
  (2875, 2, '', 'conversation/padawan_pannaqa_02', 's_3c4de5b4', 305063, 0),
  (2875, 3, '', 'conversation/padawan_pannaqa_02', 's_499c34de', 0, 0),
  (2875, 50, '', 'conversation/padawan_pannaqa_02', 's_62623109', 0, 0),
  (2876, 1, '', 'conversation/padawan_pannaqa_03', 's_552042df', 305064, 0),
  (2876, 3, '', 'conversation/padawan_pannaqa_03', 's_9035e1f5', 305065, 0),
  (2876, 4, '', 'conversation/padawan_pannaqa_03', 's_6abc7ab9', 305066, 0),
  (2876, 5, '', 'conversation/padawan_pannaqa_03', 's_eb635904', 305067, 0),
  (2876, 6, '', 'conversation/padawan_pannaqa_03', 's_e51e11cc', 0, 0),
  (2876, 7, '', 'conversation/padawan_pannaqa_03', 's_b6307da0', 0, 0),
  (2876, 50, '', 'conversation/padawan_pannaqa_03', 's_70fea75d', 0, 0),
  (2877, 1, '', 'conversation/padawan_peoples_soldier_01', 's_6151c35f', 305068, 0),
  (2877, 2, '', 'conversation/padawan_peoples_soldier_01', 's_fae10b21', 305069, 0),
  (2877, 3, '', 'conversation/padawan_peoples_soldier_01', 's_eaa416f0', 305070, 0),
  (2877, 4, '', 'conversation/padawan_peoples_soldier_01', 's_f3df0aae', 305071, 0),
  (2877, 5, '', 'conversation/padawan_peoples_soldier_01', 's_dbc40340', 0, 0),
  (2877, 8, '', 'conversation/padawan_peoples_soldier_01', 's_a6cac2af', 305072, 0),
  (2877, 9, '', 'conversation/padawan_peoples_soldier_01', 's_c0a878d5', 0, 0),
  (2877, 20, '', 'conversation/padawan_peoples_soldier_01', 's_40708207', 305073, 0),
  (2877, 21, '', 'conversation/padawan_peoples_soldier_01', 's_873db52a', 0, 0),
  (2877, 22, '', 'conversation/padawan_peoples_soldier_01', 's_f485390d', 305074, 0),
  (2877, 24, '', 'conversation/padawan_peoples_soldier_01', 's_53e9175a', 0, 0),
  (2877, 25, '', 'conversation/padawan_peoples_soldier_01', 's_4f53003d', 0, 0),
  (2878, 1, '', 'conversation/padawan_politician_01', 's_e16a4410', 305075, 0),
  (2878, 2, '', 'conversation/padawan_politician_01', 's_10204c5e', 305076, 0),
  (2878, 3, '', 'conversation/padawan_politician_01', 's_e01d17e1', 0, 0),
  (2878, 9, '', 'conversation/padawan_politician_01', 's_59b59b84', 0, 0),
  (2878, 20, '', 'conversation/padawan_politician_01', 's_59b6aab3', 305077, 0),
  (2878, 21, '', 'conversation/padawan_politician_01', 's_dbf5765a', 0, 0),
  (2878, 22, '', 'conversation/padawan_politician_01', 's_e6b7fdc0', 0, 0),
  (2878, 50, '', 'conversation/padawan_politician_01', 's_badba8f2', 0, 0),
  (2879, 1, '', 'conversation/padawan_sob_story_01', 's_dbff867f', 305078, 0),
  (2879, 2, '', 'conversation/padawan_sob_story_01', 's_ae1fd723', 305079, 0),
  (2879, 3, '', 'conversation/padawan_sob_story_01', 's_6f0025f1', 305080, 0),
  (2879, 4, '', 'conversation/padawan_sob_story_01', 's_182378be', 305081, 0),
  (2879, 5, '', 'conversation/padawan_sob_story_01', 's_72071926', 305082, 0),
  (2879, 6, '', 'conversation/padawan_sob_story_01', 's_b7015989', 0, 0),
  (2879, 9, '', 'conversation/padawan_sob_story_01', 's_10163a72', 0, 0),
  (2879, 20, '', 'conversation/padawan_sob_story_01', 's_3d146002', 305083, 0),
  (2879, 21, '', 'conversation/padawan_sob_story_01', 's_91b4a77f', 0, 0),
  (2879, 22, '', 'conversation/padawan_sob_story_01', 's_e2b8c011', 0, 0),
  (2879, 23, '', 'conversation/padawan_sob_story_01', 's_5bd31ce', 0, 0),
  (2879, 50, '', 'conversation/padawan_sob_story_01', 's_202dc610', 0, 0),
  (2880, 1, '', 'conversation/padawan_spice_mom_01', 's_4f24860b', 305084, 0),
  (2880, 2, '', 'conversation/padawan_spice_mom_01', 's_6a11e41a', 305085, 0),
  (2880, 3, '', 'conversation/padawan_spice_mom_01', 's_93965747', 0, 0),
  (2880, 9, '', 'conversation/padawan_spice_mom_01', 's_b40d662', 0, 0),
  (2880, 20, '', 'conversation/padawan_spice_mom_01', 's_98244955', 305086, 0),
  (2880, 22, '', 'conversation/padawan_spice_mom_01', 's_238c7ac2', 0, 0),
  (2880, 23, '', 'conversation/padawan_spice_mom_01', 's_2aa97a99', 0, 0),
  (2880, 30, '', 'conversation/padawan_spice_mom_01', 's_98244955', 305087, 0),
  (2880, 31, '', 'conversation/padawan_spice_mom_01', 's_cf8c69f5', 305088, 0),
  (2880, 32, '', 'conversation/padawan_spice_mom_01', 's_dcecfc37', 305089, 0),
  (2880, 33, '', 'conversation/padawan_spice_mom_01', 's_a687a0a6', 305090, 0),
  (2880, 34, '', 'conversation/padawan_spice_mom_01', 's_78f7bd03', 0, 0),
  (2880, 35, '', 'conversation/padawan_spice_mom_01', 's_751ed2f1', 0, 0),
  (2880, 36, '', 'conversation/padawan_spice_mom_01', 's_586cd026', 0, 0),
  (2880, 50, '', 'conversation/padawan_spice_mom_01', 's_2aa97a99', 0, 0),
  (2881, 1, '', 'conversation/padawan_spice_mom_02', 's_168212d8', 305091, 0),
  (2881, 2, '', 'conversation/padawan_spice_mom_02', 's_a04364ee', 305092, 0),
  (2881, 3, '', 'conversation/padawan_spice_mom_02', 's_e66080c4', 305093, 0),
  (2881, 5, '', 'conversation/padawan_spice_mom_02', 's_f5bb1061', 305094, 0),
  (2881, 6, '', 'conversation/padawan_spice_mom_02', 's_350fcbe3', 0, 0),
  (2881, 7, '', 'conversation/padawan_spice_mom_02', 's_6242972e', 0, 0),
  (2881, 50, '', 'conversation/padawan_spice_mom_02', 's_b56527e1', 0, 0),
  (2882, 1, '', 'conversation/padawan_surveyor_01', 's_95cc5c27', 305095, 0),
  (2882, 2, '', 'conversation/padawan_surveyor_01', 's_4f0a7816', 305096, 0),
  (2882, 3, '', 'conversation/padawan_surveyor_01', 's_1a4fb5a7', 0, 0),
  (2882, 9, '', 'conversation/padawan_surveyor_01', 's_88563437', 0, 0),
  (2882, 20, '', 'conversation/padawan_surveyor_01', 's_723b6d0e', 305097, 0),
  (2882, 21, '', 'conversation/padawan_surveyor_01', 's_a9fb608b', 0, 0),
  (2882, 22, '', 'conversation/padawan_surveyor_01', 's_29df11d8', 0, 0),
  (2882, 23, '', 'conversation/padawan_surveyor_01', 's_2f57a101', 0, 0),
  (2882, 50, '', 'conversation/padawan_surveyor_01', 's_63bacc6c', 0, 0),
  (2883, 1, '', 'conversation/padawan_the_ring_01', 's_3924c1a9', 305098, 0),
  (2883, 2, '', 'conversation/padawan_the_ring_01', 's_f61a9588', 305099, 0),
  (2883, 3, '', 'conversation/padawan_the_ring_01', 's_d1457e5b', 305100, 0),
  (2883, 4, '', 'conversation/padawan_the_ring_01', 's_61a3322c', 305101, 0),
  (2883, 5, '', 'conversation/padawan_the_ring_01', 's_92a6af5a', 305102, 0),
  (2883, 6, '', 'conversation/padawan_the_ring_01', 's_6d739213', 305103, 0),
  (2883, 7, '', 'conversation/padawan_the_ring_01', 's_d91ac73', 0, 0),
  (2883, 8, '', 'conversation/padawan_the_ring_01', 's_c2f7ce8', 305104, 0),
  (2883, 9, '', 'conversation/padawan_the_ring_01', 's_e20e68ad', 0, 0),
  (2883, 20, '', 'conversation/padawan_the_ring_01', 's_70e58d4e', 305105, 0),
  (2883, 21, '', 'conversation/padawan_the_ring_01', 's_d403c577', 305106, 0),
  (2883, 22, '', 'conversation/padawan_the_ring_01', 's_47749228', 0, 0),
  (2883, 23, '', 'conversation/padawan_the_ring_01', 's_a9ca1cc2', 0, 0),
  (2883, 24, '', 'conversation/padawan_the_ring_01', 's_4bbb35f5', 0, 0),
  (2883, 26, '', 'conversation/padawan_the_ring_01', 's_3a25f75a', 305107, 0),
  (2883, 50, '', 'conversation/padawan_the_ring_01', 's_16c644b4', 0, 0),
  (2884, 1, '', 'conversation/padawan_the_ring_02', 's_6a1562ad', 305108, 0),
  (2884, 2, '', 'conversation/padawan_the_ring_02', 's_4f77458a', 305109, 0),
  (2884, 3, '', 'conversation/padawan_the_ring_02', 's_f42e101f', 305110, 0),
  (2884, 4, '', 'conversation/padawan_the_ring_02', 's_80764fc6', 305111, 0),
  (2884, 5, '', 'conversation/padawan_the_ring_02', 's_860ae378', 305112, 0),
  (2884, 6, '', 'conversation/padawan_the_ring_02', 's_77a2c8a3', 0, 0),
  (2884, 7, '', 'conversation/padawan_the_ring_02', 's_cd72f93', 0, 0),
  (2884, 50, '', 'conversation/padawan_the_ring_02', 's_ce804243', 0, 0);

-- how far he is; and the robe at the end
INSERT IGNORE INTO quest_definitions (quest_id, name, repeatable, wait_seconds) VALUES
  (12831, 'padawan_trials', 1, 0);

INSERT IGNORE INTO quest_rewards (quest_id, step, place, kind, what, item_family, item_type, amount, one_of, chosen) VALUES
  (12831, 9000, 0, 'item', '', 7, (SELECT MIN(id) FROM item_types WHERE object_string = 'object/tangible/wearables/robe/shared_robe_jedi_padawan.iff'), 1, 0, 0);

-- Dathomir's baz nitches: the client has them, the wiki says where they live, nobody says how strong they are. As a purbole youth of the same
-- planet, whose place, number and lair they take too: our own choice.
CREATE TEMPORARY TABLE baz_kinds (id INT UNSIGNED NOT NULL, name VARCHAR(40) NOT NULL, model VARCHAR(80) NOT NULL) DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;
INSERT INTO baz_kinds VALUES
  (25140, 'baz_nitch', 'object/mobile/shared_baz_nitch.iff'),
  (25141, 'mutant_baz_nitch', 'object/mobile/shared_mutant_baz_nitch.iff');
SET @like_npc := (SELECT MIN(n.id) FROM non_persistent_npcs n WHERE n.stf_variable_id = 'purbole_youth');
SET @like_lair := (SELECT MIN(l.id) FROM lairs l INNER JOIN creature_groups g ON (g.creature_group_id = l.creature_group) WHERE g.creature_id = @like_npc);
INSERT IGNORE INTO non_persistent_npcs (id, family, species_id, loot_group_id, type, stf_variable_id, stf_file_id, level, faction, posture, moodID, state, scale)
  SELECT b.id, n.family, n.species_id, n.loot_group_id, b.model, b.name, n.stf_file_id, n.level, n.faction, n.posture, n.moodID, n.state, n.scale
    FROM baz_kinds b INNER JOIN non_persistent_npcs n ON (n.id = @like_npc);
INSERT IGNORE INTO non_persistent_npc_attributes (npc_id, attribute_id, value, `order`)
  SELECT b.id, v.attribute_id, CASE a.name WHEN 'creature_social_group' THEN 'Baz Nitch' WHEN 'res_bone' THEN 'Animal Bones' WHEN 'res_hide' THEN 'Leathery Hide' WHEN 'res_meat' THEN 'Wild Meat' ELSE v.value END, v.`order`
    FROM baz_kinds b INNER JOIN non_persistent_npc_attributes v ON (v.npc_id = @like_npc) INNER JOIN attributes a ON (a.id = v.attribute_id);
INSERT IGNORE INTO lair_templates (id, lair_object_string, stf_name, stf_file, stf_detail_name, stf_detail_file, wild_name)
  SELECT b.id + 4961, t.lair_object_string, 'baz_nitch', t.stf_file, t.stf_detail_name, t.stf_detail_file, t.wild_name FROM baz_kinds b INNER JOIN lairs l ON (l.id = @like_lair) INNER JOIN lair_templates t ON (t.id = l.lair_template);
-- creature_groups points at a table that isn't there (docs/SPAWNS.md)
SET FOREIGN_KEY_CHECKS = 0;
INSERT IGNORE INTO creature_groups (id, creature_group_id, creature_id) SELECT b.id + 4961, b.id + 4961, b.id FROM baz_kinds b;
SET FOREIGN_KEY_CHECKS = 1;
INSERT IGNORE INTO lairs (id, creature_spawn_region, family, faction, lair_template, creature_group, count, spawn_x, spawn_y, spawn_z, spawn_dir_Y, spawn_dir_W)
  SELECT b.id + 4961, l.creature_spawn_region, l.family, l.faction, b.id + 4961, b.id + 4961, l.count, l.spawn_x, l.spawn_y, l.spawn_z, l.spawn_dir_Y, l.spawn_dir_W FROM baz_kinds b INNER JOIN lairs l ON (l.id = @like_lair);
INSERT IGNORE INTO lair_attributes (id, lair_id, attribute_id, value, `order`) SELECT v.id, b.id + 4961, v.attribute_id, v.value, v.`order` FROM baz_kinds b INNER JOIN lair_attributes v ON (v.lair_id = @like_lair);
DROP TEMPORARY TABLE baz_kinds;

-- A crystal says whose it is: the client's "Owner", and "UNTUNED" as long as it is nobody's. Those that are out there already as well.
INSERT IGNORE INTO attributes (name, internal, attribute_internal_description) VALUES
  ('crystal_owner', 0, 'A crystal for a lightsaber: the one it is tuned to'),
  ('crystal_owner_id', 1, 'A crystal for a lightsaber: the character it is tuned to');
CREATE TEMPORARY TABLE crystal_kinds (type INT UNSIGNED NOT NULL PRIMARY KEY) DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;
INSERT INTO crystal_kinds SELECT id FROM item_types WHERE id BETWEEN 9361 AND 9379;
INSERT IGNORE INTO item_family_attribute_defaults (family_id, item_type_id, attribute_id, attribute_value, attribute_value_max, attribute_order, attribute_type)
  SELECT 9, k.type, a.id, IF(a.name = 'crystal_owner', '@jedi_spam:crystal_untuned', '0'), '', 6, 0 FROM crystal_kinds k INNER JOIN attributes a ON (a.name IN ('crystal_owner', 'crystal_owner_id'))
   WHERE NOT EXISTS (SELECT 1 FROM item_family_attribute_defaults h WHERE h.item_type_id = k.type AND h.attribute_id = a.id);
INSERT IGNORE INTO item_attributes (item_id, attribute_id, value, `order`)
  SELECT i.id, a.id, IF(a.name = 'crystal_owner', '@jedi_spam:crystal_untuned', '0'), 6 FROM crystal_kinds k INNER JOIN items i ON (i.item_type = k.type) INNER JOIN attributes a ON (a.name IN ('crystal_owner', 'crystal_owner_id'))
   WHERE NOT EXISTS (SELECT 1 FROM item_attributes h WHERE h.item_id = i.id AND h.attribute_id = a.id);
DROP TEMPORARY TABLE crystal_kinds;

