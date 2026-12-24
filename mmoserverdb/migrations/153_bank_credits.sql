-- Bank credits: the hourly maintenance, and what a galaxy account is paid (KNOWN_ISSUES #87).
--
-- The function and the procedure are the ones in swganh/functions and
-- swganh/procedures; they are here for databases that only get their migrations.
--
-- Belongs to the ZoneServer and ChatServer that write bank credits as changes, but
-- works with the ones before too, and they work without it: then two structures of
-- one owner can still get an hour for free, and a tip's surcharge isn't counted.
-- Safe to run twice.
USE swganh;

SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='STRICT_TRANS_TABLES,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION';

-- The owner's bank row is locked before anything is read.
DROP FUNCTION IF EXISTS `sf_HarvesterUseMaintenance`;

DELIMITER $$

CREATE FUNCTION `sf_HarvesterUseMaintenance`(hID BIGINT(20)) RETURNS int(11) SQL SECURITY INVOKER
BEGIN

--
-- One hour's maintenance for a structure of any kind: the chat server runs
-- it hourly for every structure (houses, harvesters, factories...).
-- structure_type_data.maint_cost_wk is per week; the hour's charge is a
-- 168th of it (the status window shows the same rate). It took a 336th,
-- half the hour's charge, which rounded to nothing, and compared the pool
-- with the weekly rate (#39).
--
-- Returns 0 paid from the pool, 1 the pool ran out and the owner's bank
-- paid the rest, 2 nothing left to pay with: the structure loses
-- condition, and a harvester or factory stops, 3 its condition reached 0,
-- 5 not a structure with maintenance.
--

  DECLARE owner BIGINT(20) DEFAULT NULL;
  DECLARE kind INTEGER DEFAULT NULL;
  DECLARE weekly INTEGER DEFAULT NULL;
  DECLARE decayRate INTEGER DEFAULT 0;
  DECLARE maxCondition INTEGER DEFAULT 0;
  DECLARE hourly INTEGER;
  DECLARE poolChar VARCHAR(128) DEFAULT NULL;
  DECLARE pool INTEGER DEFAULT 0;
  DECLARE bank INTEGER DEFAULT 0;
  DECLARE shortfall INTEGER;
  DECLARE struct_condition INTEGER;

  -- a missing row leaves the variable as it was
  DECLARE CONTINUE HANDLER FOR NOT FOUND BEGIN END;

  -- Locked before anything is read: an owner's structures are charged side by
  -- side, and with what one had read the database refused the other's change
  -- of his bank ("Record has changed since last read"): an hour for free.
  SELECT s.owner, s.type FROM structures s WHERE s.ID = hID INTO owner, kind FOR UPDATE;
  SELECT b.credits FROM banks b WHERE b.id = owner + 4 INTO bank FOR UPDATE;

  SELECT st.maint_cost_wk, st.decay_rate, st.max_condition
    FROM structure_type_data st WHERE st.type = kind INTO weekly, decayRate, maxCondition;
  IF weekly IS NULL OR weekly <= 0 THEN
    RETURN 5;
  END IF;
  SET hourly = CEIL(weekly / 168);

  SELECT sa.value FROM structure_attributes sa
    WHERE sa.structure_id = hID AND sa.attribute_id = 382 INTO poolChar;
  SET pool = COALESCE(CAST(poolChar AS SIGNED), 0);

  IF pool >= hourly THEN
    UPDATE structure_attributes sa SET sa.value = CAST(pool - hourly AS CHAR(128))
      WHERE sa.structure_id = hID AND sa.attribute_id = 382;
    RETURN 0;
  END IF;

  -- the pool runs out: the bank pays the rest if it can
  SET shortfall = hourly - GREATEST(pool, 0);
  UPDATE structure_attributes sa SET sa.value = '0'
    WHERE sa.structure_id = hID AND sa.attribute_id = 382;

  IF bank >= shortfall THEN
    UPDATE banks SET credits = credits - shortfall WHERE id = owner + 4;
    RETURN 1;
  END IF;
  IF bank > 0 THEN
    UPDATE banks SET credits = 0 WHERE id = owner + 4;
    SET shortfall = shortfall - bank;
  END IF;

  -- nothing left to pay with: harvesters and factories stop, and the
  -- structure loses condition (health, down to 0): decay_rate percent of
  -- its maximum per unpaid hour (a factory, 6, lasts about 17 hours; a
  -- small house, 3, about 33). Reconstructed, not from a source: the old
  -- formula took 60% of a factory's condition in an unpaid hour.
  UPDATE harvesters h SET h.active = 0 WHERE h.ID = hID;
  UPDATE factories f SET f.active = 0 WHERE f.ID = hID;
  UPDATE structures s
    SET s.condition = GREATEST(0, CAST(s.condition AS SIGNED) - CEIL(maxCondition * decayRate / 100 * shortfall / hourly))
    WHERE s.ID = hID;

  SELECT s.condition FROM structures s WHERE s.ID = hID INTO struct_condition;
  IF struct_condition <= 0 THEN
    RETURN 3;
  END IF;
  RETURN 2;
END $$

DELIMITER ;

-- It asked for a column galaxy_account doesn't have, so every deposit failed. The
-- surcharge of a bank tip is the only one so far.
SET SQL_MODE='';

DROP PROCEDURE IF EXISTS `sp_GalaxyAccountDepositCredits`;

DELIMITER $$

CREATE PROCEDURE `sp_GalaxyAccountDepositCredits`(IN galaxy_id INT, deposit_account_type BIGINT, character_id BIGINT, credits BIGINT) SQL SECURITY INVOKER
BEGIN

  ##
  ## Declare Vars

	DECLARE error INT DEFAULT 0;

  ##
  ## Declare Handlers for Transactional Support

  DECLARE EXIT HANDLER FOR NOT FOUND
	BEGIN
		SET error = 1;
		ROLLBACK;
		SELECT error;
	END;

	DECLARE EXIT HANDLER FOR SQLEXCEPTION
	BEGIN
		SET error = 2;
		ROLLBACK;
		SELECT error;
	END;

	DECLARE EXIT HANDLER FOR SQLWARNING
	BEGIN
		SET error = 3;
		ROLLBACK;
		SELECT error;
	END;

  ##
  ## Stored Procedure
  ##
  ## Use: CALL sp_GalaxyAccountDepositCredits(galaxy_id, account_type, character_id, credits);
  ##
  ## Returns:
  ##
  ##  (0) successful
  ##  (1) NOT FOUND
  ##  (2) SQL Exception
  ##  (3) SQL Warning
  ##
  ## Galaxy Account Types Listing
  ##
  ## 01 - Character Creation
  ## 02 - Newbie Tutorial
  ## 03 - Customer Service
  ## 04 - Dynamic Mission System
  ## 05 - Player Mission System
  ## 06 - Bounty Mission System
  ## 07 - Cloning System
  ## 08 - Insurance System
  ## 09 - Galactic Travel Commission
  ## 10 - Galactic Shipping Commission
  ## 11 - Galactic Trade Commission
  ## 12 - Dispenser System
  ## 13 - Skill Training Union
  ## 14 - Rebellion
  ## 15 - Empire
  ## 16 - Jabba The Hutt
  ## 17 - POI System
  ## 18 - Corpse Expiration Tracking
  ## 19 - Testing
  ## 20 - Structure Maintenance
  ## 21 - Tip Surcharge
  ## 22 - Vendor Wages
  ## 23 - NPC Loot
  ## 24 - Junk Dealer
  ## 25 - Cantina Drink
  ## 26 - Beta Test Fund
  ## 27 - Group Split Error Account
  ## 28 - Standard Slot Machine Account
  ## 29 - Roulette Account
  ## 30 - Sabacc Account
  ## 31 - Vehicle Repair System
  ## 32 - Relic Dealer
  ## 33 - New Player Quests
  ## 34 - Contraband Scanning Fines
  ## 35 - Bank



  ##
  ## Deposit credits into the Galaxy Account

  START TRANSACTION;

  UPDATE swganh.galaxy_account a SET a.account_credits = a.account_credits + credits
    WHERE a.galaxy_id = galaxy_id AND a.account_type = deposit_account_type;

  ##
  ## Update server_logs db

  INSERT INTO swganh_logs.server_accounting VALUES (NULL, NOW(), character_id, deposit_account_type, credits);

  COMMIT;

  SELECT error;

END $$

DELIMITER ;

SET SQL_MODE=@OLD_SQL_MODE;
