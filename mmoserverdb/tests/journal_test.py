#!/usr/bin/env python3
"""Tests that everything of the quests of the client's journal (migration 403, docs/JOURNAL_QUESTS.md) and of the longer stories (404,
docs/LONG_QUESTS.md) and of the races (405, docs/RACES.md) is in the database: INSERT IGNORE leaves out a row whose number is taken, or that names something that
isn't there, without a word. Reads only.

    mmoserverdb/setup.sh install          (DB_HOST, DB_PORT, DB_ADMIN_USER)
    journal_test.py --port 3310

Needs PyMySQL (as the portal does).
"""
import argparse
import os
import sys

import pymysql

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "tools", "reference"))
import journal_sql as journal  # noqa: E402
import long_quests_sql as stories  # noqa: E402
import races_sql as races  # noqa: E402

MINE = f"BETWEEN {journal.FIRST_QUEST} AND {journal.FIRST_QUEST + len(journal.QUESTS) - 1}"
TALKS = f"BETWEEN {journal.FIRST_CONVERSATION} AND {journal.FIRST_CONVERSATION + len(journal.TALK) - 1}"
PAGES = sum(len(pages) for _, pages in journal.journal_talks.TALKS.values())
ANSWERS = sum(len(answers) for _, pages in journal.journal_talks.TALKS.values() for _, answers in pages.values())
JOBS = [job for series in stories.SERIES.values() for giver in series["givers"] for job in giver["jobs"]]
THEIRS = f"BETWEEN {stories.FIRST_QUEST} AND {stories.FIRST_QUEST + len(JOBS) - 1}"
GIVERS = f"BETWEEN {stories.FIRST_GIVER} AND {stories.FIRST_GIVER + sum(len(series['givers']) for series in stories.SERIES.values()) - 1}"
GROUPS = sum(len(groups) for _, _, groups in journal.CAMPS)
QUESTIONS = {
    "who takes part": f"SELECT COUNT(*) = {len(journal.NPC)} FROM non_persistent_npcs WHERE id BETWEEN {journal.FIRST_NPC} AND {journal.FIRST_NPC + len(journal.NPC) - 1}",
    "those who stood there have their talk": f"SELECT COUNT(*) = {len(journal.STANDING)} FROM persistent_npcs n INNER JOIN persistent_npc_attributes v ON (v.npc_id = n.id) INNER JOIN attributes a"
                                             f" ON (a.id = v.attribute_id AND a.name = 'base_conversation') WHERE n.family = 13 AND n.id IN ({', '.join(map(str, journal.STANDING))}) AND v.value {TALKS}",
    "talks": f"SELECT COUNT(*) = {len(journal.TALK)} FROM conversations WHERE id {TALKS}",
    "what is said": f"SELECT COUNT(*) = {PAGES} FROM conversation_pages WHERE conversation_id {TALKS}",
    "answers": f"SELECT COUNT(*) = {ANSWERS} FROM conversation_pages p INNER JOIN conversation_option_batches b ON (b.id = p.option_batch) INNER JOIN conversation_options o ON (o.id = b.option_id)"
               f" WHERE p.conversation_id {TALKS} AND p.option_batch > 0",
    "answers that lead somewhere": "SELECT COUNT(*) = 0 FROM conversation_pages p INNER JOIN conversation_option_batches b ON (b.id = p.option_batch) INNER JOIN conversation_options o ON (o.id = b.option_id)"
                                   f" WHERE p.conversation_id {TALKS} AND p.option_batch > 0 AND NOT EXISTS (SELECT 1 FROM conversation_pages t WHERE t.conversation_id = p.conversation_id AND t.page = o.pageLink)",
    "quests": f"SELECT COUNT(*) = {len(journal.QUESTS)} FROM quest_definitions WHERE quest_id {MINE}",
    "in the journal": f"SELECT COUNT(*) = {sum(shown for shown, _, _ in journal.QUESTS.values())} FROM quest_definitions WHERE quest_id {MINE} AND journal_list = CONCAT('quest/', name)",
    "what is paid": f"SELECT COUNT(*) = {sum(len(all_) for _, _, pays in journal.QUESTS.values() for all_ in pays.values())} FROM quest_rewards WHERE quest_id {MINE}",
    "every thing has its kind": f"SELECT COUNT(*) = 0 FROM quest_rewards r WHERE r.quest_id {MINE} AND r.kind = 'item' AND NOT EXISTS (SELECT 1 FROM item_family_attribute_defaults d WHERE d.item_type_id = r.item_type AND d.family_id = r.item_family)",
    "every side is one": f"SELECT COUNT(*) = 0 FROM quest_rewards r WHERE r.quest_id {MINE} AND r.kind = 'faction' AND NOT EXISTS (SELECT 1 FROM faction f WHERE f.name = r.what)",
    "the schematics can be learned": "SELECT COUNT(*) = 3 FROM schematic_items s INNER JOIN item_types t ON (t.id = s.item_type_id) WHERE t.object_string REGEXP 'loot_schematic/shared_(shisa|droid_head|diagnostic_screen)_schematic'",
    "what one finds": f"SELECT COUNT(DISTINCT t.id) = {len(journal.ITEM)} FROM item_types t INNER JOIN item_family_attribute_defaults d ON (d.item_type_id = t.id AND d.family_id = 9)"
                      f" WHERE t.id BETWEEN {min(journal.ITEM.values())} AND {max(journal.ITEM.values())}",
    "the camps": f"SELECT COUNT(DISTINCT l.id) = {GROUPS} FROM lairs l INNER JOIN creature_groups g ON (g.creature_group_id = l.creature_group) INNER JOIN non_persistent_npcs n ON (n.id = g.creature_id)"
                 f" WHERE l.id BETWEEN {journal.FIRST_LAIR} AND {journal.FIRST_LAIR + GROUPS - 1}",
    "missions in space": f"SELECT COUNT(*) = {len(journal.SPACE)} FROM space_missions m INNER JOIN quest_definitions d ON (d.name = m.mission AND d.journal_list = m.mission) WHERE m.mission LIKE 'spacequest/assassinate/c\\_%'",
    "their ships": f"SELECT COUNT(*) = {sum(len(ships) for ships in journal.SPACE.values())} FROM space_mission_ships s INNER JOIN ship_kits k ON (k.kit = s.kit) INNER JOIN space_npcs n ON (n.kit = s.kit)"
                   " WHERE s.mission LIKE 'spacequest/assassinate/c\\_%' AND EXISTS (SELECT 1 FROM ship_kit_parts p WHERE p.kit = s.kit)",
    "where they fly": f"SELECT COUNT(*) = {len(journal.SPACE) * len(journal.POINTS)} FROM space_mission_points WHERE mission LIKE 'spacequest/assassinate/c\\_%'",
    "stories: the jobs": f"SELECT COUNT(*) = {len(JOBS)} FROM quest_jobs j INNER JOIN quest_definitions d ON (d.quest_id = j.quest_id) INNER JOIN quest_givers g ON (g.giver_id = j.giver_id) INNER JOIN non_persistent_npcs n"
                         f" ON (n.id = j.target) WHERE j.quest_id {THEIRS} AND (j.helper = 0 OR EXISTS (SELECT 1 FROM non_persistent_npcs h WHERE h.id = j.helper)) AND (j.other = 0 OR EXISTS (SELECT 1 FROM non_persistent_npcs h WHERE h.id = j.other))",
    "stories: every giver stands somewhere and talks": f"SELECT COUNT(DISTINCT g.giver_id) = (SELECT COUNT(*) FROM quest_givers WHERE giver_id {GIVERS}) FROM quest_givers g INNER JOIN persistent_npc_attributes v ON (v.value = g.conversation_id)"
                                                       " INNER JOIN attributes a ON (a.id = v.attribute_id AND a.name = 'base_conversation') INNER JOIN persistent_npcs n ON (n.id = v.npc_id AND n.family = 13 AND n.planet_id ="
                                                       f" g.planet_id) WHERE g.giver_id {GIVERS}",
    "stories: in rooms that exist": f"SELECT COUNT(*) = 0 FROM persistent_npcs n WHERE n.id BETWEEN {stories.FIRST_NPC} AND {stories.FIRST_NPC + 100} AND n.parentId > 0 AND NOT EXISTS (SELECT 1 FROM cells c WHERE c.id = n.parentId)",
    "stories: what they want to see": f"SELECT COUNT(*) = 5 FROM quest_giver_wants w WHERE w.giver_id {GIVERS} AND EXISTS (SELECT 1 FROM item_family_attribute_defaults d WHERE d.item_type_id = w.item_type AND d.family_id = w.item_family)",
    "stories: everything they pay has its kind": f"SELECT COUNT(*) = {sum(len(job['pays']) for job in JOBS) + 1} FROM quest_rewards r WHERE (r.quest_id {THEIRS} OR r.quest_id = {stories.BOMB_QUEST}) AND r.kind = 'item'"
                                                 " AND EXISTS (SELECT 1 FROM item_family_attribute_defaults d WHERE d.item_type_id = r.item_type AND d.family_id = r.item_family)",
    "stories: the rifle is one": f"SELECT COUNT(*) = 1 FROM item_types WHERE id = {stories.RIFLE} AND object_string LIKE '%rifle_tusken.iff'",
    "stories: Huff comes after Borvo": "SELECT COUNT(*) = 1 FROM quest_series WHERE series = 'huff' AND needs = 'borvo'",
    "stories: the bomb's script": "SELECT GROUP_CONCAT(planet_id ORDER BY planet_id) = '6,8' FROM config_zone_scripts WHERE file = 'script/quests/zicx/bomb.cs'",
    "races: the tracks, their droids and badges": f"SELECT COUNT(*) = {len(races.TRACKS)} FROM race_tracks t INNER JOIN non_persistent_npcs n ON (n.id = t.droid) INNER JOIN badges b ON (b.name = t.badge) INNER JOIN conversations c ON (c.id = t.conversation_id)",
    "races: the checkpoints": f"SELECT COUNT(*) = {sum(len(track[-1]) + 1 for track in races.TRACKS.values())} FROM race_checkpoints",
    "races: what the droids say": f"SELECT COUNT(*) = {sum(len(races.talk(name)[1]) for name in races.TRACKS)} FROM conversation_pages WHERE conversation_id IN (SELECT conversation_id FROM race_tracks)",
    "the script on every planet": "SELECT COUNT(*) = 10 FROM config_zone_scripts WHERE file = 'script/quests/journal/journal.cs' AND planet_id < 10",
}


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--host", default="127.0.0.1")
    parser.add_argument("--port", type=int, required=True)
    parser.add_argument("--user", default="root")
    parser.add_argument("--password", default=os.environ.get("MYSQL_PWD", ""))
    args = parser.parse_args()
    db = pymysql.connect(host=args.host, port=args.port, user=args.user, password=args.password, database="swganh").cursor()
    failed = 0
    for what, sql in QUESTIONS.items():
        db.execute(sql)
        right = bool(db.fetchone()[0])
        failed += not right
        print(("ok    " if right else "WRONG ") + what)
    print(f"{len(QUESTIONS)} questions, {failed} wrong")
    return failed > 0


if __name__ == "__main__":
    sys.exit(main())
