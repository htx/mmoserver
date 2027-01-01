# Bestine: the museum and the elections

## The museum

Lilas Dinhint, the curator, looks for a new picture every month. For 15 days players visit three artists and say whose work they like best; then a picture of
whoever has most votes hangs before his office for 30 days, and he sells the schematic for it. In the game since Publish 6 (11 February 2004).

`data/script/quests/bestine` does the work, migration 398 has the rest, written by `tools/reference/bestine_sql.py` from `bestine_talks.py` and `bestine_paintings.csv`: edit those, not the migration.

### A contest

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

### Where it is from

- **What everybody says, the price and the two times 15 days** are the client's (`conversation/lilas_dinhint`, `bestine_artist01` to `06`), and so are complexity, experience and slots of the schematics.
- **Who paints what, and where they stand:** the game's wiki, "Bestine Painting Election". It gives 28 days for the whole; the curator himself says 30.
- **What goes into a picture:** the swganh wiki's schematic pages. That of the boffa plant has no amounts; here it takes as much as two other plants of the same artist.
- **Two uses:** the same questions of architects; another page says three.
- **The place of the picture:** "on the wall just outside the curator's office" (the same). There the client has a bare wall between two lamps.

**Our own choice,** because no source says it: chance picks the three artists; one has to have heard all three before one can choose; with as many votes for several, or none at all, chance
decides; of an artist's pictures the one comes that hasn't been shown for longest. On a new server something hangs there from the first day, and the first contest begins at once.

### Settings

`museum_settings`, read when the zone starts: `contest_seconds`, `pause_seconds`, `schematic_price`. The contests are in `museum_contests`, who has visited whom and chosen what in `museum_visitors`.

## The elections

Two men want to work with the governor, Tour Aryon: Victor Visalis, Officer of Defense, who wants more stormtroopers, and Sean Trenwell, Director of Commerce, who wants markets, historians and art. The
people of Bestine decide, every 24 days. In the game since Publish 6 as well. Migration 400, written by `tools/reference/bestine_election_sql.py` from `bestine_election_talks.py`.

1. **Join a campaign.** Both are in their offices in the capitol, Visalis at the front, Trenwell at the back. One gets the disk of the campaign.
2. **Find evidence of a good deed** of his. His secretary tells where. One piece is enough.
3. **Vote** with the governor, once. She keeps the evidence. If one has something for both, she takes the one for Visalis: whoever wants to vote for Trenwell throws it away.
4. **After seven days** the votes are counted. The winner is in office until the next election is over, and until then thanks everybody who has voted for him, once.

**Whoever has joined the one and wants to go over to the other** has to bring him something against the first. That is the only use of what speaks against somebody.

| | For Visalis | Against Visalis | For Trenwell | Against Trenwell |
|---|---|---|---|---|
| in the capitol | the terminal in his office | the desk in his office; the trooper TL-017, in the hall | | the terminal and the desk in his office |
| in the town | the mother in the slums, the director of the orphanage by the hospital | a Hutt's man in the cantina, for 200 credits | the curator of the museum, his housemaid, the new market place | his teacher at the Commerce University |

**His thanks,** by chance: from Visalis a loyalist's necklace (75 of 100), an Imperial banner (24) or a rare painting (1); from Trenwell a statue (75), an ornate rug (24) or a sword (1).

Everybody else in town who has something to say about it says it: eleven with rumors, four in the capitol.

### Where it is from

- **What everybody says** is the client's (`conversation/victor_*`, `sean_*`, `keanna_likyna`, `indigo_siyan`, `tour_aryon`, `bestine_rumor*`, `bestine_capitol*`), the evidence too (`item_n`, `item_d`), and where the terminals and desks are
  (its world file). Which answer leads where follows from what they say.
- **Seven days in about 24, which evidence she looks at first, the rewards and that they are common, rare and "unimaginably rare":** the game's wiki, "Bestine Political Election". How often that is, in numbers, is our own choice.
- **Our own choice** besides: with as many votes for both, or none at all, chance decides, and so it does on the first day of a new server; the governor keeps the evidence, and the new candidate keeps what one brings him against the old one; the sword, whose
  values no source has, is as good as a plain one.

### Settings

`election_settings`, read when the zone starts: `election_seconds`, `pause_seconds`. The elections are in `bestine_elections`, who has done what in `bestine_voters`.

## Open

- **What changes in the city with the winner:** more stormtroopers and the hunt for the Tusken Executioner with Visalis, merchants and the wreck of the Red-Sin Valon with Trenwell. Their lines about that are left out until then.
- **The four thieves** whom the curator sent people after until Publish 6 stay out: the contest took their place.
