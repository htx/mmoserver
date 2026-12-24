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
-- Definition of function `sf_VendorPay`
--

DROP FUNCTION IF EXISTS `sf_VendorPay`;

DELIMITER $$

/*!50003 SET @TEMP_SQL_MODE=@@SQL_MODE, SQL_MODE='STRICT_TRANS_TABLES,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ $$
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
/*!50003 SET SESSION SQL_MODE=@TEMP_SQL_MODE */  $$

DELIMITER ;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
