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
-- Definition of function `sf_VendorCreate`
--

DROP FUNCTION IF EXISTS `sf_VendorCreate`;

DELIMITER $$

CREATE FUNCTION `sf_VendorCreate`(who BIGINT(20) UNSIGNED, which INT(11) UNSIGNED, vendor_name TEXT CHARSET utf8) RETURNS bigint(20) SQL SECURITY INVOKER
BEGIN

--
-- Makes a vendor of a design (vendor_designs) and puts it into the player's inventory.
-- Whether there is room is for the zone to know, before it asks.
--
-- Returns the vendor's id, or, with nothing changed,
--  -1 no such player or design    -2 he can't hire that one
--  -3 he has as many as he may    -4 he has one that isn't initialized yet
--
-- His inventory is locked first, so two requests at once wait for each other. Tables are
-- read without a lock only after that: what was read before would be old. Call it as a
-- statement of its own, like all sf_Vendor functions: each is one transaction. They lock
-- the vendor before the thing (sf_TradeList has the whole order).
--

  DECLARE pockets BIGINT(20) UNSIGNED DEFAULT NULL;
  DECLARE design_kind INT DEFAULT NULL;
  DECLARE thing_type INT DEFAULT NULL;
  DECLARE needed INT DEFAULT NULL;
  DECLARE places INT DEFAULT 0;
  DECLARE hired INT DEFAULT 0;
  DECLARE owned INT DEFAULT 0;
  DECLARE waiting INT DEFAULT 0;
  DECLARE clock BIGINT DEFAULT NULL;
  DECLARE vendor BIGINT(20) UNSIGNED DEFAULT NULL;

  -- a missing row leaves the variable as it was
  DECLARE CONTINUE HANDLER FOR NOT FOUND BEGIN END;

  SELECT i.id INTO pockets FROM inventories i WHERE i.id = who + 1 FOR UPDATE;
  SELECT d.kind, d.item_type, d.hiring INTO design_kind, thing_type, needed FROM vendor_designs d WHERE d.id = which AND d.item_type > 0;
  IF pockets IS NULL OR design_kind IS NULL THEN
    RETURN -1;
  END IF;

  -- skill mods: 29 manage_vendor, 30 hiring
  SELECT IFNULL(SUM(IF(m.skillmod_id = 29, m.value, 0)), 0), IFNULL(SUM(IF(m.skillmod_id = 30, m.value, 0)), 0) INTO places, hired
    FROM character_skills c INNER JOIN skills_skillmods m ON (m.skill_id = c.skill_id)
    WHERE c.character_id = who AND m.skillmod_id IN (29, 30);
  IF hired < needed THEN
    RETURN -2;
  END IF;

  SELECT COUNT(*), IFNULL(SUM(v.state < 2), 0) INTO owned, waiting FROM vendors v WHERE v.owner_id = who AND v.state < 3;
  IF waiting > 0 THEN
    RETURN -4;
  ELSEIF owned >= places THEN
    RETURN -3;
  END IF;

  -- whoever comes: one of the players' races, man or woman
  IF which = 100 THEN
    SELECT d.id, d.item_type INTO which, thing_type FROM vendor_designs d WHERE d.kind = 2 AND d.hiring = 50 AND d.item_type > 0 ORDER BY RAND() LIMIT 1;
  END IF;

  SELECT sf_DefaultItemCreate(32, thing_type, who + 1, 0, 99, 0, 0, 0, vendor_name) INTO vendor;
  SELECT g.global_Tick_Count DIV 1000 INTO clock FROM galaxy g WHERE g.galaxy_id = 2;
  INSERT INTO vendors (id, owner_id, kind, design, name, created_at) VALUES (vendor, who, design_kind, which, vendor_name, clock);

  RETURN vendor;

END $$

DELIMITER ;
/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
