-- What the theme parks of the two sides need besides Jabba's palace (docs/FACTION_PARKS.md): a series of
-- jobs whose givers stand on several planets and work only for members of a side; doors that open
-- for them; two kinds of enemies; and rewards that belong together (docs/QUESTS.md).
-- data/script/quests/jobs.cs needs it, for Jabba's palace too. Safe to run twice.
USE swganh;

ALTER TABLE quest_series
  ADD COLUMN IF NOT EXISTS members TINYINT(1) UNSIGNED NOT NULL DEFAULT 0 COMMENT '1: work only for who has joined the faction and is not on leave',
  ADD COLUMN IF NOT EXISTS keeper_partly INT(10) UNSIGNED NOT NULL DEFAULT 0 COMMENT 'the record keeper''s page for who isn''t through yet; 0: the same as for who is',
  ADD COLUMN IF NOT EXISTS keeper_stranger INT(10) UNSIGNED NOT NULL DEFAULT 0 COMMENT 'and for who is no member; 0: the same as for who has done nothing';

ALTER TABLE quest_givers
  ADD COLUMN IF NOT EXISTS planet_id INT(10) UNSIGNED NULL DEFAULT NULL COMMENT 'when he isn''t where the series is: his planet, on which his jobs are done, too',
  ADD COLUMN IF NOT EXISTS building_id BIGINT(20) UNSIGNED NULL DEFAULT NULL COMMENT 'and as in quest_series; NULL: all as there',
  ADD COLUMN IF NOT EXISTS x FLOAT NULL DEFAULT NULL,
  ADD COLUMN IF NOT EXISTS y FLOAT NULL DEFAULT NULL,
  ADD COLUMN IF NOT EXISTS z FLOAT NULL DEFAULT NULL,
  ADD COLUMN IF NOT EXISTS home_name VARCHAR(64) NULL DEFAULT NULL;

ALTER TABLE quest_jobs
  ADD COLUMN IF NOT EXISTS other BIGINT(20) UNSIGNED NOT NULL DEFAULT 0 COMMENT 'non_persistent_npcs: helpers of another kind',
  ADD COLUMN IF NOT EXISTS others TINYINT(3) UNSIGNED NOT NULL DEFAULT 0,
  ADD COLUMN IF NOT EXISTS waits TINYINT(1) UNSIGNED NOT NULL DEFAULT 0 COMMENT 'the target doesn''t strike first',
  ADD COLUMN IF NOT EXISTS not_it VARCHAR(32) NOT NULL DEFAULT '' COMMENT 'what the target says who doesn''t get his thing: a key of the file; empty: notit',
  ADD COLUMN IF NOT EXISTS not_it_page INT(10) UNSIGNED NOT NULL DEFAULT 0 COMMENT 'the giver''s page when his thing isn''t there; 0: the one of all his jobs',
  ADD COLUMN IF NOT EXISTS says_arrived TINYINT(1) UNSIGNED NOT NULL DEFAULT 0 COMMENT 'escort: npc_dropoff, when he has arrived',
  ADD COLUMN IF NOT EXISTS back VARCHAR(64) NOT NULL DEFAULT '' COMMENT 'the waypoint to the giver; empty: home_name';

ALTER TABLE quest_series_rooms
  ADD COLUMN IF NOT EXISTS members_only TINYINT(1) UNSIGNED NOT NULL DEFAULT 0 COMMENT '1: open to all who get work here, whatever they have done',
  ADD COLUMN IF NOT EXISTS outside TINYINT(1) UNSIGNED NOT NULL DEFAULT 0 COMMENT '1: the door leads into the open, and is where it is in the world';

ALTER TABLE quest_rewards
  ADD COLUMN IF NOT EXISTS bundle TINYINT(3) UNSIGNED NOT NULL DEFAULT 0 COMMENT 'of those of which one is given (one_of), the ones with the same number come together; 0: alone';
