-- The scripts are C# now (docs/SCRIPTING.md): their paths, and the tutorial
-- and the theater managers' quest, which the zones start like any other script.

UPDATE swganh.config_zone_scripts SET file = REPLACE(file, '.lua', '.cs')
 WHERE file IN ('script/world/common/weather.lua', 'script/world/common/login_reporter.lua', 'script/dev/event_logger.lua');
UPDATE swganh.command_table SET scripthook = 'script/commands/burstrun.cs'
 WHERE scripthook = 'script/commands/burstrun.lua';

-- The old NPC experiments on Tatooine and Corellia, off since migration 121,
-- are gone.
DELETE FROM swganh.config_zone_scripts WHERE file LIKE 'script/dev/%.lua';

INSERT INTO swganh.config_zone_scripts (planet_id, file, priority)
SELECT planet_id, 'script/tutorial/tutorial.cs', 0 FROM swganh.planet WHERE name = 'tutorial'
   AND NOT EXISTS (SELECT 1 FROM swganh.config_zone_scripts WHERE file = 'script/tutorial/tutorial.cs');
-- Where there are theaters.
INSERT INTO swganh.config_zone_scripts (planet_id, file, priority)
SELECT DISTINCT planet_id, 'script/quests/crowd_pleaser.cs', 0 FROM swganh.persistent_npcs WHERE family = 13
   AND NOT EXISTS (SELECT 1 FROM swganh.config_zone_scripts WHERE file = 'script/quests/crowd_pleaser.cs');
