-- What a character brings along when he leaves a zone and comes back: the food and drink
-- in his stomach and the buffs running on him (KNOWN_ISSUES #99, #100).
--
-- Run it together with the new ZoneServer, which reads and writes the table. Older ones
-- don't notice. Safe to run twice.
USE swganh;

--   food, drink  what is in the stomach, 0 to 100
--   buffs        family;icon;strength;uses;ms left;outlives death;stat=amount,... of
--                each, with | between them (src/Common/BuffRules.h)
--   saved_at     seconds since 1970, by the database's clock: time goes on for both
--                while the player is away
-- health_current, action_current and mind_current in character_attributes are saved with
-- what the buffs have put in.
CREATE TABLE IF NOT EXISTS character_condition (
  character_id BIGINT(20) UNSIGNED NOT NULL,
  food FLOAT NOT NULL DEFAULT 0,
  drink FLOAT NOT NULL DEFAULT 0,
  buffs TEXT NOT NULL,
  saved_at BIGINT(20) NOT NULL,
  PRIMARY KEY (character_id),
  CONSTRAINT fk_character_condition_character FOREIGN KEY (character_id) REFERENCES characters (id) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

-- character_buffs and character_buff_attributes, which had the buffs before, aren't used
-- any more. They held what somebody had for ten minutes at most, so nothing is taken over.
