-- Power and harvesting (KNOWN_ISSUES #73 and #31).
--
-- The functions are the ones in swganh/functions; they are here for databases
-- that only get their migrations. Run it together with the new ZoneServer and
-- ChatServer: without sf_StructureDepositPower the zone refuses deposits.

-- Structures' attributes are looked up by the structure: without this, every
-- hourly charge and every deposit read and locked the rows of all structures.
ALTER TABLE swganh.structure_attributes ADD INDEX IF NOT EXISTS idx_structure_attribute (structure_id, attribute_id);

USE swganh;

SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='STRICT_TRANS_TABLES,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION';

-- New: a deposit is added to what the pool holds, not written over it.
DROP FUNCTION IF EXISTS `sf_StructureDepositPower`;

DELIMITER $$

CREATE FUNCTION `sf_StructureDepositPower`(sID BIGINT(20), amount INT(11)) RETURNS int(11) SQL SECURITY INVOKER
BEGIN

--
-- Adds to the power pool of a harvester or factory, whatever has been charged
-- since the zone last read it (sf_HarvesterUsePower, sf_FactoryUsePower).
--
-- Returns what is in the pool now; NULL if it has none, and nothing is added.
--

  DECLARE pool INTEGER DEFAULT NULL;

  -- a missing row leaves the variable as it was
  DECLARE CONTINUE HANDLER FOR NOT FOUND BEGIN END;

  SELECT CAST(sa.value AS SIGNED) INTO pool FROM structure_attributes sa
    WHERE sa.structure_id = sID AND sa.attribute_id = 384 LIMIT 1 FOR UPDATE;
  IF pool IS NULL THEN
    RETURN NULL;
  END IF;

  SET pool = pool + amount;
  UPDATE structure_attributes sa SET sa.value = CAST(pool AS CHAR(128))
    WHERE sa.structure_id = sID AND sa.attribute_id = 384;

  RETURN pool;

END $$

DELIMITER ;

-- Neither charge nor deposit overwrites the other; 1 only when it really stops.
DROP FUNCTION IF EXISTS `sf_HarvesterUsePower`;

DELIMITER $$

CREATE FUNCTION `sf_HarvesterUsePower`(hID BIGINT(20)) RETURNS int(11) SQL SECURITY INVOKER
BEGIN

--
-- One hour's power for a running harvester or generator (structure_type_data.power_used),
-- from its power pool. The ChatServer runs it every hour.
--
-- Returns 0 paid, or nothing to pay (it needs none, or is switched off),
-- 1 not enough left: it has been stopped just now,
-- 3 it has no power pool, or isn't known: stopped too.
--

  DECLARE pool INTEGER DEFAULT NULL;
  DECLARE hourly INTEGER DEFAULT NULL;
  DECLARE running INTEGER DEFAULT NULL;

  -- a missing row leaves the variable as it was
  DECLARE CONTINUE HANDLER FOR NOT FOUND BEGIN END;

--
-- Locked, and read before anything else: a player can deposit power at the
-- same moment (sf_StructureDepositPower), neither may overwrite the other.
--

  SELECT CAST(sa.value AS SIGNED) INTO pool FROM structure_attributes sa
    WHERE sa.structure_id = hID AND sa.attribute_id = 384 LIMIT 1 FOR UPDATE;

--
-- switched off since the ChatServer made its list
--

  SELECT x.active INTO running FROM harvesters x WHERE x.ID = hID FOR UPDATE;
  IF running = 0 THEN
    RETURN 0;
  END IF;

--
-- generators don't need power
--

  SELECT st.power_used INTO hourly FROM structures s INNER JOIN structure_type_data st ON (s.type = st.type)
    WHERE s.ID = hID;
  IF hourly <= 0 THEN
    RETURN 0;
  END IF;

  IF pool >= hourly THEN
    UPDATE structure_attributes sa SET sa.value = CAST(pool - hourly AS CHAR(128))
      WHERE sa.structure_id = hID AND sa.attribute_id = 384;
    RETURN 0;
  END IF;

  UPDATE harvesters x SET x.active = 0 WHERE x.ID = hID;

  IF pool IS NULL OR hourly IS NULL THEN
    RETURN 3;
  END IF;
  RETURN 1;

END $$

DELIMITER ;

-- The same for factories.
DROP FUNCTION IF EXISTS `sf_FactoryUsePower`;

DELIMITER $$

CREATE FUNCTION `sf_FactoryUsePower`(fID BIGINT(20)) RETURNS int(11) SQL SECURITY INVOKER
BEGIN

--
-- One hour's power for a running factory (structure_type_data.power_used),
-- from its power pool. The ChatServer runs it every hour.
--
-- Returns 0 paid, or nothing to pay (it needs none, or is switched off),
-- 1 not enough left: it has been stopped just now,
-- 3 it has no power pool, or isn't known: stopped too.
--

  DECLARE pool INTEGER DEFAULT NULL;
  DECLARE hourly INTEGER DEFAULT NULL;
  DECLARE running INTEGER DEFAULT NULL;

  -- a missing row leaves the variable as it was
  DECLARE CONTINUE HANDLER FOR NOT FOUND BEGIN END;

--
-- Locked, and read before anything else: a player can deposit power at the
-- same moment (sf_StructureDepositPower), neither may overwrite the other.
--

  SELECT CAST(sa.value AS SIGNED) INTO pool FROM structure_attributes sa
    WHERE sa.structure_id = fID AND sa.attribute_id = 384 LIMIT 1 FOR UPDATE;

--
-- switched off since the ChatServer made its list
--

  SELECT x.active INTO running FROM factories x WHERE x.ID = fID FOR UPDATE;
  IF running = 0 THEN
    RETURN 0;
  END IF;

--
-- generators don't need power
--

  SELECT st.power_used INTO hourly FROM structures s INNER JOIN structure_type_data st ON (s.type = st.type)
    WHERE s.ID = fID;
  IF hourly <= 0 THEN
    RETURN 0;
  END IF;

  IF pool >= hourly THEN
    UPDATE structure_attributes sa SET sa.value = CAST(pool - hourly AS CHAR(128))
      WHERE sa.structure_id = fID AND sa.attribute_id = 384;
    RETURN 0;
  END IF;

  UPDATE factories x SET x.active = 0 WHERE x.ID = fID;

  IF pool IS NULL OR hourly IS NULL THEN
    RETURN 3;
  END IF;
  RETURN 1;

END $$

DELIMITER ;

-- The extraction rate is per minute, and a hopper never holds more than its size.
DROP FUNCTION IF EXISTS `sf_HarvestResource`;

DELIMITER $$

CREATE FUNCTION `sf_HarvestResource`(hID BIGINT(20)) RETURNS int(11) SQL SECURITY INVOKER
BEGIN

--
-- One minute's harvest: harvesters.rate is units per minute (swganh wiki,
-- "Harvester Operation", oldid 54941: output per minute = extraction rate *
-- density). The ChatServer runs it every 60 seconds for what is running.
--
-- Returns 0 harvested, 1 the hopper is full, 2 the resource isn't available
-- any more, 3 there is no such resource, or no hopper. It stops for all but 0.
--

  DECLARE perMinute DOUBLE DEFAULT NULL;
  DECLARE resID BIGINT(20) DEFAULT NULL;
  DECLARE available INTEGER DEFAULT NULL;
  DECLARE capacity DOUBLE DEFAULT NULL;
  DECLARE held DOUBLE DEFAULT 0;
  DECLARE room DOUBLE DEFAULT 0;

  -- a missing row leaves the variable as it was
  DECLARE CONTINUE HANDLER FOR NOT FOUND BEGIN END;

--
-- get the extraction rate and the relevant resource ID
--

  SELECT h.rate, h.ResourceID INTO perMinute, resID FROM harvesters h WHERE h.ID = hID FOR UPDATE;

--
-- less than one unit of another resource is of no use to anybody, only whole
-- ones can be taken out
--

  DELETE FROM harvester_resources WHERE ID = hID AND quantity < 1.0 AND resourceID != resID;

--
-- what is in the hopper, locked: a player can take something out just now
--

  SELECT COALESCE(SUM(hr.quantity), 0) INTO held FROM harvester_resources hr WHERE hr.ID = hID FOR UPDATE;

--
-- check whether our resource is still available
--

  SELECT r.active INTO available FROM resources r WHERE r.id = resID;
  SELECT FLOOR(CAST(sa.value AS DECIMAL(20,4))) INTO capacity FROM structure_attributes sa
    WHERE sa.structure_id = hID AND sa.attribute_id = 381 LIMIT 1;

  IF perMinute IS NULL OR available IS NULL OR available = 0 OR capacity IS NULL THEN
    UPDATE harvesters h SET h.ResourceID = 0, h.active = 0 WHERE h.ID = hID;
    IF available = 0 THEN
      RETURN 2;
    END IF;
    RETURN 3;
  END IF;

--
-- no more than there is room for
--

  SET room = GREATEST(capacity - held, 0);

  INSERT INTO harvester_resources (ID, resourceID, quantity, `update`) VALUES (hID, resID, LEAST(perMinute, room), 0)
    ON DUPLICATE KEY UPDATE quantity = quantity + LEAST(perMinute, room);

--
-- turn the harvester off when that filled the hopper
--

  IF perMinute >= room THEN
    UPDATE harvesters h SET h.active = 0 WHERE h.ID = hID;
    RETURN 1;
  END IF;

  RETURN 0;

END $$

DELIMITER ;

-- Only what is in the hopper can be taken out. A resource without a row there was
-- given out in any amount, and two at the same moment both got it.
DROP FUNCTION IF EXISTS `sf_DiscardResource`;

DELIMITER $$

CREATE FUNCTION `sf_DiscardResource`(structure_id BIGINT(20), resource_id BIGINT(20), amount INT UNSIGNED) RETURNS int(11) SQL SECURITY INVOKER
BEGIN

--
-- Takes units of a resource out of a harvester's hopper, for a player or to
-- throw them away. What was asked for is only what the client says.
--
-- Returns 0 done, 1 there isn't as much of it, or none was asked for: nothing
-- has changed, and nobody may be given anything.
--

  DECLARE digging BIGINT(20) DEFAULT NULL;
  DECLARE held DOUBLE DEFAULT NULL;

  -- a missing row leaves the variable as it was
  DECLARE CONTINUE HANDLER FOR NOT FOUND BEGIN END;

--
-- Locked, in the order sf_HarvestResource does it: somebody else can take
-- something out at the same moment, and the harvest goes on.
--

  SELECT h.ResourceID INTO digging FROM harvesters h WHERE h.ID = structure_id FOR UPDATE;
  SELECT hr.quantity INTO held FROM harvester_resources hr
    WHERE hr.ID = structure_id AND hr.resourceID = resource_id FOR UPDATE;

  IF held IS NULL OR amount IS NULL OR amount < 1 OR held < amount THEN
    RETURN 1;
  END IF;

--
-- the resource it digs for keeps its place in the hopper
--

  IF held = amount AND NOT (digging <=> resource_id) THEN
    DELETE FROM harvester_resources WHERE ID = structure_id AND resourceID = resource_id;
  ELSE
    UPDATE harvester_resources SET quantity = quantity - amount WHERE ID = structure_id AND resourceID = resource_id;
  END IF;

  RETURN 0;

END $$

DELIMITER ;

SET SQL_MODE=@OLD_SQL_MODE;
