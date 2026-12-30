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
-- Definition of procedure `sp_PlanetaryMapLocations`
--

DROP PROCEDURE IF EXISTS `sp_PlanetaryMapLocations`;

DELIMITER $$

CREATE PROCEDURE `sp_PlanetaryMapLocations`(IN planetname CHAR(32)) SQL SECURITY INVOKER
BEGIN

  ##
  ## Stored Procedure
  ##
  ## Use: CALL sp_PlanetaryMapLocations(planetname);
  ##
  ## Returns: (planet map point list)
  
  DECLARE here INT DEFAULT NULL;
  SELECT planet.planet_id INTO here FROM planet WHERE planet.name = planetname LIMIT 1;

  SELECT
    planetmap.id,
    planetmap.name,
    planetmap.x,
    planetmap.z,
    planetmapcategory.main,
    planetmapcategory.sub,
    IF(EXISTS (SELECT 1 FROM map_manned m WHERE m.place_id = planetmap.id), 1, planetmap.icon)
  FROM planetmap
  INNER JOIN planetmapcategory on
    (planetmap.category_id = planetmapcategory.id)
  WHERE planetmap.planet_id = here

  -- registered cities, with what in them has a place on the map (client, datatables/player/planet_map_cat.iff)
  UNION ALL
  SELECT 343597383680 + c.id, c.name, c.x, c.z, 17, 0, 0 FROM player_cities c WHERE c.planet_id = here AND c.registered = 1
  UNION ALL
  SELECT s.ID, IF(s.name <> '', s.name, CONCAT(c.name, ' ', t.name)), s.x, s.z,
    CASE k.kind WHEN 'bank' THEN 2 WHEN 'cantina' THEN 3 WHEN 'cloning' THEN 5 WHEN 'garage' THEN 6 WHEN 'hospital' THEN 13 WHEN 'shuttleport' THEN 14 ELSE 51 END, 0,
    EXISTS (SELECT 1 FROM map_manned m WHERE m.place_id = s.ID)
  FROM player_cities c INNER JOIN city_structures cs ON (cs.city_id = c.id) INNER JOIN structures s ON (s.ID = cs.structure_id)
  INNER JOIN structure_type_data t ON (t.type = s.Type) INNER JOIN city_structure_kinds k ON (k.structure_type = s.Type)
  WHERE c.planet_id = here AND c.registered = 1 AND k.kind IN ('bank', 'cantina', 'cloning', 'garage', 'hospital', 'shuttleport', 'theater')

  -- "select the mission terminal tab ... ones sitting in the middle of nowhere are towns": registered or not (guide to player cities, 26 Feb 2005)
  UNION ALL
  SELECT 347892350976 + o.id, c.name, o.x, o.z, 41, CASE g.text_key WHEN 'mt_artisan' THEN 21 WHEN 'mt_scout' THEN 22 WHEN 'mt_entertainer' THEN 24
    WHEN 'mt_rebel' THEN 45 WHEN 'mt_imperial' THEN 46 ELSE 44 END, 0
  FROM player_cities c INNER JOIN city_objects o ON (o.city_id = c.id) INNER JOIN city_things g ON (g.id = o.thing)
  WHERE c.planet_id = here AND g.kind = 1 AND o.cell_id = 0 AND g.text_key <> 'mt_bounty_droid'
  UNION ALL
  SELECT 347892350976 + o.id, c.name, o.x, o.z, 19, CASE g.text_key WHEN 'st_brawler' THEN 20 WHEN 'st_artisan' THEN 21 WHEN 'st_scout' THEN 22 WHEN 'st_marksman' THEN 23
    WHEN 'st_entertainer' THEN 24 WHEN 'st_medic' THEN 25 ELSE 0 END, 0
  FROM player_cities c INNER JOIN city_objects o ON (o.city_id = c.id) INNER JOIN city_things g ON (g.id = o.thing)
  WHERE c.planet_id = here AND c.registered = 1 AND g.kind = 2 AND o.cell_id = 0

  -- vendors whose owners pay for it, as long as something is for sale there ("If this vendor is listed on the planetary ad campaign, it will be removed": client, auction.stf)
  UNION ALL
  SELECT v.id, v.name, v.x, v.z, 29, v.map_category, 0 FROM vendors v INNER JOIN vendor_map_categories m ON (m.category = v.map_category)
  WHERE v.planet_id = here AND v.state = 2 AND v.vendor_condition > 0 AND EXISTS (SELECT 1 FROM commerce_auction a WHERE a.bazaar_id = v.id AND a.type = 1);
  
END $$

DELIMITER ;
/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
