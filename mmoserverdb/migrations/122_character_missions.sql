-- The missions a character has accepted. They were kept in the zone's memory
-- only and were gone after a logout or a trip to another planet. One row per
-- mission in the datapad (number: 1 to 15, reused): written when it is
-- accepted and when its goods are picked up, deleted when it is done, failed
-- or aborted. Planets are the CRC of their name, as in the mission messages.
-- resource_type: survey missions; crafting_part: crafting missions (-1:
-- none); lairs_id: the kind of lair of a destroy mission. A new table: the
-- characters and account tables are unchanged.

CREATE TABLE IF NOT EXISTS swganh.character_missions (
  character_id bigint(20) unsigned NOT NULL,
  number tinyint(3) unsigned NOT NULL,
  type int(10) unsigned NOT NULL,
  text_number int(11) NOT NULL DEFAULT 0,
  title_file varchar(128) NOT NULL DEFAULT '',
  title varchar(64) NOT NULL DEFAULT '',
  detail_file varchar(128) NOT NULL DEFAULT '',
  detail varchar(64) NOT NULL DEFAULT '',
  creator varchar(255) NOT NULL DEFAULT '',
  target varchar(255) NOT NULL DEFAULT '',
  target_model int(10) unsigned NOT NULL DEFAULT 0,
  difficulty int(11) NOT NULL DEFAULT 0,
  reward int(11) NOT NULL DEFAULT 0,
  faction varchar(32) NOT NULL DEFAULT '',
  faction_points int(11) NOT NULL DEFAULT 0,
  start_x float NOT NULL DEFAULT 0,
  start_y float NOT NULL DEFAULT 0,
  start_z float NOT NULL DEFAULT 0,
  start_planet int(10) unsigned NOT NULL DEFAULT 0,
  destination_x float NOT NULL DEFAULT 0,
  destination_y float NOT NULL DEFAULT 0,
  destination_z float NOT NULL DEFAULT 0,
  destination_planet int(10) unsigned NOT NULL DEFAULT 0,
  waypoint_x float NOT NULL DEFAULT 0,
  waypoint_y float NOT NULL DEFAULT 0,
  waypoint_z float NOT NULL DEFAULT 0,
  waypoint_planet int(10) unsigned NOT NULL DEFAULT 0,
  picked_up tinyint(1) unsigned NOT NULL DEFAULT 0,
  resource_type int(10) unsigned NOT NULL DEFAULT 0,
  crafting_part int(11) NOT NULL DEFAULT -1,
  lairs_id bigint(20) unsigned NOT NULL DEFAULT 0,
  PRIMARY KEY (character_id, number)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;
