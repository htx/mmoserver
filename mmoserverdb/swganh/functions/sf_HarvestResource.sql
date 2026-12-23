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
-- Definition of function `sf_HarvestResource`
--

DROP FUNCTION IF EXISTS `sf_HarvestResource`;

DELIMITER $$

/*!50003 SET @TEMP_SQL_MODE=@@SQL_MODE, SQL_MODE='STRICT_TRANS_TABLES,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ $$
CREATE FUNCTION `sf_HarvestResource`(hID BIGINT(20)) RETURNS int(11) SQL SECURITY INVOKER
BEGIN

--
-- One minute's harvest: harvesters.rate is units per minute (swganh wiki,
-- "Harvester Operation", oldid 54941: output per minute = extraction rate *
-- density). The ChatServer runs it every 60 seconds for what is running.
--
-- Returns 0 harvested, 1 the hopper is full, 2 the resource isn't available
-- any more, 3 there is no such resource, or no hopper. It stops for all but 0.
--

  DECLARE perMinute DOUBLE DEFAULT NULL;
  DECLARE resID BIGINT(20) DEFAULT NULL;
  DECLARE available INTEGER DEFAULT NULL;
  DECLARE capacity DOUBLE DEFAULT NULL;
  DECLARE held DOUBLE DEFAULT 0;
  DECLARE room DOUBLE DEFAULT 0;

  -- a missing row leaves the variable as it was
  DECLARE CONTINUE HANDLER FOR NOT FOUND BEGIN END;

--
-- get the extraction rate and the relevant resource ID
--

  SELECT h.rate, h.ResourceID INTO perMinute, resID FROM harvesters h WHERE h.ID = hID FOR UPDATE;

--
-- less than one unit of another resource is of no use to anybody, only whole
-- ones can be taken out
--

  DELETE FROM harvester_resources WHERE ID = hID AND quantity < 1.0 AND resourceID != resID;

--
-- what is in the hopper, locked: a player can take something out just now
--

  SELECT COALESCE(SUM(hr.quantity), 0) INTO held FROM harvester_resources hr WHERE hr.ID = hID FOR UPDATE;

--
-- check whether our resource is still available
--

  SELECT r.active INTO available FROM resources r WHERE r.id = resID;
  SELECT FLOOR(CAST(sa.value AS DECIMAL(20,4))) INTO capacity FROM structure_attributes sa
    WHERE sa.structure_id = hID AND sa.attribute_id = 381 LIMIT 1;

  IF perMinute IS NULL OR available IS NULL OR available = 0 OR capacity IS NULL THEN
    UPDATE harvesters h SET h.ResourceID = 0, h.active = 0 WHERE h.ID = hID;
    IF available = 0 THEN
      RETURN 2;
    END IF;
    RETURN 3;
  END IF;

--
-- no more than there is room for
--

  SET room = GREATEST(capacity - held, 0);

  INSERT INTO harvester_resources (ID, resourceID, quantity, `update`) VALUES (hID, resID, LEAST(perMinute, room), 0)
    ON DUPLICATE KEY UPDATE quantity = quantity + LEAST(perMinute, room);

--
-- turn the harvester off when that filled the hopper
--

  IF perMinute >= room THEN
    UPDATE harvesters h SET h.active = 0 WHERE h.ID = hID;
    RETURN 1;
  END IF;

  RETURN 0;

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
