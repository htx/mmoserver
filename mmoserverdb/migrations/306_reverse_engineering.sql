-- Reverse engineering (docs/SPACE.md): the component analysis tool holds the parts that somebody analyses, and a part that was found shows its level.
--
-- Needs migrations 291 and 302 and the ZoneServer of the same day. Safe to run twice.
USE swganh;

-- As many as the client's template says (containerVolumeLimit).
UPDATE item_types SET container = 10 WHERE object_string = 'object/tangible/ship/crafted/reverse_engineering/shared_analysis_tool.iff';

-- As in migration 291, with the level as the last line.
DROP FUNCTION IF EXISTS sf_ShipPartMake;
DELIMITER $$
CREATE FUNCTION sf_ShipPartMake(inventory BIGINT(20) UNSIGNED, of_component VARCHAR(64)) RETURNS BIGINT(20) SQL SECURITY INVOKER
BEGIN
  DECLARE kind_of VARCHAR(20) DEFAULT NULL;
  DECLARE type_of, level_of INT UNSIGNED DEFAULT NULL;
  DECLARE lines_of TEXT DEFAULT NULL;
  SELECT p.kind, p.level, t.id FROM ship_found_parts p INNER JOIN ship_components c ON (c.name = p.component) INNER JOIN item_types t ON (t.object_string = c.model)
   WHERE p.component = of_component LIMIT 1 INTO kind_of, level_of, type_of;
  IF type_of IS NULL THEN
    RETURN 0;
  END IF;
  SELECT JSON_ARRAYAGG(JSON_OBJECT('name', attribute, 'value', CAST(ROUND(least + RAND() * (most - least), 2) AS CHAR))) FROM ship_found_values WHERE kind = kind_of AND level = level_of INTO lines_of;
  SET lines_of = JSON_ARRAY_APPEND(lines_of, '$', JSON_OBJECT('name', 'reverseengineeringlevel', 'value', CAST(level_of AS CHAR)));
  RETURN GREATEST(0, sf_LootedItemCreate(26, type_of, inventory, '', 0, 0, '', lines_of));
END $$
DELIMITER ;

-- As in migration 302, with the tool: the character builder terminal gives it.
DROP FUNCTION IF EXISTS sf_ShipThingMake;
DELIMITER $$
CREATE FUNCTION sf_ShipThingMake(inventory BIGINT(20) UNSIGNED, of_name VARCHAR(40)) RETURNS BIGINT(20) UNSIGNED SQL SECURITY INVOKER
BEGIN
  DECLARE of_model VARCHAR(128) DEFAULT '';
  DECLARE of_type INT UNSIGNED DEFAULT NULL;
  DECLARE lines_of TEXT DEFAULT NULL;
  CASE of_name
    WHEN 'proton_launcher' THEN SET of_model = 'weapon/missile/shared_wpn_launcher_proton_mk1.iff';
    WHEN 'concussion_launcher' THEN SET of_model = 'weapon/missile/shared_wpn_launcher_concussion_mk1.iff';
    WHEN 'chaff_launcher' THEN SET of_model = 'weapon/missile/shared_countermeasure_chaff_launcher.iff';
    WHEN 'proton_pack' THEN SET of_model = 'weapon/missile/shared_wpn_proton_missile_mk1.iff';
    WHEN 'concussion_pack' THEN SET of_model = 'weapon/missile/shared_wpn_concussion_missile_mk1.iff';
    WHEN 'chaff_pack' THEN SET of_model = 'weapon/missile/shared_countermeasure_chaff_pack.iff';
    WHEN 'repair_kit' THEN SET of_model = 'repair/shared_repair_kit_ship.iff';
    WHEN 'analysis_tool' THEN SET of_model = 'reverse_engineering/shared_analysis_tool.iff';
    ELSE RETURN 0;
  END CASE;
  SELECT MIN(id) FROM item_types WHERE object_string = CONCAT('object/tangible/ship/crafted/', of_model) INTO of_type;
  IF of_type IS NULL THEN
    RETURN 0;
  END IF;
  SET lines_of = CASE of_name
    WHEN 'proton_pack' THEN JSON_ARRAY(JSON_OBJECT('name', 'fltmindamage', 'value', '725'), JSON_OBJECT('name', 'fltmaxdamage', 'value', '1170'), JSON_OBJECT('name', 'fltmaxammo', 'value', '10'), JSON_OBJECT('name', 'fltrefirerate', 'value', '5780'))
    WHEN 'concussion_pack' THEN JSON_ARRAY(JSON_OBJECT('name', 'fltmindamage', 'value', '725'), JSON_OBJECT('name', 'fltmaxdamage', 'value', '1218'), JSON_OBJECT('name', 'fltmaxammo', 'value', '12'), JSON_OBJECT('name', 'fltrefirerate', 'value', '7225'))
    WHEN 'chaff_pack' THEN JSON_ARRAY(JSON_OBJECT('name', 'fltmaxammo', 'value', '14'), JSON_OBJECT('name', 'fltmineffectiveness', 'value', '50'), JSON_OBJECT('name', 'fltmaxeffectiveness', 'value', '80'))
    WHEN 'repair_kit' THEN JSON_ARRAY(JSON_OBJECT('name', 'repaircharges', 'value', '8000'))
    WHEN 'analysis_tool' THEN JSON_ARRAY()
    ELSE JSON_ARRAY(JSON_OBJECT('name', 'hitpointsmax', 'value', '150'), JSON_OBJECT('name', 'armorhpmax', 'value', '75'), JSON_OBJECT('name', 'mass', 'value', '1000'), JSON_OBJECT('name', 'energy_maintenance', 'value', '1000'))
  END;
  RETURN GREATEST(0, sf_LootedItemCreate(26, of_type, inventory, '', 0, 0, '', lines_of));
END $$
DELIMITER ;

-- Those that were found before. What came out of a tool has a maker and no level: it can't be analysed again.
INSERT INTO item_attributes (item_id, attribute_id, value, `order`)
  SELECT i.id, l.id, p.level, 40 FROM items i INNER JOIN item_types t ON (t.id = i.item_type) INNER JOIN ship_components c ON (c.model = t.object_string) INNER JOIN ship_found_parts p ON (p.component = c.name)
    INNER JOIN attributes l ON (l.name = 'reverseengineeringlevel')
   WHERE NOT EXISTS (SELECT 1 FROM item_attributes v WHERE v.item_id = i.id AND v.attribute_id = l.id)
     AND NOT EXISTS (SELECT 1 FROM item_attributes v INNER JOIN attributes a ON (a.id = v.attribute_id AND a.name = 'crafter') WHERE v.item_id = i.id AND v.value <> '');
