-- How well a hull turns with its engine (docs/SPACE.md, "Parts"): a Y-wing yaws and pitches as fast as its engine says (a recording), the light first ships faster.
-- Reconstructed: a quarter faster, about 63 degrees/s, so that the first ships turn as well as before and better engines still make them better. The one other ship that is
-- known, a light fighter on the swganh wiki's page SHIP06, turns 96 degrees/s at best.
--
-- Needs migration 287; ZoneServer and this belong together. Safe to run twice; the first ships of players are changed too.
USE swganh;

ALTER TABLE ship_kits ADD COLUMN IF NOT EXISTS turn_share FLOAT NOT NULL DEFAULT 1 COMMENT 'of the yaw and pitch that the engine says' AFTER speed_share;
UPDATE ship_kits SET turn_share = 1.25 WHERE kit IN ('prototype_z95', 'prototype_tiefighter', 'prototype_hutt_light');

UPDATE ship_kit_parts SET yaw = RADIANS(IF(kit = 'prototype_z95', 49, 52)), pitch = yaw, roll = yaw WHERE kit IN ('prototype_z95', 'prototype_tiefighter', 'prototype_hutt_light') AND slot = 1;
UPDATE ship_parts p INNER JOIN ships s ON (s.id = p.ship_id) INNER JOIN ship_kit_parts k ON (k.kit = s.kit AND k.slot = p.slot) SET p.yaw = k.yaw, p.pitch = k.pitch, p.roll = k.roll
 WHERE p.slot = 1 AND p.component = 'eng_prototype' AND p.item_id IS NULL;
