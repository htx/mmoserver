-- Multi Target Shot (multiTargetShot) asked for no ability, as in the client's
-- command table, and fits every weapon: anybody could use it, at 2.5 times the
-- damage and no extra time. No skill grants it (Multi Target Pistol Shot is the
-- pistoleers' own). It asks for its own name now, like every other special.
USE swganh;

UPDATE command_table SET characterability = 'multiTargetShot'
  WHERE commandname = 'multiTargetShot' AND characterability = '';
