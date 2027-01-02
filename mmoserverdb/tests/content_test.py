#!/usr/bin/env python3
"""Tests that what came with migration 406 and later is in the database: INSERT IGNORE leaves out a row whose number is taken, or that names something that
isn't there, without a word. And what a player pays (sf_PlayerCharge, docs/GAMBLING.md), and the orders for
crafters (sf_ContractPut, sf_ContractPay, docs/CONTRACTS.md). Leaves nothing behind.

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
sys.path.insert(0, REFERENCE)
import contracts_sql as contracts  # noqa: E402
import disks_sql as disks  # noqa: E402
import life_day_sql as life  # noqa: E402
import recyclers_sql as recyclers  # noqa: E402
import street_jobs_sql as street  # noqa: E402

JOBS = sum(len(work) for work in street.SERIES.values())
MINE = f"BETWEEN {street.FIRST_QUEST} AND {street.FIRST_QUEST + JOBS - 1}"
TALKS = f"BETWEEN {street.FIRST_CONVERSATION} AND {street.FIRST_CONVERSATION + len(street.SERIES) - 1}"
LED = ("SELECT COUNT(*) = 0 FROM conversation_pages p INNER JOIN conversation_option_batches b ON (b.id = p.option_batch) INNER JOIN conversation_options o ON (o.id = b.option_id) WHERE p.conversation_id {talks}"
       " AND p.option_batch > 0 AND NOT EXISTS (SELECT 1 FROM conversation_pages t WHERE t.conversation_id = p.conversation_id AND t.page = o.pageLink)")
with open(os.path.join(REFERENCE, "gambling_places.csv"), encoding="utf-8") as places:
    MACHINES = sum(1 for _ in csv.DictReader(places))

QUESTIONS = {
    "gambling: the machines": f"SELECT COUNT(*) = {MACHINES} FROM gambling_machines",
    "gambling: in rooms that exist": "SELECT COUNT(*) = 0 FROM gambling_machines m WHERE NOT EXISTS (SELECT 1 FROM cells c WHERE c.id = m.cell_id)",
    "gambling: the commands": "SELECT COUNT(*) = 3 FROM command_table WHERE commandname IN ('bet', 'joinGame', 'leaveGame') AND scripthook = 'script/games/gambling.cs'",
    "street: the jobs, whom they are about, and that they can be had again": f"SELECT COUNT(*) = {JOBS} FROM quest_jobs j INNER JOIN quest_definitions d ON (d.quest_id = j.quest_id AND d.repeatable = 1)"
        " INNER JOIN quest_givers g ON (g.giver_id = j.giver_id) INNER JOIN quest_series s ON (s.series = g.series AND s.street = 1) INNER JOIN non_persistent_npcs n ON (n.id = j.target)"
        f" WHERE j.quest_id {MINE} AND (j.helper = 0 OR EXISTS (SELECT 1 FROM non_persistent_npcs h WHERE h.id = j.helper))",
    "street: what is carried and paid has its kind": "SELECT SUM(b.brings) = 0 FROM (SELECT j.brings_type > 0 AND NOT EXISTS (SELECT 1 FROM item_family_attribute_defaults d WHERE d.item_type_id = j.brings_type AND d.family_id = j.brings_family)"
        f" AS brings FROM quest_jobs j WHERE j.quest_id {MINE} UNION ALL SELECT j.carries_type > 0 AND NOT EXISTS (SELECT 1 FROM item_family_attribute_defaults d WHERE d.item_type_id = j.carries_type AND d.family_id = j.carries_family)"
        f" FROM quest_jobs j WHERE j.quest_id {MINE} UNION ALL SELECT NOT EXISTS (SELECT 1 FROM item_family_attribute_defaults d WHERE d.item_type_id = r.item_type AND d.family_id = r.item_family) FROM quest_rewards r WHERE r.quest_id {MINE}) b",
    "street: everybody is paid": f"SELECT COUNT(DISTINCT quest_id) = {JOBS} FROM quest_rewards WHERE quest_id {MINE} AND step = {street.RETURN}",
    "street: what they say": f"SELECT COUNT(*) = {JOBS * 7 + 4 * len(street.SERIES)} FROM conversation_pages WHERE conversation_id {TALKS}",
    "street: answers that lead somewhere": LED.format(talks=TALKS),
    "street: they stand there and talk": "SELECT COUNT(*) > 300 AND SUM(n.family <> 13) = 0 FROM persistent_npcs n INNER JOIN persistent_npc_attributes v ON (v.npc_id = n.id) INNER JOIN attributes a"
        f" ON (a.id = v.attribute_id AND a.name = 'base_conversation') WHERE v.value {TALKS}",
    "contracts: the crates": f"SELECT COUNT(DISTINCT t.id) = {len(contracts.CRATES)} FROM item_types t INNER JOIN item_family_attribute_defaults d ON (d.item_type_id = t.id AND d.family_id = 9)"
        f" WHERE t.id BETWEEN {contracts.FIRST_ITEM} AND {contracts.FIRST_ITEM + len(contracts.CRATES) - 1} AND t.object_string LIKE '%crafting_contract%'",
    "contracts: what is said": f"SELECT COUNT(*) = {len(contracts.TALK[1])} FROM conversation_pages WHERE conversation_id = {contracts.CONVERSATION}",
    "contracts: answers that lead somewhere": LED.format(talks=f"= {contracts.CONVERSATION}"),
    "contracts: the contractors talk": "SELECT COUNT(*) = 9 AND SUM(n.family <> 13) = 0 FROM persistent_npcs n INNER JOIN persistent_npc_attributes v ON (v.npc_id = n.id) INNER JOIN attributes a ON (a.id = v.attribute_id"
        f" AND a.name = 'base_conversation') WHERE n.stf_variable_id = 'crafting_contractor' AND v.value = {contracts.CONVERSATION}",
    "chance: she, the trooper, the disk, her words": "SELECT (SELECT COUNT(*) FROM non_persistent_npcs WHERE id IN (25871, 25872) AND family <> 13) = 2 AND (SELECT COUNT(*) FROM item_types WHERE id = 10151 AND stf_name = 'itemname') = 1"
        " AND (SELECT COUNT(*) FROM conversation_pages WHERE conversation_id = 3186) = 2 AND (SELECT COUNT(*) FROM config_zone_scripts WHERE file = 'script/quests/chance/disk.cs') = 1",
}

FIRST, LAST = min(disks.ITEM.values()), max(disks.ITEM.values())
BECOMES = [row for rows in recyclers.KINDS.values() for row in rows]
RECYCLED = f"BETWEEN {recyclers.FIRST_RESOURCE} AND {recyclers.FIRST_RESOURCE + 999}"
MACHINES_ = f"BETWEEN {recyclers.FIRST_ITEM} AND {recyclers.FIRST_ITEM + 4}"
SCHEMATICS = f"BETWEEN {recyclers.FIRST_ITEM + 5} AND {recyclers.FIRST_ITEM + 9}"
QUESTIONS.update({
    "disks: what there is": f"SELECT COUNT(DISTINCT t.id) = {len(disks.ITEM)} FROM item_types t INNER JOIN item_family_attribute_defaults d ON (d.item_type_id = t.id AND d.family_id = 9) WHERE t.id BETWEEN {FIRST} AND {LAST}",
    "disks: each part says which it is": f"SELECT COUNT(*) = {len(disks.OWN)} FROM item_type_names WHERE item_type_id BETWEEN {FIRST} AND {LAST} AND name REGEXP '\\\\[[1-4]/[34]\\\\]$'",
    "disks: who has them": f"SELECT COUNT(*) = {len(disks.RULES)} FROM loot_rules r WHERE r.id BETWEEN {disks.FIRST_RULE} AND {disks.FIRST_RULE + len(disks.RULES) - 1} AND EXISTS (SELECT 1 FROM loot_pool_items p WHERE p.pool = r.pool)",
    "disks: in locked containers": f"SELECT (SELECT COUNT(*) FROM loot_pool_items WHERE pool = 'crate_disks') = {1 + len(disks.OWN)} AND (SELECT weight FROM slicing_crate_pools WHERE pool = 'crate_disks') = {disks.CRATE}",
    "disks: junk dealers": f"SELECT COUNT(*) = {len(disks.OWN)} FROM junk_items WHERE item_type_id BETWEEN {FIRST} AND {LAST} AND price = 25",
    "disks: the scripts on every planet": "SELECT COUNT(*) = 20 FROM config_zone_scripts WHERE file IN ('script/games/disks.cs', 'script/games/treasure.cs') AND planet_id < 10",
    "recyclers: the machines and their schematics": "SELECT COUNT(*) = 5 FROM schematic_items s INNER JOIN draft_schematic_item_link l ON (l.schematic_id = s.schematic) INNER JOIN learnable_schematics k ON (k.schematic = s.schematic AND k.uses = 1 AND k.skill_id > 0)"
        f" INNER JOIN schem_crc c ON (c.crc = s.schematic) INNER JOIN draft_schematics d ON (d.object_string = c.object_string) WHERE s.item_type_id {SCHEMATICS} AND l.item_type {MACHINES_}",
    "recyclers: their slots": f"SELECT COUNT(*) = {sum(len(slots) for slots, _ in recyclers.MACHINES.values())} AND SUM(t.id IS NULL AND d.resource_name LIKE 'object/%') = 0 FROM draft_schematics_slots k INNER JOIN draft_slots d ON (d.id = k.draft_slot_id)"
        f" LEFT JOIN item_types t ON (t.object_string = d.resource_name) WHERE k.schematic_id IN (SELECT schematic FROM schematic_items WHERE item_type_id {SCHEMATICS})",
    "recyclers: the resources": f"SELECT COUNT(*) = {len(BECOMES)} AND SUM(r.active) = 0 AND MIN(r.oq) = 200 AND SUM(t.weight) = 0 FROM resources r INNER JOIN resource_template t ON (t.id = r.type_id) INNER JOIN resources_spawn_config s ON (s.resource_id = r.id)"
        f" INNER JOIN resource_categories c ON (c.id = t.category_id) WHERE r.id {RECYCLED}",
    "recyclers: a box has the name of its kind": f"SELECT COUNT(DISTINCT namefile_name) = {len(BECOMES)} FROM resource_template WHERE id IN (SELECT type_id FROM resources WHERE id {RECYCLED})",
    "recyclers: what becomes what": f"SELECT COUNT(*) = {sum(len(row[0]) for row in BECOMES)} FROM recycler_kinds k INNER JOIN resources r ON (r.id = k.into_resource) INNER JOIN resource_categories c ON (c.id = k.category_id)",
    "recyclers: who has the schematics": f"SELECT COUNT(DISTINCT r.id) = 5 FROM loot_rules r INNER JOIN loot_pool_items p ON (p.pool = r.pool) INNER JOIN non_persistent_npc_attributes v ON (v.value = r.social_group) INNER JOIN attributes a"
        f" ON (a.id = v.attribute_id AND a.name = 'creature_social_group') WHERE p.item_type_id {SCHEMATICS}",
})
LIFE = f"BETWEEN {life.FIRST_CONVERSATION} AND {life.FIRST_CONVERSATION + len(life.TALK) - 1}"
QUESTIONS.update({
    "life day: who celebrates": f"SELECT COUNT(*) = {len(life.PEOPLE)} FROM non_persistent_npcs n INNER JOIN non_persistent_npc_attributes v ON (v.npc_id = n.id) INNER JOIN attributes a ON (a.id = v.attribute_id AND a.name = 'base_conversation')"
        f" WHERE n.family <> 13 AND v.value {LIFE}",
    "life day: what they say": f"SELECT COUNT(*) = {sum(len(pages) for _, pages in life.TALKS.values())} FROM conversation_pages WHERE conversation_id {LIFE}",
    "life day: answers that lead somewhere": LED.format(talks=LIFE),
    "life day: the gifts": f"SELECT COUNT(*) = {len(life.ITEMS) + 2} FROM quest_rewards r WHERE r.quest_id = {life.QUEST} AND EXISTS (SELECT 1 FROM item_family_attribute_defaults d WHERE d.item_type_id = r.item_type AND d.family_id = r.item_family)",
    "life day: its days": "SELECT COUNT(*) = 3 FROM life_day_settings",
    "life day: on six planets": "SELECT COUNT(*) = 6 FROM config_zone_scripts WHERE file = 'script/quests/life_day/life_day.cs'",
})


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


def orders(connection, db):
    """An order of two knives: (the thing's maker, is it a knife) -> what comes back; then the payment."""
    who, knife, wrong = 77000000000001, 2707, 0

    def asks(sql, *values):
        db.execute(sql, values)
        return db.fetchone()[0]

    def says(what, right):
        print(("ok    " if right else "WRONG ") + "order: " + what)
        return not right

    db.execute("SET FOREIGN_KEY_CHECKS = 0")
    db.execute("INSERT INTO inventories (id, credits) VALUES (%s, 100)", (who + 1,))
    crate, *things = (asks("SELECT sf_DefaultItemCreate(%s, %s, %s, 0, 99, 0, 0, 0, '')", family, kind, who + 1) for family, kind in
                      ((9, contracts.FIRST_ITEM), (10, knife), (10, knife), (10, knife), (10, knife), (10, knife), (10, knife + 1)))
    db.execute("DELETE v FROM item_attributes v INNER JOIN attributes a ON (a.id = v.attribute_id AND a.name = 'crafter') WHERE v.item_id BETWEEN %s AND %s", (things[0], things[-1]))
    for thing, maker in zip(things, ("Ana", "Ben", None, "Ana", "Ana", "Ana")):
        if maker:
            db.execute("INSERT INTO item_attributes (item_id, attribute_id, value, `order`) SELECT %s, id, %s, 0 FROM attributes WHERE name = 'crafter'", (thing, maker))
    puts = "SELECT sf_ContractPut(%s, %s, %s, 'Ana')"
    wrong += says("nobody ordered anything", asks(puts, who, crate, things[0]) == -1)
    db.execute("INSERT INTO character_contracts (character_id, crate_id, item_type, wanted, credits, xp_type, experience) VALUES (%s, %s, %s, 2, 250, 'crafting_general', 40)", (who, crate, knife))
    wrong += says("the first", asks(puts, who, crate, things[0]) == 1)
    wrong += says("it is gone", asks("SELECT COUNT(*) FROM items WHERE id = %s", things[0]) == 0)
    wrong += says("not twice", asks(puts, who, crate, things[0]) == -1)
    wrong += says("made by somebody else", asks(puts, who, crate, things[1]) == -5)
    wrong += says("made by nobody", asks(puts, who, crate, things[2]) == -4)
    wrong += says("something else", asks(puts, who, crate, things[5]) == -3)
    wrong += says("no money for half an order", asks("SELECT sf_ContractPay(%s, 40)", who) == 0)
    wrong += says("the second", asks(puts, who, crate, things[3]) == 2)
    wrong += says("the crate says so", asks("SELECT v.value FROM item_attributes v INNER JOIN attributes a ON (a.id = v.attribute_id AND a.name = 'quantity') WHERE v.item_id = %s", crate) == "2 of 2")
    wrong += says("not a third", asks(puts, who, crate, things[4]) == -2)
    wrong += says("paid", asks("SELECT sf_ContractPay(%s, 40)", who) == 1 and asks("SELECT credits FROM inventories WHERE id = %s", who + 1) == 350
                  and asks("SELECT c.value FROM character_xp c INNER JOIN xp_types x ON (x.id = c.xp_id) WHERE c.character_id = %s AND x.xp_type = 'crafting_general'", who) == 40)
    wrong += says("and the crate is gone", asks("SELECT COUNT(*) FROM items WHERE id = %s", crate) == 0)
    wrong += says("once", asks("SELECT sf_ContractPay(%s, 40)", who) == 0)
    connection.rollback()
    return wrong


def exchanges(connection, db):
    """Things for another one, a treasure, and resources through a recycler."""
    who, wrong = 77000000000001, 0

    def asks(sql, *values):
        db.execute(sql, values)
        row = db.fetchone()
        return row and row[0]

    def says(what, right):
        print(("ok    " if right else "WRONG ") + what)
        return not right

    def thing(kind, inside=who + 1):
        return asks("SELECT sf_DefaultItemCreate(9, %s, %s, 0, 99, 0, 0, 0, '')", kind, inside)

    def there(*things):
        return [asks("SELECT COUNT(*) FROM items WHERE id = %s", one) for one in things]

    db.execute("SET FOREIGN_KEY_CHECKS = 0")
    db.execute("INSERT INTO inventories (id, credits) VALUES (%s, 100), (%s, 100)", (who + 1, who + 11))
    orders = [disks.ITEM["RebelOrders"], disks.ITEM["RebelOrders2"], disks.ITEM["RebelOrders3"]]
    bag = thing(3414)
    parts = [thing(orders[0]), thing(orders[1]), thing(orders[2], bag)]
    wrong += says("exchange: each part has its name", asks("SELECT customName FROM items WHERE id = %s", parts[1]) == "Rebel Orders [2/3]")
    exchange = "SELECT sf_Exchange(%s, %s, 9, %s, %s)"
    other = thing(orders[0], who + 11)
    wrong += says("exchange: not with somebody else's", asks(exchange, who, str([*parts, other]), disks.ITEM["WholeRebelOrders"], 0) == -1 and there(*parts, other) == [1, 1, 1, 1])
    wrong += says("exchange: not for more than can be carried", asks(exchange, who, str(parts), 0, 2147483600) == -4 and there(*parts) == [1, 1, 1])
    wrong += says("exchange: not for what isn't known", asks(exchange, who, str(parts), 99999999, 0) == -7 and there(*parts) == [1, 1, 1])
    whole = asks(exchange, who, str(parts), disks.ITEM["WholeRebelOrders"], 0)
    wrong += says("exchange: three parts, one of them in a bag", whole > 1 and there(*parts) == [0, 0, 0] and there(whole) == [1])
    wrong += says("exchange: not twice", asks(exchange, who, str(parts), disks.ITEM["WholeRebelOrders"], 0) == -1)
    wrong += says("exchange: for credits", asks(exchange, who, str([whole]), 0, 400) == 1 and asks("SELECT credits FROM inventories WHERE id = %s", who + 1) == 500 and there(whole) == [0])

    found = thing(disks.ITEM["TreasureMap"])
    dug = "SELECT sf_TreasureDug(%s, %s, %s)"
    wrong += says("treasure: nobody has read that map", asks(dug, found, str([who]), 50) == 0 and there(found) == [1])
    db.execute("INSERT INTO treasure_maps (item_id, kind, planet_id, x, z) VALUES (%s, 'pirate1', 8, 0, 0)", (found,))
    wrong += says("treasure: two share it", asks(dug, found, str([who, who + 10]), 50) == 1 and there(found) == [0] and asks("SELECT SUM(credits) FROM inventories WHERE id IN (%s, %s)", who + 1, who + 11) == 700)
    wrong += says("treasure: once", asks(dug, found, str([who]), 50) == 0)

    machine = {name: thing(recyclers.FIRST_ITEM + n) for n, name in enumerate(recyclers.MACHINES)}
    recycle = "SELECT sf_Recycle(%s, %s, %s)"

    def box(name, amount=70):
        # a fresh database has no resources yet: one of our own, of a type of that category or one below it
        kind = asks("SELECT t.id FROM resource_template t INNER JOIN resource_categories c ON (c.id = t.category_id) LEFT JOIN resource_categories p ON (p.id = c.parent_id) WHERE %s IN (c.typename, p.typename) AND t.id NOT IN (" + ", ".join(str(row[1]) for row in BECOMES) + ") LIMIT 1", name)
        db.execute("INSERT INTO resources (id, name, type_id, active) VALUES (%s, %s, %s, 0) ON DUPLICATE KEY UPDATE type_id = VALUES(type_id)", (770000 + kind, f"test {kind}", kind))
        return asks("SELECT sf_ResourceContainerCreate(%s, %s, 0, 0, 0, 99, %s)", 770000 + kind, who + 1, amount)

    def into(made):
        db.execute("SELECT r.name, c.amount FROM resource_containers c INNER JOIN resources r ON (r.id = c.resource_id) WHERE c.id = %s", (made,))
        return db.fetchone()

    def set_to(name, setting):
        db.execute("INSERT INTO recycler_settings (item_id, setting) VALUES (%s, %s) ON DUPLICATE KEY UPDATE setting = VALUES(setting)", (machine[name], setting))

    steel = box("steel")
    wrong += says("recycler: not set", asks(recycle, who, machine["metal"], steel) == -3)
    for name, setting, resource_, becomes in (("metal", "ferrous", "steel", "Smelted Steel"), ("metal", "ferrous", "iron", "Smelted Iron"), ("metal", "nonferrous", "copper", "Smelted Copper"), ("creature", "seafood", "seafood_fish", "Processed Seafood"),
                                              ("creature", "meat", "meat", "Processed Meat"), ("creature", "horn", "bone_horn", "Ground Horn"), ("creature", "bone", "bone", "Ground Bones"), ("ore", "sedimentary", "ore_siliclastic", "Low Grade Ore (siliclastic)"),
                                              ("ore", "igneous", "ore_intrusive", "Low Grade Ore (igneous)"), ("flora", "fruit", "fruit_berries", "Mixed Fruits"), ("flora", "wood", "softwood_evergreen", "Blended Wood"), ("chemical", "chemical", "petrochem_inert", "Chemical Compound"),
                                              ("chemical", "water", "water", "Water Solution")):
        set_to(name, setting)
        old = box(resource_)
        made = asks(recycle, who, machine[name], old)
        wrong += says(f"recycler: {resource_} becomes {becomes}", made > 0 and into(made) == (becomes, 70) and into(old) is None)
    wrong += says("recycler: not twice", asks(recycle, who, machine["metal"], made) == -2)
    set_to("creature", "meat")
    wrong += says("recycler: fish are no meat", asks(recycle, who, machine["creature"], box("seafood_fish")) == -3)
    wrong += says("recycler: the wrong machine", asks(recycle, who, machine["flora"], steel) == -3)
    wrong += says("recycler: nothing is made of gas", asks(recycle, who, machine["chemical"], box("gas_inert")) == -4)
    wrong += says("recycler: not somebody else's", asks(recycle, who + 10, machine["metal"], steel) == -1)
    connection.rollback()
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
    return failed + charges(connection, db) + orders(connection, db) + exchanges(connection, db) > 0


if __name__ == "__main__":
    sys.exit(main())
