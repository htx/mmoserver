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
-- Definition of function `sf_Recycle`
--

DROP FUNCTION IF EXISTS `sf_Recycle`;

DELIMITER $$

/*!50003 SET @TEMP_SQL_MODE=@@SQL_MODE, SQL_MODE='STRICT_TRANS_TABLES,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ $$
CREATE FUNCTION `sf_Recycle`(who BIGINT(20) UNSIGNED, recycler BIGINT(20) UNSIGNED, box BIGINT(20) UNSIGNED) RETURNS bigint(20) SQL SECURITY INVOKER
BEGIN

--
-- A container of a resource goes through a recycler (docs/RECYCLERS.md): as much of the recycled
-- one is there instead. Both have to be in his inventory.
--
-- Returns the new container's id or, with nothing changed,
--  -1 one of them isn't there, or that is no container of a resource     -2 it is a recycled one
--  -3 the recycler is set to something else, or to nothing               -4 nothing can be made of it
--

  DECLARE kind INT UNSIGNED DEFAULT NULL;
  DECLARE resource BIGINT(20) UNSIGNED DEFAULT NULL;
  DECLARE has INT UNSIGNED DEFAULT 0;
  DECLARE category INT UNSIGNED DEFAULT NULL;
  DECLARE set_to VARCHAR(32) CHARSET utf8 COLLATE utf8_general_ci DEFAULT '';
  DECLARE wants VARCHAR(32) CHARSET utf8 COLLATE utf8_general_ci DEFAULT NULL;
  DECLARE becomes BIGINT(20) UNSIGNED DEFAULT NULL;
  DECLARE made BIGINT(20) UNSIGNED DEFAULT NULL;

  -- a missing row leaves the variable as it was
  DECLARE CONTINUE HANDLER FOR NOT FOUND BEGIN END;

  SELECT c.resource_id, c.amount INTO resource, has FROM resource_containers c WHERE c.id = box AND c.parent_id = who + 1 FOR UPDATE;
  SELECT i.item_type INTO kind FROM items i WHERE i.id = recycler AND i.parent_id = who + 1;
  IF resource IS NULL OR kind IS NULL OR has = 0 THEN
    RETURN -1;
  ELSEIF EXISTS (SELECT 1 FROM recycler_kinds k WHERE k.into_resource = resource) THEN
    RETURN -2;
  END IF;
  SELECT s.setting INTO set_to FROM recycler_settings s WHERE s.item_id = recycler;
  SELECT t.category_id INTO category FROM resources r INNER JOIN resource_template t ON (t.id = r.type_id) WHERE r.id = resource;

  -- the nearest that one of the recyclers knows: fish are seafood, not meat
  find: WHILE category IS NOT NULL AND category > 0 DO
    IF EXISTS (SELECT 1 FROM recycler_kinds k WHERE k.category_id = category) THEN
      LEAVE find;
    END IF;
    SET category = (SELECT c.parent_id FROM resource_categories c WHERE c.id = category);
  END WHILE;
  IF category IS NULL OR category = 0 THEN
    RETURN -4;
  END IF;
  SELECT k.setting, k.into_resource INTO wants, becomes FROM recycler_kinds k WHERE k.machine = kind AND k.category_id = category;
  IF wants IS NULL OR wants <> set_to THEN
    RETURN -3;
  END IF;

  SET made = sf_ResourceContainerCreate(becomes, who + 1, 0, 0, 0, 99, has);
  DELETE FROM object_attributes WHERE object_id = box;
  DELETE FROM resource_containers WHERE id = box;
  RETURN made;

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
