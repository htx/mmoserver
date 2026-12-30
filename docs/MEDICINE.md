# Healing

How medics heal damage, wounds and mind, how everything that hurts over time works, what helps against it, how doctors enhance, revive and
take states away, what combat medics throw, and what crafting makes of medicine. Since Dec 2026 (KNOWN_ISSUES #108, #110 to #113, #292,
#293).

The numbers are in the medicine rules (`data/script/medicine/rules.cs`; docs/SCRIPTING.md); who may be treated, with what, where
and when in `MedicManager`. "What a server owner can change" has the list.

## The commands

| Command | Heals | Mind | Also costs the healer | Waits | Experience |
|---|---|---|---|---|---|
| `/healDamage`, or "Use" on a stimpack | health and action: the pack x (100 + injury treatment) / 100 | 140 | a use | damage | a quarter of it |
| the same with a ranged stimpack | the pack x (100 + combat medic effectiveness) / 100, up to 64 m | 140 | a use | damage, ranged | a quarter of it |
| the same with an area stimpack | the same for everybody around the patient | 140 | one use for all | damage, ranged | a quarter of all of it |
| `/healMind` | 400 x (200 + combat medic effectiveness) / 100 of somebody else's mind | 430 | 40 x (100 + his battle fatigue) / 100 wounds each of mind, focus and willpower, 9 battle fatigue | damage, ranged | none |
| `/tendDamage` | 75 to 100 of each, the same skill | 500 | 5 wounds of focus and of willpower, 2 battle fatigue | damage | none |
| `/quickHeal` | 400 to 1000 of each, the same skill | 1000 | 10 wounds each, 2 battle fatigue | its own | none |
| `/healWound`, or "Use" on a wound pack | one stat: the pack x place x (100 + wound treatment) / 100 | 140 | a use | wounds | 2.5 for each |
| `/tendWound` | one stat: 1 to 20, place and skill the same | 500 | 5 wounds each, 2 battle fatigue | wounds | none |
| `/firstAid` | takes 3 x injury treatment off the bleeding's ticks | 140 | | damage | none |
| `/extinguishFire`, or "Use" on a fire blanket | takes the blanket x (100 + wound treatment) / 100 off the fire's ticks | 200 | a use | damage | what it took off |
| `/curePoison`, `/cureDisease`, or "Use" on a cure | the same with the poison's or the disease's | 140 | a use | damage | what it took off |
| the same with an area cure | takes the cure, as it is, off the ticks of everybody around the healer | 140 | one use for all | damage | what it took off them all |
| `/healEnhance`, or "Use" on a pack against poison or disease | makes resistant ("Against poison and disease") | 140 | a use | wounds | none |
| the same with an enhancement | raises one of six stats: the pack x place x (100 + wound treatment) / 100 ("Enhancements") | 140 | a use | wounds | half of what is there more than before |
| `/healState`, or "Use" on a state pack | takes one state away: dizzy, stunned, blinded, intimidated | 140 | a use | damage | none |
| `/revivePlayer`, or "Use" on a resuscitation kit | brings back who is dead ("Reviving and dragging") | 140 | a use | damage | 700, a quarter of the damage and 2.5 for each wound healed |
| `/applyPoison`, `/applyDisease`, or "Use" on their packs | hurts enemies ("What combat medics throw") | 140 | a use | damage, ranged | the points of a tick, once for a pack |

- **Experience** only for healing somebody else.
- **Battle fatigue of the patient** above 250 makes it less by (fatigue - 250) / 1000: 1000 leaves a quarter. Only for damage and wounds,
  not for Quick Heal.
- **Waiting:** 10 s, less 1% for each point of injury treatment speed, at least 4 s. "Ranged": the same clock, but by the ranged
  injury treatment speed. Wounds: less 0.4% for each point of wound treatment speed, so 6 s for a master doctor, at least 1 s,
  which only food reaches. Havla and Ruby Bliel take their part off; a heal whose wait is already the shortest doesn't use them up.
- **In the combat queue** the next command waits as long as the healing command always did (5 or 7 s), but never longer than
  the healer has to wait for the next heal, and not at all after a heal that was refused.
- **Refused** heals cost nothing, no use, no mind, no wait.
- **The wounds** a heal costs are paid in full, also by who had just enough mind and has a point of it left.

## Who

Whoever was the target when the command was given, also if it had to wait in the combat queue and the healer has targeted somebody
else since; or `self`, or a first name of somebody near by: `/healDamage self`, `/healDamage Mira`. Who targets nobody, a
creature, a corpse, or his opponent in a duel, heals himself ("the command will default to the player": notes, 29 June 2004). A name that can't be
treated is refused instead. A duel is one that both agreed to: a challenge without an answer keeps nobody from healing. Members of the two factions, and players whose flags for fighting differ, can't be treated.

**In the menus:** "Use on Self" and "Use on Other" of a medicine say whom it is for; "Use" is the same as the command. "Use on Other" never takes the
healer himself. In somebody's menu a healer finds what that one needs, if he knows the command and has a medicine for it: Heal Damage, Heal Wound with the wounded stats,
Heal State with the states, First Aid, Cure Poison, Cure Disease; Enhance Attribute with every stat he has a pack for ("options that depend on what
enhancement packs are in the inventory": wiki); Resuscitate on the dead; Apply Poison and Apply Disease on whoever he may fight, creatures too. These are the entries 87 to 111 of
the client's `radial_menu.iff`, their names among its texts `sui` (`heal_*`), sent along: without them it shows "UNNAMED". Resuscitate has no entry there and brings its text (`base_player:revive_player`).

**Pets** (docs/PETS.md) can be healed, enhanced and freed from a state by who may help their master. They bring no experience.

Within 6 m (`Player_heal_distance`), and in sight as in a fight (docs/COMBAT.md, "Who sees whom"). From inside a building nobody outside
can be healed, nor the other way round (notes, 16 December 2003).

**Who is incapacitated** gets up as soon as health, action and mind are all above 0. Medicine doesn't heal mind: who was brought down
by a hit to the head has to wait, or needs a combat medic's Heal Mind. The incapacitation counts: the third within ten minutes still kills.

**Heal Mind** is for others only: "You can not heal your own mind." Who targets nobody, or somebody it can't help, heals nobody. 6 m, in
sight, and the same rules for enemies and duels.

## Enhancements

A doctor's pack raises health, constitution, strength, action, quickness or stamina for as long as the pack says, whoever uses it and wherever; how much is his work: the
pack x place x (100 + wound treatment) / 100, less by the patient's battle fatigue above 250. Clothes count up to +25 of the wound treatment, Bivoli Tempari on top.
A pack of 900 by a master with +25 beside a droid of 1.1 gives 2228 (the doctors' own example of 2004 has 2227).

| Pack | Raises by | Lasts | Uses | Asks for |
|---|---|---|---|---|
| A | 10 to 100 | 20 to 60 min | 5 to 10 | 60 to 50 |
| B | 20 to 200 | 20 to 120 min | 5 to 15 | 70 to 55 |
| C | 30 to 400 | 20 to 180 min | 5 to 20 | 80 to 60 |
| D | 40 to 800 | 20 to 237 min | 5 to 25 | 100 to 70 |

Components add to it ("Crafting").

- **One of each stat**, whoever it is from. As strong or stronger takes its place ("Medical enhancements can now be replaced if the new one is of equal or greater strength":
  notes, 17 March 2004), but not as strong and ending sooner. A weaker one is refused with nothing lost: `no_attrib_to_buff`. Food, spice, entertainers and doctors add up.
- **`/healEnhance`** without a word gives what the patient hasn't got yet, in the order above, then poison and disease; when he has everything the healer has packs for, it renews.
  `/healEnhance stamina` and so on names one.
- **They go on** over logout, travel and zones, with time running on while one is away, and end with death. When one ends, the maximum is exactly what it was, whatever happened meanwhile
  (`Common/BuffRules.h`).
- **Experience** for half of what is there *more* than before, for people only: who gives the same again learns nothing. The original paid for every pack, which made two friends with a droid a way to
  master doctor; our own choice.

## Reviving and dragging

**`/revivePlayer`** (Doctor, Wound Treatment IV) brings back who is dead and hasn't cloned: within 6 m, in sight, in the healer's group or with his consent, by the same rules as healing. The window with
the cloning facilities closes. Ten minutes after the death it is too late: then the player is cloned anyway.

- He stands where he lay, as open to attacks as before, owes nothing for his death (no wounds, no wear, not on leave), and has 1 to 50 percent of health, action and mind, each by its own
  roll, and as much of each kind of wound less.
- Buffs are gone, the stomach is as full as it was.
- **Grogginess:** 100 less of all nine stats for 60 s. Each further revival adds its time to what is left; being cloned ends it.

**`/dragIncapacitatedPlayer`** (Medic, Injury Treatment Speed II): who is incapacitated or dead comes to where the medic stands, from up to 20 m, with the same consent and rules. Outdoors only, and
not over more than 8 m of height.

**Consent:** `/consent` for the target or a name, `/unconsent` with names (commas between them) or a window, `/haveconsent` asks whether the target has given his; without a target the first two list who has yours,
the third who gave you his. It holds until it is revoked, also over a logout (`character_consent`, migration 354), and works for who lies there dead. It serves reviving, dragging and the painting of
somebody's droid. Fifty at most.

## Thrown medicine

- **How far:** the pack's range x (100 + healing range) / 100, 64 m at most (`HealingRange`). No pack has more than 48 m
  (`Most`): both by the notes of 16 December 2003.
- **It is thrown standing:** who kneels or sits gets up first (notes, 8 October 2003). A dizzy healer may fall instead; then nothing is used up.
- **An area stimpack** heals everybody within its area around the patient (`MedicManager::_around`): whoever the healer could heal one by
  one, with damage, and in the patient's sight and building. The healer too if he stands in it. Not his opponent in a duel, not
  the other faction, nobody whose flag differs, not the dead. The patient himself may be whole. It takes one use ("they shouldn't use a
  charge for each target affected": notes, 13 August 2003). Everybody's own battle fatigue counts.
- The place adds nothing.

## With what

"Use" takes that pack. The commands take the strongest one in the inventory (not in a bag) that the healer has the Medicine Use for;
thrown ones ask for Combat Medicine Use (those from before 13 August 2003 that say Medicine Use, for that).
`/healDamage` takes a small stimpack within 6 m and a ranged one beyond, that reaches so far. Without a small one it throws near by as well, and
an area stimpack is what it takes last.
Nothing that lies in a trade window. Wounds: `/healWound health` names one of the six stats that medicine heals (health, strength,
constitution, action, quickness, stamina), without a name the worst wound is first, that he has medicine for. Mind, focus and
willpower are for entertainers.

## Where

Damage and everything that hurts over time can be treated everywhere. Wounds need a place (`PlaceRating`), which multiplies what is healed, and so do
`/healEnhance` and its packs, whose value it doesn't change:

| Place | Rating |
|---|---|
| hospitals (the buildings whose template says so), any building of a player | 1 |
| 15 m from one's own droid with a medical module (`docs/DROIDS.md`) | 0.55 to 1.1 |
| camps: basic, multiperson, improved, high quality, elite, luxury | 0.65, 0.65, 0.75, 0.85, 0.95, 1 |
| cantinas, all other buildings, outdoors | none: "You must be in a hospital or at a campsite to do that." |

The healer has to be there. A camp counts from the moment it stands, in the whole of its area. What camps do by
themselves: `docs/SCOUT.md`. Entertainers have places of their own (`PlayerObject::getPlayerLocation`).

## Damage over time

Bleeding, fire, poison and disease are one thing with four kinds, on players and creatures (`LastingManager`). What meets what, what a
tick does, what treatment takes off and how it is saved: `src/Common/LastingRules.h`, with its unit test. How often a kind ticks and what it
wounds: `Lasting` in the medicine script; for the bleeding and fire of combat moves, `Lasting` in the combat script (docs/COMBAT.md).

| | A tick every | Does | More of it from |
|---|---|---|---|
| Bleeding | 20 s | damage; wounds of one of the pool's other two stats, all ticks together a fifth of one tick, at least 1 each | each attacker, each pool |
| Fire | 10 s | damage; 2% of it as wounds, 1% more for each point of battle fatigue; 7.5% of it as battle fatigue | each attacker, one in all |
| Poison | 10 s, creatures' 20 | damage | each source, each pool |
| Disease | 40 s | damage and as many wounds, both 1% more for each point of battle fatigue; 7.5% of what it is without them as battle fatigue | nobody: one for each of the nine stats |

What causes them: combat moves bleeding and fire (docs/COMBAT.md, "Bleeding and fire"), creatures poison and disease (there, "Creatures' special
attacks"), weapons all three (docs/LOOT.md, "Damage over time on weapons"), combat medics' packs poison and disease.

- **One in the way of another:** a weaker one does nothing. A stronger one takes its place and begins anew. One as strong lasts anew.
  What always has the same strength (a weapon, a pack) keeps its rhythm then, or a fast weapon's poison would never tick: our own choice.
- **Creatures' poisons add up:** two spiders with 60 each make the next tick 120 ("if a 150 damage dot was originally applied and a 2nd 150 dot from the same
  special is applied also, the next tick will be 300 damage": wiki, Poison). One from each creature, that lasts anew when it poisons again: our own choice, as nobody knows how
  often they did; every one added, a single creature of level 18 would come to 700 a tick. The wiki says the same of their diseases. Those don't add up here: they last for an
  hour, and thirty creatures later a beginner would have nothing left. `AddsUp` in the combat rules turns either on and off.
- **What is absorbed** of a tick does neither damage nor wounds nor battle fatigue.
- **A tick leaves one point** and never incapacitates. Wounds go in however little the damage has left in the pool (`common::AddWounds`), so a disease of 900 on a health of 1000
  leaves 1 of 100; they stop one point short of what the pool has without buffs. Strength, constitution
  and the other four are only wounded: they don't fill up by themselves (our own choice).
- **It ends** when its time is up, when treatment has taken everything off, and with death. Fire also in water (docs/COMBAT.md).
  Incapacitation doesn't end it ("DOTs will stay until your character dies or until it wears off"), nor does the end of a duel.
- **Logging out and travelling** don't cure: it is saved (`character_lasting`, migration 184), and time stands still for it meanwhile, also for who has
  lost his connection. Our own choice: buffs run out while one is away, but this would be the way to get rid of an hour of disease.
- **Who doesn't suffer:** lairs and turrets don't, droids and vehicles only burn, and who is incapacitated catches nothing new.
- **Whose damage it is:** the ticks on a creature count for the experience and the loot of the player who did it.
- **Dustcrepe** takes a part of the time that is left off all four.
- **What is seen:** the state (icon), the client's texts (`dot_message`) and its effects (`dot_bleeding`, `dot_fire`, `dot_poisoned`, `dot_diseased`), these at
  the start and with every tick: our own choice, nobody wrote it down.

**For what causes it:** `gLastingManager->inflict(attacker, target, cause)`. The cause says kind, pool (`HamBar_`; a disease may be on any of the nine),
strength of a tick, seconds, potency, source and, if it has its own, the seconds between two ticks; whether another one adds up. The source is one word, for what can't be there twice:
"poison_health_a", or a weapon's damage type (weapons "will not stack with one another unless the weapon used are of different damage types": wiki,
Poison). The caller checks whether the attacker may fight the target, and counts uses. It tells both what becomes of it.

**Weapons with a limited number of uses** do so (`WeaponLastingManager`): a hit of somebody who has learned the weapon calls `inflict` with what the weapon says (kind, pool,
strength, seconds, potency), its damage type as the source, and the experience type of the weapon, and takes a use whether it took hold or not
("Each successful hit on a target consumes one dot usage from the weapon": wiki). An attack on several does so for each. A weapon with two of them calls twice. The
unit test `WhatWeaponsDoOverTime` has weapons as players had them, up to 1474 a tick for 27 minutes; ours are far weaker (docs/LOOT.md).

## What combat medics throw

`/applyPoison` and `/applyDisease`, "Use" on a pack, or an enemy's menu. The pack flies as far as thrown medicine and is on the same clock.

- **At whom:** whoever the medic may fight, by the rules of any attack: attackable creatures and NPCs, his opponent in a duel, enemies of the civil war and of a war of guilds. Nobody else, himself included
  (`healing_response_94`, `_95`). Whoever is hit is in a fight with him from then on, also who resists. Droids, vehicles, lairs and turrets can't be poisoned or infected.
- **An area pack** reaches from the target: everybody of that kind in its area and in the target's sight, for one use. Not the dead and incapacitated, no bystander.
- **A tick:** the pack x (100 + combat medic effectiveness) / 100, for as long and with the potency the pack says. A disease grows with the victim's battle fatigue.
- **What meets what:** as in the table above. The source is the kind of pack: "poison_health_a", "poison_area_health_a"... 18 poisons can be on one target, and one disease for each stat.
- **The commands** take the strongest pack that reaches, first of what isn't on the target yet, single ones before area ones; `/applyPoison mind` names the pool. Our own choice.
- **Experience:** what a tick does, once for each pack that took hold on anybody (`dot_experience_each` = 1: for each one it holds on). What the ticks drain brings no combat experience
  (notes, 11 February 2004) but counts for the loot.

## Against poison and disease

**Whether it takes hold** (`LastingChance`): each thing that helps has a roll of its own ("Each source of resistance that a defending target has makes its own
separate roll"). At best 95 of 100 take hold, at worst 5.

| What helps | How much |
|---|---|
| a doctor's pack against poison or disease | 100 x (1 - its resistance / the potency / 2) percent take hold: half of them where both are equal |
| Cho-Nor-Hoola, against both | so many percent less, whatever the potency (docs/FOOD.md); Blood Chowder the same against bleeding |
| the skill mods `resistance_poison`, `resistance_disease`, `resistance_bleeding`, `resistance_fire` (client's names) | as the pack. Clothes, armor, weapons and attachments give them (docs/LOOT.md, "Skill mods"). Against bleeding and fire of combat moves as well, there with a potency of 100 (reconstructed): 25 stop one in eight |

Both read it: "Tavo resists the effects!", "You resist the effects!". Against a mild poison, potency 50, a pack A of 72 lets 28% through, one of 100 and more only the 5.

**Packs** (`/healEnhance`, Doctor): A 25 to 120 for 20 to 60 minutes, B and C 35 to 320 for up to 80, C also absorbs up to 25% of each tick. They ask for 70, 90 and
100 Medicine Use, and work as they are: of the enhancements only the "stat enhancement buffs are affected by the Wound Treatment modifiers". What is in the
inventory goes first to what the patient lacks, poison before disease, then it replaces; a weaker one, or one as strong that would end sooner, is refused with nothing lost
(`no_attrib_to_buff`). `/healEnhance poison`, `disease`: only that. They last over a logout and end with death. What runs already isn't ended by a pack, but a pack C absorbs of it.

**Cures** take their value off the ticks, the strongest first, as First Aid and the fire blanket do; what has nothing left is over. The single ones with the wound treatment, the
area ones without. They reach the ticks behind what is absorbed: of 1000, 25% absorbed, a cure of 750 leaves nothing (wiki, Cure Poison Effectiveness).
An **area cure** "emanates from the doctor": everybody within its area around the healer himself whom he could treat one by one, whoever is targeted. The commands take the strongest
single cure, and an area cure only if there is none and the patient stands in its area: our own choice.

Nothing else cures but time and death; Dustcrepe makes it shorter.

## What a server owner can change

In `data/script/medicine/rules.cs`, with a restart of the zone (docs/SCRIPTING.md); `medicine_rules_unittest.cc` then says what differs from here.

| What | Where |
|---|---|
| what a treatment heals; its cost in mind, wounds and battle fatigue | `Heals`, `HealingCost` |
| the waits, and their shortest | `HealingWait` |
| experience | `HealingExperience` |
| where wounds can be treated, and how well | `PlaceRating`, `Camps` |
| how far medicine flies, at most 64 m; the most a crafted value can be | `HealingRange`, `AtMost` |
| how long the dead can be revived, grogginess, how far one can be dragged | `Figures` |
| how often poison and disease tick, what a disease wounds and tires | `PoisonInterval`, `DiseaseInterval`, `DiseaseGrows`, `DiseaseFatigue`, `Lasting` |
| how hard it is to resist: 2 for half of them at equal values, less is harder for the attacker; the 5% | `EqualResistance`, `LeastChance` |

In `data/script/combat/rules.cs`:

| What | Where |
|---|---|
| creatures' poisons and diseases: strength, seconds, interval, potency, pool, whether they add up; without its line an attack isn't used | `CreaturePoisons` and the six above it |
| how many of a creature's attacks are special ones | `SpecialShare` |
| bleeding and fire of combat moves | docs/COMBAT.md |

In the database: which creature has which attack (`spec_atk_1`, `spec_atk_2` in `non_persistent_npc_attributes`, by the names in `CreaturePoisons`), what medicine can be
when crafted (`draft_craft_item_attribute_link`) and what it is when given (`item_family_attribute_defaults`), how long the commands hold up the combat queue and in which postures
they work (`command_table`). `Player_heal_distance` in the zone's configuration is how far hands reach.

In C++: who may be treated by whom (`MedicManager::_mayNotHelp`), who suffers from what (`LastingManager::canSuffer`), what meets what (`Common/LastingRules.h`).

## Crafting

A schematic calls its values `power`, `charges`, `range`, `skillmodmin`... The medicine has them under the client's names, which is what
it heals by and what examining shows, already in the crafting window (`common::MedicineAttributes`,
`CraftingSession::modifyAttributeValue`; the unit test has every kind):

| Schematic | Stimpacks | Wound packs | Enhancements | Cures, fire blanket | Poison, disease |
|---|---|---|---|---|---|
| `power` | `examine_heal_damage_health`, `_action` | `examine_heal_wound_<stat>` | `examine_enhance_<stat>` | `examine_dot_cure_power` | `examine_dot_apply_power` |
| `duration` | | | `examine_duration_<stat>` | | `examine_dot_duration` |

`charges` is `counter_uses_remaining` for all, `range` `examine_heal_range`, `area` `examine_heal_area`, `potency` `examine_dot_potency`,
`absorption` `examine_heal_absorption`. `skillmodmin` is `healing_ability`, for what is thrown `combat_healing_ability`. What a cure is for, or
which attribute a poison goes at, comes with the kind (`examine_dot_cure`, `examine_dot_apply`, `examine_dot_attribute`, `examine_heal_state`).

- **The better it is made, the less skill it asks for** (notes, 13 November 2003).
- **Components** add what they have of the same name: power, charges, range, area, potency, duration. Once for each slot, also where it takes
  two or three ("added to the final result (once for BEC and CDRM despite there being 2 or more required in the schematics)": Happymob, June 2004). Only what is in the client's `component/chemistry`, Janta Blood and the like included.
- **Whole numbers**, also on the components. What isn't a whole use yet is none.
- **Kinds without an experiment for it** always ask for the same skill: stimpacks and wound packs A and B 5, cures A 51, area cures 70, 80 and
  100, packs against poison and disease 70, 90 and 100 (wiki).
- What is given, not crafted, has the middle of what its schematic can be, where the data had nothing (migration 183).

## Sources

The swganh wiki's Injury Treatment, Injury Treatment Speed, Wound Treatment, Wound Treatment Speed, Medical Rating, Healing - Combat Medic
Effectiveness, Ranged Injury Treatment Speed, Medpack Range, Ranged and Area Stimpack Usage, Mind Heal Damage and Wound Calculation, its pages
on crafting medicine and those of the commands; the doctors' "docfaq" of 2004; the medics' guides of the time ("stay in a medical centre (or a scout camp or player-made
building)"); the notes of 13 November 2003 (First Aid, the wait after a heal, auto-select), 16 December 2003 (line of sight) and 29 June 2004
(illegal targets); the client's texts (`healing`, `healing_response`).

For damage over time: the wiki's Bleeds, Fire Dots, Poison, Diseases, Dot Application Chance, Dot Duration Affecting Agents, Extinguish Fire and Extinguish
Fire Effectiveness; the combat medics' "FAQ - read this first" (February 2005); Timzai's guide to the Doctor profession (what ends it); the notes of 13
November 2003 (one point is left), 11 February 2004 (experience) and 17 March 2004 (one from each player, droids, fire blankets, water).

For creatures, cures and resisting: the wiki's Mild, Medium and Strong Poison (Attack), Mild, Medium and Strong Disease, Cure Poison and Cure Disease with their Effectiveness,
Dot Damage Absorption, Heal Enhance, Food and Skill Buff Effects, and the crafting of cures (all read December 2026); the client's texts and its
`radial_menu.iff`.

For enhancements, states, reviving, dragging, consent and what combat medics throw: the wiki's Heal Enhance, Heal State, Revive Player, Drag Incapacitated Player, Consent, Apply Poison, Apply Disease and
Apply Poison Formulas; "How strong are your buffs?" (DoctorGriggs, 26 December 2004); a doctor's posts on reviving there; the notes of 13 November and 16 December 2003, 11 February and 17 March 2004.

Reconstructed: the 1 to 50 percent, the 100 points of grogginess and the experience for what a revival heals (the wiki's proposals; "anywhere from 670 to 1K per revive"); the 8 m of height; the order of the
enhancements; 0.4 for the wound treatment speed,
which makes the "about 6 seconds" of the wiki (another of its pages guesses 0.5); 75 to 100 of Tend Damage ("on par to Stim A's"); what Heal
Mind heals (the wiki's estimate from two reports of 1000 and more; whether chance had a part isn't known, here it has none); Ranged Stimpack D
and the schematics that had to be filled (migration 183 says which); the 2 in the chance that it takes hold (the wiki's formula has 1.75,
but says that all that is known is 50% where both are equal); the experience for a fire blanket and the cures ("Medical XP" for a poison is the poison's strength); potency and hours of
creatures' poisons and diseases (the wiki's proposals).

Where the wiki contradicts itself: creatures' poison goes at the health ("All creature Poison with the exception of poison spray target the health ham pool only": Poison), though the
pages of the three attacks say any of the three pools.

Our own choices: a stimpack never loses by the place (the wiki's formula has the place in it, the older FAQ speaks of
wounds and enhancements only); every heal is at least a point; the strongest pack for the commands (the wiki has "the first"); area
stimpacks last. The effect of a cure is that of the state packs: nobody wrote it down.
