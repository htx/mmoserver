-- Max Rebo's band plays in Jabba's palace (docs/PROFESSIONS.md, "Bands that are always there").
--
-- The three stood there and did nothing. Droopy McCool plays his flute as the band in Mos Eisley's cantina does (migration 363), Sy Snootles gets the mood that the
-- client has for her alone, and Max Rebo is played by a script, which also puts his organ there. The band's music is the client's. Together with the new ZoneServer
-- and its scripts: an older one leaves them standing. Safe to run twice.
USE swganh;

INSERT INTO attributes (name, internal, attribute_internal_description) SELECT 'npc_mood', 1, '' FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM attributes WHERE name = 'npc_mood');

-- (a step aside: the organ is wide)
UPDATE persistent_npcs SET posture = 9, x = -13.8 WHERE id = 47513078669 AND type = 'object/mobile/shared_droopy_mccool.iff' AND posture = 0;
INSERT INTO persistent_npc_attributes (npc_id, attribute_id, value, `order`)
SELECT v.npc_id, a.id, v.value, 0 FROM (
  SELECT 47513078669 AS npc_id, 'npc_animation' AS name, 'music_1' AS value
  UNION ALL SELECT 47513078669, 'npc_instrument', 'object/tangible/instrument/shared_flute_droopy.iff'
  UNION ALL SELECT 47513078667, 'npc_mood', 'themepark_sy_snootles'
  UNION ALL SELECT 47513078665, 'no_chat', '1'
  UNION ALL SELECT 47513078667, 'no_chat', '1'
  UNION ALL SELECT 47513078669, 'no_chat', '1'
) v JOIN attributes a ON a.name = CONVERT(v.name USING utf8) COLLATE utf8_general_ci
  WHERE EXISTS (SELECT 1 FROM persistent_npcs n WHERE n.id = v.npc_id)
    AND NOT EXISTS (SELECT 1 FROM persistent_npc_attributes p WHERE p.npc_id = v.npc_id AND p.attribute_id = a.id);

INSERT INTO config_zone_scripts (planet_id, file, priority) SELECT 8, 'script/world/tatooine/jabbas_band.cs', 0 FROM DUAL
  WHERE NOT EXISTS (SELECT 1 FROM config_zone_scripts WHERE file = 'script/world/tatooine/jabbas_band.cs');
