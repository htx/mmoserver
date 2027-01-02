#!/usr/bin/env python3
"""Compares the loot tables of a database (migrations 195 to 200) with what they should give, by loot_odds (docs/LOOT.md).

The numbers below are typed in from docs/LOOT.md, not read from anywhere, so a mistyped chance or pool in a migration
shows. Whoever changes the loot on purpose changes them here too. Three questions:

- Has the loader left out any row ("left out:")? Such things would stop dropping with nothing but a line in the zone's log.
- Do the six level bands and some well-known enemies have the rates, qualities and credits they should have, and no weapon more than its cap?
- Do the dice give what the tables say, for every template (loot_odds --Check)? The seed is fixed: the same tables give the same answer.

It only reads, so any database will do, but a server that has tuned its loot fails, of course.

    loot_rates_test.py build/debug/bin/loot_odds [--host 127.0.0.1] [--port 3306] [--user root] [--kills 20000]

The password comes from MYSQL_PWD.

Needs PyMySQL (as the portal does).
"""
import argparse
import os
import re
import subprocess
import sys
import tempfile

import pymysql

# a level in the band: percent of anything, and of that junk, parts for kits, weapons, clothes, armor
BANDS = {
    5: (20, 45, 25, 12, 14, 4),
    15: (22, 42, 25, 14, 14, 5),
    30: (25, 35, 25, 18, 14, 8),
    55: (30, 26, 20, 24, 16, 14),
    95: (35, 18, 18, 28, 18, 18),
    150: (45, 10, 10, 35, 20, 25),
}
# percent of its weapons and armor that are better, exceptional and legendary
QUALITIES = {5: (5, 0, 0), 15: (8, 0, 0), 30: (12, .05, 0), 55: (20, .2, .02), 95: (30, .4, .04), 150: (40, .25, .025)}
RARE = {"canyon_krayt_dragon": (40, 2, .2), "bull_rancor": (20, 2, .2)}    # and some that are often good
QUALITY_NAMES = ("better", "exceptional", "legendary")
# what a weapon and a piece of armor of each quality may have at most: percent of the standard damage per second, percent of protection; a tick of poison
CAPS = {"ordinary": (100, 60, 0), "better": (139, 60, 0), "exceptional": (200, 60, 120), "legendary": (400, 60, 240)}
POOLS = ("junk", "kit_parts", "arms", "finery", "armor")
SECOND = 1.1            # one more thing in one of ten cases
LOCKED = 5              # percent of the humanoids
DISKS = {"encoded_disk": 1, "message_fragment": .5, "treasure_map": .2}       # docs/DISKS.md
CRYSTALS, PEARLS = 3, 15                                # docs/JEDI.md
ATTACHMENTS = {5: .1, 15: .2, 30: .4, 55: 1, 95: 2, 150: 4}     # percent of them
TWICE = ("blood_crazed_plains_marauder", "force_trained_archaist")        # those who have twice as many
STIMS = 3               # percent of the humanoids; some only have certain ones
STIMS_OF = {"meatlump_buffoon": "stims_meatlump", "desert_swooper": "stims_meatlump", "crimelord": "stims_meatlump", "beldonnas_enforcer": "stims_beldonna",
            "mummer_bully": "stims_pistol", "hidden_daggers_activist": "stims_carbine", "fugitive": "stims_rifle", "flail_boss": "stims_polearm",
            "binayre_chief": "stims_polearm", "dim_u_abbot": "stims_unarmed"}
# what is in each of these pools, each as often as the others
STIM_WEAPONS = {"stims": "pistol carbine rifle onehandmelee twohandmelee polearm unarmed thrown", "stims_meatlump": "pistol carbine twohandmelee",
                "stims_beldonna": "pistol rifle", "stims_pistol": "pistol", "stims_carbine": "carbine", "stims_rifle": "rifle", "stims_polearm": "polearm",
                "stims_unarmed": "unarmed"}
# the usual highest skill mod by level, how many a better, exceptional and legendary thing has, and how likely
MODS = {5: 2, 10: 3, 20: 5, 30: 7, 40: 8, 50: 10, 75: 11, 85: 12, 107: 15, 131: 18, 180: 25}
HOW_MANY = {"better": (25, 1, 1), "exceptional": (100, 1, 3), "legendary": (100, 2, 3)}
MABARI = {"ranged_defense": 3, "stun_defense": 5}       # a reward of Jabba's jobs (docs/JABBA.md)
ALWAYS = {2745: {"carbine_speed": 3}, 616: {"carbine_speed": 3}, 2754: {"pistol_speed": 3}, 2761: {"pistol_speed": 3}, 937: {"pistol_speed": 3},
          640: {"ranged_defense": 5}, 789: {"resistance_disease": 10}, 812: {"resistance_bleeding": 10}, 550: {"resistance_poison": 10},
          917: MABARI, 964: MABARI, 1104: MABARI}

# tailors' parts: 2%, then 70% for each one more, up to eleven (docs/SCHEMATICS.md)
SETS = 2 * sum(.7 ** n for n in range(11))

# name: one of the band's levels (None: no general roll), credits on average, its own junk and percent of it, percent of its own things
NPCS = {
    "meatlump_buffoon": (5, 25, ("junk_meatlump", 70), {"schem_meatlump": 1}),
    "crackdown_stormtrooper": (55, 125, ("junk_soldier", 30), {"imperial_arms": 5, "schem_imperial": 1}),
    "crackdown_dark_trooper": (55, 35 * 5.5, ("junk_soldier", 30), {"imperial_arms": 5, "schem_imperial": 1}),
    "canyon_corsair_captain": (55, 350, ("junk_corsair", 70), {"schem_motor": 1, "recycler_metal": 1}),
    "nightsister_ranger": (95, 712.5, None, {"finery": 4, "nightsister_arms": 4, "heavy_leather": SETS, "heavy_clasps": SETS, "force_crystal": CRYSTALS}),
    "tusken_raider": (15, 60, ("junk_tusken", 30), {"tusken_arms": 6, "tusken_clothes": 5, "schem_tusken": 1, "heavy_leather": SETS, "clothing_treatment": 1, "force_crystal": CRYSTALS}),
    "jawa_warlord": (5, 40, ("junk_jawa", 30), {"jawa": 15, "heavy_leather": SETS}),
    "corsec_trooper": (5, 35, None, {"rogue_corsec": 20}),
    "aakuan_champion": (30, 150, ("junk_aakuan", 70), {"aakuan": 4, "recycler_chemical": 1}),
    "janta_warrior": (95, 800, None, {"janta_arms": 6, "schem_spears": 1, "heavy_leather": SETS, "force_crystal": CRYSTALS}),
    "blood_crazed_plains_marauder": (55, 55 * 7.5, None, {"marauder_arms": 5, "force_crystal": CRYSTALS}),
    "force_trained_archaist": (95, 900, None, {"jedi": 15, "force_crystal": CRYSTALS}),
    # bones and skulls: 60%, then 40% for each one more, up to four
    "canyon_krayt_dragon": (None, 0, None, {"krayt": 60 * (1 + .4 + .4 ** 2 + .4 ** 3), "arms": 2.5, "armor": 2.5, "krayt_pearl": PEARLS}),
    "kliknik_worker": (None, 0, None, {}),
    "imperial_probot_drone": (None, 0, None, {}),
    "bandit": (None, 50, None, {}),                 # the tutorial's pirate
}

# What the swganh wiki's "Wearables List (Game Mechanics)" has as a reward, a perk or from one place that isn't here
# (tools/reference/loot_groups_sql.py): not in the pool of ordinary clothes.
NOT_LOOTED = """jacket_ace_imperial jacket_ace_privateer jacket_ace_rebel double_bandolier mercenary_bandolier multipocket_bandolier
    bodysuit_bwing bodysuit_sarlacc_coverall bodysuit_atat necklace_ice_pendant necklace_nyax goggles_s01 goggles_s02 goggles_s03 goggles_s04
    goggles_s05 goggles_s06 hat_imp_s01 rebreather shirt_s03_rebel robe_prefect_talmont robe_inquisitor""".split()

failures = 0


def expect(what, ok, more=""):
    global failures
    failures += not ok
    if not ok or not more:
        print(("ok    " if ok else "FAIL  ") + what + (": " + more if more else ""))


def promised(level, junk=None, own=None, twice=False, stims="stims"):
    """How many of 1000 kills should bring something from each pool."""
    rates = {}
    if level:
        anything, *shares = BANDS[level]
        rates = {pool: anything * 10 * SECOND * share / 100 for pool, share in zip(POOLS, shares)}
        rates["locked_container"] = LOCKED * 10
        rates.update({pool: percent * 10 for pool, percent in DISKS.items()})
        rates["attachments"] = ATTACHMENTS[level] * 10 * (2 if twice else 1)
        rates[stims] = STIMS * 10
    if junk:
        rates[junk[0]] = rates["junk"] * junk[1] / 100
        rates["junk"] -= rates[junk[0]]
    for pool, percent in (own or {}).items():
        rates[pool] = rates.get(pool, 0) + percent * 10
    return rates


def compare(what, block, credits, rates):
    found = re.search(r"by the tables ([\d.]+)", block)
    expect(f"{what}, credits", found and abs(float(found[1]) - credits) < .06, f"{found and found[1]} instead of {credits:g}")
    tables = {pool: float(rate) for pool, rate in re.findall(r"^  (\w+) +[\d.]+ of 1000; by the tables ([\d.]+)", block, re.M)}
    for pool in sorted(rates.keys() | tables.keys()):
        expect(f"{what}, {pool}", abs(tables.get(pool, 0) - rates.get(pool, 0)) < .011, f"{tables.get(pool, 0):g} instead of {rates.get(pool, 0):g} of 1000")


def compare_quality(what, block, percents):
    tables = {name: float(rate) for name, rate in re.findall(r"^  (\w+) arms +[\d.]+ of 1000; by the tables ([\d.]+)", block, re.M)}
    every = sum(tables.values())
    expect(f"{what}, weapons and armor", every > 0, "" if every > 0 else "none")
    for name, percent in zip(QUALITY_NAMES, percents):
        got = 100 * tables.get(name, 0) / every if every else 0
        # printed with four digits
        expect(f"{what}, {name}", abs(got - percent) < .01 + .0002 * percent, f"{got:.4f} instead of {percent:g} percent")


def check_caps(cursor):
    """The strongest that the tables can roll, against the numbers above."""
    cursor.execute("SELECT quality, CONCAT(what, '.', value), low, high FROM loot_quality_values")
    values, wrong = {}, []
    for quality, what, low, high in cursor.fetchall():
        values.setdefault(quality, {})[what] = (low, high)
        if not 0 <= low <= high:
            wrong.append(f"{quality} {what} from {low} to {high}")
    expect("every range of a quality goes up", values and not wrong, "; ".join(wrong))
    cursor.execute("SELECT name, value FROM loot_settings")
    settings = dict(cursor.fetchall())
    for quality, (power, protection, strength) in CAPS.items():
        has = values.get(quality, {})
        got = has["weapon.power"][1] if "weapon.power" in has else 100 * has["weapon.damage"][1] / has["weapon.seconds"][0]
        expect(f"{quality}: damage per second", abs(got - power) < 1, f"{got:.0f} instead of {power} percent")
        expect(f"{quality}: protection", settings["armor_most"] == protection and has.get("armor.protection", (0, 0))[1] <= protection, f"{settings['armor_most']}")
        most = max([v[1] for k, v in has.items() if k.endswith(".strength")], default=0)
        expect(f"{quality}: a tick", most == strength, f"{most:g} instead of {strength}")
        if strength:
            odd = [kind for kind in ("poison", "fire", "disease") if not has[f"{kind}.strength"][1] * 2 <= has[f"{kind}.total"][1] <= 1000]
            expect(f"{quality}: each kind at least two ticks, at most a pool of 1,000", not odd, " ".join(odd))


def check_mods(cursor):
    """Skill mods: how high, how many, which, and that each does something (it has a number and a line)."""
    cursor.execute("SELECT level, highest FROM loot_mod_values")
    expect("the highest skill mod by level", dict(cursor.fetchall()) == MODS)
    cursor.execute("SELECT quality, value, low, high FROM loot_quality_values WHERE what = 'all' AND value IN ('mods', 'mod_chance')")
    got = {(quality, value): (low, high) for quality, value, low, high in cursor.fetchall()}
    want = {(quality, value): numbers for quality, (chance, low, high) in HOW_MANY.items() for value, numbers in (("mod_chance", (chance, chance)), ("mods", (low, high)))}
    expect("how many skill mods by quality", got == want, "" if got == want else str(got))
    cursor.execute("SELECT m.skillmod_name FROM loot_mods m LEFT JOIN skillmods s USING (skillmod_name) LEFT JOIN attributes a"
                   " ON a.name = CONCAT('cat_skill_mod_bonus.@stat_n:', m.skillmod_name) WHERE s.skillmod_id IS NULL OR a.id IS NULL")
    expect("every skill mod has a number and a line", not cursor.fetchall())
    cursor.execute("SELECT COUNT(*), MAX(weight) FROM loot_mods")
    expect("80 skill mods", cursor.fetchone() == (80, 1))
    cursor.execute("SELECT COUNT(*), MAX(skillmod_id) FROM skillmods")
    expect("their numbers have no gap", len(set(cursor.fetchone())) == 1)
    cursor.execute("SELECT d.item_type_id, SUBSTRING_INDEX(a.name, ':', -1), d.attribute_value FROM item_family_attribute_defaults d"
                   " JOIN attributes a ON a.id = d.attribute_id WHERE a.name LIKE 'cat\\_skill\\_mod\\_bonus.%'"
                   # what is crafted has some as well: only what is looted or a reward of Jabba's jobs
                   " AND (d.item_type_id IN (SELECT item_type_id FROM loot_pool_items) OR d.item_type_id IN (917, 964, 1104))")
    got = {}
    for kind, mod, value in cursor.fetchall():
        got.setdefault(kind, {})[mod] = int(value)
    expect("the looted kinds that always have one", got == ALWAYS, "" if got == ALWAYS else str(got))
    cursor.execute("SELECT social_group FROM loot_rules WHERE mods = 1 AND pool = 'finery' ORDER BY social_group")
    expect("whose clothes always have one", [group for group, in cursor.fetchall()] == ["Nightsister", "Singing Mountain clan"])


def check_fits(cursor):
    """What an attachment goes onto: some well-known things."""
    cursor.execute("SELECT t.object_string, f.attachment_type FROM item_types t LEFT JOIN attachment_fits f ON f.item_type_id = t.id")
    fits = {re.sub(r".*/shared_|\.iff$", "", template): attachment for template, attachment in cursor.fetchall()}
    for name, attachment in {"armor_padded_s01_helmet": 3470, "armor_composite_bicep_l": 3470, "armor_padded_s01_belt": 3470, "jacket_s02": 3471, "belt_s02": 3471,
                             "bandolier_s04": 3471, "wke_skirt_s03": 3471, "skirt_s03": None, "ring_s01": None, "necklace_s01": None, "backpack_s03": None,
                             "polearm_vibro_axe": None}.items():
        got = fits.get(name)
        expect(f"{name} takes the right attachment", got == attachment, "" if got == attachment else f"{got} instead of {attachment}")


def check_stims(cursor):
    """Which stims each pool has, and what is written on them."""
    mod = "SUBSTRING(t.object_string, LENGTH('object/tangible/skill_buff/shared_skill_buff_') + 1)"
    cursor.execute(f"SELECT p.pool, REPLACE({mod}, '.iff', ''), p.weight, p.item_family FROM loot_pool_items p JOIN item_types t ON t.id = p.item_type_id"
                   " WHERE p.pool LIKE 'stims%'")
    got = {}
    for pool, name, weight, family in cursor.fetchall():
        got.setdefault(pool, set()).add((name, weight, family))
    want = {pool: {(f"{weapon}_{what}", 1, 6) for weapon in weapons.split() for what in ("accuracy", "speed")} for pool, weapons in STIM_WEAPONS.items()}
    want["stims"].add(("mask_scent", 1, 6))
    for pool in sorted(got.keys() | want.keys()):
        expect(f"{pool} has the right ones", got.get(pool) == want.get(pool))
    cursor.execute(f"SELECT REPLACE({mod}, '.iff', ''), a.name, d.attribute_value FROM item_types t JOIN item_family_attribute_defaults d"
                   " ON d.item_type_id = t.id AND d.family_id = 6 JOIN attributes a ON a.id = d.attribute_id"
                   " WHERE t.object_string LIKE 'object/tangible/skill\\_buff/%' ORDER BY t.id, d.attribute_order")
    lines = {}
    for name, line, value in cursor.fetchall():
        lines.setdefault(name, []).append((line, value))
    cursor.execute("SELECT skillmod_name FROM skillmods")
    known = {name for name, in cursor.fetchall()}
    odd = [name for name, has in lines.items() if name not in known or has != [
        ("volume", "1"), ("counter_uses_remaining", "5"), ("skill_modifier_1", ""), ("skill_modifier_name", f"@stat_n:{name}"),
        ("skill_modifier_amount", "10"), ("skill_modifier_length", "5 minutes.")]]
    expect("seventeen stims: 5 uses, 10 for 5 minutes, of a skill mod there is", len(lines) == 17 and not odd, " ".join(odd))
    cursor.execute("SELECT COUNT(*), MIN(j.price), MAX(j.price), MIN(j.buyer), MAX(j.buyer) FROM junk_items j JOIN item_types t ON t.id = j.item_type_id"
                   " WHERE t.object_string LIKE 'object/tangible/skill\\_buff/%'")
    expect("the general dealers pay 35 for each", cursor.fetchone() == (17, 35, 35, "misc", "misc"))


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("loot_odds")
    parser.add_argument("--host", default="127.0.0.1")
    parser.add_argument("--port", type=int, default=3306)
    parser.add_argument("--user", default="root")
    parser.add_argument("--kills", type=int, default=20000, help="of each template")
    args = parser.parse_args()
    password = os.environ.get("MYSQL_PWD", "")

    def odds(npc, kills, check=0):
        with tempfile.TemporaryDirectory() as folder:       # it reads config/general.cfg where it is started
            os.mkdir(os.path.join(folder, "config"))
            with open(os.path.join(folder, "config", "general.cfg"), "w") as config:
                config.write(f"DBServer = {args.host}\nDBPort = {args.port}\nDBUser = {args.user}\nDBPass = {password}\n")
            command = [os.path.abspath(args.loot_odds), f"--Kills={kills}", "--Seed=1", f"--Check={check}"] + ([npc] if npc else [])
            run = subprocess.run(command, cwd=folder, capture_output=True, text=True)
        if run.returncode not in (0, 1) or run.stderr:
            sys.exit(f"loot_odds: {run.returncode} {run.stderr}")
        return run

    everybody = odds("%", args.kills, 1)
    left_out = re.findall(r"^left out: .*", everybody.stdout, re.M)
    expect("no row is left out", not left_out, "\n      ".join(left_out))
    blocks = {}
    for block in re.split(r"\n(?=\S)", everybody.stdout):
        if "loot level" in block:
            blocks.setdefault(block.split(" (", 1)[0], block)       # of several with one name the first, the one with the lowest number
    expect("there are templates", len(blocks) > 1000, "" if len(blocks) > 1000 else str(len(blocks)))
    off = [f"{name}: {line.strip()}" for block in re.split(r"\n(?=\S)", everybody.stdout) for name in [block.split(" (", 1)[0]] for line in block.splitlines() if line.endswith("OFF")]
    expect("the dice give what the tables say", everybody.returncode == 0 and not off, "\n      ".join(off))

    bands = [block for block in re.split(r"\n(?=\S)", odds("", 1).stdout) if block.startswith("level ")]
    expect("six bands", len(bands) == len(BANDS), "" if len(bands) == len(BANDS) else str(len(bands)))
    for level, block in zip(BANDS, bands):
        name = block.split(" (", 1)[0]
        expect(f"the band of level {level}", name == f"level {level}", "" if name == f"level {level}" else name)
        compare(name, block, level * min(max(5 + (level - 30) / 10, 5), 10), promised(level))
        compare_quality(name, block, QUALITIES[level])
    for name, percents in RARE.items():
        expect(f"{name} is there", name in blocks, "" if name in blocks else "no such template")
        compare_quality(name, blocks.get(name, ""), percents)
    for name, (level, credits, junk, own) in NPCS.items():
        if name not in blocks:
            expect(name, False, "no such template")
            continue
        before = failures
        compare(name, blocks[name], credits, promised(level, junk, own, name in TWICE, STIMS_OF.get(name, "stims")))
        if failures == before:
            expect(f"{name} has what it should have", True)

    for name, pool in STIMS_OF.items():
        rates = {found: float(rate) for found, rate in re.findall(r"^  (stims\w*) +[\d.]+ of 1000; by the tables ([\d.]+)", blocks.get(name, ""), re.M)}
        expect(f"{name} has {pool}", rates.pop(pool, 0) == STIMS * 10 and not any(rates.values()), "" if name in blocks else "no such template")

    db = pymysql.connect(host=args.host, port=args.port, user=args.user, password=password, database="swganh")
    with db.cursor() as cursor:
        cursor.execute("SELECT t.object_string FROM loot_pool_items p JOIN item_types t ON t.id = p.item_type_id WHERE p.pool = 'finery'")
        clothes = {re.sub(r".*/shared_|\.iff$", "", template) for template, in cursor.fetchall()}
        check_caps(cursor)
        check_mods(cursor)
        check_fits(cursor)
        check_stims(cursor)
    rewards = sorted(clothes.intersection(NOT_LOOTED))
    expect("no rewards among the ordinary clothes", clothes and not rewards, " ".join(rewards) if clothes else "no clothes at all")

    print(f"{failures} failed" if failures else "all right")
    return 1 if failures else 0


if __name__ == "__main__":
    sys.exit(main())
