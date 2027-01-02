#!/usr/bin/env python3
"""Writes migration 407, the jobs of the businessmen, nobles, criminals and scientists who stand in the towns (docs/STREET_JOBS.md):

    python3 tools/reference/street_jobs_sql.py > mmoserverdb/migrations/407_street_jobs.sql

What they say and what there is to do: the client's (random_quest/*), which also names what they pay. Which thing belongs to which job: a list that a player made of them on the official forum. Who waits where with which
strength is reconstructed. data/script/quests/jobs.cs does the jobs as it does those of all other givers.
"""
import quest_givers_sql as givers
from faction_parks_sql import attributes, insert, q
from quest_givers_sql import GIVE_UP, TAKE
from rooms_sql import item_types

FIRST_GIVER, FIRST_CONVERSATION, FIRST_OPTION, FIRST_PERSON, FIRST_QUEST, FIRST_ITEM = 1911, 3181, 485001, 25841, 13071, 10131
SCRIPTED, RETURN = 13, 2

HEAD = """-- The businessmen, nobles, criminals and scientists in the towns have jobs (docs/STREET_JOBS.md). Written by tools/reference/street_jobs_sql.py: edit that, not
-- this. What they say (keys of the client's texts), what there is to do, and what they pay. data/script/quests/jobs.cs does the jobs.
--
-- Needs migrations 250 and 256. Safe to run twice; without it they have nothing to say.
USE swganh;

ALTER TABLE quest_series
  ADD COLUMN IF NOT EXISTS street TINYINT(1) UNSIGNED NOT NULL DEFAULT 0 COMMENT '1: many people have these jobs, each time one of them by chance';
"""

MISC = "tangible/loot/misc/shared_"
ITEMS = {"Basket": (MISC + "basket_expensive_s01", "basket_expensive_s01", "item_n", "basket_expensive_s01")}
ITEM = {key: FIRST_ITEM + n for n, key in enumerate(ITEMS)}
# those that are there already
THING = {
    "glass": 3024, "ledger": 3030, "hyperdrive": 3025, "bowl": 3014, "camera": 3017, "briefcase": 3015, "black sun": 3300, "dark jedi": 3301, "key": 3029, "award": 3041, "artifact": 3261, "cage": 3016,
    "basket": ITEM["Basket"], "proclamation": 3035, "picture": 3034, "rod": 3036, "firework": 3022, "other firework": 3023, "shisa": 3037, "decryptor": 3020, "splinters": 3276, "speaker": 3039, "pens": 3026, "ticket": 3042,
    "insects": 3027,
}

# Who is met and doesn't give his thing up: (the kind he goes by, model or None, name or None, level).
THIEF, ROGUE, CRIMINAL, SCAVENGER, SPY, ASSASSIN, BODYGUARD, INITIATE = 19599, 19578, 19563, 7018, 19544, 14104, 19507, 19504

# series: (who stands in the towns, [(kind, thing that is brought back or taken there, whom or what it is about: a kind, or a model, what he pays, the waypoint)]), in the order of the client's texts.
COMMONER = "dressed_commoner_"
SERIES = {
    "noble": [
        ("take", "glass", THIEF, "basket", "The thief with the heirloom glass"), ("take", "ledger", THIEF, "proclamation", "The thief with the ledger"), ("take", "hyperdrive", ROGUE, "picture", "The ruffians with the hyperdrive part"),
        ("take", "bowl", CRIMINAL, "rod", "The owner of the bowl"),
        ("escort", "", COMMONER + "naboo_human_male_04", "basket", "The noble's friend"), ("escort", "", COMMONER + "fat_twilek_female_01", "proclamation", "The noble's relative"),
        ("escort", "", COMMONER + "fat_human_male_01", "picture", "The noble's friend"), ("escort", "", COMMONER + "naboo_human_female_07", "rod", "Somebody who is still hiding"),
        ("deliver", "camera", COMMONER + "old_human_male_02", "other firework", "The noble's cousin"), ("deliver", "briefcase", COMMONER + "old_zabrak_female_02", "firework", "The noble's neighbor"),
        ("deliver", "hyperdrive", COMMONER + "naboo_zabrak_male_01", "picture", "The noble's friend"), ("deliver", "bowl", COMMONER + "naboo_bothan_female_01", "rod", "The noble's cousin")],
    "criminal": [
        ("escort", "", COMMONER + "tatooine_rodian_male_04", "shisa", "A friend who was mugged"), ("escort", "", COMMONER + "tatooine_devaronian_male_02", "decryptor", "The criminal's partner"),
        ("escort", "", COMMONER + "tatooine_nikto_male_05", "splinters", "Somebody new"), ("escort", "", COMMONER + "tatooine_aqualish_male_02", "speaker", "The criminal's partner"),
        ("deliver", "black sun", COMMONER + "tatooine_devaronian_male_04", "shisa", "The criminal's friend"), ("deliver", "camera", COMMONER + "tatooine_ishitib_male_01", "decryptor", "The criminal's friends"),
        ("deliver", "black sun", COMMONER + "tatooine_bith_male_06", "splinters", "The criminal's cousin"), ("deliver", "key", COMMONER + "tatooine_trandoshan_female_03", "speaker", "Somebody who waits for a key"),
        ("take", "black sun", INITIATE, "shisa", "A Black Sun pirate"), ("take", "camera", BODYGUARD, "decryptor", "The courier with the camera"), ("take", "dark jedi", ROGUE, "splinters", "The man with the medallion"),
        ("take", "key", CRIMINAL, "speaker", "The rival with the key")],
    "businessman": [
        ("escort", "", COMMONER + "old_twilek_male_02", "pens", "The businessman's partner"), ("escort", "", COMMONER + "naboo_moncal_male_01", "ticket", "The businessman's partner"),
        ("take", "briefcase", THIEF, "pens", "The thief with the briefcase"), ("take", "award", THIEF, "ticket", "The thief with the trophy"),
        ("deliver", "briefcase", COMMONER + "fat_zabrak_male_02", "pens", "The businessman's partner"), ("deliver", "award", COMMONER + "tatooine_sullustan_male_05", "ticket", "The businessman's partner")],
    "scientist": [
        ("take", "artifact", SCAVENGER, "insects", "The grave robber"), ("take", "cage", SPY, "picture", "The industrial spy"), ("kill", "", ASSASSIN, "insects", "The assassin"),
        ("kill", "", (THIEF, COMMONER + "tatooine_bith_male_05", "scientist", 9), "picture", "The mad assistant"),
        ("escort", "", COMMONER + "naboo_moncal_female_01", "insects", "The lost scientist"), ("escort", "", COMMONER + "tatooine_bith_female_03", "picture", "The lost scientist")],
}
# What they are when they are neither thief nor friend: the name of who is met.
NAMES = {"noble": "noble", "criminal": "criminal", "businessman": "businessman", "scientist": "scientist"}
# "just outside of town"
NEAR, FAR = 300, 800


def talk(pages, series, conversation, jobs):
    """Seven pages for each job (jobs.cs, Giver.Page and Passer), then: works for somebody else, get to it, let off, and (the sixth) without the thing."""
    f, last = f"random_quest/{series}", len(jobs) * 7
    stuck = pages.answers((f, "player_sorry", 0, last + 2), (f, "player_reset", GIVE_UP, last + 3))
    for n in range(1, len(jobs) + 1):
        p = (n - 1) * 7
        yes, no = (f, f"player_1_{n}", TAKE, p + 2), (f, f"player_2_{n}", 0, p + 3)
        pages.page(conversation, p + 1, f, f"npc_1_{n}", pages.answers(yes, no, (f, f"player_3_{n}", 0, p + 4)))
        pages.page(conversation, p + 2, f, f"npc_2_{n}")
        pages.page(conversation, p + 3, f, f"npc_3_{n}")
        pages.page(conversation, p + 4, f, f"npc_4_{n}", pages.answers(yes, no))
        pages.page(conversation, p + 5, f, "gotowork", stuck)
        pages.page(conversation, p + 6, f, f"npc_noloc_{n}")
        pages.page(conversation, p + 7, f, f"npc_reward_{n}")
    for page, key, answers in ((1, "cantwork", 0), (2, "npc_backtowork", 0), (3, "npc_reset", 0), (6, "not_it", stuck)):
        pages.page(conversation, last + page, f, key, answers)


def main():
    print(HEAD)
    item_types(ITEMS, FIRST_ITEM)
    pages, people, conversations, series, rows, definitions, jobs, rewards = givers.Talk(FIRST_OPTION), [], [], [], [], [], [], []
    for turn, (name, work) in enumerate(SERIES.items()):
        giver, conversation = FIRST_GIVER + turn, FIRST_CONVERSATION + turn
        conversations.append((conversation, q(f"jobs: a {name} in a town")))
        talk(pages, name, conversation, work)
        series.append((q("street_" + name), 0, "''", 0, 0, 0, 0, 0, "''", 0, q(f"random_quest/{name}:return"), 0, 0, 0, 0, "''", NEAR, FAR, "''", 0, 1))
        rows.append((giver, q("street_" + name), 1, conversation, q(f"random_quest/{name}"), "NULL", "NULL", "NULL", "NULL", "NULL", "NULL"))
        for n, (kind, thing, who, pays, waypoint) in enumerate(work, 1):
            quest = FIRST_QUEST + len(definitions)
            definitions.append((quest, q(f"street_{name}_{n}"), 1))
            if not isinstance(who, int):
                base, model, called, level = who if isinstance(who, tuple) else (givers.CIVILIAN, who, NAMES[name], 1)
                people.append((FIRST_PERSON + len(people), base, model, called, level, givers.CALM if base == givers.CIVILIAN else None, None))
                who = people[-1][0]
            spoken = kind in ("escort", "deliver")
            brings, carries = ((9, THING[thing]) if thing and (kind == "deliver") == way else (0, 0) for way in (False, True))
            # a gang: the one who has it and two more
            helpers = (19568, 2) if waypoint.startswith("The ruffians") else (0, 0)
            jobs.append((quest, giver, n, q(kind), who, "''", *helpers, 0, 1, q("dontknowyou" if kind == "escort" else ""), *brings, *carries, q(waypoint), 0, 0, 0, 0, q("not_it" if spoken else ""), len(work) * 7 + 6, 0,
                         q(f"The {name} who gave you the job"), 0, "NULL", "NULL"))
            rewards.append((quest, RETURN, 0, "'item'", "''", 9, THING[pays], 1))
    print("-- whom the jobs are about; the rest of what they are is that of the kind they go by")
    givers.people(people)
    print("-- what they say")
    insert("conversations", "id, description", conversations)
    insert("conversation_options", "id, customText, stf_file, stf_variable, event, pageLink", pages.options)
    insert("conversation_option_batches", "id, option_id", pages.batches)
    insert("conversation_pages", "conversation_id, page, customText, stfFile, stfVariable, option_batch, animation", pages.pages)
    print("-- the jobs and what they pay")
    insert("quest_series", "series, planet_id, faction, standing, building_id, x, y, z, home_name, keeper_conversation, done_message, members, keeper_partly, keeper_stranger, single, needs, nearest, furthest, "
           "keeper_quest, keeper_over, street", series)
    insert("quest_givers", "giver_id, series, place, conversation_id, text_file, planet_id, building_id, x, y, z, home_name", rows)
    insert("quest_definitions", "quest_id, name, repeatable", definitions)
    insert("quest_jobs", "quest_id, giver_id, number, kind, target, target_name, helper, helpers, all_die, speaks, stranger, brings_family, brings_type, carries_family, carries_type, waypoint, seconds, other, others, "
           "waits, not_it, not_it_page, says_arrived, back, more, at_x, at_z", jobs)
    insert("quest_rewards", "quest_id, step, place, kind, what, item_family, item_type, amount", rewards)
    print("-- all of them who stand somewhere on the ten planets and have nothing else to say")
    talks = f"BETWEEN {FIRST_CONVERSATION} AND {FIRST_CONVERSATION + len(SERIES) - 1}"
    print("INSERT INTO persistent_npc_attributes (npc_id, attribute_id, value)\n"
          f"  SELECT n.id, a.id, CASE n.stf_variable_id {' '.join(f'WHEN {q(name)} THEN {FIRST_CONVERSATION + turn}' for turn, name in enumerate(SERIES))} END FROM persistent_npcs n INNER JOIN attributes a ON (a.name = 'base_conversation')\n"
          f"   WHERE n.stf_variable_id IN ({', '.join(map(q, SERIES))}) AND n.family = 2 AND n.planet_id < 10 AND IFNULL(n.firstName, '') = '' AND n.id BETWEEN 47513000001 AND 47513999999\n"
          "     AND NOT EXISTS (SELECT 1 FROM persistent_npc_attributes v WHERE v.npc_id = n.id AND v.attribute_id = a.id);\n")
    for what in (f"UPDATE persistent_npcs n INNER JOIN persistent_npc_attributes v ON (v.npc_id = n.id) INNER JOIN attributes a ON (a.id = v.attribute_id AND a.name = 'base_conversation')\n   SET n.family = {SCRIPTED}",
                 "DELETE o FROM persistent_npc_attributes o INNER JOIN attributes t ON (t.id = o.attribute_id AND t.name = 'no_chat') INNER JOIN persistent_npc_attributes v ON (v.npc_id = o.npc_id)\n"
                 "  INNER JOIN attributes a ON (a.id = v.attribute_id AND a.name = 'base_conversation')"):
        print(f"{what} WHERE v.value {talks};\n")


if __name__ == "__main__":
    main()
