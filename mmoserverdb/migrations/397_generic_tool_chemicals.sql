-- The generic crafting tool makes medicine, too: a novice medic has no other, and his first stimpack "requires: Generic Crafting Tool" (swganh wiki, "Small Stimpack - A
-- (Schematic)"; "Crafting tool": "if the item to be crafted has a complexity of 15 or less"). Its kinds (craft_tool_typemask) had no 64, chemicals (KNOWN_ISSUES #338).
--
-- Safe to run twice; without it medics need the food and chemical tool for the helper droid's fifth task.
USE swganh;

UPDATE item_family_attribute_defaults d
  INNER JOIN attributes a ON (a.id = d.attribute_id AND a.name = 'craft_tool_typemask')
   SET d.attribute_value = CAST(CAST(d.attribute_value AS UNSIGNED) | 64 AS CHAR)
 WHERE d.family_id = 3 AND d.item_type_id = 12;

-- The tools in the world.
UPDATE item_attributes v
  INNER JOIN attributes a ON (a.id = v.attribute_id AND a.name = 'craft_tool_typemask')
  INNER JOIN items i ON (i.id = v.item_id AND i.item_type = 12)
   SET v.value = CAST(CAST(v.value AS UNSIGNED) | 64 AS CHAR)
 WHERE v.value REGEXP '^[0-9]+$';
