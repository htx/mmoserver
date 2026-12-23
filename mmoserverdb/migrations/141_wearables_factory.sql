-- What the wearables factory makes: armour and clothing (KNOWN_ISSUES #5h).
--
-- Its kinds had 16, vehicles, where clothing's 8 belongs, so no factory was for
-- clothing; the clothing tool's kinds (item type 11, craft_tool_typemask) have
-- 2, 8, 16384 and 32768. Vehicles are the equipment factory's.
UPDATE swganh.structure_type_data SET schematicMask = 49162 WHERE type = 37 AND schematicMask = 49170;
