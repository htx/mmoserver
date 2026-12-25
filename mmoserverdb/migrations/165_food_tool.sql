-- The food and chemical tool made general items too: instruments, camps, traps, camouflage kits (KNOWN_ISSUES #107).
--
-- Its kinds (craft_tool_typemask) had 4096. General items are for the generic tool and the weapon, droid and general item tool
-- (Publish 9 notes, 29 June 2004). What stays is food 4, chemicals 64, and the bio-engineers' 128 and 256.
UPDATE item_family_attribute_defaults d
  JOIN attributes a ON a.id = d.attribute_id AND a.name = 'craft_tool_typemask'
   SET d.attribute_value = '452'
 WHERE d.item_type_id = 14 AND d.attribute_value = '4548';

-- The tools in the world.
UPDATE item_attributes v
  JOIN attributes a ON a.id = v.attribute_id AND a.name = 'craft_tool_typemask'
  JOIN items i ON i.id = v.item_id AND i.item_type = 14
   SET v.`value` = '452'
 WHERE v.`value` = '4548';
