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
-- Definition of function `sf_VendorPlace`
--

DROP FUNCTION IF EXISTS `sf_VendorPlace`;

DELIMITER $$

/*!50003 SET @TEMP_SQL_MODE=@@SQL_MODE, SQL_MODE='STRICT_TRANS_TABLES,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ $$
CREATE FUNCTION `sf_VendorPlace`(vendor BIGINT(20) UNSIGNED, who BIGINT(20) UNSIGNED, house BIGINT(20) UNSIGNED, cell BIGINT(20) UNSIGNED, inX FLOAT, inY FLOAT, inZ FLOAT) RETURNS bigint(20) SQL SECURITY INVOKER
BEGIN

--
-- Takes a vendor that isn't initialized yet out of its owner's inventory and puts it
-- into a cell of a house. Whether the house is public and he may place one there is for
-- the zone to know, before it asks. house 0 picks it up again.
--
-- Returns 1, also if it is there already, or, with nothing changed,
--  -1 no such vendor            -2 somebody else's
--  -3 initialized: it stays     -4 no such cell in that house
--  -8 the thing is neither in his inventory nor in a house
--

  DECLARE keeper BIGINT(20) UNSIGNED DEFAULT NULL;
  DECLARE now_state INT DEFAULT NULL;
  DECLARE holder BIGINT(20) UNSIGNED DEFAULT NULL;
  DECLARE stands_in BIGINT(20) UNSIGNED DEFAULT NULL;
  DECLARE planet INT DEFAULT NULL;
  DECLARE clock BIGINT DEFAULT NULL;

  -- a missing row leaves the variable as it was
  DECLARE CONTINUE HANDLER FOR NOT FOUND BEGIN END;

  SELECT v.owner_id, v.state INTO keeper, now_state FROM vendors v WHERE v.id = vendor FOR UPDATE;
  IF keeper IS NULL OR now_state = 3 THEN
    RETURN -1;
  ELSEIF keeper <> who THEN
    RETURN -2;
  ELSEIF now_state <> 0 AND now_state <> 1 THEN
    RETURN -3;
  END IF;

  SELECT i.parent_id INTO holder FROM items i WHERE i.id = vendor FOR UPDATE;
  SELECT c.parent_id INTO stands_in FROM structure_cells c WHERE c.id = holder;
  IF holder IS NULL OR (holder <> who + 1 AND stands_in IS NULL) THEN
    RETURN -8;
  END IF;

  IF house = 0 THEN
    UPDATE items i SET i.parent_id = who + 1, i.x = 0, i.y = 0, i.z = 0 WHERE i.id = vendor;
    UPDATE vendors v SET v.state = 0, v.structure_id = 0, v.cell_id = 0, v.planet_id = 0, v.x = 0, v.z = 0, v.empty_since = NULL, v.warned = 0 WHERE v.id = vendor;
    RETURN 1;
  END IF;

  SELECT s.zone INTO planet FROM structure_cells c INNER JOIN structures s ON (s.ID = c.parent_id) WHERE c.id = cell AND s.ID = house;
  IF planet IS NULL THEN
    RETURN -4;
  END IF;

  SELECT g.global_Tick_Count DIV 1000 INTO clock FROM galaxy g WHERE g.galaxy_id = 2;
  UPDATE items i SET i.parent_id = cell, i.x = inX, i.y = inY, i.z = inZ WHERE i.id = vendor;
  UPDATE vendors v SET v.state = 1, v.structure_id = house, v.cell_id = cell, v.planet_id = planet, v.empty_since = IFNULL(v.empty_since, clock) WHERE v.id = vendor;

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
