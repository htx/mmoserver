-- Auctions at the bazaar with credits behind the bids, and a winner (docs/BAZAAR.md,
-- KNOWN_ISSUES #170).
--
-- What the highest bidder would pay at most is held from the moment he bids; when the time
-- is over the seller gets the price and he the thing. The functions are the ones in
-- swganh/functions and swganh/procedures; they are here for databases that only get
-- their migrations.
--
-- Run it together with the ZoneServer and the ChatServer that go with it. The ones before
-- can't bid with it, everything else at the bazaar and at vendors works with them.
--
-- Auctions that run go on until their time is over. Bids made before cost nothing, so none
-- of them can win: their bidders get the mail that they were outbid, and the auctions
-- ask for the price they began with again, as far as trade_log has it.
-- Safe to run twice.
USE swganh;

ALTER TABLE commerce_auction
  ADD COLUMN IF NOT EXISTS bidder_id BIGINT(20) UNSIGNED NOT NULL DEFAULT 0 COMMENT 'type 0: who leads, what he pays at most is held for him; 0 nobody';

ALTER TABLE commerce_bidhistory
  ADD COLUMN IF NOT EXISTS bidder_id BIGINT(20) UNSIGNED NOT NULL DEFAULT 0 AFTER auction_id,
  ADD COLUMN IF NOT EXISTS held INT(10) UNSIGNED NOT NULL DEFAULT 0 COMMENT 'credits taken from him for this bid: proxy_bid of the one who leads, 0 of all others',
  MODIFY COLUMN proxy_bid INT(10) UNSIGNED NOT NULL DEFAULT 0 COMMENT 'what he would pay at most',
  MODIFY COLUMN max_bid INT(10) UNSIGNED NOT NULL DEFAULT 0 COMMENT 'what he bids now';

ALTER TABLE trade_log
  ADD COLUMN IF NOT EXISTS request BIGINT(20) UNSIGNED NOT NULL DEFAULT 0 COMMENT 'bid: the zone''s number for it, so that it isn''t carried out twice',
  MODIFY COLUMN action ENUM('list', 'buy', 'withdraw', 'fetch', 'ended', 'expired', 'purged', 'closed', 'missing',
    'moved', 'destroyed', 'vendor_removed', 'vendor_evicted', 'vendor_deleted', 'vendor_warning', 'vendor_back', 'vendor_pay', 'vendor_take',
    'bid', 'outbid', 'won', 'refund') NOT NULL
    COMMENT 'ended: not sold in time; expired: not fetched in time; purged: deleted; closed: only the listing deleted; missing: the thing wasn''t at its place; moved: to a bazaar; destroyed: with its vendor; vendor_: about the vendor listing_id; bid: he leads, from_cash and from_bank are held; outbid: payee_id led before, fee went back to him; won: payer_id had the price held for him and got fee back; refund: the listing was gone',
  MODIFY COLUMN fee INT(10) UNSIGNED NOT NULL COMMENT 'list: of from_cash and from_bank; outbid, withdraw, ended, missing, refund: what payee_id got back that was held; won: what payer_id did';

-- What didn't fit into somebody's bank. sp_TradeExpire pays it when there is room.
CREATE TABLE IF NOT EXISTS trade_owed (
  character_id BIGINT(20) UNSIGNED NOT NULL PRIMARY KEY,
  credits BIGINT(20) UNSIGNED NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

INSERT IGNORE INTO trade_settings (name, value, source) VALUES
  ('bid_step', 1, 'swganh wiki, Bazaar (Game Mechanics): a proxy bids one credit higher');

START TRANSACTION;

UPDATE commerce_bidhistory h INNER JOIN characters c ON (c.firstname = h.bidder_name) SET h.bidder_id = c.id WHERE h.bidder_id = 0;
DELETE FROM commerce_bidhistory WHERE bidder_id = 0;

-- Who leads without anything held for him: only from before, the second time there is nobody.
SELECT IFNULL(MAX(id), 0) INTO @before FROM trade_log;
INSERT INTO trade_log (action, listing_id, item_group, name, place_id, place_kind, owner_id, bidder_id, price, payer_id, payee_id, from_cash, from_bank, fee)
  SELECT 'outbid', a.auction_id, a.itemtype, a.name, a.bazaar_id, a.place_kind, a.owner_id, 0, a.price, 0, c.id, 0, 0, 0
    FROM commerce_auction a INNER JOIN characters c ON (c.firstname = a.bidder_name)
   WHERE a.type = 0 AND a.bidder_id = 0 AND a.bidder_name <> '';
INSERT IGNORE INTO trade_mails (log_id, receiver_id) SELECT l.id, l.payee_id FROM trade_log l WHERE l.id > @before AND l.action = 'outbid';
UPDATE commerce_auction a
   SET a.price = IFNULL((SELECT l.price FROM trade_log l WHERE l.listing_id = a.auction_id AND l.action = 'list' ORDER BY l.id DESC LIMIT 1), a.price), a.bidder_name = ''
 WHERE a.type = 0 AND a.bidder_id = 0 AND a.bidder_name <> '';

COMMIT;

ALTER TABLE commerce_bidhistory DROP PRIMARY KEY, ADD PRIMARY KEY (auction_id, bidder_id);

-- bidding without credits, and taking an auction back without returning them
DROP FUNCTION IF EXISTS sf_BidAuction;
DROP FUNCTION IF EXISTS sf_BidUpdate;
DROP FUNCTION IF EXISTS sf_CancelLiveAuction;

SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='STRICT_TRANS_TABLES,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION';

DROP FUNCTION IF EXISTS `sf_TradePay`;

DELIMITER $$

CREATE FUNCTION `sf_TradePay`(who BIGINT(20) UNSIGNED, amount BIGINT(20)) RETURNS bigint(20) SQL SECURITY INVOKER
BEGIN

--
-- Credits into somebody's bank. What doesn't fit in there is kept in trade_owed and paid
-- later (sp_TradeExpire). Only called by the other sf_Trade functions, in the same
-- transaction as what it is for.
--
-- Returns how much went into the bank.
--

  DECLARE room BIGINT DEFAULT 0;

  -- a missing row leaves the variable as it was
  DECLARE CONTINUE HANDLER FOR NOT FOUND BEGIN END;

  SELECT 2147483647 - b.credits INTO room FROM banks b WHERE b.id = who + 4 FOR UPDATE;
  SET room = LEAST(room, amount);

  UPDATE banks b SET b.credits = b.credits + room WHERE b.id = who + 4;
  IF room < amount THEN
    INSERT INTO trade_owed (character_id, credits) VALUES (who, amount - room) ON DUPLICATE KEY UPDATE credits = credits + amount - room;
  END IF;

  RETURN room;

END $$

DELIMITER ;

DROP FUNCTION IF EXISTS `sf_TradeRelease`;

DELIMITER $$

CREATE FUNCTION `sf_TradeRelease`(listing BIGINT(20) UNSIGNED) RETURNS bigint(20) SQL SECURITY INVOKER
BEGIN

--
-- Ends the bidding on a listing without a winner: the highest bidder gets back what was
-- held for his bid, and all bids are gone. Only called by the other sf_Trade functions,
-- which have locked the listing and written the line of the trade log (it has whom the
-- credits went to and how many, see sf_TradeLog).
--
-- Returns how much was given back.
--

  DECLARE bidder BIGINT(20) UNSIGNED DEFAULT 0;
  DECLARE kept BIGINT DEFAULT 0;

  -- a missing row leaves the variable as it was
  DECLARE CONTINUE HANDLER FOR NOT FOUND BEGIN END;

  SELECT h.bidder_id, h.held INTO bidder, kept FROM commerce_bidhistory h WHERE h.auction_id = listing AND h.held > 0;
  IF kept > 0 THEN
    DO sf_TradePay(bidder, kept);
  END IF;

  DELETE FROM commerce_bidhistory WHERE auction_id = listing;
  UPDATE commerce_auction a SET a.bidder_id = 0, a.bidder_name = '' WHERE a.auction_id = listing;

  RETURN kept;

END $$

DELIMITER ;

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
  IF what IN ('buy', 'won', 'expired') OR (what IN ('withdraw', 'ended') AND (SELECT l.place_kind FROM trade_log l WHERE l.id = line) = 0) THEN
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

DROP FUNCTION IF EXISTS `sf_TradeBid`;

DELIMITER $$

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

DELIMITER ;

DROP FUNCTION IF EXISTS `sf_TradeAward`;

DELIMITER $$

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

DELIMITER ;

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

  -- a missing row leaves the variable as it was
  DECLARE CONTINUE HANDLER FOR NOT FOUND BEGIN END;

  SELECT a.type, a.owner_id, a.bidder_id INTO sale_type, owner, bidder FROM commerce_auction a WHERE a.auction_id = listing FOR UPDATE;

  IF sale_type IS NULL THEN
    RETURN -1;
  ELSEIF NOT (owner <=> who) THEN
    RETURN -3;
  ELSEIF sale_type NOT IN (0, 1, 4) THEN
    RETURN -2;
  END IF;

  IF bidder > 0 THEN
    SELECT b.credits INTO bank FROM banks b WHERE b.id = bidder + 4 FOR UPDATE;
  END IF;
  SELECT sf_TradeLog('withdraw', listing, 0, 0, 0, 0, 0) INTO line;
  IF sale_type = 0 THEN
    DO sf_TradeRelease(listing);
  END IF;

  SELECT g.global_Tick_Count DIV 1000 INTO clock FROM galaxy g WHERE g.galaxy_id = 2;
  SELECT s.value INTO days FROM trade_settings s WHERE s.name = IF(sale_type = 4, 'offer_held_days', 'held_days');
  UPDATE commerce_auction a SET a.type = 2, a.start = clock + days * 86400, a.bidder_name = '' WHERE a.auction_id = listing;
  RETURN line;

END $$

DELIMITER ;

DROP FUNCTION IF EXISTS `sf_TradeList`;

DELIMITER $$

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

DELIMITER ;

DROP FUNCTION IF EXISTS `sf_VendorSell`;

DELIMITER $$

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
      DO sf_TradeRelease(thing);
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

DELIMITER ;

DROP PROCEDURE IF EXISTS `sp_TradeExpire`;

DELIMITER $$

CREATE PROCEDURE `sp_TradeExpire`() SQL SECURITY INVOKER
BEGIN

--
-- What has run out of time, by the galaxy's clock; the ChatServer asks every few
-- seconds. At most 100 listings at a time, the rest with the next call. Each is a
-- transaction of its own: what goes wrong with one doesn't keep the others waiting,
-- and is tried again with the next call.
--
--  auction with a bid (0)                 -> waits for its winner (2)  'won', see sf_TradeAward
--  for sale or auction (0, 1), offer (4)  -> waits for its owner (2)   'ended'
--  not fetched in time (2)                -> gone for its owner (3)    'expired'
--  gone, and kept long enough (3)         -> thing and listing deleted 'purged',
--                                            only the listing if the thing lies
--                                            somewhere else             'closed'
--
-- Then what is owed to somebody (trade_owed) is paid, one at a time, as far as his bank has
-- room, and what was held for a bid on a listing that is gone goes back.
--
-- Returns the lines of the trade log for the first three: each of them once, also
-- when two calls run at the same time. The mails about them are due by then
-- (trade_mails, see sf_TradeLog), whether the answer arrives or not.
--

  DECLARE finished INT DEFAULT 0;
  DECLARE listing BIGINT(20) UNSIGNED;
  DECLARE sale_type INT;
  DECLARE ends BIGINT;
  DECLARE delete_at BIGINT;
  DECLARE lies_at BIGINT(20) UNSIGNED;
  DECLARE holder BIGINT(20) UNSIGNED;
  DECLARE thing_group INT;
  DECLARE clock BIGINT;
  DECLARE held BIGINT;
  DECLARE offer_held BIGINT;
  DECLARE kept BIGINT;
  DECLARE line BIGINT;
  DECLARE somebody BIGINT(20) UNSIGNED;
  DECLARE amount BIGINT;
  DECLARE problem TEXT CHARSET utf8 DEFAULT NULL;

  DECLARE run_out CURSOR FOR
    SELECT a.auction_id FROM commerce_auction a FORCE INDEX (idx_commerce_auction_end)
      WHERE (a.type IN (0, 1, 2, 4) AND a.start <= clock) OR (a.type = 3 AND (a.purge_at IS NULL OR a.purge_at <= clock))
      ORDER BY a.auction_id LIMIT 100;

  DECLARE CONTINUE HANDLER FOR NOT FOUND SET finished = 1;

  SELECT g.global_Tick_Count DIV 1000 INTO clock FROM galaxy g WHERE g.galaxy_id = 2;
  SELECT s.value * 86400 INTO held FROM trade_settings s WHERE s.name = 'held_days';
  SELECT s.value * 86400 INTO offer_held FROM trade_settings s WHERE s.name = 'offer_held_days';
  SELECT s.value * 86400 INTO kept FROM trade_settings s WHERE s.name = 'purge_days';

  CREATE TEMPORARY TABLE IF NOT EXISTS trade_run_out (log_id BIGINT(20) UNSIGNED NOT NULL PRIMARY KEY) ENGINE=InnoDB;
  CREATE TEMPORARY TABLE IF NOT EXISTS trade_contents (id BIGINT(20) UNSIGNED NOT NULL PRIMARY KEY) ENGINE=InnoDB;
  DELETE FROM trade_run_out;

  OPEN run_out;
  SET finished = 0;

  one_by_one: LOOP
    FETCH run_out INTO listing;
    IF finished = 1 THEN
      LEAVE one_by_one;
    END IF;

    one_listing: BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
      GET DIAGNOSTICS CONDITION 1 problem = MESSAGE_TEXT;
      ROLLBACK;
    END;

    -- Only for this transaction: it reads what others have changed since it began.
    SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
    START TRANSACTION;

    -- It may have been bought, withdrawn or fetched since the list was made.
    SET sale_type = NULL;
    SELECT a.type, a.start, a.purge_at, a.bazaar_id, a.itemtype INTO sale_type, ends, delete_at, lies_at, thing_group
      FROM commerce_auction a WHERE a.auction_id = listing FOR UPDATE;

    SET line = 0;
    IF sale_type = 0 AND ends <= clock THEN
      SELECT sf_TradeAward(listing) INTO line;
    END IF;

    IF line > 0 THEN
      INSERT INTO trade_run_out VALUES (line);

    ELSEIF sale_type IN (0, 1, 4) AND ends <= clock THEN
      SELECT sf_TradeLog('ended', listing, 0, 0, 0, 0, 0) INTO line;
      INSERT INTO trade_run_out VALUES (line);
      DO sf_TradeRelease(listing);
      UPDATE commerce_auction a SET a.type = 2, a.start = clock + IF(sale_type = 4, offer_held, held) WHERE a.auction_id = listing;

    ELSEIF sale_type = 2 AND ends <= clock THEN
      SELECT sf_TradeLog('expired', listing, 0, 0, 0, 0, 0) INTO line;
      INSERT INTO trade_run_out VALUES (line);
      UPDATE commerce_auction a SET a.type = 3, a.purge_at = clock + kept WHERE a.auction_id = listing;

    ELSEIF sale_type = 3 AND delete_at IS NULL THEN
      UPDATE commerce_auction a SET a.purge_at = clock + kept WHERE a.auction_id = listing;

    ELSEIF sale_type = 3 AND delete_at <= clock THEN
      SET holder = NULL;
      IF thing_group = 8 THEN
        SELECT r.parent_id INTO holder FROM resource_containers r WHERE r.id = listing FOR UPDATE;
      ELSE
        SELECT i.parent_id INTO holder FROM items i WHERE i.id = listing FOR UPDATE;
      END IF;
      -- A thing that is somewhere else after all stays there.
      SELECT sf_TradeLog(IF(holder = lies_at, 'purged', 'closed'), listing, 0, 0, 0, 0, 0) INTO line;
      IF holder = lies_at AND thing_group = 8 THEN
        DELETE FROM resource_containers WHERE id = listing;
      ELSEIF holder = lies_at THEN
        DELETE FROM trade_contents;
        INSERT INTO trade_contents
          WITH RECURSIVE inside AS (SELECT CAST(listing AS UNSIGNED) AS id UNION SELECT i.id FROM inside INNER JOIN items i ON (i.parent_id = inside.id))
          SELECT inside.id FROM inside;
        -- STRAIGHT_JOIN: by the index, or it could read (and lock) all things there are
        DELETE r FROM trade_contents t STRAIGHT_JOIN resource_containers r ON (r.parent_id = t.id);
        DELETE i FROM trade_contents t STRAIGHT_JOIN items i ON (i.id = t.id);
      END IF;
      DELETE FROM commerce_auction WHERE auction_id = listing;
    END IF;

    COMMIT;
    END one_listing;

    SET finished = 0;
  END LOOP;

  CLOSE run_out;

  what_is_owed: BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
      GET DIAGNOSTICS CONDITION 1 problem = MESSAGE_TEXT;
      ROLLBACK;
    END;

    -- a listing goes with its owner when he is deleted from the database, its bids stay
    SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
    START TRANSACTION;
    SET somebody = NULL, amount = NULL;
    SELECT h.auction_id, h.bidder_id INTO listing, somebody FROM commerce_bidhistory h LEFT JOIN commerce_auction a ON (a.auction_id = h.auction_id) WHERE a.auction_id IS NULL LIMIT 1;
    IF somebody IS NOT NULL THEN
      SELECT h.held INTO amount FROM commerce_bidhistory h WHERE h.auction_id = listing AND h.bidder_id = somebody FOR UPDATE;
      IF amount > 0 THEN
        INSERT INTO trade_log (action, listing_id, item_group, name, place_id, place_kind, owner_id, bidder_id, price, payer_id, payee_id, from_cash, from_bank, fee)
          VALUES ('refund', listing, 0, '', 0, 0, 0, somebody, 0, 0, somebody, 0, 0, amount);
        DO sf_TradePay(somebody, amount);
      END IF;
      DELETE FROM commerce_bidhistory WHERE auction_id = listing AND bidder_id = somebody;
    END IF;
    COMMIT;

    SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
    START TRANSACTION;
    SET somebody = NULL, amount = NULL;
    SELECT o.character_id INTO somebody FROM trade_owed o INNER JOIN banks b ON (b.id = o.character_id + 4) WHERE b.credits < 2147483647 LIMIT 1;
    IF somebody IS NOT NULL THEN
      SELECT o.credits INTO amount FROM trade_owed o WHERE o.character_id = somebody FOR UPDATE;
      IF amount IS NOT NULL THEN
        DELETE FROM trade_owed WHERE character_id = somebody;
        DO sf_TradePay(somebody, amount);
      END IF;
    END IF;
    COMMIT;
  END what_is_owed;

  -- for the server's log; the lines are written and their mails due
  IF problem IS NOT NULL THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = problem;
  END IF;

  SELECT l.id, l.action, l.listing_id, l.name, l.owner_id, l.bidder_id, l.price, l.place_id, l.place_kind
    FROM trade_run_out t INNER JOIN trade_log l ON (l.id = t.log_id) ORDER BY l.id;

END $$

DELIMITER ;

SET SQL_MODE=@OLD_SQL_MODE;
