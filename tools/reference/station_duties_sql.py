#!/usr/bin/env python3
"""Write the duties that space stations give (docs/SPACE.md, "Duties").

    python3 -I tools/reference/station_duties_sql.py <extracted folder> > mmoserverdb/migrations/345_station_duties.sql

The same folder as for pilot_missions_sql.py. From the client: the duties with their texts, the system each of them is in, what the stations and the pilots say, and for whom a duty is
(its name). From the SWG wiki: that the Cloaks' are for CorSec's pilots, and what ships these fly; that Rebels and smugglers get those of Tatooine. Reconstructed, our own choice: how
far a pilot has to be, which line is said when, the places, whom one meets where the client doesn't say it, how strong they are and what they pay.
"""

import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [HERE, os.path.join(HERE, "..", "client")]
import pilot_duties_sql as duties  # noqa: E402
from pilot_duties_sql import A, ACE, BRING, DESTROY, LEVELS, TB, TF, TI, X, Z, AT_A_TIME, first, later, text  # noqa: E402
from space_talks_sql import FIRST_CONVERSATION, STATIONS, Talk  # noqa: E402

FIRST_QUEST = 12700     # quest_definitions.quest_id
SUN, SUNBOMBER = later.SUN, later.SUNBOMBER

# the third rank, between the others (duties.DESTROY, duties.BRING)
DESTROY[3], BRING[3], AT_A_TIME[3] = (200, 3), (3500, 3, 2, 4), 2

RAIDER, FAST, RAIDBOMBER = "rebel_raider", "rebel_raider_fast_attack", "rebel_raider_bomber"
CLOAK, AGITATOR, INFILTRATOR, ANNIHILATOR = "cloak_aggrevator", "cloak_agitator", "cloak_infiltrator", "cloak_annihilator"
LIGHTRAIDER, DANTOOINE = "dantooine_raider_light_s02", "dantooine_raider_med"
SPICE, SPY = "spice_pirate_fighter", "spice_pirate_spy"
STORM, STORMBOMBER, STORMADVANCED = "imp_ss_tie_fighter", "imp_ss_tie_bomber", "imp_ss_tie_advanced"
SCAVENGER, FANATIC, PRIEST = "deathstar_debris_scavenger", "deathstar_debris_fanatic", "deathstar_debris_priest"
later.BASES.update({
    CLOAK: ("xwing", "xwing", "pirate", 1.1, 9), AGITATOR: ("awing", "awing", "pirate", 1.0, 7), INFILTRATOR: (later.DAGGER, "hutt_medium_s02", "pirate", 1.0, 12), ANNIHILATOR: ("xwing", "xwing", "pirate", 1.2, 9),
    RAIDER: ("xwing", "xwing", "rebel", 1.1, 9), FAST: ("awing", "awing", "rebel", 1.0, 7), RAIDBOMBER: ("ywing", "ywing", "rebel", 1.2, 10), "rebel_raider_captain": ("bwing", "bwing", "rebel", 1.3, 10),
    LIGHTRAIDER: (later.SCYK, "hutt_light_s02", "pirate", 0.9, 8), SPICE: (later.DAGGER, "hutt_medium_s02", "pirate", 1.0, 12), SPY: (later.SCYK, "hutt_light_s02", "pirate", 0.9, 8),
    STORM: ("tiefighter", "tiefighter", "imperial", 0.9, 7), STORMBOMBER: ("tiebomber", "tiebomber", "imperial", 1.2, 8), STORMADVANCED: ("tieadvanced", "tieadvanced", "imperial", 1.3, 7),
    "dantooine_cargo_freighter_medium": ("freightermedium", "freightermedium", "neutral", 0.8, 28, "unarmed"),
})
later.MET.update({
    "imp_freighterheavy_tier3": ("freighterheavy", "freighterheavy", "imperial", 34), "freighterlight_tier3": ("freighterlight", "freighterlight", "neutral", 22),
    "rsf_royal_kylantha_freighter_tier3": ("freighterheavy", "freighterheavy", "rsf", 34), "stn_dantooine_freightermedium_tier3": ("freightermedium", "freightermedium", "neutral", 28),
    "nym_stn_gunship_tier1": ("rebel_gunboat", "rebel_gunboat", "nym", 18), "yavin_mining_freighter_medium_tier3": ("freightermedium", "freightermedium", "neutral", 28),
})
later.CALLED["l_rebel_raider_captain_tier4"] = "rebel_raider_captain_tier3"

# Whom it is for: a side of pilots, or the squadron of a freelance pilot; nobody named: every pilot.
# kind, the client's name, system, rank, pilots; destroy: who comes, and the commander, one rank better; escort: whom one helps, who attacks; recovery: whom one captures, who attacks.
CORELLIA = [("destroy", "corellia_station_duty1", "corellia", 2, "corsec", [CLOAK, AGITATOR], ANNIHILATOR),
            ("destroy", "corellia_station_duty4", "dathomir", 3, "corsec", [CLOAK, AGITATOR, INFILTRATOR], ANNIHILATOR)]
DANTOOINE_ = [("destroy", "stn_dantooine_owner_all_raiderdestroy_tier2_1", "dantooine", 2, "", [LIGHTRAIDER, DANTOOINE], DANTOOINE),
              ("escort", "stn_dantooine_owner_all_escortduty_tier2_1", "dantooine", 2, "", "stn_dantooine_freightermedium_tier3", [LIGHTRAIDER, DANTOOINE]),
              ("recovery", "stn_dantooine_owner_smuggler_recoveryduty_tier2_1", "corellia", 2, "smuggler", "dantooine_cargo_freighter_medium_tier3", ["corsec_fighter"])]
DATHOMIR = [("destroy", "dathomir_station_imp_destroy_duty_tier3", "dathomir", 3, "imperial", [RAIDER, FAST, RAIDBOMBER], "rebel_raider_captain"),
            ("escort", "dathomir_station_imp_escort_duty_tier3", "dathomir", 3, "imperial", "imp_freighterheavy_tier3", [RAIDER, FAST]),
            ("destroy", "dathomir_station_priv_destroy_duty_tier3", "dathomir", 3, "neutral", [SUN, SUNBOMBER], ACE),
            ("escort", "dathomir_station_priv_escort_duty_tier3", "dathomir", 3, "neutral", "freighterlight_tier3", [SUN, SUNBOMBER])]
ENDOR = [("destroy", "stn_endor_irs_imp_tier4_1", "endor", 4, "imperial", [SPICE, SPY], SPICE), ("escort", "stn_endor_irs_imp_tier4_1", "endor", 4, "imperial", "imp_transport_tier4", [X, A])]
LOK = [("destroy", "stn_lok_nym_reb_tier2_1", "lok", 2, "rebel", [STORM, STORMBOMBER], STORMADVANCED), ("escort", "stn_lok_nym_reb_tier2_1", "lok", 2, "rebel", "nym_stn_gunship_tier1", [STORM, STORMBOMBER])]
NABOO = [("destroy", "naboo_station_imperial_destroy_duty_tier2_1", "lok", 2, "imperial", [X, "nym_fighter", Z], X)]
RORI = [("escort", "rori_station_imp_escort_duty_tier3", "naboo", 3, "imperial", "imp_freightermedium_tier3", [X, A]), ("destroy", "rori_station_imp_destroy_duty_tier3", "naboo", 3, "imperial", [X, Z, A], X),
        ("destroy", "rori_station_rsf_destroy_duty_tier3", "naboo", 3, "rsf", ["borvo_fighter", "borvo_bomber"], "borvo_bomber"),
        ("escort", "rori_station_rsf_escort_duty_tier3", "naboo", 3, "rsf", "rsf_royal_kylantha_freighter_tier3", [SUN, SUNBOMBER]),
        ("destroy", "rori_station_reb_destroy_duty_tier3", "naboo", 3, "rebel", [TF, TI, TB], "tieadvanced_inquisitor"),
        ("escort", "rori_station_reb_escort_duty_tier3", "naboo", 3, "rebel", "freightermedium_tier3", [TF, TI])]
TATOOINE = [("recovery", "tatooine_station_hutt_recovery_duty_tier1_1", "tatooine", 1, "rebel smuggler", "duty_valarian_freighter_tier1", ["duty_valarian_fighter_tier1"])]
YAVIN = [("destroy", "stn_yavin4_company_all_debrisdestroy_tier2_1", "yavin4", 2, "", [SCAVENGER, FANATIC], PRIEST),
         ("escort", "stn_yavin4_company_all_freighterescort_tier2_1", "yavin4", 2, "", "yavin_mining_freighter_medium_tier3", [SCAVENGER, FANATIC])]
# the kits of 338
THERE_ALREADY = ("duty_valarian_freighter_tier1", "duty_valarian_fighter_tier1")

# What is said. 'asks': the pilot's question, the duties (their numbers) it is about, and the pages that follow, the first one first: what the station says, and the answers: a line and the
# number of the duty he takes with it, or the page he goes on to ("a", "b", ...). 'said': pages by name.
TALKS = {
    1: dict(duties=CORELLIA, busy="=Finish your current mission first, pilot.", asks=[
        ("8bd9c726", [1], ("942f251f", [("a5591c27", 1, "a"), ("ade7f893", 0, "c")])), ("b84b366c", [2], ("835e1db9", [("a5591c27", 2, "b"), ("ade7f893", 0, "c")]))],
            said=dict(a="6926e8ad", b="ae89219d", c="b284b08f")),
    3: dict(duties=DANTOOINE_, busy="87f1159b", asks=[
        ("a560e84c", [1, 2], ("874539f7", [("f801849e", 1, "a"), ("a3c632c9", 2, "b"), ("ca932c28", 0, "c")])),
        ("5f4f6d25", [3], ("b6617db1", [("d1d752d1", 0, "d"), ("783aa9d8", 0, "f")]))],
            said=dict(a="49140378", b="925010fb", c="d4c99a54", d=("6ee8b2ec", [("c385e8d2", 3, "e"), ("c0ce6b3a", 0, "g")]), e="407899ba", f="72db56e1", g="964449aa")),
    4: dict(duties=DATHOMIR, busy="616", asks=[
        ("899", [1, 2], ("919", [("921", 1, "a"), ("923", 2, "b"), ("925", 0, "e")])), ("929", [3, 4], ("957", [("959", 3, "c"), ("961", 4, "d"), ("963", 0, "e")]))],
            said=dict(a="905", b="909", c="935", d="939", e="951")),
    5: dict(duties=ENDOR, busy="=Oh, you are busy, %NU. Finish your mission first!", asks=[("cfc852d9", [1, 2], ("78f29efc", [("d9c39726", 2, "b"), ("fb6681b8", 1, "a"), ("a115d9be", 0, "c")]))],
            said=dict(a="1110e057", b="1572cf8", c="478bdae6")),
    6: dict(duties=LOK, busy="=Finish what you are doing first, %NU.", asks=[("1b3d0b9e", [1, 2], ("63942640", [("ad7b177d", 1, "a"), ("e5ce7fcb", 2, "b"), ("cac4df9f", 0, "c")]))],
            said=dict(a="720fe84e", b="daa54d2", c="bc1b6f03")),
    7: dict(duties=NABOO, busy="=You have a mission already, pilot. Finish that first.", asks=[("98f3774d", [1], ("2ebb5be7", [("d392ae0b", 0, "a"), ("bece5a73", 0, "d")]))],
            said=dict(a=("c295eda3", [("f190c97c", 1, "c"), ("81db3c91", 0, "b"), ("f98be94d", 0, "d")]), b=("7e7609c1", [("f190c97c", 1, "c"), ("f98be94d", 0, "d")]), c="45426495", d="2c7bc9c5")),
    8: dict(duties=RORI, busy="265", asks=[
        ("441", [1, 2], ("443", [("445", 1, "a"), ("449", 2, "b"), ("453", 0, "g")])), ("457", [3, 4], ("459", [("461", 3, "c"), ("465", 4, "d"), ("469", 0, "g")])),
        ("473", [5, 6], ("475", [("477", 5, "e"), ("481", 6, "f"), ("485", 0, "g")]))], said=dict(a="447", b="451", c="463", d="467", e="479", f="483", g="455")),
    9: dict(duties=TATOOINE, busy="=You have a job already. Finish that one first.", asks=[("4360fc64", [1], ("28b0a7fa", [("f2b8a1d8", 0, "a"), ("382cb25f", 0, "c")]))],
            said=dict(a=("630ab375", [("2e631d52", 1, "b"), ("d6695e83", 0, "d")]), b="d7e462ff", c="5739799e", d="39076454")),
    10: dict(duties=YAVIN, busy="a5e6e823", asks=[("550d80c", [1, 2], ("9512e7b6", [("aa668ed0", 1, "a"), ("85e232ff", 2, "b"), ("a3447b3e", 0, "c")]))], said=dict(a="41cc7b3e", b="e6bdd32b", c="6a96c9e9")),
}
# events and pages that data/script/space/stations.cs names
ASK, MOST_ASKS, TAKE, MOST = 210, 3, 214, 6
BUSY = 30
LAND, REPAIR = 140, 141


def key(line):
    return line if line[0] == "=" else "s_" + line


def main(folder):
    fleet, book, talks, given = later.Fleet(), first.Missions(folder), [], []
    first.WORDS += duties.DUTY_WORDS

    def foe(name, tier):
        return name if name in THERE_ALREADY else fleet.foe("%s_tier%d" % (name, tier) if name[-6:-1] != "_tier" else name)

    count = 0
    for number, t in sorted(TALKS.items()):
        for n, (kind, name, space, tier, pilots, *what) in enumerate(t["duties"], 1):
            at = first.Places(folder, space)
            side = 1 if count % 2 else -1
            count += 1
            points = [at(a, b * side, c + 250 * (n % 3 - 1)) for a, b, c in ((1700, -2300, 300), (3200, -3000, 0), (4500, -1500, 200), (4400, 600, -100), (3700, 2500, 100), (2200, 3300, -200), (900, 2300, 200), (800, -1100, 0))]
            pay, waves, begins, most = DESTROY[tier] + (0, LEVELS) if kind == "destroy" else BRING[tier]
            comes = what[0] if kind == "destroy" else what[1]
            there = [(1, "attacker", foe(c, tier), 1 if kind == "destroy" else begins) for c in comes]
            if kind == "destroy":
                there.append((1, "target", foe(what[1], tier + 1), 1))
            else:
                there.append((0, "target", foe(what[0], tier), 1) if kind == "recovery" else (0, "ward", fleet.friend(what[0]), 1))
            path = "%s_duty/%s" % (kind, name)
            quest = book.mission(first.ZONES[space][1], kind + "_duty", name, "", path, most, AT_A_TIME[tier], 45, (), points, there, ("", 25 if kind == "recovery" else 0, "", pay, waves))
            ask = next(i for i, a in enumerate(t["asks"]) if n in a[1])
            given.append("(%d, %d, %s, %d, %s, %d)" % (number, n, text(quest), ask + 1, text(pilots), tier))

        s = STATIONS[number]
        talk = Talk(os.path.join(folder, "string/en/conversation"))
        talk.begin(FIRST_CONVERSATION + number, "", s["file"])
        names = sorted(t["said"])
        offers = {i: BUSY + 1 + i for i in range(len(t["asks"]))}
        pages = {name: BUSY + 1 + len(offers) + i for i, name in enumerate(names)}

        def answers(those):
            return [(key(line), TAKE + duty - 1 if duty else 0, pages[then]) for line, duty, then in those]

        talk.page(1, s["greet"], [(s["land"], LAND, 3), (s["repair"], REPAIR, 4)] + [(key(a[0]), ASK + i, offers[i]) for i, a in enumerate(t["asks"])] + [(s["bye"], 0, 14)])
        # the server counts the pages: none may be left out
        for page in range(18 + len(s["ports"]), BUSY):
            talk.page(page, "", custom="-")

        def say(page, what):
            line, those = what if isinstance(what, tuple) else (what, [])
            if line[0] == "=":
                talk.page(page, "", custom=line[1:])
            else:
                talk.page(page, "s_" + line, answers(those))

        say(BUSY, t["busy"])
        for i, a in enumerate(t["asks"]):
            say(offers[i], a[2])
        for name in names:
            say(pages[name], t["said"][name])
        talks.append(talk)

    print("""-- The duties that space stations give (docs/SPACE.md, "Duties"). Written by tools/reference/station_duties_sql.py: edit that, not this. The duties, their texts and their systems are the
-- client's, and what is said; places, strengths, pay, and how far a pilot has to be are reconstructed.
--
-- Needs migrations 282 and 338. Safe to run twice; after 282 is run again this one has to be too.
USE swganh;

-- the names of some of these are longer than any before
ALTER TABLE quest_definitions MODIFY COLUMN name VARCHAR(96) NOT NULL COMMENT 'by which scripts know it',
  MODIFY COLUMN journal_list VARCHAR(96) DEFAULT NULL COMMENT 'its name in the client''s datatables/questlist, if it is there: quest/lf_safety1. Step 1 is the first of its tasks';
ALTER TABLE space_missions MODIFY COLUMN mission VARCHAR(96) NOT NULL COMMENT 'quest_definitions.name, and the quest of the client''s journal',
  MODIFY COLUMN next VARCHAR(96) NOT NULL DEFAULT '' COMMENT 'begins when this one is done', MODIFY COLUMN again VARCHAR(96) NOT NULL DEFAULT '' COMMENT 'begins when this one has failed';
ALTER TABLE space_mission_points MODIFY COLUMN mission VARCHAR(96) NOT NULL;
ALTER TABLE space_mission_ships MODIFY COLUMN mission VARCHAR(96) NOT NULL;
""")
    first.write_ships(folder, fleet.ships)
    print("")
    book.write(FIRST_QUEST, ("cargo", "seconds", "to_zone", "pay", "waves"))
    print("""CREATE TABLE IF NOT EXISTS station_duties (
  station INT UNSIGNED NOT NULL COMMENT 'its conversation, from %d on',
  number TINYINT UNSIGNED NOT NULL,
  mission VARCHAR(96) NOT NULL COMMENT 'space_missions.mission',
  ask TINYINT UNSIGNED NOT NULL COMMENT 'which of the pilots'' questions it is about',
  pilots VARCHAR(32) NOT NULL DEFAULT '' COMMENT 'a side, or a squadron of freelance pilots: smuggler, rsf, corsec; nothing: everybody',
  tier TINYINT UNSIGNED NOT NULL COMMENT 'so far a pilot has to be: 2 with all first skills, and so on',
  PRIMARY KEY (station, number)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;
DELETE FROM station_duties;
INSERT INTO station_duties (station, number, mission, ask, pilots, tier) VALUES
  %s;
""" % (FIRST_CONVERSATION + 1, ",\n  ".join(given)))
    events = [(ASK + i, "space station: asks for work, %d" % (i + 1)) for i in range(MOST_ASKS)] + [(TAKE + i, "space station: takes duty %d" % (i + 1)) for i in range(MOST)]
    print("INSERT IGNORE INTO conversation_event_types (id, description) VALUES\n%s;" % ",\n".join("  (%d, '%s')" % e for e in events))
    for table, columns, rows in (("conversation_pages", "conversation_id, page, customText, stfFile, stfVariable, option_batch, animation", "pages"),
                                 ("conversation_options", "id, customText, stf_file, stf_variable, event, pageLink", "options"), ("conversation_option_batches", "id, option_id", "batches")):
        print("\nREPLACE INTO %s (%s) VALUES\n  %s;" % (table, columns, ",\n  ".join(r for t in talks for r in getattr(t, rows))))


if __name__ == "__main__":
    if len(sys.argv) != 2:
        sys.exit(__doc__)
    main(sys.argv[1])
