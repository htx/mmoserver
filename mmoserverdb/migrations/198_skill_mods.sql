-- Skill mods on things that are worn and held (KNOWN_ISSUES #166; docs/LOOT.md, "Skill mods"): which there are, how high by the loot
-- level, how many by the quality, and those that some things always have.
--
-- Needs migration 197; without this one the ZoneServer drops things without skill mods, as before. It only adds columns, tables and
-- rows; an older ZoneServer doesn't look at them. Safe to run twice.
USE swganh;

-- Four of the client's names (stat_n) that no skill gives. The ZoneServer counts through the numbers, so they follow without a gap.
INSERT INTO skillmods (skillmod_id, skillmod_name)
  SELECT m.last + n.nth, n.name FROM (SELECT MAX(skillmod_id) AS last FROM skillmods) m
    CROSS JOIN (SELECT 1 AS nth, 'resistance_bleeding' AS name UNION ALL SELECT 2, 'resistance_poison' UNION ALL SELECT 3, 'resistance_disease' UNION ALL SELECT 4, 'resistance_fire') n
  WHERE NOT EXISTS (SELECT 1 FROM skillmods s WHERE s.skillmod_name LIKE 'resistance\_%');

-- What looted things can get. The original had useless and negative ones too; here only those that do something. All of
-- them are in the list of mods in "The Ultimate Guide to Clothing/Armor Attachments" (2004 and 2005, swganh wiki, Using Skill Attachments).
CREATE TABLE IF NOT EXISTS loot_mods (
  skillmod_name VARCHAR(64) NOT NULL COMMENT 'as in skillmods; it needs an attribute cat_skill_mod_bonus.@stat_n:<name>, too',
  weight INT(11) UNSIGNED NOT NULL DEFAULT 1 COMMENT 'how often; 0: never. All alike: our own choice',
  used_for VARCHAR(255) NOT NULL DEFAULT '',
  PRIMARY KEY (skillmod_name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;

INSERT IGNORE INTO loot_mods (skillmod_name, weight, used_for) VALUES
  -- crafting: the assembly
  ('weapon_assembly', 1, 'crafting: the assembly'),
  ('armor_assembly', 1, 'crafting: the assembly'),
  ('clothing_assembly', 1, 'crafting: the assembly'),
  ('food_assembly', 1, 'crafting: the assembly'),
  ('medicine_assembly', 1, 'crafting: the assembly'),
  ('combat_medicine_assembly', 1, 'crafting: the assembly'),
  ('droid_assembly', 1, 'crafting: the assembly'),
  ('structure_assembly', 1, 'crafting: the assembly'),
  ('general_assembly', 1, 'crafting: the assembly'),
  ('instrument_assembly', 1, 'crafting: the assembly'),
  -- crafting: experimenting and its points
  ('weapon_experimentation', 1, 'crafting: experimenting and its points'),
  ('armor_experimentation', 1, 'crafting: experimenting and its points'),
  ('food_experimentation', 1, 'crafting: experimenting and its points'),
  ('medicine_experimentation', 1, 'crafting: experimenting and its points'),
  ('combat_medicine_experimentation', 1, 'crafting: experimenting and its points'),
  ('droid_experimentation', 1, 'crafting: experimenting and its points'),
  ('structure_experimentation', 1, 'crafting: experimenting and its points'),
  ('general_experimentation', 1, 'crafting: experimenting and its points'),
  -- surveying: how far a tool reaches, and sampling
  ('surveying', 1, 'surveying: how far a tool reaches, and sampling'),
  -- how much stimpacks and first aid heal
  ('healing_injury_treatment', 1, 'how much stimpacks and first aid heal'),
  -- how much wound packs and cures heal
  ('healing_wound_treatment', 1, 'how much wound packs and cures heal'),
  -- how long a healer waits
  ('healing_injury_speed', 1, 'how long a healer waits'),
  ('healing_wound_speed', 1, 'how long a healer waits'),
  ('healing_range_speed', 1, 'how long a healer waits'),
  -- how far medicine is thrown
  ('healing_range', 1, 'how far medicine is thrown'),
  -- how much thrown medicine and Heal Mind heal
  ('combat_medic_effectiveness', 1, 'how much thrown medicine and Heal Mind heal'),
  -- finding something when foraging
  ('foraging', 1, 'finding something when foraging'),
  ('medical_foraging', 1, 'finding something when foraging'),
  -- walking uphill
  ('slope_move', 1, 'walking uphill'),
  -- the same for everybody in the group of a leader who has it
  ('group_slope_move', 1, 'the same for everybody in the group of a leader who has it'),
  -- wounds the audience loses
  ('healing_dance_wound', 1, 'wounds the audience loses'),
  ('healing_music_wound', 1, 'wounds the audience loses'),
  -- battle fatigue the audience loses
  ('healing_dance_shock', 1, 'battle fatigue the audience loses'),
  ('healing_music_shock', 1, 'battle fatigue the audience loses'),
  -- the most an entertainer's buff gives
  ('healing_dance_mind', 1, 'the most an entertainer''s buff gives'),
  ('healing_music_mind', 1, 'the most an entertainer''s buff gives'),
  -- attacks that miss him
  ('melee_defense', 1, 'attacks that miss him'),
  ('ranged_defense', 1, 'attacks that miss him'),
  -- attacks that do nothing or half, with the weapons it is for
  ('dodge', 1, 'attacks that do nothing or half, with the weapons it is for'),
  ('block', 1, 'attacks that do nothing or half, with the weapons it is for'),
  ('counterattack', 1, 'attacks that do nothing or half, with the weapons it is for'),
  -- states that don't take hold
  ('dizzy_defense', 1, 'states that don''t take hold'),
  ('blind_defense', 1, 'states that don''t take hold'),
  ('stun_defense', 1, 'states that don''t take hold'),
  ('knockdown_defense', 1, 'states that don''t take hold'),
  ('intimidate_defense', 1, 'states that don''t take hold'),
  ('posture_change_up_defense', 1, 'states that don''t take hold'),
  ('posture_change_down_defense', 1, 'states that don''t take hold'),
  -- poison, disease, fire and bleeding that don't take hold
  ('resistance_poison', 1, 'poison, disease, fire and bleeding that don''t take hold'),
  ('resistance_disease', 1, 'poison, disease, fire and bleeding that don''t take hold'),
  ('resistance_fire', 1, 'poison, disease, fire and bleeding that don''t take hold'),
  ('resistance_bleeding', 1, 'poison, disease, fire and bleeding that don''t take hold'),
  -- accuracy with the weapon
  ('unarmed_accuracy', 1, 'accuracy with the weapon'),
  ('onehandmelee_accuracy', 1, 'accuracy with the weapon'),
  ('twohandmelee_accuracy', 1, 'accuracy with the weapon'),
  ('polearm_accuracy', 1, 'accuracy with the weapon'),
  ('pistol_accuracy', 1, 'accuracy with the weapon'),
  ('carbine_accuracy', 1, 'accuracy with the weapon'),
  ('rifle_accuracy', 1, 'accuracy with the weapon'),
  ('thrown_accuracy', 1, 'accuracy with the weapon'),
  -- seconds between two attacks with the weapon
  ('unarmed_speed', 1, 'seconds between two attacks with the weapon'),
  ('onehandmelee_speed', 1, 'seconds between two attacks with the weapon'),
  ('twohandmelee_speed', 1, 'seconds between two attacks with the weapon'),
  ('polearm_speed', 1, 'seconds between two attacks with the weapon'),
  ('pistol_speed', 1, 'seconds between two attacks with the weapon'),
  ('carbine_speed', 1, 'seconds between two attacks with the weapon'),
  ('rifle_speed', 1, 'seconds between two attacks with the weapon'),
  -- accuracy while running
  ('pistol_hit_while_moving', 1, 'accuracy while running'),
  ('carbine_hit_while_moving', 1, 'accuracy while running'),
  ('rifle_hit_while_moving', 1, 'accuracy while running'),
  -- accuracy while standing still
  ('pistol_accuracy_while_standing', 1, 'accuracy while standing still'),
  -- accuracy after Aim
  ('aim', 1, 'accuracy after Aim'),
  ('pistol_aim', 1, 'accuracy after Aim'),
  ('carbine_aim', 1, 'accuracy after Aim'),
  ('rifle_aim', 1, 'accuracy after Aim'),
  -- damage with bare hands and vibroknucklers
  ('unarmed_damage', 1, 'damage with bare hands and vibroknucklers'),
  -- chance of Take Cover
  ('take_cover', 1, 'chance of Take Cover'),
  -- strength of Berserk
  ('berserk', 1, 'strength of Berserk'),
  -- chance of Warcry
  ('warcry', 1, 'chance of Warcry'),
  -- chance of Intimidate
  ('intimidate', 1, 'chance of Intimidate');

-- Their lines in the examine window: the client's heading (obj_attr_n:cat_skill_mod_bonus) and its name of the mod.
INSERT INTO attributes (name, internal, attribute_internal_description)
  SELECT CONCAT('cat_skill_mod_bonus.@stat_n:', m.skillmod_name), 0, 'a skill mod while it is worn or held' FROM loot_mods m
  WHERE NOT EXISTS (SELECT 1 FROM attributes a WHERE a.name = CONCAT('cat_skill_mod_bonus.@stat_n:', m.skillmod_name))
  ORDER BY m.skillmod_name;

-- The usual highest value by loot level; between two rows it rises evenly.
CREATE TABLE IF NOT EXISTS loot_mod_values (
  level INT(11) UNSIGNED NOT NULL,
  highest DOUBLE NOT NULL,
  source VARCHAR(255) NOT NULL,
  PRIMARY KEY (level)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;

INSERT IGNORE INTO loot_mod_values (level, highest, source) VALUES
  (5,    2, '1 and 2 from the weakest: Loot List, February 2004; reconstructed between the sightings, as all of these'),
  (10,   3, 'reconstructed'),
  (20,   5, 'Aa''kuans up to 5 or 6: Loot List, February 2004'),
  (30,   7, 'stormtroopers and a Rebel general at 25 to 28, 4 to 9: chat logs on the swganh wiki'),
  (40,   8, 'Erran Sif up to 8, March 2005; Tusken captain 8: swganh wiki'),
  (50,  10, 'marauders and corsair captains up to 10: March 2005'),
  (75,  11, 'reconstructed; rangers 9 and once 14'),
  (85,  12, 'Nightsister sentinels and stalkers about 12: Nightsister Hunting, January 2005'),
  (107, 15, 'spell weavers about 15: the same'),
  (131, 18, 'protectors about 18: the same'),
  (180, 25, 'a Rebel commodore 25: swganh wiki; no mod is higher');

INSERT IGNORE INTO loot_settings (name, value, source) VALUES
  ('mods_most', 25, 'the most that everything worn and held gives of one mod: guide to attachments, 22 August 2004, for clothes and armor; weapons counted in: our own choice'),
  ('mods_lucky_share', 5, 'percent: how often the highest value is mods_lucky_times as high; reconstructed: 19 from a level 96, 22 from a 107'),
  ('mods_lucky_times', 1.5, 'the same');

-- How many skill mods a looted weapon, piece of armor, of clothes or jewelry has.
INSERT IGNORE INTO loot_quality_values (quality, what, value, low, high, source) VALUES
  ('better',      'all', 'mod_chance',  25,  25, 'percent; our own choice. Clothes have nothing else, so without any they are ordinary'),
  ('better',      'all', 'mods',         1,   1, 'our own choice'),
  ('exceptional', 'all', 'mod_chance', 100, 100, 'pictures on the swganh wiki: none, two or three'),
  ('exceptional', 'all', 'mods',         1,   3, 'the same; at most three'),
  ('legendary',   'all', 'mod_chance', 100, 100, 'as exceptional'),
  ('legendary',   'all', 'mods',         2,   3, 'as exceptional');

-- Whose own things always have some.
SET @fresh = (SELECT COUNT(*) = 0 FROM information_schema.columns WHERE table_schema = 'swganh' AND table_name = 'loot_rules' AND column_name = 'mods');
ALTER TABLE loot_rules
  ADD COLUMN IF NOT EXISTS mods TINYINT(3) UNSIGNED NOT NULL DEFAULT 0 COMMENT 'each of its weapons, pieces of armor and of clothes has so many skill mods at least' AFTER legendary;
UPDATE loot_rules SET mods = 1, source = 'clothes with a skill mod: two players (Nightsister Hunting, January 2005; swganh wiki); the chance: our own choice'
  WHERE @fresh AND pool = 'finery' AND social_group IN ('Nightsister', 'Singing Mountain clan');

-- Those that a kind always has (swganh wiki, their pages; Loot List, February 2004). Also on what people have already.
CREATE TEMPORARY TABLE tmp_kind_mods (family INT NOT NULL, item_type INT NOT NULL PRIMARY KEY, name CHAR(64) NOT NULL, value CHAR(4) NOT NULL) DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;
INSERT INTO tmp_kind_mods (family, item_type, name, value) VALUES
  (10, 2745, 'carbine_speed', '3'),        -- carbine_cdef_corsec
  (7,   616, 'carbine_speed', '3'),        -- boots_corsec
  (10, 2754, 'pistol_speed', '3'),         -- pistol_cdef_corsec
  (10, 2761, 'pistol_speed', '3'),         -- pistol_scout_blaster_corsec
  (7,   937, 'pistol_speed', '3'),         -- gloves_corsec
  (7,   640, 'ranged_defense', '5'),       -- aakuan_ring
  (7,   789, 'resistance_disease', '10'),  -- aakuan_belt
  (7,   812, 'resistance_bleeding', '10'), -- aakuan_shirt
  (7,   550, 'resistance_poison', '10');   -- aakuan_robe
SET @kinds = (SELECT COUNT(*) = 0 FROM item_family_attribute_defaults d INNER JOIN attributes a ON (a.id = d.attribute_id)
  INNER JOIN tmp_kind_mods k ON (k.item_type = d.item_type_id AND a.name = CONCAT('cat_skill_mod_bonus.@stat_n:', k.name)));
-- Last in their lists, where a corpse's rolled ones follow.
INSERT IGNORE INTO item_family_attribute_defaults (family_id, item_type_id, attribute_id, attribute_value, attribute_value_max, attribute_order, attribute_type)
  SELECT k.family, k.item_type, a.id, k.value, '', (SELECT MAX(o.attribute_order) + 1 FROM item_family_attribute_defaults o WHERE o.item_type_id = k.item_type), 0
    FROM tmp_kind_mods k INNER JOIN attributes a ON (a.name = CONCAT('cat_skill_mod_bonus.@stat_n:', k.name)) WHERE @kinds;
INSERT INTO item_attributes (item_id, attribute_id, value, `order`)
  SELECT i.id, a.id, k.value, (SELECT IFNULL(MAX(v.`order`), 0) + 1 FROM item_attributes v WHERE v.item_id = i.id)
    FROM items i INNER JOIN tmp_kind_mods k ON (k.item_type = i.item_type) INNER JOIN attributes a ON (a.name = CONCAT('cat_skill_mod_bonus.@stat_n:', k.name))
    WHERE @kinds AND NOT EXISTS (SELECT 1 FROM item_attributes h WHERE h.item_id = i.id AND h.attribute_id = a.id);
DROP TEMPORARY TABLE tmp_kind_mods;
