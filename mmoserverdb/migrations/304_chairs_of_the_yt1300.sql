-- The YT-1300's rooms have the two passengers' chairs behind the pilot already: they are in the client's own layout of the ship. Those that the
-- server put in the same places stood inside them.
USE swganh;
DELETE FROM ship_fixtures WHERE chassis = 'player_yt1300' AND kind = 7;
