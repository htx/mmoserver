-- The resource classes as the client has them (datatables/resource/
-- resource_tree.iff): crafting now checks that a resource is of the class a
-- slot asks for, and the client only offers those that are. Three classes
-- were spelled another way, two stood in another place of the tree, and some
-- slots asked for a class there isn't.

UPDATE swganh.resource_categories SET typename = 'gemstone_armophous' WHERE typename = 'gemstone_amorphous';
UPDATE swganh.resource_categories SET typename = 'creature_resources' WHERE typename = 'creature_resource';
UPDATE swganh.resource_categories SET typename = 'meat_reptillian' WHERE typename = 'meat_reptilian';

-- Fruit is of the seeds, inert gas of the gases.
UPDATE swganh.resource_categories c JOIN swganh.resource_categories p ON p.typename = 'seeds' SET c.parent_id = p.id WHERE c.typename = 'fruit';
UPDATE swganh.resource_categories c JOIN swganh.resource_categories p ON p.typename = 'gas' SET c.parent_id = p.id WHERE c.typename = 'gas_inert';

UPDATE swganh.draft_slots SET resource_name = 'meat_insect' WHERE resource_name = 'insect_meat';
UPDATE swganh.draft_slots SET resource_name = 'hide_scaley' WHERE resource_name = 'scaley';
UPDATE swganh.draft_slots SET resource_name = 'fuel_petrochem_liquid' WHERE resource_name = 'petrochem_fuel_liquid';
UPDATE swganh.draft_slots SET resource_name = 'flora_resources' WHERE resource_name = 'flora';
UPDATE swganh.draft_slots SET resource_name = 'metal_ferrous' WHERE resource_name = 'ferrous_metal';
