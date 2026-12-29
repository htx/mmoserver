# Flight computers, droid programs and pilots' commands

What a pilot's flight computer or astromech can do in space, and the commands of the three pilot professions. This page is the agreement between
server and client; the first part has every message. *Sources* at the end; what no source says is marked **R** (reconstructed) or **ours**. **M** was measured in the game's later version.

## The words

- **Flight computer:** a thing in the inventory (`object/tangible/droid/shared_navicomputer_1.iff` to `_6`), which becomes a *control device* in the datapad
  (`object/intangible/ship/shared_navicomputer_1.iff` to `_6`) when it is initialized. It can't be taken back out.
- **Astromech:** a player's R2, R3, R4 or R5 (`docs/DROIDS.md`) with a data storage module. X-wings, both Y-wings and Z-95s take only an astromech, all other ships only a
  flight computer.
- **Program:** one of 56 (`datatables/space_command/droid_program_size.iff`), named `droidcommand_<x>`. It fills 1 to 35 units of a memory of 20, 40, 70, 110, 125 or 150, by the level.
- **Command chip:** `object/tangible/droid/shared_droid_space_memory_module_1.iff`, empty or with one program.
- **Droid interface:** the ship part in slot 8. Without a working one no program runs. Its command speed is how many seconds a program of the first level keeps it busy.

## Messages

Object controller messages have the usual head: `0x80CE5E46`, uint32 flags, uint32 which one, uint64 the player, uint32 0. Commands are the command queue's
(`0x116`: name's CRC, target, parameters as a wide string). Texts are system messages: `s:` stands for `space/space_interaction`, `d:` for `space/droid_commands`,
`p:` for `space/space_pilot_command`.

### What is in the datapad

Sent at the login after the device itself, for flight computers and for astromechs with a data storage module, without being asked; again whole when the device is new:

1. the control device: `SceneCreateObjectByCrc`, `ITNO` 3 and 6, end, contained in the datapad (`0xFFFFFFFF`);
2. its memory: a `TANO` with the template `object/tangible/datapad/shared_droid_datapad_<level>.iff`, contained in the device, in its slot (`4`). The template says how
   much goes in (`containerVolumeLimit`);
3. for every program an `ITNO` with the template `object/intangible/data_item/shared_droid_command.iff`, contained in the memory (`0xFFFFFFFF`).

The device's objects stay for as long as it does, also while the astromech is called or the player flies. A program that is loaded or destroyed later comes and goes by itself:
create, baselines, containment, end; or `SceneDestroyObject`.

**Attributes** (`AttributeListMessage`, asked for with `getAttributesBatch`):

| Of | Name | Value |
|---|---|---|
| a chip with a program; a program in a memory | `droid_command_name` | the name as it is in the table: `droidcommand_reactoroverloadone` |
| the same | `droid_command_program_size` | `5` |
| a device | `droid_program_expended_memory` | `35/110` |
| a device with programs | `droid_program_loaded` | the name of one (`@space/droid_commands:droidcommand_...`), a line for each |

A chip without a program has neither of the first two. One with a program is called `space/droid_commands`, `<program>_chipname`.

### Menus

| On | Entry | What it does |
|---|---|---|
| a flight computer in the inventory | 211, `@pet/pet_menu:init_navicomp_dpad` | the thing goes, the device comes into the datapad. Refused if one is there: `s:already_active_navicomp`, `...2`, `...3` |
| a device in the datapad | 66 (program) | none of the server's: the client opens its window |
| a device in the datapad | destroy | the flight computer and its programs are gone. Not while it is in a ship that flies |
| an empty chip | `ITEM_USE` (20), `@space/space_interaction:memory_chip_program` | a list box: title the same, text `@space/droid_commands:droid_program_prompt`, one line for each program that the player's skills give him (`@space/droid_commands:droidcommand_...`). The chosen one is in the chip then: its name and its attributes change. Without any: `s:no_droid_commands` |

### Programming a device

The client's window (**"Flight Commands"**, texts `ui_droid`) shows on one side the commands `droidcommand_*` that the player has (they are in his list of skill commands, `PLAY` 9) and the
chips he carries, on the other what is in the memory. It sends everything at once, client to server, flags `0x23`:

`0x435`
| | |
|---|---|
| uint32 n, then n times a string (uint16 length, ASCII) | programs that he knows by himself |
| uint32 n, then n times uint64 | chips to be used up |
| uint32 n, then n times uint64 | programs (the `ITNO`s) to be destroyed |
| uint64 | the control device |

The zone destroys first, then loads. For each one loaded the program object comes (above), the chip goes, and `d:droid_command_programmed_flightcomputer` or, for an astromech,
`d:droid_command_programmed`. Refused: `d:droid_command_programmed_already`; `d:droid_command_not_enough_room`; a program that his skills don't give; somebody else's chip or device; in space. There is no
other answer.

### Into a ship, and out of it

At a starship terminal, as a ship part: `associateDroidControlDeviceWithShip`, target the terminal, parameters `"<ship id> <device id>"`; `0` for the device takes it out. `unassociateDroidControlDeviceWithShip`
`"<ship id>"` does that too. The ship id is the one that `installShipComponent` takes.

- The ship's owner package (`SHIP` 1) names it: **field 37, uint64**, 0 for none; a delta when it changes. With it goes `s:ship_droid_set`.
- Without a droid interface it goes in all the same, and `s:no_droid_command_module` says that it can't do anything so.
- Refused: `s:droid_interface_disabled_no_equip`, `s:droid_not_certified` (`cert_droid_astromech_<level>`), `s:need_astromech`, `s:need_flight_computer`,
  `s:not_an_astromech_for_space` (any other droid, or one without a data storage module), and what `installShipComponent` refuses.
- One device is in one ship at a time: it leaves the other.

### Running a program

`droid` (CRC `0x2DA5ECED`), no target, parameters the program: `/droid droidcommand_shieldnormalize`.

**Who can:** in a ship without rooms its pilot. In one with rooms everybody but the pilot, as the client's command table has it (below); the seat for it is the operations station (16). He needn't be the ship's owner, nor know the program: it is in the
owner's device. The waiting times are his own, not the ship's: another one who takes the seat has none yet.

**What can be run** is in the list of skill commands of whom flies a ship without rooms, or sits at the operations station: for every program in the device's memory the entry `droid+droidcommand_<x>`, sent as the rewritten
list (`PLAY` 9, field 0) when he comes into space or sits down. As with `startDance+basic` the part after the plus is the parameter. They are gone from the list when he gets up, or is back on a planet.

| Where in a ship: the columns of `command_table_space.iff` | fighter's pilot | pilot of a ship with rooms | operations | turret | about in it |
|---|---|---|---|---|---|
| `droid`, `iffscramble`, `pumpreactor` | yes | | yes | yes | yes |
| the other commands of the pilots' professions | yes | | yes | | |
| `boosterOn`, `boosterOff`, `hyperspace`, `aborthyperspace`, `undock` | yes | yes | | | |
| `escapePod` | yes | | | yes | yes |
| `inspect`, `dock`, the wings | yes | yes | yes | yes | yes |

Missiles are fired with the message for bolts, by weapon groups, not with `launchMissile`, which did nothing but show one: they stay the pilot's ("Pilot: ... fire all 3 of your ordnance at the exact same time", SWG wiki, "Multi-Player Ship Operation Guide").

Answers, in this order of asking:

| | |
|---|---|
| no device in the ship | `s:droid_command_fail_no_droid` |
| no droid interface | `s:droid_command_fail_no_interface` |
| it doesn't work | `s:droid_command_fail_interface_disabled` |
| the program isn't in the memory | `s:droid_command_fail_no_command` |
| still busy | `s:droid_command_delay`, `%DI` seconds |
| the part isn't there; doesn't work | `s:droid_component_not_installed`; `s:droid_component_too_damaged`, `%TO` `s:reactor`, `s:engine`, `s:shield`, `s:capacitor`, `s:weapon`; for all weapons `s:droid_command_weapons_too_damaged` |
| it is changed already | `s:component_already_modified` |
| too little energy to move | `s:no_front_shield_energy`, `s:no_back_shield_energy`, `s:no_capacitor_energy` |
| it runs | the program's own text, `d:` and the column *Text* below |
| ready again | `s:droid_delay_ready`, when its seconds are over **M** |

Four programs of the client's 56, `droidcommand_breaklockone` to `four` (missiles lose the ship), aren't here: no skill gives them, and no source says where they came from.

`droidcommand_mutedroid` switches `s:droid_delay_ready` and the programs' texts off and on; refusals are always told. It says `s:mute_droid` or `s:unmute_droid`.

**How the client learns what a program has done:** by deltas of the ship to those who have its owner package. `SHIP` 1 field 2 is a list of floats by slot, how well a part does what it does; field 3 the same for how it
uses energy. Both are 1 for a part as it was made. The values themselves (fields 4 to 36) stay what they are without a program.

| Part (slot) | Effective |
|---|---|
| reactor (0) | energy = field 30 x general |
| engine (1) | needs field 4 / energy. Speed and turns: `SHIP` 6 fields 3 to 11 have them already |
| shield (2) | the most of front and back: `SHIP` 3 fields 20 and 21 have them already |
| capacitor (6) | most and recharge = fields 19 and 20 x general |
| weapon (12 to 19) | damage = fields 8 and 9 x general; needs field 4 / energy; a shot takes field 12 / energy |

What changes at once (shields, capacitor) comes as always: `SHIP` 6 fields 20 and 21, `SHIP` 4 field 2. Whether a part has no energy: bit 0 of its flags (`SHIP` 3 field 19), as before.
Landing, a jump to another system and a logout end all of it: there is a new ship then, with ones.

### The programs

*Busy* times the droid interface's command speed is how many seconds the next one has to wait.

| Program `droidcommand_` | Units | Text `d:` | What it does | Busy |
|---|---|---|---|---|
| `mutedroid` | 1 | | see above | 0 |
| `reactoroverloadone` `two` `three` `four` | 5, 10, 20, 25 | `reactor_overload_one` ... | general 1.1, 1.3, 1.6, 1.9 **M** | 2, 3, 4, 5 |
| `reactornormalize` | 1 | `reactor_normalize` | back to 1 | 1 |
| `engineoverloadone` ... | 5, 10, 20, 25 | `engine_overload_one` ... | speed and turns 1.1, 1.2, 1.3, 1.5 **R**; energy 0.75 **R**, 0.5, 0.35, 0.2 | 1, 2, 3, 4 |
| `engineefficiencyone` ... | 5, 10, 20, 25 | `engine_efficiency_one` ... | speed and turns 0.95, 0.9, 0.85, 0.8 **R**; energy 1.1, 1.25, 1.4, 1.7 **R** | 1, 2, 3, 4 |
| `enginenormalize` | 1 | `engine_normalize` | back to 1 | 1 |
| `weaponoverloadone` ... | 5, 10, 20, 25 | `weapons_overload_one` ... | all weapons that shoot bolts: damage 1.2, 1.4, 1.6, 2 **R**; energy 0.75 **R**, 0.5, 0.35, 0.2 | 2, 3, 4, 5 |
| `weaponeffeciencyone` ... | 5, 10, 20, 25 | `weapons_efficiency_one` ... | damage 0.95, 0.9, 0.85, 0.8 **R**; energy 1.1, 1.25, 1.4, 1.7 **R** | 1, 2, 3, 4 |
| `weaponnormalize` | 1 | `weapons_normalize` | back to 1 | 1 |
| `weapcappowerupone` `two` `three` `four` | 5, 10, 20, 25 | `weapcap_powerup_one` ... | capacitor general 1.25, 1.5, 1.75, 2, and energy the same **M** | 0.75, 1.5, 2.25, 3 |
| `weapcapequalize` | 1 | `weapcap_equalize` | back to 1 | 1 |
| `weapcaptoshieldone` ... | 5, 10, 20, 25 | `weapcap_to_shield_one` ... | 25, 50, 75, 100 % (the first **M**, the others **R**) of what is in the capacitor to the shields, more to the side that lacks more **R** | 1 |
| `shieldadjustfrontone` ... | 5, 10, 20, 25 | `shield_adjust_front_one` ... | the most of the front 120, 130, 140, 150 %, of the back 80, 70, 60, 50 %. What is too much is lost, what is missing recharges | 1, 2, 3, 4 |
| `shieldadjustrearone` ... | 5, 10, 20, 25 | `shield_adjust_rear_one` ... | the other way round | 1, 2, 3, 4 |
| `shieldnormalize` | 1 | `shields_normalize` | both 100 % | 1 |
| `shieldbacktofronttwenty` `fifty` `eighty` `hundred` | 5, 10, 20, 25 | `shields_backtofront_twenty` ... | 20, 50, 80, 100 % of what the back has to the front; what doesn't fit is lost | 1 |
| `shieldfronttobacktwenty` ... | 5, 10, 20, 25 | `shields_fronttoback_twenty` ... | the other way round | 1 |
| `shieldemergencyfront`, `shieldemergencyrear` | 35 | `shield_emergency_front`, `..._rear` | 75 % of the other side and 75 % of the capacitor to this one; what doesn't fit is lost | 4 **R** |

A part that a program has changed has to be brought back to normal before another can change it (`s:component_already_modified`); the shields' two maxima count as one part, the capacitor as another. Moving energy is always possible.
An overloaded part that the reactor can't feed any more goes off, as any other.

## Pilots' commands

Each is a command of its own, given by a skill, without parameters; the target is the ship he looks at where one is needed. In a ship with rooms the operations officer gives them, with his own skills and his own waiting times (the table above).
What one does to the ship is the ship's: a second officer can make it last longer, not stronger.

**Special tactics** (skill mod `pilot_special_tactics`, 20 with the first skill of the line, 100 for a master) decides whether one works: `50 + tactics / 2` of 100, 10 less for the second and 20 less for the third of a kind **R**. A miss by more
than 30 is a bad one **R**. After any of them the pilot has to rest, four minutes and ten seconds (**M** after `ethrust`, taken for all): `s:pilot_command_delay` and `s:pilot_command_delay_bit` (less than a minute) or `..._some`.

Effects on the ship come as with the programs: general and energy in `SHIP` 1, flight in `SHIP` 6, flags for what is off.

| Command | Who | What it does | Texts `s:` |
|---|---|---|---|
| `iffscramble` | Rebel, Freelance | All NPCs who attack him let go for 30 s **ours**, unless he shoots at them. | `iff_spoofed`; miss `iff_spoofing_unsuccessful`; nobody attacks `iff_spoof_dont_bother`; within 5 minutes again `iff_spoofed_already` |
| `eshields` | Rebel | The shields recharge five times as fast, the capacitor not at all **R** (numbers) | `emergency_shields`, at the end `emergency_reset`; too early `already_emerg_shlds` |
| `eweapons` | Imperial | The capacitor recharges five times as fast, the shields not at all | `emergency_weapons`, `emergency_reset`, `already_emerg_wpn` |
| `ethrust` | Freelance | 1.3 times as fast, also in turns, energy 1.3; shield generator and weapons are off, the shields keep what they have **M** | `emergency_thrust`, `emergency_reset`, `already_emerg_engines` |
| `pumpreactor` | Imperial | 1.5 times the energy, 1.25 times as fast | `do_reactor_pump_one`, `..._two`; at the end `reactor_normalizing`, `reactor_stabilized`; while a program overloads it `aborting_reactor_pump`; too early `reactor_pumped_already` |
| | | *These four* last 20 to 40 s, by how well it went: 39 s once **M**, the rest **R**. *A miss* shuts the ship down for 10 s, a bad one for 30: no part works | `scramming_reactor`, then `beginning_reactor_restart`, `emergency_reset` |
| `vrepair` | Rebel | The most damaged part gets half of what it lacks from the others, who lose as much together; how well it works says how much more or less they lose | `vampiric_repair`, `vampiric_repair2`, then `vampiric_great_success` (half), `..._good_success` (three quarters), `..._success` (as much), `..._slight_fail` (half as much again), `..._big_fail` (twice); nothing worth it `vampiric_repair_useless_abort` |
| `vrepairother` | Rebel | The same for another player's ship within 300 m **ours**, both standing | `vampiric_repair_other_underway`; to the other `p:vampiric_repair_other_underway_recipient`; `vrepairo_repair_target_invalid`, `vrepairo_cant_repair_npc`, `repairo_cant_heal_enemy`, `repairo_out_of_range`, `p:cannot_repair_other_must_shutdown`, `vampiric_other_repair_useless_abort` |
| `jstart1`, `2`, `3` | Rebel | At least half a capacitor, all of it, to the shields of another player's ship within 300 m **ours**; with 2 also up to 50 %, with 3 up to 90 % of his own shields' most | `jstart_beginning`; to the other `jstart_recipient_alert`; miss `jstart_failure`, bad `jstart_big_failure`, `..._2` (a tenth of each part's points); `jstart_no_target`, `jstart_cant_repair_npc`, `jstart_cant_heal_enemy`, `jstart_out_of_range`, `jstart_not_charged`, `jstart_target_no_shield` |
| `epulse1`, `2`, `3` | Freelance | At least half a capacitor, all of it, as damage to every enemy within 300, 400, 500 m: 1, 1.5, 2 points for each of energy; 2 and 3 also hit a part. 3 takes the shields too and hits everybody **R** (numbers) | `epulse_firing`, two seconds later it goes off; miss `energy_pulse_failure`, bad `energy_pulse_big_failure` (it hits himself); friends near `epulse_not_enemy` (1 and 2); `epulse_not_charged`, `epulse_systems_disabled` |
| `bstrike1`, `2`, `3` | Imperial | One, two, three TIE bombers with one, two, three fighters against an enemy NPC he looks at. They go when it is destroyed, when half of them are lost, or after five minutes **ours** | `calling_bomberstrike`, `bombers_arriving`, `strike_bomber_destroyed`, `escort_ship_destroyed`, `bombers_mission_complete`, `bombers_evacuating`, `strikeforce_withdrawing`; miss `bomberstrike_bad_skillcheck`; `already_bmbr_strike`, `bomber_not_enemy_1`, `..._2`, `systems_disabled_strike_pack` |
| `ptrap1`, `2` | Freelance | Three or five pirates come and attack who is near: his enemies first, else himself | `calling_pirate_raid`; miss `none_around_pirate_raid`; `already_pirate_raid`, `systems_disabled_pirate_raid` |
| `inspacerepair`, `inspacereload`, `inspacerr` | Rebel | A ship comes to him while he stands and nobody attacks him, says what it would cost, and works when he gives the command once more within a minute **R**. Repairs mend half of what is broken, launchers get back what they had but for a tenth **R**. It leaves when somebody attacks | `calling_repair_ship`, `repair_arrive_hyperspace`, `p:inspacerepair_service_fee`, `p:spacereload_confirm_instructions`, `complete_repair`; `cant_be_moving`, `unable_to_call_repairship`, `repair_otw`, `p:spacerepair_unnecessary`, `p:spacerepair_no_reload_needed`, `p:spacerepair_not_enough_money_repair`, `..._rearm`, `..._repair_rearm`, `p:spacerepair_attack`, `p:spacerepair_no_pob` |
| `nblast` | Imperial | In a nebula, with at least half a capacitor, all of it: an explosion after four seconds, 3 points for each of energy to every enemy within 600 m, and up to half of that to his own ship, the less the better it went. A bad miss hits only him, with half **R** (numbers) | `nblast_calling`, `nblast_execute`; miss `nblast_skill_abort`, `nblast_skill_abort_fail`; `nblast_no_nebula`, `nblast_not_ready`, `nblast_systems_disabled`, `nblast_already`; has he left the nebula: `nblast_unknown_failure` |

`lightEngineScramble` is in the client's command table, but no skill gives it and no text says what it did.

Bombers, pirates and the repair ship go at once when who called them leaves the system: by a landing, a jump, a logout or a lost connection.

What the called ships say comes as a comm message, the frame that stations and trainers use (`docs/SPACE.md`), if there is a text for it.

## Sources

| What | From |
|---|---|
| names, units, which devices can be programmed | the client: `datatables/space_command`; the memory's room: `object/tangible/datapad/shared_droid_datapad_*.iff`; swganh wiki, "Droid Data Module Usage" |
| texts, and with them what can be refused and that a changed part has to be normalized first | the client: `space/droid_commands`, `space/space_interaction`, `space/space_pilot_command`, `cmd_d`, `ui_droid`, `pet/pet_menu` |
| which skill gives which program, command and certificate, special tactics | the client's skill table (`skills_skillcommands`, `skills_skillmods`) |
| who can do it in ships with rooms | the client: `command_table_space.iff`, the columns `S:pilotingShip`, `S:pilotingPobShip`, `S:shipOperations`, `S:shipGunner`, `S:shipInterior`; the times are the player's: SWG wiki, "Multi-Player Ship Operation Guide" |
| that a flight computer goes into a ship without a droid interface | measured in the game's later version |
| which ships take an astromech | swganh wiki, "Droid Data Module Usage"; SWG wiki, "Flight computer" |
| the messages | the Publish 14 client: what it sends and accepts; the deltas of the ship: `docs/SPACE.md`, "The messages" |
| shields' shares, 75 % in an emergency | SWG wiki, "Shield Front Adjust - ... (Routine)", "Emergency Shields Front (Routine)". For the reinforcements the names' 20, 50, 80, 100 are taken, the wiki has 25, 50, 75, 100 |
| the values with **M** | measured in the game's later version, with a master freelance pilot at the operations station of a YT-1300 with a droid interface of 33.5 |
| weapons' energy twice, 2.86 and five times | SWG wiki, "Ship reactor", "Ship weapon" |
| how long a program keeps busy | SWG wiki, "Ship droid interface": the command speed times the level; five times for weapons and reactor, three times for the capacitor's fourth, about once for the shunt |
| that `ethrust` takes the power from shields and weapons, "to the point of disabling some of them" | the client: `cmd_d`; swganh wiki, "Emergency Thrust (Ability)". The SWG wiki ("Freelance Pilot") also lets the shields "slowly dissipate", without saying when that was: measured, they didn't |
| what the pilots' commands do | SWG wiki, "Pilot command", the pages "... (Space Ability)", the three pilot professions; `cmd_d` |
