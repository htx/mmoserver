-- Jobs that givers hand out one after the other, as in a theme park (docs/JABBA.md): who gives
-- them, what is to be done and what stays closed until then. Each job is a quest
-- (quest_definitions, quest_rewards). data/script/quests/jobs.cs reads it; without it there are no such jobs.
-- Safe to run twice.
USE swganh;

CREATE TABLE IF NOT EXISTS quest_series (
  series VARCHAR(32) NOT NULL PRIMARY KEY,
  planet_id INT(10) UNSIGNED NOT NULL,
  faction VARCHAR(64) NOT NULL DEFAULT '' COMMENT 'faction.name; empty: whoever comes',
  standing INT(11) NOT NULL DEFAULT 0 COMMENT 'with less nobody of them gives him work',
  building_id BIGINT(20) UNSIGNED NOT NULL COMMENT 'where the givers are: whoever is brought along has arrived in it',
  x FLOAT NOT NULL COMMENT 'before its door: the waypoint back; the jobs are around it',
  y FLOAT NOT NULL,
  z FLOAT NOT NULL,
  home_name VARCHAR(64) NOT NULL COMMENT 'the name of that waypoint',
  keeper_conversation INT(10) UNSIGNED NOT NULL DEFAULT 0 COMMENT 'of who lets somebody begin anew',
  done_message VARCHAR(64) NOT NULL COMMENT 'when a job is done: a key of the client''s theme_park/messages'
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

CREATE TABLE IF NOT EXISTS quest_givers (
  giver_id INT(10) UNSIGNED NOT NULL PRIMARY KEY,
  series VARCHAR(32) NOT NULL,
  place TINYINT(3) UNSIGNED NOT NULL COMMENT 'the order of the givers, from 1',
  conversation_id INT(10) UNSIGNED NOT NULL,
  text_file VARCHAR(64) NOT NULL COMMENT 'the client''s string file with what he and his people say'
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

CREATE TABLE IF NOT EXISTS quest_jobs (
  quest_id INT(10) UNSIGNED NOT NULL PRIMARY KEY COMMENT 'quest_definitions',
  giver_id INT(10) UNSIGNED NOT NULL,
  number TINYINT(3) UNSIGNED NOT NULL COMMENT 'with him, from 1: the number in his texts and the order',
  kind ENUM('kill', 'take', 'deliver', 'escort', 'destroy', 'steal') NOT NULL COMMENT 'take: kill and bring what he has; deliver: speak to him, with things or for things',
  target BIGINT(20) UNSIGNED NOT NULL DEFAULT 0 COMMENT 'non_persistent_npcs',
  target_name VARCHAR(64) NOT NULL DEFAULT '' COMMENT 'his own, if he has one',
  helper BIGINT(20) UNSIGNED NOT NULL DEFAULT 0 COMMENT 'non_persistent_npcs: who fights the player there',
  helpers TINYINT(3) UNSIGNED NOT NULL DEFAULT 0,
  all_die TINYINT(1) UNSIGNED NOT NULL DEFAULT 0 COMMENT 'kill: the helpers too',
  speaks TINYINT(1) UNSIGNED NOT NULL DEFAULT 0 COMMENT 'npc_breech, when the player comes',
  stranger VARCHAR(32) NOT NULL DEFAULT '' COMMENT 'what the target says to others: a key of the file',
  brings_family INT(11) NOT NULL DEFAULT 0 COMMENT 'what the player gets there and brings back to the giver',
  brings_type INT(11) NOT NULL DEFAULT 0,
  carries_family INT(11) NOT NULL DEFAULT 0 COMMENT 'what he gets from the giver and takes along',
  carries_type INT(11) NOT NULL DEFAULT 0,
  waypoint VARCHAR(64) NOT NULL,
  seconds SMALLINT(5) UNSIGNED NOT NULL DEFAULT 0 COMMENT 'destroy: from the terminal to the bang',
  UNIQUE KEY idx_quest_jobs_giver (giver_id, number)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

CREATE TABLE IF NOT EXISTS quest_series_rooms (
  series VARCHAR(32) NOT NULL,
  cell_id BIGINT(20) UNSIGNED NOT NULL COMMENT 'closed for who hasn''t done the jobs of ...',
  giver_id INT(10) UNSIGNED NOT NULL DEFAULT 0 COMMENT '... this giver; 0: all',
  warning VARCHAR(128) NOT NULL COMMENT 'what he reads at the door: @file:key',
  door_x FLOAT NOT NULL,
  door_y FLOAT NOT NULL,
  door_z FLOAT NOT NULL,
  PRIMARY KEY (series, cell_id, door_x, door_z)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

INSERT IGNORE INTO conversation_event_types (id, description) VALUES
  (47, 'jobs: take it'), (48, 'jobs: give it up'), (49, 'jobs: the record keeper lets him begin anew');

INSERT INTO config_zone_scripts (planet_id, file, priority)
  SELECT 8, 'script/quests/jobs.cs', 0 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM config_zone_scripts WHERE planet_id = 8 AND file = 'script/quests/jobs.cs');
