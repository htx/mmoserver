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

use swganh;

--
-- Definition of procedure `sp_ResourceRotate`
--

DROP PROCEDURE IF EXISTS `sp_ResourceRotate`;

DELIMITER $$

CREATE PROCEDURE `sp_ResourceRotate`() SQL SECURITY INVOKER
BEGIN
  ##
  ## sp_ResourceRotate()
  ##
  ## Retires every active resource whose spawn_end has passed and spawns
  ## others in their places (sp_ResourceFill). Returns the number spawned.
  ##
  ## The zone servers call it on startup and every few minutes, then load
  ## the changes. A named lock keeps concurrent calls from doing the work
  ## twice: a call that finds the lock taken waits for that rotation to
  ## finish (it then finds nothing left), so the caller never loads a
  ## half-done rotation. It returns 0 if the wait times out, and on a
  ## database whose resources were never spawned.
  DECLARE rotated INT DEFAULT 0;

  IF GET_LOCK('swganh.sp_ResourceRotate', 30) = 1 THEN
    IF EXISTS (SELECT 1 FROM resources WHERE active = 1) THEN
      START TRANSACTION;
      UPDATE resources SET active = 0 WHERE active = 1 AND spawn_end <= NOW();
      CALL sp_ResourceFill(rotated);
      COMMIT;
    END IF;
    DO RELEASE_LOCK('swganh.sp_ResourceRotate');
  END IF;

  SELECT rotated;
END $$

DELIMITER ;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
