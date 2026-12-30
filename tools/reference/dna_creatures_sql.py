#!/usr/bin/env python3
"""Generate migration 353_dna_creatures.sql: what DNA each animal of the server has.

    mariadb -N swganh -e "SELECT n.id, n.stf_variable_id, n.level, n.type, IFNULL(b.machine, 0), GROUP_CONCAT(CONCAT(a.name, '=', v.value) SEPARATOR ';')
        FROM non_persistent_npcs n JOIN non_persistent_npc_attributes v ON v.npc_id = n.id JOIN attributes a ON a.id = v.attribute_id
        LEFT JOIN creature_bodies b ON b.model = n.type WHERE n.stf_file_id = 'mob/creature_names' AND n.id NOT BETWEEN 23001 AND 23069 GROUP BY n.id" > npcs.tsv
    python3 -I tools/reference/dna_creatures_sql.py npcs.tsv > mmoserverdb/migrations/353_dna_creatures.sql

"Rancor DNA will create Rancor-like creatures" (update notes of 16 December 2003): the figures go the way back from the creature's own health, damage,
chance to hit and attacks, with the points that players measured (src/Common/DnaRules.cpp has the same). The creatures here have the figures of the
guides of 2003, which are lower than those of 2004; LEVELS is the difference, and the table dna_levels of migration 352 takes it away again from what
is made of the DNA. (Since migration 360 they are those of 2004: wild_creatures_sql.py calls dna() with 100 percent.) The guides have no resistances:
AVERAGES is what animals of a level had, from players' notes of 2004 and 2005 (docs/BIO_ENGINEER.md); how a kind differs from that is our own choice,
always the same for the same name. Which ones attack from afar says the guide of 2003 (mmoserverdb/reference/prima_ed/creatures.csv).
"""
import csv
import hashlib
import os
import sys

# level: percent of health and of damage that a creature here has of one in 2004 (table dna_levels)
LEVELS = [(1, 100, 100), (8, 100, 100), (10, 100, 80), (12, 84, 60), (14, 60, 50), (16, 52, 48), (20, 41, 52), (25, 39, 55), (30, 38, 54), (35, 43, 55), (40, 48, 60),
          (50, 52, 65), (60, 54, 65), (75, 55, 65), (400, 55, 65)]
POOLS = [(0, 50), (150, 2350), (190, 2950), (200, 3200), (250, 4300), (360, 6500), (400, 7100), (500, 9000), (1000, 18500)]
DAMAGES = [(0, 30), (30, 35), (130, 120), (150, 130), (170, 140), (197, 160), (300, 250), (390, 320), (1000, 810)]
RESISTS = ["kinetic", "energy", "blast", "stun", "elemental_heat", "elemental_cold", "elemental_acid", "elemental_electrical"]
# What animals had on average, by level up to 10, 20, 30, 45 and above: percent of them that are vulnerable to it, percent with a special protection, and
# how much that is. All others have the plain protection of their hide (HIDE).
BANDS = [10, 20, 30, 45, 9999]
AVERAGES = {
    "kinetic": [(0, 4, 12), (3, 36, 14), (1, 66, 27), (3, 64, 42), (0, 79, 46)],
    "energy": [(0, 3, 8), (2, 39, 15), (1, 64, 28), (4, 58, 43), (6, 82, 47)],
    "blast": [(0, 6, 11), (9, 10, 18), (17, 9, 33), (15, 12, 62), (13, 24, 50)],
    "stun": [(97, 0, 0), (87, 1, 35), (83, 4, 61), (54, 12, 57), (34, 11, 71)],
    "elemental_heat": [(1, 3, 14), (20, 15, 28), (34, 30, 49), (24, 44, 63), (8, 65, 67)],
    "elemental_cold": [(1, 2, 13), (21, 11, 25), (35, 25, 49), (28, 35, 60), (23, 47, 77)],
    "elemental_acid": [(1, 2, 10), (28, 9, 31), (55, 16, 50), (40, 29, 53), (11, 24, 67)],
    "elemental_electrical": [(2, 3, 12), (26, 8, 22), (58, 13, 53), (32, 25, 65), (27, 35, 78)],
}
# level from which it is so: steps of 50 fortitude, and as many times 5 percent of plain protection
HIDE = [(15, 1), (21, 2), (26, 3), (29, 4), (35, 5), (40, 6)]
ARMORED_FROM = 41       # level; four of five have light armour from there on
ATTACKS = {
    "Stun Attack": "Stunning Strike", "Dizzy Attack": "Dizzy Strike", "Blind Attack": "Blinding Strike", "Intimidation Attack": "Intimidation",
    "Knockdown Attack": "Knockdown", "Posture Down Attack": "Crippling Strike", "Mild Poison Attack": "Mild Poison", "Mild Disease Attack": "Mild Disease",
}


def back(points, value):
    for (a, x), (b, y) in zip(points, points[1:]):
        if value <= y or (b, y) == points[-1]:
            return min(max(a + (b - a) * (value - x) / (y - x), 1), 990)


def part(level, which):
    for a, b in zip(LEVELS, LEVELS[1:]):
        if level <= b[0]:
            return (a[which] + (b[which] - a[which]) * (max(level, a[0]) - a[0]) / (b[0] - a[0])) / 100


def plain(name):
    return "".join(c for c in name.lower() if c.isalpha())


def shooting():
    """The names of the creatures that attack from afar, from the guide's table."""
    path = os.path.join(os.path.dirname(os.path.abspath(__file__)), "../../mmoserverdb/reference/prima_ed/creatures.csv")
    return {plain(row["name"]) for row in csv.DictReader(open(path, encoding="utf-8")) if row["ranged_attack"] == "yes"}


class Chance:
    """Numbers from 0 to 1 that are always the same for a name."""
    def __init__(self, name):
        self.left = hashlib.sha512(name.encode()).digest() + hashlib.sha512((name + "+").encode()).digest()

    def __call__(self):
        value, self.left = self.left[0] * 256 + self.left[1], self.left[2:]
        return value / 65536


def dna(name, level, lines, shooters):
    number = lambda key, otherwise=0.0: float(lines.get(key) or otherwise)
    roll = Chance(name)
    pool = (number("creature_ham_min") + number("creature_ham_max")) / 2 / part(level, 1)
    body = back(POOLS, pool)
    aggressive = number("creature_is_aggressive") > 0
    # 750 for half of the aggressive and four of five of the others; fierceness counts for how fast a clone gets angry
    chance = roll()
    dependable = (1000 if chance < 0.15 else 750 if chance < 0.7 else 500) if aggressive else (750 if chance < 0.83 else 500)
    fierce = 100 if roll() < (0.6 if aggressive else 0.75) else 200 + 50 * int(roll() * 7)
    stats = [body * (0.96 + 0.08 * roll()), 0, body * (0.96 + 0.08 * roll()), 500, body * (0.96 + 0.08 * roll()),
             min(max((number("creature_tohit", 25) / 100 - 0.19) * 1500, 1), 990), dependable, 500, fierce,
             back(DAMAGES, number("creature_damage_min") / part(level, 2))]
    armored = level >= ARMORED_FROM and (level > 60 or roll() < 0.8)
    steps = max([0] + [step for least, step in HIDE if level >= least])
    band = next(i for i, most in enumerate(BANDS) if level <= most)
    resists, specials = [], 0
    for i, resist in enumerate(RESISTS):
        never, special, mean = AVERAGES[resist][band]
        chance, much = roll() * 100, 0.7 + 0.6 * roll()
        if chance < never:
            resists.append(-99)
        elif chance < never + special:
            resists.append(min(int(mean * much / 5 + 0.5) * 5, 60 if i < 2 else 100))
            specials |= 1 << i
        else:
            resists.append(steps * 5)
    stats[1] = 500 if armored else max(50 * steps, 1)
    attacks = [ATTACKS.get(lines.get(key, ""), lines.get(key, "")) for key in ("spec_atk_1", "spec_atk_2")]
    return stats, resists, specials, armored, float(lines.get("creature_attack_range") or 0) > 10 or plain(name) in shooters, ["" if a == "None" else a for a in attacks]


def main():
    if len(sys.argv) != 2:
        sys.exit(__doc__)
    rows, shooters = [], shooting()
    for line in open(sys.argv[1]):
        kind, name, level, model, machine, text = line.rstrip("\n").split("\t")
        lines = dict(pair.split("=", 1) for pair in text.split(";") if "=" in pair)
        if machine != "0" or lines.get("creature_humanoid", "0") != "0" or "dressed" in model or "creature_ham_min" not in lines:
            continue
        stats, resists, specials, armored, ranged, attacks = dna(name, int(level), lines, shooters)
        rows.append("  (%s, %s, %s, %d, %d, %d, '%s', '%s')" % (kind, ", ".join("%d" % min(max(1, round(s)), 1000) for s in stats), ", ".join(map(str, resists)), specials, armored, ranged,
                                                              attacks[0].replace("'", "''"), attacks[1].replace("'", "''")))
    print("""-- What DNA the animals have, for migration 352 (docs/BIO_ENGINEER.md). Written by tools/reference/dna_creatures_sql.py, which says where it comes from.
--
-- Safe to run twice: rows that are there stay as they are. Run it together with migration 352.
USE swganh;

INSERT IGNORE INTO dna_creatures (kind, hardiness, fortitude, dexterity, endurance, intellect, cleverness, dependability, courage, fierceness, power,
  kinetic, energy, blast, stun, elemental_heat, elemental_cold, elemental_acid, elemental_electrical, specials, armored, ranged, attack_1, attack_2) VALUES""")
    print(",\n".join(rows) + ";")
    print("""
-- Which kinds give milk: the guides have it up to level 11, the others by the list of kinds that players milked ("Milking", swganh wiki),
-- "only female creatures are milkable".
INSERT IGNORE INTO non_persistent_npc_attributes (npc_id, attribute_id, value, `order`)
SELECT n.id, a.id, IF(n.stf_variable_id LIKE 'domestic%', 'milk', 'wild'), 0 FROM non_persistent_npcs n
  INNER JOIN dna_creatures c ON c.kind = n.id INNER JOIN attributes a ON a.name = 'creature_milk'
  WHERE n.stf_variable_id REGEXP '(^|_)(bageraset|bantha|bol|bordok|brackaset|cu_pa|eopie|falumpaset|fambaa|gurnaset|gurreck|humbaba|ikopi|kaadu|paralope|piket|ronto|sharnaff|snorbal|swirl_prong|thune|tybis|verne)(_|$)'
    AND n.stf_variable_id NOT REGEXP '(^|_)(male|stud|stallion|bull)(_|$)';""")


if __name__ == "__main__":
    main()
