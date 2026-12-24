-- Food that said nothing about how much it fills: the melon every new character starts with,
-- and what else is only for the taste (KNOWN_ISSUES #100, docs/FOOD.md).
--
-- Run it after 160; no program has to be installed with it, but only the new ZoneServer knows
-- a full stomach. Melons that characters have already are put right too. Safe to run twice.
--
-- No guide has a number for these. Ten points a bite is our own choice: what the plainest
-- food of the "SWG Food Chart" fills when it is made badly (Teltier Noodles, Crispic, K-18).
--
-- Left out on purpose:
--  * soypro, protato, sweet cake mix, bantha butter and alcohol: "Soypro is a component, so it
--    has 0 filling" ("Chef FAQ 3"), and so are they;
--  * additives and what bio-engineers put into food;
--  * the templates other food is made from (food/base), the lunchbox, fishing bait and spice.
USE swganh;

DROP TEMPORARY TABLE IF EXISTS plain_food;

CREATE TEMPORARY TABLE plain_food (id INT UNSIGNED PRIMARY KEY, attribute_id INT NOT NULL, value VARCHAR(8) NOT NULL) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci
  SELECT t.id, a.id AS attribute_id, '10' AS value
    FROM item_types t
    JOIN attributes a ON a.name = IF(t.object_string RLIKE 'shared_(drink_|nectar)', 'stomach_drink', 'stomach_food')
   WHERE t.object_string RLIKE '^object/tangible/food/(crafted/|foraged/)?shared_'
     AND t.stf_name NOT IN ('soypro', 'protato', 'sweet_cake_mix', 'bantha_butter', 'alcohol')
     AND t.stf_name NOT LIKE 'fishing\_bait\_%'
     AND NOT EXISTS (SELECT 1 FROM item_family_attribute_defaults d JOIN attributes f ON f.id = d.attribute_id
                      WHERE d.item_type_id = t.id AND f.name IN ('stomach_food', 'stomach_drink'));

INSERT IGNORE INTO item_family_attribute_defaults (family_id, item_type_id, attribute_id, attribute_value, attribute_value_max, attribute_order, attribute_type)
SELECT 6, id, attribute_id, value, '', 8, 0 FROM plain_food;

-- What is in the world: whatever of these types has no filling yet.
INSERT INTO item_attributes (item_id, attribute_id, `value`, `order`)
SELECT i.id, d.attribute_id, d.attribute_value, d.attribute_order
  FROM items i
  JOIN item_types t ON t.id = i.item_type AND t.object_string RLIKE '^object/tangible/food/(crafted/|foraged/)?shared_'
  JOIN item_family_attribute_defaults d ON d.family_id = 6 AND d.item_type_id = t.id
  JOIN attributes a ON a.id = d.attribute_id AND a.name IN ('stomach_food', 'stomach_drink')
  LEFT JOIN item_attributes v ON v.item_id = i.id AND v.attribute_id IN (SELECT id FROM attributes WHERE name IN ('stomach_food', 'stomach_drink'))
 WHERE v.id IS NULL;

DROP TEMPORARY TABLE IF EXISTS plain_food;
