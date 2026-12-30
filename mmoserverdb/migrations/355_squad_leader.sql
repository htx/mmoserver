-- Squad leaders (docs/SQUAD_LEADER.md): the numbers of their orders and what they call out with them.
--
-- Run it together with the new ZoneServer. An older one doesn't notice; a new one without the tables says so in its log, and the orders do
-- nothing. Safe to run twice: numbers that were changed stay as they are.
USE swganh;

CREATE TABLE IF NOT EXISTS squad_settings (
  name VARCHAR(32) NOT NULL PRIMARY KEY,
  value DOUBLE NOT NULL,
  source VARCHAR(255) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

-- "Wiki" is the swganh wiki, whose costs are what players saw. "Reconstructed": nobody knew.
INSERT IGNORE INTO squad_settings (name, value, source) VALUES
  ('cost_member', 0.1, 'of the cost for each member besides the leader; "costs more ... based on how many group members": the client; reconstructed'),
  ('steady_health', 0, 'wiki'),
  ('steady_action', 252, 'wiki, seen by a player'),
  ('steady_mind', 252, 'wiki, seen by a player'),
  ('steady_accuracy', 40, 'points of accuracy for the next attack, and the leader''s mod steadyaim (10); reconstructed'),
  ('steady_seconds', 30, 'for how long it waits for an attack, as /aim'),
  ('formup_health', 0, ''),
  ('formup_action', 100, 'reconstructed'),
  ('formup_mind', 100, 'as in the command table before'),
  ('boost_health', 0, 'wiki'),
  ('boost_action', 68, 'wiki, "will assume 68"'),
  ('boost_mind', 68, 'wiki, "will assume 68"'),
  ('rally_health', 0, 'wiki'),
  ('rally_action', 275, 'wiki, "regression points to 275 being a base"'),
  ('rally_mind', 275, 'wiki, the same'),
  ('rally_chance', 80, 'percent; that it can fail is in the client''s texts; reconstructed'),
  ('rally_seconds', 60, 'wiki'),
  ('rally_range', 65, 'metres; wiki, and a squad leader of 2004'),
  ('rally_accuracy', 20, 'points; "to a somewhat hard to notice extent"; reconstructed'),
  ('rally_defense', 20, 'points of melee and ranged defense; reconstructed'),
  ('rally_states', 10, 'points of defense against dizzy, stun, blind, intimidate and knockdown; reconstructed'),
  ('retreat_health', 0, 'wiki'),
  ('retreat_action', 375, 'wiki, "regression seems to point at 375"'),
  ('retreat_mind', 375, 'wiki, the same'),
  ('retreat_seconds', 20, 'wiki'),
  ('retreat_again', 20, 'seconds until the next; wiki'),
  ('volley_health', 25, 'wiki'),
  ('volley_action', 50, 'wiki'),
  ('volley_mind', 100, 'wiki'),
  ('volley_chance', 60, 'percent, and the leader''s mod volley (10); after the wiki''s proposal (50); reconstructed'),
  ('volley_range', 64, 'metres; wiki'),
  ('chance_member', 1.25, 'percent less for each member, for rally and volley: the wiki''s proposal'),
  ('call_seconds', 30, 'between two shouts; wiki, and a squad leader of 2004'),
  ('experience', 2, 'times the combat experience of all members; wiki');

-- What a leader calls out with an order (/setsteadyaim, /setformup, /setboostmorale, /setretreat).
CREATE TABLE IF NOT EXISTS character_calls (
  character_id BIGINT UNSIGNED NOT NULL,
  command VARCHAR(16) NOT NULL,
  call_text VARCHAR(255) CHARACTER SET utf8mb4 NOT NULL,
  PRIMARY KEY (character_id, command)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

-- The shot of a volley is an ordinary one, at the leader's target, in its turn.
UPDATE command_table SET commandgroup = 1, damage_multiplier = 1, delay_multiplier = 1 WHERE commandname = 'volleyFireAttack';
-- The costs are in squad_settings.
UPDATE command_table SET healthcost = 0, actioncost = 0, mindcost = 0 WHERE commandname IN ('steadyaim', 'formup', 'boostmorale', 'rally', 'retreat', 'volleyFire');
