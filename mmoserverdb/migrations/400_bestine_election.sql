-- The elections of Bestine (docs/BESTINE.md), written by tools/reference/bestine_election_sql.py: edit that, not this. The candidates, their secretaries, the governor, the
-- witnesses and the talk of the town (keys of the client's texts), what speaks for and against the two, the rewards, and where the elections are kept.
-- data/script/quests/bestine does the rest.
--
-- Needs migration 398. Safe to run twice; without it there is no election, and these people have nothing to say.
USE swganh;

CREATE TABLE IF NOT EXISTS election_settings (
  name VARCHAR(40) NOT NULL,
  value DOUBLE NOT NULL,
  source VARCHAR(255) NOT NULL,
  PRIMARY KEY (name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;

CREATE TABLE IF NOT EXISTS bestine_elections (
  id INT(10) UNSIGNED NOT NULL,
  begins BIGINT(20) NOT NULL COMMENT 'seconds since 1970',
  winner TINYINT(3) UNSIGNED NOT NULL DEFAULT 0 COMMENT '0: not over yet, 1: Victor Visalis, 2: Sean Trenwell; in office until the next one is over',
  PRIMARY KEY (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;

CREATE TABLE IF NOT EXISTS bestine_voters (
  election INT(10) UNSIGNED NOT NULL,
  character_id BIGINT(20) UNSIGNED NOT NULL,
  joined TINYINT(3) UNSIGNED NOT NULL DEFAULT 0 COMMENT 'whose campaign',
  seeks TINYINT(3) UNSIGNED NOT NULL DEFAULT 0 COMMENT 'to whom he wants to go over, with something against the other one',
  vote TINYINT(3) UNSIGNED NOT NULL DEFAULT 0,
  rewarded TINYINT(1) UNSIGNED NOT NULL DEFAULT 0,
  PRIMARY KEY (election, character_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;

INSERT IGNORE INTO election_settings (name, value, source) VALUES
  ('election_seconds', 604800, '7 days: the game''s wiki, for the time before the NGE'),
  ('pause_seconds', 1468800, 'about 24 days from one to the next: the same');

-- who was missing in the two offices of the capitol (places: the game's wiki, and the furniture that the client has there)
INSERT IGNORE INTO persistent_npcs (id, parentId, family, type, firstName, lastName, posture, moodId, state, cl, faction, oX, oY, oZ, oW, x, y, z, planet_id, stf_variable_id, stf_file_id, scale) VALUES
  (47513196005, 926483, 13, 'object/mobile/shared_dressed_sean_trenwell.iff', 'Sean', 'Trenwell', 0, 0, 0, 1, 1, 0, 0, 0, 1, 19.9, 3.22, -35.4, 8, 'human_base_male', 'npc_name', 1),
  (47513196007, 926480, 13, 'object/mobile/shared_dressed_keanna_likyna.iff', 'Keanna', 'Li''kyna', 0, 0, 0, 1, 1, 0, -0.9239, 0, 0.3827, -17.0, 3.22, 26.4, 8, 'human_base_female', 'npc_name', 1),
  (47513196009, 926483, 13, 'object/mobile/shared_dressed_indigo_siyan.iff', 'Indigo', 'Siyan', 0, 0, 0, 1, 1, 0, -0.3827, 0, 0.9239, 25.9, 3.22, -35.0, 8, 'twilek_base_female', 'npc_name', 1);

-- the others stand where they belong
UPDATE persistent_npcs SET family = 13 WHERE id IN (47513075835, 47513075839, 47513076205, 47513075809, 47513076141, 47513075865, 47513076055, 47513075911, 47513076079, 47513075813, 47513075811, 47513075925, 47513075951, 47513075963, 47513075939, 47513076179, 47513076173, 47513076233, 47513076229, 47513075807, 47513075867, 47513075861, 47513075863, 47513075841);

INSERT IGNORE INTO persistent_npc_attributes (npc_id, attribute_id, value, `order`)
  SELECT v.id, a.id, v.value, 0 FROM (
    SELECT 47513196005 AS id, 'base_conversation' AS name, '3032' AS value
    UNION ALL SELECT 47513196007, 'base_conversation', '3033'
    UNION ALL SELECT 47513196009, 'base_conversation', '3034'
    UNION ALL SELECT 47513075835, 'base_conversation', '3031'
    UNION ALL SELECT 47513075839, 'base_conversation', '3035'
    UNION ALL SELECT 47513076205, 'base_conversation', '3036'
    UNION ALL SELECT 47513075809, 'base_conversation', '3037'
    UNION ALL SELECT 47513076141, 'base_conversation', '3038'
    UNION ALL SELECT 47513075865, 'base_conversation', '3039'
    UNION ALL SELECT 47513076055, 'base_conversation', '3040'
    UNION ALL SELECT 47513075911, 'base_conversation', '3041'
    UNION ALL SELECT 47513076079, 'base_conversation', '3042'
    UNION ALL SELECT 47513075813, 'base_conversation', '3043'
    UNION ALL SELECT 47513075811, 'base_conversation', '3044'
    UNION ALL SELECT 47513075925, 'base_conversation', '3045'
    UNION ALL SELECT 47513075951, 'base_conversation', '3046'
    UNION ALL SELECT 47513075963, 'base_conversation', '3047'
    UNION ALL SELECT 47513075939, 'base_conversation', '3048'
    UNION ALL SELECT 47513076179, 'base_conversation', '3049'
    UNION ALL SELECT 47513076173, 'base_conversation', '3050'
    UNION ALL SELECT 47513076233, 'base_conversation', '3051'
    UNION ALL SELECT 47513076229, 'base_conversation', '3052'
    UNION ALL SELECT 47513075807, 'base_conversation', '3053'
    UNION ALL SELECT 47513075867, 'base_conversation', '3054'
    UNION ALL SELECT 47513075861, 'base_conversation', '3055'
    UNION ALL SELECT 47513075863, 'base_conversation', '3056'
    UNION ALL SELECT 47513075841, 'base_conversation', '3057'
  ) v INNER JOIN attributes a ON (a.name = v.name);

INSERT IGNORE INTO conversations (id, description) VALUES
  (3031, 'the elections of Bestine: visalis'),
  (3032, 'the elections of Bestine: trenwell'),
  (3033, 'the elections of Bestine: keanna'),
  (3034, 'the elections of Bestine: indigo'),
  (3035, 'the elections of Bestine: aryon'),
  (3036, 'the elections of Bestine: slums'),
  (3037, 'the elections of Bestine: hospital'),
  (3038, 'the elections of Bestine: cantina'),
  (3039, 'the elections of Bestine: soldier'),
  (3040, 'the elections of Bestine: housemaid'),
  (3041, 'the elections of Bestine: market'),
  (3042, 'the elections of Bestine: teacher'),
  (3043, 'the elections of Bestine: rumor02'),
  (3044, 'the elections of Bestine: rumor03'),
  (3045, 'the elections of Bestine: rumor04'),
  (3046, 'the elections of Bestine: rumor05'),
  (3047, 'the elections of Bestine: rumor06'),
  (3048, 'the elections of Bestine: rumor07'),
  (3049, 'the elections of Bestine: rumor08'),
  (3050, 'the elections of Bestine: rumor09'),
  (3051, 'the elections of Bestine: rumor10'),
  (3052, 'the elections of Bestine: rumor11'),
  (3053, 'the elections of Bestine: rumor12'),
  (3054, 'the elections of Bestine: capitol01'),
  (3055, 'the elections of Bestine: capitol02'),
  (3056, 'the elections of Bestine: capitol03'),
  (3057, 'the elections of Bestine: capitol04');

INSERT IGNORE INTO conversation_options (id, customText, stf_file, stf_variable, event, pageLink) VALUES
  (460201, '', 'conversation/victor_visalis', 's_82af0027', 310, 40),
  (460202, '', 'conversation/victor_visalis', 's_30e8118', 0, 51),
  (460203, '', 'conversation/victor_visalis', 's_b826b85a', 0, 10),
  (460204, '', 'conversation/victor_visalis', 's_bae6b22d', 0, 13),
  (460205, '', 'conversation/victor_visalis', 's_1a50f0d3', 0, 14),
  (460206, '', 'conversation/victor_visalis', 's_de1eacb3', 311, 15),
  (460207, '', 'conversation/victor_visalis', 's_435f07d4', 310, 40),
  (460208, '', 'conversation/victor_visalis', 's_dea56128', 0, 50),
  (460209, '', 'conversation/victor_visalis', 's_5492e753', 302, 16),
  (460210, '', 'conversation/victor_visalis', 's_67dbab18', 0, 52),
  (460211, '', 'conversation/victor_visalis', 's_6ac98e49', 303, 30),
  (460212, '', 'conversation/victor_visalis', 's_700330a5', 0, 53),
  (460213, '', 'conversation/victor_visalis', 's_9201d81b', 0, 52),
  (460214, '', 'conversation/victor_visalis', 's_a76ad142', 0, 17),
  (460215, '', 'conversation/victor_visalis', 's_da9a29e9', 0, 53),
  (460216, '', 'conversation/victor_visalis', 's_435f07d4', 310, 40),
  (460217, '', 'conversation/victor_visalis', 's_87b97dc', 0, 54),
  (460218, '', 'conversation/victor_visalis', 's_c82e9a2f', 301, 22),
  (460219, '', 'conversation/victor_visalis', 's_ee26e33e', 0, 54),
  (460220, '', 'conversation/victor_visalis', 's_540ac7e9', 0, 11),
  (460221, '', 'conversation/victor_visalis', 's_9e0196ed', 301, 20),
  (460222, '', 'conversation/victor_visalis', 's_5c46daeb', 0, 55),
  (460223, '', 'conversation/victor_visalis', 's_b826b85a', 0, 10),
  (460224, '', 'conversation/victor_visalis', 's_390b2857', 0, 10),
  (460225, '', 'conversation/victor_visalis', 's_dea56128', 0, 50),
  (460226, '', 'conversation/victor_visalis', 's_540ac7e9', 0, 18),
  (460227, '', 'conversation/victor_visalis', 's_b826b85a', 0, 10),
  (460228, '', 'conversation/victor_visalis', 's_9201d81b', 0, 50),
  (460229, '', 'conversation/victor_visalis', 's_bae6b22d', 0, 13),
  (460230, '', 'conversation/victor_visalis', 's_6cf7afee', 0, 50),
  (460231, '', 'conversation/victor_visalis', 's_9e0196ed', 301, 24),
  (460232, '', 'conversation/victor_visalis', 's_23e4ded2', 0, 55),
  (460233, '', 'conversation/sean_trenwell', 's_7eabd120', 310, 40),
  (460234, '', 'conversation/sean_trenwell', 's_6a0bba8c', 0, 12),
  (460235, '', 'conversation/sean_trenwell', 's_f2b0fbc2', 0, 14),
  (460236, '', 'conversation/sean_trenwell', 's_81f9db80', 0, 51),
  (460237, '', 'conversation/sean_trenwell', 's_b826b85a', 0, 10),
  (460238, '', 'conversation/sean_trenwell', 's_6ba0df1d', 0, 13),
  (460239, '', 'conversation/sean_trenwell', 's_f2b0fbc2', 0, 14),
  (460240, '', 'conversation/sean_trenwell', 's_3ab76f84', 311, 15),
  (460241, '', 'conversation/sean_trenwell', 's_7eabd120', 310, 40),
  (460242, '', 'conversation/sean_trenwell', 's_82e87c1c', 0, 50),
  (460243, '', 'conversation/sean_trenwell', 's_ef067f71', 0, 19),
  (460244, '', 'conversation/sean_trenwell', 's_bab1f93a', 0, 52),
  (460245, '', 'conversation/sean_trenwell', 's_338ea1e3', 303, 30),
  (460246, '', 'conversation/sean_trenwell', 's_8b63bfe1', 0, 53),
  (460247, '', 'conversation/sean_trenwell', 's_e7ffff2', 0, 54),
  (460248, '', 'conversation/sean_trenwell', 's_d6a9a15d', 0, 17),
  (460249, '', 'conversation/sean_trenwell', 's_8b63bfe1', 0, 53),
  (460250, '', 'conversation/sean_trenwell', 's_7eabd120', 310, 40),
  (460251, '', 'conversation/sean_trenwell', 's_e7ffff2', 0, 54),
  (460252, '', 'conversation/sean_trenwell', 's_ff7aeed7', 301, 22),
  (460253, '', 'conversation/sean_trenwell', 's_9a679e7f', 0, 55),
  (460254, '', 'conversation/sean_trenwell', 's_540ac7e9', 0, 11),
  (460255, '', 'conversation/sean_trenwell', 's_1059c36e', 301, 20),
  (460256, '', 'conversation/sean_trenwell', 's_fe8dd35a', 0, 55),
  (460257, '', 'conversation/sean_trenwell', 's_540ac7e9', 0, 18),
  (460258, '', 'conversation/sean_trenwell', 's_ef067f71', 0, 10),
  (460259, '', 'conversation/sean_trenwell', 's_82e87c1c', 0, 50),
  (460260, '', 'conversation/sean_trenwell', 's_ef067f71', 0, 10),
  (460261, '', 'conversation/sean_trenwell', 's_82e87c1c', 0, 50),
  (460262, '', 'conversation/sean_trenwell', 's_1059c36e', 302, 16),
  (460263, '', 'conversation/sean_trenwell', 's_3ba540c', 0, 55),
  (460264, '', 'conversation/sean_trenwell', 's_641d98d5', 301, 24),
  (460265, '', 'conversation/sean_trenwell', 's_1e5ba263', 0, 55),
  (460266, '', 'conversation/keanna_likyna', 's_e547fd1e', 0, 4),
  (460267, '', 'conversation/keanna_likyna', 's_be0e4a12', 0, 6),
  (460268, '', 'conversation/keanna_likyna', 's_d0cb487a', 0, 6),
  (460269, '', 'conversation/keanna_likyna', 's_d6ecfaf4', 0, 7),
  (460270, '', 'conversation/indigo_siyan', 's_540ac7e9', 0, 4),
  (460271, '', 'conversation/indigo_siyan', 's_81fdc59e', 0, 6),
  (460272, '', 'conversation/indigo_siyan', 's_b9b27823', 0, 7),
  (460273, '', 'conversation/tour_aryon', 's_65a4282', 306, 20),
  (460274, '', 'conversation/tour_aryon', 's_23b3506c', 0, 10),
  (460275, '', 'conversation/tour_aryon', 's_3001dad0', 0, 30),
  (460276, '', 'conversation/tour_aryon', 's_5d2e1112', 308, 40),
  (460277, '', 'conversation/tour_aryon', 's_68d96c4a', 309, 50),
  (460278, '', 'conversation/tour_aryon', 's_3829680a', 0, 30),
  (460279, '', 'conversation/tour_aryon', 's_5d2e1112', 308, 40),
  (460280, '', 'conversation/tour_aryon', 's_68d96c4a', 309, 50),
  (460281, '', 'conversation/tour_aryon', 's_3829680a', 0, 30),
  (460282, '', 'conversation/tour_aryon', 's_540ac7e9', 0, 11),
  (460283, '', 'conversation/tour_aryon', 's_fb124268', 0, 31),
  (460284, '', 'conversation/tour_aryon', 's_a44272b4', 0, 12),
  (460285, '', 'conversation/tour_aryon', 's_47117f94', 306, 20),
  (460286, '', 'conversation/tour_aryon', 's_eea34749', 0, 32),
  (460287, '', 'conversation/tour_aryon', 's_47117f94', 306, 20),
  (460288, '', 'conversation/tour_aryon', 's_eea34749', 0, 32),
  (460289, '', 'conversation/tour_aryon', 's_b51737ff', 307, 23),
  (460290, '', 'conversation/tour_aryon', 's_91852029', 0, 33),
  (460291, '', 'conversation/tour_aryon', 's_b51737ff', 307, 23),
  (460292, '', 'conversation/tour_aryon', 's_91852029', 0, 33),
  (460293, '', 'conversation/victor_questp_slums', 's_8611417a', 0, 4),
  (460294, '', 'conversation/victor_questp_slums', 's_aa91e763', 0, 8),
  (460295, '', 'conversation/victor_questp_slums', 's_540ac7e9', 0, 5),
  (460296, '', 'conversation/victor_questp_slums', 's_d5f19466', 0, 6),
  (460297, '', 'conversation/victor_questp_slums', 's_a9ac4d51', 0, 7),
  (460298, '', 'conversation/victor_questp_slums', 's_67e6df55', 304, 10),
  (460299, '', 'conversation/victor_questp_slums', 's_ee6997ba', 304, 13),
  (460300, '', 'conversation/victor_questp_slums', 's_76cc19da', 0, 15),
  (460301, '', 'conversation/victor_questp_hospital', 's_67a10ef6', 0, 4),
  (460302, '', 'conversation/victor_questp_hospital', 's_58411386', 0, 8),
  (460303, '', 'conversation/victor_questp_hospital', 's_ad2e138', 0, 5),
  (460304, '', 'conversation/victor_questp_hospital', 's_dafadce6', 0, 7),
  (460305, '', 'conversation/victor_questp_hospital', 's_67e6df55', 304, 10),
  (460306, '', 'conversation/victor_questp_hospital', 's_90ec63e0', 304, 13),
  (460307, '', 'conversation/victor_questp_hospital', 's_da9a29e9', 0, 15),
  (460308, '', 'conversation/victor_questn_cantina', 's_51ac4991', 305, 10),
  (460309, '', 'conversation/victor_questn_cantina', 's_19d90991', 0, 8),
  (460310, '', 'conversation/victor_questn_cantina', 's_90ec63e0', 304, 13),
  (460311, '', 'conversation/victor_questn_cantina', 's_62bf3631', 0, 15),
  (460312, '', 'conversation/victor_questn_capitol', 's_496168b6', 304, 10),
  (460313, '', 'conversation/victor_questn_capitol', 's_e50dbfc0', 0, 8),
  (460314, '', 'conversation/victor_questn_capitol', 's_b9b27823', 0, 7),
  (460315, '', 'conversation/victor_questn_capitol', 's_90ec63e0', 304, 13),
  (460316, '', 'conversation/victor_questn_capitol', 's_da9a29e9', 0, 15),
  (460317, '', 'conversation/sean_questp_house', 's_34f710c5', 0, 4),
  (460318, '', 'conversation/sean_questp_house', 's_51c40792', 0, 8),
  (460319, '', 'conversation/sean_questp_house', 's_ab4c4ff8', 0, 5),
  (460320, '', 'conversation/sean_questp_house', 's_67e6df55', 304, 10),
  (460321, '', 'conversation/sean_questp_house', 's_e69937da', 304, 13),
  (460322, '', 'conversation/sean_questp_house', 's_48b343d3', 0, 15),
  (460323, '', 'conversation/sean_questp_market', 's_cb056ffb', 0, 4),
  (460324, '', 'conversation/sean_questp_market', 's_de2e386f', 0, 8),
  (460325, '', 'conversation/sean_questp_market', 's_67e6df55', 0, 5),
  (460326, '', 'conversation/sean_questp_market', 's_a4149441', 304, 10),
  (460327, '', 'conversation/sean_questp_market', 's_fc27931b', 0, 7),
  (460328, '', 'conversation/sean_questp_market', 's_c82e9a2f', 304, 13),
  (460329, '', 'conversation/sean_questp_market', 's_6cd9792d', 0, 15),
  (460330, '', 'conversation/sean_questn_university', 's_36904010', 0, 4),
  (460331, '', 'conversation/sean_questn_university', 's_5ec23736', 304, 10),
  (460332, '', 'conversation/sean_questn_university', 's_b9b27823', 0, 7),
  (460333, '', 'conversation/sean_questn_university', 's_7e78bf8f', 304, 13),
  (460334, '', 'conversation/sean_questn_university', 's_7291fe2e', 0, 15),
  (460335, '', 'conversation/bestine_capitol01', 's_c82e9a2f', 0, 3),
  (460336, '', 'conversation/bestine_capitol01', 's_90ce1297', 0, 4);

INSERT IGNORE INTO conversation_option_batches (id, option_id) VALUES
  (314101, 460201),
  (314101, 460202),
  (314102, 460203),
  (314102, 460204),
  (314102, 460205),
  (314102, 460206),
  (314102, 460207),
  (314102, 460208),
  (314103, 460209),
  (314103, 460210),
  (314104, 460211),
  (314104, 460212),
  (314104, 460213),
  (314105, 460214),
  (314105, 460215),
  (314105, 460216),
  (314105, 460217),
  (314106, 460218),
  (314106, 460219),
  (314107, 460220),
  (314108, 460221),
  (314108, 460222),
  (314109, 460223),
  (314109, 460224),
  (314109, 460225),
  (314110, 460226),
  (314111, 460227),
  (314111, 460228),
  (314112, 460229),
  (314112, 460230),
  (314113, 460231),
  (314113, 460232),
  (314114, 460233),
  (314114, 460234),
  (314114, 460235),
  (314114, 460236),
  (314115, 460237),
  (314115, 460238),
  (314115, 460239),
  (314115, 460240),
  (314115, 460241),
  (314115, 460242),
  (314116, 460243),
  (314116, 460244),
  (314117, 460245),
  (314117, 460246),
  (314117, 460247),
  (314118, 460248),
  (314118, 460249),
  (314118, 460250),
  (314118, 460251),
  (314119, 460252),
  (314119, 460253),
  (314120, 460254),
  (314121, 460255),
  (314121, 460256),
  (314122, 460257),
  (314123, 460258),
  (314123, 460259),
  (314124, 460260),
  (314124, 460261),
  (314125, 460262),
  (314125, 460263),
  (314126, 460264),
  (314126, 460265),
  (314127, 460266),
  (314127, 460267),
  (314128, 460268),
  (314129, 460269),
  (314130, 460270),
  (314131, 460271),
  (314132, 460272),
  (314133, 460273),
  (314133, 460274),
  (314133, 460275),
  (314134, 460276),
  (314134, 460277),
  (314134, 460278),
  (314135, 460279),
  (314135, 460280),
  (314135, 460281),
  (314136, 460282),
  (314136, 460283),
  (314137, 460284),
  (314137, 460285),
  (314137, 460286),
  (314138, 460287),
  (314138, 460288),
  (314139, 460289),
  (314139, 460290),
  (314140, 460291),
  (314140, 460292),
  (314141, 460293),
  (314141, 460294),
  (314142, 460295),
  (314143, 460296),
  (314143, 460297),
  (314144, 460298),
  (314145, 460299),
  (314145, 460300),
  (314146, 460301),
  (314146, 460302),
  (314147, 460303),
  (314147, 460304),
  (314148, 460305),
  (314149, 460306),
  (314149, 460307),
  (314150, 460308),
  (314150, 460309),
  (314151, 460310),
  (314151, 460311),
  (314152, 460312),
  (314152, 460313),
  (314153, 460314),
  (314154, 460315),
  (314154, 460316),
  (314155, 460317),
  (314155, 460318),
  (314156, 460319),
  (314157, 460320),
  (314158, 460321),
  (314158, 460322),
  (314159, 460323),
  (314159, 460324),
  (314160, 460325),
  (314161, 460326),
  (314162, 460327),
  (314163, 460328),
  (314163, 460329),
  (314164, 460330),
  (314165, 460331),
  (314166, 460332),
  (314167, 460333),
  (314167, 460334),
  (314168, 460335),
  (314168, 460336);

INSERT IGNORE INTO conversation_pages (conversation_id, page, customText, stfFile, stfVariable, option_batch, animation) VALUES
  (3031, 1, '', 'conversation/victor_visalis', 's_57218e96', 0, 0),
  (3031, 2, '', 'conversation/victor_visalis', 's_a19e3981', 314101, 0),
  (3031, 3, '', 'conversation/victor_visalis', 's_aa1a9de6', 314102, 0),
  (3031, 4, '', 'conversation/victor_visalis', 's_26e91e91', 314103, 0),
  (3031, 5, '', 'conversation/victor_visalis', 's_4e29a0ab', 314104, 0),
  (3031, 6, '', 'conversation/victor_visalis', 's_c2b746c2', 314105, 0),
  (3031, 7, '', 'conversation/victor_visalis', 's_82dcbdca', 0, 0),
  (3031, 8, '', 'conversation/victor_visalis', 's_66e44ee', 0, 0),
  (3031, 9, '', 'conversation/victor_visalis', 's_ca4e3819', 314106, 0),
  (3031, 10, '', 'conversation/victor_visalis', 's_c34a7f30', 314107, 0),
  (3031, 11, '', 'conversation/victor_visalis', 's_6c1a2811', 314108, 0),
  (3031, 13, '', 'conversation/victor_visalis', 's_486664dd', 314109, 0),
  (3031, 14, '', 'conversation/victor_visalis', 's_dcd4d8d5', 314110, 0),
  (3031, 15, '', 'conversation/victor_visalis', 's_e8aff3cd', 314111, 0),
  (3031, 16, '', 'conversation/victor_visalis', 's_e6a20ca5', 0, 0),
  (3031, 17, '', 'conversation/victor_visalis', 's_73f65b89', 0, 0),
  (3031, 18, '', 'conversation/victor_visalis', 's_70973a58', 314112, 0),
  (3031, 20, '', 'conversation/victor_visalis', 's_572eae57', 0, 0),
  (3031, 21, '', 'conversation/victor_visalis', 's_eafac099', 0, 0),
  (3031, 22, '', 'conversation/victor_visalis', 's_1b6edbfe', 0, 0),
  (3031, 23, '', 'conversation/victor_visalis', 's_a58217e0', 0, 0),
  (3031, 30, '', 'conversation/victor_visalis', 's_7c4e7b68', 314113, 0),
  (3031, 31, '', 'conversation/victor_visalis', 's_52a836a3', 0, 0),
  (3031, 24, '', 'conversation/victor_visalis', 's_b0c249bb', 0, 0),
  (3031, 25, '', 'conversation/victor_visalis', 's_eafac099', 0, 0),
  (3031, 40, '', 'conversation/victor_visalis', 's_cc9cab18', 0, 0),
  (3031, 41, '', 'conversation/victor_visalis', 's_24f8534b', 0, 0),
  (3031, 42, '', 'conversation/victor_visalis', 's_adc1f0dc', 0, 0),
  (3031, 50, '', 'conversation/victor_visalis', 's_26684a50', 0, 0),
  (3031, 51, '', 'conversation/victor_visalis', 's_e52ed44', 0, 0),
  (3031, 52, '', 'conversation/victor_visalis', 's_d987b9fe', 0, 0),
  (3031, 53, '', 'conversation/victor_visalis', 's_41012fd2', 0, 0),
  (3031, 54, '', 'conversation/victor_visalis', 's_28586fd5', 0, 0),
  (3031, 55, '', 'conversation/victor_visalis', 's_cf6147b3', 0, 0),
  (3032, 1, '', 'conversation/sean_trenwell', 's_6718926b', 0, 0),
  (3032, 2, '', 'conversation/sean_trenwell', 's_52a14d49', 314114, 0),
  (3032, 3, '', 'conversation/sean_trenwell', 's_52a14d49', 314115, 0),
  (3032, 4, '', 'conversation/sean_trenwell', 's_68788cf5', 314116, 0),
  (3032, 5, '', 'conversation/sean_trenwell', 's_181e49f6', 314117, 0),
  (3032, 6, '', 'conversation/sean_trenwell', 's_47a2ec4d', 314118, 0),
  (3032, 7, '', 'conversation/sean_trenwell', 's_64c62370', 0, 0),
  (3032, 8, '', 'conversation/sean_trenwell', 's_4c2afce6', 0, 0),
  (3032, 9, '', 'conversation/sean_trenwell', 's_17a8ddce', 314119, 0),
  (3032, 10, '', 'conversation/sean_trenwell', 's_d15b93e5', 314120, 0),
  (3032, 11, '', 'conversation/sean_trenwell', 's_30eb7833', 314121, 0),
  (3032, 12, '', 'conversation/sean_trenwell', 's_7f70fe38', 0, 0),
  (3032, 13, '', 'conversation/sean_trenwell', 's_928992d9', 314122, 0),
  (3032, 14, '', 'conversation/sean_trenwell', 's_df1ac18d', 0, 0),
  (3032, 15, '', 'conversation/sean_trenwell', 's_c6d1b21', 314123, 0),
  (3032, 16, '', 'conversation/sean_trenwell', 's_2bc6a2f8', 0, 0),
  (3032, 17, '', 'conversation/sean_trenwell', 's_7fa991c4', 0, 0),
  (3032, 18, '', 'conversation/sean_trenwell', 's_91135631', 314124, 0),
  (3032, 19, '', 'conversation/sean_trenwell', 's_67295aa1', 314125, 0),
  (3032, 20, '', 'conversation/sean_trenwell', 's_51c418fd', 0, 0),
  (3032, 21, '', 'conversation/sean_trenwell', 's_9adf6cf2', 0, 0),
  (3032, 22, '', 'conversation/sean_trenwell', 's_51c418fd', 0, 0),
  (3032, 23, '', 'conversation/sean_trenwell', 's_8784f1db', 0, 0),
  (3032, 30, '', 'conversation/sean_trenwell', 's_a0d033e3', 314126, 0),
  (3032, 31, '', 'conversation/sean_trenwell', 's_aa0406b', 0, 0),
  (3032, 24, '', 'conversation/sean_trenwell', 's_51c418fd', 0, 0),
  (3032, 25, '', 'conversation/sean_trenwell', 's_9adf6cf2', 0, 0),
  (3032, 40, '', 'conversation/sean_trenwell', 's_f81b7edd', 0, 0),
  (3032, 41, '', 'conversation/sean_trenwell', 's_c27445f0', 0, 0),
  (3032, 42, '', 'conversation/sean_trenwell', 's_88b2f5bd', 0, 0),
  (3032, 50, '', 'conversation/sean_trenwell', 's_bad1d1bb', 0, 0),
  (3032, 51, '', 'conversation/sean_trenwell', 's_c1c018c3', 0, 0),
  (3032, 52, '', 'conversation/sean_trenwell', 's_91cc7d0', 0, 0),
  (3032, 53, '', 'conversation/sean_trenwell', 's_bb6b1f4b', 0, 0),
  (3032, 54, '', 'conversation/sean_trenwell', 's_a17fdb9a', 0, 0),
  (3032, 55, '', 'conversation/sean_trenwell', 's_a4a25b0f', 0, 0),
  (3033, 1, '', 'conversation/keanna_likyna', 's_36d62208', 0, 0),
  (3033, 2, '', 'conversation/keanna_likyna', 's_b1103974', 0, 0),
  (3033, 3, '', 'conversation/keanna_likyna', 's_398a575d', 314127, 0),
  (3033, 4, '', 'conversation/keanna_likyna', 's_c14a1c83', 314128, 0),
  (3033, 5, '', 'conversation/keanna_likyna', 's_8080f094', 314129, 0),
  (3033, 6, '', 'conversation/keanna_likyna', 's_a80d9308', 0, 0),
  (3033, 7, '', 'conversation/keanna_likyna', 's_b4ecef81', 0, 0),
  (3034, 1, '', 'conversation/indigo_siyan', 's_88b121e8', 0, 0),
  (3034, 2, '', 'conversation/indigo_siyan', 's_f10cc45e', 0, 0),
  (3034, 3, '', 'conversation/indigo_siyan', 's_bdba42ab', 314130, 0),
  (3034, 4, '', 'conversation/indigo_siyan', 's_7fe92f9e', 314131, 0),
  (3034, 5, '', 'conversation/indigo_siyan', 's_e095f053', 314132, 0),
  (3034, 6, '', 'conversation/indigo_siyan', 's_abf4a6a9', 0, 0),
  (3034, 7, '', 'conversation/indigo_siyan', 's_83beea8a', 0, 0),
  (3035, 1, '', 'conversation/tour_aryon', 's_b1c70765', 314133, 0),
  (3035, 2, '', 'conversation/tour_aryon', 's_2230b5b1', 0, 0),
  (3035, 3, '', 'conversation/tour_aryon', 's_3b657772', 314134, 0),
  (3035, 4, '', 'conversation/tour_aryon', 's_57d5a9c4', 314135, 0),
  (3035, 10, '', 'conversation/tour_aryon', 's_16d541d2', 314136, 0),
  (3035, 11, '', 'conversation/tour_aryon', 's_3c509be9', 314137, 0),
  (3035, 12, '', 'conversation/tour_aryon', 's_6ff89ddc', 314138, 0),
  (3035, 20, '', 'conversation/tour_aryon', 's_bf3641cd', 314139, 0),
  (3035, 21, '', 'conversation/tour_aryon', 's_f3d3efe5', 314140, 0),
  (3035, 22, '', 'conversation/tour_aryon', 's_7603d7cd', 0, 0),
  (3035, 23, '', 'conversation/tour_aryon', 's_b1e3db3e', 0, 0),
  (3035, 30, '', 'conversation/tour_aryon', 's_6beb48d3', 0, 0),
  (3035, 31, '', 'conversation/tour_aryon', 's_dfebee34', 0, 0),
  (3035, 32, '', 'conversation/tour_aryon', 's_ab50056b', 0, 0),
  (3035, 33, '', 'conversation/tour_aryon', 's_de483def', 0, 0),
  (3035, 40, '', 'conversation/tour_aryon', 's_7420991b', 0, 0),
  (3035, 41, '', 'conversation/tour_aryon', 's_1797f2fb', 0, 0),
  (3035, 42, '', 'conversation/tour_aryon', 's_f9c0d87f', 0, 0),
  (3035, 50, '', 'conversation/tour_aryon', 's_45511d66', 0, 0),
  (3035, 51, '', 'conversation/tour_aryon', 's_3dcd5980', 0, 0),
  (3035, 52, '', 'conversation/tour_aryon', 's_9b704e1e', 0, 0),
  (3035, 53, '', 'conversation/tour_aryon', 's_9e562b00', 0, 0),
  (3035, 54, '', 'conversation/tour_aryon', 's_9fadb4cd', 0, 0),
  (3035, 55, '', 'conversation/tour_aryon', 's_bc2f5e3d', 0, 0),
  (3035, 56, '', 'conversation/tour_aryon', 's_ae946995', 0, 0),
  (3035, 57, '', 'conversation/tour_aryon', 's_a87968a2', 0, 0),
  (3036, 1, '', 'conversation/victor_questp_slums', 's_f8cdce4', 0, 0),
  (3036, 2, '', 'conversation/victor_questp_slums', 's_dcb207ac', 0, 0),
  (3036, 3, '', 'conversation/victor_questp_slums', 's_f25283c7', 314141, 0),
  (3036, 4, '', 'conversation/victor_questp_slums', 's_222d159b', 314142, 0),
  (3036, 5, '', 'conversation/victor_questp_slums', 's_41e66644', 314143, 0),
  (3036, 6, '', 'conversation/victor_questp_slums', 's_41330c9c', 314144, 0),
  (3036, 7, '', 'conversation/victor_questp_slums', 's_76f08368', 0, 0),
  (3036, 8, '', 'conversation/victor_questp_slums', 's_5a5e0913', 0, 0),
  (3036, 10, '', 'conversation/victor_questp_slums', 's_22977a6d', 0, 0),
  (3036, 11, '', 'conversation/victor_questp_slums', 's_4f9d0087', 0, 0),
  (3036, 12, '', 'conversation/victor_questp_slums', 's_b6d2944c', 314145, 0),
  (3036, 13, '', 'conversation/victor_questp_slums', 's_b8dac377', 0, 0),
  (3036, 14, '', 'conversation/victor_questp_slums', 's_585b9214', 0, 0),
  (3036, 15, '', 'conversation/victor_questp_slums', 's_6ec1e03e', 0, 0),
  (3036, 16, '', 'conversation/victor_questp_slums', 's_4117e563', 0, 0),
  (3037, 1, '', 'conversation/victor_questp_hospital', 's_23306eeb', 0, 0),
  (3037, 2, '', 'conversation/victor_questp_hospital', 's_4c7aa64d', 0, 0),
  (3037, 3, '', 'conversation/victor_questp_hospital', 's_f2a042d2', 314146, 0),
  (3037, 4, '', 'conversation/victor_questp_hospital', 's_23ac5f59', 314147, 0),
  (3037, 5, '', 'conversation/victor_questp_hospital', 's_e0a4222c', 314148, 0),
  (3037, 7, '', 'conversation/victor_questp_hospital', 's_705d8e7c', 0, 0),
  (3037, 8, '', 'conversation/victor_questp_hospital', 's_2dc62c40', 0, 0),
  (3037, 10, '', 'conversation/victor_questp_hospital', 's_34c66631', 0, 0),
  (3037, 11, '', 'conversation/victor_questp_hospital', 's_b06dcd05', 0, 0),
  (3037, 12, '', 'conversation/victor_questp_hospital', 's_e4d6a9f4', 314149, 0),
  (3037, 13, '', 'conversation/victor_questp_hospital', 's_90c73952', 0, 0),
  (3037, 14, '', 'conversation/victor_questp_hospital', 's_46462c3d', 0, 0),
  (3037, 15, '', 'conversation/victor_questp_hospital', 's_abdf450b', 0, 0),
  (3037, 16, '', 'conversation/victor_questp_hospital', 's_7651d151', 0, 0),
  (3038, 1, '', 'conversation/victor_questn_cantina', 's_6307f85c', 0, 0),
  (3038, 2, '', 'conversation/victor_questn_cantina', 's_3665cc86', 0, 0),
  (3038, 3, '', 'conversation/victor_questn_cantina', 's_dcb68f7c', 314150, 0),
  (3038, 8, '', 'conversation/victor_questn_cantina', 's_ff29a83c', 0, 0),
  (3038, 10, '', 'conversation/victor_questn_cantina', 's_ac84b134', 0, 0),
  (3038, 11, '', 'conversation/victor_questn_cantina', 's_8a0cf969', 0, 0),
  (3038, 12, '', 'conversation/victor_questn_cantina', 's_89278f85', 314151, 0),
  (3038, 13, '', 'conversation/victor_questn_cantina', 's_ac84b134', 0, 0),
  (3038, 14, '', 'conversation/victor_questn_cantina', 's_f7347f40', 0, 0),
  (3038, 15, '', 'conversation/victor_questn_cantina', 's_36fef8c1', 0, 0),
  (3038, 16, '', 'conversation/victor_questn_cantina', 's_c70282a3', 0, 0),
  (3039, 1, '', 'conversation/victor_questn_capitol', 's_c1bf1629', 0, 0),
  (3039, 2, '', 'conversation/victor_questn_capitol', 's_7dcdb445', 0, 0),
  (3039, 3, '', 'conversation/victor_questn_capitol', 's_4d313a', 314152, 0),
  (3039, 7, '', 'conversation/victor_questn_capitol', 's_11cdd7b1', 0, 0),
  (3039, 8, '', 'conversation/victor_questn_capitol', 's_d638d2ec', 0, 0),
  (3039, 10, '', 'conversation/victor_questn_capitol', 's_ce8d51fb', 314153, 0),
  (3039, 11, '', 'conversation/victor_questn_capitol', 's_d2df4599', 0, 0),
  (3039, 12, '', 'conversation/victor_questn_capitol', 's_f62e5a7d', 314154, 0),
  (3039, 13, '', 'conversation/victor_questn_capitol', 's_6ddb06b2', 0, 0),
  (3039, 14, '', 'conversation/victor_questn_capitol', 's_99ef56dc', 0, 0),
  (3039, 15, '', 'conversation/victor_questn_capitol', 's_42deb08e', 0, 0),
  (3039, 16, '', 'conversation/victor_questn_capitol', 's_f688af52', 0, 0),
  (3040, 1, '', 'conversation/sean_questp_house', 's_2267c63c', 0, 0),
  (3040, 2, '', 'conversation/sean_questp_house', 's_d066eb10', 0, 0),
  (3040, 3, '', 'conversation/sean_questp_house', 's_f6effab8', 314155, 0),
  (3040, 4, '', 'conversation/sean_questp_house', 's_8a9c6889', 314156, 0),
  (3040, 5, '', 'conversation/sean_questp_house', 's_43e36f6f', 314157, 0),
  (3040, 8, '', 'conversation/sean_questp_house', 's_d5702a3b', 0, 0),
  (3040, 10, '', 'conversation/sean_questp_house', 's_47e61b76', 0, 0),
  (3040, 11, '', 'conversation/sean_questp_house', 's_198905a5', 0, 0),
  (3040, 12, '', 'conversation/sean_questp_house', 's_20b8d563', 314158, 0),
  (3040, 13, '', 'conversation/sean_questp_house', 's_9e4a0794', 0, 0),
  (3040, 14, '', 'conversation/sean_questp_house', 's_bd542a54', 0, 0),
  (3040, 15, '', 'conversation/sean_questp_house', 's_d6d23166', 0, 0),
  (3040, 16, '', 'conversation/sean_questp_house', 's_41f6594d', 0, 0),
  (3041, 1, '', 'conversation/sean_questp_market', 's_f319b246', 0, 0),
  (3041, 2, '', 'conversation/sean_questp_market', 's_7ffa475', 0, 0),
  (3041, 3, '', 'conversation/sean_questp_market', 's_faf0f6d6', 314159, 0),
  (3041, 4, '', 'conversation/sean_questp_market', 's_e61c91fe', 314160, 0),
  (3041, 5, '', 'conversation/sean_questp_market', 's_9e71b2ab', 314161, 0),
  (3041, 7, '', 'conversation/sean_questp_market', 's_60613aaf', 0, 0),
  (3041, 8, '', 'conversation/sean_questp_market', 's_ce0e0612', 0, 0),
  (3041, 10, '', 'conversation/sean_questp_market', 's_b4164d7b', 314162, 0),
  (3041, 11, '', 'conversation/sean_questp_market', 's_a1a4c8c9', 0, 0),
  (3041, 12, '', 'conversation/sean_questp_market', 's_40977666', 314163, 0),
  (3041, 13, '', 'conversation/sean_questp_market', 's_14d1042b', 0, 0),
  (3041, 14, '', 'conversation/sean_questp_market', 's_1b885620', 0, 0),
  (3041, 15, '', 'conversation/sean_questp_market', 's_c1035c83', 0, 0),
  (3041, 16, '', 'conversation/sean_questp_market', 's_c8e9e99a', 0, 0),
  (3042, 1, '', 'conversation/sean_questn_university', 's_9c880546', 0, 0),
  (3042, 2, '', 'conversation/sean_questn_university', 's_3c4a2f4', 0, 0),
  (3042, 3, '', 'conversation/sean_questn_university', 's_5788afea', 314164, 0),
  (3042, 4, '', 'conversation/sean_questn_university', 's_7c259594', 314165, 0),
  (3042, 7, '', 'conversation/sean_questn_university', 's_e656ba0c', 0, 0),
  (3042, 10, '', 'conversation/sean_questn_university', 's_799ad811', 314166, 0),
  (3042, 11, '', 'conversation/sean_questn_university', 's_dac635d2', 0, 0),
  (3042, 12, '', 'conversation/sean_questn_university', 's_656e8f97', 314167, 0),
  (3042, 13, '', 'conversation/sean_questn_university', 's_dcf7aa7a', 0, 0),
  (3042, 14, '', 'conversation/sean_questn_university', 's_99711fbf', 0, 0),
  (3042, 15, '', 'conversation/sean_questn_university', 's_b8a92f09', 0, 0),
  (3042, 16, '', 'conversation/sean_questn_university', 's_70145cf1', 0, 0),
  (3043, 1, '', 'conversation/bestine_rumor02', 's_f9db7bbe', 0, 0),
  (3043, 2, '', 'conversation/bestine_rumor02', 's_f74566b1', 0, 0),
  (3044, 1, '', 'conversation/bestine_rumor03', 's_cd086fbf', 0, 0),
  (3044, 2, '', 'conversation/bestine_rumor03', 's_848f500b', 0, 0),
  (3045, 1, '', 'conversation/bestine_rumor04', 's_e4577019', 0, 0),
  (3045, 2, '', 'conversation/bestine_rumor04', 's_156c9c13', 0, 0),
  (3046, 1, '', 'conversation/bestine_rumor05', 's_a65f8ef3', 0, 0),
  (3046, 2, '', 'conversation/bestine_rumor05', 's_a3f92c54', 0, 0),
  (3047, 1, '', 'conversation/bestine_rumor06', 's_c3f5586a', 0, 0),
  (3047, 2, '', 'conversation/bestine_rumor06', 's_e63228d2', 0, 0),
  (3048, 1, '', 'conversation/bestine_rumor07', 's_3626560c', 0, 0),
  (3048, 2, '', 'conversation/bestine_rumor07', 's_49709fbf', 0, 0),
  (3049, 1, '', 'conversation/bestine_rumor08', 's_71b4d773', 0, 0),
  (3049, 2, '', 'conversation/bestine_rumor08', 's_ba912d0c', 0, 0),
  (3050, 1, '', 'conversation/bestine_rumor09', 's_44776715', 0, 0),
  (3050, 2, '', 'conversation/bestine_rumor09', 's_3415564', 0, 0),
  (3051, 1, '', 'conversation/bestine_rumor10', 's_9a864cde', 0, 0),
  (3051, 2, '', 'conversation/bestine_rumor10', 's_3fb4ad13', 0, 0),
  (3052, 1, '', 'conversation/bestine_rumor11', 's_7f471bf9', 0, 0),
  (3052, 2, '', 'conversation/bestine_rumor11', 's_e2e56485', 0, 0),
  (3053, 1, '', 'conversation/bestine_rumor12', 's_9a4ad400', 0, 0),
  (3053, 2, '', 'conversation/bestine_rumor12', 's_5028a3e0', 0, 0),
  (3054, 1, '', 'conversation/bestine_capitol01', 's_f9dda042', 314168, 0),
  (3054, 2, '', 'conversation/bestine_capitol01', 's_da5842cb', 0, 0),
  (3054, 3, '', 'conversation/bestine_capitol01', 's_8819f19f', 0, 0),
  (3054, 4, '', 'conversation/bestine_capitol01', 's_edaf838a', 0, 0),
  (3055, 1, '', 'conversation/bestine_capitol02', 's_bdbf995f', 0, 0),
  (3055, 2, '', 'conversation/bestine_capitol02', 's_d18211cb', 0, 0),
  (3056, 1, '', 'conversation/bestine_capitol03', 's_a65103f5', 0, 0),
  (3056, 2, '', 'conversation/bestine_capitol03', 's_4fc77052', 0, 0),
  (3057, 1, '', 'conversation/bestine_capitol04', 's_754d87ee', 0, 0),
  (3057, 2, '', 'conversation/bestine_capitol04', 's_2fcca84c', 0, 0);

-- the museum's curator speaks for Trenwell
INSERT IGNORE INTO conversation_options (id, customText, stf_file, stf_variable, event, pageLink) VALUES
  (460801, '', 'conversation/lilas_dinhint', 's_8b3d6e46', 331, 70),
  (460802, '', 'conversation/lilas_dinhint', 's_26c02ad3', 333, 73),
  (460803, '', 'conversation/lilas_dinhint', 's_6d1148d8', 332, 71),
  (460804, '', 'conversation/lilas_dinhint', 's_b9b27823', 0, 40),
  (460805, '', 'conversation/lilas_dinhint', 's_b67247f1', 0, 40);

INSERT IGNORE INTO conversation_option_batches (id, option_id) VALUES
  (314001, 460801),
  (314002, 460801),
  (314001, 460802),
  (314002, 460802),
  (314401, 460803),
  (314402, 460804),
  (314403, 460805);

INSERT IGNORE INTO conversation_pages (conversation_id, page, customText, stfFile, stfVariable, option_batch, animation) VALUES
  (3021, 70, '', 'conversation/lilas_dinhint', 's_7c297430', 314401, 0),
  (3021, 71, '', 'conversation/lilas_dinhint', 's_7b488371', 314402, 0),
  (3021, 72, '', 'conversation/lilas_dinhint', 's_4f010def', 0, 0),
  (3021, 73, '', 'conversation/lilas_dinhint', 's_71561c79', 314403, 0),
  (3021, 74, '', 'conversation/lilas_dinhint', 's_4f010def', 0, 0);

-- things
INSERT IGNORE INTO item_types (id, object_string, stf_name, stf_file, stf_detail_name, stf_detail_file, bazaar_category, equipSlots, equipRestrictions, complete, b_isSitable, container) VALUES
  (9991, 'object/tangible/loot/quest/shared_victor_campaign_disk.iff', 'victor_campaign_disk', 'item_n', 'victor_campaign_disk', 'item_d', 8205, '0', 0, 'No', 0, 0),
  (9992, 'object/tangible/loot/quest/shared_sean_campaign_disk.iff', 'sean_campaign_disk', 'item_n', 'sean_campaign_disk', 'item_d', 8205, '0', 0, 'No', 0, 0),
  (9993, 'object/tangible/loot/quest/shared_victor_questp_testimony.iff', 'victor_questp_testimony', 'item_n', 'victor_questp_testimony', 'item_d', 8205, '0', 0, 'No', 0, 0),
  (9994, 'object/tangible/loot/quest/shared_victor_questp_receipt.iff', 'victor_questp_receipt', 'item_n', 'victor_questp_receipt', 'item_d', 8205, '0', 0, 'No', 0, 0),
  (9995, 'object/tangible/loot/quest/shared_victor_questp_jregistry.iff', 'victor_questp_jregistry', 'item_n', 'victor_questp_jregistry', 'item_d', 8205, '0', 0, 'No', 0, 0),
  (9996, 'object/tangible/loot/quest/shared_victor_questn_dseal.iff', 'victor_questn_dseal', 'item_n', 'victor_questn_dseal', 'item_d', 8205, '0', 0, 'No', 0, 0),
  (9997, 'object/tangible/loot/quest/shared_victor_questn_hlist.iff', 'victor_questn_hlist', 'item_n', 'victor_questn_hlist', 'item_d', 8205, '0', 0, 'No', 0, 0),
  (9998, 'object/tangible/loot/quest/shared_victor_questn_journal.iff', 'victor_questn_journal', 'item_n', 'victor_questn_journal', 'item_d', 8205, '0', 0, 'No', 0, 0),
  (9999, 'object/tangible/loot/quest/shared_sean_questp_ctestimony.iff', 'sean_questp_ctestimony', 'item_n', 'sean_questp_ctestimony', 'item_d', 8205, '0', 0, 'No', 0, 0),
  (10000, 'object/tangible/loot/quest/shared_sean_questp_htestimony.iff', 'sean_questp_htestimony', 'item_n', 'sean_questp_htestimony', 'item_d', 8205, '0', 0, 'No', 0, 0),
  (10001, 'object/tangible/loot/quest/shared_sean_questp_mdisk.iff', 'sean_questp_mdisk', 'item_n', 'sean_questp_mdisk', 'item_d', 8205, '0', 0, 'No', 0, 0),
  (10002, 'object/tangible/loot/quest/shared_sean_questn_gpapers.iff', 'sean_questn_gpapers', 'item_n', 'sean_questn_gpapers', 'item_d', 8205, '0', 0, 'No', 0, 0),
  (10003, 'object/tangible/loot/quest/shared_sean_questn_alog.iff', 'sean_questn_alog', 'item_n', 'sean_questn_alog', 'item_d', 8205, '0', 0, 'No', 0, 0),
  (10004, 'object/tangible/loot/quest/shared_sean_questn_tdisk.iff', 'sean_questn_tdisk', 'item_n', 'sean_questn_tdisk', 'item_d', 8205, '0', 0, 'No', 0, 0);

INSERT IGNORE INTO item_family_attribute_defaults (item_type_id, attribute_id, family_id, attribute_value, attribute_value_max, attribute_order, attribute_type)
  SELECT v.id, a.id, 9, v.value, '', IF(a.name = 'volume', 3, 5), 0 FROM (
    SELECT 9991 AS id, 'volume' AS name, '1' AS value
    UNION ALL SELECT 9991, 'original_name', '@item_n:victor_campaign_disk'
    UNION ALL SELECT 9992, 'volume', '1'
    UNION ALL SELECT 9992, 'original_name', '@item_n:sean_campaign_disk'
    UNION ALL SELECT 9993, 'volume', '1'
    UNION ALL SELECT 9993, 'original_name', '@item_n:victor_questp_testimony'
    UNION ALL SELECT 9994, 'volume', '1'
    UNION ALL SELECT 9994, 'original_name', '@item_n:victor_questp_receipt'
    UNION ALL SELECT 9995, 'volume', '1'
    UNION ALL SELECT 9995, 'original_name', '@item_n:victor_questp_jregistry'
    UNION ALL SELECT 9996, 'volume', '1'
    UNION ALL SELECT 9996, 'original_name', '@item_n:victor_questn_dseal'
    UNION ALL SELECT 9997, 'volume', '1'
    UNION ALL SELECT 9997, 'original_name', '@item_n:victor_questn_hlist'
    UNION ALL SELECT 9998, 'volume', '1'
    UNION ALL SELECT 9998, 'original_name', '@item_n:victor_questn_journal'
    UNION ALL SELECT 9999, 'volume', '1'
    UNION ALL SELECT 9999, 'original_name', '@item_n:sean_questp_ctestimony'
    UNION ALL SELECT 10000, 'volume', '1'
    UNION ALL SELECT 10000, 'original_name', '@item_n:sean_questp_htestimony'
    UNION ALL SELECT 10001, 'volume', '1'
    UNION ALL SELECT 10001, 'original_name', '@item_n:sean_questp_mdisk'
    UNION ALL SELECT 10002, 'volume', '1'
    UNION ALL SELECT 10002, 'original_name', '@item_n:sean_questn_gpapers'
    UNION ALL SELECT 10003, 'volume', '1'
    UNION ALL SELECT 10003, 'original_name', '@item_n:sean_questn_alog'
    UNION ALL SELECT 10004, 'volume', '1'
    UNION ALL SELECT 10004, 'original_name', '@item_n:sean_questn_tdisk'
  ) v INNER JOIN attributes a ON (a.name = v.name);

-- the rare painting
INSERT IGNORE INTO item_types (id, object_string, stf_name, stf_file, stf_detail_name, stf_detail_file, bazaar_category, equipSlots, equipRestrictions, complete, b_isSitable, container) VALUES
  (10005, 'object/tangible/painting/shared_bestine_quest_painting.iff', 'bestine_quest_painting', 'frn_n', 'bestine_quest_painting', 'frn_d', 8203, '0', 0, 'No', 0, 0);


-- The painting, and the badge in one piece.
CREATE TEMPORARY TABLE new_defaults (family INT, template CHAR(255), attribute CHAR(255), value CHAR(255), place INT) DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;
INSERT INTO new_defaults VALUES
  (5, 'object/tangible/painting/shared_bestine_quest_painting.iff', 'volume', '1', 3),
  (5, 'object/tangible/painting/shared_bestine_quest_painting.iff', 'original_name', '@frn_n:bestine_quest_painting', 4),
  (7, 'object/tangible/wearables/necklace/shared_bestine_quest_badge.iff', 'condition', '100/100', 3);
INSERT INTO item_family_attribute_defaults (family_id, item_type_id, attribute_id, attribute_value, attribute_value_max, attribute_order, attribute_type)
  SELECT n.family, i.id, a.id, n.value, '', n.place, 0 FROM new_defaults n INNER JOIN item_types i ON (i.object_string = n.template) INNER JOIN attributes a ON (a.name = n.attribute)
  ON DUPLICATE KEY UPDATE attribute_value = IF(item_family_attribute_defaults.attribute_value IN ('', '-', '###/###'), VALUES(attribute_value), item_family_attribute_defaults.attribute_value);
DROP TEMPORARY TABLE new_defaults;
-- The sword had no values. No source has any: those of the plain sword.
UPDATE item_family_attribute_defaults d INNER JOIN item_family_attribute_defaults o ON (o.family_id = d.family_id AND o.attribute_id = d.attribute_id)
    INNER JOIN item_types i ON (i.id = o.item_type_id AND i.object_string = 'object/weapon/melee/sword/shared_sword_01.iff')
  SET d.attribute_value = o.attribute_value WHERE d.family_id = 10 AND d.item_type_id = 2650 AND d.attribute_value = '-';

-- The terminals and desks of the two offices stood there without doing anything; the script puts up those that do, under the numbers that the client knows.
DELETE FROM items WHERE id IN (5565562, 5565565) AND parent_id IN (926480, 926483);
DELETE FROM terminals WHERE id IN (5565563, 5565564) AND parent_id IN (926480, 926483);

INSERT INTO config_zone_scripts (planet_id, file, priority)
  SELECT 8, 'script/quests/bestine/elections.cs', 0 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM config_zone_scripts WHERE planet_id = 8 AND file = 'script/quests/bestine/elections.cs');

