-- Draft slots nothing could be put in: crafting checks that a resource is of
-- the class a slot asks for (migration 135), and these name none. Each is
-- corrected from the table itself; slots and amounts are otherwise unchanged.
--
-- Left as it is: slot 7167 (analysis_tool, 'chemical_compound'). No resource is
-- of that class, and nothing here says which one is meant.

-- Seven resource slots (type 4) ask for a component, by its template: they are
-- component slots (type 5), as every other slot with such a template.
-- creature_bantha, creature_durni, clothing_ith_jacket_field_13,
-- droid_binary_load_lifter, drink_deuterium_pyro, rifle_flame_thrower,
-- pistol_disrupter_dx2.
UPDATE swganh.draft_slots SET type = 5 WHERE type = 4 AND resource_name LIKE 'object/tangible/component/%';

-- The jacket's other slot (reinforcement, 45 metal) has the opposite mistake:
-- its two slots had each other's type.
UPDATE swganh.draft_slots SET type = 4 WHERE id = 3658 AND type = 5 AND resource_name = 'metal';

-- wpn_experimental_ioncannon: two slots without a class. The four smaller ion
-- cannons and the other experimental weapons all ask for these two there, and
-- have the same casing and core.
UPDATE swganh.draft_slots SET resource_name = 'gas_inert' WHERE id = 7435 AND component_name = 'blaster_cooling_mechanism' AND resource_name = '';
UPDATE swganh.draft_slots SET resource_name = 'ore_carbonate' WHERE id = 7436 AND component_name = 'energy_shielding' AND resource_name = '';
