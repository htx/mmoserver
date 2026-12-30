# Food, drink and buffs

What eating does, how much fits, and the engine behind everything that works on a player for a while: food, spice
(docs/SPICE.md), looted stims, entertainers, and later doctors. Since Dec 2026 (KNOWN_ISSUES #99 to #101, #168).

## Eating

`Food::_eat` asks the medicine rules (`data/script/medicine/rules.cs`; docs/SCRIPTING.md) what the thing in the hand does,
from its attributes. Then, in this order: may he eat it at all, does it fit, is something of the kind working already, does what
happens at once happen. Whatever says no tells him why with a text of the client's, and nothing is lost: no dose, no filling, no
sound. The dose goes last. Only what one carries can be eaten, and nothing that lies in a trade window.

**The stomach** (`Stomach`, `Common/FoodRules.h`) has room for 100 of food and 100 of drink. It loses a point every 18 seconds
(the client's `datatables/player/stomach.iff`), 30 minutes from full to empty, by the clock and also while the player is away. Exactly
100 is allowed. It stays as it is when one dies ("for game balance reasons": a developer, 26 April 2004).

**Clothes with skill mods** are another list (docs/LOOT.md, "Skill mods"): 25 of a mod from what is worn and food for the same add up.

**What works together:** food for the nine stats adds up as long as it fits. Of everything else only one of a kind:
Corellian Brandy after Thakitillo is refused (`combat_effects:already_affected`).

| Food | Attributes | What it does |
|---|---|---|
| Ahrisa, Bofa Treat, Vasarian Brandy and 15 more | `attr_*`, `duration` | stats, as long as `duration` says |
| Travel Biscuits, Thakitillo, Jawa Beer and 18 more | the skill mod's name, `duration` | adds to the skill mod, for everybody. Terrain negotiation, state and other defences count without the skill; surveying, harvesting and healing need their commands |
| Crispic, Citros Snow Cake | `attack_accuracy_eff`, `duration` | adds to `ranged_accuracy` and `melee_accuracy` |
| Air Cake, Pikatta Pie, Deneelian Fizz Pudding | `dodge_attack_eff`, `duration` | attacks miss (docs/COMBAT.md) |
| Blood Chowder | `bleed_resist_eff`, `duration` | so many percent of the bleedings don't take hold |
| Cho-Nor-Hoola | `poison_disease_resist_eff`, `duration` | so many percent of the poisons and diseases don't take hold (docs/MEDICINE.md) |
| Trimpian | `fire_resist_eff`, `duration` | so many percent less from heat and from hits that burn, and so from the fire they leave. It doesn't help who burns already |
| T'ssolok | `accelerate_entertainer_buff_eff`, `duration` | for the entertainer: his audience's buffs need so many percent less time |
| Synthsteak, Exo-Protein Wafers, Flameout | `mitigate_damage_eff`, `mitigate_damage_dur` | so many percent less damage, before the armour, from so many attacks that hit |
| Havla, Ruby Bliel | `heal_recovery_eff`, `heal_recovery_dur` | so many percent less to wait after so many heals: at least a second for wounds, 4 for damage (docs/MEDICINE.md) |
| Ormachek | `xp_increase_eff`, `xp_increase_dur` | more experience, so many times; not for crafting |
| Pyollian Cake; Bespin Port | `craft_bonus_eff`; `experiment_bonus_eff` | added to the skill for the next assembly; the next experiment |
| Cavaellin Creams, Starshine Surprise | `incap_recovery_eff` | the next incapacitation is so many percent shorter |
| Gorrnar | `reduce_clone_wounds_eff` | the next clone has so many percent less wounds. The only one that outlives death |
| Blue Milk, Aitha | `mind_heal` | heals mind at once |
| T'illa T'iil | `food_reduce_v1` | so many points of food leave the stomach |
| Dustcrepe | `slow_dot_v1` | bleeding, fire, poison and disease last so many percent less of the time they have left; once in 15 minutes |
| K-18 Rations, Parwan Nutricake | `burst_run_v1`, `burst_run_v2` | Burst Run at once, for so many percent less, and so many percent less rest |
| Jaar | `wookiee_roar_v1` | Wookiees roar at once: everyone within 15 m they may fight is intimidated for 30 s, with a chance of 25 and so many percent |
| Karkan Ribenes | `enhanced_regen_v1` | Trandoshans regenerate at once: 175 constitution and so many percent of it more, for 5 minutes |
| Blap Biscuit, Felbar, Pastebread, Sweesonberry Rolls | `race_restriction` | for pets: refused to people, see `docs/PETS.md` |
| Smuggler's Delight | `reduce_spice_downtime_eff` | the downer of the next spice is so many percent shorter (docs/SPICE.md) |
| bread, melons, puffcake... | none | only for the taste. A bite fills 10, our own choice (migration 161) |
| soypro, protato, sweet cake mix, bantha butter, alcohol | none | components: can be eaten, and fill nothing ("Soypro is a component, so it has 0 filling": Chef FAQ 3) |
| the seventeen spices | `attr_*`, `duration` | docs/SPICE.md. They fill nothing |

`duration` is in seconds; `*_dur` a number of attacks, heals or grants. Values are whole numbers, and they are what is
used: the 7.5 of the charts is an 8. What works a number of times is gone after an hour if it isn't used up ("Triggered
effect foods have a built-in timer of 60m": Chef FAQ 3).

## Stims

The seventeen that humanoids drop (docs/LOOT.md, "Stims"; KNOWN_ISSUES #168; migration 200). They are eaten like food, by the
same rules and with the same engine.

| | | From |
|---|---|---|
| What | 10 to one skill mod for 5 minutes, five uses | swganh wiki: Skill Buff Items (Game Mechanics), the page of each, pictures of their examine windows |
| For | `_accuracy` and `_speed` of `pistol`, `carbine`, `rifle`, `onehandmelee`, `twohandmelee`, `polearm`, `unarmed`, `thrown`; `mask_scent` | the same |
| Fills | 50 of the drink, so two fit into an empty stomach and a third after 15 minutes | "it acts as drink, and each click fills half your drink bar" (a player at Allakhazam, on the wiki) |
| Together | not with the same again, nor with food for the same skill mod (Jawa Beer for `mask_scent`): `skill_buff_n:already_have`, and nothing is used. The beer after the stim is refused as any food is | the wiki ("do not stack with other like skill modifier effects"), against that player's "twice the effects"; the client's text |
| Icon, text, sound | `skill_buff_<skill mod>`; "You feel enhanced!" (`skill_buff_d:consume`); the drinking sound | the client; the sound is our own choice, as for any drink |

- Crispic and Citros Snow Cake add to `ranged_accuracy` and `melee_accuracy`, which are other skill mods: they work beside a stim.
- It comes on top of what is learned and of the 25 from clothes, also without the skill.
- The stim for `mask_scent` and Jawa Beer count when `/maskscent` is used (`docs/SCOUT.md`).
- The rules read the examine window's own lines: `skill_modifier_name` ("@stat_n:pistol_speed"), `skill_modifier_amount` ("10") and
  `skill_modifier_length` ("5 minutes."). Who changes these for a kind changes what it does. The filling is `StimDrink` in the script.
- The uses left are in the window too, as on food. The pictures of the time don't have them there.
- The client has six more. Those for melee and ranged defense were rewards of a quest that isn't here, for melee, ranged and heavy weapons' accuracy and
  heavy weapons' speed nobody wrote where they came from: nobody has them.

## Crafting

- **Filling:** the better it is made, the less it fills.
- **Containers** hold 1 (small glass), 1.5 (large), 3 (cask) and 4 (barrel) times as many doses: `add_quantity` in percent on the
  container. Players of the time never saw a barrel hold more than a small glass, "a bug"; the 4 is reconstructed.
- **At most:** a food that takes a percentage away (cost, rest, time, wounds...) never takes more than 90, whatever the additives:
  our own choice, or Burst Run would be free and without a rest, and who is incapacitated up again at once. It is `Most` in the
  script, which crafting asks as well, so the item says what it does. Only what Flameout, Synthsteak and Exo-Protein Wafers keep out
  goes up to 100: Flameout did that without any additive (70-100%, 3 to 6 attacks: Food Chart; "Flameout's 90-100% damage
  reduction": Chef FAQ 3).
- **Additives** take over the bio-engineer's `add_filling`, `add_flavor` (time and number of uses), `add_nutrition` (what it
  gives) and `add_quantity` in percent (`CraftingSession::_addFoodAdditives`, `common::CraftedFoodValue`). Doses are rounded
  down before and after. T'illa T'iil is always one dose.

## Buffs

`CreatureObject::addBuff`, `Buff.h`, `BuffManager`; the arithmetic in `Common/BuffRules.h`, with unit tests.

- **Family and rule:** a buff belongs to a family ("food.dodge_attack_eff", "performance.attr_mind"), and says what happens when one
  of it is running: both run (`Stacks`), a stronger one takes its place, and one as strong if it ends later (`StrongerWins`), or it
  is refused. `takesBuff` tells before anything is spent.
- **What it gives** by name: `attr_*` changes the maximum of a stat, the name of a skill mod adds to it. Any other name does nothing by
  itself; who needs it asks `getBuffAmount`, or `useBuffs` if it only works a number of times.
- **Stats:** the maximum takes the whole amount and gives it back whole. What is in the pool goes along, but at least 1 point
  stays, and wounds leave a point as well. The maximum in use never falls below 1, however many debuffs there are; what they
  took beyond that is kept apart (`lacking`), so all comes back when they end. One that takes another's place changes the
  maximum once, by the difference: nothing is filled up, no wounds are healed.
- **What gives and what takes** are two things (`common::MaximumChange`). When a buff that gave ends, wounds only it had room for go
  with it. What takes from a creature's own maximum heals no wounds, and what a pool couldn't pay is kept back when it ends.
- **Skills:** learned and added are two numbers, also for the client (creature baseline 4).
- **The end** comes by time, use, replacement or death, except what `outlivesDeath`. `BuffManager::ended` is the place for what
  happens then: an entertainer's mission completes there.
- **A downer** (`Buff::downer`) is the last part of a buff's time, in which its amounts and its icon change by themselves
  (docs/SPICE.md). So nothing can end the one and leave out the other. `BuffManager::schedule` finds out when a buff is due next.
- **A mission's timer** (`kPerformanceTimer`) is a buff without a name for the player. It ends with the performance, not with "Clear
  all buffs" nor at death.
- **Kept** in `character_condition` with the food in the stomach. Time goes on while the player is away: otherwise he could
  empty his stomach offline and add buff to buff.

For doctors: family `doctor.attr_health`..., `StrongerWins`, the icons `medical_enhance_*` (the character builder's buffs do it).

## What the client is told

- **Stomach:** player baseline 9, fields 10 (food), 11 (its most), 12 (drink), 13 (its most), whole points as uint32; a delta of 10
  or 12 whenever a point more or less shows. What is begun counts as whole.
- **Icons:** object controller message 0x229, the crc of a name in the client's `datatables/modifiers/modifiers.iff` (`food_icon` on
  the item) and the seconds left as a float. Once for each bite, with the time of the buff that lasts longest of those under the
  icon, and once for each icon after a login or a change of scene. 0x22A with the crc when the last of them has ended.
- **What counts by number** has no field for the number in there: the icon runs with what is left of the hour, and goes with the
  last use.
- Without an icon, because the client has none: Mandalorian Wine, Karkan Ribenes, and the 15 minutes after Dustcrepe.
- **Sounds** go to the eater only: `clienteffect/<human|wookiee|reptile>_<female|male>_eat.cef` for food, the drinking sound as
  music.

## Sources

Which food, how much, how long: the crafting data, which agrees with the "SWG Food Chart" 1.1 (sciguyCO, 24 January 2005) but
for what migration 160 puts right. What it means: the client's texts (`obj_attr_n`, `combat_effects`, `error_message`); the "Chef FAQ
3", "Currently bugged chef items" and "Questions for Devs" (sciguyCO, 2004-2005); the swganh wiki's Food and Skill Buff
Effects, Chef Special Effect Foods, Food Crafting, Regeneration and Incapacitation.

What was a bug then isn't copied: doses lost to a refusal, Havla and Ruby Bliel without effect, T'ssolok without effect,
45 minutes to an empty stomach.

Our own choices: whole numbers; food that would do nothing is refused (mind already full, nothing
to digest, no bleeding); at most 90% of anything taken away; the roar all around instead of in front; time that goes on offline;
`Quantity` no longer shown on Bofa Treat.

## Not done

`/eat`, the innate commands themselves (`/regeneration`, `/wookieeRoar`...), eating
animations.
