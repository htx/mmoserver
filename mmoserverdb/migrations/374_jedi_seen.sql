-- Jedi that show themselves, and bounty hunters after them (docs/JEDI.md, "Seen as a Jedi", "Hunted").
--
-- Needs migrations 358 and 367. Safe to run twice. Without it the zones run as before, and nobody is known as a Jedi.
USE swganh;

CREATE TABLE IF NOT EXISTS jedi_visibility (
  character_id BIGINT(20) UNSIGNED NOT NULL,
  value FLOAT NOT NULL DEFAULT 0 COMMENT 'how visible he was at value_at; it fades from there',
  value_at BIGINT(20) NOT NULL DEFAULT 0 COMMENT 'seconds since 1970, as all times here',
  planet_id INT(11) UNSIGNED NOT NULL DEFAULT 0 COMMENT 'where he was at seen_at',
  x FLOAT NOT NULL DEFAULT 0,
  z FLOAT NOT NULL DEFAULT 0,
  seen_at BIGINT(20) NOT NULL DEFAULT 0 COMMENT 'written every few seconds while he is in the game; 0: he has left',
  hunted_at BIGINT(20) NOT NULL DEFAULT 0 COMMENT 'when a bounty hunter has had him last',
  PRIMARY KEY (character_id),
  KEY seen (seen_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci COMMENT='Jedi whom somebody has seen as one';

ALTER TABLE character_bounties MODIFY target_player BIGINT(20) UNSIGNED NOT NULL DEFAULT 0 COMMENT 'a Jedi as the mark; 0: an NPC';
ALTER TABLE character_bounties ADD COLUMN IF NOT EXISTS taken_at BIGINT(20) NOT NULL DEFAULT 0 COMMENT 'a Jedi: when the mission was taken';
ALTER TABLE character_bounties ADD INDEX IF NOT EXISTS target_player (target_player);

INSERT IGNORE INTO jedi_settings (name, value, source) VALUES
  ('visibility_most', 1000, 'it goes no higher; our own choice'),
  ('visibility_listed', 250, 'from there on bounty hunters can find him at their terminals; our own choice'),
  ('visibility_fades_seconds', 1814400, 'from the most to nothing: "completely clear their visibility after 3 weeks", update notes, 21 September 2004'),
  ('visibility_range', 32, 'metres; the game''s help on visibility, April 2005'),
  ('visibility_saber', 10, 'for whoever sees him equip a lightsaber (half of it from somebody of no side); our own choice'),
  ('visibility_fight', 10, 'begin a fight with one; our own choice'),
  ('visibility_power', 2, 'use a power that costs Force; our own choice');

INSERT IGNORE INTO bounty_settings (name, value, source) VALUES
  ('jedi_boxes', 3, 'boxes of Investigation a hunter needs for Jedi (5: only masters); "any BH eligible to accept a Jedi Bounty Mission (at Investigation III)", February 2005'),
  ('jedi_hunters', 5, 'hunters after one Jedi at most; wiki, Player Bounties'),
  ('jedi_offers', 5, 'Jedi on one list of a terminal at most; our own choice'),
  ('jedi_strikes_back', 300, 'seconds after his last blow or the hunter''s that a Jedi may attack his hunter; our own choice');
