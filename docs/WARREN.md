# The Warren

Colonel Bors Teraud's research base on Dantooine (door at -552 -3833), since Publish 3 (8 October 2003): a bunker of 87 rooms on five floors. An Inquisitor was sent there and hasn't come back; Teraud makes cyborgs of
animals and people, and what he has made is loose. There are two badges in it: one for the widow of a worker, one for the proof that Teraud is a traitor.

It is one place in the world for all who are in there, not one for each group. What somebody opens is open to everybody, for a time.

`data/script/quests/warren/` does the work; migration 378, written by `tools/reference/warren_sql.py` (edit that, not the migration), has the rest: what they say (`warren_talks.py`), who stands where
(`warren_places.csv`), the things.

## Sources

- The client (Publish 14): every line, message and note (`theme_park/warren/warren`, `warren_system_messages`), the things and their descriptions (`warren_item_n`, `_d`), the names of the people, the building with its rooms and
  furniture, and in its world file where every corpse, chest, terminal and lift stands, with the number it has.
- "Warren walk through", a players' guide (posted on 14 August 2004), and what others wrote below it; a badge guide of 28 October 2004.
- The swganh wiki: the things, who belongs to whom (`NPC Factions`), the notes of 16 and 22 October and 13 November 2003 and 21 October 2004.

## The way through

Rooms by their numbers in the building (room n is cell 8575671 + n).

1. **O'Evitt Piboi**, an escapee, walks about within 250 m of the door. He gives the **pass key** and the place, as often as one asks. The key opens the door once (`ACCESS GRANTED`); without one the client doesn't let anybody in,
   and he is told. Who logs in inside is inside.
2. **The barracks** (13): in a corpse, a locker, a magnetically sealed container and a metal chest the four **pass keys of the lift**; on the other corpse the **farewell letter**. At the lift (14) a third corpse has the **turret disk** with
   the code of the day.
3. **The turret** in room 24 kills whoever comes out of the lift there, with one shot, two seconds after he comes in. Spoken in the control room beside the droid laboratory (20), the code switches it off.
4. **The master control room** (25) has a terminal in each of its four rooms, and each takes one of the pass keys. With all four the **lift down** (15) goes. Up it always goes.
5. Down there **evidence** can be downloaded from four terminals: 31, 56, 58 and 86, behind Teraud. The lift in 35 is a short cut once one knows the way.
6. **Mirla** (54) hides behind the round room (52), whose exit is blocked by **debris**: shoot it. She gets the letter, for the badge of compassion (`warren_compassion`), and knows the word that opens the **Inquisitor's cell** (47),
   spoken before it in 46; Jerrd Sonclim guards it. The Inquisitor's disk says where the evidence belongs.
7. **The reactor** is about to blow, and as long as it is the way to Teraud (77) is shut. M'anx Try (43) says what to do: two **control rods** from the basement (75, 76), past the altered AT-ST (74); two **override switches** (40, 45) open the
   core's room (44); a click on the core puts both rods in.
8. **Teraud** (87), and in his study (86) his journal, the fourth disk.
9. **Captain Heff** in the hall of Theed's palace on Naboo (-5504 4504) takes the four disks for the badge `warren_hero`, and brings 200 standing with the Empire. Rebels get both too.

## What comes back, and when

| | |
|---|---|
| Corpses, chests, rods, terminals | never empty: everybody finds his own, one at a time |
| The lockers in 26, the crates in 32, the drum in 63 | 30 minutes; what is in them is for whoever opens them first: 40 to 160 credits and one thing (junk, a stim or a weapon; components or broken gadgets). Ours |
| The turret, with another code | 30 minutes after it was switched off. An old disk is worth nothing then; the corpse has a new one |
| Each lock of the lift | an hour |
| The debris | 30 minutes, not while somebody is in the passage |
| The cell, with another word | 30 minutes |
| The two switches; the reactor, and the way to Teraud | 30 minutes each. All who are in there hear the warning |
| Everybody who fights | 10 minutes; Teraud, Doctor Knag, the guard too |

Doors that shut again never lock anybody in.

## Several groups at once

- Nobody takes anything away from others: the letter doesn't have to be waited for, everybody gets his own.
- What is open is open for all; those who come later save the way.
- The disks can be given to others, as they could: the captain takes them from whoever brings them.
- They all fight each other in there: the Inquisitor's stormtroopers the loyalists, cyborgs and escaped animals, the droids the scientists.

## Who is there

Crazed workers and scientists 10; escaped animals 9 to 18; droids 18; loyalists 20, their cyborgs 24, commanders, droidekas and the spider droid 30; stormtroopers 22; cyborg animals 18 to 26; the altered AT-ST 45; Knag 30; Teraud 50 with
18,000 to 22,000 points. Around 200 in all.

## Reconstructed, or our own choice

- From the guide: who is in the first hall (a dozen), the barracks (12 huurtons, 8 workers), the great hall (more than 15, fighting each other), the basement; an hour for the lift, half an hour for the way to Teraud. From the client which
  kinds there are. **Reconstructed:** who is in the other rooms, how many; all levels and strengths but the crazed scientists' and the slice hounds' (2004 guide). Points, damage and experience are those of the server's other creatures of
  their level.
- Which terminal is which: from the guide's way through the rooms, the world file and the furniture. The terminal in 67 as the encryption key's: ours.
- **Ours:** that everybody finds his own. In the original each thing was there once and came back after 20 minutes, 30 or an hour; the letter was camped by so many that the publish of 16 October 2003 changed it. Players came back after 30 minutes or an
  hour, here after 10: the hall is empty for less long, and the zone filled sooner after its start.
- Ours: the codes are three letters of the galaxy's alphabet ("esk yirt besh"); capitals and commas don't matter. In the original they were words from a list that nobody wrote down.
- Ours: how long the turret, the cell and the switches stay open (the guide has only "about 30 minutes" for all of it), and the 200 standing (a player of 2004 got "Imperial faction" and doesn't say how much).
- The four disks are things in the inventory. The original kept them in the datapad, which here only holds waypoints, vehicles, pets, ships and schematics.

## Not here

- Nobody needs the encryption key and the Inquisitor's disk; they weren't needed in 2004 either.
