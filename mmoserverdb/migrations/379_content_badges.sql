-- The way to the Village asks for four "content" badges now (docs/VILLAGE.md). The guides of 2004 say five, of the theme parks of Jabba, Nym and both
-- sides, the two of the Warren and nine of the Corvette. As long as only two could be earned here (Jabba's and one's own side's) it was two; with Nym's
-- and the Warren's two (377, 378) everybody can earn five, and one of them may be left out: our own choice until the Corvette is there.
--
-- Nobody loses what he has reached: who has all that was asked for until now is as if he had logged in before this, and the old man comes to him. Who is
-- on the way already isn't asked again anyway. A number that somebody has set himself stays.
--
-- Needs migration 367. Safe to run twice.
USE swganh;

INSERT INTO character_force_path (character_id, eligible_at, visit_at)
  SELECT c.id, UNIX_TIMESTAMP(), UNIX_TIMESTAMP() + 3600 + FLOOR(RAND() * 255600)
    FROM characters c
    LEFT JOIN character_force_path p ON (p.character_id = c.id)
   WHERE IFNULL(p.eligible_at, 0) = 0
     AND (SELECT value FROM jedi_settings WHERE name = 'badges_content') = 2
     AND (SELECT value FROM jedi_settings WHERE name = 'hologrind') = 0
     AND NOT EXISTS (SELECT 1 FROM jedi_settings s
                      WHERE s.name IN ('badges_master', 'badges_content', 'badges_exploration_jedi', 'badges_exploration_dangerous', 'badges_exploration_easy')
                        AND s.value > (SELECT COUNT(*) FROM character_badges h INNER JOIN badges b ON (b.Id = h.badge_id) INNER JOIN badge_categories k ON (k.Id = b.category)
                                        WHERE h.character_id = c.id AND CONCAT('badges_', k.name) = s.name))
  ON DUPLICATE KEY UPDATE eligible_at = VALUES(eligible_at), visit_at = VALUES(visit_at);

UPDATE jedi_settings
   SET value = 4, source = 'The guides say 5, of the theme parks of Jabba, Nym and both sides, the two of the Warren and nine of the Corvette. Without the Corvette everybody can earn five here (Jabba''s, Nym''s, his side''s, two in the Warren); 4, so that one may be left out: our own choice'
 WHERE name = 'badges_content' AND value = 2;
