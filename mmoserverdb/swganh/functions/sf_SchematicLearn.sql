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
-- Definition of function `sf_SchematicLearn`
--

DROP FUNCTION IF EXISTS `sf_SchematicLearn`;

DELIMITER $$

/*!50003 SET @TEMP_SQL_MODE=@@SQL_MODE, SQL_MODE='STRICT_TRANS_TABLES,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ $$
CREATE FUNCTION `sf_SchematicLearn`(who BIGINT(20) UNSIGNED, item BIGINT(20) UNSIGNED, what INT(10) UNSIGNED, again TINYINT(1)) RETURNS int(11) SQL SECURITY INVOKER
BEGIN

--
-- Teaches a character a draft schematic that is no skill's (docs/SCHEMATICS.md), and uses up the thing that teaches it: both or
-- nothing, a function is part of its caller's transaction.
--
-- item: the thing, or 0 if somebody teaches it. what: schem_crc.crc, which the zone has chosen of those the thing can teach.
-- again: asked once more because the first answer was lost. Skills are for the zone to know.
--
-- Returns 1 or, with nothing changed,
--  -1 no such thing                 -3 it doesn't teach that, or nobody can learn it
--  -4 he has it already            -12 the thing isn't with him
--

  DECLARE kind INT DEFAULT NULL;
  DECLARE holder BIGINT(20) UNSIGNED DEFAULT NULL;
  DECLARE most INT DEFAULT NULL;
  DECLARE has INT DEFAULT 0;

  -- a missing row leaves the variable as it was
  DECLARE CONTINUE HANDLER FOR NOT FOUND BEGIN END;

  IF item > 0 THEN
    SELECT i.item_type, i.parent_id INTO kind, holder FROM items i WHERE i.id = item FOR UPDATE;
  END IF;
  SELECT 1 INTO has FROM character_schematics s WHERE s.character_id = who AND s.schematic = what FOR UPDATE;
  SELECT l.uses INTO most FROM learnable_schematics l WHERE l.schematic = what;

  IF item > 0 AND kind IS NULL THEN
    RETURN IF(again = 1 AND has = 1, 1, -1);
  ELSEIF most IS NULL OR (item > 0 AND NOT EXISTS (SELECT 1 FROM schematic_items t WHERE t.item_type_id = kind AND t.schematic = what)) THEN
    RETURN -3;
  ELSEIF item > 0 AND NOT sf_SliceCarried(who, holder) THEN
    RETURN -12;
  ELSEIF has = 1 THEN
    RETURN IF(again = 1 AND item = 0, 1, -4);
  END IF;

  INSERT INTO character_schematics (character_id, schematic, uses) VALUES (who, what, most);
  IF item > 0 THEN
    DELETE FROM items WHERE id = item;
  END IF;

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
