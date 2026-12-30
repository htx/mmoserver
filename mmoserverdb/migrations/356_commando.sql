-- Commandos (docs/COMBAT.md, "Grenades and heavy weapons"): what is thrown or fired from the inventory, how far it goes and whom it hits.
--
-- Run it together with the new ZoneServer. An older one doesn't notice, but no longer attacks with fireHeavyWeapon, which did a plain attack
-- with whatever was held; a new one without the tables refuses both commands. Safe to run twice: numbers that were changed stay as they are.
USE swganh;

CREATE TABLE IF NOT EXISTS thrown_weapons (
  item_type INT UNSIGNED NOT NULL PRIMARY KEY,
  command VARCHAR(16) NOT NULL DEFAULT '' COMMENT 'throwgrenade or fireheavyweapon; empty: it is held, and only its ranges are here',
  ideal_range DOUBLE NOT NULL COMMENT 'metres',
  max_range DOUBLE NOT NULL,
  radius DOUBLE NOT NULL DEFAULT 0 COMMENT 'metres around the target; 0: only the target',
  uses INT NOT NULL DEFAULT 0 COMMENT 'of one that does not say',
  animation VARCHAR(40) NOT NULL DEFAULT '' COMMENT 'the last part of the client''s throw_grenade_near_...; a heavy weapon''s whole. The client has the effects',
  spam VARCHAR(24) NOT NULL DEFAULT '' COMMENT 'cbt_spam:..._hit',
  everybody TINYINT NOT NULL DEFAULT 0 COMMENT 'needs no certificate',
  source VARCHAR(255) NOT NULL DEFAULT ''
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

-- Radii and uses: swganh wiki, Grenade Crafting and Heavy Weapon Crafting. Ideal ranges of the heavy ones: notes of 4 September 2003. Those of the
-- grenades: the middle of what their schematics allow (midrange 10-30); their longest is the player's guide's throw. "Reconstructed": nobody wrote it down.
INSERT IGNORE INTO thrown_weapons (item_type, command, ideal_range, max_range, radius, uses, animation, spam, everybody, source) VALUES
  (2317, 'throwgrenade', 20, 32, 5, 5, 'fragmentation', 'grenade_frag', 1, 'C12: wiki'),
  (2316, 'throwgrenade', 20, 32, 7, 5, 'fragmentation', 'grenade_frag', 0, 'C22: wiki'),
  (2315, 'throwgrenade', 20, 32, 5, 5, 'cryoban', 'grenade_cryoban', 0, 'wiki'),
  (2318, 'throwgrenade', 20, 32, 2, 5, 'glop', 'grenade_glop', 0, 'wiki'),
  (2319, 'throwgrenade', 20, 32, 7, 5, 'imperial_detonator', 'grenade_imp', 0, 'radius reconstructed, as the thermal detonator'),
  (2321, 'throwgrenade', 20, 32, 7, 5, 'thermal_detonator', 'grenade_thermal', 0, 'wiki'),
  (2320, 'throwgrenade', 20, 32, 10, 5, 'proton', 'grenade_proton', 0, 'wiki'),
  (2750, 'throwgrenade', 20, 32, 5, 1, 'bug_bomb', 'grenade_fallback', 1, '"any player may use the bug bomb": notes of 4 September 2003; one use: wiki; radius reconstructed'),
  (2751, 'throwgrenade', 20, 32, 5, 5, 'fragmentation', 'grenade_fallback', 1, 'reconstructed'),
  (2322, 'fireheavyweapon', 16, 64, 0, 30, 'fire_heavy_acid_beam_medium', 'acid_beam', 0, 'no radius: wiki; ideal range reconstructed, as the acid rifle'),
  (2323, 'fireheavyweapon', 32, 64, 6, 30, 'fire_heavy_lightning_beam_medium', 'lightning_beam', 0, 'wiki, notes'),
  (2324, 'fireheavyweapon', 48, 64, 6, 30, 'fire_heavy_particle_beam_medium', 'particle_beam', 0, 'wiki, notes'),
  (2325, 'fireheavyweapon', 64, 64, 6, 30, 'fire_heavy_rocket_launcher_medium', 'rocket_launcher', 0, 'wiki, notes'),
  (2341, '', 16, 64, 0, 0, '', '', 0, 'heavy acid rifle: notes of 4 September 2003'),
  (2348, '', 16, 64, 0, 0, '', '', 0, 'flamethrower: reconstructed, as the acid rifle; its specials reach 16 m');

CREATE TABLE IF NOT EXISTS thrown_settings (
  name VARCHAR(32) NOT NULL PRIMARY KEY,
  value DOUBLE NOT NULL,
  source VARCHAR(255) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8;
INSERT IGNORE INTO thrown_settings (name, value, source) VALUES
  ('outdoors_only', 1, '"none of these can be used indoors": commandos, 2003 and 2004'),
  ('heavy_stands_still', 1, '"they must stop motion to use them": commandos, 2004'),
  ('grenade_hurts_thrower', 1, 'who stands in the blast: commandos, 2004');

-- The two lines of the examine window, for the ones that will be made or given from now on.
INSERT INTO attributes (name, internal, attribute_internal_description)
SELECT 'cat_wpn_damage.wpn_damage_radius', 0, 'Radius:' FROM dual WHERE NOT EXISTS (SELECT 1 FROM attributes WHERE name = 'cat_wpn_damage.wpn_damage_radius');

DROP TEMPORARY TABLE IF EXISTS thrown_new;
CREATE TEMPORARY TABLE thrown_new AS
SELECT DISTINCT d.family_id, t.item_type, t.radius, t.uses
  FROM thrown_weapons t JOIN item_family_attribute_defaults d ON d.item_type_id = t.item_type
 WHERE t.command <> '' AND NOT EXISTS (SELECT 1 FROM item_family_attribute_defaults o JOIN attributes a ON a.id = o.attribute_id
       WHERE o.item_type_id = t.item_type AND a.name = 'counter_uses_remaining');
-- The radius stands with the damage: behind the chance of a wound (12).
UPDATE item_family_attribute_defaults d JOIN thrown_new n ON n.family_id = d.family_id AND n.item_type = d.item_type_id
   SET d.attribute_order = d.attribute_order + 1 WHERE d.attribute_order > 12;
INSERT IGNORE INTO item_family_attribute_defaults (family_id, item_type_id, attribute_id, attribute_value, attribute_value_max, attribute_order, attribute_type)
SELECT n.family_id, n.item_type, a.id, n.uses, '', 4, 0 FROM thrown_new n JOIN attributes a ON a.name = 'counter_uses_remaining';
INSERT IGNORE INTO item_family_attribute_defaults (family_id, item_type_id, attribute_id, attribute_value, attribute_value_max, attribute_order, attribute_type)
SELECT n.family_id, n.item_type, a.id, CONCAT(ROUND(n.radius), 'm'), '', 13, 0 FROM thrown_new n JOIN attributes a ON a.name = 'cat_wpn_damage.wpn_damage_radius'
 WHERE n.radius > 0;
DROP TEMPORARY TABLE thrown_new;

-- /fireHeavyWeapon is no attack with the weapon in hand; both cost what the weapon says, a grenade twice that as before.
UPDATE command_table SET commandgroup = 0, healthcost_multiplier = 1, actioncost_multiplier = 1, mindcost_multiplier = 1 WHERE commandname = 'fireHeavyWeapon' AND commandgroup <> 0;
UPDATE command_table SET damage_multiplier = 1, delay_multiplier = 1 WHERE commandname IN ('fireHeavyWeapon', 'throwGrenade');
-- "It has two specials (flamesingle & flamecone) which ... can only be used 16m or closer" (a commando's guide, 2004); the acid rifle "suffers same
-- restrictions as the FT".
UPDATE command_table SET maxrangetotarget = 16 WHERE commandname IN ('flameSingle1', 'flameSingle2', 'flameCone1', 'flameCone2', 'fireAcidSingle1',
  'fireAcidSingle2', 'fireAcidCone1', 'fireAcidCone2');
UPDATE command_table SET area_length = 16 WHERE commandname IN ('flameCone1', 'flameCone2', 'fireAcidCone1', 'fireAcidCone2') AND area_length = 64;
