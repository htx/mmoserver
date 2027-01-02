# Pre-CU feature audit

What the server has against what the game had at Publish 14, the last
pre-CU publish (Nov 2026). It updates the coverage table in
`docs/CODE_REVIEW_2026.md`, section 5, from a read of the code and the
database scripts and from what `docs/TEST_PLAN.md` confirms with a client.

**Tested** means confirmed with the client on a test server. **Code**
means the code or data is there but no one has played it on this server.
**Partial** means some of it works and the gaps are listed. **Stub** means
the handlers exist and do little. **Missing** means nothing is there.

## Summary

The core loops (log in, travel, survey, craft, entertain, fight creatures,
heal, trade) are in place. The gaps are in three areas:

1. **The world is empty.** Creature spawns cover the area around Bestine (4
   lairs, 92 static spawns). Every other planet has NPCs from the client's
   buildout but no wildlife, and there are no dungeons, theme parks or
   points of interest.
2. **Systems that were never built.** Factions and the Galactic Civil War,
   pets, and Jedi (guilds, player cities and vendors: done, Dec 2026).
3. **Professions with commands but no effects.** None any more (Dec 2026).

## By system

### Accounts, galaxy and characters

| System | State | Notes |
|---|---|---|
| Login, galaxy list, character creation and deletion | Tested | Argon2id passwords, account limits (#3, #3a, #3e, #6) |
| Tutorial and skipping it | Tested | Parts 3-9 raced through (#21) |
| The newcomer's helper droid, its profession quests and gifts | Tested by scripted players | `docs/HELPER_DROID.md`, Jan 2027 (#335) |
| Character switching, reconnects, link-dead | Tested | #2, #2c |
| Character limits per account | Partial | Changed by hand in SQL (ROADMAP phase 2) |
| Admin and CSR commands | Code | `OCAdminHandlers.cpp`; not inventoried yet |

### World

| System | State | Notes |
|---|---|---|
| Planets and buildout (buildings, terminals, NPCs) | Tested on Tatooine, the tutorial and Lok | 4,701 persistent NPCs in the database |
| Travel: shuttles, starports, tickets, other planets | Tested | #5k, #5l |
| Regions: cities, badge areas, no-build zones | Tested | #16 |
| Badges | Partial | Location badges tested; others (exploration, kills, accumulation) not checked |
| Weather | Code | `Weather.cpp` |
| Creature spawns and lairs | Partial | Around Bestine only; levels, HAM and resources from the Prima tables (migration 011) |
| Creature AI: roam, aggro, assist, leash | Tested | Behaviour in C++; to move to `ai/` scripts (phase 3) |
| Dungeons (the Warren; Corellian corvette, Death Watch bunker, Geonosian lab) | Yes | The Warren (`docs/WARREN.md`), the Geonosian laboratory (`docs/GEONOSIAN_LAB.md`) and the Death Watch bunker (`docs/DEATH_WATCH.md`), Dec 2026; the Corellian Corvette, one for each group (`docs/CORVETTE.md`), Jan 2027 |
| Quests of the client's journal (Secrets of the Syren, Enough!!, the defectors and the rest of spring 2005) | Tested by scripted players | `docs/JOURNAL_QUESTS.md` (Jan 2027) |
| The Krayt dragon's skull, the Zicx bug bomb; swoop races | Tested by scripted players | `docs/LONG_QUESTS.md`, `docs/RACES.md` (Jan 2027) |
| Gambling (Lugjack, Jubilee Wheel) | Tested by scripted players | `docs/GAMBLING.md` (Jan 2027) |
| Life Day 2004 | Tested by scripted players | `docs/LIFE_DAY.md` (Jan 2027) |
| Encoded disks, message fragments, treasure maps; recyclers | Tested by scripted players | `docs/DISKS.md`, `docs/RECYCLERS.md` (Jan 2027) |
| Jobs from people in the towns; crafting quests of Publish 9.2 | Tested by scripted players | `docs/STREET_JOBS.md`, `docs/CONTRACTS.md` (Jan 2027) |
| Theme parks (Jabba's palace, Imperial and Rebel, Nym) and quest chains | Tested by scripted players | `docs/JABBA.md`, `docs/FACTION_PARKS.md`, `docs/NYM.md`, `docs/GIVERS.md`, `docs/HERO_OF_TATOOINE.md` (Dec 2026) |
| Points of interest and NPC camps | Partial | Camps and battle sites (`docs/SPAWNS.md`, Dec 2026); the caves, bunkers and temples of all planets (Jan 2027). Open: outposts without rooms |
| Static NPC conversations | Partial | Tutorial conversations work; trainers and others not checked |

### Combat and death

| System | State | Notes |
|---|---|---|
| HAM, to-hit, damage, weapons, postures, states | Tested | Rules in `data/script/combat/rules.cs`; `docs/COMBAT.md` |
| Specials, including area and cone attacks | Tested | Migrations 010, 012, 013; the damage and times of 2004 (144) not in play yet |
| Wounds, battle fatigue, bleeding | Tested | |
| Players' worn armour in combat | Code | Migration 150; `docs/COMBAT.md`, "Worn armour" |
| Encumbrance | Code | KNOWN_ISSUES #124; `docs/COMBAT.md`, "Worn armour" |
| Dizzy, knockdown, stun, blind, intimidate | Partial | Brawler moves tested; the rest of the states not reviewed |
| Poison and disease (damage over time) | Partial | Creatures poison and infect, doctors cure and protect (#112, #113), looted weapons (#165) and combat medics (#293) cause them |
| Duels | Code | |
| Incapacitation, death, cloning | Tested | #24 |
| Insurance and item decay | Partial | On death: `docs/COMBAT.md`, "Death and cloning" (#97). Not by use, and no repairs |
| Loot from creatures and NPCs | Partial | Credits and things by strength and by group, better pieces, skill mods, attachments and stims (`LOOT.md`, #160, #163, #164, #166 to #168), schematics (`SCHEMATICS.md`, #214); no creature components or crystals yet (#169) |

### Factions and PvP

| System | State | Notes |
|---|---|---|
| Faction points and standing | Partial | Stored per character (`character_faction`); points earned only in code paths not checked |
| Joining a faction, rank, recruiters | Missing | |
| Overt and covert, TEF, faction PvP | Missing | `CombatManager.cpp`: "both need to be overt (TODO)" |
| Faction bases, battlefields, GCW planet control | Missing | |

### Professions

The skill tree matches the client's Publish 14 table (migration 008); what
the boxes give is below.

| Profession | State | Notes |
|---|---|---|
| Marksman, brawler, and the weapon elites (pistoleer, rifleman, carbineer, fencer, swordsman, pikeman, TKA) | Partial | Specials and moves tested; elite reviews and cones still to do |
| Medic, doctor, combat medic | Tested | `MEDICINE.md`, #108 to #113, #292, #293 |
| Entertainer, dancer, musician | Tested | Including healing mind and battle fatigue |
| Image designer | Code | `ImageDesignManager.cpp` (937 lines) |
| Artisan and the crafting professions | Code | Crafting, experimentation and schematics are the largest system |
| Scout | Code | Hiding, traps, camps, harvesting, foraging, creature knowledge (`SCOUT.md`, KNOWN_ISSUES #172 to #176) |
| Ranger | Partial | Camouflage, area track, rescue, traps, camps (`SCOUT.md`); no sense for stalkers, no faction goods in field bases (#176) |
| Creature handler | Tested | #284, `PETS.md`; open: pets in the group |
| Bio-engineer | Tested | #289, `BIO_ENGINEER.md` |
| Bounty hunter | Tested | Bounties on NPCs with informants and droids, all moves (`BOUNTY_HUNTER.md`, #297, #298); no bounties on players yet |
| Smuggler | Tested | Spice (`SPICE.md`), slicing (`SLICING.md`), Dirty Fighting, Underworld and the searches (`SMUGGLER.md`, #296); Fast Talker does nothing |
| Commando | Tested | Grenades, heavy weapons, flamethrower, acid rifle (`COMBAT.md`, "Grenades and heavy weapons", #295); no mines |
| Squad leader | Tested | `SQUAD_LEADER.md`, #294 |
| Politician | Tested | `CITIES.md`, #301 |
| Merchant | Tested | `MERCHANT.md`, #102, #105, #106, #302 |
| Architect, armoursmith, weaponsmith, droid engineer, tailor, chef | Code | Through crafting; the droid engineer's droids: `DROIDS.md` |
| Force-sensitive skills, the way to the Jedi | Tested | The Village of Aurilia with its four phases, all 16 branches, the exit (`VILLAGE.md`, #303 to #305); with scripted players and shortened times |
| Jedi: padawan trials, skills, Force powers, lightsabers, second character | Tested | `JEDI.md`, #306 to #309; with scripted players, in parts with the original client |
| Jedi: visibility, bounties on them, trials of a knight, enclaves, ranks | Tested | `JEDI.md`, #310 to #313; with scripted players, the enclave's terminal with the original client |

### Economy

| System | State | Notes |
|---|---|---|
| Resources: spawning, rotation, surveying, sampling | Tested | #5a, #5b |
| Harvesters, power, maintenance | Code | Stored functions (`sf_Harvest*`) |
| Factories and crates | Code | Stored functions (`sf_Factory*`) |
| Crafting, experimentation, schematics | Code | Armor can be coloured (#171) |
| Bank, credits, trading between players | Code | Trade window used during tests |
| Bazaar | Partial | Selling, buying, fetching, taking back, auctions, searching and the mails tested with scripted players (`BAZAAR.md`; #86, #89, #90, #170) |
| Player vendors | Tested | Terminals, droids and people, selling, offers, upkeep, map and search, with scripted players; hiring, the vendor window and making an offer in the unmodified client, too (`MERCHANT.md`; KNOWN_ISSUES #102, #103, #105, #106, #302) |
| Mission terminals: destroy, deliver, survey, crafting, entertainer, recon | Code | `MissionManager.cpp`; bounties: `BountyManager.cpp`; hunting and escort missions missing |

### Housing and communities

| System | State | Notes |
|---|---|---|
| Placing houses, permissions, entry and ban lists, transferring | Code | `StructureManager.cpp` |
| Furniture and decorating | Code | |
| Guild halls (placing) | Tested | #48, #282 |
| Guilds (membership, tags, guild chat, wars, elections) | Tested | #282, `GUILDS.md` |
| Player cities (ranks, mayors, taxes, civic buildings) | Tested | With scripted players and shortened times; founding, both terminals and the shuttleport in the unmodified client, too (`CITIES.md`, #301) |
| Groups: invites, leader, group XP, loot rules | Code | `GroupManager.cpp` |
| Mail, chat rooms, friends and ignore lists | Tested | #2f, #2g, #22 |

### Getting around

| System | State | Notes |
|---|---|---|
| Swoops and speeders | Partial | `VehicleController.cpp` calls, stores, mounts; vehicle crafting and damage not checked |
| Creature mounts | Tested | #285, `PETS.md` |
| Droids: calling, commands, power, modules, repair | Tested | With scripted players (`DROIDS.md`, #238) |
| Pets of the creature handler | Tested | #284, `PETS.md` |

## Jump to Lightspeed

The expansion (October 2003) is part of the pre-CU era: the Publish 14
client players have includes its space zones, ships and skills, and the
database already has the pilot and shipwright skill boxes and the space
zones in `planet`. **Since Dec 2026 the first of it is in the server**
(`docs/SPACE.md`): points 1, 2, 4 and 5 below as far as the first ships need them.

What it would take, roughly in order:

1. **Ship objects and their messages.** The ship object type, its
   baselines and the ship movement messages (ships move by a different
   message from players). This is the main unknown: it has to come from
   the client and from public documentation, not the leaked source.
2. **Space zones.** A ZoneServer running a space scene: no terrain
   heightmap, 3D movement, a much larger scene, and the transition from a
   starport or ship terminal into space and back.
3. **Ships and components.** Chassis, components (reactor, engine,
   shields, armour, capacitor, weapons, booster, droid interface), the
   ship's datapad control device, loadouts and mass. Data comes from the
   client's ship datatables.
4. **Space combat.** Hits to components and armour, shields, capacitor
   energy, missiles and countermeasures, droid commands.
5. **Space NPCs.** Ship AI, squadrons, spawn areas, space stations.
6. **Pilot professions and space missions.** Three pilot factions,
   their trainers, the duty and destroy missions, tier quests.
7. **Shipwright.** Ship and component crafting, reverse engineering.
8. **Multi-crew ships** (the YT-1300 and others): interiors, turrets.

That is about the size of everything on the ground the project has done
so far.

### Is now the time?

Not for the expansion itself: it sits on systems the ground game does not
have yet (factions for the pilot professions, pets for droids, a fuller
crafting test), and the ground world is still mostly empty. Each step above
needs the earlier steps working with a client before the next is worth
building.

Groundwork that does not wait on the ground game, and that helps it as
well:

- **Client data inventory.** `tools/client/jtl_inventory.py` lists the
  JTL datatables and templates (ship chassis, components, space zones,
  pilot quests) in a client's archives, so the size of the content is
  known; its report goes in `docs/JTL.md`.
- **Message research.** Document the ship object and its movement messages
  from the client, in `docs/`, with sources.
- **Space zone smoke test.** Start a ZoneServer on a space scene and see
  what breaks: heightmaps, the spatial grid's size, zone selection.

## Suggested order for the ground game

From this audit, after the bazaar pass:

1. **Fill the world**: creature spawns and lairs for every planet from the
   Prima tables and the client's spawn data, which also exercises the AI
   and combat already built.
2. **Factions and the GCW**: joining, rank, overt and covert, TEF,
   faction kills. Needed by the PvP, the pilot professions and the theme
   parks.
3. **Finish the combat professions**: the states, poison and
   disease, the elites; the stub professions (squad leader, commando,
   bounty hunter with bounty missions, smuggler) are done.
4. **Pets**: done but for hired soldiers and pets in groups (`PETS.md`, `BIO_ENGINEER.md`, `DROIDS.md`).
5. **Communities**: guilds, player cities and vendors are done.
6. **Content**: quests, theme parks, points of interest, dungeons (phase
   4, on the script API from phase 3).
7. **Jedi**, last, as it was in the game.

Alongside: a client test pass of what is marked Code above (crafting,
harvesters, factories, housing, missions, groups), which may find working
systems or bugs before new work starts.
