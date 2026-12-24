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
-- Definition of procedure `sp_TradeExpire`
--

DROP PROCEDURE IF EXISTS `sp_TradeExpire`;

DELIMITER $$

/*!50003 SET @TEMP_SQL_MODE=@@SQL_MODE, SQL_MODE='STRICT_TRANS_TABLES,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ $$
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
/*!50003 SET SESSION SQL_MODE=@TEMP_SQL_MODE */  $$

DELIMITER ;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
