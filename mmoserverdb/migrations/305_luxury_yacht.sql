-- The SoroSuub Luxury Yacht (docs/SPACE.md, "Ships with rooms"): eleven rooms, two lifts, no weapons and no operations station. Everybody can fly it, pilot or not.
-- Whoever had played for 180 days could have one as a veteran's reward; here the character builder terminal gives it.
--
-- The rooms are those of the client's portal layout (appearance/sorosuub_space_yacht.pob). What stands in them, its hull, its parts and how it flies were measured in the game's
-- later version. Where a lift lets somebody out is the middle of its shaft's floor (appearance/collision/sorosuub_space_yacht_r10*, r11*).
--
-- Needs migration 304 and the ZoneServer of the same day. Safe to run twice.
USE swganh;

ALTER TABLE ship_fixtures MODIFY kind TINYINT UNSIGNED NOT NULL COMMENT '1 pilot, 2 operations, 3 ladder to the turrets, 4 terminal, 5 escape pod, 6 where one comes in, 7 chair, 9 a part of the ship, 10 lift up, 11 lift down',
  MODIFY stand_x FLOAT NOT NULL COMMENT 'where somebody is who gets up from there, or whom the lift has taken', MODIFY stand_y FLOAT NOT NULL, MODIFY stand_z FLOAT NOT NULL;

DELETE FROM ship_rooms WHERE chassis = 'player_sorosuub_space_yacht';
INSERT INTO ship_rooms (chassis, number, name) VALUES
  ('player_sorosuub_space_yacht', 1, 'bridge'), ('player_sorosuub_space_yacht', 2, 'lobby'), ('player_sorosuub_space_yacht', 3, 'mediation'), ('player_sorosuub_space_yacht', 4, 'stateroom'),
  ('player_sorosuub_space_yacht', 5, 'stairwell'), ('player_sorosuub_space_yacht', 6, 'observationdeck'), ('player_sorosuub_space_yacht', 7, 'hallway'), ('player_sorosuub_space_yacht', 8, 'engineering'),
  ('player_sorosuub_space_yacht', 9, 'private'), ('player_sorosuub_space_yacht', 10, 'elevator1'), ('player_sorosuub_space_yacht', 11, 'elevator2');

DELETE FROM ship_fixtures WHERE chassis = 'player_sorosuub_space_yacht';
INSERT INTO ship_fixtures (chassis, number, room, kind, slot, model, name_file, name_key, x, y, z, qx, qy, qz, qw, stand_x, stand_y, stand_z) VALUES
  ('player_sorosuub_space_yacht', 1, 1, 1, 0, 'object/tangible/shipcontrol/shared_shipcontrol_falcon.iff', 'space/space_item', 'shipcontrol_falcon', -0.76, 0.43, 21.14, 0, 0, 0, 1, -0.6, 0.43, 20),
  ('player_sorosuub_space_yacht', 2, 1, 7, 0, 'object/tangible/furniture/space/shared_frn_chair_falcon_passenger_s01.iff', 'frn_n', 'frn_chair', 0.75, 0.43, 21.15, 0, 0, 0, 1, 0.75, 0.43, 21.15),
  ('player_sorosuub_space_yacht', 3, 1, 4, 0, 'object/tangible/terminal/shared_terminal_pob_ship.iff', 'space/space_interaction', 'terminal_pob_ship', 0.88, -0.38, 16.37, 0, 0.707, 0, 0.707, 0.88, -0.38, 16.37),
  ('player_sorosuub_space_yacht', 4, 2, 5, 0, 'object/tangible/ship/interior_components/shared_escape_pod_hatch.iff', 'space/space_item', 'escape_pod', 6.89, -3.39, 22.03, 0, 0.707, 0, -0.707, 6.89, -3.39, 22.03),
  ('player_sorosuub_space_yacht', 5, 1, 6, 0, '', '', '', 0, 0.03, 18, 0, 0, 0, 1, 0, 0.03, 18),
  ('player_sorosuub_space_yacht', 6, 10, 10, 0, 'object/tangible/terminal/shared_terminal_elevator_up.iff', 'terminal_name', 'terminal_elevator', 1.05, -3.67, -15.57, 0, -0.707, 0, 0.707, -0.1, 1.33, -15.55),
  ('player_sorosuub_space_yacht', 7, 10, 11, 0, 'object/tangible/terminal/shared_terminal_elevator_down.iff', 'terminal_name', 'terminal_elevator', 1.06, 1.33, -15.56, 0, -0.707, 0, 0.707, -0.1, -3.67, -15.55),
  ('player_sorosuub_space_yacht', 8, 11, 10, 0, 'object/tangible/terminal/shared_terminal_elevator_up.iff', 'terminal_name', 'terminal_elevator', 3.28, 1.23, -21.87, 0, -0.707, 0, 0.707, 1.95, 5.33, -21.8),
  ('player_sorosuub_space_yacht', 9, 11, 11, 0, 'object/tangible/terminal/shared_terminal_elevator_down.iff', 'terminal_name', 'terminal_elevator', 3.25, 5.33, -21.86, 0, 0.707, 0, -0.707, 1.95, 1.23, -21.8);

REPLACE INTO ship_kits (kit, chassis, model, device_model, device_name, name_file, name_key, hull, radius, certificate, hyperdrive, starter, max_mass, speed_share, turn_share, gain, brake, yaw_gain, pitch_gain, roll_gain) VALUES
  ('sorosuub_space_yacht', 'player_sorosuub_space_yacht', 'object/ship/player/shared_player_sorosuub_space_yacht.iff', 'object/intangible/ship/shared_sorosuub_space_yacht_pcd.iff', 'sorosuub_space_yacht_pcd', 'space_ship', 'player_sorosuub_space_yacht',
   3000, 30, '', 1, 1, 100000, 0.8, 1, 10, 10, 50, 50, 37.5);
REPLACE INTO ship_kit_parts (kit, slot, component, armor, hits, energy, mass, front, back, store, recharge, output, speed, acceleration, yaw, pitch, roll) VALUES
  ('sorosuub_space_yacht', 0, 'rct_generic', 300, 300, 0, 0, 0, 0, 0, 0, 1000000000, 0, 0, 0, 0, 0),
  ('sorosuub_space_yacht', 1, 'eng_incom_fusialthrust', 100, 100, 0, 0, 0, 0, 0, 0, 0, 46, 0, RADIANS(21), RADIANS(41), RADIANS(41)),
  ('sorosuub_space_yacht', 2, 'shd_generic', 500, 400, 0, 0, 500, 500, 0, 5, 0, 0, 0, 0, 0, 0),
  ('sorosuub_space_yacht', 4, 'arm_generic', 200, 200, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('sorosuub_space_yacht', 5, 'arm_generic', 200, 200, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('sorosuub_space_yacht', 6, 'cap_generic', 100, 100, 0, 0, 0, 0, 512, 32.1, 0, 0, 0, 0, 0, 0),
  ('sorosuub_space_yacht', 7, 'bst_generic', 20, 20, 0, 0, 0, 0, 100, 5, 0, 15, 20, 0, 0, 0);
