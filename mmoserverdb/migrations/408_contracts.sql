-- Orders for crafters (docs/CONTRACTS.md): the contractors in the halls of the Commerce Guild have something to say. Written by tools/reference/contracts_sql.py:
-- edit that, not this. What they say (keys of the client's texts), their crates, and what is known of an order. data/script/quests/contracts does the rest.
--
-- Safe to run twice; without it they say nothing.
USE swganh;

CREATE TABLE IF NOT EXISTS character_contracts (
  character_id BIGINT(20) UNSIGNED NOT NULL PRIMARY KEY,
  crate_id BIGINT(20) UNSIGNED NOT NULL COMMENT 'items.id',
  item_type INT(10) UNSIGNED NOT NULL COMMENT 'what he has to craft',
  wanted TINYINT(3) UNSIGNED NOT NULL,
  done TINYINT(3) UNSIGNED NOT NULL DEFAULT 0 COMMENT 'how many are in the crate',
  credits INT(10) UNSIGNED NOT NULL,
  xp_type VARCHAR(64) NOT NULL,
  experience INT(10) UNSIGNED NOT NULL,
  CONSTRAINT fk_contracts_character FOREIGN KEY (character_id) REFERENCES characters (id) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci COMMENT='orders for crafters';

CREATE TABLE IF NOT EXISTS contract_settings (
  conversation_id INT(10) UNSIGNED NOT NULL PRIMARY KEY,
  first_crate INT(10) UNSIGNED NOT NULL COMMENT 'item_types.id of the first of the seven crates'
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci COMMENT='what the script of the contractors has to know';

-- things
INSERT IGNORE INTO item_types (id, object_string, stf_name, stf_file, stf_detail_name, stf_detail_file, bazaar_category, equipSlots, equipRestrictions, complete, b_isSitable, container) VALUES
  (10141, 'object/tangible/container/quest/crafting_contract/shared_generic_crate.iff', 'contract_crate', 'quest_item_n', 'contract_crate', 'quest_item_d', 8205, '0', 0, 'No', 0, 0),
  (10142, 'object/tangible/container/quest/crafting_contract/shared_furniture_crate.iff', 'contract_crate', 'quest_item_n', 'contract_crate', 'quest_item_d', 8205, '0', 0, 'No', 0, 0),
  (10143, 'object/tangible/container/quest/crafting_contract/shared_armor_crate.iff', 'contract_crate', 'quest_item_n', 'contract_crate', 'quest_item_d', 8205, '0', 0, 'No', 0, 0),
  (10144, 'object/tangible/container/quest/crafting_contract/shared_food_crate.iff', 'contract_crate', 'quest_item_n', 'contract_crate', 'quest_item_d', 8205, '0', 0, 'No', 0, 0),
  (10145, 'object/tangible/container/quest/crafting_contract/shared_droid_crate.iff', 'contract_crate', 'quest_item_n', 'contract_crate', 'quest_item_d', 8205, '0', 0, 'No', 0, 0),
  (10146, 'object/tangible/container/quest/crafting_contract/shared_clothing_crate.iff', 'contract_crate', 'quest_item_n', 'contract_crate', 'quest_item_d', 8205, '0', 0, 'No', 0, 0),
  (10147, 'object/tangible/container/quest/crafting_contract/shared_weapon_crate.iff', 'contract_crate', 'quest_item_n', 'contract_crate', 'quest_item_d', 8205, '0', 0, 'No', 0, 0);

INSERT IGNORE INTO item_family_attribute_defaults (item_type_id, attribute_id, family_id, attribute_value, attribute_value_max, attribute_order, attribute_type)
  SELECT v.id, a.id, 9, v.value, '', IF(a.name = 'volume', 3, 5), 0 FROM (
    SELECT 10141 AS id, 'volume' AS name, '1' AS value
    UNION ALL SELECT 10141, 'original_name', '@quest_item_n:contract_crate'
    UNION ALL SELECT 10141, 'contents', ''
    UNION ALL SELECT 10141, 'quantity', ''
    UNION ALL SELECT 10142, 'volume', '1'
    UNION ALL SELECT 10142, 'original_name', '@quest_item_n:contract_crate'
    UNION ALL SELECT 10142, 'contents', ''
    UNION ALL SELECT 10142, 'quantity', ''
    UNION ALL SELECT 10143, 'volume', '1'
    UNION ALL SELECT 10143, 'original_name', '@quest_item_n:contract_crate'
    UNION ALL SELECT 10143, 'contents', ''
    UNION ALL SELECT 10143, 'quantity', ''
    UNION ALL SELECT 10144, 'volume', '1'
    UNION ALL SELECT 10144, 'original_name', '@quest_item_n:contract_crate'
    UNION ALL SELECT 10144, 'contents', ''
    UNION ALL SELECT 10144, 'quantity', ''
    UNION ALL SELECT 10145, 'volume', '1'
    UNION ALL SELECT 10145, 'original_name', '@quest_item_n:contract_crate'
    UNION ALL SELECT 10145, 'contents', ''
    UNION ALL SELECT 10145, 'quantity', ''
    UNION ALL SELECT 10146, 'volume', '1'
    UNION ALL SELECT 10146, 'original_name', '@quest_item_n:contract_crate'
    UNION ALL SELECT 10146, 'contents', ''
    UNION ALL SELECT 10146, 'quantity', ''
    UNION ALL SELECT 10147, 'volume', '1'
    UNION ALL SELECT 10147, 'original_name', '@quest_item_n:contract_crate'
    UNION ALL SELECT 10147, 'contents', ''
    UNION ALL SELECT 10147, 'quantity', ''
  ) v INNER JOIN attributes a ON (a.name = v.name);

-- each has its own line
UPDATE item_family_attribute_defaults d INNER JOIN attributes a ON (a.id = d.attribute_id AND a.name IN ('contents', 'quantity')) SET d.attribute_order = IF(a.name = 'contents', 6, 7)
 WHERE d.family_id = 9 AND d.item_type_id BETWEEN 10141 AND 10147;

INSERT IGNORE INTO conversations (id, description) VALUES
  (3185, 'the Commerce Guild: contractor');

INSERT IGNORE INTO conversation_options (id, customText, stf_file, stf_variable, event, pageLink) VALUES
  (486001, '', 'conversation/crafting_contractor', 's_eb7fcc27', 0, 2),
  (486002, '', 'conversation/crafting_contractor', 's_b9dc4832', 0, 20),
  (486003, '', 'conversation/crafting_contractor', 's_9545de7b', 301, 3),
  (486004, '', 'conversation/crafting_contractor', 's_445effe2', 302, 3),
  (486005, '', 'conversation/crafting_contractor', 's_bc453c0d', 303, 3),
  (486006, '', 'conversation/crafting_contractor', 's_f38e5bb9', 304, 3),
  (486007, '', 'conversation/crafting_contractor', 's_f19dea3c', 305, 3),
  (486008, '', 'conversation/crafting_contractor', 's_bf890106', 306, 3),
  (486009, '', 'conversation/crafting_contractor', 's_86f52ae1', 307, 3),
  (486010, '', 'conversation/crafting_contractor', 's_220e8901', 0, 20),
  (486011, '', 'conversation/crafting_contractor', 's_f59f8579', 311, 4),
  (486012, '', 'conversation/crafting_contractor', 's_2c56a5af', 312, 4),
  (486013, '', 'conversation/crafting_contractor', 's_37b62865', 313, 4),
  (486014, '', 'conversation/crafting_contractor', 's_deaa4415', 0, 20),
  (486015, '', 'conversation/crafting_contractor', 's_d5278cc5', 321, 5),
  (486016, '', 'conversation/crafting_contractor', 's_b2b95d1f', 0, 20),
  (486017, '', 'conversation/crafting_contractor', 's_9c7d6f79', 0, 9),
  (486018, '', 'conversation/crafting_contractor', 's_bdac2f18', 322, 10);

INSERT IGNORE INTO conversation_option_batches (id, option_id) VALUES
  (486001, 486001),
  (486001, 486002),
  (486002, 486003),
  (486002, 486004),
  (486002, 486005),
  (486002, 486006),
  (486002, 486007),
  (486002, 486008),
  (486002, 486009),
  (486002, 486010),
  (486003, 486011),
  (486003, 486012),
  (486003, 486013),
  (486003, 486014),
  (486004, 486015),
  (486004, 486016),
  (486005, 486017),
  (486005, 486018);

INSERT IGNORE INTO conversation_pages (conversation_id, page, customText, stfFile, stfVariable, option_batch, animation) VALUES
  (3185, 1, '', 'conversation/crafting_contractor', 's_14e7249', 486001, 0),
  (3185, 2, '', 'conversation/crafting_contractor', 's_404252ce', 486002, 0),
  (3185, 3, '', 'conversation/crafting_contractor', 's_8cadb7f', 486003, 0),
  (3185, 4, '', 'conversation/crafting_contractor', 's_f58f323c', 486004, 0),
  (3185, 5, '', 'conversation/crafting_contractor', 's_62092c04', 0, 0),
  (3185, 6, '', 'conversation/crafting_contractor', 's_82c3e20a', 0, 0),
  (3185, 7, '', 'conversation/crafting_contractor', 's_7db7e801', 0, 0),
  (3185, 8, '', 'conversation/crafting_contractor', 's_d5a1b00c', 486005, 0),
  (3185, 9, '', 'conversation/crafting_contractor', 's_51b72d61', 0, 0),
  (3185, 10, '', 'conversation/crafting_contractor', 's_436186dd', 0, 0),
  (3185, 11, '', 'conversation/crafting_contractor', 's_a62477a9', 0, 0),
  (3185, 12, '', 'conversation/crafting_contractor', 's_e3aab67f', 0, 0),
  (3185, 20, '', 'conversation/crafting_contractor', 's_73c628e8', 0, 0);

INSERT IGNORE INTO contract_settings (conversation_id, first_crate) VALUES
  (3185, 10141);

-- those who stand there have nothing else to say
INSERT INTO persistent_npc_attributes (npc_id, attribute_id, value)
  SELECT n.id, a.id, 3185 FROM persistent_npcs n INNER JOIN attributes a ON (a.name = 'base_conversation')
   WHERE n.stf_variable_id = 'crafting_contractor' AND NOT EXISTS (SELECT 1 FROM persistent_npc_attributes v WHERE v.npc_id = n.id AND v.attribute_id = a.id);
UPDATE persistent_npcs SET family = 13 WHERE stf_variable_id = 'crafting_contractor';
DELETE v FROM persistent_npc_attributes v INNER JOIN attributes a ON (a.id = v.attribute_id AND a.name = 'no_chat') INNER JOIN persistent_npcs n ON (n.id = v.npc_id) WHERE n.stf_variable_id = 'crafting_contractor';

DROP FUNCTION IF EXISTS `sf_ContractPut`;

DELIMITER $$

/*!50003 SET @TEMP_SQL_MODE=@@SQL_MODE, SQL_MODE='STRICT_TRANS_TABLES,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ $$
CREATE FUNCTION `sf_ContractPut`(who BIGINT(20) UNSIGNED, crate BIGINT(20) UNSIGNED, thing BIGINT(20) UNSIGNED, maker VARCHAR(64) CHARSET utf8 COLLATE utf8_general_ci) RETURNS int(11) SQL SECURITY INVOKER
BEGIN

--
-- A crafter puts a thing into the crate of his order (docs/CONTRACTS.md): it is gone, and counts. Both, or neither.
--
-- Returns how many are in the crate then, or, with nothing changed,
--  -1 that isn't the crate of an order of his      -2 it is full
--  -3 that isn't what was ordered                  -4 nobody has crafted it
--  -5 somebody else has
--

  DECLARE wants INT UNSIGNED DEFAULT NULL;
  DECLARE needs INT DEFAULT 0;
  DECLARE has INT DEFAULT 0;
  DECLARE kind INT UNSIGNED DEFAULT NULL;
  DECLARE made_by VARCHAR(255) CHARSET utf8 COLLATE utf8_general_ci DEFAULT '';

  -- a missing row leaves the variable as it was
  DECLARE CONTINUE HANDLER FOR NOT FOUND BEGIN END;

  SELECT c.item_type, c.wanted, c.done INTO wants, needs, has FROM character_contracts c WHERE c.character_id = who AND c.crate_id = crate FOR UPDATE;
  SELECT i.item_type INTO kind FROM items i WHERE i.id = thing AND i.parent_id = who + 1 FOR UPDATE;
  IF wants IS NULL OR kind IS NULL THEN
    RETURN -1;
  ELSEIF has >= needs THEN
    RETURN -2;
  ELSEIF kind <> wants THEN
    RETURN -3;
  END IF;
  SELECT IFNULL(MAX(v.value), '') INTO made_by FROM item_attributes v INNER JOIN attributes a ON (a.id = v.attribute_id AND a.name = 'crafter') WHERE v.item_id = thing;
  IF made_by = '' THEN
    RETURN -4;
  ELSEIF made_by <> maker THEN
    RETURN -5;
  END IF;

  DELETE FROM item_attributes WHERE item_id = thing;
  DELETE FROM items WHERE id = thing;
  UPDATE character_contracts c SET c.done = c.done + 1 WHERE c.character_id = who;
  UPDATE item_attributes v INNER JOIN attributes a ON (a.id = v.attribute_id AND a.name = 'quantity') SET v.value = CONCAT(has + 1, ' of ', needs) WHERE v.item_id = crate;
  RETURN has + 1;

END $$
/*!50003 SET SESSION SQL_MODE=@TEMP_SQL_MODE */  $$

DELIMITER ;

DROP FUNCTION IF EXISTS `sf_ContractPay`;

DELIMITER $$

/*!50003 SET @TEMP_SQL_MODE=@@SQL_MODE, SQL_MODE='STRICT_TRANS_TABLES,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ $$
CREATE FUNCTION `sf_ContractPay`(who BIGINT(20) UNSIGNED, experience_room INT) RETURNS int(11) SQL SECURITY INVOKER
BEGIN

--
-- The contractor takes a full crate and pays: credits, and as much of the experience as there is room for. All or nothing.
--
-- Returns 1, or 0 with nothing changed: he has no order, the crate isn't full or not with him, or he can't carry so much.
--

  DECLARE crate BIGINT UNSIGNED DEFAULT NULL;
  DECLARE pays INT DEFAULT 0;
  DECLARE kind VARCHAR(64) CHARSET utf8 COLLATE utf8_general_ci DEFAULT '';
  DECLARE cash BIGINT DEFAULT NULL;

  -- a missing row leaves the variable as it was
  DECLARE CONTINUE HANDLER FOR NOT FOUND BEGIN END;

  SELECT c.crate_id, c.credits, c.xp_type INTO crate, pays, kind FROM character_contracts c WHERE c.character_id = who AND c.done >= c.wanted FOR UPDATE;
  SELECT i.credits INTO cash FROM inventories i WHERE i.id = who + 1 FOR UPDATE;
  IF crate IS NULL OR cash IS NULL OR cash + pays > 2147483647 OR NOT EXISTS (SELECT 1 FROM items i WHERE i.id = crate AND i.parent_id = who + 1) THEN
    RETURN 0;
  END IF;

  DELETE FROM character_contracts WHERE character_id = who;
  DELETE FROM item_attributes WHERE item_id = crate;
  DELETE FROM items WHERE id = crate;
  UPDATE inventories i SET i.credits = i.credits + pays WHERE i.id = who + 1;
  IF experience_room > 0 THEN
    INSERT INTO character_xp (character_id, xp_id, value) SELECT who, x.id, experience_room FROM xp_types x WHERE x.xp_type = kind ON DUPLICATE KEY UPDATE value = value + experience_room;
  END IF;
  RETURN 1;

END $$
/*!50003 SET SESSION SQL_MODE=@TEMP_SQL_MODE */  $$

DELIMITER ;

INSERT INTO config_zone_scripts (planet_id, file, priority)
  SELECT DISTINCT n.planet_id, 'script/quests/contracts/contractors.cs', 0 FROM persistent_npcs n
   WHERE n.stf_variable_id = 'crafting_contractor' AND NOT EXISTS (SELECT 1 FROM config_zone_scripts c WHERE c.planet_id = n.planet_id AND c.file = 'script/quests/contracts/contractors.cs');
