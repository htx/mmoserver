-- The luxury yacht's booster burned without using any energy, so it never went out (docs/SPACE.md, "Boosters"). It takes 12 a second now, as the basic boosters do: about eight seconds' worth.
-- Reconstructed: what it takes wasn't to be seen where its other values were measured.
--
-- Needs migration 305. Safe to run twice.
USE swganh;

UPDATE ship_kit_parts SET consumption = 12 WHERE kit = 'sorosuub_space_yacht' AND slot = 7 AND consumption = 0;
-- those there are: their parts can't be changed, so it is always the one they came with
UPDATE ship_parts p INNER JOIN ships s ON (s.id = p.ship_id) SET p.consumption = 12 WHERE s.kit = 'sorosuub_space_yacht' AND p.slot = 7 AND p.consumption = 0;
