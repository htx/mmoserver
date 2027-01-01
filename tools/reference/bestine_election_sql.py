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
from village_sql import FIRST_EVENT, attributes, camel, insert, names, q, talks

FIRST_NPC, FIRST_CONVERSATION, FIRST_OPTION, FIRST_BATCH, FIRST_ITEM = 47513196005, 3031, 460201, 314101, 9991
SCRIPTED, TATOOINE, VISALIS_OFFICE, TRENWELL_OFFICE = 13, 8, 926480, 926483
CURATOR_OPTION, CURATOR_PAGE_BATCH = 460801, 314401

SETTINGS = [
    ("election_seconds", 7 * 86400, "7 days: the game''s wiki, for the time before the NGE"),
    ("pause_seconds", 17 * 86400, "about 24 days from one to the next: the same"),
]

LOOT = "tangible/loot/quest/shared_"
THINGS = {
    "VisalisDisk": "victor_campaign_disk", "TrenwellDisk": "sean_campaign_disk",
    "Testimony": "victor_questp_testimony", "Receipt": "victor_questp_receipt", "JobRegistry": "victor_questp_jregistry",
    "SealedDocument": "victor_questn_dseal", "HitList": "victor_questn_hlist", "Journal": "victor_questn_journal",
    "CuratorsTestimony": "sean_questp_ctestimony", "HousemaidsTestimony": "sean_questp_htestimony", "MerchantsDisk": "sean_questp_mdisk",
    "GradedPapers": "sean_questn_gpapers", "AccountantsLog": "sean_questn_alog", "TerminalDisk": "sean_questn_tdisk",
}
ITEM = {key: FIRST_ITEM + n for n, key in enumerate(THINGS)}
PAINTING = FIRST_ITEM + len(THINGS)
REWARD = {"Banner": 304, "Necklace": 1241, "Painting": PAINTING, "Rug": 450, "Statue": 211, "Sword": 2650}
TALK = {name: FIRST_CONVERSATION + n for n, name in enumerate(talk.TALKS)}
ASK = {"Joins": talk.JOINS, "Seeks": talk.SEEKS, "Shows": talk.SHOWS, "Gives": talk.GIVES, "Pays": talk.PAYS, "Votes": talk.VOTES, "Confirms": talk.CONFIRMS, "Winner": talk.WINNER, "When": talk.WHEN,
       "Reward": talk.REWARD, "InOffice": talk.IN_OFFICE, "CuratorAsked": talk.CURATOR_ASKED, "CuratorGives": talk.CURATOR_GIVES, "CuratorReturns": talk.CURATOR_RETURNS}

# They stand where they belong already (persistent_npcs).
STANDING = {
    47513075835: "VISALIS", 47513075839: "ARYON", 47513076205: "SLUMS", 47513075809: "HOSPITAL", 47513076141: "CANTINA", 47513075865: "SOLDIER", 47513076055: "HOUSEMAID", 47513075911: "MARKET",
    47513076079: "TEACHER", 47513075813: "RUMOR02", 47513075811: "RUMOR03", 47513075925: "RUMOR04", 47513075951: "RUMOR05", 47513075963: "RUMOR06", 47513075939: "RUMOR07", 47513076179: "RUMOR08",
    47513076173: "RUMOR09", 47513076233: "RUMOR10", 47513076229: "RUMOR11", 47513075807: "RUMOR12", 47513075867: "CAPITOL01", 47513075861: "CAPITOL02", 47513075863: "CAPITOL03", 47513075841: "CAPITOL04",
}
# Who was missing: model, first name, last name, the species' name, talk, room, place, which way (sine and cosine of half the angle).
NEW = [
    ("sean_trenwell", "Sean", "Trenwell", "human_base_male", "TRENWELL", TRENWELL_OFFICE, (19.9, 3.22, -35.4), (0, 1)),
    ("keanna_likyna", "Keanna", "Li''kyna", "human_base_female", "KEANNA", VISALIS_OFFICE, (-17.0, 3.22, 26.4), (-0.9239, 0.3827)),
    ("indigo_siyan", "Indigo", "Siyan", "twilek_base_female", "INDIGO", TRENWELL_OFFICE, (25.9, 3.22, -35.0), (-0.3827, 0.9239)),
]

HEAD = """-- The elections of Bestine (docs/BESTINE.md), written by tools/reference/bestine_election_sql.py: edit that, not this. The candidates, their secretaries, the governor, the
-- witnesses and the talk of the town (keys of the client's texts), what speaks for and against the two, the rewards, and where the elections are kept.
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
"""


def main():
    if "--names" in sys.argv:
        names("bestine_election_sql.py", (("Voices", "Their talks (conversations).", camel(TALK)), ("Ask", "What the answers do.", {k: FIRST_EVENT + v for k, v in ASK.items()}),
                                          ("Evidence", "What speaks for and against the two, and the disks of their campaigns (item_types).", ITEM),
                                          ("Reward", "What they thank people with (item_types).", REWARD)), "Scripts.Quests.Bestine")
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

    item_types({k: (LOOT + name, name, "item_n", name) for k, name in THINGS.items()}, FIRST_ITEM)
    painting = "object/tangible/painting/shared_bestine_quest_painting.iff"
    insert("item_types", "id, object_string, stf_name, stf_file, stf_detail_name, stf_detail_file, bazaar_category, equipSlots, equipRestrictions, complete, b_isSitable, container",
           [(PAINTING, q(painting), q("bestine_quest_painting"), q("frn_n"), q("bestine_quest_painting"), q("frn_d"), 8203, "'0'", 0, "'No'", 0, 0)], "the rare painting")
    defaults("The painting, and the badge in one piece.", [(5, painting, "volume", "1"), (5, painting, "original_name", "@frn_n:bestine_quest_painting"),
                                                          (7, "object/tangible/wearables/necklace/shared_bestine_quest_badge.iff", "condition", "100/100")])
    print("""-- The sword had no values. No source has any: those of the plain sword.
UPDATE item_family_attribute_defaults d INNER JOIN item_family_attribute_defaults o ON (o.family_id = d.family_id AND o.attribute_id = d.attribute_id)
    INNER JOIN item_types i ON (i.id = o.item_type_id AND i.object_string = 'object/weapon/melee/sword/shared_sword_01.iff')
  SET d.attribute_value = o.attribute_value WHERE d.family_id = 10 AND d.item_type_id = 2650 AND d.attribute_value = '-';
""")
    print("-- The terminals and desks of the two offices stood there without doing anything; the script puts up those that do, under the numbers that the client knows.")
    print("DELETE FROM items WHERE id IN (5565562, 5565565) AND parent_id IN (926480, 926483);\nDELETE FROM terminals WHERE id IN (5565563, 5565564) AND parent_id IN (926480, 926483);\n")
    zone_script("quests/bestine/elections.cs", TATOOINE)


if __name__ == "__main__":
    main()
