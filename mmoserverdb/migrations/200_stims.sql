-- Stims (KNOWN_ISSUES #168; docs/FOOD.md, "Stims"; docs/LOOT.md): the seventeen that were looted, who has some and how often, what a
-- dealer pays.
--
-- What one does: +10 to a skill mod for 5 minutes, five uses; and what its examine window says: swganh wiki, Skill Buff Items and the pages
-- and pictures of each. Needs migration 196 and this ZoneServer with its scripts; an older one lets every group drop all of them, and they
-- do nothing there. Without this nobody has any, as before. Safe to run twice.
USE swganh;

CREATE TEMPORARY TABLE tmp_stims (item_type INT NOT NULL PRIMARY KEY, skillmod CHAR(32) NOT NULL, name CHAR(64) NOT NULL) DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;
INSERT INTO tmp_stims (item_type, skillmod, name) VALUES
  (3472, 'pistol_accuracy', 'Enhanced View Cone'),
  (3473, 'pistol_speed', 'Phalange Intensification Injection'),
  (3474, 'carbine_accuracy', 'Carpi Radialis Aligner'),
  (3475, 'carbine_speed', 'Carpi Ulnaris Flexor'),
  (3476, 'rifle_accuracy', 'Pinpoint Vision Amplification'),
  (3477, 'rifle_speed', 'Metacarpal Facilitation Booster'),
  (3478, 'onehandmelee_accuracy', 'Tricep Stretching Chemical'),
  (3479, 'onehandmelee_speed', 'Flexible Tendon Bolsterer'),
  (3480, 'twohandmelee_accuracy', 'Ligament Extension Formula'),
  (3481, 'twohandmelee_speed', 'Tensile Muscle Supplement'),
  (3482, 'polearm_accuracy', 'Bicep Advancement Shot'),
  (3483, 'polearm_speed', 'Sinew Expander'),
  (3484, 'unarmed_accuracy', 'Perception Focus Augmentation'),
  (3485, 'unarmed_speed', 'Muscle Flexibility Enhancer'),
  (3486, 'thrown_accuracy', 'Keen-Eye Solution'),
  (3487, 'thrown_speed', 'Brachii Intensifier Compound'),
  (3488, 'mask_scent', 'Aroma Screen');

-- Names, descriptions and category: the client's templates.
INSERT IGNORE INTO item_types (id, object_string, stf_name, stf_file, stf_detail_name, stf_detail_file, bazaar_category, equipSlots, equipRestrictions, complete, b_isSitable, container)
  SELECT item_type, CONCAT('object/tangible/skill_buff/shared_skill_buff_', skillmod, '.iff'), skillmod, 'skill_buff_n', skillmod, 'skill_buff_d', 8218, '0', 0, 'No', 0, 0 FROM tmp_stims;

-- The lines of the examine window, in the order of the pictures. The uses aren't in them: our own choice, as on food.
INSERT IGNORE INTO item_family_attribute_defaults (family_id, item_type_id, attribute_id, attribute_value, attribute_value_max, attribute_order, attribute_type)
  SELECT 6, s.item_type, a.id, CASE a.name WHEN 'volume' THEN '1' WHEN 'counter_uses_remaining' THEN '5' WHEN 'skill_modifier_1' THEN ''
      WHEN 'skill_modifier_name' THEN CONCAT('@stat_n:', s.skillmod) WHEN 'skill_modifier_amount' THEN '10' ELSE '5 minutes.' END, '',
    FIELD(a.name, 'volume', 'counter_uses_remaining', 'skill_modifier_1', 'skill_modifier_name', 'skill_modifier_amount', 'skill_modifier_length'), 0
    FROM tmp_stims s INNER JOIN attributes a ON (a.name IN ('volume', 'counter_uses_remaining', 'skill_modifier_1', 'skill_modifier_name', 'skill_modifier_amount', 'skill_modifier_length'));

-- One as often as the other: our own choice.
INSERT IGNORE INTO loot_pool_items (pool, item_type_id, item_family, weight)
  SELECT p.pool, s.item_type, 6, 1 FROM tmp_stims s INNER JOIN (
    SELECT 'stims' AS pool, '.' AS mods
    UNION ALL SELECT 'stims_meatlump', '^(pistol|carbine|twohandmelee)'
    UNION ALL SELECT 'stims_beldonna', '^(pistol|rifle)'
    UNION ALL SELECT 'stims_pistol', '^pistol'
    UNION ALL SELECT 'stims_carbine', '^carbine'
    UNION ALL SELECT 'stims_rifle', '^rifle'
    UNION ALL SELECT 'stims_polearm', '^polearm'
    UNION ALL SELECT 'stims_unarmed', '^unarmed') p ON (s.skillmod REGEXP p.mods);

-- What the general dealers pay; our own choice.
INSERT IGNORE INTO junk_items (item_type_id, buyer, price, only_looted, name)
  SELECT item_type, 'misc', 35, 1, name FROM tmp_stims;
DROP TEMPORARY TABLE tmp_stims;

INSERT INTO loot_rules (pool, npc_match, chance_first, chance_more, max_items, social_group, source)
  SELECT 'stims', 'humanoid', 0.03, 0, 1, '', 'that everybody can have one: reconstructed, since others were seen with some too (swganh wiki); the chance: our own choice' FROM DUAL
    WHERE NOT EXISTS (SELECT 1 FROM loot_rules r WHERE r.pool = 'stims');

-- Who has only certain ones. The list says "Pistol Enhancer": that this means both, accuracy and speed, is how the swganh wiki reads it.
INSERT IGNORE INTO loot_group_pools (npc_match, social_group, instead_of, pool, share, source) VALUES
  ('humanoid', 'Meatlump', 'stims', 'stims_meatlump', 100, 'Patch 12 Loot Table, early 2005'),
  ('humanoid', 'Swoop', 'stims', 'stims_meatlump', 100, 'Patch 12 Loot Table, early 2005'),
  ('humanoid', 'Jabba', 'stims', 'stims_meatlump', 100, 'Patch 12 Loot Table, early 2005'),
  ('humanoid', 'Beldonnas league', 'stims', 'stims_beldonna', 100, 'Patch 12 Loot Table, early 2005'),
  ('humanoid', 'Mummer Gang', 'stims', 'stims_pistol', 100, 'Patch 12 Loot Table, early 2005'),
  ('humanoid', 'Hidden Daggers', 'stims', 'stims_carbine', 100, 'Patch 12 Loot Table, early 2005'),
  ('humanoid', 'Thug', 'stims', 'stims_rifle', 100, 'Patch 12 Loot Table, early 2005 (its "Thugs"; that this group is meant: reconstructed)'),
  ('humanoid', 'flail', 'stims', 'stims_polearm', 100, 'Patch 12 Loot Table, early 2005'),
  ('humanoid', 'Binayre', 'stims', 'stims_polearm', 100, 'Patch 12 Loot Table, early 2005'),
  ('humanoid', 'Dim-U', 'stims', 'stims_unarmed', 100, 'Patch 12 Loot Table, early 2005 (its monks; that all have them: reconstructed)');
