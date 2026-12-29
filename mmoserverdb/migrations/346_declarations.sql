-- The stations where pilots of the Rebels and the Empire declare for their side (docs/SPACE.md, "Players against players"), and those that let pilots into the Kessel system where the
-- client's map has them. Written by tools/reference/declarations_sql.py: edit that, not this. Where they are and what they say is the client's.
--
-- Needs migrations 311 and 335. Safe to run twice; after 335 is run again this one has to be too.
USE swganh;

ALTER TABLE space_stations ADD COLUMN IF NOT EXISTS conversation INT UNSIGNED NOT NULL DEFAULT 0 COMMENT '0: 2700 and its id';
ALTER TABLE ships ADD COLUMN IF NOT EXISTS declared TINYINT UNSIGNED NOT NULL DEFAULT 0 COMMENT 'while it flies: its owner has declared for his side as a pilot, until he lands';
REPLACE INTO space_stations (id, zone, lands_on, name_key, model, x, y, z, arrive_x, arrive_y, arrive_z, radius, conversation) VALUES
  (14, 10, 10, 'spacestation_rebel', 'object/ship/shared_spacestation_rebel.iff', -1463, 318, -1012, -1463, 318, -12, 600, 2715),
  (15, 10, 10, 'spacestation_rebel', 'object/ship/shared_spacestation_rebel.iff', -7132, 2340, 2014, -6214.3, 2038.9, 1754.9, 600, 2715),
  (16, 12, 12, 'spacestation_rebel', 'object/ship/shared_spacestation_rebel.iff', 5522, 3202, 5997, 4891.5, 2836.4, 5312.3, 600, 2715),
  (17, 12, 12, 'spacestation_rebel', 'object/ship/shared_spacestation_rebel.iff', -3979, 5432, -4565, -3489.9, 4764.3, -4003.8, 600, 2715),
  (18, 12, 12, 'spacestation_imperial', 'object/ship/shared_spacestation_imperial.iff', 178, -4785, -6402, 155.7, -4186.5, -5601.2, 600, 2714),
  (19, 12, 12, 'spacestation_imperial', 'object/ship/shared_spacestation_imperial.iff', -2629, 3585, 3269, -2152.6, 2935.3, 2676.6, 600, 2714),
  (20, 13, 13, 'spacestation_imperial', 'object/ship/shared_spacestation_imperial.iff', 6092, 6223, -6731, 5538.5, 5657.6, -6119.5, 600, 2714),
  (21, 13, 13, 'spacestation_imperial', 'object/ship/shared_spacestation_imperial.iff', 4842, -5316, -4222, 4261.3, -4678.5, -3715.7, 600, 2714),
  (22, 14, 14, 'spacestation_imperial', 'object/ship/shared_spacestation_imperial.iff', 5773, -6359, 6976, 5251.3, -5784.3, 6345.5, 600, 2714),
  (23, 14, 14, 'spacestation_imperial', 'object/ship/shared_spacestation_imperial.iff', -5716, 7198, 2009, -5108.5, 6432.9, 1795.5, 600, 2714),
  (24, 19, 19, 'spacestation_rebel', 'object/ship/shared_spacestation_rebel.iff', 1799, -2458, -3680, 1422.4, -1943.5, -2909.7, 600, 2715),
  (25, 19, 19, 'spacestation_imperial', 'object/ship/shared_spacestation_imperial.iff', -1798, 2649, 401, -1240.8, 1828, 276.7, 600, 2714),
  (26, 20, 20, 'spacestation_imperial', 'object/ship/shared_spacestation_imperial.iff', 3511, 1774, 944, 2643.1, 1335.5, 710.6, 600, 2714),
  (27, 24, 24, 'spacestation_imperial', 'object/ship/shared_spacestation_imperial.iff', -4190, 1539, 4596, -3536, 1298.8, 3878.6, 600, 2714),
  (28, 24, 24, 'spacestation_imperial', 'object/ship/shared_spacestation_imperial.iff', -6798, 4998, 4760, -6096.3, 4482.1, 4268.7, 600, 2714),
  (29, 24, 24, 'spacestation_imperial', 'object/ship/shared_spacestation_imperial.iff', 85, -342, -57, 85, -342, 943, 600, 2714);
UPDATE space_stations SET x = -4200, y = -3000, z = -6000, arrive_x = -3669.3, arrive_y = -2621, arrive_z = -5241.9 WHERE id = 11;
UPDATE space_stations SET x = 6200, y = 5000, z = 6000, arrive_x = 5578.3, arrive_y = 4498.6, arrive_z = 5398.3 WHERE id = 12;
UPDATE space_stations SET x = 4000, y = 200, z = -4700, arrive_x = 3352.2, arrive_y = 167.6, arrive_z = -3938.9 WHERE id = 13;
UPDATE space_spawns SET x = 268, y = -1023, z = -799 WHERE zone = 10 AND kit = 'blacksun_fighter_s01_tier1' AND x = -536 AND y = -400 AND z = -898;
UPDATE space_spawns SET x = -2098, y = -460, z = -296 WHERE zone = 24 AND kit = 'imp_tie_fighter_tier4' AND x = -984 AND y = -400 AND z = -174;

INSERT IGNORE INTO conversation_event_types (id, description) VALUES (220, 'space station: declares for his side');
DELETE FROM conversation_pages WHERE conversation_id BETWEEN 2714 AND 2715;
DELETE FROM conversation_option_batches WHERE id BETWEEN 271400 AND 271599;
DELETE FROM conversation_options WHERE id BETWEEN 284000 AND 285999;
REPLACE INTO conversations (id, description) VALUES
  (2714, 'Space station: declares Imperial pilots'),
  (2715, 'Space station: declares Rebel pilots');
REPLACE INTO conversation_pages (conversation_id, page, customText, stfFile, stfVariable, option_batch, animation) VALUES
  (2714, 1, '', 'conversation/pvp_station_imperial', 's_afe52489', 271401, 0),
  (2714, 2, '', 'conversation/pvp_station_imperial', 's_7b492de4', 0, 0),
  (2714, 3, '', 'conversation/pvp_station_imperial', 's_25329880', 271403, 0),
  (2714, 4, '', 'conversation/pvp_station_imperial', 's_1e8d6243', 0, 0),
  (2714, 5, '', 'conversation/pvp_station_imperial', 's_ef2a0e9c', 271405, 0),
  (2714, 6, '', 'conversation/pvp_station_imperial', 's_41ebf230', 271406, 0),
  (2714, 7, '', 'conversation/pvp_station_imperial', 's_48f82131', 0, 0),
  (2714, 8, '', 'conversation/pvp_station_imperial', 's_f48e8567', 0, 0),
  (2714, 9, '', 'conversation/pvp_station_imperial', 's_2e491159', 0, 0),
  (2714, 10, '', 'conversation/pvp_station_imperial', 's_358253b2', 0, 0),
  (2714, 11, '', 'conversation/pvp_station_imperial', 's_e8cb2563', 0, 0),
  (2714, 12, '-', '', '', 0, 0),
  (2714, 13, 'You have declared already, pilot.', '', '', 0, 0),
  (2714, 14, 'This isn''t your ship. We only take its owner''s word for it.', '', '', 0, 0),
  (2715, 1, '', 'conversation/pvp_station_rebel', 's_e7fb4e63', 271501, 0),
  (2715, 2, '', 'conversation/pvp_station_rebel', 's_62e7ee', 0, 0),
  (2715, 3, '', 'conversation/pvp_station_rebel', 's_d2cd41a5', 271503, 0),
  (2715, 4, '', 'conversation/pvp_station_rebel', 's_b780e818', 0, 0),
  (2715, 5, '', 'conversation/pvp_station_rebel', 's_e4046084', 271505, 0),
  (2715, 6, '', 'conversation/pvp_station_rebel', 's_392e22', 271506, 0),
  (2715, 7, '', 'conversation/pvp_station_rebel', 's_48f82131', 0, 0),
  (2715, 8, '', 'conversation/pvp_station_rebel', 's_514ace33', 0, 0),
  (2715, 9, '', 'conversation/pvp_station_rebel', 's_17456755', 0, 0),
  (2715, 10, '', 'conversation/pvp_station_rebel', 's_358253b2', 0, 0),
  (2715, 11, '', 'conversation/pvp_station_rebel', 's_223d8c5f', 271511, 0),
  (2715, 12, '', 'conversation/pvp_station_rebel', 's_1ef0f7f', 0, 0),
  (2715, 13, 'You have declared already, pilot.', '', '', 0, 0),
  (2715, 14, 'This isn''t your ship. We only take its owner''s word for it.', '', '', 0, 0);
REPLACE INTO conversation_options (id, customText, stf_file, stf_variable, event, pageLink) VALUES
  (284010, '', 'conversation/pvp_station_imperial', 's_370822d1', 220, 2),
  (284011, '', 'conversation/pvp_station_imperial', 's_dd67013', 0, 3),
  (284012, '', 'conversation/pvp_station_imperial', 's_457a7010', 0, 4),
  (284030, '', 'conversation/pvp_station_imperial', 's_3a7768e6', 0, 5),
  (284031, '', 'conversation/pvp_station_imperial', 's_626fe576', 0, 6),
  (284032, '', 'conversation/pvp_station_imperial', 's_370822d1', 220, 2),
  (284033, '', 'conversation/pvp_station_imperial', 's_457a7010', 0, 4),
  (284050, '', 'conversation/pvp_station_imperial', 's_370822d1', 220, 2),
  (284051, '', 'conversation/pvp_station_imperial', 's_626fe576', 0, 6),
  (284052, '', 'conversation/pvp_station_imperial', 's_457a7010', 0, 4),
  (284060, '', 'conversation/pvp_station_imperial', 's_370822d1', 220, 2),
  (284061, '', 'conversation/pvp_station_imperial', 's_3a7768e6', 0, 5),
  (284062, '', 'conversation/pvp_station_imperial', 's_457a7010', 0, 4),
  (285010, '', 'conversation/pvp_station_rebel', 's_370822d1', 220, 2),
  (285011, '', 'conversation/pvp_station_rebel', 's_dd67013', 0, 3),
  (285012, '', 'conversation/pvp_station_rebel', 's_457a7010', 0, 4),
  (285030, '', 'conversation/pvp_station_rebel', 's_dc5b544f', 0, 5),
  (285031, '', 'conversation/pvp_station_rebel', 's_626fe576', 0, 6),
  (285032, '', 'conversation/pvp_station_rebel', 's_370822d1', 220, 2),
  (285033, '', 'conversation/pvp_station_rebel', 's_457a7010', 0, 4),
  (285050, '', 'conversation/pvp_station_rebel', 's_370822d1', 220, 2),
  (285051, '', 'conversation/pvp_station_rebel', 's_626fe576', 0, 6),
  (285052, '', 'conversation/pvp_station_rebel', 's_457a7010', 0, 4),
  (285060, '', 'conversation/pvp_station_rebel', 's_370822d1', 220, 2),
  (285061, '', 'conversation/pvp_station_rebel', 's_dc5b544f', 0, 5),
  (285062, '', 'conversation/pvp_station_rebel', 's_457a7010', 0, 4),
  (285110, '', 'conversation/pvp_station_rebel', 's_32da2cf3', 0, 12);
REPLACE INTO conversation_option_batches (id, option_id) VALUES
  (271401, 284010),
  (271401, 284011),
  (271401, 284012),
  (271403, 284030),
  (271403, 284031),
  (271403, 284032),
  (271403, 284033),
  (271405, 284050),
  (271405, 284051),
  (271405, 284052),
  (271406, 284060),
  (271406, 284061),
  (271406, 284062),
  (271501, 285010),
  (271501, 285011),
  (271501, 285012),
  (271503, 285030),
  (271503, 285031),
  (271503, 285032),
  (271503, 285033),
  (271505, 285050),
  (271505, 285051),
  (271505, 285052),
  (271506, 285060),
  (271506, 285061),
  (271506, 285062),
  (271511, 285110);

INSERT INTO config_zone_scripts (planet_id, file, priority)
  SELECT DISTINCT s.zone, 'script/space/declarations.cs', 0 FROM space_stations s
   WHERE s.conversation <> 0 AND NOT EXISTS (SELECT 1 FROM config_zone_scripts c WHERE c.planet_id = s.zone AND c.file = 'script/space/declarations.cs');
