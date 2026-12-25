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
-- Definition of function `sf_TradeList`
--

DROP FUNCTION IF EXISTS `sf_TradeList`;

DELIMITER $$

/*!50003 SET @TEMP_SQL_MODE=@@SQL_MODE, SQL_MODE='STRICT_TRANS_TABLES,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ $$
CREATE FUNCTION `sf_TradeList`(thing BIGINT(20) UNSIGNED, thing_group INT(11), seller BIGINT(20) UNSIGNED, place BIGINT(20) UNSIGNED, sale_type INT(11), asked BIGINT(20), duration BIGINT(20), highlight INT(11), thing_category INT(11) UNSIGNED, thing_name TEXT CHARSET utf8, thing_text TEXT CHARSET utf8, thing_model TEXT CHARSET utf8, fee_cash INT(11), fee_bank INT(11)) RETURNS bigint(20) SQL SECURITY INVOKER
BEGIN

--
-- Puts a thing up at a bazaar terminal: fee, thing and listing in one step.
-- The listing has the thing's id.
--
-- thing_group: 7 an item, 8 a resource container (TangibleGroup).
-- sale_type: 0 auction, 1 for sale. duration: in seconds. An auction lasts auction_days_max
-- at most, and 24 hours and 60 minutes: the client's window has a slider for each.
-- thing_category: 0 takes the item type's.
-- fee_cash, fee_bank: what of the fee comes from the cash, what from the bank.
--
-- Returns the id of the line in trade_log, or, with nothing changed,
--  -1 no such thing            -4 no such terminal
--  -5 the price                -6 not enough credits for the fee
--  -9 too many listings       -10 something is in it
-- -11 the duration            -12 it isn't in the seller's inventory (or a bag there)
--
-- All sf_Trade functions lock in this order, so that they wait for each other
-- instead of blocking each other: listing, credits by rising id, thing. Tables
-- are read without a lock only after that: what was read before would be old.
-- Call them as a statement of their own: each is one transaction. If one fails
-- with an error, either all of it happened or nothing (a deadlock, now and then:
-- nothing), and calling it once more does nothing twice.
--

  DECLARE is_new INT DEFAULT 0;
  DECLARE refusal INT DEFAULT 0;
  DECLARE cash BIGINT DEFAULT NULL;
  DECLARE bank BIGINT DEFAULT NULL;
  DECLARE holder BIGINT(20) UNSIGNED DEFAULT NULL;
  DECLARE above BIGINT(20) UNSIGNED DEFAULT NULL;
  DECLARE thing_type INT DEFAULT NULL;
  DECLARE family INT DEFAULT NULL;
  DECLARE depth INT DEFAULT 0;
  DECLARE in_crate INT DEFAULT 0;
  DECLARE region INT DEFAULT NULL;
  DECLARE planet INT DEFAULT NULL;
  DECLARE inside INT DEFAULT 0;
  DECLARE listings INT DEFAULT 0;
  DECLARE highest BIGINT DEFAULT 20000;
  DECLARE places INT DEFAULT 25;
  DECLARE clock BIGINT DEFAULT NULL;
  DECLARE shortest BIGINT DEFAULT NULL;
  DECLARE longest BIGINT DEFAULT NULL;
  DECLARE line BIGINT DEFAULT NULL;

  -- a missing row leaves the variable as it was
  DECLARE CONTINUE HANDLER FOR NOT FOUND BEGIN END;

--
-- The listing first. Type 9 is only there while this function runs. A listing
-- that is there already belongs to a thing that isn't at its place any more, or
-- the check of the inventory below refuses.
--

  INSERT INTO commerce_auction (auction_id, owner_id, bazaar_id, type, start, premium, category, itemtype, price, name, description, region_id, bidder_name, planet_id, object_string)
    VALUES (thing, seller, place, 9, 0, 0, 0, thing_group, 0, '', '', 0, '', 0, '')
    ON DUPLICATE KEY UPDATE auction_id = thing;
  SELECT a.type = 9 INTO is_new FROM commerce_auction a WHERE a.auction_id = thing FOR UPDATE;

  -- also keeps two listings of one seller apart: they are counted below
  SELECT i.credits INTO cash FROM inventories i WHERE i.id = seller + 1 FOR UPDATE;
  SELECT b.credits INTO bank FROM banks b WHERE b.id = seller + 4 FOR UPDATE;

  checks: BEGIN

    IF thing_group = 7 THEN
      SELECT i.parent_id, i.item_type, i.item_family INTO holder, thing_type, family FROM items i WHERE i.id = thing FOR UPDATE;
    ELSEIF thing_group = 8 THEN
      SELECT r.parent_id INTO holder FROM resource_containers r WHERE r.id = thing FOR UPDATE;
    END IF;
    IF holder IS NULL THEN
      SET refusal = -1;
      LEAVE checks;
    END IF;

    -- In the inventory, in a bag there or in the bag on the back. What is in a
    -- factory crate (family 30) goes with the crate only.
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

    IF NOT (fee_cash >= 0 AND fee_bank >= 0 AND cash >= fee_cash AND bank >= fee_bank) OR (fee_cash + fee_bank + cash + bank) IS NULL THEN
      SET refusal = -6;
      LEAVE checks;
    END IF;

    SELECT b.region_id, b.planet_id INTO region, planet FROM commerce_bazaar b WHERE b.bazaar_id = place LIMIT 1;
    IF region IS NULL THEN
      SET refusal = -4;
      LEAVE checks;
    END IF;

    SELECT CAST(c.value AS SIGNED) INTO highest FROM config_server c INNER JOIN config_server_attributes ca ON (ca.id = c.config_attributes_id)
      WHERE ca.attribute = 'Server_Bazaar_MaxPrice' AND c.server_name = 'all' LIMIT 1;
    IF asked IS NULL OR asked < 0 OR asked > highest THEN
      SET refusal = -5;
      LEAVE checks;
    END IF;

    SELECT s.value * 3600 INTO shortest FROM trade_settings s WHERE s.name = 'sale_hours_min';
    SELECT s.value * 86400 + IF(sale_type = 0, 90000, 0) INTO longest FROM trade_settings s WHERE s.name = IF(sale_type = 0, 'auction_days_max', 'sale_days_max');
    IF sale_type IS NULL OR sale_type NOT IN (0, 1) OR duration IS NULL OR duration < shortest OR duration > longest THEN
      SET refusal = -11;
      LEAVE checks;
    END IF;

    SELECT (SELECT COUNT(*) FROM items i WHERE i.parent_id = thing) + (SELECT COUNT(*) FROM resource_containers r WHERE r.parent_id = thing) INTO inside;
    IF inside > 0 AND thing_group = 7 AND family <> 30 THEN
      SET refusal = -10;
      LEAVE checks;
    END IF;

    -- what waits to be fetched at a terminal takes a place too, what is at vendors doesn't
    SELECT CAST(c.value AS SIGNED) INTO places FROM config_server c INNER JOIN config_server_attributes ca ON (ca.id = c.config_attributes_id)
      WHERE ca.attribute = 'Server_Bazaar_MaxListing' AND c.server_name = 'all' LIMIT 1;
    SELECT COUNT(*) INTO listings FROM commerce_auction a
      WHERE a.owner_id = seller AND a.auction_id <> thing AND (a.type = 4 OR (a.type IN (0, 1, 2) AND a.place_kind = 0));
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

  -- The rows are locked: what was checked still holds.
  UPDATE inventories i SET i.credits = i.credits - fee_cash WHERE i.id = seller + 1;
  UPDATE banks b SET b.credits = b.credits - fee_bank WHERE b.id = seller + 4;

  IF thing_group = 7 THEN
    UPDATE items i SET i.parent_id = place WHERE i.id = thing;
    IF thing_category = 0 THEN
      SELECT t.bazaar_category INTO thing_category FROM item_types t WHERE t.id = thing_type;
    END IF;
  ELSE
    UPDATE resource_containers r SET r.parent_id = place WHERE r.id = thing;
  END IF;

  SELECT g.global_Tick_Count DIV 1000 INTO clock FROM galaxy g WHERE g.galaxy_id = 2;
  UPDATE commerce_auction a
     SET a.owner_id = seller, a.bazaar_id = place, a.place_kind = 0, a.type = sale_type, a.listed_at = clock, a.start = clock + duration, a.purge_at = NULL,
         a.premium = highlight, a.category = thing_category, a.itemtype = thing_group, a.price = asked,
         a.name = LEFT(thing_name, 128), a.description = LEFT(thing_text, 1024), a.object_string = thing_model,
         a.region_id = region, a.planet_id = planet, a.bidder_name = ''
   WHERE a.auction_id = thing;

  RETURN sf_TradeLog('list', thing, seller, 0, fee_cash, fee_bank, fee_cash + fee_bank);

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
