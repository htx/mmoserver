/*
---------------------------------------------------------------------------------------
This source file is part of SWG:ANH (Star Wars Galaxies - A New Hope - Server Emulator)

For more information, visit http://www.swganh.com

Copyright (c) 2006 - 2010 The SWG:ANH Team
---------------------------------------------------------------------------------------
This library is free software; you can redistribute it and/or
modify it under the terms of the GNU Lesser General Public
License as published by the Free Software Foundation; either
version 2.1 of the License, or (at your option) any later version.

This library is distributed in the hope that it will be useful,
but WITHOUT ANY WARRANTY; without even the implied warranty of
MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the GNU
Lesser General Public License for more details.

You should have received a copy of the GNU Lesser General Public
License along with this library; if not, write to the Free Software
Foundation, Inc., 51 Franklin Street, Fifth Floor, Boston, MA  02110-1301  USA
---------------------------------------------------------------------------------------
*/

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8 */;

/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;

USE swganh;

--
-- Definition of function `sf_DefaultHouseCreate`
--

DROP FUNCTION IF EXISTS `sf_DefaultHouseCreate`;

DELIMITER $$

CREATE FUNCTION `sf_DefaultHouseCreate`(type_id INT(11), parent_id BIGINT(20), privateowner_id BIGINT(20), inPlanet INT, oX FLOAT, oY FLOAT, oZ FLOAT, oW FLOAT, inX FLOAT, inY FLOAT, inZ FLOAT, custom_name CHAR(255), deed_id BIGINT(20)) RETURNS bigint(20) SQL SECURITY INVOKER
BEGIN

  
  DECLARE tmpCells INT;
  DECLARE structureID BIGINT(20);
  DECLARE attr_id INT;
  DECLARE attr_order INT;
  DECLARE attr_value CHAR(255);
  DECLARE loopEnd INT DEFAULT 0;
  DECLARE startingCellID BIGINT DEFAULT 0;
  DECLARE TerminalOffset INT DEFAULT 0;
  DECLARE TerminalCell BIGINT DEFAULT 0;
  DECLARE t_value INT DEFAULT 0;

  
  

  DECLARE terminal_count INT;        
  DECLARE final_terminal_id INT;
  DECLARE final_terminal_type INT;
  DECLARE final_structure_type INT;
  DECLARE final_cell_id INT;
  DECLARE final_x FLOAT;
  DECLARE final_y FLOAT;
  DECLARE final_z FLOAT;
  DECLARE final_qx FLOAT;
  DECLARE final_qy FLOAT;
  DECLARE final_qz FLOAT;
  DECLARE final_qw FLOAT;
  DECLARE final_planet INT DEFAULT 99;

  
  

  DECLARE cur_1 CURSOR FOR SELECT attribute_id,attribute_value,attribute_order FROM swganh.structure_attribute_defaults WHERE structure_attribute_defaults.structure_type=type_id;
  DECLARE CTerminal CURSOR FOR SELECT * FROM swganh.structure_terminal_link WHERE structure_type = type_id;
  DECLARE CONTINUE HANDLER FOR SQLSTATE '02000' SET loopEnd = 1;


  SELECT cellcount FROM structure_type_data WHERE structure_type_data.type = type_id LIMIT 1 INTO tmpCells;

  -- The table gives the ids, which never come back. The highest id + 1 was given
  -- again when the newest house had been destroyed, and what still lay in one of
  -- its cells was in the next house then.
  INSERT INTO structures VALUES (NULL, type_id, oX, oY, oZ, oW, inX, inY, inZ, custom_name, privateowner_id, 0, 0, inPlanet, 0);

  SET structureID = LAST_INSERT_ID();

  -- 1 is public: what belongs to a city always is, and a merchant tent
  INSERT INTO houses VALUES (structureID, IF(EXISTS (SELECT 1 FROM structure_type_data t WHERE t.type = type_id AND t.object_string LIKE '%\_merchant\_tent\_%'), 1,
    IFNULL((SELECT k.civic FROM city_structure_kinds k WHERE k.structure_type = type_id), 0)));

  -- One statement: the ids follow each other, also when somebody else builds.
  -- A cell's number in the building is counted from the first one.
  INSERT INTO structure_cells (parent_id)
    WITH RECURSIVE cell (nr) AS (SELECT 1 UNION ALL SELECT nr + 1 FROM cell WHERE nr < tmpCells)
    SELECT structureID FROM cell WHERE nr <= tmpCells;

  IF tmpCells > 0 AND (SELECT MAX(id) - MIN(id) + 1 FROM structure_cells WHERE structure_cells.parent_id = structureID) <> tmpCells THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'The cells of the new house have no consecutive ids';
  END IF;

  SELECT id FROM structure_cells WHERE structure_cells.parent_id = structureID ORDER BY id LIMIT 1 INTO startingCellID;

  SET loopend = 0;

  
  

  SELECT COUNT(*) from structure_terminal_link WHERE id = type_id INTO terminal_count;

  

    OPEN CTerminal;
      REPEAT
      FETCH CTerminal INTO
       final_terminal_id,
       final_terminal_type,
       final_structure_type,
       final_cell_id,
       final_x,
       final_y,
       final_z,
       final_qx,
       final_qy,
       final_qz,
       final_qw;

  
  

  SET TerminalCell = startingCellID + final_cell_id;

      IF NOT loopEnd THEN

        INSERT INTO terminals VALUES (NULL, TerminalCell, final_terminal_type, final_qx, final_qy, final_qz, final_qw, final_x, final_y, final_z, final_planet, NULL, 0, 0, 0, NULL);

      END IF;

    UNTIL loopEnd END REPEAT;

    CLOSE CTerminal;

  

  INSERT INTO structure_admin_data VALUES (NULL, structureID, privateowner_id, 'ADMIN');

 SET loopend = 0;
  OPEN cur_1;
    REPEAT
      FETCH cur_1 INTO attr_id, attr_value, attr_order;
        IF NOT loopEnd THEN
          INSERT INTO structure_attributes VALUES (structureID, attr_id, attr_value, attr_order, NULL);

          SELECT ia.value FROM item_attributes ia WHERE ia.item_id = deed_id AND ia.attribute_id = attr_id INTO t_value;

          IF t_value IS NOT NULL THEN

            UPDATE structure_attributes sa SET sa.value = t_value WHERE sa.structure_id = structureID AND sa.attribute_id = attr_id;

          END IF;
        END IF;
    UNTIL loopEnd END REPEAT;

    CLOSE cur_1;

  
  

  RETURN(structureID);

  END $$

DELIMITER ;
/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
