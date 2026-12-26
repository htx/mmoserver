-- Scouts and rangers: the numbers of /maskscent, /conceal and /areatrack, uses for camouflage kits (docs/SCOUT.md, KNOWN_ISSUES #172).
--
-- Without this the zone does nothing for these commands, as before. Safe to run twice; numbers that were changed stay.
USE swganh;

CREATE TABLE IF NOT EXISTS scout_settings (
  name VARCHAR(32) NOT NULL,
  value DOUBLE NOT NULL,
  source VARCHAR(255) NOT NULL,
  PRIMARY KEY (name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;

-- The wiki is the swganh wiki, with the posts of the official forums it quotes: Mask Scent (Ability), oldid 61165, Conceal
-- (Ability), 74591. The chance: hide_base + skill - level of who looks. It comes near what players tell: with 100 points a
-- level 90 notices half of the time, a level 95 a quarter to half, a level 122 seven times of ten, what is above never misses.
INSERT IGNORE INTO scout_settings (name, value, source) VALUES
  ('hide_range', 64, 'metres: where a creature looks for somebody hidden, once; wiki'),
  ('hide_attack_range', 40, 'metres: one that notices him closer than this attacks; notes of 8 October 2003'),
  ('hide_base', 50, 'percent, and one more for each point of skill, one less for each level; reconstructed after players'' posts, wiki'),
  ('hide_level_max', 122, 'nobody hides from a higher level; players'' posts, wiki'),
  ('hide_most', 95, 'percent, the best chance with /maskscent; wiki'),
  ('conceal_most', 98, 'percent, the best chance with /conceal; wiki, a ranger FAQ'),
  ('conceal_bonus', 3, 'percent: camouflage is a little better; wiki'),
  ('conceal_other', 10, 'percent less for whom a ranger conceals, "to a lesser degree" (the client); how much is reconstructed'),
  ('hide_prone', 25, 'percent more lying down; "between 5%-35% over running", a guide on the wiki; reconstructed'),
  ('hide_kneeling', 10, 'percent more kneeling; reconstructed'),
  ('hide_running', 10, 'percent less running or riding; reconstructed as hide_prone'),
  ('hide_near', 20, 'percent less right beside it, none at hide_range; that nearness counts: wiki; how much is reconstructed'),
  ('mask_seconds_point', 6, 'seconds for each point of mask_scent: 7 minutes with 70, 10 with 100; post and page on the wiki'),
  ('conceal_seconds', 300, 'seconds of camouflage, and conceal_seconds_point for each point; reconstructed'),
  ('conceal_seconds_point', 12, '25 minutes with 100 points; post of 18 October 2003 on the wiki'),
  ('hide_wait', 70, 'seconds until he can hide again after he was noticed, less hide_wait_point for each point; wiki'),
  ('hide_wait_point', 0.5, '60 seconds with 20 points, 20 with 100; wiki'),
  ('hide_wait_least', 5, 'seconds; wiki'),
  ('hide_experience_wait', 60, 'seconds until the same creature brings the same player experience again; our own choice'),
  ('mask_experience', 3, 'scouting experience for each level of a creature that doesn''t notice him; wiki, a ranger FAQ'),
  ('conceal_experience', 2, 'the same for the ranger with /conceal; wiki, a ranger FAQ'),
  ('track_range', 500, 'metres that /areatrack reaches, the same for every ranger; Area Track, oldid 60698 (another post: 250, and 50 more for each box)'),
  ('track_seconds', 4, 'how long he looks; Area Track, oldid 60698');

-- Camouflage kits say how often they can be used ("quantity"); crafted ones do already, 5 to 20 times. For those that
-- don't: 5, the least a crafted one has.
INSERT IGNORE INTO item_family_attribute_defaults (family_id, item_type_id, attribute_id, attribute_value, attribute_value_max, attribute_order, attribute_type)
  SELECT 25, t.id, a.id, '5', '', 3, 0 FROM item_types t INNER JOIN attributes a ON (a.name = 'quantity')
    WHERE t.object_string LIKE 'object/tangible/scout/camokit/%';
