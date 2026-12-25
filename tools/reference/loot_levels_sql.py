#!/usr/bin/env python3
"""The garrisons' levels for the loot, a part of migration 195 (docs/LOOT.md).

    mariadb swganh < query > npcs.tsv
    python3 tools/reference/loot_levels_sql.py npcs.tsv

with the query

    SELECT n.stf_variable_id name, n.level,
           MAX(IF(a.name='creature_ham_max', v.value, NULL)) ham,
           MAX(IF(a.name='creature_damage_max', v.value, NULL)) damage,
           MAX(IF(a.name='creature_humanoid', v.value, NULL)) humanoid,
           MAX(IF(a.name='creature_faction_points', v.value, NULL)) garrison
      FROM non_persistent_npcs n
      JOIN non_persistent_npc_attributes v ON v.npc_id = n.id JOIN attributes a ON a.id = v.attribute_id
     WHERE n.family = 8 GROUP BY n.id;

The guide prints all of them as level 1. Both levels are RECONSTRUCTED, from
the HAM and the most damage they have, the lower one of the two:

- creature_loot_level, for the things: where our own humanoid NPCs have as
  much (the middle one of each level). Beyond the strongest of them (level
  95) the last step goes on.
- creature_credits_level, for the credits: where the original's NPCs had as
  much, by their pages on the swganh wiki (WIKI: most of them from
  Allakhazam's bestiary of 2004). A stormtrooper is 25 there, a dark trooper
  35. All but the sharpshooters, snipers, exterminators and elites have the
  very values of one of these pages and its level.
"""

import csv
import statistics
import sys

# level, most HAM, most damage, whose page
WIKI = [
    (13, 1900, 150, "Mos Eisley police officer"),
    (14, 2400, 160, "Imperial noncom"),
    (15, 3000, 170, "Rebel corporal"),
    (16, 3500, 180, "Imperial sergeant"),
    (18, 5000, 180, "Imperial warrant officer II"),
    (20, 6100, 200, "Imperial first lieutenant"),
    (21, 6600, 210, "Rebel army captain"),
    (23, 7700, 230, "scout trooper"),
    (24, 8300, 240, "Rebel colonel"),
    (25, 8800, 250, "stormtrooper"),
    (26, 9400, 260, "assault trooper"),
    (27, 9900, 270, "stormtrooper squad leader"),
    (29, 10100, 290, "stormtrooper commando"),
    (35, 10500, 320, "dark trooper"),
    (40, 11300, 400, "Tusken captain"),
    (53, 13000, 540, "Imperial observer"),
    (72, 15000, 700, "Rebel ensign"),
]
# Less HAM for more damage than anybody else on his level: not a point of the curve.
BOMBARDIER = (25, 7200, 280, "stormtrooper bombardier")

# Far more HAM than anybody else on their level (11,800 at 43 and 44): they would bend the curve.
LEFT_OUT = {("tusken_chief", 43), ("tusken_elite_guard", 44)}


def level_of(value, curve):
    """The level at which the curve, (level, value) rising, has the value."""
    if value <= curve[0][1]:
        return curve[0][0]
    for (low, a), (high, b) in zip(curve, curve[1:]):
        if a < value <= b:
            return low + (high - low) * (value - a) / (b - a)
    (low, a), (high, b) = curve[-2:]
    return high + (high - low) * (value - b) / (b - a)


def rising(points):
    """Without the points that are below one before them."""
    curve = []
    for level, value in sorted(points):
        if not curve or value >= curve[-1][1]:
            curve.append((level, value))
    return curve


def main():
    if len(sys.argv) != 2:
        sys.exit(__doc__)
    with open(sys.argv[1], newline="") as f:
        rows = list(csv.DictReader(f, delimiter="\t"))
    garrisons, others = {}, {}
    for row in rows:
        if "NULL" in (row["ham"], row["damage"]) or row["humanoid"] != "1" or "probot" in row["name"]:
            continue
        stats = (float(row["ham"]), float(row["damage"]))
        if row["garrison"] != "NULL":
            garrisons.setdefault(stats, []).append(row["name"])
        elif (row["name"], int(row["level"])) not in LEFT_OUT:
            others.setdefault(int(row["level"]), []).append(stats)
    ours = [rising((level, statistics.median(s[i] for s in all_)) for level, all_ in others.items()) for i in (0, 1)]
    wiki = [rising((row[0], row[i]) for row in WIKI) for i in (1, 2)]
    pages = {row[1:3]: row[0] for row in WIKI + [BOMBARDIER]}
    lines = []
    for stats, names in sorted(garrisons.items()):
        loot = min(level_of(stats[i], ours[i]) for i in (0, 1))
        credits = pages.get(stats) or min(level_of(stats[i], wiki[i]) for i in (0, 1))
        lines.append("  -- %d HAM, %d damage" % stats)
        for name in sorted(names):
            lines.append("  ('%s', %d, %d)" % (name, round(loot), round(credits)))
    print("\n".join(line if line.startswith("  --") else line + "," for line in lines)[:-1] + ";")


if __name__ == "__main__":
    main()
