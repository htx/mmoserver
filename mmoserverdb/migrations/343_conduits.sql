-- Plasma conduits in the ships one can walk about in (docs/SPACE.md, "Damage inside a ship"): they burst when their part is hit. Written by tools/reference/ship_inside_sql.py,
-- which says where its numbers are from: edit that, not this.
--
-- Needs migration 300, and the ZoneServer of the same day. Safe to run twice.
USE swganh;

DELETE FROM ship_fixtures WHERE number BETWEEN 50 AND 59;
INSERT INTO ship_fixtures (chassis, number, room, kind, slot, model, name_file, name_key, x, y, z, qx, qy, qz, qw, stand_x, stand_y, stand_z) VALUES
  ('player_yt1300', 50, 6, 13, 0, 'object/tangible/ship/interior_components/shared_plasma_conduit_interior.iff', 'space/space_item', 'conduit_reactor', 2.04, -0.4, -7.1, 0.01, -0.01, 0.71, -0.71, 2.04, -0.4, -7.1),
  ('player_yt1300', 51, 3, 13, 0, 'object/tangible/ship/interior_components/shared_plasma_conduit_interior.iff', 'space/space_item', 'conduit_reactor', -2.57, -1.03, 13.45, 0, 1, 0, 0, -2.57, -1.03, 13.45),
  ('player_yt1300', 52, 2, 13, 0, 'object/tangible/ship/interior_components/shared_plasma_conduit_interior.iff', 'space/space_item', 'conduit_reactor', 10.94, 0.52, 10.51, 0, 0.71, 0, 0.71, 10.94, 0.52, 10.51),
  ('player_yt1300', 53, 5, 13, 1, 'object/tangible/ship/interior_components/shared_plasma_conduit_interior.iff', 'space/space_item', 'conduit_engine', -2.1, -0.34, -7.17, -0.02, -0.04, 0.69, 0.72, -2.1, -0.34, -7.17),
  ('player_yt1300', 54, 3, 13, 1, 'object/tangible/ship/interior_components/shared_plasma_conduit_interior.iff', 'space/space_item', 'conduit_engine', -0.12, -1.03, 13.46, -0.71, 0.71, 0, 0, -0.12, -1.03, 13.46),
  ('player_yt1300', 55, 2, 13, 1, 'object/tangible/ship/interior_components/shared_plasma_conduit_interior.iff', 'space/space_item', 'conduit_engine', 14.86, 0.52, 10.62, 0, -0.71, 0, 0.71, 14.86, 0.52, 10.62),
  ('player_yt1300', 56, 3, 13, 2, 'object/tangible/ship/interior_components/shared_plasma_conduit_interior.iff', 'space/space_item', 'conduit_shield_0', 3.33, -0.01, 2.84, 0, 0, 0, 1, 3.33, -0.01, 2.84),
  ('player_yt1300', 57, 6, 13, 6, 'object/tangible/ship/interior_components/shared_plasma_conduit_interior.iff', 'space/space_item', 'conduit_capacitor', 3.51, 0.61, -2, 0, 1, 0, 0, 3.51, 0.61, -2),
  ('player_yt1300', 58, 4, 13, 6, 'object/tangible/ship/interior_components/shared_plasma_conduit_interior.iff', 'space/space_item', 'conduit_capacitor', -6.43, 1.63, -0.02, -0.4, 0.59, -0.4, -0.59, -6.43, 1.63, -0.02),
  ('player_ykl37r', 50, 6, 13, 0, 'object/tangible/ship/interior_components/shared_plasma_conduit_interior.iff', 'space/space_item', 'conduit_reactor', 0.49, 0.31, -10.25, 0, 0, 0, 1, 0.49, 0.31, -10.25),
  ('player_ykl37r', 51, 6, 13, 1, 'object/tangible/ship/interior_components/shared_plasma_conduit_interior.iff', 'space/space_item', 'conduit_engine', -2.51, 0.31, -10.25, 0, 0, 0, 1, -2.51, 0.31, -10.25),
  ('player_ykl37r', 52, 6, 13, 2, 'object/tangible/ship/interior_components/shared_plasma_conduit_interior.iff', 'space/space_item', 'conduit_shield_0', 2.99, 0.31, -5.48, 0, 1, 0, 0, 2.99, 0.31, -5.48),
  ('player_ykl37r', 53, 6, 13, 6, 'object/tangible/ship/interior_components/shared_plasma_conduit_interior.iff', 'space/space_item', 'conduit_capacitor', -2.51, 0.31, -5.48, 0, 1, 0, 0, -2.51, 0.31, -5.48),
  ('player_decimator', 50, 2, 13, 0, 'object/tangible/ship/interior_components/shared_plasma_conduit_interior.iff', 'space/space_item', 'conduit_reactor', -7.42, 0.61, -4.27, 0, 0, 0, 1, -7.42, 0.61, -4.27),
  ('player_decimator', 51, 2, 13, 1, 'object/tangible/ship/interior_components/shared_plasma_conduit_interior.iff', 'space/space_item', 'conduit_engine', 6.58, 0.61, -4.27, 0, 0, 0, 1, 6.58, 0.61, -4.27),
  ('player_decimator', 52, 2, 13, 2, 'object/tangible/ship/interior_components/shared_plasma_conduit_interior.iff', 'space/space_item', 'conduit_shield_0', -0.92, 0.21, 9.2, 0, 1, 0, 0, -0.92, 0.21, 9.2),
  ('player_decimator', 53, 2, 13, 6, 'object/tangible/ship/interior_components/shared_plasma_conduit_interior.iff', 'space/space_item', 'conduit_capacitor', -7.42, 0.61, 2.04, 0, 1, 0, 0, -7.42, 0.61, 2.04);
