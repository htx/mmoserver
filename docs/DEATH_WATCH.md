# The Death Watch bunker

An abandoned mine on Endor (door at -4684 4334) in which the Death Watch, a splinter of the Mandalorians, has settled, since the update of 25 May 2004: 65 rooms. Black Sun and old battle droids fight for them. Miners who aren't free dig
the mineral of which Mandalorian armor is made; in three forges behind the mines it can be made, and a jetpack.

It is one place in the world for all who are in there. The doors are the exception: a door opens for whoever has the key and those of his group who are in the bunker then, and stays open for them until they leave it.

`data/script/quests/bunker/` does the work; migration 381, written by `tools/reference/bunker_sql.py` (edit that, not the migration), has the rest: what they say (`bunker_talks.py`), who stands where (`bunker_places.csv`, and
`black_sun_places.csv` for the open), the things, what is carried.

## Sources

- The client (Publish 14): every line (`conversation/death_watch_*`, `boba_fett`), the messages and most names (`dungeon/death_watch`), the things, the building with its rooms and furniture: the workshop's tools, the medical laboratory, the
  consoles and the tool chest say which room is which.
- Three players' guides: Gair's of 2004 (the first who had a helmet made; in the swganh wiki, "Armorcrafting Guide", appendix I), Wengel's of December 2004, Snowy'V's of November 2004 to April 2005. Their way from door to door, with its turns, fits the
  building in one way only.
- The swganh wiki: level, damage, health and resistances of all who are in there, and what was looted from whom; the notes of Publish 10 on the overlord. The game's wiki for what the guides leave open (how rare the jetpack's base is).

## The way through

Rooms by their numbers in the building (room n is cell 5996314 + n).

| Door | Terminal | Opens with |
|---|---|---|
| 2 | 1, the airlock | the word of **Boba Fett**, in Jabba's throne room on Tatooine. He gives it to those who have done all that Jabba wanted. Without it droids come |
| 12, section A | 9, the room with the pit | the key of **Rageon Vart** |
| 24, section B | 17, the observation room | the key of **Klin Nif** |
| 38, the mines | at the end of the long hall 33 | the key of **Fenri Dalso** |

- **The terminals:** whoever uses one without its key sets off the alarm. One comes to look; when he is attacked he calls others; twenty seconds after them comes the man with the key, which lies on his corpse. For Fenri Dalso it is four wraiths and
  two super battle droids. Until it is over the terminal is locked.
- **Coal bins** (21, 23, 38) and a crate (7): touching one brings a super battle droid. Now and then there is a part of a jetpack in it.
- **The overlord** in 37 is behind debris. From the terminal on the balcony of 34 somebody steers a small **droid with a bomb** by speaking: `forward`, `backward`, `left`, `right` and 1 to 10, `detonate`, `reset`. In front of the debris (114 -151) it
  clears the way for ten minutes; the switch in 37 for an hour. A second overlord is in the mines (43), among many droids.

## In the mines

- **The air** hurts everybody there who has no better rebreather, but it brings nobody down. The dispenser in the laboratory (64) gives a filter, Death Watch have gel packets; the filter's own menu puts them together, and at the workbench an artisan with
  Engineering II builds it into a rebreather.
- **The ventilation:** the technician in 27 sends out a droid, if somebody protects it: to the tool chest (29) and to the exhaust (30). Twice somebody comes to shoot it. If it lives the air is good for everybody, for an hour.
- **The foreman**, Japer Witter (41), can't work: Haldo has run away with the drill's battery.
  1. **Haldo** is in 48, 50 or 55. A blow brings him to his senses, and then one can speak to him.
  2. The droid in the medical laboratory (15) has the cure. It keeps for an hour. For it Haldo gives the battery; it is also on his corpse.
  3. The treadwell in the workshop (14) cleans it: speak to it, or drop the battery on it.
  4. The drill has no water: the four pumps in 26 must all be on, and each valve also turns its neighbours.
  5. The **alum minerals**; and another crate every three days.

## The forges

| Forge | Door opened by | Makes |
|---|---|---|
| 54 | a master tailor | leggings, gloves, belt |
| 60 | a master armorsmith | chest plate, boots, biceps |
| 56 | a master droid engineer | on the third floor helmet and bracers; on the second a **jetpack**, by a master artisan |

- The door wants to see one of the minerals and a piece of bounty hunter's armor. Then there are five minutes for him and his group; when they are over all are put out of the bunker. Others wait.
- The parts are dropped on the droid, out of the inventory, in any order: the piece, alum minerals, binary liquid and protective liquid coating; for the jetpack its base, stabilizer, ducted fan, dispersion unit, injector tank and the minerals. With the first one four
  guards come.
- Then the terminal beside it: **Continue** within thirty seconds, and once more **Complete**. The piece is in the crafter's inventory, and he stands in front of the bunker; after a jetpack all of them do.
- Who is too slow or dies has failed: everybody is out. Before the hardening has begun he keeps the parts, after that they are gone.
- **Mandalorian armor** can be put on by masters of four professions: bounty hunters, commandos, squad leaders and rangers (armorsmiths' forum, May 2004; at the first helmet of a galaxy a squad leader wore it, a Trandoshan bounty hunter couldn't because of
  his species). Bounty hunter's armor and the jetpack are for all.
- The **jetpack** is a deed; it becomes a vehicle in the datapad like a speeder. Whoever calls it has it on at once, and when he gets off it is stored (guide). It hovers higher than a speeder, since its wearer hangs
  below it.

## Two errands

- **Commander D'krn** in Bestine (-1158 -3526), for Imperials: a vial of the overlord's blood, spoken of or dropped on him. 500 standing.
- A **contact of the Rebels** in Anchorhead (74 -5346), for Rebels: a scientist, held in 35. He gives a viewscreen; at the contact it is 500 standing.

## Who is there, and what they carry

| | Level | Health | Carries |
|---|---|---|---|
| Black Sun henchman, thug, guard, assassin | 76, 86, 96, 107 | 12,000 to 36,000 | inside: now and then a jetpack part, a schematic (DE-10 pistol, executioner's hack) or the pistol's barrel |
| Death Watch bloodguard, ghost, wraith | 121, 152, 178 | 44,000 to 144,000 | binary liquid and coating: 1 of 100 from ghosts and wraiths; gel packets, jetpack parts, art crates, viewscreens |
| the men with the keys | 178 | 158,000 to 220,000 | their key |
| overlord | 221 | 198,000-242,000 | always a stabilizer, seldom two; the vial of blood |
| battle droid, super battle droid | 134, 228 | 56,000-68,000, 208,000-254,000 | the latter seldom a rebreather |
| mine rat | 102 | 24,000-30,000 | |

Around 140 in all; everybody is back after four minutes (guide). **In the open** ten bands of Black Sun walk about: five on Endor, four on Yavin IV, one on Dathomir. Only they have **bounty hunter's armor** and, 1 of 500, the **jetpack's base**. One is back after two minutes, a whole band after ten.

## Reconstructed, or our own choice

- **Reconstructed:** which answer follows on which; which room is the guides' point on a map that is lost; who else is in which room, and how many; how near one can walk past them (10 to 12 m); that the men with the keys are as strong as a guide says and have
  the other figures of a wraith; the mine rat's experience.
- **Ours:** the times where the guides have none (debris, valves, ventilation, Haldo's senses, thirty minutes for each bin); chances, but for the liquids', the stabilizer's and the base's; what is on the coal bins' ground; the strength of Haldo and of the repair
  droid; how high the jetpack hovers; where the Black Sun's bands are, near places that players named; where the Rebels' contact stands, whom nobody has written down.
- **Ours: how good the armor is.** Nobody knew how much of the old piece was left in the new one. Here it protects as much better or worse than others of its kind as the old piece did, at most 60%, and keeps its condition and its weight.
- Ours: the parts stay in the inventory until the piece is made, so nothing is lost if the server goes down. Who gives one away meanwhile has failed.
- One guide gives the forges ten minutes, another five; the client only says "a few minutes". Here it is five.

## Not here

- The colour of a piece was left to chance; here it is always the same.
- The recipe for Mandalorian wine, which wraiths had: the server has no such schematic (`docs/SCHEMATICS.md`).
- The badge for the overlord is of a later time.
