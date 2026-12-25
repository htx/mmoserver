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
-- Definition of function `sf_SliceEnd`
--

DROP FUNCTION IF EXISTS `sf_SliceEnd`;

DELIMITER $$

/*!50003 SET @TEMP_SQL_MODE=@@SQL_MODE, SQL_MODE='STRICT_TRANS_TABLES,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ $$
CREATE FUNCTION `sf_SliceEnd`(who BIGINT(20) UNSIGNED, thing BIGINT(20) UNSIGNED, knife BIGINT(20) UNSIGNED, knife_uses INT(11), kit BIGINT(20) UNSIGNED, thing_kind CHAR(16) CHARSET utf8, outcome CHAR(24) CHARSET utf8, percentage INT(11), changes TEXT CHARSET utf8) RETURNS bigint(20) SQL SECURITY INVOKER
BEGIN

--
-- The last step of slicing a thing, right or wrong: takes a charge of the knife and the
-- upgrade kit, writes the thing's new values and marks it. A thing is sliced once, whatever
-- came out of it: slice_log has one line for each, with who did it.
--
-- outcome: what was improved, or 'failed'. changes: the visible attributes to write, as
-- [{"name": "...", "value": "..."}]; those it hasn't got yet are put at the end of its list.
-- What the zone is told of the thing's state is the internal attribute `slice`. A slice that
-- worked ends the insurance (Smuggler FAQ v1.47, 2 July 2004), a failed one doesn't (our own
-- choice).
--
-- Asked for the same again, because the answer was lost, it changes nothing and answers 1.
-- Returns 1 or, with nothing changed,
--  -1 no such thing                        -2 it has been sliced, or spoilt, before
--  -5 the knife isn't there, or has another number of charges
--  -6 the kit isn't there                  -7 an attribute the server doesn't know
-- -12 the thing isn't with him
--
-- sf_SliceCheck comes first and locks the three things and their bags. Attributes and the log
-- aren't locked, only the lines that change: with a lock on what isn't there yet, slices of
-- different things would wait for each other.
--

  DECLARE checked BIGINT(20) DEFAULT NULL;
  DECLARE thing_type INT DEFAULT NULL;
  DECLARE charges_line BIGINT(20) UNSIGNED DEFAULT NULL;
  DECLARE charges INT DEFAULT 1;
  DECLARE by_whom BIGINT(20) UNSIGNED DEFAULT NULL;
  DECLARE was CHAR(24) CHARSET utf8 DEFAULT NULL;
  DECLARE was_percentage INT DEFAULT NULL;
  DECLARE known INT DEFAULT 0;
  DECLARE place INT DEFAULT 0;
  DECLARE last_place INT DEFAULT 0;
  DECLARE changed_id INT DEFAULT NULL;
  DECLARE changed_value CHAR(255) CHARSET utf8 DEFAULT NULL;
  DECLARE line BIGINT(20) UNSIGNED DEFAULT NULL;

  -- a missing row leaves the variable as it was
  DECLARE CONTINUE HANDLER FOR NOT FOUND BEGIN END;

  SET checked = sf_SliceCheck(who, thing, knife, kit, thing_kind);

  SELECT l.character_id, l.outcome, l.percentage INTO by_whom, was, was_percentage FROM slice_log l WHERE l.thing_id = thing;
  IF by_whom IS NOT NULL THEN
    RETURN IF(by_whom = who AND was = outcome AND was_percentage = percentage, 1, -2);
  ELSEIF checked < 0 THEN
    RETURN checked;
  ELSEIF checked <> knife_uses THEN
    RETURN -5;
  END IF;

  SELECT i.item_type INTO thing_type FROM items i WHERE i.id = thing;
  -- attribute 23: counter_uses_remaining
  SELECT v.id, CAST(v.value AS SIGNED) INTO charges_line, charges FROM item_attributes v WHERE v.item_id = knife AND v.attribute_id = 23 LIMIT 1;

  SELECT COUNT(*) INTO known FROM JSON_TABLE(changes, '$[*]' COLUMNS (name VARCHAR(255) PATH '$.name')) c
    INNER JOIN attributes a ON (a.name = CONVERT(c.name USING utf8) COLLATE utf8_general_ci);
  IF known <> JSON_LENGTH(changes) OR NOT EXISTS (SELECT 1 FROM attributes a WHERE a.name = 'slice') THEN
    RETURN -7;
  END IF;

  INSERT INTO slice_log (thing_id, character_id, thing_kind, item_type, outcome, percentage) VALUES (thing, who, thing_kind, thing_type, outcome, percentage);

  SELECT IFNULL(MAX(v.`order`), 0) INTO last_place FROM item_attributes v WHERE v.item_id = thing;
  WHILE place < known DO
    SET line = NULL;
    SELECT a.id, JSON_VALUE(changes, CONCAT('$[', place, '].value')) INTO changed_id, changed_value FROM attributes a
      WHERE a.name = CONVERT(JSON_VALUE(changes, CONCAT('$[', place, '].name')) USING utf8) COLLATE utf8_general_ci;
    SELECT v.id INTO line FROM item_attributes v WHERE v.item_id = thing AND v.attribute_id = changed_id LIMIT 1;
    IF line IS NOT NULL THEN
      UPDATE item_attributes v SET v.value = changed_value WHERE v.id = line;
    ELSE
      SET last_place = last_place + 1;
      INSERT INTO item_attributes (item_id, attribute_id, value, `order`) VALUES (thing, changed_id, changed_value, last_place);
    END IF;
    SET place = place + 1;
  END WHILE;
  INSERT INTO item_attributes (item_id, attribute_id, value, `order`)
    SELECT thing, a.id, IF(outcome = 'failed', outcome, CONCAT(outcome, ' ', percentage)), 0 FROM attributes a WHERE a.name = 'slice';

  IF outcome <> 'failed' THEN
    SET line = NULL;
    SELECT v.id INTO line FROM item_attributes v INNER JOIN attributes a ON (a.id = v.attribute_id) WHERE v.item_id = thing AND a.name = 'insured' LIMIT 1;
    UPDATE item_attributes v SET v.value = '0' WHERE v.id = line;
  END IF;

  -- Last: it locks the places beside the lines it deletes.
  IF charges = 1 THEN
    DELETE FROM items WHERE id = knife;
  ELSE
    UPDATE item_attributes v SET v.value = charges - 1 WHERE v.id = charges_line;
  END IF;
  IF thing_kind IN ('weapon', 'armor') THEN
    DELETE FROM items WHERE id = kit;
  END IF;

  RETURN 1;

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
