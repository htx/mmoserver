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
-- Definition of function `sf_PetOfDeed`
--

DROP FUNCTION IF EXISTS `sf_PetOfDeed`;

DELIMITER $$

-- The pet of a deed that lies in his inventory, for his datapad, and the deed is gone: its number, -1 no such deed, -2 he has as many as he can.
CREATE FUNCTION sf_PetOfDeed(deed_ BIGINT(20) UNSIGNED, who_ BIGINT(20) UNSIGNED, kind_ BIGINT(20) UNSIGNED, own_ TEXT CHARSET utf8, now_ BIGINT(20), most_ INT) RETURNS BIGINT(20) SQL SECURITY INVOKER
BEGIN
  DECLARE there INT DEFAULT 0;
  DECLARE made BIGINT(20) DEFAULT 0;
  DECLARE first_color, second_color INT DEFAULT NULL;
  SELECT COUNT(*) INTO there FROM items i INNER JOIN dna_skins s ON s.deed = i.item_type AND s.kind = kind_ WHERE i.id = deed_ AND i.parent_id = who_ + 1 FOR UPDATE;
  IF there = 0 THEN
    RETURN -1;
  END IF;
  -- 511 is how the first colour of a palette is written there
  SELECT IF(MAX(c.`2`) = 511, 0, NULLIF(MAX(c.`2`), 0)), IF(MAX(c.`1`) = 511, 0, NULLIF(MAX(c.`1`), 0)) INTO first_color, second_color FROM item_customization c WHERE c.id = deed_;
  SET made = sf_PetCreate(who_, kind_, CONCAT(own_, IF(first_color IS NULL, '', CONCAT(';color1=', first_color)), IF(second_color IS NULL, '', CONCAT(';color2=', second_color))), now_, most_);
  IF made > 0 THEN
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
