-- The theater managers' quest, "Crowd Pleaser" (docs/CROWD_PLEASER.md). Written
-- by tools/reference/crowd_pleaser_sql.py; edit that, not this. The lines and
-- the course of the quest are the client's (keys only); the pay, the lengths
-- of the shows and the audience are RECONSTRUCTED: a server tunes them here.

SET FOREIGN_KEY_CHECKS = 0;

-- The shows (0: the audition, its seconds for each step, its audience the
-- judges). The manager and the messages say the people and the wait too.
CREATE TABLE IF NOT EXISTS swganh.crowd_pleaser_shows (
  show_number tinyint(3) unsigned NOT NULL,
  people smallint(5) unsigned NOT NULL COMMENT 'to entertain before it',
  wait_seconds smallint(5) unsigned NOT NULL COMMENT 'until it starts',
  show_seconds smallint(5) unsigned NOT NULL,
  audience tinyint(3) unsigned NOT NULL,
  payment int(10) unsigned NOT NULL,
  PRIMARY KEY (show_number)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;
INSERT IGNORE INTO swganh.crowd_pleaser_shows (show_number, people, wait_seconds, show_seconds, audience, payment) VALUES
  (0, 0, 30, 30, 3, 500),
  (1, 10, 180, 120, 10, 1000),
  (2, 20, 150, 150, 14, 2000),
  (3, 30, 120, 180, 18, 5000);

-- Who comes: judges and audience (non_persistent_npcs).
CREATE TABLE IF NOT EXISTS swganh.crowd_pleaser_npcs (
  npc_template bigint(20) unsigned NOT NULL,
  judge tinyint(1) unsigned NOT NULL,
  PRIMARY KEY (npc_template)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;

-- The hall's seats, in its cell: where the judges and the audience sit.
CREATE TABLE IF NOT EXISTS swganh.crowd_pleaser_seats (
  x float NOT NULL,
  y float NOT NULL,
  z float NOT NULL,
  facing float NOT NULL COMMENT 'radians',
  PRIMARY KEY (x, z)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;

-- How far a character is, in each art (0 dancing, 1 music; CrowdPleaser.h),
-- and whom they have entertained for the promotion they are at.
CREATE TABLE IF NOT EXISTS swganh.crowd_pleaser_progress (
  character_id bigint(20) unsigned NOT NULL,
  art tinyint(3) unsigned NOT NULL,
  step tinyint(3) unsigned NOT NULL,
  wait_until bigint(20) unsigned NOT NULL DEFAULT 0 COMMENT 'after a failure, seconds since 1970',
  PRIMARY KEY (character_id, art)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;

CREATE TABLE IF NOT EXISTS swganh.crowd_pleaser_audience (
  character_id bigint(20) unsigned NOT NULL,
  art tinyint(3) unsigned NOT NULL,
  audience_id bigint(20) unsigned NOT NULL,
  PRIMARY KEY (character_id, art, audience_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;

-- Commands a character has learned beside their skills'.
CREATE TABLE IF NOT EXISTS swganh.character_learned_commands (
  character_id bigint(20) unsigned NOT NULL,
  command varchar(64) NOT NULL,
  PRIMARY KEY (character_id, command)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;

-- What a scroll teaches, and the healing_dance_ability or
-- healing_music_ability it takes (the client's performance.iff: Theatrical 50,
-- Western 40).
CREATE TABLE IF NOT EXISTS swganh.performance_scrolls (
  item_type_id int(11) unsigned NOT NULL,
  command varchar(64) NOT NULL,
  minimum smallint(5) unsigned NOT NULL,
  PRIMARY KEY (item_type_id, command)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;

INSERT IGNORE INTO swganh.item_types (id, object_string, stf_name, stf_file, stf_detail_name, stf_detail_file, bazaar_category, equipSlots, equipRestrictions, complete, b_isSitable, container) VALUES
  (3401, 'object/tangible/item/quest/crowd_pleaser/shared_dance_reward.iff', 'crowd_pleaser_dance_reward', 'quest_item_n', 'crowd_pleaser_dance_reward', 'quest_item_d', 8203, '0', 0, 'No', 0, 0);
INSERT IGNORE INTO swganh.item_types (id, object_string, stf_name, stf_file, stf_detail_name, stf_detail_file, bazaar_category, equipSlots, equipRestrictions, complete, b_isSitable, container) VALUES
  (3402, 'object/tangible/item/quest/crowd_pleaser/shared_music_reward.iff', 'crowd_pleaser_music_reward', 'quest_item_n', 'crowd_pleaser_music_reward', 'quest_item_d', 8203, '0', 0, 'No', 0, 0);
INSERT IGNORE INTO swganh.item_family_attribute_defaults (family_id, item_type_id, attribute_id, attribute_value, attribute_value_max, attribute_order, attribute_type) VALUES
  (9, 3401, 1, '1', '', 3, 0),
  (9, 3402, 1, '1', '', 3, 0);
INSERT IGNORE INTO swganh.performance_scrolls (item_type_id, command, minimum) VALUES
  (3401, 'startdance+theatrical', 50),
  (3401, 'startdance+theatrical2', 50),
  (3402, 'startmusic+western', 40);

-- No skill grants these, so the server's list of commands doesn't have them yet.
-- Their ids go on from the last one: the server finds a command by its place.
INSERT INTO swganh.skillcommands (id, name) SELECT MAX(id) + 1, 'startdance+theatrical' FROM swganh.skillcommands HAVING SUM(name = 'startdance+theatrical') = 0;
INSERT INTO swganh.skillcommands (id, name) SELECT MAX(id) + 1, 'startdance+theatrical2' FROM swganh.skillcommands HAVING SUM(name = 'startdance+theatrical2') = 0;
INSERT INTO swganh.skillcommands (id, name) SELECT MAX(id) + 1, 'startmusic+western' FROM swganh.skillcommands HAVING SUM(name = 'startmusic+western') = 0;

INSERT IGNORE INTO swganh.crowd_pleaser_seats (x, y, z, facing) VALUES
  (6.89, 0.65, 43.41, 0.005),
  (2.89, 0.68, 43.33, -0.011),
  (-1.11, 0.70, 43.24, -0.011),
  (-5.11, 0.73, 43.16, 0.002),
  (-9.11, 0.76, 43.07, 0.002),
  (-20.99, 1.15, 40.12, 0.528),
  (-24.99, 1.01, 40.03, 0.528),
  (22.98, 0.95, 39.79, -0.627),
  (18.98, 0.99, 39.73, -0.614),
  (6.98, 1.00, 39.43, -0.001),
  (2.98, 1.03, 39.34, -0.018),
  (-1.02, 1.05, 39.26, -0.018),
  (-5.02, 1.07, 39.17, -0.005),
  (-9.02, 1.10, 39.09, -0.005),
  (-16.89, 1.48, 36.23, 0.511),
  (-20.89, 1.47, 36.14, 0.524),
  (-24.89, 1.46, 36.04, 0.524),
  (23.04, 1.20, 35.81, -0.597),
  (19.04, 1.30, 35.75, -0.614),
  (15.04, 1.37, 35.69, -0.614),
  (7.06, 1.34, 35.44, -0.001),
  (3.06, 1.37, 35.36, -0.018),
  (-0.94, 1.39, 35.27, -0.018),
  (-4.93, 1.42, 35.19, -0.005),
  (-8.93, 1.45, 35.10, -0.005),
  (-16.80, 1.80, 32.25, 0.511),
  (-20.80, 1.79, 32.15, 0.524),
  (-24.80, 1.77, 32.06, 0.524),
  (23.10, 1.58, 31.83, -0.597),
  (19.10, 1.68, 31.77, -0.614),
  (15.10, 1.75, 31.71, -0.610),
  (7.15, 1.70, 31.46, -0.022),
  (3.15, 1.72, 31.37, -0.022),
  (-0.85, 1.74, 31.29, -0.022),
  (-4.85, 1.76, 31.20, -0.022),
  (-8.85, 1.78, 31.12, -0.022),
  (-16.70, 2.11, 28.26, 0.508),
  (-20.70, 2.09, 28.17, 0.508),
  (-24.70, 2.08, 28.07, 0.508),
  (23.17, 2.00, 27.85, -0.618),
  (19.17, 2.07, 27.79, -0.618),
  (15.17, 2.14, 27.73, -0.618),
  (7.24, 2.05, 27.48, -0.022),
  (3.24, 2.07, 27.39, -0.022),
  (-0.76, 2.09, 27.30, -0.022),
  (-4.76, 2.11, 27.22, -0.022),
  (-8.76, 2.12, 27.13, -0.022),
  (-18.61, 2.42, 24.23, 0.508),
  (-22.61, 2.40, 24.13, 0.508),
  (21.23, 2.42, 23.84, -0.618),
  (17.23, 2.48, 23.78, -0.618),
  (7.32, 2.39, 23.49, -0.022),
  (3.33, 2.41, 23.41, -0.022),
  (-0.67, 2.56, 23.32, -0.022),
  (-4.67, 2.45, 23.23, -0.022),
  (-8.67, 2.47, 23.15, -0.022);

INSERT IGNORE INTO swganh.non_persistent_npcs (id, family, species_id, loot_group_id, type, stf_variable_id, stf_file_id, level, faction, posture, moodID, state, scale) VALUES
  (12501, 2, 1, 1, 'object/mobile/shared_dressed_commoner_naboo_human_female_03.iff', 'quest_crowd_pleaser_audience_member', 'mob/creature_names', 1, 1, 0, 0, 0, 1.0),
  (12502, 2, 1, 1, 'object/mobile/shared_dressed_commoner_naboo_human_female_02.iff', 'quest_crowd_pleaser_audience_member', 'mob/creature_names', 1, 1, 0, 0, 0, 1.0),
  (12503, 2, 1, 1, 'object/mobile/shared_dressed_commoner_fat_human_male_02.iff', 'quest_crowd_pleaser_audience_member', 'mob/creature_names', 1, 1, 0, 0, 0, 1.0),
  (12504, 2, 1, 1, 'object/mobile/shared_dressed_commoner_naboo_zabrak_male_02.iff', 'quest_crowd_pleaser_audience_member', 'mob/creature_names', 1, 1, 0, 0, 0, 1.0),
  (12505, 2, 1, 1, 'object/mobile/shared_dressed_commoner_naboo_bothan_male_02.iff', 'quest_crowd_pleaser_audience_member', 'mob/creature_names', 1, 1, 0, 0, 0, 1.0),
  (12506, 2, 1, 1, 'object/mobile/shared_dressed_commoner_old_twilek_male_02.iff', 'quest_crowd_pleaser_audience_member', 'mob/creature_names', 1, 1, 0, 0, 0, 1.0),
  (12507, 2, 1, 1, 'object/mobile/shared_dressed_commoner_old_twilek_female_01.iff', 'quest_crowd_pleaser_audience_member', 'mob/creature_names', 1, 1, 0, 0, 0, 1.0),
  (12508, 2, 1, 1, 'object/mobile/shared_dressed_commoner_old_zabrak_female_02.iff', 'quest_crowd_pleaser_audience_member', 'mob/creature_names', 1, 1, 0, 0, 0, 1.0),
  (12509, 2, 1, 1, 'object/mobile/shared_dressed_commoner_tatooine_devaronian_male_03.iff', 'quest_crowd_pleaser_audience_member', 'mob/creature_names', 1, 1, 0, 0, 0, 1.0),
  (12510, 2, 1, 1, 'object/mobile/shared_dressed_commoner_tatooine_sullustan_male_03.iff', 'quest_crowd_pleaser_audience_member', 'mob/creature_names', 1, 1, 0, 0, 0, 1.0),
  (12511, 2, 1, 1, 'object/mobile/shared_dressed_commoner_tatooine_aqualish_male_04.iff', 'quest_crowd_pleaser_audience_member', 'mob/creature_names', 1, 1, 0, 0, 0, 1.0),
  (12512, 2, 1, 1, 'object/mobile/shared_dressed_commoner_old_human_female_01.iff', 'quest_crowd_pleaser_audience_member', 'mob/creature_names', 1, 1, 0, 0, 0, 1.0),
  (12513, 2, 1, 1, 'object/mobile/shared_dressed_noble_old_zabrak_male_02.iff', 'quest_crowd_pleaser_judge', 'mob/creature_names', 1, 1, 0, 0, 0, 1.0),
  (12514, 2, 1, 1, 'object/mobile/shared_dressed_noble_old_human_male_01.iff', 'quest_crowd_pleaser_judge', 'mob/creature_names', 1, 1, 0, 0, 0, 1.0),
  (12515, 2, 1, 1, 'object/mobile/shared_dressed_noble_old_human_female_01.iff', 'quest_crowd_pleaser_judge', 'mob/creature_names', 1, 1, 0, 0, 0, 1.0);
INSERT IGNORE INTO swganh.crowd_pleaser_npcs (npc_template, judge) VALUES
  (12501, 0),
  (12502, 0),
  (12503, 0),
  (12504, 0),
  (12505, 0),
  (12506, 0),
  (12507, 0),
  (12508, 0),
  (12509, 0),
  (12510, 0),
  (12511, 0),
  (12512, 0),
  (12513, 1),
  (12514, 1),
  (12515, 1);

INSERT IGNORE INTO swganh.conversation_event_types (id, description) VALUES
  (40, 'theater manager: audition as a musician'),
  (41, 'theater manager: audition as a dancer'),
  (42, 'theater manager: start the audition'),
  (43, 'theater manager: start the promotion'),
  (44, 'theater manager: start the show'),
  (45, 'theater manager: another series?'),
  (46, 'theater manager: a series in the other art');

INSERT IGNORE INTO swganh.conversations (id, description) VALUES (130, 'theater manager');

INSERT IGNORE INTO swganh.conversation_options (id, customText, stf_file, stf_variable, event, pageLink) VALUES
  (3201, NULL, 'conversation/quest_crowd_pleaser_manager', 's_3ef23ade', 0, 0),
  (3202, NULL, 'conversation/quest_crowd_pleaser_manager', 's_fd047f06', 0, 0),
  (3203, NULL, 'conversation/quest_crowd_pleaser_manager', 's_499afb89', 0, 4),
  (3204, NULL, 'conversation/quest_crowd_pleaser_manager', 's_1fe0d27c', 0, 5),
  (3205, NULL, 'conversation/quest_crowd_pleaser_manager', 's_a2fae368', 0, 7),
  (3206, NULL, 'conversation/quest_crowd_pleaser_manager', 's_388438a6', 0, 6),
  (3207, NULL, 'conversation/quest_crowd_pleaser_manager', 's_9728f9e3', 0, 8),
  (3208, NULL, 'conversation/quest_crowd_pleaser_manager', 's_a2fae368', 0, 7),
  (3209, NULL, 'conversation/quest_crowd_pleaser_manager', 's_9728f9e3', 0, 8),
  (3210, NULL, 'conversation/quest_crowd_pleaser_manager', 's_a19891a9', 0, 9),
  (3211, NULL, 'conversation/quest_crowd_pleaser_manager', 's_64d20f97', 0, 10),
  (3212, NULL, 'conversation/quest_crowd_pleaser_manager', 's_183e8ee4', 40, 11),
  (3213, NULL, 'conversation/quest_crowd_pleaser_manager', 's_9172f29c', 41, 11),
  (3214, NULL, 'conversation/quest_crowd_pleaser_manager', 's_1377703a', 42, 13),
  (3215, NULL, 'conversation/quest_crowd_pleaser_manager', 's_414898b2', 0, 14),
  (3216, NULL, 'conversation/quest_crowd_pleaser_manager', 's_9288900f', 0, 0),
  (3217, NULL, 'conversation/quest_crowd_pleaser_manager', 's_61657d0f', 0, 0),
  (3218, NULL, 'conversation/quest_crowd_pleaser_manager', 's_8ddf8010', 0, 21),
  (3219, NULL, 'conversation/quest_crowd_pleaser_manager', 's_d0fc43d', 0, 24),
  (3220, NULL, 'conversation/quest_crowd_pleaser_manager', 's_34bf7b50', 0, 22),
  (3221, NULL, 'conversation/quest_crowd_pleaser_manager', 's_57c8489e', 0, 22),
  (3222, NULL, 'conversation/quest_crowd_pleaser_manager', 's_36a4e374', 43, 23),
  (3223, NULL, 'conversation/quest_crowd_pleaser_manager', 's_39aa9593', 43, 23),
  (3224, NULL, 'conversation/quest_crowd_pleaser_manager', 's_c7cb7929', 0, 24),
  (3225, NULL, 'conversation/quest_crowd_pleaser_manager', 's_11a3b43', 0, 0),
  (3226, NULL, 'conversation/quest_crowd_pleaser_manager', 's_694f2644', 0, 27),
  (3227, NULL, 'conversation/quest_crowd_pleaser_manager', 's_dd4bb16d', 44, 33),
  (3228, NULL, 'conversation/quest_crowd_pleaser_manager', 's_ad679858', 0, 28),
  (3229, NULL, 'conversation/quest_crowd_pleaser_manager', 's_7943785d', 44, 33),
  (3230, NULL, 'conversation/quest_crowd_pleaser_manager', 's_4365b273', 0, 31),
  (3231, NULL, 'conversation/quest_crowd_pleaser_manager', 's_da9a29e9', 0, 32),
  (3232, NULL, 'conversation/quest_crowd_pleaser_manager', 's_59a59142', 44, 33),
  (3233, NULL, 'conversation/quest_crowd_pleaser_manager', 's_fb55e1c0', 0, 28),
  (3234, NULL, 'conversation/quest_crowd_pleaser_manager', 's_61657d0f', 0, 0),
  (3235, NULL, 'conversation/quest_crowd_pleaser_manager', 's_9288900f', 0, 0),
  (3236, NULL, 'conversation/quest_crowd_pleaser_manager', 's_3e04f6f', 0, 41),
  (3237, NULL, 'conversation/quest_crowd_pleaser_manager', 's_2f3d57d6', 0, 43),
  (3238, NULL, 'conversation/quest_crowd_pleaser_manager', 's_350a3257', 0, 44),
  (3239, NULL, 'conversation/quest_crowd_pleaser_manager', 's_8e4955d6', 43, 42),
  (3240, NULL, 'conversation/quest_crowd_pleaser_manager', 's_a820a6d1', 0, 45),
  (3241, NULL, 'conversation/quest_crowd_pleaser_manager', 's_a99397a', 43, 42),
  (3242, NULL, 'conversation/quest_crowd_pleaser_manager', 's_c5a66e82', 0, 46),
  (3243, NULL, 'conversation/quest_crowd_pleaser_manager', 's_11a3b43', 0, 0),
  (3244, NULL, 'conversation/quest_crowd_pleaser_manager', 's_1dc24a1', 0, 50),
  (3245, NULL, 'conversation/quest_crowd_pleaser_manager', 's_2883b989', 0, 46),
  (3246, NULL, 'conversation/quest_crowd_pleaser_manager', 's_4a1d2431', 44, 34),
  (3247, NULL, 'conversation/quest_crowd_pleaser_manager', 's_f3d46f0b', 0, 44),
  (3248, NULL, 'conversation/quest_crowd_pleaser_manager', 's_61657d0f', 0, 0),
  (3249, NULL, 'conversation/quest_crowd_pleaser_manager', 's_7b58a334', 0, 56),
  (3250, NULL, 'conversation/quest_crowd_pleaser_manager', 's_326a697e', 0, 0),
  (3251, NULL, 'conversation/quest_crowd_pleaser_manager', 's_847c3be4', 0, 57),
  (3252, NULL, 'conversation/quest_crowd_pleaser_manager', 's_5a936e2e', 0, 58),
  (3253, NULL, 'conversation/quest_crowd_pleaser_manager', 's_6b02387e', 0, 46),
  (3254, NULL, 'conversation/quest_crowd_pleaser_manager', 's_5a936e2e', 0, 58),
  (3255, NULL, 'conversation/quest_crowd_pleaser_manager', 's_e8276d66', 0, 44),
  (3256, NULL, 'conversation/quest_crowd_pleaser_manager', 's_b6dac7cf', 43, 59),
  (3257, NULL, 'conversation/quest_crowd_pleaser_manager', 's_c6403b16', 43, 59),
  (3258, NULL, 'conversation/quest_crowd_pleaser_manager', 's_e8276d66', 0, 44),
  (3259, NULL, 'conversation/quest_crowd_pleaser_manager', 's_11a3b43', 0, 0),
  (3260, NULL, 'conversation/quest_crowd_pleaser_manager', 's_55e428e8', 0, 63),
  (3261, NULL, 'conversation/quest_crowd_pleaser_manager', 's_d730c5dd', 0, 64),
  (3262, NULL, 'conversation/quest_crowd_pleaser_manager', 's_4a1d2431', 0, 65),
  (3263, NULL, 'conversation/quest_crowd_pleaser_manager', 's_c73756f7', 0, 64),
  (3264, NULL, 'conversation/quest_crowd_pleaser_manager', 's_dd4bb16d', 44, 35),
  (3265, NULL, 'conversation/quest_crowd_pleaser_manager', 's_ad679858', 0, 64),
  (3266, NULL, 'conversation/quest_crowd_pleaser_manager', 's_61657d0f', 0, 0),
  (3267, NULL, 'conversation/quest_crowd_pleaser_manager', 's_dda95847', 45, 71),
  (3268, NULL, 'conversation/quest_crowd_pleaser_manager', 's_b85a558e', 0, 73),
  (3269, NULL, 'conversation/quest_crowd_pleaser_manager', 's_39aa9593', 0, 74),
  (3270, NULL, 'conversation/quest_crowd_pleaser_manager', 's_1343b0ab', 0, 73),
  (3271, NULL, 'conversation/quest_crowd_pleaser_manager', 's_39aa9593', 0, 74),
  (3272, NULL, 'conversation/quest_crowd_pleaser_manager', 's_1343b0ab', 0, 73),
  (3273, NULL, 'conversation/quest_crowd_pleaser_manager', 's_9739cb4c', 46, 75),
  (3274, NULL, 'conversation/quest_crowd_pleaser_manager', 's_4be62475', 0, 78);

INSERT IGNORE INTO swganh.conversation_option_batches (id, option_id) VALUES
  (3201, 3201),
  (3202, 3202),
  (3203, 3203),
  (3203, 3204),
  (3204, 3205),
  (3204, 3206),
  (3204, 3207),
  (3205, 3208),
  (3205, 3209),
  (3206, 3210),
  (3206, 3211),
  (3207, 3212),
  (3207, 3213),
  (3208, 3214),
  (3208, 3215),
  (3209, 3216),
  (3210, 3217),
  (3211, 3218),
  (3211, 3219),
  (3212, 3220),
  (3212, 3221),
  (3213, 3222),
  (3213, 3223),
  (3213, 3224),
  (3214, 3225),
  (3215, 3226),
  (3216, 3227),
  (3216, 3228),
  (3217, 3229),
  (3217, 3230),
  (3217, 3231),
  (3218, 3232),
  (3218, 3233),
  (3219, 3234),
  (3220, 3235),
  (3221, 3236),
  (3221, 3237),
  (3221, 3238),
  (3222, 3239),
  (3222, 3240),
  (3223, 3241),
  (3223, 3242),
  (3224, 3243),
  (3225, 3244),
  (3225, 3245),
  (3226, 3246),
  (3226, 3247),
  (3227, 3248),
  (3228, 3249),
  (3228, 3250),
  (3229, 3251),
  (3229, 3252),
  (3229, 3253),
  (3230, 3254),
  (3230, 3255),
  (3231, 3256),
  (3231, 3257),
  (3231, 3258),
  (3232, 3259),
  (3233, 3260),
  (3233, 3261),
  (3234, 3262),
  (3234, 3263),
  (3235, 3264),
  (3235, 3265),
  (3236, 3266),
  (3237, 3267),
  (3237, 3268),
  (3238, 3269),
  (3238, 3270),
  (3239, 3271),
  (3239, 3272),
  (3240, 3273),
  (3240, 3274);

INSERT IGNORE INTO swganh.conversation_pages (conversation_id, page, customText, stfFile, stfVariable, option_batch, animation) VALUES
  (130, 1, '', 'conversation/quest_crowd_pleaser_manager', 's_2a8b6bf', 3201, 0),
  (130, 2, '', 'conversation/quest_crowd_pleaser_manager', 's_1c296980', 3202, 0),
  (130, 3, '', 'conversation/quest_crowd_pleaser_manager', 's_37b822c1', 3203, 0),
  (130, 4, '', 'conversation/quest_crowd_pleaser_manager', 's_c08ff946', 3204, 0),
  (130, 5, '', 'conversation/quest_crowd_pleaser_manager', 's_942ddb10', 0, 0),
  (130, 6, '', 'conversation/quest_crowd_pleaser_manager', 's_a2ce6dd9', 3205, 0),
  (130, 7, '', 'conversation/quest_crowd_pleaser_manager', 's_7b9543aa', 3206, 0),
  (130, 8, '', 'conversation/quest_crowd_pleaser_manager', 's_82b273a8', 0, 0),
  (130, 9, '', 'conversation/quest_crowd_pleaser_manager', 's_1204a0c6', 3207, 0),
  (130, 10, '', 'conversation/quest_crowd_pleaser_manager', 's_1b58131a', 0, 0),
  (130, 11, '', 'conversation/quest_crowd_pleaser_manager', 's_705ff1a9', 0, 0),
  (130, 12, '', 'conversation/quest_crowd_pleaser_manager', 's_472f2a5e', 3208, 0),
  (130, 13, '', 'conversation/quest_crowd_pleaser_manager', 's_274a8930', 0, 0),
  (130, 14, '', 'conversation/quest_crowd_pleaser_manager', 's_fa31756f', 0, 0),
  (130, 15, '', 'conversation/quest_crowd_pleaser_manager', 's_57f90c0e', 0, 0),
  (130, 16, '', 'conversation/quest_crowd_pleaser_manager', 's_3936bc63', 3209, 0),
  (130, 17, '', 'conversation/quest_crowd_pleaser_manager', 's_857ede28', 3210, 0),
  (130, 18, '', 'conversation/quest_crowd_pleaser_manager', 's_d66dc712', 0, 0),
  (130, 19, '', 'conversation/quest_crowd_pleaser_manager', 's_d66dc712', 0, 0),
  (130, 20, '', 'conversation/quest_crowd_pleaser_manager', 's_353af024', 3211, 0),
  (130, 21, '', 'conversation/quest_crowd_pleaser_manager', 's_4dbb8ff6', 3212, 0),
  (130, 22, '', 'conversation/quest_crowd_pleaser_manager', 's_2224e2b8', 3213, 0),
  (130, 23, '', 'conversation/quest_crowd_pleaser_manager', 's_8b00fbc4', 0, 0),
  (130, 24, '', 'conversation/quest_crowd_pleaser_manager', 's_b1522710', 0, 0),
  (130, 25, '', 'conversation/quest_crowd_pleaser_manager', 's_810fffd0', 3214, 0),
  (130, 26, '', 'conversation/quest_crowd_pleaser_manager', 's_f29e46b6', 3215, 0),
  (130, 27, '', 'conversation/quest_crowd_pleaser_manager', 's_b751f222', 3216, 0),
  (130, 28, '', 'conversation/quest_crowd_pleaser_manager', 's_ab1c9c5f', 0, 0),
  (130, 29, '', 'conversation/quest_crowd_pleaser_manager', 's_b5131941', 3217, 0),
  (130, 30, '', 'conversation/quest_crowd_pleaser_manager', 's_d66dc712', 0, 0),
  (130, 31, '', 'conversation/quest_crowd_pleaser_manager', 's_85b97ed7', 3218, 0),
  (130, 32, '', 'conversation/quest_crowd_pleaser_manager', 's_38a3b1e2', 0, 0),
  (130, 33, '', 'conversation/quest_crowd_pleaser_manager', 's_86731ce6', 0, 0),
  (130, 34, '', 'conversation/quest_crowd_pleaser_manager', 's_e66da464', 0, 0),
  (130, 35, '', 'conversation/quest_crowd_pleaser_manager', 's_db3a3e40', 0, 0),
  (130, 36, '', 'conversation/quest_crowd_pleaser_manager', 's_f148a2c3', 0, 0),
  (130, 37, '', 'conversation/quest_crowd_pleaser_manager', 's_cad51774', 3219, 0),
  (130, 38, '', 'conversation/quest_crowd_pleaser_manager', 's_aa18ac6', 3220, 0),
  (130, 39, '', 'conversation/quest_crowd_pleaser_manager', 's_d66dc712', 0, 0),
  (130, 40, '', 'conversation/quest_crowd_pleaser_manager', 's_ffa16d1d', 3221, 0),
  (130, 41, '', 'conversation/quest_crowd_pleaser_manager', 's_c9770db7', 3222, 0),
  (130, 42, '', 'conversation/quest_crowd_pleaser_manager', 's_f66a7b69', 0, 0),
  (130, 43, '', 'conversation/quest_crowd_pleaser_manager', 's_fe82f47f', 3223, 0),
  (130, 44, '', 'conversation/quest_crowd_pleaser_manager', 's_303aa95e', 0, 0),
  (130, 45, '', 'conversation/quest_crowd_pleaser_manager', 's_9d801ae8', 0, 0),
  (130, 46, '', 'conversation/quest_crowd_pleaser_manager', 's_f72be127', 0, 0),
  (130, 47, '', 'conversation/quest_crowd_pleaser_manager', 's_3d244a46', 3224, 0),
  (130, 48, '', 'conversation/quest_crowd_pleaser_manager', 's_2b8d253d', 0, 0),
  (130, 49, '', 'conversation/quest_crowd_pleaser_manager', 's_3cdabd0e', 3225, 0),
  (130, 50, '', 'conversation/quest_crowd_pleaser_manager', 's_250ebca6', 3226, 0),
  (130, 51, '', 'conversation/quest_crowd_pleaser_manager', 's_1a0fba4e', 3227, 0),
  (130, 52, '', 'conversation/quest_crowd_pleaser_manager', 's_d66dc712', 0, 0),
  (130, 53, '', 'conversation/quest_crowd_pleaser_manager', 's_d66dc712', 0, 0),
  (130, 54, '', 'conversation/quest_crowd_pleaser_manager', 's_d66dc712', 0, 0),
  (130, 55, '', 'conversation/quest_crowd_pleaser_manager', 's_937f2001', 3228, 0),
  (130, 56, '', 'conversation/quest_crowd_pleaser_manager', 's_ed9c9f8d', 3229, 0),
  (130, 57, '', 'conversation/quest_crowd_pleaser_manager', 's_58ea419', 3230, 0),
  (130, 58, '', 'conversation/quest_crowd_pleaser_manager', 's_7cef0609', 3231, 0),
  (130, 59, '', 'conversation/quest_crowd_pleaser_manager', 's_bba5f6f2', 0, 0),
  (130, 60, '', 'conversation/quest_crowd_pleaser_manager', 's_664ead2a', 3232, 0),
  (130, 61, '', 'conversation/quest_crowd_pleaser_manager', 's_b5c6a62d', 0, 0),
  (130, 62, '', 'conversation/quest_crowd_pleaser_manager', 's_16e98373', 3233, 0),
  (130, 63, '', 'conversation/quest_crowd_pleaser_manager', 's_2cf69669', 3234, 0),
  (130, 64, '', 'conversation/quest_crowd_pleaser_manager', 's_1e0d968c', 0, 0),
  (130, 65, '', 'conversation/quest_crowd_pleaser_manager', 's_668b00bf', 3235, 0),
  (130, 66, '', 'conversation/quest_crowd_pleaser_manager', 's_7223d3c0', 3236, 0),
  (130, 67, '', 'conversation/quest_crowd_pleaser_manager', 's_d66dc712', 0, 0),
  (130, 68, '', 'conversation/quest_crowd_pleaser_manager', 's_d66dc712', 0, 0),
  (130, 69, '', 'conversation/quest_crowd_pleaser_manager', 's_d66dc712', 0, 0),
  (130, 70, '', 'conversation/quest_crowd_pleaser_manager', 's_95037778', 3237, 0),
  (130, 71, '', 'conversation/quest_crowd_pleaser_manager', 's_919f9d5a', 3238, 0),
  (130, 72, '', 'conversation/quest_crowd_pleaser_manager', 's_a84a3743', 3239, 0),
  (130, 73, '', 'conversation/quest_crowd_pleaser_manager', 's_67e4d556', 0, 0),
  (130, 74, '', 'conversation/quest_crowd_pleaser_manager', 's_70da1c6a', 3240, 0),
  (130, 75, '', 'conversation/quest_crowd_pleaser_manager', 's_14556b51', 0, 0),
  (130, 76, '', 'conversation/quest_crowd_pleaser_manager', 's_e5438cc6', 0, 0),
  (130, 77, '', 'conversation/quest_crowd_pleaser_manager', 's_d66dc712', 0, 0),
  (130, 78, '', 'conversation/quest_crowd_pleaser_manager', 's_56d2a81f', 0, 0),
  (130, 79, '', 'conversation/quest_crowd_pleaser_manager', 's_68c92267', 0, 0);

UPDATE swganh.persistent_npcs SET family = 13 WHERE id IN (47513076581, 47513079553, 47513081209, 47513081551, 47513082299, 47513082697, 47513083585, 47513083855);
INSERT INTO swganh.persistent_npc_attributes (npc_id, attribute_id, value, `order`)
  SELECT n.id, a.id, '130', 0 FROM swganh.persistent_npcs n INNER JOIN swganh.attributes a ON (a.name = 'base_conversation')
  WHERE n.id IN (47513076581, 47513079553, 47513081209, 47513081551, 47513082299, 47513082697, 47513083585, 47513083855)
  ON DUPLICATE KEY UPDATE value = VALUES(value);

SET FOREIGN_KEY_CHECKS = 1;
