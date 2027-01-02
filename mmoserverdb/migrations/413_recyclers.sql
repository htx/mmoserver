-- The five recyclers of Publish 12 (docs/RECYCLERS.md), written by tools/reference/recyclers_sql.py: edit that, not this. The schematics and who has them, the
-- machines, the recycled resources, and which resource becomes which. data/script/games/recyclers.cs does the rest.
--
-- Needs migrations 196 and 243. Safe to run twice; without it there are none.
USE swganh;

CREATE TABLE IF NOT EXISTS recycler_kinds (
  machine INT(10) UNSIGNED NOT NULL COMMENT 'item_types.id',
  place TINYINT(3) UNSIGNED NOT NULL COMMENT 'of the setting in its menu, from 0',
  setting VARCHAR(32) NOT NULL COMMENT 'as in the client''s recycler_messages',
  refusal VARCHAR(48) NOT NULL COMMENT 'what it says to anything else',
  category_id INT(10) UNSIGNED NOT NULL COMMENT 'resource_categories.id: these, and all below them that have no row of their own',
  into_resource BIGINT(20) UNSIGNED NOT NULL,
  PRIMARY KEY (machine, category_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci COMMENT='recyclers: what becomes what';

CREATE TABLE IF NOT EXISTS recycler_settings (
  item_id BIGINT(20) UNSIGNED NOT NULL PRIMARY KEY,
  setting VARCHAR(32) NOT NULL,
  CONSTRAINT fk_recycler_settings_item FOREIGN KEY (item_id) REFERENCES items (id) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci COMMENT='what each recycler is set to';

-- the machines and their schematics
INSERT IGNORE INTO item_types (id, object_string, stf_name, stf_file, stf_detail_name, stf_detail_file, bazaar_category, equipSlots, equipRestrictions, complete, b_isSitable, container) VALUES
  (10181, 'object/tangible/recycler/shared_chemical_recycler.iff', 'chemical_recycler', 'item_n', 'chemical_recycler', 'item_d', 8203, '0', 0, 'No', 0, 0),
  (10182, 'object/tangible/recycler/shared_creature_recycler.iff', 'creature_recycler', 'item_n', 'creature_recycler', 'item_d', 8203, '0', 0, 'No', 0, 0),
  (10183, 'object/tangible/recycler/shared_flora_recycler.iff', 'flora_recycler', 'item_n', 'flora_recycler', 'item_d', 8203, '0', 0, 'No', 0, 0),
  (10184, 'object/tangible/recycler/shared_metal_recycler.iff', 'metal_recycler', 'item_n', 'metal_recycler', 'item_d', 8203, '0', 0, 'No', 0, 0),
  (10185, 'object/tangible/recycler/shared_ore_recycler.iff', 'ore_recycler', 'item_n', 'ore_recycler', 'item_d', 8203, '0', 0, 'No', 0, 0),
  (10186, 'object/tangible/loot/loot_schematic/shared_chemical_recycler_schematic.iff', 'chemical_recycler', 'craft_item_ingredients_n', 'chemical_recycler', 'craft_item_ingredients_d', 8205, '0', 0, 'No', 0, 0),
  (10187, 'object/tangible/loot/loot_schematic/shared_creature_recycler_schematic.iff', 'creature_recycler', 'craft_item_ingredients_n', 'creature_recycler', 'craft_item_ingredients_d', 8205, '0', 0, 'No', 0, 0),
  (10188, 'object/tangible/loot/loot_schematic/shared_flora_recycler_schematic.iff', 'flora_recycler', 'craft_item_ingredients_n', 'flora_recycler', 'craft_item_ingredients_d', 8205, '0', 0, 'No', 0, 0),
  (10189, 'object/tangible/loot/loot_schematic/shared_metal_recycler_schematic.iff', 'metal_recycler', 'craft_item_ingredients_n', 'metal_recycler', 'craft_item_ingredients_d', 8205, '0', 0, 'No', 0, 0),
  (10190, 'object/tangible/loot/loot_schematic/shared_ore_recycler_schematic.iff', 'ore_recycler', 'craft_item_ingredients_n', 'ore_recycler', 'craft_item_ingredients_d', 8205, '0', 0, 'No', 0, 0);


-- What they are: the skill and the uses can be read on each schematic.
CREATE TEMPORARY TABLE new_defaults (family INT, template CHAR(255), attribute CHAR(255), value CHAR(255), place INT) DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;
INSERT INTO new_defaults VALUES
  (9, 'object/tangible/recycler/shared_chemical_recycler.iff', 'volume', '1', 3),
  (9, 'object/tangible/recycler/shared_chemical_recycler.iff', 'original_name', '@item_n:chemical_recycler', 4),
  (9, 'object/tangible/loot/loot_schematic/shared_chemical_recycler_schematic.iff', 'volume', '1', 3),
  (9, 'object/tangible/loot/loot_schematic/shared_chemical_recycler_schematic.iff', 'original_name', '@craft_item_ingredients_n:chemical_recycler', 4),
  (9, 'object/tangible/loot/loot_schematic/shared_chemical_recycler_schematic.iff', 'skill_required', '@skl_n:crafting_artisan_engineering_01', 5),
  (9, 'object/tangible/loot/loot_schematic/shared_chemical_recycler_schematic.iff', 'counter_uses_remaining', '1', 6),
  (9, 'object/tangible/recycler/shared_creature_recycler.iff', 'volume', '1', 3),
  (9, 'object/tangible/recycler/shared_creature_recycler.iff', 'original_name', '@item_n:creature_recycler', 4),
  (9, 'object/tangible/loot/loot_schematic/shared_creature_recycler_schematic.iff', 'volume', '1', 3),
  (9, 'object/tangible/loot/loot_schematic/shared_creature_recycler_schematic.iff', 'original_name', '@craft_item_ingredients_n:creature_recycler', 4),
  (9, 'object/tangible/loot/loot_schematic/shared_creature_recycler_schematic.iff', 'skill_required', '@skl_n:crafting_artisan_engineering_01', 5),
  (9, 'object/tangible/loot/loot_schematic/shared_creature_recycler_schematic.iff', 'counter_uses_remaining', '1', 6),
  (9, 'object/tangible/recycler/shared_flora_recycler.iff', 'volume', '1', 3),
  (9, 'object/tangible/recycler/shared_flora_recycler.iff', 'original_name', '@item_n:flora_recycler', 4),
  (9, 'object/tangible/loot/loot_schematic/shared_flora_recycler_schematic.iff', 'volume', '1', 3),
  (9, 'object/tangible/loot/loot_schematic/shared_flora_recycler_schematic.iff', 'original_name', '@craft_item_ingredients_n:flora_recycler', 4),
  (9, 'object/tangible/loot/loot_schematic/shared_flora_recycler_schematic.iff', 'skill_required', '@skl_n:crafting_artisan_engineering_01', 5),
  (9, 'object/tangible/loot/loot_schematic/shared_flora_recycler_schematic.iff', 'counter_uses_remaining', '1', 6),
  (9, 'object/tangible/recycler/shared_metal_recycler.iff', 'volume', '1', 3),
  (9, 'object/tangible/recycler/shared_metal_recycler.iff', 'original_name', '@item_n:metal_recycler', 4),
  (9, 'object/tangible/loot/loot_schematic/shared_metal_recycler_schematic.iff', 'volume', '1', 3),
  (9, 'object/tangible/loot/loot_schematic/shared_metal_recycler_schematic.iff', 'original_name', '@craft_item_ingredients_n:metal_recycler', 4),
  (9, 'object/tangible/loot/loot_schematic/shared_metal_recycler_schematic.iff', 'skill_required', '@skl_n:crafting_artisan_engineering_01', 5),
  (9, 'object/tangible/loot/loot_schematic/shared_metal_recycler_schematic.iff', 'counter_uses_remaining', '1', 6),
  (9, 'object/tangible/recycler/shared_ore_recycler.iff', 'volume', '1', 3),
  (9, 'object/tangible/recycler/shared_ore_recycler.iff', 'original_name', '@item_n:ore_recycler', 4),
  (9, 'object/tangible/loot/loot_schematic/shared_ore_recycler_schematic.iff', 'volume', '1', 3),
  (9, 'object/tangible/loot/loot_schematic/shared_ore_recycler_schematic.iff', 'original_name', '@craft_item_ingredients_n:ore_recycler', 4),
  (9, 'object/tangible/loot/loot_schematic/shared_ore_recycler_schematic.iff', 'skill_required', '@skl_n:crafting_artisan_engineering_01', 5),
  (9, 'object/tangible/loot/loot_schematic/shared_ore_recycler_schematic.iff', 'counter_uses_remaining', '1', 6);
INSERT INTO item_family_attribute_defaults (family_id, item_type_id, attribute_id, attribute_value, attribute_value_max, attribute_order, attribute_type)
  SELECT n.family, i.id, a.id, n.value, '', n.place, 0 FROM new_defaults n INNER JOIN item_types i ON (i.object_string = n.template) INNER JOIN attributes a ON (a.name = n.attribute)
  ON DUPLICATE KEY UPDATE attribute_value = IF(item_family_attribute_defaults.attribute_value IN ('', '-', '###/###'), VALUES(attribute_value), item_family_attribute_defaults.attribute_value);
DROP TEMPORARY TABLE new_defaults;

-- The draft schematics. There is nothing to experiment on.
INSERT IGNORE INTO draft_schematics (object_string, group_id, weightsbatch_id, complexity, datasize, done, experience, status, subCategory, craftEnabled) VALUES
  ('object/draft_schematic/item/item_recycler_chemical.iff', 275, 1921, 12, 1, 1, 28, 0, 4096, 1),
  ('object/draft_schematic/item/item_recycler_creature.iff', 275, 1922, 12, 1, 1, 28, 0, 4096, 1),
  ('object/draft_schematic/item/item_recycler_flora.iff', 275, 1923, 12, 1, 1, 28, 0, 4096, 1),
  ('object/draft_schematic/item/item_recycler_metal.iff', 275, 1924, 12, 1, 1, 28, 0, 4096, 1),
  ('object/draft_schematic/item/item_recycler_ore.iff', 275, 1925, 12, 1, 1, 28, 0, 4096, 1);

INSERT IGNORE INTO schem_crc (crc, object_string, name) VALUES
  (780076423, 'object/draft_schematic/item/item_recycler_chemical.iff', 'item_recycler_chemical'),
  (2037307449, 'object/draft_schematic/item/item_recycler_creature.iff', 'item_recycler_creature'),
  (134662469, 'object/draft_schematic/item/item_recycler_flora.iff', 'item_recycler_flora'),
  (3962708535, 'object/draft_schematic/item/item_recycler_metal.iff', 'item_recycler_metal'),
  (2090788459, 'object/draft_schematic/item/item_recycler_ore.iff', 'item_recycler_ore');

INSERT IGNORE INTO draft_schematic_item_link (schematic_id, item_family, item_type) VALUES
  (780076423, 9, 10181),
  (2037307449, 9, 10182),
  (134662469, 9, 10183),
  (3962708535, 9, 10184),
  (2090788459, 9, 10185);

-- experience, and its kind
INSERT IGNORE INTO draft_schematic_manufacture_defaults (schematic_id, attribute_id, attribute_value, attribute_order) VALUES
  (780076423, 20, 28, 0),
  (780076423, 21, 22, 0),
  (2037307449, 20, 28, 0),
  (2037307449, 21, 22, 0),
  (134662469, 20, 28, 0),
  (134662469, 21, 22, 0),
  (3962708535, 20, 28, 0),
  (3962708535, 21, 22, 0),
  (2090788459, 20, 28, 0),
  (2090788459, 21, 22, 0);

INSERT IGNORE INTO draft_slots (id, component_file, component_name, resource_name, amount, optional, type) VALUES
  (30601, 'craft_item_ingredients_n', 'tumble_blender', 'object/tangible/loot/simple_kit/shared_tumble_blender.iff', 1, 0, 5),
  (30602, 'craft_item_ingredients_n', 'feed_tubes', 'object/tangible/loot/simple_kit/shared_feed_tubes.iff', 1, 0, 5),
  (30603, 'craft_item_ingredients_n', 'chemical_tubing', 'fiberplast', 50, 0, 4),
  (30604, 'craft_item_ingredients_n', 'reaction_housing', 'gemstone', 30, 0, 4),
  (30605, 'craft_item_ingredients_n', 'agitator_motor', 'object/tangible/loot/simple_kit/shared_motor_small_red.iff', 1, 0, 5),
  (30606, 'craft_item_ingredients_n', 'feed_tubes', 'object/tangible/loot/simple_kit/shared_feed_tubes.iff', 1, 0, 5),
  (30607, 'craft_item_ingredients_n', 'chemical_tubing', 'fiberplast', 50, 0, 4),
  (30608, 'craft_item_ingredients_n', 'metal_slides', 'steel', 30, 0, 4),
  (30609, 'craft_item_ingredients_n', 'pulverizer', 'object/tangible/loot/simple_kit/shared_pulverizer.iff', 4, 0, 5),
  (30610, 'craft_item_ingredients_n', 'spinning_blades', 'object/tangible/loot/simple_kit/shared_spinning_blade.iff', 4, 0, 5),
  (30611, 'craft_item_ingredients_n', 'agitator_motor', 'object/tangible/loot/simple_kit/shared_motor_small_red.iff', 1, 0, 5),
  (30612, 'craft_item_ingredients_n', 'feed_tubes', 'object/tangible/loot/simple_kit/shared_feed_tubes.iff', 1, 0, 5),
  (30613, 'craft_item_ingredients_n', 'chemical_tubing', 'fiberplast', 50, 0, 4),
  (30614, 'craft_item_ingredients_n', 'processor_attachments', 'object/tangible/loot/simple_kit/shared_processor_attachments.iff', 1, 0, 5),
  (30615, 'craft_item_ingredients_n', 'spinning_blades', 'object/tangible/loot/simple_kit/shared_spinning_blade.iff', 4, 0, 5),
  (30616, 'craft_item_ingredients_n', 'end_result_bowl', 'metal', 50, 0, 4),
  (30617, 'craft_item_ingredients_n', 'power_motor', 'object/tangible/loot/simple_kit/shared_motor_small_blue.iff', 1, 0, 5),
  (30618, 'craft_item_ingredients_n', 'heating_element', 'object/tangible/loot/simple_kit/shared_heating_element.iff', 4, 0, 5),
  (30619, 'craft_item_ingredients_n', 'chemical_tubing', 'fiberplast', 50, 0, 4),
  (30620, 'craft_item_ingredients_n', 'liquid_metal_housing', 'steel', 40, 0, 4),
  (30621, 'craft_item_ingredients_n', 'casing', 'iron', 25, 0, 4),
  (30622, 'craft_item_ingredients_n', 'tumble_blender', 'object/tangible/loot/simple_kit/shared_tumble_blender.iff', 1, 0, 5),
  (30623, 'craft_item_ingredients_n', 'pulverizer', 'object/tangible/loot/simple_kit/shared_pulverizer.iff', 8, 0, 5),
  (30624, 'craft_item_ingredients_n', 'chemical_tubing', 'fiberplast', 50, 0, 4),
  (30625, 'craft_item_ingredients_n', 'smashing_plates', 'steel', 50, 0, 4),
  (30626, 'craft_item_ingredients_n', 'sifting_plates', 'iron', 15, 0, 4);

-- the base data has slots of these that want nothing of no resource
DELETE FROM draft_schematics_slots WHERE schematic_id IN (780076423, 2037307449, 134662469, 3962708535, 2090788459)
  AND draft_slot_id NOT BETWEEN 30601 AND 30626;

INSERT IGNORE INTO draft_schematics_slots (schematic_id, draft_slot_id) VALUES
  (780076423, 30601),
  (780076423, 30602),
  (780076423, 30603),
  (780076423, 30604),
  (2037307449, 30605),
  (2037307449, 30606),
  (2037307449, 30607),
  (2037307449, 30608),
  (2037307449, 30609),
  (2037307449, 30610),
  (134662469, 30611),
  (134662469, 30612),
  (134662469, 30613),
  (134662469, 30614),
  (134662469, 30615),
  (134662469, 30616),
  (3962708535, 30617),
  (3962708535, 30618),
  (3962708535, 30619),
  (3962708535, 30620),
  (3962708535, 30621),
  (2090788459, 30622),
  (2090788459, 30623),
  (2090788459, 30624),
  (2090788459, 30625),
  (2090788459, 30626);

INSERT IGNORE INTO draft_experiment_lists (id, datatype, distribution) VALUES
  (20901, 0, 0),
  (20902, 0, 0),
  (20903, 0, 0),
  (20904, 0, 0),
  (20905, 0, 0),
  (20906, 0, 0),
  (20907, 0, 0),
  (20908, 0, 0),
  (20909, 0, 0),
  (20910, 0, 0);

INSERT IGNORE INTO draft_experiment_batches (id, list_id) VALUES
  (1921, 20901),
  (1921, 20902),
  (1922, 20903),
  (1922, 20904),
  (1923, 20905),
  (1923, 20906),
  (1924, 20907),
  (1924, 20908),
  (1925, 20909),
  (1925, 20910);

INSERT IGNORE INTO draft_assembly_lists (id, datatype, distribution) VALUES
  (20901, 0, 0),
  (20902, 0, 0),
  (20903, 0, 0),
  (20904, 0, 0),
  (20905, 0, 0),
  (20906, 0, 0),
  (20907, 0, 0),
  (20908, 0, 0),
  (20909, 0, 0),
  (20910, 0, 0);

INSERT IGNORE INTO draft_assembly_batches (id, list_id) VALUES
  (1921, 20901),
  (1921, 20902),
  (1922, 20903),
  (1922, 20904),
  (1923, 20905),
  (1923, 20906),
  (1924, 20907),
  (1924, 20908),
  (1925, 20909),
  (1925, 20910);

INSERT IGNORE INTO draft_weights (id, assembly_batch_id, experiment_batch_id, craft_batch_id) VALUES
  (1921, 1921, 1921, 1921),
  (1922, 1922, 1922, 1922),
  (1923, 1923, 1923, 1923),
  (1924, 1924, 1924, 1924),
  (1925, 1925, 1925, 1925);

-- one use, and no schematic for factories (swganh wiki)
INSERT IGNORE INTO learnable_schematics (schematic, skill_id, uses, factory, assembly_mod, experiment_mod) VALUES
  (780076423, (SELECT skill_id FROM skills WHERE skill_name = 'crafting_artisan_engineering_01'), 1, 0, 25, 26),
  (2037307449, (SELECT skill_id FROM skills WHERE skill_name = 'crafting_artisan_engineering_01'), 1, 0, 25, 26),
  (134662469, (SELECT skill_id FROM skills WHERE skill_name = 'crafting_artisan_engineering_01'), 1, 0, 25, 26),
  (3962708535, (SELECT skill_id FROM skills WHERE skill_name = 'crafting_artisan_engineering_01'), 1, 0, 25, 26),
  (2090788459, (SELECT skill_id FROM skills WHERE skill_name = 'crafting_artisan_engineering_01'), 1, 0, 25, 26);

INSERT IGNORE INTO schematic_items (item_type_id, schematic) VALUES
  (10186, 780076423),
  (10187, 2037307449),
  (10188, 134662469),
  (10189, 3962708535),
  (10190, 2090788459);

-- who has the schematics
INSERT IGNORE INTO loot_pool_items (pool, item_type_id, item_family, weight) VALUES
  ('recycler_chemical', 10186, 9, 1),
  ('recycler_creature', 10187, 9, 1),
  ('recycler_flora', 10188, 9, 1),
  ('recycler_metal', 10189, 9, 1),
  ('recycler_ore', 10190, 9, 1);

INSERT IGNORE INTO loot_rules (id, pool, npc_match, chance_first, chance_more, max_items, social_group, source) VALUES
  (3901, 'recycler_chemical', 'humanoid', 0.01, 0, 1, 'Aakuans', 'swganh wiki, Looted Schematic Listing; the chance: our own choice'),
  (3902, 'recycler_creature', 'humanoid', 0.01, 0, 1, 'Alkhara', 'swganh wiki, Looted Schematic Listing; the chance: our own choice'),
  (3903, 'recycler_flora', 'humanoid', 0.01, 0, 1, 'Blood Razor pirates', 'swganh wiki, Looted Schematic Listing; the chance: our own choice'),
  (3904, 'recycler_metal', 'humanoid', 0.01, 0, 1, 'canyon corsairs', 'swganh wiki, Looted Schematic Listing; the chance: our own choice'),
  (3905, 'recycler_ore', 'humanoid', 0.01, 0, 1, 'Kobola', 'swganh wiki, Looted Schematic Listing; the chance: our own choice');

-- The recycled resources: one of each, for ever, and nowhere to be found in the ground.
-- the table has no key; six of them were there, and could have been found in the ground
DELETE FROM resource_template WHERE id IN (905, 906, 907, 908, 913, 909, 923, 924, 925, 926, 911, 919, 920, 912, 921, 922, 950, 915, 914, 934, 935, 916, 917, 918);

INSERT IGNORE INTO resource_template (id, category_id, namefile_name, type_name, type_swg, er_min, er_max, cr_min, cr_max, cd_min, cd_max, dr_min, dr_max, fl_min, fl_max, hr_min, hr_max, ma_min, ma_max, oq_min, oq_max, sr_min, sr_max, ut_min, ut_max, pe_min, pe_max, tang, type, spawn_min, spawn_max, time_min, time_max, weight, planet_id, bazaar_catID) VALUES
  (905, 5, 'milk', 'Homogenized Milk', 'milk_homogenized', 0, 0, 0, 0, 0, 0, 200, 200, 200, 200, 0, 0, 0, 0, 200, 200, 0, 0, 0, 0, 200, 200, 'object/resource_container/organic_food.iff', 'plain_resource', 0, 0, 0, 0, 0, 99, 4194313),
  (906, 28, 'meat', 'Processed Meat', 'processed_meat', 0, 0, 0, 0, 0, 0, 200, 200, 200, 200, 0, 0, 0, 0, 200, 200, 0, 0, 0, 0, 200, 200, 'object/resource_container/organic_food.iff', 'plain_resource', 0, 0, 0, 0, 0, 99, 4194313),
  (907, 117, 'seafood', 'Processed Seafood', 'processed_seafood', 0, 0, 0, 0, 0, 0, 200, 200, 200, 200, 0, 0, 0, 0, 200, 200, 0, 0, 0, 0, 200, 200, 'object/resource_container/organic_food.iff', 'plain_resource', 0, 0, 0, 0, 0, 99, 4194313),
  (908, 150, 'bone', 'Ground Bones', 'ground_bones', 0, 0, 0, 0, 0, 0, 200, 200, 0, 0, 0, 0, 200, 200, 200, 200, 200, 200, 200, 200, 0, 0, 'object/resource_container/organic_structure.iff', 'plain_resource', 0, 0, 0, 0, 0, 99, 4194315),
  (913, 161, 'horn', 'Ground Horn', 'bone_horn_ground', 0, 0, 0, 0, 0, 0, 200, 200, 0, 0, 0, 0, 200, 200, 200, 200, 200, 200, 200, 200, 0, 0, 'object/resource_container/organic_structure.iff', 'plain_resource', 0, 0, 0, 0, 0, 99, 4194315),
  (909, 183, 'hide', 'Synthesized Hides', 'synthesized_hides', 0, 0, 0, 0, 0, 0, 200, 200, 0, 0, 0, 0, 200, 200, 200, 200, 200, 200, 200, 200, 0, 0, 'object/resource_container/organic_hide.iff', 'plain_resource', 0, 0, 0, 0, 0, 99, 4194314),
  (923, 530, 'igneous', 'Low Grade Ore (igneous)', 'ore_extrusive_low_grade', 0, 0, 200, 200, 0, 0, 200, 200, 0, 0, 200, 200, 200, 200, 200, 200, 200, 200, 200, 200, 0, 0, 'object/resource_container/inorganic_minerals.iff', 'mineral_resource', 0, 0, 0, 0, 0, 99, 4194311),
  (924, 553, 'sedimentary', 'Low Grade Ore (sedimentary)', 'ore_carbonate_low_grade', 0, 0, 200, 200, 0, 0, 200, 200, 0, 0, 200, 200, 200, 200, 200, 200, 200, 200, 200, 200, 0, 0, 'object/resource_container/inorganic_minerals.iff', 'mineral_resource', 0, 0, 0, 0, 0, 99, 4194311),
  (925, 562, 'siliclastic', 'Low Grade Ore (siliclastic)', 'ore_siliclastic_low_grade', 0, 0, 200, 200, 0, 0, 200, 200, 0, 0, 200, 200, 200, 200, 200, 200, 200, 200, 200, 200, 0, 0, 'object/resource_container/inorganic_minerals.iff', 'mineral_resource', 0, 0, 0, 0, 0, 99, 4194311),
  (926, 569, 'gemstone', 'Low Quality Gemstones', 'gemstone_mixed_low_quality', 200, 200, 200, 200, 0, 0, 200, 200, 0, 0, 200, 200, 200, 200, 200, 200, 200, 200, 200, 200, 0, 0, 'object/resource_container/inorganic_minerals.iff', 'mineral_resource', 0, 0, 0, 0, 0, 99, 4194311),
  (911, 487, 'ferrous', 'Smelted Ferrous Metal', 'smelted_metal_ferrous_unknown', 0, 0, 200, 200, 200, 200, 200, 200, 0, 0, 200, 200, 200, 200, 200, 200, 200, 200, 200, 200, 0, 0, 'object/resource_container/inorganic_minerals.iff', 'mineral_resource', 0, 0, 0, 0, 0, 99, 4194311),
  (919, 488, 'steel', 'Smelted Steel', 'steel_smelted', 0, 0, 200, 200, 200, 200, 200, 200, 0, 0, 200, 200, 200, 200, 200, 200, 200, 200, 200, 200, 0, 0, 'object/resource_container/inorganic_minerals.iff', 'mineral_resource', 0, 0, 0, 0, 0, 99, 4194311),
  (920, 499, 'iron', 'Smelted Iron', 'iron_smelted', 0, 0, 200, 200, 200, 200, 200, 200, 0, 0, 200, 200, 200, 200, 200, 200, 200, 200, 200, 200, 0, 0, 'object/resource_container/inorganic_minerals.iff', 'mineral_resource', 0, 0, 0, 0, 0, 99, 4194311),
  (912, 509, 'nonferrous', 'Smelted Non-Ferrous Metal', 'smelted_metal_nonferrous_unknown', 0, 0, 200, 200, 200, 200, 200, 200, 0, 0, 200, 200, 200, 200, 200, 200, 200, 200, 200, 200, 0, 0, 'object/resource_container/inorganic_minerals.iff', 'mineral_resource', 0, 0, 0, 0, 0, 99, 4194311),
  (921, 510, 'aluminum', 'Smelted Aluminum', 'aluminum_smelted', 0, 0, 200, 200, 200, 200, 200, 200, 0, 0, 200, 200, 200, 200, 200, 200, 200, 200, 200, 200, 0, 0, 'object/resource_container/inorganic_minerals.iff', 'mineral_resource', 0, 0, 0, 0, 0, 99, 4194311),
  (922, 517, 'copper', 'Smelted Copper', 'copper_smelted', 0, 0, 200, 200, 200, 200, 200, 200, 0, 0, 200, 200, 200, 200, 200, 200, 200, 200, 200, 200, 0, 0, 'object/resource_container/inorganic_minerals.iff', 'mineral_resource', 0, 0, 0, 0, 0, 99, 4194311),
  (950, 230, 'cereal', 'Processed Cereal', 'processed_cereal', 0, 0, 0, 0, 0, 0, 200, 200, 200, 200, 0, 0, 0, 0, 200, 200, 0, 0, 0, 0, 200, 200, 'object/resource_container/organic_food.iff', 'plain_resource', 0, 0, 0, 0, 0, 99, 4194313),
  (915, 369, 'fruit', 'Mixed Fruits', 'mixed_fruits', 0, 0, 0, 0, 0, 0, 200, 200, 200, 200, 0, 0, 0, 0, 200, 200, 0, 0, 0, 0, 200, 200, 'object/resource_container/organic_food.iff', 'plain_resource', 0, 0, 0, 0, 0, 99, 4194313),
  (914, 324, 'vegetable', 'Mixed Vegetables', 'mixed_vegetables', 0, 0, 0, 0, 0, 0, 200, 200, 200, 200, 0, 0, 0, 0, 200, 200, 0, 0, 0, 0, 200, 200, 'object/resource_container/organic_food.iff', 'plain_resource', 0, 0, 0, 0, 0, 99, 4194313),
  (934, 404, 'florastructural', 'Blended Wood', 'processed_wood', 0, 0, 0, 0, 0, 0, 200, 200, 0, 0, 0, 0, 200, 200, 200, 200, 200, 200, 200, 200, 0, 0, 'object/resource_container/organic_structure.iff', 'plain_resource', 0, 0, 0, 0, 0, 99, 4194315),
  (935, 453, 'water', 'Water Solution', 'water_solution', 0, 0, 0, 0, 0, 0, 200, 200, 0, 0, 0, 0, 0, 0, 200, 200, 0, 0, 0, 0, 0, 0, 'object/resource_container/inorganic_water.iff', 'plain_resource', 0, 0, 0, 0, 0, 99, 4194312),
  (916, 439, 'chemical', 'Chemical Compound', 'chemical_compound', 0, 0, 0, 0, 0, 0, 200, 200, 0, 0, 0, 0, 0, 0, 200, 200, 0, 0, 0, 0, 0, 0, 'object/resource_container/energy_liquid.iff', 'energy_resource', 0, 0, 0, 0, 0, 99, 4194305),
  (917, 465, 'solidpetrochem', 'Degraded Solid Petrochem Fuel', 'degraded_fuel_petrochem_solid', 0, 0, 0, 0, 0, 0, 200, 200, 0, 0, 0, 0, 0, 0, 200, 200, 0, 0, 0, 0, 200, 200, 'object/resource_container/energy_solid.iff', 'energy_resource', 0, 0, 0, 0, 0, 99, 4194308),
  (918, 475, 'radioactives', 'Combined Radioactive Isotopes', 'combined_radioactive_isotpopes', 0, 0, 0, 0, 0, 0, 200, 200, 0, 0, 0, 0, 0, 0, 200, 200, 0, 0, 0, 0, 200, 200, 'object/resource_container/energy_radioactive.iff', 'mineral_resource', 0, 0, 0, 0, 0, 99, 4194307);

INSERT IGNORE INTO resources (id, name, type_id, er, cr, cd, dr, fl, hr, ma, oq, sr, ut, pe, spawn_end, active) VALUES
  (900905, 'Homogenized Milk', 905, 0, 0, 0, 200, 200, 0, 0, 200, 0, 0, 200, NULL, 0),
  (900906, 'Processed Meat', 906, 0, 0, 0, 200, 200, 0, 0, 200, 0, 0, 200, NULL, 0),
  (900907, 'Processed Seafood', 907, 0, 0, 0, 200, 200, 0, 0, 200, 0, 0, 200, NULL, 0),
  (900908, 'Ground Bones', 908, 0, 0, 0, 200, 0, 0, 200, 200, 200, 200, 0, NULL, 0),
  (900913, 'Ground Horn', 913, 0, 0, 0, 200, 0, 0, 200, 200, 200, 200, 0, NULL, 0),
  (900909, 'Synthesized Hides', 909, 0, 0, 0, 200, 0, 0, 200, 200, 200, 200, 0, NULL, 0),
  (900923, 'Low Grade Ore (igneous)', 923, 0, 200, 0, 200, 0, 200, 200, 200, 200, 200, 0, NULL, 0),
  (900924, 'Low Grade Ore (sedimentary)', 924, 0, 200, 0, 200, 0, 200, 200, 200, 200, 200, 0, NULL, 0),
  (900925, 'Low Grade Ore (siliclastic)', 925, 0, 200, 0, 200, 0, 200, 200, 200, 200, 200, 0, NULL, 0),
  (900926, 'Low Quality Gemstones', 926, 200, 200, 0, 200, 0, 200, 200, 200, 200, 200, 0, NULL, 0),
  (900911, 'Smelted Ferrous Metal', 911, 0, 200, 200, 200, 0, 200, 200, 200, 200, 200, 0, NULL, 0),
  (900919, 'Smelted Steel', 919, 0, 200, 200, 200, 0, 200, 200, 200, 200, 200, 0, NULL, 0),
  (900920, 'Smelted Iron', 920, 0, 200, 200, 200, 0, 200, 200, 200, 200, 200, 0, NULL, 0),
  (900912, 'Smelted Non-Ferrous Metal', 912, 0, 200, 200, 200, 0, 200, 200, 200, 200, 200, 0, NULL, 0),
  (900921, 'Smelted Aluminum', 921, 0, 200, 200, 200, 0, 200, 200, 200, 200, 200, 0, NULL, 0),
  (900922, 'Smelted Copper', 922, 0, 200, 200, 200, 0, 200, 200, 200, 200, 200, 0, NULL, 0),
  (900950, 'Processed Cereal', 950, 0, 0, 0, 200, 200, 0, 0, 200, 0, 0, 200, NULL, 0),
  (900915, 'Mixed Fruits', 915, 0, 0, 0, 200, 200, 0, 0, 200, 0, 0, 200, NULL, 0),
  (900914, 'Mixed Vegetables', 914, 0, 0, 0, 200, 200, 0, 0, 200, 0, 0, 200, NULL, 0),
  (900934, 'Blended Wood', 934, 0, 0, 0, 200, 0, 0, 200, 200, 200, 200, 0, NULL, 0),
  (900935, 'Water Solution', 935, 0, 0, 0, 200, 0, 0, 0, 200, 0, 0, 0, NULL, 0),
  (900916, 'Chemical Compound', 916, 0, 0, 0, 200, 0, 0, 0, 200, 0, 0, 0, NULL, 0),
  (900917, 'Degraded Solid Petrochem Fuel', 917, 0, 0, 0, 200, 0, 0, 0, 200, 0, 0, 200, NULL, 0),
  (900918, 'Combined Radioactive Isotopes', 918, 0, 0, 0, 200, 0, 0, 0, 200, 0, 0, 200, NULL, 0);

INSERT IGNORE INTO resources_spawn_config (resource_id, planet_id, unitsTotal, unitsLeft) VALUES
  (900905, 0, 0, 0),
  (900906, 0, 0, 0),
  (900907, 0, 0, 0),
  (900908, 0, 0, 0),
  (900913, 0, 0, 0),
  (900909, 0, 0, 0),
  (900923, 0, 0, 0),
  (900924, 0, 0, 0),
  (900925, 0, 0, 0),
  (900926, 0, 0, 0),
  (900911, 0, 0, 0),
  (900919, 0, 0, 0),
  (900920, 0, 0, 0),
  (900912, 0, 0, 0),
  (900921, 0, 0, 0),
  (900922, 0, 0, 0),
  (900950, 0, 0, 0),
  (900915, 0, 0, 0),
  (900914, 0, 0, 0),
  (900934, 0, 0, 0),
  (900935, 0, 0, 0),
  (900916, 0, 0, 0),
  (900917, 0, 0, 0),
  (900918, 0, 0, 0);

INSERT IGNORE INTO recycler_kinds (machine, place, setting, refusal, category_id, into_resource) VALUES
  (10182, 0, 'milk', 'only_milk', 5, 900905),
  (10182, 1, 'meat', 'only_meat', 28, 900906),
  (10182, 2, 'seafood', 'only_seafood', 117, 900907),
  (10182, 3, 'bone', 'only_bone', 150, 900908),
  (10182, 4, 'horn', 'only_horn', 161, 900913),
  (10182, 5, 'hide', 'only_hide', 183, 900909),
  (10185, 0, 'igneous', 'only_ore_igneous', 528, 900923),
  (10185, 1, 'sedimentary', 'only_ore_sedimentary', 551, 900924),
  (10185, 1, 'sedimentary', 'only_ore_sedimentary', 562, 900925),
  (10185, 2, 'gemstone', 'only_gemstone', 569, 900926),
  (10184, 0, 'ferrous', 'only_metal_ferrous', 486, 900911),
  (10184, 0, 'ferrous', 'only_metal_ferrous', 488, 900919),
  (10184, 0, 'ferrous', 'only_metal_ferrous', 499, 900920),
  (10184, 1, 'nonferrous', 'only_metal_nonferrous', 508, 900912),
  (10184, 1, 'nonferrous', 'only_metal_nonferrous', 510, 900921),
  (10184, 1, 'nonferrous', 'only_metal_nonferrous', 517, 900922),
  (10183, 0, 'cereal', 'only_cereal', 230, 900950),
  (10183, 1, 'fruit', 'only_fruit', 369, 900915),
  (10183, 2, 'vegetable', 'only_vegetable', 324, 900914),
  (10183, 3, 'wood', 'only_wood', 404, 900934),
  (10181, 0, 'water', 'only_water', 453, 900935),
  (10181, 1, 'chemical', 'only_chemical', 439, 900916),
  (10181, 2, 'fuel_petrochem_solid', 'only_fuel_petrochem_solid', 465, 900917),
  (10181, 3, 'radioactive', 'only_radioactive', 475, 900918);

DROP FUNCTION IF EXISTS `sf_Recycle`;

DELIMITER $$

/*!50003 SET @TEMP_SQL_MODE=@@SQL_MODE, SQL_MODE='STRICT_TRANS_TABLES,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ $$
CREATE FUNCTION `sf_Recycle`(who BIGINT(20) UNSIGNED, recycler BIGINT(20) UNSIGNED, box BIGINT(20) UNSIGNED) RETURNS bigint(20) SQL SECURITY INVOKER
BEGIN

--
-- A container of a resource goes through a recycler (docs/RECYCLERS.md): as much of the recycled
-- one is there instead. Both have to be in his inventory.
--
-- Returns the new container's id or, with nothing changed,
--  -1 one of them isn't there, or that is no container of a resource     -2 it is a recycled one
--  -3 the recycler is set to something else, or to nothing               -4 nothing can be made of it
--

  DECLARE kind INT UNSIGNED DEFAULT NULL;
  DECLARE resource BIGINT(20) UNSIGNED DEFAULT NULL;
  DECLARE has INT UNSIGNED DEFAULT 0;
  DECLARE category INT UNSIGNED DEFAULT NULL;
  DECLARE set_to VARCHAR(32) CHARSET utf8 COLLATE utf8_general_ci DEFAULT '';
  DECLARE wants VARCHAR(32) CHARSET utf8 COLLATE utf8_general_ci DEFAULT NULL;
  DECLARE becomes BIGINT(20) UNSIGNED DEFAULT NULL;
  DECLARE made BIGINT(20) UNSIGNED DEFAULT NULL;

  -- a missing row leaves the variable as it was
  DECLARE CONTINUE HANDLER FOR NOT FOUND BEGIN END;

  SELECT c.resource_id, c.amount INTO resource, has FROM resource_containers c WHERE c.id = box AND c.parent_id = who + 1 FOR UPDATE;
  SELECT i.item_type INTO kind FROM items i WHERE i.id = recycler AND i.parent_id = who + 1;
  IF resource IS NULL OR kind IS NULL OR has = 0 THEN
    RETURN -1;
  ELSEIF EXISTS (SELECT 1 FROM recycler_kinds k WHERE k.into_resource = resource) THEN
    RETURN -2;
  END IF;
  SELECT s.setting INTO set_to FROM recycler_settings s WHERE s.item_id = recycler;
  SELECT t.category_id INTO category FROM resources r INNER JOIN resource_template t ON (t.id = r.type_id) WHERE r.id = resource;

  -- the nearest that one of the recyclers knows: fish are seafood, not meat
  find: WHILE category IS NOT NULL AND category > 0 DO
    IF EXISTS (SELECT 1 FROM recycler_kinds k WHERE k.category_id = category) THEN
      LEAVE find;
    END IF;
    SET category = (SELECT c.parent_id FROM resource_categories c WHERE c.id = category);
  END WHILE;
  IF category IS NULL OR category = 0 THEN
    RETURN -4;
  END IF;
  SELECT k.setting, k.into_resource INTO wants, becomes FROM recycler_kinds k WHERE k.machine = kind AND k.category_id = category;
  IF wants IS NULL OR wants <> set_to THEN
    RETURN -3;
  END IF;

  SET made = sf_ResourceContainerCreate(becomes, who + 1, 0, 0, 0, 99, has);
  DELETE FROM object_attributes WHERE object_id = box;
  DELETE FROM resource_containers WHERE id = box;
  RETURN made;

END $$
/*!50003 SET SESSION SQL_MODE=@TEMP_SQL_MODE */  $$

DELIMITER ;

INSERT INTO config_zone_scripts (planet_id, file, priority)
  SELECT 0, 'script/games/recyclers.cs', 0 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM config_zone_scripts WHERE planet_id = 0 AND file = 'script/games/recyclers.cs');

INSERT INTO config_zone_scripts (planet_id, file, priority)
  SELECT 1, 'script/games/recyclers.cs', 0 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM config_zone_scripts WHERE planet_id = 1 AND file = 'script/games/recyclers.cs');

INSERT INTO config_zone_scripts (planet_id, file, priority)
  SELECT 2, 'script/games/recyclers.cs', 0 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM config_zone_scripts WHERE planet_id = 2 AND file = 'script/games/recyclers.cs');

INSERT INTO config_zone_scripts (planet_id, file, priority)
  SELECT 3, 'script/games/recyclers.cs', 0 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM config_zone_scripts WHERE planet_id = 3 AND file = 'script/games/recyclers.cs');

INSERT INTO config_zone_scripts (planet_id, file, priority)
  SELECT 4, 'script/games/recyclers.cs', 0 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM config_zone_scripts WHERE planet_id = 4 AND file = 'script/games/recyclers.cs');

INSERT INTO config_zone_scripts (planet_id, file, priority)
  SELECT 5, 'script/games/recyclers.cs', 0 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM config_zone_scripts WHERE planet_id = 5 AND file = 'script/games/recyclers.cs');

INSERT INTO config_zone_scripts (planet_id, file, priority)
  SELECT 6, 'script/games/recyclers.cs', 0 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM config_zone_scripts WHERE planet_id = 6 AND file = 'script/games/recyclers.cs');

INSERT INTO config_zone_scripts (planet_id, file, priority)
  SELECT 7, 'script/games/recyclers.cs', 0 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM config_zone_scripts WHERE planet_id = 7 AND file = 'script/games/recyclers.cs');

INSERT INTO config_zone_scripts (planet_id, file, priority)
  SELECT 8, 'script/games/recyclers.cs', 0 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM config_zone_scripts WHERE planet_id = 8 AND file = 'script/games/recyclers.cs');

INSERT INTO config_zone_scripts (planet_id, file, priority)
  SELECT 9, 'script/games/recyclers.cs', 0 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM config_zone_scripts WHERE planet_id = 9 AND file = 'script/games/recyclers.cs');

