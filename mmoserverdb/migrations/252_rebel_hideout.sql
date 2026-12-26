-- The Rebels' theme park (docs/FACTION_PARKS.md), written by tools/reference/faction_parks_sql.py: edit that, not
-- this. 48 jobs from C-3PO in the hideout on Corellia over Lok and Dantooine to Luke Skywalker on Yavin IV; who is
-- there, what they say (keys of the client's texts) and what they pay, the doors, the hideout's guards.
--
-- Needs migrations 245, 250 and 251. Safe to run twice; without it the hideout is empty.
USE swganh;

-- who is there; the rest of what they are is that of the kind they go by
INSERT IGNORE INTO non_persistent_npcs (id, family, species_id, loot_group_id, type, stf_variable_id, stf_file_id, level, faction, posture, moodID, state, scale)
  SELECT 14001, family, species_id, loot_group_id, type, 'stormtrooper', stf_file_id, 25, faction, posture, moodID, state, scale FROM non_persistent_npcs WHERE id = 12238;
INSERT INTO non_persistent_npc_attributes (npc_id, attribute_id, value, `order`)
  SELECT 14001, a.attribute_id, CASE t.name WHEN 'creature_ham_min' THEN 7200 WHEN 'creature_ham_max' THEN 8800 WHEN 'creature_is_aggressive' THEN 0 WHEN 'creature_is_roaming' THEN 0 WHEN 'stalking' THEN 0 WHEN 'creature_faction_points' THEN 88 ELSE IF(t.name IN ('creature_health', 'creature_action', 'creature_mind', 'creature_constitution', 'creature_focus', 'creature_quickness', 'creature_stamina', 'creature_strength', 'creature_willpower'), 8000, a.value) END, a.`order`
    FROM non_persistent_npc_attributes a INNER JOIN attributes t ON (t.id = a.attribute_id)
   WHERE a.npc_id = 12238 AND NOT EXISTS (SELECT 1 FROM non_persistent_npc_attributes b WHERE b.npc_id = 14001);
INSERT IGNORE INTO non_persistent_npcs (id, family, species_id, loot_group_id, type, stf_variable_id, stf_file_id, level, faction, posture, moodID, state, scale)
  SELECT 14002, family, species_id, loot_group_id, type, 'stormtrooper_squad_leader', stf_file_id, 25, faction, posture, moodID, state, scale FROM non_persistent_npcs WHERE id = 12234;
INSERT INTO non_persistent_npc_attributes (npc_id, attribute_id, value, `order`)
  SELECT 14002, a.attribute_id, CASE t.name WHEN 'creature_ham_min' THEN 7900 WHEN 'creature_ham_max' THEN 7900 WHEN 'creature_is_aggressive' THEN 0 WHEN 'creature_is_roaming' THEN 0 WHEN 'stalking' THEN 0 WHEN 'creature_faction_points' THEN 79 ELSE IF(t.name IN ('creature_health', 'creature_action', 'creature_mind', 'creature_constitution', 'creature_focus', 'creature_quickness', 'creature_stamina', 'creature_strength', 'creature_willpower'), 7900, a.value) END, a.`order`
    FROM non_persistent_npc_attributes a INNER JOIN attributes t ON (t.id = a.attribute_id)
   WHERE a.npc_id = 12234 AND NOT EXISTS (SELECT 1 FROM non_persistent_npc_attributes b WHERE b.npc_id = 14002);
INSERT IGNORE INTO non_persistent_npcs (id, family, species_id, loot_group_id, type, stf_variable_id, stf_file_id, level, faction, posture, moodID, state, scale)
  SELECT 14003, family, species_id, loot_group_id, 'object/mobile/shared_dressed_selonian_f_01.iff', stf_variable_id, stf_file_id, 1, faction, posture, moodID, state, scale FROM non_persistent_npcs WHERE id = 12109;
INSERT INTO non_persistent_npc_attributes (npc_id, attribute_id, value, `order`)
  SELECT 14003, a.attribute_id, CASE t.name WHEN 'creature_ham_min' THEN 3000 WHEN 'creature_ham_max' THEN 3000 WHEN 'creature_is_aggressive' THEN 0 WHEN 'creature_is_roaming' THEN 0 WHEN 'stalking' THEN 0 WHEN 'creature_faction_points' THEN 30 ELSE IF(t.name IN ('creature_health', 'creature_action', 'creature_mind', 'creature_constitution', 'creature_focus', 'creature_quickness', 'creature_stamina', 'creature_strength', 'creature_willpower'), 3000, a.value) END, a.`order`
    FROM non_persistent_npc_attributes a INNER JOIN attributes t ON (t.id = a.attribute_id)
   WHERE a.npc_id = 12109 AND NOT EXISTS (SELECT 1 FROM non_persistent_npc_attributes b WHERE b.npc_id = 14003);
INSERT IGNORE INTO non_persistent_npcs (id, family, species_id, loot_group_id, type, stf_variable_id, stf_file_id, level, faction, posture, moodID, state, scale)
  SELECT 14004, family, species_id, loot_group_id, 'object/mobile/shared_dressed_rebel_army_captain_human_male_01.iff', stf_variable_id, stf_file_id, 1, faction, posture, moodID, state, scale FROM non_persistent_npcs WHERE id = 12109;
INSERT INTO non_persistent_npc_attributes (npc_id, attribute_id, value, `order`)
  SELECT 14004, a.attribute_id, CASE t.name WHEN 'creature_ham_min' THEN 3000 WHEN 'creature_ham_max' THEN 3000 WHEN 'creature_is_aggressive' THEN 0 WHEN 'creature_is_roaming' THEN 0 WHEN 'stalking' THEN 0 WHEN 'creature_faction_points' THEN 30 ELSE IF(t.name IN ('creature_health', 'creature_action', 'creature_mind', 'creature_constitution', 'creature_focus', 'creature_quickness', 'creature_stamina', 'creature_strength', 'creature_willpower'), 3000, a.value) END, a.`order`
    FROM non_persistent_npc_attributes a INNER JOIN attributes t ON (t.id = a.attribute_id)
   WHERE a.npc_id = 12109 AND NOT EXISTS (SELECT 1 FROM non_persistent_npc_attributes b WHERE b.npc_id = 14004);
INSERT IGNORE INTO non_persistent_npcs (id, family, species_id, loot_group_id, type, stf_variable_id, stf_file_id, level, faction, posture, moodID, state, scale)
  SELECT 14005, family, species_id, loot_group_id, 'object/mobile/shared_dressed_commoner_old_human_male_01.iff', stf_variable_id, stf_file_id, 1, faction, posture, moodID, state, scale FROM non_persistent_npcs WHERE id = 12109;
INSERT INTO non_persistent_npc_attributes (npc_id, attribute_id, value, `order`)
  SELECT 14005, a.attribute_id, CASE t.name WHEN 'creature_ham_min' THEN 3000 WHEN 'creature_ham_max' THEN 3000 WHEN 'creature_is_aggressive' THEN 0 WHEN 'creature_is_roaming' THEN 0 WHEN 'stalking' THEN 0 WHEN 'creature_faction_points' THEN 30 ELSE IF(t.name IN ('creature_health', 'creature_action', 'creature_mind', 'creature_constitution', 'creature_focus', 'creature_quickness', 'creature_stamina', 'creature_strength', 'creature_willpower'), 3000, a.value) END, a.`order`
    FROM non_persistent_npc_attributes a INNER JOIN attributes t ON (t.id = a.attribute_id)
   WHERE a.npc_id = 12109 AND NOT EXISTS (SELECT 1 FROM non_persistent_npc_attributes b WHERE b.npc_id = 14005);
INSERT IGNORE INTO non_persistent_npcs (id, family, species_id, loot_group_id, type, stf_variable_id, stf_file_id, level, faction, posture, moodID, state, scale)
  SELECT 14006, family, species_id, loot_group_id, 'object/mobile/shared_dressed_noble_human_male_02.iff', stf_variable_id, stf_file_id, 1, faction, posture, moodID, state, scale FROM non_persistent_npcs WHERE id = 12109;
INSERT INTO non_persistent_npc_attributes (npc_id, attribute_id, value, `order`)
  SELECT 14006, a.attribute_id, CASE t.name WHEN 'creature_ham_min' THEN 3000 WHEN 'creature_ham_max' THEN 3000 WHEN 'creature_is_aggressive' THEN 0 WHEN 'creature_is_roaming' THEN 0 WHEN 'stalking' THEN 0 WHEN 'creature_faction_points' THEN 30 ELSE IF(t.name IN ('creature_health', 'creature_action', 'creature_mind', 'creature_constitution', 'creature_focus', 'creature_quickness', 'creature_stamina', 'creature_strength', 'creature_willpower'), 3000, a.value) END, a.`order`
    FROM non_persistent_npc_attributes a INNER JOIN attributes t ON (t.id = a.attribute_id)
   WHERE a.npc_id = 12109 AND NOT EXISTS (SELECT 1 FROM non_persistent_npc_attributes b WHERE b.npc_id = 14006);
INSERT IGNORE INTO non_persistent_npcs (id, family, species_id, loot_group_id, type, stf_variable_id, stf_file_id, level, faction, posture, moodID, state, scale)
  SELECT 14007, family, species_id, loot_group_id, 'object/mobile/shared_ithorian_male.iff', stf_variable_id, stf_file_id, 1, faction, posture, moodID, state, scale FROM non_persistent_npcs WHERE id = 12109;
INSERT INTO non_persistent_npc_attributes (npc_id, attribute_id, value, `order`)
  SELECT 14007, a.attribute_id, CASE t.name WHEN 'creature_ham_min' THEN 3000 WHEN 'creature_ham_max' THEN 3000 WHEN 'creature_is_aggressive' THEN 0 WHEN 'creature_is_roaming' THEN 0 WHEN 'stalking' THEN 0 WHEN 'creature_faction_points' THEN 30 ELSE IF(t.name IN ('creature_health', 'creature_action', 'creature_mind', 'creature_constitution', 'creature_focus', 'creature_quickness', 'creature_stamina', 'creature_strength', 'creature_willpower'), 3000, a.value) END, a.`order`
    FROM non_persistent_npc_attributes a INNER JOIN attributes t ON (t.id = a.attribute_id)
   WHERE a.npc_id = 12109 AND NOT EXISTS (SELECT 1 FROM non_persistent_npc_attributes b WHERE b.npc_id = 14007);
INSERT IGNORE INTO non_persistent_npcs (id, family, species_id, loot_group_id, type, stf_variable_id, stf_file_id, level, faction, posture, moodID, state, scale)
  SELECT 14008, family, species_id, loot_group_id, type, stf_variable_id, stf_file_id, 12, faction, posture, moodID, state, scale FROM non_persistent_npcs WHERE id = 12242;
INSERT INTO non_persistent_npc_attributes (npc_id, attribute_id, value, `order`)
  SELECT 14008, a.attribute_id, CASE t.name WHEN 'creature_ham_min' THEN 2900 WHEN 'creature_ham_max' THEN 3100 WHEN 'creature_is_aggressive' THEN 0 WHEN 'creature_is_roaming' THEN 0 WHEN 'stalking' THEN 0 WHEN 'creature_faction_points' THEN 31 ELSE IF(t.name IN ('creature_health', 'creature_action', 'creature_mind', 'creature_constitution', 'creature_focus', 'creature_quickness', 'creature_stamina', 'creature_strength', 'creature_willpower'), 3000, a.value) END, a.`order`
    FROM non_persistent_npc_attributes a INNER JOIN attributes t ON (t.id = a.attribute_id)
   WHERE a.npc_id = 12242 AND NOT EXISTS (SELECT 1 FROM non_persistent_npc_attributes b WHERE b.npc_id = 14008);
INSERT IGNORE INTO non_persistent_npcs (id, family, species_id, loot_group_id, type, stf_variable_id, stf_file_id, level, faction, posture, moodID, state, scale)
  SELECT 14009, family, species_id, loot_group_id, type, stf_variable_id, stf_file_id, 20, faction, posture, moodID, state, scale FROM non_persistent_npcs WHERE id = 12257;
INSERT INTO non_persistent_npc_attributes (npc_id, attribute_id, value, `order`)
  SELECT 14009, a.attribute_id, CASE t.name WHEN 'creature_ham_min' THEN 5900 WHEN 'creature_ham_max' THEN 6100 WHEN 'creature_is_aggressive' THEN 0 WHEN 'creature_is_roaming' THEN 0 WHEN 'stalking' THEN 0 WHEN 'creature_faction_points' THEN 61 ELSE IF(t.name IN ('creature_health', 'creature_action', 'creature_mind', 'creature_constitution', 'creature_focus', 'creature_quickness', 'creature_stamina', 'creature_strength', 'creature_willpower'), 6000, a.value) END, a.`order`
    FROM non_persistent_npc_attributes a INNER JOIN attributes t ON (t.id = a.attribute_id)
   WHERE a.npc_id = 12257 AND NOT EXISTS (SELECT 1 FROM non_persistent_npc_attributes b WHERE b.npc_id = 14009);
INSERT IGNORE INTO non_persistent_npcs (id, family, species_id, loot_group_id, type, stf_variable_id, stf_file_id, level, faction, posture, moodID, state, scale)
  SELECT 14010, family, species_id, loot_group_id, 'object/mobile/shared_dressed_corellia_cec_officer.iff', stf_variable_id, stf_file_id, 1, faction, posture, moodID, state, scale FROM non_persistent_npcs WHERE id = 12109;
INSERT INTO non_persistent_npc_attributes (npc_id, attribute_id, value, `order`)
  SELECT 14010, a.attribute_id, CASE t.name WHEN 'creature_ham_min' THEN 3000 WHEN 'creature_ham_max' THEN 3000 WHEN 'creature_is_aggressive' THEN 0 WHEN 'creature_is_roaming' THEN 0 WHEN 'stalking' THEN 0 WHEN 'creature_faction_points' THEN 30 ELSE IF(t.name IN ('creature_health', 'creature_action', 'creature_mind', 'creature_constitution', 'creature_focus', 'creature_quickness', 'creature_stamina', 'creature_strength', 'creature_willpower'), 3000, a.value) END, a.`order`
    FROM non_persistent_npc_attributes a INNER JOIN attributes t ON (t.id = a.attribute_id)
   WHERE a.npc_id = 12109 AND NOT EXISTS (SELECT 1 FROM non_persistent_npc_attributes b WHERE b.npc_id = 14010);
INSERT IGNORE INTO non_persistent_npcs (id, family, species_id, loot_group_id, type, stf_variable_id, stf_file_id, level, faction, posture, moodID, state, scale)
  SELECT 14011, family, species_id, loot_group_id, 'object/mobile/shared_dressed_commoner_naboo_human_female_03.iff', stf_variable_id, stf_file_id, 9, faction, posture, moodID, state, scale FROM non_persistent_npcs WHERE id = 7043;
INSERT INTO non_persistent_npc_attributes (npc_id, attribute_id, value, `order`)
  SELECT 14011, a.attribute_id, CASE t.name WHEN 'creature_ham_min' THEN 700 WHEN 'creature_ham_max' THEN 750 WHEN 'creature_is_aggressive' THEN 0 WHEN 'creature_is_roaming' THEN 0 WHEN 'stalking' THEN 0 WHEN 'creature_faction_points' THEN 7 ELSE IF(t.name IN ('creature_health', 'creature_action', 'creature_mind', 'creature_constitution', 'creature_focus', 'creature_quickness', 'creature_stamina', 'creature_strength', 'creature_willpower'), 725, a.value) END, a.`order`
    FROM non_persistent_npc_attributes a INNER JOIN attributes t ON (t.id = a.attribute_id)
   WHERE a.npc_id = 7043 AND NOT EXISTS (SELECT 1 FROM non_persistent_npc_attributes b WHERE b.npc_id = 14011);
INSERT IGNORE INTO non_persistent_npcs (id, family, species_id, loot_group_id, type, stf_variable_id, stf_file_id, level, faction, posture, moodID, state, scale)
  SELECT 14012, family, species_id, loot_group_id, 'object/mobile/shared_dressed_imperial_general_m.iff', stf_variable_id, stf_file_id, 10, faction, posture, moodID, state, scale FROM non_persistent_npcs WHERE id = 12240;
INSERT INTO non_persistent_npc_attributes (npc_id, attribute_id, value, `order`)
  SELECT 14012, a.attribute_id, CASE t.name WHEN 'creature_ham_min' THEN 1950 WHEN 'creature_ham_max' THEN 2050 WHEN 'creature_is_aggressive' THEN 0 WHEN 'creature_is_roaming' THEN 0 WHEN 'stalking' THEN 0 WHEN 'creature_faction_points' THEN 20 ELSE IF(t.name IN ('creature_health', 'creature_action', 'creature_mind', 'creature_constitution', 'creature_focus', 'creature_quickness', 'creature_stamina', 'creature_strength', 'creature_willpower'), 2000, a.value) END, a.`order`
    FROM non_persistent_npc_attributes a INNER JOIN attributes t ON (t.id = a.attribute_id)
   WHERE a.npc_id = 12240 AND NOT EXISTS (SELECT 1 FROM non_persistent_npc_attributes b WHERE b.npc_id = 14012);
INSERT IGNORE INTO non_persistent_npcs (id, family, species_id, loot_group_id, type, stf_variable_id, stf_file_id, level, faction, posture, moodID, state, scale)
  SELECT 14013, family, species_id, loot_group_id, type, stf_variable_id, stf_file_id, 18, faction, posture, moodID, state, scale FROM non_persistent_npcs WHERE id = 12267;
INSERT INTO non_persistent_npc_attributes (npc_id, attribute_id, value, `order`)
  SELECT 14013, a.attribute_id, CASE t.name WHEN 'creature_ham_min' THEN 4900 WHEN 'creature_ham_max' THEN 5100 WHEN 'creature_is_aggressive' THEN 0 WHEN 'creature_is_roaming' THEN 0 WHEN 'stalking' THEN 0 WHEN 'creature_faction_points' THEN 51 ELSE IF(t.name IN ('creature_health', 'creature_action', 'creature_mind', 'creature_constitution', 'creature_focus', 'creature_quickness', 'creature_stamina', 'creature_strength', 'creature_willpower'), 5000, a.value) END, a.`order`
    FROM non_persistent_npc_attributes a INNER JOIN attributes t ON (t.id = a.attribute_id)
   WHERE a.npc_id = 12267 AND NOT EXISTS (SELECT 1 FROM non_persistent_npc_attributes b WHERE b.npc_id = 14013);
INSERT IGNORE INTO non_persistent_npcs (id, family, species_id, loot_group_id, type, stf_variable_id, stf_file_id, level, faction, posture, moodID, state, scale)
  SELECT 14014, family, species_id, loot_group_id, type, stf_variable_id, stf_file_id, 14, faction, posture, moodID, state, scale FROM non_persistent_npcs WHERE id = 12244;
INSERT INTO non_persistent_npc_attributes (npc_id, attribute_id, value, `order`)
  SELECT 14014, a.attribute_id, CASE t.name WHEN 'creature_ham_min' THEN 3500 WHEN 'creature_ham_max' THEN 3700 WHEN 'creature_is_aggressive' THEN 0 WHEN 'creature_is_roaming' THEN 0 WHEN 'stalking' THEN 0 WHEN 'creature_faction_points' THEN 37 ELSE IF(t.name IN ('creature_health', 'creature_action', 'creature_mind', 'creature_constitution', 'creature_focus', 'creature_quickness', 'creature_stamina', 'creature_strength', 'creature_willpower'), 3600, a.value) END, a.`order`
    FROM non_persistent_npc_attributes a INNER JOIN attributes t ON (t.id = a.attribute_id)
   WHERE a.npc_id = 12244 AND NOT EXISTS (SELECT 1 FROM non_persistent_npc_attributes b WHERE b.npc_id = 14014);
INSERT IGNORE INTO non_persistent_npcs (id, family, species_id, loot_group_id, type, stf_variable_id, stf_file_id, level, faction, posture, moodID, state, scale)
  SELECT 14015, family, species_id, loot_group_id, 'object/mobile/shared_dressed_imperial_general_m.iff', stf_variable_id, stf_file_id, 10, faction, posture, moodID, state, scale FROM non_persistent_npcs WHERE id = 12240;
INSERT INTO non_persistent_npc_attributes (npc_id, attribute_id, value, `order`)
  SELECT 14015, a.attribute_id, CASE t.name WHEN 'creature_ham_min' THEN 2250 WHEN 'creature_ham_max' THEN 2350 WHEN 'creature_is_aggressive' THEN 0 WHEN 'creature_is_roaming' THEN 0 WHEN 'stalking' THEN 0 WHEN 'creature_faction_points' THEN 23 ELSE IF(t.name IN ('creature_health', 'creature_action', 'creature_mind', 'creature_constitution', 'creature_focus', 'creature_quickness', 'creature_stamina', 'creature_strength', 'creature_willpower'), 2300, a.value) END, a.`order`
    FROM non_persistent_npc_attributes a INNER JOIN attributes t ON (t.id = a.attribute_id)
   WHERE a.npc_id = 12240 AND NOT EXISTS (SELECT 1 FROM non_persistent_npc_attributes b WHERE b.npc_id = 14015);
INSERT IGNORE INTO non_persistent_npcs (id, family, species_id, loot_group_id, type, stf_variable_id, stf_file_id, level, faction, posture, moodID, state, scale)
  SELECT 14016, family, species_id, loot_group_id, 'object/mobile/shared_dressed_imperial_officer_m_3.iff', stf_variable_id, stf_file_id, 10, faction, posture, moodID, state, scale FROM non_persistent_npcs WHERE id = 12240;
INSERT INTO non_persistent_npc_attributes (npc_id, attribute_id, value, `order`)
  SELECT 14016, a.attribute_id, CASE t.name WHEN 'creature_ham_min' THEN 1950 WHEN 'creature_ham_max' THEN 2050 WHEN 'creature_is_aggressive' THEN 0 WHEN 'creature_is_roaming' THEN 0 WHEN 'stalking' THEN 0 WHEN 'creature_faction_points' THEN 20 ELSE IF(t.name IN ('creature_health', 'creature_action', 'creature_mind', 'creature_constitution', 'creature_focus', 'creature_quickness', 'creature_stamina', 'creature_strength', 'creature_willpower'), 2000, a.value) END, a.`order`
    FROM non_persistent_npc_attributes a INNER JOIN attributes t ON (t.id = a.attribute_id)
   WHERE a.npc_id = 12240 AND NOT EXISTS (SELECT 1 FROM non_persistent_npc_attributes b WHERE b.npc_id = 14016);
INSERT IGNORE INTO non_persistent_npcs (id, family, species_id, loot_group_id, type, stf_variable_id, stf_file_id, level, faction, posture, moodID, state, scale)
  SELECT 14017, family, species_id, loot_group_id, 'object/mobile/shared_dressed_commoner_old_human_female_01.iff', stf_variable_id, stf_file_id, 1, faction, posture, moodID, state, scale FROM non_persistent_npcs WHERE id = 12109;
INSERT INTO non_persistent_npc_attributes (npc_id, attribute_id, value, `order`)
  SELECT 14017, a.attribute_id, CASE t.name WHEN 'creature_ham_min' THEN 3000 WHEN 'creature_ham_max' THEN 3000 WHEN 'creature_is_aggressive' THEN 0 WHEN 'creature_is_roaming' THEN 0 WHEN 'stalking' THEN 0 WHEN 'creature_faction_points' THEN 30 ELSE IF(t.name IN ('creature_health', 'creature_action', 'creature_mind', 'creature_constitution', 'creature_focus', 'creature_quickness', 'creature_stamina', 'creature_strength', 'creature_willpower'), 3000, a.value) END, a.`order`
    FROM non_persistent_npc_attributes a INNER JOIN attributes t ON (t.id = a.attribute_id)
   WHERE a.npc_id = 12109 AND NOT EXISTS (SELECT 1 FROM non_persistent_npc_attributes b WHERE b.npc_id = 14017);
INSERT IGNORE INTO non_persistent_npcs (id, family, species_id, loot_group_id, type, stf_variable_id, stf_file_id, level, faction, posture, moodID, state, scale)
  SELECT 14018, family, species_id, loot_group_id, 'object/mobile/shared_dressed_imperial_officer_m_4.iff', stf_variable_id, stf_file_id, 1, faction, posture, moodID, state, scale FROM non_persistent_npcs WHERE id = 12109;
INSERT INTO non_persistent_npc_attributes (npc_id, attribute_id, value, `order`)
  SELECT 14018, a.attribute_id, CASE t.name WHEN 'creature_ham_min' THEN 3000 WHEN 'creature_ham_max' THEN 3000 WHEN 'creature_is_aggressive' THEN 0 WHEN 'creature_is_roaming' THEN 0 WHEN 'stalking' THEN 0 WHEN 'creature_faction_points' THEN 30 ELSE IF(t.name IN ('creature_health', 'creature_action', 'creature_mind', 'creature_constitution', 'creature_focus', 'creature_quickness', 'creature_stamina', 'creature_strength', 'creature_willpower'), 3000, a.value) END, a.`order`
    FROM non_persistent_npc_attributes a INNER JOIN attributes t ON (t.id = a.attribute_id)
   WHERE a.npc_id = 12109 AND NOT EXISTS (SELECT 1 FROM non_persistent_npc_attributes b WHERE b.npc_id = 14018);
INSERT IGNORE INTO non_persistent_npcs (id, family, species_id, loot_group_id, type, stf_variable_id, stf_file_id, level, faction, posture, moodID, state, scale)
  SELECT 14019, family, species_id, loot_group_id, 'object/mobile/shared_dressed_selonian_f_07.iff', stf_variable_id, stf_file_id, 1, faction, posture, moodID, state, scale FROM non_persistent_npcs WHERE id = 12109;
INSERT INTO non_persistent_npc_attributes (npc_id, attribute_id, value, `order`)
  SELECT 14019, a.attribute_id, CASE t.name WHEN 'creature_ham_min' THEN 3000 WHEN 'creature_ham_max' THEN 3000 WHEN 'creature_is_aggressive' THEN 0 WHEN 'creature_is_roaming' THEN 0 WHEN 'stalking' THEN 0 WHEN 'creature_faction_points' THEN 30 ELSE IF(t.name IN ('creature_health', 'creature_action', 'creature_mind', 'creature_constitution', 'creature_focus', 'creature_quickness', 'creature_stamina', 'creature_strength', 'creature_willpower'), 3000, a.value) END, a.`order`
    FROM non_persistent_npc_attributes a INNER JOIN attributes t ON (t.id = a.attribute_id)
   WHERE a.npc_id = 12109 AND NOT EXISTS (SELECT 1 FROM non_persistent_npc_attributes b WHERE b.npc_id = 14019);
INSERT IGNORE INTO non_persistent_npcs (id, family, species_id, loot_group_id, type, stf_variable_id, stf_file_id, level, faction, posture, moodID, state, scale)
  SELECT 14020, family, species_id, loot_group_id, 'object/mobile/shared_dressed_criminal_thug_bothan_male_01.iff', stf_variable_id, stf_file_id, 1, faction, posture, moodID, state, scale FROM non_persistent_npcs WHERE id = 12109;
INSERT INTO non_persistent_npc_attributes (npc_id, attribute_id, value, `order`)
  SELECT 14020, a.attribute_id, CASE t.name WHEN 'creature_ham_min' THEN 3000 WHEN 'creature_ham_max' THEN 3000 WHEN 'creature_is_aggressive' THEN 0 WHEN 'creature_is_roaming' THEN 0 WHEN 'stalking' THEN 0 WHEN 'creature_faction_points' THEN 30 ELSE IF(t.name IN ('creature_health', 'creature_action', 'creature_mind', 'creature_constitution', 'creature_focus', 'creature_quickness', 'creature_stamina', 'creature_strength', 'creature_willpower'), 3000, a.value) END, a.`order`
    FROM non_persistent_npc_attributes a INNER JOIN attributes t ON (t.id = a.attribute_id)
   WHERE a.npc_id = 12109 AND NOT EXISTS (SELECT 1 FROM non_persistent_npc_attributes b WHERE b.npc_id = 14020);
INSERT IGNORE INTO non_persistent_npcs (id, family, species_id, loot_group_id, type, stf_variable_id, stf_file_id, level, faction, posture, moodID, state, scale)
  SELECT 14021, family, species_id, loot_group_id, 'object/mobile/shared_dressed_imperial_officer_f.iff', stf_variable_id, stf_file_id, 1, faction, posture, moodID, state, scale FROM non_persistent_npcs WHERE id = 12109;
INSERT INTO non_persistent_npc_attributes (npc_id, attribute_id, value, `order`)
  SELECT 14021, a.attribute_id, CASE t.name WHEN 'creature_ham_min' THEN 3000 WHEN 'creature_ham_max' THEN 3000 WHEN 'creature_is_aggressive' THEN 0 WHEN 'creature_is_roaming' THEN 0 WHEN 'stalking' THEN 0 WHEN 'creature_faction_points' THEN 30 ELSE IF(t.name IN ('creature_health', 'creature_action', 'creature_mind', 'creature_constitution', 'creature_focus', 'creature_quickness', 'creature_stamina', 'creature_strength', 'creature_willpower'), 3000, a.value) END, a.`order`
    FROM non_persistent_npc_attributes a INNER JOIN attributes t ON (t.id = a.attribute_id)
   WHERE a.npc_id = 12109 AND NOT EXISTS (SELECT 1 FROM non_persistent_npc_attributes b WHERE b.npc_id = 14021);
INSERT IGNORE INTO non_persistent_npcs (id, family, species_id, loot_group_id, type, stf_variable_id, stf_file_id, level, faction, posture, moodID, state, scale)
  SELECT 14022, family, species_id, loot_group_id, 'object/mobile/shared_dressed_droidengineer_trainer_human_male_01.iff', stf_variable_id, stf_file_id, 1, faction, posture, moodID, state, scale FROM non_persistent_npcs WHERE id = 12109;
INSERT INTO non_persistent_npc_attributes (npc_id, attribute_id, value, `order`)
  SELECT 14022, a.attribute_id, CASE t.name WHEN 'creature_ham_min' THEN 3000 WHEN 'creature_ham_max' THEN 3000 WHEN 'creature_is_aggressive' THEN 0 WHEN 'creature_is_roaming' THEN 0 WHEN 'stalking' THEN 0 WHEN 'creature_faction_points' THEN 30 ELSE IF(t.name IN ('creature_health', 'creature_action', 'creature_mind', 'creature_constitution', 'creature_focus', 'creature_quickness', 'creature_stamina', 'creature_strength', 'creature_willpower'), 3000, a.value) END, a.`order`
    FROM non_persistent_npc_attributes a INNER JOIN attributes t ON (t.id = a.attribute_id)
   WHERE a.npc_id = 12109 AND NOT EXISTS (SELECT 1 FROM non_persistent_npc_attributes b WHERE b.npc_id = 14022);
INSERT IGNORE INTO non_persistent_npcs (id, family, species_id, loot_group_id, type, stf_variable_id, stf_file_id, level, faction, posture, moodID, state, scale)
  SELECT 14023, family, species_id, loot_group_id, 'object/mobile/shared_dressed_bountyhunter_trainer_01.iff', 'bounty_hunter', stf_file_id, 25, faction, posture, moodID, state, scale FROM non_persistent_npcs WHERE id = 11025;
INSERT INTO non_persistent_npc_attributes (npc_id, attribute_id, value, `order`)
  SELECT 14023, a.attribute_id, CASE t.name WHEN 'creature_ham_min' THEN 6800 WHEN 'creature_ham_max' THEN 7600 WHEN 'creature_is_aggressive' THEN 0 WHEN 'creature_is_roaming' THEN 0 WHEN 'stalking' THEN 0 WHEN 'creature_faction_points' THEN 76 ELSE IF(t.name IN ('creature_health', 'creature_action', 'creature_mind', 'creature_constitution', 'creature_focus', 'creature_quickness', 'creature_stamina', 'creature_strength', 'creature_willpower'), 7200, a.value) END, a.`order`
    FROM non_persistent_npc_attributes a INNER JOIN attributes t ON (t.id = a.attribute_id)
   WHERE a.npc_id = 11025 AND NOT EXISTS (SELECT 1 FROM non_persistent_npc_attributes b WHERE b.npc_id = 14023);
INSERT IGNORE INTO non_persistent_npcs (id, family, species_id, loot_group_id, type, stf_variable_id, stf_file_id, level, faction, posture, moodID, state, scale)
  SELECT 14024, family, species_id, loot_group_id, type, 'pirate', stf_file_id, 12, faction, posture, moodID, state, scale FROM non_persistent_npcs WHERE id = 11020;
INSERT INTO non_persistent_npc_attributes (npc_id, attribute_id, value, `order`)
  SELECT 14024, a.attribute_id, CASE t.name WHEN 'creature_ham_min' THEN 1250 WHEN 'creature_ham_max' THEN 1350 WHEN 'creature_is_aggressive' THEN 0 WHEN 'creature_is_roaming' THEN 0 WHEN 'stalking' THEN 0 WHEN 'creature_faction_points' THEN 13 ELSE IF(t.name IN ('creature_health', 'creature_action', 'creature_mind', 'creature_constitution', 'creature_focus', 'creature_quickness', 'creature_stamina', 'creature_strength', 'creature_willpower'), 1300, a.value) END, a.`order`
    FROM non_persistent_npc_attributes a INNER JOIN attributes t ON (t.id = a.attribute_id)
   WHERE a.npc_id = 11020 AND NOT EXISTS (SELECT 1 FROM non_persistent_npc_attributes b WHERE b.npc_id = 14024);
INSERT IGNORE INTO non_persistent_npcs (id, family, species_id, loot_group_id, type, stf_variable_id, stf_file_id, level, faction, posture, moodID, state, scale)
  SELECT 14025, family, species_id, loot_group_id, 'object/mobile/shared_dressed_criminal_smuggler_human_male_01.iff', stf_variable_id, stf_file_id, 1, faction, posture, moodID, state, scale FROM non_persistent_npcs WHERE id = 12109;
INSERT INTO non_persistent_npc_attributes (npc_id, attribute_id, value, `order`)
  SELECT 14025, a.attribute_id, CASE t.name WHEN 'creature_ham_min' THEN 3000 WHEN 'creature_ham_max' THEN 3000 WHEN 'creature_is_aggressive' THEN 0 WHEN 'creature_is_roaming' THEN 0 WHEN 'stalking' THEN 0 WHEN 'creature_faction_points' THEN 30 ELSE IF(t.name IN ('creature_health', 'creature_action', 'creature_mind', 'creature_constitution', 'creature_focus', 'creature_quickness', 'creature_stamina', 'creature_strength', 'creature_willpower'), 3000, a.value) END, a.`order`
    FROM non_persistent_npc_attributes a INNER JOIN attributes t ON (t.id = a.attribute_id)
   WHERE a.npc_id = 12109 AND NOT EXISTS (SELECT 1 FROM non_persistent_npc_attributes b WHERE b.npc_id = 14025);
INSERT IGNORE INTO non_persistent_npcs (id, family, species_id, loot_group_id, type, stf_variable_id, stf_file_id, level, faction, posture, moodID, state, scale)
  SELECT 14026, family, species_id, loot_group_id, 'object/mobile/shared_dressed_criminal_pirate_human_male_01.iff', stf_variable_id, stf_file_id, 1, faction, posture, moodID, state, scale FROM non_persistent_npcs WHERE id = 12109;
INSERT INTO non_persistent_npc_attributes (npc_id, attribute_id, value, `order`)
  SELECT 14026, a.attribute_id, CASE t.name WHEN 'creature_ham_min' THEN 3000 WHEN 'creature_ham_max' THEN 3000 WHEN 'creature_is_aggressive' THEN 0 WHEN 'creature_is_roaming' THEN 0 WHEN 'stalking' THEN 0 WHEN 'creature_faction_points' THEN 30 ELSE IF(t.name IN ('creature_health', 'creature_action', 'creature_mind', 'creature_constitution', 'creature_focus', 'creature_quickness', 'creature_stamina', 'creature_strength', 'creature_willpower'), 3000, a.value) END, a.`order`
    FROM non_persistent_npc_attributes a INNER JOIN attributes t ON (t.id = a.attribute_id)
   WHERE a.npc_id = 12109 AND NOT EXISTS (SELECT 1 FROM non_persistent_npc_attributes b WHERE b.npc_id = 14026);
INSERT IGNORE INTO non_persistent_npcs (id, family, species_id, loot_group_id, type, stf_variable_id, stf_file_id, level, faction, posture, moodID, state, scale)
  SELECT 14027, family, species_id, loot_group_id, 'object/mobile/shared_dressed_criminal_thug_human_male_02.iff', 'bandit', stf_file_id, 5, faction, posture, moodID, state, scale FROM non_persistent_npcs WHERE id = 7612;
INSERT INTO non_persistent_npc_attributes (npc_id, attribute_id, value, `order`)
  SELECT 14027, a.attribute_id, CASE t.name WHEN 'creature_ham_min' THEN 285 WHEN 'creature_ham_max' THEN 408 WHEN 'creature_is_aggressive' THEN 0 WHEN 'creature_is_roaming' THEN 0 WHEN 'stalking' THEN 0 WHEN 'creature_faction_points' THEN 4 ELSE IF(t.name IN ('creature_health', 'creature_action', 'creature_mind', 'creature_constitution', 'creature_focus', 'creature_quickness', 'creature_stamina', 'creature_strength', 'creature_willpower'), 346, a.value) END, a.`order`
    FROM non_persistent_npc_attributes a INNER JOIN attributes t ON (t.id = a.attribute_id)
   WHERE a.npc_id = 7612 AND NOT EXISTS (SELECT 1 FROM non_persistent_npc_attributes b WHERE b.npc_id = 14027);
INSERT IGNORE INTO non_persistent_npcs (id, family, species_id, loot_group_id, type, stf_variable_id, stf_file_id, level, faction, posture, moodID, state, scale)
  SELECT 14028, family, species_id, loot_group_id, type, stf_variable_id, stf_file_id, 12, faction, posture, moodID, state, scale FROM non_persistent_npcs WHERE id = 11020;
INSERT INTO non_persistent_npc_attributes (npc_id, attribute_id, value, `order`)
  SELECT 14028, a.attribute_id, CASE t.name WHEN 'creature_ham_min' THEN 1250 WHEN 'creature_ham_max' THEN 1350 WHEN 'creature_is_aggressive' THEN 0 WHEN 'creature_is_roaming' THEN 0 WHEN 'stalking' THEN 0 WHEN 'creature_faction_points' THEN 13 ELSE IF(t.name IN ('creature_health', 'creature_action', 'creature_mind', 'creature_constitution', 'creature_focus', 'creature_quickness', 'creature_stamina', 'creature_strength', 'creature_willpower'), 1300, a.value) END, a.`order`
    FROM non_persistent_npc_attributes a INNER JOIN attributes t ON (t.id = a.attribute_id)
   WHERE a.npc_id = 11020 AND NOT EXISTS (SELECT 1 FROM non_persistent_npc_attributes b WHERE b.npc_id = 14028);
INSERT IGNORE INTO non_persistent_npcs (id, family, species_id, loot_group_id, type, stf_variable_id, stf_file_id, level, faction, posture, moodID, state, scale)
  SELECT 14029, family, species_id, loot_group_id, 'object/mobile/shared_dressed_marooned_pirate_hum_m.iff', 'pirate', stf_file_id, 9, faction, posture, moodID, state, scale FROM non_persistent_npcs WHERE id = 7043;
INSERT INTO non_persistent_npc_attributes (npc_id, attribute_id, value, `order`)
  SELECT 14029, a.attribute_id, CASE t.name WHEN 'creature_ham_min' THEN 680 WHEN 'creature_ham_max' THEN 830 WHEN 'creature_is_aggressive' THEN 0 WHEN 'creature_is_roaming' THEN 0 WHEN 'stalking' THEN 0 WHEN 'creature_faction_points' THEN 8 ELSE IF(t.name IN ('creature_health', 'creature_action', 'creature_mind', 'creature_constitution', 'creature_focus', 'creature_quickness', 'creature_stamina', 'creature_strength', 'creature_willpower'), 755, a.value) END, a.`order`
    FROM non_persistent_npc_attributes a INNER JOIN attributes t ON (t.id = a.attribute_id)
   WHERE a.npc_id = 7043 AND NOT EXISTS (SELECT 1 FROM non_persistent_npc_attributes b WHERE b.npc_id = 14029);
INSERT IGNORE INTO non_persistent_npcs (id, family, species_id, loot_group_id, type, stf_variable_id, stf_file_id, level, faction, posture, moodID, state, scale)
  SELECT 14030, family, species_id, loot_group_id, 'object/mobile/shared_dressed_criminal_smuggler_human_male_01.iff', stf_variable_id, stf_file_id, 1, faction, posture, moodID, state, scale FROM non_persistent_npcs WHERE id = 12109;
INSERT INTO non_persistent_npc_attributes (npc_id, attribute_id, value, `order`)
  SELECT 14030, a.attribute_id, CASE t.name WHEN 'creature_ham_min' THEN 3000 WHEN 'creature_ham_max' THEN 3000 WHEN 'creature_is_aggressive' THEN 0 WHEN 'creature_is_roaming' THEN 0 WHEN 'stalking' THEN 0 WHEN 'creature_faction_points' THEN 30 ELSE IF(t.name IN ('creature_health', 'creature_action', 'creature_mind', 'creature_constitution', 'creature_focus', 'creature_quickness', 'creature_stamina', 'creature_strength', 'creature_willpower'), 3000, a.value) END, a.`order`
    FROM non_persistent_npc_attributes a INNER JOIN attributes t ON (t.id = a.attribute_id)
   WHERE a.npc_id = 12109 AND NOT EXISTS (SELECT 1 FROM non_persistent_npc_attributes b WHERE b.npc_id = 14030);
INSERT IGNORE INTO non_persistent_npcs (id, family, species_id, loot_group_id, type, stf_variable_id, stf_file_id, level, faction, posture, moodID, state, scale)
  SELECT 14031, family, species_id, loot_group_id, 'object/mobile/shared_dressed_mercenary_strong_hum_m.iff', stf_variable_id, stf_file_id, 1, faction, posture, moodID, state, scale FROM non_persistent_npcs WHERE id = 12109;
INSERT INTO non_persistent_npc_attributes (npc_id, attribute_id, value, `order`)
  SELECT 14031, a.attribute_id, CASE t.name WHEN 'creature_ham_min' THEN 3000 WHEN 'creature_ham_max' THEN 3000 WHEN 'creature_is_aggressive' THEN 0 WHEN 'creature_is_roaming' THEN 0 WHEN 'stalking' THEN 0 WHEN 'creature_faction_points' THEN 30 ELSE IF(t.name IN ('creature_health', 'creature_action', 'creature_mind', 'creature_constitution', 'creature_focus', 'creature_quickness', 'creature_stamina', 'creature_strength', 'creature_willpower'), 3000, a.value) END, a.`order`
    FROM non_persistent_npc_attributes a INNER JOIN attributes t ON (t.id = a.attribute_id)
   WHERE a.npc_id = 12109 AND NOT EXISTS (SELECT 1 FROM non_persistent_npc_attributes b WHERE b.npc_id = 14031);
INSERT IGNORE INTO non_persistent_npcs (id, family, species_id, loot_group_id, type, stf_variable_id, stf_file_id, level, faction, posture, moodID, state, scale)
  SELECT 14032, family, species_id, loot_group_id, 'object/mobile/shared_dressed_commoner_old_human_male_02.iff', stf_variable_id, stf_file_id, 25, faction, posture, moodID, state, scale FROM non_persistent_npcs WHERE id = 11025;
INSERT INTO non_persistent_npc_attributes (npc_id, attribute_id, value, `order`)
  SELECT 14032, a.attribute_id, CASE t.name WHEN 'creature_ham_min' THEN 7100 WHEN 'creature_ham_max' THEN 7300 WHEN 'creature_is_aggressive' THEN 0 WHEN 'creature_is_roaming' THEN 0 WHEN 'stalking' THEN 0 WHEN 'creature_faction_points' THEN 73 ELSE IF(t.name IN ('creature_health', 'creature_action', 'creature_mind', 'creature_constitution', 'creature_focus', 'creature_quickness', 'creature_stamina', 'creature_strength', 'creature_willpower'), 7200, a.value) END, a.`order`
    FROM non_persistent_npc_attributes a INNER JOIN attributes t ON (t.id = a.attribute_id)
   WHERE a.npc_id = 11025 AND NOT EXISTS (SELECT 1 FROM non_persistent_npc_attributes b WHERE b.npc_id = 14032);
INSERT IGNORE INTO non_persistent_npcs (id, family, species_id, loot_group_id, type, stf_variable_id, stf_file_id, level, faction, posture, moodID, state, scale)
  SELECT 14033, family, species_id, loot_group_id, 'object/mobile/shared_dressed_imperial_officer_f.iff', stf_variable_id, stf_file_id, 1, faction, posture, moodID, state, scale FROM non_persistent_npcs WHERE id = 12109;
INSERT INTO non_persistent_npc_attributes (npc_id, attribute_id, value, `order`)
  SELECT 14033, a.attribute_id, CASE t.name WHEN 'creature_ham_min' THEN 3000 WHEN 'creature_ham_max' THEN 3000 WHEN 'creature_is_aggressive' THEN 0 WHEN 'creature_is_roaming' THEN 0 WHEN 'stalking' THEN 0 WHEN 'creature_faction_points' THEN 30 ELSE IF(t.name IN ('creature_health', 'creature_action', 'creature_mind', 'creature_constitution', 'creature_focus', 'creature_quickness', 'creature_stamina', 'creature_strength', 'creature_willpower'), 3000, a.value) END, a.`order`
    FROM non_persistent_npc_attributes a INNER JOIN attributes t ON (t.id = a.attribute_id)
   WHERE a.npc_id = 12109 AND NOT EXISTS (SELECT 1 FROM non_persistent_npc_attributes b WHERE b.npc_id = 14033);
INSERT IGNORE INTO non_persistent_npcs (id, family, species_id, loot_group_id, type, stf_variable_id, stf_file_id, level, faction, posture, moodID, state, scale)
  SELECT 14034, family, species_id, loot_group_id, 'object/mobile/shared_dressed_rebel_major_human_male_01.iff', stf_variable_id, stf_file_id, 1, faction, posture, moodID, state, scale FROM non_persistent_npcs WHERE id = 12109;
INSERT INTO non_persistent_npc_attributes (npc_id, attribute_id, value, `order`)
  SELECT 14034, a.attribute_id, CASE t.name WHEN 'creature_ham_min' THEN 5900 WHEN 'creature_ham_max' THEN 5900 WHEN 'creature_is_aggressive' THEN 0 WHEN 'creature_is_roaming' THEN 0 WHEN 'stalking' THEN 0 WHEN 'creature_faction_points' THEN 59 ELSE IF(t.name IN ('creature_health', 'creature_action', 'creature_mind', 'creature_constitution', 'creature_focus', 'creature_quickness', 'creature_stamina', 'creature_strength', 'creature_willpower'), 5900, a.value) END, a.`order`
    FROM non_persistent_npc_attributes a INNER JOIN attributes t ON (t.id = a.attribute_id)
   WHERE a.npc_id = 12109 AND NOT EXISTS (SELECT 1 FROM non_persistent_npc_attributes b WHERE b.npc_id = 14034);
INSERT IGNORE INTO non_persistent_npcs (id, family, species_id, loot_group_id, type, stf_variable_id, stf_file_id, level, faction, posture, moodID, state, scale)
  SELECT 14035, family, species_id, loot_group_id, 'object/mobile/shared_dressed_eisley_officer_bothan_female_01.iff', stf_variable_id, stf_file_id, 1, faction, posture, moodID, state, scale FROM non_persistent_npcs WHERE id = 12109;
INSERT INTO non_persistent_npc_attributes (npc_id, attribute_id, value, `order`)
  SELECT 14035, a.attribute_id, CASE t.name WHEN 'creature_ham_min' THEN 3000 WHEN 'creature_ham_max' THEN 3000 WHEN 'creature_is_aggressive' THEN 0 WHEN 'creature_is_roaming' THEN 0 WHEN 'stalking' THEN 0 WHEN 'creature_faction_points' THEN 30 ELSE IF(t.name IN ('creature_health', 'creature_action', 'creature_mind', 'creature_constitution', 'creature_focus', 'creature_quickness', 'creature_stamina', 'creature_strength', 'creature_willpower'), 3000, a.value) END, a.`order`
    FROM non_persistent_npc_attributes a INNER JOIN attributes t ON (t.id = a.attribute_id)
   WHERE a.npc_id = 12109 AND NOT EXISTS (SELECT 1 FROM non_persistent_npc_attributes b WHERE b.npc_id = 14035);
INSERT IGNORE INTO non_persistent_npcs (id, family, species_id, loot_group_id, type, stf_variable_id, stf_file_id, level, faction, posture, moodID, state, scale)
  SELECT 14036, family, species_id, loot_group_id, 'object/mobile/shared_dressed_rebel_specforce_captain_human_female_01.iff', stf_variable_id, stf_file_id, 1, faction, posture, moodID, state, scale FROM non_persistent_npcs WHERE id = 12109;
INSERT INTO non_persistent_npc_attributes (npc_id, attribute_id, value, `order`)
  SELECT 14036, a.attribute_id, CASE t.name WHEN 'creature_ham_min' THEN 5400 WHEN 'creature_ham_max' THEN 5400 WHEN 'creature_is_aggressive' THEN 0 WHEN 'creature_is_roaming' THEN 0 WHEN 'stalking' THEN 0 WHEN 'creature_faction_points' THEN 54 ELSE IF(t.name IN ('creature_health', 'creature_action', 'creature_mind', 'creature_constitution', 'creature_focus', 'creature_quickness', 'creature_stamina', 'creature_strength', 'creature_willpower'), 5400, a.value) END, a.`order`
    FROM non_persistent_npc_attributes a INNER JOIN attributes t ON (t.id = a.attribute_id)
   WHERE a.npc_id = 12109 AND NOT EXISTS (SELECT 1 FROM non_persistent_npc_attributes b WHERE b.npc_id = 14036);
INSERT IGNORE INTO non_persistent_npcs (id, family, species_id, loot_group_id, type, stf_variable_id, stf_file_id, level, faction, posture, moodID, state, scale)
  SELECT 14037, family, species_id, loot_group_id, 'object/mobile/shared_dressed_artisan_trainer_01.iff', stf_variable_id, stf_file_id, 1, faction, posture, moodID, state, scale FROM non_persistent_npcs WHERE id = 12109;
INSERT INTO non_persistent_npc_attributes (npc_id, attribute_id, value, `order`)
  SELECT 14037, a.attribute_id, CASE t.name WHEN 'creature_ham_min' THEN 3000 WHEN 'creature_ham_max' THEN 3000 WHEN 'creature_is_aggressive' THEN 0 WHEN 'creature_is_roaming' THEN 0 WHEN 'stalking' THEN 0 WHEN 'creature_faction_points' THEN 30 ELSE IF(t.name IN ('creature_health', 'creature_action', 'creature_mind', 'creature_constitution', 'creature_focus', 'creature_quickness', 'creature_stamina', 'creature_strength', 'creature_willpower'), 3000, a.value) END, a.`order`
    FROM non_persistent_npc_attributes a INNER JOIN attributes t ON (t.id = a.attribute_id)
   WHERE a.npc_id = 12109 AND NOT EXISTS (SELECT 1 FROM non_persistent_npc_attributes b WHERE b.npc_id = 14037);
INSERT IGNORE INTO non_persistent_npcs (id, family, species_id, loot_group_id, type, stf_variable_id, stf_file_id, level, faction, posture, moodID, state, scale)
  SELECT 14038, family, species_id, loot_group_id, 'object/mobile/shared_dressed_imperial_general_m.iff', stf_variable_id, stf_file_id, 25, faction, posture, moodID, state, scale FROM non_persistent_npcs WHERE id = 12234;
INSERT INTO non_persistent_npc_attributes (npc_id, attribute_id, value, `order`)
  SELECT 14038, a.attribute_id, CASE t.name WHEN 'creature_ham_min' THEN 8100 WHEN 'creature_ham_max' THEN 8300 WHEN 'creature_is_aggressive' THEN 0 WHEN 'creature_is_roaming' THEN 0 WHEN 'stalking' THEN 0 WHEN 'creature_faction_points' THEN 83 ELSE IF(t.name IN ('creature_health', 'creature_action', 'creature_mind', 'creature_constitution', 'creature_focus', 'creature_quickness', 'creature_stamina', 'creature_strength', 'creature_willpower'), 8200, a.value) END, a.`order`
    FROM non_persistent_npc_attributes a INNER JOIN attributes t ON (t.id = a.attribute_id)
   WHERE a.npc_id = 12234 AND NOT EXISTS (SELECT 1 FROM non_persistent_npc_attributes b WHERE b.npc_id = 14038);
INSERT IGNORE INTO non_persistent_npcs (id, family, species_id, loot_group_id, type, stf_variable_id, stf_file_id, level, faction, posture, moodID, state, scale)
  SELECT 14039, family, species_id, loot_group_id, 'object/mobile/shared_dressed_imperial_officer_m_5.iff', stf_variable_id, stf_file_id, 1, faction, posture, moodID, state, scale FROM non_persistent_npcs WHERE id = 12109;
INSERT INTO non_persistent_npc_attributes (npc_id, attribute_id, value, `order`)
  SELECT 14039, a.attribute_id, CASE t.name WHEN 'creature_ham_min' THEN 3000 WHEN 'creature_ham_max' THEN 3000 WHEN 'creature_is_aggressive' THEN 0 WHEN 'creature_is_roaming' THEN 0 WHEN 'stalking' THEN 0 WHEN 'creature_faction_points' THEN 30 ELSE IF(t.name IN ('creature_health', 'creature_action', 'creature_mind', 'creature_constitution', 'creature_focus', 'creature_quickness', 'creature_stamina', 'creature_strength', 'creature_willpower'), 3000, a.value) END, a.`order`
    FROM non_persistent_npc_attributes a INNER JOIN attributes t ON (t.id = a.attribute_id)
   WHERE a.npc_id = 12109 AND NOT EXISTS (SELECT 1 FROM non_persistent_npc_attributes b WHERE b.npc_id = 14039);
INSERT IGNORE INTO non_persistent_npcs (id, family, species_id, loot_group_id, type, stf_variable_id, stf_file_id, level, faction, posture, moodID, state, scale)
  SELECT 14040, family, species_id, loot_group_id, 'object/mobile/shared_dressed_rebel_pilot_human_male_01.iff', stf_variable_id, stf_file_id, 1, faction, posture, moodID, state, scale FROM non_persistent_npcs WHERE id = 12109;
INSERT INTO non_persistent_npc_attributes (npc_id, attribute_id, value, `order`)
  SELECT 14040, a.attribute_id, CASE t.name WHEN 'creature_ham_min' THEN 3000 WHEN 'creature_ham_max' THEN 3000 WHEN 'creature_is_aggressive' THEN 0 WHEN 'creature_is_roaming' THEN 0 WHEN 'stalking' THEN 0 WHEN 'creature_faction_points' THEN 30 ELSE IF(t.name IN ('creature_health', 'creature_action', 'creature_mind', 'creature_constitution', 'creature_focus', 'creature_quickness', 'creature_stamina', 'creature_strength', 'creature_willpower'), 3000, a.value) END, a.`order`
    FROM non_persistent_npc_attributes a INNER JOIN attributes t ON (t.id = a.attribute_id)
   WHERE a.npc_id = 12109 AND NOT EXISTS (SELECT 1 FROM non_persistent_npc_attributes b WHERE b.npc_id = 14040);
INSERT IGNORE INTO non_persistent_npcs (id, family, species_id, loot_group_id, type, stf_variable_id, stf_file_id, level, faction, posture, moodID, state, scale)
  SELECT 14041, family, species_id, loot_group_id, 'object/mobile/shared_dressed_rebel_pilot_human_male_02.iff', stf_variable_id, stf_file_id, 1, faction, posture, moodID, state, scale FROM non_persistent_npcs WHERE id = 12109;
INSERT INTO non_persistent_npc_attributes (npc_id, attribute_id, value, `order`)
  SELECT 14041, a.attribute_id, CASE t.name WHEN 'creature_ham_min' THEN 3000 WHEN 'creature_ham_max' THEN 3000 WHEN 'creature_is_aggressive' THEN 0 WHEN 'creature_is_roaming' THEN 0 WHEN 'stalking' THEN 0 WHEN 'creature_faction_points' THEN 30 ELSE IF(t.name IN ('creature_health', 'creature_action', 'creature_mind', 'creature_constitution', 'creature_focus', 'creature_quickness', 'creature_stamina', 'creature_strength', 'creature_willpower'), 3000, a.value) END, a.`order`
    FROM non_persistent_npc_attributes a INNER JOIN attributes t ON (t.id = a.attribute_id)
   WHERE a.npc_id = 12109 AND NOT EXISTS (SELECT 1 FROM non_persistent_npc_attributes b WHERE b.npc_id = 14041);
INSERT IGNORE INTO non_persistent_npcs (id, family, species_id, loot_group_id, type, stf_variable_id, stf_file_id, level, faction, posture, moodID, state, scale)
  SELECT 14042, family, species_id, loot_group_id, 'object/mobile/shared_dressed_mand_miner_hum_01.iff', stf_variable_id, stf_file_id, 1, faction, posture, moodID, state, scale FROM non_persistent_npcs WHERE id = 12109;
INSERT INTO non_persistent_npc_attributes (npc_id, attribute_id, value, `order`)
  SELECT 14042, a.attribute_id, CASE t.name WHEN 'creature_ham_min' THEN 3000 WHEN 'creature_ham_max' THEN 3000 WHEN 'creature_is_aggressive' THEN 0 WHEN 'creature_is_roaming' THEN 0 WHEN 'stalking' THEN 0 WHEN 'creature_faction_points' THEN 30 ELSE IF(t.name IN ('creature_health', 'creature_action', 'creature_mind', 'creature_constitution', 'creature_focus', 'creature_quickness', 'creature_stamina', 'creature_strength', 'creature_willpower'), 3000, a.value) END, a.`order`
    FROM non_persistent_npc_attributes a INNER JOIN attributes t ON (t.id = a.attribute_id)
   WHERE a.npc_id = 12109 AND NOT EXISTS (SELECT 1 FROM non_persistent_npc_attributes b WHERE b.npc_id = 14042);
INSERT IGNORE INTO non_persistent_npcs (id, family, species_id, loot_group_id, type, stf_variable_id, stf_file_id, level, faction, posture, moodID, state, scale)
  SELECT 14043, family, species_id, loot_group_id, 'object/mobile/shared_dressed_mand_miner_hum_03.iff', stf_variable_id, stf_file_id, 1, faction, posture, moodID, state, scale FROM non_persistent_npcs WHERE id = 12109;
INSERT INTO non_persistent_npc_attributes (npc_id, attribute_id, value, `order`)
  SELECT 14043, a.attribute_id, CASE t.name WHEN 'creature_ham_min' THEN 3000 WHEN 'creature_ham_max' THEN 3000 WHEN 'creature_is_aggressive' THEN 0 WHEN 'creature_is_roaming' THEN 0 WHEN 'stalking' THEN 0 WHEN 'creature_faction_points' THEN 30 ELSE IF(t.name IN ('creature_health', 'creature_action', 'creature_mind', 'creature_constitution', 'creature_focus', 'creature_quickness', 'creature_stamina', 'creature_strength', 'creature_willpower'), 3000, a.value) END, a.`order`
    FROM non_persistent_npc_attributes a INNER JOIN attributes t ON (t.id = a.attribute_id)
   WHERE a.npc_id = 12109 AND NOT EXISTS (SELECT 1 FROM non_persistent_npc_attributes b WHERE b.npc_id = 14043);
INSERT IGNORE INTO non_persistent_npcs (id, family, species_id, loot_group_id, type, stf_variable_id, stf_file_id, level, faction, posture, moodID, state, scale)
  SELECT 14044, family, species_id, loot_group_id, type, stf_variable_id, stf_file_id, 25, faction, posture, moodID, state, scale FROM non_persistent_npcs WHERE id = 5929;
INSERT INTO non_persistent_npc_attributes (npc_id, attribute_id, value, `order`)
  SELECT 14044, a.attribute_id, CASE t.name WHEN 'creature_ham_min' THEN 8200 WHEN 'creature_ham_max' THEN 8400 WHEN 'creature_is_aggressive' THEN 0 WHEN 'creature_is_roaming' THEN 0 WHEN 'stalking' THEN 0 WHEN 'creature_faction_points' THEN 84 WHEN 'creature_damage_min' THEN 190 WHEN 'creature_damage_max' THEN 220 ELSE IF(t.name IN ('creature_health', 'creature_action', 'creature_mind', 'creature_constitution', 'creature_focus', 'creature_quickness', 'creature_stamina', 'creature_strength', 'creature_willpower'), 8300, a.value) END, a.`order`
    FROM non_persistent_npc_attributes a INNER JOIN attributes t ON (t.id = a.attribute_id)
   WHERE a.npc_id = 5929 AND NOT EXISTS (SELECT 1 FROM non_persistent_npc_attributes b WHERE b.npc_id = 14044);
INSERT IGNORE INTO non_persistent_npcs (id, family, species_id, loot_group_id, type, stf_variable_id, stf_file_id, level, faction, posture, moodID, state, scale)
  SELECT 14045, family, species_id, loot_group_id, type, stf_variable_id, stf_file_id, 26, faction, posture, moodID, state, scale FROM non_persistent_npcs WHERE id = 5929;
INSERT INTO non_persistent_npc_attributes (npc_id, attribute_id, value, `order`)
  SELECT 14045, a.attribute_id, CASE t.name WHEN 'creature_ham_min' THEN 8400 WHEN 'creature_ham_max' THEN 8600 WHEN 'creature_is_aggressive' THEN 0 WHEN 'creature_is_roaming' THEN 0 WHEN 'stalking' THEN 0 WHEN 'creature_faction_points' THEN 86 WHEN 'creature_damage_min' THEN 190 WHEN 'creature_damage_max' THEN 220 ELSE IF(t.name IN ('creature_health', 'creature_action', 'creature_mind', 'creature_constitution', 'creature_focus', 'creature_quickness', 'creature_stamina', 'creature_strength', 'creature_willpower'), 8500, a.value) END, a.`order`
    FROM non_persistent_npc_attributes a INNER JOIN attributes t ON (t.id = a.attribute_id)
   WHERE a.npc_id = 5929 AND NOT EXISTS (SELECT 1 FROM non_persistent_npc_attributes b WHERE b.npc_id = 14045);
INSERT IGNORE INTO non_persistent_npcs (id, family, species_id, loot_group_id, type, stf_variable_id, stf_file_id, level, faction, posture, moodID, state, scale)
  SELECT 14046, family, species_id, loot_group_id, 'object/mobile/shared_dressed_commoner_tatooine_nikto_male_04.iff', stf_variable_id, stf_file_id, 1, faction, posture, moodID, state, scale FROM non_persistent_npcs WHERE id = 12109;
INSERT INTO non_persistent_npc_attributes (npc_id, attribute_id, value, `order`)
  SELECT 14046, a.attribute_id, CASE t.name WHEN 'creature_ham_min' THEN 3000 WHEN 'creature_ham_max' THEN 3000 WHEN 'creature_is_aggressive' THEN 0 WHEN 'creature_is_roaming' THEN 0 WHEN 'stalking' THEN 0 WHEN 'creature_faction_points' THEN 30 ELSE IF(t.name IN ('creature_health', 'creature_action', 'creature_mind', 'creature_constitution', 'creature_focus', 'creature_quickness', 'creature_stamina', 'creature_strength', 'creature_willpower'), 3000, a.value) END, a.`order`
    FROM non_persistent_npc_attributes a INNER JOIN attributes t ON (t.id = a.attribute_id)
   WHERE a.npc_id = 12109 AND NOT EXISTS (SELECT 1 FROM non_persistent_npc_attributes b WHERE b.npc_id = 14046);

-- what the givers say: seven pages for each job, seven besides, then what is said for each job on going back to work, giving up and bringing the wrong thing
INSERT IGNORE INTO conversations (id, description) VALUES
  (301, 'the Rebels: the record keeper'),
  (302, 'the Rebels: C-3PO'),
  (303, 'the Rebels: Qual''do Herm'),
  (304, 'the Rebels: Wedge Antilles'),
  (305, 'the Rebels: Leia Organa'),
  (306, 'the Rebels: Nien Nunb'),
  (307, 'the Rebels: Han Solo'),
  (308, 'the Rebels: Captain Ackbar'),
  (309, 'the Rebels: Mon Mothma'),
  (310, 'the Rebels: Jan Dodonna'),
  (311, 'the Rebels: Luke Skywalker');

INSERT IGNORE INTO conversation_options (id, customText, stf_file, stf_variable, event, pageLink) VALUES
  (10001, NULL, 'theme_park_rebel/c3po', 'player_1_1', 47, 2),
  (10002, NULL, 'theme_park_rebel/c3po', 'player_2_1', 0, 3),
  (10003, NULL, 'theme_park_rebel/c3po', 'player_3_1', 0, 4),
  (10004, NULL, 'theme_park_rebel/c3po', 'player_1_1', 47, 2),
  (10005, NULL, 'theme_park_rebel/c3po', 'player_2_1', 0, 3),
  (10006, NULL, 'theme_park_rebel/c3po', 'player_sorry_1', 0, 36),
  (10007, NULL, 'theme_park_rebel/c3po', 'player_reset_1', 48, 40),
  (10008, NULL, 'theme_park_rebel/c3po', 'player_1_2', 47, 9),
  (10009, NULL, 'theme_park_rebel/c3po', 'player_2_2', 0, 10),
  (10010, NULL, 'theme_park_rebel/c3po', 'player_3_2', 0, 11),
  (10011, NULL, 'theme_park_rebel/c3po', 'player_1_2', 47, 9),
  (10012, NULL, 'theme_park_rebel/c3po', 'player_2_2', 0, 10),
  (10013, NULL, 'theme_park_rebel/c3po', 'player_sorry_2', 0, 37),
  (10014, NULL, 'theme_park_rebel/c3po', 'player_reset_2', 48, 41),
  (10015, NULL, 'theme_park_rebel/c3po', 'player_1_3', 47, 16),
  (10016, NULL, 'theme_park_rebel/c3po', 'player_2_3', 0, 17),
  (10017, NULL, 'theme_park_rebel/c3po', 'player_3_3', 0, 18),
  (10018, NULL, 'theme_park_rebel/c3po', 'player_1_3', 47, 16),
  (10019, NULL, 'theme_park_rebel/c3po', 'player_2_3', 0, 17),
  (10020, NULL, 'theme_park_rebel/c3po', 'player_sorry_3', 0, 38),
  (10021, NULL, 'theme_park_rebel/c3po', 'player_reset_3', 48, 42),
  (10022, NULL, 'theme_park_rebel/c3po', 'player_1_4', 47, 23),
  (10023, NULL, 'theme_park_rebel/c3po', 'player_2_4', 0, 24),
  (10024, NULL, 'theme_park_rebel/c3po', 'player_3_4', 0, 25),
  (10025, NULL, 'theme_park_rebel/c3po', 'player_1_4', 47, 23),
  (10026, NULL, 'theme_park_rebel/c3po', 'player_2_4', 0, 24),
  (10027, NULL, 'theme_park_rebel/c3po', 'player_sorry_4', 0, 39),
  (10028, NULL, 'theme_park_rebel/c3po', 'player_reset_4', 48, 43),
  (10029, NULL, 'theme_park_rebel/qualdo_herm', 'player_1_1', 47, 2),
  (10030, NULL, 'theme_park_rebel/qualdo_herm', 'player_2_1', 0, 3),
  (10031, NULL, 'theme_park_rebel/qualdo_herm', 'player_3_1', 0, 4),
  (10032, NULL, 'theme_park_rebel/qualdo_herm', 'player_1_1', 47, 2),
  (10033, NULL, 'theme_park_rebel/qualdo_herm', 'player_2_1', 0, 3),
  (10034, NULL, 'theme_park_rebel/qualdo_herm', 'player_sorry_1', 0, 36),
  (10035, NULL, 'theme_park_rebel/qualdo_herm', 'player_reset_1', 48, 40),
  (10036, NULL, 'theme_park_rebel/qualdo_herm', 'player_1_2', 47, 9),
  (10037, NULL, 'theme_park_rebel/qualdo_herm', 'player_2_2', 0, 10),
  (10038, NULL, 'theme_park_rebel/qualdo_herm', 'player_3_2', 0, 11),
  (10039, NULL, 'theme_park_rebel/qualdo_herm', 'player_1_2', 47, 9),
  (10040, NULL, 'theme_park_rebel/qualdo_herm', 'player_2_2', 0, 10),
  (10041, NULL, 'theme_park_rebel/qualdo_herm', 'player_sorry_2', 0, 37),
  (10042, NULL, 'theme_park_rebel/qualdo_herm', 'player_reset_2', 48, 41),
  (10043, NULL, 'theme_park_rebel/qualdo_herm', 'player_1_3', 47, 16),
  (10044, NULL, 'theme_park_rebel/qualdo_herm', 'player_2_3', 0, 17),
  (10045, NULL, 'theme_park_rebel/qualdo_herm', 'player_3_3', 0, 18),
  (10046, NULL, 'theme_park_rebel/qualdo_herm', 'player_1_3', 47, 16),
  (10047, NULL, 'theme_park_rebel/qualdo_herm', 'player_2_3', 0, 17),
  (10048, NULL, 'theme_park_rebel/qualdo_herm', 'player_sorry_3', 0, 38),
  (10049, NULL, 'theme_park_rebel/qualdo_herm', 'player_reset_3', 48, 42),
  (10050, NULL, 'theme_park_rebel/qualdo_herm', 'player_1_4', 47, 23),
  (10051, NULL, 'theme_park_rebel/qualdo_herm', 'player_2_4', 0, 24),
  (10052, NULL, 'theme_park_rebel/qualdo_herm', 'player_3_4', 0, 25),
  (10053, NULL, 'theme_park_rebel/qualdo_herm', 'player_1_4', 47, 23),
  (10054, NULL, 'theme_park_rebel/qualdo_herm', 'player_2_4', 0, 24),
  (10055, NULL, 'theme_park_rebel/qualdo_herm', 'player_sorry_4', 0, 39),
  (10056, NULL, 'theme_park_rebel/qualdo_herm', 'player_reset_4', 48, 43),
  (10057, NULL, 'theme_park_rebel/qualdo_herm', 'player_sorry_2', 0, 37),
  (10058, NULL, 'theme_park_rebel/qualdo_herm', 'player_reset_2', 48, 41),
  (10059, NULL, 'theme_park_rebel/qualdo_herm', 'player_sorry_3', 0, 38),
  (10060, NULL, 'theme_park_rebel/qualdo_herm', 'player_reset_3', 48, 42),
  (10061, NULL, 'theme_park_rebel/wedge_antilles', 'player_1_1', 47, 2),
  (10062, NULL, 'theme_park_rebel/wedge_antilles', 'player_2_1', 0, 3),
  (10063, NULL, 'theme_park_rebel/wedge_antilles', 'player_3_1', 0, 4),
  (10064, NULL, 'theme_park_rebel/wedge_antilles', 'player_1_1', 47, 2),
  (10065, NULL, 'theme_park_rebel/wedge_antilles', 'player_2_1', 0, 3),
  (10066, NULL, 'theme_park_rebel/wedge_antilles', 'player_sorry_1', 0, 43),
  (10067, NULL, 'theme_park_rebel/wedge_antilles', 'player_reset_1', 48, 48),
  (10068, NULL, 'theme_park_rebel/wedge_antilles', 'player_1_2', 47, 9),
  (10069, NULL, 'theme_park_rebel/wedge_antilles', 'player_2_2', 0, 10),
  (10070, NULL, 'theme_park_rebel/wedge_antilles', 'player_3_2', 0, 11),
  (10071, NULL, 'theme_park_rebel/wedge_antilles', 'player_1_2', 47, 9),
  (10072, NULL, 'theme_park_rebel/wedge_antilles', 'player_2_2', 0, 10),
  (10073, NULL, 'theme_park_rebel/wedge_antilles', 'player_sorry_2', 0, 44),
  (10074, NULL, 'theme_park_rebel/wedge_antilles', 'player_reset_2', 48, 49),
  (10075, NULL, 'theme_park_rebel/wedge_antilles', 'player_1_3', 47, 16),
  (10076, NULL, 'theme_park_rebel/wedge_antilles', 'player_2_3', 0, 17),
  (10077, NULL, 'theme_park_rebel/wedge_antilles', 'player_3_3', 0, 18),
  (10078, NULL, 'theme_park_rebel/wedge_antilles', 'player_1_3', 47, 16),
  (10079, NULL, 'theme_park_rebel/wedge_antilles', 'player_2_3', 0, 17),
  (10080, NULL, 'theme_park_rebel/wedge_antilles', 'player_sorry_3', 0, 45),
  (10081, NULL, 'theme_park_rebel/wedge_antilles', 'player_reset_3', 48, 50),
  (10082, NULL, 'theme_park_rebel/wedge_antilles', 'player_1_4', 47, 23),
  (10083, NULL, 'theme_park_rebel/wedge_antilles', 'player_2_4', 0, 24),
  (10084, NULL, 'theme_park_rebel/wedge_antilles', 'player_3_4', 0, 25),
  (10085, NULL, 'theme_park_rebel/wedge_antilles', 'player_1_4', 47, 23),
  (10086, NULL, 'theme_park_rebel/wedge_antilles', 'player_2_4', 0, 24),
  (10087, NULL, 'theme_park_rebel/wedge_antilles', 'player_sorry_4', 0, 46),
  (10088, NULL, 'theme_park_rebel/wedge_antilles', 'player_reset_4', 48, 51),
  (10089, NULL, 'theme_park_rebel/wedge_antilles', 'player_1_5', 47, 30),
  (10090, NULL, 'theme_park_rebel/wedge_antilles', 'player_2_5', 0, 31),
  (10091, NULL, 'theme_park_rebel/wedge_antilles', 'player_3_5', 0, 32),
  (10092, NULL, 'theme_park_rebel/wedge_antilles', 'player_1_5', 47, 30),
  (10093, NULL, 'theme_park_rebel/wedge_antilles', 'player_2_5', 0, 31),
  (10094, NULL, 'theme_park_rebel/wedge_antilles', 'player_sorry_5', 0, 47),
  (10095, NULL, 'theme_park_rebel/wedge_antilles', 'player_reset_5', 48, 52),
  (10096, NULL, 'theme_park_rebel/wedge_antilles', 'player_sorry_3', 0, 45),
  (10097, NULL, 'theme_park_rebel/wedge_antilles', 'player_reset_3', 48, 50),
  (10098, NULL, 'theme_park_rebel/wedge_antilles', 'player_sorry_5', 0, 47),
  (10099, NULL, 'theme_park_rebel/wedge_antilles', 'player_reset_5', 48, 52),
  (10100, NULL, 'theme_park_rebel/princess_leia', 'player_1_1', 47, 2),
  (10101, NULL, 'theme_park_rebel/princess_leia', 'player_2_1', 0, 3),
  (10102, NULL, 'theme_park_rebel/princess_leia', 'player_3_1', 0, 4),
  (10103, NULL, 'theme_park_rebel/princess_leia', 'player_1_1', 47, 2),
  (10104, NULL, 'theme_park_rebel/princess_leia', 'player_2_1', 0, 3),
  (10105, NULL, 'theme_park_rebel/princess_leia', 'player_sorry_1', 0, 43),
  (10106, NULL, 'theme_park_rebel/princess_leia', 'player_reset_1', 48, 48),
  (10107, NULL, 'theme_park_rebel/princess_leia', 'player_1_2', 47, 9),
  (10108, NULL, 'theme_park_rebel/princess_leia', 'player_2_2', 0, 10),
  (10109, NULL, 'theme_park_rebel/princess_leia', 'player_3_2', 0, 11),
  (10110, NULL, 'theme_park_rebel/princess_leia', 'player_1_2', 47, 9),
  (10111, NULL, 'theme_park_rebel/princess_leia', 'player_2_2', 0, 10),
  (10112, NULL, 'theme_park_rebel/princess_leia', 'player_sorry_2', 0, 44),
  (10113, NULL, 'theme_park_rebel/princess_leia', 'player_reset_2', 48, 49),
  (10114, NULL, 'theme_park_rebel/princess_leia', 'player_1_3', 47, 16),
  (10115, NULL, 'theme_park_rebel/princess_leia', 'player_2_3', 0, 17),
  (10116, NULL, 'theme_park_rebel/princess_leia', 'player_3_3', 0, 18),
  (10117, NULL, 'theme_park_rebel/princess_leia', 'player_1_3', 47, 16),
  (10118, NULL, 'theme_park_rebel/princess_leia', 'player_2_3', 0, 17),
  (10119, NULL, 'theme_park_rebel/princess_leia', 'player_sorry_3', 0, 45),
  (10120, NULL, 'theme_park_rebel/princess_leia', 'player_reset_3', 48, 50),
  (10121, NULL, 'theme_park_rebel/princess_leia', 'player_1_4', 47, 23),
  (10122, NULL, 'theme_park_rebel/princess_leia', 'player_2_4', 0, 24),
  (10123, NULL, 'theme_park_rebel/princess_leia', 'player_3_4', 0, 25),
  (10124, NULL, 'theme_park_rebel/princess_leia', 'player_1_4', 47, 23),
  (10125, NULL, 'theme_park_rebel/princess_leia', 'player_2_4', 0, 24),
  (10126, NULL, 'theme_park_rebel/princess_leia', 'player_sorry_4', 0, 46),
  (10127, NULL, 'theme_park_rebel/princess_leia', 'player_reset_4', 48, 51),
  (10128, NULL, 'theme_park_rebel/princess_leia', 'player_1_5', 47, 30),
  (10129, NULL, 'theme_park_rebel/princess_leia', 'player_2_5', 0, 31),
  (10130, NULL, 'theme_park_rebel/princess_leia', 'player_3_5', 0, 32),
  (10131, NULL, 'theme_park_rebel/princess_leia', 'player_1_5', 47, 30),
  (10132, NULL, 'theme_park_rebel/princess_leia', 'player_2_5', 0, 31),
  (10133, NULL, 'theme_park_rebel/princess_leia', 'player_sorry_5', 0, 47),
  (10134, NULL, 'theme_park_rebel/princess_leia', 'player_reset_5', 48, 52),
  (10135, NULL, 'theme_park_rebel/nien_nunb', 'player_1_1', 47, 2),
  (10136, NULL, 'theme_park_rebel/nien_nunb', 'player_2_1', 0, 3),
  (10137, NULL, 'theme_park_rebel/nien_nunb', 'player_3_1', 0, 4),
  (10138, NULL, 'theme_park_rebel/nien_nunb', 'player_1_1', 47, 2),
  (10139, NULL, 'theme_park_rebel/nien_nunb', 'player_2_1', 0, 3),
  (10140, NULL, 'theme_park_rebel/nien_nunb', 'player_sorry_1', 0, 36),
  (10141, NULL, 'theme_park_rebel/nien_nunb', 'player_reset_1', 48, 40),
  (10142, NULL, 'theme_park_rebel/nien_nunb', 'player_1_2', 47, 9),
  (10143, NULL, 'theme_park_rebel/nien_nunb', 'player_2_2', 0, 10),
  (10144, NULL, 'theme_park_rebel/nien_nunb', 'player_3_2', 0, 11),
  (10145, NULL, 'theme_park_rebel/nien_nunb', 'player_1_2', 47, 9),
  (10146, NULL, 'theme_park_rebel/nien_nunb', 'player_2_2', 0, 10),
  (10147, NULL, 'theme_park_rebel/nien_nunb', 'player_sorry_2', 0, 37),
  (10148, NULL, 'theme_park_rebel/nien_nunb', 'player_reset_2', 48, 41),
  (10149, NULL, 'theme_park_rebel/nien_nunb', 'player_1_3', 47, 16),
  (10150, NULL, 'theme_park_rebel/nien_nunb', 'player_2_3', 0, 17),
  (10151, NULL, 'theme_park_rebel/nien_nunb', 'player_3_3', 0, 18),
  (10152, NULL, 'theme_park_rebel/nien_nunb', 'player_1_3', 47, 16),
  (10153, NULL, 'theme_park_rebel/nien_nunb', 'player_2_3', 0, 17),
  (10154, NULL, 'theme_park_rebel/nien_nunb', 'player_sorry_3', 0, 38),
  (10155, NULL, 'theme_park_rebel/nien_nunb', 'player_reset_3', 48, 42),
  (10156, NULL, 'theme_park_rebel/nien_nunb', 'player_1_4', 47, 23),
  (10157, NULL, 'theme_park_rebel/nien_nunb', 'player_2_4', 0, 24),
  (10158, NULL, 'theme_park_rebel/nien_nunb', 'player_3_4', 0, 25),
  (10159, NULL, 'theme_park_rebel/nien_nunb', 'player_1_4', 47, 23),
  (10160, NULL, 'theme_park_rebel/nien_nunb', 'player_2_4', 0, 24),
  (10161, NULL, 'theme_park_rebel/nien_nunb', 'player_sorry_4', 0, 39),
  (10162, NULL, 'theme_park_rebel/nien_nunb', 'player_reset_4', 48, 43),
  (10163, NULL, 'theme_park_rebel/nien_nunb', 'player_sorry_4', 0, 39),
  (10164, NULL, 'theme_park_rebel/nien_nunb', 'player_reset_4', 48, 43),
  (10165, NULL, 'theme_park_rebel/han_solo', 'player_1_1', 47, 2),
  (10166, NULL, 'theme_park_rebel/han_solo', 'player_2_1', 0, 3),
  (10167, NULL, 'theme_park_rebel/han_solo', 'player_3_1', 0, 4),
  (10168, NULL, 'theme_park_rebel/han_solo', 'player_1_1', 47, 2),
  (10169, NULL, 'theme_park_rebel/han_solo', 'player_2_1', 0, 3),
  (10170, NULL, 'theme_park_rebel/han_solo', 'player_sorry_1', 0, 43),
  (10171, NULL, 'theme_park_rebel/han_solo', 'player_reset_1', 48, 48),
  (10172, NULL, 'theme_park_rebel/han_solo', 'player_1_2', 47, 9),
  (10173, NULL, 'theme_park_rebel/han_solo', 'player_2_2', 0, 10),
  (10174, NULL, 'theme_park_rebel/han_solo', 'player_3_2', 0, 11),
  (10175, NULL, 'theme_park_rebel/han_solo', 'player_1_2', 47, 9),
  (10176, NULL, 'theme_park_rebel/han_solo', 'player_2_2', 0, 10),
  (10177, NULL, 'theme_park_rebel/han_solo', 'player_sorry_2', 0, 44),
  (10178, NULL, 'theme_park_rebel/han_solo', 'player_reset_2', 48, 49),
  (10179, NULL, 'theme_park_rebel/han_solo', 'player_1_3', 47, 16),
  (10180, NULL, 'theme_park_rebel/han_solo', 'player_2_3', 0, 17),
  (10181, NULL, 'theme_park_rebel/han_solo', 'player_3_3', 0, 18),
  (10182, NULL, 'theme_park_rebel/han_solo', 'player_1_3', 47, 16),
  (10183, NULL, 'theme_park_rebel/han_solo', 'player_2_3', 0, 17),
  (10184, NULL, 'theme_park_rebel/han_solo', 'player_sorry_3', 0, 45),
  (10185, NULL, 'theme_park_rebel/han_solo', 'player_reset_3', 48, 50),
  (10186, NULL, 'theme_park_rebel/han_solo', 'player_1_4', 47, 23),
  (10187, NULL, 'theme_park_rebel/han_solo', 'player_2_4', 0, 24),
  (10188, NULL, 'theme_park_rebel/han_solo', 'player_3_4', 0, 25),
  (10189, NULL, 'theme_park_rebel/han_solo', 'player_1_4', 47, 23),
  (10190, NULL, 'theme_park_rebel/han_solo', 'player_2_4', 0, 24),
  (10191, NULL, 'theme_park_rebel/han_solo', 'player_sorry_4', 0, 46),
  (10192, NULL, 'theme_park_rebel/han_solo', 'player_reset_4', 48, 51),
  (10193, NULL, 'theme_park_rebel/han_solo', 'player_1_5', 47, 30),
  (10194, NULL, 'theme_park_rebel/han_solo', 'player_2_5', 0, 31),
  (10195, NULL, 'theme_park_rebel/han_solo', 'player_3_5', 0, 32),
  (10196, NULL, 'theme_park_rebel/han_solo', 'player_1_5', 47, 30),
  (10197, NULL, 'theme_park_rebel/han_solo', 'player_2_5', 0, 31),
  (10198, NULL, 'theme_park_rebel/han_solo', 'player_sorry_5', 0, 47),
  (10199, NULL, 'theme_park_rebel/han_solo', 'player_reset_5', 48, 52),
  (10200, NULL, 'theme_park_rebel/han_solo', 'player_sorry_2', 0, 44),
  (10201, NULL, 'theme_park_rebel/han_solo', 'player_reset_2', 48, 49),
  (10202, NULL, 'theme_park_rebel/captain_ackbar', 'player_1_1', 47, 2),
  (10203, NULL, 'theme_park_rebel/captain_ackbar', 'player_2_1', 0, 3),
  (10204, NULL, 'theme_park_rebel/captain_ackbar', 'player_3_1', 0, 4),
  (10205, NULL, 'theme_park_rebel/captain_ackbar', 'player_1_1', 47, 2),
  (10206, NULL, 'theme_park_rebel/captain_ackbar', 'player_2_1', 0, 3),
  (10207, NULL, 'theme_park_rebel/captain_ackbar', 'player_sorry_1', 0, 43),
  (10208, NULL, 'theme_park_rebel/captain_ackbar', 'player_reset_1', 48, 48),
  (10209, NULL, 'theme_park_rebel/captain_ackbar', 'player_1_2', 47, 9),
  (10210, NULL, 'theme_park_rebel/captain_ackbar', 'player_2_2', 0, 10),
  (10211, NULL, 'theme_park_rebel/captain_ackbar', 'player_3_2', 0, 11),
  (10212, NULL, 'theme_park_rebel/captain_ackbar', 'player_1_2', 47, 9),
  (10213, NULL, 'theme_park_rebel/captain_ackbar', 'player_2_2', 0, 10),
  (10214, NULL, 'theme_park_rebel/captain_ackbar', 'player_sorry_2', 0, 44),
  (10215, NULL, 'theme_park_rebel/captain_ackbar', 'player_reset_2', 48, 49),
  (10216, NULL, 'theme_park_rebel/captain_ackbar', 'player_1_3', 47, 16),
  (10217, NULL, 'theme_park_rebel/captain_ackbar', 'player_2_3', 0, 17),
  (10218, NULL, 'theme_park_rebel/captain_ackbar', 'player_3_3', 0, 18),
  (10219, NULL, 'theme_park_rebel/captain_ackbar', 'player_1_3', 47, 16),
  (10220, NULL, 'theme_park_rebel/captain_ackbar', 'player_2_3', 0, 17),
  (10221, NULL, 'theme_park_rebel/captain_ackbar', 'player_sorry_3', 0, 45),
  (10222, NULL, 'theme_park_rebel/captain_ackbar', 'player_reset_3', 48, 50),
  (10223, NULL, 'theme_park_rebel/captain_ackbar', 'player_1_4', 47, 23),
  (10224, NULL, 'theme_park_rebel/captain_ackbar', 'player_2_4', 0, 24),
  (10225, NULL, 'theme_park_rebel/captain_ackbar', 'player_3_4', 0, 25),
  (10226, NULL, 'theme_park_rebel/captain_ackbar', 'player_1_4', 47, 23),
  (10227, NULL, 'theme_park_rebel/captain_ackbar', 'player_2_4', 0, 24),
  (10228, NULL, 'theme_park_rebel/captain_ackbar', 'player_sorry_4', 0, 46),
  (10229, NULL, 'theme_park_rebel/captain_ackbar', 'player_reset_4', 48, 51),
  (10230, NULL, 'theme_park_rebel/captain_ackbar', 'player_1_5', 47, 30),
  (10231, NULL, 'theme_park_rebel/captain_ackbar', 'player_2_5', 0, 31),
  (10232, NULL, 'theme_park_rebel/captain_ackbar', 'player_3_5', 0, 32),
  (10233, NULL, 'theme_park_rebel/captain_ackbar', 'player_1_5', 47, 30),
  (10234, NULL, 'theme_park_rebel/captain_ackbar', 'player_2_5', 0, 31),
  (10235, NULL, 'theme_park_rebel/captain_ackbar', 'player_sorry_5', 0, 47),
  (10236, NULL, 'theme_park_rebel/captain_ackbar', 'player_reset_5', 48, 52),
  (10237, NULL, 'theme_park_rebel/captain_ackbar', 'player_sorry_2', 0, 44),
  (10238, NULL, 'theme_park_rebel/captain_ackbar', 'player_reset_2', 48, 49),
  (10239, NULL, 'theme_park_rebel/mon_mothma', 'player_1_1', 47, 2),
  (10240, NULL, 'theme_park_rebel/mon_mothma', 'player_2_1', 0, 3),
  (10241, NULL, 'theme_park_rebel/mon_mothma', 'player_3_1', 0, 4),
  (10242, NULL, 'theme_park_rebel/mon_mothma', 'player_1_1', 47, 2),
  (10243, NULL, 'theme_park_rebel/mon_mothma', 'player_2_1', 0, 3),
  (10244, NULL, 'theme_park_rebel/mon_mothma', 'player_sorry_1', 0, 50),
  (10245, NULL, 'theme_park_rebel/mon_mothma', 'player_reset_1', 48, 56),
  (10246, NULL, 'theme_park_rebel/mon_mothma', 'player_1_2', 47, 9),
  (10247, NULL, 'theme_park_rebel/mon_mothma', 'player_2_2', 0, 10),
  (10248, NULL, 'theme_park_rebel/mon_mothma', 'player_3_2', 0, 11),
  (10249, NULL, 'theme_park_rebel/mon_mothma', 'player_1_2', 47, 9),
  (10250, NULL, 'theme_park_rebel/mon_mothma', 'player_2_2', 0, 10),
  (10251, NULL, 'theme_park_rebel/mon_mothma', 'player_sorry_2', 0, 51),
  (10252, NULL, 'theme_park_rebel/mon_mothma', 'player_reset_2', 48, 57),
  (10253, NULL, 'theme_park_rebel/mon_mothma', 'player_1_3', 47, 16),
  (10254, NULL, 'theme_park_rebel/mon_mothma', 'player_2_3', 0, 17),
  (10255, NULL, 'theme_park_rebel/mon_mothma', 'player_3_3', 0, 18),
  (10256, NULL, 'theme_park_rebel/mon_mothma', 'player_1_3', 47, 16),
  (10257, NULL, 'theme_park_rebel/mon_mothma', 'player_2_3', 0, 17),
  (10258, NULL, 'theme_park_rebel/mon_mothma', 'player_sorry_3', 0, 52),
  (10259, NULL, 'theme_park_rebel/mon_mothma', 'player_reset_3', 48, 58),
  (10260, NULL, 'theme_park_rebel/mon_mothma', 'player_1_4', 47, 23),
  (10261, NULL, 'theme_park_rebel/mon_mothma', 'player_2_4', 0, 24),
  (10262, NULL, 'theme_park_rebel/mon_mothma', 'player_3_4', 0, 25),
  (10263, NULL, 'theme_park_rebel/mon_mothma', 'player_1_4', 47, 23),
  (10264, NULL, 'theme_park_rebel/mon_mothma', 'player_2_4', 0, 24),
  (10265, NULL, 'theme_park_rebel/mon_mothma', 'player_sorry_4', 0, 53),
  (10266, NULL, 'theme_park_rebel/mon_mothma', 'player_reset_4', 48, 59),
  (10267, NULL, 'theme_park_rebel/mon_mothma', 'player_1_5', 47, 30),
  (10268, NULL, 'theme_park_rebel/mon_mothma', 'player_2_5', 0, 31),
  (10269, NULL, 'theme_park_rebel/mon_mothma', 'player_3_5', 0, 32),
  (10270, NULL, 'theme_park_rebel/mon_mothma', 'player_1_5', 47, 30),
  (10271, NULL, 'theme_park_rebel/mon_mothma', 'player_2_5', 0, 31),
  (10272, NULL, 'theme_park_rebel/mon_mothma', 'player_sorry_5', 0, 54),
  (10273, NULL, 'theme_park_rebel/mon_mothma', 'player_reset_5', 48, 60),
  (10274, NULL, 'theme_park_rebel/mon_mothma', 'player_1_6', 47, 37),
  (10275, NULL, 'theme_park_rebel/mon_mothma', 'player_2_6', 0, 38),
  (10276, NULL, 'theme_park_rebel/mon_mothma', 'player_3_6', 0, 39),
  (10277, NULL, 'theme_park_rebel/mon_mothma', 'player_1_6', 47, 37),
  (10278, NULL, 'theme_park_rebel/mon_mothma', 'player_2_6', 0, 38),
  (10279, NULL, 'theme_park_rebel/mon_mothma', 'player_sorry_6', 0, 55),
  (10280, NULL, 'theme_park_rebel/mon_mothma', 'player_reset_6', 48, 61),
  (10281, NULL, 'theme_park_rebel/mon_mothma', 'player_sorry_6', 0, 55),
  (10282, NULL, 'theme_park_rebel/mon_mothma', 'player_reset_6', 48, 61),
  (10283, NULL, 'theme_park_rebel/jan_dodonna', 'player_1_1', 47, 2),
  (10284, NULL, 'theme_park_rebel/jan_dodonna', 'player_2_1', 0, 3),
  (10285, NULL, 'theme_park_rebel/jan_dodonna', 'player_3_1', 0, 4),
  (10286, NULL, 'theme_park_rebel/jan_dodonna', 'player_1_1', 47, 2),
  (10287, NULL, 'theme_park_rebel/jan_dodonna', 'player_2_1', 0, 3),
  (10288, NULL, 'theme_park_rebel/jan_dodonna', 'player_sorry_1', 0, 43),
  (10289, NULL, 'theme_park_rebel/jan_dodonna', 'player_reset_1', 48, 48),
  (10290, NULL, 'theme_park_rebel/jan_dodonna', 'player_1_2', 47, 9),
  (10291, NULL, 'theme_park_rebel/jan_dodonna', 'player_2_2', 0, 10),
  (10292, NULL, 'theme_park_rebel/jan_dodonna', 'player_3_2', 0, 11),
  (10293, NULL, 'theme_park_rebel/jan_dodonna', 'player_1_2', 47, 9),
  (10294, NULL, 'theme_park_rebel/jan_dodonna', 'player_2_2', 0, 10),
  (10295, NULL, 'theme_park_rebel/jan_dodonna', 'player_sorry_2', 0, 44),
  (10296, NULL, 'theme_park_rebel/jan_dodonna', 'player_reset_2', 48, 49),
  (10297, NULL, 'theme_park_rebel/jan_dodonna', 'player_1_3', 47, 16),
  (10298, NULL, 'theme_park_rebel/jan_dodonna', 'player_2_3', 0, 17),
  (10299, NULL, 'theme_park_rebel/jan_dodonna', 'player_3_3', 0, 18),
  (10300, NULL, 'theme_park_rebel/jan_dodonna', 'player_1_3', 47, 16),
  (10301, NULL, 'theme_park_rebel/jan_dodonna', 'player_2_3', 0, 17),
  (10302, NULL, 'theme_park_rebel/jan_dodonna', 'player_sorry_3', 0, 45),
  (10303, NULL, 'theme_park_rebel/jan_dodonna', 'player_reset_3', 48, 50),
  (10304, NULL, 'theme_park_rebel/jan_dodonna', 'player_1_4', 47, 23),
  (10305, NULL, 'theme_park_rebel/jan_dodonna', 'player_2_4', 0, 24),
  (10306, NULL, 'theme_park_rebel/jan_dodonna', 'player_3_4', 0, 25),
  (10307, NULL, 'theme_park_rebel/jan_dodonna', 'player_1_4', 47, 23),
  (10308, NULL, 'theme_park_rebel/jan_dodonna', 'player_2_4', 0, 24),
  (10309, NULL, 'theme_park_rebel/jan_dodonna', 'player_sorry_4', 0, 46),
  (10310, NULL, 'theme_park_rebel/jan_dodonna', 'player_reset_4', 48, 51),
  (10311, NULL, 'theme_park_rebel/jan_dodonna', 'player_1_5', 47, 30),
  (10312, NULL, 'theme_park_rebel/jan_dodonna', 'player_2_5', 0, 31),
  (10313, NULL, 'theme_park_rebel/jan_dodonna', 'player_3_5', 0, 32),
  (10314, NULL, 'theme_park_rebel/jan_dodonna', 'player_1_5', 47, 30),
  (10315, NULL, 'theme_park_rebel/jan_dodonna', 'player_2_5', 0, 31),
  (10316, NULL, 'theme_park_rebel/jan_dodonna', 'player_sorry_5', 0, 47),
  (10317, NULL, 'theme_park_rebel/jan_dodonna', 'player_reset_5', 48, 52),
  (10318, NULL, 'theme_park_rebel/luke_skywalker', 'player_1_1', 47, 2),
  (10319, NULL, 'theme_park_rebel/luke_skywalker', 'player_2_1', 0, 3),
  (10320, NULL, 'theme_park_rebel/luke_skywalker', 'player_3_1', 0, 4),
  (10321, NULL, 'theme_park_rebel/luke_skywalker', 'player_1_1', 47, 2),
  (10322, NULL, 'theme_park_rebel/luke_skywalker', 'player_2_1', 0, 3),
  (10323, NULL, 'theme_park_rebel/luke_skywalker', 'player_sorry_1', 0, 43),
  (10324, NULL, 'theme_park_rebel/luke_skywalker', 'player_reset_1', 48, 48),
  (10325, NULL, 'theme_park_rebel/luke_skywalker', 'player_1_2', 47, 9),
  (10326, NULL, 'theme_park_rebel/luke_skywalker', 'player_2_2', 0, 10),
  (10327, NULL, 'theme_park_rebel/luke_skywalker', 'player_3_2', 0, 11),
  (10328, NULL, 'theme_park_rebel/luke_skywalker', 'player_1_2', 47, 9),
  (10329, NULL, 'theme_park_rebel/luke_skywalker', 'player_2_2', 0, 10),
  (10330, NULL, 'theme_park_rebel/luke_skywalker', 'player_sorry_2', 0, 44),
  (10331, NULL, 'theme_park_rebel/luke_skywalker', 'player_reset_2', 48, 49),
  (10332, NULL, 'theme_park_rebel/luke_skywalker', 'player_1_3', 47, 16),
  (10333, NULL, 'theme_park_rebel/luke_skywalker', 'player_2_3', 0, 17),
  (10334, NULL, 'theme_park_rebel/luke_skywalker', 'player_3_3', 0, 18),
  (10335, NULL, 'theme_park_rebel/luke_skywalker', 'player_1_3', 47, 16),
  (10336, NULL, 'theme_park_rebel/luke_skywalker', 'player_2_3', 0, 17),
  (10337, NULL, 'theme_park_rebel/luke_skywalker', 'player_sorry_3', 0, 45),
  (10338, NULL, 'theme_park_rebel/luke_skywalker', 'player_reset_3', 48, 50),
  (10339, NULL, 'theme_park_rebel/luke_skywalker', 'player_1_4', 47, 23),
  (10340, NULL, 'theme_park_rebel/luke_skywalker', 'player_2_4', 0, 24),
  (10341, NULL, 'theme_park_rebel/luke_skywalker', 'player_3_4', 0, 25),
  (10342, NULL, 'theme_park_rebel/luke_skywalker', 'player_1_4', 47, 23),
  (10343, NULL, 'theme_park_rebel/luke_skywalker', 'player_2_4', 0, 24),
  (10344, NULL, 'theme_park_rebel/luke_skywalker', 'player_sorry_4', 0, 46),
  (10345, NULL, 'theme_park_rebel/luke_skywalker', 'player_reset_4', 48, 51),
  (10346, NULL, 'theme_park_rebel/luke_skywalker', 'player_1_5', 47, 30),
  (10347, NULL, 'theme_park_rebel/luke_skywalker', 'player_2_5', 0, 31),
  (10348, NULL, 'theme_park_rebel/luke_skywalker', 'player_3_5', 0, 32),
  (10349, NULL, 'theme_park_rebel/luke_skywalker', 'player_1_5', 47, 30),
  (10350, NULL, 'theme_park_rebel/luke_skywalker', 'player_2_5', 0, 31),
  (10351, NULL, 'theme_park_rebel/luke_skywalker', 'player_sorry_5', 0, 47),
  (10352, NULL, 'theme_park_rebel/luke_skywalker', 'player_reset_5', 48, 52),
  (10353, NULL, 'theme_park_rebel/luke_skywalker', 'player_sorry_2', 0, 44),
  (10354, NULL, 'theme_park_rebel/luke_skywalker', 'player_reset_2', 48, 49),
  (10355, NULL, 'theme_park_rebel/luke_skywalker', 'player_sorry_4', 0, 46),
  (10356, NULL, 'theme_park_rebel/luke_skywalker', 'player_reset_4', 48, 51),
  (10357, NULL, 'conversation/theme_park_record_keeper_rebel', 's_9bc93d72', 0, 3),
  (10358, NULL, 'conversation/theme_park_record_keeper_rebel', 's_6e88ecc1', 0, 6),
  (10359, NULL, 'conversation/theme_park_record_keeper_rebel', 's_3cf75f2d', 0, 7),
  (10360, NULL, 'conversation/theme_park_record_keeper_rebel', 's_dc1c8663', 49, 4),
  (10361, NULL, 'conversation/theme_park_record_keeper_rebel', 's_93e226b7', 0, 6),
  (10362, NULL, 'conversation/theme_park_record_keeper_rebel', 's_9bc93d72', 0, 3),
  (10363, NULL, 'conversation/theme_park_record_keeper_rebel', 's_e3c4a3d5', 0, 9),
  (10364, NULL, 'conversation/theme_park_record_keeper_rebel', 's_a76f22bf', 0, 10),
  (10365, NULL, 'conversation/theme_park_record_keeper_rebel', 's_14693cf1', 0, 11),
  (10366, NULL, 'conversation/theme_park_record_keeper_rebel', 's_9bc93d72', 0, 3),
  (10367, NULL, 'conversation/theme_park_record_keeper_rebel', 's_6e88ecc1', 0, 6),
  (10368, NULL, 'conversation/theme_park_record_keeper_rebel', 's_9bc93d72', 0, 3),
  (10369, NULL, 'conversation/theme_park_record_keeper_rebel', 's_e3c4a3d5', 0, 9),
  (10370, NULL, 'conversation/theme_park_record_keeper_rebel', 's_9bc93d72', 0, 3),
  (10371, NULL, 'conversation/theme_park_record_keeper_rebel', 's_e3c4a3d5', 0, 9);

INSERT IGNORE INTO conversation_option_batches (id, option_id) VALUES
  (10001, 10001),
  (10001, 10002),
  (10001, 10003),
  (10002, 10004),
  (10002, 10005),
  (10003, 10006),
  (10003, 10007),
  (10004, 10008),
  (10004, 10009),
  (10004, 10010),
  (10005, 10011),
  (10005, 10012),
  (10006, 10013),
  (10006, 10014),
  (10007, 10015),
  (10007, 10016),
  (10007, 10017),
  (10008, 10018),
  (10008, 10019),
  (10009, 10020),
  (10009, 10021),
  (10010, 10022),
  (10010, 10023),
  (10010, 10024),
  (10011, 10025),
  (10011, 10026),
  (10012, 10027),
  (10012, 10028),
  (10013, 10029),
  (10013, 10030),
  (10013, 10031),
  (10014, 10032),
  (10014, 10033),
  (10015, 10034),
  (10015, 10035),
  (10016, 10036),
  (10016, 10037),
  (10016, 10038),
  (10017, 10039),
  (10017, 10040),
  (10018, 10041),
  (10018, 10042),
  (10019, 10043),
  (10019, 10044),
  (10019, 10045),
  (10020, 10046),
  (10020, 10047),
  (10021, 10048),
  (10021, 10049),
  (10022, 10050),
  (10022, 10051),
  (10022, 10052),
  (10023, 10053),
  (10023, 10054),
  (10024, 10055),
  (10024, 10056),
  (10025, 10057),
  (10025, 10058),
  (10026, 10059),
  (10026, 10060),
  (10027, 10061),
  (10027, 10062),
  (10027, 10063),
  (10028, 10064),
  (10028, 10065),
  (10029, 10066),
  (10029, 10067),
  (10030, 10068),
  (10030, 10069),
  (10030, 10070),
  (10031, 10071),
  (10031, 10072),
  (10032, 10073),
  (10032, 10074),
  (10033, 10075),
  (10033, 10076),
  (10033, 10077),
  (10034, 10078),
  (10034, 10079),
  (10035, 10080),
  (10035, 10081),
  (10036, 10082),
  (10036, 10083),
  (10036, 10084),
  (10037, 10085),
  (10037, 10086),
  (10038, 10087),
  (10038, 10088),
  (10039, 10089),
  (10039, 10090),
  (10039, 10091),
  (10040, 10092),
  (10040, 10093),
  (10041, 10094),
  (10041, 10095),
  (10042, 10096),
  (10042, 10097),
  (10043, 10098),
  (10043, 10099),
  (10044, 10100),
  (10044, 10101),
  (10044, 10102),
  (10045, 10103),
  (10045, 10104),
  (10046, 10105),
  (10046, 10106),
  (10047, 10107),
  (10047, 10108),
  (10047, 10109),
  (10048, 10110),
  (10048, 10111),
  (10049, 10112),
  (10049, 10113),
  (10050, 10114),
  (10050, 10115),
  (10050, 10116),
  (10051, 10117),
  (10051, 10118),
  (10052, 10119),
  (10052, 10120),
  (10053, 10121),
  (10053, 10122),
  (10053, 10123),
  (10054, 10124),
  (10054, 10125),
  (10055, 10126),
  (10055, 10127),
  (10056, 10128),
  (10056, 10129),
  (10056, 10130),
  (10057, 10131),
  (10057, 10132),
  (10058, 10133),
  (10058, 10134),
  (10059, 10135),
  (10059, 10136),
  (10059, 10137),
  (10060, 10138),
  (10060, 10139),
  (10061, 10140),
  (10061, 10141),
  (10062, 10142),
  (10062, 10143),
  (10062, 10144),
  (10063, 10145),
  (10063, 10146),
  (10064, 10147),
  (10064, 10148),
  (10065, 10149),
  (10065, 10150),
  (10065, 10151),
  (10066, 10152),
  (10066, 10153),
  (10067, 10154),
  (10067, 10155),
  (10068, 10156),
  (10068, 10157),
  (10068, 10158),
  (10069, 10159),
  (10069, 10160),
  (10070, 10161),
  (10070, 10162),
  (10071, 10163),
  (10071, 10164),
  (10072, 10165),
  (10072, 10166),
  (10072, 10167),
  (10073, 10168),
  (10073, 10169),
  (10074, 10170),
  (10074, 10171),
  (10075, 10172),
  (10075, 10173),
  (10075, 10174),
  (10076, 10175),
  (10076, 10176),
  (10077, 10177),
  (10077, 10178),
  (10078, 10179),
  (10078, 10180),
  (10078, 10181),
  (10079, 10182),
  (10079, 10183),
  (10080, 10184),
  (10080, 10185),
  (10081, 10186),
  (10081, 10187),
  (10081, 10188),
  (10082, 10189),
  (10082, 10190),
  (10083, 10191),
  (10083, 10192),
  (10084, 10193),
  (10084, 10194),
  (10084, 10195),
  (10085, 10196),
  (10085, 10197),
  (10086, 10198),
  (10086, 10199),
  (10087, 10200),
  (10087, 10201),
  (10088, 10202),
  (10088, 10203),
  (10088, 10204),
  (10089, 10205),
  (10089, 10206),
  (10090, 10207),
  (10090, 10208),
  (10091, 10209),
  (10091, 10210),
  (10091, 10211),
  (10092, 10212),
  (10092, 10213),
  (10093, 10214),
  (10093, 10215),
  (10094, 10216),
  (10094, 10217),
  (10094, 10218),
  (10095, 10219),
  (10095, 10220),
  (10096, 10221),
  (10096, 10222),
  (10097, 10223),
  (10097, 10224),
  (10097, 10225),
  (10098, 10226),
  (10098, 10227),
  (10099, 10228),
  (10099, 10229),
  (10100, 10230),
  (10100, 10231),
  (10100, 10232),
  (10101, 10233),
  (10101, 10234),
  (10102, 10235),
  (10102, 10236),
  (10103, 10237),
  (10103, 10238),
  (10104, 10239),
  (10104, 10240),
  (10104, 10241),
  (10105, 10242),
  (10105, 10243),
  (10106, 10244),
  (10106, 10245),
  (10107, 10246),
  (10107, 10247),
  (10107, 10248),
  (10108, 10249),
  (10108, 10250),
  (10109, 10251),
  (10109, 10252),
  (10110, 10253),
  (10110, 10254),
  (10110, 10255),
  (10111, 10256),
  (10111, 10257),
  (10112, 10258),
  (10112, 10259),
  (10113, 10260),
  (10113, 10261),
  (10113, 10262),
  (10114, 10263),
  (10114, 10264),
  (10115, 10265),
  (10115, 10266),
  (10116, 10267),
  (10116, 10268),
  (10116, 10269),
  (10117, 10270),
  (10117, 10271),
  (10118, 10272),
  (10118, 10273),
  (10119, 10274),
  (10119, 10275),
  (10119, 10276),
  (10120, 10277),
  (10120, 10278),
  (10121, 10279),
  (10121, 10280),
  (10122, 10281),
  (10122, 10282),
  (10123, 10283),
  (10123, 10284),
  (10123, 10285),
  (10124, 10286),
  (10124, 10287),
  (10125, 10288),
  (10125, 10289),
  (10126, 10290),
  (10126, 10291),
  (10126, 10292),
  (10127, 10293),
  (10127, 10294),
  (10128, 10295),
  (10128, 10296),
  (10129, 10297),
  (10129, 10298),
  (10129, 10299),
  (10130, 10300),
  (10130, 10301),
  (10131, 10302),
  (10131, 10303),
  (10132, 10304),
  (10132, 10305),
  (10132, 10306),
  (10133, 10307),
  (10133, 10308),
  (10134, 10309),
  (10134, 10310),
  (10135, 10311),
  (10135, 10312),
  (10135, 10313),
  (10136, 10314),
  (10136, 10315),
  (10137, 10316),
  (10137, 10317),
  (10138, 10318),
  (10138, 10319),
  (10138, 10320),
  (10139, 10321),
  (10139, 10322),
  (10140, 10323),
  (10140, 10324),
  (10141, 10325),
  (10141, 10326),
  (10141, 10327),
  (10142, 10328),
  (10142, 10329),
  (10143, 10330),
  (10143, 10331),
  (10144, 10332),
  (10144, 10333),
  (10144, 10334),
  (10145, 10335),
  (10145, 10336),
  (10146, 10337),
  (10146, 10338),
  (10147, 10339),
  (10147, 10340),
  (10147, 10341),
  (10148, 10342),
  (10148, 10343),
  (10149, 10344),
  (10149, 10345),
  (10150, 10346),
  (10150, 10347),
  (10150, 10348),
  (10151, 10349),
  (10151, 10350),
  (10152, 10351),
  (10152, 10352),
  (10153, 10353),
  (10153, 10354),
  (10154, 10355),
  (10154, 10356),
  (10155, 10357),
  (10155, 10358),
  (10155, 10359),
  (10156, 10360),
  (10156, 10361),
  (10157, 10362),
  (10157, 10363),
  (10157, 10364),
  (10157, 10365),
  (10158, 10366),
  (10158, 10367),
  (10159, 10368),
  (10159, 10369),
  (10160, 10370),
  (10160, 10371);

INSERT IGNORE INTO conversation_pages (conversation_id, page, customText, stfFile, stfVariable, option_batch, animation) VALUES
  (302, 1, '', 'theme_park_rebel/c3po', 'npc_1_1', 10001, 0),
  (302, 2, '', 'theme_park_rebel/c3po', 'npc_2_1', 0, 0),
  (302, 3, '', 'theme_park_rebel/c3po', 'npc_3_1', 0, 0),
  (302, 4, '', 'theme_park_rebel/c3po', 'npc_4_1', 10002, 0),
  (302, 5, '', 'theme_park_rebel/c3po', 'npc_work_1', 10003, 0),
  (302, 6, '', 'theme_park_rebel/c3po', 'npc_failure_1', 0, 0),
  (302, 7, '', 'theme_park_rebel/c3po', 'npc_reward_1', 0, 0),
  (302, 8, '', 'theme_park_rebel/c3po', 'npc_1_2', 10004, 0),
  (302, 9, '', 'theme_park_rebel/c3po', 'npc_2_2', 0, 0),
  (302, 10, '', 'theme_park_rebel/c3po', 'npc_3_2', 0, 0),
  (302, 11, '', 'theme_park_rebel/c3po', 'npc_4_2', 10005, 0),
  (302, 12, '', 'theme_park_rebel/c3po', 'npc_work_2', 10006, 0),
  (302, 13, '', 'theme_park_rebel/c3po', 'npc_failure_2', 0, 0),
  (302, 14, '', 'theme_park_rebel/c3po', 'npc_reward_2', 0, 0),
  (302, 15, '', 'theme_park_rebel/c3po', 'npc_1_3', 10007, 0),
  (302, 16, '', 'theme_park_rebel/c3po', 'npc_2_3', 0, 0),
  (302, 17, '', 'theme_park_rebel/c3po', 'npc_3_3', 0, 0),
  (302, 18, '', 'theme_park_rebel/c3po', 'npc_4_3', 10008, 0),
  (302, 19, '', 'theme_park_rebel/c3po', 'npc_work_3', 10009, 0),
  (302, 20, '', 'theme_park_rebel/c3po', 'npc_failure_3', 0, 0),
  (302, 21, '', 'theme_park_rebel/c3po', 'npc_reward_3', 0, 0),
  (302, 22, '', 'theme_park_rebel/c3po', 'npc_1_4', 10010, 0),
  (302, 23, '', 'theme_park_rebel/c3po', 'npc_2_4', 0, 0),
  (302, 24, '', 'theme_park_rebel/c3po', 'npc_3_4', 0, 0),
  (302, 25, '', 'theme_park_rebel/c3po', 'npc_4_4', 10011, 0),
  (302, 26, '', 'theme_park_rebel/c3po', 'npc_work_4', 10012, 0),
  (302, 27, '', 'theme_park_rebel/c3po', 'npc_failure_4', 0, 0),
  (302, 28, '', 'theme_park_rebel/c3po', 'npc_reward_4', 0, 0),
  (302, 29, '', 'theme_park_rebel/c3po', 'notyet', 0, 0),
  (302, 30, '', 'theme_park_rebel/c3po', 'next', 0, 0),
  (302, 31, '', 'theme_park/messages', 'no_faction', 0, 0),
  (302, 32, '', 'theme_park_rebel/c3po', 'npc_backtowork_1', 0, 0),
  (302, 33, '', 'theme_park_rebel/c3po', 'npc_reset_1', 0, 0),
  (302, 34, '', 'theme_park_rebel/c3po', 'npc_work_1', 0, 0),
  (302, 35, '', 'theme_park/messages', 'no_faction', 0, 0),
  (302, 36, '', 'theme_park_rebel/c3po', 'npc_backtowork_1', 0, 0),
  (302, 37, '', 'theme_park_rebel/c3po', 'npc_backtowork_2', 0, 0),
  (302, 38, '', 'theme_park_rebel/c3po', 'npc_backtowork_3', 0, 0),
  (302, 39, '', 'theme_park_rebel/c3po', 'npc_backtowork_4', 0, 0),
  (302, 40, '', 'theme_park_rebel/c3po', 'npc_reset_1', 0, 0),
  (302, 41, '', 'theme_park_rebel/c3po', 'npc_reset_2', 0, 0),
  (302, 42, '', 'theme_park_rebel/c3po', 'npc_reset_3', 0, 0),
  (302, 43, '', 'theme_park_rebel/c3po', 'npc_reset_4', 0, 0),
  (303, 1, '', 'theme_park_rebel/qualdo_herm', 'npc_1_1', 10013, 0),
  (303, 2, '', 'theme_park_rebel/qualdo_herm', 'npc_2_1', 0, 0),
  (303, 3, '', 'theme_park_rebel/qualdo_herm', 'npc_3_1', 0, 0),
  (303, 4, '', 'theme_park_rebel/qualdo_herm', 'npc_4_1', 10014, 0),
  (303, 5, '', 'theme_park_rebel/qualdo_herm', 'npc_work_1', 10015, 0),
  (303, 6, '', 'theme_park_rebel/qualdo_herm', 'npc_failure_1', 0, 0),
  (303, 7, '', 'theme_park_rebel/qualdo_herm', 'npc_reward_1', 0, 0),
  (303, 8, '', 'theme_park_rebel/qualdo_herm', 'npc_1_2', 10016, 0),
  (303, 9, '', 'theme_park_rebel/qualdo_herm', 'npc_2_2', 0, 0),
  (303, 10, '', 'theme_park_rebel/qualdo_herm', 'npc_3_2', 0, 0),
  (303, 11, '', 'theme_park_rebel/qualdo_herm', 'npc_4_2', 10017, 0),
  (303, 12, '', 'theme_park_rebel/qualdo_herm', 'npc_work_2', 10018, 0),
  (303, 13, '', 'theme_park_rebel/qualdo_herm', 'npc_failure_2', 0, 0),
  (303, 14, '', 'theme_park_rebel/qualdo_herm', 'npc_reward_2', 0, 0),
  (303, 15, '', 'theme_park_rebel/qualdo_herm', 'npc_1_3', 10019, 0),
  (303, 16, '', 'theme_park_rebel/qualdo_herm', 'npc_2_3', 0, 0),
  (303, 17, '', 'theme_park_rebel/qualdo_herm', 'npc_3_3', 0, 0),
  (303, 18, '', 'theme_park_rebel/qualdo_herm', 'npc_4_3', 10020, 0),
  (303, 19, '', 'theme_park_rebel/qualdo_herm', 'npc_work_3', 10021, 0),
  (303, 20, '', 'theme_park_rebel/qualdo_herm', 'npc_failure_3', 0, 0),
  (303, 21, '', 'theme_park_rebel/qualdo_herm', 'npc_reward_3', 0, 0),
  (303, 22, '', 'theme_park_rebel/qualdo_herm', 'npc_1_4', 10022, 0),
  (303, 23, '', 'theme_park_rebel/qualdo_herm', 'npc_2_4', 0, 0),
  (303, 24, '', 'theme_park_rebel/qualdo_herm', 'npc_3_4', 0, 0),
  (303, 25, '', 'theme_park_rebel/qualdo_herm', 'npc_4_4', 10023, 0),
  (303, 26, '', 'theme_park_rebel/qualdo_herm', 'npc_work_4', 10024, 0),
  (303, 27, '', 'theme_park_rebel/qualdo_herm', 'npc_failure_4', 0, 0),
  (303, 28, '', 'theme_park_rebel/qualdo_herm', 'npc_reward_4', 0, 0),
  (303, 29, '', 'theme_park_rebel/qualdo_herm', 'notyet', 0, 0),
  (303, 30, '', 'theme_park_rebel/qualdo_herm', 'next', 0, 0),
  (303, 31, '', 'theme_park/messages', 'no_faction', 0, 0),
  (303, 32, '', 'theme_park_rebel/qualdo_herm', 'npc_backtowork_1', 0, 0),
  (303, 33, '', 'theme_park_rebel/qualdo_herm', 'npc_reset_1', 0, 0),
  (303, 34, '', 'theme_park_rebel/qualdo_herm', 'npc_work_1', 0, 0),
  (303, 35, '', 'theme_park/messages', 'no_faction', 0, 0),
  (303, 36, '', 'theme_park_rebel/qualdo_herm', 'npc_backtowork_1', 0, 0),
  (303, 37, '', 'theme_park_rebel/qualdo_herm', 'npc_backtowork_2', 0, 0),
  (303, 38, '', 'theme_park_rebel/qualdo_herm', 'npc_backtowork_3', 0, 0),
  (303, 39, '', 'theme_park_rebel/qualdo_herm', 'npc_backtowork_4', 0, 0),
  (303, 40, '', 'theme_park_rebel/qualdo_herm', 'npc_reset_1', 0, 0),
  (303, 41, '', 'theme_park_rebel/qualdo_herm', 'npc_reset_2', 0, 0),
  (303, 42, '', 'theme_park_rebel/qualdo_herm', 'npc_reset_3', 0, 0),
  (303, 43, '', 'theme_park_rebel/qualdo_herm', 'npc_reset_4', 0, 0),
  (303, 44, '', 'theme_park_rebel/qualdo_herm', 'gotowork', 10025, 0),
  (303, 45, '', 'theme_park_rebel/qualdo_herm', 'gotowork', 10026, 0),
  (304, 1, '', 'theme_park_rebel/wedge_antilles', 'npc_1_1', 10027, 0),
  (304, 2, '', 'theme_park_rebel/wedge_antilles', 'npc_2_1', 0, 0),
  (304, 3, '', 'theme_park_rebel/wedge_antilles', 'npc_3_1', 0, 0),
  (304, 4, '', 'theme_park_rebel/wedge_antilles', 'npc_4_1', 10028, 0),
  (304, 5, '', 'theme_park_rebel/wedge_antilles', 'npc_work_1', 10029, 0),
  (304, 6, '', 'theme_park_rebel/wedge_antilles', 'npc_failure_1', 0, 0),
  (304, 7, '', 'theme_park_rebel/wedge_antilles', 'npc_reward_1', 0, 0),
  (304, 8, '', 'theme_park_rebel/wedge_antilles', 'npc_1_2', 10030, 0),
  (304, 9, '', 'theme_park_rebel/wedge_antilles', 'npc_2_2', 0, 0),
  (304, 10, '', 'theme_park_rebel/wedge_antilles', 'npc_3_2', 0, 0),
  (304, 11, '', 'theme_park_rebel/wedge_antilles', 'npc_4_2', 10031, 0),
  (304, 12, '', 'theme_park_rebel/wedge_antilles', 'npc_work_2', 10032, 0),
  (304, 13, '', 'theme_park_rebel/wedge_antilles', 'npc_failure_2', 0, 0),
  (304, 14, '', 'theme_park_rebel/wedge_antilles', 'npc_reward_2', 0, 0),
  (304, 15, '', 'theme_park_rebel/wedge_antilles', 'npc_1_3', 10033, 0),
  (304, 16, '', 'theme_park_rebel/wedge_antilles', 'npc_2_3', 0, 0),
  (304, 17, '', 'theme_park_rebel/wedge_antilles', 'npc_3_3', 0, 0),
  (304, 18, '', 'theme_park_rebel/wedge_antilles', 'npc_4_3', 10034, 0),
  (304, 19, '', 'theme_park_rebel/wedge_antilles', 'npc_work_3', 10035, 0),
  (304, 20, '', 'theme_park_rebel/wedge_antilles', 'npc_failure_3', 0, 0),
  (304, 21, '', 'theme_park_rebel/wedge_antilles', 'npc_reward_3', 0, 0),
  (304, 22, '', 'theme_park_rebel/wedge_antilles', 'npc_1_4', 10036, 0),
  (304, 23, '', 'theme_park_rebel/wedge_antilles', 'npc_2_4', 0, 0),
  (304, 24, '', 'theme_park_rebel/wedge_antilles', 'npc_3_4', 0, 0),
  (304, 25, '', 'theme_park_rebel/wedge_antilles', 'npc_4_4', 10037, 0),
  (304, 26, '', 'theme_park_rebel/wedge_antilles', 'npc_work_4', 10038, 0),
  (304, 27, '', 'theme_park_rebel/wedge_antilles', 'npc_failure_4', 0, 0),
  (304, 28, '', 'theme_park_rebel/wedge_antilles', 'npc_reward_4', 0, 0),
  (304, 29, '', 'theme_park_rebel/wedge_antilles', 'npc_1_5', 10039, 0),
  (304, 30, '', 'theme_park_rebel/wedge_antilles', 'npc_2_5', 0, 0),
  (304, 31, '', 'theme_park_rebel/wedge_antilles', 'npc_3_5', 0, 0),
  (304, 32, '', 'theme_park_rebel/wedge_antilles', 'npc_4_5', 10040, 0),
  (304, 33, '', 'theme_park_rebel/wedge_antilles', 'npc_work_5', 10041, 0),
  (304, 34, '', 'theme_park_rebel/wedge_antilles', 'npc_failure_5', 0, 0),
  (304, 35, '', 'theme_park_rebel/wedge_antilles', 'npc_reward_5', 0, 0),
  (304, 36, '', 'theme_park_rebel/wedge_antilles', 'notyet', 0, 0),
  (304, 37, '', 'theme_park_rebel/wedge_antilles', 'next', 0, 0),
  (304, 38, '', 'theme_park/messages', 'no_faction', 0, 0),
  (304, 39, '', 'theme_park_rebel/wedge_antilles', 'npc_backtowork_1', 0, 0),
  (304, 40, '', 'theme_park_rebel/wedge_antilles', 'npc_reset_1', 0, 0),
  (304, 41, '', 'theme_park_rebel/wedge_antilles', 'npc_work_1', 0, 0),
  (304, 42, '', 'theme_park/messages', 'no_faction', 0, 0),
  (304, 43, '', 'theme_park_rebel/wedge_antilles', 'npc_backtowork_1', 0, 0),
  (304, 44, '', 'theme_park_rebel/wedge_antilles', 'npc_backtowork_2', 0, 0),
  (304, 45, '', 'theme_park_rebel/wedge_antilles', 'npc_backtowork_3', 0, 0),
  (304, 46, '', 'theme_park_rebel/wedge_antilles', 'npc_backtowork_4', 0, 0),
  (304, 47, '', 'theme_park_rebel/wedge_antilles', 'npc_backtowork_5', 0, 0),
  (304, 48, '', 'theme_park_rebel/wedge_antilles', 'npc_reset_1', 0, 0),
  (304, 49, '', 'theme_park_rebel/wedge_antilles', 'npc_reset_2', 0, 0),
  (304, 50, '', 'theme_park_rebel/wedge_antilles', 'npc_reset_3', 0, 0),
  (304, 51, '', 'theme_park_rebel/wedge_antilles', 'npc_reset_4', 0, 0),
  (304, 52, '', 'theme_park_rebel/wedge_antilles', 'npc_reset_5', 0, 0),
  (304, 53, '', 'theme_park_rebel/wedge_antilles', 'gotowork', 10042, 0),
  (304, 54, '', 'theme_park_rebel/wedge_antilles', 'gotowork', 10043, 0),
  (305, 1, '', 'theme_park_rebel/princess_leia', 'npc_1_1', 10044, 0),
  (305, 2, '', 'theme_park_rebel/princess_leia', 'npc_2_1', 0, 0),
  (305, 3, '', 'theme_park_rebel/princess_leia', 'npc_3_1', 0, 0),
  (305, 4, '', 'theme_park_rebel/princess_leia', 'npc_4_1', 10045, 0),
  (305, 5, '', 'theme_park_rebel/princess_leia', 'npc_work_1', 10046, 0),
  (305, 6, '', 'theme_park_rebel/princess_leia', 'npc_failure_1', 0, 0),
  (305, 7, '', 'theme_park_rebel/princess_leia', 'npc_reward_1', 0, 0),
  (305, 8, '', 'theme_park_rebel/princess_leia', 'npc_1_2', 10047, 0),
  (305, 9, '', 'theme_park_rebel/princess_leia', 'npc_2_2', 0, 0),
  (305, 10, '', 'theme_park_rebel/princess_leia', 'npc_3_2', 0, 0),
  (305, 11, '', 'theme_park_rebel/princess_leia', 'npc_4_2', 10048, 0),
  (305, 12, '', 'theme_park_rebel/princess_leia', 'npc_work_2', 10049, 0),
  (305, 13, '', 'theme_park_rebel/princess_leia', 'npc_failure_2', 0, 0),
  (305, 14, '', 'theme_park_rebel/princess_leia', 'npc_reward_2', 0, 0),
  (305, 15, '', 'theme_park_rebel/princess_leia', 'npc_1_3', 10050, 0),
  (305, 16, '', 'theme_park_rebel/princess_leia', 'npc_2_3', 0, 0),
  (305, 17, '', 'theme_park_rebel/princess_leia', 'npc_3_3', 0, 0),
  (305, 18, '', 'theme_park_rebel/princess_leia', 'npc_4_3', 10051, 0),
  (305, 19, '', 'theme_park_rebel/princess_leia', 'npc_work_3', 10052, 0),
  (305, 20, '', 'theme_park_rebel/princess_leia', 'npc_failure_3', 0, 0),
  (305, 21, '', 'theme_park_rebel/princess_leia', 'npc_reward_3', 0, 0),
  (305, 22, '', 'theme_park_rebel/princess_leia', 'npc_1_4', 10053, 0),
  (305, 23, '', 'theme_park_rebel/princess_leia', 'npc_2_4', 0, 0),
  (305, 24, '', 'theme_park_rebel/princess_leia', 'npc_3_4', 0, 0),
  (305, 25, '', 'theme_park_rebel/princess_leia', 'npc_4_4', 10054, 0),
  (305, 26, '', 'theme_park_rebel/princess_leia', 'npc_work_4', 10055, 0),
  (305, 27, '', 'theme_park_rebel/princess_leia', 'npc_failure_4', 0, 0),
  (305, 28, '', 'theme_park_rebel/princess_leia', 'npc_reward_4', 0, 0),
  (305, 29, '', 'theme_park_rebel/princess_leia', 'npc_1_5', 10056, 0),
  (305, 30, '', 'theme_park_rebel/princess_leia', 'npc_2_5', 0, 0),
  (305, 31, '', 'theme_park_rebel/princess_leia', 'npc_3_5', 0, 0),
  (305, 32, '', 'theme_park_rebel/princess_leia', 'npc_4_5', 10057, 0),
  (305, 33, '', 'theme_park_rebel/princess_leia', 'npc_work_5', 10058, 0),
  (305, 34, '', 'theme_park_rebel/princess_leia', 'npc_failure_5', 0, 0),
  (305, 35, '', 'theme_park_rebel/princess_leia', 'npc_reward_5', 0, 0),
  (305, 36, '', 'theme_park_rebel/princess_leia', 'notyet', 0, 0),
  (305, 37, '', 'theme_park_rebel/princess_leia', 'next', 0, 0),
  (305, 38, '', 'theme_park/messages', 'no_faction', 0, 0),
  (305, 39, '', 'theme_park_rebel/princess_leia', 'npc_backtowork_1', 0, 0),
  (305, 40, '', 'theme_park_rebel/princess_leia', 'npc_reset_1', 0, 0),
  (305, 41, '', 'theme_park_rebel/princess_leia', 'npc_work_1', 0, 0),
  (305, 42, '', 'theme_park/messages', 'no_faction', 0, 0),
  (305, 43, '', 'theme_park_rebel/princess_leia', 'npc_backtowork_1', 0, 0),
  (305, 44, '', 'theme_park_rebel/princess_leia', 'npc_backtowork_2', 0, 0),
  (305, 45, '', 'theme_park_rebel/princess_leia', 'npc_backtowork_3', 0, 0),
  (305, 46, '', 'theme_park_rebel/princess_leia', 'npc_backtowork_4', 0, 0),
  (305, 47, '', 'theme_park_rebel/princess_leia', 'npc_backtowork_5', 0, 0),
  (305, 48, '', 'theme_park_rebel/princess_leia', 'npc_reset_1', 0, 0),
  (305, 49, '', 'theme_park_rebel/princess_leia', 'npc_reset_2', 0, 0),
  (305, 50, '', 'theme_park_rebel/princess_leia', 'npc_reset_3', 0, 0),
  (305, 51, '', 'theme_park_rebel/princess_leia', 'npc_reset_4', 0, 0),
  (305, 52, '', 'theme_park_rebel/princess_leia', 'npc_reset_5', 0, 0),
  (306, 1, '', 'theme_park_rebel/nien_nunb', 'npc_1_1', 10059, 0),
  (306, 2, '', 'theme_park_rebel/nien_nunb', 'npc_2_1', 0, 0),
  (306, 3, '', 'theme_park_rebel/nien_nunb', 'npc_3_1', 0, 0),
  (306, 4, '', 'theme_park_rebel/nien_nunb', 'npc_4_1', 10060, 0),
  (306, 5, '', 'theme_park_rebel/nien_nunb', 'npc_work_1', 10061, 0),
  (306, 6, '', 'theme_park_rebel/nien_nunb', 'npc_failure_1', 0, 0),
  (306, 7, '', 'theme_park_rebel/nien_nunb', 'npc_reward_1', 0, 0),
  (306, 8, '', 'theme_park_rebel/nien_nunb', 'npc_1_2', 10062, 0),
  (306, 9, '', 'theme_park_rebel/nien_nunb', 'npc_2_2', 0, 0),
  (306, 10, '', 'theme_park_rebel/nien_nunb', 'npc_3_2', 0, 0),
  (306, 11, '', 'theme_park_rebel/nien_nunb', 'npc_4_2', 10063, 0),
  (306, 12, '', 'theme_park_rebel/nien_nunb', 'npc_work_2', 10064, 0),
  (306, 13, '', 'theme_park_rebel/nien_nunb', 'npc_failure_2', 0, 0),
  (306, 14, '', 'theme_park_rebel/nien_nunb', 'npc_reward_2', 0, 0),
  (306, 15, '', 'theme_park_rebel/nien_nunb', 'npc_1_3', 10065, 0),
  (306, 16, '', 'theme_park_rebel/nien_nunb', 'npc_2_3', 0, 0),
  (306, 17, '', 'theme_park_rebel/nien_nunb', 'npc_3_3', 0, 0),
  (306, 18, '', 'theme_park_rebel/nien_nunb', 'npc_4_3', 10066, 0),
  (306, 19, '', 'theme_park_rebel/nien_nunb', 'npc_work_3', 10067, 0),
  (306, 20, '', 'theme_park_rebel/nien_nunb', 'npc_failure_3', 0, 0),
  (306, 21, '', 'theme_park_rebel/nien_nunb', 'npc_reward_3', 0, 0),
  (306, 22, '', 'theme_park_rebel/nien_nunb', 'npc_1_4', 10068, 0),
  (306, 23, '', 'theme_park_rebel/nien_nunb', 'npc_2_4', 0, 0),
  (306, 24, '', 'theme_park_rebel/nien_nunb', 'npc_3_4', 0, 0),
  (306, 25, '', 'theme_park_rebel/nien_nunb', 'npc_4_4', 10069, 0),
  (306, 26, '', 'theme_park_rebel/nien_nunb', 'npc_work_4', 10070, 0),
  (306, 27, '', 'theme_park_rebel/nien_nunb', 'npc_failure_4', 0, 0),
  (306, 28, '', 'theme_park_rebel/nien_nunb', 'npc_reward_4', 0, 0),
  (306, 29, '', 'theme_park_rebel/nien_nunb', 'notyet', 0, 0),
  (306, 30, '', 'theme_park_rebel/nien_nunb', 'next', 0, 0),
  (306, 31, '', 'theme_park/messages', 'no_faction', 0, 0),
  (306, 32, '', 'theme_park_rebel/nien_nunb', 'npc_backtowork_1', 0, 0),
  (306, 33, '', 'theme_park_rebel/nien_nunb', 'npc_reset_1', 0, 0),
  (306, 34, '', 'theme_park_rebel/nien_nunb', 'npc_work_1', 0, 0),
  (306, 35, '', 'theme_park/messages', 'no_faction', 0, 0),
  (306, 36, '', 'theme_park_rebel/nien_nunb', 'npc_backtowork_1', 0, 0),
  (306, 37, '', 'theme_park_rebel/nien_nunb', 'npc_backtowork_2', 0, 0),
  (306, 38, '', 'theme_park_rebel/nien_nunb', 'npc_backtowork_3', 0, 0),
  (306, 39, '', 'theme_park_rebel/nien_nunb', 'npc_backtowork_4', 0, 0),
  (306, 40, '', 'theme_park_rebel/nien_nunb', 'npc_reset_1', 0, 0),
  (306, 41, '', 'theme_park_rebel/nien_nunb', 'npc_reset_2', 0, 0),
  (306, 42, '', 'theme_park_rebel/nien_nunb', 'npc_reset_3', 0, 0),
  (306, 43, '', 'theme_park_rebel/nien_nunb', 'npc_reset_4', 0, 0),
  (306, 44, '', 'theme_park_rebel/nien_nunb', 'notit_4', 10071, 0),
  (307, 1, '', 'theme_park_rebel/han_solo', 'npc_1_1', 10072, 0),
  (307, 2, '', 'theme_park_rebel/han_solo', 'npc_2_1', 0, 0),
  (307, 3, '', 'theme_park_rebel/han_solo', 'npc_3_1', 0, 0),
  (307, 4, '', 'theme_park_rebel/han_solo', 'npc_4_1', 10073, 0),
  (307, 5, '', 'theme_park_rebel/han_solo', 'npc_work_1', 10074, 0),
  (307, 6, '', 'theme_park_rebel/han_solo', 'npc_failure_1', 0, 0),
  (307, 7, '', 'theme_park_rebel/han_solo', 'npc_reward_1', 0, 0),
  (307, 8, '', 'theme_park_rebel/han_solo', 'npc_1_2', 10075, 0),
  (307, 9, '', 'theme_park_rebel/han_solo', 'npc_2_2', 0, 0),
  (307, 10, '', 'theme_park_rebel/han_solo', 'npc_3_2', 0, 0),
  (307, 11, '', 'theme_park_rebel/han_solo', 'npc_4_2', 10076, 0),
  (307, 12, '', 'theme_park_rebel/han_solo', 'npc_work_2', 10077, 0),
  (307, 13, '', 'theme_park_rebel/han_solo', 'npc_failure_2', 0, 0),
  (307, 14, '', 'theme_park_rebel/han_solo', 'npc_reward_2', 0, 0),
  (307, 15, '', 'theme_park_rebel/han_solo', 'npc_1_3', 10078, 0),
  (307, 16, '', 'theme_park_rebel/han_solo', 'npc_2_3', 0, 0),
  (307, 17, '', 'theme_park_rebel/han_solo', 'npc_3_3', 0, 0),
  (307, 18, '', 'theme_park_rebel/han_solo', 'npc_4_3', 10079, 0),
  (307, 19, '', 'theme_park_rebel/han_solo', 'npc_work_3', 10080, 0),
  (307, 20, '', 'theme_park_rebel/han_solo', 'npc_failure_3', 0, 0),
  (307, 21, '', 'theme_park_rebel/han_solo', 'npc_reward_3', 0, 0),
  (307, 22, '', 'theme_park_rebel/han_solo', 'npc_1_4', 10081, 0),
  (307, 23, '', 'theme_park_rebel/han_solo', 'npc_2_4', 0, 0),
  (307, 24, '', 'theme_park_rebel/han_solo', 'npc_3_4', 0, 0),
  (307, 25, '', 'theme_park_rebel/han_solo', 'npc_4_4', 10082, 0),
  (307, 26, '', 'theme_park_rebel/han_solo', 'npc_work_4', 10083, 0),
  (307, 27, '', 'theme_park_rebel/han_solo', 'npc_failure_4', 0, 0),
  (307, 28, '', 'theme_park_rebel/han_solo', 'npc_reward_4', 0, 0),
  (307, 29, '', 'theme_park_rebel/han_solo', 'npc_1_5', 10084, 0),
  (307, 30, '', 'theme_park_rebel/han_solo', 'npc_2_5', 0, 0),
  (307, 31, '', 'theme_park_rebel/han_solo', 'npc_3_5', 0, 0),
  (307, 32, '', 'theme_park_rebel/han_solo', 'npc_4_5', 10085, 0),
  (307, 33, '', 'theme_park_rebel/han_solo', 'npc_work_5', 10086, 0),
  (307, 34, '', 'theme_park_rebel/han_solo', 'npc_failure_5', 0, 0),
  (307, 35, '', 'theme_park_rebel/han_solo', 'npc_reward_5', 0, 0),
  (307, 36, '', 'theme_park_rebel/han_solo', 'notyet', 0, 0),
  (307, 37, '', 'theme_park_rebel/han_solo', 'next', 0, 0),
  (307, 38, '', 'theme_park/messages', 'no_faction', 0, 0),
  (307, 39, '', 'theme_park_rebel/han_solo', 'npc_backtowork_1', 0, 0),
  (307, 40, '', 'theme_park_rebel/han_solo', 'npc_reset_1', 0, 0),
  (307, 41, '', 'theme_park_rebel/han_solo', 'npc_work_1', 0, 0),
  (307, 42, '', 'theme_park/messages', 'no_faction', 0, 0),
  (307, 43, '', 'theme_park_rebel/han_solo', 'npc_backtowork_1', 0, 0),
  (307, 44, '', 'theme_park_rebel/han_solo', 'npc_backtowork_2', 0, 0),
  (307, 45, '', 'theme_park_rebel/han_solo', 'npc_backtowork_3', 0, 0),
  (307, 46, '', 'theme_park_rebel/han_solo', 'npc_backtowork_4', 0, 0),
  (307, 47, '', 'theme_park_rebel/han_solo', 'npc_backtowork_5', 0, 0),
  (307, 48, '', 'theme_park_rebel/han_solo', 'npc_reset_1', 0, 0),
  (307, 49, '', 'theme_park_rebel/han_solo', 'npc_reset_2', 0, 0),
  (307, 50, '', 'theme_park_rebel/han_solo', 'npc_reset_3', 0, 0),
  (307, 51, '', 'theme_park_rebel/han_solo', 'npc_reset_4', 0, 0),
  (307, 52, '', 'theme_park_rebel/han_solo', 'npc_reset_5', 0, 0),
  (307, 53, '', 'theme_park_rebel/han_solo', 'notit_2', 10087, 0),
  (308, 1, '', 'theme_park_rebel/captain_ackbar', 'npc_1_1', 10088, 0),
  (308, 2, '', 'theme_park_rebel/captain_ackbar', 'npc_2_1', 0, 0),
  (308, 3, '', 'theme_park_rebel/captain_ackbar', 'npc_3_1', 0, 0),
  (308, 4, '', 'theme_park_rebel/captain_ackbar', 'npc_4_1', 10089, 0),
  (308, 5, '', 'theme_park_rebel/captain_ackbar', 'npc_work_1', 10090, 0),
  (308, 6, '', 'theme_park_rebel/captain_ackbar', 'npc_failure_1', 0, 0),
  (308, 7, '', 'theme_park_rebel/captain_ackbar', 'npc_reward_1', 0, 0),
  (308, 8, '', 'theme_park_rebel/captain_ackbar', 'npc_1_2', 10091, 0),
  (308, 9, '', 'theme_park_rebel/captain_ackbar', 'npc_2_2', 0, 0),
  (308, 10, '', 'theme_park_rebel/captain_ackbar', 'npc_3_2', 0, 0),
  (308, 11, '', 'theme_park_rebel/captain_ackbar', 'npc_4_2', 10092, 0),
  (308, 12, '', 'theme_park_rebel/captain_ackbar', 'npc_work_2', 10093, 0),
  (308, 13, '', 'theme_park_rebel/captain_ackbar', 'npc_failure_2', 0, 0),
  (308, 14, '', 'theme_park_rebel/captain_ackbar', 'npc_reward_2', 0, 0),
  (308, 15, '', 'theme_park_rebel/captain_ackbar', 'npc_1_3', 10094, 0),
  (308, 16, '', 'theme_park_rebel/captain_ackbar', 'npc_2_3', 0, 0),
  (308, 17, '', 'theme_park_rebel/captain_ackbar', 'npc_3_3', 0, 0),
  (308, 18, '', 'theme_park_rebel/captain_ackbar', 'npc_4_3', 10095, 0),
  (308, 19, '', 'theme_park_rebel/captain_ackbar', 'npc_work_3', 10096, 0),
  (308, 20, '', 'theme_park_rebel/captain_ackbar', 'npc_failure_3', 0, 0),
  (308, 21, '', 'theme_park_rebel/captain_ackbar', 'npc_reward_3', 0, 0),
  (308, 22, '', 'theme_park_rebel/captain_ackbar', 'npc_1_4', 10097, 0),
  (308, 23, '', 'theme_park_rebel/captain_ackbar', 'npc_2_4', 0, 0),
  (308, 24, '', 'theme_park_rebel/captain_ackbar', 'npc_3_4', 0, 0),
  (308, 25, '', 'theme_park_rebel/captain_ackbar', 'npc_4_4', 10098, 0),
  (308, 26, '', 'theme_park_rebel/captain_ackbar', 'npc_work_4', 10099, 0),
  (308, 27, '', 'theme_park_rebel/captain_ackbar', 'npc_failure_4', 0, 0),
  (308, 28, '', 'theme_park_rebel/captain_ackbar', 'npc_reward_4', 0, 0),
  (308, 29, '', 'theme_park_rebel/captain_ackbar', 'npc_1_5', 10100, 0),
  (308, 30, '', 'theme_park_rebel/captain_ackbar', 'npc_2_5', 0, 0),
  (308, 31, '', 'theme_park_rebel/captain_ackbar', 'npc_3_5', 0, 0),
  (308, 32, '', 'theme_park_rebel/captain_ackbar', 'npc_4_5', 10101, 0),
  (308, 33, '', 'theme_park_rebel/captain_ackbar', 'npc_work_5', 10102, 0),
  (308, 34, '', 'theme_park_rebel/captain_ackbar', 'npc_failure_5', 0, 0),
  (308, 35, '', 'theme_park_rebel/captain_ackbar', 'npc_reward_5', 0, 0),
  (308, 36, '', 'theme_park_rebel/captain_ackbar', 'notyet', 0, 0),
  (308, 37, '', 'theme_park_rebel/captain_ackbar', 'next', 0, 0),
  (308, 38, '', 'theme_park/messages', 'no_faction', 0, 0),
  (308, 39, '', 'theme_park_rebel/captain_ackbar', 'npc_backtowork_1', 0, 0),
  (308, 40, '', 'theme_park_rebel/captain_ackbar', 'npc_reset_1', 0, 0),
  (308, 41, '', 'theme_park_rebel/captain_ackbar', 'npc_work_1', 0, 0),
  (308, 42, '', 'theme_park/messages', 'no_faction', 0, 0),
  (308, 43, '', 'theme_park_rebel/captain_ackbar', 'npc_backtowork_1', 0, 0),
  (308, 44, '', 'theme_park_rebel/captain_ackbar', 'npc_backtowork_2', 0, 0),
  (308, 45, '', 'theme_park_rebel/captain_ackbar', 'npc_backtowork_3', 0, 0),
  (308, 46, '', 'theme_park_rebel/captain_ackbar', 'npc_backtowork_4', 0, 0),
  (308, 47, '', 'theme_park_rebel/captain_ackbar', 'npc_backtowork_5', 0, 0),
  (308, 48, '', 'theme_park_rebel/captain_ackbar', 'npc_reset_1', 0, 0),
  (308, 49, '', 'theme_park_rebel/captain_ackbar', 'npc_reset_2', 0, 0),
  (308, 50, '', 'theme_park_rebel/captain_ackbar', 'npc_reset_3', 0, 0),
  (308, 51, '', 'theme_park_rebel/captain_ackbar', 'npc_reset_4', 0, 0),
  (308, 52, '', 'theme_park_rebel/captain_ackbar', 'npc_reset_5', 0, 0),
  (308, 53, '', 'theme_park_rebel/captain_ackbar', 'gotowork', 10103, 0),
  (309, 1, '', 'theme_park_rebel/mon_mothma', 'npc_1_1', 10104, 0),
  (309, 2, '', 'theme_park_rebel/mon_mothma', 'npc_2_1', 0, 0),
  (309, 3, '', 'theme_park_rebel/mon_mothma', 'npc_3_1', 0, 0),
  (309, 4, '', 'theme_park_rebel/mon_mothma', 'npc_4_1', 10105, 0),
  (309, 5, '', 'theme_park_rebel/mon_mothma', 'npc_work_1', 10106, 0),
  (309, 6, '', 'theme_park_rebel/mon_mothma', 'npc_failure_1', 0, 0),
  (309, 7, '', 'theme_park_rebel/mon_mothma', 'npc_reward_1', 0, 0),
  (309, 8, '', 'theme_park_rebel/mon_mothma', 'npc_1_2', 10107, 0),
  (309, 9, '', 'theme_park_rebel/mon_mothma', 'npc_2_2', 0, 0),
  (309, 10, '', 'theme_park_rebel/mon_mothma', 'npc_3_2', 0, 0),
  (309, 11, '', 'theme_park_rebel/mon_mothma', 'npc_4_2', 10108, 0),
  (309, 12, '', 'theme_park_rebel/mon_mothma', 'npc_work_2', 10109, 0),
  (309, 13, '', 'theme_park_rebel/mon_mothma', 'npc_failure_2', 0, 0),
  (309, 14, '', 'theme_park_rebel/mon_mothma', 'npc_reward_2', 0, 0),
  (309, 15, '', 'theme_park_rebel/mon_mothma', 'npc_1_3', 10110, 0),
  (309, 16, '', 'theme_park_rebel/mon_mothma', 'npc_2_3', 0, 0),
  (309, 17, '', 'theme_park_rebel/mon_mothma', 'npc_3_3', 0, 0),
  (309, 18, '', 'theme_park_rebel/mon_mothma', 'npc_4_3', 10111, 0),
  (309, 19, '', 'theme_park_rebel/mon_mothma', 'npc_work_3', 10112, 0),
  (309, 20, '', 'theme_park_rebel/mon_mothma', 'npc_failure_3', 0, 0),
  (309, 21, '', 'theme_park_rebel/mon_mothma', 'npc_reward_3', 0, 0),
  (309, 22, '', 'theme_park_rebel/mon_mothma', 'npc_1_4', 10113, 0),
  (309, 23, '', 'theme_park_rebel/mon_mothma', 'npc_2_4', 0, 0),
  (309, 24, '', 'theme_park_rebel/mon_mothma', 'npc_3_4', 0, 0),
  (309, 25, '', 'theme_park_rebel/mon_mothma', 'npc_4_4', 10114, 0),
  (309, 26, '', 'theme_park_rebel/mon_mothma', 'npc_work_4', 10115, 0),
  (309, 27, '', 'theme_park_rebel/mon_mothma', 'npc_failure_4', 0, 0),
  (309, 28, '', 'theme_park_rebel/mon_mothma', 'npc_reward_4', 0, 0),
  (309, 29, '', 'theme_park_rebel/mon_mothma', 'npc_1_5', 10116, 0),
  (309, 30, '', 'theme_park_rebel/mon_mothma', 'npc_2_5', 0, 0),
  (309, 31, '', 'theme_park_rebel/mon_mothma', 'npc_3_5', 0, 0),
  (309, 32, '', 'theme_park_rebel/mon_mothma', 'npc_4_5', 10117, 0),
  (309, 33, '', 'theme_park_rebel/mon_mothma', 'npc_work_5', 10118, 0),
  (309, 34, '', 'theme_park_rebel/mon_mothma', 'npc_failure_5', 0, 0),
  (309, 35, '', 'theme_park_rebel/mon_mothma', 'npc_reward_5', 0, 0),
  (309, 36, '', 'theme_park_rebel/mon_mothma', 'npc_1_6', 10119, 0),
  (309, 37, '', 'theme_park_rebel/mon_mothma', 'npc_2_6', 0, 0),
  (309, 38, '', 'theme_park_rebel/mon_mothma', 'npc_3_6', 0, 0),
  (309, 39, '', 'theme_park_rebel/mon_mothma', 'npc_4_6', 10120, 0),
  (309, 40, '', 'theme_park_rebel/mon_mothma', 'npc_work_6', 10121, 0),
  (309, 41, '', 'theme_park_rebel/mon_mothma', 'npc_failure_6', 0, 0),
  (309, 42, '', 'theme_park_rebel/mon_mothma', 'npc_reward_6', 0, 0),
  (309, 43, '', 'theme_park_rebel/mon_mothma', 'notyet', 0, 0),
  (309, 44, '', 'theme_park_rebel/mon_mothma', 'next', 0, 0),
  (309, 45, '', 'theme_park/messages', 'no_faction', 0, 0),
  (309, 46, '', 'theme_park_rebel/mon_mothma', 'npc_backtowork_1', 0, 0),
  (309, 47, '', 'theme_park_rebel/mon_mothma', 'npc_reset_1', 0, 0),
  (309, 48, '', 'theme_park_rebel/mon_mothma', 'npc_work_1', 0, 0),
  (309, 49, '', 'theme_park/messages', 'no_faction', 0, 0),
  (309, 50, '', 'theme_park_rebel/mon_mothma', 'npc_backtowork_1', 0, 0),
  (309, 51, '', 'theme_park_rebel/mon_mothma', 'npc_backtowork_2', 0, 0),
  (309, 52, '', 'theme_park_rebel/mon_mothma', 'npc_backtowork_3', 0, 0),
  (309, 53, '', 'theme_park_rebel/mon_mothma', 'npc_backtowork_4', 0, 0),
  (309, 54, '', 'theme_park_rebel/mon_mothma', 'npc_backtowork_5', 0, 0),
  (309, 55, '', 'theme_park_rebel/mon_mothma', 'npc_backtowork_6', 0, 0),
  (309, 56, '', 'theme_park_rebel/mon_mothma', 'npc_reset_1', 0, 0),
  (309, 57, '', 'theme_park_rebel/mon_mothma', 'npc_reset_2', 0, 0),
  (309, 58, '', 'theme_park_rebel/mon_mothma', 'npc_reset_3', 0, 0),
  (309, 59, '', 'theme_park_rebel/mon_mothma', 'npc_reset_4', 0, 0),
  (309, 60, '', 'theme_park_rebel/mon_mothma', 'npc_reset_5', 0, 0),
  (309, 61, '', 'theme_park_rebel/mon_mothma', 'npc_reset_6', 0, 0),
  (309, 62, '', 'theme_park_rebel/mon_mothma', 'gotowork', 10122, 0),
  (310, 1, '', 'theme_park_rebel/jan_dodonna', 'npc_1_1', 10123, 0),
  (310, 2, '', 'theme_park_rebel/jan_dodonna', 'npc_2_1', 0, 0),
  (310, 3, '', 'theme_park_rebel/jan_dodonna', 'npc_3_1', 0, 0),
  (310, 4, '', 'theme_park_rebel/jan_dodonna', 'npc_4_1', 10124, 0),
  (310, 5, '', 'theme_park_rebel/jan_dodonna', 'npc_work_1', 10125, 0),
  (310, 6, '', 'theme_park_rebel/jan_dodonna', 'npc_failure_1', 0, 0),
  (310, 7, '', 'theme_park_rebel/jan_dodonna', 'npc_reward_1', 0, 0),
  (310, 8, '', 'theme_park_rebel/jan_dodonna', 'npc_1_2', 10126, 0),
  (310, 9, '', 'theme_park_rebel/jan_dodonna', 'npc_2_2', 0, 0),
  (310, 10, '', 'theme_park_rebel/jan_dodonna', 'npc_3_2', 0, 0),
  (310, 11, '', 'theme_park_rebel/jan_dodonna', 'npc_4_2', 10127, 0),
  (310, 12, '', 'theme_park_rebel/jan_dodonna', 'npc_work_2', 10128, 0),
  (310, 13, '', 'theme_park_rebel/jan_dodonna', 'npc_failure_2', 0, 0),
  (310, 14, '', 'theme_park_rebel/jan_dodonna', 'npc_reward_2', 0, 0),
  (310, 15, '', 'theme_park_rebel/jan_dodonna', 'npc_1_3', 10129, 0),
  (310, 16, '', 'theme_park_rebel/jan_dodonna', 'npc_2_3', 0, 0),
  (310, 17, '', 'theme_park_rebel/jan_dodonna', 'npc_3_3', 0, 0),
  (310, 18, '', 'theme_park_rebel/jan_dodonna', 'npc_4_3', 10130, 0),
  (310, 19, '', 'theme_park_rebel/jan_dodonna', 'npc_work_3', 10131, 0),
  (310, 20, '', 'theme_park_rebel/jan_dodonna', 'npc_failure_3', 0, 0),
  (310, 21, '', 'theme_park_rebel/jan_dodonna', 'npc_reward_3', 0, 0),
  (310, 22, '', 'theme_park_rebel/jan_dodonna', 'npc_1_4', 10132, 0),
  (310, 23, '', 'theme_park_rebel/jan_dodonna', 'npc_2_4', 0, 0),
  (310, 24, '', 'theme_park_rebel/jan_dodonna', 'npc_3_4', 0, 0),
  (310, 25, '', 'theme_park_rebel/jan_dodonna', 'npc_4_4', 10133, 0),
  (310, 26, '', 'theme_park_rebel/jan_dodonna', 'npc_work_4', 10134, 0),
  (310, 27, '', 'theme_park_rebel/jan_dodonna', 'npc_failure_4', 0, 0),
  (310, 28, '', 'theme_park_rebel/jan_dodonna', 'npc_reward_4', 0, 0),
  (310, 29, '', 'theme_park_rebel/jan_dodonna', 'npc_1_5', 10135, 0),
  (310, 30, '', 'theme_park_rebel/jan_dodonna', 'npc_2_5', 0, 0),
  (310, 31, '', 'theme_park_rebel/jan_dodonna', 'npc_3_5', 0, 0),
  (310, 32, '', 'theme_park_rebel/jan_dodonna', 'npc_4_5', 10136, 0),
  (310, 33, '', 'theme_park_rebel/jan_dodonna', 'npc_work_5', 10137, 0),
  (310, 34, '', 'theme_park_rebel/jan_dodonna', 'npc_failure_5', 0, 0),
  (310, 35, '', 'theme_park_rebel/jan_dodonna', 'npc_reward_5', 0, 0),
  (310, 36, '', 'theme_park_rebel/jan_dodonna', 'notyet', 0, 0),
  (310, 37, '', 'theme_park_rebel/jan_dodonna', 'next', 0, 0),
  (310, 38, '', 'theme_park/messages', 'no_faction', 0, 0),
  (310, 39, '', 'theme_park_rebel/jan_dodonna', 'npc_backtowork_1', 0, 0),
  (310, 40, '', 'theme_park_rebel/jan_dodonna', 'npc_reset_1', 0, 0),
  (310, 41, '', 'theme_park_rebel/jan_dodonna', 'npc_work_1', 0, 0),
  (310, 42, '', 'theme_park/messages', 'no_faction', 0, 0),
  (310, 43, '', 'theme_park_rebel/jan_dodonna', 'npc_backtowork_1', 0, 0),
  (310, 44, '', 'theme_park_rebel/jan_dodonna', 'npc_backtowork_2', 0, 0),
  (310, 45, '', 'theme_park_rebel/jan_dodonna', 'npc_backtowork_3', 0, 0),
  (310, 46, '', 'theme_park_rebel/jan_dodonna', 'npc_backtowork_4', 0, 0),
  (310, 47, '', 'theme_park_rebel/jan_dodonna', 'npc_backtowork_5', 0, 0),
  (310, 48, '', 'theme_park_rebel/jan_dodonna', 'npc_reset_1', 0, 0),
  (310, 49, '', 'theme_park_rebel/jan_dodonna', 'npc_reset_2', 0, 0),
  (310, 50, '', 'theme_park_rebel/jan_dodonna', 'npc_reset_3', 0, 0),
  (310, 51, '', 'theme_park_rebel/jan_dodonna', 'npc_reset_4', 0, 0),
  (310, 52, '', 'theme_park_rebel/jan_dodonna', 'npc_reset_5', 0, 0),
  (311, 1, '', 'theme_park_rebel/luke_skywalker', 'npc_1_1', 10138, 0),
  (311, 2, '', 'theme_park_rebel/luke_skywalker', 'npc_2_1', 0, 0),
  (311, 3, '', 'theme_park_rebel/luke_skywalker', 'npc_3_1', 0, 0),
  (311, 4, '', 'theme_park_rebel/luke_skywalker', 'npc_4_1', 10139, 0),
  (311, 5, '', 'theme_park_rebel/luke_skywalker', 'npc_work_1', 10140, 0),
  (311, 6, '', 'theme_park_rebel/luke_skywalker', 'npc_failure_1', 0, 0),
  (311, 7, '', 'theme_park_rebel/luke_skywalker', 'npc_reward_1', 0, 0),
  (311, 8, '', 'theme_park_rebel/luke_skywalker', 'npc_1_2', 10141, 0),
  (311, 9, '', 'theme_park_rebel/luke_skywalker', 'npc_2_2', 0, 0),
  (311, 10, '', 'theme_park_rebel/luke_skywalker', 'npc_3_2', 0, 0),
  (311, 11, '', 'theme_park_rebel/luke_skywalker', 'npc_4_2', 10142, 0),
  (311, 12, '', 'theme_park_rebel/luke_skywalker', 'npc_work_2', 10143, 0),
  (311, 13, '', 'theme_park_rebel/luke_skywalker', 'npc_failure_2', 0, 0),
  (311, 14, '', 'theme_park_rebel/luke_skywalker', 'npc_reward_2', 0, 0),
  (311, 15, '', 'theme_park_rebel/luke_skywalker', 'npc_1_3', 10144, 0),
  (311, 16, '', 'theme_park_rebel/luke_skywalker', 'npc_2_3', 0, 0),
  (311, 17, '', 'theme_park_rebel/luke_skywalker', 'npc_3_3', 0, 0),
  (311, 18, '', 'theme_park_rebel/luke_skywalker', 'npc_4_3', 10145, 0),
  (311, 19, '', 'theme_park_rebel/luke_skywalker', 'npc_work_3', 10146, 0),
  (311, 20, '', 'theme_park_rebel/luke_skywalker', 'npc_failure_3', 0, 0),
  (311, 21, '', 'theme_park_rebel/luke_skywalker', 'npc_reward_3', 0, 0),
  (311, 22, '', 'theme_park_rebel/luke_skywalker', 'npc_1_4', 10147, 0),
  (311, 23, '', 'theme_park_rebel/luke_skywalker', 'npc_2_4', 0, 0),
  (311, 24, '', 'theme_park_rebel/luke_skywalker', 'npc_3_4', 0, 0),
  (311, 25, '', 'theme_park_rebel/luke_skywalker', 'npc_4_4', 10148, 0),
  (311, 26, '', 'theme_park_rebel/luke_skywalker', 'npc_work_4', 10149, 0),
  (311, 27, '', 'theme_park_rebel/luke_skywalker', 'npc_failure_4', 0, 0),
  (311, 28, '', 'theme_park_rebel/luke_skywalker', 'npc_reward_4', 0, 0),
  (311, 29, '', 'theme_park_rebel/luke_skywalker', 'npc_1_5', 10150, 0),
  (311, 30, '', 'theme_park_rebel/luke_skywalker', 'npc_2_5', 0, 0),
  (311, 31, '', 'theme_park_rebel/luke_skywalker', 'npc_3_5', 0, 0),
  (311, 32, '', 'theme_park_rebel/luke_skywalker', 'npc_4_5', 10151, 0),
  (311, 33, '', 'theme_park_rebel/luke_skywalker', 'npc_work_5', 10152, 0),
  (311, 34, '', 'theme_park_rebel/luke_skywalker', 'npc_failure_5', 0, 0),
  (311, 35, '', 'theme_park_rebel/luke_skywalker', 'npc_reward_5', 0, 0),
  (311, 36, '', 'theme_park_rebel/luke_skywalker', 'notyet', 0, 0),
  (311, 37, '', 'theme_park_rebel/luke_skywalker', 'next', 0, 0),
  (311, 38, '', 'theme_park/messages', 'no_faction', 0, 0),
  (311, 39, '', 'theme_park_rebel/luke_skywalker', 'npc_backtowork_1', 0, 0),
  (311, 40, '', 'theme_park_rebel/luke_skywalker', 'npc_reset_1', 0, 0),
  (311, 41, '', 'theme_park_rebel/luke_skywalker', 'npc_work_1', 0, 0),
  (311, 42, '', 'theme_park/messages', 'no_faction', 0, 0),
  (311, 43, '', 'theme_park_rebel/luke_skywalker', 'npc_backtowork_1', 0, 0),
  (311, 44, '', 'theme_park_rebel/luke_skywalker', 'npc_backtowork_2', 0, 0),
  (311, 45, '', 'theme_park_rebel/luke_skywalker', 'npc_backtowork_3', 0, 0),
  (311, 46, '', 'theme_park_rebel/luke_skywalker', 'npc_backtowork_4', 0, 0),
  (311, 47, '', 'theme_park_rebel/luke_skywalker', 'npc_backtowork_5', 0, 0),
  (311, 48, '', 'theme_park_rebel/luke_skywalker', 'npc_reset_1', 0, 0),
  (311, 49, '', 'theme_park_rebel/luke_skywalker', 'npc_reset_2', 0, 0),
  (311, 50, '', 'theme_park_rebel/luke_skywalker', 'npc_reset_3', 0, 0),
  (311, 51, '', 'theme_park_rebel/luke_skywalker', 'npc_reset_4', 0, 0),
  (311, 52, '', 'theme_park_rebel/luke_skywalker', 'npc_reset_5', 0, 0),
  (311, 53, '', 'theme_park_rebel/luke_skywalker', 'notit_2', 10153, 0),
  (311, 54, '', 'theme_park_rebel/luke_skywalker', 'notit_4', 10154, 0),
  (301, 1, '', 'conversation/theme_park_record_keeper_rebel', 's_3547d92c', 0, 0),
  (301, 2, '', 'conversation/theme_park_record_keeper_rebel', 's_3315cf03', 10155, 0),
  (301, 3, '', 'conversation/theme_park_record_keeper_rebel', 's_11f0619b', 10156, 0),
  (301, 4, '', 'conversation/theme_park_record_keeper_rebel', 's_7666799', 0, 0),
  (301, 5, '', 'conversation/theme_park_record_keeper_rebel', 's_2eadaa06', 10157, 0),
  (301, 6, '', 'conversation/theme_park_record_keeper_rebel', 's_ea196d60', 0, 0),
  (301, 7, '', 'conversation/theme_park_record_keeper_rebel', 's_48d3face', 10158, 0),
  (301, 8, '', 'conversation/theme_park_record_keeper_rebel', 's_b1f9a8ac', 0, 0),
  (301, 9, '', 'conversation/theme_park_record_keeper_rebel', 's_45b87508', 0, 0),
  (301, 10, '', 'conversation/theme_park_record_keeper_rebel', 's_deeb1462', 10159, 0),
  (301, 11, '', 'conversation/theme_park_record_keeper_rebel', 's_3d89228f', 10160, 0);

-- the givers, the record keeper and who else is there
INSERT IGNORE INTO persistent_npcs (id, parentId, family, type, firstName, lastName, posture, moodId, state, cl, faction, oX, oY, oZ, oW, x, y, z, planet_id, stf_variable_id, stf_file_id, scale) VALUES
  (47513092001, 8555480, 13, 'object/mobile/shared_theme_park_record_keeper_rebel.iff', 'Falton', 'Molard', 0, 0, 0, 1, 2, 0, 0.0, 0, 1.0, 6, 7, -5.2, 0, '', 'mob/creature_names', 1),
  (47513092003, 8555472, 13, 'object/mobile/shared_c_3po.iff', NULL, NULL, 0, 0, 0, 1, 2, 0, 0.9636, 0, 0.2675, -2.3, 2, 4, 0, 'c_3po', 'mob/creature_names', 1),
  (47513092005, 8555475, 13, 'object/mobile/shared_dressed_qualdo_herm.iff', 'Qual''do', 'Herm', 0, 0, 0, 1, 2, 0, 0.0, 0, 1.0, 15, 1, -5.5, 0, 'qualdo_herm', 'mob/creature_names', 1),
  (47513092007, 8555477, 13, 'object/mobile/shared_wedge_antilles.iff', NULL, NULL, 0, 0, 0, 1, 2, 0, 0.0, 0, 1.0, 0, 1, -20.5, 0, 'wedge_antilles', 'mob/creature_names', 1),
  (47513092009, 8555481, 13, 'object/mobile/shared_leia_organa.iff', NULL, NULL, 0, 0, 0, 1, 2, 0, 0.999, 0, 0.0458, -10, 7, 10.5, 0, 'leia_organa', 'mob/creature_names', 1),
  (47513092011, 6555566, 13, 'object/mobile/shared_ackbar.iff', 'Captain', 'Ackbar', 0, 0, 0, 1, 2, 0, 0.0, 0, 1.0, -14, 1, -20, 1, 'ackbar', 'mob/creature_names', 1),
  (47513092013, 6555568, 13, 'object/mobile/shared_mon_mothma.iff', NULL, NULL, 0, 0, 0, 1, 2, 0, -0.2955, 0, 0.9553, -3.4, 7, -12.2, 1, 'mon_mothma', 'mob/creature_names', 1),
  (47513092015, 3465388, 13, 'object/mobile/shared_dressed_jan_dodonna.iff', NULL, NULL, 0, 0, 0, 1, 2, 0, 0.0, 0, 1.0, 0, 0, -40, 9, 'jan_dodonna', 'mob/creature_names', 1),
  (47513092017, 3465390, 13, 'object/mobile/shared_luke_skywalker.iff', NULL, NULL, 0, 0, 0, 1, 2, 0, 1.0, 0, 0.0008, 1.2, -6, -26.8, 9, 'luke_skywalker', 'mob/creature_names', 1),
  (47513092019, 8555472, 2, 'object/mobile/shared_r2d2.iff', 'R2-D2', NULL, 0, 0, 0, 1, 2, 0, 0.4794, 0, 0.8776, -4, 1, -0.7, 0, 'r2', 'mob/creature_names', 1),
  (47513092021, 8555471, 2, 'object/mobile/shared_dressed_rebel_trooper_human_male_01.iff', NULL, NULL, 0, 0, 0, 1, 2, 0, 0.0, 0, 1.0, -3, 1, 17.5, 0, 'rebel_corporal', 'mob/creature_names', 1),
  (47513092023, 8555471, 2, 'object/mobile/shared_dressed_rebel_trooper_twk_female_01.iff', NULL, NULL, 0, 0, 0, 1, 2, 0, 0.0, 0, 1.0, 3, 1, 17.5, 0, 'rebel_corporal', 'mob/creature_names', 1),
  (47513092025, 8555480, 2, 'object/mobile/shared_dressed_rebel_crewman_human_male_02.iff', NULL, NULL, 0, 0, 0, 1, 2, 0, 0.932, 0, 0.3624, -10, 7, -12, 0, 'rebel_lance_corporal', 'mob/creature_names', 1),
  (47513092027, 8555480, 2, 'object/mobile/shared_dressed_rebel_first_lieutenant_moncal_female_01.iff', NULL, NULL, 0, 0, 0, 1, 2, 0, -0.3894, 0, 0.9211, -8.5, 7, -13.2, 0, 'rebel_first_lieutenant', 'mob/creature_names', 1),
  (47513092029, 8555477, 2, 'object/mobile/shared_dressed_rebel_pilot_sullustan_male_01.iff', NULL, NULL, 0, 0, 0, 1, 2, 0, -0.7513, 0, 0.66, 3.5, 1, -19, 0, 'rebel_staff_corporal', 'mob/creature_names', 1),
  (47513092031, 6555559, 2, 'object/mobile/shared_dressed_rebel_trooper_human_male_01.iff', NULL, NULL, 0, 0, 0, 1, 2, 0, 0.0, 0, 1.0, -3, 1, 17.5, 1, 'rebel_corporal', 'mob/creature_names', 1),
  (47513092033, 6555559, 2, 'object/mobile/shared_dressed_rebel_trooper_bith_m_01.iff', NULL, NULL, 0, 0, 0, 1, 2, 0, 0.0, 0, 1.0, 3, 1, 17.5, 1, 'rebel_corporal', 'mob/creature_names', 1),
  (47513092035, 6555568, 2, 'object/mobile/shared_dressed_rebel_brigadier_general_moncal_female.iff', NULL, NULL, 0, 0, 0, 1, 2, 0, -0.949, 0, 0.3153, -1.6, 7, -9.5, 1, 'rebel_brigadier_general', 'mob/creature_names', 1),
  (47513092037, 6555568, 2, 'object/mobile/shared_dressed_rebel_army_captain_bothan_male.iff', NULL, NULL, 0, 0, 0, 1, 2, 0, -0.7174, 0, 0.6967, 1.5, 7, -11, 1, 'rebel_army_captain', 'mob/creature_names', 1),
  (47513092039, 3465388, 2, 'object/mobile/shared_dressed_rebel_trooper_human_female_01.iff', NULL, NULL, 0, 0, 0, 1, 2, 0, -0.7068, 0, 0.7074, -4.5, 0, -24.5, 9, 'rebel_corporal', 'mob/creature_names', 1),
  (47513092041, 3465388, 2, 'object/mobile/shared_dressed_rebel_trooper_twk_male_01.iff', NULL, NULL, 0, 0, 0, 1, 2, 0, -0.2955, 0, 0.9553, 3.5, 0, -41.5, 9, 'rebel_corporal', 'mob/creature_names', 1);

UPDATE persistent_npcs SET family = 13 WHERE id IN (47513083261, 47513083253);

INSERT INTO persistent_npc_attributes (npc_id, attribute_id, value, `order`)
  SELECT v.owner, a.id, v.value, 0 FROM (
    SELECT 47513092001 AS owner, 'base_conversation' AS name, '301' AS value
    UNION ALL SELECT 47513092003, 'base_conversation', '302'
    UNION ALL SELECT 47513092005, 'base_conversation', '303'
    UNION ALL SELECT 47513092007, 'base_conversation', '304'
    UNION ALL SELECT 47513092009, 'base_conversation', '305'
    UNION ALL SELECT 47513083261, 'base_conversation', '306'
    UNION ALL SELECT 47513083253, 'base_conversation', '307'
    UNION ALL SELECT 47513092011, 'base_conversation', '308'
    UNION ALL SELECT 47513092013, 'base_conversation', '309'
    UNION ALL SELECT 47513092015, 'base_conversation', '310'
    UNION ALL SELECT 47513092017, 'base_conversation', '311'
    UNION ALL SELECT 47513092003, 'quest_sign', '1'
    UNION ALL SELECT 47513092005, 'quest_sign', '1'
    UNION ALL SELECT 47513092007, 'quest_sign', '1'
    UNION ALL SELECT 47513092009, 'quest_sign', '1'
    UNION ALL SELECT 47513083261, 'quest_sign', '1'
    UNION ALL SELECT 47513083253, 'quest_sign', '1'
    UNION ALL SELECT 47513092011, 'quest_sign', '1'
    UNION ALL SELECT 47513092013, 'quest_sign', '1'
    UNION ALL SELECT 47513092015, 'quest_sign', '1'
    UNION ALL SELECT 47513092017, 'quest_sign', '1'
  ) v INNER JOIN attributes a ON (a.name = v.name)
  WHERE NOT EXISTS (SELECT 1 FROM persistent_npc_attributes t WHERE t.npc_id = v.owner AND t.attribute_id = a.id);

-- the guards outside: a post each, as the towns' garrisons (migration 107)
INSERT IGNORE INTO spawns (id, spawn_x, spawn_z, spawn_width, spawn_length, spawn_planet, spawn_density) VALUES
  (939, 0, 0, 1, 1, 0, 1),
  (940, 0, 0, 1, 1, 1, 1);

SET @parks_checks = @@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS = 0;

INSERT IGNORE INTO creature_groups (id, creature_group_id, creature_id) VALUES
  (9001, 9001, 12247),
  (9002, 9002, 12249);

INSERT IGNORE INTO lairs (id, creature_spawn_region, family, faction, lair_template, creature_group, count, spawn_x, spawn_y, spawn_z, spawn_dir_Y, spawn_dir_W) VALUES
  (9001, 939, 9, 1, 7000, 9001, 1, -6521.9, 398, 5968.1, 0.9246, -0.3809),
  (9002, 939, 9, 1, 7000, 9001, 1, -6528.3, 398, 5974.5, 0.9246, -0.3809),
  (9003, 939, 9, 1, 7000, 9002, 1, -6526.1, 398, 5953.2, 0.9246, -0.3809),
  (9004, 939, 9, 1, 7000, 9002, 1, -6543.1, 398, 5970.2, 0.9246, -0.3809),
  (9005, 940, 9, 1, 7000, 9002, 1, -6822.0, 46, 5512.0, 1.0, 0.0),
  (9006, 940, 9, 1, 7000, 9002, 1, -6832.0, 46, 5512.0, 1.0, 0.0);

INSERT IGNORE INTO lair_attributes (id, lair_id, attribute_id, value, `order`)
  SELECT v.id, v.owner, a.id, v.value, 0 FROM (
    SELECT 130001 AS id, 9001 AS owner, 'lair_fix_position' AS name, '1' AS value
    UNION ALL SELECT 130002, 9001, 'lair_at_poi', '1'
    UNION ALL SELECT 130003, 9001, 'lair_invisible', '1'
    UNION ALL SELECT 130004, 9001, 'lair_wave_size', '1'
    UNION ALL SELECT 130005, 9001, 'lair_passive_waves', '1'
    UNION ALL SELECT 130006, 9001, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 130007, 9001, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 130008, 9001, 'lair_creatures_respawn_delay', '300000'
    UNION ALL SELECT 130009, 9001, 'creature_xp', '0'
    UNION ALL SELECT 130010, 9001, 'creature_health', '1000'
    UNION ALL SELECT 130011, 9001, 'creature_strength', '1000'
    UNION ALL SELECT 130012, 9001, 'creature_constitution', '1000'
    UNION ALL SELECT 130013, 9002, 'lair_fix_position', '1'
    UNION ALL SELECT 130014, 9002, 'lair_at_poi', '1'
    UNION ALL SELECT 130015, 9002, 'lair_invisible', '1'
    UNION ALL SELECT 130016, 9002, 'lair_wave_size', '1'
    UNION ALL SELECT 130017, 9002, 'lair_passive_waves', '1'
    UNION ALL SELECT 130018, 9002, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 130019, 9002, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 130020, 9002, 'lair_creatures_respawn_delay', '300000'
    UNION ALL SELECT 130021, 9002, 'creature_xp', '0'
    UNION ALL SELECT 130022, 9002, 'creature_health', '1000'
    UNION ALL SELECT 130023, 9002, 'creature_strength', '1000'
    UNION ALL SELECT 130024, 9002, 'creature_constitution', '1000'
    UNION ALL SELECT 130025, 9003, 'lair_fix_position', '1'
    UNION ALL SELECT 130026, 9003, 'lair_at_poi', '1'
    UNION ALL SELECT 130027, 9003, 'lair_invisible', '1'
    UNION ALL SELECT 130028, 9003, 'lair_wave_size', '1'
    UNION ALL SELECT 130029, 9003, 'lair_passive_waves', '1'
    UNION ALL SELECT 130030, 9003, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 130031, 9003, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 130032, 9003, 'lair_creatures_respawn_delay', '300000'
    UNION ALL SELECT 130033, 9003, 'creature_xp', '0'
    UNION ALL SELECT 130034, 9003, 'creature_health', '1000'
    UNION ALL SELECT 130035, 9003, 'creature_strength', '1000'
    UNION ALL SELECT 130036, 9003, 'creature_constitution', '1000'
    UNION ALL SELECT 130037, 9004, 'lair_fix_position', '1'
    UNION ALL SELECT 130038, 9004, 'lair_at_poi', '1'
    UNION ALL SELECT 130039, 9004, 'lair_invisible', '1'
    UNION ALL SELECT 130040, 9004, 'lair_wave_size', '1'
    UNION ALL SELECT 130041, 9004, 'lair_passive_waves', '1'
    UNION ALL SELECT 130042, 9004, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 130043, 9004, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 130044, 9004, 'lair_creatures_respawn_delay', '300000'
    UNION ALL SELECT 130045, 9004, 'creature_xp', '0'
    UNION ALL SELECT 130046, 9004, 'creature_health', '1000'
    UNION ALL SELECT 130047, 9004, 'creature_strength', '1000'
    UNION ALL SELECT 130048, 9004, 'creature_constitution', '1000'
    UNION ALL SELECT 130049, 9005, 'lair_fix_position', '1'
    UNION ALL SELECT 130050, 9005, 'lair_at_poi', '1'
    UNION ALL SELECT 130051, 9005, 'lair_invisible', '1'
    UNION ALL SELECT 130052, 9005, 'lair_wave_size', '1'
    UNION ALL SELECT 130053, 9005, 'lair_passive_waves', '1'
    UNION ALL SELECT 130054, 9005, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 130055, 9005, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 130056, 9005, 'lair_creatures_respawn_delay', '300000'
    UNION ALL SELECT 130057, 9005, 'creature_xp', '0'
    UNION ALL SELECT 130058, 9005, 'creature_health', '1000'
    UNION ALL SELECT 130059, 9005, 'creature_strength', '1000'
    UNION ALL SELECT 130060, 9005, 'creature_constitution', '1000'
    UNION ALL SELECT 130061, 9006, 'lair_fix_position', '1'
    UNION ALL SELECT 130062, 9006, 'lair_at_poi', '1'
    UNION ALL SELECT 130063, 9006, 'lair_invisible', '1'
    UNION ALL SELECT 130064, 9006, 'lair_wave_size', '1'
    UNION ALL SELECT 130065, 9006, 'lair_passive_waves', '1'
    UNION ALL SELECT 130066, 9006, 'lair_respawn_delay', '300000'
    UNION ALL SELECT 130067, 9006, 'lair_creatures_max_spawn_distance', '0'
    UNION ALL SELECT 130068, 9006, 'lair_creatures_respawn_delay', '300000'
    UNION ALL SELECT 130069, 9006, 'creature_xp', '0'
    UNION ALL SELECT 130070, 9006, 'creature_health', '1000'
    UNION ALL SELECT 130071, 9006, 'creature_strength', '1000'
    UNION ALL SELECT 130072, 9006, 'creature_constitution', '1000'
  ) v INNER JOIN attributes a ON (a.name = v.name);

SET FOREIGN_KEY_CHECKS = @parks_checks;

-- the jobs: anybody of that side begins, whatever the standing (players of 2004 did so with little over the 200 that a member has)
INSERT IGNORE INTO quest_series (series, planet_id, faction, standing, building_id, x, y, z, home_name, keeper_conversation, done_message, members, keeper_partly, keeper_stranger) VALUES
  ('rebel_hideout', 0, 'rebel', 0, 8555470, -6525.4, 398, 5970.9, '@theme_park_rebel/quest_details:rebel_hideout_return', 301, 'rebel_completion_message', 1, 5, 8);

INSERT IGNORE INTO quest_givers (giver_id, series, place, conversation_id, text_file, planet_id, building_id, x, y, z, home_name) VALUES
  (101, 'rebel_hideout', 1, 302, 'theme_park_rebel/c3po', NULL, NULL, NULL, NULL, NULL, NULL),
  (102, 'rebel_hideout', 2, 303, 'theme_park_rebel/qualdo_herm', NULL, NULL, NULL, NULL, NULL, NULL),
  (103, 'rebel_hideout', 3, 304, 'theme_park_rebel/wedge_antilles', NULL, NULL, NULL, NULL, NULL, NULL),
  (104, 'rebel_hideout', 4, 305, 'theme_park_rebel/princess_leia', NULL, NULL, NULL, NULL, NULL, NULL),
  (105, 'rebel_hideout', 5, 306, 'theme_park_rebel/nien_nunb', 4, 8145375, 543.7, 11.9, 5094.6, '@theme_park_rebel/quest_details:rebel_hideout_return'),
  (106, 'rebel_hideout', 6, 307, 'theme_park_rebel/han_solo', 4, 8145375, 543.7, 11.9, 5094.6, '@theme_park_rebel/quest_details:rebel_hideout_return'),
  (107, 'rebel_hideout', 7, 308, 'theme_park_rebel/captain_ackbar', 1, 6555558, -6827.0, 46, 5512.0, '@theme_park_rebel/quest_details:rebel_hideout_return'),
  (108, 'rebel_hideout', 8, 309, 'theme_park_rebel/mon_mothma', 1, 6555558, -6827.0, 46, 5512.0, '@theme_park_rebel/quest_details:rebel_hideout_return'),
  (109, 'rebel_hideout', 9, 310, 'theme_park_rebel/jan_dodonna', 9, 3465379, 5080.7, 73.7, 5521.9, '@theme_park_rebel/quest_details:rebel_hideout_return'),
  (110, 'rebel_hideout', 10, 311, 'theme_park_rebel/luke_skywalker', 9, 3465379, 5080.7, 73.7, 5521.9, '@theme_park_rebel/quest_details:rebel_hideout_return');

INSERT IGNORE INTO quest_definitions (quest_id, name) VALUES
  (301, 'rebel_hideout_1'),
  (302, 'rebel_hideout_2'),
  (303, 'rebel_hideout_3'),
  (304, 'rebel_hideout_4'),
  (305, 'rebel_hideout_5'),
  (306, 'rebel_hideout_6'),
  (307, 'rebel_hideout_7'),
  (308, 'rebel_hideout_8'),
  (309, 'rebel_hideout_9'),
  (310, 'rebel_hideout_10'),
  (311, 'rebel_hideout_11'),
  (312, 'rebel_hideout_12'),
  (313, 'rebel_hideout_13'),
  (314, 'rebel_hideout_14'),
  (315, 'rebel_hideout_15'),
  (316, 'rebel_hideout_16'),
  (317, 'rebel_hideout_17'),
  (318, 'rebel_hideout_18'),
  (319, 'rebel_hideout_19'),
  (320, 'rebel_hideout_20'),
  (321, 'rebel_hideout_21'),
  (322, 'rebel_hideout_22'),
  (323, 'rebel_hideout_23'),
  (324, 'rebel_hideout_24'),
  (325, 'rebel_hideout_25'),
  (326, 'rebel_hideout_26'),
  (327, 'rebel_hideout_27'),
  (328, 'rebel_hideout_28'),
  (329, 'rebel_hideout_29'),
  (330, 'rebel_hideout_30'),
  (331, 'rebel_hideout_31'),
  (332, 'rebel_hideout_32'),
  (333, 'rebel_hideout_33'),
  (334, 'rebel_hideout_34'),
  (335, 'rebel_hideout_35'),
  (336, 'rebel_hideout_36'),
  (337, 'rebel_hideout_37'),
  (338, 'rebel_hideout_38'),
  (339, 'rebel_hideout_39'),
  (340, 'rebel_hideout_40'),
  (341, 'rebel_hideout_41'),
  (342, 'rebel_hideout_42'),
  (343, 'rebel_hideout_43'),
  (344, 'rebel_hideout_44'),
  (345, 'rebel_hideout_45'),
  (346, 'rebel_hideout_46'),
  (347, 'rebel_hideout_47'),
  (348, 'rebel_hideout_48');

INSERT IGNORE INTO quest_jobs (quest_id, giver_id, number, kind, target, target_name, helper, helpers, all_die, speaks, stranger, brings_family, brings_type, carries_family, carries_type, waypoint, seconds, other, others, waits, not_it, not_it_page, says_arrived, back) VALUES
  (301, 101, 1, 'deliver', 14003, 'a Selonian contact', 0, 0, 0, 1, 'dontknowyou_1', 0, 0, 9, 307, '@theme_park_rebel/quest_details:rebel_hideout_1', 0, 0, 0, 0, 'notit_1', 0, 0, '@theme_park_rebel/quest_details:rebel_hideout_return'),
  (302, 101, 2, 'deliver', 14004, 'Captain Montrasword', 0, 0, 0, 1, 'dontknowyou_2', 0, 0, 9, 3021, '@theme_park_rebel/quest_details:rebel_hideout_2', 0, 0, 0, 0, 'notit_2', 0, 0, '@theme_park_rebel/quest_details:rebel_hideout_return'),
  (303, 101, 3, 'escort', 14005, 'Captain Taergle', 0, 0, 0, 1, 'dontknowyou_3', 0, 0, 0, 0, '@theme_park_rebel/quest_details:rebel_hideout_3', 0, 0, 0, 0, '', 0, 0, '@theme_park_rebel/quest_details:rebel_hideout_return'),
  (304, 101, 4, 'deliver', 14006, 'Captain Drexsler', 0, 0, 0, 1, 'dontknowyou_4', 0, 0, 9, 3030, '@theme_park_rebel/quest_details:rebel_hideout_4', 0, 0, 0, 0, 'notit_4', 0, 0, '@theme_park_rebel/quest_details:rebel_hideout_return'),
  (305, 102, 1, 'deliver', 14007, 'I''klee''trao', 0, 0, 0, 1, 'dontknowyou_1', 0, 0, 9, 3012, '@theme_park_rebel/quest_details:rebel_hideout_5', 0, 0, 0, 0, '', 0, 0, '@theme_park_rebel/quest_details:rebel_hideout_return'),
  (306, 102, 2, 'take', 14008, 'Sergeant Montage', 14001, 1, 0, 1, '', 9, 2791, 0, 0, '@theme_park_rebel/quest_details:rebel_hideout_6', 0, 0, 0, 0, '', 44, 0, '@theme_park_rebel/quest_details:rebel_hideout_return'),
  (307, 102, 3, 'take', 14009, 'Captain Sargon', 14001, 2, 0, 1, '', 9, 3019, 0, 0, '@theme_park_rebel/quest_details:rebel_hideout_7', 0, 0, 0, 0, '', 45, 0, '@theme_park_rebel/quest_details:rebel_hideout_return'),
  (308, 102, 4, 'escort', 14007, 'I''klee''trao', 14001, 2, 0, 1, 'dontknowyou_4', 0, 0, 0, 0, '@theme_park_rebel/quest_details:rebel_hideout_8', 0, 0, 0, 0, '', 0, 0, '@theme_park_rebel/quest_details:rebel_hideout_return'),
  (309, 103, 1, 'deliver', 14010, 'Officer Devlin', 0, 0, 0, 1, 'dontknowyou_1', 0, 0, 9, 3019, '@theme_park_rebel/quest_details:rebel_hideout_9', 0, 0, 0, 0, '', 0, 0, '@theme_park_rebel/quest_details:rebel_hideout_return'),
  (310, 103, 2, 'kill', 14011, 'Iris', 0, 0, 0, 1, '', 0, 0, 0, 0, '@theme_park_rebel/quest_details:rebel_hideout_10', 0, 0, 0, 0, '', 0, 0, '@theme_park_rebel/quest_details:rebel_hideout_return'),
  (311, 103, 3, 'take', 14012, 'General Graise', 14013, 1, 0, 1, '', 9, 3030, 0, 0, '@theme_park_rebel/quest_details:rebel_hideout_11', 0, 14014, 1, 0, '', 53, 0, '@theme_park_rebel/quest_details:rebel_hideout_return'),
  (312, 103, 4, 'kill', 14015, 'General Boize', 14001, 4, 0, 1, '', 0, 0, 0, 0, '@theme_park_rebel/quest_details:rebel_hideout_12', 0, 0, 0, 0, '', 0, 0, '@theme_park_rebel/quest_details:rebel_hideout_return'),
  (313, 103, 5, 'take', 14016, 'Officer Emil', 14001, 2, 0, 1, '', 9, 3029, 0, 0, '@theme_park_rebel/quest_details:rebel_hideout_13', 0, 0, 0, 0, '', 54, 0, '@theme_park_rebel/quest_details:rebel_hideout_return'),
  (314, 104, 1, 'escort', 14017, 'Deasie A''Fresel', 14001, 2, 0, 1, 'dontknowyou_1', 0, 0, 0, 0, '@theme_park_rebel/quest_details:rebel_hideout_14', 0, 0, 0, 0, '', 0, 0, '@theme_park_rebel/quest_details:rebel_hideout_return'),
  (315, 104, 2, 'escort', 14018, 'Officer Tennelt', 0, 0, 0, 1, 'dontknowyou_2', 0, 0, 0, 0, '@theme_park_rebel/quest_details:rebel_hideout_15', 0, 0, 0, 0, '', 0, 0, '@theme_park_rebel/quest_details:rebel_hideout_return'),
  (316, 104, 3, 'escort', 14019, 'the Advocate', 14001, 2, 0, 1, 'dontknowyou_3', 0, 0, 0, 0, '@theme_park_rebel/quest_details:rebel_hideout_16', 0, 0, 0, 0, '', 0, 0, '@theme_park_rebel/quest_details:rebel_hideout_return'),
  (317, 104, 4, 'deliver', 14020, 'Fnast', 0, 0, 0, 1, 'dontknowyou_4', 0, 0, 9, 3019, '@theme_park_rebel/quest_details:rebel_hideout_17', 0, 0, 0, 0, 'notit_4', 0, 0, '@theme_park_rebel/quest_details:rebel_hideout_return'),
  (318, 104, 5, 'escort', 14021, 'an Imperial commander', 14001, 2, 0, 1, 'dontknowyou_5', 0, 0, 0, 0, '@theme_park_rebel/quest_details:rebel_hideout_18', 0, 0, 0, 0, '', 0, 0, '@theme_park_rebel/quest_details:rebel_hideout_return'),
  (319, 105, 1, 'escort', 14022, 'an engineer', 0, 0, 0, 1, 'dontknowyou_1', 0, 0, 0, 0, '@theme_park_rebel/quest_details:rebel_hideout_19', 0, 0, 0, 0, '', 0, 0, '@theme_park_rebel/quest_details:rebel_hideout_return'),
  (320, 105, 2, 'kill', 14023, '', 0, 0, 0, 1, '', 0, 0, 0, 0, '@theme_park_rebel/quest_details:rebel_hideout_20', 0, 0, 0, 0, '', 0, 0, '@theme_park_rebel/quest_details:rebel_hideout_return'),
  (321, 105, 3, 'kill', 14024, '', 0, 0, 0, 1, '', 0, 0, 0, 0, '@theme_park_rebel/quest_details:rebel_hideout_21', 0, 0, 0, 0, '', 0, 0, '@theme_park_rebel/quest_details:rebel_hideout_return'),
  (322, 105, 4, 'deliver', 14025, 'a trader', 0, 0, 0, 1, 'dontknowyou_4', 9, 3025, 0, 0, '@theme_park_rebel/quest_details:rebel_hideout_22', 0, 0, 0, 0, '', 44, 0, '@theme_park_rebel/quest_details:rebel_hideout_return'),
  (323, 106, 1, 'escort', 14026, 'E''Dycu', 0, 0, 0, 1, 'dontknowyou_1', 0, 0, 0, 0, '@theme_park_rebel/quest_details:rebel_hideout_23', 0, 0, 0, 0, '', 0, 0, '@theme_park_rebel/quest_details:rebel_hideout_return'),
  (324, 106, 2, 'take', 14027, '', 14027, 2, 0, 1, '', 9, 3276, 0, 0, '@theme_park_rebel/quest_details:rebel_hideout_24', 0, 0, 0, 0, '', 53, 0, '@theme_park_rebel/quest_details:rebel_hideout_return'),
  (325, 106, 3, 'kill', 14028, 'the bandit leader', 14029, 4, 0, 1, '', 0, 0, 0, 0, '@theme_park_rebel/quest_details:rebel_hideout_25', 0, 0, 0, 0, '', 0, 0, '@theme_park_rebel/quest_details:rebel_hideout_return'),
  (326, 106, 4, 'escort', 14030, 'Han''s friend', 14001, 2, 0, 1, 'dontknowyou_4', 0, 0, 0, 0, '@theme_park_rebel/quest_details:rebel_hideout_26', 0, 0, 0, 0, '', 0, 0, '@theme_park_rebel/quest_details:rebel_hideout_return'),
  (327, 106, 5, 'deliver', 14031, 'Nateba Kerr', 0, 0, 0, 1, 'dontknowyou_5', 0, 0, 9, 3015, '@theme_park_rebel/quest_details:rebel_hideout_27', 0, 0, 0, 0, 'notit_5', 0, 0, '@theme_park_rebel/quest_details:rebel_hideout_return'),
  (328, 107, 1, 'kill', 14001, '', 14001, 2, 0, 1, '', 0, 0, 0, 0, '@theme_park_rebel/quest_details:rebel_hideout_28', 0, 0, 0, 0, '', 0, 0, '@theme_park_rebel/quest_details:rebel_hideout_return'),
  (329, 107, 2, 'take', 14032, 'a disgruntled citizen', 0, 0, 0, 1, '', 9, 3019, 0, 0, '@theme_park_rebel/quest_details:rebel_hideout_29', 0, 0, 0, 0, '', 53, 0, '@theme_park_rebel/quest_details:rebel_hideout_return'),
  (330, 107, 3, 'deliver', 14033, 'Teria Alessie', 0, 0, 0, 1, 'dontknowyou_3', 0, 0, 9, 3019, '@theme_park_rebel/quest_details:rebel_hideout_30', 0, 0, 0, 0, 'notit_3', 0, 0, '@theme_park_rebel/quest_details:rebel_hideout_return'),
  (331, 107, 4, 'deliver', 14034, 'Jeremes Kelton', 14001, 2, 0, 1, 'dontknowyou_4', 0, 0, 9, 3019, '@theme_park_rebel/quest_details:rebel_hideout_31', 0, 0, 0, 0, 'notit_4', 0, 0, '@theme_park_rebel/quest_details:rebel_hideout_return'),
  (332, 107, 5, 'kill', 14001, '', 14001, 2, 0, 1, '', 0, 0, 0, 0, '@theme_park_rebel/quest_details:rebel_hideout_32', 0, 0, 0, 0, '', 0, 0, '@theme_park_rebel/quest_details:rebel_hideout_return'),
  (333, 108, 1, 'deliver', 14035, 'a Bothan spy', 0, 0, 0, 1, 'dontknowyou_1', 0, 0, 9, 3019, '@theme_park_rebel/quest_details:rebel_hideout_33', 0, 0, 0, 0, '', 0, 0, '@theme_park_rebel/quest_details:rebel_hideout_return'),
  (334, 108, 2, 'kill', 14002, 'Strike Team Leader', 14001, 2, 0, 1, '', 0, 0, 0, 0, '@theme_park_rebel/quest_details:rebel_hideout_34', 0, 0, 0, 0, '', 0, 0, '@theme_park_rebel/quest_details:rebel_hideout_return'),
  (335, 108, 3, 'escort', 14036, 'Captain Altapi T''mman', 0, 0, 0, 1, 'dontknowyou_3', 0, 0, 0, 0, '@theme_park_rebel/quest_details:rebel_hidout_35', 0, 0, 0, 0, '', 0, 0, '@theme_park_rebel/quest_details:rebel_hideout_return'),
  (336, 108, 4, 'kill', 14001, '', 14001, 2, 0, 1, '', 0, 0, 0, 0, '@theme_park_rebel/quest_details:rebel_hideout_36', 0, 0, 0, 0, '', 0, 0, '@theme_park_rebel/quest_details:rebel_hideout_return'),
  (337, 108, 5, 'escort', 14037, 'an engineer', 14001, 2, 0, 1, 'dontknowyou_5', 0, 0, 0, 0, '@theme_park_rebel/quest_details:rebel_hideout_37', 0, 0, 0, 0, '', 0, 0, '@theme_park_rebel/quest_details:rebel_hideout_return'),
  (338, 108, 6, 'take', 14038, 'an Imperial General', 14001, 2, 0, 1, '', 9, 3019, 0, 0, '@theme_park_rebel/quest_details:rebel_hideout_38', 0, 0, 0, 0, '', 62, 0, '@theme_park_rebel/quest_details:rebel_hideout_return'),
  (339, 109, 1, 'kill', 14001, '', 14001, 2, 0, 1, '', 0, 0, 0, 0, '@theme_park_rebel/quest_details:rebel_hideout_39', 0, 0, 0, 0, '', 0, 0, '@theme_park_rebel/quest_details:rebel_hideout_return'),
  (340, 109, 2, 'escort', 14039, 'a Rebel spy', 0, 0, 0, 1, 'otherescort', 0, 0, 0, 0, '@theme_park_rebel/quest_details:rebel_hideout_40', 0, 0, 0, 0, '', 0, 0, '@theme_park_rebel/quest_details:rebel_hideout_return'),
  (341, 109, 3, 'kill', 14001, '', 14001, 2, 0, 1, '', 0, 0, 0, 0, '@theme_park_rebel/quest_details:rebel_hideout_41', 0, 0, 0, 0, '', 0, 0, '@theme_park_rebel/quest_details:rebel_hideout_return'),
  (342, 109, 4, 'deliver', 14040, 'Nateba Kurr', 0, 0, 0, 1, 'dontknowyou_4', 0, 0, 9, 3019, '@theme_park_rebel/quest_details:rebel_hideout_42', 0, 0, 0, 0, 'notit_4', 0, 0, '@theme_park_rebel/quest_details:rebel_hideout_return'),
  (343, 109, 5, 'deliver', 14041, 'a pilot', 0, 0, 0, 1, 'dontknowyou_5', 0, 0, 9, 3019, '@theme_park_rebel/quest_details:rebel_hideout_43', 0, 0, 0, 0, 'notit_5', 0, 0, '@theme_park_rebel/quest_details:rebel_hideout_return'),
  (344, 110, 1, 'escort', 14042, 'Supervisor', 0, 0, 0, 1, 'dontknowyou_1', 0, 0, 0, 0, '@theme_park_rebel/quest_details:rebel_hideout_44', 0, 0, 0, 0, '', 0, 0, '@theme_park_rebel/quest_details:rebel_hideout_return'),
  (345, 110, 2, 'take', 14044, 'a big creature', 0, 0, 0, 0, '', 9, 3009, 0, 0, '@theme_park_rebel/quest_details:rebel_hideout_45', 0, 0, 0, 0, '', 53, 0, '@theme_park_rebel/quest_details:rebel_hideout_return'),
  (346, 110, 3, 'escort', 14043, 'Expedition Team Member', 0, 0, 0, 1, 'dontknowyou_3', 0, 0, 0, 0, '@theme_park_rebel/quest_details:rebel_hideout_46', 0, 0, 0, 0, '', 0, 0, '@theme_park_rebel/quest_details:rebel_hideout_return'),
  (347, 110, 4, 'take', 14045, '', 0, 0, 0, 0, '', 9, 3016, 0, 0, '@theme_park_rebel/quest_details:rebel_hideout_47', 0, 0, 0, 0, '', 54, 0, '@theme_park_rebel/quest_details:rebel_hideout_return'),
  (348, 110, 5, 'deliver', 14046, 'Tribe Member', 0, 0, 0, 1, 'dontknowyou_5', 0, 0, 9, 3016, '@theme_park_rebel/quest_details:rebel_hideout_48', 0, 0, 0, 0, 'notit_5', 0, 0, '@theme_park_rebel/quest_details:rebel_hideout_return');

INSERT IGNORE INTO quest_rewards (quest_id, step, place, kind, what, item_family, item_type, amount, one_of, bundle) VALUES
  (301, 2, 0, 'credits', '', 0, 0, 50, 0, 0),
  (302, 2, 0, 'credits', '', 0, 0, 100, 0, 0),
  (303, 2, 0, 'credits', '', 0, 0, 150, 0, 0),
  (303, 2, 1, 'faction', 'rebel', 0, 0, 50, 0, 0),
  (304, 2, 0, 'credits', '', 0, 0, 150, 0, 0),
  (304, 2, 1, 'faction', 'rebel', 0, 0, 50, 0, 0),
  (304, 2, 10, 'item', '', 13, 3504, 5, 1, 0),
  (304, 2, 11, 'item', '', 13, 6001, 5, 1, 0),
  (304, 2, 12, 'item', '', 13, 3501, 5, 1, 0),
  (305, 2, 0, 'credits', '', 0, 0, 200, 0, 0),
  (306, 2, 0, 'credits', '', 0, 0, 250, 0, 0),
  (307, 2, 0, 'credits', '', 0, 0, 300, 0, 0),
  (308, 2, 1, 'faction', 'rebel', 0, 0, 75, 0, 0),
  (308, 2, 10, 'item', '', 13, 6004, 5, 1, 0),
  (308, 2, 11, 'item', '', 13, 3505, 5, 1, 0),
  (308, 2, 12, 'item', '', 13, 6005, 5, 1, 0),
  (308, 2, 13, 'item', '', 13, 6006, 5, 1, 0),
  (309, 2, 0, 'credits', '', 0, 0, 350, 0, 0),
  (310, 2, 0, 'credits', '', 0, 0, 400, 0, 0),
  (311, 2, 0, 'credits', '', 0, 0, 450, 0, 0),
  (312, 2, 0, 'credits', '', 0, 0, 500, 0, 0),
  (313, 2, 1, 'faction', 'rebel', 0, 0, 100, 0, 0),
  (313, 2, 10, 'item', '', 7, 1305, 1, 0, 0),
  (314, 2, 0, 'credits', '', 0, 0, 550, 0, 0),
  (315, 2, 0, 'credits', '', 0, 0, 600, 0, 0),
  (316, 2, 0, 'credits', '', 0, 0, 650, 0, 0),
  (317, 2, 0, 'credits', '', 0, 0, 700, 0, 0),
  (318, 2, 1, 'faction', 'rebel', 0, 0, 125, 0, 0),
  (318, 2, 10, 'item', '', 7, 827, 1, 1, 0),
  (318, 2, 11, 'item', '', 7, 1143, 1, 1, 0),
  (318, 2, 12, 'item', '', 7, 675, 1, 1, 0),
  (319, 2, 0, 'credits', '', 0, 0, 750, 0, 0),
  (320, 2, 0, 'credits', '', 0, 0, 800, 0, 0),
  (321, 2, 0, 'credits', '', 0, 0, 850, 0, 0),
  (322, 2, 1, 'faction', 'rebel', 0, 0, 150, 0, 0),
  (322, 2, 10, 'item', '', 5, 272, 1, 0, 0),
  (323, 2, 0, 'credits', '', 0, 0, 900, 0, 0),
  (324, 2, 0, 'credits', '', 0, 0, 950, 0, 0),
  (325, 2, 0, 'credits', '', 0, 0, 1000, 0, 0),
  (326, 2, 0, 'credits', '', 0, 0, 1050, 0, 0),
  (327, 2, 1, 'faction', 'rebel', 0, 0, 175, 0, 0),
  (327, 2, 10, 'item', '', 7, 544, 1, 1, 0),
  (327, 2, 11, 'item', '', 7, 673, 1, 1, 0),
  (327, 2, 12, 'item', '', 7, 801, 1, 1, 0),
  (328, 2, 0, 'credits', '', 0, 0, 1100, 0, 0),
  (329, 2, 0, 'credits', '', 0, 0, 1150, 0, 0),
  (330, 2, 0, 'credits', '', 0, 0, 1200, 0, 0),
  (331, 2, 0, 'credits', '', 0, 0, 1250, 0, 0),
  (332, 2, 1, 'faction', 'rebel', 0, 0, 200, 0, 0),
  (332, 2, 10, 'item', '', 7, 988, 1, 0, 0),
  (333, 2, 0, 'credits', '', 0, 0, 1300, 0, 0),
  (334, 2, 0, 'credits', '', 0, 0, 1350, 0, 0),
  (335, 2, 0, 'credits', '', 0, 0, 1400, 0, 0),
  (336, 2, 0, 'credits', '', 0, 0, 1450, 0, 0),
  (337, 2, 0, 'credits', '', 0, 0, 1500, 0, 0),
  (338, 2, 1, 'faction', 'rebel', 0, 0, 225, 0, 0),
  (338, 2, 10, 'item', '', 9, 3567, 1, 1, 0),
  (338, 2, 11, 'item', '', 9, 3569, 1, 1, 0),
  (339, 2, 0, 'credits', '', 0, 0, 1550, 0, 0),
  (340, 2, 0, 'credits', '', 0, 0, 1600, 0, 0),
  (341, 2, 0, 'credits', '', 0, 0, 1650, 0, 0),
  (342, 2, 0, 'credits', '', 0, 0, 1700, 0, 0),
  (343, 2, 1, 'faction', 'rebel', 0, 0, 250, 0, 0),
  (343, 2, 10, 'item', '', 10, 2560, 1, 1, 0),
  (343, 2, 11, 'item', '', 10, 2632, 1, 1, 0),
  (344, 2, 0, 'credits', '', 0, 0, 1750, 0, 0),
  (345, 2, 0, 'credits', '', 0, 0, 1800, 0, 0),
  (346, 2, 0, 'credits', '', 0, 0, 1850, 0, 0),
  (347, 2, 0, 'credits', '', 0, 0, 1900, 0, 0),
  (348, 2, 0, 'credits', '', 0, 0, 1950, 0, 0),
  (348, 2, 1, 'faction', 'rebel', 0, 0, 300, 0, 0),
  (348, 2, 10, 'item', '', 9, 3565, 1, 0, 0),
  (348, 2, 2, 'badge', 'bdg_thm_park_rebel_badge', 0, 0, 1, 0, 0);

INSERT IGNORE INTO quest_series_rooms (series, cell_id, giver_id, warning, door_x, door_y, door_z, members_only, outside) VALUES
  ('rebel_hideout', 8555471, 0, '@theme_park_rebel/warning:foyer1', -6520.9, 398.9, 5975.5, 1, 1),
  ('rebel_hideout', 8555482, 0, '@theme_park_rebel/warning:foyer1', -6525.2, 404.9, 5986.2, 1, 1),
  ('rebel_hideout', 3465388, 108, '@theme_park_rebel/warning:dodonna', -8.3, 0, -23, 0, 0),
  ('rebel_hideout', 3465390, 109, '@theme_park_rebel/warning:luke', -5.4, -6, -35.5, 0, 0);

