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
-- Definition of function `sf_SliceUse`
--

DROP FUNCTION IF EXISTS `sf_SliceUse`;

DELIMITER $$

/*!50003 SET @TEMP_SQL_MODE=@@SQL_MODE, SQL_MODE='STRICT_TRANS_TABLES,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ $$
CREATE FUNCTION `sf_SliceUse`(who BIGINT(20) UNSIGNED, tool BIGINT(20) UNSIGNED, uses_before INT(11)) RETURNS bigint(20) SQL SECURITY INVOKER
BEGIN

--
-- Takes one use of a slicing tool: a charge of a laser knife, a whole flow analyzer node or
-- molecular clamp. With the last use the tool is gone. uses_before is how many the zone
-- knows of: asked for the same use again, because the answer was lost, it takes nothing and
-- gives the same answer.
--
-- Returns the uses left or, with nothing changed,
--  -1 no such tool     -2 it has another number of uses
-- -12 it isn't with him
--

  DECLARE holder BIGINT(20) UNSIGNED DEFAULT NULL;
  DECLARE kind INT DEFAULT NULL;
  DECLARE line BIGINT(20) UNSIGNED DEFAULT NULL;
  DECLARE uses INT DEFAULT 1;

  -- a missing row leaves the variable as it was
  DECLARE CONTINUE HANDLER FOR NOT FOUND BEGIN END;

  SELECT i.parent_id, i.item_type INTO holder, kind FROM items i WHERE i.id = tool FOR UPDATE;
  IF holder IS NULL THEN
    RETURN IF(uses_before = 1, 0, -1);
  ELSEIF kind NOT IN (2266, 2267, 2268) THEN
    RETURN -1;
  ELSEIF sf_SliceCarried(who, holder) = 0 THEN
    RETURN -12;
  END IF;

  -- attribute 23: counter_uses_remaining. What has none is used up at once.
  SELECT v.id, CAST(v.value AS SIGNED) INTO line, uses FROM item_attributes v WHERE v.item_id = tool AND v.attribute_id = 23 LIMIT 1;
  IF uses = uses_before - 1 THEN
    RETURN uses;
  ELSEIF uses <> uses_before OR uses < 1 THEN
    RETURN -2;
  ELSEIF uses = 1 THEN
    DELETE FROM items WHERE id = tool;
  ELSE
    UPDATE item_attributes v SET v.value = uses - 1 WHERE v.id = line;
  END IF;

  RETURN uses - 1;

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
