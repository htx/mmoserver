-- Camps heal, end by themselves and bring experience (docs/SCOUT.md, KNOWN_ISSUES #174).
--
-- Without this a camp stands until its owner takes it down and does nothing else, as before. Safe to run twice; numbers that
-- were changed stay.
USE swganh;

-- "Wiki" is the swganh wiki with the posts it quotes: Camping (Skill Modifier), oldid 71618, Camp Experience, 60669, Camp
-- Healing Rates, 60713, Camp General Information, 60923. How well each camp heals is in data/script/medicine/rules.cs (Camps).
INSERT IGNORE INTO scout_settings (name, value, source) VALUES
  ('camp_seconds', 3300, 'a camp is abandoned after 55 minutes; wiki'),
  ('camp_away', 120, 'seconds its owner may be away, but not for longer than he was there; "usually takes about 2 minutes", posts on the wiki'),
  ('camp_stays', 120, 'seconds an abandoned camp still stands: "within 2 minutes"; wiki'),
  ('camp_tick', 2, 'seconds between two counts of visitors and healing; wiki'),
  ('camp_visitor', 1, 'wilderness survival experience for each visitor at each count, the owner is one; wiki, post of 15 September 2004'),
  ('camp_healed', 1, 'experience for each point of damage or wounds healed in it, by whatever; wiki'),
  ('camp_least', 60, 'seconds it has to stand to bring any experience; wiki, post of 15 September 2004'),
  ('camp_basic_rating', 0.65, 'the rating of the simplest camp, for camp_faster; wiki'),
  ('camp_faster', 1, '"bigger camps now grant xp slightly faster" (notes of 13 August 2003): with a rating of 1 by 35 percent; how much is reconstructed'),
  ('camp_wounds', 10, 'wounds healed of each of the nine, every camp_wound_seconds; wiki'),
  ('camp_wound_seconds', 300, 'of each visitor''s time in the camp, the first ones after it; wiki');

CREATE TABLE IF NOT EXISTS camp_types (
  item_type INT(11) UNSIGNED NOT NULL COMMENT 'the kit: item_types.id',
  camping INT(11) NOT NULL COMMENT 'the camping skill mod needed to set it up',
  max_experience DOUBLE NOT NULL COMMENT 'the most it can bring',
  source VARCHAR(255) NOT NULL,
  PRIMARY KEY (item_type)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;

-- "A player can use a camp that is one skill block level higher than their current camping level": the camping of the box below
-- the one that teaches the kit.
INSERT IGNORE INTO camp_types (item_type, camping, max_experience, source)
  SELECT t.id, c.camping, c.experience, 'wiki; camping: one box below the schematic''s' FROM item_types t INNER JOIN (
      SELECT 'camp_basic' AS name, 5 AS camping, 360 AS experience
      UNION ALL SELECT 'camp_multi', 10, 640
      UNION ALL SELECT 'camp_improved', 30, 800
      UNION ALL SELECT 'camp_quality', 50, 1000
      UNION ALL SELECT 'camp_elite', 65, 1100
      UNION ALL SELECT 'camp_luxury', 85, 1250) c ON (t.object_string = CONCAT('object/tangible/scout/camp/shared_', c.name, '.iff'));

-- "The regular field base also comes with a Food/Chem crafting station", "the high tech field base comes with a general items
-- and medical/food crafting station" (Camping 15 (Source)); the wiki, Camp Special Features, oldid 60673: public ones, the
-- second one general and weapon. The client has none among these camps' own pieces. Where they stand is reconstructed: free
-- places under the field base's roof, and beside the bigger one's kitchen and tools.
INSERT INTO structure_item_template (structure_id, cell, item_type, relX, relY, relZ, dirX, dirY, dirZ, dirW, tan_type)
  SELECT s.structure_id, 0, t.id, s.x, 0, s.z, 0, 0, 0, 1, 7 FROM (
      SELECT 5 AS structure_id, 'shared_public_food_station' AS model, 1.0 AS x, 0.5 AS z
      UNION ALL SELECT 6, 'shared_public_food_station', 5.0, -5.2
      UNION ALL SELECT 6, 'shared_public_weapon_station', 0.0, 17.8) s
    INNER JOIN item_types t ON (t.object_string = CONCAT('object/tangible/crafting/station/', s.model, '.iff'))
    WHERE NOT EXISTS (SELECT 1 FROM structure_item_template o WHERE o.structure_id = s.structure_id AND o.item_type = t.id AND o.tan_type = 7);

-- The zone gave the camps' pieces out by the line of structure_deed_data and not by the structure: the field base's kit set up what
-- is listed for structure 2, and so on. The spots a tester chose for its fire (migration 118) were therefore the field base's,
-- structure 5; the multiperson camp, 2, gets migration 116's back. Lines that somebody has moved since stay as they are.
UPDATE structure_item_template f INNER JOIN structure_item_template m ON (m.structure_id = 2 AND m.item_type = f.item_type AND m.tan_type = f.tan_type)
  SET f.relX = m.relX, f.relZ = m.relZ, f.dirY = m.dirY, f.dirW = m.dirW
  WHERE f.structure_id = 5 AND ((f.tan_type = 7 AND f.item_type = 369 AND f.relX BETWEEN -3.21 AND -3.19 AND m.relX BETWEEN 2.99 AND 3.01)
    OR (f.tan_type = 4 AND f.relX BETWEEN -3.21 AND -3.19 AND m.relX BETWEEN 5.39 AND 5.41));
UPDATE structure_item_template SET relX = 0.3, relZ = 0.4
  WHERE structure_id = 2 AND tan_type = 7 AND item_type = 369 AND relX BETWEEN 2.99 AND 3.01;
UPDATE structure_item_template SET relX = -1.4, relZ = 2.4, dirY = 0.939, dirW = 0.345
  WHERE structure_id = 2 AND tan_type = 4 AND relX BETWEEN 5.39 AND 5.41;
