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
-- Definition of function `sf_VendorOffer`
--

DROP FUNCTION IF EXISTS `sf_VendorOffer`;

DELIMITER $$

-- Somebody offers a thing to a vendor's owner, for a price. As sf_VendorSell; the thing waits at the vendor for offer_days (trade_settings).
-- Returns the line in trade_log, or, with nothing changed, -1 no such thing, -4 no such vendor, -5 the price, -10 something is in it, -12 it isn't in his inventory,
-- -13 it is his own vendor, -16 it is deactivated, -9 too many listings.
CREATE FUNCTION `sf_VendorOffer`(thing BIGINT(20) UNSIGNED, thing_group INT(11), seller BIGINT(20) UNSIGNED, vendor BIGINT(20) UNSIGNED, asked BIGINT(20), thing_category INT(11) UNSIGNED,
  thing_name TEXT CHARSET utf8, thing_text TEXT CHARSET utf8, thing_model TEXT CHARSET utf8) RETURNS BIGINT(20) SQL SECURITY INVOKER
BEGIN
  DECLARE is_new INT DEFAULT 0;
  DECLARE refusal INT DEFAULT 0;
  DECLARE keeper BIGINT(20) UNSIGNED DEFAULT NULL;
  DECLARE now_state INT DEFAULT NULL;
  DECLARE left_condition INT DEFAULT NULL;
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
  DECLARE listings INT DEFAULT 0;
  DECLARE places INT DEFAULT 25;
  DECLARE highest BIGINT DEFAULT NULL;
  DECLARE days INT DEFAULT NULL;
  DECLARE clock BIGINT DEFAULT NULL;
  DECLARE line BIGINT DEFAULT NULL;
  DECLARE CONTINUE HANDLER FOR NOT FOUND BEGIN END;

  -- in the order in which all the others lock: listing, vendor, inventory, thing
  INSERT INTO commerce_auction (auction_id, owner_id, bazaar_id, type, start, premium, category, itemtype, price, name, description, region_id, bidder_name, planet_id, object_string, place_kind)
    VALUES (thing, seller, vendor, 9, 0, 0, 0, thing_group, 0, '', '', 0, '', 0, '', 1) ON DUPLICATE KEY UPDATE auction_id = thing;
  SELECT a.type = 9 INTO is_new FROM commerce_auction a WHERE a.auction_id = thing FOR UPDATE;
  SELECT v.owner_id, v.state, v.vendor_condition, v.region_id, v.planet_id INTO keeper, now_state, left_condition, region, planet FROM vendors v WHERE v.id = vendor FOR UPDATE;
  SELECT i.id INTO pockets FROM inventories i WHERE i.id = seller + 1 FOR UPDATE;

  checks: BEGIN
    IF now_state IS NULL OR now_state <> 2 THEN
      SET refusal = -4;
      LEAVE checks;
    ELSEIF keeper = seller THEN
      SET refusal = -13;
      LEAVE checks;
    ELSEIF left_condition = 0 THEN
      SET refusal = -16;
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
    END IF;
    climb: WHILE holder <> seller + 1 DO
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
    SELECT CAST(c.value AS SIGNED) INTO places FROM config_server c INNER JOIN config_server_attributes ca ON (ca.id = c.config_attributes_id)
      WHERE ca.attribute = 'Server_Bazaar_MaxListing' AND c.server_name = 'all' LIMIT 1;
    SELECT COUNT(*) INTO listings FROM commerce_auction a WHERE a.owner_id = seller AND a.auction_id <> thing AND (a.type = 4 OR (a.type IN (0, 1, 2) AND a.place_kind = 0));
    IF listings >= places THEN
      SET refusal = -9;
    END IF;
  END checks;

  IF refusal < 0 THEN
    IF is_new = 1 THEN
      DELETE FROM commerce_auction WHERE auction_id = thing;
    END IF;
    RETURN refusal;
  END IF;

  IF is_new = 0 THEN
    SELECT sf_TradeLog('missing', thing, 0, 0, 0, 0, 0) INTO line;
    DO sf_TradeRelease(thing);
  END IF;
  SELECT g.global_Tick_Count DIV 1000 INTO clock FROM galaxy g WHERE g.galaxy_id = 2;
  SELECT s.value INTO days FROM trade_settings s WHERE s.name = 'offer_days';
  IF thing_group = 7 THEN
    UPDATE items i SET i.parent_id = vendor WHERE i.id = thing;
    IF thing_category = 0 THEN
      SELECT t.bazaar_category INTO thing_category FROM item_types t WHERE t.id = thing_type;
    END IF;
  ELSE
    UPDATE resource_containers r SET r.parent_id = vendor WHERE r.id = thing;
  END IF;
  UPDATE commerce_auction a
     SET a.owner_id = seller, a.bazaar_id = vendor, a.place_kind = 1, a.type = 4, a.listed_at = clock, a.start = clock + days * 86400, a.purge_at = NULL, a.premium = 0,
         a.category = thing_category, a.itemtype = thing_group, a.price = asked, a.name = LEFT(thing_name, 128), a.description = LEFT(thing_text, 1024), a.object_string = thing_model,
         a.region_id = region, a.planet_id = planet, a.bidder_name = '', a.goods = counts_as
   WHERE a.auction_id = thing;
  RETURN sf_TradeLog('offer', thing, 0, 0, 0, 0, 0);
END $$

DELIMITER ;
/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
