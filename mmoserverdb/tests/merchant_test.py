#!/usr/bin/env python3
"""Tests what migration 366 has for merchants (docs/MERCHANT.md): what a vendor costs on the planetary map, offers and what becomes of them, buying from a bazaar
terminal what a vendor has, experience, access fees, the lower upkeep of structures.

For a database of its own only, as trade_test.py. It refuses port 3306 and a database with characters.

    mmoserverdb/setup.sh install          (DB_HOST, DB_PORT, DB_ADMIN_USER)
    merchant_test.py --port 3310

Needs PyMySQL (as the portal does).
"""
import argparse
import sys

import trade_test as base
from trade_test import Db, character, expect

KEEPER, GUEST, OTHER = (character(n) for n in range(3))
DAY = 86400


def skill(db, who, name):
    db.rows("INSERT IGNORE INTO character_skills SELECT %s, skill_id FROM skills WHERE skill_name = %s", who, name)


def money(db, who, cash, bank):
    db.rows("UPDATE inventories SET credits = %s WHERE id = %s", cash, who + 1)
    db.rows("UPDATE banks SET credits = %s WHERE id = %s", bank, who + 4)


def has(db, who):
    return db.rows("SELECT i.credits, b.credits FROM inventories i, banks b WHERE i.id = %s AND b.id = %s", who + 1, who + 4)[0]


def due(db, who):
    return int(db.one("SELECT IFNULL(SUM(amount), 0) FROM character_experience_due WHERE character_id = %s AND xp_id = 33", who))


def world(db):
    house = db.one("SELECT sf_DefaultHouseCreate(86, 0, %s, 8, 0, 0, 0, 1, 1500, 5, -4500, 'shop', 0)", KEEPER)
    cell = db.one("SELECT MIN(id) FROM structure_cells WHERE parent_id = %s", house)
    for name in ("crafting_artisan_business_03", "crafting_artisan_business_04", "crafting_merchant_novice"):
        skill(db, KEEPER, name)
    now = db.clock()
    vendor = db.one("SELECT sf_VendorCreate(%s, 100, 'Old Hand')", KEEPER)
    design = db.rows("SELECT d.hiring, d.template <> '', i.item_type = d.item_type FROM vendors v JOIN vendor_designs d ON d.id = v.design JOIN items i ON i.id = v.id WHERE v.id = %s", vendor)
    expect("whoever comes is one of the players' peoples", design, ((50, 1, 1),))
    expect("not of her choice yet", db.one("SELECT sf_VendorCreate(%s, 101, 'X')", KEEPER), -2)
    db.rows("UPDATE items SET parent_id = %s WHERE id = %s", cell, vendor)
    db.rows("UPDATE vendors SET state = 2, structure_id = %s, cell_id = %s, planet_id = 8, x = 1500, z = -4500, initialized_at = %s, charged_until = %s, empty_since = %s, vendor_condition = 15000, pool = 1000 WHERE id = %s",
            house, cell, now, now, now, vendor)
    return house, vendor


def upkeep(db, vendor):
    clock = db.clock()
    expect("15 an hour", db.one("SELECT sf_VendorFee(%s)", vendor), 15)
    expect("not without the skill", db.one("SELECT sf_VendorMap(%s, %s, 39, 1000000)", vendor, KEEPER), -4)
    skill(db, KEEPER, "crafting_merchant_advertising_03")
    expect("not somebody else's", db.one("SELECT sf_VendorMap(%s, %s, 39, 1000000)", vendor, GUEST), -2)
    db.clock(add=2 * 3600)
    expect("on the map: the hours before at the old price", (db.one("SELECT sf_VendorMap(%s, %s, 39, 1000000)", vendor, KEEPER), db.one("SELECT pool FROM vendors WHERE id = %s", vendor)), (1, 970))
    expect("experience for the hours", due(db, KEEPER), 300)
    expect("more on the map, less with Advertising IV", (db.one("SELECT sf_VendorFee(%s)", vendor), skill(db, KEEPER, "crafting_merchant_advertising_04"), db.one("SELECT sf_VendorFee(%s)", vendor)), (21, None, 19))
    expect("once a day", (db.one("SELECT sf_VendorMap(%s, %s, 30, 1000100)", vendor, KEEPER), db.one("SELECT sf_VendorMap(%s, %s, 30, 1086400)", vendor, KEEPER)), (-3, 1))
    expect("no such category", db.one("SELECT sf_VendorMap(%s, %s, 99, 2000000)", vendor, KEEPER), -4)
    expect("a new name", (db.one("SELECT sf_VendorRename(%s, %s, 'New Hand')", vendor, KEEPER), db.one("SELECT map_category FROM vendors WHERE id = %s", vendor)), (2, 0))
    return clock


def offers(db, vendor):
    def thing(who):
        return db.one("SELECT sf_DefaultItemCreate(6, 89, %s, 0, 99, 0, 0, 0, '')", who + 1)

    def offer(item, who, price):
        return db.one("SELECT sf_VendorOffer(%s, 7, %s, %s, %s, 0, 'Bag', '', '')", item, who, vendor, price)

    for who in (KEEPER, GUEST, OTHER):
        money(db, who, 1000, 5000)
    a, b, c, own = thing(GUEST), thing(GUEST), thing(GUEST), thing(KEEPER)
    expect("not to oneself, not for nothing, not somebody else's", (offer(own, KEEPER, 10), offer(a, GUEST, 0), offer(own, GUEST, 10)), (-13, -5, -12))
    expect("nothing is left of it", db.one("SELECT COUNT(*) FROM commerce_auction"), 0)
    expect("offered", offer(a, GUEST, 700) > 0 and offer(b, GUEST, 10) > 0 and offer(c, GUEST, 10) > 0, True)
    expect("only the owner buys", (db.buy(a, OTHER, vendor, 700), db.buy(a, GUEST, vendor, 700)), (-2, -2))
    expect("bought", (db.buy(a, KEEPER, vendor, 700) > 0, has(db, KEEPER), has(db, GUEST)), (True, (300, 5000), (1000, 5700)))
    expect("in her stockroom", db.rows("SELECT type, owner_id FROM commerce_auction WHERE auction_id = %s", a), ((2, KEEPER),))
    expect("rejected", (db.withdraw(b, OTHER), db.withdraw(b, KEEPER) > 0), (-3, True))
    expect("it waits for him, and he is told", (db.rows("SELECT type, owner_id FROM commerce_auction WHERE auction_id = %s", b),
                                                 db.rows("SELECT l.action FROM trade_mails m JOIN trade_log l ON l.id = m.log_id WHERE m.receiver_id = %s AND l.listing_id = %s", GUEST, b)), (((2, GUEST),), (("rejected",),)))
    db.clock(add=8 * DAY)
    db.expire()
    expect("nobody wanted it", (db.rows("SELECT type, owner_id FROM commerce_auction WHERE auction_id = %s", c),
                                db.one("SELECT COUNT(*) FROM trade_mails m JOIN trade_log l ON l.id = m.log_id WHERE m.receiver_id = %s AND l.listing_id = %s", GUEST, c)), (((2, GUEST),), 1))
    expect("he has it again", (db.fetch(c, GUEST, vendor) > 0, db.one("SELECT parent_id FROM items WHERE id = %s", c)), (True, GUEST + 1))


def far(db, vendor):
    item = db.one("SELECT sf_DefaultItemCreate(6, 89, %s, 0, 99, 0, 0, 0, '')", KEEPER + 1)
    expect("for sale", db.one("SELECT sf_VendorSell(%s, 7, %s, %s, 100, 0, 'Bag', '', '', 0)", item, KEEPER, vendor) > 0, True)
    terminal = db.one("SELECT MIN(bazaar_id) FROM commerce_bazaar")
    money(db, OTHER, 1000, 0)
    db.rows("UPDATE vendors SET searchable = 0 WHERE id = %s", vendor)
    expect("not if the vendor isn't searchable", db.buy(item, OTHER, terminal), -4)
    db.rows("UPDATE vendors SET searchable = 1 WHERE id = %s", vendor)
    expect("bought at a terminal", (db.buy(item, OTHER, terminal) > 0, has(db, OTHER)), (True, (900, 0)))
    expect("it waits at the vendor", (db.fetch(item, OTHER, terminal), db.fetch(item, OTHER, vendor) > 0), (-4, True))


def visits(db, house):
    db.rows("DELETE FROM character_experience_due")

    def visit(who, clock):
        return db.one("SELECT sf_MerchantVisit(%s, %s, %s, 'vendor_xp_view')", KEEPER, who, clock)

    expect("each once in ten minutes", (visit(GUEST, 10 ** 9), visit(GUEST, 10 ** 9 + 599), visit(OTHER, 10 ** 9 + 1), visit(GUEST, 10 ** 9 + 600), visit(KEEPER, 10 ** 9)), (1, 0, 1, 1, 0))
    expect("50 each", due(db, KEEPER), 150)
    db.rows("INSERT INTO structure_fees VALUES (%s, 150, 20, 1)", house)
    money(db, GUEST, 100, 1000)
    money(db, KEEPER, 0, 0)

    def pay(seen, cash, clock):
        return db.one("SELECT sf_AccessPay(%s, %s, %s, %s, %s)", house, GUEST, seen, cash, clock)

    expect("another fee than he has seen", pay(100, 100, 2 * 10 ** 9), 0)
    expect("more cash than he has", pay(150, 150, 2 * 10 ** 9), -1)
    expect("paid", (pay(150, 100, 2 * 10 ** 9), has(db, GUEST), has(db, KEEPER)), (2 * 10 ** 9 + 1200, (0, 950), (0, 150)))
    expect("and once more", (pay(150, 0, 2 * 10 ** 9 + 1200), has(db, GUEST)), (2 * 10 ** 9 + 2400, (0, 800)))
    expect("experience for both", due(db, KEEPER), 250)


def rebate(db, house):
    def hour():
        before = int(db.one("SELECT value FROM structure_attributes WHERE structure_id = %s AND attribute_id = 382", house))
        db.one("SELECT sf_HarvesterUseMaintenance(%s)", house)
        return before - int(db.one("SELECT value FROM structure_attributes WHERE structure_id = %s AND attribute_id = 382", house))

    db.rows("UPDATE structure_attributes SET value = 100000 WHERE structure_id = %s AND attribute_id = 382", house)
    whole = hour()
    expect("without Efficiency IV", db.one("SELECT sf_StructureRebate(%s, %s)", house, KEEPER), 0)
    skill(db, KEEPER, "crafting_merchant_sales_04")
    expect("with it", (db.one("SELECT sf_StructureRebate(%s, %s)", house, KEEPER), hour()), (1, -(-whole * 80 // 100)))
    expect("somebody else pays", (db.one("SELECT sf_StructureRebate(%s, %s)", house, GUEST), hour()), (0, whole))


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
    house, vendor = world(db)
    upkeep(db, vendor)
    offers(db, vendor)
    far(db, vendor)
    visits(db, house)
    rebate(db, house)
    tent = db.one("SELECT sf_DefaultHouseCreate(80, 0, %s, 8, 0, 0, 0, 1, 1600, 5, -4500, 'tent', 0)", KEEPER)
    expect("a tent is public", db.one("SELECT private FROM houses WHERE id = %s", tent), 1)
    for what, n in sorted(base.counts.items()):
        print(f"{what}: {n}")
    print(f"{len(base.failures)} FAILED" if base.failures else "all right")
    sys.exit(1 if base.failures else 0)


if __name__ == "__main__":
    main()
