# The Corellian Corvette

A blockade runner in deep space, since the update of April 2004: nine jobs, three for each side, for up to ten people and one hour. Every group has a ship of its own (`docs/DUNGEONS.md`). Nobody is meant to do it unhurt: who dies wakes up in the room
behind the airlock and goes on.

`data/script/quests/corvette/` does the work; migration 393, written by `tools/reference/corvette_sql.py` (edit that, not the migration), has the rest: what they say (`corvette_talks.py`), who stands where aboard (`corvette_places.csv`), the
things, the landspeeder. **It needs the zone `dungeon1`.**

## Sources

- The client (Publish 14): every line (`conversation/corvette_*`), the messages (`dungeon/corvette`, `dungeon/space_dungeon`), the nine who give the jobs, the papers, and above all its world: the 48 ships with their three kinds of furniture (the
  Alliance's tapestries hang in the ship for the Imperials, the Empire's in the one for the Rebels), and the 27 things in caves, bunkers and houses of ten planets in which the papers are, each at its place.
- Two players' guides: "Corellian Corvette, your waypoint guide" (27 April 2004: who stands where, where the papers are) and "Corvette complete guide" (26 July 2004: the ways through the ship, turn by turn, the codes, the machines, the cupboards).
  Their turns fit the rooms in one way only.
- The swganh wiki: level, damage, health and resistances of the novatroopers, CorSec's special forces, the Rebels' officers and the corvette's super battle droids; how the AV-21 is made. The game's wiki: the droid with the spare part, Klaatu's,
  Velso's and Darkstone's places, and who gets a reward.

## The jobs

| Side | | Given by | Papers to look for |
|---|---|---|---|
| Rebels | rescue Ian | Adar Tallon, near Tyrena on Corellia | the Bloodrazors' ship (Lok), the Warren (Dantooine), the prison (Dathomir) |
| | destroy the ship | Master Sergeant Crowley, near Kor Vella | the Imperial base (Lok), the Cobral bunker (Rori), the prison (Dathomir) |
| | kill its commander | Pashna Starkiller, near Bela Vistal | Fort Tusken (Tatooine), the Geonosian laboratory (Yavin IV), the Mokk's village (Dantooine) |
| Empire | kill a Rebel officer | Lt. Sabol, near Bestine on Tatooine | the old Rebel base (Dantooine), the Afarathu cave (Corellia), the wreck of the Tzarina (Dathomir) |
| | rescue Dr. Bledsoe | Colonel Darkstone, Imperial oasis on Tatooine | the Woolamanders' palace (Yavin IV), the rogue CorSec base (Corellia), the droid engineer's cave (Lok) |
| | destroy the ship | Lt. Velso, Emperor's Retreat on Naboo | Anchorhead (Tatooine), the Janta cave (Dantooine), Erran Sif (Talus) |
| Jabba | kill a CorSec officer | Bronell, in the palace | Binayre pirates (Talus), the pirates' bunker (Naboo), Canyon Corsairs (Lok) |
| | destroy the ship | Bruce McBrain, in the palace | the maulers' house (Naboo), the rogue CorSec base (Corellia), the Nightsisters' slave mine (Dathomir) |
| | rescue Vledmo | Yondalla, cantina of Wayfar | Lord Nyax' bunker (Corellia), the Korga cave (Endor), the Kahmurra laboratory (Talus) |

1. **The papers.** One of the three is the right one. Which place has it is different for each player and each time (reconstructed: the guides only say that it has to be "the right one"). Papers can't be given away. A wrong one is taken all the same:
   100 points of the side's standing ("come back and get some faction"), from Jabba's people 1,000 credits; the amounts are our own choice. Once for each.
2. **The travel authorization.** It is shown to a pilot: Lt. Lance in the Rebels' hideout on Corellia, an Imperial pilot by the shuttle at the Emperor's Retreat, Klaatu behind Jabba's palace. He flies no more than ten, and the first two only members of
   their side. Everybody of the group within 60 m is asked; who says yes within two minutes comes along. The form isn't used up before the job is done, so that nobody has to begin anew because he failed: our own choice. Using it
   anywhere says where the pilot is.
3. **The reward**, at the giver: the schematic of the landspeeder AV-21. Everybody who leaves the ship after the job is done and within the hour can fetch it, also who hadn't taken the job, and has the badge.

One job for the corvette at a time; each as often as one likes. Who gives it up loses papers and form.

## Aboard

Rooms by their numbers in the building. One begins in 1, behind the airlock. What one has opened is open for all of the group.

| | |
|---|---|
| **The elevator to the officers** (57), for every job | it is dead. The switch is in the meeting room (38), that room's keypad is dead too, and the **security console** for it stands in the engine room's cellar (28) behind a surge of electricity. In a closet of the barracks (8) is a broken astromech with a **maintenance module**; dropped on the R4 in 28 (not in a fight) it lets him cross the room and end the surge. Who is hardy enough can run to the console: 1,000 damage a second (reconstructed) |
| **Destroy** | the chest in the first cabin of the upper deck (21) has **Operations Disk #4**; with it the computer in the gallery (24, far left) starts again and prints the **bridge's code**. Smugglers with Slicing I need no disk. The **fuel** to the highest (27), the **hyperdrive** to the lowest (47), then on the bridge (66) the **engines** to the lowest. If one of the first two is wrong they go back to where they were. The machines show a list instead of three buttons; whoever closes it without choosing has set the middle value |
| **Kill** | the computer in the radar room (46) has the code of the **port side quarters** (65), where the officer is with three others |
| **Rescue** | the computer in the lower turret (60) has the code of the **prison** (63): three people, and each has to be spoken to. They don't while one fights |
| **Away** | the four **escape pods** at the ends of the long corridors (34, 39). Before the job is done too, but there is no way back |

- **Who is there:** 93 on each ship, weak ones near the airlock, captains and worse beyond the locked elevator; battle droids and super battle droids in the engine room (24), a cabin (22) and a closet (49). Two of the officers that a knight's trial asks for (`docs/JEDI.md`): in 22 and 65. Who belongs to which ship and how strong
  they are: the wikis; who stands where: reconstructed. The client knows names of Rebel sailors, engineers, mates and commandos of whom no source says how strong they are; they are like CorSec's and the Empire's of that rank. Nobody comes back before the hour is over: our own choice.
- **Four cupboards** with one thing each for whoever opens it first: in 22 and 49, a broken astromech in 49, and one in the armory's back room (55), whose code the computer in the gallery on the right prints. Mostly Crash n' Burn or Giggledust, an
  FWG5, a Ryyk blade, a stun baton, an E-11; "1 in every 10 trips" the **power plant** of the AV-21, a little more often the stabilizer for the berserker rifle, more often that rifle's schematic. The rest of the odds is ours.
- The **journal** in 21, a log in 22, two more computers in the gallery and the code of the starboard quarters (64, from 45) have the client's texts; where they stand is reconstructed.
- **Time:** the ship says every five minutes how much is left, in the last ten every minute, then at 90, 60, 30 and 10 seconds. Nobody can stay longer.

**The AV-21** is made like the X-34, by a master artisan with the weapon and droid tool at a weapon station, out of the same metals and one power plant; its schematic is good for one (reconstructed). The deed calls a speeder of 25,000 points.

## Numbers

NPCs 25601-25650, things 9901-9933, talks 2991-3011, quests 12871-12882 (`corvette_<side>_<work>`: step 1 the papers, 2 the ship, 3 the reward; `corvette_papers_<side>` pays for a wrong one), draft slot 30601, draft weights 1850.

## Not here

- The bantha doll and the Rebel shirt of the cupboards: which things these were isn't known. Key cards for the doors: the client has a sentence about them, no source more.
- CorSec's anger at those who work for Jabba: the later game took 5,000 points of its standing for it; for 2004 no source says so. Whoever kills CorSec's people loses standing as anywhere.
- "Loading..." for the pilots' flight and a picture of it: there was none.

Other places that waited for it: the way to the Village counts nine more badges and asks for five now (`docs/VILLAGE.md`, migration 394); the knights' tenth trial (395); a smuggler's slicing of the computer.

Tests: `park_unittest.cc` (the papers, the machines, doors, the clock, the cupboards), `mmoserverdb/tests/dungeon_test.py`; `docs/TEST_PLAN.md`, T91-T94.
