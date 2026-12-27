# Space

Jump to Lightspeed as it was at Publish 14: ships, the space above the planets, stations, pirates. This page says what the server does, where
that comes from, what the messages look like, and what is still missing. `docs/JTL.md` has the size of what the client brings.

## Trying it

1. `./server.sh start tutorial tatooine space_tatooine`. The space above a planet is a zone of its own, without a heightmap:
   `space_tatooine`, `space_naboo` (Naboo and Rori), `space_corellia` (Corellia and Talus), `space_dantooine`, `space_lok`, `space_endor`, `space_dathomir`,
   `space_yavin4`. Without it everything else is as before; who launches is told that the space above the planet is closed.
2. Speak to one of the nine first trainers, below. He takes you in, teaches the first pilot skill and gives you a ship.
3. In a starport, use a *Starship Terminal*: Select, Launch Ship. A ship can be launched only where it stands.
4. Fly to the station (it is ahead after the launch), hail it (Shift+C) nearer than 1,100 m from its middle, land or have the ship mended.

For tests: `SELECT sf_ShipCreate(<character>, 'prototype_z95', 8, 'Mos Eisley Starport')` makes a ship in the database; the character has it at the next login.
`prototype_tiefighter` and `prototype_hutt_light` are the other two. Without the database: `script/dev/ship_tool.cs`, not for live servers, started with
`INSERT INTO config_zone_scripts (planet_id, file) VALUES (8, 'script/dev/ship_tool.cs'), (22, 'script/dev/ship_tool.cs')`. Then "ship give" in the chat gives a ship, and in space
"ship state", "ship mend" and "ship land 8 Mos Eisley Starport" do what they say.

| Side | Tatooine | Naboo | Corellia, Talus | Skill | Ship |
|---|---|---|---|---|---|
| Rebel | Da'la Socuna, Mos Espa | V3-FX, Moenia | Captain Kreezo, Tyrena | `pilot_rebel_navy_novice` | Prototype Z95 Headhunter |
| Imperial | Lt. Akal Colzet, Bestine | Lt. Barn Sinkko, Kaadara | Hakasha Sireen, Talus Imperial Outpost | `pilot_imperial_navy_novice` | Prototype TIE Light Fighter |
| Freelance | Dravis, Mos Eisley cantina | Captain Dinge, Theed palace | Sergeant Rhea, Coronet | `pilot_neutral_novice` | Prototype Scyk M3-A Fighter |

A pilot flies for one side only; members of the other faction are not taken. Who has destroyed his ship's control device gets another ship from his trainer.

## What it does

- **Ships** (`ships`, `ship_parts`) belong to a character and stand at a starport, which is where they land. In the datapad is the control device, with the ship in it.
  Damage stays with the ship.
- **Who logs out in space is there again** when he comes back, however much later: in his ship, where it was and as it was turned, with its damage, shields, energy, ammunition and wings as they were, standing still. If another ship is there
  now, it is beside it. `ships.flies` is the zone and `ships.exit_x` to `exit_wings` the place; it is written down when he logs out and every 15 seconds while he flies, so it is right within moments after a zone was
  stopped or has fallen over, too. Nobody can hit him while his client loads ("Players are now invulnerable while loading in space, unless they disconnected unsafely and were still in the game", update notes of 16 November 2004).
- **`/logout`** takes the ship out of space at once. After a lost connection, and that is also a client that was just closed, it stays for the zone's usual time (`Zone_Player_Logout`, 300 seconds), standing still, and can
  be shot at. Who was on his way through hyperspace is on the other side when he comes back; whose ship had just been destroyed, at the station with what was patched up.
- **Nobody gets lost in space.** While somebody flies, the database has the place of the starport he came from. The ConnectionServer decides at the login in which zone he begins (`sf_ShipLogin`): if nobody runs that space, or his ship isn't
  there any more, he is at that starport and the ship, too (`sf_ShipComeHome`). Who is on the ground has no ship that flies. A zone that has said nothing for two
  seconds is asked and has one and a half for an answer (`Session::isAlive`): one that was killed is known to be gone at once, and not after the minute until its session ends.
- **"Piloting a ship"** is a state that only space gives: it was saved with the character and then forbade him most of what he can do on the ground.
- **Flying** is the client's: it knows its ship's engine and says about five times a second where the ship is. The zone tells everybody within 4 km, and puts back who is further
  on than his engine allows. A damaged engine is slower, a dead one stands.
- **What is seen of a ship** besides its hull is its parts, by their names: the client has a model for a part only on the hulls it knows it on (`datatables/space/ship_chassis_<hull>.iff`).
  A name that isn't in that hull's table is flown without a word, and without an engine to be seen (migration 285).
- **The first ships** are the client's prototypes: ordinary parts that can be changed, and a hyperdrive (patch notes of 7 December 2004: "Replaced the non-upgradeable newbie ships with new
  'Prototype Ships'"). The ships of before that day (`basic_*`) are still in the tables, for nobody: the client itself doesn't let their parts be changed.
- **Stations** let people land at each starport of their planet and mend a quarter, half, three quarters or all of the damage. Dantooine's and Dathomir's say themselves that they can't do everything.
  They answer up to 1,100 m from their middle (they are 600 m wide), and say farther away that one is too far; the talk stays open until the pilot closes it or hails again. The distance was measured in the game's later
  version, where a station answers at 1,050 m and refuses at 1,260 m. `Reach` in `data/script/space/stations.cs`.
- **`/escapePod yes`** brings the pilot home after 30 seconds.

### Fighting

Players of the time wrote down how a hit is worked out ("Jump to Lightspeed basics", SWG wiki); `src/Common/ShipRules.h` does it step by step:

1. A number between the weapon's least and most damage; front or back, by where the shot came from.
2. The shield of that side takes it, times what the weapon does to shields. What is left goes on.
3. The armour of that side, times what the weapon does to armour. What is left goes on.
4. The part that was aimed at, or any part, or the hull: first its own armour, then its hit points. A part without hit points doesn't work.
5. Without hull the ship is destroyed.

Shields come back while the generator works, the capacitor's energy while the reactor and the capacitor do. Every shot costs energy. A damaged generator, capacitor or engine is
worse at it, but never worse than half as good as a whole one: 0.5 + 0.5 x its share of hit points (our own choice). Without hit points it does nothing.

A client says that it has fired, from where and which way; the zone lets the bolt fly at the speed of the client's own table and looks whether it meets something. Whoever has not the weapon, the energy or
the time for it has fired nothing. Players can't shoot each other yet.

When a player's ship is destroyed, he is at the station seven seconds later, as the client's text says ("towed to the nearest space station for repairs"): with at least a quarter of the hull, half of each part, a full capacitor and no shields: he can fly to the station and defend himself on the way. The station mends the rest ("I need repairs.").

### Missiles

A launcher goes into a place for ordnance, one for countermeasures into its own. It does nothing until a pack is loaded into it at the starship terminal: *Manage*, the launcher, *Ammunition*
(`insertItemIntoShipComponentSlot` "&lt;ship&gt; &lt;slot&gt; &lt;pack&gt;", the terminal as target). Each launcher takes its own packs: Mark II Proton Launcher, Mark II Proton Missile Pack (`ship_ammunition`). The pack is used up; its
damage, its time between two and its number are the launcher's then. What was left in the launcher is lost ("Piloting Tips for Beginners", SWG wiki), so a full one is refused. A launcher that is taken out keeps what is in it.
Shipwrights make launchers and packs with the schematics that were there already.

| Refused | Text of the client (`space/space_interaction`) |
|---|---|
| that isn't a pack | `not_ammo` |
| the place has no launcher, or one for others | `no_ammo_allowed` |
| it is full | `missile_full_no_reload`, `countermeasure_full_no_reload` |

- **The client aims:** it has to keep its target before its nose for some seconds (`ship_missiles.lock_seconds`, `lock_angle`: its own table), then it says that it fires, with the message of all shots. The zone looks at target, distance, angle
  and time as well, with some patience for the network, and says why not: `wpn_fire_fail_missile_target`, `..._range`, `..._acquire`, `..._self`, `wpn_fire_fail_ammo`, `wpn_fire_fail_disabled`.
- **Launching** costs one missile and no energy of the capacitor ("Ordinance", SWG wiki). Until the next one passes what the pack says, 4 to 9 seconds.
- **It flies** 100 m/s, a spacebomb 50, for 5 to 12 seconds at most (the client's table). The zone says for how many whole seconds when it starts and keeps to it: the clients fly it themselves. Then it hits, wherever its target is, unless that
  is further from where the missile started than it can fly: so a fast ship gets away from a spacebomb (our own reading of "it can only track for a short time").
- **A hit** is worked out like a bolt's, with the pack's damage. How well a kind does against shields and armour the client only says in words; the numbers are ours: concussion 0.9 and 0.1, seismic 0.1 and 0.9, proton and
  image recognition 0.5, spacebomb 0.75.
- **Countermeasures** give each missile that is after the ship one chance to be lost: a number between their least and most effectiveness, times the missile's `counter_factor`, has to be more than its `difficulty`. The numbers are
  the client's and the schematics'; that they belong together so is reconstructed. Four seconds pass until the next (nobody has written down how many).
- **NPCs' ships** of the second strength and better launch missiles where their hull has a place for a launcher, and throw countermeasures where it has one for those (in that order: X-wings, Y-wings, Z-95s, TIE bombers; TIE fighters and the bombers of the Black Sun
  have both). A missile is worth two and a half shots of their gun, one every 15 seconds, four to six in all. The weakest have none.
- **A station's repair doesn't fill launchers:** the wiki knows only an ammunition ship that Rebels can call (`/inspacereload`, not there yet). Nothing says that packs are found in wrecks, so they aren't.

### Boosters

`boosterOn`, `boosterOff`. While it burns the ship has the booster's speed and acceleration on top of its engine's, which costs its energy: about ten seconds' worth. It goes out by itself when that is used up, comes back
while the booster is off, and can be lit again after five seconds (our own choice) when there is energy for one more. Refused: `no_booster`, `booster_disabled`, `booster_not_ready`, `booster_low_energy`; `booster_energy_depleted` when it goes out.

### Wings

`openWings`, `closeWings`: only the X-wing and the B-wing have wings that open. With open wings they fly 5 % slower (`wing_open_speed_factor` of the client's `ship_chassis.iff`; `ship_kits.wing_speed`). NPCs open theirs in a fight.

### NPCs' ships

Pirates, Imperials and Rebels keep near asteroid fields, away from the stations (`space_spawns`), and roam there. Pirates attack every player within 1,100 m; Imperials attack Rebel pilots and Rebels
Imperial ones; whoever is shot at fights, and his friends with him. They fly at their enemy, lead their shots, turn off when they are too near, and come back. They give up 2.2 km away from him or 4.5 km from home.
Naboo, Corellia and Tatooine have the weakest, Dantooine and Lok the second of five strengths, Endor the third, Dathomir and Yavin IV the fourth. New ones come after four minutes.

**The weakest are for new pilots,** and go easier on them (our own choice; columns of `space_npcs`, 0 in the first and the last switches it off):

| Column | Tier 1 | All others |
|---|---|---|
| `attackers`: so many attack a player at a time; the others keep roaming | 1 | 0: all who see him |
| `spread`: by how much their shots miss at most, in radians | 0.035 (14 m at 400 m) | 0.022 (9 m) |
| `pause_seconds`: nobody attacks a player for so long after he has destroyed one | 20 | 0 |

Whoever is shot at fights back all the same, so somebody who starts a second fight has two against him. How it is meant: a new pilot in a prototype who shoots reasonably wins against one with more than half of his hull
left, and has a fair chance against two. Measured with a scripted pilot
in the prototype Z-95 (guns on the enemy two thirds of the time, missing by up to 14 m each way, always flying straight at him, 150 seconds at most):

| | Fights | Hull left | Armour left of 320 |
|---|---|---|---|
| against one | 3 won of 3, in 42 to 70 s | 100 % | 285 to 320 |
| against two, by shooting at a second one | 4 won of 5, in 81 to 147 s; the fifth wasn't over | 100 % | 160 to 286 |
| as it was before, three at once | 0 won of 2; once destroyed after 114 s | 0 %, 7 % | 0 |

A pilot who hits next to nothing (misses by up to 45 m) wasn't destroyed in 150 seconds either.

Experience (Starship Combat) goes to everybody by his share of the damage, the credits to whoever has done most.

### Parts

At the terminal where the ship stands, *Manage* takes parts out and puts others in (`installShipComponent` "&lt;ship&gt; &lt;slot&gt; &lt;part&gt;", `uninstallShipComponent` "&lt;ship&gt; &lt;slot&gt;", the terminal as target).
The client's window offers what fits; the zone looks itself:

| Refused | Text of the client |
|---|---|
| too far from the terminal | `error_message:target_out_of_range` |
| the ship stands somewhere else | `space/space_interaction:wrong_parking_location` |
| a ship of before December 2004 | `ui_shipcomponents:err_cannot_open_newbie_ship` |
| no certificate for the ship | `ui_shipcomponents:err_cannot_open_ship_not_certified` |
| none for the part (`cert_ordnance_level1` to `levelten`: `ship_components.level`) | `ui_shipcomponents:err_component_not_certified` |
| more mass than the chassis carries | `ui_shipcomponents:err_too_heavy` |
| the inventory is full | `error_message:inv_full` |
| it isn't in the inventory, or is offered in a trade; doesn't fit; the place is taken | plain text: the client has none, its window doesn't let it come to that |

- **A part is a thing** (item family 26) with the lines that shipwrights experiment with; `ship_part_lines` says what they are in a ship. While it is in one, its `items.parent_id` is the ship and `ship_parts.item_id`
  the thing: it comes out as the same thing, with its maker, its name and its damage. A part that came with the ship becomes a thing when it is taken out. Who examines one gets the client's lines
  (`ship_component_...`, `src/ZoneServer/ShipComponent.cpp`).
- **How well a ship yaws and pitches depends on its speed:** a tenth of its best while it stands, all of it at a third of its top speed, half at full speed (`shipTurnShare`, from a recording). The client is told
  by the zone, in steps of a tenth, whenever that changes.
- **The reactor's energy** goes to the engine first, then to shields, capacitor, weapons, droid interface and booster; what needs more than is left doesn't work. The client only shows the sum; that
  overburdened weapons are off is in "Ship weapon" (SWG wiki), the order is reconstructed.
- **Speed and turns** are the engine's; how much of them a hull makes (the first ships turn 1.6 times as fast as the engine says, about 80 degrees/s at best, a Y-wing as it says; migration 294), how fast it gains speed and starts to turn is the hull's (`ship_kits`, from the ships' pages on the SWG wiki; the numbers fit a recording of a later
  client in every digit). A shield generator that is stronger on one side counts as the middle of both.

### Hyperspace

`/hyperspace <point>`, which the client's galaxy map sends (`hyperspace` with "space_naboo_0"), brings a ship with a hyperdrive to one of 32 points in the eight systems, also to another point of the same one, which many
used to get away. `/aborthyperspace` stops it.

| After | |
|---|---|
| 0, 5, 10, 15 s | "calculating. Status: 0%", 25, 50, 75. He flies, shoots and is shot at |
| 20 to 24 s | "Jumping to Hyperspace in 5", 4, 3, 2, 1. The client turns the ship to where it goes and takes the controls (controller `0x42D`) |
| 24 s | it jumps (`0x3FE`): nobody sees or hits it any more |
| 31 s | it is there, up to 250 m each way off the point, with its damage, what was left of its shields and its capacitor |

- The drive needs 40 seconds after a jump, and after one that was aborted.
- **Refused:** no hyperdrive (the ships of before December 2004), a ship that can't fly, no such point, less than 600 m from it, a zone that isn't running (asked before the calculation begins, and again at its end).
- **Aborted** when the ship is destroyed or disabled, or its pilot uses the escape pod. If the client has taken the controls already, it gets the scene anew: nothing else gives them back.
- **Where he belongs** stays as it was: the starport he came from. `ships.flies` is the zone he goes to and `ships.exit_x` where he comes out, written in the moment he leaves, so a connection that is lost on the way finds him there.

**Travel** in the ship's window at a starship terminal goes to any starport of any planet whose zone runs, for nothing, without flying there oneself. It needs the hyperdrive, the certificate and a ship that can fly, as launching does.
The client asks for the starports with the message of the ticket terminals (`0x96405d4d`): which of the two terminals was used last says what is listed, a ship's journey has starports only.

### Shipwrights, dealers and wrecks

- **Shipwrights** make every part of Mark I to V, upgrades that go into one of the optional places of a part (its lines are added: an overdriver's speed, and the energy it needs), repair kits, and the
  blueprints of 36 ships, with the server's ordinary crafting. Their trainers are in the starports of Coronet, Tyrena, Theed, Keren, Kaadara, Moenia and Dearic.
- **Chassis dealers** in fifteen starports build a ship from a set of blueprints, for 10,000 to 100,000 credits by how strong a pilot it is for. The ship has the hull and the mass of its blueprints and no parts, and stands
  at the starport. They ask before they build what one may not fly. Eight ships are the most that somebody can have.
- **Wrecks:** the pilot who has done most to an NPC's ship finds a part in 15 of 100: level 1 or 2 of the weakest ships, 7 or 8 of the strongest there are here. A dealer pays 1,000 credits for each level.
  A found part is like a shipwright's of its level, up to 15 % worse and 12 % better in each line, and has a name of its own: there are 1,000 of them, with their certificates, in the client.
- YT-1300, YKL-37R and VT-49 have rooms, which nobody can walk about in yet: a dealer doesn't build them.

## Where it comes from

| What | From |
|---|---|
| chassis, what fits into them, parts, bolts, commands | the client: `datatables/space`, `datatables/command` (migration 280, `tools/client/ships_sql.py`) |
| stations' places, asteroid fields, names of ships | the client: `datatables/space/spacestation`, `asteroidfield`, `string/en/space` |
| what stations and trainers say | the client: `string/en/conversation/station_*.stf`, `*_trainer_1.stf`; **who says which line when is reconstructed** (migration 282, `tools/reference/space_talks_sql.py`) |
| which models a hull shows for its parts | the client: `datatables/space/ship_chassis_<hull>.iff` (migration 285, `tools/reference/space_pirates_sql.py <folder> looks`); which of those a pirate has is our own choice |
| starter ships for free, one for each side; the way into space and back; parked ships | the client: `string/en/kb/kb_space_d.stf`, `ui_shipchoose.stf`, `space/space_interaction.stf` |
| the first ships and their parts | the client: `player_prototype_*`, `*_prototype`; swganh wiki, "Update Notes: 7 December 04" (migration 287) |
| parts as things: names, certificates | the client: `object/tangible/ship` (migration 286, `tools/client/ship_parts_sql.py`) |
| who sells ships and buys parts, for how much | SWG wiki, "Chassis Dealer", "TIE Light Duty Fighter Chassis Blueprints" (10,000); the other fees are our own; words and windows: the client (`conversation/chassis_npc`, `chassis_npc`, `space/space_loot`) |
| how hulls fly | SWG wiki, the ships' pages (migration 290, `tools/reference/ship_chassis_sql.py`) |
| where the shipwrights' trainers are | swganh wiki, "Shipwright (Profession)" |
| the points of the galaxy map | the client: `datatables/space/hyperspace` (migration 295, `tools/client/hyperspace_sql.py`) |
| how a jump goes, and the seconds at its end | a recording of a later client; 40 seconds for the drive: SWG wiki, "Pilot command" |
| who the trainers are and where | the server had them already; swganh wiki, pages of the three pilot professions |
| how a hit is worked out | SWG wiki, "Jump to Lightspeed basics" |
| the messages | swganh wiki (`SHIP01`, `SHIP03`, `SHIP04`, `SHIP06`, `JTLShipLocationList`), and the Publish 14 client itself: what it accepts and sends |

**What a part is worth** goes by the shipwrights' schematics that the server's tables have had from the start (`draft_schematics`, `object/draft_schematic/space`): Mark I to V of everything, with least and most.
Migrations 287 and 288 brought the first ships and the pirates to that measure.

**Our own choice**, because no source has it: the parts of the first ships (a little below Mark I), every number of NPCs' ships, the share of hits on the hull (half), prices of repairs (0.4 credits a point), experience,
credits and parts from NPCs' ships, the dealers' fees, how many ships one can have, how long a jump is calculated (20 seconds), how far off the point one comes out, who is where and how many, how far everybody sees, the state of a rescued ship, how much worse damaged parts work, the 20 seconds after a lost connection. They are in the tables and at the top of the files.

## The messages

Client 20050408-18:00. A later client differs: the recordings on the wiki are partly from one.

**The ship object** (`SHIP`), after the fields that every thing has:

| Package | Fields |
|---|---|
| 3 | 22: 11 of a thing (6 its condition: 0x8 can be hailed, 0x4000 the wings are open); 11 how much it slides, 12 hull, 13 most hull, 14 chassis (checksum of its name), by slot: 15 most armour, 16 armour, 17 hit points, 18 most hit points, 19 flags (bit 0: doesn't work, bit 2: is on, the booster); 20, 21 most shields front and back |
| 6 | 23: 0 a number, 1 an empty list (**not** the text that later clients have there); 2 the ship's number in its zone, 3 acceleration, 4 braking, 5-7 how fast the turning changes (**pitch, yaw**, roll: rad/s²; the movements have yaw first), 8-10 turning **at its present speed** (rad/s), 11 top speed, 12 target, 13 its slot (112: none), 14 which slots can be aimed at (bytes, bits, the bits), 15 parts by slot (checksums), 16-19 four texts (17 the kind, `space_mobile_type`; 19 the side, `space_faction`), 20, 21 shields now, 22 guild |
| 1, for the owner | 41: 0, 1 unused; by slot: 2 efficiency, 3 of the energy, 4 energy needed, 5 mass, 6, 7 unused; weapons: 8 most damage, 9 least, 10 against shields, 11 against armour, 12 energy a shot, 13 seconds between shots, 14 ammunition now, 15 at most, 16 its kind; 17 most mass, 18 shields' recharge, 19 capacitor, 20 its recharge, 21-29 the nine flight numbers; turning and speed as the engine says them: the terminal's window shows them, 30 the reactor, 31 the booster's energy at most, 32 what comes back, 33 what it takes, 34 its acceleration, 35 its speed, 36 the droid interface's command speed, 37-40 droid, cargo |
| 4, for the owner | 6: mass, a share, energy in the capacitor, in the booster, two empty lists |

Slots are numbered in the order of `ship_chassis.iff`: 0 reactor, 1 engine, 2, 3 shields, 4, 5 armour front and back, 6 capacitor, 7 booster, 8 droid interface, 9 bridge, 10 hangar, 11 targeting station, 12-19 weapons.

**The control device** is an ordinary thing of the datapad; the ship is in it at place 4. **The pilot** is in his ship at place 5 (`abstract/slot/arrangement/player.iff`: a mount's is the first, 4).

| Message | What |
|---|---|
| controller `0x41C`, from the client | the terminal's window wants to know where the ships stand: the terminal |
| controller `0x41D` | the answer: a list of things and places, first the terminal and its starport, then each ship and its |
| `launchIntoSpace` | "&lt;control device&gt; 0", the terminal as target |
| `0x76026FB9`, both ways | where a ship is: 23 bytes, `src/Common/ShipFlight.h`. The client leaves its own ship's number out (0) |
| `0xB88AF9A5`, both ways | a shot: 21 bytes, there too |
| controller `0x433` | a hit: where on the ship, what took it (0 shield, 1 armour, 2 part, 3 hull), its share now and before |
| `0x721CF08B` | a missile starts: u32 its number, u64 the ship that launches it, u64 its target, the two places, u32 seconds until it is there, u32 its kind, u32 the weapon, u32 the slot it is meant for |
| `0x1228CD01` | what became of it: u32 its number, u64 a ship, u32 a kind of countermeasure, u32 what: 0 lost, 1 hit (both with 0 for ship and kind), 2 thrown off by a countermeasure, 3 no missile: that ship throws countermeasures |
| `boosterOn`, `boosterOff`, `openWings`, `closeWings` | commands without anything else |
| `0x5C680884` | a ship is destroyed; the client blows it up. The object goes four seconds later |
| controller `0x71`, `0x13F` | after the scene is ready the zone puts the player and his ship in place, and the client acknowledges both, each in its own name. The client only acknowledges it for the ship: it doesn't move it |
| `hyperspace` "space_naboo_0", `aborthyperspace` | commands |
| controller `0x42D`, `0x3FE`, in the player's name | on the way into hyperspace: u32 0, the scene ("space_naboo"), a place: the point as in the client's table, and at the end where he will come out |
| `launchIntoSpace` | "&lt;control device&gt; 0 naboo Keren_Starport": travel |
| controller `0x126`, `0x3FA` in the ship's name | what it aims at, and at which part |

The original client begins 1,200 m behind the place its ship is created at, whatever that is, and flies on from there: the first place it names is believed. Who comes back to where he was gets a place so much further
ahead, if that is how his client began last time (`ships.exit_behind`).

**Changes of a list by slot** (packages 1, 3, 6): how many changes come, how many there have been altogether (the client leaves out what it has had: the number has to grow), then for each 0 (new or another), 1 (gone) or
2, the slot, the value. When a part is taken out, the zone sends first what is gone, then each list whole; of the parts' names (package 6, field 15) only the one that has changed.

Times are the server's clock in milliseconds, which clients know from the answers to their network statistics.

## Still to do

Droids' programs, `/inspacereload`, the pilots' quests and later trainers, retiring, duty missions,
ships with rooms and turrets, repair kits, reverse engineering, droids in ships, `/follow` for NPCs' ships, group launches, players against players, nebulas and what they do, collisions, taunts, the beginners' zones (`space_tatooine_2` and others), Kessel and Deep Space,
the wing of friends one can call. `docs/KNOWN_ISSUES.md` #251.
