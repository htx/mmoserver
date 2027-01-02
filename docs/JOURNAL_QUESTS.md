# The quests of the client's journal

Twelve quests on the ground are in the original client's own tables (`datatables/questlist/quest`), all of the spring of 2005 (Publish 13 and 14): "Shuttle Crash" and "Black Sun Plots", two defectors, "Enough!!" for
each side, the first two parts of "Secrets of the Syren" for three sides, Bestine's "Safety Measures" in five parts, and "Bark Mite Samples". The journal shows each of them with its tasks, counters and clocks.

`data/script/quests/journal/` does the work; migration 403, written by `tools/reference/journal_sql.py` (edit that, not the migration), has who speaks, what they say (`journal_talks.py`), the camps, what is paid and the three
missions in space.

## Sources

- The client (Publish 14): every task with its place, whom to kill and how many, chances, times, credits, standing and things (`datatables/questtask/quest/*.iff`); what is said (`conversation/c_*`, `lf_*`); the journal's words
  (`quest/ground/*`); the missions in space (`spacequest/assassinate/c_*`); the wrecks, corpses and datapads at their places (the world's scenery).
- The game's wiki: where Gerak, Ceth Laike, C-3TC, Selan Ellison and Amarent Loren stand, the camps of "Enough!!" and of the brigands, whom one meets in space, that an Imperial can be refused nothing by the clerk.
- Patch notes of 9 March 2005 (who of the three gives "Secrets of the Syren", and in which cantina) and 24 March 2005 (the second part, Jom Irimore, Jaek Vercet and Teslo Ten'doora).
- Eight of the people stood at their places already in the base data.

## The quests

| Quest | Who gives it | What for |
|---|---|---|
| Safety Measures 1-5 | Gerak Vurtimis, Bestine (-1254 -3617) | ten worrts, ten rills, twelve crates from brigands (1145 -3920), a datapad from them, their leader: 250, 250, 500, 500 and 2,000 credits; a camp kit |
| Bark Mite Samples | Risha Sinan, Restuss | samples of five kinds of mutant bark mite from the cave at Rori 3572 5424: 7,700 credits; the schematic of the diagnostic screen, or three stimpacks |
| Shuttle Crash | C-3TC, Moenia (4723 -4935) | his master: the port, a clerk in Tyrena (who wants 1,000 credits, or is frightened at the price of 50 points with the Empire), a wreck on Talus: 1,000 combat experience, 3,000 credits, blue rug adhesive |
| Black Sun Plots | Valance Serth, Talus (-2390 2028) | the camp at Talus 5353 5632 (2,000, 1,500 and 1,000 credits), their transport, the droid's memory: 1,000 experience, 1,000 credits, the schematic of the droid head |
| The Imperial defector | Jom Irimore, Tyrena (-5520 -2631), for Rebels and those of no side | a phrase from the broken bridge (-4296 3801) to Teslo Ten'doora in the Rebels' hideout within twenty minutes: 5,000 credits, 100 points with the Rebels, 100 less with the Empire |
| The Rebel informant | Jaek Vercet, Moenia's hotel, for Imperials and those of no side | the same from Naboo 4653 -4412 to Lt. Allard Lissara in the Emperor's Retreat |
| Enough!! | Ceth Laike, Talus outpost; Acun Solari, Tyrena's cantina | a wreck, an ambush (1,000 credits, 25 points); fifteen of one gang, ten marks of the other, a mission in space for pilots: 5,000 credits, 100 points |
| Man Down! | Veega Madish (Tyrena's cantina, Rebels), Jevan Monsul (Bestine's, Imperials), Tyla Jinn (Theed's, no side) | the wreck on Rori (0 2012), Doctor Vang, a corpse |
| More than You Bargained For | the same | Kaila Min in Narmle's gambling hall, only at night; an ambush in three waves (who dies or runs away is told of it anew); the chemist in the Black Sun's outpost: 5,000 credits, 100 points with one's side, the schematic of the shisa |

The defectors and "Enough!!" can be done again, the latter after an hour. The story of the Syren ends where the client of April 2005 ends.

## How it works

- `engine.cs`: a quest is a list of steps, each with the tasks of the journal that are on and those that are done, where to go, and what to kill. The keeper does what they have in common on every planet: who comes to a place, what
  is killed (by everybody who has hurt it), the waypoints, the counters. What a hunt pays at once is a quest of its own that the journal doesn't show (`lf_deadmite_queen`).
- `Quest.Tasks` (`src/Scripting/Quests.cs`): a script says which tasks the journal shows, where its steps aren't simply the client's tasks. `Quest.ShowCount` and `ShowTime` send what stands below a task ("Killed: 2/10").
- `World.IsNight`: the client has day and night by the zone's clock and the length of a day in the planet's terrain; its last three tenths are night.
- Each mission in space is one of the pilots' (`docs/SPACE.md`), started on the ground. Who doesn't fly gets the same without it: the officer's words have an answer for that, and Valance says the camp was the end of it.

## Our own choice

What Gerak and Risha give at the end (the client has "take this" and "this schematic"); where the brigands' second and third camp are (1620 -4240, 2090 -3650), as the wiki has only the first; where Jaek, Jom's defector, Risha,
Doctor Vang (Mos Eisley's medical center, near the corpse) and the chemist stand; how strong the hirelings are (level 12); the Binayre's ships; points in space; that an attack ends when its victim is 120 m away.
