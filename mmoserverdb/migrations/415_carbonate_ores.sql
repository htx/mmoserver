-- Containers of carbonate ores had no name in the inventory: the client's table of names (kb/kb_resources_n) spells their kind "carbinate" (KNOWN_ISSUES #358).
-- Safe to run twice.
USE swganh;

UPDATE resource_template SET namefile_name = 'carbinate' WHERE namefile_name = 'carbonate';
