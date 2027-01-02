#!/usr/bin/env python3
"""Tests that what came with migration 406 and later is in the database: INSERT IGNORE leaves out a row whose number is taken, or that names something that
isn't there, without a word. And what a player pays (sf_PlayerCharge, docs/GAMBLING.md). Leaves nothing behind.

    mmoserverdb/setup.sh install          (DB_HOST, DB_PORT, DB_ADMIN_USER)
    content_test.py --port 3310

Needs PyMySQL (as the portal does).
"""
import argparse
import csv
import os
import sys

import pymysql

REFERENCE = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "tools", "reference")
with open(os.path.join(REFERENCE, "gambling_places.csv"), encoding="utf-8") as places:
    MACHINES = sum(1 for _ in csv.DictReader(places))

QUESTIONS = {
    "gambling: the machines": f"SELECT COUNT(*) = {MACHINES} FROM gambling_machines",
    "gambling: in rooms that exist": "SELECT COUNT(*) = 0 FROM gambling_machines m WHERE NOT EXISTS (SELECT 1 FROM cells c WHERE c.id = m.cell_id)",
    "gambling: the commands": "SELECT COUNT(*) = 3 FROM command_table WHERE commandname IN ('bet', 'joinGame', 'leaveGame') AND scripthook = 'script/games/gambling.cs'",
}


# What somebody with so much in cash and in the bank pays: (amount, the cash the zone knows of) -> what comes back, and what he has left.
CHARGES = [
    ((100, 1000), (30, 100), 30, (70, 1000)),
    ((100, 1000), (100, 100), 100, (0, 1000)),
    ((100, 1000), (600, 100), 100, (0, 500)),
    ((100, 1000), (1100, 100), 100, (0, 0)),
    ((100, 1000), (1101, 100), -1, (100, 1000)),
    ((100, 1000), (600, 40), 40, (60, 440)),        # 60 of his cash are spent, which isn't written yet
    ((100, 1000), (600, 400), 100, (0, 500)),
    ((100, 1000), (600, -5), 0, (100, 400)),
    ((100, 1000), (0, 100), -1, (100, 1000)),
    ((100, 1000), (-50, 100), -1, (100, 1000)),
]


def charges(connection, db):
    who = 77000000000001
    wrong = 0
    for (cash, bank), (amount, seen), expected, left in CHARGES:
        db.execute("INSERT INTO inventories (id, credits) VALUES (%s, %s)", (who + 1, cash))
        db.execute("INSERT INTO banks (id, credits) VALUES (%s, %s)", (who + 4, bank))
        db.execute("SELECT sf_PlayerCharge(%s, %s, %s)", (who, amount, seen))
        answer = db.fetchone()[0]
        db.execute("SELECT i.credits, b.credits FROM inventories i INNER JOIN banks b ON (b.id = i.id + 3) WHERE i.id = %s", (who + 1,))
        now = db.fetchone()
        connection.rollback()
        right = answer == expected and now == left
        wrong += not right
        print(("ok    " if right else "WRONG ") + f"{amount} credits of {cash} and {bank}, {seen} seen: {answer}, {now}")
    db.execute("SELECT sf_PlayerCharge(%s, 5, 5)", (who,))
    wrong += db.fetchone()[0] != -1
    return wrong


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--host", default="127.0.0.1")
    parser.add_argument("--port", type=int, required=True)
    parser.add_argument("--user", default="root")
    parser.add_argument("--password", default=os.environ.get("MYSQL_PWD", ""))
    args = parser.parse_args()
    connection = pymysql.connect(host=args.host, port=args.port, user=args.user, password=args.password, database="swganh")
    db = connection.cursor()
    failed = 0
    for what, sql in QUESTIONS.items():
        db.execute(sql)
        right = bool(db.fetchone()[0])
        failed += not right
        print(("ok    " if right else "WRONG ") + what)
    print(f"{len(QUESTIONS)} questions, {failed} wrong")
    return failed + charges(connection, db) > 0


if __name__ == "__main__":
    sys.exit(main())
