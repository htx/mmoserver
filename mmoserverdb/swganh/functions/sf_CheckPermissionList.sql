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
-- Definition of function `sf_CheckPermissionList`
--

DROP FUNCTION IF EXISTS `sf_CheckPermissionList`;

DELIMITER $$

-- Whether a character is on a list, by name or with their guild: 0 yes, 1 nobody of that name, 2 no, 3 yes and the owner. Admins count as on the entry and hopper lists.
CREATE FUNCTION sf_CheckPermissionList(structure_id BIGINT(20), name CHAR(255), listname CHAR(255)) RETURNS INT(11) SQL SECURITY INVOKER
BEGIN
  DECLARE nameId BIGINT(20) DEFAULT (SELECT c.id FROM characters c WHERE STRCMP(LOWER(c.firstname), LOWER(name)) = 0 LIMIT 1);
  DECLARE guildId INT(10) UNSIGNED DEFAULT NULL;
  IF nameId IS NULL THEN RETURN 1; END IF;
  IF LOWER(listname) IN ('entry', 'ban') THEN
    SET guildId = (SELECT m.guild_id FROM guild_members m WHERE m.character_id = nameId);
  END IF;
  IF NOT EXISTS (SELECT 1 FROM structure_admin_data a WHERE a.StructureID = structure_id AND (a.PlayerID = nameId OR a.PlayerID = guildId)
      AND (a.AdminType = listname OR (LOWER(listname) IN ('entry', 'hopper') AND a.AdminType = 'ADMIN'))) THEN
    RETURN 2;
  END IF;
  IF EXISTS (SELECT 1 FROM structures s WHERE s.ID = structure_id AND s.owner = nameId) THEN RETURN 3; END IF;
  RETURN 0;
END $$

DELIMITER ;
/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
