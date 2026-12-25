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
-- Definition of function `sf_SliceCarried`
--

DROP FUNCTION IF EXISTS `sf_SliceCarried`;

DELIMITER $$

/*!50003 SET @TEMP_SQL_MODE=@@SQL_MODE, SQL_MODE='STRICT_TRANS_TABLES,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ $$
CREATE FUNCTION `sf_SliceCarried`(who BIGINT(20) UNSIGNED, holder BIGINT(20) UNSIGNED) RETURNS int(11) SQL SECURITY INVOKER
BEGIN

--
-- Whether a thing that is in `holder` is with a player: 1 in his inventory, in a bag there or
-- in the bag on his back. 0 for what he wears or holds, and for what is packed in a factory
-- crate (family 30). Locks the bags on the way. Up to nine of them in each other, as far as the
-- zone looks (Trade.cpp): where it finds a tool, this has to find it too.
--

  DECLARE above BIGINT(20) UNSIGNED DEFAULT NULL;
  DECLARE in_crate INT DEFAULT 0;
  DECLARE depth INT DEFAULT 0;

  -- a missing row leaves the variable as it was
  DECLARE CONTINUE HANDLER FOR NOT FOUND BEGIN END;

  climb: WHILE holder <> who + 1 DO
    SET depth = depth + 1, above = NULL;
    SELECT i.parent_id, i.item_family = 30 INTO above, in_crate FROM items i WHERE i.id = holder FOR UPDATE;
    IF above IS NULL OR in_crate = 1 OR depth > 9 THEN
      RETURN 0;
    ELSEIF above = who THEN
      LEAVE climb;
    END IF;
    SET holder = above;
  END WHILE;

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
