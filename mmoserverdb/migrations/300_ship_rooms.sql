-- Ships one can walk about in: YT-1300, YKL-37R and VT-49 Decimator (docs/SPACE.md, "Ships with rooms"). Written by tools/reference/ship_rooms_sql.py, which says where
-- its numbers are from: edit that, not this.
--
-- Needs migration 299 and the ZoneServer of the same day. Safe to run twice.
USE swganh;

CREATE TABLE IF NOT EXISTS ship_rooms (
  chassis VARCHAR(40) NOT NULL COMMENT 'ship_kits.chassis',
  number TINYINT UNSIGNED NOT NULL COMMENT 'of the cell in the client''s portal layout',
  name VARCHAR(40) NOT NULL,
  PRIMARY KEY (chassis, number)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;
DELETE FROM ship_rooms;
INSERT INTO ship_rooms (chassis, number, name) VALUES
  ('player_yt1300', 1, 'hall1'), ('player_yt1300', 2, 'cockpit'), ('player_yt1300', 3, 'lounge'), ('player_yt1300', 4, 'hall4'), ('player_yt1300', 5, 'storage5'), ('player_yt1300', 6, 'storage6'), ('player_yt1300', 7, 'turretaccess'),
  ('player_ykl37r', 1, 'cockpit'), ('player_ykl37r', 2, 'airlock'), ('player_ykl37r', 3, 'hallport'), ('player_ykl37r', 4, 'hallmid'), ('player_ykl37r', 5, 'hallsb'), ('player_ykl37r', 6, 'engineering'), ('player_ykl37r', 7, 'hallfore'), ('player_ykl37r', 8, 'storage'), ('player_ykl37r', 9, 'cabin'), ('player_ykl37r', 10, 'turretaccess'),
  ('player_decimator', 1, 'cockpit'), ('player_decimator', 2, 'storage2'), ('player_decimator', 3, 'storage3'), ('player_decimator', 4, 'lounge');

CREATE TABLE IF NOT EXISTS ship_fixtures (
  chassis VARCHAR(40) NOT NULL,
  number TINYINT UNSIGNED NOT NULL,
  room TINYINT UNSIGNED NOT NULL,
  kind TINYINT UNSIGNED NOT NULL COMMENT '1 pilot, 2 operations, 3 ladder to the turrets, 4 terminal, 5 escape pod, 6 where one comes in, 7 chair, 9 a part of the ship',
  slot TINYINT UNSIGNED NOT NULL COMMENT 'of a part: ship_slots.slot, 111 the hull',
  model VARCHAR(128) NOT NULL,
  name_file VARCHAR(40) NOT NULL,
  name_key VARCHAR(40) NOT NULL,
  x FLOAT NOT NULL, y FLOAT NOT NULL, z FLOAT NOT NULL COMMENT 'in the ship',
  qx FLOAT NOT NULL, qy FLOAT NOT NULL, qz FLOAT NOT NULL, qw FLOAT NOT NULL,
  stand_x FLOAT NOT NULL, stand_y FLOAT NOT NULL, stand_z FLOAT NOT NULL COMMENT 'where somebody is who gets up from there',
  PRIMARY KEY (chassis, number)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;
DELETE FROM ship_fixtures;
INSERT INTO ship_fixtures (chassis, number, room, kind, slot, model, name_file, name_key, x, y, z, qx, qy, qz, qw, stand_x, stand_y, stand_z) VALUES
  ('player_yt1300', 1, 2, 1, 0, 'object/tangible/shipcontrol/shared_shipcontrol_falcon.iff', 'space/space_item', 'shipcontrol_falcon', 12.26, 0.14, 12.55, 0, 0, 0, 1, 12.5, 0.14, 11.4),
  ('player_yt1300', 2, 2, 2, 0, 'object/tangible/shipcontrol/shared_shipoperations_falcon.iff', 'space/space_item', 'shipoperations_falcon', 13.56, 0.14, 12.45, 0, 0, 0, 1, 13.3, 0.14, 11.4),
  ('player_yt1300', 3, 2, 7, 0, 'object/tangible/furniture/space/shared_frn_chair_falcon_passenger_s02.iff', 'frn_n', 'frn_chair', 11.81, 0.14, 10.48, 0, 0, 0, 1, 11.81, 0.14, 10.48),
  ('player_yt1300', 4, 2, 7, 0, 'object/tangible/furniture/space/shared_frn_chair_falcon_passenger_s02.iff', 'frn_n', 'frn_chair', 13.99, 0.14, 10.49, 0, 0, 0, 1, 13.99, 0.14, 10.49),
  ('player_yt1300', 5, 1, 6, 0, '', '', '', 12.6, -0.35, 7.5, 0, 0, 0, 1, 12.6, -0.35, 7.5),
  ('player_yt1300', 6, 7, 3, 0, 'object/tangible/shipcontrol/shared_turretcontrol_falcon.iff', 'space/space_item', 'turretcontrol_falcon', -3.28, -0.3, 0.02, 0, -0.707, 0, 0.707, -5.4, -1.6, 0),
  ('player_yt1300', 7, 4, 4, 0, 'object/tangible/terminal/shared_terminal_pob_ship.iff', 'space/space_interaction', 'terminal_pob_ship', -9.94, -1.66, 1.72, 0, 0.707, 0, 0.707, -9.94, -1.66, 1.72),
  ('player_yt1300', 8, 1, 5, 0, 'object/tangible/ship/interior_components/shared_escape_pod_hatch.iff', 'space/space_item', 'escape_pod', 11.61, -0.59, 1.02, 0, 1, 0, 0, 11.61, -0.59, 1.02),
  ('player_yt1300', 9, 6, 9, 0, 'object/tangible/ship/interior_components/shared_reactor_interior.iff', 'space/space_item', 'reactor_interior_n', 8.61, -0.24, -9.87, -0.26, -0.28, 0.66, 0.65, 8.61, -0.24, -9.87),
  ('player_yt1300', 10, 5, 9, 1, 'object/tangible/ship/interior_components/shared_engine_interior.iff', 'space/space_item', 'engine_interior_n', -8.64, -0.05, -9.85, 0.27, 0.27, 0.65, 0.65, -8.64, -0.05, -9.85),
  ('player_yt1300', 11, 3, 9, 2, 'object/tangible/ship/interior_components/shared_shield_generator_interior.iff', 'space/space_item', 'shield_generator_interior_n', 2.48, -0.44, 11.7, 0, 1, 0, 0, 2.48, -0.44, 11.7),
  ('player_yt1300', 12, 6, 9, 6, 'object/tangible/ship/interior_components/shared_capacitor_interior.iff', 'space/space_item', 'capacitor_interior_n', 3.47, -0.15, -2.01, 0, 1, 0, 0, 3.47, -0.15, -2.01),
  ('player_yt1300', 13, 5, 9, 12, 'object/tangible/ship/interior_components/shared_weapon_interior.iff', 'space/space_item', 'weapon_interior_n', -4.48, 0.04, -2.04, 0.71, 0.71, 0.01, 0.01, -4.48, 0.04, -2.04),
  ('player_yt1300', 14, 5, 9, 7, 'object/tangible/ship/interior_components/shared_hull_access_interior.iff', 'space/space_item', 'booster_kit_interior_n', -12.02, 0.01, -2, 0, 1, 0, 6.12323e-17, -12.02, 0.01, -2),
  ('player_yt1300', 15, 5, 9, 13, 'object/tangible/ship/interior_components/shared_weapon_interior.iff', 'space/space_item', 'weapon_interior_n', -4.2, -0.21, -11.47, 0, 0.5, 0, -0.866025, -4.2, -0.21, -11.47),
  ('player_yt1300', 16, 3, 9, 8, 'object/tangible/ship/interior_components/shared_droid_interface_interior.iff', 'space/space_item', 'droid_interface_interior_n', -4.05, -0.5, 10.73, 0, 0.707107, 0, 0.707107, -4.05, -0.5, 10.73),
  ('player_yt1300', 17, 6, 9, 14, 'object/tangible/ship/interior_components/shared_missile_launcher_interior.iff', 'space/space_item', 'missile_launcher_interior_n', 12.58, -0.35, -3.46, 0, 0.608761, 0, -0.793353, 12.58, -0.35, -3.46),
  ('player_yt1300', 18, 1, 9, 111, 'object/tangible/ship/interior_components/shared_hull_access_interior.iff', 'space/space_item', 'hull_access_interior_n', 13.7, -0.25, -0.08, 0, 0.707107, 0, -0.707107, 13.7, -0.25, -0.08),
  ('player_ykl37r', 1, 1, 1, 0, 'object/tangible/shipcontrol/shared_shipcontrol_falcon.iff', 'space/space_item', 'shipcontrol_falcon', -17.8, -1.87, 3.55, 0, 0, 0, 1, -17.6, -1.87, 2.5),
  ('player_ykl37r', 2, 1, 2, 0, 'object/tangible/shipcontrol/shared_shipoperations_falcon.iff', 'space/space_item', 'shipoperations_falcon', -16.5, -1.87, 3.55, 0, 0, 0, 1, -16.7, -1.87, 2.5),
  ('player_ykl37r', 3, 1, 6, 0, '', '', '', -17.15, -1.87, 1.4, 0, 0, 0, 1, -17.15, -1.87, 1.4),
  ('player_ykl37r', 4, 10, 3, 0, 'object/tangible/shipcontrol/shared_turretcontrol_vt49.iff', 'space/space_item', 'turretcontrol_falcon', 0, -0.95, 1.18, 0, 1, 0, 0, 0, -1.77, -2),
  ('player_ykl37r', 5, 4, 4, 0, 'object/tangible/terminal/shared_terminal_pob_ship.iff', 'space/space_interaction', 'terminal_pob_ship', 3.5, -1.77, -2.72, 0, 1, 0, 0, 3.5, -1.77, -2.72),
  ('player_ykl37r', 6, 2, 5, 0, 'object/tangible/ship/interior_components/shared_escape_pod_hatch.iff', 'space/space_item', 'escape_pod', -18.69, -1.25, -6.8, 0, -0.707, 0, 0.707, -18.69, -1.25, -6.8),
  ('player_ykl37r', 7, 6, 9, 0, 'object/tangible/ship/interior_components/shared_reactor_interior.iff', 'space/space_item', 'reactor_interior_n', 0.49, -0.45, -10.25, 0, 0, 0, 1, 0.49, -0.45, -10.25),
  ('player_ykl37r', 8, 6, 9, 1, 'object/tangible/ship/interior_components/shared_engine_interior.iff', 'space/space_item', 'engine_interior_n', -2.51, -0.45, -10.25, 0, 0, 0, 1, -2.51, -0.45, -10.25),
  ('player_ykl37r', 9, 6, 9, 7, 'object/tangible/ship/interior_components/shared_hull_access_interior.iff', 'space/space_item', 'booster_kit_interior_n', 2.99, -0.45, -10.25, 0, 0, 0, 1, 2.99, -0.45, -10.25),
  ('player_ykl37r', 10, 6, 9, 2, 'object/tangible/ship/interior_components/shared_shield_generator_interior.iff', 'space/space_item', 'shield_generator_interior_n', 2.99, -0.45, -5.48, 0, 1, 0, 6.12323e-17, 2.99, -0.45, -5.48),
  ('player_ykl37r', 11, 6, 9, 6, 'object/tangible/ship/interior_components/shared_capacitor_interior.iff', 'space/space_item', 'capacitor_interior_n', -2.51, -0.45, -5.48, 0, 1, 0, 6.12323e-17, -2.51, -0.45, -5.48),
  ('player_ykl37r', 12, 4, 9, 8, 'object/tangible/ship/interior_components/shared_droid_interface_interior.iff', 'space/space_item', 'droid_interface_interior_n', 3.99, -0.42, -5.07, 0, 0, 0, 1, 3.99, -0.42, -5.07),
  ('player_ykl37r', 13, 4, 9, 111, 'object/tangible/ship/interior_components/shared_hull_access_interior.iff', 'space/space_item', 'hull_access_interior_n', -4.01, -0.42, -5.08, 0, 0, 0, 1, -4.01, -0.42, -5.08),
  ('player_ykl37r', 14, 10, 9, 12, 'object/tangible/ship/interior_components/shared_weapon_interior.iff', 'space/space_item', 'weapon_interior_n', -1.8, -0.42, -0.8, 0, 0.707107, 0, 0.707107, -1.8, -0.42, -0.8),
  ('player_ykl37r', 15, 10, 9, 13, 'object/tangible/ship/interior_components/shared_weapon_interior.iff', 'space/space_item', 'weapon_interior_n', 1.8, -0.9, -0.8, 0, 0.707107, 0, -0.707107, 1.8, -0.9, -0.8),
  ('player_ykl37r', 16, 7, 9, 14, 'object/tangible/ship/interior_components/shared_missile_launcher_interior.iff', 'space/space_item', 'missile_launcher_interior_n', -5.45, -0.42, 3.95, 0, 0.707107, 0, 0.707107, -5.45, -0.42, 3.95),
  ('player_decimator', 1, 1, 1, 0, 'object/tangible/shipcontrol/shared_shipcontrol_falcon.iff', 'space/space_item', 'shipcontrol_falcon', -0.7, 3.37, 5.15, 0, 0, 0, 1, -0.6, 2.87, 3.8),
  ('player_decimator', 2, 1, 2, 0, 'object/tangible/shipcontrol/shared_shipoperations_falcon.iff', 'space/space_item', 'shipoperations_falcon', 0.7, 3.37, 5.15, 0, 0, 0, 1, 0.6, 2.87, 3.8),
  ('player_decimator', 3, 1, 6, 0, '', '', '', 0, 2.87, 2.6, 0, 0, 0, 1, 0, 2.87, 2.6),
  ('player_decimator', 4, 1, 3, 0, 'object/tangible/shipcontrol/shared_turretcontrol_vt49.iff', 'space/space_item', 'turretcontrol_falcon', 0, 4.25, -7.5, 0, 0, 0, 1, 0, 2.87, -5.4),
  ('player_decimator', 5, 1, 4, 0, 'object/tangible/terminal/shared_terminal_pob_ship.iff', 'space/space_interaction', 'terminal_pob_ship', -4.95, 2.87, -3, 0, 0.707, 0, 0.707, -4.95, 2.87, -3),
  ('player_decimator', 6, 2, 5, 0, 'object/tangible/ship/interior_components/shared_escape_pod_hatch.iff', 'space/space_item', 'escape_pod', 8.73, -0.55, 0, 0, 0.707, 0, 0.707, 8.73, -0.55, 0),
  ('player_decimator', 7, 2, 9, 0, 'object/tangible/ship/interior_components/shared_reactor_interior.iff', 'space/space_item', 'reactor_interior_n', -7.42, -0.15, -4.27, 0, 0, 0, 1, -7.42, -0.15, -4.27),
  ('player_decimator', 8, 2, 9, 1, 'object/tangible/ship/interior_components/shared_engine_interior.iff', 'space/space_item', 'engine_interior_n', 6.58, -0.15, -4.27, 0, 0, 0, 1, 6.58, -0.15, -4.27),
  ('player_decimator', 9, 2, 9, 7, 'object/tangible/ship/interior_components/shared_hull_access_interior.iff', 'space/space_item', 'booster_kit_interior_n', 6.58, -0.15, 2.04, 0, 1, 0, 6.12323e-17, 6.58, -0.15, 2.04),
  ('player_decimator', 10, 2, 9, 6, 'object/tangible/ship/interior_components/shared_capacitor_interior.iff', 'space/space_item', 'capacitor_interior_n', -7.42, -0.15, 2.04, 0, 1, 0, 6.12323e-17, -7.42, -0.15, 2.04),
  ('player_decimator', 11, 2, 9, 2, 'object/tangible/ship/interior_components/shared_shield_generator_interior.iff', 'space/space_item', 'shield_generator_interior_n', -0.92, -0.55, 9.2, 0, 1, 0, 6.12323e-17, -0.92, -0.55, 9.2),
  ('player_decimator', 12, 2, 9, 111, 'object/tangible/ship/interior_components/shared_hull_access_interior.iff', 'space/space_item', 'hull_access_interior_n', 2.08, -0.55, 9.2, 0, 1, 0, 6.12323e-17, 2.08, -0.55, 9.2),
  ('player_decimator', 13, 4, 9, 8, 'object/tangible/ship/interior_components/shared_droid_interface_interior.iff', 'space/space_item', 'droid_interface_interior_n', 0.12, -1.51, 20.2, 0, 0, 0, 1, 0.12, -1.51, 20.2),
  ('player_decimator', 14, 3, 9, 14, 'object/tangible/ship/interior_components/shared_missile_launcher_interior.iff', 'space/space_item', 'missile_launcher_interior_n', 3.72, -1.22, 19.78, 0, 1, 0, 6.12323e-17, 3.72, -1.22, 19.78),
  ('player_decimator', 15, 1, 9, 12, 'object/tangible/ship/interior_components/shared_weapon_interior.iff', 'space/space_item', 'weapon_interior_n', -3.24, 3.72, 0.45, 0, 1, 0, 6.12323e-17, -3.24, 3.72, 0.45),
  ('player_decimator', 16, 1, 9, 13, 'object/tangible/ship/interior_components/shared_weapon_interior.iff', 'space/space_item', 'weapon_interior_n', 2.76, 3.72, 0.45, 0, 1, 0, 6.12323e-17, 2.76, 3.72, 0.45);

REPLACE INTO ship_kits (kit, chassis, model, device_model, device_name, name_file, name_key, hull, radius, certificate, hyperdrive, starter, max_mass, speed_share, turn_share, gain, brake, yaw_gain, pitch_gain, roll_gain) VALUES
  ('yt1300', 'player_yt1300', 'object/ship/player/shared_player_yt1300.iff', 'object/intangible/ship/shared_yt1300_pcd.iff', 'yt1300_pcd', 'space_ship', 'player_yt1300', 3700, 18, 'cert_starships_yt1300', 1, 0, 5000000, 0.8, 1, 5, 5, 50, 50, 37.5),
  ('ykl37r', 'player_ykl37r', 'object/ship/player/shared_player_ykl37r.iff', 'object/intangible/ship/shared_ykl37r_pcd.iff', 'ykl37r_pcd', 'space_ship', 'player_ykl37r', 3700, 24, 'cert_starships_ykl37r', 1, 0, 5000000, 0.8, 1, 5, 5, 50, 50, 37.5),
  ('decimator', 'player_decimator', 'object/ship/player/shared_player_decimator.iff', 'object/intangible/ship/shared_decimator_pcd.iff', 'decimator_pcd', 'space_ship', 'player_decimator', 3700, 24, 'cert_starships_decimator', 1, 0, 5000000, 0.8, 1, 5, 5, 50, 50, 37.5);
-- The most that a dealer takes, as for the other ships of the last pilots' skill.
REPLACE INTO ship_blueprints (model, kit, fee) VALUES
  ('object/tangible/ship/components/chassis/shared_yt1300_chassis_token.iff', 'yt1300', 100000),
  ('object/tangible/ship/components/chassis/shared_ykl37r_chassis_token.iff', 'ykl37r', 100000),
  ('object/tangible/ship/components/chassis/shared_decimator_chassis_token.iff', 'decimator', 100000);
-- The YKL-37R's blueprints could come out with a tenth of the mass: a digit was missing.
UPDATE draft_craft_item_attribute_link l INNER JOIN draft_craft_batches b ON (b.list_id = l.list_id) INNER JOIN draft_weights w ON (w.craft_batch_id = b.id)
   INNER JOIN draft_schematics d ON (d.weightsbatch_id = w.id AND d.object_string = 'object/draft_schematic/space/chassis/ykl37r.iff') INNER JOIN attributes a ON (a.id = l.item_attribute AND a.name = 'massmax')
   SET l.attribute_min = 4995000;
