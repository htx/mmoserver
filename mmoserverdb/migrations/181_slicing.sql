-- Slicing: tools, numbers and what the database does (KNOWN_ISSUES #123).
--
-- Run it together with the new ZoneServer: without this nobody can slice, and an older
-- ZoneServer gives knives charges that nothing uses. While the zones are down, or things
-- that are loaded keep their old values until their owner logs in again. The functions are
-- the ones in swganh/functions; they are here for databases that only get their migrations.
-- Safe to run twice.
USE swganh;

-- The numbers. Smuggler FAQ: of the official forums, v1.47 (2 July 2004) and v1.5 (March 2005).
CREATE TABLE IF NOT EXISTS slicing_settings (
  name VARCHAR(32) NOT NULL,
  value BIGINT(20) NOT NULL,
  source VARCHAR(255) NOT NULL,
  PRIMARY KEY (name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;

INSERT IGNORE INTO slicing_settings (name, value, source) VALUES
  ('analyzer_chance', 75, 'percent: how often a Flow Analyzer Node names the right wire; Smuggler FAQ v1.47'),
  ('experience_item', 250, 'for a weapon, a piece of armor or a container; Smuggler FAQ v1.47 and chat logs on the swganh wiki'),
  ('effectiveness_max', 90, 'percent: no slice brings armor above it; patch notes of Publish 4, November 2003'),
  ('armor_no_encumbrance', 1, '1: half of the slices of armor without encumbrance are for encumbrance and change nothing, as for shield generators in the Smuggler FAQ v1.47; 0: all are for effectiveness, our own choice'),
  ('experience_terminal', 100, 'for a mission terminal; Smuggler FAQ v1.47 and chat logs on the swganh wiki'),
  ('terminal_pay_lowest', 25, 'percent: how much more the missions of the next list pay; Smuggler FAQ v1.47, "about 25-50%"'),
  ('terminal_pay_highest', 50, 'percent; Smuggler FAQ v1.47'),
  ('terminal_pay_minutes', 60, 'how long that waits for the next list; our own choice'),
  ('terminal_wait', 120, 'seconds until he can slice a terminal again, any of them; patch notes of July 2003, Smuggler FAQ v1.47');

CREATE TABLE IF NOT EXISTS slicing_results (
  skill VARCHAR(64) NOT NULL COMMENT 'skills.skill_name; the best one a smuggler has counts',
  what VARCHAR(24) NOT NULL COMMENT 'weapon: damage or speed; armor: effectiveness or encumbrance',
  lowest INT(11) NOT NULL COMMENT 'percent',
  highest INT(11) NOT NULL,
  source VARCHAR(255) NOT NULL,
  PRIMARY KEY (skill, what)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;

-- "Way'ev-Da Slicing Graphs", players' counts of some 700 to 1000 slices of each kind, show
-- a master's: 15-35, 20-45 and 11-35.
INSERT IGNORE INTO slicing_results (skill, what, lowest, highest, source) VALUES
  ('combat_smuggler_slicing_02', 'weapon', 10, 25, 'Smuggler FAQ v1.47'),
  ('combat_smuggler_slicing_03', 'weapon', 10, 25, 'Smuggler FAQ v1.47'),
  ('combat_smuggler_slicing_04', 'weapon', 10, 30, 'Smuggler FAQ v1.47'),
  ('combat_smuggler_master', 'weapon', 15, 35, 'Smuggler FAQ v1.47; swganh wiki, Way''ev-Da Slicing Graphs'),
  ('combat_smuggler_slicing_03', 'effectiveness', 5, 20, 'Smuggler FAQ v1.47'),
  ('combat_smuggler_slicing_04', 'effectiveness', 5, 30, 'Smuggler FAQ v1.47'),
  ('combat_smuggler_master', 'effectiveness', 11, 35, 'Smuggler FAQ v1.47; swganh wiki, Way''ev-Da Slicing Graphs'),
  ('combat_smuggler_slicing_03', 'encumbrance', 5, 30, 'Smuggler FAQ v1.47'),
  ('combat_smuggler_slicing_04', 'encumbrance', 15, 40, 'Smuggler FAQ v1.47'),
  ('combat_smuggler_master', 'encumbrance', 20, 45, 'Smuggler FAQ v1.47; swganh wiki, Way''ev-Da Slicing Graphs');

-- One line for each thing that was sliced or spoilt: nothing is sliced twice.
CREATE TABLE IF NOT EXISTS slice_log (
  thing_id BIGINT(20) UNSIGNED NOT NULL,
  character_id BIGINT(20) UNSIGNED NOT NULL,
  thing_kind VARCHAR(16) NOT NULL,
  item_type INT(11) UNSIGNED NOT NULL,
  outcome VARCHAR(24) NOT NULL COMMENT 'what was improved, or failed',
  percentage INT(11) NOT NULL DEFAULT 0,
  sliced_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (thing_id),
  KEY idx_slice_log_character (character_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;

-- For the server only: the client shows `hacked` or `hacked1`, which it has a text for.
INSERT IGNORE INTO attributes (name, internal, attribute_internal_description) VALUES
  ('slice', 1, 'what a smuggler has made of it: the outcome and its percentage, or failed');

-- A Precision Laser Knife has 10 charges, one for each wire (Smuggler FAQ v1.47; swganh wiki,
-- Crafting Slicing Tools): new ones, and those in the world, packed in crates too.
INSERT IGNORE INTO item_family_attribute_defaults (family_id, item_type_id, attribute_id, attribute_value, attribute_value_max, attribute_order, attribute_type)
  SELECT 27, 2267, a.id, '10', '', 3, 0 FROM attributes a WHERE a.name = 'counter_uses_remaining';

INSERT INTO item_attributes (item_id, attribute_id, value, `order`)
  SELECT i.id, a.id, '10', 3 FROM items i INNER JOIN attributes a ON (a.name = 'counter_uses_remaining')
    WHERE i.item_type = 2267 AND NOT EXISTS (SELECT 1 FROM item_attributes v WHERE v.item_id = i.id AND v.attribute_id = a.id);

-- The Armor Upgrade Kit was the only one of the five tools among the powerups for armor at
-- the bazaar; now they are all in one category (our own choice).
UPDATE item_types SET bazaar_category = 8218 WHERE id = 2265 AND bazaar_category = 1048576;
UPDATE commerce_auction c INNER JOIN items i ON (i.id = c.auction_id) SET c.category = 8218 WHERE i.item_type = 2265 AND c.category = 1048576;

-- Which skill mod helps assembling, for schematics whose skills bring none: general_assembly
-- is an artisan's, and without any about every second attempt fails critically. The smuggler's
-- laser knife uses spice_assembly already, so do his other two tools now (our own choice).
CREATE TABLE IF NOT EXISTS schematic_assembly_mods (
  schematic_group INT(11) UNSIGNED NOT NULL COMMENT 'schematic_groups.id',
  skillmod_id INT(11) UNSIGNED NOT NULL COMMENT 'skillmods.skillmod_id; general_assembly is taken where it is higher',
  PRIMARY KEY (schematic_group)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;

INSERT IGNORE INTO schematic_assembly_mods (schematic_group, skillmod_id)
  SELECT g.id, m.skillmod_id FROM schematic_groups g INNER JOIN skillmods m ON (m.skillmod_name = 'spice_assembly')
    WHERE g.name IN ('craftSmugglerToolsB', 'craftSmugglerToolsC');

SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='STRICT_TRANS_TABLES,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION';

DROP FUNCTION IF EXISTS `sf_SliceCarried`;

DELIMITER $$

CREATE FUNCTION `sf_SliceCarried`(who BIGINT(20) UNSIGNED, holder BIGINT(20) UNSIGNED) RETURNS int(11) SQL SECURITY INVOKER
BEGIN

--
-- Whether a thing that is in `holder` is with a player: 1 in his inventory, in a bag there or
-- in the bag on his back. 0 for what he wears or holds, and for what is packed in a factory
-- crate (family 30). Locks the bags on the way. Up to nine of them in each other, as far as the
-- zone looks (Trade.cpp): where it finds a tool, this has to find it too.
--

  DECLARE above BIGINT(20) UNSIGNED DEFAULT NULL;
  DECLARE in_crate INT DEFAULT 0;
  DECLARE depth INT DEFAULT 0;

  -- a missing row leaves the variable as it was
  DECLARE CONTINUE HANDLER FOR NOT FOUND BEGIN END;

  climb: WHILE holder <> who + 1 DO
    SET depth = depth + 1, above = NULL;
    SELECT i.parent_id, i.item_family = 30 INTO above, in_crate FROM items i WHERE i.id = holder FOR UPDATE;
    IF above IS NULL OR in_crate = 1 OR depth > 9 THEN
      RETURN 0;
    ELSEIF above = who THEN
      LEAVE climb;
    END IF;
    SET holder = above;
  END WHILE;

  RETURN 1;

END $$

DELIMITER ;

DROP FUNCTION IF EXISTS `sf_SliceUse`;

DELIMITER $$

CREATE FUNCTION `sf_SliceUse`(who BIGINT(20) UNSIGNED, tool BIGINT(20) UNSIGNED, uses_before INT(11)) RETURNS bigint(20) SQL SECURITY INVOKER
BEGIN

--
-- Takes one use of a slicing tool: a charge of a laser knife, a whole flow analyzer node or
-- molecular clamp. With the last use the tool is gone. uses_before is how many the zone
-- knows of: asked for the same use again, because the answer was lost, it takes nothing and
-- gives the same answer.
--
-- Returns the uses left or, with nothing changed,
--  -1 no such tool     -2 it has another number of uses
-- -12 it isn't with him
--

  DECLARE holder BIGINT(20) UNSIGNED DEFAULT NULL;
  DECLARE kind INT DEFAULT NULL;
  DECLARE line BIGINT(20) UNSIGNED DEFAULT NULL;
  DECLARE uses INT DEFAULT 1;

  -- a missing row leaves the variable as it was
  DECLARE CONTINUE HANDLER FOR NOT FOUND BEGIN END;

  SELECT i.parent_id, i.item_type INTO holder, kind FROM items i WHERE i.id = tool FOR UPDATE;
  IF holder IS NULL THEN
    RETURN IF(uses_before = 1, 0, -1);
  ELSEIF kind NOT IN (2266, 2267, 2268) THEN
    RETURN -1;
  ELSEIF sf_SliceCarried(who, holder) = 0 THEN
    RETURN -12;
  END IF;

  -- attribute 23: counter_uses_remaining. What has none is used up at once.
  SELECT v.id, CAST(v.value AS SIGNED) INTO line, uses FROM item_attributes v WHERE v.item_id = tool AND v.attribute_id = 23 LIMIT 1;
  IF uses = uses_before - 1 THEN
    RETURN uses;
  ELSEIF uses <> uses_before OR uses < 1 THEN
    RETURN -2;
  ELSEIF uses = 1 THEN
    DELETE FROM items WHERE id = tool;
  ELSE
    UPDATE item_attributes v SET v.value = uses - 1 WHERE v.id = line;
  END IF;

  RETURN uses - 1;

END $$

DELIMITER ;

DROP FUNCTION IF EXISTS `sf_SliceCheck`;

DELIMITER $$

CREATE FUNCTION `sf_SliceCheck`(who BIGINT(20) UNSIGNED, thing BIGINT(20) UNSIGNED, knife BIGINT(20) UNSIGNED, kit BIGINT(20) UNSIGNED, thing_kind CHAR(16) CHARSET utf8) RETURNS bigint(20) SQL SECURITY INVOKER
BEGIN

--
-- Whether a player can slice a thing with this knife and, for a weapon or a piece of armor, this
-- upgrade kit. Changes nothing. The zone asks before it looks which wire he has cut: a refusal
-- that only the wrong one met would tell him which is right, at no cost.
--
-- thing_kind: weapon, armor or container. Returns the knife's charges or
--  -1 no such thing, or no locked container (type 3413)
--  -2 it has been sliced, or spoilt, before
--  -5 the knife isn't there                -6 the kit isn't there
-- -12 the thing isn't with him
--
-- The three things and the bags they are in are locked before the first read without a
-- lock: a transaction that changes a line somebody else has changed since it began to read
-- ends with an error.
--

  DECLARE holder BIGINT(20) UNSIGNED DEFAULT NULL;
  DECLARE thing_type INT DEFAULT 0;
  DECLARE knife_holder BIGINT(20) UNSIGNED DEFAULT NULL;
  DECLARE knife_type INT DEFAULT 0;
  DECLARE kit_holder BIGINT(20) UNSIGNED DEFAULT NULL;
  DECLARE kit_type INT DEFAULT 0;
  DECLARE thing_there INT DEFAULT 0;
  DECLARE knife_there INT DEFAULT 0;
  DECLARE kit_there INT DEFAULT 1;
  DECLARE sliced BIGINT(20) UNSIGNED DEFAULT NULL;
  DECLARE charges INT DEFAULT 1;

  -- a missing row leaves the variable as it was
  DECLARE CONTINUE HANDLER FOR NOT FOUND BEGIN END;

  SELECT i.parent_id, i.item_type INTO holder, thing_type FROM items i WHERE i.id = thing FOR UPDATE;
  SELECT i.parent_id, i.item_type INTO knife_holder, knife_type FROM items i WHERE i.id = knife FOR UPDATE;
  IF thing_kind IN ('weapon', 'armor') THEN
    SELECT i.parent_id, i.item_type INTO kit_holder, kit_type FROM items i WHERE i.id = kit FOR UPDATE;
  END IF;
  SET thing_there = IF(holder IS NULL, 0, sf_SliceCarried(who, holder));
  SET knife_there = IF(knife_type = 2267, sf_SliceCarried(who, knife_holder), 0);
  IF thing_kind IN ('weapon', 'armor') THEN
    SET kit_there = IF(kit_type = IF(thing_kind = 'weapon', 2269, 2265), sf_SliceCarried(who, kit_holder), 0);
  END IF;

  -- in the log or, when that was cleared, marked
  SELECT l.thing_id INTO sliced FROM slice_log l WHERE l.thing_id = thing;
  SELECT v.item_id INTO sliced FROM item_attributes v INNER JOIN attributes a ON (a.id = v.attribute_id) WHERE v.item_id = thing AND a.name = 'slice' LIMIT 1;
  -- attribute 23: counter_uses_remaining
  SELECT CAST(v.value AS SIGNED) INTO charges FROM item_attributes v WHERE v.item_id = knife AND v.attribute_id = 23 LIMIT 1;

  IF sliced IS NOT NULL THEN
    RETURN -2;
  ELSEIF holder IS NULL OR (thing_kind = 'container' AND thing_type <> 3413) THEN
    RETURN -1;
  ELSEIF thing_there = 0 THEN
    RETURN -12;
  ELSEIF knife_there = 0 OR charges < 1 THEN
    RETURN -5;
  ELSEIF kit_there = 0 THEN
    RETURN -6;
  END IF;

  RETURN charges;

END $$

DELIMITER ;

DROP FUNCTION IF EXISTS `sf_SliceEnd`;

DELIMITER $$

CREATE FUNCTION `sf_SliceEnd`(who BIGINT(20) UNSIGNED, thing BIGINT(20) UNSIGNED, knife BIGINT(20) UNSIGNED, knife_uses INT(11), kit BIGINT(20) UNSIGNED, thing_kind CHAR(16) CHARSET utf8, outcome CHAR(24) CHARSET utf8, percentage INT(11), changes TEXT CHARSET utf8) RETURNS bigint(20) SQL SECURITY INVOKER
BEGIN

--
-- The last step of slicing a thing, right or wrong: takes a charge of the knife and the
-- upgrade kit, writes the thing's new values and marks it. A thing is sliced once, whatever
-- came out of it: slice_log has one line for each, with who did it.
--
-- outcome: what was improved, or 'failed'. changes: the visible attributes to write, as
-- [{"name": "...", "value": "..."}]; those it hasn't got yet are put at the end of its list.
-- What the zone is told of the thing's state is the internal attribute `slice`. A slice that
-- worked ends the insurance (Smuggler FAQ v1.47, 2 July 2004), a failed one doesn't (our own
-- choice).
--
-- Asked for the same again, because the answer was lost, it changes nothing and answers 1.
-- Returns 1 or, with nothing changed,
--  -1 no such thing                        -2 it has been sliced, or spoilt, before
--  -5 the knife isn't there, or has another number of charges
--  -6 the kit isn't there                  -7 an attribute the server doesn't know
-- -12 the thing isn't with him
--
-- sf_SliceCheck comes first and locks the three things and their bags. Attributes and the log
-- aren't locked, only the lines that change: with a lock on what isn't there yet, slices of
-- different things would wait for each other.
--

  DECLARE checked BIGINT(20) DEFAULT NULL;
  DECLARE thing_type INT DEFAULT NULL;
  DECLARE charges_line BIGINT(20) UNSIGNED DEFAULT NULL;
  DECLARE charges INT DEFAULT 1;
  DECLARE by_whom BIGINT(20) UNSIGNED DEFAULT NULL;
  DECLARE was CHAR(24) CHARSET utf8 DEFAULT NULL;
  DECLARE was_percentage INT DEFAULT NULL;
  DECLARE known INT DEFAULT 0;
  DECLARE place INT DEFAULT 0;
  DECLARE last_place INT DEFAULT 0;
  DECLARE changed_id INT DEFAULT NULL;
  DECLARE changed_value CHAR(255) CHARSET utf8 DEFAULT NULL;
  DECLARE line BIGINT(20) UNSIGNED DEFAULT NULL;

  -- a missing row leaves the variable as it was
  DECLARE CONTINUE HANDLER FOR NOT FOUND BEGIN END;

  SET checked = sf_SliceCheck(who, thing, knife, kit, thing_kind);

  SELECT l.character_id, l.outcome, l.percentage INTO by_whom, was, was_percentage FROM slice_log l WHERE l.thing_id = thing;
  IF by_whom IS NOT NULL THEN
    RETURN IF(by_whom = who AND was = outcome AND was_percentage = percentage, 1, -2);
  ELSEIF checked < 0 THEN
    RETURN checked;
  ELSEIF checked <> knife_uses THEN
    RETURN -5;
  END IF;

  SELECT i.item_type INTO thing_type FROM items i WHERE i.id = thing;
  -- attribute 23: counter_uses_remaining
  SELECT v.id, CAST(v.value AS SIGNED) INTO charges_line, charges FROM item_attributes v WHERE v.item_id = knife AND v.attribute_id = 23 LIMIT 1;

  SELECT COUNT(*) INTO known FROM JSON_TABLE(changes, '$[*]' COLUMNS (name VARCHAR(255) PATH '$.name')) c
    INNER JOIN attributes a ON (a.name = CONVERT(c.name USING utf8) COLLATE utf8_general_ci);
  IF known <> JSON_LENGTH(changes) OR NOT EXISTS (SELECT 1 FROM attributes a WHERE a.name = 'slice') THEN
    RETURN -7;
  END IF;

  INSERT INTO slice_log (thing_id, character_id, thing_kind, item_type, outcome, percentage) VALUES (thing, who, thing_kind, thing_type, outcome, percentage);

  SELECT IFNULL(MAX(v.`order`), 0) INTO last_place FROM item_attributes v WHERE v.item_id = thing;
  WHILE place < known DO
    SET line = NULL;
    SELECT a.id, JSON_VALUE(changes, CONCAT('$[', place, '].value')) INTO changed_id, changed_value FROM attributes a
      WHERE a.name = CONVERT(JSON_VALUE(changes, CONCAT('$[', place, '].name')) USING utf8) COLLATE utf8_general_ci;
    SELECT v.id INTO line FROM item_attributes v WHERE v.item_id = thing AND v.attribute_id = changed_id LIMIT 1;
    IF line IS NOT NULL THEN
      UPDATE item_attributes v SET v.value = changed_value WHERE v.id = line;
    ELSE
      SET last_place = last_place + 1;
      INSERT INTO item_attributes (item_id, attribute_id, value, `order`) VALUES (thing, changed_id, changed_value, last_place);
    END IF;
    SET place = place + 1;
  END WHILE;
  INSERT INTO item_attributes (item_id, attribute_id, value, `order`)
    SELECT thing, a.id, IF(outcome = 'failed', outcome, CONCAT(outcome, ' ', percentage)), 0 FROM attributes a WHERE a.name = 'slice';

  IF outcome <> 'failed' THEN
    SET line = NULL;
    SELECT v.id INTO line FROM item_attributes v INNER JOIN attributes a ON (a.id = v.attribute_id) WHERE v.item_id = thing AND a.name = 'insured' LIMIT 1;
    UPDATE item_attributes v SET v.value = '0' WHERE v.id = line;
  END IF;

  -- Last: it locks the places beside the lines it deletes.
  IF charges = 1 THEN
    DELETE FROM items WHERE id = knife;
  ELSE
    UPDATE item_attributes v SET v.value = charges - 1 WHERE v.id = charges_line;
  END IF;
  IF thing_kind IN ('weapon', 'armor') THEN
    DELETE FROM items WHERE id = kit;
  END IF;

  RETURN 1;

END $$

DELIMITER ;

SET SQL_MODE=@OLD_SQL_MODE;
