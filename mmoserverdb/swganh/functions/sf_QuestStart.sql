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
-- Definition of function `sf_QuestStart`
--

DROP FUNCTION IF EXISTS `sf_QuestStart`;

DELIMITER $$

/*!50003 SET @TEMP_SQL_MODE=@@SQL_MODE, SQL_MODE='STRICT_TRANS_TABLES,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ $$
CREATE FUNCTION `sf_QuestStart`(who BIGINT(20) UNSIGNED, quest INT(10) UNSIGNED, first_step INT(11)) RETURNS bigint(20) SQL SECURITY INVOKER
BEGIN

--
-- A character takes a quest (docs/QUESTS.md), at its first step and with nothing counted.
--
-- Returns how often he has taken it by now, or, with nothing changed,
--  -1 no such quest        -2 he is on it already
--  -3 he has done it, and it can't be done again
--  -4 he has to wait
--

  DECLARE now_state CHAR(16) CHARSET utf8 DEFAULT NULL;
  DECLARE taken INT DEFAULT 0;
  DECLARE done INT DEFAULT 0;
  DECLARE wait BIGINT DEFAULT 0;
  DECLARE again INT DEFAULT NULL;
  DECLARE refusal INT DEFAULT 0;

  -- a missing row leaves the variable as it was
  DECLARE CONTINUE HANDLER FOR NOT FOUND BEGIN END;

  -- The row first: two that begin at once wait for each other here.
  INSERT INTO character_quests (character_id, quest_id, state, step) VALUES (who, quest, 'abandoned', 0) ON DUPLICATE KEY UPDATE quest_id = quest;
  SELECT q.state, q.times_taken, q.times_done, q.wait_until INTO now_state, taken, done, wait
    FROM character_quests q WHERE q.character_id = who AND q.quest_id = quest FOR UPDATE;
  SELECT d.repeatable INTO again FROM quest_definitions d WHERE d.quest_id = quest;

  IF again IS NULL THEN
    SET refusal = -1;
  ELSEIF now_state = 'active' THEN
    SET refusal = -2;
  ELSEIF done > 0 AND again = 0 THEN
    SET refusal = -3;
  ELSEIF wait > UNIX_TIMESTAMP() THEN
    SET refusal = -4;
  END IF;
  IF refusal < 0 THEN
    DELETE FROM character_quests WHERE character_id = who AND quest_id = quest AND times_taken = 0;
    RETURN refusal;
  END IF;

  DELETE FROM character_quest_counts WHERE character_id = who AND quest_id = quest;
  UPDATE character_quests q SET q.state = 'active', q.step = first_step, q.wait_until = 0, q.taken_at = UNIX_TIMESTAMP(), q.finished_at = 0, q.times_taken = taken + 1
   WHERE q.character_id = who AND q.quest_id = quest;

  RETURN taken + 1;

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
