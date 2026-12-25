-- How good looted weapons and armor are (KNOWN_ISSUES #164, #165; docs/LOOT.md): worn and below standard mostly, some better,
-- very few exceptional or legendary, and poison, disease or fire on some of those, for a number of uses.
--
-- Needs migrations 195 and 196 and the function sf_LootedItemCreate; without either the ZoneServer drops everything with the
-- standard values, as before. It only adds columns, tables and rows; an older ZoneServer doesn't look at them. Safe to run twice.
USE swganh;

-- How often, by the loot level. In percent of the weapons and armor.
ALTER TABLE loot_bands
  ADD COLUMN IF NOT EXISTS better DOUBLE DEFAULT NULL COMMENT 'percent of the weapons and armor' AFTER armor,
  ADD COLUMN IF NOT EXISTS exceptional DOUBLE DEFAULT NULL COMMENT 'percent of the weapons and armor' AFTER better,
  ADD COLUMN IF NOT EXISTS legendary DOUBLE DEFAULT NULL COMMENT 'percent of the weapons and armor' AFTER exceptional;
-- better: our own choice; that chance and size go by the level: patch notes, 13 August 2003. exceptional, legendary: from
-- level 70 on 1 of 1,000 and 1 of 10,000 kills (players' lists of March 2005: Nightsisters, krayts, rancors), reconstructed;
-- from 20 on because a Tusken captain and a sentry had some.
UPDATE loot_bands SET better = CASE level_from WHEN 1 THEN 5 WHEN 10 THEN 8 WHEN 20 THEN 12 WHEN 40 THEN 20 WHEN 70 THEN 30 WHEN 120 THEN 40 ELSE 0 END WHERE better IS NULL;
UPDATE loot_bands SET exceptional = CASE level_from WHEN 20 THEN 0.05 WHEN 40 THEN 0.2 WHEN 70 THEN 0.4 WHEN 120 THEN 0.25 ELSE 0 END WHERE exceptional IS NULL;
UPDATE loot_bands SET legendary = CASE level_from WHEN 40 THEN 0.02 WHEN 70 THEN 0.04 WHEN 120 THEN 0.025 ELSE 0 END WHERE legendary IS NULL;

-- Krayts and rancors seldom have any, so more of them are good: again 1 of 1,000 krayts has something exceptional.
SET @fresh = (SELECT COUNT(*) = 0 FROM information_schema.columns WHERE table_schema = 'swganh' AND table_name = 'loot_rules' AND column_name = 'exceptional');
ALTER TABLE loot_rules
  ADD COLUMN IF NOT EXISTS exceptional DOUBLE DEFAULT NULL COMMENT 'percent of its weapons and armor; NULL: as loot_bands' AFTER max_items,
  ADD COLUMN IF NOT EXISTS legendary DOUBLE DEFAULT NULL COMMENT 'percent of its weapons and armor; NULL: as loot_bands' AFTER exceptional;
UPDATE loot_rules SET exceptional = 2, legendary = 0.2 WHERE @fresh AND social_group IN ('krayt dragon', 'rancor') AND pool IN ('arms', 'armor', 'rancor_arms');

CREATE TABLE IF NOT EXISTS loot_quality (
  quality VARCHAR(16) NOT NULL COMMENT 'ordinary, better, exceptional, legendary',
  enabled TINYINT(1) UNSIGNED NOT NULL DEFAULT 1 COMMENT '0: there are none, they are ordinary; ordinary itself 0: those have the standard values',
  suffix VARCHAR(32) NOT NULL DEFAULT '' COMMENT 'behind the name',
  color CHAR(6) NOT NULL DEFAULT '' COMMENT 'of the name, RRGGBB; empty: as others',
  lasting DOUBLE NOT NULL DEFAULT 0 COMMENT 'percent of its weapons that also poison, infect or burn',
  source VARCHAR(255) NOT NULL,
  PRIMARY KEY (quality)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;

INSERT IGNORE INTO loot_quality (quality, enabled, suffix, color, lasting, source) VALUES
  ('ordinary',    1, '',              '',       0,  'a thing without anything special keeps its name'),
  ('better',      1, '',              'FFFF00', 0,  'name in a color: patch notes, 2003; yellow: pictures on the swganh wiki'),
  ('exceptional', 1, '(Exceptional)', 'FFFF00', 40, 'names: pictures on the swganh wiki; about 2 of 5 weapons shown there cause damage over time'),
  ('legendary',   1, '(Legendary)',   'FFFF00', 40, 'as exceptional');

-- What is rolled, each between `low` and `high`.
CREATE TABLE IF NOT EXISTS loot_quality_values (
  quality VARCHAR(16) NOT NULL COMMENT 'as in loot_quality',
  what VARCHAR(16) NOT NULL COMMENT 'weapon, armor, all; poison, disease, fire',
  value VARCHAR(16) NOT NULL COMMENT 'weapon: damage or power, seconds; armor: share or protection, encumbrance; all: condition; poison...: weight, strength, seconds, total, potency, uses',
  low DOUBLE NOT NULL,
  high DOUBLE NOT NULL,
  source VARCHAR(255) NOT NULL,
  PRIMARY KEY (quality, what, value)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;

INSERT IGNORE INTO loot_quality_values (quality, what, value, low, high, source) VALUES
  -- percent of the standard. power: damage per second, the lower of two rolls; the damage follows from it and the seconds
  ('ordinary',    'weapon', 'damage',   70, 100, 'the lower half of what a craftsman can make; our own choice'),
  ('ordinary',    'weapon', 'seconds', 100, 130, 'as damage'),
  ('better',      'weapon', 'damage',  100, 125, 'below the best crafted; our own choice'),
  ('better',      'weapon', 'seconds',  90, 100, 'as damage'),
  ('exceptional', 'weapon', 'power',   140, 200, 'our own choice; nine pictures on the swganh wiki have 170 to 1270'),
  ('exceptional', 'weapon', 'seconds',  50, 125, 'the same pictures have 32 to 127; not lower, or a fast hand would gain nothing by it'),
  ('legendary',   'weapon', 'power',   200, 400, 'our own choice; three pictures have 1330 to 2670'),
  ('legendary',   'weapon', 'seconds',  45,  90, 'our own choice; the pictures have 20 to 32'),
  -- share: percent of the standard. protection: percent of effectiveness, the lower of two rolls; what it is best against has more
  ('ordinary',    'armor', 'share',       70, 100, 'our own choice'),
  ('better',      'armor', 'share',      100, 160, 'our own choice'),
  ('exceptional', 'armor', 'protection',  30,  45, 'our own choice: crafted padded armor reaches 30 and 40 here; the pictures have 28 to 100'),
  ('legendary',   'armor', 'protection',  45,  60, 'as exceptional'),
  -- between the lightest (0) and the heaviest (100) piece of its kind that can be crafted
  ('ordinary',    'armor', 'encumbrance', 50, 100, 'our own choice: ready-made armor has none in our data, looted would be better than crafted for that alone'),
  ('better',      'armor', 'encumbrance',  0,  50, 'as ordinary'),
  ('exceptional', 'armor', 'encumbrance',  0,  25, 'small in the pictures'),
  ('legendary',   'armor', 'encumbrance',  0,  15, 'small in the pictures'),
  -- percent of the whole; clothes too
  ('ordinary',    'all', 'condition',  30,  95, 'five looted weapons in posts and pictures: 243 to 700 of 750'),
  ('better',      'all', 'condition',  30,  95, 'as ordinary'),
  ('exceptional', 'all', 'condition',  30,  95, 'as ordinary'),
  ('legendary',   'all', 'condition',  80, 100, 'our own choice'),
  -- Damage over time. The pictures have 360 to 1474 a tick for 196 to 1627 seconds, which would leave a player a single
  -- point after two ticks. weight: how many of these weapons; strength: a tick; total: the most that one infliction does, so
  -- the seconds are cut to what fits. The reasons for each number: docs/LOOT.md, "Damage over time on weapons".
  ('exceptional', 'poison',  'weight',   60,  60, 'six of the seven in the pictures, but there should be others; our own choice'),
  ('exceptional', 'poison',  'strength', 40, 120, 'capped, our own choice; seen 476 to 857'),
  ('exceptional', 'poison',  'seconds', 196, 603, 'the pictures'),
  ('exceptional', 'poison',  'total',   350, 700, 'our own choice: at most as much as the strongest poison of a creature (660)'),
  ('exceptional', 'poison',  'potency',  27, 253, 'the pictures'),
  ('exceptional', 'poison',  'uses',   1000, 5000, 'our own choice; seen 7097 to 24333'),
  ('exceptional', 'fire',    'weight',   20,  20, 'as poison'),
  ('exceptional', 'fire',    'strength', 25,  70, 'as poison, about half of it: seen 360'),
  ('exceptional', 'fire',    'seconds', 196, 603, 'the pictures (466)'),
  ('exceptional', 'fire',    'total',   200, 400, 'our own choice: it also wounds and tires'),
  ('exceptional', 'fire',    'potency',  27, 253, 'the pictures (99)'),
  ('exceptional', 'fire',    'uses',   1000, 5000, 'our own choice; seen 17306'),
  ('exceptional', 'disease', 'weight',   20,  20, 'as poison'),
  ('exceptional', 'disease', 'strength', 15,  50, 'our own choice: each point is a wound as well'),
  ('exceptional', 'disease', 'seconds', 196, 1200, 'the pictures'),
  ('exceptional', 'disease', 'total',   150, 300, 'our own choice: at most three tenths of 1,000 in wounds'),
  ('exceptional', 'disease', 'potency',  27, 253, 'the pictures (70)'),
  ('exceptional', 'disease', 'uses',   1000, 5000, 'our own choice'),
  ('legendary',   'poison',  'weight',   60,  60, 'as exceptional'),
  ('legendary',   'poison',  'strength', 120, 240, 'capped, our own choice; seen 1474'),
  ('legendary',   'poison',  'seconds', 196, 1627, 'the pictures'),
  ('legendary',   'poison',  'total',   500, 1000, 'our own choice: at most a whole pool of a player without buffs'),
  ('legendary',   'poison',  'potency', 100, 447, 'the highest: a picture; the lowest: our own choice'),
  ('legendary',   'poison',  'uses',   3000, 8000, 'our own choice; seen 73889'),
  ('legendary',   'fire',    'weight',   20,  20, 'as exceptional'),
  ('legendary',   'fire',    'strength', 70, 140, 'our own choice, about half of the poison'),
  ('legendary',   'fire',    'seconds', 196, 1627, 'as poison'),
  ('legendary',   'fire',    'total',   300, 600, 'our own choice'),
  ('legendary',   'fire',    'potency', 100, 447, 'as poison'),
  ('legendary',   'fire',    'uses',   3000, 8000, 'as poison'),
  ('legendary',   'disease', 'weight',   20,  20, 'as exceptional'),
  ('legendary',   'disease', 'strength', 40, 100, 'our own choice'),
  ('legendary',   'disease', 'seconds', 196, 1627, 'as poison'),
  ('legendary',   'disease', 'total',   250, 500, 'our own choice: at most half of 1,000 in wounds'),
  ('legendary',   'disease', 'potency', 100, 447, 'as poison'),
  ('legendary',   'disease', 'uses',   3000, 8000, 'as poison');

INSERT IGNORE INTO loot_settings (name, value, source) VALUES
  ('armor_most', 60, 'percent: no looted armor protects better, not even from what it is best against; our own choice, until crafted suits get what segments and layers add'),
  ('weapon_condition', 750, 'the whole of a looted weapon: pictures on the swganh wiki'),
  ('armor_condition', 100, 'the whole of looted armor and clothes: swganh wiki, Clothing and Wearables'),
  ('lasting_mind_share', 5, 'percent of the weapons with damage over time that go at the mind, which only combat medics can heal; our own choice'),
  ('lasting_mind_strength', 50, 'percent: how strong those are, and how much they do in all; our own choice');

-- What some weapons cause of themselves, whatever their quality. The swganh wiki: "Nightsister lances, Donkuwah and Janta knives and both
-- Nyax swords". Any other weapon can be added.
CREATE TABLE IF NOT EXISTS loot_weapon_lasting (
  item_type_id INT(11) UNSIGNED NOT NULL,
  kind VARCHAR(16) NOT NULL COMMENT 'poison, disease or fire',
  bar VARCHAR(16) NOT NULL COMMENT 'health, action or mind; a disease also one of the other six',
  strength INT(11) UNSIGNED NOT NULL COMMENT 'of a tick',
  seconds INT(11) UNSIGNED NOT NULL,
  potency_low INT(11) UNSIGNED NOT NULL,
  potency_high INT(11) UNSIGNED NOT NULL,
  uses_low INT(11) UNSIGNED NOT NULL,
  uses_high INT(11) UNSIGNED NOT NULL,
  source VARCHAR(255) NOT NULL,
  PRIMARY KEY (item_type_id, kind)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;

INSERT IGNORE INTO loot_weapon_lasting (item_type_id, kind, bar, strength, seconds, potency_low, potency_high, uses_low, uses_high, source) VALUES
  (2633, 'disease', 'health', 40, 240, 70, 70, 6000, 8000, 'three pictures on the swganh wiki: 40 for 1200 seconds, 70%, 6250 to 7995 uses; shorter, our own choice: each tick wounds as much'),
  (2667, 'poison',  'health', 60, 50, 60, 75, 2000, 8000, 'poison of 110, potency and uses: players'' posts; health and half as strong: our own choice, no better than an exceptional one'),
  (2652, 'poison',  'health', 60, 50, 60, 75, 2000, 8000, 'as the Nyax Sword'),
  (2628, 'poison',  'health', 60, 50, 60, 75, 2000, 8000, 'that it poisons: swganh wiki; how much: as the Nyax Sword'),
  (2629, 'poison',  'mind',   30, 50, 60, 75, 2000, 8000, 'mind poison of 110: a player''s guide of March 2005; our own choice: half of the others, as nobody can heal it'),
  (2638, 'poison',  'mind',   30, 50, 60, 75, 2000, 8000, 'as the Janta Knife');

-- The client's names for it (obj_attr_n), under its three headings.
INSERT INTO attributes (name, internal, attribute_internal_description)
  SELECT CONCAT('cat_wpn_dot_0', p.place, '.wpn_dot_', n.part), 0, '' FROM
    (SELECT 0 AS place UNION ALL SELECT 1 UNION ALL SELECT 2) p
    CROSS JOIN (SELECT 1 AS nth, 'type' AS part UNION ALL SELECT 2, 'attrib' UNION ALL SELECT 3, 'strength' UNION ALL SELECT 4, 'duration' UNION ALL SELECT 5, 'potency' UNION ALL SELECT 6, 'uses') n
  WHERE NOT EXISTS (SELECT 1 FROM attributes a WHERE a.name = CONCAT('cat_wpn_dot_0', p.place, '.wpn_dot_', n.part))
  ORDER BY p.place, n.nth;
INSERT INTO attributes (name, internal, attribute_internal_description)
  SELECT 'loot_quality', 1, 'better, exceptional or legendary; no client is told of it'
  FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM attributes WHERE name = 'loot_quality');
