# The museum of Bestine

Lilas Dinhint, the curator, looks for a new picture every month. For 15 days players visit three artists and say whose work they like best; then a picture of
whoever has most votes hangs before his office for 30 days, and he sells the schematic for it. In the game since Publish 6 (11 February 2004).

`data/script/quests/bestine` does the work, migration 398 has the rest, written by `tools/reference/bestine_sql.py` from `bestine_talks.py` and `bestine_paintings.csv`: edit those, not the migration.

## A contest

1. The curator stands behind the desk of the museum's side room. He tells who takes part and where they are.
2. Each of the three tells of his work. He does so only for somebody who comes from the curator, and remembers him.
3. Whoever has heard all three can choose, once.
4. After 15 days the votes are counted. The winner's picture hangs there until the end of the next contest, which begins after another 15 days.

Everybody can buy the schematic, also during the next contest and without having voted.

| Artist | Where | Pictures |
|---|---|---|
| Vanvi Hotne | Mos Eisley, by the Lucky Despot | boffa plant, ronka, mattberry, blumbush |
| Kolka Zteht | Mos Entha, behind the theater | Blue Leaf Temple, residential house |
| Giaal Itotr | Mos Espa, before the hotel | Lucky Despot, krayt dragon skeleton |
| Kahfr Oladi | Mos Eisley, by the bank | Mon Calamari eye 1, 2 |
| Klepa Laeel | Mos Espa, behind the starport | rainbow berry bush, raventhorn |
| Boulo Siesi | Wayfar, by the cantina | golden petals 1, 2, 3 |

**The schematic** costs 48,000 credits, needs Furniture III and is good for two uses; each can also be a schematic for factories. It is learned like those that are looted (`docs/SCHEMATICS.md`).

## Where it is from

- **What everybody says, the price and the two times 15 days** are the client's (`conversation/lilas_dinhint`, `bestine_artist01` to `06`), and so are complexity, experience and slots of the schematics.
- **Who paints what, and where they stand:** the game's wiki, "Bestine Painting Election". It gives 28 days for the whole; the curator himself says 30.
- **What goes into a picture:** the swganh wiki's schematic pages. That of the boffa plant has no amounts; here it takes as much as two other plants of the same artist.
- **Two uses:** the same questions of architects; another page says three.
- **The place of the picture:** "on the wall just outside the curator's office" (the same). There the client has a bare wall between two lamps.

**Our own choice,** because no source says it: chance picks the three artists; one has to have heard all three before one can choose; with as many votes for several, or none at all, chance
decides; of an artist's pictures the one comes that hasn't been shown for longest. On a new server something hangs there from the first day, and the first contest begins at once.

## Settings

`museum_settings`, read when the zone starts: `contest_seconds`, `pause_seconds`, `schematic_price`. The contests are in `museum_contests`, who has visited whom and chosen what in `museum_visitors`.

## Open

- **The election of the governor's aide** between Victor Visalis and Sean Trenwell, and what changes in the city with it. The curator then has a testimony for Trenwell.
- **The four thieves** whom the curator sent people after until Publish 6 stay out: the contest took their place.
