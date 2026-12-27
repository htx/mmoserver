-- A ship's parts can be taken out and others put in at a starship terminal (docs/SPACE.md, "Parts"), and ships are worth what the shipwrights'
-- schematics here say (draft_schematics: object/draft_schematic/space), so that made, found and first parts have the same measure.
--
-- Needs migration 286. Safe to run twice; the ships that players have are changed too, and keep their share of damage.
USE swganh;

-- A part that was somebody's thing before stays one: items.parent_id is the ship then. NULL: it came with the ship.
ALTER TABLE ship_parts ADD COLUMN IF NOT EXISTS item_id BIGINT(20) UNSIGNED NULL;
ALTER TABLE ships
  ADD COLUMN IF NOT EXISTS max_hull FLOAT NULL COMMENT 'NULL: as the kit says',
  ADD COLUMN IF NOT EXISTS max_mass FLOAT NULL;
ALTER TABLE ship_kits
  ADD COLUMN IF NOT EXISTS starter TINYINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '1: its parts can''t be changed',
  ADD COLUMN IF NOT EXISTS max_mass FLOAT NOT NULL DEFAULT 1000000 COMMENT 'what its parts may weigh together',
  ADD COLUMN IF NOT EXISTS speed_share FLOAT NOT NULL DEFAULT 1 COMMENT 'of what the engine says',
  ADD COLUMN IF NOT EXISTS gain FLOAT NOT NULL DEFAULT 0 COMMENT 'm/s2; 0: these five are the engine''s',
  ADD COLUMN IF NOT EXISTS brake FLOAT NOT NULL DEFAULT 0,
  ADD COLUMN IF NOT EXISTS yaw_gain FLOAT NOT NULL DEFAULT 0 COMMENT 'degrees/s2',
  ADD COLUMN IF NOT EXISTS pitch_gain FLOAT NOT NULL DEFAULT 0,
  ADD COLUMN IF NOT EXISTS roll_gain FLOAT NOT NULL DEFAULT 0;

-- What the lines of a part as a thing (those that shipwrights experiment with) are in ship_parts.
CREATE TABLE IF NOT EXISTS ship_part_lines (
  attribute VARCHAR(40) NOT NULL COMMENT 'attributes.name',
  part_column VARCHAR(24) NOT NULL COMMENT 'of ship_parts',
  factor DOUBLE NOT NULL,
  type VARCHAR(20) NOT NULL COMMENT 'ship_components.type; empty: every part',
  PRIMARY KEY (attribute)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;
REPLACE INTO ship_part_lines (attribute, part_column, factor, type) VALUES
  ('armorhpmax', 'armor', 1, ''), ('hitpointsmax', 'hits', 1, ''), ('energy_maintenance', 'energy', 1, ''), ('mass', 'mass', 1, ''),
  ('damage_min', 'min_damage', 1, 'weapon'), ('damage_max', 'max_damage', 1, 'weapon'), ('effective_shields', 'on_shields', 0.001, 'weapon'),
  ('effective_armor', 'on_armor', 0.001, 'weapon'), ('energy_per_shot', 'shot_energy', 1, 'weapon'), ('refire_rate', 'shot_seconds', 0.001, 'weapon'),
  ('shield_max_front_hp', 'front', 1, 'shield'), ('shield_max_back_hp', 'back', 1, 'shield'), ('shield_recharge', 'recharge', 0.001, 'shield'),
  ('cap_max_energy', 'store', 1, 'capacitor'), ('cap_recharge_rate', 'recharge', 1, 'capacitor'), ('energy_gen_rate', 'output', 1, 'reactor'),
  ('engine_speed', 'speed', 1, 'engine'), ('engine_yaw', 'yaw', 0.017453293, 'engine'), ('engine_pitch', 'pitch', 0.017453293, 'engine'), ('engine_roll', 'roll', 0.017453293, 'engine'),
  ('booster_energy', 'store', 1, 'booster'), ('booster_recharge', 'recharge', 1, 'booster'), ('booster_speed', 'speed', 1, 'booster'), ('booster_acceleration', 'acceleration', 1, 'booster');

INSERT IGNORE INTO attributes (name, internal, attribute_internal_description) VALUES
  ('ship_part_armor', 1, 'What is left of the armour of a ship''s part that was taken out'),
  ('ship_part_hits', 1, 'What is left of the hit points of a ship''s part that was taken out');

-- Two of the schematics wrote some of their values into lines that no thing has.
UPDATE draft_craft_item_attribute_link l INNER JOIN draft_craft_batches b ON (b.list_id = l.list_id) INNER JOIN draft_weights w ON (w.craft_batch_id = b.id)
   INNER JOIN draft_schematics d ON (d.weightsbatch_id = w.id AND d.object_string LIKE 'object/draft_schematic/space/%') INNER JOIN attributes wrong ON (wrong.id = l.item_attribute)
   INNER JOIN attributes a ON (a.name = CASE wrong.name WHEN 'exp_mass' THEN 'mass' WHEN 'exp_armor_hp' THEN 'armorhpmax' WHEN 'absorption' THEN 'energy_maintenance' END)
   SET l.item_attribute = a.id;

-- Puts a thing from an inventory into an empty place: 1, or 0 if the place isn't empty or the thing isn't there. What may go where is the zone's business.
DROP FUNCTION IF EXISTS sf_ShipPartInstall;
DELIMITER $$
CREATE FUNCTION sf_ShipPartInstall(at_ship BIGINT(20) UNSIGNED, at_slot INT, thing BIGINT(20) UNSIGNED, inventory BIGINT(20) UNSIGNED) RETURNS INT SQL SECURITY INVOKER
BEGIN
  DECLARE name_of VARCHAR(64) DEFAULT NULL;
  SELECT c.name FROM items i INNER JOIN item_types t ON (t.id = i.item_type) INNER JOIN ship_components c ON (c.model = t.object_string)
   WHERE i.id = thing AND i.parent_id = inventory LIMIT 1 INTO name_of;
  IF name_of IS NULL OR EXISTS (SELECT 1 FROM ship_parts WHERE ship_id = at_ship AND slot = at_slot) OR NOT EXISTS (SELECT 1 FROM ships WHERE id = at_ship AND flies IS NULL) THEN
    RETURN 0;
  END IF;
  INSERT INTO ship_parts (ship_id, slot, component, item_id, armor, armor_now, hits, hits_now, energy, mass, min_damage, max_damage, on_shields, on_armor, shot_energy, shot_seconds,
      front, back, store, recharge, output, speed, acceleration, yaw, pitch, roll)
    SELECT at_ship, at_slot, name_of, thing, IFNULL(SUM(IF(part_column = 'armor', n, 0)), 0), IFNULL(MAX(IF(line = 'ship_part_armor', n, NULL)), IFNULL(SUM(IF(part_column = 'armor', n, 0)), 0)),
           IFNULL(SUM(IF(part_column = 'hits', n, 0)), 0), IFNULL(MAX(IF(line = 'ship_part_hits', n, NULL)), IFNULL(SUM(IF(part_column = 'hits', n, 0)), 0)),
           IFNULL(SUM(IF(part_column = 'energy', n, 0)), 0), IFNULL(SUM(IF(part_column = 'mass', n, 0)), 0), IFNULL(SUM(IF(part_column = 'min_damage', n, 0)), 0),
           IFNULL(SUM(IF(part_column = 'max_damage', n, 0)), 0), IFNULL(SUM(IF(part_column = 'on_shields', n, 0)), 0), IFNULL(SUM(IF(part_column = 'on_armor', n, 0)), 0),
           IFNULL(SUM(IF(part_column = 'shot_energy', n, 0)), 0), IFNULL(SUM(IF(part_column = 'shot_seconds', n, 0)), 0), IFNULL(SUM(IF(part_column = 'front', n, 0)), 0),
           IFNULL(SUM(IF(part_column = 'back', n, 0)), 0), IFNULL(SUM(IF(part_column = 'store', n, 0)), 0), IFNULL(SUM(IF(part_column = 'recharge', n, 0)), 0),
           IFNULL(SUM(IF(part_column = 'output', n, 0)), 0), IFNULL(SUM(IF(part_column = 'speed', n, 0)), 0), IFNULL(SUM(IF(part_column = 'acceleration', n, 0)), 0),
           IFNULL(SUM(IF(part_column = 'yaw', n, 0)), 0), IFNULL(SUM(IF(part_column = 'pitch', n, 0)), 0), IFNULL(SUM(IF(part_column = 'roll', n, 0)), 0)
      FROM (SELECT a.name AS line, l.part_column, CAST(v.value AS DOUBLE) * IFNULL(l.factor, 1) AS n FROM item_attributes v INNER JOIN attributes a ON (a.id = v.attribute_id)
              LEFT JOIN ship_part_lines l ON (l.attribute = a.name) WHERE v.item_id = thing AND (l.attribute IS NOT NULL OR a.name IN ('ship_part_armor', 'ship_part_hits'))) lines_of;
  UPDATE items SET parent_id = at_ship WHERE id = thing;
  RETURN 1;
END $$

-- Takes what is in a place out into an inventory: the thing's number, or 0 if there is nothing, or the server has no such thing.
DROP FUNCTION IF EXISTS sf_ShipPartUninstall $$
CREATE FUNCTION sf_ShipPartUninstall(at_ship BIGINT(20) UNSIGNED, at_slot INT, inventory BIGINT(20) UNSIGNED) RETURNS BIGINT(20) UNSIGNED SQL SECURITY INVOKER
BEGIN
  DECLARE thing BIGINT(20) UNSIGNED DEFAULT NULL;
  DECLARE kind INT UNSIGNED DEFAULT NULL;
  SELECT p.item_id, t.id FROM ship_parts p INNER JOIN ships s ON (s.id = p.ship_id AND s.flies IS NULL) INNER JOIN ship_components c ON (c.name = p.component)
    INNER JOIN item_types t ON (t.object_string = c.model) WHERE p.ship_id = at_ship AND p.slot = at_slot LIMIT 1 INTO thing, kind;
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
             WHEN 'acceleration' THEN p.acceleration WHEN 'yaw' THEN p.yaw WHEN 'pitch' THEN p.pitch WHEN 'roll' THEN p.roll END / l.factor, 3), 10
        FROM ship_parts p INNER JOIN ship_components c ON (c.name = p.component) INNER JOIN ship_part_lines l ON (l.type IN ('', c.type)) INNER JOIN attributes a ON (a.name = l.attribute)
       WHERE p.ship_id = at_ship AND p.slot = at_slot;
    -- two that a ship doesn't know
    INSERT INTO item_attributes (item_id, attribute_id, value, `order`)
      SELECT thing, a.id, IF(a.name = 'droid_command_speed', 35, ROUND(p.store / 8)), 10 FROM ship_parts p INNER JOIN ship_components c ON (c.name = p.component)
       INNER JOIN attributes a ON ((a.name = 'droid_command_speed' AND c.type = 'droid_interface') OR (a.name = 'booster_consumption' AND c.type = 'booster'))
       WHERE p.ship_id = at_ship AND p.slot = at_slot;
  ELSE
    UPDATE items SET parent_id = inventory WHERE id = thing;
  END IF;
  DELETE v FROM item_attributes v INNER JOIN attributes a ON (a.id = v.attribute_id) WHERE v.item_id = thing AND a.name IN ('ship_part_armor', 'ship_part_hits');
  INSERT INTO item_attributes (item_id, attribute_id, value, `order`)
    SELECT thing, a.id, ROUND(IF(a.name = 'ship_part_armor', p.armor_now, p.hits_now), 2), 0 FROM ship_parts p INNER JOIN attributes a ON (a.name IN ('ship_part_armor', 'ship_part_hits'))
     WHERE p.ship_id = at_ship AND p.slot = at_slot;
  DELETE FROM ship_parts WHERE ship_id = at_ship AND slot = at_slot;
  RETURN thing;
END $$
DELIMITER ;

-- What a new pilot gets: a prototype of his side, whose parts can be changed and that has a hyperdrive ("Replaced the non-upgradeable newbie ships with new Prototype
-- Ships", patch notes of 7 December 2004). The client has the ships and the names of their parts, but no booster and no droid interface: a Mark I for each. Hull and mass
-- are as in the schematics of the same ships, how they turn and gain speed is from the game's wiki (each ship's page), the parts are a little below what a shipwright
-- makes of Mark I (reconstructed).
DROP TEMPORARY TABLE IF EXISTS first_ships;
CREATE TEMPORARY TABLE first_ships (kit VARCHAR(40) NOT NULL PRIMARY KEY, old VARCHAR(40) NOT NULL, device VARCHAR(40), hull FLOAT, radius FLOAT, certificate VARCHAR(40), speed FLOAT, turn FLOAT,
  shield FLOAT, plate FLOAT, gun VARCHAR(40), low FLOAT, high FLOAT) DEFAULT CHARSET=utf8;
INSERT INTO first_ships VALUES
  ('prototype_z95', 'basic_z95', 'z95_pcd', 1500, 9, 'cert_starships_z95headhunter', 48, 45, 220, 160, 'wpn_prototype', 225, 320),
  ('prototype_tiefighter', 'basic_tiefighter', 'tiefighter_pcd', 1300, 7, 'cert_starships_tiefighterlight', 54, 50, 170, 145, 'wpn_prototype_tie', 235, 335),
  ('prototype_hutt_light', 'basic_hutt_light', 'hutt_light_pcd', 1350, 7, 'cert_starships_lighthuttfighter', 51, 47, 200, 150, 'wpn_prototype', 230, 325);

REPLACE INTO ship_kits (kit, chassis, model, device_model, device_name, name_file, name_key, hull, radius, certificate, hyperdrive, starter, max_mass, speed_share, gain, brake, yaw_gain, pitch_gain, roll_gain)
  SELECT kit, CONCAT('player_', kit), CONCAT('object/ship/player/shared_player_', kit, '.iff'), CONCAT('object/intangible/ship/shared_', kit, '_pcd.iff'), device, 'space_ship', CONCAT('player_', kit),
         hull, radius, certificate, 1, 0, 12000, 0.95, 50, 50, 600, 600, 300 FROM first_ships;

DROP TEMPORARY TABLE IF EXISTS first_parts;
CREATE TEMPORARY TABLE first_parts (slot TINYINT UNSIGNED NOT NULL PRIMARY KEY, component VARCHAR(64) NOT NULL, armor FLOAT, hits FLOAT, energy FLOAT, mass FLOAT, store FLOAT, recharge FLOAT, output FLOAT) DEFAULT CHARSET=utf8;
INSERT INTO first_parts VALUES
  (0, 'rct_prototype', 60, 120, 0, 900, 0, 0, 9500), (1, 'eng_prototype', 60, 120, 1350, 750, 0, 0, 0), (2, 'shd_prototype', 60, 120, 2200, 900, 0, 1.8, 0),
  (4, 'arm_prototype', 0, 0, 0, 700, 0, 0, 0), (5, 'arm_prototype', 0, 0, 0, 700, 0, 0, 0), (6, 'cap_prototype', 60, 120, 900, 800, 450, 18, 0),
  (7, 'bst_mk1', 60, 120, 400, 550, 800, 20, 0), (8, 'ddi_mk1', 60, 120, 450, 350, 0, 0, 0), (12, '', 60, 120, 1850, 800, 0, 0, 0);
REPLACE INTO ship_kit_parts (kit, slot, component, armor, hits, energy, mass, min_damage, max_damage, on_shields, on_armor, shot_energy, shot_seconds, front, back, store, recharge, output,
    speed, acceleration, yaw, pitch, roll)
  SELECT f.kit, p.slot, IF(p.slot = 12, f.gun, p.component), IF(p.slot IN (4, 5), f.plate, p.armor), IF(p.slot IN (4, 5), f.plate, p.hits), p.energy, p.mass,
         IF(p.slot = 12, f.low, 0), IF(p.slot = 12, f.high, 0), IF(p.slot = 12, 0.45, 0), IF(p.slot = 12, 0.45, 0), IF(p.slot = 12, 15, 0), IF(p.slot = 12, 0.36, 0),
         IF(p.slot = 2, f.shield, 0), IF(p.slot = 2, f.shield, 0), p.store, p.recharge, p.output, CASE p.slot WHEN 1 THEN f.speed WHEN 7 THEN 12 ELSE 0 END, IF(p.slot = 7, 15, 0),
         IF(p.slot = 1, RADIANS(f.turn), 0), IF(p.slot = 1, RADIANS(f.turn), 0), IF(p.slot = 1, RADIANS(f.turn), 0)
    FROM first_ships f CROSS JOIN first_parts p;
UPDATE pilot_trainers t INNER JOIN first_ships f ON (f.old = t.kit) SET t.kit = f.kit;

-- The ships that trainers have given already: name, place, damage (as a share) and who is flying one stay as they are.
UPDATE ship_parts p INNER JOIN ships s ON (s.id = p.ship_id) INNER JOIN first_ships f ON (f.old = s.kit) INNER JOIN ship_kit_parts k ON (k.kit = f.kit AND k.slot = p.slot) SET
   p.armor_now = k.armor * LEAST(1, p.armor_now / GREATEST(p.armor, 0.01)), p.hits_now = k.hits * LEAST(1, p.hits_now / GREATEST(p.hits, 0.01)),
   p.component = k.component, p.armor = k.armor, p.hits = k.hits, p.energy = k.energy, p.mass = k.mass, p.output = k.output, p.speed = k.speed, p.acceleration = k.acceleration,
   p.braking = k.braking, p.yaw = k.yaw, p.pitch = k.pitch, p.roll = k.roll, p.yaw_acceleration = 0, p.pitch_acceleration = 0, p.roll_acceleration = 0,
   p.front = k.front, p.back = k.back, p.recharge = k.recharge, p.store = k.store, p.min_damage = k.min_damage, p.max_damage = k.max_damage, p.on_shields = k.on_shields,
   p.on_armor = k.on_armor, p.shot_energy = k.shot_energy, p.shot_seconds = k.shot_seconds;
UPDATE ships s INNER JOIN first_ships f ON (f.old = s.kit) INNER JOIN ship_kits k ON (k.kit = s.kit) SET s.hull = f.hull * LEAST(1, s.hull / k.hull), s.kit = f.kit;

-- The old first ships are nobody's any more. Their parts can't be changed, which the client says itself (ui_shipcomponents, err_cannot_open_newbie_ship).
UPDATE ship_kits SET starter = 1 WHERE kit IN ('basic_z95', 'basic_tiefighter', 'basic_hutt_light');
DROP TEMPORARY TABLE first_ships, first_parts;
