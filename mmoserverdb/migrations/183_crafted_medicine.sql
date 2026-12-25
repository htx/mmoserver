-- Crafted medicine: the schematics that were missing, and medicine under the names it is used by
-- (KNOWN_ISSUES #110; docs/MEDICINE.md, "Crafting").
--
-- Run it together with the new ZoneServer, which writes what is crafted under those names. An older
-- one goes on without them. Medicine in the world keeps its values. Safe to run twice.
--
-- Sources: the swganh wiki's pages on the crafting of stimpacks, wound packs, enhancements, cures and
-- combat medicine; the SWG Crafting Database (2007) for slots and complexity; the client's skills.iff
-- for who may make what. What copies a sister, or is marked, is reconstructed.
USE swganh;

DROP TEMPORARY TABLE IF EXISTS med_copies, med_types, med_schematics, med_slots, med_ranges, med_names, med_middles, med_fixed, med_world;

-- The missing schematics -----------------------------------------------------------------

-- Six had no slots and no values, and nobody was taught them. `like_that`: the sister whose values
-- they take.
CREATE TEMPORARY TABLE med_copies (
  object_string CHAR(255) NOT NULL PRIMARY KEY,
  like_that CHAR(255) NOT NULL,
  complexity INT NOT NULL,
  experience INT NOT NULL
) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci;
INSERT INTO med_copies VALUES
  ('object/draft_schematic/chemistry/medpack_cure_disease_a.iff', 'object/draft_schematic/chemistry/medpack_cure_poison_a.iff', 20, 60),
  ('object/draft_schematic/chemistry/medpack_cure_disease_area_a.iff', 'object/draft_schematic/chemistry/medpack_cure_poison_area_a.iff', 20, 60),
  ('object/draft_schematic/chemistry/medpack_enhance_health_b.iff', 'object/draft_schematic/chemistry/medpack_enhance_constitution_b.iff', 27, 72),
  ('object/draft_schematic/chemistry/medpack_enhance_action_b.iff', 'object/draft_schematic/chemistry/medpack_enhance_constitution_b.iff', 27, 72),
  ('object/draft_schematic/chemistry/medpack_wound_health_c.iff', 'object/draft_schematic/chemistry/medpack_wound_constitution_c.iff', 25, 65),
  ('object/draft_schematic/chemistry/medpack_wound_action_c.iff', 'object/draft_schematic/chemistry/medpack_wound_constitution_c.iff', 25, 65);

UPDATE draft_schematics s
  JOIN med_copies c ON c.object_string = s.object_string
   SET s.complexity = c.complexity, s.experience = c.experience, s.datasize = 3, s.done = 1, s.craftEnabled = 1
 WHERE s.craftEnabled = 0;

-- They share the lists of their sisters: the same ranges, by the same qualities of the resources.
INSERT IGNORE INTO draft_craft_batches (id, list_id, expGroup, internal_schem_tool)
SELECT w.craft_batch_id, b.list_id, b.expGroup, b.internal_schem_tool
  FROM med_copies c
  JOIN draft_schematics s ON s.object_string = c.object_string
  JOIN draft_weights w ON w.id = s.weightsbatch_id
  JOIN draft_schematics o ON o.object_string = c.like_that
  JOIN draft_weights v ON v.id = o.weightsbatch_id
  JOIN draft_craft_batches b ON b.id = v.craft_batch_id;

INSERT IGNORE INTO draft_assembly_batches (id, list_id)
SELECT w.assembly_batch_id, b.list_id
  FROM med_copies c
  JOIN draft_schematics s ON s.object_string = c.object_string
  JOIN draft_weights w ON w.id = s.weightsbatch_id
  JOIN draft_schematics o ON o.object_string = c.like_that
  JOIN draft_weights v ON v.id = o.weightsbatch_id
  JOIN draft_assembly_batches b ON b.id = v.assembly_batch_id;

INSERT IGNORE INTO draft_experiment_batches (id, list_id)
SELECT w.experiment_batch_id, b.list_id
  FROM med_copies c
  JOIN draft_schematics s ON s.object_string = c.object_string
  JOIN draft_weights w ON w.id = s.weightsbatch_id
  JOIN draft_schematics o ON o.object_string = c.like_that
  JOIN draft_weights v ON v.id = o.weightsbatch_id
  JOIN draft_experiment_batches b ON b.id = v.experiment_batch_id;

-- What goes into them.
CREATE TEMPORARY TABLE med_slots (
  object_string CHAR(255) NOT NULL,
  component_name CHAR(255) NOT NULL,
  resource_name CHAR(255) NOT NULL,
  amount INT NOT NULL
) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci;
INSERT INTO med_slots VALUES
  ('object/draft_schematic/chemistry/medpack_cure_disease_a.iff', 'organic_element', 'flora_food', 15),
  ('object/draft_schematic/chemistry/medpack_cure_disease_a.iff', 'inorganic_element', 'gas_inert', 15),
  ('object/draft_schematic/chemistry/medpack_cure_disease_area_a.iff', 'organic_element', 'flora_food', 18),  -- reconstructed
  ('object/draft_schematic/chemistry/medpack_cure_disease_area_a.iff', 'inorganic_element', 'gas_inert', 18), -- reconstructed
  ('object/draft_schematic/chemistry/medpack_enhance_health_b.iff', 'organic_element', 'meat_avian', 22),
  ('object/draft_schematic/chemistry/medpack_enhance_health_b.iff', 'inorganic_element', 'gas', 22),
  ('object/draft_schematic/chemistry/medpack_enhance_action_b.iff', 'organic_element', 'organic', 18),
  ('object/draft_schematic/chemistry/medpack_enhance_action_b.iff', 'inorganic_element', 'inorganic', 18),
  ('object/draft_schematic/chemistry/medpack_wound_health_c.iff', 'organic_element', 'seeds', 18),            -- as constitution
  ('object/draft_schematic/chemistry/medpack_wound_health_c.iff', 'inorganic_element', 'inorganic', 18),
  ('object/draft_schematic/chemistry/medpack_wound_action_c.iff', 'organic_element', 'seeds', 18),
  ('object/draft_schematic/chemistry/medpack_wound_action_c.iff', 'inorganic_element', 'inorganic', 18);
INSERT INTO med_slots
SELECT object_string, 'delivery_medium',
       CONCAT('object/tangible/component/chemistry/', IF(object_string LIKE '%cure\_disease%', 'shared_liquid_delivery_suspension.iff', 'shared_solid_delivery_shell.iff')), 1
  FROM med_copies;
INSERT INTO med_slots SELECT object_string, 'drug_strength_compound', 'object/tangible/component/chemistry/shared_biologic_effect_controller.iff', 1 FROM med_copies;
INSERT INTO med_slots SELECT object_string, 'drug_duration_compound', 'object/tangible/component/chemistry/shared_release_mechanism_duration.iff', 1 FROM med_copies;
INSERT INTO med_slots VALUES
  ('object/draft_schematic/chemistry/medpack_cure_disease_area_a.iff', 'dispersal_mechanism', 'object/tangible/component/chemistry/shared_dispersal_mechanism.iff', 1);

UPDATE draft_slots d
  JOIN draft_schematics_slots l ON l.draft_slot_id = d.id
  JOIN schem_crc r ON r.crc = l.schematic_id
  JOIN med_slots m ON m.object_string = r.object_string AND m.component_name = d.component_name
   SET d.resource_name = m.resource_name, d.amount = m.amount, d.`type` = IF(m.resource_name LIKE 'object/%', 5, 4)
 WHERE d.resource_name IS NULL;

-- The action wound pack has three slots in the client's schematic, as its D, which has got the other
-- two since. It shares its sister's.
INSERT IGNORE INTO draft_schematics_slots (schematic_id, draft_slot_id)
SELECT r.crc, d.id
  FROM schem_crc r
  JOIN schem_crc o ON o.object_string = 'object/draft_schematic/chemistry/medpack_wound_constitution_c.iff'
  JOIN draft_schematics_slots l ON l.schematic_id = o.crc
  JOIN draft_slots d ON d.id = l.draft_slot_id AND d.component_name IN ('drug_duration_compound', 'drug_strength_compound')
 WHERE r.object_string = 'object/draft_schematic/chemistry/medpack_wound_action_c.iff';

-- What comes out is medicine.
UPDATE draft_schematic_item_link l
  JOIN schem_crc r ON r.crc = l.schematic_id
  JOIN med_copies c ON c.object_string = r.object_string
   SET l.item_family = 22;

-- Who may make them: the client's skills.iff, Pharmacology I and II.
INSERT IGNORE INTO skills_schematicsgranted (skill_id, schem_group_id)
SELECT s.skill_id, g.id
  FROM skills s
  JOIN schematic_groups g ON (s.skill_name = 'science_doctor_support_01' AND g.id = 55)
                          OR (s.skill_name = 'science_doctor_support_02' AND g.id IN (123, 225));

-- Wrong slots and values -------------------------------------------------------------------

-- The "drug duration compound" of stimpacks, wound packs and enhancements is a Chemical Release Duration
-- Mechanism (wiki; Crafting Database). Eighteen asked for a grenade's dispersion mechanism, a second liquid
-- suspension or a dispersal mechanism, which add no or too much power.
UPDATE draft_slots d
  JOIN draft_schematics_slots l ON l.draft_slot_id = d.id
  JOIN schem_crc r ON r.crc = l.schematic_id
   SET d.resource_name = 'object/tangible/component/chemistry/shared_release_mechanism_duration.iff'
 WHERE d.component_name = 'drug_duration_compound'
   AND (r.object_string LIKE 'object/draft_schematic/chemistry/medpack\_wound\_%' OR r.object_string LIKE 'object/draft_schematic/chemistry/medpack\_enhance\_%'
        OR r.object_string LIKE 'object/draft_schematic/chemistry/med\_stimpack\__.iff' OR r.object_string LIKE 'object/draft_schematic/chemistry/med\_stimpack\_range\__.iff')
   AND d.resource_name IN ('object/tangible/component/weapon/shared_chemical_dispersion_mechanism.iff',
         'object/tangible/component/chemistry/shared_liquid_delivery_suspension.iff', 'object/tangible/component/chemistry/shared_dispersal_mechanism.iff');

-- was, is_now: the ends of the range. Ranged Stimpack D healed nothing: between its sisters, C with
-- 100 to 500 and E with 200 to 1000 (reconstructed). Cure Disease as strong as Cure Poison: "Increased the
-- power of cure poison and cure disease dots to make them more competitive" (notes, 13 November 2003).
CREATE TEMPORARY TABLE med_ranges (
  object_string CHAR(255) NOT NULL, name CHAR(255) NOT NULL, was_min FLOAT NOT NULL, was_max FLOAT NOT NULL, is_min FLOAT NOT NULL, is_max FLOAT NOT NULL
) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci;
INSERT INTO med_ranges VALUES
  ('object/draft_schematic/chemistry/med_stimpack_range_d.iff', 'power', 0, 0, 150, 750),
  ('object/draft_schematic/chemistry/medpack_cure_disease_b.iff', 'power', 10, 50, 10, 180),
  ('object/draft_schematic/chemistry/medpack_cure_disease_area_b.iff', 'power', 10, 50, 10, 180),
  ('object/draft_schematic/chemistry/medpack_cure_disease_c.iff', 'power', 10, 80, 10, 450),
  ('object/draft_schematic/chemistry/medpack_cure_disease_area_c.iff', 'power', 10, 80, 10, 450),
  ('object/draft_schematic/chemistry/medpack_enhance_quickness_d.iff', 'duration', 120, 14200, 1200, 14200);

UPDATE draft_craft_item_attribute_link l
  JOIN attributes a ON a.id = l.item_attribute
  JOIN draft_craft_batches b ON b.list_id = l.list_id
  JOIN draft_weights w ON w.craft_batch_id = b.id
  JOIN draft_schematics s ON s.weightsbatch_id = w.id
  JOIN med_ranges r ON r.object_string = s.object_string AND r.name = a.name
   SET l.attribute_min = r.is_min, l.attribute_max = r.is_max
 WHERE l.attribute_min = r.was_min AND l.attribute_max = r.was_max;

-- The time of the area disease for quickness was called damage.
UPDATE IGNORE draft_craft_item_attribute_link l
  JOIN attributes a ON a.id = l.item_attribute AND a.name = 'damage'
  JOIN draft_craft_batches b ON b.list_id = l.list_id
  JOIN draft_weights w ON w.craft_batch_id = b.id
  JOIN draft_schematics s ON s.weightsbatch_id = w.id AND s.object_string = 'object/draft_schematic/chemistry/medpack_disease_area_quickness_a.iff'
   SET l.item_attribute = (SELECT id FROM attributes WHERE name = 'duration');

-- The area poisons A had no area: that of the area diseases A, as B and C have the same.
INSERT IGNORE INTO draft_craft_batches (id, list_id, expGroup, internal_schem_tool)
SELECT w.craft_batch_id, b.list_id, b.expGroup, b.internal_schem_tool
  FROM draft_schematics s
  JOIN draft_weights w ON w.id = s.weightsbatch_id
  JOIN draft_schematics o ON o.object_string = 'object/draft_schematic/chemistry/medpack_disease_area_action_a.iff'
  JOIN draft_weights v ON v.id = o.weightsbatch_id
  JOIN draft_craft_batches b ON b.id = v.craft_batch_id
  JOIN draft_craft_item_attribute_link l ON l.list_id = b.list_id
  JOIN attributes a ON a.id = l.item_attribute AND a.name = 'area'
 WHERE s.object_string LIKE 'object/draft_schematic/chemistry/medpack\_poison\_area\_%\_a.iff';

-- The zone adds what components have by itself now; these rows never did anything.
DELETE m FROM draft_schematic_attribute_manipulation m
  JOIN draft_schematics s ON s.weightsbatch_id = m.Draft_Schematic
 WHERE s.object_string LIKE 'object/draft_schematic/chemistry/%';

-- Medicine as it is created -----------------------------------------------------------------

CREATE TEMPORARY TABLE med_types (
  id INT UNSIGNED PRIMARY KEY, medicine VARCHAR(64) NOT NULL, stat VARCHAR(32) NOT NULL, thrown TINYINT NOT NULL, KEY (medicine)
) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci
  SELECT id, SUBSTRING_INDEX(SUBSTRING_INDEX(object_string, 'shared_', -1), '.iff', 1) AS medicine,
         SUBSTRING_INDEX(SUBSTRING_INDEX(object_string, '_', -2), '_', 1) AS stat,
         object_string REGEXP 'medpack_(poison|disease|grenade)_' AS thrown
    FROM item_types WHERE object_string LIKE 'object/tangible/medicine/crafted/shared\_%';

-- Which range every value of a kind has.
CREATE TEMPORARY TABLE med_schematics (
  type_id INT UNSIGNED NOT NULL, crafted VARCHAR(64) NOT NULL, lowest FLOAT NOT NULL, highest FLOAT NOT NULL, KEY (type_id, crafted)
) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci
  SELECT i.item_type AS type_id, a.name AS crafted, l.attribute_min AS lowest, l.attribute_max AS highest
    FROM draft_schematics s
    JOIN schem_crc r ON r.object_string = s.object_string
    JOIN draft_schematic_item_link i ON i.schematic_id = r.crc
    JOIN draft_weights w ON w.id = s.weightsbatch_id
    JOIN draft_craft_batches b ON b.id = w.craft_batch_id
    JOIN draft_craft_item_attribute_link l ON l.list_id = b.list_id
    JOIN attributes a ON a.id = l.item_attribute
   WHERE s.object_string LIKE 'object/draft_schematic/chemistry/%';

-- The client's name for each of them (obj_attr_n), the same as in Common/MedicineCrafting.h.
CREATE TEMPORARY TABLE med_names (
  type_id INT UNSIGNED NOT NULL, crafted VARCHAR(64) NOT NULL, own VARCHAR(64) NOT NULL, place INT NOT NULL, KEY (type_id, crafted)
) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci;
INSERT INTO med_names SELECT id, 'charges', 'counter_uses_remaining', 3 FROM med_types;
INSERT INTO med_names SELECT id, 'power', 'examine_heal_damage_health', 6 FROM med_types WHERE medicine REGEXP 'stimpack|_grenade_';
INSERT INTO med_names SELECT id, 'power', 'examine_heal_damage_action', 7 FROM med_types WHERE medicine REGEXP 'stimpack|_grenade_';
INSERT INTO med_names SELECT id, 'power', CONCAT('examine_heal_wound_', stat), 7 FROM med_types WHERE medicine LIKE 'medpack\_wound\_%';
INSERT INTO med_names SELECT id, 'power', CONCAT('examine_enhance_', stat), 6 FROM med_types WHERE medicine LIKE 'medpack\_enhance\_%';
INSERT INTO med_names SELECT id, 'duration', CONCAT('examine_duration_', stat), 7 FROM med_types WHERE medicine LIKE 'medpack\_enhance\_%';
INSERT INTO med_names SELECT id, 'absorption', 'examine_heal_absorption', 8 FROM med_types WHERE medicine LIKE 'medpack\_enhance\_%';
INSERT INTO med_names SELECT id, 'power', 'examine_dot_cure_power', 7 FROM med_types WHERE medicine REGEXP 'medpack_cure_|fire_blanket';
INSERT INTO med_names SELECT id, 'power', 'examine_dot_apply_power', 8 FROM med_types WHERE medicine REGEXP 'medpack_(poison|disease)_';
INSERT INTO med_names SELECT id, 'potency', 'examine_dot_potency', 9 FROM med_types WHERE thrown;
INSERT INTO med_names SELECT id, 'duration', 'examine_dot_duration', 10 FROM med_types WHERE medicine REGEXP 'medpack_(poison|disease)_';
INSERT INTO med_names SELECT id, 'range', 'examine_heal_range', 11 FROM med_types;
INSERT INTO med_names SELECT id, 'area', 'examine_heal_area', 12 FROM med_types;
INSERT INTO med_names SELECT id, 'skillmodmin', IF(thrown, 'combat_healing_ability', 'healing_ability'), 13 FROM med_types;

-- What isn't crafted: what it is for, and the skill some always ask for. "Type A ... 70. Type B ... 80, and
-- finally Type C ... 100" for area cures, 70, 90 and 100 for the packs that make resistant (wiki); 5 for
-- wound packs A and B.
CREATE TEMPORARY TABLE med_fixed (type_id INT UNSIGNED NOT NULL, own VARCHAR(64) NOT NULL, `value` VARCHAR(64) NOT NULL, place INT NOT NULL) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci;
INSERT INTO med_fixed SELECT id, 'examine_dot_cure', CASE WHEN medicine LIKE '%blanket%' THEN 'Fire' WHEN medicine LIKE '%poison%' THEN 'Poison' ELSE 'Disease' END, 6
  FROM med_types WHERE medicine REGEXP 'medpack_cure_|fire_blanket';
INSERT INTO med_fixed SELECT id, 'examine_dot_apply', IF(medicine LIKE 'medpack\_poison%', 'Poison', 'Disease'), 6 FROM med_types WHERE medicine REGEXP 'medpack_(poison|disease)_';
INSERT INTO med_fixed SELECT id, 'examine_dot_attribute', CONCAT(UPPER(LEFT(stat, 1)), SUBSTRING(stat, 2)), 7 FROM med_types WHERE medicine REGEXP 'medpack_(poison|disease)_';
INSERT INTO med_fixed SELECT id, 'examine_heal_state', CONCAT(UPPER(LEFT(stat, 1)), SUBSTRING(stat, 2)), 6 FROM med_types WHERE medicine REGEXP '^medpack_(dizzy|stunned|blinded|intimidated)_a$';
INSERT INTO med_fixed SELECT id, 'healing_ability', CASE RIGHT(medicine, 1) WHEN 'a' THEN '70' WHEN 'b' THEN '80' ELSE '100' END, 13 FROM med_types WHERE medicine LIKE 'medpack\_cure\_%\_area\__';
INSERT INTO med_fixed SELECT id, 'healing_ability', CASE RIGHT(medicine, 1) WHEN 'a' THEN '70' WHEN 'b' THEN '90' ELSE '100' END, 13 FROM med_types WHERE medicine REGEXP '^medpack_enhance_(poison|disease)_';
INSERT INTO med_fixed SELECT id, 'healing_ability', '51', 13 FROM med_types WHERE medicine REGEXP '^medpack_cure_(poison|disease)_a$';
INSERT INTO med_fixed SELECT id, 'healing_ability', '5', 13 FROM med_types WHERE medicine REGEXP '^medpack_wound_.*_[ab]$';

-- Names nothing knows, or that aren't this medicine's.
DELETE d FROM item_family_attribute_defaults d
  JOIN med_types t ON t.id = d.item_type_id
  JOIN attributes a ON a.id = d.attribute_id
 WHERE a.name IN ('area', 'con_dur', 'con_e') OR (a.name = 'healing_ability' AND t.thrown);

UPDATE item_family_attribute_defaults d
  JOIN attributes a ON a.id = d.attribute_id
  JOIN med_fixed f ON f.type_id = d.item_type_id AND f.own = a.name
   SET d.attribute_value = f.`value`;
INSERT IGNORE INTO item_family_attribute_defaults (family_id, item_type_id, attribute_id, attribute_value, attribute_value_max, attribute_order, attribute_type)
SELECT 22, f.type_id, a.id, f.`value`, '', f.place, 0 FROM med_fixed f JOIN attributes a ON a.name = f.own;

-- What is given, not crafted, and had no values: the middle of what can be made without components.
CREATE TEMPORARY TABLE med_middles (type_id INT UNSIGNED NOT NULL, own VARCHAR(64) NOT NULL, `value` VARCHAR(64) NOT NULL, place INT NOT NULL, KEY (type_id, own)) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci
  SELECT n.type_id, n.own, CAST(FLOOR((s.lowest + s.highest) / 2) AS CHAR) AS `value`, n.place
    FROM med_names n JOIN med_schematics s ON s.type_id = n.type_id AND s.crafted = n.crafted;
UPDATE item_family_attribute_defaults d
  JOIN attributes a ON a.id = d.attribute_id
  JOIN med_middles m ON m.type_id = d.item_type_id AND m.own = a.name
   SET d.attribute_value = m.`value`
 WHERE d.attribute_value = '';
INSERT IGNORE INTO item_family_attribute_defaults (family_id, item_type_id, attribute_id, attribute_value, attribute_value_max, attribute_order, attribute_type)
SELECT 22, m.type_id, a.id, m.`value`, '', m.place, 0 FROM med_middles m JOIN attributes a ON a.name = m.own;

-- The components the same, under the schematics' names.
UPDATE item_family_attribute_defaults d
  JOIN item_types t ON t.id = d.item_type_id AND t.object_string LIKE 'object/tangible/component/chemistry/%'
  JOIN attributes a ON a.id = d.attribute_id
  JOIN med_schematics s ON s.type_id = d.item_type_id AND s.crafted = a.name
   SET d.attribute_value = CAST(FLOOR((s.lowest + s.highest) / 2) AS CHAR)
 WHERE d.attribute_value = '';
INSERT IGNORE INTO item_family_attribute_defaults (family_id, item_type_id, attribute_id, attribute_value, attribute_value_max, attribute_order, attribute_type)
SELECT 13, s.type_id, a.id, CAST(FLOOR((s.lowest + s.highest) / 2) AS CHAR), '', 6, 0
  FROM med_schematics s
  JOIN item_types t ON t.id = s.type_id AND t.object_string LIKE 'object/tangible/component/chemistry/%'
  JOIN attributes a ON a.name = s.crafted;
-- a dispersal mechanism has no power
DELETE d FROM item_family_attribute_defaults d
  JOIN item_types t ON t.id = d.item_type_id AND t.object_string LIKE 'object/tangible/component/chemistry/%'
  JOIN attributes a ON a.id = d.attribute_id AND a.name IN ('power', 'charges')
 WHERE d.attribute_value = '';

-- Medicine in the world -----------------------------------------------------------------------

-- What was crafted before had its values under the schematics' names only, where the kind had none of its own:
-- thrown medicine, cures, enhancements. They move over; the better was made, the more skill it asked for, which
-- is turned round. What has its own values keeps them.
CREATE TEMPORARY TABLE med_world (
  item_id BIGINT UNSIGNED NOT NULL, own VARCHAR(64) NOT NULL, `value` VARCHAR(64) NOT NULL, place INT NOT NULL, crafted_row BIGINT UNSIGNED NOT NULL, KEY (item_id, own)
) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci
  SELECT v.item_id, n.own, n.place, v.id AS crafted_row,
         CAST(CASE n.crafted WHEN 'charges' THEN GREATEST(FLOOR(v.`value`), 1)
                             WHEN 'skillmodmin' THEN ROUND(s.lowest + s.highest - v.`value`)
                             WHEN 'range' THEN LEAST(ROUND(v.`value`), 48)
                             ELSE ROUND(v.`value`) END AS CHAR) AS `value`
    FROM items i
    JOIN med_names n ON n.type_id = i.item_type
    JOIN med_schematics s ON s.type_id = i.item_type AND s.crafted = n.crafted
    JOIN attributes a ON a.name = n.crafted
    JOIN item_attributes v ON v.item_id = i.id AND v.attribute_id = a.id AND v.`value` REGEXP '^[0-9.]+$'
    JOIN attributes b ON b.name = n.own
    LEFT JOIN item_attributes h ON h.item_id = i.id AND h.attribute_id = b.id AND h.`value` <> ''
   WHERE h.id IS NULL;

-- with whatever a kind has now that these haven't got
INSERT INTO med_world (item_id, own, `value`, place, crafted_row)
SELECT i.id, a.name, d.attribute_value, d.attribute_order, 0
  FROM items i
  JOIN med_types t ON t.id = i.item_type
  JOIN item_family_attribute_defaults d ON d.item_type_id = i.item_type
  JOIN attributes a ON a.id = d.attribute_id AND a.name REGEXP '^examine_|healing_ability$|^counter_uses_remaining$'
  LEFT JOIN item_attributes h ON h.item_id = i.id AND h.attribute_id = d.attribute_id AND h.`value` <> ''
 WHERE h.id IS NULL;

DELETE v FROM item_attributes v
  JOIN items i ON i.id = v.item_id
  JOIN med_types t ON t.id = i.item_type
  JOIN attributes a ON a.id = v.attribute_id
 WHERE (a.name IN ('area', 'con_dur', 'con_e') AND v.`value` IN ('', 'Fire')) OR (a.name = 'healing_ability' AND (t.thrown OR v.`value` = ''))
    OR (v.`value` = '' AND (a.name LIKE 'examine\_%' OR a.name = 'counter_uses_remaining'));

-- the crafted value where there is one
INSERT INTO item_attributes (item_id, attribute_id, `value`, `order`)
SELECT m.item_id, a.id, SUBSTRING_INDEX(GROUP_CONCAT(m.`value` ORDER BY m.crafted_row DESC), ',', 1), MIN(m.place)
  FROM med_world m JOIN attributes a ON a.name = m.own
 GROUP BY m.item_id, a.id;
DELETE v FROM item_attributes v JOIN med_world m ON m.crafted_row = v.id AND m.item_id = v.item_id;

DROP TEMPORARY TABLE IF EXISTS med_copies, med_types, med_schematics, med_slots, med_ranges, med_names, med_middles, med_fixed, med_world;
