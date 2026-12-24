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
-- Definition of function `sf_VendorSell`
--

DROP FUNCTION IF EXISTS `sf_VendorSell`;

DELIMITER $$

/*!50003 SET @TEMP_SQL_MODE=@@SQL_MODE, SQL_MODE='STRICT_TRANS_TABLES,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ $$
CREATE FUNCTION `sf_VendorSell`(thing BIGINT(20) UNSIGNED, thing_group INT(11), seller BIGINT(20) UNSIGNED, vendor BIGINT(20) UNSIGNED, asked BIGINT(20), thing_category INT(11) UNSIGNED, thing_name TEXT CHARSET utf8, thing_text TEXT CHARSET utf8, thing_model TEXT CHARSET utf8, from_stock INT(11)) RETURNS bigint(20) SQL SECURITY INVOKER
BEGIN

--
-- Puts a thing up for sale at one's own vendor, out of the inventory (from_stock 0) or out
-- of the stockroom of the same vendor (1). It costs nothing. How long is the server's to
-- say (sale_days_max). The listing has the thing's id.
--
-- thing_group: 7 an item, 8 a resource container (TangibleGroup).
-- thing_category: 0 takes the item type's. Out of the stockroom the thing keeps category,
-- name and model.
--
-- Full bags are allowed. What is in one counts to the seller's limit, the bag doesn't; an
-- empty one counts 1 (patch notes, 2 September 2004). The limit is one for all his
-- vendors, for what is for sale (patch notes, 31 August 2004).
--
-- Returns the id of the line in trade_log, or, with nothing changed,
--  -1 no such thing                       -3 somebody else's vendor
--  -4 no such vendor, not initialized, or the goods are at another one
--  -5 the price                          -12 it isn't in the seller's inventory (or a bag there)
-- -14 he has more vendors than he may    -15 more things for sale than he may
-- -16 the vendor is deactivated
--
-- Order of the locks: listing, vendor, credits by rising id, thing (see sf_TradeList).
--

  DECLARE is_new INT DEFAULT 0;
  DECLARE sale_type INT DEFAULT NULL;
  DECLARE held_for BIGINT(20) UNSIGNED DEFAULT NULL;
  DECLARE lies_at BIGINT(20) UNSIGNED DEFAULT NULL;
  DECLARE refusal INT DEFAULT 0;
  DECLARE keeper BIGINT(20) UNSIGNED DEFAULT NULL;
  DECLARE now_state INT DEFAULT NULL;
  DECLARE left_condition INT DEFAULT NULL;
  DECLARE was_warned INT DEFAULT 0;
  DECLARE region INT DEFAULT 0;
  DECLARE planet INT DEFAULT 0;
  DECLARE pockets BIGINT(20) UNSIGNED DEFAULT NULL;
  DECLARE holder BIGINT(20) UNSIGNED DEFAULT NULL;
  DECLARE above BIGINT(20) UNSIGNED DEFAULT NULL;
  DECLARE thing_type INT DEFAULT NULL;
  DECLARE family INT DEFAULT 0;
  DECLARE depth INT DEFAULT 0;
  DECLARE in_crate INT DEFAULT 0;
  DECLARE counts_as INT DEFAULT 1;
  DECLARE vendors_max INT DEFAULT 0;
  DECLARE goods_max INT DEFAULT 0;
  DECLARE owned INT DEFAULT 0;
  DECLARE for_sale INT DEFAULT 0;
  DECLARE highest BIGINT DEFAULT NULL;
  DECLARE days INT DEFAULT NULL;
  DECLARE clock BIGINT DEFAULT NULL;
  DECLARE line BIGINT DEFAULT NULL;

  -- a missing row leaves the variable as it was
  DECLARE CONTINUE HANDLER FOR NOT FOUND BEGIN END;

  -- Type 9 is only there while this function runs. A listing that is there already belongs
  -- to the stockroom, or to a thing that isn't at its place any more.
  INSERT INTO commerce_auction (auction_id, owner_id, bazaar_id, type, start, premium, category, itemtype, price, name, description, region_id, bidder_name, planet_id, object_string, place_kind)
    SELECT thing, seller, vendor, 9, 0, 0, 0, thing_group, 0, '', '', 0, '', 0, '', 1 FROM DUAL WHERE from_stock = 0
    ON DUPLICATE KEY UPDATE auction_id = thing;
  SELECT a.type, a.owner_id, a.bazaar_id, a.itemtype INTO sale_type, held_for, lies_at, thing_group FROM commerce_auction a WHERE a.auction_id = thing FOR UPDATE;
  SET is_new = IFNULL(sale_type = 9, 0);

  SELECT v.owner_id, v.state, v.vendor_condition, v.warned, v.region_id, v.planet_id INTO keeper, now_state, left_condition, was_warned, region, planet
    FROM vendors v WHERE v.id = vendor FOR UPDATE;

  -- also keeps two sales of one seller apart: his goods are counted below
  SELECT i.id INTO pockets FROM inventories i WHERE i.id = seller + 1 FOR UPDATE;

  checks: BEGIN

    IF now_state IS NULL OR now_state <> 2 THEN
      SET refusal = -4;
      LEAVE checks;
    ELSEIF keeper <> seller THEN
      SET refusal = -3;
      LEAVE checks;
    ELSEIF left_condition = 0 THEN
      SET refusal = -16;
      LEAVE checks;
    END IF;

    IF from_stock = 1 AND (sale_type IS NULL OR sale_type <> 2 OR held_for <> seller) THEN
      SET refusal = -1;
      LEAVE checks;
    ELSEIF from_stock = 1 AND lies_at <> vendor THEN
      SET refusal = -4;
      LEAVE checks;
    END IF;

    IF thing_group = 7 THEN
      SELECT i.parent_id, i.item_type, i.item_family INTO holder, thing_type, family FROM items i WHERE i.id = thing FOR UPDATE;
    ELSEIF thing_group = 8 THEN
      SELECT r.parent_id INTO holder FROM resource_containers r WHERE r.id = thing FOR UPDATE;
    END IF;
    IF holder IS NULL OR family = 32 OR pockets IS NULL THEN
      SET refusal = -1;
      LEAVE checks;
    ELSEIF from_stock = 1 AND holder <> vendor THEN
      SET refusal = -1;
      LEAVE checks;
    END IF;

    -- In the inventory, in a bag there or in the bag on the back. What is in a
    -- factory crate (family 30) goes with the crate only.
    climb: WHILE from_stock = 0 AND holder <> seller + 1 DO
      SET depth = depth + 1, above = NULL;
      SELECT i.parent_id, i.item_family = 30 INTO above, in_crate FROM items i WHERE i.id = holder FOR UPDATE;
      IF above IS NULL OR in_crate = 1 OR depth > 5 THEN
        SET refusal = -12;
        LEAVE checks;
      END IF;
      IF above = seller THEN
        LEAVE climb;
      END IF;
      SET holder = above;
    END WHILE;

    SELECT s.value INTO highest FROM trade_settings s WHERE s.name = 'vendor_price_max';
    IF asked IS NULL OR asked < 1 OR asked > highest THEN
      SET refusal = -5;
      LEAVE checks;
    END IF;

    IF family <> 30 THEN
      SET counts_as = GREATEST(1, sf_ContentsOf(thing));
    END IF;

    -- skill mods: 29 manage_vendor, 31 vendor_item_limit
    SELECT IFNULL(SUM(IF(m.skillmod_id = 29, m.value, 0)), 0), IFNULL(SUM(IF(m.skillmod_id = 31, m.value, 0)), 0) INTO vendors_max, goods_max
      FROM character_skills c INNER JOIN skills_skillmods m ON (m.skill_id = c.skill_id)
      WHERE c.character_id = seller AND m.skillmod_id IN (29, 31);
    SELECT COUNT(*) INTO owned FROM vendors v WHERE v.owner_id = seller AND v.state < 3;
    IF owned > vendors_max THEN
      SET refusal = -14;
      LEAVE checks;
    END IF;
    SELECT IFNULL(SUM(a.goods), 0) INTO for_sale FROM commerce_auction a WHERE a.owner_id = seller AND a.type = 1 AND a.place_kind = 1;
    IF for_sale + counts_as > goods_max THEN
      SET refusal = -15;
    END IF;

  END checks;

  IF refusal < 0 THEN
    IF is_new = 1 THEN
      DELETE FROM commerce_auction WHERE auction_id = thing;
    END IF;
    RETURN refusal;
  END IF;

  SELECT g.global_Tick_Count DIV 1000 INTO clock FROM galaxy g WHERE g.galaxy_id = 2;
  SELECT s.value INTO days FROM trade_settings s WHERE s.name = 'sale_days_max';

  IF from_stock = 0 THEN
    IF is_new = 0 THEN
      SELECT sf_TradeLog('missing', thing, 0, 0, 0, 0, 0) INTO line;
      DELETE FROM commerce_bidhistory WHERE auction_id = thing;
    END IF;
    IF thing_group = 7 THEN
      UPDATE items i SET i.parent_id = vendor WHERE i.id = thing;
      IF thing_category = 0 THEN
        SELECT t.bazaar_category INTO thing_category FROM item_types t WHERE t.id = thing_type;
      END IF;
    ELSE
      UPDATE resource_containers r SET r.parent_id = vendor WHERE r.id = thing;
    END IF;
    UPDATE commerce_auction a
       SET a.owner_id = seller, a.bazaar_id = vendor, a.place_kind = 1, a.premium = 0, a.category = thing_category, a.itemtype = thing_group,
           a.name = LEFT(thing_name, 128), a.object_string = thing_model, a.region_id = region, a.planet_id = planet
     WHERE a.auction_id = thing;
  END IF;

  UPDATE commerce_auction a
     SET a.type = 1, a.listed_at = clock, a.start = clock + days * 86400, a.purge_at = NULL, a.price = asked, a.description = LEFT(thing_text, 1024),
         a.bidder_name = '', a.goods = counts_as
   WHERE a.auction_id = thing;

  UPDATE vendors v SET v.empty_since = NULL, v.warned = 0 WHERE v.id = vendor;
  IF was_warned > 0 THEN
    SELECT sf_VendorLog('vendor_back', vendor, 0, 0, 0, 0, 1) INTO line;
  END IF;

  RETURN sf_TradeLog('list', thing, 0, 0, 0, 0, 0);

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
