-- What the tutorial's soldier, mission officer and Quartermaster do is the
-- tutorial script's now (data/script/tutorial/station.cs): their talk is a
-- script's, family 13. The pages and answers stay as they are.
UPDATE swganh.persistent_npcs SET family = 13 WHERE id IN (47513085665, 47513085683, 47513085685);

-- The prompt for the welcome mail, on every planet but the station.
INSERT INTO swganh.config_zone_scripts (planet_id, file, priority)
SELECT planet_id, 'script/world/common/welcome_mail.cs', 0 FROM swganh.config_zone_scripts
 WHERE file = 'script/world/common/login_reporter.cs' AND planet_id NOT IN (SELECT planet_id FROM swganh.planet WHERE name = 'tutorial')
   AND NOT EXISTS (SELECT 1 FROM swganh.config_zone_scripts WHERE file = 'script/world/common/welcome_mail.cs');
