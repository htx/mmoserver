# Creature pets

Babies out in the wild, taming them, what they learn, how they grow, fight, carry their master and are looked after. Since Dec 2026 (KNOWN_ISSUES #284 to #287).
The numbers are the swganh wiki's or the publish notes' it quotes, unless a line says otherwise: its pages "Taming Process", "Taming Restrictions", "Creature Pet Growth", "... Training", "...
Commands", "... Mounts", "... Healing", "... Emotes", "Initializing Creature Pets" and "Creature Handler Experience". The names and texts are the client's (`string/en/pet/pet_menu.stf`,
`npc_reaction/flytext.stf`, `hireling/hireling.stf`, `combat_effects.stf`, `obj_attr_n.stf`). *Reconstructed* means it fits what players told but nobody has written down the number; *ours* that no source says
anything. Both, and most of the others, are in tables to be tuned: `pet_settings`, `pet_kinds`, `pet_mounts`. The zone reads them when it starts.

What droids and pets do alike (calling, storing, words, names, orders, following, lying there when they are down) is in `docs/DROIDS.md` as well, and in one place in the code.

## Babies and taming

- **Babies** come out of lairs among the others, never one of the first two: 7% of the common kinds (up to level 20: about every other lair has one), 3% of the uncommon ones (up to 45), 0.5% of the rare ones, none
  impossible (`pet_kinds.babies`; reconstructed). `babies` in `pet_settings` multiplies them all. 423 kinds have babies.
- A baby has a tenth of the adult's level, health, action, mind and damage, 40% of its size (reconstructed), and "(baby)" after its name. Killing one brings no experience; harvesting one a quarter of an adult's
  resources and scouting experience.
- **"Tame"** is in its menu for whoever has a chance of 15% at least, up to 8 m away; `/tame` does the same. He says three of five lines, one every ten seconds, and after half a minute it is decided. Meanwhile it stands still and
  nobody can attack it. More than 6 m away it is over, and dead or incapacitated he can't.
- **The chance** (reconstructed): `45 + 2 x (skill - adult's level)` percent for the peaceful, `15 + 2 x (...)` for the vicious ones, 95 at most. The skill is Taming Wild or Taming Vicious Creatures, with what clothes, Wookiees and Ithorians
  add. Its level now can't be above "Max level of pets", which no clothes raise.
- **Vicious babies** attack like their elders, and nobody tames one that fights: `/maskscent` first.
- **If it fails** it goes on as before, or attacks, with its pack: 10% of the peaceful, 40% of the vicious ones (reconstructed). One can try again.
- **If it succeeds** its control device is in the datapad and it follows him. Experience: `100 + 2.2 x adult's level`.

## Growing

Cycles of 12 hours count from the taming. **One during which its owner was logged in at some time brings a tenth of the adult** when it is over: of its level, health, action, mind, other stats, damage and size. One without him brings
nothing and isn't made up for, but it doesn't shrink either. Whether it is called or fed doesn't matter. Being there while one cycle ends and the next begins counts for both. An adult of level 30 is level 3 when it is tamed, 6
after the first twelve hours and grown after four and a half days.

Each zone writes it down when somebody comes in, and at each new cycle while he is there (`pets.attended`, `last_attended`): so it doesn't matter on which planet or in which space he is, nor whether the zone where he tamed it runs. Two zones that say
so of the same cycle count once.

"(baby)" goes from its name when it is grown. If it grows beyond what its master can control while it is out, it goes back to the datapad.

## Who can have what

| | Called | In the datapad | Levels |
|---|---|---|---|
| Everybody | 1 | 2 | up to 10, not vicious |
| Creature handler | "Additional Pets": 1 to 3 | 2 and "Stored Pets" | all together up to "Max level of pets": 12 to 70 |

What one couldn't tame one can't call. Droids count apart from pets.

- **Calling** (pets, droids and vehicles alike, one at a time): 15 seconds, none in towns, camps and buildings. A fight ends it, and one has to wait for 30 seconds after one. Not from the back of a mount and not in somebody else's house.
- **Storing:** not in a fight, his or its, nor for 30 seconds after its last one. By itself when he travels, logs out, has been gone for two minutes, or when it has been down for four.
- What is stored heals as it does outside. Wounds and vitality are kept.
- **One mount or vehicle at a time.**

## Training

Choose a command under "Train", a "?" appears over it, and the next thing its master says or tells it with `/tellpet` is the word for it: 2 to 30 letters, capitals count. It is learnt as easily as the pet is tamed, but at least half of the
time (reconstructed); "?!!?!?!" means: try again. Each new command brings as much experience as the taming, once.

| Skill | Commands |
|---|---|
| Novice | follow, attack, store |
| Taming III, IV | special attack 1, 2 |
| Training I-IV | stay; guard; patrol; formations |
| Empathy I-IV | trick 1; `/emboldenpets`; trick 2; `/enragepets` |
| Management I-IV | group; follow other; friend; train as a mount |
| Master | transfer; ranged attack |

- **Its name:** four commands taught one after the other that begin with the same word. It answers to its words with and without the name before them, and with it in brackets: `(Fido) stay`. Names that players can't have are refused, without a
  word. It brings experience once.
- **`/tellpet`** reaches 90 m, speech 45 m (reconstructed): the pet that is chosen, the one that is named, or all of them. Who is its friend speaks to it, but has no `/tellpet` for it. Nobody commands a pet outside from within a building.
- **Guard** is ordered, it doesn't guard by itself. But who attacks *it* is struck back (reconstructed), unless it is told to follow or stay in this fight.
- Letters beyond ASCII aren't understood, as with droids.

## Following

It walks where its master has walked, through doors and over floors (`docs/SCRIPTING.md`, "Followers"), at up to 7.4 m/s, cats 12.8, birds 17 (`pet_kinds.speed`; reconstructed after "keeps up with a landspeeder"). 80 m behind, or when it can't
come after him, it is set down beside him (reconstructed). Patrols, columns and wedges as droids.

## Fighting

- It attacks every two seconds, with a tenth more damage for each step it has grown, on command, on guard, or attacked itself. It fights what its master could fight, and stays within 64 m of him. Not while it swims.
- **Special attacks** come when they are ordered, at once or with its next blow; whether they take hold is decided as for the wild ones.
- **Lairs** can be attacked, and defend themselves.
- **Aggressive creatures** attack pets as they do players; guards, soldiers and other people don't unless it attacks them.
- What it kills is its master's to loot, and counts for his standing with a faction. The weapon experience of its part of the damage is nobody's.
- **Experience** for a creature handler whose pet has hit it and is still up: `20 x (target's level - pet's level + 10)`, 10 for pets below level 16 (reconstructed), divided by the pets he has out; 1 for a target of half its level or less. A pet that still
  grows counts as half its adult's level at least. Nothing for lairs.
- **Down:** nobody can kill it. It lies there, whoever brought it down turns to its master, and for two minutes nothing wakes it. Then its master can ("Incapacitation Recovery", it has one point left), or a medic by healing it.
- **Vitality:** a creature that gives deathblows takes 2 of its 100 points, once in five minutes at most. Below 75, 50 and 25 it has three quarters, half and a quarter of its health, action and mind.
- `/emboldenpets`: 15% more health, action, mind and other stats for a minute, once in five minutes for each pet. `/enragepets`: 75 points more damage for a minute. 50 health, 100 action and 150 mind for each pet that is out.

## Mounts

| | Size for a rider | Run | Gallop (m/s) |
|---|---|---|---|
| Bantha | 0.6 - 2.0 | 6.9 | 8.9 |
| Bol, dewback | 0.5 - 2.0 | 7.4 | 9.6 |
| Brackaset, falumpaset | 0.7 - 2.0 | 7.4 | 8.4 |
| Carrion spat, kaadu | 0.8 - 1.8 | 7.4 | 11.3 |
| Cu pa | 0.8 - 2.2 | 6.7 | 10.3 |

The sizes are the client's (`datatables/mount/valid_scale_range`), the speeds what players measured in May 2005. Humbabas are named by some guides, but the client has no saddle for them.

- "Train Pet As A Mount" is there as soon as it is large enough, for Management IV. It has a saddle then, and carries its master, creature handler or not.
- **Getting on:** its menu, a double click, `/mount`, within 4 m. Not indoors, not while either of them fights or is down. Double click, menu or `/dismount` to get off.
- **`/gallop`:** three minutes, then it is winded for eight, also after `/gallopStop`. No attacks meanwhile.
- **In a fight** plain attacks only, and the mount goes at 2.5 m/s (reconstructed: "drastically slow down"). It doesn't fight while somebody sits on it.
- **Too large:** a kind that outgrows its saddle asks once whether it shall stop. Yes: it keeps its size, the rest grows on. No: it grows, and the saddle is gone. Until he has answered it stays as large as it is. Of the kinds here only giant carrion
  spats do that; they are 2.8 times a carrion spat, by which they fit at once and are too large at 47%, as the wiki says (reconstructed; the wild ones are as large now).

## Care

- **Wounds** of health and action: "Feed" takes any food he has (no drinks), or food is dropped on it. A bite takes away wounds of 20% of its health and action (reconstructed: `feed_heals`). From wounds of 20% on it says "Hungry!" to its master every 90 seconds, "Play!" for its
  mind.
- **Food made for pets**, and everything else that changes stats, works on it as on a player when it is dropped on it: once an hour, or again after storing it.
- **Tricks** heal 20% and 40% of mind, focus and willpower, damage and wounds; not in a fight.
- **Pet stimpacks** need no skill and have a wait of their own of 15 seconds. They heal health, action and mind. Medics' stimpacks and wound packs, `/tendDamage` and `/tendWound` work on pets too, without experience.
- **Vitality packs** bring all of it back, and a little is lost for good (`docs/DROIDS.md`).
- **Gestures** of its master: `/pet`, `/hug`, `/nuzzle`, `/reassure` make it happy, or sit or lie down while it stays; `/bonk`, `/whap`, `/scold`, `/bad`, `/slap` ashamed; `/pointat`, `/tap` make it look up; `/summon` and `/beckon` bring it, or it
  looks confused.

## Giving one away

By the word for "Transfer", with the other chosen, or its control device in the trade window. It must know the word, unless its master can't call it himself. The other must be able to control it and have room for it. Not while it fights; in the trade window
only stored. The database moves its line in one step.

## Where it is

| | |
|---|---|
| `src/Common/PetRules.h` | growing, chances, limits, experience, with unit tests |
| `PetManager` | life and growing, `PetTaming.cpp`, `PetCommands.cpp` (menus, words, orders), `PetRiding.cpp`, `PetCare.cpp` (food, medicine, tricks, courage, gestures, experience) |
| `PetDevice`, `PetObject` | the control device; the pet that was called |
| `Companions`, `CompanionObject` | what droids, pets and vehicles do alike |
| `Carrier` | what somebody can ride: vehicles and pets |
| Tables | `pets` (a line for each), `pet_kinds`, `pet_mounts`, `pet_settings` (migration 351) |
| Numbers | device 6597069766656 + 8 x `nr`, the called pet one more |

`pets.own` holds what differs from the kind, `attribute=value` with `;` between them: `level`, `size` and any line of the creature (`creature_ham_min`, `creature_damage_max`, `spec_atk_1` ...). Tamed ones have none; those that bio-engineers make have all of their figures there (`docs/BIO_ENGINEER.md`), also
`pool_health`, `pool_action`, `pool_mind`, `dependability` and `color1`, `color2`.

`pet_kinds` is written by `tools/reference/pet_kinds_sql.py` from the database and the client's templates.

## For testing

`UPDATE pet_settings SET value = 0.01 WHERE name = 'grow_hours'` lets a pet grow a step in 36 seconds, `babies` = 14 makes every creature of the common kinds a baby. Start the zone anew. `SELECT sf_PetCreate(<character>, <kind>, '', UNIX_TIMESTAMP(), 9)` puts one into
somebody's datapad.

## What many of them cost

98 grown pets of one player in Mos Eisley, a debug build, one other player who watches: standing they cost nothing that can be measured. All of them following him at a run: 1% of a processor core more, and 3.6 messages (90 bytes) a second for each pet and
player who sees it. In a fight a pet costs as much as any creature that fights. The database is written when one is called, stored or taught, and every few minutes while it is out; growing takes one statement for each player who comes in.

## What is open

- **Group:** the group list knows players only; the command shows that it isn't understood.
- **Hired soldiers** of the factions. Clones are in `docs/BIO_ENGINEER.md`.
- **Doctors' enhancements** for the six stats aren't there for players either. Poisons and diseases of a pet can't be cured, they end by themselves.
- **The trade-in** of publish 5 (creature handlers' trainers): nobody has pets from before.
