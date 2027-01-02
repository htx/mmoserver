# Test plan

Client tests for everything fixed so far, so each fix is confirmed with a
real client before moving on to the Windows build. Details of each issue are
in `docs/KNOWN_ISSUES.md` (numbers in brackets).

**Status:** ✅ confirmed with a client · 🧪 to test · ⚙️ server-side
check only (no client test needed).

## Before testing

```bash
cd ~/mmoserver && ./server.sh stop && git pull && ./build_server.sh
```
```bash
sudo ./mmoserverdb/setup.sh update-procedures
```
```bash
./server.sh debug -g
```

Logs are in `~/mmoserver/build/linux-debug/bin/logs/<server>.out`. If a
server crashes, gdb stops it and the backtrace is at the end of its log.

## To test

| # | Area | What was wrong | How to test | Expect |
|---|---|---|---|---|
| T3 | Login | Refusals were silent [6] | If anything is refused at the galaxy screen | `connection.out` has a `Refusing account N: <reason>` line; send it to me |
| T4 | Script events | New | `sudo ./mmoserverdb/setup.sh update`, then on Tatooine: log in, walk into Mos Eisley, talk to an NPC and pick an option, use a radial menu item, kill a creature, log out. Watch `tail -f tatooine.out \| grep 'event:'` | one `event:` line per action, with the player's id as `source` |
| T5 | Scripts | `print` output was lost [15] | Start Tatooine | `tatooine.out` has `[script] WeatherController v.0.2` and `[script] event_logger: listening to 9 events` |
| T12 | Combat | Incaps all lasted 30 s, then 30 and 60 | Get incapacitated by a weak and by a strong creature, and a third time within 10 minutes | The harder the last hit, the longer you lie, 3 to 50 s; the third time kills; `tatooine.out`: `incapacitated (N in the window) for S s` |
| T13 | Combat | Taunt never switched a creature's target | With a second player fighting a creature, Taunt it | The creature turns on the taunter; `tatooine.out`: `Creature ... taunted by ...` |
| T14 | Creatures | Lairs never spawned [5j] | Wait 3-6 minutes after Tatooine starts, then visit a lair region (about -2200,-4700 to -1500,-3950) | Lairs with creatures; `tatooine.out`: `Lair ... spawned` |
| T15 | Combat | Still in combat after the opponent dies [5i] | Kill a creature that was your only opponent | Combat music and state end without `/peace` |
| T16 | Creatures | Stats from the creature tables (migration 011) | `sudo ./mmoserverdb/setup.sh update`, then near Bestine walk up to womp rats and rills | They no longer attack on sight; attacked, they fight back; womp rats hit less often than before (28%) |
| T17 | Creatures | No pack assist | Attack one womp rat with others nearby | The other womp rats join; `tatooine.out`: `assists its pack against` |
| T19 | Scout | Harvesting a corpse did nothing [23] | As a Novice Scout, kill a womp rat and use the corpse's radial: Harvest corpse, then on another corpse Harvest meat, hide and bone | "You harvest N units of <resource>." (a few from a womp rat; more from higher levels and with more skill); the resource in the inventory; scout XP; a second harvest of the same corpse is refused; `tatooine.out`: `Harvest by ...` |
| T20 | Combat | Area and cone specials hit one target; Dive/Kip Up/Roll Shot kept the posture | `sudo ./mmoserverdb/setup.sh update`; with two or three womp rats close together use an unarmed Spin Attack (area), and with a carbine or rifle a cone special at a rat with others behind it; with a pistol Dive Shot | Every rat in reach takes a hit (`Special ... also hit N` in `tatooine.out`); Dive Shot leaves you prone, Roll Shot kneeling, Kip Up Shot standing |
| T23 | Security | Malformed packets could read past a message's end [3b] | Play normally for a while: log in, chat, mail, trade, craft | Nothing new; no `Message read past its end` in any log |
| T24 | Security | Player text built into SQL [3c] | Log in (client and launcher); create a character with a biography; send a mail with an attachment (a waypoint) to yourself; add and remove a friend; rename a waypoint; make and join a chat channel; list an item on the bazaar with a description containing `'` and `%`; tip someone at the bank; set your biography | Everything works as before; the bazaar description shows exactly as typed; no `Prepared statement failed` in the logs (if there is one, send it to me) |
| T25 | Cloning | Storing clone data was invalid SQL [3d] | At a cloning terminal, store your clone data | "Clone data saved"; the zone keeps running; `tatooine.out` has no SQL error |
| T41 | Bazaar | Retrieve and cancel worked on anyone's listing | Normal use still works (sending another player's listing id needs a modified client): retrieve and cancel your own listings; with the second character bid on an auction, then cancel it as its seller | Your own listings retrieve and cancel as before; the bidder gets one cancellation mail; `chat.out` has no `refused` lines |
| T43 | Missions | Switched off by the original team [28] | On Tatooine at a Bestine mission terminal: Refresh and open some details. Accept a destroy mission and go to its waypoint; within about 128 m the waypoint should jump to the lair. Destroy the lair. Accept and abort a second one. Then a deliver mission (talk to both NPCs), and see what the artisan, entertainer and scout terminals list. Run under `debug -g` | Destroy: a womp rat or rill lair with creatures at the exact waypoint; destroying it gives "mission complete" and the credits; `tatooine.out`: `Destroy mission ... lair ... requested` and `... completed by`. Aborting leaves no crash. Which other kinds work; a crash gives a backtrace |
| T18 | Creatures | No killers | Get incapacitated by a killer (none spawn on Tatooine yet; for now check that a womp rat leaves you incapacitated) | A womp rat does not deathblow; `deathblows` appears only for creatures marked Killer |

## Step 2: built but never played

Roadmap step 2 (`docs/PRECU_AUDIT.md`, the "Code" rows): systems whose
code is there but that no one has played on this server. The point is to
find out what works, so for each test note what happened, even when it
fails part way; a failure here is an issue to file, not a bug in a fix.

The character builder terminal (the frog) has a **Currently testing** menu
at the top with what this pass needs: each crafting tool with its station
(experimenting needs both, within 25 m; the generic tool has no station),
guild hall deeds and camp kits. Its menus have a Back button, picking an
item keeps the menu open, and Manage Resources lists only resources
spawned now, by group (Mineral, Chemical, Flora...).
Items, professions, resources and credits come from the character builder
terminal (Manage Professions, Manage Items, Manage Resources, Manage
Credits). Run with `./server.sh debug -g`, so a crash leaves a backtrace.

| # | System | How to test | Note |
|---|---|---|---|
| T27 | Crafting | Master Artisan from the terminal; get a Crafting Tool (the terminal's Tools menu) and resources (Manage Resources: a metal, a mineral, a chemical). Use the tool on a simple schematic (a survey tool or a generic item); assemble; experiment with a few points; create the item; then make a prototype and a manufacturing schematic | Each window opens; the assembly result (success or failure message); experimentation changes the numbers; the item lands in the inventory with its attributes; the schematic is in the datapad; crafting XP |
| T28 | Crafting stations | With a crafting tool, craft next to a public crafting station (in a city), then away from it | Schematics needing a station only appear near one; any difference in the result |
| T29 | Harvesters | Get a Mineral Harvester deed (the terminal's Harvesters menu) and credits. Survey for a good mineral spot, place it, then from its radial: deposit power and maintenance, choose the resource, turn it on. Come back after 10-20 minutes | Placing works (deed used, structure appears, lot count); the status window; the hopper fills; Retrieve puts resources in the inventory; maintenance and power go down |
| T30 | Factories | Get a Food or Equipment Factory deed, place it, pay maintenance and power. Put a manufacturing schematic from T27 in it with the resources it needs in its input hopper, set a run and start it | The schematic is accepted; crates appear in the output hopper; they can be taken out and opened |
| T31 | Housing | Get a Tatooine Small house deed, place it outside a city's no-build zone. Enter it; open the structure terminal: name it, pay maintenance, add your other character to the entry list, then to the ban list; put a piece of furniture (Furniture menu) inside, move and rotate it, pick it up. Try to destroy the house with something in it, then empty it and redeed or destroy it | Refused while anything is inside ("Please remove all items...") [88]; Placement and its countdown; doors open for the owner; the other character can enter or not as the lists say; furniture placed, moved, picked up; redeed gives the deed back; lots freed. Positions inside may be mirrored [5c] |
| T32 | Guild hall placement | Get a Tatooine Guild Hall deed and place it | Placement works; a guild terminal inside, in the lobby: found a guild there, sponsor your other character and accept them, chat with `/guild` (`GUILDS.md`) |
| T33 | Missions: destroy | At a mission terminal in Bestine, take a destroy mission, go to the waypoint and destroy the lair | The list fills; the waypoint; the lair spawns; reward credits when it is destroyed |
| T34 | Missions: deliver | Take a deliver mission, collect the package from the first NPC and bring it to the second | Both NPCs appear and talk; the package; the reward |
| T35 | Missions: survey, crafting, entertainer, recon | As a surveyor, artisan, dancer or musician, and scout, take one mission of each from the matching terminals and do it | Which kinds list; which complete and pay. Recon: reach the waypoint |
| T36 | Groups | With the second character: invite, accept, group chat, make the other leader, kick, disband; kill a creature together | Group window; chat in the group channel; XP split; loot permission on the corpse |
| T37 | Vehicles | Get a Swoop and a Speederbike from the terminal (Vehicles menu). Call one from the datapad, mount, drive, dismount, store it; call it inside a building, in the wild and in a town | Calling, mounting and storing work; 15 seconds in the wild, at once in a town; speed; refused indoors; the other character sees you riding |
| T38 | Image design | Image Designer from the terminal; with the second character as the target, open the design window, change a hair style and a colour, both accept | The window opens on both clients; the change applies and stays after relogging |
| T39 | Camps | Novice Scout; get a Basic Camp (Camps menu), place it in the wild, sit in it and wait with some wounds | The camp appears with its terminal; damage and wounds heal faster inside, battle fatigue not; it goes away after its time |
| T40 | Bank and trading | Deposit and withdraw at a bank terminal; then trade an item and some credits with the second character through the trade window | Credits move as shown; the item changes owner and stays after relogging |
| T35a | Crafting mission [28] | Run `./setup.sh migrate`, restart; as an artisan with a generic crafting tool, take a crafting mission from an artisan terminal; open the crafting tool; go to the first waypoint and talk to the NPC; craft the part from the three components; take it to the second waypoint and talk to the NPC. Take a second one and abort it | On accepting, a message that you have the schematic, and it is in the tool's list; the NPC gives three components; the part crafts (no experimentation); the second NPC takes it and the mission pays. After the abort the schematic is gone from the list. Talking to the second NPC without the part: "You do not have the finished part" |
| T44 | Tatooine lairs [step 3] | Run `./setup.sh migrate`, restart the Tatooine zone; check the log for "Lairs: 7 cities"; leave Bestine and walk out in one direction for 2 km, looking at what you meet; fly or ride to two other towns and do the same | Weak creatures (levels 1-5: mynocks, dwarf eopies, kreetles) within about 600 m of a town, levels 6-8 further out, 9-11 beyond 1.5 km; nothing inside a town; lairs where creatures come out when attacked. Note anything in the wrong place or with no model or name |
| T44a | Lairs on the other planets [step 3] | Run `./setup.sh migrate` (029-037), restart; on Corellia and Naboo, walk out of Coronet and Theed as for T44; check one secondary planet (Lok or Yavin 4) near an outpost | As on Tatooine: weak creatures near towns, stronger further out, nothing inside a town, models and names correct. Each zone's log says "Lairs: N cities" |
| T31a | House sign [30] | Run `./setup.sh migrate`, restart; walk to a house you own; place a new house and wait for construction; rename one (structure terminal) | Each house has a sign near its door with the house's name; the new house gets one when it finishes; renaming changes the sign. Send a screenshot of each house type so the sign's place can be corrected |
| T39a | Camp terminal [43] | Run `./setup.sh migrate`, restart; place a basic camp and one other camp; use the control panel: **Status**, then **Disband** as the owner; have the second character check that they get Status but not Disband | Every camp has a control panel next to the fire; Status lists owner, up-time and visitors; Disband removes the whole camp and you can place another. Send a screenshot of where the panel stands |
| T40a | Bank items [27] | At a bank terminal of the planet you joined: radial **Bank Items**; drag an item and a resource stack from the inventory into the box; close it, relog, open it again; drag one back out; try **Quit** with something still in the box; walk away from the terminal and try to drag an item in | The box opens; the items stay in it after relogging and come back out; quitting is refused while it holds something; away from a terminal you're told to be at one. On another planet's bank: "You are not a member of this bank." |
| T45 | Creature handler [284] | Run `./setup.sh update`, restart all; for a quick test set `babies` in `pet_settings` to 14 and restart the zone. As a novice creature handler look for "(baby)" at lairs of small creatures near a town, choose **Tame** on one, and stay beside it; call the pet from the datapad; **Train** a word, say one's own word to it, say it again after "?"; let it follow, stay, guard and attack; store it | Three lines, tamed or not; it learns with "You teach your pet a new command"; it does what it is told; 15 seconds outside of towns |
| T46 | A pet's growth and care [284] | `grow_hours` = 0.05 in `pet_settings`: a step in three minutes. Watch its level and size; let it fight until it is down, **Incapacitation Recovery**; feed it, give it a pet stimpack, a vitality pack; **Trick 1** | It grows while you are logged in, not while you are away; everything heals what `docs/PETS.md` says |
| T47 | Mounts [285] | As a master creature handler tame or get a kaadu; **Train Pet As A Mount** from size 0.8 on; ride, `/gallop`, `/dismount`, attack something from the saddle; give it to somebody who is no creature handler | It has a saddle; the other can ride it, too |
| T48 | Bio-engineer [289] | As a master bio-engineer sample five creatures (**Sample DNA** or `/sampledna`), at least one with a special attack; craft a **DNA template**, experiment at a station; craft a creature's deed, choose colours; **Tame** in the deed's menu; let a second player without Creature Handler tame a clone of level 10 or less | Samples show ten figures; the aggression sample's attack is the template's first; deed and pet show the same figures; the pet has the colours and can learn both attacks |
| T49 | Tissues [289] | Craft a tissue for casual clothing, with it synthetic cloth, with that a piece of clothing at a tailor | The clothing shows the skill mods and gives them when worn |
| T50 | Milk and eggs [290] | `/maskscent`, then **Collect Milk** at a wild bantha, eopie or murra; **Search Lair** beside a lair | Four messages, then milk; eggs or nothing, once |
| T51 | A city [301] | As a politician with a city hall deed, 1000 m from towns, place it and name it; let friends declare their houses near it as their residence. Staff: `/cityinfo update`, `up`, `election` | The city by name when entering it; ten citizens make it valid (mail); ranks, taxes and structures as in `CITIES.md`; at the voting terminal one can run and vote |
| T52 | A shuttleport [301] | At rank 4 place the deed, set a travel fee, buy a ticket at its terminal | The city is on the travel map; the fee goes to the treasury |
| T53 | A vendor that is a person [302] | As a merchant **Create Vendor**, NPC; drop, initialize, **Enable Ad Barking**; somebody else comes within 8 m | Looks by chance; he turns, moves and speaks, once in 75 seconds |
| T54 | Offers and the search [302] | Somebody offers something at the vendor; its owner looks under Offers; a third one searches at a bazaar terminal, "Galaxy" | Bought into the stockroom or rejected with a mail; the terminal lists what vendors have |
| T55 | An access fee [302] | **Set Access Fee** at a public house's terminal, 15 minutes; somebody else walks in | He stands outside and is asked; paid, he comes in; out again after 15 minutes |
| T56 | The way to the Village [303] | Set `visit_least_seconds` and `visit_most_seconds` in `jedi_settings` to 60; with a character that has the badges (or `hologrind` = 1 and the five professions) type `/checkForceStatus`, then stay outdoors away from towns | "An inner glow"; the old man comes, a crystal, two attackers with a datapad, their camp, another datapad, the Village on Dathomir; its journal shows all of it. A mist keeps everybody else out |
| T57 | Learning [303] | In the Village: Paemos, "convert"; the Force-sensitive trainer Noldan | The client's window with two sides moves experience; Noldan lists what is unlocked |
| T58 | The calibrator's four games [304] | First phase, Quharek: take the components out at the array's terminal, analyze, craft, calibrate | Bars, triangles, sliders look as in the original and can be solved |
| T59 | A phase each [304] | `UPDATE village_phase SET number = number + 1, begun_at = UNIX_TIMESTAMP();` between them; one quest in each | Other people, huts and walls; what was not finished has failed |
| T60 | Mellichae [305] | With six complete branches wait for the old man again; go there with friends | Four crystals, one of them green; he dies last, "you may begin the trials" in the journal |
| T61 | The trials of a padawan [306] | After Mellichae walk to the shrine of the waypoint, `/kneel`, its menu **Meditate**; do what it says, come back to any shrine, meditate again | A window tells each of the sixteen trials; the eighth is the lightsaber; three failures or refusals end it; at the end the title, a robe, a mail |
| T62 | A trainer of one's own [307] | As a padawan `/findMyTrainer`, talk to him, learn a novice box | A waypoint; his list has what the experience and points allow; a second Jedi has another trainer |
| T63 | The Force [307] | `/forceMeditate`; Force Lightning at a creature and in a duel; Force Armor, Run, a heal; the same with a piece of armor on | The bar empties and fills, faster while meditating; effects as in the original; with armor nothing works |
| T64 | A lightsaber [308] | Craft one at a Jedi toolkit, tune a coloured and a power crystal, open the saber, put both in, equip it, use a special move | The blade has the crystal's colour; the saber's figures have the crystal's; nobody else can use it |
| T65 | Dying as a Jedi [309] | Note the Jedi experience, die, be cloned; again, but let a doctor revive you | Less by the table of `JEDI.md`; nothing less |
| T66 | Another character [309] | An account with one character, which becomes a padawan; log in again | There is room for one more; without a padawan there is none |
| T67 | A hunted Jedi [310] | A Jedi uses powers and his lightsaber in a starport, for a while (or `jedi_visibility`, see `JEDI.md`); a bounty hunter with Investigation III on another account looks at the terminal, takes him, goes to an informant for hard bounties, sends a seeker | His name on the list; the waypoint is where he is; the hunter can attack him, he the hunter once he has been; nobody else either of them, and nobody can heal them. Dead: pay, less Jedi experience, no longer on the list |
| T68 | The hunter loses [310] | The Jedi kills him with a death blow | "Mission failed"; the Jedi stays on the list |
| T69 | The trials of a knight [311] | A padawan with two complete branches of the disciplines and 230 points: a window names a planet; kneel at its shrines and meditate until it is the right one | "Would you like to start them?"; then each trial and its number at any shrine; before the eighth the choice between light and dark |
| T70 | The enclave [312] | As a knight go to the waypoint on Yavin IV; try it with a pet, and with somebody who is no knight | In through the door; pets go into the datapad; others are kept out; the rooms of higher tiers are locked |
| T71 | A vote [313] | With the experience for the next rank **Petition** at the voting terminal; others of the tier **Record Vote** a day later; **Accept Promotion** (times: `JEDI.md`, "For tests") | Mails for each; the rank with its skill, title and robe, its costs gone |
| T72 | No confidence, the arena [313] | Light: call for a vote against somebody of the next rank. Dark: when all its places are taken challenge the next rank; one of them accepts within the hour | Two thirds demote him; both are in the arena, and the winner has the place |
| T73 | Nym's theme park [314] | Lok: ask Jinkins, Kole and Nym for work, one after the other; Choster, Sergeant Moore and Cedric Foxx in the cantina know more (`NYM.md`) | The droid's chip after Faulk's three questions, the filter at the bottom of the mine, the hard drive and the casing in the laboratory; the carbine and the badge |
| T74 | The Warren: letter and widow [315] | Dantooine: find the escapee within 250 m of the door (-552 -3833); barracks, turret, control room, down, the debris, Mirla (`WARREN.md`) | The door lets one in once for each key; the turret kills until the code is spoken; the lift goes with all four locks; the badge |
| T75 | The Warren: the proof [315] | The password at the cell; two rods, two switches, the core; Teraud; the four disks to Captain Heff in Theed's palace | The way to Teraud opens when the core is shut down; the badge and 200 standing |
| T76 | The Warren with two groups [315] | One group opens, another one comes ten minutes later | What is open is open for both, everybody finds a letter, keys and disks of his own; nobody is locked in when it shuts |
| T77 | The Geonosian laboratory: the way [317] | Yavin IV: ask the miner in the outpost, go to -6449 -400; talk to everybody who isn't attacking, type the codes; the assistant's datapad to the engineer, his key at door 24; gas, cables, debris (`GEONOSIAN_LAB.md`) | Each door opens only for who has used its keypad, and stays open for him until he leaves the building; a rebreather keeps the gas away |
| T78 | The laboratory: keypads [317] | With a passkey, and as a smuggler, open a door without its code | The passkey is gone; slicing works about every other time, and a spoilt keypad has to be repaired (ten seconds) |
| T79 | The laboratory: loot [317] | Clear it with a group, down to the acklay | Power cubes from droidekas, guards and sentries, now and then cores and schematics; the acklay always has something; the miner buys relics |
| T80 | The Death Watch bunker: the doors [318] | After Jabba's park speak to Boba Fett in his throne room; Endor -4684 4334: the terminals without a key, the men who come, their keys (`DEATH_WATCH.md`) | The door opens for him and his group; who joins later stays outside |
| T81 | The foreman [318] | Down in the mines: Haldo, the cure, the battery, the pumps | A crate of alum minerals, and another one three days later |
| T82 | The overlord [318] | One speaks to the droid from the balcony of the hall, the others wait at the debris | The way is clear for ten minutes, with the switch behind it for an hour; the overlord has a stabilizer |
| T83 | The forges [318] | A master of the right craft with all four parts; for the jetpack a droid engineer and an artisan | A piece of Mandalorian armor as good as the bounty hunter's was; a jetpack that can be flown; all are put out |
| T84 | The air of the mines [318] | Without anything; with the augmented rebreather; after the technician's droid has done its work | It hurts; it doesn't |

## Confirmed

| Area | What was wrong | Confirmed by |
|---|---|---|
| Step 2 | Destroy missions (T43) | Accepted and aborted one; another's waypoint moved to the rill nest as the player came close, destroying it completed the mission and paid 3,546 credits; after the lair fixes, its creatures defended it and the combat music stopped when they died (Nov 2026) |
| Step 2 | Deliver missions (T43) | Listed at the Bestine terminal after the fixes in [28]; picked up from one NPC and delivered to the other, mission completed (Nov 2026). Refinement for later: the NPCs are any townsfolk, so the people don't match the mission's text (a birthday cake from an Imperial officer delivered to a Jabba thug) |
| Step 2 | House rename (T42) | Renamed from the terminal's Name Structure (Nov 2026). No sign outside [30] |
| Step 2 | Harvesters (T29) | A mineral and a moisture harvester placed and extracting: 0.65 units after about 20 minutes at rate 1.87 (Nov 2026). Too slow to show in the hopper [31] |
| Step 2 | Trading between players (T40) | Items and credits traded between two characters (Nov 2026) |
| Step 2 | Bank credits, tipping (T40) | Joined a bank, deposited and withdrew credits; tipping works. Items can't be banked [27] (Nov 2026) |
| Step 2 | Vehicles (T37) | A speeder from the character builder: called, mounted, driven, dismounted, stored. Calling one in a city takes a moment longer (Nov 2026) |
| Step 2 | Groups (T36) | Formed and disbanded a group, teaching works. No Make Leader on the radial; `/makeleader` works (Nov 2026) |
| Step 2 | Factory (T30) | After #36's fix: the schematic inserted and named in the message, the factory started, and a crate of 4 small glasses in the output hopper a few minutes later (Nov 2026). After the factory work: ingredients listed, taken from the input hopper (100 Osheig per large glass) and the factory stopped and mailed its owner when they ran out [36]; maintenance and power charged 50 an hour each [39]. After the earlier crash the client showed no draft schematics until it was closed completely |
| Step 2 | Image design (T38) | After #38's fixes: a new hairstyle for a 50-credit fee; the offer showed on both sides, designer committed, customer accepted, hair changed, Image Designer experience given (Nov 2026). Opening a second session at once shows the customer bald to the designer; no prompt to the customer; committing needs a tent (client rule); the commit timer reads Ready at once [38] |
| Step 2 | Other missions (T43) | Recon completed at its waypoint; an entertainer mission completed after 10 minutes of music at its spot, after the fixes in [28]; crafting missions work like deliver missions (no schematic or crafting, to build); a survey mission completed after the fixes in [28] (Nov 2026) |
| Step 2 | Guild hall (T32) | A Tatooine guild hall placed, with no guild terminal; a generic guild hall placed after [48], with a Guild Management Terminal (guilds aren't built yet) (Nov 2026) |
| Step 2 | Camps (T39) | A basic camp placed (tent, torches, campfire, chair); no camp terminal (data missing), layout and sitting look off [43] (Nov 2026) |
| Step 2 | Crafting (T27, T28) | Crafted items; experimentation offered at a crafting station (Nov 2026). Experimenting works with Engineering I and the station (two CDEF carbines), but the crafted values don't become the item's stats [41] |
| Tools | New: the Jump to Lightspeed inventory (T26) | Run on the Windows PC against the test client's folder: 50 Publish 14 archives read, the later ones left out, 125,572 files; summary in `docs/JTL.md` (Nov 2026) |
| Bazaar | Listings showed "Unknown Object Type"; listing deleted the item; a purchase crashed the zone [2i, 2j, 2k] | On the VM: a melon and a house deed listed with their types (food, building deed) and kept in `items`; the melon bought by the other character reached their inventory; an instant sale and an auction with `'` and `"` in their descriptions listed, their details shown, bid on, retrieved and cancelled (Nov 2026) |
| Chat | Rooms without names; planet channels outside the galaxy [2g] | On the VM: planets inside SWGANH - Test Center, a new room under dathomir/Chat keeps its name (Nov 2026) |
| Chat | Friends shown offline; no online notice [2f] | On the VM: "brawler ... is online at ..." when Brawler logs in, his status online (Nov 2026) |
| Zone | Crash after a player search with another player nearby [2e] | On the VM under gdb: the backtrace found it; after the fix, a search with two characters nearby works (Nov 2026) |
| Security | Player text built into SQL [3c] (more) | On the VM: friend added with the comment `he is %friends` stored as typed, ignore list, biography (Nov 2026) |
| Security | Passwords were unsalted SHA-1 [3e] | On the VM: existing accounts replaced by `$argon2id$` at their first login, a new `add-account` account stored as Argon2id, wrong passwords refused (Nov 2026) |
| Security | Player text built into SQL [3c] (part) | On the VM: a mail to yourself with subject `%TEST%` and a waypoint attached arrived intact; a bazaar listing was created (Nov 2026). The rest of T24 still to do |
| Security | Internal ports open to the network [3] | `ss -ulnp` on the VM: 44990-44992 on 0.0.0.0, internal ports on 127.0.0.1 (Nov 2026) |
| Security | Unknown usernames created accounts [3a] | On the VM: refused by default, created with `AutoCreateAccounts=1` (Nov 2026) |
| Mail | No welcome mail; empty bodies; lost attachments [22] | New character on the VM: the welcome and profession mails arrive with their full text; a mail with a waypoint attached arrives with it (Nov 2026) |
| Tutorial | Parts 3-9: refusals, the oath, the grenade [19, 21] | Raced through on the VM: weapon, documents and Quartermaster first time, the oath, the bandit killed by his own grenade (Nov 2026). Still in combat after his death [5i] |
| Tutorial | Racing ahead got parts 1-2 stuck [21] | New character raced through rooms 1-2 (chat, zoom, drum, food before the prompts) and on to the end of the tutorial, Nov 2026 |
| Regions | Cities never matched on the server [16] | Walked in and out of Bestine on the VM: `region_entered` / `region_left` logged with the client's "You have entered/left Bestine" (Nov 2026) |
| Regions | Badge areas never matched [16] | Walked to the Lars homestead on the VM: badge "Location: Lars Homestead" awarded (Nov 2026) |
| Install | Database install, collation errors on MariaDB 11.5+ | Installed on the Ubuntu 26.04 VM with MariaDB 11.8 |
| Install | No resources on a fresh install [5a] | Survey found resources after `spawn-resources` |
| Install | Stored procedures could not be reloaded | `update-procedures` installed the rotation procedure on the VM |
| Launcher | `server.sh debug -g` stopped at gdb's debuginfod prompt | Servers run under gdb in tmux |
| Galaxy | Galaxy stuck on "Loading..." (ChatServer race) | Galaxy online |
| Login | LoginServer crashed after a character was deleted | Deletes work |
| Login | Quick reconnect after killing the client refused, at login and at the galaxy [6] (T2) | Killed the client at profession selection, logged straight back in and created a character; `connection.out`: `Account 31 connected again; replacing its previous connection`; no `Login failed` |
| Login | Characters with a surname couldn't be deleted (T4) | `delete First Last` on the fixed build |
| Login | No character creation after a delete until logging in again [6] (T1) | Deleted and created twice without logging out; both loaded into Tatooine |
| Login | Characters with a surname couldn't be deleted | Typing the hidden trailing space deleted one (diagnosis); see T4 for the fixed build |
| Stability | Zone crash on reconnect [2] | Disconnect and reconnect, no crash |
| Stability | Character switching after a disconnect hung [2c] | New character transferred to Tatooine |
| Stability | Servers crashed after a long idle period [2d] | Overnight: ConnectionServer 9, Tatooine 16, tutorial 6 reconnects, all running |
| Stability | Idle client never cleaned up | `Player left` after the client timed out overnight |
| Tutorial | Skipping the tutorial crashed zones (garbled starting city) | Skipped to Tatooine |
| Tutorial | NPCs inside buildings invisible [5, 5b-2] | NPCs in every room, item room officer visible |
| Tutorial | "Out of range" talking to any NPC indoors | Conversations work |
| Tutorial | Crash at the item room drum ("open me" fly text) | Got past the item room |
| Tutorial | Debris had no Attack option, and stayed after dying [4] | Debris attackable and destroyed |
| Tutorial | Bandit never spawned [5f]; killed creatures stayed standing | Bandit fights, collapses when killed, XP awarded |
| Tutorial | Ending (Quartermaster, travel terminal) | Travelled to Tatooine from the end of the tutorial |
| Resources | Survey and sample | Resources found, samples taken at good concentrations |
| Resources | Resources never rotated [5b] | Expired resource replaced while running (`Replaced 1 expired resources`) |
| World | Tatooine NPCs | Patrol NPCs around Bestine |
| World | Killed creatures stayed on screen (T6) | The bandit's corpse disappeared after a few minutes |
| Tutorial | Looting the bandit; Loot all locked up the zone [10] (T5) | Loot shows the corpse's items and they can be taken; the zone stays responsive and near 120 MB. Still in combat afterwards: see KNOWN_ISSUES 5i (`/peace` works around it) |
| Resources | A sample continued after its resource expired (T8) | Expired by hand while sampling: gone from the survey list, sampling stopped |
| Text | Client text garbled on Linux [2a] (T9) | Chat with punctuation and numbers |
| Stability | Early disconnect in the tutorial [1] (T10) | Idle in the tutorial, still connected and loaded |
| Stability | Out-of-memory kill of the tutorial zone [10] | Reproduced with heaptrack: Loot all on the bandit's corpse; fixed, see T5 |
| Travel | Tickets to "Nym's Stronghold" never created [5k]; boarding a cross-planet shuttle did nothing [5l] | Bought a Bestine Starport to Nym's Stronghold ticket and landed on Lok |
| T90 | Paint for vehicles [330] | Call a speeder, target it, use a vehicle customization kit: frame, then again trim; examine it in the datapad; store and call it; with a second player with and without `/consent` | The window shows the palette and the speeder the colour at once; one charge gone for each; 200, then 199 calls; the colours stay after a relog |
| T91 | The corvette, from the job to the reward [332] | The zone `dungeon1` runs. A Rebel takes Crowley's job near Kor Vella (-3404 3092); look for the papers; show them; with two or more in the group to Lt. Lance in the hideout (-6506 5990) | One of the three papers is the right one; the others bring a little standing; all of the group near him are asked; they stand behind the airlock of one ship |
| T92 | Aboard [332] | As in `docs/CORVETTE.md`, "Aboard": the module, the console, the meeting room, the codes, the machines or the officer or the prisoners, a pod; die once on the way; use a cupboard; slice the computer as a smuggler | Every door opens as the page says, for all; who dies wakes up behind the airlock; with the job done the pod gives the badge, the giver the schematic, also to those who came along |
| T93 | Several groups, and the hour [331] | Two groups at once; one logs out and comes again; one stays until the end | Nobody sees or hears the others, on the radar neither; who comes back is where he was; the ship says how much time is left; then all are where they came from |
| T94 | A knight's officers [334] | A Jedi at the tenth trial boards the other side's ship | Two officers on each ship count, in the second cabin above and in the port side quarters |
| T95 | The helper droid comes [335] | A new character, once through the tutorial and once past it; then an old one learns another starting profession from a trainer | The device in the datapad, four seconds later the green droid; it greets and asks. Nothing for the old one before he has learned something |
| T96 | A profession to its end [335] | As in `docs/HELPER_DROID.md`, "The tasks", with the droid's menu now and then; travel, log out and be cloned on the way | After each task 100 credits in the bank, experience, the next task; fireworks, release and voucher for the first three, the rental with the last; the droid stays with him, without a greeting after a journey |
| T97 | The papers [336] | Use the release at a cloning terminal, the voucher at a shuttleport, call the rented bike five times and log out on it | Nothing to pay, the papers are gone; "Uses Left" counts down; after the fifth call the device is gone |
| T98 | No room [335] | Fill the inventory, finish a task | Credits and experience come, the droid says there is no room; with some made its menu gives the thing |
| T99 | Bestine's museum [340] | Ask the curator in the museum (the room left of the entrance, behind the desk) for the contest; visit the three artists he names; go back and choose | Each artist tells of his work, something else the second time; only then the curator takes a choice, and only one |
| T100 | The picture [340] | Look at the wall before his office; buy the schematic (48,000), learn it with Furniture III, make it beside a private station | The picture hangs straight on the wall between the two lamps; two uses |
| T101 | Bestine's election [343] | Join Visalis or Trenwell in the capitol, ask his secretary, bring the governor something good about him | The disk; the evidence; one vote in an election; he knows of it when spoken to again |
| T102 | Going over [343] | Join one, then ask the other one; bring him something against the first (the desk in his office) | He sends one for it, looks at it and takes one in |
| T103 | His thanks [343] | When the election is over (`election_settings` makes it short) speak to the winner | A present, once, for those who have voted for him |
| T104 | The hunt [343] | With Visalis in office: ask how his work goes, kill the Executioner at the pool below Fort Tusken in a group with a friend who hunts him too, bring the head | A head for each; the rifle, once |
| T105 | The wreck [343] | With Trenwell in office: ask for his plans, search the terminal, show the disk to the historian and to him; take it to his contact, or sell it to Iro Veectoow | The painting; or a grenade, and he doesn't speak to you any more |
| T106 | The stones [343] | Bring a smooth or a carved stone to the merchant behind the museum while Trenwell is in office | The carbine or the breastplate; he goes after half an hour and comes back |
| T107 | The caves [345] | Go into some of the caves and bunkers of `docs/SPAWNS.md`, alone in those of low level, with a group into the others | Groups of two to four, stronger further in, the strongest in the last room; they come when one is near, not through the rock; after a few minutes they are back |
| T108 | Axkva Min [346] | With a large group into the cave before the Nightsisters' stronghold, down to the crystals; take the crystals' power, then attack her | She calls her sisters; while a crystal has power it hurts those beside it and heals her |
| T109 | The journal [347] | Take a quest from Gerak Vurtimis in Bestine, kill worrts; look at the quest journal | It shows the quest, its task and "Killed: 2/10"; the credits are in the bank |
| T110 | A defector [347] | As a Rebel speak to Jom Irimore in Tyrena, meet the defector at the broken bridge, take the phrase to the hideout | The journal shows the time that is left; hirelings attack on the way; too late is too late |
| T111 | The Syren [347] | Ask in the cantina of your side (Bestine, Tyrena, Theed) for the missing pilot, both parts | Kaila is in Narmle's gambling hall only after dark; three waves of the Black Sun where she sends you |
| T112 | The droid's master [347] | Help C-3TC in Moenia, then his master, as a pilot | After the camp a transport to destroy in Corellia's space; then the droid forgets |
| T113 | The Krayt's skull [348] | Work for Borvo's guard in Moenia, then CorSec's captain, Borvo, Huff's guard and Huff | Each only talks when it is his turn and he sees what he wants; at the end the skull |
| T114 | The bug bomb [348] | Ask Goru in Narmle for a weapon; fetch the bugs in Wayfar and the bile from the Sarlacc, with and without the suit | Without it one is sick for half a minute; the bomb a minute after he has both |
| T115 | A race [349] | Ride one of the tracks of `docs/RACES.md`, speak to the droid | Waypoint after waypoint; the time; the badge for the record of the day |
| T116 | Gambling [350] | "Join Station" at a Lugjack and at a Jubilee Wheel in a hotel; bet with the buttons and with `/bet 100 red` | The reels stop one by one; the wheel tells when it begins and where it stops; winnings are in the bank |
| T117 | Jobs in the towns [351] | Speak to a businessman, a noble, a criminal or a scientist in any town | A job, each time another; waypoint outside the town; back to him for a thing |
| T118 | Orders for crafters [352] | The contractor in a hall of the Commerce Guild, as a crafter; drop what he wants onto the crate | The crate counts; he pays credits and experience when it is full |
| T119 | The Twi'lek with the disk [353] | Be in the open on Tatooine for an hour or two | She calls for help; take the disk; stormtroopers |
| T120 | Disks and treasure maps [355] | Decode an encoded disk; assemble three or four fragments and drop the message on a recruiter; follow a treasure map | Each step tells what it does; guards at the treasure; the drum opens when they are dead |
| T121 | Recyclers [356] | Learn a looted schematic, make the machine, set it, drop a resource onto it | As much of the recycled resource; anything else is refused with a reason |
| T122 | Life Day [357] | Between 15 December and 7 January ask the Wookiee in red in Anchorhead, go where he sends you, listen to all four | The Elder has a gift; next time he remembers you |
| Stability | Overnight run with a player (T11) | Character logged in on Lok overnight with tutorial, Tatooine and Lok zones under gdb: all seven servers running in the morning, the player still in Lok's saves, no crash, zone memory flat at its fresh size (tutorial 106 MB, Tatooine 274 MB, Lok 239 MB) |
| Windows | Native build | Windows 11, Visual Studio 2022 (MSVC 14.44): `build_server.ps1 -Test` built everything with vcpkg, 134/134 tests pass |
| Windows | Servers on Windows | All servers started with `server.ps1` against the database on the Linux VM; logged in and played in Bestine on Tatooine (after fixing the grid crash, KNOWN_ISSUES #11) |
| Linux | No regression from the Windows changes | `windows-dev-env` built and played on the Ubuntu VM |
| Stability | Idle memory | 22 hours with no client: every server at its fresh size (tutorial 116 MB, Tatooine 274 MB, ConnectionServer 137 MB), heaptrack peaks only startup allocations |
| Creatures | Creatures never fought back, roamed or aggroed [5f] | Womp rats near Bestine attack on sight, fight back and change stance under Unarmed Lunge (Nov 2026) |
| Death | A cloned player stayed a corpse [24] | Killed and cloned in Bestine: standing, full HAM (Nov 2026) |
| Combat | No wounds or battle fatigue | The character sheet shows wounds and battle fatigue after fights (Nov 2026) |
| Combat | Brawler moves did nothing | Intimidate, Warcry and Taunt roll and report; Berserk and Center of Being start and wear off (`Brawler move`, `Self buff` in the log, Nov 2026) |
| Combat | Every wound bled, and Health Shot and Torso Shot did nothing special [96] | Health Shot bleeds every 20 s and Torso Shot burns every 10 s, for a part of the hit, on players and creatures, and neither kills; water puts the fire out; First Aid stops bleeding (`Bleeding ...` and `Fire ...` in the log, Dec 2026) |
| Death | Cloning cost nothing but the insurance [97] | Killed by a creature, without free deaths: clothes, armour and tools lose 5%, insured ones 1%, a window lists them; in a duel nothing. 100 wounds of each pool also when the ten minutes run out; at the stored facility the wounds stay as they were (`is cloned, killed by` in the log) |
| Healing | Entertainers never healed; medic skill mods ignored [25] | A dancer in a Bestine cantina healed a watcher's mind wounds and battle fatigue; `/tendwound` healed health and action wounds (Nov 2026) |
| Healing | Medics' skill counted for nothing, wounds were treated anywhere [108] | A stimpack heals more with each injury treatment box; `/healWound` works in Theed's hospital and in a camp, not in the street, and takes the worst wound first; an incapacitated friend is up at once (`Healing: ...` in the log) |
| Healing | Crafted medicine was all the same [110] | Two stimpacks B out of poor and good resources, with a liquid suspension: the examine window shows different Heal Health Damage already while crafting, and they heal that much; experimenting on ease of use lowers the skill a C asks for |
| Healing | Ranged and area stimpacks and `/healMind` did nothing [111] | A combat medic heals a friend 20 m away, a group with one area stimpack, and a friend's mind; never his own mind |
| Healing | A fire could only be put out in water, and logging out cured bleeding and fire [112] | A doctor with a fire blanket: `/extinguishFire` on a burning friend and on himself; who logs out burning still burns when he comes back; who is knocked out bleeding still bleeds when he gets up (`Fire ...`, `Bleeding ...` in the log) |
| Scouts | `/maskscent`, `/conceal`, `/areatrack` and `/rescue` did nothing [172] | Masked, a scout walks past aggressive animals or one notices him (`doesn't notice`, `notices` in the log); a ranger conceals himself and a friend near a camp of people; the area track window lists what is around; `/rescue` on a friend turns his attackers |
| Scouts | Traps couldn't be thrown [173] | Used on an animal: the client's effect, the text over its head, a use less, trapping experience (`Trap ...` in the log); in a net it stays where it is |
| Scouts | Camps healed nobody and never ended [174] | Hurt and wounded in a camp: faster than outside, 10 wounds of each kind less after five minutes; taken down after more than a minute it brings experience (`Camp ... abandoned` in the log) |
| Scouts | Foraging found nothing, harvesting gave too much experience [175] | `/forage` finds something four times, then nothing within 20 m; two scouts of a group harvest the same corpse; a novice sees less of a creature than a ranger |

## Known open issues (not tested)

Tracked in `docs/KNOWN_ISSUES.md`; not expected to pass yet:
positions inside buildings
mirrored [5c], low sampling yield at low concentration [5d], tutorial
prompts lagging behind [5e], no debris explosion [5g], unhandled opcodes
[7], startup data warnings [8], garbage "MessageFactory Heap" log lines
[9]. Killer creatures, pack assist and creature stats wait on the creature
tables (`docs/COMBAT.md`).

## Recording results

Tell me the T number and what happened. For a failure, the end of the
relevant log helps most:

```bash
tail -n 60 ~/mmoserver/build/linux-debug/bin/logs/<server>.out
```
