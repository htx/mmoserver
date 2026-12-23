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

use swganh;

--
-- Definition of function `sf_DiscardResource`
--

DROP FUNCTION IF EXISTS `swganh`.`sf_DiscardResource`;

DELIMITER $$

/*!50003 SET @TEMP_SQL_MODE=@@SQL_MODE, SQL_MODE='STRICT_TRANS_TABLES,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ $$
CREATE FUNCTION `sf_DiscardResource`(structure_id BIGINT(20), resource_id BIGINT(20), amount INT UNSIGNED) RETURNS int(11) SQL SECURITY INVOKER
BEGIN

--
-- Takes units of a resource out of a harvester's hopper, for a player or to
-- throw them away. What was asked for is only what the client says.
--
-- Returns 0 done, 1 there isn't as much of it, or none was asked for: nothing
-- has changed, and nobody may be given anything.
--

  DECLARE digging BIGINT(20) DEFAULT NULL;
  DECLARE held DOUBLE DEFAULT NULL;

  -- a missing row leaves the variable as it was
  DECLARE CONTINUE HANDLER FOR NOT FOUND BEGIN END;

--
-- Locked, in the order sf_HarvestResource does it: somebody else can take
-- something out at the same moment, and the harvest goes on.
--

  SELECT h.ResourceID INTO digging FROM harvesters h WHERE h.ID = structure_id FOR UPDATE;
  SELECT hr.quantity INTO held FROM harvester_resources hr
    WHERE hr.ID = structure_id AND hr.resourceID = resource_id FOR UPDATE;

  IF held IS NULL OR amount IS NULL OR amount < 1 OR held < amount THEN
    RETURN 1;
  END IF;

--
-- the resource it digs for keeps its place in the hopper
--

  IF held = amount AND NOT (digging <=> resource_id) THEN
    DELETE FROM harvester_resources WHERE ID = structure_id AND resourceID = resource_id;
  ELSE
    UPDATE harvester_resources SET quantity = quantity - amount WHERE ID = structure_id AND resourceID = resource_id;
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