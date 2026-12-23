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
-- Definition of function `sf_HarvesterUsePower`
--

DROP FUNCTION IF EXISTS `sf_HarvesterUsePower`;

DELIMITER $$

/*!50003 SET @TEMP_SQL_MODE=@@SQL_MODE, SQL_MODE='STRICT_TRANS_TABLES,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ $$
CREATE FUNCTION `sf_HarvesterUsePower`(hID BIGINT(20)) RETURNS int(11) SQL SECURITY INVOKER
BEGIN

--
-- One hour's power for a running harvester or generator (structure_type_data.power_used),
-- from its power pool. The ChatServer runs it every hour.
--
-- Returns 0 paid, or nothing to pay (it needs none, or is switched off),
-- 1 not enough left: it has been stopped just now,
-- 3 it has no power pool, or isn't known: stopped too.
--

  DECLARE pool INTEGER DEFAULT NULL;
  DECLARE hourly INTEGER DEFAULT NULL;
  DECLARE running INTEGER DEFAULT NULL;

  -- a missing row leaves the variable as it was
  DECLARE CONTINUE HANDLER FOR NOT FOUND BEGIN END;

--
-- Locked, and read before anything else: a player can deposit power at the
-- same moment (sf_StructureDepositPower), neither may overwrite the other.
--

  SELECT CAST(sa.value AS SIGNED) INTO pool FROM structure_attributes sa
    WHERE sa.structure_id = hID AND sa.attribute_id = 384 LIMIT 1 FOR UPDATE;

--
-- switched off since the ChatServer made its list
--

  SELECT x.active INTO running FROM harvesters x WHERE x.ID = hID FOR UPDATE;
  IF running = 0 THEN
    RETURN 0;
  END IF;

--
-- generators don't need power
--

  SELECT st.power_used INTO hourly FROM structures s INNER JOIN structure_type_data st ON (s.type = st.type)
    WHERE s.ID = hID;
  IF hourly <= 0 THEN
    RETURN 0;
  END IF;

  IF pool >= hourly THEN
    UPDATE structure_attributes sa SET sa.value = CAST(pool - hourly AS CHAR(128))
      WHERE sa.structure_id = hID AND sa.attribute_id = 384;
    RETURN 0;
  END IF;

  UPDATE harvesters x SET x.active = 0 WHERE x.ID = hID;

  IF pool IS NULL OR hourly IS NULL THEN
    RETURN 3;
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
