-- Which specials hit several body parts (docs/COMBAT.md, "Where a hit lands").
--
-- Run it together with the new ZoneServer, which reads the new column: without it
-- the zone has no commands. The zones read the table when they start. Safe to
-- run twice.
USE swganh;

--   hit_parts  the damage is split evenly over this many body parts, each found
--              by chance; they may be the same. 1: all of it goes to one
ALTER TABLE command_table
  ADD COLUMN IF NOT EXISTS hit_parts TINYINT UNSIGNED NOT NULL DEFAULT 1;

-- "Selects two Random Pools, hits those and applies the damage evenly between the
-- two pools", and three for the second level (swganh wiki, the pages of these six
-- moves, read 23 December 2026; Scatter Shot 1 also in "Carbineer Specials Info",
-- TAfirehawk, 23 September 2004).
UPDATE command_table SET hit_parts = 2
  WHERE commandname IN ('scatterShot1', 'melee1hScatterHit1', 'unarmedCombo1');
UPDATE command_table SET hit_parts = 3
  WHERE commandname IN ('scatterShot2', 'melee1hScatterHit2', 'unarmedCombo2');

-- These nine had a chance for each of the three pools, and always hit health. None
-- of them aims at a pool. Double Tap and Full Auto Single 2 hit one, by chance
-- ("delay and damage mods for all pistol specials", djswift2k, 21 September 2004;
-- "Carbineer Specials Info"). Full Auto Single 1 the same: reconstructed.
UPDATE command_table SET health_hit_chance = 0, action_hit_chance = 0, mind_hit_chance = 0
  WHERE commandname IN ('scatterShot1', 'scatterShot2', 'melee1hScatterHit1', 'melee1hScatterHit2',
    'unarmedCombo1', 'unarmedCombo2', 'doubleTap', 'fullAutoSingle1', 'fullAutoSingle2');
