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
-- Definition of function `sf_CityDeposit`
--

DROP FUNCTION IF EXISTS `sf_CityDeposit`;

DELIMITER $$

-- Somebody gives credits, some of them cash, the rest from his bank. 1: done, 0: he hasn't so much, or there is no such city.
CREATE FUNCTION `sf_CityDeposit`(city INT UNSIGNED, who BIGINT(20) UNSIGNED, amount BIGINT(20), from_cash BIGINT(20)) RETURNS BIGINT(20) SQL SECURITY INVOKER
BEGIN
  DECLARE cash BIGINT DEFAULT NULL;
  DECLARE bank BIGINT DEFAULT NULL;
  DECLARE most BIGINT DEFAULT 0;
  DECLARE here INT UNSIGNED DEFAULT NULL;
  DECLARE CONTINUE HANDLER FOR NOT FOUND BEGIN END;
  SELECT i.credits INTO cash FROM inventories i WHERE i.id = who + 1 FOR UPDATE;
  SELECT b.credits INTO bank FROM banks b WHERE b.id = who + 4 FOR UPDATE;
  -- While the city counts he waits here, and not halfway into the ledger. Before anything is read without a lock (sf_CityCount).
  SELECT c.id INTO here FROM player_cities c WHERE c.id = city FOR UPDATE;
  SELECT s.value INTO most FROM city_settings s WHERE s.name = 'deposit_most';
  IF amount IS NULL OR from_cash IS NULL OR amount < 1 OR amount > most OR from_cash < 0 OR from_cash > amount OR cash IS NULL OR bank IS NULL
    OR cash < from_cash OR bank < amount - from_cash OR here IS NULL THEN
    RETURN 0;
  END IF;
  UPDATE inventories i SET i.credits = i.credits - from_cash WHERE i.id = who + 1;
  UPDATE banks b SET b.credits = b.credits - (amount - from_cash) WHERE b.id = who + 4;
  INSERT INTO city_ledger (city_id, kind, credits, character_id) VALUES (city, 'deposit', amount, who);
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
