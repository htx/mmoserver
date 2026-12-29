-- The pilots' recruiters (docs/SPACE.md, "Joining and retiring"): they say where one learns to fly, and take a pilot's papers back. Two of the five weren't there.
-- Written by tools/reference/pilot_recruiters_sql.py: edit that, not this. The script is data/script/space/recruiters.cs.
--
-- Needs migration 333. Safe to run twice.
USE swganh;

INSERT IGNORE INTO conversation_event_types (id, description) VALUES
  (184, 'pilots'' recruiter: the way to the first'),
  (185, 'pilots'' recruiter: the way to the second'),
  (186, 'pilots'' recruiter: the way to the third'),
  (187, 'pilots'' recruiter: retires');
DELETE FROM conversation_pages WHERE conversation_id BETWEEN 2773 AND 2775 AND page >= 1;
DELETE FROM conversation_option_batches WHERE id BETWEEN 277300 AND 277599 AND id % 100 >= 1;
DELETE FROM conversation_options WHERE id BETWEEN 448010 AND 448999 OR id BETWEEN 449010 AND 449999 OR id BETWEEN 450010 AND 450999;

INSERT IGNORE INTO conversation_event_types (id, description) VALUES
  (173, 'pilots'' trainer: takes the mission'),
  (174, 'pilots'' trainer: reports'),
  (175, 'pilots'' trainer: learns starships'),
  (176, 'pilots'' trainer: learns weapons'),
  (177, 'pilots'' trainer: learns procedures'),
  (178, 'pilots'' trainer: learns droid');

REPLACE INTO conversation_pages (conversation_id, page, customText, stfFile, stfVariable, option_batch, animation) VALUES
  (2773, 1, '', 'conversation/rebel_broker', 's_c4b91b55', 277301, 0),
  (2773, 2, '', 'conversation/rebel_broker', 's_3bde39e1', 277302, 0),
  (2773, 3, '', 'conversation/rebel_broker', 's_80d99409', 277303, 0),
  (2773, 4, '', 'conversation/rebel_broker', 's_98a75031', 277304, 0),
  (2773, 5, '', 'conversation/rebel_broker', 's_3714bdfe', 277305, 0),
  (2773, 6, '', 'conversation/rebel_broker', 's_43cd3e42', 0, 0),
  (2773, 7, '', 'conversation/rebel_broker', 's_31bc521f', 0, 0),
  (2773, 8, '', 'conversation/rebel_broker', 's_c0ca92b1', 0, 0),
  (2773, 9, '', 'conversation/rebel_broker', 's_aad360f4', 0, 0),
  (2773, 10, '-', '', '', 0, 0),
  (2773, 11, '', 'conversation/rebel_broker', 's_b8e72ced', 277311, 0),
  (2773, 12, '', 'conversation/rebel_broker', 's_b42be0ca', 277312, 0),
  (2773, 13, '', 'conversation/rebel_broker', 's_c3bfda20', 277313, 0),
  (2773, 14, '', 'conversation/rebel_broker', 's_568d0bc', 0, 0),
  (2773, 15, '', 'conversation/rebel_broker', 's_7671cbe2', 0, 0),
  (2773, 16, '', 'conversation/rebel_broker', 's_6ed0d2aa', 0, 0),
  (2773, 17, '', 'conversation/rebel_broker', 's_2a805b93', 0, 0),
  (2774, 1, '', 'conversation/imperial_broker', 's_14270b3', 277401, 0),
  (2774, 2, '', 'conversation/imperial_broker', 's_106caa1d', 277402, 0),
  (2774, 3, '', 'conversation/imperial_broker', 's_e0db13e8', 277403, 0),
  (2774, 4, '', 'conversation/imperial_broker', 's_86cb9899', 277404, 0),
  (2774, 5, '', 'conversation/imperial_broker', 's_3c9c6441', 277405, 0),
  (2774, 6, '', 'conversation/imperial_broker', 's_7287c2b7', 0, 0),
  (2774, 7, '', 'conversation/imperial_broker', 's_3d734747', 0, 0),
  (2774, 8, '', 'conversation/imperial_broker', 's_2fe6ab5f', 0, 0),
  (2774, 9, '', 'conversation/imperial_broker', 's_d1c489c0', 0, 0),
  (2774, 10, '-', '', '', 0, 0),
  (2774, 11, '', 'conversation/imperial_broker', 's_59be173', 277411, 0),
  (2774, 12, '', 'conversation/imperial_broker', 's_458bda80', 277412, 0),
  (2774, 13, '', 'conversation/imperial_broker', 's_fbeabc76', 277413, 0),
  (2774, 14, '', 'conversation/imperial_broker', 's_e8ccc35c', 0, 0),
  (2774, 15, '', 'conversation/imperial_broker', 's_6441a2a6', 0, 0),
  (2774, 16, '', 'conversation/imperial_broker', 's_6441a2a6', 0, 0),
  (2774, 17, '', 'conversation/imperial_broker', 's_e2dae58f', 0, 0),
  (2775, 1, '', 'conversation/privateer_broker', 's_c3f7c619', 277501, 0),
  (2775, 2, '', 'conversation/privateer_broker', 's_4cc40305', 277502, 0),
  (2775, 3, '', 'conversation/privateer_broker', 's_f800df2d', 277503, 0),
  (2775, 4, '', 'conversation/privateer_broker', 's_8c645195', 277504, 0),
  (2775, 5, '', 'conversation/privateer_broker', 's_fd94591f', 277505, 0),
  (2775, 6, '', 'conversation/privateer_broker', 's_bedc35ff', 0, 0),
  (2775, 7, '', 'conversation/privateer_broker', 's_f58ab655', 0, 0),
  (2775, 8, '', 'conversation/privateer_broker', 's_1d78d511', 0, 0),
  (2775, 9, '', 'conversation/privateer_broker', 's_f15359b4', 0, 0),
  (2775, 10, '-', '', '', 0, 0),
  (2775, 11, '', 'conversation/privateer_broker', 's_13dd951a', 277511, 0),
  (2775, 12, '', 'conversation/privateer_broker', 's_d0969d78', 277512, 0),
  (2775, 13, '', 'conversation/privateer_broker', 's_bdf43a8a', 277513, 0),
  (2775, 14, '', 'conversation/privateer_broker', 's_fcd4dd70', 0, 0),
  (2775, 15, '', 'conversation/privateer_broker', 's_1d546116', 0, 0),
  (2775, 16, '', 'conversation/privateer_broker', 's_2059cc73', 0, 0),
  (2775, 17, '', 'conversation/privateer_broker', 's_79be144a', 0, 0);

REPLACE INTO conversation_options (id, customText, stf_file, stf_variable, event, pageLink) VALUES
  (448010, '', 'conversation/rebel_broker', 's_e81a1436', 0, 2),
  (448011, '', 'conversation/rebel_broker', 's_3fd213c', 0, 9),
  (448020, '', 'conversation/rebel_broker', 's_6491bb19', 0, 3),
  (448021, '', 'conversation/rebel_broker', 's_d15ec255', 0, 4),
  (448022, '', 'conversation/rebel_broker', 's_63cd6ccb', 0, 5),
  (448030, '', 'conversation/rebel_broker', 's_159911f5', 184, 6),
  (448031, '', 'conversation/rebel_broker', 's_70f18874', 0, 2),
  (448040, '', 'conversation/rebel_broker', 's_159911f5', 185, 7),
  (448041, '', 'conversation/rebel_broker', 's_70f18874', 0, 2),
  (448050, '', 'conversation/rebel_broker', 's_159911f5', 186, 8),
  (448051, '', 'conversation/rebel_broker', 's_70f18874', 0, 2),
  (448110, '', 'conversation/rebel_broker', 's_fc2710b9', 0, 12),
  (448111, '', 'conversation/rebel_broker', 's_3fd213c', 0, 15),
  (448120, '', 'conversation/rebel_broker', 's_658b5a75', 0, 13),
  (448121, '', 'conversation/rebel_broker', 's_697a1143', 0, 14),
  (448130, '', 'conversation/rebel_broker', 's_f72f24be', 187, 16),
  (448131, '', 'conversation/rebel_broker', 's_697a1143', 0, 14),
  (449010, '', 'conversation/imperial_broker', 's_61a663b2', 0, 2),
  (449011, '', 'conversation/imperial_broker', 's_445a2be4', 0, 9),
  (449020, '', 'conversation/imperial_broker', 's_4cafd748', 0, 3),
  (449021, '', 'conversation/imperial_broker', 's_1b2086de', 0, 4),
  (449022, '', 'conversation/imperial_broker', 's_23ef3e33', 0, 5),
  (449030, '', 'conversation/imperial_broker', 's_df2917b1', 184, 6),
  (449031, '', 'conversation/imperial_broker', 's_70f18874', 0, 2),
  (449040, '', 'conversation/imperial_broker', 's_df2917b1', 185, 7),
  (449041, '', 'conversation/imperial_broker', 's_70f18874', 0, 2),
  (449050, '', 'conversation/imperial_broker', 's_df2917b1', 186, 8),
  (449051, '', 'conversation/imperial_broker', 's_70f18874', 0, 2),
  (449110, '', 'conversation/imperial_broker', 's_8812be10', 0, 12),
  (449111, '', 'conversation/imperial_broker', 's_169df3bb', 0, 15),
  (449120, '', 'conversation/imperial_broker', 's_658b5a75', 0, 13),
  (449121, '', 'conversation/imperial_broker', 's_f220efed', 0, 14),
  (449130, '', 'conversation/imperial_broker', 's_f72f24be', 187, 16),
  (449131, '', 'conversation/imperial_broker', 's_f220efed', 0, 14),
  (450010, '', 'conversation/privateer_broker', 's_f6dbaaf2', 0, 2),
  (450011, '', 'conversation/privateer_broker', 's_8cb932b7', 0, 9),
  (450020, '', 'conversation/privateer_broker', 's_2c417dde', 0, 3),
  (450021, '', 'conversation/privateer_broker', 's_fd3512f0', 0, 4),
  (450022, '', 'conversation/privateer_broker', 's_83c3a855', 0, 5),
  (450030, '', 'conversation/privateer_broker', 's_159911f5', 184, 6),
  (450031, '', 'conversation/privateer_broker', 's_e3ec2640', 0, 2),
  (450040, '', 'conversation/privateer_broker', 's_159911f5', 185, 7),
  (450041, '', 'conversation/privateer_broker', 's_e3ec2640', 0, 2),
  (450050, '', 'conversation/privateer_broker', 's_159911f5', 186, 8),
  (450051, '', 'conversation/privateer_broker', 's_e3ec2640', 0, 2),
  (450110, '', 'conversation/privateer_broker', 's_a6f3f40b', 0, 12),
  (450111, '', 'conversation/privateer_broker', 's_169df3bb', 0, 15),
  (450120, '', 'conversation/privateer_broker', 's_71bc4ac7', 0, 13),
  (450121, '', 'conversation/privateer_broker', 's_eaf87760', 0, 14),
  (450130, '', 'conversation/privateer_broker', 's_f72f24be', 187, 16),
  (450131, '', 'conversation/privateer_broker', 's_eaf87760', 0, 14);

REPLACE INTO conversation_option_batches (id, option_id) VALUES
  (277301, 448010),
  (277301, 448011),
  (277302, 448020),
  (277302, 448021),
  (277302, 448022),
  (277303, 448030),
  (277303, 448031),
  (277304, 448040),
  (277304, 448041),
  (277305, 448050),
  (277305, 448051),
  (277311, 448110),
  (277311, 448111),
  (277312, 448120),
  (277312, 448121),
  (277313, 448130),
  (277313, 448131),
  (277401, 449010),
  (277401, 449011),
  (277402, 449020),
  (277402, 449021),
  (277402, 449022),
  (277403, 449030),
  (277403, 449031),
  (277404, 449040),
  (277404, 449041),
  (277405, 449050),
  (277405, 449051),
  (277411, 449110),
  (277411, 449111),
  (277412, 449120),
  (277412, 449121),
  (277413, 449130),
  (277413, 449131),
  (277501, 450010),
  (277501, 450011),
  (277502, 450020),
  (277502, 450021),
  (277502, 450022),
  (277503, 450030),
  (277503, 450031),
  (277504, 450040),
  (277504, 450041),
  (277505, 450050),
  (277505, 450051),
  (277511, 450110),
  (277511, 450111),
  (277512, 450120),
  (277512, 450121),
  (277513, 450130),
  (277513, 450131);

REPLACE INTO conversations (id, description) VALUES
  (2773, 'Pilots'' recruiter: rebel'),
  (2774, 'Pilots'' recruiter: imperial'),
  (2775, 'Pilots'' recruiter: neutral');

DELETE FROM persistent_npcs WHERE id IN (47513150001, 47513150003);
INSERT INTO persistent_npcs (id, parentId, family, type, firstName, lastName, posture, moodId, state, cl, faction, oX, oY, oZ, oW, x, y, z, planet_id, stf_variable_id, stf_file_id, scale) VALUES
  (47513150001, 0, 13, 'object/mobile/shared_dressed_rebel_army_captain_human_male_01.iff', '', '', 0, 0, 0, 1, 1, 0, 1, 0, 0, -5072, 21, -2343, 0, 'j_pai_brek', 'npc_spawner_n', 1),
  (47513150003, 0, 13, 'object/mobile/shared_dressed_imperial_lieutenant_m.iff', '', '', 0, 0, 0, 1, 1, 0, 1, 0, 0, -3406, 86, 3101, 0, 'zhanks', 'npc_spawner_n', 1);

UPDATE persistent_npcs SET family = 13 WHERE id IN (47513150001, 47513080969, 47513075827, 47513150003, 47513075887);
INSERT INTO persistent_npc_attributes (npc_id, attribute_id, value, `order`)
  SELECT r.npc, a.id, r.talk, 0 FROM (SELECT 47513150001 AS npc, 2773 AS talk UNION ALL SELECT 47513080969, 2774 UNION ALL SELECT 47513075827, 2774 UNION ALL SELECT 47513150003, 2774 UNION ALL SELECT 47513075887, 2775) r JOIN attributes a ON a.name = 'base_conversation'
  ON DUPLICATE KEY UPDATE value = VALUES(value);

INSERT INTO config_zone_scripts (planet_id, file, priority)
  SELECT p.planet_id, 'script/space/recruiters.cs', 0 FROM planet p
   WHERE p.name IN ('corellia', 'tatooine', 'naboo')
     AND NOT EXISTS (SELECT 1 FROM config_zone_scripts c WHERE c.planet_id = p.planet_id AND c.file = 'script/space/recruiters.cs');
