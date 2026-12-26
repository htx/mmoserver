-- The newsnet terminals of Naboo: two each in four starports. The client's world shows them, but only Tatooine's and Corellia's were known here,
-- so using one on Naboo did nothing. Ids, rooms and places are those of the client's world.
--
-- Safe to run twice; an older ZoneServer runs with it as before.
USE swganh;

INSERT IGNORE INTO terminals (id, parent_id, terminal_type, oX, oY, oZ, oW, x, y, z, planet_id, dataStr) VALUES
  (4735424, 1692101, 9, 0, 1, 0, 0, -3.22812, 0.749357, -76.6582, 5, ''),
  (4735425, 1692101, 9, 0, 1, 0, 0, 3.404, 0.749357, -76.6582, 5, ''),
  (4115561, 1741539, 9, 0, 0.745174, 0, 0.66687, -15.7898, 0.639421, 54.6116, 5, ''),
  (4735418, 1741539, 9, 0, -0.703845, 0, 0.710353, 15.4745, 0.639421, 54.2908, 5, ''),
  (4735419, 2125382, 9, 0, 0.724836, 0, -0.688922, 15.4427, 0.639421, 54.4544, 5, ''),
  (4735420, 2125382, 9, 0, 0.717911, 0, 0.696135, -15.739, 0.639421, 54.641, 5, ''),
  (4735421, 4215410, 9, 0, 0.904752, 0, -0.425939, 15.6853, 0.639421, 52.6425, 5, ''),
  (4735422, 4215410, 9, 0, 0.735088, 0, 0.677972, -15.7468, 0.639421, 54.7049, 5, '');
