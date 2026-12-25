-- Locked containers (KNOWN_ISSUES #127): humanoid NPCs drop them, and a smuggler slices them
-- open. After migration 181, and together with the new ZoneServer: an older one drops them
-- too, but nobody can open them there. The function is the one in swganh/functions; it is here
-- for databases that only get their migrations. Safe to run twice.
USE swganh;

-- The client's container/loot/shared_player_loot_crate is no container, only a thing that looks
-- like one: there is nothing in it until it is open. shared_loot_crate has room for 20.
INSERT IGNORE INTO item_types (id, object_string, stf_name, stf_file, stf_detail_name, stf_detail_file, bazaar_category, equipSlots, equipRestrictions, complete, b_isSitable, container) VALUES
  (3413, 'object/tangible/container/loot/shared_player_loot_crate.iff', 'locked_loot_crate', 'container_name', 'locked_loot_crate_d', 'container_name', 8203, '0', 0, 'No', 0, 0),
  (3414, 'object/tangible/container/loot/shared_loot_crate.iff', 'loot_crate', 'container_name', 'loot_crate_d', 'container_name', 8203, '0', 0, 'No', 0, 20);

-- "Locked loot crates now indicate whether they are sliceable or not when examined" (patch
-- notes of Publish 5, 16 December 2003).
INSERT IGNORE INTO item_family_attribute_defaults (family_id, item_type_id, attribute_id, attribute_value, attribute_value_max, attribute_order, attribute_type)
  SELECT 9, 3413, a.id, IF(a.name = 'volume', '1', '@obj_attr_n:slicable'), '', IF(a.name = 'volume', 1, 2), 0 FROM attributes a WHERE a.name IN ('volume', 'lock_mechanism');
INSERT IGNORE INTO item_family_attribute_defaults (family_id, item_type_id, attribute_id, attribute_value, attribute_value_max, attribute_order, attribute_type)
  SELECT 9, 3414, a.id, '1', '', 1, 0 FROM attributes a WHERE a.name = 'volume';

INSERT IGNORE INTO slicing_settings (name, value, source) VALUES
  ('container_items', 3, 'the most in a locked container, every number from 1 on as likely: 61, 57 and 47 of 166 (rodav, 22 February 2005; swganh wiki, Slicing 4 (Source))'),
  ('container_empty', 1, 'percent of the locked containers with nothing in them: 1 of those 166');

ALTER TABLE slice_log ADD COLUMN IF NOT EXISTS made BIGINT(20) UNSIGNED DEFAULT NULL COMMENT 'the open container that a locked one has become';

-- What was in the 166 containers, by group; each thing in one is rolled for itself. Without what
-- the server hasn't got: 11 skill attachments, 7 disks and plans, 2 clasps and 1 piece of leather.
CREATE TABLE IF NOT EXISTS slicing_crate_pools (
  pool VARCHAR(32) NOT NULL COMMENT 'loot_pool_items.pool',
  weight INT(11) UNSIGNED NOT NULL,
  source VARCHAR(255) NOT NULL,
  PRIMARY KEY (pool)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;

INSERT IGNORE INTO slicing_crate_pools (pool, weight, source) VALUES
  ('crate_weapons', 150, 'in 166 locked containers; swganh wiki, Slicing 4 (Source)'),
  ('finery', 80, 'clothes and jewelry, 3 shoulder straps among them; as crate_weapons'),
  ('crate_gadgets', 42, 'broken ones; as crate_weapons'),
  ('locked_container', 16, 'another one; as crate_weapons'),
  ('crate_components', 8, 'for crafters; as crate_weapons');

INSERT IGNORE INTO loot_pool_items (pool, item_type_id, item_family, weight) VALUES
  ('locked_container', 3413, 9, 1),
  ('crate_weapons', 2344, 10, 25), -- CDEF rifle
  ('crate_weapons', 2326, 10, 23), -- CDEF pistol
  ('crate_weapons', 2307, 10, 21), -- CDEF carbine
  ('crate_weapons', 2281, 10, 17), -- survival knife
  ('crate_weapons', 2630, 10, 13), -- stone knife
  ('crate_weapons', 2290, 10, 12), -- wood staff
  ('crate_weapons', 2291, 10, 12), -- reinforced combat staff
  ('crate_weapons', 2280, 10, 11), -- dagger
  ('crate_weapons', 2276, 10, 11), -- heavy axe
  ('crate_weapons', 2301, 10, 3),  -- sword
  ('crate_weapons', 2327, 10, 1),  -- D18 pistol
  ('crate_weapons', 2289, 10, 1),  -- metal staff
  ('crate_gadgets', 3006, 9, 5),   -- impulse detectors: 15
  ('crate_gadgets', 3007, 9, 5),
  ('crate_gadgets', 3008, 9, 5),
  ('crate_gadgets', 3001, 9, 4),   -- electrobinoculars: 7
  ('crate_gadgets', 3002, 9, 3),
  ('crate_gadgets', 3012, 9, 3),   -- hand-held viewscreens: 5
  ('crate_gadgets', 3013, 9, 2),
  ('crate_gadgets', 3005, 9, 4),   -- datapad
  ('crate_gadgets', 3009, 9, 4),   -- recording rod
  ('crate_gadgets', 3011, 9, 3),   -- meson taloscope
  ('crate_gadgets', 3003, 9, 2),   -- instrument calibrator
  ('crate_gadgets', 3010, 9, 2),   -- sandstat
  ('crate_components', 1406, 13, 2), -- chemical release duration mechanism
  ('crate_components', 1544, 13, 2), -- projectile feed mechanism
  ('crate_components', 1540, 13, 1), -- blaster rifle barrel
  ('crate_components', 1400, 13, 1), -- dispersal mechanism
  ('crate_components', 1404, 13, 1), -- liquid suspension
  ('crate_components', 1410, 13, 1); -- solid delivery shell

-- Reconstructed: a smuggler wrote in August 2003 that all the containers for his first slicing
-- box took him about 700 Meatlumps (The Smuggler's Den). It takes 20 that open, so 27 to 40.
INSERT INTO loot_rules (pool, npc_match, chance_first, chance_more, max_items)
  SELECT 'locked_container', 'humanoid', 0.05, 0, 1 FROM DUAL
    WHERE NOT EXISTS (SELECT 1 FROM loot_rules r WHERE r.pool = 'locked_container' AND r.npc_match = 'humanoid');

SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='STRICT_TRANS_TABLES,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION';

DROP FUNCTION IF EXISTS `sf_SliceCrate`;

DELIMITER $$

CREATE FUNCTION `sf_SliceCrate`(who BIGINT(20) UNSIGNED, crate BIGINT(20) UNSIGNED, knife BIGINT(20) UNSIGNED, knife_uses INT(11), contents TEXT CHARSET utf8) RETURNS bigint(20) SQL SECURITY INVOKER
BEGIN

--
-- A locked container is sliced open: takes a charge of the knife, puts an open container
-- (type 3414) with `contents` into the smuggler's inventory and removes the locked one
-- (type 3413). slice_log has a line for it, with the new container in `made`. One that is
-- spoilt goes through sf_SliceEnd.
--
-- contents: [{"family": 10, "type": 2344}, ...], rolled by the zone; may be empty.
--
-- Asked for the same again, because the answer was lost, it changes nothing and gives the
-- same answer: the first contents count.
-- Returns the open container's id or, with nothing changed,
--  -1 no such locked container             -2 it has been opened, or spoilt, before
--  -5 the knife isn't there, or has another number of charges
--  -7 a thing the server doesn't know
-- -12 the container isn't with him
--

  DECLARE checked BIGINT(20) DEFAULT NULL;
  DECLARE charges_line BIGINT(20) UNSIGNED DEFAULT NULL;
  DECLARE charges INT DEFAULT 1;
  DECLARE by_whom BIGINT(20) UNSIGNED DEFAULT NULL;
  DECLARE was_made BIGINT(20) UNSIGNED DEFAULT NULL;
  DECLARE known INT DEFAULT 0;
  DECLARE place INT DEFAULT 0;
  DECLARE opened BIGINT(20) UNSIGNED DEFAULT NULL;
  DECLARE thing BIGINT(20) UNSIGNED DEFAULT NULL;

  -- a missing row leaves the variable as it was
  DECLARE CONTINUE HANDLER FOR NOT FOUND BEGIN END;

  -- first of all, as in sf_SliceEnd: it locks what this changes
  SET checked = sf_SliceCheck(who, crate, knife, 0, 'container');

  SELECT l.character_id, l.made INTO by_whom, was_made FROM slice_log l WHERE l.thing_id = crate;
  IF by_whom IS NOT NULL THEN
    RETURN IF(by_whom = who AND was_made IS NOT NULL, was_made, -2);
  ELSEIF checked < 0 THEN
    RETURN checked;
  ELSEIF checked <> knife_uses THEN
    RETURN -5;
  END IF;

  -- attribute 23: counter_uses_remaining
  SELECT v.id, CAST(v.value AS SIGNED) INTO charges_line, charges FROM item_attributes v WHERE v.item_id = knife AND v.attribute_id = 23 LIMIT 1;

  SELECT COUNT(*) INTO known FROM JSON_TABLE(contents, '$[*]' COLUMNS (family INT PATH '$.family', type INT PATH '$.type')) c
    INNER JOIN item_types t ON (t.id = c.type) INNER JOIN item_families f ON (f.id = c.family);
  IF known <> JSON_LENGTH(contents) OR NOT EXISTS (SELECT 1 FROM item_types t WHERE t.id = 3414) THEN
    RETURN -7;
  END IF;

  -- family 9: generic; 99: on no planet
  SET opened = sf_DefaultItemCreate(9, 3414, who + 1, 0, 99, 0, 0, 0, '');
  WHILE place < known DO
    SET thing = sf_DefaultItemCreate(JSON_VALUE(contents, CONCAT('$[', place, '].family')), JSON_VALUE(contents, CONCAT('$[', place, '].type')), opened, 0, 99, 0, 0, 0, '');
    INSERT INTO item_attributes (item_id, attribute_id, value, `order`) SELECT thing, a.id, '1', 99 FROM attributes a WHERE a.name = 'looted';
    SET place = place + 1;
  END WHILE;

  INSERT INTO slice_log (thing_id, character_id, thing_kind, item_type, outcome, made) VALUES (crate, who, 'container', 3413, 'opened', opened);

  -- Last: it locks the places beside the lines it deletes.
  IF charges = 1 THEN
    DELETE FROM items WHERE id = knife;
  ELSE
    UPDATE item_attributes v SET v.value = charges - 1 WHERE v.id = charges_line;
  END IF;
  DELETE FROM items WHERE id = crate;

  RETURN opened;

END $$

DELIMITER ;

SET SQL_MODE=@OLD_SQL_MODE;
