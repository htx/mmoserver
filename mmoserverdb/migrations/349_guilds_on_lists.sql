-- "guild:ABC" on the Entry and Ban lists of a structure lets a whole guild in or keeps it out (docs/GUILDS.md; update notes of 29 March 2005). The lists hold a
-- guild's id where they have a character's otherwise; those are above 8,000,000,000, so they can't be mixed up. The three functions are as before for characters.
--
-- Needs migration 348. Run it together with the new ZoneServer: an older one doesn't show such entries in the lists. Safe to run twice.
USE swganh;

DROP FUNCTION IF EXISTS sf_AddPermissionList;
DROP FUNCTION IF EXISTS sf_RemovePermissionList;
DROP FUNCTION IF EXISTS sf_CheckPermissionList;
DROP FUNCTION IF EXISTS sf_PermissionId;

DELIMITER $$

-- Whom a name on a list means, NULL: nobody.
CREATE FUNCTION sf_PermissionId(typed CHAR(255), listname CHAR(255)) RETURNS BIGINT(20) READS SQL DATA SQL SECURITY INVOKER
BEGIN
  IF LOWER(typed) LIKE 'guild:%' THEN
    RETURN IF(LOWER(listname) IN ('entry', 'ban'), (SELECT g.id FROM guilds g WHERE g.abbreviation = SUBSTRING(typed, 7) LIMIT 1), NULL);
  END IF;
  RETURN (SELECT c.id FROM characters c WHERE STRCMP(LOWER(c.firstname), LOWER(typed)) = 0 LIMIT 1);
END $$

-- 0 done, 1 nobody of that name, 2 on it already, 3 the list is full, 4 the owner can't be banned
CREATE FUNCTION sf_AddPermissionList(structure_id BIGINT(20), name CHAR(255), listname CHAR(255)) RETURNS INT(11) SQL SECURITY INVOKER
BEGIN
  DECLARE nameId BIGINT(20) DEFAULT sf_PermissionId(name, listname);
  IF nameId IS NULL THEN RETURN 1; END IF;
  IF EXISTS (SELECT 1 FROM structure_admin_data a WHERE a.StructureID = structure_id AND a.PlayerID = nameId AND a.AdminType = listname) THEN RETURN 2; END IF;
  IF (SELECT COUNT(*) FROM structure_admin_data a WHERE a.StructureID = structure_id) > 36 THEN RETURN 3; END IF;
  IF LOWER(listname) = 'ban' AND EXISTS (SELECT 1 FROM structures s WHERE s.ID = structure_id AND s.owner = nameId) THEN RETURN 4; END IF;
  INSERT INTO structure_admin_data (StructureID, PlayerID, AdminType) VALUES (structure_id, nameId, listname);
  RETURN 0;
END $$

-- 0 done, 1 nobody of that name, 2 not on it, 3 the owner stays on it
CREATE FUNCTION sf_RemovePermissionList(structure_id BIGINT(20), name CHAR(255), listname CHAR(255)) RETURNS INT(11) SQL SECURITY INVOKER
BEGIN
  DECLARE nameId BIGINT(20) DEFAULT sf_PermissionId(name, listname);
  IF nameId IS NULL THEN RETURN 1; END IF;
  IF NOT EXISTS (SELECT 1 FROM structure_admin_data a WHERE a.StructureID = structure_id AND a.PlayerID = nameId AND a.AdminType = listname) THEN RETURN 2; END IF;
  IF EXISTS (SELECT 1 FROM structures s WHERE s.ID = structure_id AND s.owner = nameId) THEN RETURN 3; END IF;
  DELETE FROM structure_admin_data WHERE PlayerID = nameId AND AdminType = listname AND StructureID = structure_id;
  RETURN 0;
END $$

-- Whether a character is on a list, by name or with their guild: 0 yes, 1 nobody of that name, 2 no, 3 yes and the owner. Admins count as on the entry and hopper lists.
CREATE FUNCTION sf_CheckPermissionList(structure_id BIGINT(20), name CHAR(255), listname CHAR(255)) RETURNS INT(11) SQL SECURITY INVOKER
BEGIN
  DECLARE nameId BIGINT(20) DEFAULT (SELECT c.id FROM characters c WHERE STRCMP(LOWER(c.firstname), LOWER(name)) = 0 LIMIT 1);
  DECLARE guildId INT(10) UNSIGNED DEFAULT NULL;
  IF nameId IS NULL THEN RETURN 1; END IF;
  IF LOWER(listname) IN ('entry', 'ban') THEN
    SET guildId = (SELECT m.guild_id FROM guild_members m WHERE m.character_id = nameId);
  END IF;
  IF NOT EXISTS (SELECT 1 FROM structure_admin_data a WHERE a.StructureID = structure_id AND (a.PlayerID = nameId OR a.PlayerID = guildId)
      AND (a.AdminType = listname OR (LOWER(listname) IN ('entry', 'hopper') AND a.AdminType = 'ADMIN'))) THEN
    RETURN 2;
  END IF;
  IF EXISTS (SELECT 1 FROM structures s WHERE s.ID = structure_id AND s.owner = nameId) THEN RETURN 3; END IF;
  RETURN 0;
END $$

DELIMITER ;
