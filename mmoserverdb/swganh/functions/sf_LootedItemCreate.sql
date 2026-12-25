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
-- Definition of function `sf_LootedItemCreate`
--

DROP FUNCTION IF EXISTS `sf_LootedItemCreate`;

DELIMITER $$

/*!50003 SET @TEMP_SQL_MODE=@@SQL_MODE, SQL_MODE='STRICT_TRANS_TABLES,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ $$
CREATE FUNCTION `sf_LootedItemCreate`(family_id INT(11), type_id INT(11), parent_id BIGINT(20) UNSIGNED, own_name CHAR(255) CHARSET utf8, whole INT(11) UNSIGNED, worn INT(11) UNSIGNED, quality CHAR(16) CHARSET utf8, changes TEXT CHARSET utf8) RETURNS bigint(20) SQL SECURITY INVOKER
BEGIN

--
-- Makes what somebody has taken from a corpse: a thing of the kind with the standard values,
-- then what was rolled on this one (KNOWN_ISSUES #164). All of it or nothing: a function is part
-- of its caller's transaction, so there is never a thing with half of its values.
--
-- own_name: empty for the name of its kind. whole, worn: its condition; whole 0: as its kind.
-- quality: empty, or the internal attribute `loot_quality`. changes: the visible attributes that
-- are different or new, as [{"name": "...", "value": "..."}]; new ones follow the others in this
-- order. It is marked as `looted`, for the junk dealers.
--
-- Returns its id or, with nothing made,
-- -1 no such kind                          -7 an attribute the server doesn't know
--

  DECLARE thing BIGINT(20) DEFAULT NULL;
  DECLARE known INT DEFAULT 0;
  DECLARE place INT DEFAULT 0;
  DECLARE last_place INT DEFAULT 0;
  DECLARE changed_id INT DEFAULT NULL;
  DECLARE changed_value CHAR(255) CHARSET utf8 DEFAULT NULL;
  DECLARE line BIGINT(20) UNSIGNED DEFAULT NULL;

  -- a missing row leaves the variable as it was
  DECLARE CONTINUE HANDLER FOR NOT FOUND BEGIN END;

  IF NOT EXISTS (SELECT 1 FROM item_family_attribute_defaults d WHERE d.family_id = family_id AND d.item_type_id = type_id) THEN
    RETURN -1;
  END IF;
  SELECT COUNT(DISTINCT a.id) INTO known FROM JSON_TABLE(changes, '$[*]' COLUMNS (name VARCHAR(255) PATH '$.name')) c
    INNER JOIN attributes a ON (a.name = CONVERT(c.name USING utf8) COLLATE utf8_general_ci AND a.internal = 0);
  IF known <> JSON_LENGTH(changes) THEN
    RETURN -7;
  END IF;

  SET thing = sf_DefaultItemCreate(family_id, type_id, parent_id, 0, 99, 0, 0, 0, own_name);
  IF whole > 0 THEN
    UPDATE items i SET i.maxCondition = whole, i.damage = LEAST(worn, whole) WHERE i.id = thing;
  END IF;

  -- One line after the other: an INSERT ... SELECT would keep the table's counter to itself until all of this is
  -- done, and things made at the same moment would wait for each other.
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

  SET changed_id = NULL;
  SELECT a.id INTO changed_id FROM attributes a WHERE a.name = 'looted';
  IF changed_id IS NOT NULL THEN
    INSERT INTO item_attributes (item_id, attribute_id, value, `order`) VALUES (thing, changed_id, '1', 0);
  END IF;
  IF quality <> '' THEN
    SELECT a.id INTO changed_id FROM attributes a WHERE a.name = 'loot_quality';
    INSERT INTO item_attributes (item_id, attribute_id, value, `order`) VALUES (thing, changed_id, quality, 0);
  END IF;

  RETURN thing;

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
