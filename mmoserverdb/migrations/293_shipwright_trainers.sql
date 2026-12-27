-- The shipwrights' trainers teach (docs/SPACE.md, "Shipwrights"): they stood in the starports of Corellia and Naboo and had nothing to say. Their greeting and the
-- rest are the client's (skill_teacher), the pages those of every other trainer. Dearic's was missing: he stands where Coronet's does, in the same building
-- (swganh wiki, "Shipwright (Profession)", has all seven).
--
-- Safe to run twice.
USE swganh;

REPLACE INTO conversations (id, description) VALUES (2750, 'shipwright trainer dialog');
-- 18 skills: to learn now (2 leads to the price), and to ask about
DROP TEMPORARY TABLE IF EXISTS crafts;
CREATE TEMPORARY TABLE crafts (n INT NOT NULL AUTO_INCREMENT PRIMARY KEY, name VARCHAR(64) NOT NULL) DEFAULT CHARSET=utf8;
INSERT INTO crafts (name) SELECT skill_name FROM skills WHERE skill_name LIKE 'crafting\_shipwright\_%' ORDER BY skill_name NOT LIKE '%novice', skill_id;
REPLACE INTO conversation_options (id, customText, stf_file, stf_variable, event, pageLink)
  SELECT 301000 + n, NULL, 'skl_n', name, 2, 3 FROM crafts;
REPLACE INTO conversation_options (id, customText, stf_file, stf_variable, event, pageLink)
  SELECT 301100 + n, NULL, 'skl_n', name, 3, 7 FROM crafts;
DROP TEMPORARY TABLE crafts;
REPLACE INTO conversation_options (id, customText, stf_file, stf_variable, event, pageLink) VALUES (301099, NULL, 'skill_teacher', 'back', 0, 14), (301199, NULL, 'skill_teacher', 'back', 0, 14);
INSERT IGNORE INTO conversation_option_batches (id, option_id) SELECT 301000, id FROM conversation_options WHERE id BETWEEN 301001 AND 301099;
INSERT IGNORE INTO conversation_option_batches (id, option_id) SELECT 301100, id FROM conversation_options WHERE id BETWEEN 301101 AND 301199;
-- the weaponsmiths' trainers' pages, with these
REPLACE INTO conversation_pages (conversation_id, page, customText, stfFile, stfVariable, option_batch, animation)
  SELECT 2750, page, customText, stfFile, IF(stfVariable = 'trainer_weaponsmith', 'trainer_shipwright', stfVariable), CASE page WHEN 2 THEN 301000 WHEN 4 THEN 301100 ELSE option_batch END, animation
    FROM conversation_pages WHERE conversation_id = 21;

INSERT IGNORE INTO persistent_npcs (id, parentId, family, type, firstName, lastName, posture, moodId, state, cl, faction, oX, oY, oZ, oW, x, y, z, planet_id, stf_variable_id, stf_file_id, scale)
  SELECT 47513140003, 3175353, family, type, firstName, lastName, posture, moodId, state, cl, faction, oX, oY, oZ, oW, x, y, z, 7, stf_variable_id, stf_file_id, scale FROM persistent_npcs WHERE id = 47244640469;
INSERT INTO persistent_npc_attributes (npc_id, attribute_id, value, `order`)
  SELECT n.id, a.id, '2750', 0 FROM persistent_npcs n INNER JOIN attributes a ON (a.name = 'base_conversation')
   WHERE n.stf_variable_id = 'shipwright_trainer' AND n.family = 1 AND NOT EXISTS (SELECT 1 FROM persistent_npc_attributes v WHERE v.npc_id = n.id AND v.attribute_id = a.id);
