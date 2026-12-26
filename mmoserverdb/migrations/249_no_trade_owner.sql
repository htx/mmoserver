-- What can't be given away (no_trade, migration 246) may lie in bags and houses, where only its owner
-- can take it: his character id is kept with the thing from the first time he moves it.
--
-- Safe to run twice. Without it the zone forgets at its next start whose such a thing is.
USE swganh;

INSERT IGNORE INTO attributes (name, internal, attribute_internal_description) VALUES
  ('no_trade_owner', 1, 'Whose it is (character id), for what can''t be given away: set when he moves it first');

UPDATE attributes SET attribute_internal_description = 'It can''t be given away: not traded or sold, and nobody else takes it out of a bag or a house'
 WHERE name = 'no_trade';
