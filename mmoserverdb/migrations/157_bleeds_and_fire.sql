-- Specials that make their target bleed or burn (KNOWN_ISSUES #96; docs/COMBAT.md,
-- "Bleeding and fire").
--
-- Run it together with the new ZoneServer, which reads the new columns: without them
-- the zone has no commands. Older ones don't notice. The zones read the table when
-- they start. Safe to run twice.
USE swganh;

--   bleed_percent   each tick of the bleeding does this much of the hit's damage; 0: no
--                   bleeding of its own. A tick comes every 20 seconds (rules.cs)
--   bleed_duration  seconds in all: 120 are 6 ticks, 180 are 9
--   bleed_parts     into how many wounds it is split, each in a pool found by chance;
--                   1: all of it in the pool that was hit
--   fire_percent    the same for fire, which ticks every 10 seconds
--   fire_duration
ALTER TABLE command_table
  ADD COLUMN IF NOT EXISTS bleed_percent FLOAT NOT NULL DEFAULT 0,
  ADD COLUMN IF NOT EXISTS bleed_duration FLOAT NOT NULL DEFAULT 0,
  ADD COLUMN IF NOT EXISTS bleed_parts TINYINT UNSIGNED NOT NULL DEFAULT 1,
  ADD COLUMN IF NOT EXISTS fire_percent FLOAT NOT NULL DEFAULT 0,
  ADD COLUMN IF NOT EXISTS fire_duration FLOAT NOT NULL DEFAULT 0;

START TRANSACTION;

-- Which ones bleed: the 15 of the swganh wiki's page Bleeds (read 24 December 2026).
-- Its pages of Saber Throw 1 and 3 have bleeding too, but with "no information"; the
-- client's descriptions of the two say nothing of it, so they don't.
--
-- A fifth of the hit for each tick: the wiki, and for Polearm Action Hit 1 and 2 "ticks at
-- 1/5 strength of hit" ("Pikeman Special Attack Damage and Delay Modifiers", 26 June 2004).
-- 6 ticks for the first level and 9 for the second: "Mindshots 101" (WayneInAustin), for
-- Mind Shot; for the others the wiki's pages of the moves.
UPDATE command_table SET bleed_percent = 20, bleed_duration = 120, bleed_parts = 1
  WHERE commandname IN ('healthShot1', 'actionShot1', 'mindShot1',
    'melee1hHealthHit1', 'melee2hMindHit1', 'polearmActionHit1');
UPDATE command_table SET bleed_percent = 20, bleed_duration = 180, bleed_parts = 1
  WHERE commandname IN ('healthShot2', 'actionShot2', 'mindShot2',
    'melee1hHealthHit2', 'melee2hMindHit2', 'polearmActionHit2');

-- "It can bleed one pool for the full effectiveness, bleed one pool for 1/3 and another
-- for 2/3, or bleed each pool for 1/3" (wiki, Bleeding Shot). The Jedi's do it as well:
-- "The Bounty Hunter's bleed (as well as the Jedi saber slash bleed) ... is low damage
-- and it bleeds all HAM pools" (JustG, 12 June 2004). The wiki's pages of the two assume
-- the mind, with 25 and 50%, but say that nothing is known. Bleeding Shot's 120 seconds
-- and the times of Saber Slash: reconstructed.
UPDATE command_table SET bleed_percent = 20, bleed_duration = 120, bleed_parts = 3
  WHERE commandname IN ('bleedingShot', 'saberSlash1');
UPDATE command_table SET bleed_percent = 20, bleed_duration = 180, bleed_parts = 3
  WHERE commandname = 'saberSlash2';

-- Torso Shot burns for "exactly 60.0% of the highest Torso Shot", measured in ten tests
-- (the wiki's Bounty Hunter 9 (Source)). There a single shot burnt at least four times
-- and one of three shots six times, so not the 30 seconds of the wiki's page: 60, as the
-- flamethrower.
UPDATE command_table SET fire_percent = 60, fire_duration = 60 WHERE commandname = 'torsoShot';

-- "The fire dot for a Flamethrower attack is 10% of the initial damage", "5 or 6 ticks ie
-- 50 or 60 seconds" ("All you want to know about Commando specials", Zhorx, August 2004).
-- Another commando had 20% ("History of the Commando profession", Hellshot, 27 April 2004).
UPDATE command_table SET fire_percent = 10, fire_duration = 60
  WHERE commandname IN ('flameSingle1', 'flameSingle2', 'flameCone1', 'flameCone2');

COMMIT;
