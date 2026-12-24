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
-- Definition of function `sf_VendorClose`
--

DROP FUNCTION IF EXISTS `sf_VendorClose`;

DELIMITER $$

/*!50003 SET @TEMP_SQL_MODE=@@SQL_MODE, SQL_MODE='STRICT_TRANS_TABLES,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ $$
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
/*!50003 SET SESSION SQL_MODE=@TEMP_SQL_MODE */  $$

DELIMITER ;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
