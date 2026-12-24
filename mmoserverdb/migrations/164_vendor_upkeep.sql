-- The upkeep of players' vendors (KNOWN_ISSUES #106).
--
-- A vendor costs credits for every hour of the galaxy's clock, which stands still while the
-- ChatServer is down. They come out of its pool; without them its condition falls, and
-- at 0 nothing new can be put up there until somebody pays. A vendor without anything for
-- sale is removed after a while. The numbers are in trade_settings. The functions are the
-- ones in swganh/functions and swganh/procedures; they are here for databases that only
-- get their migrations.
--
-- Run it together with the ChatServer, which charges, and the ZoneServer, where one pays.
-- Not without the ZoneServer: vendors would run down with no way to pay. Safe to run twice.
USE swganh;

ALTER TABLE vendors
  ADD COLUMN IF NOT EXISTS request BIGINT(20) UNSIGNED NOT NULL DEFAULT 0 COMMENT 'the last payment''s number: the same one isn''t carried out twice',
  MODIFY COLUMN charged_until BIGINT(20) UNSIGNED DEFAULT NULL COMMENT 'the hours up to then are paid, or were taken from the condition',
  MODIFY COLUMN pool INT(10) UNSIGNED NOT NULL DEFAULT 0 COMMENT 'credits for the upkeep',
  MODIFY COLUMN warned TINYINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '1: its owner was told that it is empty';

-- Vendors made before this: their time begins now, once. Without that they would owe for
-- all hours since they were initialized, and be gone if they were empty for so long. The
-- first hour begins up to an hour later, so that they aren't all due in the same minute.
UPDATE vendors v, galaxy g SET v.charged_until = g.global_Tick_Count DIV 1000 + v.id % 3600, v.empty_since = IF(v.empty_since IS NULL, NULL, g.global_Tick_Count DIV 1000)
 WHERE g.galaxy_id = 2 AND v.state IN (1, 2) AND NOT EXISTS (SELECT 1 FROM trade_settings s WHERE s.name = 'vendor_repair_price');

INSERT IGNORE INTO trade_settings (name, value, source) VALUES
  ('vendor_repair_price', 1, 'credits for each point of the condition; swganh wiki, seen in search excerpts only'),
  ('vendor_fee_percent_efficiency', 80, 'client, string/en/skl_d.stf: Efficiency II'),
  ('vendor_fee_percent_master', 60, 'client, string/en/skl_d.stf: Master Merchant');

SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='STRICT_TRANS_TABLES,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION';

DROP FUNCTION IF EXISTS `sf_VendorPlace`;

DELIMITER $$

CREATE FUNCTION `sf_VendorPlace`(vendor BIGINT(20) UNSIGNED, who BIGINT(20) UNSIGNED, house BIGINT(20) UNSIGNED, cell BIGINT(20) UNSIGNED, inX FLOAT, inY FLOAT, inZ FLOAT) RETURNS bigint(20) SQL SECURITY INVOKER
BEGIN

--
-- Takes a vendor that isn't initialized yet out of its owner's inventory and puts it
-- into a cell of a house. Whether the house is public and he may place one there is for
-- the zone to know, before it asks. house 0 picks it up again.
--
-- Returns 1, also if it is there already, or, with nothing changed,
--  -1 no such vendor            -2 somebody else's
--  -3 initialized: it stays     -4 no such cell in that house
--  -8 the thing is neither in his inventory nor in a house
--

  DECLARE keeper BIGINT(20) UNSIGNED DEFAULT NULL;
  DECLARE now_state INT DEFAULT NULL;
  DECLARE holder BIGINT(20) UNSIGNED DEFAULT NULL;
  DECLARE stands_in BIGINT(20) UNSIGNED DEFAULT NULL;
  DECLARE planet INT DEFAULT NULL;
  DECLARE clock BIGINT DEFAULT NULL;

  -- a missing row leaves the variable as it was
  DECLARE CONTINUE HANDLER FOR NOT FOUND BEGIN END;

  SELECT v.owner_id, v.state INTO keeper, now_state FROM vendors v WHERE v.id = vendor FOR UPDATE;
  IF keeper IS NULL OR now_state = 3 THEN
    RETURN -1;
  ELSEIF keeper <> who THEN
    RETURN -2;
  ELSEIF now_state <> 0 AND now_state <> 1 THEN
    RETURN -3;
  END IF;

  SELECT i.parent_id INTO holder FROM items i WHERE i.id = vendor FOR UPDATE;
  SELECT c.parent_id INTO stands_in FROM structure_cells c WHERE c.id = holder;
  IF holder IS NULL OR (holder <> who + 1 AND stands_in IS NULL) THEN
    RETURN -8;
  END IF;

  IF house = 0 THEN
    UPDATE items i SET i.parent_id = who + 1, i.x = 0, i.y = 0, i.z = 0 WHERE i.id = vendor;
    UPDATE vendors v SET v.state = 0, v.structure_id = 0, v.cell_id = 0, v.planet_id = 0, v.x = 0, v.z = 0, v.empty_since = NULL, v.warned = 0 WHERE v.id = vendor;
    RETURN 1;
  END IF;

  SELECT s.zone INTO planet FROM structure_cells c INNER JOIN structures s ON (s.ID = c.parent_id) WHERE c.id = cell AND s.ID = house;
  IF planet IS NULL THEN
    RETURN -4;
  END IF;

  SELECT g.global_Tick_Count DIV 1000 INTO clock FROM galaxy g WHERE g.galaxy_id = 2;
  UPDATE items i SET i.parent_id = cell, i.x = inX, i.y = inY, i.z = inZ WHERE i.id = vendor;
  UPDATE vendors v SET v.state = 1, v.structure_id = house, v.cell_id = cell, v.planet_id = planet, v.empty_since = IFNULL(v.empty_since, clock) WHERE v.id = vendor;

  RETURN 1;

END $$

DELIMITER ;

DROP FUNCTION IF EXISTS `sf_VendorRate`;

DELIMITER $$

CREATE FUNCTION `sf_VendorRate`(who BIGINT(20) UNSIGNED) RETURNS int(11) READS SQL DATA SQL SECURITY INVOKER
BEGIN

--
-- What one of his vendors costs in an hour, by the skills he has now: 15 credits ("DocSavag's
-- Guide to the Merchant Profession", official forums, 16 September 2004), 80% of it with
-- Efficiency II, 60% for a Master Merchant (the client's texts of the two skills).
--

  DECLARE fee INT DEFAULT 0;
  DECLARE percent INT DEFAULT 100;

  -- a missing row leaves the variable as it was
  DECLARE CONTINUE HANDLER FOR NOT FOUND BEGIN END;

  SELECT s.value INTO fee FROM trade_settings s WHERE s.name = 'vendor_fee_hour';
  -- the skills, not the commands: both skills bring the same one
  SELECT s.value INTO percent FROM trade_settings s
    WHERE s.name = (SELECT IF(MAX(k.skill_name = 'crafting_merchant_master') = 1, 'vendor_fee_percent_master', 'vendor_fee_percent_efficiency')
      FROM character_skills c INNER JOIN skills k ON (k.skill_id = c.skill_id)
      WHERE c.character_id = who AND k.skill_name IN ('crafting_merchant_master', 'crafting_merchant_sales_02') HAVING COUNT(*) > 0);

  RETURN fee * percent DIV 100;

END $$

DELIMITER ;

DROP PROCEDURE IF EXISTS `sp_VendorSettle`;

DELIMITER $$

CREATE PROCEDURE `sp_VendorSettle`(IN vendor BIGINT(20) UNSIGNED, IN clock BIGINT) SQL SECURITY INVOKER
BEGIN

--
-- Charges a vendor for the whole hours that have gone by since it was charged last. Only
-- called by the other sf_Vendor functions, which have locked it and the account.
--
-- What the pool has pays hour by hour; each hour it can't takes vendor_condition_loss_hour
-- off the condition, down to 0. What is left in the pool for less than an hour stays.
-- Charged credits go to the galaxy's account 22.
--

  DECLARE keeper BIGINT(20) UNSIGNED DEFAULT NULL;
  DECLARE until_when BIGINT DEFAULT NULL;
  DECLARE credits_left BIGINT DEFAULT 0;
  DECLARE rate INT DEFAULT 0;
  DECLARE hours BIGINT DEFAULT 0;
  DECLARE paid BIGINT DEFAULT 0;
  DECLARE loss BIGINT DEFAULT 0;

  -- a missing row leaves the variable as it was
  DECLARE CONTINUE HANDLER FOR NOT FOUND BEGIN END;

  SELECT v.owner_id, v.charged_until, v.pool INTO keeper, until_when, credits_left FROM vendors v WHERE v.id = vendor AND v.state = 2;
  SET hours = IF(until_when IS NULL, 0, GREATEST(0, (clock - until_when) DIV 3600));

  IF hours > 0 THEN
    SET rate = sf_VendorRate(keeper);
    SET paid = IF(rate > 0, LEAST(hours, credits_left DIV rate), hours);
    SELECT s.value INTO loss FROM trade_settings s WHERE s.name = 'vendor_condition_loss_hour';
    UPDATE vendors v SET v.charged_until = until_when + hours * 3600, v.pool = credits_left - paid * rate,
        v.vendor_condition = GREATEST(0, CAST(v.vendor_condition AS SIGNED) - (hours - paid) * loss)
      WHERE v.id = vendor;
    IF paid * rate > 0 THEN
      UPDATE galaxy_account g SET g.account_credits = g.account_credits + paid * rate WHERE g.galaxy_id = 2 AND g.account_type = 22;
    END IF;
  END IF;

END $$

DELIMITER ;

DROP FUNCTION IF EXISTS `sf_VendorPay`;

DELIMITER $$

CREATE FUNCTION `sf_VendorPay`(vendor BIGINT(20) UNSIGNED, who BIGINT(20) UNSIGNED, amount BIGINT(20), from_cash BIGINT(20), request_number BIGINT(20) UNSIGNED) RETURNS bigint(20) SQL SECURITY INVOKER
BEGIN

--
-- Pays for a vendor, from_cash of it in cash, the rest from the bank. The hours up to now
-- are charged first. What the condition has lost is repaired from the payment, the rest
-- goes into the pool. The same request_number a second time changes nothing.
--
-- Returns what is in the pool then or, with nothing changed,
--  -1 no such vendor, or not initialized    -2 somebody else's
--  -5 the amount                            -6 not enough credits
--
-- Order of the locks: the galaxy's account, vendor, credits (see sp_VendorLock).
--

  DECLARE keeper BIGINT(20) UNSIGNED DEFAULT NULL;
  DECLARE now_state INT DEFAULT NULL;
  DECLARE last_request BIGINT(20) UNSIGNED DEFAULT 0;
  DECLARE credits_left BIGINT DEFAULT 0;
  DECLARE now_condition BIGINT DEFAULT 0;
  DECLARE whole BIGINT DEFAULT 0;
  DECLARE repair_price BIGINT DEFAULT 1;
  DECLARE points BIGINT DEFAULT 0;
  DECLARE highest BIGINT DEFAULT NULL;
  DECLARE cash BIGINT DEFAULT NULL;
  DECLARE bank BIGINT DEFAULT NULL;
  DECLARE clock BIGINT DEFAULT NULL;
  DECLARE line BIGINT DEFAULT NULL;
  DECLARE account BIGINT DEFAULT NULL;

  -- a missing row leaves the variable as it was
  DECLARE CONTINUE HANDLER FOR NOT FOUND BEGIN END;

  -- All locks before the first read without one, and the account's first (see sp_VendorLock).
  SELECT g.account_credits INTO account FROM galaxy_account g WHERE g.galaxy_id = 2 AND g.account_type = 22 FOR UPDATE;
  SELECT v.owner_id, v.state, v.request, v.pool INTO keeper, now_state, last_request, credits_left FROM vendors v WHERE v.id = vendor FOR UPDATE;
  IF keeper IS NULL OR now_state <> 2 THEN
    RETURN -1;
  ELSEIF keeper <> who THEN
    RETURN -2;
  ELSEIF last_request = request_number THEN
    RETURN credits_left;
  END IF;

  SELECT i.credits INTO cash FROM inventories i WHERE i.id = who + 1 FOR UPDATE;
  SELECT b.credits INTO bank FROM banks b WHERE b.id = who + 4 FOR UPDATE;

  SELECT s.value INTO highest FROM trade_settings s WHERE s.name = 'vendor_payment_max';
  IF amount IS NULL OR from_cash IS NULL OR amount < 1 OR amount > highest OR from_cash < 0 OR from_cash > amount THEN
    RETURN -5;
  END IF;

  IF cash IS NULL OR bank IS NULL OR cash < from_cash OR bank < amount - from_cash OR credits_left + amount > 2147483647 THEN
    RETURN -6;
  END IF;

  UPDATE inventories i SET i.credits = i.credits - from_cash WHERE i.id = who + 1;
  UPDATE banks b SET b.credits = b.credits - (amount - from_cash) WHERE b.id = who + 4;

  SELECT g.global_Tick_Count DIV 1000 INTO clock FROM galaxy g WHERE g.galaxy_id = 2;
  CALL sp_VendorSettle(vendor, clock);
  SELECT v.pool, v.vendor_condition INTO credits_left, now_condition FROM vendors v WHERE v.id = vendor;
  SELECT s.value INTO whole FROM trade_settings s WHERE s.name = 'vendor_condition';
  SELECT s.value INTO repair_price FROM trade_settings s WHERE s.name = 'vendor_repair_price';

  SET points = IF(repair_price > 0, LEAST(GREATEST(0, whole - now_condition), amount DIV repair_price), GREATEST(0, whole - now_condition));
  SET credits_left = credits_left + amount - points * repair_price;
  UPDATE vendors v SET v.pool = credits_left, v.vendor_condition = now_condition + points, v.request = request_number WHERE v.id = vendor;
  IF points * repair_price > 0 THEN
    UPDATE galaxy_account g SET g.account_credits = g.account_credits + points * repair_price WHERE g.galaxy_id = 2 AND g.account_type = 22;
  END IF;

  SELECT sf_VendorLog('vendor_pay', vendor, who, 0, amount, 0, 0) INTO line;
  UPDATE trade_log l SET l.from_cash = from_cash, l.from_bank = amount - from_cash WHERE l.id = line;

  RETURN credits_left;

END $$

DELIMITER ;

DROP FUNCTION IF EXISTS `sf_VendorTake`;

DELIMITER $$

CREATE FUNCTION `sf_VendorTake`(vendor BIGINT(20) UNSIGNED, who BIGINT(20) UNSIGNED, amount BIGINT(20), request_number BIGINT(20) UNSIGNED) RETURNS bigint(20) SQL SECURITY INVOKER
BEGIN

--
-- Takes credits out of a vendor's pool again, into its owner's cash. The hours up to now
-- are charged first. The same request_number a second time changes nothing.
--
-- Returns what is left in the pool or, with nothing taken,
--  -1 no such vendor, or not initialized    -2 somebody else's
--  -5 the amount                            -6 there isn't that much in it
--  -7 he can't carry that many credits
--
-- Order of the locks: the galaxy's account, vendor, credits (see sp_VendorLock).
--

  DECLARE keeper BIGINT(20) UNSIGNED DEFAULT NULL;
  DECLARE now_state INT DEFAULT NULL;
  DECLARE last_request BIGINT(20) UNSIGNED DEFAULT 0;
  DECLARE credits_left BIGINT DEFAULT 0;
  DECLARE highest BIGINT DEFAULT NULL;
  DECLARE cash BIGINT DEFAULT NULL;
  DECLARE clock BIGINT DEFAULT NULL;
  DECLARE line BIGINT DEFAULT NULL;
  DECLARE account BIGINT DEFAULT NULL;

  -- a missing row leaves the variable as it was
  DECLARE CONTINUE HANDLER FOR NOT FOUND BEGIN END;

  -- All locks before the first read without one, and the account's first (see sp_VendorLock).
  SELECT g.account_credits INTO account FROM galaxy_account g WHERE g.galaxy_id = 2 AND g.account_type = 22 FOR UPDATE;
  SELECT v.owner_id, v.state, v.request, v.pool INTO keeper, now_state, last_request, credits_left FROM vendors v WHERE v.id = vendor FOR UPDATE;
  IF keeper IS NULL OR now_state <> 2 THEN
    RETURN -1;
  ELSEIF keeper <> who THEN
    RETURN -2;
  ELSEIF last_request = request_number THEN
    RETURN credits_left;
  END IF;

  SELECT i.credits INTO cash FROM inventories i WHERE i.id = who + 1 FOR UPDATE;

  SELECT s.value INTO highest FROM trade_settings s WHERE s.name = 'vendor_payment_max';
  IF amount IS NULL OR amount < 1 OR amount > highest THEN
    RETURN -5;
  END IF;

  SELECT g.global_Tick_Count DIV 1000 INTO clock FROM galaxy g WHERE g.galaxy_id = 2;
  CALL sp_VendorSettle(vendor, clock);
  SELECT v.pool INTO credits_left FROM vendors v WHERE v.id = vendor;
  IF credits_left < amount THEN
    RETURN -6;
  ELSEIF cash IS NULL OR cash + amount > 2147483647 THEN
    RETURN -7;
  END IF;

  UPDATE inventories i SET i.credits = i.credits + amount WHERE i.id = who + 1;
  UPDATE vendors v SET v.pool = credits_left - amount, v.request = request_number WHERE v.id = vendor;

  SELECT sf_VendorLog('vendor_take', vendor, 0, 0, amount, 0, 0) INTO line;
  UPDATE trade_log l SET l.payee_id = who WHERE l.id = line;

  RETURN credits_left - amount;

END $$

DELIMITER ;

DROP FUNCTION IF EXISTS `sf_VendorTick`;

DELIMITER $$

CREATE FUNCTION `sf_VendorTick`(vendor BIGINT(20) UNSIGNED) RETURNS bigint(20) SQL SECURITY INVOKER
BEGIN

--
-- What time does to one vendor: the hours are charged, and one that has had nothing for
-- sale for vendor_empty_warning_days brings its owner a mail, after
-- vendor_empty_delete_days it is removed with what is in its stockroom (sf_VendorClose).
-- So is one that was never initialized. The ChatServer asks for those of which something
-- is due (sp_VendorsDue), every minute; it does no harm to ask more often.
--
-- Returns 0 nothing but hours, 1 warned, 2 removed.
--

  DECLARE now_state INT DEFAULT NULL;
  DECLARE since BIGINT DEFAULT NULL;
  DECLARE told INT DEFAULT 0;
  DECLARE for_sale INT DEFAULT 0;
  DECLARE clock BIGINT DEFAULT NULL;
  DECLARE warn_after BIGINT DEFAULT NULL;
  DECLARE remove_after BIGINT DEFAULT NULL;
  DECLARE line BIGINT DEFAULT NULL;

  -- a missing row leaves the variable as it was
  DECLARE CONTINUE HANDLER FOR NOT FOUND BEGIN END;

  -- What somebody is just putting up is there then: it isn't empty.
  CALL sp_VendorLock(vendor);
  SELECT COUNT(*) INTO for_sale FROM commerce_auction a WHERE a.bazaar_id = vendor AND a.type = 1;
  SELECT v.state, v.empty_since, v.warned INTO now_state, since, told FROM vendors v WHERE v.id = vendor;
  IF now_state IS NULL OR now_state NOT IN (1, 2) THEN
    RETURN 0;
  END IF;

  SELECT g.global_Tick_Count DIV 1000 INTO clock FROM galaxy g WHERE g.galaxy_id = 2;
  CALL sp_VendorSettle(vendor, clock);

  IF for_sale > 0 THEN
    UPDATE vendors v SET v.empty_since = NULL, v.warned = 0 WHERE v.id = vendor AND v.empty_since IS NOT NULL;
    RETURN 0;
  ELSEIF since IS NULL THEN
    UPDATE vendors v SET v.empty_since = clock, v.warned = 0 WHERE v.id = vendor;
    RETURN 0;
  END IF;

  SELECT s.value * 86400 INTO warn_after FROM trade_settings s WHERE s.name = 'vendor_empty_warning_days';
  SELECT s.value * 86400 INTO remove_after FROM trade_settings s WHERE s.name = 'vendor_empty_delete_days';

  -- Nobody loses one without the mail, and the days between, whatever the clock did.
  IF told = 0 AND since + warn_after <= clock THEN
    UPDATE vendors v SET v.warned = 1, v.empty_since = GREATEST(since, clock - warn_after) WHERE v.id = vendor;
    SELECT sf_VendorLog('vendor_warning', vendor, 0, 0, (remove_after - warn_after) DIV 86400, 0, 1) INTO line;
    RETURN 1;
  ELSEIF told = 1 AND since + remove_after <= clock THEN
    SELECT sf_VendorClose(vendor, 0, 2) INTO line;
    RETURN 2;
  END IF;

  RETURN 0;

END $$

DELIMITER ;

DROP PROCEDURE IF EXISTS `sp_VendorsDue`;

DELIMITER $$

CREATE PROCEDURE `sp_VendorsDue`() READS SQL DATA SQL SECURITY INVOKER
BEGIN

--
-- The vendors of which something is due by the galaxy's clock (sf_VendorTick): an hour, the
-- mail about an empty one, its end, or to note that it is empty from now on.
--

  DECLARE clock BIGINT DEFAULT 0;
  DECLARE warn_after BIGINT DEFAULT 0;
  DECLARE remove_after BIGINT DEFAULT 0;

  SELECT g.global_Tick_Count DIV 1000 INTO clock FROM galaxy g WHERE g.galaxy_id = 2;
  SELECT s.value * 86400 INTO warn_after FROM trade_settings s WHERE s.name = 'vendor_empty_warning_days';
  SELECT s.value * 86400 INTO remove_after FROM trade_settings s WHERE s.name = 'vendor_empty_delete_days';

  SELECT v.id FROM vendors v
    WHERE v.state IN (1, 2) AND ((v.state = 2 AND v.charged_until + 3600 <= clock)
      OR v.empty_since + IF(v.warned = 1, remove_after, warn_after) <= clock
      OR (v.empty_since IS NULL AND NOT EXISTS (SELECT 1 FROM commerce_auction a WHERE a.bazaar_id = v.id AND a.type = 1)))
    ORDER BY v.id LIMIT 500;

END $$

DELIMITER ;

SET SQL_MODE=@OLD_SQL_MODE;
