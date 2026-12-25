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
-- Definition of function `sf_AttachmentInsert`
--

DROP FUNCTION IF EXISTS `sf_AttachmentInsert`;

DELIMITER $$

/*!50003 SET @TEMP_SQL_MODE=@@SQL_MODE, SQL_MODE='STRICT_TRANS_TABLES,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ $$
CREATE FUNCTION `sf_AttachmentInsert`(who BIGINT(20) UNSIGNED, attachment BIGINT(20) UNSIGNED, piece BIGINT(20) UNSIGNED, mod_line CHAR(96) CHARSET utf8, mod_value INT(11), most INT(11) UNSIGNED, again TINYINT(1)) RETURNS bigint(20) SQL SECURITY INVOKER
BEGIN

--
-- Puts an attachment on a piece of clothes or armor (KNOWN_ISSUES #167): the attachment is gone, one of its
-- skill mods is on the piece, and one socket is filled. All of it or nothing: a function is part of its caller's
-- transaction.
--
-- mod_line, mod_value: the one of its mods that the zone has chosen (Common/WornMods.h), as in item_attributes. most:
-- how many different ones a piece can have. again: asked once more because the first answer was lost.
--
-- Returns 1 or, with nothing changed,
--  -1 no such attachment, or it hasn't got that mod      -2 no such piece
--  -3 it doesn't go onto that (attachment_fits)          -4 no socket is free
--  -5 it wouldn't get better by it, or has `most` already
-- -12 the attachment isn't with him, or the piece neither with him nor worn
--
-- Both things and the bags they are in are locked before the first read without a lock, both in the order of their
-- ids: two that are after the same things wait for each other and don't stand in each other's way. Whatever
-- changes sockets or mods comes this way, so their lines need no lock of their own.
--

  DECLARE gem_type INT DEFAULT NULL;
  DECLARE gem_holder BIGINT(20) UNSIGNED DEFAULT NULL;
  DECLARE piece_type INT DEFAULT NULL;
  DECLARE piece_holder BIGINT(20) UNSIGNED DEFAULT NULL;
  DECLARE carried INT DEFAULT 0;
  DECLARE mod_id INT DEFAULT NULL;
  DECLARE offered INT DEFAULT NULL;
  DECLARE has INT DEFAULT NULL;
  DECLARE has_line BIGINT(20) UNSIGNED DEFAULT NULL;
  DECLARE mods INT DEFAULT 0;
  DECLARE sockets INT DEFAULT 0;
  DECLARE sockets_line BIGINT(20) UNSIGNED DEFAULT NULL;

  -- a missing row leaves the variable as it was
  DECLARE CONTINUE HANDLER FOR NOT FOUND BEGIN END;

  IF attachment < piece THEN
    SELECT i.item_type, i.parent_id INTO gem_type, gem_holder FROM items i WHERE i.id = attachment FOR UPDATE;
    SELECT i.item_type, i.parent_id INTO piece_type, piece_holder FROM items i WHERE i.id = piece FOR UPDATE;
  ELSE
    SELECT i.item_type, i.parent_id INTO piece_type, piece_holder FROM items i WHERE i.id = piece FOR UPDATE;
    SELECT i.item_type, i.parent_id INTO gem_type, gem_holder FROM items i WHERE i.id = attachment FOR UPDATE;
  END IF;
  IF gem_type IS NOT NULL AND piece_type IS NOT NULL THEN
    SET carried = sf_SliceCarried(who, gem_holder) AND (piece_holder = who OR sf_SliceCarried(who, piece_holder));
  END IF;

  SELECT a.id INTO mod_id FROM attributes a WHERE a.name = CONVERT(mod_line USING utf8) COLLATE utf8_general_ci AND a.internal = 0;
  SELECT CAST(v.value AS SIGNED) INTO offered FROM item_attributes v WHERE v.item_id = attachment AND v.attribute_id = mod_id LIMIT 1;
  SELECT v.id, CAST(v.value AS SIGNED) INTO has_line, has FROM item_attributes v WHERE v.item_id = piece AND v.attribute_id = mod_id LIMIT 1;
  SELECT v.id, IF(v.value REGEXP '^[0-9]+$', CAST(v.value AS SIGNED), 0) INTO sockets_line, sockets FROM item_attributes v
    INNER JOIN attributes a ON (a.id = v.attribute_id) WHERE v.item_id = piece AND a.name = 'sockets' LIMIT 1;
  SELECT COUNT(*) INTO mods FROM item_attributes v INNER JOIN attributes a ON (a.id = v.attribute_id)
    WHERE v.item_id = piece AND a.name LIKE 'cat\_skill\_mod\_bonus.%';

  IF gem_type IS NULL AND again = 1 AND has = mod_value AND (piece_holder = who OR sf_SliceCarried(who, piece_holder)) THEN
    RETURN 1;
  ELSEIF gem_type IS NULL OR offered IS NULL OR offered <> mod_value THEN
    RETURN -1;
  ELSEIF piece_type IS NULL THEN
    RETURN -2;
  ELSEIF NOT EXISTS (SELECT 1 FROM attachment_fits f WHERE f.item_type_id = piece_type AND f.attachment_type = gem_type) THEN
    RETURN -3;
  ELSEIF carried = 0 THEN
    RETURN -12;
  ELSEIF sockets < 1 THEN
    RETURN -4;
  ELSEIF mod_value < 1 OR mod_value <= IFNULL(has, 0) OR (has IS NULL AND mods >= most) THEN
    RETURN -5;
  END IF;

  IF has_line IS NOT NULL THEN
    UPDATE item_attributes v SET v.value = mod_value WHERE v.id = has_line;
  ELSE
    -- one line, by its values: an INSERT ... SELECT would keep the table's counter to itself until all of this is done
    SELECT IFNULL(MAX(v.`order`), 0) + 1 INTO mods FROM item_attributes v WHERE v.item_id = piece;
    INSERT INTO item_attributes (item_id, attribute_id, value, `order`) VALUES (piece, mod_id, mod_value, mods);
  END IF;
  UPDATE item_attributes v SET v.value = sockets - 1 WHERE v.id = sockets_line;
  DELETE FROM items WHERE id = attachment;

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
