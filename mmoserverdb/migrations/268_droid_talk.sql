-- What one says to a droid with a personality (docs/DROIDS.md, "Personalities"): the client's texts (hireling/hireling_droid_*.stf) for
-- teaching it its commands, one conversation for each of the six chips. Which command comes under which heading is reconstructed.
--
-- Safe to run twice; an older ZoneServer doesn't use it.
USE swganh;

INSERT IGNORE INTO conversation_event_types (id, description) VALUES
  (200, 'droid: a group of commands'),
  (201, 'droid: a command to teach');

DROP TEMPORARY TABLE IF EXISTS tmp_chips;
DROP TEMPORARY TABLE IF EXISTS tmp_said;
CREATE TEMPORARY TABLE tmp_chips (chip INT, name VARCHAR(16));
INSERT INTO tmp_chips VALUES (1, 'geek'), (2, 'prissy'), (3, 'sarcastic'), (4, 'slang'), (5, 'stupid'), (6, 'worshipful');

-- n: 1 the beginning, 11 to 15 the groups, 20 and more a command by the client's number for it (obj_attr_n, pet_command_<n>)
CREATE TEMPORARY TABLE tmp_said (n INT, page INT, text VARCHAR(40), event INT, link INT);
INSERT INTO tmp_said VALUES
  (1, 1, 'command_reply_1', 0, 2),
  (11, 2, 'move_commands', 200, 3), (12, 2, 'combat_commands', 200, 3), (13, 2, 'patrolling_commands', 200, 3), (14, 2, 'formation_commands', 200, 3), (15, 2, 'friendship_commands', 200, 3),
  (20, 3, 'command_follow', 201, 4), (37, 3, 'command_follow_other', 201, 4), (21, 3, 'command_stay', 201, 4), (31, 3, 'command_release', 201, 4), (33, 3, 'menu_repair_other', 201, 4),
  (22, 3, 'command_guard', 201, 4), (24, 3, 'command_attack', 201, 4),
  (25, 3, 'command_patrol', 201, 4), (26, 3, 'command_get_patrol_point', 201, 4), (27, 3, 'command_clear_patrol_points', 201, 4),
  (28, 3, 'command_assume_formation_1', 201, 4), (29, 3, 'command_assume_formation_2', 201, 4),
  (23, 3, 'command_friend', 201, 4), (36, 3, 'command_group_1', 201, 4);

INSERT IGNORE INTO conversations (id, description) SELECT 2600 + chip, CONCAT('Droid with a personality: ', name) FROM tmp_chips;
INSERT IGNORE INTO conversation_options (id, customText, stf_file, stf_variable, event, pageLink)
  SELECT 260000 + chip * 100 + n, '', CONCAT('hireling/hireling_droid_', name), text, event, link FROM tmp_chips JOIN tmp_said ORDER BY chip, n;
INSERT INTO conversation_option_batches (id, option_id)
  SELECT b.id, b.option_id FROM (SELECT 260000 + chip * 100 + page AS id, 260000 + chip * 100 + n AS option_id FROM tmp_chips JOIN tmp_said) b
  WHERE NOT EXISTS (SELECT 1 FROM conversation_option_batches o WHERE o.id = b.id AND o.option_id = b.option_id) ORDER BY b.id, b.option_id;
INSERT IGNORE INTO conversation_pages (conversation_id, page, customText, stfFile, stfVariable, option_batch, animation)
  SELECT 2600 + chip, p.page, '', CONCAT('hireling/hireling_droid_', name), p.text, IF(p.page = 4, 0, 260000 + chip * 100 + p.page), 0
  FROM tmp_chips JOIN (SELECT 1 page, 'start_convo_1' text UNION SELECT 2, 'start_convo_2' UNION SELECT 3, 'start_convo_4' UNION SELECT 4, 'which_command') p ORDER BY chip, p.page;

DROP TEMPORARY TABLE tmp_said;
DROP TEMPORARY TABLE tmp_chips;
