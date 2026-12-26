-- The jobs in Jabba's palace (docs/JABBA.md), written by tools/reference/jabba_sql.py: edit that, not
-- this. What the givers say and the course of the jobs are the client's (keys only). Pay, standing,
-- things and how strong the enemies are: Reconstructed, from guides and player reports of 2004 and
-- April 2005. Places are chosen anew for each job.
--
-- Needs migrations 230, 240 and 241. Safe to run twice; without it the palace is as it was.
USE swganh;

-- who is there; the rest of what they are is that of the kind they go by
INSERT IGNORE INTO non_persistent_npcs (id, family, species_id, loot_group_id, type, stf_variable_id, stf_file_id, level, faction, posture, moodID, state, scale)
  SELECT 12600, family, species_id, loot_group_id, type, 'tusken_raid_leader', stf_file_id, level, faction, posture, moodID, state, scale FROM non_persistent_npcs WHERE id = 10022;
INSERT INTO non_persistent_npc_attributes (npc_id, attribute_id, value, `order`)
  SELECT 12600, a.attribute_id, CASE t.name WHEN 'creature_ham_min' THEN 5200 WHEN 'creature_ham_max' THEN 5400 WHEN 'creature_is_aggressive' THEN 0 WHEN 'creature_is_roaming' THEN 0 WHEN 'stalking' THEN 0 ELSE IF(t.name IN ('creature_health', 'creature_action', 'creature_mind', 'creature_constitution', 'creature_focus', 'creature_quickness', 'creature_stamina', 'creature_strength', 'creature_willpower'), 5300, a.value) END, a.`order`
    FROM non_persistent_npc_attributes a INNER JOIN attributes t ON (t.id = a.attribute_id)
   WHERE a.npc_id = 10022 AND NOT EXISTS (SELECT 1 FROM non_persistent_npc_attributes b WHERE b.npc_id = 12600);
INSERT IGNORE INTO non_persistent_npcs (id, family, species_id, loot_group_id, type, stf_variable_id, stf_file_id, level, faction, posture, moodID, state, scale)
  SELECT 12601, family, species_id, loot_group_id, type, 'tusken_raider', stf_file_id, level, faction, posture, moodID, state, scale FROM non_persistent_npcs WHERE id = 10020;
INSERT INTO non_persistent_npc_attributes (npc_id, attribute_id, value, `order`)
  SELECT 12601, a.attribute_id, CASE t.name WHEN 'creature_ham_min' THEN 4400 WHEN 'creature_ham_max' THEN 4500 WHEN 'creature_is_aggressive' THEN 0 WHEN 'creature_is_roaming' THEN 0 WHEN 'stalking' THEN 0 ELSE IF(t.name IN ('creature_health', 'creature_action', 'creature_mind', 'creature_constitution', 'creature_focus', 'creature_quickness', 'creature_stamina', 'creature_strength', 'creature_willpower'), 4450, a.value) END, a.`order`
    FROM non_persistent_npc_attributes a INNER JOIN attributes t ON (t.id = a.attribute_id)
   WHERE a.npc_id = 10020 AND NOT EXISTS (SELECT 1 FROM non_persistent_npc_attributes b WHERE b.npc_id = 12601);
INSERT IGNORE INTO non_persistent_npcs (id, family, species_id, loot_group_id, type, stf_variable_id, stf_file_id, level, faction, posture, moodID, state, scale)
  SELECT 12602, family, species_id, loot_group_id, type, stf_variable_id, stf_file_id, level, faction, posture, moodID, state, scale FROM non_persistent_npcs WHERE id = 10029;
INSERT INTO non_persistent_npc_attributes (npc_id, attribute_id, value, `order`)
  SELECT 12602, a.attribute_id, CASE t.name WHEN 'creature_ham_min' THEN 3400 WHEN 'creature_ham_max' THEN 3500 WHEN 'creature_is_aggressive' THEN 0 WHEN 'creature_is_roaming' THEN 0 WHEN 'stalking' THEN 0 ELSE IF(t.name IN ('creature_health', 'creature_action', 'creature_mind', 'creature_constitution', 'creature_focus', 'creature_quickness', 'creature_stamina', 'creature_strength', 'creature_willpower'), 3450, a.value) END, a.`order`
    FROM non_persistent_npc_attributes a INNER JOIN attributes t ON (t.id = a.attribute_id)
   WHERE a.npc_id = 10029 AND NOT EXISTS (SELECT 1 FROM non_persistent_npc_attributes b WHERE b.npc_id = 12602);
INSERT IGNORE INTO non_persistent_npcs (id, family, species_id, loot_group_id, type, stf_variable_id, stf_file_id, level, faction, posture, moodID, state, scale)
  SELECT 12603, family, species_id, loot_group_id, type, stf_variable_id, stf_file_id, level, faction, posture, moodID, state, scale FROM non_persistent_npcs WHERE id = 7046;
INSERT INTO non_persistent_npc_attributes (npc_id, attribute_id, value, `order`)
  SELECT 12603, a.attribute_id, CASE t.name WHEN 'creature_ham_min' THEN 3000 WHEN 'creature_ham_max' THEN 3150 WHEN 'creature_is_aggressive' THEN 0 WHEN 'creature_is_roaming' THEN 0 WHEN 'stalking' THEN 0 ELSE IF(t.name IN ('creature_health', 'creature_action', 'creature_mind', 'creature_constitution', 'creature_focus', 'creature_quickness', 'creature_stamina', 'creature_strength', 'creature_willpower'), 3075, a.value) END, a.`order`
    FROM non_persistent_npc_attributes a INNER JOIN attributes t ON (t.id = a.attribute_id)
   WHERE a.npc_id = 7046 AND NOT EXISTS (SELECT 1 FROM non_persistent_npc_attributes b WHERE b.npc_id = 12603);
INSERT IGNORE INTO non_persistent_npcs (id, family, species_id, loot_group_id, type, stf_variable_id, stf_file_id, level, faction, posture, moodID, state, scale)
  SELECT 12604, family, species_id, loot_group_id, type, stf_variable_id, stf_file_id, level, faction, posture, moodID, state, scale FROM non_persistent_npcs WHERE id = 10028;
INSERT INTO non_persistent_npc_attributes (npc_id, attribute_id, value, `order`)
  SELECT 12604, a.attribute_id, CASE t.name WHEN 'creature_ham_min' THEN 300 WHEN 'creature_ham_max' THEN 330 WHEN 'creature_is_aggressive' THEN 0 WHEN 'creature_is_roaming' THEN 0 WHEN 'stalking' THEN 0 ELSE IF(t.name IN ('creature_health', 'creature_action', 'creature_mind', 'creature_constitution', 'creature_focus', 'creature_quickness', 'creature_stamina', 'creature_strength', 'creature_willpower'), 315, a.value) END, a.`order`
    FROM non_persistent_npc_attributes a INNER JOIN attributes t ON (t.id = a.attribute_id)
   WHERE a.npc_id = 10028 AND NOT EXISTS (SELECT 1 FROM non_persistent_npc_attributes b WHERE b.npc_id = 12604);
INSERT IGNORE INTO non_persistent_npcs (id, family, species_id, loot_group_id, type, stf_variable_id, stf_file_id, level, faction, posture, moodID, state, scale)
  SELECT 12605, family, species_id, loot_group_id, type, stf_variable_id, stf_file_id, level, faction, posture, moodID, state, scale FROM non_persistent_npcs WHERE id = 7043;
INSERT INTO non_persistent_npc_attributes (npc_id, attribute_id, value, `order`)
  SELECT 12605, a.attribute_id, CASE t.name WHEN 'creature_ham_min' THEN 3250 WHEN 'creature_ham_max' THEN 3350 WHEN 'creature_is_aggressive' THEN 0 WHEN 'creature_is_roaming' THEN 0 WHEN 'stalking' THEN 0 ELSE IF(t.name IN ('creature_health', 'creature_action', 'creature_mind', 'creature_constitution', 'creature_focus', 'creature_quickness', 'creature_stamina', 'creature_strength', 'creature_willpower'), 3300, a.value) END, a.`order`
    FROM non_persistent_npc_attributes a INNER JOIN attributes t ON (t.id = a.attribute_id)
   WHERE a.npc_id = 7043 AND NOT EXISTS (SELECT 1 FROM non_persistent_npc_attributes b WHERE b.npc_id = 12605);
INSERT IGNORE INTO non_persistent_npcs (id, family, species_id, loot_group_id, type, stf_variable_id, stf_file_id, level, faction, posture, moodID, state, scale)
  SELECT 12606, family, species_id, loot_group_id, type, stf_variable_id, stf_file_id, level, faction, posture, moodID, state, scale FROM non_persistent_npcs WHERE id = 3618;
INSERT INTO non_persistent_npc_attributes (npc_id, attribute_id, value, `order`)
  SELECT 12606, a.attribute_id, CASE t.name WHEN 'creature_ham_min' THEN 1900 WHEN 'creature_ham_max' THEN 2000 WHEN 'creature_is_aggressive' THEN 0 WHEN 'creature_is_roaming' THEN 0 WHEN 'stalking' THEN 0 ELSE IF(t.name IN ('creature_health', 'creature_action', 'creature_mind', 'creature_constitution', 'creature_focus', 'creature_quickness', 'creature_stamina', 'creature_strength', 'creature_willpower'), 1950, a.value) END, a.`order`
    FROM non_persistent_npc_attributes a INNER JOIN attributes t ON (t.id = a.attribute_id)
   WHERE a.npc_id = 3618 AND NOT EXISTS (SELECT 1 FROM non_persistent_npc_attributes b WHERE b.npc_id = 12606);
INSERT IGNORE INTO non_persistent_npcs (id, family, species_id, loot_group_id, type, stf_variable_id, stf_file_id, level, faction, posture, moodID, state, scale)
  SELECT 12607, family, species_id, loot_group_id, type, stf_variable_id, stf_file_id, 10, faction, posture, moodID, state, scale FROM non_persistent_npcs WHERE id = 11024;
INSERT INTO non_persistent_npc_attributes (npc_id, attribute_id, value, `order`)
  SELECT 12607, a.attribute_id, CASE t.name WHEN 'creature_ham_min' THEN 580 WHEN 'creature_ham_max' THEN 620 WHEN 'creature_is_aggressive' THEN 0 WHEN 'creature_is_roaming' THEN 0 WHEN 'stalking' THEN 0 ELSE IF(t.name IN ('creature_health', 'creature_action', 'creature_mind', 'creature_constitution', 'creature_focus', 'creature_quickness', 'creature_stamina', 'creature_strength', 'creature_willpower'), 600, a.value) END, a.`order`
    FROM non_persistent_npc_attributes a INNER JOIN attributes t ON (t.id = a.attribute_id)
   WHERE a.npc_id = 11024 AND NOT EXISTS (SELECT 1 FROM non_persistent_npc_attributes b WHERE b.npc_id = 12607);
INSERT IGNORE INTO non_persistent_npcs (id, family, species_id, loot_group_id, type, stf_variable_id, stf_file_id, level, faction, posture, moodID, state, scale)
  SELECT 12608, family, species_id, loot_group_id, 'object/mobile/shared_dressed_commoner_tatooine_bith_male_01.iff', stf_variable_id, stf_file_id, level, faction, posture, moodID, state, scale FROM non_persistent_npcs WHERE id = 7039;
INSERT INTO non_persistent_npc_attributes (npc_id, attribute_id, value, `order`)
  SELECT 12608, a.attribute_id, CASE t.name WHEN 'creature_ham_min' THEN 120 WHEN 'creature_ham_max' THEN 124 WHEN 'creature_is_aggressive' THEN 0 WHEN 'creature_is_roaming' THEN 0 WHEN 'stalking' THEN 0 ELSE IF(t.name IN ('creature_health', 'creature_action', 'creature_mind', 'creature_constitution', 'creature_focus', 'creature_quickness', 'creature_stamina', 'creature_strength', 'creature_willpower'), 122, a.value) END, a.`order`
    FROM non_persistent_npc_attributes a INNER JOIN attributes t ON (t.id = a.attribute_id)
   WHERE a.npc_id = 7039 AND NOT EXISTS (SELECT 1 FROM non_persistent_npc_attributes b WHERE b.npc_id = 12608);
INSERT IGNORE INTO non_persistent_npcs (id, family, species_id, loot_group_id, type, stf_variable_id, stf_file_id, level, faction, posture, moodID, state, scale)
  SELECT 12609, family, species_id, loot_group_id, 'object/mobile/shared_dewback_hue.iff', stf_variable_id, stf_file_id, 21, faction, posture, moodID, state, scale FROM non_persistent_npcs WHERE id = 5005;
INSERT INTO non_persistent_npc_attributes (npc_id, attribute_id, value, `order`)
  SELECT 12609, a.attribute_id, CASE t.name WHEN 'creature_ham_min' THEN 5900 WHEN 'creature_ham_max' THEN 6500 WHEN 'creature_is_aggressive' THEN 0 WHEN 'creature_is_roaming' THEN 0 WHEN 'stalking' THEN 0 ELSE IF(t.name IN ('creature_health', 'creature_action', 'creature_mind', 'creature_constitution', 'creature_focus', 'creature_quickness', 'creature_stamina', 'creature_strength', 'creature_willpower'), 6200, a.value) END, a.`order`
    FROM non_persistent_npc_attributes a INNER JOIN attributes t ON (t.id = a.attribute_id)
   WHERE a.npc_id = 5005 AND NOT EXISTS (SELECT 1 FROM non_persistent_npc_attributes b WHERE b.npc_id = 12609);
INSERT IGNORE INTO non_persistent_npcs (id, family, species_id, loot_group_id, type, stf_variable_id, stf_file_id, level, faction, posture, moodID, state, scale)
  SELECT 12610, family, species_id, loot_group_id, type, stf_variable_id, stf_file_id, level, faction, posture, moodID, state, scale FROM non_persistent_npcs WHERE id = 11025;
INSERT INTO non_persistent_npc_attributes (npc_id, attribute_id, value, `order`)
  SELECT 12610, a.attribute_id, CASE t.name WHEN 'creature_ham_min' THEN 10000 WHEN 'creature_ham_max' THEN 10400 WHEN 'creature_is_aggressive' THEN 0 WHEN 'creature_is_roaming' THEN 0 WHEN 'stalking' THEN 0 ELSE IF(t.name IN ('creature_health', 'creature_action', 'creature_mind', 'creature_constitution', 'creature_focus', 'creature_quickness', 'creature_stamina', 'creature_strength', 'creature_willpower'), 10200, a.value) END, a.`order`
    FROM non_persistent_npc_attributes a INNER JOIN attributes t ON (t.id = a.attribute_id)
   WHERE a.npc_id = 11025 AND NOT EXISTS (SELECT 1 FROM non_persistent_npc_attributes b WHERE b.npc_id = 12610);
INSERT IGNORE INTO non_persistent_npcs (id, family, species_id, loot_group_id, type, stf_variable_id, stf_file_id, level, faction, posture, moodID, state, scale)
  SELECT 12611, family, species_id, loot_group_id, 'object/mobile/shared_dressed_bountyhunter_trainer_01.iff', 'bounty_hunter', stf_file_id, 18, faction, posture, moodID, state, scale FROM non_persistent_npcs WHERE id = 7612;
INSERT INTO non_persistent_npc_attributes (npc_id, attribute_id, value, `order`)
  SELECT 12611, a.attribute_id, CASE t.name WHEN 'creature_ham_min' THEN 6400 WHEN 'creature_ham_max' THEN 6500 WHEN 'creature_is_aggressive' THEN 0 WHEN 'creature_is_roaming' THEN 0 WHEN 'stalking' THEN 0 ELSE IF(t.name IN ('creature_health', 'creature_action', 'creature_mind', 'creature_constitution', 'creature_focus', 'creature_quickness', 'creature_stamina', 'creature_strength', 'creature_willpower'), 6450, a.value) END, a.`order`
    FROM non_persistent_npc_attributes a INNER JOIN attributes t ON (t.id = a.attribute_id)
   WHERE a.npc_id = 7612 AND NOT EXISTS (SELECT 1 FROM non_persistent_npc_attributes b WHERE b.npc_id = 12611);
INSERT IGNORE INTO non_persistent_npcs (id, family, species_id, loot_group_id, type, stf_variable_id, stf_file_id, level, faction, posture, moodID, state, scale)
  SELECT 12612, family, species_id, loot_group_id, type, stf_variable_id, stf_file_id, level, faction, posture, moodID, state, scale FROM non_persistent_npcs WHERE id = 7039;
INSERT INTO non_persistent_npc_attributes (npc_id, attribute_id, value, `order`)
  SELECT 12612, a.attribute_id, CASE t.name WHEN 'creature_ham_min' THEN 190 WHEN 'creature_ham_max' THEN 200 WHEN 'creature_is_aggressive' THEN 0 WHEN 'creature_is_roaming' THEN 0 WHEN 'stalking' THEN 0 ELSE IF(t.name IN ('creature_health', 'creature_action', 'creature_mind', 'creature_constitution', 'creature_focus', 'creature_quickness', 'creature_stamina', 'creature_strength', 'creature_willpower'), 195, a.value) END, a.`order`
    FROM non_persistent_npc_attributes a INNER JOIN attributes t ON (t.id = a.attribute_id)
   WHERE a.npc_id = 7039 AND NOT EXISTS (SELECT 1 FROM non_persistent_npc_attributes b WHERE b.npc_id = 12612);
INSERT IGNORE INTO non_persistent_npcs (id, family, species_id, loot_group_id, type, stf_variable_id, stf_file_id, level, faction, posture, moodID, state, scale)
  SELECT 12613, family, species_id, loot_group_id, 'object/mobile/shared_dressed_criminal_assassin_human_male_01.iff', stf_variable_id, stf_file_id, level, faction, posture, moodID, state, scale FROM non_persistent_npcs WHERE id = 7046;
INSERT INTO non_persistent_npc_attributes (npc_id, attribute_id, value, `order`)
  SELECT 12613, a.attribute_id, CASE t.name WHEN 'creature_ham_min' THEN 880 WHEN 'creature_ham_max' THEN 900 WHEN 'creature_is_aggressive' THEN 0 WHEN 'creature_is_roaming' THEN 0 WHEN 'stalking' THEN 0 ELSE IF(t.name IN ('creature_health', 'creature_action', 'creature_mind', 'creature_constitution', 'creature_focus', 'creature_quickness', 'creature_stamina', 'creature_strength', 'creature_willpower'), 890, a.value) END, a.`order`
    FROM non_persistent_npc_attributes a INNER JOIN attributes t ON (t.id = a.attribute_id)
   WHERE a.npc_id = 7046 AND NOT EXISTS (SELECT 1 FROM non_persistent_npc_attributes b WHERE b.npc_id = 12613);
INSERT IGNORE INTO non_persistent_npcs (id, family, species_id, loot_group_id, type, stf_variable_id, stf_file_id, level, faction, posture, moodID, state, scale)
  SELECT 12614, family, species_id, loot_group_id, 'object/mobile/shared_dressed_bountyhunter_trainer_02.iff', 'bounty_hunter', stf_file_id, 14, faction, posture, moodID, state, scale FROM non_persistent_npcs WHERE id = 7612;
INSERT INTO non_persistent_npc_attributes (npc_id, attribute_id, value, `order`)
  SELECT 12614, a.attribute_id, CASE t.name WHEN 'creature_ham_min' THEN 2900 WHEN 'creature_ham_max' THEN 2950 WHEN 'creature_is_aggressive' THEN 0 WHEN 'creature_is_roaming' THEN 0 WHEN 'stalking' THEN 0 ELSE IF(t.name IN ('creature_health', 'creature_action', 'creature_mind', 'creature_constitution', 'creature_focus', 'creature_quickness', 'creature_stamina', 'creature_strength', 'creature_willpower'), 2925, a.value) END, a.`order`
    FROM non_persistent_npc_attributes a INNER JOIN attributes t ON (t.id = a.attribute_id)
   WHERE a.npc_id = 7612 AND NOT EXISTS (SELECT 1 FROM non_persistent_npc_attributes b WHERE b.npc_id = 12614);
INSERT IGNORE INTO non_persistent_npcs (id, family, species_id, loot_group_id, type, stf_variable_id, stf_file_id, level, faction, posture, moodID, state, scale)
  SELECT 12615, family, species_id, loot_group_id, 'object/mobile/shared_dressed_commoner_tatooine_devaronian_male_01.iff', stf_variable_id, stf_file_id, level, faction, posture, moodID, state, scale FROM non_persistent_npcs WHERE id = 7046;
INSERT INTO non_persistent_npc_attributes (npc_id, attribute_id, value, `order`)
  SELECT 12615, a.attribute_id, CASE t.name WHEN 'creature_ham_min' THEN 3000 WHEN 'creature_ham_max' THEN 3000 WHEN 'creature_is_aggressive' THEN 0 WHEN 'creature_is_roaming' THEN 0 WHEN 'stalking' THEN 0 ELSE IF(t.name IN ('creature_health', 'creature_action', 'creature_mind', 'creature_constitution', 'creature_focus', 'creature_quickness', 'creature_stamina', 'creature_strength', 'creature_willpower'), 3000, a.value) END, a.`order`
    FROM non_persistent_npc_attributes a INNER JOIN attributes t ON (t.id = a.attribute_id)
   WHERE a.npc_id = 7046 AND NOT EXISTS (SELECT 1 FROM non_persistent_npc_attributes b WHERE b.npc_id = 12615);
INSERT IGNORE INTO non_persistent_npcs (id, family, species_id, loot_group_id, type, stf_variable_id, stf_file_id, level, faction, posture, moodID, state, scale)
  SELECT 12616, family, species_id, loot_group_id, 'object/mobile/shared_sirad_far.iff', stf_variable_id, stf_file_id, level, faction, posture, moodID, state, scale FROM non_persistent_npcs WHERE id = 7046;
INSERT INTO non_persistent_npc_attributes (npc_id, attribute_id, value, `order`)
  SELECT 12616, a.attribute_id, CASE t.name WHEN 'creature_ham_min' THEN 3000 WHEN 'creature_ham_max' THEN 3000 WHEN 'creature_is_aggressive' THEN 0 WHEN 'creature_is_roaming' THEN 0 WHEN 'stalking' THEN 0 ELSE IF(t.name IN ('creature_health', 'creature_action', 'creature_mind', 'creature_constitution', 'creature_focus', 'creature_quickness', 'creature_stamina', 'creature_strength', 'creature_willpower'), 3000, a.value) END, a.`order`
    FROM non_persistent_npc_attributes a INNER JOIN attributes t ON (t.id = a.attribute_id)
   WHERE a.npc_id = 7046 AND NOT EXISTS (SELECT 1 FROM non_persistent_npc_attributes b WHERE b.npc_id = 12616);
INSERT IGNORE INTO non_persistent_npcs (id, family, species_id, loot_group_id, type, stf_variable_id, stf_file_id, level, faction, posture, moodID, state, scale)
  SELECT 12617, family, species_id, loot_group_id, 'object/mobile/shared_dressed_commoner_tatooine_sullustan_male_01.iff', stf_variable_id, stf_file_id, level, faction, posture, moodID, state, scale FROM non_persistent_npcs WHERE id = 7046;
INSERT INTO non_persistent_npc_attributes (npc_id, attribute_id, value, `order`)
  SELECT 12617, a.attribute_id, CASE t.name WHEN 'creature_ham_min' THEN 3000 WHEN 'creature_ham_max' THEN 3000 WHEN 'creature_is_aggressive' THEN 0 WHEN 'creature_is_roaming' THEN 0 WHEN 'stalking' THEN 0 ELSE IF(t.name IN ('creature_health', 'creature_action', 'creature_mind', 'creature_constitution', 'creature_focus', 'creature_quickness', 'creature_stamina', 'creature_strength', 'creature_willpower'), 3000, a.value) END, a.`order`
    FROM non_persistent_npc_attributes a INNER JOIN attributes t ON (t.id = a.attribute_id)
   WHERE a.npc_id = 7046 AND NOT EXISTS (SELECT 1 FROM non_persistent_npc_attributes b WHERE b.npc_id = 12617);
INSERT IGNORE INTO non_persistent_npcs (id, family, species_id, loot_group_id, type, stf_variable_id, stf_file_id, level, faction, posture, moodID, state, scale)
  SELECT 12618, family, species_id, loot_group_id, 'object/mobile/shared_dressed_commoner_tatooine_nikto_male_01.iff', stf_variable_id, stf_file_id, level, faction, posture, moodID, state, scale FROM non_persistent_npcs WHERE id = 7046;
INSERT INTO non_persistent_npc_attributes (npc_id, attribute_id, value, `order`)
  SELECT 12618, a.attribute_id, CASE t.name WHEN 'creature_ham_min' THEN 3000 WHEN 'creature_ham_max' THEN 3000 WHEN 'creature_is_aggressive' THEN 0 WHEN 'creature_is_roaming' THEN 0 WHEN 'stalking' THEN 0 ELSE IF(t.name IN ('creature_health', 'creature_action', 'creature_mind', 'creature_constitution', 'creature_focus', 'creature_quickness', 'creature_stamina', 'creature_strength', 'creature_willpower'), 3000, a.value) END, a.`order`
    FROM non_persistent_npc_attributes a INNER JOIN attributes t ON (t.id = a.attribute_id)
   WHERE a.npc_id = 7046 AND NOT EXISTS (SELECT 1 FROM non_persistent_npc_attributes b WHERE b.npc_id = 12618);
INSERT IGNORE INTO non_persistent_npcs (id, family, species_id, loot_group_id, type, stf_variable_id, stf_file_id, level, faction, posture, moodID, state, scale)
  SELECT 12619, family, species_id, loot_group_id, 'object/mobile/shared_dressed_commoner_tatooine_bith_male_02.iff', stf_variable_id, stf_file_id, level, faction, posture, moodID, state, scale FROM non_persistent_npcs WHERE id = 7046;
INSERT INTO non_persistent_npc_attributes (npc_id, attribute_id, value, `order`)
  SELECT 12619, a.attribute_id, CASE t.name WHEN 'creature_ham_min' THEN 3000 WHEN 'creature_ham_max' THEN 3000 WHEN 'creature_is_aggressive' THEN 0 WHEN 'creature_is_roaming' THEN 0 WHEN 'stalking' THEN 0 ELSE IF(t.name IN ('creature_health', 'creature_action', 'creature_mind', 'creature_constitution', 'creature_focus', 'creature_quickness', 'creature_stamina', 'creature_strength', 'creature_willpower'), 3000, a.value) END, a.`order`
    FROM non_persistent_npc_attributes a INNER JOIN attributes t ON (t.id = a.attribute_id)
   WHERE a.npc_id = 7046 AND NOT EXISTS (SELECT 1 FROM non_persistent_npc_attributes b WHERE b.npc_id = 12619);
INSERT IGNORE INTO non_persistent_npcs (id, family, species_id, loot_group_id, type, stf_variable_id, stf_file_id, level, faction, posture, moodID, state, scale)
  SELECT 12620, family, species_id, loot_group_id, 'object/mobile/shared_dressed_criminal_smuggler_human_male_01.iff', stf_variable_id, stf_file_id, level, faction, posture, moodID, state, scale FROM non_persistent_npcs WHERE id = 7046;
INSERT INTO non_persistent_npc_attributes (npc_id, attribute_id, value, `order`)
  SELECT 12620, a.attribute_id, CASE t.name WHEN 'creature_ham_min' THEN 3000 WHEN 'creature_ham_max' THEN 3000 WHEN 'creature_is_aggressive' THEN 0 WHEN 'creature_is_roaming' THEN 0 WHEN 'stalking' THEN 0 ELSE IF(t.name IN ('creature_health', 'creature_action', 'creature_mind', 'creature_constitution', 'creature_focus', 'creature_quickness', 'creature_stamina', 'creature_strength', 'creature_willpower'), 3000, a.value) END, a.`order`
    FROM non_persistent_npc_attributes a INNER JOIN attributes t ON (t.id = a.attribute_id)
   WHERE a.npc_id = 7046 AND NOT EXISTS (SELECT 1 FROM non_persistent_npc_attributes b WHERE b.npc_id = 12620);

-- things
INSERT IGNORE INTO item_types (id, object_string, stf_name, stf_file, stf_detail_name, stf_detail_file, bazaar_category, equipSlots, equipRestrictions, complete, b_isSitable, container) VALUES
  (3500, 'object/tangible/loot/misc/shared_petrified_avian_egg.iff', 'petrified_egg', 'item_n', 'petrified_egg', 'item_d', 8205, '0', 0, 'No', 0, 0),
  (3501, 'object/tangible/component/weapon/shared_projectile_pistol_barrel_quest.iff', 'projectile_pistol_barrel_quest', 'craft_weapon_ingredients_n', 'projectile_pistol_barrel_quest', 'craft_weapon_ingredients_d', 262153, '0', 0, 'No', 0, 0),
  (3502, 'object/tangible/component/weapon/shared_rancor_tooth_quest.iff', 'rancor_tooth_quest', 'craft_weapon_ingredients_n', 'rancor_tooth_quest', 'craft_weapon_ingredients_d', 262152, '0', 0, 'No', 0, 0),
  (3503, 'object/tangible/component/weapon/shared_stock_advanced_quest.iff', 'stock_unit_advanced_quest', 'craft_weapon_ingredients_n', 'stock_unit_advanced_quest', 'craft_weapon_ingredients_d', 262153, '0', 0, 'No', 0, 0),
  (3504, 'object/tangible/component/weapon/shared_blaster_pistol_barrel_quest.iff', 'blaster_pistol_barrel_quest', 'craft_weapon_ingredients_n', 'blaster_pistol_barrel_quest', 'craft_weapon_ingredients_d', 262153, '0', 0, 'No', 0, 0),
  (3505, 'object/tangible/component/weapon/shared_vibro_unit_quest.iff', 'blade_vibro_unit_quest', 'craft_weapon_ingredients_n', 'blade_vibro_unit_quest', 'craft_weapon_ingredients_d', 262152, '0', 0, 'No', 0, 0),
  (3506, 'object/tangible/painting/shared_painting_twilek_f_sm_s01.iff', 'painting_twilek_f', 'frn_n', 'painting_twilek_f', 'frn_d', 8203, '0', 0, 'No', 0, 0),
  (3507, 'object/tangible/painting/shared_painting_twilek_f_sm_s02.iff', 'painting_twilek_f', 'frn_n', 'painting_twilek_f', 'frn_d', 8203, '0', 0, 'No', 0, 0),
  (3508, 'object/tangible/painting/shared_painting_twilek_f_lg_s01.iff', 'painting_twilek_f', 'frn_n', 'painting_twilek_f', 'frn_d', 8203, '0', 0, 'No', 0, 0),
  (3509, 'object/tangible/painting/shared_painting_twilek_f_lg_s02.iff', 'painting_twilek_f', 'frn_n', 'painting_twilek_f', 'frn_d', 8203, '0', 0, 'No', 0, 0),
  (3510, 'object/tangible/painting/shared_painting_rodian_f_ad_01.iff', 'painting_rodian_f_ad_01', 'frn_n', 'painting_rodian_f_ad_01', 'frn_d', 8203, '0', 0, 'No', 0, 0),
  (3511, 'object/tangible/loot/quest/shared_schematic_apron_s01_quest.iff', 'schematic_apron_s01_quest', 'craft_clothing_ingredients_n', 'schematic_apron_s01_quest', 'craft_clothing_ingredients_d', 8205, '0', 0, 'No', 0, 0),
  (3512, 'object/tangible/loot/quest/shared_schematic_dress_s08_quest.iff', 'schematic_dress_s08_quest', 'craft_clothing_ingredients_n', 'schematic_dress_s08_quest', 'craft_clothing_ingredients_d', 8205, '0', 0, 'No', 0, 0),
  (3513, 'object/tangible/loot/quest/shared_schematic_belt_s05_quest.iff', 'schematic_belt_s05_quest', 'craft_clothing_ingredients_n', 'schematic_belt_s05_quest', 'craft_clothing_ingredients_d', 8205, '0', 0, 'No', 0, 0),
  (3514, 'object/tangible/loot/quest/shared_schematic_pistol_fwg5_quest.iff', 'schematic_pistol_fwg5_quest', 'craft_weapon_ingredients_n', 'schematic_pistol_fwg5_quest', 'craft_weapon_ingredients_d', 8205, '0', 0, 'No', 0, 0);

INSERT IGNORE INTO item_family_attribute_defaults (family_id, item_type_id, attribute_id, attribute_value, attribute_value_max, attribute_order, attribute_type)
  SELECT f.family, f.type, a.id, '1', '', 3, 0 FROM (SELECT 9 AS family, 3500 AS type UNION ALL SELECT 9 AS family, 60 AS type UNION ALL SELECT 9 AS family, 2668 AS type UNION ALL SELECT 13 AS family, 3501 AS type UNION ALL SELECT 13 AS family, 3502 AS type UNION ALL SELECT 13 AS family, 3503 AS type UNION ALL SELECT 13 AS family, 3504 AS type UNION ALL SELECT 13 AS family, 3505 AS type UNION ALL SELECT 5 AS family, 3506 AS type UNION ALL SELECT 5 AS family, 3507 AS type UNION ALL SELECT 5 AS family, 3508 AS type UNION ALL SELECT 5 AS family, 3509 AS type UNION ALL SELECT 5 AS family, 3510 AS type UNION ALL SELECT 9 AS family, 3511 AS type UNION ALL SELECT 9 AS family, 3512 AS type UNION ALL SELECT 9 AS family, 3513 AS type UNION ALL SELECT 9 AS family, 3514 AS type) f INNER JOIN attributes a ON (a.name = 'volume');

UPDATE item_types SET stf_name = 'sword_blade_rantok', stf_file = 'weapon_name', stf_detail_name = 'sword_blade_rantok', stf_detail_file = 'weapon_detail' WHERE id = 2668;

-- the battleaxe is as good as one can be made; the Mabari armor adds to two skills (player reports of 2004)
UPDATE item_family_attribute_defaults q INNER JOIN item_family_attribute_defaults n ON (n.family_id = q.family_id AND n.item_type_id = 2272 AND n.attribute_id = q.attribute_id)
  INNER JOIN attributes a ON (a.id = q.attribute_id) SET q.attribute_value = IF(n.attribute_value_max = '' OR a.name LIKE '%cost%' OR a.name LIKE '%speed', n.attribute_value, n.attribute_value_max)
 WHERE q.family_id = 10 AND q.item_type_id = 2558 AND q.attribute_value = '' AND (a.name LIKE '%wpn\_%');
INSERT IGNORE INTO item_family_attribute_defaults (family_id, item_type_id, attribute_id, attribute_value, attribute_value_max, attribute_order, attribute_type)
  SELECT 7, t.type, a.id, IF(a.name LIKE '%stun%', '5', '3'), '', 40, 0 FROM (SELECT 917 AS type UNION ALL SELECT 964 UNION ALL SELECT 1104) t
    INNER JOIN attributes a ON (a.name IN ('cat_skill_mod_bonus.@stat_n:ranged_defense', 'cat_skill_mod_bonus.@stat_n:stun_defense'));

-- what the givers say: seven pages for each job, and what they say besides
INSERT IGNORE INTO conversations (id, description) VALUES
  (140, 'Jabba''s record keeper'),
  (141, 'Jabba''s palace: Reelo Baruk'),
  (142, 'Jabba''s palace: Ree-Yees'),
  (143, 'Jabba''s palace: Ephant Mon'),
  (144, 'Jabba''s palace: Porcellus'),
  (145, 'Jabba''s palace: Barada'),
  (146, 'Jabba''s palace: Bib Fortuna'),
  (147, 'Jabba''s palace: G-5PO');

INSERT IGNORE INTO conversation_options (id, customText, stf_file, stf_variable, event, pageLink) VALUES
  (3400, NULL, 'theme_park_jabba/reelo_baruk', 'player_1_1', 47, 2),
  (3401, NULL, 'theme_park_jabba/reelo_baruk', 'player_2_1', 0, 3),
  (3402, NULL, 'theme_park_jabba/reelo_baruk', 'player_3_1', 0, 4),
  (3403, NULL, 'theme_park_jabba/reelo_baruk', 'player_1_1', 47, 2),
  (3404, NULL, 'theme_park_jabba/reelo_baruk', 'player_2_1', 0, 3),
  (3405, NULL, 'theme_park_jabba/reelo_baruk', 'player_sorry', 0, 25),
  (3406, NULL, 'theme_park_jabba/reelo_baruk', 'player_reset', 48, 26),
  (3407, NULL, 'theme_park_jabba/reelo_baruk', 'player_1_2', 47, 9),
  (3408, NULL, 'theme_park_jabba/reelo_baruk', 'player_2_2', 0, 10),
  (3409, NULL, 'theme_park_jabba/reelo_baruk', 'player_3_2', 0, 11),
  (3410, NULL, 'theme_park_jabba/reelo_baruk', 'player_1_2', 47, 9),
  (3411, NULL, 'theme_park_jabba/reelo_baruk', 'player_2_2', 0, 10),
  (3412, NULL, 'theme_park_jabba/reelo_baruk', 'player_sorry', 0, 25),
  (3413, NULL, 'theme_park_jabba/reelo_baruk', 'player_reset', 48, 26),
  (3414, NULL, 'theme_park_jabba/reelo_baruk', 'player_1_3', 47, 16),
  (3415, NULL, 'theme_park_jabba/reelo_baruk', 'player_2_3', 0, 17),
  (3416, NULL, 'theme_park_jabba/reelo_baruk', 'player_3_3', 0, 18),
  (3417, NULL, 'theme_park_jabba/reelo_baruk', 'player_1_3', 47, 16),
  (3418, NULL, 'theme_park_jabba/reelo_baruk', 'player_2_3', 0, 17),
  (3419, NULL, 'theme_park_jabba/reelo_baruk', 'player_sorry', 0, 25),
  (3420, NULL, 'theme_park_jabba/reelo_baruk', 'player_reset', 48, 26),
  (3421, NULL, 'theme_park_jabba/reelo_baruk', 'player_sorry', 0, 25),
  (3422, NULL, 'theme_park_jabba/reelo_baruk', 'player_reset', 48, 26),
  (3423, NULL, 'theme_park_jabba/ree_yees', 'player_1_1', 47, 2),
  (3424, NULL, 'theme_park_jabba/ree_yees', 'player_2_1', 0, 3),
  (3425, NULL, 'theme_park_jabba/ree_yees', 'player_3_1', 0, 4),
  (3426, NULL, 'theme_park_jabba/ree_yees', 'player_1_1', 47, 2),
  (3427, NULL, 'theme_park_jabba/ree_yees', 'player_2_1', 0, 3),
  (3428, NULL, 'theme_park_jabba/ree_yees', 'player_sorry', 0, 25),
  (3429, NULL, 'theme_park_jabba/ree_yees', 'player_reset', 48, 26),
  (3430, NULL, 'theme_park_jabba/ree_yees', 'player_1_2', 47, 9),
  (3431, NULL, 'theme_park_jabba/ree_yees', 'player_2_2', 0, 10),
  (3432, NULL, 'theme_park_jabba/ree_yees', 'player_3_2', 0, 11),
  (3433, NULL, 'theme_park_jabba/ree_yees', 'player_1_2', 47, 9),
  (3434, NULL, 'theme_park_jabba/ree_yees', 'player_2_2', 0, 10),
  (3435, NULL, 'theme_park_jabba/ree_yees', 'player_sorry', 0, 25),
  (3436, NULL, 'theme_park_jabba/ree_yees', 'player_reset', 48, 26),
  (3437, NULL, 'theme_park_jabba/ree_yees', 'player_1_3', 47, 16),
  (3438, NULL, 'theme_park_jabba/ree_yees', 'player_2_3', 0, 17),
  (3439, NULL, 'theme_park_jabba/ree_yees', 'player_3_3', 0, 18),
  (3440, NULL, 'theme_park_jabba/ree_yees', 'player_1_3', 47, 16),
  (3441, NULL, 'theme_park_jabba/ree_yees', 'player_2_3', 0, 17),
  (3442, NULL, 'theme_park_jabba/ree_yees', 'player_sorry', 0, 25),
  (3443, NULL, 'theme_park_jabba/ree_yees', 'player_reset', 48, 26),
  (3444, NULL, 'theme_park_jabba/ree_yees', 'player_sorry', 0, 25),
  (3445, NULL, 'theme_park_jabba/ree_yees', 'player_reset', 48, 26),
  (3446, NULL, 'theme_park_jabba/ephant_mon', 'player_1_1', 47, 2),
  (3447, NULL, 'theme_park_jabba/ephant_mon', 'player_2_1', 0, 3),
  (3448, NULL, 'theme_park_jabba/ephant_mon', 'player_3_1', 0, 4),
  (3449, NULL, 'theme_park_jabba/ephant_mon', 'player_1_1', 47, 2),
  (3450, NULL, 'theme_park_jabba/ephant_mon', 'player_2_1', 0, 3),
  (3451, NULL, 'theme_park_jabba/ephant_mon', 'player_sorry', 0, 25),
  (3452, NULL, 'theme_park_jabba/ephant_mon', 'player_reset', 48, 26),
  (3453, NULL, 'theme_park_jabba/ephant_mon', 'player_1_2', 47, 9),
  (3454, NULL, 'theme_park_jabba/ephant_mon', 'player_2_2', 0, 10),
  (3455, NULL, 'theme_park_jabba/ephant_mon', 'player_3_2', 0, 11),
  (3456, NULL, 'theme_park_jabba/ephant_mon', 'player_1_2', 47, 9),
  (3457, NULL, 'theme_park_jabba/ephant_mon', 'player_2_2', 0, 10),
  (3458, NULL, 'theme_park_jabba/ephant_mon', 'player_sorry', 0, 25),
  (3459, NULL, 'theme_park_jabba/ephant_mon', 'player_reset', 48, 26),
  (3460, NULL, 'theme_park_jabba/ephant_mon', 'player_1_3', 47, 16),
  (3461, NULL, 'theme_park_jabba/ephant_mon', 'player_2_3', 0, 17),
  (3462, NULL, 'theme_park_jabba/ephant_mon', 'player_3_3', 0, 18),
  (3463, NULL, 'theme_park_jabba/ephant_mon', 'player_1_3', 47, 16),
  (3464, NULL, 'theme_park_jabba/ephant_mon', 'player_2_3', 0, 17),
  (3465, NULL, 'theme_park_jabba/ephant_mon', 'player_sorry', 0, 25),
  (3466, NULL, 'theme_park_jabba/ephant_mon', 'player_reset', 48, 26),
  (3467, NULL, 'theme_park_jabba/ephant_mon', 'player_sorry', 0, 25),
  (3468, NULL, 'theme_park_jabba/ephant_mon', 'player_reset', 48, 26),
  (3469, NULL, 'theme_park_jabba/porcellus', 'player_1_1', 47, 2),
  (3470, NULL, 'theme_park_jabba/porcellus', 'player_2_1', 0, 3),
  (3471, NULL, 'theme_park_jabba/porcellus', 'player_3_1', 0, 4),
  (3472, NULL, 'theme_park_jabba/porcellus', 'player_1_1', 47, 2),
  (3473, NULL, 'theme_park_jabba/porcellus', 'player_2_1', 0, 3),
  (3474, NULL, 'theme_park_jabba/porcellus', 'player_sorry', 0, 25),
  (3475, NULL, 'theme_park_jabba/porcellus', 'player_reset', 48, 26),
  (3476, NULL, 'theme_park_jabba/porcellus', 'player_1_2', 47, 9),
  (3477, NULL, 'theme_park_jabba/porcellus', 'player_2_2', 0, 10),
  (3478, NULL, 'theme_park_jabba/porcellus', 'player_3_2', 0, 11),
  (3479, NULL, 'theme_park_jabba/porcellus', 'player_1_2', 47, 9),
  (3480, NULL, 'theme_park_jabba/porcellus', 'player_2_2', 0, 10),
  (3481, NULL, 'theme_park_jabba/porcellus', 'player_sorry', 0, 25),
  (3482, NULL, 'theme_park_jabba/porcellus', 'player_reset', 48, 26),
  (3483, NULL, 'theme_park_jabba/porcellus', 'player_1_3', 47, 16),
  (3484, NULL, 'theme_park_jabba/porcellus', 'player_2_3', 0, 17),
  (3485, NULL, 'theme_park_jabba/porcellus', 'player_3_3', 0, 18),
  (3486, NULL, 'theme_park_jabba/porcellus', 'player_1_3', 47, 16),
  (3487, NULL, 'theme_park_jabba/porcellus', 'player_2_3', 0, 17),
  (3488, NULL, 'theme_park_jabba/porcellus', 'player_sorry', 0, 25),
  (3489, NULL, 'theme_park_jabba/porcellus', 'player_reset', 48, 26),
  (3490, NULL, 'theme_park_jabba/porcellus', 'player_sorry', 0, 25),
  (3491, NULL, 'theme_park_jabba/porcellus', 'player_reset', 48, 26),
  (3492, NULL, 'theme_park_jabba/barada', 'player_1_1', 47, 2),
  (3493, NULL, 'theme_park_jabba/barada', 'player_2_1', 0, 3),
  (3494, NULL, 'theme_park_jabba/barada', 'player_3_1', 0, 4),
  (3495, NULL, 'theme_park_jabba/barada', 'player_1_1', 47, 2),
  (3496, NULL, 'theme_park_jabba/barada', 'player_2_1', 0, 3),
  (3497, NULL, 'theme_park_jabba/barada', 'player_sorry', 0, 25),
  (3498, NULL, 'theme_park_jabba/barada', 'player_reset', 48, 26),
  (3499, NULL, 'theme_park_jabba/barada', 'player_1_2', 47, 9),
  (3500, NULL, 'theme_park_jabba/barada', 'player_2_2', 0, 10),
  (3501, NULL, 'theme_park_jabba/barada', 'player_3_2', 0, 11),
  (3502, NULL, 'theme_park_jabba/barada', 'player_1_2', 47, 9),
  (3503, NULL, 'theme_park_jabba/barada', 'player_2_2', 0, 10),
  (3504, NULL, 'theme_park_jabba/barada', 'player_sorry', 0, 25),
  (3505, NULL, 'theme_park_jabba/barada', 'player_reset', 48, 26),
  (3506, NULL, 'theme_park_jabba/barada', 'player_1_3', 47, 16),
  (3507, NULL, 'theme_park_jabba/barada', 'player_2_3', 0, 17),
  (3508, NULL, 'theme_park_jabba/barada', 'player_3_3', 0, 18),
  (3509, NULL, 'theme_park_jabba/barada', 'player_1_3', 47, 16),
  (3510, NULL, 'theme_park_jabba/barada', 'player_2_3', 0, 17),
  (3511, NULL, 'theme_park_jabba/barada', 'player_sorry', 0, 25),
  (3512, NULL, 'theme_park_jabba/barada', 'player_reset', 48, 26),
  (3513, NULL, 'theme_park_jabba/barada', 'player_sorry', 0, 25),
  (3514, NULL, 'theme_park_jabba/barada', 'player_reset', 48, 26),
  (3515, NULL, 'theme_park_jabba/bib_fortuna', 'player_1_1', 47, 2),
  (3516, NULL, 'theme_park_jabba/bib_fortuna', 'player_2_1', 0, 3),
  (3517, NULL, 'theme_park_jabba/bib_fortuna', 'player_3_1', 0, 4),
  (3518, NULL, 'theme_park_jabba/bib_fortuna', 'player_1_1', 47, 2),
  (3519, NULL, 'theme_park_jabba/bib_fortuna', 'player_2_1', 0, 3),
  (3520, NULL, 'theme_park_jabba/bib_fortuna', 'player_sorry', 0, 32),
  (3521, NULL, 'theme_park_jabba/bib_fortuna', 'player_reset', 48, 33),
  (3522, NULL, 'theme_park_jabba/bib_fortuna', 'player_1_2', 47, 9),
  (3523, NULL, 'theme_park_jabba/bib_fortuna', 'player_2_2', 0, 10),
  (3524, NULL, 'theme_park_jabba/bib_fortuna', 'player_3_2', 0, 11),
  (3525, NULL, 'theme_park_jabba/bib_fortuna', 'player_1_2', 47, 9),
  (3526, NULL, 'theme_park_jabba/bib_fortuna', 'player_2_2', 0, 10),
  (3527, NULL, 'theme_park_jabba/bib_fortuna', 'player_sorry', 0, 32),
  (3528, NULL, 'theme_park_jabba/bib_fortuna', 'player_reset', 48, 33),
  (3529, NULL, 'theme_park_jabba/bib_fortuna', 'player_1_3', 47, 16),
  (3530, NULL, 'theme_park_jabba/bib_fortuna', 'player_2_3', 0, 17),
  (3531, NULL, 'theme_park_jabba/bib_fortuna', 'player_3_3', 0, 18),
  (3532, NULL, 'theme_park_jabba/bib_fortuna', 'player_1_3', 47, 16),
  (3533, NULL, 'theme_park_jabba/bib_fortuna', 'player_2_3', 0, 17),
  (3534, NULL, 'theme_park_jabba/bib_fortuna', 'player_sorry', 0, 32),
  (3535, NULL, 'theme_park_jabba/bib_fortuna', 'player_reset', 48, 33),
  (3536, NULL, 'theme_park_jabba/bib_fortuna', 'player_1_4', 47, 23),
  (3537, NULL, 'theme_park_jabba/bib_fortuna', 'player_2_4', 0, 24),
  (3538, NULL, 'theme_park_jabba/bib_fortuna', 'player_3_4', 0, 25),
  (3539, NULL, 'theme_park_jabba/bib_fortuna', 'player_1_4', 47, 23),
  (3540, NULL, 'theme_park_jabba/bib_fortuna', 'player_2_4', 0, 24),
  (3541, NULL, 'theme_park_jabba/bib_fortuna', 'player_sorry', 0, 32),
  (3542, NULL, 'theme_park_jabba/bib_fortuna', 'player_reset', 48, 33),
  (3543, NULL, 'theme_park_jabba/bib_fortuna', 'player_sorry', 0, 32),
  (3544, NULL, 'theme_park_jabba/bib_fortuna', 'player_reset', 48, 33),
  (3545, NULL, 'theme_park_jabba/g5po', 'player_1_1', 47, 2),
  (3546, NULL, 'theme_park_jabba/g5po', 'player_2_1', 0, 3),
  (3547, NULL, 'theme_park_jabba/g5po', 'player_3_1', 0, 4),
  (3548, NULL, 'theme_park_jabba/g5po', 'player_1_1', 47, 2),
  (3549, NULL, 'theme_park_jabba/g5po', 'player_2_1', 0, 3),
  (3550, NULL, 'theme_park_jabba/g5po', 'player_sorry', 0, 60),
  (3551, NULL, 'theme_park_jabba/g5po', 'player_reset', 48, 61),
  (3552, NULL, 'theme_park_jabba/g5po', 'player_1_2', 47, 9),
  (3553, NULL, 'theme_park_jabba/g5po', 'player_2_2', 0, 10),
  (3554, NULL, 'theme_park_jabba/g5po', 'player_3_2', 0, 11),
  (3555, NULL, 'theme_park_jabba/g5po', 'player_1_2', 47, 9),
  (3556, NULL, 'theme_park_jabba/g5po', 'player_2_2', 0, 10),
  (3557, NULL, 'theme_park_jabba/g5po', 'player_sorry', 0, 60),
  (3558, NULL, 'theme_park_jabba/g5po', 'player_reset', 48, 61),
  (3559, NULL, 'theme_park_jabba/g5po', 'player_1_3', 47, 16),
  (3560, NULL, 'theme_park_jabba/g5po', 'player_2_3', 0, 17),
  (3561, NULL, 'theme_park_jabba/g5po', 'player_3_3', 0, 18),
  (3562, NULL, 'theme_park_jabba/g5po', 'player_1_3', 47, 16),
  (3563, NULL, 'theme_park_jabba/g5po', 'player_2_3', 0, 17),
  (3564, NULL, 'theme_park_jabba/g5po', 'player_sorry', 0, 60),
  (3565, NULL, 'theme_park_jabba/g5po', 'player_reset', 48, 61),
  (3566, NULL, 'theme_park_jabba/g5po', 'player_1_4', 47, 23),
  (3567, NULL, 'theme_park_jabba/g5po', 'player_2_4', 0, 24),
  (3568, NULL, 'theme_park_jabba/g5po', 'player_3_4', 0, 25),
  (3569, NULL, 'theme_park_jabba/g5po', 'player_1_4', 47, 23),
  (3570, NULL, 'theme_park_jabba/g5po', 'player_2_4', 0, 24),
  (3571, NULL, 'theme_park_jabba/g5po', 'player_sorry', 0, 60),
  (3572, NULL, 'theme_park_jabba/g5po', 'player_reset', 48, 61),
  (3573, NULL, 'theme_park_jabba/g5po', 'player_1_5', 47, 30),
  (3574, NULL, 'theme_park_jabba/g5po', 'player_2_5', 0, 31),
  (3575, NULL, 'theme_park_jabba/g5po', 'player_3_5', 0, 32),
  (3576, NULL, 'theme_park_jabba/g5po', 'player_1_5', 47, 30),
  (3577, NULL, 'theme_park_jabba/g5po', 'player_2_5', 0, 31),
  (3578, NULL, 'theme_park_jabba/g5po', 'player_sorry', 0, 60),
  (3579, NULL, 'theme_park_jabba/g5po', 'player_reset', 48, 61),
  (3580, NULL, 'theme_park_jabba/g5po', 'player_1_6', 47, 37),
  (3581, NULL, 'theme_park_jabba/g5po', 'player_2_6', 0, 38),
  (3582, NULL, 'theme_park_jabba/g5po', 'player_3_6', 0, 39),
  (3583, NULL, 'theme_park_jabba/g5po', 'player_1_6', 47, 37),
  (3584, NULL, 'theme_park_jabba/g5po', 'player_2_6', 0, 38),
  (3585, NULL, 'theme_park_jabba/g5po', 'player_sorry', 0, 60),
  (3586, NULL, 'theme_park_jabba/g5po', 'player_reset', 48, 61),
  (3587, NULL, 'theme_park_jabba/g5po', 'player_1_7', 47, 44),
  (3588, NULL, 'theme_park_jabba/g5po', 'player_2_7', 0, 45),
  (3589, NULL, 'theme_park_jabba/g5po', 'player_3_7', 0, 46),
  (3590, NULL, 'theme_park_jabba/g5po', 'player_1_7', 47, 44),
  (3591, NULL, 'theme_park_jabba/g5po', 'player_2_7', 0, 45),
  (3592, NULL, 'theme_park_jabba/g5po', 'player_sorry', 0, 60),
  (3593, NULL, 'theme_park_jabba/g5po', 'player_reset', 48, 61),
  (3594, NULL, 'theme_park_jabba/g5po', 'player_1_8', 47, 51),
  (3595, NULL, 'theme_park_jabba/g5po', 'player_2_8', 0, 52),
  (3596, NULL, 'theme_park_jabba/g5po', 'player_3_8', 0, 53),
  (3597, NULL, 'theme_park_jabba/g5po', 'player_1_8', 47, 51),
  (3598, NULL, 'theme_park_jabba/g5po', 'player_2_8', 0, 52),
  (3599, NULL, 'theme_park_jabba/g5po', 'player_sorry', 0, 60),
  (3600, NULL, 'theme_park_jabba/g5po', 'player_reset', 48, 61),
  (3601, NULL, 'theme_park_jabba/g5po', 'player_sorry', 0, 60),
  (3602, NULL, 'theme_park_jabba/g5po', 'player_reset', 48, 61),
  (3603, NULL, 'conversation/theme_park_record_keeper_jabba', 's_ff20b1f1', 0, 3),
  (3604, NULL, 'conversation/theme_park_record_keeper_jabba', 's_6e88ecc1', 0, 5),
  (3605, NULL, 'conversation/theme_park_record_keeper_jabba', 's_4fd35e09', 49, 4),
  (3606, NULL, 'conversation/theme_park_record_keeper_jabba', 's_93e226b7', 0, 5);

INSERT IGNORE INTO conversation_option_batches (id, option_id) VALUES
  (3400, 3400),
  (3400, 3401),
  (3400, 3402),
  (3401, 3403),
  (3401, 3404),
  (3402, 3405),
  (3402, 3406),
  (3403, 3407),
  (3403, 3408),
  (3403, 3409),
  (3404, 3410),
  (3404, 3411),
  (3405, 3412),
  (3405, 3413),
  (3406, 3414),
  (3406, 3415),
  (3406, 3416),
  (3407, 3417),
  (3407, 3418),
  (3408, 3419),
  (3408, 3420),
  (3409, 3421),
  (3409, 3422),
  (3410, 3423),
  (3410, 3424),
  (3410, 3425),
  (3411, 3426),
  (3411, 3427),
  (3412, 3428),
  (3412, 3429),
  (3413, 3430),
  (3413, 3431),
  (3413, 3432),
  (3414, 3433),
  (3414, 3434),
  (3415, 3435),
  (3415, 3436),
  (3416, 3437),
  (3416, 3438),
  (3416, 3439),
  (3417, 3440),
  (3417, 3441),
  (3418, 3442),
  (3418, 3443),
  (3419, 3444),
  (3419, 3445),
  (3420, 3446),
  (3420, 3447),
  (3420, 3448),
  (3421, 3449),
  (3421, 3450),
  (3422, 3451),
  (3422, 3452),
  (3423, 3453),
  (3423, 3454),
  (3423, 3455),
  (3424, 3456),
  (3424, 3457),
  (3425, 3458),
  (3425, 3459),
  (3426, 3460),
  (3426, 3461),
  (3426, 3462),
  (3427, 3463),
  (3427, 3464),
  (3428, 3465),
  (3428, 3466),
  (3429, 3467),
  (3429, 3468),
  (3430, 3469),
  (3430, 3470),
  (3430, 3471),
  (3431, 3472),
  (3431, 3473),
  (3432, 3474),
  (3432, 3475),
  (3433, 3476),
  (3433, 3477),
  (3433, 3478),
  (3434, 3479),
  (3434, 3480),
  (3435, 3481),
  (3435, 3482),
  (3436, 3483),
  (3436, 3484),
  (3436, 3485),
  (3437, 3486),
  (3437, 3487),
  (3438, 3488),
  (3438, 3489),
  (3439, 3490),
  (3439, 3491),
  (3440, 3492),
  (3440, 3493),
  (3440, 3494),
  (3441, 3495),
  (3441, 3496),
  (3442, 3497),
  (3442, 3498),
  (3443, 3499),
  (3443, 3500),
  (3443, 3501),
  (3444, 3502),
  (3444, 3503),
  (3445, 3504),
  (3445, 3505),
  (3446, 3506),
  (3446, 3507),
  (3446, 3508),
  (3447, 3509),
  (3447, 3510),
  (3448, 3511),
  (3448, 3512),
  (3449, 3513),
  (3449, 3514),
  (3450, 3515),
  (3450, 3516),
  (3450, 3517),
  (3451, 3518),
  (3451, 3519),
  (3452, 3520),
  (3452, 3521),
  (3453, 3522),
  (3453, 3523),
  (3453, 3524),
  (3454, 3525),
  (3454, 3526),
  (3455, 3527),
  (3455, 3528),
  (3456, 3529),
  (3456, 3530),
  (3456, 3531),
  (3457, 3532),
  (3457, 3533),
  (3458, 3534),
  (3458, 3535),
  (3459, 3536),
  (3459, 3537),
  (3459, 3538),
  (3460, 3539),
  (3460, 3540),
  (3461, 3541),
  (3461, 3542),
  (3462, 3543),
  (3462, 3544),
  (3463, 3545),
  (3463, 3546),
  (3463, 3547),
  (3464, 3548),
  (3464, 3549),
  (3465, 3550),
  (3465, 3551),
  (3466, 3552),
  (3466, 3553),
  (3466, 3554),
  (3467, 3555),
  (3467, 3556),
  (3468, 3557),
  (3468, 3558),
  (3469, 3559),
  (3469, 3560),
  (3469, 3561),
  (3470, 3562),
  (3470, 3563),
  (3471, 3564),
  (3471, 3565),
  (3472, 3566),
  (3472, 3567),
  (3472, 3568),
  (3473, 3569),
  (3473, 3570),
  (3474, 3571),
  (3474, 3572),
  (3475, 3573),
  (3475, 3574),
  (3475, 3575),
  (3476, 3576),
  (3476, 3577),
  (3477, 3578),
  (3477, 3579),
  (3478, 3580),
  (3478, 3581),
  (3478, 3582),
  (3479, 3583),
  (3479, 3584),
  (3480, 3585),
  (3480, 3586),
  (3481, 3587),
  (3481, 3588),
  (3481, 3589),
  (3482, 3590),
  (3482, 3591),
  (3483, 3592),
  (3483, 3593),
  (3484, 3594),
  (3484, 3595),
  (3484, 3596),
  (3485, 3597),
  (3485, 3598),
  (3486, 3599),
  (3486, 3600),
  (3487, 3601),
  (3487, 3602),
  (3488, 3603),
  (3488, 3604),
  (3489, 3605),
  (3489, 3606);

INSERT IGNORE INTO conversation_pages (conversation_id, page, customText, stfFile, stfVariable, option_batch, animation) VALUES
  (141, 1, '', 'theme_park_jabba/reelo_baruk', 'npc_1_1', 3400, 0),
  (141, 2, '', 'theme_park_jabba/reelo_baruk', 'npc_2_1', 0, 0),
  (141, 3, '', 'theme_park_jabba/reelo_baruk', 'npc_3_1', 0, 0),
  (141, 4, '', 'theme_park_jabba/reelo_baruk', 'npc_4_1', 3401, 0),
  (141, 5, '', 'theme_park_jabba/reelo_baruk', 'npc_work_1', 3402, 0),
  (141, 6, '', 'theme_park_jabba/reelo_baruk', 'npc_failure_1', 0, 0),
  (141, 7, '', 'theme_park_jabba/reelo_baruk', 'npc_reward_1', 0, 0),
  (141, 8, '', 'theme_park_jabba/reelo_baruk', 'npc_1_2', 3403, 0),
  (141, 9, '', 'theme_park_jabba/reelo_baruk', 'npc_2_2', 0, 0),
  (141, 10, '', 'theme_park_jabba/reelo_baruk', 'npc_3_2', 0, 0),
  (141, 11, '', 'theme_park_jabba/reelo_baruk', 'npc_4_2', 3404, 0),
  (141, 12, '', 'theme_park_jabba/reelo_baruk', 'npc_work_2', 3405, 0),
  (141, 13, '', 'theme_park_jabba/reelo_baruk', 'npc_failure_2', 0, 0),
  (141, 14, '', 'theme_park_jabba/reelo_baruk', 'npc_reward_2', 0, 0),
  (141, 15, '', 'theme_park_jabba/reelo_baruk', 'npc_1_3', 3406, 0),
  (141, 16, '', 'theme_park_jabba/reelo_baruk', 'npc_2_3', 0, 0),
  (141, 17, '', 'theme_park_jabba/reelo_baruk', 'npc_3_3', 0, 0),
  (141, 18, '', 'theme_park_jabba/reelo_baruk', 'npc_4_3', 3407, 0),
  (141, 19, '', 'theme_park_jabba/reelo_baruk', 'npc_work_3', 3408, 0),
  (141, 20, '', 'theme_park_jabba/reelo_baruk', 'npc_failure_3', 0, 0),
  (141, 21, '', 'theme_park_jabba/reelo_baruk', 'npc_reward_3', 0, 0),
  (141, 22, '', 'theme_park_jabba/reelo_baruk', 'notyet', 0, 0),
  (141, 23, '', 'theme_park_jabba/reelo_baruk', 'next', 0, 0),
  (141, 24, '', 'theme_park/messages', 'no_faction', 0, 0),
  (141, 25, '', 'theme_park_jabba/reelo_baruk', 'npc_backtowork', 0, 0),
  (141, 26, '', 'theme_park_jabba/reelo_baruk', 'npc_reset', 0, 0),
  (141, 27, '', 'theme_park_jabba/reelo_baruk', 'npc_backtowork', 3409, 0),
  (142, 1, '', 'theme_park_jabba/ree_yees', 'npc_1_1', 3410, 0),
  (142, 2, '', 'theme_park_jabba/ree_yees', 'npc_2_1', 0, 0),
  (142, 3, '', 'theme_park_jabba/ree_yees', 'npc_3_1', 0, 0),
  (142, 4, '', 'theme_park_jabba/ree_yees', 'npc_4_1', 3411, 0),
  (142, 5, '', 'theme_park_jabba/ree_yees', 'npc_work_1', 3412, 0),
  (142, 6, '', 'theme_park_jabba/ree_yees', 'npc_failure_1', 0, 0),
  (142, 7, '', 'theme_park_jabba/ree_yees', 'npc_reward_1', 0, 0),
  (142, 8, '', 'theme_park_jabba/ree_yees', 'npc_1_2', 3413, 0),
  (142, 9, '', 'theme_park_jabba/ree_yees', 'npc_2_2', 0, 0),
  (142, 10, '', 'theme_park_jabba/ree_yees', 'npc_3_2', 0, 0),
  (142, 11, '', 'theme_park_jabba/ree_yees', 'npc_4_2', 3414, 0),
  (142, 12, '', 'theme_park_jabba/ree_yees', 'npc_work_2', 3415, 0),
  (142, 13, '', 'theme_park_jabba/ree_yees', 'npc_failure_2', 0, 0),
  (142, 14, '', 'theme_park_jabba/ree_yees', 'npc_reward_2', 0, 0),
  (142, 15, '', 'theme_park_jabba/ree_yees', 'npc_1_3', 3416, 0),
  (142, 16, '', 'theme_park_jabba/ree_yees', 'npc_2_3', 0, 0),
  (142, 17, '', 'theme_park_jabba/ree_yees', 'npc_3_3', 0, 0),
  (142, 18, '', 'theme_park_jabba/ree_yees', 'npc_4_3', 3417, 0),
  (142, 19, '', 'theme_park_jabba/ree_yees', 'npc_work_3', 3418, 0),
  (142, 20, '', 'theme_park_jabba/ree_yees', 'npc_failure_3', 0, 0),
  (142, 21, '', 'theme_park_jabba/ree_yees', 'npc_reward_3', 0, 0),
  (142, 22, '', 'theme_park_jabba/ree_yees', 'notyet', 0, 0),
  (142, 23, '', 'theme_park_jabba/ree_yees', 'next', 0, 0),
  (142, 24, '', 'theme_park/messages', 'no_faction', 0, 0),
  (142, 25, '', 'theme_park_jabba/ree_yees', 'npc_backtowork', 0, 0),
  (142, 26, '', 'theme_park_jabba/ree_yees', 'npc_reset', 0, 0),
  (142, 27, '', 'theme_park_jabba/ree_yees', 'notit', 3419, 0),
  (143, 1, '', 'theme_park_jabba/ephant_mon', 'npc_1_1', 3420, 0),
  (143, 2, '', 'theme_park_jabba/ephant_mon', 'npc_2_1', 0, 0),
  (143, 3, '', 'theme_park_jabba/ephant_mon', 'npc_3_1', 0, 0),
  (143, 4, '', 'theme_park_jabba/ephant_mon', 'npc_4_1', 3421, 0),
  (143, 5, '', 'theme_park_jabba/ephant_mon', 'npc_work_1', 3422, 0),
  (143, 6, '', 'theme_park_jabba/ephant_mon', 'npc_failure_1', 0, 0),
  (143, 7, '', 'theme_park_jabba/ephant_mon', 'npc_reward_1', 0, 0),
  (143, 8, '', 'theme_park_jabba/ephant_mon', 'npc_1_2', 3423, 0),
  (143, 9, '', 'theme_park_jabba/ephant_mon', 'npc_2_2', 0, 0),
  (143, 10, '', 'theme_park_jabba/ephant_mon', 'npc_3_2', 0, 0),
  (143, 11, '', 'theme_park_jabba/ephant_mon', 'npc_4_2', 3424, 0),
  (143, 12, '', 'theme_park_jabba/ephant_mon', 'npc_work_2', 3425, 0),
  (143, 13, '', 'theme_park_jabba/ephant_mon', 'npc_failure_2', 0, 0),
  (143, 14, '', 'theme_park_jabba/ephant_mon', 'npc_reward_2', 0, 0),
  (143, 15, '', 'theme_park_jabba/ephant_mon', 'npc_1_3', 3426, 0),
  (143, 16, '', 'theme_park_jabba/ephant_mon', 'npc_2_3', 0, 0),
  (143, 17, '', 'theme_park_jabba/ephant_mon', 'npc_3_3', 0, 0),
  (143, 18, '', 'theme_park_jabba/ephant_mon', 'npc_4_3', 3427, 0),
  (143, 19, '', 'theme_park_jabba/ephant_mon', 'npc_work_3', 3428, 0),
  (143, 20, '', 'theme_park_jabba/ephant_mon', 'npc_failure_3', 0, 0),
  (143, 21, '', 'theme_park_jabba/ephant_mon', 'npc_reward_3', 0, 0),
  (143, 22, '', 'theme_park_jabba/ephant_mon', 'notyet', 0, 0),
  (143, 23, '', 'theme_park_jabba/ephant_mon', 'next', 0, 0),
  (143, 24, '', 'theme_park/messages', 'no_faction', 0, 0),
  (143, 25, '', 'theme_park_jabba/ephant_mon', 'npc_backtowork', 0, 0),
  (143, 26, '', 'theme_park_jabba/ephant_mon', 'npc_reset', 0, 0),
  (143, 27, '', 'theme_park_jabba/ephant_mon', 'notit', 3429, 0),
  (144, 1, '', 'theme_park_jabba/porcellus', 'npc_1_1', 3430, 0),
  (144, 2, '', 'theme_park_jabba/porcellus', 'npc_2_1', 0, 0),
  (144, 3, '', 'theme_park_jabba/porcellus', 'npc_3_1', 0, 0),
  (144, 4, '', 'theme_park_jabba/porcellus', 'npc_4_1', 3431, 0),
  (144, 5, '', 'theme_park_jabba/porcellus', 'npc_work_1', 3432, 0),
  (144, 6, '', 'theme_park_jabba/porcellus', 'npc_failure_1', 0, 0),
  (144, 7, '', 'theme_park_jabba/porcellus', 'npc_reward_1', 0, 0),
  (144, 8, '', 'theme_park_jabba/porcellus', 'npc_1_2', 3433, 0),
  (144, 9, '', 'theme_park_jabba/porcellus', 'npc_2_2', 0, 0),
  (144, 10, '', 'theme_park_jabba/porcellus', 'npc_3_2', 0, 0),
  (144, 11, '', 'theme_park_jabba/porcellus', 'npc_4_2', 3434, 0),
  (144, 12, '', 'theme_park_jabba/porcellus', 'npc_work_2', 3435, 0),
  (144, 13, '', 'theme_park_jabba/porcellus', 'npc_failure_2', 0, 0),
  (144, 14, '', 'theme_park_jabba/porcellus', 'npc_reward_2', 0, 0),
  (144, 15, '', 'theme_park_jabba/porcellus', 'npc_1_3', 3436, 0),
  (144, 16, '', 'theme_park_jabba/porcellus', 'npc_2_3', 0, 0),
  (144, 17, '', 'theme_park_jabba/porcellus', 'npc_3_3', 0, 0),
  (144, 18, '', 'theme_park_jabba/porcellus', 'npc_4_3', 3437, 0),
  (144, 19, '', 'theme_park_jabba/porcellus', 'npc_work_3', 3438, 0),
  (144, 20, '', 'theme_park_jabba/porcellus', 'npc_failure_3', 0, 0),
  (144, 21, '', 'theme_park_jabba/porcellus', 'npc_reward_3', 0, 0),
  (144, 22, '', 'theme_park_jabba/porcellus', 'notyet', 0, 0),
  (144, 23, '', 'theme_park_jabba/porcellus', 'next', 0, 0),
  (144, 24, '', 'theme_park/messages', 'no_faction', 0, 0),
  (144, 25, '', 'theme_park_jabba/porcellus', 'npc_backtowork', 0, 0),
  (144, 26, '', 'theme_park_jabba/porcellus', 'npc_reset', 0, 0),
  (144, 27, '', 'theme_park_jabba/porcellus', 'notit', 3439, 0),
  (145, 1, '', 'theme_park_jabba/barada', 'npc_1_1', 3440, 0),
  (145, 2, '', 'theme_park_jabba/barada', 'npc_2_1', 0, 0),
  (145, 3, '', 'theme_park_jabba/barada', 'npc_3_1', 0, 0),
  (145, 4, '', 'theme_park_jabba/barada', 'npc_4_1', 3441, 0),
  (145, 5, '', 'theme_park_jabba/barada', 'npc_work_1', 3442, 0),
  (145, 6, '', 'theme_park_jabba/barada', 'npc_failure_1', 0, 0),
  (145, 7, '', 'theme_park_jabba/barada', 'npc_reward_1', 0, 0),
  (145, 8, '', 'theme_park_jabba/barada', 'npc_1_2', 3443, 0),
  (145, 9, '', 'theme_park_jabba/barada', 'npc_2_2', 0, 0),
  (145, 10, '', 'theme_park_jabba/barada', 'npc_3_2', 0, 0),
  (145, 11, '', 'theme_park_jabba/barada', 'npc_4_2', 3444, 0),
  (145, 12, '', 'theme_park_jabba/barada', 'npc_work_2', 3445, 0),
  (145, 13, '', 'theme_park_jabba/barada', 'npc_failure_2', 0, 0),
  (145, 14, '', 'theme_park_jabba/barada', 'npc_reward_2', 0, 0),
  (145, 15, '', 'theme_park_jabba/barada', 'npc_1_3', 3446, 0),
  (145, 16, '', 'theme_park_jabba/barada', 'npc_2_3', 0, 0),
  (145, 17, '', 'theme_park_jabba/barada', 'npc_3_3', 0, 0),
  (145, 18, '', 'theme_park_jabba/barada', 'npc_4_3', 3447, 0),
  (145, 19, '', 'theme_park_jabba/barada', 'npc_work_3', 3448, 0),
  (145, 20, '', 'theme_park_jabba/barada', 'npc_failure_3', 0, 0),
  (145, 21, '', 'theme_park_jabba/barada', 'npc_reward_3', 0, 0),
  (145, 22, '', 'theme_park_jabba/barada', 'notyet', 0, 0),
  (145, 23, '', 'theme_park_jabba/barada', 'next', 0, 0),
  (145, 24, '', 'theme_park/messages', 'no_faction', 0, 0),
  (145, 25, '', 'theme_park_jabba/barada', 'npc_backtowork', 0, 0),
  (145, 26, '', 'theme_park_jabba/barada', 'npc_reset', 0, 0),
  (145, 27, '', 'theme_park_jabba/barada', 'notit', 3449, 0),
  (146, 1, '', 'theme_park_jabba/bib_fortuna', 'npc_1_1', 3450, 0),
  (146, 2, '', 'theme_park_jabba/bib_fortuna', 'npc_2_1', 0, 0),
  (146, 3, '', 'theme_park_jabba/bib_fortuna', 'npc_3_1', 0, 0),
  (146, 4, '', 'theme_park_jabba/bib_fortuna', 'npc_4_1', 3451, 0),
  (146, 5, '', 'theme_park_jabba/bib_fortuna', 'npc_work_1', 3452, 0),
  (146, 6, '', 'theme_park_jabba/bib_fortuna', 'npc_failure_1', 0, 0),
  (146, 7, '', 'theme_park_jabba/bib_fortuna', 'npc_reward_1', 0, 0),
  (146, 8, '', 'theme_park_jabba/bib_fortuna', 'npc_1_2', 3453, 0),
  (146, 9, '', 'theme_park_jabba/bib_fortuna', 'npc_2_2', 0, 0),
  (146, 10, '', 'theme_park_jabba/bib_fortuna', 'npc_3_2', 0, 0),
  (146, 11, '', 'theme_park_jabba/bib_fortuna', 'npc_4_2', 3454, 0),
  (146, 12, '', 'theme_park_jabba/bib_fortuna', 'npc_work_2', 3455, 0),
  (146, 13, '', 'theme_park_jabba/bib_fortuna', 'npc_failure_2', 0, 0),
  (146, 14, '', 'theme_park_jabba/bib_fortuna', 'npc_reward_2', 0, 0),
  (146, 15, '', 'theme_park_jabba/bib_fortuna', 'npc_1_3', 3456, 0),
  (146, 16, '', 'theme_park_jabba/bib_fortuna', 'npc_2_3', 0, 0),
  (146, 17, '', 'theme_park_jabba/bib_fortuna', 'npc_3_3', 0, 0),
  (146, 18, '', 'theme_park_jabba/bib_fortuna', 'npc_4_3', 3457, 0),
  (146, 19, '', 'theme_park_jabba/bib_fortuna', 'npc_work_3', 3458, 0),
  (146, 20, '', 'theme_park_jabba/bib_fortuna', 'npc_failure_3', 0, 0),
  (146, 21, '', 'theme_park_jabba/bib_fortuna', 'npc_reward_3', 0, 0),
  (146, 22, '', 'theme_park_jabba/bib_fortuna', 'npc_1_4', 3459, 0),
  (146, 23, '', 'theme_park_jabba/bib_fortuna', 'npc_2_4', 0, 0),
  (146, 24, '', 'theme_park_jabba/bib_fortuna', 'npc_3_4', 0, 0),
  (146, 25, '', 'theme_park_jabba/bib_fortuna', 'npc_4_4', 3460, 0),
  (146, 26, '', 'theme_park_jabba/bib_fortuna', 'npc_work_4', 3461, 0),
  (146, 27, '', 'theme_park_jabba/bib_fortuna', 'npc_failure_4', 0, 0),
  (146, 28, '', 'theme_park_jabba/bib_fortuna', 'npc_reward_4', 0, 0),
  (146, 29, '', 'theme_park_jabba/bib_fortuna', 'notyet', 0, 0),
  (146, 30, '', 'theme_park_jabba/bib_fortuna', 'next', 0, 0),
  (146, 31, '', 'theme_park/messages', 'no_faction', 0, 0),
  (146, 32, '', 'theme_park_jabba/bib_fortuna', 'npc_backtowork', 0, 0),
  (146, 33, '', 'theme_park_jabba/bib_fortuna', 'npc_reset', 0, 0),
  (146, 34, '', 'theme_park_jabba/bib_fortuna', 'npc_backtowork', 3462, 0),
  (147, 1, '', 'theme_park_jabba/g5po', 'npc_1_1', 3463, 0),
  (147, 2, '', 'theme_park_jabba/g5po', 'npc_2_1', 0, 0),
  (147, 3, '', 'theme_park_jabba/g5po', 'npc_3_1', 0, 0),
  (147, 4, '', 'theme_park_jabba/g5po', 'npc_4_1', 3464, 0),
  (147, 5, '', 'theme_park_jabba/g5po', 'npc_work_1', 3465, 0),
  (147, 6, '', 'theme_park_jabba/g5po', 'npc_failure_1', 0, 0),
  (147, 7, '', 'theme_park_jabba/g5po', 'npc_reward_1', 0, 0),
  (147, 8, '', 'theme_park_jabba/g5po', 'npc_1_2', 3466, 0),
  (147, 9, '', 'theme_park_jabba/g5po', 'npc_2_2', 0, 0),
  (147, 10, '', 'theme_park_jabba/g5po', 'npc_3_2', 0, 0),
  (147, 11, '', 'theme_park_jabba/g5po', 'npc_4_2', 3467, 0),
  (147, 12, '', 'theme_park_jabba/g5po', 'npc_work_2', 3468, 0),
  (147, 13, '', 'theme_park_jabba/g5po', 'npc_failure_2', 0, 0),
  (147, 14, '', 'theme_park_jabba/g5po', 'npc_reward_2', 0, 0),
  (147, 15, '', 'theme_park_jabba/g5po', 'npc_1_3', 3469, 0),
  (147, 16, '', 'theme_park_jabba/g5po', 'npc_2_3', 0, 0),
  (147, 17, '', 'theme_park_jabba/g5po', 'npc_3_3', 0, 0),
  (147, 18, '', 'theme_park_jabba/g5po', 'npc_4_3', 3470, 0),
  (147, 19, '', 'theme_park_jabba/g5po', 'npc_work_3', 3471, 0),
  (147, 20, '', 'theme_park_jabba/g5po', 'npc_failure_3', 0, 0),
  (147, 21, '', 'theme_park_jabba/g5po', 'npc_reward_3', 0, 0),
  (147, 22, '', 'theme_park_jabba/g5po', 'npc_1_4', 3472, 0),
  (147, 23, '', 'theme_park_jabba/g5po', 'npc_2_4', 0, 0),
  (147, 24, '', 'theme_park_jabba/g5po', 'npc_3_4', 0, 0),
  (147, 25, '', 'theme_park_jabba/g5po', 'npc_4_4', 3473, 0),
  (147, 26, '', 'theme_park_jabba/g5po', 'npc_work_4', 3474, 0),
  (147, 27, '', 'theme_park_jabba/g5po', 'npc_failure_4', 0, 0),
  (147, 28, '', 'theme_park_jabba/g5po', 'npc_reward_4', 0, 0),
  (147, 29, '', 'theme_park_jabba/g5po', 'npc_1_5', 3475, 0),
  (147, 30, '', 'theme_park_jabba/g5po', 'npc_2_5', 0, 0),
  (147, 31, '', 'theme_park_jabba/g5po', 'npc_3_5', 0, 0),
  (147, 32, '', 'theme_park_jabba/g5po', 'npc_4_5', 3476, 0),
  (147, 33, '', 'theme_park_jabba/g5po', 'npc_work_5', 3477, 0),
  (147, 34, '', 'theme_park_jabba/g5po', 'npc_failure_5', 0, 0),
  (147, 35, '', 'theme_park_jabba/g5po', 'npc_reward_5', 0, 0),
  (147, 36, '', 'theme_park_jabba/g5po', 'npc_1_6', 3478, 0),
  (147, 37, '', 'theme_park_jabba/g5po', 'npc_2_6', 0, 0),
  (147, 38, '', 'theme_park_jabba/g5po', 'npc_3_6', 0, 0),
  (147, 39, '', 'theme_park_jabba/g5po', 'npc_4_6', 3479, 0),
  (147, 40, '', 'theme_park_jabba/g5po', 'npc_work_6', 3480, 0),
  (147, 41, '', 'theme_park_jabba/g5po', 'npc_failure_6', 0, 0),
  (147, 42, '', 'theme_park_jabba/g5po', 'npc_reward_6', 0, 0),
  (147, 43, '', 'theme_park_jabba/g5po', 'npc_1_7', 3481, 0),
  (147, 44, '', 'theme_park_jabba/g5po', 'npc_2_7', 0, 0),
  (147, 45, '', 'theme_park_jabba/g5po', 'npc_3_7', 0, 0),
  (147, 46, '', 'theme_park_jabba/g5po', 'npc_4_7', 3482, 0),
  (147, 47, '', 'theme_park_jabba/g5po', 'npc_work_7', 3483, 0),
  (147, 48, '', 'theme_park_jabba/g5po', 'npc_failure_7', 0, 0),
  (147, 49, '', 'theme_park_jabba/g5po', 'npc_reward_7', 0, 0),
  (147, 50, '', 'theme_park_jabba/g5po', 'npc_1_8', 3484, 0),
  (147, 51, '', 'theme_park_jabba/g5po', 'npc_2_8', 0, 0),
  (147, 52, '', 'theme_park_jabba/g5po', 'npc_3_8', 0, 0),
  (147, 53, '', 'theme_park_jabba/g5po', 'npc_4_8', 3485, 0),
  (147, 54, '', 'theme_park_jabba/g5po', 'npc_work_8', 3486, 0),
  (147, 55, '', 'theme_park_jabba/g5po', 'npc_failure_8', 0, 0),
  (147, 56, '', 'theme_park_jabba/g5po', 'npc_reward_8', 0, 0),
  (147, 57, '', 'theme_park_jabba/g5po', 'notyet', 0, 0),
  (147, 58, '', 'theme_park_jabba/g5po', 'next', 0, 0),
  (147, 59, '', 'theme_park/messages', 'no_faction', 0, 0),
  (147, 60, '', 'theme_park_jabba/g5po', 'npc_backtowork', 0, 0),
  (147, 61, '', 'theme_park_jabba/g5po', 'npc_reset', 0, 0),
  (147, 62, '', 'theme_park_jabba/g5po', 'notit', 3487, 0),
  (140, 1, '', 'conversation/theme_park_record_keeper_jabba', 's_3ae9c534', 0, 0),
  (140, 2, '', 'conversation/theme_park_record_keeper_jabba', 's_5cc1a230', 3488, 0),
  (140, 3, '', 'conversation/theme_park_record_keeper_jabba', 's_b193a14c', 3489, 0),
  (140, 4, '', 'conversation/theme_park_record_keeper_jabba', 's_630c8b2', 0, 0),
  (140, 5, '', 'conversation/theme_park_record_keeper_jabba', 's_6d63d30d', 0, 0);

-- the givers: those who stood there already, and the others
INSERT IGNORE INTO persistent_npcs (id, parentId, family, type, firstName, lastName, posture, moodId, state, cl, faction, oX, oY, oZ, oW, x, y, z, planet_id, stf_variable_id, stf_file_id, scale) VALUES
  (47513091007, 0, 13, 'object/mobile/shared_theme_park_record_keeper_jabba.iff', '8-LOM', NULL, 0, 0, 0, 1, 1, 0, 0.4214, 0, 0.9069, -5864.7, 90.0, -6207.6, 8, '', '', 1),
  (47513091001, 1177466, 13, 'object/mobile/shared_reelo_baruk.iff', NULL, NULL, 0, 0, 0, 1, 1, 0, 0.0, 0, 1.0, -4.6, 0.3, 117.0, 8, 'reelo_baruk', 'mob/creature_names', 1),
  (47513091003, 1177499, 13, 'object/mobile/shared_barada.iff', NULL, NULL, 0, 0, 0, 1, 1, 0, -0.7068, 0, 0.7074, 36.0, 0.2, 3.0, 8, 'barada', 'mob/creature_names', 1),
  (47513091005, 1177487, 13, 'object/mobile/shared_3po_protocol_droid_silver.iff', 'G-5PO', NULL, 0, 0, 0, 1, 1, 0, 0.7068, 0, 0.7074, -13.8, 2.0, 47.0, 8, 'protocol_droid_3po_silver', 'mob/creature_names', 1);

UPDATE persistent_npcs SET family = 13 WHERE id IN (47513091007, 47513091001, 47513078777, 47513078769, 47513078741, 47513091003, 47513078679, 47513091005);
INSERT INTO persistent_npc_attributes (npc_id, attribute_id, value, `order`)
  SELECT n.npc, a.id, n.conversation, 0 FROM (SELECT 47513091007 AS npc, '140' AS conversation UNION ALL SELECT 47513091001 AS npc, '141' AS conversation UNION ALL SELECT 47513078777 AS npc, '142' AS conversation UNION ALL SELECT 47513078769 AS npc, '143' AS conversation UNION ALL SELECT 47513078741 AS npc, '144' AS conversation UNION ALL SELECT 47513091003 AS npc, '145' AS conversation UNION ALL SELECT 47513078679 AS npc, '146' AS conversation UNION ALL SELECT 47513091005 AS npc, '147' AS conversation) n
    INNER JOIN attributes a ON (a.name = 'base_conversation')
   WHERE NOT EXISTS (SELECT 1 FROM persistent_npc_attributes p WHERE p.npc_id = n.npc AND p.attribute_id = a.id);

-- the jobs. The guides of April 2005 let anybody begin whose standing isn't below -1000; players of 2004 needed
-- more than about 0: a server sets it here.
INSERT IGNORE INTO quest_series (series, planet_id, faction, standing, building_id, x, y, z, home_name, keeper_conversation, done_message) VALUES
  ('jabba', 8, 'jabba', -1000, 1177465, -5868, 90, -6202, 'Jabba''s palace', 140, 'jabba_completion_message');

INSERT IGNORE INTO quest_givers (giver_id, series, place, conversation_id, text_file) VALUES
  (1, 'jabba', 1, 141, 'theme_park_jabba/reelo_baruk'),
  (2, 'jabba', 2, 142, 'theme_park_jabba/ree_yees'),
  (3, 'jabba', 3, 143, 'theme_park_jabba/ephant_mon'),
  (4, 'jabba', 4, 144, 'theme_park_jabba/porcellus'),
  (5, 'jabba', 5, 145, 'theme_park_jabba/barada'),
  (6, 'jabba', 6, 146, 'theme_park_jabba/bib_fortuna'),
  (7, 'jabba', 7, 147, 'theme_park_jabba/g5po');

INSERT IGNORE INTO quest_definitions (quest_id, name) VALUES
  (101, 'jabbas_palace_1'),
  (102, 'jabbas_palace_2'),
  (103, 'jabbas_palace_3'),
  (104, 'jabbas_palace_4'),
  (105, 'jabbas_palace_5'),
  (106, 'jabbas_palace_6'),
  (107, 'jabbas_palace_7'),
  (108, 'jabbas_palace_8'),
  (109, 'jabbas_palace_9'),
  (110, 'jabbas_palace_10'),
  (111, 'jabbas_palace_11'),
  (112, 'jabbas_palace_12'),
  (113, 'jabbas_palace_13'),
  (114, 'jabbas_palace_14'),
  (115, 'jabbas_palace_15'),
  (116, 'jabbas_palace_16'),
  (117, 'jabbas_palace_17'),
  (118, 'jabbas_palace_18'),
  (119, 'jabbas_palace_19'),
  (120, 'jabbas_palace_20'),
  (121, 'jabbas_palace_21'),
  (122, 'jabbas_palace_22'),
  (123, 'jabbas_palace_23'),
  (124, 'jabbas_palace_24'),
  (125, 'jabbas_palace_25'),
  (126, 'jabbas_palace_26'),
  (127, 'jabbas_palace_27');

INSERT IGNORE INTO quest_jobs (quest_id, giver_id, number, kind, target, target_name, helper, helpers, all_die, speaks, stranger, brings_family, brings_type, carries_family, carries_type, waypoint, seconds) VALUES
  (101, 1, 1, 'kill', 12600, '', 12601, 1, 0, 0, '', 0, 0, 0, 0, 'Tusken raid leader', 0),
  (102, 1, 2, 'kill', 7045, '', 7045, 4, 1, 1, '', 0, 0, 0, 0, 'Valarian''s thieves', 0),
  (103, 1, 3, 'escort', 12615, 'Jabba''s visitor', 7045, 4, 0, 1, 'dontknowyou', 0, 0, 0, 0, 'Jabba''s visitor', 0),
  (104, 2, 1, 'kill', 7046, '', 7045, 3, 1, 1, '', 0, 0, 0, 0, 'Sirad''s rivals', 0),
  (105, 2, 2, 'take', 7029, '', 7029, 3, 0, 1, '', 9, 3003, 0, 0, 'Crashed starship', 0),
  (106, 2, 3, 'deliver', 12616, 'Sirad Far', 0, 0, 0, 1, 'dontknowyou', 0, 0, 9, 3003, 'Sirad Far', 0),
  (107, 3, 1, 'kill', 12603, '', 7045, 1, 1, 1, '', 0, 0, 0, 0, 'Valarian''s thugs', 0),
  (108, 3, 2, 'take', 12605, 'a courier', 7045, 2, 0, 1, '', 9, 3030, 0, 0, 'Valarian''s courier', 0),
  (109, 3, 3, 'deliver', 12616, 'Sirad Far', 12602, 1, 0, 1, 'dontknowyou', 0, 0, 9, 3030, 'Sirad Far', 0),
  (110, 4, 1, 'take', 12606, '', 12607, 2, 0, 0, '', 9, 3500, 0, 0, 'The Prefect''s kaadu', 0),
  (111, 4, 2, 'take', 12608, 'a veterinarian', 12604, 2, 0, 1, '', 9, 3005, 0, 0, 'The veterinarian', 0),
  (112, 4, 3, 'take', 12609, 'Meat Beast', 0, 0, 0, 0, '', 9, 60, 0, 0, 'The Meat Beast', 0),
  (113, 5, 1, 'take', 12610, '', 12603, 1, 0, 1, '', 9, 3019, 0, 0, 'Valarian''s thug', 0),
  (114, 5, 2, 'deliver', 12617, 'Tiem Rutnar', 0, 0, 0, 1, 'gotowork', 0, 0, 9, 3019, 'Tiem Rutnar', 0),
  (115, 5, 3, 'destroy', 0, '', 12604, 4, 0, 1, '', 0, 0, 0, 0, 'Valarian''s warehouse', 30),
  (116, 6, 1, 'escort', 12618, 'Romo Vax', 0, 0, 0, 1, 'ohterescort', 0, 0, 0, 0, 'Romo Vax', 0),
  (117, 6, 2, 'kill', 12611, 'Hizram Riean', 12604, 2, 0, 1, '', 0, 0, 0, 0, 'Romo Vax'' bounty hunter', 0),
  (118, 6, 3, 'deliver', 12620, 'Naeton Baykurr', 0, 0, 0, 1, 'ohterescort', 9, 3015, 0, 0, 'Naeton Baykurr', 0),
  (119, 6, 4, 'kill', 12612, '', 7039, 3, 1, 1, '', 0, 0, 0, 0, 'The slavers', 0),
  (120, 7, 1, 'escort', 12619, 'Scrib Leras', 7046, 2, 0, 1, 'gotowork', 0, 0, 0, 0, 'Scrib Leras', 0),
  (121, 7, 2, 'kill', 12613, 'an interrogator', 7046, 3, 0, 1, '', 0, 0, 0, 0, 'The interrogator', 0),
  (122, 7, 3, 'take', 12605, 'a courier', 7046, 2, 0, 1, '', 9, 3030, 0, 0, 'The traitor''s courier', 0),
  (123, 7, 4, 'kill', 12603, '', 7046, 2, 1, 1, '', 0, 0, 0, 0, 'Valarian''s strike team', 0),
  (124, 7, 5, 'deliver', 12620, 'Belshu Dadar', 0, 0, 0, 1, 'gotowork', 0, 0, 9, 3015, 'Belshu Dadar', 0),
  (125, 7, 6, 'kill', 12614, '', 7046, 2, 1, 1, '', 0, 0, 0, 0, 'Dadar''s bounty hunters', 0),
  (126, 7, 7, 'deliver', 12620, 'Sliv Jurek', 0, 0, 0, 1, 'gotowork', 9, 3029, 9, 3015, 'Sliv Jurek', 0),
  (127, 7, 8, 'steal', 0, '', 7046, 4, 0, 1, '', 9, 2668, 0, 0, 'Valarian''s warehouse', 0);

INSERT IGNORE INTO quest_rewards (quest_id, step, place, kind, what, item_family, item_type, amount, one_of) VALUES
  (101, 2, 0, 'credits', '', 0, 0, 50, 0),
  (102, 2, 0, 'credits', '', 0, 0, 150, 0),
  (103, 2, 1, 'faction', 'jabba', 0, 0, 25, 0),
  (103, 2, 10, 'item', '', 13, 3501, 6, 1),
  (103, 2, 11, 'item', '', 13, 3502, 4, 1),
  (103, 2, 12, 'item', '', 13, 3503, 5, 1),
  (103, 2, 13, 'item', '', 13, 3504, 5, 1),
  (103, 2, 14, 'item', '', 13, 3505, 5, 1),
  (104, 2, 0, 'credits', '', 0, 0, 250, 0),
  (105, 2, 0, 'credits', '', 0, 0, 350, 0),
  (106, 2, 1, 'faction', 'jabba', 0, 0, 50, 0),
  (106, 2, 10, 'item', '', 7, 917, 1, 1),
  (106, 2, 11, 'item', '', 7, 964, 1, 1),
  (106, 2, 12, 'item', '', 7, 1104, 1, 1),
  (107, 2, 0, 'credits', '', 0, 0, 450, 0),
  (108, 2, 0, 'credits', '', 0, 0, 550, 0),
  (109, 2, 1, 'faction', 'jabba', 0, 0, 75, 0),
  (109, 2, 10, 'item', '', 5, 3506, 1, 1),
  (109, 2, 11, 'item', '', 5, 3507, 1, 1),
  (109, 2, 12, 'item', '', 5, 3508, 1, 1),
  (109, 2, 13, 'item', '', 5, 3509, 1, 1),
  (109, 2, 14, 'item', '', 5, 3510, 1, 1),
  (110, 2, 0, 'credits', '', 0, 0, 650, 0),
  (111, 2, 0, 'credits', '', 0, 0, 750, 0),
  (112, 2, 1, 'faction', 'jabba', 0, 0, 100, 0),
  (112, 2, 10, 'item', '', 9, 3511, 1, 0),
  (113, 2, 0, 'credits', '', 0, 0, 850, 0),
  (114, 2, 0, 'credits', '', 0, 0, 950, 0),
  (115, 2, 1, 'faction', 'jabba', 0, 0, 125, 0),
  (115, 2, 10, 'item', '', 10, 2558, 1, 0),
  (116, 2, 0, 'credits', '', 0, 0, 1050, 0),
  (117, 2, 0, 'credits', '', 0, 0, 1150, 0),
  (118, 2, 0, 'credits', '', 0, 0, 1250, 0),
  (119, 2, 1, 'faction', 'jabba', 0, 0, 150, 0),
  (119, 2, 10, 'item', '', 9, 3512, 1, 1),
  (119, 2, 11, 'item', '', 9, 3513, 1, 1),
  (120, 2, 0, 'credits', '', 0, 0, 1350, 0),
  (121, 2, 0, 'credits', '', 0, 0, 1450, 0),
  (122, 2, 0, 'credits', '', 0, 0, 1550, 0),
  (123, 2, 0, 'credits', '', 0, 0, 1650, 0),
  (124, 2, 0, 'credits', '', 0, 0, 1750, 0),
  (125, 2, 0, 'credits', '', 0, 0, 1850, 0),
  (126, 2, 0, 'credits', '', 0, 0, 1950, 0),
  (127, 2, 0, 'credits', '', 0, 0, 2000, 0),
  (127, 2, 1, 'faction', 'jabba', 0, 0, 200, 0),
  (127, 2, 10, 'item', '', 9, 3514, 1, 0),
  (127, 2, 2, 'badge', 'bdg_thm_park_jabba_badge', 0, 0, 1, 0);

INSERT IGNORE INTO quest_series_rooms (series, cell_id, giver_id, warning, door_x, door_y, door_z) VALUES
  ('jabba', 1177467, 2, '@theme_park_jabba/warning:ree_yees', 0, 0.2, 109.2),
  ('jabba', 1177484, 4, '@theme_park_jabba/warning:porcellus', 24.5, 0.2, 0),
  ('jabba', 1177484, 4, '@theme_park_jabba/warning:porcellus', 8, 0.2, -3),
  ('jabba', 1177487, 5, '@theme_park_jabba/warning:barada', -2, 2, 54),
  ('jabba', 1177487, 5, '@theme_park_jabba/warning:barada', -6, 3, 21),
  ('jabba', 1177486, 0, '@theme_park_jabba/warning:jabba', -50.5, 3, 40),
  ('jabba', 1177502, 0, '@theme_park_jabba/warning:jabba', 26, -11, 45);

