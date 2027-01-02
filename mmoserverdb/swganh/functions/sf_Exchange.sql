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
-- Definition of function `sf_Exchange`
--

DROP FUNCTION IF EXISTS `sf_Exchange`;

DELIMITER $$

/*!50003 SET @TEMP_SQL_MODE=@@SQL_MODE, SQL_MODE='STRICT_TRANS_TABLES,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ $$
CREATE FUNCTION `sf_Exchange`(who BIGINT(20) UNSIGNED, things TEXT CHARSET utf8, family INT(11), type INT(11), pays INT(11)) RETURNS bigint(20) SQL SECURITY INVOKER
BEGIN

--
-- A player's things, [281474976710657, ...], go, and he gets a new one in their place (type 0:
-- none), and credits. All of it or nothing. They have to be in his inventory, or in a bag in it.
--
-- Returns the new thing's id, or 1 if there is none, or with nothing changed,
--  -1 one of them isn't with him (any more)       -4 so many credits can't be carried
--  -7 a thing the server doesn't know
--

  DECLARE cash BIGINT DEFAULT NULL;
  DECLARE has INT DEFAULT 0;
  DECLARE made BIGINT(20) UNSIGNED DEFAULT 1;

  -- a missing row leaves the variable as it was
  DECLARE CONTINUE HANDLER FOR NOT FOUND BEGIN END;

  SELECT i.credits INTO cash FROM inventories i WHERE i.id = who + 1 FOR UPDATE;
  SELECT COUNT(*) INTO has FROM items i WHERE i.id IN (SELECT t.id FROM JSON_TABLE(things, '$[*]' COLUMNS (id BIGINT UNSIGNED PATH '$')) t) FOR UPDATE;
  SELECT COUNT(*) INTO has FROM items i LEFT JOIN items b ON (b.id = i.parent_id)
    WHERE i.id IN (SELECT t.id FROM JSON_TABLE(things, '$[*]' COLUMNS (id BIGINT UNSIGNED PATH '$')) t) AND (i.parent_id = who + 1 OR b.parent_id = who + 1);
  IF cash IS NULL OR has = 0 OR has <> JSON_LENGTH(things) THEN
    RETURN -1;
  ELSEIF pays < 0 OR cash + pays > 2147483647 THEN
    RETURN -4;
  ELSEIF type > 0 AND NOT EXISTS (SELECT 1 FROM item_types t WHERE t.id = type) THEN
    RETURN -7;
  END IF;

  DELETE v FROM item_attributes v INNER JOIN JSON_TABLE(things, '$[*]' COLUMNS (id BIGINT UNSIGNED PATH '$')) t ON (t.id = v.item_id);
  DELETE i FROM items i INNER JOIN JSON_TABLE(things, '$[*]' COLUMNS (id BIGINT UNSIGNED PATH '$')) t ON (t.id = i.id);
  IF pays > 0 THEN
    UPDATE inventories i SET i.credits = i.credits + pays WHERE i.id = who + 1;
  END IF;
  IF type > 0 THEN
    SET made = sf_DefaultItemCreate(family, type, who + 1, 0, 99, 0, 0, 0, '');
  END IF;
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
