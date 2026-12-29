-- What pilots call out to each other in space (docs/SPACE.md, "Taunts"): how those of each side talk (the client's string/en/space/taunts), and whom one sees. The words and the people
-- are the client's; which of them goes with which side is our own choice, but for the pilots of CorSec, the RSF, the Rebels and the Coynites, whom the client has.
--
-- Needs migration 283. Safe to run twice.
USE swganh;

CREATE TABLE IF NOT EXISTS space_taunts (
  side VARCHAR(20) NOT NULL COMMENT 'space_npcs.side',
  number TINYINT UNSIGNED NOT NULL,
  texts VARCHAR(20) NOT NULL COMMENT 'space/taunts/<texts>, with _low for the lowest two ranks',
  looks VARCHAR(128) NOT NULL COMMENT 'the model of the client that is shown',
  PRIMARY KEY (side, number)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;
DELETE FROM space_taunts;
INSERT INTO space_taunts (side, number, texts, looks) VALUES
  ('blacksun', 1, 'blacksun', 'object/mobile/shared_dressed_black_sun_thug.iff'),
  ('blacksun', 2, 'blacksun', 'object/mobile/shared_dressed_black_sun_henchman.iff'),
  ('blacksun', 3, 'blacksun', 'object/mobile/shared_dressed_black_sun_guard.iff'),
  ('corsec', 1, 'generic', 'object/mobile/shared_dressed_corsec_pilot_human_male_01.iff'),
  ('corsec', 2, 'generic', 'object/mobile/shared_dressed_corsec_pilot_human_female_01.iff'),
  ('coynite', 1, 'generic', 'object/mobile/shared_dressed_coynite_pilot_hum_m_01.iff'),
  ('coynite', 2, 'generic', 'object/mobile/shared_dressed_coynite_pilot_hum_m_02.iff'),
  ('coynite', 3, 'generic', 'object/mobile/shared_dressed_coynite_pilot_hum_m_03.iff'),
  ('hutt', 1, 'hutt', 'object/mobile/shared_dressed_tatooine_jabba_henchman.iff'),
  ('hutt', 2, 'hutt', 'object/mobile/shared_dressed_tatooine_jabba_enforcer.iff'),
  ('imperial', 1, 'imperial', 'object/mobile/shared_dressed_stranded_imperial_pilot.iff'),
  ('imperial', 2, 'imperial', 'object/mobile/shared_space_imperial_experimental_pilot.iff'),
  ('mercenary', 1, 'generic', 'object/mobile/shared_dressed_mercenary_commander_hum_m.iff'),
  ('mercenary', 2, 'generic', 'object/mobile/shared_dressed_mercenary_commander_nikto_m.iff'),
  ('neutral', 1, 'generic', 'object/mobile/shared_space_newbie_generic_pilot_male_01.iff'),
  ('nym', 1, 'generic', 'object/mobile/shared_dressed_nym_pirate_elite_hum_m.iff'),
  ('nym', 2, 'generic', 'object/mobile/shared_dressed_nym_pirate_elite_nikto_m.iff'),
  ('nym', 3, 'generic', 'object/mobile/shared_dressed_nym_pirate_elite_rod_m.iff'),
  ('pirate', 1, 'generic', 'object/mobile/shared_dressed_criminal_pirate_human_male_01.iff'),
  ('pirate', 2, 'generic', 'object/mobile/shared_dressed_criminal_pirate_human_female_01.iff'),
  ('rebel', 1, 'rebel', 'object/mobile/shared_dressed_rebel_pilot_human_male_01.iff'),
  ('rebel', 2, 'rebel', 'object/mobile/shared_dressed_rebel_pilot_human_female_01.iff'),
  ('rebel', 3, 'rebel', 'object/mobile/shared_dressed_rebel_pilot_rodian_male_01.iff'),
  ('rebel', 4, 'rebel', 'object/mobile/shared_dressed_rebel_pilot_sullustan_male_01.iff'),
  ('rsf', 1, 'generic', 'object/mobile/shared_dressed_rsf_pilot.iff'),
  ('smuggler', 1, 'generic', 'object/mobile/shared_dressed_criminal_smuggler_human_male_01.iff'),
  ('smuggler', 2, 'generic', 'object/mobile/shared_dressed_criminal_smuggler_human_female_01.iff'),
  ('valarian', 1, 'generic', 'object/mobile/shared_dressed_tatooine_valarian_thug.iff'),
  ('valarian', 2, 'generic', 'object/mobile/shared_dressed_tatooine_valarian_swooper.iff');

-- Who has switched them off (/toggleCombatTaunts).
CREATE TABLE IF NOT EXISTS space_taunts_off (
  character_id BIGINT(20) UNSIGNED NOT NULL PRIMARY KEY
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

-- "taunt" is something else in space than what brawlers do: it has a command of its own here.
DELETE FROM command_table WHERE id = 2187;
INSERT INTO command_table (id, commandname, characterability, deny_in_states, scripthook, failscripthook, commandgroup, maxrangetotarget, addtocombatqueue, healthcost, actioncost,
    mindcost, accuracy_bonus, forcecost, forcecost_multiplier, cbt_spam, deny_in_locomotion, attacker_end_posture) VALUES
  (2187, 'spacetaunt', '', 0, '', '', 0, 0, 0, 0, 0, 0, 0, 0, 0, '', 0, '');
