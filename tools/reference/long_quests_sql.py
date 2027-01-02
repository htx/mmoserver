#!/usr/bin/env python3
"""Writes migration 404, the longer stories: Borvo the Hutt's jobs and Huff Darklighter's after them, and the Zicx bug bomb (docs/LONG_QUESTS.md), and the numbers their script knows things by:

    python3 tools/reference/long_quests_sql.py > mmoserverdb/migrations/404_long_quests.sql
    python3 tools/reference/long_quests_sql.py --names > data/script/quests/zicx/names.cs

What people say is the client's (epic_quest/krayt_skull, epic_quest/zicx_bug_bomb, spawning/static_npc/tato_zicx_*), and so are the things and most of the models. Who gives what, where they stand and what they pay:
the game's wiki. The givers work as all others do (docs/GIVERS.md, data/script/quests/jobs.cs), with two things of their own: a series whose givers are on several planets, and some who first want to see a thing.
"""
import math
import sys

import quest_givers_sql as givers
from faction_parks_sql import attributes, insert, q
from rooms_sql import item_types, zone_script
from village_sql import names, talks

FIRST_GIVER, FIRST_CONVERSATION, FIRST_OPTION, FIRST_PERSON, FIRST_NPC, FIRST_QUEST, FIRST_ITEM = 1901, 3141, 470001, 25801, 47513170001, 13041, 10111
SCRIPTED, NABOO, CORELLIA, TATOOINE = 13, 5, 0, 8

HEAD = """-- The longer stories (docs/LONG_QUESTS.md): Borvo the Hutt's jobs, Huff Darklighter's after them, and the Zicx bug bomb. Written by
-- tools/reference/long_quests_sql.py: edit that, not this. Who they are and where they stand, what they say (keys of the client's texts), what they want
-- done and what they pay. data/script/quests/jobs.cs does the jobs, data/script/quests/zicx the bomb.
--
-- Needs migrations 250, 256 and 403. Safe to run twice; without it they have nothing to say.
USE swganh;

CREATE TABLE IF NOT EXISTS quest_giver_wants (
  giver_id INT(10) UNSIGNED NOT NULL PRIMARY KEY,
  item_family INT(11) NOT NULL,
  item_type INT(11) NOT NULL COMMENT 'what one has to have with him before this giver talks about his first job',
  takes TINYINT(1) UNSIGNED NOT NULL DEFAULT 0 COMMENT '1: he keeps it'
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COMMENT='jobs: who wants to see a thing first';
"""

QUEST, MISC = "tangible/loot/quest/shared_", "tangible/loot/misc/shared_"
ITEMS = {
    "Money": (QUEST + "huff_quest_borvos_money", "huff_quest_borvos_money", "item_n", "huff_quest_borvos_money"), "Badge": (QUEST + "huff_quest_corsec_badge", "huff_quest_corsec_badge", "item_n", "huff_quest_corsec_badge"),
    "Documents": (QUEST + "huff_quest_top_secret_documents", "huff_quest_top_secret_documents", "item_n", "huff_quest_top_secret_documents"), "Keepsakes": (MISC + "keepsakes", "keepsakes", "item_n", "keepsakes"),
    "Skull": (QUEST + "frn_quest_krayt_skull_01", "krayt_skull_01", "item_n", "krayt_skull_01"), "CallingCard": (QUEST + "quest_item_goru_calling_card", "zicx_calling_card", "item_n", "zicx_calling_card"),
    "Bugs": (QUEST + "quest_item_zicx_bug_jar", "zicx_bug_jar", "item_n", "zicx_bug_jar"), "Bile": (QUEST + "quest_item_sarlacc_bile_jar", "zicx_sarlacc_bile", "item_n", "zicx_sarlacc_bile"),
    "Spice": (QUEST + "quest_item_zicx_spice_jar", "zicx_spice_jar", "item_n", "zicx_spice_jar"),
}
ITEM = {key: FIRST_ITEM + n for n, key in enumerate(ITEMS)}
RIFLE, COVERALL, BOMB, TUSKEN_RIFLE = FIRST_ITEM + len(ITEMS), 934, 2750, 2355
THINGS = {**{key: (9, number) for key, number in ITEM.items()}, "Rifle": (10, RIFLE), "Coverall": (7, COVERALL)}

# Who is met, by the kind he goes by: (number of the kind, model, name, level, health or 0, social group or None).
CORSEC, VALARIAN = "rogue CorSec", "Valarian"


def calm(model):
    return (12109, model, None, 1, 3000, None)


PEOPLE = {
    "Dagorel": calm("dressed_borvos_mercenary"), "Frangee": (11204, "dressed_borvos_thug", "borvos_thug", 11, 0, CORSEC), "Aldalad": (11204, "dressed_noble_fat_human_male_02", "commoner", 9, 0, "Aldalad"),
    "Maerzen": (11204, "dressed_corsec_detective_human_male_01", "corsec_detective", 13, 0, CORSEC), "Hunter": (12111, "dressed_imperial_officer_m_3", "imperial_sergeant", 14, 0, "Imperial"),
    "Partner": (11204, "dressed_borvos_champion", "borvos_champion", 14, 0, "Partner"), "Contact": calm("dressed_commoner_old_human_male_02"), "Niece": calm("dressed_commoner_naboo_human_female_02"),
    "Slaver": (11204, "dressed_tatooine_trandoshan_slaver", "slaver", 14, 0, "Slaver"), "Thief": (10029, None, None, 13, 0, VALARIAN), "Feinu": calm("dressed_commoner_naboo_twilek_female_01"),
}
PERSON = {key: FIRST_PERSON + n for n, key in enumerate(PEOPLE)}
TROOPER, SWOOPER, LEADER, ENFORCER, HENCHMAN, CORSEC_MAN = 12110, 7046, 10027, 10028, 7043, 10209


def job(number, kind, target, name, texts, **more):
    """`texts`: the letters of quest_giver_jobs.csv; `way`: brings or carries."""
    return {"number": str(number), "kind": kind, "who": target, "target": name, "texts": texts, "way": "", "thing": "", "helpers": (0, 0), "others": (0, 0), "all_die": 0, "waits": 0, "credits": 0, "pays": [], "at_target": "", **more}


# series: (planet, home of the first giver: building, place in the world, name), what comes before, how far off, his givers in their order
KRAYT = "epic_quest/krayt_skull/"
SERIES = {
    "borvo": dict(planet=NABOO, home=(108, (4875, 3.8, -4591), "Borvo the Hutt"), needs="", near=(500, 1100), givers=[
        # in the office before Borvo's room
        dict(key="guard", file=KRAYT + "borvo_guard", texts="y", stands=(NABOO, 119, (-24.9, -.9, 2.6), 90, "Borvo's guard", "dressed_borvos_soldier"), jobs=[
            job(1, "escort", "Dagorel", "Dagorel", "3bkf", credits=100), job(2, "kill", "Frangee", "Frangee", "3bk", pays=["Badge"])]),
        # "Thale Dustrunner (-210 -4580)"
        dict(key="captain", file=KRAYT + "corsec_captain", texts="y", wants=("Badge", 1), home=(1855460, (-210, 28, -4580), "CorSec Captain"), stands=(CORELLIA, 1855463, (0, 3.1, -10), 0, "Thale Dustrunner", "dressed_corsec_captain_human_male_01"),
             jobs=[job(1, "kill", "Aldalad", "Aldalad", "3bkf"), job(2, "take", "Maerzen", "Detective Maerzen", "3bknf", way="brings", thing="Money", helpers=(CORSEC_MAN, 2), pays=["Money"])]),
        dict(key="borvo", file=KRAYT + "borvo_the_hutt", texts="y", wants=("Money", 1), stands=47513082001, jobs=[
            job(1, "kill", "Hunter", "Imperial hunters", "3bk", helpers=(TROOPER, 3), all_die=1, credits=100), job(2, "take", "Partner", "Borvo's old partner", "3bkn", way="brings", thing="Keepsakes", pays=["Rifle"])]),
    ]),
    "huff": dict(planet=TATOOINE, home=(1845352, (-698, 5, -6749), "Huff Darklighter"), needs="borvo", near=(500, 1100), givers=[
        dict(key="huff_guard", file=KRAYT + "huff_guard", texts="y", wants=("Rifle", 0), stands=(TATOOINE, 0, (-693, 5, -6732), 0, "Huff's guard", "dressed_mercenary_messanger_hum_m"), jobs=[
            job(1, "deliver", "Contact", "Mr. Darklighter's friend", "3bkf", way="carries", thing="Documents", at_target="gotowork")]),
        dict(key="huff", file=KRAYT + "huff_darklighter", texts="y", wants=("Rifle", 1), stands=(TATOOINE, 1845354, (3.2, .5, -2.5), 90, "Huff Darklighter", "huff_darklighter"), jobs=[
            job(1, "escort", "Niece", "Huff's niece", "3bkf", credits=500), job(2, "kill", "Slaver", "Jabba's slaver", "3bkf", pays=["Skull"])]),
    ]),
    "zicx_jowir": dict(planet=TATOOINE, home=(0, (-5249, 75, -6551), "Jowir Ar'Lensa"), needs="", near=(300, 700), givers=[
        dict(key="jowir", file="spawning/static_npc/tato_zicx_jowir", texts="y", wants=("CallingCard", 1), stands=(TATOOINE, 0, (-5249, 75, -6551), 180, "Jowir Ar'Lensa", "dressed_jowir_arlensa"), jobs=[
            job(1, "take", "Thief", "Valarian's thieves", "3bknfwrVUX", way="brings", thing="Spice", helpers=(ENFORCER, 2), others=(HENCHMAN, 2), credits=100, pays=["Bugs"])])]),
    "zicx_palu": dict(planet=TATOOINE, home=(0, (-5049, 75, -6585), "Palu Zerk"), needs="zicx_jowir", near=(300, 700), givers=[
        dict(key="palu", file="spawning/static_npc/tato_zicx_palu", texts="y", stands=47513077001, jobs=[
            job(1, "escort", "Feinu", "Feinu", "3bkfdwrVUXm1", helpers=(LEADER, 1), others=(SWOOPER, 3), credits=100, pays=["Coverall"])])]),
}

# Goru Rainstealer: page: (what he says, [(answer, event, page)]); the events are data/script/quests/zicx/bomb.cs's, class Say.
TAKES, QUITS, WEAPON = 1, 2, 3
GORU = ("epic_quest/zicx_bug_bomb/rori_goru_rainstealer", {
    1: ("omg_dont_kill_me", [("what_thugs", 0, 2), ("make_me_a_bomb", 0, 3), ("just_passing", 0, 4)]),
    2: ("all_thugs", [("make_me_a_bomb", 0, 3), ("just_passing", 0, 4)]),
    3: ("bombs_are_cool", [("where_is_jowir", 0, 5), ("sarlacc_bile", 0, 6), ("on_my_way", TAKES, 7)]),
    4: ("dont_tell_anyone", [("what_weapon", 0, 8), ("sounds_good", TAKES, 9), ("still_passing", 0, 10)]),
    5: ("in_wayfar", [("sarlacc_bile", 0, 6), ("on_my_way", TAKES, 7)]),
    6: ("no_idea", [("where_is_jowir", 0, 5), ("on_my_way", TAKES, 7)]),
    7: ("good_luck", []),
    8: ("zicx_bomb", [("sounds_good", TAKES, 9), ("no_thanks", 0, 12)]),
    9: ("see_jowir", []),
    10: ("dont_say_nothing", []),
    11: ("change_your_mind", [("yes_please", 0, 3), ("no_thanks", 0, 12)]),
    12: ("go_away_then", []),
    # he is waiting for both, for the bile, for the bugs; what he says when he gets the first of them
    20: ("are_you_done", [("need_more_time", 0, 21), ("need_help", 0, 22), ("i_quit", QUITS, 23)]),
    21: ("hurry_up", []),
    22: ("more_info", [("where_is_jowir", 0, 25), ("sarlacc_bile", 0, 26)]),
    23: ("fine_quit_then", []),
    24: ("what_is_this", []),
    25: ("in_wayfar", [("sarlacc_bile", 0, 26)]),
    26: ("no_idea", [("where_is_jowir", 0, 25)]),
    30: ("bring_me_the_bile", [("ill_get_bile", 0, 21), ("sarlacc_bile", 0, 26)]),
    31: ("bring_me_the_bugs", [("ill_get_bugs", 0, 21), ("where_is_jowir", 0, 25)]),
    32: ("get_the_bile", [("ill_get_bile", 0, 21), ("sarlacc_bile", 0, 26), ("i_quit", QUITS, 23)]),
    33: ("get_the_bugs", [("ill_get_bugs", 0, 21), ("where_is_jowir", 0, 25), ("i_quit", QUITS, 23)]),
    # he has both
    40: ("give_a_minute", []),
    41: ("good_work", [("gimme_the_bomb", WEAPON, 42)]),
    42: ("heres_your_bomb", []),
    43: ("please_begone", []),
})
GORUS_NUMBER, GORUS_TALK, BOMB_QUEST = 47513083405, FIRST_CONVERSATION + 20, FIRST_QUEST + 20


def main():
    if "--names" in sys.argv:
        names("long_quests_sql.py", (("Things", "What belongs to the bomb (item_types).", {key: ITEM[key] for key in ("CallingCard", "Bugs", "Bile")}),
                                     ("Say", "What the answers do (tools/reference/long_quests_sql.py, GORU).", {"Takes": 300 + TAKES, "Quits": 300 + QUITS, "Weapon": 300 + WEAPON})), "Scripts.Quests.Zicx")
        return
    print(HEAD)
    item_types(ITEMS, FIRST_ITEM)
    print(f"-- Borvo's present, \"an old gun settlers used on Tatooine\": as other Tusken rifles, but Huff knows it\nINSERT IGNORE INTO item_types SELECT {RIFLE}, {', '.join(givers.TYPE_COLUMNS)} FROM item_types WHERE id = {TUSKEN_RIFLE};\n"
          "INSERT INTO item_family_attribute_defaults (family_id, item_type_id, attribute_id, attribute_value, attribute_value_max, attribute_order, attribute_type)\n"
          f"  SELECT d.family_id, {RIFLE}, d.attribute_id, d.attribute_value, d.attribute_value_max, d.attribute_order, d.attribute_type FROM item_family_attribute_defaults d\n"
          f"   WHERE d.item_type_id = {TUSKEN_RIFLE} AND d.family_id = 10 AND NOT EXISTS (SELECT 1 FROM item_family_attribute_defaults e WHERE e.item_type_id = {RIFLE} AND e.family_id = 10 AND e.attribute_id = d.attribute_id);\n")
    print("-- whom the jobs are about; the rest of what they are is that of the kind they go by")
    givers.people([(PERSON[key], base, model, name, level, health, group) for key, (base, model, name, level, health, group) in PEOPLE.items()])
    talk, conversations, new, there, said, series, rows, wants, jobs, definitions, rewards = givers.Talk(FIRST_OPTION), [], [], [], [], [], [], [], [], [], []
    for name, s in SERIES.items():
        building, place, home = s["home"]
        series.append((q(name), s["planet"], "''", 0, building or FIRST_NPC + 999, *place, q(home), 0, "'static_completion_message'", 0, 0, 0, 1, q(s["needs"]), *s["near"], "''", 0))
        for turn, g in enumerate(s["givers"], 1):
            number, conversation = FIRST_GIVER + len(rows), FIRST_CONVERSATION + len(rows)
            conversations.append((conversation, q(f"jobs: {name}, {g['key']}")))
            not_it = talk.giver({"file": g["file"], "texts": g["texts"]}, g["jobs"], conversation)
            if isinstance(g["stands"], int):
                npc = g["stands"]
                there.append(npc)
            else:
                planet, cell, spot, facing, called, model = g["stands"]
                npc = FIRST_NPC + 2 * len(new)
                new.append(givers.stand(npc, called, model, cell, spot, math.radians(facing), planet))
            if name == "zicx_jowir":
                series[-1] = (*series[-1][:4], npc, *series[-1][5:])
            elif name == "zicx_palu":
                series[-1] = (*series[-1][:4], npc, *series[-1][5:])
            said.append((npc, conversation))
            own = g.get("home")
            rows.append((number, q(name), turn, conversation, q(g["file"]), g["stands"][0] if own else s["planet"], *((own[0], *own[1], q(own[2])) if own else (0, 0, 0, 0, "''"))))
            if "wants" in g:
                wants.append((number, *THINGS[g["wants"][0]], g["wants"][1]))
            for j in g["jobs"]:
                quest, n, texts = FIRST_QUEST + len(definitions), int(j["number"]), j["texts"]
                spoken = j["kind"] in ("escort", "deliver")
                brings, carries = (THINGS[j["thing"]] if j["way"] == way else (0, 0) for way in ("brings", "carries"))
                definitions.append((quest, q(f"{name}_{g['key']}_{n}")))
                jobs.append((quest, number, n, q(j["kind"]), PERSON[j["who"]], q(j["target"]), *j["helpers"], j["all_die"], 1 if "b" in texts else 0, q(f"dontknowyou_{n}" if spoken else ""), *brings, *carries,
                             q(f"@{g['file']}:waypoint_name_{n}" if "w" in texts else j["target"]), 0, *j["others"], j["waits"], q(j["at_target"]), not_it.get(j["number"], 0), 1 if "d" in texts else 0,
                             q(f"@{g['file']}:return_waypoint_name_{n}" if "r" in texts else own[2] if own else home), int(texts[texts.index("m") + 1]) if "m" in texts else 0, "NULL", "NULL"))
                if j["credits"]:
                    rewards.append((quest, 2, 0, "'credits'", "''", 0, 0, j["credits"]))
                rewards += [(quest, 2, k, "'item'", "''", *THINGS[what], 1) for k, what in enumerate(j["pays"], 10)]
    print("-- what the givers say")
    insert("conversations", "id, description", conversations)
    insert("conversation_options", "id, customText, stf_file, stf_variable, event, pageLink", talk.options)
    insert("conversation_option_batches", "id, option_id", talk.batches)
    insert("conversation_pages", "conversation_id, page, customText, stfFile, stfVariable, option_batch, animation", talk.pages)
    talks({"GORU": GORU}, {"GORU": GORUS_TALK}, (FIRST_OPTION + 5000, FIRST_OPTION + 5000), "the Zicx bug bomb", share=False)
    print("-- where they stand: the number of who was there already stays")
    insert("persistent_npcs", "id, parentId, family, type, firstName, lastName, posture, moodId, state, cl, faction, oX, oY, oZ, oW, x, y, z, planet_id, stf_variable_id, stf_file_id, scale", new)
    print(f"UPDATE persistent_npcs SET family = {SCRIPTED} WHERE id IN ({', '.join(map(str, [*there, GORUS_NUMBER]))});\n")
    print(f"DELETE v FROM persistent_npc_attributes v INNER JOIN attributes a ON (a.id = v.attribute_id AND a.name = 'no_chat') WHERE v.npc_id IN ({', '.join(map(str, [*there, GORUS_NUMBER]))});\n")
    attributes("persistent_npc_attributes", "npc_id", [(n, "base_conversation", c) for n, c in [*said, (GORUS_NUMBER, GORUS_TALK)]] + [(n, "quest_sign", 1) for n, _ in [*said, (GORUS_NUMBER, 0)]])
    print("-- the jobs and what they pay")
    insert("quest_series", "series, planet_id, faction, standing, building_id, x, y, z, home_name, keeper_conversation, done_message, members, keeper_partly, keeper_stranger, single, needs, nearest, furthest, "
           "keeper_quest, keeper_over", series)
    insert("quest_givers", "giver_id, series, place, conversation_id, text_file, planet_id, building_id, x, y, z, home_name", rows)
    insert("quest_giver_wants", "giver_id, item_family, item_type, takes", wants)
    insert("quest_definitions", "quest_id, name", definitions + [(BOMB_QUEST, "'zicx_bomb'")])
    insert("quest_jobs", "quest_id, giver_id, number, kind, target, target_name, helper, helpers, all_die, speaks, stranger, brings_family, brings_type, carries_family, carries_type, waypoint, seconds, other, others, "
           "waits, not_it, not_it_page, says_arrived, back, more, at_x, at_z", jobs)
    insert("quest_rewards", "quest_id, step, place, kind, what, item_family, item_type, amount", rewards + [(BOMB_QUEST, 2, 0, "'item'", "''", 10, BOMB, 1)])
    zone_script("quests/zicx/bomb.cs", 6, 8)


if __name__ == "__main__":
    main()
