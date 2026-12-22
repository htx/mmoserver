-- Lair_Wild_Per_Area (docs/SPAWNS.md): the creature lairs in the wild appear
-- around players who are outdoors. This is how many there are at most
-- within 350 m of a player. 0 puts them all in the world at the zone's
-- start instead, each `lairs` row's count of them, as before. A server
-- setting for every zone ('all'); a zone's own row overrides it.

-- The tables' ids are not numbered by the database: take the next free one,
-- and find the setting by name.
INSERT INTO swganh.config_server_attributes (id, attribute, attribute_description)
  SELECT m.next_id, 'Lair_Wild_Per_Area',
         'Lairs - how many wild creature lairs appear around a player (0: all over the planet at the zone''s start)'
  FROM (SELECT COALESCE(MAX(id), 0) + 1 AS next_id FROM swganh.config_server_attributes) m
  WHERE NOT EXISTS (SELECT 1 FROM swganh.config_server_attributes WHERE attribute = 'Lair_Wild_Per_Area');

INSERT INTO swganh.config_server (id, server_name, config_attributes_id, value)
  SELECT (SELECT COALESCE(MAX(id), 0) + 1 FROM swganh.config_server), 'all', csa.id, '3'
  FROM swganh.config_server_attributes csa
  WHERE csa.attribute = 'Lair_Wild_Per_Area'
    AND NOT EXISTS (SELECT 1 FROM swganh.config_server cs WHERE cs.server_name = 'all' AND cs.config_attributes_id = csa.id);
