#!/usr/bin/env python3
"""Tests what the database has for player cities (migration 365, docs/CITIES.md): the treasury and who may take from it, taxes, residences, what the mayor
places and gets back, the end of a structure with everything in it, the planetary map. What a city may do and when is decided by the ChatServer (city_rules_unittest.cc).

For a database of its own only, as trade_test.py: it makes characters and houses. It refuses port 3306 and a database with characters.

    mmoserverdb/setup.sh install          (DB_HOST, DB_PORT, DB_ADMIN_USER)
    city_test.py --port 3310

Needs PyMySQL (as the portal does).
"""
import argparse
import sys
import threading

import trade_test as base
from trade_test import Db, character, expect

HALL, BANK, HOUSE = 15, 9, 86       # structure_type_data: a city hall, a bank, a small house, all of Tatooine
MAYOR, CLEA, TAVO = (character(n) for n in range(3))


def treasury(db, city):
    """With the lines that aren't counted yet."""
    return int(db.one("SELECT treasury + IFNULL((SELECT SUM(credits) FROM city_ledger WHERE city_id = %s AND counted = 0), 0) FROM player_cities WHERE id = %s", city, city))


def money(db, who, cash, bank):
    db.rows("UPDATE inventories SET credits = %s WHERE id = %s", cash, who + 1)
    db.rows("UPDATE banks SET credits = %s WHERE id = %s", bank, who + 4)


def has(db, who):
    return db.rows("SELECT i.credits, b.credits FROM inventories i, banks b WHERE i.id = %s AND b.id = %s", who + 1, who + 4)[0]


def structure(db, kind, owner, x, z=3000.0):
    return db.one("SELECT sf_DefaultHouseCreate(%s, 0, %s, 8, 0, 0, 0, 1, %s, 5, %s, 'test', 0)", kind, owner, x, z)


def found(db):
    hall = structure(db, HALL, MAYOR, 3000.0)
    db.rows("INSERT INTO player_cities (name, planet_id, hall, x, z, mayor, founded, next_update, election_start, election_end, state) VALUES ('Dustville', 8, %s, 3000, 3000, %s, 1, 1, 1, 1, 1)", hall, MAYOR)
    city = db.one("SELECT id FROM player_cities WHERE hall = %s", hall)
    db.rows("INSERT INTO city_structures (structure_id, city_id, civic) VALUES (%s, %s, 1)", hall, city)
    for who in (MAYOR, CLEA):
        db.rows("INSERT INTO city_citizens (character_id, city_id, joined, last_seen) VALUES (%s, %s, 1, 1)", who, city)
    return city, hall


def book(db):
    expect("ranks", db.rows("SELECT citizens, radius, upkeep FROM city_ranks ORDER BY city_rank"),
           ((10, 150, 35000), (20, 200, 60000), (35, 300, 85000), (55, 400, 110000), (85, 450, 135000)))
    expect("kinds of structures", dict(db.rows("SELECT kind, COUNT(*) FROM city_structure_kinds GROUP BY kind")),
           {"bank": 3, "cantina": 3, "cityhall": 3, "cloning": 3, "garage": 3, "hospital": 3, "large_garden": 4, "medium_garden": 1, "shuttleport": 3, "small_garden": 1, "theater": 3})
    expect("each needs a skill mod that somebody has", db.rows("SELECT k.structure_type FROM city_structure_kinds k WHERE NOT EXISTS (SELECT 1 FROM skillmods m"
                                                              " JOIN skills_skillmods s ON s.skillmod_id = m.skillmod_id WHERE m.skillmod_name = k.mod_name)"), ())
    expect("eight mission terminals, 33 trainers", db.rows("SELECT kind, COUNT(*) FROM city_things WHERE kind < 3 GROUP BY kind"), ((1, 8), (2, 33)))
    expect("decorations are items", db.one("SELECT COUNT(*) FROM city_things t LEFT JOIN item_types i ON i.id = t.what WHERE t.kind = 3 AND i.id IS NULL"), 0)


def credits(db, city):
    money(db, CLEA, 1000, 5000)
    money(db, MAYOR, 0, 0)

    def deposit(who, amount, cash):
        return db.one("SELECT sf_CityDeposit(%s, %s, %s, %s)", city, who, amount, cash)

    def withdraw(who, amount, clock):
        return db.one("SELECT sf_CityWithdraw(%s, %s, %s, %s, 'lamps')", city, who, amount, clock)

    expect("more than she has", (deposit(CLEA, 7000, 1000), deposit(CLEA, 2000, 2000), deposit(CLEA, -5, 0), deposit(CLEA, 0, 0), deposit(CLEA, 100, 200)), (0, 0, 0, 0, 0))
    expect("nothing has moved", (has(db, CLEA), treasury(db, city)), ((1000, 5000), 0))
    expect("a deposit", (deposit(CLEA, 4000, 1000), has(db, CLEA), treasury(db, city)), (1, (0, 2000), 4000))
    expect("no such city", db.one("SELECT sf_CityDeposit(999999, %s, 1, 0)", CLEA), 0)

    db.rows("INSERT INTO city_ledger (city_id, kind, credits) VALUES (%s, 'travel', 100000)", city)
    now = 10 ** 9
    expect("not hers to take", withdraw(CLEA, 10000, now), -1)
    expect("the limits", (withdraw(MAYOR, 9999, now), withdraw(MAYOR, 50001, now)), (-2, -2))
    expect("taken", (withdraw(MAYOR, 50000, now), treasury(db, city), has(db, MAYOR)), (1, 54000, (0, 50000)))
    expect("once a day", (withdraw(MAYOR, 10000, now + 86399), withdraw(MAYOR, 10000, now + 86400)), (-3, 1))
    expect("not more than there is", withdraw(MAYOR, 50000, now + 200000), -4)
    expect("income tax", (db.one("SELECT sf_CityIncomeTax(%s, %s, 1500)", city, CLEA), has(db, CLEA), db.one("SELECT sf_CityIncomeTax(%s, %s, 1500)", city, CLEA)), (1, (0, 500), 0))
    expect("the city pays what it has", (db.one("SELECT sf_CityPay(%s, 45500, 'upkeep', 0, '')", city), treasury(db, city), db.one("SELECT sf_CityPay(%s, 1, 'upkeep', 0, '')", city)), (0, 0, -1))
    expect("treasury and lines agree", db.one("SELECT p.treasury = SUM(l.credits) FROM player_cities p JOIN city_ledger l ON l.city_id = p.id WHERE p.id = %s", city), 1)


def at_once(db, city):
    """Twenty give while the city pays: nothing is lost."""
    for n in range(3, 23):
        money(db, character(n), 1000, 1000)
    before = treasury(db, city)
    dbs = [Db() for _ in range(5)]

    def give(k):
        for n in range(3 + k, 23, 4):
            for _ in range(5):
                dbs[k].one("SELECT sf_CityDeposit(%s, %s, 200, 100)", city, character(n))

    paid = []

    def pay():
        for _ in range(30):
            paid.append(dbs[4].one("SELECT sf_CityPay(%s, 100, 'upkeep', 0, '')", city))

    threads = [threading.Thread(target=give, args=(k,)) for k in range(4)] + [threading.Thread(target=pay)]
    for thread in threads:
        thread.start()
    for thread in threads:
        thread.join()
    expect("nothing is lost", treasury(db, city), before + 20 * 5 * 200 - 100 * sum(p >= 0 for p in paid))
    expect("all have paid", set(has(db, character(n)) for n in range(3, 23)), {(500, 500)})


def residences(db, city):
    house = structure(db, HOUSE, CLEA, 3050.0)
    other = structure(db, HOUSE, CLEA, 5000.0)

    def declare(who, where, clock, at_once=0):
        return db.one("SELECT sf_CityResidence(%s, %s, %s, %s)", who, where, clock, at_once)

    now = 10 ** 9
    expect("somebody else's", declare(TAVO, house, now), 0)
    expect("hers", declare(CLEA, house, now), 1)
    expect("it is already", declare(CLEA, house, now + 10), -2)
    expect("not another one for a day", (declare(CLEA, other, now + 86399), declare(CLEA, other, now + 86400)), (-1, 1))
    expect("one line", db.rows("SELECT structure_id, x FROM character_residences WHERE character_id = %s", CLEA), ((other, 5000.0),))
    db.one("SELECT sf_CityStructureEnd(%s, 0)", other)
    expect("the house is gone: at once", declare(CLEA, house, now + 86401), 1)
    return house


def things(db, city, hall):
    db.rows("INSERT INTO city_ledger (city_id, kind, credits) VALUES (%s, 'deposit', 3500)", city)
    empty = treasury(db, city) - 3500
    before = db.one("SELECT COUNT(*) FROM persistent_npcs WHERE planet_id = 99")
    if empty:
        db.one("SELECT sf_CityPay(%s, %s, 'upkeep', 0, '')", city, empty)
    lamp_type, family = db.rows("SELECT t.what, IFNULL((SELECT item_family FROM items WHERE item_type = t.what LIMIT 1), 6) FROM city_things t WHERE t.kind = 3 LIMIT 1")[0]
    lamp = db.one("SELECT sf_DefaultItemCreate(%s, %s, %s, 0, 99, 0, 0, 0, '')", family, lamp_type, MAYOR + 1)

    def place(which, item=0):
        return db.one("SELECT sf_CityPlace(%s, %s, %s, %s, 0, 3010, 5, 3010, 0, 1, 1)", city, which, MAYOR, item)

    terminal, trainer = place(1), place(105)
    expect("a terminal and a trainer", terminal > 0 and trainer > terminal, True)
    expect("on no planet: the zone puts them up", (db.one("SELECT planet_id FROM terminals WHERE id = (SELECT object_id FROM city_objects WHERE id = %s)", terminal),
                                                    db.one("SELECT planet_id FROM persistent_npcs WHERE id = (SELECT object_id FROM city_objects WHERE id = %s)", trainer)), (99, 99))
    expect("not somebody else's lamp", place(1000 + lamp_type, 5), -2)
    decoration = place(1000 + lamp_type, lamp)
    expect("the lamp lies at the hall", db.one("SELECT parent_id FROM items WHERE id = %s", lamp), hall)
    expect("not enough credits", (place(1), treasury(db, city)), (-1, 500))
    expect("back again", (db.one("SELECT sf_CityTakeAway(%s, %s)", decoration, MAYOR), db.one("SELECT parent_id FROM items WHERE id = %s", lamp)), (1, MAYOR + 1))
    expect("gone", (db.one("SELECT sf_CityTakeAway(%s, 0)", terminal), db.one("SELECT sf_CityTakeAway(%s, 0)", trainer), db.one("SELECT sf_CityTakeAway(%s, 0)", trainer)), (1, 1, 0))
    expect("nothing is left of them", (db.one("SELECT COUNT(*) FROM terminals WHERE planet_id = 99 AND parent_id = 0"), db.one("SELECT COUNT(*) FROM persistent_npcs WHERE planet_id = 99") - before), (0, 0))


def planet_map(db, city, bank):
    def places():
        return {(r[4], r[1]): r[6] for r in db.rows("CALL sp_PlanetaryMapLocations('tatooine')") if "Dust" in str(r[1]) or r[0] == bank}
    expect("not registered: not on the map", places(), {})
    db.rows("UPDATE player_cities SET registered = 1 WHERE id = %s", city)
    expect("registered", {k[0] for k in places()}, {17, 2})
    db.rows("INSERT INTO map_manned (character_id, place_id, planet_id) VALUES (%s, %s, 8)", CLEA, bank)
    expect("manned", sorted(places().values()), [0, 1])


def end(db, city, hall, bank, house):
    cell = db.one("SELECT MIN(id) FROM structure_cells WHERE parent_id = %s", house)
    bag = db.one("SELECT sf_DefaultItemCreate(6, 89, %s, 0, 99, 0, 0, 0, '')", cell)
    inside = db.one("SELECT sf_DefaultItemCreate(6, 89, %s, 0, 99, 0, 0, 0, '')", bag)
    db.rows("UPDATE characters SET parent_id = %s, x = 1, y = 1, z = 1 WHERE id = %s", cell, TAVO)
    expect("a house with a bag and somebody in it", db.one("SELECT sf_CityStructureEnd(%s, 0)", house), 1)
    expect("he stands where it was", db.rows("SELECT parent_id, x, z FROM characters WHERE id = %s", TAVO), ((0, 3050.0, 3000.0),))
    expect("nothing is left", [db.one(f"SELECT COUNT(*) FROM {t} WHERE {c} = %s", v) for t, c, v in (("structures", "ID", house), ("houses", "id", house), ("structure_cells", "parent_id", house),
                                                                                                      ("items", "id", bag), ("items", "id", inside))], [0] * 5)
    deed = db.one("SELECT sf_DefaultItemCreate(15, 1562, %s, 0, 99, 0, 0, 0, '')", bank)
    expect("the bank's deed goes to the mayor", (db.one("SELECT sf_CityStructureEnd(%s, %s)", bank, MAYOR), db.one("SELECT parent_id FROM items WHERE id = %s", deed)), (1, MAYOR + 1))
    expect("twice", db.one("SELECT sf_CityStructureEnd(%s, 0)", bank), 0)
    db.rows("DELETE FROM player_cities WHERE id = %s", city)
    expect("nothing of the city is left", [db.one(f"SELECT COUNT(*) FROM city_{t} WHERE city_id = %s", city) for t in ("citizens", "structures", "objects", "bans", "rights")], [0] * 5)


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
    book(db)
    city, hall = found(db)
    bank = structure(db, BANK, MAYOR, 3020.0)
    db.rows("INSERT INTO city_structures (structure_id, city_id, civic) VALUES (%s, %s, 1)", bank, city)
    credits(db, city)
    at_once(db, city)
    house = residences(db, city)
    things(db, city, hall)
    planet_map(db, city, bank)
    end(db, city, hall, bank, house)
    for what, n in sorted(base.counts.items()):
        print(f"{what}: {n}")
    print(f"{len(base.failures)} FAILED" if base.failures else "all right")
    sys.exit(1 if base.failures else 0)


if __name__ == "__main__":
    main()
