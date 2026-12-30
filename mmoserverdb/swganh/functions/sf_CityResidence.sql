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
-- Definition of function `sf_CityResidence`
--

DROP FUNCTION IF EXISTS `sf_CityResidence`;

DELIMITER $$

-- He declares a structure his residence. 1: done; 0: it isn't his; -1: not yet, he has changed it too lately; -2: it is already.
CREATE FUNCTION `sf_CityResidence`(who BIGINT(20) UNSIGNED, structure BIGINT(20) UNSIGNED, clock BIGINT(20), at_once TINYINT) RETURNS BIGINT(20) SQL SECURITY INVOKER
BEGIN
  DECLARE has BIGINT UNSIGNED DEFAULT NULL;
  DECLARE since BIGINT DEFAULT 0;
  DECLARE CONTINUE HANDLER FOR NOT FOUND BEGIN END;
  IF NOT EXISTS (SELECT 1 FROM structures s INNER JOIN houses h ON (h.id = s.ID) WHERE s.ID = structure AND s.owner = who) THEN
    RETURN 0;
  END IF;
  -- one in a house that is gone or somebody else's by now counts for nothing
  SELECT r.structure_id, r.declared INTO has, since FROM character_residences r INNER JOIN structures s ON (s.ID = r.structure_id) WHERE r.character_id = who FOR UPDATE;
  IF has = structure THEN
    RETURN -2;
  ELSEIF has IS NOT NULL AND at_once = 0 AND since + (SELECT s.value FROM city_settings s WHERE s.name = 'residence_seconds') > clock THEN
    RETURN -1;
  END IF;
  INSERT INTO character_residences (character_id, structure_id, planet_id, x, y, z, declared)
    SELECT who, s.ID, s.zone, s.x, s.y, s.z, clock FROM structures s WHERE s.ID = structure
    ON DUPLICATE KEY UPDATE structure_id = VALUES(structure_id), planet_id = VALUES(planet_id), x = VALUES(x), y = VALUES(y), z = VALUES(z), declared = VALUES(declared);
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
