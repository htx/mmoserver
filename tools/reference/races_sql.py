#!/usr/bin/env python3
"""Writes migration 405, the six swoop races (docs/RACES.md):

    python3 tools/reference/races_sql.py > mmoserverdb/migrations/405_races.sql

What the race droids say and what the checkpoints are called: the client's (conversation/racing_*, theme_park/racing/racing). Where they are: Lok from the game's wiki, Nashal and Narmle from the swganh wiki's pages of the
cities, to the metre. Mos Espa, Agrilat and Keren measured on the game's own maps of the tracks (a guide of the official forum has them), laid over the planet's map and the city's buildings: some 30 metres, in Keren some 8.
"""
from rooms_sql import zone_script
from village_sql import insert, people, person, q, talks

FIRST_NPC, FIRST_CONVERSATION, FIRST_OPTION, FIRST_BATCH = 25831, 3171, 480001, 480001

HEAD = """-- The six swoop races (docs/RACES.md), written by tools/reference/races_sql.py: edit that, not this. The droids who keep the time, what they say (keys
-- of the client's texts), the checkpoints, and the tables of times and records. data/script/races does the rest.
--
-- Safe to run twice; without it there are no races.
USE swganh;

CREATE TABLE IF NOT EXISTS race_tracks (
  track VARCHAR(16) NOT NULL PRIMARY KEY,
  planet_id INT(10) UNSIGNED NOT NULL,
  conversation_id INT(10) UNSIGNED NOT NULL,
  droid INT(10) UNSIGNED NOT NULL COMMENT 'who keeps the time (non_persistent_npcs)',
  badge VARCHAR(64) NOT NULL,
  words VARCHAR(16) NOT NULL DEFAULT '' COMMENT 'how the names of its checkpoints begin in theme_park/racing/racing'
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COMMENT='races: the tracks';

CREATE TABLE IF NOT EXISTS race_checkpoints (
  track VARCHAR(16) NOT NULL,
  number TINYINT(3) UNSIGNED NOT NULL COMMENT 'in their order, the first is 0; the last is the finish line',
  x FLOAT NOT NULL,
  z FLOAT NOT NULL,
  radius FLOAT NOT NULL DEFAULT 20 COMMENT 'how near one has to come',
  PRIMARY KEY (track, number)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COMMENT='races: where they lead';

CREATE TABLE IF NOT EXISTS race_times (
  track VARCHAR(16) NOT NULL,
  character_id BIGINT(20) UNSIGNED NOT NULL,
  seconds DOUBLE NOT NULL COMMENT 'his best',
  PRIMARY KEY (track, character_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COMMENT='races: everybody''s best time';

CREATE TABLE IF NOT EXISTS race_records (
  track VARCHAR(16) NOT NULL,
  day DATE NOT NULL,
  character_id BIGINT(20) UNSIGNED NOT NULL,
  name VARCHAR(64) NOT NULL,
  seconds DOUBLE NOT NULL,
  PRIMARY KEY (track, day)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COMMENT='races: the best of each day';
"""

# track: (planet, start, badge, how the checkpoints' names begin, how near, what its droid says: greeting, about the track), then the checkpoints before the finish line, which is the start.
TRACKS = {
    "lok": (4, (630, 5055), "bdg_racing_lok_marathon", "lok_", 25, "s_55824ba", "s_392149e8", [
        (946, 4634), (1065, 3156), (3828, -532), (3337, -2425), (3364, -3819), (2962, -4546), (3080, -4671), (3009, -4798), (2893, -4782), (2744, -4458), (509, -2924), (-497, -624), (427, 705), (838, 2738), (-19, 4059),
        (-26, 4558), (275, 5073)]),
    "nashal": (7, (4199, 5286), "bdg_racing_nashal_river", "nashal_", 20, "s_8643c312", "s_f1970106", [
        (3787, 4764), (3485, 4556), (3042, 4565), (2248, 5169), (1839, 4966), (1583, 5062), (1499, 4802), (1485, 4366), (2248, 3905), (1886, 3211), (2448, 2457), (2841, 2923), (3670, 3475), (4129, 3652), (4511, 4054), (4529, 4831)]),
    "narmle": (6, (-4975, -2227), "bdg_racing_narmle_memorial", "narmle_", 12, "s_3a139108", "s_6ea32c0e", [
        (-4987, -2417), (-5031, -2425), (-5081, -2393), (-5172, -2398), (-5222, -2317), (-5149, -2286), (-5114, -2254), (-5148, -2274), (-5186, -2216), (-5328, -2093), (-5441, -2098), (-5529, -2137), (-5475, -2348), (-4995, -2484),
        (-5205, -2614)]),
    "keren": (5, (1396, 2686), "bdg_racing_keren_city", "keren_", 14, "s_46163ea3", "s_ba9eff79", [
        (1523, 2732), (1614, 2704), (1858, 2705), (1925, 2709), (1808, 2512), (1899, 2616), (1987, 2679), (1991, 2799), (1819, 2812), (1667, 2785)]),
    "mosespa": (8, (2380, 5000), "bdg_racing_mos_espa", "", 35, "s_e0de16cc", "s_cea50112", [
        (1915, 4792), (1515, 4957), (1285, 5438), (661, 5438), (132, 5304), (-444, 5091), (-695, 4835), (-802, 4338), (-743, 3986), (52, 4093), (565, 4285), (885, 3842), (1307, 4456), (1600, 4328), (2102, 4344)]),
    "agrilat": (0, (1680, 4700), "bdg_racing_agrilat_swamp", "agrilat_", 35, "s_1e9a4eea", "s_f6b2a28e", [
        (1499, 4739), (1324, 5023), (1014, 5079), (808, 4959), (573, 4373), (606, 4231), (677, 3921), (961, 3764), (894, 4268), (1051, 4638), (1290, 4201), (1566, 4645), (1749, 4545)]),
}

# What the answers do (data/script/races/races.cs, class Say).
GO, ABORT, MINE, RECORD, ERASE = range(1, 6)


def talk(name):
    _, _, _, _, _, greeting, about, _ = TRACKS[name]
    race, how, time, record = [("s_dffdee4b", 0, 20)], [("s_e460e3d3", 0, 3), ("s_1736e216", 0, 2)], ("s_838e4ffb", MINE, 12), ("s_2492930f", RECORD, 13)
    return (f"conversation/racing_{name}", {
        1: (greeting, race + how + [record]), 2: (about, race + how[:1]), 3: ("s_4b4fb2b7", race + how[1:]),
        # he has raced here before
        10: ("s_48072ab3", [("s_ed644123", 0, 23), time, record, ("s_59d4e0ee", 0, 14), ("s_fbd55d9d", 0, 11)]), 11: ("s_8bc77434", []), 12: ("s_371b3f4", []), 13: ("s_d459b94a", []),
        14: ("s_27aa48e0", [("s_31168968", ERASE, 15), ("s_5014ede5", 0, 16)]), 15: ("s_f9faa915", []), 16: ("s_4c21202f", []),
        20: ("s_d24f3595", [("s_2528fad7", GO, 21), ("s_262e8687", 0, 22)]), 21: ("s_b2acc217", []), 22: ("s_c0918d6", []), 23: ("s_1cd82216", [("s_2528fad7", GO, 21), ("s_145d0a85", 0, 22)]),
        # he is on his way
        30: ("s_6a5b9858", [("s_d900d1be", ABORT, 31)]), 31: ("s_6441a2a6" if name == "nashal" else "s_4aa68942", []),
        # and back
        32: ("s_891e1f6", []),
    })


def main():
    print(HEAD)
    conversation = {name: FIRST_CONVERSATION + n for n, name in enumerate(TRACKS)}
    people({name: {**person("object/mobile/shared_3po_protocol_droid_silver.iff", "protocol_droid_3po_silver", name)} for name in TRACKS}, {name: FIRST_NPC + n for n, name in enumerate(TRACKS)}, conversation)
    insert("race_tracks", "track, planet_id, conversation_id, droid, badge, words", [(q(name), planet, conversation[name], FIRST_NPC + list(TRACKS).index(name), q(badge), q(words)) for name, (planet, _, badge, words, *_) in TRACKS.items()])
    insert("race_checkpoints", "track, number, x, z, radius", [(q(name), n, x, z, near) for name, (_, start, _, _, near, _, _, places) in TRACKS.items() for n, (x, z) in enumerate([*places, start])])
    talks({name: talk(name) for name in TRACKS}, conversation, (FIRST_BATCH, FIRST_OPTION), "the race droid of", share=False)
    zone_script("races/races.cs", *sorted(planet for planet, *_ in TRACKS.values()))


if __name__ == "__main__":
    main()
