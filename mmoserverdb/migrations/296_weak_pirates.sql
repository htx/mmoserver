-- Whom new pilots meet (docs/SPACE.md, "NPCs' ships"): the weakest ships, above Tatooine, Naboo and Corellia, attack one at a time, aim worse, and leave a pilot alone for a
-- while after he has destroyed one of them. The others stay as they are: all who see somebody attack him. Our own choice.
--
-- Needs migration 283 and the ZoneServer of the same day. Safe to run twice.
USE swganh;

ALTER TABLE space_npcs
  ADD COLUMN IF NOT EXISTS attackers TINYINT UNSIGNED NOT NULL DEFAULT 0 COMMENT 'so many at most attack a player at a time, besides those he shoots at; 0: all who see him',
  ADD COLUMN IF NOT EXISTS spread FLOAT NOT NULL DEFAULT 0.022 COMMENT 'by how much their shots miss at most: radians, 0.022 is 9 m at 400 m',
  ADD COLUMN IF NOT EXISTS pause_seconds SMALLINT UNSIGNED NOT NULL DEFAULT 0 COMMENT 'how long nobody attacks a player who has destroyed one';
UPDATE space_npcs SET attackers = 1, spread = 0.035, pause_seconds = 20 WHERE kit LIKE '%\\_tier1';
