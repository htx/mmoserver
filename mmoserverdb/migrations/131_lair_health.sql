-- Lairs died within seconds of steady fire. Their hit points were 500 a level,
-- below the only figure there is (the swganh wiki, "Lairs (Game Mechanics)": a
-- level 1 lair of one creature 1000-2999), and the creatures an attacked lair
-- now sends out take health with them (docs/SPAWNS.md, "Attacked lairs").
-- Three times as many, at most 100,000; reconstructed.
UPDATE swganh.lair_attributes v JOIN swganh.attributes a ON a.id = v.attribute_id
   SET v.value = LEAST(100000, 3 * CAST(v.value AS UNSIGNED))
 WHERE a.name = 'creature_health';
