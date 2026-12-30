-- Player associations (docs/GUILDS.md): the guilds, who is in them, who is sponsored, on whom they have declared war, and which halls are theirs. Only the ChatServer
-- writes here; the zones read. Times are seconds since 1970, 0 for none.
--
-- Run it together with the new ConnectionServer, ChatServer and ZoneServers. Older ones don't notice; new ones without the tables say so in their logs, and there are
-- no guilds. Safe to run twice.
USE swganh;

CREATE TABLE IF NOT EXISTS guilds (
  id INT(10) UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
  version INT(10) UNSIGNED NOT NULL DEFAULT 1 COMMENT 'one more with each change: a zone that has missed one sees it by this',
  name VARCHAR(25) NOT NULL,
  abbreviation VARCHAR(5) NOT NULL,
  leader BIGINT(20) UNSIGNED NOT NULL COMMENT 'characters; 0: has left, and an election is on',
  former_leader BIGINT(20) UNSIGNED NOT NULL DEFAULT 0 COMMENT 'voted out: the new leader may take over their hall',
  created BIGINT(20) UNSIGNED NOT NULL,
  elections_end BIGINT(20) UNSIGNED NOT NULL DEFAULT 0,
  new_name VARCHAR(25) NOT NULL DEFAULT '' COMMENT 'waits until new_name_at',
  new_abbreviation VARCHAR(5) NOT NULL DEFAULT '',
  new_name_by VARCHAR(64) NOT NULL DEFAULT '' COMMENT 'who has changed it',
  new_name_at BIGINT(20) UNSIGNED NOT NULL DEFAULT 0,
  next_check BIGINT(20) UNSIGNED NOT NULL COMMENT 'the weekly one: members enough, leader seen lately',
  UNIQUE KEY guilds_name (name),
  UNIQUE KEY guilds_abbreviation (abbreviation)
) ENGINE=InnoDB AUTO_INCREMENT=1001 DEFAULT CHARSET=utf8;

-- One guild a character.
CREATE TABLE IF NOT EXISTS guild_members (
  character_id BIGINT(20) UNSIGNED NOT NULL PRIMARY KEY,
  guild_id INT(10) UNSIGNED NOT NULL,
  title VARCHAR(25) NOT NULL DEFAULT '',
  permissions INT(10) UNSIGNED NOT NULL DEFAULT 0 COMMENT '1 mail, 2 sponsor, 4 title, 8 accept, 16 kick, 32 war, 64 change name, 128 disband; the leader has them all anyway',
  candidate TINYINT(1) UNSIGNED NOT NULL DEFAULT 0 COMMENT 'runs for leader',
  vote BIGINT(20) UNSIGNED NOT NULL DEFAULT 0 COMMENT 'for whom, 0: nobody',
  joined BIGINT(20) UNSIGNED NOT NULL,
  last_seen BIGINT(20) UNSIGNED NOT NULL COMMENT 'the last login',
  KEY guild_members_guild (guild_id),
  CONSTRAINT fk_guild_members_guild FOREIGN KEY (guild_id) REFERENCES guilds (id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

-- Sponsored by one guild at a time, and in none.
CREATE TABLE IF NOT EXISTS guild_sponsored (
  character_id BIGINT(20) UNSIGNED NOT NULL PRIMARY KEY,
  guild_id INT(10) UNSIGNED NOT NULL,
  sponsor BIGINT(20) UNSIGNED NOT NULL,
  KEY guild_sponsored_guild (guild_id),
  CONSTRAINT fk_guild_sponsored_guild FOREIGN KEY (guild_id) REFERENCES guilds (id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

-- guild_id has declared war on enemy_id. They are at war when there is a row for each direction.
CREATE TABLE IF NOT EXISTS guild_enemies (
  guild_id INT(10) UNSIGNED NOT NULL,
  enemy_id INT(10) UNSIGNED NOT NULL,
  PRIMARY KEY (guild_id, enemy_id),
  KEY guild_enemies_enemy (enemy_id),
  CONSTRAINT fk_guild_enemies_guild FOREIGN KEY (guild_id) REFERENCES guilds (id) ON DELETE CASCADE,
  CONSTRAINT fk_guild_enemies_enemy FOREIGN KEY (enemy_id) REFERENCES guilds (id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

-- The hall is that of its owner's guild. This remembers it for when its owner leaves the guild.
CREATE TABLE IF NOT EXISTS guild_halls (
  structure_id BIGINT(22) UNSIGNED NOT NULL PRIMARY KEY,
  guild_id INT(10) UNSIGNED NOT NULL,
  KEY guild_halls_guild (guild_id),
  CONSTRAINT fk_guild_halls_guild FOREIGN KEY (guild_id) REFERENCES guilds (id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

-- With fewer members than this a guild is disbanded at its weekly check. 1 on a server with few players.
INSERT INTO config_server_attributes (id, attribute, attribute_description)
  SELECT MAX(id) + 1, 'Guild_Min_Members', 'Guilds - fewer members than this at the weekly check and the guild is disbanded (1: never)' FROM config_server_attributes
  HAVING NOT EXISTS (SELECT 1 FROM config_server_attributes a WHERE a.attribute = 'Guild_Min_Members');
INSERT INTO config_server (id, server_name, config_attributes_id, value)
  SELECT (SELECT MAX(id) + 1 FROM config_server), 'all', a.id, '5' FROM config_server_attributes a
  WHERE a.attribute = 'Guild_Min_Members' AND NOT EXISTS (SELECT 1 FROM config_server c WHERE c.config_attributes_id = a.id);

-- A mail to "guild" goes to all members.
INSERT INTO name_reserved (name) SELECT 'guild' FROM (SELECT 1) one WHERE NOT EXISTS (SELECT 1 FROM name_reserved WHERE name = 'guild');
