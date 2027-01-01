#!/usr/bin/env python3
"""Writes migration 398, the museum of Bestine (docs/BESTINE.md), and the numbers that its script knows talks and answers by:

    python3 tools/reference/bestine_sql.py > mmoserverdb/migrations/398_bestine_museum.sql
    python3 tools/reference/bestine_sql.py --names > data/script/quests/bestine/names.cs

What people say is the client's (keys only, bestine_talks.py). The pictures: bestine_paintings.csv; slots, complexity and experience are the client's
(object/draft_schematic/furniture/bestine), what goes into them the swganh wiki's.
"""
import csv
import os
import sys

import bestine_talks
from loot_schematics_sql import MODS, crc, defaults, shared
from rooms_sql import zone_script
from village_sql import FIRST_EVENT, attributes, camel, insert, names, q, talks

FIRST_NPC, FIRST_CONVERSATION, FIRST_OPTION, FIRST_BATCH = 47513196001, 3021, 460001, 314001
FIRST_ITEM, FIRST_PICTURE, FIRST_DRAFT, FIRST_LIST, FIRST_SLOT, GROUP = 9961, 9976, 1901, 20701, 30701, 275
SCRIPTED, TATOOINE, OFFICE = 13, 8, 1028172
SKILL, USES = "crafting_architect_production_03", 2
INGREDIENTS = "craft_furniture_ingredients_n"

SETTINGS = [
    ("contest_seconds", 15 * 86400, "15 days: the curator says so"),
    ("pause_seconds", 15 * 86400, "15 days: the curator says so"),
    ("schematic_price", 48000, "the curator says so"),
]

# They stand there already (persistent_npcs) and have had nothing to say; by the number of the artist.
STANDING = {47513076513: "VANVI", 47513078363: "KOLKA", 47513077333: "GIAAL", 47513076819: "KAHFR", 47513077073: "BOULO"}
TALK = {name: FIRST_CONVERSATION + n for n, name in enumerate(bestine_talks.TALKS)}
SAY = {"Joins": bestine_talks.JOINS, "Chooses": bestine_talks.CHOOSES, "Voted": bestine_talks.VOTED, "Helps": bestine_talks.HELPS, "AsksTime": bestine_talks.ASKS_TIME,
       "Buys": bestine_talks.BUYS, "AsksArtist": bestine_talks.ASKS_ARTIST, "Where": bestine_talks.WHERE, "Chose": bestine_talks.CHOSE}

HEAD = """-- The museum of Bestine and its contests (docs/BESTINE.md), written by tools/reference/bestine_sql.py: edit that, not this. The curator and the sixth artist, what
-- they all say (keys of the client's texts), the fifteen pictures with their schematics, and where the contests are kept. data/script/quests/bestine does the rest.
--
-- Needs migrations 230, 243 and 367. Safe to run twice; without it there is no curator, and the artists have nothing to say.
USE swganh;

CREATE TABLE IF NOT EXISTS museum_settings (
  name VARCHAR(40) NOT NULL,
  value DOUBLE NOT NULL,
  source VARCHAR(255) NOT NULL,
  PRIMARY KEY (name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;

CREATE TABLE IF NOT EXISTS museum_paintings (
  painting VARCHAR(40) NOT NULL COMMENT 'object/tangible/painting/shared_painting_bestine_...',
  artist TINYINT(3) UNSIGNED NOT NULL COMMENT 'mob/creature_names bestine_artist0...',
  schematic_item INT(11) UNSIGNED NOT NULL COMMENT 'what the curator sells for it (item_types)',
  PRIMARY KEY (painting)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;

CREATE TABLE IF NOT EXISTS museum_contests (
  id INT(10) UNSIGNED NOT NULL,
  begins BIGINT(20) NOT NULL COMMENT 'seconds since 1970',
  artists VARCHAR(20) NOT NULL COMMENT 'who takes part, with spaces',
  winner TINYINT(3) UNSIGNED NOT NULL DEFAULT 0 COMMENT '0: not over yet',
  painting VARCHAR(40) NOT NULL DEFAULT '' COMMENT 'hangs there from its end to that of the next one',
  PRIMARY KEY (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;

CREATE TABLE IF NOT EXISTS museum_visitors (
  contest INT(10) UNSIGNED NOT NULL,
  character_id BIGINT(20) UNSIGNED NOT NULL,
  seen SMALLINT(5) UNSIGNED NOT NULL COMMENT 'the artists he has asked about their work, a bit each',
  artist TINYINT(3) UNSIGNED NOT NULL DEFAULT 0 COMMENT 'whom he has chosen; 0: nobody yet',
  PRIMARY KEY (contest, character_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;
"""


def main():
    if "--names" in sys.argv:
        names("bestine_sql.py", (("Talks", "Their talks (conversations).", camel(TALK)), ("Say", "What the answers do; to Where and Chose the number of an artist is added.", {k: FIRST_EVENT + v for k, v in SAY.items()})),
              "Scripts.Quests.Bestine")
        return
    with open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "bestine_paintings.csv"), encoding="utf-8") as lines:
        paintings = list(csv.DictReader(lines))
    for n, p in enumerate(paintings):
        p.update(item=FIRST_ITEM + n, picture=FIRST_PICTURE + n, draft=FIRST_DRAFT + n, string=f"object/draft_schematic/furniture/bestine/painting_bestine_{p['painting']}.iff",
                 crc=crc(f"object/draft_schematic/furniture/bestine/shared_painting_bestine_{p['painting']}.iff"),
                 taught=shared(f"tangible/loot/bestine/bestine_painting_schematic_{p['schematic']}"), made=shared(f"tangible/painting/painting_bestine_{p['painting']}"))

    print(HEAD)
    insert("museum_settings", "name, value, source", [(q(n), v, q(s)) for n, v, s in SETTINGS])
    insert("museum_paintings", "painting, artist, schematic_item", [(q(p["painting"]), p["artist"], p["item"]) for p in paintings])

    columns = "id, parentId, family, type, firstName, lastName, posture, moodId, state, cl, faction, oX, oY, oZ, oW, x, y, z, planet_id, stf_variable_id, stf_file_id, scale"
    insert("persistent_npcs", columns, [
        (FIRST_NPC, OFFICE, SCRIPTED, q("object/mobile/shared_dressed_tatooine_lilas_dinhint.iff"), q("Lilas"), q("Dinhint"), 0, 0, 0, 1, 1, 0, -0.7071, 0, 0.7071, 22.8, 0.2, 0.3, TATOOINE,
         q("human_base_male"), q("npc_name"), 1),
        (FIRST_NPC + 2, 0, SCRIPTED, q("object/mobile/shared_dressed_bestine_artist05.iff"), "NULL", "NULL", 0, 0, 0, 1, 1, 0, 0, 0, 1, -2767.4, 5, 2110.7, TATOOINE,
         q("bestine_artist05"), q("mob/creature_names"), 1)], "the curator behind his desk, and Klepa Laeel beside his table behind the starport of Mos Espa (places: the game's wiki; the furniture is the client's)")
    print("-- the other five stand where they belong")
    print(f"UPDATE persistent_npcs SET family = {SCRIPTED} WHERE id IN ({', '.join(map(str, STANDING))});\n")
    attributes("persistent_npc_attributes", "npc_id", [(i, "base_conversation", TALK[talk]) for i, talk in [(FIRST_NPC, "CURATOR"), (FIRST_NPC + 2, "KLEPA"), *STANDING.items()]], "value, `order`", "v.value, 0")
    talks(bestine_talks.TALKS, TALK, (FIRST_BATCH, FIRST_OPTION), "the museum of Bestine", share=False)

    things = [(p["item"], p["taught"], f"painting_schematic_{p['painting']}", INGREDIENTS, 8205) for p in paintings] + [(p["picture"], p["made"], f"painting_{p['painting']}", "frn_n", 8203) for p in paintings]
    print("-- one of them was there without a name\nDELETE FROM item_types WHERE id = 2771 AND stf_name = 'bestine_painting_schematic_blueleaf_temple' AND NOT EXISTS (SELECT 1 FROM items WHERE item_type = 2771);\n")
    insert("item_types", "id, object_string, stf_name, stf_file, stf_detail_name, stf_detail_file, bazaar_category, equipSlots, equipRestrictions, complete, b_isSitable, container",
           [(i, q(t), q(n), q(f), q(n), q(f[:-1] + "d"), c, "'0'", 0, "'No'", 0, 0) for i, t, n, f, c in things], "the schematics that the curator sells, and the pictures")
    defaults("What they are: the skill and the uses can be read on each schematic.", [
        row for p in paintings for row in ((9, p["taught"], "volume", "1"), (9, p["taught"], "original_name", f"@{INGREDIENTS}:painting_schematic_{p['painting']}"), (9, p["taught"], "skill_required", "@skl_n:" + SKILL),
                                           (9, p["taught"], "counter_uses_remaining", str(USES)), (5, p["made"], "volume", "1"), (5, p["made"], "original_name", f"@frn_n:painting_{p['painting']}"))])

    print("\n-- The draft schematics. There is nothing to experiment on.")
    insert("draft_schematics", "object_string, group_id, weightsbatch_id, complexity, datasize, done, experience, status, subCategory, craftEnabled",
           [(q(p["string"]), GROUP, p["draft"], 29, 1, 1, 230, 0, 512, 1) for p in paintings])
    insert("schem_crc", "crc, object_string, name", [(p["crc"], q(p["string"]), q(f"painting_bestine_{p['painting']}")) for p in paintings])
    insert("draft_schematic_item_link", "schematic_id, item_family, item_type", [(p["crc"], 5, p["picture"]) for p in paintings])
    insert("draft_schematic_manufacture_defaults", "schematic_id, attribute_id, attribute_value, attribute_order", [(p["crc"], a, v, 0) for p in paintings for a, v in ((20, 230), (21, 25))], "experience, and its kind")
    slots = [(p["crc"], name, what, p[units]) for p in paintings for name, what, units in (("frame", p["frame"], "frame_units"), ("paint", "chemical", "paint_units"), ("canvas", "hide", "canvas_units"))]
    insert("draft_slots", "id, component_file, component_name, resource_name, amount, optional, type", [(FIRST_SLOT + n, q(INGREDIENTS), q(name), q(what), units, 0, 4) for n, (_, name, what, units) in enumerate(slots)])
    print("-- the base data has slots of these that want nothing of no resource")
    print("DELETE FROM draft_schematics_slots WHERE schematic_id IN (%s)\n  AND draft_slot_id NOT BETWEEN %d AND %d;\n" % (", ".join(str(p["crc"]) for p in paintings), FIRST_SLOT, FIRST_SLOT + len(slots) - 1))
    insert("draft_schematics_slots", "schematic_id, draft_slot_id", [(draft, FIRST_SLOT + n) for n, (draft, *_) in enumerate(slots)])
    lists = [(p["draft"], FIRST_LIST + 2 * n + k) for n, p in enumerate(paintings) for k in (0, 1)]
    for kind in ("experiment", "assembly"):
        insert(f"draft_{kind}_lists", "id, datatype, distribution", [(place, 0, 0) for _, place in lists])
        insert(f"draft_{kind}_batches", "id, list_id", lists)
    insert("draft_weights", "id, assembly_batch_id, experiment_batch_id, craft_batch_id", [(p["draft"],) * 4 for p in paintings])
    insert("learnable_schematics", "schematic, skill_id, uses, factory, assembly_mod, experiment_mod",
           [(p["crc"], f"(SELECT skill_id FROM skills WHERE skill_name = {q(SKILL)})", USES, 1, *MODS["general"]) for p in paintings],
           "Furniture III; two uses, each of which can also be a schematic for factories (the game's wiki, the architects' questions)")
    insert("schematic_items", "item_type_id, schematic", [(p["item"], p["crc"]) for p in paintings])
    zone_script("quests/bestine/museum.cs", TATOOINE)


if __name__ == "__main__":
    main()
