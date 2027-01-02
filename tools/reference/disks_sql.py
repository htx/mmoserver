#!/usr/bin/env python3
"""Writes migration 412, encoded disks, fragments of messages and treasure maps (docs/DISKS.md), and the numbers their scripts know things by:

    python3 tools/reference/disks_sql.py > mmoserverdb/migrations/412_disks.sql
    python3 tools/reference/disks_sql.py --names > data/script/games/disk_names.cs

What they are called and what one reads in them: the client's (encoded_disk/message_fragment, treasure_map/treasure_map). What turns into what, and in how many parts: the swganh wiki's "Message fragments (Game Mechanics)" and
"Treasure map (Game Mechanics)". How many were in locked containers: a player's count of 166 (swganh wiki, "Slicing 4 (Source)").
"""
import os
import sys

from rooms_sql import item_types, zone_script
from village_sql import insert, names, q

FIRST_ITEM, FIRST_RULE, GENERIC = 10161, 3891, 8203
MESSAGES, MAPS = "encoded_disk/message_fragment", "treasure_map/treasure_map"
DISK, FRAGMENT, WHOLE, MAP = ("tangible/encoded_disk/shared_encoded_disk_base", "tangible/encoded_disk/shared_message_fragment_base", "tangible/encoded_disk/shared_message_assembled_base",
                              "tangible/treasure_map/shared_treasure_map_base")
PARTS = {"RebelTransmission": ("rebel1", "Rebel Transmission", 4), "ImperialPlans": ("rebel2", "Imperial Plans", 4), "RebelOrders": ("imperial1", "Rebel Orders", 3)}
FUNCTIONS = ("sf_DefaultItemCreate", "sf_Exchange", "sf_TreasureDug")

ITEMS = {"Encoded": (DISK, "encoded_disk_base", "item_n", "encoded_disk_base"), "TreasureMap": (MAP, "treasure_map_base", "item_n", "treasure_map_base")}
OWN = {}
for what, (key, name, parts) in PARTS.items():
    for part in range(1, parts + 1):
        ITEMS[what if part == 1 else f"{what}{part}"] = (FRAGMENT, f"name_{key}", MESSAGES, "message_fragment_base")
        OWN[what if part == 1 else f"{what}{part}"] = f"{name} [{part}/{parts}]"
for what, (key, _, _) in PARTS.items():
    ITEMS["Whole" + what] = (WHOLE, f"name_{key}", MESSAGES, "message_assembled_base")
ITEM = {key: FIRST_ITEM + n for n, key in enumerate(ITEMS)}

HEAD = """-- Encoded disks, the fragments of messages in them, and treasure maps (docs/DISKS.md), written by tools/reference/disks_sql.py: edit that, not this. What they
-- are, who has them, what junk dealers give for them, and what is known of a map. data/script/games/disks.cs and treasure.cs do the rest.
--
-- Needs migrations 127, 181 and 196. Safe to run twice; without it nobody has any.
USE swganh;

CREATE TABLE IF NOT EXISTS item_type_names (
  item_type_id INT(11) UNSIGNED NOT NULL PRIMARY KEY,
  name VARCHAR(128) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci COMMENT='what a new thing of this kind is called, where the client''s name for it isn''t enough (sf_DefaultItemCreate)';

CREATE TABLE IF NOT EXISTS treasure_places (
  id INT(10) UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
  planet_id INT(10) UNSIGNED NOT NULL,
  x FLOAT NOT NULL,
  z FLOAT NOT NULL,
  KEY planet_id (planet_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COMMENT='where treasures can be; each zone looks for some of its planet';

CREATE TABLE IF NOT EXISTS treasure_maps (
  item_id BIGINT(20) UNSIGNED NOT NULL PRIMARY KEY,
  kind VARCHAR(16) NOT NULL COMMENT 'pirate1, pirate2, bountyhunter1: title_ and text_ in the client''s texts',
  planet_id INT(10) UNSIGNED NOT NULL,
  x FLOAT NOT NULL,
  z FLOAT NOT NULL,
  stored TINYINT(1) UNSIGNED NOT NULL DEFAULT 0 COMMENT '1: its waypoint is in the datapad',
  exact_x FLOAT NULL COMMENT 'once it has been searched for',
  exact_z FLOAT NULL,
  CONSTRAINT fk_treasure_maps_item FOREIGN KEY (item_id) REFERENCES items (id) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COMMENT='the treasure maps that somebody has read';
"""

# pool: [(thing, weight)]; in the containers of 166: 4 encoded disks, 3 fragments.
FRAGMENTS = [key for key in OWN]
POOLS = {"encoded_disk": [("Encoded", 1)], "message_fragment": [(key, 1) for key in FRAGMENTS], "treasure_map": [("TreasureMap", 1)], "crate_disks": [("Encoded", 44), *((key, 3) for key in FRAGMENTS)]}
CRATE = 7
OURS = "the chance: our own choice"
RULES = [("encoded_disk", "humanoid", .01, "general loot from various NPCs: swganh wiki, Encoded Disk; " + OURS), ("message_fragment", "humanoid", .005, "swganh wiki, Message fragments; " + OURS),
         *(("treasure_map", who, .05, "swganh wiki, Treasure Map; " + OURS) for who in ("nightsister_elder", "singing_mtn_clan_dragoon", "moisture_thief")),
         ("treasure_map", "humanoid", .002, "random loot from NPCs: swganh wiki, Treasure map (Game Mechanics); " + OURS)]


def main():
    if "--names" in sys.argv:
        names("disks_sql.py", (("DiskTypes", "Disks and maps (item_types); the parts of a message follow each other.", ITEM),), "Scripts.Games")
        return
    print(HEAD)
    item_types(ITEMS, FIRST_ITEM, category=GENERIC, described="item_d")
    insert("item_type_names", "item_type_id, name", [(ITEM[key], q(name)) for key, name in OWN.items()])
    print("-- who has them")
    insert("loot_pool_items", "pool, item_type_id, item_family, weight", [(q(pool), ITEM[key], 9, weight) for pool, things in POOLS.items() for key, weight in things])
    insert("loot_rules", "id, pool, npc_match, chance_first, chance_more, max_items, social_group, source", [(FIRST_RULE + n, q(pool), q(who), chance, 0, 1, "''", q(source)) for n, (pool, who, chance, source) in enumerate(RULES)])
    insert("slicing_crate_pools", "pool, weight, source", [("'crate_disks'", CRATE, "'4 encoded disks and 3 fragments; as crate_weapons'")])
    print("-- \"Junk dealers will also buy the message fragments at 25 a piece\" (swganh wiki)")
    insert("junk_items", "item_type_id, buyer, price, only_looted, name", [(ITEM[key], "'misc'", 25, 0, q(name)) for key, name in OWN.items()])
    here = os.path.dirname(os.path.abspath(__file__))
    for name in FUNCTIONS:
        with open(os.path.join(here, "../../mmoserverdb/swganh/functions", name + ".sql"), encoding="utf-8") as file:
            text = file.read()
        print(text[text.index("DROP FUNCTION"):text.index("DELIMITER ;")] + "DELIMITER ;\n")
    zone_script("games/disks.cs", *range(10))
    zone_script("games/treasure.cs", *range(10))


if __name__ == "__main__":
    main()
