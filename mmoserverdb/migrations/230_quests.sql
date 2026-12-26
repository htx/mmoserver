-- The quest manager (docs/QUESTS.md, KNOWN_ISSUES #200): one place that keeps which quests
-- a character has taken, how far he is and what he has been paid. The functions are the ones
-- in swganh/functions; they are here for databases that only get their migrations.
--
-- Run it together with the ZoneServer and the scripts that go with it: without it there are
-- no quests, and the theater managers have no time. The ones before work with it as they did.
--
-- What the theater managers' quest has kept is taken over once for each character. Its old
-- tables stay as they are, for a ZoneServer from before.
-- Safe to run twice.
USE swganh;

-- `quests` is an old list of names, which nothing reads.
CREATE TABLE IF NOT EXISTS quest_definitions (
  quest_id INT(10) UNSIGNED NOT NULL PRIMARY KEY,
  name VARCHAR(64) NOT NULL COMMENT 'by which scripts know it',
  repeatable TINYINT(1) UNSIGNED NOT NULL DEFAULT 0,
  wait_seconds INT(10) UNSIGNED NOT NULL DEFAULT 0 COMMENT 'after it is done, until it can be taken again',
  journal_row SMALLINT(5) UNSIGNED DEFAULT NULL COMMENT 'its row in the client''s datatables/player/quests, if it has one',
  journal_list VARCHAR(64) DEFAULT NULL COMMENT 'its name in the client''s datatables/questlist, if it is there: quest/lf_safety1. Step 1 is the first of its tasks',
  UNIQUE KEY idx_quest_definitions_name (name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

CREATE TABLE IF NOT EXISTS quest_rewards (
  quest_id INT(10) UNSIGNED NOT NULL,
  step SMALLINT(5) UNSIGNED NOT NULL COMMENT 'paid once this step is done',
  place TINYINT(3) UNSIGNED NOT NULL DEFAULT 0 COMMENT 'one step can have several',
  kind ENUM('credits', 'item', 'experience', 'faction', 'badge', 'command') NOT NULL,
  what VARCHAR(64) NOT NULL DEFAULT '' COMMENT 'xp_types.xp_type, faction.name, badges.name, or the command (startdance+western)',
  item_family INT(11) NOT NULL DEFAULT 0,
  item_type INT(11) NOT NULL DEFAULT 0,
  amount INT(11) NOT NULL DEFAULT 1,
  PRIMARY KEY (quest_id, step, place)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

CREATE TABLE IF NOT EXISTS character_quests (
  character_id BIGINT(20) UNSIGNED NOT NULL,
  quest_id INT(10) UNSIGNED NOT NULL,
  state ENUM('active', 'done', 'failed', 'abandoned') NOT NULL,
  step SMALLINT(5) UNSIGNED NOT NULL COMMENT 'the one he is at, or was at the end',
  wait_until BIGINT(20) UNSIGNED NOT NULL DEFAULT 0 COMMENT 'seconds since 1970, as all times here; 0 nothing to wait for',
  taken_at BIGINT(20) UNSIGNED NOT NULL DEFAULT 0 COMMENT '0 not known',
  finished_at BIGINT(20) UNSIGNED NOT NULL DEFAULT 0,
  times_taken INT(10) UNSIGNED NOT NULL DEFAULT 0,
  times_done INT(10) UNSIGNED NOT NULL DEFAULT 0,
  paid_step SMALLINT(5) UNSIGNED NOT NULL DEFAULT 0 COMMENT 'the rewards up to this step are paid; who gives up and starts again doesn''t get them twice',
  PRIMARY KEY (character_id, quest_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

CREATE TABLE IF NOT EXISTS character_quest_counts (
  character_id BIGINT(20) UNSIGNED NOT NULL,
  quest_id INT(10) UNSIGNED NOT NULL,
  what BIGINT(20) UNSIGNED NOT NULL COMMENT 'what is counted, the script''s own number: 0, a kind of creature, somebody''s id',
  count INT(10) UNSIGNED NOT NULL COMMENT 'since the step he is at began',
  PRIMARY KEY (character_id, quest_id, what)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

-- The theater managers' quest (docs/CROWD_PLEASER.md), in each art a quest. A server's own
-- pay goes with it.
INSERT IGNORE INTO quest_definitions (quest_id, name) VALUES (1, 'crowd_pleaser_dance'), (2, 'crowd_pleaser_music');
INSERT IGNORE INTO quest_rewards (quest_id, step, place, kind, amount)
  SELECT d.quest_id, IF(s.show_number = 0, 2, s.show_number * 10 + 4), 0, 'credits', s.payment
    FROM crowd_pleaser_shows s INNER JOIN quest_definitions d ON (d.quest_id IN (1, 2)) WHERE s.show_number <= 3 AND s.payment > 0;
INSERT IGNORE INTO quest_rewards (quest_id, step, place, kind, item_family, item_type) VALUES (1, 34, 1, 'item', 9, 3401), (2, 34, 1, 'item', 9, 3402);
ALTER TABLE crowd_pleaser_shows MODIFY COLUMN payment INT(10) UNSIGNED NOT NULL COMMENT 'not read any more: quest_rewards';

START TRANSACTION;

-- Whom somebody has entertained, as long as the progress isn't there yet: afterwards it is old.
INSERT IGNORE INTO character_quest_counts (character_id, quest_id, what, count)
  SELECT a.character_id, a.art + 1, a.audience_id, 1 FROM crowd_pleaser_audience a
    INNER JOIN crowd_pleaser_progress p ON (p.character_id = a.character_id AND p.art = a.art AND p.step IN (11, 21, 31))
   WHERE a.art < 2 AND NOT EXISTS (SELECT 1 FROM character_quests q WHERE q.character_id = a.character_id AND q.quest_id = a.art + 1);
INSERT IGNORE INTO character_quests (character_id, quest_id, state, step, wait_until, times_taken, times_done, paid_step)
  SELECT p.character_id, p.art + 1, IF(p.step = 40, 'done', 'active'), IF(p.step = 40, 34, p.step), p.wait_until, 1, p.step = 40,
         CASE WHEN p.step < 10 OR p.step = 40 THEN 0 WHEN p.step < 20 THEN 2 ELSE (p.step DIV 10 - 1) * 10 + 4 END
    FROM crowd_pleaser_progress p WHERE p.art < 2 AND p.step > 0;

COMMIT;

SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='STRICT_TRANS_TABLES,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION';

DROP FUNCTION IF EXISTS `sf_QuestStart`;

DELIMITER $$

CREATE FUNCTION `sf_QuestStart`(who BIGINT(20) UNSIGNED, quest INT(10) UNSIGNED, first_step INT(11)) RETURNS bigint(20) SQL SECURITY INVOKER
BEGIN

--
-- A character takes a quest (docs/QUESTS.md), at its first step and with nothing counted.
--
-- Returns how often he has taken it by now, or, with nothing changed,
--  -1 no such quest        -2 he is on it already
--  -3 he has done it, and it can't be done again
--  -4 he has to wait
--

  DECLARE now_state CHAR(16) CHARSET utf8 DEFAULT NULL;
  DECLARE taken INT DEFAULT 0;
  DECLARE done INT DEFAULT 0;
  DECLARE wait BIGINT DEFAULT 0;
  DECLARE again INT DEFAULT NULL;
  DECLARE refusal INT DEFAULT 0;

  -- a missing row leaves the variable as it was
  DECLARE CONTINUE HANDLER FOR NOT FOUND BEGIN END;

  -- The row first: two that begin at once wait for each other here.
  INSERT INTO character_quests (character_id, quest_id, state, step) VALUES (who, quest, 'abandoned', 0) ON DUPLICATE KEY UPDATE quest_id = quest;
  SELECT q.state, q.times_taken, q.times_done, q.wait_until INTO now_state, taken, done, wait
    FROM character_quests q WHERE q.character_id = who AND q.quest_id = quest FOR UPDATE;
  SELECT d.repeatable INTO again FROM quest_definitions d WHERE d.quest_id = quest;

  IF again IS NULL THEN
    SET refusal = -1;
  ELSEIF now_state = 'active' THEN
    SET refusal = -2;
  ELSEIF done > 0 AND again = 0 THEN
    SET refusal = -3;
  ELSEIF wait > UNIX_TIMESTAMP() THEN
    SET refusal = -4;
  END IF;
  IF refusal < 0 THEN
    DELETE FROM character_quests WHERE character_id = who AND quest_id = quest AND times_taken = 0;
    RETURN refusal;
  END IF;

  DELETE FROM character_quest_counts WHERE character_id = who AND quest_id = quest;
  UPDATE character_quests q SET q.state = 'active', q.step = first_step, q.wait_until = 0, q.taken_at = UNIX_TIMESTAMP(), q.finished_at = 0, q.times_taken = taken + 1
   WHERE q.character_id = who AND q.quest_id = quest;

  RETURN taken + 1;

END $$

DELIMITER ;

DROP FUNCTION IF EXISTS `sf_QuestStep`;

DELIMITER $$

CREATE FUNCTION `sf_QuestStep`(who BIGINT(20) UNSIGNED, quest INT(10) UNSIGNED, taken INT(10) UNSIGNED, from_step INT(11), new_state CHAR(16) CHARSET utf8, to_step INT(11), wait BIGINT(20) UNSIGNED, reward TEXT CHARSET utf8) RETURNS text CHARSET utf8 SQL SECURITY INVOKER
BEGIN

--
-- Brings a quest a character is on to its next step, or ends it, and pays him what the
-- step he leaves brings: all of it or nothing. The step he is thought to be at has to be the
-- one he is at, so the same call a second time changes nothing and pays nothing.
--
-- taken: how often he has taken it (sf_QuestStart). new_state: active, done, failed or
-- abandoned. wait: until when he has to wait, seconds since 1970, or 0; when it is done, the
-- quest's own time counts.
-- reward: [{"kind": "credits", "amount": 500}, ...]. The kinds are those of quest_rewards,
-- `id` is the experience's, faction's or badge's, `name` a command's, `family` and `id` an
-- item's. Things last: they read tables without a lock.
-- Whether there is room for things is for the zone to know, before it asks.
--
-- Returns 1 and the ids of the new things, 2 if he had been paid for that step before, or,
-- with nothing changed,
--  -2 he isn't at that step (any more)     -4 so many credits can't be carried
--

  DECLARE now_state CHAR(16) CHARSET utf8 DEFAULT NULL;
  DECLARE now_step INT DEFAULT NULL;
  DECLARE now_taken INT DEFAULT NULL;
  DECLARE paid INT DEFAULT 0;
  DECLARE cash BIGINT DEFAULT NULL;
  DECLARE credits_paid BIGINT DEFAULT 0;
  DECLARE again INT DEFAULT 0;
  DECLARE pause BIGINT DEFAULT 0;
  DECLARE onward INT DEFAULT new_state = 'done' OR (new_state = 'active' AND to_step > from_step);
  DECLARE place INT DEFAULT 0;
  DECLARE one TEXT CHARSET utf8;
  DECLARE kind CHAR(16) CHARSET utf8;
  DECLARE what INT UNSIGNED;
  DECLARE amount INT;
  DECLARE answer TEXT CHARSET utf8 DEFAULT '1';

  -- a missing row leaves the variable as it was
  DECLARE CONTINUE HANDLER FOR NOT FOUND BEGIN END;

  SELECT q.state, q.step, q.times_taken, q.paid_step INTO now_state, now_step, now_taken, paid
    FROM character_quests q WHERE q.character_id = who AND q.quest_id = quest FOR UPDATE;
  IF NOT (now_state <=> 'active' AND now_step <=> from_step AND now_taken <=> taken) THEN
    RETURN '-2';
  END IF;

  IF JSON_LENGTH(reward) > 0 AND (onward = 0 OR from_step <= paid) THEN
    SET reward = '[]', answer = '2';
  END IF;

  SELECT IFNULL(SUM(r.amount), 0) INTO credits_paid FROM JSON_TABLE(reward, '$[*]' COLUMNS (kind VARCHAR(16) PATH '$.kind', amount BIGINT PATH '$.amount')) r
    WHERE r.kind = 'credits';
  IF credits_paid > 0 THEN
    SELECT i.credits INTO cash FROM inventories i WHERE i.id = who + 1 FOR UPDATE;
    IF NOT (cash + credits_paid <= 2147483647) OR cash IS NULL THEN
      RETURN '-4';
    END IF;
    UPDATE inventories i SET i.credits = i.credits + credits_paid WHERE i.id = who + 1;
  END IF;

  WHILE place < JSON_LENGTH(reward) DO
    SET one = JSON_EXTRACT(reward, CONCAT('$[', place, ']')), place = place + 1;
    SET kind = JSON_VALUE(one, '$.kind'), what = JSON_VALUE(one, '$.id'), amount = JSON_VALUE(one, '$.amount');
    IF kind = 'experience' THEN
      INSERT INTO character_xp (character_id, xp_id, value) VALUES (who, what, amount) ON DUPLICATE KEY UPDATE value = value + amount;
    ELSEIF kind = 'faction' THEN
      INSERT INTO character_faction (character_id, faction_id, value) VALUES (who, what, amount) ON DUPLICATE KEY UPDATE value = value + amount;
    ELSEIF kind = 'badge' THEN
      INSERT IGNORE INTO character_badges (character_id, badge_id) VALUES (who, what);
    ELSEIF kind = 'command' THEN
      INSERT IGNORE INTO character_learned_commands (character_id, command) VALUES (who, JSON_VALUE(one, '$.name'));
    ELSEIF kind = 'item' THEN
      WHILE amount > 0 DO
        SET answer = CONCAT(answer, ' ', sf_DefaultItemCreate(JSON_VALUE(one, '$.family'), what, who + 1, 0, 99, 0, 0, 0, '')), amount = amount - 1;
      END WHILE;
    END IF;
  END WHILE;

  DELETE FROM character_quest_counts WHERE character_id = who AND quest_id = quest;
  IF new_state = 'done' THEN
    -- its next time pays again
    SELECT d.repeatable, d.wait_seconds INTO again, pause FROM quest_definitions d WHERE d.quest_id = quest;
    SET paid = 0, wait = IF(again = 1 AND pause > 0, UNIX_TIMESTAMP() + pause, 0);
  ELSEIF onward = 1 THEN
    SET paid = GREATEST(paid, from_step);
  END IF;
  UPDATE character_quests q
     SET q.state = new_state, q.step = to_step, q.wait_until = wait, q.paid_step = paid,
         q.finished_at = IF(new_state = 'active', 0, UNIX_TIMESTAMP()), q.times_done = q.times_done + (new_state = 'done')
   WHERE q.character_id = who AND q.quest_id = quest;

  RETURN answer;

END $$

DELIMITER ;

SET SQL_MODE=@OLD_SQL_MODE;
