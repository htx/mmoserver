-- One of several rewards for a step of a quest, by chance or as the player chooses
-- (docs/QUESTS.md, "One of several"). Without this every reward of a step is given, as before.
-- Safe to run twice.
USE swganh;

ALTER TABLE quest_rewards
  ADD COLUMN IF NOT EXISTS one_of TINYINT(3) UNSIGNED NOT NULL DEFAULT 0 COMMENT 'of the rewards of a step with the same number one is given; 0: this one always',
  ADD COLUMN IF NOT EXISTS chosen TINYINT(1) UNSIGNED NOT NULL DEFAULT 0 COMMENT '1: the player chooses which; 0: chance does';
