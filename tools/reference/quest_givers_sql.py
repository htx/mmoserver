#!/usr/bin/env python3
"""Writes the migrations of the people in towns and outposts who hand out jobs (docs/GIVERS.md) from quest_givers.csv and
quest_giver_jobs.csv:

    python3 tools/reference/quest_givers_sql.py general  > mmoserverdb/migrations/256_quest_givers.sql
    python3 tools/reference/quest_givers_sql.py tatooine > mmoserverdb/migrations/257_quest_givers_tatooine.sql
    ... and so on for the planets, in the order of PLANETS

What people say is the client's (keys only), and so are the things' names and the models. quest_givers.csv says for each giver, and
quest_giver_jobs.csv for each job, where the rest is from and how sure it is.
"""

import csv
import math
import os
import sys

from faction_parks_sql import ATTRIBUTES, BASE_STATS, WRITTEN, attributes, defaults, insert, q

HERE = os.path.dirname(os.path.abspath(__file__))
SCRIPTED = 13
TAKE, GIVE_UP, LEAVE_OTHER, KEEP_FILE, RESET = 47, 48, 50, 51, 49             # conversation_event_types
QUEST_THING, FIRST_KIND = 7001, 19501
DIALOG = "static_npc/default_dialog"
MESSAGES = "theme_park/messages"

# Planet: number, and where its own numbers begin: givers and their conversations, jobs, answers, people, those who stand there.
PLANETS = {name: dict(number=number, giver=1000 + 100 * i, quest=10001 + 200 * i, option=100001 + 10000 * i, person=20001 + 300 * i, npc=47513100001 + 2000 * i)
           for i, (name, number) in enumerate((("tatooine", 8), ("naboo", 5), ("corellia", 0), ("talus", 7), ("rori", 6), ("dantooine", 1), ("dathomir", 2), ("endor", 3), ("yavin4", 9)))}
NAMES = {"yavin4": "Yavin IV"}


def read(name):
    with open(os.path.join(HERE, name), encoding="utf-8", newline="") as file:
        return list(csv.DictReader(file))


GIVERS = read("quest_givers.csv")
JOBS = read("quest_giver_jobs.csv")
BUILT = [g for g in GIVERS if g["status"] == "here"]

# =========================
# how strong somebody is
# =========================

# Level: health, action and mind each, damage, experience. As the server's own people of 2004's reports are (migrations 246, 252 and 253), and its creatures.
STRENGTH = {1: (90, 110, 27, 35, 3), 4: (110, 140, 40, 45, 62), 7: (270, 330, 55, 65, 147), 9: (680, 830, 80, 90, 292), 11: (990, 1200, 120, 130, 430), 13: (1500, 1900, 130, 140, 610), 14: (2000, 2400, 150, 160, 714),
            16: (2900, 3500, 160, 170, 1102), 18: (3600, 4400, 170, 180, 1426), 20: (4500, 5500, 190, 200, 1803), 22: (5400, 6600, 210, 220, 2219), 25: (7200, 8800, 240, 250, 2637), 30: (8400, 10200, 280, 290, 3188),
            35: (8800, 10800, 320, 340, 3642), 40: (9100, 11100, 330, 365, 4097), 50: (9600, 11800, 420, 550, 5007), 75: (11000, 13500, 540, 700, 7207), 100: (14000, 18000, 650, 900, 9429), 160: (21000, 26000, 950, 1500, 15000), 300: (30000, 36000, 1500, 2300, 28000)}


def strength(level):
    below, above = max(x for x in STRENGTH if x <= level), min(x for x in STRENGTH if x >= level)
    part = (level - below) / (above - below) if above > below else 0
    return [round(a + (b - a) * part) for a, b in zip(STRENGTH[below], STRENGTH[above])]


# Those who come along with others: a number of the server's own creatures, or (kind to go by, model, name of creature_names, level, social group).
KINDS = {}


def kinds():
    for row in read("quest_giver_kinds.csv"):
        KINDS[row["kind"]] = int(row["base"]) if not row["level"] else (int(row["base"]), row["model"], row["name"], int(row["level"]), row["group"])


kinds()
OWN_KINDS = [k for k, v in KINDS.items() if not isinstance(v, int)]


def kind(name):
    return 0 if not name else KINDS[name] if isinstance(KINDS[name], int) else FIRST_KIND + OWN_KINDS.index(name)


# =========================
# things
# =========================

# Those of the jobs are the client's own, a template each; what givers pay with is mostly there already.
THINGS = {row["thing"]: row for row in read("quest_giver_things.csv")}


def thing(name):
    return (int(THINGS[name]["family"]), int(THINGS[name]["type"])) if name else (0, 0)


TYPE_COLUMNS = ("object_string", "stf_name", "stf_file", "stf_detail_name", "stf_detail_file", "bazaar_category", "equipSlots", "equipRestrictions", "complete", "b_isSitable", "container")


def things():
    new = [row for row in THINGS.values() if row["template"]]
    print("-- the things of the jobs, and those that givers pay with and that weren't there yet")
    insert("item_types", "id, object_string, stf_name, stf_file, stf_detail_name, stf_detail_file, bazaar_category, equipSlots, equipRestrictions, complete, b_isSitable, container",
           [(row["type"], q(row["template"]), q(row["name"]), q(row["file"]), q(row["detail"] or row["name"]), q(row["detail_file"]), 8192, "'0'", 0, "'No'", 0, 0) for row in new])
    values = [(row["family"], row["type"], a, v) for row in new for a, v in (("volume", 1), ("original_name", f"@{row['file']}:{row['name']}"))]
    defaults(values, " WHERE NOT EXISTS (SELECT 1 FROM item_family_attribute_defaults d WHERE d.family_id = v.family AND d.item_type_id = v.type AND d.attribute_id = a.id)")
    ATTRIBUTES.append(("item_family_attribute_defaults", "item_type_id", [(int(t), a, v) for _, t, a, v in values]))
    print("-- armor as a reward: like what tailors and armorsmiths make, with values of its own (reconstructed)")
    for row in (r for r in THINGS.values() if r["copy_of"]):
        own = dict(v.split("=") for v in row["values"].split("|"))
        print(f"INSERT IGNORE INTO item_types SELECT {row['type']}, {', '.join(TYPE_COLUMNS)} FROM item_types WHERE id = {row['copy_of']};\n"
              "INSERT INTO item_family_attribute_defaults (family_id, item_type_id, attribute_id, attribute_value, attribute_value_max, attribute_order, attribute_type)\n"
              f"  SELECT d.family_id, {row['type']}, d.attribute_id, CASE a.name " + " ".join(f"WHEN {q(k)} THEN {q(v)}" for k, v in own.items()) + " ELSE d.attribute_value END, d.attribute_value_max, d.attribute_order, d.attribute_type\n"
              f"    FROM item_family_attribute_defaults d INNER JOIN attributes a ON (a.id = d.attribute_id)\n   WHERE d.item_type_id = {row['copy_of']} AND d.family_id = {row['family']} AND a.name NOT IN ('crafter', 'serial_number', 'sockets')\n"
              f"     AND NOT EXISTS (SELECT 1 FROM item_family_attribute_defaults e WHERE e.item_type_id = {row['type']} AND e.attribute_id = d.attribute_id);\n")
        ATTRIBUTES.append(("item_family_attribute_defaults", "item_type_id", [(int(row["type"]), a, v) for a, v in own.items()]))


# =========================
# people
# =========================

def people(rows):
    """Rows of (number, kind to go by, model, name, level, health or None, group or None); what they aren't said to be otherwise is that of their kind."""
    print("DROP TEMPORARY TABLE IF EXISTS giver_people;\nCREATE TEMPORARY TABLE giver_people (id BIGINT PRIMARY KEY, base BIGINT, model VARCHAR(128), name VARCHAR(64), level INT, ham_min INT, ham_max INT,"
          " damage_min INT, damage_max INT, xp INT, grp VARCHAR(64)) DEFAULT CHARSET=utf8;")
    written = []
    for number, base, model, name, level, health, group in rows:
        low, high, least, most, xp = strength(max(level, 1))
        if health:
            low, high = health, health
        written.append((number, base, q(mobile(model)) if model else "NULL", q(name) if name else "NULL", level, low, high, least, most, xp, q(group) if group else "NULL"))
    print("INSERT INTO giver_people VALUES\n" + ",\n".join("  (" + ", ".join(map(str, row)) + ")" for row in written) + ";\n")
    print("""INSERT IGNORE INTO non_persistent_npcs (id, family, species_id, loot_group_id, type, stf_variable_id, stf_file_id, level, faction, posture, moodID, state, scale)
  SELECT p.id, n.family, n.species_id, n.loot_group_id, IFNULL(p.model, n.type), IFNULL(p.name, n.stf_variable_id), n.stf_file_id, p.level, n.faction, n.posture, n.moodID, n.state, n.scale
    FROM giver_people p INNER JOIN non_persistent_npcs n ON (n.id = p.base);
INSERT INTO non_persistent_npc_attributes (npc_id, attribute_id, value, `order`)
  SELECT p.id, a.attribute_id, CASE t.name WHEN 'creature_ham_min' THEN p.ham_min WHEN 'creature_ham_max' THEN p.ham_max WHEN 'creature_damage_min' THEN p.damage_min WHEN 'creature_damage_max' THEN p.damage_max
         WHEN 'creature_xp' THEN p.xp WHEN 'creature_faction_points' THEN GREATEST(1, FLOOR(p.ham_max / 100)) WHEN 'creature_social_group' THEN IFNULL(p.grp, a.value)
         WHEN 'creature_is_aggressive' THEN 0 WHEN 'creature_is_roaming' THEN 0 WHEN 'stalking' THEN 0
         ELSE IF(t.name IN (""" + ", ".join(map(q, BASE_STATS)) + """), FLOOR((p.ham_min + p.ham_max) / 2), a.value) END, a.`order`
    FROM giver_people p INNER JOIN non_persistent_npc_attributes a ON (a.npc_id = p.base) INNER JOIN attributes t ON (t.id = a.attribute_id)
   WHERE NOT EXISTS (SELECT 1 FROM non_persistent_npc_attributes b WHERE b.npc_id = p.id);
DROP TEMPORARY TABLE giver_people;
""")
    ATTRIBUTES.append(("non_persistent_npc_attributes", "npc_id", [(row[0], "creature_ham_max", row[6]) for row in written]))


CIVILIAN, CALM = 12109, 3000                # whoever is brought or spoken to: health for a stray shot


def person(job):
    if job["kind"] in ("escort", "deliver"):
        return CIVILIAN, job["model"], None, 1, CALM, None
    return int(job["base"]), job["model"], job["name"], int(job["level"]), int(job["health"] or 0), job["group"]


# =========================
# what they say
# =========================

class Talk:
    """A giver's pages: seven for each job, seven besides, then what is said on going back to work, on giving up, without the thing and to more questions (jobs.cs, Giver.Page)."""

    def __init__(self, first_option):
        self.first, self.options, self.batches, self.pages = first_option, [], [], []

    def answers(self, *given):
        """(text file, key, event, page): the answers of a page."""
        batch = self.first + len(self.options)
        for file, key, event, page in given:
            self.batches.append((batch, self.first + len(self.options)))
            self.options.append((self.first + len(self.options), "NULL", q(file), q(key), event, page))
        return batch

    def page(self, conversation, number, file, key, answer=0):
        self.pages.append((conversation, number, "''", q(file), q(key), answer, 0))

    def giver(self, giver, jobs, conversation):
        """Returns the page for each job's missing thing."""
        c, f, last, not_it, extra = conversation, giver["file"], len(jobs) * 7, {}, []
        back, reset = last + 7, last + 7 + len(jobs)
        end = reset + len(jobs)
        unwelcome = (f, "notyet") if "y" in giver["texts"] else (MESSAGES, "no_faction")

        def own(job, flag, common, key):
            """A key of the job's own, or the one for all."""
            return key if common in job["texts"] else f"{key}_{job['number']}" if flag not in job["texts"] else f"{key}_1"

        for n, job in enumerate(jobs, 1):
            p, i, texts = (n - 1) * 7, job["number"], job["texts"]
            yes, no = (f, f"player_1_{i}", TAKE, p + 2), (f, f"player_2_{i}", 0, p + 3)
            sorry = ((f, own(job, "v", "V", "player_sorry"), 0, back + n), (f, own(job, "u", "U", "player_reset"), GIVE_UP, reset + n))
            offer = (f, f"npc_1_{i}", self.answers(yes, no, *([(f, f"player_3_{i}", 0, p + 4)] if "3" in texts else [])))
            self.page(c, p + 1, *offer)
            self.page(c, p + 2, f, f"npc_2_{i}")
            self.page(c, p + 3, f, f"npc_3_{i}")
            questions = [k for k in ("5", "6") if k in texts and "3" in texts]
            for k in questions:
                end += 1
                extra.append((end, i, k, yes, no))
            more = [(f, f"player_{int(k) - 1}_{i}", 0, e) for e, j, k, *_ in extra if j == i]
            self.page(c, p + 4, *((f, f"npc_4_{i}", self.answers(yes, no, *more[:1])) if "3" in texts else offer))
            self.page(c, p + 5, f, f"npc_work_{i}", self.answers(*sorry))
            self.page(c, p + 6, *((f, f"npc_failure_{i}") if "f" in texts else (f, "npc_failure") if "F" in texts else offer))
            self.page(c, p + 7, f, f"npc_reward_{i}")
            if len(more) == 2:
                extra[-2] += (more[1],)
        self.page(c, last + 1, *unwelcome)
        self.page(c, last + 2, f, "next")
        self.page(c, last + 3, *unwelcome)
        self.page(c, last + 4, DIALOG, "quit_quest", self.answers((DIALOG, "player_quit", LEAVE_OTHER, last + 5), (DIALOG, "player_continue", 0, last + 6)))
        self.page(c, last + 5, DIALOG, "npc_quit")
        self.page(c, last + 6, DIALOG, "npc_continue")
        self.page(c, last + 7, *unwelcome)
        for n, job in enumerate(jobs, 1):
            self.page(c, back + n, f, f"npc_backtowork_{job['number']}")
        for n, job in enumerate(jobs, 1):
            self.page(c, reset + n, f, own(job, "x", "X", "npc_reset"))
        for number, i, k, *answers in extra:
            self.page(c, number, f, f"npc_{k}_{i}", self.answers(*answers))
        for n, job in enumerate(jobs, 1):
            if job["way"] == "brings":
                end += 1
                i = job["number"]
                self.page(c, end, f, f"notit_{i}" if "n" in job["texts"] else f"npc_work_{i}",
                          self.answers((f, own(job, "v", "V", "player_sorry"), 0, back + n), (f, own(job, "u", "U", "player_reset"), GIVE_UP, reset + n)))
                not_it[i] = end
        return not_it


# The record keepers of Tatooine and Dantooine (Publish 6): conversation, file, quest that remembers the choice, and who he is: both stand there already.
def mobile(model):
    """The client's template of somebody: "dressed_x", or "tatooine_npc/shared_x"."""
    return f"object/mobile/{model}.iff" if "/" in model else f"object/mobile/shared_{model}.iff"


KEEPERS = {
    "tatooine": dict(conversation=1990, option=190001, quest=11901, npc=47513076391),
    "dantooine": dict(conversation=1991, option=190101, quest=11902, npc=47513079155),
}
OVER = 9


def keeper(planet, talk):
    k = KEEPERS[planet]
    c, f = k["conversation"], f"conversation/static_quests_record_keeper_{planet}"

    def page(number, key, *answers):
        talk.page(c, number, f, "s_" + key, talk.answers(*((f, "s_" + a, e, p) for a, e, p in answers)) if answers else 0)

    page(1, "9413f709")                                                                                     # nothing was done here
    page(2, "5c12e6ea", ("9ef848f9", 0, 3), ("f51b07ff", 0, 3), ("2e18346d", 0, 10))                        # Greetings
    page(3, "eef03120", ("edb238bc", 0, 4), ("710595f4", 0, 11))                                           # a virus
    page(4, "884006f7", ("cc924cf1", 0, 5), ("287908df", 0, 6), ("a76f22bf", 0, 7), ("14693cf1", 0, 8), ("bfd7fb6d", 0, 12))
    page(5, "ab18ccf6", ("d0902f5e", RESET, 13), ("1288f6ef", 0, 12))                                       # sure?
    page(6, "3b67eeac", ("5db2d1c9", KEEP_FILE, 14), ("1288f6ef", 0, 12))
    page(7, "e8ad81f2", ("ff20b1f1", 0, 5), ("e3c4a3d5", 0, 6))
    page(8, "83c0df9e", ("ff20b1f1", 0, 5), ("e3c4a3d5", 0, 6))
    page(OVER, "32bfa453")
    page(10, "4b10b47")
    page(11, "71a41175")
    page(12, "6de63882")
    page(13, "ae08bd89")
    page(14, "b8ea8b67")


# =========================
# writing it
# =========================

def stand(number, name, model, cell, spot, facing, planet, side=1):
    first, _, last = name.partition(" ")
    return (number, cell, SCRIPTED, q(mobile(model)), q(first), q(last) if last else "NULL", 0, 0, 0, 1, side, 0, round(math.sin(facing / 2), 4), 0, round(math.cos(facing / 2), 4),
            *spot, planet, "'commoner'", "'mob/creature_names'", 1)


SIDES = {"rebel": 2, "imperial": 3}
HEAD = """-- Those on %s who hand out jobs (docs/GIVERS.md), written by tools/reference/quest_givers_sql.py from quest_givers.csv and
-- quest_giver_jobs.csv: edit those, not this. Who they are, where they stand, what they say (keys of the client's texts), what
-- they want done and what they pay.
--
-- Needs migration 256. Safe to run twice; without it nobody there has work.
USE swganh;
"""


def write(planet):
    at, givers = PLANETS[planet], [g for g in BUILT if g["planet"] == planet]
    print(HEAD % NAMES.get(planet, planet.capitalize()))
    talk, folk, new, there, talks, conversations = Talk(at["option"]), [], [], [], [], []
    series, giver_rows, jobs, definitions, rewards = [], [], [], [], []
    record = KEEPERS.get(planet)
    for i, g in enumerate(givers):
        number = conversation = at["giver"] + i
        mine = [j for j in JOBS if j["giver"] == g["key"] and j["planet"] == planet]
        assert mine, g["key"]
        file = g["file"]
        conversations.append((conversation, q(f"jobs: {g['name']}")))
        not_it = talk.giver(g, mine, conversation)
        npc = int(g["npc"]) if g["npc"] else at["npc"] + 2 * len(new)
        spot = tuple(float(g[k]) for k in "xyz")
        if g["npc"]:
            there.append(npc)
        else:
            new.append(stand(npc, g["name"], g["model"], int(g["cell"] or 0), spot, math.radians(float(g["facing"])), at["number"], SIDES.get(g["side"], 1)))
        talks.append((npc, conversation))
        back = f"@{file}:return_waypoint_name_%s"
        series.append((q(g["key"]), at["number"], q(g["side"]), int(g["standing"] or 0), int(g["building"] or 0) or npc, float(g["world_x"]), float(g["world_y"]), float(g["world_z"]), q(g["name"][:64]),
                       record["conversation"] if record else 0, "'static_completion_message'", int(g["members"] or 0), 0, 0, 1, q(g["needs"]), int(g["nearest"]), int(g["furthest"]),
                       q(f"record_keeper_{planet}" if record else ""), OVER if record else 0))
        giver_rows.append((number, q(g["key"]), 1, conversation, q(file)))
        for j in mine:
            quest, target, n, texts = at["quest"] + len(jobs), at["person"] + len(folk), int(j["number"]), j["texts"]
            calm = j["kind"] in ("escort", "deliver")
            stranger = "" if not calm else f"dontknowyou_{n}" if "k" in texts else "dontknowyou" if "K" in texts else ""
            at_target = "" if j["way"] != "carries" else f"gotowork_{n}" if "g" in texts else f"notit_{n}" if "n" in texts else stranger
            helpers, other = j["helpers"].split(), j["others"].split()
            if j["kind"] == "destroy":
                target = kind(helpers[1])                                               # a building: only its guards are there
            else:
                folk.append((target, *person(j)))
            definitions.append((quest, q(f"{g['key']}_{n}")))
            jobs.append((quest, number, len([x for x in jobs if x[1] == number]) + 1, q(j["kind"]), target, q(j["target"]), kind(helpers[1] if helpers else ""), int(helpers[0]) if helpers else 0,
                         int(j["all_die"] or 0), 1 if "b" in texts else 0, q(stranger), *(thing(j["thing"]) if j["way"] == "brings" else (0, 0)), *(thing(j["thing"]) if j["way"] == "carries" else (0, 0)),
                         q(f"@{file}:waypoint_name_{n}" if "w" in texts else j["target"]), 30 if j["kind"] == "destroy" else 0, kind(other[1] if other else ""), int(other[0]) if other else 0, int(j["waits"] or 0),
                         q(at_target), not_it.get(j["number"], 0), 1 if "d" in texts else 0, q(back % n if "r" in texts else g["name"]), int(texts[texts.index("m") + 1]) if "m" in texts else 0, *(j["at"].split(",") if j["at"] else ("NULL", "NULL"))))
            if int(j["credits"] or 0):
                rewards.append((quest, 2, 0, "'credits'", "''", 0, 0, int(j["credits"])))
            for k, given in enumerate(filter(None, j["standing"].split(";")), 1):
                who, points = given.rsplit(" ", 1)
                rewards.append((quest, 2, k, "'faction'", q(who.strip()), 0, 0, int(points)))
            for k, given in enumerate(filter(None, j["things"].split(";")), 10):
                rewards.append((quest, 2, k, "'item'", "''", *thing(given.strip()), 1))
    print("-- whom the jobs are about; the rest of what they are is that of the kind they go by")
    people(folk)
    print("-- what the givers say")
    if record:
        talk.first = record["option"] - len(talk.options)
        keeper(planet, talk)
        conversations.append((record["conversation"], q(f"jobs: the record keeper on {planet.capitalize()}")))
        definitions.append((record["quest"], q(f"record_keeper_{planet}")))
        there.append(record["npc"])
        talks.append((record["npc"], record["conversation"]))
    insert("conversations", "id, description", conversations)
    insert("conversation_options", "id, customText, stf_file, stf_variable, event, pageLink", talk.options)
    insert("conversation_option_batches", "id, option_id", talk.batches)
    insert("conversation_pages", "conversation_id, page, customText, stfFile, stfVariable, option_batch, animation", talk.pages)
    print("-- where they stand: the number of who was there already stays")
    insert("persistent_npcs", "id, parentId, family, type, firstName, lastName, posture, moodId, state, cl, faction, oX, oY, oZ, oW, x, y, z, planet_id, stf_variable_id, stf_file_id, scale", new)
    if there:
        print(f"UPDATE persistent_npcs SET family = {SCRIPTED} WHERE id IN ({', '.join(map(str, there))});\n")
    attributes("persistent_npc_attributes", "npc_id", [(n, "base_conversation", c) for n, c in talks] + [(n, "quest_sign", 1) for n, c in talks if not record or c != record["conversation"]])
    print("-- the jobs and what they pay")
    insert("quest_series", "series, planet_id, faction, standing, building_id, x, y, z, home_name, keeper_conversation, done_message, members, keeper_partly, keeper_stranger, single, needs, nearest, furthest, "
           "keeper_quest, keeper_over", series)
    insert("quest_givers", "giver_id, series, place, conversation_id, text_file", giver_rows)
    insert("quest_definitions", "quest_id, name", definitions)
    insert("quest_jobs", "quest_id, giver_id, number, kind, target, target_name, helper, helpers, all_die, speaks, stranger, brings_family, brings_type, carries_family, carries_type, waypoint, seconds, other, others, "
           "waits, not_it, not_it_page, says_arrived, back, more, at_x, at_z", jobs)
    insert("quest_rewards", "quest_id, step, place, kind, what, item_family, item_type, amount", rewards)


GENERAL_HEAD = """-- People in towns and outposts who hand out jobs, a few each (docs/GIVERS.md): what they need besides the tables of the theme
-- parks (migrations 241 and 250), and what all of them share. Migrations 257 to 265 are the people themselves. Written by
-- tools/reference/quest_givers_sql.py: edit that, not this.
--
-- Needs migrations 250 to 255. Safe to run twice; without it the theme parks are as they were.
USE swganh;

ALTER TABLE quest_series
  ADD COLUMN IF NOT EXISTS single TINYINT(1) UNSIGNED NOT NULL DEFAULT 0 COMMENT '1: whoever works for one of these works for no other of them at the same time',
  ADD COLUMN IF NOT EXISTS needs VARCHAR(32) NOT NULL DEFAULT '' COMMENT 'the series that has to be done before',
  ADD COLUMN IF NOT EXISTS nearest SMALLINT(5) UNSIGNED NOT NULL DEFAULT 850 COMMENT 'how far off a job is: metres',
  ADD COLUMN IF NOT EXISTS furthest SMALLINT(5) UNSIGNED NOT NULL DEFAULT 1250,
  ADD COLUMN IF NOT EXISTS keeper_quest VARCHAR(64) NOT NULL DEFAULT '' COMMENT 'where one can decide only once at the record keeper: the quest that remembers it',
  ADD COLUMN IF NOT EXISTS keeper_over INT(10) UNSIGNED NOT NULL DEFAULT 0 COMMENT 'the page of the record keeper from then on';

ALTER TABLE quest_jobs
  ADD COLUMN IF NOT EXISTS more TINYINT(3) UNSIGNED NOT NULL DEFAULT 0 COMMENT 'how many texts (npc_more_1 ...) the target has for whoever asks him again',
  ADD COLUMN IF NOT EXISTS at_x FLOAT NULL COMMENT 'where it is, if that is always the same place',
  ADD COLUMN IF NOT EXISTS at_z FLOAT NULL,
  MODIFY waypoint VARCHAR(160) NOT NULL COMMENT 'its name in the datapad: a text of the client, or as it is',
  MODIFY back VARCHAR(160) NOT NULL DEFAULT '' COMMENT 'the name of the one to the giver; empty: the home_name';
ALTER TABLE quest_givers MODIFY text_file VARCHAR(128) NOT NULL COMMENT 'the client''s file with his texts';

INSERT IGNORE INTO conversation_event_types (id, description) VALUES
  (50, 'jobs: work for this one instead of another'),
  (51, 'jobs: the record keeper leaves everything as it is');

INSERT INTO config_zone_scripts (planet_id, file, priority)
  SELECT p.planet_id, 'script/quests/jobs.cs', 0 FROM planet p
   WHERE p.planet_id < 10 AND NOT EXISTS (SELECT 1 FROM config_zone_scripts c WHERE c.planet_id = p.planet_id AND c.file = 'script/quests/jobs.cs');
"""


def general():
    print(GENERAL_HEAD)
    print("-- who comes along with others, where the server has no such people yet")
    people([(FIRST_KIND + i, KINDS[k][0], KINDS[k][1], KINDS[k][2], KINDS[k][3], 0, KINDS[k][4]) for i, k in enumerate(OWN_KINDS)])
    things()


if __name__ == "__main__":
    general() if sys.argv[1] == "general" else write(sys.argv[1])
