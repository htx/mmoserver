-- Lightsabers (docs/JEDI.md), written by tools/reference/sabers_sql.py: edit that, not this. Room for crystals in them, the crystals and who has
-- them, what a saber lacked among its attributes, and the special moves. src/ZoneServer/Lightsaber.cpp and data/script/jedi/sabers.cs do the rest.
--
-- Needs migrations 367 and 369. Safe to run twice; without it lightsabers have no crystals and nobody can use them.
USE swganh;

-- How many crystals: one in the training saber, two in the first generation and one more in each after it (the client's
-- object/tangible/inventory/lightsaber_inventory_*).
UPDATE item_types SET container = 1 WHERE object_string LIKE 'object/weapon/melee/%/crafted\_saber/shared\_sword\_lightsaber\_training.iff';
UPDATE item_types SET container = 1 + CAST(SUBSTRING(object_string, LOCATE('gen', object_string, 40) + 3, 1) AS UNSIGNED)
 WHERE object_string LIKE 'object/weapon/melee/%/crafted\_saber/%gen_.iff' AND object_string NOT LIKE '%gen5.iff';

INSERT IGNORE INTO attributes (name, internal, attribute_internal_description) VALUES
  ('saber_owner_id', 1, 'A lightsaber: the character who has made it'),
  ('saber_crystals', 1, 'A lightsaber: how much of its values comes from the crystals in it'),
  ('blade_color', 1, 'A lightsaber: which of the client''s colours its blade has'),
  ('skill_required', 1, 'To wear it: the name of a skill');

-- What all of them say. The training saber had next to nothing.
CREATE TEMPORARY TABLE saber_kinds (type INT UNSIGNED NOT NULL PRIMARY KEY, name VARCHAR(60) NOT NULL) DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;
INSERT INTO saber_kinds SELECT id, CONCAT('@', stf_file, ':', stf_name) FROM item_types WHERE object_string LIKE 'object/weapon/melee/%/crafted\_saber/%' AND container > 0;
CREATE TEMPORARY TABLE saber_lines (attribute VARCHAR(60) NOT NULL, value VARCHAR(60) NOT NULL, place INT UNSIGNED NOT NULL, kind INT UNSIGNED NOT NULL) DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;
INSERT INTO saber_lines VALUES
  ('weapon_cert_status', '', 2, 0), ('condition', '###/###', 3, 0), ('crafter', '', 5, 1), ('serial_number', '', 6, 1), ('wpn_armor_pierce_rating', '-', 7, 0), ('wpn_attack_speed', '', 8, 0),
  ('cat_wpn_damage.wpn_damage_type', 'Lightsaber', 9, 0), ('cat_wpn_damage.wpn_damage_min', '', 10, 0), ('cat_wpn_damage.wpn_damage_max', '', 11, 0), ('cat_wpn_damage.wpn_wound_chance', '', 12, 0),
  ('cat_wpn_rangemods.wpn_range_zero', '5', 13, 0), ('cat_wpn_rangemods.wpn_range_mid', '5', 14, 0), ('cat_wpn_rangemods.wpn_range_max', '5', 15, 0),
  ('cat_wpn_attack_cost.wpn_attack_cost_health', '', 16, 0), ('cat_wpn_attack_cost.wpn_attack_cost_action', '', 17, 0), ('cat_wpn_attack_cost.wpn_attack_cost_mind', '', 18, 0),
  ('forcecost', '', 19, 0), ('combat_range_mid', '3', 0, 0), ('combat_range_max', '5', 0, 0);
INSERT INTO item_family_attribute_defaults (family_id, item_type_id, attribute_id, attribute_value, attribute_value_max, attribute_order, attribute_type)
  SELECT 10, k.type, a.id, l.value, '', l.place, l.kind FROM saber_kinds k INNER JOIN saber_lines l INNER JOIN attributes a ON (a.name = l.attribute) WHERE k.type > 0
  ON DUPLICATE KEY UPDATE attribute_value = VALUES(attribute_value), attribute_order = VALUES(attribute_order), attribute_type = VALUES(attribute_type);
UPDATE item_family_attribute_defaults f INNER JOIN saber_kinds k ON (k.type = f.item_type_id) INNER JOIN attributes a ON (a.id = f.attribute_id AND a.name = 'original_name') SET f.attribute_value = k.name;
DROP TEMPORARY TABLE saber_kinds, saber_lines;

-- The toolkit can be made; those of the Village's best crafters are real ones now.
UPDATE draft_schematics SET craftEnabled = 1 WHERE object_string IN ('object/draft_schematic/item/item_jedi_tool.iff', 'object/draft_schematic/weapon/lightsaber/lightsaber_training.iff');

CREATE TEMPORARY TABLE old_tools (id BIGINT UNSIGNED NOT NULL PRIMARY KEY);
INSERT INTO old_tools SELECT id FROM items WHERE item_type = 9360;
UPDATE items i INNER JOIN old_tools o ON (o.id = i.id) SET i.item_family = 3, i.item_type = 16;
INSERT INTO item_attributes (item_id, attribute_id, value, `order`) SELECT o.id, f.attribute_id, f.attribute_value, f.attribute_order FROM old_tools o INNER JOIN item_family_attribute_defaults f ON (f.item_type_id = 16)
   WHERE NOT EXISTS (SELECT 1 FROM item_attributes h WHERE h.item_id = o.id AND h.attribute_id = f.attribute_id);
DROP TEMPORARY TABLE old_tools;

-- The robe of a padawan: "+10 regen bonus from Jedi Robes" (players' guide, January 2005), and only for a padawan. It doesn't decay (guide of
-- December 2004).
INSERT IGNORE INTO item_family_attribute_defaults (family_id, item_type_id, attribute_id, attribute_value, attribute_value_max, attribute_order, attribute_type)
  SELECT 7, t.id, a.id, CASE a.name WHEN 'skill_required' THEN 'force_title_jedi_rank_02' WHEN 'no_wear' THEN '1' ELSE '10' END, '', 7, 0 FROM item_types t INNER JOIN attributes a ON (a.name IN ('skill_required', 'jedi_robe_regen', 'no_wear'))
   WHERE t.object_string = 'object/tangible/wearables/robe/shared_robe_jedi_padawan.iff';

-- the crystals: twelve colours, seven qualities, and the same of the krayt dragons'
INSERT IGNORE INTO item_types (id, object_string, stf_name, stf_file, stf_detail_name, stf_detail_file, bazaar_category, equipSlots, equipRestrictions, complete, b_isSitable, container) VALUES
  (9601, 'object/tangible/component/weapon/lightsaber/shared_lightsaber_module_force_crystal.iff', 'force_crystal', 'craft_weapon_ingredients_n', 'force_crystal', 'craft_weapon_ingredients_d', 8205, '0', 0, 'No', 0, 0),
  (9602, 'object/tangible/component/weapon/lightsaber/shared_lightsaber_module_force_crystal.iff', 'force_crystal', 'craft_weapon_ingredients_n', 'force_crystal', 'craft_weapon_ingredients_d', 8205, '0', 0, 'No', 0, 0),
  (9603, 'object/tangible/component/weapon/lightsaber/shared_lightsaber_module_force_crystal.iff', 'force_crystal', 'craft_weapon_ingredients_n', 'force_crystal', 'craft_weapon_ingredients_d', 8205, '0', 0, 'No', 0, 0),
  (9604, 'object/tangible/component/weapon/lightsaber/shared_lightsaber_module_force_crystal.iff', 'force_crystal', 'craft_weapon_ingredients_n', 'force_crystal', 'craft_weapon_ingredients_d', 8205, '0', 0, 'No', 0, 0),
  (9605, 'object/tangible/component/weapon/lightsaber/shared_lightsaber_module_force_crystal.iff', 'force_crystal', 'craft_weapon_ingredients_n', 'force_crystal', 'craft_weapon_ingredients_d', 8205, '0', 0, 'No', 0, 0),
  (9606, 'object/tangible/component/weapon/lightsaber/shared_lightsaber_module_force_crystal.iff', 'force_crystal', 'craft_weapon_ingredients_n', 'force_crystal', 'craft_weapon_ingredients_d', 8205, '0', 0, 'No', 0, 0),
  (9607, 'object/tangible/component/weapon/lightsaber/shared_lightsaber_module_force_crystal.iff', 'force_crystal', 'craft_weapon_ingredients_n', 'force_crystal', 'craft_weapon_ingredients_d', 8205, '0', 0, 'No', 0, 0),
  (9608, 'object/tangible/component/weapon/lightsaber/shared_lightsaber_module_force_crystal.iff', 'force_crystal', 'craft_weapon_ingredients_n', 'force_crystal', 'craft_weapon_ingredients_d', 8205, '0', 0, 'No', 0, 0),
  (9609, 'object/tangible/component/weapon/lightsaber/shared_lightsaber_module_force_crystal.iff', 'force_crystal', 'craft_weapon_ingredients_n', 'force_crystal', 'craft_weapon_ingredients_d', 8205, '0', 0, 'No', 0, 0),
  (9610, 'object/tangible/component/weapon/lightsaber/shared_lightsaber_module_force_crystal.iff', 'force_crystal', 'craft_weapon_ingredients_n', 'force_crystal', 'craft_weapon_ingredients_d', 8205, '0', 0, 'No', 0, 0),
  (9611, 'object/tangible/component/weapon/lightsaber/shared_lightsaber_module_force_crystal.iff', 'force_crystal', 'craft_weapon_ingredients_n', 'force_crystal', 'craft_weapon_ingredients_d', 8205, '0', 0, 'No', 0, 0),
  (9612, 'object/tangible/component/weapon/lightsaber/shared_lightsaber_module_force_crystal.iff', 'force_crystal', 'craft_weapon_ingredients_n', 'force_crystal', 'craft_weapon_ingredients_d', 8205, '0', 0, 'No', 0, 0),
  (9613, 'object/tangible/component/weapon/lightsaber/shared_lightsaber_module_force_crystal.iff', 'force_crystal', 'craft_weapon_ingredients_n', 'force_crystal', 'craft_weapon_ingredients_d', 8205, '0', 0, 'No', 0, 0),
  (9614, 'object/tangible/component/weapon/lightsaber/shared_lightsaber_module_force_crystal.iff', 'force_crystal', 'craft_weapon_ingredients_n', 'force_crystal', 'craft_weapon_ingredients_d', 8205, '0', 0, 'No', 0, 0),
  (9615, 'object/tangible/component/weapon/lightsaber/shared_lightsaber_module_force_crystal.iff', 'force_crystal', 'craft_weapon_ingredients_n', 'force_crystal', 'craft_weapon_ingredients_d', 8205, '0', 0, 'No', 0, 0),
  (9616, 'object/tangible/component/weapon/lightsaber/shared_lightsaber_module_force_crystal.iff', 'force_crystal', 'craft_weapon_ingredients_n', 'force_crystal', 'craft_weapon_ingredients_d', 8205, '0', 0, 'No', 0, 0),
  (9617, 'object/tangible/component/weapon/lightsaber/shared_lightsaber_module_force_crystal.iff', 'force_crystal', 'craft_weapon_ingredients_n', 'force_crystal', 'craft_weapon_ingredients_d', 8205, '0', 0, 'No', 0, 0),
  (9618, 'object/tangible/component/weapon/lightsaber/shared_lightsaber_module_force_crystal.iff', 'force_crystal', 'craft_weapon_ingredients_n', 'force_crystal', 'craft_weapon_ingredients_d', 8205, '0', 0, 'No', 0, 0),
  (9619, 'object/tangible/component/weapon/lightsaber/shared_lightsaber_module_force_crystal.iff', 'force_crystal', 'craft_weapon_ingredients_n', 'force_crystal', 'craft_weapon_ingredients_d', 8205, '0', 0, 'No', 0, 0),
  (9620, 'object/tangible/component/weapon/lightsaber/shared_lightsaber_module_krayt_dragon_pearl.iff', 'krayt_dragon_pearl', 'craft_weapon_ingredients_n', 'krayt_dragon_pearl', 'craft_weapon_ingredients_d', 8205, '0', 0, 'No', 0, 0),
  (9621, 'object/tangible/component/weapon/lightsaber/shared_lightsaber_module_krayt_dragon_pearl.iff', 'krayt_dragon_pearl', 'craft_weapon_ingredients_n', 'krayt_dragon_pearl', 'craft_weapon_ingredients_d', 8205, '0', 0, 'No', 0, 0),
  (9622, 'object/tangible/component/weapon/lightsaber/shared_lightsaber_module_krayt_dragon_pearl.iff', 'krayt_dragon_pearl', 'craft_weapon_ingredients_n', 'krayt_dragon_pearl', 'craft_weapon_ingredients_d', 8205, '0', 0, 'No', 0, 0),
  (9623, 'object/tangible/component/weapon/lightsaber/shared_lightsaber_module_krayt_dragon_pearl.iff', 'krayt_dragon_pearl', 'craft_weapon_ingredients_n', 'krayt_dragon_pearl', 'craft_weapon_ingredients_d', 8205, '0', 0, 'No', 0, 0),
  (9624, 'object/tangible/component/weapon/lightsaber/shared_lightsaber_module_krayt_dragon_pearl.iff', 'krayt_dragon_pearl', 'craft_weapon_ingredients_n', 'krayt_dragon_pearl', 'craft_weapon_ingredients_d', 8205, '0', 0, 'No', 0, 0),
  (9625, 'object/tangible/component/weapon/lightsaber/shared_lightsaber_module_krayt_dragon_pearl.iff', 'krayt_dragon_pearl', 'craft_weapon_ingredients_n', 'krayt_dragon_pearl', 'craft_weapon_ingredients_d', 8205, '0', 0, 'No', 0, 0),
  (9626, 'object/tangible/component/weapon/lightsaber/shared_lightsaber_module_krayt_dragon_pearl.iff', 'krayt_dragon_pearl', 'craft_weapon_ingredients_n', 'krayt_dragon_pearl', 'craft_weapon_ingredients_d', 8205, '0', 0, 'No', 0, 0);

INSERT IGNORE INTO item_family_attribute_defaults (item_type_id, attribute_id, family_id, attribute_value, attribute_value_max, attribute_order, attribute_type)
  SELECT v.id, a.id, 9, v.value, '', CASE a.name WHEN 'original_name' THEN 1 WHEN 'condition' THEN 2 WHEN 'volume' THEN 3 ELSE 6 END, IF(a.name = 'original_name', 2, 0) FROM (
    SELECT 9601 AS id, 'volume' AS name, '1' AS value
    UNION ALL SELECT 9601, 'original_name', '@craft_weapon_ingredients_n:force_crystal'
    UNION ALL SELECT 9601, 'condition', '1000/1000'
    UNION ALL SELECT 9601, 'color', '@jedi_spam:saber_color_0'
    UNION ALL SELECT 9601, 'crystal_owner', '@jedi_spam:crystal_untuned'
    UNION ALL SELECT 9601, 'crystal_owner_id', '0'
    UNION ALL SELECT 9602, 'volume', '1'
    UNION ALL SELECT 9602, 'original_name', '@craft_weapon_ingredients_n:force_crystal'
    UNION ALL SELECT 9602, 'condition', '1000/1000'
    UNION ALL SELECT 9602, 'color', '@jedi_spam:saber_color_1'
    UNION ALL SELECT 9602, 'crystal_owner', '@jedi_spam:crystal_untuned'
    UNION ALL SELECT 9602, 'crystal_owner_id', '0'
    UNION ALL SELECT 9603, 'volume', '1'
    UNION ALL SELECT 9603, 'original_name', '@craft_weapon_ingredients_n:force_crystal'
    UNION ALL SELECT 9603, 'condition', '1000/1000'
    UNION ALL SELECT 9603, 'color', '@jedi_spam:saber_color_2'
    UNION ALL SELECT 9603, 'crystal_owner', '@jedi_spam:crystal_untuned'
    UNION ALL SELECT 9603, 'crystal_owner_id', '0'
    UNION ALL SELECT 9604, 'volume', '1'
    UNION ALL SELECT 9604, 'original_name', '@craft_weapon_ingredients_n:force_crystal'
    UNION ALL SELECT 9604, 'condition', '1000/1000'
    UNION ALL SELECT 9604, 'color', '@jedi_spam:saber_color_3'
    UNION ALL SELECT 9604, 'crystal_owner', '@jedi_spam:crystal_untuned'
    UNION ALL SELECT 9604, 'crystal_owner_id', '0'
    UNION ALL SELECT 9605, 'volume', '1'
    UNION ALL SELECT 9605, 'original_name', '@craft_weapon_ingredients_n:force_crystal'
    UNION ALL SELECT 9605, 'condition', '1000/1000'
    UNION ALL SELECT 9605, 'color', '@jedi_spam:saber_color_4'
    UNION ALL SELECT 9605, 'crystal_owner', '@jedi_spam:crystal_untuned'
    UNION ALL SELECT 9605, 'crystal_owner_id', '0'
    UNION ALL SELECT 9606, 'volume', '1'
    UNION ALL SELECT 9606, 'original_name', '@craft_weapon_ingredients_n:force_crystal'
    UNION ALL SELECT 9606, 'condition', '1000/1000'
    UNION ALL SELECT 9606, 'color', '@jedi_spam:saber_color_5'
    UNION ALL SELECT 9606, 'crystal_owner', '@jedi_spam:crystal_untuned'
    UNION ALL SELECT 9606, 'crystal_owner_id', '0'
    UNION ALL SELECT 9607, 'volume', '1'
    UNION ALL SELECT 9607, 'original_name', '@craft_weapon_ingredients_n:force_crystal'
    UNION ALL SELECT 9607, 'condition', '1000/1000'
    UNION ALL SELECT 9607, 'color', '@jedi_spam:saber_color_6'
    UNION ALL SELECT 9607, 'crystal_owner', '@jedi_spam:crystal_untuned'
    UNION ALL SELECT 9607, 'crystal_owner_id', '0'
    UNION ALL SELECT 9608, 'volume', '1'
    UNION ALL SELECT 9608, 'original_name', '@craft_weapon_ingredients_n:force_crystal'
    UNION ALL SELECT 9608, 'condition', '1000/1000'
    UNION ALL SELECT 9608, 'color', '@jedi_spam:saber_color_7'
    UNION ALL SELECT 9608, 'crystal_owner', '@jedi_spam:crystal_untuned'
    UNION ALL SELECT 9608, 'crystal_owner_id', '0'
    UNION ALL SELECT 9609, 'volume', '1'
    UNION ALL SELECT 9609, 'original_name', '@craft_weapon_ingredients_n:force_crystal'
    UNION ALL SELECT 9609, 'condition', '1000/1000'
    UNION ALL SELECT 9609, 'color', '@jedi_spam:saber_color_8'
    UNION ALL SELECT 9609, 'crystal_owner', '@jedi_spam:crystal_untuned'
    UNION ALL SELECT 9609, 'crystal_owner_id', '0'
    UNION ALL SELECT 9610, 'volume', '1'
    UNION ALL SELECT 9610, 'original_name', '@craft_weapon_ingredients_n:force_crystal'
    UNION ALL SELECT 9610, 'condition', '1000/1000'
    UNION ALL SELECT 9610, 'color', '@jedi_spam:saber_color_9'
    UNION ALL SELECT 9610, 'crystal_owner', '@jedi_spam:crystal_untuned'
    UNION ALL SELECT 9610, 'crystal_owner_id', '0'
    UNION ALL SELECT 9611, 'volume', '1'
    UNION ALL SELECT 9611, 'original_name', '@craft_weapon_ingredients_n:force_crystal'
    UNION ALL SELECT 9611, 'condition', '1000/1000'
    UNION ALL SELECT 9611, 'color', '@jedi_spam:saber_color_10'
    UNION ALL SELECT 9611, 'crystal_owner', '@jedi_spam:crystal_untuned'
    UNION ALL SELECT 9611, 'crystal_owner_id', '0'
    UNION ALL SELECT 9612, 'volume', '1'
    UNION ALL SELECT 9612, 'original_name', '@craft_weapon_ingredients_n:force_crystal'
    UNION ALL SELECT 9612, 'condition', '1000/1000'
    UNION ALL SELECT 9612, 'color', '@jedi_spam:saber_color_11'
    UNION ALL SELECT 9612, 'crystal_owner', '@jedi_spam:crystal_untuned'
    UNION ALL SELECT 9612, 'crystal_owner_id', '0'
    UNION ALL SELECT 9613, 'volume', '1'
    UNION ALL SELECT 9613, 'original_name', '@craft_weapon_ingredients_n:force_crystal'
    UNION ALL SELECT 9613, 'condition', '1000/1000'
    UNION ALL SELECT 9613, 'crystal_quality', '@jedi_spam:crystal_quality_0'
    UNION ALL SELECT 9613, 'crystal_owner', '@jedi_spam:crystal_untuned'
    UNION ALL SELECT 9613, 'crystal_owner_id', '0'
    UNION ALL SELECT 9614, 'volume', '1'
    UNION ALL SELECT 9614, 'original_name', '@craft_weapon_ingredients_n:force_crystal'
    UNION ALL SELECT 9614, 'condition', '1000/1000'
    UNION ALL SELECT 9614, 'crystal_quality', '@jedi_spam:crystal_quality_1'
    UNION ALL SELECT 9614, 'crystal_owner', '@jedi_spam:crystal_untuned'
    UNION ALL SELECT 9614, 'crystal_owner_id', '0'
    UNION ALL SELECT 9615, 'volume', '1'
    UNION ALL SELECT 9615, 'original_name', '@craft_weapon_ingredients_n:force_crystal'
    UNION ALL SELECT 9615, 'condition', '1000/1000'
    UNION ALL SELECT 9615, 'crystal_quality', '@jedi_spam:crystal_quality_2'
    UNION ALL SELECT 9615, 'crystal_owner', '@jedi_spam:crystal_untuned'
    UNION ALL SELECT 9615, 'crystal_owner_id', '0'
    UNION ALL SELECT 9616, 'volume', '1'
    UNION ALL SELECT 9616, 'original_name', '@craft_weapon_ingredients_n:force_crystal'
    UNION ALL SELECT 9616, 'condition', '1000/1000'
    UNION ALL SELECT 9616, 'crystal_quality', '@jedi_spam:crystal_quality_3'
    UNION ALL SELECT 9616, 'crystal_owner', '@jedi_spam:crystal_untuned'
    UNION ALL SELECT 9616, 'crystal_owner_id', '0'
    UNION ALL SELECT 9617, 'volume', '1'
    UNION ALL SELECT 9617, 'original_name', '@craft_weapon_ingredients_n:force_crystal'
    UNION ALL SELECT 9617, 'condition', '1000/1000'
    UNION ALL SELECT 9617, 'crystal_quality', '@jedi_spam:crystal_quality_4'
    UNION ALL SELECT 9617, 'crystal_owner', '@jedi_spam:crystal_untuned'
    UNION ALL SELECT 9617, 'crystal_owner_id', '0'
    UNION ALL SELECT 9618, 'volume', '1'
    UNION ALL SELECT 9618, 'original_name', '@craft_weapon_ingredients_n:force_crystal'
    UNION ALL SELECT 9618, 'condition', '1000/1000'
    UNION ALL SELECT 9618, 'crystal_quality', '@jedi_spam:crystal_quality_5'
    UNION ALL SELECT 9618, 'crystal_owner', '@jedi_spam:crystal_untuned'
    UNION ALL SELECT 9618, 'crystal_owner_id', '0'
    UNION ALL SELECT 9619, 'volume', '1'
    UNION ALL SELECT 9619, 'original_name', '@craft_weapon_ingredients_n:force_crystal'
    UNION ALL SELECT 9619, 'condition', '1000/1000'
    UNION ALL SELECT 9619, 'crystal_quality', '@jedi_spam:crystal_quality_6'
    UNION ALL SELECT 9619, 'crystal_owner', '@jedi_spam:crystal_untuned'
    UNION ALL SELECT 9619, 'crystal_owner_id', '0'
    UNION ALL SELECT 9620, 'volume', '1'
    UNION ALL SELECT 9620, 'original_name', '@craft_weapon_ingredients_n:krayt_dragon_pearl'
    UNION ALL SELECT 9620, 'condition', '1000/1000'
    UNION ALL SELECT 9620, 'crystal_quality', '@jedi_spam:crystal_quality_0'
    UNION ALL SELECT 9620, 'crystal_owner', '@jedi_spam:crystal_untuned'
    UNION ALL SELECT 9620, 'crystal_owner_id', '0'
    UNION ALL SELECT 9621, 'volume', '1'
    UNION ALL SELECT 9621, 'original_name', '@craft_weapon_ingredients_n:krayt_dragon_pearl'
    UNION ALL SELECT 9621, 'condition', '1000/1000'
    UNION ALL SELECT 9621, 'crystal_quality', '@jedi_spam:crystal_quality_1'
    UNION ALL SELECT 9621, 'crystal_owner', '@jedi_spam:crystal_untuned'
    UNION ALL SELECT 9621, 'crystal_owner_id', '0'
    UNION ALL SELECT 9622, 'volume', '1'
    UNION ALL SELECT 9622, 'original_name', '@craft_weapon_ingredients_n:krayt_dragon_pearl'
    UNION ALL SELECT 9622, 'condition', '1000/1000'
    UNION ALL SELECT 9622, 'crystal_quality', '@jedi_spam:crystal_quality_2'
    UNION ALL SELECT 9622, 'crystal_owner', '@jedi_spam:crystal_untuned'
    UNION ALL SELECT 9622, 'crystal_owner_id', '0'
    UNION ALL SELECT 9623, 'volume', '1'
    UNION ALL SELECT 9623, 'original_name', '@craft_weapon_ingredients_n:krayt_dragon_pearl'
    UNION ALL SELECT 9623, 'condition', '1000/1000'
    UNION ALL SELECT 9623, 'crystal_quality', '@jedi_spam:crystal_quality_3'
    UNION ALL SELECT 9623, 'crystal_owner', '@jedi_spam:crystal_untuned'
    UNION ALL SELECT 9623, 'crystal_owner_id', '0'
    UNION ALL SELECT 9624, 'volume', '1'
    UNION ALL SELECT 9624, 'original_name', '@craft_weapon_ingredients_n:krayt_dragon_pearl'
    UNION ALL SELECT 9624, 'condition', '1000/1000'
    UNION ALL SELECT 9624, 'crystal_quality', '@jedi_spam:crystal_quality_4'
    UNION ALL SELECT 9624, 'crystal_owner', '@jedi_spam:crystal_untuned'
    UNION ALL SELECT 9624, 'crystal_owner_id', '0'
    UNION ALL SELECT 9625, 'volume', '1'
    UNION ALL SELECT 9625, 'original_name', '@craft_weapon_ingredients_n:krayt_dragon_pearl'
    UNION ALL SELECT 9625, 'condition', '1000/1000'
    UNION ALL SELECT 9625, 'crystal_quality', '@jedi_spam:crystal_quality_5'
    UNION ALL SELECT 9625, 'crystal_owner', '@jedi_spam:crystal_untuned'
    UNION ALL SELECT 9625, 'crystal_owner_id', '0'
    UNION ALL SELECT 9626, 'volume', '1'
    UNION ALL SELECT 9626, 'original_name', '@craft_weapon_ingredients_n:krayt_dragon_pearl'
    UNION ALL SELECT 9626, 'condition', '1000/1000'
    UNION ALL SELECT 9626, 'crystal_quality', '@jedi_spam:crystal_quality_6'
    UNION ALL SELECT 9626, 'crystal_owner', '@jedi_spam:crystal_untuned'
    UNION ALL SELECT 9626, 'crystal_owner_id', '0'
  ) v INNER JOIN attributes a ON (a.name = v.name);

INSERT IGNORE INTO loot_pool_items (pool, item_type_id, item_family, weight) VALUES
  ('force_crystal', 9601, 9, 6),
  ('force_crystal', 9602, 9, 6),
  ('force_crystal', 9603, 9, 6),
  ('force_crystal', 9604, 9, 6),
  ('force_crystal', 9605, 9, 6),
  ('force_crystal', 9606, 9, 6),
  ('force_crystal', 9607, 9, 6),
  ('force_crystal', 9608, 9, 6),
  ('force_crystal', 9609, 9, 6),
  ('force_crystal', 9610, 9, 6),
  ('force_crystal', 9611, 9, 6),
  ('force_crystal', 9612, 9, 6),
  ('force_crystal', 9613, 9, 30),
  ('force_crystal', 9614, 9, 22),
  ('force_crystal', 9615, 9, 14),
  ('force_crystal', 9616, 9, 8),
  ('force_crystal', 9617, 9, 4),
  ('force_crystal', 9618, 9, 2),
  ('force_crystal', 9619, 9, 1),
  ('krayt_pearl', 9620, 9, 30),
  ('krayt_pearl', 9621, 9, 22),
  ('krayt_pearl', 9622, 9, 14),
  ('krayt_pearl', 9623, 9, 8),
  ('krayt_pearl', 9624, 9, 4),
  ('krayt_pearl', 9625, 9, 2),
  ('krayt_pearl', 9626, 9, 1);

INSERT IGNORE INTO loot_rules (id, pool, npc_match, chance_first, chance_more, max_items, exceptional, legendary, mods, social_group, level_from, level_to, source) VALUES
  (3701, 'force_crystal', '%tusken%', 0.03, 0, 1, NULL, NULL, 0, '', 0, 65535, 'who: players'' guide, January 2005; how often: our own choice'),
  (3702, 'force_crystal', 'nightsister%', 0.03, 0, 1, NULL, NULL, 0, '', 0, 65535, 'who: players'' guide, January 2005; how often: our own choice'),
  (3703, 'force_crystal', '%singing_mountain%', 0.03, 0, 1, NULL, NULL, 0, '', 0, 65535, 'who: players'' guide, January 2005; how often: our own choice'),
  (3704, 'force_crystal', '%korga%', 0.03, 0, 1, NULL, NULL, 0, '', 0, 65535, 'who: players'' guide, January 2005; how often: our own choice'),
  (3705, 'force_crystal', 'janta%', 0.03, 0, 1, NULL, NULL, 0, '', 0, 65535, 'who: players'' guide, January 2005; how often: our own choice'),
  (3706, 'force_crystal', 'kunga%', 0.03, 0, 1, NULL, NULL, 0, '', 0, 65535, 'who: players'' guide, January 2005; how often: our own choice'),
  (3707, 'force_crystal', '%ewok%', 0.03, 0, 1, NULL, NULL, 0, '', 0, 65535, 'who: players'' guide, January 2005; how often: our own choice'),
  (3708, 'force_crystal', 'force_sensitive%', 0.03, 0, 1, NULL, NULL, 0, '', 0, 65535, 'who: players'' guide, January 2005; how often: our own choice'),
  (3709, 'force_crystal', '%force_mystic', 0.03, 0, 1, NULL, NULL, 0, '', 0, 65535, 'who: players'' guide, January 2005; how often: our own choice'),
  (3710, 'force_crystal', 'force_trained%', 0.03, 0, 1, NULL, NULL, 0, '', 0, 65535, 'who: players'' guide, January 2005; how often: our own choice'),
  (3711, 'force_crystal', '%force_drifter', 0.03, 0, 1, NULL, NULL, 0, '', 0, 65535, 'who: players'' guide, January 2005; how often: our own choice'),
  (3712, 'force_crystal', '%force_crystal_hunter', 0.03, 0, 1, NULL, NULL, 0, '', 0, 65535, 'who: players'' guide, January 2005; how often: our own choice'),
  (3713, 'force_crystal', '%dark_jedi%', 0.03, 0, 1, NULL, NULL, 0, '', 0, 65535, 'who: players'' guide, January 2005; how often: our own choice'),
  (3714, 'force_crystal', 'mokk%', 0.03, 0, 1, NULL, NULL, 0, '', 0, 65535, 'who: players'' guide, January 2005; how often: our own choice'),
  (3715, 'force_crystal', '%marauder%', 0.03, 0, 1, NULL, NULL, 0, '', 0, 65535, 'who: players'' guide, January 2005; how often: our own choice'),
  (3716, 'force_crystal', '%jinda%', 0.03, 0, 1, NULL, NULL, 0, '', 0, 65535, 'who: players'' guide, January 2005; how often: our own choice'),
  (3717, 'force_crystal', 'hutt_expedition_force_%', 0.15, 0, 1, NULL, NULL, 0, '', 0, 65535, 'who: players'' guide, January 2005; how often: our own choice'),
  (3718, 'force_crystal', 'lost_aqualish_%', 0.15, 0, 1, NULL, NULL, 0, '', 0, 65535, 'who: players'' guide, January 2005; how often: our own choice'),
  (3719, 'force_crystal', '%lord_nyax%', 0.15, 0, 1, NULL, NULL, 0, '', 0, 65535, 'who: players'' guide, January 2005; how often: our own choice'),
  (3720, 'force_crystal', 'marooned_pirate_%', 0.15, 0, 1, NULL, NULL, 0, '', 0, 65535, 'who: players'' guide, January 2005; how often: our own choice'),
  (3721, 'force_crystal', '%weequay%captain%', 0.15, 0, 1, NULL, NULL, 0, '', 0, 65535, 'who: players'' guide, January 2005; how often: our own choice'),
  (3722, 'force_crystal', 'alkhara_champion', 0.15, 0, 1, NULL, NULL, 0, '', 0, 65535, 'who: players'' guide, January 2005; how often: our own choice'),
  (3723, 'force_crystal', 'binayre_swindler', 0.15, 0, 1, NULL, NULL, 0, '', 0, 65535, 'who: players'' guide, January 2005; how often: our own choice'),
  (3724, 'force_crystal', 'binayre_chief', 0.15, 0, 1, NULL, NULL, 0, '', 0, 65535, 'who: players'' guide, January 2005; how often: our own choice'),
  (3725, 'force_crystal', 'narmle_commander', 0.15, 0, 1, NULL, NULL, 0, '', 0, 65535, 'who: players'' guide, January 2005; how often: our own choice'),
  (3726, 'force_crystal', 'nym_surveyor%', 0.15, 0, 1, NULL, NULL, 0, '', 0, 65535, 'who: players'' guide, January 2005; how often: our own choice'),
  (3727, 'force_crystal', 'brigand_leader', 0.15, 0, 1, NULL, NULL, 0, '', 0, 65535, 'who: players'' guide, January 2005; how often: our own choice'),
  (3730, 'krayt_pearl', '%krayt%', 0.15, 0, 1, NULL, NULL, 0, 'krayt dragon', 0, 65535, 'client, craft_weapon_ingredients_d: a stone out of the dragon''s gizzard; how often: our own choice');

DROP FUNCTION IF EXISTS `sf_CrystalTune`;

DELIMITER $$

CREATE FUNCTION `sf_CrystalTune`(crystal BIGINT(20) UNSIGNED, who BIGINT(20) UNSIGNED, who_name VARCHAR(64) CHARSET utf8 COLLATE utf8_general_ci, vals TEXT CHARSET utf8 COLLATE utf8_general_ci) RETURNS tinyint(1) SQL SECURITY INVOKER
BEGIN

--
-- Tunes a crystal in somebody's inventory to him, with what it turns out to be: vals is "name value name value ...". 1: it is his now, 0: it
-- isn't there or is somebody's already, and nothing has changed.
--

  DECLARE rest TEXT CHARSET utf8 COLLATE utf8_general_ci DEFAULT TRIM(vals);
  DECLARE line VARCHAR(64) CHARSET utf8 COLLATE utf8_general_ci;
  DECLARE worth VARCHAR(64) CHARSET utf8 COLLATE utf8_general_ci;

  UPDATE item_attributes v INNER JOIN attributes a ON (a.id = v.attribute_id AND a.name = 'crystal_owner_id') INNER JOIN items i ON (i.id = v.item_id AND i.parent_id = who + 1)
     SET v.value = who WHERE v.item_id = crystal AND v.value IN ('', '0');
  IF ROW_COUNT() < 1 THEN
    RETURN 0;
  END IF;
  UPDATE item_attributes v INNER JOIN attributes a ON (a.id = v.attribute_id AND a.name = 'crystal_owner') SET v.value = who_name WHERE v.item_id = crystal;
  WHILE rest <> '' DO
    SET line = SUBSTRING_INDEX(rest, ' ', 1);
    SET worth = SUBSTRING_INDEX(SUBSTRING_INDEX(rest, ' ', 2), ' ', -1);
    SET rest = TRIM(SUBSTRING(rest, CHAR_LENGTH(line) + CHAR_LENGTH(worth) + 3));
    DELETE v FROM item_attributes v INNER JOIN attributes a ON (a.id = v.attribute_id AND a.name = line) WHERE v.item_id = crystal;
    INSERT INTO item_attributes (item_id, attribute_id, value, `order`) SELECT crystal, a.id, worth, 8 FROM attributes a WHERE a.name = line;
  END WHILE;

  RETURN 1;

END $$

DELIMITER ;

-- The special moves of the lightsabers.
ALTER TABLE command_table MODIFY forcecost_multiplier FLOAT NOT NULL DEFAULT 0;
UPDATE command_table SET damage_multiplier = 1, forcecost_multiplier = 1, hit_parts = 1, requiredWeaponGroup = 256, commandgroup = 1, health_hit_chance = 0, action_hit_chance = 0, mind_hit_chance = 0, posture_down_chance = 60, bleed_percent = 20, bleed_duration = 60, bleed_parts = 1, area_shape = 'single', area_length = 0, area_width = 0, maxrangetotarget = 0 WHERE commandname = 'saberSlash1';
UPDATE command_table SET damage_multiplier = 2.5, forcecost_multiplier = 2, hit_parts = 1, requiredWeaponGroup = 256, commandgroup = 1, health_hit_chance = 0, action_hit_chance = 0, mind_hit_chance = 0, posture_down_chance = 60, bleed_percent = 20, bleed_duration = 60, bleed_parts = 1, area_shape = 'single', area_length = 0, area_width = 0, maxrangetotarget = 0 WHERE commandname = 'saberSlash2';
UPDATE command_table SET damage_multiplier = 1.5, forcecost_multiplier = 1.5, hit_parts = 1, requiredWeaponGroup = 256, commandgroup = 1, health_hit_chance = 0, action_hit_chance = 0, mind_hit_chance = 0, area_shape = 'single', area_length = 32, area_width = 0, maxrangetotarget = 32 WHERE commandname = 'saberThrow1';
UPDATE command_table SET damage_multiplier = 2, forcecost_multiplier = 2.5, hit_parts = 1, requiredWeaponGroup = 256, commandgroup = 1, health_hit_chance = 0, action_hit_chance = 0, mind_hit_chance = 0, knockdown_chance = 60, area_shape = 'single', area_length = 32, area_width = 0, maxrangetotarget = 32 WHERE commandname = 'saberThrow2';
UPDATE command_table SET damage_multiplier = 2, forcecost_multiplier = 3, hit_parts = 1, requiredWeaponGroup = 256, commandgroup = 1, health_hit_chance = 0, action_hit_chance = 0, mind_hit_chance = 0, knockdown_chance = 60, area_shape = 'cone', area_length = 32, area_width = 32, maxrangetotarget = 32 WHERE commandname = 'saberThrow3';
UPDATE command_table SET damage_multiplier = 1.5, forcecost_multiplier = 1, hit_parts = 1, requiredWeaponGroup = 256, commandgroup = 1, health_hit_chance = 0, action_hit_chance = 0, mind_hit_chance = 0, area_shape = 'single', area_length = 0, area_width = 0, maxrangetotarget = 0 WHERE commandname = 'saber1hHit1';
UPDATE command_table SET damage_multiplier = 2, forcecost_multiplier = 2, hit_parts = 1, requiredWeaponGroup = 256, commandgroup = 1, health_hit_chance = 0, action_hit_chance = 0, mind_hit_chance = 0, blind_chance = 60, blind_duration = 30, area_shape = 'single', area_length = 0, area_width = 0, maxrangetotarget = 0 WHERE commandname = 'saber1hHit2';
UPDATE command_table SET damage_multiplier = 2.5, forcecost_multiplier = 3, hit_parts = 1, requiredWeaponGroup = 256, commandgroup = 1, health_hit_chance = 0, action_hit_chance = 0, mind_hit_chance = 0, blind_chance = 60, blind_duration = 30, area_shape = 'single', area_length = 0, area_width = 0, maxrangetotarget = 0 WHERE commandname = 'saber1hHit3';
UPDATE command_table SET damage_multiplier = 1.5, forcecost_multiplier = 1.5, hit_parts = 3, requiredWeaponGroup = 256, commandgroup = 1, health_hit_chance = 0, action_hit_chance = 0, mind_hit_chance = 0, area_shape = 'single', area_length = 0, area_width = 0, maxrangetotarget = 0 WHERE commandname = 'saber1hComboHit1';
UPDATE command_table SET damage_multiplier = 2.5, forcecost_multiplier = 2.5, hit_parts = 3, requiredWeaponGroup = 256, commandgroup = 1, health_hit_chance = 0, action_hit_chance = 0, mind_hit_chance = 0, posture_down_chance = 60, area_shape = 'single', area_length = 0, area_width = 0, maxrangetotarget = 0 WHERE commandname = 'saber1hComboHit2';
UPDATE command_table SET damage_multiplier = 3, forcecost_multiplier = 3.5, hit_parts = 3, requiredWeaponGroup = 256, commandgroup = 1, health_hit_chance = 0, action_hit_chance = 0, mind_hit_chance = 0, posture_down_chance = 60, area_shape = 'single', area_length = 0, area_width = 0, maxrangetotarget = 0 WHERE commandname = 'saber1hComboHit3';
UPDATE command_table SET damage_multiplier = 1.25, forcecost_multiplier = 1.5, hit_parts = 1, requiredWeaponGroup = 256, commandgroup = 1, health_hit_chance = 0, action_hit_chance = 0, mind_hit_chance = 100, area_shape = 'single', area_length = 0, area_width = 0, maxrangetotarget = 0 WHERE commandname = 'saber1hHeadHit1';
UPDATE command_table SET damage_multiplier = 1.75, forcecost_multiplier = 2, hit_parts = 1, requiredWeaponGroup = 256, commandgroup = 1, health_hit_chance = 0, action_hit_chance = 0, mind_hit_chance = 100, blind_chance = 60, blind_duration = 30, area_shape = 'single', area_length = 0, area_width = 0, maxrangetotarget = 0 WHERE commandname = 'saber1hHeadHit2';
UPDATE command_table SET damage_multiplier = 2.25, forcecost_multiplier = 2.5, hit_parts = 1, requiredWeaponGroup = 256, commandgroup = 1, health_hit_chance = 0, action_hit_chance = 0, mind_hit_chance = 100, blind_chance = 60, blind_duration = 30, area_shape = 'single', area_length = 0, area_width = 0, maxrangetotarget = 0 WHERE commandname = 'saber1hHeadHit3';
UPDATE command_table SET damage_multiplier = 3.5, forcecost_multiplier = 3, hit_parts = 1, requiredWeaponGroup = 256, commandgroup = 1, health_hit_chance = 0, action_hit_chance = 0, mind_hit_chance = 0, stun_chance = 60, stun_duration = 30, blind_chance = 60, blind_duration = 30, dizzy_chance = 60, dizzy_duration = 30, area_shape = 'area', area_length = 10, area_width = 0, maxrangetotarget = 0 WHERE commandname = 'saber1hFlurry';
UPDATE command_table SET damage_multiplier = 4.5, forcecost_multiplier = 3, hit_parts = 1, requiredWeaponGroup = 256, commandgroup = 1, health_hit_chance = 0, action_hit_chance = 0, mind_hit_chance = 0, stun_chance = 60, stun_duration = 30, blind_chance = 60, blind_duration = 30, dizzy_chance = 60, dizzy_duration = 30, area_shape = 'area', area_length = 10, area_width = 0, maxrangetotarget = 0 WHERE commandname = 'saber1hFlurry2';
UPDATE command_table SET damage_multiplier = 1.5, forcecost_multiplier = 1, hit_parts = 1, requiredWeaponGroup = 256, commandgroup = 1, health_hit_chance = 0, action_hit_chance = 0, mind_hit_chance = 0, area_shape = 'single', area_length = 0, area_width = 0, maxrangetotarget = 0 WHERE commandname = 'saber2hHit1';
UPDATE command_table SET damage_multiplier = 2, forcecost_multiplier = 2, hit_parts = 1, requiredWeaponGroup = 256, commandgroup = 1, health_hit_chance = 0, action_hit_chance = 0, mind_hit_chance = 0, area_shape = 'single', area_length = 0, area_width = 0, maxrangetotarget = 0 WHERE commandname = 'saber2hHit2';
UPDATE command_table SET damage_multiplier = 2.5, forcecost_multiplier = 3, hit_parts = 1, requiredWeaponGroup = 256, commandgroup = 1, health_hit_chance = 0, action_hit_chance = 0, mind_hit_chance = 0, area_shape = 'single', area_length = 0, area_width = 0, maxrangetotarget = 0 WHERE commandname = 'saber2hHit3';
UPDATE command_table SET damage_multiplier = 1.25, forcecost_multiplier = 1.5, hit_parts = 1, requiredWeaponGroup = 256, commandgroup = 1, health_hit_chance = 0, action_hit_chance = 0, mind_hit_chance = 0, posture_down_chance = 60, area_shape = 'single', area_length = 0, area_width = 0, maxrangetotarget = 0 WHERE commandname = 'saber2hSweep1';
UPDATE command_table SET damage_multiplier = 2.5, forcecost_multiplier = 2.5, hit_parts = 1, requiredWeaponGroup = 256, commandgroup = 1, health_hit_chance = 0, action_hit_chance = 0, mind_hit_chance = 0, posture_down_chance = 60, area_shape = 'single', area_length = 0, area_width = 0, maxrangetotarget = 0 WHERE commandname = 'saber2hSweep2';
UPDATE command_table SET damage_multiplier = 3, forcecost_multiplier = 3.5, hit_parts = 1, requiredWeaponGroup = 256, commandgroup = 1, health_hit_chance = 0, action_hit_chance = 0, mind_hit_chance = 0, posture_down_chance = 60, area_shape = 'single', area_length = 0, area_width = 0, maxrangetotarget = 0 WHERE commandname = 'saber2hSweep3';
UPDATE command_table SET damage_multiplier = 1.25, forcecost_multiplier = 1.5, hit_parts = 1, requiredWeaponGroup = 256, commandgroup = 1, health_hit_chance = 100, action_hit_chance = 0, mind_hit_chance = 0, area_shape = 'single', area_length = 0, area_width = 0, maxrangetotarget = 0 WHERE commandname = 'saber2hBodyHit1';
UPDATE command_table SET damage_multiplier = 1.75, forcecost_multiplier = 2, hit_parts = 1, requiredWeaponGroup = 256, commandgroup = 1, health_hit_chance = 100, action_hit_chance = 0, mind_hit_chance = 0, area_shape = 'single', area_length = 0, area_width = 0, maxrangetotarget = 0 WHERE commandname = 'saber2hBodyHit2';
UPDATE command_table SET damage_multiplier = 2.25, forcecost_multiplier = 2.5, hit_parts = 1, requiredWeaponGroup = 256, commandgroup = 1, health_hit_chance = 100, action_hit_chance = 0, mind_hit_chance = 0, area_shape = 'single', area_length = 0, area_width = 0, maxrangetotarget = 0 WHERE commandname = 'saber2hBodyHit3';
UPDATE command_table SET damage_multiplier = 3.5, forcecost_multiplier = 3, hit_parts = 1, requiredWeaponGroup = 256, commandgroup = 1, health_hit_chance = 0, action_hit_chance = 0, mind_hit_chance = 0, stun_chance = 60, stun_duration = 30, blind_chance = 60, blind_duration = 30, dizzy_chance = 60, dizzy_duration = 30, area_shape = 'area', area_length = 10, area_width = 0, maxrangetotarget = 0 WHERE commandname = 'saber2hFrenzy';
UPDATE command_table SET damage_multiplier = 4.5, forcecost_multiplier = 3, hit_parts = 1, requiredWeaponGroup = 256, commandgroup = 1, health_hit_chance = 0, action_hit_chance = 0, mind_hit_chance = 0, stun_chance = 60, stun_duration = 30, blind_chance = 60, blind_duration = 30, dizzy_chance = 60, dizzy_duration = 30, area_shape = 'cone', area_length = 10, area_width = 10, maxrangetotarget = 0 WHERE commandname = 'saber2hPhantom';
UPDATE command_table SET damage_multiplier = 1.5, forcecost_multiplier = 1, hit_parts = 1, requiredWeaponGroup = 256, commandgroup = 1, health_hit_chance = 0, action_hit_chance = 0, mind_hit_chance = 0, area_shape = 'single', area_length = 0, area_width = 0, maxrangetotarget = 0 WHERE commandname = 'saberPolearmHit1';
UPDATE command_table SET damage_multiplier = 2, forcecost_multiplier = 2, hit_parts = 1, requiredWeaponGroup = 256, commandgroup = 1, health_hit_chance = 0, action_hit_chance = 0, mind_hit_chance = 0, stun_chance = 60, stun_duration = 30, area_shape = 'single', area_length = 0, area_width = 0, maxrangetotarget = 0 WHERE commandname = 'saberPolearmHit2';
UPDATE command_table SET damage_multiplier = 2.5, forcecost_multiplier = 3, hit_parts = 1, requiredWeaponGroup = 256, commandgroup = 1, health_hit_chance = 0, action_hit_chance = 0, mind_hit_chance = 0, stun_chance = 60, stun_duration = 30, area_shape = 'single', area_length = 0, area_width = 0, maxrangetotarget = 0 WHERE commandname = 'saberPolearmHit3';
UPDATE command_table SET damage_multiplier = 1.5, forcecost_multiplier = 1.5, hit_parts = 1, requiredWeaponGroup = 256, commandgroup = 1, health_hit_chance = 0, action_hit_chance = 0, mind_hit_chance = 0, area_shape = 'area', area_length = 10, area_width = 0, maxrangetotarget = 0 WHERE commandname = 'saberPolearmSpinAttack1';
UPDATE command_table SET damage_multiplier = 2.5, forcecost_multiplier = 2.5, hit_parts = 1, requiredWeaponGroup = 256, commandgroup = 1, health_hit_chance = 0, action_hit_chance = 0, mind_hit_chance = 0, posture_down_chance = 60, area_shape = 'area', area_length = 10, area_width = 0, maxrangetotarget = 0 WHERE commandname = 'saberPolearmSpinAttack2';
UPDATE command_table SET damage_multiplier = 3, forcecost_multiplier = 3.5, hit_parts = 1, requiredWeaponGroup = 256, commandgroup = 1, health_hit_chance = 0, action_hit_chance = 0, mind_hit_chance = 0, posture_down_chance = 60, area_shape = 'area', area_length = 10, area_width = 0, maxrangetotarget = 0 WHERE commandname = 'saberPolearmSpinAttack3';
UPDATE command_table SET damage_multiplier = 1.25, forcecost_multiplier = 1.5, hit_parts = 1, requiredWeaponGroup = 256, commandgroup = 1, health_hit_chance = 0, action_hit_chance = 100, mind_hit_chance = 0, area_shape = 'single', area_length = 0, area_width = 0, maxrangetotarget = 0 WHERE commandname = 'saberPolearmLegHit1';
UPDATE command_table SET damage_multiplier = 1.75, forcecost_multiplier = 2, hit_parts = 1, requiredWeaponGroup = 256, commandgroup = 1, health_hit_chance = 0, action_hit_chance = 100, mind_hit_chance = 0, area_shape = 'single', area_length = 0, area_width = 0, maxrangetotarget = 0 WHERE commandname = 'saberPolearmLegHit2';
UPDATE command_table SET damage_multiplier = 2.25, forcecost_multiplier = 2.5, hit_parts = 1, requiredWeaponGroup = 256, commandgroup = 1, health_hit_chance = 0, action_hit_chance = 100, mind_hit_chance = 0, area_shape = 'single', area_length = 0, area_width = 0, maxrangetotarget = 0 WHERE commandname = 'saberPolearmLegHit3';
UPDATE command_table SET damage_multiplier = 3.5, forcecost_multiplier = 3, hit_parts = 1, requiredWeaponGroup = 256, commandgroup = 1, health_hit_chance = 0, action_hit_chance = 0, mind_hit_chance = 0, stun_chance = 60, stun_duration = 30, blind_chance = 60, blind_duration = 30, dizzy_chance = 60, dizzy_duration = 30, area_shape = 'area', area_length = 10, area_width = 0, maxrangetotarget = 0 WHERE commandname = 'saberPolearmDervish';
UPDATE command_table SET damage_multiplier = 4.5, forcecost_multiplier = 3, hit_parts = 1, requiredWeaponGroup = 256, commandgroup = 1, health_hit_chance = 0, action_hit_chance = 0, mind_hit_chance = 0, stun_chance = 60, stun_duration = 30, blind_chance = 60, blind_duration = 30, dizzy_chance = 60, dizzy_duration = 30, area_shape = 'cone', area_length = 10, area_width = 10, maxrangetotarget = 0 WHERE commandname = 'saberPolearmDervish2';
