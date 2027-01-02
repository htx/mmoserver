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
-- Definition of function `sf_TreasureDug`
--

DROP FUNCTION IF EXISTS `sf_TreasureDug`;

DELIMITER $$

/*!50003 SET @TEMP_SQL_MODE=@@SQL_MODE, SQL_MODE='STRICT_TRANS_TABLES,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ $$
CREATE FUNCTION `sf_TreasureDug`(map BIGINT(20) UNSIGNED, sharers TEXT CHARSET utf8, each_one INT(11)) RETURNS int(11) SQL SECURITY INVOKER
BEGIN

--
-- A treasure is dug out (docs/DISKS.md): its map is used up, wherever that is, and each of the
-- sharers, [8589934593, ...], has so many credits more. Once, however often it is asked for.
--
-- Returns 1, or 0 with nothing changed: there is no such map (any more), or somebody can't carry it.
--

  DECLARE known BIGINT(20) UNSIGNED DEFAULT NULL;
  DECLARE can INT DEFAULT 0;

  -- a missing row leaves the variable as it was
  DECLARE CONTINUE HANDLER FOR NOT FOUND BEGIN END;

  SELECT m.item_id INTO known FROM treasure_maps m WHERE m.item_id = map FOR UPDATE;
  SELECT COUNT(*) INTO can FROM inventories i INNER JOIN JSON_TABLE(sharers, '$[*]' COLUMNS (id BIGINT UNSIGNED PATH '$')) s ON (i.id = s.id + 1) WHERE i.credits + each_one <= 2147483647;
  IF known IS NULL OR can = 0 OR can <> JSON_LENGTH(sharers) OR each_one < 0 THEN
    RETURN 0;
  END IF;

  DELETE FROM treasure_maps WHERE item_id = map;
  DELETE FROM item_attributes WHERE item_id = map;
  DELETE FROM items WHERE id = map;
  UPDATE inventories i INNER JOIN JSON_TABLE(sharers, '$[*]' COLUMNS (id BIGINT UNSIGNED PATH '$')) s ON (i.id = s.id + 1) SET i.credits = i.credits + each_one;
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
