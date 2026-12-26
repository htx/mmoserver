-- Which languages a species starts with, as the client's skill table and the language notes of the time have them. Everyone understands Basic,
-- but only humans had the skill for it; Wookiees understand it without speaking it; Twi'leks also have Lekku, their language of the head tails.
-- Without the skills a client garbles what its player hears. The ZoneServer lets a player who can't speak their language any more speak the first
-- one they can (a Wookiee: Shyriiwook).
--
-- Safe to run twice; an older ZoneServer runs with it as before.
USE swganh;

INSERT IGNORE INTO skills_species_required (skill_id, species_id)
  SELECT 644, species_id FROM skills_species_required WHERE skill_id = 641;
INSERT IGNORE INTO skills_species_required (skill_id, species_id) VALUES (666, 6), (667, 6), (668, 6);
DELETE FROM skills_species_required WHERE skill_id = 643 AND species_id = 4;

-- the characters there are already
INSERT IGNORE INTO character_skills (character_id, skill_id)
  SELECT c.id, s.skill_id FROM characters c JOIN skills_species_required s ON s.species_id = c.race_id
  WHERE s.skill_id IN (641, 642, 644, 666, 667, 668);
DELETE k FROM character_skills k JOIN characters c ON c.id = k.character_id WHERE k.skill_id = 643 AND c.race_id = 4;
