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
-- Definition of function `sf_ContractPay`
--

DROP FUNCTION IF EXISTS `sf_ContractPay`;

DELIMITER $$

/*!50003 SET @TEMP_SQL_MODE=@@SQL_MODE, SQL_MODE='STRICT_TRANS_TABLES,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ $$
CREATE FUNCTION `sf_ContractPay`(who BIGINT(20) UNSIGNED, experience_room INT) RETURNS int(11) SQL SECURITY INVOKER
BEGIN

--
-- The contractor takes a full crate and pays: credits, and as much of the experience as there is room for. All or nothing.
--
-- Returns 1, or 0 with nothing changed: he has no order, the crate isn't full or not with him, or he can't carry so much.
--

  DECLARE crate BIGINT UNSIGNED DEFAULT NULL;
  DECLARE pays INT DEFAULT 0;
  DECLARE kind VARCHAR(64) CHARSET utf8 COLLATE utf8_general_ci DEFAULT '';
  DECLARE cash BIGINT DEFAULT NULL;

  -- a missing row leaves the variable as it was
  DECLARE CONTINUE HANDLER FOR NOT FOUND BEGIN END;

  SELECT c.crate_id, c.credits, c.xp_type INTO crate, pays, kind FROM character_contracts c WHERE c.character_id = who AND c.done >= c.wanted FOR UPDATE;
  SELECT i.credits INTO cash FROM inventories i WHERE i.id = who + 1 FOR UPDATE;
  IF crate IS NULL OR cash IS NULL OR cash + pays > 2147483647 OR NOT EXISTS (SELECT 1 FROM items i WHERE i.id = crate AND i.parent_id = who + 1) THEN
    RETURN 0;
  END IF;

  DELETE FROM character_contracts WHERE character_id = who;
  DELETE FROM item_attributes WHERE item_id = crate;
  DELETE FROM items WHERE id = crate;
  UPDATE inventories i SET i.credits = i.credits + pays WHERE i.id = who + 1;
  IF experience_room > 0 THEN
    INSERT INTO character_xp (character_id, xp_id, value) SELECT who, x.id, experience_room FROM xp_types x WHERE x.xp_type = kind ON DUPLICATE KEY UPDATE value = value + experience_room;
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
