-- Harvesters and generators get rates and hoppers by their size (KNOWN_ISSUES #31).
--
-- Run it with the servers stopped, or restart the zones right after it,
-- together with the new ZoneServer: the old one digs at 3 whatever is written
-- here. Safe to run twice.
--
-- A deed says examine_extractionrate (362, "Base Extraction Rate") and
-- examine_hoppersize (381, "Storage Capacity"). Every deed said 3 and 3000.
-- What was crafted went into two other attributes, extractrate (397) and
-- hoppersize (473), which nobody read, and the part's rate wasn't added.

-- Hoppers hold up to 150,000 now. A FLOAT has steps of 1/64 there, which would
-- swallow part of what a slow harvester digs in a minute.
ALTER TABLE swganh.harvester_resources MODIFY quantity DOUBLE NOT NULL;

USE swganh;

SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='STRICT_TRANS_TABLES,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION';

-- What a deed that nobody crafted gets, and one without experiments at least:
-- the lowest values of its own schematic (draft_craft_item_attribute_link),
-- and for the rate those of the part it is made with (part). Crafted ones go up
-- to 5 (small), 6 + 5 (medium), 7 + 7 (heavy), 10 (wind), 15 (solar) and
-- 12 + 7 (fusion): the highest base rates in players' guides (SWGCraft:
-- 5, 11, 14, 10, 15 and 19).
DROP TEMPORARY TABLE IF EXISTS tmp_harvester_sizes;
CREATE TEMPORARY TABLE tmp_harvester_sizes (
  deed INT UNSIGNED NOT NULL PRIMARY KEY,
  own DOUBLE NOT NULL,
  part DOUBLE NOT NULL,
  hopper DOUBLE NOT NULL
) ENGINE=InnoDB;
INSERT INTO tmp_harvester_sizes (deed, own, part, hopper) VALUES
(1594, 6, 2, 100000), -- fusion generator, with an ore mining unit
(1595, 6, 0, 50000),  -- solar generator
(1596, 4, 0, 25000),  -- wind generator
(1601, 1, 0, 25000),  -- flora: small
(1603, 2, 1, 50000),  --        medium, with a harvesting mechanism
(1602, 3, 2, 100000), --        heavy, with heavy harvesting mechanisms
(1604, 1, 0, 25000),  -- gas: small
(1606, 2, 1, 50000),  --      medium, with a fluidic drilling pumping unit
(1605, 3, 2, 100000), --      heavy, with turbo fluidic drilling pumping units
(1607, 1, 0, 25000),  -- chemical, the same
(1609, 2, 1, 50000),
(1608, 3, 2, 100000),
(1610, 1, 0, 25000),  -- moisture, the same
(1612, 2, 1, 50000),
(1611, 3, 2, 100000),
(1614, 1, 0, 25000),  -- mineral: small
(1615, 2, 1, 50000),  --          medium, with a light ore mining unit
(1613, 3, 2, 100000); --          heavy, with ore mining units

START TRANSACTION;

-- The deeds for the heavy and the medium gas and chemical harvester placed each
-- other's building: the heavy one had the medium one's power, maintenance and
-- lots. The client's texts name both the deeds and the buildings.
-- The deeds change rows, not the buildings: the zone places the building whose
-- type is the row's id, and takes name, model and lots from StructureType, so
-- the two have to stay the same.
UPDATE structure_deed_data SET StructureType = id,
    DeedType = CASE id
      WHEN 52 THEN 1606  -- Natural Gas Processor
      WHEN 53 THEN 1605  -- Heavy Natural Gas Processor
      WHEN 55 THEN 1609  -- Chemical Extractor
      WHEN 56 THEN 1608  -- Deep Crust Chemical Extractor
    END
  WHERE id IN (52, 53, 55, 56);

-- ---------------------------------------------------------------- Schematics

-- Two typing errors: the four other small harvesters and the wind generator
-- have 25,000, the four other medium ones and the solar generator 75,000.
UPDATE draft_craft_item_attribute_link k
  INNER JOIN draft_craft_batches b ON (b.list_id = k.list_id)
  INNER JOIN draft_schematics ds ON (ds.weightsbatch_id = b.id)
  SET k.attribute_min = 25000
  WHERE ds.object_string = 'object/draft_schematic/structure/installation_mining_gas_light.iff'
    AND k.item_attribute IN (381, 473) AND k.attribute_min = 2500;
UPDATE draft_craft_item_attribute_link k
  INNER JOIN draft_craft_batches b ON (b.list_id = k.list_id)
  INNER JOIN draft_schematics ds ON (ds.weightsbatch_id = b.id)
  SET k.attribute_max = 75000
  WHERE ds.object_string = 'object/draft_schematic/structure/installation_mining_liquid_vapor.iff'
    AND k.item_attribute IN (381, 473) AND k.attribute_max = 70000;

-- Two more in what the hopper's size depends on. It is one part malleability
-- (6) and two parts unit toughness (10): so the swganh wiki (33% and 66%), what
-- the client is told for both (draft_experiment_lists), and all the other
-- harvesters and generators. The heavy mineral harvester had two parts
-- malleability and one part shock resistance (9), the small flora harvester one
-- part of each.
UPDATE draft_craft_attribute_weights w
  INNER JOIN draft_craft_batches b ON (b.list_id = w.id)
  INNER JOIN draft_craft_item_attribute_link k ON (k.list_id = b.list_id AND k.item_attribute IN (381, 473))
  INNER JOIN draft_schematics ds ON (ds.weightsbatch_id = b.id)
  SET w.type = 10, w.distribution = 2
  WHERE (ds.object_string = 'object/draft_schematic/structure/installation_mining_ore_heavy.iff'
      AND w.type = 9 AND w.distribution = 1)
    OR (ds.object_string = 'object/draft_schematic/structure/installation_mining_organic_flora_light.iff'
      AND w.type = 10 AND w.distribution = 1);
UPDATE draft_craft_attribute_weights w
  INNER JOIN draft_craft_batches b ON (b.list_id = w.id)
  INNER JOIN draft_craft_item_attribute_link k ON (k.list_id = b.list_id AND k.item_attribute IN (381, 473))
  INNER JOIN draft_schematics ds ON (ds.weightsbatch_id = b.id)
  SET w.distribution = 1
  WHERE ds.object_string = 'object/draft_schematic/structure/installation_mining_ore_heavy.iff'
    AND w.type = 6 AND w.distribution = 2;

-- Crafting and experimenting set the deed's own rate and hopper. The parts keep
-- extractrate, and the factories hoppersize: nothing uses a factory's.
UPDATE draft_craft_item_attribute_link k
  INNER JOIN draft_craft_batches b ON (b.list_id = k.list_id)
  INNER JOIN draft_schematics ds ON (ds.weightsbatch_id = b.id)
  SET k.item_attribute = IF(k.item_attribute = 397, 362, 381)
  WHERE (ds.object_string LIKE 'object/draft_schematic/structure/installation_mining_%'
      OR ds.object_string LIKE 'object/draft_schematic/structure/installation_generator_%')
    AND k.item_attribute IN (397, 473);

-- The part's extraction rate is added to the harvester's (swganh wiki, "Heavy
-- Harvester Crafting (Game Mechanics)", oldid 53309), as a stimpack gets its
-- component's power. Two parts in one slot count once.
INSERT INTO draft_schematic_attribute_manipulation (Draft_Schematic, Attribute, AffectedAttribute, Manipulation, list_id)
  SELECT ds.weightsbatch_id, 397, '362', 1, k.list_id
  FROM draft_schematics ds
    INNER JOIN draft_craft_batches b ON (b.id = ds.weightsbatch_id)
    INNER JOIN draft_craft_item_attribute_link k ON (k.list_id = b.list_id AND k.item_attribute = 362)
  WHERE ds.object_string IN (
      'object/draft_schematic/structure/installation_generator_fusion.iff',
      'object/draft_schematic/structure/installation_mining_gas.iff',
      'object/draft_schematic/structure/installation_mining_gas_heavy.iff',
      'object/draft_schematic/structure/installation_mining_liquid.iff',
      'object/draft_schematic/structure/installation_mining_liquid_heavy.iff',
      'object/draft_schematic/structure/installation_mining_liquid_vapor.iff',
      'object/draft_schematic/structure/installation_mining_liquid_vapor_heavy.iff',
      'object/draft_schematic/structure/installation_mining_ore.iff',
      'object/draft_schematic/structure/installation_mining_ore_heavy.iff',
      'object/draft_schematic/structure/installation_mining_organic_flora.iff',
      'object/draft_schematic/structure/installation_mining_organic_flora_heavy.iff')
    AND NOT EXISTS (SELECT 1 FROM draft_schematic_attribute_manipulation m
      WHERE m.Draft_Schematic = ds.weightsbatch_id AND m.Attribute = 397);

-- ----------------------------------------------------------------- New deeds

-- The generators' deeds had no rate, and that of the medium mineral harvester no
-- power: its structure got the hopper's 3,000, and redeeding lost what was left.
INSERT IGNORE INTO item_family_attribute_defaults
    (family_id, item_type_id, attribute_id, attribute_value, attribute_value_max, attribute_order, attribute_type)
  SELECT 15, z.deed, 362, '3', '', 6, 0 FROM tmp_harvester_sizes z;
INSERT IGNORE INTO item_family_attribute_defaults
    (family_id, item_type_id, attribute_id, attribute_value, attribute_value_max, attribute_order, attribute_type)
  VALUES (15, 1615, 384, '2000', '', 7, 0);

UPDATE item_family_attribute_defaults d INNER JOIN tmp_harvester_sizes z ON (z.deed = d.item_type_id)
  SET d.attribute_value = CAST(IF(d.attribute_id = 362, z.own + z.part, z.hopper) AS CHAR)
  WHERE d.family_id = 15 AND d.attribute_id IN (362, 381);

-- The same for structures, where a deed doesn't say.
INSERT INTO structure_attribute_defaults (structure_type, attribute_id, attribute_value, attribute_order)
  SELECT dd.StructureType, 362, '3', 4
  FROM structure_deed_data dd INNER JOIN tmp_harvester_sizes z ON (z.deed = dd.DeedType)
  WHERE NOT EXISTS (SELECT 1 FROM structure_attribute_defaults d WHERE d.structure_type = dd.StructureType AND d.attribute_id = 362);

UPDATE structure_attribute_defaults d
  INNER JOIN structure_deed_data dd ON (dd.StructureType = d.structure_type)
  INNER JOIN tmp_harvester_sizes z ON (z.deed = dd.DeedType)
  SET d.attribute_value = CAST(IF(d.attribute_id = 362, z.own + z.part, z.hopper) AS CHAR)
  WHERE d.attribute_id IN (362, 381);

-- ------------------------------------------------- Deeds and structures there are
--
-- Only what still says exactly '3' or '3000', or nothing, is changed, and only
-- upwards: nobody's harvester digs slower or holds less than before. So small
-- ones from before keep their 3. (Crafted values are written with decimals,
-- '3.00': they are left alone.)

-- Deeds, also those in structures, factory crates and factory schematics. What
-- was crafted counts, with the lowest rate of the part: what the part really
-- had isn't known any more.
DROP TEMPORARY TABLE IF EXISTS tmp_harvester_deeds;
CREATE TEMPORARY TABLE tmp_harvester_deeds (
  id BIGINT UNSIGNED NOT NULL PRIMARY KEY,
  rate DOUBLE NOT NULL,
  hopper DOUBLE NOT NULL
) ENGINE=InnoDB;
INSERT INTO tmp_harvester_deeds (id, rate, hopper)
  SELECT i.id,
    GREATEST(3, z.own + z.part, COALESCE(MAX(IF(a.attribute_id = 397, a.value + z.part, NULL)), 0)),
    GREATEST(3000, z.hopper, COALESCE(MAX(IF(a.attribute_id = 473, a.value + 0, NULL)), 0))
  FROM items i
    INNER JOIN tmp_harvester_sizes z ON (z.deed = i.item_type)
    LEFT JOIN item_attributes a ON (a.item_id = i.id AND a.attribute_id IN (397, 473))
  WHERE i.item_family = 15
  GROUP BY i.id, z.own, z.part, z.hopper;

UPDATE item_attributes a INNER JOIN tmp_harvester_deeds t ON (t.id = a.item_id)
  SET a.value = CAST(ROUND(t.rate, 2) AS CHAR) WHERE a.attribute_id = 362 AND a.value = '3';
UPDATE item_attributes a INNER JOIN tmp_harvester_deeds t ON (t.id = a.item_id)
  SET a.value = CAST(ROUND(t.hopper, 2) AS CHAR) WHERE a.attribute_id = 381 AND a.value = '3000';
INSERT INTO item_attributes (item_id, attribute_id, value, `order`)
  SELECT t.id, 362, CAST(ROUND(t.rate, 2) AS CHAR), 6 FROM tmp_harvester_deeds t
  WHERE NOT EXISTS (SELECT 1 FROM item_attributes a WHERE a.item_id = t.id AND a.attribute_id = 362);
INSERT INTO item_attributes (item_id, attribute_id, value, `order`)
  SELECT t.id, 381, CAST(ROUND(t.hopper, 2) AS CHAR), 5 FROM tmp_harvester_deeds t
  WHERE NOT EXISTS (SELECT 1 FROM item_attributes a WHERE a.item_id = t.id AND a.attribute_id = 381);
INSERT INTO item_attributes (item_id, attribute_id, value, `order`)
  SELECT i.id, 384, '2000', 7 FROM items i WHERE i.item_family = 15 AND i.item_type = 1615
    AND NOT EXISTS (SELECT 1 FROM item_attributes a WHERE a.item_id = i.id AND a.attribute_id = 384);
DELETE a FROM item_attributes a INNER JOIN tmp_harvester_deeds t ON (t.id = a.item_id)
  WHERE a.attribute_id IN (397, 473);

-- Structures: by their size, or by the deed in them if that says more.
DROP TEMPORARY TABLE IF EXISTS tmp_harvester_structures;
CREATE TEMPORARY TABLE tmp_harvester_structures (
  id BIGINT UNSIGNED NOT NULL PRIMARY KEY,
  rate DOUBLE NOT NULL,
  hopper DOUBLE NOT NULL
) ENGINE=InnoDB;
INSERT INTO tmp_harvester_structures (id, rate, hopper)
  SELECT s.ID,
    GREATEST(3, MAX(z.own + z.part), COALESCE(MAX(IF(a.attribute_id = 362, a.value + 0, NULL)), 0)),
    GREATEST(3000, MAX(z.hopper), COALESCE(MAX(IF(a.attribute_id = 381, a.value + 0, NULL)), 0))
  FROM structures s
    INNER JOIN structure_deed_data dd ON (dd.StructureType = s.type)
    INNER JOIN tmp_harvester_sizes z ON (z.deed = dd.DeedType)
    LEFT JOIN items i ON (i.parent_id = s.ID AND i.item_family = 15)
    LEFT JOIN item_attributes a ON (a.item_id = i.id AND a.attribute_id IN (362, 381))
  GROUP BY s.ID;

-- What digs already goes on with the new rate: it was 3 times the concentration.
UPDATE harvesters h INNER JOIN tmp_harvester_structures t ON (t.id = h.ID)
  LEFT JOIN structure_attributes a ON (a.structure_id = h.ID AND a.attribute_id = 362)
  SET h.rate = h.rate * t.rate / 3 WHERE a.id IS NULL OR a.value = '3';

UPDATE structure_attributes a INNER JOIN tmp_harvester_structures t ON (t.id = a.structure_id)
  SET a.value = CAST(ROUND(t.rate, 2) AS CHAR) WHERE a.attribute_id = 362 AND a.value = '3';
UPDATE structure_attributes a INNER JOIN tmp_harvester_structures t ON (t.id = a.structure_id)
  SET a.value = CAST(ROUND(t.hopper, 2) AS CHAR) WHERE a.attribute_id = 381 AND a.value = '3000';
INSERT INTO structure_attributes (structure_id, attribute_id, value, `order`)
  SELECT t.id, 362, CAST(ROUND(t.rate, 2) AS CHAR), 4 FROM tmp_harvester_structures t
  WHERE NOT EXISTS (SELECT 1 FROM structure_attributes a WHERE a.structure_id = t.id AND a.attribute_id = 362);
INSERT INTO structure_attributes (structure_id, attribute_id, value, `order`)
  SELECT t.id, 381, CAST(ROUND(t.hopper, 2) AS CHAR), 3 FROM tmp_harvester_structures t
  WHERE NOT EXISTS (SELECT 1 FROM structure_attributes a WHERE a.structure_id = t.id AND a.attribute_id = 381);

COMMIT;

DROP TEMPORARY TABLE tmp_harvester_structures;
DROP TEMPORARY TABLE tmp_harvester_deeds;
DROP TEMPORARY TABLE tmp_harvester_sizes;

-- A value the deed doesn't have comes from the structure type. It took the
-- value read before it, and left out those after it. The function is the one in
-- swganh/functions.
DROP FUNCTION IF EXISTS `sf_DefaultHarvesterCreate`;

DELIMITER $$

CREATE FUNCTION `sf_DefaultHarvesterCreate`(type_id INT(11),parent_id BIGINT(20),privateowner_id BIGINT(20),inPlanet INT,oX FLOAT,oY FLOAT,oZ FLOAT, oW FLOAT,inX FLOAT,inY FLOAT,inZ FLOAT,custom_name CHAR(255),deed_id BIGINT(20)) RETURNS bigint(20) SQL SECURITY INVOKER
BEGIN
        DECLARE tmpId BIGINT(20);

--
-- the condition value represents damage to the structure
--

        INSERT INTO structures VALUES (NULL,type_id,oX, oY, oZ, oW, inX, inY, inZ, custom_name, privateowner_id,0,0,inPlanet,0);

        SET tmpId = LAST_INSERT_ID();

        INSERT INTO harvesters VALUES (tmpId,0,0, 0.0, 0);

        INSERT INTO structure_admin_data VALUES (NULL,tmpId,privateowner_id,'ADMIN');

--
-- the deed's values (base extraction rate 362, hopper size 381, power and
-- maintenance), the structure type's for what the deed doesn't say
--

        INSERT INTO structure_attributes (structure_id, attribute_id, value, `order`)
                SELECT tmpId, d.attribute_id,
                        COALESCE((SELECT ia.value FROM item_attributes ia WHERE ia.item_id = deed_id AND ia.attribute_id = d.attribute_id ORDER BY ia.id DESC LIMIT 1), d.attribute_value),
                        d.attribute_order
                FROM structure_attribute_defaults d WHERE d.structure_type = type_id ORDER BY d.id;

        RETURN(tmpId);
END $$

DELIMITER ;

SET SQL_MODE=@OLD_SQL_MODE;
