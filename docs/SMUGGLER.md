# Smugglers, and the searches in the towns

Dirty Fighting and Underworld, and what smugglers are up against. Since Dec 2026 (KNOWN_ISSUES #296). Slicing is in docs/SLICING.md, spice in docs/SPICE.md. Numbers are in the table
`smuggler_settings` (migration 357), each with its source; *reconstructed* ones are ours.

## Feigning death

`/feignDeath` (Dirty Fighting I), only in a fight. It costs 155 of each pool, less by one's stats.

1. **Preparing** works with 30% + the mod `feign_death` (45 to 70 by the four boxes), less 5% for each enemy but the first, 95% at most. "You prepare to feign death!", or "You fail to feign death!".
2. **The next hit** within 30 s does a quarter more damage, and he falls. If the hit really brings him down, it was no play.
3. **He lies there** as long as he likes (posture 12, knocked down, with the state `feignDeath`: for the posture "lying down" the client has no picture). Enemies turn away; nobody attacks him, by areas neither; poison and bleeding go on, and he regenerates. But who gives death blows gives them to him too: creatures
   of the killing kind, and players he fights with.
4. **`/stand`** (or kneeling, or lying down flat) after 5 s at the earliest. Creatures that are still near and aggressive see him then.

A stimpack heals him there, but doesn't get him up. Who moves lies no longer.

## The rest of Dirty Fighting

| | |
|---|---|
| Panic Shot | a cone; whoever it hits is delayed for 10 s, until he takes damage |
| Low Blow | knocks down |
| Last Ditch | six times the damage, stuns three times in four |
| Ranged and Melee Damage Mitigation 1 | a fifth less of the range between least and most damage |

They were there before (docs/COMBAT.md).

## Underworld

| Box | Does |
|---|---|
| I: Negotiator | understands all languages; 10% off what the recruiters have, 25% as Master Smuggler |
| II: Fast Talker | "loses only half the normal faction penalty for dying in PvP combat ... also only worth half the normal faction award": **nothing**, as nobody loses or gets standing by such a death here |
| III: Sell Out | "I may have some valuable information for you" at a recruiter of the other side: 25 points of standing for 210 to 300 credits, sometimes for nothing. A neutral smuggler can do it on both sides |
| IV: Connections | "I'd like to make a ... donation ... to your cause": 200 points for 20,000 credits or 1000 for 100,000, up to what his rank can have. Not from somebody with more than 200 points on the other side, nor from its members |

Selling brings a tenth of what buying costs, so nothing can be made of going round.

## Searches

The "crackdown" troops in the towns (docs/FACTIONS.md, "City garrisons") stop players for contraband, those of the Empire and those of the Rebels, with the client's own words
(`imperial_presence/contraband_search`).

- **Who:** whoever comes within 12 m of one and isn't in a fight, in one case of four; then not again for half an hour in that zone. Not their enemies, whom they attack anyway, and not their own members, on leave or not
  ("I was going to submit you to a scan, before I recognized you as a Rebel soldier"). `search_rank` is the rank from which they let their own pass: 0, all of them (our own choice; 5 until January 2027).
- **How:** 10 s within 6 m of where he was stopped. Who goes further is called back once ("Halt!") and has 10 s; who comes back is searched anew, who doesn't loses 50 points with that side.
- **Contraband** is spice, sliced weapons and armor (not what was spoilt by slicing), and what only the other side's members may wear, in the inventory, in bags or worn. Nothing is taken away.
- **The fine:** 500 credits and 250 for each thing, 5000 at most, from what he carries and then from the bank. Who can't pay loses 25 points. One of their own is asked in a window; if he refuses, 25 points as well.
- **Who is on leave from the other side** is found out: he is a combatant again and will be attacked.
- **Smugglers** get through unseen: 15% as Novice, 15% more for each box of Underworld, 20% more as Master, so 95%. The best smuggler of a group counts for all its members within 35 m.

`search_chance` = 0 turns the searches off.

## Not there

- Shakedowns in cantinas, patrols, probots that scan, the attack by a "containment team", the bribes and the Jedi's words that the client has.
- Standing for kills among players, and with it Fast Talker.

## Sources

The client: `cbt_spam:feign_*`, `combat_effects:feign_no_combat`, `faction_recruiter`, `base_player:smuggler_scan_*`, `imperial_presence/contraband_search`, `skl_d`, its command table (who feigns lies in a posture from which it lets him get up) and its animations. The
swganh wiki: Feign Death, Underworld I to IV (with a developer's answer on the chances), Contraband with a player's log, Avoid Scans. The notes of 4 September and 16 December 2003, 11 February, 17 March 2004 and 10 February 2005.
