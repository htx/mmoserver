-- Player cities and their politicians (docs/CITIES.md): the cities, their citizens, what belongs to them, their treasuries, and the numbers of the rules. Only the
-- ChatServer changes a city; what the zones and other functions add to a treasury are new lines of city_ledger, so that they never wait for each other.
-- Times are seconds since 1970, 0 for none.
--
-- Run it together with the new ConnectionServer, ChatServer and ZoneServers. New ones without the tables say so in their logs, and there are no cities. Older ones
-- run with it as before. Safe to run twice: settings that have been changed stay.
USE swganh;

CREATE TABLE IF NOT EXISTS city_settings (
  name VARCHAR(40) NOT NULL PRIMARY KEY,
  value BIGINT NOT NULL,
  source VARCHAR(255) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8;
INSERT IGNORE INTO city_settings (name, value, source) VALUES
  ('update_seconds', 604800, 'a week: official Advanced Guide to Player Cities; shorter for tests'),
  ('new_city_seconds', 86400, '24 hours for the first 10 citizens: client, city.stf new_city_body'),
  ('warned_seconds', 259200, '3 days for a city that has fallen below 10: client, city.stf city_invalid_body'),
  ('election_seconds', 1814400, 'three weeks: update notes 16 Nov 2004'),
  ('election_register_seconds', 1209600, 'the first two weeks of them: update notes 16 Nov 2004'),
  ('candidate_seconds', 86400, 'registering or not once in 24 hours: update notes 16 Nov 2004'),
  ('residence_seconds', 86400, 'a new residence once in 24 hours: swganh wiki, House Residence'),
  ('withdraw_seconds', 86400, 'client, city.stf withdraw_daily'),
  ('withdraw_least', 10000, 'client, city.stf withdraw_limits'),
  ('withdraw_most', 50000, 'client, city.stf withdraw_limits'),
  ('deposit_most', 10000000, 'Reconstructed, our own choice: credits at a time'),
  ('rights_seconds', 86400, 'client, city.stf rights_granted'),
  ('inactive_seconds', 3628800, 'six weeks: client, city.stf lost_inactive_citizen_body; publish 6'),
  ('invalid_seconds', 604800, 'a week until a structure that the rank does not support is removed: client, city.stf structure_invalid_body'),
  ('hall_distance', 1000, 'metres between city halls, and from the middle of a town: guide to player cities, official forums, 26 Feb 2005'),
  ('town_distance', 450, 'metres from the edge of a town, so that no city ever reaches into it: Advanced Guide, "a city cannot be placed such that its max possible radius might overlap"; the number is that of rank 5'),
  ('garage_distance', 200, 'metres between garages: publish 7'),
  ('garage_range', 64, 'metres: publish 7'),
  ('repair_price', 1, 'Reconstructed, our own choice: credits for each point of a vehicle''s condition, at any garage'),
  ('decoration_distance', 8, 'Reconstructed, our own choice: metres from a structure; the client only says "too close"'),
  ('civic_per_rank', 6, 'publish 5: 1 + 6 for each rank'),
  ('civic_penalty', 75000, 'credits a week for each structure more: publish 5; client, city.stf busted_civic_cap_body'),
  ('decorations_per_rank', 10, 'Advanced Guide'),
  ('trainers_per_rank', 3, 'Reconstructed, our own choice: no source has a number'),
  ('terminals_per_rank', 5, 'Reconstructed, our own choice: no source has a number'),
  ('thing_price', 1000, 'client, city.stf job_d, trainer_d'),
  ('thing_upkeep', 1500, 'guide to player cities, official forums, 26 Feb 2005'),
  ('registration_upkeep', 5000, 'client, city.stf register_d'),
  ('registration_rank', 3, 'publish 5; client, city.stf cant_register_rank'),
  ('tax_rank', 2, 'client, city.stf no_rank_taxes'),
  ('specialization_rank', 3, 'client, city.stf no_rank_spec'),
  ('specialization_seconds', 604800, 'client, city.stf city_specs_d: once a week'),
  ('decay_weeks', 4, 'Advanced Guide: a city decays in four weeks'),
  ('tax_most_income', 2000, 'client, city.stf set_tax_d_income'),
  ('tax_most_property', 50, 'client, city.stf set_tax_d_property'),
  ('tax_most_sales', 20, 'client, city.stf set_tax_d_sales'),
  ('tax_most_travel', 500, 'client, city.stf set_tax_d_travel; players told of 1000 in February 2005'),
  ('tax_most_garage', 30, 'client, city.stf set_tax_d_garage'),
  ('vote_experience', 300, 'for each vote: update notes 16 Nov 2004 (tripled); FAQ, official forums, 25 Feb 2005'),
  ('mayor_experience', 750, 'a week: update notes 16 Nov 2004'),
  ('bonus_sample_amount', 20, 'percent, Sample Rich: client, city.stf'),
  ('bonus_sample_chance', 10, 'percent, Sample Rich: client, city.stf'),
  ('bonus_assembly', 10, 'Manufacturing Center: client, city.stf'),
  ('bonus_experimentation', 15, 'Research Center: client, city.stf'),
  ('bonus_cloning', 20, 'percent less for clone data and insurance, Clone Lab: client, city.stf'),
  ('bonus_missions', 20, 'percent, Improved Job Market: Advanced Guide and players 2005; the client''s text says 15'),
  ('bonus_entertaining', 10, 'percent, Entertainment District: client, city.stf'),
  ('bonus_healing', 10, 'percent, Medical Center, also for enhancements: client, city.stf; guide of 26 Feb 2005'),
  ('bonus_defense', 50, 'points, for the militia of a Stronghold against players: client, city.stf');

CREATE TABLE IF NOT EXISTS city_ranks (
  city_rank TINYINT UNSIGNED NOT NULL PRIMARY KEY,
  citizens INT UNSIGNED NOT NULL,
  radius INT UNSIGNED NOT NULL COMMENT 'metres',
  upkeep INT UNSIGNED NOT NULL COMMENT 'credits a week for the hall'
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COMMENT='Advanced Guide; update notes 20 Nov 2003; guide to player cities, official forums, 26 Feb 2005';
INSERT IGNORE INTO city_ranks (city_rank, citizens, radius, upkeep) VALUES (1, 10, 150, 35000), (2, 20, 200, 60000), (3, 35, 300, 85000), (4, 55, 400, 110000), (5, 85, 450, 135000);

CREATE TABLE IF NOT EXISTS city_planets (
  planet_id INT UNSIGNED NOT NULL PRIMARY KEY,
  most INT UNSIGNED NOT NULL COMMENT 'cities',
  most_rank3 INT UNSIGNED NOT NULL COMMENT 'of them at rank 3 or above',
  most_rank4 INT UNSIGNED NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COMMENT='publish 5; no cities on the other planets';
INSERT IGNORE INTO city_planets (planet_id, most, most_rank3, most_rank4) VALUES
  (0, 20, 15, 10), (5, 20, 15, 10), (8, 20, 15, 10), (1, 50, 30, 20), (4, 50, 30, 20), (6, 50, 30, 20), (7, 50, 30, 20);

-- The names are those of the client's texts and abilities (city_spec_<name>). The two that join others are in the client, and in the guide for master politicians; no
-- skill gives them in publish 14, so nobody can choose them.
CREATE TABLE IF NOT EXISTS city_specializations (
  name VARCHAR(24) NOT NULL PRIMARY KEY,
  upkeep INT UNSIGNED NOT NULL,
  place TINYINT UNSIGNED NOT NULL COMMENT 'in the list',
  joins VARCHAR(64) NOT NULL DEFAULT '' COMMENT 'the others whose bonuses it has'
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COMMENT='Advanced Guide; guide to player cities, official forums, 26 Feb 2005';
INSERT IGNORE INTO city_specializations (name, upkeep, place, joins) VALUES
  ('sample_rich', 70000, 1, ''), ('industry', 50000, 2, ''), ('research', 125000, 3, ''), ('cloning', 80000, 4, ''), ('missions', 80000, 5, ''),
  ('entertainer', 80000, 6, ''), ('doctor', 80000, 7, ''), ('stronghold', 150000, 8, ''),
  ('master_manufacturing', 200000, 9, 'industry research'), ('master_healing', 175000, 10, 'doctor entertainer');

-- What can only stand in a city. civic: the mayor's to place, paid by the treasury; the others are players'.
CREATE TABLE IF NOT EXISTS city_structure_kinds (
  structure_type INT UNSIGNED NOT NULL PRIMARY KEY COMMENT 'structure_type_data.type',
  kind VARCHAR(16) NOT NULL COMMENT 'as in private_place_<kind> of skillmods',
  civic TINYINT UNSIGNED NOT NULL,
  city_rank TINYINT UNSIGNED NOT NULL,
  mod_name VARCHAR(40) NOT NULL COMMENT 'the skill mod that allows to place it',
  refusal VARCHAR(40) NOT NULL COMMENT 'client, player_structure.stf: for who has not learned it',
  upkeep INT UNSIGNED NOT NULL COMMENT 'credits a week from the treasury',
  single TINYINT UNSIGNED NOT NULL COMMENT 'one a city'
) ENGINE=InnoDB DEFAULT CHARSET=utf8;
INSERT INTO city_structure_kinds (structure_type, kind, civic, city_rank, mod_name, refusal, upkeep, single)
  SELECT t.type, k.kind, k.civic, k.city_rank, CONCAT('private_place_', k.kind), CONCAT('place_', k.kind), k.upkeep, k.single
  FROM structure_type_data t INNER JOIN (
    SELECT 'cityhall' AS kind, '%/player/city/shared_cityhall_%' AS model, 1 AS civic, 1 AS city_rank, 0 AS upkeep, 1 AS single
    UNION SELECT 'bank', '%/player/city/shared_bank_%', 1, 2, 1500, 0
    UNION SELECT 'garage', '%/player/shared_player_garage_%', 1, 2, 20000, 0
    UNION SELECT 'cloning', '%/player/city/shared_cloning_%', 1, 3, 20000, 1
    UNION SELECT 'shuttleport', '%/player/city/shared_shuttleport_%', 1, 4, 25000, 1
    UNION SELECT 'small_garden', '%/player/city/shared_garden_%_sml_%', 1, 1, 10000, 0
    UNION SELECT 'medium_garden', '%/player/city/shared_garden_%_med_%', 1, 2, 20000, 0
    UNION SELECT 'large_garden', '%/player/city/shared_garden_%_lrg_%', 1, 3, 30000, 0
    UNION SELECT 'cantina', '%/player/city/shared_cantina_%', 0, 2, 0, 0
    UNION SELECT 'hospital', '%/player/city/shared_hospital_%', 0, 3, 0, 0
    UNION SELECT 'theater', '%/player/city/shared_theater_%', 0, 4, 0, 0) k ON (t.object_string LIKE k.model)
  WHERE NOT EXISTS (SELECT 1 FROM city_structure_kinds c WHERE c.structure_type = t.type);
-- "Gardens themed from Dathomir, Dantooine, and Endor require the 'Place Exotic Garden' ability, but are ranked like other gardens"
UPDATE city_structure_kinds k INNER JOIN structure_type_data t ON (t.type = k.structure_type) SET k.mod_name = 'private_place_exotic_garden', k.refusal = 'place_exotic_garden'
  WHERE t.object_string REGEXP 'garden_(dantooine|dathomir|endor)_';

-- Mission terminals, trainers and decorations.
CREATE TABLE IF NOT EXISTS city_things (
  id INT UNSIGNED NOT NULL PRIMARY KEY,
  kind TINYINT UNSIGNED NOT NULL COMMENT '1 mission terminal, 2 trainer, 3 decoration',
  text_key VARCHAR(40) NOT NULL COMMENT 'client, city.stf (decorations: their own name)',
  ability VARCHAR(40) NOT NULL DEFAULT '' COMMENT 'what the mayor has to know besides the command',
  what INT UNSIGNED NOT NULL DEFAULT 0 COMMENT 'terminal_types.id, or item_types.id of a decoration',
  model VARCHAR(128) NOT NULL DEFAULT '' COMMENT 'of a trainer',
  name VARCHAR(64) NOT NULL DEFAULT '' COMMENT 'of a trainer: mob/creature_names',
  conversation INT UNSIGNED NOT NULL DEFAULT 0 COMMENT 'of a trainer',
  place INT UNSIGNED NOT NULL COMMENT 'in the list'
) ENGINE=InnoDB DEFAULT CHARSET=utf8;
INSERT IGNORE INTO city_things (id, kind, text_key, ability, what, place) VALUES
  (1, 1, 'mt_generic', '', 1, 1), (2, 1, 'mt_artisan', '', 12, 2), (3, 1, 'mt_entertainer', '', 11, 3), (4, 1, 'mt_scout', '', 10, 4), (5, 1, 'mt_bounty', '', 6, 5),
  (6, 1, 'mt_bounty_droid', '', 20, 6), (7, 1, 'mt_rebel', 'place_faction_terminal', 4, 7), (8, 1, 'mt_imperial', 'place_faction_terminal', 8, 8);
-- The trainers look and talk as the first of their kind in the towns.
INSERT IGNORE INTO city_things (id, kind, text_key, ability, what, model, name, conversation, place)
  SELECT 100 + a.value, 2, CONCAT('st_', SUBSTRING(n.stf_variable_id, 9)), '', 0, n.type, n.stf_variable_id, a.value, a.value
  FROM persistent_npcs n INNER JOIN persistent_npc_attributes a ON (a.npc_id = n.id) INNER JOIN attributes t ON (t.id = a.attribute_id AND t.name = 'base_conversation')
  INNER JOIN (SELECT MIN(id) AS id FROM persistent_npcs WHERE family = 1 AND stf_file_id = 'mob/creature_names' AND stf_variable_id LIKE 'trainer\_%' GROUP BY stf_variable_id) first
    ON (first.id = n.id);
INSERT IGNORE INTO city_things (id, kind, text_key, ability, what, place)
  SELECT 1000 + i.id, 3, i.stf_name, IF(i.object_string LIKE '%/shared_fountain_%', 'place_fountain', IF(i.object_string LIKE '%/shared_statue_%', 'place_statue', 'place_streetlamp')), i.id, i.id
  FROM item_types i WHERE i.object_string LIKE 'object/tangible/furniture/city/shared_%' AND i.object_string NOT LIKE '%/shared_city_furniture.iff';

--

CREATE TABLE IF NOT EXISTS player_cities (
  id INT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
  version INT UNSIGNED NOT NULL DEFAULT 1 COMMENT 'one more with each change: a zone that has missed one sees it by this',
  name VARCHAR(40) NOT NULL,
  planet_id INT UNSIGNED NOT NULL,
  hall BIGINT UNSIGNED NOT NULL COMMENT 'structures',
  x FLOAT NOT NULL,
  z FLOAT NOT NULL,
  mayor BIGINT UNSIGNED NOT NULL COMMENT 'characters',
  founder VARCHAR(66) NOT NULL DEFAULT '' COMMENT 'the name he had',
  founded BIGINT UNSIGNED NOT NULL,
  city_rank TINYINT UNSIGNED NOT NULL DEFAULT 1,
  state TINYINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '0 waits for its first citizens, 1 valid, 2 fallen below the least number of them',
  due BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT 'when one with state 0 or 2 is looked at',
  next_update BIGINT UNSIGNED NOT NULL,
  election_start BIGINT UNSIGNED NOT NULL,
  election_end BIGINT UNSIGNED NOT NULL,
  treasury BIGINT NOT NULL DEFAULT 0 COMMENT 'without the lines of city_ledger that are not counted yet',
  income_tax INT UNSIGNED NOT NULL DEFAULT 0 COMMENT 'credits a week',
  property_tax INT UNSIGNED NOT NULL DEFAULT 0 COMMENT 'percent',
  sales_tax INT UNSIGNED NOT NULL DEFAULT 0 COMMENT 'percent',
  travel_fee INT UNSIGNED NOT NULL DEFAULT 0 COMMENT 'credits',
  garage_fee INT UNSIGNED NOT NULL DEFAULT 0 COMMENT 'percent',
  specialization VARCHAR(24) NOT NULL DEFAULT '',
  specialization_set BIGINT UNSIGNED NOT NULL DEFAULT 0,
  registered TINYINT UNSIGNED NOT NULL DEFAULT 0 COMMENT 'on the planetary map',
  zoned TINYINT UNSIGNED NOT NULL DEFAULT 0 COMMENT 'only who has been granted rights may build',
  withdrawn BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT 'the last time',
  UNIQUE KEY player_cities_name (planet_id, name),
  UNIQUE KEY player_cities_hall (hall)
) ENGINE=InnoDB AUTO_INCREMENT=101 DEFAULT CHARSET=utf8;

-- One city a character.
CREATE TABLE IF NOT EXISTS city_citizens (
  character_id BIGINT UNSIGNED NOT NULL PRIMARY KEY,
  city_id INT UNSIGNED NOT NULL,
  joined BIGINT UNSIGNED NOT NULL,
  last_seen BIGINT UNSIGNED NOT NULL COMMENT 'the last login',
  militia TINYINT UNSIGNED NOT NULL DEFAULT 0,
  candidate TINYINT UNSIGNED NOT NULL DEFAULT 0 COMMENT 'runs for mayor',
  candidate_changed BIGINT UNSIGNED NOT NULL DEFAULT 0,
  vote BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT 'for whom, 0: nobody',
  KEY city_citizens_city (city_id),
  CONSTRAINT fk_city_citizens_city FOREIGN KEY (city_id) REFERENCES player_cities (id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

CREATE TABLE IF NOT EXISTS city_bans (
  city_id INT UNSIGNED NOT NULL,
  character_id BIGINT UNSIGNED NOT NULL,
  PRIMARY KEY (city_id, character_id),
  CONSTRAINT fk_city_bans_city FOREIGN KEY (city_id) REFERENCES player_cities (id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

CREATE TABLE IF NOT EXISTS city_rights (
  city_id INT UNSIGNED NOT NULL,
  character_id BIGINT UNSIGNED NOT NULL,
  until BIGINT UNSIGNED NOT NULL,
  PRIMARY KEY (city_id, character_id),
  CONSTRAINT fk_city_rights_city FOREIGN KEY (city_id) REFERENCES player_cities (id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COMMENT='who may build in a zoned city';

-- Every structure within a city, once the city knows it. civic: its own.
CREATE TABLE IF NOT EXISTS city_structures (
  structure_id BIGINT UNSIGNED NOT NULL PRIMARY KEY,
  city_id INT UNSIGNED NOT NULL,
  civic TINYINT UNSIGNED NOT NULL,
  invalid_since BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT 'the city is too small for it since then',
  KEY city_structures_city (city_id, civic),
  CONSTRAINT fk_city_structures_city FOREIGN KEY (city_id) REFERENCES player_cities (id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

-- The mission terminals, trainers and decorations that stand in a city.
CREATE TABLE IF NOT EXISTS city_objects (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
  city_id INT UNSIGNED NOT NULL,
  thing INT UNSIGNED NOT NULL COMMENT 'city_things',
  object_id BIGINT UNSIGNED NOT NULL COMMENT 'terminals, persistent_npcs or items',
  cell_id BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT 'structure_cells; 0: outdoors',
  x FLOAT NOT NULL,
  y FLOAT NOT NULL,
  z FLOAT NOT NULL,
  oy FLOAT NOT NULL,
  ow FLOAT NOT NULL,
  placed BIGINT UNSIGNED NOT NULL,
  KEY city_objects_city (city_id),
  CONSTRAINT fk_city_objects_city FOREIGN KEY (city_id) REFERENCES player_cities (id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

-- What a treasury got and spent. Lines that the treasury hasn't counted yet have counted = 0.
CREATE TABLE IF NOT EXISTS city_ledger (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
  city_id INT UNSIGNED NOT NULL,
  kind VARCHAR(16) NOT NULL COMMENT 'deposit, income, property, sales, travel, garage; withdraw, upkeep, place',
  credits BIGINT NOT NULL,
  character_id BIGINT UNSIGNED NOT NULL DEFAULT 0,
  written TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  counted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '0 not yet; else the count it was in, 1 for what was spent',
  note VARCHAR(255) NOT NULL DEFAULT '',
  KEY city_ledger_city (city_id, counted)
) ENGINE=InnoDB AUTO_INCREMENT=1000 DEFAULT CHARSET=utf8;

-- Where somebody has declared his residence: a house of his own, or the hall of the city he is or was mayor of. For everybody, in a city or not.
CREATE TABLE IF NOT EXISTS character_residences (
  character_id BIGINT UNSIGNED NOT NULL PRIMARY KEY,
  structure_id BIGINT UNSIGNED NOT NULL,
  planet_id INT UNSIGNED NOT NULL,
  x FLOAT NOT NULL,
  y FLOAT NOT NULL,
  z FLOAT NOT NULL,
  declared BIGINT UNSIGNED NOT NULL COMMENT '0: he may choose another one at once',
  KEY character_residences_structure (structure_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

-- Experience from what happens without the player, for votes, a term as mayor, vendors: his zone gives it to him when he is there.
CREATE TABLE IF NOT EXISTS character_experience_due (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
  character_id BIGINT UNSIGNED NOT NULL,
  xp_id INT UNSIGNED NOT NULL,
  amount INT NOT NULL,
  KEY character_experience_due_character (character_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

-- What stands at a structure of the city, from its middle and turned with it. The places were read from the client's models; which corner is reconstructed (only the
-- gardens' "front, right corner" is told, in the Advanced Guide), and the shuttle stands as in the towns.
CREATE TABLE IF NOT EXISTS city_fixtures (
  id INT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
  kind VARCHAR(16) NOT NULL COMMENT 'city_structure_kinds.kind',
  fixture VARCHAR(16) NOT NULL COMMENT 'structure, bank, ticket, collector, shuttle, arrival, clone',
  cell TINYINT NOT NULL DEFAULT -1 COMMENT 'from the first cell; -1: outdoors',
  x FLOAT NOT NULL,
  y FLOAT NOT NULL,
  z FLOAT NOT NULL,
  heading FLOAT NOT NULL COMMENT 'degrees',
  UNIQUE KEY city_fixtures_place (kind, fixture, x, z)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;
INSERT IGNORE INTO city_fixtures (kind, fixture, cell, x, y, z, heading) VALUES
  ('bank', 'bank', -1, 0, 0.32, 1.4, 0), ('bank', 'bank', -1, 1.4, 0.32, 0, 90), ('bank', 'bank', -1, 0, 0.32, -1.4, 180), ('bank', 'bank', -1, -1.4, 0.32, 0, 270),
  ('bank', 'structure', -1, -1.9, 0.32, 1.9, 315),
  ('garage', 'structure', -1, -3.2, 1, 3.5, 90),
  ('small_garden', 'structure', -1, -5.8, 0.13, 5.8, 315), ('medium_garden', 'structure', -1, -12, 0.16, 12, 315), ('large_garden', 'structure', -1, -14.6, 0.71, 14.6, 315),
  ('shuttleport', 'shuttle', -1, 0, 0.91, 0, 270), ('shuttleport', 'collector', -1, 4.4, 0.91, 12.6, 0), ('shuttleport', 'ticket', -1, -4.4, 0.91, 12.6, 0),
  ('shuttleport', 'structure', -1, -9, 0.91, 6, 90), ('shuttleport', 'arrival', -1, 0, 0.91, 10, 0),
  ('cloning', 'clone', 3, -9, -2.5, 5.5, 180), ('cloning', 'clone', 3, -11, -2.5, 5.5, 180), ('cloning', 'clone', 3, -7, -2.5, 5.5, 180), ('cloning', 'clone', 3, -9, -2.5, 0.5, 0);

-- The names of two theaters' deeds were each other's.
UPDATE item_types i SET i.stf_name = IF(i.object_string LIKE '%/shared_theater_naboo_deed.iff', 'naboo_theater_deed', 'tatooine_theater_deed')
  WHERE i.object_string IN ('object/tangible/deed/city_deed/shared_theater_naboo_deed.iff', 'object/tangible/deed/city_deed/shared_theater_tatooine_deed.iff');

-- The client has the names of these two in another file.
UPDATE terminal_types t SET t.file = 'terminal_name' WHERE t.object_string IN ('object/tangible/terminal/shared_terminal_city.iff', 'object/tangible/terminal/shared_terminal_city_vote.iff');

-- A mail to "citizens" goes to all of a city.
INSERT INTO name_reserved (name) SELECT 'citizens' FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM name_reserved r WHERE r.name = 'citizens');

DROP FUNCTION IF EXISTS sf_CityCount;
DROP FUNCTION IF EXISTS sf_CityPay;
DROP FUNCTION IF EXISTS sf_CityDeposit;
DROP FUNCTION IF EXISTS sf_CityWithdraw;
DROP FUNCTION IF EXISTS sf_CityIncomeTax;
DROP FUNCTION IF EXISTS sf_CityStructureEnd;
DROP FUNCTION IF EXISTS sf_CityResidence;
DROP FUNCTION IF EXISTS sf_CityPlace;
DROP FUNCTION IF EXISTS sf_CityTakeAway;
DROP FUNCTION IF EXISTS sf_CitySalesTax;

DELIMITER $$

-- Counts the lines of the ledger that are new, and returns the treasury. Only the ChatServer calls this one and those that spend.
CREATE FUNCTION sf_CityCount(city INT UNSIGNED) RETURNS BIGINT(20) SQL SECURITY INVOKER
BEGIN
  DECLARE has BIGINT DEFAULT NULL;
  DECLARE mark BIGINT UNSIGNED DEFAULT 0;
  DECLARE CONTINUE HANDLER FOR NOT FOUND BEGIN END;
  SELECT c.treasury INTO has FROM player_cities c WHERE c.id = city FOR UPDATE;
  IF has IS NULL THEN
    RETURN 0;
  END IF;
  -- Marked first and added up then: a line that is written meanwhile is either in both or in none. Only reads that lock before this, in the functions
  -- that call this one, too: a transaction that has read otherwise before can't change what has been written since (MariaDB 11.6 and later).
  SELECT IFNULL(MAX(l.id), 0) INTO mark FROM city_ledger l WHERE l.city_id = city AND l.counted = 0 FOR UPDATE;
  IF mark > 0 THEN
    UPDATE city_ledger l SET l.counted = mark WHERE l.city_id = city AND l.counted = 0;
    SELECT has + IFNULL(SUM(l.credits), 0) INTO has FROM city_ledger l WHERE l.city_id = city AND l.counted = mark;
    UPDATE player_cities c SET c.treasury = has WHERE c.id = city;
  END IF;
  RETURN has;
END $$

-- The city pays. Returns what is left, -1 if it hasn't so much.
CREATE FUNCTION sf_CityPay(city INT UNSIGNED, amount BIGINT(20), what VARCHAR(16), who BIGINT(20) UNSIGNED, why VARCHAR(255)) RETURNS BIGINT(20) SQL SECURITY INVOKER
BEGIN
  DECLARE has BIGINT DEFAULT sf_CityCount(city);
  IF amount IS NULL OR amount < 0 OR has < amount OR NOT EXISTS (SELECT 1 FROM player_cities c WHERE c.id = city) THEN
    RETURN -1;
  END IF;
  IF amount > 0 THEN
    INSERT INTO city_ledger (city_id, kind, credits, character_id, counted, note) VALUES (city, what, -amount, who, 1, why);
    UPDATE player_cities c SET c.treasury = has - amount WHERE c.id = city;
  END IF;
  RETURN has - amount;
END $$

-- Somebody gives credits, some of them cash, the rest from his bank. 1: done, 0: he hasn't so much, or there is no such city.
CREATE FUNCTION sf_CityDeposit(city INT UNSIGNED, who BIGINT(20) UNSIGNED, amount BIGINT(20), from_cash BIGINT(20)) RETURNS BIGINT(20) SQL SECURITY INVOKER
BEGIN
  DECLARE cash BIGINT DEFAULT NULL;
  DECLARE bank BIGINT DEFAULT NULL;
  DECLARE most BIGINT DEFAULT 0;
  DECLARE here INT UNSIGNED DEFAULT NULL;
  DECLARE CONTINUE HANDLER FOR NOT FOUND BEGIN END;
  SELECT i.credits INTO cash FROM inventories i WHERE i.id = who + 1 FOR UPDATE;
  SELECT b.credits INTO bank FROM banks b WHERE b.id = who + 4 FOR UPDATE;
  -- While the city counts he waits here, and not halfway into the ledger. Before anything is read without a lock (sf_CityCount).
  SELECT c.id INTO here FROM player_cities c WHERE c.id = city FOR UPDATE;
  SELECT s.value INTO most FROM city_settings s WHERE s.name = 'deposit_most';
  IF amount IS NULL OR from_cash IS NULL OR amount < 1 OR amount > most OR from_cash < 0 OR from_cash > amount OR cash IS NULL OR bank IS NULL
    OR cash < from_cash OR bank < amount - from_cash OR here IS NULL THEN
    RETURN 0;
  END IF;
  UPDATE inventories i SET i.credits = i.credits - from_cash WHERE i.id = who + 1;
  UPDATE banks b SET b.credits = b.credits - (amount - from_cash) WHERE b.id = who + 4;
  INSERT INTO city_ledger (city_id, kind, credits, character_id) VALUES (city, 'deposit', amount, who);
  RETURN 1;
END $$

-- The mayor takes credits into his bank. 1: done, -1 not the mayor, -2 not that much or little, -3 not yet again, -4 the treasury hasn't so much.
CREATE FUNCTION sf_CityWithdraw(city INT UNSIGNED, who BIGINT(20) UNSIGNED, amount BIGINT(20), clock BIGINT(20), why VARCHAR(255)) RETURNS BIGINT(20) SQL SECURITY INVOKER
BEGIN
  DECLARE leads BIGINT UNSIGNED DEFAULT NULL;
  DECLARE last_time BIGINT DEFAULT 0;
  DECLARE paid BIGINT DEFAULT 0;
  DECLARE CONTINUE HANDLER FOR NOT FOUND BEGIN END;
  SELECT b.credits INTO paid FROM banks b WHERE b.id = who + 4 FOR UPDATE;
  SELECT c.mayor, c.withdrawn INTO leads, last_time FROM player_cities c WHERE c.id = city FOR UPDATE;
  SELECT sf_CityCount(city) INTO paid;
  IF leads IS NULL OR leads <> who THEN
    RETURN -1;
  ELSEIF amount IS NULL OR amount < (SELECT s.value FROM city_settings s WHERE s.name = 'withdraw_least') OR amount > (SELECT s.value FROM city_settings s WHERE s.name = 'withdraw_most') THEN
    RETURN -2;
  ELSEIF last_time + (SELECT s.value FROM city_settings s WHERE s.name = 'withdraw_seconds') > clock THEN
    RETURN -3;
  ELSEIF sf_CityPay(city, amount, 'withdraw', who, why) < 0 THEN
    RETURN -4;
  END IF;
  UPDATE player_cities c SET c.withdrawn = clock WHERE c.id = city;
  SELECT sf_TradePay(who, amount) INTO paid;
  RETURN 1;
END $$

-- 1: a citizen has paid from his bank, 0: he hasn't so much.
CREATE FUNCTION sf_CityIncomeTax(city INT UNSIGNED, who BIGINT(20) UNSIGNED, amount BIGINT(20)) RETURNS BIGINT(20) SQL SECURITY INVOKER
BEGIN
  DECLARE bank BIGINT DEFAULT NULL;
  DECLARE CONTINUE HANDLER FOR NOT FOUND BEGIN END;
  SELECT b.credits INTO bank FROM banks b WHERE b.id = who + 4 FOR UPDATE;
  IF bank IS NULL OR bank < amount OR amount < 1 THEN
    RETURN 0;
  END IF;
  SELECT c.id INTO bank FROM player_cities c WHERE c.id = city FOR UPDATE;
  UPDATE banks b SET b.credits = b.credits - amount WHERE b.id = who + 4;
  INSERT INTO city_ledger (city_id, kind, credits, character_id) VALUES (city, 'income', amount, who);
  RETURN 1;
END $$

-- The sales tax on something at a vendor: added to its price.
CREATE FUNCTION sf_CitySalesTax(vendor BIGINT(20) UNSIGNED, price BIGINT(20)) RETURNS BIGINT(20) READS SQL DATA SQL SECURITY INVOKER
BEGIN
  DECLARE percent INT DEFAULT NULL;
  DECLARE CONTINUE HANDLER FOR NOT FOUND BEGIN END;
  SELECT c.sales_tax INTO percent FROM vendors v INNER JOIN city_structures s ON (s.structure_id = v.structure_id) INNER JOIN player_cities c ON (c.id = s.city_id) WHERE v.id = vendor;
  RETURN IF(IFNULL(percent, 0) = 0 OR price <= 0, 0, GREATEST(1, price * percent DIV 100));
END $$

-- A structure of a city is no more: with everything in it, or first its deed goes back to somebody (deed_to: a character, 0 nobody). Who is or was in it stands where
-- it was. 1: done, 0: there is none.
CREATE FUNCTION sf_CityStructureEnd(structure BIGINT(20) UNSIGNED, deed_to BIGINT(20) UNSIGNED) RETURNS BIGINT(20) SQL SECURITY INVOKER
BEGIN
  DECLARE px FLOAT DEFAULT NULL;
  DECLARE py FLOAT;
  DECLARE pz FLOAT;
  DECLARE vendor BIGINT(20) UNSIGNED DEFAULT NULL;
  DECLARE line BIGINT DEFAULT NULL;
  DECLARE found INT DEFAULT 1;
  DECLARE CONTINUE HANDLER FOR NOT FOUND BEGIN END;
  SELECT s.x, s.y, s.z INTO px, py, pz FROM structures s WHERE s.ID = structure FOR UPDATE;
  IF px IS NULL THEN
    DELETE FROM city_structures WHERE structure_id = structure;
    RETURN 0;
  END IF;
  UPDATE characters c INNER JOIN structure_cells k ON (k.id = c.parent_id) SET c.x = px, c.y = py, c.z = pz, c.parent_id = 0 WHERE k.parent_id = structure;

  -- vendors: as when their owners are evicted
  vendors_loop: LOOP
    SET vendor = NULL;
    SELECT v.id INTO vendor FROM vendors v WHERE v.structure_id = structure AND v.state < 3 LIMIT 1;
    IF vendor IS NULL THEN
      LEAVE vendors_loop;
    END IF;
    SELECT sf_VendorClose(vendor, 0, 1) INTO line;
    IF EXISTS (SELECT 1 FROM vendors v WHERE v.id = vendor AND v.state < 3) THEN
      UPDATE vendors v SET v.state = 3, v.structure_id = 0 WHERE v.id = vendor;
    END IF;
  END LOOP;

  UPDATE items i SET i.parent_id = deed_to + 1 WHERE deed_to > 0 AND i.parent_id = structure AND i.item_family = 15;

  -- things, and things in things
  DROP TEMPORARY TABLE IF EXISTS city_going;
  CREATE TEMPORARY TABLE city_going (id BIGINT UNSIGNED NOT NULL PRIMARY KEY, depth INT NOT NULL, KEY (depth)) ENGINE=MEMORY;
  INSERT IGNORE INTO city_going SELECT i.id, 1 FROM items i INNER JOIN structure_cells k ON (k.id = i.parent_id) WHERE k.parent_id = structure;
  INSERT IGNORE INTO city_going SELECT i.id, 1 FROM items i WHERE i.parent_id = structure AND i.item_family = 15;
  DELETE r FROM resource_containers r INNER JOIN structure_cells k ON (k.id = r.parent_id) WHERE k.parent_id = structure;
  WHILE found > 0 AND found < 10 DO
    INSERT IGNORE INTO city_going SELECT i.id, found + 1 FROM items i INNER JOIN city_going g ON (g.id = i.parent_id) WHERE g.depth = found;
    SET found = IF(ROW_COUNT() > 0, found + 1, 0);
  END WHILE;
  DELETE r FROM resource_containers r INNER JOIN city_going g ON (g.id = r.parent_id);
  DELETE i FROM items i INNER JOIN city_going g ON (g.id = i.id);
  DROP TEMPORARY TABLE city_going;

  DELETE t FROM terminals t INNER JOIN structure_cells k ON (k.id = t.parent_id) WHERE k.parent_id = structure;
  DELETE FROM structure_cells WHERE parent_id = structure;
  DELETE FROM structure_admin_data WHERE StructureID = structure;
  DELETE FROM structure_attributes WHERE structure_id = structure;
  DELETE FROM houses WHERE id = structure;
  DELETE FROM structures WHERE ID = structure;
  DELETE FROM city_structures WHERE structure_id = structure;
  RETURN 1;
END $$

-- He declares a structure his residence. 1: done; 0: it isn't his; -1: not yet, he has changed it too lately; -2: it is already.
CREATE FUNCTION sf_CityResidence(who BIGINT(20) UNSIGNED, structure BIGINT(20) UNSIGNED, clock BIGINT(20), at_once TINYINT) RETURNS BIGINT(20) SQL SECURITY INVOKER
BEGIN
  DECLARE has BIGINT UNSIGNED DEFAULT NULL;
  DECLARE since BIGINT DEFAULT 0;
  DECLARE CONTINUE HANDLER FOR NOT FOUND BEGIN END;
  IF NOT EXISTS (SELECT 1 FROM structures s INNER JOIN houses h ON (h.id = s.ID) WHERE s.ID = structure AND s.owner = who) THEN
    RETURN 0;
  END IF;
  -- one in a house that is gone or somebody else's by now counts for nothing
  SELECT r.structure_id, r.declared INTO has, since FROM character_residences r INNER JOIN structures s ON (s.ID = r.structure_id) WHERE r.character_id = who FOR UPDATE;
  IF has = structure THEN
    RETURN -2;
  ELSEIF has IS NOT NULL AND at_once = 0 AND since + (SELECT s.value FROM city_settings s WHERE s.name = 'residence_seconds') > clock THEN
    RETURN -1;
  END IF;
  INSERT INTO character_residences (character_id, structure_id, planet_id, x, y, z, declared)
    SELECT who, s.ID, s.zone, s.x, s.y, s.z, clock FROM structures s WHERE s.ID = structure
    ON DUPLICATE KEY UPDATE structure_id = VALUES(structure_id), planet_id = VALUES(planet_id), x = VALUES(x), y = VALUES(y), z = VALUES(z), declared = VALUES(declared);
  RETURN 1;
END $$

-- A terminal, trainer or decoration for the city, paid from its treasury. item: the decoration, which has to be in the mayor's inventory.
-- Returns the line in city_objects; -1 the treasury hasn't so much, -2 there is no such thing.
CREATE FUNCTION sf_CityPlace(city INT UNSIGNED, which INT UNSIGNED, who BIGINT(20) UNSIGNED, item BIGINT(20) UNSIGNED, cell BIGINT(20) UNSIGNED,
  px FLOAT, py FLOAT, pz FLOAT, dy FLOAT, dw FLOAT, clock BIGINT(20)) RETURNS BIGINT(20) SQL SECURITY INVOKER
BEGIN
  DECLARE sort INT DEFAULT NULL;
  DECLARE is_what INT UNSIGNED DEFAULT 0;
  DECLARE line BIGINT UNSIGNED;
  DECLARE thing_id BIGINT UNSIGNED DEFAULT 0;
  DECLARE CONTINUE HANDLER FOR NOT FOUND BEGIN END;
  SELECT sf_CityCount(city) INTO line;
  SELECT t.kind, t.what INTO sort, is_what FROM city_things t WHERE t.id = which;
  IF sort IS NULL OR (sort = 3 AND NOT EXISTS (SELECT 1 FROM items i WHERE i.id = item AND i.parent_id = who + 1 AND i.item_type = is_what)) THEN
    RETURN -2;
  ELSEIF sf_CityPay(city, (SELECT s.value FROM city_settings s WHERE s.name = 'thing_price'), 'place', who, '') < 0 THEN
    RETURN -1;
  END IF;
  INSERT INTO city_objects (city_id, thing, object_id, cell_id, x, y, z, oy, ow, placed) VALUES (city, which, item, cell, px, py, pz, dy, dw, clock);
  SET line = LAST_INSERT_ID();
  -- on no planet: the zone puts them up with the city, not with what the towns have
  IF sort = 1 THEN
    INSERT INTO terminals (parent_id, terminal_type, oX, oY, oZ, oW, x, y, z, planet_id) VALUES (0, is_what, 0, dy, 0, dw, px, py, pz, 99);
    SET thing_id = LAST_INSERT_ID();
  ELSEIF sort = 2 THEN
    SET thing_id = 47700000000 + line;
    INSERT INTO persistent_npcs (id, parentId, family, type, firstName, lastName, faction, oX, oY, oZ, oW, x, y, z, planet_id, stf_variable_id, stf_file_id)
      SELECT thing_id, 0, 1, t.model, '', '', 1, 0, dy, 0, dw, px, py, pz, 99, t.name, 'mob/creature_names' FROM city_things t WHERE t.id = which;
    INSERT INTO persistent_npc_attributes (npc_id, attribute_id, value, `order`)
      SELECT thing_id, a.id, t.conversation, 0 FROM city_things t INNER JOIN attributes a ON (a.name = 'base_conversation') WHERE t.id = which;
  ELSE
    SET thing_id = item;
    UPDATE items i INNER JOIN player_cities c ON (c.id = city) SET i.parent_id = c.hall WHERE i.id = item;
  END IF;
  UPDATE city_objects o SET o.object_id = thing_id WHERE o.id = line;
  RETURN line;
END $$

-- It is gone from the city: a decoration into somebody's inventory, or with everything (back_to = 0). 1: done.
CREATE FUNCTION sf_CityTakeAway(line BIGINT(20) UNSIGNED, back_to BIGINT(20) UNSIGNED) RETURNS BIGINT(20) SQL SECURITY INVOKER
BEGIN
  DECLARE thing_id BIGINT UNSIGNED DEFAULT NULL;
  DECLARE sort INT DEFAULT NULL;
  DECLARE CONTINUE HANDLER FOR NOT FOUND BEGIN END;
  SELECT o.object_id, t.kind INTO thing_id, sort FROM city_objects o INNER JOIN city_things t ON (t.id = o.thing) WHERE o.id = line;
  IF thing_id IS NULL THEN
    RETURN 0;
  END IF;
  DELETE FROM city_objects WHERE id = line;
  IF sort = 1 THEN
    DELETE FROM terminals WHERE id = thing_id AND planet_id = 99;
  ELSEIF sort = 2 THEN
    DELETE FROM persistent_npcs WHERE id = thing_id AND planet_id = 99;
  ELSEIF back_to > 0 THEN
    UPDATE items i SET i.parent_id = back_to + 1 WHERE i.id = thing_id;
  ELSE
    DELETE FROM items WHERE id = thing_id;
  END IF;
  RETURN 1;
END $$

DELIMITER ;
-- ===== functions that were there before =====
-- As before, but for what a city adds; nothing changes where there is none.

-- Who is on duty where (/registerWithLocation): the place shows as manned on the planetary map while somebody is.
CREATE TABLE IF NOT EXISTS map_manned (
  character_id BIGINT UNSIGNED NOT NULL PRIMARY KEY,
  place_id BIGINT UNSIGNED NOT NULL COMMENT 'planetmap, or structures of a player city',
  planet_id INT UNSIGNED NOT NULL,
  KEY map_manned_place (place_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

DROP FUNCTION IF EXISTS sf_HarvesterUseMaintenance;
DROP FUNCTION IF EXISTS sf_TradeBuy;
DROP FUNCTION IF EXISTS sf_DefaultHouseCreate;
DROP PROCEDURE IF EXISTS sp_PlanetaryMapLocations;

DELIMITER $$

CREATE FUNCTION `sf_HarvesterUseMaintenance`(hID BIGINT(20)) RETURNS int(11) SQL SECURITY INVOKER
BEGIN

--
-- One hour's maintenance for a structure of any kind: the chat server runs
-- it hourly for every structure (houses, harvesters, factories...).
-- structure_type_data.maint_cost_wk is per week; the hour's charge is a
-- 168th of it (the status window shows the same rate). It took a 336th,
-- half the hour's charge, which rounded to nothing, and compared the pool
-- with the weekly rate (#39).
--
-- Returns 0 paid from the pool, 1 the pool ran out and the owner's bank
-- paid the rest, 2 nothing left to pay with: the structure loses
-- condition, and a harvester or factory stops, 3 its condition reached 0,
-- 5 not a structure with maintenance.
--
-- In a city the property tax comes on top and goes to its treasury,
-- once the whole hour is paid. The city's own structures are paid by the
-- treasury once a week (docs/CITIES.md), not here.
--

  DECLARE owner BIGINT(20) DEFAULT NULL;
  DECLARE kind INTEGER DEFAULT NULL;
  DECLARE weekly INTEGER DEFAULT NULL;
  DECLARE decayRate INTEGER DEFAULT 0;
  DECLARE maxCondition INTEGER DEFAULT 0;
  DECLARE hourly INTEGER;
  DECLARE poolChar VARCHAR(128) DEFAULT NULL;
  DECLARE pool INTEGER DEFAULT 0;
  DECLARE bank INTEGER DEFAULT 0;
  DECLARE shortfall INTEGER;
  DECLARE struct_condition INTEGER;
  DECLARE city INTEGER UNSIGNED DEFAULT NULL;
  DECLARE is_civic INTEGER DEFAULT 0;
  DECLARE percent INTEGER DEFAULT 0;
  DECLARE tax INTEGER DEFAULT 0;

  -- a missing row leaves the variable as it was
  DECLARE CONTINUE HANDLER FOR NOT FOUND BEGIN END;

  -- Locked before anything is read: an owner's structures are charged side by
  -- side, and with what one had read the database refused the other's change
  -- of his bank ("Record has changed since last read"): an hour for free.
  SELECT s.owner, s.type FROM structures s WHERE s.ID = hID INTO owner, kind FOR UPDATE;
  SELECT b.credits FROM banks b WHERE b.id = owner + 4 INTO bank FOR UPDATE;

  SELECT st.maint_cost_wk, st.decay_rate, st.max_condition
    FROM structure_type_data st WHERE st.type = kind INTO weekly, decayRate, maxCondition;
  IF weekly IS NULL OR weekly <= 0 THEN
    RETURN 5;
  END IF;
  SET hourly = CEIL(weekly / 168);

  SELECT k.civic INTO is_civic FROM city_structure_kinds k WHERE k.structure_type = kind;
  IF is_civic THEN
    RETURN 5;
  END IF;
  SELECT c.id, c.property_tax INTO city, percent FROM city_structures cs INNER JOIN player_cities c ON (c.id = cs.city_id) WHERE cs.structure_id = hID;
  IF percent > 0 THEN
    SET tax = GREATEST(1, hourly * percent DIV 100);
    SET hourly = hourly + tax;
  END IF;

  SELECT sa.value FROM structure_attributes sa
    WHERE sa.structure_id = hID AND sa.attribute_id = 382 INTO poolChar;
  SET pool = COALESCE(CAST(poolChar AS SIGNED), 0);

  IF pool >= hourly THEN
    UPDATE structure_attributes sa SET sa.value = CAST(pool - hourly AS CHAR(128))
      WHERE sa.structure_id = hID AND sa.attribute_id = 382;
    IF tax > 0 THEN
      INSERT INTO city_ledger (city_id, kind, credits, character_id) VALUES (city, 'property', tax, owner);
    END IF;
    RETURN 0;
  END IF;

  -- the pool runs out: the bank pays the rest if it can
  SET shortfall = hourly - GREATEST(pool, 0);
  UPDATE structure_attributes sa SET sa.value = '0'
    WHERE sa.structure_id = hID AND sa.attribute_id = 382;

  IF bank >= shortfall THEN
    UPDATE banks SET credits = credits - shortfall WHERE id = owner + 4;
    IF tax > 0 THEN
      INSERT INTO city_ledger (city_id, kind, credits, character_id) VALUES (city, 'property', tax, owner);
    END IF;
    RETURN 1;
  END IF;
  IF bank > 0 THEN
    UPDATE banks SET credits = 0 WHERE id = owner + 4;
    SET shortfall = shortfall - bank;
  END IF;

  -- nothing left to pay with: harvesters and factories stop, and the
  -- structure loses condition (health, down to 0): decay_rate percent of
  -- its maximum per unpaid hour (a factory, 6, lasts about 17 hours; a
  -- small house, 3, about 33). Reconstructed, not from a source: the old
  -- formula took 60% of a factory's condition in an unpaid hour.
  UPDATE harvesters h SET h.active = 0 WHERE h.ID = hID;
  UPDATE factories f SET f.active = 0 WHERE f.ID = hID;
  UPDATE structures s
    SET s.condition = GREATEST(0, CAST(s.condition AS SIGNED) - CEIL(maxCondition * decayRate / 100 * shortfall / hourly))
    WHERE s.ID = hID;

  SELECT s.condition FROM structures s WHERE s.ID = hID INTO struct_condition;
  IF struct_condition <= 0 THEN
    RETURN 3;
  END IF;
  RETURN 2;
END $$

CREATE FUNCTION `sf_TradeBuy`(listing BIGINT(20) UNSIGNED, buyer BIGINT(20) UNSIGNED, place BIGINT(20) UNSIGNED, price_seen BIGINT(20), from_cash INT(11), from_bank INT(11)) RETURNS bigint(20) SQL SECURITY INVOKER
BEGIN

--
-- Buys what is for sale: the credits go to the seller's bank, the thing stays
-- at its place and waits there for the buyer (type 2, sf_TradeFetch).
--
-- place: where the buyer stands. At a vendor it has to be that vendor; what is
-- at a bazaar terminal can be bought from any terminal.
-- price_seen: what the buyer was shown. from_cash, from_bank: how he pays it.
--
-- Returns the id of the line in trade_log, or, with no credits moved,
--  -1 no such listing          -2 not for sale (any more)
--  -3 the buyer's own          -4 can't be bought from here
--  -5 another price            -6 not enough credits
--  -7 the seller's bank is full
--  -8 the thing isn't at the place: the listing is taken off (type 3)
--
-- Order of the locks: see sf_TradeList.
--

  DECLARE sale_type INT DEFAULT NULL;
  DECLARE seller BIGINT(20) UNSIGNED DEFAULT NULL;
  DECLARE lies_at BIGINT(20) UNSIGNED DEFAULT NULL;
  DECLARE kind INT DEFAULT NULL;
  DECLARE asked BIGINT DEFAULT NULL;
  DECLARE tax BIGINT DEFAULT 0;
  DECLARE ends BIGINT DEFAULT NULL;
  DECLARE thing_group INT DEFAULT NULL;
  DECLARE cash BIGINT DEFAULT NULL;
  DECLARE bank BIGINT DEFAULT NULL;
  DECLARE seller_bank BIGINT DEFAULT NULL;
  DECLARE holder BIGINT(20) UNSIGNED DEFAULT NULL;
  DECLARE clock BIGINT DEFAULT NULL;
  DECLARE days INT DEFAULT NULL;
  DECLARE line BIGINT DEFAULT NULL;

  -- a missing row leaves the variable as it was
  DECLARE CONTINUE HANDLER FOR NOT FOUND BEGIN END;

  SELECT a.type, a.owner_id, a.bazaar_id, a.place_kind, a.price, a.start, a.itemtype
    INTO sale_type, seller, lies_at, kind, asked, ends, thing_group
    FROM commerce_auction a WHERE a.auction_id = listing FOR UPDATE;

  IF sale_type IS NULL THEN
    RETURN -1;
  ELSEIF sale_type <> 1 THEN
    RETURN -2;
  ELSEIF seller = buyer THEN
    RETURN -3;
  END IF;
  -- at a vendor in a city the buyer sees and pays the price with the sales tax, which goes to the treasury
  SET tax = IF(kind = 1, IFNULL(sf_CitySalesTax(lies_at, asked), 0), 0);
  IF NOT (price_seen <=> asked + tax) OR NOT (from_cash >= 0 AND from_bank >= 0) OR NOT (from_cash + from_bank <=> asked + tax) THEN
    RETURN -5;
  END IF;

  IF buyer < seller THEN
    SELECT i.credits INTO cash FROM inventories i WHERE i.id = buyer + 1 FOR UPDATE;
    SELECT b.credits INTO bank FROM banks b WHERE b.id = buyer + 4 FOR UPDATE;
    SELECT b.credits INTO seller_bank FROM banks b WHERE b.id = seller + 4 FOR UPDATE;
  ELSE
    SELECT b.credits INTO seller_bank FROM banks b WHERE b.id = seller + 4 FOR UPDATE;
    SELECT i.credits INTO cash FROM inventories i WHERE i.id = buyer + 1 FOR UPDATE;
    SELECT b.credits INTO bank FROM banks b WHERE b.id = buyer + 4 FOR UPDATE;
  END IF;

  IF thing_group = 8 THEN
    SELECT r.parent_id INTO holder FROM resource_containers r WHERE r.id = listing FOR UPDATE;
  ELSE
    SELECT i.parent_id INTO holder FROM items i WHERE i.id = listing FOR UPDATE;
  END IF;

  SELECT g.global_Tick_Count DIV 1000 INTO clock FROM galaxy g WHERE g.galaxy_id = 2;
  IF ends <= clock THEN
    RETURN -2;
  END IF;

  IF kind = 0 THEN
    IF NOT EXISTS (SELECT 1 FROM commerce_bazaar b WHERE b.bazaar_id = place) THEN
      RETURN -4;
    END IF;
  ELSEIF NOT (place <=> lies_at) THEN
    RETURN -4;
  END IF;

  IF NOT (holder <=> lies_at) THEN
    SELECT s.value INTO days FROM trade_settings s WHERE s.name = 'purge_days';
    SELECT sf_TradeLog('missing', listing, 0, 0, 0, 0, 0) INTO line;
    UPDATE commerce_auction a SET a.type = 3, a.purge_at = clock + days * 86400 WHERE a.auction_id = listing;
    RETURN -8;
  END IF;

  IF cash IS NULL OR bank IS NULL OR cash < from_cash OR bank < from_bank THEN
    RETURN -6;
  ELSEIF seller_bank IS NULL OR seller_bank + asked > 2147483647 THEN
    RETURN -7;
  END IF;

  -- The rows are locked: what was checked still holds.
  SELECT sf_TradeLog('buy', listing, buyer, seller, from_cash, from_bank, 0) INTO line;
  UPDATE inventories i SET i.credits = i.credits - from_cash WHERE i.id = buyer + 1;
  UPDATE banks b SET b.credits = b.credits - from_bank WHERE b.id = buyer + 4;
  UPDATE banks b SET b.credits = b.credits + asked WHERE b.id = seller + 4;
  IF tax > 0 THEN
    INSERT INTO city_ledger (city_id, kind, credits, character_id)
      SELECT s.city_id, 'sales', tax, buyer FROM vendors v INNER JOIN city_structures s ON (s.structure_id = v.structure_id) WHERE v.id = lies_at;
  END IF;

  SELECT s.value INTO days FROM trade_settings s WHERE s.name = 'held_days';
  UPDATE commerce_auction a SET a.owner_id = buyer, a.type = 2, a.start = clock + days * 86400, a.bidder_name = '' WHERE a.auction_id = listing;

  RETURN line;

END $$

CREATE FUNCTION `sf_DefaultHouseCreate`(type_id INT(11), parent_id BIGINT(20), privateowner_id BIGINT(20), inPlanet INT, oX FLOAT, oY FLOAT, oZ FLOAT, oW FLOAT, inX FLOAT, inY FLOAT, inZ FLOAT, custom_name CHAR(255), deed_id BIGINT(20)) RETURNS bigint(20) SQL SECURITY INVOKER
BEGIN

  
  DECLARE tmpCells INT;
  DECLARE structureID BIGINT(20);
  DECLARE attr_id INT;
  DECLARE attr_order INT;
  DECLARE attr_value CHAR(255);
  DECLARE loopEnd INT DEFAULT 0;
  DECLARE startingCellID BIGINT DEFAULT 0;
  DECLARE TerminalOffset INT DEFAULT 0;
  DECLARE TerminalCell BIGINT DEFAULT 0;
  DECLARE t_value INT DEFAULT 0;

  
  

  DECLARE terminal_count INT;        
  DECLARE final_terminal_id INT;
  DECLARE final_terminal_type INT;
  DECLARE final_structure_type INT;
  DECLARE final_cell_id INT;
  DECLARE final_x FLOAT;
  DECLARE final_y FLOAT;
  DECLARE final_z FLOAT;
  DECLARE final_qx FLOAT;
  DECLARE final_qy FLOAT;
  DECLARE final_qz FLOAT;
  DECLARE final_qw FLOAT;
  DECLARE final_planet INT DEFAULT 99;

  
  

  DECLARE cur_1 CURSOR FOR SELECT attribute_id,attribute_value,attribute_order FROM swganh.structure_attribute_defaults WHERE structure_attribute_defaults.structure_type=type_id;
  DECLARE CTerminal CURSOR FOR SELECT * FROM swganh.structure_terminal_link WHERE structure_type = type_id;
  DECLARE CONTINUE HANDLER FOR SQLSTATE '02000' SET loopEnd = 1;


  SELECT cellcount FROM structure_type_data WHERE structure_type_data.type = type_id LIMIT 1 INTO tmpCells;

  -- The table gives the ids, which never come back. The highest id + 1 was given
  -- again when the newest house had been destroyed, and what still lay in one of
  -- its cells was in the next house then.
  INSERT INTO structures VALUES (NULL, type_id, oX, oY, oZ, oW, inX, inY, inZ, custom_name, privateowner_id, 0, 0, inPlanet, 0);

  SET structureID = LAST_INSERT_ID();

  -- 1 is public: what belongs to a city always is
  INSERT INTO houses VALUES (structureID, IFNULL((SELECT k.civic FROM city_structure_kinds k WHERE k.structure_type = type_id), 0));

  -- One statement: the ids follow each other, also when somebody else builds.
  -- A cell's number in the building is counted from the first one.
  INSERT INTO structure_cells (parent_id)
    WITH RECURSIVE cell (nr) AS (SELECT 1 UNION ALL SELECT nr + 1 FROM cell WHERE nr < tmpCells)
    SELECT structureID FROM cell WHERE nr <= tmpCells;

  IF tmpCells > 0 AND (SELECT MAX(id) - MIN(id) + 1 FROM structure_cells WHERE structure_cells.parent_id = structureID) <> tmpCells THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'The cells of the new house have no consecutive ids';
  END IF;

  SELECT id FROM structure_cells WHERE structure_cells.parent_id = structureID ORDER BY id LIMIT 1 INTO startingCellID;

  SET loopend = 0;

  
  

  SELECT COUNT(*) from structure_terminal_link WHERE id = type_id INTO terminal_count;

  

    OPEN CTerminal;
      REPEAT
      FETCH CTerminal INTO
       final_terminal_id,
       final_terminal_type,
       final_structure_type,
       final_cell_id,
       final_x,
       final_y,
       final_z,
       final_qx,
       final_qy,
       final_qz,
       final_qw;

  
  

  SET TerminalCell = startingCellID + final_cell_id;

      IF NOT loopEnd THEN

        INSERT INTO terminals VALUES (NULL, TerminalCell, final_terminal_type, final_qx, final_qy, final_qz, final_qw, final_x, final_y, final_z, final_planet, NULL, 0, 0, 0, NULL);

      END IF;

    UNTIL loopEnd END REPEAT;

    CLOSE CTerminal;

  

  INSERT INTO structure_admin_data VALUES (NULL, structureID, privateowner_id, 'ADMIN');

 SET loopend = 0;
  OPEN cur_1;
    REPEAT
      FETCH cur_1 INTO attr_id, attr_value, attr_order;
        IF NOT loopEnd THEN
          INSERT INTO structure_attributes VALUES (structureID, attr_id, attr_value, attr_order, NULL);

          SELECT ia.value FROM item_attributes ia WHERE ia.item_id = deed_id AND ia.attribute_id = attr_id INTO t_value;

          IF t_value IS NOT NULL THEN

            UPDATE structure_attributes sa SET sa.value = t_value WHERE sa.structure_id = structureID AND sa.attribute_id = attr_id;

          END IF;
        END IF;
    UNTIL loopEnd END REPEAT;

    CLOSE cur_1;

  
  

  RETURN(structureID);

  END $$

CREATE PROCEDURE `sp_PlanetaryMapLocations`(IN planetname CHAR(32)) SQL SECURITY INVOKER
BEGIN

  ##
  ## Stored Procedure
  ##
  ## Use: CALL sp_PlanetaryMapLocations(planetname);
  ##
  ## Returns: (planet map point list)
  
  DECLARE here INT DEFAULT NULL;
  SELECT planet.planet_id INTO here FROM planet WHERE planet.name = planetname LIMIT 1;

  SELECT
    planetmap.id,
    planetmap.name,
    planetmap.x,
    planetmap.z,
    planetmapcategory.main,
    planetmapcategory.sub,
    IF(EXISTS (SELECT 1 FROM map_manned m WHERE m.place_id = planetmap.id), 1, planetmap.icon)
  FROM planetmap
  INNER JOIN planetmapcategory on
    (planetmap.category_id = planetmapcategory.id)
  WHERE planetmap.planet_id = here

  -- registered cities, with what in them has a place on the map (client, datatables/player/planet_map_cat.iff)
  UNION ALL
  SELECT 343597383680 + c.id, c.name, c.x, c.z, 17, 0, 0 FROM player_cities c WHERE c.planet_id = here AND c.registered = 1
  UNION ALL
  SELECT s.ID, IF(s.name <> '', s.name, CONCAT(c.name, ' ', t.name)), s.x, s.z,
    CASE k.kind WHEN 'bank' THEN 2 WHEN 'cantina' THEN 3 WHEN 'cloning' THEN 5 WHEN 'garage' THEN 6 WHEN 'hospital' THEN 13 WHEN 'shuttleport' THEN 14 ELSE 51 END, 0,
    EXISTS (SELECT 1 FROM map_manned m WHERE m.place_id = s.ID)
  FROM player_cities c INNER JOIN city_structures cs ON (cs.city_id = c.id) INNER JOIN structures s ON (s.ID = cs.structure_id)
  INNER JOIN structure_type_data t ON (t.type = s.Type) INNER JOIN city_structure_kinds k ON (k.structure_type = s.Type)
  WHERE c.planet_id = here AND c.registered = 1 AND k.kind IN ('bank', 'cantina', 'cloning', 'garage', 'hospital', 'shuttleport', 'theater')

  -- "select the mission terminal tab ... ones sitting in the middle of nowhere are towns": registered or not (guide to player cities, 26 Feb 2005)
  UNION ALL
  SELECT 347892350976 + o.id, c.name, o.x, o.z, 41, CASE g.text_key WHEN 'mt_artisan' THEN 21 WHEN 'mt_scout' THEN 22 WHEN 'mt_entertainer' THEN 24
    WHEN 'mt_rebel' THEN 45 WHEN 'mt_imperial' THEN 46 ELSE 44 END, 0
  FROM player_cities c INNER JOIN city_objects o ON (o.city_id = c.id) INNER JOIN city_things g ON (g.id = o.thing)
  WHERE c.planet_id = here AND g.kind = 1 AND o.cell_id = 0 AND g.text_key <> 'mt_bounty_droid'
  UNION ALL
  SELECT 347892350976 + o.id, c.name, o.x, o.z, 19, CASE g.text_key WHEN 'st_brawler' THEN 20 WHEN 'st_artisan' THEN 21 WHEN 'st_scout' THEN 22 WHEN 'st_marksman' THEN 23
    WHEN 'st_entertainer' THEN 24 WHEN 'st_medic' THEN 25 ELSE 0 END, 0
  FROM player_cities c INNER JOIN city_objects o ON (o.city_id = c.id) INNER JOIN city_things g ON (g.id = o.thing)
  WHERE c.planet_id = here AND c.registered = 1 AND g.kind = 2 AND o.cell_id = 0;
  
END $$

DELIMITER ;

-- city halls and the like that stood before
UPDATE houses h INNER JOIN structures s ON (s.ID = h.id) INNER JOIN city_structure_kinds k ON (k.structure_type = s.Type) SET h.private = 1 WHERE k.civic = 1;
