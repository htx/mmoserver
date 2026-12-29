#!/usr/bin/env python3
"""Write what the pilots' recruiters say, and put the two that are missing where they stood (docs/SPACE.md, "Joining and retiring").

    python3 -I tools/reference/pilot_recruiters_sql.py <extracted folder> > mmoserverdb/migrations/334_pilot_recruiters.sql

Who they are and where is the swganh wiki's (the three pilot professions), their words are the client's (string/en/conversation), who says which when is reconstructed.
"""

import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [HERE, os.path.join(HERE, "..", "client")]
import pilot_later_sql as later  # noqa: E402
import pilot_missions_sql as first  # noqa: E402
from space_pirates_sql import text  # noqa: E402

FIRST_TALK = later.FIRST_TALK + len(later.TRAINERS)
# events of the answers: recruiters.cs. The first three: a place for the datapad, in the order of its table; then retiring
PLACE, RETIRE = 184, 187
# the pages it names
NEW, PILOT, OTHER, DONE = 1, 11, 17, 16

RECRUITERS = [
    # npc; for those who aren't there yet: model, name, where
    (47513150001, 0, ("dressed_rebel_army_captain_human_male_01", "j_pai_brek", 0, -5072, 21, -2343)),
    (47513080969, 1, None), (47513075827, 1, None), (47513150003, 1, ("dressed_imperial_lieutenant_m", "zhanks", 0, -3406, 86, 3101)),
    (47513075887, 2, None)]

# the side's file; a page: what he says, the answers: the pilot's words, event, the page after it
TALKS = [
    ("rebel", "rebel_broker", {
        1: ("c4b91b55", [("e81a1436", 0, 2), ("3fd213c", 0, 9)]),
        2: ("3bde39e1", [("6491bb19", 0, 3), ("d15ec255", 0, 4), ("63cd6ccb", 0, 5)]),
        3: ("80d99409", [("159911f5", PLACE, 6), ("70f18874", 0, 2)]), 4: ("98a75031", [("159911f5", PLACE + 1, 7), ("70f18874", 0, 2)]), 5: ("3714bdfe", [("159911f5", PLACE + 2, 8), ("70f18874", 0, 2)]),
        6: ("43cd3e42", []), 7: ("31bc521f", []), 8: ("c0ca92b1", []), 9: ("aad360f4", []),
        11: ("b8e72ced", [("fc2710b9", 0, 12), ("3fd213c", 0, 15)]), 12: ("b42be0ca", [("658b5a75", 0, 13), ("697a1143", 0, 14)]), 13: ("c3bfda20", [("f72f24be", RETIRE, 16), ("697a1143", 0, 14)]),
        14: ("568d0bc", []), 15: ("7671cbe2", []), 16: ("6ed0d2aa", []), 17: ("2a805b93", [])}),
    ("imperial", "imperial_broker", {
        1: ("14270b3", [("61a663b2", 0, 2), ("445a2be4", 0, 9)]),
        2: ("106caa1d", [("4cafd748", 0, 3), ("1b2086de", 0, 4), ("23ef3e33", 0, 5)]),
        3: ("e0db13e8", [("df2917b1", PLACE, 6), ("70f18874", 0, 2)]), 4: ("86cb9899", [("df2917b1", PLACE + 1, 7), ("70f18874", 0, 2)]), 5: ("3c9c6441", [("df2917b1", PLACE + 2, 8), ("70f18874", 0, 2)]),
        6: ("7287c2b7", []), 7: ("3d734747", []), 8: ("2fe6ab5f", []), 9: ("d1c489c0", []),
        11: ("59be173", [("8812be10", 0, 12), ("169df3bb", 0, 15)]), 12: ("458bda80", [("658b5a75", 0, 13), ("f220efed", 0, 14)]), 13: ("fbeabc76", [("f72f24be", RETIRE, 16), ("f220efed", 0, 14)]),
        14: ("e8ccc35c", []), 15: ("6441a2a6", []), 16: ("6441a2a6", []), 17: ("e2dae58f", [])}),
    ("neutral", "privateer_broker", {
        1: ("c3f7c619", [("f6dbaaf2", 0, 2), ("8cb932b7", 0, 9)]),
        2: ("4cc40305", [("2c417dde", 0, 3), ("fd3512f0", 0, 4), ("83c3a855", 0, 5)]),
        3: ("f800df2d", [("159911f5", PLACE, 6), ("e3ec2640", 0, 2)]), 4: ("8c645195", [("159911f5", PLACE + 1, 7), ("e3ec2640", 0, 2)]), 5: ("fd94591f", [("159911f5", PLACE + 2, 8), ("e3ec2640", 0, 2)]),
        6: ("bedc35ff", []), 7: ("f58ab655", []), 8: ("1d78d511", []), 9: ("f15359b4", []),
        11: ("13dd951a", [("a6f3f40b", 0, 12), ("169df3bb", 0, 15)]), 12: ("d0969d78", [("71bc4ac7", 0, 13), ("eaf87760", 0, 14)]), 13: ("bdf43a8a", [("f72f24be", RETIRE, 16), ("eaf87760", 0, 14)]),
        14: ("fcd4dd70", []), 15: ("1d546116", []), 16: ("2059cc73", []), 17: ("79be144a", [])}),
]


def main(folder):
    talk = later.LaterTalk(os.path.join(folder, "string/en/conversation"))
    numbers = [FIRST_TALK + n for n in range(len(TALKS))]
    for number, (side, file, pages) in zip(numbers, TALKS):
        talk.begin(number, "Pilots' recruiter: " + side, file)
        for page in range(1, max(pages) + 1):
            if page in pages:
                says, answers = pages[page]
                talk.page(page, "s_" + says, [("s_" + a, event, then) for a, event, then in answers])
            else:
                talk.page(page, "", custom="-")
    print("""-- The pilots' recruiters (docs/SPACE.md, "Joining and retiring"): they say where one learns to fly, and take a pilot's papers back. Two of the five weren't there.
-- Written by tools/reference/pilot_recruiters_sql.py: edit that, not this. The script is data/script/space/recruiters.cs.
--
-- Needs migration 333. Safe to run twice.
USE swganh;
""")
    print("INSERT IGNORE INTO conversation_event_types (id, description) VALUES\n%s;" % ",\n".join(
        ["  (%d, 'pilots'' recruiter: the way to the %s')" % (PLACE + i, w) for i, w in enumerate(("first", "second", "third"))] + ["  (%d, 'pilots'' recruiter: retires')" % RETIRE]))
    first.write_talk(talk, numbers, 1)
    print("\nREPLACE INTO conversations (id, description) VALUES\n  %s;" % ",\n  ".join(talk.names))
    new = [(npc, *more) for npc, _, more in RECRUITERS if more]
    print("""
DELETE FROM persistent_npcs WHERE id IN (%s);
INSERT INTO persistent_npcs (id, parentId, family, type, firstName, lastName, posture, moodId, state, cl, faction, oX, oY, oZ, oW, x, y, z, planet_id, stf_variable_id, stf_file_id, scale) VALUES
  %s;""" % (", ".join(str(n[0]) for n in new), ",\n  ".join("(%d, 0, 13, 'object/mobile/shared_%s.iff', '', '', 0, 0, 0, 1, 1, 0, 1, 0, 0, %d, %d, %d, %d, %s, 'npc_spawner_n', 1)" % (npc, model, x, y, z, planet, text(name))
                                                            for npc, model, name, planet, x, y, z in new)))
    print("""
UPDATE persistent_npcs SET family = 13 WHERE id IN (%s);
INSERT INTO persistent_npc_attributes (npc_id, attribute_id, value, `order`)
  SELECT r.npc, a.id, r.talk, 0 FROM (SELECT %s) r JOIN attributes a ON a.name = 'base_conversation'
  ON DUPLICATE KEY UPDATE value = VALUES(value);

INSERT INTO config_zone_scripts (planet_id, file, priority)
  SELECT p.planet_id, 'script/space/recruiters.cs', 0 FROM planet p
   WHERE p.name IN ('corellia', 'tatooine', 'naboo')
     AND NOT EXISTS (SELECT 1 FROM config_zone_scripts c WHERE c.planet_id = p.planet_id AND c.file = 'script/space/recruiters.cs');""" % (
        ", ".join(str(r[0]) for r in RECRUITERS), " UNION ALL SELECT ".join("%d%s, %d%s" % (npc, " AS npc" if i == 0 else "", numbers[side], " AS talk" if i == 0 else "") for i, (npc, side, _) in enumerate(RECRUITERS))))


if __name__ == "__main__":
    if len(sys.argv) != 2:
        sys.exit(__doc__)
    main(sys.argv[1])
