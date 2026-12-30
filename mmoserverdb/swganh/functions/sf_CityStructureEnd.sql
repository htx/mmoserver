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
-- Definition of function `sf_CityStructureEnd`
--

DROP FUNCTION IF EXISTS `sf_CityStructureEnd`;

DELIMITER $$

-- A structure of a city is no more: with everything in it, or first its deed goes back to somebody (deed_to: a character, 0 nobody). Who is or was in it stands where
-- it was. 1: done, 0: there is none.
CREATE FUNCTION `sf_CityStructureEnd`(structure BIGINT(20) UNSIGNED, deed_to BIGINT(20) UNSIGNED) RETURNS BIGINT(20) SQL SECURITY INVOKER
BEGIN
  DECLARE px FLOAT DEFAULT NULL;
  DECLARE py FLOAT;
  DECLARE pz FLOAT;
  DECLARE vendor BIGINT(20) UNSIGNED DEFAULT NULL;
  DECLARE line BIGINT DEFAULT NULL;
  DECLARE found INT DEFAULT 1;
  DECLARE CONTINUE HANDLER FOR NOT FOUND BEGIN END;
  SELECT s.x, s.y, s.z INTO px, py, pz FROM structures s WHERE s.ID = structure FOR UPDATE;
  IF px IS NULL THEN
    DELETE FROM city_structures WHERE structure_id = structure;
    RETURN 0;
  END IF;
  UPDATE characters c INNER JOIN structure_cells k ON (k.id = c.parent_id) SET c.x = px, c.y = py, c.z = pz, c.parent_id = 0 WHERE k.parent_id = structure;

  -- vendors: as when their owners are evicted
  vendors_loop: LOOP
    SET vendor = NULL;
    SELECT v.id INTO vendor FROM vendors v WHERE v.structure_id = structure AND v.state < 3 LIMIT 1;
    IF vendor IS NULL THEN
      LEAVE vendors_loop;
    END IF;
    SELECT sf_VendorClose(vendor, 0, 1) INTO line;
    IF EXISTS (SELECT 1 FROM vendors v WHERE v.id = vendor AND v.state < 3) THEN
      UPDATE vendors v SET v.state = 3, v.structure_id = 0 WHERE v.id = vendor;
    END IF;
  END LOOP;

  UPDATE items i SET i.parent_id = deed_to + 1 WHERE deed_to > 0 AND i.parent_id = structure AND i.item_family = 15;

  -- things, and things in things
  DROP TEMPORARY TABLE IF EXISTS city_going;
  CREATE TEMPORARY TABLE city_going (id BIGINT UNSIGNED NOT NULL PRIMARY KEY, depth INT NOT NULL, KEY (depth)) ENGINE=MEMORY;
  INSERT IGNORE INTO city_going SELECT i.id, 1 FROM items i INNER JOIN structure_cells k ON (k.id = i.parent_id) WHERE k.parent_id = structure;
  INSERT IGNORE INTO city_going SELECT i.id, 1 FROM items i WHERE i.parent_id = structure AND i.item_family = 15;
  DELETE r FROM resource_containers r INNER JOIN structure_cells k ON (k.id = r.parent_id) WHERE k.parent_id = structure;
  WHILE found > 0 AND found < 10 DO
    INSERT IGNORE INTO city_going SELECT i.id, found + 1 FROM items i INNER JOIN city_going g ON (g.id = i.parent_id) WHERE g.depth = found;
    SET found = IF(ROW_COUNT() > 0, found + 1, 0);
  END WHILE;
  DELETE r FROM resource_containers r INNER JOIN city_going g ON (g.id = r.parent_id);
  DELETE i FROM items i INNER JOIN city_going g ON (g.id = i.id);
  DROP TEMPORARY TABLE city_going;

  DELETE t FROM terminals t INNER JOIN structure_cells k ON (k.id = t.parent_id) WHERE k.parent_id = structure;
  DELETE FROM structure_cells WHERE parent_id = structure;
  DELETE FROM structure_admin_data WHERE StructureID = structure;
  DELETE FROM structure_attributes WHERE structure_id = structure;
  DELETE FROM houses WHERE id = structure;
  DELETE FROM structures WHERE ID = structure;
  DELETE FROM city_structures WHERE structure_id = structure;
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
