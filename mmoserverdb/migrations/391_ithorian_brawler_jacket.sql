-- Male Ithorian brawlers started with a jacket that doesn't exist: the client's own list (creation/profession_defaults_combat_brawler.iff)
-- gives them ith_jacket_s16, but its data end with s15. It had no name, no picture and nothing to wear. The other species' brawlers have
-- the Cold Weather Jacket there; the Ithorian Warm Jacket (ith_jacket_s12) is the nearest to it, our own choice.
-- Those who have the broken one get the new one in its place.
--
-- Safe to run twice.
USE swganh;

SET @broken = (SELECT id FROM item_types WHERE object_string = 'object/tangible/wearables/ithorian/shared_ith_jacket_s16.iff');
SET @warm = (SELECT id FROM item_types WHERE object_string = 'object/tangible/wearables/ithorian/shared_ith_jacket_s12.iff');

UPDATE starting_items SET type_id = @warm WHERE family_id = 7 AND type_id = @broken AND @warm IS NOT NULL;

-- "Variation Of" in what is told about it
UPDATE item_attributes a JOIN items i ON i.id = a.item_id
SET a.value = '@wearables_name:ith_jacket_s12'
WHERE i.item_family = 7 AND i.item_type = @broken AND a.value = '@wearables_name:ith_jacket_s16' AND @warm IS NOT NULL;

UPDATE items SET item_type = @warm WHERE item_family = 7 AND item_type = @broken AND @warm IS NOT NULL;

-- and the item giver doesn't offer it any more
UPDATE frog_items SET active = 0 WHERE family = 7 AND itemtype = @broken;
