# Space

Jump to Lightspeed as it was at Publish 14: ships, the space above the planets, stations, pirates. This page says what the server does, where
that comes from, what the messages look like, and what is still missing. `docs/JTL.md` has the size of what the client brings.

## Trying it

1. `./server.sh start tutorial tatooine space_tatooine`. The space above a planet is a zone of its own, without a heightmap:
   `space_tatooine`, `space_naboo` (Naboo and Rori), `space_corellia` (Corellia and Talus), `space_dantooine`, `space_lok`, `space_endor`, `space_dathomir`,
   `space_yavin4`, and `space_light1`, the Kessel system, which no planet has below it ("Masters"). Without it everything else is as before; who launches is told that the space above the planet is closed.
2. Speak to one of the nine first trainers, below. He takes you in, teaches the first pilot skill and gives you a ship.
3. In a starport, use a *Starship Terminal*: Select, Launch Ship. A ship can be launched only where it stands.
4. Fly to the station (it is ahead after the launch), hail it (Shift+C) nearer than 1,100 m from its middle, land or have the ship mended.

For tests: `SELECT sf_ShipCreate(<character>, 'prototype_z95', 8, 'Mos Eisley Starport')` makes a ship in the database; the character has it at the next login. The character builder terminal has them all, ready to fly (`Manage Ships`, `docs/PUBLIC_TESTING.md`, migration 302: `sf_ShipReady`).
`prototype_tiefighter` and `prototype_hutt_light` are the other two, `yt1300`, `ykl37r` and `decimator` those with rooms, which come without parts. Without the database: `script/dev/ship_tool.cs`, not for live servers, started with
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
- **A station's repair doesn't fill launchers:** only the ammunition ship does that Rebels can call (`/inspacereload`, `docs/SPACE_DROIDS.md`). Nothing says that packs are found in wrecks, so they aren't.

### Boosters

`boosterOn`, `boosterOff`. While it burns the ship has the booster's speed and acceleration on top of its engine's, which costs its energy: about ten seconds' worth. It goes out by itself when that is used up, comes back
while the booster is off, and can be lit again after five seconds (our own choice) when there is energy for one more. Refused: `no_booster`, `booster_disabled`, `booster_not_ready`, `booster_low_energy`; `booster_energy_depleted` when it goes out.
The luxury yacht's holds 100 and takes 12 a second, as the basic ones do (migration 347).

### Wings

`openWings`, `closeWings`: only the X-wing and the B-wing have wings that open. With open wings they fly 5 % slower (`wing_open_speed_factor` of the client's `ship_chassis.iff`; `ship_kits.wing_speed`). NPCs open theirs in a fight.

### Ships with rooms

YT-1300 (freelance), YKL-37R (Rebel) and VT-49 Decimator (Imperial) are built from blueprints like the others, for who has finished the last pilots' skill (`cert_starships_yt1300`, `_ykl37r`, `_decimator`). Their rooms are cells, as in a house;
places are the ship's own however it flies. Everybody who sees the ship is sent its rooms, before the ship is complete: the original client falls over without them. What is in them, and who, only those aboard are told. Migrations 300 and 301, `src/ZoneServer/SpaceRooms.cpp`.

- **The pilot's chair** is where the owner is after a launch, a jump to another system and a login. `/leaveStation` gets him up: he stands beside it and walks about. The ship stops then, its booster goes out and a jump that is
  calculated is aborted ("if the pilot leaves the pilot's chair, the ship automatically stops"). The chair's menu, or `/pilotShip` in the same room, seats him again, or anybody else who has the ship's certificate.
- **Who has the controls** flies, jumps, hails and lands, lights the booster and fires the launchers. The other places don't.
- **Two turrets** are behind one ladder ("Enter upper turret.", "Enter lower turret."). They are the first two places for weapons, 12 and 13, and only who sits there fires them. Experience and what is found are the gunner's by his share of the
  damage; what was shot at attacks the ship. Without a weapon, or with a broken one, nobody gets in. Who gets out stands at the door of the ladder's room; the original client puts him on the ladder first, whose
  floor has no way off it, so he is told once more then. Who sits at the operations station runs the droid's programs and his own pilot's commands (`docs/SPACE_DROIDS.md`). He has a target of his own, as gunners do: bombers, repairs and
  jumpstarts go for that, and for the pilot's as long as he has none.
- **Guests:** the pilot asks members of his group in the launch window, and who says yes comes along, if he is within 64 m of the terminal and not in a fight, crafting or trading. A landing, a jump and a rescue take everybody aboard along. A landing and a
  jump to another system wait for who has something to finish.
- **Nobody is left in space without a ship.** For the database a guest is at the starport the ship came from all the time. He is there when he logs out or loses his connection, when the owner logs out or is taken out of space after his
  connection was lost (300 seconds; the others can fly on so long), and when the ship doesn't arrive within 40 seconds. One row in `ship_passengers` takes him through the change of zones, and is gone when he is in.
- **The hatch of the escape pod** brings a guest home alone, 30 seconds later, and the owner with everything. `/escapePod` is the owner's only.
- **The SoroSuub Luxury Yacht** needs no certificate: everybody can fly it. It has eleven rooms, two lifts (kinds 10 and 11 of `ship_fixtures`; `stand_*` is where they let somebody out, in the same room), one chair for the pilot, no weapons, no
  operations station and no panels: only a station repairs it. Its parts can't be changed. It was a veteran's reward for 180 days; as there are none here, the character builder terminal gives it (migration 305).
- **The terminal's three lists** are changed as a house's, by the owner and who is on the first one: administrators, entry, banned. Who is banned is not taken along, and is sent off by the pod if he is aboard. The entry list is kept but says nothing,
  as only guests who were asked come aboard anyway.
- **The panels** of reactor, engine, shield, capacitor, booster, droid interface, turrets, launchers and hull mend what they are for, with a shipwright's repair kits: "Repair - 1 Kit" or "Repair - Full". A charge is a point, first of what makes the part work, then of its
  armour; a kit without charges is gone. The kit made for a part goes before the one for all, which an artisan makes. "Use" on a kit does the same with that one kit, for the panel or conduit one looks at (`target_an_access_point`, `target_not_access_point`, `target_too_far`, `wrong_repair_kit`). The hull's panel is that of the two armour plates, too. It takes a pilot of any side.
- **Refused**, with the client's words: `no_ship_certification`, `no_moving` (and `_turret`, `_operations`), `too_far` (7 m, or another room), `no_action_station` (from one chair to another), `turret_occupied`, `turret_disabled`, `no_turret`, `booster_pilot_only`,
  `use_escape_hatch`, `no_kits`, `no_damage_to_repair`.
- **The loot box** in a storage room (`pob_loot`, "Loot container") belongs to the ship: it can't be moved and doesn't count among its 75 things, but holds 75 of its own (the volume of the client's template). A part that a pilot or gunner of the ship finds goes into it instead of his
  inventory, credits stay his. The owner and who is on the terminal's first list open it, beside it. When it is full, nothing more is found, and everybody aboard is told (`loot_box_full`). It keeps its number and what is in it (`sf_ShipLootBox`, migration 342). The yacht has none.
- **Things** are put down, picked up, moved and turned as in a house, by the owner and who is on the terminal's first list, standing in the same room; everybody aboard sees it. A ship holds 75 ("still hold a maximum of 75 items on board", SWG wiki,
  "Ship"), what is in chests counted. Its rooms keep their numbers (`structure_cells`, migration 303: `sf_ShipCells`), so the things are there again with it. What belongs to the ship can't be moved ("You cannot move that object.").

### Damage inside a ship

What a fight does to who is aboard a YT-1300, YKL-37R or VT-49, and what they can do against it. Migration 343, `src/ZoneServer/SpaceInside.cpp`.

- **Conduits** lead to the reactor, the engine, the shields and the capacitor (kind 13 of `ship_fixtures`; nine in the YT-1300, four in the others). A hit that reaches a part bursts one of its conduits with 10 %, and always when the part has no points left.
  Everybody aboard is told (`conduit_burst`) and sees it: the client draws the leak and plays its sound when the lowest bit of the conduit's options is set.
- **A leak scorches** who stands within 3 m of it in the same room: 5 % of his most health every 3 seconds, never so much that he falls (`plasma_leak_begin`, `plasma_leak_end`). Who sits at one of the ship's stations is safe. The part it leads to loses 1 % of its most points every 5 seconds.
- **The hull can be breached** by a hit that reaches it, with 2 % while it is whole and up to 20 % when little is left (`hull_breach`). Then everybody aboard, the pilot too, loses 3 % of his most health every 10 seconds (`hull_breach_damage`), never so much that he falls.
- **Mending:** "Repair" on the conduit takes 1,000 charges from a plasma conduit repair kit. "Repair" at the hull's panel closes the breach first and uses up a kit for the hull, or one for all parts, whatever is left in it. Both take a pilot of any side. A station's repair and a rescue mend everything.
- It isn't kept over a jump, a landing or a logout. The yacht has no conduits.
- The later versions have alarm lamps in the rooms, too. Publish 14 has no model for them, so there are none.

### Fighters with a gunner

Y-Wing, TIE Aggressor and M22-T Krayt have a turret, always the second place for a weapon (slot 13), and a seat for who fires it. Their pilot can't ("only a gunner can fire it"); alone he flies with his other guns.

- **One comes along,** a member of the pilot's group, as in a ship with rooms: asked in the launch window, within 64 m of the terminal, not fighting, crafting or trading ("You must launch while grouped with a friend to take advantage of this feature", SWG wiki, "TIE Aggressor"). Who else is
  named hears that he can't come now. No skill is needed ("anyone can be a gunner"), nor a weapon in the turret.
- **He sits from the launch to the landing.** There is nowhere to get up to; the only way out is `/escapePod yes`, which takes him home alone. A jump, a landing and a rescue take him along; a logout or a lost connection, his own or the pilot's, are as with guests of ships with rooms.
- **Shots, experience and what is found** are his own, by his share of the damage, and he shares the capacitor with the pilot. The turret turns as far as the client's data say (`ship_turrets`). Droid programs and the ship's other commands are the pilot's.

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

They also leave a pilot alone while the ships of a mission of his are about. Whoever is shot at fights back all the same, so somebody who starts a second fight has two against him. How it is meant: a new pilot in a prototype who shoots reasonably wins against one with more than half of his hull
left, and has a fair chance against two. Measured with a scripted pilot
in the prototype Z-95 (guns on the enemy two thirds of the time, missing by up to 14 m each way, always flying straight at him, 150 seconds at most):

| | Fights | Hull left | Armour left of 320 |
|---|---|---|---|
| against one | 3 won of 3, in 42 to 70 s | 100 % | 285 to 320 |
| against two, by shooting at a second one | 4 won of 5, in 81 to 147 s; the fifth wasn't over | 100 % | 160 to 286 |
| as it was before, three at once | 0 won of 2; once destroyed after 114 s | 0 %, 7 % | 0 |

A pilot who hits next to nothing (misses by up to 45 m) wasn't destroyed in 150 seconds either.

Experience (Starship Combat) goes to everybody by his share of the damage, the credits to whoever has done most.

### Missions

Each of the nine first trainers has four assignments, one after the other (`pilot_missions`). He gives one, the pilot flies it, comes back and reports; then there are credits, experience, faction points for Rebels and
Imperials, and the next one. An assignment is one mission in space or two, the second of which begins by itself (`space_missions`):

| | What | Credits, faction, experience | Besides |
|---|---|---|---|
| 1 | a patrol of three or four points; at its end some attack | 100, 25, 250 | |
| 2 | four of a kind to destroy, wherever they are in this space; the waypoints are where some are found | 200, 50, 500 | |
| 3 | another patrol, called off for a freighter that has to be brought to the end of its way, four to five minutes, through four waves of one or two weak ships (Hakasha Sireen: only the freighter) | 500, 50, 1,000 | Rebels a fighter flightsuit, Imperials a TIE pilot bodysuit, freelancers a mercenary bandolier; Wookiees and Ithorians a bandolier that fits |
| 4 | an ace and his guard, before he gets away | 1,000, 75, 1,500 | Rebels an armour plating, Imperials a TIE pilot helmet, freelancers a light blaster |

After the fourth the pilot chooses one of the first four skills of his profession, the others cost 7,500 experience (Starship Combat) each; then the trainer names the next one.

- **How hard they are:** a scripted pilot in the ship that the trainer gives, unchanged, with his guns on the enemy two thirds of the time, misses by up to 14 m and never dodges. The third assignment he won in all of 6 flights (8 to 11 minutes), the fourth in 11
  of 17 (2.5 to 9 minutes; `LEADER` in `tools/reference/pilot_missions_sql.py`, migration 337). With the numbers these missions began with it was 3 of 8 and 2 of 10. How far he gets later is below, "The third and fourth trainers".
- **The ships of a mission** are marked for its pilot by the client, on the radar and with a frame around them (`CREO` 4, field 13).
- **In the journal** each is a quest of the client's own, with its tasks; the messages, the names of the waypoints and what freighters and enemies say are the client's (`string/en/spacequest`).
- **What fails begins again** after 15 seconds, with what the client has to say about it: the freighter or the pilot's own ship is destroyed, the pilot is more than 2,000 m away from the freighter for 40 seconds or from those who attack him, the ace
  reaches the end of his way. After a lost ambush the patrol is to be flown again. The escape pod counts as a lost ship.
- **Who leaves in the middle,** by landing, a jump or a logout, begins the mission in space anew when he is back; the ships destroyed for the second assignment stay counted.
- **In the SoroSuub yacht** no mission begins or goes on (`ship_kits.missions` = 0); it waits until the pilot comes with another ship.
- **Whoever is hit counts,** by the pilot, by somebody aboard his ship or by a member of his group.
- **Nobody's targets are protected from other pilots.** The only word about it that was found is from April 2010, when players' convoy ships in the game's later version stopped being attackable by others, except by the group of the mission's owner; so before that they were. Here freighters can't be hit by players at all. An ace who is destroyed by somebody else counts as destroyed; only a ship that is to be captured can be spoilt like that: then the mission begins again.
- **The ships** come for the mission and go with it, everybody sees them, and they are worth the same as others (parts, credits, experience). Freighters can't be hit by players, and only those who come for them attack them. Of those only one at a time turns to
  the pilot who shoots at them, the others keep to the freighter (`space_missions.attackers`).

`data/script/space/missions.cs` flies them. A new mission needs no code: rows in `space_missions`, `space_mission_points` and `space_mission_ships`, a quest in `quest_definitions`, ships in `ship_kits` and `space_npcs`, and an
assignment in `pilot_missions`. `tools/reference/pilot_missions_sql.py` writes all of them (migrations 310 to 312), and what the trainers say. The kinds there are (`space_missions.kind`):

| Kind | What | In the client's quests |
|---|---|---|
| `patrol` | from one point to the next | `patrol` |
| `ambush` | some attack the pilot where he is | `destroy_surpriseattack` |
| `destroy` | so many of a kind, wherever they are in this space | `destroy` |
| `escort` | a ship is met and brought to the end of its way through waves of attackers | `escort` |
| `assassinate` | one ship among its guards before it gets away; `goal` 1: the guards too | `assassinate` |
| `inspect` | a ship at one of the marked places is disabled and inspected; `goal` 1: its cargo (`cargo`) is fetched by docking | `inspect` |
| `recovery` | a ship that flies its round is disabled and captured (`seconds`, while the pilot is within 350 m), then it is an escort: it changes sides, and half of what it lacked is mended | `recovery` |
| `survival` | the pilot stays within 1,500 m of a place for so long (`seconds`), whatever comes; the time stands still while he is further away, for 30 seconds at most | `survival` |

| `delivery` | the pilot docks with one ship and then with another, which can be in another system (`to_zone`) | `delivery` |
| `bring` | the same without the first ship | `delivery_no_pickup` |
| `rescue` | a ship that can't fly any more: the pilot docks with it, then it is an escort | `rescue` |
| `battle` | ships of his side and of the other meet, and he helps his | `space_battle` |

The last four are in `data/script/space/flights.cs`. When a part is lost, it begins again, or another one follows in its place if `again` names one (the client's `split_quest_alert_fail`): Rebels have that with their fourth trainers.

### The second trainers

Eleven people (`pilot_trainers.tier` = 2, `after` says whose pilots they take) go on where the first ones have ended. It goes by turns here: one of the next four skills, for 60,000 experience, then a mission, then the next skill
(`pilot_missions.skills`: so many of them one has before). A mission brings 5,000 credits, 5,000 experience, 75 faction points and a ship part of level 4 that nobody makes, if nothing else is said.

| Who, and after whom | Missions |
|---|---|
| Major Eker, Yavin 4 (Da'la Socuna) | escort a freighter (Yavin); inspect a shuttle and dock (Yavin); inspect another, then an ambush (Lok); escort a smuggler (Lok) |
| Brother Vrovel, Dantooine (V3-FX) | meet an agent, inspect a shuttle, then an ambush (Lok); escort a scientist (Yavin); capture a prison transport (Yavin); inspect a shuttle and dock (Dantooine) |
| Lady Viopa, Lok (Kreezo) | inspect a shuttle and dock, then an ambush (Lok); **speak to Vrak in Tyrena**, then escort the hacker he knows (Dantooine); capture a shuttle (Lok); **speak to Vrak again**, then destroy a freighter (Lok) |
| Commander Oberhaur, Bestine (Akal Colzet) | inspect a lieutenant of Nym's and dock, no part; capture a transport; destroy a gunboat and its escort (all Lok). Three skills |
| Field Commander Alozen, Yavin 4 (Oberhaur) | the fourth skill; inspect an agent and dock, no part; escort a survey ship; capture a gunboat (all Yavin) |
| Inquisitor Fa'Zoll, Theed (Barn Sinkko) | inspect a courier and dock (Naboo); hold a place for five minutes (Dantooine); capture a shuttle (Naboo); destroy one and its escort (Dantooine) |
| Prisk Kith'Vys, Talus (Hakasha Sireen) | capture a freighter, before any skill and for experience only; destroy a diplomat's ship and its escort; a bomber leader and his; a patrol with an ambush; inspect a smuggler and dock, for experience only; destroy a drone, then hold a place for five minutes (all Corellia) |
| Talon Karrde, Mos Eisley (Dravis) | a patrol, then a pirate and his escort (Lok); no skill, no part |
| Shamdon Kree, Mos Eisley (Karrde) | destroy a pirate (Lok), an Imperial patrol (Dantooine), a Black Sun ace (Yavin); escort a freighter (Tatooine) |
| Captain Kaydine, Theed (Dinge) | hunt eight (Naboo); three duels one after the other; capture a yacht; escort a prison ship (all Naboo) |
| Captain Rikkh, Coronet (Rhea) | hunt two (Lok); inspect a gunship and dock (Lok); destroy a transport (Dantooine); escort a freighter (Yavin) |

Nobody else of the same side takes a pilot who has begun with one of them. After the last mission the trainer names the third trainer.

**Errands on the ground** (`pilot_errands`, `data/script/space/errands.cs`): an assignment can begin with somebody who has to be spoken to, on any planet. The pilot gets a waypoint, hears him out, goes back to the trainer and flies then. Its quest has the steps to him, back, in space, to report; the
others have only the last two. A quest pays only for a step after those it has paid for, so they have to come in this order.

### The third and fourth trainers

Nine and nine of them, one after the other in each line, four assignments each. An assignment has two to six missions in space, one after the other, up to in three systems (279 altogether). The third ones teach one of the third skills before each
mission and want nothing for it; the fourth ones want 1,000,000 experience for each of theirs.

| Line | Third trainer | Fourth trainer |
|---|---|---|
| Rebels from Mos Espa | Arnecio Ulvaw'op | General Ufwol |
| Rebels from Moenia | Brother Ezkiel | Brother Extok Evin |
| Rebels from Tyrena | Lt. Colonel Aqzow | Warvog Arkon |
| Imperials from Bestine | Captain Denner | Admiral Kilnstrider |
| Imperials from Kaadara | Inquisitor Vrke | Grand Inquisitor Ja'ce Yiaso |
| Imperials from Talus | Haymir Rendundi | Insurgent |
| Freelancers from Mos Eisley | Beissa | Nirame Sakute |
| Freelancers from Theed | Commander Dulios | Diness Imler |
| Freelancers from Coronet | Commander Ramna | Adwan Turoldine |

| | Credits | Experience | Faction points | Part |
|---|---|---|---|---|
| third | 25,000 | 15,000 | 100 | level 6 |
| fourth | 10,000 | 40,000 | 150 | level 8 (one is 7) |

**How hard they are:** the same scripted pilot as with the first trainers, in a ship that somebody of that rank may fly, with ordinary found parts of the level he has the certificates for, and only one gun used. Counted is an assignment without any part lost;
in play only that part begins again.

| Trainers | Ship and parts | Won |
|---|---|---|
| second | Y-wing, TIE Fighter, Dunelizard; level 3 (2 in the TIE Fighter) | 17 of 22 |
| third | Y-wing Longprobe, TIE/In, Kimogila; level 5 | 3 of 8 |
| fourth | X-wing, Ixiyen; level 7 | 4 of 9 |

Beissa sends her pilots back to Talon Karrde, who names Nirame Sakute. `tools/reference/pilot_later_sql.py` writes all of it (migrations 331 to 333).

### Duties

What a pilot can do for his trainer as often as he likes (`pilot_duties`, migration 338). The first, second and fourth trainers have 88 of them; the third ones had none. A pilot asks for them when the trainer has nothing else for him: he is new
with a second or fourth trainer, lacks the experience for the next skill, or is to go on to the next trainer. Then he flies to the system that the duty names.

- **Destroy duty:** at a place come waves, at the next one as many again, and then a commander with his wing, who are worth three ships. That is a level; there are five. Each has one ship more in every wave, and one more in the commander's wing.
  First and second trainers have two waves at a place, the fourth ones five: 1, 2, 3, 4 and 5 ships at the first level, 5 to 9 at the last, 265 ships in all. After the fifth there is as much again as for 80 ships, and the duty is done; one can ask for it again.
- **Escort duty:** a ship is met and brought to the end of its way, through three waves (fourth trainers: four, and a longer way). **Recovery duty:** it has to be captured before. **Rescue duty** (fourth trainers): it can't fly before the pilot has docked with it.
  After each one comes the next, by another way. After every second that has come home there is one ship more in each wave, up to 3, 4 or 5 of them.

| | For each ship destroyed | For each brought home | Attack the pilot at a time |
|---|---|---|---|
| first trainers | 15 | 250 | 1 |
| second trainers | 100 | 2,000 | 2 |
| fourth trainers | 300 | 5,000 | 2 |

These are credits, paid at once in space. Experience is only what the ships destroyed bring, and they drop the same as others.

- **It ends when the pilot has had enough:** he lands, jumps away or takes the escape pod; or, at the trainer, he takes another duty or an assignment. Nobody minds. After a logout in space it is still there and begins with the first level.
- **One at a time,** and none beside an assignment.
- **What fails begins again** after 15 seconds, a destroy duty with the first level. A ship that is lost on its way is not paid, and the next one comes.

`data/script/space/duties.cs` flies them. A new one needs rows as a mission does (`kind` with "duty" at its end, `pay`, `waves`; `goal` is the number of levels, or the most ships in a wave) and one in `pilot_duties`.

What they bring in an hour, against the assignments. The pilot is the scripted one of "Missions", in a ship of the rank, who never goes home for repairs; 25 to 30 minutes for each duty, everything counted that he gets for ships destroyed. For the assignments
it is what they pay, with five minutes between two of them to land, report and launch; the parts and faction points come on top, and there are only four of them.

| Trainers | Assignments | Destroy | The others |
|---|---|---|---|
| first | 3,700 credits, 6,100 experience (the third and fourth) | 3,100, 4,200 | 2,100 to 2,300, 1,400 to 1,900 |
| second | 32,000, 32,000 | 9,600, 14,500 | 5,500 to 19,000, 3,300 to 13,500 |
| fourth | 48,000, 192,000 | 8,900, 31,000 | 18,000 to 30,000, 28,000 to 36,000 |

A ship made for tests, with six times the damage and never in danger, had 52,000 credits an hour from a fourth trainer's escorts, but the whole destroy duty done in 35 minutes, for 192,000 with what the ships dropped: it goes by how fast somebody shoots, and the 103,500 among them are what the wiki tells. Half a minute for each
of the 265 ships are more than two hours; that is about as much as the assignments pay.

**Stations give duties, too** (`station_duties`, migration 345): 23 of them, of which twelve are to destroy, nine to escort and two to capture. A pilot in space hails the station, and is offered the question for work if there is some for him. They go like the trainers', and are paid at
once like those; the third rank has 200 credits for a ship and 3,500 for one brought home, with three waves. "A rank" below is that of the pilot's trainers: 2 has whoever has all four of the first skills. Whoever has an assignment is told to finish that.

| Station | For whom | Rank | What |
|---|---|---|---|
| Corellia | CorSec's pilots | 2, 3 | destroy the Cloaks there; their remnants above Dathomir |
| Dantooine | everybody | 2 | destroy the raiders; escort the station's freighters |
| | smugglers | 2 | capture freighters above Corellia |
| Dathomir | Imperials | 3 | destroy Rebel raiders; escort freighters for the prison |
| | freelance pilots | 3 | destroy Black Sun; escort passengers |
| Endor | Imperials | 4 | destroy the spice guardians; escort transports |
| Lok | Rebels | 2 | destroy the Storm Squadron; escort damaged gunships |
| Naboo | Imperials | 2 | destroy Rebels above Lok |
| Rori | Imperials, RSF, Rebels | 3 | for each one to destroy and one to escort |
| Tatooine | Rebels, smugglers | 1 | capture freighters for the Hutts |
| Yavin | everybody | 2 | destroy the Debris Cult; escort the mining company's freighters |

Which squadron a freelance pilot belongs to goes by whose missions he has begun. The stations' own stories (the Cloaks, the clerk of Dathomir, Rori's droids, the hostage of Yavin and others) are not here; in the client's texts some of these duties come only after them.

### Masters

After the fourth trainer an admiral makes a master of a pilot (`pilot_masters`, `data/script/space/masters.cs`): **Admiral Willham Burke** in the hotel of Doaba Guerfel the Rebels, the smugglers and CorSec, **Grand Admiral Niall Declann** in Theed
Palace the Imperials, Naboo's security forces and CorSec. A pilot of CorSec chooses, and stays with whom he has taken a mission from. Each speaks to soldiers, smugglers and security forces in the client's words for them.

| | Mission in the Kessel system | Credits, faction | Besides |
|---|---|---|---|
| 1 | 30 fighters or gunboats of the other side | 25,000, 200 | an ace's jacket of his side, or a privateer's |
| 2 | the other side's corvette | 50,000, 200 | an ace's helmet |

Then he learns the master's skill, for 7,500,000 experience. What isn't there: the medals and medallions, for which this client has no thing; nobody writes to the pilot.

**The Kessel system** (`space_light1`, migration 335, `tools/reference/kessel_sql.py`) isn't on the galaxy map. Three stations let pilots of their side through, who hail them: the Rebels' above Dantooine, 7,200 m from Dantooine's Wrath; the Imperials' at
the Durillium Sea above Endor; the freelancers' above Dathomir, 6,200 m from Dathomir's Vitality. The ship needs no drive for it, a yacht isn't let in. Back it goes by the galaxy map. There is no station: whose ship is destroyed there is at the
station of the system where his side's way begins. If `space_light1` isn't running, the station lets nobody in and says so.

- **Patrols** of both sides, 39 ships of the fifth strength at twelve places, and some of Black Sun. Imperials attack Rebels at sight and the other way round; freelancers have to begin. A gunboat brings 26,000 experience.
- **Two corvettes** cross the system in 45 minutes: the Star Ravager for the Rebels and freelancers of Burke, a Corellian Corvette for those of Declann. Each comes at 7000, 7000, 7000 with ten ships around it, two each of five kinds, the gunboats
  behind it, and leaves elsewhere. The next one comes half an hour after the last is gone (`data/script/space/corvettes.cs`). It brings 43,000 experience. Nothing moves while nobody is in the system.
- **A corvette breaks part by part:** only when reactor, engine, the shield generator, bridge and all eight guns are destroyed is it gone; its hull shows what is left of them. One gun is below it, two on its sides, the others above. That goes for any
  ship whose kit has a bridge (place 9). Everybody who hit it has done his mission.

### Joining and retiring

Five recruiters (`data/script/space/recruiters.cs`, migration 334) tell where one learns to fly, with a waypoint to each first trainer of their side: J'pai Brek in Tyrena for the Rebels, Landau in Theed, Gunham in Bestine and Zhanks in Kor Vella for the
Imperials, Gil Burtin in Bestine for freelancers. A pilot of theirs can give his papers back there: all skills of pilots go, and what is written down about his missions; ships, parts and experience stay. He can begin anew, on any side that takes him.

**Who begins anew gets everything a second time:** credits, experience, faction points and things. The recruiter's words in the client are "you will lose all of your pilot skills and your mission logs will be erased. If you join up …
you will start out as a new recruit", and players were told that they could resign at any time and master another profession afterwards. Nobody wrote whether the rewards came again; that they do is our reading of the erased logs.
A first ship is given only to one who has none.

### Inspecting and docking

`data/script/space/cargo.cs`, the client's `/inspect` and `/dock` with the ship targeted; its texts are `string/en/space/cargo`.

- **`/inspect`** within 500 m takes four seconds and says what the ship has aboard.
- **Disabled** is a ship whose engine or reactor is destroyed: one targets that part (the client's keys `[` and `]`) and shoots. It doesn't fly any more, but it still shoots with its turrets.
- **`/dock`** within 300 m, at a disabled ship: six seconds of manoeuvre, then eight of transfer. Who is further away than that in the meantime has to begin anew. Not in the yacht.
- Any NPC's ship can be inspected and docked with; what it has beside a mission is made up and can't be taken.

Shuttles, gunboats and some freighters have **turrets** (`ship_turrets`): they shoot at what the ship attacks or at who has hit it, within the degrees they can turn, wherever it flies.

What scripts can do with ships of their own is in `docs/SCRIPTING.md`: `CallShip`, `SpaceShip`.

### Reverse engineering

Parts that were found show their level, 1 to 10. As many parts of one kind as their level says go into a component analysis tool (a novice shipwright makes it), "Analyze Component" in its menu, a name: one part comes out that has the best of each value and
1 to 6 % more (level 1: 1, 2 and 3: 2, 4 and 5: 3, 6 and 7: 4, 8 and 9: 5, 10: 6). It looks like the first that was put in and needs its certificate. The others are gone. What came out of a tool can't be analysed again.

- **One kind** is armour, booster, capacitor, droid interface, engine, reactor, shield or weapon, whoever built it.
- **The skill** has to be as high as the level: `engineering_reverse` for armour, `propulsion_reverse` for engines and boosters, `defense_reverse` for shields and weapons, `systems_reverse` for the rest. The skills are there: 1 for a novice, 2 more with each skill of the line, 10 for a master.
- **Lower is better** for mass, energy, refire rate, a droid's command speed and what a booster burns. What a capacitor takes from the reactor gets no bonus.
- Not there: rare parts that turn up on the way, and the eight fragments of a schematic. No experience is given; nobody has written down any.

`src/Common/PartAnalysis.h` has the rules, `src/ZoneServer/AnalysisTool.cpp` the tool, migration 306 the rest.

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
- **Repair** in that window mends the part, or the hull, with one kit from the inventory for each press (`repairShipComponentInSlot`); the kit made for it goes first, one that is used up is gone. The words are those of the panels aboard. Fighters have no other way to be mended with kits.
- **How well a ship yaws and pitches depends on its speed:** a tenth of its best while it stands, all of it at a third of its top speed, half at full speed (`shipTurnShare`, from a recording). The client is told
  by the zone, in steps of a tenth, whenever that changes.
- **The reactor's energy** goes to the engine first, then to shields, capacitor, weapons, droid interface and booster; what needs more than is left doesn't work. The client only shows the sum; that
  overburdened weapons are off is in "Ship weapon" (SWG wiki), the order is reconstructed.
- **Speed and turns** are the engine's; how much of them a hull makes (the first ships turn 1.6 times as fast as the engine says, about 80 degrees/s at best, a Y-wing as it says; migration 294), how fast it gains speed and starts to turn is the hull's (`ship_kits`, from the ships' pages on the SWG wiki; the numbers fit a recording of a later
  client in every digit). A shield generator that is stronger on one side counts as the middle of both.

### Flight computers, astromechs and pilots' commands

What an astromech or a flight computer can do with a ship, and the commands that the pilots' skills give, have their own page: `docs/SPACE_DROIDS.md`.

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

### Nebulas

Where they are, how often lightning strikes in them and with how many points are the client's (`space_nebulas`, migration 339, from `datatables/space/nebula`); a nebula does nothing else to a ship, the client's columns for that are all empty.

| System | Nebulas | With lightning | In each a second | Points |
|---|---|---|---|---|
| Corellia | 9 | 9 | 0.1 | 10 to 57 |
| Dantooine | 15 | 15 | 0.3 | 100 to 350 |
| Dathomir | 24 | 13 | 0.2 | 200 to 350 |
| Endor | 41 | 4 | 0.4 to 0.9 | 10 to 56 |
| Kessel | 15 | 13 | 0.2 to 1 | 10 to 220 |
| Lok | 15 | 10 | 0.1 to 0.3 | 10 to 50, one 150 to 345 |
| Naboo | 33 | 33 | 0.2 to 0.4 | 1 to 60 |
| Tatooine | 32 | 22 | 0.1 | 10 to 85 |
| Yavin | 25 | 25 | 0.1 to 0.4 | 5 to 45, near the wrecks 87 to 350 |

They overlap, up to six at a place. No station, arrival from the ground or hyperspace point is in the bad ones but Dantooine's first and Dathomir's fourth point.

- **A lightning** strikes beside a player's ship in the nebula, up to 450 m away and in any direction, 500 to 1,400 m long. All who see that ship see it. It lasts between half and all of the time the client has for it (1 to 6 seconds), and hits every player's ship
  that comes nearer than 4 m to it in that time, once. Shields and armour take it first, as with a bolt; from which side it comes is chance. NPCs' ships aren't hit.
- **That is** 14 hits and 3,700 points in 8 minutes in the middle of Dantooine's, where it is worst; an X-Wing with level 6 parts was as good as new after that, a starter's ship is lost there in some minutes.
- **`/nblast`** needs one: `docs/SPACE_DROIDS.md`.

### Collisions

Clients look after their own pilot's ship: when it meets a station, an asteroid, a freighter, a gunboat or a ship with rooms, they throw it back, as fast as it was, show sparks (`clienteffect/space_collision.cef`) and tell nobody. Fighters fly through each other.
Where each asteroid is only clients know, too; the zone knows the fields (`space_asteroid_fields`, migration 340).

- **What the zone goes by:** from one movement message to the next a ship flies another way, and faster than it can turn (23 degrees and what its engine can do in that time). If there is a station within 60 m of its size, a big ship within 40 m or an asteroid field within 200 m,
  it has met that. How hard is half of the change of its velocity: all of its speed head on, less from the side; what only brushes past costs nothing.
- **What it costs:** a sixth of the hull's points at 50 m/s, in proportion to the speed; shields and armour of that side take it first. Of two ships that meet, the one with less hull gets more. A freighter to be escorted takes no harm.
- **Fighters** that come nearer than half of their sizes together both get it, by the speed they close with.
- **An NPC's ship** that a player has met takes that for an attack, and so do its friends.
- The same two not again within a second and a half.

Players' ships don't hurt each other. NPCs' ships don't meet each other, asteroids or stations. In 8 flights of the first trainers' fourth assignment fighters met twice.

### Taunts

Pilots call out to each other in a fight. The client shows who says it, with the words, for a few seconds in the window in which it talks to stations, and writes them into the chat. Migration 344, `src/ZoneServer/SpaceTaunts.cpp`.

- **NPCs** have five sentences for each occasion (`string/en/space/taunts`): when they attack somebody, are hit by him, hit him, and are destroyed. The first and the last they say six times in ten, the others about once in eight hits, and nobody says anything to a ship for
  12 seconds after another one; only last words may come sooner. The lowest two ranks have texts of their own (`_low`). Freighters and shuttles say nothing.
- **`space_taunts`** says whose texts those of a side use, and whom one sees: some faces for each, always the same for one ship.
- **The ships of missions** call out what the client has for the mission (`taunt_1` to `_5`, the commanders of duties `dd_boss_taunt_1` to `_5`). A script does it with `SpaceShip.Taunt`; a ship that it has just called says it two seconds after it is there.
- **`/taunt <message>`** calls out to the ship one aims at, with 64 letters at most, every 10 seconds. Everybody aboard a player's ship hears it. An NPC that attacks the pilot answers.
- **`/toggleCombatTaunts`** switches them off and on again, on the ground, too. It is kept (`space_taunts_off`).
- Who is choosing an answer for a station near by hears none: it is the same window.

`/follow` needs nothing from the server: the client's own autopilot stays behind the ship one aims at, a player's or an NPC's.

### Players against players

A player's ship can only be hit by another player whose fight its owner has agreed to: by a duel, or by declaring. Migration 346, `src/ZoneServer/SpaceWar.cpp`, the rule itself in `src/Common/SpaceWar.h`.

- **Declared pilots.** Five Rebel and eleven Imperial stations take the declaration of pilots of their side, where the client's map has them ("To declare in open Player vs Player (PvP), approach the Rebel Station and target it"): above Corellia, Dantooine, Dathomir, Endor, Lok, Naboo and Yavin.
  "Not all of them, just the ones that have declared their affiliation": from half a minute later declared Rebel and declared Imperial pilots can attack each other, and nobody else. Freelance pilots can't declare. Who has a mission or a duty is told to finish it, and nobody declares in the yacht.
- **It lasts until he lands.** A jump, a logout in space and the next login change nothing. When his ship is destroyed it is over, too.
- **`/duel`** and `/endduel` go to the ship one aims at, with the client's words. A challenge is nothing until the other one answers with his; `/endduel` ends it for both, takes a challenge back or turns one down. Who has put the challenger on his ignore list isn't asked. It is over with a destroyed ship, a landing, a jump
  and a logout. No side, rank or declaration matters.
- **The owner of the ship decides,** nobody else: who sits at its controls, in a turret or walks about can neither declare nor duel (`duel:not_here`), and his own declaration or duel elsewhere doesn't count here. The whole ship fights, though, and guests see what it is in: their client shows the enemy, too.
- **Groups:** `/invite` goes to the ship one aims at. Members who have declared for different sides don't fight each other; they can duel.
- **What hits:** guns of the pilot and the turrets, missiles (else `wpn_fire_fail_missile_target`), the energy pulse, the nebula blast, and meeting each other: with three quarters of the points NPCs would get ("Lowered space PVP damage by 25%"). Parts, conduits and the hull suffer as from pirates. A missile that is on its way when a
  duel ends is lost. Bombers don't come for players ("Fleet Operations will not allocate craft to attack that target"). Nothing of all this touches a ship whose owner hasn't agreed, and bouncing off one costs neither anything.
- **Who has just come** (a launch, a jump, a login, back at the station after his ship was destroyed) can't be hit by players for 10 seconds, or until he fires.
- **Nobody slips away:** `/logout` is called off (`logout:aborted`) for 30 seconds after a hit by another player, or on one. A ship whose pilot has lost his connection stays as long as before and can be hit by whom he has agreed to fight. Landing and jumping stay as they are.
- **The loser** is towed to the station with what is left, as after a fight with pirates, and so are those aboard. The winner is told (`prose_target_dead`) and gets nothing for it: no experience, credits or faction points.

### Shipwrights, dealers and wrecks

- **Shipwrights** make every part of Mark I to V, upgrades that go into one of the optional places of a part (its lines are added: an overdriver's speed, and the energy it needs), repair kits, and the
  blueprints of 36 ships, with the server's ordinary crafting. Their trainers are in the starports of Coronet, Tyrena, Theed, Keren, Kaadara, Moenia and Dearic.
- **Chassis dealers** in fifteen starports build a ship from a set of blueprints, for 10,000 to 100,000 credits by how strong a pilot it is for. The ship has the hull and the mass of its blueprints and no parts, and stands
  at the starport. They ask before they build what one may not fly. Eight ships are the most that somebody can have.
- **Wrecks:** the pilot who has done most to an NPC's ship finds a part in 15 of 100: level 1 or 2 of the weakest ships, 7 or 8 of the strongest there are here. A dealer pays 1,000 credits for each level.
  A found part is like a shipwright's of its level, up to 15 % worse and 12 % better in each line, and has a name of its own: there are 1,000 of them, with their certificates, in the client.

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
| the missions, their texts and names, how many points a patrol has, the ships' names, what trainers say about them | the client: `string/en/spacequest`, `string/en/space/quest.stf`, `ship_names.stf`, `string/en/conversation/*_trainer_1.stf` |
| no missions in the yacht | the game's update notes of 16 November 2004 |
| the order of a trainer's missions, who is met in them, credits, faction points, things, the 7,500 experience | swganh wiki, the pages of the pilots' missions; the client's skill table |
| where the missions' points are, what their ships are worth, the waves' times, experience, how far is too far, which line is said when | **reconstructed** (migrations 310 to 312, `tools/reference/pilot_missions_sql.py`) |
| the missions of the second trainers, whom one meets, what they bring, the 60,000 experience | swganh wiki, the trainers' pages; the texts and words are the client's; **places, strengths, how many come (fewer than on the wiki), experience: reconstructed** (migrations 320 to 322, `tools/reference/pilot_second_sql.py`) |
| who the third and fourth trainers and the admirals are, their missions, what they bring | swganh wiki, the pages of the three pilot professions; SWG wiki, the trainers' pages. For Extok Evin and most of Adwan Turoldine there is none: whom one meets there goes by the client's texts. The missions, their order and systems, texts and words are the client's; **places, strengths, how many come (about two thirds of the wiki's numbers), experience, what is said when: reconstructed** (migrations 331 to 333, 336) |
| the Kessel system: who gets in where, the corvettes' way, time and guards, one after half an hour, their parts, 43,000 and 26,000 experience | SWG wiki, "Kessel system", "Corellian Corvette (space)", "Assault Gunboat"; how far the guns turn: the client. Where the stations are: the client's map (since migration 346). **The patrols and all strengths: reconstructed** |
| the duties, their texts and systems, five commanders for each, who comes; what trainers say about them, but for a few answers of pilots | the client: `string/en/spacequest/*_duty`, `string/en/conversation` |
| how a destroy duty goes: so many waves, places and commanders; 300 credits a ship, 900 for the commander, 103,500 in all; 5,000 for an escort of 5 to 10 minutes | SWG wiki, "Warvog Arkon", for his; waves of one and two: "Shamdon Kree"; as long as one likes: "General Ufwol" and the client's texts |
| what the first two trainers pay for duties, all strengths, ways and places, more ships in the waves after every second ship brought home | **reconstructed** (migration 338, `tools/reference/pilot_duties_sql.py`) |
| the stations' duties: their texts, systems, what is said, for whom they are | the client: `string/en/spacequest/*_duty`, `string/en/conversation/station_*`, and their names there; CorSec's: SWG wiki, "Cloak Missions (Space)"; those of Tatooine: "Tatooine Space Station"; those of Dathomir and Rori came on 10 February 2005 (Publish 13). **How far one has to be, places, strengths, pay: reconstructed** (migration 345, `tools/reference/station_duties_sql.py`) |
| recruiters, retiring | swganh wiki, the same pages; the client's words (`string/en/conversation/*_broker.stf`) |
| the texts of inspecting and docking | the client: `string/en/space/cargo`; distances and seconds are our own choice |
| how a hit is worked out | SWG wiki, "Jump to Lightspeed basics" |
| rooms of ships and their numbers | the client: `appearance/yt1300.pob`, `ykl37r.pob`, `vt49.pob` (migration 300, `tools/reference/ship_rooms_sql.py`) |
| the loot box: that finds go into it, its size, its words | the client: `shared_pob_ship_loot_box.iff`, `space/space_loot`; its place in the YT-1300 is measured, **in the other two, and who may open it: reconstructed** (migration 342, `tools/reference/ship_inside_sql.py`) |
| damage inside: that conduits burst, scorch and wear down what they lead to, that a breach leaves no air, what mends them, all words | the client: `space/space_interaction`, `space/space_item`, `shared_plasma_conduit_interior.iff`, `repair_kit_plasma_conduit`. The YT-1300's nine conduits are measured. **Where they are in the other two, how often, how much and how far: reconstructed** (migration 343) |
| what stands in the YT-1300 | measured in the game's later version, whose layout is the same; no client file says it. **In the other two it is reconstructed**: chairs and ladders from the pilot's view (`cockpit/*.iff`), consoles and shafts, panels where a wall is flat |
| reverse engineering | the client: `kb/kb_space_d.stf` ("shipwrightreverse"), `reverse_engineering_tool.stf`, `stat_d.stf`; the bonus, which values are better when they are lower: SWG wiki, "Reverse engineering", update notes of 7 December 2004. Which skill is for which part goes by what the skills of that line make |
| the yacht: what stands in it, its hull and parts, how it flies | measured in the game's later version, **but for what its booster takes: reconstructed**; that it was a reward for 180 days and has no weapons: SWG wiki, "Sorosuub Luxury Yacht", update notes of 26 October 2004 |
| which fighters have a gunner, his seat and his gun | the client: `abstract/slot/descriptor/ship_ywing.iff`, `ship_tieaggressor.iff`, `ship_hutt_turret_ship.iff`, `abstract/slot/arrangement/player.iff`, `datatables/space/ship_turret.iff`; that he comes from the group: SWG wiki, "TIE Aggressor" |
| what the pilot of such a ship can and can't do | SWG wiki, "Piloting Tips for Beginners"; the client's texts |
| what nobody can do aboard | the client's command table, the column `S:shipInterior` (migration 301, `tools/client/aboard_commands_sql.py`) |
| repair kits | SWG wiki, "Booster Repair Kit" and the others; the charges are the schematics' (6,000 to 12,000) |
| nebulas and their lightning: places, how often, how long, points | the client: `datatables/space/nebula` (migration 339, `tools/client/space_hazards_sql.py`). **Where it strikes and how often it hits: reconstructed** |
| what a ship bounces off, and that it does so by itself | seen with the Publish 14 client; big ships could be met from 16 November 2004 on (update notes); that NPCs' ships take it for an attack: SWG wiki, "Doing Your Duty". **What it costs: reconstructed** |
| `/nblast` works in nebulas, hits all around and the ship itself | SWG wiki, "Nebula Blast"; the client's texts. Its numbers are reconstructed |
| taunts: the words, the occasions, the two commands with their texts | the client: `string/en/space/taunts`, `space/space_interaction`, its command table; that they can be switched off: update notes of 16 November 2004. **How often, whose face, that NPCs answer: reconstructed** (migration 344) |
| declaring: where, for whom, until when, who can attack whom, half a minute, the refusals | the client: `datatables/clientpoi/clientpoi.iff`, `string/en/clientpoi_d`, `string/en/conversation/pvp_station_*`; that a destroyed ship ends it: SWG wiki, "Space Factional Commands" (a later version); three quarters of the damage: update notes of 16 November 2004 |
| duels between ships | the client: `string/en/duel`, its command table lets every seat of a ship use `/duel`. **That the owner decides, groups, 10 and 30 seconds, no reward: reconstructed** (migration 346, `tools/reference/declarations_sql.py`) |
| the messages | swganh wiki (`SHIP01`, `SHIP03`, `SHIP04`, `SHIP06`, `JTLShipLocationList`), and the Publish 14 client itself: what it accepts and sends |

**What a part is worth** goes by the shipwrights' schematics that the server's tables have had from the start (`draft_schematics`, `object/draft_schematic/space`): Mark I to V of everything, with least and most.
Migrations 287 and 288 brought the first ships and the pirates to that measure.

**Our own choice**, because no source has it: the parts of the first ships (a little below Mark I), every number of NPCs' ships, the share of hits on the hull (half), prices of repairs (0.4 credits a point), experience,
credits and parts from NPCs' ships, the dealers' fees, how many ships one can have, how long a jump is calculated (20 seconds), how far off the point one comes out, who is where and how many, how far everybody sees, the state of a rescued ship, how much worse damaged parts work, the 20 seconds after a lost connection, and of the ships with rooms how near one has to be to a terminal or a chair, that guests need no pilot's skill, and the 100,000 credits for building one. They are in the tables and at the top of the files.

## The messages

Client 20050408-18:00. A later client differs: the recordings on the wiki are partly from one.

**Coming and going by hyperspace:** the last byte of `SceneCreateObjectByCrc` is 1 for a ship that has just come out of hyperspace (within 3 seconds, our own choice), the last one of `SceneDestroyObject` for one that goes into it; the client
shows it so. That is what the others are told of a player who jumps, also within the system, and of ships that a script or a pilot's command calls and sends away. It is 0 for launching, landing, logging in and out, for wrecks and for
who comes into sight or gets out of it, and always for one's own ship.

**The ship object** (`SHIP`), after the fields that every thing has:

| Package | Fields |
|---|---|
| 3 | 22: 11 of a thing (6 its condition: 0x8 can be hailed, 0x4000 the wings are open); 11 how much it slides, 12 hull, 13 most hull, 14 chassis (checksum of its name), by slot: 15 most armour, 16 armour, 17 hit points, 18 most hit points, 19 flags (bit 0: doesn't work, bit 2: is on, the booster); 20, 21 most shields front and back |
| 6 | 23: 0 a number, 1 an empty list (**not** the text that later clients have there); 2 the ship's number in its zone, 3 acceleration, 4 braking, 5-7 how fast the turning changes (**pitch, yaw**, roll: rad/s²; the movements have yaw first), 8-10 turning **at its present speed** (rad/s), 11 top speed, 12 target, 13 its slot (112: none), 14 which slots can be aimed at (bytes, bits, the bits), 15 parts by slot (checksums), 16-19 four texts (17 the kind, `space_mobile_type`; 19 the side, `space_faction`), 20, 21 shields now, 22 guild |
| 1, for the owner | 41: 0, 1 unused; by slot: 2 efficiency, 3 of the energy, 4 energy needed, 5 mass, 6, 7 unused; weapons: 8 most damage, 9 least, 10 against shields, 11 against armour, 12 energy a shot, 13 seconds between shots, 14 ammunition now, 15 at most, 16 its kind; 17 most mass, 18 shields' recharge, 19 capacitor, 20 its recharge, 21-29 the nine flight numbers; turning and speed as the engine says them: the terminal's window shows them, 30 the reactor, 31 the booster's energy at most, 32 what comes back, 33 what it takes, 34 its acceleration, 35 its speed, 36 the droid interface's command speed, 37-40 droid, cargo |
| 4, for the owner | 6: mass, a share, energy in the capacitor, in the booster, two empty lists |

Slots are numbered in the order of `ship_chassis.iff`: 0 reactor, 1 engine, 2, 3 shields, 4, 5 armour front and back, 6 capacitor, 7 booster, 8 droid interface, 9 bridge, 10 hangar, 11 targeting station, 12-19 weapons.

**The control device** is an ordinary thing of the datapad; the ship is in it at place 4. **The pilot** is in his ship at place 5 (`abstract/slot/arrangement/player.iff`: a mount's is the first, 4).

**A ship with rooms** holds its cells, those what stands in them. The pilot is in his chair at place 15, at the operations station at 16, in the upper and lower turret, whose ladder they are both in, at 17 and 18, and in a cell at 4, as in a house
(`src/Common/ShipRooms.h`). His state says the same: bit 33 flies, 30 operations, 31 a turret, 32 about in a room. Everybody aboard gets packages 1 and 4 of the ship. Walking is a house's: movements with the cell as parent.

**In a fighter** both are in the ship itself: the pilot at place 5, the gunner at 8 (the client's arrangement of a player: 4 and the number of `ship_pilot`, 1, and `ship_gunner1`, 4), with bits 29 and 31.

| Message | What |
|---|---|
| controller `0x41C`, from the client | the terminal's window wants to know where the ships stand: the terminal |
| controller `0x41D` | the answer: a list of things and places, first the terminal and its starport, then each ship and its |
| `launchIntoSpace` | "&lt;control device&gt; 0", the terminal as target |
| `0x76026FB9`, both ways | where a ship is: 23 bytes, `src/Common/ShipFlight.h`. The client leaves its own ship's number out (0) |
| `0xB88AF9A5`, both ways | a shot: 21 bytes, there too |
| `0x65F27987` CreateNebulaLightningMessage | a lightning in a nebula: uint16 its number, int32 the nebula (the client's row, from 1), uint32 begin and uint32 end by the zone's clock in ms, float x 3 from, float x 3 to. 0.7 s before it begins |
| controller `0x126`, from the client | the target, uint64: in the name of the ship from its pilot, in the player's own from everybody else aboard |
| controller `0x3F5` on the ship, to everybody aboard | somebody has hit it: uint64 the ship that did (never 0), float x 3 where in space, float the points before shields and armour. Not for lightning, stations and asteroids |
| controller `0x3F8` | it has hit this ship: uint16 its number, int8 the side (0 front, 1 back), float the points. `0x3F9` would be damage by the nebula itself, with int32 the nebula in place of the number; the zone never sends it |
| controller `0x432` | a hit: three floats where it came from, seen from the ship, what took it (int32: 0 shield, 1 armour, 2 part, 3 hull), its share now and before (floats). One higher in later clients, which have three more floats after the first |
| `0x721CF08B` | a missile starts: u32 its number, u64 the ship that launches it, u64 its target, the two places, u32 seconds until it is there, u32 its kind, u32 the weapon, u32 the slot it is meant for |
| `0x1228CD01` | what became of it: u32 its number, u64 a ship, u32 a kind of countermeasure, u32 what: 0 lost, 1 hit (both with 0 for ship and kind), 2 thrown off by a countermeasure, 3 no missile: that ship throws countermeasures |
| controller `0x436`, from the client | the pilot asks whether somebody comes along: u64 the member. That one gets `0x437`: u64 the pilot. Later clients have all four one higher |
| controller `0x438`, from the client | the answer: u64 the pilot, u8 1 for yes. The pilot gets `0x439`: u64 the member, u8 |
| `launchIntoSpace` | "&lt;control device&gt; 2 &lt;member&gt; &lt;member&gt;": those who come along |
| `repairShipComponentInSlot` | "&lt;ship&gt; &lt;slot&gt;" at the terminal: one kit for that part; 112 for the hull |
| `pilotShip`, `unpilotShip`, `leaveStation` | commands without anything else |
| controller `0xF1` | where somebody stands who has got up, and a guest when his scene is ready: the cell, and as `0x71`, but numbered as on the ground, from 1 up: with a number below 0 the client acknowledges it and stays where it is |
| `boosterOn`, `boosterOff`, `openWings`, `closeWings` | commands without anything else |
| `0x08A1C126` UpdatePvpStatusMessage | of a ship: uint32 flags, uint32 the crc of "rebel" or "imperial" if its pilot has declared, else 0, uint64 the ship. Flags: 1 one can attack it, 2 it attacks, 4 declared, 32 an enemy. NPCs have 0, 1 or 3; players' ships 0, 4, 35 (a duel) or 39 (both declared), for each client its own |
| `0xCA2A548B` DogfightTauntPlayerMessage | somebody calls out: uint64 his ship, the words as a text of the client with its variables (unicode string, as in system messages), uint32 the crc of the model that is shown, 0 for the ship itself |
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

The stations' own stories, the beginners' zones (`space_tatooine_2` and others), Deep Space, an errand that one of the third trainers can send Naboo's Imperials on (to somebody named Barlow),
the wing of friends one can call. `docs/KNOWN_ISSUES.md` #251.
