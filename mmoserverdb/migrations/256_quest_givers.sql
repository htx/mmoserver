-- People in towns and outposts who hand out jobs, a few each (docs/GIVERS.md): what they need besides the tables of the theme
-- parks (migrations 241 and 250), and what all of them share. Migrations 257 to 265 are the people themselves. Written by
-- tools/reference/quest_givers_sql.py: edit that, not this.
--
-- Needs migrations 250 to 255. Safe to run twice; without it the theme parks are as they were.
USE swganh;

ALTER TABLE quest_series
  ADD COLUMN IF NOT EXISTS single TINYINT(1) UNSIGNED NOT NULL DEFAULT 0 COMMENT '1: whoever works for one of these works for no other of them at the same time',
  ADD COLUMN IF NOT EXISTS needs VARCHAR(32) NOT NULL DEFAULT '' COMMENT 'the series that has to be done before',
  ADD COLUMN IF NOT EXISTS nearest SMALLINT(5) UNSIGNED NOT NULL DEFAULT 850 COMMENT 'how far off a job is: metres',
  ADD COLUMN IF NOT EXISTS furthest SMALLINT(5) UNSIGNED NOT NULL DEFAULT 1250,
  ADD COLUMN IF NOT EXISTS keeper_quest VARCHAR(64) NOT NULL DEFAULT '' COMMENT 'where one can decide only once at the record keeper: the quest that remembers it',
  ADD COLUMN IF NOT EXISTS keeper_over INT(10) UNSIGNED NOT NULL DEFAULT 0 COMMENT 'the page of the record keeper from then on';

ALTER TABLE quest_jobs
  ADD COLUMN IF NOT EXISTS more TINYINT(3) UNSIGNED NOT NULL DEFAULT 0 COMMENT 'how many texts (npc_more_1 ...) the target has for whoever asks him again',
  ADD COLUMN IF NOT EXISTS at_x FLOAT NULL COMMENT 'where it is, if that is always the same place',
  ADD COLUMN IF NOT EXISTS at_z FLOAT NULL,
  MODIFY waypoint VARCHAR(160) NOT NULL COMMENT 'its name in the datapad: a text of the client, or as it is',
  MODIFY back VARCHAR(160) NOT NULL DEFAULT '' COMMENT 'the name of the one to the giver; empty: the home_name';
ALTER TABLE quest_givers MODIFY text_file VARCHAR(128) NOT NULL COMMENT 'the client''s file with his texts';

INSERT IGNORE INTO conversation_event_types (id, description) VALUES
  (50, 'jobs: work for this one instead of another'),
  (51, 'jobs: the record keeper leaves everything as it is');

INSERT INTO config_zone_scripts (planet_id, file, priority)
  SELECT p.planet_id, 'script/quests/jobs.cs', 0 FROM planet p
   WHERE p.planet_id < 10 AND NOT EXISTS (SELECT 1 FROM config_zone_scripts c WHERE c.planet_id = p.planet_id AND c.file = 'script/quests/jobs.cs');

-- who comes along with others, where the server has no such people yet
DROP TEMPORARY TABLE IF EXISTS giver_people;
CREATE TEMPORARY TABLE giver_people (id BIGINT PRIMARY KEY, base BIGINT, model VARCHAR(128), name VARCHAR(64), level INT, ham_min INT, ham_max INT, damage_min INT, damage_max INT, xp INT, grp VARCHAR(64)) DEFAULT CHARSET=utf8;
INSERT INTO giver_people VALUES
  (19501, 12248, 'object/mobile/shared_dressed_rebel_trooper_bith_m_01.iff', 'abandoned_rebel_private', 14, 2000, 2400, 150, 160, 714, NULL),
  (19502, 5931, 'object/mobile/shared_angler_hue.iff', 'angler', 18, 3600, 4400, 170, 180, 1426, NULL),
  (19503, 14140, 'object/mobile/shared_dressed_criminal_assassin_human_male_01.iff', 'assassin', 20, 4500, 5500, 190, 200, 1803, NULL),
  (19504, 14117, 'object/mobile/shared_dressed_black_sun_thug.iff', 'black_sun_initiate', 16, 2900, 3500, 160, 170, 1102, NULL),
  (19505, 14117, 'object/mobile/shared_dressed_black_sun_henchman.iff', 'black_sun_smuggler', 18, 3600, 4400, 170, 180, 1426, NULL),
  (19506, 3709, 'object/mobile/shared_borgle_hue.iff', 'blood_thirsty_borgle', 12, 1245, 1550, 125, 135, 520, NULL),
  (19507, 14117, 'object/mobile/shared_dressed_tatooine_desert_demon_bodyguard.iff', 'bodyguard', 9, 680, 830, 80, 90, 292, 'Thug'),
  (19508, 11203, 'object/mobile/shared_dressed_borvos_thug.iff', 'borvos_thug', 7, 270, 330, 55, 65, 147, 'Borvo'),
  (19509, 14140, 'object/mobile/shared_dressed_bountyhunter_trainer_01.iff', 'bounty_hunter', 18, 3600, 4400, 170, 180, 1426, NULL),
  (19510, 14117, 'object/mobile/shared_dressed_brawler_trainer_02.iff', 'brawler', 8, 475, 580, 68, 78, 220, NULL),
  (19511, 14117, 'object/mobile/shared_human_male.iff', 'brigand', 8, 475, 580, 68, 78, 220, NULL),
  (19512, 14117, 'object/mobile/shared_dressed_criminal_thug_human_male_01.iff', 'assassin', 18, 3600, 4400, 170, 180, 1426, NULL),
  (19513, 14140, 'object/mobile/shared_dressed_criminal_thug_zabrak_male_01.iff', 'brigand_leader', 16, 2900, 3500, 160, 170, 1102, NULL),
  (19514, 5902, NULL, NULL, 14, 2000, 2400, 150, 160, 714, NULL),
  (19515, 5902, NULL, NULL, 14, 2000, 2400, 150, 160, 714, NULL),
  (19516, 12105, 'object/mobile/shared_dressed_corsec_pilot_human_male_01.iff', 'corsec_agent', 15, 2450, 2950, 155, 165, 908, NULL),
  (19517, 12105, 'object/mobile/shared_dressed_corsec_pilot_human_female_01.iff', 'corsec_cadet', 9, 680, 830, 80, 90, 292, NULL),
  (19518, 12105, 'object/mobile/shared_dressed_corsec_captain_human_female_01.iff', 'corsec_captain', 20, 4500, 5500, 190, 200, 1803, NULL),
  (19519, 12105, 'object/mobile/shared_dressed_corsec_detective_human_male_01.iff', 'corsec_investigator', 14, 2000, 2400, 150, 160, 714, NULL),
  (19520, 12105, 'object/mobile/shared_dressed_corsec_officer_human_female_01.iff', 'corsec_master_sergeant', 16, 2900, 3500, 160, 170, 1102, NULL),
  (19521, 12105, 'object/mobile/shared_dressed_mercenary_weak_hum_m.iff', 'corsec_rogue', 15, 2450, 2950, 155, 165, 908, NULL),
  (19522, 12105, 'object/mobile/shared_dressed_corsec_officer_human_male_01.iff', 'corsec_trooper', 12, 1245, 1550, 125, 135, 520, NULL),
  (19523, 7612, 'object/mobile/shared_dressed_criminal_thug_human_male_01.iff', 'criminal', 12, 1245, 1550, 125, 135, 520, 'Thug'),
  (19524, 10406, NULL, NULL, 70, 10720, 13160, 516, 670, 6767, NULL),
  (19525, 12237, 'object/mobile/shared_dark_trooper.iff', 'dark_trooper', 35, 8800, 10800, 320, 340, 3642, NULL),
  (19526, 5005, NULL, NULL, 18, 3600, 4400, 170, 180, 1426, NULL),
  (19527, 5007, NULL, NULL, 14, 2000, 2400, 150, 160, 714, NULL),
  (19528, 5009, NULL, NULL, 16, 2900, 3500, 160, 170, 1102, NULL),
  (19529, 10945, NULL, NULL, 30, 8400, 10200, 280, 290, 3188, NULL),
  (19530, 10854, NULL, NULL, 20, 4500, 5500, 190, 200, 1803, NULL),
  (19531, 10856, NULL, NULL, 35, 8800, 10800, 320, 340, 3642, NULL),
  (19532, 5014, NULL, NULL, 16, 2900, 3500, 160, 170, 1102, NULL),
  (19533, 7606, 'object/mobile/shared_gungan_male.iff', 'gungan_mercenary', 14, 2000, 2400, 150, 160, 714, 'Gungan'),
  (19534, 7606, 'object/mobile/shared_gungan_male.iff', NULL, 12, 1245, 1550, 125, 135, 520, 'Gungan'),
  (19535, 7025, 'object/mobile/shared_dressed_tatooine_jabba_thug.iff', NULL, 16, 2900, 3500, 160, 170, 1102, 'Hutt'),
  (19536, 5209, NULL, NULL, 30, 8400, 10200, 280, 290, 3188, NULL),
  (19537, 5209, NULL, NULL, 30, 8400, 10200, 280, 290, 3188, NULL),
  (19538, 14140, 'object/mobile/shared_ig_assassin_droid.iff', 'ig_assassin_droid', 22, 5400, 6600, 210, 220, 2219, 'Thug'),
  (19539, 12242, 'object/mobile/shared_dressed_imperial_officer_m.iff', 'imperial_sergeant', 14, 2000, 2400, 150, 160, 714, 'Imperial'),
  (19540, 12259, 'object/mobile/shared_dressed_imperial_gunner_m.iff', 'imperial_sharpshooter', 16, 2900, 3500, 160, 170, 1102, NULL),
  (19541, 12259, 'object/mobile/shared_dressed_imperial_soldier_m.iff', 'imperial_staff_corporal', 13, 1500, 1900, 130, 140, 610, NULL),
  (19542, 12259, 'object/mobile/shared_dressed_imperial_soldier_m.iff', 'imperial_trooper', 12, 1245, 1550, 125, 135, 520, NULL),
  (19543, 12242, 'object/mobile/shared_dressed_imperial_officer_m_2.iff', 'imperial_warrant_officer_i', 16, 2900, 3500, 160, 170, 1102, 'Imperial'),
  (19544, 14117, 'object/mobile/shared_dressed_criminal_smuggler_human_female_01.iff', 'industrial_spy', 9, 680, 830, 80, 90, 292, NULL),
  (19545, 10005, NULL, NULL, 14, 2000, 2400, 150, 160, 714, NULL),
  (19546, 5904, 'object/mobile/shared_kliknik_hue.iff', 'kliknik', 16, 2900, 3500, 160, 170, 1102, NULL),
  (19547, 5330, 'object/mobile/shared_lantern_bird_hue.iff', 'lantern_bird', 15, 2450, 2950, 155, 165, 908, NULL),
  (19548, 11618, 'object/mobile/shared_dressed_talus_sif_mercenary_trand_01.iff', 'liberation_reactionist', 14, 2000, 2400, 150, 160, 714, NULL),
  (19549, 10937, NULL, NULL, 45, 9350, 11450, 375, 458, 4552, NULL),
  (19550, 11020, NULL, NULL, 14, 2000, 2400, 150, 160, 714, NULL),
  (19551, 7612, 'object/mobile/shared_dressed_mercenary_weak_hum_m.iff', 'mercenary', 14, 2000, 2400, 150, 160, 714, 'Mercenary'),
  (19552, 14117, 'object/mobile/shared_dressed_tatooine_moisture_farmer.iff', 'moisture_farmer', 4, 110, 140, 40, 45, 62, NULL),
  (19553, 7614, NULL, NULL, 13, 1500, 1900, 130, 140, 610, NULL),
  (19554, 10602, NULL, NULL, 50, 9600, 11800, 420, 550, 5007, NULL),
  (19555, 10604, NULL, NULL, 75, 11000, 13500, 540, 700, 7207, NULL),
  (19556, 10604, 'object/mobile/shared_dressed_dathomir_nightsister_protector.iff', 'nightsister_protector', 120, 16333, 20667, 750, 1100, 11286, NULL),
  (19557, 10605, NULL, NULL, 75, 11000, 13500, 540, 700, 7207, NULL),
  (19558, 10606, NULL, NULL, 75, 11000, 13500, 540, 700, 7207, NULL),
  (19559, 10601, NULL, NULL, 20, 4500, 5500, 190, 200, 1803, NULL),
  (19560, 10604, 'object/mobile/shared_dressed_dathomir_nightsister_slave.iff', 'nightsister_slave', 8, 475, 580, 68, 78, 220, NULL),
  (19561, 10604, 'object/mobile/shared_dressed_dathomir_nightsister_spellweaver.iff', 'nightsister_spell_weaver', 100, 14000, 18000, 650, 900, 9429, NULL),
  (19562, 10607, NULL, NULL, 85, 12200, 15300, 584, 780, 8096, NULL),
  (19563, 14117, 'object/mobile/shared_dressed_criminal_thug_human_male_01.iff', 'criminal', 7, 270, 330, 55, 65, 147, 'Thug'),
  (19564, 11020, 'object/mobile/shared_dressed_marooned_pirate_hum_m.iff', 'pirate', 14, 2000, 2400, 150, 160, 714, NULL),
  (19565, 14117, 'object/mobile/shared_dressed_criminal_smuggler_human_female_01.iff', 'poacher_talus', 14, 2000, 2400, 150, 160, 714, NULL),
  (19566, 14140, 'object/mobile/shared_dressed_dathomir_prisoner_01.iff', 'prisoner', 14, 2000, 2400, 150, 160, 714, NULL),
  (19567, 14117, 'object/mobile/shared_dressed_criminal_thug_human_male_01.iff', NULL, 9, 680, 830, 80, 90, 292, 'Thug'),
  (19568, 14117, 'object/mobile/shared_dressed_criminal_thug_human_male_01.iff', NULL, 5, 163, 203, 45, 52, 90, 'Thug'),
  (19569, 14117, 'object/mobile/shared_r5.iff', 'r5', 3, 103, 130, 36, 42, 42, NULL),
  (19570, 12248, 'object/mobile/shared_dressed_rebel_brigadier_general_bith_male.iff', 'rebel_brigadier_general', 26, 7440, 9080, 248, 258, 2747, NULL),
  (19571, 12248, 'object/mobile/shared_dressed_rebel_first_lieutenant_bothan_male_01.iff', 'rebel_first_lieutenant', 18, 3600, 4400, 170, 180, 1426, NULL),
  (19572, 12255, 'object/mobile/shared_dressed_rebel_medic3_moncal_female_01.iff', 'rebel_medic', 14, 2000, 2400, 150, 160, 714, NULL),
  (19573, 12255, 'object/mobile/shared_dressed_rebel_scout_bothan_male_01.iff', 'rebel_scout', 13, 1500, 1900, 130, 140, 610, NULL),
  (19574, 12255, 'object/mobile/shared_dressed_rebel_specforce_pathfinder_human_male_01.iff', 'rebel_specforce_pathfinder', 18, 3600, 4400, 170, 180, 1426, NULL),
  (19575, 12248, 'object/mobile/shared_dressed_rebel_specforce_sergeant_bothan_male_01.iff', 'rebel_specforce_sergeant', 20, 4500, 5500, 190, 200, 1803, NULL),
  (19576, 12248, 'object/mobile/shared_dressed_rebel_surface_marshal_moncal_female_01.iff', 'rebel_surface_marshal', 21, 4950, 6050, 200, 210, 2011, NULL),
  (19577, 12255, 'object/mobile/shared_dressed_rebel_trooper_bith_m_01.iff', 'rebel_trooper', 14, 2000, 2400, 150, 160, 714, NULL),
  (19578, 7612, 'object/mobile/shared_dressed_criminal_thug_human_male_02.iff', 'rogue', 9, 680, 830, 80, 90, 292, 'Thug'),
  (19579, 14130, NULL, NULL, 12, 1245, 1550, 125, 135, 520, NULL),
  (19580, 5120, NULL, NULL, 21, 4950, 6050, 200, 210, 2011, NULL),
  (19581, 12208, 'object/mobile/shared_dressed_scout_trooper_white_white.iff', 'scout_trooper', 23, 6000, 7333, 220, 230, 2358, NULL),
  (19582, 10226, NULL, NULL, 13, 1500, 1900, 130, 140, 610, NULL),
  (19583, 12248, 'object/mobile/shared_dressed_rebel_specforce_guerilla_human_male_01.iff', 'senior_specforce_guerrilla', 22, 5400, 6600, 210, 220, 2219, NULL),
  (19584, 12248, 'object/mobile/shared_dressed_rebel_specforce_pathfinder_human_male_01.iff', 'senior_specforce_pathfinder', 22, 5400, 6600, 210, 220, 2219, NULL),
  (19585, 10615, NULL, NULL, 95, 13400, 17100, 628, 860, 8985, NULL),
  (19586, 10614, 'object/mobile/shared_dressed_dathomir_sing_mt_clan_guardian.iff', 'singing_mtn_clan_guardian', 130, 17500, 22000, 800, 1200, 12214, NULL),
  (19587, 10613, NULL, NULL, 75, 11000, 13500, 540, 700, 7207, NULL),
  (19588, 10614, NULL, NULL, 75, 11000, 13500, 540, 700, 7207, NULL),
  (19589, 14117, 'object/mobile/shared_dressed_hoodlum_zabrak_female_01.iff', NULL, 9, 680, 830, 80, 90, 292, NULL),
  (19590, 14117, 'object/mobile/shared_dressed_criminal_slicer_human_male_01.iff', 'smuggler', 14, 2000, 2400, 150, 160, 714, 'Thug'),
  (19591, 12255, 'object/mobile/shared_dressed_rebel_specforce_guerilla_human_male_01.iff', 'rebel_specforce_guerrilla', 18, 3600, 4400, 170, 180, 1426, NULL),
  (19592, 12248, 'object/mobile/shared_dressed_rebel_specforce_guerilla_human_male_01.iff', 'specforce_major', 25, 7200, 8800, 240, 250, 2637, NULL),
  (19593, 12238, 'object/mobile/shared_dressed_stormtrooper_commando1_m.iff', 'storm_commando', 30, 8400, 10200, 280, 290, 3188, NULL),
  (19594, 12238, 'object/mobile/shared_dressed_stormtrooper_rifleman_m.iff', 'stormtrooper_rifleman', 25, 7200, 8800, 240, 250, 2637, NULL),
  (19595, 14140, 'object/mobile/shared_dressed_bountyhunter_trainer_03.iff', 'bounty_hunter', 25, 7200, 8800, 240, 250, 2637, NULL),
  (19596, 12238, 'object/mobile/shared_dressed_swamp_trooper.iff', 'swamp_trooper', 25, 7200, 8800, 240, 250, 2637, NULL),
  (19597, 14140, 'object/mobile/shared_dressed_unarmed_trainer_01.iff', 'teras_kasi_master', 22, 5400, 6600, 210, 220, 2219, NULL),
  (19598, 7612, 'object/mobile/shared_dressed_criminal_thug_human_male_02.iff', 'terrorist', 14, 2000, 2400, 150, 160, 714, 'Thug'),
  (19599, 14117, 'object/mobile/shared_dressed_kobola_thief_rodian_male_01.iff', 'thief', 9, 680, 830, 80, 90, 292, 'Thug'),
  (19600, 7612, 'object/mobile/shared_dressed_criminal_thug_human_male_01.iff', 'thug', 7, 270, 330, 55, 65, 147, 'Thug'),
  (19601, 10020, NULL, NULL, 20, 4500, 5500, 190, 200, 1803, NULL),
  (19602, 10020, 'object/mobile/shared_tusken_raider.iff', 'tusken_raider', 45, 9350, 11450, 375, 458, 4552, NULL),
  (19603, 3137, 'object/mobile/shared_corellian_slice_hound.iff', NULL, 12, 1245, 1550, 125, 135, 520, NULL);

INSERT IGNORE INTO non_persistent_npcs (id, family, species_id, loot_group_id, type, stf_variable_id, stf_file_id, level, faction, posture, moodID, state, scale)
  SELECT p.id, n.family, n.species_id, n.loot_group_id, IFNULL(p.model, n.type), IFNULL(p.name, n.stf_variable_id), n.stf_file_id, p.level, n.faction, n.posture, n.moodID, n.state, n.scale
    FROM giver_people p INNER JOIN non_persistent_npcs n ON (n.id = p.base);
INSERT INTO non_persistent_npc_attributes (npc_id, attribute_id, value, `order`)
  SELECT p.id, a.attribute_id, CASE t.name WHEN 'creature_ham_min' THEN p.ham_min WHEN 'creature_ham_max' THEN p.ham_max WHEN 'creature_damage_min' THEN p.damage_min WHEN 'creature_damage_max' THEN p.damage_max
         WHEN 'creature_xp' THEN p.xp WHEN 'creature_faction_points' THEN GREATEST(1, FLOOR(p.ham_max / 100)) WHEN 'creature_social_group' THEN IFNULL(p.grp, a.value)
         WHEN 'creature_is_aggressive' THEN 0 WHEN 'creature_is_roaming' THEN 0 WHEN 'stalking' THEN 0
         ELSE IF(t.name IN ('creature_health', 'creature_action', 'creature_mind', 'creature_constitution', 'creature_focus', 'creature_quickness', 'creature_stamina', 'creature_strength', 'creature_willpower'), FLOOR((p.ham_min + p.ham_max) / 2), a.value) END, a.`order`
    FROM giver_people p INNER JOIN non_persistent_npc_attributes a ON (a.npc_id = p.base) INNER JOIN attributes t ON (t.id = a.attribute_id)
   WHERE NOT EXISTS (SELECT 1 FROM non_persistent_npc_attributes b WHERE b.npc_id = p.id);
DROP TEMPORARY TABLE giver_people;

-- the things of the jobs, and those that givers pay with and that weren't there yet
INSERT IGNORE INTO item_types (id, object_string, stf_name, stf_file, stf_detail_name, stf_detail_file, bazaar_category, equipSlots, equipRestrictions, complete, b_isSitable, container) VALUES
  (7001, 'object/tangible/mission/quest_item/shared_aaph_koden_q1_needed.iff', 'aaph_koden_q1_needed', 'loot_tato_n', 'aaph_koden_q1_needed', 'loot_tato_d', 8192, '0', 0, 'No', 0, 0),
  (7002, 'object/tangible/mission/quest_item/shared_bren_kingal_q1_needed.iff', 'bren_kingal_q1_needed', 'loot_tato_n', 'bren_kingal_q1_needed', 'loot_tato_d', 8192, '0', 0, 'No', 0, 0),
  (7003, 'object/tangible/mission/quest_item/shared_bren_kingal_q2_needed.iff', 'bren_kingal_q2_needed', 'loot_tato_n', 'bren_kingal_q2_needed', 'loot_tato_d', 8192, '0', 0, 'No', 0, 0),
  (7004, 'object/tangible/mission/quest_item/shared_bren_kingal_q3_needed.iff', 'bren_kingal_q3_needed', 'loot_tato_n', 'bren_kingal_q3_needed', 'loot_tato_d', 8192, '0', 0, 'No', 0, 0),
  (7005, 'object/tangible/mission/quest_item/shared_bren_kingal_q4_needed.iff', 'bren_kingal_q4_needed', 'loot_tato_n', 'bren_kingal_q4_needed', 'loot_tato_d', 8192, '0', 0, 'No', 0, 0),
  (7006, 'object/tangible/mission/quest_item/shared_fixer_q1_needed.iff', 'fixer_q1_needed', 'loot_tato_n', 'fixer_q1_needed', 'loot_tato_d', 8192, '0', 0, 'No', 0, 0),
  (7007, 'object/tangible/mission/quest_item/shared_fixer_q3_needed.iff', 'fixer_q3_needed', 'loot_tato_n', 'fixer_q3_needed', 'loot_tato_d', 8192, '0', 0, 'No', 0, 0),
  (7008, 'object/tangible/mission/quest_item/shared_hedon_istee_q3_needed.iff', 'hedon_istee_q3_needed', 'loot_tato_n', 'hedon_istee_q3_needed', 'loot_tato_d', 8192, '0', 0, 'No', 0, 0),
  (7009, 'object/tangible/mission/quest_item/shared_ikka_gesul_q2_needed.iff', 'ikka_gesul_q2_needed', 'loot_tato_n', 'ikka_gesul_q2_needed', 'loot_tato_d', 8192, '0', 0, 'No', 0, 0),
  (7010, 'object/tangible/mission/quest_item/shared_kaeline_ungasan_q1_needed.iff', 'kaeline_ungasan_q1_needed', 'loot_tato_n', 'kaeline_ungasan_q1_needed', 'loot_tato_d', 8192, '0', 0, 'No', 0, 0),
  (7011, 'object/tangible/mission/quest_item/shared_kaeline_ungasan_q2_needed.iff', 'kaeline_ungasan_q2_needed', 'loot_tato_n', 'kaeline_ungasan_q2_needed', 'loot_tato_d', 8192, '0', 0, 'No', 0, 0),
  (7012, 'object/tangible/mission/quest_item/shared_kitster_banai_q5_needed.iff', 'kitster_banai_q5_needed', 'loot_tato_n', 'kitster_banai_q5_needed', 'loot_tato_d', 8192, '0', 0, 'No', 0, 0),
  (7013, 'object/tangible/mission/quest_item/shared_kormund_thrylle_q1_needed.iff', 'kormund_thrylle_q1_needed', 'loot_tato_n', 'kormund_thrylle_q1_needed', 'loot_tato_d', 8192, '0', 0, 'No', 0, 0),
  (7014, 'object/tangible/mission/quest_item/shared_mat_rags_q1_needed.iff', 'mat_rags_q1_needed', 'loot_tato_n', 'mat_rags_q1_needed', 'loot_tato_d', 8192, '0', 0, 'No', 0, 0),
  (7015, 'object/tangible/mission/quest_item/shared_mat_rags_q2_needed.iff', 'mat_rags_q2_needed', 'loot_tato_n', 'mat_rags_q2_needed', 'loot_tato_d', 8192, '0', 0, 'No', 0, 0),
  (7016, 'object/tangible/mission/quest_item/shared_mat_rags_q3_needed.iff', 'mat_rags_q3_needed', 'loot_tato_n', 'mat_rags_q3_needed', 'loot_tato_d', 8192, '0', 0, 'No', 0, 0),
  (7017, 'object/tangible/mission/quest_item/shared_mat_rags_q4_needed.iff', 'mat_rags_q4_needed', 'loot_tato_n', 'mat_rags_q4_needed', 'loot_tato_d', 8192, '0', 0, 'No', 0, 0),
  (7018, 'object/tangible/mission/quest_item/shared_melios_purl_q2_needed.iff', 'melios_purl_q2_needed', 'loot_tato_n', 'melios_purl_q2_needed', 'loot_tato_d', 8192, '0', 0, 'No', 0, 0),
  (7019, 'object/tangible/mission/quest_item/shared_melios_purl_q3_needed.iff', 'melios_purl_q3_needed', 'loot_tato_n', 'melios_purl_q3_needed', 'loot_tato_d', 8192, '0', 0, 'No', 0, 0),
  (7020, 'object/tangible/mission/quest_item/shared_rakir_banai_q2_needed.iff', 'rakir_banai_q2_needed', 'loot_tato_n', 'rakir_banai_q2_needed', 'loot_tato_d', 8192, '0', 0, 'No', 0, 0),
  (7021, 'object/tangible/mission/quest_item/shared_rakir_banai_q4_needed.iff', 'rakir_banai_q4_needed', 'loot_tato_n', 'rakir_banai_q4_needed', 'loot_tato_d', 8192, '0', 0, 'No', 0, 0),
  (7022, 'object/tangible/mission/quest_item/shared_stella_q1_needed.iff', 'stella_q1_needed', 'loot_tato_n', 'stella_q1_needed', 'loot_tato_d', 8192, '0', 0, 'No', 0, 0),
  (7023, 'object/tangible/mission/quest_item/shared_stella_q2_needed.iff', 'stella_q2_needed', 'loot_tato_n', 'stella_q2_needed', 'loot_tato_d', 8192, '0', 0, 'No', 0, 0),
  (7024, 'object/tangible/mission/quest_item/shared_stella_q3_needed.iff', 'stella_q3_needed', 'loot_tato_n', 'stella_q3_needed', 'loot_tato_d', 8192, '0', 0, 'No', 0, 0),
  (7025, 'object/tangible/mission/quest_item/shared_tekil_barje_q1_needed.iff', 'tekil_barje_q1_needed', 'loot_tato_n', 'tekil_barje_q1_needed', 'loot_tato_d', 8192, '0', 0, 'No', 0, 0),
  (7026, 'object/tangible/mission/quest_item/shared_vardias_tyne_q2_needed.iff', 'vardias_tyne_q2_needed', 'loot_tato_n', 'vardias_tyne_q2_needed', 'loot_tato_d', 8192, '0', 0, 'No', 0, 0),
  (7027, 'object/tangible/mission/quest_item/shared_wilhalm_skrim_q1_needed.iff', 'wilhalm_skrim_q1_needed', 'loot_tato_n', 'wilhalm_skrim_q1_needed', 'loot_tato_d', 8192, '0', 0, 'No', 0, 0),
  (7028, 'object/tangible/mission/quest_item/shared_wilhalm_skrim_q2_needed.iff', 'wilhalm_skrim_q2_needed', 'loot_tato_n', 'wilhalm_skrim_q2_needed', 'loot_tato_d', 8192, '0', 0, 'No', 0, 0),
  (7029, 'object/tangible/mission/quest_item/shared_arven_wendik_q1_needed.iff', 'arven_wendik_q1_needed', 'loot_nboo_n', 'arven_wendik_q1_needed', 'loot_nboo_d', 8192, '0', 0, 'No', 0, 0),
  (7030, 'object/tangible/mission/quest_item/shared_bardo_klinj_q1_needed.iff', 'bardo_klinj_q1_needed', 'loot_nboo_n', 'bardo_klinj_q1_needed', 'loot_nboo_d', 8192, '0', 0, 'No', 0, 0),
  (7031, 'object/tangible/mission/quest_item/shared_bardo_klinj_q2_needed.iff', 'bardo_klinj_q2_needed', 'loot_nboo_n', 'bardo_klinj_q2_needed', 'loot_nboo_d', 8192, '0', 0, 'No', 0, 0),
  (7032, 'object/tangible/mission/quest_item/shared_bardo_klinj_q3_needed.iff', 'bardo_klinj_q3_needed', 'loot_nboo_n', 'bardo_klinj_q3_needed', 'loot_nboo_d', 8192, '0', 0, 'No', 0, 0),
  (7033, 'object/tangible/mission/quest_item/shared_nass_q1_needed.iff', 'nass_q1_needed', 'loot_nboo_n', 'nass_q1_needed', 'loot_nboo_d', 8192, '0', 0, 'No', 0, 0),
  (7034, 'object/tangible/mission/quest_item/shared_brennis_doore_q1_needed.iff', 'brennis_doore_q1_needed', 'loot_nboo_n', 'brennis_doore_q1_needed', 'loot_nboo_d', 8192, '0', 0, 'No', 0, 0),
  (7035, 'object/tangible/mission/quest_item/shared_brennis_doore_q2_needed.iff', 'brennis_doore_q2_needed', 'loot_nboo_n', 'brennis_doore_q2_needed', 'loot_nboo_d', 8192, '0', 0, 'No', 0, 0),
  (7036, 'object/tangible/mission/quest_item/shared_brennis_doore_q3_needed.iff', 'brennis_doore_q3_needed', 'loot_nboo_n', 'brennis_doore_q3_needed', 'loot_nboo_d', 8192, '0', 0, 'No', 0, 0),
  (7037, 'object/tangible/mission/quest_item/shared_damalia_korde_q1_needed.iff', 'damalia_korde_q1_needed', 'loot_nboo_n', 'damalia_korde_q1_needed', 'loot_nboo_d', 8192, '0', 0, 'No', 0, 0),
  (7038, 'object/tangible/mission/quest_item/shared_ebenn_baobab_q2_needed.iff', 'ebenn_baobab_q2_needed', 'loot_nboo_n', 'ebenn_baobab_q2_needed', 'loot_nboo_d', 8192, '0', 0, 'No', 0, 0),
  (7039, 'object/tangible/mission/quest_item/shared_ebenn_baobab_q3_needed.iff', 'ebenn_baobab_q3_needed', 'loot_nboo_n', 'ebenn_baobab_q3_needed', 'loot_nboo_d', 8192, '0', 0, 'No', 0, 0),
  (7040, 'object/tangible/mission/quest_item/shared_kritus_morven_q1_needed.iff', 'kritus_morven_q1_needed', 'loot_nboo_n', 'kritus_morven_q1_needed', 'loot_nboo_d', 8192, '0', 0, 'No', 0, 0),
  (7041, 'object/tangible/mission/quest_item/shared_kritus_morven_q2_needed.iff', 'kritus_morven_q2_needed', 'loot_nboo_n', 'kritus_morven_q2_needed', 'loot_nboo_d', 8192, '0', 0, 'No', 0, 0),
  (7042, 'object/tangible/mission/quest_item/shared_kritus_morven_q3_needed.iff', 'kritus_morven_q3_needed', 'loot_nboo_n', 'kritus_morven_q3_needed', 'loot_nboo_d', 8192, '0', 0, 'No', 0, 0),
  (7043, 'object/tangible/mission/quest_item/shared_kritus_morven_q5_needed.iff', 'kritus_morven_q5_needed', 'loot_nboo_n', 'kritus_morven_q5_needed', 'loot_nboo_d', 8192, '0', 0, 'No', 0, 0),
  (7044, 'object/tangible/mission/quest_item/shared_leb_slesher_q1_needed.iff', 'leb_slesher_q1_needed', 'loot_nboo_n', 'leb_slesher_q1_needed', 'loot_nboo_d', 8192, '0', 0, 'No', 0, 0),
  (7045, 'object/tangible/mission/quest_item/shared_leb_slesher_q2_needed.iff', 'leb_slesher_q2_needed', 'loot_nboo_n', 'leb_slesher_q2_needed', 'loot_nboo_d', 8192, '0', 0, 'No', 0, 0),
  (7046, 'object/tangible/mission/quest_item/shared_lergo_brazee_q1_needed.iff', 'lergo_brazee_q1_needed', 'loot_nboo_n', 'lergo_brazee_q1_needed', 'loot_nboo_d', 8192, '0', 0, 'No', 0, 0),
  (7047, 'object/tangible/mission/quest_item/shared_mullud_bombo_q1_needed.iff', 'mullud_bombo_q1_needed', 'loot_nboo_n', 'mullud_bombo_q1_needed', 'loot_nboo_d', 8192, '0', 0, 'No', 0, 0),
  (7048, 'object/tangible/mission/quest_item/shared_pooja_naberrie_q2_needed.iff', 'pooja_naberrie_q2_needed', 'loot_nboo_n', 'pooja_naberrie_q2_needed', 'loot_nboo_d', 8192, '0', 0, 'No', 0, 0),
  (7049, 'object/tangible/mission/quest_item/shared_rep_been_q1_needed.iff', 'rep_been_q1_needed', 'loot_nboo_n', 'rep_been_q1_needed', 'loot_nboo_d', 8192, '0', 0, 'No', 0, 0),
  (7050, 'object/tangible/mission/quest_item/shared_rovim_minnoni_q1_needed.iff', 'rovim_minnoni_q1_needed', 'loot_nboo_n', 'rovim_minnoni_q1_needed', 'loot_nboo_d', 8192, '0', 0, 'No', 0, 0),
  (7051, 'object/tangible/mission/quest_item/shared_vana_sage_q1_needed.iff', 'vana_sage_q1_needed', 'loot_nboo_n', 'vana_sage_q1_needed', 'loot_nboo_d', 8192, '0', 0, 'No', 0, 0),
  (7052, 'object/tangible/mission/quest_item/shared_brantlee_spondoon_q1_needed.iff', 'brantlee_spondoon_q1_needed', 'loot_corl_n', 'brantlee_spondoon_q1_needed', 'loot_corl_d', 8192, '0', 0, 'No', 0, 0),
  (7053, 'object/tangible/mission/quest_item/shared_brantlee_spondoon_q2_needed.iff', 'brantlee_spondoon_q2_needed', 'loot_corl_n', 'brantlee_spondoon_q2_needed', 'loot_corl_d', 8192, '0', 0, 'No', 0, 0),
  (7054, 'object/tangible/mission/quest_item/shared_chertyl_ruruwoor_q1_needed.iff', 'chertyl_ruruwoor_q1_needed', 'loot_corl_n', 'chertyl_ruruwoor_q1_needed', 'loot_corl_d', 8192, '0', 0, 'No', 0, 0),
  (7055, 'object/tangible/mission/quest_item/shared_crev_bombaasa_q1_needed.iff', 'crev_bombaasa_q1_needed', 'loot_corl_n', 'crev_bombaasa_q1_needed', 'loot_corl_d', 8192, '0', 0, 'No', 0, 0),
  (7056, 'object/tangible/mission/quest_item/shared_crev_bombaasa_q2_needed.iff', 'crev_bombaasa_q2_needed', 'loot_corl_n', 'crev_bombaasa_q2_needed', 'loot_corl_d', 8192, '0', 0, 'No', 0, 0),
  (7057, 'object/tangible/mission/quest_item/shared_daclif_gallamby_q1_needed.iff', 'daclif_gallamby_q1_needed', 'loot_corl_n', 'daclif_gallamby_q1_needed', 'loot_corl_d', 8192, '0', 0, 'No', 0, 0),
  (7058, 'object/tangible/mission/quest_item/shared_daclif_gallamby_q2_needed.iff', 'daclif_gallamby_q2_needed', 'loot_corl_n', 'daclif_gallamby_q2_needed', 'loot_corl_d', 8192, '0', 0, 'No', 0, 0),
  (7059, 'object/tangible/mission/quest_item/shared_daclif_gallamby_q3_needed.iff', 'daclif_gallamby_q3_needed', 'loot_corl_n', 'daclif_gallamby_q3_needed', 'loot_corl_d', 8192, '0', 0, 'No', 0, 0),
  (7060, 'object/tangible/mission/quest_item/shared_daclif_gallamby_q4_needed.iff', 'daclif_gallamby_q4_needed', 'loot_corl_n', 'daclif_gallamby_q4_needed', 'loot_corl_d', 8192, '0', 0, 'No', 0, 0),
  (7061, 'object/tangible/mission/quest_item/shared_daclif_gallamby_q6_needed.iff', 'daclif_gallamby_q6_needed', 'loot_corl_n', 'daclif_gallamby_q6_needed', 'loot_corl_d', 8192, '0', 0, 'No', 0, 0),
  (7062, 'object/tangible/mission/quest_item/shared_dannik_malaan_q1_needed.iff', 'dannik_malaan_q1_needed', 'loot_corl_n', 'dannik_malaan_q1_needed', 'loot_corl_d', 8192, '0', 0, 'No', 0, 0),
  (7063, 'object/tangible/mission/quest_item/shared_denell_kelvannon_q1_needed.iff', 'denell_kelvannon_q1_needed', 'loot_corl_n', 'denell_kelvannon_q1_needed', 'loot_corl_d', 8192, '0', 0, 'No', 0, 0),
  (7064, 'object/tangible/mission/quest_item/shared_didina_lippinoss_q1_needed.iff', 'didina_lippinoss_q1_needed', 'loot_corl_n', 'didina_lippinoss_q1_needed', 'loot_corl_d', 8192, '0', 0, 'No', 0, 0),
  (7065, 'object/tangible/mission/quest_item/shared_garm_beliblis_q2_needed.iff', 'garm_beliblis_q2_needed', 'loot_corl_n', 'garm_beliblis_q2_needed', 'loot_corl_d', 8192, '0', 0, 'No', 0, 0),
  (7066, 'object/tangible/mission/quest_item/shared_talon_karrde_q1_needed.iff', 'talon_karrde_q1_needed', 'loot_corl_n', 'talon_karrde_q1_needed', 'loot_corl_d', 8192, '0', 0, 'No', 0, 0),
  (7067, 'object/tangible/mission/quest_item/shared_talon_karrde_q3_needed.iff', 'talon_karrde_q3_needed', 'loot_corl_n', 'talon_karrde_q3_needed', 'loot_corl_d', 8192, '0', 0, 'No', 0, 0),
  (7068, 'object/tangible/mission/quest_item/shared_talon_karrde_q4_needed.iff', 'talon_karrde_q4_needed', 'loot_corl_n', 'talon_karrde_q4_needed', 'loot_corl_d', 8192, '0', 0, 'No', 0, 0),
  (7069, 'object/tangible/mission/quest_item/shared_gilad_pellaeon_q1_needed.iff', 'gilad_pellaeon_q1_needed', 'loot_corl_n', 'gilad_pellaeon_q1_needed', 'loot_corl_d', 8192, '0', 0, 'No', 0, 0),
  (7070, 'object/tangible/mission/quest_item/shared_gilad_pellaeon_q2_needed.iff', 'gilad_pellaeon_q2_needed', 'loot_corl_n', 'gilad_pellaeon_q2_needed', 'loot_corl_d', 8192, '0', 0, 'No', 0, 0),
  (7071, 'object/tangible/mission/quest_item/shared_gilker_budz_q1_needed.iff', 'gilker_budz_q1_needed', 'loot_corl_n', 'gilker_budz_q1_needed', 'loot_corl_d', 8192, '0', 0, 'No', 0, 0),
  (7072, 'object/tangible/mission/quest_item/shared_ging_darjeek_q1_needed.iff', 'ging_darjeek_q1_needed', 'loot_corl_n', 'ging_darjeek_q1_needed', 'loot_corl_d', 8192, '0', 0, 'No', 0, 0),
  (7073, 'object/tangible/mission/quest_item/shared_grondorn_muse_q2_needed.iff', 'grondorn_muse_q2_needed', 'loot_corl_n', 'grondorn_muse_q2_needed', 'loot_corl_d', 8192, '0', 0, 'No', 0, 0),
  (7074, 'object/tangible/mission/quest_item/shared_hal_horn_q1_needed.iff', 'hal_horn_q1_needed', 'loot_corl_n', 'hal_horn_q1_needed', 'loot_corl_d', 8192, '0', 0, 'No', 0, 0),
  (7075, 'object/tangible/mission/quest_item/shared_jadam_questrel_q1_needed.iff', 'jadam_questrel_q1_needed', 'loot_corl_n', 'jadam_questrel_q1_needed', 'loot_corl_d', 8192, '0', 0, 'No', 0, 0),
  (7076, 'object/tangible/mission/quest_item/shared_karena_keer_q1_needed.iff', 'karena_keer_q1_needed', 'loot_corl_n', 'karena_keer_q1_needed', 'loot_corl_d', 8192, '0', 0, 'No', 0, 0),
  (7077, 'object/tangible/mission/quest_item/shared_karena_keer_q2_needed.iff', 'karena_keer_q2_needed', 'loot_corl_n', 'karena_keer_q2_needed', 'loot_corl_d', 8192, '0', 0, 'No', 0, 0),
  (7078, 'object/tangible/mission/quest_item/shared_karrek_film_q1_needed.iff', 'karrek_film_q1_needed', 'loot_corl_n', 'karrek_film_q1_needed', 'loot_corl_d', 8192, '0', 0, 'No', 0, 0),
  (7079, 'object/tangible/mission/quest_item/shared_karrek_film_q2_needed.iff', 'karrek_film_q2_needed', 'loot_corl_n', 'karrek_film_q2_needed', 'loot_corl_d', 8192, '0', 0, 'No', 0, 0),
  (7080, 'object/tangible/mission/quest_item/shared_karrek_film_q3_needed.iff', 'karrek_film_q3_needed', 'loot_corl_n', 'karrek_film_q3_needed', 'loot_corl_d', 8192, '0', 0, 'No', 0, 0),
  (7081, 'object/tangible/mission/quest_item/shared_kirkin_liawoon_q2_needed.iff', 'kirkin_liawoon_q2_needed', 'loot_corl_n', 'kirkin_liawoon_q2_needed', 'loot_corl_d', 8192, '0', 0, 'No', 0, 0),
  (7082, 'object/tangible/mission/quest_item/shared_lasha_bindari_q1_needed.iff', 'lasha_bindari_q1_needed', 'loot_corl_n', 'lasha_bindari_q1_needed', 'loot_corl_d', 8192, '0', 0, 'No', 0, 0),
  (7083, 'object/tangible/mission/quest_item/shared_luthin_dlunar_q1_needed.iff', 'luthin_dlunar_q1_needed', 'loot_corl_n', 'luthin_dlunar_q1_needed', 'loot_corl_d', 8192, '0', 0, 'No', 0, 0),
  (7084, 'object/tangible/mission/quest_item/shared_luthin_dlunar_q2_needed.iff', 'luthin_dlunar_q2_needed', 'loot_corl_n', 'luthin_dlunar_q2_needed', 'loot_corl_d', 8192, '0', 0, 'No', 0, 0),
  (7085, 'object/tangible/mission/quest_item/shared_noren_krast_q1_needed.iff', 'noren_krast_q1_needed', 'loot_corl_n', 'noren_krast_q1_needed', 'loot_corl_d', 8192, '0', 0, 'No', 0, 0),
  (7086, 'object/tangible/mission/quest_item/shared_noren_krast_q2_needed.iff', 'noren_krast_q2_needed', 'loot_corl_n', 'noren_krast_q2_needed', 'loot_corl_d', 8192, '0', 0, 'No', 0, 0),
  (7087, 'object/tangible/mission/quest_item/shared_noren_krast_q3_needed.iff', 'noren_krast_q3_needed', 'loot_corl_n', 'noren_krast_q3_needed', 'loot_corl_d', 8192, '0', 0, 'No', 0, 0),
  (7088, 'object/tangible/mission/quest_item/shared_serjix_arrogantus_q1_needed.iff', 'serjix_arrogantus_q1_needed', 'loot_corl_n', 'serjix_arrogantus_q1_needed', 'loot_corl_d', 8192, '0', 0, 'No', 0, 0),
  (7089, 'object/tangible/mission/quest_item/shared_shalera_q1_needed.iff', 'shalera_q1_needed', 'loot_corl_n', 'shalera_q1_needed', 'loot_corl_d', 8192, '0', 0, 'No', 0, 0),
  (7090, 'object/tangible/mission/quest_item/shared_shalera_q6_needed.iff', 'shalera_q6_needed', 'loot_corl_n', 'shalera_q6_needed', 'loot_corl_d', 8192, '0', 0, 'No', 0, 0),
  (7091, 'object/tangible/mission/quest_item/shared_thrackan_salsolo_q3_needed.iff', 'thrackan_salsolo_q3_needed', 'loot_corl_n', 'thrackan_salsolo_q3_needed', 'loot_corl_d', 8192, '0', 0, 'No', 0, 0),
  (7092, 'object/tangible/mission/quest_item/shared_vinya_maysor_q1_needed.iff', 'vinya_maysor_q1_needed', 'loot_corl_n', 'vinya_maysor_q1_needed', 'loot_corl_d', 8192, '0', 0, 'No', 0, 0),
  (7093, 'object/tangible/mission/quest_item/shared_zekka_thyne_q1_needed.iff', 'zekka_thyne_q1_needed', 'loot_corl_n', 'zekka_thyne_q1_needed', 'loot_corl_d', 8192, '0', 0, 'No', 0, 0),
  (7094, 'object/tangible/mission/quest_item/shared_champhra_biahin_q1_needed.iff', 'champhra_biahin_q1_needed', 'loot_tals_n', 'champhra_biahin_q1_needed', 'loot_tals_d', 8192, '0', 0, 'No', 0, 0),
  (7095, 'object/tangible/mission/quest_item/shared_champhra_biahin_q2_needed.iff', 'champhra_biahin_q2_needed', 'loot_tals_n', 'champhra_biahin_q2_needed', 'loot_tals_d', 8192, '0', 0, 'No', 0, 0),
  (7096, 'object/tangible/mission/quest_item/shared_gravin_attal_q1_needed.iff', 'gravin_attal_q1_needed', 'loot_tals_n', 'gravin_attal_q1_needed', 'loot_tals_d', 8192, '0', 0, 'No', 0, 0),
  (7097, 'object/tangible/mission/quest_item/shared_gravin_attal_q2_needed.iff', 'gravin_attal_q2_needed', 'loot_tals_n', 'gravin_attal_q2_needed', 'loot_tals_d', 8192, '0', 0, 'No', 0, 0),
  (7098, 'object/tangible/mission/quest_item/shared_green_laser_q1_needed.iff', 'green_laser_q1_needed', 'loot_tals_n', 'green_laser_q1_needed', 'loot_tals_d', 8192, '0', 0, 'No', 0, 0),
  (7099, 'object/tangible/mission/quest_item/shared_hagrin_zeed_q1_needed.iff', 'hagrin_zeed_q1_needed', 'loot_tals_n', 'hagrin_zeed_q1_needed', 'loot_tals_d', 8192, '0', 0, 'No', 0, 0),
  (7100, 'object/tangible/mission/quest_item/shared_hagrin_zeed_q2_needed.iff', 'hagrin_zeed_q2_needed', 'loot_tals_n', 'hagrin_zeed_q2_needed', 'loot_tals_d', 8192, '0', 0, 'No', 0, 0),
  (7101, 'object/tangible/mission/quest_item/shared_haleen_snowline_q1_needed.iff', 'haleen_snowline_q1_needed', 'loot_tals_n', 'haleen_snowline_q1_needed', 'loot_tals_d', 8192, '0', 0, 'No', 0, 0),
  (7102, 'object/tangible/mission/quest_item/shared_haleen_snowline_q2_needed.iff', 'haleen_snowline_q2_needed', 'loot_tals_n', 'haleen_snowline_q2_needed', 'loot_tals_d', 8192, '0', 0, 'No', 0, 0),
  (7103, 'object/tangible/mission/quest_item/shared_igbi_freemo_q2_needed.iff', 'igbi_freemo_q2_needed', 'loot_tals_n', 'igbi_freemo_q2_needed', 'loot_tals_d', 8192, '0', 0, 'No', 0, 0),
  (7104, 'object/tangible/mission/quest_item/shared_jusani_zhord_q1_needed.iff', 'jusani_zhord_q1_needed', 'loot_tals_n', 'jusani_zhord_q1_needed', 'loot_tals_d', 8192, '0', 0, 'No', 0, 0),
  (7105, 'object/tangible/mission/quest_item/shared_nurla_slinthiss_q1_needed.iff', 'nurla_slinthiss_q1_needed', 'loot_tals_n', 'nurla_slinthiss_q1_needed', 'loot_tals_d', 8192, '0', 0, 'No', 0, 0),
  (7106, 'object/tangible/mission/quest_item/shared_nurla_slinthiss_q3_needed.iff', 'nurla_slinthiss_q3_needed', 'loot_tals_n', 'nurla_slinthiss_q3_needed', 'loot_tals_d', 8192, '0', 0, 'No', 0, 0),
  (7107, 'object/tangible/mission/quest_item/shared_radlee_mathiss_q1_needed.iff', 'radlee_mathiss_q1_needed', 'loot_tals_n', 'radlee_mathiss_q1_needed', 'loot_tals_d', 8192, '0', 0, 'No', 0, 0),
  (7108, 'object/tangible/mission/quest_item/shared_sigrix_slix_q1_needed.iff', 'sigrix_slix_q1_needed', 'loot_tals_n', 'sigrix_slix_q1_needed', 'loot_tals_d', 8192, '0', 0, 'No', 0, 0),
  (7109, 'object/tangible/mission/quest_item/shared_sigrix_slix_q2_needed.iff', 'sigrix_slix_q2_needed', 'loot_tals_n', 'sigrix_slix_q2_needed', 'loot_tals_d', 8192, '0', 0, 'No', 0, 0),
  (7110, 'object/tangible/mission/quest_item/shared_slooni_jong_q1_needed.iff', 'slooni_jong_q1_needed', 'loot_tals_n', 'slooni_jong_q1_needed', 'loot_tals_d', 8192, '0', 0, 'No', 0, 0),
  (7111, 'object/tangible/mission/quest_item/shared_xalox_guul_q2_needed.iff', 'xalox_guul_q2_needed', 'loot_tals_n', 'xalox_guul_q2_needed', 'loot_tals_d', 8192, '0', 0, 'No', 0, 0),
  (7112, 'object/tangible/mission/quest_item/shared_ajuva_vamasterin_q1_needed.iff', 'ajuva_vanasterin_q1_needed', 'loot_rori_n', 'ajuva_vanasterin_q1_needed', 'loot_rori_d', 8192, '0', 0, 'No', 0, 0),
  (7113, 'object/tangible/mission/quest_item/shared_ajuva_vamasterin_q2_needed.iff', 'ajuva_vanasterin_q2_needed', 'loot_rori_n', 'ajuva_vanasterin_q2_needed', 'loot_rori_d', 8192, '0', 0, 'No', 0, 0),
  (7114, 'object/tangible/mission/quest_item/shared_biribas_tarun_q1_needed.iff', 'biribas_tarun_q1_needed', 'loot_rori_n', 'biribas_tarun_q1_needed', 'loot_rori_d', 8192, '0', 0, 'No', 0, 0),
  (7115, 'object/tangible/mission/quest_item/shared_booto_lubble_q1_needed.iff', 'booto_lubble_q1_needed', 'loot_rori_n', 'booto_lubble_q1_needed', 'loot_rori_d', 8192, '0', 0, 'No', 0, 0),
  (7116, 'object/tangible/mission/quest_item/shared_booto_lubble_q2_needed.iff', 'booto_lubble_q2_needed', 'loot_rori_n', 'booto_lubble_q2_needed', 'loot_rori_d', 8192, '0', 0, 'No', 0, 0),
  (7117, 'object/tangible/mission/quest_item/shared_draya_korbinari_q3_needed.iff', 'draya_korbinari_q3_needed', 'loot_rori_n', 'draya_korbinari_q3_needed', 'loot_rori_d', 8192, '0', 0, 'No', 0, 0),
  (7118, 'object/tangible/mission/quest_item/shared_hefsen_zindalai_q1_needed.iff', 'hefsen_zindalai_q1_needed', 'loot_rori_n', 'hefsen_zindalai_q1_needed', 'loot_rori_d', 8192, '0', 0, 'No', 0, 0),
  (7119, 'object/tangible/mission/quest_item/shared_indintra_imbru_yerevan_q1_needed.iff', 'indintra_imbru_q1_needed', 'loot_rori_n', 'indintra_imbru_q1_needed', 'loot_rori_d', 8192, '0', 0, 'No', 0, 0),
  (7120, 'object/tangible/mission/quest_item/shared_indintra_imbru_yerevan_q2_needed.iff', 'indintra_imbru_q2_needed', 'loot_rori_n', 'indintra_imbru_q2_needed', 'loot_rori_d', 8192, '0', 0, 'No', 0, 0),
  (7121, 'object/tangible/mission/quest_item/shared_jaleela_bindoo_q1_needed.iff', 'jaleela_bindoo_q1_needed', 'loot_rori_n', 'jaleela_bindoo_q1_needed', 'loot_rori_d', 8192, '0', 0, 'No', 0, 0),
  (7122, 'object/tangible/mission/quest_item/shared_jaleela_bindoo_q3_needed.iff', 'jaleela_bindoo_q3_needed', 'loot_rori_n', 'jaleela_bindoo_q3_needed', 'loot_rori_d', 8192, '0', 0, 'No', 0, 0),
  (7123, 'object/tangible/mission/quest_item/shared_oxil_sarban_q1_needed.iff', 'oxil_sarban_q1_needed', 'loot_rori_n', 'oxil_sarban_q1_needed', 'loot_rori_d', 8192, '0', 0, 'No', 0, 0),
  (7124, 'object/tangible/mission/quest_item/shared_oxil_sarban_q2_needed.iff', 'oxil_sarban_q2_needed', 'loot_rori_n', 'oxil_sarban_q2_needed', 'loot_rori_d', 8192, '0', 0, 'No', 0, 0),
  (7125, 'object/tangible/mission/quest_item/shared_sidoras_bey_q1_needed.iff', 'sidoras_bey_q1_needed', 'loot_rori_n', 'sidoras_bey_q1_needed', 'loot_rori_d', 8192, '0', 0, 'No', 0, 0),
  (7126, 'object/tangible/mission/quest_item/shared_sindra_lintikoor_q1_needed.iff', 'sindra_lintikoor_q1_needed', 'loot_rori_n', 'sindra_lintikoor_q1_needed', 'loot_rori_d', 8192, '0', 0, 'No', 0, 0),
  (7127, 'object/tangible/mission/quest_item/shared_sindra_lintikoor_q2_needed.iff', 'sindra_lintikoor_q2_needed', 'loot_rori_n', 'sindra_lintikoor_q2_needed', 'loot_rori_d', 8192, '0', 0, 'No', 0, 0),
  (7128, 'object/tangible/mission/quest_item/shared_vordin_sildor_q3_needed.iff', 'vordin_sildor_q3_needed', 'loot_rori_n', 'vordin_sildor_q3_needed', 'loot_rori_d', 8192, '0', 0, 'No', 0, 0),
  (7129, 'object/tangible/mission/quest_item/shared_jatrian_lytus_q3_needed.iff', 'jatrian_lytus_q3_needed', 'loot_dant_n', 'jatrian_lytus_q3_needed', 'loot_dant_d', 8192, '0', 0, 'No', 0, 0),
  (7130, 'object/tangible/mission/quest_item/shared_kelvus_naria_q1_needed.iff', 'kelvus_naria_q1_needed', 'loot_dant_n', 'kelvus_naria_q1_needed', 'loot_dant_d', 8192, '0', 0, 'No', 0, 0),
  (7131, 'object/tangible/mission/quest_item/shared_luthik_uwyr_q2_needed.iff', 'luthik_uwyr_q2_needed', 'loot_dant_n', 'luthik_uwyr_q2_needed', 'loot_dant_d', 8192, '0', 0, 'No', 0, 0),
  (7132, 'object/tangible/mission/quest_item/shared_luthik_uwyr_q3_needed.iff', 'luthik_uwyr_q3_needed', 'loot_dant_n', 'luthik_uwyr_q3_needed', 'loot_dant_d', 8192, '0', 0, 'No', 0, 0),
  (7133, 'object/tangible/mission/quest_item/shared_lx466_q2_needed.iff', 'lx466_q2_needed', 'loot_dant_n', 'lx466_q2_needed', 'loot_dant_d', 8192, '0', 0, 'No', 0, 0),
  (7134, 'object/tangible/mission/quest_item/shared_lx466_q3_needed.iff', 'lx466_q3_needed', 'loot_dant_n', 'lx466_q3_needed', 'loot_dant_d', 8192, '0', 0, 'No', 0, 0),
  (7135, 'object/tangible/mission/quest_item/shared_stoos_olko_q1_needed.iff', 'stoos_olko_q1_needed', 'loot_dant_n', 'stoos_olko_q1_needed', 'loot_dant_d', 8192, '0', 0, 'No', 0, 0),
  (7136, 'object/tangible/mission/quest_item/shared_stoos_olko_q2_needed.iff', 'stoos_olko_q2_needed', 'loot_dant_n', 'stoos_olko_q2_needed', 'loot_dant_d', 8192, '0', 0, 'No', 0, 0),
  (7137, 'object/tangible/mission/quest_item/shared_stoos_olko_q3_needed.iff', 'stoos_olko_q3_needed', 'loot_dant_n', 'stoos_olko_q3_needed', 'loot_dant_d', 8192, '0', 0, 'No', 0, 0),
  (7138, 'object/tangible/mission/quest_item/shared_xaan_talmaron_q1_needed.iff', 'xaan_talmaron_q1_needed', 'loot_dant_n', 'xaan_talmaron_q1_needed', 'loot_dant_d', 8192, '0', 0, 'No', 0, 0),
  (7139, 'object/tangible/mission/quest_item/shared_xaan_talmaron_q3_needed.iff', 'xaan_talmaron_q3_needed', 'loot_dant_n', 'xaan_talmaron_q3_needed', 'loot_dant_d', 8192, '0', 0, 'No', 0, 0),
  (7140, 'object/tangible/mission/quest_item/shared_aujante_klee_q2_needed.iff', 'aujante_klee_q2_needed', 'loot_dath_n', 'aujante_klee_q2_needed', 'loot_dath_d', 8192, '0', 0, 'No', 0, 0),
  (7141, 'object/tangible/mission/quest_item/shared_diax_q2_needed.iff', 'diax_q2_needed', 'loot_dath_n', 'diax_q2_needed', 'loot_dath_d', 8192, '0', 0, 'No', 0, 0),
  (7142, 'object/tangible/mission/quest_item/shared_dolac_legasi_q2_needed.iff', 'dolac_legasi_q2_needed', 'loot_dath_n', 'dolac_legasi_q2_needed', 'loot_dath_d', 8192, '0', 0, 'No', 0, 0),
  (7143, 'object/tangible/mission/quest_item/shared_kais_q1_needed.iff', 'kais_q1_needed', 'loot_dath_n', 'kais_q1_needed', 'loot_dath_d', 8192, '0', 0, 'No', 0, 0),
  (7144, 'object/tangible/mission/quest_item/shared_kais_q2_needed.iff', 'kais_q2_needed', 'loot_dath_n', 'kais_q2_needed', 'loot_dath_d', 8192, '0', 0, 'No', 0, 0),
  (7145, 'object/tangible/mission/quest_item/shared_kais_q3_needed.iff', 'kais_q3_needed', 'loot_dath_n', 'kais_q3_needed', 'loot_dath_d', 8192, '0', 0, 'No', 0, 0),
  (7146, 'object/tangible/mission/quest_item/shared_mozo_bondog_q2_needed.iff', 'mozo_bondog_q2_needed', 'loot_dath_n', 'mozo_bondog_q2_needed', 'loot_dath_d', 8192, '0', 0, 'No', 0, 0),
  (7147, 'object/tangible/mission/quest_item/shared_shaki_hamachil_q1_needed.iff', 'shaki_hamachil_q1_needed', 'loot_dath_n', 'shaki_hamachil_q1_needed', 'loot_dath_d', 8192, '0', 0, 'No', 0, 0),
  (7148, 'object/tangible/mission/quest_item/shared_shaki_hamachil_q2_needed.iff', 'shaki_hamachil_q2_needed', 'loot_dath_n', 'shaki_hamachil_q2_needed', 'loot_dath_d', 8192, '0', 0, 'No', 0, 0),
  (7149, 'object/tangible/mission/quest_item/shared_singular_nak_q1_needed.iff', 'singular_nak_q1_needed', 'loot_dath_n', 'singular_nak_q1_needed', 'loot_dath_d', 8192, '0', 0, 'No', 0, 0),
  (7150, 'object/tangible/mission/quest_item/shared_singular_nak_q2_needed.iff', 'singular_nak_q2_needed', 'loot_dath_n', 'singular_nak_q2_needed', 'loot_dath_d', 8192, '0', 0, 'No', 0, 0),
  (7151, 'object/tangible/mission/quest_item/shared_vhaunda_q1_needed.iff', 'vhaunda_q1_needed', 'loot_dath_n', 'vhaunda_q1_needed', 'loot_dath_d', 8192, '0', 0, 'No', 0, 0),
  (7152, 'object/tangible/mission/quest_item/shared_vurlene_q1_needed.iff', 'vurlene_q1_needed', 'loot_dath_n', 'vurlene_q1_needed', 'loot_dath_d', 8192, '0', 0, 'No', 0, 0),
  (7153, 'object/tangible/mission/quest_item/shared_vurlene_q2_needed.iff', 'vurlene_q2_needed', 'loot_dath_n', 'vurlene_q2_needed', 'loot_dath_d', 8192, '0', 0, 'No', 0, 0),
  (7154, 'object/tangible/mission/quest_item/shared_vurlene_q3_needed.iff', 'vurlene_q3_needed', 'loot_dath_n', 'vurlene_q3_needed', 'loot_dath_d', 8192, '0', 0, 'No', 0, 0),
  (7155, 'object/tangible/mission/quest_item/shared_xarot_korlin_q1_needed.iff', 'xarot_korlin_q1_needed', 'loot_dath_n', 'xarot_korlin_q1_needed', 'loot_dath_d', 8192, '0', 0, 'No', 0, 0),
  (7156, 'object/tangible/mission/quest_item/shared_xarot_korlin_q2_needed.iff', 'xarot_korlin_q2_needed', 'loot_dath_n', 'xarot_korlin_q2_needed', 'loot_dath_d', 8192, '0', 0, 'No', 0, 0),
  (7157, 'object/tangible/mission/quest_item/shared_charal_q1_needed.iff', 'charal_q1_needed', 'loot_endr_n', 'charal_q1_needed', 'loot_endr_d', 8192, '0', 0, 'No', 0, 0),
  (7158, 'object/tangible/mission/quest_item/shared_charal_q4_needed.iff', 'charal_q4_needed', 'loot_endr_n', 'charal_q4_needed', 'loot_endr_d', 8192, '0', 0, 'No', 0, 0),
  (7159, 'object/tangible/mission/quest_item/shared_terak_q1_needed.iff', 'king_terak_q1_needed', 'loot_endr_n', 'king_terak_q1_needed', 'loot_endr_d', 8192, '0', 0, 'No', 0, 0),
  (7160, 'object/tangible/mission/quest_item/shared_terak_q3_needed.iff', 'king_terak_q3_needed', 'loot_endr_n', 'king_terak_q3_needed', 'loot_endr_d', 8192, '0', 0, 'No', 0, 0),
  (7161, 'object/tangible/mission/quest_item/shared_raglith_q3_needed.iff', 'raglith_q3_needed', 'loot_endr_n', 'raglith_q3_needed', 'loot_endr_d', 8192, '0', 0, 'No', 0, 0),
  (7162, 'object/tangible/mission/quest_item/shared_szingo_q1_needed.iff', 'scholar_szingo_q1_needed', 'loot_endr_n', 'scholar_szingo_q1_needed', 'loot_endr_d', 8192, '0', 0, 'No', 0, 0),
  (7163, 'object/tangible/mission/quest_item/shared_gins_darone_q1_needed.iff', 'gins_darone_q1_needed', 'loot_yavn_n', 'gins_darone_q1_needed', 'loot_yavn_d', 8192, '0', 0, 'No', 0, 0),
  (7164, 'object/tangible/mission/quest_item/shared_gins_darone_q2_needed.iff', 'gins_darone_q2_needed', 'loot_yavn_n', 'gins_darone_q2_needed', 'loot_yavn_d', 8192, '0', 0, 'No', 0, 0),
  (7165, 'object/tangible/mission/quest_item/shared_jazeen_thurmm_q1_needed.iff', 'jazeen_thurmm_q1_needed', 'loot_yavn_n', 'jazeen_thurmm_q1_needed', 'loot_yavn_d', 8192, '0', 0, 'No', 0, 0),
  (7166, 'object/tangible/mission/quest_item/shared_lian_byrne_q1_needed.iff', 'lian_byrne_q1_needed', 'loot_yavn_n', 'lian_byrne_q1_needed', 'loot_yavn_d', 8192, '0', 0, 'No', 0, 0),
  (7167, 'object/tangible/mission/quest_item/shared_lian_byrne_q3_needed.iff', 'lian_byrne_q3_needed', 'loot_yavn_n', 'lian_byrne_q3_needed', 'loot_yavn_d', 8192, '0', 0, 'No', 0, 0),
  (7168, 'object/tangible/mission/quest_item/shared_megan_drlar_q2_needed.iff', 'megan_drlar_q2_needed', 'loot_yavn_n', 'megan_drlar_q2_needed', 'loot_yavn_d', 8192, '0', 0, 'No', 0, 0),
  (7169, 'object/tangible/mission/quest_item/shared_ruwan_tokai_q1_needed.iff', 'ruwan_tokai_q1_needed', 'loot_yavn_n', 'ruwan_tokai_q1_needed', 'loot_yavn_d', 8192, '0', 0, 'No', 0, 0),
  (7170, 'object/tangible/mission/quest_item/shared_ruwan_tokai_q2_needed.iff', 'ruwan_tokai_q2_needed', 'loot_yavn_n', 'ruwan_tokai_q2_needed', 'loot_yavn_d', 8192, '0', 0, 'No', 0, 0),
  (7171, 'object/tangible/mission/quest_item/shared_yith_seenath_q1_needed.iff', 'yith_seenath_q1_needed', 'loot_yavn_n', 'yith_seenath_q1_needed', 'loot_yavn_d', 8192, '0', 0, 'No', 0, 0),
  (7172, 'object/tangible/mission/quest_item/shared_bren_kingal_q1_reward.iff', 'bren_kingal_q1_reward', 'loot_tato_n', 'bren_kingal_q1_reward', 'loot_tato_d', 8192, '0', 0, 'No', 0, 0),
  (7173, 'object/tangible/mission/quest_item/shared_bren_kingal_q2_reward.iff', 'bren_kingal_q2_reward', 'loot_tato_n', 'bren_kingal_q2_reward', 'loot_tato_d', 8192, '0', 0, 'No', 0, 0),
  (7174, 'object/tangible/mission/quest_item/shared_bren_kingal_q3_reward.iff', 'bren_kingal_q3_reward', 'loot_tato_n', 'bren_kingal_q3_reward', 'loot_tato_d', 8192, '0', 0, 'No', 0, 0),
  (7175, 'object/tangible/mission/quest_item/shared_bren_kingal_q4_reward.iff', 'bren_kingal_q4_reward', 'loot_tato_n', 'bren_kingal_q4_reward', 'loot_tato_d', 8192, '0', 0, 'No', 0, 0),
  (7176, 'object/tangible/loot/quest/shared_treasure_map_hedon.iff', 'treasure_map_hedon', 'item_n', 'treasure_map_hedon', 'item_d', 8192, '0', 0, 'No', 0, 0),
  (7177, 'object/tangible/loot/misc/shared_mystical_orb.iff', 'mystical_orb', 'item_n', 'mystical_orb', 'item_d', 8192, '0', 0, 'No', 0, 0),
  (7178, 'object/tangible/loot/quest/shared_anakin_helmet.iff', 'anakin_helmet', 'wearables_name', 'anakin_helmet', 'wearables_detail', 8192, '0', 0, 'No', 0, 0),
  (7179, 'object/tangible/loot/quest/shared_droid_brain_anakin.iff', 'droid_brain_anakin', 'craft_droid_ingredients_n', 'droid_brain_anakin', 'craft_droid_ingredients_d', 8192, '0', 0, 'No', 0, 0),
  (7180, 'object/tangible/loot/quest/shared_valarian_dagger.iff', 'valarian_dagger', 'item_n', 'valarian_dagger', 'item_d', 8192, '0', 0, 'No', 0, 0),
  (7181, 'object/tangible/loot/quest/shared_frn_quest_dant_skull_bol_01.iff', 'hunt_quest_bol_skull', 'item_n', 'hunt_quest_bol_skull', 'item_d', 8192, '0', 0, 'No', 0, 0),
  (7182, 'object/tangible/loot/quest/shared_quest_stimpack_a_schematic.iff', 'quest_stimpack_a_schematic', 'craft_clothing_ingredients_n', 'quest_stimpack_a_schematic', 'craft_weapon_ingredients_d', 8192, '0', 0, 'No', 0, 0),
  (7183, 'object/tangible/painting/shared_painting_endor_style_01.iff', 'painting_endor_style_01', 'item_n', 'painting_endor_style_01', 'item_d', 8192, '0', 0, 'No', 0, 0),
  (7184, 'object/tangible/loot/quest/shared_shellfish_harvester_schematic.iff', 'shellfish_harvester_schematic', 'craft_item_ingredients_n', 'shellfish_harvester_schematic', 'craft_item_ingredients_d', 8192, '0', 0, 'No', 0, 0),
  (7185, 'object/tangible/jedi/shared_no_drop_jedi_holocron_light.iff', 'holocron_light', 'item_n', 'holocron_light', 'item_d', 8192, '0', 0, 'No', 0, 0),
  (7186, 'object/tangible/item/shared_lytus_family_artefact.iff', 'lytus_family_artefact', 'frn_n', 'lytus_family_artefact', 'frn_d', 8192, '0', 0, 'No', 0, 0),
  (7187, 'object/tangible/jedi/shared_no_drop_jedi_holocron_dark.iff', 'holocron_dark', 'item_n', 'holocron_dark', 'item_d', 8192, '0', 0, 'No', 0, 0),
  (7189, 'object/tangible/loot/quest/shared_shield_generator_personal_imperial_test_schematic.iff', 'shield_generator_personal_imperial_test_schematic', 'craft_weapon_ingredients_n', 'shield_generator_personal_imperial_test_schematic', 'craft_weapon_ingredients_d', 8192, '0', 0, 'No', 0, 0);

INSERT IGNORE INTO item_family_attribute_defaults (family_id, item_type_id, attribute_id, attribute_value, attribute_value_max, attribute_order, attribute_type)
  SELECT v.family, v.type, a.id, v.value, '', 40, 0 FROM (
    SELECT 9 AS family, 7001 AS type, 'volume' AS name, '1' AS value
    UNION ALL SELECT 9, 7001, 'original_name', '@loot_tato_n:aaph_koden_q1_needed'
    UNION ALL SELECT 9, 7002, 'volume', '1'
    UNION ALL SELECT 9, 7002, 'original_name', '@loot_tato_n:bren_kingal_q1_needed'
    UNION ALL SELECT 9, 7003, 'volume', '1'
    UNION ALL SELECT 9, 7003, 'original_name', '@loot_tato_n:bren_kingal_q2_needed'
    UNION ALL SELECT 9, 7004, 'volume', '1'
    UNION ALL SELECT 9, 7004, 'original_name', '@loot_tato_n:bren_kingal_q3_needed'
    UNION ALL SELECT 9, 7005, 'volume', '1'
    UNION ALL SELECT 9, 7005, 'original_name', '@loot_tato_n:bren_kingal_q4_needed'
    UNION ALL SELECT 9, 7006, 'volume', '1'
    UNION ALL SELECT 9, 7006, 'original_name', '@loot_tato_n:fixer_q1_needed'
    UNION ALL SELECT 9, 7007, 'volume', '1'
    UNION ALL SELECT 9, 7007, 'original_name', '@loot_tato_n:fixer_q3_needed'
    UNION ALL SELECT 9, 7008, 'volume', '1'
    UNION ALL SELECT 9, 7008, 'original_name', '@loot_tato_n:hedon_istee_q3_needed'
    UNION ALL SELECT 9, 7009, 'volume', '1'
    UNION ALL SELECT 9, 7009, 'original_name', '@loot_tato_n:ikka_gesul_q2_needed'
    UNION ALL SELECT 9, 7010, 'volume', '1'
    UNION ALL SELECT 9, 7010, 'original_name', '@loot_tato_n:kaeline_ungasan_q1_needed'
    UNION ALL SELECT 9, 7011, 'volume', '1'
    UNION ALL SELECT 9, 7011, 'original_name', '@loot_tato_n:kaeline_ungasan_q2_needed'
    UNION ALL SELECT 9, 7012, 'volume', '1'
    UNION ALL SELECT 9, 7012, 'original_name', '@loot_tato_n:kitster_banai_q5_needed'
    UNION ALL SELECT 9, 7013, 'volume', '1'
    UNION ALL SELECT 9, 7013, 'original_name', '@loot_tato_n:kormund_thrylle_q1_needed'
    UNION ALL SELECT 9, 7014, 'volume', '1'
    UNION ALL SELECT 9, 7014, 'original_name', '@loot_tato_n:mat_rags_q1_needed'
    UNION ALL SELECT 9, 7015, 'volume', '1'
    UNION ALL SELECT 9, 7015, 'original_name', '@loot_tato_n:mat_rags_q2_needed'
    UNION ALL SELECT 9, 7016, 'volume', '1'
    UNION ALL SELECT 9, 7016, 'original_name', '@loot_tato_n:mat_rags_q3_needed'
    UNION ALL SELECT 9, 7017, 'volume', '1'
    UNION ALL SELECT 9, 7017, 'original_name', '@loot_tato_n:mat_rags_q4_needed'
    UNION ALL SELECT 9, 7018, 'volume', '1'
    UNION ALL SELECT 9, 7018, 'original_name', '@loot_tato_n:melios_purl_q2_needed'
    UNION ALL SELECT 9, 7019, 'volume', '1'
    UNION ALL SELECT 9, 7019, 'original_name', '@loot_tato_n:melios_purl_q3_needed'
    UNION ALL SELECT 9, 7020, 'volume', '1'
    UNION ALL SELECT 9, 7020, 'original_name', '@loot_tato_n:rakir_banai_q2_needed'
    UNION ALL SELECT 9, 7021, 'volume', '1'
    UNION ALL SELECT 9, 7021, 'original_name', '@loot_tato_n:rakir_banai_q4_needed'
    UNION ALL SELECT 9, 7022, 'volume', '1'
    UNION ALL SELECT 9, 7022, 'original_name', '@loot_tato_n:stella_q1_needed'
    UNION ALL SELECT 9, 7023, 'volume', '1'
    UNION ALL SELECT 9, 7023, 'original_name', '@loot_tato_n:stella_q2_needed'
    UNION ALL SELECT 9, 7024, 'volume', '1'
    UNION ALL SELECT 9, 7024, 'original_name', '@loot_tato_n:stella_q3_needed'
    UNION ALL SELECT 9, 7025, 'volume', '1'
    UNION ALL SELECT 9, 7025, 'original_name', '@loot_tato_n:tekil_barje_q1_needed'
    UNION ALL SELECT 9, 7026, 'volume', '1'
    UNION ALL SELECT 9, 7026, 'original_name', '@loot_tato_n:vardias_tyne_q2_needed'
    UNION ALL SELECT 9, 7027, 'volume', '1'
    UNION ALL SELECT 9, 7027, 'original_name', '@loot_tato_n:wilhalm_skrim_q1_needed'
    UNION ALL SELECT 9, 7028, 'volume', '1'
    UNION ALL SELECT 9, 7028, 'original_name', '@loot_tato_n:wilhalm_skrim_q2_needed'
    UNION ALL SELECT 9, 7029, 'volume', '1'
    UNION ALL SELECT 9, 7029, 'original_name', '@loot_nboo_n:arven_wendik_q1_needed'
    UNION ALL SELECT 9, 7030, 'volume', '1'
    UNION ALL SELECT 9, 7030, 'original_name', '@loot_nboo_n:bardo_klinj_q1_needed'
    UNION ALL SELECT 9, 7031, 'volume', '1'
    UNION ALL SELECT 9, 7031, 'original_name', '@loot_nboo_n:bardo_klinj_q2_needed'
    UNION ALL SELECT 9, 7032, 'volume', '1'
    UNION ALL SELECT 9, 7032, 'original_name', '@loot_nboo_n:bardo_klinj_q3_needed'
    UNION ALL SELECT 9, 7033, 'volume', '1'
    UNION ALL SELECT 9, 7033, 'original_name', '@loot_nboo_n:nass_q1_needed'
    UNION ALL SELECT 9, 7034, 'volume', '1'
    UNION ALL SELECT 9, 7034, 'original_name', '@loot_nboo_n:brennis_doore_q1_needed'
    UNION ALL SELECT 9, 7035, 'volume', '1'
    UNION ALL SELECT 9, 7035, 'original_name', '@loot_nboo_n:brennis_doore_q2_needed'
    UNION ALL SELECT 9, 7036, 'volume', '1'
    UNION ALL SELECT 9, 7036, 'original_name', '@loot_nboo_n:brennis_doore_q3_needed'
    UNION ALL SELECT 9, 7037, 'volume', '1'
    UNION ALL SELECT 9, 7037, 'original_name', '@loot_nboo_n:damalia_korde_q1_needed'
    UNION ALL SELECT 9, 7038, 'volume', '1'
    UNION ALL SELECT 9, 7038, 'original_name', '@loot_nboo_n:ebenn_baobab_q2_needed'
    UNION ALL SELECT 9, 7039, 'volume', '1'
    UNION ALL SELECT 9, 7039, 'original_name', '@loot_nboo_n:ebenn_baobab_q3_needed'
    UNION ALL SELECT 9, 7040, 'volume', '1'
    UNION ALL SELECT 9, 7040, 'original_name', '@loot_nboo_n:kritus_morven_q1_needed'
    UNION ALL SELECT 9, 7041, 'volume', '1'
    UNION ALL SELECT 9, 7041, 'original_name', '@loot_nboo_n:kritus_morven_q2_needed'
    UNION ALL SELECT 9, 7042, 'volume', '1'
    UNION ALL SELECT 9, 7042, 'original_name', '@loot_nboo_n:kritus_morven_q3_needed'
    UNION ALL SELECT 9, 7043, 'volume', '1'
    UNION ALL SELECT 9, 7043, 'original_name', '@loot_nboo_n:kritus_morven_q5_needed'
    UNION ALL SELECT 9, 7044, 'volume', '1'
    UNION ALL SELECT 9, 7044, 'original_name', '@loot_nboo_n:leb_slesher_q1_needed'
    UNION ALL SELECT 9, 7045, 'volume', '1'
    UNION ALL SELECT 9, 7045, 'original_name', '@loot_nboo_n:leb_slesher_q2_needed'
    UNION ALL SELECT 9, 7046, 'volume', '1'
    UNION ALL SELECT 9, 7046, 'original_name', '@loot_nboo_n:lergo_brazee_q1_needed'
    UNION ALL SELECT 9, 7047, 'volume', '1'
    UNION ALL SELECT 9, 7047, 'original_name', '@loot_nboo_n:mullud_bombo_q1_needed'
    UNION ALL SELECT 9, 7048, 'volume', '1'
    UNION ALL SELECT 9, 7048, 'original_name', '@loot_nboo_n:pooja_naberrie_q2_needed'
    UNION ALL SELECT 9, 7049, 'volume', '1'
    UNION ALL SELECT 9, 7049, 'original_name', '@loot_nboo_n:rep_been_q1_needed'
    UNION ALL SELECT 9, 7050, 'volume', '1'
    UNION ALL SELECT 9, 7050, 'original_name', '@loot_nboo_n:rovim_minnoni_q1_needed'
    UNION ALL SELECT 9, 7051, 'volume', '1'
    UNION ALL SELECT 9, 7051, 'original_name', '@loot_nboo_n:vana_sage_q1_needed'
    UNION ALL SELECT 9, 7052, 'volume', '1'
    UNION ALL SELECT 9, 7052, 'original_name', '@loot_corl_n:brantlee_spondoon_q1_needed'
    UNION ALL SELECT 9, 7053, 'volume', '1'
    UNION ALL SELECT 9, 7053, 'original_name', '@loot_corl_n:brantlee_spondoon_q2_needed'
    UNION ALL SELECT 9, 7054, 'volume', '1'
    UNION ALL SELECT 9, 7054, 'original_name', '@loot_corl_n:chertyl_ruruwoor_q1_needed'
    UNION ALL SELECT 9, 7055, 'volume', '1'
    UNION ALL SELECT 9, 7055, 'original_name', '@loot_corl_n:crev_bombaasa_q1_needed'
    UNION ALL SELECT 9, 7056, 'volume', '1'
    UNION ALL SELECT 9, 7056, 'original_name', '@loot_corl_n:crev_bombaasa_q2_needed'
    UNION ALL SELECT 9, 7057, 'volume', '1'
    UNION ALL SELECT 9, 7057, 'original_name', '@loot_corl_n:daclif_gallamby_q1_needed'
    UNION ALL SELECT 9, 7058, 'volume', '1'
    UNION ALL SELECT 9, 7058, 'original_name', '@loot_corl_n:daclif_gallamby_q2_needed'
    UNION ALL SELECT 9, 7059, 'volume', '1'
    UNION ALL SELECT 9, 7059, 'original_name', '@loot_corl_n:daclif_gallamby_q3_needed'
    UNION ALL SELECT 9, 7060, 'volume', '1'
    UNION ALL SELECT 9, 7060, 'original_name', '@loot_corl_n:daclif_gallamby_q4_needed'
    UNION ALL SELECT 9, 7061, 'volume', '1'
    UNION ALL SELECT 9, 7061, 'original_name', '@loot_corl_n:daclif_gallamby_q6_needed'
    UNION ALL SELECT 9, 7062, 'volume', '1'
    UNION ALL SELECT 9, 7062, 'original_name', '@loot_corl_n:dannik_malaan_q1_needed'
    UNION ALL SELECT 9, 7063, 'volume', '1'
    UNION ALL SELECT 9, 7063, 'original_name', '@loot_corl_n:denell_kelvannon_q1_needed'
    UNION ALL SELECT 9, 7064, 'volume', '1'
    UNION ALL SELECT 9, 7064, 'original_name', '@loot_corl_n:didina_lippinoss_q1_needed'
    UNION ALL SELECT 9, 7065, 'volume', '1'
    UNION ALL SELECT 9, 7065, 'original_name', '@loot_corl_n:garm_beliblis_q2_needed'
    UNION ALL SELECT 9, 7066, 'volume', '1'
    UNION ALL SELECT 9, 7066, 'original_name', '@loot_corl_n:talon_karrde_q1_needed'
    UNION ALL SELECT 9, 7067, 'volume', '1'
    UNION ALL SELECT 9, 7067, 'original_name', '@loot_corl_n:talon_karrde_q3_needed'
    UNION ALL SELECT 9, 7068, 'volume', '1'
    UNION ALL SELECT 9, 7068, 'original_name', '@loot_corl_n:talon_karrde_q4_needed'
    UNION ALL SELECT 9, 7069, 'volume', '1'
    UNION ALL SELECT 9, 7069, 'original_name', '@loot_corl_n:gilad_pellaeon_q1_needed'
    UNION ALL SELECT 9, 7070, 'volume', '1'
    UNION ALL SELECT 9, 7070, 'original_name', '@loot_corl_n:gilad_pellaeon_q2_needed'
    UNION ALL SELECT 9, 7071, 'volume', '1'
    UNION ALL SELECT 9, 7071, 'original_name', '@loot_corl_n:gilker_budz_q1_needed'
    UNION ALL SELECT 9, 7072, 'volume', '1'
    UNION ALL SELECT 9, 7072, 'original_name', '@loot_corl_n:ging_darjeek_q1_needed'
    UNION ALL SELECT 9, 7073, 'volume', '1'
    UNION ALL SELECT 9, 7073, 'original_name', '@loot_corl_n:grondorn_muse_q2_needed'
    UNION ALL SELECT 9, 7074, 'volume', '1'
    UNION ALL SELECT 9, 7074, 'original_name', '@loot_corl_n:hal_horn_q1_needed'
    UNION ALL SELECT 9, 7075, 'volume', '1'
    UNION ALL SELECT 9, 7075, 'original_name', '@loot_corl_n:jadam_questrel_q1_needed'
    UNION ALL SELECT 9, 7076, 'volume', '1'
    UNION ALL SELECT 9, 7076, 'original_name', '@loot_corl_n:karena_keer_q1_needed'
    UNION ALL SELECT 9, 7077, 'volume', '1'
    UNION ALL SELECT 9, 7077, 'original_name', '@loot_corl_n:karena_keer_q2_needed'
    UNION ALL SELECT 9, 7078, 'volume', '1'
    UNION ALL SELECT 9, 7078, 'original_name', '@loot_corl_n:karrek_film_q1_needed'
    UNION ALL SELECT 9, 7079, 'volume', '1'
    UNION ALL SELECT 9, 7079, 'original_name', '@loot_corl_n:karrek_film_q2_needed'
    UNION ALL SELECT 9, 7080, 'volume', '1'
    UNION ALL SELECT 9, 7080, 'original_name', '@loot_corl_n:karrek_film_q3_needed'
    UNION ALL SELECT 9, 7081, 'volume', '1'
    UNION ALL SELECT 9, 7081, 'original_name', '@loot_corl_n:kirkin_liawoon_q2_needed'
    UNION ALL SELECT 9, 7082, 'volume', '1'
    UNION ALL SELECT 9, 7082, 'original_name', '@loot_corl_n:lasha_bindari_q1_needed'
    UNION ALL SELECT 9, 7083, 'volume', '1'
    UNION ALL SELECT 9, 7083, 'original_name', '@loot_corl_n:luthin_dlunar_q1_needed'
    UNION ALL SELECT 9, 7084, 'volume', '1'
    UNION ALL SELECT 9, 7084, 'original_name', '@loot_corl_n:luthin_dlunar_q2_needed'
    UNION ALL SELECT 9, 7085, 'volume', '1'
    UNION ALL SELECT 9, 7085, 'original_name', '@loot_corl_n:noren_krast_q1_needed'
    UNION ALL SELECT 9, 7086, 'volume', '1'
    UNION ALL SELECT 9, 7086, 'original_name', '@loot_corl_n:noren_krast_q2_needed'
    UNION ALL SELECT 9, 7087, 'volume', '1'
    UNION ALL SELECT 9, 7087, 'original_name', '@loot_corl_n:noren_krast_q3_needed'
    UNION ALL SELECT 9, 7088, 'volume', '1'
    UNION ALL SELECT 9, 7088, 'original_name', '@loot_corl_n:serjix_arrogantus_q1_needed'
    UNION ALL SELECT 9, 7089, 'volume', '1'
    UNION ALL SELECT 9, 7089, 'original_name', '@loot_corl_n:shalera_q1_needed'
    UNION ALL SELECT 9, 7090, 'volume', '1'
    UNION ALL SELECT 9, 7090, 'original_name', '@loot_corl_n:shalera_q6_needed'
    UNION ALL SELECT 9, 7091, 'volume', '1'
    UNION ALL SELECT 9, 7091, 'original_name', '@loot_corl_n:thrackan_salsolo_q3_needed'
    UNION ALL SELECT 9, 7092, 'volume', '1'
    UNION ALL SELECT 9, 7092, 'original_name', '@loot_corl_n:vinya_maysor_q1_needed'
    UNION ALL SELECT 9, 7093, 'volume', '1'
    UNION ALL SELECT 9, 7093, 'original_name', '@loot_corl_n:zekka_thyne_q1_needed'
    UNION ALL SELECT 9, 7094, 'volume', '1'
    UNION ALL SELECT 9, 7094, 'original_name', '@loot_tals_n:champhra_biahin_q1_needed'
    UNION ALL SELECT 9, 7095, 'volume', '1'
    UNION ALL SELECT 9, 7095, 'original_name', '@loot_tals_n:champhra_biahin_q2_needed'
    UNION ALL SELECT 9, 7096, 'volume', '1'
    UNION ALL SELECT 9, 7096, 'original_name', '@loot_tals_n:gravin_attal_q1_needed'
    UNION ALL SELECT 9, 7097, 'volume', '1'
    UNION ALL SELECT 9, 7097, 'original_name', '@loot_tals_n:gravin_attal_q2_needed'
    UNION ALL SELECT 9, 7098, 'volume', '1'
    UNION ALL SELECT 9, 7098, 'original_name', '@loot_tals_n:green_laser_q1_needed'
    UNION ALL SELECT 9, 7099, 'volume', '1'
    UNION ALL SELECT 9, 7099, 'original_name', '@loot_tals_n:hagrin_zeed_q1_needed'
    UNION ALL SELECT 9, 7100, 'volume', '1'
    UNION ALL SELECT 9, 7100, 'original_name', '@loot_tals_n:hagrin_zeed_q2_needed'
    UNION ALL SELECT 9, 7101, 'volume', '1'
    UNION ALL SELECT 9, 7101, 'original_name', '@loot_tals_n:haleen_snowline_q1_needed'
    UNION ALL SELECT 9, 7102, 'volume', '1'
    UNION ALL SELECT 9, 7102, 'original_name', '@loot_tals_n:haleen_snowline_q2_needed'
    UNION ALL SELECT 9, 7103, 'volume', '1'
    UNION ALL SELECT 9, 7103, 'original_name', '@loot_tals_n:igbi_freemo_q2_needed'
    UNION ALL SELECT 9, 7104, 'volume', '1'
    UNION ALL SELECT 9, 7104, 'original_name', '@loot_tals_n:jusani_zhord_q1_needed'
    UNION ALL SELECT 9, 7105, 'volume', '1'
    UNION ALL SELECT 9, 7105, 'original_name', '@loot_tals_n:nurla_slinthiss_q1_needed'
    UNION ALL SELECT 9, 7106, 'volume', '1'
    UNION ALL SELECT 9, 7106, 'original_name', '@loot_tals_n:nurla_slinthiss_q3_needed'
    UNION ALL SELECT 9, 7107, 'volume', '1'
    UNION ALL SELECT 9, 7107, 'original_name', '@loot_tals_n:radlee_mathiss_q1_needed'
    UNION ALL SELECT 9, 7108, 'volume', '1'
    UNION ALL SELECT 9, 7108, 'original_name', '@loot_tals_n:sigrix_slix_q1_needed'
    UNION ALL SELECT 9, 7109, 'volume', '1'
    UNION ALL SELECT 9, 7109, 'original_name', '@loot_tals_n:sigrix_slix_q2_needed'
    UNION ALL SELECT 9, 7110, 'volume', '1'
    UNION ALL SELECT 9, 7110, 'original_name', '@loot_tals_n:slooni_jong_q1_needed'
    UNION ALL SELECT 9, 7111, 'volume', '1'
    UNION ALL SELECT 9, 7111, 'original_name', '@loot_tals_n:xalox_guul_q2_needed'
    UNION ALL SELECT 9, 7112, 'volume', '1'
    UNION ALL SELECT 9, 7112, 'original_name', '@loot_rori_n:ajuva_vanasterin_q1_needed'
    UNION ALL SELECT 9, 7113, 'volume', '1'
    UNION ALL SELECT 9, 7113, 'original_name', '@loot_rori_n:ajuva_vanasterin_q2_needed'
    UNION ALL SELECT 9, 7114, 'volume', '1'
    UNION ALL SELECT 9, 7114, 'original_name', '@loot_rori_n:biribas_tarun_q1_needed'
    UNION ALL SELECT 9, 7115, 'volume', '1'
    UNION ALL SELECT 9, 7115, 'original_name', '@loot_rori_n:booto_lubble_q1_needed'
    UNION ALL SELECT 9, 7116, 'volume', '1'
    UNION ALL SELECT 9, 7116, 'original_name', '@loot_rori_n:booto_lubble_q2_needed'
    UNION ALL SELECT 9, 7117, 'volume', '1'
    UNION ALL SELECT 9, 7117, 'original_name', '@loot_rori_n:draya_korbinari_q3_needed'
    UNION ALL SELECT 9, 7118, 'volume', '1'
    UNION ALL SELECT 9, 7118, 'original_name', '@loot_rori_n:hefsen_zindalai_q1_needed'
    UNION ALL SELECT 9, 7119, 'volume', '1'
    UNION ALL SELECT 9, 7119, 'original_name', '@loot_rori_n:indintra_imbru_q1_needed'
    UNION ALL SELECT 9, 7120, 'volume', '1'
    UNION ALL SELECT 9, 7120, 'original_name', '@loot_rori_n:indintra_imbru_q2_needed'
    UNION ALL SELECT 9, 7121, 'volume', '1'
    UNION ALL SELECT 9, 7121, 'original_name', '@loot_rori_n:jaleela_bindoo_q1_needed'
    UNION ALL SELECT 9, 7122, 'volume', '1'
    UNION ALL SELECT 9, 7122, 'original_name', '@loot_rori_n:jaleela_bindoo_q3_needed'
    UNION ALL SELECT 9, 7123, 'volume', '1'
    UNION ALL SELECT 9, 7123, 'original_name', '@loot_rori_n:oxil_sarban_q1_needed'
    UNION ALL SELECT 9, 7124, 'volume', '1'
    UNION ALL SELECT 9, 7124, 'original_name', '@loot_rori_n:oxil_sarban_q2_needed'
    UNION ALL SELECT 9, 7125, 'volume', '1'
    UNION ALL SELECT 9, 7125, 'original_name', '@loot_rori_n:sidoras_bey_q1_needed'
    UNION ALL SELECT 9, 7126, 'volume', '1'
    UNION ALL SELECT 9, 7126, 'original_name', '@loot_rori_n:sindra_lintikoor_q1_needed'
    UNION ALL SELECT 9, 7127, 'volume', '1'
    UNION ALL SELECT 9, 7127, 'original_name', '@loot_rori_n:sindra_lintikoor_q2_needed'
    UNION ALL SELECT 9, 7128, 'volume', '1'
    UNION ALL SELECT 9, 7128, 'original_name', '@loot_rori_n:vordin_sildor_q3_needed'
    UNION ALL SELECT 9, 7129, 'volume', '1'
    UNION ALL SELECT 9, 7129, 'original_name', '@loot_dant_n:jatrian_lytus_q3_needed'
    UNION ALL SELECT 9, 7130, 'volume', '1'
    UNION ALL SELECT 9, 7130, 'original_name', '@loot_dant_n:kelvus_naria_q1_needed'
    UNION ALL SELECT 9, 7131, 'volume', '1'
    UNION ALL SELECT 9, 7131, 'original_name', '@loot_dant_n:luthik_uwyr_q2_needed'
    UNION ALL SELECT 9, 7132, 'volume', '1'
    UNION ALL SELECT 9, 7132, 'original_name', '@loot_dant_n:luthik_uwyr_q3_needed'
    UNION ALL SELECT 9, 7133, 'volume', '1'
    UNION ALL SELECT 9, 7133, 'original_name', '@loot_dant_n:lx466_q2_needed'
    UNION ALL SELECT 9, 7134, 'volume', '1'
    UNION ALL SELECT 9, 7134, 'original_name', '@loot_dant_n:lx466_q3_needed'
    UNION ALL SELECT 9, 7135, 'volume', '1'
    UNION ALL SELECT 9, 7135, 'original_name', '@loot_dant_n:stoos_olko_q1_needed'
    UNION ALL SELECT 9, 7136, 'volume', '1'
    UNION ALL SELECT 9, 7136, 'original_name', '@loot_dant_n:stoos_olko_q2_needed'
    UNION ALL SELECT 9, 7137, 'volume', '1'
    UNION ALL SELECT 9, 7137, 'original_name', '@loot_dant_n:stoos_olko_q3_needed'
    UNION ALL SELECT 9, 7138, 'volume', '1'
    UNION ALL SELECT 9, 7138, 'original_name', '@loot_dant_n:xaan_talmaron_q1_needed'
    UNION ALL SELECT 9, 7139, 'volume', '1'
    UNION ALL SELECT 9, 7139, 'original_name', '@loot_dant_n:xaan_talmaron_q3_needed'
    UNION ALL SELECT 9, 7140, 'volume', '1'
    UNION ALL SELECT 9, 7140, 'original_name', '@loot_dath_n:aujante_klee_q2_needed'
    UNION ALL SELECT 9, 7141, 'volume', '1'
    UNION ALL SELECT 9, 7141, 'original_name', '@loot_dath_n:diax_q2_needed'
    UNION ALL SELECT 9, 7142, 'volume', '1'
    UNION ALL SELECT 9, 7142, 'original_name', '@loot_dath_n:dolac_legasi_q2_needed'
    UNION ALL SELECT 9, 7143, 'volume', '1'
    UNION ALL SELECT 9, 7143, 'original_name', '@loot_dath_n:kais_q1_needed'
    UNION ALL SELECT 9, 7144, 'volume', '1'
    UNION ALL SELECT 9, 7144, 'original_name', '@loot_dath_n:kais_q2_needed'
    UNION ALL SELECT 9, 7145, 'volume', '1'
    UNION ALL SELECT 9, 7145, 'original_name', '@loot_dath_n:kais_q3_needed'
    UNION ALL SELECT 9, 7146, 'volume', '1'
    UNION ALL SELECT 9, 7146, 'original_name', '@loot_dath_n:mozo_bondog_q2_needed'
    UNION ALL SELECT 9, 7147, 'volume', '1'
    UNION ALL SELECT 9, 7147, 'original_name', '@loot_dath_n:shaki_hamachil_q1_needed'
    UNION ALL SELECT 9, 7148, 'volume', '1'
    UNION ALL SELECT 9, 7148, 'original_name', '@loot_dath_n:shaki_hamachil_q2_needed'
    UNION ALL SELECT 9, 7149, 'volume', '1'
    UNION ALL SELECT 9, 7149, 'original_name', '@loot_dath_n:singular_nak_q1_needed'
    UNION ALL SELECT 9, 7150, 'volume', '1'
    UNION ALL SELECT 9, 7150, 'original_name', '@loot_dath_n:singular_nak_q2_needed'
    UNION ALL SELECT 9, 7151, 'volume', '1'
    UNION ALL SELECT 9, 7151, 'original_name', '@loot_dath_n:vhaunda_q1_needed'
    UNION ALL SELECT 9, 7152, 'volume', '1'
    UNION ALL SELECT 9, 7152, 'original_name', '@loot_dath_n:vurlene_q1_needed'
    UNION ALL SELECT 9, 7153, 'volume', '1'
    UNION ALL SELECT 9, 7153, 'original_name', '@loot_dath_n:vurlene_q2_needed'
    UNION ALL SELECT 9, 7154, 'volume', '1'
    UNION ALL SELECT 9, 7154, 'original_name', '@loot_dath_n:vurlene_q3_needed'
    UNION ALL SELECT 9, 7155, 'volume', '1'
    UNION ALL SELECT 9, 7155, 'original_name', '@loot_dath_n:xarot_korlin_q1_needed'
    UNION ALL SELECT 9, 7156, 'volume', '1'
    UNION ALL SELECT 9, 7156, 'original_name', '@loot_dath_n:xarot_korlin_q2_needed'
    UNION ALL SELECT 9, 7157, 'volume', '1'
    UNION ALL SELECT 9, 7157, 'original_name', '@loot_endr_n:charal_q1_needed'
    UNION ALL SELECT 9, 7158, 'volume', '1'
    UNION ALL SELECT 9, 7158, 'original_name', '@loot_endr_n:charal_q4_needed'
    UNION ALL SELECT 9, 7159, 'volume', '1'
    UNION ALL SELECT 9, 7159, 'original_name', '@loot_endr_n:king_terak_q1_needed'
    UNION ALL SELECT 9, 7160, 'volume', '1'
    UNION ALL SELECT 9, 7160, 'original_name', '@loot_endr_n:king_terak_q3_needed'
    UNION ALL SELECT 9, 7161, 'volume', '1'
    UNION ALL SELECT 9, 7161, 'original_name', '@loot_endr_n:raglith_q3_needed'
    UNION ALL SELECT 9, 7162, 'volume', '1'
    UNION ALL SELECT 9, 7162, 'original_name', '@loot_endr_n:scholar_szingo_q1_needed'
    UNION ALL SELECT 9, 7163, 'volume', '1'
    UNION ALL SELECT 9, 7163, 'original_name', '@loot_yavn_n:gins_darone_q1_needed'
    UNION ALL SELECT 9, 7164, 'volume', '1'
    UNION ALL SELECT 9, 7164, 'original_name', '@loot_yavn_n:gins_darone_q2_needed'
    UNION ALL SELECT 9, 7165, 'volume', '1'
    UNION ALL SELECT 9, 7165, 'original_name', '@loot_yavn_n:jazeen_thurmm_q1_needed'
    UNION ALL SELECT 9, 7166, 'volume', '1'
    UNION ALL SELECT 9, 7166, 'original_name', '@loot_yavn_n:lian_byrne_q1_needed'
    UNION ALL SELECT 9, 7167, 'volume', '1'
    UNION ALL SELECT 9, 7167, 'original_name', '@loot_yavn_n:lian_byrne_q3_needed'
    UNION ALL SELECT 9, 7168, 'volume', '1'
    UNION ALL SELECT 9, 7168, 'original_name', '@loot_yavn_n:megan_drlar_q2_needed'
    UNION ALL SELECT 9, 7169, 'volume', '1'
    UNION ALL SELECT 9, 7169, 'original_name', '@loot_yavn_n:ruwan_tokai_q1_needed'
    UNION ALL SELECT 9, 7170, 'volume', '1'
    UNION ALL SELECT 9, 7170, 'original_name', '@loot_yavn_n:ruwan_tokai_q2_needed'
    UNION ALL SELECT 9, 7171, 'volume', '1'
    UNION ALL SELECT 9, 7171, 'original_name', '@loot_yavn_n:yith_seenath_q1_needed'
    UNION ALL SELECT 9, 7172, 'volume', '1'
    UNION ALL SELECT 9, 7172, 'original_name', '@loot_tato_n:bren_kingal_q1_reward'
    UNION ALL SELECT 9, 7173, 'volume', '1'
    UNION ALL SELECT 9, 7173, 'original_name', '@loot_tato_n:bren_kingal_q2_reward'
    UNION ALL SELECT 9, 7174, 'volume', '1'
    UNION ALL SELECT 9, 7174, 'original_name', '@loot_tato_n:bren_kingal_q3_reward'
    UNION ALL SELECT 9, 7175, 'volume', '1'
    UNION ALL SELECT 9, 7175, 'original_name', '@loot_tato_n:bren_kingal_q4_reward'
    UNION ALL SELECT 9, 7176, 'volume', '1'
    UNION ALL SELECT 9, 7176, 'original_name', '@item_n:treasure_map_hedon'
    UNION ALL SELECT 9, 7177, 'volume', '1'
    UNION ALL SELECT 9, 7177, 'original_name', '@item_n:mystical_orb'
    UNION ALL SELECT 9, 7178, 'volume', '1'
    UNION ALL SELECT 9, 7178, 'original_name', '@wearables_name:anakin_helmet'
    UNION ALL SELECT 9, 7179, 'volume', '1'
    UNION ALL SELECT 9, 7179, 'original_name', '@craft_droid_ingredients_n:droid_brain_anakin'
    UNION ALL SELECT 9, 7180, 'volume', '1'
    UNION ALL SELECT 9, 7180, 'original_name', '@item_n:valarian_dagger'
    UNION ALL SELECT 9, 7181, 'volume', '1'
    UNION ALL SELECT 9, 7181, 'original_name', '@item_n:hunt_quest_bol_skull'
    UNION ALL SELECT 9, 7182, 'volume', '1'
    UNION ALL SELECT 9, 7182, 'original_name', '@craft_clothing_ingredients_n:quest_stimpack_a_schematic'
    UNION ALL SELECT 9, 7183, 'volume', '1'
    UNION ALL SELECT 9, 7183, 'original_name', '@item_n:painting_endor_style_01'
    UNION ALL SELECT 9, 7184, 'volume', '1'
    UNION ALL SELECT 9, 7184, 'original_name', '@craft_item_ingredients_n:shellfish_harvester_schematic'
    UNION ALL SELECT 9, 7185, 'volume', '1'
    UNION ALL SELECT 9, 7185, 'original_name', '@item_n:holocron_light'
    UNION ALL SELECT 9, 7186, 'volume', '1'
    UNION ALL SELECT 9, 7186, 'original_name', '@frn_n:lytus_family_artefact'
    UNION ALL SELECT 9, 7187, 'volume', '1'
    UNION ALL SELECT 9, 7187, 'original_name', '@item_n:holocron_dark'
    UNION ALL SELECT 9, 7189, 'volume', '1'
    UNION ALL SELECT 9, 7189, 'original_name', '@craft_weapon_ingredients_n:shield_generator_personal_imperial_test_schematic'
  ) v INNER JOIN attributes a ON (a.name = v.name) WHERE NOT EXISTS (SELECT 1 FROM item_family_attribute_defaults d WHERE d.family_id = v.family AND d.item_type_id = v.type AND d.attribute_id = a.id);

-- armor as a reward: like what tailors and armorsmiths make, with values of its own (reconstructed)
INSERT IGNORE INTO item_types SELECT 7188, object_string, stf_name, stf_file, stf_detail_name, stf_detail_file, bazaar_category, equipSlots, equipRestrictions, complete, b_isSitable, container FROM item_types WHERE id = 642;
INSERT INTO item_family_attribute_defaults (family_id, item_type_id, attribute_id, attribute_value, attribute_value_max, attribute_order, attribute_type)
  SELECT d.family_id, 7188, d.attribute_id, CASE a.name WHEN 'condition' THEN '15000/15000' WHEN 'cat_armor_encumbrance.armor_health_encumbrance' THEN '40' WHEN 'cat_armor_encumbrance.armor_action_encumbrance' THEN '20' WHEN 'cat_armor_encumbrance.armor_mind_encumbrance' THEN '15' ELSE d.attribute_value END, d.attribute_value_max, d.attribute_order, d.attribute_type
    FROM item_family_attribute_defaults d INNER JOIN attributes a ON (a.id = d.attribute_id)
   WHERE d.item_type_id = 642 AND d.family_id = 7 AND a.name NOT IN ('crafter', 'serial_number', 'sockets')
     AND NOT EXISTS (SELECT 1 FROM item_family_attribute_defaults e WHERE e.item_type_id = 7188 AND e.attribute_id = d.attribute_id);

INSERT IGNORE INTO item_types SELECT 7190, object_string, stf_name, stf_file, stf_detail_name, stf_detail_file, bazaar_category, equipSlots, equipRestrictions, complete, b_isSitable, container FROM item_types WHERE id = 1115;
INSERT INTO item_family_attribute_defaults (family_id, item_type_id, attribute_id, attribute_value, attribute_value_max, attribute_order, attribute_type)
  SELECT d.family_id, 7190, d.attribute_id, CASE a.name WHEN 'condition' THEN '15000/15000' WHEN 'cat_armor_encumbrance.armor_health_encumbrance' THEN '15' WHEN 'cat_armor_encumbrance.armor_action_encumbrance' THEN '10' WHEN 'cat_armor_encumbrance.armor_mind_encumbrance' THEN '10' ELSE d.attribute_value END, d.attribute_value_max, d.attribute_order, d.attribute_type
    FROM item_family_attribute_defaults d INNER JOIN attributes a ON (a.id = d.attribute_id)
   WHERE d.item_type_id = 1115 AND d.family_id = 7 AND a.name NOT IN ('crafter', 'serial_number', 'sockets')
     AND NOT EXISTS (SELECT 1 FROM item_family_attribute_defaults e WHERE e.item_type_id = 7190 AND e.attribute_id = d.attribute_id);

INSERT IGNORE INTO item_types SELECT 7191, object_string, stf_name, stf_file, stf_detail_name, stf_detail_file, bazaar_category, equipSlots, equipRestrictions, complete, b_isSitable, container FROM item_types WHERE id = 718;
INSERT INTO item_family_attribute_defaults (family_id, item_type_id, attribute_id, attribute_value, attribute_value_max, attribute_order, attribute_type)
  SELECT d.family_id, 7191, d.attribute_id, CASE a.name WHEN 'condition' THEN '15000/15000' WHEN 'cat_armor_encumbrance.armor_health_encumbrance' THEN '30' WHEN 'cat_armor_encumbrance.armor_action_encumbrance' THEN '60' WHEN 'cat_armor_encumbrance.armor_mind_encumbrance' THEN '15' ELSE d.attribute_value END, d.attribute_value_max, d.attribute_order, d.attribute_type
    FROM item_family_attribute_defaults d INNER JOIN attributes a ON (a.id = d.attribute_id)
   WHERE d.item_type_id = 718 AND d.family_id = 7 AND a.name NOT IN ('crafter', 'serial_number', 'sockets')
     AND NOT EXISTS (SELECT 1 FROM item_family_attribute_defaults e WHERE e.item_type_id = 7191 AND e.attribute_id = d.attribute_id);

INSERT IGNORE INTO item_types SELECT 7192, object_string, stf_name, stf_file, stf_detail_name, stf_detail_file, bazaar_category, equipSlots, equipRestrictions, complete, b_isSitable, container FROM item_types WHERE id = 1063;
INSERT INTO item_family_attribute_defaults (family_id, item_type_id, attribute_id, attribute_value, attribute_value_max, attribute_order, attribute_type)
  SELECT d.family_id, 7192, d.attribute_id, CASE a.name WHEN 'condition' THEN '15000/15000' WHEN 'cat_armor_encumbrance.armor_health_encumbrance' THEN '15' WHEN 'cat_armor_encumbrance.armor_action_encumbrance' THEN '10' WHEN 'cat_armor_encumbrance.armor_mind_encumbrance' THEN '10' ELSE d.attribute_value END, d.attribute_value_max, d.attribute_order, d.attribute_type
    FROM item_family_attribute_defaults d INNER JOIN attributes a ON (a.id = d.attribute_id)
   WHERE d.item_type_id = 1063 AND d.family_id = 7 AND a.name NOT IN ('crafter', 'serial_number', 'sockets')
     AND NOT EXISTS (SELECT 1 FROM item_family_attribute_defaults e WHERE e.item_type_id = 7192 AND e.attribute_id = d.attribute_id);

INSERT IGNORE INTO item_types SELECT 7193, object_string, stf_name, stf_file, stf_detail_name, stf_detail_file, bazaar_category, equipSlots, equipRestrictions, complete, b_isSitable, container FROM item_types WHERE id = 959;
INSERT INTO item_family_attribute_defaults (family_id, item_type_id, attribute_id, attribute_value, attribute_value_max, attribute_order, attribute_type)
  SELECT d.family_id, 7193, d.attribute_id, CASE a.name WHEN 'condition' THEN '15000/15000' WHEN 'cat_armor_encumbrance.armor_health_encumbrance' THEN '90' WHEN 'cat_armor_encumbrance.armor_action_encumbrance' THEN '35' WHEN 'cat_armor_encumbrance.armor_mind_encumbrance' THEN '20' ELSE d.attribute_value END, d.attribute_value_max, d.attribute_order, d.attribute_type
    FROM item_family_attribute_defaults d INNER JOIN attributes a ON (a.id = d.attribute_id)
   WHERE d.item_type_id = 959 AND d.family_id = 7 AND a.name NOT IN ('crafter', 'serial_number', 'sockets')
     AND NOT EXISTS (SELECT 1 FROM item_family_attribute_defaults e WHERE e.item_type_id = 7193 AND e.attribute_id = d.attribute_id);

INSERT IGNORE INTO item_types SELECT 7194, object_string, stf_name, stf_file, stf_detail_name, stf_detail_file, bazaar_category, equipSlots, equipRestrictions, complete, b_isSitable, container FROM item_types WHERE id = 1158;
INSERT INTO item_family_attribute_defaults (family_id, item_type_id, attribute_id, attribute_value, attribute_value_max, attribute_order, attribute_type)
  SELECT d.family_id, 7194, d.attribute_id, CASE a.name WHEN 'condition' THEN '15000/15000' WHEN 'cat_armor_encumbrance.armor_health_encumbrance' THEN '10' WHEN 'cat_armor_encumbrance.armor_action_encumbrance' THEN '20' WHEN 'cat_armor_encumbrance.armor_mind_encumbrance' THEN '10' ELSE d.attribute_value END, d.attribute_value_max, d.attribute_order, d.attribute_type
    FROM item_family_attribute_defaults d INNER JOIN attributes a ON (a.id = d.attribute_id)
   WHERE d.item_type_id = 1158 AND d.family_id = 7 AND a.name NOT IN ('crafter', 'serial_number', 'sockets')
     AND NOT EXISTS (SELECT 1 FROM item_family_attribute_defaults e WHERE e.item_type_id = 7194 AND e.attribute_id = d.attribute_id);

