-- Nebulas (docs/SPACE.md, "Nebulas"): the client's table, as far as the zone needs it. Written by tools/client/space_hazards_sql.py from the Publish 14 client's
-- datatables/space/nebula: edit that, not this.
--
-- Needs migration 335. The ZoneServer needs it from this version on. Safe to run twice.
USE swganh;

CREATE TABLE IF NOT EXISTS space_nebulas (
  zone INT NOT NULL COMMENT 'planet.planet_id',
  number INT NOT NULL COMMENT 'the client''s: its row there, from 1',
  name VARCHAR(40) NOT NULL,
  x FLOAT NOT NULL, y FLOAT NOT NULL, z FLOAT NOT NULL,
  radius FLOAT NOT NULL,
  strikes FLOAT NOT NULL COMMENT 'lightnings a second',
  seconds FLOAT NOT NULL COMMENT 'how long one lasts at most',
  min_damage FLOAT NOT NULL, max_damage FLOAT NOT NULL,
  PRIMARY KEY (zone, number)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

DELETE FROM space_nebulas;
INSERT INTO space_nebulas (zone, number, name, x, y, z, radius, strikes, seconds, min_damage, max_damage)
  SELECT p.planet_id, v.* FROM planet p, (SELECT 1 AS c0, 'main' AS c1, -4000 AS c2, 4000 AS c3, 0 AS c4, 4000 AS c5, 0.1 AS c6, 2 AS c7, 10 AS c8, 57 AS c9
    UNION ALL SELECT 2, 'main', -4000, 4000, 2000, 4000, 0.1, 2, 10, 57
    UNION ALL SELECT 3, 'main', -3000, 3000, -2000, 4000, 0.1, 2, 10, 57
    UNION ALL SELECT 4, 'main_add', -2000, 2000, 300, 1000, 0.1, 2, 10, 57
    UNION ALL SELECT 5, 'main_add', -2000, 2000, 1000, 1000, 0.1, 2, 10, 57
    UNION ALL SELECT 6, 'main_add', -1500, 1500, -200, 500, 0.1, 2, 10, 57
    UNION ALL SELECT 7, 'lower', -4000, -4000, 0, 4000, 0.1, 2, 10, 57
    UNION ALL SELECT 8, 'lower', -4000, -4000, 2000, 4000, 0.1, 2, 10, 57
    UNION ALL SELECT 9, 'lower', -3000, -4000, -2000, 4000, 0.1, 2, 10, 57) v WHERE p.name = 'space_corellia';
INSERT INTO space_nebulas (zone, number, name, x, y, z, radius, strikes, seconds, min_damage, max_damage)
  SELECT p.planet_id, v.* FROM planet p, (SELECT 1 AS c0, 'dantari_main' AS c1, -1400 AS c2, -2400 AS c3, 2000 AS c4, 2100 AS c5, 0.3 AS c6, 2 AS c7, 100 AS c8, 350 AS c9
    UNION ALL SELECT 2, 'dantari_south', -1800, -2400, 1600, 1800, 0.3, 2, 100, 350
    UNION ALL SELECT 3, 'dantari_north', -1100, -2400, 2400, 1000, 0.3, 2, 100, 350
    UNION ALL SELECT 4, 'dantari_south_2', -302, -672, 1879, 2100, 0.3, 2, 100, 350
    UNION ALL SELECT 5, 'dantari_south_3', -302, -672, 1879, 1000, 0.3, 2, 100, 350
    UNION ALL SELECT 6, 'dantari_3', -480, -3311, 3123, 2100, 0.3, 2, 100, 350
    UNION ALL SELECT 7, 'pirate_nebula_1', 6147, 5403, -2578, 3000, 0.3, 2, 100, 350
    UNION ALL SELECT 8, 'pirate_nebula_2', 6147, 5403, -2578, 1700, 0.3, 2, 100, 350
    UNION ALL SELECT 9, 'pirate_nebula_3', 6147, 5403, -2578, 600, 0.3, 2, 100, 350
    UNION ALL SELECT 10, 'pirate_nebula_4', 6147, 5403, -2578, 1700, 0.3, 2, 100, 350
    UNION ALL SELECT 11, 'pirate_nebula_5', 6147, 5403, -2578, 600, 0.3, 2, 100, 350
    UNION ALL SELECT 12, 'pirate_nebula_6', 6949, 5217, -3568, 1500, 0.3, 2, 100, 350
    UNION ALL SELECT 13, 'pirate_nebula_7', 6949, 5217, -3568, 1500, 0.3, 2, 100, 350
    UNION ALL SELECT 14, 'pirate_nebula_8', 6949, 5217, -3568, 700, 0.3, 2, 100, 350
    UNION ALL SELECT 15, 'droid_nebula', 1723, 1848, -782, 1000, 0.3, 2, 100, 350) v WHERE p.name = 'space_dantooine';
INSERT INTO space_nebulas (zone, number, name, x, y, z, radius, strikes, seconds, min_damage, max_damage)
  SELECT p.planet_id, v.* FROM planet p, (SELECT 1 AS c0, 'main' AS c1, -2700 AS c2, 400 AS c3, -400 AS c4, 1870 AS c5, 0 AS c6, 1 AS c7, 0 AS c8, 0 AS c9
    UNION ALL SELECT 2, 'main_right', -2500, -200, 2000, 2120, 0, 1, 0, 0
    UNION ALL SELECT 3, 'main_right', -1700, 120, 2850, 2541, 0, 1, 0, 0
    UNION ALL SELECT 4, 'far_orange', 2300, -600, 1200, 1560, 0, 1, 0, 0
    UNION ALL SELECT 5, 'more_orange', 3200, 400, 1600, 1750, 0, 1, 0, 0
    UNION ALL SELECT 6, 'dathomir_nebula_1', -7552, -7424, -7568, 3000, 0.2, 3, 200, 350
    UNION ALL SELECT 7, 'dathomir_nebula_2', -3152, -608, -6640, 3000, 0.2, 3, 200, 350
    UNION ALL SELECT 8, 'dathomir_nebula_3', -5240, -3802, -7059, 3000, 0.2, 3, 200, 350
    UNION ALL SELECT 9, 'dathomir_nebula_4', -4152, -2132, -6833, 3000, 0.2, 3, 200, 350
    UNION ALL SELECT 10, 'dathomir_nebula_5', -6648, -5972, -7668, 3000, 0.2, 3, 200, 350
    UNION ALL SELECT 11, 'dathomir_nebula_6', -3107, -3178, -7495, 500, 0.2, 3, 200, 350
    UNION ALL SELECT 12, 'dathomir_nebula_7', -3095, -2123, -7117, 500, 0.2, 3, 200, 350
    UNION ALL SELECT 13, 'dathomir_nebula_8', -3164, -42, -6462, 500, 0.2, 3, 200, 350
    UNION ALL SELECT 14, 'dathomir_nebula_9', -3106, -682, -6686, 500, 0.2, 3, 200, 350
    UNION ALL SELECT 15, 'dathomir_nebula_10', -3305, 99, -6426, 500, 0.2, 3, 200, 350
    UNION ALL SELECT 16, 'dathomir_nebula_11', -5806, -2666, -7041, 500, 0.2, 3, 200, 350
    UNION ALL SELECT 17, 'dathomir_nebula_12', -6292, -4224, -7215, 500, 0.2, 3, 200, 350
    UNION ALL SELECT 18, 'dathomir_nebula_13', -8000, -8000, -7733, 500, 0.2, 3, 200, 350
    UNION ALL SELECT 19, 'dathomir_nebula_14', -7552, -7424, -7568, 2000, 0, 1, 0, 0
    UNION ALL SELECT 20, 'dathomir_nebula_15', -3152, -608, -6640, 2000, 0, 1, 0, 0
    UNION ALL SELECT 21, 'dathomir_nebula_16', -5240, -3802, -7059, 2000, 0, 1, 0, 0
    UNION ALL SELECT 22, 'dathomir_nebula_17', -4152, -2132, -6833, 2000, 0, 1, 0, 0
    UNION ALL SELECT 23, 'dathomir_nebula_18', -6648, -5972, -7668, 2000, 0, 1, 0, 0
    UNION ALL SELECT 24, 'more_orange_1', 962, -245, 2163, 1750, 0, 1, 0, 0) v WHERE p.name = 'space_dathomir';
INSERT INTO space_nebulas (zone, number, name, x, y, z, radius, strikes, seconds, min_damage, max_damage)
  SELECT p.planet_id, v.* FROM planet p, (SELECT 1 AS c0, 'quest_center' AS c1, -2600 AS c2, -200 AS c3, 3200 AS c4, 500 AS c5, 0 AS c6, 1 AS c7, 0 AS c8, 0 AS c9
    UNION ALL SELECT 2, 'quest_left', -2400, -300, 3000, 300, 0, 1, 0, 0
    UNION ALL SELECT 3, 'quest_right', -2700, -400, 3000, 200, 0, 1, 0, 0
    UNION ALL SELECT 4, 'quest_close', -2700, -200, 2800, 300, 0, 1, 0, 0
    UNION ALL SELECT 5, 'salma_a', -6000, 4000, 4500, 1100, 0, 1, 0, 0
    UNION ALL SELECT 6, 'salma_b', -5500, 3400, 5200, 1235, 0, 1, 0, 0
    UNION ALL SELECT 7, 'salma_c', -4500, 3100, 5000, 1160, 0, 1, 0, 0
    UNION ALL SELECT 8, 'salma_d', -3500, 3000, 4800, 1420, 0, 1, 0, 0
    UNION ALL SELECT 9, 'salma_e', -3400, 2400, 6300, 1600, 0, 1, 0, 0
    UNION ALL SELECT 10, 'salma_f', -1700, 3200, 6000, 1356, 0, 1, 0, 0
    UNION ALL SELECT 11, 'salma_g', -900, 3000, 5800, 920, 0, 1, 0, 0
    UNION ALL SELECT 12, 'salma_h', 6200, -2000, 5700, 1140, 0, 1, 0, 0
    UNION ALL SELECT 13, 'salma_i', 5300, -2400, 5500, 1610, 0, 1, 0, 0
    UNION ALL SELECT 14, 'salma_j', 3800, -2600, 5300, 1721, 0, 1, 0, 0
    UNION ALL SELECT 15, 'salma_k', 2000, -2100, 4800, 1488, 0, 1, 0, 0
    UNION ALL SELECT 16, 'salma_l', 1200, -2600, 5200, 1345, 0, 1, 0, 0
    UNION ALL SELECT 17, 'sama_m', 1000, -2400, 6200, 1287, 0, 1, 0, 0
    UNION ALL SELECT 18, 'salma_n', 2000, -2800, 7200, 1420, 0, 1, 0, 0
    UNION ALL SELECT 19, 'salma_o', 2600, -3000, 7500, 1756, 0, 1, 0, 0
    UNION ALL SELECT 20, 'belt_a', -7000, 0, 2000, 1600, 0, 1, 0, 0
    UNION ALL SELECT 21, 'belt_b', -6000, 500, 1200, 1356, 0, 1, 0, 0
    UNION ALL SELECT 22, 'belt_c', -5000, 1500, 500, 920, 0, 1, 0, 0
    UNION ALL SELECT 23, 'belt_d', -4000, 2000, 1000, 1140, 0, 1, 0, 0
    UNION ALL SELECT 24, 'belt_e', -3000, 2700, 2000, 1210, 0, 1, 0, 0
    UNION ALL SELECT 25, 'belt_f', -2000, 2000, 1000, 1000, 0, 1, 0, 0
    UNION ALL SELECT 26, 'belt_g', -1500, 2500, 2000, 850, 0, 1, 0, 0
    UNION ALL SELECT 27, 'belt_h', 0, 2000, 1200, 1200, 0, 1, 0, 0
    UNION ALL SELECT 28, 'belt_i', 1000, 1500, 1000, 1431, 0, 1, 0, 0
    UNION ALL SELECT 29, 'belt_j', 800, 1000, 0, 1000, 0, 1, 0, 0
    UNION ALL SELECT 30, 'belt_k', 600, 800, -1200, 1321, 0, 1, 0, 0
    UNION ALL SELECT 31, 'belt_l', 400, 600, -2000, 1145, 0, 1, 0, 0
    UNION ALL SELECT 32, 'belt_m', 200, 400, -2600, 1872, 0, 1, 0, 0
    UNION ALL SELECT 33, 'belt_n', 0, 200, -3000, 1100, 0, 1, 0, 0
    UNION ALL SELECT 34, 'belt_o', 2000, 2000, 2000, 1421, 0, 1, 0, 0
    UNION ALL SELECT 35, 'belt_p', 3000, 2800, 3000, 975, 0, 1, 0, 0
    UNION ALL SELECT 36, 'belt_q', 4000, 3400, 4000, 1021, 0, 1, 0, 0
    UNION ALL SELECT 37, 'belt_r', 5000, 4000, 4800, 1166, 0, 1, 0, 0
    UNION ALL SELECT 38, 'droid_nebula', -6508, 252, -262, 300, 0.9, 2, 10, 25
    UNION ALL SELECT 39, 'death_watch_1', 2543, -6860, -5860, 1500, 0.4, 2, 10, 56
    UNION ALL SELECT 40, 'death_watch_2', 3652, -5132, -5806, 820, 0.4, 2, 10, 25
    UNION ALL SELECT 41, 'death_watch_3', 3126, -5667, -5199, 820, 0.4, 2, 10, 25) v WHERE p.name = 'space_endor';
INSERT INTO space_nebulas (zone, number, name, x, y, z, radius, strikes, seconds, min_damage, max_damage)
  SELECT p.planet_id, v.* FROM planet p, (SELECT 1 AS c0, 'pirate_main' AS c1, -2700 AS c2, -400 AS c3, -2000 AS c4, 600 AS c5, 0.7 AS c6, 3 AS c7, 40 AS c8, 105 AS c9
    UNION ALL SELECT 2, 'pirate_add', -2400, -400, -1600, 900, 0.3, 3, 20, 68
    UNION ALL SELECT 3, 'pirate_add_two', -2000, -400, -1200, 1300, 0.2, 3, 20, 68
    UNION ALL SELECT 4, 'yellow_nebula_main', 4512, -4220, 10321, 1000, 0.3, 3, 10, 30
    UNION ALL SELECT 5, 'yellow_nebula_main_a', 4513, -4219, 10322, 750, 0.7, 3, 35, 50
    UNION ALL SELECT 6, 'yellow_nebula_main_b', 4514, -4218, 10323, 300, 1, 3, 70, 100
    UNION ALL SELECT 7, 'yellow_nebula_main_outer', 4512, -4220, 10321, 1300, 0.3, 3, 10, 20
    UNION ALL SELECT 8, 'dark_tempest_mass', -7000, -7000, -7000, 3200, 0.9, 3, 10, 20
    UNION ALL SELECT 9, 'dark_tempest_core_1', -7000, -7000, -7000, 700, 0.9, 3, 10, 20
    UNION ALL SELECT 10, 'dark_tempest_outer_1', -7000, -7000, -7000, 1000, 0.9, 3, 10, 20
    UNION ALL SELECT 11, 'heart_tempest_core_2', -6966, -6567, -8113, 400, 0.7, 3, 10, 20
    UNION ALL SELECT 12, 'heart_tempest_outer_2', -6966, -6567, -8113, 800, 0.9, 3, 10, 20
    UNION ALL SELECT 13, 'abnormality_1', -3047, -747, 1403, 150, 0, 1, 0, 0
    UNION ALL SELECT 14, 'abnormality_2', -3047, -747, 1403, 100, 0.9, 4, 80, 220
    UNION ALL SELECT 15, 'abnormality_3', -3047, -747, 1403, 200, 0, 1, 0, 0) v WHERE p.name = 'space_light1';
INSERT INTO space_nebulas (zone, number, name, x, y, z, radius, strikes, seconds, min_damage, max_damage)
  SELECT p.planet_id, v.* FROM planet p, (SELECT 1 AS c0, 'pirate_main' AS c1, 2700 AS c2, -400 AS c3, -2000 AS c4, 600 AS c5, 0.3 AS c6, 3 AS c7, 10 AS c8, 50 AS c9
    UNION ALL SELECT 2, 'pirate_add', 2400, -400, -1600, 900, 0.3, 3, 10, 50
    UNION ALL SELECT 3, 'pirate_add_two', 2000, -400, -1200, 1300, 0.3, 3, 10, 50
    UNION ALL SELECT 4, 'redsin_nebula_main', 4512, -4220, 10321, 1000, 0.3, 3, 10, 50
    UNION ALL SELECT 5, 'redsin_nebula_main_a', 4513, -4219, 10322, 750, 0.3, 3, 10, 50
    UNION ALL SELECT 6, 'redsin_nebula_main_b', 4514, -4218, 10323, 300, 0.3, 3, 10, 50
    UNION ALL SELECT 7, 'redsin_nebula_main_outer', 4512, -4220, 10321, 1300, 0.3, 3, 10, 50
    UNION ALL SELECT 8, 'censorious_tempest_mass', 1, 1, 1, 1300, 0.1, 3, 150, 345
    UNION ALL SELECT 9, 'censorious_tempest_core_1', 1, 1, 1, 200, 0, 1, 0, 0
    UNION ALL SELECT 10, 'censorious_tempest_outer_1', 1, 1, 1, 400, 0, 1, 0, 0
    UNION ALL SELECT 11, 'censorious_tempest_core_2', 35, 434, -112, 200, 0, 1, 0, 0
    UNION ALL SELECT 12, 'censorious_tempest_outer_2', 35, 434, -112, 400, 0, 1, 0, 0
    UNION ALL SELECT 13, 'abnormality_1', 3047, -747, 1403, 150, 0.3, 1, 10, 50
    UNION ALL SELECT 14, 'abnormality_2', 3047, -747, 1403, 100, 0.3, 4, 10, 50
    UNION ALL SELECT 15, 'abnormality_3', 3047, -747, 1403, 200, 0, 1, 0, 0) v WHERE p.name = 'space_lok';
INSERT INTO space_nebulas (zone, number, name, x, y, z, radius, strikes, seconds, min_damage, max_damage)
  SELECT p.planet_id, v.* FROM planet p, (SELECT 1 AS c0, 'main' AS c1, 0 AS c2, -3000 AS c3, 0 AS c4, 1000 AS c5, 0.2 AS c6, 2 AS c7, 10 AS c8, 57 AS c9
    UNION ALL SELECT 2, 'main_right', 0, -2800, 600, 700, 0.2, 2, 10, 57
    UNION ALL SELECT 3, 'main_right', -200, -2600, 1200, 800, 0.2, 2, 10, 57
    UNION ALL SELECT 4, 'main_right_add', 200, -2600, 1200, 600, 0.2, 2, 10, 57
    UNION ALL SELECT 5, 'main_right', -800, -2400, 1800, 800, 0.2, 2, 10, 57
    UNION ALL SELECT 6, 'main_left', 600, -2800, -600, 800, 0.2, 2, 10, 57
    UNION ALL SELECT 7, 'main_left', 1000, -2600, -1000, 700, 0.2, 2, 10, 57
    UNION ALL SELECT 8, 'main_left_add', 1200, -2400, -1000, 500, 0.2, 2, 10, 57
    UNION ALL SELECT 9, 'bg', 0, -8000, 0, 5000, 0.2, 2, 10, 57
    UNION ALL SELECT 10, 'bg', 1000, -6000, 3000, 5500, 0.2, 2, 10, 57
    UNION ALL SELECT 11, 'bg', 2000, -8000, 6000, 6000, 0.2, 2, 10, 57
    UNION ALL SELECT 12, 'bg', 2000, -8000, 0, 5000, 0.2, 2, 10, 57
    UNION ALL SELECT 13, 'bg', 3000, -6000, 3000, 5500, 0.2, 2, 10, 57
    UNION ALL SELECT 14, 'bg', 5000, -8000, 6000, 6000, 0.2, 2, 10, 57
    UNION ALL SELECT 15, 'bg_add', 0, -8000, 0, 3000, 0.2, 2, 10, 57
    UNION ALL SELECT 16, 'bg_add', 1000, -6000, 3000, 3000, 0.2, 2, 10, 57
    UNION ALL SELECT 17, 'scrap_heap_nebula', -11128, 1562, 535, 1000, 0.2, 2, 10, 57
    UNION ALL SELECT 18, 'scrap_heap_nebula_b', -11166, 2070, 14, 700, 0.2, 2, 10, 57
    UNION ALL SELECT 19, 'scrap_heap_nebula_c', -10537, 1408, 703, 500, 0.2, 2, 10, 57
    UNION ALL SELECT 20, 'scrap_heap_nebula_d', -10919, 1475, 786, 500, 0.2, 2, 10, 57
    UNION ALL SELECT 21, 'scrap_heap_nebula_e', -10995, 1547, 868, 200, 0.2, 2, 10, 57
    UNION ALL SELECT 22, 'scrap_heap_nebula_f', -10728, 1958, 211, 200, 0.2, 2, 10, 57
    UNION ALL SELECT 23, 'imperial_nebula_base', 7611, 1529, 2003, 2000, 0.2, 2, 20, 57
    UNION ALL SELECT 24, 'imperial_nebula_a', 6364, 1315, 2117, 1000, 0.4, 2, 10, 30
    UNION ALL SELECT 25, 'imperial_nebula_b', 7767, 2104, 871, 700, 0.4, 2, 20, 34
    UNION ALL SELECT 26, 'imperial_nebula_c', 7261, 96, 1240, 1000, 0.4, 2, 10, 60
    UNION ALL SELECT 27, 'imperial_nebula_d', 7101, 620, 1511, 500, 0.4, 2, 10, 25
    UNION ALL SELECT 28, 'miners_nebula_base', 3711, 3156, 7034, 2000, 0.4, 2, 10, 16
    UNION ALL SELECT 29, 'miners_nebula_a', 3731, 3553, 6581, 700, 0.4, 2, 1, 10
    UNION ALL SELECT 30, 'miners_nebula_b', 3364, 2373, 7309, 500, 0.4, 2, 1, 5
    UNION ALL SELECT 31, 'miners_nebula_c', 3220, 2518, 6266, 700, 0.4, 2, 1, 5
    UNION ALL SELECT 32, 'miners_nebula_d', 3257, 2508, 6696, 1000, 0.4, 2, 1, 5
    UNION ALL SELECT 33, 'miners_nebula_3', 3764, 3756, 6789, 1000, 0.4, 2, 1, 5) v WHERE p.name = 'space_naboo';
INSERT INTO space_nebulas (zone, number, name, x, y, z, radius, strikes, seconds, min_damage, max_damage)
  SELECT p.planet_id, v.* FROM planet p, (SELECT 1 AS c0, 'main' AS c1, -4000 AS c2, 4000 AS c3, 0 AS c4, 4000 AS c5, 0.1 AS c6, 2 AS c7, 10 AS c8, 57 AS c9
    UNION ALL SELECT 2, 'main_right_down', -3500, 3000, 2000, 3000, 0.1, 2, 10, 57
    UNION ALL SELECT 3, 'main_right_down_2', -3000, 2000, 3000, 3000, 0.1, 2, 10, 57
    UNION ALL SELECT 4, 'main_right_down_3', -2500, 1500, 5000, 2000, 0.1, 2, 10, 57
    UNION ALL SELECT 5, 'main_right_down_3.1', -2000, 1000, 6000, 2000, 0.1, 2, 10, 57
    UNION ALL SELECT 6, 'main_left_up', -4000, 5000, -2000, 3000, 0.1, 2, 10, 57
    UNION ALL SELECT 7, 'main_left_up_2', -3000, 5000, -4000, 3000, 0.1, 2, 10, 57
    UNION ALL SELECT 8, 'add', -2000, 3000, 0, 2000, 0, 1, 0, 0
    UNION ALL SELECT 9, 'add_right_down_block', -1500, 2000, 2000, 1500, 0, 1, 0, 0
    UNION ALL SELECT 10, 'add_right_down_2', -1000, 1000, 3000, 1500, 0, 1, 0, 0
    UNION ALL SELECT 11, 'add_left_up', -2000, 4000, -2000, 1500, 0, 1, 0, 0
    UNION ALL SELECT 12, 'add_left_up_2', -1000, 3000, -2500, 1500, 0, 1, 0, 0
    UNION ALL SELECT 13, 'smuggler_1', 3220, -32, 4735, 1200, 0.1, 2, 10, 57
    UNION ALL SELECT 14, 'smuggler_2', 2455, 3, 4390, 1000, 0.1, 2, 10, 57
    UNION ALL SELECT 15, 'smuggler_3', 2140, -87, 3828, 800, 0.1, 2, 10, 57
    UNION ALL SELECT 16, 'smuggler_4', 2528, -180, 2967, 700, 0.1, 2, 10, 57
    UNION ALL SELECT 17, 'smuggler_5', 2921, -289, 2600, 500, 0.1, 2, 10, 57
    UNION ALL SELECT 18, 'iron_roid_1', 2500, -1500, 150, 924, 0, 1, 0, 0
    UNION ALL SELECT 19, 'iron_roid_2', 2000, -1000, 230, 712, 0, 1, 0, 0
    UNION ALL SELECT 20, 'iron_roid_3', 1500, -1320, 350, 697, 0, 1, 0, 0
    UNION ALL SELECT 21, 'iron_planetoid', 2100, -2150, -100, 1260, 0, 1, 0, 0
    UNION ALL SELECT 22, 'imp_nebula_1', -3500, -2000, 3200, 720, 0.1, 2, 10, 57
    UNION ALL SELECT 23, 'imp_nebula_2', -3000, -1460, 3000, 1000, 0.1, 2, 10, 57
    UNION ALL SELECT 24, 'imp_nebula_3', -2500, -210, 2500, 1200, 0.1, 2, 10, 57
    UNION ALL SELECT 25, 'imp_nebula_4', -3000, 120, 2000, 640, 0.1, 2, 10, 57
    UNION ALL SELECT 26, 'imp_nebula_5', -3500, 256, 3500, 610, 0.1, 2, 10, 57
    UNION ALL SELECT 27, 'pirate_1', -2900, -2900, -2900, 1200, 0.1, 2, 20, 85
    UNION ALL SELECT 28, 'pirate_2', -2800, -2700, -2800, 1000, 0.1, 2, 20, 85
    UNION ALL SELECT 29, 'pirate_3', -3000, -3100, -3000, 800, 0.1, 2, 20, 85
    UNION ALL SELECT 30, 'pirate_4', -2700, -3300, -2700, 700, 0.1, 2, 20, 85
    UNION ALL SELECT 31, 'pirate_5', -3100, -2500, -3100, 500, 0.1, 2, 20, 85
    UNION ALL SELECT 32, 'valarian_planetoid', -4870, -3000, -4950, 1000, 0, 1, 0, 0) v WHERE p.name = 'space_tatooine';
INSERT INTO space_nebulas (zone, number, name, x, y, z, radius, strikes, seconds, min_damage, max_damage)
  SELECT p.planet_id, v.* FROM planet p, (SELECT 1 AS c0, 'main' AS c1, -2700 AS c2, -4000 AS c3, -400 AS c4, 1870 AS c5, 0.4 AS c6, 3 AS c7, 87 AS c8, 198 AS c9
    UNION ALL SELECT 2, 'main_right', -2500, -3500, 2000, 2120, 0.4, 3, 108, 241
    UNION ALL SELECT 3, 'main_right', -1700, -3000, 2850, 2541, 0.4, 3, 162, 321
    UNION ALL SELECT 4, 'far_orange', 2300, -600, 1200, 1560, 0.1, 6, 20, 30
    UNION ALL SELECT 5, 'more_orange', 3200, 400, 1600, 1750, 0.1, 6, 40, 45
    UNION ALL SELECT 6, 'smuggler_nebula_1', 8615, 5902, 3692, 2000, 0.1, 6, 5, 15
    UNION ALL SELECT 7, 'smuggler_nebula_2', 7828, 4854, 2946, 2000, 0.1, 6, 5, 15
    UNION ALL SELECT 8, 'smuggler_nebula_3', 7548, 3384, 1215, 2000, 0.1, 6, 5, 15
    UNION ALL SELECT 9, 'smuggler_nebula_4', 7325, 2515, 80, 2000, 0.1, 6, 5, 15
    UNION ALL SELECT 10, 'smuggler_nebula_5', 7102, 1801, -934, 2000, 0.1, 6, 5, 15
    UNION ALL SELECT 11, 'smuggler_nebula_6', 6208, 1126, -1179, 2000, 0.1, 6, 5, 15
    UNION ALL SELECT 12, 'smuggler_nebula_7', 5077, 1332, 640, 1000, 0.1, 6, 5, 15
    UNION ALL SELECT 13, 'smuggler_nebula_8', 5496, 1370, 143, 1000, 0.1, 6, 5, 15
    UNION ALL SELECT 14, 'smuggler_nebula_9', 5924, 1394, -575, 1000, 0.1, 6, 5, 15
    UNION ALL SELECT 15, 'smuggler_nebula_10', 6244, 1407, -1332, 1000, 0.1, 6, 5, 15
    UNION ALL SELECT 16, 'rebel_nebula_1', -3655, -8948, -853, 1500, 0.4, 2, 100, 350
    UNION ALL SELECT 17, 'rebel_nebula_2', -5491, -6621, -773, 1500, 0.4, 2, 100, 350
    UNION ALL SELECT 18, 'rebel_nebula_3', -6276, -5178, -624, 1500, 0.4, 2, 100, 350
    UNION ALL SELECT 19, 'rebel_nebula_4', -6763, -3395, -653, 1500, 0.4, 2, 100, 350
    UNION ALL SELECT 20, 'rebel_nebula_5', -3813, 1261, 1131, 1500, 0.4, 2, 100, 350
    UNION ALL SELECT 21, 'rebel_nebula_6', -1890, 4898, 3873, 1500, 0.4, 2, 100, 350
    UNION ALL SELECT 22, 'rebel_nebula_7', -274, 6465, 4198, 1500, 0.4, 2, 100, 350
    UNION ALL SELECT 23, 'rebel_nebula_8', -2880, 2777, 2427, 1500, 0.4, 2, 100, 350
    UNION ALL SELECT 24, 'rebel_nebula_9', -4429, -464, 905, 1500, 0.4, 2, 100, 350
    UNION ALL SELECT 25, 'rebel_nebula_10', -6346, -2517, 99, 2500, 0.4, 2, 100, 350) v WHERE p.name = 'space_yavin4';
