-- How many were in the owner's group (on the planet) when a mission was
-- accepted. Its reward is shared by that many, or by the group's present
-- size if it has grown since ("... recalculated to reflect the newly added
-- members", mission/mission_generic in the client). 1: alone.
ALTER TABLE swganh.character_missions
  ADD COLUMN IF NOT EXISTS group_size smallint(5) unsigned NOT NULL DEFAULT 1;
