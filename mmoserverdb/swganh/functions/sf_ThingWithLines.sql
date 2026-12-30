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
-- Definition of function `sf_ThingWithLines`
--

DROP FUNCTION IF EXISTS `sf_ThingWithLines`;

DELIMITER $$

-- A thing of its kind with these lines, [{"name": "...", "value": "..."}], for somebody's inventory: its id, or -7 for a line the server doesn't know.
CREATE FUNCTION sf_ThingWithLines(family_ INT(11), type_ INT(11), parent_ BIGINT(20) UNSIGNED, lines_ TEXT CHARSET utf8) RETURNS BIGINT(20) SQL SECURITY INVOKER
BEGIN
  DECLARE thing BIGINT(20) DEFAULT NULL;
  DECLARE known, place INT DEFAULT 0;
  DECLARE line INT DEFAULT NULL;
  SELECT COUNT(DISTINCT a.id) INTO known FROM JSON_TABLE(lines_, '$[*]' COLUMNS (name VARCHAR(255) PATH '$.name')) c
    INNER JOIN attributes a ON a.name = CONVERT(c.name USING utf8) COLLATE utf8_general_ci;
  IF known <> JSON_LENGTH(lines_) THEN
    RETURN -7;
  END IF;
  SET thing = sf_DefaultItemCreate(family_, type_, parent_, 0, 99, 0, 0, 0, '');
  -- One after the other: an INSERT ... SELECT would keep the table's counter to itself.
  WHILE place < known DO
    SELECT a.id INTO line FROM attributes a WHERE a.name = CONVERT(JSON_VALUE(lines_, CONCAT('$[', place, '].name')) USING utf8) COLLATE utf8_general_ci;
    INSERT INTO item_attributes (item_id, attribute_id, value, `order`) VALUES (thing, line, JSON_VALUE(lines_, CONCAT('$[', place, '].value')), 10 + place);
    SET place = place + 1;
  END WHILE;
  RETURN thing;
END $$

DELIMITER ;
/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
