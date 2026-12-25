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
-- Definition of function `sf_SliceCrate`
--

DROP FUNCTION IF EXISTS `sf_SliceCrate`;

DELIMITER $$

/*!50003 SET @TEMP_SQL_MODE=@@SQL_MODE, SQL_MODE='STRICT_TRANS_TABLES,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ $$
CREATE FUNCTION `sf_SliceCrate`(who BIGINT(20) UNSIGNED, crate BIGINT(20) UNSIGNED, knife BIGINT(20) UNSIGNED, knife_uses INT(11), contents TEXT CHARSET utf8) RETURNS bigint(20) SQL SECURITY INVOKER
BEGIN

--
-- A locked container is sliced open: takes a charge of the knife, puts an open container
-- (type 3414) with `contents` into the smuggler's inventory and removes the locked one
-- (type 3413). slice_log has a line for it, with the new container in `made`. One that is
-- spoilt goes through sf_SliceEnd.
--
-- contents: [{"family": 10, "type": 2344}, ...], rolled by the zone; may be empty.
--
-- Asked for the same again, because the answer was lost, it changes nothing and gives the
-- same answer: the first contents count.
-- Returns the open container's id or, with nothing changed,
--  -1 no such locked container             -2 it has been opened, or spoilt, before
--  -5 the knife isn't there, or has another number of charges
--  -7 a thing the server doesn't know
-- -12 the container isn't with him
--

  DECLARE checked BIGINT(20) DEFAULT NULL;
  DECLARE charges_line BIGINT(20) UNSIGNED DEFAULT NULL;
  DECLARE charges INT DEFAULT 1;
  DECLARE by_whom BIGINT(20) UNSIGNED DEFAULT NULL;
  DECLARE was_made BIGINT(20) UNSIGNED DEFAULT NULL;
  DECLARE known INT DEFAULT 0;
  DECLARE place INT DEFAULT 0;
  DECLARE opened BIGINT(20) UNSIGNED DEFAULT NULL;
  DECLARE thing BIGINT(20) UNSIGNED DEFAULT NULL;

  -- a missing row leaves the variable as it was
  DECLARE CONTINUE HANDLER FOR NOT FOUND BEGIN END;

  -- first of all, as in sf_SliceEnd: it locks what this changes
  SET checked = sf_SliceCheck(who, crate, knife, 0, 'container');

  SELECT l.character_id, l.made INTO by_whom, was_made FROM slice_log l WHERE l.thing_id = crate;
  IF by_whom IS NOT NULL THEN
    RETURN IF(by_whom = who AND was_made IS NOT NULL, was_made, -2);
  ELSEIF checked < 0 THEN
    RETURN checked;
  ELSEIF checked <> knife_uses THEN
    RETURN -5;
  END IF;

  -- attribute 23: counter_uses_remaining
  SELECT v.id, CAST(v.value AS SIGNED) INTO charges_line, charges FROM item_attributes v WHERE v.item_id = knife AND v.attribute_id = 23 LIMIT 1;

  SELECT COUNT(*) INTO known FROM JSON_TABLE(contents, '$[*]' COLUMNS (family INT PATH '$.family', type INT PATH '$.type')) c
    INNER JOIN item_types t ON (t.id = c.type) INNER JOIN item_families f ON (f.id = c.family);
  IF known <> JSON_LENGTH(contents) OR NOT EXISTS (SELECT 1 FROM item_types t WHERE t.id = 3414) THEN
    RETURN -7;
  END IF;

  -- family 9: generic; 99: on no planet
  SET opened = sf_DefaultItemCreate(9, 3414, who + 1, 0, 99, 0, 0, 0, '');
  WHILE place < known DO
    SET thing = sf_DefaultItemCreate(JSON_VALUE(contents, CONCAT('$[', place, '].family')), JSON_VALUE(contents, CONCAT('$[', place, '].type')), opened, 0, 99, 0, 0, 0, '');
    INSERT INTO item_attributes (item_id, attribute_id, value, `order`) SELECT thing, a.id, '1', 99 FROM attributes a WHERE a.name = 'looted';
    SET place = place + 1;
  END WHILE;

  INSERT INTO slice_log (thing_id, character_id, thing_kind, item_type, outcome, made) VALUES (crate, who, 'container', 3413, 'opened', opened);

  -- Last: it locks the places beside the lines it deletes.
  IF charges = 1 THEN
    DELETE FROM items WHERE id = knife;
  ELSE
    UPDATE item_attributes v SET v.value = charges - 1 WHERE v.id = charges_line;
  END IF;
  DELETE FROM items WHERE id = crate;

  RETURN opened;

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
