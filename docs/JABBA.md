# The jobs in Jabba's palace

27 jobs of seven givers, one after the other, from Reelo Baruk by the door to G-5PO in the throne
room (Tatooine, 5.9 km west and 6.2 km south of the middle). It was in the game from the start; this is how it was in
early 2005.

`data/script/quests/jobs.cs` does the work, for any series of such jobs, as the two sides' (`docs/FACTION_PARKS.md`); migrations 241 and 250 have the
tables, 242 what is Jabba's, written by `tools/reference/jabba_sql.py` (edit that, not the migration).

## What the sources say

- The client (Publish 14) has every line of the givers and of those they send to (`theme_park_jabba/`), what each job is
  (`quest_details`), the warnings at the palace's doors and the record keeper's talk.
- Two guides (April 2005, and the wiki's page about the time before the NGE) agree on the pay, the order and the standing.
- Player reports of 2004, in databases of the time: how strong the enemies are, how far away.

## How it goes

A giver talks work when all before him are through; until then he sends the player away. On accepting, a place 850 to
1250 m from the palace's door is chosen, clear and even, and a waypoint made. Whoever has to be there
appears when the player is within 120 m (a warehouse: 350 m), and is gone when he has been away for a minute.

| Kind | Done when |
|---|---|
| `kill` | the target is dead, or all of them (`all_die`) |
| `take` | the target is dead: what he had is in the inventory |
| `deliver` | he was spoken to; he takes the thing, or gives one, or both |
| `escort` | he has come along (`docs/SCRIPTING.md`, "Followers") and is through the palace's door, alive |
| `destroy` | the warehouse is blown up: use the terminal in its hall and be out in 30 seconds. With somebody still inside it doesn't go off |
| `steal` | the crate in the rear right room is opened |

Then back to the giver, who has the pay. Whoever fails (somebody he should have brought or spoken to is dead) hears about it there and
can take the job again; so can who tells the giver that he wants to start over. What he was given for a job is taken away
then, wherever it is. Members of the group who have the same job and are within 80 m have done it, too.

| Giver | Credits | At the last job |
|---|---|---|
| Reelo Baruk | 50, 150, - | 25 standing; parts for weapons |
| Ree-Yees | 250, 350, - | 50; Mabari steelweave helmet, chest plate or pants; the inner palace opens |
| Ephant Mon | 450, 550, - | 75; a portrait or an advertisement |
| Porcellus | 650, 750, - | 100; schematic of the crafter's apron; the garage opens |
| Barada | 850, 950, - | 125; Gamorrean battleaxe; the throne room opens |
| Bib Fortuna | 1050, 1150, 1250, - | 150; schematic of the dancer's leotard or the demolitionist's belt |
| G-5PO | 1350, 1450 ... 2000 | 200; schematic of the featherweight FWG5 pistol, the badge; Jabba's own rooms open |

Of several things chance gives one. The schematics can be used three times (`docs/SCHEMATICS.md`); of the four aprons chance picks one when it is learned. The parts for
weapons add their values to what is made with them.

The seven givers have the client's sign for people with a quest (`docs/QUESTS.md`).

8-LOM, outside by the door, lets a player begin anew: all jobs can be done and are paid again, the standing stays.

## Settings

- `quest_series.standing`: with less standing with Jabba nobody gives him work. -1000 (the guide of April 2005); players of 2004 needed
  about 0.
- `quest_series_rooms`: the closed rooms. Without its rows the whole palace is open.
- `quest_rewards`, `quest_jobs`: pay and enemies.

## Reconstructed, or our own choice

- Our own: where in the palace Reelo Baruk, Barada, G-5PO and 8-LOM stand; what the people one meets look like; the 3000 points of
  those who come along; which building the warehouse is and what is used in it; which rooms are Jabba's own; 80 m for
  the group; for which jobs all enemies have to die.
- Reconstructed: how strong the enemies are; the Mabari armor's +3 ranged and +5 stun defense; the battleaxe is as good as the best ordinary one.
- The sources disagree whether Sirad Far has enemies around him at the sixth job (here: nobody), and whether he attacks at the
  ninth (here an assassin does).

## Open

- The grenadier's half of the demolitionist's belt does nothing yet: grenades have no skill mods of their own here (`docs/SCHEMATICS.md`).
