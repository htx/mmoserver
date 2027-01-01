-- The troops in the towns search no members of their own side any more (docs/SMUGGLER.md, "Searches"); until now only those from the fifth rank on were let
-- pass. Our own choice; a server that has changed the rank keeps its own. Needs migration 357. Safe to run twice; an older ZoneServer still searches who is on leave.
USE swganh;

UPDATE smuggler_settings SET value = 0, source = 'the rank from which their own aren''t searched, 0: all of them; our own choice' WHERE name = 'search_rank' AND value = 5;
