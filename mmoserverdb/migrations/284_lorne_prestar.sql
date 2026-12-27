-- Lorne Prestar, chief of security in Mos Taike, stood in Mos Eisley, and so did his jobs (migration 257). Now he is in the middle of
-- Mos Taike, where the game's wiki has him (3827 2368). Where he stood is somebody else now, as the swganh wiki's list has it: the
-- old man who tells of Fort Tusken. His talk is the client's (spawning/static_npc/herald_tatooine_fort_tusken); script/quests/heralds.cs
-- does the rest: a waypoint, which is gone once the player is within 80 m of the place (docs/GIVERS.md).
--
-- Safe to run twice.
USE swganh;

UPDATE persistent_npcs SET x = 3827, y = 20, z = 2368, oX = 0, oY = 0.7071, oZ = 0, oW = -0.7071 WHERE id = 47513076395 AND planet_id = 8;
UPDATE quest_series SET x = 3827, y = 20, z = 2368 WHERE series = 'lorne_prestar';

CREATE TABLE IF NOT EXISTS heralds (
  conversation INT(10) UNSIGNED NOT NULL PRIMARY KEY,
  quest VARCHAR(64) NOT NULL COMMENT 'quest_definitions: can be taken again and again',
  text_file VARCHAR(128) NOT NULL COMMENT 'the client''s file with the talk and the waypoint''s name',
  planet_id INT(10) UNSIGNED NOT NULL,
  x FLOAT NOT NULL COMMENT 'the place that is told of',
  z FLOAT NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COMMENT='people who tell of a place: script/quests/heralds.cs';

INSERT IGNORE INTO conversations (id, description) VALUES (2800, 'herald: Fort Tusken');
INSERT IGNORE INTO conversation_options (id, customText, stf_file, stf_variable, event, pageLink) VALUES
  (299001, NULL, 'spawning/static_npc/herald_tatooine_fort_tusken', 'player_1_1', 47, 2),
  (299002, NULL, 'spawning/static_npc/herald_tatooine_fort_tusken', 'player_2_1', 0, 3),
  (299003, NULL, 'spawning/static_npc/herald_tatooine_fort_tusken', 'player_3_1', 0, 4),
  (299004, NULL, 'spawning/static_npc/herald_tatooine_fort_tusken', 'player_sorry', 0, 6),
  (299005, NULL, 'spawning/static_npc/herald_tatooine_fort_tusken', 'player_reset', 48, 7);
INSERT IGNORE INTO conversation_option_batches (id, option_id) VALUES
  (299001, 299001), (299001, 299002), (299001, 299003), (299002, 299001), (299002, 299002), (299003, 299004), (299003, 299005);
INSERT IGNORE INTO conversation_pages (conversation_id, page, customText, stfFile, stfVariable, option_batch, animation) VALUES
  (2800, 1, '', 'spawning/static_npc/herald_tatooine_fort_tusken', 'npc_1_1', 299001, 0),
  (2800, 2, '', 'spawning/static_npc/herald_tatooine_fort_tusken', 'npc_2_1', 0, 0),
  (2800, 3, '', 'spawning/static_npc/herald_tatooine_fort_tusken', 'npc_3_1', 0, 0),
  (2800, 4, '', 'spawning/static_npc/herald_tatooine_fort_tusken', 'npc_4_1', 299002, 0),
  (2800, 5, '', 'spawning/static_npc/herald_tatooine_fort_tusken', 'npc_work_1', 299003, 0),
  (2800, 6, '', 'spawning/static_npc/herald_tatooine_fort_tusken', 'npc_backtowork_1', 0, 0),
  (2800, 7, '', 'spawning/static_npc/herald_tatooine_fort_tusken', 'npc_reset', 0, 0);

INSERT IGNORE INTO quest_definitions (quest_id, name, repeatable) VALUES (11950, 'herald_fort_tusken', 1);
REPLACE INTO heralds (conversation, quest, text_file, planet_id, x, z) VALUES
  (2800, 'herald_fort_tusken', 'spawning/static_npc/herald_tatooine_fort_tusken', 8, -3969, 6267);

INSERT IGNORE INTO persistent_npcs (id, parentId, family, type, firstName, lastName, posture, moodId, state, cl, faction, oX, oY, oZ, oW, x, y, z, planet_id, stf_variable_id, stf_file_id, scale) VALUES
  (47513140001, 0, 13, 'object/mobile/shared_dressed_tatooine_nomad.iff', NULL, NULL, 0, 0, 0, 1, 1, 0, 0.94, 0, 0.34, 3376.08, 5, -4786.24, 8, 'nomad', 'mob/creature_names', 1);
INSERT INTO persistent_npc_attributes (npc_id, attribute_id, value, `order`)
  SELECT 47513140001, a.id, v.value, 0
    FROM (SELECT 'base_conversation' AS name, '2800' AS value UNION ALL SELECT 'quest_sign', '1') v INNER JOIN attributes a ON (a.name = v.name)
   WHERE NOT EXISTS (SELECT 1 FROM persistent_npc_attributes o WHERE o.npc_id = 47513140001 AND o.attribute_id = a.id);

INSERT INTO config_zone_scripts (planet_id, file, priority)
  SELECT 8, 'script/quests/heralds.cs', 0 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM config_zone_scripts WHERE planet_id = 8 AND file = 'script/quests/heralds.cs');
