#!/usr/bin/env python3
"""Writes migration 396, the newcomer's helper droid (docs/HELPER_DROID.md), and the numbers that its scripts know things by:

    python3 tools/reference/helper_droid_sql.py > mmoserverdb/migrations/396_helper_droid.sql
    python3 tools/reference/helper_droid_sql.py --names > data/script/quests/helper/names.cs

The tasks, their order and how much of what they ask for are the client's (new_player.stf), and so are the gifts. What they bring: two players' logs (100 credits a task;
60 and 70 experience for a medic's first two, 50 for a scout's camp), players' posts of 2004 (1,500 credits for each further profession); the rest is reconstructed.
"""
import os
import re
import sys

from rooms_sql import item_types, zone_script
from village_sql import insert, names, q

FIRST_ITEM, FIRST_QUEST, FIRST_GIFT = 9941, 12901, 12911

HEAD = """-- The newcomer's helper droid (docs/HELPER_DROID.md), written by tools/reference/helper_droid_sql.py: edit that, not this. A green R2 that gives everybody who begins
-- a few small tasks for each of the six starting professions, what they bring, and its gifts: fireworks, the release for one cloning, the voucher for one ticket, a
-- rented speederbike. Two new kinds of rewards for quests: credits to the bank, and some of a resource.
--
-- Needs migrations 230, 240 and 250, and the ZoneServer of the same day. Safe to run twice; without it no droid comes, and everything else is as before. Whoever is
-- there already, and out of the tutorial, gets one only with the next starting profession he learns.
USE swganh;

CREATE TABLE IF NOT EXISTS helper_settings (
  name VARCHAR(40) NOT NULL,
  value DOUBLE NOT NULL,
  source VARCHAR(255) NOT NULL,
  PRIMARY KEY (name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci COMMENT='the newcomer''s droid: what a server may want otherwise (docs/HELPER_DROID.md)';

CREATE TABLE IF NOT EXISTS helper_droids (
  character_id BIGINT UNSIGNED NOT NULL,
  name VARCHAR(40) NOT NULL DEFAULT '' COMMENT 'empty: he has never had one',
  state ENUM('none', 'here', 'back', 'gone') NOT NULL COMMENT 'here: in his datapad; back: he has destroyed it too early, and it comes again; gone: destroyed for good',
  older TINYINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '1: he was there before the droids',
  greeted TINYINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '1: it has asked him whether he would like to begin',
  played INT UNSIGNED NOT NULL DEFAULT 0 COMMENT 'seconds, since he came to his first planet; no longer counted once they are enough',
  seen_at BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT 'seconds since 1970, as all times here',
  was_out TINYINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '1: it was beside him, and is again after a journey',
  remind_at BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT 'then it asks once more; 0: it doesn''t',
  PRIMARY KEY (character_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci COMMENT='who has had a helper droid, and what has become of it';

ALTER TABLE quest_rewards MODIFY kind ENUM('credits', 'item', 'experience', 'faction', 'badge', 'command', 'bank', 'resource') NOT NULL
  COMMENT 'bank: credits that go there; resource: so much of some that is there now, what = resource_categories.typename';
"""

SETTINGS = [
    ("kills", 10, "client: brawler_quest_06, marksman_quest_05"),
    ("hides", 90, "client: scout_quest_06"),
    ("first_hides", 3, "client: scout_quest_03; as many bones"),
    ("rifles", 5, "client: artisan_quest_05"),
    ("minerals", 8, "client: artisan_quest_02"),
    ("metals", 19, "client: artisan_quest_03"),
    ("listeners", 3, "our own choice, for small servers; 7 in the client's entertainer_quest_06"),
    ("patients", 2, "our own choice, for small servers; 5 in the client's medic_quest_06"),
    ("listen_seconds", 10, "our own choice: who only passes by doesn't count"),
    ("greets_after_seconds", 4, "a player's log of 2004: so long after the control device"),
    ("away_minutes", 10, "our own choice: whoever was away for less has only travelled, or lost his connection, and isn't greeted"),
    ("asks_again_minutes", 10, "reconstructed: 'after a few minutes' (a player's post, 2004)"),
    ("returns_hours", 8, "a player's guide of 2004: destroyed by a character 'less than 8 game hours old' it comes back"),
    ("special_seconds", 120, "our own choice: Berserk and Center of Being count for a kill so long after they were used, in the same fight"),
]

PAPERS = {
    "Cloning": ("tangible/item/new_player/shared_new_player_cloning_coupon", "new_player_cloning_coupon", "new_player", "new_player_cloning_coupon_d", {"no_trade": 1}),
    "Travel": ("tangible/item/new_player/shared_new_player_travel_coupon", "new_player_travel_coupon", "new_player", "new_player_travel_coupon_d", {"no_trade": 1}),
    "Vehicle": ("tangible/item/new_player/shared_new_player_vehicle_coupon", "new_player_vehicle_coupon", "new_player", "new_player_vehicle_coupon_d", {"no_trade": 1}),
}

MELEE = ["combat_meleespecialize_unarmed", "combat_meleespecialize_onehand", "combat_meleespecialize_twohand", "combat_meleespecialize_polearm"]
RANGED = ["combat_rangedspecialize_pistol", "combat_rangedspecialize_carbine", "combat_rangedspecialize_rifle"]
# whoever fights with something else learns to fight
COMBAT, ART = MELEE + RANGED + ["combat_general"], ["dance", "music"]

# The steps are the numbers of the client's texts: the experience's type (several: the script says which) and how much; or the things of which he takes one.
CHOICE, FIRST, NEXT, LAST, CAMP = "choice", 60, 70, 250, 50
PROFESSIONS = {
    "brawler": [(CHOICE, [(10, 2281), (10, 2290), (10, 2276)]), (COMBAT, FIRST), (COMBAT, NEXT), (COMBAT, NEXT), (COMBAT, NEXT), (COMBAT, LAST)],
    "marksman": [(CHOICE, [(10, 2326), (10, 2307), (10, 2344)]), (COMBAT, FIRST), (COMBAT, NEXT), (COMBAT, NEXT), (COMBAT, LAST)],
    "scout": [None, (["scout"], FIRST), (["scout"], NEXT), (["scout"], NEXT), (["camp"], CAMP), (["scout"], LAST)],
    "artisan": [(["resource_harvesting_inorganic"], FIRST), (["resource_harvesting_inorganic"], NEXT), (["resource_harvesting_inorganic"], NEXT),
                (["crafting_general"], NEXT), (["crafting_general"], LAST)],
    "entertainer": [(["dance"], FIRST), (["music"], NEXT), "design", (ART, NEXT), (["entertainer_healing"], NEXT), (ART, LAST)],
    "medic": [None, (["medical"], FIRST), (["medical"], NEXT), (["medical"], NEXT), (["crafting_medicine_general"], NEXT), (["medical"], LAST)],
}
CREDITS, FURTHER = 100, 1500

# Each is a quest of its own with one step: taken when it is owed, done when he has it.
GIFTS = {
    "helper_fireworks": [("item", "", 19, t, 1, 1) for t in range(1754, 1759)],
    "helper_cloning": [("item", "", 9, FIRST_ITEM, 1, 0)],
    "helper_travel": [("item", "", 9, FIRST_ITEM + 1, 1, 0)],
    "helper_vehicle": [("item", "", 9, FIRST_ITEM + 2, 1, 0)],
    "helper_artisan_survey": [("item", "", 1, 7, 1, 0)],
    "helper_artisan_crafting": [("item", "", 3, 12, 1, 0)],
    "helper_scout_crafting": [("item", "", 3, 12, 1, 0)],
    "helper_medic_crafting": [("item", "", 3, 12, 1, 0)],
    "helper_entertainer_horn": [("item", "", 11, 1313, 1, 0)],
    "helper_scout_camp": [("item", "", 25, 1970, 1, 0)],
    "helper_medic_resources": [("resource", "organic", 0, 0, 8, 0), ("resource", "inorganic", 0, 0, 8, 0)],
}


def rewards():
    """quest_id, step, place, kind, what, item_family, item_type, amount, one_of, chosen, bundle"""
    rows = []
    for quest, steps in zip(range(FIRST_QUEST, FIRST_GIFT), PROFESSIONS.values()):
        for step, task in enumerate(steps, 1):
            place = 0

            def add(kind, what, family, item, amount, one_of=0, chosen=0, bundle=0):
                nonlocal place
                rows.append((quest, step, place, q(kind), q(what), family, item, amount, one_of, chosen, bundle))
                place += 1

            if task is None:
                continue
            if task == "design":
                # or nothing, for those who have nothing to style
                add("bank", "", 0, 0, CREDITS, 1, 1, 1)
                add("experience", "imagedesigner", 0, 0, NEXT, 1, 1, 1)
                add("bank", "", 0, 0, 0, 1, 1)
                continue
            what, amount = task
            if what == CHOICE:
                for family, item in amount:
                    add("item", "", family, item, 1, 1, 1)
                continue
            if step == len(steps):
                add("bank", "", 0, 0, CREDITS, 1, 1)
                add("bank", "", 0, 0, FURTHER, 1, 1)
            else:
                add("bank", "", 0, 0, CREDITS)
            for kind in what:
                add("experience", kind, 0, 0, amount, *((2, 1) if len(what) > 1 else ()))
    for quest, things in enumerate(GIFTS.values(), FIRST_GIFT):
        for place, (kind, what, family, item, amount, one_of) in enumerate(things):
            rows.append((quest, 1, place, q(kind), q(what), family, item, amount, one_of, 0, 0))
    return rows


def function(name):
    """One of the database's functions, as its own file has it."""
    path = os.path.join(os.path.dirname(os.path.abspath(__file__)), "../../mmoserverdb/swganh/functions", name + ".sql")
    with open(path, encoding="utf-8") as file:
        return re.search(r"DROP FUNCTION IF EXISTS.*?\nDELIMITER ;\n", file.read(), re.S).group(0)


def main():
    if "--names" in sys.argv:
        names("helper_droid_sql.py", (("Papers", "What it gives (item_types); the zone knows their numbers as well (NewcomerPapers.h).", {k: FIRST_ITEM + n for n, k in enumerate(PAPERS)}),), "Scripts.Quests.Helper")
        return
    print(HEAD)
    insert("helper_settings", "name, value, source", [(q(n), v, q(s)) for n, v, s in SETTINGS])
    item_types(PAPERS, FIRST_ITEM, described="new_player")
    insert("quest_definitions", "quest_id, name, repeatable, wait_seconds",
           [*[(FIRST_QUEST + n, q("helper_" + name), 0, 0) for n, name in enumerate(PROFESSIONS)], *[(FIRST_GIFT + n, q(name), 0, 0) for n, name in enumerate(GIFTS)]],
           "the tasks of each profession, one step each, and each gift: given once in a life")
    insert("quest_rewards", "quest_id, step, place, kind, what, item_family, item_type, amount, one_of, chosen, bundle", rewards(),
           "100 credits a task, and the last one of each profession but the first 1,500")
    print("-- Those who were there before the droids: they have played long enough to send one away for good. Once only, or the newcomers since would be among them.")
    print("INSERT IGNORE INTO helper_droids (character_id, state, older, greeted, played)\n  SELECT c.id, 'none', 1, 0, 28800 FROM characters c"
          " WHERE c.planet_id != 41 AND NOT EXISTS (SELECT 1 FROM config_zone_scripts s WHERE s.file = 'script/quests/helper/helper.cs');\n")
    print("-- where it can be, and where one only passes through")
    zone_script("quests/helper/helper.cs", *range(10), 10, 12, 13, 14, 18, 19, 20, 22, 24, 31, 42)
    print("-- Credits to the bank and resources as rewards (docs/QUESTS.md), and the paper for a vehicle.")
    for name in ("sf_QuestStep", "sf_RentalCreate"):
        print(function(name))


if __name__ == "__main__":
    main()
