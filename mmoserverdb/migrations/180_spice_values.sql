-- What the seventeen spices give and for how long (KNOWN_ISSUES #120, docs/SPICE.md).
--
-- Run it together with the new ZoneServer and its scripts: older ones refuse spice. What is
-- in the world already is put right too. Safe to run twice.
--
-- Values: the swganh wiki's Using Spice. They are the same for everybody's spice: "Spices
-- ... have no experimentation available to them", it "was removed by the developers due to
-- spice crafting experimentation having no purpose" (the wiki's Spice Crafting and Thruster
-- Head). `duration` is in seconds; how long the downer is follows from it (rules.cs).
USE swganh;

DROP TEMPORARY TABLE IF EXISTS spice_values, spice_rows;

CREATE TEMPORARY TABLE spice_values (
  spice VARCHAR(64) NOT NULL PRIMARY KEY,   -- as its files are called
  health INT, strength INT, constitution INT, action INT, quickness INT, stamina INT, mind INT, focus INT, willpower INT,
  duration INT NOT NULL
) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci;

INSERT INTO spice_values VALUES
  ('spice_grey_gabaki',                NULL, NULL, NULL, NULL, NULL, NULL, NULL,  500, NULL, 500),
  ('spice_scramjet',                   NULL,  300, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 700),
  ('spice_shadowpaw',                  NULL, -100, NULL,  250,  250, NULL, NULL, NULL, NULL, 600),
  ('spice_giggledust',                 NULL, NULL, NULL,  300,  300, NULL, NULL, -100, NULL, 600),
  ('spice_sweetblossom',                100, NULL,  600, -100, -100, NULL, NULL, -200, NULL, 600),
  ('spice_yarrock',                    NULL, NULL, NULL, NULL, NULL, NULL,  200,  100,  100, 600),
  ('spice_pyrepenol',                  NULL,  300, NULL, NULL, -100, NULL, NULL,  -50, NULL, 600),
  ('spice_sedative_h4b',                400, NULL,  300, NULL, NULL, NULL, -100, -100, NULL, 600),
  ('spice_droid_lube',                  250,  250,  250, NULL, NULL, NULL, NULL, NULL, NULL, 600),
  ('spice_crash_n_burn',               NULL, NULL, NULL, -200, -200, NULL,  400,  200, NULL, 600),
  ('spice_gunjack',                    NULL,  500, NULL, NULL, -200, NULL, NULL, -100, NULL, 600),
  ('spice_thruster_head',              NULL, NULL, NULL, NULL, NULL, NULL,  600,  200, NULL, 400),
  ('spice_booster_blue',               NULL, NULL, NULL,  400,  400, NULL, NULL, NULL, NULL, 600),
  ('spice_muon_gold',                  NULL, NULL, NULL, NULL, NULL, NULL,  500,  500,  500, 600),
  ('spice_neutron_pixey',              1000,  200,  200,  500,   50,   50, NULL, NULL, NULL, 800),
  -- the two looted ones have two templates each
  ('spice_kliknik_boost',              NULL,  500, NULL,  100,  700,  100, NULL,  500, NULL, 240),
  ('bio_kliknik_fortitude_boost',      NULL,  500, NULL,  100,  700,  100, NULL,  500, NULL, 240),
  ('spice_kwi_boost',                   100, NULL,  900,  100, NULL,  900,  100, NULL,  900,  60),
  ('bio_kwi_adrenal_boost',             100, NULL,  900,  100, NULL,  900,  100, NULL,  900,  60);

-- Row by row, as items have them; "Attribute Modifiers: ... the total number of statistics
-- that the item is offering buffs for" (wiki, Crafting Spice).
CREATE TEMPORARY TABLE spice_rows (item_type INT UNSIGNED NOT NULL, attribute_id INT NOT NULL, value VARCHAR(16) NOT NULL, place INT NOT NULL,
  PRIMARY KEY (item_type, attribute_id)) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci
SELECT t.id AS item_type, a.id AS attribute_id,
       CAST(CASE a.name
         WHEN 'attr_health' THEN v.health WHEN 'attr_strength' THEN v.strength WHEN 'attr_constitution' THEN v.constitution
         WHEN 'attr_action' THEN v.action WHEN 'attr_quickness' THEN v.quickness WHEN 'attr_stamina' THEN v.stamina
         WHEN 'attr_mind' THEN v.mind WHEN 'attr_focus' THEN v.focus WHEN 'attr_willpower' THEN v.willpower
         WHEN 'duration' THEN v.duration
         ELSE (v.health IS NOT NULL) + (v.strength IS NOT NULL) + (v.constitution IS NOT NULL) + (v.action IS NOT NULL) + (v.quickness IS NOT NULL)
            + (v.stamina IS NOT NULL) + (v.mind IS NOT NULL) + (v.focus IS NOT NULL) + (v.willpower IS NOT NULL) END AS CHAR) AS value,
       CASE a.name WHEN 'duration' THEN 9 WHEN 'attribmods' THEN 10 WHEN 'attr_health' THEN 11 WHEN 'attr_strength' THEN 12
         WHEN 'attr_constitution' THEN 13 WHEN 'attr_action' THEN 14 WHEN 'attr_quickness' THEN 15 WHEN 'attr_stamina' THEN 16
         WHEN 'attr_mind' THEN 17 WHEN 'attr_focus' THEN 18 ELSE 19 END AS place
  FROM spice_values v
  JOIN item_types t ON t.object_string IN (CONCAT('object/tangible/food/spice/shared_', v.spice, '.iff'),
                                           CONCAT('object/tangible/food/creature_bio_effects/shared_', v.spice, '.iff'))
  JOIN attributes a ON a.name IN ('attr_health', 'attr_strength', 'attr_constitution', 'attr_action', 'attr_quickness', 'attr_stamina',
                                  'attr_mind', 'attr_focus', 'attr_willpower', 'duration', 'attribmods')
HAVING value IS NOT NULL;

-- As it is created, by crafting too.
REPLACE INTO item_family_attribute_defaults (family_id, item_type_id, attribute_id, attribute_value, attribute_value_max, attribute_order, attribute_type)
SELECT 6, item_type, attribute_id, value, '', place, 0 FROM spice_rows;

-- What is in the world.
UPDATE item_attributes v
  JOIN items i ON i.id = v.item_id
  JOIN spice_rows r ON r.item_type = i.item_type AND r.attribute_id = v.attribute_id
   SET v.`value` = r.value, v.`order` = r.place;

INSERT INTO item_attributes (item_id, attribute_id, `value`, `order`)
SELECT i.id, r.attribute_id, r.value, r.place
  FROM items i
  JOIN spice_rows r ON r.item_type = i.item_type
  LEFT JOIN item_attributes v ON v.item_id = i.id AND v.attribute_id = r.attribute_id
 WHERE v.id IS NULL;

-- "Required Tool: Generic Crafting Tool. Crafting Tool Tab: Food" (wiki, Thruster Head and
-- Crash n' Burn). They were with the chemicals, which only the food and chemical tool makes.
UPDATE draft_schematics SET subCategory = 4 WHERE object_string LIKE 'object/draft_schematic/spices/%';

-- Nothing about them can be experimented on. All but Grey Gabaki had one line for it, a "Unit
-- Integrity" from 1000 to 1000, and the spice has shown it since.
DELETE b FROM draft_craft_batches b
  JOIN draft_weights w ON w.craft_batch_id = b.id
  JOIN draft_schematics s ON s.weightsbatch_id = w.id
 WHERE s.object_string LIKE 'object/draft_schematic/spices/%';

DELETE v FROM item_attributes v
  JOIN items i ON i.id = v.item_id
  JOIN item_types t ON t.id = i.item_type AND t.object_string LIKE 'object/tangible/food/spice/%'
  JOIN attributes a ON a.id = v.attribute_id AND a.name = 'hitpoints';

DROP TEMPORARY TABLE IF EXISTS spice_values, spice_rows;
