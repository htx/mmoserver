#!/usr/bin/env python3
"""Tests the dungeons that every group has for itself (migration 392, docs/DUNGEONS.md) and the Corellian Corvette (393, docs/CORVETTE.md): who gets which copy, with several who ask at
once; guests; where somebody begins who logs in; and that everything of the corvette is in the database.

    mmoserverdb/setup.sh install          (DB_HOST, DB_PORT, DB_ADMIN_USER)
    dungeon_test.py --port 3310

Changes the tables dungeon_runs and dungeon_guests and two characters that it makes itself; what it made is gone at the end. Needs PyMySQL (as the portal does).
"""
import argparse
import os
import sys
import threading

import pymysql

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "tools", "reference"))
import corvette_sql as corvette  # noqa: E402

ONE, OTHER = 987654321030, 987654321040   # no characters have these numbers
WORLD = 31


def between(ids):
    return f"BETWEEN {min(ids.values())} AND {max(ids.values())}"


QUESTIONS = {
    "sixteen copies for each side, with their rooms": "SELECT COUNT(*) = 48 AND COUNT(DISTINCT c.dungeon) = 3 AND MIN(n) = 66 AND MAX(n) = 66 FROM dungeon_copies c INNER JOIN"
                                                      " (SELECT parent_id, COUNT(*) AS n FROM cells GROUP BY parent_id) r ON (r.parent_id = c.building)",
    "three places in each where the dead wake up": "SELECT COUNT(*) = 144 AND COUNT(DISTINCT s.parentid) = 48 FROM spawn_clone s INNER JOIN dungeon_copies c ON (s.parentid = c.building + 1)",
    "and they count as a place for that": "SELECT COUNT(*) = 0 FROM dungeon_copies c INNER JOIN buildings b ON (b.id = c.building) INNER JOIN building_types t ON (t.id = b.type_id) WHERE t.family <> 11",
    "who takes part": f"SELECT COUNT(*) = {len(corvette.NPC)} FROM non_persistent_npcs WHERE id {between(corvette.NPC)}",
    "who fights knows how": f"SELECT COUNT(*) = 0 FROM non_persistent_npc_attributes v INNER JOIN attributes a ON (a.id = v.attribute_id AND a.name = 'creature_is_aggressive') WHERE v.npc_id {between(corvette.NPC)}"
                            " AND v.value = '1' AND (SELECT COUNT(*) FROM non_persistent_npc_attributes w INNER JOIN attributes b ON (b.id = w.attribute_id) WHERE w.npc_id = v.npc_id"
                            " AND b.name IN ('creature_damage_min', 'creature_damage_max', 'creature_tohit', 'creature_xp', 'creature_attack_range', 'creature_weapon')) < 6",
    "things": f"SELECT COUNT(*) = {len(corvette.ITEM)} FROM item_types t WHERE t.id {between(corvette.ITEM)} AND (SELECT COUNT(*) FROM item_family_attribute_defaults d WHERE d.item_type_id = t.id) >= 2",
    "talks": f"SELECT COUNT(*) = {sum(len(pages) for _, pages in corvette.corvette_talks.TALKS.values())} FROM conversation_pages WHERE conversation_id {between(corvette.TALK)}",
    "answers that lead somewhere": "SELECT COUNT(*) = 0 FROM conversation_pages p INNER JOIN conversation_option_batches b ON (b.id = p.option_batch) INNER JOIN conversation_options o ON (o.id = b.option_id)"
                                   f" WHERE p.conversation_id {between(corvette.TALK)} AND o.pageLink > 0 AND NOT EXISTS (SELECT 1 FROM conversation_pages t WHERE t.conversation_id = p.conversation_id AND t.page = o.pageLink)",
    "seven stand there already": f"SELECT COUNT(*) = {len(corvette.STANDING)} FROM persistent_npcs n INNER JOIN persistent_npc_attributes v ON (v.npc_id = n.id) INNER JOIN attributes a ON"
                                 f" (a.id = v.attribute_id AND a.name = 'base_conversation') WHERE n.family = 13 AND v.value {between(corvette.TALK)}",
    "nine jobs and their reward": f"SELECT COUNT(*) = {len(corvette.QUESTS)} AND SUM(r.item_type = {corvette.ITEM['LandspeederSchematic']}) = {len(corvette.QUESTS)} FROM quest_definitions q INNER JOIN quest_rewards r"
                                  f" ON (r.quest_id = q.quest_id AND r.step = 3) WHERE q.quest_id {between(corvette.QUESTS)}",
    "their badges": "SELECT COUNT(*) = 9 FROM badges WHERE name LIKE 'bdg\\_corvette\\_%'",
    "who stands where": "SELECT COUNT(*) = %d AND COUNT(DISTINCT p.dungeon) = 3 AND SUM(p.part = 'officer') = 6 FROM dungeon_people p INNER JOIN non_persistent_npcs n ON (n.id = p.npc_id)" % len(list(corvette.places())),
    "the speeder: three parts, once, for a master artisan": "SELECT COUNT(*) = 3 AND SUM(d.type = 5) = 1 AND MIN(l.uses) = 1 FROM schem_crc c INNER JOIN draft_schematics_slots s ON (s.schematic_id = c.crc) INNER JOIN draft_slots d"
                                                            " ON (d.id = s.draft_slot_id AND d.amount > 0) INNER JOIN learnable_schematics l ON (l.schematic = c.crc) INNER JOIN skills k ON"
                                                            " (k.skill_id = l.skill_id AND k.skill_name = 'crafting_artisan_master') WHERE c.name = 'landspeeder_av21'",
    "no two schematics have the same number": "SELECT COUNT(*) = COUNT(DISTINCT weightsbatch_id) FROM draft_schematics",
    "a deed comes of it": f"SELECT COUNT(*) = 1 FROM schem_crc c INNER JOIN draft_schematic_item_link i ON (i.schematic_id = c.crc) INNER JOIN item_types t ON (t.id = i.item_type) WHERE c.name = 'landspeeder_av21'"
                          f" AND t.id = {corvette.ITEM['LandspeederDeed']}",
}


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--host", default="127.0.0.1")
    parser.add_argument("--port", type=int, required=True)
    parser.add_argument("--user", default="root")
    parser.add_argument("--password", default=os.environ.get("MYSQL_PWD", ""))
    args = parser.parse_args()

    def connect():
        return pymysql.connect(host=args.host, port=args.port, user=args.user, password=args.password, database="swganh", autocommit=True)

    connection = connect()
    failed = [0, 0]

    def ask(sql, *values):
        with connection.cursor() as cursor:
            cursor.execute(sql, values)
            row = cursor.fetchone()
            return row[0] if row else None

    def check(what, right):
        failed[0] += 1
        failed[1] += not right
        print(("ok    " if right else "WRONG ") + what)

    for what, sql in QUESTIONS.items():
        with connection.cursor() as cursor:
            cursor.execute(sql)
            check(what, bool(cursor.fetchone()[0]))

    def clean():
        ask("DELETE g FROM dungeon_guests g INNER JOIN dungeon_runs r ON (r.id = g.run_id) WHERE r.purpose = 'test'")
        ask("DELETE FROM dungeon_runs WHERE purpose = 'test'")
        ask("DELETE FROM character_attributes WHERE character_id IN (%s, %s)", ONE, OTHER)
        ask("DELETE FROM characters WHERE id IN (%s, %s)", ONE, OTHER)

    clean()
    if ask("SELECT COUNT(*) FROM dungeon_runs WHERE holds IS NOT NULL"):
        sys.exit("somebody is in a dungeon: not with this database")
    try:
        # twenty ask at once for sixteen
        got = []

        def take():
            mine = connect()
            with mine.cursor() as cursor:
                cursor.execute("SELECT sf_DungeonTake('corvette_rebel', 'test', %s, 3600)", (ONE,))
                got.append(cursor.fetchone()[0])
            mine.close()

        threads = [threading.Thread(target=take) for _ in range(20)]
        for thread in threads:
            thread.start()
        for thread in threads:
            thread.join()
        check("of twenty who ask at once sixteen get one", sorted(run > 0 for run in got) == [False] * 4 + [True] * 16)
        check("each another one", ask("SELECT COUNT(DISTINCT holds) FROM dungeon_runs WHERE purpose = 'test'") == 16)
        check("the other side's are free", (other := ask("SELECT sf_DungeonTake('corvette_imperial', 'test', %s, 3600)", OTHER)) > 0)
        run = next(r for r in got if r)
        ask("CALL sp_DungeonOver(%s)", run)
        again = ask("SELECT sf_DungeonTake('corvette_rebel', 'test', %s, 3600)", ONE)
        check("who has left makes room", again > 0 and ask("SELECT sf_DungeonTake('corvette_rebel', 'test', %s, 3600)", ONE) == 0)
        ask("UPDATE dungeon_runs SET ends_at = UNIX_TIMESTAMP() - 30 WHERE id = %s", again)
        check("when the time is over it isn't free at once", ask("SELECT sf_DungeonTake('corvette_rebel', 'test', %s, 3600)", ONE) == 0)
        ask("UPDATE dungeon_runs SET ends_at = UNIX_TIMESTAMP() - 300 WHERE id = %s", again)
        check("but soon after, also if nobody has cleared it", (run := ask("SELECT sf_DungeonTake('corvette_rebel', 'test', %s, 3600)", ONE)) > 0)
        check("nothing for a dungeon that there isn't", ask("SELECT sf_DungeonTake('nowhere', 'test', %s, 3600)", ONE) == 0)

        guest = "SELECT sf_DungeonGuest(%s, %s, %s, 5, 0, 10, 20, 30)"
        check("a guest, once", ask(guest, run, ONE, 2) == 1 and ask(guest, run, ONE, 2) == 0)
        check("one more, and no third", ask(guest, run, OTHER, 2) == 1 and ask(guest, run, 7, 2) == 0)
        check("he is where he belongs", ask("SELECT sf_DungeonRunOf(%s)", ONE) == run)
        check("nobody is in two", ask(guest, other, OTHER, 10) == 1 and ask("SELECT sf_DungeonRunOf(%s)", OTHER) == other and ask("SELECT gone FROM dungeon_guests WHERE run_id = %s AND character_id = %s", run, OTHER) == 1)

        # who logs in
        with connection.cursor() as cursor:
            cursor.execute("SET foreign_key_checks = 0")
            cursor.executemany("INSERT INTO characters (id, planet_id, parent_id, x, y, z) VALUES (%s, %s, 1945495, 1, 2, 3)", [(ONE, WORLD), (OTHER, WORLD)])
            cursor.executemany("INSERT INTO character_attributes (character_id, posture, health_current) VALUES (%s, 14, 0)", [(ONE,), (OTHER,)])
            cursor.execute("SET foreign_key_checks = 1")
        where = "SELECT CONCAT_WS(' ', planet_id, parent_id, ROUND(x), ROUND(y), ROUND(z)) FROM characters WHERE id = %s"
        check("in there again as long as it goes on", ask("SELECT sf_LoginZone(%s, 1)", ONE) == WORLD and ask(where, ONE) == f"{WORLD} 1945495 1 2 3")
        check("at home if nobody runs it", ask("SELECT sf_LoginZone(%s, 0)", ONE) == 5 and ask(where, ONE) == "5 0 10 20 30")
        check("on his feet", ask("SELECT posture = 0 AND health_current > 0 FROM character_attributes WHERE character_id = %s", ONE) == 1)
        check("and not in there any more", ask("SELECT sf_DungeonRunOf(%s)", ONE) == 0)
        ask("CALL sp_DungeonWorldStarts(%s)", WORLD)
        check("after a restart nobody has anything", ask("SELECT COUNT(*) FROM dungeon_runs WHERE holds IS NOT NULL") == 0 and ask("SELECT sf_LoginZone(%s, 1)", OTHER) == 5 and ask(where, OTHER) == "5 0 10 20 30")
        ask("DELETE FROM dungeon_guests WHERE character_id = %s", ONE)
        ask("UPDATE characters SET planet_id = %s WHERE id = %s", WORLD, ONE)
        check("who was never a guest: Mos Eisley", ask("SELECT sf_LoginZone(%s, 1)", ONE) == 8 and ask(where, ONE) == "8 0 3528 5 -4804")
        check("everybody else where he was", ask("SELECT sf_LoginZone(%s, 1)", ONE) == 8)
        ask("UPDATE dungeon_runs SET ends_at = 5 WHERE purpose = 'test'")
        ask("CALL sp_DungeonWorldStarts(%s)", WORLD)
        check("and what is long over is forgotten", ask("SELECT COUNT(*) FROM dungeon_runs WHERE purpose = 'test'") == 0)
    finally:
        clean()
    print(f"{failed[0]} questions, {failed[1]} wrong")
    return failed[1] > 0


if __name__ == "__main__":
    sys.exit(main())
