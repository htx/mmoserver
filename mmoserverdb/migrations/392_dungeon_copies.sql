-- Dungeons that every group has for itself (docs/DUNGEONS.md): which copies there are, who has which until when, and where those in there come home to. And the world in
-- which the client has them, `dungeon1`, which was never run: 48 Corellian Corvettes, sixteen of each of three kinds, with their rooms, and a place in each where the dead
-- wake up.
--
-- Needs migration 299 and the ZoneServer and ConnectionServer of the same day. Safe to run twice; without it there are no dungeons and everything else is as before.
USE swganh;

CREATE TABLE IF NOT EXISTS dungeon_copies (
  building BIGINT UNSIGNED NOT NULL COMMENT 'buildings.id',
  dungeon VARCHAR(40) NOT NULL COMMENT 'all with the same name are alike',
  planet_id INT NOT NULL,
  PRIMARY KEY (building),
  KEY dungeon (dungeon)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci COMMENT='one building each that a group can have for itself';

CREATE TABLE IF NOT EXISTS dungeon_runs (
  id INT UNSIGNED NOT NULL AUTO_INCREMENT,
  dungeon VARCHAR(40) NOT NULL,
  building BIGINT UNSIGNED NOT NULL,
  holds BIGINT UNSIGNED NULL DEFAULT NULL COMMENT 'the building, as long as it is theirs; NULL: over. Nobody else gets it meanwhile',
  purpose VARCHAR(40) NOT NULL DEFAULT '' COMMENT 'what they are there for: the script''s',
  leader BIGINT UNSIGNED NOT NULL,
  begun_at INT UNSIGNED NOT NULL COMMENT 'seconds since 1970',
  ends_at INT UNSIGNED NOT NULL,
  PRIMARY KEY (id),
  UNIQUE KEY holds (holds),
  KEY begun_at (begun_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci COMMENT='who has which copy, and until when';

CREATE TABLE IF NOT EXISTS dungeon_guests (
  run_id INT UNSIGNED NOT NULL,
  character_id BIGINT UNSIGNED NOT NULL,
  planet_id INT NOT NULL COMMENT 'where he comes home to',
  parent_id BIGINT UNSIGNED NOT NULL DEFAULT 0,
  x FLOAT NOT NULL,
  y FLOAT NOT NULL,
  z FLOAT NOT NULL,
  gone TINYINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '1: he has left it, and can''t come back',
  PRIMARY KEY (run_id, character_id),
  KEY character_id (character_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci COMMENT='who is in there, or is on his way, and where from';

DROP FUNCTION IF EXISTS sf_DungeonTake;
DROP FUNCTION IF EXISTS sf_DungeonGuest;
DROP PROCEDURE IF EXISTS sp_DungeonOver;
DROP PROCEDURE IF EXISTS sp_DungeonWorldStarts;
DROP FUNCTION IF EXISTS sf_DungeonRunOf;
DROP FUNCTION IF EXISTS sf_LoginZone;
DELIMITER $$

-- A copy that nobody has, for so many seconds: the number of the run, or 0 if all are taken. They are given out one after the other, by the lock on the first of all copies:
-- of two who ask at once for the last one only one gets it.
CREATE FUNCTION sf_DungeonTake(the_dungeon VARCHAR(40) CHARSET utf8 COLLATE utf8_general_ci, the_purpose VARCHAR(40) CHARSET utf8 COLLATE utf8_general_ci, the_leader BIGINT UNSIGNED, seconds INT UNSIGNED)
  RETURNS INT UNSIGNED SQL SECURITY INVOKER
BEGIN
  DECLARE one BIGINT UNSIGNED DEFAULT NULL;
  SELECT building FROM dungeon_copies ORDER BY building LIMIT 1 FOR UPDATE INTO one;
  UPDATE dungeon_runs SET holds = NULL WHERE holds IS NOT NULL AND ends_at + 120 < UNIX_TIMESTAMP();    -- nobody has emptied it: the zone isn't running any more
  SET one = NULL;
  SELECT c.building FROM dungeon_copies c LEFT JOIN dungeon_runs r ON (r.holds = c.building) WHERE c.dungeon = the_dungeon AND r.id IS NULL ORDER BY RAND() LIMIT 1 FOR UPDATE INTO one;
  IF one IS NULL THEN
    RETURN 0;
  END IF;
  INSERT INTO dungeon_runs (dungeon, building, holds, purpose, leader, begun_at, ends_at) VALUES (the_dungeon, one, one, the_purpose, the_leader, UNIX_TIMESTAMP(), UNIX_TIMESTAMP() + seconds);
  RETURN LAST_INSERT_ID();
END $$

-- One more who comes along, and where from. 0: it is over, or as many as may be are in there already.
CREATE FUNCTION sf_DungeonGuest(the_run INT UNSIGNED, who BIGINT UNSIGNED, most INT, from_planet INT, from_parent BIGINT UNSIGNED, from_x FLOAT, from_y FLOAT, from_z FLOAT) RETURNS INT SQL SECURITY INVOKER
BEGIN
  DECLARE there INT DEFAULT NULL;
  SELECT id FROM dungeon_runs WHERE id = the_run AND holds IS NOT NULL AND ends_at > UNIX_TIMESTAMP() FOR UPDATE INTO there;
  IF there IS NULL OR (SELECT COUNT(*) FROM dungeon_guests WHERE run_id = the_run) >= most THEN
    RETURN 0;
  END IF;
  -- wherever he may have been before, he isn't any more
  UPDATE dungeon_guests SET gone = 1 WHERE character_id = who AND run_id <> the_run AND gone = 0;
  INSERT IGNORE INTO dungeon_guests (run_id, character_id, planet_id, parent_id, x, y, z) VALUES (the_run, who, from_planet, from_parent, from_x, from_y, from_z);
  RETURN ROW_COUNT();
END $$

CREATE PROCEDURE sp_DungeonOver(the_run INT UNSIGNED) SQL SECURITY INVOKER
BEGIN
  UPDATE dungeon_runs SET holds = NULL WHERE id = the_run;
  UPDATE dungeon_guests SET gone = 1 WHERE run_id = the_run;
END $$

-- Their world begins anew: nothing of what was going on there is left. What is older than thirty days is forgotten.
CREATE PROCEDURE sp_DungeonWorldStarts(the_planet INT) SQL SECURITY INVOKER
BEGIN
  UPDATE dungeon_guests g INNER JOIN dungeon_runs r ON (r.id = g.run_id) INNER JOIN dungeon_copies c ON (c.building = r.building) SET g.gone = 1 WHERE c.planet_id = the_planet AND g.gone = 0;
  UPDATE dungeon_runs r INNER JOIN dungeon_copies c ON (c.building = r.holds) SET r.holds = NULL WHERE c.planet_id = the_planet;
  DELETE g FROM dungeon_guests g LEFT JOIN characters h ON (h.id = g.character_id) WHERE h.id IS NULL;
  DELETE g, r FROM dungeon_runs r LEFT JOIN dungeon_guests g ON (g.run_id = r.id) LEFT JOIN characters h ON (h.id = g.character_id) LEFT JOIN dungeon_copies c ON (c.building = r.building AND c.planet_id = h.planet_id)
   WHERE r.holds IS NULL AND r.ends_at < UNIX_TIMESTAMP() - 30 * 86400 AND c.building IS NULL;
END $$

-- The run that he belongs to now, 0: none.
CREATE FUNCTION sf_DungeonRunOf(who BIGINT UNSIGNED) RETURNS INT UNSIGNED SQL SECURITY INVOKER
  RETURN IFNULL((SELECT MAX(r.id) FROM dungeon_guests g INNER JOIN dungeon_runs r ON (r.id = g.run_id) WHERE g.character_id = who AND g.gone = 0 AND r.holds IS NOT NULL AND r.ends_at > UNIX_TIMESTAMP()), 0) $$

-- The zone in which a character begins who logs in. 'runs' says whether the one he was in last is there. Who was in a dungeon is there again, unless his time there is over
-- or nobody runs that world: then he is where he had come from. For those in space sf_ShipLogin knows.
CREATE FUNCTION sf_LoginZone(who BIGINT UNSIGNED, runs INT) RETURNS INT SQL SECURITY INVOKER
BEGIN
  DECLARE last_zone, home INT DEFAULT NULL;
  DECLARE last_run INT UNSIGNED DEFAULT NULL;
  SELECT planet_id FROM characters WHERE id = who INTO last_zone;
  IF EXISTS (SELECT 1 FROM dungeon_copies WHERE planet_id = last_zone) THEN
    IF runs <> 0 AND sf_DungeonRunOf(who) <> 0 THEN
      RETURN last_zone;
    END IF;
    SELECT MAX(run_id) FROM dungeon_guests WHERE character_id = who INTO last_run;
    SELECT planet_id FROM dungeon_guests WHERE run_id = last_run AND character_id = who INTO home;
    UPDATE dungeon_guests SET gone = 1 WHERE character_id = who AND gone = 0;
    IF home IS NULL THEN
      SET home = 8;
      UPDATE characters SET parent_id = 0, planet_id = 8, x = 3528, y = 5, z = -4804 WHERE id = who;
    ELSE
      UPDATE characters c INNER JOIN dungeon_guests g ON (g.run_id = last_run AND g.character_id = c.id)
         SET c.planet_id = g.planet_id, c.parent_id = g.parent_id, c.x = g.x, c.y = g.y, c.z = g.z WHERE c.id = who;
    END IF;
    -- nobody is dead or fighting when he comes home
    UPDATE character_attributes SET posture = 0, health_current = GREATEST(health_current, 1), action_current = GREATEST(action_current, 1), mind_current = GREATEST(mind_current, 1) WHERE character_id = who;
    RETURN home;
  END IF;
  RETURN sf_ShipLogin(who, runs);
END $$
DELIMITER ;

INSERT IGNORE INTO dungeon_copies (building, dungeon, planet_id)
  SELECT b.id, CASE t.model WHEN 'object/building/general/shared_space_dungeon_corellian_corvette.iff' THEN 'corvette_neutral'
                           WHEN 'object/building/general/shared_space_dungeon_corellian_corvette_imperial.iff' THEN 'corvette_imperial' ELSE 'corvette_rebel' END, b.planet_id
    FROM buildings b INNER JOIN building_types t ON (t.id = b.type_id) WHERE t.model LIKE 'object/building/general/shared\_space\_dungeon\_corellian\_corvette%';

-- Who dies in there wakes up in there (players' guides, 2004: "the clone room"): in the room behind the airlock, where the client has the bacta tanks.
UPDATE building_types SET family = 11 WHERE model LIKE 'object/building/general/shared\_space\_dungeon\_corellian\_corvette%';
INSERT INTO spawn_clone (id, parentid, oX, oY, oZ, oW, cell_x, cell_y, cell_z, planet_id, city)
  SELECT 200 + ROW_NUMBER() OVER (ORDER BY c.building, p.z), c.building + 1, 0, 0.7071, 0, 0.7071, p.x, 0, p.z, c.planet_id, 'Corellian Corvette'
    FROM dungeon_copies c INNER JOIN (SELECT -44 AS x, 0 AS z UNION ALL SELECT -43, 1.5 UNION ALL SELECT -43, -1.5) p
   WHERE c.dungeon LIKE 'corvette\_%' AND NOT EXISTS (SELECT 1 FROM spawn_clone s WHERE s.parentid = c.building + 1);

INSERT INTO config_zone_scripts (planet_id, file, priority)
  SELECT p.planet_id, 'script/world/common/dungeons.cs', 0 FROM (SELECT DISTINCT planet_id FROM dungeon_copies) p
   WHERE NOT EXISTS (SELECT 1 FROM config_zone_scripts s WHERE s.planet_id = p.planet_id AND s.file = 'script/world/common/dungeons.cs');
