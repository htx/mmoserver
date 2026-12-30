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
-- Definition of function `sf_CityWithdraw`
--

DROP FUNCTION IF EXISTS `sf_CityWithdraw`;

DELIMITER $$

-- The mayor takes credits into his bank. 1: done, -1 not the mayor, -2 not that much or little, -3 not yet again, -4 the treasury hasn't so much.
CREATE FUNCTION `sf_CityWithdraw`(city INT UNSIGNED, who BIGINT(20) UNSIGNED, amount BIGINT(20), clock BIGINT(20), why VARCHAR(255)) RETURNS BIGINT(20) SQL SECURITY INVOKER
BEGIN
  DECLARE leads BIGINT UNSIGNED DEFAULT NULL;
  DECLARE last_time BIGINT DEFAULT 0;
  DECLARE paid BIGINT DEFAULT 0;
  DECLARE CONTINUE HANDLER FOR NOT FOUND BEGIN END;
  SELECT b.credits INTO paid FROM banks b WHERE b.id = who + 4 FOR UPDATE;
  SELECT c.mayor, c.withdrawn INTO leads, last_time FROM player_cities c WHERE c.id = city FOR UPDATE;
  SELECT sf_CityCount(city) INTO paid;
  IF leads IS NULL OR leads <> who THEN
    RETURN -1;
  ELSEIF amount IS NULL OR amount < (SELECT s.value FROM city_settings s WHERE s.name = 'withdraw_least') OR amount > (SELECT s.value FROM city_settings s WHERE s.name = 'withdraw_most') THEN
    RETURN -2;
  ELSEIF last_time + (SELECT s.value FROM city_settings s WHERE s.name = 'withdraw_seconds') > clock THEN
    RETURN -3;
  ELSEIF sf_CityPay(city, amount, 'withdraw', who, why) < 0 THEN
    RETURN -4;
  END IF;
  UPDATE player_cities c SET c.withdrawn = clock WHERE c.id = city;
  SELECT sf_TradePay(who, amount) INTO paid;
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
