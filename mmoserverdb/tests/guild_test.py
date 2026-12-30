#!/usr/bin/env python3
"""Tests what the database has for guilds (migrations 348 to 350, docs/GUILDS.md): one guild a character and one name a guild, what goes with a guild that
is disbanded, "guild:ABC" on the lists of houses, the terminal of the Tatooine hall. What members may do is decided by the ChatServer (guild_rules_unittest.cc).

For a database of its own only, as trade_test.py: it makes characters and houses. It refuses port 3306 and a database with characters.

    mmoserverdb/setup.sh install          (DB_HOST, DB_PORT, DB_ADMIN_USER)
    guild_test.py --port 3310

Needs PyMySQL (as the portal does).
"""
import argparse
import sys

import pymysql

import trade_test as base
from trade_test import Db, character, expect


def refused(db, sql, *args):
    try:
        db.rows(sql, *args)
        return False
    except pymysql.err.IntegrityError:
        return True


def found(db, name, abbreviation, leader, *members):
    db.rows("INSERT INTO guilds (name, abbreviation, leader, created, next_check) VALUES (%s, %s, %s, 1, 1)", name, abbreviation, leader)
    guild = db.one("SELECT id FROM guilds WHERE name = %s", name)
    for who in (leader,) + members:
        db.rows("INSERT INTO guild_members (character_id, guild_id, joined, last_seen) VALUES (%s, %s, 1, 1)", who, guild)
    return guild


def tables(db, foxes, sand):
    mira, clea, tavo, vera = (character(n) for n in range(4))
    expect("ids can't be a character's", 1000 < foxes < sand < 1000000, True)
    expect("a name is taken, however it is written", refused(db, "INSERT INTO guilds (name, abbreviation, leader, created, next_check) VALUES ('desert FOXES', 'X', 1, 1, 1)"), True)
    expect("an abbreviation, too", refused(db, "INSERT INTO guilds (name, abbreviation, leader, created, next_check) VALUES ('Others', 'fox', 1, 1, 1)"), True)
    expect("nobody is in two", refused(db, "INSERT INTO guild_members (character_id, guild_id, joined, last_seen) VALUES (%s, %s, 1, 1)", clea, sand), True)
    expect("no member of no guild", refused(db, "INSERT INTO guild_members (character_id, guild_id, joined, last_seen) VALUES (%s, 999999, 1, 1)", vera), True)
    expect("the setting", db.rows("SELECT c.value FROM config_server c JOIN config_server_attributes a ON a.id = c.config_attributes_id WHERE a.attribute = 'Guild_Min_Members'"), (("5",),))
    expect("nobody is called guild", db.one("SELECT COUNT(*) FROM name_reserved WHERE name = 'guild'"), 1)


def lists(db, foxes, sand):
    mira, clea, tavo, vera = (character(n) for n in range(4))
    house = db.one("SELECT sf_DefaultHouseCreate(47, 0, %s, 8, 0, 0, 0, 1, 1000, 5, 1000, 'hall', 0)", tavo)
    first = {n: name.lower() for n, name in ((n, db.one("SELECT firstname FROM characters WHERE id = %s", character(n))) for n in range(4))}

    def change(what, name, which):
        return db.one(f"SELECT sf_{what}PermissionList(%s, %s, %s)", house, name, which)

    expect("not on it", change("Check", first[1], "ENTRY"), 2)
    expect("a guild", change("Add", "guild:fox", "ENTRY"), 0)
    expect("twice", change("Add", "Guild:FOX", "ENTRY"), 2)
    expect("no such guild", change("Add", "guild:NOPE", "ENTRY"), 1)
    expect("no name", change("Add", "guild:", "ENTRY"), 1)
    expect("not on the admin list", (change("Add", "guild:FOX", "ADMIN"), change("Add", "guild:FOX", "VENDOR"), change("Add", "guild:FOX", "HOPPER")), (1, 1, 1))
    expect("its members, and nobody else", [change("Check", first[n], "ENTRY") for n in range(4)], [0, 0, 3, 2])
    expect("not as an admin", change("Check", first[0], "ADMIN"), 2)
    expect("somebody by name", (change("Add", first[3], "ENTRY"), change("Check", first[3], "ENTRY"), change("Remove", first[3], "ENTRY"), change("Check", first[3], "ENTRY")), (0, 0, 0, 2))
    expect("the owner's guild banned: he is still the owner", (change("Add", "guild:SAND", "BAN"), change("Check", first[2], "BAN")), (0, 3))
    expect("the owner can't be", change("Add", first[2], "BAN"), 4)
    expect("off again", (change("Remove", "guild:FOX", "ENTRY"), change("Check", first[1], "ENTRY"), change("Remove", "guild:FOX", "ENTRY")), (0, 2, 2))
    expect("the terminal is in the lobby", db.rows("SELECT t.parent_id - (SELECT MIN(id) FROM structure_cells WHERE parent_id = %s), ROUND(t.x, 1), ROUND(t.z, 1) FROM terminals t"
                                                   " JOIN structure_cells c ON c.id = t.parent_id WHERE c.parent_id = %s AND t.terminal_type = 21", house, house), ((1, -10.3, 10.3),))
    return house


def gone(db, foxes, sand, house):
    vera = character(3)
    db.rows("INSERT INTO guild_enemies VALUES (%s, %s), (%s, %s)", foxes, sand, sand, foxes)
    db.rows("INSERT INTO guild_sponsored (character_id, guild_id, sponsor) VALUES (%s, %s, %s)", vera, sand, character(2))
    db.rows("INSERT INTO guild_halls (structure_id, guild_id) VALUES (%s, %s)", house, sand)
    db.rows("DELETE FROM guilds WHERE id = %s", sand)
    expect("nothing of it is left", [db.one(f"SELECT COUNT(*) FROM guild_{t} WHERE guild_id = %s", sand) for t in ("members", "enemies", "sponsored", "halls")], [0, 0, 0, 0])
    expect("nor in other guilds' wars", db.one("SELECT COUNT(*) FROM guild_enemies"), 0)
    expect("the other is as it was", db.one("SELECT COUNT(*) FROM guild_members WHERE guild_id = %s", foxes), 2)


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--host", default="127.0.0.1")
    parser.add_argument("--port", type=int, required=True)
    parser.add_argument("--user", default="root")
    parser.add_argument("--password", default="")
    base.args = args = parser.parse_args()
    if args.port == 3306:
        sys.exit("not on port 3306: this test needs a database of its own")
    db = Db()
    base.setup(db)
    foxes = found(db, "Desert Foxes", "FOX", character(0), character(1))
    sand = found(db, "Sand People's Friends", "SAND", character(2))
    tables(db, foxes, sand)
    house = lists(db, foxes, sand)
    gone(db, foxes, sand, house)
    for what, n in sorted(base.counts.items()):
        print(f"{what}: {n}")
    print(f"{len(base.failures)} FAILED" if base.failures else "all right")
    sys.exit(1 if base.failures else 0)


if __name__ == "__main__":
    main()
