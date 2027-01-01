# Slicing

What a smuggler does to weapons, armour, locked containers and mission terminals. Since Dec 2026 (KNOWN_ISSUES #123, #125 to #130, #132).
Numbers marked *reconstructed* follow from sources that don't say it outright, *ours* is our own choice because none says anything.

## The two windows

"Slice" stands in the radial menu of a thing for whoever has learned it. Windows and messages are the client's own
(`string/en/slicing/slicing.stf`).

1. **Four rows:** cut the blue wire, cut the red one, use a molecular clamp, use an analyzer. One of the wires is right.
2. **After the right cut** a second window: the other wire finishes it. Nothing can go wrong any more (reconstructed: only one wire is left).

- **Chance:** a half. A Flow Analyzer Node names the right wire in 75 of 100 cases, each node for itself; a clamp always. Neither skill nor
  the tools' quality changes that (Smuggler FAQ; the developers say so too).
- **Once:** a weapon, piece of armour or container is sliced or spoilt for good, whoever has it afterwards.
- **Closing** a window, walking away or a lost connection is no attempt. "Slice" then begins anew with another wire; what was used up is gone.
- **With him:** the thing has to be in the inventory or in a bag, not worn or held (ours), offered in a trade, in a house or in a factory crate.

| | Skill | Kit | Gives | Experience |
|---|---|---|---|---|
| Locked containers | Novice Smuggler | - | what is in it (#127) | 250 |
| Mission terminals | Slicing I | - | 25-50% more pay for the next list (#126) | 100 |
| Weapons | Slicing II | Weapon Upgrade Kit | damage or speed | 250 |
| Armour | Slicing III | Armor Upgrade Kit | effectiveness or encumbrance | 250 |

A failure gives no experience. The boxes cost 5000, 10000, 25000 and 50000 of it (the client's `skills.iff`).

## Weapons and armour

Which of the two effects it is, the game decides, one as often as the other (players counted 885 to 886 and 1199 to 1214).

| Percent | Damage, speed | Effectiveness | Encumbrance |
|---|---|---|---|
| Slicing II | 10-25 | | |
| Slicing III | 10-25 | 5-20 | 5-30 |
| Slicing IV | 10-30 | 5-30 | 15-40 |
| Master | 15-35 | 11-35 | 20-45 |

From the Smuggler FAQ. How often each percentage comes is reconstructed from the diagram "Way'ev-Da Slicing Graphs" (some 700 to 1000 slices
of each kind): the lowest one, a roll from 0 to a quarter of the range and another from 0 to the rest. So the ends are rare.

- **Damage:** minimum and maximum, decimals dropped. **Speed:** the seconds between two attacks, two decimals.
- **Effectiveness:** every value under "Effectiveness", one decimal, up to 90% at most (patch notes, Publish 4). Special protections and
  vulnerabilities stay as they are (three guides).
- **Encumbrance:** health, action and mind alike, in whole numbers. What it does: `docs/COMBAT.md`, "Worn armour".
- **Ready-made armour** has no encumbrance here ("-"). Half of its slices are for it all the same, and change nothing: the FAQ says so of shield
  generators. A smuggler should tell his customer. `armor_no_encumbrance` = 0 in `slicing_settings` makes all of them effectiveness (ours).
- **Examining** shows the new values and that a smuggler has altered it, not by how much. What is spoilt says so too: that warns a buyer.
- **Insurance** ends with a slice that worked (FAQ), not with a failed one (ours). Condition and wear stay as they are.

Not sliced: lightsabers (patch notes, Publish 9), weapons without damage or speed in the data, clothes (Publish 5), and what protects from
nothing (`armor_rating` "None": three belts, two bandoliers, the marine backpack, a quest's chest plate).

## The tools

| Tool | Uses | Used up |
|---|---|---|
| Precision Laser Knife | 10 | one with each cut |
| Flow Analyzer Node, Molecular Clamp | 1 | when chosen |
| Weapon, Armor Upgrade Kit | 1 | with the wrong first cut or the second one (ours) |

**They only come from crafters**, as far as any source knows. A smuggler makes knife, node and clamp himself, a weaponsmith the weapons' kit, an
armorsmith the armour's. So a smuggler alone can slice containers and terminals, but neither weapons nor armour: on a small server he
needs the bazaar, or the character builder (Items, Tools, Slicing Tools). No NPC sells or drops them.

Nodes and clamps are assembled with the skill mod `spice_assembly`, as the knife (ours, `schematic_assembly_mods`).

## How it works

- `SlicingManager` in the zone knows of a slice only numbers: whose, which thing, the right wire, the window it waits for. Skill, thing and tools
  are looked at again with every answer. The rules are in `Common/SlicingRules.h`.
- With the first cut of a thing the database is asked before the zone looks which wire it is (`sf_SliceCheck`): whatever refuses one wire
  refuses the other too, so nobody learns the right one for nothing. Bags in each other count up to nine deep, here and there.
- One function in the database does each step as a whole (`sf_SliceUse`, `sf_SliceEnd`, `sf_SliceCrate`) and gives the same answer when it is
  asked again. `slice_log` has a line for everything that was sliced or spoilt; its key alone makes a second slice impossible.
- The internal attribute `slice` says what was done ("encumbrance 32", "failed"). No client is told of it.
- The numbers are in `slicing_settings`, `slicing_results` and `slicing_crate_pools`, each with its source (migrations 181 and 182).
- Tests: `mmoserverdb/tests/slicing_test.py`, for a database of its own.

## Not there

- Faction bases' terminals and keypads: the places don't exist. The Corvette's computer is there (`docs/CORVETTE.md`): with Slicing I it starts without its disk.
- Shield generators: here they are only components. Powerups: they do nothing yet.
- A harder repair of sliced goods (the developers mention it, without a number). Searches for them: docs/SMUGGLER.md.
- Disks and plans in containers, attachments and things with skill mods.

## Sources

- **Smuggler FAQ** of the official forums, v1.47 (2 July 2004; Jedi Archives, `star-wars-galaxies-forums/professions/smuggler/`) and v1.5 (March 2005;
  swganh wiki, `Slicing 1 (Source)`).
- **swganh wiki:** `Slicing 2`, `3` and `4 (Source)` (players' tests: nodes, 4184 slices, 166 containers), Way'ev-Da's diagram, the
  chat logs in `Armor Slicing 2` and `4 (Example)`, `Terminal Slicing 2` and `3 (Example)`, `Crafting Slicing Tools`, `Item Decay Source 5` and `6`.
- "The Complete Guide to Armor and Armorcrafting" (JaatoWaals, 2004), "From Novice to Master - How to become a Master Commando" (Ivoni,
  2003 and 2004: grenades can be sliced), The Smuggler's Den and its forum (2003).
- The developers' posts in "Smugglers in SWG: history as written by the devs", and patch notes: July 2003, Publishes 4, 5, 9.
- The Publish 14 client: skills, abilities, all texts.
