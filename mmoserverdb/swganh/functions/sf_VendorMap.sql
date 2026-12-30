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
-- Definition of function `sf_VendorMap`
--

DROP FUNCTION IF EXISTS `sf_VendorMap`;

DELIMITER $$

-- On the planetary map in one of its categories, or off it (0). 1: done; -1 no such vendor, -2 not his, -3 not yet again (once a day), -4 no such category or not learned.
CREATE FUNCTION `sf_VendorMap`(vendor BIGINT(20) UNSIGNED, who BIGINT(20) UNSIGNED, which INT(11), clock BIGINT(20)) RETURNS BIGINT(20) SQL SECURITY INVOKER
BEGIN
  DECLARE keeper BIGINT UNSIGNED DEFAULT NULL;
  DECLARE last_time BIGINT DEFAULT NULL;
  DECLARE now INT DEFAULT 0;
  DECLARE hours BIGINT DEFAULT NULL;
  DECLARE CONTINUE HANDLER FOR NOT FOUND BEGIN END;
  -- the hours until now are paid at the old rate
  CALL sp_VendorLock(vendor);
  SELECT v.owner_id, v.registered_at, v.map_category INTO keeper, last_time, now FROM vendors v WHERE v.id = vendor AND v.state = 2;
  IF keeper IS NULL THEN
    RETURN -1;
  ELSEIF keeper <> who THEN
    RETURN -2;
  ELSEIF which > 0 AND (NOT EXISTS (SELECT 1 FROM vendor_map_categories m WHERE m.category = which) OR NOT EXISTS (SELECT 1 FROM character_skills c INNER JOIN skills k ON (k.skill_id = c.skill_id)
      WHERE c.character_id = who AND k.skill_name = 'crafting_merchant_advertising_03')) THEN
    RETURN -4;
  ELSEIF which > 0 AND last_time + (SELECT s.value FROM trade_settings s WHERE s.name = 'vendor_map_again_seconds') > clock THEN
    RETURN -3;
  END IF;
  SELECT g.global_Tick_Count DIV 1000 INTO hours FROM galaxy g WHERE g.galaxy_id = 2;
  CALL sp_VendorSettle(vendor, hours);
  UPDATE vendors v SET v.map_category = which, v.registered_at = IF(which > 0, clock, v.registered_at) WHERE v.id = vendor;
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
