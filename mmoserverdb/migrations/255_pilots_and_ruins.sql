-- Doors of the two sides' theme parks (docs/FACTION_PARKS.md), written by tools/reference/faction_parks_sql.py: edit
-- that, not this. Imperial pilots get to the two trainers behind the doors of the Emperor's Retreat, whatever jobs
-- they have done there; the ruins on Dantooine let in Rebels only, as the hideout does.
--
-- Needs migration 252 and 253. Safe to run twice; without it the doors are as they were.
USE swganh;

ALTER TABLE quest_series_rooms
  ADD COLUMN IF NOT EXISTS skill VARCHAR(64) NOT NULL DEFAULT '' COMMENT 'members with this skill get in, whatever they have done';

UPDATE quest_series_rooms SET skill = 'pilot_imperial_navy_novice' WHERE series = 'emperors_retreat' AND cell_id IN (1418874, 1418878, 1418880, 1418884);

INSERT IGNORE INTO quest_series_rooms (series, cell_id, giver_id, warning, door_x, door_y, door_z, members_only, outside) VALUES
  ('rebel_hideout', 6555559, 0, '@theme_park_rebel/warning:foyer1', -6827.0, 46.9, 5518.5, 1, 1),
  ('rebel_hideout', 6555570, 0, '@theme_park_rebel/warning:foyer1', -6837.6, 52.9, 5523.0, 1, 1);

