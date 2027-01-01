# Schematics that are looted or given

A draft schematic that no skill brings is learned from a thing: looted, or the reward of a quest. Since Dec 2026 (KNOWN_ISSUES #214).

`src/ZoneServer/LearnedSchematics.cpp` does it, `src/Common/SchematicRules.h` has the rules, `WeaponParts.h` those of the parts, migration 243 the data, written by
`tools/reference/loot_schematics_sql.py` from `tools/reference/loot_schematics.csv` (edit those, not the migration).

## Learning

"Learn Schematic" in the thing's menu, or a double click. The thing is used up. It says itself which skill and how many uses.

| Refused, and nothing used up | The client's text |
|---|---|
| he hasn't got the skill | You must have ... skill in order to understand this. |
| he has it already, or a skill of his brings it | You already have this schematic. |
| it isn't in his inventory or a bag there | You must be holding that in order to use it. |
| it is offered in a trade; he is down | (wrong state) |

It is in the crafting tool at once, among the others: at which tool and station goes by its kind and complexity, as with every schematic. Up to 15 any
tool will do, up to 20 the right one, up to 25 with a public station beside it, above that a private one: all of the quests' need that.

**The apron** is four schematics, for cooks, tailors, architects and medics. The thing teaches one of them; which one shows when it is learned (players' reports). Chance picks among those he hasn't got (reconstructed).

**Whoever gives up the skill** keeps the schematic with its uses, but it isn't in his tool until he has the skill again (our own choice).

## Uses

"A limited use schematic considers a use as having gone past the assembly section ... Critical failures on assembly do not count" (swganh wiki, Loot Schematics).

- **Assembled is used,** whatever comes of it: a prototype, practice, a schematic for factories, or nothing because he gives up. The client's texts say how many are left, or that it is gone.
- **A schematic for factories is one use,** and makes as many pieces as any other ("with each use, it is possible to generate a manufacturing schematic to produce 1000 of them": a guide to the medics' quest).
- **With one use** no schematic for factories can be made; the client doesn't offer it (the byte in ManufactureSlots and DraftSlotsQueryResponse) and the server refuses.
- **When the server goes down** between assembly and the finished thing, the use is given back at the next login. The resources aren't.

| | Uses | For factories |
|---|---|---|
| Quests' (Jabba's palace, the Emperor's retreat, the Rebels') | 3 | yes |
| Berserker rifle, Geonosian weapons and cores, Nightsister Energy Lance | 5 | yes |
| Scythe | 2 | yes |
| Decorations, agitator motor, tumble blender, DE-10, Executioner's Hack | 1 | no |

The last two: a weaponsmiths' list of 2004 has 5 and 2 uses, the swganh wiki 1 and no factories; the wiki it is.

## In the database

- `schematic_items`: which thing teaches what. `learnable_schematics`: skill, uses (0: no limit), factories, which skill mods count. `schematic_bonuses`: lines that only this
  schematic's thing has: the aprons are one kind of thing with four sets of skill mods.
- `character_schematics`: who has what. Only the functions write it: `sf_SchematicLearn` (the thing goes and the schematic comes in one step), `sf_SchematicUse`,
  `sf_SchematicMade` (inside the transaction that puts the prototype into the inventory), `sf_SchematicsRestore` at the login.
- `crafting` in it is the session that has taken a use and made nothing yet.

Tests: `schematic_rules_unittest.cc`, `weapon_parts_unittest.cc`; `mmoserverdb/tests/schematic_test.py` (the functions, on a database of their own), `loot_rates_test.py` (how often).

One more schematic is a line in the csv; a new kind of thing also needs its item type. For scripts, whatever skills he has:

```csharp
player.LearnSchematic("clothing/clothing_belt_field_05_quest");      // false: he has it, or there is none
int left = player.SchematicUses("clothing/clothing_belt_field_05_quest");   // 0: hasn't got it, -1: no limit
```

## What there is

57 schematics from 54 things. Slots, attributes and their range, complexity and experience are the client's own; what goes into the slots and which
properties of a resource count is from the swganh wiki's schematic pages, which match the client's in every slot.

| | Skill (client's texts, swganh wiki) | Adds to its wearer's skills (players' lists; food, clothing, structure and medicine: "+5 to their own assembly and experimentation") |
|---|---|---|
| Crafter's Apron | Master Tailor | 5 assembly, 5 experimentation of its trade |
| Exquisite Dancer's Leotard | Master Tailor | 5 to dancing: mind, wounds, battle fatigue |
| Demolitionist's Belt | Novice Tailor | 5 thrown accuracy; 5 grenade assembly, 3 experimentation (not on this server yet) |
| Featherweight FWG5 | Advanced Firearms Crafting | - |
| Droidsmith's, Weaponsmith's Tool Set | Novice Tailor | 5 assembly, 3 experimentation; 5 droid customization or weapon repair (not here yet) |
| Spec-Ops Field Agent Pack | Novice Tailor | 5 camouflage (not here yet), 5 foraging, 3 melee and ranged defense |

The tailors' things need looted parts: Portion of Heavy Duty Leather, Heavy Duty Clasp, Crystalline Clothing Treatment. Parts of one kind without a serial number are alike.

### Who has some

One in 100 of these has one of its group's schematics. Who: swganh wiki, "Looted Schematic Listing". **How often is our own choice.**

| Group | Schematics |
|---|---|
| Tuskens | couch, modern table, spear display, tanning hides, tapestry, technical console, throw pillow |
| Imperials; Rebels | couch, technical consoles; radar screen, technical consoles |
| Nym's; Jabba's; Borvo's | bubble tank; cantina chair, gaming table, brazier; bowls, bottles, basket, pillow |
| Meatlumps; swoopers | droid body, radio, street lamp; display fish, pitcher, gaming table |
| Weequays, Lost Aqualish; Desert Demons, Dune Stalkers | elegant cabinet; gaming table |
| Janta, Kunga; plasma thieves; maulers | spear display; kitchen utensils; stove |
| Kobola; mercenaries, Canyon Corsairs; moisture thieves | tumble blender; agitator motor; basket |

Heavy duty leather (Nightsisters, Janta, Tuskens, Jawa warlords) and clasps (Nightsisters, Singing Mountain clan, maulers): 2 of 100, with a 70% chance of one more each time, up to 11 ("up to sets of 11 identical").
The clothing treatment (Tuskens, Jawa thieves): 1 of 100.

Nobody has the park bench, desk, diagnostic screen, shisa and droid head: no source says who had them. Nor what came from Axkva Min and other quests, which aren't on the server. The Corvette has the berserker rifle's and the AV-21's (`docs/CORVETTE.md`).

The Geonosian sonic blaster and the two cores drop in the Geonosian laboratory, whose scientist also gives the schematic of the DXR-6 once (`docs/GEONOSIAN_LAB.md`). The DE-10 pistol, its barrel and the executioner's hack drop from Black Sun (`docs/DEATH_WATCH.md`).

## What a weapon's parts add

KNOWN_ISSUES #215. A barrel, scope, stock, core, power handler, feed mechanism or vibro unit adds its own values to the weapon, once for each slot: damage, speed, wounds, range, attack costs, unit integrity. That was so in 2004 (weaponsmiths' lists compare looted parts
with crafted ones by these values), and the client's schematics give the parts these attributes. Until Dec 2026 no part did anything, good or bad.

| Looted | Least, most damage | Seconds | Wounds | Middle range | Costs |
|---|---|---|---|---|---|
| High Caliber Projectile Pistol Barrel | 20, 25 | -0.7 | 15 | 20 | |
| High Velocity Blaster Pistol Barrel | 20, 25 | -0.7 | 25 | 12 | |
| Form-fitted Weapon Stock | 25, 30 | -0.5 | 10 | 15 | |
| Lightweight Vibro Blade Unit | 25, 30 | -0.5 | 8 | 18 | 20, 10, 20 |
| Bile Soaked Rancor Tooth (a sword core) | 15, 65 | +0.3 | 25 | | 30, 25, 25 |
| the best crafted advanced barrel, by comparison | 20, 20 | -1.0 | 8 | 7 | |

The first five are Reelo Baruk's.

**The pictures of Bestine's museum** are fifteen more, with two uses each; the curator sells one at a time (`docs/BESTINE.md`, migration 398).

## Open

- **Recyclers** (five schematics): the machine makes resources into recycled ones, which the server doesn't have. **Shellfish harvester, Imperial test shield generator, Small Stimpack A+, Mandalorian wine, the Acklay's armor segments:** their things or quests aren't there.
- **Food cart:** the client has no such thing to make. **Bounty hunter and Mandalorian armor:** the client has the schematics as things without a name. Mandalorian armor and the jetpack are made in the forges of the Death Watch bunker (`docs/DEATH_WATCH.md`).
- **Fruit, campfire, microphones, bacta tank, café chair, command console, flag, planter:** no source of the time says what they are made of, or who had them.
- **Black Sun Razor Knuckler:** taken out of the game between 2004 and 2005 (swganh wiki).
- **The inducers' bleeding** (E11 carbine and Republic blaster of the quests): "may cause bleeding"; how often isn't known.
- **Which part goes where** only the client checks.
