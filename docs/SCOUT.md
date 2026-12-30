# Scouts and rangers

What the two professions do besides fighting. Since Dec 2026 (KNOWN_ISSUES #172 to #176). Numbers marked *reconstructed* follow from sources that
don't say it outright, *ours* is our own choice because none says anything. Nearly all of them stand in the tables `scout_settings`, `trap_types` and
`camp_types` (migrations 203 to 207), each with its source; the zone reads them when it starts. The arithmetic is `src/Common/ScoutRules.h`.

"Wiki" is the swganh wiki with the posts of the official forums it quotes, most of them of 2003 to 2005.

## The skill boxes

From the client's `skills.iff` (Publish 14). Experience: hunting and exploration cost Scouting, trapping Trapping, survival and frontiering
Wilderness Survival; trainers for both professions stand in the towns.

| Box | Gives | Here |
|---|---|---|
| Novice Scout | harvesting, traps, basic camp, creature knowledge | yes |
| Exploration I-IV | terrain negotiation, burst run (`docs/COMBAT.md`), `/maskscent` from II | yes |
| Trapping I-IV | seven more traps, better chances | yes |
| Hunting I-IV | more units, creature knowledge, +10 to hit creatures | yes |
| Survival I-IV | `/forage`, better camps | yes |
| Novice Ranger | `/areatrack` for animals, high quality camp; knows when something stalks him | without the last one (#176) |
| Wayfaring I-IV | `/conceal` and its kits, terrain negotiation, burst run | yes |
| Tracking I-IV | direction, people, distance, players; harvesting | yes |
| Advanced Trapping I-IV | `/rescue`, Flash Bomb (II), Sonic Pulse (III) | yes |
| Frontiering I-IV | foraging, field base (II), high tech field base (IV) | without the planet map and faction goods (#176) |
| Master Ranger | Dathomir's camouflage kit, defences | yes |

## Hiding: `/maskscent` and `/conceal`

A creature that would attack a player looks for him once when he comes within 64 m. Either it doesn't notice him and leaves him alone as long as he
stays near, or it does: then he hides from nobody any more ("A creature has detected you, despite your attempts at camouflage!"), and if it is
nearer than 40 m it attacks (notes of 8 October 2003). Out of the 64 m and in again, it looks again.

| | `/maskscent` | `/conceal` |
|---|---|---|
| Hides from | animals | animals and people, the other side of the civil war too |
| Whom | himself | himself or another player within 10 m (ours) |
| Needs | the skill | a kit made for the planet, one use |
| Lasts | 6 s for each point: 7 minutes with 70, 10 with 100 | 5 minutes and 12 s for each point: 25 with 100 |
| Best chance | 95% | 98% |
| Scouting experience for each who doesn't notice | 3 x its level | 2 x its level, for the ranger, once for each creature, within 200 m |

**The chance** in percent: 50 + skill - the creature's level (*reconstructed* so that it comes near what players tell of kimogilas, bull rancors
and krayts). Lying down 25 more, kneeling 10 more, running or riding 10 less, up to 20 less the nearer it is; camouflage 3 more, on somebody else 10
less. Nobody hides from anything above level 122.

- **Again:** the command takes it off, and he can hide again at once (two sources; one page of the wiki has a wait then too). Who was noticed waits 70 s
  less half his points: 60 with 20, 20 with 100, never less than 5. The same creature brings experience once a minute at most (ours).
- **Inside a building** a masked scent brings no experience (wiki, Mask Scent).
- **Fighting** doesn't end it (notes of 16 December 2003), but in a fight nobody can begin to hide. One at a time: no camouflage over a masked scent.
- **It ends** when he dies, logs out or goes to another planet (ours: the kit is made for the planet anyway).
- Creatures that are attacked, called by their pack or come out of an attacked lair don't look first.
- **Camouflage ends** too when somebody notices it, as in the notes of 8 October 2003 and rangers' posts. The SWG Wiki ("Camo Kit", "Conceal (Ability)",
  2005) says it stays, and that anybody can use a kit on himself: both after the Combat Upgrade.
- Food, stims and clothes for `mask_scent` and `camouflage` count when he hides.

## `/areatrack`

A window asks for animals, people or players, as far as he has learned them; for four seconds he looks at the ground and mustn't move; a second window lists
what is within 500 m: "a flesh eating chuba (northwest 233m)", as on players' pictures. The direction comes with Tracking I, the distance with III. With the
distance the nearest come first, else the list is by name (ours). Only outdoors, and only what is outdoors. There is no waypoint: "Tracking should be a
challenge" (a ranger FAQ).

## `/rescue`

For a player within 32 m (*reconstructed*): the creatures that fight him turn on the ranger, all or none, with a chance of 15% and the `rescue` skill, 25 to
65%. Not the one he attacks himself, and never players (notes of 4 September 2003). It costs what Taunt costs.

## Traps

`/throwTrap`, or use the trap: it goes into the combat queue for the current target, 5 s each, 80 action less what Quickness saves. Up to 50 m, only animals.

**The chance:** the trap reaches creatures up to level 20 + `trapping`. On the highest of them 50%, 2 more for each level below, at most 95
(*reconstructed*: a master ranger's 100 points trap "with almost no problem" what is below 120 and nothing above). One that a trap fails on doesn't
fight back for it (notes of 13 November 2003).

| Trap | `trapping` | Uses | Does, for 30 s |
|---|---|---|---|
| Lecepanine Dart | 5 | 5 | dizzy; 50 action, 50 mind |
| Wire Mesh Trap | 5 | 5 | melee defence -25 |
| Glow-Juice Trap | 5 | 5 | ranged defence -25 |
| Sharp Bone Spur | 5 | 6 | blind; 300 mind |
| Noise Maker | 10 | 8 | stunned; 900 mind |
| Stink Bomb | 10 | 5 | defence against states -50: they land half as often again |
| Glow-Wire Trap | 15 | 5 | melee and ranged defence -50 |
| Phecnacine Dart | 15 | 5 | half as fast |
| Adhesive Mesh | 20 | 2 | can't move, for 1 to 30 s; 500 action |
| Flash Bomb | 40 | 5 | blind, all within 10 m |
| Sonic Pulse | 50 | 5 | stunned and dizzy, all within 10 m |

- **What it has already** doesn't come again before it is over, and brings no experience. The damage comes each time, and never kills.
- **Different ones add up:** Wire Mesh and Glow-Wire are 75 points less.
- **Trapping experience** for each one it works on: what the creature is worth, below.
- The states are those of the combat rules (`docs/COMBAT.md`); the uses are from players' pictures of the crafting window. The -50 of three of them and
  the half speed are guesses of the wiki, the 10 m from a later time.

## Camps

Set up with the kit's Use: standing, outdoors, not in a fight, not in water, not in or 5 m beside a town, in no no-build region, 25 m from
another camp, not in a lair's no-build circle nor on a structure. Each reason has the client's own text.

| Camp | `camping` | Heals | At most |
|---|---|---|---|
| Basic | 5 | 0.65 | 360 |
| Multiperson | 10 | 0.65 | 640 |
| Improved | 30 | 0.75 | 800 |
| High Quality | 50 | 0.85 | 1000 |
| Field Base | 65 | 0.95 | 1100 |
| High Tech Field Base | 85 | 1.00 | 1250 |

- **Healing:** health, action and mind come back that much faster (65% to 100%) for everybody in it who doesn't fight. After every five minutes there 10
  wounds of each kind are gone; battle fatigue isn't. Medics and entertainers can treat wounds, times the same number (`docs/MEDICINE.md`).
- **Wilderness Survival experience:** a point every 2 s for each player in it, its owner too, and one for each point of damage or wounds healed in it, by the
  camp or by somebody. Better camps count up to 35% faster (notes of 13 August 2003; how much is *reconstructed*). He gets it when the camp ends, at most the
  number in the table, and nothing if it stood less than a minute.
- **It ends** when he takes it down at its control panel; when he fights; when he has been away for as long as he was there, two minutes at the most;
  or after 55 minutes. Then it is called "Abandoned Camp", does nothing more, and is gone after two minutes. Whoever has the skill and no camp of his own
  can take it over meanwhile (the client's "Assume Ownership"; that its time begins anew is *ours*).
- **Crafting stations** for everybody: food and chemicals in both field bases, weapons and general items in the high tech one as well.
- **Creatures** aren't kept away: the client's texts promise it, but "this feature was never implemented" (wiki, Camp Repellant).

## Harvesting

Every scout who may loot a corpse harvests it once, also several of a group. `/harvestCorpse` without meat, hide or bone takes what he took the last time, else any.

- **Units:** what the creature is worth (the experience below), plus 1% for each point of `creature_harvesting`, times the place's 6 to 16% (measured by players;
  wiki, Player - Adult Creature Harvesting): 48 to 72 from a medium one of level 30 with 45 points.
- **The place:** meat, hide and bone are richer in some places than in others, like all resources: the creature "was scrawny and unhealthy" below 9%, "of medium
  size", or "fat and healthy" above 13.5%.
- **In a group** 20% more, 30% with a ranger in it and 40% with a master ranger, others than oneself, within 64 m (players' tests, February and March 2005).
- **In caves** always one unit.
- **Scouting experience** is what the creature is worth, whatever the skill: 7 for level 1, 34 for 5, 79 for 10, 206 for 20, 371 for 30, 956 for 57, at most
  2000 (measured by players; between them and above in a line or curve). It was one point for each unit, 900 for a pudgy nudfuh of level 9.

- **Herd animals:** the 2004 guide's own quantity of a creature is far more for the large herbivores (a kaadu: 120 units, 7 by the formula) and less for many
  small predators. What is more counts, the guide's from half to one and a half times by the place (*ours*: what players measured were predators and roba).
  `harvest_by_level` in `scout_settings`: 0 takes the guide's alone, as the server did before, 1 the formula alone.

**Milk and eggs** are for everybody: `docs/BIO_ENGINEER.md`, "Milk and eggs". The milk of a creature only while it doesn't notice one, so scouts and rangers get it.

## Foraging

`/forage`: ten seconds without moving, 100 action. Chance: (square root of the skill) / 20 + 15%, half of it in and beside towns and structures. Bait or
something to eat; from 25 points on now and then two things, from 50 on three. A place of 20 m around has four finds, and one grows again every five
minutes (all of it from the wiki, Using Forage). `/medicalforage` works the same way and finds one unit of an edible plant's resource.

## What a scout sees

Examining a creature shows everybody its armour. The rest takes `creature_knowledge` (a player's list on the wiki): aggressive and stalker 5, tamable 10, hide
and meat 20, deathblows 30, ferocity 40, difficulty level 50, special attacks 70 and 80, base to-hit 90, damage 100.
