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
-- Definition of function `sf_TradeLog`
--

DROP FUNCTION IF EXISTS `sf_TradeLog`;

DELIMITER $$

CREATE FUNCTION `sf_TradeLog`(what CHAR(16) CHARSET utf8, listing BIGINT(20) UNSIGNED, payer BIGINT(20) UNSIGNED, payee BIGINT(20) UNSIGNED, paid_cash INT(11), paid_bank INT(11), paid_fee INT(11)) RETURNS bigint(20) SQL SECURITY INVOKER
BEGIN

--
-- Writes a line of the trade log about a listing, as the listing is now. Only
-- called by the other sf_Trade functions, which have locked it, and in the same
-- transaction as what it tells of. Who has to be told of it is noted in trade_mails:
-- the owner, the buyer and the highest bidder. The ChatServer writes the mails
-- (sf_TradeMail).
--
-- When the bidding ends without a winner, the line also has what the highest bidder gets
-- back (payee_id, fee); sf_TradeRelease gives it to him.
--
-- Returns the line's id.
--

  DECLARE bidder_id BIGINT(20) UNSIGNED DEFAULT 0;
  DECLARE line BIGINT(20) UNSIGNED;

  -- a missing row leaves the variable as it was
  DECLARE CONTINUE HANDLER FOR NOT FOUND BEGIN END;

  SELECT a.bidder_id INTO bidder_id FROM commerce_auction a WHERE a.auction_id = listing;
  IF bidder_id > 0 AND what IN ('withdraw', 'ended', 'missing') THEN
    SELECT h.bidder_id, h.held INTO payee, paid_fee FROM commerce_bidhistory h WHERE h.auction_id = listing AND h.held > 0;
  END IF;

  INSERT INTO trade_log (action, listing_id, item_group, name, place_id, place_kind, owner_id, bidder_id, price, payer_id, payee_id, from_cash, from_bank, fee)
    SELECT what, a.auction_id, a.itemtype, a.name, a.bazaar_id, a.place_kind, a.owner_id, bidder_id, a.price, payer, payee, paid_cash, paid_bank, paid_fee
      FROM commerce_auction a WHERE a.auction_id = listing;

  SET line = LAST_INSERT_ID();
  -- What is taken back or not sold at a vendor only goes to its owner's stockroom.
  -- An offer that nobody wants goes to nobody's stockroom: who made it is told.
  IF what IN ('buy', 'won', 'expired', 'rejected') OR (what = 'ended' AND EXISTS (SELECT 1 FROM commerce_auction a WHERE a.auction_id = listing AND a.type = 4)) OR (what IN ('withdraw', 'ended') AND (SELECT l.place_kind FROM trade_log l WHERE l.id = line) = 0) THEN
    INSERT IGNORE INTO trade_mails (log_id, receiver_id) SELECT l.id, l.owner_id FROM trade_log l WHERE l.id = line;
    IF payer > 0 THEN
      INSERT IGNORE INTO trade_mails (log_id, receiver_id) VALUES (line, payer);
    END IF;
  END IF;
  IF bidder_id > 0 AND what IN ('withdraw', 'ended', 'missing') THEN
    INSERT IGNORE INTO trade_mails (log_id, receiver_id) VALUES (line, bidder_id);
  ELSEIF what = 'outbid' THEN
    INSERT IGNORE INTO trade_mails (log_id, receiver_id) VALUES (line, payee);
  END IF;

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
