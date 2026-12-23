-- What an image designer's changes do to a character, corrected (KNOWN_ISSUES #81).
--
-- Run it together with the new ZoneServer; the zones read these tables when they
-- start. Neither needs the other. Safe to run twice.
USE swganh;

START TRANSACTION;

-- Ithorian females have other variables than the males for these, by the client's
-- customization data (customization_data.iff, asset_customization_manager.iff,
-- customization_id_manager.iff). The divider is a slider's highest value.
UPDATE id_attributes SET Atr1ID = 108, Atr1Name = '6CFF', divider = 11
  WHERE SpeciesCRC = 2809227999 AND CustomizationCRC = 732418627;   -- hair_style
UPDATE id_attributes SET Atr1ID = 106, Atr1Name = '6AFF', divider = 11
  WHERE SpeciesCRC = 2809227999 AND CustomizationCRC = 89015579;    -- eyebrows
UPDATE id_attributes SET Atr1ID = 50, Atr1Name = '32FF', Hair = 0
  WHERE SpeciesCRC = 2809227999 AND CustomizationCRC = 3224311140;  -- color_hair
UPDATE id_attributes SET Atr1ID = 29, Atr1Name = '1DFF'
  WHERE SpeciesCRC = 2809227999 AND CustomizationCRC = 2625798575;  -- color_eyebrows
UPDATE id_attributes SET divider = 255
  WHERE SpeciesCRC = 2809227999 AND CustomizationCRC = 534825168;   -- trunk_length

-- The colour of a zabrak's horns was saved as the one of the eyes: after the next
-- login the eyes had it, and not the horns.
UPDATE id_attributes SET Atr1Name = 'hair1'
  WHERE SpeciesCRC IN (12085182, 434813257) AND CustomizationCRC = 3649164051;

-- Freckles and a rodian's nose colour give 100 experience, not 300 (swganh wiki,
-- "Image Design Experience (Game Mechanics)", read 23 December 2026).
UPDATE id_attributes SET XP = 100 WHERE name IN ('freckles', 'color_nose');

-- The one holo-emote that was missing. crc: of the effect's file name.
INSERT INTO holoemote (crc, effect_id, name, hair_skill)
  SELECT 3749777611, id, 'bullhorns', 10 FROM clienteffects WHERE effect = 'clienteffect/holoemote_bullhorns.cef'
  ON DUPLICATE KEY UPDATE effect_id = VALUES(effect_id), name = VALUES(name), hair_skill = VALUES(hair_skill);

COMMIT;

-- The numbers of 11 of the 16 holo-emotes are too high for a signed INT: buying one
-- of those was not saved, and it was gone after the next login.
DROP PROCEDURE IF EXISTS sp_CharacterHoloEmoteCreate;
DELIMITER $$
CREATE PROCEDURE sp_CharacterHoloEmoteCreate(
  IN char_id BIGINT(20),
  IN new_emote_id INT(10) UNSIGNED,
  IN new_charges INT(10) UNSIGNED)
SQL SECURITY INVOKER
BEGIN
  DECLARE test INT(1);
  SELECT COUNT(*) FROM character_holoemotes WHERE character_id = char_id INTO test;
  IF (test > 0)
    THEN
      UPDATE character_holoemotes SET emote_id = new_emote_id, charges = new_charges WHERE character_id = char_id;
    ELSE
      INSERT INTO character_holoemotes VALUES (char_id, new_emote_id, new_charges);
  END IF;
END $$
DELIMITER ;
