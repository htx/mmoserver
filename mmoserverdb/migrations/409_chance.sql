-- The Twi'lek who is hunted for a disk (docs/CHANCE.md), written by tools/reference/chance_sql.py: edit that, not this. Who she and the troopers are,
-- what she says (keys of the client's texts), the disk, and how often somebody meets her. data/script/quests/chance does the rest.
--
-- Safe to run twice; without it nobody meets her.
USE swganh;

CREATE TABLE IF NOT EXISTS chance_meetings (
  name VARCHAR(32) NOT NULL,
  planet_id INT(10) UNSIGNED NOT NULL,
  minutes FLOAT NOT NULL COMMENT 'somebody in the open meets them about so often; 0: never',
  PRIMARY KEY (name, planet_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COMMENT='who is met by chance in the wild';

-- things
INSERT IGNORE INTO item_types (id, object_string, stf_name, stf_file, stf_detail_name, stf_detail_file, bazaar_category, equipSlots, equipRestrictions, complete, b_isSitable, container) VALUES
  (10151, 'object/tangible/loot/misc/shared_datadisk_corrupt.iff', 'itemname', 'poi/mysteriousdisk/basic', 'datadisk_corrupt', 'item_d', 8205, '0', 0, 'No', 0, 0);

INSERT IGNORE INTO item_family_attribute_defaults (item_type_id, attribute_id, family_id, attribute_value, attribute_value_max, attribute_order, attribute_type)
  SELECT v.id, a.id, 9, v.value, '', IF(a.name = 'volume', 3, 5), 0 FROM (
    SELECT 10151 AS id, 'volume' AS name, '1' AS value
    UNION ALL SELECT 10151, 'original_name', '@poi/mysteriousdisk/basic:itemname'
  ) v INNER JOIN attributes a ON (a.name = v.name);

DROP TEMPORARY TABLE IF EXISTS giver_people;
CREATE TEMPORARY TABLE giver_people (id BIGINT PRIMARY KEY, base BIGINT, model VARCHAR(128), name VARCHAR(64), level INT, ham_min INT, ham_max INT, damage_min INT, damage_max INT, xp INT, grp VARCHAR(64)) DEFAULT CHARSET=utf8;
INSERT INTO giver_people VALUES
  (25871, 12109, 'object/mobile/shared_dressed_dancer_trainer_twk_female_01.iff', 'mission_slave_twilek_female', 1, 300, 300, 27, 35, 3, NULL),
  (25872, 12110, 'object/mobile/shared_dressed_stormtrooper_m.iff', 'stormtrooper', 12, 1245, 1550, 125, 135, 520, NULL);

INSERT IGNORE INTO non_persistent_npcs (id, family, species_id, loot_group_id, type, stf_variable_id, stf_file_id, level, faction, posture, moodID, state, scale)
  SELECT p.id, n.family, n.species_id, n.loot_group_id, IFNULL(p.model, n.type), IFNULL(p.name, n.stf_variable_id), n.stf_file_id, p.level, n.faction, n.posture, n.moodID, n.state, n.scale
    FROM giver_people p INNER JOIN non_persistent_npcs n ON (n.id = p.base);
INSERT INTO non_persistent_npc_attributes (npc_id, attribute_id, value, `order`)
  SELECT p.id, a.attribute_id, CASE t.name WHEN 'creature_ham_min' THEN p.ham_min WHEN 'creature_ham_max' THEN p.ham_max WHEN 'creature_damage_min' THEN p.damage_min WHEN 'creature_damage_max' THEN p.damage_max
         WHEN 'creature_xp' THEN p.xp WHEN 'creature_faction_points' THEN GREATEST(1, FLOOR(p.ham_max / 100)) WHEN 'creature_social_group' THEN IFNULL(p.grp, a.value)
         WHEN 'creature_is_aggressive' THEN 0 WHEN 'creature_is_roaming' THEN 0 WHEN 'stalking' THEN 0
         ELSE IF(t.name IN ('creature_health', 'creature_action', 'creature_mind', 'creature_constitution', 'creature_focus', 'creature_quickness', 'creature_stamina', 'creature_strength', 'creature_willpower'), FLOOR((p.ham_min + p.ham_max) / 2), a.value) END, a.`order`
    FROM giver_people p INNER JOIN non_persistent_npc_attributes a ON (a.npc_id = p.base) INNER JOIN attributes t ON (t.id = a.attribute_id)
   WHERE NOT EXISTS (SELECT 1 FROM non_persistent_npc_attributes b WHERE b.npc_id = p.id);
DROP TEMPORARY TABLE giver_people;

INSERT IGNORE INTO conversations (id, description) VALUES
  (3186, 'a chance meeting: twilek');

INSERT IGNORE INTO conversation_options (id, customText, stf_file, stf_variable, event, pageLink) VALUES
  (486101, '', 'poi/mysteriousdisk/basic', 'r_m_greet_who', 301, 2);

INSERT IGNORE INTO conversation_option_batches (id, option_id) VALUES
  (486101, 486101);

INSERT IGNORE INTO conversation_pages (conversation_id, page, customText, stfFile, stfVariable, option_batch, animation) VALUES
  (3186, 1, '', 'poi/mysteriousdisk/basic', 'm_greet', 486101, 0),
  (3186, 2, '', 'poi/mysteriousdisk/basic', 'm_theycome', 0, 0);

INSERT INTO non_persistent_npc_attributes (npc_id, attribute_id, value, `order`)
  SELECT v.owner, a.id, v.value, 0 FROM (
    SELECT 25871 AS owner, 'base_conversation' AS name, '3186' AS value
  ) v INNER JOIN attributes a ON (a.name = v.name)
  WHERE NOT EXISTS (SELECT 1 FROM non_persistent_npc_attributes t WHERE t.npc_id = v.owner AND t.attribute_id = a.id);

INSERT IGNORE INTO chance_meetings (name, planet_id, minutes) VALUES
  ('disk', 8, 45);

INSERT INTO config_zone_scripts (planet_id, file, priority)
  SELECT 8, 'script/quests/chance/disk.cs', 0 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM config_zone_scripts WHERE planet_id = 8 AND file = 'script/quests/chance/disk.cs');

