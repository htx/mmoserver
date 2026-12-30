#!/usr/bin/env python3
"""Generate migration 362_bounty_marks.sql: how strong the marks of bounty hunters are.

    python3 -I tools/reference/bounty_marks_sql.py > mmoserverdb/migrations/362_bounty_marks.sql

Two hunters with Investigation I wrote down what they met ("Bounty Hunter 21 (Source)", swganh wiki). A mark of "difficulty 17" had 9,064 health, 10,353
action and 8,698 mind, hit for about 300, and gave 3,968 weapon experience; another one, of a bounty that paid as much, 8,935, 9,920 and 9,767. By the
wiki's pages of armed people that is one of level 29 or 30 (level 29 gives 3,926), so the mission's difficulty isn't the mark's level: it is 12 higher.
Nobody measured the easy marks ("a little easier"), which stay what they were.
"""
from bounty_sql import ARMS, FIRST_MARK, STRENGTH, rows, text

FIRST_NEW = FIRST_MARK + len(STRENGTH) * len(ARMS)
# as in bounty_sql.STRENGTH: the middle of the wiki's armed people of that level and the two next to it. Those up to 35 are there already.
WIKI = [(28, 8100, 9900, 270, 280, 55, 3687), (30, 8400, 10200, 290, 300, 55, 4169), (32, 8400, 10200, 305, 320, 55, 4667), (35, 8800, 10800, 320, 350, 55, 5448),
        (38, 9100, 11100, 335, 380, 55, 6272), (41, 9300, 11300, 345, 400, 55, 7139), (44, 9700, 11900, 365, 440, 55, 8041), (47, 10000, 12000, 385, 480, 55, 8987)]
NAMES = ["creature_ham_min", "creature_ham_max", "creature_damage_min", "creature_damage_max", "creature_tohit", "creature_xp"]


def main():
    old = {s[0]: s for s in STRENGTH}
    changes, marks, lines = [], [], []
    number = FIRST_NEW
    for row in WIKI:
        level = row[0]
        if level in old:
            changes += [(level, name, was, now) for name, was, now in zip(NAMES, old[level][1:], row[1:]) if was != now]
            changes += [(level, name, sum(old[level][1:3]) // 2, sum(row[1:3]) // 2) for name in ("creature_health", "creature_action", "creature_mind")]
            continue
        for _, late, reach in ARMS:
            middle = sum(row[1:3]) // 2
            marks.append((number, level))
            values = list(zip(NAMES, row[1:])) + [("creature_" + pool, middle) for pool in ("health", "action", "mind", "constitution", "focus", "quickness", "stamina", "strength", "willpower")]
            values += [("creature_damage_max_range", reach), ("creature_weapon", "object/weapon/" + late), ("creature_humanoid", 1), ("killer", 1)]
            values += [(name, 0) for name in ("creature_is_aggressive", "creature_is_roaming", "creature_group_assist", "creature_respawn_delay", "stalking")]
            lines += [(number, name, value) for name, value in values]
            number += 1
    first, last = marks[0][0], marks[-1][0]
    print("""-- Marks of bounty hunters as strong as in 2004 (KNOWN_ISSUES #300, docs/BOUNTY_HUNTER.md "How strong they are").
-- Written by tools/reference/bounty_marks_sql.py: change that, not this.
--
-- Together with the new ZoneServer: an older one doesn't know `mark_harder`, and takes the marks of the mission's level as before. Safe to run twice;
-- a number that somebody has changed stays.
USE swganh;

INSERT IGNORE INTO bounty_settings (name, value, source) VALUES
  ('mark_harder', 12, 'levels a mark of a medium or hard bounty is above the mission''s difficulty; two measured, wiki, Bounty Hunter 21 (Source)');

CREATE TEMPORARY TABLE marks_now (level INT, name VARCHAR(64), was VARCHAR(16), is_now VARCHAR(16), PRIMARY KEY (level, name)) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;
INSERT INTO marks_now VALUES""")
    print(rows([str(l), text(n), text(a), text(b)] for l, n, a, b in changes))
    print("""UPDATE non_persistent_npc_attributes v JOIN attributes a ON a.id = v.attribute_id JOIN bounty_marks m ON m.npc_id = v.npc_id
  JOIN non_persistent_npcs n ON n.id = m.npc_id JOIN marks_now w ON w.level = n.level AND w.name = a.name
  SET v.value = w.is_now WHERE v.value = w.was;
DROP TEMPORARY TABLE marks_now;

INSERT IGNORE INTO non_persistent_npcs (id, family, species_id, loot_group_id, type, stf_variable_id, stf_file_id, level, faction, posture, moodID, state, scale) VALUES""")
    print(rows([str(n), "8", "1", "1", text("object/mobile/shared_dressed_criminal_thug_human_male_01.iff"), text("criminal"), text("mob/creature_names"), str(level), "1", "0", "0", "0", "1"]
               for n, level in marks))
    print("""CREATE TEMPORARY TABLE mark_lines (npc_id BIGINT UNSIGNED, name VARCHAR(64), value VARCHAR(255), PRIMARY KEY (npc_id, name)) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;
INSERT INTO mark_lines VALUES""")
    print(rows([str(n), text(name), text(value)] for n, name, value in lines))
    print("""INSERT IGNORE INTO non_persistent_npc_attributes (npc_id, attribute_id, value, `order`)
  SELECT l.npc_id, a.id, l.value, 0 FROM mark_lines l JOIN attributes a ON a.name = l.name;
DROP TEMPORARY TABLE mark_lines;
INSERT IGNORE INTO bounty_marks (npc_id) SELECT id FROM non_persistent_npcs WHERE id BETWEEN %d AND %d;""" % (first, last))


if __name__ == "__main__":
    main()
