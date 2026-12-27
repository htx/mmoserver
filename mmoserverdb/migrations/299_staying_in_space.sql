-- Who logs out in space is there again when he comes back, in his ship, where it was (docs/SPACE.md, "Nobody gets lost in space"). And nobody is still "piloting a ship"
-- on the ground: that was saved with the character.
--
-- Needs migration 295 and the ZoneServer and ConnectionServer of the same day. Safe to run twice.
USE swganh;

-- exit_x to exit_capacitor say where a ship comes out of hyperspace; now also where it waits for its pilot.
ALTER TABLE ships
  MODIFY COLUMN exit_x FLOAT NULL COMMENT 'where it is in the zone `flies` when its pilot comes: out of hyperspace, or back after a logout; NULL: near the station',
  ADD COLUMN IF NOT EXISTS exit_turn_w FLOAT NULL COMMENT 'how it is turned; NULL: it comes out of hyperspace',
  ADD COLUMN IF NOT EXISTS exit_turn_x FLOAT NOT NULL DEFAULT 0,
  ADD COLUMN IF NOT EXISTS exit_turn_y FLOAT NOT NULL DEFAULT 0,
  ADD COLUMN IF NOT EXISTS exit_turn_z FLOAT NOT NULL DEFAULT 0,
  ADD COLUMN IF NOT EXISTS exit_booster FLOAT NOT NULL DEFAULT 0,
  ADD COLUMN IF NOT EXISTS exit_wings TINYINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '1: open',
  ADD COLUMN IF NOT EXISTS exit_behind TINYINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '1: his client begins 1200 m behind the place it is told';

-- piloting, operating, gunning, in a ship, piloting a big one
UPDATE character_attributes SET states = states & ~CAST(0x3E0000000 AS UNSIGNED) WHERE states & 0x3E0000000 <> 0;

-- "/logout" from the pilot's seat, or nobody could leave space properly.
UPDATE command_table SET deny_in_states = deny_in_states & ~CAST(0x3E0000000 AS UNSIGNED) WHERE commandname = 'logoutServer';

-- Back to the starport he came from: nobody runs that space, or his ship isn't there. A character's place while he is in space is that starport's; without any ship nothing
-- says on which planet that is, so it is Mos Eisley's then. A ship that was just destroyed is patched up as at the station.
DROP FUNCTION IF EXISTS sf_ShipComeHome;
DELIMITER $$
CREATE FUNCTION sf_ShipComeHome(character_id BIGINT(20) UNSIGNED) RETURNS INT SQL SECURITY INVOKER
BEGIN
  DECLARE home INT DEFAULT NULL;
  SELECT planet FROM ships WHERE owner = character_id AND flies IS NOT NULL ORDER BY id LIMIT 1 INTO home;
  IF home IS NULL THEN
    UPDATE characters SET parent_id = 0, planet_id = 8, x = 3528, y = 5, z = -4804 WHERE id = character_id;
  ELSE
    UPDATE characters SET parent_id = 0, planet_id = home WHERE id = character_id;
  END IF;
  UPDATE ships s LEFT JOIN ship_kits k ON (k.kit = s.kit) SET s.flies = NULL, s.exit_x = NULL, s.hull = GREATEST(s.hull, IFNULL(s.max_hull, IFNULL(k.hull, 0)) * 0.25)
   WHERE s.owner = character_id AND s.flies IS NOT NULL;
  RETURN IFNULL(home, 8);
END $$

-- The zone in which a character begins who logs in. 'runs' says whether the one he was in last is there.
DROP FUNCTION IF EXISTS sf_ShipLogin $$
CREATE FUNCTION sf_ShipLogin(character_id BIGINT(20) UNSIGNED, runs INT) RETURNS INT SQL SECURITY INVOKER
BEGIN
  DECLARE last_zone INT DEFAULT NULL;
  SELECT planet_id FROM characters WHERE id = character_id INTO last_zone;
  IF EXISTS (SELECT 1 FROM planet WHERE planet_id = last_zone AND LEFT(name, 6) = 'space_') THEN
    IF runs = 0 OR NOT EXISTS (SELECT 1 FROM ships WHERE owner = character_id AND flies = last_zone) THEN
      RETURN sf_ShipComeHome(character_id);
    END IF;
  ELSE
    -- he is on the ground, so no ship of his can be out
    UPDATE ships SET flies = NULL, exit_x = NULL WHERE owner = character_id AND flies IS NOT NULL;
  END IF;
  RETURN last_zone;
END $$
DELIMITER ;
