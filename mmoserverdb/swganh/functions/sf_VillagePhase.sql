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
-- Definition of function `sf_VillagePhase`
--

DROP FUNCTION IF EXISTS `sf_VillagePhase`;

DELIMITER $$

CREATE FUNCTION `sf_VillagePhase`() RETURNS varchar(64) CHARSET utf8 SQL SECURITY INVOKER
BEGIN

--
-- The Village's clock (docs/VILLAGE.md): lets the phases that are over go by, and gives "number begun_at length". Every zone asks for it;
-- whoever asks first after the end of a phase begins the next, so it goes on whichever zones run, and after a time without any.
--

  DECLARE length BIGINT DEFAULT 1814400;
  DECLARE now BIGINT DEFAULT UNIX_TIMESTAMP();
  DECLARE answer VARCHAR(64) CHARSET utf8 DEFAULT '';

  DECLARE CONTINUE HANDLER FOR NOT FOUND BEGIN END;

  SELECT GREATEST(s.value, 10) INTO length FROM jedi_settings s WHERE s.name = 'phase_seconds';
  UPDATE village_phase p SET p.number = p.number + FLOOR((now - p.begun_at) / length), p.begun_at = p.begun_at + FLOOR((now - p.begun_at) / length) * length
   WHERE p.id = 1 AND p.begun_at + length <= now;
  SELECT CONCAT(p.number, ' ', p.begun_at, ' ', length) INTO answer FROM village_phase p WHERE p.id = 1 FOR UPDATE;     -- as it is now: another zone may just have changed it

  RETURN answer;

END $$

DELIMITER ;
/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
