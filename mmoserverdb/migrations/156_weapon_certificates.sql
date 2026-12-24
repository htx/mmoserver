-- Which skill teaches the use of each weapon (KNOWN_ISSUES #95).
--
-- A player without it does 1% of the damage with the weapon and none of its specials
-- (ZoneServer, data/script/combat/rules.cs). A weapon that isn't in the table works for
-- everybody. To change a weapon, change its rows and start the zones again.
--
-- Belongs to the ZoneServer and the ChatServer that use it: the bazaar's descriptions
-- need the function below. Older ones don't notice either. Safe to run twice.
USE swganh;

CREATE TABLE IF NOT EXISTS weapon_certificates (
  item_type INT UNSIGNED NOT NULL COMMENT 'item_types.id',
  skill_id INT UNSIGNED NOT NULL COMMENT 'skills.skill_id: any of the weapon\'s rows will do',
  PRIMARY KEY (item_type, skill_id),
  CONSTRAINT fk_weapon_certificates_type FOREIGN KEY (item_type) REFERENCES item_types (id) ON DELETE CASCADE,
  CONSTRAINT fk_weapon_certificates_skill FOREIGN KEY (skill_id) REFERENCES skills (skill_id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

-- A weapon's certificate has the weapon's name in the client: "This certification allows
-- you to wield a T21 Rifle." is cert_rifle_t21 (string/en/cmd_d.stf), the T21 is
-- weapon_name:rifle_t21 (its object template). The skills that teach it are those of the
-- client's datatables/skill/skills.iff, as skills_skillcommands has them.
-- Left out: what every species is born with (the CDEF weapons, stone and survival
-- knife, heavy axe, wood staff, C12 grenade), and certificates nobody teaches (beam rifle).
INSERT IGNORE INTO weapon_certificates (item_type, skill_id)
SELECT t.id, l.skill_id
  FROM item_types t
  JOIN skillcommands c ON c.name = CONCAT('cert_', CASE
         -- Its name in the client; item_types has the file's.
         WHEN t.object_string = 'object/weapon/melee/sword/shared_sword_rantok.iff' THEN 'sword_blade_rantok'
         -- Lightsabers by their generation, whatever their hilt.
         WHEN t.object_string REGEXP '/crafted_saber/.*_one_handed_.*gen[1-4]\\.iff$'
           THEN CONCAT('onehandlightsaber_', LEFT(RIGHT(t.object_string, 8), 4))
         WHEN t.object_string REGEXP '/crafted_saber/.*_two_handed_.*gen[1-4]\\.iff$'
           THEN CONCAT('twohandlightsaber_', LEFT(RIGHT(t.object_string, 8), 4))
         WHEN t.object_string REGEXP '/crafted_saber/.*_polearm_.*gen[1-4]\\.iff$'
           THEN CONCAT('polearmlightsaber_', LEFT(RIGHT(t.object_string, 8), 4))
         WHEN t.object_string LIKE '%/crafted\_saber/%\_training.iff' THEN 'onehandlightsaber_training'
         ELSE t.stf_name
       END)
  JOIN skills_skillcommands l ON l.skillcommand_id = c.id
 WHERE t.object_string LIKE 'object/weapon/%'
   AND c.id NOT IN (SELECT b.skillcommand_id FROM skills_skillcommands b
                      JOIN skills s ON s.skill_id = b.skill_id
                     WHERE s.skill_name = 'species_human');

-- Weapons found on creatures and people whose skill the client names in their
-- description (string/en/weapon_detail.stf): "This weapon requires Pistol Techniques II
-- to use." The names are those of string/en/skl_n.stf.
INSERT IGNORE INTO weapon_certificates (item_type, skill_id)
SELECT t.id, s.skill_id
  FROM (SELECT 'pistol_de_10' AS weapon, 'combat_pistol_master' AS skill
        UNION ALL SELECT 'pistol_geonosian_sonic_blaster_loot', 'combat_pistol_ability_02'
        UNION ALL SELECT 'rifle_berserker', 'combat_rifleman_support_03'
        UNION ALL SELECT 'rifle_tenloss_dxr6_disruptor_loot', 'combat_rifleman_ability_02'
        UNION ALL SELECT 'lance_nightsister', 'combat_polearm_accuracy_02'
        -- "Swordsman - Techniques II": the second of the four Sword Techniques.
        UNION ALL SELECT 'sword_2h_blacksun_hack', 'combat_2hsword_speed_02') named
  JOIN item_types t ON t.stf_name = named.weapon AND t.object_string LIKE 'object/weapon/%'
  JOIN skills s ON s.skill_name = named.skill;

-- What the bazaar writes behind "Certified" for this character.
DROP FUNCTION IF EXISTS sf_WeaponCertified;

DELIMITER $$

CREATE FUNCTION sf_WeaponCertified(item BIGINT UNSIGNED, owner BIGINT UNSIGNED) RETURNS VARCHAR(3) CHARSET utf8
  READS SQL DATA SQL SECURITY INVOKER
BEGIN
  DECLARE taught, learned INT DEFAULT 0;

  -- A species' own skill counts whether or not the character has got it: those that
  -- came through the tutorial haven't.
  SELECT COUNT(*),
         COUNT(k.skill_id) + COUNT(r.skill_id)
    INTO taught, learned
    FROM items i
    JOIN weapon_certificates w ON w.item_type = i.item_type
    JOIN characters c ON c.id = owner
    LEFT JOIN character_skills k ON k.skill_id = w.skill_id AND k.character_id = c.id
    LEFT JOIN skills_species_required r ON r.skill_id = w.skill_id AND r.species_id = c.race_id
   WHERE i.id = item;

  RETURN IF(taught = 0 OR learned > 0, 'Yes', 'No');
END $$

DELIMITER ;
