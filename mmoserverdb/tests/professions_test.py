#!/usr/bin/env python3
"""Tests what the database has for doctors, combat medics, squad leaders, commandos and smugglers (migrations 354 to 357): settings with their
sources, what is thrown with its uses and radius, the recruiters' talk, the commands.

It only looks, so any database will do:

    professions_test.py --port 3310

Needs PyMySQL (as the portal does).
"""
import argparse
import sys

import trade_test as base
from trade_test import Db, expect


def settings(db):
    for table in ("squad_settings", "thrown_settings", "smuggler_settings"):
        expect(f"{table}: a source for all but one", db.one(f"SELECT COUNT(*) <= 1 FROM {table} WHERE source = ''"), 1)
    expect("seven squad orders cost something", db.one("SELECT COUNT(*) FROM squad_settings WHERE name REGEXP '_(action|mind)$' AND value > 0"), 12)
    expect("a master smuggler gets through 95 of 100 searches", db.one("SELECT SUM(IF(name = 'evade_box', 4, 1) * value) FROM smuggler_settings WHERE name IN ('evade_novice', 'evade_box', 'evade_master')"), 95.0)
    expect("a secret brings less than a donation costs", db.one("SELECT (SELECT value FROM smuggler_settings WHERE name = 'sell_most') / (SELECT value FROM smuggler_settings WHERE name = 'sell_points')"
           " < (SELECT value FROM smuggler_settings WHERE name = 'buy_large') / (SELECT value FROM smuggler_settings WHERE name = 'buy_large_points')"), 1)


def thrown(db):
    expect("nine grenades", db.one("SELECT COUNT(*) FROM thrown_weapons WHERE command = 'throwgrenade'"), 9)
    expect("four heavy weapons", db.one("SELECT COUNT(*) FROM thrown_weapons WHERE command = 'fireheavyweapon'"), 4)
    expect("each is a weapon", db.one("SELECT COUNT(*) FROM thrown_weapons t LEFT JOIN item_types i ON i.id = t.item_type AND i.object_string LIKE 'object/weapon/%' WHERE i.id IS NULL"), 0)
    lines = ("SELECT COUNT(DISTINCT d.item_type_id) FROM thrown_weapons t JOIN item_family_attribute_defaults d ON d.item_type_id = t.item_type"
             " JOIN attributes a ON a.id = d.attribute_id WHERE a.name = '%s'")
    expect("each says how often it can be used", db.one(lines % "counter_uses_remaining"), 13)
    expect("and twelve how far around", db.one(lines % "cat_wpn_damage.wpn_damage_radius"), 12)
    expect("the radius stands behind the wounds, once", db.one("SELECT COUNT(*) FROM thrown_weapons t JOIN item_family_attribute_defaults r ON r.item_type_id = t.item_type"
           " JOIN attributes a ON a.id = r.attribute_id AND a.name = 'cat_wpn_damage.wpn_damage_radius' JOIN item_family_attribute_defaults o ON o.item_type_id = t.item_type"
           " AND o.attribute_order = r.attribute_order AND o.attribute_id <> r.attribute_id"), 0)
    expect("whoever has to learn it can", db.one("SELECT COUNT(*) FROM thrown_weapons t LEFT JOIN weapon_certificates c ON c.item_type = t.item_type"
           " WHERE t.command <> '' AND (c.item_type IS NULL) <> t.everybody"), 0)


def commands(db):
    expect("a heavy weapon is no attack with the hand's", db.one("SELECT commandgroup FROM command_table WHERE commandname = 'fireHeavyWeapon'"), 0)
    expect("a volley is an attack", db.one("SELECT commandgroup FROM command_table WHERE commandname = 'volleyFireAttack'"), 1)
    expect("eight specials reach 16 m", db.one("SELECT COUNT(*) FROM command_table WHERE maxrangetotarget = 16 AND (commandname LIKE 'flame%%' OR commandname LIKE 'fireAcid%%')"), 8)
    for name in ("healState", "revivePlayer", "dragIncapacitatedPlayer", "consent", "unconsent", "haveconsent", "applyPoison", "applyDisease", "serverSysGroup", "feignDeath", "throwGrenade"):
        expect(name, db.one("SELECT COUNT(*) FROM command_table WHERE commandname = %s", name), 1)


def recruiters(db):
    expect("every answer leads to a page", db.one("SELECT COUNT(*) FROM conversation_pages p JOIN conversation_option_batches b ON b.id = p.option_batch JOIN conversation_options o ON o.id = b.option_id"
           " LEFT JOIN conversation_pages n ON n.conversation_id = 101 AND n.page = o.pageLink WHERE p.conversation_id = 101 AND o.pageLink > 0 AND n.page IS NULL"), 0)
    expect("smugglers' four answers", db.one("SELECT COUNT(*) FROM conversation_options WHERE event BETWEEN 221 AND 224 AND stf_file = 'faction_recruiter'"), 4)
    expect("a secret can be sold on two pages", db.one("SELECT COUNT(DISTINCT p.page) FROM conversation_pages p JOIN conversation_option_batches b ON b.id = p.option_batch WHERE p.conversation_id = 101 AND b.option_id = 2029"), 2)
    expect("consent is kept", db.one("SELECT COUNT(*) FROM information_schema.tables WHERE table_schema = DATABASE() AND table_name IN ('character_consent', 'character_calls')"), 2)


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--host", default="127.0.0.1")
    parser.add_argument("--port", type=int, required=True)
    parser.add_argument("--user", default="root")
    parser.add_argument("--password", default="")
    base.args = parser.parse_args()
    db = Db()
    for part in (settings, thrown, commands, recruiters):
        part(db)
    print(f"{base.counts['checks']} checks, {len(base.failures)} failed")
    return 1 if base.failures else 0


if __name__ == "__main__":
    sys.exit(main())
