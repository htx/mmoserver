# Loot

What the dead carry: credits, and things from pools. Since Dec 2026 by how strong they were and who they were (KNOWN_ISSUES #160 to #168);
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

Then comes the roll for an attachment ("Attachments" below), and `loot_rules`, each rule for itself: the group's own things, disks and maps (`docs/DISKS.md`) and the locked containers
(5% of the humanoids, `docs/SLICING.md`). At most ten things from one corpse (patch notes, 2003).

### Whose own things

Who dropped what is sourced, unless it says otherwise. **How often is our own choice** everywhere: nobody wrote it down.

| Group | Own things | Chance |
|---|---|---|
| Nightsisters | ordinary clothes with a skill mod (below) | 4% |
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

Schematics to learn, and the parts that tailors need for some of them, drop too: who has which is in `docs/SCHEMATICS.md` (migration 243).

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

What a corpse carries is only a copy: taking it makes the real thing, with the same values. In the zone nobody else can take it any more in that moment, and in the database one function
(`sf_LootedItemCreate`) makes the thing with all of its values and its name, or nothing.

### How good a thing is

Since Dec 2026 (KNOWN_ISSUES #164) looted weapons and pieces of armor differ. "The chance and extent of randomized stats is based on the creature's level" (patch notes, 13 August 2003);
how much is *our own choice*, after some twenty pictures of exceptional and legendary weapons and armor on the swganh wiki ("Exceptional Items Reference Lists").

| Loot level | 1-9 | 10-19 | 20-39 | 40-69 | 70-119 | 120 and up | krayts, rancors |
|---|---|---|---|---|---|---|---|
| Better, of 100 weapons and pieces of armor | 5 | 8 | 12 | 20 | 30 | 40 | as their level |
| Exceptional | - | - | 1 of 2,000 | 1 of 500 | 1 of 250 | 1 of 400 | 1 of 50 |
| Legendary | - | - | - | 1 of 5,000 | 1 of 2,500 | 1 of 4,000 | 1 of 500 |

That makes 0.7 to 1 exceptional thing in 1,000 **kills** and a tenth as many legendary ones from level 70 on, and from krayt dragons ("exceptional 1 in 1,000, legendary 1 in 10,000": a player's list of March 2005).
Everything else is ordinary. Clothes and jewelry have nothing but their condition and skill mods (below): those that would be better and get none are ordinary.

| | Ordinary | Better | Exceptional | Legendary |
|---|---|---|---|---|
| **Weapons,** of the standard of their kind: damage per second | 54-100% | 100-139% | 112-200% | 200-400% |
| damage, least and most by the same factor | 70-100% | 100-125% | 70-200% | 90-360% |
| seconds between two attacks | 100-130% | 90-100% | 50-125% | 45-90% |
| **Armor:** effectiveness | 70-100% of the standard | 100-160% of it | 30-45% | 45-60% |
| encumbrance, from the lightest (0) to the heaviest (100) crafted piece of its kind | 50-100 | 0-50 | 0-25 | 0-15 |
| **Condition,** also of clothes | 30-95% | 30-95% | 30-95% | 80-100% |
| **Skill mods,** also of clothes and jewelry | none | 1 of 4 has one | 1 to 3 | 2 or 3 |
| Name | that of its kind | yellow | yellow, "(Exceptional)" | yellow, "(Legendary)" |
| Damage over time | only what its kind has | the same | 2 of 5 weapons | 2 of 5 weapons |

- **Never over the cap:** exceptional weapons do at most 2 times the standard's damage per second, legendary ones 4 times. The original's had up to 12 and 26 times; ours shouldn't make craftsmen
  pointless. The best crafted one does about 1.4 times, 1.9 with a master smuggler's best slice. Slices come on top here too: at most 2.7 and 5.4.
- **How it is rolled:** for the two rare ones first the power, the lower of two rolls: three of four are in the lower half ("more likely just slightly better then normal", a player's guide). Then the seconds, apart from it; the
  damage follows from both. So one may do less damage in half of the time, as in the pictures (0.7 times the damage in a third of the time), another more and be slower. A slower one gets no more damage for it than its power: skill brings every
  weapon near one second, and then only the damage counts.
- **Never under a second.** Damage in whole points, rounded down, the seconds up to two decimals.
- **Standard:** the values of its kind (`item_family_attribute_defaults`). What it hasn't got, or has as "-", isn't touched. Range, costs, wounds and armor piercing stay as they are.
- **Armor:** a special protection is as much above the effectiveness as the standard's (padded armor 25 and 15), no protection is over 60% (`armor_most`), what it is vulnerable to stays. Crafted padded armor reaches 30 and
  40% here. Ready-made armor has no encumbrance in our data; looted pieces have one, or they would be better than crafted for that alone.
- **A weapon's whole condition** is 750 (pictures), armor's and clothes' 100 (wiki, Clothing and Wearables).
- **Junk dealers** pay by the kind of a thing, so "Sell All" passes over whatever is better than ordinary. Alone it can be sold; the list shows its name.
- The internal attribute `loot_quality` says what it is; no client is told of it. A name can be imitated by a craftsman, this can't.
- **Locked containers** hold things with the standard values: they are made by slicing.

### Damage over time on weapons

KNOWN_ISSUES #165. Some weapons also poison, infect or burn whom they hit, a limited number of times ("Exceptional quality weapons will no longer drop with unlimited DOT charges", patch notes, 25 January 2005). It
stands under "Damage Over Time" in the examine window.

- **Who has it:** 2 of 5 exceptional and legendary weapons (as many as in the pictures), and some kinds by themselves, whatever their quality. A weapon that has one of its own may get a second of another kind (wiki).
- **Each hit** of somebody certified for the weapon tries it on the target and takes a use, whether it takes hold or not ("Each successful hit on a target consumes one dot usage from the weapon": wiki, Poison). Also a hit that was dodged,
  as with bleeding. An attack on several does so for each. Without the certificate nothing happens and no use is lost ("Weapon DoT effects now only work if you are certified to use the weapon", 11 February 2004). None is lost on lairs,
  turrets, and droids that can't be poisoned: our own choice.
- **From there on** it is like any other (docs/MEDICINE.md): resisting, cures, death; it counts for loot rights and experience. The source is the weapon's damage type, so two weapons of one type don't add up, whoever has them.
- **With no use left** its lines disappear from the weapon.

| | Exceptional | Legendary |
|---|---|---|
| **Poison** (60%), a tick every 10 s | 40-120, in all 350-700 | 120-240, in all 500-1,000 |
| **Fire** (20%), every 10 s | 25-70, in all 200-400 | 70-140, in all 300-600 |
| **Disease** (20%), every 40 s | 15-50, in all 150-300 | 40-100, in all 250-500 |
| Pool | health or action; 1 of 20 mind, with half of the strength and half in all | the same |
| Seconds | what fits, at most 603 (disease 1,200) | what fits, at most 1,627 |
| Potency | 27-253% | 100-447% |
| Uses | 1,000-5,000 | 3,000-8,000 |

| Kinds with their own | | Seen |
|---|---|---|
| Nightsister Lance | disease, health, 40 for 240 s, 70%, 6,000-8,000 uses | 40 for 1,200 s, 70%, 6,250-7,995 (three pictures) |
| Nyax Sword, Curved Nyax Sword, Donkuwah Knife | poison, health, 60 for 50 s, 60-75%, 2,000-8,000 uses | 110 (Nyax), 60-75%, 2,000-9,999 (players' posts); the knife's isn't known |
| Janta Knife, Janta Staff | poison, mind, 30 for 50 s, otherwise the same | mind, 110 (a player's guide) |

**Why not the original's numbers.** The pictures have 360 to 857 a tick on exceptional weapons and 1,474 on a legendary one, for 196 to 1,627 s, on characters with several thousand points in a pool and doctors' help. Here a player has
about 1,000 and gets back a hundredth of his Constitution, Stamina or Willpower each second: 5 points with 500, so 50 between two ticks of a poison. A tick leaves a point and kills nobody, but whoever has one point left falls at the next
scratch. So what counts is what one infliction does **in all**, if nobody helps:

- **Exceptional poison:** at most 700, as much as the strongest poison of a creature here (110 six times, 660). 120 a tick then lasts 50 s; less the 250 points that he gets back meanwhile, he loses 350. 40 a tick for 170 s only
  keeps him from recovering.
- **Legendary poison:** at most 1,000. 240 a tick last 40 s; less 200, he loses 760 of his 1,000 and still stands.
- **As long as he is hit** it begins anew, so in a fight the strength of a tick counts: 120 every 10 s are 12 points a second, on top of what the weapon does.
- **Fire** about half of it: it wounds by 2% as well and leaves 7.5% of each tick as battle fatigue. In the pictures it has half of a poison's strength too.
- **Disease** less than half: each point is a wound as well, which doesn't go away by itself. At most 300 or 500 of 1,000, more with battle fatigue.
- **Mind** half of everything: nobody but a combat medic can heal it.

The seconds are rolled from the pictures' range and then cut to what fits in "in all", in whole ticks, at least one. With `total` at 1,000,000 they are the original's.

**The uses** are counted in the zone. The database learns of them every ten seconds, when the weapon is put away, when its owner logs out or travels, and when the zone shuts down by itself (`q` on its console, a CSR); it takes them off what it has (`sf_WeaponLastingUsed`), so nothing that
comes in another order gives any back. If the zone dies or is killed, which `server.sh stop` does too, the uses of up to ten seconds are back.

### Skill mods

KNOWN_ISSUES #166. A thing with "Skill Mods" in its examine window adds to its owner's skill while he wears or holds it.

- **Everything worn and held together gives at most 25 of each** ("maximum stat mod you can get from a set of clothing (or armor) is +25": "The Ultimate Guide to Clothing/Armor Attachments",
  22 August 2004, swganh wiki, below "the guide"). That weapons count into the same 25 is our own choice. First the sum, then the limit. What he eats comes on top (docs/FOOD.md).
- **At once,** with putting on, taking off, trading away, an attachment put in, and after a login. Dead and cloned he keeps it with the thing.
- **At 0 condition it still works** (the guide). A weapon he has no certificate for gives its mods as well: our own choice.
- **Without the skill** it counts where anybody can do something: defences, accuracy, terrain negotiation. Where a command or a schematic is needed it does nothing alone.
- **Within the limits of the combat rules,** as if it were learned (docs/COMBAT.md, "What clothes add").
- **The client** is told with the message it gets for food, creature baseline 4: learned and added are two numbers for each mod.

**How high** goes by the loot level of whoever had the thing. The first mod has from half to the whole of the usual highest, the others from 1 up to the first. One thing in 20 has a
highest that is half as much again, never over 25. Between two levels it rises evenly (reconstructed from some thirty sightings; the shares are our own choice).

| Loot level | up to 5 | 10 | 20 | 30 | 40 | 50 | 75 | 85 | 107 | 131 | from 180 |
|---|---|---|---|---|---|---|---|---|---|---|---|
| Usual highest | 2 | 3 | 5 | 7 | 8 | 10 | 11 | 12 | 15 | 18 | 25 |
| 1 of 20 up to | 3 | 4 | 7 | 10 | 12 | 15 | 16 | 18 | 22 | 25 | 25 |

The strongest humanoid here has level 95: 13, seldom 20. Only krayt dragons have more, on a weapon or a piece of armor.

**Which mods:** each as often as the others, but only those that do something on this server. All are in the guide's list of mods.

| Skill mods (`skills_skillmods` names) | What they do | Where |
|---|---|---|
| `weapon_`, `armor_`, `clothing_`, `food_`, `medicine_`, `combat_medicine_`, `droid_`, `structure_`, `general_`, `instrument_assembly` | fewer critical failures, better results; sockets. Counts up to 125 | `CraftingSession` |
| `weapon_`, `armor_`, `food_`, `medicine_`, `combat_medicine_`, `droid_`, `structure_`, `general_experimentation` | a point for each 10, better results. Up to 125 | `CraftingSession` |
| `surveying` | how far a tool reaches, how much a sample brings | `SurveyTool`, `ArtisanManager` |
| `healing_injury_treatment`, `healing_wound_treatment` | percent more health, action, wounds; first aid; cures | `MedicManager`, `data/script/medicine/rules.cs` |
| `healing_injury_speed`, `healing_wound_speed`, `healing_range_speed` | shorter waits between two treatments | the same |
| `healing_range`, `combat_medic_effectiveness` | how far medicine is thrown, how much it does | the same |
| `foraging`, `medical_foraging` | finding something | `ScoutManager`, `MedicManager` |
| `slope_move`; `group_slope_move` | walking uphill; a leader's for his whole group | `PlayerObject::updateMovementProperties`, `GroupManager` |
| `healing_dance_`, `healing_music_wound`; `_shock`; `_mind` | what the audience is healed of; how strong a buff gets, up to 125 | `EntertainerManager` |
| `melee_defense`, `ranged_defense`; `dodge`, `block`, `counterattack` | misses; half or no damage. Up to 125 | `data/script/combat/rules.cs` |
| `dizzy_`, `blind_`, `stun_`, `knockdown_`, `intimidate_`, `posture_change_up_`, `posture_change_down_defense` | states that don't take hold. Up to 95 | the same |
| `resistance_poison`, `_disease`; `_fire`, `_bleeding` | the same for these | `LastingManager`; combat rules for bleeding and fire of combat moves |
| `unarmed_`, `onehandmelee_`, `twohandmelee_`, `polearm_`, `pistol_`, `carbine_`, `rifle_accuracy`; `thrown_accuracy` | hits | combat rules |
| the same seven with `_speed` | seconds between two attacks, never under one | the same |
| `pistol_`, `carbine_`, `rifle_hit_while_moving`; `pistol_accuracy_while_standing` | hits, running or standing | the same |
| `aim`, `pistol_aim`, `carbine_aim`, `rifle_aim` | hits after Aim, up to three times over | the same |
| `unarmed_damage`; `take_cover`; `berserk`, `warcry`, `intimidate` | what their names say | the same |

**Left out,** though the original had them: `clothing_experimentation` (no schematic for clothes has anything to experiment on), repair, camouflage, rescue, steady aim, volley fire, alertness, creature taming, bounty
hunters' droids, heavy weapons and one-hand, two-hand and polearm damage (nothing here asks for them, or not under that name); medicine use and combat medicine use, because with 25 of it somebody without
the skill could use medicine.

**Things that always have one** (swganh wiki, their pages; "Loot List", February 2004): CorSec's carbine and boots carbine speed 3; their pistol, scout blaster and gloves pistol speed 3; the Aa'kuans'
ring ranged defense 5 (two could be worn; here one ring takes both hands' places), belt disease resistance 10, shirt bleeding resistance 10, robe poison resistance 10. Better ones get others besides, never the same. Those that people had already got them too. The Mabari armor, a reward of Jabba's jobs, has two on each piece: ranged defense 3 and stun defense 5 ([JABBA.md](JABBA.md)).

**The clothes of Nightsisters and the Singing Mountain clan** always have at least one.

### Attachments

KNOWN_ISSUES #167. An Armor Attachment or a Clothing Attachment has one to three skill mods and puts one of them on a crafted piece with a free socket.

| Loot level | 1-9 | 10-19 | 20-39 | 40-69 | 70-119 | 120 and up |
|---|---|---|---|---|---|---|
| Humanoids that have one, besides everything else | 0.1% | 0.2% | 0.4% | 1% | 2% | 4% |

1 of 1,000 from the weakest is a player's guide of 2004, 1 of 25 from the strongest a player on the swganh wiki; between them reconstructed. Armor's and clothes' are alike in number. Marauders and the two
Force groups have twice as many ("attachments" is what players' lists name first with them; how many: our own choice). One mod in 70 of 100 cases, two in 22, three in 8 (one to three: the guide; how often: our own choice).

**Putting one on:** drag it onto the piece, also onto one that is worn. Both have to be with him, in the inventory, a bag or worn; not in a trade window, a house, on the bazaar or in a factory crate.

- **One socket is filled and one mod stays:** the highest that the piece hasn't got at that value or more; of equal ones the first in the list. The others are lost.
- **The same mod on one piece doesn't add up,** the higher one stays. So who wants the lower one of a +23/+20 attachment puts the +23 on first with another.
- **At most six** different mods on a piece. A seventh is refused, a higher value for one of the six isn't.
- **Refused, with nothing lost:** what it doesn't fit on, a piece without a free socket, and what would be no better ("The item would not improve the object you're trying to use it on"). There the original
  took the attachment and the socket all the same.
- **For good:** nothing gets it out again.

| Attachment | Fits on (the client's templates: `socketDestinations`) |
|---|---|
| Armor | every part of armor, with belts and bandoliers of a suit; no shield generators |
| Clothing | bandoliers, belts, bodysuits, capes, cloaks, robes, dresses, shirts, jackets, vests, pants, boots, shoes, gloves, hats, eyewear, Wookiees' clothes |
| neither | **skirts, jewelry, backpacks**, weapons |

**Sockets** are only on crafted clothes and armor, up to four ("Maximum number of sockets on an item is 4": the guide). What was looted, bought or crafted before Dec 2026 has none. They are rolled when it is assembled: four tries, each with

    (assembly skill - 60) / 40 x 55%, at most 75%

| Skill for the assembly | 60 | 70 (Tailoring III) | 80 | 90 (Tailoring IV) | 100 (master) | 125 (and 25 from clothes) |
|---|---|---|---|---|---|---|
| Sockets on average | 0 | 0.55 | 1.1 | 1.65 | 2.2 | 3 |
| None at all | all | 55% | 28% | 12% | 4% | 0.4% |
| All four | - | 0.04% | 0.6% | 3% | 9% | 32% |

Reconstructed: none before Tailoring III, a master two on average and four about once in ten (swganh wiki; a tailors' forum). The skill is that of the schematic: `clothing_assembly`, for armor `armor_assembly` (our own choice), for an artisan's clothes
his `general_assembly`. Pyollian Cake doesn't count (our own choice). **What a factory makes has as many as the one it was made after** (our own choice, no source says it).

### Stims

KNOWN_ISSUES #168. Small injections: +10 to one skill mod for 5 minutes, five uses (docs/FOOD.md, "Stims"). They came with Publish 11.3, 29 November 2004.

**3% of the humanoids** have one, whatever their level and besides everything else: our own choice. Half of a drink bar for each use keeps anybody from living on them. Some groups have only
certain ones, accuracy and speed alike ("Pistol Enhancer" in the "Patch 12 Loot Table", early 2005):

| Group | Its stims |
|---|---|
| Meatlumps, swoopers, Jabba's | pistol, carbine, two-hand |
| Beldonna's League | pistol, rifle |
| Mummers | pistol |
| Hidden Daggers | carbine |
| thugs (that the list means our group of that name: reconstructed) | rifle |
| Flail, Binayre | polearm |
| Dim-U | unarmed |
| everybody else (reconstructed) | any of the seventeen |

Single players also saw them on Skaak Tippers, Desert Demons, Valarians, Kobola, Maulers, Canyon Corsairs, Neo-Cobral, Tuskens, Alkhara's bandits, plasma thieves and the Hutt expeditionary force
(swganh wiki), which have any of them here. Thrown weapons' were looted too, nobody wrote from whom.

The general junk dealers pay 35 for one, however many uses are left: our own choice.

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
are most like: Lance, Sword, Curved Sword, Dagger, Scout Blaster; the Donkuwah knife the dagger's too (reconstructed). Their poison and disease: above.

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
| `loot_settings` | `mods_most` (25), `mods_lucky_share`, `mods_lucky_times`, `piece_mods_most` (6), `attachment_two_share`, `attachment_three_share`; `sockets_most` (4; 0: none at all), `sockets_skill`, `sockets_chance`, `sockets_chance_most`; `credits_factor` and `items_factor` for everything at once, the numbers of the credits' rule, `players_share`, `sharing_range`; `armor_most`, `weapon_condition`, `armor_condition`, `lasting_mind_share`, `lasting_mind_strength` |
| `loot_bands` | the tables above: what drops, in percent how much of it is better, exceptional and legendary, and how many have an `attachment` besides |
| `loot_rules`, pool `stims` | how often humanoids have a stim: `chance_first` 0.03; 0: never |
| `loot_attachments` | who has attachments, and how many times as often: the columns of `loot_credits`. A row with factor 0 takes them away |
| `loot_mods` | which skill mods there are, and how often each. `weight` 0: none any more; what has it already keeps it. For a new one the client needs a name (`stat_n`), and `attributes` a row `cat_skill_mod_bonus.@stat_n:<name>` |
| `loot_mod_values` | the usual highest value by level |
| `attachment_fits` | what each attachment goes onto; crafted pieces of these types get sockets (`tools/client/attachment_fits.py` writes it) |
| `loot_credits` | who has credits, and how many times the usual. `npc_match` is `humanoid` or a LIKE pattern on the name key, `social_group` empty or a `creature_social_group`. The last row that fits counts |
| `loot_rules` | own drops: the same two columns, `level_from` and `level_to` (loot levels), pool, chance, chance of each one more, most; `exceptional` and `legendary` in percent, empty for those of the level; `mods`: so many skill mods at least on each weapon and piece of armor or clothes |
| `loot_quality` | each quality: `enabled` 0 switches it off, those things are ordinary then; ordinary itself at 0 has the standard values. Color and words of the name, `lasting`: percent of its weapons with damage over time |
| `loot_quality_values` | what is rolled, from `low` to `high`: `weapon` `damage` or `power` and `seconds`, `armor` `share` or `protection` and `encumbrance`, `all` `condition`, `mods` and `mod_chance` (percent); of `poison`, `fire` and `disease` the `weight` (how many), `strength` of a tick, `seconds`, `total`, `potency`, `uses`. Without a row it isn't rolled |
| `loot_weapon_lasting` | which kinds poison, infect or burn by themselves |
| `loot_group_pools` | whose own list stands in for a general pool, or for the pool of a row in `loot_rules` (`stims`): the same two columns, `instead_of`, `pool`, `share` in percent. The last row that fits counts; a row with share 0 takes a list away |
| `loot_pool_items` | what is in a pool, and how often each. A weapon without damage in the data is left out, with a line in the log |

A pool is nothing but a name: to let Nightsisters drop their own dress, add a row to `nightsister_arms`, or a pool and a rule of your own:

    INSERT INTO loot_pool_items (pool, item_type_id, item_family, weight) VALUES ('my_dresses', 561, 7, 1);
    INSERT INTO loot_rules (pool, npc_match, social_group, chance_first, chance_more, max_items, source)
      VALUES ('my_dresses', 'humanoid', 'Nightsister', 0.01, 0, 1, 'ours');

- `item_family` is that of the type's row in `item_family_attribute_defaults` (7 clothes and armor, 9 odds and ends, 10 weapons, 5 furniture). If it doesn't fit, or the
  type doesn't exist, the row is left out and the log says so.
- The client must have a name and a model for it: `tools/client/loot_check.py` looks. Twenty of the clothes that dropped before had none of the first.
- No dealer takes it without a row in `junk_items`. A weapon or a piece of armor also needs one for its plain English name, or an exceptional one is called like any other.
- The locked containers fill themselves from `finery` too, and from pools of their own (`slicing_crate_pools`), so changing `finery` changes them.

**`loot_odds`** shows what comes out, without a zone. It stands with the servers and reads `config/general.cfg` as they do:

    ./loot_odds                              one humanoid for each band
    ./loot_odds crackdown_stormtrooper       a template by its name key, or a LIKE pattern
    ./loot_odds '%rancor%'                   several
    ./loot_odds --Kills 50000 --Check=1 '%'  all templates, compared with what the tables say; ends with 1 if one is off

**`mmoserverdb/tests/loot_rates_test.py`** compares a database with the numbers of this page, typed into the test: that no row is left out, the six bands, sixteen well-known enemies, no
rewards among the clothes, the skill mods, what attachments fit on, and the stims. It also runs the check of all templates above. GitHub runs it on a database with all migrations (`.github/workflows/build.yml`). Whoever changes a rate in a migration changes
it there too; `loot_odds` alone can't find a wrong chance, as it compares the dice with the same tables.

**`mmoserverdb/tests/loot_test.py`** makes 10,000 things with sixteen connections at once and kills some of them meanwhile: none is half made. **`attachment_test.py`** puts attachments on the same
way: one onto two pieces at once, two onto the last socket, while things change hands. Both want a database of their own.

The zone writes a line for each corpse: `Loot: nightsister_ranger 4222... (Nightsister), level 75: 724 credits, arms 2301 better`.

## For the next steps

- The rules without a database are in `Common/LootRules.h` with their unit test, reading the tables in `ZoneServer/LootLoader.h`. The dice are its own
  (`Common/LootDice.h`): `rand()` has only 32,768 numbers on Windows, too few for something that comes once in 10,000.
- Skill mods, attachments and sockets: the rules in `Common/WornMods.h`, what a zone does with them in `AttachmentManager`; `EquipManager::updateWorn` counts, `sf_AttachmentInsert` writes.
- How good a thing is: `Common/LootQuality.h`; the poison of a weapon in its attributes: `Common/WeaponLasting.h`; its uses: `WeaponLastingManager`.
- `tools/reference/loot_groups.csv` has the groups' rows, `loot_groups_sql.py` writes migration 196 from it and stops if a group has more or fewer templates than expected.
- `NonPersistentItemFactory` has the kinds of all pools in memory; a thing is in the corpse at once.
- Locked containers fill themselves by `LootManager::pick`, from `finery` and pools of their own (`slicing_crate_pools`): these keep their names, as do the five of `loot_bands`.
