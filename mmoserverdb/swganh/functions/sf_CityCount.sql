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
-- Definition of function `sf_CityCount`
--

DROP FUNCTION IF EXISTS `sf_CityCount`;

DELIMITER $$

-- Counts the lines of the ledger that are new, and returns the treasury. Only the ChatServer calls this one and those that spend.
CREATE FUNCTION `sf_CityCount`(city INT UNSIGNED) RETURNS BIGINT(20) SQL SECURITY INVOKER
BEGIN
  DECLARE has BIGINT DEFAULT NULL;
  DECLARE mark BIGINT UNSIGNED DEFAULT 0;
  DECLARE CONTINUE HANDLER FOR NOT FOUND BEGIN END;
  SELECT c.treasury INTO has FROM player_cities c WHERE c.id = city FOR UPDATE;
  IF has IS NULL THEN
    RETURN 0;
  END IF;
  -- Marked first and added up then: a line that is written meanwhile is either in both or in none. Only reads that lock before this, in the functions
  -- that call this one, too: a transaction that has read otherwise before can't change what has been written since (MariaDB 11.6 and later).
  SELECT IFNULL(MAX(l.id), 0) INTO mark FROM city_ledger l WHERE l.city_id = city AND l.counted = 0 FOR UPDATE;
  IF mark > 0 THEN
    UPDATE city_ledger l SET l.counted = mark WHERE l.city_id = city AND l.counted = 0;
    SELECT has + IFNULL(SUM(l.credits), 0) INTO has FROM city_ledger l WHERE l.city_id = city AND l.counted = mark;
    UPDATE player_cities c SET c.treasury = has WHERE c.id = city;
  END IF;
  RETURN has;
END $$

DELIMITER ;
/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
