#!/usr/bin/env python3
"""Tests the functions of players' vendors (sf_Vendor*, migrations 162 to 164) with
many connections at once: all vendors due in the same minute while their owners pay and
withdraw, vendors that end while somebody trades there, and what becomes of the goods.

For a database of its own only, as trade_test.py: it makes characters and things. It
refuses port 3306 and a database with characters.

    mmoserverdb/setup.sh install          (DB_HOST, DB_PORT, DB_ADMIN_USER)
    vendor_test.py --port 3310 [--seed 1]

Needs PyMySQL (as the portal does).
"""
import argparse
import collections
import queue
import random
import sys
import threading

import pymysql

import trade_test as base
from trade_test import BANK_ID, DAY, Db, INVENTORY, character, expect

CONNECTIONS = 16      # as many as a server has
OWNERS, BUYERS = 30, 10
EACH = 10             # vendors of one owner
CASH, BANK = 50000, 50000
HOUR = 3600
FULL = 15000          # points of a whole vendor
FIRST_VENDOR = 5000000000
HOUSE = 4000000000    # one for all of them, of the first buyer's


def vendor(n):
    return FIRST_VENDOR + n


def owner_of(n):
    return character(n // EACH)


def buyer(n):
    return character(OWNERS + n % BUYERS)


def setup(db):
    if db.one("SELECT COUNT(*) FROM characters"):
        sys.exit("this database has characters: the test wants one of its own")
    db.rows("UPDATE galaxy SET global_Tick_Count = 5000000000000 WHERE galaxy_id = 2")
    db.rows("SET foreign_key_checks = 0")
    for n in range(OWNERS + BUYERS):
        who = character(n)
        db.rows("INSERT INTO characters (id, account_id, galaxy_id, firstname, lastname, race_id, planet_id) VALUES (%s, 1, 2, %s, 'Test', 0, 8)", who, f"Keeper{n}")
        db.rows("INSERT INTO inventories VALUES (%s, 1, %s)", who + INVENTORY, CASH)
        db.rows("INSERT INTO banks VALUES (%s, %s, 8)", who + BANK_ID, BANK)
    # all master merchants, every third without Efficiency II and what comes after it: he pays
    # more, and has more vendors than he may, so he can't sell
    db.rows("INSERT INTO character_skills SELECT c.id, s.skill_id FROM characters c JOIN skills s"
            " ON s.skill_name LIKE 'crafting_merchant%%' OR s.skill_name LIKE 'crafting_artisan%%'")
    db.rows("DELETE k FROM character_skills k JOIN skills s ON s.skill_id = k.skill_id"
            " WHERE (k.character_id - %s) DIV 1000 %% 3 = 0 AND s.skill_name IN ('crafting_merchant_sales_02', 'crafting_merchant_sales_03',"
            " 'crafting_merchant_sales_04', 'crafting_merchant_master')", base.FIRST)
    db.rows("INSERT INTO structures (ID, Type, oX, oY, oZ, oW, x, y, z, name, owner, currentRessource, `condition`, zone)"
            " VALUES (%s, 86, 0, 0, 0, 1, 1500, 0, -4500, 'Mall', %s, 0, 0, 8)", HOUSE, buyer(0))
    now = db.clock()
    for n in range(OWNERS * EACH):
        db.rows("INSERT INTO items (id, parent_id, item_family, item_type) VALUES (%s, %s, 32, 1)", vendor(n), HOUSE + 1)
        db.rows("INSERT INTO vendors (id, owner_id, kind, design, name, state, structure_id, cell_id, planet_id, x, z, created_at, charged_until, empty_since, vendor_condition)"
                " VALUES (%s, %s, 0, 1, %s, 2, %s, %s, 8, 1500, -4500, %s, %s, %s, %s)", vendor(n), owner_of(n), f"Vendor {n}", HOUSE, HOUSE + 1, now, now, now, FULL)
    db.rows("SET foreign_key_checks = 1")


def rate(n):
    return 15 if n // EACH % 3 == 0 else 9


# the vendors of those who can sell
SHOPS = [n for n in range(OWNERS * EACH) if rate(n) == 9]


def goods(db, n, count, price=10):
    """Things for sale at a vendor."""
    things = []
    for _ in range(count):
        db.rows("INSERT INTO items (parent_id, item_family, item_type) VALUES (%s, 6, 89)", owner_of(n) + INVENTORY)
        things.append(db.cur.lastrowid)
        line = db.one("SELECT sf_VendorSell(%s, 7, %s, %s, %s, 0, 'Melon', '', '', 0)", things[-1], owner_of(n), vendor(n), price)
        expect(f"a thing for sale at vendor {n}", line > 0, True)
    return things


def total(db):
    return int(db.one("SELECT (SELECT SUM(credits) FROM inventories) + (SELECT SUM(credits) FROM banks) + (SELECT SUM(pool) FROM vendors)") + account(db))


def account(db):
    return int(db.one("SELECT account_credits FROM galaxy_account WHERE galaxy_id = 2 AND account_type = 22"))


def books(db, what, wanted):
    expect(f"{what}: all credits", total(db), wanted)
    expect(f"{what}: things that aren't where their listing is", db.rows(
        "SELECT a.auction_id FROM commerce_auction a LEFT JOIN items i ON i.id = a.auction_id WHERE a.type <> 3 AND NOT i.parent_id <=> a.bazaar_id"), ())
    expect(f"{what}: listings at a vendor that is gone", db.rows(
        "SELECT a.auction_id FROM commerce_auction a JOIN vendors v ON v.id = a.bazaar_id WHERE v.state = 3 AND a.type <> 3"), ())
    expect(f"{what}: things at a vendor without a listing", db.rows(
        "SELECT i.id FROM items i JOIN vendors v ON v.id = i.parent_id LEFT JOIN commerce_auction a ON a.auction_id = i.id WHERE a.auction_id IS NULL"), ())


def spread(dbs, jobs, again=False):
    """All jobs, each on the next free connection. Without again an error is an error."""
    waiting, answers, errors = queue.Queue(), {}, collections.Counter()
    for job in jobs:
        waiting.put(job)

    def run(db):
        while True:
            try:
                key, sql, values = waiting.get_nowait()
            except queue.Empty:
                return
            try:
                if again:
                    answers[key] = db.one(sql, *values)
                else:
                    db.cur.execute(sql, values)
                    answers[key] = db.cur.fetchall()[0][0]
            except pymysql.err.Error as e:
                errors[f"{sql.split('(')[0]}: {e.args[0]} {e.args[1]}"] += 1

    threads = [threading.Thread(target=run, args=(db,)) for db in dbs]
    for t in threads:
        t.start()
    for t in threads:
        t.join()
    return answers, errors


def tick(n):
    return ("tick", n), "SELECT sf_VendorTick(%s)", (vendor(n),)


def all_due(db, dbs, rnd):
    """Every vendor owes an hour. Every fourth has nothing in its pool; at every third
    its owner pays 500, cash and bank, and takes 200 out again."""
    everyone = range(OWNERS * EACH)
    empty = [n for n in everyone if n % 4 == 1]
    busy = [n for n in everyone if n % 3 == 1]
    for hour in range(3):
        db.rows("UPDATE vendors SET charged_until = %s, pool = IF((id - %s) %% 4 = 1, 0, 1000), vendor_condition = %s", db.clock() - HOUR, FIRST_VENDOR, FULL)
        before, taxes = total(db), account(db)
        jobs = [tick(n) for n in everyone] + [tick(n) for n in rnd.sample(everyone, 50)]
        jobs += [(("pay", n), "SELECT sf_VendorPay(%s, %s, 500, 300, %s)", (vendor(n), owner_of(n), 1000 * hour + n + 1)) for n in busy]
        rnd.shuffle(jobs)
        jobs += [(("take", n), "SELECT sf_VendorTake(%s, %s, 200, %s)", (vendor(n), owner_of(n), 1000000 + 1000 * hour + n + 1)) for n in busy]
        answers, errors = spread(dbs, jobs)
        expect(f"hour {hour}: errors", dict(errors), {})
        expect(f"hour {hour}: refusals", [k for k, a in answers.items() if a < 0], [])
        wanted, charged = {}, 0
        for n in everyone:
            pool, condition = (0, FULL - 150) if n in empty else (1000 - rate(n), FULL)
            charged += 0 if n in empty else rate(n)
            if n in busy:
                pool += 500 - 200 - (FULL - condition)
                charged += FULL - condition
                condition = FULL
            wanted[vendor(n)] = (pool, condition, db.clock())
        expect(f"hour {hour}: every vendor charged once", {i: (p, c, u) for i, p, c, u in db.rows("SELECT id, pool, vendor_condition, charged_until FROM vendors")}, wanted)
        expect(f"hour {hour}: the account has all of it", account(db) - taxes, charged)
        books(db, f"hour {hour}", before)
        print(f"  {len(jobs)} at {len(dbs)} connections: {sum(errors.values())} errors, {account(db) - taxes} credits charged of {charged}")


def ends(db, dbs, rnd):
    """Some empty for two weeks, the others removed by their owner, all
    while things are bought, sold and paid there."""
    empty, removed = SHOPS[:60], SHOPS[60:160]
    things = {}
    for n in empty + removed:
        things[n] = goods(db, n, 3)
        # one is bought and waits for its buyer, one waits in the stockroom, one is for sale
        expect("bought", db.one("SELECT sf_TradeBuy(%s, %s, %s, 10, 10, 0)", things[n][0], buyer(n), vendor(n)) > 0, True)
        for thing in things[n][1:2] if n in removed else things[n][1:]:
            expect("taken back", db.one("SELECT sf_TradeWithdraw(%s, %s)", thing, owner_of(n)) > 0, True)
    db.rows("UPDATE vendors SET charged_until = %s, pool = 1000, vendor_condition = %s WHERE state = 2", db.clock() - HOUR, FULL)
    db.rows("UPDATE vendors SET empty_since = %s, warned = 1 WHERE id IN %s", db.clock() - 15 * DAY, [vendor(n) for n in empty])
    before, banks = total(db), {n: db.one("SELECT credits FROM banks WHERE id = %s", character(n) + BANK_ID) for n in range(OWNERS)}

    answers, errors = spread(dbs, [tick(n) for n in empty])
    expect("empty ones: errors", dict(errors), {})
    expect("empty ones: removed", collections.Counter(answers.values()), {2: len(empty)})
    refunds = collections.Counter()
    for n in empty:
        refunds[n // EACH] += 1000 - rate(n)
    for owner, credits in refunds.items():
        expect(f"owner {owner} has the credits of his pools", db.one("SELECT credits FROM banks WHERE id = %s", character(owner) + BANK_ID), banks[owner] + credits)
    for n in empty:
        kinds = [db.one("SELECT type * 10 + place_kind FROM commerce_auction WHERE auction_id = %s", t) for t in things[n]]
        expect(f"vendor {n}: the buyer's at the bazaar, the owner's gone with it", kinds, [20, 31, 31])
    books(db, "empty ones", before)

    jobs = []
    for n in removed:
        db.rows("INSERT INTO items (parent_id, item_family, item_type) VALUES (%s, 6, 89)", owner_of(n) + INVENTORY)
        fresh = db.cur.lastrowid
        jobs += [tick(n), (("remove", n), "SELECT sf_VendorRemove(%s, %s, 0)", (vendor(n), owner_of(n))),
                 (("buy", n), "SELECT sf_TradeBuy(%s, %s, %s, 10, 5, 5)", (things[n][2], buyer(n + 1), vendor(n))),
                 (("sell", n), "SELECT sf_VendorSell(%s, 7, %s, %s, 20, 0, 'Melon', '', '', 0)", (fresh, owner_of(n), vendor(n))),
                 (("pay", n), "SELECT sf_VendorPay(%s, %s, 100, 100, %s)", (vendor(n), owner_of(n), 5000000 + n))]
    groups = [jobs[i:i + 5] for i in range(0, len(jobs), 5)]
    for group in groups:
        rnd.shuffle(group)
    answers, errors = spread(dbs, [job for group in groups for job in group], again=True)
    expect("removed ones: errors", dict(errors), {})
    expect("removed ones: all of them", collections.Counter(a for (what, _), a in answers.items() if what == "remove"), {1: len(removed)})
    books(db, "removed ones", before)
    done = collections.Counter(what for (what, _), a in answers.items() if a > 0)
    print(f"  {len(empty)} empty ones gone; {len(removed)} removed meanwhile {done['buy']} bought, {done['sell']} put up, {done['pay']} paid before that")


def waiting_goods(db):
    """Who was told that his goods will wait finds them at the bazaar, banned or not."""
    house_owner = buyer(0)
    shops = iter(SHOPS[160:])
    for banned, told, who, bazaar in ((0, 0, owner_of, False), (0, 1, owner_of, True), (1, 0, owner_of, True), (1, 1, owner_of, True), (0, 0, lambda n: house_owner, True)):
        n = next(shops)
        thing, = goods(db, n, 1)
        db.rows("DELETE FROM structure_admin_data WHERE StructureID = %s", HOUSE)
        if banned:
            db.rows("INSERT INTO structure_admin_data VALUES (NULL, %s, %s, 'BAN')", HOUSE, owner_of(n))
        what = f"banned {banned}, told {told}, {'the house' if who(n) == house_owner else 'his'}"
        expect(f"{what}: removed", db.one("SELECT sf_VendorRemove(%s, %s, %s)", vendor(n), who(n), told), 2 if bazaar else 1)
        expect(f"{what}: the goods", db.rows("SELECT type, place_kind, owner_id FROM commerce_auction WHERE auction_id = %s", thing), ((2, 0, owner_of(n)) if bazaar else (3, 1, owner_of(n)),))
    expect("a stranger's", db.one("SELECT sf_VendorRemove(%s, %s, 1)", vendor(next(shops)), owner_of(0)), -2)


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--host", default="127.0.0.1")
    parser.add_argument("--port", type=int, required=True)
    parser.add_argument("--user", default="root")
    parser.add_argument("--password", default="")
    parser.add_argument("--seed", default="1")
    base.args = args = parser.parse_args()
    if args.port == 3306:
        sys.exit("not on port 3306: this test needs a database of its own")
    db, rnd = Db(), random.Random(args.seed)
    setup(db)
    dbs = [Db() for _ in range(CONNECTIONS)]
    for name, part in (("all due", lambda: all_due(db, dbs, rnd)), ("ends", lambda: ends(db, dbs, rnd)), ("waiting goods", lambda: waiting_goods(db))):
        print(name)
        part()
    for what, n in sorted(base.counts.items()):
        print(f"{what}: {n}")
    print(f"{len(base.failures)} FAILED" if base.failures else "all right")
    sys.exit(1 if base.failures else 0)


if __name__ == "__main__":
    main()
