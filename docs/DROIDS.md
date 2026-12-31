# Droids

A player's droid: made by a droid engineer or bought as a deed, kept in the datapad, called, taught and used. Since Dec 2026 (KNOWN_ISSUES #238 to
#242). The numbers are the swganh wiki's unless a line says otherwise: its pages "Droid Models", "Initializing Droids", "Droid Commands", "Droid Power
Usage", "Droid Healing", the pages "... Module Usage" and those of the schematics. The names and texts are the client's (`string/en/pet/pet_menu.stf`,
`pet/droid_modules.stf`, `npc_reaction/flytext.stf`, `obj_attr_n.stf`, `tool/customizer.stf`). *Reconstructed* means it follows from sources that don't say
it outright, *ours* that none says anything.

## What every droid does

- **From a deed:** its menu makes the control device in the datapad (`sf_DroidCreate`: the deed goes and the droid comes, or neither). Five at most.
- **Calling** takes 15 seconds and ends with a fight; in towns, camps and buildings it is there at once. Not in a fight nor for 30 seconds after one, not on a mount, not in somebody else's house. One at a
  time. It can be called anywhere else, also far from a city: "players will no longer be required to be in camps" (notes of publish 7). Vehicles and pets are called the same way (`docs/PETS.md`).
- **Storing** from its menu, the device's, or by the word for it; not for 30 seconds after a fight. It is stored by itself when its master travels, logs out, or has
  been gone for two minutes after a lost connection.
- **Teaching:** choose a command under "Program", then say the word, 2 to 30 letters. It answers to that word only, spoken within 45 m (reconstructed) or with
  `/tellpet` within 90 m, also with its name before it or in brackets: `(Rex) stay`.
- **A name:** four commands taught one after the other that begin with the same word: "Rex come", "Rex sit", "Rex watch", "Rex go". Letters only; names that
  players can't have are refused. Droids that can talk (3PO, LE repair and surgical droids) keep theirs.
- **Commands:** follow, follow other, stay, guard, attack, friend, patrol with up to ten points 50 m apart, clear the points, two formations, store; ranged attack for
  astromechs and probots, repair and recharge for those that can. Patrols walk at 1.5 m/s, a column goes 2.5 m behind, a wedge 6 m (all reconstructed). Who is
  its friend can say follow, stay, attack and so on, but not store or teach it.
- **Fighting:** DZ-70s and probots always, astromechs and LE repair droids with a combat module. Damage, speed and accuracy grow with the health and the
  rating. It fights what its master could fight, other players only in a duel or as an enemy, and stays within 64 m (ours).
- **Out of action** it lies for two minutes before it can be brought up by its master ("Incapacitation Recovery" in the device's menu); after four minutes it is stored. A deathblow
  of a creature costs two points of vitality.

| | Health, action, mind | Fights |
|---|---|---|
| R2, R3, R4, R5 | 1125-4500 | with a module |
| DZ-70, probot | 800-3200 | yes |
| LE repair droid | 1500-6000 | with a module |
| Binary load lifter | 1200-1400 | no |
| 3PO, mouse, power, surgical, treadwell | 45-55 | no |

A crafted droid has the share of it that its chassis' capability level says: 0 to 50, advanced models 50 to 100. One point of each comes back a second,
stored or not.

- **Vitality:** below 75, 50 and 25 it has three quarters, half and a quarter of its health. A vitality pack brings it back to its most, which falls a little: by a
  5th, 10th or 15th of what is missing for packs below 50, below 75 and above. 62 of 63 tests that players wrote down agree. A pack that says nothing of its
  strength counts as 25, 55 or 85 (A, B, C; ours).

## Power

A full battery lasts four hours, two with auto-repair on; effects, a song and the barker take 0.4% a minute each. A corpse, a trap, a stimpack or a repair takes 0.5%
(ours). From 10% on the droid warns once a minute (ours), at 0% every 30 seconds: then it does nothing but the crafting station, the storage and
the memory. "Recharge" takes a charge of a battery in the inventory, within 7 m, and heals its mind; a power droid's "Recharge other" does the same for 10% of its own power.

## Modules

Modules of a kind add up. Storage, data, armour and medical modules come in six levels, one for each two points.

| Module | What it does |
|---|---|
| Item storage | 1, 2, 4, 6, 8, 10 things; no containers. Its master's only, within 8 m. Things can be dropped on the droid itself |
| Data storage | a memory of 20, 40, 70, 110, 125, 150: manufacturing schematics, one unit each (ours) |
| Crafting station | clothing, food, structure, weapon, space: a private station within 15 m |
| Medical | a place to heal within 15 m as good as 55, 65, 75, 85, 100, 110% of a hospital |
| Auto-repair | its points to itself and the droids of the group within 32 m, every ten seconds |
| Repair | takes the wounds off another droid's health and action |
| Harvest | `rating / (3.55 x (1 + creature harvesting / 100))` percent more of a corpse, into its storage first; for a Novice Scout. Meat, hide, bone or any, on command or by itself |
| Traps | half its rating in charges of one kind; thrown for a Novice Scout who could throw it himself, every 5 seconds, its rating added to his |
| Stimpack dispenser | A stimpacks, loaded by somebody with Pharmacology IV; for its master and his group, every 60 / speed seconds. `/requeststimpack` |
| Detonation | 150 to 200 points for each of its rating within 17 m (players a quarter), 10 more on a mouse droid; for a Novice Smuggler or Bounty Hunter. `/detonatedroid`. The droid, and what is in it, is gone |
| Merchant barker | a line of up to 128 letters to each who comes within 20 m, once a minute at most, and a waypoint to take away; Advertising IV |
| Effects | six of them in ten slots, each with 3 to 60 seconds; Novice Dancer or Musician |
| Playback | a song for each module: its master plays it for 30 seconds, then the droid has it. A Novice Musician records, anybody plays it |
| Armour | 4, 8, 12, 15, 18, 20% against everything but lightsabers |
| Combat | up to a rating of 600 |
| Structure maintenance | 2, 6, 9 or 10 structures, given to it at their terminal ("Assign Droid"); from a rating of 11 also on other planets |
| Personality | one of six for droids that can talk: teaching it is a conversation (migration 268), and it says something in fights and now and then |

- **A maintenance run:** choose a structure, say how much, then "Go". The structures have the money at once, from the bank or the cash, and the droid is away for 15 to 48
  minutes, 100 for another planet, and comes back with an empty battery. Another planet costs 500 credits more (ours).

## Repair and paint

- **Damage kits** (everybody) and **wound kits** (Novice Droid Engineer), within 6 m, every 15 seconds: `/healdroiddamage`, `/healdroidwound` or "Use". Half for health,
  half for action, and what one doesn't need for the other. 140 mind (what healing costs; ours).
- **A customization kit** paints the body or the trim. Its master's droid, or one of the group (the game asked for the master's consent; there is no `/consent` here yet).
  The colour is picked in the client's own window (`UIColorPicker`). Everybody has 16 colours, more with the skill mod "droid customization" (ours). They last for 2000 calls; from the fifth last one the droid says so.

## Making them

Migration 266 repairs the schematics: five advanced models asked for the finished deed of the same droid, 22 slots for modules and armour for a part of a ship.

- A slot takes what the client's data has it for: any module, any but a combat module, armour, a personality, a cluster. A cluster of modules hands on what is in it.
- The deed has the sum of its parts as attributes (`Common/DroidRules`, `DroidPartOf`), and the droid has the deed's.
- **Colours** can be chosen when the droid is made. They are the client's: `index_color_1` for the body, for some models `index_color_2` for the trim.

## Where it is

| | |
|---|---|
| `src/Common/DroidRules` | the figures and words, with unit tests |
| `DroidManager` | their life, saving, commands (`DroidCommands.cpp`), modules (`DroidModules.cpp`, `DroidPerformance.cpp`, `DroidMaintenance.cpp`), repair (`DroidRepair.cpp`) |
| `DroidDevice`, `DroidObject` | the control device; the droid that was called, which walks with `gFollowers` and fights as NPCs do |
| `Companions`, `CompanionObject` | what droids and pets do alike: calling, storing, following, guarding, patrols, names, being down |
| Tables | `droids` (a line for each), `droid_types` (the models); what it carries is in `items`, in a container that belongs to the device |
| Numbers | device 4398046511104 + 8 x `nr`, the called droid one more |

The line is written when something changes, every five minutes and when the droid is stored. After a crash of the zone the droid is in the datapad, with what was in it.

## What is open

- **Group:** the group list knows players only; the command shows that it isn't understood.
- **In a ship:** astromechs and their programs are there (`docs/SPACE_DROIDS.md`); the interplanetary survey droid isn't. A bounty hunter's droids (`docs/BOUNTY_HUNTER.md`) don't work there, as the client says.
- **Data disks** in its memory: they belong to the warren, which isn't here.
- **`/consent`** for painting, see above.

## Questions

- The wiki also says that somebody who is no creature handler has to store his droid before he calls a vehicle. Here both can be out.
