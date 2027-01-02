-- Nine creatures of caves, dungeons and camps were made after wild ones that can be tamed, and kept "tamable" from them. There is no pet of their kind (pet_kinds,
-- docs/PETS.md): they can't be tamed, and shouldn't say so.
--
-- Safe to run twice.
USE swganh;

UPDATE non_persistent_npc_attributes v INNER JOIN attributes a ON (a.id = v.attribute_id AND a.name = 'tamable') LEFT JOIN pet_kinds k ON (k.kind = v.npc_id)
   SET v.value = '0' WHERE v.value + 0 > 0 AND k.kind IS NULL;
