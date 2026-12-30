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
-- Definition of procedure `sp_VendorSettle`
--

DROP PROCEDURE IF EXISTS `sp_VendorSettle`;

DELIMITER $$

CREATE PROCEDURE `sp_VendorSettle`(IN vendor BIGINT(20) UNSIGNED, IN clock BIGINT) SQL SECURITY INVOKER
BEGIN

--
-- Charges a vendor for the whole hours that have gone by since it was charged last. Only
-- called by the other sf_Vendor functions, which have locked it and the account.
--
-- What the pool has pays hour by hour; each hour it can't takes vendor_condition_loss_hour
-- off the condition, down to 0. What is left in the pool for less than an hour stays.
-- Charged credits go to the galaxy's account 22.
--

  DECLARE keeper BIGINT(20) UNSIGNED DEFAULT NULL;
  DECLARE until_when BIGINT DEFAULT NULL;
  DECLARE credits_left BIGINT DEFAULT 0;
  DECLARE rate INT DEFAULT 0;
  DECLARE hours BIGINT DEFAULT 0;
  DECLARE paid BIGINT DEFAULT 0;
  DECLARE loss BIGINT DEFAULT 0;

  -- a missing row leaves the variable as it was
  DECLARE CONTINUE HANDLER FOR NOT FOUND BEGIN END;

  SELECT v.owner_id, v.charged_until, v.pool INTO keeper, until_when, credits_left FROM vendors v WHERE v.id = vendor AND v.state = 2;
  SET hours = IF(until_when IS NULL, 0, GREATEST(0, (clock - until_when) DIV 3600));

  IF hours > 0 THEN
    SET rate = sf_VendorFee(vendor);
    SET paid = IF(rate > 0, LEAST(hours, credits_left DIV rate), hours);
    SELECT s.value INTO loss FROM trade_settings s WHERE s.name = 'vendor_condition_loss_hour';
    UPDATE vendors v SET v.charged_until = until_when + hours * 3600, v.pool = credits_left - paid * rate,
        v.vendor_condition = GREATEST(0, CAST(v.vendor_condition AS SIGNED) - (hours - paid) * loss)
      WHERE v.id = vendor;
    -- "150 xp per hour that you get for just having a vendor" (guide), whether he is there or not
    INSERT INTO character_experience_due (character_id, xp_id, amount) SELECT keeper, 33, hours * x.value FROM trade_settings x WHERE x.name = 'vendor_xp_hour' AND x.value > 0;
    IF paid * rate > 0 THEN
      UPDATE galaxy_account g SET g.account_credits = g.account_credits + paid * rate WHERE g.galaxy_id = 2 AND g.account_type = 22;
    END IF;
  END IF;

END $$

DELIMITER ;
/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
