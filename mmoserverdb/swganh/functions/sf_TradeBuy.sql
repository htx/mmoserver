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
-- Definition of function `sf_TradeBuy`
--

DROP FUNCTION IF EXISTS `sf_TradeBuy`;

DELIMITER $$

/*!50003 SET @TEMP_SQL_MODE=@@SQL_MODE, SQL_MODE='STRICT_TRANS_TABLES,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ $$
CREATE FUNCTION `sf_TradeBuy`(listing BIGINT(20) UNSIGNED, buyer BIGINT(20) UNSIGNED, place BIGINT(20) UNSIGNED, price_seen BIGINT(20), from_cash INT(11), from_bank INT(11)) RETURNS bigint(20) SQL SECURITY INVOKER
BEGIN

--
-- Buys what is for sale: the credits go to the seller's bank, the thing stays
-- at its place and waits there for the buyer (type 2, sf_TradeFetch).
--
-- place: where the buyer stands. At a vendor it has to be that vendor; what is
-- at a bazaar terminal can be bought from any terminal.
-- price_seen: what the buyer was shown. from_cash, from_bank: how he pays it.
--
-- Returns the id of the line in trade_log, or, with no credits moved,
--  -1 no such listing          -2 not for sale (any more)
--  -3 the buyer's own          -4 can't be bought from here
--  -5 another price            -6 not enough credits
--  -7 the seller's bank is full
--  -8 the thing isn't at the place: the listing is taken off (type 3)
--
-- Order of the locks: see sf_TradeList.
--

  DECLARE sale_type INT DEFAULT NULL;
  DECLARE seller BIGINT(20) UNSIGNED DEFAULT NULL;
  DECLARE lies_at BIGINT(20) UNSIGNED DEFAULT NULL;
  DECLARE kind INT DEFAULT NULL;
  DECLARE asked BIGINT DEFAULT NULL;
  DECLARE ends BIGINT DEFAULT NULL;
  DECLARE thing_group INT DEFAULT NULL;
  DECLARE cash BIGINT DEFAULT NULL;
  DECLARE bank BIGINT DEFAULT NULL;
  DECLARE seller_bank BIGINT DEFAULT NULL;
  DECLARE holder BIGINT(20) UNSIGNED DEFAULT NULL;
  DECLARE clock BIGINT DEFAULT NULL;
  DECLARE days INT DEFAULT NULL;
  DECLARE line BIGINT DEFAULT NULL;

  -- a missing row leaves the variable as it was
  DECLARE CONTINUE HANDLER FOR NOT FOUND BEGIN END;

  SELECT a.type, a.owner_id, a.bazaar_id, a.place_kind, a.price, a.start, a.itemtype
    INTO sale_type, seller, lies_at, kind, asked, ends, thing_group
    FROM commerce_auction a WHERE a.auction_id = listing FOR UPDATE;

  IF sale_type IS NULL THEN
    RETURN -1;
  ELSEIF sale_type <> 1 THEN
    RETURN -2;
  ELSEIF seller = buyer THEN
    RETURN -3;
  ELSEIF NOT (price_seen <=> asked) OR NOT (from_cash >= 0 AND from_bank >= 0) OR NOT (from_cash + from_bank <=> asked) THEN
    RETURN -5;
  END IF;

  IF buyer < seller THEN
    SELECT i.credits INTO cash FROM inventories i WHERE i.id = buyer + 1 FOR UPDATE;
    SELECT b.credits INTO bank FROM banks b WHERE b.id = buyer + 4 FOR UPDATE;
    SELECT b.credits INTO seller_bank FROM banks b WHERE b.id = seller + 4 FOR UPDATE;
  ELSE
    SELECT b.credits INTO seller_bank FROM banks b WHERE b.id = seller + 4 FOR UPDATE;
    SELECT i.credits INTO cash FROM inventories i WHERE i.id = buyer + 1 FOR UPDATE;
    SELECT b.credits INTO bank FROM banks b WHERE b.id = buyer + 4 FOR UPDATE;
  END IF;

  IF thing_group = 8 THEN
    SELECT r.parent_id INTO holder FROM resource_containers r WHERE r.id = listing FOR UPDATE;
  ELSE
    SELECT i.parent_id INTO holder FROM items i WHERE i.id = listing FOR UPDATE;
  END IF;

  SELECT g.global_Tick_Count DIV 1000 INTO clock FROM galaxy g WHERE g.galaxy_id = 2;
  IF ends <= clock THEN
    RETURN -2;
  END IF;

  IF kind = 0 THEN
    IF NOT EXISTS (SELECT 1 FROM commerce_bazaar b WHERE b.bazaar_id = place) THEN
      RETURN -4;
    END IF;
  ELSEIF NOT (place <=> lies_at) THEN
    RETURN -4;
  END IF;

  IF NOT (holder <=> lies_at) THEN
    SELECT s.value INTO days FROM trade_settings s WHERE s.name = 'purge_days';
    SELECT sf_TradeLog('missing', listing, 0, 0, 0, 0, 0) INTO line;
    UPDATE commerce_auction a SET a.type = 3, a.purge_at = clock + days * 86400 WHERE a.auction_id = listing;
    RETURN -8;
  END IF;

  IF cash IS NULL OR bank IS NULL OR cash < from_cash OR bank < from_bank THEN
    RETURN -6;
  ELSEIF seller_bank IS NULL OR seller_bank + asked > 2147483647 THEN
    RETURN -7;
  END IF;

  -- The rows are locked: what was checked still holds.
  SELECT sf_TradeLog('buy', listing, buyer, seller, from_cash, from_bank, 0) INTO line;
  UPDATE inventories i SET i.credits = i.credits - from_cash WHERE i.id = buyer + 1;
  UPDATE banks b SET b.credits = b.credits - from_bank WHERE b.id = buyer + 4;
  UPDATE banks b SET b.credits = b.credits + asked WHERE b.id = seller + 4;

  SELECT s.value INTO days FROM trade_settings s WHERE s.name = 'held_days';
  UPDATE commerce_auction a SET a.owner_id = buyer, a.type = 2, a.start = clock + days * 86400, a.bidder_name = '' WHERE a.auction_id = listing;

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
