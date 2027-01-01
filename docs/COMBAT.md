# Combat: what the server does today

A review of the combat code as it stands (Nov 2026), from reading it and
from fights on the VM: what is implemented, the actual maths, what is
missing, and what should move to scripts or data. The maths of an attack
is now in a script, `data/script/combat/rules.cs` ("The combat rules"
below). The original pre-CU rules
come from the Prima guides (`docs/SOURCES.md`); this page describes the
code, not the original.

## One fight, step by step

1. **The attack command.** The client sends `attack` (or a special) with a
   target. It goes into the player's command queue
   (`ObjectController::enqueueCommandMessage`). Combat commands
   (`command_table.addtocombatqueue = 1`) run one at a time, each followed
   by its cooldown: for attacks, the time the combat rules give (the
   weapon's attack speed); for other combat commands,
   `command_table.defaulttime`. Non-combat commands are put ahead of
   combat ones.
2. **Auto-attack.** After the first attack the server keeps attacking the
   same target: when the queue is empty and the cooldown has passed, it
   queues an internal `attack` (`_processCommandQueue`).
3. **Checks** (`CombatManager::handleAttack`, `_verifyCombatState`): a
   weapon in the left hand, the target within the weapon's max range
   (`rules.inRange`), the target in view ("Who sees whom" below) and
   attackable, not incapacitated or dead.
   Both sides go into the Combat state and onto each other's defender
   lists.
4. **Hit or not, damage, body part, attack time:** the combat rules
   (`rules.attack`), below. A hit may still be blocked, dodged or countered
   ("Block, dodge and counterattack"). A miss shows "miss".
5. **Damage** goes to all three pools, most of it to that of the body part hit
   ("Where a hit lands"; `CombatManager::applyDamage`, `Ham::damageMainPools`).
   The clients get the three in one message and make one number of them, in
   mixed colours.
6. **Specials** pass their `damage_multiplier`, `delay_multiplier`, their pool
   (`health_hit_chance` etc., used as on/off, not as a chance) and over how many
   body parts they split the damage (`hit_parts`) to the rules.
7. **States.** The rules roll a special's knockdown, dizzy, blind, stun,
   intimidate, delay and posture chances on a hit; what lands ends after its
   time (`CombatManager::applyEffects`; "States" below).
8. **Incapacitation and death.** When any pool reaches 0, the creature is
   incapacitated, once however many of them do (`Ham::damageMainPools` →
   `CreatureObject::incap`), never by bleeding or fire;
   creatures die straight away, players are incapacitated (death after a
   configured number of incaps in a row, or a death blow in a duel).
9. **Regeneration** (`Ham::updateRegenRates`, every second): a player gets
   `constitution / 100` health per second (stamina, willpower for action,
   mind; divisors in the config, x1.25 crouched, x1.75 sitting, x0.75
   knocked down). A creature gets **a tenth of that, plus 1**.
10. **XP** (`NPCObject::updateAttackersXp`): everybody who did damage gets
    that share of the creature's `creature_xp` ("Experience" below). Loot
    rights go to the player or the group that did the most damage.

Creatures attack the same way (`NpcManager::handleAttack`): every
`creature_attack` seconds, through the same rules, with their own damage
range (`creature_damage_min/max`) and no weapon range modifiers. The to-hit
figure the Prima tables give per creature (`creature_tohit`, 28% for a womp
rat) takes the place of the players' 66%. The kind of damage is the weapon's: an
NPC's is known only by its model (`creature_weapon`), so its type comes from the
item with that model; a creature without a weapon does kinetic damage. Now and
then one uses a special attack ("Creatures' special attacks").

## The combat rules

`data/script/combat/rules.cs`, asked for each attack
(docs/SCRIPTING.md, "The combat rules"; `src/ScriptEngine/CombatRules.*`).
If the rules are missing or fail, attacks fall back to the old rules (two
hits in three, the weapon's damage, `defaulttime`). Unit tests:
`src/ScriptEngine/combat_rules_unittest.cc`.

What it works out, from the guide where it gives the rule, from the swganh
wiki where that has the number, and with **reconstructed** numbers (ours,
marked in the script, the ones to tune) where neither does. The wiki's pages,
by revision (`oldid`): Accuracy 51666, Unarmed Toughness 16839 (the order of
the damage steps, with worked examples), Unarmed Damage 16735, Jedi Toughness
17116, Hit Locations 51902, Attack Speed 53400, Stats 74805, Kneel 51148,
Knockdown 51630; for the states, State Defenses 51629, Stun 51599, Blind 51601,
Dizzy 78568, Intimidate 1 51176 and 2 51037, Delayed 51597. Players collected them from the live game; few say for which
publish, and several call their numbers unconfirmed.

| | Rule | Source |
|---|---|---|
| Chance to hit | 66 + (skill + aiming + weapon - defence - target's posture, cover and tumbling) / 2 + attacker's posture + the special's bonus + states, 5-95%; lairs always 95% | wiki, Accuracy; the bounds reconstructed |
| Skill | the weapon's own accuracy mod + `ranged_accuracy` or `melee_accuracy`; `*_hit_while_moving` when running, `pistol_accuracy_while_standing` when standing still | p. 145; wiki, Accuracy |
| Weapon | the range curve: point blank at 0 m, ideal at its ideal range, max at its max range, straight lines between | p. 66 |
| Defence | `ranged_defense` or `melee_defense`, at most 125; half of it left when intimidated | wiki, Accuracy, Intimidate 1 |
| Aiming | each Aim, at most three: the `aim` mod + `<weapon>_aim`, for the next ranged attack | wiki, Aim, Accuracy |
| Cover | 58 harder to shoot, not to strike | wiki, Accuracy; halved: Ranged Defense |
| Tumbling | 50 harder to hit for 2-3 s | reconstructed |
| Point blank | a prone attacker can't use a ranged weapon within 3 m of the target, body to body | p. 73; the 3 m reconstructed |
| States | a blinded attacker -50, a stunned target +50, in full | wiki, Accuracy (unconfirmed there) |
| Postures | attacker kneeling +15, prone +30, running -25 (in full); target kneeling 5 and prone 25 harder to shoot, as much easier to strike, running 25 harder (halved, as defence); knocked down is as prone | p. 73; sizes: wiki, Accuracy, Knockdown |
| Running | a standing player faster than 2.5 m/s, by what the client last said, unless that is over 3 s old; creatures never | reconstructed |
| Creature to-hit bonus | `creature_hit_bonus`, in full: from Gralinyn Juice, and also for scouts and rangers whose skills give it (`outdoors_scout_harvest_02` 10, `outdoors_ranger_harvest_02` 10, `_04` 5), for whom it did nothing before Dec 2026; for normal ranged attacks on creatures that are no people | the client, stat_d:creature_hit_bonus |
| Creatures | their own to-hit (`creature_tohit`, migration 011) and `Creatures_Hit_More` (`config_server`, 20) replace the 66; pets and droids have only their own | 2004 guide pp. 172-207; An Empire Divided pp. 396-483; in place of the 66: reconstructed; the 20: our own choice, since a womp rat's 28% alone hardly ever hit in play |
| Damage, 1: the range | the weapon's; bare hands 10-20. `unarmed_damage` is added to both ends, with bare hands and vibroknucklers | wiki, Unarmed Damage |
| 2: mitigation | the defender's melee or ranged damage mitigation 1 to 3 takes 20, 40 or 60% off the distance between least and most | wiki, Unarmed Toughness |
| 3: the factors | a random point in the range x the special's multiplier x 1.5 for a player's attack x 0.25 between players; melee attacks x 1.25 on a kneeling target, x 1.5 on one that is prone or knocked down; a stunned attacker x 0.9, an intimidated one x 0.33 | wiki, Unarmed Toughness, Kneel, Knockdown, Stun, Intimidate 1 |
| 4: toughness | x (1 - the mod of the weapon the defender holds, against melee attacks only) x (1 - `jedi_toughness`, not against lightsabers) | wiki, Unarmed Toughness, Jedi Toughness |
| Food | x (1 - what Trimpian takes from heat and what burns), x (1 - what Synthsteak, Exo-Protein Wafers or Flameout keep out) | "The damage reduction is done before your armor does anything": wiki, Food and Skill Buff Effects |
| 5: armour | x 1.25 per level the weapon is rated above the armour, x 0.5 per level below, x (1 - effectiveness for the damage type). Without protection from that type neither counts. A player's by the piece on the part hit, a creature's all over: "Worn armour" below | p. 388, pp. 394-395; wiki, Unarmed Toughness |
| Body part and pools | "Where a hit lands" below | wiki, Hit Locations |
| Attack time | the weapon's attack speed (bare hands 4 s) x (1 - 1% per point of speed mod) x the special's delay multiplier, at least 1 s | p. 389, p. 145; wiki, Attack Speed, Unarmed Damage |
| A special's cost | its cost modifiers x the weapon's costs x (1 - stat / 1400): Strength for health, Quickness for action, Focus for mind | p. 389; wiki, Stats |
| Other combat moves' cost | Intimidate, Warcry, Taunt, Berserk, Center of Being, Take Cover and the tumbles: their flat costs (`command_table`) x the same (1 - stat / 1400). Other commands with flat costs (healing, sampling...) don't go through these rules and cost them in full | wiki, Stats |
| Distance | centre to centre, less what bodies larger than a person's reach, less 2 m, as the client measures | target window |
| Range | the weapon's max range + 2 m for the bodies | p. 390, target window |

Weapons carry their ranges in metres as internal attributes
(`combat_range_mid`, `combat_range_max`; migration 007, from
`mmoserverdb/reference/prima_ed/weapons.csv`); weapons without them use
their group's typical ranges.

A novice marksman (+10) with the noob CDEF (-10 at point blank, +30 at 15 m)
hits a standing target with 66 + (10 + 30) / 2 = 86% at 15 m and with
66 + (10 - 10) / 2 = 66% at point blank.

Heavy weapons and lightsabers have mods of their own (`heavy_acid_beam_accuracy`,
`onehandlightsaber_speed`), which take the place of their group's:
`CombatManager::buildWeapon` knows them by the weapon's model. The acid and the
lightning rifle are in the rifles' weapon group, but use no rifle mods.
Grenades are thrown weapons (`thrown_accuracy`, `thrown_speed`; group 1024): "Grenades and heavy weapons".

The interface already carries what the next parts need, and the rules or the
zone don't use yet: the target's level.

### Where a hit lands

The swganh wiki's page Hit Locations (51902) has all of it but the last two
points. Players and creatures hit alike.

- **Any attack** hits one of nine parts of the body by chance:

  | Health 55.3% | Action 32.1% | Mind 12.6% |
  |---|---|---|
  | chest 19.0, hands 10.6, right bracer 8.7, left bracer 8.5, right bicep 4.7, left bicep 3.8 | feet 16.1, legs 16.0 | head 12.6 |

- **80% of the damage** goes to the pool of that part and 10% to each of the other two.
  Rounding loses nothing: one point does 1, five do 3, 1 and 1.
- **Specials aimed at a pool** (Head Shot, Leg Shot, Body Shot...) always hit that
  one, split the same way.
- **Scatter attacks** split the damage evenly over several parts, each found by
  itself; the same one may come twice. Scatter Shot 2, One-Hand Scatter Hit 2 and Unarmed
  Combo 2 hit three; the first level of each hits two (the wiki's pages of the six moves,
  read 23 December 2026; for Scatter Shot 1 also "Carbineer Specials Info",
  TAfirehawk, 23 September 2004). `command_table.hit_parts`, migration 147.
  Unarmed Combo is disputed: *An Empire Divided* (pp. 82-83) calls the two "head/body hit" and
  "head/body/leg hit", the client's descriptions say the same, and one player has the first
  on health alone ("Novice Brawler to TKM - A Mini Guide", Kyodor, autumn 2004). The wiki's
  random parts are used for all six.
- **Double Tap and Full Auto Single** are no scatter attacks, for all their bolts: they
  hit one part by chance ("delay and damage mods for all pistol specials",
  djswift2k, 21 September 2004; "Carbineer Specials Info"). For Full Auto Single 1:
  reconstructed.
- **Which part an aimed special hits** decides which piece of armour it meets: the head, the chest
  or the feet ("Swordman PvP guide", Noc-turnal, 8 July 2004: "headhits always hit's the head,
  body hit's the chest and leg hits some reason hit's the boots or (legging for
  trandoshan)"). Not done: the legs of who can't wear boots.
- **The pool that takes the most** (of equal ones, the first hit) is the one that bleeds or burns
  ("Bleeding and fire" below). Reconstructed.

Lairs and debris have one pool and no body.

### Block, dodge and counterattack

A second roll once an attack has hit (`rules.DefenseOf`). From the swganh wiki: Secondary
Defenses (51663) and Center of Being (79146).

| The defender holds | A hit is | Skill mod |
|---|---|---|
| pistol, one-handed weapon | dodged: no damage | `dodge` |
| rifle, polearm | blocked: half the damage | `block` |
| carbine, two-handed weapon | countered: no damage, and no blow back | `counterattack` |
| nothing, vibroknucklers | any of the three, a third each (reconstructed) | `unarmed_passive_defense` ("Defensive Acuity") |

- **The chance** is 0.21% a point, the skill counted up to 125, so at most 26%. Center of Being
  adds its strength on top at the same rate, for bare hands and melee weapons: a Master
  Fencer has 22% (105 dodge), 46% with it.
- **Only the weapon held counts:** a fencer with a rifle dodges nothing. The skills
  of two professions with the same defence add up.
- **States land all the same** ("Dodge/counterattack: will prevent 100% of dmg but status
  attacks will still come trough", wiki, Secondary Defenses 1 (Source), 51388), and so do
  bleeding and fire ("These defenses do not block state effects, bleeds", 51663): a dodged or
  countered hit bleeds as often and as much as if it had landed. Wounds and
  battle fatigue it doesn't leave (reconstructed).
- **The intimidated** have none of the three (wiki, Intimidate 1).
- **A block** takes its half before the armour does.
- **Creatures and NPCs** have no such skills, so only players defend like this. Lightsabers
  and heavy weapons give none; lightsabers hold off shots with `saber_block` instead (`docs/JEDI.md`).
- **To the clients:** the one CombatAction has the real result (0 miss, 1 hit, 2 block, 3
  dodge, 5 counterattack), from which they pick the defender's move; then the text over the
  head and the `_block`, `_evade` or `_counter` line. Its number, in the lines that have
  one ("You use Body Shot on ... for N points of damage, but he evades it."), is what
  a dodged or countered hit would have done, and what a blocked one does before the armour.
  The client's files don't have a move for all of them, then only the text shows. There are
  moves for a pistol's dodge of shots and creatures, and against people's blows for the
  dodge of one-handed weapons, the block of polearms and all three of bare hands; none for
  the block and counterattack of rifles, carbines and two-handed weapons.
- **Players disagreed** about Defensive Acuity: the wiki's guides say it "does nothing", its
  Center of Being page saw about 22% with Center of Being running. Used as the client
  describes it: "improves your chances of reacting to a succesful hit with a dodge,
  counterattack or block".
- **Food:** what is eaten for "dodge" (Air Cake, Pikatta Pie) makes attacks miss instead, for
  everyone, whatever they hold (notes, 17 March 2004; wiki, Secondary Defenses 3 (Source),
  51401): it counts with `melee_defense` and `ranged_defense`, also for who has neither
  (`CombatManager::buildSide`, `rules.HitChance`). Vayerbok adds to `block`, also for who
  hasn't learned it. What food adds goes beyond the limit of 125 ("on top of the ... cap":
  Chef FAQ 3). All food: `docs/FOOD.md`.

### Swings

A default melee attack is one of the client's `attack_high`, `attack_mid` and `attack_low` moves
(`CombatManager::getDefaultAttackAnimation`): high on the head, low on the legs and feet, mid on
the rest, and any of them for one that does no damage; with bare hands not low, whose sweeps take
three seconds. `_medium`, a harder shake for the target, if the hit takes a tenth of the pool.
Only moves that every weapon and body in the client's files has, with their sounds. Which the
original took isn't known: reconstructed. Humanoid NPCs swing the same way.

### Worn armour

From "The Complete Guide to Armor and Armorcrafting" (JaatoWaals, 6 April 2004;
www.swglostera.com/jedi-archives), whose worked examples are unit tests; the
guide's p. 388 and pp. 394-395 say the same in short.

- **Only the piece on the part that is hit counts** (`CombatManager`, `wornArmor`).
  A piece covers what its slots in the client's data cover (`Common/WornArmor.h`; the
  slots since migration 151): an Ubese jacket also both upper arms, a Wookiee's chest
  plate also those and the head, chitin, R.I.S. and Mabari gloves the forearms, unless
  a bracer is worn there. Belts, bandoliers, the marine backpack and the Ubese shirt
  protect from nothing.
- **Three lists**, as examining shows them (`cat_armor_*` attributes): a special protection
  takes the place of the effectiveness for its damage type; what the piece is vulnerable
  to goes through, and the weapon's rating doesn't count either. Creatures' armour
  works the same.
- **Players' armour is light** (rating 1). So an unrated weapon does half, less the
  effectiveness: 100 points on 40% leave 30. One rated light leaves 60, medium 75.
- **Values** (migration 150): *An Empire Divided*, p. 394, for the suits there; the
  vulnerabilities of the others from the swganh wiki (Armor Resistances, oldid 32229),
  their numbers reconstructed. The Stormtrooper and Mandalorian suits and Tantel follow
  players of 2003 and 2004 where they and the book differ. All is vulnerable to lightsabers.
- **Crafted pieces** have their own (`CraftingSession::_applyCraftedArmor`): the
  crafted effectiveness, for the special protections the special one, at most 80%;
  integrity becomes the condition. Experimenting makes the encumbrances smaller now.
- **The log** shows the damage before the armour, to everybody; the wearer then reads
  "Your ... armor prevented N points of damage." for each piece. The number over the head is
  what gets through.
- **Encumbrance** (KNOWN_ISSUES #124; the same guide, and its worked suit as a unit test): the
  sum over all pieces of its health part is off Strength and Constitution, of its action part
  off Quickness and Stamina, of its mind part off Focus and Willpower. Never off health, action
  and mind themselves. So specials cost more and the pools fill up slower,
  but always a little: less than a point a second adds up (`common::RegeneratedPoints`).
  A piece that would bring one of the six below 1 can't be worn; buffs and wounds count for
  that. Whoever has it on when his buff ends keeps it on, with one point left, but can't put it
  on again. Only crafted pieces have numbers here, ready-made ones "-".
- **Slicing** makes a piece lighter or its effectiveness better: `docs/SLICING.md`.

Not done: wear, shield generators. What segments and layers would add to a crafted suit is missing: the
crafting data has no links for it. Weapons without a damage type in the data (some quest
and loot weapons, `cat_wpn_damage.wpn_damage_type`) go through all armour, but they have no
damage there either.

### Bleeding and fire

Since Dec 2026 (KNOWN_ISSUES #96). Which special does it, how much and how long is in `command_table`
(`bleed_percent`, `bleed_duration`, `bleed_parts`, `fire_percent`, `fire_duration`; migration 157), the
rest in `rules.cs` (`Lasting`). From there on it is damage over time like any other (`LastingManager`; docs/MEDICINE.md, "Damage over time").

| | Each tick | How often | Where |
|---|---|---|---|
| Health, Action, Mind Shot 1; One-Hand Health, Two-Hand Mind, Polearm Action Hit 1 | 20% of the hit | every 20 s, 6 times | the pool the move aims at |
| the second level of each | 20% | every 20 s, 9 times | the same |
| Bleeding Shot, Saber Slash 1 (2) | 20%, in three thirds | every 20 s, 6 (9) times | each third in a pool found by chance |
| any other hit, 5% of them | 1 point | every 20 s, 6 times | the pool that takes the most |
| Torso Shot | 60% | every 10 s, 6 times | health |
| Flame Single and Flame Cone 1 and 2 | 10% | every 10 s, 6 times | health |

- **No tick kills or incapacitates:** it leaves 1 point (notes, 13 November 2003).
- **The hit is what got through the armour**, for flamethrowers what it was before.
- **One in twenty** is resisted; the attacker reads "... resists the effects!".
- **From the same attacker** a target has at most one bleeding for each pool and one fire (notes, 17 March 2004).
  A weaker one changes nothing, one as strong or stronger takes its place and begins anew. Those of different
  attackers add up.
- **Each tick wounds, too:** bleeding strength or constitution (quickness or stamina, focus or willpower), 1 point
  or more; fire its pool, by 2% of the hit, and 1% more of that for each point of battle fatigue, also when the tick
  has left only a point in it. Fire also leaves
  battle fatigue, 7.5% of the tick.
- **It ends** when its time is up and with death, not with incapacitation or leaving the zone (docs/MEDICINE.md). Water puts a fire out ("submerse
  a player avatar in a static body of water", notes, 17 March 2004); a bridge over water does as well, since
  the zone only knows where water is, not how high. Doctors have fire blankets. First Aid takes three times the medic's injury treatment off
  the ticks, the strongest first (notes, 13 November 2003).
- **Who doesn't bleed:** droids and vehicles (notes, 17 March 2004); lairs and turrets neither bleed nor burn.
- **Experience** and the loot go by what the ticks do as well (notes, 11 February 2004).
- **The states** "bleeding" and "on fire" show as long as any of it is left, with the client's texts (`dot_message`).

What each number rests on (the wiki's pages were read 24 December 2026):

| | Source | How sure |
|---|---|---|
| Bleeding 20% a tick | wiki, Bleeds; "ticks at 1/5 strength of hit" ("Pikeman Special Attack Damage and Delay Modifiers", 26 June 2004) | two that agree |
| every 20 s, 6 and 9 times | "Mindshots 101" (WayneInAustin) and three later posts, for Mind Shot (wiki, Mind Shot II 1 to 5 (Source)) | sure for Mind Shot, the others by the wiki's pages |
| of the damage after the armour | Sotaudi, 16 June 2004 (Mind Shot II 3 (Source)) | one player, after the change |
| the thirds of Bleeding Shot | wiki, Bleeding Shot 2 and 3 (Source); its time: reconstructed | players' impression. An older test had 33% on the mind |
| Saber Slash like it | "it bleeds all HAM pools" (JustG, 12 June 2004) | one post; the 20% and the times are reconstructed. The wiki's pages have 25 and 50% on the mind but say that nothing is known |
| Saber Throw 1 and 3 don't bleed | the client's descriptions don't mention it | the wiki has it with "no information" |
| Torso Shot 60%, every 10 s | ten measured tests (wiki, Bounty Hunter 9 (Source)) | sure |
| Torso Shot 60 s | the same tests saw four ticks of a single shot and six after three shots | the wiki's page has 30 s |
| Flamethrower 10%, 50 or 60 s, before the armour, wounds 2% | "All you want to know about Commando specials" (Zhorx, August 2004) | measured by one player. Another has 20%, after the armour (Hellshot, 27 April 2004) |
| 1% more wounds for each point of battle fatigue | the same: "my guess" | a guess; a reply says the damage grows as well: not done. Torso Shot's ticks grew by about 1% each in the tests: not done |
| battle fatigue 7.5% | wiki, Fire Dots, taken over from the diseases | a guess |
| the wounds of bleeding | that there are: wiki, Bleeds, and the client ("can wreak havoc with a target's Health pool drain and regeneration rates"). How many: "it will be assumed" (wiki, Wounds) | the amount is a guess |
| 5% of ordinary hits bleed 1 point | wiki, Bleeds ("thought to be around 5%", "probably lasts 120 seconds"); players knew it of Head Shot 3 and Conceal Shot | that it happens is sure, how often a guess. For creatures' hits: reconstructed |
| 5% resisted | wiki, Dot Application Chance | for the specials reconstructed: nobody has their chance |

**Food** (`docs/FOOD.md`): Blood Chowder keeps so many percent of the bleedings from taking hold, Trimpian makes the hit and
so its fire smaller, Dustcrepe shortens what is left of everything that hurts over time.

**Weapons with poison, disease or fire** of their own: docs/LOOT.md, "Damage over time on weapons".

Not done: the resistances of clothes (nothing here has them), creatures'
Open Wounds, weapons that bleed by themselves (Enhanced E11 Carbine, Modified Republic Blaster and a few more
quest weapons).

### Wounds and battle fatigue

- **A hit wounds** with the weapon's wound chance (p. 389; `cat_wpn_damage.wpn_wound_chance`, bare hands and
  creatures 8%, the vibroknuckler's, p. 390), and with at least 5% ("one guess": wiki, Wounds).
- **Three wounds of one point**, each in a pool by chance, and each with one point of battle fatigue, whatever the
  hit did: so it is in nearly all combat logs of the wiki's pages Wounds and Battle Fatigue. A few of them have
  larger ones (3 and 4 points), which nobody could explain: not done.
- **The log** has the client's two lines for each, "You have been wounded for 1 points." and "You have taken 1 in battle
  fatigue."
- **A wound** lowers the most the pool can have and never heals by itself (p. 86).
- Many wounds come from fire and cloning now, and few from ordinary hits.

### Time on the ground

A player whose health, action or mind reaches 0 lies there for half the time the pool needs to regenerate from what
the hit took too much, back to 1 (`rules.Incap`, `Ham::secondsToRecover`): with 400 constitution a hit for 100 too much
is 21 s. At least 5 s, at most 50. If several pools are empty the longest counts. He gets up with 1 point. He reads
"You have become incapacitated." and sees the client's own timer.

- That it goes by this: wiki, Incapacitation, "appears to be", and four players (Incapacitation 2 and 4 (Source)).
- Half of it since the notes of 10 February 2005 ("Decreased Incapacitation Time by 50%").
- At most 99 s before that: "no incap goes over 99 or so seconds" (TheNymon, November 2004). That the limit was halved as
  well, and the least: reconstructed.
- The regeneration counted here is the wiki's for who stands (Stats): six tenths of the server's own (`constitution / 100` a second,
  `Player_Health_RegenDivider`), which stays as it is for everything else.
- Medicine and Heal Mind get him up at once, when all three pools are above 0 (docs/MEDICINE.md).
- The third time within ten minutes still kills (p. 85), and a deathblow at any time: a player's from at most
  16 m, as in the client's command table.

### Death and cloning

What a clone costs is in `rules.Clone`; `PlayerObject::payForDeath` does it, once for each death, the same whether the
player chooses a facility, waits until the ten minutes are over, or leaves the zone dead.

| Killed by | Wounds and battle fatigue | Things that aren't insured | Insured things |
|---|---|---|---|
| a creature, an NPC, anything | 100 of health, action and mind each, 100 battle fatigue | lose 5% of their whole condition | lose 1%, and the insurance is gone |
| the other side of the civil war, players and NPCs | the same | 5% | nothing, and stay insured |
| a player in a duel | the same | nothing | nothing, and stay insured |
| anybody, a new player's first deaths (three) | none | nothing | nothing, and stay insured |

- **At the facility with his stored clone data** he gets no wounds and no battle fatigue, but keeps those he has.
- **What wears out:** clothes, armour, and survey and crafting tools, worn, carried or in a bag. Weapons, instruments,
  resources and what is in a factory's crate don't. Only what wears out can be insured (`Inventory::wearsOut`).
- **Nothing is destroyed:** at least 1 point is left.
- **The player reads** what lost condition in a window after waking up.
- **The third incapacitation** counts as killed by whoever hit him last.
- **The condition** is in `items.maxCondition` and `items.damage`, and for most things also in the attribute `condition`,
  which wins when the two differ, since crafting writes it (`TangibleObject::readCondition`). The template's "###/###" stands
  for the object's own. Whoever changes a condition calls `setConditionIncDB`, which writes both.

What it rests on:

| | Source | How sure |
|---|---|---|
| 5%, 1%, and 0% for insured things in a faction death | the client's help ("When you die, certain items in your inventory take 5% damage. Insuring an item will reduce this to 1% damage (or 0% if you suffer a Faction death)"); notes of 13 November 2003 | sure |
| insured things stay insured after a faction death | the client's help; notes of 11 February 2004 | sure |
| of the whole condition, not of what is left | wiki, Insurance ("1000/1000 ... 950/1000 ... 900/1000") | sure |
| clothes, armour, tools, also in bags, not weapons | wiki, Insurance ("Items in backpacks and containers on the character will also decay") | sure |
| 100 wounds and 100 battle fatigue | wiki, Cloning | one page |
| wounds stay at the stored facility | the client's help ("you will also retain all of your wounds") | sure |
| factional NPCs like the other side's players | wiki, Insurance | one page |
| no wear in a duel, insured or not; at least 1 point left | ours | reconstructed |

Not done: starting items never wore out (wiki, Insurance, and the client's manual), but the data doesn't say which they
are; what a bad condition does (armour under 50% protects less), wear by use, and repairs.

### Weapon certificates

Most weapons have to be learned: a skill box teaches their certificate. A player who
holds one without it (Dec 2026; KNOWN_ISSUES #95; the swganh wiki's page Weapon
Certifications, where no other source is named):

- does **1% of the damage** ("probably 99%" less; `rules.cs`, `UncertifiedDamage`), at least 1 a
  hit, and leaves no wounds and no bleeding. To hit and the attack's time stay as they are:
  *An Empire Divided* has an accuracy penalty (p. 67), the 2004 guide "severe damage penalties"
  (p. 41). The specials' costs don't matter, for
- **none of the specials** work: "You do not know how to use that ability with your current
  weapon." (`cbt_spam:no_ability`). The fight goes on. Aim, Take Cover, Berserk, Center of Being,
  Intimidate, Warcry, Taunt and the tumbles aren't the weapon's and work with any;
- reads "You lack the necessary skills to use this weapon properly. Damage with this weapon will
  be greatly reduced." (`combat_effects:no_proficiency`) when taking it in hand, and "Certified: No"
  when examining it, in the bazaar too. "Yes" or "No" is ours; the client's own word isn't known.

It counts from the moment the box is learned or given up. Creatures and NPCs know their weapons.

**Which skill teaches which weapon** is the table `weapon_certificates` (migration 156). A weapon
that isn't in it works for everybody, so what isn't known takes nothing from anybody.

| Weapons | Where from |
|---|---|
| 65 with a certificate of their own in the client | the certificate has the weapon's name (`cmd_n`, `cmd_d`, "This certification allows you to wield a T21 Rifle."), the client's `skill/skills.iff` the skill |
| the lightsabers of generations 1 to 4 and the training ones, whatever the hilt | the same, one-handed, two-handed and polearm |
| DE-10 Pistol, Geonosian Sonic Blaster, Berserker Rifle, Tenloss DXR-6 Disruptor, Nightsister Energy Lance, Black Sun Executioner's Hack | their descriptions in the client name the box ("This weapon requires Pistol Techniques II to use.") |

Not in it, for everybody:

- **Every species is born with them** (the client's species skills): the CDEF weapons, stone and
  survival knife, heavy axe, wood staff, the C12 grenade. The bowcaster is born with Wookiees only
  and is in the table for them.
- **Starter and tutorial weapons**: those with `_noob` in their name.
- **Nobody teaches it**: the beam rifle, whose certificate no skill has. The wiki says so too.
- **Quest rewards** work for everybody, on purpose. For five the client names a box:
  Enhanced E11 Carbine (Carbines II), Modified Republic Blaster (Pistols III), Jagged Vibroblade
  (One-Handed II), Gamorrean Battleaxe and Grooved Two-handed Sword (Two-Handed II). A row for each in the
  table would do it. The other quest weapons, without such a word: Featherweight FWG5, the
  Lithitanium Carbine and Rifle, the Black Metal Gaderiffi Baton, the Savage Blackmetal Mace.
  Nym's Slug-thrower and the Rantok came from quests as well, but have certificates of their own,
  so they are in the table. No quest on this server gives a weapon yet.
- **Unknown**: Corsec CDEF Carbine, CDEF Pistol and Scout Blaster, the black DH17 Carbine, Nyax and
  Curved Nyax Sword, Donkuwah and Janta Knife, Janta Staff, Nightsister Lance, Blacksun Razor
  Knuckler, Ewok Crossbow, Zicx-bug Bomb, the poison grenade, the mines, lightsabers of the fifth
  generation and those without one. The wiki has a guess for some.

## States

What a special or a brawler move can do to its target, and what it does then.
Sources as above; "notes" are the publishes' notes on the wiki.

| | What it does | How long |
|---|---|---|
| Stunned | does 10% less damage, is hit 50 more | the command table's |
| Blinded | hits 50 less | the command table's |
| Intimidated | does two thirds less damage; half of its melee, ranged and state defences are left | Intimidate 1 30 s, Intimidate 2 120 s |
| Dizzy | falls with 60% (reconstructed) when it changes its posture itself: also getting up, and with Dive, Roll and Kip Up Shot | the command table's |
| Knocked down | a player's attacks and specials wait 5 s, but it can stand up at once; a creature lies for 5 s | until it stands up |
| Posture down, up | one posture lower or higher; a player can change it back at once, a creature gets up after 5 s | |
| Delayed | nothing of the command queue is done, not even standing up; walking is. A creature doesn't strike | Warcry 1 10 s, Warcry 2 20 s, both until the target takes damage (notes, 17 March 2004); Panic Shot 10 s; Strafe Shot 10 s, only on a target in cover, which it loses |

- **Landing one takes two rolls** (`rules.Lands`): it has to get past the
  defence against it, 1% a point and at most 95, and then the attack's own
  chance decides. There is no defence against delays. The wiki says that
  targets of a higher level resist more, but not how much: not done.
- **Rests:** 30 s without a second knockdown, without a second posture change
  and without a second delay, each by itself (notes, 4 September 2003;
  `rules.EffectRest`).
- **Machines** (`creature_bodies.machine`, migration 143, from the species in
  the client's templates): droids can't be stunned, blinded, dizzy, intimidated
  or delayed, vehicles and walkers can't be brought to another posture either
  (notes, 17 March 2004). Turrets, like lairs, are attackable objects, which
  take none at all; Intimidate and Taunt on one tell the player it is immune.
- **Creatures on the ground** (`CombatManager::waitsToStand`) don't run after
  anyone or go home; knocked down they don't strike either. When their time
  is up and they are dizzy, they may fall again and try once more 5 s later, till
  the dizziness is over. The time to get up runs in `CombatManager`, whatever
  the creature is doing meanwhile. If standing up is refused it tries again,
  and one that is found lying without a time to get up gets one. Death and leaving the
  world drop all times; a zone starts without any.
- **A player's queue** (`ObjectController::_processCommandQueue`) waits for what
  holds it up, and with a player on the ground for everything that can't be
  done there, also what the player queues while lying
  (`ObjectController::waitsUntilUp`); nothing is thrown out and auto-attack
  stays on. The time spent waiting isn't made up for with faster attacks. After
  a dizzy fall the next try waits for the command's own 2 s (reconstructed).
- **Texts,** all the client's: `combat_effects` `go_*` and `no_*` over the head,
  `cbt_spam` `go_*` and `no_*` in everyone's combat log and their `_single` ones for
  the player, `posture_knocked_down`, `force_posture_change_0` to `2`,
  `dizzy_fall_down`; for the attacker `knockdown_fail`,
  `posture_change_fail`, `combat_delay_resist` and `immune_to_effect`.
- **Refused commands:** a command is refused in any one of the states it denies
  (`command_table.deny_in_states`, as in the client's own table), so no weapon
  specials while berserk. Before, only being in all of them at once counted,
  which never happened.

## Aim, Take Cover and the tumbles

Marksman commands (`CombatManager::handleAim`, `handleTakeCover`,
`handleTumble`; the numbers in `rules.SelfBuff`; Dec 2026). Until then they
took their time and did nothing. Wiki pages without a revision were read on
23 December 2026.

- **Aim** "allows you to give up an attack round" (the client's text): it takes
  as long as an attack with the weapon held, and costs nothing. Up to three
  add up (wiki, Aim). With the Marksman's whole Ranged Support (+30) an aim is
  worth 15% to hit, for a Master Rifleman (+130) 65%. The next ranged attack uses
  it up, hit or miss, also auto-attack, with all targets of an area or cone. A
  developer's answer of the time has it last "for three shots" (wiki, Aim 2
  (Source)); the client's text and the wiki's page say the next one. Unused it ends
  after 30 s (reconstructed). It needs a ranged weapon, and counts only with the
  one aimed with (reconstructed; aiming with a fast pistol for a slow rifle).
- **Take Cover** costs 125 action, less for Quickness, and takes 4 s (the
  client's table). The chance is 50% + 0.6 a point of `take_cover`, at most 98:
  98 for a Master Rifleman (+80), as a reader of the "Rifleman FAQ v1.93"
  (Waste93, July 2004) saw it since Publish 8; the rest is reconstructed. Who
  succeeds lies down ("will automatically drop you to prone", Mannon in "Sleek's Super
  Did you know?", July 2003) and is in cover until it takes a posture (also
  `/prone` again), is strafed, knocked down or incapacitated. Shooting doesn't end
  it, except with specials that end in a posture (Dive Shot).
- **Moving in cover** takes the Sneak skill (Rifleman, Concealment III); with it the
  player can crawl. Without it the client gets the speed 0, as when kneeling,
  and who gets 3 m away all the same (reconstructed) loses the cover, with the
  client's `sneak_fail`. In the original such a player couldn't make peace
  either (wiki, Sneak; Mannon calls it a bug): not done.
- **Surprise Shot** is refused outside of cover, with its description from the
  client, and leaves the cover as it is (notes, 4 September 2003).
- **Tumbles** cost 25 health and 200 action, less for Strength and Quickness, take 3 s and
  end in their posture, from any of the three, dizzy fall included. To kneeling and to
  prone "will attack while rolling" (the client's text): one plain shot, if the
  target is one the player may fight, in range and not too close; else, and to
  standing, only the roll. So one with an attackable creature targeted starts a
  fight. How strong the shot was isn't known: reconstructed.
- **Tumbling** makes harder to hit for 2 s, or until the next change of
  posture; the zone looks once a second, so it can be 3. Shots and blows alike:
  "Increases defense modifiers" (developer's answer, same page); the wiki's
  Marksman page says ranged defence. While it lasts the client's own command
  table refuses specials, but not plain attacks and Aim. It may have been longer:
  "you have to wait 10 seconds before you can attack" (BrerLapin in the "Novice
  Rifleman FAQ", 2004).
- **Point blank:** a prone player's shot at somebody within 3 m is
  refused with the client's `prone_ranged_too_close`; the fight goes on and
  auto-attack tries again every second. Roll Shot, Kip Up Shot and Tumble to
  Kneeling, which get the attacker up, are not refused (reconstructed).
- **Creatures** and NPCs use none of this.

Logged as `Aim by ...`, `Take cover by ...` and `Tumble by ...`.

## Terrain negotiation and Burst Run

What the scouts' movement skills do (`Common/MovementSkills.h`; the client's texts for the skill mods, `stat_d`).
A player's own skill and that of his group's leader add up; more than 100 is wasted.

**Terrain negotiation** (`slope_move`, `group_slope_move`):

| Skill | Straight uphill | Prone |
|---|---|---|
| 0 | 1.25% of his speed (the client's player template) | 1 m/s |
| 20 (Exploration I) | 41% | 1 m/s |
| 50 (Master Scout) | all of it | 1 m/s |
| 75 | all of it | 3.4 m/s |
| 100 | all of it | as fast as he runs |

- "From 0 to 50, this skill increases the player's ability to move up slopes quickly. From 50 to 100, this skill
  increases the player's ability to move fast while prone." That both grow evenly: reconstructed.
- The client works out the speed for a slope from the share it is sent; on the flat and downhill nothing changes.
- Who is mounted moves by the mount's own template.

**Burst Run** costs 330 health and 170 action (`command_table`; our own values), less the percentage of
`burst_run` and `group_burst_run`: "a direct percentage decrease to the cost". Half at Master Scout, nothing at 100.

**The leader's part** counts for everybody in the group, himself too, on whatever planet he is (players' guides of
2004: the distance doesn't matter). The ChatServer tells the zones who leads. A skill the leader learns or gives up
on another planet counts once the group has another leader or the member comes to another planet.

**Food:** Travel Biscuits add to terrain negotiation. K-18 Rations and Parwan Nutricake start Burst Run at once, for less, and
shorten the rest (`docs/FOOD.md`).

Not done: clothes that add to these; `/retreat`.

## What clothes add

Since Dec 2026 clothes, armor and weapons can have skill mods (`docs/LOOT.md`, "Skill mods"): at most 25 of each, from everything worn and held together. To these
rules they are like learned ones, so the limits hold for both together, and only food goes beyond (`Capped` in rules.cs). Nothing in the rules was changed for it but that bleeding and
fire of combat moves now ask for `resistance_bleeding` and `resistance_fire` (reconstructed: 25 stop one in eight), which nobody had before.

The best set there could be, 25 in everything, on masters with their own skills only and with the best food for it:

| | Without | With 25 | And food (12; Thakitillo 50) | Limit |
|---|---|---|---|---|
| Melee, ranged defense, Fencer and Teras Kasi (141, 119) | 125, 119 | 125, 125 | 137, 137 | 125 without food |
| the same, Rifleman (42, 87): attacks hit less often by | - | 12.5 points | 18.5 points | the same |
| Dodge, block, counterattack, Fencer, Pikeman, Swordsman (105-115) | 22-24% | 26% | block 29% | 125 without food |
| the same with nothing learned, holding the right weapon | 0 | 5% | block 8% | |
| Knockdown, Pistoleer (50) | 50% | 75% | 95% | 95% |
| Accuracy | | 12.5 points more hits | - | 95% in all |
| Aim, three times | | up to 75 points for `aim` and the weapon's own together | - | 95% in all |
| Bare hands, Teras Kasi (260-270) | | 285-295, 9% more | 297-307 | none |
| Intimidate 2, Warcry 2, Master Brawler | 60% | 85% | - | 95% |
| Berserk 2, Master Brawler | 75 more damage in 60% of the time | the same 75 in 35% of the time; he himself is hit 25 points more often | - | 1 second |
| Healing, wounds, Master Doctor | x 2.0 | x 2.25 | x 2.37 | none |

**Speed is where it does most.** The seconds are the weapon's x (1 - skill / 100) x the special's own, never under one:

| | Skill | Plain attack | Special with 2 x the delay |
|---|---|---|---|
| Rifleman, Fencer, Teras Kasi, any weapon to 5 s | 95-120 | 1.0 s with and without | 1.0 s with and without |
| Pistoleer, 3.5 s | 79 | 1.0 with and without | 1.5 -> 1.0 s |
| Swordsman, 6.5 s; Pikeman, 5 s | 80 | 1.3 -> 1.0 s; 1.0 s | 2.6 -> 1.0 s; 2.0 -> 1.0 s |
| Carbineer, 4.6 s | 65 | 1.6 -> 1.0 s | 3.2 -> 1.0 s |
| Marksman with four rifle boxes, 5.25 s | 30 | 3.7 -> 2.4 s | 7.4 -> 4.7 s |

So 25 of carbine, two-hand or polearm speed makes a master's specials two to three and a half times as frequent, and he does what riflemen, fencers and Teras Kasi do without any. Players of the time wrote the same:
"somewhere between +96 to +99 would cap out virtually any weapon". It costs him two attachments of 12 or 13, the best that the strongest humanoids here usually have. Whoever finds it too much sets the `weight` of the
seven `_speed` mods in `loot_mods` to 0, or `mods_most` lower. A looted stim gives 10 more of one for 5 minutes (docs/FOOD.md, "Stims").

**Open:** two sources of the time say that attachments went *over* the 125 of defences, dodge, block and counterattack, as food does ("SEAs, food, and squad leader bonuses all stack on top of that": guide
to attachments, 15 January 2005; the swganh wiki's Food and Skill Buff Effects: "this value up to 150"). Here they don't, the careful reading. The difference is 12.5 points of the chance to be hit and 5% dodged, for those
who have 125 learned.

## Creatures' special attacks

467 kinds of creature stun, blind, knock down, poison... now and then
(`NpcManager::_chooseSpecial`, `rules.SpecialOf`; Dec 2026). Up to two each, from
the guides' creature tables: `spec_atk_1` and `spec_atk_2`, which the examine
window shows too.

| In the data | The client's name | Kinds | What it does |
|---|---|---|---|
| Stun Attack | Stunning Strike | 189 | stunned, 30 s |
| Dizzy Attack | Dizzy Strike | 113 | dizzy, 30 s |
| Intimidation Attack | Intimidation | 104 | intimidated, 30 s |
| Posture Down Attack | Crippling Strike | 104 | one posture lower |
| Blind Attack | Blinding Strike | 80 | blinded, 30 s |
| Knockdown Attack | Knockdown | 52 | knocked down |
| Mild Poison Attack, Mild Poison | Mild Poison | 14 | 60 of health every 20 s, for 2 minutes; potency 50 |
| Medium Poison | Medium Poison | 4 | 90; 100 |
| Strong Poison | Strong Poison | 2 | 110; 150 |
| Mild Disease Attack, Mild Disease | Mild Disease | 11 | 1 damage and 1 wound every 40 s where the attack hit, for an hour; potency 50 |

- **How often:** one attack in five, instead of a plain one. It hits and hurts like a plain
  one; if it hits, the effect needs the two rolls of the players' states:
  past the target's defence, and then 50%. All three numbers and the 30 s are
  reconstructed. The wiki has a page for each attack ("Blinding Strike" and the
  others, read December 2026): one target, no chance and no time.
- **Riders** come off the mount when they are knocked down or brought to their knees.
- **None is wasted:** poison and disease on who never suffers from them, effects the target is under already, had less than 30 s ago
  (knockdown, posture) or never takes (droids, lairs, a CSR in god mode) are not
  tried (`CombatManager::futileEffects`). With two, the creature uses the other one, else
  a plain attack.
- **What the client shows:** the attack's name over the creature (`combat_effects`; the
  colour is reconstructed), hit or miss, and `creature_attack_special_1` or
  `_2` as its move; then the effect's own texts ("States"). The combat log has the
  creature's usual line: the client has none for these attacks.
- **Silent specials:** the files of some bodies have no attack sound for these moves: krayts
  and kimogilas, rancors and grauls, veermoks, gurks, hanadaks and mamiens, tauntauns,
  blurrgs and kwis, nunas and pharples, rontos, bolle bols and pikets, mereks and
  klikniks, mynocks and fynocks, butterflies, flewts and spineflaps.
  `creature_attack_medium` moves like special 1 and is not used for that reason.
- **Who has them:** only creatures, also as a lair's defenders, bosses and in a battle
  against each other. The guides give none to people, droids or faction NPCs.
  One that gets a row would use it, with its weapon's usual move. Turrets don't
  fight yet. Pets use them when they are told to (`docs/PETS.md`).
- **The tutorial** has none at all, whatever the data says.
- **Poisons and diseases** (`rules.CreaturePoisons`; KNOWN_ISSUES #113) don't need the 50%: a hit
  poisons unless the target resists, which is a matter of the potency (docs/MEDICINE.md, "Against
  poison and disease"); without any protection 95%. Poisons of different
  creatures add up, one from each. 31 kinds have one, 8 of them nothing else, all but one (level 55) from level 6 to 18. The numbers
  are the wiki's, the potencies and the hour its proposals. Medium and Strong Disease (2 and 3, two and three hours) are in
  the rules, but no creature has them.
- **On everyone around:** the client also has names for such attacks (Force Strike, Area Combo, Open Wounds,
  Plague Strike, Poison Spray); no creature in the guides has one.
- **Not used either:** the ranged attack that the 2003 guide gives 82 kinds
  (`ranged_attack` in `prima_ed/creatures.csv`). It is not in the database.

How long a creature lasts against plain attacks that never stop (4,000 fights
with the rules, Dec 2026; its regeneration, wounds and bleeding count, its
attacks don't), before these rules and with them:

| | lesser desert womp rat, level 5 (140-170 a pool) | mountain dewback, level 20 (1425-2375) |
|---|---|---|
| no training, bare hands | 14 s, now 174 s | 4 min, now never |
| Novice Marksman, noob CDEF, 15 m | 17 s, now 12 s | 5.4 min, now 3.5 min |
| the same at point blank | 35 s, now 17 s | 13 min, now 4.9 min |
| Novice Brawler, bare hands | 11 s, now 44 s | 3.2 min, now 15 min |
| Master Marksman, noob CDEF, 15 m | 12 s, now 7 s | 3.4 min, now 2.2 min |
| Master Brawler, bare hands | 5 s, now 7 s | 1.3 min, now 2.2 min |

What spreading the damage did, for masters of a profession without tapes and buffs (same way
of counting; health / action / mind taken by the time it dies):

| | mountain dewback, level 20 | bull rancor, level 60 (5025-8375) |
|---|---|---|
| Rifleman, laser rifle at 60 m, plain shots | 15 s, now 17 s: 1845 / 1268 / 733 | 58 s, now 67 s: 7073 / 4797 / 2770 |
| the same, Head Shot 3 | 3.5 s, now 4.5 s: 279 / 279 / 1897 | 14 s, now 17 s: 890 / 890 / 6819 |
| Swordsman, scythe, plain hits | 22 s, now 25 s: 1885 / 1299 / 754 | 85 s, now 97 s: 7355 / 4995 / 2892 |
| the same, Two-Hand Head Hit 3 | 7.8 s, now 10 s: 274 / 274 / 1923 | 31 s, now 39 s: 877 / 877 / 6971 |
| Carbineer, elite carbine, Scatter Shot 2 | 9 s, now 19 s: 1879 / 1333 / 794 | 37 s, now 79 s: 7217 / 4922 / 2825 |

## Experience

Who did how much is kept by player and weapon type
(`common::DamageShares`, filled by `NPCObject::creditDamage` from
`CombatManager::applyDamage` and the bleeding), and paid out at the death.

- **Share:** what a player gets is `creature_xp` x their damage / all the
  damage done, in a group or not, and for each weapon by the damage done with
  it: "The percentage of damage done to the creature is reflected in the
  percentage of the experienced received. This allows for grouped and
  ungrouped players to share experience from the same targets" (swganh
  wiki, "Experience (Game Mechanics)", read 23 December 2026).
- **What counts:** only the hit points really taken, so nothing for the part of
  the last blow that is too much. Bleeding counts for whoever made the wound
  (Publish 6 notes, 11 February 2004: "XP rewards in combat now correctly
  reflect amount of damage that was done by dots"). When a weaker wound only
  makes a bleed last longer, whoever made it gets the time it adds
  (reconstructed). Damage by creatures and NPCs counts and earns nobody
  anything.
- **Healed damage** (reconstructed): what the creature has regenerated, or
  what its creatures mended of a lair, is taken off everybody's damage alike.
  Fully healed, it has forgotten who hit it before.
- **Who gets it:** players connected, not dead and within 80 m ("Upped combat xp
  grant range to 80m", Publish 3 notes, 8 October 2003). The others' share is
  lost, not given to the rest.
- **Groups:** 20% more, and 1% more for each member from the tenth, up to 30%
  (same wiki page: "appears to be"). Players' guides of the time say 25%:
  "Karquile's SWG Hints and Tips v1.0" (Karquile, 3 January 2005), and 1871
  instead of 1497 in "Commando Guide - version 2.0" (Ivoni, 7 September 2003).
  The members on the same planet count, wherever they are: Ivoni advises a
  droid "grouped with you and parked in town", and "FAQ v0.1" for marksmen
  (HydrAG, 15 October 2003) the same. Nothing else changes in a group.
- **Weapon types:** heavy weapons (told by their model, some are in the
  rifles' group) earn Heavy Weapons; lightsabers earn none of their own. So does the
  launcher pistol, which is a pistol in everything else ("initially gave pistol experience, instead of hw weapon
  experience ... fixed about a month or so after launch": History of the Commando profession, 2004). Weapons without a type, such as grenades,
  earn all of it as combat experience, and no tenth on top (wiki; "it's 100%
  combat xp", Ivoni's guide).
- **Combat experience** is a tenth of what the weapon types got (wiki). A lightsaber gives
  Jedi experience instead of a weapon type's, 21% of what the creature gives (`docs/JEDI.md`). A character gets these four types with
  the first kill.
- **Species** (`SkillManager::addExperience`, from the client's
  `datatables/xp/species.iff`), on all experience that is earned: Human 5% on
  everything; Rodian 5% scouting and bounty hunting; Mon Calamari 3%
  structures and armour, 7% squad leading; Bothan 10% scouting; Twi'lek 7%
  dancing, 3% music.
- Caps apply last, to each type on its own: a capped weapon type doesn't
  lower the combat experience.

A womp rat (356), without the species' bonus, weapon + combat experience, when
one of two players does 70% of the damage and the other 30%:

| | Before | Now |
|---|---|---|
| Alone | 356 + 35 | 356 + 35 |
| Two, no group | 356 + 35 and nothing | 249 + 24 and 106 + 10 |
| Two in a group | 178 + 17 each | 299 + 29 and 128 + 12 |

Logged as `Experience for <player> from <creature>: ...`.

## Why a womp rat took 7 minutes

Novice artisan, CDEF pistol (17-35 damage), against a womp rat with 900 in
each pool (Prima p. 184):

| | per second |
|---|---|
| attacks (one per 2 s) | 0.5 |
| hits (67%) | 0.33 |
| damage (average 25.5) | 8.5 |
| on any one pool (a third) | 2.8 |
| creature regen per pool | -1 |
| **net loss per pool** | **about 1.8** |

900 / 1.8 = about 490 s for a pool, a little less for the first of the
three: about 7-8 minutes, as seen. The creature's 90-110 damage, spread the
same way over the player's larger, faster-regenerating pools, roughly
cancels out, so neither side wins quickly.

With the rules and the noob CDEF (50-80, 4 s; new characters since
migration 007), the same novice artisan at 10 m: 66 + 17 / 2 = 74% to hit,
50-80 x 1.5 every 4 s, 18 damage a second, 49% of it on health:
900 / (8.8 - 1) = about 115 s for the womp rat, a level 10 creature. A novice
marksman (+10 accuracy, +5 speed) at 15 m: 86% to hit, about 95 s.

What made it slow before the rules, in order of effect: damage spread over three pools
instead of one; no skill or stat modifiers at all; creature regeneration
during the fight; the flat 2 s cadence (the pistol's own speed, 3.2 s, is
not used, so in that respect players attack faster than they should).

## What is implemented

- The command queue with cooldowns, auto-attack, the Combat and Peace
  states, defender lists, `/peace`.
- Default attacks with any weapon; damage from the weapon's min/max.
- HAM pools, incapacitation, death, clone selection, regeneration with
  posture modifiers. Cloning revives the player with full health, action
  and mind, less wounds (KNOWN_ISSUES #24), and costs wounds and the condition of his
  things ("Death and cloning").
- Wounds and battle fatigue, bleeding and fire ("Wounds and battle fatigue", "Bleeding and fire").
  Logged as `Combat wound ...`, `Bleeding ...` and `Fire ...`; the client shows wounds in the
  character sheet's Wounds column.
- Healing damage, wounds and bleeding: docs/MEDICINE.md. Entertainers heal mind wounds, and in a cantina battle
  fatigue, for their audience and themselves (`EntertainerManager::heal`).
  Wounds never regenerate on their own (p. 86).
- Intimidate, Warcry and Taunt (`rules.MOVES`, `rules.move`;
  `CombatManager::handleBrawlerMove`): each costs its flat HAM from the
  command table, less for the stats (`rules.costs`), and starts the fight as an attack would. Intimidate (15 m,
  the command table's 25% and 40%) intimidates its target, Warcry (everyone
  the brawler may fight within 15 m, 20 m for Warcry 2) delays them, Taunt
  (15 m) makes a creature fight the taunter ("States" above). The chance adds
  the brawler's `intimidate`, `warcry` or `taunt` mod, 5-95%; intimidation has
  to get past the `intimidate_defense` first. The guide describes none
  of the three moves: Warcry's and Taunt's chances and reaches are
  reconstructed (the wiki has a cone of 30 m for both warcries). Each roll is
  logged (`Brawler move ...`), and the client's `intim_*`, `warcry_*` and
  `taunt_*` texts tell everyone around. The brawler shows the
  client's effect for the move (`combat_special_attacker_*`), and so does
  whoever Intimidate or Taunt got to (`combat_special_defender_*`).
- Berserk and Center of Being (`rules.selfBuff`;
  `CombatManager::handleSelfBuff`): self buffs that cost their flat HAM
  from the command table, less for the stats, and run their course before they can be used
  again. Berserk (strength 10, 20 for Berserk 2, plus the `berserk` mod;
  20 s, 30 s for Berserk 2) adds 75 damage to bare hands and melee weapons,
  before the multipliers ("Changed berserk to be a 75 point damage increase
  instead of double base damage": patch notes, 13 August 2003; 1% per point
  of strength until January 2027), and gives a point of to-hit and 1%
  less attack time per point of strength, and attackers a point of to-hit
  against the berserker (p. 46 of the 2004 guide: to hit, speed and damage
  up, defence down; p. 84); it sets the Berserk state. Center of Being
  needs bare hands or a melee weapon: it adds the held group's
  `<group>_center_of_being_efficacy` to the chance to block, dodge or counter
  ("Block, dodge and counterattack") for `center_of_being_duration_<group>`
  seconds (wiki, Center of Being: a Novice Brawler 5 s, a Master Fencer about 30), and only
  with the weapon it was started with. Berserk's other numbers are reconstructed.
  Each use is logged (`Self buff ...`).
- Creatures from the guides' creature tables (migration 011,
  `mmoserverdb/reference/prima_2004/` and `prima_ed/`): level, to-hit,
  damage, XP, the behaviour flags, social group, and meat, hide and bone
  with their quantities. Each spawn rolls its health, action and mind in
  the guide's HAM range. **Killers** (p. 73) deathblow the player they
  incapacitated; other creatures leave them incapacitated. **Pack**
  creatures (p. 73) bring the idle members of their social group within
  45 m into a fight. Neither guide marks the womp rats or the rill
  aggressive, so they no longer attack on sight. Logged as `Creature ...
  deathblows ...` and `... assists its pack against ...`.
- Incapacitation from the combat rules (`rules.Incap`, `rules.IncapWindow`; "Time on the
  ground"): three incaps within 10 minutes kill (p. 85), counted from the first. Without the
  rules, the server's `Player_Incap_Time`, `Player_Incap_Reset` and `Player_Incapacitation`
  settings apply. Each incap is logged (`Player ... incapacitated`). A player gets
  up with 1 point and regenerates from then on; as every hit takes a
  little from all three, a strong one puts them down again wherever it lands.
- Duels between players; death blows in a duel.
- Creature AI (`AttackableCreature::_think`; KNOWN_ISSUES 5j): fight
  back, aggressive creatures attack players within
  `creature_attack_range`, chase within the leash, give up and walk home,
  roam while players are near; `State_Dead` (a dead creature stops
  attacking). Assisting other creatures or the lair is not wired yet.
- XP by share of the damage, per weapon type, with a group's and the
  species' bonus ("Experience"); loot rights by most damage.
- Combat spam, fly text (miss, block, dodge, counter), animations.
- Area and cone specials (migration 012, `tools/reference/special_areas_sql.py`):
  "Area affects all targets within the melee weapon's range. Cone affects
  all targets with the ranged weapon's cone of fire" (p. 75). An area also
  hits every creature the attacker may fight within the weapon's max range
  around the attacker (PointBlankArea1: 12 m); a cone, every one within
  64 m along the line to the target, widening to 15 m at its end (the
  table's size for all ten cones). The extra targets cost and delay
  nothing more; each rolls its own hit. Logged as `Special ... also hit N`.
- Corrections from the client (migration 013,
  `tools/reference/specials_vs_client.py`): where the client's own command
  descriptions (Publish 14, `string/en/cmd_d.stf`) contradict the guide's
  table, the client wins: Two-Hand Area 3 blinds (the table: dizzy), Burst
  Shot 2 and Point Blank Area 2 are areas, and Charge Shot 2 (with a
  knockdown), Wild Shot 2 and the two Multi-Target Shots are cones (the
  table: single targets).
- Area attacks reach the combat code at all: the command table puts them
  in command group 2 (area attack), which the command queue dropped
  without a word, so no area or cone special ever ran. Group 2 now runs as
  an attack. Its commands without an area or cone in our data (Fan Shot,
  the saber spins and Dervish, Two-Hand Sweep 1, One-Hand Blind Hit 1) hit
  their one target until their shapes are added. The flamethrower, acid and
  lightning cones have theirs since migration 142: 64 by 15 m like the
  guide's ten (reconstructed). A cone ends at the weapon's range and is 15 m
  wide there. Those of the flamethrower, the acid rifle and the light lightning cannon end at 16 m (migrations 356 and 359). The
  flamethrower's item is in the flamethrowers' weapon group since migration 142 (it was a rifle, and the flame specials refused it).
- The attacker's end posture (migration 012): Dive Shot leaves the attacker
  prone, Kip Up Shot standing, Roll Shot kneeling (pp. 80-81). The combat
  action carries it: the client picks the dive, the roll or the kip-up by it
  (one action for all three, `fire_acrobatic`).
- Every special plays its move (migration 142): `animationcrc` is the checksum
  of an action's name in the client's `combat/combat_manager.iff`; with 0 or a
  name that isn't in there nothing moves. Reconstructed: which of the client's
  four lightsaber combos each saber move plays, Surprise Shot (Sniper Shot's)
  and the acid cones (the acid rifle's stream: the client has no acid cone).
- Specials' HAM costs: their cost modifiers x the weapon's attack costs
  (`rules.costs`), charged when the special is used; a special the
  attacker cannot pay for is refused. (A weapon
  special's flat `healthcost` etc. columns, which only some unarmed ones have,
  were never charged: `ObjectController::_consumeHam` has no caller.)

## Grenades and heavy weapons

What commandos throw and fire, since Dec 2026 (KNOWN_ISSUES #295). These weapons stay in the inventory, or in a bag there: `/throwGrenade` and `/fireHeavyWeapon` with the thing's number, which is what the client's
toolbar and menus do, or its menu ("Throw", "Fire"). Without a number the first is taken that the player has learned to use. They can't be held in the hand. `thrown_weapons` and `thrown_settings` (migration 356) have
the numbers, each with its source.

| | Radius | Uses | Ideal range | Reaches |
|---|---|---|---|---|
| C12 (everybody), C22, Cryoban | 5, 7, 5 m | 5 | 20 m | 32 m |
| Glop | 2 m | 5 | 20 m | 32 m |
| Imperial, Thermal Detonator | 7 m | 5 | 20 m | 32 m |
| Proton | 10 m | 5 | 20 m | 32 m |
| Zicx-bug Bomb (everybody) | 5 m | 1 | 20 m | 32 m |
| Acid Stream Launcher | the target | 25 to 50, by the craftsman | 16 m | 64 m |
| Lightning Beam Cannon | 6 m | the same | 32 m | 64 m |
| Heavy Particle Beam Cannon | 6 m | the same | 48 m | 64 m |
| Rocket Launcher | 6 m | the same | 64 m | 64 m |

- **Each is an attack** with that weapon by the rules above: its damage, armour piercing, range modifiers, wounds, certificate, and the mods `thrown_accuracy`, `thrown_speed`, `heavy_rocket_launcher_accuracy` and so on. It
  takes the weapon's time and costs what the weapon says, a grenade twice that, less by one's stats.
- **In the radius** everybody is attacked for himself whom the thrower may fight, if the target can see him. The clients get one message for all, with the client's own throw for near, medium or far
  (`throw_grenade_near_fragmentation`...), or the heavy weapon's shot. The client lets the thing fly for a second and burst by itself, so the server sends no effect; and the message of a throw names no
  weapon, or the client throws that one instead, what is held as well.
- **Who stands in the blast of his own grenade** is hit as well ("incapped myself with my own grenade": "working as intended", forum, 2004), without what players' weapons do more.
- **Outdoors only.** The heavy ones have to be fired standing still.
- **Experience:** grenades bring combat experience only ("If hit it just once with a grenade, it's 100% combat xp": Ivoni), heavy weapons their own.
- **The last use** takes the thing. Those from before say nothing of their uses: they have as many as the table says.

**Flamethrower and heavy acid rifle** are held as any weapon. Their specials reach 16 m ("can only be used 16m or closer": Ivoni; the acid rifle "suffers same restrictions": issues of the commandos, 2004),
from `command_table.maxrangetotarget`, which now counts for all specials of ranged weapons. The acid specials ask for the acid rifle; any weapon did before. Its ideal range is 16 m (notes of 4 September 2003). It starts
no fire and leaves nothing that burns on.

**Not there:** mines, which belong into the minefields of faction bases; a grenade doing anything besides damage (no source knows of any before 2005, though players asked for it).

Sources: the swganh wiki's Grenade Crafting and Heavy Weapon Crafting; "Commando Guide - version 2.0" (Ivoni); the commandos' "Updated list of our current issues", "History of the Commando Profession" and grenade
discussion (2004); the notes of 4 September 2003 and 29 June 2004; the client's `cbt_spam` and `combat_manager.iff`.


## The bounty hunter's moves

Since Dec 2026 (migration 359, KNOWN_ISSUES #298). What each does beside its damage was there before; the light lightning cannon's four never worked, as the weapon was in the rifles' group.

| Move | Box | Weapon | Damage, time | Does | Costs: health, action, mind |
|---|---|---|---|---|---|
| Bleeding Shot | Pistol I | pistol | 2, 1.5 | bleeds 20%, in three thirds on pools found by chance | 0.5, 1.25, 0.5 |
| Eye Shot | Pistol II | pistol | 3, 2 | the mind; blinds (40%) | 0.5, 1.25, 0.5 |
| Torso Shot | Pistol IV | pistol | 3, 2.3 | health; sets on fire, 60% every 10 s | 0.5, 1.25, 0.5 |
| Fast Blast | Master | pistol | 7, 2.5 | health | 0.5, 1.25, 0.5 |
| Underhand Shot | Carbine I | carbine | 3, 1.5 | knocks down (30%) | 2.5, 2.5, 0.5 |
| Fire Knockdown | Carbine III | carbine | 2.5, 2 | knocks down (30%), dizzy (30%) | 2.25, 1.25, 0.5 |
| Confusion Shot | Carbine IV | carbine | 3, 2.3 | dizzy (30%), stuns (40%) | 0.5, 1.5, 1.5 |
| Spray Shot | Master | carbine | 4, 2.5 | blinds, dizzy, stuns (30% each) | 1.75, 2.5, 0.5 |
| Lightning Single 1, 2 | Cannon I, IV | light lightning cannon | 3 and 5, 2 | within 16 m | 1, 1.5, 1 |
| Lightning Cone 1, 2 | Cannon II, Master | light lightning cannon | 3, 2 and 5, 2.5 | everybody in a cone of 16 m | 1, 1.5, 1 |

- **The light lightning cannon** is a heavy weapon now: the general marksman moves work with it, the rifle's don't any more. It makes the hunter the most dangerous of all his weapons in the client's eyes (combat level 21 to 25),
  and so gets him the best paid bounties. Ordinary shots reach 64 m. Its experience was that of heavy weapons before, too.
- **The costs** are those of the wiki's pages of the twelve abilities, times what the weapon says; the base data had whole numbers. Those of other professions are as they were.
- **"Within 16 meters"**: tests of November 2003; a FAQ of September 2003 has about 17 m.
- The scatter pistol is a pistol with acid, the launcher pistol one that brings heavy weapon experience.

## Where creatures stand

A creature has a body: its scale, and a radius and length, from the client's
own object templates (`creature_bodies`, migration 133, made by
`tools/reference/creature_bodies_sql.py`). Dec 2026; before, every creature
was sent with scale 1 (an eopie twice its size, a worrt half) and stopped
where its middle was near the target, so large ones stood on the player.

- Scale: the model's, where the creature's own row says 1; of a range (people:
  0.89-1.11 or so) always the same for the same creature.
- Reach: distances in a fight count from body to body, both ways: what a body
  reaches further than a person's is added (a rancor 2 m, a krayt dragon
  10 m). Reconstructed.
- It stops with its front before the target's body, and one that stands in
  its target, or in another that fights the same target, steps aside at 2 m/s
  (`common::MakeRoom`), round walls and rocks, and stays in reach. Where there
  is no room it stops trying for 4 s. Outdoors only.

A creature follows a target 64 m from home (128 m if it is a stalker). For
those with no distance of their own the value was never set, so some ignored
an attacker or gave up at once, by chance; and one called into a fight by its
pack or its lair stood still for good after it.

## Who sees whom

Nobody hits what he can't see: creatures and players by the same check
(`Sight::canSee`, Dec 2026; KNOWN_ISSUES #66, #94), the same both ways, so
whoever is shot can shoot back.

- **What is in the way:** the ground (the height map), the outer walls of
  buildings, players' houses among them, and the client's scenery (city walls,
  pillars, rocks); in a building the room's walls, but one sees through any
  number of doorways and windows, also from outdoors in and out. Doors count
  as open.
- **What isn't:** other creatures, lairs, harvesters and factories, furniture,
  trees the client grows by itself, and fences, bridges, tents and the like
  with gaps in them (`tools/client/see_through.txt`). Posture doesn't count
  either: lying behind a crate hides nobody.
- **In doubt he sees it.** The first line goes from eyes (1.5 m) to eyes. Only
  if that is blocked, five more: from middle to middle and past each one's
  shoulders. One clear line is enough. Large creatures look further, are wider,
  and count from their front. Reconstructed.
- **What a player gets:** "You cannot see your target." (`combat_effects`,
  `cansee_fail`), for a special each time, for auto-attack at most every 10 s.
  The swing is skipped and costs nothing, the fight goes on, and auto-attack
  tries again every second, as out of range.
- **It also counts for** the other targets of area and cone attacks,
  Intimidate, Taunt and Warcry, and the shot of a tumble. A creature that can't
  see its target comes on until it can.
- **Switch:** `lineOfSight` in `config/general.cfg`: 2 creatures and players, 1
  creatures only, 0 nobody. The zone has to be started again.
- Without the client's files in `data/navigation` only the ground hides
  anything.

## Specials

The special moves table (*An Empire Divided* pp. 76-83, 134 moves for one-
and two-handed melee, polearm, unarmed, pistol, carbine, rifle and ranged;
`mmoserverdb/reference/prima_ed/specials.csv`) is in `command_table`
(migration 010, written by `tools/reference/specials_sql.py`):

| Table | `command_table` | Used as |
|---|---|---|
| time modifier (now 2004's, below) | `delay_multiplier` | x the weapon's attack speed |
| damage modifier (now 2004's, below) | `damage_multiplier` | x the weapon's damage |
| health, action, mind cost | `*cost_multiplier` (now FLOAT) | x the weapon's attack costs, less for Strength, Quickness and Focus (`rules.costs`) |
| to-hit modifier | `accuracy_bonus` | added to the chance to hit |
| defender's end posture | `knockdown_chance`, `posture_down_chance`, `posture_up_chance` | 100 where given: down is standing to kneeling to prone, up the reverse |
| effects, chance, duration | `stun/dizzy/blind_chance`, `*_duration` (new) | rolled on a hit, after the defender's `stun_defense` etc.; the state ends after its duration |
| "multi hit location", "damages multiple locations", "head/body hit" | `hit_parts` (migration 147) | the damage is split over so many body parts |
| "delays everyone in cone", "clears cover + adds delay" | `delay_chance`, `delay_duration`, `delay_in_cover` (migration 143) | Panic Shot, Strafe Shot 1 and 2 |

**Damage and time of 2004.** The guide's multipliers are the launch's, and the
game changed many of them. Since migration 144 (Dec 2026) 161 specials have those
of the last patches before the Combat Upgrade, as players measured or listed them
from October 2003 to March 2005: `mmoserverdb/reference/players_2004` (its README has
every source by title, author and date, what is disputed and what is missing),
written by `tools/reference/specials_2004_sql.py`. 124 changed. The largest:

| | Damage | Time |
|---|---|---|
| Strafe Shot 2 | 0.75 to 5 | 2 to 3.5 |
| Strafe Shot 1 | 0.5 to 2 | 2 |
| Conceal Shot | 0.75 to 2.5 | 2 to 3 |
| Startle Shot 2 | 1.25 to 4 | 2 to 2.6 |
| Two-Hand Lunge 2 | 3 to 1 | 2.5 to 1.5 |

- With the times the rules reach the cap of one second where players' guides put it:
  Strafe Shot 2 with a T-21 (9 s) takes 3.15 s at +90, 1.58 s at +95 and 1 s at
  +97 (Rifleman FAQ v1.93, Waste93, 7 July 2004), Two-Hand Hit 3 with a hammer of
  6.1 s takes 4.96 s at +75, 3.97 s at +80 and 1 s at +95 ("SPEED CAP FAQ", Rawauh,
  23 October 2004). The combat rules' test has both.
- The lightsabers' damages have their fractions again (1.25, 1.75, 2.25...): the
  base data had them rounded to whole numbers. Nobody gives their times; those are
  still the base data's.
- Kept from the guide: the one-handed moves (only one weak table), and for all
  specials the costs, to-hit and effects.
- What it does to a fight: a rifleman at the speed cap (+97) does about 1.7 times the
  damage a second (Strafe Shot 2 and not Overcharge Shot 2), at +90 a tenth more. A master with only the
  profession's speed: pistols half (Body Shot 3 took no extra time before), two-handed
  weapons and polearms four fifths, lightsabers nine tenths, carbines a tenth more;
  one-handed, unarmed and heavy weapons about as before.
- Of a disputed number the README says which was taken. The acid rifle's
  moves nobody measured have the base data's; Fast Blast and Lightning Cone 2 take 2.5 times the weapon's time, as on the
  wiki's pages (migration 359, 3 before).

Bare hands, the server's default weapon, have no attack costs, so their
specials would cost nothing: `rules.DEFAULT_ATTACK_COSTS` gives them the
vibroknuckler's 15/25/15 (p. 390; reconstructed). A creature knocked down
or brought down a posture gets up after `rules.PostureEffectDuration`
(5 s); players get up themselves. Lunge 1 brings the
defender down a posture, and only Lunge 2 knocks it down. Tested in a
duel: two one-handed Lunge 1 hits put a player kneeling, then prone. A
womp rat's posture changes on the server but shows nothing in the client
(no kneeling for it, we assume). Each effect that lands is logged
(`Combat effect ...`).

Before: damage and time multipliers that matched neither the guide nor
each other (Overcharge Shot 1: 5x damage, 2x time; the guide: 2x, 1.25x),
cost multipliers of 1 that nothing read, and state chances applied on
every hit, never rolled, and never removed (a stun lasted for good).

## The target window's accuracy

The client works out the accuracy modifier it shows; the server does not
send it. It needs the weapon's range data, which the server never sent
(weapons go to the client as plain tangible objects), so the window showed
a number only next to the target. The SWGANH wiki lists an object
controller message for it, WeaponRanges (0x140): after the header, a LONG
and five INTs, otherwise undocumented ("25%", Jan 2008). The server
sends it to the player on every target change: the weapon's id, then
`rules.clientRanges(weapon)`: ideal range, max range (floats), point blank,
ideal and max modifiers (integers), worked out below. If
`rules.clientRanges` returns nothing, no message is sent. The script also
picks each field's type (`"i"` int32, `"f"` float). The probes below were
sent from a probe file the script read on each target change (removed
once the layout was found).

Tries, marksman with the noob CDEF against a womp rat:

| Layout | Target window |
|---|---|
| `iiiii` | no change: -5 on top of the target armed, -15 unarmed |
| `fffff` -10, 15, 30, 64, -90 | the client takes it: +50 flat from about 5 m to 0 m, "--" (out of range) from about 5 m to 66 m |
| `fffff` -21, 12, 33, 24, -45 (probe, every weapon) | "--" everywhere |

From here one field at a time, from try 2, with the probe file
(`script/combat/client_ranges_probe.txt`, read on every target change).
The window read +50 in each, with "--" beyond the distance given:

| Probe | Fields | Shown up to |
|---|---|---|
| A | -10 15 30 64 -90 | 5 m |
| B | -10 **25** 30 64 -90 | 10 m |
| C | **0** 15 30 64 -90 | 9 m |
| D | -10 15 30 **20** -90 | 4 m |
| E | -10 15 **0** 64 -90 | 3 m |
| F | -10 15 30 64 **0** | 16 m |

Every field moves the edge, so "--" looks like the accuracy falling below
a floor rather than a max range, and +50 a cap on the display. The best
straight-line fit (point blank = 4th field, ideal range = 2nd, ideal
modifier = 5th, floor about 0) matches A, B, D and F but not C and E, so
it is not the answer.

Small values (G baseline `0 15 0 20 0`, one field changed in each):

| Probe | Changed | 1 m | 2 m to the edge | Edge |
|---|---|---|---|---|
| G | none | -5 (-25 while moving) | +50 | 17-18 m |
| H | 1st 0 → 10 | -5 | +50 | 18 m |
| I | 2nd 15 → 25 | -5 | +50 | 26-27 m |
| J | 3rd 0 → 10 | +50 | +50 | 18 m |
| K | 4th 20 → 30 | -5 | +50 | 18 m |
| L | 5th 0 → 10 | -5 | +50 | 18 m |

Found: the 2nd field is the max range (the edge is about 2 m past it,
probably the bodies' radii). The window adds the client's own modifiers
(moving: -20). Not yet: the other four; the number between 2 m and the
edge is +50 whatever they are, so the display seems capped at +50 with
the client's own base putting it over.

Uniform values, max range 20: `-20 20 -20 -20 -20`, `-40 ...`, `-60 ...`
showed "--" even at 1 m; `20 20 20 20 20` showed +50 from 1 m to about
21 m. Nothing in between: the client may read the modifiers as fractions
(0.30 for +30), so 20 is far over the cap and -20 far under the floor.

Fractions, max range 20: 0.1 and 0.3 everywhere showed +50, -0.1 "--",
all 0 showed -5 at every distance (-35 walking). So not fractions: the
modifier fields are integers, and a float's bits read as an integer are
huge, positive or negative with the float's sign. The distances behaved
as floats. Layout found: **ideal range (float), max range (float), point
blank modifier, ideal modifier, max modifier (integers)**, "ffiii". It
fits every probe from G on (A-F had a negative ideal range). The client
adds its own base (-5 for this marksman standing) and modifiers (moving).

Checked with the noob CDEF's own values (`ffiii 15 64 -10 30 -90`),
marksman standing, womp rat: -15 at 2 m, +3 at 8 m, +23 at 16 m, -31 at
40 m, -50 at 64 m ("--" beyond). That is the guide's curve, 2 m further
out (the client measures between the bodies, not the centres), plus the
client's -5, shown between -50 and +50. The rules now measure the same
way (`RANGE_ALLOWANCE`), so the chance rolled follows the one shown. The -5
is the client's own: a brawler (no pistol accuracy mod) read the same as
the marksman (+10) with the noob CDEF (-15, +5, +23, -31, -50 at 1, 8,
16, 40, 64 m), so the window leaves skill mods out. An artisan read -5,
+11, +30, -27, -50, which fits the plain CDEF (0, +35, -80). The ranges
are sent on every target change and on every equip or unequip (at first
only on target change, so a weapon switch showed the old weapon's curve
until the next target).

Re-test with new Rodian characters, noob CDEF: a brawler read -15, +6,
+24, -33, -50 and an artisan -15, +4, +25, -31, -50 at 1, 8, 16, 40,
64 m: the same curve for both. Unarmed (the server sends ideal 3 m, max
5 m, all modifiers 0): -15 up to about 6 m, "--" beyond. So the client
takes the reach, but its own base is -15 unarmed against -5 with the
pistol; where the 10 comes from (weapon type, the target's defence
against melee) is not known.

## Combat level and difficulty

A player's combat level (pre-CU) comes from the "private combat
difficulty" skill mods of the weapon kind equipped (unarmed with none):
every player starts at 500, each 100 points is a level, and the level is
at most 25 (swganh wiki, "Combat Difficulty Rating", from the live game).
The skill boxes' mods are the client's skill data: a master marksman has
600 for carbines, pistols and rifles, level 11 with one of those. The zone
works it out at login, travel, on equipping a weapon and on gaining or
dropping a skill (`PlayerObject::updateCombatLevel`), and sends it as the
creature's level; the client rates a target's difficulty (the con colour,
examine's "Combat Difficulty") by the target's level against it: green up
to 30% of the player's, blue to 80%, white to 120%, yellow to 150%, red
beyond. Before, every player was sent as level 0 (KNOWN_ISSUES #50). Not
yet: a group's level (half the members' levels added together) and the
Jedi's limit of 40.

## What is not

- **To-hit:** a group's defence mods. Alertness doesn't help against
  Surprise Shot.
- **Damage:** shields; armour's wear ("Worn armour").
  Weapons that bleed on any hit (p. 85), or poison, infect and burn; clothes against bleeding and fire.
- **States:** NPCs never take cover; no cures
  for states; a higher level doesn't help against them.
- **Creatures:** no ranged attacks ("Creatures' special
  attacks"), no stalking (stalkers should follow and attack later, p. 73), no herding,
  no fleeing, no healing of each other; creature regeneration is a made-up rule;
  aggression ignores the player's level. Only the spawned Tatooine
  creatures have their table values so far.
- **Experience:** a creature gives the same to a novice and a master; the
  wiki suspects a factor from the two levels. No squad leader or creature handler
  experience. Force powers earn no Jedi experience, lightsabers do (`docs/JEDI.md`).

## Where each part should live

The aim (`docs/SCRIPTING.md`) is C++ for the engine, data for numbers,
scripts for behaviour:

| Part | Where | Why |
|---|---|---|
| The command queue, cooldowns, auto-attack, states, HAM, regen ticks, incap/death | C++ | the engine; runs every tick for everyone |
| The to-hit and damage formulas | script (`combat/rules.cs`) | run on every attack; communities rebalance without rebuilding |
| Weapon stats, creature stats, skill mods, armour | data (items, `non_persistent_npc_attributes`, skill tables) | already data; needs the right values (Prima) |
| Special attacks: costs, multipliers, pools, state chances, animations | data (`command_table`) | the server already reads all of these columns |
| Creature behaviour: aggro, fleeing, special moves, calling for help, the tutorial bandit's grenade | scripts (`ai/`), on events | content, varies per creature |
| Combat events for scripts: attack, hit, incap, death, XP | C++ raises them (`creature_died` exists) | quests and AI react to them |
| XP and loot rules | C++ with data tables | small and per kill |

## The original rules (An Empire Divided, 2003)

From Prima's *An Empire Divided*, chapter 5, "Combat" (pp. 65-86; PDF page
= guide page + 3), the launch-era guide (`docs/SOURCES.md`). The guide
states the rules in words; where it gives no numbers, none are invented
here.

**Accuracy.** Each attack makes an accuracy roll; the target window shows
your accuracy modifier against it, the chance to hit, "the higher the
number, the better" (p. 73). The modifier depends on:
- the distance to the target, through the weapon's three range attack
  mods: point blank, ideal (at the weapon's ideal range) and max (at its
  maximum range). The guide's laser rifle: -30, +10 at 52 m, -60 at 64 m
  (p. 66). The CDEF pistol, as the client shows it: -10, +35, -80;
- certification: an uncertified weapon gives an accuracy penalty (p. 67);
- your posture and the target's posture (below), moving (running and
  firing a pistol is penalised, p. 67), and states (p. 84);
- melee weapons such as the survival knife: "+30 chance to hit across the
  board" (p. 66).

**Postures** (p. 73). Standing: no modifier; spotted sooner. Kneeling: a
bonus to your accuracy, harder to spot, ranged attackers get a penalty
against you, melee attackers a bonus. Prone: a significant bonus to your
accuracy and a significant penalty to those firing at you, melee attackers
a huge advantage; no attacking at point blank range while prone.
A ranged weapon also gives a defensive penalty against melee attackers
(p. 70, p. 73).

**Damage** goes to one or more of health, action and mind; fly text is red
for health, green for action, blue for mind, mixed colours for two pools,
white for all three (p. 85). Some weapons cause bleeding on a hit, which
drains pools over time (p. 85); every move that wounds also causes
bleeding (p. 75).

**Wounds** lower a pool's maximum and do not regenerate: medics, combat
medics and doctors heal health and action wounds, entertainers mind wounds.
**Battle fatigue** builds up in combat; it does not affect fighting but
hampers the curing of wounds; entertainers heal it (p. 86).

**Incapacitation:** any pool at 0. No moving, attacking, talking or
equipping; a timer shows when you get up; a stimpack revives (p. 85).
**Death:** a deathblow while incapacitated, or three incapacitations within
any 10 minutes (p. 85). Killers deliver deathblows, non-killers only
incapacitate (p. 73).

**Con colours** (green, blue, white, yellow, red) are relative to your
skill with the equipped weapon and change with it (p. 72). Pack creatures
assist each other (p. 73); creatures show "?" (alerted), "!" (warning) and
a fear symbol (may flee) before engaging (p. 71).

**Special moves** (pp. 74-83), a table for every weapon type (1H and 2H
melee, polearm, unarmed, pistol, carbine, rifle, "ranged"):
- time = time modifier x the weapon's attack speed;
- damage = damage modifier x the weapon's min/max damage;
- HAM costs = cost modifier x the weapon's HAM costs (the CDEF pistol: 7
  health, 15 action, 7 mind);
- a to-hit modifier (e.g. +25 for 1H melee moves, +50 for pistol moves);
- the attacker's and defender's end posture (up, down, knocked down);
- up to three effects (stunned, blinded, dizzy, ...), each with its own
  chance on a successful hit and its own duration in seconds.

The marksman's starting moves: Point-Blank Single 1 and Point-Blank
Area 1 cancel the point-blank accuracy penalty, Overcharge Shot 1 adds
damage at the cost of weapon condition (p. 69). The table's text layer is
garbled by OCR; it will be transcribed from the page images when the
specials are built.

**States** (p. 84): aggressive (better counterattack, harder to hit),
aiming (bonus to hit on the next attack), alert (counters surprise
attacks), berserk (to hit, speed and damage up, defence down), blinded
(offence and defence down), dizzy (may fall when changing posture),
evading (chance to dodge), immobilized, in combat, incapacitated,
intimidated (easier to hit), rallied (to hit and defence up), stunned
(defence down), taking cover (defence up), tumbling (defence while
changing posture).

**The 2004 guide** (pp. 40-48) repeats this chapter almost word for word,
with two differences: an uncertified weapon gives "severe damage
penalties" (p. 41; the 2003 guide says accuracy penalties, p. 67), and on
the radar red dots are aggressive creatures, yellow dots peaceful ones
(p. 43). No formulas either.

**Skill mods and base attributes.** The profession chapters list each
skill box's mods and each species' starting attributes (Marksman,
*An Empire Divided* pp. 140-148: Novice Marksman +10 accuracy and +5 speed
for pistol, carbine and rifle, p. 145; Brawler pp. 123-131). The database
already has them (`skills_skillmods`): Novice Marksman and Novice Brawler
match the guide for accuracy and speed (the Brawler's unarmed damage is
unclear in the scan). A Novice Artisan has no combat mods. The combat rules
read them (`rules.cs`); the `private_<weapon>_combat_difficulty` mods give the
combat level (above).

**Not in this chapter:** the numbers behind accuracy (base chance, the
size of the posture and state modifiers, how skill mods add in),
regeneration rates, XP. Neither guide gives them. The accuracy numbers are
from the swganh wiki ("The combat rules" above); the client's own target
window shows the weapon's part of them.

**Weapons and armour** (appendix, pp. 388-395; transcribed in
`mmoserverdb/reference/prima_ed/`):
- every weapon has damage, attack speed (seconds between attacks), an
  accuracy modifier at point blank, at its mid (ideal) range and at its
  max range, a wound chance and HAM costs for specials. The CDEF pistol:
  25-50, 3.5 s, 0 / +50 at 15 m / -80 at 64 m; the "noob" CDEF new
  characters get: 50-80, 4 s, -10 / +30 at 15 m / -90 at 64 m (p. 392);
- **armour rating** (p. 388): weapons and armour are rated 0 (none) to 3
  (heavy); player-crafted armour is 1, creatures 0-3. A weapon rated
  higher than the armour does 25% more damage per level (100 becomes 156
  for two levels); rated lower, 50% less per level (100 becomes 25 for
  two levels);
- **armour effectiveness** (pp. 394-395): the percentage of damage
  absorbed, generic or per damage type: a number for that type replaces
  the generic value, 0 means no protection against it, "+" the generic
  value;
- default attacks cost no HAM; a special costs its modifiers times the
  weapon's costs (p. 389).

In the database: the plain CDEF (item type 2326) holds the crafting ranges
(damage min 17-32, max 35-65: p. 393) and characters got one at the
bottom of them (17-35, as seen); the noob CDEF (2755) matched p. 392 but
for the zero and max range mods (0 and -80 against -10 and -90). Migration
007 fixes those, starts new characters with the noob CDEF, and adds every
weapon's ideal and max range in metres. The other weapons already matched
the guide but for empty values (cleaver, katana, sword 02, Jawa ion rifle)
and the point blank modifier of most pistols (0 for -5 to -20).

### Against the code

| Rule | Code today |
|---|---|
| Accuracy roll from range mods, posture, certification, states | range mods, skill mods, postures, running, states, aiming, cover and tumbling (rules.cs); a missing certificate costs damage instead ("Weapon certificates") |
| Attack time from the weapon's attack speed | the weapon's speed and speed mods (rules.cs) |
| Armour rating and effectiveness | yes (rules.cs), creatures' and players' worn armour |
| Specials: time, damage, cost and to-hit from the weapon | yes (rules.cs, `command_table`) |
| Effects rolled per effect, with durations | yes (rules.cs) |
| Bleeding, wounds, battle fatigue | from the combat rules; medics and entertainers heal them |
| Three incaps in 10 minutes means death | `IncapResetTime` is configurable; to check against the 10 minutes |
| Prone: no attacking at point blank | yes, with ranged weapons (rules.cs) |
| Con colour by weapon skill | client side; the server sends levels |

## Order of work

1. Find what overflows the command queue: done. It only overflowed with
   the attack queue spammed on purpose, the queue limit working
   (`KNOWN_ISSUES.md` 5h); not seen since the combat rework.
2. Read the original rules: done (both guides' combat chapters, the
   Marksman and Brawler chapters). The numbers behind accuracy are in
   neither guide, but on the swganh wiki.
3. To-hit and damage from those rules: done, in `combat/rules.cs`; the
   weapons' ranges and the noob CDEF: migration 007. Next: tune the
   reconstructed numbers in play.
4. Creature to-hit, HAM, killers and pack assist from the creature
   tables: done for the spawned creatures (migration 011). Their special
   attacks: done. Next: stalking, then regeneration.
5. Specials as data: done for the 134 moves of the special moves table
   (migration 010; damage and time of 2004: migration 144), with costs,
   to-hit, posture changes and timed effects
   in the rules. Next: attacker postures, areas and cones.
6. Creature behaviour as `ai/` scripts.
