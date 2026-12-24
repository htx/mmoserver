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
-- Definition of procedure `sp_VendorsDue`
--

DROP PROCEDURE IF EXISTS `sp_VendorsDue`;

DELIMITER $$

/*!50003 SET @TEMP_SQL_MODE=@@SQL_MODE, SQL_MODE='STRICT_TRANS_TABLES,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ $$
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
/*!50003 SET SESSION SQL_MODE=@TEMP_SQL_MODE */  $$

DELIMITER ;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
