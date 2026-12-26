# Scouts and rangers

What the two professions do besides fighting. Since Dec 2026 (KNOWN_ISSUES #172 to #176). Numbers marked *reconstructed* follow from sources that
don't say it outright, *ours* is our own choice because none says anything. Nearly all of them stand in the tables `scout_settings`, `trap_types` and
`camp_types` (migrations 203 to 207), each with its source; the zone reads them when it starts. The arithmetic is `src/Common/ScoutRules.h`.

"Wiki" is the swganh wiki with the posts of the official forums it quotes, most of them of 2003 to 2005.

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
