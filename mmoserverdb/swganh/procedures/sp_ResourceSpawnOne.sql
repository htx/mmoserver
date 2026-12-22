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
-- Definition of procedure `sp_ResourceSpawnOne`
--

DROP PROCEDURE IF EXISTS `sp_ResourceSpawnOne`;

DELIMITER $$

CREATE PROCEDURE `sp_ResourceSpawnOne`(IN new_type INT UNSIGNED, IN new_pool VARCHAR(16), OUT new_id BIGINT UNSIGNED) SQL SECURITY INVOKER
BEGIN
  ##
  ## sp_ResourceSpawnOne(type, pool, id)
  ##
  ## A new resource of the type: its name, stats and lifetime (from
  ## resource_template), the planets it is on and how it lies on each of them
  ## (from resource_spawn_rules). id is NULL if there was no name for it.
  ##
  ## A resource lies in fields (src/Common/ResourceSpread.h): the planet is
  ## 4 to 8 fields of noise across, 0.35 to 0.6 of the noise counts as none
  ## (noiseMapBias), and noiseMapScale is the highest concentration there.
  ##
  DECLARE new_name VARCHAR(128);
  DECLARE attempts INT DEFAULT 0;
  DECLARE own_planet INT;
  DECLARE number_of_planets INT;
  DECLARE lowest_peak, highest_peak DOUBLE;

  SELECT IF(r.planets_max = 0, t.planet_id, NULL),
         IF(r.planets_max = 0, 1, r.planets_min + FLOOR(RAND() * (r.planets_max - r.planets_min + 1))),
         r.peak_min, r.peak_max
    INTO own_planet, number_of_planets, lowest_peak, highest_peak
    FROM resource_spawn_rules r
    JOIN resource_template t ON t.id = r.type_id
   WHERE r.type_id = new_type;

  SET new_id = NULL;

  -- Names are unique; try a few combinations before giving up on one.
  WHILE new_name IS NULL AND attempts < 20 DO
    SELECT CONCAT(
             (SELECT name FROM resource_name_begin ORDER BY RAND() LIMIT 1),
             (SELECT name FROM resource_name_end ORDER BY RAND() LIMIT 1))
      INTO new_name;
    IF EXISTS (SELECT 1 FROM resources WHERE name = new_name) THEN
      SET new_name = NULL;
    END IF;
    SET attempts = attempts + 1;
  END WHILE;

  IF new_name IS NOT NULL AND number_of_planets IS NOT NULL THEN
    SELECT GREATEST(COALESCE(MAX(id) + 1, 0), 352135131311) INTO new_id FROM resources;

    INSERT INTO resources
          (id, name, type_id, er, cr, cd, dr, fl, hr, ma, oq, sr, ut, pe,
           spawn_date, spawn_end, active, pool)
    SELECT new_id, new_name, t.id,
           RAND() * (t.er_max - t.er_min) + t.er_min,
           RAND() * (t.cr_max - t.cr_min) + t.cr_min,
           RAND() * (t.cd_max - t.cd_min) + t.cd_min,
           RAND() * (t.dr_max - t.dr_min) + t.dr_min,
           RAND() * (t.fl_max - t.fl_min) + t.fl_min,
           RAND() * (t.hr_max - t.hr_min) + t.hr_min,
           RAND() * (t.ma_max - t.ma_min) + t.ma_min,
           RAND() * (t.oq_max - t.oq_min) + t.oq_min,
           RAND() * (t.sr_max - t.sr_min) + t.sr_min,
           RAND() * (t.ut_max - t.ut_min) + t.ut_min,
           RAND() * (t.pe_max - t.pe_min) + t.pe_min,
           NOW(),
           DATE_ADD(NOW(), INTERVAL ROUND((RAND() * (t.time_max - t.time_min) + t.time_min) * 1440) MINUTE),
           1, new_pool
      FROM resource_template t
     WHERE t.id = new_type;

    -- The inner LIMIT also keeps each planet's x1, y1 and fields one number.
    INSERT INTO resources_spawn_config
          (resource_id, planet_id, noiseMapBoundsX1, noiseMapBoundsX2,
           noiseMapBoundsY1, noiseMapBoundsY2, noiseMapOctaves,
           noiseMapFrequency, noiseMapPersistence, noiseMapScale, noiseMapBias)
    SELECT new_id, planet_id, x1, x1 + fields, y1, y1 + fields, 3, 1,
           0.3 + RAND() * 0.2,
           lowest_peak + RAND() * (highest_peak - lowest_peak),
           0.35 + RAND() * 0.25
      FROM (SELECT planet_id, RAND() * 1000 AS x1, RAND() * 1000 AS y1, 4 + RAND() * 4 AS fields
              FROM planet
             WHERE planet_id BETWEEN 0 AND 9
               AND (own_planet IS NULL OR planet_id = own_planet)
             ORDER BY RAND() LIMIT number_of_planets) AS places;
  END IF;
END $$

DELIMITER ;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
