-- Light hulls turn better than migrations 289 and 290 had it: the first ships about 80 degrees/s at best, between what their engines say (49 to 52) and the 96 of the one
-- light fighter that is known (swganh wiki, SHIP06). The others follow by how fast they begin to turn, as before; a Y-wing turns as its engine says. Reconstructed.
--
-- Needs migration 290. Safe to run twice.
USE swganh;

UPDATE ship_kits SET turn_share = ROUND(1 + 0.6 * (GREATEST(80, LEAST(600, yaw_gain)) - 80) / 520, 2) WHERE gain > 0 AND device_model <> '';
