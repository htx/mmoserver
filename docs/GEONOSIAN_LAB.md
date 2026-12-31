# The Geonosian laboratory

A hidden research facility in a mountain of Yavin IV (opening at -6449 -400), since February 2004: 44 rooms. Geonosians bred stronger animals there for somebody in the Empire; an earthquake has let them out and
shut the doors. Crafters came for what is in there: power cubes, cores, two weapons, and the acklay at the end.

It is one place in the world for all who are in there. The doors are the exception: each opens for whoever has the code, the key or the knack, not for those with him.

`data/script/quests/laboratory/` does the work; migration 380, written by `tools/reference/laboratory_sql.py` (edit that, not the migration), has the rest: what they say (`laboratory_talks.py`), who stands where (`laboratory_places.csv`), the
things, what is carried.

## Sources

- The client (Publish 14): every line (`conversation/biogenic_*`), the messages and the names of the things (`dungeon/geonosian_madbio`, `item_n`, `obj_n`, `terminal_name`, `mob/creature_names`), the window of the keypads, the building with its
  rooms and furniture. The codes are in what the survivors say.
- "Geonosian Caves walkthrough" in the game's wiki, a players' guide: the way, what is on the shelves, where the gas and the electricity are. It is of a later time: the reek and the nexu, and the acklay's half an hour, are not from 2004.
- The swganh wiki: level, damage, health and resistances of the inhabitants, who carries what (its listings of looted parts and schematics), what the parts add, where the three are who tell of the place; the update notes of 26 February 2004:
  pets are allowed past the first room, the fire spiders come back after an hour, the acklay after two.

## Who tells of it

- **Lt. Harmon Vintollo** in Kaadara (Naboo 5093 6753), to those with a good name with the Empire; **Teraeza Furloti** in the hotel of Tyrena (Corellia -5169 -2510), to those with a good name with the Rebels. Both only know that one should ask at the
  mining outpost.
- **A miner** in the mining outpost on Yavin IV (-325 4862) has seen the opening. He gives a waypoint, and buys Geonosian relics, 250 credits each.

One can also just go there.

## The way through

Rooms by their numbers in the building (room n is cell 1627780 + n).

| Door | Before it | Opens with | Who knows |
|---|---|---|---|
| 4 | 44 | 32281 | the madman at the entrance (2) |
| 6 | 5 | 12872 | the security technician (5) |
| 9 | 7 | 51892 | the worker who was digging (8), the engineer's assistant (14) |
| 24 | 20 | the hot-wired passkey | the engineer (10) makes it for the datapad that his assistant (14) has |
| 31, Genetics Lab One | 30 | 86332 | the scientist in the office (25) |
| 34, Genetics Lab Two | 33 | 11380 | the man in Lab One (32) |
| 41, the cages | 40 | 52577 | the man in Lab Two (35) |
| 43, the acklay | 42 | 78660 | the dying scientist above the cages (42) |
| 21, a bedroom | 20 | 92126 | the scientist who blames himself (23) |

- A **keypad** has room for the code and two more buttons: for a **passkey** (it opens any door but 24, once), and for smugglers to **slice** it. When that goes wrong the keypad has to be repaired before anything works on it again: click on it once
  more and stay there for ten seconds.
- What somebody has opened stays open for him until he leaves the building or logs out. Out one always gets.
- **Gas** in the hall behind the entrance (3): the valve in room 2 shuts it off. Gas before the last door (42, 43): the stabilizer beside it takes a chemical ampule. A rebreather on the face keeps both away.
- **Loose cables** in room 33: a switch before and one behind them.
- **Debris** before room 33 and a boulder before room 38 have to be shot.
- **Shelves** (three in 5, one in 25, one in 35): a rebreather, a chemical ampule, a small ball or a passkey. **Trash heaps** (8, 12, 13, 16, 25): a relic, nothing, or a shock.
- The scientist in the office gives everybody the schematic of the **DXR-6** once. The dying one gives what he could save of the data, a relic.

## Who is there, and what they carry

| | Level | Health | Carries |
|---|---|---|---|
| crazed Geonosian guard | 60 | 11,000-13,400 | power cubes, cores, schematics of the two cores, the sonic blaster, relics |
| mercenary sentry | 66 | 12,000-14,000 | power cubes, cores, schematics of the sonic blaster and the cores, the sonic blaster |
| alert droideka | 86 | 14,000-17,000 | power cubes |
| Geonosian scientist, technical assistant | 48 | 10,000-12,200 | relics |
| Imperial observer | 53 | 11,000-13,000 | |
| haywire security droid | 60 | 9,000-11,000 | |
| enhanced kwi | 106 | 27,000-33,000 | adrenal boost |
| enhanced gaping spider | 108 | 32,000-39,000 | fang, venom |
| enhanced kliknik | 94 | 22,000-27,000 | fortitude boost, chitin, shell, gland |
| enhanced kliknik in rooms 39, 42 and 43 | 109 | 34,000-42,000 | the same |
| the acklay (43) | 157 | 108,000-132,000 | bones, hide, venom |

Around 95 in all. The acklay is there since the trials of the knights (`docs/JEDI.md`); it now carries something.

| Part | Adds |
|---|---|
| Geonosian sword core, reinforcement core | 25 to the least and the most damage, 0.4 seconds faster, wounds 10%, 20 at middle range, costs 10 more of each |
| red power cube | costs 4 less of each |
| acklay bones, as a reinforcement core | 65 to the least and the most damage |
| spider fang, in a projectile feed mechanism | 15 to the most damage, 0.1 seconds faster, 4 less health |

## What comes back, and when

| | |
|---|---|
| Guards, droids, kwis, klikniks | 10 minutes |
| Spiders | an hour |
| The acklay | two hours |
| Gas, electricity | 10 minutes after they were switched off |
| Debris, boulder | 10 minutes, not while somebody is in the room behind |
| Shelves and trash | half an hour, for each player |
| Datapad, key, data | once for each visit |

## Reconstructed, or our own choice

- **Reconstructed:** which answer follows on which (the client's files have no order); where the survivors stand, but for those whom the guide names; who else is in which room, and how many; level and strength of the guards and the security droid
  (between those of the others); the experience of the animals (evenly between that of other levels).
- **Ours:** how much gas (60, before the last door 150, every three seconds) and electricity (150) hurt; every time but the spiders' and the acklay's; what the chances are, on the shelves, in the trash and on the dead; that a passkey is
  used up; that the acklay notices somebody from 40 m and not from 64, so that nobody has it on him before its door; that slicing works for a novice with 50%, 10% more for each slicing skill, 95% for a master; what the miner pays; the codes of the bedroom's door, which no guide mentions: the text has the code, and this is the one door left.
- The later guide knows a code for the engineer's door (12753). Nobody in the client's texts says it, so the keypad doesn't take it.
- The bodies of the survivors are chosen; the client only has their names.

## Not here

- What the hide, the kliknik's shell and the like do for a suit of armour: here a suit has nothing of its segments (`docs/COMBAT.md`). They have their values and fit where the client lets them. For the same reason the acklay doesn't have
  the two schematics for interwoven segments. The munition parts (gland, acklay venom) add nothing to grenades.
- The message for something else than an ampule in the stabilizer (`too_big`): for the client it is no container, so one can only use it.
- The relics have no use but to be sold.
- Pets weren't allowed before the update of February 2004; here they go everywhere.
