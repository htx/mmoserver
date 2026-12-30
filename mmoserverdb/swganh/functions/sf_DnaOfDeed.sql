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
-- Definition of function `sf_DnaOfDeed`
--

DROP FUNCTION IF EXISTS `sf_DnaOfDeed`;

DELIMITER $$

-- A sample of a deed that lies in his inventory (type_ 0: he got none), and the deed is gone if gone_. The sample's id, 0 without one, -1 no such deed.
CREATE FUNCTION sf_DnaOfDeed(deed_ BIGINT(20) UNSIGNED, who_ BIGINT(20) UNSIGNED, type_ INT(11), lines_ TEXT CHARSET utf8, gone_ INT) RETURNS BIGINT(20) SQL SECURITY INVOKER
BEGIN
  DECLARE there INT DEFAULT 0;
  DECLARE made BIGINT(20) DEFAULT 0;
  SELECT COUNT(*) INTO there FROM items i INNER JOIN dna_skins s ON s.deed = i.item_type WHERE i.id = deed_ AND i.parent_id = who_ + 1 FOR UPDATE;
  IF there = 0 THEN
    RETURN -1;
  END IF;
  IF type_ > 0 THEN
    SET made = sf_ThingWithLines(13, type_, who_ + 1, lines_);
  END IF;
  IF gone_ <> 0 THEN
    DELETE FROM item_attributes WHERE item_id = deed_;
    DELETE FROM item_customization WHERE id = deed_;
    DELETE FROM items WHERE id = deed_;
  END IF;
  RETURN made;
END $$

DELIMITER ;
/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
