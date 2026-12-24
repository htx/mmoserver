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
-- Definition of function `sf_VendorLog`
--

DROP FUNCTION IF EXISTS `sf_VendorLog`;

DELIMITER $$

/*!50003 SET @TEMP_SQL_MODE=@@SQL_MODE, SQL_MODE='STRICT_TRANS_TABLES,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ $$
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
/*!50003 SET SESSION SQL_MODE=@TEMP_SQL_MODE */  $$

DELIMITER ;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
