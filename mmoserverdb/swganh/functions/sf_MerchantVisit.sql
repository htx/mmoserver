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
-- Definition of function `sf_MerchantVisit`
--

DROP FUNCTION IF EXISTS `sf_MerchantVisit`;

DELIMITER $$

-- Somebody has looked at a merchant's goods or paid his access fee: experience for it, if that one hasn't brought any for ten minutes. 1: he has it.
CREATE FUNCTION `sf_MerchantVisit`(keeper BIGINT(20) UNSIGNED, visitor BIGINT(20) UNSIGNED, clock BIGINT(20), what VARCHAR(16)) RETURNS BIGINT(20) SQL SECURITY INVOKER
BEGIN
  DECLARE amount INT DEFAULT 0;
  DECLARE pause INT DEFAULT 10;
  DECLARE CONTINUE HANDLER FOR NOT FOUND BEGIN END;
  IF keeper = visitor OR NOT EXISTS (SELECT 1 FROM characters c WHERE c.id = keeper AND c.archived = 0) THEN
    RETURN 0;
  END IF;
  SELECT s.value INTO amount FROM trade_settings s WHERE s.name = what;
  SELECT s.value INTO pause FROM trade_settings s WHERE s.name = 'vendor_xp_view_pause_minutes';
  INSERT INTO merchant_visits (owner_id, visitor_id, last_time) VALUES (keeper, visitor, clock) ON DUPLICATE KEY UPDATE last_time = IF(last_time + pause * 60 <= clock, clock, last_time);
  IF ROW_COUNT() = 0 OR amount < 1 THEN
    RETURN 0;
  END IF;
  INSERT INTO character_experience_due (character_id, xp_id, amount) VALUES (keeper, 33, amount);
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
