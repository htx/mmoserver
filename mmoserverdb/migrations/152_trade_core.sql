-- Trading in the database (KNOWN_ISSUES #86).
--
-- Listing, buying, taking back and fetching are one function each, and each is one
-- transaction: credits, thing, listing and a line in the trade log change together
-- or not at all. The functions and the procedure are the ones in swganh/functions
-- and swganh/procedures; they are here for databases that only get their migrations.
--
-- Run it together with the ZoneServer, the ChatServer and the ConnectionServer that go
-- with it (KNOWN_ISSUES #89, #90). The ones before still work with it, as they did: they
-- don't use the functions, don't write the log, and their type 5 (bought) becomes 2
-- only once, here.
-- Safe to run twice.
USE swganh;

-- A place is a bazaar terminal or a player's vendor, so its id isn't always one in
-- commerce_bazaar. Without that key a terminal that is deleted no longer takes the
-- listings of everybody with it, while their things stay behind.
ALTER TABLE commerce_auction DROP FOREIGN KEY IF EXISTS commerce_auction_ibfk_1;

ALTER TABLE commerce_auction
  ADD COLUMN IF NOT EXISTS place_kind TINYINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '0 a bazaar terminal, 1 a vendor (bazaar_id is its id)',
  ADD COLUMN IF NOT EXISTS listed_at BIGINT(20) UNSIGNED NOT NULL DEFAULT 0 COMMENT 'seconds of the galaxy clock; 0 not known',
  ADD COLUMN IF NOT EXISTS purge_at BIGINT(20) UNSIGNED DEFAULT NULL COMMENT 'type 3: when the thing is deleted, seconds of the galaxy clock',
  MODIFY COLUMN `type` INT(10) UNSIGNED NOT NULL COMMENT '0 auction, 1 for sale, 2 waits for its owner, 3 gone, 4 offer to a vendor',
  MODIFY COLUMN `start` BIGINT(20) UNSIGNED NOT NULL COMMENT 'when that ends, seconds of the galaxy clock',
  ADD INDEX IF NOT EXISTS idx_commerce_auction_place (bazaar_id, `type`),
  ADD INDEX IF NOT EXISTS idx_commerce_auction_owner (owner_id, `type`),
  ADD INDEX IF NOT EXISTS idx_commerce_auction_end (`type`, `start`);

-- The first columns of the two above.
ALTER TABLE commerce_auction
  DROP INDEX IF EXISTS commerce_bazaar_id,
  DROP INDEX IF EXISTS FK_commerce_auction_owner;

-- Every movement of goods and credits, never changed: proof when somebody asks
-- where a thing went. No keys to other tables: it outlives characters and things.
CREATE TABLE IF NOT EXISTS trade_log (
  id BIGINT(20) UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
  logged_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  action ENUM('list', 'buy', 'withdraw', 'fetch', 'ended', 'expired', 'purged', 'closed', 'missing') NOT NULL
    COMMENT 'ended: not sold in time; expired: not fetched in time; purged: deleted; closed: only the listing deleted; missing: the thing wasn''t at its place',
  listing_id BIGINT(20) UNSIGNED NOT NULL COMMENT 'the thing''s id',
  item_group INT(10) UNSIGNED NOT NULL COMMENT '7 items, 8 resource_containers',
  name CHAR(128) NOT NULL,
  place_id BIGINT(20) UNSIGNED NOT NULL,
  place_kind TINYINT UNSIGNED NOT NULL,
  owner_id BIGINT(20) UNSIGNED NOT NULL COMMENT 'before; with buy the seller',
  bidder_id BIGINT(20) UNSIGNED NOT NULL COMMENT 'the highest one of an auction, or 0',
  price INT(10) UNSIGNED NOT NULL COMMENT 'asked, or the highest bid',
  payer_id BIGINT(20) UNSIGNED NOT NULL COMMENT '0 nobody paid',
  payee_id BIGINT(20) UNSIGNED NOT NULL COMMENT '0 nobody got it (a fee)',
  from_cash INT(10) UNSIGNED NOT NULL,
  from_bank INT(10) UNSIGNED NOT NULL,
  fee INT(10) UNSIGNED NOT NULL COMMENT 'of from_cash and from_bank',
  KEY idx_trade_log_listing (listing_id),
  KEY idx_trade_log_owner (owner_id),
  KEY idx_trade_log_payer (payer_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

-- Who has to get a mail about which line of the log and hasn't yet. The ChatServer
-- writes them, within a few seconds.
CREATE TABLE IF NOT EXISTS trade_mails (
  log_id BIGINT(20) UNSIGNED NOT NULL,
  receiver_id BIGINT(20) UNSIGNED NOT NULL,
  PRIMARY KEY (log_id, receiver_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

-- The numbers of trading. The bazaar's highest price and listings per player stay
-- in config_server (Server_Bazaar_MaxPrice, Server_Bazaar_MaxListing). The ones for
-- vendors are not read by anything yet.
CREATE TABLE IF NOT EXISTS trade_settings (
  name VARCHAR(32) NOT NULL PRIMARY KEY,
  value BIGINT(20) NOT NULL,
  source VARCHAR(255) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

-- IGNORE: what a server has changed stays.
INSERT IGNORE INTO trade_settings (name, value, source) VALUES
  ('sale_hours_min', 1, 'Reconstructed, our own choice'),
  ('auction_days_max', 7, 'Reconstructed, our own choice'),
  ('sale_days_max', 30, 'patch notes 29 Sep 2004: goods leave the sale after 30 days'),
  ('held_days', 30, 'stockroom: merchant guide, official forums, 16 Sep 2004; bought things: as before, our own choice'),
  ('purge_days', 30, 'Reconstructed, our own choice: how long things nobody fetched are kept before they are deleted'),
  ('offer_days', 7, 'swganh wiki, seen in search excerpts only'),
  ('offer_held_days', 7, 'merchant guide, official forums, 16 Sep 2004'),
  ('vendor_price_max', 99999999, 'Reconstructed, our own choice'),
  ('vendor_fee_hour', 15, 'merchant guide, official forums, 16 Sep 2004; patch notes, Publish 4'),
  ('vendor_fee_map_hour', 6, 'merchant guide, official forums, 16 Sep 2004'),
  ('vendor_payment_max', 100000, 'client, string/en/player_structure.stf'),
  ('vendor_condition', 15000, 'swganh wiki, seen in search excerpts only'),
  ('vendor_condition_loss_hour', 150, 'swganh wiki, seen in search excerpts only'),
  ('vendor_empty_warning_days', 7, 'Reconstructed, our own choice (patch notes 21 Sep 2004: 14)'),
  ('vendor_empty_delete_days', 14, 'Reconstructed, our own choice (patch notes 21 Sep 2004: 28)'),
  ('vendor_xp_hour', 150, 'merchant guide, official forums, 16 Sep 2004; swganh wiki'),
  ('vendor_xp_view', 50, 'merchant guide, official forums, 16 Sep 2004; swganh wiki'),
  ('vendor_xp_view_pause_minutes', 10, 'merchant guide, official forums, 16 Sep 2004');

SELECT global_Tick_Count DIV 1000 INTO @clock FROM galaxy WHERE galaxy_id = 2;

START TRANSACTION;

-- Fetching compares the city of the terminal with these.
UPDATE commerce_auction a INNER JOIN commerce_bazaar b ON (b.bazaar_id = a.bazaar_id)
   SET a.region_id = b.region_id, a.planet_id = b.planet_id
 WHERE a.region_id <> b.region_id OR a.planet_id <> b.planet_id;

-- What was bought and not fetched yet was in none of the player's lists, and after
-- 30 days out of reach. It waits like everything else now, 30 days anew if the time
-- had run out.
UPDATE commerce_auction SET `start` = IF(`start` > @clock, `start`, @clock + 30 * 86400), `type` = 2 WHERE `type` = 5;

COMMIT;

SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='STRICT_TRANS_TABLES,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION';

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
-- Returns the line's id.
--

  DECLARE bidder_id BIGINT(20) UNSIGNED DEFAULT 0;
  DECLARE line BIGINT(20) UNSIGNED;

  -- a missing row leaves the variable as it was
  DECLARE CONTINUE HANDLER FOR NOT FOUND BEGIN END;

  SELECT c.id INTO bidder_id FROM commerce_auction a INNER JOIN characters c ON (c.firstname = a.bidder_name)
    WHERE a.auction_id = listing AND a.bidder_name <> '';

  INSERT INTO trade_log (action, listing_id, item_group, name, place_id, place_kind, owner_id, bidder_id, price, payer_id, payee_id, from_cash, from_bank, fee)
    SELECT what, a.auction_id, a.itemtype, a.name, a.bazaar_id, a.place_kind, a.owner_id, bidder_id, a.price, payer, payee, paid_cash, paid_bank, paid_fee
      FROM commerce_auction a WHERE a.auction_id = listing;

  SET line = LAST_INSERT_ID();
  IF what IN ('buy', 'withdraw', 'ended', 'expired') THEN
    INSERT IGNORE INTO trade_mails (log_id, receiver_id) SELECT l.id, l.owner_id FROM trade_log l WHERE l.id = line;
    IF payer > 0 THEN
      INSERT IGNORE INTO trade_mails (log_id, receiver_id) VALUES (line, payer);
    END IF;
    IF bidder_id > 0 AND what IN ('withdraw', 'ended') THEN
      INSERT IGNORE INTO trade_mails (log_id, receiver_id) VALUES (line, bidder_id);
    END IF;
  END IF;

  RETURN line;

END $$

DELIMITER ;

DROP FUNCTION IF EXISTS `sf_TradeMail`;

DELIMITER $$

CREATE FUNCTION `sf_TradeMail`(line BIGINT(20) UNSIGNED, receiver BIGINT(20) UNSIGNED, from_name CHAR(255), subject_text CHAR(255), mail_text TEXT, attachments BLOB, attachments_size INT, sent_at INT) RETURNS int(11) SQL SECURITY INVOKER
BEGIN

--
-- Puts a mail about a line of the trade log into the receiver's mailbox, unless he
-- has got it already: it is taken out of trade_mails in the same transaction.
--
-- Returns the mail's id, or 0 if none was due.
--

  DELETE FROM trade_mails WHERE log_id = line AND receiver_id = receiver;
  IF ROW_COUNT() <> 1 THEN
    RETURN 0;
  END IF;

  RETURN sf_MailCreate(from_name, receiver, subject_text, mail_text, attachments, attachments_size, sent_at);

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
-- sale_type: 0 auction, 1 for sale. duration: in seconds.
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
    SELECT s.value * 86400 INTO longest FROM trade_settings s WHERE s.name = IF(sale_type = 0, 'auction_days_max', 'sale_days_max');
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
    DELETE FROM commerce_bidhistory WHERE auction_id = thing;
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

DROP FUNCTION IF EXISTS `sf_TradeBuy`;

DELIMITER $$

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

DELIMITER ;

DROP FUNCTION IF EXISTS `sf_TradeWithdraw`;

DELIMITER $$

CREATE FUNCTION `sf_TradeWithdraw`(listing BIGINT(20) UNSIGNED, who BIGINT(20) UNSIGNED) RETURNS bigint(20) SQL SECURITY INVOKER
BEGIN

--
-- Takes a listing or an offer back: the thing stays at its place and waits
-- there for its owner (type 2, sf_TradeFetch). Bids on it are gone; the highest
-- bidder is in the line of the trade log (bidder_id).
--
-- Returns the id of that line, or, with nothing changed,
--  -1 no such listing    -2 it has ended, or was sold or taken back already
--  -3 somebody else's
--
-- Order of the locks: see sf_TradeList.
--

  DECLARE sale_type INT DEFAULT NULL;
  DECLARE owner BIGINT(20) UNSIGNED DEFAULT NULL;
  DECLARE clock BIGINT DEFAULT NULL;
  DECLARE days INT DEFAULT NULL;
  DECLARE line BIGINT DEFAULT NULL;

  -- a missing row leaves the variable as it was
  DECLARE CONTINUE HANDLER FOR NOT FOUND BEGIN END;

  SELECT a.type, a.owner_id INTO sale_type, owner FROM commerce_auction a WHERE a.auction_id = listing FOR UPDATE;

  IF sale_type IS NULL THEN
    RETURN -1;
  ELSEIF NOT (owner <=> who) THEN
    RETURN -3;
  ELSEIF sale_type NOT IN (0, 1, 4) THEN
    RETURN -2;
  END IF;

  SELECT sf_TradeLog('withdraw', listing, 0, 0, 0, 0, 0) INTO line;

  SELECT g.global_Tick_Count DIV 1000 INTO clock FROM galaxy g WHERE g.galaxy_id = 2;
  SELECT s.value INTO days FROM trade_settings s WHERE s.name = IF(sale_type = 4, 'offer_held_days', 'held_days');
  UPDATE commerce_auction a SET a.type = 2, a.start = clock + days * 86400, a.bidder_name = '' WHERE a.auction_id = listing;
  IF sale_type = 0 THEN
    DELETE FROM commerce_bidhistory WHERE auction_id = listing;
  END IF;

  RETURN line;

END $$

DELIMITER ;

DROP FUNCTION IF EXISTS `sf_TradeFetch`;

DELIMITER $$

CREATE FUNCTION `sf_TradeFetch`(listing BIGINT(20) UNSIGNED, who BIGINT(20) UNSIGNED, place BIGINT(20) UNSIGNED) RETURNS bigint(20) SQL SECURITY INVOKER
BEGIN

--
-- Puts what waits for its owner (type 2) into his inventory and ends the
-- listing. Whether there is room is for the zone to know, before it asks.
--
-- place: where he stands. At a vendor it has to be that vendor, at the bazaar
-- a terminal of the same city.
--
-- Returns the id of the line in trade_log, or, with nothing moved,
--  -1 no such listing    -2 still for sale, or gone for good
--  -3 somebody else's    -4 not here
--  -8 the thing isn't at the place: the listing is taken off (type 3)
--
-- Order of the locks: see sf_TradeList.
--

  DECLARE sale_type INT DEFAULT NULL;
  DECLARE owner BIGINT(20) UNSIGNED DEFAULT NULL;
  DECLARE lies_at BIGINT(20) UNSIGNED DEFAULT NULL;
  DECLARE kind INT DEFAULT NULL;
  DECLARE region INT DEFAULT NULL;
  DECLARE planet INT DEFAULT NULL;
  DECLARE thing_group INT DEFAULT NULL;
  DECLARE holder BIGINT(20) UNSIGNED DEFAULT NULL;
  DECLARE clock BIGINT DEFAULT NULL;
  DECLARE days INT DEFAULT NULL;
  DECLARE line BIGINT DEFAULT NULL;

  -- a missing row leaves the variable as it was
  DECLARE CONTINUE HANDLER FOR NOT FOUND BEGIN END;

  SELECT a.type, a.owner_id, a.bazaar_id, a.place_kind, a.region_id, a.planet_id, a.itemtype
    INTO sale_type, owner, lies_at, kind, region, planet, thing_group
    FROM commerce_auction a WHERE a.auction_id = listing FOR UPDATE;

  IF sale_type IS NULL THEN
    RETURN -1;
  ELSEIF NOT (owner <=> who) THEN
    RETURN -3;
  ELSEIF sale_type <> 2 THEN
    RETURN -2;
  END IF;

  IF thing_group = 8 THEN
    SELECT r.parent_id INTO holder FROM resource_containers r WHERE r.id = listing FOR UPDATE;
  ELSE
    SELECT i.parent_id INTO holder FROM items i WHERE i.id = listing FOR UPDATE;
  END IF;

  IF kind = 0 THEN
    IF NOT EXISTS (SELECT 1 FROM commerce_bazaar b WHERE b.bazaar_id = place AND b.region_id = region AND b.planet_id = planet) THEN
      RETURN -4;
    END IF;
  ELSEIF NOT (place <=> lies_at) THEN
    RETURN -4;
  END IF;

  IF NOT (holder <=> lies_at) THEN
    SELECT g.global_Tick_Count DIV 1000 INTO clock FROM galaxy g WHERE g.galaxy_id = 2;
    SELECT s.value INTO days FROM trade_settings s WHERE s.name = 'purge_days';
    SELECT sf_TradeLog('missing', listing, 0, 0, 0, 0, 0) INTO line;
    UPDATE commerce_auction a SET a.type = 3, a.purge_at = clock + days * 86400 WHERE a.auction_id = listing;
    RETURN -8;
  END IF;

  SELECT sf_TradeLog('fetch', listing, 0, 0, 0, 0, 0) INTO line;
  IF thing_group = 8 THEN
    UPDATE resource_containers r SET r.parent_id = who + 1 WHERE r.id = listing;
  ELSE
    UPDATE items i SET i.parent_id = who + 1 WHERE i.id = listing;
  END IF;
  DELETE FROM commerce_auction WHERE auction_id = listing;

  RETURN line;

END $$

DELIMITER ;

DROP PROCEDURE IF EXISTS `sp_TradeExpire`;

DELIMITER $$

CREATE PROCEDURE `sp_TradeExpire`() SQL SECURITY INVOKER
BEGIN

--
-- What has run out of time, by the galaxy's clock; the ChatServer asks every few
-- seconds. At most 100 listings at a time, the rest with the next call.
--
--  for sale or auction (0, 1), offer (4)  -> waits for its owner (2)   'ended'
--  not fetched in time (2)                -> gone for its owner (3)    'expired'
--  gone, and kept long enough (3)         -> thing and listing deleted 'purged',
--                                            only the listing if the thing lies
--                                            somewhere else             'closed'
--
-- Returns the lines of the trade log for the first two: each of them once, also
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

  DECLARE run_out CURSOR FOR
    SELECT a.auction_id FROM commerce_auction a FORCE INDEX (idx_commerce_auction_end)
      WHERE (a.type IN (0, 1, 2, 4) AND a.start <= clock) OR (a.type = 3 AND (a.purge_at IS NULL OR a.purge_at <= clock))
      ORDER BY a.auction_id LIMIT 100;

  DECLARE CONTINUE HANDLER FOR NOT FOUND SET finished = 1;
  DECLARE EXIT HANDLER FOR SQLEXCEPTION
  BEGIN
    ROLLBACK;
    RESIGNAL;
  END;

  SELECT g.global_Tick_Count DIV 1000 INTO clock FROM galaxy g WHERE g.galaxy_id = 2;
  SELECT s.value * 86400 INTO held FROM trade_settings s WHERE s.name = 'held_days';
  SELECT s.value * 86400 INTO offer_held FROM trade_settings s WHERE s.name = 'offer_held_days';
  SELECT s.value * 86400 INTO kept FROM trade_settings s WHERE s.name = 'purge_days';

  CREATE TEMPORARY TABLE IF NOT EXISTS trade_run_out (log_id BIGINT(20) UNSIGNED NOT NULL PRIMARY KEY) ENGINE=InnoDB;
  CREATE TEMPORARY TABLE IF NOT EXISTS trade_contents (id BIGINT(20) UNSIGNED NOT NULL PRIMARY KEY) ENGINE=InnoDB;
  DELETE FROM trade_run_out;

  OPEN run_out;
  SET finished = 0;
  -- Only for this transaction: it reads what others have changed since it began.
  SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
  START TRANSACTION;

  one_by_one: LOOP
    FETCH run_out INTO listing;
    IF finished = 1 THEN
      LEAVE one_by_one;
    END IF;

    -- It may have been bought, withdrawn or fetched since the list was made.
    SET sale_type = NULL;
    SELECT a.type, a.start, a.purge_at, a.bazaar_id, a.itemtype INTO sale_type, ends, delete_at, lies_at, thing_group
      FROM commerce_auction a WHERE a.auction_id = listing FOR UPDATE;

    IF sale_type IN (0, 1, 4) AND ends <= clock THEN
      SELECT sf_TradeLog('ended', listing, 0, 0, 0, 0, 0) INTO line;
      INSERT INTO trade_run_out VALUES (line);
      UPDATE commerce_auction a SET a.type = 2, a.start = clock + IF(sale_type = 4, offer_held, held), a.bidder_name = '' WHERE a.auction_id = listing;
      IF sale_type = 0 THEN
        DELETE FROM commerce_bidhistory WHERE auction_id = listing;
      END IF;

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

    SET finished = 0;
  END LOOP;

  COMMIT;
  CLOSE run_out;

  SELECT l.id, l.action, l.listing_id, l.name, l.owner_id, l.bidder_id, l.price, l.place_id, l.place_kind
    FROM trade_run_out t INNER JOIN trade_log l ON (l.id = t.log_id) ORDER BY l.id;

END $$

DELIMITER ;

SET SQL_MODE=@OLD_SQL_MODE;
