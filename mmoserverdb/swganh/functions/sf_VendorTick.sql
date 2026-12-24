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
-- Definition of function `sf_VendorTick`
--

DROP FUNCTION IF EXISTS `sf_VendorTick`;

DELIMITER $$

/*!50003 SET @TEMP_SQL_MODE=@@SQL_MODE, SQL_MODE='STRICT_TRANS_TABLES,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ $$
CREATE FUNCTION `sf_VendorTick`(vendor BIGINT(20) UNSIGNED) RETURNS bigint(20) SQL SECURITY INVOKER
BEGIN

--
-- What time does to one vendor: the hours are charged, and one that has had nothing for
-- sale for vendor_empty_warning_days brings its owner a mail, after
-- vendor_empty_delete_days it is removed with what is in its stockroom (sf_VendorClose).
-- So is one that was never initialized. The ChatServer asks for those of which something
-- is due (sp_VendorsDue), every minute; it does no harm to ask more often.
--
-- Returns 0 nothing but hours, 1 warned, 2 removed.
--

  DECLARE now_state INT DEFAULT NULL;
  DECLARE since BIGINT DEFAULT NULL;
  DECLARE told INT DEFAULT 0;
  DECLARE for_sale INT DEFAULT 0;
  DECLARE clock BIGINT DEFAULT NULL;
  DECLARE warn_after BIGINT DEFAULT NULL;
  DECLARE remove_after BIGINT DEFAULT NULL;
  DECLARE line BIGINT DEFAULT NULL;

  -- a missing row leaves the variable as it was
  DECLARE CONTINUE HANDLER FOR NOT FOUND BEGIN END;

  -- What somebody is just putting up is there then: it isn't empty.
  CALL sp_VendorLock(vendor);
  SELECT COUNT(*) INTO for_sale FROM commerce_auction a WHERE a.bazaar_id = vendor AND a.type = 1;
  SELECT v.state, v.empty_since, v.warned INTO now_state, since, told FROM vendors v WHERE v.id = vendor;
  IF now_state IS NULL OR now_state NOT IN (1, 2) THEN
    RETURN 0;
  END IF;

  SELECT g.global_Tick_Count DIV 1000 INTO clock FROM galaxy g WHERE g.galaxy_id = 2;
  CALL sp_VendorSettle(vendor, clock);

  IF for_sale > 0 THEN
    UPDATE vendors v SET v.empty_since = NULL, v.warned = 0 WHERE v.id = vendor AND v.empty_since IS NOT NULL;
    RETURN 0;
  ELSEIF since IS NULL THEN
    UPDATE vendors v SET v.empty_since = clock, v.warned = 0 WHERE v.id = vendor;
    RETURN 0;
  END IF;

  SELECT s.value * 86400 INTO warn_after FROM trade_settings s WHERE s.name = 'vendor_empty_warning_days';
  SELECT s.value * 86400 INTO remove_after FROM trade_settings s WHERE s.name = 'vendor_empty_delete_days';

  -- Nobody loses one without the mail, and the days between, whatever the clock did.
  IF told = 0 AND since + warn_after <= clock THEN
    UPDATE vendors v SET v.warned = 1, v.empty_since = GREATEST(since, clock - warn_after) WHERE v.id = vendor;
    SELECT sf_VendorLog('vendor_warning', vendor, 0, 0, (remove_after - warn_after) DIV 86400, 0, 1) INTO line;
    RETURN 1;
  ELSEIF told = 1 AND since + remove_after <= clock THEN
    SELECT sf_VendorClose(vendor, 0, 2) INTO line;
    RETURN 2;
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
