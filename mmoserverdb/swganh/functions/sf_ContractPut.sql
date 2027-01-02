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
-- Definition of function `sf_ContractPut`
--

DROP FUNCTION IF EXISTS `sf_ContractPut`;

DELIMITER $$

/*!50003 SET @TEMP_SQL_MODE=@@SQL_MODE, SQL_MODE='STRICT_TRANS_TABLES,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ $$
CREATE FUNCTION `sf_ContractPut`(who BIGINT(20) UNSIGNED, crate BIGINT(20) UNSIGNED, thing BIGINT(20) UNSIGNED, maker VARCHAR(64) CHARSET utf8 COLLATE utf8_general_ci) RETURNS int(11) SQL SECURITY INVOKER
BEGIN

--
-- A crafter puts a thing into the crate of his order (docs/CONTRACTS.md): it is gone, and counts. Both, or neither.
--
-- Returns how many are in the crate then, or, with nothing changed,
--  -1 that isn't the crate of an order of his      -2 it is full
--  -3 that isn't what was ordered                  -4 nobody has crafted it
--  -5 somebody else has
--

  DECLARE wants INT UNSIGNED DEFAULT NULL;
  DECLARE needs INT DEFAULT 0;
  DECLARE has INT DEFAULT 0;
  DECLARE kind INT UNSIGNED DEFAULT NULL;
  DECLARE made_by VARCHAR(255) CHARSET utf8 COLLATE utf8_general_ci DEFAULT '';

  -- a missing row leaves the variable as it was
  DECLARE CONTINUE HANDLER FOR NOT FOUND BEGIN END;

  SELECT c.item_type, c.wanted, c.done INTO wants, needs, has FROM character_contracts c WHERE c.character_id = who AND c.crate_id = crate FOR UPDATE;
  SELECT i.item_type INTO kind FROM items i WHERE i.id = thing AND i.parent_id = who + 1 FOR UPDATE;
  IF wants IS NULL OR kind IS NULL THEN
    RETURN -1;
  ELSEIF has >= needs THEN
    RETURN -2;
  ELSEIF kind <> wants THEN
    RETURN -3;
  END IF;
  SELECT IFNULL(MAX(v.value), '') INTO made_by FROM item_attributes v INNER JOIN attributes a ON (a.id = v.attribute_id AND a.name = 'crafter') WHERE v.item_id = thing;
  IF made_by = '' THEN
    RETURN -4;
  ELSEIF made_by <> maker THEN
    RETURN -5;
  END IF;

  DELETE FROM item_attributes WHERE item_id = thing;
  DELETE FROM items WHERE id = thing;
  UPDATE character_contracts c SET c.done = c.done + 1 WHERE c.character_id = who;
  UPDATE item_attributes v INNER JOIN attributes a ON (a.id = v.attribute_id AND a.name = 'quantity') SET v.value = CONCAT(has + 1, ' of ', needs) WHERE v.item_id = crate;
  RETURN has + 1;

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
