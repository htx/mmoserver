-- The Tatooine guild hall that its deed builds (style 2) had its Guild Management Terminal at the place where the other halls have it. That is outside of this building's
-- rooms, so nobody could reach it (KNOWN_ISSUES #43, #282). It stands in the lobby now, at the end of the niche opposite of the structure terminal. The room and the height of
-- its floor are the client's (its layout, ply_tato_assoc_hall_civ_s02), the place in it is Reconstructed. Halls that are there get it too, after the zone has been started again.
--
-- Safe to run twice.
USE swganh;

UPDATE structure_terminal_link SET cellId = 1, x = -10.3, y = 1.49, z = 10.3, qx = 0, qy = 1, qz = 0, qw = 0 WHERE structure_type = 47 AND terminal_type = 21;

UPDATE terminals t
  INNER JOIN structure_cells c ON (c.id = t.parent_id)
  INNER JOIN structures s ON (s.ID = c.parent_id AND s.Type = 47)
  INNER JOIN (SELECT parent_id, MIN(id) AS first_cell FROM structure_cells GROUP BY parent_id) f ON (f.parent_id = s.ID)
  SET t.parent_id = f.first_cell + 1, t.x = -10.3, t.y = 1.49, t.z = 10.3, t.oX = 0, t.oY = 1, t.oZ = 0, t.oW = 0
  WHERE t.terminal_type = 21;
