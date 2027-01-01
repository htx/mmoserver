-- The newcomer's helper droid (docs/HELPER_DROID.md), written by tools/reference/helper_droid_sql.py: edit that, not this. A green R2 that gives everybody who begins
-- a few small tasks for each of the six starting professions, what they bring, and its gifts: fireworks, the release for one cloning, the voucher for one ticket, a
-- rented speederbike. Two new kinds of rewards for quests: credits to the bank, and some of a resource.
--
-- Needs migrations 230, 240 and 250, and the ZoneServer of the same day. Safe to run twice; without it no droid comes, and everything else is as before. Whoever is
-- there already, and out of the tutorial, gets one only with the next starting profession he learns.
USE swganh;

CREATE TABLE IF NOT EXISTS helper_settings (
  name VARCHAR(40) NOT NULL,
  value DOUBLE NOT NULL,
  source VARCHAR(255) NOT NULL,
  PRIMARY KEY (name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci COMMENT='the newcomer''s droid: what a server may want otherwise (docs/HELPER_DROID.md)';

CREATE TABLE IF NOT EXISTS helper_droids (
  character_id BIGINT UNSIGNED NOT NULL,
  name VARCHAR(40) NOT NULL DEFAULT '' COMMENT 'empty: he has never had one',
  state ENUM('none', 'here', 'back', 'gone') NOT NULL COMMENT 'here: in his datapad; back: he has destroyed it too early, and it comes again; gone: destroyed for good',
  older TINYINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '1: he was there before the droids',
  greeted TINYINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '1: it has asked him whether he would like to begin',
  played INT UNSIGNED NOT NULL DEFAULT 0 COMMENT 'seconds, since he came to his first planet; no longer counted once they are enough',
  seen_at BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT 'seconds since 1970, as all times here',
  was_out TINYINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '1: it was beside him, and is again after a journey',
  remind_at BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT 'then it asks once more; 0: it doesn''t',
  PRIMARY KEY (character_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci COMMENT='who has had a helper droid, and what has become of it';

ALTER TABLE quest_rewards MODIFY kind ENUM('credits', 'item', 'experience', 'faction', 'badge', 'command', 'bank', 'resource') NOT NULL
  COMMENT 'bank: credits that go there; resource: so much of some that is there now, what = resource_categories.typename';

INSERT IGNORE INTO helper_settings (name, value, source) VALUES
  ('kills', 10, 'client: brawler_quest_06, marksman_quest_05'),
  ('hides', 90, 'client: scout_quest_06'),
  ('first_hides', 3, 'client: scout_quest_03; as many bones'),
  ('rifles', 5, 'client: artisan_quest_05'),
  ('minerals', 8, 'client: artisan_quest_02'),
  ('metals', 19, 'client: artisan_quest_03'),
  ('listeners', 3, 'our own choice, for small servers; 7 in the client''s entertainer_quest_06'),
  ('patients', 2, 'our own choice, for small servers; 5 in the client''s medic_quest_06'),
  ('listen_seconds', 10, 'our own choice: who only passes by doesn''t count'),
  ('greets_after_seconds', 4, 'a player''s log of 2004: so long after the control device'),
  ('away_minutes', 10, 'our own choice: whoever was away for less has only travelled, or lost his connection, and isn''t greeted'),
  ('asks_again_minutes', 10, 'reconstructed: ''after a few minutes'' (a player''s post, 2004)'),
  ('returns_hours', 8, 'a player''s guide of 2004: destroyed by a character ''less than 8 game hours old'' it comes back'),
  ('special_seconds', 120, 'our own choice: Berserk and Center of Being count for a kill so long after they were used, in the same fight');

-- things
INSERT IGNORE INTO item_types (id, object_string, stf_name, stf_file, stf_detail_name, stf_detail_file, bazaar_category, equipSlots, equipRestrictions, complete, b_isSitable, container) VALUES
  (9941, 'object/tangible/item/new_player/shared_new_player_cloning_coupon.iff', 'new_player_cloning_coupon', 'new_player', 'new_player_cloning_coupon_d', 'new_player', 8205, '0', 0, 'No', 0, 0),
  (9942, 'object/tangible/item/new_player/shared_new_player_travel_coupon.iff', 'new_player_travel_coupon', 'new_player', 'new_player_travel_coupon_d', 'new_player', 8205, '0', 0, 'No', 0, 0),
  (9943, 'object/tangible/item/new_player/shared_new_player_vehicle_coupon.iff', 'new_player_vehicle_coupon', 'new_player', 'new_player_vehicle_coupon_d', 'new_player', 8205, '0', 0, 'No', 0, 0);

INSERT IGNORE INTO item_family_attribute_defaults (item_type_id, attribute_id, family_id, attribute_value, attribute_value_max, attribute_order, attribute_type)
  SELECT v.id, a.id, 9, v.value, '', IF(a.name = 'volume', 3, 5), 0 FROM (
    SELECT 9941 AS id, 'volume' AS name, '1' AS value
    UNION ALL SELECT 9941, 'original_name', '@new_player:new_player_cloning_coupon'
    UNION ALL SELECT 9941, 'no_trade', '1'
    UNION ALL SELECT 9942, 'volume', '1'
    UNION ALL SELECT 9942, 'original_name', '@new_player:new_player_travel_coupon'
    UNION ALL SELECT 9942, 'no_trade', '1'
    UNION ALL SELECT 9943, 'volume', '1'
    UNION ALL SELECT 9943, 'original_name', '@new_player:new_player_vehicle_coupon'
    UNION ALL SELECT 9943, 'no_trade', '1'
  ) v INNER JOIN attributes a ON (a.name = v.name);

-- the tasks of each profession, one step each, and each gift: given once in a life
INSERT IGNORE INTO quest_definitions (quest_id, name, repeatable, wait_seconds) VALUES
  (12901, 'helper_brawler', 0, 0),
  (12902, 'helper_marksman', 0, 0),
  (12903, 'helper_scout', 0, 0),
  (12904, 'helper_artisan', 0, 0),
  (12905, 'helper_entertainer', 0, 0),
  (12906, 'helper_medic', 0, 0),
  (12911, 'helper_fireworks', 0, 0),
  (12912, 'helper_cloning', 0, 0),
  (12913, 'helper_travel', 0, 0),
  (12914, 'helper_vehicle', 0, 0),
  (12915, 'helper_artisan_survey', 0, 0),
  (12916, 'helper_artisan_crafting', 0, 0),
  (12917, 'helper_scout_crafting', 0, 0),
  (12918, 'helper_medic_crafting', 0, 0),
  (12919, 'helper_entertainer_horn', 0, 0),
  (12920, 'helper_scout_camp', 0, 0),
  (12921, 'helper_medic_resources', 0, 0);

-- 100 credits a task, and the last one of each profession but the first 1,500
INSERT IGNORE INTO quest_rewards (quest_id, step, place, kind, what, item_family, item_type, amount, one_of, chosen, bundle) VALUES
  (12901, 1, 0, 'item', '', 10, 2281, 1, 1, 1, 0),
  (12901, 1, 1, 'item', '', 10, 2290, 1, 1, 1, 0),
  (12901, 1, 2, 'item', '', 10, 2276, 1, 1, 1, 0),
  (12901, 2, 0, 'bank', '', 0, 0, 100, 0, 0, 0),
  (12901, 2, 1, 'experience', 'combat_meleespecialize_unarmed', 0, 0, 60, 2, 1, 0),
  (12901, 2, 2, 'experience', 'combat_meleespecialize_onehand', 0, 0, 60, 2, 1, 0),
  (12901, 2, 3, 'experience', 'combat_meleespecialize_twohand', 0, 0, 60, 2, 1, 0),
  (12901, 2, 4, 'experience', 'combat_meleespecialize_polearm', 0, 0, 60, 2, 1, 0),
  (12901, 2, 5, 'experience', 'combat_rangedspecialize_pistol', 0, 0, 60, 2, 1, 0),
  (12901, 2, 6, 'experience', 'combat_rangedspecialize_carbine', 0, 0, 60, 2, 1, 0),
  (12901, 2, 7, 'experience', 'combat_rangedspecialize_rifle', 0, 0, 60, 2, 1, 0),
  (12901, 2, 8, 'experience', 'combat_general', 0, 0, 60, 2, 1, 0),
  (12901, 3, 0, 'bank', '', 0, 0, 100, 0, 0, 0),
  (12901, 3, 1, 'experience', 'combat_meleespecialize_unarmed', 0, 0, 70, 2, 1, 0),
  (12901, 3, 2, 'experience', 'combat_meleespecialize_onehand', 0, 0, 70, 2, 1, 0),
  (12901, 3, 3, 'experience', 'combat_meleespecialize_twohand', 0, 0, 70, 2, 1, 0),
  (12901, 3, 4, 'experience', 'combat_meleespecialize_polearm', 0, 0, 70, 2, 1, 0),
  (12901, 3, 5, 'experience', 'combat_rangedspecialize_pistol', 0, 0, 70, 2, 1, 0),
  (12901, 3, 6, 'experience', 'combat_rangedspecialize_carbine', 0, 0, 70, 2, 1, 0),
  (12901, 3, 7, 'experience', 'combat_rangedspecialize_rifle', 0, 0, 70, 2, 1, 0),
  (12901, 3, 8, 'experience', 'combat_general', 0, 0, 70, 2, 1, 0),
  (12901, 4, 0, 'bank', '', 0, 0, 100, 0, 0, 0),
  (12901, 4, 1, 'experience', 'combat_meleespecialize_unarmed', 0, 0, 70, 2, 1, 0),
  (12901, 4, 2, 'experience', 'combat_meleespecialize_onehand', 0, 0, 70, 2, 1, 0),
  (12901, 4, 3, 'experience', 'combat_meleespecialize_twohand', 0, 0, 70, 2, 1, 0),
  (12901, 4, 4, 'experience', 'combat_meleespecialize_polearm', 0, 0, 70, 2, 1, 0),
  (12901, 4, 5, 'experience', 'combat_rangedspecialize_pistol', 0, 0, 70, 2, 1, 0),
  (12901, 4, 6, 'experience', 'combat_rangedspecialize_carbine', 0, 0, 70, 2, 1, 0),
  (12901, 4, 7, 'experience', 'combat_rangedspecialize_rifle', 0, 0, 70, 2, 1, 0),
  (12901, 4, 8, 'experience', 'combat_general', 0, 0, 70, 2, 1, 0),
  (12901, 5, 0, 'bank', '', 0, 0, 100, 0, 0, 0),
  (12901, 5, 1, 'experience', 'combat_meleespecialize_unarmed', 0, 0, 70, 2, 1, 0),
  (12901, 5, 2, 'experience', 'combat_meleespecialize_onehand', 0, 0, 70, 2, 1, 0),
  (12901, 5, 3, 'experience', 'combat_meleespecialize_twohand', 0, 0, 70, 2, 1, 0),
  (12901, 5, 4, 'experience', 'combat_meleespecialize_polearm', 0, 0, 70, 2, 1, 0),
  (12901, 5, 5, 'experience', 'combat_rangedspecialize_pistol', 0, 0, 70, 2, 1, 0),
  (12901, 5, 6, 'experience', 'combat_rangedspecialize_carbine', 0, 0, 70, 2, 1, 0),
  (12901, 5, 7, 'experience', 'combat_rangedspecialize_rifle', 0, 0, 70, 2, 1, 0),
  (12901, 5, 8, 'experience', 'combat_general', 0, 0, 70, 2, 1, 0),
  (12901, 6, 0, 'bank', '', 0, 0, 100, 1, 1, 0),
  (12901, 6, 1, 'bank', '', 0, 0, 1500, 1, 1, 0),
  (12901, 6, 2, 'experience', 'combat_meleespecialize_unarmed', 0, 0, 250, 2, 1, 0),
  (12901, 6, 3, 'experience', 'combat_meleespecialize_onehand', 0, 0, 250, 2, 1, 0),
  (12901, 6, 4, 'experience', 'combat_meleespecialize_twohand', 0, 0, 250, 2, 1, 0),
  (12901, 6, 5, 'experience', 'combat_meleespecialize_polearm', 0, 0, 250, 2, 1, 0),
  (12901, 6, 6, 'experience', 'combat_rangedspecialize_pistol', 0, 0, 250, 2, 1, 0),
  (12901, 6, 7, 'experience', 'combat_rangedspecialize_carbine', 0, 0, 250, 2, 1, 0),
  (12901, 6, 8, 'experience', 'combat_rangedspecialize_rifle', 0, 0, 250, 2, 1, 0),
  (12901, 6, 9, 'experience', 'combat_general', 0, 0, 250, 2, 1, 0),
  (12902, 1, 0, 'item', '', 10, 2326, 1, 1, 1, 0),
  (12902, 1, 1, 'item', '', 10, 2307, 1, 1, 1, 0),
  (12902, 1, 2, 'item', '', 10, 2344, 1, 1, 1, 0),
  (12902, 2, 0, 'bank', '', 0, 0, 100, 0, 0, 0),
  (12902, 2, 1, 'experience', 'combat_meleespecialize_unarmed', 0, 0, 60, 2, 1, 0),
  (12902, 2, 2, 'experience', 'combat_meleespecialize_onehand', 0, 0, 60, 2, 1, 0),
  (12902, 2, 3, 'experience', 'combat_meleespecialize_twohand', 0, 0, 60, 2, 1, 0),
  (12902, 2, 4, 'experience', 'combat_meleespecialize_polearm', 0, 0, 60, 2, 1, 0),
  (12902, 2, 5, 'experience', 'combat_rangedspecialize_pistol', 0, 0, 60, 2, 1, 0),
  (12902, 2, 6, 'experience', 'combat_rangedspecialize_carbine', 0, 0, 60, 2, 1, 0),
  (12902, 2, 7, 'experience', 'combat_rangedspecialize_rifle', 0, 0, 60, 2, 1, 0),
  (12902, 2, 8, 'experience', 'combat_general', 0, 0, 60, 2, 1, 0),
  (12902, 3, 0, 'bank', '', 0, 0, 100, 0, 0, 0),
  (12902, 3, 1, 'experience', 'combat_meleespecialize_unarmed', 0, 0, 70, 2, 1, 0),
  (12902, 3, 2, 'experience', 'combat_meleespecialize_onehand', 0, 0, 70, 2, 1, 0),
  (12902, 3, 3, 'experience', 'combat_meleespecialize_twohand', 0, 0, 70, 2, 1, 0),
  (12902, 3, 4, 'experience', 'combat_meleespecialize_polearm', 0, 0, 70, 2, 1, 0),
  (12902, 3, 5, 'experience', 'combat_rangedspecialize_pistol', 0, 0, 70, 2, 1, 0),
  (12902, 3, 6, 'experience', 'combat_rangedspecialize_carbine', 0, 0, 70, 2, 1, 0),
  (12902, 3, 7, 'experience', 'combat_rangedspecialize_rifle', 0, 0, 70, 2, 1, 0),
  (12902, 3, 8, 'experience', 'combat_general', 0, 0, 70, 2, 1, 0),
  (12902, 4, 0, 'bank', '', 0, 0, 100, 0, 0, 0),
  (12902, 4, 1, 'experience', 'combat_meleespecialize_unarmed', 0, 0, 70, 2, 1, 0),
  (12902, 4, 2, 'experience', 'combat_meleespecialize_onehand', 0, 0, 70, 2, 1, 0),
  (12902, 4, 3, 'experience', 'combat_meleespecialize_twohand', 0, 0, 70, 2, 1, 0),
  (12902, 4, 4, 'experience', 'combat_meleespecialize_polearm', 0, 0, 70, 2, 1, 0),
  (12902, 4, 5, 'experience', 'combat_rangedspecialize_pistol', 0, 0, 70, 2, 1, 0),
  (12902, 4, 6, 'experience', 'combat_rangedspecialize_carbine', 0, 0, 70, 2, 1, 0),
  (12902, 4, 7, 'experience', 'combat_rangedspecialize_rifle', 0, 0, 70, 2, 1, 0),
  (12902, 4, 8, 'experience', 'combat_general', 0, 0, 70, 2, 1, 0),
  (12902, 5, 0, 'bank', '', 0, 0, 100, 1, 1, 0),
  (12902, 5, 1, 'bank', '', 0, 0, 1500, 1, 1, 0),
  (12902, 5, 2, 'experience', 'combat_meleespecialize_unarmed', 0, 0, 250, 2, 1, 0),
  (12902, 5, 3, 'experience', 'combat_meleespecialize_onehand', 0, 0, 250, 2, 1, 0),
  (12902, 5, 4, 'experience', 'combat_meleespecialize_twohand', 0, 0, 250, 2, 1, 0),
  (12902, 5, 5, 'experience', 'combat_meleespecialize_polearm', 0, 0, 250, 2, 1, 0),
  (12902, 5, 6, 'experience', 'combat_rangedspecialize_pistol', 0, 0, 250, 2, 1, 0),
  (12902, 5, 7, 'experience', 'combat_rangedspecialize_carbine', 0, 0, 250, 2, 1, 0),
  (12902, 5, 8, 'experience', 'combat_rangedspecialize_rifle', 0, 0, 250, 2, 1, 0),
  (12902, 5, 9, 'experience', 'combat_general', 0, 0, 250, 2, 1, 0),
  (12903, 2, 0, 'bank', '', 0, 0, 100, 0, 0, 0),
  (12903, 2, 1, 'experience', 'scout', 0, 0, 60, 0, 0, 0),
  (12903, 3, 0, 'bank', '', 0, 0, 100, 0, 0, 0),
  (12903, 3, 1, 'experience', 'scout', 0, 0, 70, 0, 0, 0),
  (12903, 4, 0, 'bank', '', 0, 0, 100, 0, 0, 0),
  (12903, 4, 1, 'experience', 'scout', 0, 0, 70, 0, 0, 0),
  (12903, 5, 0, 'bank', '', 0, 0, 100, 0, 0, 0),
  (12903, 5, 1, 'experience', 'camp', 0, 0, 50, 0, 0, 0),
  (12903, 6, 0, 'bank', '', 0, 0, 100, 1, 1, 0),
  (12903, 6, 1, 'bank', '', 0, 0, 1500, 1, 1, 0),
  (12903, 6, 2, 'experience', 'scout', 0, 0, 250, 0, 0, 0),
  (12904, 1, 0, 'bank', '', 0, 0, 100, 0, 0, 0),
  (12904, 1, 1, 'experience', 'resource_harvesting_inorganic', 0, 0, 60, 0, 0, 0),
  (12904, 2, 0, 'bank', '', 0, 0, 100, 0, 0, 0),
  (12904, 2, 1, 'experience', 'resource_harvesting_inorganic', 0, 0, 70, 0, 0, 0),
  (12904, 3, 0, 'bank', '', 0, 0, 100, 0, 0, 0),
  (12904, 3, 1, 'experience', 'resource_harvesting_inorganic', 0, 0, 70, 0, 0, 0),
  (12904, 4, 0, 'bank', '', 0, 0, 100, 0, 0, 0),
  (12904, 4, 1, 'experience', 'crafting_general', 0, 0, 70, 0, 0, 0),
  (12904, 5, 0, 'bank', '', 0, 0, 100, 1, 1, 0),
  (12904, 5, 1, 'bank', '', 0, 0, 1500, 1, 1, 0),
  (12904, 5, 2, 'experience', 'crafting_general', 0, 0, 250, 0, 0, 0),
  (12905, 1, 0, 'bank', '', 0, 0, 100, 0, 0, 0),
  (12905, 1, 1, 'experience', 'dance', 0, 0, 60, 0, 0, 0),
  (12905, 2, 0, 'bank', '', 0, 0, 100, 0, 0, 0),
  (12905, 2, 1, 'experience', 'music', 0, 0, 70, 0, 0, 0),
  (12905, 3, 0, 'bank', '', 0, 0, 100, 1, 1, 1),
  (12905, 3, 1, 'experience', 'imagedesigner', 0, 0, 70, 1, 1, 1),
  (12905, 3, 2, 'bank', '', 0, 0, 0, 1, 1, 0),
  (12905, 4, 0, 'bank', '', 0, 0, 100, 0, 0, 0),
  (12905, 4, 1, 'experience', 'dance', 0, 0, 70, 2, 1, 0),
  (12905, 4, 2, 'experience', 'music', 0, 0, 70, 2, 1, 0),
  (12905, 5, 0, 'bank', '', 0, 0, 100, 0, 0, 0),
  (12905, 5, 1, 'experience', 'entertainer_healing', 0, 0, 70, 0, 0, 0),
  (12905, 6, 0, 'bank', '', 0, 0, 100, 1, 1, 0),
  (12905, 6, 1, 'bank', '', 0, 0, 1500, 1, 1, 0),
  (12905, 6, 2, 'experience', 'dance', 0, 0, 250, 2, 1, 0),
  (12905, 6, 3, 'experience', 'music', 0, 0, 250, 2, 1, 0),
  (12906, 2, 0, 'bank', '', 0, 0, 100, 0, 0, 0),
  (12906, 2, 1, 'experience', 'medical', 0, 0, 60, 0, 0, 0),
  (12906, 3, 0, 'bank', '', 0, 0, 100, 0, 0, 0),
  (12906, 3, 1, 'experience', 'medical', 0, 0, 70, 0, 0, 0),
  (12906, 4, 0, 'bank', '', 0, 0, 100, 0, 0, 0),
  (12906, 4, 1, 'experience', 'medical', 0, 0, 70, 0, 0, 0),
  (12906, 5, 0, 'bank', '', 0, 0, 100, 0, 0, 0),
  (12906, 5, 1, 'experience', 'crafting_medicine_general', 0, 0, 70, 0, 0, 0),
  (12906, 6, 0, 'bank', '', 0, 0, 100, 1, 1, 0),
  (12906, 6, 1, 'bank', '', 0, 0, 1500, 1, 1, 0),
  (12906, 6, 2, 'experience', 'medical', 0, 0, 250, 0, 0, 0),
  (12911, 1, 0, 'item', '', 19, 1754, 1, 1, 0, 0),
  (12911, 1, 1, 'item', '', 19, 1755, 1, 1, 0, 0),
  (12911, 1, 2, 'item', '', 19, 1756, 1, 1, 0, 0),
  (12911, 1, 3, 'item', '', 19, 1757, 1, 1, 0, 0),
  (12911, 1, 4, 'item', '', 19, 1758, 1, 1, 0, 0),
  (12912, 1, 0, 'item', '', 9, 9941, 1, 0, 0, 0),
  (12913, 1, 0, 'item', '', 9, 9942, 1, 0, 0, 0),
  (12914, 1, 0, 'item', '', 9, 9943, 1, 0, 0, 0),
  (12915, 1, 0, 'item', '', 1, 7, 1, 0, 0, 0),
  (12916, 1, 0, 'item', '', 3, 12, 1, 0, 0, 0),
  (12917, 1, 0, 'item', '', 3, 12, 1, 0, 0, 0),
  (12918, 1, 0, 'item', '', 3, 12, 1, 0, 0, 0),
  (12919, 1, 0, 'item', '', 11, 1313, 1, 0, 0, 0),
  (12920, 1, 0, 'item', '', 25, 1970, 1, 0, 0, 0),
  (12921, 1, 0, 'resource', 'organic', 0, 0, 8, 0, 0, 0),
  (12921, 1, 1, 'resource', 'inorganic', 0, 0, 8, 0, 0, 0);

-- Those who were there before the droids: they have played long enough to send one away for good. Once only, or the newcomers since would be among them.
INSERT IGNORE INTO helper_droids (character_id, state, older, greeted, played)
  SELECT c.id, 'none', 1, 0, 28800 FROM characters c WHERE c.planet_id != 41 AND NOT EXISTS (SELECT 1 FROM config_zone_scripts s WHERE s.file = 'script/quests/helper/helper.cs');

-- where it can be, and where one only passes through
INSERT INTO config_zone_scripts (planet_id, file, priority)
  SELECT 0, 'script/quests/helper/helper.cs', 0 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM config_zone_scripts WHERE planet_id = 0 AND file = 'script/quests/helper/helper.cs');

INSERT INTO config_zone_scripts (planet_id, file, priority)
  SELECT 1, 'script/quests/helper/helper.cs', 0 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM config_zone_scripts WHERE planet_id = 1 AND file = 'script/quests/helper/helper.cs');

INSERT INTO config_zone_scripts (planet_id, file, priority)
  SELECT 2, 'script/quests/helper/helper.cs', 0 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM config_zone_scripts WHERE planet_id = 2 AND file = 'script/quests/helper/helper.cs');

INSERT INTO config_zone_scripts (planet_id, file, priority)
  SELECT 3, 'script/quests/helper/helper.cs', 0 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM config_zone_scripts WHERE planet_id = 3 AND file = 'script/quests/helper/helper.cs');

INSERT INTO config_zone_scripts (planet_id, file, priority)
  SELECT 4, 'script/quests/helper/helper.cs', 0 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM config_zone_scripts WHERE planet_id = 4 AND file = 'script/quests/helper/helper.cs');

INSERT INTO config_zone_scripts (planet_id, file, priority)
  SELECT 5, 'script/quests/helper/helper.cs', 0 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM config_zone_scripts WHERE planet_id = 5 AND file = 'script/quests/helper/helper.cs');

INSERT INTO config_zone_scripts (planet_id, file, priority)
  SELECT 6, 'script/quests/helper/helper.cs', 0 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM config_zone_scripts WHERE planet_id = 6 AND file = 'script/quests/helper/helper.cs');

INSERT INTO config_zone_scripts (planet_id, file, priority)
  SELECT 7, 'script/quests/helper/helper.cs', 0 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM config_zone_scripts WHERE planet_id = 7 AND file = 'script/quests/helper/helper.cs');

INSERT INTO config_zone_scripts (planet_id, file, priority)
  SELECT 8, 'script/quests/helper/helper.cs', 0 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM config_zone_scripts WHERE planet_id = 8 AND file = 'script/quests/helper/helper.cs');

INSERT INTO config_zone_scripts (planet_id, file, priority)
  SELECT 9, 'script/quests/helper/helper.cs', 0 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM config_zone_scripts WHERE planet_id = 9 AND file = 'script/quests/helper/helper.cs');

INSERT INTO config_zone_scripts (planet_id, file, priority)
  SELECT 10, 'script/quests/helper/helper.cs', 0 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM config_zone_scripts WHERE planet_id = 10 AND file = 'script/quests/helper/helper.cs');

INSERT INTO config_zone_scripts (planet_id, file, priority)
  SELECT 12, 'script/quests/helper/helper.cs', 0 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM config_zone_scripts WHERE planet_id = 12 AND file = 'script/quests/helper/helper.cs');

INSERT INTO config_zone_scripts (planet_id, file, priority)
  SELECT 13, 'script/quests/helper/helper.cs', 0 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM config_zone_scripts WHERE planet_id = 13 AND file = 'script/quests/helper/helper.cs');

INSERT INTO config_zone_scripts (planet_id, file, priority)
  SELECT 14, 'script/quests/helper/helper.cs', 0 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM config_zone_scripts WHERE planet_id = 14 AND file = 'script/quests/helper/helper.cs');

INSERT INTO config_zone_scripts (planet_id, file, priority)
  SELECT 18, 'script/quests/helper/helper.cs', 0 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM config_zone_scripts WHERE planet_id = 18 AND file = 'script/quests/helper/helper.cs');

INSERT INTO config_zone_scripts (planet_id, file, priority)
  SELECT 19, 'script/quests/helper/helper.cs', 0 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM config_zone_scripts WHERE planet_id = 19 AND file = 'script/quests/helper/helper.cs');

INSERT INTO config_zone_scripts (planet_id, file, priority)
  SELECT 20, 'script/quests/helper/helper.cs', 0 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM config_zone_scripts WHERE planet_id = 20 AND file = 'script/quests/helper/helper.cs');

INSERT INTO config_zone_scripts (planet_id, file, priority)
  SELECT 22, 'script/quests/helper/helper.cs', 0 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM config_zone_scripts WHERE planet_id = 22 AND file = 'script/quests/helper/helper.cs');

INSERT INTO config_zone_scripts (planet_id, file, priority)
  SELECT 24, 'script/quests/helper/helper.cs', 0 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM config_zone_scripts WHERE planet_id = 24 AND file = 'script/quests/helper/helper.cs');

INSERT INTO config_zone_scripts (planet_id, file, priority)
  SELECT 31, 'script/quests/helper/helper.cs', 0 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM config_zone_scripts WHERE planet_id = 31 AND file = 'script/quests/helper/helper.cs');

INSERT INTO config_zone_scripts (planet_id, file, priority)
  SELECT 42, 'script/quests/helper/helper.cs', 0 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM config_zone_scripts WHERE planet_id = 42 AND file = 'script/quests/helper/helper.cs');

-- Credits to the bank and resources as rewards (docs/QUESTS.md), and the paper for a vehicle.
DROP FUNCTION IF EXISTS `sf_QuestStep`;

DELIMITER $$

/*!50003 SET @TEMP_SQL_MODE=@@SQL_MODE, SQL_MODE='STRICT_TRANS_TABLES,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ $$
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
-- item's; a resource's `id` is its category, `family` the planet where there is some of it now.
-- Things last: they read tables without a lock.
-- Whether there is room for things is for the zone to know, before it asks.
--
-- Returns 1 and the ids of the new things (r1234: of some resource), 2 if he had been paid for that step before, or,
-- with nothing changed,
--  -2 he isn't at that step (any more)     -4 so many credits can't be carried
-- It fails, and nothing has changed, if there is no such resource anywhere.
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
  DECLARE found BIGINT UNSIGNED;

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
    ELSEIF kind = 'bank' THEN
      UPDATE banks b SET b.credits = LEAST(b.credits + amount, 2147483647) WHERE b.id = who + 4;
    ELSEIF kind = 'item' THEN
      WHILE amount > 0 DO
        SET answer = CONCAT(answer, ' ', sf_DefaultItemCreate(JSON_VALUE(one, '$.family'), what, who + 1, 0, 99, 0, 0, 0, '')), amount = amount - 1;
      END WHILE;
    ELSEIF kind = 'resource' THEN
      -- what is to be found on his planet first
      SET found = NULL;
      WITH RECURSIVE under (id) AS (SELECT what UNION SELECT c.id FROM resource_categories c INNER JOIN under u ON (c.parent_id = u.id))
        SELECT r.id INTO found FROM resources r INNER JOIN resource_template t ON (t.id = r.type_id)
          LEFT JOIN resources_spawn_config s ON (s.resource_id = r.id AND s.planet_id = JSON_VALUE(one, '$.family'))
         WHERE r.active = 1 AND t.category_id IN (SELECT id FROM under) ORDER BY s.resource_id IS NULL, RAND() LIMIT 1;
      IF found IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'no such resource';		-- and nothing of all this has happened
      END IF;
      SET answer = CONCAT(answer, ' r', sf_ResourceContainerCreate(found, who + 1, 0, 0, 0, 99, amount));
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
/*!50003 SET SESSION SQL_MODE=@TEMP_SQL_MODE */  $$

DELIMITER ;

DROP FUNCTION IF EXISTS `sf_RentalCreate`;

DELIMITER $$

/*!50003 SET @TEMP_SQL_MODE=@@SQL_MODE, SQL_MODE='STRICT_TRANS_TABLES,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ $$
CREATE FUNCTION `sf_RentalCreate`(paper BIGINT(20) UNSIGNED, who BIGINT(20) UNSIGNED, uses INT(11)) RETURNS bigint(20) SQL SECURITY INVOKER
BEGIN

--
-- A newcomer's vehicle rental (item_types 9943): the paper goes, and a speederbike that can be
-- called so often is in his datapad; both or neither. Returns the vehicle, or 0 if the paper is
-- gone already.
--

  DECLARE there INT DEFAULT 0;
  DECLARE vehicle BIGINT DEFAULT 0;
  DECLARE speederbike INT;

  DECLARE CONTINUE HANDLER FOR NOT FOUND BEGIN END;

  -- vehicles get their numbers one after the other: the next one waits here
  SELECT t.id INTO speederbike FROM vehicle_types t WHERE t.id = 7 FOR UPDATE;

  SELECT 1 INTO there FROM items i WHERE i.id = paper AND i.item_type = 9943 FOR UPDATE;
  IF there = 0 THEN
    RETURN 0;
  END IF;

  -- by the deed of a speederbike
  SET vehicle = sf_DefaultVehicleCreate(1737, who);
  IF IFNULL(vehicle, 0) = 0 THEN
    RETURN 0;
  END IF;
  INSERT INTO vehicle_attributes (vehicles_id, attribute_id, attribute_value, attribute_order)
    SELECT vehicle, a.id, uses, 14 FROM attributes a WHERE a.name = 'new_player_vehicle_uses_left';
  DELETE FROM item_attributes WHERE item_id = paper;
  DELETE FROM items WHERE id = paper;

  RETURN vehicle;

END $$
/*!50003 SET SESSION SQL_MODE=@TEMP_SQL_MODE */  $$

DELIMITER ;

