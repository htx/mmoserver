-- Oola dances in Jabba's palace (docs/PROFESSIONS.md, "Bands that are always there"): the client has a mood for her alone, as for Sy Snootles. The posture
-- and the state in her row were numbers that no client knows for it. Together with the new ZoneServer: before it she just stands there. Safe to run twice.
USE swganh;

INSERT INTO attributes (name, internal, attribute_internal_description) SELECT 'npc_mood', 1, '' FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM attributes WHERE name = 'npc_mood');
UPDATE persistent_npcs SET posture = 0, state = 0 WHERE id = 47513078663 AND type = 'object/mobile/shared_oola.iff' AND posture = 512 AND state = 32768;
INSERT INTO persistent_npc_attributes (npc_id, attribute_id, value, `order`)
SELECT n.id, a.id, 'themepark_oola', 0 FROM persistent_npcs n JOIN attributes a ON a.name = 'npc_mood'
  WHERE n.id = 47513078663 AND NOT EXISTS (SELECT 1 FROM persistent_npc_attributes p WHERE p.npc_id = n.id AND p.attribute_id = a.id);
