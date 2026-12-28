-- Things in ships with rooms (docs/SPACE.md, "Ships with rooms"). A ship's rooms have numbers of their own from the first launch on, as a house's have, and
-- what is put down in one has that number for its parent: so it is there again when the ship is.
--
-- Needs migration 300. Safe to run twice.
USE swganh;

-- The numbers of a ship's rooms in their order, "1,2,3"; those that aren't there yet are made.
DROP FUNCTION IF EXISTS sf_ShipCells;
DELIMITER $$
CREATE FUNCTION sf_ShipCells(of_ship BIGINT(20) UNSIGNED, how_many INT) RETURNS TEXT SQL SECURITY INVOKER
BEGIN
  DECLARE there INT DEFAULT 0;
  SELECT COUNT(*) FROM structure_cells WHERE parent_id = of_ship INTO there;
  WHILE there < how_many DO
    INSERT INTO structure_cells (parent_id) VALUES (of_ship);
    SET there = there + 1;
  END WHILE;
  RETURN (SELECT GROUP_CONCAT(id ORDER BY id) FROM structure_cells WHERE parent_id = of_ship);
END $$
DELIMITER ;
