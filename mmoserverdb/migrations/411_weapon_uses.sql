-- sf_WeaponLastingUsed (the uses of a weapon's poison, disease or fire, #165) locks the weapon's own lines only. It locked the names of its attributes
-- with them, which all weapons share: two zones that saved at the same time could stop each other ("Deadlock found", error 1213), and one of them had to
-- try again later. The function is the one in swganh/functions; it is here for databases that only get their migrations.
--
-- Safe to run twice.
USE swganh;

DROP FUNCTION IF EXISTS `sf_WeaponLastingUsed`;

DELIMITER $$

/*!50003 SET @TEMP_SQL_MODE=@@SQL_MODE, SQL_MODE='STRICT_TRANS_TABLES,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ $$
CREATE FUNCTION `sf_WeaponLastingUsed`(thing BIGINT(20) UNSIGNED, place INT(11), used INT(11) UNSIGNED) RETURNS int(11) SQL SECURITY INVOKER
BEGIN

--
-- Takes uses off the poison, disease or fire of a weapon (KNOWN_ISSUES #165), the `place`th of
-- three. The zone counts them and tells from time to time how many there were since. Taken off
-- what is here, never set to a number: so no order in which this and other things arrive gives
-- one back. With none left its six attributes go.
--
-- The weapon's own lines are locked before anything is read, and nothing else is. The names of
-- attributes are everybody's: locked as well, as they were in one query with the lines, they let two
-- weapons whose lines stand in a different order wait for each other.
--
-- Returns what is left; 0 also when the weapon is gone or has none.
--

  DECLARE locked BIGINT(20) UNSIGNED DEFAULT NULL;
  DECLARE line BIGINT(20) UNSIGNED DEFAULT NULL;
  DECLARE uses_left BIGINT(20) DEFAULT 0;

  -- a missing row leaves the variables as they were
  DECLARE CONTINUE HANDLER FOR NOT FOUND BEGIN END;

  SELECT MAX(v.id) INTO locked FROM item_attributes v WHERE v.item_id = thing FOR UPDATE;
  SELECT v.id, CAST(v.value AS SIGNED) INTO line, uses_left FROM item_attributes v
    INNER JOIN attributes a ON (a.id = v.attribute_id)
    WHERE v.item_id = thing AND a.name = CONCAT('cat_wpn_dot_0', place, '.wpn_dot_uses') LIMIT 1;
  IF line IS NULL THEN
    RETURN 0;
  END IF;

  SET uses_left = GREATEST(uses_left - CAST(used AS SIGNED), 0);
  IF uses_left > 0 THEN
    UPDATE item_attributes v SET v.value = uses_left WHERE v.id = line;
  ELSE
    DELETE v FROM item_attributes v INNER JOIN attributes a ON (a.id = v.attribute_id)
      WHERE v.item_id = thing AND a.name LIKE CONCAT('cat\\_wpn\\_dot\\_0', place, '.%');
  END IF;

  RETURN uses_left;

END $$
/*!50003 SET SESSION SQL_MODE=@TEMP_SQL_MODE */  $$

DELIMITER ;
