-- More animals about the towns (366_town_packs.sql): the first numbers were too
-- few in play. Ten packs in an area instead of five, unless somebody has set
-- another number already, and three to six animals in each instead of two to four.
-- Our own numbers, as before (docs/SPAWNS.md, "About the towns").

UPDATE swganh.config_server c
  INNER JOIN swganh.config_server_attributes a ON (a.id = c.config_attributes_id)
  SET c.value = '10'
  WHERE a.attribute = 'Packs_Near_Towns' AND c.value = '5';

UPDATE swganh.lair_attributes v
  INNER JOIN swganh.attributes a ON (a.id = v.attribute_id AND a.name = 'lair_wave_size')
  INNER JOIN swganh.lair_attributes p ON (p.lair_id = v.lair_id AND p.value = '1')
  INNER JOIN swganh.attributes pa ON (pa.id = p.attribute_id AND pa.name = 'lair_pack')
  SET v.value = 3 + v.lair_id % 4
  WHERE v.lair_id BETWEEN 20000 AND 29999;
