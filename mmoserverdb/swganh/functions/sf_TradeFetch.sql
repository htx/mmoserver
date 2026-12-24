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
-- Definition of function `sf_TradeFetch`
--

DROP FUNCTION IF EXISTS `sf_TradeFetch`;

DELIMITER $$

/*!50003 SET @TEMP_SQL_MODE=@@SQL_MODE, SQL_MODE='STRICT_TRANS_TABLES,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ $$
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
/*!50003 SET SESSION SQL_MODE=@TEMP_SQL_MODE */  $$

DELIMITER ;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
