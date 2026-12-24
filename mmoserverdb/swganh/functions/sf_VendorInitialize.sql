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
-- Definition of function `sf_VendorInitialize`
--

DROP FUNCTION IF EXISTS `sf_VendorInitialize`;

DELIMITER $$

/*!50003 SET @TEMP_SQL_MODE=@@SQL_MODE, SQL_MODE='STRICT_TRANS_TABLES,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ $$
CREATE FUNCTION `sf_VendorInitialize`(vendor BIGINT(20) UNSIGNED, who BIGINT(20) UNSIGNED, inOX FLOAT, inOY FLOAT, inOZ FLOAT, inOW FLOAT, inX FLOAT, inY FLOAT, inZ FLOAT, worldX FLOAT, worldZ FLOAT) RETURNS bigint(20) SQL SECURITY INVOKER
BEGIN

--
-- Starts a vendor where it stands: from now on it stays there, and its times begin.
--
-- Returns 1, also if it was done before, or, with nothing changed,
--  -1 no such vendor    -2 somebody else's    -4 it stands in no house
--

  DECLARE keeper BIGINT(20) UNSIGNED DEFAULT NULL;
  DECLARE now_state INT DEFAULT NULL;
  DECLARE cell BIGINT(20) UNSIGNED DEFAULT NULL;
  DECLARE holder BIGINT(20) UNSIGNED DEFAULT NULL;
  DECLARE clock BIGINT DEFAULT NULL;
  DECLARE whole INT DEFAULT 0;
  DECLARE bazaar BIGINT(20) UNSIGNED DEFAULT 0;

  -- a missing row leaves the variable as it was
  DECLARE CONTINUE HANDLER FOR NOT FOUND BEGIN END;

  SELECT v.owner_id, v.state, v.cell_id INTO keeper, now_state, cell FROM vendors v WHERE v.id = vendor FOR UPDATE;
  IF keeper IS NULL OR now_state = 3 THEN
    RETURN -1;
  ELSEIF keeper <> who THEN
    RETURN -2;
  ELSEIF now_state = 2 THEN
    RETURN 1;
  END IF;

  SELECT i.parent_id INTO holder FROM items i WHERE i.id = vendor FOR UPDATE;
  IF now_state <> 1 OR NOT (holder <=> cell) THEN
    RETURN -4;
  END IF;

  SELECT g.global_Tick_Count DIV 1000 INTO clock FROM galaxy g WHERE g.galaxy_id = 2;
  SELECT s.value INTO whole FROM trade_settings s WHERE s.name = 'vendor_condition';
  UPDATE items i SET i.oX = inOX, i.oY = inOY, i.oZ = inOZ, i.oW = inOW, i.x = inX, i.y = inY, i.z = inZ WHERE i.id = vendor;
  UPDATE vendors v SET v.state = 2, v.x = worldX, v.z = worldZ, v.initialized_at = clock, v.charged_until = clock, v.empty_since = clock, v.warned = 0, v.vendor_condition = whole
    WHERE v.id = vendor;

  -- its city, for the lists
  SELECT sf_NearestBazaar(v.planet_id, worldX, worldZ) INTO bazaar FROM vendors v WHERE v.id = vendor;
  UPDATE vendors v INNER JOIN commerce_bazaar b ON (b.bazaar_id = bazaar)
     SET v.region_id = b.region_id, v.region = SUBSTRING_INDEX(SUBSTRING_INDEX(b.bazaar_string, '.', 2), '.', -1) WHERE v.id = vendor;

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
