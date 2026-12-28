-- Ships from the character builder terminal: ready to fly, with parts in every place, and a few things for them (docs/PUBLIC_TESTING.md, "The frog").
-- What such a ship has in it is our own choice: parts as they are found in wrecks, of the highest level that the ship can carry, a proton launcher in every
-- place for missiles and a chaff launcher, both loaded. The parts can be taken out like any others.
--
-- Needs migrations 290, 291, 297 and 298. Safe to run twice.
USE swganh;

-- A launcher, a pack for one or a repair kit, with the middle of what its schematic gives: its number, or 0.
DROP FUNCTION IF EXISTS sf_ShipThingMake;
DELIMITER $$
CREATE FUNCTION sf_ShipThingMake(inventory BIGINT(20) UNSIGNED, of_name VARCHAR(40)) RETURNS BIGINT(20) UNSIGNED SQL SECURITY INVOKER
BEGIN
  DECLARE of_model VARCHAR(128) DEFAULT '';
  DECLARE of_type INT UNSIGNED DEFAULT NULL;
  DECLARE lines_of TEXT DEFAULT NULL;
  CASE of_name
    WHEN 'proton_launcher' THEN SET of_model = 'weapon/missile/shared_wpn_launcher_proton_mk1.iff';
    WHEN 'concussion_launcher' THEN SET of_model = 'weapon/missile/shared_wpn_launcher_concussion_mk1.iff';
    WHEN 'chaff_launcher' THEN SET of_model = 'weapon/missile/shared_countermeasure_chaff_launcher.iff';
    WHEN 'proton_pack' THEN SET of_model = 'weapon/missile/shared_wpn_proton_missile_mk1.iff';
    WHEN 'concussion_pack' THEN SET of_model = 'weapon/missile/shared_wpn_concussion_missile_mk1.iff';
    WHEN 'chaff_pack' THEN SET of_model = 'weapon/missile/shared_countermeasure_chaff_pack.iff';
    WHEN 'repair_kit' THEN SET of_model = 'repair/shared_repair_kit_ship.iff';
    ELSE RETURN 0;
  END CASE;
  SELECT MIN(id) FROM item_types WHERE object_string = CONCAT('object/tangible/ship/crafted/', of_model) INTO of_type;
  IF of_type IS NULL THEN
    RETURN 0;
  END IF;
  SET lines_of = CASE of_name
    WHEN 'proton_pack' THEN JSON_ARRAY(JSON_OBJECT('name', 'fltmindamage', 'value', '725'), JSON_OBJECT('name', 'fltmaxdamage', 'value', '1170'), JSON_OBJECT('name', 'fltmaxammo', 'value', '10'), JSON_OBJECT('name', 'fltrefirerate', 'value', '5780'))
    WHEN 'concussion_pack' THEN JSON_ARRAY(JSON_OBJECT('name', 'fltmindamage', 'value', '725'), JSON_OBJECT('name', 'fltmaxdamage', 'value', '1218'), JSON_OBJECT('name', 'fltmaxammo', 'value', '12'), JSON_OBJECT('name', 'fltrefirerate', 'value', '7225'))
    WHEN 'chaff_pack' THEN JSON_ARRAY(JSON_OBJECT('name', 'fltmaxammo', 'value', '14'), JSON_OBJECT('name', 'fltmineffectiveness', 'value', '50'), JSON_OBJECT('name', 'fltmaxeffectiveness', 'value', '80'))
    WHEN 'repair_kit' THEN JSON_ARRAY(JSON_OBJECT('name', 'repaircharges', 'value', '8000'))
    ELSE JSON_ARRAY(JSON_OBJECT('name', 'hitpointsmax', 'value', '150'), JSON_OBJECT('name', 'armorhpmax', 'value', '75'), JSON_OBJECT('name', 'mass', 'value', '1000'), JSON_OBJECT('name', 'energy_maintenance', 'value', '1000'))
  END;
  RETURN GREATEST(0, sf_LootedItemCreate(26, of_type, inventory, '', 0, 0, '', lines_of));
END $$

-- A ship with everything in it: its number, or 0. The parts pass through the inventory.
DROP FUNCTION IF EXISTS sf_ShipReady $$
CREATE FUNCTION sf_ShipReady(owner_id BIGINT(20) UNSIGNED, kit_name VARCHAR(40), at_planet INT, at_port VARCHAR(64), inventory BIGINT(20) UNSIGNED) RETURNS BIGINT(20) UNSIGNED SQL SECURITY INVOKER
BEGIN
  DECLARE new_ship, thing BIGINT(20) UNSIGNED DEFAULT 0;
  DECLARE at_slot INT DEFAULT 31;
  DECLARE at_level, done INT DEFAULT 1;
  DECLARE place VARCHAR(20) DEFAULT NULL;
  DECLARE name_of VARCHAR(64) DEFAULT NULL;
  DECLARE carries, uses DOUBLE DEFAULT 0;
  SET new_ship = sf_ShipCreate(owner_id, kit_name, at_planet, at_port);
  IF new_ship = 0 OR EXISTS (SELECT 1 FROM ship_parts WHERE ship_id = new_ship) THEN
    RETURN new_ship;	-- the prototypes have theirs
  END IF;
  SELECT IFNULL(MAX(k.max_mass), 0) - 1000 * COUNT(IF(s.fits IN ('wpn_1', 'cms_0'), 1, NULL)) FROM ship_kits k INNER JOIN ship_chassis_slots s ON (s.chassis = k.chassis) WHERE k.kit = kit_name INTO carries;
  -- the heaviest of its level has to fit, too
  SELECT IFNULL(MAX(l.level), 1) FROM (SELECT v.level, SUM(v.most) AS mass FROM ship_kits k INNER JOIN ship_chassis_slots s ON (s.chassis = k.chassis) INNER JOIN ship_found_values v ON (v.attribute = 'mass' AND v.kind =
     CASE s.fits WHEN 'rct_0' THEN 'reactor' WHEN 'eng_0' THEN 'engine' WHEN 'shd_0' THEN 'shield' WHEN 'arm_0' THEN 'armor' WHEN 'cap_0' THEN 'capacitor' WHEN 'bst_0' THEN 'booster'
      WHEN 'ddi_0' THEN 'droid_interface' WHEN 'wpn_0' THEN 'blaster' END)
   WHERE k.kit = kit_name GROUP BY v.level) l WHERE l.mass <= carries INTO at_level;
  -- the reactor is last: it has to feed what is there then
  WHILE at_slot >= 0 DO
    SELECT MAX(s.fits) FROM ship_kits k INNER JOIN ship_chassis_slots s ON (s.chassis = k.chassis) WHERE k.kit = kit_name AND s.slot = at_slot INTO place;
    IF place = 'wpn_1' OR place = 'cms_0' THEN
      SET thing = sf_ShipThingMake(inventory, IF(place = 'cms_0', 'chaff_launcher', 'proton_launcher'));
      IF thing > 0 THEN
        SET done = sf_ShipPartInstall(new_ship, at_slot, thing, inventory);
        SET done = sf_ShipAmmoLoad(new_ship, at_slot, sf_ShipThingMake(inventory, IF(place = 'cms_0', 'chaff_pack', 'proton_pack')), inventory);
      END IF;
    ELSEIF place IS NOT NULL THEN
      SET name_of = (SELECT p.component FROM ship_kits k INNER JOIN ship_chassis_slots s ON (s.chassis = k.chassis AND s.slot = at_slot) INNER JOIN ship_components c ON (c.fits = s.fits)
        INNER JOIN ship_found_parts p ON (p.component = c.name AND p.level = at_level AND p.kind =
     CASE s.fits WHEN 'rct_0' THEN 'reactor' WHEN 'eng_0' THEN 'engine' WHEN 'shd_0' THEN 'shield' WHEN 'arm_0' THEN 'armor' WHEN 'cap_0' THEN 'capacitor' WHEN 'bst_0' THEN 'booster'
      WHEN 'ddi_0' THEN 'droid_interface' WHEN 'wpn_0' THEN 'blaster' END)
       WHERE k.kit = kit_name ORDER BY RAND() LIMIT 1);
      SET thing = IF(name_of IS NULL, 0, sf_ShipPartMake(inventory, name_of));
      IF thing > 0 THEN
        IF place = 'rct_0' THEN
          SELECT IFNULL(SUM(energy), 0) * 1.05 FROM ship_parts WHERE ship_id = new_ship INTO uses;
          UPDATE item_attributes v INNER JOIN attributes a ON (a.id = v.attribute_id AND a.name = 'energy_gen_rate') SET v.value = CAST(ROUND(GREATEST(CAST(v.value AS DOUBLE), uses), 1) AS CHAR) WHERE v.item_id = thing;
        END IF;
        SET done = sf_ShipPartInstall(new_ship, at_slot, thing, inventory);
      END IF;
    END IF;
    SET at_slot = at_slot - 1;
  END WHILE;
  RETURN new_ship;
END $$
DELIMITER ;
