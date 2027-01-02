# Sources for game content

Content (creatures, places, quests, the tutorial) is recreated from the
client's own files and from material published at the time. The leaked SOE
server source is never a source (`docs/SCRIPTING.md`, "Content sources").

## The client's files

Datatables and string files extracted from a pre-CU client (with an IFF/TRE
tool such as Sytner's IFF Editor) are the first source: they are what the
original game used. `tools/client/` reads them:

| Tool | What |
|---|---|
| `datatable.py <file.iff>` | prints a datatable as CSV |
| `stf.py <file.stf>` | prints a string file as `name<TAB>text` lines |
| `city_regions_sql.py <planet> <clientregion/planet.iff>` | writes a migration with the client's city areas (as `003_tatooine_city_areas.sql`) |
| `skills_compare.py <skill/skills.iff> [--sql]` | compares the client's skill table (Publish 14) with the database's skills; `--sql` writes the fix (as `008_skills_from_client.sql`) |
| `../reference/specials_vs_client.py <cmd_d.txt>` | compares the special moves table (An Empire Divided) with the client's command descriptions (`string/en/cmd_d.stf` through `stf.py`); the contradictions became migration 013 |
| `commands_compare.py <command/command_table.iff> [--sql]` | compares the client's command table (Publish 14) with `command_table`: default times, combat queue use; `--sql` writes the fix (as `009_commands_from_client.sql`) |
| `faction_ranks_sql.py <datatables/faction/rank.iff>` | writes the faction ranks table, each rank's promotion cost (as `099_faction_ranks.sql`); a server tunes the costs in the table |
| `loot_templates.py <object/tangible/loot folder>` | lists the client's loot templates with their name and description string ids, for `../reference/loot_sql.py` (as `110_loot.sql`) |
| `../reference/loot_levels_sql.py <npcs.tsv>` | works out the garrisons' levels for the loot (a part of `195_loot_levels.sql`) from the server's own NPCs and the levels on the swganh wiki |
| `../reference/loot_groups_sql.py <npcs.tsv> <items.tsv>` | writes what each group drops (`196_loot_groups.sql`) from `loot_groups.csv` |
| `attachment_fits.py <folder with object/tangible> <items.tsv>` | writes what each attachment goes onto (a part of `199_attachments.sql`), from the client's templates |
| `crafting_colors_sql.py <folder with customization, object/tangible, palette> <schematics.tsv> <items.tsv>` | writes which parts of a crafted thing can be coloured, with palette and default (as in `202_armor_colors.sql`), from the client's templates and `customization/` |
| `creature_names_sql.py <creature_names.stf> <keys.tsv>` | writes the names of creatures whose key isn't their name (as `204_creature_names.sql`), for `/areatrack` |
| `loot_check.py <client folder> <drops.tsv>` | looks whether everything that can drop has a name and a model in the client |
| `ships_sql.py` | writes the chassis, what fits into them, the parts, the bolts and the commands of ships (as `280_*.sql`), from the client's `datatables/space` and `datatables/command` |
| `../reference/space_talks_sql.py` | writes what stations and the pilots' first trainers say and when (as `282_*.sql`): the lines are the client's, the order is reconstructed |
| `../reference/space_pirates_sql.py` | writes the NPCs' ships and where they fly (as `283_space_pirates.sql`), which parts are seen on them (`285_*.sql`) and what they are worth (`288_*.sql`): names, models and asteroid fields are the client's, every number is our own choice |
| `../reference/pilot_missions_sql.py` | writes the missions of the pilots' first trainers: their ships, places, waves and rewards, and what the trainers say (as `310_*.sql` to `312_*.sql`), from the client's `string/en/spacequest` and `conversation`; places, times and numbers are reconstructed |
| `../reference/pilot_second_sql.py` | writes the same for the second trainers (as `320_*.sql` to `322_*.sql`) |
| `../reference/ship_chassis_sql.py` | writes the ships that chassis dealers build (as `290_ship_chassis.sql`): certificates are the client's, how they fly is the SWG wiki's |
| `../reference/ship_rooms_sql.py` | writes the ships with rooms, their cells and what stands in them (as `300_ship_rooms.sql`): cells and models are the client's, the YT-1300's places are measured, the others' reconstructed |
| `aboard_commands_sql.py <extracted folder>` | writes what nobody can do aboard a ship and at its controls (as `301_aboard_ships.sql`), from the client's `datatables/command/command_table.iff` |
| `ship_ordnance_sql.py` | writes the kinds of missiles, which pack goes into which launcher and the ships whose wings open (as `297_ship_ordnance.sql`), from the client's `datatables/space`; how well a kind does against shields and armour is our own choice |
| `hyperspace_sql.py` | writes the points of the galaxy map (as `295_hyperspace.sql`), from the client's `datatables/space/hyperspace` |
| `ship_parts_sql.py` | writes the names and certificates of ships' parts (as `286_ship_parts.sql`), from the client's `object/tangible/ship` |
| `../reference/garrisons_sql.py` | writes the city garrisons (as `107_garrisons.sql`): the base data's Crackdown NPCs as guard posts, with the 2004 guide's stats (pp. 186-193) and the reconstructed Rebel ones |
| `tre.py list <client folder> [pattern]`, `tre.py extract <client folder> <pattern> <out folder>` | reads the client's `.tre` archives directly (the archive loaded last wins, by the `.cfg` search order); `--archives <list>` reads only the archives in a list file (in its order) or a client `.cfg` (by its searchTree priorities), e.g. `publish14_archives.txt`, the 50 archives of the Publish 14 client with Jump to Lightspeed; `extract` writes the matching files to a folder outside the repository, for the other tools |
| `../reference/village_sql.py`, `village_talks.py`, `village_schematics_sql.py` | write migrations 367 and 368, the Village of Aurilia (`docs/VILLAGE.md`): people, things, conversations by the client's keys, quests with their journal rows, drafts. `village_sql.py --names` writes `data/script/jedi/names.cs` |
| `../reference/trials_sql.py`, `trial_talks.py`, `force_sql.py`, `sabers_sql.py` | write migrations 369 (the padawan trials), 370 (the powers of the Force) and 371 (lightsabers, `docs/JEDI.md`), which names their players' guides; `--names` writes `trial_names.cs` and `crystal_names.cs` |
| `../reference/nym_sql.py`, `nym_talks.py`, `nym_places.csv`; `warren_sql.py`, `warren_talks.py`, `warren_places.csv`; `rooms_sql.py` | write migrations 377 (Nym's theme park, `docs/NYM.md`), 378 (the Warren, `docs/WARREN.md`) and 380 (the Geonosian laboratory, `docs/GEONOSIAN_LAB.md`: `laboratory_sql.py`, `laboratory_talks.py`, `laboratory_places.csv`) and 381 (the Death Watch bunker, `docs/DEATH_WATCH.md`: `bunker_sql.py`, `bunker_talks.py`, `bunker_places.csv`, `black_sun_places.csv`); the last one, which others can use, puts creatures into the rooms of caves and bunkers. Lines, things, rooms and furniture are the client's; who stands where is reconstructed |
| `../reference/corvette_sql.py`, `corvette_talks.py`, `corvette_places.csv` | write migration 393 (the Corellian Corvette, `docs/CORVETTE.md`, which names its guides and wiki pages); `--names` writes `data/script/quests/corvette/names.cs` |
| `../reference/helper_droid_sql.py` | writes migration 396 (the newcomer's helper droid, `docs/HELPER_DROID.md`): tasks, rewards, gifts, numbers; `--names` writes `data/script/quests/helper/names.cs` |
| `../reference/caves_sql.py`, `cave_places.csv`; `nightsister_cave_sql.py`, `nightsister_cave_places.csv` | write migrations 401 (the people of 37 caves and bunkers, `docs/SPAWNS.md`) and 402 (the Nightsisters' rancor cave, `docs/NIGHTSISTER_CAVE.md`); `nightsister_cave_sql.py --names` writes `data/script/quests/nightsisters/names.cs` |
| `../reference/journal_sql.py`, `journal_talks.py` | write migration 403 (the quests of the client's journal, `docs/JOURNAL_QUESTS.md`); `--names` writes `data/script/quests/journal/names.cs` |
| `../reference/long_quests_sql.py` | writes migration 404 (Borvo, Huff Darklighter and the Zicx bug bomb, `docs/LONG_QUESTS.md`); `--names` writes `data/script/quests/zicx/names.cs` |
| `../reference/races_sql.py` | writes migration 405 (the swoop races, `docs/RACES.md`) |
| `../reference/gambling_sql.py` | writes migration 406 (the gambling machines, `docs/GAMBLING.md`) from `gambling_places.csv`, which has them from the client's worlds |
| `../reference/street_jobs_sql.py` | writes migration 407 (jobs from people in the towns, `docs/STREET_JOBS.md`) |
| `../reference/contracts_sql.py` | writes migration 408 (orders for crafters, `docs/CONTRACTS.md`) |
| `../reference/disks_sql.py` | writes migration 412 (encoded disks, fragments, treasure maps, `docs/DISKS.md`) and the names its scripts use |
| `../reference/life_day_sql.py` | writes migration 414 (Life Day, `docs/LIFE_DAY.md`) and the names its script uses |
| `../reference/recyclers_sql.py` | writes migration 413 (the recyclers and the recycled resources, `docs/RECYCLERS.md`) |
| `../reference/chance_sql.py` | writes migration 409 (the Twi'lek with the disk, `docs/CHANCE.md`) and the names its script uses |
| `../reference/knights_sql.py`, `councils_sql.py` | write migrations 375 (whom the trials of a knight are about, with the wiki's figures) and 376 (the councils; `--functions` their SQL functions, `--names` `council_names.cs`) |
| `jtl_inventory.py <client folder> [--archives <list>]` | lists the Jump to Lightspeed content in the client as Markdown: space zones, ship and component templates, schematics, datatables with row counts and columns, strings (for `docs/JTL.md`) |

The extracted files themselves are not committed: keep them with your
client. Generated data says which client file it came from.

## The guides

Printed strategy guides are the main reference for numbers and places. They
are copyrighted: **never commit the PDFs or copy their text or tables**. Use
the facts (a creature's level, where a quest giver stands) in our own form,
in the data and scripts, with a citation so others can check them.

| Guide | Era | Use it for | Don't use it for |
|---|---|---|---|
| Prima's Official Strategy Guide: *An Empire Divided* (2003, launch) | pre-CU, as the game shipped | combat rules, professions and skills, weapons, armour, creatures, the tutorial | later changes (publishes, the CU) |
| Prima Official Game Guide (2004, the original) | pre-CU, the era this server recreates | creatures, mechanics, skills, planets | post-2004 content |
| The Total Experience (Prima) | post-CU, includes Jump to Lightspeed | places, quests, theme parks, space | mechanics and numbers (changed by the CU and NGE) |

Sections of the 2004 guide (guide page numbers):

| Pages | Section |
|---|---|
| 40-48 | Combat |
| 118-159 | Planets and cities |
| 170-208 | Creatures |

In the PDF of the 2004 guide, the PDF page is the guide page + 1. In the PDF of
*An Empire Divided* (498 pages), the PDF page is the guide page + 3.

Sections of *An Empire Divided* (guide page numbers): New Player
Introduction 5-16, Combat 65-86, Professions 105-320 (Brawler 123,
Marksman 140), Planets 321-376 (Tatooine 324), PvP 377-386, Weapons table
388, Armor table 394, Creature tables 396-483.

## Players' guides

- Lunariel's "Guide to Resource Shifts" (written for SWGCraft over the
  pre-CU publishes; read as kept on the SWG Legends wiki,
  `swglegends.com/wiki/index.php?title=Guide_to_Resource_Shifts`): the
  resource pools, lifetimes, planets and highest concentrations
  (`docs/SPAWNS.md`, "Resources"). It gives numbers for several publishes;
  the ones used are Patch 13.1's.
- SWGCraft's harvester guides ("Harvesters and Fusion Generators - A Step by
  Step", "Guide: Using Harvesters") and the official forums' "Architect, House,
  Furniture, Harvester FAQ", Rev. 1.52: the highest base extraction rates
  (KNOWN_ISSUES #31). Read only in a web search's excerpts.

- Players' tests of the special moves' damage and delay multipliers, October 2003
  to March 2005: threads and guides of the official forums, kept in the Jedi
  Archives (`www.swglostera.com/jedi-archives/`), and "Rem's SWG Weapon Damage
  Calculator" (Rem Koolhaas, `killyourpc.org/swg/`, on web.archive.org). The main
  ones: "Rifleman FAQ v1.93" (Waste93, 7 July 2004), "Test results: Damage & time
  factors on Swordsman specials" (raider7734, 22 April 2004), "Pikeman special
  attack damage and delay modifiers - 6/26/04" (annelid0, 26 June 2004),
  "Carbineer Specials Info" (TAfirehawk, 23 September 2004), "All non master BH
  specials, Damage mods/Delay mods, as well as descriptions." (Taewyn, 19 November
  2003), "Jedi Revamp FAQ v5.3" (SonGouki, 24 July 2004) and "Teräs Käsi Artist
  FAQ 1.2" (Forgie, 27 November 2003). All of them, with their addresses:
  `mmoserverdb/reference/players_2004/README.md`. They go before *An Empire
  Divided* for these two numbers, which patches changed after the launch.
- From the same archives, for armour (migration 150, `docs/COMBAT.md`): "The Complete
  Guide to Armor and Armorcrafting" (JaatoWaals, 6 April 2004), "Death Watch for
  Dummies v. 2.2" (Rhoubhe, 2004), "Mandalorian Armor, facts or fiction" (SonGouki,
  18 May 2004) and Allakhazam's "Imperial Perk List" (MichaelF77, 2003).
- For slicing the Smuggler FAQ of the official forums (v1.47, 2 July 2004), players' tests and logs on
  the swganh wiki, and others: the list is in `docs/SLICING.md`, "Sources".
- For scouts and rangers: posts of the official forums, 2003 to 2005, quoted on the swganh wiki (the pages "Mask Scent 1 (Source)", "Throw
  Trap 9 (Source)", "Camping 4 (Source)" and so on), among them a ranger FAQ and players' measurements of harvesting; players' pictures there of
  the area track windows, of camps and of crafted traps. The SWG Wiki's pages about them ("Traps (pre-NGE)", "Mask Scent (Ability)"...) are of August and
  September 2005, after the Combat Upgrade: only looked at. Each number's source stands beside it in `scout_settings`, `trap_types` and `camp_types`.
- For the theme parks: a quest database of the time with players' dated comments, 2003 to January 2005 (`docs/FACTION_PARKS.md`). For who may wear faction armor
  (`docs/FACTIONS.md`): players' comments of November 2003 to June 2004 and the rules as quoted in March 2005, read only in a web search's excerpts.
- For Nym's theme park and the Warren, all in the Jedi Archives: "Nym Missions guide" (16 December 2003), "GUIDE: Get Your Own Nyms Slugger" (7 January 2004), "Nym's Themepark Guide
  Simplified" (2 September 2004), "Warren walk through" (posted 14 August 2004, with the answers below it), a badge guide (28 October 2004).
- For loot: sightings of credits and things, on the swganh wiki and in players' posts and lists of 2003 to 2005, most of them
  kept in the Jedi Archives (`docs/LOOT.md` names them).
- For bio-engineers (`docs/BIO_ENGINEER.md`): the official forums' bio-engineer guide of February and March 2005 (what each of the five samples counts for, what a point of experimentation
  brings, least levels), players' guides of January 2004 to February 2005 (health and damage by hardiness and power), and averages and single figures from a players' creature database of
  November 2003 to April 2005: about 720 creatures' levels, health, damage and resistances, about 150 kinds' DNA. The database itself isn't in the repository.

## The swganh wiki

wiki.swganh.org, the SWGANH developers' wiki, compiled from the live game,
the guides and players' screenshots, is an approved source: patch notes,
places, and the NPC example pages (with their HAM, damage, armour). Cite
the page and its revision (`oldid`). Its stat pages rarely say which
publish they describe; say so where it matters.

## Transcribed reference data

`mmoserverdb/reference/` holds the guides' tables in our own columns, one
row per entry with its printed page, for migrations to take values from:
`prima_ed/` (An Empire Divided: weapons, armour, specials, a few
creatures) and `prima_2004/` (the 2004 guide's creature, droid and NPC
tables, read from the PDF by `tools/reference/prima2004_tables.py`), and
`swganh_wiki/` (the wiki's Tusken pages), and `players_2004/` (players' tests of
the special moves, for `tools/reference/specials_2004_sql.py`, migration 144). Each
folder's README says what was transcribed and how it was checked.

## Citing

Cite the guide and the printed page next to the data it supports, e.g. in a
CSV column or a comment:

```
-- Prima 2004, p. 171
```

When two sources disagree, prefer the 2004 guide for anything pre-CU, and
say in the citation which one was used.
