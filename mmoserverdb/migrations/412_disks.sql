-- Encoded disks, the fragments of messages in them, and treasure maps (docs/DISKS.md), written by tools/reference/disks_sql.py: edit that, not this. What they
-- are, who has them, what junk dealers give for them, and what is known of a map. data/script/games/disks.cs and treasure.cs do the rest.
--
-- Needs migrations 127, 181 and 196. Safe to run twice; without it nobody has any.
USE swganh;

CREATE TABLE IF NOT EXISTS item_type_names (
  item_type_id INT(11) UNSIGNED NOT NULL PRIMARY KEY,
  name VARCHAR(128) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci COMMENT='what a new thing of this kind is called, where the client''s name for it isn''t enough (sf_DefaultItemCreate)';

CREATE TABLE IF NOT EXISTS treasure_places (
  id INT(10) UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
  planet_id INT(10) UNSIGNED NOT NULL,
  x FLOAT NOT NULL,
  z FLOAT NOT NULL,
  KEY planet_id (planet_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COMMENT='where treasures can be; each zone looks for some of its planet';

CREATE TABLE IF NOT EXISTS treasure_maps (
  item_id BIGINT(20) UNSIGNED NOT NULL PRIMARY KEY,
  kind VARCHAR(16) NOT NULL COMMENT 'pirate1, pirate2, bountyhunter1: title_ and text_ in the client''s texts',
  planet_id INT(10) UNSIGNED NOT NULL,
  x FLOAT NOT NULL,
  z FLOAT NOT NULL,
  stored TINYINT(1) UNSIGNED NOT NULL DEFAULT 0 COMMENT '1: its waypoint is in the datapad',
  exact_x FLOAT NULL COMMENT 'once it has been searched for',
  exact_z FLOAT NULL,
  CONSTRAINT fk_treasure_maps_item FOREIGN KEY (item_id) REFERENCES items (id) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COMMENT='the treasure maps that somebody has read';

-- things
INSERT IGNORE INTO item_types (id, object_string, stf_name, stf_file, stf_detail_name, stf_detail_file, bazaar_category, equipSlots, equipRestrictions, complete, b_isSitable, container) VALUES
  (10161, 'object/tangible/encoded_disk/shared_encoded_disk_base.iff', 'encoded_disk_base', 'item_n', 'encoded_disk_base', 'item_d', 8203, '0', 0, 'No', 0, 0),
  (10162, 'object/tangible/treasure_map/shared_treasure_map_base.iff', 'treasure_map_base', 'item_n', 'treasure_map_base', 'item_d', 8203, '0', 0, 'No', 0, 0),
  (10163, 'object/tangible/encoded_disk/shared_message_fragment_base.iff', 'name_rebel1', 'encoded_disk/message_fragment', 'message_fragment_base', 'item_d', 8203, '0', 0, 'No', 0, 0),
  (10164, 'object/tangible/encoded_disk/shared_message_fragment_base.iff', 'name_rebel1', 'encoded_disk/message_fragment', 'message_fragment_base', 'item_d', 8203, '0', 0, 'No', 0, 0),
  (10165, 'object/tangible/encoded_disk/shared_message_fragment_base.iff', 'name_rebel1', 'encoded_disk/message_fragment', 'message_fragment_base', 'item_d', 8203, '0', 0, 'No', 0, 0),
  (10166, 'object/tangible/encoded_disk/shared_message_fragment_base.iff', 'name_rebel1', 'encoded_disk/message_fragment', 'message_fragment_base', 'item_d', 8203, '0', 0, 'No', 0, 0),
  (10167, 'object/tangible/encoded_disk/shared_message_fragment_base.iff', 'name_rebel2', 'encoded_disk/message_fragment', 'message_fragment_base', 'item_d', 8203, '0', 0, 'No', 0, 0),
  (10168, 'object/tangible/encoded_disk/shared_message_fragment_base.iff', 'name_rebel2', 'encoded_disk/message_fragment', 'message_fragment_base', 'item_d', 8203, '0', 0, 'No', 0, 0),
  (10169, 'object/tangible/encoded_disk/shared_message_fragment_base.iff', 'name_rebel2', 'encoded_disk/message_fragment', 'message_fragment_base', 'item_d', 8203, '0', 0, 'No', 0, 0),
  (10170, 'object/tangible/encoded_disk/shared_message_fragment_base.iff', 'name_rebel2', 'encoded_disk/message_fragment', 'message_fragment_base', 'item_d', 8203, '0', 0, 'No', 0, 0),
  (10171, 'object/tangible/encoded_disk/shared_message_fragment_base.iff', 'name_imperial1', 'encoded_disk/message_fragment', 'message_fragment_base', 'item_d', 8203, '0', 0, 'No', 0, 0),
  (10172, 'object/tangible/encoded_disk/shared_message_fragment_base.iff', 'name_imperial1', 'encoded_disk/message_fragment', 'message_fragment_base', 'item_d', 8203, '0', 0, 'No', 0, 0),
  (10173, 'object/tangible/encoded_disk/shared_message_fragment_base.iff', 'name_imperial1', 'encoded_disk/message_fragment', 'message_fragment_base', 'item_d', 8203, '0', 0, 'No', 0, 0),
  (10174, 'object/tangible/encoded_disk/shared_message_assembled_base.iff', 'name_rebel1', 'encoded_disk/message_fragment', 'message_assembled_base', 'item_d', 8203, '0', 0, 'No', 0, 0),
  (10175, 'object/tangible/encoded_disk/shared_message_assembled_base.iff', 'name_rebel2', 'encoded_disk/message_fragment', 'message_assembled_base', 'item_d', 8203, '0', 0, 'No', 0, 0),
  (10176, 'object/tangible/encoded_disk/shared_message_assembled_base.iff', 'name_imperial1', 'encoded_disk/message_fragment', 'message_assembled_base', 'item_d', 8203, '0', 0, 'No', 0, 0);

INSERT IGNORE INTO item_family_attribute_defaults (item_type_id, attribute_id, family_id, attribute_value, attribute_value_max, attribute_order, attribute_type)
  SELECT v.id, a.id, 9, v.value, '', IF(a.name = 'volume', 3, 5), 0 FROM (
    SELECT 10161 AS id, 'volume' AS name, '1' AS value
    UNION ALL SELECT 10161, 'original_name', '@item_n:encoded_disk_base'
    UNION ALL SELECT 10162, 'volume', '1'
    UNION ALL SELECT 10162, 'original_name', '@item_n:treasure_map_base'
    UNION ALL SELECT 10163, 'volume', '1'
    UNION ALL SELECT 10163, 'original_name', '@encoded_disk/message_fragment:name_rebel1'
    UNION ALL SELECT 10164, 'volume', '1'
    UNION ALL SELECT 10164, 'original_name', '@encoded_disk/message_fragment:name_rebel1'
    UNION ALL SELECT 10165, 'volume', '1'
    UNION ALL SELECT 10165, 'original_name', '@encoded_disk/message_fragment:name_rebel1'
    UNION ALL SELECT 10166, 'volume', '1'
    UNION ALL SELECT 10166, 'original_name', '@encoded_disk/message_fragment:name_rebel1'
    UNION ALL SELECT 10167, 'volume', '1'
    UNION ALL SELECT 10167, 'original_name', '@encoded_disk/message_fragment:name_rebel2'
    UNION ALL SELECT 10168, 'volume', '1'
    UNION ALL SELECT 10168, 'original_name', '@encoded_disk/message_fragment:name_rebel2'
    UNION ALL SELECT 10169, 'volume', '1'
    UNION ALL SELECT 10169, 'original_name', '@encoded_disk/message_fragment:name_rebel2'
    UNION ALL SELECT 10170, 'volume', '1'
    UNION ALL SELECT 10170, 'original_name', '@encoded_disk/message_fragment:name_rebel2'
    UNION ALL SELECT 10171, 'volume', '1'
    UNION ALL SELECT 10171, 'original_name', '@encoded_disk/message_fragment:name_imperial1'
    UNION ALL SELECT 10172, 'volume', '1'
    UNION ALL SELECT 10172, 'original_name', '@encoded_disk/message_fragment:name_imperial1'
    UNION ALL SELECT 10173, 'volume', '1'
    UNION ALL SELECT 10173, 'original_name', '@encoded_disk/message_fragment:name_imperial1'
    UNION ALL SELECT 10174, 'volume', '1'
    UNION ALL SELECT 10174, 'original_name', '@encoded_disk/message_fragment:name_rebel1'
    UNION ALL SELECT 10175, 'volume', '1'
    UNION ALL SELECT 10175, 'original_name', '@encoded_disk/message_fragment:name_rebel2'
    UNION ALL SELECT 10176, 'volume', '1'
    UNION ALL SELECT 10176, 'original_name', '@encoded_disk/message_fragment:name_imperial1'
  ) v INNER JOIN attributes a ON (a.name = v.name);

INSERT IGNORE INTO item_type_names (item_type_id, name) VALUES
  (10163, 'Rebel Transmission [1/4]'),
  (10164, 'Rebel Transmission [2/4]'),
  (10165, 'Rebel Transmission [3/4]'),
  (10166, 'Rebel Transmission [4/4]'),
  (10167, 'Imperial Plans [1/4]'),
  (10168, 'Imperial Plans [2/4]'),
  (10169, 'Imperial Plans [3/4]'),
  (10170, 'Imperial Plans [4/4]'),
  (10171, 'Rebel Orders [1/3]'),
  (10172, 'Rebel Orders [2/3]'),
  (10173, 'Rebel Orders [3/3]');

-- who has them
INSERT IGNORE INTO loot_pool_items (pool, item_type_id, item_family, weight) VALUES
  ('encoded_disk', 10161, 9, 1),
  ('message_fragment', 10163, 9, 1),
  ('message_fragment', 10164, 9, 1),
  ('message_fragment', 10165, 9, 1),
  ('message_fragment', 10166, 9, 1),
  ('message_fragment', 10167, 9, 1),
  ('message_fragment', 10168, 9, 1),
  ('message_fragment', 10169, 9, 1),
  ('message_fragment', 10170, 9, 1),
  ('message_fragment', 10171, 9, 1),
  ('message_fragment', 10172, 9, 1),
  ('message_fragment', 10173, 9, 1),
  ('treasure_map', 10162, 9, 1),
  ('crate_disks', 10161, 9, 44),
  ('crate_disks', 10163, 9, 3),
  ('crate_disks', 10164, 9, 3),
  ('crate_disks', 10165, 9, 3),
  ('crate_disks', 10166, 9, 3),
  ('crate_disks', 10167, 9, 3),
  ('crate_disks', 10168, 9, 3),
  ('crate_disks', 10169, 9, 3),
  ('crate_disks', 10170, 9, 3),
  ('crate_disks', 10171, 9, 3),
  ('crate_disks', 10172, 9, 3),
  ('crate_disks', 10173, 9, 3);

INSERT IGNORE INTO loot_rules (id, pool, npc_match, chance_first, chance_more, max_items, social_group, source) VALUES
  (3891, 'encoded_disk', 'humanoid', 0.01, 0, 1, '', 'general loot from various NPCs: swganh wiki, Encoded Disk; the chance: our own choice'),
  (3892, 'message_fragment', 'humanoid', 0.005, 0, 1, '', 'swganh wiki, Message fragments; the chance: our own choice'),
  (3893, 'treasure_map', 'nightsister_elder', 0.05, 0, 1, '', 'swganh wiki, Treasure Map; the chance: our own choice'),
  (3894, 'treasure_map', 'singing_mtn_clan_dragoon', 0.05, 0, 1, '', 'swganh wiki, Treasure Map; the chance: our own choice'),
  (3895, 'treasure_map', 'moisture_thief', 0.05, 0, 1, '', 'swganh wiki, Treasure Map; the chance: our own choice'),
  (3896, 'treasure_map', 'humanoid', 0.002, 0, 1, '', 'random loot from NPCs: swganh wiki, Treasure map (Game Mechanics); the chance: our own choice');

INSERT IGNORE INTO slicing_crate_pools (pool, weight, source) VALUES
  ('crate_disks', 7, '4 encoded disks and 3 fragments; as crate_weapons');

-- "Junk dealers will also buy the message fragments at 25 a piece" (swganh wiki)
INSERT IGNORE INTO junk_items (item_type_id, buyer, price, only_looted, name) VALUES
  (10163, 'misc', 25, 0, 'Rebel Transmission [1/4]'),
  (10164, 'misc', 25, 0, 'Rebel Transmission [2/4]'),
  (10165, 'misc', 25, 0, 'Rebel Transmission [3/4]'),
  (10166, 'misc', 25, 0, 'Rebel Transmission [4/4]'),
  (10167, 'misc', 25, 0, 'Imperial Plans [1/4]'),
  (10168, 'misc', 25, 0, 'Imperial Plans [2/4]'),
  (10169, 'misc', 25, 0, 'Imperial Plans [3/4]'),
  (10170, 'misc', 25, 0, 'Imperial Plans [4/4]'),
  (10171, 'misc', 25, 0, 'Rebel Orders [1/3]'),
  (10172, 'misc', 25, 0, 'Rebel Orders [2/3]'),
  (10173, 'misc', 25, 0, 'Rebel Orders [3/3]');

DROP FUNCTION IF EXISTS `sf_DefaultItemCreate`;

DELIMITER $$

/*!50003 SET @TEMP_SQL_MODE=@@SQL_MODE, SQL_MODE='STRICT_TRANS_TABLES,NO_AUTO_CREATE_USER' */ $$
CREATE FUNCTION `sf_DefaultItemCreate`(family_id INT(11),type_id INT(11),parent_id BIGINT(20),privateowner_id BIGINT(20),inPlanet INT,inX FLOAT,inY FLOAT,inZ FLOAT,custom_name CHAR(255)) RETURNS bigint(20) SQL SECURITY INVOKER
BEGIN
        DECLARE tmpId BIGINT(20);
        DECLARE att_id,att_order INT;
        DECLARE att_value CHAR(255);
        DECLARE loopEnd INT DEFAULT 0;
        DECLARE cur_1 CURSOR FOR SELECT attribute_id,attribute_value,attribute_order FROM item_family_attribute_defaults WHERE item_family_attribute_defaults.family_id=family_id AND item_family_attribute_defaults.item_type_id=type_id;
        DECLARE CONTINUE HANDLER FOR SQLSTATE '02000' SET loopEnd = 1;
        -- where the client's name for its kind isn't enough: "Rebel Orders [2/3]"
        IF custom_name = '' THEN
                SET custom_name = IFNULL((SELECT n.name FROM item_type_names n WHERE n.item_type_id = type_id), '');
        END IF;

        INSERT INTO items VALUES (NULL,parent_id,family_id,type_id,privateowner_id,0,0,0,1,inX,inY,inZ,inPlanet,custom_name,100,0,0);
        SET tmpId = LAST_INSERT_ID();
        OPEN cur_1;
        REPEAT
                FETCH cur_1 INTO att_id,att_value,att_order;
                IF NOT loopEnd THEN
                        INSERT INTO item_attributes VALUES(tmpId,att_id,att_value,att_order,0);
                END IF;
        UNTIL loopEnd END REPEAT;
        
        CLOSE cur_1;
        RETURN(tmpId);
END $$
/*!50003 SET SESSION SQL_MODE=@TEMP_SQL_MODE */  $$

DELIMITER ;

DROP FUNCTION IF EXISTS `sf_Exchange`;

DELIMITER $$

/*!50003 SET @TEMP_SQL_MODE=@@SQL_MODE, SQL_MODE='STRICT_TRANS_TABLES,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ $$
CREATE FUNCTION `sf_Exchange`(who BIGINT(20) UNSIGNED, things TEXT CHARSET utf8, family INT(11), type INT(11), pays INT(11)) RETURNS bigint(20) SQL SECURITY INVOKER
BEGIN

--
-- A player's things, [281474976710657, ...], go, and he gets a new one in their place (type 0:
-- none), and credits. All of it or nothing. They have to be in his inventory, or in a bag in it.
--
-- Returns the new thing's id, or 1 if there is none, or with nothing changed,
--  -1 one of them isn't with him (any more)       -4 so many credits can't be carried
--  -7 a thing the server doesn't know
--

  DECLARE cash BIGINT DEFAULT NULL;
  DECLARE has INT DEFAULT 0;
  DECLARE made BIGINT(20) UNSIGNED DEFAULT 1;

  -- a missing row leaves the variable as it was
  DECLARE CONTINUE HANDLER FOR NOT FOUND BEGIN END;

  SELECT i.credits INTO cash FROM inventories i WHERE i.id = who + 1 FOR UPDATE;
  SELECT COUNT(*) INTO has FROM items i WHERE i.id IN (SELECT t.id FROM JSON_TABLE(things, '$[*]' COLUMNS (id BIGINT UNSIGNED PATH '$')) t) FOR UPDATE;
  SELECT COUNT(*) INTO has FROM items i LEFT JOIN items b ON (b.id = i.parent_id)
    WHERE i.id IN (SELECT t.id FROM JSON_TABLE(things, '$[*]' COLUMNS (id BIGINT UNSIGNED PATH '$')) t) AND (i.parent_id = who + 1 OR b.parent_id = who + 1);
  IF cash IS NULL OR has = 0 OR has <> JSON_LENGTH(things) THEN
    RETURN -1;
  ELSEIF pays < 0 OR cash + pays > 2147483647 THEN
    RETURN -4;
  ELSEIF type > 0 AND NOT EXISTS (SELECT 1 FROM item_types t WHERE t.id = type) THEN
    RETURN -7;
  END IF;

  DELETE v FROM item_attributes v INNER JOIN JSON_TABLE(things, '$[*]' COLUMNS (id BIGINT UNSIGNED PATH '$')) t ON (t.id = v.item_id);
  DELETE i FROM items i INNER JOIN JSON_TABLE(things, '$[*]' COLUMNS (id BIGINT UNSIGNED PATH '$')) t ON (t.id = i.id);
  IF pays > 0 THEN
    UPDATE inventories i SET i.credits = i.credits + pays WHERE i.id = who + 1;
  END IF;
  IF type > 0 THEN
    SET made = sf_DefaultItemCreate(family, type, who + 1, 0, 99, 0, 0, 0, '');
  END IF;
  RETURN made;

END $$
/*!50003 SET SESSION SQL_MODE=@TEMP_SQL_MODE */  $$

DELIMITER ;

DROP FUNCTION IF EXISTS `sf_TreasureDug`;

DELIMITER $$

/*!50003 SET @TEMP_SQL_MODE=@@SQL_MODE, SQL_MODE='STRICT_TRANS_TABLES,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ $$
CREATE FUNCTION `sf_TreasureDug`(map BIGINT(20) UNSIGNED, sharers TEXT CHARSET utf8, each_one INT(11)) RETURNS int(11) SQL SECURITY INVOKER
BEGIN

--
-- A treasure is dug out (docs/DISKS.md): its map is used up, wherever that is, and each of the
-- sharers, [8589934593, ...], has so many credits more. Once, however often it is asked for.
--
-- Returns 1, or 0 with nothing changed: there is no such map (any more), or somebody can't carry it.
--

  DECLARE known BIGINT(20) UNSIGNED DEFAULT NULL;
  DECLARE can INT DEFAULT 0;

  -- a missing row leaves the variable as it was
  DECLARE CONTINUE HANDLER FOR NOT FOUND BEGIN END;

  SELECT m.item_id INTO known FROM treasure_maps m WHERE m.item_id = map FOR UPDATE;
  SELECT COUNT(*) INTO can FROM inventories i INNER JOIN JSON_TABLE(sharers, '$[*]' COLUMNS (id BIGINT UNSIGNED PATH '$')) s ON (i.id = s.id + 1) WHERE i.credits + each_one <= 2147483647;
  IF known IS NULL OR can = 0 OR can <> JSON_LENGTH(sharers) OR each_one < 0 THEN
    RETURN 0;
  END IF;

  DELETE FROM treasure_maps WHERE item_id = map;
  DELETE FROM item_attributes WHERE item_id = map;
  DELETE FROM items WHERE id = map;
  UPDATE inventories i INNER JOIN JSON_TABLE(sharers, '$[*]' COLUMNS (id BIGINT UNSIGNED PATH '$')) s ON (i.id = s.id + 1) SET i.credits = i.credits + each_one;
  RETURN 1;

END $$
/*!50003 SET SESSION SQL_MODE=@TEMP_SQL_MODE */  $$

DELIMITER ;

INSERT INTO config_zone_scripts (planet_id, file, priority)
  SELECT 0, 'script/games/disks.cs', 0 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM config_zone_scripts WHERE planet_id = 0 AND file = 'script/games/disks.cs');

INSERT INTO config_zone_scripts (planet_id, file, priority)
  SELECT 1, 'script/games/disks.cs', 0 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM config_zone_scripts WHERE planet_id = 1 AND file = 'script/games/disks.cs');

INSERT INTO config_zone_scripts (planet_id, file, priority)
  SELECT 2, 'script/games/disks.cs', 0 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM config_zone_scripts WHERE planet_id = 2 AND file = 'script/games/disks.cs');

INSERT INTO config_zone_scripts (planet_id, file, priority)
  SELECT 3, 'script/games/disks.cs', 0 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM config_zone_scripts WHERE planet_id = 3 AND file = 'script/games/disks.cs');

INSERT INTO config_zone_scripts (planet_id, file, priority)
  SELECT 4, 'script/games/disks.cs', 0 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM config_zone_scripts WHERE planet_id = 4 AND file = 'script/games/disks.cs');

INSERT INTO config_zone_scripts (planet_id, file, priority)
  SELECT 5, 'script/games/disks.cs', 0 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM config_zone_scripts WHERE planet_id = 5 AND file = 'script/games/disks.cs');

INSERT INTO config_zone_scripts (planet_id, file, priority)
  SELECT 6, 'script/games/disks.cs', 0 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM config_zone_scripts WHERE planet_id = 6 AND file = 'script/games/disks.cs');

INSERT INTO config_zone_scripts (planet_id, file, priority)
  SELECT 7, 'script/games/disks.cs', 0 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM config_zone_scripts WHERE planet_id = 7 AND file = 'script/games/disks.cs');

INSERT INTO config_zone_scripts (planet_id, file, priority)
  SELECT 8, 'script/games/disks.cs', 0 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM config_zone_scripts WHERE planet_id = 8 AND file = 'script/games/disks.cs');

INSERT INTO config_zone_scripts (planet_id, file, priority)
  SELECT 9, 'script/games/disks.cs', 0 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM config_zone_scripts WHERE planet_id = 9 AND file = 'script/games/disks.cs');

INSERT INTO config_zone_scripts (planet_id, file, priority)
  SELECT 0, 'script/games/treasure.cs', 0 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM config_zone_scripts WHERE planet_id = 0 AND file = 'script/games/treasure.cs');

INSERT INTO config_zone_scripts (planet_id, file, priority)
  SELECT 1, 'script/games/treasure.cs', 0 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM config_zone_scripts WHERE planet_id = 1 AND file = 'script/games/treasure.cs');

INSERT INTO config_zone_scripts (planet_id, file, priority)
  SELECT 2, 'script/games/treasure.cs', 0 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM config_zone_scripts WHERE planet_id = 2 AND file = 'script/games/treasure.cs');

INSERT INTO config_zone_scripts (planet_id, file, priority)
  SELECT 3, 'script/games/treasure.cs', 0 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM config_zone_scripts WHERE planet_id = 3 AND file = 'script/games/treasure.cs');

INSERT INTO config_zone_scripts (planet_id, file, priority)
  SELECT 4, 'script/games/treasure.cs', 0 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM config_zone_scripts WHERE planet_id = 4 AND file = 'script/games/treasure.cs');

INSERT INTO config_zone_scripts (planet_id, file, priority)
  SELECT 5, 'script/games/treasure.cs', 0 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM config_zone_scripts WHERE planet_id = 5 AND file = 'script/games/treasure.cs');

INSERT INTO config_zone_scripts (planet_id, file, priority)
  SELECT 6, 'script/games/treasure.cs', 0 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM config_zone_scripts WHERE planet_id = 6 AND file = 'script/games/treasure.cs');

INSERT INTO config_zone_scripts (planet_id, file, priority)
  SELECT 7, 'script/games/treasure.cs', 0 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM config_zone_scripts WHERE planet_id = 7 AND file = 'script/games/treasure.cs');

INSERT INTO config_zone_scripts (planet_id, file, priority)
  SELECT 8, 'script/games/treasure.cs', 0 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM config_zone_scripts WHERE planet_id = 8 AND file = 'script/games/treasure.cs');

INSERT INTO config_zone_scripts (planet_id, file, priority)
  SELECT 9, 'script/games/treasure.cs', 0 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM config_zone_scripts WHERE planet_id = 9 AND file = 'script/games/treasure.cs');

