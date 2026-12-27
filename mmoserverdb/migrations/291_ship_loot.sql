-- Parts from ships that were destroyed (docs/SPACE.md, "Parts"). What there is comes from the client: a part's name and the certificate it needs, 1 to 10.
-- What it is worth goes by the shipwrights' schematics here: a found part of level 1, 3, 5, 7 or 9 is like one made after Mark I to V, some
-- weaker, some better than any shipwright makes ("Space loot", SWG wiki), those between are between. Reconstructed: how much weaker and better, and how often.
--
-- Needs migrations 286 and 287. Safe to run twice.
USE swganh;

CREATE TABLE IF NOT EXISTS ship_found_parts (
  component VARCHAR(64) NOT NULL COMMENT 'ship_components.name',
  level TINYINT UNSIGNED NOT NULL,
  kind VARCHAR(20) NOT NULL COMMENT 'ship_found_values.kind',
  PRIMARY KEY (component),
  KEY level (level)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;
DELETE FROM ship_found_parts;
INSERT INTO ship_found_parts (component, level, kind)
  SELECT c.name, c.level, CASE WHEN c.type <> 'weapon' THEN c.type WHEN c.name LIKE '%disrupt%' THEN 'disruptor' WHEN c.name REGEXP '_ion|ion_|ionc' THEN 'ioncannon' ELSE 'blaster' END
    FROM ship_components c INNER JOIN item_types t ON (t.object_string = c.model)
   WHERE t.stf_file = 'space/space_item' AND c.level BETWEEN 1 AND 10 AND c.special = 0 AND c.fits REGEXP '^(rct|eng|shd|arm|cap|bst|ddi|wpn)_0'
     AND c.name NOT REGEXP 'generic|basic|prototype|reward|test|turret|kessel|launcher|missile|countermeasure|wpn_(xwing|awing|bwing|ywing|z95|tie)';

-- The schematics: mark 1 to 5 of each kind.
DROP TEMPORARY TABLE IF EXISTS marks;
CREATE TEMPORARY TABLE marks (kind VARCHAR(20) NOT NULL, mark INT NOT NULL, draft VARCHAR(128) NOT NULL) DEFAULT CHARSET=utf8;
INSERT INTO marks VALUES
  ('armor', 1, 'armor/light_durasteel_plating'), ('armor', 2, 'armor/durasteel_plating'), ('armor', 3, 'armor/heavy_durasteel_plating'), ('armor', 4, 'armor/adv_durasteel_plating'),
  ('armor', 5, 'armor/exp_durasteel_plating'), ('shield', 1, 'shields/light_deflector_shields'), ('shield', 2, 'shields/deflector_shields'), ('shield', 3, 'shields/heavy_deflector_shields'),
  ('shield', 4, 'shields/adv_deflector_shields'), ('shield', 5, 'shields/exp_deflector_shields');
INSERT INTO marks SELECT k.kind, m.mark, CONCAT(k.draft, m.mark) FROM
  (SELECT 'engine' AS kind, 'engine/eng_mk' AS draft UNION ALL SELECT 'reactor', 'reactor/fusion_reactor_mk' UNION ALL SELECT 'capacitor', 'capacitor/capacitor_mk'
   UNION ALL SELECT 'booster', 'booster/booster_mk' UNION ALL SELECT 'droid_interface', 'droid_interface/ddi_mk') k
  INNER JOIN (SELECT 1 AS mark UNION ALL SELECT 2 UNION ALL SELECT 3 UNION ALL SELECT 4 UNION ALL SELECT 5) m;
INSERT INTO marks SELECT k.kind, m.mark, CONCAT('weapon/wpn_', m.name, '_', k.kind) FROM (SELECT 'blaster' AS kind UNION ALL SELECT 'disruptor' UNION ALL SELECT 'ioncannon') k
  INNER JOIN (SELECT 1 AS mark, 'light' AS name UNION ALL SELECT 2, 'medium' UNION ALL SELECT 3, 'heavy' UNION ALL SELECT 4, 'advanced' UNION ALL SELECT 5, 'experimental') m;

CREATE TABLE IF NOT EXISTS ship_found_values (
  kind VARCHAR(20) NOT NULL,
  level TINYINT UNSIGNED NOT NULL,
  attribute VARCHAR(40) NOT NULL COMMENT 'attributes.name',
  least FLOAT NOT NULL,
  most FLOAT NOT NULL,
  PRIMARY KEY (kind, level, attribute)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;
DROP TEMPORARY TABLE IF EXISTS made;
CREATE TEMPORARY TABLE made (kind VARCHAR(20) NOT NULL, mark INT NOT NULL, attribute VARCHAR(40) NOT NULL, least DOUBLE, most DOUBLE, PRIMARY KEY (kind, mark, attribute)) DEFAULT CHARSET=utf8;
INSERT INTO made SELECT m.kind, m.mark, a.name, MIN(l.attribute_min), MAX(l.attribute_max) FROM marks m
  INNER JOIN draft_schematics d ON (d.object_string = CONCAT('object/draft_schematic/space/', m.draft, '.iff')) INNER JOIN draft_weights w ON (w.id = d.weightsbatch_id)
  INNER JOIN draft_craft_batches b ON (b.id = w.craft_batch_id) INNER JOIN draft_craft_item_attribute_link l ON (l.list_id = b.list_id) INNER JOIN attributes a ON (a.id = l.item_attribute)
  GROUP BY 1, 2, 3;
DROP TEMPORARY TABLE IF EXISTS made_next;
CREATE TEMPORARY TABLE made_next (PRIMARY KEY (kind, mark, attribute)) SELECT * FROM made;
REPLACE INTO ship_found_values (kind, level, attribute, least, most)
  SELECT kind, mark * 2 - 1, attribute, least * 0.85, most * 1.12 FROM made;
REPLACE INTO ship_found_values (kind, level, attribute, least, most)
  SELECT m.kind, m.mark * 2, m.attribute, (m.least + IFNULL(n.least, m.least * 1.2)) / 2 * 0.85, (m.most + IFNULL(n.most, m.most * 1.2)) / 2 * 1.12
    FROM made m LEFT JOIN made_next n ON (n.kind = m.kind AND n.mark = m.mark + 1 AND n.attribute = m.attribute);
DROP TEMPORARY TABLE marks, made, made_next;

ALTER TABLE space_npcs
  ADD COLUMN IF NOT EXISTS part_level TINYINT UNSIGNED NOT NULL DEFAULT 1 COMMENT 'what is found in its wreck: this level or the next',
  ADD COLUMN IF NOT EXISTS part_percent FLOAT NOT NULL DEFAULT 0 COMMENT 'how often there is a part: our own choice';
UPDATE space_npcs SET part_level = GREATEST(1, CAST(RIGHT(kit, 1) AS UNSIGNED) * 2 - 1), part_percent = 15 WHERE kit REGEXP '_tier[1-5]$';

-- A found part of a kind (ship_found_parts.component) into an inventory: its number, or 0.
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
  RETURN GREATEST(0, sf_LootedItemCreate(26, type_of, inventory, '', 0, 0, '', lines_of));
END $$

-- One of a level: every kind of part is as likely as the others.
DROP FUNCTION IF EXISTS sf_ShipPartFound $$
CREATE FUNCTION sf_ShipPartFound(inventory BIGINT(20) UNSIGNED, of_level INT) RETURNS BIGINT(20) SQL SECURITY INVOKER
BEGIN
  DECLARE type_of VARCHAR(20) DEFAULT NULL;
  DECLARE name_of VARCHAR(64) DEFAULT NULL;
  SELECT c.type FROM ship_found_parts p INNER JOIN ship_components c ON (c.name = p.component) WHERE p.level = of_level GROUP BY c.type ORDER BY RAND() LIMIT 1 INTO type_of;
  SELECT p.component FROM ship_found_parts p INNER JOIN ship_components c ON (c.name = p.component) WHERE p.level = of_level AND c.type = type_of ORDER BY RAND() LIMIT 1 INTO name_of;
  RETURN IF(name_of IS NULL, 0, sf_ShipPartMake(inventory, name_of));
END $$
DELIMITER ;
