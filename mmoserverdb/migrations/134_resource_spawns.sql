-- How resources spawn (docs/SPAWNS.md, "Resources"): what there always is, on
-- how many planets, how much of it at most, and what follows when one ends.
-- From Lunariel's "Guide to Resource Shifts" (players' observations of the
-- pre-CU game, Patch 13.1 to Publish 15; swglegends.com wiki). A server can
-- tune both tables; sp_ResourceSpawnOne and sp_ResourceRotate read them.

-- The place each spawned resource holds.
ALTER TABLE swganh.resources ADD COLUMN IF NOT EXISTS
  pool ENUM('native', 'jtl', 'iron', 'minimum', 'random') NULL DEFAULT NULL;

-- pool: native (each planet's own), jtl and iron have places of their own;
-- open is for the minimum and the random pool; none never spawns (scrap, and
-- the mixtures crafters make). planets_max 0: the type's own planet. peak:
-- the highest concentration on a planet is between these.
CREATE TABLE IF NOT EXISTS swganh.resource_spawn_rules (
  type_id INT(11) UNSIGNED NOT NULL,
  pool ENUM('native', 'jtl', 'iron', 'open', 'none') NOT NULL,
  family VARCHAR(40) NOT NULL,
  planets_min TINYINT UNSIGNED NOT NULL,
  planets_max TINYINT UNSIGNED NOT NULL,
  peak_min DOUBLE NOT NULL,
  peak_max DOUBLE NOT NULL,
  PRIMARY KEY (type_id),
  KEY (pool, family)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;

DELETE FROM swganh.resource_spawn_rules;
INSERT INTO swganh.resource_spawn_rules (type_id, pool, family, planets_min, planets_max, peak_min, peak_max)
SELECT id, pool, family,
       IF(pool = 'native', 0, IF(pool = 'open' AND family NOT LIKE '%unknown' AND family NOT IN
          ('ore_extrusive', 'ore_intrusive', 'fuel_petrochem_solid_known', 'fuel_petrochem_liquid_known'), 8, 1)),
       CASE WHEN pool = 'native' THEN 0
            WHEN pool = 'jtl' THEN 1
            WHEN pool = 'iron' OR family LIKE '%unknown' OR family IN
                 ('ore_extrusive', 'ore_intrusive', 'fuel_petrochem_solid_known', 'fuel_petrochem_liquid_known') THEN 3
            ELSE 8 END,
       -- The best places: "up to 99%, often in the 90s" for Jump to Lightspeed
       -- resources, chemicals and inert gas; ore, water, wind and sun reach the
       -- 70s at most; the rest lies between.
       CASE WHEN high THEN 0.90 WHEN low THEN 0.50 ELSE 0.75 END,
       CASE WHEN high THEN 0.99 WHEN low THEN 0.75 ELSE 0.95 END
  FROM (SELECT t.id,
               CASE WHEN t.id BETWEEN 682 AND 689 THEN 'jtl'
                    WHEN t.type_swg LIKE '%smelted%' THEN 'none'
                    WHEN c.typename = 'iron' THEN 'iron'
                    WHEN t.planet_id BETWEEN 0 AND 9 AND c.typename NOT LIKE 'ore_%' THEN 'native'
                    WHEN c.typename IN ('fruit', 'vegetable') THEN 'none'
                    ELSE 'open' END AS pool,
               IF(c.typename = 'petrochem_inert', t.type_swg, c.typename) AS family,
               t.id BETWEEN 682 AND 689 OR c.typename LIKE 'gas_inert%' OR c.typename LIKE 'fuel_petrochem_liquid%'
                 OR c.typename IN ('petrochem_inert', 'fiberplast') AS high,
               c.typename LIKE 'ore_%' OR c.typename = 'water' OR c.typename LIKE 'energy_renewable%' AS low
          FROM swganh.resource_template t
          JOIN swganh.resource_categories c ON c.id = t.category_id) AS types;

-- How many there always are.
CREATE TABLE IF NOT EXISTS swganh.resource_pools (
  pool ENUM('iron', 'minimum', 'random') NOT NULL,
  family VARCHAR(40) NOT NULL DEFAULT '',
  amount TINYINT UNSIGNED NOT NULL,
  PRIMARY KEY (pool, family)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;

REPLACE INTO swganh.resource_pools (pool, family, amount) VALUES
  ('iron', '', 14),
  ('minimum', 'steel', 1), ('minimum', 'copper', 1), ('minimum', 'aluminum', 1),
  ('minimum', 'ore_extrusive', 1), ('minimum', 'ore_intrusive', 1), ('minimum', 'ore_carbonate', 1),
  ('minimum', 'gemstone_crystalline', 1), ('minimum', 'gemstone_amorphous', 1),
  ('minimum', 'radioactive_known', 1), ('minimum', 'fuel_petrochem_solid_known', 1),
  ('minimum', 'fuel_petrochem_liquid_known', 1),
  ('minimum', 'petrochem_inert_polymer', 2), ('minimum', 'petrochem_inert_lubricating_oil', 2),
  ('random', '', 27);

-- 6 to 11 days for all of these; some had 0 to 11.
UPDATE swganh.resource_template SET time_min = 6 WHERE time_min = 0;

-- What is spawned now keeps its name, stats and time, gets its place, and
-- lies in fields (sp_ResourceSpawnOne has the numbers).
UPDATE swganh.resources r
  JOIN swganh.resource_spawn_rules s ON s.type_id = r.type_id
   SET r.pool = IF(s.pool IN ('native', 'jtl', 'iron'), s.pool, 'random'), r.spawn_date = r.spawn_date
 WHERE r.active = 1 AND r.pool IS NULL;

-- One more of a type that has its own place (the first spawns made some) is
-- of the random pool.
UPDATE swganh.resources r
  JOIN (SELECT id, ROW_NUMBER() OVER (PARTITION BY type_id ORDER BY spawn_end DESC, id) AS place
          FROM swganh.resources
         WHERE active = 1 AND pool IN ('native', 'jtl')) AS ranked ON ranked.id = r.id
   SET r.pool = 'random', r.spawn_date = r.spawn_date
 WHERE ranked.place > 1;

UPDATE swganh.resources r
  JOIN (SELECT resources.id, s.family,
               ROW_NUMBER() OVER (PARTITION BY s.family ORDER BY resources.pool = 'minimum' DESC, spawn_end DESC, id) AS place
          FROM swganh.resources
          JOIN swganh.resource_spawn_rules s ON s.type_id = resources.type_id AND s.pool = 'open'
         WHERE active = 1 AND resources.pool IN ('minimum', 'random')) AS ranked ON ranked.id = r.id
  JOIN swganh.resource_pools p ON p.pool = 'minimum' AND p.family = ranked.family
   SET r.pool = 'minimum', r.spawn_date = r.spawn_date
 WHERE ranked.place <= p.amount AND r.pool = 'random';

UPDATE swganh.resources_spawn_config c
  JOIN swganh.resources r ON r.id = c.resource_id AND r.active = 1
  JOIN swganh.resource_spawn_rules s ON s.type_id = r.type_id
   SET c.noiseMapBoundsX1 = RAND() * 1000, c.noiseMapBoundsY1 = RAND() * 1000,
       c.noiseMapFrequency = 4 + RAND() * 4,
       c.noiseMapOctaves = 3, c.noiseMapPersistence = 0.3 + RAND() * 0.2,
       c.noiseMapScale = s.peak_min + RAND() * (s.peak_max - s.peak_min),
       c.noiseMapBias = 0.35 + RAND() * 0.25;
UPDATE swganh.resources_spawn_config c
  JOIN swganh.resources r ON r.id = c.resource_id AND r.active = 1
   SET c.noiseMapBoundsX2 = c.noiseMapBoundsX1 + c.noiseMapFrequency,
       c.noiseMapBoundsY2 = c.noiseMapBoundsY1 + c.noiseMapFrequency,
       c.noiseMapFrequency = 1;
