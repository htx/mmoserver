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
-- Definition of function `sf_TradeBid`
--

DROP FUNCTION IF EXISTS `sf_TradeBid`;

DELIMITER $$

/*!50003 SET @TEMP_SQL_MODE=@@SQL_MODE, SQL_MODE='STRICT_TRANS_TABLES,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ $$
CREATE FUNCTION `sf_TradeBid`(listing BIGINT(20) UNSIGNED, bidder BIGINT(20) UNSIGNED, place BIGINT(20) UNSIGNED, offered BIGINT(20), highest_offer BIGINT(20), from_cash INT(11), from_bank INT(11), request_number BIGINT(20) UNSIGNED) RETURNS bigint(20) SQL SECURITY INVOKER
BEGIN

--
-- Bids at an auction. Whoever would go highest leads, the earlier one if two would go
-- equally high. The price is what he offered, or as much more as it takes to beat the
-- others (bid_step), but never more than he would pay.
--
-- What the leader would pay at most is held: it leaves his credits now, and goes to his
-- bank as soon as somebody else leads. So whoever wins has paid (sf_TradeAward). Nothing is
-- held for the others.
--
-- place: where he stands, any bazaar terminal.
-- offered: his bid. highest_offer: how far it may be raised.
-- from_cash, from_bank: how he pays what isn't held for him yet.
-- request_number: the same one a second time changes nothing.
--
-- Returns the id of the line in trade_log, or, with no credits moved,
--  -1 no such listing          -2 not an auction, or over
--  -3 his own                  -4 can't bid from here
--  -5 not a valid amount, or no more than is held for him already
--  -6 not enough credits
--  -8 the thing isn't at the place: the auction is taken off (type 3)
-- -17 somebody else would pay as much or more: that one leads, at a higher price
-- -18 more or less is held for him than he thought
--
-- Order of the locks: see sf_TradeList.
--

  DECLARE sale_type INT DEFAULT NULL;
  DECLARE seller BIGINT(20) UNSIGNED DEFAULT NULL;
  DECLARE lies_at BIGINT(20) UNSIGNED DEFAULT NULL;
  DECLARE now_price BIGINT DEFAULT NULL;
  DECLARE ends BIGINT DEFAULT NULL;
  DECLARE thing_group INT DEFAULT NULL;
  DECLARE leader BIGINT(20) UNSIGNED DEFAULT 0;
  DECLARE leader_most BIGINT DEFAULT 0;
  DECLARE leader_held BIGINT DEFAULT 0;
  DECLARE most BIGINT DEFAULT GREATEST(IFNULL(offered, 0), IFNULL(highest_offer, 0));
  DECLARE cash BIGINT DEFAULT NULL;
  DECLARE bank BIGINT DEFAULT NULL;
  DECLARE leader_bank BIGINT DEFAULT NULL;
  DECLARE holder BIGINT(20) UNSIGNED DEFAULT NULL;
  DECLARE clock BIGINT DEFAULT NULL;
  DECLARE highest BIGINT DEFAULT 20000;
  DECLARE step BIGINT DEFAULT 1;
  DECLARE days INT DEFAULT NULL;
  DECLARE his_name CHAR(64) CHARSET utf8 DEFAULT '';
  DECLARE line BIGINT DEFAULT NULL;

  -- a missing row leaves the variable as it was
  DECLARE CONTINUE HANDLER FOR NOT FOUND BEGIN END;

  SELECT a.type, a.owner_id, a.bazaar_id, a.price, a.start, a.itemtype, a.bidder_id
    INTO sale_type, seller, lies_at, now_price, ends, thing_group, leader
    FROM commerce_auction a WHERE a.auction_id = listing FOR UPDATE;

  IF leader > 0 AND leader < bidder THEN
    SELECT b.credits INTO leader_bank FROM banks b WHERE b.id = leader + 4 FOR UPDATE;
  END IF;
  SELECT i.credits INTO cash FROM inventories i WHERE i.id = bidder + 1 FOR UPDATE;
  SELECT b.credits INTO bank FROM banks b WHERE b.id = bidder + 4 FOR UPDATE;
  IF leader > bidder THEN
    SELECT b.credits INTO leader_bank FROM banks b WHERE b.id = leader + 4 FOR UPDATE;
  END IF;
  IF thing_group = 8 THEN
    SELECT r.parent_id INTO holder FROM resource_containers r WHERE r.id = listing FOR UPDATE;
  ELSE
    SELECT i.parent_id INTO holder FROM items i WHERE i.id = listing FOR UPDATE;
  END IF;

  -- done already, its answer was lost
  SELECT l.id INTO line FROM trade_log l WHERE l.listing_id = listing AND l.action = 'bid' AND l.request = request_number AND l.payer_id = bidder LIMIT 1;
  IF line IS NOT NULL THEN
    RETURN line;
  END IF;

  SELECT g.global_Tick_Count DIV 1000 INTO clock FROM galaxy g WHERE g.galaxy_id = 2;
  IF sale_type IS NULL THEN
    RETURN -1;
  ELSEIF sale_type <> 0 OR ends <= clock THEN
    RETURN -2;
  ELSEIF seller = bidder THEN
    RETURN -3;
  ELSEIF NOT EXISTS (SELECT 1 FROM commerce_bazaar b WHERE b.bazaar_id = place) THEN
    RETURN -4;
  END IF;

  IF NOT (holder <=> lies_at) THEN
    SELECT s.value INTO days FROM trade_settings s WHERE s.name = 'purge_days';
    SELECT sf_TradeLog('missing', listing, 0, 0, 0, 0, 0) INTO line;
    DO sf_TradeRelease(listing);
    UPDATE commerce_auction a SET a.type = 3, a.purge_at = clock + days * 86400 WHERE a.auction_id = listing;
    RETURN -8;
  END IF;

  SELECT CAST(c.value AS SIGNED) INTO highest FROM config_server c INNER JOIN config_server_attributes ca ON (ca.id = c.config_attributes_id)
    WHERE ca.attribute = 'Server_Bazaar_MaxPrice' AND c.server_name = 'all' LIMIT 1;
  SELECT s.value INTO step FROM trade_settings s WHERE s.name = 'bid_step';
  SELECT h.proxy_bid, h.held INTO leader_most, leader_held FROM commerce_bidhistory h WHERE h.auction_id = listing AND h.bidder_id = leader;

  IF most < 1 OR most > highest THEN
    RETURN -5;
  ELSEIF leader = bidder AND most <= leader_most THEN
    RETURN -5;
  ELSEIF leader = 0 AND most < now_price THEN
    RETURN -5;
  ELSEIF leader NOT IN (0, bidder) AND most < now_price + step THEN
    RETURN -17;
  ELSEIF NOT (from_cash >= 0 AND from_bank >= 0) OR NOT (from_cash + from_bank <=> most - IF(leader = bidder, leader_held, 0)) THEN
    RETURN -18;
  ELSEIF cash IS NULL OR bank IS NULL OR cash < from_cash OR bank < from_bank THEN
    RETURN -6;
  END IF;

  SELECT c.firstname INTO his_name FROM characters c WHERE c.id = bidder;
  INSERT INTO commerce_bidhistory (auction_id, bidder_id, bidder_name, proxy_bid, max_bid, held) VALUES (listing, bidder, his_name, most, most, 0)
    ON DUPLICATE KEY UPDATE proxy_bid = most, max_bid = most;

  IF leader NOT IN (0, bidder) AND most <= leader_most THEN
    SET now_price = LEAST(most + step, leader_most);
    UPDATE commerce_bidhistory h SET h.max_bid = now_price WHERE h.auction_id = listing AND h.bidder_id = leader;
    UPDATE commerce_auction a SET a.price = now_price WHERE a.auction_id = listing;
    RETURN -17;
  END IF;

  -- He leads. Raising his own bid leaves the price as it is.
  IF leader <> bidder THEN
    SET now_price = LEAST(most, GREATEST(1, IFNULL(offered, 0), IF(leader = 0, now_price, leader_most + step)));
  END IF;

  UPDATE inventories i SET i.credits = i.credits - from_cash WHERE i.id = bidder + 1;
  UPDATE banks b SET b.credits = b.credits - from_bank WHERE b.id = bidder + 4;
  UPDATE commerce_bidhistory h SET h.max_bid = now_price, h.held = most WHERE h.auction_id = listing AND h.bidder_id = bidder;
  UPDATE commerce_auction a SET a.price = now_price, a.bidder_id = bidder, a.bidder_name = his_name WHERE a.auction_id = listing;

  IF leader NOT IN (0, bidder) THEN
    DO sf_TradePay(leader, leader_held);
    UPDATE commerce_bidhistory h SET h.max_bid = h.proxy_bid, h.held = 0 WHERE h.auction_id = listing AND h.bidder_id = leader;
    DO sf_TradeLog('outbid', listing, 0, leader, 0, 0, leader_held);
  END IF;

  SELECT sf_TradeLog('bid', listing, bidder, 0, from_cash, from_bank, 0) INTO line;
  UPDATE trade_log l SET l.request = request_number WHERE l.id = line;

  RETURN line;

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
