-- What bounty hunters fight with (docs/COMBAT.md, "The bounty hunter's moves").
--
-- Data only: it works with an older ZoneServer as well. Safe to run twice; numbers that somebody has changed since stay as they are.
USE swganh;

-- The light lightning cannon was in the rifles' group (16), so its own moves, which ask for a heavy weapon (512), refused it: they never worked. It took
-- the rifle's moves instead. "The LLC is a heavy weapon" (swganh wiki, Bounty Hunter 1 (Source)). For new ones and those already made.
UPDATE item_family_attribute_defaults d
  JOIN attributes a ON a.id = d.attribute_id AND a.name = 'weapon_group'
  SET d.attribute_value = '512'
  WHERE d.item_type_id = 2351 AND d.attribute_value = '16';
UPDATE item_attributes ia
  JOIN items i ON i.id = ia.item_id AND i.item_type = 2351
  JOIN attributes a ON a.id = ia.attribute_id AND a.name = 'weapon_group'
  SET ia.value = '512' WHERE ia.value = '16';

-- "This special can only be done within 16 meters" (wiki, Bounty Hunter 6 (Source), tests of November 2003); "the maximum range is ~17 meters" (FAQ of 24
-- September 2003). Ordinary shots still reach as far as the weapon.
UPDATE command_table SET maxrangetotarget = 16
  WHERE commandname IN ('fireLightningSingle1', 'fireLightningSingle2', 'fireLightningCone1', 'fireLightningCone2') AND maxrangetotarget = 64;
UPDATE command_table SET area_length = 16 WHERE commandname IN ('fireLightningCone1', 'fireLightningCone2') AND area_length = 64;

-- The time of the two moves that nobody measured: the wiki's pages.
UPDATE command_table SET delay_multiplier = 2.5 WHERE commandname IN ('fastBlast', 'fireLightningCone2') AND delay_multiplier = 3;

-- What the moves cost, as the wiki's pages of the twelve abilities have it; the base data had whole numbers only.
UPDATE command_table SET healthcost_multiplier = 0.5, actioncost_multiplier = 1.25, mindcost_multiplier = 0.5
  WHERE commandname IN ('bleedingShot', 'eyeShot', 'torsoShot', 'fastBlast') AND healthcost_multiplier = 1 AND actioncost_multiplier = 1 AND mindcost_multiplier = 1;
UPDATE command_table SET healthcost_multiplier = 2.5, actioncost_multiplier = 2.5, mindcost_multiplier = 0.5
  WHERE commandname = 'underHandShot' AND healthcost_multiplier = 3 AND actioncost_multiplier = 3 AND mindcost_multiplier = 1;
UPDATE command_table SET healthcost_multiplier = 2.25, actioncost_multiplier = 1.25, mindcost_multiplier = 0.5
  WHERE commandname = 'knockdownFire' AND healthcost_multiplier = 2 AND actioncost_multiplier = 1 AND mindcost_multiplier = 1;
UPDATE command_table SET healthcost_multiplier = 0.5, actioncost_multiplier = 1.5, mindcost_multiplier = 1.5
  WHERE commandname = 'confusionShot' AND healthcost_multiplier = 1 AND actioncost_multiplier = 2 AND mindcost_multiplier = 2;
UPDATE command_table SET healthcost_multiplier = 1.75, actioncost_multiplier = 2.5, mindcost_multiplier = 0.5
  WHERE commandname = 'sprayShot' AND healthcost_multiplier = 2 AND actioncost_multiplier = 3 AND mindcost_multiplier = 1;
UPDATE command_table SET actioncost_multiplier = 1.5
  WHERE commandname IN ('fireLightningSingle1', 'fireLightningSingle2', 'fireLightningCone1', 'fireLightningCone2') AND actioncost_multiplier = 2;
