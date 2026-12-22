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

use swganh;

--
-- Definition of procedure `sp_ResourceFill`
--

DROP PROCEDURE IF EXISTS `sp_ResourceFill`;

DELIMITER $$

CREATE PROCEDURE `sp_ResourceFill`(OUT filled INT) SQL SECURITY INVOKER
BEGIN
  ##
  ## sp_ResourceFill(filled)
  ##
  ## Spawns a resource for every place without one:
  ##   native   each planet's own types, on their planet
  ##   jtl      the Jump to Lightspeed ones, each type on one planet
  ##   iron     any iron
  ##   minimum  one of the family, so there always is one
  ##   random   any type
  ## resource_pools says how many the last three have. A minimum place (or a
  ## planet's water) goes to one of the random pool where there is one that
  ## fits; the random pool then gets the new resource.
  ##
  DECLARE place_pool VARCHAR(16);
  DECLARE place_family VARCHAR(40);
  DECLARE place_type INT UNSIGNED;
  DECLARE stand_in BIGINT UNSIGNED;
  DECLARE new_id BIGINT UNSIGNED;
  DECLARE found INT;
  DECLARE CONTINUE HANDLER FOR NOT FOUND SET found = 0;

  SET filled = 0;
  fill: LOOP
    SET found = 1;
    SELECT s.pool, s.family, s.type_id INTO place_pool, place_family, place_type
      FROM resource_spawn_rules s
      LEFT JOIN resources r ON r.type_id = s.type_id AND r.active = 1 AND r.pool = s.pool
     WHERE s.pool IN ('native', 'jtl') AND r.id IS NULL
     ORDER BY s.type_id LIMIT 1;

    IF found = 0 THEN
      -- The random pool last: the others may take from it.
      SET found = 1;
      SELECT p.pool, p.family, NULL INTO place_pool, place_family, place_type
        FROM resource_pools p
       WHERE p.amount > (SELECT COUNT(*)
                           FROM resources r
                           JOIN resource_spawn_rules s ON s.type_id = r.type_id
                          WHERE r.active = 1 AND r.pool = p.pool
                            AND (p.family = '' OR s.family = p.family))
       ORDER BY p.pool = 'random', p.pool, p.family LIMIT 1;
      IF found = 0 THEN
        LEAVE fill;
      END IF;
    END IF;

    SET stand_in = NULL;
    IF place_pool = 'minimum' OR (place_pool = 'native' AND place_family = 'water') THEN
      SELECT r.id INTO stand_in
        FROM resources r
        JOIN resource_spawn_rules s ON s.type_id = r.type_id
       WHERE r.active = 1 AND r.pool = 'random' AND s.pool <> 'jtl' AND s.family = place_family
         AND (place_type IS NULL OR r.type_id = place_type)
       ORDER BY RAND() LIMIT 1;
    END IF;

    IF stand_in IS NOT NULL THEN
      UPDATE resources SET pool = place_pool WHERE id = stand_in;
    ELSE
      CALL sp_ResourceSpawnOne(COALESCE(place_type, sf_ResourceRandomType(place_pool, place_family)), place_pool, new_id);
      IF new_id IS NULL THEN
        LEAVE fill;     -- no name to be had: the next time
      END IF;
      SET filled = filled + 1;
    END IF;
  END LOOP;
END $$

DELIMITER ;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
