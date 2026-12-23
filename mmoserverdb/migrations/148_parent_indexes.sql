-- What lies in a container is looked up by its parent: without these, every
-- inventory, bank, backpack and building cell loaded read the whole tables, longer
-- with every item in the galaxy (507,000 items: 66 ms a container, now 0.14 ms).
--
-- Only indexes, no data: it works with the old servers too. Safe to run twice.
ALTER TABLE swganh.items ADD INDEX IF NOT EXISTS idx_items_parent (parent_id);
ALTER TABLE swganh.resource_containers ADD INDEX IF NOT EXISTS idx_resource_containers_parent (parent_id);
ALTER TABLE swganh.containers ADD INDEX IF NOT EXISTS idx_containers_parent (parent_id);

-- The rest of what a building's cells hold, asked cell by cell at a zone's start.
ALTER TABLE swganh.terminals ADD INDEX IF NOT EXISTS idx_terminals_parent (parent_id);
ALTER TABLE swganh.ticket_collectors ADD INDEX IF NOT EXISTS idx_ticket_collectors_parent (parent_id);
ALTER TABLE swganh.persistent_npcs ADD INDEX IF NOT EXISTS idx_persistent_npcs_parent (parentId);
ALTER TABLE swganh.shuttles ADD INDEX IF NOT EXISTS idx_shuttles_parent (parentId);
