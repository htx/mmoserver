-- What the scouts' and rangers' traps do, and how often each can be thrown (docs/SCOUT.md, KNOWN_ISSUES #173).
--
-- Without this nobody can throw one, as before. Safe to run twice; numbers that were changed stay.
USE swganh;

-- "Wiki" is the swganh wiki: Trap Throw (Ability), oldid 62266, with the posts it quotes. Two of them, by master rangers,
-- say what can be trapped: up to about level 120 "with almost no problem", nothing at all above; a novice should stay below 16.
INSERT IGNORE INTO scout_settings (name, value, source) VALUES
  ('trap_range', 50, 'metres; wiki'),
  ('trap_level', 20, 'a trap works on creatures up to this level and one more for each point of trapping; reconstructed after the posts on the wiki'),
  ('trap_chance', 50, 'percent on the highest of them; reconstructed'),
  ('trap_chance_level', 2, 'percent more for each level below it; reconstructed'),
  ('trap_most', 95, 'percent, the best chance; reconstructed'),
  ('creature_experience_most', 2000, 'the most that a creature is worth, trapped or harvested; wiki, Creature Factor, oldid 69863');

CREATE TABLE IF NOT EXISTS trap_types (
  item_type INT(11) UNSIGNED NOT NULL COMMENT 'item_types.id',
  trapping INT(11) NOT NULL DEFAULT 0 COMMENT 'the trapping skill mod it needs',
  state VARCHAR(32) NOT NULL DEFAULT '' COMMENT 'stun, blind, dizzy; more than one with a comma',
  weakens VARCHAR(32) NOT NULL DEFAULT '' COMMENT 'the client''s text over its head (trap/trap.stf, without _on)',
  melee_defense INT(11) NOT NULL DEFAULT 0 COMMENT 'points it loses',
  ranged_defense INT(11) NOT NULL DEFAULT 0,
  state_defense INT(11) NOT NULL DEFAULT 0 COMMENT 'against stun, dizzy, blind and intimidate',
  slows INT(11) NOT NULL DEFAULT 0 COMMENT 'percent; 100: it can''t move, for up to `seconds`',
  health INT(11) NOT NULL DEFAULT 0 COMMENT 'damage; never kills',
  action INT(11) NOT NULL DEFAULT 0,
  mind INT(11) NOT NULL DEFAULT 0,
  seconds DOUBLE NOT NULL DEFAULT 30,
  radius DOUBLE NOT NULL DEFAULT 0 COMMENT 'metres around the target; 0: only the target',
  effect VARCHAR(64) NOT NULL COMMENT 'the client''s effect',
  text VARCHAR(64) NOT NULL COMMENT 'what the thrower is told (trap/trap.stf)',
  source VARCHAR(255) NOT NULL,
  PRIMARY KEY (item_type)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;

CREATE TEMPORARY TABLE tmp_traps LIKE trap_types;
ALTER TABLE tmp_traps DROP PRIMARY KEY, DROP COLUMN item_type, ADD COLUMN model VARCHAR(64) NOT NULL FIRST, ADD COLUMN uses INT(11) NOT NULL AFTER model;

-- What each does is the client's description (item_d.stf) and the wiki's, the numbers and times are the wiki's where nothing
-- else is said. Uses: from players' pictures of the crafting window ("Quantity"), but the Sonic Pulse as the others.
INSERT INTO tmp_traps (model, uses, trapping, state, weakens, melee_defense, ranged_defense, state_defense, slows, health, action, mind, seconds, radius, effect, text, source) VALUES
  ('drowsy_dart', 5, 5, 'dizzy', '', 0, 0, 0, 0, 0, 50, 50, 30, 0, 'drowsy_dart', 'trap_drowsy_effect', 'wiki'),
  ('melee_def_1', 5, 5, '', 'melee_def_1', 25, 0, 0, 0, 0, 0, 0, 30, 0, 'melee_def_1', 'trap_melee_def_1_effect', 'wiki'),
  ('ranged_def_1', 5, 5, '', 'ranged_def_1', 0, 25, 0, 0, 0, 0, 0, 30, 0, 'ranged_def_1', 'trap_ranged_def_1_effect', 'wiki'),
  ('enraging_spur', 6, 5, 'blind', '', 0, 0, 0, 0, 0, 0, 300, 30, 0, 'enraging_spur', 'trap_spur_effect', 'wiki; only the mind, as the client says'),
  ('noise_maker', 8, 10, 'stun', '', 0, 0, 0, 0, 0, 0, 900, 30, 0, 'noise_maker', 'trap_noise_maker_effect', 'wiki'),
  ('state_def_1', 5, 10, '', 'state_def_1', 0, 0, 50, 0, 0, 0, 0, 30, 0, 'state_def_1', 'trap_state_def_1_effect', 'wiki; the 50 are a guess there'),
  ('melee_ranged_def_1', 5, 15, '', 'melee_ranged_def_1', 50, 50, 0, 0, 0, 0, 0, 30, 0, 'melee_ranged_def_1', 'trap_melee_ranged_def_1_effect', 'wiki; the 50 are a guess there'),
  ('tranq_dart', 5, 15, '', '', 0, 0, 0, 50, 0, 0, 0, 30, 0, 'tranquilizing_dart', 'trap_tranq_dart_effect', 'wiki; the 50 percent are a guess there'),
  ('webber', 2, 20, '', '', 0, 0, 0, 100, 0, 500, 0, 30, 0, 'webber', 'trap_webber_effect', 'wiki; how long it holds: up to 30 seconds, by chance'),
  ('flash_bomb', 5, 40, 'blind', '', 0, 0, 0, 0, 0, 0, 0, 30, 10, 'flash_bomb', 'trap_flash_bomb_effect', 'wiki; the radius is a later one'),
  ('sonic_pulse', 5, 50, 'stun,dizzy', '', 0, 0, 0, 0, 0, 0, 0, 30, 10, 'sonic_pulse', 'trap_sonic_pulse_effect', 'wiki; the radius is a later one');

INSERT IGNORE INTO trap_types (item_type, trapping, state, weakens, melee_defense, ranged_defense, state_defense, slows, health, action, mind, seconds, radius, effect, text, source)
  SELECT t.id, m.trapping, m.state, m.weakens, m.melee_defense, m.ranged_defense, m.state_defense, m.slows, m.health, m.action, m.mind,
      m.seconds, m.radius, CONCAT('clienteffect/combat_trap_', m.effect, '.cef'), m.text, m.source
    FROM tmp_traps m INNER JOIN item_types t ON (t.object_string = CONCAT('object/tangible/scout/trap/shared_trap_', m.model, '.iff'));

INSERT IGNORE INTO item_family_attribute_defaults (family_id, item_type_id, attribute_id, attribute_value, attribute_value_max, attribute_order, attribute_type)
  SELECT 25, t.id, a.id, m.uses, '', 3, 0 FROM tmp_traps m
    INNER JOIN item_types t ON (t.object_string = CONCAT('object/tangible/scout/trap/shared_trap_', m.model, '.iff'))
    INNER JOIN attributes a ON (a.name = 'quantity');

DROP TEMPORARY TABLE tmp_traps;

-- Traps and camouflage kits that are there already, packed in crates too.
INSERT INTO item_attributes (item_id, attribute_id, value, `order`)
  SELECT i.id, d.attribute_id, d.attribute_value, 3 FROM items i
    INNER JOIN attributes a ON (a.name = 'quantity')
    INNER JOIN item_family_attribute_defaults d ON (d.family_id = 25 AND d.item_type_id = i.item_type AND d.attribute_id = a.id)
    WHERE NOT EXISTS (SELECT 1 FROM item_attributes v WHERE v.item_id = i.id AND v.attribute_id = a.id);
