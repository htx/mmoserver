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
-- Definition of function `sf_DroidCreate`
--

DROP FUNCTION IF EXISTS `sf_DroidCreate`;

DELIMITER $$

/*!50003 SET @TEMP_SQL_MODE=@@SQL_MODE, SQL_MODE='STRICT_TRANS_TABLES,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ $$
CREATE FUNCTION `sf_DroidCreate`(deed BIGINT(20) UNSIGNED, who BIGINT(20) UNSIGNED, most INT) RETURNS bigint(20) SQL SECURITY INVOKER
BEGIN

--
-- Makes the droid of a deed that lies in his inventory, for his datapad, and takes the deed: both or neither (docs/DROIDS.md).
-- `most`: so many he can have.
--
-- Returns the droid's number, or, with nothing changed,
--  -1 no such deed in his inventory   -2 he has too many
--

  DECLARE model INT DEFAULT NULL;
  DECLARE made BIGINT(20) UNSIGNED;
  DECLARE built TEXT;
  DECLARE body_color, trimming INT DEFAULT NULL;
  DECLARE rating FLOAT;
  DECLARE device BIGINT(20) UNSIGNED;
  DECLARE CONTINUE HANDLER FOR NOT FOUND BEGIN END;

  -- one at a time for each player: the count below holds
  SELECT id INTO made FROM characters WHERE id = who FOR UPDATE;
  SELECT i.item_type INTO model FROM items i INNER JOIN droid_types t ON t.deed = i.item_type WHERE i.id = deed AND i.parent_id = who + 1 FOR UPDATE;
  IF model IS NULL THEN
    RETURN -1;
  END IF;
  IF (SELECT COUNT(*) FROM droids WHERE parent = who + 3) >= most THEN
    RETURN -2;
  END IF;

  SELECT GROUP_CONCAT(a.name, '=', ia.value ORDER BY a.name SEPARATOR ';') INTO built FROM item_attributes ia INNER JOIN attributes a ON a.id = ia.attribute_id
    WHERE ia.item_id = deed AND a.name NOT IN ('original_name', 'volume', 'crafter', 'serial_number', 'condition', 'decayrate', 'mechanism_quality') AND ia.value NOT REGEXP '[;=]';
  -- 511 is how the first colour is written there
  SELECT IF(c.`2` = 511, 0, NULLIF(c.`2`, 0)), IF(c.`1` = 511, 0, NULLIF(c.`1`, 0)) INTO body_color, trimming FROM item_customization c WHERE c.id = deed;

  INSERT INTO droids (parent, type, parts, frame, trim_color) VALUES (who + 3, model, IFNULL(built, ''), body_color, trimming);
  SET made = LAST_INSERT_ID();
  SET device = 4398046511104 + 8 * made;

  -- what it carries its things and data in, by the level of its modules
  SET rating = NULL;
  SELECT ia.value + 0 INTO rating FROM item_attributes ia INNER JOIN attributes a ON a.id = ia.attribute_id WHERE ia.item_id = deed AND a.name = 'storage_module_rating' LIMIT 1;
  IF rating >= 1 THEN
    INSERT INTO items (parent_id, item_family, item_type, privateowner_id, oX, oY, oZ, oW, x, y, z, planet_id, customName)
      VALUES (device, 9, 7300 + LEAST(6, (FLOOR(rating) + 1) DIV 2), 0, 0, 0, 0, 1, 0, 0, 0, 99, '');
  END IF;
  SET rating = NULL;
  SELECT ia.value + 0 INTO rating FROM item_attributes ia INNER JOIN attributes a ON a.id = ia.attribute_id WHERE ia.item_id = deed AND a.name = 'data_module_rating' LIMIT 1;
  IF rating >= 1 THEN
    INSERT INTO items (parent_id, item_family, item_type, privateowner_id, oX, oY, oZ, oW, x, y, z, planet_id, customName)
      VALUES (device, 9, 7310 + LEAST(6, (FLOOR(rating) + 1) DIV 2), 0, 0, 0, 0, 1, 0, 0, 0, 99, '');
  END IF;

  DELETE FROM items WHERE id = deed;
  RETURN made;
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
