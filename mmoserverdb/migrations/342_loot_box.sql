-- The loot box of ships one can walk about in (docs/SPACE.md, "Ships with rooms"): what is found in space goes into it. Written by tools/reference/ship_inside_sql.py, which
-- says where its numbers are from: edit that, not this.
--
-- Needs migration 303. Safe to run twice.
USE swganh;

-- 75 things: the volume of the client's template. (Not REPLACE: that takes every box there is along, and what is in it.)
INSERT INTO item_types (id, object_string, stf_name, stf_file, stf_detail_name, stf_detail_file, bazaar_category, equipSlots, equipRestrictions, complete, b_isSitable, container) VALUES
  (9113, 'object/tangible/container/drum/shared_pob_ship_loot_box.iff', 'pob_loot', 'space/space_interaction', 'pob_loot', 'space/space_interaction', 0, '0', 0, 'No', 0, 75)
  ON DUPLICATE KEY UPDATE object_string = VALUES(object_string), stf_name = VALUES(stf_name), stf_file = VALUES(stf_file), stf_detail_name = VALUES(stf_detail_name), stf_detail_file = VALUES(stf_detail_file), bazaar_category = VALUES(bazaar_category), equipSlots = VALUES(equipSlots), equipRestrictions = VALUES(equipRestrictions), complete = VALUES(complete), b_isSitable = VALUES(b_isSitable), container = VALUES(container);

DELETE FROM ship_fixtures WHERE number BETWEEN 40 AND 49;
INSERT INTO ship_fixtures (chassis, number, room, kind, slot, model, name_file, name_key, x, y, z, qx, qy, qz, qw, stand_x, stand_y, stand_z) VALUES
  ('player_yt1300', 40, 5, 12, 0, '', '', '', -10.53, -1.7, -2.68, 0, 0.65, 0, 0.76, -10.53, -1.7, -2.68),
  ('player_ykl37r', 40, 8, 12, 0, '', '', '', -2.13, -1.77, 5.41, 0, 0.707, 0, 0.707, -2.13, -1.77, 5.41),
  ('player_decimator', 40, 2, 12, 0, '', '', '', -7.54, -1.5, -1.07, 0, 0.707, 0, 0.707, -7.54, -1.5, -1.07);

-- A ship's own box, in the room its plan has for it; it is made when the ship is entered for the first time. 0: this ship has none.
DROP FUNCTION IF EXISTS sf_ShipLootBox;
DELIMITER $$
CREATE FUNCTION sf_ShipLootBox(of_ship BIGINT(20) UNSIGNED, of_chassis VARCHAR(40)) RETURNS BIGINT(20) UNSIGNED SQL SECURITY INVOKER
BEGIN
  DECLARE box, cell BIGINT(20) UNSIGNED DEFAULT 0;
  DECLARE at_room INT DEFAULT 0;
  SELECT IFNULL(MIN(i.id), 0) FROM items i INNER JOIN structure_cells c ON (c.id = i.parent_id) WHERE c.parent_id = of_ship AND i.item_type = 9113 INTO box;
  SELECT IFNULL(MAX(room), 0) FROM ship_fixtures WHERE chassis = of_chassis AND kind = 12 INTO at_room;
  SELECT IFNULL(MAX(v.id), 0) FROM (SELECT id, ROW_NUMBER() OVER (ORDER BY id) AS number FROM structure_cells WHERE parent_id = of_ship) v WHERE v.number = at_room INTO cell;
  IF cell = 0 THEN
    RETURN 0;
  END IF;
  IF box > 0 THEN
    -- where the plan has it now
    UPDATE items i INNER JOIN ship_fixtures f ON (f.chassis = of_chassis AND f.kind = 12) SET i.parent_id = cell, i.x = f.x, i.y = f.y, i.z = f.z, i.oX = f.qx, i.oY = f.qy, i.oZ = f.qz, i.oW = f.qw WHERE i.id = box;
    RETURN box;
  END IF;
  INSERT INTO items (parent_id, item_family, item_type, privateowner_id, x, y, z, oX, oY, oZ, oW)
    SELECT cell, 5, 9113, 0, x, y, z, qx, qy, qz, qw FROM ship_fixtures WHERE chassis = of_chassis AND kind = 12;
  RETURN LAST_INSERT_ID();
END $$
DELIMITER ;
