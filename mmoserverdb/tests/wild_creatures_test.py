#!/usr/bin/env python3
"""The figures of the wild creatures after migrations 360 and 361, against tools/reference/wild_creatures.csv and wild_armor.csv. Only reads.

    python3 mmoserverdb/tests/wild_creatures_test.py --port 3307 --user root --password ...
"""
import argparse
import csv
import os
import sys

import pymysql

parser = argparse.ArgumentParser()
parser.add_argument("--host", default="127.0.0.1")
parser.add_argument("--port", type=int, default=3306)
parser.add_argument("--user", default="root")
parser.add_argument("--password", default="")
args = parser.parse_args()
db = pymysql.connect(host=args.host, port=args.port, user=args.user, password=args.password, database="swganh").cursor()
wrong = 0


def ask(sql):
    db.execute(sql)
    return db.fetchall()


def expect(what, got, wanted):
    global wrong
    wrong += got != wanted
    print("%s %s%s" % ("ok " if got == wanted else "BAD", what, "" if got == wanted else ": %r, not %r" % (got, wanted)))


here = os.path.dirname(os.path.abspath(__file__))
rows = list(csv.DictReader(open(os.path.join(here, "../../tools/reference/wild_creatures.csv"), encoding="utf-8")))
levels = dict(ask("SELECT id, level FROM non_persistent_npcs"))
lines = {}
for npc, name, value in ask("SELECT v.npc_id, a.name, v.value FROM non_persistent_npc_attributes v JOIN attributes a ON a.id = v.attribute_id"):
    lines.setdefault(npc, {})[name] = value
bad = {"level": 0, "health": 0, "damage": 0, "disease": 0, "middle": 0, "experience": 0}
points = {}
for row in rows:
    npc = int(row["id"])
    has = lines[npc]
    bad["level"] += levels[npc] != int(row["level"])
    bad["health"] += float(has["creature_ham_min"]) != float(row["ham_min"]) or float(has["creature_ham_max"]) != float(row["ham_max"])
    bad["damage"] += float(has["creature_damage_min"]) != float(row["damage_min"]) or float(has["creature_damage_max"]) != float(row["damage_max"])
    bad["disease"] += any(row["attack_" + n] and has.get("spec_atk_" + n) != row["attack_" + n] for n in "12")
    bad["middle"] += any(abs(float(has[k]) - (float(row["ham_min"]) + float(row["ham_max"])) / 2) > 1 for k in ("creature_health", "creature_action", "creature_mind"))
    points.setdefault(levels[npc], set()).add(float(has["creature_xp"]))
order = [max(points[level]) for level in sorted(points)]
bad["experience"] = sum(a > b for a, b in zip(order, order[1:])) + sum(len(p) > 1 for p in points.values())
expect("373 creatures", len(rows), 373)
for what, count in bad.items():
    expect(what, count, 0)
expect("numbers are written as such", ask("SELECT COUNT(*) FROM non_persistent_npc_attributes v JOIN attributes a ON a.id = v.attribute_id "
       "WHERE a.name REGEXP '^creature_(ham|damage)_(min|max)$' AND v.value NOT REGEXP '^[0-9]+([.][0-9]+)?$'")[0][0], 0)
lairs = ask("SELECT MAX(n.level), MAX(IF(a.name = 'lair_min_city_distance', v.value + 0, 0)) FROM lairs l JOIN creature_groups g ON g.creature_group_id = l.creature_group "
            "JOIN non_persistent_npcs n ON n.id = g.creature_id JOIN lair_attributes v ON v.lair_id = l.lair_template JOIN attributes a ON a.id = v.attribute_id "
            "WHERE n.id BETWEEN 5001 AND 5999 AND a.name = 'lair_min_city_distance' GROUP BY l.id")
expect("no strong lair near a town", [r for r in lairs if r[1] < (4500 if r[0] > 50 else 3500 if r[0] > 20 else 2500 if r[0] > 11 else 0)], [])
expect("clones' levels go up", ask("SELECT COUNT(*) FROM dna_levels a JOIN dna_levels b ON b.level > a.level AND (b.pool < a.pool OR b.hit < a.hit)")[0][0], 0)
expect("clones get all of it", ask("SELECT COUNT(*) FROM dna_levels WHERE pools <> 100 OR damage <> 100")[0][0], 0)

armor = {row["id"]: row for row in csv.DictReader(open(os.path.join(here, "../../tools/reference/wild_armor.csv"), encoding="utf-8"))}
resists = ["kinetic", "energy", "blast", "stun", "elemental_heat", "elemental_cold", "elemental_acid", "elemental_electrical"]
lists = {"*": "special_protection", "-": "vulnerability", "": "effectiveness"}
bad = {"armour": 0, "resistances": 0, "attacks": 0, "DNA": 0}
dna = {row[0]: row[1:] for row in ask("SELECT kind, kinetic, energy, blast, stun, elemental_heat, elemental_cold, elemental_acid, elemental_electrical, armored FROM dna_creatures")}
for npc, row in armor.items():
    has = lines[int(npc)]
    bad["armour"] += has.get("armor_rating") != row["rating"]
    wanted, samples = {}, []
    for resist in resists:
        cell = row[resist]
        how = cell[:1] if cell[:1] in ("*", "-") else ""
        if cell:
            wanted["cat_armor_%s.armor_eff_%s" % (lists[how], resist)] = "-" if how == "-" else cell.lstrip("*")
        samples.append(-99 if how == "-" else min(int(cell.lstrip("*") or 0), 60 if resist in ("kinetic", "energy") else 100))
    bad["resistances"] += {k: v for k, v in has.items() if k.startswith("cat_armor")} != wanted
    bad["attacks"] += any(row["attack_" + n] and has.get("spec_atk_" + n) != row["attack_" + n] for n in "12")
    bad["DNA"] += int(npc) in dna and list(dna[int(npc)]) != samples + [int(row["rating"] != "None")]
expect("553 with armour or without", len(armor), 553)
for what, count in bad.items():
    expect(what, count, 0)
# the packs about the towns (366): every planet has some, each with what the zone wants to know of a lair
packs = ask("""SELECT l.id, s.spawn_planet, l.count, (SELECT MAX(n.level) FROM creature_groups g JOIN non_persistent_npcs n ON n.id = g.creature_id WHERE g.creature_group_id = l.creature_group)
               FROM lairs l JOIN spawns s ON s.id = l.creature_spawn_region WHERE EXISTS
               (SELECT 1 FROM lair_attributes v JOIN attributes a ON a.id = v.attribute_id WHERE v.lair_id = l.id AND a.name = 'lair_pack' AND v.value = '1')""")
expect("planets with packs", sorted({row[1] for row in packs}), list(range(10)))
expect("no pack above level 6", [row[0] for row in packs if row[3] > 6], [])
needed = {"lair_invisible": "1", "lair_wave_size": None, "lair_passive_waves": None, "lair_respawn_delay": None, "lair_creatures_max_spawn_distance": "15",
          "creature_health": None, "creature_strength": None, "creature_constitution": None}
bad = []
for pack in packs:
    has = ask("SELECT a.name, v.value FROM lair_attributes v JOIN attributes a ON a.id = v.attribute_id WHERE v.lair_id = %d" % pack[0])
    if len(has) != len(dict(has)) or any(name not in dict(has) or (value and dict(has)[name] != value) for name, value in needed.items()):
        bad.append(pack[0])
expect("packs with all a lair needs, once", bad, [])
expect("packs in an area", ask("SELECT cs.value FROM config_server cs JOIN config_server_attributes a ON a.id = cs.config_attributes_id WHERE a.attribute = 'Packs_Near_Towns'"), (("10",),))

# what the people think of a player (366): the factions' enemies and allies, and whose people are whose
expect("enemies and allies", ask("SELECT COUNT(*), SUM(is_ally) FROM faction_relations"), ((150, 18),))
expect("Jabba's", dict(ask("SELECT o.name, r.is_ally FROM faction_relations r JOIN faction f ON f.id = r.faction_id JOIN faction o ON o.id = r.other_id WHERE f.name = 'jabba'")),
       {"borvo": 0, "valarian": 0, "hutt": 1})
expect("groups of a faction", ask("SELECT COUNT(*) FROM faction_groups")[0][0], 59)
expect("groups that no creature has", ask("""SELECT g.social_group FROM faction_groups g WHERE NOT EXISTS (SELECT 1 FROM non_persistent_npc_attributes v
    JOIN attributes a ON a.id = v.attribute_id AND a.name = 'creature_social_group' WHERE LOWER(v.value) = g.social_group)"""), ())
expect("Jabba's gang west of Mos Eisley", ask("""SELECT COUNT(DISTINCT l.id), SUM(IF(a.name = 'lair_wave_size', v.value, 0)) FROM lairs l
    JOIN lair_attributes v ON v.lair_id = l.id JOIN attributes a ON a.id = v.attribute_id WHERE l.id BETWEEN 30001 AND 30005"""), ((5, 20),))
expect("nobody left of them as townspeople", ask("SELECT COUNT(*) FROM persistent_npcs WHERE planet_id = 8 AND stf_variable_id = 'jabba_thug' AND x BETWEEN 3150 AND 3205 AND z BETWEEN -4825 AND -4650"), ((0,),))
sys.exit(1 if wrong else 0)
