-- What a droid engineer makes (docs/DROIDS.md, "Making them"; KNOWN_ISSUES #238). Five advanced models asked for the finished deed of the
-- same droid where their chassis belongs, 22 slots for modules and armour for a part of a ship, and the scout's trap module came out as
-- a drink container. What belongs there: the swganh wiki's pages of the schematics.
--
-- Safe to run twice; an older ZoneServer runs with it.
USE swganh;

-- the chassis
UPDATE draft_slots SET resource_name = CASE id
    WHEN 4817 THEN 'object/tangible/component/droid/shared_binary_load_lifter_droid_chassis.iff'
    WHEN 4886 THEN 'object/tangible/component/droid/shared_le_repair_droid_chassis.iff'
    WHEN 4935 THEN 'object/tangible/component/droid/shared_probot_droid_chassis.iff'
    WHEN 4953 THEN 'object/tangible/component/droid/shared_r2_droid_chassis.iff'
    ELSE 'object/tangible/component/droid/shared_surgical_droid_chassis.iff' END
  WHERE id IN (4817, 4886, 4935, 4953, 5028) AND component_name = 'base_chassis';

-- any module but the combat module; all of these can stay empty
UPDATE draft_slots SET resource_name = 'object/tangible/component/droid/shared_droid_service_module_base.iff', optional = 1
  WHERE id IN (4683, 4684, 4685, 4796, 4913, 4921, 5023, 5024, 5040, 5047, 5048) AND component_name LIKE 'general_droid_module%';

-- any module, in those that can fight
UPDATE draft_slots SET resource_name = 'object/tangible/component/droid/shared_droid_combat_service_module_base.iff', optional = 1
  WHERE id IN (4527, 4528, 4529, 4855, 4939, 4957, 4986, 4987, 4988, 4998) AND component_name LIKE 'general_droid_module%';

-- armour
UPDATE draft_slots SET resource_name = 'object/tangible/component/droid/shared_defensive_module_base.iff', optional = 1
  WHERE id IN (4814, 4890, 4922, 4932, 4950, 5007) AND component_name = 'droid_defensive_module';

-- the clusters of three: the advanced LE repair droid's for combat modules, too, the surgical droid's not, and two in the advanced R3
UPDATE draft_slots SET resource_name = 'object/tangible/component/droid/shared_combat_socket_bank.iff' WHERE id IN (4888, 4973) AND component_name LIKE 'general_droid_module_package%';
UPDATE draft_slots SET resource_name = 'object/tangible/component/droid/shared_socket_bank.iff' WHERE id = 5030 AND component_name = 'general_droid_module_package';

UPDATE draft_slots SET resource_name = 'object/tangible/component/droid/shared_sensor_package_droid.iff' WHERE id = 4794 AND component_name = 'sensor_suite';

-- The plain parts do for the repair kits, the advanced ones are made from them for the client.
UPDATE draft_slots SET resource_name = 'object/tangible/component/droid/repair/shared_capacitor_low_discharge.iff'
  WHERE component_name = 'capacitor_discharge_unit' AND resource_name = 'object/tangible/component/droid/repair/shared_capacitor_high_discharge.iff';

-- the trap module, and names that belong to other parts
INSERT IGNORE INTO item_types (id, object_string, stf_name, stf_file, stf_detail_name, stf_detail_file, bazaar_category, equipSlots, equipRestrictions, complete, b_isSitable, container)
  SELECT 7300, 'object/tangible/component/droid/shared_trap_module.iff', 'trap_module', stf_file, 'trap_module', stf_detail_file, bazaar_category, equipSlots, equipRestrictions, complete, b_isSitable, container
  FROM item_types WHERE id = 1461;
INSERT INTO item_family_attribute_defaults (family_id, item_type_id, attribute_id, attribute_value, attribute_value_max, attribute_order, attribute_type)
  SELECT family_id, 7300, attribute_id, IF(attribute_id = (SELECT id FROM attributes WHERE name = 'original_name'), '@craft_droid_ingredients_n:trap_module', attribute_value), attribute_value_max, attribute_order, attribute_type
  FROM item_family_attribute_defaults d WHERE d.family_id = 13 AND d.item_type_id = 1461
    AND NOT EXISTS (SELECT 1 FROM item_family_attribute_defaults o WHERE o.item_type_id = 7300);
UPDATE draft_schematic_item_link SET item_family = 13, item_type = 7300
  WHERE schematic_id = (SELECT crc FROM schem_crc WHERE object_string = 'object/draft_schematic/droid/component/trap_module.iff');

UPDATE item_types SET stf_name = CONCAT('item_storage_module_', id - 1461), stf_detail_name = CONCAT('item_storage_module_', id - 1461) WHERE id BETWEEN 1462 AND 1467;
UPDATE item_types SET stf_name = 'droid_motive_system', stf_detail_name = 'droid_motive_system' WHERE id = 1458;
UPDATE item_family_attribute_defaults SET attribute_value = CONCAT('@craft_droid_ingredients_n:', (SELECT stf_name FROM item_types WHERE id = item_type_id))
  WHERE (item_type_id BETWEEN 1462 AND 1467 OR item_type_id = 1458) AND attribute_id = (SELECT id FROM attributes WHERE name = 'original_name');

-- The colours the client's droids have (its palettes): of the body and, for some, of the trim (docs/DROIDS.md, "Colours").
DELETE FROM draft_schematic_customization WHERE batchId BETWEEN 834 AND 865 AND attribute LIKE 'private/index_color_%';
INSERT INTO draft_schematic_customization (attribute, cust_attribute, palette_size, default_value, batchId) VALUES
  ('private/index_color_1', 2, 63, 33, 836), ('private/index_color_1', 2, 63, 33, 837), ('private/index_color_1', 2, 63, 5, 843),
  ('private/index_color_1', 2, 63, 5, 844), ('private/index_color_1', 2, 63, 28, 846), ('private/index_color_1', 2, 63, 28, 847),
  ('private/index_color_1', 2, 63, 5, 848), ('private/index_color_2', 1, 63, 5, 848), ('private/index_color_1', 2, 63, 5, 849),
  ('private/index_color_2', 1, 63, 5, 849), ('private/index_color_1', 2, 63, 5, 850), ('private/index_color_2', 1, 63, 22, 850),
  ('private/index_color_1', 2, 63, 5, 851), ('private/index_color_2', 1, 63, 22, 851), ('private/index_color_1', 2, 63, 1, 852),
  ('private/index_color_1', 2, 63, 1, 853), ('private/index_color_1', 2, 63, 0, 854), ('private/index_color_2', 1, 63, 22, 854),
  ('private/index_color_1', 2, 63, 0, 855), ('private/index_color_2', 1, 63, 22, 855), ('private/index_color_1', 2, 63, 0, 856),
  ('private/index_color_2', 1, 63, 22, 856), ('private/index_color_1', 2, 63, 0, 857), ('private/index_color_2', 1, 63, 22, 857),
  ('private/index_color_1', 2, 63, 0, 858), ('private/index_color_2', 1, 63, 22, 858), ('private/index_color_1', 2, 63, 0, 859),
  ('private/index_color_2', 1, 63, 22, 859), ('private/index_color_1', 2, 63, 0, 860), ('private/index_color_2', 1, 63, 22, 860),
  ('private/index_color_1', 2, 63, 0, 861), ('private/index_color_2', 1, 63, 22, 861), ('private/index_color_1', 2, 63, 0, 862),
  ('private/index_color_2', 1, 63, 0, 862), ('private/index_color_1', 2, 63, 0, 863), ('private/index_color_2', 1, 63, 0, 863),
  ('private/index_color_1', 2, 63, 1, 864), ('private/index_color_1', 2, 63, 1, 865);
