-- Player vendors: the vendor itself (KNOWN_ISSUES #102, #103). Nothing can be sold at one yet.
--
-- One line in `vendors` for each vendor, also for those that are gone, and the functions
-- that make, place, start, rename and remove one. Each is one transaction: the thing in
-- `items` and its line change together or not at all. The functions are the ones in
-- swganh/functions; they are here for databases that only get their migrations.
--
-- Run it together with the ZoneServer that goes with it: that one can't destroy a
-- structure without the table, older ones don't know what these things are. Safe to run twice.
USE swganh;

-- No key to characters or structures: neither takes a vendor with it by itself. The
-- collation is that of the base data's tables, so that texts of both can be compared.
CREATE TABLE IF NOT EXISTS vendors (
  id BIGINT(20) UNSIGNED NOT NULL PRIMARY KEY COMMENT 'the object''s id; for a terminal or droid the one in items',
  owner_id BIGINT(20) UNSIGNED NOT NULL,
  kind TINYINT UNSIGNED NOT NULL COMMENT '0 terminal, 1 droid, 2 NPC',
  design INT(10) UNSIGNED NOT NULL COMMENT 'vendor_designs.id',
  name VARCHAR(40) NOT NULL,
  state TINYINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '0 in the inventory, 1 placed, 2 initialized, 3 removed',
  structure_id BIGINT(20) UNSIGNED NOT NULL DEFAULT 0,
  cell_id BIGINT(20) UNSIGNED NOT NULL DEFAULT 0,
  planet_id INT(10) UNSIGNED NOT NULL DEFAULT 0,
  region_id INT(10) UNSIGNED NOT NULL DEFAULT 0 COMMENT 'not filled yet',
  x FLOAT NOT NULL DEFAULT 0 COMMENT 'in the world, not in the house',
  z FLOAT NOT NULL DEFAULT 0,
  created_at BIGINT(20) UNSIGNED NOT NULL COMMENT 'this and all times below: seconds of the galaxy clock',
  initialized_at BIGINT(20) UNSIGNED DEFAULT NULL,
  removed_at BIGINT(20) UNSIGNED DEFAULT NULL,
  removed_by BIGINT(20) UNSIGNED DEFAULT NULL COMMENT 'the owner of the vendor or of the house',
  charged_until BIGINT(20) UNSIGNED DEFAULT NULL COMMENT 'nothing is charged yet',
  pool INT(10) UNSIGNED NOT NULL DEFAULT 0 COMMENT 'credits for the maintenance',
  vendor_condition INT(10) UNSIGNED NOT NULL DEFAULT 0 COMMENT 'full: vendor_condition in trade_settings',
  empty_since BIGINT(20) UNSIGNED DEFAULT NULL COMMENT 'stands in a house and has nothing for sale',
  warned TINYINT UNSIGNED NOT NULL DEFAULT 0,
  searchable TINYINT UNSIGNED NOT NULL DEFAULT 1 COMMENT 'patch notes 24 Mar 2005: on for new vendors',
  map_category INT(10) UNSIGNED NOT NULL DEFAULT 0,
  planetmap_id INT(10) UNSIGNED NOT NULL DEFAULT 0,
  registered_at BIGINT(20) UNSIGNED DEFAULT NULL,
  bark_on TINYINT UNSIGNED NOT NULL DEFAULT 0,
  bark_phrase VARCHAR(32) NOT NULL DEFAULT '',
  bark_text VARCHAR(128) NOT NULL DEFAULT '',
  bark_animation VARCHAR(32) NOT NULL DEFAULT '',
  bark_mood VARCHAR(32) NOT NULL DEFAULT '',
  looks TEXT DEFAULT NULL COMMENT 'NPCs only',
  changed_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  KEY idx_vendors_owner (owner_id, state),
  KEY idx_vendors_structure (structure_id, state),
  KEY idx_vendors_planet (planet_id, changed_at),
  KEY idx_vendors_state (state)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;

-- What a vendor can look like. text_key is the client's name for it (string/en/player_structure.stf).
CREATE TABLE IF NOT EXISTS vendor_designs (
  id INT(10) UNSIGNED NOT NULL PRIMARY KEY,
  kind TINYINT UNSIGNED NOT NULL COMMENT '0 terminal, 1 droid, 2 NPC',
  template VARCHAR(128) NOT NULL,
  item_type INT(10) UNSIGNED NOT NULL DEFAULT 0 COMMENT 'terminals and droids; differs from server to server',
  text_key VARCHAR(32) NOT NULL,
  sex TINYINT UNSIGNED NOT NULL DEFAULT 0 COMMENT 'NPCs only',
  hiring INT(10) UNSIGNED NOT NULL COMMENT 'the skill mod it takes'
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;

START TRANSACTION;

-- crate_size 0: no factory makes them.
INSERT IGNORE INTO item_families (id, family_name, crate_size, crate_type) VALUES (32, 'vendor', 0, 0);

-- Which design takes how much hiring: "DocSavag's Guide to the Merchant Profession",
-- official forums, 16 September 2004, and the swganh wiki's page Hiring.
INSERT IGNORE INTO vendor_designs (id, kind, template, text_key, hiring) VALUES
  (1, 0, 'object/tangible/vendor/shared_vendor_terminal_bulky.iff', 'terminal_bulky', 10),
  (2, 1, 'object/tangible/vendor/shared_vendor_droid_bartender.iff', 'droid_bartender', 20),
  (3, 0, 'object/tangible/vendor/shared_vendor_terminal_standard.iff', 'terminal_standard', 30),
  (4, 0, 'object/tangible/vendor/shared_vendor_terminal_small.iff', 'terminal_small', 50),
  (5, 1, 'object/tangible/vendor/shared_vendor_droid_power.iff', 'droid_power', 50),
  (6, 1, 'object/tangible/vendor/shared_vendor_droid_wed.iff', 'droid_wed', 60),
  (7, 0, 'object/tangible/vendor/shared_vendor_terminal_fancy.iff', 'terminal_fancy', 75),
  (8, 0, 'object/tangible/vendor/shared_vendor_terminal_slim.iff', 'terminal_slim', 90),
  (9, 1, 'object/tangible/vendor/shared_vendor_droid_surgical.iff', 'droid_surgical', 90),
  (10, 1, 'object/tangible/vendor/shared_vendor_droid_protocol.iff', 'droid_protocol', 100);

-- container 0: what lies at a vendor stays in the database, the zone never loads it. The
-- client has no name for them (terminal_name:vendor_terminal), each one gets its own.
INSERT INTO item_types (object_string, stf_name, stf_file, stf_detail_name, stf_detail_file, bazaar_category, equipSlots, equipRestrictions, complete, b_isSitable, container)
  SELECT d.template, 'vendor_terminal', 'terminal_name', 'vendor_terminal', 'terminal_detail', 0, '0', 0, 'yes', 0, 0
    FROM vendor_designs d WHERE d.kind < 2 AND NOT EXISTS (SELECT 1 FROM item_types t WHERE t.object_string = d.template) ORDER BY d.id;

UPDATE vendor_designs d INNER JOIN item_types t ON (t.object_string = d.template) SET d.item_type = t.id WHERE d.kind < 2;

COMMIT;

SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='STRICT_TRANS_TABLES,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION';

DROP FUNCTION IF EXISTS `sf_VendorCreate`;

DELIMITER $$

CREATE FUNCTION `sf_VendorCreate`(who BIGINT(20) UNSIGNED, which INT(11) UNSIGNED, vendor_name TEXT CHARSET utf8) RETURNS bigint(20) SQL SECURITY INVOKER
BEGIN

--
-- Makes a vendor of a design (vendor_designs) and puts it into the player's inventory.
-- Whether there is room is for the zone to know, before it asks.
--
-- Returns the vendor's id, or, with nothing changed,
--  -1 no such player or design    -2 he can't hire that one
--  -3 he has as many as he may    -4 he has one that isn't initialized yet
--
-- His inventory is locked first, so two requests at once wait for each other. Tables are
-- read without a lock only after that: what was read before would be old. Call it as a
-- statement of its own, like all sf_Vendor functions: each is one transaction. They lock
-- the vendor before the thing (sf_TradeList has the whole order).
--

  DECLARE pockets BIGINT(20) UNSIGNED DEFAULT NULL;
  DECLARE design_kind INT DEFAULT NULL;
  DECLARE thing_type INT DEFAULT NULL;
  DECLARE needed INT DEFAULT NULL;
  DECLARE places INT DEFAULT 0;
  DECLARE hired INT DEFAULT 0;
  DECLARE owned INT DEFAULT 0;
  DECLARE waiting INT DEFAULT 0;
  DECLARE clock BIGINT DEFAULT NULL;
  DECLARE vendor BIGINT(20) UNSIGNED DEFAULT NULL;

  -- a missing row leaves the variable as it was
  DECLARE CONTINUE HANDLER FOR NOT FOUND BEGIN END;

  SELECT i.id INTO pockets FROM inventories i WHERE i.id = who + 1 FOR UPDATE;
  SELECT d.kind, d.item_type, d.hiring INTO design_kind, thing_type, needed FROM vendor_designs d WHERE d.id = which AND d.item_type > 0;
  IF pockets IS NULL OR design_kind IS NULL THEN
    RETURN -1;
  END IF;

  -- skill mods: 29 manage_vendor, 30 hiring
  SELECT IFNULL(SUM(IF(m.skillmod_id = 29, m.value, 0)), 0), IFNULL(SUM(IF(m.skillmod_id = 30, m.value, 0)), 0) INTO places, hired
    FROM character_skills c INNER JOIN skills_skillmods m ON (m.skill_id = c.skill_id)
    WHERE c.character_id = who AND m.skillmod_id IN (29, 30);
  IF hired < needed THEN
    RETURN -2;
  END IF;

  SELECT COUNT(*), IFNULL(SUM(v.state < 2), 0) INTO owned, waiting FROM vendors v WHERE v.owner_id = who AND v.state < 3;
  IF waiting > 0 THEN
    RETURN -4;
  ELSEIF owned >= places THEN
    RETURN -3;
  END IF;

  SELECT sf_DefaultItemCreate(32, thing_type, who + 1, 0, 99, 0, 0, 0, vendor_name) INTO vendor;
  SELECT g.global_Tick_Count DIV 1000 INTO clock FROM galaxy g WHERE g.galaxy_id = 2;
  INSERT INTO vendors (id, owner_id, kind, design, name, created_at) VALUES (vendor, who, design_kind, which, vendor_name, clock);

  RETURN vendor;

END $$

DELIMITER ;

DROP FUNCTION IF EXISTS `sf_VendorPlace`;

DELIMITER $$

CREATE FUNCTION `sf_VendorPlace`(vendor BIGINT(20) UNSIGNED, who BIGINT(20) UNSIGNED, house BIGINT(20) UNSIGNED, cell BIGINT(20) UNSIGNED, inX FLOAT, inY FLOAT, inZ FLOAT) RETURNS bigint(20) SQL SECURITY INVOKER
BEGIN

--
-- Takes a vendor that isn't initialized yet out of its owner's inventory and puts it
-- into a cell of a house. Whether the house is public and he may place one there is for
-- the zone to know, before it asks. house 0 picks it up again.
--
-- Returns 1, also if it is there already, or, with nothing changed,
--  -1 no such vendor            -2 somebody else's
--  -3 initialized: it stays     -4 no such cell in that house
--  -8 the thing is neither in his inventory nor in a house
--

  DECLARE keeper BIGINT(20) UNSIGNED DEFAULT NULL;
  DECLARE now_state INT DEFAULT NULL;
  DECLARE holder BIGINT(20) UNSIGNED DEFAULT NULL;
  DECLARE stands_in BIGINT(20) UNSIGNED DEFAULT NULL;
  DECLARE planet INT DEFAULT NULL;
  DECLARE clock BIGINT DEFAULT NULL;

  -- a missing row leaves the variable as it was
  DECLARE CONTINUE HANDLER FOR NOT FOUND BEGIN END;

  SELECT v.owner_id, v.state INTO keeper, now_state FROM vendors v WHERE v.id = vendor FOR UPDATE;
  IF keeper IS NULL OR now_state = 3 THEN
    RETURN -1;
  ELSEIF keeper <> who THEN
    RETURN -2;
  ELSEIF now_state <> 0 AND now_state <> 1 THEN
    RETURN -3;
  END IF;

  SELECT i.parent_id INTO holder FROM items i WHERE i.id = vendor FOR UPDATE;
  SELECT c.parent_id INTO stands_in FROM structure_cells c WHERE c.id = holder;
  IF holder IS NULL OR (holder <> who + 1 AND stands_in IS NULL) THEN
    RETURN -8;
  END IF;

  IF house = 0 THEN
    UPDATE items i SET i.parent_id = who + 1, i.x = 0, i.y = 0, i.z = 0 WHERE i.id = vendor;
    UPDATE vendors v SET v.state = 0, v.structure_id = 0, v.cell_id = 0, v.planet_id = 0, v.x = 0, v.z = 0, v.empty_since = NULL WHERE v.id = vendor;
    RETURN 1;
  END IF;

  SELECT s.zone INTO planet FROM structure_cells c INNER JOIN structures s ON (s.ID = c.parent_id) WHERE c.id = cell AND s.ID = house;
  IF planet IS NULL THEN
    RETURN -4;
  END IF;

  SELECT g.global_Tick_Count DIV 1000 INTO clock FROM galaxy g WHERE g.galaxy_id = 2;
  UPDATE items i SET i.parent_id = cell, i.x = inX, i.y = inY, i.z = inZ WHERE i.id = vendor;
  UPDATE vendors v SET v.state = 1, v.structure_id = house, v.cell_id = cell, v.planet_id = planet, v.empty_since = IFNULL(v.empty_since, clock) WHERE v.id = vendor;

  RETURN 1;

END $$

DELIMITER ;

DROP FUNCTION IF EXISTS `sf_VendorInitialize`;

DELIMITER $$

CREATE FUNCTION `sf_VendorInitialize`(vendor BIGINT(20) UNSIGNED, who BIGINT(20) UNSIGNED, inOX FLOAT, inOY FLOAT, inOZ FLOAT, inOW FLOAT, inX FLOAT, inY FLOAT, inZ FLOAT, worldX FLOAT, worldZ FLOAT) RETURNS bigint(20) SQL SECURITY INVOKER
BEGIN

--
-- Starts a vendor where it stands: from now on it stays there, and its times begin.
--
-- Returns 1, also if it was done before, or, with nothing changed,
--  -1 no such vendor    -2 somebody else's    -4 it stands in no house
--

  DECLARE keeper BIGINT(20) UNSIGNED DEFAULT NULL;
  DECLARE now_state INT DEFAULT NULL;
  DECLARE cell BIGINT(20) UNSIGNED DEFAULT NULL;
  DECLARE holder BIGINT(20) UNSIGNED DEFAULT NULL;
  DECLARE clock BIGINT DEFAULT NULL;
  DECLARE whole INT DEFAULT 0;

  -- a missing row leaves the variable as it was
  DECLARE CONTINUE HANDLER FOR NOT FOUND BEGIN END;

  SELECT v.owner_id, v.state, v.cell_id INTO keeper, now_state, cell FROM vendors v WHERE v.id = vendor FOR UPDATE;
  IF keeper IS NULL OR now_state = 3 THEN
    RETURN -1;
  ELSEIF keeper <> who THEN
    RETURN -2;
  ELSEIF now_state = 2 THEN
    RETURN 1;
  END IF;

  SELECT i.parent_id INTO holder FROM items i WHERE i.id = vendor FOR UPDATE;
  IF now_state <> 1 OR NOT (holder <=> cell) THEN
    RETURN -4;
  END IF;

  SELECT g.global_Tick_Count DIV 1000 INTO clock FROM galaxy g WHERE g.galaxy_id = 2;
  SELECT s.value INTO whole FROM trade_settings s WHERE s.name = 'vendor_condition';
  UPDATE items i SET i.oX = inOX, i.oY = inOY, i.oZ = inOZ, i.oW = inOW, i.x = inX, i.y = inY, i.z = inZ WHERE i.id = vendor;
  UPDATE vendors v SET v.state = 2, v.x = worldX, v.z = worldZ, v.initialized_at = clock, v.charged_until = clock, v.empty_since = clock, v.vendor_condition = whole
    WHERE v.id = vendor;

  RETURN 1;

END $$

DELIMITER ;

DROP FUNCTION IF EXISTS `sf_VendorRename`;

DELIMITER $$

CREATE FUNCTION `sf_VendorRename`(vendor BIGINT(20) UNSIGNED, who BIGINT(20) UNSIGNED, vendor_name TEXT CHARSET utf8) RETURNS bigint(20) SQL SECURITY INVOKER
BEGIN

--
-- Gives a vendor another name. Whether it is a name is for the zone to know, before it asks.
--
-- Returns 1, or, with nothing changed,
--  -1 no such vendor    -2 somebody else's
--

  DECLARE keeper BIGINT(20) UNSIGNED DEFAULT NULL;
  DECLARE now_state INT DEFAULT NULL;

  -- a missing row leaves the variable as it was
  DECLARE CONTINUE HANDLER FOR NOT FOUND BEGIN END;

  SELECT v.owner_id, v.state INTO keeper, now_state FROM vendors v WHERE v.id = vendor FOR UPDATE;
  IF keeper IS NULL OR now_state = 3 THEN
    RETURN -1;
  ELSEIF keeper <> who THEN
    RETURN -2;
  END IF;

  UPDATE vendors v SET v.name = vendor_name WHERE v.id = vendor;
  UPDATE items i SET i.customName = vendor_name WHERE i.id = vendor;

  RETURN 1;

END $$

DELIMITER ;

DROP FUNCTION IF EXISTS `sf_VendorRemove`;

DELIMITER $$

CREATE FUNCTION `sf_VendorRemove`(vendor BIGINT(20) UNSIGNED, who BIGINT(20) UNSIGNED) RETURNS bigint(20) SQL SECURITY INVOKER
BEGIN

--
-- Removes a vendor: its owner does it, or the owner of the house it stands in. The thing
-- goes, its line stays (state 3).
--
-- Returns 1, also if it was done before, or, with nothing changed,
--  -1 no such vendor    -2 neither his vendor nor in his house
--  -10 there are goods at it: nothing may be left at a place that is gone
--

  DECLARE keeper BIGINT(20) UNSIGNED DEFAULT NULL;
  DECLARE now_state INT DEFAULT NULL;
  DECLARE house BIGINT(20) UNSIGNED DEFAULT 0;
  DECLARE landlord BIGINT(20) UNSIGNED DEFAULT NULL;
  DECLARE goods INT DEFAULT 0;
  DECLARE clock BIGINT DEFAULT NULL;

  -- a missing row leaves the variable as it was
  DECLARE CONTINUE HANDLER FOR NOT FOUND BEGIN END;

  SELECT v.owner_id, v.state, v.structure_id INTO keeper, now_state, house FROM vendors v WHERE v.id = vendor FOR UPDATE;
  IF keeper IS NULL THEN
    RETURN -1;
  END IF;

  SELECT s.owner INTO landlord FROM structures s WHERE s.ID = house AND house > 0;
  IF keeper <> who AND NOT (landlord <=> who) THEN
    RETURN -2;
  ELSEIF now_state = 3 THEN
    RETURN 1;
  END IF;

  SELECT (SELECT COUNT(*) FROM commerce_auction a WHERE a.bazaar_id = vendor) + (SELECT COUNT(*) FROM items i WHERE i.parent_id = vendor)
    + (SELECT COUNT(*) FROM resource_containers r WHERE r.parent_id = vendor) INTO goods;
  IF goods > 0 THEN
    RETURN -10;
  END IF;

  SELECT g.global_Tick_Count DIV 1000 INTO clock FROM galaxy g WHERE g.galaxy_id = 2;
  DELETE FROM items WHERE id = vendor;
  UPDATE vendors v SET v.state = 3, v.removed_at = clock, v.removed_by = who WHERE v.id = vendor;

  RETURN 1;

END $$

DELIMITER ;

SET SQL_MODE=@OLD_SQL_MODE;
