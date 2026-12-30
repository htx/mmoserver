-- Figrin D'an and the Modal Nodes in Mos Eisley's cantina (docs/PROFESSIONS.md "Bands that are always there").
--
-- Their alcove was empty: the client has the ommni box, the microphone, the speakers and the music there, and Figrin D'an's looks. The names of the others are the
-- films', and who stands where is our own choice. An older ZoneServer shows them without instruments. Safe to run twice.
USE swganh;

INSERT INTO attributes (name, internal, attribute_internal_description) SELECT 'npc_animation', 1, '' FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM attributes WHERE name = 'npc_animation');
INSERT INTO attributes (name, internal, attribute_internal_description) SELECT 'npc_instrument', 1, '' FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM attributes WHERE name = 'npc_instrument');

INSERT IGNORE INTO persistent_npcs (id, parentId, family, type, firstName, lastName, posture, moodId, state, cl, faction, oX, oY, oZ, oW, x, y, z, planet_id, stf_variable_id, stf_file_id, scale) VALUES
  (47513195001, 1082880, 2, 'object/mobile/shared_dressed_tatooine_figrin_dan.iff', 'Figrin', 'D''an', 9, 0, 0, 1, 1, 0, 0.0000, 0, 1.0000, 5.10, -0.89, -14.20, 8, 'entertainer', 'mob/creature_names', 1),  -- kloo horn
  (47513195003, 1082880, 2, 'object/mobile/shared_dressed_tatooine_figrin_dan.iff', 'Doikk', 'Na''ts', 9, 0, 0, 1, 1, 0, -0.1045, 0, 0.9945, 7.00, -0.89, -14.70, 8, 'entertainer', 'mob/creature_names', 1),  -- fizz
  (47513195005, 1082880, 2, 'object/mobile/shared_dressed_tatooine_figrin_dan.iff', 'Tedn', 'Dahai', 9, 0, 0, 1, 1, 0, -0.1564, 0, 0.9877, 7.90, -0.89, -16.20, 8, 'entertainer', 'mob/creature_names', 1),  -- fanfar
  (47513195007, 1082880, 2, 'object/mobile/shared_dressed_tatooine_figrin_dan.iff', 'Nalan', 'Cheel', 9, 0, 0, 1, 1, 0, 0.1219, 0, 0.9925, 3.00, -0.89, -14.90, 8, 'entertainer', 'mob/creature_names', 1),  -- bandfill
  (47513195009, 1082880, 2, 'object/mobile/shared_dressed_tatooine_figrin_dan.iff', 'Tech', 'Mo''r', 9, 0, 0, 1, 1, 0, 0.3987, 0, 0.9171, 4.26, -0.89, -16.93, 8, 'entertainer', 'mob/creature_names', 1);  -- ommni box, which stands there
INSERT INTO persistent_npc_attributes (npc_id, attribute_id, value, `order`)
SELECT v.npc_id, a.id, v.value, 0 FROM (
  SELECT 47513195001 AS npc_id, 'npc_animation' AS name, 'music_3' AS value
  UNION ALL SELECT 47513195001, 'npc_instrument', 'object/tangible/instrument/shared_kloo_horn.iff'
  UNION ALL SELECT 47513195003, 'npc_animation', 'music_3'
  UNION ALL SELECT 47513195003, 'npc_instrument', 'object/tangible/instrument/shared_fizz.iff'
  UNION ALL SELECT 47513195005, 'npc_animation', 'music_3'
  UNION ALL SELECT 47513195005, 'npc_instrument', 'object/tangible/instrument/shared_fanfar.iff'
  UNION ALL SELECT 47513195007, 'npc_animation', 'music_1'
  UNION ALL SELECT 47513195007, 'npc_instrument', 'object/tangible/instrument/shared_bandfill.iff'
  UNION ALL SELECT 47513195009, 'npc_animation', 'music_4'
  UNION ALL SELECT 47513195001, 'no_chat', '1'
  UNION ALL SELECT 47513195003, 'no_chat', '1'
  UNION ALL SELECT 47513195005, 'no_chat', '1'
  UNION ALL SELECT 47513195007, 'no_chat', '1'
  UNION ALL SELECT 47513195009, 'no_chat', '1'
) v JOIN attributes a ON a.name = CONVERT(v.name USING utf8) COLLATE utf8_general_ci
  WHERE NOT EXISTS (SELECT 1 FROM persistent_npc_attributes p WHERE p.npc_id = v.npc_id AND p.attribute_id = a.id);
