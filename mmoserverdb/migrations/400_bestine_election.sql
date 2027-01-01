-- The elections of Bestine (docs/BESTINE.md), written by tools/reference/bestine_election_sql.py: edit that, not this. The candidates, their secretaries, the governor, the
-- witnesses and the talk of the town (keys of the client's texts), what speaks for and against the two, the rewards, and where the elections are kept. And what the winner brings
-- with him: the hunt for the Tuskens' leaders, the wreck of the Red-Sin Valon, the merchant for stones.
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

CREATE TABLE IF NOT EXISTS bestine_errands (
  character_id BIGINT(20) UNSIGNED NOT NULL,
  hunt TINYINT(3) UNSIGNED NOT NULL DEFAULT 0 COMMENT 'for Visalis: 1 after the Executioner, 2 rewarded',
  search TINYINT(3) UNSIGNED NOT NULL DEFAULT 0 COMMENT 'for Trenwell: 1 looks for the disk, 2 his historian has seen it, 3 he has, 4 it is destroyed, 5 rewarded, 6 sold to the Hutts',
  sold_in INT(10) UNSIGNED NOT NULL DEFAULT 0 COMMENT 'the election after which Trenwell was in office then: until the next one is over he speaks to him no more',
  PRIMARY KEY (character_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;

INSERT IGNORE INTO election_settings (name, value, source) VALUES
  ('election_seconds', 604800, '7 days: the game''s wiki, for the time before the NGE'),
  ('pause_seconds', 1468800, 'about 24 days from one to the next: the same'),
  ('tusken_seconds', 21600, 'until the Tuskens'' leaders are back: our own choice; the original had them twice after a restart'),
  ('trooper_seconds', 300, 'until one of the additional troopers is back: as the garrisons'),
  ('merchant_here_seconds', 1800, 'how long the merchant for stones stays (not there from time to time: a players'' guide); the time is our own choice'),
  ('merchant_gone_seconds', 1800, 'and how long he is away: the same');

-- who was missing in the two offices of the capitol (places: the game's wiki, and the furniture that the client has there)
INSERT IGNORE INTO persistent_npcs (id, parentId, family, type, firstName, lastName, posture, moodId, state, cl, faction, oX, oY, oZ, oW, x, y, z, planet_id, stf_variable_id, stf_file_id, scale) VALUES
  (47513196005, 926483, 13, 'object/mobile/shared_dressed_sean_trenwell.iff', 'Sean', 'Trenwell', 0, 0, 0, 1, 1, 0, 0, 0, 1, 19.9, 3.22, -35.4, 8, 'human_base_male', 'npc_name', 1),
  (47513196007, 926480, 13, 'object/mobile/shared_dressed_keanna_likyna.iff', 'Keanna', 'Li''kyna', 0, 0, 0, 1, 1, 0, -0.9239, 0, 0.3827, -17.0, 3.22, 26.4, 8, 'human_base_female', 'npc_name', 1),
  (47513196009, 926483, 13, 'object/mobile/shared_dressed_indigo_siyan.iff', 'Indigo', 'Siyan', 0, 0, 0, 1, 1, 0, -0.3827, 0, 0.9239, 25.9, 3.22, -35.0, 8, 'twilek_base_female', 'npc_name', 1);

-- the others stand where they belong
UPDATE persistent_npcs SET family = 13 WHERE id IN (47513075835, 47513075839, 47513076205, 47513075809, 47513076141, 47513075865, 47513076055, 47513075911, 47513076079, 47513075813, 47513075811, 47513075925, 47513075951, 47513075963, 47513075939, 47513076179, 47513076173, 47513076233, 47513076229, 47513075807, 47513075867, 47513075861, 47513075863, 47513075841, 47513076195, 47513075871);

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
    UNION ALL SELECT 47513076195, 'base_conversation', '3059'
    UNION ALL SELECT 47513075871, 'base_conversation', '3060'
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
  (3057, 'the elections of Bestine: capitol04'),
  (3058, 'the elections of Bestine: historian'),
  (3059, 'the elections of Bestine: contact'),
  (3060, 'the elections of Bestine: informant'),
  (3061, 'the elections of Bestine: merchant');

INSERT IGNORE INTO conversation_options (id, customText, stf_file, stf_variable, event, pageLink) VALUES
  (460201, '', 'conversation/victor_visalis', 's_edafb11b', 312, 60),
  (460202, '', 'conversation/victor_visalis', 's_cbb4f307', 314, 72),
  (460203, '', 'conversation/victor_visalis', 's_42c394e0', 314, 64),
  (460204, '', 'conversation/victor_visalis', 's_6641e79e', 315, 65),
  (460205, '', 'conversation/victor_visalis', 's_f70821a3', 316, 66),
  (460206, '', 'conversation/victor_visalis', 's_380817dd', 317, 70),
  (460207, '', 'conversation/victor_visalis', 's_82af0027', 310, 40),
  (460208, '', 'conversation/victor_visalis', 's_30e8118', 0, 51),
  (460209, '', 'conversation/victor_visalis', 's_edafb11b', 312, 60),
  (460210, '', 'conversation/victor_visalis', 's_cbb4f307', 314, 72),
  (460211, '', 'conversation/victor_visalis', 's_42c394e0', 314, 64),
  (460212, '', 'conversation/victor_visalis', 's_6641e79e', 315, 65),
  (460213, '', 'conversation/victor_visalis', 's_f70821a3', 316, 66),
  (460214, '', 'conversation/victor_visalis', 's_380817dd', 317, 70),
  (460215, '', 'conversation/victor_visalis', 's_b826b85a', 0, 10),
  (460216, '', 'conversation/victor_visalis', 's_bae6b22d', 0, 13),
  (460217, '', 'conversation/victor_visalis', 's_1a50f0d3', 0, 14),
  (460218, '', 'conversation/victor_visalis', 's_de1eacb3', 311, 15),
  (460219, '', 'conversation/victor_visalis', 's_435f07d4', 310, 40),
  (460220, '', 'conversation/victor_visalis', 's_dea56128', 0, 50),
  (460221, '', 'conversation/victor_visalis', 's_edafb11b', 312, 60),
  (460222, '', 'conversation/victor_visalis', 's_cbb4f307', 314, 72),
  (460223, '', 'conversation/victor_visalis', 's_42c394e0', 314, 64),
  (460224, '', 'conversation/victor_visalis', 's_6641e79e', 315, 65),
  (460225, '', 'conversation/victor_visalis', 's_f70821a3', 316, 66),
  (460226, '', 'conversation/victor_visalis', 's_380817dd', 317, 70),
  (460227, '', 'conversation/victor_visalis', 's_5492e753', 302, 16),
  (460228, '', 'conversation/victor_visalis', 's_67dbab18', 0, 52),
  (460229, '', 'conversation/victor_visalis', 's_edafb11b', 312, 60),
  (460230, '', 'conversation/victor_visalis', 's_cbb4f307', 314, 72),
  (460231, '', 'conversation/victor_visalis', 's_42c394e0', 314, 64),
  (460232, '', 'conversation/victor_visalis', 's_6641e79e', 315, 65),
  (460233, '', 'conversation/victor_visalis', 's_f70821a3', 316, 66),
  (460234, '', 'conversation/victor_visalis', 's_380817dd', 317, 70),
  (460235, '', 'conversation/victor_visalis', 's_6ac98e49', 303, 30),
  (460236, '', 'conversation/victor_visalis', 's_700330a5', 0, 53),
  (460237, '', 'conversation/victor_visalis', 's_9201d81b', 0, 52),
  (460238, '', 'conversation/victor_visalis', 's_edafb11b', 312, 60),
  (460239, '', 'conversation/victor_visalis', 's_cbb4f307', 314, 72),
  (460240, '', 'conversation/victor_visalis', 's_42c394e0', 314, 64),
  (460241, '', 'conversation/victor_visalis', 's_6641e79e', 315, 65),
  (460242, '', 'conversation/victor_visalis', 's_f70821a3', 316, 66),
  (460243, '', 'conversation/victor_visalis', 's_380817dd', 317, 70),
  (460244, '', 'conversation/victor_visalis', 's_a76ad142', 0, 17),
  (460245, '', 'conversation/victor_visalis', 's_da9a29e9', 0, 53),
  (460246, '', 'conversation/victor_visalis', 's_435f07d4', 310, 40),
  (460247, '', 'conversation/victor_visalis', 's_87b97dc', 0, 54),
  (460248, '', 'conversation/victor_visalis', 's_edafb11b', 312, 60),
  (460249, '', 'conversation/victor_visalis', 's_cbb4f307', 314, 72),
  (460250, '', 'conversation/victor_visalis', 's_42c394e0', 314, 64),
  (460251, '', 'conversation/victor_visalis', 's_6641e79e', 315, 65),
  (460252, '', 'conversation/victor_visalis', 's_f70821a3', 316, 66),
  (460253, '', 'conversation/victor_visalis', 's_380817dd', 317, 70),
  (460254, '', 'conversation/victor_visalis', 's_edafb11b', 312, 60),
  (460255, '', 'conversation/victor_visalis', 's_cbb4f307', 314, 72),
  (460256, '', 'conversation/victor_visalis', 's_42c394e0', 314, 64),
  (460257, '', 'conversation/victor_visalis', 's_6641e79e', 315, 65),
  (460258, '', 'conversation/victor_visalis', 's_f70821a3', 316, 66),
  (460259, '', 'conversation/victor_visalis', 's_380817dd', 317, 70),
  (460260, '', 'conversation/victor_visalis', 's_c82e9a2f', 301, 22),
  (460261, '', 'conversation/victor_visalis', 's_ee26e33e', 0, 54),
  (460262, '', 'conversation/victor_visalis', 's_540ac7e9', 0, 11),
  (460263, '', 'conversation/victor_visalis', 's_9e0196ed', 301, 20),
  (460264, '', 'conversation/victor_visalis', 's_5c46daeb', 0, 55),
  (460265, '', 'conversation/victor_visalis', 's_b826b85a', 0, 10),
  (460266, '', 'conversation/victor_visalis', 's_390b2857', 0, 10),
  (460267, '', 'conversation/victor_visalis', 's_dea56128', 0, 50),
  (460268, '', 'conversation/victor_visalis', 's_540ac7e9', 0, 18),
  (460269, '', 'conversation/victor_visalis', 's_b826b85a', 0, 10),
  (460270, '', 'conversation/victor_visalis', 's_9201d81b', 0, 50),
  (460271, '', 'conversation/victor_visalis', 's_bae6b22d', 0, 13),
  (460272, '', 'conversation/victor_visalis', 's_6cf7afee', 0, 50),
  (460273, '', 'conversation/victor_visalis', 's_9e0196ed', 301, 24),
  (460274, '', 'conversation/victor_visalis', 's_23e4ded2', 0, 55),
  (460275, '', 'conversation/victor_visalis', 's_390b2857', 0, 61),
  (460276, '', 'conversation/victor_visalis', 's_e9a49e3', 0, 73),
  (460277, '', 'conversation/victor_visalis', 's_177e9cb7', 313, 62),
  (460278, '', 'conversation/victor_visalis', 's_23e4ded2', 0, 63),
  (460279, '', 'conversation/sean_trenwell', 's_6a0bba8c', 318, 60),
  (460280, '', 'conversation/sean_trenwell', 's_35bc21ba', 320, 71),
  (460281, '', 'conversation/sean_trenwell', 's_a068d8f2', 320, 69),
  (460282, '', 'conversation/sean_trenwell', 's_238ef4f6', 320, 65),
  (460283, '', 'conversation/sean_trenwell', 's_49368633', 323, 72),
  (460284, '', 'conversation/sean_trenwell', 's_a3734170', 324, 73),
  (460285, '', 'conversation/sean_trenwell', 's_9fa98668', 326, 78),
  (460286, '', 'conversation/sean_trenwell', 's_7eabd120', 310, 40),
  (460287, '', 'conversation/sean_trenwell', 's_f2b0fbc2', 0, 14),
  (460288, '', 'conversation/sean_trenwell', 's_81f9db80', 0, 51),
  (460289, '', 'conversation/sean_trenwell', 's_6a0bba8c', 318, 60),
  (460290, '', 'conversation/sean_trenwell', 's_35bc21ba', 320, 71),
  (460291, '', 'conversation/sean_trenwell', 's_a068d8f2', 320, 69),
  (460292, '', 'conversation/sean_trenwell', 's_238ef4f6', 320, 65),
  (460293, '', 'conversation/sean_trenwell', 's_49368633', 323, 72),
  (460294, '', 'conversation/sean_trenwell', 's_a3734170', 324, 73),
  (460295, '', 'conversation/sean_trenwell', 's_9fa98668', 326, 78),
  (460296, '', 'conversation/sean_trenwell', 's_b826b85a', 0, 10),
  (460297, '', 'conversation/sean_trenwell', 's_6ba0df1d', 0, 13),
  (460298, '', 'conversation/sean_trenwell', 's_f2b0fbc2', 0, 14),
  (460299, '', 'conversation/sean_trenwell', 's_3ab76f84', 311, 15),
  (460300, '', 'conversation/sean_trenwell', 's_7eabd120', 310, 40),
  (460301, '', 'conversation/sean_trenwell', 's_82e87c1c', 0, 50),
  (460302, '', 'conversation/sean_trenwell', 's_6a0bba8c', 318, 60),
  (460303, '', 'conversation/sean_trenwell', 's_35bc21ba', 320, 71),
  (460304, '', 'conversation/sean_trenwell', 's_a068d8f2', 320, 69),
  (460305, '', 'conversation/sean_trenwell', 's_238ef4f6', 320, 65),
  (460306, '', 'conversation/sean_trenwell', 's_49368633', 323, 72),
  (460307, '', 'conversation/sean_trenwell', 's_a3734170', 324, 73),
  (460308, '', 'conversation/sean_trenwell', 's_9fa98668', 326, 78),
  (460309, '', 'conversation/sean_trenwell', 's_ef067f71', 0, 19),
  (460310, '', 'conversation/sean_trenwell', 's_bab1f93a', 0, 52),
  (460311, '', 'conversation/sean_trenwell', 's_6a0bba8c', 318, 60),
  (460312, '', 'conversation/sean_trenwell', 's_35bc21ba', 320, 71),
  (460313, '', 'conversation/sean_trenwell', 's_a068d8f2', 320, 69),
  (460314, '', 'conversation/sean_trenwell', 's_238ef4f6', 320, 65),
  (460315, '', 'conversation/sean_trenwell', 's_49368633', 323, 72),
  (460316, '', 'conversation/sean_trenwell', 's_a3734170', 324, 73),
  (460317, '', 'conversation/sean_trenwell', 's_9fa98668', 326, 78),
  (460318, '', 'conversation/sean_trenwell', 's_338ea1e3', 303, 30),
  (460319, '', 'conversation/sean_trenwell', 's_8b63bfe1', 0, 53),
  (460320, '', 'conversation/sean_trenwell', 's_e7ffff2', 0, 54),
  (460321, '', 'conversation/sean_trenwell', 's_6a0bba8c', 318, 60),
  (460322, '', 'conversation/sean_trenwell', 's_35bc21ba', 320, 71),
  (460323, '', 'conversation/sean_trenwell', 's_a068d8f2', 320, 69),
  (460324, '', 'conversation/sean_trenwell', 's_238ef4f6', 320, 65),
  (460325, '', 'conversation/sean_trenwell', 's_49368633', 323, 72),
  (460326, '', 'conversation/sean_trenwell', 's_a3734170', 324, 73),
  (460327, '', 'conversation/sean_trenwell', 's_9fa98668', 326, 78),
  (460328, '', 'conversation/sean_trenwell', 's_d6a9a15d', 0, 17),
  (460329, '', 'conversation/sean_trenwell', 's_8b63bfe1', 0, 53),
  (460330, '', 'conversation/sean_trenwell', 's_7eabd120', 310, 40),
  (460331, '', 'conversation/sean_trenwell', 's_e7ffff2', 0, 54),
  (460332, '', 'conversation/sean_trenwell', 's_6a0bba8c', 318, 60),
  (460333, '', 'conversation/sean_trenwell', 's_35bc21ba', 320, 71),
  (460334, '', 'conversation/sean_trenwell', 's_a068d8f2', 320, 69),
  (460335, '', 'conversation/sean_trenwell', 's_238ef4f6', 320, 65),
  (460336, '', 'conversation/sean_trenwell', 's_49368633', 323, 72),
  (460337, '', 'conversation/sean_trenwell', 's_a3734170', 324, 73),
  (460338, '', 'conversation/sean_trenwell', 's_9fa98668', 326, 78),
  (460339, '', 'conversation/sean_trenwell', 's_6a0bba8c', 318, 60),
  (460340, '', 'conversation/sean_trenwell', 's_35bc21ba', 320, 71),
  (460341, '', 'conversation/sean_trenwell', 's_a068d8f2', 320, 69),
  (460342, '', 'conversation/sean_trenwell', 's_238ef4f6', 320, 65),
  (460343, '', 'conversation/sean_trenwell', 's_49368633', 323, 72),
  (460344, '', 'conversation/sean_trenwell', 's_a3734170', 324, 73),
  (460345, '', 'conversation/sean_trenwell', 's_9fa98668', 326, 78),
  (460346, '', 'conversation/sean_trenwell', 's_ff7aeed7', 301, 22),
  (460347, '', 'conversation/sean_trenwell', 's_9a679e7f', 0, 55),
  (460348, '', 'conversation/sean_trenwell', 's_540ac7e9', 0, 11),
  (460349, '', 'conversation/sean_trenwell', 's_1059c36e', 301, 20),
  (460350, '', 'conversation/sean_trenwell', 's_fe8dd35a', 0, 55),
  (460351, '', 'conversation/sean_trenwell', 's_540ac7e9', 0, 18),
  (460352, '', 'conversation/sean_trenwell', 's_ef067f71', 0, 10),
  (460353, '', 'conversation/sean_trenwell', 's_82e87c1c', 0, 50),
  (460354, '', 'conversation/sean_trenwell', 's_ef067f71', 0, 10),
  (460355, '', 'conversation/sean_trenwell', 's_82e87c1c', 0, 50),
  (460356, '', 'conversation/sean_trenwell', 's_1059c36e', 302, 16),
  (460357, '', 'conversation/sean_trenwell', 's_3ba540c', 0, 55),
  (460358, '', 'conversation/sean_trenwell', 's_641d98d5', 301, 24),
  (460359, '', 'conversation/sean_trenwell', 's_1e5ba263', 0, 55),
  (460360, '', 'conversation/sean_trenwell', 's_540ac7e9', 0, 61),
  (460361, '', 'conversation/sean_trenwell', 's_1e35bbba', 0, 62),
  (460362, '', 'conversation/sean_trenwell', 's_2ac8d04c', 0, 64),
  (460363, '', 'conversation/sean_trenwell', 's_b45b3794', 319, 63),
  (460364, '', 'conversation/sean_trenwell', 's_fe8dd35a', 0, 77),
  (460365, '', 'conversation/sean_trenwell', 's_b30bd73c', 321, 66),
  (460366, '', 'conversation/sean_trenwell', 's_c8a36ac7', 0, 70),
  (460367, '', 'conversation/sean_trenwell', 's_81a382e3', 322, 67),
  (460368, '', 'conversation/sean_trenwell', 's_fe8dd35a', 0, 76),
  (460369, '', 'conversation/sean_trenwell', 's_fcf4d778', 0, 68),
  (460370, '', 'conversation/sean_trenwell', 's_a907268e', 325, 74),
  (460371, '', 'conversation/keanna_likyna', 's_e547fd1e', 0, 4),
  (460372, '', 'conversation/keanna_likyna', 's_be0e4a12', 0, 6),
  (460373, '', 'conversation/keanna_likyna', 's_d0cb487a', 0, 6),
  (460374, '', 'conversation/keanna_likyna', 's_d6ecfaf4', 0, 7),
  (460375, '', 'conversation/indigo_siyan', 's_540ac7e9', 0, 4),
  (460376, '', 'conversation/indigo_siyan', 's_81fdc59e', 0, 6),
  (460377, '', 'conversation/indigo_siyan', 's_b9b27823', 0, 7),
  (460378, '', 'conversation/tour_aryon', 's_65a4282', 306, 20),
  (460379, '', 'conversation/tour_aryon', 's_23b3506c', 0, 10),
  (460380, '', 'conversation/tour_aryon', 's_3001dad0', 0, 30),
  (460381, '', 'conversation/tour_aryon', 's_5d2e1112', 308, 40),
  (460382, '', 'conversation/tour_aryon', 's_68d96c4a', 309, 50),
  (460383, '', 'conversation/tour_aryon', 's_3829680a', 0, 30),
  (460384, '', 'conversation/tour_aryon', 's_5d2e1112', 308, 40),
  (460385, '', 'conversation/tour_aryon', 's_68d96c4a', 309, 50),
  (460386, '', 'conversation/tour_aryon', 's_3829680a', 0, 30),
  (460387, '', 'conversation/tour_aryon', 's_540ac7e9', 0, 11),
  (460388, '', 'conversation/tour_aryon', 's_fb124268', 0, 31),
  (460389, '', 'conversation/tour_aryon', 's_a44272b4', 0, 12),
  (460390, '', 'conversation/tour_aryon', 's_47117f94', 306, 20),
  (460391, '', 'conversation/tour_aryon', 's_eea34749', 0, 32),
  (460392, '', 'conversation/tour_aryon', 's_47117f94', 306, 20),
  (460393, '', 'conversation/tour_aryon', 's_eea34749', 0, 32),
  (460394, '', 'conversation/tour_aryon', 's_b51737ff', 307, 23),
  (460395, '', 'conversation/tour_aryon', 's_91852029', 0, 33),
  (460396, '', 'conversation/tour_aryon', 's_b51737ff', 307, 23),
  (460397, '', 'conversation/tour_aryon', 's_91852029', 0, 33),
  (460398, '', 'conversation/victor_questp_slums', 's_8611417a', 0, 4),
  (460399, '', 'conversation/victor_questp_slums', 's_aa91e763', 0, 8),
  (460400, '', 'conversation/victor_questp_slums', 's_540ac7e9', 0, 5),
  (460401, '', 'conversation/victor_questp_slums', 's_d5f19466', 0, 6),
  (460402, '', 'conversation/victor_questp_slums', 's_a9ac4d51', 0, 7),
  (460403, '', 'conversation/victor_questp_slums', 's_67e6df55', 304, 10),
  (460404, '', 'conversation/victor_questp_slums', 's_ee6997ba', 304, 13),
  (460405, '', 'conversation/victor_questp_slums', 's_76cc19da', 0, 15),
  (460406, '', 'conversation/victor_questp_hospital', 's_67a10ef6', 0, 4),
  (460407, '', 'conversation/victor_questp_hospital', 's_58411386', 0, 8),
  (460408, '', 'conversation/victor_questp_hospital', 's_ad2e138', 0, 5),
  (460409, '', 'conversation/victor_questp_hospital', 's_dafadce6', 0, 7),
  (460410, '', 'conversation/victor_questp_hospital', 's_67e6df55', 304, 10),
  (460411, '', 'conversation/victor_questp_hospital', 's_90ec63e0', 304, 13),
  (460412, '', 'conversation/victor_questp_hospital', 's_da9a29e9', 0, 15),
  (460413, '', 'conversation/victor_questn_cantina', 's_51ac4991', 305, 10),
  (460414, '', 'conversation/victor_questn_cantina', 's_19d90991', 0, 8),
  (460415, '', 'conversation/victor_questn_cantina', 's_90ec63e0', 304, 13),
  (460416, '', 'conversation/victor_questn_cantina', 's_62bf3631', 0, 15),
  (460417, '', 'conversation/victor_questn_capitol', 's_496168b6', 304, 10),
  (460418, '', 'conversation/victor_questn_capitol', 's_e50dbfc0', 0, 8),
  (460419, '', 'conversation/victor_questn_capitol', 's_b9b27823', 0, 7),
  (460420, '', 'conversation/victor_questn_capitol', 's_90ec63e0', 304, 13),
  (460421, '', 'conversation/victor_questn_capitol', 's_da9a29e9', 0, 15),
  (460422, '', 'conversation/sean_questp_house', 's_34f710c5', 0, 4),
  (460423, '', 'conversation/sean_questp_house', 's_51c40792', 0, 8),
  (460424, '', 'conversation/sean_questp_house', 's_ab4c4ff8', 0, 5),
  (460425, '', 'conversation/sean_questp_house', 's_67e6df55', 304, 10),
  (460426, '', 'conversation/sean_questp_house', 's_e69937da', 304, 13),
  (460427, '', 'conversation/sean_questp_house', 's_48b343d3', 0, 15),
  (460428, '', 'conversation/sean_questp_market', 's_cb056ffb', 0, 4),
  (460429, '', 'conversation/sean_questp_market', 's_de2e386f', 0, 8),
  (460430, '', 'conversation/sean_questp_market', 's_67e6df55', 0, 5),
  (460431, '', 'conversation/sean_questp_market', 's_a4149441', 304, 10),
  (460432, '', 'conversation/sean_questp_market', 's_fc27931b', 0, 7),
  (460433, '', 'conversation/sean_questp_market', 's_c82e9a2f', 304, 13),
  (460434, '', 'conversation/sean_questp_market', 's_6cd9792d', 0, 15),
  (460435, '', 'conversation/sean_questn_university', 's_36904010', 0, 4),
  (460436, '', 'conversation/sean_questn_university', 's_5ec23736', 304, 10),
  (460437, '', 'conversation/sean_questn_university', 's_b9b27823', 0, 7),
  (460438, '', 'conversation/sean_questn_university', 's_7e78bf8f', 304, 13),
  (460439, '', 'conversation/sean_questn_university', 's_7291fe2e', 0, 15),
  (460440, '', 'conversation/bestine_capitol01', 's_c82e9a2f', 0, 3),
  (460441, '', 'conversation/bestine_capitol01', 's_90ce1297', 0, 4),
  (460442, '', 'conversation/seans_historian', 's_647601e7', 0, 4),
  (460443, '', 'conversation/seans_historian', 's_5ec0adb6', 0, 7),
  (460444, '', 'conversation/seans_historian', 's_e547fd1e', 0, 5),
  (460445, '', 'conversation/seans_historian', 's_67e6df55', 0, 6),
  (460446, '', 'conversation/seans_historian', 's_b30bd73c', 321, 9),
  (460447, '', 'conversation/seans_historian', 's_9c1a8dd7', 0, 10),
  (460448, '', 'conversation/sean_contact', 's_829888a9', 327, 4),
  (460449, '', 'conversation/hutt_informant', 's_f660c800', 0, 3),
  (460450, '', 'conversation/hutt_informant', 's_139f41b9', 0, 4),
  (460451, '', 'conversation/hutt_informant', 's_54b54bd0', 328, 5),
  (460452, '', 'conversation/hutt_informant', 's_4ddc07ed', 0, 6),
  (460453, '', 'conversation/hutt_informant', 's_54b54bd0', 328, 5),
  (460454, '', 'conversation/hutt_informant', 's_4ddc07ed', 0, 6),
  (460455, '', 'conversation/bestine_stone_merchant', 's_98e55c89', 329, 2),
  (460456, '', 'conversation/bestine_stone_merchant', 's_2b5e768f', 0, 4),
  (460457, '', 'conversation/bestine_stone_merchant', 's_eaee4954', 0, 8),
  (460458, '', 'conversation/bestine_stone_merchant', 's_af35650e', 330, 3),
  (460459, '', 'conversation/bestine_stone_merchant', 's_b6f71f8a', 334, 3),
  (460460, '', 'conversation/bestine_stone_merchant', 's_38d8cf30', 335, 5),
  (460461, '', 'conversation/bestine_stone_merchant', 's_211ab5b4', 336, 5),
  (460462, '', 'conversation/bestine_stone_merchant', 's_8c741032', 0, 6),
  (460463, '', 'conversation/bestine_stone_merchant', 's_4242e25b', 0, 8),
  (460464, '', 'conversation/bestine_stone_merchant', 's_af25c425', 330, 3),
  (460465, '', 'conversation/bestine_stone_merchant', 's_b6e7bea1', 334, 3),
  (460466, '', 'conversation/bestine_stone_merchant', 's_1cb401b5', 0, 8);

INSERT IGNORE INTO conversation_option_batches (id, option_id) VALUES
  (314101, 460201),
  (314101, 460202),
  (314101, 460203),
  (314101, 460204),
  (314101, 460205),
  (314101, 460206),
  (314101, 460207),
  (314101, 460208),
  (314102, 460209),
  (314102, 460210),
  (314102, 460211),
  (314102, 460212),
  (314102, 460213),
  (314102, 460214),
  (314102, 460215),
  (314102, 460216),
  (314102, 460217),
  (314102, 460218),
  (314102, 460219),
  (314102, 460220),
  (314103, 460221),
  (314103, 460222),
  (314103, 460223),
  (314103, 460224),
  (314103, 460225),
  (314103, 460226),
  (314103, 460227),
  (314103, 460228),
  (314104, 460229),
  (314104, 460230),
  (314104, 460231),
  (314104, 460232),
  (314104, 460233),
  (314104, 460234),
  (314104, 460235),
  (314104, 460236),
  (314104, 460237),
  (314105, 460238),
  (314105, 460239),
  (314105, 460240),
  (314105, 460241),
  (314105, 460242),
  (314105, 460243),
  (314105, 460244),
  (314105, 460245),
  (314105, 460246),
  (314105, 460247),
  (314106, 460248),
  (314106, 460249),
  (314106, 460250),
  (314106, 460251),
  (314106, 460252),
  (314106, 460253),
  (314107, 460254),
  (314107, 460255),
  (314107, 460256),
  (314107, 460257),
  (314107, 460258),
  (314107, 460259),
  (314108, 460260),
  (314108, 460261),
  (314109, 460262),
  (314110, 460263),
  (314110, 460264),
  (314111, 460265),
  (314111, 460266),
  (314111, 460267),
  (314112, 460268),
  (314113, 460269),
  (314113, 460270),
  (314114, 460271),
  (314114, 460272),
  (314115, 460273),
  (314115, 460274),
  (314116, 460275),
  (314116, 460276),
  (314117, 460277),
  (314117, 460278),
  (314118, 460279),
  (314118, 460280),
  (314118, 460281),
  (314118, 460282),
  (314118, 460283),
  (314118, 460284),
  (314118, 460285),
  (314118, 460286),
  (314118, 460287),
  (314118, 460288),
  (314119, 460289),
  (314119, 460290),
  (314119, 460291),
  (314119, 460292),
  (314119, 460293),
  (314119, 460294),
  (314119, 460295),
  (314119, 460296),
  (314119, 460297),
  (314119, 460298),
  (314119, 460299),
  (314119, 460300),
  (314119, 460301),
  (314120, 460302),
  (314120, 460303),
  (314120, 460304),
  (314120, 460305),
  (314120, 460306),
  (314120, 460307),
  (314120, 460308),
  (314120, 460309),
  (314120, 460310),
  (314121, 460311),
  (314121, 460312),
  (314121, 460313),
  (314121, 460314),
  (314121, 460315),
  (314121, 460316),
  (314121, 460317),
  (314121, 460318),
  (314121, 460319),
  (314121, 460320),
  (314122, 460321),
  (314122, 460322),
  (314122, 460323),
  (314122, 460324),
  (314122, 460325),
  (314122, 460326),
  (314122, 460327),
  (314122, 460328),
  (314122, 460329),
  (314122, 460330),
  (314122, 460331),
  (314123, 460332),
  (314123, 460333),
  (314123, 460334),
  (314123, 460335),
  (314123, 460336),
  (314123, 460337),
  (314123, 460338),
  (314124, 460339),
  (314124, 460340),
  (314124, 460341),
  (314124, 460342),
  (314124, 460343),
  (314124, 460344),
  (314124, 460345),
  (314125, 460346),
  (314125, 460347),
  (314126, 460348),
  (314127, 460349),
  (314127, 460350),
  (314128, 460351),
  (314129, 460352),
  (314129, 460353),
  (314130, 460354),
  (314130, 460355),
  (314131, 460356),
  (314131, 460357),
  (314132, 460358),
  (314132, 460359),
  (314133, 460360),
  (314134, 460361),
  (314134, 460362),
  (314135, 460363),
  (314135, 460364),
  (314136, 460365),
  (314136, 460366),
  (314137, 460367),
  (314137, 460368),
  (314138, 460369),
  (314139, 460370),
  (314140, 460371),
  (314140, 460372),
  (314141, 460373),
  (314142, 460374),
  (314143, 460375),
  (314144, 460376),
  (314145, 460377),
  (314146, 460378),
  (314146, 460379),
  (314146, 460380),
  (314147, 460381),
  (314147, 460382),
  (314147, 460383),
  (314148, 460384),
  (314148, 460385),
  (314148, 460386),
  (314149, 460387),
  (314149, 460388),
  (314150, 460389),
  (314150, 460390),
  (314150, 460391),
  (314151, 460392),
  (314151, 460393),
  (314152, 460394),
  (314152, 460395),
  (314153, 460396),
  (314153, 460397),
  (314154, 460398),
  (314154, 460399),
  (314155, 460400),
  (314156, 460401),
  (314156, 460402),
  (314157, 460403),
  (314158, 460404),
  (314158, 460405),
  (314159, 460406),
  (314159, 460407),
  (314160, 460408),
  (314160, 460409),
  (314161, 460410),
  (314162, 460411),
  (314162, 460412),
  (314163, 460413),
  (314163, 460414),
  (314164, 460415),
  (314164, 460416),
  (314165, 460417),
  (314165, 460418),
  (314166, 460419),
  (314167, 460420),
  (314167, 460421),
  (314168, 460422),
  (314168, 460423),
  (314169, 460424),
  (314170, 460425),
  (314171, 460426),
  (314171, 460427),
  (314172, 460428),
  (314172, 460429),
  (314173, 460430),
  (314174, 460431),
  (314175, 460432),
  (314176, 460433),
  (314176, 460434),
  (314177, 460435),
  (314178, 460436),
  (314179, 460437),
  (314180, 460438),
  (314180, 460439),
  (314181, 460440),
  (314181, 460441),
  (314182, 460442),
  (314182, 460443),
  (314183, 460444),
  (314184, 460445),
  (314185, 460446),
  (314185, 460447),
  (314186, 460448),
  (314187, 460449),
  (314188, 460450),
  (314188, 460451),
  (314188, 460452),
  (314189, 460453),
  (314189, 460454),
  (314190, 460455),
  (314190, 460456),
  (314190, 460457),
  (314191, 460458),
  (314191, 460459),
  (314192, 460460),
  (314192, 460461),
  (314192, 460462),
  (314193, 460463),
  (314194, 460464),
  (314194, 460465),
  (314194, 460466);

INSERT IGNORE INTO conversation_pages (conversation_id, page, customText, stfFile, stfVariable, option_batch, animation) VALUES
  (3031, 1, '', 'conversation/victor_visalis', 's_57218e96', 0, 0),
  (3031, 2, '', 'conversation/victor_visalis', 's_a19e3981', 314101, 0),
  (3031, 3, '', 'conversation/victor_visalis', 's_aa1a9de6', 314102, 0),
  (3031, 4, '', 'conversation/victor_visalis', 's_26e91e91', 314103, 0),
  (3031, 5, '', 'conversation/victor_visalis', 's_4e29a0ab', 314104, 0),
  (3031, 6, '', 'conversation/victor_visalis', 's_c2b746c2', 314105, 0),
  (3031, 7, '', 'conversation/victor_visalis', 's_82dcbdca', 314106, 0),
  (3031, 8, '', 'conversation/victor_visalis', 's_66e44ee', 314107, 0),
  (3031, 9, '', 'conversation/victor_visalis', 's_ca4e3819', 314108, 0),
  (3031, 10, '', 'conversation/victor_visalis', 's_c34a7f30', 314109, 0),
  (3031, 11, '', 'conversation/victor_visalis', 's_6c1a2811', 314110, 0),
  (3031, 13, '', 'conversation/victor_visalis', 's_486664dd', 314111, 0),
  (3031, 14, '', 'conversation/victor_visalis', 's_dcd4d8d5', 314112, 0),
  (3031, 15, '', 'conversation/victor_visalis', 's_e8aff3cd', 314113, 0),
  (3031, 16, '', 'conversation/victor_visalis', 's_e6a20ca5', 0, 0),
  (3031, 17, '', 'conversation/victor_visalis', 's_73f65b89', 0, 0),
  (3031, 18, '', 'conversation/victor_visalis', 's_70973a58', 314114, 0),
  (3031, 20, '', 'conversation/victor_visalis', 's_572eae57', 0, 0),
  (3031, 21, '', 'conversation/victor_visalis', 's_eafac099', 0, 0),
  (3031, 22, '', 'conversation/victor_visalis', 's_1b6edbfe', 0, 0),
  (3031, 23, '', 'conversation/victor_visalis', 's_a58217e0', 0, 0),
  (3031, 30, '', 'conversation/victor_visalis', 's_7c4e7b68', 314115, 0),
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
  (3031, 60, '', 'conversation/victor_visalis', 's_6775ddea', 314116, 0),
  (3031, 61, '', 'conversation/victor_visalis', 's_113169f8', 314117, 0),
  (3031, 62, '', 'conversation/victor_visalis', 's_72a766a9', 0, 0),
  (3031, 63, '', 'conversation/victor_visalis', 's_3516c87', 0, 0),
  (3031, 64, '', 'conversation/victor_visalis', 's_e955e18', 0, 0),
  (3031, 65, '', 'conversation/victor_visalis', 's_df711673', 0, 0),
  (3031, 66, '', 'conversation/victor_visalis', 's_7ce36b97', 0, 0),
  (3031, 67, '', 'conversation/victor_visalis', 's_a58217e0', 0, 0),
  (3031, 68, '', 'conversation/victor_visalis', 's_f594d753', 0, 0),
  (3031, 69, '', 'conversation/victor_visalis', 's_81eb46c0', 0, 0),
  (3031, 70, '', 'conversation/victor_visalis', 's_8d1a9cd2', 0, 0),
  (3031, 71, '', 'conversation/victor_visalis', 's_1c1db559', 0, 0),
  (3031, 72, '', 'conversation/victor_visalis', 's_269510f1', 0, 0),
  (3031, 73, '', 'conversation/victor_visalis', 's_c135d871', 0, 0),
  (3031, 74, '', 'conversation/victor_visalis', 's_ce06af62', 0, 0),
  (3032, 1, '', 'conversation/sean_trenwell', 's_6718926b', 0, 0),
  (3032, 2, '', 'conversation/sean_trenwell', 's_52a14d49', 314118, 0),
  (3032, 3, '', 'conversation/sean_trenwell', 's_52a14d49', 314119, 0),
  (3032, 4, '', 'conversation/sean_trenwell', 's_68788cf5', 314120, 0),
  (3032, 5, '', 'conversation/sean_trenwell', 's_181e49f6', 314121, 0),
  (3032, 6, '', 'conversation/sean_trenwell', 's_47a2ec4d', 314122, 0),
  (3032, 7, '', 'conversation/sean_trenwell', 's_64c62370', 314123, 0),
  (3032, 8, '', 'conversation/sean_trenwell', 's_4c2afce6', 314124, 0),
  (3032, 9, '', 'conversation/sean_trenwell', 's_17a8ddce', 314125, 0),
  (3032, 10, '', 'conversation/sean_trenwell', 's_d15b93e5', 314126, 0),
  (3032, 11, '', 'conversation/sean_trenwell', 's_30eb7833', 314127, 0),
  (3032, 12, '', 'conversation/sean_trenwell', 's_7f70fe38', 0, 0),
  (3032, 13, '', 'conversation/sean_trenwell', 's_928992d9', 314128, 0),
  (3032, 14, '', 'conversation/sean_trenwell', 's_df1ac18d', 0, 0),
  (3032, 15, '', 'conversation/sean_trenwell', 's_c6d1b21', 314129, 0),
  (3032, 16, '', 'conversation/sean_trenwell', 's_2bc6a2f8', 0, 0),
  (3032, 17, '', 'conversation/sean_trenwell', 's_7fa991c4', 0, 0),
  (3032, 18, '', 'conversation/sean_trenwell', 's_91135631', 314130, 0),
  (3032, 19, '', 'conversation/sean_trenwell', 's_67295aa1', 314131, 0),
  (3032, 20, '', 'conversation/sean_trenwell', 's_51c418fd', 0, 0),
  (3032, 21, '', 'conversation/sean_trenwell', 's_9adf6cf2', 0, 0),
  (3032, 22, '', 'conversation/sean_trenwell', 's_51c418fd', 0, 0),
  (3032, 23, '', 'conversation/sean_trenwell', 's_8784f1db', 0, 0),
  (3032, 30, '', 'conversation/sean_trenwell', 's_a0d033e3', 314132, 0),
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
  (3032, 60, '', 'conversation/sean_trenwell', 's_dab387e8', 314133, 0),
  (3032, 61, '', 'conversation/sean_trenwell', 's_d485fca4', 314134, 0),
  (3032, 62, '', 'conversation/sean_trenwell', 's_a5cd533e', 314135, 0),
  (3032, 63, '', 'conversation/sean_trenwell', 's_78b31931', 0, 0),
  (3032, 64, '', 'conversation/sean_trenwell', 's_61503fc8', 0, 0),
  (3032, 65, '', 'conversation/sean_trenwell', 's_2e38174d', 314136, 0),
  (3032, 66, '', 'conversation/sean_trenwell', 's_9d0c2f9e', 314137, 0),
  (3032, 67, '', 'conversation/sean_trenwell', 's_8dc34668', 314138, 0),
  (3032, 68, '', 'conversation/sean_trenwell', 's_5caf6cfd', 0, 0),
  (3032, 69, '', 'conversation/sean_trenwell', 's_ca646df4', 0, 0),
  (3032, 70, '', 'conversation/sean_trenwell', 's_2d1057e6', 0, 0),
  (3032, 71, '', 'conversation/sean_trenwell', 's_d349c913', 0, 0),
  (3032, 72, '', 'conversation/sean_trenwell', 's_5ae436c2', 0, 0),
  (3032, 73, '', 'conversation/sean_trenwell', 's_7fc36aab', 314139, 0),
  (3032, 74, '', 'conversation/sean_trenwell', 's_bc42a527', 0, 0),
  (3032, 75, '', 'conversation/sean_trenwell', 's_2e05a27f', 0, 0),
  (3032, 76, '', 'conversation/sean_trenwell', 's_82b273a8', 0, 0),
  (3032, 77, '', 'conversation/sean_trenwell', 's_dc13d9c7', 0, 0),
  (3032, 78, '', 'conversation/sean_trenwell', 's_b893398e', 0, 0),
  (3032, 79, '', 'conversation/sean_trenwell', 's_64f4dd40', 0, 0),
  (3032, 80, '', 'conversation/sean_trenwell', 's_2810bcdc', 0, 0),
  (3033, 1, '', 'conversation/keanna_likyna', 's_36d62208', 0, 0),
  (3033, 2, '', 'conversation/keanna_likyna', 's_b1103974', 0, 0),
  (3033, 3, '', 'conversation/keanna_likyna', 's_398a575d', 314140, 0),
  (3033, 4, '', 'conversation/keanna_likyna', 's_c14a1c83', 314141, 0),
  (3033, 5, '', 'conversation/keanna_likyna', 's_8080f094', 314142, 0),
  (3033, 6, '', 'conversation/keanna_likyna', 's_a80d9308', 0, 0),
  (3033, 7, '', 'conversation/keanna_likyna', 's_b4ecef81', 0, 0),
  (3034, 1, '', 'conversation/indigo_siyan', 's_88b121e8', 0, 0),
  (3034, 2, '', 'conversation/indigo_siyan', 's_f10cc45e', 0, 0),
  (3034, 3, '', 'conversation/indigo_siyan', 's_bdba42ab', 314143, 0),
  (3034, 4, '', 'conversation/indigo_siyan', 's_7fe92f9e', 314144, 0),
  (3034, 5, '', 'conversation/indigo_siyan', 's_e095f053', 314145, 0),
  (3034, 6, '', 'conversation/indigo_siyan', 's_abf4a6a9', 0, 0),
  (3034, 7, '', 'conversation/indigo_siyan', 's_83beea8a', 0, 0),
  (3035, 1, '', 'conversation/tour_aryon', 's_b1c70765', 314146, 0),
  (3035, 2, '', 'conversation/tour_aryon', 's_2230b5b1', 0, 0),
  (3035, 3, '', 'conversation/tour_aryon', 's_3b657772', 314147, 0),
  (3035, 4, '', 'conversation/tour_aryon', 's_57d5a9c4', 314148, 0),
  (3035, 10, '', 'conversation/tour_aryon', 's_16d541d2', 314149, 0),
  (3035, 11, '', 'conversation/tour_aryon', 's_3c509be9', 314150, 0),
  (3035, 12, '', 'conversation/tour_aryon', 's_6ff89ddc', 314151, 0),
  (3035, 20, '', 'conversation/tour_aryon', 's_bf3641cd', 314152, 0),
  (3035, 21, '', 'conversation/tour_aryon', 's_f3d3efe5', 314153, 0),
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
  (3036, 3, '', 'conversation/victor_questp_slums', 's_f25283c7', 314154, 0),
  (3036, 4, '', 'conversation/victor_questp_slums', 's_222d159b', 314155, 0),
  (3036, 5, '', 'conversation/victor_questp_slums', 's_41e66644', 314156, 0),
  (3036, 6, '', 'conversation/victor_questp_slums', 's_41330c9c', 314157, 0),
  (3036, 7, '', 'conversation/victor_questp_slums', 's_76f08368', 0, 0),
  (3036, 8, '', 'conversation/victor_questp_slums', 's_5a5e0913', 0, 0),
  (3036, 10, '', 'conversation/victor_questp_slums', 's_22977a6d', 0, 0),
  (3036, 11, '', 'conversation/victor_questp_slums', 's_4f9d0087', 0, 0),
  (3036, 12, '', 'conversation/victor_questp_slums', 's_b6d2944c', 314158, 0),
  (3036, 13, '', 'conversation/victor_questp_slums', 's_b8dac377', 0, 0),
  (3036, 14, '', 'conversation/victor_questp_slums', 's_585b9214', 0, 0),
  (3036, 15, '', 'conversation/victor_questp_slums', 's_6ec1e03e', 0, 0),
  (3036, 16, '', 'conversation/victor_questp_slums', 's_4117e563', 0, 0),
  (3037, 1, '', 'conversation/victor_questp_hospital', 's_23306eeb', 0, 0),
  (3037, 2, '', 'conversation/victor_questp_hospital', 's_4c7aa64d', 0, 0),
  (3037, 3, '', 'conversation/victor_questp_hospital', 's_f2a042d2', 314159, 0),
  (3037, 4, '', 'conversation/victor_questp_hospital', 's_23ac5f59', 314160, 0),
  (3037, 5, '', 'conversation/victor_questp_hospital', 's_e0a4222c', 314161, 0),
  (3037, 7, '', 'conversation/victor_questp_hospital', 's_705d8e7c', 0, 0),
  (3037, 8, '', 'conversation/victor_questp_hospital', 's_2dc62c40', 0, 0),
  (3037, 10, '', 'conversation/victor_questp_hospital', 's_34c66631', 0, 0),
  (3037, 11, '', 'conversation/victor_questp_hospital', 's_b06dcd05', 0, 0),
  (3037, 12, '', 'conversation/victor_questp_hospital', 's_e4d6a9f4', 314162, 0),
  (3037, 13, '', 'conversation/victor_questp_hospital', 's_90c73952', 0, 0),
  (3037, 14, '', 'conversation/victor_questp_hospital', 's_46462c3d', 0, 0),
  (3037, 15, '', 'conversation/victor_questp_hospital', 's_abdf450b', 0, 0),
  (3037, 16, '', 'conversation/victor_questp_hospital', 's_7651d151', 0, 0),
  (3038, 1, '', 'conversation/victor_questn_cantina', 's_6307f85c', 0, 0),
  (3038, 2, '', 'conversation/victor_questn_cantina', 's_3665cc86', 0, 0),
  (3038, 3, '', 'conversation/victor_questn_cantina', 's_dcb68f7c', 314163, 0),
  (3038, 8, '', 'conversation/victor_questn_cantina', 's_ff29a83c', 0, 0),
  (3038, 10, '', 'conversation/victor_questn_cantina', 's_ac84b134', 0, 0),
  (3038, 11, '', 'conversation/victor_questn_cantina', 's_8a0cf969', 0, 0),
  (3038, 12, '', 'conversation/victor_questn_cantina', 's_89278f85', 314164, 0),
  (3038, 13, '', 'conversation/victor_questn_cantina', 's_ac84b134', 0, 0),
  (3038, 14, '', 'conversation/victor_questn_cantina', 's_f7347f40', 0, 0),
  (3038, 15, '', 'conversation/victor_questn_cantina', 's_36fef8c1', 0, 0),
  (3038, 16, '', 'conversation/victor_questn_cantina', 's_c70282a3', 0, 0),
  (3039, 1, '', 'conversation/victor_questn_capitol', 's_c1bf1629', 0, 0),
  (3039, 2, '', 'conversation/victor_questn_capitol', 's_7dcdb445', 0, 0),
  (3039, 3, '', 'conversation/victor_questn_capitol', 's_4d313a', 314165, 0),
  (3039, 7, '', 'conversation/victor_questn_capitol', 's_11cdd7b1', 0, 0),
  (3039, 8, '', 'conversation/victor_questn_capitol', 's_d638d2ec', 0, 0),
  (3039, 10, '', 'conversation/victor_questn_capitol', 's_ce8d51fb', 314166, 0),
  (3039, 11, '', 'conversation/victor_questn_capitol', 's_d2df4599', 0, 0),
  (3039, 12, '', 'conversation/victor_questn_capitol', 's_f62e5a7d', 314167, 0),
  (3039, 13, '', 'conversation/victor_questn_capitol', 's_6ddb06b2', 0, 0),
  (3039, 14, '', 'conversation/victor_questn_capitol', 's_99ef56dc', 0, 0),
  (3039, 15, '', 'conversation/victor_questn_capitol', 's_42deb08e', 0, 0),
  (3039, 16, '', 'conversation/victor_questn_capitol', 's_f688af52', 0, 0),
  (3040, 1, '', 'conversation/sean_questp_house', 's_2267c63c', 0, 0),
  (3040, 2, '', 'conversation/sean_questp_house', 's_d066eb10', 0, 0),
  (3040, 3, '', 'conversation/sean_questp_house', 's_f6effab8', 314168, 0),
  (3040, 4, '', 'conversation/sean_questp_house', 's_8a9c6889', 314169, 0),
  (3040, 5, '', 'conversation/sean_questp_house', 's_43e36f6f', 314170, 0),
  (3040, 8, '', 'conversation/sean_questp_house', 's_d5702a3b', 0, 0),
  (3040, 10, '', 'conversation/sean_questp_house', 's_47e61b76', 0, 0),
  (3040, 11, '', 'conversation/sean_questp_house', 's_198905a5', 0, 0),
  (3040, 12, '', 'conversation/sean_questp_house', 's_20b8d563', 314171, 0),
  (3040, 13, '', 'conversation/sean_questp_house', 's_9e4a0794', 0, 0),
  (3040, 14, '', 'conversation/sean_questp_house', 's_bd542a54', 0, 0),
  (3040, 15, '', 'conversation/sean_questp_house', 's_d6d23166', 0, 0),
  (3040, 16, '', 'conversation/sean_questp_house', 's_41f6594d', 0, 0),
  (3041, 1, '', 'conversation/sean_questp_market', 's_f319b246', 0, 0),
  (3041, 2, '', 'conversation/sean_questp_market', 's_7ffa475', 0, 0),
  (3041, 3, '', 'conversation/sean_questp_market', 's_faf0f6d6', 314172, 0),
  (3041, 4, '', 'conversation/sean_questp_market', 's_e61c91fe', 314173, 0),
  (3041, 5, '', 'conversation/sean_questp_market', 's_9e71b2ab', 314174, 0),
  (3041, 7, '', 'conversation/sean_questp_market', 's_60613aaf', 0, 0),
  (3041, 8, '', 'conversation/sean_questp_market', 's_ce0e0612', 0, 0),
  (3041, 10, '', 'conversation/sean_questp_market', 's_b4164d7b', 314175, 0),
  (3041, 11, '', 'conversation/sean_questp_market', 's_a1a4c8c9', 0, 0),
  (3041, 12, '', 'conversation/sean_questp_market', 's_40977666', 314176, 0),
  (3041, 13, '', 'conversation/sean_questp_market', 's_14d1042b', 0, 0),
  (3041, 14, '', 'conversation/sean_questp_market', 's_1b885620', 0, 0),
  (3041, 15, '', 'conversation/sean_questp_market', 's_c1035c83', 0, 0),
  (3041, 16, '', 'conversation/sean_questp_market', 's_c8e9e99a', 0, 0),
  (3042, 1, '', 'conversation/sean_questn_university', 's_9c880546', 0, 0),
  (3042, 2, '', 'conversation/sean_questn_university', 's_3c4a2f4', 0, 0),
  (3042, 3, '', 'conversation/sean_questn_university', 's_5788afea', 314177, 0),
  (3042, 4, '', 'conversation/sean_questn_university', 's_7c259594', 314178, 0),
  (3042, 7, '', 'conversation/sean_questn_university', 's_e656ba0c', 0, 0),
  (3042, 10, '', 'conversation/sean_questn_university', 's_799ad811', 314179, 0),
  (3042, 11, '', 'conversation/sean_questn_university', 's_dac635d2', 0, 0),
  (3042, 12, '', 'conversation/sean_questn_university', 's_656e8f97', 314180, 0),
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
  (3054, 1, '', 'conversation/bestine_capitol01', 's_f9dda042', 314181, 0),
  (3054, 2, '', 'conversation/bestine_capitol01', 's_da5842cb', 0, 0),
  (3054, 3, '', 'conversation/bestine_capitol01', 's_8819f19f', 0, 0),
  (3054, 4, '', 'conversation/bestine_capitol01', 's_edaf838a', 0, 0),
  (3055, 1, '', 'conversation/bestine_capitol02', 's_bdbf995f', 0, 0),
  (3055, 2, '', 'conversation/bestine_capitol02', 's_d18211cb', 0, 0),
  (3056, 1, '', 'conversation/bestine_capitol03', 's_a65103f5', 0, 0),
  (3056, 2, '', 'conversation/bestine_capitol03', 's_4fc77052', 0, 0),
  (3057, 1, '', 'conversation/bestine_capitol04', 's_754d87ee', 0, 0),
  (3057, 2, '', 'conversation/bestine_capitol04', 's_2fcca84c', 0, 0),
  (3058, 1, '', 'conversation/seans_historian', 's_3d3d4bab', 0, 0),
  (3058, 2, '', 'conversation/seans_historian', 's_79636e28', 0, 0),
  (3058, 3, '', 'conversation/seans_historian', 's_65275fb4', 314182, 0),
  (3058, 4, '', 'conversation/seans_historian', 's_1f6355d4', 314183, 0),
  (3058, 5, '', 'conversation/seans_historian', 's_4d42d7da', 314184, 0),
  (3058, 6, '', 'conversation/seans_historian', 's_2fceb7e3', 0, 0),
  (3058, 7, '', 'conversation/seans_historian', 's_fcdb7174', 0, 0),
  (3058, 8, '', 'conversation/seans_historian', 's_8d32acbf', 314185, 0),
  (3058, 9, '', 'conversation/seans_historian', 's_27540308', 0, 0),
  (3058, 10, '', 'conversation/seans_historian', 's_ed53cd9c', 0, 0),
  (3059, 1, '', 'conversation/sean_contact', 's_f1baf7f', 0, 0),
  (3059, 2, '', 'conversation/sean_contact', 's_c17cd032', 0, 0),
  (3059, 3, '', 'conversation/sean_contact', 's_1e325cde', 314186, 0),
  (3059, 4, '', 'conversation/sean_contact', 's_3e134731', 0, 0),
  (3060, 1, '', 'conversation/hutt_informant', 's_7b45b993', 0, 0),
  (3060, 2, '', 'conversation/hutt_informant', 's_fb7697b2', 314187, 0),
  (3060, 3, '', 'conversation/hutt_informant', 's_dfffcfb', 314188, 0),
  (3060, 4, '', 'conversation/hutt_informant', 's_70142360', 314189, 0),
  (3060, 5, '', 'conversation/hutt_informant', 's_53f349b7', 0, 0),
  (3060, 6, '', 'conversation/hutt_informant', 's_eed9dce1', 0, 0),
  (3061, 1, '', 'conversation/bestine_stone_merchant', 's_8762f9f', 314190, 0),
  (3061, 2, '', 'conversation/bestine_stone_merchant', 's_e21cea57', 314191, 0),
  (3061, 3, '', 'conversation/bestine_stone_merchant', 's_cc49587f', 314192, 0),
  (3061, 4, '', 'conversation/bestine_stone_merchant', 's_9e6e06eb', 314193, 0),
  (3061, 5, '', 'conversation/bestine_stone_merchant', 's_bb2c2468', 0, 0),
  (3061, 6, '', 'conversation/bestine_stone_merchant', 's_d7a9bace', 0, 0),
  (3061, 7, '', 'conversation/bestine_stone_merchant', 's_f56c7c9f', 314194, 0),
  (3061, 8, '', 'conversation/bestine_stone_merchant', 's_b04b4ef5', 0, 0);

-- who is there
INSERT IGNORE INTO non_persistent_npcs (id, family, species_id, loot_group_id, type, stf_variable_id, stf_file_id, level, faction, posture, moodID, state, scale) VALUES
  (25651, 8, 1, 1, 'object/mobile/shared_tusken_raider.iff', 'tusken_executioner', 'mob/creature_names', 263, 1, 0, 0, 0, 1),
  (25652, 8, 1, 1, 'object/mobile/shared_tusken_raider.iff', 'tusken_witch_doctor', 'mob/creature_names', 202, 1, 0, 0, 0, 1),
  (25653, 8, 1, 1, 'object/mobile/shared_tusken_raider.iff', 'tusken_observer', 'mob/creature_names', 227, 1, 0, 0, 0, 1),
  (25654, 8, 1, 1, 'object/mobile/shared_dressed_seans_historian.iff', 'human_base_female', 'npc_name', 1, 1, 0, 0, 0, 1),
  (25655, 8, 1, 1, 'object/mobile/shared_dressed_commoner_tatooine_bith_male_03.iff', 'merchant', 'mob/creature_names', 1, 1, 0, 0, 0, 1);

INSERT IGNORE INTO non_persistent_npc_attributes (npc_id, attribute_id, value, `order`)
  SELECT v.id, a.id, v.value, 0 FROM (
    SELECT 25651 AS id, 'creature_health' AS name, '290500' AS value
    UNION ALL SELECT 25651, 'creature_action', '290500'
    UNION ALL SELECT 25651, 'creature_mind', '290500'
    UNION ALL SELECT 25651, 'creature_constitution', '290500'
    UNION ALL SELECT 25651, 'creature_focus', '290500'
    UNION ALL SELECT 25651, 'creature_quickness', '290500'
    UNION ALL SELECT 25651, 'creature_stamina', '290500'
    UNION ALL SELECT 25651, 'creature_strength', '290500'
    UNION ALL SELECT 25651, 'creature_willpower', '290500'
    UNION ALL SELECT 25651, 'creature_ham_min', '261000'
    UNION ALL SELECT 25651, 'creature_ham_max', '320000'
    UNION ALL SELECT 25651, 'creature_is_roaming', '0'
    UNION ALL SELECT 25651, 'creature_is_aggressive', '1'
    UNION ALL SELECT 25651, 'creature_damage_min', '1645'
    UNION ALL SELECT 25651, 'creature_damage_max', '3000'
    UNION ALL SELECT 25651, 'creature_tohit', '90'
    UNION ALL SELECT 25651, 'creature_xp', '25167'
    UNION ALL SELECT 25651, 'creature_social_group', 'Tusken Raider'
    UNION ALL SELECT 25651, 'creature_group_assist', '1'
    UNION ALL SELECT 25651, 'Pack', '1'
    UNION ALL SELECT 25651, 'killer', '1'
    UNION ALL SELECT 25651, 'creature_attack_range', '16'
    UNION ALL SELECT 25651, 'creature_weapon', 'object/weapon/ranged/rifle/shared_rifle_tusken.iff'
    UNION ALL SELECT 25651, 'creature_damage_max_range', '64'
    UNION ALL SELECT 25651, 'creature_humanoid', '1'
    UNION ALL SELECT 25651, 'armor_rating', 'Heavy'
    UNION ALL SELECT 25651, 'cat_armor_special_protection.armor_eff_elemental_acid', '45'
    UNION ALL SELECT 25651, 'cat_armor_special_protection.armor_eff_blast', '35'
    UNION ALL SELECT 25651, 'cat_armor_special_protection.armor_eff_elemental_cold', '20'
    UNION ALL SELECT 25651, 'cat_armor_special_protection.armor_eff_elemental_electrical', '30'
    UNION ALL SELECT 25651, 'cat_armor_special_protection.armor_eff_energy', '80'
    UNION ALL SELECT 25651, 'cat_armor_special_protection.armor_eff_elemental_heat', '100'
    UNION ALL SELECT 25651, 'cat_armor_special_protection.armor_eff_kinetic', '85'
    UNION ALL SELECT 25651, 'cat_armor_vulnerability.armor_eff_restraint', '-'
    UNION ALL SELECT 25651, 'cat_armor_special_protection.armor_eff_stun', '80'
    UNION ALL SELECT 25651, 'spec_atk_1', 'Stun Attack'
    UNION ALL SELECT 25651, 'spec_atk_2', 'Knockdown Attack'
    UNION ALL SELECT 25652, 'creature_health', '177500'
    UNION ALL SELECT 25652, 'creature_action', '177500'
    UNION ALL SELECT 25652, 'creature_mind', '177500'
    UNION ALL SELECT 25652, 'creature_constitution', '177500'
    UNION ALL SELECT 25652, 'creature_focus', '177500'
    UNION ALL SELECT 25652, 'creature_quickness', '177500'
    UNION ALL SELECT 25652, 'creature_stamina', '177500'
    UNION ALL SELECT 25652, 'creature_strength', '177500'
    UNION ALL SELECT 25652, 'creature_willpower', '177500'
    UNION ALL SELECT 25652, 'creature_ham_min', '160000'
    UNION ALL SELECT 25652, 'creature_ham_max', '195000'
    UNION ALL SELECT 25652, 'creature_is_roaming', '0'
    UNION ALL SELECT 25652, 'creature_is_aggressive', '1'
    UNION ALL SELECT 25652, 'creature_damage_min', '1145'
    UNION ALL SELECT 25652, 'creature_damage_max', '2000'
    UNION ALL SELECT 25652, 'creature_tohit', '85'
    UNION ALL SELECT 25652, 'creature_xp', '19201'
    UNION ALL SELECT 25652, 'creature_social_group', 'Tusken Raider'
    UNION ALL SELECT 25652, 'creature_group_assist', '1'
    UNION ALL SELECT 25652, 'Pack', '1'
    UNION ALL SELECT 25652, 'killer', '1'
    UNION ALL SELECT 25652, 'creature_attack_range', '16'
    UNION ALL SELECT 25652, 'creature_weapon', 'object/weapon/ranged/rifle/shared_rifle_tusken.iff'
    UNION ALL SELECT 25652, 'creature_damage_max_range', '64'
    UNION ALL SELECT 25652, 'creature_humanoid', '1'
    UNION ALL SELECT 25652, 'armor_rating', 'Heavy'
    UNION ALL SELECT 25652, 'cat_armor_special_protection.armor_eff_elemental_acid', '45'
    UNION ALL SELECT 25652, 'cat_armor_special_protection.armor_eff_blast', '35'
    UNION ALL SELECT 25652, 'cat_armor_special_protection.armor_eff_elemental_cold', '10'
    UNION ALL SELECT 25652, 'cat_armor_special_protection.armor_eff_elemental_electrical', '30'
    UNION ALL SELECT 25652, 'cat_armor_special_protection.armor_eff_energy', '85'
    UNION ALL SELECT 25652, 'cat_armor_special_protection.armor_eff_elemental_heat', '100'
    UNION ALL SELECT 25652, 'cat_armor_special_protection.armor_eff_kinetic', '85'
    UNION ALL SELECT 25652, 'cat_armor_vulnerability.armor_eff_restraint', '-'
    UNION ALL SELECT 25652, 'cat_armor_special_protection.armor_eff_stun', '80'
    UNION ALL SELECT 25652, 'spec_atk_1', 'Stun Attack'
    UNION ALL SELECT 25652, 'spec_atk_2', 'Strong Poison'
    UNION ALL SELECT 25653, 'creature_health', '231000'
    UNION ALL SELECT 25653, 'creature_action', '231000'
    UNION ALL SELECT 25653, 'creature_mind', '231000'
    UNION ALL SELECT 25653, 'creature_constitution', '231000'
    UNION ALL SELECT 25653, 'creature_focus', '231000'
    UNION ALL SELECT 25653, 'creature_quickness', '231000'
    UNION ALL SELECT 25653, 'creature_stamina', '231000'
    UNION ALL SELECT 25653, 'creature_strength', '231000'
    UNION ALL SELECT 25653, 'creature_willpower', '231000'
    UNION ALL SELECT 25653, 'creature_ham_min', '208000'
    UNION ALL SELECT 25653, 'creature_ham_max', '254000'
    UNION ALL SELECT 25653, 'creature_is_roaming', '0'
    UNION ALL SELECT 25653, 'creature_is_aggressive', '1'
    UNION ALL SELECT 25653, 'creature_damage_min', '1270'
    UNION ALL SELECT 25653, 'creature_damage_max', '2250'
    UNION ALL SELECT 25653, 'creature_tohit', '85'
    UNION ALL SELECT 25653, 'creature_xp', '21630'
    UNION ALL SELECT 25653, 'creature_social_group', 'Tusken Raider'
    UNION ALL SELECT 25653, 'creature_group_assist', '1'
    UNION ALL SELECT 25653, 'Pack', '1'
    UNION ALL SELECT 25653, 'killer', '1'
    UNION ALL SELECT 25653, 'creature_attack_range', '16'
    UNION ALL SELECT 25653, 'creature_weapon', 'object/weapon/ranged/rifle/shared_rifle_tusken.iff'
    UNION ALL SELECT 25653, 'creature_damage_max_range', '64'
    UNION ALL SELECT 25653, 'creature_humanoid', '1'
    UNION ALL SELECT 25653, 'armor_rating', 'Heavy'
    UNION ALL SELECT 25653, 'cat_armor_special_protection.armor_eff_elemental_acid', '45'
    UNION ALL SELECT 25653, 'cat_armor_special_protection.armor_eff_blast', '35'
    UNION ALL SELECT 25653, 'cat_armor_effectiveness.armor_eff_elemental_cold', '10'
    UNION ALL SELECT 25653, 'cat_armor_special_protection.armor_eff_elemental_electrical', '30'
    UNION ALL SELECT 25653, 'cat_armor_special_protection.armor_eff_energy', '85'
    UNION ALL SELECT 25653, 'cat_armor_special_protection.armor_eff_elemental_heat', '100'
    UNION ALL SELECT 25653, 'cat_armor_special_protection.armor_eff_kinetic', '85'
    UNION ALL SELECT 25653, 'cat_armor_vulnerability.armor_eff_restraint', '-'
    UNION ALL SELECT 25653, 'cat_armor_special_protection.armor_eff_stun', '80'
    UNION ALL SELECT 25653, 'spec_atk_1', 'Stun Attack'
    UNION ALL SELECT 25653, 'spec_atk_2', 'Posture Down Attack'
    UNION ALL SELECT 25654, 'creature_health', '3000'
    UNION ALL SELECT 25654, 'creature_action', '3000'
    UNION ALL SELECT 25654, 'creature_mind', '3000'
    UNION ALL SELECT 25654, 'creature_constitution', '3000'
    UNION ALL SELECT 25654, 'creature_focus', '3000'
    UNION ALL SELECT 25654, 'creature_quickness', '3000'
    UNION ALL SELECT 25654, 'creature_stamina', '3000'
    UNION ALL SELECT 25654, 'creature_strength', '3000'
    UNION ALL SELECT 25654, 'creature_willpower', '3000'
    UNION ALL SELECT 25654, 'creature_ham_min', '3000'
    UNION ALL SELECT 25654, 'creature_ham_max', '3000'
    UNION ALL SELECT 25654, 'creature_is_roaming', '0'
    UNION ALL SELECT 25654, 'creature_is_aggressive', '0'
    UNION ALL SELECT 25654, 'base_conversation', '3058'
    UNION ALL SELECT 25655, 'creature_health', '3000'
    UNION ALL SELECT 25655, 'creature_action', '3000'
    UNION ALL SELECT 25655, 'creature_mind', '3000'
    UNION ALL SELECT 25655, 'creature_constitution', '3000'
    UNION ALL SELECT 25655, 'creature_focus', '3000'
    UNION ALL SELECT 25655, 'creature_quickness', '3000'
    UNION ALL SELECT 25655, 'creature_stamina', '3000'
    UNION ALL SELECT 25655, 'creature_strength', '3000'
    UNION ALL SELECT 25655, 'creature_willpower', '3000'
    UNION ALL SELECT 25655, 'creature_ham_min', '3000'
    UNION ALL SELECT 25655, 'creature_ham_max', '3000'
    UNION ALL SELECT 25655, 'creature_is_roaming', '0'
    UNION ALL SELECT 25655, 'creature_is_aggressive', '0'
    UNION ALL SELECT 25655, 'base_conversation', '3061'
  ) v INNER JOIN attributes a ON (a.name = v.name);

-- what the Tuskens' leaders carry; the head is the script's
INSERT IGNORE INTO loot_pool_items (pool, item_type_id, item_family, weight) VALUES
  ('tusken_smooth_stone', 10007, 9, 1),
  ('tusken_carved_stone', 10008, 9, 1),
  ('tusken_black_gaderiffi', 2627, 10, 1);

INSERT IGNORE INTO loot_rules (id, pool, npc_match, chance_first, chance_more, max_items, exceptional, legendary, mods, social_group, level_from, level_to, source) VALUES
  (3871, 'tusken_smooth_stone', 'tusken_witch_doctor', 0.1, 0, 1, NULL, NULL, 0, '', 0, 65535, 'players'' guides of 2005 and 2006: not every time, maybe once in ten'),
  (3872, 'tusken_smooth_stone', 'tusken_executioner', 0.1, 0, 1, NULL, NULL, 0, '', 0, 65535, 'players'' guides of 2005 and 2006: not every time, maybe once in ten'),
  (3873, 'tusken_carved_stone', 'tusken_observer', 0.1, 0, 1, NULL, NULL, 0, '', 0, 65535, 'the same'),
  (3874, 'tusken_carved_stone', 'tusken_executioner', 0.1, 0, 1, NULL, NULL, 0, '', 0, 65535, 'the same'),
  (3875, 'tusken_black_gaderiffi', 'tusken_executioner', 0.1, 0, 1, NULL, NULL, 0, '', 0, 65535, 'the same: on occasion; the chance: our own choice'),
  (3876, 'tusken_black_gaderiffi', 'tusken_witch_doctor', 0.1, 0, 1, NULL, NULL, 0, '', 0, 65535, 'the same: on occasion; the chance: our own choice'),
  (3877, 'tusken_black_gaderiffi', 'tusken_observer', 0.1, 0, 1, NULL, NULL, 0, '', 0, 65535, 'the same: on occasion; the chance: our own choice');

-- the dealers in arms pay for it what they do for a plain one
INSERT IGNORE INTO junk_items (item_type_id, buyer, price, only_looted, name) VALUES
  (2627, 'arms', 90, 1, 'Black Metal Gaderiffi Baton');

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

-- things
INSERT IGNORE INTO item_types (id, object_string, stf_name, stf_file, stf_detail_name, stf_detail_file, bazaar_category, equipSlots, equipRestrictions, complete, b_isSitable, container) VALUES
  (10006, 'object/tangible/loot/quest/shared_tusken_head.iff', 'tusken_head', 'item_n', 'tusken_head', 'item_d', 8205, '0', 0, 'No', 0, 0),
  (10007, 'object/tangible/loot/quest/shared_smooth_stone.iff', 'smooth_stone', 'item_n', 'smooth_stone', 'item_d', 8205, '0', 0, 'No', 0, 0),
  (10008, 'object/tangible/loot/quest/shared_carved_stone.iff', 'carved_stone', 'item_n', 'carved_stone', 'item_d', 8205, '0', 0, 'No', 0, 0),
  (10009, 'object/tangible/loot/quest/shared_sean_history_disk.iff', 'sean_history_disk', 'item_n', 'sean_history_disk', 'item_d', 8205, '0', 0, 'No', 0, 0);

INSERT IGNORE INTO item_family_attribute_defaults (item_type_id, attribute_id, family_id, attribute_value, attribute_value_max, attribute_order, attribute_type)
  SELECT v.id, a.id, 9, v.value, '', IF(a.name = 'volume', 3, 5), 0 FROM (
    SELECT 10006 AS id, 'volume' AS name, '1' AS value
    UNION ALL SELECT 10006, 'original_name', '@item_n:tusken_head'
    UNION ALL SELECT 10007, 'volume', '1'
    UNION ALL SELECT 10007, 'original_name', '@item_n:smooth_stone'
    UNION ALL SELECT 10008, 'volume', '1'
    UNION ALL SELECT 10008, 'original_name', '@item_n:carved_stone'
    UNION ALL SELECT 10009, 'volume', '1'
    UNION ALL SELECT 10009, 'original_name', '@item_n:sean_history_disk'
  ) v INNER JOIN attributes a ON (a.name = v.name);

-- the two paintings
INSERT IGNORE INTO item_types (id, object_string, stf_name, stf_file, stf_detail_name, stf_detail_file, bazaar_category, equipSlots, equipRestrictions, complete, b_isSitable, container) VALUES
  (10005, 'object/tangible/painting/shared_bestine_quest_painting.iff', 'bestine_quest_painting', 'frn_n', 'bestine_quest_painting', 'frn_d', 8203, '0', 0, 'No', 0, 0),
  (10010, 'object/tangible/painting/shared_bestine_history_quest_painting.iff', 'bestine_history_quest_painting', 'frn_n', 'bestine_history_quest_painting', 'frn_d', 8203, '0', 0, 'No', 0, 0);


-- The paintings; the badge and the breastplate in one piece. The plate is no armor: everybody can wear it (players' guide, 2006).
CREATE TEMPORARY TABLE new_defaults (family INT, template CHAR(255), attribute CHAR(255), value CHAR(255), place INT) DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;
INSERT INTO new_defaults VALUES
  (5, 'object/tangible/painting/shared_bestine_quest_painting.iff', 'volume', '1', 3),
  (5, 'object/tangible/painting/shared_bestine_quest_painting.iff', 'original_name', '@frn_n:bestine_quest_painting', 4),
  (5, 'object/tangible/painting/shared_bestine_history_quest_painting.iff', 'volume', '1', 3),
  (5, 'object/tangible/painting/shared_bestine_history_quest_painting.iff', 'original_name', '@frn_n:bestine_history_quest_painting', 4),
  (7, 'object/tangible/wearables/necklace/shared_bestine_quest_badge.iff', 'condition', '100/100', 3),
  (7, 'object/tangible/wearables/armor/marauder/shared_armor_marauder_s02_chest_plate_quest.iff', 'condition', '1000/1000', 3),
  (7, 'object/tangible/wearables/armor/marauder/shared_armor_marauder_s02_chest_plate_quest.iff', 'sockets', '0', 4),
  (7, 'object/tangible/wearables/armor/marauder/shared_armor_marauder_s02_chest_plate_quest.iff', 'cat_armor_encumbrance.armor_health_encumbrance', '0', 5),
  (7, 'object/tangible/wearables/armor/marauder/shared_armor_marauder_s02_chest_plate_quest.iff', 'cat_armor_encumbrance.armor_action_encumbrance', '0', 6),
  (7, 'object/tangible/wearables/armor/marauder/shared_armor_marauder_s02_chest_plate_quest.iff', 'cat_armor_encumbrance.armor_mind_encumbrance', '0', 7);
INSERT INTO item_family_attribute_defaults (family_id, item_type_id, attribute_id, attribute_value, attribute_value_max, attribute_order, attribute_type)
  SELECT n.family, i.id, a.id, n.value, '', n.place, 0 FROM new_defaults n INNER JOIN item_types i ON (i.object_string = n.template) INNER JOIN attributes a ON (a.name = n.attribute)
  ON DUPLICATE KEY UPDATE attribute_value = IF(item_family_attribute_defaults.attribute_value IN ('', '-', '###/###'), VALUES(attribute_value), item_family_attribute_defaults.attribute_value);
DROP TEMPORARY TABLE new_defaults;
-- Three weapons had no values, and no source has any: the sword those of a plain one, the rifle those of a Tusken's ("a direct copy of the Tusken Rifle": the client), the gaderiffi the same.
INSERT INTO item_family_attribute_defaults (family_id, item_type_id, attribute_id, attribute_value, attribute_value_max, attribute_order, attribute_type)
  SELECT o.family_id, 2650, o.attribute_id, o.attribute_value, o.attribute_value_max, o.attribute_order, o.attribute_type
    FROM item_family_attribute_defaults o INNER JOIN item_types i ON (i.id = o.item_type_id AND i.object_string = 'object/weapon/melee/sword/shared_sword_01.iff') WHERE o.family_id = 10
  ON DUPLICATE KEY UPDATE attribute_value = IF(item_family_attribute_defaults.attribute_value IN ('', '-', '###/###'), VALUES(attribute_value), item_family_attribute_defaults.attribute_value);
INSERT INTO item_family_attribute_defaults (family_id, item_type_id, attribute_id, attribute_value, attribute_value_max, attribute_order, attribute_type)
  SELECT o.family_id, 2767, o.attribute_id, o.attribute_value, o.attribute_value_max, o.attribute_order, o.attribute_type
    FROM item_family_attribute_defaults o INNER JOIN item_types i ON (i.id = o.item_type_id AND i.object_string = 'object/weapon/ranged/rifle/shared_rifle_tusken.iff') WHERE o.family_id = 10
  ON DUPLICATE KEY UPDATE attribute_value = IF(item_family_attribute_defaults.attribute_value IN ('', '-', '###/###'), VALUES(attribute_value), item_family_attribute_defaults.attribute_value);
INSERT INTO item_family_attribute_defaults (family_id, item_type_id, attribute_id, attribute_value, attribute_value_max, attribute_order, attribute_type)
  SELECT o.family_id, 2627, o.attribute_id, o.attribute_value, o.attribute_value_max, o.attribute_order, o.attribute_type
    FROM item_family_attribute_defaults o INNER JOIN item_types i ON (i.id = o.item_type_id AND i.object_string = 'object/weapon/melee/baton/shared_baton_gaderiffi.iff') WHERE o.family_id = 10
  ON DUPLICATE KEY UPDATE attribute_value = IF(item_family_attribute_defaults.attribute_value IN ('', '-', '###/###'), VALUES(attribute_value), item_family_attribute_defaults.attribute_value);
-- "Lithitanium Carbine: Energy, Light", and the rifle as well (players' list of all weapons, 2004)
UPDATE item_family_attribute_defaults d INNER JOIN attributes a ON (a.id = d.attribute_id AND a.name = 'cat_wpn_damage.wpn_damage_type')
  SET d.attribute_value = 'Energy' WHERE d.family_id = 10 AND d.item_type_id IN (2748, 2767);

-- the breastplate and the rifle had names that the client hasn't got, or another rifle's
UPDATE item_types SET stf_name = 'armor_marauder_s02_chest_plate' WHERE id = 654 AND stf_name = 'armor_marauder_s02_chest_plate_quest';
UPDATE item_family_attribute_defaults d INNER JOIN attributes a ON (a.id = d.attribute_id AND a.name = 'original_name') SET d.attribute_value = '@weapon_name:rifle_victor_tusken' WHERE d.item_type_id = 2767;

-- as in the capitol: the broken terminal in the wreck
DELETE FROM terminals WHERE id = 3195507 AND parent_id = 0;

-- The terminals and desks of the two offices stood there without doing anything; the script puts up those that do, under the numbers that the client knows.
DELETE FROM items WHERE id IN (5565562, 5565565) AND parent_id IN (926480, 926483);
DELETE FROM terminals WHERE id IN (5565563, 5565564) AND parent_id IN (926480, 926483);

INSERT INTO config_zone_scripts (planet_id, file, priority)
  SELECT 8, 'script/quests/bestine/elections.cs', 0 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM config_zone_scripts WHERE planet_id = 8 AND file = 'script/quests/bestine/elections.cs');

