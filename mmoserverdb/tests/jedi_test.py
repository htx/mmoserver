#!/usr/bin/env python3
"""Tests what the database has and does for the Jedi (migrations 369 to 372): the trials with their talks and whom they send for, the powers of the
Force, the lightsabers with their crystals and moves; tuning a crystal and making another character, also from many connections at once.

For a database of its own only, as trade_test.py: it makes characters and things. It refuses port 3306 and a database with characters.

    mmoserverdb/setup.sh install          (DB_HOST, DB_PORT, DB_ADMIN_USER)
    jedi_test.py --port 3310 [--rounds 20]

Needs PyMySQL (as the portal does).
"""
import argparse
import random
import sys

import loot_test
import trade_test as base
from trade_test import Db, INVENTORY, character, expect, together

CONNECTIONS = 16
PADAWAN = "force_title_jedi_rank_02"


def trials(db):
    expect("the trials are a quest that can be begun again", db.one("SELECT CONCAT(repeatable, wait_seconds) FROM quest_definitions WHERE name = 'padawan_trials'"), "10")
    expect("the robe at the end, once", db.one("SELECT GROUP_CONCAT(r.step, ' ', t.object_string) FROM quest_rewards r JOIN quest_definitions d ON d.quest_id = r.quest_id"
           " JOIN item_types t ON t.id = r.item_type WHERE d.name = 'padawan_trials'"), "9000 object/tangible/wearables/robe/shared_robe_jedi_padawan.iff")
    expect("only a padawan wears it", db.one("SELECT f.attribute_value FROM item_family_attribute_defaults f JOIN attributes a ON a.id = f.attribute_id JOIN item_types t ON t.id = f.item_type_id"
           " WHERE t.object_string LIKE '%%shared\\_robe\\_jedi\\_padawan.iff' AND a.name = 'skill_required'"), "@skl_n:" + PADAWAN)
    mine = "conversation_id BETWEEN 2861 AND 2899"
    expect("twenty-four talks", db.one(f"SELECT COUNT(DISTINCT conversation_id) FROM conversation_pages WHERE {mine}"), 24)
    expect("no answer leads to nowhere", db.one("SELECT COUNT(*) FROM conversation_pages p JOIN conversation_option_batches b ON b.id = p.option_batch JOIN conversation_options o ON o.id = b.option_id"
           f" WHERE p.{mine} AND o.pageLink > 0 AND NOT EXISTS (SELECT 1 FROM conversation_pages n WHERE n.conversation_id = p.conversation_id AND n.page = o.pageLink)"), 0)
    expect("every page's answers are there", db.one(f"SELECT COUNT(*) FROM conversation_pages p WHERE {mine} AND option_batch > 0 AND NOT EXISTS (SELECT 1 FROM conversation_option_batches b WHERE b.id = p.option_batch)"), 0)
    talkers = db.one("SELECT COUNT(DISTINCT v.value) FROM non_persistent_npc_attributes v JOIN attributes a ON a.id = v.attribute_id WHERE a.name = 'base_conversation' AND v.npc_id BETWEEN 25101 AND 25199")
    expect("somebody for each of them", talkers, 24)
    for kind in ("baz\\_nitch", "falumpaset", "sludge\\_panther"):
        expect(f"{kind} live somewhere", db.one("SELECT COUNT(*) > 0 FROM lairs l JOIN creature_groups g ON g.creature_group_id = l.creature_group JOIN non_persistent_npcs n ON n.id = g.creature_id"
               " WHERE n.stf_variable_id LIKE %s", f"%{kind}%"), 1)
    expect("the baz nitches' lairs have all that lairs have", db.one("SELECT COUNT(DISTINCT c.n) FROM (SELECT COUNT(*) n FROM lair_attributes WHERE lair_id IN (30101, 30102) GROUP BY lair_id) c"), 1)
    expect("their models and names", db.one("SELECT COUNT(*) FROM non_persistent_npcs WHERE id IN (25140, 25141) AND type LIKE 'object/mobile/shared\\_%%baz\\_nitch.iff' AND stf_file_id = 'mob/creature_names'"), 2)


def force(db):
    expect("every power is a command", db.one("SELECT IFNULL(GROUP_CONCAT(p.command), '') FROM force_powers p WHERE NOT EXISTS (SELECT 1 FROM command_table c WHERE CONVERT(c.commandname USING utf8) = p.command)"), "")
    expect("and every command of the disciplines does something", db.one("""
        SELECT IFNULL(GROUP_CONCAT(DISTINCT CONVERT(c.commandname USING utf8)), '') FROM command_table c
         WHERE c.forcecost > 0 AND NOT EXISTS (SELECT 1 FROM force_powers p WHERE p.command = CONVERT(c.commandname USING utf8))"""), "")
    expect("icons by the names of the client's modifiers", db.one("SELECT COUNT(*) FROM force_powers WHERE icon <> '' AND icon NOT REGEXP '^jedi[.](force_[a-z]+[.][1-3]|resist_[a-z]+|avoid_incapacitation)$'"), 0)
    expect("no power needs a weapon", db.one("SELECT COUNT(*) FROM command_table c JOIN force_powers p ON p.command = CONVERT(c.commandname USING utf8) WHERE c.requiredWeaponGroup <> 0 OR c.commandgroup <> 0"), 0)
    expect("attacks cost something", db.one("SELECT COUNT(*) FROM command_table c JOIN force_powers p ON p.command = CONVERT(c.commandname USING utf8) WHERE p.kind IN ('attack', 'choke', 'weaken') AND c.forcecost < 1"), 0)
    expect("their accuracy is a skill's", db.one("SELECT COUNT(*) FROM force_powers p WHERE p.accuracy <> '' AND NOT EXISTS (SELECT 1 FROM skillmods m WHERE m.skillmod_name = p.accuracy)"), 0)
    expect("a source for each", db.one("SELECT COUNT(*) FROM force_powers WHERE source = ''"), 0)
    expect("both commands have the script", db.one("SELECT COUNT(*) FROM command_table WHERE commandname IN ('checkForceStatus', 'findMyTrainer') AND scripthook = 'script/jedi/path.cs'"), 2)
    expect("ninety boxes to learn", db.one("SELECT COUNT(*) FROM skills WHERE skill_name REGEXP '^force_discipline_.*_(novice|0[1-4]|master)$'"), 90)
    expect("trainers of the basic professions in the open", db.one("SELECT COUNT(*) > 50 FROM persistent_npcs WHERE parentId = 0 AND planet_id < 10 AND stf_variable_id IN ('trainer_artisan', 'trainer_brawler',"
           " 'trainer_entertainer', 'trainer_marksman', 'trainer_medic', 'trainer_scout')"), 1)


def sabers(db):
    expect("room for crystals", db.one("SELECT GROUP_CONCAT(DISTINCT container ORDER BY container) FROM item_types WHERE object_string LIKE 'object/weapon/melee/%%/crafted\\_saber/%%' AND object_string NOT LIKE '%%gen5.iff' AND container > 0"),
           "1,2,3,4,5")
    # every draft makes a saber that has room and all that a weapon has
    made = "draft_schematics d JOIN schem_crc c ON c.object_string = d.object_string JOIN draft_schematic_item_link i ON i.schematic_id = c.crc JOIN item_types t ON t.id = i.item_type"
    which = "d.object_string REGEXP 'lightsaber_(training|(one_hand|two_hand|polearm)_gen[1-4]).iff$'"
    expect("thirteen drafts", db.one(f"SELECT COUNT(*) FROM {made} WHERE {which} AND i.item_family = 10 AND t.container > 0 AND d.craftEnabled = 1"), 13)
    for line in ("cat_wpn_damage.wpn_damage_min", "cat_wpn_damage.wpn_damage_max", "wpn_attack_speed", "forcecost", "cat_wpn_attack_cost.wpn_attack_cost_mind", "condition", "crafter"):
        expect(f"each has {line}", db.one(f"SELECT COUNT(*) FROM {made} WHERE {which} AND EXISTS (SELECT 1 FROM item_family_attribute_defaults f JOIN attributes a ON a.id = f.attribute_id"
               " WHERE f.item_type_id = t.id AND f.family_id = 10 AND a.name = %s)", line), 13)
    expect("the pack and the toolkit can be made", db.one("SELECT COUNT(*) FROM draft_schematics WHERE object_string REGEXP '(refined_crystal_pack|item_jedi_tool).iff$' AND craftEnabled = 1"), 2)
    expect("each draft is somebody's", db.one("SELECT COUNT(*) FROM draft_schematics d WHERE " + which + " AND NOT EXISTS (SELECT 1 FROM skills_schematicsgranted g JOIN skills s ON s.skill_id = g.skill_id"
           " WHERE g.schem_group_id = d.group_id AND s.skill_name REGEXP '^force_(discipline_light_saber|title_jedi_rank_01)')"), 0)
    crystals = "item_types t WHERE (t.id BETWEEN 9601 AND 9626 OR t.id BETWEEN 9361 AND 9379)"
    expect("forty-five kinds of crystals", db.one(f"SELECT COUNT(*) FROM {crystals} AND t.object_string LIKE 'object/tangible/component/weapon/lightsaber/shared\\_lightsaber\\_module\\_%%'"), 45)
    expect("all of them untuned", db.one(f"SELECT COUNT(*) FROM {crystals} AND EXISTS (SELECT 1 FROM item_family_attribute_defaults f JOIN attributes a ON a.id = f.attribute_id WHERE f.item_type_id = t.id"
           " AND a.name = 'crystal_owner' AND f.attribute_value = '@jedi_spam:crystal_untuned')"), 45)
    expect("what is dropped is there", db.one("SELECT COUNT(*) FROM loot_pool_items l WHERE l.pool IN ('force_crystal', 'krayt_pearl') AND NOT EXISTS (SELECT 1 FROM item_family_attribute_defaults f"
           " WHERE f.item_type_id = l.item_type_id AND f.family_id = l.item_family)"), 0)
    expect("thirty-eight moves, each with a lightsaber", db.one("SELECT COUNT(*) FROM command_table WHERE commandname LIKE 'saber%%' AND requiredWeaponGroup = 256 AND forcecost_multiplier >= 1 AND damage_multiplier >= 1"), 38)
    expect("the guide's fractions", str(db.one("SELECT forcecost_multiplier FROM command_table WHERE commandname = 'saber1hComboHit3'")), "3.5")


def crystal(db, who, kind=9619):
    return db.one("SELECT sf_DefaultItemCreate(9, %s, %s, 0, 99, 0, 0, 0, '')", kind, who + INVENTORY)


def line(db, item, name):
    return db.one("SELECT GROUP_CONCAT(v.value) FROM item_attributes v JOIN attributes a ON a.id = v.attribute_id WHERE v.item_id = %s AND a.name = %s", item, name)


def tuning(db, dbs, rounds):
    jedi, other = character(1), character(2)
    stone = crystal(db, jedi)
    values = "mindamage 41 attackspeed -0.55 condition 1210/1210"
    expect("not somebody else's", db.one("SELECT sf_CrystalTune(%s, %s, %s, %s)", stone, other, "Other", values), 0)
    expect("untouched", (line(db, stone, "crystal_owner_id"), line(db, stone, "mindamage")), ("0", None))
    expect("tuned", db.one("SELECT sf_CrystalTune(%s, %s, %s, %s)", stone, jedi, "Jedi", values), 1)
    expect("his", (line(db, stone, "crystal_owner"), line(db, stone, "crystal_owner_id")), ("Jedi", str(jedi)))
    expect("and what it is", (line(db, stone, "mindamage"), line(db, stone, "attackspeed"), line(db, stone, "condition")), ("41", "-0.55", "1210/1210"))
    expect("only once", db.one("SELECT sf_CrystalTune(%s, %s, %s, %s)", stone, jedi, "Jedi", "mindamage 50"), 0)
    expect("as it was", line(db, stone, "mindamage"), "41")
    colour = crystal(db, jedi, 9605)
    expect("one that is only a colour", (db.one("SELECT sf_CrystalTune(%s, %s, %s, '')", colour, jedi, "Jedi"), line(db, colour, "color")), (1, "@jedi_spam:saber_color_4"))
    for _ in range(rounds):
        stone = crystal(db, jedi)
        answers = together(dbs, [lambda d, n=n: d.one("SELECT sf_CrystalTune(%s, %s, 'Jedi', %s)", stone, jedi, f"mindamage {n + 1} forcecost -{n % 9 + 1}") for n in range(len(dbs))])
        winners = [n for n, answer in enumerate(answers) if answer == 1]
        if len(winners) != 1 or line(db, stone, "mindamage") != str(winners[0] + 1) or line(db, stone, "forcecost") != f"-{winners[0] % 9 + 1}":
            expect("one of all", (winners, line(db, stone, "mindamage"), line(db, stone, "forcecost")), "one, with its values")
            return
    expect("sixteen at once: one, with its own values", True, True)


def create(d, account, name):
    looks = ", ".join(["0"] * 0x73)
    return d.one(f"CALL sp_CharacterCreate(%s, 2, %s, '', 'crafting_artisan', 'mos_eisley', 1, '', {looks}, NULL, 0, 0, 'object/creature/player/shared_human_male.iff')", account, name)


def slots(db, dbs, rnd, rounds):
    db.rows("INSERT INTO account (account_username, account_password, account_station_id, account_email, account_lastlogin, account_active, account_characters_allowed, account_lastcreate)"
            " VALUES ('jeditest', 'x', 77777, '', NOW(), 1, 1, NOW() - INTERVAL 1 DAY)")
    account = db.one("SELECT account_id FROM account WHERE account_username = 'jeditest'")
    names = iter("Jt" + "".join(rnd.choice("abcdefghijklmnoprstuvw") for _ in range(9)) for _ in range(10000))
    allowed = lambda: db.one("SELECT sf_CharactersAllowed(%s)", account)
    count = lambda: db.one("SELECT COUNT(*) FROM characters WHERE account_id = %s AND archived = 0", account)
    expect("one to begin with", allowed(), 1)
    expect("an account that isn't there", db.one("SELECT sf_CharactersAllowed(4000000000)"), 1)
    first = create(db, account, next(names))
    expect("the first is made", first > 1000, True)
    expect("the second isn't", (create(db, account, next(names)), count()), (17, 1))
    db.rows("INSERT INTO character_skills SELECT %s, skill_id FROM skills WHERE skill_name = 'force_title_jedi_rank_01'", first)
    expect("an initiate isn't enough", allowed(), 1)
    db.rows("INSERT INTO character_skills SELECT %s, skill_id FROM skills WHERE skill_name = %s", first, PADAWAN)
    expect("a Jedi: one more", allowed(), 2)
    expect("the login says so", db.rows("CALL sp_AccountForLogin('jeditest', 'x', 0)")[0][6], 2)
    for _ in range(rounds):
        made = together(dbs, [lambda d, name=next(names): create(d, account, name) for _ in range(len(dbs))])
        if count() != 2 or sum(1 for answer in made if answer > 1000) != 1:
            expect("of sixteen at once one is made", (count(), made), "one")
            return
        db.rows("UPDATE characters SET archived = 1 WHERE account_id = %s AND id <> %s", account, first)
    expect("of sixteen at once one is made, however often", count(), 1)
    second = create(db, account, next(names))
    db.rows("INSERT INTO character_skills SELECT %s, skill_id FROM skills WHERE skill_name = %s", second, PADAWAN)
    expect("two Jedi are no reason for a third", (allowed(), create(db, account, next(names))), (2, 17))
    db.rows("UPDATE characters SET archived = 1 WHERE account_id = %s", account)
    expect("without a Jedi it is over", allowed(), 1)
    db.rows("UPDATE account SET account_characters_allowed = 0 WHERE account_id = %s", account)
    expect("as many as he likes stays so", (allowed(), create(db, account, next(names)) > 1000, create(db, account, next(names)) > 1000), (0, True, True))


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--host", default="127.0.0.1")
    parser.add_argument("--port", type=int, required=True)
    parser.add_argument("--user", default="root")
    parser.add_argument("--password", default="")
    parser.add_argument("--seed", default="1")
    parser.add_argument("--rounds", type=int, default=20)
    base.args = args = parser.parse_args()
    if args.port == 3306:
        sys.exit("not on port 3306: this test needs a database of its own")
    db, rnd = Db(), random.Random(args.seed)
    trials(db)
    force(db)
    sabers(db)
    loot_test.setup(db)
    dbs = [Db() for _ in range(CONNECTIONS)]
    tuning(db, dbs, args.rounds)
    slots(db, dbs, rnd, args.rounds)
    print(f"{base.counts['checks']} checks, {len(base.failures)} failed")
    return 1 if base.failures else 0


if __name__ == "__main__":
    sys.exit(main())
