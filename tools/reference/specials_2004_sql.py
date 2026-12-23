#!/usr/bin/env python3
"""Writes migration 144: the specials' multipliers of 2004, from players' tests.

    python3 tools/reference/specials_2004_sql.py > mmoserverdb/migrations/144_specials_2004.sql

Reads mmoserverdb/reference/players_2004/specials.csv (its README has the
sources) and sets damage_multiplier and delay_multiplier in command_table over
the launch guide's (migration 010) and the base data's. An empty value keeps
what is there. The one-handed moves are left out: see LEFT_OUT.
"""

import csv
import os

HERE = os.path.dirname(os.path.abspath(__file__))
CSV = os.path.join(HERE, "..", "..", "mmoserverdb", "reference", "players_2004", "specials.csv")

# Weak evidence: one table, which is the launch guide's but for Health Hit 1
# and 2, and which the Fencer FAQ contradicts.
LEFT_OUT = "melee1h"

# The command's beginning -> the heading its moves stand under.
GROUPS = [("melee2h", "Two-handed"), ("polearm", "Polearm"), ("unarmed", "Unarmed"), ("saber", "Lightsaber"),
          ("", "Pistol, carbine, rifle, heavy weapons")]

HEADER = """\
-- The specials' damage and delay multipliers of the last patches before the
-- Combat Upgrade, as players measured or listed them between October 2003 and
-- March 2005: mmoserverdb/reference/players_2004 (sources in its README).
-- Written by tools/reference/specials_2004_sql.py; edit that, not this.
--
-- %d specials. Before, those of the launch guide's table had its numbers
-- (migration 010), the others the base data's, the lightsabers' damages rounded
-- to whole numbers. Kept as they were: the one-handed moves (weak evidence), the
-- lightsabers' delays (nobody gives them), and all other columns.
--
-- The zones read the table when they start. Safe to run twice.

START TRANSACTION;
"""


def main():
    rows = [r for r in csv.DictReader(open(CSV, newline="")) if not r["command"].startswith(LEFT_OUT)]
    print(HEADER % len(rows), end="")
    groups = {name: [] for _, name in GROUPS}
    for r in rows:
        groups[next(name for prefix, name in GROUPS if r["command"].startswith(prefix))].append(r)
    for name, moves in groups.items():
        print("\n-- %s" % name)
        for r in moves:
            values = [("damage_multiplier", r["damage"]), ("delay_multiplier", r["delay"])]
            sets = ", ".join("%s = %g" % (column, float(value)) for column, value in values if value)
            note = "  -- disputed" if r["confidence"] == "disputed" else ""
            print("UPDATE command_table SET %s WHERE commandname = '%s';%s" % (sets, r["command"], note))
    print("\nCOMMIT;")


if __name__ == "__main__":
    main()
