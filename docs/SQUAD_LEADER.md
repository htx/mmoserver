# Squad leaders

What a squad leader does for his group. Since Dec 2026 (KNOWN_ISSUES #294). Numbers are in the table `squad_settings` (migration 355), each with its source; those marked
*reconstructed* there are ours, as nobody wrote them down.

**He has to lead the group** for everything here. The passive mods count for all members and himself on whatever planet he is, the orders for those on his planet.

## What his skills add without an order

| Mod | Boxes | Does |
|---|---|---|
| `group_slope_move` 60 | Mobility I, III, Master | uphill and crawling (docs/COMBAT.md, "Terrain negotiation and Burst Run") |
| `group_burst_run` 60 | Mobility II, IV, Master | Burst Run costs less |
| `group_melee_defense` 30, `group_ranged_defense` 30 | Leadership II, III; Tactics II, IV; Master | that many points of defense more for each member; together with the own ones up to 125 |

## Orders

| Command | Box | Does | Costs action and mind |
|---|---|---|---|
| `/sysgroup` text | Novice | "Squad Leader Mira: text" in the middle of everybody's screen; colour codes work | - |
| `/steadyaim` | Strategy I | 40 points of accuracy more, and his mod `steadyaim` (10), for the next attack within 30 s, with any weapon | 252 |
| `/volleyfire` | Strategy III | every member who fights with a pistol, carbine or rifle within 64 m of the target gives his next attack to the leader's target, and goes on with his own | 50, 100 and 25 health |
| `/formup` | Leadership I | takes dizzy and stunned from everybody. Not while he is dizzy himself | 100 |
| `/boostmorale` | Leadership IV | shares the wounds of health, of action and of mind evenly, each pool for itself | 68 |
| `/rally` | Tactics I | for a minute, for members and their pets within 65 m: 20 points of accuracy and of both defenses, 10 against states | 275 |
| `/retreat` | Tactics III | 20 s of Burst Run for everybody but himself, which costs them nothing and doesn't touch their own; again after 20 s | 375 |

- **The cost** grows by a tenth for each member besides him, and shrinks with his quickness and focus as that of any move. The wiki has only guesses for how it grows ("i will assume its a +1
  multiplier per person"): with that nobody could give an order to twenty.
- **Rally and volley can fail**, as the client's texts say: 80% and 60% (and the mod `volley`, 10) less 1.25 for each member. The cost is paid.
- **He calls it out:** "Stay on target..." with Steady Aim, "I'll hold them off, you get out of here!" with Retreat, once in 30 s. `/setsteadyaim`, `/setformup`, `/setboostmorale` and `/setretreat` with a text
  change that, without one there is silence. They are kept (`character_calls`).
- **Wounds** are never lost by sharing: who has no room for his share leaves it to the others (`Common/SquadRules.h`). The dead take no part.
- **Who runs already** doesn't run faster by a retreat. In the original the two multiplied, which the wiki calls a bug.
- **Rallied** players can't drag or revive (the client's command table); harvesting isn't stopped here. It doesn't outlive a logout or a journey.

## Experience

Twice the combat experience that all members get for something that dies, his own included ("SL xp= (collective combat xp of group) x 2": wiki). For that he needs a second member, and has to be within the 80 m in
which everybody gets it: our own choice, or he could stay in the cantina.

## Not there

- Members' droids and hired soldiers aren't rallied.
- `/setformation` is for ships and does nothing.

## Sources

The swganh wiki: the pages of the seven commands, Squad Leader (Profession), and "Volley Fire Context 2 (Source)", a squad leader's guide of October 2004. The client: `cmd_d`, `cbt_spam`, `combat_effects`, `squad_leader`, its
command table and skills.
