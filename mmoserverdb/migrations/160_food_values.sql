-- What food and drink give, in values the server uses as they are (KNOWN_ISSUES #100, #101;
-- docs/FOOD.md).
--
-- Run it together with the new ZoneServer: the names of the effects are the client's own
-- now, which older ones don't know. Takes food over that is in the world already, crafted
-- or not. Safe to run twice.
--
-- Values: the schematics had nearly all of them, and the "SWG Food Chart" 1.1 (sciguyCO, 24
-- January 2005) agrees. Where they differ the chart counts.
USE swganh;

DROP TEMPORARY TABLE IF EXISTS food_names, food_types, food_lists, food_filling, food_whole;

-- The effects under the names of string/en/obj_attr_n.stf and stat_n.stf. For what works a
-- number of times that number was in "duration", times 60; and for the two that start Burst
-- Run the percentage of the rest they save.
CREATE TEMPORARY TABLE food_names (
  food VARCHAR(64) NOT NULL,        -- as its files are called
  was VARCHAR(64) NOT NULL,
  is_now VARCHAR(64) NOT NULL,
  divided_by INT NOT NULL DEFAULT 1
) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci;

INSERT INTO food_names (food, was, is_now, divided_by) VALUES
  ('dish_synthsteak', 'mitigate_damage', 'mitigate_damage_eff', 1),
  ('dish_synthsteak', 'duration', 'mitigate_damage_dur', 60),
  ('dish_exo_protein_wafers', 'mitigate_damage', 'mitigate_damage_eff', 1),
  ('dish_exo_protein_wafers', 'duration', 'mitigate_damage_dur', 60),
  ('drink_flameout', 'mitigate_damage', 'mitigate_damage_eff', 1),
  ('drink_flameout', 'duration', 'mitigate_damage_dur', 60),
  ('dish_havla', 'healer_speed', 'heal_recovery_eff', 1),
  ('dish_havla', 'duration', 'heal_recovery_dur', 60),
  ('drink_ruby_bliel', 'healer_speed', 'heal_recovery_eff', 1),
  ('drink_ruby_bliel', 'duration', 'heal_recovery_dur', 60),
  ('dish_ormachek', 'xp_increase', 'xp_increase_eff', 1),
  ('dish_ormachek', 'duration', 'xp_increase_dur', 60),
  ('dish_rations', 'burst_run', 'burst_run_v1', 1),
  ('dish_rations', 'duration', 'burst_run_v2', 60),
  ('dessert_parwan_nutricake', 'burst_run', 'burst_run_v1', 1),
  ('dessert_parwan_nutricake', 'duration', 'burst_run_v2', 60),
  ('dessert_pyollian_cake', 'general_assembly', 'craft_bonus_eff', 1),
  ('drink_bespin_port', 'experiment_bonus', 'experiment_bonus_eff', 1),
  ('dessert_cavaellin_creams', 'incap_recovery', 'incap_recovery_eff', 1),
  ('drink_starshine_surprise', 'incap_recovery', 'incap_recovery_eff', 1),
  ('dessert_gorrnar', 'reduce_clone_wounds', 'reduce_clone_wounds_eff', 1),
  ('dessert_gorrnar', 'reduce_clone_wounds_d', 'reduce_clone_wounds_eff', 1),
  ('dessert_smugglers_delight', 'reduce_spice_downtime', 'reduce_spice_downtime_eff', 1),
  ('dessert_smugglers_delight', 'reduce_spice_downtime_d', 'reduce_spice_downtime_eff', 1),
  ('drink_tssolok', 'accelerate_entertainer_buff', 'accelerate_entertainer_buff_eff', 1),
  ('dish_blood_chowder', 'bleed_resist', 'bleed_resist_eff', 1),
  ('dish_trimpian', 'fire_resist', 'fire_resist_eff', 1),
  ('dish_cho_nor_hoola', 'poison_disease_resist', 'poison_disease_resist_eff', 1),
  ('dessert_air_cake', 'dodge', 'dodge_attack_eff', 1),
  ('dessert_pikatta_pie', 'dodge', 'dodge_attack_eff', 1),
  ('dessert_deneelian_fizz_pudding', 'dodge', 'dodge_attack_eff', 1),
  ('dish_crispic', 'accuracy', 'attack_accuracy_eff', 1),
  ('dessert_citros_snow_cake', 'accuracy', 'attack_accuracy_eff', 1),
  ('drink_tilla_tiil', 'food_reduce_d', 'food_reduce_v1', 1),
  ('dish_dustcrepe', 'slow_dot_d', 'slow_dot_v1', 1),
  ('drink_jaar', 'innate_roar', 'wookiee_roar_v1', 1),
  ('dish_karkan_ribenes', 'innate_regeneration', 'enhanced_regen_v1', 1),
  ('drink_jawa_beer', 'bio_comp_mask_scent', 'mask_scent', 1),
  ('dish_veghash', 'harvest_power', 'creature_harvesting', 1),
  ('dish_veghash', 'harvest_bonus_d', 'creature_harvesting', 1),
  ('drink_gralinyn_juice', 'creature_tohit', 'creature_hit_bonus', 1);

INSERT IGNORE INTO attributes (name, internal, attribute_internal_description)
  SELECT DISTINCT is_now, 0, 'food' FROM food_names;
INSERT IGNORE INTO attributes (name, internal, attribute_internal_description) VALUES ('race_restriction', 0, 'who can use it');

-- What is food, and the lists of values its schematics have.
CREATE TEMPORARY TABLE food_types (id INT UNSIGNED PRIMARY KEY, food VARCHAR(64) NOT NULL, KEY (food)) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci
  SELECT id, SUBSTRING_INDEX(SUBSTRING_INDEX(object_string, 'shared_', -1), '.iff', 1) AS food
    FROM item_types WHERE object_string LIKE 'object/tangible/food/crafted/shared\_%';

CREATE TEMPORARY TABLE food_lists (list_id INT UNSIGNED PRIMARY KEY, food VARCHAR(64) NOT NULL, KEY (food)) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci
  SELECT DISTINCT b.list_id, SUBSTRING_INDEX(SUBSTRING_INDEX(s.object_string, '/', -1), '.iff', 1) AS food
    FROM draft_schematics s
    JOIN draft_weights w ON w.id = s.weightsbatch_id
    JOIN draft_craft_batches b ON b.id = w.craft_batch_id
   WHERE s.object_string LIKE 'object/draft_schematic/food/d%';

-- The schematics -------------------------------------------------------------------------

UPDATE draft_craft_item_attribute_link l
  JOIN food_lists f ON f.list_id = l.list_id
  JOIN attributes a ON a.id = l.item_attribute
  JOIN food_names n ON n.food = f.food AND n.was = a.name
  JOIN attributes b ON b.name = n.is_now
   SET l.item_attribute = b.id, l.attribute_min = l.attribute_min / n.divided_by, l.attribute_max = l.attribute_max / n.divided_by;

-- What fills the stomach was below 0, so crafted food emptied it. The better it is made, the
-- less it fills: the server turns the range round.
UPDATE draft_craft_item_attribute_link l
  JOIN food_lists f ON f.list_id = l.list_id
  JOIN attributes a ON a.id = l.item_attribute AND a.name IN ('stomach_food', 'stomach_drink')
   SET l.attribute_min = ABS(l.attribute_min), l.attribute_max = ABS(l.attribute_max);

-- Felbar is for a pet's mind, not for trapping.
UPDATE IGNORE draft_craft_item_attribute_link l
  JOIN food_lists f ON f.list_id = l.list_id AND f.food = 'dessert_felbar'
  JOIN attributes a ON a.id = l.item_attribute AND a.name = 'trapping'
   SET l.item_attribute = (SELECT id FROM attributes WHERE name = 'creature_mind'), l.attribute_min = 675, l.attribute_max = 1250;

-- Accarragm gives action and quickness as well as stamina.
INSERT IGNORE INTO draft_craft_item_attribute_link (list_id, item_attribute, attribute_min, attribute_max, attribute_type, id)
SELECT l.list_id, b.id, 150, 240, 0, 0
  FROM draft_craft_item_attribute_link l
  JOIN food_lists f ON f.list_id = l.list_id AND f.food = 'drink_accarragm'
  JOIN attributes a ON a.id = l.item_attribute AND a.name = 'attr_stamina'
  JOIN attributes b ON b.name IN ('attr_action', 'attr_quickness');

-- Pastebread had its strength as its time; the least doses are the chart's.
UPDATE draft_craft_item_attribute_link l
  JOIN food_lists f ON f.list_id = l.list_id
  JOIN attributes a ON a.id = l.item_attribute
   SET l.attribute_min = CASE
         WHEN f.food = 'dessert_vagnerian_canape' AND a.name = 'attr_willpower' THEN 225
         WHEN f.food = 'dessert_pastebread' AND a.name = 'duration' THEN 1800
         WHEN f.food = 'dish_synthsteak' AND a.name = 'counter_uses_remaining' THEN 4
         WHEN f.food = 'dessert_deneelian_fizz_pudding' AND a.name = 'counter_uses_remaining' THEN 1
         WHEN f.food = 'dessert_felbar' AND a.name = 'counter_uses_remaining' THEN 3
         ELSE l.attribute_min END,
       l.attribute_max = CASE
         WHEN f.food = 'dessert_vagnerian_canape' AND a.name = 'attr_willpower' THEN 375
         WHEN f.food = 'dessert_pastebread' AND a.name = 'duration' THEN 3600
         WHEN f.food = 'dessert_sweesonberry_rolls' AND a.name = 'attr_health' THEN 625
         ELSE l.attribute_max END;

-- The strongest of the bio-engineers' nutrients did nothing.
INSERT IGNORE INTO draft_craft_item_attribute_link (list_id, item_attribute, attribute_min, attribute_max, attribute_type, id)
SELECT b.list_id, a.id, 90, 120, 0, 0
  FROM draft_schematics s
  JOIN draft_weights w ON w.id = s.weightsbatch_id
  JOIN draft_craft_batches b ON b.id = w.craft_batch_id
  JOIN attributes a ON a.name = 'add_nutrition'
 WHERE s.object_string = 'object/draft_schematic/bio_engineer/bio_component/bio_component_food_heavy_nutrition.iff';

-- Nobody could make Ormachek: its slots were empty.
UPDATE draft_slots d
  JOIN draft_schematics_slots l ON l.draft_slot_id = d.id
  JOIN schem_crc c ON c.crc = l.schematic_id AND c.object_string = 'object/draft_schematic/food/dish_ormachek.iff'
   SET d.resource_name = CASE d.component_name WHEN 'meat' THEN 'meat' WHEN 'beans' THEN 'vegetable_beans' WHEN 'spiney_wrap' THEN 'hide_bristley'
                           ELSE 'object/tangible/component/food/shared_ingredient_ball_of_dough.iff' END,
       d.amount = CASE d.component_name WHEN 'beans' THEN 20 WHEN 'dough' THEN 1 ELSE 10 END,
       d.`type` = IF(d.component_name = 'dough', 5, 4)
 WHERE d.component_name IN ('meat', 'dough', 'beans', 'spiney_wrap');

-- How much more than a small glass a container holds, in percent: a large glass one and a
-- half times as much, a cask three times ("Chef FAQ 3"). Barrels never held more, by a bug;
-- players expected 4 to 6 times: reconstructed.
INSERT IGNORE INTO item_family_attribute_defaults (family_id, item_type_id, attribute_id, attribute_value, attribute_value_max, attribute_order, attribute_type)
SELECT 13, t.id, a.id, CASE t.stf_name WHEN 'large_glass' THEN '50' WHEN 'cask' THEN '200' ELSE '300' END, '0', 3, 0
  FROM item_types t
  JOIN attributes a ON a.name = 'add_quantity'
 WHERE t.object_string IN ('object/tangible/component/food/shared_container_large_glass.iff',
         'object/tangible/component/food/shared_container_cask.iff', 'object/tangible/component/food/shared_container_barrel.iff');

-- Food as it is created ------------------------------------------------------------------

-- K-18 Rations had what they save of the cost under the name of the other.
UPDATE item_family_attribute_defaults d
  JOIN food_types f ON f.id = d.item_type_id AND f.food = 'dish_rations'
  JOIN item_family_attribute_defaults o ON o.item_type_id = d.item_type_id AND o.attribute_id = (SELECT id FROM attributes WHERE name = 'duration')
   SET d.attribute_id = (SELECT id FROM attributes WHERE name = 'burst_run_v1')
 WHERE d.attribute_id = (SELECT id FROM attributes WHERE name = 'burst_run_v2');

UPDATE item_family_attribute_defaults d
  JOIN food_types f ON f.id = d.item_type_id
  JOIN attributes a ON a.id = d.attribute_id
  JOIN food_names n ON n.food = f.food AND n.was = a.name
  JOIN attributes b ON b.name = n.is_now
   SET d.attribute_id = b.id, d.attribute_value = ROUND(d.attribute_value / n.divided_by);

-- What was missing, wrong or misleading in it.
CREATE TEMPORARY TABLE food_whole (food VARCHAR(64) NOT NULL, name VARCHAR(64) NOT NULL, value VARCHAR(64) NOT NULL, place INT NOT NULL) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci;
INSERT INTO food_whole VALUES
  ('dish_travel_biscuits', 'slope_move', '8', 11),
  ('dish_dustcrepe', 'slow_dot_v1', '11', 11),
  ('drink_jaar', 'race_restriction', '@obj_attr_n:species4', 3),
  ('dish_karkan_ribenes', 'race_restriction', '@obj_attr_n:species2', 3),
  ('dessert_blap_biscuit', 'race_restriction', '@obj_attr_n:speciespet', 3),
  ('dessert_felbar', 'race_restriction', '@obj_attr_n:speciespet', 3),
  ('dessert_pastebread', 'race_restriction', '@obj_attr_n:speciespet', 3),
  ('dessert_sweesonberry_rolls', 'race_restriction', '@obj_attr_n:speciespet', 3),
  -- food.dish_vercupti_of_agazza_boleruuee in datatables/modifiers/modifiers.iff
  ('dish_vercupti_of_agazza_boleruuee', 'food_icon', '1353691297', 0);

INSERT IGNORE INTO item_family_attribute_defaults (family_id, item_type_id, attribute_id, attribute_value, attribute_value_max, attribute_order, attribute_type)
SELECT 6, f.id, a.id, w.value, '', w.place, 0
  FROM food_whole w JOIN food_types f ON f.food = w.food JOIN attributes a ON a.name = w.name;

UPDATE item_family_attribute_defaults d
  JOIN food_types f ON f.id = d.item_type_id AND f.food = 'dessert_felbar'
  JOIN attributes a ON a.id = d.attribute_id AND a.name = 'creature_mind'
   SET d.attribute_value = '675';

-- "Quantity" said 6 for ever, however many were left.
DELETE d FROM item_family_attribute_defaults d
  JOIN food_types f ON f.id = d.item_type_id AND f.food = 'dessert_bofa_treat'
  JOIN attributes a ON a.id = d.attribute_id AND a.name IN ('quantity', 'attribmods');

-- Whole numbers: they are used as such, 7.5 as 8.
UPDATE item_family_attribute_defaults d
  JOIN food_types f ON f.id = d.item_type_id
  JOIN attributes a ON a.id = d.attribute_id AND a.name <> 'condition'
   SET d.attribute_value = ROUND(d.attribute_value)
 WHERE d.attribute_value REGEXP '^[0-9]+\\.[0-9]+$';

-- Food in the world ----------------------------------------------------------------------

UPDATE item_attributes v
  JOIN items i ON i.id = v.item_id
  JOIN food_types f ON f.id = i.item_type AND f.food = 'dish_rations'
  JOIN item_attributes o ON o.item_id = v.item_id AND o.attribute_id = (SELECT id FROM attributes WHERE name = 'duration')
   SET v.attribute_id = (SELECT id FROM attributes WHERE name = 'burst_run_v1')
 WHERE v.attribute_id = (SELECT id FROM attributes WHERE name = 'burst_run_v2');

UPDATE item_attributes v
  JOIN items i ON i.id = v.item_id
  JOIN food_types f ON f.id = i.item_type
  JOIN attributes a ON a.id = v.attribute_id
  JOIN food_names n ON n.food = f.food AND n.was = a.name
  JOIN attributes b ON b.name = n.is_now
   SET v.attribute_id = b.id, v.`value` = ROUND(v.`value` / n.divided_by);

-- Two rows of one name are left where the thing had the schematic's name for it besides its
-- own (rations, veghash, gorrnar...): the crafted value is the newer one.
DELETE v FROM item_attributes v
  JOIN items i ON i.id = v.item_id
  JOIN food_types f ON f.id = i.item_type
  JOIN item_attributes newer ON newer.item_id = v.item_id AND newer.attribute_id = v.attribute_id AND newer.id > v.id;

INSERT INTO item_attributes (item_id, attribute_id, `value`, `order`)
SELECT i.id, a.id, w.value, w.place
  FROM food_whole w
  JOIN food_types f ON f.food = w.food
  JOIN items i ON i.item_type = f.id
  JOIN attributes a ON a.name = w.name
  LEFT JOIN item_attributes v ON v.item_id = i.id AND v.attribute_id = a.id
 WHERE v.id IS NULL;

DELETE v FROM item_attributes v
  JOIN items i ON i.id = v.item_id
  JOIN food_types f ON f.id = i.item_type AND f.food = 'dessert_bofa_treat'
  JOIN attributes a ON a.id = v.attribute_id AND a.name IN ('quantity', 'attribmods');

-- Crafted food that emptied the stomach: as much as its quality makes it.
CREATE TEMPORARY TABLE food_filling (food VARCHAR(64) PRIMARY KEY, both_ends DOUBLE NOT NULL) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci
  SELECT f.food, l.attribute_min + l.attribute_max AS both_ends
    FROM food_lists f
    JOIN draft_craft_item_attribute_link l ON l.list_id = f.list_id
    JOIN attributes a ON a.id = l.item_attribute AND a.name IN ('stomach_food', 'stomach_drink');

UPDATE item_attributes v
  JOIN items i ON i.id = v.item_id
  JOIN food_types f ON f.id = i.item_type
  JOIN food_filling g ON g.food = f.food
  JOIN attributes a ON a.id = v.attribute_id AND a.name IN ('stomach_food', 'stomach_drink')
   SET v.`value` = CEIL(g.both_ends + v.`value` - 0.001)
 WHERE v.`value` LIKE '-%';

-- What the wrong ranges have made of a few, at the same place in the right ones.
UPDATE item_attributes v
  JOIN items i ON i.id = v.item_id
  JOIN food_types f ON f.id = i.item_type AND f.food = 'dessert_vagnerian_canape'
  JOIN attributes a ON a.id = v.attribute_id AND a.name = 'attr_willpower'
   SET v.`value` = ROUND(225 + (v.`value` - 150) / 90 * 150)
 WHERE v.`value` < 225;

UPDATE item_attributes v
  JOIN items i ON i.id = v.item_id
  JOIN food_types f ON f.id = i.item_type AND f.food = 'dessert_pastebread'
  JOIN attributes a ON a.id = v.attribute_id AND a.name = 'duration'
   SET v.`value` = ROUND(1800 + (v.`value` - 675) / 575 * 1800)
 WHERE v.`value` < 1800;

UPDATE item_attributes v
  JOIN items i ON i.id = v.item_id
  JOIN food_types f ON f.id = i.item_type AND f.food = 'drink_accarragm'
  JOIN attributes a ON a.id = v.attribute_id AND a.name IN ('attr_action', 'attr_quickness')
  JOIN item_attributes s ON s.item_id = v.item_id AND s.attribute_id = (SELECT id FROM attributes WHERE name = 'attr_stamina')
   SET v.`value` = s.`value`;

UPDATE item_attributes v
  JOIN items i ON i.id = v.item_id
  JOIN food_types f ON f.id = i.item_type AND f.food = 'dessert_felbar'
  JOIN attributes a ON a.id = v.attribute_id AND a.name = 'creature_mind'
  LEFT JOIN item_attributes t ON t.item_id = v.item_id AND t.attribute_id = (SELECT id FROM attributes WHERE name = 'trapping')
   SET v.`value` = ROUND(675 + IFNULL((t.`value` - 7.5) / 4.5 * 575, 0))
 WHERE t.id IS NOT NULL OR v.`value` < 675;

DELETE v FROM item_attributes v
  JOIN items i ON i.id = v.item_id
  JOIN food_types f ON f.id = i.item_type AND f.food = 'dessert_felbar'
  JOIN attributes a ON a.id = v.attribute_id AND a.name = 'trapping';

-- Doses with a fraction couldn't be counted, and what was eaten of such food had
-- 4294967295 left.
UPDATE item_attributes v
  JOIN items i ON i.id = v.item_id
  JOIN food_types f ON f.id = i.item_type
  JOIN attributes a ON a.id = v.attribute_id AND a.name = 'counter_uses_remaining'
  JOIN item_family_attribute_defaults d ON d.item_type_id = i.item_type AND d.attribute_id = v.attribute_id
   SET v.`value` = IF(v.`value` > 1000, d.attribute_value, GREATEST(FLOOR(v.`value`), 1))
 WHERE v.`value` > 1000 OR v.`value` LIKE '%.%';

UPDATE item_attributes v
  JOIN items i ON i.id = v.item_id
  JOIN food_types f ON f.id = i.item_type
  JOIN attributes a ON a.id = v.attribute_id AND a.name <> 'condition'
   SET v.`value` = ROUND(v.`value`)
 WHERE v.`value` REGEXP '^[0-9]+\\.[0-9]+$';

INSERT INTO item_attributes (item_id, attribute_id, `value`, `order`)
SELECT i.id, d.attribute_id, d.attribute_value, d.attribute_order
  FROM items i
  JOIN item_family_attribute_defaults d ON d.item_type_id = i.item_type
  JOIN attributes a ON a.id = d.attribute_id AND a.name = 'add_quantity'
  LEFT JOIN item_attributes v ON v.item_id = i.id AND v.attribute_id = d.attribute_id
 WHERE v.id IS NULL AND d.family_id = 13;

DROP TEMPORARY TABLE IF EXISTS food_names, food_types, food_lists, food_filling, food_whole;
