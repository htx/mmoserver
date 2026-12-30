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
-- Definition of function `sf_VendorWear`
--

DROP FUNCTION IF EXISTS `sf_VendorWear`;

DELIMITER $$

-- A vendor puts something on that its owner has given it: the thing is gone, how the vendor looks is written. 1: done, 0: not his, or not in his inventory.
CREATE FUNCTION `sf_VendorWear`(vendor BIGINT(20) UNSIGNED, who BIGINT(20) UNSIGNED, thing BIGINT(20) UNSIGNED, new_looks TEXT CHARSET utf8) RETURNS BIGINT(20) SQL SECURITY INVOKER
BEGIN
  DECLARE keeper BIGINT UNSIGNED DEFAULT NULL;
  DECLARE holder BIGINT UNSIGNED DEFAULT NULL;
  DECLARE CONTINUE HANDLER FOR NOT FOUND BEGIN END;
  SELECT v.owner_id INTO keeper FROM vendors v WHERE v.id = vendor AND v.kind = 2 AND v.state < 3 FOR UPDATE;
  SELECT i.parent_id INTO holder FROM items i WHERE i.id = thing FOR UPDATE;
  IF NOT (keeper <=> who) OR NOT (holder <=> who + 1) OR EXISTS (SELECT 1 FROM items i WHERE i.parent_id = thing) THEN
    RETURN 0;
  END IF;
  DELETE FROM items WHERE id = thing;
  UPDATE vendors v SET v.looks = new_looks WHERE v.id = vendor;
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
