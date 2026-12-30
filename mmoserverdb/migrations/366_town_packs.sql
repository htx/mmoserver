-- Packs of weak animals about the towns (docs/SPAWNS.md, "About the towns").
-- Needs the ZoneServer that comes with it: an older one takes them for camps
-- and puts them down at its start.
--
-- The towns had such areas for beginners from the start: the notes of Publish 1
-- (13 August 2003) expand them and add large harmless creatures, and players
-- name minor worrts and lesser womp rats outside Mos Eisley, Mos Espa and Mos
-- Entha (wiki). How many there were is in no source: the numbers are ours.
--
-- The kinds are the planet's wild ones up to level 6. Each row is a copy of
-- its lair's, 20000 further on: an invisible lair, whose animals come back
-- within a minute after their corpse has gone. A kind can be left out with a count of 0.

INSERT INTO swganh.attributes (name, internal, attribute_internal_description)
  SELECT 'lair_pack', 1, 'A few animals about a town, without a lair'
  FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM swganh.attributes WHERE name = 'lair_pack');

INSERT INTO swganh.config_server_attributes (id, attribute, attribute_description)
  SELECT m.next_id, 'Packs_Near_Towns', 'Lairs - how many packs of weak animals are about a player near a town (0: none)'
  FROM (SELECT COALESCE(MAX(id), 0) + 1 AS next_id FROM swganh.config_server_attributes) m
  WHERE NOT EXISTS (SELECT 1 FROM swganh.config_server_attributes WHERE attribute = 'Packs_Near_Towns');

INSERT INTO swganh.config_server (id, server_name, config_attributes_id, value)
  SELECT (SELECT COALESCE(MAX(id), 0) + 1 FROM swganh.config_server), 'all', csa.id, '5'
  FROM swganh.config_server_attributes csa
  WHERE csa.attribute = 'Packs_Near_Towns'
    AND NOT EXISTS (SELECT 1 FROM swganh.config_server cs WHERE cs.server_name = 'all' AND cs.config_attributes_id = csa.id);

DROP TEMPORARY TABLE IF EXISTS swganh.pack_lairs;
CREATE TEMPORARY TABLE swganh.pack_lairs (id BIGINT PRIMARY KEY) COLLATE=utf8_general_ci
  SELECT l.id
  FROM swganh.lairs l
  WHERE l.family = 9 AND l.count > 0 AND l.id < 20000
    AND (SELECT MAX(n.level) FROM swganh.creature_groups g INNER JOIN swganh.non_persistent_npcs n ON (n.id = g.creature_id)
         WHERE g.creature_group_id = l.creature_group) <= 6
    -- with a level's distance from the towns: the wild ones, not the lairs that have a place of their own
    AND EXISTS (SELECT 1 FROM swganh.lair_attributes v INNER JOIN swganh.attributes a ON (a.id = v.attribute_id)
                WHERE v.lair_id = l.id AND a.name = 'lair_min_city_distance')
    AND NOT EXISTS (SELECT 1 FROM swganh.lair_attributes v INNER JOIN swganh.attributes a ON (a.id = v.attribute_id)
                    WHERE v.lair_id = l.id AND v.value <> '0'
                      AND a.name IN ('lair_invisible', 'lair_fix_position', 'lair_at_poi', 'lair_cell', 'lair_keep_height', 'lair_enemies', 'lair_wave_stages'));

INSERT IGNORE INTO swganh.lairs (id, creature_spawn_region, family, faction, lair_template, creature_group, count, spawn_x, spawn_y, spawn_z)
  SELECT l.id + 20000, l.creature_spawn_region, l.family, l.faction, l.lair_template, l.creature_group, 1, 0, 0, 0
  FROM swganh.lairs l INNER JOIN swganh.pack_lairs p ON (p.id = l.id);

INSERT IGNORE INTO swganh.lair_attributes (id, lair_id, attribute_id, value, `order`)
  SELECT v.id, v.lair_id + 20000, v.attribute_id,
         CASE a.name WHEN 'lair_wave_size' THEN 2 + v.lair_id % 3 WHEN 'lair_creatures_max_spawn_distance' THEN '15'
                     WHEN 'lair_creatures_respawn_delay' THEN '60000' ELSE v.value END, v.`order`
  FROM swganh.lair_attributes v INNER JOIN swganh.pack_lairs p ON (p.id = v.lair_id) INNER JOIN swganh.attributes a ON (a.id = v.attribute_id)
  WHERE a.name NOT IN ('lair_min_city_distance', 'lair_max_city_distance');

INSERT INTO swganh.lair_attributes (id, lair_id, attribute_id, value, `order`)
  SELECT 200000 + a.id, p.id + 20000, a.id, '1', 0
  FROM swganh.pack_lairs p INNER JOIN swganh.attributes a ON (a.name IN ('lair_invisible', 'lair_pack'))
  WHERE NOT EXISTS (SELECT 1 FROM swganh.lair_attributes v WHERE v.lair_id = p.id + 20000 AND v.attribute_id = a.id);

DROP TEMPORARY TABLE swganh.pack_lairs;
