#!/usr/bin/env python3
"""Writes migration 409, the chance meeting with the hunted Twi'lek (docs/CHANCE.md), and the numbers its script knows things by:

    python3 tools/reference/chance_sql.py > mmoserverdb/migrations/409_chance.sql
    python3 tools/reference/chance_sql.py --names > data/script/quests/chance/names.cs

What is said and the disk's name: the client's (poi/mysteriousdisk/basic).
"""
import sys

import quest_givers_sql as givers
from rooms_sql import item_types, zone_script
from village_sql import insert, names, talks

CONVERSATION, FIRST_OPTION, FIRST_BATCH, DISK, FIRST_PERSON, SOLDIER = 3186, 486101, 486101, 10151, 25871, 12110
TATOOINE = 8
MINUTES = 45

HEAD = """-- The Twi'lek who is hunted for a disk (docs/CHANCE.md), written by tools/reference/chance_sql.py: edit that, not this. Who she and the troopers are,
-- what she says (keys of the client's texts), the disk, and how often somebody meets her. data/script/quests/chance does the rest.
--
-- Safe to run twice; without it nobody meets her.
USE swganh;

CREATE TABLE IF NOT EXISTS chance_meetings (
  name VARCHAR(32) NOT NULL,
  planet_id INT(10) UNSIGNED NOT NULL,
  minutes FLOAT NOT NULL COMMENT 'somebody in the open meets them about so often; 0: never',
  PRIMARY KEY (name, planet_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COMMENT='who is met by chance in the wild';
"""

TALK = ("poi/mysteriousdisk/basic", {1: ("m_greet", [("r_m_greet_who", 1, 2)]), 2: ("m_theycome", [])})


def main():
    if "--names" in sys.argv:
        names("chance_sql.py", (("People", "Who is met, and what she gives.", {"Twilek": FIRST_PERSON, "Trooper": FIRST_PERSON + 1, "Disk": DISK, "Talk": CONVERSATION}),), "Scripts.Quests.Chance")
        return
    print(HEAD)
    item_types({"Disk": ("tangible/loot/misc/shared_datadisk_corrupt", "itemname", "poi/mysteriousdisk/basic", "datadisk_corrupt")}, DISK, described="item_d")
    givers.people([(FIRST_PERSON, givers.CIVILIAN, "dressed_dancer_trainer_twk_female_01", "mission_slave_twilek_female", 1, 300, None),
                   (FIRST_PERSON + 1, SOLDIER, "dressed_stormtrooper_m", "stormtrooper", 12, None, None)])
    talks({"TWILEK": TALK}, {"TWILEK": CONVERSATION}, (FIRST_BATCH, FIRST_OPTION), "a chance meeting", share=False)
    givers.attributes("non_persistent_npc_attributes", "npc_id", [(FIRST_PERSON, "base_conversation", CONVERSATION)])
    insert("chance_meetings", "name, planet_id, minutes", [("'disk'", TATOOINE, MINUTES)])
    zone_script("quests/chance/disk.cs", TATOOINE)


if __name__ == "__main__":
    main()
