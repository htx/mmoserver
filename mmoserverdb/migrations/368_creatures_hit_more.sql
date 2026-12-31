-- Creatures hit more often (docs/COMBAT.md, "The combat rules"). The guides of 2004 print
-- a base chance to hit for each creature, 25 to 30 % for the weak ones; how it goes
-- into the formula is in no source, and alone it made for fights in which hardly
-- anything hit. So many points come on top for everything but pets and droids:
-- our own choice, to be changed here (read when a zone starts; 0: as printed).

INSERT INTO swganh.config_server_attributes (id, attribute, attribute_description)
  SELECT m.next_id, 'Creatures_Hit_More', 'Combat - so many points are added to the chance to hit of creatures and NPCs (0: as the guides print it)'
  FROM (SELECT COALESCE(MAX(id), 0) + 1 AS next_id FROM swganh.config_server_attributes) m
  WHERE NOT EXISTS (SELECT 1 FROM swganh.config_server_attributes WHERE attribute = 'Creatures_Hit_More');

INSERT INTO swganh.config_server (id, server_name, config_attributes_id, value)
  SELECT (SELECT COALESCE(MAX(id), 0) + 1 FROM swganh.config_server), 'all', csa.id, '20'
  FROM swganh.config_server_attributes csa
  WHERE csa.attribute = 'Creatures_Hit_More'
    AND NOT EXISTS (SELECT 1 FROM swganh.config_server cs WHERE cs.server_name = 'all' AND cs.config_attributes_id = csa.id);
