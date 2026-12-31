-- The icons of what the Force gives for a while go by the names in the client's datatables/modifiers/modifiers.iff ("jedi.force_armor.1"):
-- with any other the modifier window shows an empty square without a name.
-- Safe to run twice.
USE swganh;

UPDATE force_powers SET icon = CONCAT('jedi.', SUBSTRING(icon, 6)) WHERE icon LIKE 'jedi\_%';
UPDATE force_powers SET icon = CONCAT(LEFT(icon, CHAR_LENGTH(icon) - 2), '.', RIGHT(icon, 1)) WHERE icon REGEXP '^jedi[.].*_[0-9]$';
