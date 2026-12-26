-- The Imperials' theme park (docs/FACTION_PARKS.md), written by tools/reference/faction_parks_sql.py: edit that,
-- not this. 38 jobs in the Emperor's Retreat on Naboo, from Kaja Or'Zee by the door to Darth Vader; who is there,
-- what they say (keys of the client's texts) and what they pay, the doors, the guards.
--
-- Needs migrations 245, 250 and 251. Safe to run twice; without it the retreat is as it was.
USE swganh;

-- who is there; the rest of what they are is that of the kind they go by
INSERT IGNORE INTO non_persistent_npcs (id, family, species_id, loot_group_id, type, stf_variable_id, stf_file_id, level, faction, posture, moodID, state, scale)
  SELECT 14101, family, species_id, loot_group_id, 'object/mobile/shared_dressed_imperial_moff_m.iff', stf_variable_id, stf_file_id, 1, faction, posture, moodID, state, scale FROM non_persistent_npcs WHERE id = 12109;
INSERT INTO non_persistent_npc_attributes (npc_id, attribute_id, value, `order`)
  SELECT 14101, a.attribute_id, CASE t.name WHEN 'creature_ham_min' THEN 3000 WHEN 'creature_ham_max' THEN 3000 WHEN 'creature_is_aggressive' THEN 0 WHEN 'creature_is_roaming' THEN 0 WHEN 'stalking' THEN 0 WHEN 'creature_faction_points' THEN 30 ELSE IF(t.name IN ('creature_health', 'creature_action', 'creature_mind', 'creature_constitution', 'creature_focus', 'creature_quickness', 'creature_stamina', 'creature_strength', 'creature_willpower'), 3000, a.value) END, a.`order`
    FROM non_persistent_npc_attributes a INNER JOIN attributes t ON (t.id = a.attribute_id)
   WHERE a.npc_id = 12109 AND NOT EXISTS (SELECT 1 FROM non_persistent_npc_attributes b WHERE b.npc_id = 14101);
INSERT IGNORE INTO non_persistent_npcs (id, family, species_id, loot_group_id, type, stf_variable_id, stf_file_id, level, faction, posture, moodID, state, scale)
  SELECT 14102, family, species_id, loot_group_id, 'object/mobile/shared_dressed_commoner_naboo_human_male_04.iff', stf_variable_id, stf_file_id, 12, faction, posture, moodID, state, scale FROM non_persistent_npcs WHERE id = 12255;
INSERT INTO non_persistent_npc_attributes (npc_id, attribute_id, value, `order`)
  SELECT 14102, a.attribute_id, CASE t.name WHEN 'creature_ham_min' THEN 2800 WHEN 'creature_ham_max' THEN 2900 WHEN 'creature_is_aggressive' THEN 0 WHEN 'creature_is_roaming' THEN 0 WHEN 'stalking' THEN 0 WHEN 'creature_faction_points' THEN 29 ELSE IF(t.name IN ('creature_health', 'creature_action', 'creature_mind', 'creature_constitution', 'creature_focus', 'creature_quickness', 'creature_stamina', 'creature_strength', 'creature_willpower'), 2850, a.value) END, a.`order`
    FROM non_persistent_npc_attributes a INNER JOIN attributes t ON (t.id = a.attribute_id)
   WHERE a.npc_id = 12255 AND NOT EXISTS (SELECT 1 FROM non_persistent_npc_attributes b WHERE b.npc_id = 14102);
INSERT IGNORE INTO non_persistent_npcs (id, family, species_id, loot_group_id, type, stf_variable_id, stf_file_id, level, faction, posture, moodID, state, scale)
  SELECT 14103, family, species_id, loot_group_id, 'object/mobile/shared_dressed_rebel_corporal_moncal_male_01.iff', 'rebel_corporal', stf_file_id, 12, faction, posture, moodID, state, scale FROM non_persistent_npcs WHERE id = 12249;
INSERT INTO non_persistent_npc_attributes (npc_id, attribute_id, value, `order`)
  SELECT 14103, a.attribute_id, CASE t.name WHEN 'creature_ham_min' THEN 2530 WHEN 'creature_ham_max' THEN 3030 WHEN 'creature_is_aggressive' THEN 0 WHEN 'creature_is_roaming' THEN 0 WHEN 'stalking' THEN 0 WHEN 'creature_faction_points' THEN 30 ELSE IF(t.name IN ('creature_health', 'creature_action', 'creature_mind', 'creature_constitution', 'creature_focus', 'creature_quickness', 'creature_stamina', 'creature_strength', 'creature_willpower'), 2780, a.value) END, a.`order`
    FROM non_persistent_npc_attributes a INNER JOIN attributes t ON (t.id = a.attribute_id)
   WHERE a.npc_id = 12249 AND NOT EXISTS (SELECT 1 FROM non_persistent_npc_attributes b WHERE b.npc_id = 14103);
INSERT IGNORE INTO non_persistent_npcs (id, family, species_id, loot_group_id, type, stf_variable_id, stf_file_id, level, faction, posture, moodID, state, scale)
  SELECT 14104, family, species_id, loot_group_id, 'object/mobile/shared_dressed_criminal_assassin_human_male_01.iff', 'assassin', stf_file_id, 16, faction, posture, moodID, state, scale FROM non_persistent_npcs WHERE id = 11025;
INSERT INTO non_persistent_npc_attributes (npc_id, attribute_id, value, `order`)
  SELECT 14104, a.attribute_id, CASE t.name WHEN 'creature_ham_min' THEN 4300 WHEN 'creature_ham_max' THEN 4480 WHEN 'creature_is_aggressive' THEN 0 WHEN 'creature_is_roaming' THEN 0 WHEN 'stalking' THEN 0 WHEN 'creature_faction_points' THEN 44 ELSE IF(t.name IN ('creature_health', 'creature_action', 'creature_mind', 'creature_constitution', 'creature_focus', 'creature_quickness', 'creature_stamina', 'creature_strength', 'creature_willpower'), 4390, a.value) END, a.`order`
    FROM non_persistent_npc_attributes a INNER JOIN attributes t ON (t.id = a.attribute_id)
   WHERE a.npc_id = 11025 AND NOT EXISTS (SELECT 1 FROM non_persistent_npc_attributes b WHERE b.npc_id = 14104);
INSERT IGNORE INTO non_persistent_npcs (id, family, species_id, loot_group_id, type, stf_variable_id, stf_file_id, level, faction, posture, moodID, state, scale)
  SELECT 14105, family, species_id, loot_group_id, 'object/mobile/shared_dressed_droidengineer_trainer_rodian_male_01.iff', stf_variable_id, stf_file_id, 16, faction, posture, moodID, state, scale FROM non_persistent_npcs WHERE id = 12265;
INSERT INTO non_persistent_npc_attributes (npc_id, attribute_id, value, `order`)
  SELECT 14105, a.attribute_id, CASE t.name WHEN 'creature_ham_min' THEN 4150 WHEN 'creature_ham_max' THEN 4500 WHEN 'creature_is_aggressive' THEN 0 WHEN 'creature_is_roaming' THEN 0 WHEN 'stalking' THEN 0 WHEN 'creature_faction_points' THEN 45 ELSE IF(t.name IN ('creature_health', 'creature_action', 'creature_mind', 'creature_constitution', 'creature_focus', 'creature_quickness', 'creature_stamina', 'creature_strength', 'creature_willpower'), 4325, a.value) END, a.`order`
    FROM non_persistent_npc_attributes a INNER JOIN attributes t ON (t.id = a.attribute_id)
   WHERE a.npc_id = 12265 AND NOT EXISTS (SELECT 1 FROM non_persistent_npc_attributes b WHERE b.npc_id = 14105);
INSERT IGNORE INTO non_persistent_npcs (id, family, species_id, loot_group_id, type, stf_variable_id, stf_file_id, level, faction, posture, moodID, state, scale)
  SELECT 14106, family, species_id, loot_group_id, 'object/mobile/shared_ra7_bug_droid.iff', stf_variable_id, stf_file_id, 1, faction, posture, moodID, state, scale FROM non_persistent_npcs WHERE id = 12109;
INSERT INTO non_persistent_npc_attributes (npc_id, attribute_id, value, `order`)
  SELECT 14106, a.attribute_id, CASE t.name WHEN 'creature_ham_min' THEN 3000 WHEN 'creature_ham_max' THEN 3000 WHEN 'creature_is_aggressive' THEN 0 WHEN 'creature_is_roaming' THEN 0 WHEN 'stalking' THEN 0 WHEN 'creature_faction_points' THEN 30 ELSE IF(t.name IN ('creature_health', 'creature_action', 'creature_mind', 'creature_constitution', 'creature_focus', 'creature_quickness', 'creature_stamina', 'creature_strength', 'creature_willpower'), 3000, a.value) END, a.`order`
    FROM non_persistent_npc_attributes a INNER JOIN attributes t ON (t.id = a.attribute_id)
   WHERE a.npc_id = 12109 AND NOT EXISTS (SELECT 1 FROM non_persistent_npc_attributes b WHERE b.npc_id = 14106);
INSERT IGNORE INTO non_persistent_npcs (id, family, species_id, loot_group_id, type, stf_variable_id, stf_file_id, level, faction, posture, moodID, state, scale)
  SELECT 14107, family, species_id, loot_group_id, 'object/mobile/shared_dressed_noble_human_male_03.iff', stf_variable_id, stf_file_id, 1, faction, posture, moodID, state, scale FROM non_persistent_npcs WHERE id = 12109;
INSERT INTO non_persistent_npc_attributes (npc_id, attribute_id, value, `order`)
  SELECT 14107, a.attribute_id, CASE t.name WHEN 'creature_ham_min' THEN 3000 WHEN 'creature_ham_max' THEN 3000 WHEN 'creature_is_aggressive' THEN 0 WHEN 'creature_is_roaming' THEN 0 WHEN 'stalking' THEN 0 WHEN 'creature_faction_points' THEN 30 ELSE IF(t.name IN ('creature_health', 'creature_action', 'creature_mind', 'creature_constitution', 'creature_focus', 'creature_quickness', 'creature_stamina', 'creature_strength', 'creature_willpower'), 3000, a.value) END, a.`order`
    FROM non_persistent_npc_attributes a INNER JOIN attributes t ON (t.id = a.attribute_id)
   WHERE a.npc_id = 12109 AND NOT EXISTS (SELECT 1 FROM non_persistent_npc_attributes b WHERE b.npc_id = 14107);
INSERT IGNORE INTO non_persistent_npcs (id, family, species_id, loot_group_id, type, stf_variable_id, stf_file_id, level, faction, posture, moodID, state, scale)
  SELECT 14108, family, species_id, loot_group_id, 'object/mobile/shared_dressed_diplomat_zabrak_male_01.iff', stf_variable_id, stf_file_id, 1, faction, posture, moodID, state, scale FROM non_persistent_npcs WHERE id = 12109;
INSERT INTO non_persistent_npc_attributes (npc_id, attribute_id, value, `order`)
  SELECT 14108, a.attribute_id, CASE t.name WHEN 'creature_ham_min' THEN 3000 WHEN 'creature_ham_max' THEN 3000 WHEN 'creature_is_aggressive' THEN 0 WHEN 'creature_is_roaming' THEN 0 WHEN 'stalking' THEN 0 WHEN 'creature_faction_points' THEN 30 ELSE IF(t.name IN ('creature_health', 'creature_action', 'creature_mind', 'creature_constitution', 'creature_focus', 'creature_quickness', 'creature_stamina', 'creature_strength', 'creature_willpower'), 3000, a.value) END, a.`order`
    FROM non_persistent_npc_attributes a INNER JOIN attributes t ON (t.id = a.attribute_id)
   WHERE a.npc_id = 12109 AND NOT EXISTS (SELECT 1 FROM non_persistent_npc_attributes b WHERE b.npc_id = 14108);
INSERT IGNORE INTO non_persistent_npcs (id, family, species_id, loot_group_id, type, stf_variable_id, stf_file_id, level, faction, posture, moodID, state, scale)
  SELECT 14109, family, species_id, loot_group_id, 'object/mobile/shared_dressed_commoner_naboo_human_male_07.iff', stf_variable_id, stf_file_id, 5, faction, posture, moodID, state, scale FROM non_persistent_npcs WHERE id = 7612;
INSERT INTO non_persistent_npc_attributes (npc_id, attribute_id, value, `order`)
  SELECT 14109, a.attribute_id, CASE t.name WHEN 'creature_ham_min' THEN 280 WHEN 'creature_ham_max' THEN 320 WHEN 'creature_is_aggressive' THEN 0 WHEN 'creature_is_roaming' THEN 0 WHEN 'stalking' THEN 0 WHEN 'creature_faction_points' THEN 3 ELSE IF(t.name IN ('creature_health', 'creature_action', 'creature_mind', 'creature_constitution', 'creature_focus', 'creature_quickness', 'creature_stamina', 'creature_strength', 'creature_willpower'), 300, a.value) END, a.`order`
    FROM non_persistent_npc_attributes a INNER JOIN attributes t ON (t.id = a.attribute_id)
   WHERE a.npc_id = 7612 AND NOT EXISTS (SELECT 1 FROM non_persistent_npc_attributes b WHERE b.npc_id = 14109);
INSERT IGNORE INTO non_persistent_npcs (id, family, species_id, loot_group_id, type, stf_variable_id, stf_file_id, level, faction, posture, moodID, state, scale)
  SELECT 14110, family, species_id, loot_group_id, 'object/mobile/shared_dressed_criminal_slicer_human_male_01.iff', stf_variable_id, stf_file_id, 1, faction, posture, moodID, state, scale FROM non_persistent_npcs WHERE id = 12109;
INSERT INTO non_persistent_npc_attributes (npc_id, attribute_id, value, `order`)
  SELECT 14110, a.attribute_id, CASE t.name WHEN 'creature_ham_min' THEN 3000 WHEN 'creature_ham_max' THEN 3000 WHEN 'creature_is_aggressive' THEN 0 WHEN 'creature_is_roaming' THEN 0 WHEN 'stalking' THEN 0 WHEN 'creature_faction_points' THEN 30 ELSE IF(t.name IN ('creature_health', 'creature_action', 'creature_mind', 'creature_constitution', 'creature_focus', 'creature_quickness', 'creature_stamina', 'creature_strength', 'creature_willpower'), 3000, a.value) END, a.`order`
    FROM non_persistent_npc_attributes a INNER JOIN attributes t ON (t.id = a.attribute_id)
   WHERE a.npc_id = 12109 AND NOT EXISTS (SELECT 1 FROM non_persistent_npc_attributes b WHERE b.npc_id = 14110);
INSERT IGNORE INTO non_persistent_npcs (id, family, species_id, loot_group_id, type, stf_variable_id, stf_file_id, level, faction, posture, moodID, state, scale)
  SELECT 14111, family, species_id, loot_group_id, 'object/mobile/shared_dressed_criminal_smuggler_human_male_01.iff', stf_variable_id, stf_file_id, 4, faction, posture, moodID, state, scale FROM non_persistent_npcs WHERE id = 7039;
INSERT INTO non_persistent_npc_attributes (npc_id, attribute_id, value, `order`)
  SELECT 14111, a.attribute_id, CASE t.name WHEN 'creature_ham_min' THEN 185 WHEN 'creature_ham_max' THEN 195 WHEN 'creature_is_aggressive' THEN 0 WHEN 'creature_is_roaming' THEN 0 WHEN 'stalking' THEN 0 WHEN 'creature_faction_points' THEN 1 ELSE IF(t.name IN ('creature_health', 'creature_action', 'creature_mind', 'creature_constitution', 'creature_focus', 'creature_quickness', 'creature_stamina', 'creature_strength', 'creature_willpower'), 190, a.value) END, a.`order`
    FROM non_persistent_npc_attributes a INNER JOIN attributes t ON (t.id = a.attribute_id)
   WHERE a.npc_id = 7039 AND NOT EXISTS (SELECT 1 FROM non_persistent_npc_attributes b WHERE b.npc_id = 14111);
INSERT IGNORE INTO non_persistent_npcs (id, family, species_id, loot_group_id, type, stf_variable_id, stf_file_id, level, faction, posture, moodID, state, scale)
  SELECT 14112, family, species_id, loot_group_id, 'object/mobile/shared_dressed_noble_human_female_02.iff', stf_variable_id, stf_file_id, 4, faction, posture, moodID, state, scale FROM non_persistent_npcs WHERE id = 7039;
INSERT INTO non_persistent_npc_attributes (npc_id, attribute_id, value, `order`)
  SELECT 14112, a.attribute_id, CASE t.name WHEN 'creature_ham_min' THEN 175 WHEN 'creature_ham_max' THEN 185 WHEN 'creature_is_aggressive' THEN 0 WHEN 'creature_is_roaming' THEN 0 WHEN 'stalking' THEN 0 WHEN 'creature_faction_points' THEN 1 ELSE IF(t.name IN ('creature_health', 'creature_action', 'creature_mind', 'creature_constitution', 'creature_focus', 'creature_quickness', 'creature_stamina', 'creature_strength', 'creature_willpower'), 180, a.value) END, a.`order`
    FROM non_persistent_npc_attributes a INNER JOIN attributes t ON (t.id = a.attribute_id)
   WHERE a.npc_id = 7039 AND NOT EXISTS (SELECT 1 FROM non_persistent_npc_attributes b WHERE b.npc_id = 14112);
INSERT IGNORE INTO non_persistent_npcs (id, family, species_id, loot_group_id, type, stf_variable_id, stf_file_id, level, faction, posture, moodID, state, scale)
  SELECT 14113, family, species_id, loot_group_id, 'object/mobile/shared_dressed_noble_old_human_male_02.iff', stf_variable_id, stf_file_id, 4, faction, posture, moodID, state, scale FROM non_persistent_npcs WHERE id = 7039;
INSERT INTO non_persistent_npc_attributes (npc_id, attribute_id, value, `order`)
  SELECT 14113, a.attribute_id, CASE t.name WHEN 'creature_ham_min' THEN 195 WHEN 'creature_ham_max' THEN 205 WHEN 'creature_is_aggressive' THEN 0 WHEN 'creature_is_roaming' THEN 0 WHEN 'stalking' THEN 0 WHEN 'creature_faction_points' THEN 2 ELSE IF(t.name IN ('creature_health', 'creature_action', 'creature_mind', 'creature_constitution', 'creature_focus', 'creature_quickness', 'creature_stamina', 'creature_strength', 'creature_willpower'), 200, a.value) END, a.`order`
    FROM non_persistent_npc_attributes a INNER JOIN attributes t ON (t.id = a.attribute_id)
   WHERE a.npc_id = 7039 AND NOT EXISTS (SELECT 1 FROM non_persistent_npc_attributes b WHERE b.npc_id = 14113);
INSERT IGNORE INTO non_persistent_npcs (id, family, species_id, loot_group_id, type, stf_variable_id, stf_file_id, level, faction, posture, moodID, state, scale)
  SELECT 14114, family, species_id, loot_group_id, 'object/mobile/shared_dressed_commoner_naboo_human_female_06.iff', stf_variable_id, stf_file_id, 1, faction, posture, moodID, state, scale FROM non_persistent_npcs WHERE id = 12109;
INSERT INTO non_persistent_npc_attributes (npc_id, attribute_id, value, `order`)
  SELECT 14114, a.attribute_id, CASE t.name WHEN 'creature_ham_min' THEN 3000 WHEN 'creature_ham_max' THEN 3000 WHEN 'creature_is_aggressive' THEN 0 WHEN 'creature_is_roaming' THEN 0 WHEN 'stalking' THEN 0 WHEN 'creature_faction_points' THEN 30 ELSE IF(t.name IN ('creature_health', 'creature_action', 'creature_mind', 'creature_constitution', 'creature_focus', 'creature_quickness', 'creature_stamina', 'creature_strength', 'creature_willpower'), 3000, a.value) END, a.`order`
    FROM non_persistent_npc_attributes a INNER JOIN attributes t ON (t.id = a.attribute_id)
   WHERE a.npc_id = 12109 AND NOT EXISTS (SELECT 1 FROM non_persistent_npc_attributes b WHERE b.npc_id = 14114);
INSERT IGNORE INTO non_persistent_npcs (id, family, species_id, loot_group_id, type, stf_variable_id, stf_file_id, level, faction, posture, moodID, state, scale)
  SELECT 14115, family, species_id, loot_group_id, 'object/mobile/shared_dressed_noble_human_male_01.iff', stf_variable_id, stf_file_id, 1, faction, posture, moodID, state, scale FROM non_persistent_npcs WHERE id = 12109;
INSERT INTO non_persistent_npc_attributes (npc_id, attribute_id, value, `order`)
  SELECT 14115, a.attribute_id, CASE t.name WHEN 'creature_ham_min' THEN 3000 WHEN 'creature_ham_max' THEN 3000 WHEN 'creature_is_aggressive' THEN 0 WHEN 'creature_is_roaming' THEN 0 WHEN 'stalking' THEN 0 WHEN 'creature_faction_points' THEN 30 ELSE IF(t.name IN ('creature_health', 'creature_action', 'creature_mind', 'creature_constitution', 'creature_focus', 'creature_quickness', 'creature_stamina', 'creature_strength', 'creature_willpower'), 3000, a.value) END, a.`order`
    FROM non_persistent_npc_attributes a INNER JOIN attributes t ON (t.id = a.attribute_id)
   WHERE a.npc_id = 12109 AND NOT EXISTS (SELECT 1 FROM non_persistent_npc_attributes b WHERE b.npc_id = 14115);
INSERT IGNORE INTO non_persistent_npcs (id, family, species_id, loot_group_id, type, stf_variable_id, stf_file_id, level, faction, posture, moodID, state, scale)
  SELECT 14116, family, species_id, loot_group_id, 'object/mobile/shared_dressed_imperial_captain_m.iff', stf_variable_id, stf_file_id, 1, faction, posture, moodID, state, scale FROM non_persistent_npcs WHERE id = 12109;
INSERT INTO non_persistent_npc_attributes (npc_id, attribute_id, value, `order`)
  SELECT 14116, a.attribute_id, CASE t.name WHEN 'creature_ham_min' THEN 3000 WHEN 'creature_ham_max' THEN 3000 WHEN 'creature_is_aggressive' THEN 0 WHEN 'creature_is_roaming' THEN 0 WHEN 'stalking' THEN 0 WHEN 'creature_faction_points' THEN 30 ELSE IF(t.name IN ('creature_health', 'creature_action', 'creature_mind', 'creature_constitution', 'creature_focus', 'creature_quickness', 'creature_stamina', 'creature_strength', 'creature_willpower'), 3000, a.value) END, a.`order`
    FROM non_persistent_npc_attributes a INNER JOIN attributes t ON (t.id = a.attribute_id)
   WHERE a.npc_id = 12109 AND NOT EXISTS (SELECT 1 FROM non_persistent_npc_attributes b WHERE b.npc_id = 14116);
INSERT IGNORE INTO non_persistent_npcs (id, family, species_id, loot_group_id, type, stf_variable_id, stf_file_id, level, faction, posture, moodID, state, scale)
  SELECT 14117, family, species_id, loot_group_id, 'object/mobile/shared_dressed_criminal_thug_human_male_01.iff', 'thug', stf_file_id, 5, faction, posture, moodID, state, scale FROM non_persistent_npcs WHERE id = 7612;
INSERT INTO non_persistent_npc_attributes (npc_id, attribute_id, value, `order`)
  SELECT 14117, a.attribute_id, CASE t.name WHEN 'creature_ham_min' THEN 270 WHEN 'creature_ham_max' THEN 280 WHEN 'creature_is_aggressive' THEN 0 WHEN 'creature_is_roaming' THEN 0 WHEN 'stalking' THEN 0 WHEN 'creature_faction_points' THEN 2 ELSE IF(t.name IN ('creature_health', 'creature_action', 'creature_mind', 'creature_constitution', 'creature_focus', 'creature_quickness', 'creature_stamina', 'creature_strength', 'creature_willpower'), 275, a.value) END, a.`order`
    FROM non_persistent_npc_attributes a INNER JOIN attributes t ON (t.id = a.attribute_id)
   WHERE a.npc_id = 7612 AND NOT EXISTS (SELECT 1 FROM non_persistent_npc_attributes b WHERE b.npc_id = 14117);
INSERT IGNORE INTO non_persistent_npcs (id, family, species_id, loot_group_id, type, stf_variable_id, stf_file_id, level, faction, posture, moodID, state, scale)
  SELECT 14118, family, species_id, loot_group_id, 'object/mobile/shared_dressed_imperial_officer_m_2.iff', stf_variable_id, stf_file_id, 1, faction, posture, moodID, state, scale FROM non_persistent_npcs WHERE id = 12109;
INSERT INTO non_persistent_npc_attributes (npc_id, attribute_id, value, `order`)
  SELECT 14118, a.attribute_id, CASE t.name WHEN 'creature_ham_min' THEN 3000 WHEN 'creature_ham_max' THEN 3000 WHEN 'creature_is_aggressive' THEN 0 WHEN 'creature_is_roaming' THEN 0 WHEN 'stalking' THEN 0 WHEN 'creature_faction_points' THEN 30 ELSE IF(t.name IN ('creature_health', 'creature_action', 'creature_mind', 'creature_constitution', 'creature_focus', 'creature_quickness', 'creature_stamina', 'creature_strength', 'creature_willpower'), 3000, a.value) END, a.`order`
    FROM non_persistent_npc_attributes a INNER JOIN attributes t ON (t.id = a.attribute_id)
   WHERE a.npc_id = 12109 AND NOT EXISTS (SELECT 1 FROM non_persistent_npc_attributes b WHERE b.npc_id = 14118);
INSERT IGNORE INTO non_persistent_npcs (id, family, species_id, loot_group_id, type, stf_variable_id, stf_file_id, level, faction, posture, moodID, state, scale)
  SELECT 14119, family, species_id, loot_group_id, type, stf_variable_id, stf_file_id, 34, faction, posture, moodID, state, scale FROM non_persistent_npcs WHERE id = 5608;
INSERT INTO non_persistent_npc_attributes (npc_id, attribute_id, value, `order`)
  SELECT 14119, a.attribute_id, CASE t.name WHEN 'creature_ham_min' THEN 9000 WHEN 'creature_ham_max' THEN 10000 WHEN 'creature_is_aggressive' THEN 0 WHEN 'creature_is_roaming' THEN 0 WHEN 'stalking' THEN 0 WHEN 'creature_faction_points' THEN 100 ELSE IF(t.name IN ('creature_health', 'creature_action', 'creature_mind', 'creature_constitution', 'creature_focus', 'creature_quickness', 'creature_stamina', 'creature_strength', 'creature_willpower'), 9500, a.value) END, a.`order`
    FROM non_persistent_npc_attributes a INNER JOIN attributes t ON (t.id = a.attribute_id)
   WHERE a.npc_id = 5608 AND NOT EXISTS (SELECT 1 FROM non_persistent_npc_attributes b WHERE b.npc_id = 14119);
INSERT IGNORE INTO non_persistent_npcs (id, family, species_id, loot_group_id, type, stf_variable_id, stf_file_id, level, faction, posture, moodID, state, scale)
  SELECT 14120, family, species_id, loot_group_id, 'object/mobile/shared_dressed_criminal_thug_human_female_01.iff', stf_variable_id, stf_file_id, 5, faction, posture, moodID, state, scale FROM non_persistent_npcs WHERE id = 7612;
INSERT INTO non_persistent_npc_attributes (npc_id, attribute_id, value, `order`)
  SELECT 14120, a.attribute_id, CASE t.name WHEN 'creature_ham_min' THEN 295 WHEN 'creature_ham_max' THEN 305 WHEN 'creature_is_aggressive' THEN 0 WHEN 'creature_is_roaming' THEN 0 WHEN 'stalking' THEN 0 WHEN 'creature_faction_points' THEN 3 ELSE IF(t.name IN ('creature_health', 'creature_action', 'creature_mind', 'creature_constitution', 'creature_focus', 'creature_quickness', 'creature_stamina', 'creature_strength', 'creature_willpower'), 300, a.value) END, a.`order`
    FROM non_persistent_npc_attributes a INNER JOIN attributes t ON (t.id = a.attribute_id)
   WHERE a.npc_id = 7612 AND NOT EXISTS (SELECT 1 FROM non_persistent_npc_attributes b WHERE b.npc_id = 14120);
INSERT IGNORE INTO non_persistent_npcs (id, family, species_id, loot_group_id, type, stf_variable_id, stf_file_id, level, faction, posture, moodID, state, scale)
  SELECT 14121, family, species_id, loot_group_id, 'object/mobile/shared_dressed_rebel_commando_human_male_01.iff', 'rebel_commando', stf_file_id, 28, faction, posture, moodID, state, scale FROM non_persistent_npcs WHERE id = 12247;
INSERT INTO non_persistent_npc_attributes (npc_id, attribute_id, value, `order`)
  SELECT 14121, a.attribute_id, CASE t.name WHEN 'creature_ham_min' THEN 8400 WHEN 'creature_ham_max' THEN 8600 WHEN 'creature_is_aggressive' THEN 0 WHEN 'creature_is_roaming' THEN 0 WHEN 'stalking' THEN 0 WHEN 'creature_faction_points' THEN 86 ELSE IF(t.name IN ('creature_health', 'creature_action', 'creature_mind', 'creature_constitution', 'creature_focus', 'creature_quickness', 'creature_stamina', 'creature_strength', 'creature_willpower'), 8500, a.value) END, a.`order`
    FROM non_persistent_npc_attributes a INNER JOIN attributes t ON (t.id = a.attribute_id)
   WHERE a.npc_id = 12247 AND NOT EXISTS (SELECT 1 FROM non_persistent_npc_attributes b WHERE b.npc_id = 14121);
INSERT IGNORE INTO non_persistent_npcs (id, family, species_id, loot_group_id, type, stf_variable_id, stf_file_id, level, faction, posture, moodID, state, scale)
  SELECT 14122, family, species_id, loot_group_id, 'object/mobile/shared_dressed_rebel_trooper_human_male_01.iff', 'rebel_corporal', stf_file_id, 12, faction, posture, moodID, state, scale FROM non_persistent_npcs WHERE id = 12249;
INSERT INTO non_persistent_npc_attributes (npc_id, attribute_id, value, `order`)
  SELECT 14122, a.attribute_id, CASE t.name WHEN 'creature_ham_min' THEN 2450 WHEN 'creature_ham_max' THEN 2600 WHEN 'creature_is_aggressive' THEN 0 WHEN 'creature_is_roaming' THEN 0 WHEN 'stalking' THEN 0 WHEN 'creature_faction_points' THEN 26 ELSE IF(t.name IN ('creature_health', 'creature_action', 'creature_mind', 'creature_constitution', 'creature_focus', 'creature_quickness', 'creature_stamina', 'creature_strength', 'creature_willpower'), 2525, a.value) END, a.`order`
    FROM non_persistent_npc_attributes a INNER JOIN attributes t ON (t.id = a.attribute_id)
   WHERE a.npc_id = 12249 AND NOT EXISTS (SELECT 1 FROM non_persistent_npc_attributes b WHERE b.npc_id = 14122);
INSERT IGNORE INTO non_persistent_npcs (id, family, species_id, loot_group_id, type, stf_variable_id, stf_file_id, level, faction, posture, moodID, state, scale)
  SELECT 14123, family, species_id, loot_group_id, 'object/mobile/shared_dressed_criminal_thug_rodian_male_01.iff', 'thug', stf_file_id, 16, faction, posture, moodID, state, scale FROM non_persistent_npcs WHERE id = 11025;
INSERT INTO non_persistent_npc_attributes (npc_id, attribute_id, value, `order`)
  SELECT 14123, a.attribute_id, CASE t.name WHEN 'creature_ham_min' THEN 4200 WHEN 'creature_ham_max' THEN 4500 WHEN 'creature_is_aggressive' THEN 0 WHEN 'creature_is_roaming' THEN 0 WHEN 'stalking' THEN 0 WHEN 'creature_faction_points' THEN 45 ELSE IF(t.name IN ('creature_health', 'creature_action', 'creature_mind', 'creature_constitution', 'creature_focus', 'creature_quickness', 'creature_stamina', 'creature_strength', 'creature_willpower'), 4350, a.value) END, a.`order`
    FROM non_persistent_npc_attributes a INNER JOIN attributes t ON (t.id = a.attribute_id)
   WHERE a.npc_id = 11025 AND NOT EXISTS (SELECT 1 FROM non_persistent_npc_attributes b WHERE b.npc_id = 14123);
INSERT IGNORE INTO non_persistent_npcs (id, family, species_id, loot_group_id, type, stf_variable_id, stf_file_id, level, faction, posture, moodID, state, scale)
  SELECT 14124, family, species_id, loot_group_id, 'object/mobile/shared_dressed_criminal_thug_human_male_02.iff', 'thug', stf_file_id, 5, faction, posture, moodID, state, scale FROM non_persistent_npcs WHERE id = 7612;
INSERT INTO non_persistent_npc_attributes (npc_id, attribute_id, value, `order`)
  SELECT 14124, a.attribute_id, CASE t.name WHEN 'creature_ham_min' THEN 250 WHEN 'creature_ham_max' THEN 350 WHEN 'creature_is_aggressive' THEN 0 WHEN 'creature_is_roaming' THEN 0 WHEN 'stalking' THEN 0 WHEN 'creature_faction_points' THEN 3 ELSE IF(t.name IN ('creature_health', 'creature_action', 'creature_mind', 'creature_constitution', 'creature_focus', 'creature_quickness', 'creature_stamina', 'creature_strength', 'creature_willpower'), 300, a.value) END, a.`order`
    FROM non_persistent_npc_attributes a INNER JOIN attributes t ON (t.id = a.attribute_id)
   WHERE a.npc_id = 7612 AND NOT EXISTS (SELECT 1 FROM non_persistent_npc_attributes b WHERE b.npc_id = 14124);
INSERT IGNORE INTO non_persistent_npcs (id, family, species_id, loot_group_id, type, stf_variable_id, stf_file_id, level, faction, posture, moodID, state, scale)
  SELECT 14125, family, species_id, loot_group_id, 'object/mobile/shared_dressed_criminal_thug_rodian_male_01.iff', 'thug', stf_file_id, 12, faction, posture, moodID, state, scale FROM non_persistent_npcs WHERE id = 7046;
INSERT INTO non_persistent_npc_attributes (npc_id, attribute_id, value, `order`)
  SELECT 14125, a.attribute_id, CASE t.name WHEN 'creature_ham_min' THEN 1450 WHEN 'creature_ham_max' THEN 1550 WHEN 'creature_is_aggressive' THEN 0 WHEN 'creature_is_roaming' THEN 0 WHEN 'stalking' THEN 0 WHEN 'creature_faction_points' THEN 15 ELSE IF(t.name IN ('creature_health', 'creature_action', 'creature_mind', 'creature_constitution', 'creature_focus', 'creature_quickness', 'creature_stamina', 'creature_strength', 'creature_willpower'), 1500, a.value) END, a.`order`
    FROM non_persistent_npc_attributes a INNER JOIN attributes t ON (t.id = a.attribute_id)
   WHERE a.npc_id = 7046 AND NOT EXISTS (SELECT 1 FROM non_persistent_npc_attributes b WHERE b.npc_id = 14125);
INSERT IGNORE INTO non_persistent_npcs (id, family, species_id, loot_group_id, type, stf_variable_id, stf_file_id, level, faction, posture, moodID, state, scale)
  SELECT 14126, family, species_id, loot_group_id, 'object/mobile/shared_dressed_borvos_thug.iff', 'borvos_thug', stf_file_id, 5, faction, posture, moodID, state, scale FROM non_persistent_npcs WHERE id = 7612;
INSERT INTO non_persistent_npc_attributes (npc_id, attribute_id, value, `order`)
  SELECT 14126, a.attribute_id, CASE t.name WHEN 'creature_ham_min' THEN 270 WHEN 'creature_ham_max' THEN 350 WHEN 'creature_is_aggressive' THEN 0 WHEN 'creature_is_roaming' THEN 0 WHEN 'stalking' THEN 0 WHEN 'creature_faction_points' THEN 3 ELSE IF(t.name IN ('creature_health', 'creature_action', 'creature_mind', 'creature_constitution', 'creature_focus', 'creature_quickness', 'creature_stamina', 'creature_strength', 'creature_willpower'), 310, a.value) END, a.`order`
    FROM non_persistent_npc_attributes a INNER JOIN attributes t ON (t.id = a.attribute_id)
   WHERE a.npc_id = 7612 AND NOT EXISTS (SELECT 1 FROM non_persistent_npc_attributes b WHERE b.npc_id = 14126);
INSERT IGNORE INTO non_persistent_npcs (id, family, species_id, loot_group_id, type, stf_variable_id, stf_file_id, level, faction, posture, moodID, state, scale)
  SELECT 14127, family, species_id, loot_group_id, 'object/mobile/shared_dressed_noble_fat_twilek_male_02.iff', stf_variable_id, stf_file_id, 5, faction, posture, moodID, state, scale FROM non_persistent_npcs WHERE id = 7612;
INSERT INTO non_persistent_npc_attributes (npc_id, attribute_id, value, `order`)
  SELECT 14127, a.attribute_id, CASE t.name WHEN 'creature_ham_min' THEN 300 WHEN 'creature_ham_max' THEN 350 WHEN 'creature_is_aggressive' THEN 0 WHEN 'creature_is_roaming' THEN 0 WHEN 'stalking' THEN 0 WHEN 'creature_faction_points' THEN 3 ELSE IF(t.name IN ('creature_health', 'creature_action', 'creature_mind', 'creature_constitution', 'creature_focus', 'creature_quickness', 'creature_stamina', 'creature_strength', 'creature_willpower'), 325, a.value) END, a.`order`
    FROM non_persistent_npc_attributes a INNER JOIN attributes t ON (t.id = a.attribute_id)
   WHERE a.npc_id = 7612 AND NOT EXISTS (SELECT 1 FROM non_persistent_npc_attributes b WHERE b.npc_id = 14127);
INSERT IGNORE INTO non_persistent_npcs (id, family, species_id, loot_group_id, type, stf_variable_id, stf_file_id, level, faction, posture, moodID, state, scale)
  SELECT 14128, family, species_id, loot_group_id, 'object/mobile/shared_dressed_borvos_mercenary.iff', 'borvos_mercenary', stf_file_id, 11, faction, posture, moodID, state, scale FROM non_persistent_npcs WHERE id = 7046;
INSERT INTO non_persistent_npc_attributes (npc_id, attribute_id, value, `order`)
  SELECT 14128, a.attribute_id, CASE t.name WHEN 'creature_ham_min' THEN 1050 WHEN 'creature_ham_max' THEN 1150 WHEN 'creature_is_aggressive' THEN 0 WHEN 'creature_is_roaming' THEN 0 WHEN 'stalking' THEN 0 WHEN 'creature_faction_points' THEN 11 ELSE IF(t.name IN ('creature_health', 'creature_action', 'creature_mind', 'creature_constitution', 'creature_focus', 'creature_quickness', 'creature_stamina', 'creature_strength', 'creature_willpower'), 1100, a.value) END, a.`order`
    FROM non_persistent_npc_attributes a INNER JOIN attributes t ON (t.id = a.attribute_id)
   WHERE a.npc_id = 7046 AND NOT EXISTS (SELECT 1 FROM non_persistent_npc_attributes b WHERE b.npc_id = 14128);
INSERT IGNORE INTO non_persistent_npcs (id, family, species_id, loot_group_id, type, stf_variable_id, stf_file_id, level, faction, posture, moodID, state, scale)
  SELECT 14129, family, species_id, loot_group_id, 'object/mobile/shared_dressed_criminal_thug_human_male_01.iff', stf_variable_id, stf_file_id, 1, faction, posture, moodID, state, scale FROM non_persistent_npcs WHERE id = 12109;
INSERT INTO non_persistent_npc_attributes (npc_id, attribute_id, value, `order`)
  SELECT 14129, a.attribute_id, CASE t.name WHEN 'creature_ham_min' THEN 3000 WHEN 'creature_ham_max' THEN 3000 WHEN 'creature_is_aggressive' THEN 0 WHEN 'creature_is_roaming' THEN 0 WHEN 'stalking' THEN 0 WHEN 'creature_faction_points' THEN 30 ELSE IF(t.name IN ('creature_health', 'creature_action', 'creature_mind', 'creature_constitution', 'creature_focus', 'creature_quickness', 'creature_stamina', 'creature_strength', 'creature_willpower'), 3000, a.value) END, a.`order`
    FROM non_persistent_npc_attributes a INNER JOIN attributes t ON (t.id = a.attribute_id)
   WHERE a.npc_id = 12109 AND NOT EXISTS (SELECT 1 FROM non_persistent_npc_attributes b WHERE b.npc_id = 14129);
INSERT IGNORE INTO non_persistent_npcs (id, family, species_id, loot_group_id, type, stf_variable_id, stf_file_id, level, faction, posture, moodID, state, scale)
  SELECT 14130, family, species_id, loot_group_id, 'object/mobile/shared_dressed_rsf_security_officer.iff', 'rsf_security_officer', stf_file_id, 12, faction, posture, moodID, state, scale FROM non_persistent_npcs WHERE id = 12105;
INSERT INTO non_persistent_npc_attributes (npc_id, attribute_id, value, `order`)
  SELECT 14130, a.attribute_id, CASE t.name WHEN 'creature_ham_min' THEN 1100 WHEN 'creature_ham_max' THEN 1250 WHEN 'creature_is_aggressive' THEN 0 WHEN 'creature_is_roaming' THEN 0 WHEN 'stalking' THEN 0 WHEN 'creature_faction_points' THEN 12 ELSE IF(t.name IN ('creature_health', 'creature_action', 'creature_mind', 'creature_constitution', 'creature_focus', 'creature_quickness', 'creature_stamina', 'creature_strength', 'creature_willpower'), 1175, a.value) END, a.`order`
    FROM non_persistent_npc_attributes a INNER JOIN attributes t ON (t.id = a.attribute_id)
   WHERE a.npc_id = 12105 AND NOT EXISTS (SELECT 1 FROM non_persistent_npc_attributes b WHERE b.npc_id = 14130);
INSERT IGNORE INTO non_persistent_npcs (id, family, species_id, loot_group_id, type, stf_variable_id, stf_file_id, level, faction, posture, moodID, state, scale)
  SELECT 14131, family, species_id, loot_group_id, 'object/mobile/shared_dressed_noble_naboo_twilek_female_01.iff', stf_variable_id, stf_file_id, 1, faction, posture, moodID, state, scale FROM non_persistent_npcs WHERE id = 12109;
INSERT INTO non_persistent_npc_attributes (npc_id, attribute_id, value, `order`)
  SELECT 14131, a.attribute_id, CASE t.name WHEN 'creature_ham_min' THEN 3000 WHEN 'creature_ham_max' THEN 3000 WHEN 'creature_is_aggressive' THEN 0 WHEN 'creature_is_roaming' THEN 0 WHEN 'stalking' THEN 0 WHEN 'creature_faction_points' THEN 30 ELSE IF(t.name IN ('creature_health', 'creature_action', 'creature_mind', 'creature_constitution', 'creature_focus', 'creature_quickness', 'creature_stamina', 'creature_strength', 'creature_willpower'), 3000, a.value) END, a.`order`
    FROM non_persistent_npc_attributes a INNER JOIN attributes t ON (t.id = a.attribute_id)
   WHERE a.npc_id = 12109 AND NOT EXISTS (SELECT 1 FROM non_persistent_npc_attributes b WHERE b.npc_id = 14131);
INSERT IGNORE INTO non_persistent_npcs (id, family, species_id, loot_group_id, type, stf_variable_id, stf_file_id, level, faction, posture, moodID, state, scale)
  SELECT 14132, family, species_id, loot_group_id, 'object/mobile/shared_dressed_criminal_thug_human_male_01.iff', stf_variable_id, stf_file_id, 6, faction, posture, moodID, state, scale FROM non_persistent_npcs WHERE id = 7612;
INSERT INTO non_persistent_npc_attributes (npc_id, attribute_id, value, `order`)
  SELECT 14132, a.attribute_id, CASE t.name WHEN 'creature_ham_min' THEN 325 WHEN 'creature_ham_max' THEN 335 WHEN 'creature_is_aggressive' THEN 0 WHEN 'creature_is_roaming' THEN 0 WHEN 'stalking' THEN 0 WHEN 'creature_faction_points' THEN 3 ELSE IF(t.name IN ('creature_health', 'creature_action', 'creature_mind', 'creature_constitution', 'creature_focus', 'creature_quickness', 'creature_stamina', 'creature_strength', 'creature_willpower'), 330, a.value) END, a.`order`
    FROM non_persistent_npc_attributes a INNER JOIN attributes t ON (t.id = a.attribute_id)
   WHERE a.npc_id = 7612 AND NOT EXISTS (SELECT 1 FROM non_persistent_npc_attributes b WHERE b.npc_id = 14132);
INSERT IGNORE INTO non_persistent_npcs (id, family, species_id, loot_group_id, type, stf_variable_id, stf_file_id, level, faction, posture, moodID, state, scale)
  SELECT 14133, family, species_id, loot_group_id, 'object/mobile/shared_dressed_diplomat_human_male_02.iff', stf_variable_id, stf_file_id, 1, faction, posture, moodID, state, scale FROM non_persistent_npcs WHERE id = 12109;
INSERT INTO non_persistent_npc_attributes (npc_id, attribute_id, value, `order`)
  SELECT 14133, a.attribute_id, CASE t.name WHEN 'creature_ham_min' THEN 3000 WHEN 'creature_ham_max' THEN 3000 WHEN 'creature_is_aggressive' THEN 0 WHEN 'creature_is_roaming' THEN 0 WHEN 'stalking' THEN 0 WHEN 'creature_faction_points' THEN 30 ELSE IF(t.name IN ('creature_health', 'creature_action', 'creature_mind', 'creature_constitution', 'creature_focus', 'creature_quickness', 'creature_stamina', 'creature_strength', 'creature_willpower'), 3000, a.value) END, a.`order`
    FROM non_persistent_npc_attributes a INNER JOIN attributes t ON (t.id = a.attribute_id)
   WHERE a.npc_id = 12109 AND NOT EXISTS (SELECT 1 FROM non_persistent_npc_attributes b WHERE b.npc_id = 14133);
INSERT IGNORE INTO non_persistent_npcs (id, family, species_id, loot_group_id, type, stf_variable_id, stf_file_id, level, faction, posture, moodID, state, scale)
  SELECT 14134, family, species_id, loot_group_id, 'object/mobile/shared_dressed_rebel_general_human_female_01.iff', 'rebel_general', stf_file_id, 14, faction, posture, moodID, state, scale FROM non_persistent_npcs WHERE id = 12249;
INSERT INTO non_persistent_npc_attributes (npc_id, attribute_id, value, `order`)
  SELECT 14134, a.attribute_id, CASE t.name WHEN 'creature_ham_min' THEN 2550 WHEN 'creature_ham_max' THEN 2650 WHEN 'creature_is_aggressive' THEN 0 WHEN 'creature_is_roaming' THEN 0 WHEN 'stalking' THEN 0 WHEN 'creature_faction_points' THEN 26 ELSE IF(t.name IN ('creature_health', 'creature_action', 'creature_mind', 'creature_constitution', 'creature_focus', 'creature_quickness', 'creature_stamina', 'creature_strength', 'creature_willpower'), 2600, a.value) END, a.`order`
    FROM non_persistent_npc_attributes a INNER JOIN attributes t ON (t.id = a.attribute_id)
   WHERE a.npc_id = 12249 AND NOT EXISTS (SELECT 1 FROM non_persistent_npc_attributes b WHERE b.npc_id = 14134);
INSERT IGNORE INTO non_persistent_npcs (id, family, species_id, loot_group_id, type, stf_variable_id, stf_file_id, level, faction, posture, moodID, state, scale)
  SELECT 14135, family, species_id, loot_group_id, 'object/mobile/shared_dressed_commoner_tatooine_bith_male_03.iff', stf_variable_id, stf_file_id, 11, faction, posture, moodID, state, scale FROM non_persistent_npcs WHERE id = 7046;
INSERT INTO non_persistent_npc_attributes (npc_id, attribute_id, value, `order`)
  SELECT 14135, a.attribute_id, CASE t.name WHEN 'creature_ham_min' THEN 1150 WHEN 'creature_ham_max' THEN 1190 WHEN 'creature_is_aggressive' THEN 0 WHEN 'creature_is_roaming' THEN 0 WHEN 'stalking' THEN 0 WHEN 'creature_faction_points' THEN 11 ELSE IF(t.name IN ('creature_health', 'creature_action', 'creature_mind', 'creature_constitution', 'creature_focus', 'creature_quickness', 'creature_stamina', 'creature_strength', 'creature_willpower'), 1170, a.value) END, a.`order`
    FROM non_persistent_npc_attributes a INNER JOIN attributes t ON (t.id = a.attribute_id)
   WHERE a.npc_id = 7046 AND NOT EXISTS (SELECT 1 FROM non_persistent_npc_attributes b WHERE b.npc_id = 14135);
INSERT IGNORE INTO non_persistent_npcs (id, family, species_id, loot_group_id, type, stf_variable_id, stf_file_id, level, faction, posture, moodID, state, scale)
  SELECT 14136, family, species_id, loot_group_id, 'object/mobile/shared_mara_jade.iff', stf_variable_id, stf_file_id, 1, faction, posture, moodID, state, scale FROM non_persistent_npcs WHERE id = 12109;
INSERT INTO non_persistent_npc_attributes (npc_id, attribute_id, value, `order`)
  SELECT 14136, a.attribute_id, CASE t.name WHEN 'creature_ham_min' THEN 3000 WHEN 'creature_ham_max' THEN 3000 WHEN 'creature_is_aggressive' THEN 0 WHEN 'creature_is_roaming' THEN 0 WHEN 'stalking' THEN 0 WHEN 'creature_faction_points' THEN 30 ELSE IF(t.name IN ('creature_health', 'creature_action', 'creature_mind', 'creature_constitution', 'creature_focus', 'creature_quickness', 'creature_stamina', 'creature_strength', 'creature_willpower'), 3000, a.value) END, a.`order`
    FROM non_persistent_npc_attributes a INNER JOIN attributes t ON (t.id = a.attribute_id)
   WHERE a.npc_id = 12109 AND NOT EXISTS (SELECT 1 FROM non_persistent_npc_attributes b WHERE b.npc_id = 14136);
INSERT IGNORE INTO non_persistent_npcs (id, family, species_id, loot_group_id, type, stf_variable_id, stf_file_id, level, faction, posture, moodID, state, scale)
  SELECT 14137, family, species_id, loot_group_id, 'object/mobile/shared_dressed_commoner_naboo_human_female_02.iff', stf_variable_id, stf_file_id, 11, faction, posture, moodID, state, scale FROM non_persistent_npcs WHERE id = 7046;
INSERT INTO non_persistent_npc_attributes (npc_id, attribute_id, value, `order`)
  SELECT 14137, a.attribute_id, CASE t.name WHEN 'creature_ham_min' THEN 1210 WHEN 'creature_ham_max' THEN 1250 WHEN 'creature_is_aggressive' THEN 0 WHEN 'creature_is_roaming' THEN 0 WHEN 'stalking' THEN 0 WHEN 'creature_faction_points' THEN 12 ELSE IF(t.name IN ('creature_health', 'creature_action', 'creature_mind', 'creature_constitution', 'creature_focus', 'creature_quickness', 'creature_stamina', 'creature_strength', 'creature_willpower'), 1230, a.value) END, a.`order`
    FROM non_persistent_npc_attributes a INNER JOIN attributes t ON (t.id = a.attribute_id)
   WHERE a.npc_id = 7046 AND NOT EXISTS (SELECT 1 FROM non_persistent_npc_attributes b WHERE b.npc_id = 14137);
INSERT IGNORE INTO non_persistent_npcs (id, family, species_id, loot_group_id, type, stf_variable_id, stf_file_id, level, faction, posture, moodID, state, scale)
  SELECT 14138, family, species_id, loot_group_id, 'object/mobile/shared_dressed_criminal_smuggler_human_male_01.iff', stf_variable_id, stf_file_id, 1, faction, posture, moodID, state, scale FROM non_persistent_npcs WHERE id = 12109;
INSERT INTO non_persistent_npc_attributes (npc_id, attribute_id, value, `order`)
  SELECT 14138, a.attribute_id, CASE t.name WHEN 'creature_ham_min' THEN 3000 WHEN 'creature_ham_max' THEN 3000 WHEN 'creature_is_aggressive' THEN 0 WHEN 'creature_is_roaming' THEN 0 WHEN 'stalking' THEN 0 WHEN 'creature_faction_points' THEN 30 ELSE IF(t.name IN ('creature_health', 'creature_action', 'creature_mind', 'creature_constitution', 'creature_focus', 'creature_quickness', 'creature_stamina', 'creature_strength', 'creature_willpower'), 3000, a.value) END, a.`order`
    FROM non_persistent_npc_attributes a INNER JOIN attributes t ON (t.id = a.attribute_id)
   WHERE a.npc_id = 12109 AND NOT EXISTS (SELECT 1 FROM non_persistent_npc_attributes b WHERE b.npc_id = 14138);
INSERT IGNORE INTO non_persistent_npcs (id, family, species_id, loot_group_id, type, stf_variable_id, stf_file_id, level, faction, posture, moodID, state, scale)
  SELECT 14139, family, species_id, loot_group_id, 'object/mobile/shared_dressed_criminal_smuggler_human_male_01.iff', stf_variable_id, stf_file_id, 16, faction, posture, moodID, state, scale FROM non_persistent_npcs WHERE id = 11025;
INSERT INTO non_persistent_npc_attributes (npc_id, attribute_id, value, `order`)
  SELECT 14139, a.attribute_id, CASE t.name WHEN 'creature_ham_min' THEN 4400 WHEN 'creature_ham_max' THEN 4600 WHEN 'creature_is_aggressive' THEN 0 WHEN 'creature_is_roaming' THEN 0 WHEN 'stalking' THEN 0 WHEN 'creature_faction_points' THEN 46 ELSE IF(t.name IN ('creature_health', 'creature_action', 'creature_mind', 'creature_constitution', 'creature_focus', 'creature_quickness', 'creature_stamina', 'creature_strength', 'creature_willpower'), 4500, a.value) END, a.`order`
    FROM non_persistent_npc_attributes a INNER JOIN attributes t ON (t.id = a.attribute_id)
   WHERE a.npc_id = 11025 AND NOT EXISTS (SELECT 1 FROM non_persistent_npc_attributes b WHERE b.npc_id = 14139);
INSERT IGNORE INTO non_persistent_npcs (id, family, species_id, loot_group_id, type, stf_variable_id, stf_file_id, level, faction, posture, moodID, state, scale)
  SELECT 14140, family, species_id, loot_group_id, 'object/mobile/shared_dressed_criminal_assassin_human_male_01.iff', 'assassin', stf_file_id, 16, faction, posture, moodID, state, scale FROM non_persistent_npcs WHERE id = 11025;
INSERT INTO non_persistent_npc_attributes (npc_id, attribute_id, value, `order`)
  SELECT 14140, a.attribute_id, CASE t.name WHEN 'creature_ham_min' THEN 4000 WHEN 'creature_ham_max' THEN 4700 WHEN 'creature_is_aggressive' THEN 0 WHEN 'creature_is_roaming' THEN 0 WHEN 'stalking' THEN 0 WHEN 'creature_faction_points' THEN 47 ELSE IF(t.name IN ('creature_health', 'creature_action', 'creature_mind', 'creature_constitution', 'creature_focus', 'creature_quickness', 'creature_stamina', 'creature_strength', 'creature_willpower'), 4350, a.value) END, a.`order`
    FROM non_persistent_npc_attributes a INNER JOIN attributes t ON (t.id = a.attribute_id)
   WHERE a.npc_id = 11025 AND NOT EXISTS (SELECT 1 FROM non_persistent_npc_attributes b WHERE b.npc_id = 14140);
INSERT IGNORE INTO non_persistent_npcs (id, family, species_id, loot_group_id, type, stf_variable_id, stf_file_id, level, faction, posture, moodID, state, scale)
  SELECT 14141, family, species_id, loot_group_id, 'object/mobile/shared_dressed_commoner_old_human_male_02.iff', stf_variable_id, stf_file_id, 12, faction, posture, moodID, state, scale FROM non_persistent_npcs WHERE id = 7046;
INSERT INTO non_persistent_npc_attributes (npc_id, attribute_id, value, `order`)
  SELECT 14141, a.attribute_id, CASE t.name WHEN 'creature_ham_min' THEN 1380 WHEN 'creature_ham_max' THEN 1420 WHEN 'creature_is_aggressive' THEN 0 WHEN 'creature_is_roaming' THEN 0 WHEN 'stalking' THEN 0 WHEN 'creature_faction_points' THEN 14 ELSE IF(t.name IN ('creature_health', 'creature_action', 'creature_mind', 'creature_constitution', 'creature_focus', 'creature_quickness', 'creature_stamina', 'creature_strength', 'creature_willpower'), 1400, a.value) END, a.`order`
    FROM non_persistent_npc_attributes a INNER JOIN attributes t ON (t.id = a.attribute_id)
   WHERE a.npc_id = 7046 AND NOT EXISTS (SELECT 1 FROM non_persistent_npc_attributes b WHERE b.npc_id = 14141);

-- what the givers say: seven pages for each job, seven besides, then what is said for each job on going back to work, giving up and bringing the wrong thing
INSERT IGNORE INTO conversations (id, description) VALUES
  (321, 'the Emperor''s Retreat: the record keeper'),
  (322, 'the Emperor''s Retreat: Kaja Or''Zee'),
  (323, 'the Emperor''s Retreat: Loam Redge'),
  (324, 'the Emperor''s Retreat: Lord Hethrir'),
  (325, 'the Emperor''s Retreat: Captain Thrawn'),
  (326, 'the Emperor''s Retreat: Colonel Veers'),
  (327, 'the Emperor''s Retreat: the Emperor'),
  (328, 'the Emperor''s Retreat: Darth Vader');

INSERT IGNORE INTO conversation_options (id, customText, stf_file, stf_variable, event, pageLink) VALUES
  (12001, NULL, 'theme_park_imperial/kaja_orzee', 'player_1_1', 47, 2),
  (12002, NULL, 'theme_park_imperial/kaja_orzee', 'player_2_1', 0, 3),
  (12003, NULL, 'theme_park_imperial/kaja_orzee', 'player_3_1', 0, 4),
  (12004, NULL, 'theme_park_imperial/kaja_orzee', 'player_1_1', 47, 2),
  (12005, NULL, 'theme_park_imperial/kaja_orzee', 'player_2_1', 0, 3),
  (12006, NULL, 'theme_park_imperial/kaja_orzee', 'player_sorry', 0, 43),
  (12007, NULL, 'theme_park_imperial/kaja_orzee', 'player_reset', 48, 48),
  (12008, NULL, 'theme_park_imperial/kaja_orzee', 'player_1_2', 47, 9),
  (12009, NULL, 'theme_park_imperial/kaja_orzee', 'player_2_2', 0, 10),
  (12010, NULL, 'theme_park_imperial/kaja_orzee', 'player_3_2', 0, 11),
  (12011, NULL, 'theme_park_imperial/kaja_orzee', 'player_1_2', 47, 9),
  (12012, NULL, 'theme_park_imperial/kaja_orzee', 'player_2_2', 0, 10),
  (12013, NULL, 'theme_park_imperial/kaja_orzee', 'player_sorry', 0, 44),
  (12014, NULL, 'theme_park_imperial/kaja_orzee', 'player_reset', 48, 49),
  (12015, NULL, 'theme_park_imperial/kaja_orzee', 'player_1_3', 47, 16),
  (12016, NULL, 'theme_park_imperial/kaja_orzee', 'player_2_3', 0, 17),
  (12017, NULL, 'theme_park_imperial/kaja_orzee', 'player_3_3', 0, 18),
  (12018, NULL, 'theme_park_imperial/kaja_orzee', 'player_1_3', 47, 16),
  (12019, NULL, 'theme_park_imperial/kaja_orzee', 'player_2_3', 0, 17),
  (12020, NULL, 'theme_park_imperial/kaja_orzee', 'player_sorry', 0, 45),
  (12021, NULL, 'theme_park_imperial/kaja_orzee', 'player_reset', 48, 50),
  (12022, NULL, 'theme_park_imperial/kaja_orzee', 'player_1_4', 47, 23),
  (12023, NULL, 'theme_park_imperial/kaja_orzee', 'player_2_4', 0, 24),
  (12024, NULL, 'theme_park_imperial/kaja_orzee', 'player_3_4', 0, 25),
  (12025, NULL, 'theme_park_imperial/kaja_orzee', 'player_1_4', 47, 23),
  (12026, NULL, 'theme_park_imperial/kaja_orzee', 'player_2_4', 0, 24),
  (12027, NULL, 'theme_park_imperial/kaja_orzee', 'player_sorry', 0, 46),
  (12028, NULL, 'theme_park_imperial/kaja_orzee', 'player_reset', 48, 51),
  (12029, NULL, 'theme_park_imperial/kaja_orzee', 'player_1_5', 47, 30),
  (12030, NULL, 'theme_park_imperial/kaja_orzee', 'player_2_5', 0, 31),
  (12031, NULL, 'theme_park_imperial/kaja_orzee', 'player_3_5', 0, 32),
  (12032, NULL, 'theme_park_imperial/kaja_orzee', 'player_1_5', 47, 30),
  (12033, NULL, 'theme_park_imperial/kaja_orzee', 'player_2_5', 0, 31),
  (12034, NULL, 'theme_park_imperial/kaja_orzee', 'player_sorry', 0, 47),
  (12035, NULL, 'theme_park_imperial/kaja_orzee', 'player_reset', 48, 52),
  (12036, NULL, 'theme_park_imperial/kaja_orzee', 'player_sorry', 0, 44),
  (12037, NULL, 'theme_park_imperial/kaja_orzee', 'player_reset', 48, 49),
  (12038, NULL, 'theme_park_imperial/loam_redge', 'player_1_1', 47, 2),
  (12039, NULL, 'theme_park_imperial/loam_redge', 'player_2_1', 0, 3),
  (12040, NULL, 'theme_park_imperial/loam_redge', 'player_3_1', 0, 4),
  (12041, NULL, 'theme_park_imperial/loam_redge', 'player_1_1', 47, 2),
  (12042, NULL, 'theme_park_imperial/loam_redge', 'player_2_1', 0, 3),
  (12043, NULL, 'theme_park_imperial/loam_redge', 'player_sorry', 0, 36),
  (12044, NULL, 'theme_park_imperial/loam_redge', 'player_reset', 48, 40),
  (12045, NULL, 'theme_park_imperial/loam_redge', 'player_1_2', 47, 9),
  (12046, NULL, 'theme_park_imperial/loam_redge', 'player_2_2', 0, 10),
  (12047, NULL, 'theme_park_imperial/loam_redge', 'player_3_2', 0, 11),
  (12048, NULL, 'theme_park_imperial/loam_redge', 'player_1_2', 47, 9),
  (12049, NULL, 'theme_park_imperial/loam_redge', 'player_2_2', 0, 10),
  (12050, NULL, 'theme_park_imperial/loam_redge', 'player_sorry', 0, 37),
  (12051, NULL, 'theme_park_imperial/loam_redge', 'player_reset', 48, 41),
  (12052, NULL, 'theme_park_imperial/loam_redge', 'player_1_3', 47, 16),
  (12053, NULL, 'theme_park_imperial/loam_redge', 'player_2_3', 0, 17),
  (12054, NULL, 'theme_park_imperial/loam_redge', 'player_3_3', 0, 18),
  (12055, NULL, 'theme_park_imperial/loam_redge', 'player_1_3', 47, 16),
  (12056, NULL, 'theme_park_imperial/loam_redge', 'player_2_3', 0, 17),
  (12057, NULL, 'theme_park_imperial/loam_redge', 'player_sorry', 0, 38),
  (12058, NULL, 'theme_park_imperial/loam_redge', 'player_reset', 48, 42),
  (12059, NULL, 'theme_park_imperial/loam_redge', 'player_1_4', 47, 23),
  (12060, NULL, 'theme_park_imperial/loam_redge', 'player_2_4', 0, 24),
  (12061, NULL, 'theme_park_imperial/loam_redge', 'player_3_4', 0, 25),
  (12062, NULL, 'theme_park_imperial/loam_redge', 'player_1_4', 47, 23),
  (12063, NULL, 'theme_park_imperial/loam_redge', 'player_2_4', 0, 24),
  (12064, NULL, 'theme_park_imperial/loam_redge', 'player_sorry', 0, 39),
  (12065, NULL, 'theme_park_imperial/loam_redge', 'player_reset', 48, 43),
  (12066, NULL, 'theme_park_imperial/loam_redge', 'player_sorry', 0, 38),
  (12067, NULL, 'theme_park_imperial/loam_redge', 'player_reset', 48, 42),
  (12068, NULL, 'theme_park_imperial/lord_hethrir', 'player_1_1', 47, 2),
  (12069, NULL, 'theme_park_imperial/lord_hethrir', 'player_2_1', 0, 3),
  (12070, NULL, 'theme_park_imperial/lord_hethrir', 'player_3_1', 0, 4),
  (12071, NULL, 'theme_park_imperial/lord_hethrir', 'player_1_1', 47, 2),
  (12072, NULL, 'theme_park_imperial/lord_hethrir', 'player_2_1', 0, 3),
  (12073, NULL, 'theme_park_imperial/lord_hethrir', 'player_sorry', 0, 43),
  (12074, NULL, 'theme_park_imperial/lord_hethrir', 'player_reset', 48, 48),
  (12075, NULL, 'theme_park_imperial/lord_hethrir', 'player_1_2', 47, 9),
  (12076, NULL, 'theme_park_imperial/lord_hethrir', 'player_2_2', 0, 10),
  (12077, NULL, 'theme_park_imperial/lord_hethrir', 'player_3_2', 0, 11),
  (12078, NULL, 'theme_park_imperial/lord_hethrir', 'player_1_2', 47, 9),
  (12079, NULL, 'theme_park_imperial/lord_hethrir', 'player_2_2', 0, 10),
  (12080, NULL, 'theme_park_imperial/lord_hethrir', 'player_sorry', 0, 44),
  (12081, NULL, 'theme_park_imperial/lord_hethrir', 'player_reset', 48, 49),
  (12082, NULL, 'theme_park_imperial/lord_hethrir', 'player_1_3', 47, 16),
  (12083, NULL, 'theme_park_imperial/lord_hethrir', 'player_2_3', 0, 17),
  (12084, NULL, 'theme_park_imperial/lord_hethrir', 'player_3_3', 0, 18),
  (12085, NULL, 'theme_park_imperial/lord_hethrir', 'player_1_3', 47, 16),
  (12086, NULL, 'theme_park_imperial/lord_hethrir', 'player_2_3', 0, 17),
  (12087, NULL, 'theme_park_imperial/lord_hethrir', 'player_sorry', 0, 45),
  (12088, NULL, 'theme_park_imperial/lord_hethrir', 'player_reset', 48, 50),
  (12089, NULL, 'theme_park_imperial/lord_hethrir', 'player_1_4', 47, 23),
  (12090, NULL, 'theme_park_imperial/lord_hethrir', 'player_2_4', 0, 24),
  (12091, NULL, 'theme_park_imperial/lord_hethrir', 'player_3_4', 0, 25),
  (12092, NULL, 'theme_park_imperial/lord_hethrir', 'player_1_4', 47, 23),
  (12093, NULL, 'theme_park_imperial/lord_hethrir', 'player_2_4', 0, 24),
  (12094, NULL, 'theme_park_imperial/lord_hethrir', 'player_sorry', 0, 46),
  (12095, NULL, 'theme_park_imperial/lord_hethrir', 'player_reset', 48, 51),
  (12096, NULL, 'theme_park_imperial/lord_hethrir', 'player_1_5', 47, 30),
  (12097, NULL, 'theme_park_imperial/lord_hethrir', 'player_2_5', 0, 31),
  (12098, NULL, 'theme_park_imperial/lord_hethrir', 'player_3_5', 0, 32),
  (12099, NULL, 'theme_park_imperial/lord_hethrir', 'player_1_5', 47, 30),
  (12100, NULL, 'theme_park_imperial/lord_hethrir', 'player_2_5', 0, 31),
  (12101, NULL, 'theme_park_imperial/lord_hethrir', 'player_sorry', 0, 47),
  (12102, NULL, 'theme_park_imperial/lord_hethrir', 'player_reset', 48, 52),
  (12103, NULL, 'theme_park_imperial/lord_hethrir', 'player_sorry', 0, 43),
  (12104, NULL, 'theme_park_imperial/lord_hethrir', 'player_reset', 48, 48),
  (12105, NULL, 'theme_park_imperial/lord_hethrir', 'player_sorry', 0, 44),
  (12106, NULL, 'theme_park_imperial/lord_hethrir', 'player_reset', 48, 49),
  (12107, NULL, 'theme_park_imperial/thrawn', 'player_1_1', 47, 2),
  (12108, NULL, 'theme_park_imperial/thrawn', 'player_2_1', 0, 3),
  (12109, NULL, 'theme_park_imperial/thrawn', 'player_3_1', 0, 4),
  (12110, NULL, 'theme_park_imperial/thrawn', 'player_1_1', 47, 2),
  (12111, NULL, 'theme_park_imperial/thrawn', 'player_2_1', 0, 3),
  (12112, NULL, 'theme_park_imperial/thrawn', 'player_sorry_1', 0, 50),
  (12113, NULL, 'theme_park_imperial/thrawn', 'player_reset_1', 48, 56),
  (12114, NULL, 'theme_park_imperial/thrawn', 'player_1_2', 47, 9),
  (12115, NULL, 'theme_park_imperial/thrawn', 'player_2_2', 0, 10),
  (12116, NULL, 'theme_park_imperial/thrawn', 'player_3_2', 0, 11),
  (12117, NULL, 'theme_park_imperial/thrawn', 'player_1_2', 47, 9),
  (12118, NULL, 'theme_park_imperial/thrawn', 'player_2_2', 0, 10),
  (12119, NULL, 'theme_park_imperial/thrawn', 'player_sorry_2', 0, 51),
  (12120, NULL, 'theme_park_imperial/thrawn', 'player_reset_2', 48, 57),
  (12121, NULL, 'theme_park_imperial/thrawn', 'player_1_3', 47, 16),
  (12122, NULL, 'theme_park_imperial/thrawn', 'player_2_3', 0, 17),
  (12123, NULL, 'theme_park_imperial/thrawn', 'player_3_3', 0, 18),
  (12124, NULL, 'theme_park_imperial/thrawn', 'player_1_3', 47, 16),
  (12125, NULL, 'theme_park_imperial/thrawn', 'player_2_3', 0, 17),
  (12126, NULL, 'theme_park_imperial/thrawn', 'player_sorry_3', 0, 52),
  (12127, NULL, 'theme_park_imperial/thrawn', 'player_reset_3', 48, 58),
  (12128, NULL, 'theme_park_imperial/thrawn', 'player_1_4', 47, 23),
  (12129, NULL, 'theme_park_imperial/thrawn', 'player_2_4', 0, 24),
  (12130, NULL, 'theme_park_imperial/thrawn', 'player_3_4', 0, 25),
  (12131, NULL, 'theme_park_imperial/thrawn', 'player_1_4', 47, 23),
  (12132, NULL, 'theme_park_imperial/thrawn', 'player_2_4', 0, 24),
  (12133, NULL, 'theme_park_imperial/thrawn', 'player_sorry_4', 0, 53),
  (12134, NULL, 'theme_park_imperial/thrawn', 'player_reset_4', 48, 59),
  (12135, NULL, 'theme_park_imperial/thrawn', 'player_1_5', 47, 30),
  (12136, NULL, 'theme_park_imperial/thrawn', 'player_2_5', 0, 31),
  (12137, NULL, 'theme_park_imperial/thrawn', 'player_3_5', 0, 32),
  (12138, NULL, 'theme_park_imperial/thrawn', 'player_1_5', 47, 30),
  (12139, NULL, 'theme_park_imperial/thrawn', 'player_2_5', 0, 31),
  (12140, NULL, 'theme_park_imperial/thrawn', 'player_sorry_5', 0, 54),
  (12141, NULL, 'theme_park_imperial/thrawn', 'player_reset_5', 48, 60),
  (12142, NULL, 'theme_park_imperial/thrawn', 'player_1_6', 47, 37),
  (12143, NULL, 'theme_park_imperial/thrawn', 'player_2_6', 0, 38),
  (12144, NULL, 'theme_park_imperial/thrawn', 'player_3_6', 0, 39),
  (12145, NULL, 'theme_park_imperial/thrawn', 'player_1_6', 47, 37),
  (12146, NULL, 'theme_park_imperial/thrawn', 'player_2_6', 0, 38),
  (12147, NULL, 'theme_park_imperial/thrawn', 'player_sorry_6', 0, 55),
  (12148, NULL, 'theme_park_imperial/thrawn', 'player_reset_6', 48, 61),
  (12149, NULL, 'theme_park_imperial/thrawn', 'player_sorry_2', 0, 51),
  (12150, NULL, 'theme_park_imperial/thrawn', 'player_reset_2', 48, 57),
  (12151, NULL, 'theme_park_imperial/thrawn', 'player_sorry_4', 0, 53),
  (12152, NULL, 'theme_park_imperial/thrawn', 'player_reset_4', 48, 59),
  (12153, NULL, 'theme_park_imperial/thrawn', 'player_sorry_5', 0, 54),
  (12154, NULL, 'theme_park_imperial/thrawn', 'player_reset_5', 48, 60),
  (12155, NULL, 'theme_park_imperial/veers', 'player_1_1', 47, 2),
  (12156, NULL, 'theme_park_imperial/veers', 'player_2_1', 0, 3),
  (12157, NULL, 'theme_park_imperial/veers', 'player_3_1', 0, 4),
  (12158, NULL, 'theme_park_imperial/veers', 'player_1_1', 47, 2),
  (12159, NULL, 'theme_park_imperial/veers', 'player_2_1', 0, 3),
  (12160, NULL, 'theme_park_imperial/veers', 'player_sorry_1', 0, 43),
  (12161, NULL, 'theme_park_imperial/veers', 'player_reset_1', 48, 48),
  (12162, NULL, 'theme_park_imperial/veers', 'player_1_2', 47, 9),
  (12163, NULL, 'theme_park_imperial/veers', 'player_2_2', 0, 10),
  (12164, NULL, 'theme_park_imperial/veers', 'player_3_2', 0, 11),
  (12165, NULL, 'theme_park_imperial/veers', 'player_1_2', 47, 9),
  (12166, NULL, 'theme_park_imperial/veers', 'player_2_2', 0, 10),
  (12167, NULL, 'theme_park_imperial/veers', 'player_sorry_2', 0, 44),
  (12168, NULL, 'theme_park_imperial/veers', 'player_reset_2', 48, 49),
  (12169, NULL, 'theme_park_imperial/veers', 'player_1_3', 47, 16),
  (12170, NULL, 'theme_park_imperial/veers', 'player_2_3', 0, 17),
  (12171, NULL, 'theme_park_imperial/veers', 'player_3_3', 0, 18),
  (12172, NULL, 'theme_park_imperial/veers', 'player_1_3', 47, 16),
  (12173, NULL, 'theme_park_imperial/veers', 'player_2_3', 0, 17),
  (12174, NULL, 'theme_park_imperial/veers', 'player_sorry_3', 0, 45),
  (12175, NULL, 'theme_park_imperial/veers', 'player_reset_3', 48, 50),
  (12176, NULL, 'theme_park_imperial/veers', 'player_1_4', 47, 23),
  (12177, NULL, 'theme_park_imperial/veers', 'player_2_4', 0, 24),
  (12178, NULL, 'theme_park_imperial/veers', 'player_3_4', 0, 25),
  (12179, NULL, 'theme_park_imperial/veers', 'player_1_4', 47, 23),
  (12180, NULL, 'theme_park_imperial/veers', 'player_2_4', 0, 24),
  (12181, NULL, 'theme_park_imperial/veers', 'player_sorry_4', 0, 46),
  (12182, NULL, 'theme_park_imperial/veers', 'player_reset_4', 48, 51),
  (12183, NULL, 'theme_park_imperial/veers', 'player_1_5', 47, 30),
  (12184, NULL, 'theme_park_imperial/veers', 'player_2_5', 0, 31),
  (12185, NULL, 'theme_park_imperial/veers', 'player_3_5', 0, 32),
  (12186, NULL, 'theme_park_imperial/veers', 'player_1_5', 47, 30),
  (12187, NULL, 'theme_park_imperial/veers', 'player_2_5', 0, 31),
  (12188, NULL, 'theme_park_imperial/veers', 'player_sorry_5', 0, 47),
  (12189, NULL, 'theme_park_imperial/veers', 'player_reset_5', 48, 52),
  (12190, NULL, 'theme_park_imperial/veers', 'player_sorry_1', 0, 43),
  (12191, NULL, 'theme_park_imperial/veers', 'player_reset_1', 48, 48),
  (12192, NULL, 'theme_park_imperial/veers', 'player_sorry_3', 0, 45),
  (12193, NULL, 'theme_park_imperial/veers', 'player_reset_3', 48, 50),
  (12194, NULL, 'theme_park_imperial/emperor', 'player_1_1', 47, 2),
  (12195, NULL, 'theme_park_imperial/emperor', 'player_2_1', 0, 3),
  (12196, NULL, 'theme_park_imperial/emperor', 'player_3_1', 0, 4),
  (12197, NULL, 'theme_park_imperial/emperor', 'player_1_1', 47, 2),
  (12198, NULL, 'theme_park_imperial/emperor', 'player_2_1', 0, 3),
  (12199, NULL, 'theme_park_imperial/emperor', 'player_sorry_1', 0, 57),
  (12200, NULL, 'theme_park_imperial/emperor', 'player_reset_1', 48, 64),
  (12201, NULL, 'theme_park_imperial/emperor', 'player_1_2', 47, 9),
  (12202, NULL, 'theme_park_imperial/emperor', 'player_2_2', 0, 10),
  (12203, NULL, 'theme_park_imperial/emperor', 'player_3_2', 0, 11),
  (12204, NULL, 'theme_park_imperial/emperor', 'player_1_2', 47, 9),
  (12205, NULL, 'theme_park_imperial/emperor', 'player_2_2', 0, 10),
  (12206, NULL, 'theme_park_imperial/emperor', 'player_sorry_2', 0, 58),
  (12207, NULL, 'theme_park_imperial/emperor', 'player_reset_2', 48, 65),
  (12208, NULL, 'theme_park_imperial/emperor', 'player_1_3', 47, 16),
  (12209, NULL, 'theme_park_imperial/emperor', 'player_2_3', 0, 17),
  (12210, NULL, 'theme_park_imperial/emperor', 'player_3_3', 0, 18),
  (12211, NULL, 'theme_park_imperial/emperor', 'player_1_3', 47, 16),
  (12212, NULL, 'theme_park_imperial/emperor', 'player_2_3', 0, 17),
  (12213, NULL, 'theme_park_imperial/emperor', 'player_sorry_3', 0, 59),
  (12214, NULL, 'theme_park_imperial/emperor', 'player_reset_3', 48, 66),
  (12215, NULL, 'theme_park_imperial/emperor', 'player_1_4', 47, 23),
  (12216, NULL, 'theme_park_imperial/emperor', 'player_2_4', 0, 24),
  (12217, NULL, 'theme_park_imperial/emperor', 'player_3_4', 0, 25),
  (12218, NULL, 'theme_park_imperial/emperor', 'player_1_4', 47, 23),
  (12219, NULL, 'theme_park_imperial/emperor', 'player_2_4', 0, 24),
  (12220, NULL, 'theme_park_imperial/emperor', 'player_sorry_4', 0, 60),
  (12221, NULL, 'theme_park_imperial/emperor', 'player_reset_4', 48, 67),
  (12222, NULL, 'theme_park_imperial/emperor', 'player_1_5', 47, 30),
  (12223, NULL, 'theme_park_imperial/emperor', 'player_2_5', 0, 31),
  (12224, NULL, 'theme_park_imperial/emperor', 'player_3_5', 0, 32),
  (12225, NULL, 'theme_park_imperial/emperor', 'player_1_5', 47, 30),
  (12226, NULL, 'theme_park_imperial/emperor', 'player_2_5', 0, 31),
  (12227, NULL, 'theme_park_imperial/emperor', 'player_sorry_5', 0, 61),
  (12228, NULL, 'theme_park_imperial/emperor', 'player_reset_5', 48, 68),
  (12229, NULL, 'theme_park_imperial/emperor', 'player_1_6', 47, 37),
  (12230, NULL, 'theme_park_imperial/emperor', 'player_2_6', 0, 38),
  (12231, NULL, 'theme_park_imperial/emperor', 'player_3_6', 0, 39),
  (12232, NULL, 'theme_park_imperial/emperor', 'player_1_6', 47, 37),
  (12233, NULL, 'theme_park_imperial/emperor', 'player_2_6', 0, 38),
  (12234, NULL, 'theme_park_imperial/emperor', 'player_sorry_6', 0, 62),
  (12235, NULL, 'theme_park_imperial/emperor', 'player_reset_6', 48, 69),
  (12236, NULL, 'theme_park_imperial/emperor', 'player_1_7', 47, 44),
  (12237, NULL, 'theme_park_imperial/emperor', 'player_2_7', 0, 45),
  (12238, NULL, 'theme_park_imperial/emperor', 'player_3_7', 0, 46),
  (12239, NULL, 'theme_park_imperial/emperor', 'player_1_7', 47, 44),
  (12240, NULL, 'theme_park_imperial/emperor', 'player_2_7', 0, 45),
  (12241, NULL, 'theme_park_imperial/emperor', 'player_sorry_7', 0, 63),
  (12242, NULL, 'theme_park_imperial/emperor', 'player_reset_7', 48, 70),
  (12243, NULL, 'theme_park_imperial/emperor', 'player_sorry_5', 0, 61),
  (12244, NULL, 'theme_park_imperial/emperor', 'player_reset_5', 48, 68),
  (12245, NULL, 'theme_park_imperial/darth_vader', 'player_1_1', 47, 2),
  (12246, NULL, 'theme_park_imperial/darth_vader', 'player_2_1', 0, 3),
  (12247, NULL, 'theme_park_imperial/darth_vader', 'player_3_1', 0, 4),
  (12248, NULL, 'theme_park_imperial/darth_vader', 'player_1_1', 47, 2),
  (12249, NULL, 'theme_park_imperial/darth_vader', 'player_2_1', 0, 3),
  (12250, NULL, 'theme_park_imperial/darth_vader', 'player_sorry', 0, 50),
  (12251, NULL, 'theme_park_imperial/darth_vader', 'player_reset', 48, 56),
  (12252, NULL, 'theme_park_imperial/darth_vader', 'player_1_2', 47, 9),
  (12253, NULL, 'theme_park_imperial/darth_vader', 'player_2_2', 0, 10),
  (12254, NULL, 'theme_park_imperial/darth_vader', 'player_3_2', 0, 11),
  (12255, NULL, 'theme_park_imperial/darth_vader', 'player_1_2', 47, 9),
  (12256, NULL, 'theme_park_imperial/darth_vader', 'player_2_2', 0, 10),
  (12257, NULL, 'theme_park_imperial/darth_vader', 'player_sorry', 0, 51),
  (12258, NULL, 'theme_park_imperial/darth_vader', 'player_reset', 48, 57),
  (12259, NULL, 'theme_park_imperial/darth_vader', 'player_1_3', 47, 16),
  (12260, NULL, 'theme_park_imperial/darth_vader', 'player_2_3', 0, 17),
  (12261, NULL, 'theme_park_imperial/darth_vader', 'player_3_3', 0, 18),
  (12262, NULL, 'theme_park_imperial/darth_vader', 'player_1_3', 47, 16),
  (12263, NULL, 'theme_park_imperial/darth_vader', 'player_2_3', 0, 17),
  (12264, NULL, 'theme_park_imperial/darth_vader', 'player_sorry', 0, 52),
  (12265, NULL, 'theme_park_imperial/darth_vader', 'player_reset', 48, 58),
  (12266, NULL, 'theme_park_imperial/darth_vader', 'player_1_4', 47, 23),
  (12267, NULL, 'theme_park_imperial/darth_vader', 'player_2_4', 0, 24),
  (12268, NULL, 'theme_park_imperial/darth_vader', 'player_3_4', 0, 25),
  (12269, NULL, 'theme_park_imperial/darth_vader', 'player_1_4', 47, 23),
  (12270, NULL, 'theme_park_imperial/darth_vader', 'player_2_4', 0, 24),
  (12271, NULL, 'theme_park_imperial/darth_vader', 'player_sorry', 0, 53),
  (12272, NULL, 'theme_park_imperial/darth_vader', 'player_reset', 48, 59),
  (12273, NULL, 'theme_park_imperial/darth_vader', 'player_1_5', 47, 30),
  (12274, NULL, 'theme_park_imperial/darth_vader', 'player_2_5', 0, 31),
  (12275, NULL, 'theme_park_imperial/darth_vader', 'player_3_5', 0, 32),
  (12276, NULL, 'theme_park_imperial/darth_vader', 'player_1_5', 47, 30),
  (12277, NULL, 'theme_park_imperial/darth_vader', 'player_2_5', 0, 31),
  (12278, NULL, 'theme_park_imperial/darth_vader', 'player_sorry', 0, 54),
  (12279, NULL, 'theme_park_imperial/darth_vader', 'player_reset', 48, 60),
  (12280, NULL, 'theme_park_imperial/darth_vader', 'player_1_6', 47, 37),
  (12281, NULL, 'theme_park_imperial/darth_vader', 'player_2_6', 0, 38),
  (12282, NULL, 'theme_park_imperial/darth_vader', 'player_3_6', 0, 39),
  (12283, NULL, 'theme_park_imperial/darth_vader', 'player_1_6', 47, 37),
  (12284, NULL, 'theme_park_imperial/darth_vader', 'player_2_6', 0, 38),
  (12285, NULL, 'theme_park_imperial/darth_vader', 'player_sorry', 0, 55),
  (12286, NULL, 'theme_park_imperial/darth_vader', 'player_reset', 48, 61),
  (12287, NULL, 'theme_park_imperial/darth_vader', 'player_sorry', 0, 50),
  (12288, NULL, 'theme_park_imperial/darth_vader', 'player_reset', 48, 56),
  (12289, NULL, 'theme_park_imperial/darth_vader', 'player_sorry', 0, 51),
  (12290, NULL, 'theme_park_imperial/darth_vader', 'player_reset', 48, 57),
  (12291, NULL, 'theme_park_imperial/darth_vader', 'player_sorry', 0, 52),
  (12292, NULL, 'theme_park_imperial/darth_vader', 'player_reset', 48, 58),
  (12293, NULL, 'theme_park_imperial/darth_vader', 'player_sorry', 0, 53),
  (12294, NULL, 'theme_park_imperial/darth_vader', 'player_reset', 48, 59),
  (12295, NULL, 'theme_park_imperial/darth_vader', 'player_sorry', 0, 55),
  (12296, NULL, 'theme_park_imperial/darth_vader', 'player_reset', 48, 61),
  (12297, NULL, 'conversation/theme_park_record_keeper_imperial', 's_ff20b1f1', 0, 3),
  (12298, NULL, 'conversation/theme_park_record_keeper_imperial', 's_6e88ecc1', 0, 6),
  (12299, NULL, 'conversation/theme_park_record_keeper_imperial', 's_3cf75f2d', 0, 7),
  (12300, NULL, 'conversation/theme_park_record_keeper_imperial', 's_4fd35e09', 49, 4),
  (12301, NULL, 'conversation/theme_park_record_keeper_imperial', 's_93e226b7', 0, 6),
  (12302, NULL, 'conversation/theme_park_record_keeper_imperial', 's_ff20b1f1', 0, 3),
  (12303, NULL, 'conversation/theme_park_record_keeper_imperial', 's_e3c4a3d5', 0, 9),
  (12304, NULL, 'conversation/theme_park_record_keeper_imperial', 's_a76f22bf', 0, 10),
  (12305, NULL, 'conversation/theme_park_record_keeper_imperial', 's_14693cf1', 0, 11),
  (12306, NULL, 'conversation/theme_park_record_keeper_imperial', 's_ff20b1f1', 0, 3),
  (12307, NULL, 'conversation/theme_park_record_keeper_imperial', 's_6e88ecc1', 0, 6),
  (12308, NULL, 'conversation/theme_park_record_keeper_imperial', 's_ff20b1f1', 0, 3),
  (12309, NULL, 'conversation/theme_park_record_keeper_imperial', 's_e3c4a3d5', 0, 9),
  (12310, NULL, 'conversation/theme_park_record_keeper_imperial', 's_ff20b1f1', 0, 3),
  (12311, NULL, 'conversation/theme_park_record_keeper_imperial', 's_e3c4a3d5', 0, 9);

INSERT IGNORE INTO conversation_option_batches (id, option_id) VALUES
  (12001, 12001),
  (12001, 12002),
  (12001, 12003),
  (12002, 12004),
  (12002, 12005),
  (12003, 12006),
  (12003, 12007),
  (12004, 12008),
  (12004, 12009),
  (12004, 12010),
  (12005, 12011),
  (12005, 12012),
  (12006, 12013),
  (12006, 12014),
  (12007, 12015),
  (12007, 12016),
  (12007, 12017),
  (12008, 12018),
  (12008, 12019),
  (12009, 12020),
  (12009, 12021),
  (12010, 12022),
  (12010, 12023),
  (12010, 12024),
  (12011, 12025),
  (12011, 12026),
  (12012, 12027),
  (12012, 12028),
  (12013, 12029),
  (12013, 12030),
  (12013, 12031),
  (12014, 12032),
  (12014, 12033),
  (12015, 12034),
  (12015, 12035),
  (12016, 12036),
  (12016, 12037),
  (12017, 12038),
  (12017, 12039),
  (12017, 12040),
  (12018, 12041),
  (12018, 12042),
  (12019, 12043),
  (12019, 12044),
  (12020, 12045),
  (12020, 12046),
  (12020, 12047),
  (12021, 12048),
  (12021, 12049),
  (12022, 12050),
  (12022, 12051),
  (12023, 12052),
  (12023, 12053),
  (12023, 12054),
  (12024, 12055),
  (12024, 12056),
  (12025, 12057),
  (12025, 12058),
  (12026, 12059),
  (12026, 12060),
  (12026, 12061),
  (12027, 12062),
  (12027, 12063),
  (12028, 12064),
  (12028, 12065),
  (12029, 12066),
  (12029, 12067),
  (12030, 12068),
  (12030, 12069),
  (12030, 12070),
  (12031, 12071),
  (12031, 12072),
  (12032, 12073),
  (12032, 12074),
  (12033, 12075),
  (12033, 12076),
  (12033, 12077),
  (12034, 12078),
  (12034, 12079),
  (12035, 12080),
  (12035, 12081),
  (12036, 12082),
  (12036, 12083),
  (12036, 12084),
  (12037, 12085),
  (12037, 12086),
  (12038, 12087),
  (12038, 12088),
  (12039, 12089),
  (12039, 12090),
  (12039, 12091),
  (12040, 12092),
  (12040, 12093),
  (12041, 12094),
  (12041, 12095),
  (12042, 12096),
  (12042, 12097),
  (12042, 12098),
  (12043, 12099),
  (12043, 12100),
  (12044, 12101),
  (12044, 12102),
  (12045, 12103),
  (12045, 12104),
  (12046, 12105),
  (12046, 12106),
  (12047, 12107),
  (12047, 12108),
  (12047, 12109),
  (12048, 12110),
  (12048, 12111),
  (12049, 12112),
  (12049, 12113),
  (12050, 12114),
  (12050, 12115),
  (12050, 12116),
  (12051, 12117),
  (12051, 12118),
  (12052, 12119),
  (12052, 12120),
  (12053, 12121),
  (12053, 12122),
  (12053, 12123),
  (12054, 12124),
  (12054, 12125),
  (12055, 12126),
  (12055, 12127),
  (12056, 12128),
  (12056, 12129),
  (12056, 12130),
  (12057, 12131),
  (12057, 12132),
  (12058, 12133),
  (12058, 12134),
  (12059, 12135),
  (12059, 12136),
  (12059, 12137),
  (12060, 12138),
  (12060, 12139),
  (12061, 12140),
  (12061, 12141),
  (12062, 12142),
  (12062, 12143),
  (12062, 12144),
  (12063, 12145),
  (12063, 12146),
  (12064, 12147),
  (12064, 12148),
  (12065, 12149),
  (12065, 12150),
  (12066, 12151),
  (12066, 12152),
  (12067, 12153),
  (12067, 12154),
  (12068, 12155),
  (12068, 12156),
  (12068, 12157),
  (12069, 12158),
  (12069, 12159),
  (12070, 12160),
  (12070, 12161),
  (12071, 12162),
  (12071, 12163),
  (12071, 12164),
  (12072, 12165),
  (12072, 12166),
  (12073, 12167),
  (12073, 12168),
  (12074, 12169),
  (12074, 12170),
  (12074, 12171),
  (12075, 12172),
  (12075, 12173),
  (12076, 12174),
  (12076, 12175),
  (12077, 12176),
  (12077, 12177),
  (12077, 12178),
  (12078, 12179),
  (12078, 12180),
  (12079, 12181),
  (12079, 12182),
  (12080, 12183),
  (12080, 12184),
  (12080, 12185),
  (12081, 12186),
  (12081, 12187),
  (12082, 12188),
  (12082, 12189),
  (12083, 12190),
  (12083, 12191),
  (12084, 12192),
  (12084, 12193),
  (12085, 12194),
  (12085, 12195),
  (12085, 12196),
  (12086, 12197),
  (12086, 12198),
  (12087, 12199),
  (12087, 12200),
  (12088, 12201),
  (12088, 12202),
  (12088, 12203),
  (12089, 12204),
  (12089, 12205),
  (12090, 12206),
  (12090, 12207),
  (12091, 12208),
  (12091, 12209),
  (12091, 12210),
  (12092, 12211),
  (12092, 12212),
  (12093, 12213),
  (12093, 12214),
  (12094, 12215),
  (12094, 12216),
  (12094, 12217),
  (12095, 12218),
  (12095, 12219),
  (12096, 12220),
  (12096, 12221),
  (12097, 12222),
  (12097, 12223),
  (12097, 12224),
  (12098, 12225),
  (12098, 12226),
  (12099, 12227),
  (12099, 12228),
  (12100, 12229),
  (12100, 12230),
  (12100, 12231),
  (12101, 12232),
  (12101, 12233),
  (12102, 12234),
  (12102, 12235),
  (12103, 12236),
  (12103, 12237),
  (12103, 12238),
  (12104, 12239),
  (12104, 12240),
  (12105, 12241),
  (12105, 12242),
  (12106, 12243),
  (12106, 12244),
  (12107, 12245),
  (12107, 12246),
  (12107, 12247),
  (12108, 12248),
  (12108, 12249),
  (12109, 12250),
  (12109, 12251),
  (12110, 12252),
  (12110, 12253),
  (12110, 12254),
  (12111, 12255),
  (12111, 12256),
  (12112, 12257),
  (12112, 12258),
  (12113, 12259),
  (12113, 12260),
  (12113, 12261),
  (12114, 12262),
  (12114, 12263),
  (12115, 12264),
  (12115, 12265),
  (12116, 12266),
  (12116, 12267),
  (12116, 12268),
  (12117, 12269),
  (12117, 12270),
  (12118, 12271),
  (12118, 12272),
  (12119, 12273),
  (12119, 12274),
  (12119, 12275),
  (12120, 12276),
  (12120, 12277),
  (12121, 12278),
  (12121, 12279),
  (12122, 12280),
  (12122, 12281),
  (12122, 12282),
  (12123, 12283),
  (12123, 12284),
  (12124, 12285),
  (12124, 12286),
  (12125, 12287),
  (12125, 12288),
  (12126, 12289),
  (12126, 12290),
  (12127, 12291),
  (12127, 12292),
  (12128, 12293),
  (12128, 12294),
  (12129, 12295),
  (12129, 12296),
  (12130, 12297),
  (12130, 12298),
  (12130, 12299),
  (12131, 12300),
  (12131, 12301),
  (12132, 12302),
  (12132, 12303),
  (12132, 12304),
  (12132, 12305),
  (12133, 12306),
  (12133, 12307),
  (12134, 12308),
  (12134, 12309),
  (12135, 12310),
  (12135, 12311);

INSERT IGNORE INTO conversation_pages (conversation_id, page, customText, stfFile, stfVariable, option_batch, animation) VALUES
  (322, 1, '', 'theme_park_imperial/kaja_orzee', 'npc_1_1', 12001, 0),
  (322, 2, '', 'theme_park_imperial/kaja_orzee', 'npc_2_1', 0, 0),
  (322, 3, '', 'theme_park_imperial/kaja_orzee', 'npc_3_1', 0, 0),
  (322, 4, '', 'theme_park_imperial/kaja_orzee', 'npc_4_1', 12002, 0),
  (322, 5, '', 'theme_park_imperial/kaja_orzee', 'npc_work_1', 12003, 0),
  (322, 6, '', 'theme_park_imperial/kaja_orzee', 'npc_failure_1', 0, 0),
  (322, 7, '', 'theme_park_imperial/kaja_orzee', 'npc_reward_1', 0, 0),
  (322, 8, '', 'theme_park_imperial/kaja_orzee', 'npc_1_2', 12004, 0),
  (322, 9, '', 'theme_park_imperial/kaja_orzee', 'npc_2_2', 0, 0),
  (322, 10, '', 'theme_park_imperial/kaja_orzee', 'npc_3_2', 0, 0),
  (322, 11, '', 'theme_park_imperial/kaja_orzee', 'npc_4_2', 12005, 0),
  (322, 12, '', 'theme_park_imperial/kaja_orzee', 'npc_work_2', 12006, 0),
  (322, 13, '', 'theme_park_imperial/kaja_orzee', 'npc_failure_2', 0, 0),
  (322, 14, '', 'theme_park_imperial/kaja_orzee', 'npc_reward_2', 0, 0),
  (322, 15, '', 'theme_park_imperial/kaja_orzee', 'npc_1_3', 12007, 0),
  (322, 16, '', 'theme_park_imperial/kaja_orzee', 'npc_2_3', 0, 0),
  (322, 17, '', 'theme_park_imperial/kaja_orzee', 'npc_3_3', 0, 0),
  (322, 18, '', 'theme_park_imperial/kaja_orzee', 'npc_4_3', 12008, 0),
  (322, 19, '', 'theme_park_imperial/kaja_orzee', 'npc_work_3', 12009, 0),
  (322, 20, '', 'theme_park_imperial/kaja_orzee', 'npc_failure_3', 0, 0),
  (322, 21, '', 'theme_park_imperial/kaja_orzee', 'npc_reward_3', 0, 0),
  (322, 22, '', 'theme_park_imperial/kaja_orzee', 'npc_1_4', 12010, 0),
  (322, 23, '', 'theme_park_imperial/kaja_orzee', 'npc_2_4', 0, 0),
  (322, 24, '', 'theme_park_imperial/kaja_orzee', 'npc_3_4', 0, 0),
  (322, 25, '', 'theme_park_imperial/kaja_orzee', 'npc_4_4', 12011, 0),
  (322, 26, '', 'theme_park_imperial/kaja_orzee', 'npc_work_4', 12012, 0),
  (322, 27, '', 'theme_park_imperial/kaja_orzee', 'npc_failure_4', 0, 0),
  (322, 28, '', 'theme_park_imperial/kaja_orzee', 'npc_reward_4', 0, 0),
  (322, 29, '', 'theme_park_imperial/kaja_orzee', 'npc_1_5', 12013, 0),
  (322, 30, '', 'theme_park_imperial/kaja_orzee', 'npc_2_5', 0, 0),
  (322, 31, '', 'theme_park_imperial/kaja_orzee', 'npc_3_5', 0, 0),
  (322, 32, '', 'theme_park_imperial/kaja_orzee', 'npc_4_5', 12014, 0),
  (322, 33, '', 'theme_park_imperial/kaja_orzee', 'npc_work_5', 12015, 0),
  (322, 34, '', 'theme_park_imperial/kaja_orzee', 'npc_failure_5', 0, 0),
  (322, 35, '', 'theme_park_imperial/kaja_orzee', 'npc_reward_5', 0, 0),
  (322, 36, '', 'theme_park_imperial/kaja_orzee', 'notyet', 0, 0),
  (322, 37, '', 'theme_park_imperial/kaja_orzee', 'next', 0, 0),
  (322, 38, '', 'theme_park/messages', 'no_faction', 0, 0),
  (322, 39, '', 'theme_park_imperial/kaja_orzee', 'npc_backtowork_1', 0, 0),
  (322, 40, '', 'theme_park_imperial/kaja_orzee', 'npc_reset', 0, 0),
  (322, 41, '', 'theme_park_imperial/kaja_orzee', 'npc_work_1', 0, 0),
  (322, 42, '', 'theme_park_imperial/warning', 'not_imperial', 0, 0),
  (322, 43, '', 'theme_park_imperial/kaja_orzee', 'npc_backtowork_1', 0, 0),
  (322, 44, '', 'theme_park_imperial/kaja_orzee', 'npc_backtowork_2', 0, 0),
  (322, 45, '', 'theme_park_imperial/kaja_orzee', 'npc_backtowork_3', 0, 0),
  (322, 46, '', 'theme_park_imperial/kaja_orzee', 'npc_backtowork_4', 0, 0),
  (322, 47, '', 'theme_park_imperial/kaja_orzee', 'npc_backtowork_5', 0, 0),
  (322, 48, '', 'theme_park_imperial/kaja_orzee', 'npc_reset', 0, 0),
  (322, 49, '', 'theme_park_imperial/kaja_orzee', 'npc_reset', 0, 0),
  (322, 50, '', 'theme_park_imperial/kaja_orzee', 'npc_reset', 0, 0),
  (322, 51, '', 'theme_park_imperial/kaja_orzee', 'npc_reset', 0, 0),
  (322, 52, '', 'theme_park_imperial/kaja_orzee', 'npc_reset', 0, 0),
  (322, 53, '', 'theme_park_imperial/kaja_orzee', 'notit_2', 12016, 0),
  (323, 1, '', 'theme_park_imperial/loam_redge', 'npc_1_1', 12017, 0),
  (323, 2, '', 'theme_park_imperial/loam_redge', 'npc_2_1', 0, 0),
  (323, 3, '', 'theme_park_imperial/loam_redge', 'npc_3_1', 0, 0),
  (323, 4, '', 'theme_park_imperial/loam_redge', 'npc_4_1', 12018, 0),
  (323, 5, '', 'theme_park_imperial/loam_redge', 'npc_work_1', 12019, 0),
  (323, 6, '', 'theme_park_imperial/loam_redge', 'npc_failure_1', 0, 0),
  (323, 7, '', 'theme_park_imperial/loam_redge', 'npc_reward_1', 0, 0),
  (323, 8, '', 'theme_park_imperial/loam_redge', 'npc_1_2', 12020, 0),
  (323, 9, '', 'theme_park_imperial/loam_redge', 'npc_2_2', 0, 0),
  (323, 10, '', 'theme_park_imperial/loam_redge', 'npc_3_2', 0, 0),
  (323, 11, '', 'theme_park_imperial/loam_redge', 'npc_4_2', 12021, 0),
  (323, 12, '', 'theme_park_imperial/loam_redge', 'npc_work_2', 12022, 0),
  (323, 13, '', 'theme_park_imperial/loam_redge', 'npc_failure_2', 0, 0),
  (323, 14, '', 'theme_park_imperial/loam_redge', 'npc_reward_2', 0, 0),
  (323, 15, '', 'theme_park_imperial/loam_redge', 'npc_1_3', 12023, 0),
  (323, 16, '', 'theme_park_imperial/loam_redge', 'npc_2_3', 0, 0),
  (323, 17, '', 'theme_park_imperial/loam_redge', 'npc_3_3', 0, 0),
  (323, 18, '', 'theme_park_imperial/loam_redge', 'npc_4_3', 12024, 0),
  (323, 19, '', 'theme_park_imperial/loam_redge', 'npc_work_3', 12025, 0),
  (323, 20, '', 'theme_park_imperial/loam_redge', 'npc_failure_3', 0, 0),
  (323, 21, '', 'theme_park_imperial/loam_redge', 'npc_reward_3', 0, 0),
  (323, 22, '', 'theme_park_imperial/loam_redge', 'npc_1_4', 12026, 0),
  (323, 23, '', 'theme_park_imperial/loam_redge', 'npc_2_4', 0, 0),
  (323, 24, '', 'theme_park_imperial/loam_redge', 'npc_3_4', 0, 0),
  (323, 25, '', 'theme_park_imperial/loam_redge', 'npc_4_4', 12027, 0),
  (323, 26, '', 'theme_park_imperial/loam_redge', 'npc_work_4', 12028, 0),
  (323, 27, '', 'theme_park_imperial/loam_redge', 'npc_failure_4', 0, 0),
  (323, 28, '', 'theme_park_imperial/loam_redge', 'npc_reward_4', 0, 0),
  (323, 29, '', 'theme_park_imperial/loam_redge', 'notyet', 0, 0),
  (323, 30, '', 'theme_park_imperial/loam_redge', 'next', 0, 0),
  (323, 31, '', 'theme_park/messages', 'no_faction', 0, 0),
  (323, 32, '', 'theme_park_imperial/loam_redge', 'npc_backtowork_1', 0, 0),
  (323, 33, '', 'theme_park_imperial/loam_redge', 'npc_reset', 0, 0),
  (323, 34, '', 'theme_park_imperial/loam_redge', 'npc_work_1', 0, 0),
  (323, 35, '', 'theme_park_imperial/warning', 'not_imperial', 0, 0),
  (323, 36, '', 'theme_park_imperial/loam_redge', 'npc_backtowork_1', 0, 0),
  (323, 37, '', 'theme_park_imperial/loam_redge', 'npc_backtowork_2', 0, 0),
  (323, 38, '', 'theme_park_imperial/loam_redge', 'npc_backtowork_3', 0, 0),
  (323, 39, '', 'theme_park_imperial/loam_redge', 'npc_backtowork_4', 0, 0),
  (323, 40, '', 'theme_park_imperial/loam_redge', 'npc_reset', 0, 0),
  (323, 41, '', 'theme_park_imperial/loam_redge', 'npc_reset', 0, 0),
  (323, 42, '', 'theme_park_imperial/loam_redge', 'npc_reset', 0, 0),
  (323, 43, '', 'theme_park_imperial/loam_redge', 'npc_reset', 0, 0),
  (323, 44, '', 'theme_park_imperial/loam_redge', 'notit_3', 12029, 0),
  (324, 1, '', 'theme_park_imperial/lord_hethrir', 'npc_1_1', 12030, 0),
  (324, 2, '', 'theme_park_imperial/lord_hethrir', 'npc_2_1', 0, 0),
  (324, 3, '', 'theme_park_imperial/lord_hethrir', 'npc_3_1', 0, 0),
  (324, 4, '', 'theme_park_imperial/lord_hethrir', 'npc_4_1', 12031, 0),
  (324, 5, '', 'theme_park_imperial/lord_hethrir', 'npc_work_1', 12032, 0),
  (324, 6, '', 'theme_park_imperial/lord_hethrir', 'npc_failure_1', 0, 0),
  (324, 7, '', 'theme_park_imperial/lord_hethrir', 'npc_reward_1', 0, 0),
  (324, 8, '', 'theme_park_imperial/lord_hethrir', 'npc_1_2', 12033, 0),
  (324, 9, '', 'theme_park_imperial/lord_hethrir', 'npc_2_2', 0, 0),
  (324, 10, '', 'theme_park_imperial/lord_hethrir', 'npc_3_2', 0, 0),
  (324, 11, '', 'theme_park_imperial/lord_hethrir', 'npc_4_2', 12034, 0),
  (324, 12, '', 'theme_park_imperial/lord_hethrir', 'npc_work_2', 12035, 0),
  (324, 13, '', 'theme_park_imperial/lord_hethrir', 'npc_failure_2', 0, 0),
  (324, 14, '', 'theme_park_imperial/lord_hethrir', 'npc_reward_2', 0, 0),
  (324, 15, '', 'theme_park_imperial/lord_hethrir', 'npc_1_3', 12036, 0),
  (324, 16, '', 'theme_park_imperial/lord_hethrir', 'npc_2_3', 0, 0),
  (324, 17, '', 'theme_park_imperial/lord_hethrir', 'npc_3_3', 0, 0),
  (324, 18, '', 'theme_park_imperial/lord_hethrir', 'npc_4_3', 12037, 0),
  (324, 19, '', 'theme_park_imperial/lord_hethrir', 'npc_work_3', 12038, 0),
  (324, 20, '', 'theme_park_imperial/lord_hethrir', 'npc_failure_3', 0, 0),
  (324, 21, '', 'theme_park_imperial/lord_hethrir', 'npc_reward_3', 0, 0),
  (324, 22, '', 'theme_park_imperial/lord_hethrir', 'npc_1_4', 12039, 0),
  (324, 23, '', 'theme_park_imperial/lord_hethrir', 'npc_2_4', 0, 0),
  (324, 24, '', 'theme_park_imperial/lord_hethrir', 'npc_3_4', 0, 0),
  (324, 25, '', 'theme_park_imperial/lord_hethrir', 'npc_4_4', 12040, 0),
  (324, 26, '', 'theme_park_imperial/lord_hethrir', 'npc_work_4', 12041, 0),
  (324, 27, '', 'theme_park_imperial/lord_hethrir', 'npc_failure_4', 0, 0),
  (324, 28, '', 'theme_park_imperial/lord_hethrir', 'npc_reward_4', 0, 0),
  (324, 29, '', 'theme_park_imperial/lord_hethrir', 'npc_1_5', 12042, 0),
  (324, 30, '', 'theme_park_imperial/lord_hethrir', 'npc_2_5', 0, 0),
  (324, 31, '', 'theme_park_imperial/lord_hethrir', 'npc_3_5', 0, 0),
  (324, 32, '', 'theme_park_imperial/lord_hethrir', 'npc_4_5', 12043, 0),
  (324, 33, '', 'theme_park_imperial/lord_hethrir', 'npc_work_5', 12044, 0),
  (324, 34, '', 'theme_park_imperial/lord_hethrir', 'npc_failure_5', 0, 0),
  (324, 35, '', 'theme_park_imperial/lord_hethrir', 'npc_reward_5', 0, 0),
  (324, 36, '', 'theme_park_imperial/lord_hethrir', 'notyet', 0, 0),
  (324, 37, '', 'theme_park_imperial/lord_hethrir', 'next', 0, 0),
  (324, 38, '', 'theme_park/messages', 'no_faction', 0, 0),
  (324, 39, '', 'theme_park_imperial/lord_hethrir', 'npc_backtowork_1', 0, 0),
  (324, 40, '', 'theme_park_imperial/lord_hethrir', 'npc_reset', 0, 0),
  (324, 41, '', 'theme_park_imperial/lord_hethrir', 'npc_work_1', 0, 0),
  (324, 42, '', 'theme_park_imperial/warning', 'not_imperial', 0, 0),
  (324, 43, '', 'theme_park_imperial/lord_hethrir', 'npc_backtowork_1', 0, 0),
  (324, 44, '', 'theme_park_imperial/lord_hethrir', 'npc_backtowork_2', 0, 0),
  (324, 45, '', 'theme_park_imperial/lord_hethrir', 'npc_backtowork_3', 0, 0),
  (324, 46, '', 'theme_park_imperial/lord_hethrir', 'npc_backtowork_4', 0, 0),
  (324, 47, '', 'theme_park_imperial/lord_hethrir', 'npc_backtowork_5', 0, 0),
  (324, 48, '', 'theme_park_imperial/lord_hethrir', 'npc_reset', 0, 0),
  (324, 49, '', 'theme_park_imperial/lord_hethrir', 'npc_reset', 0, 0),
  (324, 50, '', 'theme_park_imperial/lord_hethrir', 'npc_reset', 0, 0),
  (324, 51, '', 'theme_park_imperial/lord_hethrir', 'npc_reset', 0, 0),
  (324, 52, '', 'theme_park_imperial/lord_hethrir', 'npc_reset', 0, 0),
  (324, 53, '', 'theme_park_imperial/lord_hethrir', 'notit_1', 12045, 0),
  (324, 54, '', 'theme_park_imperial/lord_hethrir', 'notit_2', 12046, 0),
  (325, 1, '', 'theme_park_imperial/thrawn', 'npc_1_1', 12047, 0),
  (325, 2, '', 'theme_park_imperial/thrawn', 'npc_2_1', 0, 0),
  (325, 3, '', 'theme_park_imperial/thrawn', 'npc_3_1', 0, 0),
  (325, 4, '', 'theme_park_imperial/thrawn', 'npc_4_1', 12048, 0),
  (325, 5, '', 'theme_park_imperial/thrawn', 'npc_work_1', 12049, 0),
  (325, 6, '', 'theme_park_imperial/thrawn', 'npc_failure_1', 0, 0),
  (325, 7, '', 'theme_park_imperial/thrawn', 'npc_reward_1', 0, 0),
  (325, 8, '', 'theme_park_imperial/thrawn', 'npc_1_2', 12050, 0),
  (325, 9, '', 'theme_park_imperial/thrawn', 'npc_2_2', 0, 0),
  (325, 10, '', 'theme_park_imperial/thrawn', 'npc_3_2', 0, 0),
  (325, 11, '', 'theme_park_imperial/thrawn', 'npc_4_2', 12051, 0),
  (325, 12, '', 'theme_park_imperial/thrawn', 'npc_work_2', 12052, 0),
  (325, 13, '', 'theme_park_imperial/thrawn', 'npc_failure_2', 0, 0),
  (325, 14, '', 'theme_park_imperial/thrawn', 'npc_reward_2', 0, 0),
  (325, 15, '', 'theme_park_imperial/thrawn', 'npc_1_3', 12053, 0),
  (325, 16, '', 'theme_park_imperial/thrawn', 'npc_2_3', 0, 0),
  (325, 17, '', 'theme_park_imperial/thrawn', 'npc_3_3', 0, 0),
  (325, 18, '', 'theme_park_imperial/thrawn', 'npc_4_3', 12054, 0),
  (325, 19, '', 'theme_park_imperial/thrawn', 'npc_work_3', 12055, 0),
  (325, 20, '', 'theme_park_imperial/thrawn', 'npc_failure_3', 0, 0),
  (325, 21, '', 'theme_park_imperial/thrawn', 'npc_reward_3', 0, 0),
  (325, 22, '', 'theme_park_imperial/thrawn', 'npc_1_4', 12056, 0),
  (325, 23, '', 'theme_park_imperial/thrawn', 'npc_2_4', 0, 0),
  (325, 24, '', 'theme_park_imperial/thrawn', 'npc_3_4', 0, 0),
  (325, 25, '', 'theme_park_imperial/thrawn', 'npc_4_4', 12057, 0),
  (325, 26, '', 'theme_park_imperial/thrawn', 'npc_work_4', 12058, 0),
  (325, 27, '', 'theme_park_imperial/thrawn', 'npc_failure_4', 0, 0),
  (325, 28, '', 'theme_park_imperial/thrawn', 'npc_reward_4', 0, 0),
  (325, 29, '', 'theme_park_imperial/thrawn', 'npc_1_5', 12059, 0),
  (325, 30, '', 'theme_park_imperial/thrawn', 'npc_2_5', 0, 0),
  (325, 31, '', 'theme_park_imperial/thrawn', 'npc_3_5', 0, 0),
  (325, 32, '', 'theme_park_imperial/thrawn', 'npc_4_5', 12060, 0),
  (325, 33, '', 'theme_park_imperial/thrawn', 'npc_work_5', 12061, 0),
  (325, 34, '', 'theme_park_imperial/thrawn', 'npc_failure_5', 0, 0),
  (325, 35, '', 'theme_park_imperial/thrawn', 'npc_reward_5', 0, 0),
  (325, 36, '', 'theme_park_imperial/thrawn', 'npc_1_6', 12062, 0),
  (325, 37, '', 'theme_park_imperial/thrawn', 'npc_2_6', 0, 0),
  (325, 38, '', 'theme_park_imperial/thrawn', 'npc_3_6', 0, 0),
  (325, 39, '', 'theme_park_imperial/thrawn', 'npc_4_6', 12063, 0),
  (325, 40, '', 'theme_park_imperial/thrawn', 'npc_work_6', 12064, 0),
  (325, 41, '', 'theme_park_imperial/thrawn', 'npc_failure_6', 0, 0),
  (325, 42, '', 'theme_park_imperial/thrawn', 'npc_reward_6', 0, 0),
  (325, 43, '', 'theme_park_imperial/thrawn', 'notyet', 0, 0),
  (325, 44, '', 'theme_park_imperial/thrawn', 'next', 0, 0),
  (325, 45, '', 'theme_park/messages', 'no_faction', 0, 0),
  (325, 46, '', 'theme_park_imperial/thrawn', 'npc_backtowork_1', 0, 0),
  (325, 47, '', 'theme_park_imperial/thrawn', 'npc_reset_1', 0, 0),
  (325, 48, '', 'theme_park_imperial/thrawn', 'npc_work_1', 0, 0),
  (325, 49, '', 'theme_park_imperial/warning', 'not_imperial', 0, 0),
  (325, 50, '', 'theme_park_imperial/thrawn', 'npc_backtowork_1', 0, 0),
  (325, 51, '', 'theme_park_imperial/thrawn', 'npc_backtowork_2', 0, 0),
  (325, 52, '', 'theme_park_imperial/thrawn', 'npc_backtowork_3', 0, 0),
  (325, 53, '', 'theme_park_imperial/thrawn', 'npc_backtowork_4', 0, 0),
  (325, 54, '', 'theme_park_imperial/thrawn', 'npc_backtowork_5', 0, 0),
  (325, 55, '', 'theme_park_imperial/thrawn', 'npc_backtowork_6', 0, 0),
  (325, 56, '', 'theme_park_imperial/thrawn', 'npc_reset_1', 0, 0),
  (325, 57, '', 'theme_park_imperial/thrawn', 'npc_reset_2', 0, 0),
  (325, 58, '', 'theme_park_imperial/thrawn', 'npc_reset_3', 0, 0),
  (325, 59, '', 'theme_park_imperial/thrawn', 'npc_reset_4', 0, 0),
  (325, 60, '', 'theme_park_imperial/thrawn', 'npc_reset_5', 0, 0),
  (325, 61, '', 'theme_park_imperial/thrawn', 'npc_reset_6', 0, 0),
  (325, 62, '', 'theme_park_imperial/thrawn', 'notit_2', 12065, 0),
  (325, 63, '', 'theme_park_imperial/thrawn', 'notit_4', 12066, 0),
  (325, 64, '', 'theme_park_imperial/thrawn', 'notit_5', 12067, 0),
  (326, 1, '', 'theme_park_imperial/veers', 'npc_1_1', 12068, 0),
  (326, 2, '', 'theme_park_imperial/veers', 'npc_2_1', 0, 0),
  (326, 3, '', 'theme_park_imperial/veers', 'npc_3_1', 0, 0),
  (326, 4, '', 'theme_park_imperial/veers', 'npc_4_1', 12069, 0),
  (326, 5, '', 'theme_park_imperial/veers', 'npc_work_1', 12070, 0),
  (326, 6, '', 'theme_park_imperial/veers', 'npc_failure_1', 0, 0),
  (326, 7, '', 'theme_park_imperial/veers', 'npc_reward_1', 0, 0),
  (326, 8, '', 'theme_park_imperial/veers', 'npc_1_2', 12071, 0),
  (326, 9, '', 'theme_park_imperial/veers', 'npc_2_2', 0, 0),
  (326, 10, '', 'theme_park_imperial/veers', 'npc_3_2', 0, 0),
  (326, 11, '', 'theme_park_imperial/veers', 'npc_4_2', 12072, 0),
  (326, 12, '', 'theme_park_imperial/veers', 'npc_work_2', 12073, 0),
  (326, 13, '', 'theme_park_imperial/veers', 'npc_failure_2', 0, 0),
  (326, 14, '', 'theme_park_imperial/veers', 'npc_reward_2', 0, 0),
  (326, 15, '', 'theme_park_imperial/veers', 'npc_1_3', 12074, 0),
  (326, 16, '', 'theme_park_imperial/veers', 'npc_2_3', 0, 0),
  (326, 17, '', 'theme_park_imperial/veers', 'npc_3_3', 0, 0),
  (326, 18, '', 'theme_park_imperial/veers', 'npc_4_3', 12075, 0),
  (326, 19, '', 'theme_park_imperial/veers', 'npc_work_3', 12076, 0),
  (326, 20, '', 'theme_park_imperial/veers', 'npc_failure_3', 0, 0),
  (326, 21, '', 'theme_park_imperial/veers', 'npc_reward_3', 0, 0),
  (326, 22, '', 'theme_park_imperial/veers', 'npc_1_4', 12077, 0),
  (326, 23, '', 'theme_park_imperial/veers', 'npc_2_4', 0, 0),
  (326, 24, '', 'theme_park_imperial/veers', 'npc_3_4', 0, 0),
  (326, 25, '', 'theme_park_imperial/veers', 'npc_4_4', 12078, 0),
  (326, 26, '', 'theme_park_imperial/veers', 'npc_work_4', 12079, 0),
  (326, 27, '', 'theme_park_imperial/veers', 'npc_failure_4', 0, 0),
  (326, 28, '', 'theme_park_imperial/veers', 'npc_reward_4', 0, 0),
  (326, 29, '', 'theme_park_imperial/veers', 'npc_1_5', 12080, 0),
  (326, 30, '', 'theme_park_imperial/veers', 'npc_2_5', 0, 0),
  (326, 31, '', 'theme_park_imperial/veers', 'npc_3_5', 0, 0),
  (326, 32, '', 'theme_park_imperial/veers', 'npc_4_5', 12081, 0),
  (326, 33, '', 'theme_park_imperial/veers', 'npc_work_5', 12082, 0),
  (326, 34, '', 'theme_park_imperial/veers', 'npc_failure_5', 0, 0),
  (326, 35, '', 'theme_park_imperial/veers', 'npc_reward_5', 0, 0),
  (326, 36, '', 'theme_park_imperial/veers', 'notyet', 0, 0),
  (326, 37, '', 'theme_park_imperial/veers', 'next', 0, 0),
  (326, 38, '', 'theme_park/messages', 'no_faction', 0, 0),
  (326, 39, '', 'theme_park_imperial/veers', 'npc_backtowork_1', 0, 0),
  (326, 40, '', 'theme_park_imperial/veers', 'npc_reset_1', 0, 0),
  (326, 41, '', 'theme_park_imperial/veers', 'npc_work_1', 0, 0),
  (326, 42, '', 'theme_park_imperial/warning', 'not_imperial', 0, 0),
  (326, 43, '', 'theme_park_imperial/veers', 'npc_backtowork_1', 0, 0),
  (326, 44, '', 'theme_park_imperial/veers', 'npc_backtowork_2', 0, 0),
  (326, 45, '', 'theme_park_imperial/veers', 'npc_backtowork_3', 0, 0),
  (326, 46, '', 'theme_park_imperial/veers', 'npc_backtowork_4', 0, 0),
  (326, 47, '', 'theme_park_imperial/veers', 'npc_backtowork_5', 0, 0),
  (326, 48, '', 'theme_park_imperial/veers', 'npc_reset_1', 0, 0),
  (326, 49, '', 'theme_park_imperial/veers', 'npc_reset_2', 0, 0),
  (326, 50, '', 'theme_park_imperial/veers', 'npc_reset_3', 0, 0),
  (326, 51, '', 'theme_park_imperial/veers', 'npc_reset_4', 0, 0),
  (326, 52, '', 'theme_park_imperial/veers', 'npc_reset_5', 0, 0),
  (326, 53, '', 'theme_park_imperial/veers', 'notit', 12083, 0),
  (326, 54, '', 'theme_park_imperial/veers', 'notit', 12084, 0),
  (327, 1, '', 'theme_park_imperial/emperor', 'npc_1_1', 12085, 0),
  (327, 2, '', 'theme_park_imperial/emperor', 'npc_2_1', 0, 0),
  (327, 3, '', 'theme_park_imperial/emperor', 'npc_3_1', 0, 0),
  (327, 4, '', 'theme_park_imperial/emperor', 'npc_4_1', 12086, 0),
  (327, 5, '', 'theme_park_imperial/emperor', 'npc_work_1', 12087, 0),
  (327, 6, '', 'theme_park_imperial/emperor', 'npc_failure_1', 0, 0),
  (327, 7, '', 'theme_park_imperial/emperor', 'npc_reward_1', 0, 0),
  (327, 8, '', 'theme_park_imperial/emperor', 'npc_1_2', 12088, 0),
  (327, 9, '', 'theme_park_imperial/emperor', 'npc_2_2', 0, 0),
  (327, 10, '', 'theme_park_imperial/emperor', 'npc_3_2', 0, 0),
  (327, 11, '', 'theme_park_imperial/emperor', 'npc_4_2', 12089, 0),
  (327, 12, '', 'theme_park_imperial/emperor', 'npc_work_2', 12090, 0),
  (327, 13, '', 'theme_park_imperial/emperor', 'npc_failure_2', 0, 0),
  (327, 14, '', 'theme_park_imperial/emperor', 'npc_reward_2', 0, 0),
  (327, 15, '', 'theme_park_imperial/emperor', 'npc_1_3', 12091, 0),
  (327, 16, '', 'theme_park_imperial/emperor', 'npc_2_3', 0, 0),
  (327, 17, '', 'theme_park_imperial/emperor', 'npc_3_3', 0, 0),
  (327, 18, '', 'theme_park_imperial/emperor', 'npc_4_3', 12092, 0),
  (327, 19, '', 'theme_park_imperial/emperor', 'npc_work_3', 12093, 0),
  (327, 20, '', 'theme_park_imperial/emperor', 'npc_failure_3', 0, 0),
  (327, 21, '', 'theme_park_imperial/emperor', 'npc_reward_3', 0, 0),
  (327, 22, '', 'theme_park_imperial/emperor', 'npc_1_4', 12094, 0),
  (327, 23, '', 'theme_park_imperial/emperor', 'npc_2_4', 0, 0),
  (327, 24, '', 'theme_park_imperial/emperor', 'npc_3_4', 0, 0),
  (327, 25, '', 'theme_park_imperial/emperor', 'npc_4_4', 12095, 0),
  (327, 26, '', 'theme_park_imperial/emperor', 'npc_work_4', 12096, 0),
  (327, 27, '', 'theme_park_imperial/emperor', 'npc_failure_4', 0, 0),
  (327, 28, '', 'theme_park_imperial/emperor', 'npc_reward_4', 0, 0),
  (327, 29, '', 'theme_park_imperial/emperor', 'npc_1_5', 12097, 0),
  (327, 30, '', 'theme_park_imperial/emperor', 'npc_2_5', 0, 0),
  (327, 31, '', 'theme_park_imperial/emperor', 'npc_3_5', 0, 0),
  (327, 32, '', 'theme_park_imperial/emperor', 'npc_4_5', 12098, 0),
  (327, 33, '', 'theme_park_imperial/emperor', 'npc_work_5', 12099, 0),
  (327, 34, '', 'theme_park_imperial/emperor', 'npc_failure_5', 0, 0),
  (327, 35, '', 'theme_park_imperial/emperor', 'npc_reward_5', 0, 0),
  (327, 36, '', 'theme_park_imperial/emperor', 'npc_1_6', 12100, 0),
  (327, 37, '', 'theme_park_imperial/emperor', 'npc_2_6', 0, 0),
  (327, 38, '', 'theme_park_imperial/emperor', 'npc_3_6', 0, 0),
  (327, 39, '', 'theme_park_imperial/emperor', 'npc_4_6', 12101, 0),
  (327, 40, '', 'theme_park_imperial/emperor', 'npc_work_6', 12102, 0),
  (327, 41, '', 'theme_park_imperial/emperor', 'npc_failure_6', 0, 0),
  (327, 42, '', 'theme_park_imperial/emperor', 'npc_reward_6', 0, 0),
  (327, 43, '', 'theme_park_imperial/emperor', 'npc_1_7', 12103, 0),
  (327, 44, '', 'theme_park_imperial/emperor', 'npc_2_7', 0, 0),
  (327, 45, '', 'theme_park_imperial/emperor', 'npc_3_7', 0, 0),
  (327, 46, '', 'theme_park_imperial/emperor', 'npc_4_7', 12104, 0),
  (327, 47, '', 'theme_park_imperial/emperor', 'npc_work_7', 12105, 0),
  (327, 48, '', 'theme_park_imperial/emperor', 'npc_failure_7', 0, 0),
  (327, 49, '', 'theme_park_imperial/emperor', 'npc_reward_7', 0, 0),
  (327, 50, '', 'theme_park_imperial/emperor', 'notyet', 0, 0),
  (327, 51, '', 'theme_park_imperial/emperor', 'next', 0, 0),
  (327, 52, '', 'theme_park/messages', 'no_faction', 0, 0),
  (327, 53, '', 'theme_park_imperial/emperor', 'npc_backtowork_1', 0, 0),
  (327, 54, '', 'theme_park_imperial/emperor', 'npc_reset_1', 0, 0),
  (327, 55, '', 'theme_park_imperial/emperor', 'npc_work_1', 0, 0),
  (327, 56, '', 'theme_park_imperial/warning', 'not_imperial', 0, 0),
  (327, 57, '', 'theme_park_imperial/emperor', 'npc_backtowork_1', 0, 0),
  (327, 58, '', 'theme_park_imperial/emperor', 'npc_backtowork_2', 0, 0),
  (327, 59, '', 'theme_park_imperial/emperor', 'npc_backtowork_3', 0, 0),
  (327, 60, '', 'theme_park_imperial/emperor', 'npc_backtowork_4', 0, 0),
  (327, 61, '', 'theme_park_imperial/emperor', 'npc_backtowork_5', 0, 0),
  (327, 62, '', 'theme_park_imperial/emperor', 'npc_backtowork_6', 0, 0),
  (327, 63, '', 'theme_park_imperial/emperor', 'npc_backtowork_7', 0, 0),
  (327, 64, '', 'theme_park_imperial/emperor', 'npc_reset_1', 0, 0),
  (327, 65, '', 'theme_park_imperial/emperor', 'npc_reset_2', 0, 0),
  (327, 66, '', 'theme_park_imperial/emperor', 'npc_reset_3', 0, 0),
  (327, 67, '', 'theme_park_imperial/emperor', 'npc_reset_4', 0, 0),
  (327, 68, '', 'theme_park_imperial/emperor', 'npc_reset_5', 0, 0),
  (327, 69, '', 'theme_park_imperial/emperor', 'npc_reset_6', 0, 0),
  (327, 70, '', 'theme_park_imperial/emperor', 'npc_reset_7', 0, 0),
  (327, 71, '', 'theme_park_imperial/emperor', 'notit_5', 12106, 0),
  (328, 1, '', 'theme_park_imperial/darth_vader', 'npc_1_1', 12107, 0),
  (328, 2, '', 'theme_park_imperial/darth_vader', 'npc_2_1', 0, 0),
  (328, 3, '', 'theme_park_imperial/darth_vader', 'npc_3_1', 0, 0),
  (328, 4, '', 'theme_park_imperial/darth_vader', 'npc_4_1', 12108, 0),
  (328, 5, '', 'theme_park_imperial/darth_vader', 'npc_work_1', 12109, 0),
  (328, 6, '', 'theme_park_imperial/darth_vader', 'npc_failure_1', 0, 0),
  (328, 7, '', 'theme_park_imperial/darth_vader', 'npc_reward_1', 0, 0),
  (328, 8, '', 'theme_park_imperial/darth_vader', 'npc_1_2', 12110, 0),
  (328, 9, '', 'theme_park_imperial/darth_vader', 'npc_2_2', 0, 0),
  (328, 10, '', 'theme_park_imperial/darth_vader', 'npc_3_2', 0, 0),
  (328, 11, '', 'theme_park_imperial/darth_vader', 'npc_4_2', 12111, 0),
  (328, 12, '', 'theme_park_imperial/darth_vader', 'npc_work_2', 12112, 0),
  (328, 13, '', 'theme_park_imperial/darth_vader', 'npc_failure_2', 0, 0),
  (328, 14, '', 'theme_park_imperial/darth_vader', 'npc_reward_2', 0, 0),
  (328, 15, '', 'theme_park_imperial/darth_vader', 'npc_1_3', 12113, 0),
  (328, 16, '', 'theme_park_imperial/darth_vader', 'npc_2_3', 0, 0),
  (328, 17, '', 'theme_park_imperial/darth_vader', 'npc_3_3', 0, 0),
  (328, 18, '', 'theme_park_imperial/darth_vader', 'npc_4_3', 12114, 0),
  (328, 19, '', 'theme_park_imperial/darth_vader', 'npc_work_3', 12115, 0),
  (328, 20, '', 'theme_park_imperial/darth_vader', 'npc_failure_3', 0, 0),
  (328, 21, '', 'theme_park_imperial/darth_vader', 'npc_reward_3', 0, 0),
  (328, 22, '', 'theme_park_imperial/darth_vader', 'npc_1_4', 12116, 0),
  (328, 23, '', 'theme_park_imperial/darth_vader', 'npc_2_4', 0, 0),
  (328, 24, '', 'theme_park_imperial/darth_vader', 'npc_3_4', 0, 0),
  (328, 25, '', 'theme_park_imperial/darth_vader', 'npc_4_4', 12117, 0),
  (328, 26, '', 'theme_park_imperial/darth_vader', 'npc_work_4', 12118, 0),
  (328, 27, '', 'theme_park_imperial/darth_vader', 'npc_failure_4', 0, 0),
  (328, 28, '', 'theme_park_imperial/darth_vader', 'npc_reward_4', 0, 0),
  (328, 29, '', 'theme_park_imperial/darth_vader', 'npc_1_5', 12119, 0),
  (328, 30, '', 'theme_park_imperial/darth_vader', 'npc_2_5', 0, 0),
  (328, 31, '', 'theme_park_imperial/darth_vader', 'npc_3_5', 0, 0),
  (328, 32, '', 'theme_park_imperial/darth_vader', 'npc_4_5', 12120, 0),
  (328, 33, '', 'theme_park_imperial/darth_vader', 'npc_work_5', 12121, 0),
  (328, 34, '', 'theme_park_imperial/darth_vader', 'npc_failure_5', 0, 0),
  (328, 35, '', 'theme_park_imperial/darth_vader', 'npc_reward_5', 0, 0),
  (328, 36, '', 'theme_park_imperial/darth_vader', 'npc_1_6', 12122, 0),
  (328, 37, '', 'theme_park_imperial/darth_vader', 'npc_2_6', 0, 0),
  (328, 38, '', 'theme_park_imperial/darth_vader', 'npc_3_6', 0, 0),
  (328, 39, '', 'theme_park_imperial/darth_vader', 'npc_4_6', 12123, 0),
  (328, 40, '', 'theme_park_imperial/darth_vader', 'npc_work_6', 12124, 0),
  (328, 41, '', 'theme_park_imperial/darth_vader', 'npc_failure_6', 0, 0),
  (328, 42, '', 'theme_park_imperial/darth_vader', 'npc_reward_6', 0, 0),
  (328, 43, '', 'theme_park_imperial/darth_vader', 'notyet', 0, 0),
  (328, 44, '', 'theme_park_imperial/darth_vader', 'next', 0, 0),
  (328, 45, '', 'theme_park/messages', 'no_faction', 0, 0),
  (328, 46, '', 'theme_park_imperial/darth_vader', 'npc_backtowork_1', 0, 0),
  (328, 47, '', 'theme_park_imperial/darth_vader', 'npc_reset', 0, 0),
  (328, 48, '', 'theme_park_imperial/darth_vader', 'npc_work_1', 0, 0),
  (328, 49, '', 'theme_park_imperial/warning', 'not_imperial', 0, 0),
  (328, 50, '', 'theme_park_imperial/darth_vader', 'npc_backtowork_1', 0, 0),
  (328, 51, '', 'theme_park_imperial/darth_vader', 'npc_backtowork_2', 0, 0),
  (328, 52, '', 'theme_park_imperial/darth_vader', 'npc_backtowork_3', 0, 0),
  (328, 53, '', 'theme_park_imperial/darth_vader', 'npc_backtowork_4', 0, 0),
  (328, 54, '', 'theme_park_imperial/darth_vader', 'npc_backtowork_5', 0, 0),
  (328, 55, '', 'theme_park_imperial/darth_vader', 'npc_backtowork_6', 0, 0),
  (328, 56, '', 'theme_park_imperial/darth_vader', 'npc_reset', 0, 0),
  (328, 57, '', 'theme_park_imperial/darth_vader', 'npc_reset', 0, 0),
  (328, 58, '', 'theme_park_imperial/darth_vader', 'npc_reset', 0, 0),
  (328, 59, '', 'theme_park_imperial/darth_vader', 'npc_reset', 0, 0),
  (328, 60, '', 'theme_park_imperial/darth_vader', 'npc_reset', 0, 0),
  (328, 61, '', 'theme_park_imperial/darth_vader', 'npc_reset', 0, 0),
  (328, 62, '', 'theme_park_imperial/darth_vader', 'notit_1', 12125, 0),
  (328, 63, '', 'theme_park_imperial/darth_vader', 'notit_2', 12126, 0),
  (328, 64, '', 'theme_park_imperial/darth_vader', 'notit_3', 12127, 0),
  (328, 65, '', 'theme_park_imperial/darth_vader', 'notit_4', 12128, 0),
  (328, 66, '', 'theme_park_imperial/darth_vader', 'notit_6', 12129, 0),
  (321, 1, '', 'conversation/theme_park_record_keeper_imperial', 's_8886fdb', 0, 0),
  (321, 2, '', 'conversation/theme_park_record_keeper_imperial', 's_5c8a1b58', 12130, 0),
  (321, 3, '', 'conversation/theme_park_record_keeper_imperial', 's_b193a14c', 12131, 0),
  (321, 4, '', 'conversation/theme_park_record_keeper_imperial', 's_f1105bbd', 0, 0),
  (321, 5, '', 'conversation/theme_park_record_keeper_imperial', 's_ac97bdc2', 12132, 0),
  (321, 6, '', 'conversation/theme_park_record_keeper_imperial', 's_ea196d60', 0, 0),
  (321, 7, '', 'conversation/theme_park_record_keeper_imperial', 's_37160714', 12133, 0),
  (321, 8, '', 'conversation/theme_park_record_keeper_imperial', 's_cc3c10d2', 0, 0),
  (321, 9, '', 'conversation/theme_park_record_keeper_imperial', 's_f2538a47', 0, 0),
  (321, 10, '', 'conversation/theme_park_record_keeper_imperial', 's_ce56f943', 12134, 0),
  (321, 11, '', 'conversation/theme_park_record_keeper_imperial', 's_2380d732', 12135, 0);

-- the givers, the record keeper and who else is there
INSERT IGNORE INTO persistent_npcs (id, parentId, family, type, firstName, lastName, posture, moodId, state, cl, faction, oX, oY, oZ, oW, x, y, z, planet_id, stf_variable_id, stf_file_id, scale) VALUES
  (47513093001, 1418873, 13, 'object/mobile/shared_theme_park_record_keeper_imperial.iff', 'Wurson', 'Harro', 0, 0, 0, 1, 3, 0, 0.0, 0, 1.0, 32.7, 0.2, -36.5, 5, '', 'mob/creature_names', 1),
  (47513093003, 1418872, 13, 'object/mobile/shared_kaja_orzee.iff', 'Kaja', 'Or''Zee', 0, 0, 0, 1, 3, 0, 0.0, 0, 1.0, 3, 0.2, -14, 5, 'kaja_orzee', 'mob/creature_names', 1),
  (47513093005, 1418875, 13, 'object/mobile/shared_loam_redge.iff', NULL, NULL, 0, 0, 0, 1, 3, 0, 0.435, 0, 0.9004, 19.8, 0.2, -42, 5, 'loam_redge', 'mob/creature_names', 1),
  (47513093007, 1418876, 13, 'object/mobile/shared_lord_hethrir.iff', NULL, NULL, 0, 0, 0, 1, 3, 0, -0.2474, 0, 0.9689, 5.1, 0.2, -41.4, 5, 'lord_hethrir', 'mob/creature_names', 1),
  (47513093009, 0, 13, 'object/mobile/naboo_npc/shared_thrawn.iff', 'Captain', 'Thrawn', 0, 0, 0, 1, 3, 0, 0.8699, 0, 0.4932, 2370.4, 291.9, -3925.1, 5, '', 'mob/creature_names', 1),
  (47513093011, 0, 13, 'object/mobile/naboo_npc/shared_veers.iff', 'Colonel', 'Veers', 0, 0, 0, 1, 3, 0, 0.4676, 0, -0.8839, 2372.0, 291.9, -3926.4, 5, '', 'mob/creature_names', 1),
  (47513093013, 1418886, 13, 'object/mobile/shared_palpatine.iff', NULL, NULL, 0, 0, 0, 1, 3, 0, 1.0, 0, 0.0008, 13, 21, -25.5, 5, 'palpatine', 'mob/creature_names', 1),
  (47513093015, 1418884, 13, 'object/mobile/shared_darth_vader.iff', NULL, NULL, 0, 0, 0, 1, 3, 0, 0.7068, 0, 0.7074, -56.8, 0.2, -24.1, 5, 'darth_vader', 'mob/creature_names', 1),
  (47513093017, 1418874, 2, 'object/mobile/shared_emperor_royal_guard.iff', NULL, NULL, 0, 0, 0, 1, 3, 0, 0.0, 0, 1.0, 11, 0.2, -30.8, 5, 'emperor_royal_guard', 'mob/creature_names', 1),
  (47513093019, 1418874, 2, 'object/mobile/shared_emperor_royal_guard.iff', NULL, NULL, 0, 0, 0, 1, 3, 0, 0.0, 0, 1.0, 15, 0.2, -30.8, 5, 'emperor_royal_guard', 'mob/creature_names', 1),
  (47513093021, 1418886, 2, 'object/mobile/shared_emperor_royal_guard.iff', NULL, NULL, 0, 0, 0, 1, 3, 0, 1.0, 0, 0.0008, 10.8, 20, -27.4, 5, 'emperor_royal_guard', 'mob/creature_names', 1),
  (47513093023, 1418886, 2, 'object/mobile/shared_emperor_royal_guard.iff', NULL, NULL, 0, 0, 0, 1, 3, 0, 1.0, 0, 0.0008, 15.2, 20, -27.4, 5, 'emperor_royal_guard', 'mob/creature_names', 1),
  (47513093025, 1418876, 2, 'object/mobile/shared_ra7_bug_droid.iff', NULL, NULL, 0, 0, 0, 1, 3, 0, 0.3894, 0, 0.9211, 2.5, 0.2, -43, 5, 'ra7_bug_droid', 'mob/creature_names', 1),
  (47513093027, 1418884, 2, 'object/mobile/shared_dressed_stormtrooper_m.iff', NULL, NULL, 0, 0, 0, 1, 3, 0, 0.5646, 0, 0.8253, -42.5, 0.2, -20.5, 5, 'stormtrooper', 'mob/creature_names', 1),
  (47513093029, 1418884, 2, 'object/mobile/shared_dressed_stormtrooper_m.iff', NULL, NULL, 0, 0, 0, 1, 3, 0, 0.8134, 0, 0.5817, -42.5, 0.2, -27.5, 5, 'stormtrooper', 'mob/creature_names', 1),
  (47513093031, 1418874, 2, 'object/mobile/shared_dressed_stormtrooper_m.iff', NULL, NULL, 0, 0, 0, 1, 3, 0, 0.6052, 0, 0.7961, 4, 0.2, -24, 5, 'stormtrooper', 'mob/creature_names', 1),
  (47513093033, 1418874, 2, 'object/mobile/shared_dressed_stormtrooper_m.iff', NULL, NULL, 0, 0, 0, 1, 3, 0, -0.7833, 0, 0.6216, 5.4, 0.2, -23.8, 5, 'stormtrooper', 'mob/creature_names', 1),
  (47513093035, 1418879, 2, 'object/mobile/shared_mouse_droid.iff', NULL, NULL, 0, 0, 0, 1, 3, 0, 0.7068, 0, 0.7074, -30, 0.2, -12.5, 5, 'mouse_droid', 'mob/creature_names', 1),
  (47513093037, 0, 2, 'object/mobile/shared_atst.iff', NULL, NULL, 0, 0, 0, 1, 3, 0, 0.7208, 0, 0.6931, 2441.8, 291.9, -3921.6, 5, 'at_st', 'mob/creature_names', 1),
  (47513093039, 0, 2, 'object/mobile/shared_atst.iff', NULL, NULL, 0, 0, 0, 1, 3, 0, 0.5688, 0, 0.8225, 2447.2, 291.9, -3955.2, 5, 'at_st', 'mob/creature_names', 1);

INSERT INTO persistent_npc_attributes (npc_id, attribute_id, value, `order`)
  SELECT v.owner, a.id, v.value, 0 FROM (
    SELECT 47513093001 AS owner, 'base_conversation' AS name, '321' AS value
    UNION ALL SELECT 47513093003, 'base_conversation', '322'
    UNION ALL SELECT 47513093005, 'base_conversation', '323'
    UNION ALL SELECT 47513093007, 'base_conversation', '324'
    UNION ALL SELECT 47513093009, 'base_conversation', '325'
    UNION ALL SELECT 47513093011, 'base_conversation', '326'
    UNION ALL SELECT 47513093013, 'base_conversation', '327'
    UNION ALL SELECT 47513093015, 'base_conversation', '328'
    UNION ALL SELECT 47513093003, 'quest_sign', '1'
    UNION ALL SELECT 47513093005, 'quest_sign', '1'
    UNION ALL SELECT 47513093007, 'quest_sign', '1'
    UNION ALL SELECT 47513093009, 'quest_sign', '1'
    UNION ALL SELECT 47513093011, 'quest_sign', '1'
    UNION ALL SELECT 47513093013, 'quest_sign', '1'
    UNION ALL SELECT 47513093015, 'quest_sign', '1'
  ) v INNER JOIN attributes a ON (a.name = v.name)
  WHERE NOT EXISTS (SELECT 1 FROM persistent_npc_attributes t WHERE t.npc_id = v.owner AND t.attribute_id = a.id);

-- the guards outside: a post each, as the towns' garrisons (migration 107)
INSERT IGNORE INTO spawns (id, spawn_x, spawn_z, spawn_width, spawn_length, spawn_planet, spawn_density) VALUES
  (938, 0, 0, 1, 1, 5, 1);

SET @parks_checks = @@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS = 0;

INSERT IGNORE INTO creature_groups (id, creature_group_id, creature_id) VALUES
  (9101, 9101, 12237),
  (9102, 9102, 12238);

INSERT IGNORE INTO lairs (id, creature_spawn_region, family, faction, lair_template, creature_group, count, spawn_x, spawn_y, spawn_z, spawn_dir_Y, spawn_dir_W) VALUES
  (9101, 938, 9, 1, 7000, 9102, 1, 2416.0, 291.9, -3937.9, 0.648, 0.7616),
  (9102, 938, 9, 1, 7000, 9102, 1, 2417.6, 291.9, -3947.8, 0.648, 0.7616),
  (9103, 938, 9, 1, 7000, 9101, 1, 2433.0, 291.9, -3930.1, 0.648, 0.7616),
  (9104, 938, 9, 1, 7000, 9101, 1, 2436.2, 291.9, -3949.9, 0.648, 0.7616),
  (9105, 938, 9, 1, 7000, 9102, 1, 2421.7, 291.9, -3910.7, 0.648, 0.7616),
  (9106, 938, 9, 1, 7000, 9102, 1, 2431.7, 291.9, -3971.9, 0.648, 0.7616);

INSERT IGNORE INTO lair_attributes (id, lair_id, attribute_id, value, `order`)
  SELECT v.id, v.owner, a.id, v.value, 0 FROM (
    SELECT 140001 AS id, 9101 AS owner, 'lair_fix_position' AS name, '1' AS value
    UNION ALL SELECT 140002, 9101, 'lair_at_poi', '1'
    UNION ALL SELECT 140003, 9101, 'lair_invisible', '1'
    UNION ALL SELECT 140004, 9101, 'lair_wave_size', '1'
    UNION ALL SELECT 140005, 9101, 'lair_passive_waves', '1'
    UNION ALL SELECT 140006, 9101, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 140007, 9101, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 140008, 9101, 'lair_creatures_respawn_delay', '300000'
    UNION ALL SELECT 140009, 9101, 'creature_xp', '0'
    UNION ALL SELECT 140010, 9101, 'creature_health', '1000'
    UNION ALL SELECT 140011, 9101, 'creature_strength', '1000'
    UNION ALL SELECT 140012, 9101, 'creature_constitution', '1000'
    UNION ALL SELECT 140013, 9102, 'lair_fix_position', '1'
    UNION ALL SELECT 140014, 9102, 'lair_at_poi', '1'
    UNION ALL SELECT 140015, 9102, 'lair_invisible', '1'
    UNION ALL SELECT 140016, 9102, 'lair_wave_size', '1'
    UNION ALL SELECT 140017, 9102, 'lair_passive_waves', '1'
    UNION ALL SELECT 140018, 9102, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 140019, 9102, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 140020, 9102, 'lair_creatures_respawn_delay', '300000'
    UNION ALL SELECT 140021, 9102, 'creature_xp', '0'
    UNION ALL SELECT 140022, 9102, 'creature_health', '1000'
    UNION ALL SELECT 140023, 9102, 'creature_strength', '1000'
    UNION ALL SELECT 140024, 9102, 'creature_constitution', '1000'
    UNION ALL SELECT 140025, 9103, 'lair_fix_position', '1'
    UNION ALL SELECT 140026, 9103, 'lair_at_poi', '1'
    UNION ALL SELECT 140027, 9103, 'lair_invisible', '1'
    UNION ALL SELECT 140028, 9103, 'lair_wave_size', '1'
    UNION ALL SELECT 140029, 9103, 'lair_passive_waves', '1'
    UNION ALL SELECT 140030, 9103, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 140031, 9103, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 140032, 9103, 'lair_creatures_respawn_delay', '300000'
    UNION ALL SELECT 140033, 9103, 'creature_xp', '0'
    UNION ALL SELECT 140034, 9103, 'creature_health', '1000'
    UNION ALL SELECT 140035, 9103, 'creature_strength', '1000'
    UNION ALL SELECT 140036, 9103, 'creature_constitution', '1000'
    UNION ALL SELECT 140037, 9104, 'lair_fix_position', '1'
    UNION ALL SELECT 140038, 9104, 'lair_at_poi', '1'
    UNION ALL SELECT 140039, 9104, 'lair_invisible', '1'
    UNION ALL SELECT 140040, 9104, 'lair_wave_size', '1'
    UNION ALL SELECT 140041, 9104, 'lair_passive_waves', '1'
    UNION ALL SELECT 140042, 9104, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 140043, 9104, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 140044, 9104, 'lair_creatures_respawn_delay', '300000'
    UNION ALL SELECT 140045, 9104, 'creature_xp', '0'
    UNION ALL SELECT 140046, 9104, 'creature_health', '1000'
    UNION ALL SELECT 140047, 9104, 'creature_strength', '1000'
    UNION ALL SELECT 140048, 9104, 'creature_constitution', '1000'
    UNION ALL SELECT 140049, 9105, 'lair_fix_position', '1'
    UNION ALL SELECT 140050, 9105, 'lair_at_poi', '1'
    UNION ALL SELECT 140051, 9105, 'lair_invisible', '1'
    UNION ALL SELECT 140052, 9105, 'lair_wave_size', '1'
    UNION ALL SELECT 140053, 9105, 'lair_passive_waves', '1'
    UNION ALL SELECT 140054, 9105, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 140055, 9105, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 140056, 9105, 'lair_creatures_respawn_delay', '300000'
    UNION ALL SELECT 140057, 9105, 'creature_xp', '0'
    UNION ALL SELECT 140058, 9105, 'creature_health', '1000'
    UNION ALL SELECT 140059, 9105, 'creature_strength', '1000'
    UNION ALL SELECT 140060, 9105, 'creature_constitution', '1000'
    UNION ALL SELECT 140061, 9106, 'lair_fix_position', '1'
    UNION ALL SELECT 140062, 9106, 'lair_at_poi', '1'
    UNION ALL SELECT 140063, 9106, 'lair_invisible', '1'
    UNION ALL SELECT 140064, 9106, 'lair_wave_size', '1'
    UNION ALL SELECT 140065, 9106, 'lair_passive_waves', '1'
    UNION ALL SELECT 140066, 9106, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 140067, 9106, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 140068, 9106, 'lair_creatures_respawn_delay', '300000'
    UNION ALL SELECT 140069, 9106, 'creature_xp', '0'
    UNION ALL SELECT 140070, 9106, 'creature_health', '1000'
    UNION ALL SELECT 140071, 9106, 'creature_strength', '1000'
    UNION ALL SELECT 140072, 9106, 'creature_constitution', '1000'
  ) v INNER JOIN attributes a ON (a.name = v.name);

SET FOREIGN_KEY_CHECKS = @parks_checks;

-- the jobs: anybody of that side begins, whatever the standing (players of 2004 did so with little over the 200 that a member has)
INSERT IGNORE INTO quest_series (series, planet_id, faction, standing, building_id, x, y, z, home_name, keeper_conversation, done_message, members, keeper_partly, keeper_stranger) VALUES
  ('emperors_retreat', 5, 'imperial', 0, 1418871, 2416.8, 291.9, -3942.9, '@theme_park_imperial/kaja_orzee:return_waypoint_name_1', 321, 'imperial_completion_message', 1, 5, 8);

INSERT IGNORE INTO quest_givers (giver_id, series, place, conversation_id, text_file, planet_id, building_id, x, y, z, home_name) VALUES
  (121, 'emperors_retreat', 1, 322, 'theme_park_imperial/kaja_orzee', NULL, NULL, NULL, NULL, NULL, NULL),
  (122, 'emperors_retreat', 2, 323, 'theme_park_imperial/loam_redge', NULL, NULL, NULL, NULL, NULL, NULL),
  (123, 'emperors_retreat', 3, 324, 'theme_park_imperial/lord_hethrir', NULL, NULL, NULL, NULL, NULL, NULL),
  (124, 'emperors_retreat', 4, 325, 'theme_park_imperial/thrawn', NULL, NULL, NULL, NULL, NULL, NULL),
  (125, 'emperors_retreat', 5, 326, 'theme_park_imperial/veers', NULL, NULL, NULL, NULL, NULL, NULL),
  (126, 'emperors_retreat', 6, 327, 'theme_park_imperial/emperor', NULL, NULL, NULL, NULL, NULL, NULL),
  (127, 'emperors_retreat', 7, 328, 'theme_park_imperial/darth_vader', NULL, NULL, NULL, NULL, NULL, NULL);

INSERT IGNORE INTO quest_definitions (quest_id, name) VALUES
  (351, 'emperors_retreat_1'),
  (352, 'emperors_retreat_2'),
  (353, 'emperors_retreat_3'),
  (354, 'emperors_retreat_4'),
  (355, 'emperors_retreat_5'),
  (356, 'emperors_retreat_6'),
  (357, 'emperors_retreat_7'),
  (358, 'emperors_retreat_8'),
  (359, 'emperors_retreat_9'),
  (360, 'emperors_retreat_10'),
  (361, 'emperors_retreat_11'),
  (362, 'emperors_retreat_12'),
  (363, 'emperors_retreat_13'),
  (364, 'emperors_retreat_14'),
  (365, 'emperors_retreat_15'),
  (366, 'emperors_retreat_16'),
  (367, 'emperors_retreat_17'),
  (368, 'emperors_retreat_18'),
  (369, 'emperors_retreat_19'),
  (370, 'emperors_retreat_20'),
  (371, 'emperors_retreat_21'),
  (372, 'emperors_retreat_22'),
  (373, 'emperors_retreat_23'),
  (374, 'emperors_retreat_24'),
  (375, 'emperors_retreat_25'),
  (376, 'emperors_retreat_26'),
  (377, 'emperors_retreat_27'),
  (378, 'emperors_retreat_28'),
  (379, 'emperors_retreat_29'),
  (380, 'emperors_retreat_30'),
  (381, 'emperors_retreat_31'),
  (382, 'emperors_retreat_32'),
  (383, 'emperors_retreat_33'),
  (384, 'emperors_retreat_34'),
  (385, 'emperors_retreat_35'),
  (386, 'emperors_retreat_36'),
  (387, 'emperors_retreat_37'),
  (388, 'emperors_retreat_38');

INSERT IGNORE INTO quest_jobs (quest_id, giver_id, number, kind, target, target_name, helper, helpers, all_die, speaks, stranger, brings_family, brings_type, carries_family, carries_type, waypoint, seconds, other, others, waits, not_it, not_it_page, says_arrived, back) VALUES
  (351, 121, 1, 'escort', 14101, 'the Moff', 0, 0, 0, 1, 'dontknowyou_1', 0, 0, 0, 0, '@theme_park_imperial/kaja_orzee:waypoint_name_1', 0, 0, 0, 0, '', 0, 1, '@theme_park_imperial/kaja_orzee:return_waypoint_name_1'),
  (352, 121, 2, 'take', 14102, 'a Rebel sympathizer', 14103, 3, 0, 1, '', 9, 3019, 0, 0, '@theme_park_imperial/kaja_orzee:waypoint_name_2', 0, 0, 0, 0, '', 53, 0, '@theme_park_imperial/kaja_orzee:return_waypoint_name_2'),
  (353, 121, 3, 'kill', 14104, '', 0, 0, 0, 1, '', 0, 0, 0, 0, '@theme_park_imperial/kaja_orzee:waypoint_name_3', 0, 0, 0, 0, '', 0, 0, '@theme_park_imperial/kaja_orzee:return_waypoint_name_3'),
  (354, 121, 4, 'kill', 14105, 'a droid programmer', 14103, 3, 0, 1, '', 0, 0, 0, 0, '@theme_park_imperial/kaja_orzee:waypoint_name_4', 0, 0, 0, 0, '', 0, 0, '@theme_park_imperial/kaja_orzee:return_waypoint_name_4'),
  (355, 121, 5, 'escort', 14106, 'RA-7', 0, 0, 0, 1, 'dontknowyou_5', 0, 0, 0, 0, '@theme_park_imperial/kaja_orzee:waypoint_name_5', 0, 0, 0, 0, '', 0, 1, '@theme_park_imperial/kaja_orzee:return_waypoint_name_5'),
  (356, 122, 1, 'escort', 14107, 'a noble', 0, 0, 0, 1, 'dontknowyou_1', 0, 0, 0, 0, '@theme_park_imperial/loam_redge:waypoint_name_1', 0, 0, 0, 0, '', 0, 1, '@theme_park_imperial/loam_redge:return_waypoint_name_1'),
  (357, 122, 2, 'escort', 14108, 'a Rebel leader', 0, 0, 0, 1, 'dontknowyou_2', 0, 0, 0, 0, '@theme_park_imperial/loam_redge:waypoint_name_2', 0, 0, 0, 0, '', 0, 1, '@theme_park_imperial/loam_redge:return_waypoint_name_2'),
  (358, 122, 3, 'take', 14109, 'a Rebel courier', 0, 0, 0, 1, '', 9, 3019, 0, 0, '@theme_park_imperial/loam_redge:waypoint_name_3', 0, 0, 0, 0, '', 44, 0, '@theme_park_imperial/loam_redge:return_waypoint_name_3'),
  (359, 122, 4, 'escort', 14110, 'a slicer', 0, 0, 0, 1, 'dontknowyou_4', 0, 0, 0, 0, '@theme_park_imperial/loam_redge:waypoint_name_4', 0, 0, 0, 0, '', 0, 1, '@theme_park_imperial/loam_redge:return_waypoint_name_4'),
  (360, 123, 1, 'take', 14111, 'a counterfeiter', 0, 0, 0, 1, '', 9, 3019, 0, 0, '@theme_park_imperial/lord_hethrir:waypoint_name_1', 0, 0, 0, 1, '', 53, 0, '@theme_park_imperial/lord_hethrir:return_waypoint_name_1'),
  (361, 123, 2, 'take', 14112, 'an Alderaanian', 0, 0, 0, 1, '', 9, 3019, 0, 0, '@theme_park_imperial/lord_hethrir:waypoint_name_2', 0, 0, 0, 1, '', 54, 0, '@theme_park_imperial/lord_hethrir:return_waypoint_name_2'),
  (362, 123, 3, 'kill', 14113, 'an old man', 0, 0, 0, 1, '', 0, 0, 0, 0, '@theme_park_imperial/lord_hethrir:waypoint_name_3', 0, 0, 0, 0, '', 0, 0, '@theme_park_imperial/lord_hethrir:return_waypoint_name_3'),
  (363, 123, 4, 'deliver', 14114, 'a HoloNet journalist', 0, 0, 0, 1, 'dontknowyou_4', 0, 0, 9, 3019, '@theme_park_imperial/lord_hethrir:waypoint_name_4', 0, 0, 0, 0, 'notit_4', 0, 0, '@theme_park_imperial/lord_hethrir:return_waypoint_name_4'),
  (364, 123, 5, 'escort', 14115, 'a propagandist', 0, 0, 0, 1, 'dontknowyou_5', 0, 0, 0, 0, '@theme_park_imperial/lord_hethrir:waypoint_name_5', 0, 0, 0, 0, '', 0, 1, '@theme_park_imperial/lord_hethrir:return_waypoint_name_5'),
  (365, 124, 1, 'escort', 14116, 'Commander Dolman', 0, 0, 0, 1, 'dontknowyou_1', 0, 0, 0, 0, '@theme_park_imperial/quest_details:imperial_retreat_15', 0, 0, 0, 0, '', 0, 0, '@theme_park_imperial/quest_details:imperial_retreat_return'),
  (366, 124, 2, 'take', 14117, '', 0, 0, 0, 1, '', 9, 3025, 0, 0, '@theme_park_imperial/quest_details:imperial_retreat_16', 0, 0, 0, 0, '', 62, 0, '@theme_park_imperial/quest_details:imperial_retreat_return'),
  (367, 124, 3, 'deliver', 14118, 'Geg Winthazen', 0, 0, 0, 1, 'dontknowyou_3', 0, 0, 9, 3019, '@theme_park_imperial/quest_details:imperial_retreat_17', 0, 0, 0, 0, 'notit_3', 0, 0, '@theme_park_imperial/quest_details:imperial_retreat_return'),
  (368, 124, 4, 'take', 14119, '', 0, 0, 0, 1, '', 9, 3037, 0, 0, '@theme_park_imperial/quest_details:imperial_retreat_18', 0, 0, 0, 0, '', 63, 0, '@theme_park_imperial/quest_details:imperial_retreat_return'),
  (369, 124, 5, 'take', 14120, 'Seldair Keeloo', 0, 0, 0, 1, '', 9, 3022, 0, 0, '@theme_park_imperial/quest_details:imperial_retreat_19', 0, 0, 0, 0, '', 64, 0, '@theme_park_imperial/quest_details:imperial_retreat_return'),
  (370, 124, 6, 'kill', 14121, '', 14122, 2, 0, 1, '', 0, 0, 0, 0, '@theme_park_imperial/quest_details:imperial_retreat_20', 0, 0, 0, 0, '', 0, 0, '@theme_park_imperial/quest_details:imperial_retreat_return'),
  (371, 125, 1, 'take', 14122, '', 14123, 1, 0, 1, '', 9, 3019, 0, 0, '@theme_park_imperial/quest_details:imperial_retreat_21', 0, 14124, 1, 0, '', 53, 0, '@theme_park_imperial/quest_details:imperial_retreat_return'),
  (372, 125, 2, 'kill', 14122, '', 14125, 1, 0, 1, '', 0, 0, 0, 0, '@theme_park_imperial/quest_details:imperial_retreat_22', 0, 14124, 1, 0, '', 0, 0, '@theme_park_imperial/quest_details:imperial_retreat_return'),
  (373, 125, 3, 'take', 14126, '', 14123, 1, 0, 1, '', 9, 3019, 0, 0, '@theme_park_imperial/quest_details:imperial_retreat_23', 0, 0, 0, 0, '', 54, 0, '@theme_park_imperial/quest_details:imperial_retreat_return'),
  (374, 125, 4, 'kill', 14127, 'Borvo the Twi''lek', 14124, 3, 0, 1, '', 0, 0, 0, 0, '@theme_park_imperial/quest_details:imperial_retreat_24', 0, 0, 0, 0, '', 0, 0, '@theme_park_imperial/quest_details:imperial_retreat_return'),
  (375, 125, 5, 'kill', 14128, '', 14124, 3, 1, 1, '', 0, 0, 0, 0, '@theme_park_imperial/quest_details:imperial_retreat_25', 0, 0, 0, 0, '', 0, 0, '@theme_park_imperial/quest_details:imperial_retreat_return'),
  (376, 126, 1, 'escort', 14129, 'a ringleader', 0, 0, 0, 1, 'dontknowyou_1', 0, 0, 0, 0, '@theme_park_imperial/emperor:waypoint_name_1', 0, 0, 0, 0, '', 0, 1, '@theme_park_imperial/emperor:return_waypoint_name_1'),
  (377, 126, 2, 'deliver', 14129, 'a ringleader', 0, 0, 0, 1, 'dontknowyou_2', 0, 0, 9, 3030, '@theme_park_imperial/emperor:waypoint_name_2', 0, 0, 0, 0, 'notit_2', 0, 0, '@theme_park_imperial/emperor:return_waypoint_name_2'),
  (378, 126, 3, 'kill', 14130, '', 14124, 4, 0, 1, '', 0, 0, 0, 0, '@theme_park_imperial/emperor:waypoint_name_3', 0, 0, 0, 1, '', 0, 0, '@theme_park_imperial/emperor:return_waypoint_name_3'),
  (379, 126, 4, 'escort', 14131, 'Altah', 0, 0, 0, 1, 'dontknowyou_4', 0, 0, 0, 0, '@theme_park_imperial/emperor:waypoint_name_4', 0, 0, 0, 0, '', 0, 1, '@theme_park_imperial/emperor:return_waypoint_name_4'),
  (380, 126, 5, 'take', 14132, 'a ringleader', 14124, 4, 0, 1, '', 9, 3030, 0, 0, '@theme_park_imperial/emperor:waypoint_name_5', 0, 0, 0, 0, '', 71, 0, '@theme_park_imperial/emperor:return_waypoint_name_5'),
  (381, 126, 6, 'deliver', 14133, 'a messenger of the Council', 0, 0, 0, 1, 'dontknowyou_6', 0, 0, 9, 3019, '@theme_park_imperial/emperor:waypoint_name_6', 0, 0, 0, 0, 'notit_6', 0, 0, '@theme_park_imperial/emperor:return_waypoint_name_6'),
  (382, 126, 7, 'kill', 14134, '', 14122, 4, 0, 1, '', 0, 0, 0, 0, '@theme_park_imperial/emperor:waypoint_name_7', 0, 0, 0, 0, '', 0, 0, '@theme_park_imperial/emperor:return_waypoint_name_7'),
  (383, 127, 1, 'take', 14135, 'Haro Whitesun', 0, 0, 0, 1, '', 9, 3019, 0, 0, '@theme_park_imperial/darth_vader:waypoint_name_1', 0, 0, 0, 0, '', 62, 0, '@theme_park_imperial/darth_vader:return_waypoint_name_1'),
  (384, 127, 2, 'deliver', 14136, 'Mara Jade', 0, 0, 0, 1, 'dontknowyou_2', 9, 3030, 0, 0, '@theme_park_imperial/darth_vader:waypoint_name_2', 0, 0, 0, 0, '', 63, 0, '@theme_park_imperial/darth_vader:return_waypoint_name_2'),
  (385, 127, 3, 'take', 14137, 'Mellag Davin-Lars', 0, 0, 0, 1, '', 9, 3030, 0, 0, '@theme_park_imperial/darth_vader:waypoint_name_3', 0, 0, 0, 0, '', 64, 0, '@theme_park_imperial/darth_vader:return_waypoint_name_3'),
  (386, 127, 4, 'deliver', 14138, 'Mattias', 0, 0, 0, 1, 'dontknowyou_4', 9, 3030, 0, 0, '@theme_park_imperial/darth_vader:waypoint_name_4', 0, 0, 0, 0, '', 65, 0, '@theme_park_imperial/darth_vader:return_waypoint_name_4'),
  (387, 127, 5, 'kill', 14139, 'Mattias', 14140, 2, 0, 1, '', 0, 0, 0, 0, '@theme_park_imperial/darth_vader:waypoint_name_5', 0, 0, 0, 1, '', 0, 0, '@theme_park_imperial/darth_vader:return_waypoint_name_5'),
  (388, 127, 6, 'take', 14141, 'Kayderr', 0, 0, 0, 1, '', 9, 3019, 0, 0, '@theme_park_imperial/darth_vader:waypoint_name_6', 0, 0, 0, 0, '', 66, 0, '@theme_park_imperial/darth_vader:return_waypoint_name_6');

INSERT IGNORE INTO quest_rewards (quest_id, step, place, kind, what, item_family, item_type, amount, one_of, bundle) VALUES
  (351, 2, 0, 'credits', '', 0, 0, 75, 0, 0),
  (352, 2, 0, 'credits', '', 0, 0, 150, 0, 0),
  (353, 2, 0, 'credits', '', 0, 0, 225, 0, 0),
  (354, 2, 0, 'credits', '', 0, 0, 300, 0, 0),
  (355, 2, 1, 'faction', 'imperial', 0, 0, 75, 0, 0),
  (355, 2, 10, 'item', '', 13, 6003, 4, 1, 0),
  (355, 2, 11, 'item', '', 13, 3503, 4, 1, 0),
  (355, 2, 12, 'item', '', 13, 6002, 4, 1, 0),
  (356, 2, 0, 'credits', '', 0, 0, 375, 0, 0),
  (357, 2, 0, 'credits', '', 0, 0, 450, 0, 0),
  (358, 2, 0, 'credits', '', 0, 0, 525, 0, 0),
  (359, 2, 1, 'faction', 'imperial', 0, 0, 125, 0, 0),
  (359, 2, 10, 'item', '', 7, 632, 1, 1, 0),
  (359, 2, 11, 'item', '', 7, 691, 1, 1, 0),
  (359, 2, 12, 'item', '', 7, 1062, 1, 1, 0),
  (360, 2, 0, 'credits', '', 0, 0, 600, 0, 0),
  (361, 2, 0, 'credits', '', 0, 0, 675, 0, 0),
  (362, 2, 0, 'credits', '', 0, 0, 750, 0, 0),
  (363, 2, 0, 'credits', '', 0, 0, 825, 0, 0),
  (364, 2, 1, 'faction', 'imperial', 0, 0, 175, 0, 0),
  (364, 2, 10, 'item', '', 7, 1299, 1, 0, 0),
  (365, 2, 0, 'credits', '', 0, 0, 900, 0, 0),
  (366, 2, 0, 'credits', '', 0, 0, 975, 0, 0),
  (367, 2, 0, 'credits', '', 0, 0, 1050, 0, 0),
  (368, 2, 0, 'credits', '', 0, 0, 1125, 0, 0),
  (369, 2, 0, 'credits', '', 0, 0, 1200, 0, 0),
  (370, 2, 1, 'faction', 'imperial', 0, 0, 225, 0, 0),
  (370, 2, 10, 'item', '', 7, 1284, 1, 1, 1),
  (370, 2, 11, 'item', '', 7, 1032, 1, 1, 1),
  (370, 2, 12, 'item', '', 7, 611, 1, 1, 2),
  (370, 2, 13, 'item', '', 7, 1046, 1, 1, 2),
  (371, 2, 0, 'credits', '', 0, 0, 1275, 0, 0),
  (372, 2, 0, 'credits', '', 0, 0, 1350, 0, 0),
  (373, 2, 0, 'credits', '', 0, 0, 1425, 0, 0),
  (374, 2, 0, 'credits', '', 0, 0, 1500, 0, 0),
  (375, 2, 1, 'faction', 'imperial', 0, 0, 275, 0, 0),
  (375, 2, 10, 'item', '', 9, 3568, 1, 1, 0),
  (375, 2, 11, 'item', '', 9, 3566, 1, 1, 0),
  (376, 2, 0, 'credits', '', 0, 0, 1575, 0, 0),
  (377, 2, 0, 'credits', '', 0, 0, 1650, 0, 0),
  (378, 2, 0, 'credits', '', 0, 0, 1725, 0, 0),
  (379, 2, 0, 'credits', '', 0, 0, 1800, 0, 0),
  (380, 2, 0, 'credits', '', 0, 0, 1875, 0, 0),
  (381, 2, 0, 'credits', '', 0, 0, 1950, 0, 0),
  (382, 2, 1, 'faction', 'imperial', 0, 0, 325, 0, 0),
  (382, 2, 10, 'item', '', 10, 2560, 1, 0, 0),
  (383, 2, 0, 'credits', '', 0, 0, 2025, 0, 0),
  (384, 2, 0, 'credits', '', 0, 0, 2100, 0, 0),
  (385, 2, 0, 'credits', '', 0, 0, 2175, 0, 0),
  (386, 2, 0, 'credits', '', 0, 0, 2250, 0, 0),
  (387, 2, 0, 'credits', '', 0, 0, 2325, 0, 0),
  (388, 2, 0, 'credits', '', 0, 0, 2400, 0, 0),
  (388, 2, 1, 'faction', 'imperial', 0, 0, 425, 0, 0),
  (388, 2, 10, 'item', '', 9, 3564, 1, 0, 0),
  (388, 2, 2, 'badge', 'bdg_thm_park_imperial_badge', 0, 0, 1, 0, 0);

INSERT IGNORE INTO quest_series_rooms (series, cell_id, giver_id, warning, door_x, door_y, door_z, members_only, outside) VALUES
  ('emperors_retreat', 1418872, 0, '@theme_park_imperial/warning:not_imperial', 2410.9, 292.1, -3943.8, 1, 1),
  ('emperors_retreat', 1418874, 121, '@theme_park_imperial/warning:kaja_orzee', 31.6, 0.2, -31.5, 0, 0),
  ('emperors_retreat', 1418876, 122, '@theme_park_imperial/warning:loam_redge', 2.5, 0.2, -36.7, 0, 0),
  ('emperors_retreat', 1418878, 123, '@theme_park_imperial/warning:lord_hethrir', -5.6, 0.2, -31.5, 0, 0),
  ('emperors_retreat', 1418880, 123, '@theme_park_imperial/warning:lord_hethrir', 2383.8, 291.9, -3923.9, 0, 1),
  ('emperors_retreat', 1418877, 125, '@theme_park_imperial/warning:veers', 13, 0.6, -31.8, 0, 0),
  ('emperors_retreat', 1418884, 126, '@theme_park_imperial/warning:vader', -39.2, 0.2, -24, 0, 0);

