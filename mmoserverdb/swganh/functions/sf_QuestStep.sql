/*
---------------------------------------------------------------------------------------
This source file is part of SWG:ANH (Star Wars Galaxies - A New Hope - Server Emulator)

For more information, visit http://www.swganh.com

Copyright (c) 2006 - 2010 The SWG:ANH Team
---------------------------------------------------------------------------------------
This library is free software; you can redistribute it and/or
modify it under the terms of the GNU Lesser General Public
License as published by the Free Software Foundation; either
version 2.1 of the License, or (at your option) any later version.

This library is distributed in the hope that it will be useful,
but WITHOUT ANY WARRANTY; without even the implied warranty of
MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the GNU
Lesser General Public License for more details.

You should have received a copy of the GNU Lesser General Public
License along with this library; if not, write to the Free Software
Foundation, Inc., 51 Franklin Street, Fifth Floor, Boston, MA  02110-1301  USA
---------------------------------------------------------------------------------------
*/

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8 */;

/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;

USE swganh;

--
-- Definition of function `sf_QuestStep`
--

DROP FUNCTION IF EXISTS `sf_QuestStep`;

DELIMITER $$

/*!50003 SET @TEMP_SQL_MODE=@@SQL_MODE, SQL_MODE='STRICT_TRANS_TABLES,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ $$
CREATE FUNCTION `sf_QuestStep`(who BIGINT(20) UNSIGNED, quest INT(10) UNSIGNED, taken INT(10) UNSIGNED, from_step INT(11), new_state CHAR(16) CHARSET utf8, to_step INT(11), wait BIGINT(20) UNSIGNED, reward TEXT CHARSET utf8) RETURNS text CHARSET utf8 SQL SECURITY INVOKER
BEGIN

--
-- Brings a quest a character is on to its next step, or ends it, and pays him what the
-- step he leaves brings: all of it or nothing. The step he is thought to be at has to be the
-- one he is at, so the same call a second time changes nothing and pays nothing.
--
-- taken: how often he has taken it (sf_QuestStart). new_state: active, done, failed or
-- abandoned. wait: until when he has to wait, seconds since 1970, or 0; when it is done, the
-- quest's own time counts.
-- reward: [{"kind": "credits", "amount": 500}, ...]. The kinds are those of quest_rewards,
-- `id` is the experience's, faction's or badge's, `name` a command's, `family` and `id` an
-- item's; a resource's `id` is its category, `family` the planet where there is some of it now.
-- Things last: they read tables without a lock.
-- Whether there is room for things is for the zone to know, before it asks.
--
-- Returns 1 and the ids of the new things (r1234: of some resource), 2 if he had been paid for that step before, or,
-- with nothing changed,
--  -2 he isn't at that step (any more)     -4 so many credits can't be carried
-- It fails, and nothing has changed, if there is no such resource anywhere.
--

  DECLARE now_state CHAR(16) CHARSET utf8 DEFAULT NULL;
  DECLARE now_step INT DEFAULT NULL;
  DECLARE now_taken INT DEFAULT NULL;
  DECLARE paid INT DEFAULT 0;
  DECLARE cash BIGINT DEFAULT NULL;
  DECLARE credits_paid BIGINT DEFAULT 0;
  DECLARE again INT DEFAULT 0;
  DECLARE pause BIGINT DEFAULT 0;
  DECLARE onward INT DEFAULT new_state = 'done' OR (new_state = 'active' AND to_step > from_step);
  DECLARE place INT DEFAULT 0;
  DECLARE one TEXT CHARSET utf8;
  DECLARE kind CHAR(16) CHARSET utf8;
  DECLARE what INT UNSIGNED;
  DECLARE amount INT;
  DECLARE answer TEXT CHARSET utf8 DEFAULT '1';
  DECLARE found BIGINT UNSIGNED;

  -- a missing row leaves the variable as it was
  DECLARE CONTINUE HANDLER FOR NOT FOUND BEGIN END;

  SELECT q.state, q.step, q.times_taken, q.paid_step INTO now_state, now_step, now_taken, paid
    FROM character_quests q WHERE q.character_id = who AND q.quest_id = quest FOR UPDATE;
  IF NOT (now_state <=> 'active' AND now_step <=> from_step AND now_taken <=> taken) THEN
    RETURN '-2';
  END IF;

  IF JSON_LENGTH(reward) > 0 AND (onward = 0 OR from_step <= paid) THEN
    SET reward = '[]', answer = '2';
  END IF;

  SELECT IFNULL(SUM(r.amount), 0) INTO credits_paid FROM JSON_TABLE(reward, '$[*]' COLUMNS (kind VARCHAR(16) PATH '$.kind', amount BIGINT PATH '$.amount')) r
    WHERE r.kind = 'credits';
  IF credits_paid > 0 THEN
    SELECT i.credits INTO cash FROM inventories i WHERE i.id = who + 1 FOR UPDATE;
    IF NOT (cash + credits_paid <= 2147483647) OR cash IS NULL THEN
      RETURN '-4';
    END IF;
    UPDATE inventories i SET i.credits = i.credits + credits_paid WHERE i.id = who + 1;
  END IF;

  WHILE place < JSON_LENGTH(reward) DO
    SET one = JSON_EXTRACT(reward, CONCAT('$[', place, ']')), place = place + 1;
    SET kind = JSON_VALUE(one, '$.kind'), what = JSON_VALUE(one, '$.id'), amount = JSON_VALUE(one, '$.amount');
    IF kind = 'experience' THEN
      INSERT INTO character_xp (character_id, xp_id, value) VALUES (who, what, amount) ON DUPLICATE KEY UPDATE value = value + amount;
    ELSEIF kind = 'faction' THEN
      INSERT INTO character_faction (character_id, faction_id, value) VALUES (who, what, amount) ON DUPLICATE KEY UPDATE value = value + amount;
    ELSEIF kind = 'badge' THEN
      INSERT IGNORE INTO character_badges (character_id, badge_id) VALUES (who, what);
    ELSEIF kind = 'command' THEN
      INSERT IGNORE INTO character_learned_commands (character_id, command) VALUES (who, JSON_VALUE(one, '$.name'));
    ELSEIF kind = 'bank' THEN
      UPDATE banks b SET b.credits = LEAST(b.credits + amount, 2147483647) WHERE b.id = who + 4;
    ELSEIF kind = 'item' THEN
      WHILE amount > 0 DO
        SET answer = CONCAT(answer, ' ', sf_DefaultItemCreate(JSON_VALUE(one, '$.family'), what, who + 1, 0, 99, 0, 0, 0, '')), amount = amount - 1;
      END WHILE;
    ELSEIF kind = 'resource' THEN
      -- what is to be found on his planet first
      SET found = NULL;
      WITH RECURSIVE under (id) AS (SELECT what UNION SELECT c.id FROM resource_categories c INNER JOIN under u ON (c.parent_id = u.id))
        SELECT r.id INTO found FROM resources r INNER JOIN resource_template t ON (t.id = r.type_id)
          LEFT JOIN resources_spawn_config s ON (s.resource_id = r.id AND s.planet_id = JSON_VALUE(one, '$.family'))
         WHERE r.active = 1 AND t.category_id IN (SELECT id FROM under) ORDER BY s.resource_id IS NULL, RAND() LIMIT 1;
      IF found IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'no such resource';		-- and nothing of all this has happened
      END IF;
      SET answer = CONCAT(answer, ' r', sf_ResourceContainerCreate(found, who + 1, 0, 0, 0, 99, amount));
    END IF;
  END WHILE;

  DELETE FROM character_quest_counts WHERE character_id = who AND quest_id = quest;
  IF new_state = 'done' THEN
    -- its next time pays again
    SELECT d.repeatable, d.wait_seconds INTO again, pause FROM quest_definitions d WHERE d.quest_id = quest;
    SET paid = 0, wait = IF(again = 1 AND pause > 0, UNIX_TIMESTAMP() + pause, 0);
  ELSEIF onward = 1 THEN
    SET paid = GREATEST(paid, from_step);
  END IF;
  UPDATE character_quests q
     SET q.state = new_state, q.step = to_step, q.wait_until = wait, q.paid_step = paid,
         q.finished_at = IF(new_state = 'active', 0, UNIX_TIMESTAMP()), q.times_done = q.times_done + (new_state = 'done')
   WHERE q.character_id = who AND q.quest_id = quest;

  RETURN answer;

END $$
/*!50003 SET SESSION SQL_MODE=@TEMP_SQL_MODE */  $$

DELIMITER ;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
