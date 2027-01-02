#!/usr/bin/env python3
"""Writes migration 408, the contractors in the halls of the Commerce Guild and their crates (docs/CONTRACTS.md):

    python3 tools/reference/contracts_sql.py > mmoserverdb/migrations/408_contracts.sql

What is said, and the crates: the client's (conversation/crafting_contractor, quest/crafting_contract, object/tangible/container/quest/crafting_contract). Where they stand was in the database; what they want made, how many and
what they pay is decided in data/script/quests/contracts/contractors.cs.
"""
import os

from rooms_sql import item_types
from village_sql import insert, q, talks

CONVERSATION, FIRST_OPTION, FIRST_BATCH, FIRST_ITEM, SCRIPTED = 3185, 486001, 486001, 10141, 13
FUNCTIONS = ("sf_ContractPut", "sf_ContractPay")

HEAD = """-- Orders for crafters (docs/CONTRACTS.md): the contractors in the halls of the Commerce Guild have something to say. Written by tools/reference/contracts_sql.py:
-- edit that, not this. What they say (keys of the client's texts), their crates, and what is known of an order. data/script/quests/contracts does the rest.
--
-- Safe to run twice; without it they say nothing.
USE swganh;

CREATE TABLE IF NOT EXISTS character_contracts (
  character_id BIGINT(20) UNSIGNED NOT NULL PRIMARY KEY,
  crate_id BIGINT(20) UNSIGNED NOT NULL COMMENT 'items.id',
  item_type INT(10) UNSIGNED NOT NULL COMMENT 'what he has to craft',
  wanted TINYINT(3) UNSIGNED NOT NULL,
  done TINYINT(3) UNSIGNED NOT NULL DEFAULT 0 COMMENT 'how many are in the crate',
  credits INT(10) UNSIGNED NOT NULL,
  xp_type VARCHAR(64) NOT NULL,
  experience INT(10) UNSIGNED NOT NULL,
  CONSTRAINT fk_contracts_character FOREIGN KEY (character_id) REFERENCES characters (id) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci COMMENT='orders for crafters';

CREATE TABLE IF NOT EXISTS contract_settings (
  conversation_id INT(10) UNSIGNED NOT NULL PRIMARY KEY,
  first_crate INT(10) UNSIGNED NOT NULL COMMENT 'item_types.id of the first of the seven crates'
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci COMMENT='what the script of the contractors has to know';
"""

CRATES = {kind: (f"tangible/container/quest/crafting_contract/shared_{kind}_crate", "contract_crate", "quest_item_n", "contract_crate", {"contents": "", "quantity": ""}) for kind in
          ("generic", "furniture", "armor", "food", "droid", "clothing", "weapon")}

# page: (what he says, [(answer, event, page)]); the pages and events are contractors.cs's.
CRAFTS = ("s_9545de7b", "s_445effe2", "s_bc453c0d", "s_f38e5bb9", "s_f19dea3c", "s_bf890106", "s_86f52ae1")
NO = 20
TALK = ("conversation/crafting_contractor", {
    1: ("s_14e7249", [("s_eb7fcc27", 0, 2), ("s_b9dc4832", 0, NO)]),
    2: ("s_404252ce", [*((key, 1 + n, 3) for n, key in enumerate(CRAFTS)), ("s_220e8901", 0, NO)]),
    3: ("s_8cadb7f", [("s_f59f8579", 11, 4), ("s_2c56a5af", 12, 4), ("s_37b62865", 13, 4), ("s_deaa4415", 0, NO)]),
    4: ("s_f58f323c", [("s_d5278cc5", 21, 5), ("s_b2b95d1f", 0, NO)]),
    5: ("s_62092c04", []),
    6: ("s_82c3e20a", []),
    7: ("s_7db7e801", []),
    8: ("s_d5a1b00c", [("s_9c7d6f79", 0, 9), ("s_bdac2f18", 22, 10)]),
    9: ("s_51b72d61", []),
    10: ("s_436186dd", []),
    11: ("s_a62477a9", []),
    12: ("s_e3aab67f", []),
    NO: ("s_73c628e8", []),
})


def main():
    here = os.path.dirname(os.path.abspath(__file__))
    print(HEAD)
    item_types(CRATES, FIRST_ITEM)
    print("-- each has its own line\nUPDATE item_family_attribute_defaults d INNER JOIN attributes a ON (a.id = d.attribute_id AND a.name IN ('contents', 'quantity')) SET d.attribute_order = IF(a.name = 'contents', 6, 7)\n"
          f" WHERE d.family_id = 9 AND d.item_type_id BETWEEN {FIRST_ITEM} AND {FIRST_ITEM + len(CRATES) - 1};\n")
    talks({"CONTRACTOR": TALK}, {"CONTRACTOR": CONVERSATION}, (FIRST_BATCH, FIRST_OPTION), "the Commerce Guild", share=False)
    insert("contract_settings", "conversation_id, first_crate", [(CONVERSATION, FIRST_ITEM)])
    print("-- those who stand there have nothing else to say\n"
          f"INSERT INTO persistent_npc_attributes (npc_id, attribute_id, value)\n  SELECT n.id, a.id, {CONVERSATION} FROM persistent_npcs n INNER JOIN attributes a ON (a.name = 'base_conversation')\n"
          "   WHERE n.stf_variable_id = 'crafting_contractor' AND NOT EXISTS (SELECT 1 FROM persistent_npc_attributes v WHERE v.npc_id = n.id AND v.attribute_id = a.id);\n"
          f"UPDATE persistent_npcs SET family = {SCRIPTED} WHERE stf_variable_id = 'crafting_contractor';\n"
          "DELETE v FROM persistent_npc_attributes v INNER JOIN attributes a ON (a.id = v.attribute_id AND a.name = 'no_chat') INNER JOIN persistent_npcs n ON (n.id = v.npc_id) WHERE n.stf_variable_id = 'crafting_contractor';\n")
    for name in FUNCTIONS:
        with open(os.path.join(here, "../../mmoserverdb/swganh/functions", name + ".sql"), encoding="utf-8") as file:
            text = file.read()
        print(text[text.index("DROP FUNCTION"):text.index("DELIMITER ;")] + "DELIMITER ;\n")
    print("INSERT INTO config_zone_scripts (planet_id, file, priority)\n  SELECT DISTINCT n.planet_id, 'script/quests/contracts/contractors.cs', 0 FROM persistent_npcs n\n"
          "   WHERE n.stf_variable_id = 'crafting_contractor' AND NOT EXISTS (SELECT 1 FROM config_zone_scripts c WHERE c.planet_id = n.planet_id AND c.file = 'script/quests/contracts/contractors.cs');")


if __name__ == "__main__":
    main()
