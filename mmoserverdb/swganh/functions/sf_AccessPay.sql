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
-- Definition of function `sf_AccessPay`
--

DROP FUNCTION IF EXISTS `sf_AccessPay`;

DELIMITER $$

-- Somebody pays the access fee of a house, from his cash and his bank; its owner has it in his bank at once. Until when he may stay (seconds since 1970); 0 there is no fee (any
-- more) or another one than he has seen, -1 not enough credits.
CREATE FUNCTION `sf_AccessPay`(structure BIGINT(20) UNSIGNED, who BIGINT(20) UNSIGNED, seen INT(11), from_cash INT(11), clock BIGINT(20)) RETURNS BIGINT(20) SQL SECURITY INVOKER
BEGIN
  DECLARE keeper BIGINT UNSIGNED DEFAULT NULL;
  DECLARE price INT DEFAULT NULL;
  DECLARE span INT DEFAULT 0;
  DECLARE cash BIGINT DEFAULT NULL;
  DECLARE bank BIGINT DEFAULT NULL;
  DECLARE paid BIGINT DEFAULT 0;
  DECLARE CONTINUE HANDLER FOR NOT FOUND BEGIN END;
  SELECT i.credits INTO cash FROM inventories i WHERE i.id = who + 1 FOR UPDATE;
  SELECT b.credits INTO bank FROM banks b WHERE b.id = who + 4 FOR UPDATE;
  SELECT s.owner, f.fee, f.minutes INTO keeper, price, span FROM structure_fees f INNER JOIN structures s ON (s.ID = f.structure_id) WHERE f.structure_id = structure;
  IF price IS NULL OR price < 1 OR price <> seen THEN
    RETURN 0;
  ELSEIF cash IS NULL OR bank IS NULL OR from_cash < 0 OR from_cash > price OR cash < from_cash OR bank < price - from_cash THEN
    RETURN -1;
  END IF;
  UPDATE inventories i SET i.credits = i.credits - from_cash WHERE i.id = who + 1;
  UPDATE banks b SET b.credits = b.credits - (price - from_cash) WHERE b.id = who + 4;
  SELECT sf_TradePay(keeper, price) INTO paid;
  INSERT INTO structure_access (structure_id, character_id, until) VALUES (structure, who, clock + span * 60) ON DUPLICATE KEY UPDATE until = VALUES(until);
  SELECT sf_MerchantVisit(keeper, who, clock, 'access_xp') INTO paid;
  RETURN clock + span * 60;
END $$

DELIMITER ;
/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
