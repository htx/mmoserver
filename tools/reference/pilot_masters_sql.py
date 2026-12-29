#!/usr/bin/env python3
"""Write the two admirals who make masters of pilots (docs/SPACE.md, "Masters"): their missions and what they say.

    python3 -I tools/reference/pilot_masters_sql.py <extracted folder> > mmoserverdb/migrations/336_pilot_masters.sql

The folder is the one pilot_missions_sql.py wants. The missions and the words are the client's (string/en/spacequest/destroy/master_*, string/en/conversation/*_master_trainer); who sends whom there and
what they bring is as the SWG wiki has it ("Admiral Willham Burke", "Grand Admiral Niall Declann"); which line is said when is reconstructed.
"""

import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [HERE, os.path.join(HERE, "..", "client")]
import kessel_sql as kessel  # noqa: E402
import pilot_later_sql as later  # noqa: E402
import pilot_missions_sql as first  # noqa: E402
from space_pirates_sql import text  # noqa: E402

FIRST_QUEST, FIRST_TALK = 12560, 2776
ACCEPT, REPORT, LEARN = 173, 174, 175
CLOTHES = 7     # item family

START = (7000, 7000, 7000)
BURKE, DECLANN = 47513085495, 47244641583
ADMIRALS = [
    dict(npc=BURKE, side="rebel", file="rebel_master_trainer", prey=kessel.IMPERIALS, corvette="kessel_corvette_imperial", end=(-6231, -259, -6059),
         own=(1105, 1285), others=(1248, 826), after={"corellia_rebel": 0, "tatooine_rebel": 0, "naboo_rebel": 0, "tatooine_privateer": 1, "corellia_privateer": 2}),
    dict(npc=DECLANN, side="imperial", file="imperial_master_trainer", prey=kessel.REBELS, corvette="kessel_corvette_rebel", end=(-7260, 4873, 6341),
         own=(1258, 974), others=(1248, 826), after={"corellia_imperial": 0, "naboo_imperial": 0, "tatooine_imperial": 0, "naboo_privateer": 1, "corellia_privateer": 2}),
]
CREDITS, FACTION = (25000, 50000), 200

# The pages masters.cs names, and those between them. For whom he has nothing: no pilot, his own too early, the other side, others too early, others whom he doesn't take.
REFUSED = {BURKE: ("c2eca562", "efd059ff", "d6d7f7f9", "7cd01fd0", "f2bb94ef"), DECLANN: ("da529897", "a4bdc579", "452c0be9", "cd392cb5", "cd392cb5")}
# The pages of a kind of pilots begin here
PAGES = (10, 40, 70)
NOT_ENOUGH = "You have done more than your duty, %NU. Come back when you have some more flights behind you: then nobody will doubt that you are a master."

# page: (words, [(answer, event, page after it)]). 'A' + n: of the kind of pilots n
BURKE_ALL = {
    2: ("5919485e", [("85b8ffbd", 0, 3)]), 3: ("1668a97b", [("47e9fbfd", 0, 4)]), 4: ("ff2c163e", [("1fd64638", 0, 5)]), 5: ("875c631e", [("46ecd1ec", ACCEPT, 6), ("4c9d51f4", 0, 7)]),
    6: ("5bdc459b", []), 7: ("4ebc69dd", []), 8: ("fd815e48", []), 9: ("7f725bea", [("ffeb2f4c", REPORT, 10)]), 10: ("c78b33ad", []),
    11: ("1c9d33ed", [("c68b1dd3", 0, 12)]), 12: ("837c0670", [("44bd3318", 0, 13)]), 13: ("74cca111", [("a6fb8def", 0, 14)]), 14: ("da1503ff", [("2cbd4ffa", ACCEPT, 15), ("4c9d51f4", 0, 7)]),
    15: ("17652085", []), 16: ("e3714e1d", [("1da9fe53", REPORT, 17)]), 17: ("d09ace00", [("c67e8169", 0, 18)]), 18: ("3ccc33fb", [])}
DECLANN_ALL = {
    3: ("a622496d", [("63f7aad9", 0, 4)]), 4: ("2f2ac428", [("4041b73c", 0, 5)]), 5: ("eded2a14", [("e4eceb3e", ACCEPT, 6), ("e6cf6a6f", 0, 7)]), 7: ("7d404504", []), 8: ("faa7bc59", []),
    9: ("38294227", [("b8ead210", REPORT, 10)]), 10: ("6e1047cb", [("6aa8adaf", 0, 18)]), 11: ("b170039f", [("cc0857f4", 0, 12)]), 12: ("16374fa8", [("9e28d2b0", 0, 13)]),
    13: ("50e3a94f", [("7cc631fe", 0, 14)]), 15: ("36c3870b", []), 16: ("38294227", [("f010d9ab", REPORT, 17)]), 17: ("825762e5", []), 18: ("14fd07f0", [])}
KINDS = {
    BURKE: [
        {0: ("677c6a2", [("eb02d65", 0, 1)]), 1: ("684ff0a", [("26bd9f23", 0, 2)]), 19: ("28d79ee3", [("377d1a96", LEARN, 20)]), 20: ("98d92abb", [])},
        {0: ("46b27b0c", [("9a0798b3", 0, 1)]), 1: ("133c89f7", [("26bd9f23", 0, 2), ("35c0388d", 0, 7)]), 5: ("875c631e", [("647683fc", ACCEPT, 6), ("24a07bd4", 0, 22), ("4c9d51f4", 0, 7)]),
         6: ("a2b72d37", []), 19: ("6c42736d", [("5869e64b", LEARN, 20)]), 20: ("bfaef3d8", []), 22: ("a7be18a9", [("647683fc", ACCEPT, 6), ("4c9d51f4", 0, 7)])},
        {0: ("d7e71a00", [("dc2fa6d8", 0, 1)]), 1: ("d8da45e7", [("26bd9f23", 0, 2)]), 19: ("6c42736d", [("5869e64b", LEARN, 20)]), 20: ("bfaef3d8", [])}],
    DECLANN: [
        {0: ("b00fab2", [("78d92576", 0, 1)]), 1: ("8c202f75", [("85b8ffbd", 0, 3)]), 6: ("36c3870b", []), 14: ("30f24d", [("cd48bb84", ACCEPT, 15), ("34ac7172", 0, 7)]),
         19: ("c6be1c53", [("a1669dff", LEARN, 20)]), 20: ("80cfab4c", [])},
        {0: ("19aeaf5e", [("7964ad2d", 0, 1)]), 1: ("63462bcc", [("78edd4f", 0, 2)]), 2: ("cf1c32cf", [("85b8ffbd", 0, 3)]), 6: ("eb171ae9", []), 14: ("bd095033", [("cd48bb84", ACCEPT, 15), ("34ac7172", 0, 7)]),
         19: ("110667a0", [("a1669dff", LEARN, 20)]), 20: ("73ed2b9a", [])},
        {0: ("10009b23", [("8409f60e", 0, 1)]), 1: ("794642f2", [("78edd4f", 0, 2)]), 2: ("cf1c32cf", [("85b8ffbd", 0, 3)]), 6: ("7eeb4f8c", []), 14: ("bd095033", [("cd48bb84", ACCEPT, 15), ("34ac7172", 0, 7)]),
         19: ("110667a0", [("a1669dff", LEARN, 20)]), 20: ("73ed2b9a", [])}],
}
ALL = {BURKE: BURKE_ALL, DECLANN: DECLANN_ALL}


def missions(folder):
    book = first.Missions(folder)
    for a in ADMIRALS:
        names = ["master_%s_%d" % (a["side"], i) for i in (1, 2)]
        places = [p for kit, p, _ in kessel.PATROLS if kit in a["prey"]]
        begins = [book.mission("space_light1", "destroy", names[0], "", "destroy/" + names[0], 30, 0, 60, a["prey"], places, (), ("", 0, "")),
                  book.mission("space_light1", "destroy", names[1], "", "destroy/" + names[1], 1, 0, 60, (a["corvette"],), [START, tuple((s + e) // 2 for s, e in zip(START, a["end"]))], (), ("", 0, ""))]
        for who, things in enumerate((a["own"], a["others"])):
            for i, (begin, thing) in enumerate(zip(begins, things)):
                book.assignment(a["npc"], 1 + 2 * who + i, "pilot/%s_%s" % (names[i], "privateer") if who else "pilot/" + names[i], begin, "asks", [
                    ("credits", "", 0, 0, CREDITS[i], 0, 0), ("faction", a["side"], 0, 0, FACTION, 0, 0), ("item", "", CLOTHES, thing, 1, 0, 0)], (0,))
    return book


def talks(folder):
    talk = later.LaterTalk(os.path.join(folder, "string/en/conversation"))
    for n, a in enumerate(ADMIRALS):
        talk.begin(FIRST_TALK + n, "Pilots' master: " + a["side"], a["file"])
        pages = {i + 1: (key, []) for i, key in enumerate(REFUSED[a["npc"]])}
        for base, own in zip(PAGES, KINDS[a["npc"]]):
            for page, (says, answers) in {**ALL[a["npc"]], **own}.items():
                pages[base + page] = (says, [("s_" + answer, event, base + then) for answer, event, then in answers])
            pages[base + 21] = (None, [])
        for page in range(1, max(pages) + 1):
            says, answers = pages.get(page, ("-", []))
            talk.page(page, "s_%s" % says if says and says != "-" else "", answers, custom=NOT_ENOUGH if says is None else "-" if says == "-" else "")
    return talk


def main(folder):
    book, talk = missions(folder), talks(folder)
    print("""-- The two admirals who make masters of pilots (docs/SPACE.md, "Masters"): two missions each in the Kessel system, and what they say. Written by
-- tools/reference/pilot_masters_sql.py: edit that, not this. The script is data/script/space/masters.cs.
--
-- Needs migrations 333 and 335. Safe to run twice.
USE swganh;
""")
    book.write(FIRST_QUEST, ("cargo", "seconds", "to_zone"), ("skills",))
    first.write_talk(talk, [FIRST_TALK, FIRST_TALK + 1], 1)
    print("\nREPLACE INTO conversations (id, description) VALUES\n  %s;" % ",\n  ".join(talk.names))
    trainers = {t["line"]: t["npc"] for t in later.TRAINERS if t["tier"] == 4}
    print("""
CREATE TABLE IF NOT EXISTS pilot_masters (
  npc BIGINT UNSIGNED NOT NULL,
  after BIGINT UNSIGNED NOT NULL COMMENT 'pilot_trainers.npc: whose pilots come to him',
  side VARCHAR(16) NOT NULL COMMENT 'his own',
  conversation INT UNSIGNED NOT NULL,
  pages TINYINT UNSIGNED NOT NULL COMMENT 'where the pages for them begin',
  first TINYINT UNSIGNED NOT NULL COMMENT 'pilot_missions.number: the first of the two that are theirs',
  PRIMARY KEY (npc, after)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;
REPLACE INTO pilot_masters (npc, after, side, conversation, pages, first) VALUES
  %s;""" % ",\n  ".join("(%d, %d, %s, %d, %d, %d)" % (a["npc"], trainers[line], text(a["side"]), FIRST_TALK + n, PAGES[kind], 3 if kind else 1)
                        for n, a in enumerate(ADMIRALS) for line, kind in a["after"].items()))
    print("""
UPDATE persistent_npcs SET family = 13 WHERE id IN (%d, %d);
INSERT INTO persistent_npc_attributes (npc_id, attribute_id, value, `order`)
  SELECT DISTINCT m.npc, a.id, m.conversation, 0 FROM pilot_masters m JOIN attributes a ON a.name = 'base_conversation'
  ON DUPLICATE KEY UPDATE value = VALUES(value);

INSERT INTO config_zone_scripts (planet_id, file, priority)
  SELECT p.planet_id, 'script/space/masters.cs', 0 FROM planet p
   WHERE p.name IN ('corellia', 'naboo')
     AND NOT EXISTS (SELECT 1 FROM config_zone_scripts c WHERE c.planet_id = p.planet_id AND c.file = 'script/space/masters.cs');""" % (BURKE, DECLANN))


if __name__ == "__main__":
    if len(sys.argv) != 2:
        sys.exit(__doc__)
    main(sys.argv[1])
