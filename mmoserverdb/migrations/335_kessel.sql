-- The Kessel system (docs/SPACE.md, "Masters"): three stations that let pilots of their side in, the ships there and the two corvettes that cross it.
-- Written by tools/reference/kessel_sql.py: edit that, not this. The scripts are data/script/space/stations.cs and corvettes.cs, the zone is data/config/space_light1.cfg.
--
-- Needs migrations 296 and 331. Safe to run twice; after 282 or 283 is run again this one has to be too.
USE swganh;

ALTER TABLE space_stations ADD COLUMN IF NOT EXISTS side VARCHAR(16) NOT NULL DEFAULT '' COMMENT 'it doesn''t land anybody, but lets pilots of this side into the system lands_on';
REPLACE INTO space_stations (id, zone, lands_on, name_key, model, x, y, z, arrive_x, arrive_y, arrive_z, radius, side) VALUES
  (11, 12, 18, 'spacestation_rebel', 'object/ship/shared_spacestation_rebel.iff', 4200, 3100, 1900, 3570, 2635, 1615, 600, 'rebel'),
  (12, 14, 18, 'spacestation_imperial', 'object/ship/shared_spacestation_imperial.iff', 6200, -1900, 5600, 5270, -1615, 4760, 600, 'imperial'),
  (13, 13, 18, 'spacestation_neutral', 'object/ship/shared_spacestation_neutral.iff', -6600, 3900, 3900, -5610, 3315, 3315, 600, 'neutral');

INSERT IGNORE INTO conversation_event_types (id, description) VALUES (188, 'space station: to the Kessel system');
DELETE FROM conversation_pages WHERE conversation_id BETWEEN 2711 AND 2713;
DELETE FROM conversation_option_batches WHERE id BETWEEN 271100 AND 271399;
DELETE FROM conversation_options WHERE id BETWEEN 281000 AND 283999;
REPLACE INTO conversation_pages (conversation_id, page, customText, stfFile, stfVariable, option_batch, animation) VALUES
  (2711, 1, '', 'conversation/battlefield_entry_station_rebel', 's_6aebdf84', 271101, 0),
  (2711, 2, '', 'conversation/battlefield_entry_station_rebel', 's_3b257674', 0, 0),
  (2711, 3, '', 'conversation/battlefield_entry_station_rebel', 's_514ace33', 0, 0),
  (2711, 4, '-', '', '', 0, 0),
  (2711, 5, '', 'conversation/battlefield_entry_station_rebel', 's_33f71018', 0, 0),
  (2711, 6, '', 'conversation/battlefield_entry_station_rebel', 's_17456755', 0, 0),
  (2711, 7, '', 'conversation/battlefield_entry_station_rebel', 's_2103c96f', 0, 0),
  (2711, 8, '', 'conversation/battlefield_entry_station_rebel', 's_a80d9308', 0, 0),
  (2712, 1, '', 'conversation/battlefield_entry_station_imperial', 's_a136b7d3', 271201, 0),
  (2712, 2, '', 'conversation/battlefield_entry_station_imperial', 's_48f82131', 0, 0),
  (2712, 3, '-', '', '', 0, 0),
  (2712, 4, '', 'conversation/battlefield_entry_station_imperial', 's_33077605', 0, 0),
  (2712, 5, '', 'conversation/battlefield_entry_station_imperial', 's_33f71018', 0, 0),
  (2712, 6, '', 'conversation/battlefield_entry_station_imperial', 's_2e491159', 0, 0),
  (2712, 7, '', 'conversation/battlefield_entry_station_imperial', 's_358253b2', 0, 0),
  (2712, 8, '', 'conversation/battlefield_entry_station_imperial', 's_a80d9308', 0, 0),
  (2713, 1, '', 'conversation/battlefield_entry_station_neutral', 's_729b53ce', 271301, 0),
  (2713, 2, '', 'conversation/battlefield_entry_station_neutral', 's_3b257674', 0, 0),
  (2713, 3, '', 'conversation/battlefield_entry_station_neutral', 's_993453d7', 0, 0),
  (2713, 4, '', 'conversation/battlefield_entry_station_neutral', 's_45e440c8', 0, 0),
  (2713, 5, '-', '', '', 0, 0),
  (2713, 6, '', 'conversation/battlefield_entry_station_neutral', 's_3693fe50', 0, 0),
  (2713, 7, '', 'conversation/battlefield_entry_station_neutral', 's_3693fe50', 0, 0),
  (2713, 8, '', 'conversation/battlefield_entry_station_neutral', 's_f61543c9', 0, 0);
REPLACE INTO conversation_options (id, customText, stf_file, stf_variable, event, pageLink) VALUES
  (281010, '', 'conversation/battlefield_entry_station_rebel', 's_359fde4', 188, 8),
  (281011, '', 'conversation/battlefield_entry_station_rebel', 's_1bd14e67', 0, 0),
  (282010, '', 'conversation/battlefield_entry_station_imperial', 's_597d7f95', 188, 8),
  (282011, '', 'conversation/battlefield_entry_station_imperial', 's_1bd14e67', 0, 0),
  (283010, '', 'conversation/battlefield_entry_station_neutral', 's_c4588d4d', 188, 8),
  (283011, '', 'conversation/battlefield_entry_station_neutral', 's_5755f403', 0, 0);
REPLACE INTO conversation_option_batches (id, option_id) VALUES
  (271101, 281010),
  (271101, 281011),
  (271201, 282010),
  (271201, 282011),
  (271301, 283010),
  (271301, 283011);
REPLACE INTO conversations (id, description) VALUES
  (2711, 'Space station: to Kessel, rebel'),
  (2712, 'Space station: to Kessel, imperial'),
  (2713, 'Space station: to Kessel, neutral');

-- Who patrols there: of the fifth level.
REPLACE INTO ship_kits (kit, chassis, model, device_model, device_name, name_file, name_key, hull, radius, certificate, starter) VALUES
  ('kessel_tie_interceptor', 'tieinterceptor_tier5', 'object/ship/shared_tieinterceptor.iff', '', '', 'space/ship_names', 'imp_tie_interceptor_tier5', 6000, 7, '', 0),
  ('kessel_tie_advanced', 'tieadvanced_tier5', 'object/ship/shared_tieadvanced.iff', '', '', 'space/ship_names', 'imp_tie_advanced_tier5', 7800, 7, '', 0),
  ('kessel_tie_aggressor', 'tieaggressor_tier5', 'object/ship/shared_tieaggressor.iff', '', '', 'space/ship_names', 'imp_tie_aggressor_tier5', 8400, 8, '', 0),
  ('kessel_tie_oppressor', 'tieoppressor_tier5', 'object/ship/shared_tieoppressor.iff', '', '', 'space/ship_names', 'imp_tie_oppressor_tier5', 8400, 8, '', 0),
  ('kessel_imperial_gunboat', 'imperial_gunboat_tier5', 'object/ship/shared_imperial_gunboat.iff', '', '', 'space/ship_names', 'imp_imperial_gunboat_tier5', 17000, 30, '', 0),
  ('kessel_xwing', 'xwing_tier5', 'object/ship/shared_xwing.iff', '', '', 'space/ship_names', 'reb_xwing_tier5', 6600, 9, '', 0),
  ('kessel_ywing', 'ywing_tier5', 'object/ship/shared_ywing.iff', '', '', 'space/ship_names', 'reb_ywing_tier5', 7800, 11, '', 0),
  ('kessel_awing', 'awing_tier5', 'object/ship/shared_awing.iff', '', '', 'space/ship_names', 'reb_awing_tier5', 5700, 7, '', 0),
  ('kessel_bwing', 'bwing_tier5', 'object/ship/shared_bwing.iff', '', '', 'space/ship_names', 'reb_bwing_tier5', 7800, 10, '', 0),
  ('kessel_rebel_gunboat', 'rebel_gunboat_tier5', 'object/ship/shared_rebel_gunboat.iff', '', '', 'space/ship_names', 'reb_gunboat_tier5', 17000, 30, '', 0),
  ('kessel_blacksun_fighter', 'blacksun_light_tier5', 'object/ship/shared_blacksun_light_s01.iff', '', '', 'space/ship_names', 'blacksun_fighter_s01_tier5', 6000, 8, '', 0),
  ('kessel_blacksun_bomber', 'blacksun_heavy_tier5', 'object/ship/shared_blacksun_heavy_s01.iff', '', '', 'space/ship_names', 'blacksun_bomber_s01_tier5', 7800, 12, '', 0);

DELETE FROM ship_kit_parts WHERE kit IN ('kessel_tie_interceptor', 'kessel_tie_advanced', 'kessel_tie_aggressor', 'kessel_tie_oppressor', 'kessel_imperial_gunboat', 'kessel_xwing', 'kessel_ywing', 'kessel_awing', 'kessel_bwing', 'kessel_rebel_gunboat', 'kessel_blacksun_fighter', 'kessel_blacksun_bomber');
INSERT INTO ship_kit_parts (kit, slot, component, armor, hits, energy, mass, min_damage, max_damage, on_shields, on_armor, shot_energy, shot_seconds, front, back, store, recharge, output, speed, acceleration, braking, yaw, pitch, roll, yaw_acceleration, pitch_acceleration, roll_acceleration) VALUES
  ('kessel_tie_interceptor', 0, 'rct_generic', 600, 960, 0, 3000, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 9000, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('kessel_tie_interceptor', 1, 'eng_incom_fusialthrust', 600, 960, 1800, 3500, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 50, 15, 19, 0.95, 0.95, 0.855, 1.52, 1.52, 0.95),
  ('kessel_tie_interceptor', 2, 'shd_generic', 600, 960, 1500, 2000, 0, 0, 0, 0, 0, 0, 2520, 2520, 0, 66, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('kessel_tie_interceptor', 4, 'arm_generic', 1800, 900, 0, 1500, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('kessel_tie_interceptor', 5, 'arm_generic', 1800, 900, 0, 1500, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('kessel_tie_interceptor', 6, 'cap_generic', 600, 960, 1200, 1200, 0, 0, 0, 0, 0, 0, 0, 0, 200, 19, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('kessel_tie_interceptor', 12, 'wpn_light_blaster_green', 600, 960, 900, 1500, 220, 320, 0.5, 0.5, 12, 0.65, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('kessel_tie_advanced', 0, 'rct_generic', 780, 1248, 0, 3000, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 9000, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('kessel_tie_advanced', 1, 'eng_incom_fusialthrust', 780, 1248, 1800, 3500, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 46.8257, 15, 19, 0.855355, 0.855355, 0.769819, 1.36857, 1.36857, 0.855355),
  ('kessel_tie_advanced', 2, 'shd_generic', 780, 1248, 1500, 2000, 0, 0, 0, 0, 0, 0, 3276, 3276, 0, 85.8, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('kessel_tie_advanced', 4, 'arm_generic', 2340, 1170, 0, 1500, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('kessel_tie_advanced', 5, 'arm_generic', 2340, 1170, 0, 1500, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('kessel_tie_advanced', 6, 'cap_generic', 780, 1248, 1200, 1200, 0, 0, 0, 0, 0, 0, 0, 0, 200, 19, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('kessel_tie_advanced', 12, 'wpn_light_blaster_green', 780, 1248, 900, 1500, 250.839, 364.856, 0.5, 0.5, 12, 0.65, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('kessel_tie_aggressor', 0, 'rct_generic', 840, 1344, 0, 3000, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 9000, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('kessel_tie_aggressor', 1, 'eng_incom_fusialthrust', 840, 1344, 1800, 3500, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 45.9661, 15, 19, 0.830371, 0.830371, 0.747334, 1.32859, 1.32859, 0.830371),
  ('kessel_tie_aggressor', 2, 'shd_generic', 840, 1344, 1500, 2000, 0, 0, 0, 0, 0, 0, 3528, 3528, 0, 92.4, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('kessel_tie_aggressor', 4, 'arm_generic', 2520, 1260, 0, 1500, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('kessel_tie_aggressor', 5, 'arm_generic', 2520, 1260, 0, 1500, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('kessel_tie_aggressor', 6, 'cap_generic', 840, 1344, 1200, 1200, 0, 0, 0, 0, 0, 0, 0, 0, 200, 19, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('kessel_tie_aggressor', 12, 'wpn_light_blaster_green', 840, 1344, 900, 1500, 260.308, 378.629, 0.5, 0.5, 12, 0.65, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('kessel_tie_oppressor', 0, 'rct_generic', 840, 1344, 0, 3000, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 9000, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('kessel_tie_oppressor', 1, 'eng_incom_fusialthrust', 840, 1344, 1800, 3500, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 45.9661, 15, 19, 0.830371, 0.830371, 0.747334, 1.32859, 1.32859, 0.830371),
  ('kessel_tie_oppressor', 2, 'shd_generic', 840, 1344, 1500, 2000, 0, 0, 0, 0, 0, 0, 3528, 3528, 0, 92.4, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('kessel_tie_oppressor', 4, 'arm_generic', 2520, 1260, 0, 1500, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('kessel_tie_oppressor', 5, 'arm_generic', 2520, 1260, 0, 1500, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('kessel_tie_oppressor', 6, 'cap_generic', 840, 1344, 1200, 1200, 0, 0, 0, 0, 0, 0, 0, 0, 200, 19, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('kessel_tie_oppressor', 12, 'wpn_light_blaster_green', 840, 1344, 900, 1500, 260.308, 378.629, 0.5, 0.5, 12, 0.65, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('kessel_imperial_gunboat', 0, 'rct_generic', 1700, 2720, 0, 3000, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 9000, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('kessel_imperial_gunboat', 1, 'eng_incom_fusialthrust', 1700, 2720, 1800, 3500, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 28, 15, 19, 0.5, 0.5, 0.45, 0.8, 0.8, 0.5),
  ('kessel_imperial_gunboat', 2, 'shd_generic', 1700, 2720, 1500, 2000, 0, 0, 0, 0, 0, 0, 7140, 7140, 0, 102, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('kessel_imperial_gunboat', 4, 'arm_generic', 5100, 2550, 0, 1500, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('kessel_imperial_gunboat', 5, 'arm_generic', 5100, 2550, 0, 1500, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('kessel_imperial_gunboat', 6, 'cap_generic', 1700, 2720, 1200, 1200, 0, 0, 0, 0, 0, 0, 0, 0, 200, 19, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('kessel_imperial_gunboat', 13, 'wpn_light_blaster_green', 1700, 2720, 900, 1500, 210, 310, 0.5, 0.5, 12, 0.65, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('kessel_xwing', 0, 'rct_generic', 660, 1056, 0, 3000, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 9000, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('kessel_xwing', 1, 'eng_incom_fusialthrust', 660, 1056, 1800, 3500, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 48.8227, 15, 19, 0.914464, 0.914464, 0.823017, 1.46314, 1.46314, 0.914464),
  ('kessel_xwing', 2, 'shd_generic', 660, 1056, 1500, 2000, 0, 0, 0, 0, 0, 0, 2772, 2772, 0, 72.6, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('kessel_xwing', 4, 'arm_generic', 1980, 990, 0, 1500, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('kessel_xwing', 5, 'arm_generic', 1980, 990, 0, 1500, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('kessel_xwing', 6, 'cap_generic', 660, 1056, 1200, 1200, 0, 0, 0, 0, 0, 0, 0, 0, 200, 19, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('kessel_xwing', 12, 'wpn_incom_blaster', 660, 1056, 900, 1500, 230.738, 335.619, 0.5, 0.5, 12, 0.65, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('kessel_ywing', 0, 'rct_generic', 780, 1248, 0, 3000, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 9000, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('kessel_ywing', 1, 'eng_incom_fusialthrust', 780, 1248, 1800, 3500, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 46.8257, 15, 19, 0.855355, 0.855355, 0.769819, 1.36857, 1.36857, 0.855355),
  ('kessel_ywing', 2, 'shd_generic', 780, 1248, 1500, 2000, 0, 0, 0, 0, 0, 0, 3276, 3276, 0, 85.8, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('kessel_ywing', 4, 'arm_generic', 2340, 1170, 0, 1500, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('kessel_ywing', 5, 'arm_generic', 2340, 1170, 0, 1500, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('kessel_ywing', 6, 'cap_generic', 780, 1248, 1200, 1200, 0, 0, 0, 0, 0, 0, 0, 0, 200, 19, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('kessel_ywing', 12, 'wpn_light_blaster', 780, 1248, 900, 1500, 250.839, 364.856, 0.5, 0.5, 12, 0.65, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('kessel_awing', 0, 'rct_generic', 570, 912, 0, 3000, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 9000, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('kessel_awing', 1, 'eng_incom_fusialthrust', 570, 912, 1800, 3500, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 50.6453, 15, 19, 0.969693, 0.969693, 0.872724, 1.55151, 1.55151, 0.969693),
  ('kessel_awing', 2, 'shd_generic', 570, 912, 1500, 2000, 0, 0, 0, 0, 0, 0, 2394, 2394, 0, 62.7, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('kessel_awing', 4, 'arm_generic', 1710, 855, 0, 1500, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('kessel_awing', 5, 'arm_generic', 1710, 855, 0, 1500, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('kessel_awing', 6, 'cap_generic', 570, 912, 1200, 1200, 0, 0, 0, 0, 0, 0, 0, 0, 200, 19, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('kessel_awing', 12, 'wpn_light_blaster_green', 570, 912, 900, 1500, 214.429, 311.897, 0.5, 0.5, 12, 0.65, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('kessel_bwing', 0, 'rct_generic', 780, 1248, 0, 3000, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 9000, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('kessel_bwing', 1, 'eng_incom_fusialthrust', 780, 1248, 1800, 3500, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 46.8257, 15, 19, 0.855355, 0.855355, 0.769819, 1.36857, 1.36857, 0.855355),
  ('kessel_bwing', 2, 'shd_generic', 780, 1248, 1500, 2000, 0, 0, 0, 0, 0, 0, 3276, 3276, 0, 85.8, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('kessel_bwing', 4, 'arm_generic', 2340, 1170, 0, 1500, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('kessel_bwing', 5, 'arm_generic', 2340, 1170, 0, 1500, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('kessel_bwing', 6, 'cap_generic', 780, 1248, 1200, 1200, 0, 0, 0, 0, 0, 0, 0, 0, 200, 19, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('kessel_bwing', 12, 'wpn_light_blaster', 780, 1248, 900, 1500, 250.839, 364.856, 0.5, 0.5, 12, 0.65, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('kessel_rebel_gunboat', 0, 'rct_generic', 1700, 2720, 0, 3000, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 9000, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('kessel_rebel_gunboat', 1, 'eng_incom_fusialthrust', 1700, 2720, 1800, 3500, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 28, 15, 19, 0.5, 0.5, 0.45, 0.8, 0.8, 0.5),
  ('kessel_rebel_gunboat', 2, 'shd_generic', 1700, 2720, 1500, 2000, 0, 0, 0, 0, 0, 0, 7140, 7140, 0, 102, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('kessel_rebel_gunboat', 4, 'arm_generic', 5100, 2550, 0, 1500, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('kessel_rebel_gunboat', 5, 'arm_generic', 5100, 2550, 0, 1500, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('kessel_rebel_gunboat', 6, 'cap_generic', 1700, 2720, 1200, 1200, 0, 0, 0, 0, 0, 0, 0, 0, 200, 19, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('kessel_rebel_gunboat', 13, 'wpn_incom_blaster', 1700, 2720, 900, 1500, 210, 310, 0.5, 0.5, 12, 0.65, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('kessel_blacksun_fighter', 0, 'rct_generic', 600, 960, 0, 3000, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 9000, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('kessel_blacksun_fighter', 1, 'eng_incom_fusialthrust', 600, 960, 1800, 3500, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 50, 15, 19, 0.95, 0.95, 0.855, 1.52, 1.52, 0.95),
  ('kessel_blacksun_fighter', 2, 'shd_generic', 600, 960, 1500, 2000, 0, 0, 0, 0, 0, 0, 2520, 2520, 0, 66, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('kessel_blacksun_fighter', 4, 'arm_generic', 1800, 900, 0, 1500, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('kessel_blacksun_fighter', 5, 'arm_generic', 1800, 900, 0, 1500, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('kessel_blacksun_fighter', 6, 'cap_generic', 600, 960, 1200, 1200, 0, 0, 0, 0, 0, 0, 0, 0, 200, 19, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('kessel_blacksun_fighter', 12, 'wpn_light_blaster', 600, 960, 900, 1500, 220, 320, 0.5, 0.5, 12, 0.65, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('kessel_blacksun_bomber', 0, 'rct_generic', 780, 1248, 0, 3000, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 9000, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('kessel_blacksun_bomber', 1, 'eng_incom_fusialthrust', 780, 1248, 1800, 3500, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 46.8257, 15, 19, 0.855355, 0.855355, 0.769819, 1.36857, 1.36857, 0.855355),
  ('kessel_blacksun_bomber', 2, 'shd_generic', 780, 1248, 1500, 2000, 0, 0, 0, 0, 0, 0, 3276, 3276, 0, 85.8, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('kessel_blacksun_bomber', 4, 'arm_generic', 2340, 1170, 0, 1500, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('kessel_blacksun_bomber', 5, 'arm_generic', 2340, 1170, 0, 1500, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('kessel_blacksun_bomber', 6, 'cap_generic', 780, 1248, 1200, 1200, 0, 0, 0, 0, 0, 0, 0, 0, 200, 19, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('kessel_blacksun_bomber', 12, 'wpn_incom_blaster', 780, 1248, 900, 1500, 250.839, 364.856, 0.5, 0.5, 12, 0.65, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0);

REPLACE INTO space_npcs (kit, type, side, enemy, sight, experience, min_credits, max_credits, part_level, part_percent, attackers, spread, pause_seconds) VALUES
  ('kessel_tie_interceptor', 'tieinterceptor_tier5', 'imperial', 'all', 1100, 2000, 300, 700, 5, 15, 0, 0.022, 0),
  ('kessel_tie_advanced', 'tieadvanced_tier5', 'imperial', 'all', 1100, 2600, 390, 910, 5, 15, 0, 0.022, 0),
  ('kessel_tie_aggressor', 'tieaggressor_tier5', 'imperial', 'all', 1100, 2800, 420, 979, 5, 15, 0, 0.022, 0),
  ('kessel_tie_oppressor', 'tieoppressor_tier5', 'imperial', 'all', 1100, 2800, 420, 979, 5, 15, 0, 0.022, 0),
  ('kessel_imperial_gunboat', 'imperial_gunboat_tier5', 'imperial', 'all', 1100, 5000, 80, 240, 5, 15, 0, 0.03, 0),
  ('kessel_xwing', 'xwing_tier5', 'rebel', 'all', 1100, 2200, 330, 770, 5, 15, 0, 0.022, 0),
  ('kessel_ywing', 'ywing_tier5', 'rebel', 'all', 1100, 2600, 390, 910, 5, 15, 0, 0.022, 0),
  ('kessel_awing', 'awing_tier5', 'rebel', 'all', 1100, 2000, 285, 665, 5, 15, 0, 0.022, 0),
  ('kessel_bwing', 'bwing_tier5', 'rebel', 'all', 1100, 2600, 390, 910, 5, 15, 0, 0.022, 0),
  ('kessel_rebel_gunboat', 'rebel_gunboat_tier5', 'rebel', 'all', 1100, 5000, 80, 240, 5, 15, 0, 0.03, 0),
  ('kessel_blacksun_fighter', 'blacksun_light_s01_tier5', 'blacksun', 'all', 1100, 2000, 300, 700, 5, 15, 0, 0.022, 0),
  ('kessel_blacksun_bomber', 'blacksun_heavy_s01_tier5', 'blacksun', 'all', 1100, 2600, 390, 910, 5, 15, 0, 0.022, 0);
UPDATE space_npcs SET enemy = 'rebel' WHERE kit IN ('kessel_tie_interceptor', 'kessel_tie_advanced', 'kessel_tie_aggressor', 'kessel_tie_oppressor', 'kessel_imperial_gunboat');
UPDATE space_npcs SET enemy = 'imperial' WHERE kit IN ('kessel_xwing', 'kessel_ywing', 'kessel_awing', 'kessel_bwing', 'kessel_rebel_gunboat');
UPDATE space_npcs SET experience = 26000 WHERE kit IN ('kessel_imperial_gunboat', 'kessel_rebel_gunboat');
DELETE FROM space_spawns WHERE zone = 18;
INSERT INTO space_spawns (zone, kit, x, y, z, radius, ships, respawn_seconds) VALUES
  (18, 'kessel_tie_interceptor', -5400, 2200, -1500, 700, 4, 240),
  (18, 'kessel_tie_advanced', -2600, -2100, -4600, 700, 3, 240),
  (18, 'kessel_tie_aggressor', -900, 4300, -5200, 700, 3, 240),
  (18, 'kessel_tie_oppressor', 3900, -300, -4500, 700, 3, 240),
  (18, 'kessel_tie_interceptor', 5600, 3100, -900, 700, 4, 240),
  (18, 'kessel_imperial_gunboat', -6100, -3300, 1200, 700, 2, 240),
  (18, 'kessel_xwing', 5200, -3900, 1300, 700, 4, 240),
  (18, 'kessel_awing', 1500, 4900, 5000, 700, 4, 240),
  (18, 'kessel_ywing', -3300, 900, 4300, 700, 3, 240),
  (18, 'kessel_bwing', 2900, -1500, 5700, 700, 3, 240),
  (18, 'kessel_xwing', -5800, 4600, 3600, 700, 4, 240),
  (18, 'kessel_rebel_gunboat', 600, -5600, 2500, 700, 2, 240),
  (18, 'kessel_blacksun_fighter', 300, 900, 800, 700, 3, 240),
  (18, 'kessel_blacksun_bomber', 6300, 700, 3300, 700, 2, 240);

-- The corvettes: too big to break as a whole, only part by part.
REPLACE INTO ship_kits (kit, chassis, model, device_model, device_name, name_file, name_key, hull, radius, certificate, starter) VALUES
  ('kessel_corvette_imperial', 'corvette', 'object/ship/shared_corvette.iff', '', '', 'space/ship_names', 'imp_corellian_corvette_tier5', 60000, 75, '', 0),
  ('kessel_corvette_rebel', 'corvette', 'object/ship/shared_corvette.iff', '', '', 'space/ship_names', 'corellian_corvette', 60000, 75, '', 0);
DELETE FROM ship_kit_parts WHERE kit IN ('kessel_corvette_imperial', 'kessel_corvette_rebel');
INSERT INTO ship_kit_parts (kit, slot, component, armor, hits, energy, mass, min_damage, max_damage, on_shields, on_armor, shot_energy, shot_seconds, front, back, store, recharge, output, speed, acceleration, braking, yaw, pitch, roll, yaw_acceleration, pitch_acceleration, roll_acceleration) VALUES
  ('kessel_corvette_imperial', 0, 'rct_generic', 12000, 30000, 0, 30000, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 90000, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('kessel_corvette_imperial', 1, 'eng_generic', 12000, 30000, 18000, 35000, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 15, 2, 2, 0.12, 0.12, 0.05, 0.1, 0.1, 0.05),
  ('kessel_corvette_imperial', 2, 'shd_generic', 12000, 30000, 15000, 20000, 0, 0, 0, 0, 0, 0, 60000, 60000, 0, 800, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('kessel_corvette_imperial', 9, 'bdg_generic', 12000, 30000, 0, 10000, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('kessel_corvette_imperial', 12, 'wpn_corvette_turret_sm_s01', 5000, 15000, 2000, 5000, 240, 360, 0.5, 0.5, 0, 1.1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('kessel_corvette_imperial', 13, 'wpn_corvette_turret_sm_s01', 5000, 15000, 2000, 5000, 240, 360, 0.5, 0.5, 0, 1.1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('kessel_corvette_imperial', 14, 'wpn_corvette_turret_sm_s01', 5000, 15000, 2000, 5000, 240, 360, 0.5, 0.5, 0, 1.1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('kessel_corvette_imperial', 15, 'wpn_corvette_turret_sm_s01', 5000, 15000, 2000, 5000, 240, 360, 0.5, 0.5, 0, 1.1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('kessel_corvette_imperial', 16, 'wpn_corvette_turret_sm_s01', 5000, 15000, 2000, 5000, 340, 520, 0.5, 0.5, 0, 1.1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('kessel_corvette_imperial', 17, 'wpn_corvette_turret_sm_s01', 5000, 15000, 2000, 5000, 340, 520, 0.5, 0.5, 0, 1.1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('kessel_corvette_imperial', 18, 'wpn_corvette_turret_sm_s01', 5000, 15000, 2000, 5000, 340, 520, 0.5, 0.5, 0, 1.1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('kessel_corvette_imperial', 19, 'wpn_corvette_turret_sm_s01', 5000, 15000, 2000, 5000, 340, 520, 0.5, 0.5, 0, 1.1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('kessel_corvette_rebel', 0, 'rct_generic', 12000, 30000, 0, 30000, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 90000, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('kessel_corvette_rebel', 1, 'eng_generic', 12000, 30000, 18000, 35000, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 15, 2, 2, 0.12, 0.12, 0.05, 0.1, 0.1, 0.05),
  ('kessel_corvette_rebel', 2, 'shd_generic', 12000, 30000, 15000, 20000, 0, 0, 0, 0, 0, 0, 60000, 60000, 0, 800, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('kessel_corvette_rebel', 9, 'bdg_generic', 12000, 30000, 0, 10000, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('kessel_corvette_rebel', 12, 'wpn_corvette_turret_sm_s01', 5000, 15000, 2000, 5000, 240, 360, 0.5, 0.5, 0, 1.1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('kessel_corvette_rebel', 13, 'wpn_corvette_turret_sm_s01', 5000, 15000, 2000, 5000, 240, 360, 0.5, 0.5, 0, 1.1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('kessel_corvette_rebel', 14, 'wpn_corvette_turret_sm_s01', 5000, 15000, 2000, 5000, 240, 360, 0.5, 0.5, 0, 1.1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('kessel_corvette_rebel', 15, 'wpn_corvette_turret_sm_s01', 5000, 15000, 2000, 5000, 240, 360, 0.5, 0.5, 0, 1.1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('kessel_corvette_rebel', 16, 'wpn_corvette_turret_sm_s01', 5000, 15000, 2000, 5000, 340, 520, 0.5, 0.5, 0, 1.1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('kessel_corvette_rebel', 17, 'wpn_corvette_turret_sm_s01', 5000, 15000, 2000, 5000, 340, 520, 0.5, 0.5, 0, 1.1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('kessel_corvette_rebel', 18, 'wpn_corvette_turret_sm_s01', 5000, 15000, 2000, 5000, 340, 520, 0.5, 0.5, 0, 1.1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('kessel_corvette_rebel', 19, 'wpn_corvette_turret_sm_s01', 5000, 15000, 2000, 5000, 340, 520, 0.5, 0.5, 0, 1.1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0);
REPLACE INTO space_npcs (kit, type, side, enemy, sight, experience, min_credits, max_credits, part_level, part_percent, attackers, spread, pause_seconds) VALUES
  ('kessel_corvette_imperial', 'corellian_corvette', 'imperial', 'rebel', 1500, 43000, 5000, 10000, 5, 100, 0, 0.026, 0),
  ('kessel_corvette_rebel', 'corellian_corvette', 'rebel', 'imperial', 1500, 43000, 5000, 10000, 5, 100, 0, 0.026, 0);
-- The fifth gun is below it, those on its sides reach a bit up and down.
UPDATE ship_turrets SET min_pitch = 0, max_pitch = 90 WHERE chassis = 'corvette' AND slot = 17;
UPDATE ship_turrets SET min_pitch = -35, max_pitch = 35 WHERE chassis = 'corvette' AND slot IN (18, 19);

INSERT INTO config_zone_scripts (planet_id, file, priority)
  SELECT 18, s.file, 0 FROM (SELECT 'script/space/cargo.cs' AS file UNION ALL SELECT 'script/space/missions.cs' UNION ALL SELECT 'script/space/corvettes.cs') s
   WHERE NOT EXISTS (SELECT 1 FROM config_zone_scripts c WHERE c.planet_id = 18 AND c.file = s.file);
