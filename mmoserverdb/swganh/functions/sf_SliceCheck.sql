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
-- Definition of function `sf_SliceCheck`
--

DROP FUNCTION IF EXISTS `sf_SliceCheck`;

DELIMITER $$

/*!50003 SET @TEMP_SQL_MODE=@@SQL_MODE, SQL_MODE='STRICT_TRANS_TABLES,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ $$
CREATE FUNCTION `sf_SliceCheck`(who BIGINT(20) UNSIGNED, thing BIGINT(20) UNSIGNED, knife BIGINT(20) UNSIGNED, kit BIGINT(20) UNSIGNED, thing_kind CHAR(16) CHARSET utf8) RETURNS bigint(20) SQL SECURITY INVOKER
BEGIN

--
-- Whether a player can slice a thing with this knife and, for a weapon or a piece of armor, this
-- upgrade kit. Changes nothing. The zone asks before it looks which wire he has cut: a refusal
-- that only the wrong one met would tell him which is right, at no cost.
--
-- thing_kind: weapon, armor or container. Returns the knife's charges or
--  -1 no such thing, or no locked container (type 3413)
--  -2 it has been sliced, or spoilt, before
--  -5 the knife isn't there                -6 the kit isn't there
-- -12 the thing isn't with him
--
-- The three things and the bags they are in are locked before the first read without a
-- lock: a transaction that changes a line somebody else has changed since it began to read
-- ends with an error.
--

  DECLARE holder BIGINT(20) UNSIGNED DEFAULT NULL;
  DECLARE thing_type INT DEFAULT 0;
  DECLARE knife_holder BIGINT(20) UNSIGNED DEFAULT NULL;
  DECLARE knife_type INT DEFAULT 0;
  DECLARE kit_holder BIGINT(20) UNSIGNED DEFAULT NULL;
  DECLARE kit_type INT DEFAULT 0;
  DECLARE thing_there INT DEFAULT 0;
  DECLARE knife_there INT DEFAULT 0;
  DECLARE kit_there INT DEFAULT 1;
  DECLARE sliced BIGINT(20) UNSIGNED DEFAULT NULL;
  DECLARE charges INT DEFAULT 1;

  -- a missing row leaves the variable as it was
  DECLARE CONTINUE HANDLER FOR NOT FOUND BEGIN END;

  SELECT i.parent_id, i.item_type INTO holder, thing_type FROM items i WHERE i.id = thing FOR UPDATE;
  SELECT i.parent_id, i.item_type INTO knife_holder, knife_type FROM items i WHERE i.id = knife FOR UPDATE;
  IF thing_kind IN ('weapon', 'armor') THEN
    SELECT i.parent_id, i.item_type INTO kit_holder, kit_type FROM items i WHERE i.id = kit FOR UPDATE;
  END IF;
  SET thing_there = IF(holder IS NULL, 0, sf_SliceCarried(who, holder));
  SET knife_there = IF(knife_type = 2267, sf_SliceCarried(who, knife_holder), 0);
  IF thing_kind IN ('weapon', 'armor') THEN
    SET kit_there = IF(kit_type = IF(thing_kind = 'weapon', 2269, 2265), sf_SliceCarried(who, kit_holder), 0);
  END IF;

  -- in the log or, when that was cleared, marked
  SELECT l.thing_id INTO sliced FROM slice_log l WHERE l.thing_id = thing;
  SELECT v.item_id INTO sliced FROM item_attributes v INNER JOIN attributes a ON (a.id = v.attribute_id) WHERE v.item_id = thing AND a.name = 'slice' LIMIT 1;
  -- attribute 23: counter_uses_remaining
  SELECT CAST(v.value AS SIGNED) INTO charges FROM item_attributes v WHERE v.item_id = knife AND v.attribute_id = 23 LIMIT 1;

  IF sliced IS NOT NULL THEN
    RETURN -2;
  ELSEIF holder IS NULL OR (thing_kind = 'container' AND thing_type <> 3413) THEN
    RETURN -1;
  ELSEIF thing_there = 0 THEN
    RETURN -12;
  ELSEIF knife_there = 0 OR charges < 1 THEN
    RETURN -5;
  ELSEIF kit_there = 0 THEN
    RETURN -6;
  END IF;

  RETURN charges;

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
