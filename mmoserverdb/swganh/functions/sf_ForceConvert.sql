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
-- Definition of function `sf_ForceConvert`
--

DROP FUNCTION IF EXISTS `sf_ForceConvert`;

DELIMITER $$

CREATE FUNCTION `sf_ForceConvert`(who BIGINT(20) UNSIGNED, from_type VARCHAR(64) CHARSET utf8 COLLATE utf8_general_ci, amount INT, into_type VARCHAR(64) CHARSET utf8 COLLATE utf8_general_ci) RETURNS varchar(64) CHARSET utf8 SQL SECURITY INVOKER
BEGIN

--
-- Turns experience of a profession into experience of the Force (force_experience): both or neither. Only as much as makes whole ones, and as
-- fits under the limit. Gives "taken given", or "0 0" with nothing changed.
--

  DECLARE each_one INT DEFAULT 0;
  DECLARE from_id INT DEFAULT NULL;
  DECLARE into_id INT DEFAULT NULL;
  DECLARE most BIGINT DEFAULT 0;
  DECLARE has BIGINT DEFAULT 0;
  DECLARE had BIGINT DEFAULT 0;
  DECLARE gives BIGINT DEFAULT 0;

  DECLARE CONTINUE HANDLER FOR NOT FOUND BEGIN END;

  SELECT f.ratio INTO each_one FROM force_experience f WHERE f.force_type = into_type AND f.xp_type = from_type;
  SELECT x.id INTO from_id FROM xp_types x WHERE x.xp_type = from_type;
  SELECT x.id, x.def_cap INTO into_id, most FROM xp_types x WHERE x.xp_type = into_type;
  IF each_one < 1 OR from_id IS NULL OR into_id IS NULL THEN
    RETURN '0 0';
  END IF;

  INSERT INTO character_xp (character_id, xp_id, value) VALUES (who, into_id, 0) ON DUPLICATE KEY UPDATE value = value;
  SELECT c.value INTO has FROM character_xp c WHERE c.character_id = who AND c.xp_id = from_id FOR UPDATE;
  SELECT c.value INTO had FROM character_xp c WHERE c.character_id = who AND c.xp_id = into_id FOR UPDATE;
  SET gives = LEAST(FLOOR(LEAST(amount, has) / each_one), most - had);
  IF gives < 1 THEN
    RETURN '0 0';
  END IF;
  UPDATE character_xp c SET c.value = c.value + IF(c.xp_id = into_id, gives, -gives * each_one) WHERE c.character_id = who AND c.xp_id IN (from_id, into_id);

  RETURN CONCAT(gives * each_one, ' ', gives);

END $$

DELIMITER ;
/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
