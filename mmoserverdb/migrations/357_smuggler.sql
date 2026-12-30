-- Smugglers (docs/SMUGGLER.md): feigning death, dealing with recruiters, and the searches of the troops in the towns.
--
-- Run it together with the new ZoneServer. With an older one the recruiters offer smugglers two things that lead nowhere; a new one without the table
-- says so in its log, and there are neither. Safe to run twice: numbers that were changed stay as they are.
USE swganh;

CREATE TABLE IF NOT EXISTS smuggler_settings (
  name VARCHAR(32) NOT NULL PRIMARY KEY,
  value DOUBLE NOT NULL,
  source VARCHAR(255) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

-- "Wiki" is the swganh wiki. "Reconstructed": nobody knew.
INSERT IGNORE INTO smuggler_settings (name, value, source) VALUES
  ('feign_base', 30, 'percent, and the skill mod feign_death (45 to 70): 75 for the first box; that it can fail is in the client''s texts; reconstructed'),
  ('feign_enemy', 5, 'percent less for each enemy but the first; "success rate vs multiple attackers": wiki, no number; reconstructed'),
  ('feign_waits', 30, 'seconds in which the hit has to come; reconstructed'),
  ('feign_damage', 25, 'percent more of that hit; "the damage penalty ... has been reduced by a significant amount": notes of 4 September 2003; reconstructed'),
  ('feign_seconds', 5, 'before he can get up; wiki'),
  ('sell_points', 25, 'points of standing for one secret; wiki'),
  ('sell_least', 210, 'credits; wiki'),
  ('sell_most', 300, 'credits; wiki'),
  ('sell_nothing', 15, 'percent; "sometimes they pay you nothing": wiki; reconstructed'),
  ('buy_small', 20000, 'credits; the client, faction_recruiter:yes_faction_onek'),
  ('buy_small_points', 200, 'wiki'),
  ('buy_large', 100000, 'credits; the client, faction_recruiter:yes_faction_tenk'),
  ('buy_large_points', 1000, 'wiki'),
  ('buy_enemy_most', 200, 'standing with the other side with which nothing is taken from him any more; wiki'),
  ('perks_less', 10, 'percent less for what recruiters have, with Underworld I; the client'),
  ('perks_master', 25, 'the same for a master; wiki'),
  ('evade_novice', 15, 'percent; a developer, on the wiki'),
  ('evade_box', 15, 'percent more for each box of Underworld; the same'),
  ('evade_master', 20, 'percent more for a master, 95 in all; the same'),
  ('evade_range', 35, 'metres from a smuggler of the group; the same'),
  ('search_chance', 25, 'percent that a trooper stops who comes near him; 0: no searches; reconstructed'),
  ('search_range', 12, 'metres; reconstructed'),
  ('search_again', 1800, 'seconds until the next search of the same player in this zone; reconstructed'),
  ('search_passed', 120, 'seconds after a trooper let him go by; reconstructed'),
  ('search_seconds', 10, 'how long it takes, and how long he has to come back; the client''s texts'),
  ('search_leash', 6, 'metres he may move meanwhile; reconstructed'),
  ('search_rank', 5, 'the rank from which their own aren''t searched; reconstructed'),
  ('ran_away_points', 50, 'points of standing; a player''s log on the wiki'),
  ('found_points', 25, 'points of standing for who doesn''t pay; reconstructed'),
  ('fine_base', 500, 'credits; that there is a fine is in the client''s texts; reconstructed'),
  ('fine_thing', 250, 'credits more for each thing; reconstructed'),
  ('fine_most', 5000, 'credits; reconstructed'),
  ('fine_seconds', 30, 'one of their own has to say whether he pays; reconstructed');

-- "You can now /feigndeath while running and walking" (notes of 4 September 2003); the client's command table: standing, kneeling, lying prone.
UPDATE command_table SET allowInPosture = 7 WHERE commandname = 'feignDeath' AND allowInPosture = 1;

-- The recruiters' talk (migration 101).
INSERT IGNORE INTO conversation_event_types (id, description) VALUES
  (221, 'recruiter: a smuggler sells secrets'),
  (222, 'recruiter: a smuggler offers a donation'),
  (223, 'recruiter: 20000 credits'),
  (224, 'recruiter: 100000 credits');
INSERT IGNORE INTO conversation_options (id, customText, stf_file, stf_variable, event, pageLink) VALUES
  (2028, NULL, 'faction_recruiter', 'buy_faction', 222, 29),
  (2029, NULL, 'faction_recruiter', 'sell_secrets', 221, 0),
  (2031, NULL, 'faction_recruiter', 'yes_faction_onek', 223, 32),
  (2032, NULL, 'faction_recruiter', 'yes_faction_tenk', 224, 32),
  (2033, NULL, 'faction_recruiter', 'response_nothing', 0, 0);
INSERT IGNORE INTO conversation_option_batches (id, option_id) VALUES
  (2001, 2028), (2001, 2029),                     -- a neutral's greeting
  (2004, 2028),                                   -- the member's menu
  (2012, 2002), (2012, 2029),                     -- the other side's members: nothing, or a secret
  (2013, 2031), (2013, 2032), (2013, 2033);       -- how much
INSERT IGNORE INTO conversation_pages (conversation_id, page, customText, stfFile, stfVariable, option_batch, animation) VALUES
  (101, 27, '', 'faction_recruiter', 'no_faction_imp', 2010, 0),
  (101, 28, '', 'faction_recruiter', 'no_faction_reb', 2010, 0),
  (101, 29, '', 'faction_recruiter', 'interested_faction_imp', 2013, 0),
  (101, 30, '', 'faction_recruiter', 'interested_faction_reb', 2013, 0),
  (101, 31, '', 'faction_recruiter', 'bribe_fail', 2010, 0),
  (101, 32, '', 'faction_recruiter', 'bribe_success', 2010, 0);
UPDATE conversation_pages SET option_batch = 2012 WHERE conversation_id = 101 AND page = 19 AND option_batch = 2010;
