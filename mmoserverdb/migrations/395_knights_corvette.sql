-- The trials of a knight have their tenth now, four officers of a corvette (docs/JEDI.md): with the ships of migrations 392 and 393 one can board one. Whoever has the tenth or a later
-- one of until now keeps it, and what he has done of it: it is the next one. Step of the quest: side x 1000 + number x 10.
--
-- Needs migrations 375 and 393 and the scripts of the same day. Safe to run twice.
USE swganh;

UPDATE character_quests q INNER JOIN quest_definitions d ON (d.quest_id = q.quest_id)
   SET q.step = q.step + 10
 WHERE d.name = 'knight_trials' AND q.state = 'active' AND q.step >= 1000 AND FLOOR(q.step / 10) MOD 100 >= 10
   AND NOT EXISTS (SELECT 1 FROM jedi_settings WHERE name = 'knight_trials_of');

INSERT IGNORE INTO jedi_settings (name, value, source) VALUES
  ('knight_trials_of', 14, 'not to be changed: how many trials the steps of the quest are counted by (players'' guide, January 2005)');
