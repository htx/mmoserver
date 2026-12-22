-- Places where no wild or mission lair and no camp appears (docs/SPAWNS.md),
-- beside the no-build areas of planet_regions, water, and the client's placed
-- objects (static_objects): circles, in metres. Building is not affected.
-- Add a row for any other place that should stay clear.
CREATE TABLE IF NOT EXISTS swganh.no_spawn_areas (
  id int(10) unsigned NOT NULL AUTO_INCREMENT,
  planet_id int(10) unsigned NOT NULL,
  x float NOT NULL,
  z float NOT NULL,
  radius float NOT NULL,
  what varchar(64) NOT NULL DEFAULT '',
  PRIMARY KEY (id),
  UNIQUE KEY place (planet_id, x, z)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

-- Lok's lava, around Mount Chaolt: ground textures in the client's terrain
-- (rock_lok_lava, rock_lok_glowinglava), not water, so the heightmap's water
-- bit does not have it. No other planet has any.
INSERT IGNORE INTO swganh.no_spawn_areas (planet_id, x, z, radius, what) VALUES
  (4, 2952, -4764, 195, 'lava, Mount Chaolt'),
  (4, 3240, -4584, 130, 'lava, Mount Chaolt'),
  (4, 2592, -4572, 60, 'lava, Mount Chaolt'),
  (4, 2652, -4836, 50, 'lava, Mount Chaolt'),
  (4, 3132, -4980, 50, 'lava, Mount Chaolt'),
  (4, 2964, -4416, 45, 'lava, Mount Chaolt');
