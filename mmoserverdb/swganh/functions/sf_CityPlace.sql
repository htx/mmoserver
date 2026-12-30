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
-- Definition of function `sf_CityPlace`
--

DROP FUNCTION IF EXISTS `sf_CityPlace`;

DELIMITER $$

-- A terminal, trainer or decoration for the city, paid from its treasury. item: the decoration, which has to be in the mayor's inventory.
-- Returns the line in city_objects; -1 the treasury hasn't so much, -2 there is no such thing.
CREATE FUNCTION `sf_CityPlace`(city INT UNSIGNED, which INT UNSIGNED, who BIGINT(20) UNSIGNED, item BIGINT(20) UNSIGNED, cell BIGINT(20) UNSIGNED,
  px FLOAT, py FLOAT, pz FLOAT, dy FLOAT, dw FLOAT, clock BIGINT(20)) RETURNS BIGINT(20) SQL SECURITY INVOKER
BEGIN
  DECLARE sort INT DEFAULT NULL;
  DECLARE is_what INT UNSIGNED DEFAULT 0;
  DECLARE line BIGINT UNSIGNED;
  DECLARE thing_id BIGINT UNSIGNED DEFAULT 0;
  DECLARE CONTINUE HANDLER FOR NOT FOUND BEGIN END;
  SELECT sf_CityCount(city) INTO line;
  SELECT t.kind, t.what INTO sort, is_what FROM city_things t WHERE t.id = which;
  IF sort IS NULL OR (sort = 3 AND NOT EXISTS (SELECT 1 FROM items i WHERE i.id = item AND i.parent_id = who + 1 AND i.item_type = is_what)) THEN
    RETURN -2;
  ELSEIF sf_CityPay(city, (SELECT s.value FROM city_settings s WHERE s.name = 'thing_price'), 'place', who, '') < 0 THEN
    RETURN -1;
  END IF;
  INSERT INTO city_objects (city_id, thing, object_id, cell_id, x, y, z, oy, ow, placed) VALUES (city, which, item, cell, px, py, pz, dy, dw, clock);
  SET line = LAST_INSERT_ID();
  -- on no planet: the zone puts them up with the city, not with what the towns have
  IF sort = 1 THEN
    INSERT INTO terminals (parent_id, terminal_type, oX, oY, oZ, oW, x, y, z, planet_id) VALUES (0, is_what, 0, dy, 0, dw, px, py, pz, 99);
    SET thing_id = LAST_INSERT_ID();
  ELSEIF sort = 2 THEN
    SET thing_id = 47700000000 + line;
    INSERT INTO persistent_npcs (id, parentId, family, type, firstName, lastName, faction, oX, oY, oZ, oW, x, y, z, planet_id, stf_variable_id, stf_file_id)
      SELECT thing_id, 0, 1, t.model, '', '', 1, 0, dy, 0, dw, px, py, pz, 99, t.name, 'mob/creature_names' FROM city_things t WHERE t.id = which;
    INSERT INTO persistent_npc_attributes (npc_id, attribute_id, value, `order`)
      SELECT thing_id, a.id, t.conversation, 0 FROM city_things t INNER JOIN attributes a ON (a.name = 'base_conversation') WHERE t.id = which;
  ELSE
    SET thing_id = item;
    UPDATE items i INNER JOIN player_cities c ON (c.id = city) SET i.parent_id = c.hall WHERE i.id = item;
  END IF;
  UPDATE city_objects o SET o.object_id = thing_id WHERE o.id = line;
  RETURN line;
END $$

DELIMITER ;
/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
