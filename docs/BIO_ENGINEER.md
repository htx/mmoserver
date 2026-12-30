# Bio-engineers

DNA samples, templates and clones, tissues, and what else the profession makes. Since Dec 2026 (KNOWN_ISSUES #289 and #290). The pets themselves are in `docs/PETS.md`, crafting in general in `docs/SCHEMATICS.md`.
Sources: the swganh wiki ("DNA Sampling Events", "... Experience", "... Quality", "Creature Crafting", "Milking", "Search Lairs"), the publish notes up to 14, the client's files (`string/en/bio_engineer.stf`,
`obj_attr_n.stf`, `mob/creature_names.stf`, the schematics) and players' guides and notes of 2004 and 2005, called "guides" here. *Reconstructed*: it fits what players told, but nobody has written the number down.
Nearly every number is in a table that the zone reads when it starts: `dna_settings`, `dna_levels`, `dna_experience`, `dna_creatures`, `dna_skins`.

## Samples

- `/sampledna`, or "Sample DNA" in the creature's menu for whoever is a novice bio-engineer. No tool is needed. Up to 16 m away, 10 seconds; it costs what the client's command table says (action and mind). Not mounted, not in a
  fight, one creature at a time, and one bio-engineer at a creature.
- Animals only: no babies, no pets, no people, no machines, nothing dead or fighting. Meanwhile the creature stands still and nobody can attack it (notes of publish 3).
- **The highest level** there are samples of: `20 + 0.55 x DNA Sampling` (reconstructed: a novice 28, a master 75). **The chance** is 95% for the smallest and falls to 10% at that level, late rather than early.
- **The creature dies of it** in 50% of the samples a novice takes and 10% of a master's, 5 more for every sample it has given (reconstructed: "3 to 6 samples"). Nobody has killed it then: no experience, no loot, nothing to harvest.
- **It gets angry** in `25 - DNA Sampling / 10` percent, 10 more for every sample before, whether there was one or not (reconstructed).
- **Quality**, seven steps from Very Low to Very High: a novice's are Very Low to Below Average, a master's Above Average to Very High, each as likely as the others (wiki).
- **Experience** (DNA sampling) by the creature's level, 52 at level 1, 129 at 10, 346 at 30 (wiki). A full inventory: it always fails.
- **A clone's deed** can be sampled as well: 50 points, with a little less in the sample than the clone has (3%, reconstructed). A failure destroys the deed, and so does a creature that dies of it. A clone that is tamed can't be sampled.

A sample shows ten figures from 1 to 1000, the resistances, light armour, up to two special attacks and whether it attacks from afar. Quality only moves the figures a little: 14 less with Very Low, 14 more with Very High (guides).

### Where a creature's DNA comes from

`dna_creatures`, 628 kinds, written by `tools/reference/dna_creatures_sql.py` from the creatures' own lines (`non_persistent_npc_attributes`): health, action and mind, damage, chance to hit and special attacks go the way back that
makes a clone of them. The guide of 2003 says which ones attack from afar. **Resistances** aren't in the guides: what animals of a level had on average in 2004 is in the script (which part is vulnerable to what, how many have a
special protection and how much), and how one kind differs from that is ours, always the same for the same name. The plain protection of a hide is 5% from level 15, 10% from 21, 15% from 26, 20% from 29, 25% from 35 and 30% from 40;
nearly all of them are vulnerable to stun; light armour starts above level 40.

## Templates

A generic DNA template takes five samples. Each of the five gives a part of each figure (guide):

| | Physique | Prowess | Mental | Psychology | Aggression | gives |
|---|---|---|---|---|---|---|
| Hardiness, Fortitude | 40% | 25% | 5% | 5% | 25% | health; armour and resistances |
| Dexterity, Endurance | 25% | 42% | 17% | 8.5% | 7.5% | action; stamina |
| Intellect, Cleverness | 5% | 10% | 50% | 30% | 5% | mind; chance to hit |
| Dependability, Courage | 9% | 5% | 26% | 43% | 17% | how well it learns; attack speed |
| Fierceness, Power | 17% | 16% | 8.5% | 16.5% | 42% | temper; damage |

- The assembly brings 60 to 85% of that, by its result. **Experimentation** has five lines, two figures each. A point with a great success brings 140, split between the two so that the smaller one gets more
  (`F / (F + H) x 140`). None gets above what the samples hold.
- **Resistances** go by the weights of the first line. As soon as one sample has a *special* protection against something, or is vulnerable, only such samples count for it, and vulnerable counts -99. Below 0 the clone is vulnerable.
  Kinetic and energy end at 60%, the others at 100. Fortitude of 500 and more is light armour.
- **Special attacks**, two at most. The first is that of the **aggression** sample, the second its other one, or the first of the **psychology** sample if it has only one. Whether one comes through is a matter of that sample's
  quality: 15, 30, 45, 60, 75, 88 or 96% from Very Low to Very High. What doesn't, leaves its place to the next sample: psychology, mental, prowess, physique. Both are never the same. (The order is the guides'; the percentages
  are reconstructed: "very reliably" with a very high one.)
- **Attacking from afar** comes from the mental sample, half as often from psychology, by the same percentages; and only clones of a kind that can: angler, bageraset, blurrg, bocatt, bolle bol, cu pa, dalyrake, dune lizard, hermit spider,
  kimogila, kliknik, kwi, merek, shear mite, squall and vesp (`dna_skins.ranged`, guide).
- Wild creatures' attacks that a clone can't have (area attacks, open wounds and so on) leave an empty place.

### Who has which attack

Those that live here and can be sampled, with their levels.

- **Stunning Strike** (187): 6 horned krevol, puny gackle bat; 7 shaupaut; 8 domestic bageraset, flit, pigmy pugoriss, scorched krevol, timid vir vur; 9 bark mite hatchling, clipped fynock, confused wood mite hatchling, ikopi stout stallion, kreetle death, lesser dewback, mound mite, naboo veermok sentry, puny stintaril, veermok sentry cave, vynock; 10 canoid, carrion spat, domestic falumpaset, hermit spider guard, jundland eopie, mutated krevol clicker, noxious vrelt scavenger, sand panther cub, savage flewt queen, zucca boar; 11 cu pa, dwarf bantha, feeble kima, giant horned krevol, nightspider poison spitter, rot mite, squall male; 12 crazed roba, dappled gualama, eow langlatch female, fynock, naboo veermok; 13 bachelor gualama, choku female, crystal snake, dwarf gronda, female grassland slice hound, female kai tok, fuzzy jax, giant worrt, mutant womprat, naboo veermok scout, rogue bageraset; 14 corellian butterfly warrior, forest mite, great borgle, greater shaupaut, king venom nightspider, maverick gualama, meager tortur, purbole youth, spined snake recluse, tabage scavenger, variegated womprat; 15 blister rot queen, deranged squall, perlek scavanger, poisonous krevol queen, sickening dung mite worker, swarming lesser dewback; 16 female great grass plains tusk cat, female swamp tusk cat, purbole scout, sludge panther; 17 dune bantha, enraged tabage mother, mountain ikopi, mountain murra, purbole, spined snake, tanc mite warrior, tattered torton, veermok hunter; 18 choku male, deranged wrix, giant carrion spat, gnarled bark mite queen, kusak, mamien female, mammoth bearded jax, mottled wrix, perlek ravager, rogue falumpaset, ronto, squill, tabage protector, vrobal sow; 19 beserk kahmurra, dewback, female snorbal calf, leviasquall, mamien male, mauler veermok, noxious squill, swirl prong, vicious huf dun, vrobal bull, wolf kima; 20 bull bantha, famished sludge panther, huf dun, langlatch destroyer; 21 frenzied choku, greater gulginaw, purbole hunter, skreeg hunter; 22 bocatt, giant stintaril, greater desert womprat, huf dun bull, kimogila hatchling, male snorbal calf, narglatch, sand panther, skreeg male; 23 giant peko peko, narglatch female, ronto male, war gronda; 24 purbole elder; 25 boar wolf, crazed gurreck, huurton howler, vesp; 26 bol pack runner, huurton matron, mutated kahmurra, roba; 27 bolle bol, gorge vesp, infant graul; 28 hanadak drifter, huurton huntress, malkloc bull, savage quenker, skreeg warrior; 29 crimson sand panther; 30 desert vesp, giant sand beetle, graul, gurk, gurk gatherer, lumbering bolma, reclusive roba, shaggy gurk youth, skreeg warrior elite; 31 domesticated snorbal, kai tok scavenger; 32 giant mawgax, mature snorbal male; 33 huurton stalker, rancid remmer warrior; 34 boar wolf ravager, elder snorbal female, female mountain squill, feral gurk, mountain torton; 35 mature hanadak rock smasher; 37 elder snorbal male; 38 quenker ravager; 39 shear mite queen; 40 delirious merek avenger; 42 arachne warrior; 44 gaping spider hunter; 45 bordok ancient, deranged mantigrue, rancor youth, toxic merek battlelord; 49 domesticated merek; 50 aggrivated bordok mare, arachne webmaster, blurrg, malignant squill, queen merek harvester, young roba; 56 blood drenched merek king, frenzied graul; 60 bark mite burrower queen
- **Dizzy Strike** (104): 7 dung mite repugnant crawler; 9 flewt leviathan; 10 bantha; 15 bantha, feral bantha, langlatch hunter, roba male, young hanadak rock crusher; 16 roba female; 17 sharptooth langlatch, tattered torton; 18 devil gulginaw, dune lizard, festering dung queen, giant carrion spat, giant dalyrake, mammoth bearded jax, perlek ravager, ronto; 19 mauler veermok, purbole stalker, shallow torton; 20 alpha veermok, mamien elder, mountain dewback; 21 dewback cannibal, greater gulginaw, screaming kai tok, tortur; 22 female sand panther, giant spined snake, giant veermok, hilltop kima, huf dun bull, kimogila hatchling, male snorbal calf, mountain worrt, narglatch; 23 giant peko peko; 24 kusak stalker, mamien ancient, torton; 25 bordok foal, borgle life sapper, crazed gurreck, vesp; 26 bol pack runner, lowland salt mynock; 27 arachne drone, blushing jax, bolle bol, bolle bol bark biter, enraged reptilian flier, feral forest mite king, grizzled dewback, infant graul; 28 hanadak drifter; 29 crimson sand panther, dragonet, vesp scavanger; 30 domestic bol mount, gurk, gurk tracker, piket longhorn female, roba pack leader, skreeg warrior elite, voritor dasher; 31 bloodseeker mite, domesticated snorbal, kai tok scavenger, mature hanadak, merek assassin; 32 bolle bol female, piket plains walker; 33 huurton stalker; 34 bile drenched quenker, elder snorbal female, fambaa, feral gurk, mountain torton, ravenous torton, roaming bordok stud; 35 mature hanadak rock smasher; 37 diseased blurrg, kliknik queen, rotten gut remmer king; 38 bloodseeker mite queen, quenker ravager; 39 shear mite queen; 44 seething bol crusher; 45 fierce piket protector, snorbal matriarch; 46 gnarled rancor; 48 thune herd leader; 50 ancient graul, king merek harvester; 52 vexed voritor lizard; 56 frenzied graul, merek deaths head, merek harvester; 57 slinking voritor hunter; 63 queen arachne; 65 bull rancor; 75 mutant rancor
- **Blinding Strike** (74): 8 kusak pup, paralope acicular defender; 10 bark mite, mutant bark mite hatchling, mutated krevol clicker; 11 hermit spider queen; 12 eow langlatch female, wood mite; 14 greater shaupaut; 15 poisonous krevol queen; 16 elder pugoriss, male great grass plains tusk cat, reclusive shear mite; 17 male swamp tusk cat, veermok hunter; 18 domestic tusk cat; 19 veermok cannibal, wolf kima; 20 huf dun, mature reptilian flier, sickly decay mite queen; 21 ferocious kusak; 22 bolma pack master, desert gurreck charger, female sand panther, greater desert womprat; 23 salt mynock; 24 remmer carrion keeper; 25 ancient reptilian flier, tortur bull, vesp, vesp hunter; 26 huurton matron, kai tok prowler, roba; 27 blooming jax, blushing jax, enraged reptilian flier, feral forest mite king, gorge vesp, gurk whelp; 30 bolle bol male, desert vesp, domestic bol mount, giant sand beetle, gurk tracker, hostile thune mother, reclusive roba, roba pack leader, voritor dasher; 31 festering squill; 32 fierce borgle; 33 riverside sulfur mynock; 34 boar wolf ravager, female mountain squill, mountain squill; 35 giant angler; 37 piket longhorn; 40 merek cavern creeper; 41 hanadak ancient; 42 arachne warrior; 44 gaping spider recluse; 45 blood frenzied boar wolf, bordok ancient, deranged mantigrue, fierce piket protector, quenker relic reaper, recluse gurk king, toxic merek battlelord; 50 ancient graul, blurrg, king merek harvester, young roba; 56 blood drenched merek king
- **Intimidation** (103): 7 sevorrt; 8 bocatt diseased, female slice hound, frightened borgle; 9 corellian butterfly worker, dalyrake, durni vehement warrior, flit bloodsucker, mamien youth, pudgy nudfuh, rabid shaupaut, slice hound, stunted huf dun, tanc mite, warren slicehound; 10 bageraset, female dire cat, flit harasser, gackle bat, gurrcat, krahbu, kwi, minor sludge panther, sentry hermit spider, womprat, young reptilian flier; 11 bearded jax, female kwi, mott bull, wormed vrobal; 12 percussive rasp; 13 domesticated gurnaset, dung mite, gulginaw, nudfuh, twilight vir vur; 14 foaming vynock, giant tanc mite, glutted fynock queen, grizzled bark mite, guf drolg, peko peko, perlek, pugoriss, startled vrelt mother; 15 dusk vir vur, guf drolg female, kahmurra, lurking shear mite, savage pugoriss, skreeg gatherer, spineflap handmaiden; 16 midnight vir vur, skreeg female, wood mite matriarch; 18 corellian butterfly defender, deranged wrix, kima, skreeg scout; 19 putrid borgle, veermok cannibal; 20 corellian butterfly monarch, mamien matriarch; 21 purbole hunter; 22 giant veermok, mountain squill hunter, sand panther; 23 narglatch female, quenker; 24 kliknik warrior; 25 bordok foal; 27 arachne drone, erratic swirl prong, gurk whelp, kliknik defender, kliknik scout; 28 savage quenker; 29 bol, vesp scavanger; 30 graul, lumbering bolma, lurking angler, sulfur pool mynock; 31 mature hanadak, merek assassin; 32 kliknik hunter; 34 mountain squill; 35 bolle bol herd leader, elder hanadak matriarch, graul mauler, kai tok slayer; 37 piket longhorn; 40 bordok herd master, delirious merek avenger, merek cavern creeper, mountain squill guardian; 43 crazed gurk destroyer; 45 quenker relic reaper; 50 gurreck, jabbas palace rancor; 55 bark mite burrower, nightsister rancor, singing mountain clan rancor
- **Crippling Strike** (99): 4 langlatch hatchling; 6 kreetle swarming, young borgle, young borgle gruntling; 7 domestic humbaba, nightspider; 8 angler hatchling, injured kwi, langlatch juvenile, mott, shear mite broodling, sickle rasp, vrobalet; 9 decay mite, ikopi stout stallion, minor guf drolg, nightspider aggressor; 10 crazed durni, fanned rawl, female forest slice hound, kliknik swarming, murra, spiked krevol; 11 diseased vrelt matriarch, giga flite rasp, stintaril scavenger, tabage; 12 dashing vir vur, frenzied fynock guardian, injured purbole, swamp gurrcat; 13 carnivorous nuna, jungle fynock, rock beetle; 14 eow langlatch male, grassland slice hound, male kai tok, vrobal; 15 charred krevol, choku hunter, giant crystal snake, giant flit, gurnaset, mountain krevol; 16 reptilian flier; 19 enraged wood mite king, falumpaset, purbole stalker; 20 sap covered forest mite queen; 21 ferocious kusak; 22 bocatt, kusak mauler; 23 kliknik worker, ronto male; 24 disturbed bolma, purbole elder, remmer carrion keeper; 25 borgle life sapper, greater sludge panther, huurton howler, matriarch bantha, tusken bantha, vesp hunter; 26 kai tok prowler; 27 blooming jax, bolle bol bark biter, erratic swirl prong; 28 mantigrue night stalker, skreeg warrior; 29 shear mite hunter; 30 bolle bol male, gurk gatherer, kliknik queen harvester, piket longhorn female, swirl prong impaler; 31 bloodseeker mite; 32 bolle bol female, mature snorbal female, mature snorbal male; 33 rancid remmer warrior; 34 fambaa, roaming bordok stud; 35 crimson blurrg, elder hanadak matriarch, graul mauler; 37 elder snorbal male, rogue fambaa, rotten gut remmer king; 44 gaping spider hunter; 45 grassland voritor tracker, recluse gurk king, snorbal matriarch; 48 thune herd leader; 49 domesticated merek; 50 aggrivated bordok mare, gurreck; 55 nightsister rancor; 57 slinking voritor hunter; 65 bull rancor
- **Knockdown** (45): 14 startled vrelt mother; 19 enraged wood mite king, gronda, spineflap queen, swirl prong; 20 alpha veermok, corellian butterfly monarch, langlatch destroyer, mamien elder, mamien matriarch, mountain dewback; 21 tortur; 22 mountain worrt; 23 quenker, salt mynock, war gronda; 24 disturbed bolma, torton; 25 tortur bull; 27 grizzled dewback; 28 huurton huntress; 29 bol; 30 sulfur pool mynock; 32 blood stained merek, mature snorbal female; 34 ravenous torton; 35 bolle bol herd leader, crimson blurrg; 37 lice ridden remmer queen; 40 mountain squill guardian, ravenous roba stalker; 41 hanadak ancient; 43 crazed gurk destroyer; 45 blood frenzied boar wolf, grassland voritor tracker, rancor youth; 46 gnarled rancor; 47 gaping spider queen; 50 arachne webmaster, queen merek harvester; 52 vexed voritor lizard; 55 mantigrue screecher; 56 merek harvester; 63 queen arachne; 75 mutant rancor
- **Mild Poison** (14): 7 nightspider; 8 angler hatchling, gaping spider broodling, sickle rasp; 9 nightspider aggressor; 10 fanned rawl, hermit spider guard, savage flewt queen, sentry hermit spider; 11 hermit spider queen, nightspider poison spitter, young spined snake; 14 king venom nightspider; 44 gaping spider recluse
- **Medium Poison** (3): 13 crystal snake; 17 spined snake; 47 gaping spider queen
- **Strong Poison** (2): 15 giant crystal snake; 22 giant spined snake
- **Mild Disease** (10): 6 diseased nuna; 7 giant decay mite hatchling, putrid decay mite hatchling, putrid decay mite hatchling large; 8 bocatt diseased, diseased vrelt; 9 rabid shaupaut, rabid squall; 10 noxious vrelt scavenger; 11 diseased vrelt matriarch
- **Medium Disease** (13): 14 spined snake recluse; 15 blister rot queen, sickening dung mite worker; 18 mottled wrix; 19 putrid borgle; 20 sickly decay mite queen; 21 frenzied choku; 26 lowland salt mynock; 31 festering squill; 33 riverside sulfur mynock; 37 diseased blurrg, lice ridden remmer queen; 44 seething bol crusher
- **Strong Disease** (6): 38 bloodseeker mite queen; 50 malignant squill; 55 bark mite burrower, mantigrue screecher; 56 merek deaths head; 60 bark mite burrower queen

## Clones

The deed takes a template, creature food and flora food. There are 69 of them, each with colours of its own to choose. Everything about the pet is decided by then and stands on the deed: level, health, action and mind, attack speed,
chance to hit, damage, armour and resistances, both attacks, whether it attacks from afar and its dependability.

- **The level** comes from the figures ("fully dependent on final creature stats", notes of publish 5). Nobody found out how: `dna_levels` and the `level_...` settings are fitted to about 720 creatures and 12 clones that players
  described; the creatures' come out within 1.5 levels, the clones' within 3 to 11. Each kind has a least level (2 to 40, `dna_skins`, guide).
- **How strong it is** is matched to our own creatures of its level (`dna_levels`). They have the figures of 2004 since migration 360, so a clone gets all of its own as well (100 percent). With better samples
  it can have up to 40% more than the average creature of its level (`clone_most`; 0: no limit, as in 2004). `clone_pools` and `clone_damage` make all clones stronger or weaker.
- **"Tame"** in the deed's menu makes the pet: anybody whose skills would let him have a tamed one of that level and temper, so level 10 at most without Creature Handler. No chance is thrown. The deed is gone, the control
  device in his datapad, and the pet is a baby that grows as others do. Everything else is as for other pets: calling, feeding, training, riding, trading its device.
- **Dependability** makes it learn better: 2% for each 100 (reconstructed).
- Seventeen kinds are vicious whatever their DNA (`dna_skins.aggressive`, guide): angler, boar wolf, bocatt, bordok, choku, dune lizard, graul, huurton, kimogila, kliknik, kusak, langlatch, narglatch, rancor, shear mite, vesp,
  woolamander.
- The clones are creatures of their own (23001 to 23069, `bio_engineered_...` in the client's names, bodies that take colours). `pets.own` has all of their figures, so another zone that doesn't know this table still loads them.

## Tissues and other components

- **Clothing:** "casual" tissues go into synthetic cloth and "field" tissues into reinforced fiber panels, one each, and from there into tailors' things. Each has one or two skill mods, 1 to 10 the simple ones, 3 to 20 the advanced; a
  piece of clothing has 25 of each and six different ones at most (wiki, guide). The numbers in the client's schematics say which skill: healing, dancing, music, taming, camouflage, cover, bleeding, melee defence and so on. Before, the
  mods were lost on the way.
- **Food:** additives, light, medium and heavy (`docs/FOOD.md`). **Medicine:** pet stimpacks and vitapacks (`docs/PETS.md`), with the components the client's schematics ask for.
- A slot takes only what it is for: "a tissue for field clothing" can't go into casual cloth, nor a sample into the place of a template.
- Assembly and experimentation use the bio-engineer's own skills now, for his six groups of schematics (`schematic_assembly_mods`, `schematic_experiment_mods`).

## Milk and eggs

Some of his components need milk or eggs, and nobody could get any. Both are for everybody (`src/ZoneServer/WildGoods.cpp`, settings in `scout_settings`).

- **"Collect Milk"** in the menu of a creature that has some (100 kinds: eopies, banthas, bols, kaadus...): only while it doesn't notice one (`/maskscent`, `/conceal`), up to 5 m away, four messages 7 seconds apart. 2.8 to 5.6 units
  for each level, a baby a quarter. Once from each.
- **"Search Lair"** on three of four animals' lairs, up to 6 m away, once from each: in 75% 8 to 17 eggs.

## The profession

Skills, mods, prices and experience are the client's (`skills.iff`), without a difference. Novice: Exotic Harvesting of scouts, Pharmacology of medics and 10000 medical crafting experience. No certifications. Seven trainers: Corellia (2), Rori (2),
Naboo, Talus, Tatooine. Experience: DNA sampling (samples and templates) and bio-engineer crafting (all else).

**What still can't be made**, for want of raw material nobody can gather: with fish, the pet stimpack D; with mollusk, the mimetic circuitry. "Secret research data", an optional part of one, never existed. Six tissues that the client has files for
(charisma, training, field armour) are in no list of what is taught.

## Tested

- `dna_rules_unittest.cc`; `mmoserverdb/tests/dna_test.py` (all creatures' figures are possible; one deed asked for a pet and a sample by eight connections at once gives one of them); installed fresh and as an update, MariaDB 10.11 and 11.8.
- With scripted players: sampling with every refusal, deeds sampled until they are gone, a template with experimentation, clones with colours, tamed, grown, called; nobody without the skill gets one that is vicious or above level 10; not while a
  deed is offered in a trade; the same deed twice at once.
- The special attacks, from the samples to the fight, four times: Mild Poison from the aggression sample with Mild Disease from the psychology sample's donor; Dizzy Strike and Strong Poison from one creature; Knockdown and Blinding Strike from two;
  Stunning Strike and Intimidation from one. Both on the template, the deed and the pet, both taught, both used on command: the enemy was poisoned, diseased,
  dizzy, knocked down, stunned and intimidated. Blinding Strike was used but missed each time.
- A casual tissue, synthetic cloth with it, trousers of that with the skill mods. Milk and eggs.
- With the unmodified client of publish 14: `/sampledna`, "Sample DNA" and "Tame" in the deed's menu, template with an experiment, a red dewback of it and its window, tamed, following.

Not tested: hundreds of bio-engineers at once; what a clone of each of the 69 kinds looks like; how it plays for weeks.

## What is open

- Animal samples from lairs (bats, bees, butterflies... for the creature habitat): the server doesn't have those things yet.
- No creature here has Medium or Strong Disease: the guide doesn't say how strong an attack is, so no clone can get them.
- Wild creatures that attack from afar in the guide still fight at close range, only their clones shoot.
- Pets in the group, as before (`docs/PETS.md`).
