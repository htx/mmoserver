#!/usr/bin/env python3
"""Writes migration 128: the theater managers' quest ("Crowd Pleaser").

    python3 tools/reference/crowd_pleaser_sql.py > mmoserverdb/migrations/128_crowd_pleaser.sql

Sources:
- The client's own texts (Publish 14, keys only): the manager's conversation
  (string/en/conversation/quest_crowd_pleaser_manager.stf), the messages
  (quest/crowd_pleaser/system_messages) and what the audience says
  (quest/crowd_pleaser/audience). They give the course of the quest: an
  audition (six instructions, half a minute to get on stage), then three
  times promotion (10, 20, 30 people) and a show (3, 2.5 and 2 minutes to get
  ready), 24 hours' wait after a failure, an advance after each, a scroll at
  the end, and a second round in the other art.
- The swganh wiki, "Theater Manager Quest Rewards (Game Mechanics)": the
  scrolls, Dance Steps: Theatrical Style and Sheet Music: Western Style; and
  its pages of both Theatrical dances.
- The base data's managers in the eight guild theaters.
- theater_seats.csv: the hall's 56 seats, from the client's interior layouts
  (interiorlayout/shared_guild_theatre_style_*.ilf, the same in all).
RECONSTRUCTED: which line follows which, the pay, how long a show and each
step of the audition last, the audience's size and judgement
(data/script/quests/crowd_pleaser.cs).
"""

import csv
import os

MANAGERS = [47513076581, 47513079553, 47513081209, 47513081551, 47513082299, 47513082697, 47513083585, 47513083855]
FAMILY_MANAGER = 13     # NpcFamily_Scripted
CONVERSATION = 130
OPTION_FIRST = 3201
BATCH_FIRST = 3201
NPC_FIRST = 12501       # non_persistent_npcs
ITEM_DANCE, ITEM_MUSIC = 3401, 3402
STF = "conversation/quest_crowd_pleaser_manager"

# The answers' events (crowd_pleaser.cs, Choice).
MUSIC, DANCE, AUDITION, PROMOTE, SHOW, ANOTHER, OTHER_ART = range(40, 47)

# show: people to entertain before it, seconds until it starts, seconds it
# lasts, audience, pay. 0 is the audition: its seconds are for each step, its
# audience the judges. The first two columns are the client's texts'.
SHOWS = [(0, 0, 30, 30, 3, 500), (1, 10, 180, 120, 10, 1000), (2, 20, 150, 150, 14, 2000), (3, 30, 120, 180, 18, 5000)]

# page: (what the manager says, [(answer, page it leads to, event)]). The
# first page of a talk is chosen by how far the player is (crowd_pleaser.cs,
# the page numbers).
PAGES = {
    1: ("s_2a8b6bf", [("s_3ef23ade", 0, 0)]),                    # not an entertainer
    2: ("s_1c296980", [("s_fd047f06", 0, 0)]),                   # not skilled enough
    3: ("s_37b822c1", [("s_499afb89", 4, 0), ("s_1fe0d27c", 5, 0)]),
    4: ("s_c08ff946", [("s_a2fae368", 7, 0), ("s_388438a6", 6, 0), ("s_9728f9e3", 8, 0)]),
    5: ("s_942ddb10", []),
    6: ("s_a2ce6dd9", [("s_a2fae368", 7, 0), ("s_9728f9e3", 8, 0)]),
    7: ("s_7b9543aa", [("s_a19891a9", 9, 0), ("s_64d20f97", 10, 0)]),
    8: ("s_82b273a8", []),
    9: ("s_1204a0c6", [("s_183e8ee4", 11, MUSIC), ("s_9172f29c", 11, DANCE)]),
    10: ("s_1b58131a", []),
    11: ("s_705ff1a9", []),
    # the audition
    12: ("s_472f2a5e", [("s_1377703a", 13, AUDITION), ("s_414898b2", 14, 0)]),
    13: ("s_274a8930", []),
    14: ("s_fa31756f", []),
    15: ("s_57f90c0e", []),                                      # somebody else is on stage
    16: ("s_3936bc63", [("s_9288900f", 0, 0)]),                  # failed: 24 hours
    17: ("s_857ede28", [("s_61657d0f", 0, 0)]),
    # the first show
    20: ("s_353af024", [("s_8ddf8010", 21, 0), ("s_d0fc43d", 24, 0)]),
    21: ("s_4dbb8ff6", [("s_34bf7b50", 22, 0), ("s_57c8489e", 22, 0)]),
    22: ("s_2224e2b8", [("s_36a4e374", 23, PROMOTE), ("s_39aa9593", 23, PROMOTE), ("s_c7cb7929", 24, 0)]),
    23: ("s_8b00fbc4", []),
    24: ("s_b1522710", []),
    25: ("s_810fffd0", [("s_11a3b43", 0, 0)]),
    26: ("s_f29e46b6", [("s_694f2644", 27, 0)]),
    27: ("s_b751f222", [("s_dd4bb16d", 33, SHOW), ("s_ad679858", 28, 0)]),
    28: ("s_ab1c9c5f", []),
    29: ("s_b5131941", [("s_7943785d", 33, SHOW), ("s_4365b273", 31, 0), ("s_da9a29e9", 32, 0)]),
    31: ("s_85b97ed7", [("s_59a59142", 33, SHOW), ("s_fb55e1c0", 28, 0)]),
    32: ("s_38a3b1e2", []),
    33: ("s_86731ce6", []),                                      # in three minutes
    34: ("s_e66da464", []),                                      # two and a half
    35: ("s_db3a3e40", []),                                      # two
    36: ("s_f148a2c3", []),                                      # somebody else is on stage
    37: ("s_cad51774", [("s_61657d0f", 0, 0)]),
    38: ("s_aa18ac6", [("s_9288900f", 0, 0)]),                   # failed: 24 hours
    # the second
    40: ("s_ffa16d1d", [("s_3e04f6f", 41, 0), ("s_2f3d57d6", 43, 0), ("s_350a3257", 44, 0)]),
    41: ("s_c9770db7", [("s_8e4955d6", 42, PROMOTE), ("s_a820a6d1", 45, 0)]),
    42: ("s_f66a7b69", []),
    43: ("s_fe82f47f", [("s_a99397a", 42, PROMOTE), ("s_c5a66e82", 46, 0)]),
    44: ("s_303aa95e", []),
    45: ("s_9d801ae8", []),
    46: ("s_f72be127", []),
    47: ("s_3d244a46", [("s_11a3b43", 0, 0)]),
    48: ("s_2b8d253d", []),
    49: ("s_3cdabd0e", [("s_1dc24a1", 50, 0), ("s_2883b989", 46, 0)]),
    50: ("s_250ebca6", [("s_4a1d2431", 34, SHOW), ("s_f3d46f0b", 44, 0)]),
    51: ("s_1a0fba4e", [("s_61657d0f", 0, 0)]),
    # the third
    55: ("s_937f2001", [("s_7b58a334", 56, 0), ("s_326a697e", 0, 0)]),
    56: ("s_ed9c9f8d", [("s_847c3be4", 57, 0), ("s_5a936e2e", 58, 0), ("s_6b02387e", 46, 0)]),
    57: ("s_58ea419", [("s_5a936e2e", 58, 0), ("s_e8276d66", 44, 0)]),
    58: ("s_7cef0609", [("s_b6dac7cf", 59, PROMOTE), ("s_c6403b16", 59, PROMOTE), ("s_e8276d66", 44, 0)]),
    59: ("s_bba5f6f2", []),
    60: ("s_664ead2a", [("s_11a3b43", 0, 0)]),
    61: ("s_b5c6a62d", []),
    62: ("s_16e98373", [("s_55e428e8", 63, 0), ("s_d730c5dd", 64, 0)]),
    63: ("s_2cf69669", [("s_4a1d2431", 65, 0), ("s_c73756f7", 64, 0)]),
    64: ("s_1e0d968c", []),
    65: ("s_668b00bf", [("s_dd4bb16d", 35, SHOW), ("s_ad679858", 64, 0)]),
    66: ("s_7223d3c0", [("s_61657d0f", 0, 0)]),
    # after a whole series: once more in the other art
    70: ("s_95037778", [("s_dda95847", 71, ANOTHER), ("s_b85a558e", 73, 0)]),
    71: ("s_919f9d5a", [("s_39aa9593", 74, 0), ("s_1343b0ab", 73, 0)]),    # the dances are done
    72: ("s_a84a3743", [("s_39aa9593", 74, 0), ("s_1343b0ab", 73, 0)]),    # the music is done
    73: ("s_67e4d556", []),
    74: ("s_70da1c6a", [("s_9739cb4c", 75, OTHER_ART), ("s_4be62475", 78, 0)]),
    75: ("s_14556b51", []),
    76: ("s_e5438cc6", []),                                      # both done
    77: ("s_d66dc712", []),                                      # no time to talk
    78: ("s_56d2a81f", []),
    79: ("s_68c92267", []),                                      # a newcomer while there is a show
}

CROWD = ["object/mobile/shared_dressed_%s.iff" % n for n in (
    "commoner_naboo_human_female_03", "commoner_naboo_human_female_02", "commoner_fat_human_male_02",
    "commoner_naboo_zabrak_male_02", "commoner_naboo_bothan_male_02", "commoner_old_twilek_male_02",
    "commoner_old_twilek_female_01", "commoner_old_zabrak_female_02", "commoner_tatooine_devaronian_male_03",
    "commoner_tatooine_sullustan_male_03", "commoner_tatooine_aqualish_male_04", "commoner_old_human_female_01")]
JUDGES = ["object/mobile/shared_dressed_noble_%s.iff" % n for n in (
    "old_zabrak_male_02", "old_human_male_01", "old_human_female_01")]


def main():
    print("""-- The theater managers' quest, "Crowd Pleaser" (docs/CROWD_PLEASER.md). Written
-- by tools/reference/crowd_pleaser_sql.py; edit that, not this. The lines and
-- the course of the quest are the client's (keys only); the pay, the lengths
-- of the shows and the audience are RECONSTRUCTED: a server tunes them here.

SET FOREIGN_KEY_CHECKS = 0;

-- The shows (0: the audition, its seconds for each step, its audience the
-- judges). The manager and the messages say the people and the wait too.
CREATE TABLE IF NOT EXISTS swganh.crowd_pleaser_shows (
  show_number tinyint(3) unsigned NOT NULL,
  people smallint(5) unsigned NOT NULL COMMENT 'to entertain before it',
  wait_seconds smallint(5) unsigned NOT NULL COMMENT 'until it starts',
  show_seconds smallint(5) unsigned NOT NULL,
  audience tinyint(3) unsigned NOT NULL,
  payment int(10) unsigned NOT NULL,
  PRIMARY KEY (show_number)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;""")
    print("INSERT IGNORE INTO swganh.crowd_pleaser_shows (show_number, people, wait_seconds, show_seconds, audience, payment) VALUES\n"
          + ",\n".join("  (%d, %d, %d, %d, %d, %d)" % s for s in SHOWS) + ";")
    print("""
-- Who comes: judges and audience (non_persistent_npcs).
CREATE TABLE IF NOT EXISTS swganh.crowd_pleaser_npcs (
  npc_template bigint(20) unsigned NOT NULL,
  judge tinyint(1) unsigned NOT NULL,
  PRIMARY KEY (npc_template)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;

-- The hall's seats, in its cell: where the judges and the audience sit.
CREATE TABLE IF NOT EXISTS swganh.crowd_pleaser_seats (
  x float NOT NULL,
  y float NOT NULL,
  z float NOT NULL,
  facing float NOT NULL COMMENT 'radians',
  PRIMARY KEY (x, z)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;

-- How far a character is, in each art (0 dancing, 1 music; CrowdPleaser.h),
-- and whom they have entertained for the promotion they are at.
CREATE TABLE IF NOT EXISTS swganh.crowd_pleaser_progress (
  character_id bigint(20) unsigned NOT NULL,
  art tinyint(3) unsigned NOT NULL,
  step tinyint(3) unsigned NOT NULL,
  wait_until bigint(20) unsigned NOT NULL DEFAULT 0 COMMENT 'after a failure, seconds since 1970',
  PRIMARY KEY (character_id, art)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;

CREATE TABLE IF NOT EXISTS swganh.crowd_pleaser_audience (
  character_id bigint(20) unsigned NOT NULL,
  art tinyint(3) unsigned NOT NULL,
  audience_id bigint(20) unsigned NOT NULL,
  PRIMARY KEY (character_id, art, audience_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;

-- Commands a character has learned beside their skills'.
CREATE TABLE IF NOT EXISTS swganh.character_learned_commands (
  character_id bigint(20) unsigned NOT NULL,
  command varchar(64) NOT NULL,
  PRIMARY KEY (character_id, command)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;

-- What a scroll teaches, and the healing_dance_ability or
-- healing_music_ability it takes (the client's performance.iff: Theatrical 50,
-- Western 40).
CREATE TABLE IF NOT EXISTS swganh.performance_scrolls (
  item_type_id int(11) unsigned NOT NULL,
  command varchar(64) NOT NULL,
  minimum smallint(5) unsigned NOT NULL,
  PRIMARY KEY (item_type_id, command)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;
""")
    for item, kind in ((ITEM_DANCE, "dance"), (ITEM_MUSIC, "music")):
        print("INSERT IGNORE INTO swganh.item_types (id, object_string, stf_name, stf_file, stf_detail_name, stf_detail_file,"
              " bazaar_category, equipSlots, equipRestrictions, complete, b_isSitable, container) VALUES\n"
              "  (%d, 'object/tangible/item/quest/crowd_pleaser/shared_%s_reward.iff', 'crowd_pleaser_%s_reward', 'quest_item_n',"
              " 'crowd_pleaser_%s_reward', 'quest_item_d', 8203, '0', 0, 'No', 0, 0);" % (item, kind, kind, kind))
    print("INSERT IGNORE INTO swganh.item_family_attribute_defaults"
          " (family_id, item_type_id, attribute_id, attribute_value, attribute_value_max, attribute_order, attribute_type) VALUES\n"
          "  (9, %d, 1, '1', '', 3, 0),\n  (9, %d, 1, '1', '', 3, 0);" % (ITEM_DANCE, ITEM_MUSIC))
    print("INSERT IGNORE INTO swganh.performance_scrolls (item_type_id, command, minimum) VALUES\n"
          "  (%d, 'startdance+theatrical', 50),\n  (%d, 'startdance+theatrical2', 50),\n  (%d, 'startmusic+western', 40);\n"
          % (ITEM_DANCE, ITEM_DANCE, ITEM_MUSIC))
    print("""-- No skill grants these, so the server's list of commands doesn't have them yet.
-- Their ids go on from the last one: the server finds a command by its place.""")
    for command in ("startdance+theatrical", "startdance+theatrical2", "startmusic+western"):
        print("INSERT INTO swganh.skillcommands (id, name) SELECT MAX(id) + 1, '%s' FROM swganh.skillcommands"
              " HAVING SUM(name = '%s') = 0;" % (command, command))
    print()

    with open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "theater_seats.csv"), newline="") as f:
        print("INSERT IGNORE INTO swganh.crowd_pleaser_seats (x, y, z, facing) VALUES\n"
              + ",\n".join("  (%s, %s, %s, %s)" % (s["x"], s["y"], s["z"], s["facing"]) for s in csv.DictReader(f)) + ";\n")

    npcs = [(m, "quest_crowd_pleaser_audience_member", 0) for m in CROWD] + [(m, "quest_crowd_pleaser_judge", 1) for m in JUDGES]
    print("INSERT IGNORE INTO swganh.non_persistent_npcs (id, family, species_id, loot_group_id, type, stf_variable_id, stf_file_id,"
          " level, faction, posture, moodID, state, scale) VALUES\n"
          + ",\n".join("  (%d, 2, 1, 1, '%s', '%s', 'mob/creature_names', 1, 1, 0, 0, 0, 1.0)" % (NPC_FIRST + n, m, name)
                       for n, (m, name, _) in enumerate(npcs)) + ";")
    print("INSERT IGNORE INTO swganh.crowd_pleaser_npcs (npc_template, judge) VALUES\n"
          + ",\n".join("  (%d, %d)" % (NPC_FIRST + n, judge) for n, (_, _, judge) in enumerate(npcs)) + ";\n")

    print("INSERT IGNORE INTO swganh.conversation_event_types (id, description) VALUES\n"
          + ",\n".join("  (%d, 'theater manager: %s')" % (e, t) for e, t in (
              (MUSIC, "audition as a musician"), (DANCE, "audition as a dancer"), (AUDITION, "start the audition"),
              (PROMOTE, "start the promotion"), (SHOW, "start the show"), (ANOTHER, "another series?"),
              (OTHER_ART, "a series in the other art"))) + ";\n")
    options, batches, pages = [], [], []
    # The zone finds a page by its place in the list: no number may be missing.
    for number in range(1, max(PAGES) + 1):
        says, answers = PAGES.get(number, PAGES[77])
        batch = 0
        if answers:
            batch = BATCH_FIRST + len(set(b for b, _ in batches))
        for key, target, event in answers:
            option = OPTION_FIRST + len(options)
            options.append("  (%d, NULL, '%s', '%s', %d, %d)" % (option, STF, key, event, target))
            batches.append((batch, option))
        pages.append("  (%d, %d, '', '%s', '%s', %d, 0)" % (CONVERSATION, number, STF, says, batch))
    print("INSERT IGNORE INTO swganh.conversations (id, description) VALUES (%d, 'theater manager');\n" % CONVERSATION)
    print("INSERT IGNORE INTO swganh.conversation_options (id, customText, stf_file, stf_variable, event, pageLink) VALUES\n"
          + ",\n".join(options) + ";\n")
    print("INSERT IGNORE INTO swganh.conversation_option_batches (id, option_id) VALUES\n"
          + ",\n".join("  (%d, %d)" % b for b in batches) + ";\n")
    print("INSERT IGNORE INTO swganh.conversation_pages (conversation_id, page, customText, stfFile, stfVariable, option_batch, animation) VALUES\n"
          + ",\n".join(pages) + ";\n")
    ids = ", ".join(str(m) for m in MANAGERS)
    print("UPDATE swganh.persistent_npcs SET family = %d WHERE id IN (%s);" % (FAMILY_MANAGER, ids))
    print("INSERT INTO swganh.persistent_npc_attributes (npc_id, attribute_id, value, `order`)\n"
          "  SELECT n.id, a.id, '%d', 0 FROM swganh.persistent_npcs n INNER JOIN swganh.attributes a ON (a.name = 'base_conversation')\n"
          "  WHERE n.id IN (%s)\n  ON DUPLICATE KEY UPDATE value = VALUES(value);\n" % (CONVERSATION, ids))
    print("SET FOREIGN_KEY_CHECKS = 1;")


if __name__ == "__main__":
    main()
