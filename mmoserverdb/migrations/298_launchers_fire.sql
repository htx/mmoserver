-- Launchers fire, boosters burn, wings open (docs/SPACE.md, "Missiles", "Boosters", "Wings"). A launcher does nothing until a pack of its own missiles or countermeasures
-- is loaded into it; then it has the pack's values, and the pack is gone.
--
-- Needs migrations 287 and 297 and the ZoneServer of the same day. Safe to run twice.
USE swganh;

ALTER TABLE ship_parts
  ADD COLUMN IF NOT EXISTS ammo SMALLINT UNSIGNED NOT NULL DEFAULT 0 COMMENT 'what is left in a launcher',
  ADD COLUMN IF NOT EXISTS ammo_most SMALLINT UNSIGNED NOT NULL DEFAULT 0 COMMENT 'what was in the pack',
  ADD COLUMN IF NOT EXISTS ammo_kind TINYINT UNSIGNED NOT NULL DEFAULT 0 COMMENT 'ship_ammunition.kind',
  ADD COLUMN IF NOT EXISTS consumption FLOAT NOT NULL DEFAULT 0 COMMENT 'of a booster: energy a second',
  ADD COLUMN IF NOT EXISTS command_speed FLOAT NOT NULL DEFAULT 0 COMMENT 'of a droid interface: less is faster';
ALTER TABLE ship_kit_parts
  ADD COLUMN IF NOT EXISTS ammo SMALLINT UNSIGNED NOT NULL DEFAULT 0,
  ADD COLUMN IF NOT EXISTS ammo_kind TINYINT UNSIGNED NOT NULL DEFAULT 0,
  ADD COLUMN IF NOT EXISTS consumption FLOAT NOT NULL DEFAULT 0,
  ADD COLUMN IF NOT EXISTS command_speed FLOAT NOT NULL DEFAULT 0;

REPLACE INTO ship_part_lines (attribute, part_column, factor, type) VALUES ('booster_consumption', 'consumption', 1, 'booster'), ('droid_command_speed', 'command_speed', 1, 'droid_interface');
INSERT IGNORE INTO attributes (name, internal, attribute_internal_description) VALUES
  ('ship_part_ammo', 1, 'What is left in a launcher that was taken out of a ship'),
  ('ship_part_ammo_most', 1, 'What was in the pack that is loaded into a launcher'),
  ('ship_part_ammo_kind', 1, 'The kind of missile or countermeasure in a launcher (ship_ammunition.kind)');

-- The boosters there are: ten seconds with what they hold, as in the schematics, or what they say themselves.
UPDATE ship_kit_parts SET consumption = ROUND(store / 10) WHERE slot = 7 AND consumption = 0;
UPDATE ship_parts p LEFT JOIN item_attributes v ON (v.item_id = p.item_id AND v.attribute_id = (SELECT id FROM attributes WHERE name = 'booster_consumption'))
   SET p.consumption = IFNULL(CAST(v.value AS DOUBLE), ROUND(p.store / 10)) WHERE p.slot = 7 AND p.consumption = 0;
-- And the droid interfaces: the slowest a shipwright makes, or what they say themselves.
UPDATE ship_kit_parts SET command_speed = 35 WHERE slot = 8 AND command_speed = 0;
UPDATE ship_parts p LEFT JOIN item_attributes v ON (v.item_id = p.item_id AND v.attribute_id = (SELECT id FROM attributes WHERE name = 'droid_command_speed'))
   SET p.command_speed = IFNULL(CAST(v.value AS DOUBLE), 35) WHERE p.slot = 8 AND p.command_speed = 0;

-- A new ship is like its kit, with everything new in it.
DROP FUNCTION IF EXISTS sf_ShipCreate;
DELIMITER $$
CREATE FUNCTION sf_ShipCreate(owner_id BIGINT(20) UNSIGNED, kit_name VARCHAR(40), at_planet INT, at_port VARCHAR(64)) RETURNS BIGINT(20) UNSIGNED SQL SECURITY INVOKER
BEGIN
  DECLARE new_id BIGINT(20) UNSIGNED DEFAULT 0;
  IF NOT EXISTS (SELECT 1 FROM ship_kits WHERE kit = kit_name AND device_model <> '') THEN
    RETURN 0;
  END IF;
  SELECT GREATEST(38654705664, IFNULL(MAX(id), 0) + 2) FROM ships INTO new_id;
  INSERT INTO ships (id, owner, kit, hull, planet, port) SELECT new_id, owner_id, kit, hull, at_planet, at_port FROM ship_kits WHERE kit = kit_name;
  INSERT INTO ship_parts (ship_id, slot, component, armor, armor_now, hits, hits_now, energy, mass, min_damage, max_damage, on_shields, on_armor, shot_energy, shot_seconds,
      front, back, store, recharge, output, speed, acceleration, braking, yaw, pitch, roll, yaw_acceleration, pitch_acceleration, roll_acceleration, ammo, ammo_most, ammo_kind, consumption, command_speed)
    SELECT new_id, slot, component, armor, armor, hits, hits, energy, mass, min_damage, max_damage, on_shields, on_armor, shot_energy, shot_seconds,
      front, back, store, recharge, output, speed, acceleration, braking, yaw, pitch, roll, yaw_acceleration, pitch_acceleration, roll_acceleration, ammo, ammo, ammo_kind, consumption, command_speed
      FROM ship_kit_parts WHERE kit = kit_name;
  RETURN new_id;
END $$

-- Puts a thing from an inventory into an empty place: 1, or 0 if the place isn't empty or the thing isn't there. What may go where is the zone's business.
DROP FUNCTION IF EXISTS sf_ShipPartInstall $$
CREATE FUNCTION sf_ShipPartInstall(at_ship BIGINT(20) UNSIGNED, at_slot INT, thing BIGINT(20) UNSIGNED, inventory BIGINT(20) UNSIGNED) RETURNS INT SQL SECURITY INVOKER
BEGIN
  DECLARE name_of VARCHAR(64) DEFAULT NULL;
  SELECT c.name FROM items i INNER JOIN item_types t ON (t.id = i.item_type) INNER JOIN ship_components c ON (c.model = t.object_string)
   WHERE i.id = thing AND i.parent_id = inventory LIMIT 1 INTO name_of;
  IF name_of IS NULL OR EXISTS (SELECT 1 FROM ship_parts WHERE ship_id = at_ship AND slot = at_slot) OR NOT EXISTS (SELECT 1 FROM ships WHERE id = at_ship AND flies IS NULL) THEN
    RETURN 0;
  END IF;
  INSERT INTO ship_parts (ship_id, slot, component, item_id, armor, armor_now, hits, hits_now, energy, mass, min_damage, max_damage, on_shields, on_armor, shot_energy, shot_seconds,
      front, back, store, recharge, output, speed, acceleration, yaw, pitch, roll, consumption, command_speed, ammo, ammo_most, ammo_kind)
    SELECT at_ship, at_slot, name_of, thing, IFNULL(SUM(IF(part_column = 'armor', n, 0)), 0), IFNULL(MAX(IF(line = 'ship_part_armor', n, NULL)), IFNULL(SUM(IF(part_column = 'armor', n, 0)), 0)),
           IFNULL(SUM(IF(part_column = 'hits', n, 0)), 0), IFNULL(MAX(IF(line = 'ship_part_hits', n, NULL)), IFNULL(SUM(IF(part_column = 'hits', n, 0)), 0)),
           IFNULL(SUM(IF(part_column = 'energy', n, 0)), 0), IFNULL(SUM(IF(part_column = 'mass', n, 0)), 0), IFNULL(SUM(IF(part_column = 'min_damage', n, 0)), 0),
           IFNULL(SUM(IF(part_column = 'max_damage', n, 0)), 0), IFNULL(SUM(IF(part_column = 'on_shields', n, 0)), 0), IFNULL(SUM(IF(part_column = 'on_armor', n, 0)), 0),
           IFNULL(SUM(IF(part_column = 'shot_energy', n, 0)), 0), IFNULL(SUM(IF(part_column = 'shot_seconds', n, 0)), 0), IFNULL(SUM(IF(part_column = 'front', n, 0)), 0),
           IFNULL(SUM(IF(part_column = 'back', n, 0)), 0), IFNULL(SUM(IF(part_column = 'store', n, 0)), 0), IFNULL(SUM(IF(part_column = 'recharge', n, 0)), 0),
           IFNULL(SUM(IF(part_column = 'output', n, 0)), 0), IFNULL(SUM(IF(part_column = 'speed', n, 0)), 0), IFNULL(SUM(IF(part_column = 'acceleration', n, 0)), 0),
           IFNULL(SUM(IF(part_column = 'yaw', n, 0)), 0), IFNULL(SUM(IF(part_column = 'pitch', n, 0)), 0), IFNULL(SUM(IF(part_column = 'roll', n, 0)), 0),
           IFNULL(SUM(IF(part_column = 'consumption', n, 0)), 0), IFNULL(SUM(IF(part_column = 'command_speed', n, 0)), 0), IFNULL(MAX(IF(line = 'ship_part_ammo', n, NULL)), 0), IFNULL(MAX(IF(line = 'ship_part_ammo_most', n, NULL)), 0),
           IFNULL(MAX(IF(line = 'ship_part_ammo_kind', n, NULL)), 0)
      FROM (SELECT a.name AS line, l.part_column, CAST(v.value AS DOUBLE) * IFNULL(l.factor, 1) AS n FROM item_attributes v INNER JOIN attributes a ON (a.id = v.attribute_id)
              LEFT JOIN ship_part_lines l ON (l.attribute = a.name) WHERE v.item_id = thing AND (l.attribute IS NOT NULL OR a.name LIKE 'ship\\_part\\_%')) lines_of;
  UPDATE items SET parent_id = at_ship WHERE id = thing;
  RETURN 1;
END $$

-- Takes what is in a place out into an inventory: the thing's number, or 0 if there is nothing, or the server has no such thing. What is loaded into a launcher stays in it.
DROP FUNCTION IF EXISTS sf_ShipPartUninstall $$
CREATE FUNCTION sf_ShipPartUninstall(at_ship BIGINT(20) UNSIGNED, at_slot INT, inventory BIGINT(20) UNSIGNED) RETURNS BIGINT(20) UNSIGNED SQL SECURITY INVOKER
BEGIN
  DECLARE thing BIGINT(20) UNSIGNED DEFAULT NULL;
  DECLARE kind INT UNSIGNED DEFAULT NULL;
  DECLARE launches INT DEFAULT 0;
  SELECT p.item_id, t.id, c.ordnance FROM ship_parts p INNER JOIN ships s ON (s.id = p.ship_id AND s.flies IS NULL) INNER JOIN ship_components c ON (c.name = p.component)
    INNER JOIN item_types t ON (t.object_string = c.model) WHERE p.ship_id = at_ship AND p.slot = at_slot LIMIT 1 INTO thing, kind, launches;
  IF kind IS NULL THEN
    RETURN 0;
  END IF;
  IF thing IS NULL OR NOT EXISTS (SELECT 1 FROM items WHERE id = thing) THEN
    -- it came with the ship
    SET thing = sf_DefaultItemCreate(26, kind, inventory, 0, 99, 0, 0, 0, '');
    INSERT INTO item_attributes (item_id, attribute_id, value, `order`)
      SELECT thing, a.id, ROUND(CASE l.part_column WHEN 'armor' THEN p.armor WHEN 'hits' THEN p.hits WHEN 'energy' THEN p.energy WHEN 'mass' THEN p.mass WHEN 'min_damage' THEN p.min_damage
             WHEN 'max_damage' THEN p.max_damage WHEN 'on_shields' THEN p.on_shields WHEN 'on_armor' THEN p.on_armor WHEN 'shot_energy' THEN p.shot_energy WHEN 'shot_seconds' THEN p.shot_seconds
             WHEN 'front' THEN p.front WHEN 'back' THEN p.back WHEN 'store' THEN p.store WHEN 'recharge' THEN p.recharge WHEN 'output' THEN p.output WHEN 'speed' THEN p.speed
             WHEN 'acceleration' THEN p.acceleration WHEN 'yaw' THEN p.yaw WHEN 'pitch' THEN p.pitch WHEN 'roll' THEN p.roll WHEN 'consumption' THEN p.consumption WHEN 'command_speed' THEN p.command_speed END / l.factor, 3), 10
        FROM ship_parts p INNER JOIN ship_components c ON (c.name = p.component) INNER JOIN ship_part_lines l ON (l.type = '' OR (l.type = c.type AND c.ordnance = 0))
       INNER JOIN attributes a ON (a.name = l.attribute) WHERE p.ship_id = at_ship AND p.slot = at_slot;
  ELSE
    UPDATE items SET parent_id = inventory WHERE id = thing;
  END IF;
  DELETE v FROM item_attributes v INNER JOIN attributes a ON (a.id = v.attribute_id) LEFT JOIN ship_part_lines l ON (l.attribute = a.name)
   WHERE v.item_id = thing AND (a.name LIKE 'ship\\_part\\_%' OR (launches > 0 AND l.type = 'weapon'));
  INSERT INTO item_attributes (item_id, attribute_id, value, `order`)
    SELECT thing, a.id, ROUND(IF(a.name = 'ship_part_armor', p.armor_now, p.hits_now), 2), 0 FROM ship_parts p INNER JOIN attributes a ON (a.name IN ('ship_part_armor', 'ship_part_hits'))
     WHERE p.ship_id = at_ship AND p.slot = at_slot;
  IF launches > 0 THEN
    INSERT INTO item_attributes (item_id, attribute_id, value, `order`)
      SELECT thing, a.id, ROUND(CASE a.name WHEN 'ship_part_ammo' THEN p.ammo WHEN 'ship_part_ammo_most' THEN p.ammo_most WHEN 'ship_part_ammo_kind' THEN p.ammo_kind
             WHEN 'damage_min' THEN p.min_damage WHEN 'damage_max' THEN p.max_damage WHEN 'effective_shields' THEN p.on_shields * 1000 WHEN 'effective_armor' THEN p.on_armor * 1000
             WHEN 'refire_rate' THEN p.shot_seconds * 1000 END, 2), 11
        FROM ship_parts p INNER JOIN attributes a ON (a.name IN ('ship_part_ammo', 'ship_part_ammo_most', 'ship_part_ammo_kind', 'damage_min', 'damage_max', 'effective_shields', 'effective_armor', 'refire_rate'))
       WHERE p.ship_id = at_ship AND p.slot = at_slot AND p.ammo > 0 AND (launches = 1 OR a.name NOT LIKE 'effective%');
  END IF;
  DELETE FROM ship_parts WHERE ship_id = at_ship AND slot = at_slot;
  RETURN thing;
END $$

-- A pack from an inventory into its launcher: how many there are in it now, or 0 if one of the two isn't there or they don't belong together. The pack is gone, and so is what
-- was left in the launcher. Countermeasures have no time between two of their own: four seconds, reconstructed.
DROP FUNCTION IF EXISTS sf_ShipAmmoLoad $$
CREATE FUNCTION sf_ShipAmmoLoad(at_ship BIGINT(20) UNSIGNED, at_slot INT, thing BIGINT(20) UNSIGNED, inventory BIGINT(20) UNSIGNED) RETURNS INT SQL SECURITY INVOKER
BEGIN
  DECLARE kind_of INT DEFAULT NULL;
  DECLARE shields, plates, least, most, pause DOUBLE DEFAULT NULL;
  DECLARE rounds INT DEFAULT 0;
  SELECT a.kind, a.on_shields, a.on_armor FROM items i INNER JOIN item_types t ON (t.id = i.item_type) INNER JOIN ship_ammunition a ON (a.model = t.object_string)
    INNER JOIN ship_parts p ON (p.ship_id = at_ship AND p.slot = at_slot AND p.component = a.launcher) INNER JOIN ships s ON (s.id = p.ship_id AND s.flies IS NULL)
   WHERE i.id = thing AND i.parent_id = inventory LIMIT 1 INTO kind_of, shields, plates;
  IF kind_of IS NULL THEN
    RETURN 0;
  END IF;
  SELECT MAX(IF(a.name IN ('damage_min', 'fltmindamage', 'fltmineffectiveness'), CAST(v.value AS DOUBLE), NULL)), MAX(IF(a.name IN ('damage_max', 'fltmaxdamage', 'fltmaxeffectiveness'), CAST(v.value AS DOUBLE), NULL)),
         MAX(IF(a.name IN ('refire_rate', 'fltrefirerate'), CAST(v.value AS DOUBLE) / 1000, NULL)), IFNULL(MAX(IF(a.name = 'fltmaxammo', ROUND(CAST(v.value AS DOUBLE)), NULL)), 0)
    FROM item_attributes v INNER JOIN attributes a ON (a.id = v.attribute_id) WHERE v.item_id = thing INTO least, most, pause, rounds;
  IF rounds < 1 OR most IS NULL THEN
    RETURN 0;
  END IF;
  UPDATE ship_parts SET ammo = rounds, ammo_most = rounds, ammo_kind = kind_of, min_damage = LEAST(IFNULL(least, most), most), max_damage = most, on_shields = shields, on_armor = plates,
         shot_seconds = IFNULL(pause, 4) WHERE ship_id = at_ship AND slot = at_slot;
  DELETE FROM item_attributes WHERE item_id = thing;
  DELETE FROM items WHERE id = thing;
  RETURN rounds;
END $$
DELIMITER ;

-- The schematic of the Mark I Image-Rec launcher had no values: between those of the launchers that need one certificate less and one more.
INSERT INTO draft_craft_batches (id, expGroup, internal_schem_tool)
  SELECT w.craft_batch_id, b.expGroup, b.internal_schem_tool FROM draft_schematics d INNER JOIN draft_weights w ON (w.id = d.weightsbatch_id)
   INNER JOIN draft_schematics other ON (other.object_string = 'object/draft_schematic/space/weapon/missile/wpn_launcher_imagerec_mk2.iff') INNER JOIN draft_weights ow ON (ow.id = other.weightsbatch_id)
   INNER JOIN draft_craft_batches b ON (b.id = ow.craft_batch_id)
   WHERE d.object_string = 'object/draft_schematic/space/weapon/missile/wpn_launcher_imagerec_mk1.iff' AND NOT EXISTS (SELECT 1 FROM draft_craft_batches x WHERE x.id = w.craft_batch_id)
   ORDER BY b.list_id;
INSERT INTO draft_craft_attribute_weights (id, type, distribution)
  SELECT b.list_id, g.type, g.distribution FROM draft_schematics d INNER JOIN draft_weights w ON (w.id = d.weightsbatch_id) INNER JOIN draft_craft_batches b ON (b.id = w.craft_batch_id)
   INNER JOIN draft_schematics other ON (other.object_string = 'object/draft_schematic/space/weapon/missile/wpn_launcher_imagerec_mk2.iff') INNER JOIN draft_weights ow ON (ow.id = other.weightsbatch_id)
   INNER JOIN draft_craft_batches ob ON (ob.id = ow.craft_batch_id AND ob.internal_schem_tool = b.internal_schem_tool) INNER JOIN draft_craft_attribute_weights g ON (g.id = ob.list_id)
   WHERE d.object_string = 'object/draft_schematic/space/weapon/missile/wpn_launcher_imagerec_mk1.iff' AND NOT EXISTS (SELECT 1 FROM draft_craft_attribute_weights x WHERE x.id = b.list_id);
INSERT IGNORE INTO draft_craft_item_attribute_link (list_id, item_attribute, attribute_min, attribute_max, attribute_type, id)
  SELECT b.list_id, a.id, CASE a.name WHEN 'hitpointsmax' THEN 400 WHEN 'mass' THEN 2125 WHEN 'armorhpmax' THEN 200 ELSE 914 END,
         CASE a.name WHEN 'hitpointsmax' THEN 540 WHEN 'mass' THEN 2875 WHEN 'armorhpmax' THEN 270 ELSE 1237 END, 0, 0
    FROM draft_schematics d INNER JOIN draft_weights w ON (w.id = d.weightsbatch_id) INNER JOIN draft_craft_batches b ON (b.id = w.craft_batch_id)
   INNER JOIN attributes a ON (a.name = CASE b.internal_schem_tool WHEN 0 THEN 'hitpointsmax' WHEN 1 THEN 'mass' WHEN 2 THEN 'armorhpmax' ELSE 'energy_maintenance' END)
   WHERE d.object_string = 'object/draft_schematic/space/weapon/missile/wpn_launcher_imagerec_mk1.iff';

-- NPCs' ships of the second strength and better launch missiles where their hull has a place for them, and throw countermeasures where it has one for those. The client's
-- tables have missiles of their own for each strength. A missile is worth two and a half shots of the ship's first gun: "They just hurt a little more than average laser
-- attacks" ("Piloting Tips for Beginners", SWG wiki); the numbers are our own choice.
ALTER TABLE space_npcs
  ADD COLUMN IF NOT EXISTS counter_percent FLOAT NOT NULL DEFAULT 0 COMMENT 'how often it throws countermeasures at a missile, if it has any';
UPDATE space_npcs SET counter_percent = 20 + 10 * CAST(RIGHT(kit, 1) AS UNSIGNED) WHERE kit REGEXP '_tier[2-5]$';
DROP TEMPORARY TABLE IF EXISTS armed;
CREATE TEMPORARY TABLE armed (kit VARCHAR(40) NOT NULL, slot TINYINT UNSIGNED NOT NULL, tier INT NOT NULL, counters TINYINT NOT NULL, PRIMARY KEY (kit, slot)) DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci
  SELECT n.kit, MIN(s.slot) AS slot, CAST(RIGHT(n.kit, 1) AS UNSIGNED) AS tier, s.fits = 'cms_0' AS counters FROM space_npcs n INNER JOIN ship_kits k ON (k.kit = n.kit)
   INNER JOIN ship_chassis_slots s ON (s.chassis = k.chassis AND s.fits IN ('wpn_1', 'cms_0')) WHERE n.kit REGEXP '_tier[2-5]$' GROUP BY n.kit, s.fits;
REPLACE INTO ship_kit_parts (kit, slot, component, armor, hits, energy, mass, min_damage, max_damage, on_shields, on_armor, shot_energy, shot_seconds, ammo, ammo_kind)
  SELECT m.kit, m.slot, IF(m.counters, ELT(m.tier, '', 'countermeasure_chaff_launcher', 'countermeasure_microchaff_launcher', 'countermeasure_confuser_launcher', 'countermeasure_em_launcher'), 'wpn_xwing_missile_s01'),
         g.armor, g.hits, 0, 900, IF(m.counters, ELT(m.tier, 0, 45, 65, 75, 85), g.min_damage * 2.5), IF(m.counters, ELT(m.tier, 0, 80, 100, 110, 120), g.max_damage * 2.5),
         IF(m.counters, 0, 0.5), IF(m.counters, 0, 0.5), 0, IF(m.counters, 6, 15), IF(m.counters, 1, 2) + m.tier, IF(m.counters, ELT(m.tier, 0, 0, 2, 3, 4), 15 + m.tier)
    FROM armed m INNER JOIN ship_kit_parts g ON (g.kit = m.kit AND g.slot = 12);
DROP TEMPORARY TABLE armed;

DELETE FROM command_table WHERE id BETWEEN 2154 AND 2157;
INSERT INTO command_table (id, commandname, characterability, deny_in_states, scripthook, failscripthook, commandgroup, maxrangetotarget, addtocombatqueue, healthcost, actioncost,
    mindcost, accuracy_bonus, forcecost, forcecost_multiplier, cbt_spam, deny_in_locomotion, attacker_end_posture) VALUES
  (2154, 'boosteron', '', 0, '', '', 0, 0, 0, 0, 0, 0, 0, 0, 0, '', 0, ''),
  (2155, 'boosteroff', '', 0, '', '', 0, 0, 0, 0, 0, 0, 0, 0, 0, '', 0, ''),
  (2156, 'openwings', '', 0, '', '', 0, 0, 0, 0, 0, 0, 0, 0, 0, '', 0, ''),
  (2157, 'closewings', '', 0, '', '', 0, 0, 0, 0, 0, 0, 0, 0, 0, '', 0, '');
