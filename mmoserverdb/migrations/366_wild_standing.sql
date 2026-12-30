-- What the people out there think of a player (docs/FACTIONS.md, "Everybody else"),
-- and Jabba's thugs west of Mos Eisley, who can be fought now.
--
-- Factions, their enemies and allies: the wiki, "NPC Factions (Game Mechanics)".
-- Which of our creatures belong to which: by their social group from the 2004
-- guide. An older ZoneServer doesn't read the tables.

CREATE TABLE IF NOT EXISTS swganh.faction_groups (
  social_group VARCHAR(64) NOT NULL COMMENT 'creature_social_group, in small letters',
  faction_id INT UNSIGNED NOT NULL,
  PRIMARY KEY (social_group)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci COMMENT='The faction of a group of creatures or people';

CREATE TABLE IF NOT EXISTS swganh.faction_relations (
  faction_id INT UNSIGNED NOT NULL,
  other_id INT UNSIGNED NOT NULL COMMENT 'an enemy or an ally of it',
  is_ally TINYINT NOT NULL DEFAULT 0,
  PRIMARY KEY (faction_id, other_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci COMMENT='Whom a kill of a faction pleases, and whom it angers';

INSERT IGNORE INTO swganh.faction_groups (social_group, faction_id)
  SELECT g.social_group, f.id FROM (
    SELECT 'aakuans' AS social_group, 'aakuans' AS name
    UNION ALL SELECT 'afarathu', 'afarathu'
    UNION ALL SELECT 'alkhara', 'alkhara'
    UNION ALL SELECT 'beldonnas league', 'beldonnas_league'
    UNION ALL SELECT 'binayre', 'binayre'
    UNION ALL SELECT 'blood razor pirates', 'bloodrazor'
    UNION ALL SELECT 'borvo', 'borvo'
    UNION ALL SELECT 'brigade', 'restuss'
    UNION ALL SELECT 'canyon corsairs', 'canyon_corsair'
    UNION ALL SELECT 'cobral', 'cobral'
    UNION ALL SELECT 'corsec', 'corsec'
    UNION ALL SELECT 'desert demon', 'desert_demon'
    UNION ALL SELECT 'dantari raiders', 'dantari_raiders'
    UNION ALL SELECT 'donkuwah tribe', 'donkuwah_tribe'
    UNION ALL SELECT 'drall', 'drall'
    UNION ALL SELECT 'korga tribe', 'korga_tribe'
    UNION ALL SELECT 'pubam', 'pubam'
    UNION ALL SELECT 'spider nightsister', 'spider_nightsister'
    UNION ALL SELECT 'fed dub', 'fed_dub'
    UNION ALL SELECT 'fed-dub', 'fed_dub'
    UNION ALL SELECT 'flail', 'flail'
    UNION ALL SELECT 'followers of lord nyax', 'followers_of_lord_nyax'
    UNION ALL SELECT 'garyn', 'garyn'
    UNION ALL SELECT 'gondula tribe', 'gondula_tribe'
    UNION ALL SELECT 'gungan', 'gungan'
    UNION ALL SELECT 'hidden daggers', 'hidden_daggers'
    UNION ALL SELECT 'hutt', 'hutt'
    UNION ALL SELECT 'jabba', 'jabba'
    UNION ALL SELECT 'janta tribe', 'janta_tribe'
    UNION ALL SELECT 'jawa', 'jawa'
    UNION ALL SELECT 'kobola', 'kobola'
    UNION ALL SELECT 'kunga tribe', 'kunga_tribe'
    UNION ALL SELECT 'liberation party', 'liberation_party'
    UNION ALL SELECT 'lost aqualish regiment', 'lost_aqualish'
    UNION ALL SELECT 'marauder', 'endor_marauder'
    UNION ALL SELECT 'meatlump', 'meatlump'
    UNION ALL SELECT 'mokk tribe', 'mokk_tribe'
    UNION ALL SELECT 'monumenter', 'monumenter'
    UNION ALL SELECT 'naboo pirates', 'naboo_pirate'
    UNION ALL SELECT 'narmle', 'narmle'
    UNION ALL SELECT 'nightsister', 'nightsister'
    UNION ALL SELECT 'nym', 'nym'
    UNION ALL SELECT 'olag greck', 'olag_greck'
    UNION ALL SELECT 'panshee tribe', 'panshee_tribe'
    UNION ALL SELECT 'plasma theif', 'plasma_thief'
    UNION ALL SELECT 'plasma thief', 'plasma_thief'
    UNION ALL SELECT 'restuss', 'restuss'
    UNION ALL SELECT 'rogue corsec', 'rogue_corsec'
    UNION ALL SELECT 'rorgungan', 'rorgungan'
    UNION ALL SELECT 'rsf', 'naboo_security_force'
    UNION ALL SELECT 'singing mountain clan', 'mtn_clan'
    UNION ALL SELECT 'smashball', 'smashball'
    UNION ALL SELECT 'spice collective', 'spice_collective'
    UNION ALL SELECT 'swamp rat', 'swamp_rat'
    UNION ALL SELECT 'swoop', 'swoop'
    UNION ALL SELECT 'thug', 'thug'
    UNION ALL SELECT 'trade federation', 'trade_federation'
    UNION ALL SELECT 'tusken raider', 'tusken_raider'
    UNION ALL SELECT 'valarian', 'valarian'
  ) g INNER JOIN swganh.faction f ON (f.name = CONVERT(g.name USING utf8) COLLATE utf8_general_ci);

INSERT IGNORE INTO swganh.faction_relations (faction_id, other_id, is_ally)
  SELECT f.id, o.id, r.is_ally FROM (
    SELECT 'aakuans' AS name, 'fed_dub' AS other, 0 AS is_ally
    UNION ALL SELECT 'aakuans', 'binayre', 0
    UNION ALL SELECT 'aakuans', 'liberation_party', 0
    UNION ALL SELECT 'afarathu', 'corsec', 0
    UNION ALL SELECT 'alkhara', 'tusken_raider', 0
    UNION ALL SELECT 'bandit', 'townsperson', 0
    UNION ALL SELECT 'beldonnas_league', 'followers_of_lord_nyax', 0
    UNION ALL SELECT 'beldonnas_league', 'lost_aqualish', 0
    UNION ALL SELECT 'beldonnas_league', 'corsec', 1
    UNION ALL SELECT 'binayre', 'fed_dub', 0
    UNION ALL SELECT 'binayre', 'aakuans', 0
    UNION ALL SELECT 'binayre', 'corsec', 0
    UNION ALL SELECT 'bloodrazor', 'canyon_corsair', 0
    UNION ALL SELECT 'bloodrazor', 'nym', 0
    UNION ALL SELECT 'borvo', 'gungan', 0
    UNION ALL SELECT 'borvo', 'trade_federation', 0
    UNION ALL SELECT 'borvo', 'jabba', 0
    UNION ALL SELECT 'canyon_corsair', 'bloodrazor', 0
    UNION ALL SELECT 'canyon_corsair', 'nym', 0
    UNION ALL SELECT 'cobral', 'restuss', 0
    UNION ALL SELECT 'cor_swoop', 'smashball', 0
    UNION ALL SELECT 'corsec', 'afarathu', 0
    UNION ALL SELECT 'corsec', 'followers_of_lord_nyax', 0
    UNION ALL SELECT 'corsec', 'monumenter', 0
    UNION ALL SELECT 'corsec', 'rogue_corsec', 0
    UNION ALL SELECT 'corsec', 'lost_aqualish', 0
    UNION ALL SELECT 'corsec', 'beldonnas_league', 1
    UNION ALL SELECT 'dantari_raiders', 'kunga_tribe', 0
    UNION ALL SELECT 'dantari_raiders', 'mokk_tribe', 0
    UNION ALL SELECT 'dantari_raiders', 'janta_tribe', 0
    UNION ALL SELECT 'desert_demon', 'swoop', 0
    UNION ALL SELECT 'donkuwah_tribe', 'gondula_tribe', 0
    UNION ALL SELECT 'donkuwah_tribe', 'panshee_tribe', 0
    UNION ALL SELECT 'drall', 'corsec', 0
    UNION ALL SELECT 'drall', 'fed_dub', 0
    UNION ALL SELECT 'endor_marauder', 'gondula_tribe', 0
    UNION ALL SELECT 'endor_marauder', 'panshee_tribe', 0
    UNION ALL SELECT 'fed_dub', 'liberation_party', 0
    UNION ALL SELECT 'fed_dub', 'binayre', 0
    UNION ALL SELECT 'fed_dub', 'lost_aqualish', 0
    UNION ALL SELECT 'fed_dub', 'drall', 0
    UNION ALL SELECT 'flail', 'hidden_daggers', 0
    UNION ALL SELECT 'followers_of_lord_nyax', 'corsec', 0
    UNION ALL SELECT 'followers_of_lord_nyax', 'beldonnas_league', 0
    UNION ALL SELECT 'fs_villager', 'sith_shadow', 0
    UNION ALL SELECT 'garyn', 'restuss', 0
    UNION ALL SELECT 'gondula_tribe', 'donkuwah_tribe', 0
    UNION ALL SELECT 'gondula_tribe', 'korga_tribe', 0
    UNION ALL SELECT 'gondula_tribe', 'pubam', 0
    UNION ALL SELECT 'gondula_tribe', 'endor_marauder', 0
    UNION ALL SELECT 'gondula_tribe', 'panshee_tribe', 1
    UNION ALL SELECT 'gungan', 'plasma_thief', 0
    UNION ALL SELECT 'gungan', 'swamp_rat', 0
    UNION ALL SELECT 'gungan', 'borvo', 0
    UNION ALL SELECT 'hidden_daggers', 'corsec', 0
    UNION ALL SELECT 'hidden_daggers', 'beldonnas_league', 0
    UNION ALL SELECT 'hidden_daggers', 'flail', 0
    UNION ALL SELECT 'hidden_daggers', 'rogue_corsec', 1
    UNION ALL SELECT 'hutt', 'naboo_security_force', 0
    UNION ALL SELECT 'hutt', 'nym', 0
    UNION ALL SELECT 'hutt', 'imperial', 0
    UNION ALL SELECT 'hutt', 'corsec', 0
    UNION ALL SELECT 'hutt', 'narmle', 0
    UNION ALL SELECT 'hutt', 'jabba', 1
    UNION ALL SELECT 'hutt', 'borvo', 1
    UNION ALL SELECT 'imperial', 'rebel', 0
    UNION ALL SELECT 'jabba', 'valarian', 0
    UNION ALL SELECT 'jabba', 'borvo', 0
    UNION ALL SELECT 'jabba', 'hutt', 1
    UNION ALL SELECT 'janta_tribe', 'kunga_tribe', 0
    UNION ALL SELECT 'janta_tribe', 'dantari_raiders', 0
    UNION ALL SELECT 'jawa', 'tusken_raider', 0
    UNION ALL SELECT 'kobola', 'narmle', 0
    UNION ALL SELECT 'kobola', 'spice_collective', 0
    UNION ALL SELECT 'korga_tribe', 'gondula_tribe', 0
    UNION ALL SELECT 'korga_tribe', 'panshee_tribe', 0
    UNION ALL SELECT 'kunga_tribe', 'mokk_tribe', 0
    UNION ALL SELECT 'kunga_tribe', 'dantari_raiders', 0
    UNION ALL SELECT 'liberation_party', 'fed_dub', 0
    UNION ALL SELECT 'liberation_party', 'corsec', 0
    UNION ALL SELECT 'lok_mercenaries', 'bloodrazor', 0
    UNION ALL SELECT 'lok_mercenaries', 'canyon_corsair', 0
    UNION ALL SELECT 'lost_aqualish', 'beldonnas_league', 0
    UNION ALL SELECT 'lost_aqualish', 'fed_dub', 0
    UNION ALL SELECT 'lost_aqualish', 'corsec', 0
    UNION ALL SELECT 'meatlump', 'corsec', 0
    UNION ALL SELECT 'meatlump', 'rogue_corsec', 0
    UNION ALL SELECT 'meatlump', 'beldonnas_league', 0
    UNION ALL SELECT 'mokk_tribe', 'janta_tribe', 0
    UNION ALL SELECT 'mokk_tribe', 'dantari_raiders', 0
    UNION ALL SELECT 'monumenter', 'corsec', 0
    UNION ALL SELECT 'monumenter', 'beldonnas_league', 0
    UNION ALL SELECT 'naboo', 'borvo', 0
    UNION ALL SELECT 'naboo_pirate', 'naboo_security_force', 0
    UNION ALL SELECT 'naboo_security_force', 'borvo', 0
    UNION ALL SELECT 'naboo_security_force', 'naboo_pirate', 0
    UNION ALL SELECT 'naboo_security_force', 'plasma_thief', 0
    UNION ALL SELECT 'naboo_security_force', 'swamp_rat', 0
    UNION ALL SELECT 'naboo_security_force', 'trade_federation', 0
    UNION ALL SELECT 'narmle', 'spice_collective', 0
    UNION ALL SELECT 'narmle', 'kobola', 0
    UNION ALL SELECT 'narmle', 'restuss', 1
    UNION ALL SELECT 'nightsister', 'mtn_clan', 0
    UNION ALL SELECT 'nightsister', 'imperial', 0
    UNION ALL SELECT 'nym', 'bloodrazor', 0
    UNION ALL SELECT 'nym', 'canyon_corsair', 0
    UNION ALL SELECT 'olag_greck', 'corsec', 0
    UNION ALL SELECT 'olag_greck', 'beldonnas_league', 0
    UNION ALL SELECT 'panshee_tribe', 'donkuwah_tribe', 0
    UNION ALL SELECT 'panshee_tribe', 'korga_tribe', 0
    UNION ALL SELECT 'panshee_tribe', 'pubam', 0
    UNION ALL SELECT 'panshee_tribe', 'endor_marauder', 0
    UNION ALL SELECT 'panshee_tribe', 'gondula_tribe', 1
    UNION ALL SELECT 'plasma_thief', 'gungan', 0
    UNION ALL SELECT 'pubam', 'gondula_tribe', 0
    UNION ALL SELECT 'pubam', 'panshee_tribe', 0
    UNION ALL SELECT 'restuss', 'garyn', 0
    UNION ALL SELECT 'restuss', 'cobral', 0
    UNION ALL SELECT 'restuss', 'narmle', 1
    UNION ALL SELECT 'rogue_corsec', 'corsec', 0
    UNION ALL SELECT 'rogue_corsec', 'hidden_daggers', 1
    UNION ALL SELECT 'rorgungan', 'spice_collective', 0
    UNION ALL SELECT 'sif', 'rebel', 0
    UNION ALL SELECT 'sif', 'imperial', 0
    UNION ALL SELECT 'sif', 'hutt', 1
    UNION ALL SELECT 'mtn_clan', 'nightsister', 0
    UNION ALL SELECT 'sith_shadow', 'fs_villager', 0
    UNION ALL SELECT 'sith_shadow', 'rebel', 1
    UNION ALL SELECT 'sith_shadow', 'imperial', 1
    UNION ALL SELECT 'sith_shadow_nonaggro', 'fs_villager', 0
    UNION ALL SELECT 'sith_shadow_nonaggro', 'rebel', 1
    UNION ALL SELECT 'sith_shadow_nonaggro', 'imperial', 1
    UNION ALL SELECT 'smashball', 'corsec', 0
    UNION ALL SELECT 'smashball', 'cor_swoop', 0
    UNION ALL SELECT 'spice_collective', 'narmle', 0
    UNION ALL SELECT 'spice_collective', 'rorgungan', 0
    UNION ALL SELECT 'spice_collective', 'kobola', 0
    UNION ALL SELECT 'spider_nightsister', 'mtn_clan', 0
    UNION ALL SELECT 'swamp_rat', 'gungan', 0
    UNION ALL SELECT 'swoop', 'desert_demon', 0
    UNION ALL SELECT 'thug', 'townsperson', 0
    UNION ALL SELECT 'townsperson', 'thug', 0
    UNION ALL SELECT 'townsperson', 'bandit', 0
    UNION ALL SELECT 'townsperson', 'rebel', 1
    UNION ALL SELECT 'townsperson', 'imperial', 1
    UNION ALL SELECT 'trade_federation', 'borvo', 0
    UNION ALL SELECT 'trade_federation', 'naboo_security_force', 0
    UNION ALL SELECT 'tusken_raider', 'jawa', 0
    UNION ALL SELECT 'tusken_raider', 'alkhara', 0
    UNION ALL SELECT 'valarian', 'jabba', 0
  ) r INNER JOIN swganh.faction f ON (f.name = CONVERT(r.name USING utf8) COLLATE utf8_general_ci)
      INNER JOIN swganh.faction o ON (o.name = CONVERT(r.other USING utf8) COLLATE utf8_general_ci);

-- Twenty of Jabba's thugs stood as townspeople at the western wall of Mos Eisley,
-- half of all in the towns of Tatooine and nobody else among them, where later
-- quests send players to fight a gang ("Respect", 3183 -4786). They are five
-- groups now, as in the camps (lairs 3111): peaceful until somebody attacks them
-- or is hated by Jabba's people. Reconstructed.
DELETE FROM swganh.persistent_npcs
  WHERE planet_id = 8 AND parentId = 0 AND stf_variable_id = 'jabba_thug' AND x BETWEEN 3150 AND 3205 AND z BETWEEN -4825 AND -4650;

INSERT IGNORE INTO swganh.lairs (id, creature_spawn_region, family, faction, lair_template, creature_group, count, spawn_x, spawn_y, spawn_z)
  SELECT v.id, l.creature_spawn_region, l.family, l.faction, l.lair_template, l.creature_group, 1, v.x, 0, v.z FROM (
    SELECT 30001 AS id, 3183 AS x, -4804 AS z UNION ALL SELECT 30002, 3180, -4774 UNION ALL SELECT 30003, 3164, -4739
    UNION ALL SELECT 30004, 3182, -4725 UNION ALL SELECT 30005, 3180, -4665
  ) v INNER JOIN swganh.lairs l ON (l.id = 3111);

INSERT INTO swganh.lair_attributes (id, lair_id, attribute_id, value, `order`)
  SELECT a.id, l.id, a.id,
         CASE a.name WHEN 'lair_fix_position' THEN '1' WHEN 'lair_creatures_max_spawn_distance' THEN '10'
                     WHEN 'lair_wave_size' THEN ELT(l.id - 30000, '4', '5', '3', '2', '6') ELSE v.value END, 0
  FROM swganh.lairs l INNER JOIN swganh.lair_attributes v ON (v.lair_id = 3111) INNER JOIN swganh.attributes a ON (a.id = v.attribute_id)
  WHERE l.id BETWEEN 30001 AND 30005 AND a.name NOT IN ('lair_building', 'lair_min_city_distance', 'lair_max_city_distance')
    AND NOT EXISTS (SELECT 1 FROM swganh.lair_attributes h WHERE h.lair_id = l.id AND h.attribute_id = a.id);
