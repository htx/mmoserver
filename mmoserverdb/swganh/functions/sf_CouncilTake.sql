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
-- Definition of function `sf_CouncilTake`
--

DROP FUNCTION IF EXISTS `sf_CouncilTake`;

DELIMITER $$

CREATE FUNCTION `sf_CouncilTake`(who BIGINT(20) UNSIGNED, wanted INT, places INT) RETURNS tinyint(1) SQL SECURITY INVOKER
BEGIN

--
-- Takes the place in the next rank that he has won. 1: it is his now; 0: he hasn't won it, has another rank meanwhile, or there is no place, and nothing has changed.
--

  DECLARE his_side INT DEFAULT NULL;
  DECLARE taken INT DEFAULT 0;

  SELECT m.side INTO his_side FROM council_members m INNER JOIN council_petitions p ON (p.character_id = m.character_id AND p.side = m.side)
   WHERE m.character_id = who AND m.`rank` = wanted - 1 AND p.`rank` = wanted AND p.won > 0 FOR UPDATE;
  IF his_side IS NULL THEN
    RETURN 0;
  END IF;
  SELECT COUNT(*) INTO taken FROM council_members m WHERE m.side = his_side AND m.`rank` = wanted FOR UPDATE;
  IF taken >= places THEN
    RETURN 0;
  END IF;
  UPDATE council_members SET `rank` = wanted, duty_at = UNIX_TIMESTAMP() + 86400 WHERE character_id = who;
  DELETE FROM council_petitions WHERE character_id = who;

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
