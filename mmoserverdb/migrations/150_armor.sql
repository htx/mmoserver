-- What each suit of armour protects from (docs/COMBAT.md, "Worn armour"). Until now
-- all pieces had "-" for every damage type, and nothing read them.
--
-- Run it with the new ZoneServer, which reads the values and writes those of crafted
-- pieces; the zones read the items when a player logs in. It also fills the pieces
-- the players have: with the suit's values, or with the crafted ones the piece
-- carries under the crafting names. Safe to run twice.
USE swganh;

-- One row for each suit; the first pattern that fits a piece counts.
--   base      the effectiveness for every damage type without a number of its own, in %
--   kinetic.. NULL: the base; 0: vulnerable, no protection at all; else the special
--             protection against this type, in %
-- An empty base: the piece protects from nothing (belts, bandoliers).
-- All of it is vulnerable to lightsabers (swganh wiki, Armor Resistances, oldid 32229).
DROP TEMPORARY TABLE IF EXISTS armor_suits;
CREATE TEMPORARY TABLE armor_suits (
  id TINYINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
  pattern VARCHAR(80) NOT NULL,
  base TINYINT UNSIGNED NULL,
  kinetic TINYINT UNSIGNED NULL, energy TINYINT UNSIGNED NULL, blast TINYINT UNSIGNED NULL, stun TINYINT UNSIGNED NULL,
  heat TINYINT UNSIGNED NULL, cold TINYINT UNSIGNED NULL, acid TINYINT UNSIGNED NULL, electrical TINYINT UNSIGNED NULL
);

-- No armour, whatever the name (the wiki's page for the belts and the bandolier; the
-- others: reconstructed).
INSERT INTO armor_suits (pattern, base) VALUES
  ('%belt.iff', NULL), ('%bandolier%', NULL), ('%/shared_armor_marine_backpack.iff', NULL),
  -- "has not stats and it isn't armor because as a Jedi, I can wear it" ("Guide:
  -- Lithitanium Carbine, Lith Rifle, Marauder Armor Chest Plate...", the official
  -- forums, 2005)
  ('%/shared_armor_marauder_s02_chest_plate_quest.iff', NULL);

-- An Empire Divided, p. 394 (mmoserverdb/reference/prima_ed/armor.csv), whose
-- vulnerabilities the wiki's page confirms where it has the suit.
INSERT INTO armor_suits (pattern, base, kinetic, energy, blast, stun, heat, cold, acid, electrical) VALUES
  ('%/armor/chitin/%',     15,   25, NULL, NULL, 0,    0,    0, NULL,    0),
  ('%/armor/padded/%',     15, NULL, NULL,   25, 0,    0, NULL,    0, NULL),
  ('%/armor/ubese/%',      15,   20, NULL, NULL, 0,    0,    0, NULL, NULL),
  ('%/armor/zam/%',        10, NULL,    0,    5, 0,   20, NULL,    0, NULL),
  ('%/armor/marauder/%',   15,   25, NULL, NULL, 0, NULL,    0, NULL,    0),
  ('%/armor/marine/%',     30, NULL, NULL, NULL, 0,    0, NULL,    0, NULL),
  -- the wiki has electricity as its special protection, the guide only the number
  ('%/armor/composite/%',  20, NULL, NULL, NULL, 0, NULL, NULL, NULL,   20),
  -- "vulnerable to Stun, Lightsaber, Electricity, and Cold" ("Death Watch for Dummies
  -- v. 2.2", Rhoubhe, 2004); the guide of 2003 still had electricity
  ('%/armor/mandalorian/%', 25, NULL, NULL,  35, 0, NULL,    0, NULL,    0),
  -- energy, and nothing against the five others in the guide; the wiki and "The
  -- Complete Guide to Armor and Armorcrafting" (JaatoWaals, 6 April 2004) have no
  -- vulnerabilities
  ('%/armor/tantel/%',     10, NULL,   20, NULL, NULL, NULL, NULL, NULL, NULL),
  -- the wiki's pages have these three as the ones they are made like
  ('%/armor/ithorian_defender/%', 15, NULL, NULL, 25, 0,  0, NULL,    0, NULL),
  ('%/armor/ithorian_guardian/%', 15,   25, NULL, NULL, 0, 0,   0, NULL,    0),
  ('%/armor/ithorian_sentinel/%', 20, NULL, NULL, NULL, 0, NULL, NULL, NULL, 20);

-- Reinforced: 30%, "except kinetic which is 45%" (Jedi_Jet in "New NPC quests and
-- goodies", 12 February 2004). The plain suit after the list of a player ("Imperial
-- Perk List", MichaelF77, Allakhazam, 2003), with which the "Commando Guide" agrees;
-- An Empire Divided has heat and acid for cold and electricity.
INSERT INTO armor_suits (pattern, base, kinetic, energy, blast, stun, heat, cold, acid, electrical) VALUES
  ('%/armor/stormtrooper/%quest.iff', 30, 45, NULL, NULL, 0, 0, NULL, 0, NULL),
  ('%/armor/stormtrooper/%',          30, NULL, NULL, NULL, 0, 0, NULL, 0, NULL);

-- The protections and vulnerabilities as the wiki's page and the "Complete Guide" have
-- them; the numbers are reconstructed, after the suits with the same crafting ranges.
INSERT INTO armor_suits (pattern, base, kinetic, energy, blast, stun, heat, cold, acid, electrical) VALUES
  ('%/armor/kashyyykian_black_mtn/%',  15, 20, NULL, NULL, 0,    0,    0, NULL, NULL),
  ('%/armor/kashyyykian_ceremonial/%', 15, 25, NULL, NULL, 0, NULL, NULL,    0, NULL),
  ('%/armor/kashyyykian_hunting/%',    20, 20, NULL, NULL, 0, NULL, NULL, NULL, NULL),
  ('%/armor/ris/%',                    20, 25, NULL, NULL, 0, NULL, NULL,    0, NULL),
  -- "no Special Protections and is Vulnerable to Heat, Acid, and Stun", 11 to 90%
  -- ("Mandalorian Armor, facts or fiction", SonGouki, 18 May 2004)
  ('%/armor/bounty_hunter/%',          20, NULL, NULL, NULL, 0, 0, NULL, 0, NULL),
  -- No source has the Nightsisters' and the Singing Mountain Clan's pieces.
  ('%/shared_armor_smc_%',             15, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL),
  ('%/armor/nightsister/%',            15, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL);

-- An Empire Divided again; after the clan's bicep, which is among the bone pieces.
INSERT INTO armor_suits (pattern, base, kinetic, energy, blast, stun, heat, cold, acid, electrical) VALUES
  ('%/armor/bone/%',       10,    0,   20,    0, 0,    0,    0,    0, NULL);

DROP TEMPORARY TABLE IF EXISTS armor_pieces;
CREATE TEMPORARY TABLE armor_pieces (
  item_type INT UNSIGNED NOT NULL PRIMARY KEY,
  suit TINYINT UNSIGNED NOT NULL
) AS
SELECT t.id AS item_type, MIN(s.id) AS suit
  FROM item_types t
  JOIN armor_suits s ON t.object_string LIKE s.pattern
 WHERE t.object_string LIKE 'object/tangible/wearables/armor/%'
   -- worn under the armour
   AND t.object_string NOT LIKE '%/shared_armor_ubese_shirt.iff'
 GROUP BY t.id;

DROP TEMPORARY TABLE IF EXISTS armor_kinds;
CREATE TEMPORARY TABLE armor_kinds (id TINYINT UNSIGNED NOT NULL, kind VARCHAR(40) NOT NULL PRIMARY KEY);
INSERT INTO armor_kinds VALUES (0, 'kinetic'), (1, 'energy'), (2, 'blast'), (3, 'stun'), (4, 'elemental_heat'),
  (5, 'elemental_cold'), (6, 'elemental_acid'), (7, 'elemental_electrical'), (8, 'restraint');

-- The one line a piece has for each damage type: under effectiveness, special
-- protection or vulnerability. The latter shows "-". And where it stands in the list.
DROP TEMPORARY TABLE IF EXISTS armor_lines;
CREATE TEMPORARY TABLE armor_lines (
  item_type INT UNSIGNED NOT NULL,
  attribute_id INT UNSIGNED NOT NULL,
  category VARCHAR(40) NOT NULL,
  value VARCHAR(16) NOT NULL,
  position TINYINT UNSIGNED NOT NULL,
  PRIMARY KEY (item_type, attribute_id)
) AS
SELECT l.item_type, a.id AS attribute_id, l.category, l.value,
       l.id + CASE l.category WHEN 'cat_armor_special_protection' THEN 6 WHEN 'cat_armor_effectiveness' THEN 15 ELSE 24 END AS position
  FROM (
    SELECT n.item_type, n.id, n.kind,
           CASE WHEN n.own = 0 THEN 'cat_armor_vulnerability'
                WHEN n.own > 0 THEN 'cat_armor_special_protection'
                ELSE 'cat_armor_effectiveness' END AS category,
           IF(n.own = 0, '-', CONCAT(COALESCE(n.own, n.base), '.0%')) AS value
      FROM (
        SELECT p.item_type, k.id, k.kind, s.base,
               CASE k.kind WHEN 'kinetic' THEN s.kinetic WHEN 'energy' THEN s.energy WHEN 'blast' THEN s.blast
                           WHEN 'stun' THEN s.stun WHEN 'elemental_heat' THEN s.heat WHEN 'elemental_cold' THEN s.cold
                           WHEN 'elemental_acid' THEN s.acid WHEN 'elemental_electrical' THEN s.electrical
                           ELSE 0 END AS own
          FROM armor_pieces p
          JOIN armor_suits s ON s.id = p.suit AND s.base IS NOT NULL
          CROSS JOIN armor_kinds k) n) l
  JOIN attributes a ON a.name = CONCAT(l.category, '.armor_eff_', l.kind);

DROP TEMPORARY TABLE IF EXISTS armor_attributes;
CREATE TEMPORARY TABLE armor_attributes (attribute_id INT UNSIGNED NOT NULL PRIMARY KEY)
  SELECT id AS attribute_id FROM attributes
   WHERE name LIKE 'cat\_armor\_effectiveness.%' OR name LIKE 'cat\_armor\_special\_protection.%'
      OR name LIKE 'cat\_armor\_vulnerability.%';

-- Some pieces had no lines at all (Ubese pants): what is missing is added below, with
-- the rating and the encumbrances.
INSERT INTO armor_lines (item_type, attribute_id, category, value, position)
SELECT p.item_type, a.id, SUBSTRING_INDEX(a.name, '.', 1), '-',
       CASE a.name WHEN 'armor_rating' THEN 5 WHEN 'cat_armor_encumbrance.armor_health_encumbrance' THEN 33
                   WHEN 'cat_armor_encumbrance.armor_action_encumbrance' THEN 34 ELSE 35 END
  FROM armor_pieces p
  JOIN armor_suits s ON s.id = p.suit AND s.base IS NOT NULL
  JOIN attributes a ON a.name IN ('armor_rating', 'cat_armor_encumbrance.armor_health_encumbrance',
    'cat_armor_encumbrance.armor_action_encumbrance', 'cat_armor_encumbrance.armor_mind_encumbrance');

SET @rating = (SELECT id FROM attributes WHERE name = 'armor_rating');
SET @condition = (SELECT id FROM attributes WHERE name = 'condition');

-- New pieces. "All player armor" is light (the "Complete Guide"; An Empire Divided,
-- p. 388).
DELETE d FROM item_family_attribute_defaults d
  JOIN armor_pieces p ON p.item_type = d.item_type_id
  JOIN armor_attributes x ON x.attribute_id = d.attribute_id
  LEFT JOIN armor_lines l ON l.item_type = d.item_type_id AND l.attribute_id = d.attribute_id
 WHERE l.item_type IS NULL;
UPDATE item_family_attribute_defaults d
  JOIN armor_lines l ON l.item_type = d.item_type_id AND l.attribute_id = d.attribute_id
   SET d.attribute_value = l.value;
INSERT INTO item_family_attribute_defaults (family_id, item_type_id, attribute_id, attribute_value, attribute_value_max, attribute_order, attribute_type)
SELECT 7, l.item_type, l.attribute_id, l.value, '', l.position, 0
  FROM armor_lines l
  LEFT JOIN item_family_attribute_defaults d ON d.family_id = 7 AND d.item_type_id = l.item_type AND d.attribute_id = l.attribute_id
 WHERE d.item_type_id IS NULL;
UPDATE item_family_attribute_defaults d
  JOIN armor_pieces p ON p.item_type = d.item_type_id
  JOIN armor_suits s ON s.id = p.suit
   SET d.attribute_value = IF(s.base IS NULL, 'None', 'Light')
 WHERE d.attribute_id = @rating;
-- The bone chest plate alone had 1/1, others nothing: the object's own condition.
UPDATE item_family_attribute_defaults d
  JOIN armor_pieces p ON p.item_type = d.item_type_id
   SET d.attribute_value = '###/###'
 WHERE d.attribute_id = @condition AND d.attribute_value IN ('', '1/1');

-- The pieces there are.
DELETE ia FROM item_attributes ia
  JOIN items i ON i.id = ia.item_id
  JOIN armor_pieces p ON p.item_type = i.item_type
  JOIN armor_attributes x ON x.attribute_id = ia.attribute_id
  LEFT JOIN armor_lines l ON l.item_type = i.item_type AND l.attribute_id = ia.attribute_id
 WHERE l.item_type IS NULL;
UPDATE item_attributes ia
  JOIN items i ON i.id = ia.item_id
  JOIN armor_lines l ON l.item_type = i.item_type AND l.attribute_id = ia.attribute_id
   SET ia.value = l.value
 WHERE ia.value IN ('', '-');
INSERT INTO item_attributes (item_id, attribute_id, value, `order`)
SELECT i.id, l.attribute_id, l.value, l.position
  FROM items i
  JOIN armor_lines l ON l.item_type = i.item_type
  LEFT JOIN item_attributes ia ON ia.item_id = i.id AND ia.attribute_id = l.attribute_id
 WHERE ia.item_id IS NULL;
UPDATE item_attributes ia
  JOIN items i ON i.id = ia.item_id
  JOIN armor_pieces p ON p.item_type = i.item_type
  JOIN armor_suits s ON s.id = p.suit
   SET ia.value = IF(s.base IS NULL, 'None', 'Light')
 WHERE ia.attribute_id = @rating;
UPDATE item_attributes ia
  JOIN items i ON i.id = ia.item_id
  JOIN armor_pieces p ON p.item_type = i.item_type
   SET ia.value = '###/###'
 WHERE ia.attribute_id = @condition AND ia.value IN ('', '1/1');

-- Pieces crafted before this carry their values under the crafting names
-- (KNOWN_ISSUES #41): what the zone does now when a piece is finished
-- (CraftingSession::_applyCraftedArmor). The encumbrances were experimented upwards;
-- they stay as they came out. Bone leggings came out without effectiveness (below):
-- they keep the suit's.
DROP TEMPORARY TABLE IF EXISTS armor_crafted;
CREATE TEMPORARY TABLE armor_crafted (item_id BIGINT UNSIGNED NOT NULL PRIMARY KEY) AS
SELECT i.id AS item_id,
       MAX(IF(a.name = 'armor_effectiveness', CAST(ia.value AS DECIMAL(9,2)), 0)) AS base,
       MAX(IF(a.name = 'armor_special_effectiveness', CAST(ia.value AS DECIMAL(9,2)), 0)) AS special,
       MAX(IF(a.name IN ('armor_integrity', 'armorintegrity'), CAST(ia.value AS DECIMAL(9,2)), 0)) AS integrity,
       MAX(IF(a.name = 'armor_health_encumbrance', CAST(ia.value AS DECIMAL(9,2)), 0)) AS health,
       MAX(IF(a.name = 'armor_action_encumbrance', CAST(ia.value AS DECIMAL(9,2)), 0)) AS action,
       MAX(IF(a.name = 'armor_mind_encumbrance', CAST(ia.value AS DECIMAL(9,2)), 0)) AS mind
  FROM items i
  JOIN armor_pieces p ON p.item_type = i.item_type
  JOIN item_attributes ia ON ia.item_id = i.id
  JOIN attributes a ON a.id = ia.attribute_id
 GROUP BY i.id
HAVING SUM(a.name = 'armor_effectiveness') > 0;

UPDATE item_attributes ia
  JOIN armor_crafted c ON c.item_id = ia.item_id
  JOIN items i ON i.id = ia.item_id
  JOIN armor_lines l ON l.item_type = i.item_type AND l.attribute_id = ia.attribute_id
   SET ia.value = CONCAT(FORMAT(LEAST(80, IF(l.category = 'cat_armor_special_protection' AND c.special > 0, c.special, c.base)), 1), '%')
 WHERE l.category IN ('cat_armor_special_protection', 'cat_armor_effectiveness')
   AND IF(l.category = 'cat_armor_special_protection' AND c.special > 0, c.special, c.base) > 0;
-- Ubese pants have no line for the condition.
INSERT INTO item_attributes (item_id, attribute_id, value, `order`)
SELECT c.item_id, @condition, '', 0
  FROM armor_crafted c
  LEFT JOIN item_attributes ia ON ia.item_id = c.item_id AND ia.attribute_id = @condition
 WHERE ia.item_id IS NULL AND c.integrity > 0;
UPDATE item_attributes ia
  JOIN armor_crafted c ON c.item_id = ia.item_id
   SET ia.value = CONCAT(ROUND(c.integrity), '/', ROUND(c.integrity))
 WHERE ia.attribute_id = @condition AND c.integrity > 0;
UPDATE item_attributes ia
  JOIN armor_crafted c ON c.item_id = ia.item_id
  JOIN attributes a ON a.id = ia.attribute_id
   SET ia.value = CASE a.name WHEN 'cat_armor_encumbrance.armor_health_encumbrance' THEN ROUND(c.health)
                              WHEN 'cat_armor_encumbrance.armor_action_encumbrance' THEN ROUND(c.action)
                              ELSE ROUND(c.mind) END
 WHERE a.name IN ('cat_armor_encumbrance.armor_health_encumbrance', 'cat_armor_encumbrance.armor_action_encumbrance',
                  'cat_armor_encumbrance.armor_mind_encumbrance');
DELETE ia FROM item_attributes ia
  JOIN armor_crafted c ON c.item_id = ia.item_id
  JOIN attributes a ON a.id = ia.attribute_id
 WHERE a.name IN ('armor_effectiveness', 'armor_special_effectiveness', 'armor_integrity', 'armorintegrity', 'armor_special_integrity',
                  'hit_points', 'armor_health_encumbrance', 'armor_action_encumbrance', 'armor_mind_encumbrance');

-- The padded helmet took the slot of the mission bag, which made the player's missions
-- go: hat, eyes and mouth, as in the client's data (helmet_closed_full).
UPDATE item_types SET equipSlots = 34734080
 WHERE object_string = 'object/tangible/wearables/armor/padded/shared_armor_padded_s01_helmet.iff';

-- Slips in the crafting data that would show now. The Ithorian Sentinel chest
-- plate had its integrity as a second mind encumbrance of 30000 to 50000, Mabari boots
-- under another name; the left padded bicep lost integrity through experimenting; bone
-- leggings had no effectiveness; the right chitin bicep had a mind encumbrance of up to
-- 916. The values are those of the suits' other pieces.
UPDATE draft_craft_item_attribute_link
   SET item_attribute = (SELECT id FROM attributes WHERE name = 'armor_integrity')
 WHERE list_id = 3373 AND attribute_min = 30000 AND attribute_max = 50000;
UPDATE draft_craft_item_attribute_link SET attribute_max = 31250
 WHERE list_id = 3251 AND attribute_min = 18750 AND attribute_max = 13250;
UPDATE draft_craft_item_attribute_link SET attribute_min = 5, attribute_max = 20
 WHERE list_id = 2396 AND attribute_min = 0 AND attribute_max = 0
   AND item_attribute = (SELECT id FROM attributes WHERE name = 'armor_effectiveness');
UPDATE draft_craft_item_attribute_link
   SET item_attribute = (SELECT id FROM attributes WHERE name = 'armor_integrity')
 WHERE list_id = 229 AND item_attribute = (SELECT id FROM attributes WHERE name = 'armorintegrity');
UPDATE draft_craft_item_attribute_link SET attribute_min = 9, attribute_max = 16
 WHERE list_id = 2853 AND attribute_min = 916 AND attribute_max = 0;
