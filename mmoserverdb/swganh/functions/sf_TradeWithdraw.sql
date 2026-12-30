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
-- Definition of function `sf_TradeWithdraw`
--

DROP FUNCTION IF EXISTS `sf_TradeWithdraw`;

DELIMITER $$

CREATE FUNCTION `sf_TradeWithdraw`(listing BIGINT(20) UNSIGNED, who BIGINT(20) UNSIGNED) RETURNS bigint(20) SQL SECURITY INVOKER
BEGIN

--
-- Takes a listing or an offer back: the thing stays at its place and waits
-- there for its owner (type 2, sf_TradeFetch). Bids on it are gone; the highest
-- bidder is in the line of the trade log (bidder_id) and gets back what was held for him.
--
-- Returns the id of that line, or, with nothing changed,
--  -1 no such listing    -2 it has ended, or was sold or taken back already
--  -3 somebody else's
--
-- Order of the locks: see sf_TradeList.
--

  DECLARE sale_type INT DEFAULT NULL;
  DECLARE owner BIGINT(20) UNSIGNED DEFAULT NULL;
  DECLARE bidder BIGINT(20) UNSIGNED DEFAULT 0;
  DECLARE bank BIGINT DEFAULT NULL;
  DECLARE clock BIGINT DEFAULT NULL;
  DECLARE days INT DEFAULT NULL;
  DECLARE line BIGINT DEFAULT NULL;
  DECLARE keeper BIGINT(20) UNSIGNED DEFAULT NULL;

  -- a missing row leaves the variable as it was
  DECLARE CONTINUE HANDLER FOR NOT FOUND BEGIN END;

  SELECT a.type, a.owner_id, a.bidder_id INTO sale_type, owner, bidder FROM commerce_auction a WHERE a.auction_id = listing FOR UPDATE;

  -- an offer can be taken back, and the vendor's owner can reject it
  IF sale_type = 4 THEN
    SELECT v.owner_id INTO keeper FROM commerce_auction a INNER JOIN vendors v ON (v.id = a.bazaar_id) WHERE a.auction_id = listing;
  END IF;
  IF sale_type IS NULL THEN
    RETURN -1;
  ELSEIF NOT (owner <=> who) AND NOT (keeper <=> who) THEN
    RETURN -3;
  ELSEIF sale_type NOT IN (0, 1, 4) THEN
    RETURN -2;
  END IF;

  IF bidder > 0 THEN
    SELECT b.credits INTO bank FROM banks b WHERE b.id = bidder + 4 FOR UPDATE;
  END IF;
  SELECT sf_TradeLog(IF(owner = who, 'withdraw', 'rejected'), listing, 0, 0, 0, 0, 0) INTO line;
  IF sale_type = 0 THEN
    DO sf_TradeRelease(listing);
  END IF;

  SELECT g.global_Tick_Count DIV 1000 INTO clock FROM galaxy g WHERE g.galaxy_id = 2;
  SELECT s.value INTO days FROM trade_settings s WHERE s.name = IF(sale_type = 4, 'offer_held_days', 'held_days');
  UPDATE commerce_auction a SET a.type = 2, a.start = clock + days * 86400, a.bidder_name = '' WHERE a.auction_id = listing;
  RETURN line;

END $$

DELIMITER ;
/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
