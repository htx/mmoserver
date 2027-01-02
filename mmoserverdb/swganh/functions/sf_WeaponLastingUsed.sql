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
-- Definition of function `sf_WeaponLastingUsed`
--

DROP FUNCTION IF EXISTS `sf_WeaponLastingUsed`;

DELIMITER $$

/*!50003 SET @TEMP_SQL_MODE=@@SQL_MODE, SQL_MODE='STRICT_TRANS_TABLES,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ $$
CREATE FUNCTION `sf_WeaponLastingUsed`(thing BIGINT(20) UNSIGNED, place INT(11), used INT(11) UNSIGNED) RETURNS int(11) SQL SECURITY INVOKER
BEGIN

--
-- Takes uses off the poison, disease or fire of a weapon (KNOWN_ISSUES #165), the `place`th of
-- three. The zone counts them and tells from time to time how many there were since. Taken off
-- what is here, never set to a number: so no order in which this and other things arrive gives
-- one back. With none left its six attributes go.
--
-- The weapon's own lines are locked before anything is read, and nothing else is. The names of
-- attributes are everybody's: locked as well, as they were in one query with the lines, they let two
-- weapons whose lines stand in a different order wait for each other.
--
-- Returns what is left; 0 also when the weapon is gone or has none.
--

  DECLARE locked BIGINT(20) UNSIGNED DEFAULT NULL;
  DECLARE line BIGINT(20) UNSIGNED DEFAULT NULL;
  DECLARE uses_left BIGINT(20) DEFAULT 0;

  -- a missing row leaves the variables as they were
  DECLARE CONTINUE HANDLER FOR NOT FOUND BEGIN END;

  SELECT MAX(v.id) INTO locked FROM item_attributes v WHERE v.item_id = thing FOR UPDATE;
  SELECT v.id, CAST(v.value AS SIGNED) INTO line, uses_left FROM item_attributes v
    INNER JOIN attributes a ON (a.id = v.attribute_id)
    WHERE v.item_id = thing AND a.name = CONCAT('cat_wpn_dot_0', place, '.wpn_dot_uses') LIMIT 1;
  IF line IS NULL THEN
    RETURN 0;
  END IF;

  SET uses_left = GREATEST(uses_left - CAST(used AS SIGNED), 0);
  IF uses_left > 0 THEN
    UPDATE item_attributes v SET v.value = uses_left WHERE v.id = line;
  ELSE
    DELETE v FROM item_attributes v INNER JOIN attributes a ON (a.id = v.attribute_id)
      WHERE v.item_id = thing AND a.name LIKE CONCAT('cat\\_wpn\\_dot\\_0', place, '.%');
  END IF;

  RETURN uses_left;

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
