-- One more character for whoever has a Jedi (docs/JEDI.md): how many an account may have. The login, the connection and the creation all ask the same
-- function; sp_ReturnUserAccount, sp_AccountForLogin and sp_CharacterCreate do since the update that comes with this.
--
-- Safe to run twice.
USE swganh;

DROP FUNCTION IF EXISTS `sf_CharactersAllowed`;

DELIMITER $$

CREATE FUNCTION `sf_CharactersAllowed`(account INT UNSIGNED) RETURNS int(11) READS SQL DATA SQL SECURITY INVOKER
BEGIN

--
-- How many characters this account may have: its own number (account_characters_allowed), and one more as long as one of them is a Jedi, a padawan at least
-- ("the second slot is tied to your slot with the Jedi character": players' guide, January 2005). However many are Jedi, it is one. 0: as many as he likes.
--

  DECLARE allowed INT DEFAULT NULL;

  SELECT a.account_characters_allowed INTO allowed FROM account a WHERE a.account_id = account;
  IF allowed IS NULL THEN
    RETURN 1;
  END IF;
  IF allowed > 0 AND EXISTS (SELECT 1 FROM characters c INNER JOIN character_skills s ON (s.character_id = c.id) INNER JOIN skills k ON (k.skill_id = s.skill_id AND k.skill_name = 'force_title_jedi_rank_02')
                              WHERE c.account_id = account AND c.archived = 0) THEN
    SET allowed = allowed + 1;
  END IF;

  RETURN allowed;

END $$

DELIMITER ;
