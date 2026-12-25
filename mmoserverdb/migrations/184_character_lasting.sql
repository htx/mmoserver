-- What a character bleeds, burns, is poisoned or diseased by goes with him when he leaves a zone:
-- logging out and travelling don't cure (KNOWN_ISSUES #112).
--
-- Run it together with the new ZoneServer, which reads and writes the table. Older ones
-- don't notice. A new ZoneServer without the table runs, and forgets it at logout as before.
-- Safe to run twice.
USE swganh;

--   lasting   for each: kind;pool;points of a tick;ms between two ticks;ms to the next;ticks to
--             come;attacker;wounds of a tick;battle fatigue;% more damage and more wounds for each
--             point of battle fatigue;part of a wound;source;1 if another one adds up, with |
--             between them (src/Common/LastingRules.h)
-- Time stands still for it while the player is away. Who suffers from nothing has no row.
CREATE TABLE IF NOT EXISTS character_lasting (
  character_id BIGINT(20) UNSIGNED NOT NULL,
  lasting TEXT NOT NULL,
  PRIMARY KEY (character_id),
  CONSTRAINT fk_character_lasting_character FOREIGN KEY (character_id) REFERENCES characters (id) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8;
