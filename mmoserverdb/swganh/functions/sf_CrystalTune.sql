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
-- Definition of function `sf_CrystalTune`
--

DROP FUNCTION IF EXISTS `sf_CrystalTune`;

DELIMITER $$

CREATE FUNCTION `sf_CrystalTune`(crystal BIGINT(20) UNSIGNED, who BIGINT(20) UNSIGNED, who_name VARCHAR(64) CHARSET utf8 COLLATE utf8_general_ci, vals TEXT CHARSET utf8 COLLATE utf8_general_ci) RETURNS tinyint(1) SQL SECURITY INVOKER
BEGIN

--
-- Tunes a crystal in somebody's inventory to him, with what it turns out to be: vals is "name value name value ...". 1: it is his now, 0: it
-- isn't there or is somebody's already, and nothing has changed.
--

  DECLARE rest TEXT CHARSET utf8 COLLATE utf8_general_ci DEFAULT TRIM(vals);
  DECLARE line VARCHAR(64) CHARSET utf8 COLLATE utf8_general_ci;
  DECLARE worth VARCHAR(64) CHARSET utf8 COLLATE utf8_general_ci;

  UPDATE item_attributes v INNER JOIN attributes a ON (a.id = v.attribute_id AND a.name = 'crystal_owner_id') INNER JOIN items i ON (i.id = v.item_id AND i.parent_id = who + 1)
     SET v.value = who WHERE v.item_id = crystal AND v.value IN ('', '0');
  IF ROW_COUNT() < 1 THEN
    RETURN 0;
  END IF;
  UPDATE item_attributes v INNER JOIN attributes a ON (a.id = v.attribute_id AND a.name = 'crystal_owner') SET v.value = who_name WHERE v.item_id = crystal;
  WHILE rest <> '' DO
    SET line = SUBSTRING_INDEX(rest, ' ', 1);
    SET worth = SUBSTRING_INDEX(SUBSTRING_INDEX(rest, ' ', 2), ' ', -1);
    SET rest = TRIM(SUBSTRING(rest, CHAR_LENGTH(line) + CHAR_LENGTH(worth) + 3));
    DELETE v FROM item_attributes v INNER JOIN attributes a ON (a.id = v.attribute_id AND a.name = line) WHERE v.item_id = crystal;
    INSERT INTO item_attributes (item_id, attribute_id, value, `order`) SELECT crystal, a.id, worth, 8 FROM attributes a WHERE a.name = line;
  END WHILE;

  RETURN 1;

END $$

DELIMITER ;
/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
