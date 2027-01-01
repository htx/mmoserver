#!/usr/bin/env python3
"""Writes migration 400, the elections of Bestine (docs/BESTINE.md), and the numbers that their script knows talks, answers and things by:

    python3 tools/reference/bestine_election_sql.py > mmoserverdb/migrations/400_bestine_election.sql
    python3 tools/reference/bestine_election_sql.py --names > data/script/quests/bestine/election_names.cs

What people say is the client's (keys only, bestine_election_talks.py). Nearly all of them stood in Bestine before, without a word.
"""
import sys

import bestine_election_talks as talk
from bestine_sql import FIRST_BATCH as CURATOR_BATCH, TALK as MUSEUM
from loot_schematics_sql import defaults
from rooms_sql import item_types, zone_script
from knights_sql import armor
from village_sql import FIRST_EVENT, attributes, camel, insert, names, people, person, q, talks

FIRST_NPC, FIRST_CONVERSATION, FIRST_OPTION, FIRST_BATCH, FIRST_ITEM = 47513196005, 3031, 460201, 314101, 9991
FIRST_TEMPLATE, FIRST_RULE = 25651, 3871
SCRIPTED, TATOOINE, VISALIS_OFFICE, TRENWELL_OFFICE = 13, 8, 926480, 926483
CURATOR_OPTION, CURATOR_PAGE_BATCH = 460801, 314401

SETTINGS = [
    ("election_seconds", 7 * 86400, "7 days: the game''s wiki, for the time before the NGE"),
    ("pause_seconds", 17 * 86400, "about 24 days from one to the next: the same"),
    ("tusken_seconds", 6 * 3600, "until the Tuskens'' leaders are back: our own choice; the original had them twice after a restart"),
    ("trooper_seconds", 300, "until one of the additional troopers is back: as the garrisons"),
    ("merchant_here_seconds", 1800, "how long the merchant for stones stays (not there from time to time: a players'' guide); the time is our own choice"),
    ("merchant_gone_seconds", 1800, "and how long he is away: the same"),
]

LOOT_PLACE = "tangible/loot/quest/shared_"
THINGS = {
    "VisalisDisk": "victor_campaign_disk", "TrenwellDisk": "sean_campaign_disk",
    "Testimony": "victor_questp_testimony", "Receipt": "victor_questp_receipt", "JobRegistry": "victor_questp_jregistry",
    "SealedDocument": "victor_questn_dseal", "HitList": "victor_questn_hlist", "Journal": "victor_questn_journal",
    "CuratorsTestimony": "sean_questp_ctestimony", "HousemaidsTestimony": "sean_questp_htestimony", "MerchantsDisk": "sean_questp_mdisk",
    "GradedPapers": "sean_questn_gpapers", "AccountantsLog": "sean_questn_alog", "TerminalDisk": "sean_questn_tdisk",
}
ITEM = {key: FIRST_ITEM + n for n, key in enumerate(THINGS)}
PAINTING = FIRST_ITEM + len(THINGS)
# what the hunt and the wreck are about, and what one gets for them
FINDS = {"TuskenHead": "tusken_head", "SmoothStone": "smooth_stone", "CarvedStone": "carved_stone", "HistoryDisk": "sean_history_disk"}
FIND = {key: PAINTING + 1 + n for n, key in enumerate(FINDS)}
STAR_PAINTING = PAINTING + 1 + len(FINDS)
PICTURES = {PAINTING: "bestine_quest_painting", STAR_PAINTING: "bestine_history_quest_painting"}
GIFT = {"Rifle": 2767, "Carbine": 2748, "ChestPlate": 654, "Grenade": 2317, "StarPainting": STAR_PAINTING}
REWARD = {"Banner": 304, "Necklace": 1241, "Painting": PAINTING, "Rug": 450, "Statue": 211, "Sword": 2650}
TALK = {name: FIRST_CONVERSATION + n for n, name in enumerate(talk.TALKS)}
ASK = {"Joins": talk.JOINS, "Seeks": talk.SEEKS, "Shows": talk.SHOWS, "Gives": talk.GIVES, "Pays": talk.PAYS, "Votes": talk.VOTES, "Confirms": talk.CONFIRMS, "Winner": talk.WINNER, "When": talk.WHEN,
       "Reward": talk.REWARD, "InOffice": talk.IN_OFFICE,
       "Work": talk.ASKS_WORK, "Hunts": talk.HUNTS, "Hunting": talk.HUNTING, "Killed": talk.KILLED, "Quits": talk.QUITS, "Stones": talk.STONES, "Plans": talk.PLANS, "Digs": talk.DIGS,
       "Searches": talk.SEARCHES, "Found": talk.FOUND, "Hands": talk.HANDS, "Disposes": talk.DISPOSES, "Destroyed": talk.DESTROYED, "Paid": talk.PAID, "Returns": talk.RETURNS,
       "HandsOver": talk.HANDS_OVER, "Sells": talk.SELLS, "AnyStone": talk.ANY_STONE, "Smooth": talk.SMOOTH, "Carved": talk.CARVED, "GivesSmooth": talk.GIVES_SMOOTH, "GivesCarved": talk.GIVES_CARVED,
       "CuratorAsked": talk.CURATOR_ASKED, "CuratorGives": talk.CURATOR_GIVES, "CuratorReturns": talk.CURATOR_RETURNS}

# They stand where they belong already (persistent_npcs).
STANDING = {
    47513075835: "VISALIS", 47513075839: "ARYON", 47513076205: "SLUMS", 47513075809: "HOSPITAL", 47513076141: "CANTINA", 47513075865: "SOLDIER", 47513076055: "HOUSEMAID", 47513075911: "MARKET",
    47513076079: "TEACHER", 47513075813: "RUMOR02", 47513075811: "RUMOR03", 47513075925: "RUMOR04", 47513075951: "RUMOR05", 47513075963: "RUMOR06", 47513075939: "RUMOR07", 47513076179: "RUMOR08",
    47513076173: "RUMOR09", 47513076233: "RUMOR10", 47513076229: "RUMOR11", 47513075807: "RUMOR12", 47513075867: "CAPITOL01", 47513075861: "CAPITOL02", 47513075863: "CAPITOL03", 47513075841: "CAPITOL04",
    47513076195: "CONTACT", 47513075871: "INFORMANT",
}
# Who was missing: model, first name, last name, the species' name, talk, room, place, which way (sine and cosine of half the angle).
NEW = [
    ("sean_trenwell", "Sean", "Trenwell", "human_base_male", "TRENWELL", TRENWELL_OFFICE, (19.9, 3.22, -35.4), (0, 1)),
    ("keanna_likyna", "Keanna", "Li''kyna", "human_base_female", "KEANNA", VISALIS_OFFICE, (-17.0, 3.22, 26.4), (-0.9239, 0.3827)),
    ("indigo_siyan", "Indigo", "Siyan", "twilek_base_female", "INDIGO", TRENWELL_OFFICE, (25.9, 3.22, -35.0), (-0.3827, 0.9239)),
]



def tusken(name, level, hit, damage, xp, ham, resists, attacks):
    return dict(model="object/mobile/shared_tusken_raider.iff", name=name, talk="", level=level, ham=ham, more={
        "creature_damage_min": damage[0], "creature_damage_max": damage[1], "creature_tohit": hit, "creature_xp": xp, "creature_social_group": "Tusken Raider", "creature_group_assist": 1, "Pack": 1,
        "creature_is_aggressive": 1, "killer": 1, "creature_attack_range": 16, "creature_weapon": "object/weapon/ranged/rifle/shared_rifle_tusken.iff", "creature_damage_max_range": 64, "creature_humanoid": 1,
        "armor_rating": "Heavy", **armor(resists), **{f"spec_atk_{n}": attack for n, attack in enumerate(attacks, 1)}})


# The swganh wiki's pages of the three. It has no number for how often they hit that ours could use: that of our others of their strength. An "area" attack is here one against the one he fights.
PEOPLE = {
    "Executioner": tusken("tusken_executioner", 263, 90, (1645, 3000), 25167, (261000, 320000), "+45 +35 +20 +30 +80 +100 +85 - +80", ("Stun Attack", "Knockdown Attack")),
    "WitchDoctor": tusken("tusken_witch_doctor", 202, 85, (1145, 2000), 19201, (160000, 195000), "+45 +35 +10 +30 +85 +100 +85 - +80", ("Stun Attack", "Strong Poison")),
    "Observer": tusken("tusken_observer", 227, 85, (1270, 2250), 21630, (208000, 254000), "+45 +35 10 +30 +85 +100 +85 - +80", ("Stun Attack", "Posture Down Attack")),
    "Historian": person("seans_historian", "human_base_female", "HISTORIAN"),
    "Merchant": person("commoner_tatooine_bith_male_03", "merchant", "MERCHANT"),
}
PEOPLE["Historian"]["file"] = "npc_name"
TEMPLATE = {key: FIRST_TEMPLATE + n for n, key in enumerate(PEOPLE)}
# of the garrisons (migration 107)
TROOPER = {"Trooper": 12238, "Rifleman": 12235, "Leader": 12234}
# pool: what is in it, its family; who has it; how often, and where that is from
LOOT = [
    ("tusken_smooth_stone", FIND["SmoothStone"], 9, ("tusken_witch_doctor", "tusken_executioner"), 0.1, "players'' guides of 2005 and 2006: not every time, maybe once in ten"),
    ("tusken_carved_stone", FIND["CarvedStone"], 9, ("tusken_observer", "tusken_executioner"), 0.1, "the same"),
    ("tusken_black_gaderiffi", 2627, 10, ("tusken_executioner", "tusken_witch_doctor", "tusken_observer"), 0.1, "the same: on occasion; the chance: our own choice"),
]

HEAD = """-- The elections of Bestine (docs/BESTINE.md), written by tools/reference/bestine_election_sql.py: edit that, not this. The candidates, their secretaries, the governor, the
-- witnesses and the talk of the town (keys of the client's texts), what speaks for and against the two, the rewards, and where the elections are kept. And what the winner brings
-- with him: the hunt for the Tuskens' leaders, the wreck of the Red-Sin Valon, the merchant for stones.
-- data/script/quests/bestine does the rest.
--
-- Needs migration 398. Safe to run twice; without it there is no election, and these people have nothing to say.
USE swganh;

CREATE TABLE IF NOT EXISTS election_settings (
  name VARCHAR(40) NOT NULL,
  value DOUBLE NOT NULL,
  source VARCHAR(255) NOT NULL,
  PRIMARY KEY (name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;

CREATE TABLE IF NOT EXISTS bestine_elections (
  id INT(10) UNSIGNED NOT NULL,
  begins BIGINT(20) NOT NULL COMMENT 'seconds since 1970',
  winner TINYINT(3) UNSIGNED NOT NULL DEFAULT 0 COMMENT '0: not over yet, 1: Victor Visalis, 2: Sean Trenwell; in office until the next one is over',
  PRIMARY KEY (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;

CREATE TABLE IF NOT EXISTS bestine_voters (
  election INT(10) UNSIGNED NOT NULL,
  character_id BIGINT(20) UNSIGNED NOT NULL,
  joined TINYINT(3) UNSIGNED NOT NULL DEFAULT 0 COMMENT 'whose campaign',
  seeks TINYINT(3) UNSIGNED NOT NULL DEFAULT 0 COMMENT 'to whom he wants to go over, with something against the other one',
  vote TINYINT(3) UNSIGNED NOT NULL DEFAULT 0,
  rewarded TINYINT(1) UNSIGNED NOT NULL DEFAULT 0,
  PRIMARY KEY (election, character_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;

CREATE TABLE IF NOT EXISTS bestine_errands (
  character_id BIGINT(20) UNSIGNED NOT NULL,
  hunt TINYINT(3) UNSIGNED NOT NULL DEFAULT 0 COMMENT 'for Visalis: 1 after the Executioner, 2 rewarded',
  search TINYINT(3) UNSIGNED NOT NULL DEFAULT 0 COMMENT 'for Trenwell: 1 looks for the disk, 2 his historian has seen it, 3 he has, 4 it is destroyed, 5 rewarded, 6 sold to the Hutts',
  sold_in INT(10) UNSIGNED NOT NULL DEFAULT 0 COMMENT 'the election after which Trenwell was in office then: until the next one is over he speaks to him no more',
  PRIMARY KEY (character_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;
"""


def main():
    if "--names" in sys.argv:
        names("bestine_election_sql.py", (("Voices", "Their talks (conversations).", camel(TALK)), ("Ask", "What the answers do.", {k: FIRST_EVENT + v for k, v in ASK.items()}),
                                          ("Evidence", "What speaks for and against the two, and the disks of their campaigns (item_types).", ITEM),
                                          ("Reward", "What they thank people with (item_types).", REWARD),
                                          ("Folk", "Who comes with the one in office, and the Tuskens' leaders (non_persistent_npcs).", {**TEMPLATE, **TROOPER}),
                                          ("Find", "What is found at Fort Tusken and in the wreck (item_types).", FIND), ("Gift", "What one gets for it (item_types).", GIFT)), "Scripts.Quests.Bestine")
        return
    print(HEAD)
    print("INSERT IGNORE INTO election_settings (name, value, source) VALUES\n" + ",\n".join(f"  ('{n}', {v}, '{s}')" for n, v, s in SETTINGS) + ";\n")

    columns = "id, parentId, family, type, firstName, lastName, posture, moodId, state, cl, faction, oX, oY, oZ, oW, x, y, z, planet_id, stf_variable_id, stf_file_id, scale"
    insert("persistent_npcs", columns, [
        (FIRST_NPC + 2 * n, room, SCRIPTED, q(f"object/mobile/shared_dressed_{model}.iff"), f"'{first}'", f"'{last}'", 0, 0, 0, 1, 1, 0, way[0], 0, way[1], *at, TATOOINE, q(species), q("npc_name"), 1)
        for n, (model, first, last, species, _, room, at, way) in enumerate(NEW)], "who was missing in the two offices of the capitol (places: the game's wiki, and the furniture that the client has there)")
    print("-- the others stand where they belong")
    print(f"UPDATE persistent_npcs SET family = {SCRIPTED} WHERE id IN ({', '.join(map(str, STANDING))});\n")
    attributes("persistent_npc_attributes", "npc_id", [(i, "base_conversation", TALK[t]) for i, t in [*((FIRST_NPC + 2 * n, who[4]) for n, who in enumerate(NEW)), *STANDING.items()]], "value, `order`", "v.value, 0")
    talks(talk.TALKS, TALK, (FIRST_BATCH, FIRST_OPTION), "the elections of Bestine", share=False)

    people(PEOPLE, TEMPLATE, TALK)
    insert("loot_pool_items", "pool, item_type_id, item_family, weight", [(q(pool), item, family, 1) for pool, item, family, *_ in LOOT], "what the Tuskens' leaders carry; the head is the script's")
    insert("loot_rules", "id, pool, npc_match, chance_first, chance_more, max_items, exceptional, legendary, mods, social_group, level_from, level_to, source",
           [(FIRST_RULE + n, q(pool), q(who), chance, 0, 1, "NULL", "NULL", 0, "''", 0, 65535, f"'{source}'")
            for n, (pool, who, chance, source) in enumerate((pool, who, chance, source) for pool, _, _, all_of_them, chance, source in LOOT for who in all_of_them)])

    insert("junk_items", "item_type_id, buyer, price, only_looted, name", [(2627, "'arms'", 90, 1, "'Black Metal Gaderiffi Baton'")],
           "the dealers in arms pay for it what they do for a plain one")

    # The curator: pages of his own, and answers on the two that he begins with (bestine_sql.py).
    options, batches, pages, option, batch = [], [], [], CURATOR_OPTION, CURATOR_PAGE_BATCH
    for key, event, to in talk.CURATOR_ANSWERS:
        options.append((option, "''", q(talk.CURATOR_FILE), q(key), FIRST_EVENT + event, to))
        batches += [(CURATOR_BATCH, option), (CURATOR_BATCH + 1, option)]
        option += 1
    for number, (text, answers) in talk.CURATOR_PAGES.items():
        for key, event, to in answers:
            options.append((option, "''", q(talk.CURATOR_FILE), q(key), FIRST_EVENT + event if event else 0, to))
            batches.append((batch, option))
            option += 1
        pages.append((MUSEUM["CURATOR"], number, "''", q(talk.CURATOR_FILE), q(text), batch if answers else 0, 0))
        batch += bool(answers)
    insert("conversation_options", "id, customText, stf_file, stf_variable, event, pageLink", options, "the museum's curator speaks for Trenwell")
    insert("conversation_option_batches", "id, option_id", batches)
    insert("conversation_pages", "conversation_id, page, customText, stfFile, stfVariable, option_batch, animation", pages)

    item_types({k: (LOOT_PLACE + name, name, "item_n", name) for k, name in THINGS.items()}, FIRST_ITEM)
    item_types({k: (LOOT_PLACE + name, name, "item_n", name) for k, name in FINDS.items()}, PAINTING + 1)
    insert("item_types", "id, object_string, stf_name, stf_file, stf_detail_name, stf_detail_file, bazaar_category, equipSlots, equipRestrictions, complete, b_isSitable, container",
           [(i, q(f"object/tangible/painting/shared_{name}.iff"), q(name), q("frn_n"), q(name), q("frn_d"), 8203, "'0'", 0, "'No'", 0, 0) for i, name in PICTURES.items()], "the two paintings")
    plate = "object/tangible/wearables/armor/marauder/shared_armor_marauder_s02_chest_plate_quest.iff"
    defaults("The paintings; the badge and the breastplate in one piece. The plate is no armor: everybody can wear it (players' guide, 2006).", [
        *((5, f"object/tangible/painting/shared_{name}.iff", a, v) for name in PICTURES.values() for a, v in (("volume", "1"), ("original_name", "@frn_n:" + name))),
        (7, "object/tangible/wearables/necklace/shared_bestine_quest_badge.iff", "condition", "100/100"), (7, plate, "condition", "1000/1000"), (7, plate, "sockets", "0"),
        *((7, plate, f"cat_armor_encumbrance.armor_{pool}_encumbrance", "0") for pool in ("health", "action", "mind"))])
    print("-- Three weapons had no values, and no source has any: the sword those of a plain one, the rifle those of a Tusken's (\"a direct copy of the Tusken Rifle\": the client), the gaderiffi the same.")
    for item, like in ((2650, "melee/sword/shared_sword_01"), (2767, "ranged/rifle/shared_rifle_tusken"), (2627, "melee/baton/shared_baton_gaderiffi")):
        print(f"""INSERT INTO item_family_attribute_defaults (family_id, item_type_id, attribute_id, attribute_value, attribute_value_max, attribute_order, attribute_type)
  SELECT o.family_id, {item}, o.attribute_id, o.attribute_value, o.attribute_value_max, o.attribute_order, o.attribute_type
    FROM item_family_attribute_defaults o INNER JOIN item_types i ON (i.id = o.item_type_id AND i.object_string = 'object/weapon/{like}.iff') WHERE o.family_id = 10
  ON DUPLICATE KEY UPDATE attribute_value = IF(item_family_attribute_defaults.attribute_value IN ('', '-', '###/###'), VALUES(attribute_value), item_family_attribute_defaults.attribute_value);""")
    print("""-- "Lithitanium Carbine: Energy, Light", and the rifle as well (players' list of all weapons, 2004)
UPDATE item_family_attribute_defaults d INNER JOIN attributes a ON (a.id = d.attribute_id AND a.name = 'cat_wpn_damage.wpn_damage_type')
  SET d.attribute_value = 'Energy' WHERE d.family_id = 10 AND d.item_type_id IN (2748, 2767);
""")
    print("-- the breastplate and the rifle had names that the client hasn't got, or another rifle's")
    print("UPDATE item_types SET stf_name = 'armor_marauder_s02_chest_plate' WHERE id = 654 AND stf_name = 'armor_marauder_s02_chest_plate_quest';")
    print("UPDATE item_family_attribute_defaults d INNER JOIN attributes a ON (a.id = d.attribute_id AND a.name = 'original_name') SET d.attribute_value = '@weapon_name:rifle_victor_tusken'"
          " WHERE d.item_type_id = 2767;\n")
    print("-- as in the capitol: the broken terminal in the wreck")
    print("DELETE FROM terminals WHERE id = 3195507 AND parent_id = 0;\n")
    print("-- The terminals and desks of the two offices stood there without doing anything; the script puts up those that do, under the numbers that the client knows.")
    print("DELETE FROM items WHERE id IN (5565562, 5565565) AND parent_id IN (926480, 926483);\nDELETE FROM terminals WHERE id IN (5565563, 5565564) AND parent_id IN (926480, 926483);\n")
    zone_script("quests/bestine/elections.cs", TATOOINE)


if __name__ == "__main__":
    main()
