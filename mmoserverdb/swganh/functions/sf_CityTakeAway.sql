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
-- Definition of function `sf_CityTakeAway`
--

DROP FUNCTION IF EXISTS `sf_CityTakeAway`;

DELIMITER $$

-- It is gone from the city: a decoration into somebody's inventory, or with everything (back_to = 0). 1: done.
CREATE FUNCTION `sf_CityTakeAway`(line BIGINT(20) UNSIGNED, back_to BIGINT(20) UNSIGNED) RETURNS BIGINT(20) SQL SECURITY INVOKER
BEGIN
  DECLARE thing_id BIGINT UNSIGNED DEFAULT NULL;
  DECLARE sort INT DEFAULT NULL;
  DECLARE CONTINUE HANDLER FOR NOT FOUND BEGIN END;
  SELECT o.object_id, t.kind INTO thing_id, sort FROM city_objects o INNER JOIN city_things t ON (t.id = o.thing) WHERE o.id = line;
  IF thing_id IS NULL THEN
    RETURN 0;
  END IF;
  DELETE FROM city_objects WHERE id = line;
  IF sort = 1 THEN
    DELETE FROM terminals WHERE id = thing_id AND planet_id = 99;
  ELSEIF sort = 2 THEN
    DELETE FROM persistent_npcs WHERE id = thing_id AND planet_id = 99;
  ELSEIF back_to > 0 THEN
    UPDATE items i SET i.parent_id = back_to + 1 WHERE i.id = thing_id;
  ELSE
    DELETE FROM items WHERE id = thing_id;
  END IF;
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
