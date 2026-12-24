-- The key of an account's last login (KNOWN_ISSUES #91).
--
-- The LoginServer makes a new one at every login and gives it to the client, the
-- ConnectionServer lets in who comes with it. Until now it let in whoever named an
-- account that had logged in.
--
-- Belongs to the LoginServer and the ConnectionServer that use it: without this column
-- nobody can log in with them, and they only work together. Older ones don't notice it.
-- Safe to run twice.
USE swganh;

ALTER TABLE account
  ADD COLUMN IF NOT EXISTS account_login_key CHAR(32) DEFAULT NULL COMMENT 'the key of the last login, hex';
