-- Bounty hunters (docs/BOUNTY_HUNTER.md): what their terminals offer, the informants, where the marks are, and the marks themselves.
-- Written by tools/reference/bounty_sql.py: change that, not this.
--
-- Run it together with the new ZoneServer. An older one shows the informants as townspeople who chat; the rest it doesn't know, and an accepted bounty
-- stays in the datapad and leads nowhere. A new one without these tables says so in its log and offers no bounties. Safe to run twice: numbers that were
-- changed stay as they are, and so do bounties somebody is on.
USE swganh;

CREATE TABLE IF NOT EXISTS bounty_settings (
  name VARCHAR(32) NOT NULL PRIMARY KEY,
  value DOUBLE NOT NULL,
  source VARCHAR(255) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

-- "Wiki" is the swganh wiki. "Reconstructed": nobody knew.
INSERT IGNORE INTO bounty_settings (name, value, source) VALUES
  ('offer_spread', 15, 'percent that offers differ from what the hunter''s strength asks for; reconstructed'),
  ('pay_spread', 10, 'percent that the pay of the same strength differs; reconstructed'),
  ('experience', 2, 'percent of the pay as bounty hunter experience; wiki, Bounty Hunter 4 and 8 (Source); in 2003 it was 1'),
  ('novice_in_town', 50, 'percent of the easy marks that stand in or by a town, the others outside; reconstructed'),
  ('find_10', 420, 'seconds until the first report with droid_find_speed 10; wiki, Droid Speed'),
  ('find_50', 240, 'with 50; the same'),
  ('find_80', 120, 'with 80; the same'),
  ('find_90', 90, 'with 90 (a master); the same'),
  ('find_least', 30, 'never faster, whatever he wears; reconstructed'),
  ('track_40', 120, 'seconds between the reports of a droid that goes on, with droid_track_speed 40; wiki, Droid Tracking Speed'),
  ('track_70', 70, 'with 70; the wiki''s estimate'),
  ('track_80', 22, 'with 80 (a master); the same page'),
  ('track_least', 10, 'never faster; reconstructed'),
  ('time_spread', 10, 'percent that all these times differ; players'' measurements differ by 15 (wiki, Bounty Hunter 21 (Source))'),
  ('tracks_most', 32, 'reports more of one droid at most; wiki, Tracking Droids'),
  ('track_uses_up', 1, '1: a droid that goes on is used up like the other. 0: it isn''t, as it was until 2005, which hunters and testers called a bug'),
  ('quality_helps', 20, 'percent less risk for a droid whose mechanism quality is 100; our own choice'),
  ('lost_after', 30, 'seconds until one that gets lost says so; wiki, Using Arakyd Probe Droids'),
  ('probe_lands_least', 10, 'metres from the hunter; reconstructed'),
  ('probe_lands_most', 64, 'metres; within a diameter of 128 m: wiki, the same page'),
  ('probe_waits', 300, 'seconds it waits for its orders; reconstructed'),
  ('hide_most', 550, 'metres of the circle in which a mark hides, for droids without any effectiveness; wiki, the same page'),
  ('hide_least', 50, 'metres, with an effectiveness of 100; the same'),
  ('hides_within', 500, 'metres from the hunter at which a mark stops for good; the same'),
  ('appears_within', 108, 'metres at which it can be seen; wiki, Droid Precision'),
  ('body_waits', 600, 'seconds a mark stays that its hunter has left alone; reconstructed'),
  ('leaves_least', 300, 'seconds after the first report until it moves; wiki, Bounty Mission Type III'),
  ('leaves_most', 720, 'the same'),
  ('first_jump', 2000, 'metres it is away at once then; the same'),
  ('mark_speed', 182, 'metres a minute; the same, and Bounty Hunter 23 (Source)'),
  ('waits_least', 300, 'seconds in the town before it leaves the planet; that it does is there, too; the time: reconstructed'),
  ('waits_most', 600, 'reconstructed');

-- What is offered, by the boxes of Investigation (5: a master). tier: whose informants help, and which of the client's texts. The strength of the hunter's
-- weapon and pets says where between least and most.
CREATE TABLE IF NOT EXISTS bounty_levels (
  boxes TINYINT UNSIGNED NOT NULL PRIMARY KEY,
  tier TINYINT UNSIGNED NOT NULL,
  off_world TINYINT(1) NOT NULL,
  moves TINYINT(1) NOT NULL,
  level_least SMALLINT NOT NULL,
  level_most SMALLINT NOT NULL,
  pay_least INT NOT NULL,
  pay_most INT NOT NULL,
  source VARCHAR(255) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8;
INSERT IGNORE INTO bounty_levels (boxes, tier, off_world, moves, level_least, level_most, pay_least, pay_most, source) VALUES
  (0, 1, 0, 0, 8, 16, 3000, 8000, '3-4K without a weapon, 8k max payout (wiki, Bounty Hunter 1 and 8 (Source)); levels: reconstructed'),
  (1, 2, 1, 0, 11, 20, 5000, 11000, 'levels 11 to 17 paid 8500 to 9000 (Bounty Hunter 21 (Source)), at most 109 XP at 1% (2 (Source))'),
  (2, 2, 1, 1, 11, 20, 5000, 11000, 'exactly the same as investigations I (21 (Source))'),
  (3, 3, 1, 1, 20, 30, 9000, 17000, '17k max payout, levels 29 and 30 (8 and 21 (Source))'),
  (4, 3, 1, 1, 22, 35, 12000, 23000, '23k max payout (8 (Source)); levels: reconstructed'),
  (5, 3, 1, 1, 22, 35, 12000, 23000, 'as with Investigation IV: reconstructed');

-- Where marks are found (town 0), all on land, 1.3 km or more from the next town, and where they run to (town 1). Lok's and most of Endor's are in the
-- wilderness, as players found out. The zone looks for clear ground near by when somebody comes. Reconstructed.
CREATE TABLE IF NOT EXISTS bounty_places (
  planet_id TINYINT UNSIGNED NOT NULL,
  town TINYINT(1) NOT NULL,
  x FLOAT NOT NULL,
  z FLOAT NOT NULL,
  PRIMARY KEY (planet_id, town, x, z)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;
INSERT IGNORE INTO bounty_places (planet_id, town, x, z) VALUES
  (0, 1, -70, -4711),
  (0, 1, -5001, -2229),
  (0, 1, -5554, -6062),
  (0, 1, 6645, -5918),
  (0, 1, -3156, 2874),
  (0, 1, 3354, 5599),
  (0, 1, -6520, 6042),
  (0, 0, -6369, -3077),
  (0, 0, -5452, 3283),
  (0, 0, -2052, 525),
  (0, 0, -2073, 1656),
  (0, 0, -4231, 4077),
  (0, 0, -1576, -936),
  (0, 0, -4814, 2623),
  (0, 0, 3483, 4196),
  (0, 0, 455, -2148),
  (0, 0, 2067, 3545),
  (0, 0, 3044, -4911),
  (0, 0, 5323, 3559),
  (0, 0, -4630, 3195),
  (0, 0, -3882, -1517),
  (0, 0, -282, 1628),
  (0, 0, 5590, -3341),
  (0, 0, -1271, -3016),
  (0, 0, -311, 222),
  (0, 0, 2003, -4859),
  (0, 0, 244, -3191),
  (0, 0, -2321, -988),
  (0, 0, 5211, -2634),
  (0, 0, 4734, -6059),
  (0, 0, 4322, -6517),
  (0, 0, -6329, -54),
  (0, 0, 1178, -1062),
  (0, 0, -6147, -1368),
  (0, 0, 5323, 5190),
  (0, 0, 3567, -6012),
  (0, 0, -2411, -1693),
  (0, 0, 3026, -6660),
  (0, 0, 5595, 4118),
  (0, 0, 2546, 3896),
  (0, 0, 243, -1103),
  (0, 0, 2531, -6798),
  (0, 0, -3215, 414),
  (1, 1, 1573, -6414),
  (1, 1, -4212, -2350),
  (1, 1, -638, 2506),
  (1, 1, -6789, 5575),
  (1, 0, 3098, -5796),
  (1, 0, 1788, 2866),
  (1, 0, -1326, -4297),
  (1, 0, -1082, -1812),
  (1, 0, -5619, -5672),
  (1, 0, -3055, 3080),
  (1, 0, -2451, -2598),
  (1, 0, -5243, -772),
  (1, 0, -1608, -1346),
  (1, 0, 6063, -6476),
  (1, 0, 614, -3815),
  (1, 0, -2447, 2889),
  (1, 0, 5815, -5100),
  (1, 0, -3746, 1520),
  (1, 0, 1546, -4981),
  (1, 0, -762, -6269),
  (1, 0, 3730, 3553),
  (1, 0, -2366, 1277),
  (1, 0, 1120, 4641),
  (1, 0, -4247, -179),
  (1, 0, -3303, 581),
  (1, 0, -2321, 6318),
  (1, 0, 3840, -4778),
  (1, 0, -1612, 3507),
  (1, 0, -1607, -5032),
  (1, 0, 4269, -5392),
  (1, 0, 2579, -3938),
  (1, 0, -1597, 6076),
  (1, 0, 4847, -3600),
  (1, 0, -2703, 4119),
  (1, 0, 1294, 1730),
  (1, 0, 2645, -4915),
  (1, 0, 1878, -3740),
  (1, 0, -6222, -5473),
  (1, 0, -2849, -4550),
  (1, 0, 1630, -4446),
  (2, 1, 620, 3090),
  (2, 1, -47, -1587),
  (2, 1, -6300, 900),
  (2, 0, -6336, 4523),
  (2, 0, 2968, 1851),
  (2, 0, -5222, 2225),
  (2, 0, -3187, 3852),
  (2, 0, 58, 154),
  (2, 0, 778, 857),
  (2, 0, 3150, 4497),
  (2, 0, 3294, -1501),
  (2, 0, -2301, 457),
  (2, 0, 2271, -3329),
  (2, 0, 1732, -3831),
  (2, 0, 3199, 3073),
  (2, 0, -868, 2623),
  (2, 0, -4494, 1194),
  (2, 0, 4026, 5747),
  (2, 0, -4857, -206),
  (2, 0, 2148, -1058),
  (2, 0, 4895, 3313),
  (2, 0, 1337, 5395),
  (2, 0, 1926, -491),
  (2, 0, -793, 3673),
  (2, 0, 4358, 4452),
  (2, 0, 1171, -3989),
  (2, 0, -3041, -4694),
  (2, 0, -3539, -3391),
  (2, 0, -2995, 1561),
  (2, 0, 2544, 4764),
  (2, 0, -770, 6710),
  (2, 0, -5176, -1164),
  (2, 0, -1510, 1768),
  (2, 0, -3510, 855),
  (2, 0, -2094, -1973),
  (2, 0, -1065, -3866),
  (2, 0, -1702, -2580),
  (2, 0, -4529, 1961),
  (2, 0, -1101, 1112),
  (3, 1, 3201, -3499),
  (3, 1, -951, 1549),
  (3, 1, 1800, -800),
  (3, 1, -4300, 1700),
  (3, 1, 4800, 1200),
  (3, 1, -2600, -3200),
  (3, 1, 500, 5200),
  (3, 0, -958, -1311),
  (3, 0, -4273, 2262),
  (3, 0, 3132, 2573),
  (3, 0, -4107, 4062),
  (3, 0, -223, 4086),
  (3, 0, -3902, 3561),
  (3, 0, 1064, 1291),
  (3, 0, 3885, 201),
  (3, 0, 877, -2803),
  (3, 0, 1387, -4651),
  (3, 0, 2328, 3916),
  (3, 0, -2673, 4295),
  (3, 0, 3445, -1194),
  (3, 0, 4409, -756),
  (3, 0, -1184, -3479),
  (3, 0, 2428, 1408),
  (3, 0, 291, -3110),
  (3, 0, 2481, -5102),
  (3, 0, -2038, -284),
  (3, 0, 1227, 2879),
  (3, 0, -921, 4963),
  (3, 0, 631, -342),
  (3, 0, 1680, 577),
  (3, 0, -865, -2548),
  (3, 0, -2541, 376),
  (3, 0, 1844, 2576),
  (3, 0, -1187, 3570),
  (3, 0, -4252, 3089),
  (3, 0, -502, -975),
  (3, 0, 4526, -1409),
  (3, 0, -1311, 5370),
  (3, 0, -991, 4431),
  (3, 0, -347, -3900),
  (3, 0, 4846, -6175),
  (3, 0, 3164, -21),
  (3, 0, 1977, -4947),
  (4, 1, 400, 1100),
  (4, 1, -3200, -400),
  (4, 1, 2600, -2200),
  (4, 1, -1200, -5600),
  (4, 0, 1675, 6248),
  (4, 0, -1877, 3399),
  (4, 0, 2776, 2627),
  (4, 0, 2480, 3650),
  (4, 0, -1162, 5158),
  (4, 0, -244, 2368),
  (4, 0, -3459, 5828),
  (4, 0, 1327, 3405),
  (4, 0, -2380, 2835),
  (4, 0, 2933, 3354),
  (4, 0, -567, 2909),
  (4, 0, 3335, 4412),
  (4, 0, -419, 1431),
  (4, 0, -2407, 2315),
  (4, 0, 1471, 4593),
  (4, 0, 428, 4087),
  (4, 0, -1877, 5533),
  (4, 0, 3943, 5116),
  (4, 0, 2517, 5107),
  (4, 0, 2891, 2027),
  (4, 0, 928, 6796),
  (4, 0, -3917, 5432),
  (4, 0, -2831, 6358),
  (4, 0, 2400, 4248),
  (4, 0, 2074, 1817),
  (4, 0, 1104, 1087),
  (4, 0, -3381, 3618),
  (4, 0, -2663, 3540),
  (4, 0, 1021, 2616),
  (4, 0, 3748, 3416),
  (4, 0, -2513, 5163),
  (4, 0, -1263, 3881),
  (4, 0, 4846, 5745),
  (4, 0, -350, 4157),
  (4, 0, -1594, 4653),
  (4, 0, -858, 2473),
  (5, 1, -4862, 4163),
  (5, 1, -5856, 4170),
  (5, 1, 5278, 6687),
  (5, 1, 1371, 2744),
  (5, 1, 5330, -1573),
  (5, 1, -5492, -21),
  (5, 1, 4731, -4675),
  (5, 0, 4767, -259),
  (5, 0, -4641, 5473),
  (5, 0, -2637, 2845),
  (5, 0, 5751, -3529),
  (5, 0, 5653, 1413),
  (5, 0, -597, 5109),
  (5, 0, 3039, -5166),
  (5, 0, -2928, 5106),
  (5, 0, 3056, 3027),
  (5, 0, -5307, 2162),
  (5, 0, 4082, 973),
  (5, 0, 3678, -5298),
  (5, 0, -1300, 2800),
  (5, 0, -1308, 4280),
  (5, 0, 3356, 4057),
  (5, 0, 3393, -3399),
  (5, 0, -4016, 6191),
  (5, 0, -3675, 3185),
  (5, 0, 675, -4687),
  (5, 0, -5737, 2451),
  (5, 0, -6701, 498),
  (5, 0, 3706, 5804),
  (5, 0, 3464, 2484),
  (5, 0, -6034, 5419),
  (5, 0, 578, -384),
  (5, 0, 1082, 5416),
  (5, 0, -4906, 6139),
  (5, 0, 4562, 5311),
  (5, 0, -1793, 5009),
  (5, 0, -18, 4718),
  (5, 0, 2117, -5420),
  (5, 0, 5654, 3357),
  (5, 0, -2877, 5864),
  (5, 0, -3045, 3176),
  (5, 0, -1856, 5654),
  (5, 0, -2366, 968),
  (6, 1, -5377, -2186),
  (6, 1, 5340, 5726),
  (6, 1, 3696, -6401),
  (6, 0, 6389, 4891),
  (6, 0, -4846, -5881),
  (6, 0, -6028, -977),
  (6, 0, 94, -6249),
  (6, 0, 5377, -3255),
  (6, 0, -2924, -2271),
  (6, 0, 2325, 6524),
  (6, 0, 4494, 3928),
  (6, 0, -1291, -933),
  (6, 0, 5884, 2807),
  (6, 0, 60, -5579),
  (6, 0, 784, -6569),
  (6, 0, -6557, 283),
  (6, 0, 6281, 1654),
  (6, 0, 6032, 4521),
  (6, 0, 2389, -6505),
  (6, 0, -6184, 883),
  (6, 0, -4115, -1217),
  (6, 0, 1478, -6088),
  (6, 0, -3251, -1842),
  (6, 0, -4748, -3964),
  (6, 0, -4314, -5800),
  (6, 0, 5830, -4908),
  (6, 0, 4956, -2692),
  (6, 0, -5675, -402),
  (6, 0, 3014, -2558),
  (6, 0, -4286, 64),
  (6, 0, -713, -5555),
  (6, 0, 1019, 6662),
  (6, 0, 6685, 2181),
  (6, 0, 853, -5615),
  (6, 0, 4607, 1827),
  (6, 0, -6411, -5299),
  (6, 0, 5731, -6678),
  (6, 0, -3498, -5925),
  (6, 0, 2149, -6065),
  (7, 1, 4453, 5351),
  (7, 1, 268, -2950),
  (7, 1, -2226, 2323),
  (7, 0, 1917, -2310),
  (7, 0, -1366, -2850),
  (7, 0, 2201, 164),
  (7, 0, 2583, 5332),
  (7, 0, 48, -4477),
  (7, 0, -3466, -2909),
  (7, 0, -733, -1362),
  (7, 0, -3853, 4386),
  (7, 0, -2650, -58),
  (7, 0, -18, -1522),
  (7, 0, 3154, -483),
  (7, 0, -4311, 4022),
  (7, 0, -5196, 1339),
  (7, 0, -1049, -4676),
  (7, 0, -4802, 3547),
  (7, 0, -1264, 16),
  (7, 0, 2601, -2073),
  (7, 0, 1252, -1466),
  (7, 0, 3442, -1192),
  (7, 0, -3515, -923),
  (7, 0, -509, -351),
  (7, 0, 3809, -735),
  (7, 0, -177, 5814),
  (7, 0, -1609, -5977),
  (7, 0, -2454, 642),
  (7, 0, 1496, -5055),
  (7, 0, -456, 2129),
  (7, 0, -4123, 3381),
  (7, 0, 2340, -4931),
  (7, 0, -680, 2977),
  (7, 0, 1102, -116),
  (7, 0, 1109, 3293),
  (7, 0, 150, 3397),
  (7, 0, -2264, -1034),
  (7, 0, -4671, -786),
  (7, 0, 2787, -2760),
  (8, 1, 3598, -4776),
  (8, 1, -1359, -3600),
  (8, 1, -2835, 2111),
  (8, 1, 43, -5341),
  (8, 1, 1267, 3068),
  (8, 1, -5200, -6500),
  (8, 1, 3800, 2350),
  (8, 0, -3939, -5747),
  (8, 0, 5728, 1850),
  (8, 0, 4271, 280),
  (8, 0, -1004, 5594),
  (8, 0, 6682, -3682),
  (8, 0, -3142, -6010),
  (8, 0, 1710, -5097),
  (8, 0, 255, 1269),
  (8, 0, -2655, -2383),
  (8, 0, 5154, 4368),
  (8, 0, -3284, -2815),
  (8, 0, 193, 5053),
  (8, 0, 3196, 3630),
  (8, 0, -1410, -6191),
  (8, 0, -3829, -3215),
  (8, 0, -2267, -6399),
  (8, 0, 2253, 4672),
  (8, 0, -2192, 141),
  (8, 0, -2628, -4707),
  (8, 0, -33, -1881),
  (8, 0, 3344, 439),
  (8, 0, -4284, -2562),
  (8, 0, -1576, -5649),
  (8, 0, 2229, -5277),
  (8, 0, -4596, -4939),
  (8, 0, 5707, 3406),
  (8, 0, 1801, -1344),
  (8, 0, 1420, 1439),
  (8, 0, 2071, -4148),
  (8, 0, 2471, 5929),
  (8, 0, -6643, -6173),
  (8, 0, 788, -739),
  (8, 0, 3444, -3684),
  (8, 0, 2336, 2193),
  (8, 0, -1674, 950),
  (8, 0, -1194, -4698),
  (9, 1, -6925, -5728),
  (9, 1, -263, 4898),
  (9, 1, 4052, -6215),
  (9, 0, 3040, 4312),
  (9, 0, 2318, 4392),
  (9, 0, -917, 2832),
  (9, 0, 3946, -2280),
  (9, 0, 1121, -4594),
  (9, 0, 1600, 3320),
  (9, 0, -4328, 6005),
  (9, 0, 1857, 1952),
  (9, 0, 3112, 1923),
  (9, 0, -896, 3667),
  (9, 0, -377, 2612),
  (9, 0, 2002, 5688),
  (9, 0, -3876, 4362),
  (9, 0, -2372, 1701),
  (9, 0, 3488, 4876),
  (9, 0, 1847, 5184),
  (9, 0, 1370, 4468),
  (9, 0, -306, 3173),
  (9, 0, -2757, 2058),
  (9, 0, -4897, -1816),
  (9, 0, -3788, 3307),
  (9, 0, -4244, -6615),
  (9, 0, -3378, 5331),
  (9, 0, 5730, -6459),
  (9, 0, 5683, -2617),
  (9, 0, 2642, 5606),
  (9, 0, -6747, -1680),
  (9, 0, 3935, 6307),
  (9, 0, -3869, 5647),
  (9, 0, 271, 3259),
  (9, 0, 2281, 1666),
  (9, 0, -4769, -6690),
  (9, 0, 2547, -4323),
  (9, 0, 128, -5591),
  (9, 0, 4132, -3776),
  (9, 0, -6590, -3331);

-- Who a mark can look like. tier 0: any.
CREATE TABLE IF NOT EXISTS bounty_bodies (
  model VARCHAR(255) NOT NULL PRIMARY KEY,
  tier TINYINT UNSIGNED NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8;
INSERT IGNORE INTO bounty_bodies (model, tier) VALUES
  ('object/mobile/shared_dressed_commoner_naboo_human_male_02.iff', 1),
  ('object/mobile/shared_dressed_commoner_naboo_human_female_03.iff', 1),
  ('object/mobile/shared_dressed_commoner_fat_human_male_01.iff', 1),
  ('object/mobile/shared_dressed_commoner_old_zabrak_male_01.iff', 1),
  ('object/mobile/shared_dressed_commoner_naboo_twilek_male_02.iff', 1),
  ('object/mobile/shared_dressed_commoner_naboo_twilek_female_01.iff', 1),
  ('object/mobile/shared_dressed_commoner_tatooine_rodian_male_02.iff', 1),
  ('object/mobile/shared_dressed_commoner_tatooine_rodian_female_01.iff', 1),
  ('object/mobile/shared_dressed_commoner_tatooine_bith_male_02.iff', 1),
  ('object/mobile/shared_dressed_commoner_tatooine_aqualish_male_04.iff', 1),
  ('object/mobile/shared_dressed_commoner_tatooine_sullustan_male_03.iff', 1),
  ('object/mobile/shared_dressed_commoner_naboo_bothan_female_02.iff', 1),
  ('object/mobile/shared_dressed_commoner_naboo_moncal_male_01.iff', 1),
  ('object/mobile/shared_dressed_commoner_tatooine_devaronian_male_02.iff', 1),
  ('object/mobile/shared_dressed_commoner_tatooine_nikto_male_03.iff', 1),
  ('object/mobile/shared_dressed_commoner_tatooine_ishitib_male_01.iff', 1),
  ('object/mobile/shared_dressed_criminal_slicer_human_male_01.iff', 1),
  ('object/mobile/shared_dressed_criminal_slicer_human_female_01.iff', 1),
  ('object/mobile/shared_dressed_hooligan_rodian_male_01.iff', 1),
  ('object/mobile/shared_dressed_noble_human_male_03.iff', 1),
  ('object/mobile/shared_dressed_noble_zabrak_female_01.iff', 1),
  ('object/mobile/shared_dressed_criminal_thug_human_male_01.iff', 2),
  ('object/mobile/shared_dressed_criminal_thug_human_female_02.iff', 2),
  ('object/mobile/shared_dressed_criminal_thug_rodian_male_01.iff', 2),
  ('object/mobile/shared_dressed_criminal_thug_rodian_female_01.iff', 2),
  ('object/mobile/shared_dressed_criminal_thug_zabrak_male_01.iff', 2),
  ('object/mobile/shared_dressed_criminal_thug_zabrak_female_01.iff', 2),
  ('object/mobile/shared_dressed_criminal_thug_trandoshan_male_01.iff', 2),
  ('object/mobile/shared_dressed_criminal_thug_trandoshan_female_01.iff', 2),
  ('object/mobile/shared_dressed_criminal_thug_aqualish_male_01.iff', 2),
  ('object/mobile/shared_dressed_criminal_thug_bothan_male_01.iff', 2),
  ('object/mobile/shared_dressed_criminal_smuggler_human_male_01.iff', 2),
  ('object/mobile/shared_dressed_criminal_smuggler_human_female_01.iff', 2),
  ('object/mobile/shared_dressed_criminal_pirate_human_male_01.iff', 2),
  ('object/mobile/shared_dressed_criminal_pirate_human_female_01.iff', 2),
  ('object/mobile/shared_dressed_criminal_organized_twilek_male_01.iff', 2),
  ('object/mobile/shared_dressed_criminal_organized_twilek_female_01.iff', 2),
  ('object/mobile/shared_dressed_criminal_swooper_zabrak_male_01.iff', 2),
  ('object/mobile/shared_dressed_desperado_bith_male_01.iff', 2),
  ('object/mobile/shared_dressed_crook_zabrak_female_01.iff', 2),
  ('object/mobile/shared_dressed_hoodlum_zabrak_male_01.iff', 2),
  ('object/mobile/shared_dressed_raider_trandoshan_male_01.iff', 2),
  ('object/mobile/shared_dressed_criminal_assassin_human_male_01.iff', 3),
  ('object/mobile/shared_dressed_criminal_assassin_human_female_01.iff', 3),
  ('object/mobile/shared_dressed_bounty_hunter_zabrak_female_01.iff', 3),
  ('object/mobile/shared_dressed_mercenary_strong_hum_m.iff', 3),
  ('object/mobile/shared_dressed_mercenary_strong_hum_f.iff', 3),
  ('object/mobile/shared_dressed_mercenary_strong_rod_m.iff', 3),
  ('object/mobile/shared_dressed_mercenary_strong_tran_m.iff', 3),
  ('object/mobile/shared_dressed_mercenary_elite_hum_m.iff', 3),
  ('object/mobile/shared_dressed_mercenary_elite_hum_f.iff', 3),
  ('object/mobile/shared_dressed_mercenary_elite_nikto_m.iff', 3),
  ('object/mobile/shared_dressed_mercenary_elite_wee_m.iff', 3),
  ('object/mobile/shared_dressed_mercenary_destroyer_hum_m.iff', 3),
  ('object/mobile/shared_dressed_mercenary_destroyer_nikto_m.iff', 3),
  ('object/mobile/shared_dressed_mercenary_commander_zab_m.iff', 3),
  ('object/mobile/shared_dressed_brigade_infiltrator_human_female_01.iff', 3),
  ('object/mobile/shared_dressed_brigade_marine_trandoshan_male_01.iff', 3),
  ('object/mobile/shared_dressed_brigade_officer_rodian_male_01.iff', 3),
  ('object/mobile/shared_dressed_cobral_assassin_twk_male_01.iff', 3),
  ('object/mobile/shared_dressed_cobral_assassin_twk_female_01.iff', 3),
  ('object/mobile/shared_dressed_kobola_assassin_zabrak_male_01.iff', 3),
  ('object/mobile/shared_dressed_kobola_smuggler_trandoshan_male_01.iff', 3);

-- The marks' strength, five of a level for five kinds of weapons, and the two droids. A mark's looks and name are its bounty's.
INSERT IGNORE INTO non_persistent_npcs (id, family, species_id, loot_group_id, type, stf_variable_id, stf_file_id, level, faction, posture, moodID, state, scale) VALUES
  (24001, 8, 1, 1, 'object/mobile/shared_dressed_criminal_thug_human_male_01.iff', 'criminal', 'mob/creature_names', 8, 1, 0, 0, 0, 1),
  (24002, 8, 1, 1, 'object/mobile/shared_dressed_criminal_thug_human_male_01.iff', 'criminal', 'mob/creature_names', 8, 1, 0, 0, 0, 1),
  (24003, 8, 1, 1, 'object/mobile/shared_dressed_criminal_thug_human_male_01.iff', 'criminal', 'mob/creature_names', 8, 1, 0, 0, 0, 1),
  (24004, 8, 1, 1, 'object/mobile/shared_dressed_criminal_thug_human_male_01.iff', 'criminal', 'mob/creature_names', 8, 1, 0, 0, 0, 1),
  (24005, 8, 1, 1, 'object/mobile/shared_dressed_criminal_thug_human_male_01.iff', 'criminal', 'mob/creature_names', 8, 1, 0, 0, 0, 1),
  (24006, 8, 1, 1, 'object/mobile/shared_dressed_criminal_thug_human_male_01.iff', 'criminal', 'mob/creature_names', 10, 1, 0, 0, 0, 1),
  (24007, 8, 1, 1, 'object/mobile/shared_dressed_criminal_thug_human_male_01.iff', 'criminal', 'mob/creature_names', 10, 1, 0, 0, 0, 1),
  (24008, 8, 1, 1, 'object/mobile/shared_dressed_criminal_thug_human_male_01.iff', 'criminal', 'mob/creature_names', 10, 1, 0, 0, 0, 1),
  (24009, 8, 1, 1, 'object/mobile/shared_dressed_criminal_thug_human_male_01.iff', 'criminal', 'mob/creature_names', 10, 1, 0, 0, 0, 1),
  (24010, 8, 1, 1, 'object/mobile/shared_dressed_criminal_thug_human_male_01.iff', 'criminal', 'mob/creature_names', 10, 1, 0, 0, 0, 1),
  (24011, 8, 1, 1, 'object/mobile/shared_dressed_criminal_thug_human_male_01.iff', 'criminal', 'mob/creature_names', 12, 1, 0, 0, 0, 1),
  (24012, 8, 1, 1, 'object/mobile/shared_dressed_criminal_thug_human_male_01.iff', 'criminal', 'mob/creature_names', 12, 1, 0, 0, 0, 1),
  (24013, 8, 1, 1, 'object/mobile/shared_dressed_criminal_thug_human_male_01.iff', 'criminal', 'mob/creature_names', 12, 1, 0, 0, 0, 1),
  (24014, 8, 1, 1, 'object/mobile/shared_dressed_criminal_thug_human_male_01.iff', 'criminal', 'mob/creature_names', 12, 1, 0, 0, 0, 1),
  (24015, 8, 1, 1, 'object/mobile/shared_dressed_criminal_thug_human_male_01.iff', 'criminal', 'mob/creature_names', 12, 1, 0, 0, 0, 1),
  (24016, 8, 1, 1, 'object/mobile/shared_dressed_criminal_thug_human_male_01.iff', 'criminal', 'mob/creature_names', 14, 1, 0, 0, 0, 1),
  (24017, 8, 1, 1, 'object/mobile/shared_dressed_criminal_thug_human_male_01.iff', 'criminal', 'mob/creature_names', 14, 1, 0, 0, 0, 1),
  (24018, 8, 1, 1, 'object/mobile/shared_dressed_criminal_thug_human_male_01.iff', 'criminal', 'mob/creature_names', 14, 1, 0, 0, 0, 1),
  (24019, 8, 1, 1, 'object/mobile/shared_dressed_criminal_thug_human_male_01.iff', 'criminal', 'mob/creature_names', 14, 1, 0, 0, 0, 1),
  (24020, 8, 1, 1, 'object/mobile/shared_dressed_criminal_thug_human_male_01.iff', 'criminal', 'mob/creature_names', 14, 1, 0, 0, 0, 1),
  (24021, 8, 1, 1, 'object/mobile/shared_dressed_criminal_thug_human_male_01.iff', 'criminal', 'mob/creature_names', 16, 1, 0, 0, 0, 1),
  (24022, 8, 1, 1, 'object/mobile/shared_dressed_criminal_thug_human_male_01.iff', 'criminal', 'mob/creature_names', 16, 1, 0, 0, 0, 1),
  (24023, 8, 1, 1, 'object/mobile/shared_dressed_criminal_thug_human_male_01.iff', 'criminal', 'mob/creature_names', 16, 1, 0, 0, 0, 1),
  (24024, 8, 1, 1, 'object/mobile/shared_dressed_criminal_thug_human_male_01.iff', 'criminal', 'mob/creature_names', 16, 1, 0, 0, 0, 1),
  (24025, 8, 1, 1, 'object/mobile/shared_dressed_criminal_thug_human_male_01.iff', 'criminal', 'mob/creature_names', 16, 1, 0, 0, 0, 1),
  (24026, 8, 1, 1, 'object/mobile/shared_dressed_criminal_thug_human_male_01.iff', 'criminal', 'mob/creature_names', 18, 1, 0, 0, 0, 1),
  (24027, 8, 1, 1, 'object/mobile/shared_dressed_criminal_thug_human_male_01.iff', 'criminal', 'mob/creature_names', 18, 1, 0, 0, 0, 1),
  (24028, 8, 1, 1, 'object/mobile/shared_dressed_criminal_thug_human_male_01.iff', 'criminal', 'mob/creature_names', 18, 1, 0, 0, 0, 1),
  (24029, 8, 1, 1, 'object/mobile/shared_dressed_criminal_thug_human_male_01.iff', 'criminal', 'mob/creature_names', 18, 1, 0, 0, 0, 1),
  (24030, 8, 1, 1, 'object/mobile/shared_dressed_criminal_thug_human_male_01.iff', 'criminal', 'mob/creature_names', 18, 1, 0, 0, 0, 1),
  (24031, 8, 1, 1, 'object/mobile/shared_dressed_criminal_thug_human_male_01.iff', 'criminal', 'mob/creature_names', 20, 1, 0, 0, 0, 1),
  (24032, 8, 1, 1, 'object/mobile/shared_dressed_criminal_thug_human_male_01.iff', 'criminal', 'mob/creature_names', 20, 1, 0, 0, 0, 1),
  (24033, 8, 1, 1, 'object/mobile/shared_dressed_criminal_thug_human_male_01.iff', 'criminal', 'mob/creature_names', 20, 1, 0, 0, 0, 1),
  (24034, 8, 1, 1, 'object/mobile/shared_dressed_criminal_thug_human_male_01.iff', 'criminal', 'mob/creature_names', 20, 1, 0, 0, 0, 1),
  (24035, 8, 1, 1, 'object/mobile/shared_dressed_criminal_thug_human_male_01.iff', 'criminal', 'mob/creature_names', 20, 1, 0, 0, 0, 1),
  (24036, 8, 1, 1, 'object/mobile/shared_dressed_criminal_thug_human_male_01.iff', 'criminal', 'mob/creature_names', 22, 1, 0, 0, 0, 1),
  (24037, 8, 1, 1, 'object/mobile/shared_dressed_criminal_thug_human_male_01.iff', 'criminal', 'mob/creature_names', 22, 1, 0, 0, 0, 1),
  (24038, 8, 1, 1, 'object/mobile/shared_dressed_criminal_thug_human_male_01.iff', 'criminal', 'mob/creature_names', 22, 1, 0, 0, 0, 1),
  (24039, 8, 1, 1, 'object/mobile/shared_dressed_criminal_thug_human_male_01.iff', 'criminal', 'mob/creature_names', 22, 1, 0, 0, 0, 1),
  (24040, 8, 1, 1, 'object/mobile/shared_dressed_criminal_thug_human_male_01.iff', 'criminal', 'mob/creature_names', 22, 1, 0, 0, 0, 1),
  (24041, 8, 1, 1, 'object/mobile/shared_dressed_criminal_thug_human_male_01.iff', 'criminal', 'mob/creature_names', 24, 1, 0, 0, 0, 1),
  (24042, 8, 1, 1, 'object/mobile/shared_dressed_criminal_thug_human_male_01.iff', 'criminal', 'mob/creature_names', 24, 1, 0, 0, 0, 1),
  (24043, 8, 1, 1, 'object/mobile/shared_dressed_criminal_thug_human_male_01.iff', 'criminal', 'mob/creature_names', 24, 1, 0, 0, 0, 1),
  (24044, 8, 1, 1, 'object/mobile/shared_dressed_criminal_thug_human_male_01.iff', 'criminal', 'mob/creature_names', 24, 1, 0, 0, 0, 1),
  (24045, 8, 1, 1, 'object/mobile/shared_dressed_criminal_thug_human_male_01.iff', 'criminal', 'mob/creature_names', 24, 1, 0, 0, 0, 1),
  (24046, 8, 1, 1, 'object/mobile/shared_dressed_criminal_thug_human_male_01.iff', 'criminal', 'mob/creature_names', 26, 1, 0, 0, 0, 1),
  (24047, 8, 1, 1, 'object/mobile/shared_dressed_criminal_thug_human_male_01.iff', 'criminal', 'mob/creature_names', 26, 1, 0, 0, 0, 1),
  (24048, 8, 1, 1, 'object/mobile/shared_dressed_criminal_thug_human_male_01.iff', 'criminal', 'mob/creature_names', 26, 1, 0, 0, 0, 1),
  (24049, 8, 1, 1, 'object/mobile/shared_dressed_criminal_thug_human_male_01.iff', 'criminal', 'mob/creature_names', 26, 1, 0, 0, 0, 1),
  (24050, 8, 1, 1, 'object/mobile/shared_dressed_criminal_thug_human_male_01.iff', 'criminal', 'mob/creature_names', 26, 1, 0, 0, 0, 1),
  (24051, 8, 1, 1, 'object/mobile/shared_dressed_criminal_thug_human_male_01.iff', 'criminal', 'mob/creature_names', 28, 1, 0, 0, 0, 1),
  (24052, 8, 1, 1, 'object/mobile/shared_dressed_criminal_thug_human_male_01.iff', 'criminal', 'mob/creature_names', 28, 1, 0, 0, 0, 1),
  (24053, 8, 1, 1, 'object/mobile/shared_dressed_criminal_thug_human_male_01.iff', 'criminal', 'mob/creature_names', 28, 1, 0, 0, 0, 1),
  (24054, 8, 1, 1, 'object/mobile/shared_dressed_criminal_thug_human_male_01.iff', 'criminal', 'mob/creature_names', 28, 1, 0, 0, 0, 1),
  (24055, 8, 1, 1, 'object/mobile/shared_dressed_criminal_thug_human_male_01.iff', 'criminal', 'mob/creature_names', 28, 1, 0, 0, 0, 1),
  (24056, 8, 1, 1, 'object/mobile/shared_dressed_criminal_thug_human_male_01.iff', 'criminal', 'mob/creature_names', 30, 1, 0, 0, 0, 1),
  (24057, 8, 1, 1, 'object/mobile/shared_dressed_criminal_thug_human_male_01.iff', 'criminal', 'mob/creature_names', 30, 1, 0, 0, 0, 1),
  (24058, 8, 1, 1, 'object/mobile/shared_dressed_criminal_thug_human_male_01.iff', 'criminal', 'mob/creature_names', 30, 1, 0, 0, 0, 1),
  (24059, 8, 1, 1, 'object/mobile/shared_dressed_criminal_thug_human_male_01.iff', 'criminal', 'mob/creature_names', 30, 1, 0, 0, 0, 1),
  (24060, 8, 1, 1, 'object/mobile/shared_dressed_criminal_thug_human_male_01.iff', 'criminal', 'mob/creature_names', 30, 1, 0, 0, 0, 1),
  (24061, 8, 1, 1, 'object/mobile/shared_dressed_criminal_thug_human_male_01.iff', 'criminal', 'mob/creature_names', 32, 1, 0, 0, 0, 1),
  (24062, 8, 1, 1, 'object/mobile/shared_dressed_criminal_thug_human_male_01.iff', 'criminal', 'mob/creature_names', 32, 1, 0, 0, 0, 1),
  (24063, 8, 1, 1, 'object/mobile/shared_dressed_criminal_thug_human_male_01.iff', 'criminal', 'mob/creature_names', 32, 1, 0, 0, 0, 1),
  (24064, 8, 1, 1, 'object/mobile/shared_dressed_criminal_thug_human_male_01.iff', 'criminal', 'mob/creature_names', 32, 1, 0, 0, 0, 1),
  (24065, 8, 1, 1, 'object/mobile/shared_dressed_criminal_thug_human_male_01.iff', 'criminal', 'mob/creature_names', 32, 1, 0, 0, 0, 1),
  (24066, 8, 1, 1, 'object/mobile/shared_dressed_criminal_thug_human_male_01.iff', 'criminal', 'mob/creature_names', 35, 1, 0, 0, 0, 1),
  (24067, 8, 1, 1, 'object/mobile/shared_dressed_criminal_thug_human_male_01.iff', 'criminal', 'mob/creature_names', 35, 1, 0, 0, 0, 1),
  (24068, 8, 1, 1, 'object/mobile/shared_dressed_criminal_thug_human_male_01.iff', 'criminal', 'mob/creature_names', 35, 1, 0, 0, 0, 1),
  (24069, 8, 1, 1, 'object/mobile/shared_dressed_criminal_thug_human_male_01.iff', 'criminal', 'mob/creature_names', 35, 1, 0, 0, 0, 1),
  (24070, 8, 1, 1, 'object/mobile/shared_dressed_criminal_thug_human_male_01.iff', 'criminal', 'mob/creature_names', 35, 1, 0, 0, 0, 1),
  (24900, 8, 1, 1, 'object/mobile/shared_probot.iff', 'imperial_probot_base', 'droid_name', 1, 1, 0, 0, 0, 1),
  (24901, 8, 1, 1, 'object/mobile/shared_darth_maul_probe_droid.iff', 'probe_droid', 'droid_name', 1, 1, 0, 0, 0, 1);

INSERT IGNORE INTO non_persistent_npc_attributes (npc_id, attribute_id, value, `order`)
  SELECT v.npc_id, a.id, v.value, 0 FROM (
    SELECT 24001 AS npc_id, 'creature_health' AS name, '455' AS value
    UNION ALL SELECT 24001, 'creature_action', '455'
    UNION ALL SELECT 24001, 'creature_mind', '455'
    UNION ALL SELECT 24001, 'creature_constitution', '455'
    UNION ALL SELECT 24001, 'creature_focus', '455'
    UNION ALL SELECT 24001, 'creature_quickness', '455'
    UNION ALL SELECT 24001, 'creature_stamina', '455'
    UNION ALL SELECT 24001, 'creature_strength', '455'
    UNION ALL SELECT 24001, 'creature_willpower', '455'
    UNION ALL SELECT 24001, 'creature_ham_min', '410'
    UNION ALL SELECT 24001, 'creature_ham_max', '500'
    UNION ALL SELECT 24001, 'creature_damage_min', '70'
    UNION ALL SELECT 24001, 'creature_damage_max', '75'
    UNION ALL SELECT 24001, 'creature_tohit', '27'
    UNION ALL SELECT 24001, 'creature_xp', '220'
    UNION ALL SELECT 24001, 'creature_damage_max_range', '35'
    UNION ALL SELECT 24001, 'creature_weapon', 'object/weapon/ranged/pistol/shared_pistol_dl44.iff'
    UNION ALL SELECT 24001, 'creature_humanoid', '1'
    UNION ALL SELECT 24001, 'creature_is_aggressive', '0'
    UNION ALL SELECT 24001, 'creature_is_roaming', '0'
    UNION ALL SELECT 24001, 'creature_group_assist', '0'
    UNION ALL SELECT 24001, 'creature_respawn_delay', '0'
    UNION ALL SELECT 24001, 'killer', '1'
    UNION ALL SELECT 24001, 'stalking', '0'
    UNION ALL SELECT 24002, 'creature_health', '455'
    UNION ALL SELECT 24002, 'creature_action', '455'
    UNION ALL SELECT 24002, 'creature_mind', '455'
    UNION ALL SELECT 24002, 'creature_constitution', '455'
    UNION ALL SELECT 24002, 'creature_focus', '455'
    UNION ALL SELECT 24002, 'creature_quickness', '455'
    UNION ALL SELECT 24002, 'creature_stamina', '455'
    UNION ALL SELECT 24002, 'creature_strength', '455'
    UNION ALL SELECT 24002, 'creature_willpower', '455'
    UNION ALL SELECT 24002, 'creature_ham_min', '410'
    UNION ALL SELECT 24002, 'creature_ham_max', '500'
    UNION ALL SELECT 24002, 'creature_damage_min', '70'
    UNION ALL SELECT 24002, 'creature_damage_max', '75'
    UNION ALL SELECT 24002, 'creature_tohit', '27'
    UNION ALL SELECT 24002, 'creature_xp', '220'
    UNION ALL SELECT 24002, 'creature_damage_max_range', '35'
    UNION ALL SELECT 24002, 'creature_weapon', 'object/weapon/ranged/pistol/shared_pistol_cdef.iff'
    UNION ALL SELECT 24002, 'creature_humanoid', '1'
    UNION ALL SELECT 24002, 'creature_is_aggressive', '0'
    UNION ALL SELECT 24002, 'creature_is_roaming', '0'
    UNION ALL SELECT 24002, 'creature_group_assist', '0'
    UNION ALL SELECT 24002, 'creature_respawn_delay', '0'
    UNION ALL SELECT 24002, 'killer', '1'
    UNION ALL SELECT 24002, 'stalking', '0'
    UNION ALL SELECT 24003, 'creature_health', '455'
    UNION ALL SELECT 24003, 'creature_action', '455'
    UNION ALL SELECT 24003, 'creature_mind', '455'
    UNION ALL SELECT 24003, 'creature_constitution', '455'
    UNION ALL SELECT 24003, 'creature_focus', '455'
    UNION ALL SELECT 24003, 'creature_quickness', '455'
    UNION ALL SELECT 24003, 'creature_stamina', '455'
    UNION ALL SELECT 24003, 'creature_strength', '455'
    UNION ALL SELECT 24003, 'creature_willpower', '455'
    UNION ALL SELECT 24003, 'creature_ham_min', '410'
    UNION ALL SELECT 24003, 'creature_ham_max', '500'
    UNION ALL SELECT 24003, 'creature_damage_min', '70'
    UNION ALL SELECT 24003, 'creature_damage_max', '75'
    UNION ALL SELECT 24003, 'creature_tohit', '27'
    UNION ALL SELECT 24003, 'creature_xp', '220'
    UNION ALL SELECT 24003, 'creature_damage_max_range', '50'
    UNION ALL SELECT 24003, 'creature_weapon', 'object/weapon/ranged/carbine/shared_carbine_cdef.iff'
    UNION ALL SELECT 24003, 'creature_humanoid', '1'
    UNION ALL SELECT 24003, 'creature_is_aggressive', '0'
    UNION ALL SELECT 24003, 'creature_is_roaming', '0'
    UNION ALL SELECT 24003, 'creature_group_assist', '0'
    UNION ALL SELECT 24003, 'creature_respawn_delay', '0'
    UNION ALL SELECT 24003, 'killer', '1'
    UNION ALL SELECT 24003, 'stalking', '0'
    UNION ALL SELECT 24004, 'creature_health', '455'
    UNION ALL SELECT 24004, 'creature_action', '455'
    UNION ALL SELECT 24004, 'creature_mind', '455'
    UNION ALL SELECT 24004, 'creature_constitution', '455'
    UNION ALL SELECT 24004, 'creature_focus', '455'
    UNION ALL SELECT 24004, 'creature_quickness', '455'
    UNION ALL SELECT 24004, 'creature_stamina', '455'
    UNION ALL SELECT 24004, 'creature_strength', '455'
    UNION ALL SELECT 24004, 'creature_willpower', '455'
    UNION ALL SELECT 24004, 'creature_ham_min', '410'
    UNION ALL SELECT 24004, 'creature_ham_max', '500'
    UNION ALL SELECT 24004, 'creature_damage_min', '70'
    UNION ALL SELECT 24004, 'creature_damage_max', '75'
    UNION ALL SELECT 24004, 'creature_tohit', '27'
    UNION ALL SELECT 24004, 'creature_xp', '220'
    UNION ALL SELECT 24004, 'creature_damage_max_range', '64'
    UNION ALL SELECT 24004, 'creature_weapon', 'object/weapon/ranged/rifle/shared_rifle_cdef.iff'
    UNION ALL SELECT 24004, 'creature_humanoid', '1'
    UNION ALL SELECT 24004, 'creature_is_aggressive', '0'
    UNION ALL SELECT 24004, 'creature_is_roaming', '0'
    UNION ALL SELECT 24004, 'creature_group_assist', '0'
    UNION ALL SELECT 24004, 'creature_respawn_delay', '0'
    UNION ALL SELECT 24004, 'killer', '1'
    UNION ALL SELECT 24004, 'stalking', '0'
    UNION ALL SELECT 24005, 'creature_health', '455'
    UNION ALL SELECT 24005, 'creature_action', '455'
    UNION ALL SELECT 24005, 'creature_mind', '455'
    UNION ALL SELECT 24005, 'creature_constitution', '455'
    UNION ALL SELECT 24005, 'creature_focus', '455'
    UNION ALL SELECT 24005, 'creature_quickness', '455'
    UNION ALL SELECT 24005, 'creature_stamina', '455'
    UNION ALL SELECT 24005, 'creature_strength', '455'
    UNION ALL SELECT 24005, 'creature_willpower', '455'
    UNION ALL SELECT 24005, 'creature_ham_min', '410'
    UNION ALL SELECT 24005, 'creature_ham_max', '500'
    UNION ALL SELECT 24005, 'creature_damage_min', '70'
    UNION ALL SELECT 24005, 'creature_damage_max', '75'
    UNION ALL SELECT 24005, 'creature_tohit', '27'
    UNION ALL SELECT 24005, 'creature_xp', '220'
    UNION ALL SELECT 24005, 'creature_damage_max_range', '5'
    UNION ALL SELECT 24005, 'creature_weapon', 'object/weapon/melee/knife/shared_knife_vibroblade.iff'
    UNION ALL SELECT 24005, 'creature_humanoid', '1'
    UNION ALL SELECT 24005, 'creature_is_aggressive', '0'
    UNION ALL SELECT 24005, 'creature_is_roaming', '0'
    UNION ALL SELECT 24005, 'creature_group_assist', '0'
    UNION ALL SELECT 24005, 'creature_respawn_delay', '0'
    UNION ALL SELECT 24005, 'killer', '1'
    UNION ALL SELECT 24005, 'stalking', '0'
    UNION ALL SELECT 24006, 'creature_health', '777'
    UNION ALL SELECT 24006, 'creature_action', '777'
    UNION ALL SELECT 24006, 'creature_mind', '777'
    UNION ALL SELECT 24006, 'creature_constitution', '777'
    UNION ALL SELECT 24006, 'creature_focus', '777'
    UNION ALL SELECT 24006, 'creature_quickness', '777'
    UNION ALL SELECT 24006, 'creature_stamina', '777'
    UNION ALL SELECT 24006, 'creature_strength', '777'
    UNION ALL SELECT 24006, 'creature_willpower', '777'
    UNION ALL SELECT 24006, 'creature_ham_min', '680'
    UNION ALL SELECT 24006, 'creature_ham_max', '875'
    UNION ALL SELECT 24006, 'creature_damage_min', '90'
    UNION ALL SELECT 24006, 'creature_damage_max', '110'
    UNION ALL SELECT 24006, 'creature_tohit', '30'
    UNION ALL SELECT 24006, 'creature_xp', '413'
    UNION ALL SELECT 24006, 'creature_damage_max_range', '35'
    UNION ALL SELECT 24006, 'creature_weapon', 'object/weapon/ranged/pistol/shared_pistol_dl44.iff'
    UNION ALL SELECT 24006, 'creature_humanoid', '1'
    UNION ALL SELECT 24006, 'creature_is_aggressive', '0'
    UNION ALL SELECT 24006, 'creature_is_roaming', '0'
    UNION ALL SELECT 24006, 'creature_group_assist', '0'
    UNION ALL SELECT 24006, 'creature_respawn_delay', '0'
    UNION ALL SELECT 24006, 'killer', '1'
    UNION ALL SELECT 24006, 'stalking', '0'
    UNION ALL SELECT 24007, 'creature_health', '777'
    UNION ALL SELECT 24007, 'creature_action', '777'
    UNION ALL SELECT 24007, 'creature_mind', '777'
    UNION ALL SELECT 24007, 'creature_constitution', '777'
    UNION ALL SELECT 24007, 'creature_focus', '777'
    UNION ALL SELECT 24007, 'creature_quickness', '777'
    UNION ALL SELECT 24007, 'creature_stamina', '777'
    UNION ALL SELECT 24007, 'creature_strength', '777'
    UNION ALL SELECT 24007, 'creature_willpower', '777'
    UNION ALL SELECT 24007, 'creature_ham_min', '680'
    UNION ALL SELECT 24007, 'creature_ham_max', '875'
    UNION ALL SELECT 24007, 'creature_damage_min', '90'
    UNION ALL SELECT 24007, 'creature_damage_max', '110'
    UNION ALL SELECT 24007, 'creature_tohit', '30'
    UNION ALL SELECT 24007, 'creature_xp', '413'
    UNION ALL SELECT 24007, 'creature_damage_max_range', '35'
    UNION ALL SELECT 24007, 'creature_weapon', 'object/weapon/ranged/pistol/shared_pistol_cdef.iff'
    UNION ALL SELECT 24007, 'creature_humanoid', '1'
    UNION ALL SELECT 24007, 'creature_is_aggressive', '0'
    UNION ALL SELECT 24007, 'creature_is_roaming', '0'
    UNION ALL SELECT 24007, 'creature_group_assist', '0'
    UNION ALL SELECT 24007, 'creature_respawn_delay', '0'
    UNION ALL SELECT 24007, 'killer', '1'
    UNION ALL SELECT 24007, 'stalking', '0'
    UNION ALL SELECT 24008, 'creature_health', '777'
    UNION ALL SELECT 24008, 'creature_action', '777'
    UNION ALL SELECT 24008, 'creature_mind', '777'
    UNION ALL SELECT 24008, 'creature_constitution', '777'
    UNION ALL SELECT 24008, 'creature_focus', '777'
    UNION ALL SELECT 24008, 'creature_quickness', '777'
    UNION ALL SELECT 24008, 'creature_stamina', '777'
    UNION ALL SELECT 24008, 'creature_strength', '777'
    UNION ALL SELECT 24008, 'creature_willpower', '777'
    UNION ALL SELECT 24008, 'creature_ham_min', '680'
    UNION ALL SELECT 24008, 'creature_ham_max', '875'
    UNION ALL SELECT 24008, 'creature_damage_min', '90'
    UNION ALL SELECT 24008, 'creature_damage_max', '110'
    UNION ALL SELECT 24008, 'creature_tohit', '30'
    UNION ALL SELECT 24008, 'creature_xp', '413'
    UNION ALL SELECT 24008, 'creature_damage_max_range', '50'
    UNION ALL SELECT 24008, 'creature_weapon', 'object/weapon/ranged/carbine/shared_carbine_cdef.iff'
    UNION ALL SELECT 24008, 'creature_humanoid', '1'
    UNION ALL SELECT 24008, 'creature_is_aggressive', '0'
    UNION ALL SELECT 24008, 'creature_is_roaming', '0'
    UNION ALL SELECT 24008, 'creature_group_assist', '0'
    UNION ALL SELECT 24008, 'creature_respawn_delay', '0'
    UNION ALL SELECT 24008, 'killer', '1'
    UNION ALL SELECT 24008, 'stalking', '0'
    UNION ALL SELECT 24009, 'creature_health', '777'
    UNION ALL SELECT 24009, 'creature_action', '777'
    UNION ALL SELECT 24009, 'creature_mind', '777'
    UNION ALL SELECT 24009, 'creature_constitution', '777'
    UNION ALL SELECT 24009, 'creature_focus', '777'
    UNION ALL SELECT 24009, 'creature_quickness', '777'
    UNION ALL SELECT 24009, 'creature_stamina', '777'
    UNION ALL SELECT 24009, 'creature_strength', '777'
    UNION ALL SELECT 24009, 'creature_willpower', '777'
    UNION ALL SELECT 24009, 'creature_ham_min', '680'
    UNION ALL SELECT 24009, 'creature_ham_max', '875'
    UNION ALL SELECT 24009, 'creature_damage_min', '90'
    UNION ALL SELECT 24009, 'creature_damage_max', '110'
    UNION ALL SELECT 24009, 'creature_tohit', '30'
    UNION ALL SELECT 24009, 'creature_xp', '413'
    UNION ALL SELECT 24009, 'creature_damage_max_range', '64'
    UNION ALL SELECT 24009, 'creature_weapon', 'object/weapon/ranged/rifle/shared_rifle_cdef.iff'
    UNION ALL SELECT 24009, 'creature_humanoid', '1'
    UNION ALL SELECT 24009, 'creature_is_aggressive', '0'
    UNION ALL SELECT 24009, 'creature_is_roaming', '0'
    UNION ALL SELECT 24009, 'creature_group_assist', '0'
    UNION ALL SELECT 24009, 'creature_respawn_delay', '0'
    UNION ALL SELECT 24009, 'killer', '1'
    UNION ALL SELECT 24009, 'stalking', '0'
    UNION ALL SELECT 24010, 'creature_health', '777'
    UNION ALL SELECT 24010, 'creature_action', '777'
    UNION ALL SELECT 24010, 'creature_mind', '777'
    UNION ALL SELECT 24010, 'creature_constitution', '777'
    UNION ALL SELECT 24010, 'creature_focus', '777'
    UNION ALL SELECT 24010, 'creature_quickness', '777'
    UNION ALL SELECT 24010, 'creature_stamina', '777'
    UNION ALL SELECT 24010, 'creature_strength', '777'
    UNION ALL SELECT 24010, 'creature_willpower', '777'
    UNION ALL SELECT 24010, 'creature_ham_min', '680'
    UNION ALL SELECT 24010, 'creature_ham_max', '875'
    UNION ALL SELECT 24010, 'creature_damage_min', '90'
    UNION ALL SELECT 24010, 'creature_damage_max', '110'
    UNION ALL SELECT 24010, 'creature_tohit', '30'
    UNION ALL SELECT 24010, 'creature_xp', '413'
    UNION ALL SELECT 24010, 'creature_damage_max_range', '5'
    UNION ALL SELECT 24010, 'creature_weapon', 'object/weapon/melee/knife/shared_knife_vibroblade.iff'
    UNION ALL SELECT 24010, 'creature_humanoid', '1'
    UNION ALL SELECT 24010, 'creature_is_aggressive', '0'
    UNION ALL SELECT 24010, 'creature_is_roaming', '0'
    UNION ALL SELECT 24010, 'creature_group_assist', '0'
    UNION ALL SELECT 24010, 'creature_respawn_delay', '0'
    UNION ALL SELECT 24010, 'killer', '1'
    UNION ALL SELECT 24010, 'stalking', '0'
    UNION ALL SELECT 24011, 'creature_health', '1397'
    UNION ALL SELECT 24011, 'creature_action', '1397'
    UNION ALL SELECT 24011, 'creature_mind', '1397'
    UNION ALL SELECT 24011, 'creature_constitution', '1397'
    UNION ALL SELECT 24011, 'creature_focus', '1397'
    UNION ALL SELECT 24011, 'creature_quickness', '1397'
    UNION ALL SELECT 24011, 'creature_stamina', '1397'
    UNION ALL SELECT 24011, 'creature_strength', '1397'
    UNION ALL SELECT 24011, 'creature_willpower', '1397'
    UNION ALL SELECT 24011, 'creature_ham_min', '1245'
    UNION ALL SELECT 24011, 'creature_ham_max', '1550'
    UNION ALL SELECT 24011, 'creature_damage_min', '125'
    UNION ALL SELECT 24011, 'creature_damage_max', '135'
    UNION ALL SELECT 24011, 'creature_tohit', '30'
    UNION ALL SELECT 24011, 'creature_xp', '520'
    UNION ALL SELECT 24011, 'creature_damage_max_range', '35'
    UNION ALL SELECT 24011, 'creature_weapon', 'object/weapon/ranged/pistol/shared_pistol_dl44.iff'
    UNION ALL SELECT 24011, 'creature_humanoid', '1'
    UNION ALL SELECT 24011, 'creature_is_aggressive', '0'
    UNION ALL SELECT 24011, 'creature_is_roaming', '0'
    UNION ALL SELECT 24011, 'creature_group_assist', '0'
    UNION ALL SELECT 24011, 'creature_respawn_delay', '0'
    UNION ALL SELECT 24011, 'killer', '1'
    UNION ALL SELECT 24011, 'stalking', '0'
    UNION ALL SELECT 24012, 'creature_health', '1397'
    UNION ALL SELECT 24012, 'creature_action', '1397'
    UNION ALL SELECT 24012, 'creature_mind', '1397'
    UNION ALL SELECT 24012, 'creature_constitution', '1397'
    UNION ALL SELECT 24012, 'creature_focus', '1397'
    UNION ALL SELECT 24012, 'creature_quickness', '1397'
    UNION ALL SELECT 24012, 'creature_stamina', '1397'
    UNION ALL SELECT 24012, 'creature_strength', '1397'
    UNION ALL SELECT 24012, 'creature_willpower', '1397'
    UNION ALL SELECT 24012, 'creature_ham_min', '1245'
    UNION ALL SELECT 24012, 'creature_ham_max', '1550'
    UNION ALL SELECT 24012, 'creature_damage_min', '125'
    UNION ALL SELECT 24012, 'creature_damage_max', '135'
    UNION ALL SELECT 24012, 'creature_tohit', '30'
    UNION ALL SELECT 24012, 'creature_xp', '520'
    UNION ALL SELECT 24012, 'creature_damage_max_range', '35'
    UNION ALL SELECT 24012, 'creature_weapon', 'object/weapon/ranged/pistol/shared_pistol_cdef.iff'
    UNION ALL SELECT 24012, 'creature_humanoid', '1'
    UNION ALL SELECT 24012, 'creature_is_aggressive', '0'
    UNION ALL SELECT 24012, 'creature_is_roaming', '0'
    UNION ALL SELECT 24012, 'creature_group_assist', '0'
    UNION ALL SELECT 24012, 'creature_respawn_delay', '0'
    UNION ALL SELECT 24012, 'killer', '1'
    UNION ALL SELECT 24012, 'stalking', '0'
    UNION ALL SELECT 24013, 'creature_health', '1397'
    UNION ALL SELECT 24013, 'creature_action', '1397'
    UNION ALL SELECT 24013, 'creature_mind', '1397'
    UNION ALL SELECT 24013, 'creature_constitution', '1397'
    UNION ALL SELECT 24013, 'creature_focus', '1397'
    UNION ALL SELECT 24013, 'creature_quickness', '1397'
    UNION ALL SELECT 24013, 'creature_stamina', '1397'
    UNION ALL SELECT 24013, 'creature_strength', '1397'
    UNION ALL SELECT 24013, 'creature_willpower', '1397'
    UNION ALL SELECT 24013, 'creature_ham_min', '1245'
    UNION ALL SELECT 24013, 'creature_ham_max', '1550'
    UNION ALL SELECT 24013, 'creature_damage_min', '125'
    UNION ALL SELECT 24013, 'creature_damage_max', '135'
    UNION ALL SELECT 24013, 'creature_tohit', '30'
    UNION ALL SELECT 24013, 'creature_xp', '520'
    UNION ALL SELECT 24013, 'creature_damage_max_range', '50'
    UNION ALL SELECT 24013, 'creature_weapon', 'object/weapon/ranged/carbine/shared_carbine_cdef.iff'
    UNION ALL SELECT 24013, 'creature_humanoid', '1'
    UNION ALL SELECT 24013, 'creature_is_aggressive', '0'
    UNION ALL SELECT 24013, 'creature_is_roaming', '0'
    UNION ALL SELECT 24013, 'creature_group_assist', '0'
    UNION ALL SELECT 24013, 'creature_respawn_delay', '0'
    UNION ALL SELECT 24013, 'killer', '1'
    UNION ALL SELECT 24013, 'stalking', '0'
    UNION ALL SELECT 24014, 'creature_health', '1397'
    UNION ALL SELECT 24014, 'creature_action', '1397'
    UNION ALL SELECT 24014, 'creature_mind', '1397'
    UNION ALL SELECT 24014, 'creature_constitution', '1397'
    UNION ALL SELECT 24014, 'creature_focus', '1397'
    UNION ALL SELECT 24014, 'creature_quickness', '1397'
    UNION ALL SELECT 24014, 'creature_stamina', '1397'
    UNION ALL SELECT 24014, 'creature_strength', '1397'
    UNION ALL SELECT 24014, 'creature_willpower', '1397'
    UNION ALL SELECT 24014, 'creature_ham_min', '1245'
    UNION ALL SELECT 24014, 'creature_ham_max', '1550'
    UNION ALL SELECT 24014, 'creature_damage_min', '125'
    UNION ALL SELECT 24014, 'creature_damage_max', '135'
    UNION ALL SELECT 24014, 'creature_tohit', '30'
    UNION ALL SELECT 24014, 'creature_xp', '520'
    UNION ALL SELECT 24014, 'creature_damage_max_range', '64'
    UNION ALL SELECT 24014, 'creature_weapon', 'object/weapon/ranged/rifle/shared_rifle_cdef.iff'
    UNION ALL SELECT 24014, 'creature_humanoid', '1'
    UNION ALL SELECT 24014, 'creature_is_aggressive', '0'
    UNION ALL SELECT 24014, 'creature_is_roaming', '0'
    UNION ALL SELECT 24014, 'creature_group_assist', '0'
    UNION ALL SELECT 24014, 'creature_respawn_delay', '0'
    UNION ALL SELECT 24014, 'killer', '1'
    UNION ALL SELECT 24014, 'stalking', '0'
    UNION ALL SELECT 24015, 'creature_health', '1397'
    UNION ALL SELECT 24015, 'creature_action', '1397'
    UNION ALL SELECT 24015, 'creature_mind', '1397'
    UNION ALL SELECT 24015, 'creature_constitution', '1397'
    UNION ALL SELECT 24015, 'creature_focus', '1397'
    UNION ALL SELECT 24015, 'creature_quickness', '1397'
    UNION ALL SELECT 24015, 'creature_stamina', '1397'
    UNION ALL SELECT 24015, 'creature_strength', '1397'
    UNION ALL SELECT 24015, 'creature_willpower', '1397'
    UNION ALL SELECT 24015, 'creature_ham_min', '1245'
    UNION ALL SELECT 24015, 'creature_ham_max', '1550'
    UNION ALL SELECT 24015, 'creature_damage_min', '125'
    UNION ALL SELECT 24015, 'creature_damage_max', '135'
    UNION ALL SELECT 24015, 'creature_tohit', '30'
    UNION ALL SELECT 24015, 'creature_xp', '520'
    UNION ALL SELECT 24015, 'creature_damage_max_range', '5'
    UNION ALL SELECT 24015, 'creature_weapon', 'object/weapon/melee/knife/shared_knife_vibroblade.iff'
    UNION ALL SELECT 24015, 'creature_humanoid', '1'
    UNION ALL SELECT 24015, 'creature_is_aggressive', '0'
    UNION ALL SELECT 24015, 'creature_is_roaming', '0'
    UNION ALL SELECT 24015, 'creature_group_assist', '0'
    UNION ALL SELECT 24015, 'creature_respawn_delay', '0'
    UNION ALL SELECT 24015, 'killer', '1'
    UNION ALL SELECT 24015, 'stalking', '0'
    UNION ALL SELECT 24016, 'creature_health', '2200'
    UNION ALL SELECT 24016, 'creature_action', '2200'
    UNION ALL SELECT 24016, 'creature_mind', '2200'
    UNION ALL SELECT 24016, 'creature_constitution', '2200'
    UNION ALL SELECT 24016, 'creature_focus', '2200'
    UNION ALL SELECT 24016, 'creature_quickness', '2200'
    UNION ALL SELECT 24016, 'creature_stamina', '2200'
    UNION ALL SELECT 24016, 'creature_strength', '2200'
    UNION ALL SELECT 24016, 'creature_willpower', '2200'
    UNION ALL SELECT 24016, 'creature_ham_min', '2000'
    UNION ALL SELECT 24016, 'creature_ham_max', '2400'
    UNION ALL SELECT 24016, 'creature_damage_min', '150'
    UNION ALL SELECT 24016, 'creature_damage_max', '160'
    UNION ALL SELECT 24016, 'creature_tohit', '30'
    UNION ALL SELECT 24016, 'creature_xp', '714'
    UNION ALL SELECT 24016, 'creature_damage_max_range', '35'
    UNION ALL SELECT 24016, 'creature_weapon', 'object/weapon/ranged/pistol/shared_pistol_dl44.iff'
    UNION ALL SELECT 24016, 'creature_humanoid', '1'
    UNION ALL SELECT 24016, 'creature_is_aggressive', '0'
    UNION ALL SELECT 24016, 'creature_is_roaming', '0'
    UNION ALL SELECT 24016, 'creature_group_assist', '0'
    UNION ALL SELECT 24016, 'creature_respawn_delay', '0'
    UNION ALL SELECT 24016, 'killer', '1'
    UNION ALL SELECT 24016, 'stalking', '0'
    UNION ALL SELECT 24017, 'creature_health', '2200'
    UNION ALL SELECT 24017, 'creature_action', '2200'
    UNION ALL SELECT 24017, 'creature_mind', '2200'
    UNION ALL SELECT 24017, 'creature_constitution', '2200'
    UNION ALL SELECT 24017, 'creature_focus', '2200'
    UNION ALL SELECT 24017, 'creature_quickness', '2200'
    UNION ALL SELECT 24017, 'creature_stamina', '2200'
    UNION ALL SELECT 24017, 'creature_strength', '2200'
    UNION ALL SELECT 24017, 'creature_willpower', '2200'
    UNION ALL SELECT 24017, 'creature_ham_min', '2000'
    UNION ALL SELECT 24017, 'creature_ham_max', '2400'
    UNION ALL SELECT 24017, 'creature_damage_min', '150'
    UNION ALL SELECT 24017, 'creature_damage_max', '160'
    UNION ALL SELECT 24017, 'creature_tohit', '30'
    UNION ALL SELECT 24017, 'creature_xp', '714'
    UNION ALL SELECT 24017, 'creature_damage_max_range', '35'
    UNION ALL SELECT 24017, 'creature_weapon', 'object/weapon/ranged/pistol/shared_pistol_cdef.iff'
    UNION ALL SELECT 24017, 'creature_humanoid', '1'
    UNION ALL SELECT 24017, 'creature_is_aggressive', '0'
    UNION ALL SELECT 24017, 'creature_is_roaming', '0'
    UNION ALL SELECT 24017, 'creature_group_assist', '0'
    UNION ALL SELECT 24017, 'creature_respawn_delay', '0'
    UNION ALL SELECT 24017, 'killer', '1'
    UNION ALL SELECT 24017, 'stalking', '0'
    UNION ALL SELECT 24018, 'creature_health', '2200'
    UNION ALL SELECT 24018, 'creature_action', '2200'
    UNION ALL SELECT 24018, 'creature_mind', '2200'
    UNION ALL SELECT 24018, 'creature_constitution', '2200'
    UNION ALL SELECT 24018, 'creature_focus', '2200'
    UNION ALL SELECT 24018, 'creature_quickness', '2200'
    UNION ALL SELECT 24018, 'creature_stamina', '2200'
    UNION ALL SELECT 24018, 'creature_strength', '2200'
    UNION ALL SELECT 24018, 'creature_willpower', '2200'
    UNION ALL SELECT 24018, 'creature_ham_min', '2000'
    UNION ALL SELECT 24018, 'creature_ham_max', '2400'
    UNION ALL SELECT 24018, 'creature_damage_min', '150'
    UNION ALL SELECT 24018, 'creature_damage_max', '160'
    UNION ALL SELECT 24018, 'creature_tohit', '30'
    UNION ALL SELECT 24018, 'creature_xp', '714'
    UNION ALL SELECT 24018, 'creature_damage_max_range', '50'
    UNION ALL SELECT 24018, 'creature_weapon', 'object/weapon/ranged/carbine/shared_carbine_cdef.iff'
    UNION ALL SELECT 24018, 'creature_humanoid', '1'
    UNION ALL SELECT 24018, 'creature_is_aggressive', '0'
    UNION ALL SELECT 24018, 'creature_is_roaming', '0'
    UNION ALL SELECT 24018, 'creature_group_assist', '0'
    UNION ALL SELECT 24018, 'creature_respawn_delay', '0'
    UNION ALL SELECT 24018, 'killer', '1'
    UNION ALL SELECT 24018, 'stalking', '0'
    UNION ALL SELECT 24019, 'creature_health', '2200'
    UNION ALL SELECT 24019, 'creature_action', '2200'
    UNION ALL SELECT 24019, 'creature_mind', '2200'
    UNION ALL SELECT 24019, 'creature_constitution', '2200'
    UNION ALL SELECT 24019, 'creature_focus', '2200'
    UNION ALL SELECT 24019, 'creature_quickness', '2200'
    UNION ALL SELECT 24019, 'creature_stamina', '2200'
    UNION ALL SELECT 24019, 'creature_strength', '2200'
    UNION ALL SELECT 24019, 'creature_willpower', '2200'
    UNION ALL SELECT 24019, 'creature_ham_min', '2000'
    UNION ALL SELECT 24019, 'creature_ham_max', '2400'
    UNION ALL SELECT 24019, 'creature_damage_min', '150'
    UNION ALL SELECT 24019, 'creature_damage_max', '160'
    UNION ALL SELECT 24019, 'creature_tohit', '30'
    UNION ALL SELECT 24019, 'creature_xp', '714'
    UNION ALL SELECT 24019, 'creature_damage_max_range', '64'
    UNION ALL SELECT 24019, 'creature_weapon', 'object/weapon/ranged/rifle/shared_rifle_cdef.iff'
    UNION ALL SELECT 24019, 'creature_humanoid', '1'
    UNION ALL SELECT 24019, 'creature_is_aggressive', '0'
    UNION ALL SELECT 24019, 'creature_is_roaming', '0'
    UNION ALL SELECT 24019, 'creature_group_assist', '0'
    UNION ALL SELECT 24019, 'creature_respawn_delay', '0'
    UNION ALL SELECT 24019, 'killer', '1'
    UNION ALL SELECT 24019, 'stalking', '0'
    UNION ALL SELECT 24020, 'creature_health', '2200'
    UNION ALL SELECT 24020, 'creature_action', '2200'
    UNION ALL SELECT 24020, 'creature_mind', '2200'
    UNION ALL SELECT 24020, 'creature_constitution', '2200'
    UNION ALL SELECT 24020, 'creature_focus', '2200'
    UNION ALL SELECT 24020, 'creature_quickness', '2200'
    UNION ALL SELECT 24020, 'creature_stamina', '2200'
    UNION ALL SELECT 24020, 'creature_strength', '2200'
    UNION ALL SELECT 24020, 'creature_willpower', '2200'
    UNION ALL SELECT 24020, 'creature_ham_min', '2000'
    UNION ALL SELECT 24020, 'creature_ham_max', '2400'
    UNION ALL SELECT 24020, 'creature_damage_min', '150'
    UNION ALL SELECT 24020, 'creature_damage_max', '160'
    UNION ALL SELECT 24020, 'creature_tohit', '30'
    UNION ALL SELECT 24020, 'creature_xp', '714'
    UNION ALL SELECT 24020, 'creature_damage_max_range', '5'
    UNION ALL SELECT 24020, 'creature_weapon', 'object/weapon/melee/knife/shared_knife_vibroblade.iff'
    UNION ALL SELECT 24020, 'creature_humanoid', '1'
    UNION ALL SELECT 24020, 'creature_is_aggressive', '0'
    UNION ALL SELECT 24020, 'creature_is_roaming', '0'
    UNION ALL SELECT 24020, 'creature_group_assist', '0'
    UNION ALL SELECT 24020, 'creature_respawn_delay', '0'
    UNION ALL SELECT 24020, 'killer', '1'
    UNION ALL SELECT 24020, 'stalking', '0'
    UNION ALL SELECT 24021, 'creature_health', '3200'
    UNION ALL SELECT 24021, 'creature_action', '3200'
    UNION ALL SELECT 24021, 'creature_mind', '3200'
    UNION ALL SELECT 24021, 'creature_constitution', '3200'
    UNION ALL SELECT 24021, 'creature_focus', '3200'
    UNION ALL SELECT 24021, 'creature_quickness', '3200'
    UNION ALL SELECT 24021, 'creature_stamina', '3200'
    UNION ALL SELECT 24021, 'creature_strength', '3200'
    UNION ALL SELECT 24021, 'creature_willpower', '3200'
    UNION ALL SELECT 24021, 'creature_ham_min', '2900'
    UNION ALL SELECT 24021, 'creature_ham_max', '3500'
    UNION ALL SELECT 24021, 'creature_damage_min', '160'
    UNION ALL SELECT 24021, 'creature_damage_max', '170'
    UNION ALL SELECT 24021, 'creature_tohit', '31'
    UNION ALL SELECT 24021, 'creature_xp', '1102'
    UNION ALL SELECT 24021, 'creature_damage_max_range', '35'
    UNION ALL SELECT 24021, 'creature_weapon', 'object/weapon/ranged/pistol/shared_pistol_dl44.iff'
    UNION ALL SELECT 24021, 'creature_humanoid', '1'
    UNION ALL SELECT 24021, 'creature_is_aggressive', '0'
    UNION ALL SELECT 24021, 'creature_is_roaming', '0'
    UNION ALL SELECT 24021, 'creature_group_assist', '0'
    UNION ALL SELECT 24021, 'creature_respawn_delay', '0'
    UNION ALL SELECT 24021, 'killer', '1'
    UNION ALL SELECT 24021, 'stalking', '0'
    UNION ALL SELECT 24022, 'creature_health', '3200'
    UNION ALL SELECT 24022, 'creature_action', '3200'
    UNION ALL SELECT 24022, 'creature_mind', '3200'
    UNION ALL SELECT 24022, 'creature_constitution', '3200'
    UNION ALL SELECT 24022, 'creature_focus', '3200'
    UNION ALL SELECT 24022, 'creature_quickness', '3200'
    UNION ALL SELECT 24022, 'creature_stamina', '3200'
    UNION ALL SELECT 24022, 'creature_strength', '3200'
    UNION ALL SELECT 24022, 'creature_willpower', '3200'
    UNION ALL SELECT 24022, 'creature_ham_min', '2900'
    UNION ALL SELECT 24022, 'creature_ham_max', '3500'
    UNION ALL SELECT 24022, 'creature_damage_min', '160'
    UNION ALL SELECT 24022, 'creature_damage_max', '170'
    UNION ALL SELECT 24022, 'creature_tohit', '31'
    UNION ALL SELECT 24022, 'creature_xp', '1102'
    UNION ALL SELECT 24022, 'creature_damage_max_range', '35'
    UNION ALL SELECT 24022, 'creature_weapon', 'object/weapon/ranged/pistol/shared_pistol_cdef.iff'
    UNION ALL SELECT 24022, 'creature_humanoid', '1'
    UNION ALL SELECT 24022, 'creature_is_aggressive', '0'
    UNION ALL SELECT 24022, 'creature_is_roaming', '0'
    UNION ALL SELECT 24022, 'creature_group_assist', '0'
    UNION ALL SELECT 24022, 'creature_respawn_delay', '0'
    UNION ALL SELECT 24022, 'killer', '1'
    UNION ALL SELECT 24022, 'stalking', '0'
    UNION ALL SELECT 24023, 'creature_health', '3200'
    UNION ALL SELECT 24023, 'creature_action', '3200'
    UNION ALL SELECT 24023, 'creature_mind', '3200'
    UNION ALL SELECT 24023, 'creature_constitution', '3200'
    UNION ALL SELECT 24023, 'creature_focus', '3200'
    UNION ALL SELECT 24023, 'creature_quickness', '3200'
    UNION ALL SELECT 24023, 'creature_stamina', '3200'
    UNION ALL SELECT 24023, 'creature_strength', '3200'
    UNION ALL SELECT 24023, 'creature_willpower', '3200'
    UNION ALL SELECT 24023, 'creature_ham_min', '2900'
    UNION ALL SELECT 24023, 'creature_ham_max', '3500'
    UNION ALL SELECT 24023, 'creature_damage_min', '160'
    UNION ALL SELECT 24023, 'creature_damage_max', '170'
    UNION ALL SELECT 24023, 'creature_tohit', '31'
    UNION ALL SELECT 24023, 'creature_xp', '1102'
    UNION ALL SELECT 24023, 'creature_damage_max_range', '50'
    UNION ALL SELECT 24023, 'creature_weapon', 'object/weapon/ranged/carbine/shared_carbine_cdef.iff'
    UNION ALL SELECT 24023, 'creature_humanoid', '1'
    UNION ALL SELECT 24023, 'creature_is_aggressive', '0'
    UNION ALL SELECT 24023, 'creature_is_roaming', '0'
    UNION ALL SELECT 24023, 'creature_group_assist', '0'
    UNION ALL SELECT 24023, 'creature_respawn_delay', '0'
    UNION ALL SELECT 24023, 'killer', '1'
    UNION ALL SELECT 24023, 'stalking', '0'
    UNION ALL SELECT 24024, 'creature_health', '3200'
    UNION ALL SELECT 24024, 'creature_action', '3200'
    UNION ALL SELECT 24024, 'creature_mind', '3200'
    UNION ALL SELECT 24024, 'creature_constitution', '3200'
    UNION ALL SELECT 24024, 'creature_focus', '3200'
    UNION ALL SELECT 24024, 'creature_quickness', '3200'
    UNION ALL SELECT 24024, 'creature_stamina', '3200'
    UNION ALL SELECT 24024, 'creature_strength', '3200'
    UNION ALL SELECT 24024, 'creature_willpower', '3200'
    UNION ALL SELECT 24024, 'creature_ham_min', '2900'
    UNION ALL SELECT 24024, 'creature_ham_max', '3500'
    UNION ALL SELECT 24024, 'creature_damage_min', '160'
    UNION ALL SELECT 24024, 'creature_damage_max', '170'
    UNION ALL SELECT 24024, 'creature_tohit', '31'
    UNION ALL SELECT 24024, 'creature_xp', '1102'
    UNION ALL SELECT 24024, 'creature_damage_max_range', '64'
    UNION ALL SELECT 24024, 'creature_weapon', 'object/weapon/ranged/rifle/shared_rifle_cdef.iff'
    UNION ALL SELECT 24024, 'creature_humanoid', '1'
    UNION ALL SELECT 24024, 'creature_is_aggressive', '0'
    UNION ALL SELECT 24024, 'creature_is_roaming', '0'
    UNION ALL SELECT 24024, 'creature_group_assist', '0'
    UNION ALL SELECT 24024, 'creature_respawn_delay', '0'
    UNION ALL SELECT 24024, 'killer', '1'
    UNION ALL SELECT 24024, 'stalking', '0'
    UNION ALL SELECT 24025, 'creature_health', '3200'
    UNION ALL SELECT 24025, 'creature_action', '3200'
    UNION ALL SELECT 24025, 'creature_mind', '3200'
    UNION ALL SELECT 24025, 'creature_constitution', '3200'
    UNION ALL SELECT 24025, 'creature_focus', '3200'
    UNION ALL SELECT 24025, 'creature_quickness', '3200'
    UNION ALL SELECT 24025, 'creature_stamina', '3200'
    UNION ALL SELECT 24025, 'creature_strength', '3200'
    UNION ALL SELECT 24025, 'creature_willpower', '3200'
    UNION ALL SELECT 24025, 'creature_ham_min', '2900'
    UNION ALL SELECT 24025, 'creature_ham_max', '3500'
    UNION ALL SELECT 24025, 'creature_damage_min', '160'
    UNION ALL SELECT 24025, 'creature_damage_max', '170'
    UNION ALL SELECT 24025, 'creature_tohit', '31'
    UNION ALL SELECT 24025, 'creature_xp', '1102'
    UNION ALL SELECT 24025, 'creature_damage_max_range', '5'
    UNION ALL SELECT 24025, 'creature_weapon', 'object/weapon/melee/knife/shared_knife_vibroblade.iff'
    UNION ALL SELECT 24025, 'creature_humanoid', '1'
    UNION ALL SELECT 24025, 'creature_is_aggressive', '0'
    UNION ALL SELECT 24025, 'creature_is_roaming', '0'
    UNION ALL SELECT 24025, 'creature_group_assist', '0'
    UNION ALL SELECT 24025, 'creature_respawn_delay', '0'
    UNION ALL SELECT 24025, 'killer', '1'
    UNION ALL SELECT 24025, 'stalking', '0'
    UNION ALL SELECT 24026, 'creature_health', '4000'
    UNION ALL SELECT 24026, 'creature_action', '4000'
    UNION ALL SELECT 24026, 'creature_mind', '4000'
    UNION ALL SELECT 24026, 'creature_constitution', '4000'
    UNION ALL SELECT 24026, 'creature_focus', '4000'
    UNION ALL SELECT 24026, 'creature_quickness', '4000'
    UNION ALL SELECT 24026, 'creature_stamina', '4000'
    UNION ALL SELECT 24026, 'creature_strength', '4000'
    UNION ALL SELECT 24026, 'creature_willpower', '4000'
    UNION ALL SELECT 24026, 'creature_ham_min', '3600'
    UNION ALL SELECT 24026, 'creature_ham_max', '4400'
    UNION ALL SELECT 24026, 'creature_damage_min', '170'
    UNION ALL SELECT 24026, 'creature_damage_max', '180'
    UNION ALL SELECT 24026, 'creature_tohit', '35'
    UNION ALL SELECT 24026, 'creature_xp', '1426'
    UNION ALL SELECT 24026, 'creature_damage_max_range', '35'
    UNION ALL SELECT 24026, 'creature_weapon', 'object/weapon/ranged/pistol/shared_pistol_dl44.iff'
    UNION ALL SELECT 24026, 'creature_humanoid', '1'
    UNION ALL SELECT 24026, 'creature_is_aggressive', '0'
    UNION ALL SELECT 24026, 'creature_is_roaming', '0'
    UNION ALL SELECT 24026, 'creature_group_assist', '0'
    UNION ALL SELECT 24026, 'creature_respawn_delay', '0'
    UNION ALL SELECT 24026, 'killer', '1'
    UNION ALL SELECT 24026, 'stalking', '0'
    UNION ALL SELECT 24027, 'creature_health', '4000'
    UNION ALL SELECT 24027, 'creature_action', '4000'
    UNION ALL SELECT 24027, 'creature_mind', '4000'
    UNION ALL SELECT 24027, 'creature_constitution', '4000'
    UNION ALL SELECT 24027, 'creature_focus', '4000'
    UNION ALL SELECT 24027, 'creature_quickness', '4000'
    UNION ALL SELECT 24027, 'creature_stamina', '4000'
    UNION ALL SELECT 24027, 'creature_strength', '4000'
    UNION ALL SELECT 24027, 'creature_willpower', '4000'
    UNION ALL SELECT 24027, 'creature_ham_min', '3600'
    UNION ALL SELECT 24027, 'creature_ham_max', '4400'
    UNION ALL SELECT 24027, 'creature_damage_min', '170'
    UNION ALL SELECT 24027, 'creature_damage_max', '180'
    UNION ALL SELECT 24027, 'creature_tohit', '35'
    UNION ALL SELECT 24027, 'creature_xp', '1426'
    UNION ALL SELECT 24027, 'creature_damage_max_range', '35'
    UNION ALL SELECT 24027, 'creature_weapon', 'object/weapon/ranged/pistol/shared_pistol_cdef.iff'
    UNION ALL SELECT 24027, 'creature_humanoid', '1'
    UNION ALL SELECT 24027, 'creature_is_aggressive', '0'
    UNION ALL SELECT 24027, 'creature_is_roaming', '0'
    UNION ALL SELECT 24027, 'creature_group_assist', '0'
    UNION ALL SELECT 24027, 'creature_respawn_delay', '0'
    UNION ALL SELECT 24027, 'killer', '1'
    UNION ALL SELECT 24027, 'stalking', '0'
    UNION ALL SELECT 24028, 'creature_health', '4000'
    UNION ALL SELECT 24028, 'creature_action', '4000'
    UNION ALL SELECT 24028, 'creature_mind', '4000'
    UNION ALL SELECT 24028, 'creature_constitution', '4000'
    UNION ALL SELECT 24028, 'creature_focus', '4000'
    UNION ALL SELECT 24028, 'creature_quickness', '4000'
    UNION ALL SELECT 24028, 'creature_stamina', '4000'
    UNION ALL SELECT 24028, 'creature_strength', '4000'
    UNION ALL SELECT 24028, 'creature_willpower', '4000'
    UNION ALL SELECT 24028, 'creature_ham_min', '3600'
    UNION ALL SELECT 24028, 'creature_ham_max', '4400'
    UNION ALL SELECT 24028, 'creature_damage_min', '170'
    UNION ALL SELECT 24028, 'creature_damage_max', '180'
    UNION ALL SELECT 24028, 'creature_tohit', '35'
    UNION ALL SELECT 24028, 'creature_xp', '1426'
    UNION ALL SELECT 24028, 'creature_damage_max_range', '50'
    UNION ALL SELECT 24028, 'creature_weapon', 'object/weapon/ranged/carbine/shared_carbine_cdef.iff'
    UNION ALL SELECT 24028, 'creature_humanoid', '1'
    UNION ALL SELECT 24028, 'creature_is_aggressive', '0'
    UNION ALL SELECT 24028, 'creature_is_roaming', '0'
    UNION ALL SELECT 24028, 'creature_group_assist', '0'
    UNION ALL SELECT 24028, 'creature_respawn_delay', '0'
    UNION ALL SELECT 24028, 'killer', '1'
    UNION ALL SELECT 24028, 'stalking', '0'
    UNION ALL SELECT 24029, 'creature_health', '4000'
    UNION ALL SELECT 24029, 'creature_action', '4000'
    UNION ALL SELECT 24029, 'creature_mind', '4000'
    UNION ALL SELECT 24029, 'creature_constitution', '4000'
    UNION ALL SELECT 24029, 'creature_focus', '4000'
    UNION ALL SELECT 24029, 'creature_quickness', '4000'
    UNION ALL SELECT 24029, 'creature_stamina', '4000'
    UNION ALL SELECT 24029, 'creature_strength', '4000'
    UNION ALL SELECT 24029, 'creature_willpower', '4000'
    UNION ALL SELECT 24029, 'creature_ham_min', '3600'
    UNION ALL SELECT 24029, 'creature_ham_max', '4400'
    UNION ALL SELECT 24029, 'creature_damage_min', '170'
    UNION ALL SELECT 24029, 'creature_damage_max', '180'
    UNION ALL SELECT 24029, 'creature_tohit', '35'
    UNION ALL SELECT 24029, 'creature_xp', '1426'
    UNION ALL SELECT 24029, 'creature_damage_max_range', '64'
    UNION ALL SELECT 24029, 'creature_weapon', 'object/weapon/ranged/rifle/shared_rifle_cdef.iff'
    UNION ALL SELECT 24029, 'creature_humanoid', '1'
    UNION ALL SELECT 24029, 'creature_is_aggressive', '0'
    UNION ALL SELECT 24029, 'creature_is_roaming', '0'
    UNION ALL SELECT 24029, 'creature_group_assist', '0'
    UNION ALL SELECT 24029, 'creature_respawn_delay', '0'
    UNION ALL SELECT 24029, 'killer', '1'
    UNION ALL SELECT 24029, 'stalking', '0'
    UNION ALL SELECT 24030, 'creature_health', '4000'
    UNION ALL SELECT 24030, 'creature_action', '4000'
    UNION ALL SELECT 24030, 'creature_mind', '4000'
    UNION ALL SELECT 24030, 'creature_constitution', '4000'
    UNION ALL SELECT 24030, 'creature_focus', '4000'
    UNION ALL SELECT 24030, 'creature_quickness', '4000'
    UNION ALL SELECT 24030, 'creature_stamina', '4000'
    UNION ALL SELECT 24030, 'creature_strength', '4000'
    UNION ALL SELECT 24030, 'creature_willpower', '4000'
    UNION ALL SELECT 24030, 'creature_ham_min', '3600'
    UNION ALL SELECT 24030, 'creature_ham_max', '4400'
    UNION ALL SELECT 24030, 'creature_damage_min', '170'
    UNION ALL SELECT 24030, 'creature_damage_max', '180'
    UNION ALL SELECT 24030, 'creature_tohit', '35'
    UNION ALL SELECT 24030, 'creature_xp', '1426'
    UNION ALL SELECT 24030, 'creature_damage_max_range', '5'
    UNION ALL SELECT 24030, 'creature_weapon', 'object/weapon/melee/knife/shared_knife_vibroblade.iff'
    UNION ALL SELECT 24030, 'creature_humanoid', '1'
    UNION ALL SELECT 24030, 'creature_is_aggressive', '0'
    UNION ALL SELECT 24030, 'creature_is_roaming', '0'
    UNION ALL SELECT 24030, 'creature_group_assist', '0'
    UNION ALL SELECT 24030, 'creature_respawn_delay', '0'
    UNION ALL SELECT 24030, 'killer', '1'
    UNION ALL SELECT 24030, 'stalking', '0'
    UNION ALL SELECT 24031, 'creature_health', '5000'
    UNION ALL SELECT 24031, 'creature_action', '5000'
    UNION ALL SELECT 24031, 'creature_mind', '5000'
    UNION ALL SELECT 24031, 'creature_constitution', '5000'
    UNION ALL SELECT 24031, 'creature_focus', '5000'
    UNION ALL SELECT 24031, 'creature_quickness', '5000'
    UNION ALL SELECT 24031, 'creature_stamina', '5000'
    UNION ALL SELECT 24031, 'creature_strength', '5000'
    UNION ALL SELECT 24031, 'creature_willpower', '5000'
    UNION ALL SELECT 24031, 'creature_ham_min', '4500'
    UNION ALL SELECT 24031, 'creature_ham_max', '5500'
    UNION ALL SELECT 24031, 'creature_damage_min', '190'
    UNION ALL SELECT 24031, 'creature_damage_max', '200'
    UNION ALL SELECT 24031, 'creature_tohit', '40'
    UNION ALL SELECT 24031, 'creature_xp', '1997'
    UNION ALL SELECT 24031, 'creature_damage_max_range', '35'
    UNION ALL SELECT 24031, 'creature_weapon', 'object/weapon/ranged/pistol/shared_pistol_dl44.iff'
    UNION ALL SELECT 24031, 'creature_humanoid', '1'
    UNION ALL SELECT 24031, 'creature_is_aggressive', '0'
    UNION ALL SELECT 24031, 'creature_is_roaming', '0'
    UNION ALL SELECT 24031, 'creature_group_assist', '0'
    UNION ALL SELECT 24031, 'creature_respawn_delay', '0'
    UNION ALL SELECT 24031, 'killer', '1'
    UNION ALL SELECT 24031, 'stalking', '0'
    UNION ALL SELECT 24032, 'creature_health', '5000'
    UNION ALL SELECT 24032, 'creature_action', '5000'
    UNION ALL SELECT 24032, 'creature_mind', '5000'
    UNION ALL SELECT 24032, 'creature_constitution', '5000'
    UNION ALL SELECT 24032, 'creature_focus', '5000'
    UNION ALL SELECT 24032, 'creature_quickness', '5000'
    UNION ALL SELECT 24032, 'creature_stamina', '5000'
    UNION ALL SELECT 24032, 'creature_strength', '5000'
    UNION ALL SELECT 24032, 'creature_willpower', '5000'
    UNION ALL SELECT 24032, 'creature_ham_min', '4500'
    UNION ALL SELECT 24032, 'creature_ham_max', '5500'
    UNION ALL SELECT 24032, 'creature_damage_min', '190'
    UNION ALL SELECT 24032, 'creature_damage_max', '200'
    UNION ALL SELECT 24032, 'creature_tohit', '40'
    UNION ALL SELECT 24032, 'creature_xp', '1997'
    UNION ALL SELECT 24032, 'creature_damage_max_range', '35'
    UNION ALL SELECT 24032, 'creature_weapon', 'object/weapon/ranged/pistol/shared_pistol_dh17.iff'
    UNION ALL SELECT 24032, 'creature_humanoid', '1'
    UNION ALL SELECT 24032, 'creature_is_aggressive', '0'
    UNION ALL SELECT 24032, 'creature_is_roaming', '0'
    UNION ALL SELECT 24032, 'creature_group_assist', '0'
    UNION ALL SELECT 24032, 'creature_respawn_delay', '0'
    UNION ALL SELECT 24032, 'killer', '1'
    UNION ALL SELECT 24032, 'stalking', '0'
    UNION ALL SELECT 24033, 'creature_health', '5000'
    UNION ALL SELECT 24033, 'creature_action', '5000'
    UNION ALL SELECT 24033, 'creature_mind', '5000'
    UNION ALL SELECT 24033, 'creature_constitution', '5000'
    UNION ALL SELECT 24033, 'creature_focus', '5000'
    UNION ALL SELECT 24033, 'creature_quickness', '5000'
    UNION ALL SELECT 24033, 'creature_stamina', '5000'
    UNION ALL SELECT 24033, 'creature_strength', '5000'
    UNION ALL SELECT 24033, 'creature_willpower', '5000'
    UNION ALL SELECT 24033, 'creature_ham_min', '4500'
    UNION ALL SELECT 24033, 'creature_ham_max', '5500'
    UNION ALL SELECT 24033, 'creature_damage_min', '190'
    UNION ALL SELECT 24033, 'creature_damage_max', '200'
    UNION ALL SELECT 24033, 'creature_tohit', '40'
    UNION ALL SELECT 24033, 'creature_xp', '1997'
    UNION ALL SELECT 24033, 'creature_damage_max_range', '50'
    UNION ALL SELECT 24033, 'creature_weapon', 'object/weapon/ranged/carbine/shared_carbine_e11.iff'
    UNION ALL SELECT 24033, 'creature_humanoid', '1'
    UNION ALL SELECT 24033, 'creature_is_aggressive', '0'
    UNION ALL SELECT 24033, 'creature_is_roaming', '0'
    UNION ALL SELECT 24033, 'creature_group_assist', '0'
    UNION ALL SELECT 24033, 'creature_respawn_delay', '0'
    UNION ALL SELECT 24033, 'killer', '1'
    UNION ALL SELECT 24033, 'stalking', '0'
    UNION ALL SELECT 24034, 'creature_health', '5000'
    UNION ALL SELECT 24034, 'creature_action', '5000'
    UNION ALL SELECT 24034, 'creature_mind', '5000'
    UNION ALL SELECT 24034, 'creature_constitution', '5000'
    UNION ALL SELECT 24034, 'creature_focus', '5000'
    UNION ALL SELECT 24034, 'creature_quickness', '5000'
    UNION ALL SELECT 24034, 'creature_stamina', '5000'
    UNION ALL SELECT 24034, 'creature_strength', '5000'
    UNION ALL SELECT 24034, 'creature_willpower', '5000'
    UNION ALL SELECT 24034, 'creature_ham_min', '4500'
    UNION ALL SELECT 24034, 'creature_ham_max', '5500'
    UNION ALL SELECT 24034, 'creature_damage_min', '190'
    UNION ALL SELECT 24034, 'creature_damage_max', '200'
    UNION ALL SELECT 24034, 'creature_tohit', '40'
    UNION ALL SELECT 24034, 'creature_xp', '1997'
    UNION ALL SELECT 24034, 'creature_damage_max_range', '64'
    UNION ALL SELECT 24034, 'creature_weapon', 'object/weapon/ranged/rifle/shared_rifle_t21.iff'
    UNION ALL SELECT 24034, 'creature_humanoid', '1'
    UNION ALL SELECT 24034, 'creature_is_aggressive', '0'
    UNION ALL SELECT 24034, 'creature_is_roaming', '0'
    UNION ALL SELECT 24034, 'creature_group_assist', '0'
    UNION ALL SELECT 24034, 'creature_respawn_delay', '0'
    UNION ALL SELECT 24034, 'killer', '1'
    UNION ALL SELECT 24034, 'stalking', '0'
    UNION ALL SELECT 24035, 'creature_health', '5000'
    UNION ALL SELECT 24035, 'creature_action', '5000'
    UNION ALL SELECT 24035, 'creature_mind', '5000'
    UNION ALL SELECT 24035, 'creature_constitution', '5000'
    UNION ALL SELECT 24035, 'creature_focus', '5000'
    UNION ALL SELECT 24035, 'creature_quickness', '5000'
    UNION ALL SELECT 24035, 'creature_stamina', '5000'
    UNION ALL SELECT 24035, 'creature_strength', '5000'
    UNION ALL SELECT 24035, 'creature_willpower', '5000'
    UNION ALL SELECT 24035, 'creature_ham_min', '4500'
    UNION ALL SELECT 24035, 'creature_ham_max', '5500'
    UNION ALL SELECT 24035, 'creature_damage_min', '190'
    UNION ALL SELECT 24035, 'creature_damage_max', '200'
    UNION ALL SELECT 24035, 'creature_tohit', '40'
    UNION ALL SELECT 24035, 'creature_xp', '1997'
    UNION ALL SELECT 24035, 'creature_damage_max_range', '5'
    UNION ALL SELECT 24035, 'creature_weapon', 'object/weapon/melee/polearm/shared_polearm_vibro_axe.iff'
    UNION ALL SELECT 24035, 'creature_humanoid', '1'
    UNION ALL SELECT 24035, 'creature_is_aggressive', '0'
    UNION ALL SELECT 24035, 'creature_is_roaming', '0'
    UNION ALL SELECT 24035, 'creature_group_assist', '0'
    UNION ALL SELECT 24035, 'creature_respawn_delay', '0'
    UNION ALL SELECT 24035, 'killer', '1'
    UNION ALL SELECT 24035, 'stalking', '0'
    UNION ALL SELECT 24036, 'creature_health', '6000'
    UNION ALL SELECT 24036, 'creature_action', '6000'
    UNION ALL SELECT 24036, 'creature_mind', '6000'
    UNION ALL SELECT 24036, 'creature_constitution', '6000'
    UNION ALL SELECT 24036, 'creature_focus', '6000'
    UNION ALL SELECT 24036, 'creature_quickness', '6000'
    UNION ALL SELECT 24036, 'creature_stamina', '6000'
    UNION ALL SELECT 24036, 'creature_strength', '6000'
    UNION ALL SELECT 24036, 'creature_willpower', '6000'
    UNION ALL SELECT 24036, 'creature_ham_min', '5400'
    UNION ALL SELECT 24036, 'creature_ham_max', '6600'
    UNION ALL SELECT 24036, 'creature_damage_min', '210'
    UNION ALL SELECT 24036, 'creature_damage_max', '220'
    UNION ALL SELECT 24036, 'creature_tohit', '45'
    UNION ALL SELECT 24036, 'creature_xp', '2295'
    UNION ALL SELECT 24036, 'creature_damage_max_range', '35'
    UNION ALL SELECT 24036, 'creature_weapon', 'object/weapon/ranged/pistol/shared_pistol_dl44.iff'
    UNION ALL SELECT 24036, 'creature_humanoid', '1'
    UNION ALL SELECT 24036, 'creature_is_aggressive', '0'
    UNION ALL SELECT 24036, 'creature_is_roaming', '0'
    UNION ALL SELECT 24036, 'creature_group_assist', '0'
    UNION ALL SELECT 24036, 'creature_respawn_delay', '0'
    UNION ALL SELECT 24036, 'killer', '1'
    UNION ALL SELECT 24036, 'stalking', '0'
    UNION ALL SELECT 24037, 'creature_health', '6000'
    UNION ALL SELECT 24037, 'creature_action', '6000'
    UNION ALL SELECT 24037, 'creature_mind', '6000'
    UNION ALL SELECT 24037, 'creature_constitution', '6000'
    UNION ALL SELECT 24037, 'creature_focus', '6000'
    UNION ALL SELECT 24037, 'creature_quickness', '6000'
    UNION ALL SELECT 24037, 'creature_stamina', '6000'
    UNION ALL SELECT 24037, 'creature_strength', '6000'
    UNION ALL SELECT 24037, 'creature_willpower', '6000'
    UNION ALL SELECT 24037, 'creature_ham_min', '5400'
    UNION ALL SELECT 24037, 'creature_ham_max', '6600'
    UNION ALL SELECT 24037, 'creature_damage_min', '210'
    UNION ALL SELECT 24037, 'creature_damage_max', '220'
    UNION ALL SELECT 24037, 'creature_tohit', '45'
    UNION ALL SELECT 24037, 'creature_xp', '2295'
    UNION ALL SELECT 24037, 'creature_damage_max_range', '35'
    UNION ALL SELECT 24037, 'creature_weapon', 'object/weapon/ranged/pistol/shared_pistol_dh17.iff'
    UNION ALL SELECT 24037, 'creature_humanoid', '1'
    UNION ALL SELECT 24037, 'creature_is_aggressive', '0'
    UNION ALL SELECT 24037, 'creature_is_roaming', '0'
    UNION ALL SELECT 24037, 'creature_group_assist', '0'
    UNION ALL SELECT 24037, 'creature_respawn_delay', '0'
    UNION ALL SELECT 24037, 'killer', '1'
    UNION ALL SELECT 24037, 'stalking', '0'
    UNION ALL SELECT 24038, 'creature_health', '6000'
    UNION ALL SELECT 24038, 'creature_action', '6000'
    UNION ALL SELECT 24038, 'creature_mind', '6000'
    UNION ALL SELECT 24038, 'creature_constitution', '6000'
    UNION ALL SELECT 24038, 'creature_focus', '6000'
    UNION ALL SELECT 24038, 'creature_quickness', '6000'
    UNION ALL SELECT 24038, 'creature_stamina', '6000'
    UNION ALL SELECT 24038, 'creature_strength', '6000'
    UNION ALL SELECT 24038, 'creature_willpower', '6000'
    UNION ALL SELECT 24038, 'creature_ham_min', '5400'
    UNION ALL SELECT 24038, 'creature_ham_max', '6600'
    UNION ALL SELECT 24038, 'creature_damage_min', '210'
    UNION ALL SELECT 24038, 'creature_damage_max', '220'
    UNION ALL SELECT 24038, 'creature_tohit', '45'
    UNION ALL SELECT 24038, 'creature_xp', '2295'
    UNION ALL SELECT 24038, 'creature_damage_max_range', '50'
    UNION ALL SELECT 24038, 'creature_weapon', 'object/weapon/ranged/carbine/shared_carbine_e11.iff'
    UNION ALL SELECT 24038, 'creature_humanoid', '1'
    UNION ALL SELECT 24038, 'creature_is_aggressive', '0'
    UNION ALL SELECT 24038, 'creature_is_roaming', '0'
    UNION ALL SELECT 24038, 'creature_group_assist', '0'
    UNION ALL SELECT 24038, 'creature_respawn_delay', '0'
    UNION ALL SELECT 24038, 'killer', '1'
    UNION ALL SELECT 24038, 'stalking', '0'
    UNION ALL SELECT 24039, 'creature_health', '6000'
    UNION ALL SELECT 24039, 'creature_action', '6000'
    UNION ALL SELECT 24039, 'creature_mind', '6000'
    UNION ALL SELECT 24039, 'creature_constitution', '6000'
    UNION ALL SELECT 24039, 'creature_focus', '6000'
    UNION ALL SELECT 24039, 'creature_quickness', '6000'
    UNION ALL SELECT 24039, 'creature_stamina', '6000'
    UNION ALL SELECT 24039, 'creature_strength', '6000'
    UNION ALL SELECT 24039, 'creature_willpower', '6000'
    UNION ALL SELECT 24039, 'creature_ham_min', '5400'
    UNION ALL SELECT 24039, 'creature_ham_max', '6600'
    UNION ALL SELECT 24039, 'creature_damage_min', '210'
    UNION ALL SELECT 24039, 'creature_damage_max', '220'
    UNION ALL SELECT 24039, 'creature_tohit', '45'
    UNION ALL SELECT 24039, 'creature_xp', '2295'
    UNION ALL SELECT 24039, 'creature_damage_max_range', '64'
    UNION ALL SELECT 24039, 'creature_weapon', 'object/weapon/ranged/rifle/shared_rifle_t21.iff'
    UNION ALL SELECT 24039, 'creature_humanoid', '1'
    UNION ALL SELECT 24039, 'creature_is_aggressive', '0'
    UNION ALL SELECT 24039, 'creature_is_roaming', '0'
    UNION ALL SELECT 24039, 'creature_group_assist', '0'
    UNION ALL SELECT 24039, 'creature_respawn_delay', '0'
    UNION ALL SELECT 24039, 'killer', '1'
    UNION ALL SELECT 24039, 'stalking', '0'
    UNION ALL SELECT 24040, 'creature_health', '6000'
    UNION ALL SELECT 24040, 'creature_action', '6000'
    UNION ALL SELECT 24040, 'creature_mind', '6000'
    UNION ALL SELECT 24040, 'creature_constitution', '6000'
    UNION ALL SELECT 24040, 'creature_focus', '6000'
    UNION ALL SELECT 24040, 'creature_quickness', '6000'
    UNION ALL SELECT 24040, 'creature_stamina', '6000'
    UNION ALL SELECT 24040, 'creature_strength', '6000'
    UNION ALL SELECT 24040, 'creature_willpower', '6000'
    UNION ALL SELECT 24040, 'creature_ham_min', '5400'
    UNION ALL SELECT 24040, 'creature_ham_max', '6600'
    UNION ALL SELECT 24040, 'creature_damage_min', '210'
    UNION ALL SELECT 24040, 'creature_damage_max', '220'
    UNION ALL SELECT 24040, 'creature_tohit', '45'
    UNION ALL SELECT 24040, 'creature_xp', '2295'
    UNION ALL SELECT 24040, 'creature_damage_max_range', '5'
    UNION ALL SELECT 24040, 'creature_weapon', 'object/weapon/melee/polearm/shared_polearm_vibro_axe.iff'
    UNION ALL SELECT 24040, 'creature_humanoid', '1'
    UNION ALL SELECT 24040, 'creature_is_aggressive', '0'
    UNION ALL SELECT 24040, 'creature_is_roaming', '0'
    UNION ALL SELECT 24040, 'creature_group_assist', '0'
    UNION ALL SELECT 24040, 'creature_respawn_delay', '0'
    UNION ALL SELECT 24040, 'killer', '1'
    UNION ALL SELECT 24040, 'stalking', '0'
    UNION ALL SELECT 24041, 'creature_health', '7300'
    UNION ALL SELECT 24041, 'creature_action', '7300'
    UNION ALL SELECT 24041, 'creature_mind', '7300'
    UNION ALL SELECT 24041, 'creature_constitution', '7300'
    UNION ALL SELECT 24041, 'creature_focus', '7300'
    UNION ALL SELECT 24041, 'creature_quickness', '7300'
    UNION ALL SELECT 24041, 'creature_stamina', '7300'
    UNION ALL SELECT 24041, 'creature_strength', '7300'
    UNION ALL SELECT 24041, 'creature_willpower', '7300'
    UNION ALL SELECT 24041, 'creature_ham_min', '6600'
    UNION ALL SELECT 24041, 'creature_ham_max', '8000'
    UNION ALL SELECT 24041, 'creature_damage_min', '230'
    UNION ALL SELECT 24041, 'creature_damage_max', '240'
    UNION ALL SELECT 24041, 'creature_tohit', '50'
    UNION ALL SELECT 24041, 'creature_xp', '2498'
    UNION ALL SELECT 24041, 'creature_damage_max_range', '35'
    UNION ALL SELECT 24041, 'creature_weapon', 'object/weapon/ranged/pistol/shared_pistol_dl44.iff'
    UNION ALL SELECT 24041, 'creature_humanoid', '1'
    UNION ALL SELECT 24041, 'creature_is_aggressive', '0'
    UNION ALL SELECT 24041, 'creature_is_roaming', '0'
    UNION ALL SELECT 24041, 'creature_group_assist', '0'
    UNION ALL SELECT 24041, 'creature_respawn_delay', '0'
    UNION ALL SELECT 24041, 'killer', '1'
    UNION ALL SELECT 24041, 'stalking', '0'
    UNION ALL SELECT 24042, 'creature_health', '7300'
    UNION ALL SELECT 24042, 'creature_action', '7300'
    UNION ALL SELECT 24042, 'creature_mind', '7300'
    UNION ALL SELECT 24042, 'creature_constitution', '7300'
    UNION ALL SELECT 24042, 'creature_focus', '7300'
    UNION ALL SELECT 24042, 'creature_quickness', '7300'
    UNION ALL SELECT 24042, 'creature_stamina', '7300'
    UNION ALL SELECT 24042, 'creature_strength', '7300'
    UNION ALL SELECT 24042, 'creature_willpower', '7300'
    UNION ALL SELECT 24042, 'creature_ham_min', '6600'
    UNION ALL SELECT 24042, 'creature_ham_max', '8000'
    UNION ALL SELECT 24042, 'creature_damage_min', '230'
    UNION ALL SELECT 24042, 'creature_damage_max', '240'
    UNION ALL SELECT 24042, 'creature_tohit', '50'
    UNION ALL SELECT 24042, 'creature_xp', '2498'
    UNION ALL SELECT 24042, 'creature_damage_max_range', '35'
    UNION ALL SELECT 24042, 'creature_weapon', 'object/weapon/ranged/pistol/shared_pistol_dh17.iff'
    UNION ALL SELECT 24042, 'creature_humanoid', '1'
    UNION ALL SELECT 24042, 'creature_is_aggressive', '0'
    UNION ALL SELECT 24042, 'creature_is_roaming', '0'
    UNION ALL SELECT 24042, 'creature_group_assist', '0'
    UNION ALL SELECT 24042, 'creature_respawn_delay', '0'
    UNION ALL SELECT 24042, 'killer', '1'
    UNION ALL SELECT 24042, 'stalking', '0'
    UNION ALL SELECT 24043, 'creature_health', '7300'
    UNION ALL SELECT 24043, 'creature_action', '7300'
    UNION ALL SELECT 24043, 'creature_mind', '7300'
    UNION ALL SELECT 24043, 'creature_constitution', '7300'
    UNION ALL SELECT 24043, 'creature_focus', '7300'
    UNION ALL SELECT 24043, 'creature_quickness', '7300'
    UNION ALL SELECT 24043, 'creature_stamina', '7300'
    UNION ALL SELECT 24043, 'creature_strength', '7300'
    UNION ALL SELECT 24043, 'creature_willpower', '7300'
    UNION ALL SELECT 24043, 'creature_ham_min', '6600'
    UNION ALL SELECT 24043, 'creature_ham_max', '8000'
    UNION ALL SELECT 24043, 'creature_damage_min', '230'
    UNION ALL SELECT 24043, 'creature_damage_max', '240'
    UNION ALL SELECT 24043, 'creature_tohit', '50'
    UNION ALL SELECT 24043, 'creature_xp', '2498'
    UNION ALL SELECT 24043, 'creature_damage_max_range', '50'
    UNION ALL SELECT 24043, 'creature_weapon', 'object/weapon/ranged/carbine/shared_carbine_e11.iff'
    UNION ALL SELECT 24043, 'creature_humanoid', '1'
    UNION ALL SELECT 24043, 'creature_is_aggressive', '0'
    UNION ALL SELECT 24043, 'creature_is_roaming', '0'
    UNION ALL SELECT 24043, 'creature_group_assist', '0'
    UNION ALL SELECT 24043, 'creature_respawn_delay', '0'
    UNION ALL SELECT 24043, 'killer', '1'
    UNION ALL SELECT 24043, 'stalking', '0'
    UNION ALL SELECT 24044, 'creature_health', '7300'
    UNION ALL SELECT 24044, 'creature_action', '7300'
    UNION ALL SELECT 24044, 'creature_mind', '7300'
    UNION ALL SELECT 24044, 'creature_constitution', '7300'
    UNION ALL SELECT 24044, 'creature_focus', '7300'
    UNION ALL SELECT 24044, 'creature_quickness', '7300'
    UNION ALL SELECT 24044, 'creature_stamina', '7300'
    UNION ALL SELECT 24044, 'creature_strength', '7300'
    UNION ALL SELECT 24044, 'creature_willpower', '7300'
    UNION ALL SELECT 24044, 'creature_ham_min', '6600'
    UNION ALL SELECT 24044, 'creature_ham_max', '8000'
    UNION ALL SELECT 24044, 'creature_damage_min', '230'
    UNION ALL SELECT 24044, 'creature_damage_max', '240'
    UNION ALL SELECT 24044, 'creature_tohit', '50'
    UNION ALL SELECT 24044, 'creature_xp', '2498'
    UNION ALL SELECT 24044, 'creature_damage_max_range', '64'
    UNION ALL SELECT 24044, 'creature_weapon', 'object/weapon/ranged/rifle/shared_rifle_t21.iff'
    UNION ALL SELECT 24044, 'creature_humanoid', '1'
    UNION ALL SELECT 24044, 'creature_is_aggressive', '0'
    UNION ALL SELECT 24044, 'creature_is_roaming', '0'
    UNION ALL SELECT 24044, 'creature_group_assist', '0'
    UNION ALL SELECT 24044, 'creature_respawn_delay', '0'
    UNION ALL SELECT 24044, 'killer', '1'
    UNION ALL SELECT 24044, 'stalking', '0'
    UNION ALL SELECT 24045, 'creature_health', '7300'
    UNION ALL SELECT 24045, 'creature_action', '7300'
    UNION ALL SELECT 24045, 'creature_mind', '7300'
    UNION ALL SELECT 24045, 'creature_constitution', '7300'
    UNION ALL SELECT 24045, 'creature_focus', '7300'
    UNION ALL SELECT 24045, 'creature_quickness', '7300'
    UNION ALL SELECT 24045, 'creature_stamina', '7300'
    UNION ALL SELECT 24045, 'creature_strength', '7300'
    UNION ALL SELECT 24045, 'creature_willpower', '7300'
    UNION ALL SELECT 24045, 'creature_ham_min', '6600'
    UNION ALL SELECT 24045, 'creature_ham_max', '8000'
    UNION ALL SELECT 24045, 'creature_damage_min', '230'
    UNION ALL SELECT 24045, 'creature_damage_max', '240'
    UNION ALL SELECT 24045, 'creature_tohit', '50'
    UNION ALL SELECT 24045, 'creature_xp', '2498'
    UNION ALL SELECT 24045, 'creature_damage_max_range', '5'
    UNION ALL SELECT 24045, 'creature_weapon', 'object/weapon/melee/polearm/shared_polearm_vibro_axe.iff'
    UNION ALL SELECT 24045, 'creature_humanoid', '1'
    UNION ALL SELECT 24045, 'creature_is_aggressive', '0'
    UNION ALL SELECT 24045, 'creature_is_roaming', '0'
    UNION ALL SELECT 24045, 'creature_group_assist', '0'
    UNION ALL SELECT 24045, 'creature_respawn_delay', '0'
    UNION ALL SELECT 24045, 'killer', '1'
    UNION ALL SELECT 24045, 'stalking', '0'
    UNION ALL SELECT 24046, 'creature_health', '8260'
    UNION ALL SELECT 24046, 'creature_action', '8260'
    UNION ALL SELECT 24046, 'creature_mind', '8260'
    UNION ALL SELECT 24046, 'creature_constitution', '8260'
    UNION ALL SELECT 24046, 'creature_focus', '8260'
    UNION ALL SELECT 24046, 'creature_quickness', '8260'
    UNION ALL SELECT 24046, 'creature_stamina', '8260'
    UNION ALL SELECT 24046, 'creature_strength', '8260'
    UNION ALL SELECT 24046, 'creature_willpower', '8260'
    UNION ALL SELECT 24046, 'creature_ham_min', '7440'
    UNION ALL SELECT 24046, 'creature_ham_max', '9080'
    UNION ALL SELECT 24046, 'creature_damage_min', '248'
    UNION ALL SELECT 24046, 'creature_damage_max', '258'
    UNION ALL SELECT 24046, 'creature_tohit', '55'
    UNION ALL SELECT 24046, 'creature_xp', '2747'
    UNION ALL SELECT 24046, 'creature_damage_max_range', '35'
    UNION ALL SELECT 24046, 'creature_weapon', 'object/weapon/ranged/pistol/shared_pistol_dl44.iff'
    UNION ALL SELECT 24046, 'creature_humanoid', '1'
    UNION ALL SELECT 24046, 'creature_is_aggressive', '0'
    UNION ALL SELECT 24046, 'creature_is_roaming', '0'
    UNION ALL SELECT 24046, 'creature_group_assist', '0'
    UNION ALL SELECT 24046, 'creature_respawn_delay', '0'
    UNION ALL SELECT 24046, 'killer', '1'
    UNION ALL SELECT 24046, 'stalking', '0'
    UNION ALL SELECT 24047, 'creature_health', '8260'
    UNION ALL SELECT 24047, 'creature_action', '8260'
    UNION ALL SELECT 24047, 'creature_mind', '8260'
    UNION ALL SELECT 24047, 'creature_constitution', '8260'
    UNION ALL SELECT 24047, 'creature_focus', '8260'
    UNION ALL SELECT 24047, 'creature_quickness', '8260'
    UNION ALL SELECT 24047, 'creature_stamina', '8260'
    UNION ALL SELECT 24047, 'creature_strength', '8260'
    UNION ALL SELECT 24047, 'creature_willpower', '8260'
    UNION ALL SELECT 24047, 'creature_ham_min', '7440'
    UNION ALL SELECT 24047, 'creature_ham_max', '9080'
    UNION ALL SELECT 24047, 'creature_damage_min', '248'
    UNION ALL SELECT 24047, 'creature_damage_max', '258'
    UNION ALL SELECT 24047, 'creature_tohit', '55'
    UNION ALL SELECT 24047, 'creature_xp', '2747'
    UNION ALL SELECT 24047, 'creature_damage_max_range', '35'
    UNION ALL SELECT 24047, 'creature_weapon', 'object/weapon/ranged/pistol/shared_pistol_dh17.iff'
    UNION ALL SELECT 24047, 'creature_humanoid', '1'
    UNION ALL SELECT 24047, 'creature_is_aggressive', '0'
    UNION ALL SELECT 24047, 'creature_is_roaming', '0'
    UNION ALL SELECT 24047, 'creature_group_assist', '0'
    UNION ALL SELECT 24047, 'creature_respawn_delay', '0'
    UNION ALL SELECT 24047, 'killer', '1'
    UNION ALL SELECT 24047, 'stalking', '0'
    UNION ALL SELECT 24048, 'creature_health', '8260'
    UNION ALL SELECT 24048, 'creature_action', '8260'
    UNION ALL SELECT 24048, 'creature_mind', '8260'
    UNION ALL SELECT 24048, 'creature_constitution', '8260'
    UNION ALL SELECT 24048, 'creature_focus', '8260'
    UNION ALL SELECT 24048, 'creature_quickness', '8260'
    UNION ALL SELECT 24048, 'creature_stamina', '8260'
    UNION ALL SELECT 24048, 'creature_strength', '8260'
    UNION ALL SELECT 24048, 'creature_willpower', '8260'
    UNION ALL SELECT 24048, 'creature_ham_min', '7440'
    UNION ALL SELECT 24048, 'creature_ham_max', '9080'
    UNION ALL SELECT 24048, 'creature_damage_min', '248'
    UNION ALL SELECT 24048, 'creature_damage_max', '258'
    UNION ALL SELECT 24048, 'creature_tohit', '55'
    UNION ALL SELECT 24048, 'creature_xp', '2747'
    UNION ALL SELECT 24048, 'creature_damage_max_range', '50'
    UNION ALL SELECT 24048, 'creature_weapon', 'object/weapon/ranged/carbine/shared_carbine_e11.iff'
    UNION ALL SELECT 24048, 'creature_humanoid', '1'
    UNION ALL SELECT 24048, 'creature_is_aggressive', '0'
    UNION ALL SELECT 24048, 'creature_is_roaming', '0'
    UNION ALL SELECT 24048, 'creature_group_assist', '0'
    UNION ALL SELECT 24048, 'creature_respawn_delay', '0'
    UNION ALL SELECT 24048, 'killer', '1'
    UNION ALL SELECT 24048, 'stalking', '0'
    UNION ALL SELECT 24049, 'creature_health', '8260'
    UNION ALL SELECT 24049, 'creature_action', '8260'
    UNION ALL SELECT 24049, 'creature_mind', '8260'
    UNION ALL SELECT 24049, 'creature_constitution', '8260'
    UNION ALL SELECT 24049, 'creature_focus', '8260'
    UNION ALL SELECT 24049, 'creature_quickness', '8260'
    UNION ALL SELECT 24049, 'creature_stamina', '8260'
    UNION ALL SELECT 24049, 'creature_strength', '8260'
    UNION ALL SELECT 24049, 'creature_willpower', '8260'
    UNION ALL SELECT 24049, 'creature_ham_min', '7440'
    UNION ALL SELECT 24049, 'creature_ham_max', '9080'
    UNION ALL SELECT 24049, 'creature_damage_min', '248'
    UNION ALL SELECT 24049, 'creature_damage_max', '258'
    UNION ALL SELECT 24049, 'creature_tohit', '55'
    UNION ALL SELECT 24049, 'creature_xp', '2747'
    UNION ALL SELECT 24049, 'creature_damage_max_range', '64'
    UNION ALL SELECT 24049, 'creature_weapon', 'object/weapon/ranged/rifle/shared_rifle_t21.iff'
    UNION ALL SELECT 24049, 'creature_humanoid', '1'
    UNION ALL SELECT 24049, 'creature_is_aggressive', '0'
    UNION ALL SELECT 24049, 'creature_is_roaming', '0'
    UNION ALL SELECT 24049, 'creature_group_assist', '0'
    UNION ALL SELECT 24049, 'creature_respawn_delay', '0'
    UNION ALL SELECT 24049, 'killer', '1'
    UNION ALL SELECT 24049, 'stalking', '0'
    UNION ALL SELECT 24050, 'creature_health', '8260'
    UNION ALL SELECT 24050, 'creature_action', '8260'
    UNION ALL SELECT 24050, 'creature_mind', '8260'
    UNION ALL SELECT 24050, 'creature_constitution', '8260'
    UNION ALL SELECT 24050, 'creature_focus', '8260'
    UNION ALL SELECT 24050, 'creature_quickness', '8260'
    UNION ALL SELECT 24050, 'creature_stamina', '8260'
    UNION ALL SELECT 24050, 'creature_strength', '8260'
    UNION ALL SELECT 24050, 'creature_willpower', '8260'
    UNION ALL SELECT 24050, 'creature_ham_min', '7440'
    UNION ALL SELECT 24050, 'creature_ham_max', '9080'
    UNION ALL SELECT 24050, 'creature_damage_min', '248'
    UNION ALL SELECT 24050, 'creature_damage_max', '258'
    UNION ALL SELECT 24050, 'creature_tohit', '55'
    UNION ALL SELECT 24050, 'creature_xp', '2747'
    UNION ALL SELECT 24050, 'creature_damage_max_range', '5'
    UNION ALL SELECT 24050, 'creature_weapon', 'object/weapon/melee/polearm/shared_polearm_vibro_axe.iff'
    UNION ALL SELECT 24050, 'creature_humanoid', '1'
    UNION ALL SELECT 24050, 'creature_is_aggressive', '0'
    UNION ALL SELECT 24050, 'creature_is_roaming', '0'
    UNION ALL SELECT 24050, 'creature_group_assist', '0'
    UNION ALL SELECT 24050, 'creature_respawn_delay', '0'
    UNION ALL SELECT 24050, 'killer', '1'
    UNION ALL SELECT 24050, 'stalking', '0'
    UNION ALL SELECT 24051, 'creature_health', '9000'
    UNION ALL SELECT 24051, 'creature_action', '9000'
    UNION ALL SELECT 24051, 'creature_mind', '9000'
    UNION ALL SELECT 24051, 'creature_constitution', '9000'
    UNION ALL SELECT 24051, 'creature_focus', '9000'
    UNION ALL SELECT 24051, 'creature_quickness', '9000'
    UNION ALL SELECT 24051, 'creature_stamina', '9000'
    UNION ALL SELECT 24051, 'creature_strength', '9000'
    UNION ALL SELECT 24051, 'creature_willpower', '9000'
    UNION ALL SELECT 24051, 'creature_ham_min', '8200'
    UNION ALL SELECT 24051, 'creature_ham_max', '9800'
    UNION ALL SELECT 24051, 'creature_damage_min', '262'
    UNION ALL SELECT 24051, 'creature_damage_max', '272'
    UNION ALL SELECT 24051, 'creature_tohit', '55'
    UNION ALL SELECT 24051, 'creature_xp', '3600'
    UNION ALL SELECT 24051, 'creature_damage_max_range', '35'
    UNION ALL SELECT 24051, 'creature_weapon', 'object/weapon/ranged/pistol/shared_pistol_dl44.iff'
    UNION ALL SELECT 24051, 'creature_humanoid', '1'
    UNION ALL SELECT 24051, 'creature_is_aggressive', '0'
    UNION ALL SELECT 24051, 'creature_is_roaming', '0'
    UNION ALL SELECT 24051, 'creature_group_assist', '0'
    UNION ALL SELECT 24051, 'creature_respawn_delay', '0'
    UNION ALL SELECT 24051, 'killer', '1'
    UNION ALL SELECT 24051, 'stalking', '0'
    UNION ALL SELECT 24052, 'creature_health', '9000'
    UNION ALL SELECT 24052, 'creature_action', '9000'
    UNION ALL SELECT 24052, 'creature_mind', '9000'
    UNION ALL SELECT 24052, 'creature_constitution', '9000'
    UNION ALL SELECT 24052, 'creature_focus', '9000'
    UNION ALL SELECT 24052, 'creature_quickness', '9000'
    UNION ALL SELECT 24052, 'creature_stamina', '9000'
    UNION ALL SELECT 24052, 'creature_strength', '9000'
    UNION ALL SELECT 24052, 'creature_willpower', '9000'
    UNION ALL SELECT 24052, 'creature_ham_min', '8200'
    UNION ALL SELECT 24052, 'creature_ham_max', '9800'
    UNION ALL SELECT 24052, 'creature_damage_min', '262'
    UNION ALL SELECT 24052, 'creature_damage_max', '272'
    UNION ALL SELECT 24052, 'creature_tohit', '55'
    UNION ALL SELECT 24052, 'creature_xp', '3600'
    UNION ALL SELECT 24052, 'creature_damage_max_range', '35'
    UNION ALL SELECT 24052, 'creature_weapon', 'object/weapon/ranged/pistol/shared_pistol_dh17.iff'
    UNION ALL SELECT 24052, 'creature_humanoid', '1'
    UNION ALL SELECT 24052, 'creature_is_aggressive', '0'
    UNION ALL SELECT 24052, 'creature_is_roaming', '0'
    UNION ALL SELECT 24052, 'creature_group_assist', '0'
    UNION ALL SELECT 24052, 'creature_respawn_delay', '0'
    UNION ALL SELECT 24052, 'killer', '1'
    UNION ALL SELECT 24052, 'stalking', '0'
    UNION ALL SELECT 24053, 'creature_health', '9000'
    UNION ALL SELECT 24053, 'creature_action', '9000'
    UNION ALL SELECT 24053, 'creature_mind', '9000'
    UNION ALL SELECT 24053, 'creature_constitution', '9000'
    UNION ALL SELECT 24053, 'creature_focus', '9000'
    UNION ALL SELECT 24053, 'creature_quickness', '9000'
    UNION ALL SELECT 24053, 'creature_stamina', '9000'
    UNION ALL SELECT 24053, 'creature_strength', '9000'
    UNION ALL SELECT 24053, 'creature_willpower', '9000'
    UNION ALL SELECT 24053, 'creature_ham_min', '8200'
    UNION ALL SELECT 24053, 'creature_ham_max', '9800'
    UNION ALL SELECT 24053, 'creature_damage_min', '262'
    UNION ALL SELECT 24053, 'creature_damage_max', '272'
    UNION ALL SELECT 24053, 'creature_tohit', '55'
    UNION ALL SELECT 24053, 'creature_xp', '3600'
    UNION ALL SELECT 24053, 'creature_damage_max_range', '50'
    UNION ALL SELECT 24053, 'creature_weapon', 'object/weapon/ranged/carbine/shared_carbine_e11.iff'
    UNION ALL SELECT 24053, 'creature_humanoid', '1'
    UNION ALL SELECT 24053, 'creature_is_aggressive', '0'
    UNION ALL SELECT 24053, 'creature_is_roaming', '0'
    UNION ALL SELECT 24053, 'creature_group_assist', '0'
    UNION ALL SELECT 24053, 'creature_respawn_delay', '0'
    UNION ALL SELECT 24053, 'killer', '1'
    UNION ALL SELECT 24053, 'stalking', '0'
    UNION ALL SELECT 24054, 'creature_health', '9000'
    UNION ALL SELECT 24054, 'creature_action', '9000'
    UNION ALL SELECT 24054, 'creature_mind', '9000'
    UNION ALL SELECT 24054, 'creature_constitution', '9000'
    UNION ALL SELECT 24054, 'creature_focus', '9000'
    UNION ALL SELECT 24054, 'creature_quickness', '9000'
    UNION ALL SELECT 24054, 'creature_stamina', '9000'
    UNION ALL SELECT 24054, 'creature_strength', '9000'
    UNION ALL SELECT 24054, 'creature_willpower', '9000'
    UNION ALL SELECT 24054, 'creature_ham_min', '8200'
    UNION ALL SELECT 24054, 'creature_ham_max', '9800'
    UNION ALL SELECT 24054, 'creature_damage_min', '262'
    UNION ALL SELECT 24054, 'creature_damage_max', '272'
    UNION ALL SELECT 24054, 'creature_tohit', '55'
    UNION ALL SELECT 24054, 'creature_xp', '3600'
    UNION ALL SELECT 24054, 'creature_damage_max_range', '64'
    UNION ALL SELECT 24054, 'creature_weapon', 'object/weapon/ranged/rifle/shared_rifle_t21.iff'
    UNION ALL SELECT 24054, 'creature_humanoid', '1'
    UNION ALL SELECT 24054, 'creature_is_aggressive', '0'
    UNION ALL SELECT 24054, 'creature_is_roaming', '0'
    UNION ALL SELECT 24054, 'creature_group_assist', '0'
    UNION ALL SELECT 24054, 'creature_respawn_delay', '0'
    UNION ALL SELECT 24054, 'killer', '1'
    UNION ALL SELECT 24054, 'stalking', '0'
    UNION ALL SELECT 24055, 'creature_health', '9000'
    UNION ALL SELECT 24055, 'creature_action', '9000'
    UNION ALL SELECT 24055, 'creature_mind', '9000'
    UNION ALL SELECT 24055, 'creature_constitution', '9000'
    UNION ALL SELECT 24055, 'creature_focus', '9000'
    UNION ALL SELECT 24055, 'creature_quickness', '9000'
    UNION ALL SELECT 24055, 'creature_stamina', '9000'
    UNION ALL SELECT 24055, 'creature_strength', '9000'
    UNION ALL SELECT 24055, 'creature_willpower', '9000'
    UNION ALL SELECT 24055, 'creature_ham_min', '8200'
    UNION ALL SELECT 24055, 'creature_ham_max', '9800'
    UNION ALL SELECT 24055, 'creature_damage_min', '262'
    UNION ALL SELECT 24055, 'creature_damage_max', '272'
    UNION ALL SELECT 24055, 'creature_tohit', '55'
    UNION ALL SELECT 24055, 'creature_xp', '3600'
    UNION ALL SELECT 24055, 'creature_damage_max_range', '5'
    UNION ALL SELECT 24055, 'creature_weapon', 'object/weapon/melee/polearm/shared_polearm_vibro_axe.iff'
    UNION ALL SELECT 24055, 'creature_humanoid', '1'
    UNION ALL SELECT 24055, 'creature_is_aggressive', '0'
    UNION ALL SELECT 24055, 'creature_is_roaming', '0'
    UNION ALL SELECT 24055, 'creature_group_assist', '0'
    UNION ALL SELECT 24055, 'creature_respawn_delay', '0'
    UNION ALL SELECT 24055, 'killer', '1'
    UNION ALL SELECT 24055, 'stalking', '0'
    UNION ALL SELECT 24056, 'creature_health', '9700'
    UNION ALL SELECT 24056, 'creature_action', '9700'
    UNION ALL SELECT 24056, 'creature_mind', '9700'
    UNION ALL SELECT 24056, 'creature_constitution', '9700'
    UNION ALL SELECT 24056, 'creature_focus', '9700'
    UNION ALL SELECT 24056, 'creature_quickness', '9700'
    UNION ALL SELECT 24056, 'creature_stamina', '9700'
    UNION ALL SELECT 24056, 'creature_strength', '9700'
    UNION ALL SELECT 24056, 'creature_willpower', '9700'
    UNION ALL SELECT 24056, 'creature_ham_min', '8800'
    UNION ALL SELECT 24056, 'creature_ham_max', '10600'
    UNION ALL SELECT 24056, 'creature_damage_min', '275'
    UNION ALL SELECT 24056, 'creature_damage_max', '290'
    UNION ALL SELECT 24056, 'creature_tohit', '55'
    UNION ALL SELECT 24056, 'creature_xp', '4169'
    UNION ALL SELECT 24056, 'creature_damage_max_range', '35'
    UNION ALL SELECT 24056, 'creature_weapon', 'object/weapon/ranged/pistol/shared_pistol_dl44.iff'
    UNION ALL SELECT 24056, 'creature_humanoid', '1'
    UNION ALL SELECT 24056, 'creature_is_aggressive', '0'
    UNION ALL SELECT 24056, 'creature_is_roaming', '0'
    UNION ALL SELECT 24056, 'creature_group_assist', '0'
    UNION ALL SELECT 24056, 'creature_respawn_delay', '0'
    UNION ALL SELECT 24056, 'killer', '1'
    UNION ALL SELECT 24056, 'stalking', '0'
    UNION ALL SELECT 24057, 'creature_health', '9700'
    UNION ALL SELECT 24057, 'creature_action', '9700'
    UNION ALL SELECT 24057, 'creature_mind', '9700'
    UNION ALL SELECT 24057, 'creature_constitution', '9700'
    UNION ALL SELECT 24057, 'creature_focus', '9700'
    UNION ALL SELECT 24057, 'creature_quickness', '9700'
    UNION ALL SELECT 24057, 'creature_stamina', '9700'
    UNION ALL SELECT 24057, 'creature_strength', '9700'
    UNION ALL SELECT 24057, 'creature_willpower', '9700'
    UNION ALL SELECT 24057, 'creature_ham_min', '8800'
    UNION ALL SELECT 24057, 'creature_ham_max', '10600'
    UNION ALL SELECT 24057, 'creature_damage_min', '275'
    UNION ALL SELECT 24057, 'creature_damage_max', '290'
    UNION ALL SELECT 24057, 'creature_tohit', '55'
    UNION ALL SELECT 24057, 'creature_xp', '4169'
    UNION ALL SELECT 24057, 'creature_damage_max_range', '35'
    UNION ALL SELECT 24057, 'creature_weapon', 'object/weapon/ranged/pistol/shared_pistol_dh17.iff'
    UNION ALL SELECT 24057, 'creature_humanoid', '1'
    UNION ALL SELECT 24057, 'creature_is_aggressive', '0'
    UNION ALL SELECT 24057, 'creature_is_roaming', '0'
    UNION ALL SELECT 24057, 'creature_group_assist', '0'
    UNION ALL SELECT 24057, 'creature_respawn_delay', '0'
    UNION ALL SELECT 24057, 'killer', '1'
    UNION ALL SELECT 24057, 'stalking', '0'
    UNION ALL SELECT 24058, 'creature_health', '9700'
    UNION ALL SELECT 24058, 'creature_action', '9700'
    UNION ALL SELECT 24058, 'creature_mind', '9700'
    UNION ALL SELECT 24058, 'creature_constitution', '9700'
    UNION ALL SELECT 24058, 'creature_focus', '9700'
    UNION ALL SELECT 24058, 'creature_quickness', '9700'
    UNION ALL SELECT 24058, 'creature_stamina', '9700'
    UNION ALL SELECT 24058, 'creature_strength', '9700'
    UNION ALL SELECT 24058, 'creature_willpower', '9700'
    UNION ALL SELECT 24058, 'creature_ham_min', '8800'
    UNION ALL SELECT 24058, 'creature_ham_max', '10600'
    UNION ALL SELECT 24058, 'creature_damage_min', '275'
    UNION ALL SELECT 24058, 'creature_damage_max', '290'
    UNION ALL SELECT 24058, 'creature_tohit', '55'
    UNION ALL SELECT 24058, 'creature_xp', '4169'
    UNION ALL SELECT 24058, 'creature_damage_max_range', '50'
    UNION ALL SELECT 24058, 'creature_weapon', 'object/weapon/ranged/carbine/shared_carbine_e11.iff'
    UNION ALL SELECT 24058, 'creature_humanoid', '1'
    UNION ALL SELECT 24058, 'creature_is_aggressive', '0'
    UNION ALL SELECT 24058, 'creature_is_roaming', '0'
    UNION ALL SELECT 24058, 'creature_group_assist', '0'
    UNION ALL SELECT 24058, 'creature_respawn_delay', '0'
    UNION ALL SELECT 24058, 'killer', '1'
    UNION ALL SELECT 24058, 'stalking', '0'
    UNION ALL SELECT 24059, 'creature_health', '9700'
    UNION ALL SELECT 24059, 'creature_action', '9700'
    UNION ALL SELECT 24059, 'creature_mind', '9700'
    UNION ALL SELECT 24059, 'creature_constitution', '9700'
    UNION ALL SELECT 24059, 'creature_focus', '9700'
    UNION ALL SELECT 24059, 'creature_quickness', '9700'
    UNION ALL SELECT 24059, 'creature_stamina', '9700'
    UNION ALL SELECT 24059, 'creature_strength', '9700'
    UNION ALL SELECT 24059, 'creature_willpower', '9700'
    UNION ALL SELECT 24059, 'creature_ham_min', '8800'
    UNION ALL SELECT 24059, 'creature_ham_max', '10600'
    UNION ALL SELECT 24059, 'creature_damage_min', '275'
    UNION ALL SELECT 24059, 'creature_damage_max', '290'
    UNION ALL SELECT 24059, 'creature_tohit', '55'
    UNION ALL SELECT 24059, 'creature_xp', '4169'
    UNION ALL SELECT 24059, 'creature_damage_max_range', '64'
    UNION ALL SELECT 24059, 'creature_weapon', 'object/weapon/ranged/rifle/shared_rifle_t21.iff'
    UNION ALL SELECT 24059, 'creature_humanoid', '1'
    UNION ALL SELECT 24059, 'creature_is_aggressive', '0'
    UNION ALL SELECT 24059, 'creature_is_roaming', '0'
    UNION ALL SELECT 24059, 'creature_group_assist', '0'
    UNION ALL SELECT 24059, 'creature_respawn_delay', '0'
    UNION ALL SELECT 24059, 'killer', '1'
    UNION ALL SELECT 24059, 'stalking', '0'
    UNION ALL SELECT 24060, 'creature_health', '9700'
    UNION ALL SELECT 24060, 'creature_action', '9700'
    UNION ALL SELECT 24060, 'creature_mind', '9700'
    UNION ALL SELECT 24060, 'creature_constitution', '9700'
    UNION ALL SELECT 24060, 'creature_focus', '9700'
    UNION ALL SELECT 24060, 'creature_quickness', '9700'
    UNION ALL SELECT 24060, 'creature_stamina', '9700'
    UNION ALL SELECT 24060, 'creature_strength', '9700'
    UNION ALL SELECT 24060, 'creature_willpower', '9700'
    UNION ALL SELECT 24060, 'creature_ham_min', '8800'
    UNION ALL SELECT 24060, 'creature_ham_max', '10600'
    UNION ALL SELECT 24060, 'creature_damage_min', '275'
    UNION ALL SELECT 24060, 'creature_damage_max', '290'
    UNION ALL SELECT 24060, 'creature_tohit', '55'
    UNION ALL SELECT 24060, 'creature_xp', '4169'
    UNION ALL SELECT 24060, 'creature_damage_max_range', '5'
    UNION ALL SELECT 24060, 'creature_weapon', 'object/weapon/melee/polearm/shared_polearm_vibro_axe.iff'
    UNION ALL SELECT 24060, 'creature_humanoid', '1'
    UNION ALL SELECT 24060, 'creature_is_aggressive', '0'
    UNION ALL SELECT 24060, 'creature_is_roaming', '0'
    UNION ALL SELECT 24060, 'creature_group_assist', '0'
    UNION ALL SELECT 24060, 'creature_respawn_delay', '0'
    UNION ALL SELECT 24060, 'killer', '1'
    UNION ALL SELECT 24060, 'stalking', '0'
    UNION ALL SELECT 24061, 'creature_health', '10400'
    UNION ALL SELECT 24061, 'creature_action', '10400'
    UNION ALL SELECT 24061, 'creature_mind', '10400'
    UNION ALL SELECT 24061, 'creature_constitution', '10400'
    UNION ALL SELECT 24061, 'creature_focus', '10400'
    UNION ALL SELECT 24061, 'creature_quickness', '10400'
    UNION ALL SELECT 24061, 'creature_stamina', '10400'
    UNION ALL SELECT 24061, 'creature_strength', '10400'
    UNION ALL SELECT 24061, 'creature_willpower', '10400'
    UNION ALL SELECT 24061, 'creature_ham_min', '9400'
    UNION ALL SELECT 24061, 'creature_ham_max', '11400'
    UNION ALL SELECT 24061, 'creature_damage_min', '292'
    UNION ALL SELECT 24061, 'creature_damage_max', '310'
    UNION ALL SELECT 24061, 'creature_tohit', '55'
    UNION ALL SELECT 24061, 'creature_xp', '4667'
    UNION ALL SELECT 24061, 'creature_damage_max_range', '35'
    UNION ALL SELECT 24061, 'creature_weapon', 'object/weapon/ranged/pistol/shared_pistol_dl44.iff'
    UNION ALL SELECT 24061, 'creature_humanoid', '1'
    UNION ALL SELECT 24061, 'creature_is_aggressive', '0'
    UNION ALL SELECT 24061, 'creature_is_roaming', '0'
    UNION ALL SELECT 24061, 'creature_group_assist', '0'
    UNION ALL SELECT 24061, 'creature_respawn_delay', '0'
    UNION ALL SELECT 24061, 'killer', '1'
    UNION ALL SELECT 24061, 'stalking', '0'
    UNION ALL SELECT 24062, 'creature_health', '10400'
    UNION ALL SELECT 24062, 'creature_action', '10400'
    UNION ALL SELECT 24062, 'creature_mind', '10400'
    UNION ALL SELECT 24062, 'creature_constitution', '10400'
    UNION ALL SELECT 24062, 'creature_focus', '10400'
    UNION ALL SELECT 24062, 'creature_quickness', '10400'
    UNION ALL SELECT 24062, 'creature_stamina', '10400'
    UNION ALL SELECT 24062, 'creature_strength', '10400'
    UNION ALL SELECT 24062, 'creature_willpower', '10400'
    UNION ALL SELECT 24062, 'creature_ham_min', '9400'
    UNION ALL SELECT 24062, 'creature_ham_max', '11400'
    UNION ALL SELECT 24062, 'creature_damage_min', '292'
    UNION ALL SELECT 24062, 'creature_damage_max', '310'
    UNION ALL SELECT 24062, 'creature_tohit', '55'
    UNION ALL SELECT 24062, 'creature_xp', '4667'
    UNION ALL SELECT 24062, 'creature_damage_max_range', '35'
    UNION ALL SELECT 24062, 'creature_weapon', 'object/weapon/ranged/pistol/shared_pistol_dh17.iff'
    UNION ALL SELECT 24062, 'creature_humanoid', '1'
    UNION ALL SELECT 24062, 'creature_is_aggressive', '0'
    UNION ALL SELECT 24062, 'creature_is_roaming', '0'
    UNION ALL SELECT 24062, 'creature_group_assist', '0'
    UNION ALL SELECT 24062, 'creature_respawn_delay', '0'
    UNION ALL SELECT 24062, 'killer', '1'
    UNION ALL SELECT 24062, 'stalking', '0'
    UNION ALL SELECT 24063, 'creature_health', '10400'
    UNION ALL SELECT 24063, 'creature_action', '10400'
    UNION ALL SELECT 24063, 'creature_mind', '10400'
    UNION ALL SELECT 24063, 'creature_constitution', '10400'
    UNION ALL SELECT 24063, 'creature_focus', '10400'
    UNION ALL SELECT 24063, 'creature_quickness', '10400'
    UNION ALL SELECT 24063, 'creature_stamina', '10400'
    UNION ALL SELECT 24063, 'creature_strength', '10400'
    UNION ALL SELECT 24063, 'creature_willpower', '10400'
    UNION ALL SELECT 24063, 'creature_ham_min', '9400'
    UNION ALL SELECT 24063, 'creature_ham_max', '11400'
    UNION ALL SELECT 24063, 'creature_damage_min', '292'
    UNION ALL SELECT 24063, 'creature_damage_max', '310'
    UNION ALL SELECT 24063, 'creature_tohit', '55'
    UNION ALL SELECT 24063, 'creature_xp', '4667'
    UNION ALL SELECT 24063, 'creature_damage_max_range', '50'
    UNION ALL SELECT 24063, 'creature_weapon', 'object/weapon/ranged/carbine/shared_carbine_e11.iff'
    UNION ALL SELECT 24063, 'creature_humanoid', '1'
    UNION ALL SELECT 24063, 'creature_is_aggressive', '0'
    UNION ALL SELECT 24063, 'creature_is_roaming', '0'
    UNION ALL SELECT 24063, 'creature_group_assist', '0'
    UNION ALL SELECT 24063, 'creature_respawn_delay', '0'
    UNION ALL SELECT 24063, 'killer', '1'
    UNION ALL SELECT 24063, 'stalking', '0'
    UNION ALL SELECT 24064, 'creature_health', '10400'
    UNION ALL SELECT 24064, 'creature_action', '10400'
    UNION ALL SELECT 24064, 'creature_mind', '10400'
    UNION ALL SELECT 24064, 'creature_constitution', '10400'
    UNION ALL SELECT 24064, 'creature_focus', '10400'
    UNION ALL SELECT 24064, 'creature_quickness', '10400'
    UNION ALL SELECT 24064, 'creature_stamina', '10400'
    UNION ALL SELECT 24064, 'creature_strength', '10400'
    UNION ALL SELECT 24064, 'creature_willpower', '10400'
    UNION ALL SELECT 24064, 'creature_ham_min', '9400'
    UNION ALL SELECT 24064, 'creature_ham_max', '11400'
    UNION ALL SELECT 24064, 'creature_damage_min', '292'
    UNION ALL SELECT 24064, 'creature_damage_max', '310'
    UNION ALL SELECT 24064, 'creature_tohit', '55'
    UNION ALL SELECT 24064, 'creature_xp', '4667'
    UNION ALL SELECT 24064, 'creature_damage_max_range', '64'
    UNION ALL SELECT 24064, 'creature_weapon', 'object/weapon/ranged/rifle/shared_rifle_t21.iff'
    UNION ALL SELECT 24064, 'creature_humanoid', '1'
    UNION ALL SELECT 24064, 'creature_is_aggressive', '0'
    UNION ALL SELECT 24064, 'creature_is_roaming', '0'
    UNION ALL SELECT 24064, 'creature_group_assist', '0'
    UNION ALL SELECT 24064, 'creature_respawn_delay', '0'
    UNION ALL SELECT 24064, 'killer', '1'
    UNION ALL SELECT 24064, 'stalking', '0'
    UNION ALL SELECT 24065, 'creature_health', '10400'
    UNION ALL SELECT 24065, 'creature_action', '10400'
    UNION ALL SELECT 24065, 'creature_mind', '10400'
    UNION ALL SELECT 24065, 'creature_constitution', '10400'
    UNION ALL SELECT 24065, 'creature_focus', '10400'
    UNION ALL SELECT 24065, 'creature_quickness', '10400'
    UNION ALL SELECT 24065, 'creature_stamina', '10400'
    UNION ALL SELECT 24065, 'creature_strength', '10400'
    UNION ALL SELECT 24065, 'creature_willpower', '10400'
    UNION ALL SELECT 24065, 'creature_ham_min', '9400'
    UNION ALL SELECT 24065, 'creature_ham_max', '11400'
    UNION ALL SELECT 24065, 'creature_damage_min', '292'
    UNION ALL SELECT 24065, 'creature_damage_max', '310'
    UNION ALL SELECT 24065, 'creature_tohit', '55'
    UNION ALL SELECT 24065, 'creature_xp', '4667'
    UNION ALL SELECT 24065, 'creature_damage_max_range', '5'
    UNION ALL SELECT 24065, 'creature_weapon', 'object/weapon/melee/polearm/shared_polearm_vibro_axe.iff'
    UNION ALL SELECT 24065, 'creature_humanoid', '1'
    UNION ALL SELECT 24065, 'creature_is_aggressive', '0'
    UNION ALL SELECT 24065, 'creature_is_roaming', '0'
    UNION ALL SELECT 24065, 'creature_group_assist', '0'
    UNION ALL SELECT 24065, 'creature_respawn_delay', '0'
    UNION ALL SELECT 24065, 'killer', '1'
    UNION ALL SELECT 24065, 'stalking', '0'
    UNION ALL SELECT 24066, 'creature_health', '11300'
    UNION ALL SELECT 24066, 'creature_action', '11300'
    UNION ALL SELECT 24066, 'creature_mind', '11300'
    UNION ALL SELECT 24066, 'creature_constitution', '11300'
    UNION ALL SELECT 24066, 'creature_focus', '11300'
    UNION ALL SELECT 24066, 'creature_quickness', '11300'
    UNION ALL SELECT 24066, 'creature_stamina', '11300'
    UNION ALL SELECT 24066, 'creature_strength', '11300'
    UNION ALL SELECT 24066, 'creature_willpower', '11300'
    UNION ALL SELECT 24066, 'creature_ham_min', '10200'
    UNION ALL SELECT 24066, 'creature_ham_max', '12400'
    UNION ALL SELECT 24066, 'creature_damage_min', '315'
    UNION ALL SELECT 24066, 'creature_damage_max', '335'
    UNION ALL SELECT 24066, 'creature_tohit', '55'
    UNION ALL SELECT 24066, 'creature_xp', '5448'
    UNION ALL SELECT 24066, 'creature_damage_max_range', '35'
    UNION ALL SELECT 24066, 'creature_weapon', 'object/weapon/ranged/pistol/shared_pistol_dl44.iff'
    UNION ALL SELECT 24066, 'creature_humanoid', '1'
    UNION ALL SELECT 24066, 'creature_is_aggressive', '0'
    UNION ALL SELECT 24066, 'creature_is_roaming', '0'
    UNION ALL SELECT 24066, 'creature_group_assist', '0'
    UNION ALL SELECT 24066, 'creature_respawn_delay', '0'
    UNION ALL SELECT 24066, 'killer', '1'
    UNION ALL SELECT 24066, 'stalking', '0'
    UNION ALL SELECT 24067, 'creature_health', '11300'
    UNION ALL SELECT 24067, 'creature_action', '11300'
    UNION ALL SELECT 24067, 'creature_mind', '11300'
    UNION ALL SELECT 24067, 'creature_constitution', '11300'
    UNION ALL SELECT 24067, 'creature_focus', '11300'
    UNION ALL SELECT 24067, 'creature_quickness', '11300'
    UNION ALL SELECT 24067, 'creature_stamina', '11300'
    UNION ALL SELECT 24067, 'creature_strength', '11300'
    UNION ALL SELECT 24067, 'creature_willpower', '11300'
    UNION ALL SELECT 24067, 'creature_ham_min', '10200'
    UNION ALL SELECT 24067, 'creature_ham_max', '12400'
    UNION ALL SELECT 24067, 'creature_damage_min', '315'
    UNION ALL SELECT 24067, 'creature_damage_max', '335'
    UNION ALL SELECT 24067, 'creature_tohit', '55'
    UNION ALL SELECT 24067, 'creature_xp', '5448'
    UNION ALL SELECT 24067, 'creature_damage_max_range', '35'
    UNION ALL SELECT 24067, 'creature_weapon', 'object/weapon/ranged/pistol/shared_pistol_dh17.iff'
    UNION ALL SELECT 24067, 'creature_humanoid', '1'
    UNION ALL SELECT 24067, 'creature_is_aggressive', '0'
    UNION ALL SELECT 24067, 'creature_is_roaming', '0'
    UNION ALL SELECT 24067, 'creature_group_assist', '0'
    UNION ALL SELECT 24067, 'creature_respawn_delay', '0'
    UNION ALL SELECT 24067, 'killer', '1'
    UNION ALL SELECT 24067, 'stalking', '0'
    UNION ALL SELECT 24068, 'creature_health', '11300'
    UNION ALL SELECT 24068, 'creature_action', '11300'
    UNION ALL SELECT 24068, 'creature_mind', '11300'
    UNION ALL SELECT 24068, 'creature_constitution', '11300'
    UNION ALL SELECT 24068, 'creature_focus', '11300'
    UNION ALL SELECT 24068, 'creature_quickness', '11300'
    UNION ALL SELECT 24068, 'creature_stamina', '11300'
    UNION ALL SELECT 24068, 'creature_strength', '11300'
    UNION ALL SELECT 24068, 'creature_willpower', '11300'
    UNION ALL SELECT 24068, 'creature_ham_min', '10200'
    UNION ALL SELECT 24068, 'creature_ham_max', '12400'
    UNION ALL SELECT 24068, 'creature_damage_min', '315'
    UNION ALL SELECT 24068, 'creature_damage_max', '335'
    UNION ALL SELECT 24068, 'creature_tohit', '55'
    UNION ALL SELECT 24068, 'creature_xp', '5448'
    UNION ALL SELECT 24068, 'creature_damage_max_range', '50'
    UNION ALL SELECT 24068, 'creature_weapon', 'object/weapon/ranged/carbine/shared_carbine_e11.iff'
    UNION ALL SELECT 24068, 'creature_humanoid', '1'
    UNION ALL SELECT 24068, 'creature_is_aggressive', '0'
    UNION ALL SELECT 24068, 'creature_is_roaming', '0'
    UNION ALL SELECT 24068, 'creature_group_assist', '0'
    UNION ALL SELECT 24068, 'creature_respawn_delay', '0'
    UNION ALL SELECT 24068, 'killer', '1'
    UNION ALL SELECT 24068, 'stalking', '0'
    UNION ALL SELECT 24069, 'creature_health', '11300'
    UNION ALL SELECT 24069, 'creature_action', '11300'
    UNION ALL SELECT 24069, 'creature_mind', '11300'
    UNION ALL SELECT 24069, 'creature_constitution', '11300'
    UNION ALL SELECT 24069, 'creature_focus', '11300'
    UNION ALL SELECT 24069, 'creature_quickness', '11300'
    UNION ALL SELECT 24069, 'creature_stamina', '11300'
    UNION ALL SELECT 24069, 'creature_strength', '11300'
    UNION ALL SELECT 24069, 'creature_willpower', '11300'
    UNION ALL SELECT 24069, 'creature_ham_min', '10200'
    UNION ALL SELECT 24069, 'creature_ham_max', '12400'
    UNION ALL SELECT 24069, 'creature_damage_min', '315'
    UNION ALL SELECT 24069, 'creature_damage_max', '335'
    UNION ALL SELECT 24069, 'creature_tohit', '55'
    UNION ALL SELECT 24069, 'creature_xp', '5448'
    UNION ALL SELECT 24069, 'creature_damage_max_range', '64'
    UNION ALL SELECT 24069, 'creature_weapon', 'object/weapon/ranged/rifle/shared_rifle_t21.iff'
    UNION ALL SELECT 24069, 'creature_humanoid', '1'
    UNION ALL SELECT 24069, 'creature_is_aggressive', '0'
    UNION ALL SELECT 24069, 'creature_is_roaming', '0'
    UNION ALL SELECT 24069, 'creature_group_assist', '0'
    UNION ALL SELECT 24069, 'creature_respawn_delay', '0'
    UNION ALL SELECT 24069, 'killer', '1'
    UNION ALL SELECT 24069, 'stalking', '0'
    UNION ALL SELECT 24070, 'creature_health', '11300'
    UNION ALL SELECT 24070, 'creature_action', '11300'
    UNION ALL SELECT 24070, 'creature_mind', '11300'
    UNION ALL SELECT 24070, 'creature_constitution', '11300'
    UNION ALL SELECT 24070, 'creature_focus', '11300'
    UNION ALL SELECT 24070, 'creature_quickness', '11300'
    UNION ALL SELECT 24070, 'creature_stamina', '11300'
    UNION ALL SELECT 24070, 'creature_strength', '11300'
    UNION ALL SELECT 24070, 'creature_willpower', '11300'
    UNION ALL SELECT 24070, 'creature_ham_min', '10200'
    UNION ALL SELECT 24070, 'creature_ham_max', '12400'
    UNION ALL SELECT 24070, 'creature_damage_min', '315'
    UNION ALL SELECT 24070, 'creature_damage_max', '335'
    UNION ALL SELECT 24070, 'creature_tohit', '55'
    UNION ALL SELECT 24070, 'creature_xp', '5448'
    UNION ALL SELECT 24070, 'creature_damage_max_range', '5'
    UNION ALL SELECT 24070, 'creature_weapon', 'object/weapon/melee/polearm/shared_polearm_vibro_axe.iff'
    UNION ALL SELECT 24070, 'creature_humanoid', '1'
    UNION ALL SELECT 24070, 'creature_is_aggressive', '0'
    UNION ALL SELECT 24070, 'creature_is_roaming', '0'
    UNION ALL SELECT 24070, 'creature_group_assist', '0'
    UNION ALL SELECT 24070, 'creature_respawn_delay', '0'
    UNION ALL SELECT 24070, 'killer', '1'
    UNION ALL SELECT 24070, 'stalking', '0'
    UNION ALL SELECT 24900, 'creature_health', '3000'
    UNION ALL SELECT 24900, 'creature_action', '3000'
    UNION ALL SELECT 24900, 'creature_mind', '3000'
    UNION ALL SELECT 24900, 'creature_ham_min', '3000'
    UNION ALL SELECT 24900, 'creature_ham_max', '3000'
    UNION ALL SELECT 24900, 'creature_is_aggressive', '0'
    UNION ALL SELECT 24900, 'creature_is_roaming', '0'
    UNION ALL SELECT 24900, 'creature_respawn_delay', '0'
    UNION ALL SELECT 24900, 'creature_xp', '0'
    UNION ALL SELECT 24901, 'creature_health', '3000'
    UNION ALL SELECT 24901, 'creature_action', '3000'
    UNION ALL SELECT 24901, 'creature_mind', '3000'
    UNION ALL SELECT 24901, 'creature_ham_min', '3000'
    UNION ALL SELECT 24901, 'creature_ham_max', '3000'
    UNION ALL SELECT 24901, 'creature_is_aggressive', '0'
    UNION ALL SELECT 24901, 'creature_is_roaming', '0'
    UNION ALL SELECT 24901, 'creature_respawn_delay', '0'
    UNION ALL SELECT 24901, 'creature_xp', '0'
  ) v JOIN attributes a ON a.name = CONVERT(v.name USING utf8) COLLATE utf8_general_ci;

CREATE TABLE IF NOT EXISTS bounty_marks (
  npc_id BIGINT UNSIGNED NOT NULL PRIMARY KEY
) ENGINE=InnoDB DEFAULT CHARSET=utf8;
INSERT IGNORE INTO bounty_marks (npc_id) VALUES
  (24001),
  (24002),
  (24003),
  (24004),
  (24005),
  (24006),
  (24007),
  (24008),
  (24009),
  (24010),
  (24011),
  (24012),
  (24013),
  (24014),
  (24015),
  (24016),
  (24017),
  (24018),
  (24019),
  (24020),
  (24021),
  (24022),
  (24023),
  (24024),
  (24025),
  (24026),
  (24027),
  (24028),
  (24029),
  (24030),
  (24031),
  (24032),
  (24033),
  (24034),
  (24035),
  (24036),
  (24037),
  (24038),
  (24039),
  (24040),
  (24041),
  (24042),
  (24043),
  (24044),
  (24045),
  (24046),
  (24047),
  (24048),
  (24049),
  (24050),
  (24051),
  (24052),
  (24053),
  (24054),
  (24055),
  (24056),
  (24057),
  (24058),
  (24059),
  (24060),
  (24061),
  (24062),
  (24063),
  (24064),
  (24065),
  (24066),
  (24067),
  (24068),
  (24069),
  (24070);

-- What is known about the mark of whoever has a bounty; the mission itself is in character_missions. All times are seconds since 1970.
CREATE TABLE IF NOT EXISTS character_bounties (
  character_id BIGINT UNSIGNED NOT NULL PRIMARY KEY,
  tier TINYINT UNSIGNED NOT NULL,
  moves TINYINT(1) NOT NULL DEFAULT 0,
  model VARCHAR(255) NOT NULL,
  npc_id BIGINT UNSIGNED NOT NULL,
  target_player BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT 'not used yet: a player as the mark',
  signature TINYINT(1) NOT NULL DEFAULT 0 COMMENT 'has been to an informant',
  planet_id TINYINT UNSIGNED NOT NULL,
  from_x DOUBLE NOT NULL DEFAULT 0, from_z DOUBLE NOT NULL DEFAULT 0,
  leaves BIGINT NOT NULL DEFAULT 0 COMMENT 'when it runs; 0: it stays, or nobody has found it yet',
  turn_x DOUBLE NOT NULL DEFAULT 0, turn_z DOUBLE NOT NULL DEFAULT 0,
  goal_x DOUBLE NOT NULL DEFAULT 0, goal_z DOUBLE NOT NULL DEFAULT 0,
  gone BIGINT NOT NULL DEFAULT 0 COMMENT 'when it leaves the planet',
  found TINYINT(1) NOT NULL DEFAULT 0,
  hides TINYINT(1) NOT NULL DEFAULT 0 COMMENT 'it stays at place_x, place_z',
  place_x DOUBLE NOT NULL DEFAULT 0, place_z DOUBLE NOT NULL DEFAULT 0,
  probe_due BIGINT NOT NULL DEFAULT 0, probe_lost TINYINT(1) NOT NULL DEFAULT 0,
  seeker_due BIGINT NOT NULL DEFAULT 0, seeker_lost TINYINT(1) NOT NULL DEFAULT 0,
  seeker_stays TINYINT(1) NOT NULL DEFAULT 0, seeker_first TINYINT(1) NOT NULL DEFAULT 1, seeker_left SMALLINT NOT NULL DEFAULT 0
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

-- The informants ("spynet operatives"), where a hunter of October 2004 listed them.
INSERT IGNORE INTO attributes (name, internal, attribute_internal_description) VALUES
  ('informant', 1, 'Tells bounty hunters about their marks: 1 for novices, 2 for Investigation I and II, 3 for the others');
INSERT IGNORE INTO persistent_npcs (id, parentId, family, type, firstName, lastName, posture, moodId, state, cl, faction, oX, oY, oZ, oW, x, y, z, planet_id, stf_variable_id, stf_file_id, scale) VALUES
  (47513160001, 0, 2, 'object/mobile/shared_dressed_noble_bothan_female_01.iff', NULL, NULL, 0, 0, 0, 1, 1, 0, 0.0000, 0, 1.0000, -5559.0, 23.4, -6220.0, 0, 'spynet_operative', 'mob/creature_names', 1),
  (47513160003, 0, 2, 'object/mobile/shared_dressed_noble_bothan_male_01.iff', 'Opew', NULL, 0, 0, 0, 1, 1, 0, 0.9816, 0, -0.1908, 6871.0, 315.0, -5752.0, 0, 'spynet_operative', 'mob/creature_names', 1),
  (47513160005, 1154127, 2, 'object/mobile/shared_dressed_commoner_tatooine_rodian_female_02.iff', NULL, NULL, 0, 0, 0, 1, 1, 0, 0.9848, 0, -0.1736, 0.1, -4.0, 8.0, 8, 'spynet_operative', 'mob/creature_names', 1),
  (47513160007, 1134569, 2, 'object/mobile/shared_dressed_eisley_officer_bothan_male_01.iff', NULL, NULL, 0, 0, 0, 1, 1, 0, 0.7431, 0, 0.6691, -31.4, -0.9, 19.4, 8, 'spynet_operative', 'mob/creature_names', 1),
  (47513160009, 1076962, 2, 'object/mobile/shared_dressed_criminal_thug_human_male_01.iff', 'Nachelamov Ethiakive (a bodyguard)', NULL, 0, 0, 0, 1, 1, 0, 0.4067, 0, 0.9135, 8.5, -0.3, -12.1, 8, 'spynet_operative', 'mob/creature_names', 1),
  (47513160011, 0, 2, 'object/mobile/shared_dressed_commoner_naboo_bothan_male_01.iff', NULL, NULL, 0, 0, 0, 1, 1, 0, 0.9763, 0, 0.2164, 265.0, 6.0, -2974.0, 7, 'spynet_operative', 'mob/creature_names', 1),
  (47513160013, 0, 2, 'object/mobile/shared_dressed_commoner_naboo_bothan_female_01.iff', NULL, NULL, 0, 0, 0, 1, 1, 0, 0.0175, 0, 0.9998, 255.0, 6.0, -3024.0, 7, 'spynet_operative', 'mob/creature_names', 1),
  (47513160015, 0, 2, 'object/mobile/shared_dressed_eisley_officer_bothan_female_01.iff', NULL, NULL, 0, 0, 0, 1, 1, 0, 0.9990, 0, -0.0436, 682.0, 13.8, -3219.0, 7, 'spynet_operative', 'mob/creature_names', 1),
  (47513160017, 0, 2, 'object/mobile/shared_dressed_noble_bothan_female_01.iff', NULL, NULL, 0, 0, 0, 1, 1, 0, 0.6626, 0, 0.7490, 4529.0, 2.0, 5371.0, 7, 'spynet_operative', 'mob/creature_names', 1),
  (47513160019, 0, 2, 'object/mobile/shared_dressed_commoner_naboo_human_male_03.iff', NULL, NULL, 0, 0, 0, 1, 1, 0, 0.4695, 0, 0.8829, 5102.0, 80.0, 5654.0, 6, 'spynet_operative', 'mob/creature_names', 1),
  (47513160021, 0, 2, 'object/mobile/shared_dressed_commoner_naboo_twilek_male_01.iff', NULL, NULL, 0, 0, 0, 1, 1, 0, 0.0872, 0, -0.9962, 4721.0, 4.2, -4614.0, 5, 'spynet_operative', 'mob/creature_names', 1),
  (47513160023, 0, 2, 'object/mobile/shared_dressed_commoner_naboo_human_female_05.iff', NULL, NULL, 0, 0, 0, 1, 1, 0, 0.9272, 0, 0.3746, 4999.0, -192.0, 6822.0, 5, 'spynet_operative', 'mob/creature_names', 1),
  (47513160025, 64, 2, 'object/mobile/shared_dressed_commoner_tatooine_sullustan_male_02.iff', NULL, NULL, 0, 0, 0, 1, 1, 0, 0.6626, 0, 0.7490, -6.3, -0.9, 7.9, 5, 'spynet_operative', 'mob/creature_names', 1),
  (47513160027, 0, 2, 'object/mobile/shared_dressed_commoner_naboo_zabrak_male_02.iff', NULL, NULL, 0, 0, 0, 1, 1, 0, 0.6088, 0, 0.7934, 5009.0, -192.0, 6652.0, 5, 'spynet_operative', 'mob/creature_names', 1),
  (47513160029, 0, 2, 'object/mobile/shared_dressed_criminal_thug_bothan_female_01.iff', NULL, NULL, 0, 0, 0, 1, 1, 0, 0.4147, 0, -0.9100, 5277.0, -192.0, 6560.0, 5, 'spynet_operative', 'mob/creature_names', 1),
  (47513160031, 0, 2, 'object/mobile/shared_dressed_criminal_thug_bothan_male_01.iff', NULL, NULL, 0, 0, 0, 1, 1, 0, 0.0000, 0, 1.0000, -6239.0, 120.0, 940.0, 2, 'spynet_operative', 'mob/creature_names', 1),
  (47513160033, 0, 2, 'object/mobile/shared_dressed_commoner_naboo_bothan_female_01.iff', NULL, NULL, 0, 0, 0, 1, 1, 0, 0.1822, 0, 0.9833, -68.0, 18.0, -1565.0, 2, 'spynet_operative', 'mob/creature_names', 1),
  (47513160035, 0, 2, 'object/mobile/shared_dressed_commoner_naboo_bothan_male_02.iff', NULL, NULL, 0, 0, 0, 1, 1, 0, 0.9954, 0, 0.0958, 6775.0, 315.0, -5487.0, 0, 'spynet_operative', 'mob/creature_names', 1),
  (47513160037, 0, 2, 'object/mobile/shared_dressed_commoner_naboo_bothan_male_01.iff', NULL, NULL, 0, 0, 0, 1, 1, 0, 0.9636, 0, -0.2672, 6876.0, 330.0, -5466.0, 0, 'spynet_operative', 'mob/creature_names', 1),
  (47513160039, 1154123, 2, 'object/mobile/shared_dressed_commoner_tatooine_sullustan_male_02.iff', NULL, NULL, 0, 0, 0, 1, 1, 0, 0.8192, 0, -0.5736, 2.0, 1.0, 9.1, 8, 'spynet_operative', 'mob/creature_names', 1),
  (47513160041, 0, 2, 'object/mobile/shared_dressed_criminal_thug_bothan_female_01.iff', NULL, NULL, 0, 0, 0, 1, 1, 0, 0.9171, 0, 0.3987, -2879.0, 5.0, 2555.0, 8, 'spynet_operative', 'mob/creature_names', 1),
  (47513160043, 0, 2, 'object/mobile/shared_dressed_commoner_naboo_bothan_female_02.iff', NULL, NULL, 0, 0, 0, 1, 1, 0, 0.9205, 0, -0.3907, -5284.0, 9.1, 2676.0, 8, 'spynet_operative', 'mob/creature_names', 1),
  (47513160045, 0, 2, 'object/mobile/shared_dressed_noble_bothan_male_01.iff', NULL, NULL, 0, 0, 0, 1, 1, 0, 0.9563, 0, 0.2924, -5205.0, 75.0, -6503.0, 8, 'spynet_operative', 'mob/creature_names', 1),
  (47513160047, 0, 2, 'object/mobile/shared_dressed_commoner_naboo_human_female_05.iff', NULL, NULL, 0, 0, 0, 1, 1, 0, 0.2840, 0, 0.9588, -685.0, 8.0, -6731.0, 8, 'spynet_operative', 'mob/creature_names', 1),
  (47513160049, 0, 2, 'object/mobile/shared_dressed_commoner_naboo_bothan_male_02.iff', NULL, NULL, 0, 0, 0, 1, 1, 0, 0.1305, 0, -0.9914, -703.0, 8.0, -6734.0, 8, 'spynet_operative', 'mob/creature_names', 1),
  (47513160051, 0, 2, 'object/mobile/shared_dressed_commoner_naboo_bothan_female_02.iff', NULL, NULL, 0, 0, 0, 1, 1, 0, 0.8746, 0, 0.4848, 147.0, 6.0, -2812.0, 7, 'spynet_operative', 'mob/creature_names', 1),
  (47513160053, 0, 2, 'object/mobile/shared_dressed_commoner_naboo_twilek_female_02.iff', NULL, NULL, 0, 0, 0, 1, 1, 0, 0.9367, 0, -0.3502, 203.0, 6.0, -2979.0, 7, 'spynet_operative', 'mob/creature_names', 1),
  (47513160055, 0, 2, 'object/mobile/shared_dressed_commoner_naboo_twilek_female_02.iff', NULL, NULL, 0, 0, 0, 1, 1, 0, 0.9962, 0, 0.0872, 258.0, 6.0, -3008.0, 7, 'spynet_operative', 'mob/creature_names', 1),
  (47513160057, 0, 2, 'object/mobile/shared_dressed_commoner_tatooine_rodian_female_02.iff', NULL, NULL, 0, 0, 0, 1, 1, 0, 0.8660, 0, 0.5000, 4542.0, 2.0, 5329.0, 7, 'spynet_operative', 'mob/creature_names', 1),
  (47513160059, 0, 2, 'object/mobile/shared_dressed_commoner_tatooine_rodian_female_02.iff', NULL, NULL, 0, 0, 0, 1, 1, 0, 0.5878, 0, -0.8090, 5332.0, 327.0, -1568.0, 5, 'spynet_operative', 'mob/creature_names', 1),
  (47513160061, 0, 2, 'object/mobile/shared_dressed_noble_bothan_female_01.iff', NULL, NULL, 0, 0, 0, 1, 1, 0, 0.4540, 0, -0.8910, 4980.0, 360.0, -1489.0, 5, 'spynet_operative', 'mob/creature_names', 1),
  (47513160063, 0, 2, 'object/mobile/shared_dressed_eisley_officer_bothan_male_01.iff', 'Kaskavir (an information broker)', NULL, 0, 0, 0, 1, 1, 0, 0.9890, 0, 0.1478, 4923.0, 360.0, -1411.0, 5, 'spynet_operative', 'mob/creature_names', 1),
  (47513160065, 0, 2, 'object/mobile/shared_dressed_commoner_naboo_human_male_03.iff', NULL, NULL, 0, 0, 0, 1, 1, 0, 0.8526, 0, 0.5225, 4757.0, 330.0, -1358.0, 5, 'spynet_operative', 'mob/creature_names', 1),
  (47513160067, 0, 2, 'object/mobile/shared_dressed_commoner_naboo_twilek_male_01.iff', NULL, NULL, 0, 0, 0, 1, 1, 0, 0.2756, 0, 0.9613, 4688.0, 330.0, -1342.0, 5, 'spynet_operative', 'mob/creature_names', 1),
  (47513160069, 0, 2, 'object/mobile/shared_dressed_eisley_officer_bothan_female_01.iff', NULL, NULL, 0, 0, 0, 1, 1, 0, 0.3827, 0, -0.9239, -5548.0, -150.0, -13.0, 5, 'spynet_operative', 'mob/creature_names', 1),
  (47513160071, 0, 2, 'object/mobile/shared_dressed_eisley_officer_bothan_female_01.iff', NULL, NULL, 0, 0, 0, 1, 1, 0, 0.4147, 0, -0.9100, -5476.0, -150.0, -76.0, 5, 'spynet_operative', 'mob/creature_names', 1),
  (47513160073, 0, 2, 'object/mobile/shared_dressed_commoner_naboo_zabrak_male_02.iff', NULL, NULL, 0, 0, 0, 1, 1, 0, 0.6820, 0, -0.7314, 4638.0, 4.2, -4643.0, 5, 'spynet_operative', 'mob/creature_names', 1),
  (47513160075, 111, 2, 'object/mobile/shared_dressed_commoner_naboo_human_female_05.iff', NULL, NULL, 0, 0, 0, 1, 1, 0, 0.0000, 0, 1.0000, -2.6, -0.9, 5.9, 5, 'spynet_operative', 'mob/creature_names', 1),
  (47513160077, 0, 2, 'object/mobile/shared_dressed_eisley_officer_bothan_male_01.iff', NULL, NULL, 0, 0, 0, 1, 1, 0, 0.8434, 0, 0.5373, 1279.0, 13.0, 2858.0, 5, 'spynet_operative', 'mob/creature_names', 1),
  (47513160079, 0, 2, 'object/mobile/shared_dressed_commoner_tatooine_rodian_male_01.iff', NULL, NULL, 0, 0, 0, 1, 1, 0, 0.6884, 0, -0.7254, 5410.0, -192.0, 6672.0, 5, 'spynet_operative', 'mob/creature_names', 1),
  (47513160081, 0, 2, 'object/mobile/shared_dressed_commoner_naboo_bothan_male_01.iff', NULL, NULL, 0, 0, 0, 1, 1, 0, 0.5878, 0, -0.8090, 5075.0, -192.0, 6784.0, 5, 'spynet_operative', 'mob/creature_names', 1),
  (47513160083, 0, 2, 'object/mobile/shared_dressed_eisley_officer_bothan_male_01.iff', NULL, NULL, 0, 0, 0, 1, 1, 0, 0.9063, 0, -0.4226, 5261.0, -192.0, 6793.0, 5, 'spynet_operative', 'mob/creature_names', 1),
  (47513160085, 0, 2, 'object/mobile/shared_dressed_eisley_officer_bothan_female_01.iff', NULL, NULL, 0, 0, 0, 1, 1, 0, 0.2504, 0, 0.9681, 5081.0, -192.0, 6591.0, 5, 'spynet_operative', 'mob/creature_names', 1),
  (47513160087, 0, 2, 'object/mobile/shared_dressed_commoner_naboo_twilek_female_02.iff', NULL, NULL, 0, 0, 0, 1, 1, 0, 0.9914, 0, 0.1305, -29.0, 28.0, -4818.0, 0, 'spynet_operative', 'mob/creature_names', 1),
  (47513160089, 0, 2, 'object/mobile/shared_dressed_criminal_thug_bothan_male_01.iff', NULL, NULL, 0, 0, 0, 1, 1, 0, 0.2588, 0, -0.9659, -86.0, 28.0, -4829.0, 0, 'spynet_operative', 'mob/creature_names', 1),
  (47513160091, 0, 2, 'object/mobile/shared_dressed_eisley_officer_bothan_male_01.iff', NULL, NULL, 0, 0, 0, 1, 1, 0, 0.8039, 0, -0.5948, -171.0, 28.0, -4443.0, 0, 'spynet_operative', 'mob/creature_names', 1),
  (47513160093, 0, 2, 'object/mobile/shared_dressed_commoner_tatooine_sullustan_male_02.iff', NULL, NULL, 0, 0, 0, 1, 1, 0, 0.9636, 0, -0.2672, -172.0, 28.0, -4410.0, 0, 'spynet_operative', 'mob/creature_names', 1),
  (47513160095, 0, 2, 'object/mobile/shared_dressed_noble_bothan_male_01.iff', NULL, NULL, 0, 0, 0, 1, 1, 0, 0.7716, 0, -0.6361, -212.0, 28.0, -4465.0, 0, 'spynet_operative', 'mob/creature_names', 1),
  (47513160097, 0, 2, 'object/mobile/shared_dressed_criminal_thug_bothan_male_01.iff', NULL, NULL, 0, 0, 0, 1, 1, 0, 0.9483, 0, -0.3173, -250.0, 28.0, -4430.0, 0, 'spynet_operative', 'mob/creature_names', 1),
  (47513160099, 0, 2, 'object/mobile/shared_dressed_noble_bothan_male_01.iff', NULL, NULL, 0, 0, 0, 1, 1, 0, 0.2334, 0, 0.9724, -428.0, 28.0, -4751.0, 0, 'spynet_operative', 'mob/creature_names', 1),
  (47513160101, 0, 2, 'object/mobile/shared_dressed_commoner_naboo_twilek_female_02.iff', NULL, NULL, 0, 0, 0, 1, 1, 0, 0.5664, 0, 0.8241, -477.0, 28.0, -4553.0, 0, 'spynet_operative', 'mob/creature_names', 1),
  (47513160103, 0, 2, 'object/mobile/shared_dressed_commoner_naboo_twilek_female_02.iff', NULL, NULL, 0, 0, 0, 1, 1, 0, 0.8339, 0, 0.5519, -566.0, 28.0, -4361.0, 0, 'spynet_operative', 'mob/creature_names', 1),
  (47513160105, 0, 2, 'object/mobile/shared_dressed_commoner_naboo_bothan_male_02.iff', NULL, NULL, 0, 0, 0, 1, 1, 0, 0.8526, 0, 0.5225, -508.0, 28.0, -4367.0, 0, 'spynet_operative', 'mob/creature_names', 1),
  (47513160107, 0, 2, 'object/mobile/shared_dressed_commoner_naboo_bothan_male_02.iff', NULL, NULL, 0, 0, 0, 1, 1, 0, 0.9914, 0, 0.1305, -359.0, 28.0, -4210.0, 0, 'spynet_operative', 'mob/creature_names', 1),
  (47513160109, 0, 2, 'object/mobile/shared_dressed_eisley_officer_bothan_male_01.iff', NULL, NULL, 0, 0, 0, 1, 1, 0, 1.0000, 0, 0.0087, -293.0, 28.0, -4251.0, 0, 'spynet_operative', 'mob/creature_names', 1),
  (47513160111, 0, 2, 'object/mobile/shared_dressed_eisley_officer_bothan_male_01.iff', NULL, NULL, 0, 0, 0, 1, 1, 0, 0.9063, 0, 0.4226, -184.0, 28.0, -4342.0, 0, 'spynet_operative', 'mob/creature_names', 1),
  (47513160113, 0, 2, 'object/mobile/shared_dressed_commoner_naboo_twilek_male_01.iff', NULL, NULL, 0, 0, 0, 1, 1, 0, 0.3338, 0, -0.9426, 6687.0, 314.7, -5594.0, 0, 'spynet_operative', 'mob/creature_names', 1),
  (47513160115, 0, 2, 'object/mobile/shared_dressed_noble_bothan_male_01.iff', NULL, NULL, 0, 0, 0, 1, 1, 0, 0.5592, 0, 0.8290, 6733.0, 314.7, -5609.0, 0, 'spynet_operative', 'mob/creature_names', 1),
  (47513160117, 0, 2, 'object/mobile/shared_dressed_commoner_naboo_bothan_female_01.iff', 'Edo Ikelv', NULL, 0, 0, 0, 1, 1, 0, 0.9588, 0, -0.2840, 6832.0, 315.0, -5545.0, 0, 'spynet_operative', 'mob/creature_names', 1),
  (47513160119, 0, 2, 'object/mobile/shared_dressed_eisley_officer_bothan_female_01.iff', NULL, NULL, 0, 0, 0, 1, 1, 0, 0.8480, 0, -0.5299, 6901.0, 330.0, -5606.0, 0, 'spynet_operative', 'mob/creature_names', 1),
  (47513160121, 3375357, 2, 'object/mobile/shared_dressed_noble_bothan_female_01.iff', NULL, NULL, 0, 0, 0, 1, 1, 0, 0.8192, 0, -0.5736, 20.5, -0.9, 21.9, 0, 'spynet_operative', 'mob/creature_names', 1),
  (47513160123, 0, 2, 'object/mobile/shared_dressed_eisley_officer_bothan_male_01.iff', NULL, NULL, 0, 0, 0, 1, 1, 0, 0.4067, 0, 0.9135, 3100.0, 300.0, 5224.0, 0, 'spynet_operative', 'mob/creature_names', 1),
  (47513160125, 0, 2, 'object/mobile/shared_dressed_eisley_officer_bothan_female_01.iff', NULL, NULL, 0, 0, 0, 1, 1, 0, 0.3502, 0, 0.9367, 3123.0, 300.0, 5188.0, 0, 'spynet_operative', 'mob/creature_names', 1),
  (47513160127, 0, 2, 'object/mobile/shared_dressed_criminal_thug_bothan_male_01.iff', NULL, NULL, 0, 0, 0, 1, 1, 0, 0.1908, 0, 0.9816, 3144.0, 300.0, 5148.0, 0, 'spynet_operative', 'mob/creature_names', 1),
  (47513160129, 0, 2, 'object/mobile/shared_dressed_eisley_officer_bothan_male_01.iff', NULL, NULL, 0, 0, 0, 1, 1, 0, 0.0698, 0, 0.9976, 3165.0, 295.7, 5077.0, 0, 'spynet_operative', 'mob/creature_names', 1),
  (47513160131, 0, 2, 'object/mobile/shared_dressed_commoner_naboo_human_female_05.iff', NULL, NULL, 0, 0, 0, 1, 1, 0, 0.2079, 0, 0.9781, 3078.0, 280.0, 5014.0, 0, 'spynet_operative', 'mob/creature_names', 1),
  (47513160133, 0, 2, 'object/mobile/shared_dressed_commoner_naboo_zabrak_female_01.iff', NULL, NULL, 0, 0, 0, 1, 1, 0, 0.9986, 0, -0.0523, 3210.0, 300.0, 5440.0, 0, 'spynet_operative', 'mob/creature_names', 1),
  (47513160135, 0, 2, 'object/mobile/shared_dressed_noble_bothan_female_01.iff', NULL, NULL, 0, 0, 0, 1, 1, 0, 0.1822, 0, -0.9833, 3311.0, 300.0, 5386.0, 0, 'spynet_operative', 'mob/creature_names', 1),
  (47513160137, 0, 2, 'object/mobile/shared_dressed_commoner_naboo_bothan_female_02.iff', NULL, NULL, 0, 0, 0, 1, 1, 0, 0.8480, 0, 0.5299, 3293.0, 300.0, 5401.0, 0, 'spynet_operative', 'mob/creature_names', 1),
  (47513160139, 0, 2, 'object/mobile/shared_dressed_eisley_officer_bothan_female_01.iff', NULL, NULL, 0, 0, 0, 1, 1, 0, 0.9799, 0, -0.1994, 3297.0, 308.0, 5514.0, 0, 'spynet_operative', 'mob/creature_names', 1),
  (47513160141, 0, 2, 'object/mobile/shared_dressed_commoner_naboo_zabrak_male_02.iff', NULL, NULL, 0, 0, 0, 1, 1, 0, 0.7009, 0, 0.7133, -3563.0, 86.0, 3138.0, 0, 'spynet_operative', 'mob/creature_names', 1),
  (47513160143, 0, 2, 'object/mobile/shared_dressed_commoner_tatooine_rodian_female_02.iff', NULL, NULL, 0, 0, 0, 1, 1, 0, 0.7880, 0, 0.6157, -3571.0, 86.0, 3176.0, 0, 'spynet_operative', 'mob/creature_names', 1),
  (47513160145, 0, 2, 'object/mobile/shared_dressed_commoner_tatooine_rodian_female_02.iff', NULL, NULL, 0, 0, 0, 1, 1, 0, 0.7373, 0, 0.6756, -3574.0, 86.0, 3154.0, 0, 'spynet_operative', 'mob/creature_names', 1),
  (47513160147, 0, 2, 'object/mobile/shared_dressed_criminal_thug_bothan_female_01.iff', NULL, NULL, 0, 0, 0, 1, 1, 0, 0.7660, 0, 0.6428, -3604.0, 86.0, 3172.0, 0, 'spynet_operative', 'mob/creature_names', 1),
  (47513160149, 0, 2, 'object/mobile/shared_dressed_commoner_old_human_male_01.iff', NULL, NULL, 0, 0, 0, 1, 1, 0, 0.7071, 0, 0.7071, -3665.0, 86.0, 3139.0, 0, 'spynet_operative', 'mob/creature_names', 1),
  (47513160151, 0, 2, 'object/mobile/shared_dressed_commoner_naboo_zabrak_male_02.iff', NULL, NULL, 0, 0, 0, 1, 1, 0, 0.9848, 0, -0.1736, -3375.0, 86.0, 3281.0, 0, 'spynet_operative', 'mob/creature_names', 1),
  (47513160153, 0, 2, 'object/mobile/shared_dressed_commoner_naboo_twilek_male_01.iff', NULL, NULL, 0, 0, 0, 1, 1, 0, 0.9816, 0, -0.1908, -3358.0, 86.0, 3307.0, 0, 'spynet_operative', 'mob/creature_names', 1),
  (47513160155, 0, 2, 'object/mobile/shared_dressed_criminal_thug_bothan_female_01.iff', NULL, NULL, 0, 0, 0, 1, 1, 0, 0.9063, 0, -0.4226, -3315.0, 86.0, 3234.0, 0, 'spynet_operative', 'mob/creature_names', 1),
  (47513160157, 0, 2, 'object/mobile/shared_dressed_criminal_thug_bothan_male_01.iff', NULL, NULL, 0, 0, 0, 1, 1, 0, 0.6820, 0, 0.7314, -3386.0, 85.6, 3184.0, 0, 'spynet_operative', 'mob/creature_names', 1),
  (47513160159, 0, 2, 'object/mobile/shared_dressed_commoner_naboo_twilek_male_01.iff', NULL, NULL, 0, 0, 0, 1, 1, 0, 0.9945, 0, 0.1045, -3444.0, 78.0, 3231.0, 0, 'spynet_operative', 'mob/creature_names', 1),
  (47513160161, 0, 2, 'object/mobile/shared_dressed_noble_bothan_female_01.iff', NULL, NULL, 0, 0, 0, 1, 1, 0, 0.8526, 0, -0.5225, -3458.0, 85.9, 3165.0, 0, 'spynet_operative', 'mob/creature_names', 1),
  (47513160163, 0, 2, 'object/mobile/shared_dressed_noble_bothan_female_01.iff', 'Yka Lakid', NULL, 0, 0, 0, 1, 1, 0, 0.0785, 0, -0.9969, -3416.0, 86.0, 3078.0, 0, 'spynet_operative', 'mob/creature_names', 1),
  (47513160165, 0, 2, 'object/mobile/shared_dressed_noble_bothan_male_01.iff', NULL, NULL, 0, 0, 0, 1, 1, 0, 0.1132, 0, -0.9936, -3401.0, 86.0, 3034.0, 0, 'spynet_operative', 'mob/creature_names', 1),
  (47513160167, 0, 2, 'object/mobile/shared_dressed_commoner_naboo_twilek_male_01.iff', NULL, NULL, 0, 0, 0, 1, 1, 0, 0.9976, 0, 0.0698, -3124.0, 31.0, 2808.0, 0, 'spynet_operative', 'mob/creature_names', 1),
  (47513160169, 0, 2, 'object/mobile/shared_dressed_commoner_naboo_bothan_female_02.iff', NULL, NULL, 0, 0, 0, 1, 1, 0, 0.5446, 0, -0.8387, -3128.0, 31.0, 3008.0, 0, 'spynet_operative', 'mob/creature_names', 1),
  (47513160171, 0, 2, 'object/mobile/shared_dressed_commoner_naboo_bothan_female_02.iff', NULL, NULL, 0, 0, 0, 1, 1, 0, 0.8829, 0, -0.4695, -5024.0, 21.0, -2345.0, 0, 'spynet_operative', 'mob/creature_names', 1),
  (47513160173, 0, 2, 'object/mobile/shared_dressed_commoner_naboo_zabrak_male_02.iff', NULL, NULL, 0, 0, 0, 1, 1, 0, 0.9397, 0, -0.3420, -5136.0, 21.0, -2294.0, 0, 'spynet_operative', 'mob/creature_names', 1),
  (47513160175, 0, 2, 'object/mobile/shared_dressed_commoner_tatooine_rodian_female_02.iff', NULL, NULL, 0, 0, 0, 1, 1, 0, 0.3665, 0, 0.9304, -5587.0, 21.0, -2809.0, 0, 'spynet_operative', 'mob/creature_names', 1),
  (47513160177, 0, 2, 'object/mobile/shared_dressed_commoner_tatooine_rodian_female_02.iff', NULL, NULL, 0, 0, 0, 1, 1, 0, 0.2504, 0, 0.9681, -5486.0, 21.0, -2781.0, 0, 'spynet_operative', 'mob/creature_names', 1),
  (47513160179, 0, 2, 'object/mobile/shared_dressed_commoner_old_human_male_01.iff', NULL, NULL, 0, 0, 0, 1, 1, 0, 0.9367, 0, 0.3502, -5504.0, 21.0, -2699.0, 0, 'spynet_operative', 'mob/creature_names', 1),
  (47513160181, 0, 2, 'object/mobile/shared_dressed_commoner_tatooine_rodian_female_02.iff', NULL, NULL, 0, 0, 0, 1, 1, 0, 0.4695, 0, -0.8829, -5539.0, 21.0, -2667.0, 0, 'spynet_operative', 'mob/creature_names', 1),
  (47513160183, 0, 2, 'object/mobile/shared_dressed_eisley_officer_bothan_male_01.iff', NULL, NULL, 0, 0, 0, 1, 1, 0, 0.5299, 0, 0.8480, -5592.0, 21.0, -2684.0, 0, 'spynet_operative', 'mob/creature_names', 1),
  (47513160185, 0, 2, 'object/mobile/shared_dressed_commoner_naboo_bothan_male_02.iff', NULL, NULL, 0, 0, 0, 1, 1, 0, 0.4617, 0, 0.8870, -5450.0, 21.0, -2630.0, 0, 'spynet_operative', 'mob/creature_names', 1),
  (47513160187, 0, 2, 'object/mobile/shared_dressed_commoner_naboo_twilek_male_01.iff', NULL, NULL, 0, 0, 0, 1, 1, 0, 0.9239, 0, -0.3827, -5308.0, 21.0, -2512.0, 0, 'spynet_operative', 'mob/creature_names', 1),
  (47513160189, 0, 2, 'object/mobile/shared_dressed_commoner_tatooine_sullustan_male_02.iff', NULL, NULL, 0, 0, 0, 1, 1, 0, 0.9063, 0, -0.4226, -5097.0, 21.0, -2344.0, 0, 'spynet_operative', 'mob/creature_names', 1),
  (47513160191, 0, 2, 'object/mobile/shared_dressed_criminal_thug_bothan_female_01.iff', NULL, NULL, 0, 0, 0, 1, 1, 0, 0.7716, 0, 0.6361, 1266.0, 7.0, 3184.0, 8, 'spynet_operative', 'mob/creature_names', 1),
  (47513160193, 0, 2, 'object/mobile/shared_dressed_noble_bothan_female_01.iff', NULL, NULL, 0, 0, 0, 1, 1, 0, 0.1564, 0, 0.9877, 1727.0, 7.0, 3093.0, 8, 'spynet_operative', 'mob/creature_names', 1),
  (47513160195, 0, 2, 'object/mobile/shared_dressed_commoner_naboo_twilek_male_01.iff', NULL, NULL, 0, 0, 0, 1, 1, 0, 0.9890, 0, -0.1478, 3775.0, 8.8, 2371.0, 8, 'spynet_operative', 'mob/creature_names', 1),
  (47513160197, 0, 2, 'object/mobile/shared_dressed_commoner_naboo_twilek_female_02.iff', NULL, NULL, 0, 0, 0, 1, 1, 0, 0.2164, 0, -0.9763, -2804.0, 5.0, 2237.0, 8, 'spynet_operative', 'mob/creature_names', 1),
  (47513160199, 0, 2, 'object/mobile/shared_dressed_commoner_tatooine_rodian_female_02.iff', NULL, NULL, 0, 0, 0, 1, 1, 0, 0.1478, 0, -0.9890, -2836.0, 5.0, 2275.0, 8, 'spynet_operative', 'mob/creature_names', 1),
  (47513160201, 0, 2, 'object/mobile/shared_dressed_commoner_naboo_bothan_female_02.iff', NULL, NULL, 0, 0, 0, 1, 1, 0, 0.8241, 0, 0.5664, -2935.0, 5.0, 2393.0, 8, 'spynet_operative', 'mob/creature_names', 1),
  (47513160203, 0, 2, 'object/mobile/shared_dressed_criminal_thug_bothan_female_01.iff', NULL, NULL, 0, 0, 0, 1, 1, 0, 0.6157, 0, -0.7880, -1449.0, 12.0, -3558.0, 8, 'spynet_operative', 'mob/creature_names', 1),
  (47513160205, 0, 2, 'object/mobile/shared_dressed_commoner_naboo_twilek_female_02.iff', NULL, NULL, 0, 0, 0, 1, 1, 0, 0.6561, 0, -0.7547, -1450.0, 12.0, -3566.0, 8, 'spynet_operative', 'mob/creature_names', 1),
  (47513160207, 0, 2, 'object/mobile/shared_dressed_commoner_naboo_human_male_03.iff', NULL, NULL, 0, 0, 0, 1, 1, 0, 0.4067, 0, 0.9135, -1332.0, 12.0, -3700.0, 8, 'spynet_operative', 'mob/creature_names', 1),
  (47513160209, 0, 2, 'object/mobile/shared_dressed_commoner_naboo_bothan_male_02.iff', NULL, NULL, 0, 0, 0, 1, 1, 0, 0.5373, 0, -0.8434, -1053.0, 12.0, -3726.0, 8, 'spynet_operative', 'mob/creature_names', 1),
  (47513160211, 0, 2, 'object/mobile/shared_dressed_commoner_naboo_bothan_male_01.iff', NULL, NULL, 0, 0, 0, 1, 1, 0, 0.6361, 0, -0.7716, -1023.0, 12.0, -3677.0, 8, 'spynet_operative', 'mob/creature_names', 1),
  (47513160213, 0, 2, 'object/mobile/shared_dressed_commoner_naboo_zabrak_female_01.iff', NULL, NULL, 0, 0, 0, 1, 1, 0, 0.9744, 0, -0.2250, -1220.0, 12.0, -3560.0, 8, 'spynet_operative', 'mob/creature_names', 1),
  (47513160215, 0, 2, 'object/mobile/shared_dressed_commoner_naboo_bothan_male_02.iff', NULL, NULL, 0, 0, 0, 1, 1, 0, 0.6756, 0, 0.7373, -5296.0, 8.5, 2654.0, 8, 'spynet_operative', 'mob/creature_names', 1),
  (47513160217, 0, 2, 'object/mobile/shared_dressed_commoner_naboo_twilek_male_01.iff', NULL, NULL, 0, 0, 0, 1, 1, 0, 0.6361, 0, -0.7716, -5216.0, 75.0, -6563.0, 8, 'spynet_operative', 'mob/creature_names', 1),
  (47513160219, 0, 2, 'object/mobile/shared_dressed_commoner_naboo_bothan_male_02.iff', NULL, NULL, 0, 0, 0, 1, 1, 0, 0.9763, 0, 0.2164, 3447.0, 5.0, -4850.0, 8, 'spynet_operative', 'mob/creature_names', 1),
  (47513160221, 0, 2, 'object/mobile/shared_dressed_eisley_officer_bothan_male_01.iff', NULL, NULL, 0, 0, 0, 1, 1, 0, 0.9724, 0, 0.2334, 3253.0, 4.9, -4923.0, 8, 'spynet_operative', 'mob/creature_names', 1),
  (47513160223, 0, 2, 'object/mobile/shared_dressed_commoner_naboo_human_female_05.iff', NULL, NULL, 0, 0, 0, 1, 1, 0, 0.9863, 0, -0.1650, 3487.0, 5.0, -4781.0, 8, 'spynet_operative', 'mob/creature_names', 1),
  (47513160225, 0, 2, 'object/mobile/shared_dressed_commoner_naboo_human_male_03.iff', NULL, NULL, 0, 0, 0, 1, 1, 0, 0.9397, 0, 0.3420, 342.0, 6.0, -2896.0, 7, 'spynet_operative', 'mob/creature_names', 1),
  (47513160227, 0, 2, 'object/mobile/shared_dressed_commoner_naboo_zabrak_female_01.iff', NULL, NULL, 0, 0, 0, 1, 1, 0, 1.0000, 0, 0.0087, 408.0, 6.0, -2867.0, 7, 'spynet_operative', 'mob/creature_names', 1),
  (47513160229, 0, 2, 'object/mobile/shared_dressed_eisley_officer_bothan_male_01.iff', NULL, NULL, 0, 0, 0, 1, 1, 0, 0.9969, 0, -0.0785, 434.0, 6.0, -2821.0, 7, 'spynet_operative', 'mob/creature_names', 1),
  (47513160231, 0, 2, 'object/mobile/shared_dressed_commoner_tatooine_rodian_female_02.iff', NULL, NULL, 0, 0, 0, 1, 1, 0, 0.3827, 0, 0.9239, 286.0, 6.0, -3101.0, 7, 'spynet_operative', 'mob/creature_names', 1),
  (47513160233, 0, 2, 'object/mobile/shared_dressed_commoner_naboo_twilek_male_01.iff', NULL, NULL, 0, 0, 0, 1, 1, 0, 0.0087, 0, -1.0000, 411.0, 6.0, -3056.0, 7, 'spynet_operative', 'mob/creature_names', 1),
  (47513160235, 0, 2, 'object/mobile/shared_dressed_commoner_naboo_human_female_05.iff', NULL, NULL, 0, 0, 0, 1, 1, 0, 0.9026, 0, 0.4305, 568.0, 6.6, -3173.0, 7, 'spynet_operative', 'mob/creature_names', 1),
  (47513160237, 0, 2, 'object/mobile/shared_dressed_commoner_naboo_human_male_03.iff', NULL, NULL, 0, 0, 0, 1, 1, 0, 0.7490, 0, -0.6626, 555.0, 6.0, -2958.0, 7, 'spynet_operative', 'mob/creature_names', 1),
  (47513160239, 0, 2, 'object/mobile/shared_dressed_noble_bothan_male_01.iff', NULL, NULL, 0, 0, 0, 1, 1, 0, 0.7986, 0, -0.6018, 683.0, 6.0, -2898.0, 7, 'spynet_operative', 'mob/creature_names', 1),
  (47513160241, 0, 2, 'object/mobile/shared_dressed_noble_bothan_male_01.iff', NULL, NULL, 0, 0, 0, 1, 1, 0, 0.8526, 0, -0.5225, 653.0, 6.0, -2850.0, 7, 'spynet_operative', 'mob/creature_names', 1),
  (47513160243, 0, 2, 'object/mobile/shared_dressed_commoner_naboo_twilek_male_01.iff', NULL, NULL, 0, 0, 0, 1, 1, 0, 0.2672, 0, 0.9636, 4519.0, 2.0, 5191.0, 7, 'spynet_operative', 'mob/creature_names', 1),
  (47513160245, 0, 2, 'object/mobile/shared_dressed_commoner_tatooine_rodian_male_01.iff', NULL, NULL, 0, 0, 0, 1, 1, 0, 0.4924, 0, -0.8704, 4530.0, 2.0, 5094.0, 7, 'spynet_operative', 'mob/creature_names', 1),
  (47513160247, 0, 2, 'object/mobile/shared_dressed_commoner_tatooine_rodian_male_01.iff', NULL, NULL, 0, 0, 0, 1, 1, 0, 0.1392, 0, 0.9903, 4347.0, 2.0, 5056.0, 7, 'spynet_operative', 'mob/creature_names', 1),
  (47513160249, 0, 2, 'object/mobile/shared_dressed_criminal_thug_bothan_female_01.iff', NULL, NULL, 0, 0, 0, 1, 1, 0, 0.3173, 0, 0.9483, 4353.0, 2.0, 5196.0, 7, 'spynet_operative', 'mob/creature_names', 1),
  (47513160251, 0, 2, 'object/mobile/shared_dressed_commoner_naboo_bothan_female_02.iff', NULL, NULL, 0, 0, 0, 1, 1, 0, 0.7716, 0, 0.6361, 4290.0, 2.0, 5202.0, 7, 'spynet_operative', 'mob/creature_names', 1),
  (47513160253, 0, 2, 'object/mobile/shared_dressed_commoner_old_human_male_01.iff', NULL, NULL, 0, 0, 0, 1, 1, 0, 0.1045, 0, -0.9945, 4277.0, 2.0, 5140.0, 7, 'spynet_operative', 'mob/creature_names', 1),
  (47513160255, 0, 2, 'object/mobile/shared_dressed_commoner_naboo_bothan_female_02.iff', NULL, NULL, 0, 0, 0, 1, 1, 0, 0.5519, 0, 0.8339, 4224.0, 2.0, 5117.0, 7, 'spynet_operative', 'mob/creature_names', 1),
  (47513160257, 0, 2, 'object/mobile/shared_dressed_criminal_thug_bothan_female_01.iff', NULL, NULL, 0, 0, 0, 1, 1, 0, 0.6088, 0, 0.7934, 4214.0, 2.0, 5140.0, 7, 'spynet_operative', 'mob/creature_names', 1),
  (47513160259, 0, 2, 'object/mobile/shared_dressed_noble_bothan_female_01.iff', NULL, NULL, 0, 0, 0, 1, 1, 0, 0.9659, 0, 0.2588, -5331.0, 80.0, -2233.0, 6, 'spynet_operative', 'mob/creature_names', 1),
  (47513160261, 0, 2, 'object/mobile/shared_dressed_commoner_naboo_bothan_male_02.iff', NULL, NULL, 0, 0, 0, 1, 1, 0, 0.6494, 0, -0.7604, -5127.0, 80.0, -2266.0, 6, 'spynet_operative', 'mob/creature_names', 1),
  (47513160263, 0, 2, 'object/mobile/shared_dressed_commoner_naboo_zabrak_female_01.iff', NULL, NULL, 0, 0, 0, 1, 1, 0, 0.6428, 0, -0.7660, -5120.0, 80.0, -2269.0, 6, 'spynet_operative', 'mob/creature_names', 1),
  (47513160265, 0, 2, 'object/mobile/shared_dressed_commoner_naboo_twilek_male_01.iff', NULL, NULL, 0, 0, 0, 1, 1, 0, 0.8829, 0, -0.4695, 5401.0, 80.0, 5857.0, 6, 'spynet_operative', 'mob/creature_names', 1),
  (47513160267, 0, 2, 'object/mobile/shared_dressed_commoner_naboo_twilek_male_01.iff', NULL, NULL, 0, 0, 0, 1, 1, 0, 0.7009, 0, 0.7133, 4700.0, 330.0, -1406.0, 5, 'spynet_operative', 'mob/creature_names', 1),
  (47513160269, 0, 2, 'object/mobile/shared_dressed_criminal_thug_bothan_male_01.iff', NULL, NULL, 0, 0, 0, 1, 1, 0, 0.8241, 0, 0.5664, 4652.0, 3.8, -4749.0, 5, 'spynet_operative', 'mob/creature_names', 1),
  (47513160271, 0, 2, 'object/mobile/shared_dressed_commoner_naboo_zabrak_female_01.iff', NULL, NULL, 0, 0, 0, 1, 1, 0, 0.5150, 0, 0.8572, 4744.0, 3.8, -4847.0, 5, 'spynet_operative', 'mob/creature_names', 1),
  (47513160273, 0, 2, 'object/mobile/shared_dressed_eisley_officer_bothan_female_01.iff', NULL, NULL, 0, 0, 0, 1, 1, 0, 0.7009, 0, -0.7133, 4825.0, 3.8, -4829.0, 5, 'spynet_operative', 'mob/creature_names', 1),
  (47513160275, 0, 2, 'object/mobile/shared_dressed_commoner_naboo_twilek_female_02.iff', NULL, NULL, 0, 0, 0, 1, 1, 0, 0.6018, 0, -0.7986, 4958.0, 3.8, -4854.0, 5, 'spynet_operative', 'mob/creature_names', 1),
  (47513160277, 0, 2, 'object/mobile/shared_dressed_commoner_naboo_human_male_03.iff', NULL, NULL, 0, 0, 0, 1, 1, 0, 0.4695, 0, -0.8829, 4976.0, 3.8, -4920.0, 5, 'spynet_operative', 'mob/creature_names', 1),
  (47513160279, 0, 2, 'object/mobile/shared_dressed_criminal_thug_bothan_male_01.iff', NULL, NULL, 0, 0, 0, 1, 1, 0, 0.4305, 0, -0.9026, 4971.0, 3.8, -4941.0, 5, 'spynet_operative', 'mob/creature_names', 1),
  (47513160281, 0, 2, 'object/mobile/shared_dressed_noble_bothan_female_01.iff', NULL, NULL, 0, 0, 0, 1, 1, 0, 0.2672, 0, -0.9636, 4909.0, 3.8, -4975.0, 5, 'spynet_operative', 'mob/creature_names', 1),
  (47513160283, 0, 2, 'object/mobile/shared_dressed_commoner_naboo_bothan_female_02.iff', NULL, NULL, 0, 0, 0, 1, 1, 0, 0.9455, 0, 0.3256, 4679.0, 3.8, -4923.0, 5, 'spynet_operative', 'mob/creature_names', 1),
  (47513160285, 0, 2, 'object/mobile/shared_dressed_commoner_tatooine_rodian_male_01.iff', NULL, NULL, 0, 0, 0, 1, 1, 0, 0.1822, 0, -0.9833, 4838.0, 3.8, -4877.0, 5, 'spynet_operative', 'mob/creature_names', 1),
  (47513160287, 0, 2, 'object/mobile/shared_dressed_criminal_thug_bothan_male_01.iff', NULL, NULL, 0, 0, 0, 1, 1, 0, 0.6088, 0, 0.7934, 4810.0, 4.2, -4627.0, 5, 'spynet_operative', 'mob/creature_names', 1),
  (47513160289, 0, 2, 'object/mobile/shared_dressed_commoner_naboo_bothan_female_01.iff', NULL, NULL, 0, 0, 0, 1, 1, 0, 0.1478, 0, 0.9890, 4773.0, 4.3, -4937.0, 5, 'spynet_operative', 'mob/creature_names', 1),
  (47513160291, 0, 2, 'object/mobile/shared_dressed_commoner_old_human_male_01.iff', NULL, NULL, 0, 0, 0, 1, 1, 0, 0.6626, 0, -0.7490, -4833.0, 6.0, 4134.0, 5, 'spynet_operative', 'mob/creature_names', 1),
  (47513160293, 0, 2, 'object/mobile/shared_dressed_criminal_thug_bothan_male_01.iff', NULL, NULL, 0, 0, 0, 1, 1, 0, 0.7490, 0, -0.6626, -4892.0, 6.0, 4216.0, 5, 'spynet_operative', 'mob/creature_names', 1),
  (47513160295, 0, 2, 'object/mobile/shared_dressed_commoner_naboo_human_female_05.iff', NULL, NULL, 0, 0, 0, 1, 1, 0, 0.8039, 0, -0.5948, -4962.0, 6.0, 4259.0, 5, 'spynet_operative', 'mob/creature_names', 1),
  (47513160297, 0, 2, 'object/mobile/shared_dressed_commoner_tatooine_rodian_female_02.iff', NULL, NULL, 0, 0, 0, 1, 1, 0, 0.6088, 0, -0.7934, -5100.0, 6.0, 4146.0, 5, 'spynet_operative', 'mob/creature_names', 1),
  (47513160299, 0, 2, 'object/mobile/shared_dressed_commoner_naboo_bothan_female_02.iff', NULL, NULL, 0, 0, 0, 1, 1, 0, 0.5299, 0, -0.8480, -5455.0, 6.0, 4277.0, 5, 'spynet_operative', 'mob/creature_names', 1),
  (47513160301, 0, 2, 'object/mobile/shared_dressed_eisley_officer_bothan_male_01.iff', NULL, NULL, 0, 0, 0, 1, 1, 0, 0.7009, 0, 0.7133, -5469.0, 6.0, 4173.0, 5, 'spynet_operative', 'mob/creature_names', 1),
  (47513160303, 0, 2, 'object/mobile/shared_dressed_commoner_naboo_human_male_03.iff', NULL, NULL, 0, 0, 0, 1, 1, 0, 0.2924, 0, 0.9563, -5436.0, 6.0, 4133.0, 5, 'spynet_operative', 'mob/creature_names', 1),
  (47513160305, 0, 2, 'object/mobile/shared_dressed_commoner_naboo_twilek_male_01.iff', NULL, NULL, 0, 0, 0, 1, 1, 0, 0.9724, 0, 0.2334, -5369.0, 6.0, 4178.0, 5, 'spynet_operative', 'mob/creature_names', 1),
  (47513160307, 0, 2, 'object/mobile/shared_dressed_commoner_naboo_twilek_female_02.iff', NULL, NULL, 0, 0, 0, 1, 1, 0, 0.8829, 0, -0.4695, -5477.0, 6.0, 4089.0, 5, 'spynet_operative', 'mob/creature_names', 1),
  (47513160309, 0, 2, 'object/mobile/shared_dressed_commoner_tatooine_sullustan_male_02.iff', NULL, NULL, 0, 0, 0, 1, 1, 0, 0.6494, 0, -0.7604, 2030.0, 12.0, 2591.0, 5, 'spynet_operative', 'mob/creature_names', 1),
  (47513160311, 0, 2, 'object/mobile/shared_dressed_noble_bothan_male_01.iff', NULL, NULL, 0, 0, 0, 1, 1, 0, 0.9976, 0, 0.0698, 1959.0, 12.0, 2577.0, 5, 'spynet_operative', 'mob/creature_names', 1),
  (47513160313, 0, 2, 'object/mobile/shared_dressed_criminal_thug_bothan_male_01.iff', NULL, NULL, 0, 0, 0, 1, 1, 0, 0.1650, 0, -0.9863, 1818.0, 12.0, 2496.0, 5, 'spynet_operative', 'mob/creature_names', 1),
  (47513160315, 0, 2, 'object/mobile/shared_dressed_criminal_thug_bothan_female_01.iff', NULL, NULL, 0, 0, 0, 1, 1, 0, 0.4147, 0, -0.9100, 1890.0, 12.0, 2527.0, 5, 'spynet_operative', 'mob/creature_names', 1),
  (47513160317, 0, 2, 'object/mobile/shared_dressed_commoner_naboo_twilek_female_02.iff', NULL, NULL, 0, 0, 0, 1, 1, 0, 0.7490, 0, -0.6626, 1926.0, 12.0, 2757.0, 5, 'spynet_operative', 'mob/creature_names', 1),
  (47513160319, 0, 2, 'object/mobile/shared_dressed_noble_bothan_female_01.iff', NULL, NULL, 0, 0, 0, 1, 1, 0, 0.0262, 0, -0.9997, 1835.0, 12.0, 2633.0, 5, 'spynet_operative', 'mob/creature_names', 1),
  (47513160321, 0, 2, 'object/mobile/shared_dressed_commoner_naboo_bothan_female_02.iff', NULL, NULL, 0, 0, 0, 1, 1, 0, 0.4462, 0, -0.8949, 1847.0, 12.0, 2573.0, 5, 'spynet_operative', 'mob/creature_names', 1),
  (47513160323, 0, 2, 'object/mobile/shared_dressed_eisley_officer_bothan_female_01.iff', NULL, NULL, 0, 0, 0, 1, 1, 0, 0.6884, 0, -0.7254, 1347.0, 13.0, 2671.0, 5, 'spynet_operative', 'mob/creature_names', 1),
  (47513160325, 0, 2, 'object/mobile/shared_dressed_commoner_tatooine_rodian_male_01.iff', NULL, NULL, 0, 0, 0, 1, 1, 0, 0.8746, 0, 0.4848, 5042.0, -188.9, 6736.0, 5, 'spynet_operative', 'mob/creature_names', 1),
  (47513160327, 0, 2, 'object/mobile/shared_dressed_commoner_naboo_human_male_03.iff', NULL, NULL, 0, 0, 0, 1, 1, 0, 0.2164, 0, -0.9763, 5199.0, -192.0, 6546.0, 5, 'spynet_operative', 'mob/creature_names', 1),
  (47513160329, 0, 2, 'object/mobile/shared_dressed_commoner_naboo_bothan_female_02.iff', NULL, NULL, 0, 0, 0, 1, 1, 0, 0.7373, 0, 0.6756, 369.0, 11.9, 5087.0, 4, 'spynet_operative', 'mob/creature_names', 1),
  (47513160331, 0, 2, 'object/mobile/shared_dressed_commoner_old_human_male_01.iff', NULL, NULL, 0, 0, 0, 1, 1, 0, 0.6428, 0, 0.7660, 540.0, 11.9, 5072.0, 4, 'spynet_operative', 'mob/creature_names', 1),
  (47513160333, 0, 2, 'object/mobile/shared_dressed_commoner_naboo_zabrak_male_02.iff', NULL, NULL, 0, 0, 0, 1, 1, 0, 0.2756, 0, -0.9613, 590.0, 6.0, 3091.0, 2, 'spynet_operative', 'mob/creature_names', 1),
  (47513160335, 0, 2, 'object/mobile/shared_dressed_commoner_naboo_bothan_male_01.iff', NULL, NULL, 0, 0, 0, 1, 1, 0, 0.9744, 0, -0.2250, 598.0, 6.0, 3025.0, 2, 'spynet_operative', 'mob/creature_names', 1);

INSERT IGNORE INTO persistent_npc_attributes (npc_id, attribute_id, value, `order`)
  SELECT v.npc_id, a.id, v.tier, 0 FROM (
    SELECT 47513160001 AS npc_id, '3' AS tier
    UNION ALL SELECT 47513160003, '3'
    UNION ALL SELECT 47513160005, '3'
    UNION ALL SELECT 47513160007, '3'
    UNION ALL SELECT 47513160009, '3'
    UNION ALL SELECT 47513160011, '3'
    UNION ALL SELECT 47513160013, '3'
    UNION ALL SELECT 47513160015, '3'
    UNION ALL SELECT 47513160017, '3'
    UNION ALL SELECT 47513160019, '3'
    UNION ALL SELECT 47513160021, '3'
    UNION ALL SELECT 47513160023, '3'
    UNION ALL SELECT 47513160025, '3'
    UNION ALL SELECT 47513160027, '3'
    UNION ALL SELECT 47513160029, '3'
    UNION ALL SELECT 47513160031, '3'
    UNION ALL SELECT 47513160033, '3'
    UNION ALL SELECT 47513160035, '2'
    UNION ALL SELECT 47513160037, '2'
    UNION ALL SELECT 47513160039, '2'
    UNION ALL SELECT 47513160041, '2'
    UNION ALL SELECT 47513160043, '2'
    UNION ALL SELECT 47513160045, '2'
    UNION ALL SELECT 47513160047, '2'
    UNION ALL SELECT 47513160049, '2'
    UNION ALL SELECT 47513160051, '2'
    UNION ALL SELECT 47513160053, '2'
    UNION ALL SELECT 47513160055, '2'
    UNION ALL SELECT 47513160057, '2'
    UNION ALL SELECT 47513160059, '2'
    UNION ALL SELECT 47513160061, '2'
    UNION ALL SELECT 47513160063, '2'
    UNION ALL SELECT 47513160065, '2'
    UNION ALL SELECT 47513160067, '2'
    UNION ALL SELECT 47513160069, '2'
    UNION ALL SELECT 47513160071, '2'
    UNION ALL SELECT 47513160073, '2'
    UNION ALL SELECT 47513160075, '2'
    UNION ALL SELECT 47513160077, '2'
    UNION ALL SELECT 47513160079, '2'
    UNION ALL SELECT 47513160081, '2'
    UNION ALL SELECT 47513160083, '2'
    UNION ALL SELECT 47513160085, '2'
    UNION ALL SELECT 47513160087, '1'
    UNION ALL SELECT 47513160089, '1'
    UNION ALL SELECT 47513160091, '1'
    UNION ALL SELECT 47513160093, '1'
    UNION ALL SELECT 47513160095, '1'
    UNION ALL SELECT 47513160097, '1'
    UNION ALL SELECT 47513160099, '1'
    UNION ALL SELECT 47513160101, '1'
    UNION ALL SELECT 47513160103, '1'
    UNION ALL SELECT 47513160105, '1'
    UNION ALL SELECT 47513160107, '1'
    UNION ALL SELECT 47513160109, '1'
    UNION ALL SELECT 47513160111, '1'
    UNION ALL SELECT 47513160113, '2'
    UNION ALL SELECT 47513160115, '2'
    UNION ALL SELECT 47513160117, '2'
    UNION ALL SELECT 47513160119, '2'
    UNION ALL SELECT 47513160121, '1'
    UNION ALL SELECT 47513160123, '1'
    UNION ALL SELECT 47513160125, '1'
    UNION ALL SELECT 47513160127, '1'
    UNION ALL SELECT 47513160129, '1'
    UNION ALL SELECT 47513160131, '1'
    UNION ALL SELECT 47513160133, '1'
    UNION ALL SELECT 47513160135, '1'
    UNION ALL SELECT 47513160137, '1'
    UNION ALL SELECT 47513160139, '1'
    UNION ALL SELECT 47513160141, '1'
    UNION ALL SELECT 47513160143, '1'
    UNION ALL SELECT 47513160145, '1'
    UNION ALL SELECT 47513160147, '1'
    UNION ALL SELECT 47513160149, '1'
    UNION ALL SELECT 47513160151, '1'
    UNION ALL SELECT 47513160153, '1'
    UNION ALL SELECT 47513160155, '1'
    UNION ALL SELECT 47513160157, '1'
    UNION ALL SELECT 47513160159, '1'
    UNION ALL SELECT 47513160161, '1'
    UNION ALL SELECT 47513160163, '1'
    UNION ALL SELECT 47513160165, '1'
    UNION ALL SELECT 47513160167, '1'
    UNION ALL SELECT 47513160169, '1'
    UNION ALL SELECT 47513160171, '1'
    UNION ALL SELECT 47513160173, '1'
    UNION ALL SELECT 47513160175, '1'
    UNION ALL SELECT 47513160177, '1'
    UNION ALL SELECT 47513160179, '1'
    UNION ALL SELECT 47513160181, '1'
    UNION ALL SELECT 47513160183, '1'
    UNION ALL SELECT 47513160185, '1'
    UNION ALL SELECT 47513160187, '1'
    UNION ALL SELECT 47513160189, '1'
    UNION ALL SELECT 47513160191, '1'
    UNION ALL SELECT 47513160193, '1'
    UNION ALL SELECT 47513160195, '1'
    UNION ALL SELECT 47513160197, '1'
    UNION ALL SELECT 47513160199, '1'
    UNION ALL SELECT 47513160201, '1'
    UNION ALL SELECT 47513160203, '1'
    UNION ALL SELECT 47513160205, '1'
    UNION ALL SELECT 47513160207, '1'
    UNION ALL SELECT 47513160209, '1'
    UNION ALL SELECT 47513160211, '1'
    UNION ALL SELECT 47513160213, '1'
    UNION ALL SELECT 47513160215, '1'
    UNION ALL SELECT 47513160217, '1'
    UNION ALL SELECT 47513160219, '1'
    UNION ALL SELECT 47513160221, '1'
    UNION ALL SELECT 47513160223, '1'
    UNION ALL SELECT 47513160225, '1'
    UNION ALL SELECT 47513160227, '1'
    UNION ALL SELECT 47513160229, '1'
    UNION ALL SELECT 47513160231, '1'
    UNION ALL SELECT 47513160233, '1'
    UNION ALL SELECT 47513160235, '1'
    UNION ALL SELECT 47513160237, '1'
    UNION ALL SELECT 47513160239, '1'
    UNION ALL SELECT 47513160241, '1'
    UNION ALL SELECT 47513160243, '1'
    UNION ALL SELECT 47513160245, '1'
    UNION ALL SELECT 47513160247, '1'
    UNION ALL SELECT 47513160249, '1'
    UNION ALL SELECT 47513160251, '1'
    UNION ALL SELECT 47513160253, '1'
    UNION ALL SELECT 47513160255, '1'
    UNION ALL SELECT 47513160257, '1'
    UNION ALL SELECT 47513160259, '1'
    UNION ALL SELECT 47513160261, '1'
    UNION ALL SELECT 47513160263, '2'
    UNION ALL SELECT 47513160265, '2'
    UNION ALL SELECT 47513160267, '1'
    UNION ALL SELECT 47513160269, '1'
    UNION ALL SELECT 47513160271, '1'
    UNION ALL SELECT 47513160273, '1'
    UNION ALL SELECT 47513160275, '1'
    UNION ALL SELECT 47513160277, '1'
    UNION ALL SELECT 47513160279, '1'
    UNION ALL SELECT 47513160281, '1'
    UNION ALL SELECT 47513160283, '1'
    UNION ALL SELECT 47513160285, '1'
    UNION ALL SELECT 47513160287, '1'
    UNION ALL SELECT 47513160289, '1'
    UNION ALL SELECT 47513160291, '1'
    UNION ALL SELECT 47513160293, '1'
    UNION ALL SELECT 47513160295, '1'
    UNION ALL SELECT 47513160297, '1'
    UNION ALL SELECT 47513160299, '1'
    UNION ALL SELECT 47513160301, '1'
    UNION ALL SELECT 47513160303, '1'
    UNION ALL SELECT 47513160305, '1'
    UNION ALL SELECT 47513160307, '1'
    UNION ALL SELECT 47513160309, '1'
    UNION ALL SELECT 47513160311, '1'
    UNION ALL SELECT 47513160313, '1'
    UNION ALL SELECT 47513160315, '1'
    UNION ALL SELECT 47513160317, '1'
    UNION ALL SELECT 47513160319, '1'
    UNION ALL SELECT 47513160321, '1'
    UNION ALL SELECT 47513160323, '1'
    UNION ALL SELECT 47513160325, '1'
    UNION ALL SELECT 47513160327, '1'
    UNION ALL SELECT 47513160329, '2'
    UNION ALL SELECT 47513160331, '2'
    UNION ALL SELECT 47513160333, '2'
    UNION ALL SELECT 47513160335, '2'
  ) v JOIN attributes a ON a.name = 'informant';
