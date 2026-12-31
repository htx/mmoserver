#!/usr/bin/env python3
"""Tests what the database has and does for the Village of Aurilia (migrations 367 and 368): the quests with their journal rows and rewards, the
conversations, people and things, the drafts; the clock of the phases, turning experience into that of the Force, and what crafters give, also from
many connections at once.

For a database of its own only, as trade_test.py: it makes characters and things and turns the Village's clock. It refuses port 3306 and a
database with characters.

    mmoserverdb/setup.sh install          (DB_HOST, DB_PORT, DB_ADMIN_USER)
    village_test.py --port 3310 [--rounds 40]

Needs PyMySQL (as the portal does).
"""
import argparse
import random
import sys
import time

import loot_test
import trade_test as base
from trade_test import Db, INVENTORY, character, expect, together

CONNECTIONS = 16
QUESTS = "quest_id BETWEEN 12801 AND 12830"
MOST = 5100000
ENDRINE = "SELECT MAX(id) FROM item_types WHERE object_string LIKE '%%refined_endrine.iff'"


def content(db):
    expect("a source for every setting", db.one("SELECT COUNT(*) FROM jedi_settings WHERE source = ''"), 0)
    # without it no zone has the script that keeps the Village's time
    expect("the command has the script", db.one("SELECT COUNT(*) FROM command_table WHERE commandname = 'checkForceStatus' AND scripthook = 'script/jedi/path.cs'"), 1)
    expect("the command is there once", db.one("SELECT COUNT(*) FROM command_table WHERE commandname = 'checkForceStatus'"), 1)
    expect("one clock", db.one("SELECT COUNT(*) FROM village_phase"), 1)
    unlocks = db.one(f"SELECT COUNT(*) FROM quest_definitions WHERE {QUESTS} AND name IN ('fs_patrol', 'fs_rescue', 'fs_medicine', 'fs_array', 'fs_raid', 'fs_supplies', 'fs_survey', 'fs_defenses',"
                     " 'fs_commander', 'fs_raid_2', 'fs_survey_2', 'fs_shields', 'fs_assault', 'fs_assault_2', 'fs_support', 'fs_core') AND repeatable = 0")
    expect("sixteen quests that unlock something, once each", unlocks, 16)
    expect("the way in and out as well", db.one("SELECT COUNT(*) FROM quest_definitions WHERE name IN ('fs_intro', 'fs_exit') AND repeatable = 0"), 2)
    expect("a journal row for every quest but the bonus", db.one(f"SELECT GROUP_CONCAT(name) FROM quest_definitions d WHERE {QUESTS} AND NOT EXISTS (SELECT 1 FROM quest_journal_rows j WHERE j.quest_id = d.quest_id)"),
           "fs_commander_team")
    expect("no row outside of the client's table", db.one("SELECT COUNT(*) FROM quest_journal_rows WHERE journal_row NOT BETWEEN 15 AND 187"), 0)
    expect("what is given is there", db.one(f"SELECT COUNT(*) FROM quest_rewards r WHERE {QUESTS} AND kind = 'item' AND NOT EXISTS (SELECT 1 FROM item_types t WHERE t.id = r.item_type)"), 0)
    expect("and has what such things have", db.one(f"SELECT COUNT(*) FROM quest_rewards r WHERE {QUESTS} AND kind = 'item' AND NOT EXISTS (SELECT 1 FROM item_family_attribute_defaults f"
           " WHERE f.item_type_id = r.item_type AND f.family_id = r.item_family)"), 0)
    expect("experience of professions for all four of the Force", db.one("SELECT COUNT(DISTINCT f.force_type) FROM force_experience f JOIN xp_types x ON x.xp_type = f.xp_type JOIN xp_types y ON y.xp_type = f.force_type"), 4)
    expect("no unknown experience", db.one("SELECT COUNT(*) FROM force_experience f LEFT JOIN xp_types x ON x.xp_type = f.xp_type WHERE x.id IS NULL OR f.ratio < 1"), 0)


def talks(db):
    mine = "conversation_id BETWEEN 2811 AND 2899"
    expect("a conversation for everybody who has one", db.one("SELECT COUNT(*) FROM non_persistent_npc_attributes v JOIN attributes a ON a.id = v.attribute_id WHERE a.name = 'base_conversation'"
           " AND v.npc_id BETWEEN 25001 AND 25199 AND NOT EXISTS (SELECT 1 FROM conversation_pages p WHERE p.conversation_id = v.value AND p.page = 1)"), 0)
    expect("the pages' answers are there", db.one(f"SELECT COUNT(*) FROM conversation_pages p WHERE {mine} AND option_batch > 0 AND NOT EXISTS (SELECT 1 FROM conversation_option_batches b WHERE b.id = p.option_batch)"), 0)
    expect("everybody has a body", db.one("SELECT COUNT(*) FROM non_persistent_npcs WHERE id BETWEEN 25001 AND 25199 AND template NOT LIKE 'object/mobile/shared\\_%%.iff'")
           if db.one("SELECT COUNT(*) FROM information_schema.columns WHERE table_schema = 'swganh' AND table_name = 'non_persistent_npcs' AND column_name = 'template'") else 0, 0)


def drafts(db):
    expect("nineteen drafts to learn", db.one("SELECT COUNT(*) FROM learnable_schematics l JOIN schem_crc c ON c.crc = l.schematic WHERE c.object_string LIKE '%%community_crafting%%' OR c.object_string LIKE '%%\\_puzzle\\_%%'"), 19)
    expect("each makes something and wants something", db.one("SELECT COUNT(*) FROM draft_schematics d JOIN schem_crc c ON c.object_string = d.object_string WHERE d.weightsbatch_id BETWEEN 1801 AND 1899"
           " AND (NOT EXISTS (SELECT 1 FROM draft_schematic_item_link i JOIN item_types t ON t.id = i.item_type WHERE i.schematic_id = c.crc)"
           " OR NOT EXISTS (SELECT 1 FROM draft_schematics_slots s JOIN draft_slots o ON o.id = s.draft_slot_id WHERE s.schematic_id = c.crc))"), 0)
    expect("no slot wants nothing", db.one("SELECT COUNT(*) FROM draft_schematics d JOIN schem_crc c ON c.object_string = d.object_string JOIN draft_schematics_slots s ON s.schematic_id = c.crc"
           " JOIN draft_slots o ON o.id = s.draft_slot_id WHERE d.weightsbatch_id BETWEEN 1801 AND 1899 AND (o.amount = 0 OR IFNULL(o.resource_name, '') = '')"), 0)
    expect("the tracking device has ten parts", db.one("SELECT COUNT(*) FROM loot_kit_parts p JOIN item_types k ON k.id = p.kit_type JOIN item_types t ON t.id = p.part_type WHERE k.object_string LIKE '%%fs\\_tracking\\_device\\_kit%%'"), 10)
    expect("six of them are looted", db.one("SELECT COUNT(*) FROM loot_pool_items l JOIN item_types t ON t.id = l.item_type_id WHERE l.pool = 'kit_parts' AND t.object_string LIKE '%%fs\\_tracking\\_device\\_%%'"), 6)


def clock(db, dbs):
    db.rows("UPDATE jedi_settings SET value = 600 WHERE name = 'phase_seconds'")
    now = int(time.time())
    db.rows("UPDATE village_phase SET number = 7, begun_at = %s WHERE id = 1", now - 590)
    expect("not yet", db.one("SELECT sf_VillagePhase()"), f"7 {now - 590} 600")
    db.rows("UPDATE village_phase SET number = 7, begun_at = %s WHERE id = 1", now - 605)
    # every zone asks at once: one step, not sixteen
    answers = together(dbs, [lambda d: d.one("SELECT sf_VillagePhase()")] * len(dbs))
    expect("the next, for all the same", set(answers), {f"8 {now - 5} 600"})
    db.rows("UPDATE village_phase SET number = 8, begun_at = %s WHERE id = 1", now - 600 * 5 - 100)
    expect("nobody was there for a time: they have gone by", db.one("SELECT sf_VillagePhase()"), f"13 {now - 100} 600")
    db.rows("UPDATE jedi_settings SET value = 0 WHERE name = 'phase_seconds'")
    expect("never shorter than ten seconds", db.one("SELECT sf_VillagePhase()").split()[2], "10")
    db.rows("UPDATE jedi_settings SET value = 1814400 WHERE name = 'phase_seconds'")


def xp(db, who, kind, value=None):
    if value is not None:
        db.rows("INSERT INTO character_xp (character_id, xp_id, value) SELECT %s, id, %s FROM xp_types WHERE xp_type = %s ON DUPLICATE KEY UPDATE value = %s", who, value, kind, value)
    return db.one("SELECT IFNULL(SUM(c.value), 0) FROM character_xp c JOIN xp_types x ON x.id = c.xp_id WHERE c.character_id = %s AND x.xp_type = %s", who, kind)


def convert(d, who, kind, amount, into):
    return d.one("SELECT sf_ForceConvert(%s, %s, %s, %s)", who, kind, amount, into)


def experience(db, dbs, rnd, rounds):
    who, pistol = character(1), "combat_rangedspecialize_pistol"
    xp(db, who, pistol, 1000)
    expect("thirty for one", convert(db, who, pistol, 100, "fs_combat"), "90 3")
    expect("both sides", (xp(db, who, pistol), xp(db, who, "fs_combat")), (910, 3))
    for what, call in (("too little", (pistol, 29, "fs_combat")), ("nothing", (pistol, 0, "fs_combat")), ("less than nothing", (pistol, -3000, "fs_combat")), ("not for this one", (pistol, 300, "fs_crafting")),
                       ("not back", ("fs_combat", 3, pistol)), ("no such thing", ("nobody's", 100, "fs_combat")), ("what he hasn't got", ("medical", 100, "fs_senses"))):
        expect(what, convert(db, who, *call), "0 0")
    expect("nothing has changed", (xp(db, who, pistol), xp(db, who, "fs_combat")), (910, 3))
    expect("more than he has: all of it", convert(db, who, pistol, 2000000000, "fs_combat"), "900 30")
    xp(db, who, pistol, 3000)
    xp(db, who, "fs_combat", MOST - 2)
    expect("not over the limit", convert(db, who, pistol, 3000, "fs_combat"), "60 2")
    expect("full", convert(db, who, pistol, 2000, "fs_combat"), "0 0")
    for _ in range(rounds):
        has = rnd.randrange(5000, 60000)
        xp(db, who, pistol, has)
        xp(db, who, "fs_combat", 0)
        answers = together(dbs, [lambda d, n=rnd.randrange(30, 9000): convert(d, who, pistol, n, "fs_combat")] * len(dbs))
        given = sum(int(a.split()[1]) for a in answers if isinstance(a, str))
        expect("at once: nothing doubled, nothing lost", (xp(db, who, pistol), xp(db, who, "fs_combat")), (has - given * 30, given))


def give(db, who, kind):
    db.rows("INSERT INTO items (parent_id, item_family, item_type) VALUES (%s, 13, %s)", who + INVENTORY, kind)
    return db.cur.lastrowid


def parts(db, dbs, rnd, rounds):
    who, other = character(2), character(3)
    kind = db.one(ENDRINE)
    contribute = "SELECT sf_VillageContribute(%s, 5, 'refined_endrine', %s, 0.5)"
    thing = give(db, who, kind)
    expect("not another's", db.one(contribute, other, thing), -1)
    expect("the first", db.one(contribute, who, thing), 1)
    expect("it is gone", (db.one("SELECT COUNT(*) FROM items WHERE id = %s", thing), db.one("SELECT COUNT(*) FROM village_contributions WHERE item_id = %s", thing)), (0, 1))
    expect("not twice", db.one(contribute, who, thing), -1)
    for n in range(rounds):
        things = [give(db, who, kind) for _ in range(3)]
        before = db.one("SELECT COUNT(*) FROM village_contributions WHERE character_id = %s", who)
        answers = together(dbs, [lambda d, t=rnd.choice(things): d.one(contribute, who, t)] * len(dbs))
        gone = 3 - db.one("SELECT COUNT(*) FROM items WHERE id IN (%s, %s, %s)", *things)
        expect("each thing counts once", (db.one("SELECT COUNT(*) FROM village_contributions WHERE character_id = %s", who) - before, sum(1 for a in answers if isinstance(a, int) and a > 0)), (gone, gone))


def leaves(db):
    """Whoever is deleted leaves nothing behind."""
    who = character(2)
    db.rows("INSERT INTO character_force_path (character_id, eligible_at, visit_at) VALUES (%s, 1, 2)", who)
    db.rows("INSERT INTO character_force_professions (character_id, place, badge_id) SELECT %s, 1, MIN(Id) FROM badges", who)
    db.rows("INSERT INTO village_prizes (phase, character_id, uses) VALUES (5, %s, 20)", who)
    db.rows("DELETE FROM characters WHERE id = %s", who)
    for table in ("character_force_path", "character_force_professions", "village_prizes", "village_contributions"):
        expect(f"{table}: nothing", db.one(f"SELECT COUNT(*) FROM {table} WHERE character_id = %s", who), 0)


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--host", default="127.0.0.1")
    parser.add_argument("--port", type=int, required=True)
    parser.add_argument("--user", default="root")
    parser.add_argument("--password", default="")
    parser.add_argument("--seed", default="1")
    parser.add_argument("--rounds", type=int, default=40)
    base.args = args = parser.parse_args()
    if args.port == 3306:
        sys.exit("not on port 3306: this test needs a database of its own")
    db, rnd = Db(), random.Random(args.seed)
    content(db)
    talks(db)
    drafts(db)
    loot_test.setup(db)
    dbs = [Db() for _ in range(CONNECTIONS)]
    clock(db, dbs)
    experience(db, dbs, rnd, args.rounds)
    parts(db, dbs, rnd, args.rounds)
    leaves(db)
    print(f"{base.counts['checks']} checks, {len(base.failures)} failed")
    return 1 if base.failures else 0


if __name__ == "__main__":
    sys.exit(main())
