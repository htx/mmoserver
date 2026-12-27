-- The chassis dealers, who have stood in the starports without a word (docs/SPACE.md, "Dealers"): they build ships from blueprints and buy parts from destroyed
-- ships. Every line is the client's (conversation/chassis_npc); data/script/space/dealers.cs does the rest.
--
-- Needs migrations 290 and 291. Safe to run twice.
USE swganh;

INSERT IGNORE INTO conversation_event_types (id, description) VALUES (180, 'chassis dealer: build a ship'), (181, 'chassis dealer: sell parts');

REPLACE INTO conversations (id, description) VALUES (2740, 'Chassis dealer');
REPLACE INTO conversation_options (id, customText, stf_file, stf_variable, event, pageLink) VALUES
  (300001, NULL, 'conversation/chassis_npc', 's_2f553ea8', 180, 2),
  (300002, NULL, 'conversation/chassis_npc', 's_94e3013f', 181, 3),
  (300003, NULL, 'conversation/chassis_npc', 's_93a92e8', 0, 5),
  (300004, NULL, 'conversation/chassis_npc', 's_42d3759c', 0, 6);
INSERT IGNORE INTO conversation_option_batches (id, option_id) VALUES (300001, 300001), (300001, 300002), (300001, 300003), (300001, 300004),
  (300002, 300001), (300002, 300002), (300002, 300004);
REPLACE INTO conversation_pages (conversation_id, page, customText, stfFile, stfVariable, option_batch, animation) VALUES
  (2740, 1, '', 'conversation/chassis_npc', 's_9ed93871', 300001, 0),
  (2740, 2, '', 'conversation/chassis_npc', 's_bcb592f', 0, 0),
  (2740, 3, '', 'conversation/chassis_npc', 's_aae81853', 0, 0),
  (2740, 4, '', 'conversation/chassis_npc', 's_3310c404', 0, 0),
  (2740, 5, '', 'conversation/chassis_npc', 's_37386aa2', 300002, 0),
  (2740, 6, '', 'conversation/chassis_npc', 's_37f48153', 0, 0);

UPDATE persistent_npcs SET family = 13 WHERE type LIKE 'object/mobile/shared_space_chassis_broker_%';
INSERT INTO persistent_npc_attributes (npc_id, attribute_id, value, `order`)
  SELECT n.id, a.id, '2740', 0 FROM persistent_npcs n INNER JOIN attributes a ON (a.name = 'base_conversation')
   WHERE n.type LIKE 'object/mobile/shared_space_chassis_broker_%'
     AND NOT EXISTS (SELECT 1 FROM persistent_npc_attributes v WHERE v.npc_id = n.id AND v.attribute_id = a.id);

INSERT INTO config_zone_scripts (planet_id, file, priority)
  SELECT p.planet_id, 'script/space/dealers.cs', 0 FROM planet p
   WHERE p.planet_id < 10 AND NOT EXISTS (SELECT 1 FROM config_zone_scripts c WHERE c.planet_id = p.planet_id AND c.file = 'script/space/dealers.cs');
