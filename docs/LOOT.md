# Loot

What the dead carry: credits, and things from pools. Since Dec 2026 by how strong they were and who they were (KNOWN_ISSUES #160 to #163);
before that everybody had 10 to 34 credits, animals too, and the same chances.

No source has the original's tables. What is known are single sightings, so most numbers are *reconstructed* from them, or *our own choice*.
Every table but the pools has a column `source` that says which.

## Who has loot

- **Only what players have killed:** they must have done at least half of the damage (ours, `players_share`), bleeding and fire included. At the
  battle sites NPCs bring each other down for as long as somebody is near; those have nothing, and nobody may loot or harvest them.
- **Whose it is:** the player's or the group's with the most damage (`NPCObject::allowedToLoot`). If the group has broken up when somebody
  comes to loot, the corpse is its best fighter's (ours).
- **From up to 16 m,** for taking all, opening the corpse and taking one thing (the client's command table).
- **For three to five minutes.** Emptied, the corpse goes after half a minute; with something left on it, because an inventory was full, it stays its time.

## The level it goes by

The printed level. Some templates have attributes of their own instead:

| Attribute | Who | What |
|---|---|---|
| `creature_loot_level` | the 67 garrison Imperials and Rebels | for the things: where our other humanoids have as much HAM or damage, whichever is lower: stormtrooper 48, dark trooper 60, recruit 17 |
| `creature_credits_level` | the same | for the credits: the level the original's had, by their pages on the swganh wiki: stormtrooper 25, scout trooper 23, dark trooper 35, noncom 14 |
| `creature_loot_level` 0 | the Imperial patrol's probots | carries nothing at all |

The guide prints the garrisons as level 1, but they have 1,900 to 14,000 HAM. `tools/reference/loot_levels_sql.py` works out both numbers.

## Credits

The mean is the level times 5 up to level 30, times 10 from level 80 on, and rises evenly between the two. A body has between 0.4 and 1.7
times the mean, a little more often below it than above, so that the mean stays one (reconstructed).

| Level | Mean | Least to most | Seen |
|---|---|---|---|
| 5 | 25 | 10-43 | 22 and 41 |
| 17 | 85 | 34-145 | 53 |
| stormtrooper (25) | 125 | 50-213 | 100-140 from a commander, again and again |
| 60 | 480 | 192-816 | 841 |
| 81 | 810 | 324-1,377 | 900 |
| 100 | 1,000 | 400-1,700 | about 1,000 each from 76-107 |
| 278 | 2,780 | 1,112-4,726 | 500 to 3,800 |

Seen: chat logs on the swganh wiki and players' posts of 2003 to 2005. Our destroy missions pay about 100 a level, so loot stays "a distant second
place" (a developer, April 2004). Who has any stands in `loot_credits`: humanoids, and the tutorial's pirate. Animals have none ("creatures
shouldn't carry guns, ammunition, and money", "In Concept: Loot Revamp" on the game's site, January 2005).

**In a group** each member within 200 m of the looter gets the same (`sharing_range`: ours, as for a mission's pay), the looter also what is left over. If there are fewer credits
than people, he keeps them.

## Things

Every humanoid has one roll by its loot level (`loot_bands`), and one more thing with it in one of ten cases:

| Loot level | 1-9 | 10-19 | 20-39 | 40-69 | 70-119 | 120 and up |
|---|---|---|---|---|---|---|
| Anything | 20% | 22% | 25% | 30% | 35% | 45% |
| of that junk | 45% | 42% | 35% | 26% | 18% | 10% |
| parts for loot kits | 25% | 25% | 25% | 20% | 18% | 10% |
| weapons | 12% | 14% | 18% | 24% | 28% | 35% |
| clothes, jewelry | 14% | 14% | 14% | 16% | 18% | 20% |
| armor | 4% | 5% | 8% | 14% | 18% | 25% |

20%: a player counted 1 in 5 to 6 kills in March 2005. The rest is ours, after the developers' word that strong ones should have more useful things and less
junk (chat of 16 November 2004).

Then `loot_rules` rolls, each rule for itself: the group's own things and the locked containers (5% of the humanoids, `docs/SLICING.md`). At
most ten things from one corpse (patch notes, 2003).

### Whose own things

Who dropped what is sourced, unless it says otherwise. **How often is our own choice** everywhere: nobody wrote it down.

| Group | Own things | Chance |
|---|---|---|
| Nightsisters | ordinary clothes (theirs had skill mods; ours are plain until those work) | 4% |
| | Nightsister lance, vibro lance, long vibro axe | 4% |
| Singing Mountain clan | the same clothes | 4% |
| | vibro lance, long vibro axe | 3% |
| Tusken Raiders | Tusken rifle, gaderiffi | 6% |
| | robes, helmets, gloves, boots, bandoliers, belt | 5% |
| Jawas | beads, ion rifle | 15% |
| CorSec | their CDEF carbine and pistol, scout blaster, gloves, boots | 20% |
| rogue CorSec | the same, and badges | 20% |
| Imperials | scout blaster, DH17 carbine | 5% |
| Rebels | laser carbine; DH17 carbine (ours, they carry it) | 5% |
| Aa'kuans | ring, belt, shirt, robe | 4% |
| followers of Lord Nyax | their two swords | 3% |
| Nym's men | DH17 and E11 carbine, DH17 and DL44 pistol, metal staff, vibro lance (which carbines, pistols and polearms: ours) | 5% |
| marauders | the long vibro axe they hold (ours) | 5% |
| Janta, Kunga, Mokk | stone and Janta knife, wood, combat and Janta staff | 6% |
| Donkuwah, Pubam | Donkuwah and stone knife | 6% |
| Gungans, the outcast too | broken lance, signet earring | 15% |
| the two Force groups; Dantari raiders | artifact, holocron splinters, medallion | 15%; 5% |
| krayt dragons | bones and skulls, up to four | 60% |
| | a weapon and a piece of armor like everybody's | 2.5% each |
| rancors (not those of the Nightsisters and the clan) | vibroknuckler, sword, carbine or pistol; a piece of armor | 1.5%; 0.5% |
| voritor lizards, thunes, bols | skulls | 10% |

A rule for people asks for `humanoid` too: the Nightsisters, the Singing Mountain clan and the Tuskens have an animal in their group, which carries no lances.

Nobody has the clothes of the Nightsisters and of the clan, or stormtrooper, marauder and Mandalorian armor: the client has them, but no source of the time says
that they dropped. A server can add them (below).

### Whose own junk

When the general roll gives junk, it comes from the group's own list in 7 of 10 cases, 3 of 10 if the list has fewer than three things in it, or it would be
the same thing again and again (both ours). There is not more of anything: it takes the place of the general junk.

| Group | Its junk |
|---|---|
| Meatlumps | broken viewscreens (grey, tan), corrupt datadisk, dud firework, copper battery |
| Swoopers | canvas, paint cartridge and disperser, grey viewscreen, viewscreen reader and printer, picture printer; posters Bio-Engineer, Cargo Port, Party |
| Desert Demons | viewscreen printer, tan viewscreen; Bio-Engineer, Valley View |
| Dune Stalkers | paint cartridge, viewscreen reader; Bio-Engineer |
| Jabba's | grey viewscreen, magnetic burner and reader, picture printer; Party, Spitting Rawl, Valley View, RIS, Cargo Port, Bio-Engineer |
| Valarians | grey viewscreen, canvas, viewscreen reader and printer, picture printer; Bio-Engineer, Freedom, Party, Skyscraper, Cargo Port, Valley View |
| Hutt expeditionary force | Defensive Stance, Freedom, Party, Spitting Rawl, Valley View, RIS, Bio-Engineer |
| Hidden Daggers | spinner blade, recovery software, magnetic burner, wiring; Freedom, Party |
| Skaak Tippers | recovery software, magnetic burner and reader, paint cartridge, viewscreen reader and printer |
| Beldonna's League | datapad housing, backlight, connectors, corrupt datadisk; VICTORY, No Division, Wanted: Trandoshan |
| Aa'kuans | datapad housing, backlight, battery, connectors, wiring |
| Neo-Cobral | datadisk repair kit, datapad backlight, tan viewscreen |
| Flail | datadisk repair kit, magnetic burner |
| Binayre | red, blue and plain wiring, heating element, grey viewscreen, picture printer |
| Chunkers | pulverizer, processor attachments, red wiring, dud firework |
| Sleemos | canvas, paint cartridge and disperser, grey viewscreen, viewscreen and picture printer |
| Kobola | firework casing, flash powder, fireworks packager |
| Mummers | tan viewscreen, corrupt datadisk, picture printer; Party, Valley View |
| Canyon Corsairs | agitator motor, small power motor, wiring, datapad battery, dud firework |
| Blood Razors, mercenaries | small power motor |
| Lost Aqualish | wiring |
| Jawas; Tuskens; Weequays | grey viewscreen; feed tube; viewscreen reader |
| Dim-U | palm frond; Spitting Rawl, RIS |
| thugs (that the list means our group of that name: reconstructed) | corrupt datadisk, magnetic burner and reader, recovery software |
| soldiers of the Imperial garrisons | broken datapad; No Division |

Everybody else has the general junk.

The clothes in `finery`, for everybody and for the locked containers, are what a tailor makes and simple jewelry. What the swganh wiki's "Wearables List (Game Mechanics)" knows as a reward, a
perk or from a single place isn't among them: ace pilots' jackets, pilot trainers' bandoliers, the collectors' edition's goggles, the Imperial Command Hat and others (`NOT_LOOTED` in
`tools/reference/loot_groups_sql.py`).

What a corpse carries is only a copy: taking it makes the real thing, with the standard values of its kind.

### Weapons that had no values

The printed guides don't have them, so they had no damage, and a weapon without damage doesn't drop.

| Weapon | Damage | Seconds | From |
|---|---|---|---|
| Nightsister Lance | 7-133 | 6.2 | two players' posts (4 December 2003, 24 May 2004) and pictures on the swganh wiki |
| Nyax Sword | 25-70 | 4.5 | two pictures on the wiki, alike |
| Curved Nyax Sword | 17-78 | 4.0 | a picture on the wiki |
| Janta Knife | 18-40 | 4.0 | the same |
| Janta Staff | 31-79 | 3.9 | the same, perhaps of a better one than most |
| Corsec Scout Blaster | 35-80 | 3.1 | the scout blaster's (reconstructed) |

Range modifiers, costs and wounds are from the same places. All but the staff need a certificate; the pictures show that, not which one. They have that of the weapon they
are most like: Lance, Sword, Curved Sword, Dagger, Scout Blaster; the Donkuwah knife the dagger's too (reconstructed). The poison and disease that they had in the original wait for damage over
time from weapons.

## Where it comes from

| What | From |
|---|---|
| Junk by group | "Patch 12 Loot Table", a list by three players, early 2005 (Jedi Archives); the wiki's pages of the things add single sightings. Where the list names one of a gang, all of them have it (reconstructed) |
| Own things | "Loot List" of a guild, February 2004; "Nightsister Hunting", January 2005; "Emote's Ultimate Loot Guide", March 2005; the swganh wiki, whose pages name who was seen with what |
| The posters and which viewscreen is which | the client: its names (`frn_n`) and pictures |
| 20% for the weakest | one player's count, March 2005 |
| The direction for the strong | the developers' chat of 16 November 2004 |
| Credits | above |
| All other chances and shares | our own choice |

## Changing it

All of it is read at the zone's start.

| Table | What |
|---|---|
| `loot_settings` | `credits_factor` and `items_factor` for everything at once, the numbers of the credits' rule, `players_share`, `sharing_range` |
| `loot_bands` | the table above |
| `loot_credits` | who has credits, and how many times the usual. `npc_match` is `humanoid` or a LIKE pattern on the name key, `social_group` empty or a `creature_social_group`. The last row that fits counts |
| `loot_rules` | own drops: the same two columns, `level_from` and `level_to` (loot levels), pool, chance, chance of each one more, most |
| `loot_group_pools` | whose own list stands in for a general pool: the same two columns, `instead_of`, `pool`, `share` in percent. The last row that fits counts; a row with share 0 takes a list away |
| `loot_pool_items` | what is in a pool, and how often each. A weapon without damage in the data is left out, with a line in the log |

A pool is nothing but a name: to let Nightsisters drop their own dress, add a row to `nightsister_arms`, or a pool and a rule of your own:

    INSERT INTO loot_pool_items (pool, item_type_id, item_family, weight) VALUES ('my_dresses', 561, 7, 1);
    INSERT INTO loot_rules (pool, npc_match, social_group, chance_first, chance_more, max_items, source)
      VALUES ('my_dresses', 'humanoid', 'Nightsister', 0.01, 0, 1, 'ours');

- `item_family` is that of the type's row in `item_family_attribute_defaults` (7 clothes and armor, 9 odds and ends, 10 weapons, 5 furniture). If it doesn't fit, or the
  type doesn't exist, the row is left out and the log says so.
- The client must have a name and a model for it: `tools/client/loot_check.py` looks. Twenty of the clothes that dropped before had none of the first.
- No dealer takes it without a row in `junk_items`.
- The locked containers fill themselves from `finery` too, and from pools of their own (`slicing_crate_pools`), so changing `finery` changes them.

**`loot_odds`** shows what comes out, without a zone. It stands with the servers and reads `config/general.cfg` as they do:

    ./loot_odds                              one humanoid for each band
    ./loot_odds crackdown_stormtrooper       a template by its name key, or a LIKE pattern
    ./loot_odds '%rancor%'                   several
    ./loot_odds --Kills 50000 --Check=1 '%'  all templates, compared with what the tables say; ends with 1 if one is off

**`mmoserverdb/tests/loot_rates_test.py`** compares a database with the numbers of this page, typed into the test: that no row is left out, the six bands, fourteen well-known enemies, no
rewards among the clothes. It also runs the check of all templates above. GitHub runs it on a database with all migrations (`.github/workflows/build.yml`). Whoever changes a rate in a migration changes
it there too; `loot_odds` alone can't find a wrong chance, as it compares the dice with the same tables.

The zone writes a line for each corpse: `Loot: nightsister_ranger 4222... (Nightsister), level 75: 724 credits, arms 2301`.

## For the next steps

- The rules without a database are in `Common/LootRules.h` with their unit test, reading the tables in `ZoneServer/LootLoader.h`. The dice are its own
  (`LootDice`): `rand()` has only 32,768 numbers on Windows, too few for something that comes once in 10,000.
- `tools/reference/loot_groups.csv` has the groups' rows, `loot_groups_sql.py` writes migration 196 from it and stops if a group has more or fewer templates than expected.
- The Nightsisters' and the clan's clothes have a rule of their own (`finery`), so that they can get their skill mods there.
- `NonPersistentItemFactory` has the kinds of all pools in memory; a thing is in the corpse at once.
- Locked containers fill themselves by `LootManager::pick`, from `finery` and pools of their own (`slicing_crate_pools`): these keep their names, as do the five of `loot_bands`.
