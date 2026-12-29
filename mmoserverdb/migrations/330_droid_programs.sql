-- Flight computers, droid programs and pilots' commands (docs/SPACE_DROIDS.md): what is in a flight computer's or an astromech's memory, which one is in a ship, and the commands the
-- client has for them. What the programs and commands do is in src/Common/DroidPrograms.h and PilotCommands.h.
--
-- The ZoneServer needs it. Safe to run twice.
USE swganh;

CREATE TABLE IF NOT EXISTS flight_computers (
  nr BIGINT(20) UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
  parent BIGINT(20) UNSIGNED NOT NULL COMMENT 'the datapad',
  level TINYINT UNSIGNED NOT NULL COMMENT '1 to 6',
  KEY parent (parent)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;

CREATE TABLE IF NOT EXISTS droid_programs (
  id BIGINT(20) UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
  device BIGINT(20) UNSIGNED NOT NULL COMMENT 'the number of the control device in the world: a flight computer or an astromech',
  program VARCHAR(48) NOT NULL COMMENT 'droidcommand_...',
  UNIQUE KEY once (device, program)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;

ALTER TABLE ships ADD COLUMN IF NOT EXISTS droid BIGINT(20) UNSIGNED NOT NULL DEFAULT 0 COMMENT 'the flight computer or astromech in it: its control device; 0: none';

DELETE FROM command_table WHERE id BETWEEN 2164 AND 2186;
INSERT INTO command_table (id, commandname, characterability, deny_in_states, scripthook, failscripthook, commandgroup, maxrangetotarget, addtocombatqueue, healthcost, actioncost, mindcost, accuracy_bonus, forcecost, forcecost_multiplier, cbt_spam, deny_in_locomotion, attacker_end_posture) VALUES
  (2164, 'droid', '', 8589934592, '', '', 0, 0, 0, 0, 0, 0, 0, 0, 0, '', 0, ''),
  (2165, 'iffscramble', 'iffscramble', 8589934592, '', '', 0, 0, 0, 0, 0, 0, 0, 0, 0, '', 0, ''),
  (2166, 'eshields', 'eshields', 15032385536, '', '', 0, 0, 0, 0, 0, 0, 0, 0, 0, '', 0, ''),
  (2167, 'eweapons', 'eweapons', 15032385536, '', '', 0, 0, 0, 0, 0, 0, 0, 0, 0, '', 0, ''),
  (2168, 'ethrust', 'ethrust', 15032385536, '', '', 0, 0, 0, 0, 0, 0, 0, 0, 0, '', 0, ''),
  (2169, 'pumpreactor', 'pumpreactor', 8589934592, '', '', 0, 0, 0, 0, 0, 0, 0, 0, 0, '', 0, ''),
  (2170, 'vrepair', 'vrepair', 15032385536, '', '', 0, 0, 0, 0, 0, 0, 0, 0, 0, '', 0, ''),
  (2171, 'vrepairother', 'vrepairother', 15032385536, '', '', 0, 0, 0, 0, 0, 0, 0, 0, 0, '', 0, ''),
  (2172, 'jstart1', 'jstart1', 15032385536, '', '', 0, 0, 0, 0, 0, 0, 0, 0, 0, '', 0, ''),
  (2173, 'jstart2', 'jstart2', 15032385536, '', '', 0, 0, 0, 0, 0, 0, 0, 0, 0, '', 0, ''),
  (2174, 'jstart3', 'jstart3', 15032385536, '', '', 0, 0, 0, 0, 0, 0, 0, 0, 0, '', 0, ''),
  (2175, 'epulse1', 'epulse1', 15032385536, '', '', 0, 0, 0, 0, 0, 0, 0, 0, 0, '', 0, ''),
  (2176, 'epulse2', 'epulse2', 15032385536, '', '', 0, 0, 0, 0, 0, 0, 0, 0, 0, '', 0, ''),
  (2177, 'epulse3', 'epulse3', 15032385536, '', '', 0, 0, 0, 0, 0, 0, 0, 0, 0, '', 0, ''),
  (2178, 'bstrike1', 'bstrike1', 15032385536, '', '', 0, 0, 0, 0, 0, 0, 0, 0, 0, '', 0, ''),
  (2179, 'bstrike2', 'bstrike2', 15032385536, '', '', 0, 0, 0, 0, 0, 0, 0, 0, 0, '', 0, ''),
  (2180, 'bstrike3', 'bstrike3', 15032385536, '', '', 0, 0, 0, 0, 0, 0, 0, 0, 0, '', 0, ''),
  (2181, 'ptrap1', 'ptrap1', 15032385536, '', '', 0, 0, 0, 0, 0, 0, 0, 0, 0, '', 0, ''),
  (2182, 'ptrap2', 'ptrap2', 15032385536, '', '', 0, 0, 0, 0, 0, 0, 0, 0, 0, '', 0, ''),
  (2183, 'nblast', 'nblast', 15032385536, '', '', 0, 0, 0, 0, 0, 0, 0, 0, 0, '', 0, ''),
  (2184, 'inspacerepair', 'inspacerepair', 15032385536, '', '', 0, 0, 0, 0, 0, 0, 0, 0, 0, '', 0, ''),
  (2185, 'inspacereload', 'inspacereload', 15032385536, '', '', 0, 0, 0, 0, 0, 0, 0, 0, 0, '', 0, ''),
  (2186, 'inspacerr', 'inspacerr', 15032385536, '', '', 0, 0, 0, 0, 0, 0, 0, 0, 0, '', 0, '');

-- Who can give which command where in a ship: as the client's own table (command_table_space.iff) has it. A pilot of a ship with rooms has neither the programs nor the commands of his
-- profession, whoever sits at the operations station has.
UPDATE command_table SET deny_in_states = deny_in_states | CAST(7516192768 AS UNSIGNED) WHERE commandname IN ('boosteron', 'boosteroff', 'hyperspace', 'aborthyperspace', 'undock');
UPDATE command_table SET deny_in_states = deny_in_states | CAST(9663676416 AS UNSIGNED) WHERE commandname IN ('escapepod');

-- What can be run is in the pilot's list of commands under these names. The server finds a command by its place: no number may be left out.
SET @n := (SELECT MAX(id) FROM skillcommands);
INSERT INTO skillcommands (id, name)
  SELECT @n := @n + 1, p.name FROM (SELECT 0 AS nr, 'droid+droidcommand_mutedroid' AS name UNION ALL SELECT 1, 'droid+droidcommand_reactoroverloadone' UNION ALL SELECT 2, 'droid+droidcommand_reactoroverloadtwo' UNION ALL SELECT 3, 'droid+droidcommand_reactoroverloadthree' UNION ALL SELECT 4, 'droid+droidcommand_reactoroverloadfour' UNION ALL SELECT 5, 'droid+droidcommand_reactornormalize' UNION ALL SELECT 6, 'droid+droidcommand_engineoverloadone' UNION ALL SELECT 7, 'droid+droidcommand_engineoverloadtwo' UNION ALL SELECT 8, 'droid+droidcommand_engineoverloadthree' UNION ALL SELECT 9, 'droid+droidcommand_engineoverloadfour' UNION ALL SELECT 10, 'droid+droidcommand_engineefficiencyone' UNION ALL SELECT 11, 'droid+droidcommand_engineefficiencytwo' UNION ALL SELECT 12, 'droid+droidcommand_engineefficiencythree' UNION ALL SELECT 13, 'droid+droidcommand_engineefficiencyfour' UNION ALL SELECT 14, 'droid+droidcommand_enginenormalize' UNION ALL SELECT 15, 'droid+droidcommand_weaponoverloadone' UNION ALL SELECT 16, 'droid+droidcommand_weaponoverloadtwo' UNION ALL SELECT 17, 'droid+droidcommand_weaponoverloadthree' UNION ALL SELECT 18, 'droid+droidcommand_weaponoverloadfour' UNION ALL SELECT 19, 'droid+droidcommand_weaponeffeciencyone' UNION ALL SELECT 20, 'droid+droidcommand_weaponeffeciencytwo' UNION ALL SELECT 21, 'droid+droidcommand_weaponeffeciencythree' UNION ALL SELECT 22, 'droid+droidcommand_weaponeffeciencyfour' UNION ALL SELECT 23, 'droid+droidcommand_weaponnormalize' UNION ALL SELECT 24, 'droid+droidcommand_weapcappowerupone' UNION ALL SELECT 25, 'droid+droidcommand_weapcappoweruptwo' UNION ALL SELECT 26, 'droid+droidcommand_weapcappowerupthree' UNION ALL SELECT 27, 'droid+droidcommand_weapcappowerupfour' UNION ALL SELECT 28, 'droid+droidcommand_weapcapequalize' UNION ALL SELECT 29, 'droid+droidcommand_weapcaptoshieldone' UNION ALL SELECT 30, 'droid+droidcommand_weapcaptoshieldtwo' UNION ALL SELECT 31, 'droid+droidcommand_weapcaptoshieldthree' UNION ALL SELECT 32, 'droid+droidcommand_weapcaptoshieldfour' UNION ALL SELECT 33, 'droid+droidcommand_shieldadjustfrontone' UNION ALL SELECT 34, 'droid+droidcommand_shieldadjustfronttwo' UNION ALL SELECT 35, 'droid+droidcommand_shieldadjustfrontthree' UNION ALL SELECT 36, 'droid+droidcommand_shieldadjustfrontfour' UNION ALL SELECT 37, 'droid+droidcommand_shieldadjustrearone' UNION ALL SELECT 38, 'droid+droidcommand_shieldadjustreartwo' UNION ALL SELECT 39, 'droid+droidcommand_shieldadjustrearthree' UNION ALL SELECT 40, 'droid+droidcommand_shieldadjustrearfour' UNION ALL SELECT 41, 'droid+droidcommand_shieldnormalize' UNION ALL SELECT 42, 'droid+droidcommand_shieldbacktofronttwenty' UNION ALL SELECT 43, 'droid+droidcommand_shieldbacktofrontfifty' UNION ALL SELECT 44, 'droid+droidcommand_shieldbacktofronteighty' UNION ALL SELECT 45, 'droid+droidcommand_shieldbacktofronthundred' UNION ALL SELECT 46, 'droid+droidcommand_shieldfronttobacktwenty' UNION ALL SELECT 47, 'droid+droidcommand_shieldfronttobackfifty' UNION ALL SELECT 48, 'droid+droidcommand_shieldfronttobackeighty' UNION ALL SELECT 49, 'droid+droidcommand_shieldfronttobackhundred' UNION ALL SELECT 50, 'droid+droidcommand_shieldemergencyfront' UNION ALL SELECT 51, 'droid+droidcommand_shieldemergencyrear') p WHERE NOT EXISTS (SELECT 1 FROM skillcommands s WHERE s.name = p.name) ORDER BY p.nr;

DROP FUNCTION IF EXISTS sf_FlightComputerMake;
DROP FUNCTION IF EXISTS sf_DroidProgramLoad;
DELIMITER $$

-- The thing goes and the flight computer comes, or neither. 0: he has one already, or the thing isn't there.
CREATE FUNCTION sf_FlightComputerMake(thing BIGINT UNSIGNED, holder BIGINT UNSIGNED, datapad BIGINT UNSIGNED, its_level INT) RETURNS BIGINT UNSIGNED
  MODIFIES SQL DATA
BEGIN
  IF EXISTS (SELECT 1 FROM flight_computers f WHERE f.parent = datapad) THEN
    RETURN 0;
  END IF;
  DELETE FROM items WHERE id = thing AND parent_id = holder;
  IF ROW_COUNT() = 0 THEN
    RETURN 0;
  END IF;
  DELETE FROM item_attributes WHERE item_id = thing;
  INSERT INTO flight_computers (parent, level) VALUES (datapad, its_level);
  RETURN LAST_INSERT_ID();
END $$

-- 'chip' 0: he knows the program himself.
CREATE FUNCTION sf_DroidProgramLoad(its_device BIGINT UNSIGNED, what VARCHAR(48) CHARSET utf8 COLLATE utf8_general_ci, chip BIGINT UNSIGNED, holder BIGINT UNSIGNED) RETURNS BIGINT UNSIGNED
  MODIFIES SQL DATA
BEGIN
  IF EXISTS (SELECT 1 FROM droid_programs p WHERE p.device = its_device AND p.program = what) THEN
    RETURN 0;
  END IF;
  IF chip <> 0 THEN
    DELETE FROM items WHERE id = chip AND parent_id = holder;
    IF ROW_COUNT() = 0 THEN
      RETURN 0;
    END IF;
    DELETE FROM item_attributes WHERE item_id = chip;
  END IF;
  INSERT INTO droid_programs (device, program) VALUES (its_device, what);
  RETURN LAST_INSERT_ID();
END $$

DELIMITER ;
