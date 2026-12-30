#!/usr/bin/env python3
"""Generate migration 360_wild_creatures.sql: the strength that wild creatures above level 11 had from December 2003 on.

    Q="mariadb -N swganh -e"
    $Q "SELECT n.id, n.stf_variable_id, n.level, n.type, IFNULL(b.machine, 0), GROUP_CONCAT(CONCAT(a.name, '=', v.value) SEPARATOR ';')
        FROM non_persistent_npcs n JOIN non_persistent_npc_attributes v ON v.npc_id = n.id JOIN attributes a ON a.id = v.attribute_id
        LEFT JOIN creature_bodies b ON b.model = n.type WHERE n.stf_file_id = 'mob/creature_names' AND n.id NOT BETWEEN 23001 AND 24999 GROUP BY n.id" > npcs.tsv
    $Q "SELECT l.id, l.creature_spawn_region, l.lair_template, l.count, GROUP_CONCAT(DISTINCT g.creature_id), (SELECT GROUP_CONCAT(CONCAT(a.name, '=', v.value) SEPARATOR ';')
        FROM lair_attributes v JOIN attributes a ON a.id = v.attribute_id WHERE v.lair_id = l.lair_template)
        FROM lairs l JOIN creature_groups g ON g.creature_group_id = l.creature_group GROUP BY l.id, l.creature_spawn_region" > lairs.tsv
    $Q "SELECT * FROM dna_creatures" > dna.tsv
    python3 -I tools/reference/wild_creatures_sql.py npcs.tsv lairs.tsv dna.tsv > mmoserverdb/migrations/360_wild_creatures.sql

from a database at migration 359. wild_creatures.csv has the figures: level, health and damage as the swganh wiki's pages of the species have them
("Rancor (Species)" and so on); the twelve that the wiki doesn't know have what is typical of its creatures of their level. What follows from the
level (experience, where lairs are and how much they take) goes by the rules of planet_lairs_sql.py; the DNA by those of dna_creatures_sql.py.
"""
import csv
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import dna_creatures_sql as dna     # noqa: E402

# planet_lairs_sql.py: from this level on, so far from the next town, so many lairs of a kind. Not below level 12: nothing changes there.
BANDS = [(12, 2500, 4), (21, 3500, 3), (51, 4500, 2)]
LAIR_HP_PER_LEVEL, LAIR_HP_MAX = 1500, 100000       # with migration 131
# What creatures have on average, in dna_levels: level, health, least damage. Up to 10 as they were.
TYPICAL = [(12, 1300, 130), (14, 2200, 150), (16, 3200, 170), (20, 5000, 190), (25, 7000, 240), (30, 9300, 290), (35, 9800, 320), (40, 10300, 340),
           (50, 10950, 400), (60, 12500, 430), (75, 13500, 540)]


def band(level):
    return [b for b in BANDS if level >= b[0]][-1]


def pairs(text):
    return dict(p.split("=", 1) for p in text.split(";") if "=" in p)


def number(text):
    return ("%g" % float(text)) if float(text) < 100000 else "%d" % float(text)


def main():
    if len(sys.argv) != 4:
        sys.exit(__doc__)
    new = {row["id"]: row for row in csv.DictReader(open(os.path.join(HERE, "wild_creatures.csv"), encoding="utf-8"))}
    npcs = {}
    for line in open(sys.argv[1]):
        kind, name, level, model, machine, text = line.rstrip("\n").split("\t")
        npcs[kind] = (name, int(level), model, machine, pairs(text))

    # experience by level: the guide's, evenly between its levels
    points = {}
    for name, level, model, machine, lines in npcs.values():
        if "creature_xp" in lines and "creature_ham_min" in lines and lines.get("creature_humanoid", "0") == "0":
            points.setdefault(level, []).append(float(lines["creature_xp"]))
    points = {level: sorted(v)[len(v) // 2] for level, v in points.items()}

    def experience(level):
        if level in points:
            return round(points[level])
        low, high = max(l for l in points if l < level), min(l for l in points if l > level)
        return round(points[low] + (points[high] - points[low]) * (level - low) / (high - low))

    rows = []
    for kind, row in new.items():
        name, level, _, _, lines = npcs[kind]
        assert name == row["name"] and level == int(row["level_before"]), kind
        to = int(row["level"])
        rows.append("(%s,%d,%d,%s,%s,%s,%s,%s,%s,%s,%s,%s,%d,%s,%s)" % (
            kind, level, to, number(lines["creature_ham_min"]), row["ham_min"], number(lines["creature_ham_max"]), row["ham_max"], lines["creature_damage_min"],
            row["damage_min"], lines["creature_damage_max"], row["damage_max"], number(lines["creature_xp"]), experience(to) if to != level else float(lines["creature_xp"]),
            "'%s'" % row["attack_1"] if row["attack_1"] else "NULL", "'%s'" % row["attack_2"] if row["attack_2"] else "NULL"))

    lairs, seen = [], set()
    for line in open(sys.argv[2]):
        lair, region, template, count, creatures, text = line.rstrip("\n").split("\t")
        lines, creatures = pairs(text), creatures.split(",")
        if not any(c in new for c in creatures):
            continue
        before = max(npcs[c][1] for c in creatures if c in npcs)
        after = max(int(new[c]["level"]) if c in new else npcs[c][1] for c in creatures if c in npcs)
        if before == after or before < 12 or template in seen:
            continue
        seen.add(template)
        old, now = band(before), band(after)
        points_before, points_after = min(before * LAIR_HP_PER_LEVEL, LAIR_HP_MAX), min(after * LAIR_HP_PER_LEVEL, LAIR_HP_MAX)
        # only what follows the rules; other lairs have a place and a count of their own
        lairs.append("(%s,%s,%s,%d,%d,%d,%d,%d,%d,%d,%d)" % (
            lair, region, template, old[1], now[1], old[2], now[2], points_before, points_after, experience(before), experience(after)))

    # The DNA of all animals, from figures that are those of 2004 now.
    dna.LEVELS = [(1, 100, 100), (400, 100, 100)]
    shooters, samples = dna.shooting(), []
    old = {l.split("\t")[0]: l.rstrip("\n").split("\t") for l in open(sys.argv[3])}
    for kind, (name, level, model, machine, lines) in npcs.items():
        if kind not in old:
            continue
        lines = dict(lines)
        if kind in new:
            row = new[kind]
            level = int(row["level"])
            lines.update(creature_ham_min=row["ham_min"], creature_ham_max=row["ham_max"], creature_damage_min=row["damage_min"])
            for which in "12":
                if row["attack_" + which]:
                    lines["spec_atk_" + which] = row["attack_" + which]
        stats, resists, specials, armored, ranged, attacks = dna.dna(name, level, lines, shooters)
        values = ["%d" % min(max(1, round(s)), 1000) for s in stats] + [str(r) for r in resists] + ["%d" % specials, "%d" % armored, "%d" % ranged] + attacks
        if values != old[kind][1:]:
            samples.append("(%s,%s,'%s','%s')" % (kind, ",".join(values[:-2]), values[-2].replace("'", "''"), values[-1].replace("'", "''")))

    text = open(os.path.join(HERE, "wild_creatures.sql.in"), encoding="utf-8").read()
    print(text.replace("@CREATURES@", ",\n".join("  " + r for r in rows)).replace("@LAIRS@", ",\n".join("  " + r for r in lairs))
          .replace("@DNA@", ",\n".join("  " + r for r in samples)).replace("@LEVELS@", ", ".join("(%d, 100, 100, %d, %d)" % t for t in TYPICAL)), end="")


if __name__ == "__main__":
    main()
