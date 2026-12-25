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
-- Definition of function `sf_TradeAward`
--

DROP FUNCTION IF EXISTS `sf_TradeAward`;

DELIMITER $$

/*!50003 SET @TEMP_SQL_MODE=@@SQL_MODE, SQL_MODE='STRICT_TRANS_TABLES,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ $$
CREATE FUNCTION `sf_TradeAward`(listing BIGINT(20) UNSIGNED) RETURNS bigint(20) SQL SECURITY INVOKER
BEGIN

--
-- Gives an auction that is over to its highest bidder: the price goes from what was held
-- for him to the seller's bank, the rest of it back to his own, and the thing waits for him
-- like something bought (type 2, sf_TradeFetch). Only called by sp_TradeExpire, which
-- has locked the listing.
--
-- Returns the id of the line in trade_log, or, with nothing changed,
--   0 nobody can get it: no bid, no such character any more, or the thing isn't at its place
--
-- Order of the locks: see sf_TradeList.
--

  DECLARE seller BIGINT(20) UNSIGNED DEFAULT NULL;
  DECLARE winner BIGINT(20) UNSIGNED DEFAULT 0;
  DECLARE lies_at BIGINT(20) UNSIGNED DEFAULT NULL;
  DECLARE thing_group INT DEFAULT NULL;
  DECLARE holder BIGINT(20) UNSIGNED DEFAULT NULL;
  DECLARE to_pay BIGINT DEFAULT NULL;
  DECLARE kept BIGINT DEFAULT 0;
  DECLARE clock BIGINT DEFAULT NULL;
  DECLARE days INT DEFAULT NULL;
  DECLARE locked BIGINT DEFAULT NULL;
  DECLARE line BIGINT DEFAULT NULL;

  -- a missing row leaves the variable as it was
  DECLARE CONTINUE HANDLER FOR NOT FOUND BEGIN END;

  SELECT a.owner_id, a.bidder_id, a.bazaar_id, a.itemtype, a.price INTO seller, winner, lies_at, thing_group, to_pay
    FROM commerce_auction a WHERE a.auction_id = listing AND a.type = 0 FOR UPDATE;
  IF winner = 0 THEN
    RETURN 0;
  END IF;

  SELECT COUNT(*) INTO locked FROM banks b WHERE b.id IN (seller + 4, winner + 4) FOR UPDATE;
  IF thing_group = 8 THEN
    SELECT r.parent_id INTO holder FROM resource_containers r WHERE r.id = listing FOR UPDATE;
  ELSE
    SELECT i.parent_id INTO holder FROM items i WHERE i.id = listing FOR UPDATE;
  END IF;

  SELECT h.held INTO kept FROM commerce_bidhistory h WHERE h.auction_id = listing AND h.bidder_id = winner;
  IF NOT (holder <=> lies_at) OR kept < to_pay OR NOT EXISTS (SELECT 1 FROM characters c WHERE c.id = winner) THEN
    RETURN 0;
  END IF;

  SELECT sf_TradeLog('won', listing, winner, seller, 0, 0, kept - to_pay) INTO line;
  DO sf_TradePay(seller, to_pay);
  IF kept > to_pay THEN
    DO sf_TradePay(winner, kept - to_pay);
  END IF;
  DELETE FROM commerce_bidhistory WHERE auction_id = listing;

  SELECT g.global_Tick_Count DIV 1000 INTO clock FROM galaxy g WHERE g.galaxy_id = 2;
  SELECT s.value INTO days FROM trade_settings s WHERE s.name = 'held_days';
  UPDATE commerce_auction a SET a.owner_id = winner, a.type = 2, a.start = clock + days * 86400, a.bidder_id = 0, a.bidder_name = '' WHERE a.auction_id = listing;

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
