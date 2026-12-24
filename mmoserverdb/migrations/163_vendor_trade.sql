-- Selling at players' vendors (KNOWN_ISSUES #105).
--
-- Goods at a vendor are listings like those at the bazaar (commerce_auction, place_kind 1),
-- and only the database has them: the thing's parent is the vendor. New are putting things
-- up, from the inventory and from the stockroom, and what becomes of everything when a
-- vendor goes. The functions are the ones in swganh/functions and
-- swganh/procedures; they are here for databases that only get their migrations.
--
-- Run it together with the ZoneServer and the ChatServer that go with it. The ones before
-- can't sell at vendors nor remove one while it is installed. Safe to run twice.
USE swganh;

ALTER TABLE commerce_auction
  ADD COLUMN IF NOT EXISTS goods INT(10) UNSIGNED NOT NULL DEFAULT 1 COMMENT 'what it counts to the seller''s limit at vendors: what is in it, or 1';

-- Where the vendor is, for the lists: the city of the nearest bazaar.
ALTER TABLE vendors
  ADD COLUMN IF NOT EXISTS region VARCHAR(80) NOT NULL DEFAULT '' COMMENT 'its city as the client''s text, @tatooine_region_names:mos_eisley',
  MODIFY COLUMN region_id INT(10) UNSIGNED NOT NULL DEFAULT 0 COMMENT 'the city of the nearest bazaar';

-- moved: to a bazaar; destroyed: with the vendor it was at. The vendor_ ones are about a
-- vendor: listing_id and name are its own, place_id is the bazaar the goods went to (0
-- none), price how many of its owner's, fee the credits of its pool that he got back.
ALTER TABLE trade_log
  MODIFY COLUMN action ENUM('list', 'buy', 'withdraw', 'fetch', 'ended', 'expired', 'purged', 'closed', 'missing',
    'moved', 'destroyed', 'vendor_removed', 'vendor_evicted', 'vendor_deleted', 'vendor_warning', 'vendor_back', 'vendor_pay', 'vendor_take') NOT NULL
    COMMENT 'ended: not sold in time; expired: not fetched in time; purged: deleted; closed: only the listing deleted; missing: the thing wasn''t at its place; moved: to a bazaar; destroyed: with its vendor; vendor_: about the vendor listing_id';

SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='STRICT_TRANS_TABLES,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION';

DROP FUNCTION IF EXISTS `sf_NearestBazaar`;

DELIMITER $$

CREATE FUNCTION `sf_NearestBazaar`(planet INT(11), worldX FLOAT, worldZ FLOAT) RETURNS bigint(20) UNSIGNED READS SQL DATA SQL SECURITY INVOKER
BEGIN

--
-- The bazaar terminal nearest to a place in the world, on the same planet if there is one.
--
-- Its own place is the end of its text, planet.region.name.id#x,z: a terminal in a
-- building has the place in there in the table terminals.
--

  DECLARE nearest BIGINT(20) UNSIGNED DEFAULT 0;

  -- a missing row leaves the variable as it was
  DECLARE CONTINUE HANDLER FOR NOT FOUND BEGIN END;

  SELECT b.bazaar_id INTO nearest FROM commerce_bazaar b
    WHERE b.bazaar_string LIKE '%.@%.%.%#%,%' AND b.bazaar_string NOT LIKE 'tutorial.%'
    ORDER BY b.planet_id <> planet,
      POW(CAST(SUBSTRING_INDEX(SUBSTRING_INDEX(b.bazaar_string, '#', -1), ',', 1) AS DOUBLE) - worldX, 2)
      + POW(CAST(SUBSTRING_INDEX(b.bazaar_string, ',', -1) AS DOUBLE) - worldZ, 2), b.bazaar_id
    LIMIT 1;

  RETURN nearest;

END $$

DELIMITER ;

DROP FUNCTION IF EXISTS `sf_ContentsOf`;

DELIMITER $$

CREATE FUNCTION `sf_ContentsOf`(thing BIGINT(20) UNSIGNED) RETURNS int(11) READS SQL DATA SQL SECURITY INVOKER
BEGIN

--
-- How many things are in a thing, also in the bags in it.
--

  DECLARE things INT DEFAULT 0;
  DECLARE resources INT DEFAULT 0;

  WITH RECURSIVE inside (id) AS (SELECT thing UNION SELECT i.id FROM inside INNER JOIN items i ON (i.parent_id = inside.id))
    SELECT COUNT(*) - 1 INTO things FROM inside;
  WITH RECURSIVE inside (id) AS (SELECT thing UNION SELECT i.id FROM inside INNER JOIN items i ON (i.parent_id = inside.id))
    SELECT COUNT(*) INTO resources FROM inside INNER JOIN resource_containers r ON (r.parent_id = inside.id);

  RETURN things + resources;

END $$

DELIMITER ;

DROP FUNCTION IF EXISTS `sf_VendorText`;

DELIMITER $$

CREATE FUNCTION `sf_VendorText`(vendor BIGINT(20) UNSIGNED) RETURNS varchar(255) CHARSET utf8 READS SQL DATA SQL SECURITY INVOKER
BEGIN

--
-- Where a vendor is, as the client takes it apart: planet.region.name.id#x,z. It opens
-- nothing if a part is missing, and it fetches from the id in here. In the name, signs
-- that part the text become spaces; the vendor keeps its name.
--

  DECLARE place VARCHAR(255) CHARSET utf8 DEFAULT '';
  DECLARE called VARCHAR(40) CHARSET utf8 DEFAULT '';
  DECLARE i INT DEFAULT 1;

  -- a missing row leaves the variable as it was
  DECLARE CONTINUE HANDLER FOR NOT FOUND BEGIN END;

  SELECT v.name INTO called FROM vendors v WHERE v.id = vendor;
  WHILE i <= 6 DO
    SET called = REPLACE(called, SUBSTRING('.#,\\@:', i, 1), ' '), i = i + 1;
  END WHILE;
  IF TRIM(called) = '' THEN
    SET called = 'vendor';
  END IF;

  SELECT CONCAT(p.name, '.', IF(v.region = '', CONCAT('@planet_n:', p.name), v.region), '.', called, '.', v.id, '#', ROUND(v.x), ',', ROUND(v.z)) INTO place
    FROM vendors v INNER JOIN planet p ON (p.planet_id = v.planet_id) WHERE v.id = vendor;

  RETURN place;

END $$

DELIMITER ;

DROP FUNCTION IF EXISTS `sf_VendorLog`;

DELIMITER $$

CREATE FUNCTION `sf_VendorLog`(what CHAR(16) CHARSET utf8, vendor BIGINT(20) UNSIGNED, who BIGINT(20) UNSIGNED, place BIGINT(20) UNSIGNED, amount INT(11), refund INT(11), to_owner INT(11)) RETURNS bigint(20) SQL SECURITY INVOKER
BEGIN

--
-- Writes a line of the trade log about a vendor. Only called by the other sf_Vendor
-- functions, which have locked it, and in the same transaction as what it tells of.
-- to_owner 1: he has to be told of it; the ChatServer writes the mail (sf_TradeMail).
--
-- Returns the line's id.
--

  DECLARE line BIGINT(20) UNSIGNED;

  INSERT INTO trade_log (action, listing_id, item_group, name, place_id, place_kind, owner_id, bidder_id, price, payer_id, payee_id, from_cash, from_bank, fee)
    SELECT what, v.id, 0, v.name, place, 0, v.owner_id, 0, amount, who, IF(refund > 0, v.owner_id, 0), 0, 0, refund FROM vendors v WHERE v.id = vendor;
  SET line = LAST_INSERT_ID();

  IF to_owner = 1 THEN
    INSERT IGNORE INTO trade_mails (log_id, receiver_id) SELECT l.id, l.owner_id FROM trade_log l WHERE l.id = line;
  END IF;

  RETURN line;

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
  -- What is taken back or not sold at a vendor only goes to its owner's stockroom.
  IF what IN ('buy', 'expired') OR (what IN ('withdraw', 'ended') AND (SELECT l.place_kind FROM trade_log l WHERE l.id = line) = 0) THEN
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

DELIMITER ;

DROP FUNCTION IF EXISTS `sf_TradeFetchRoom`;

DELIMITER $$

CREATE FUNCTION `sf_TradeFetchRoom`(listing BIGINT(20) UNSIGNED, who BIGINT(20) UNSIGNED, place BIGINT(20) UNSIGNED, room INT(11)) RETURNS bigint(20) SQL SECURITY INVOKER
BEGIN

--
-- sf_TradeFetch for somebody who has room for that many things: a bag from a vendor can be
-- full, and what is in it takes room too.
--
-- Returns what sf_TradeFetch does, or, with nothing moved,
-- -13 not enough room
--

  DECLARE owner BIGINT(20) UNSIGNED DEFAULT NULL;
  DECLARE thing_group INT DEFAULT NULL;
  DECLARE family INT DEFAULT 0;

  -- a missing row leaves the variable as it was
  DECLARE CONTINUE HANDLER FOR NOT FOUND BEGIN END;

  SELECT a.owner_id, a.itemtype INTO owner, thing_group FROM commerce_auction a WHERE a.auction_id = listing FOR UPDATE;
  SELECT i.item_family INTO family FROM items i WHERE i.id = listing FOR UPDATE;
  IF owner = who AND (room < 1 OR (thing_group = 7 AND family <> 30 AND room < 1 + sf_ContentsOf(listing))) THEN
    RETURN -13;
  END IF;

  RETURN sf_TradeFetch(listing, who, place);

END $$

DELIMITER ;

DROP PROCEDURE IF EXISTS `sp_VendorLock`;

DELIMITER $$

CREATE PROCEDURE `sp_VendorLock`(IN vendor BIGINT(20) UNSIGNED) SQL SECURITY INVOKER
BEGIN

--
-- Locks everything that time or the end of a vendor can change: the galaxy's account 22, then
-- in the order of sf_TradeList its listings, the vendor, its owner's bank.
--
-- To be called before anything is read without a lock. The first such read fixes what the
-- transaction sees, and changing a line somebody else has changed since is an error
-- (innodb_snapshot_isolation). The account is one line for all vendors: whoever needs it
-- takes it first and so waits for the others before he holds anything they may want.
-- Locking the listings also keeps new ones out until the transaction is through.
--

  DECLARE keeper BIGINT(20) UNSIGNED DEFAULT NULL;
  DECLARE locked BIGINT DEFAULT NULL;

  -- a missing row leaves the variable as it was
  DECLARE CONTINUE HANDLER FOR NOT FOUND BEGIN END;

  SELECT g.account_credits INTO locked FROM galaxy_account g WHERE g.galaxy_id = 2 AND g.account_type = 22 FOR UPDATE;
  SELECT COUNT(*) INTO locked FROM commerce_auction a WHERE a.bazaar_id = vendor FOR UPDATE;
  SELECT v.owner_id INTO keeper FROM vendors v WHERE v.id = vendor FOR UPDATE;
  SELECT b.credits INTO locked FROM banks b WHERE b.id = keeper + 4 FOR UPDATE;

END $$

DELIMITER ;

DROP FUNCTION IF EXISTS `sf_VendorClose`;

DELIMITER $$

CREATE FUNCTION `sf_VendorClose`(vendor BIGINT(20) UNSIGNED, who BIGINT(20) UNSIGNED, how INT(11)) RETURNS bigint(20) SQL SECURITY INVOKER
BEGIN

--
-- Ends a vendor, with all that lies at it. Whoever calls it has locked it (sp_VendorLock)
-- and checked that it may be.
--
-- how: 0 its owner removes it: what is his, for sale or in the stockroom, is destroyed with
--        it, as the client asks him before (destroy_vendor_d)
--      1 the owner of the house does, or its owner who can't get in there any more:
--        everything goes to the nearest bazaar and waits there (held_days). Our own choice.
--      2 it was empty for too long: like 0
-- What belongs to others, bought and not fetched yet, always goes to the bazaar (our own
-- choice). The credits left in the pool go to the owner's bank, as far as they fit.
-- Destroyed things are kept for purge_days before they are deleted (sp_TradeExpire).
--
-- Returns 1, also if it was ended before.
--

  DECLARE listings INT DEFAULT 0;
  DECLARE keeper BIGINT(20) UNSIGNED DEFAULT NULL;
  DECLARE now_state INT DEFAULT NULL;
  DECLARE planet INT DEFAULT 0;
  DECLARE atX FLOAT DEFAULT 0;
  DECLARE atZ FLOAT DEFAULT 0;
  DECLARE credits_left BIGINT DEFAULT 0;
  DECLARE bank BIGINT DEFAULT NULL;
  DECLARE bazaar BIGINT(20) UNSIGNED DEFAULT 0;
  DECLARE region INT DEFAULT 0;
  DECLARE bazaar_planet INT DEFAULT 0;
  DECLARE his INT DEFAULT 0;
  DECLARE clock BIGINT DEFAULT NULL;
  DECLARE held INT DEFAULT NULL;
  DECLARE kept INT DEFAULT NULL;
  DECLARE line BIGINT DEFAULT NULL;

  -- a missing row leaves the variable as it was
  DECLARE CONTINUE HANDLER FOR NOT FOUND BEGIN END;

  SELECT COUNT(*) INTO listings FROM commerce_auction a WHERE a.bazaar_id = vendor;
  SELECT v.owner_id, v.state, v.planet_id, v.x, v.z, v.pool INTO keeper, now_state, planet, atX, atZ, credits_left FROM vendors v WHERE v.id = vendor;
  IF keeper IS NULL OR now_state = 3 THEN
    RETURN 1;
  END IF;

  SELECT g.global_Tick_Count DIV 1000 INTO clock FROM galaxy g WHERE g.galaxy_id = 2;
  SELECT s.value INTO held FROM trade_settings s WHERE s.name = 'held_days';
  SELECT s.value INTO kept FROM trade_settings s WHERE s.name = 'purge_days';

  -- the credits
  IF credits_left > 0 THEN
    SELECT b.credits INTO bank FROM banks b WHERE b.id = keeper + 4;
    SET bank = LEAST(credits_left, 2147483647 - IFNULL(bank, 2147483647));
    UPDATE banks b SET b.credits = b.credits + bank WHERE b.id = keeper + 4;
    UPDATE galaxy_account g SET g.account_credits = g.account_credits + (credits_left - bank) WHERE g.galaxy_id = 2 AND g.account_type = 22 AND credits_left > bank;
  ELSE
    SET bank = 0;
  END IF;

  -- the goods
  IF listings > 0 THEN
    SET bazaar = sf_NearestBazaar(planet, atX, atZ);
    SELECT b.region_id, b.planet_id INTO region, bazaar_planet FROM commerce_bazaar b WHERE b.bazaar_id = bazaar LIMIT 1;

    INSERT INTO trade_log (action, listing_id, item_group, name, place_id, place_kind, owner_id, bidder_id, price, payer_id, payee_id, from_cash, from_bank, fee)
      SELECT IF(how <> 1 AND a.owner_id = keeper, 'destroyed', 'moved'), a.auction_id, a.itemtype, a.name, a.bazaar_id, a.place_kind, a.owner_id, 0, a.price, 0, 0, 0, 0, 0
        FROM commerce_auction a WHERE a.bazaar_id = vendor AND a.type <> 3 ORDER BY a.auction_id;

    -- Type 3 stays with the vendor's id: the place is gone, sp_TradeExpire deletes the things.
    IF how <> 1 THEN
      UPDATE commerce_auction a SET a.type = 3, a.purge_at = clock + kept * 86400 WHERE a.bazaar_id = vendor AND a.type <> 3 AND a.owner_id = keeper;
    END IF;

    SELECT COUNT(*) INTO his FROM commerce_auction a WHERE a.bazaar_id = vendor AND a.type <> 3 AND a.owner_id = keeper;
    UPDATE commerce_auction a STRAIGHT_JOIN items i ON (i.id = a.auction_id) SET i.parent_id = bazaar
      WHERE a.bazaar_id = vendor AND a.type <> 3 AND a.itemtype <> 8 AND i.parent_id = vendor;
    UPDATE commerce_auction a STRAIGHT_JOIN resource_containers r ON (r.id = a.auction_id) SET r.parent_id = bazaar
      WHERE a.bazaar_id = vendor AND a.type <> 3 AND a.itemtype = 8 AND r.parent_id = vendor;
  END IF;

  SELECT sf_VendorLog(ELT(how + 1, 'vendor_removed', 'vendor_evicted', 'vendor_deleted'), vendor, who, IF(listings > 0, bazaar, 0), his, bank, how > 0) INTO line;

  IF listings > 0 THEN
    -- those who had bought something there are told where it is
    INSERT IGNORE INTO trade_mails (log_id, receiver_id)
      SELECT DISTINCT line, a.owner_id FROM commerce_auction a WHERE a.bazaar_id = vendor AND a.type <> 3 AND a.owner_id <> keeper;
    UPDATE commerce_auction a SET a.type = 2, a.start = clock + held * 86400, a.bazaar_id = bazaar, a.place_kind = 0, a.region_id = region, a.planet_id = bazaar_planet, a.bidder_name = ''
      WHERE a.bazaar_id = vendor AND a.type <> 3;
  END IF;

  DELETE FROM items WHERE id = vendor;
  UPDATE vendors v SET v.state = 3, v.pool = 0, v.removed_at = clock, v.removed_by = who WHERE v.id = vendor;

  RETURN 1;

END $$

DELIMITER ;

DROP FUNCTION IF EXISTS `sf_VendorRemove`;

DELIMITER $$

CREATE FUNCTION `sf_VendorRemove`(vendor BIGINT(20) UNSIGNED, who BIGINT(20) UNSIGNED, goods_wait INT(11)) RETURNS bigint(20) SQL SECURITY INVOKER
BEGIN

--
-- Removes a vendor: its owner does it, or the owner of the house it stands in. The thing
-- goes, its line stays (state 3). What becomes of the goods is in sf_VendorClose: they
-- are destroyed if its owner does it, unless he is banned from the house and couldn't have
-- taken them out, or was when he was asked: then he was told that they will wait for him
-- (goods_wait 1), and so they do.
--
-- Returns 1 or, if the goods went to the bazaar, 2; 1 also if it was done before. Or, with
-- nothing changed,
--  -1 no such vendor    -2 neither his vendor nor in his house
--

  DECLARE keeper BIGINT(20) UNSIGNED DEFAULT NULL;
  DECLARE now_state INT DEFAULT NULL;
  DECLARE house BIGINT(20) UNSIGNED DEFAULT 0;
  DECLARE landlord BIGINT(20) UNSIGNED DEFAULT NULL;
  DECLARE how INT DEFAULT 0;
  DECLARE done BIGINT DEFAULT NULL;

  -- a missing row leaves the variable as it was
  DECLARE CONTINUE HANDLER FOR NOT FOUND BEGIN END;

  CALL sp_VendorLock(vendor);
  SELECT v.owner_id, v.state, v.structure_id INTO keeper, now_state, house FROM vendors v WHERE v.id = vendor;
  IF keeper IS NULL THEN
    RETURN -1;
  END IF;

  SELECT s.owner INTO landlord FROM structures s WHERE s.ID = house AND house > 0;
  IF keeper <> who AND NOT (landlord <=> who) THEN
    RETURN -2;
  ELSEIF now_state = 3 THEN
    RETURN 1;
  END IF;

  IF keeper <> who OR goods_wait = 1 OR EXISTS (SELECT 1 FROM structure_admin_data a WHERE a.StructureID = house AND a.PlayerID = who AND a.AdminType = 'BAN') THEN
    SET how = 1;
  END IF;
  SELECT sf_VendorClose(vendor, who, how) INTO done;

  RETURN done + how;

END $$

DELIMITER ;

DROP FUNCTION IF EXISTS `sf_VendorInitialize`;

DELIMITER $$

CREATE FUNCTION `sf_VendorInitialize`(vendor BIGINT(20) UNSIGNED, who BIGINT(20) UNSIGNED, inOX FLOAT, inOY FLOAT, inOZ FLOAT, inOW FLOAT, inX FLOAT, inY FLOAT, inZ FLOAT, worldX FLOAT, worldZ FLOAT) RETURNS bigint(20) SQL SECURITY INVOKER
BEGIN

--
-- Starts a vendor where it stands: from now on it stays there, and its times begin.
--
-- Returns 1, also if it was done before, or, with nothing changed,
--  -1 no such vendor    -2 somebody else's    -4 it stands in no house
--

  DECLARE keeper BIGINT(20) UNSIGNED DEFAULT NULL;
  DECLARE now_state INT DEFAULT NULL;
  DECLARE cell BIGINT(20) UNSIGNED DEFAULT NULL;
  DECLARE holder BIGINT(20) UNSIGNED DEFAULT NULL;
  DECLARE clock BIGINT DEFAULT NULL;
  DECLARE whole INT DEFAULT 0;
  DECLARE bazaar BIGINT(20) UNSIGNED DEFAULT 0;

  -- a missing row leaves the variable as it was
  DECLARE CONTINUE HANDLER FOR NOT FOUND BEGIN END;

  SELECT v.owner_id, v.state, v.cell_id INTO keeper, now_state, cell FROM vendors v WHERE v.id = vendor FOR UPDATE;
  IF keeper IS NULL OR now_state = 3 THEN
    RETURN -1;
  ELSEIF keeper <> who THEN
    RETURN -2;
  ELSEIF now_state = 2 THEN
    RETURN 1;
  END IF;

  SELECT i.parent_id INTO holder FROM items i WHERE i.id = vendor FOR UPDATE;
  IF now_state <> 1 OR NOT (holder <=> cell) THEN
    RETURN -4;
  END IF;

  SELECT g.global_Tick_Count DIV 1000 INTO clock FROM galaxy g WHERE g.galaxy_id = 2;
  SELECT s.value INTO whole FROM trade_settings s WHERE s.name = 'vendor_condition';
  UPDATE items i SET i.oX = inOX, i.oY = inOY, i.oZ = inOZ, i.oW = inOW, i.x = inX, i.y = inY, i.z = inZ WHERE i.id = vendor;
  UPDATE vendors v SET v.state = 2, v.x = worldX, v.z = worldZ, v.initialized_at = clock, v.charged_until = clock, v.empty_since = clock, v.warned = 0, v.vendor_condition = whole
    WHERE v.id = vendor;

  -- its city, for the lists
  SELECT sf_NearestBazaar(v.planet_id, worldX, worldZ) INTO bazaar FROM vendors v WHERE v.id = vendor;
  UPDATE vendors v INNER JOIN commerce_bazaar b ON (b.bazaar_id = bazaar)
     SET v.region_id = b.region_id, v.region = SUBSTRING_INDEX(SUBSTRING_INDEX(b.bazaar_string, '.', 2), '.', -1) WHERE v.id = vendor;

  RETURN 1;

END $$

DELIMITER ;

-- Vendors that stand already get their city.
UPDATE vendors v INNER JOIN commerce_bazaar b ON (b.bazaar_id = sf_NearestBazaar(v.planet_id, v.x, v.z))
   SET v.region_id = b.region_id, v.region = SUBSTRING_INDEX(SUBSTRING_INDEX(b.bazaar_string, '.', 2), '.', -1)
 WHERE v.state = 2 AND v.region = '';

SET SQL_MODE=@OLD_SQL_MODE;
