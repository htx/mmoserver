-- The bosses of attacked lairs (docs/SPAWNS.md, "Attacked lairs"): at a fifth
-- of its health a lair may send out its family's leader, some with an escort.
-- Which creature has which: the swganh wiki, "Boss Mobs (Game Mechanics)",
-- from players' reports of the pre-CU game. Those the printed guides describe,
-- and so the server has; only for lairs with 3 creatures or more around them
-- (wiki, "Lairs (Game Mechanics)").
--
-- lair_boss: "boss,escort,number" (non_persistent_npcs ids), several
-- separated by ";": one of them comes. lair_boss_chance, percent, is 33 where
-- a lair has none (reconstructed).

INSERT INTO swganh.attributes (name, internal, attribute_internal_description)
  SELECT 'lair_boss', 1, 'Lairs - the bosses it may send out at a fifth of its health: boss,escort,number;...'
  FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM swganh.attributes WHERE name = 'lair_boss');
INSERT INTO swganh.attributes (name, internal, attribute_internal_description)
  SELECT 'lair_boss_chance', 1, 'Lairs - the chance of its boss, percent (default 33)'
  FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM swganh.attributes WHERE name = 'lair_boss_chance');

CREATE TEMPORARY TABLE swganh.tmp_lair_bosses (creature bigint NOT NULL PRIMARY KEY, bosses char(255) NOT NULL);
INSERT INTO swganh.tmp_lair_bosses VALUES
  (3003, '3019'),                               -- kreetle: death kreetle
  (3014, '3020'),                               -- eopie: herdmaster
  (3113, '3114'),                               -- diseased vrelt: matriarch
  (3118, '3139'),                               -- durni: vehement warrior
  (3140, '5122'),                               -- vrelt: mother
  (3608, '3610'),                               -- flewt: frightened young flewt
  (3612, '3614,3613,2;3614,3633,2;3614,3612,2'),    -- hermit spider: queen, 2 guards, sentries or spiders
  (3615, '3123'),                               -- horned krevol: the giant one
  (3626, '5614,3628,2;5614,3627,2'),            -- nightspider: king venom, 2 poison spitters or aggressors
  (3816, '5804,3816,1'),                        -- rot mite: blister rot queen, a rot mite
  (5408, '5462,5409,1'),                        -- arachne warrior: queen, a webmaster
  (5407, '5462,5409,1'),                        -- arachne drone
  (5473, '5412,5473,4'),                        -- toxic merek battlelord: blood drenched king, 4 battlelords
  (5518, '5540;5501'),                          -- gurk: recluse king or crazed destroyer
  (5709, '5708,5709,3'),                        -- forest mite: feral king, 3 forest mites
  (5735, '5706;5736,3704,9'),                   -- wood mite: enraged king, or the matriarch, 9 confused hatchlings
  (5811, '5812,5810,5'),                        -- fynock: glutted queen, 5 frenzied guardians
  (5905, '5906,5907,2'),                        -- kliknik hunter, scout, warrior, worker, defender: queen, 2 harvesters
  (5908, '5906,5907,2'),
  (5909, '5906,5907,2'),
  (5910, '5906,5907,2'),
  (5904, '5906,5907,2'),
  (5913, '5915;5912,5914,6'),                   -- mamien: matriarch, or an elder with 6
  (5914, '5915;5912,5914,6');

INSERT INTO swganh.lair_attributes (id, lair_id, attribute_id, value, `order`)
  SELECT (SELECT COALESCE(MAX(id), 0) FROM swganh.lair_attributes) + ROW_NUMBER() OVER (ORDER BY l.id),
         l.id, a.id, MIN(b.bosses), 0
  FROM swganh.lairs l
  JOIN swganh.creature_groups g ON g.creature_group_id = l.creature_group
  JOIN swganh.tmp_lair_bosses b ON b.creature = g.creature_id
  JOIN swganh.attributes a ON a.name = 'lair_boss'
  JOIN swganh.attributes s ON s.name = 'lair_wave_size'
  JOIN swganh.lair_attributes w ON w.lair_id = l.id AND w.attribute_id = s.id AND CAST(w.value AS UNSIGNED) >= 3
  WHERE NOT EXISTS (SELECT 1 FROM swganh.lair_attributes v WHERE v.lair_id = l.id AND v.attribute_id = a.id)
  GROUP BY l.id, a.id;

DROP TEMPORARY TABLE swganh.tmp_lair_bosses;
