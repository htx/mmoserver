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
-- Definition of function `sf_VendorRemove`
--

DROP FUNCTION IF EXISTS `sf_VendorRemove`;

DELIMITER $$

/*!50003 SET @TEMP_SQL_MODE=@@SQL_MODE, SQL_MODE='STRICT_TRANS_TABLES,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ $$
CREATE FUNCTION `sf_VendorRemove`(vendor BIGINT(20) UNSIGNED, who BIGINT(20) UNSIGNED, goods_wait INT(11)) RETURNS bigint(20) SQL SECURITY INVOKER
BEGIN

--
-- Removes a vendor: its owner does it, or the owner of the house it stands in. The thing
-- goes, its line stays (state 3). What becomes of the goods is in sf_VendorClose: they
-- are destroyed if its owner does it, unless he is banned from the house and couldn't have
-- taken them out, or was when he was asked: then he was told that they will wait for him
-- (goods_wait 1), and so they do.
--
-- Returns 1 or, if the goods went to the bazaar, 2; 1 also if it was done before. Or, with
-- nothing changed,
--  -1 no such vendor    -2 neither his vendor nor in his house
--

  DECLARE keeper BIGINT(20) UNSIGNED DEFAULT NULL;
  DECLARE now_state INT DEFAULT NULL;
  DECLARE house BIGINT(20) UNSIGNED DEFAULT 0;
  DECLARE landlord BIGINT(20) UNSIGNED DEFAULT NULL;
  DECLARE how INT DEFAULT 0;
  DECLARE done BIGINT DEFAULT NULL;

  -- a missing row leaves the variable as it was
  DECLARE CONTINUE HANDLER FOR NOT FOUND BEGIN END;

  CALL sp_VendorLock(vendor);
  SELECT v.owner_id, v.state, v.structure_id INTO keeper, now_state, house FROM vendors v WHERE v.id = vendor;
  IF keeper IS NULL THEN
    RETURN -1;
  END IF;

  SELECT s.owner INTO landlord FROM structures s WHERE s.ID = house AND house > 0;
  IF keeper <> who AND NOT (landlord <=> who) THEN
    RETURN -2;
  ELSEIF now_state = 3 THEN
    RETURN 1;
  END IF;

  IF keeper <> who OR goods_wait = 1 OR EXISTS (SELECT 1 FROM structure_admin_data a WHERE a.StructureID = house AND a.PlayerID = who AND a.AdminType = 'BAN') THEN
    SET how = 1;
  END IF;
  SELECT sf_VendorClose(vendor, who, how) INTO done;

  RETURN done + how;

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
