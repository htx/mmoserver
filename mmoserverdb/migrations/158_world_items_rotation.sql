-- The world's own things (chairs, benches, tables ...) face the way they do in the
-- client: their rotation was imported one column off, w in oY, x in oZ and y in oW, and
-- z not at all. Seen when somebody sits down: they face the way the chair does here,
-- which was a wrong one.
--
-- No new build needed; the zones read the items when they start. Safe to run twice: it
-- looks at one chair in Mos Eisley first, which is only wrong before.
USE swganh;

SET @one_off := (SELECT COUNT(*) FROM items WHERE id = 3815436 AND ABS(oY - 0.611051) < 0.001);

START TRANSACTION;

-- Players' things have higher ids. The ones left out were placed by hand and are right.
-- A few hundred lean a little; without their z they lean a little less.
UPDATE items i
  JOIN (SELECT id, oY AS w, oZ AS x, oW AS y FROM items WHERE id < 4294967296) old ON old.id = i.id
   SET i.oX = old.x, i.oY = old.y, i.oZ = 0, i.oW = old.w
 WHERE @one_off = 1
   AND i.id NOT BETWEEN 800260 AND 800262
   AND i.id NOT BETWEEN 800317 AND 800322
   AND i.id NOT BETWEEN 800510 AND 800518
   AND i.id NOT IN (800651, 800652, 5036489)
   AND i.id NOT BETWEEN 510027398 AND 510027424;

COMMIT;
