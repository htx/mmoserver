#!/usr/bin/env python3
"""Writes migration 414, the Wookiees' Life Day (docs/LIFE_DAY.md), and the numbers its script knows things by:

    python3 tools/reference/life_day_sql.py > mmoserverdb/migrations/414_life_day.sql
    python3 tools/reference/life_day_sql.py --names > data/script/quests/life_day/names.cs

What is said: the client's (conversation/lifeday04a to e); in which order, the answers themselves tell. Where the three camps are: their huts, couches and orbs stand in the client's worlds. Where the three are who send one there, and what the gifts
are: update notes of 15 December 2004, a players' guide of that month, the swganh wiki.
"""
import sys

import quest_givers_sql as givers
from rooms_sql import item_types, zone_script
from village_sql import attributes, insert, names, q, talks

FIRST_CONVERSATION, FIRST_OPTION, FIRST_BATCH, FIRST_ITEM, FIRST_PERSON, QUEST = 3191, 486201, 486201, 10201, 25881, 13111
CORELLIA, DATHOMIR, ENDOR, NABOO, TATOOINE, YAVIN = 0, 2, 3, 5, 8, 9
ROBES = {"Robe": 725, "RobeMale": 510, "RobeFemale": 914}

HEAD = """-- Life Day, as the Wookiees of December 2004 celebrated it (docs/LIFE_DAY.md), written by tools/reference/life_day_sql.py: edit that, not this. Who they are, what
-- they say (keys of the client's texts), the gifts, and when it is. data/script/quests/life_day does the rest.
--
-- Safe to run twice; without it nobody celebrates.
USE swganh;

CREATE TABLE IF NOT EXISTS life_day_settings (
  name VARCHAR(32) NOT NULL PRIMARY KEY,
  value VARCHAR(32) NOT NULL,
  source VARCHAR(255) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci COMMENT='read every ten minutes';
"""
SETTINGS = [("from", "12-15", "update notes of 15 December 2004; month and day"), ("until", "01-07", "early January 2005: players'' guide; the same day as from: all year"),
            ("account_days", "30", "client: a part of our community for at least thirty cycles")]

ITEMS = {"Orb": ("tangible/loot/quest/shared_lifeday_orb", "lifeday_orb", "wearables_name", "lifeday_orb"),
         "Kashyyyk": ("tangible/painting/shared_painting_trees_s01", "painting_trees_s01", "frn_n", "painting_trees_s01"),
         "Matriarch": ("tangible/painting/shared_painting_wookiee_f", "painting_wookiee_f", "frn_n", "painting_wookiee_f"),
         "Patriarch": ("tangible/painting/shared_painting_wookiee_m", "painting_wookiee_m", "frn_n", "painting_wookiee_m")}
ITEM = {key: FIRST_ITEM + n for n, key in enumerate(ITEMS)}

PEOPLE = {"Red": ("wookiee_lifeday_male1", "Kkatamik"), "Elder": ("wookiee_lifeday_elder", "Oraalarri"), "Renewal": ("wookiee_lifeday_female1", ""), "Remembrance": ("wookiee_lifeday_male2", ""), "Origins": ("wookiee_lifeday_female2", "")}
PERSON = {key: FIRST_PERSON + n for n, key in enumerate(PEOPLE)}
TALK = {key: FIRST_CONVERSATION + n for n, key in enumerate(PEOPLE)}

# What the answers do; the script's class Say.
SAY = {"Goes": 1, "WayAgain": 2, "ToldByElder": 3, "Heard": 4, "Robe": 5, "Gift": 6, "WhatGifts": 7}
GOES, AGAIN, TOLD, HEARD, ROBE, GIFT, WHAT = SAY.values()
# Each page twice: for somebody who understands Shyriiwook, and, 100 further on, translated.
T = 100


def both(pages):
    """page: ((what he says to who understands him, and translated), [(answer, event, page)])"""
    out = {}
    for number, ((plain, translated), answers) in pages.items():
        for more, text in ((0, plain), (T, translated)):
            out[number + more] = (text, [(key, event, to + more) for key, event, to in answers])
    return out


TALKS = {
    # the one in red
    "Red": ("conversation/lifeday04a", both({
        1: (("s_24e9b72b", "s_ada83d27"), [("s_643fa34", 0, 3), ("s_20e6f0a5", GOES, 4), ("s_acf458b4", 0, 5)]),
        2: (("s_31160b7c", "s_311837be"), [("s_20e6f0a5", GOES, 6), ("s_643fa34", 0, 3), ("s_acf458b4", 0, 5)]),
        3: (("s_5e6b695f", "s_50a0c963"), [("s_2a85dd74", GOES, 4), ("s_20268f64", 0, 5)]),
        4: (("s_df507d1d", "s_dbcb339"), []),
        5: (("s_b3b91524", "s_b3f5b52e"), []),
        6: (("s_22d9b678", "s_f9bf77a0"), []),
        7: (("s_259ac319", "s_da120aad"), [("s_8fa670", AGAIN, 8)]),
        8: (("s_9f0658fa", "s_1d62f66a"), []),
        9: (("s_efd79c75", "s_5c9098df"), []),
    })),
    # the white one; he has words for everybody in translation only
    "Elder": ("conversation/lifeday04b", {
        1: ("s_5bd07d67", []),
        2: ("s_f0c65663", [("s_8a712dbc", TOLD, 3)]),
        3: ("s_d8cde9a", []),
        4: ("s_b874dc09", [("s_ebbd31aa", HEARD, 6), ("s_6cd2786a", 0, 5)]),
        5: ("s_feeecf48", []),
        6: ("s_af9f8883", [("s_afabf3ac", WHAT, 8), ("s_6cd2786a", 0, 5)]),
        7: ("s_b85028af", []),
        8: ("s_66b5743f", []),
        9: ("s_f0f674e2", [("s_352585ec", ROBE, 10), ("s_52645cdc", GIFT, 8), ("s_6cd2786a", 0, 5)]),
        10: ("s_de3b1306", []),
        11: ("s_fe83540d", []),
    }),
    "Renewal": ("conversation/lifeday04c", both({
        1: (("s_96f85808", "s_98c49a08"), []),
        2: (("s_c1b5914b", "s_f25a4a72"), [("s_b8b7ef2b", 0, 3), ("s_8e0ee46c", 0, 4)]),
        3: (("s_2bd71749", "s_f34ce8c"), [("s_8e0ee46c", 0, 4), ("s_9103b44a", HEARD, 5)]),
        4: (("s_feb80338", "s_efa923bc"), [("s_959f717", 0, 6), ("s_9103b44a", HEARD, 5)]),
        5: (("s_d84630ef", "s_d7baeead"), []),
        6: (("s_23ffb59b", "s_cf3aa2f6"), [("s_9103b44a", HEARD, 5), ("s_bd5e746e", HEARD, 7)]),
        7: (("s_2461fa4f", "s_4f6d5fb7"), []),
        8: (("s_68fe76c6", "s_a60b4b13"), [("s_7a600ade", 0, 2), ("s_554c5307", 0, 9)]),
        9: (("s_a6dbe2f8", "s_1256a081"), []),
        # to somebody of the Empire
        10: (("s_7c4a57ee", "s_801a269f"), [("s_8e0ee46c", 0, 4), ("s_bd5e746e", 0, 2)]),
    })),
    "Remembrance": ("conversation/lifeday04d", both({
        1: (("s_207b1ae7", "s_6cdb10e7"), []),
        2: (("s_d0729692", "s_a1c6d00b"), [("s_dc4149ee", 0, 3)]),
        3: (("s_4ac9d09b", "s_bcbad5b7"), [("s_775904c7", 0, 4), ("s_edb238bc", HEARD, 5)]),
        4: (("s_1ad349e2", "s_b13f8480"), [("s_dc4149ee", HEARD, 6)]),
        5: (("s_be5f7807", "s_9df9f74c"), []),
        6: (("s_e2e3c7bb", "s_e26d0d6"), []),
        7: (("s_aec28b7d", "s_85a86bcd"), [("s_611f31c3", 0, 2), ("s_a2945896", 0, 8)]),
        8: (("s_2b01ac4", "s_fd38d370"), []),
    })),
    "Origins": ("conversation/lifeday04e", both({
        1: (("s_ae4c104", "s_a104d858"), []),
        2: (("s_ac89961b", "s_3c9de914"), [("s_77e48d5b", 0, 3), ("s_533ce9b7", 0, 4)]),
        3: (("s_14a2757a", "s_2110a567"), [("s_533ce9b7", 0, 4), ("s_f9a62733", HEARD, 6)]),
        4: (("s_522fbbf4", "s_467df5bd"), [("s_b84f1c5d", 0, 5), ("s_f9a62733", HEARD, 6)]),
        5: (("s_9cd35fb9", "s_cc720b6"), [("s_f9a62733", HEARD, 6)]),
        6: (("s_27f05082", "s_29cc9282"), []),
        7: (("s_2132a975", "s_187a402b"), [("s_f4a3b496", 0, 2), ("s_9c6c907c", 0, 8)]),
        8: (("s_44e56600", "s_1cb72c3b"), []),
    })),
}
CHOSEN = 4


def main():
    if "--names" in sys.argv:
        names("life_day_sql.py", (("People", "Who celebrates (non_persistent_npcs).", PERSON), ("Talks", "What they say (conversations); a hundred pages further on it is translated.", TALK),
                                  ("Say", "What the answers do.", {k: 300 + v for k, v in SAY.items()}), ("Gifts", "What they give (item_types).", {**ITEM, **ROBES})), "Scripts.Quests.LifeDay")
        return
    print(HEAD)
    insert("life_day_settings", "name, value, source", [(q(n), q(v), "'" + s + "'") for n, v, s in SETTINGS])
    item_types({"Orb": ITEMS["Orb"]}, FIRST_ITEM, described="wearables_detail")
    print("-- pictures are furniture")
    paintings = list(ITEMS.items())[1:]
    insert("item_types", "id, object_string, stf_name, stf_file, stf_detail_name, stf_detail_file, bazaar_category, equipSlots, equipRestrictions, complete, b_isSitable, container",
           [(ITEM[k], q(f"object/{path}.iff"), q(name), q(file), q(detail), q("frn_d"), 8203, "'0'", 0, "'No'", 0, 0) for k, (path, name, file, detail) in paintings])
    attributes("item_family_attribute_defaults", "item_type_id", [(ITEM[k], a, v) for k, (_, name, file, _) in paintings for a, v in (("volume", 1), ("original_name", f"@{file}:{name}"))],
               "family_id, attribute_value, attribute_value_max, attribute_order, attribute_type", "5, v.value, '', IF(a.name = 'volume', 3, 5), 0")
    givers.people([(PERSON[key], givers.CIVILIAN, model, None, 10, givers.CALM, None) for key, (model, _) in PEOPLE.items()])
    givers.attributes("non_persistent_npc_attributes", "npc_id", [(PERSON[key], "base_conversation", TALK[key]) for key in PEOPLE])
    talks(TALKS, TALK, (FIRST_BATCH, FIRST_OPTION), "Life Day", share=False)
    print("-- once in a season: not before half a year is over")
    insert("quest_definitions", "quest_id, name, repeatable, wait_seconds", [(QUEST, "'life_day'", 1, 180 * 86400)])
    insert("quest_rewards", "quest_id, step, place, kind, what, item_family, item_type, amount, one_of, chosen, bundle", [
        *((QUEST, CHOSEN, n, "'item'", "''", 9 if key == "Orb" else 5, ITEM[key], 1, 1, 0, 0) for n, key in enumerate(ITEMS)),
        (QUEST, CHOSEN + 1, 0, "'item'", "''", 7, ROBES["RobeMale"], 1, 0, 0, 0), (QUEST, CHOSEN + 2, 0, "'item'", "''", 7, ROBES["RobeFemale"], 1, 0, 0, 0)])
    zone_script("quests/life_day/life_day.cs", CORELLIA, DATHOMIR, ENDOR, NABOO, TATOOINE, YAVIN)


if __name__ == "__main__":
    main()
