-- Harvesting in groups and by the place, foraging, and what a scout can tell of a creature (docs/SCOUT.md, KNOWN_ISSUES #175).
--
-- Without this one scout harvests a corpse, for as much experience as it has units, and everybody sees all of a creature's
-- lines, as before. Safe to run twice; numbers that were changed stay.
USE swganh;

INSERT IGNORE INTO scout_settings (name, value, source) VALUES
  -- A post by Lunariel, who measured it, on the swganh wiki (Creature Harvesting 1 and 2 (Source), oldid 15229): units =
  -- (100 + skill) / 100 * what a creature of the level is worth * the richness of the place.
  ('harvest_by_level', 2, '1: units by that formula alone (also on the wiki, Player - Adult Creature Harvesting); 0: by the creature''s own quantity from the 2004 guide, more or less by the place; 2: what is more; our own choice'),
  ('harvest_least', 6, 'percent: richness of the poorest place; reconstructed ("a lower cap")'),
  ('harvest_best', 16, 'percent: of the richest; "the highest I''ve seen is above 15%"'),
  ('harvest_scrawny', 9, 'percent: below it the creature was scrawny; Lunariel'),
  ('harvest_fat', 13.5, 'percent: above it the creature was fat; Lunariel'),
  ('harvest_group', 20, 'percent more in a group; players'' tests of 19 February 2005, Creature Harvesting 5 and 6 (Source)'),
  ('harvest_ranger', 30, 'percent more with a ranger in the group; the same'),
  ('harvest_master_ranger', 40, 'percent more with a master ranger; the same'),
  ('harvest_group_range', 64, 'metres: how near the other one has to be; players'' test of 23 March 2005, Creature Harvesting 4 (Source)'),
  -- Foraging: "Maximum items: 1 at Foraging Mod +5, 2 at +25, 3 at +50" (Using Forage, oldid 69536). Of 100 searches a master
  -- ranger's found 3 things once on Tatooine, 3 things twice and 2 things three times on Endor (Forage 4 (Source)); in
  -- percent of the searches that find something.
  ('forage_two', 25, 'foraging: from here on sometimes two things; wiki'),
  ('forage_three', 50, 'foraging: from here on sometimes three; wiki'),
  ('forage_two_poor', 1, 'percent, on Corellia, Naboo, Rori, Talus and Tatooine; reconstructed (none in 100)'),
  ('forage_three_poor', 1, 'percent; one player''s count'),
  ('forage_two_rich', 4, 'percent, on the other planets; one player''s count'),
  ('forage_three_rich', 3, 'percent; one player''s count'),
  -- What creature_knowledge tells of a creature: a player's list, Creature Knowledge (Skill Modifier), oldid 61146.
  ('know_aggressive', 5, 'creature_knowledge: aggressive, stalker; wiki'),
  ('know_tamable', 10, 'tamable; wiki'),
  ('know_resources', 20, 'hide and meat; wiki'),
  ('know_deathblow', 30, 'deathblows; wiki'),
  ('know_ferocity', 40, 'ferocity; wiki'),
  ('know_level', 50, 'difficulty level; wiki'),
  ('know_attack_1', 70, 'the first special attack; wiki'),
  ('know_attack_2', 80, 'the second one; wiki'),
  ('know_tohit', 90, 'base to-hit; wiki'),
  ('know_damage', 100, 'damage; wiki');
