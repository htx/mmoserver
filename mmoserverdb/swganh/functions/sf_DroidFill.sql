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
-- Definition of function `sf_DroidFill`
--

DROP FUNCTION IF EXISTS `sf_DroidFill`;

DELIMITER $$

/*!50003 SET @TEMP_SQL_MODE=@@SQL_MODE, SQL_MODE='STRICT_TRANS_TABLES,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ $$
CREATE FUNCTION `sf_DroidFill`(droid BIGINT(20) UNSIGNED, pad BIGINT(20) UNSIGNED, thing BIGINT(20) UNSIGNED, line VARCHAR(64), uses_left INT, packs VARCHAR(255), kind INT UNSIGNED, loaded INT) RETURNS bigint(20) SQL SECURITY INVOKER
BEGIN

--
-- Stimpacks or traps go from a thing into a droid (docs/DROIDS.md): what the thing has left (its line `line`; 0: it is used up) and what the
-- droid has then, both or neither. `pad`: the datapad the droid must be in.
--
-- Returns 1, or, with nothing changed, -1: no such droid there, or no such thing.
--

  DECLARE found BIGINT(20) UNSIGNED DEFAULT NULL;
  DECLARE CONTINUE HANDLER FOR NOT FOUND BEGIN END;

  SELECT d.nr INTO found FROM droids d WHERE d.nr = droid AND d.parent = pad FOR UPDATE;
  IF found IS NULL THEN
    RETURN -1;
  END IF;
  SET found = NULL;
  SELECT i.id INTO found FROM items i WHERE i.id = thing FOR UPDATE;
  IF found IS NULL THEN
    RETURN -1;
  END IF;

  IF uses_left > 0 THEN
    UPDATE item_attributes SET value = uses_left WHERE item_id = thing AND attribute_id = (SELECT id FROM attributes WHERE name = line LIMIT 1);
  ELSE
    DELETE FROM items WHERE id = thing;
  END IF;
  UPDATE droids SET stimpacks = packs, trap_type = kind, traps = loaded WHERE nr = droid;
  RETURN 1;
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
