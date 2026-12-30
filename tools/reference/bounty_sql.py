#!/usr/bin/env python3
"""Writes migration 358: bounty missions (docs/BOUNTY_HUNTER.md).

    python3 tools/reference/bounty_sql.py > mmoserverdb/migrations/358_bounty_hunter.sql

Beside it: bounty_informants.csv, who tells where a mark is (the list of ZonJaiNezBA, 15 October 2004: swganh wiki, "Bounty Hunter 3 (Source)"; the
rooms, heights and which way they look were worked out from the client's buildings and the terrain), and bounty_places.csv, where marks are found
(town 0) and where they run to (town 1). Change those, or the tables here, not the migration.
"""

import csv
import math
import os

HERE = os.path.dirname(os.path.abspath(__file__))
PLANETS = ["corellia", "dantooine", "dathomir", "endor", "lok", "naboo", "rori", "talus", "tatooine", "yavin4"]
FIRST_INFORMANT = 47513160001       # persistent_npcs, odd numbers
FIRST_MARK = 24001                  # non_persistent_npcs
PROBE, SEEKER = 24900, 24901

SETTINGS = [
    ("offer_spread", 15, "percent that offers differ from what the hunter's strength asks for; reconstructed"),
    ("pay_spread", 10, "percent that the pay of the same strength differs; reconstructed"),
    ("experience", 2, "percent of the pay as bounty hunter experience; wiki, Bounty Hunter 4 and 8 (Source); in 2003 it was 1"),
    ("novice_in_town", 50, "percent of the easy marks that stand in or by a town, the others outside; reconstructed"),
    ("find_10", 420, "seconds until the first report with droid_find_speed 10; wiki, Droid Speed"),
    ("find_50", 240, "with 50; the same"),
    ("find_80", 120, "with 80; the same"),
    ("find_90", 90, "with 90 (a master); the same"),
    ("find_least", 30, "never faster, whatever he wears; reconstructed"),
    ("track_40", 120, "seconds between the reports of a droid that goes on, with droid_track_speed 40; wiki, Droid Tracking Speed"),
    ("track_70", 70, "with 70; the wiki's estimate"),
    ("track_80", 22, "with 80 (a master); the same page"),
    ("track_least", 10, "never faster; reconstructed"),
    ("time_spread", 10, "percent that all these times differ; players' measurements differ by 15 (wiki, Bounty Hunter 21 (Source))"),
    ("tracks_most", 32, "reports more of one droid at most; wiki, Tracking Droids"),
    ("track_uses_up", 1, "1: a droid that goes on is used up like the other. 0: it isn't, as it was until 2005, which hunters and testers called a bug"),
    ("quality_helps", 20, "percent less risk for a droid whose mechanism quality is 100; our own choice"),
    ("lost_after", 30, "seconds until one that gets lost says so; wiki, Using Arakyd Probe Droids"),
    ("probe_lands_least", 10, "metres from the hunter; reconstructed"),
    ("probe_lands_most", 64, "metres; within a diameter of 128 m: wiki, the same page"),
    ("probe_waits", 300, "seconds it waits for its orders; reconstructed"),
    ("hide_most", 550, "metres of the circle in which a mark hides, for droids without any effectiveness; wiki, the same page"),
    ("hide_least", 50, "metres, with an effectiveness of 100; the same"),
    ("hides_within", 500, "metres from the hunter at which a mark stops for good; the same"),
    ("appears_within", 108, "metres at which it can be seen; wiki, Droid Precision"),
    ("body_waits", 600, "seconds a mark stays that its hunter has left alone; reconstructed"),
    ("leaves_least", 300, "seconds after the first report until it moves; wiki, Bounty Mission Type III"),
    ("leaves_most", 720, "the same"),
    ("first_jump", 2000, "metres it is away at once then; the same"),
    ("mark_speed", 182, "metres a minute; the same, and Bounty Hunter 23 (Source)"),
    ("waits_least", 300, "seconds in the town before it leaves the planet; that it does is there, too; the time: reconstructed"),
    ("waits_most", 600, "reconstructed"),
]

# boxes of Investigation (5: a master), tier, on any planet, moves, level, pay
LEVELS = [
    (0, 1, 0, 0, 8, 16, 3000, 8000, "3-4K without a weapon, 8k max payout (wiki, Bounty Hunter 1 and 8 (Source)); levels: reconstructed"),
    (1, 2, 1, 0, 11, 20, 5000, 11000, "levels 11 to 17 paid 8500 to 9000 (Bounty Hunter 21 (Source)), at most 109 XP at 1% (2 (Source))"),
    (2, 2, 1, 1, 11, 20, 5000, 11000, "exactly the same as investigations I (21 (Source))"),
    (3, 3, 1, 1, 20, 30, 9000, 17000, "17k max payout, levels 29 and 30 (8 and 21 (Source))"),
    (4, 3, 1, 1, 22, 35, 12000, 23000, "23k max payout (8 (Source)); levels: reconstructed"),
    (5, 3, 1, 1, 22, 35, 12000, 23000, "as with Investigation IV: reconstructed"),
]

# A mark is as strong as other armed people of its level here: the middle of non_persistent_npcs, and on from level 28 as before (reconstructed).
# level: least and most of each pool, least and most damage, to hit, experience
STRENGTH = [
    (8, 410, 500, 70, 75, 27, 220), (10, 680, 875, 90, 110, 30, 413), (12, 1245, 1550, 125, 135, 30, 520), (14, 2000, 2400, 150, 160, 30, 714),
    (16, 2900, 3500, 160, 170, 31, 1102), (18, 3600, 4400, 170, 180, 35, 1426), (20, 4500, 5500, 190, 200, 40, 1997),
    (22, 5400, 6600, 210, 220, 45, 2295), (24, 6600, 8000, 230, 240, 50, 2498), (26, 7440, 9080, 248, 258, 55, 2747),
    (28, 8200, 9800, 262, 272, 55, 3600), (30, 8800, 10600, 275, 290, 55, 4169), (32, 9400, 11400, 292, 310, 55, 4667),
    (35, 10200, 12400, 315, 335, 55, 5448),
]
# what they fight with, up to level 18 and from 20 on, and how far it reaches
ARMS = [
    ("ranged/pistol/shared_pistol_dl44.iff", "ranged/pistol/shared_pistol_dl44.iff", 35),
    ("ranged/pistol/shared_pistol_cdef.iff", "ranged/pistol/shared_pistol_dh17.iff", 35),
    ("ranged/carbine/shared_carbine_cdef.iff", "ranged/carbine/shared_carbine_e11.iff", 50),
    ("ranged/rifle/shared_rifle_cdef.iff", "ranged/rifle/shared_rifle_t21.iff", 64),
    ("melee/knife/shared_knife_vibroblade.iff", "melee/polearm/shared_polearm_vibro_axe.iff", 5),
]

# who they look like, by tier: small ones, criminals, and those who are armed to the teeth (chosen for the client's texts; reconstructed)
BODIES = {
    1: """commoner_naboo_human_male_02 commoner_naboo_human_female_03 commoner_fat_human_male_01 commoner_old_zabrak_male_01 commoner_naboo_twilek_male_02
          commoner_naboo_twilek_female_01 commoner_tatooine_rodian_male_02 commoner_tatooine_rodian_female_01 commoner_tatooine_bith_male_02
          commoner_tatooine_aqualish_male_04 commoner_tatooine_sullustan_male_03 commoner_naboo_bothan_female_02 commoner_naboo_moncal_male_01
          commoner_tatooine_devaronian_male_02 commoner_tatooine_nikto_male_03 commoner_tatooine_ishitib_male_01 criminal_slicer_human_male_01
          criminal_slicer_human_female_01 hooligan_rodian_male_01 noble_human_male_03 noble_zabrak_female_01""",
    2: """criminal_thug_human_male_01 criminal_thug_human_female_02 criminal_thug_rodian_male_01 criminal_thug_rodian_female_01 criminal_thug_zabrak_male_01
          criminal_thug_zabrak_female_01 criminal_thug_trandoshan_male_01 criminal_thug_trandoshan_female_01 criminal_thug_aqualish_male_01
          criminal_thug_bothan_male_01 criminal_smuggler_human_male_01 criminal_smuggler_human_female_01 criminal_pirate_human_male_01
          criminal_pirate_human_female_01 criminal_organized_twilek_male_01 criminal_organized_twilek_female_01 criminal_swooper_zabrak_male_01
          desperado_bith_male_01 crook_zabrak_female_01 hoodlum_zabrak_male_01 raider_trandoshan_male_01""",
    3: """criminal_assassin_human_male_01 criminal_assassin_human_female_01 bounty_hunter_zabrak_female_01 mercenary_strong_hum_m mercenary_strong_hum_f
          mercenary_strong_rod_m mercenary_strong_tran_m mercenary_elite_hum_m mercenary_elite_hum_f mercenary_elite_nikto_m mercenary_elite_wee_m
          mercenary_destroyer_hum_m mercenary_destroyer_nikto_m mercenary_commander_zab_m brigade_infiltrator_human_female_01 brigade_marine_trandoshan_male_01
          brigade_officer_rodian_male_01 cobral_assassin_twk_male_01 cobral_assassin_twk_female_01 kobola_assassin_zabrak_male_01 kobola_smuggler_trandoshan_male_01""",
}


def text(value):
    return "'" + str(value).replace("\\", "\\\\").replace("'", "''") + "'"


def rows(lines):
    return ",\n".join("  (" + ", ".join(line) + ")" for line in lines) + ";\n"


def table(name):
    with open(os.path.join(HERE, name), encoding="utf-8", newline="") as f:
        return list(csv.DictReader(f))


def main():
    print("""-- Bounty hunters (docs/BOUNTY_HUNTER.md): what their terminals offer, the informants, where the marks are, and the marks themselves.
-- Written by tools/reference/bounty_sql.py: change that, not this.
--
-- Run it together with the new ZoneServer. An older one shows the informants as townspeople who chat; the rest it doesn't know, and an accepted bounty
-- stays in the datapad and leads nowhere. A new one without these tables says so in its log and offers no bounties. Safe to run twice: numbers that were
-- changed stay as they are, and so do bounties somebody is on.
USE swganh;

CREATE TABLE IF NOT EXISTS bounty_settings (
  name VARCHAR(32) NOT NULL PRIMARY KEY,
  value DOUBLE NOT NULL,
  source VARCHAR(255) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

-- "Wiki" is the swganh wiki. "Reconstructed": nobody knew.
INSERT IGNORE INTO bounty_settings (name, value, source) VALUES""")
    print(rows([text(n), str(v), text(s)] for n, v, s in SETTINGS))

    print("""-- What is offered, by the boxes of Investigation (5: a master). tier: whose informants help, and which of the client's texts. The strength of the hunter's
-- weapon and pets says where between least and most.
CREATE TABLE IF NOT EXISTS bounty_levels (
  boxes TINYINT UNSIGNED NOT NULL PRIMARY KEY,
  tier TINYINT UNSIGNED NOT NULL,
  off_world TINYINT(1) NOT NULL,
  moves TINYINT(1) NOT NULL,
  level_least SMALLINT NOT NULL,
  level_most SMALLINT NOT NULL,
  pay_least INT NOT NULL,
  pay_most INT NOT NULL,
  source VARCHAR(255) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8;
INSERT IGNORE INTO bounty_levels (boxes, tier, off_world, moves, level_least, level_most, pay_least, pay_most, source) VALUES""")
    print(rows([str(c) for c in line[:-1]] + [text(line[-1])] for line in LEVELS))

    print("""-- Where marks are found (town 0), all on land, 1.3 km or more from the next town, and where they run to (town 1). Lok's and most of Endor's are in the
-- wilderness, as players found out. The zone looks for clear ground near by when somebody comes. Reconstructed.
CREATE TABLE IF NOT EXISTS bounty_places (
  planet_id TINYINT UNSIGNED NOT NULL,
  town TINYINT(1) NOT NULL,
  x FLOAT NOT NULL,
  z FLOAT NOT NULL,
  PRIMARY KEY (planet_id, town, x, z)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;
INSERT IGNORE INTO bounty_places (planet_id, town, x, z) VALUES""")
    print(rows([str(PLANETS.index(p["planet"])), p["town"], p["x"], p["z"]] for p in table("bounty_places.csv")))

    print("""-- Who a mark can look like. tier 0: any.
CREATE TABLE IF NOT EXISTS bounty_bodies (
  model VARCHAR(255) NOT NULL PRIMARY KEY,
  tier TINYINT UNSIGNED NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8;
INSERT IGNORE INTO bounty_bodies (model, tier) VALUES""")
    print(rows([text("object/mobile/shared_dressed_%s.iff" % body), str(tier)] for tier, all_ in BODIES.items() for body in all_.split()))

    marks, attributes = [], []
    number = FIRST_MARK
    for level, least, most, damage_least, damage_most, hit, experience in STRENGTH:
        for early, late, reach in ARMS:
            marks.append((number, level))
            middle = (least + most) // 2
            values = [(pool, middle) for pool in ("health", "action", "mind")]
            values += [(stat, middle) for stat in ("constitution", "focus", "quickness", "stamina", "strength", "willpower")]
            values += [("ham_min", least), ("ham_max", most), ("damage_min", damage_least), ("damage_max", damage_most), ("tohit", hit), ("xp", experience),
                       ("damage_max_range", reach), ("weapon", "object/weapon/" + (early if level < 20 else late)), ("humanoid", 1), ("is_aggressive", 0),
                       ("is_roaming", 0), ("group_assist", 0), ("respawn_delay", 0)]
            attributes += [(number, "creature_" + name, value) for name, value in values] + [(number, "killer", 1), (number, "stalking", 0)]
            number += 1
    for body in (PROBE, SEEKER):
        attributes += [(body, "creature_" + name, value) for name, value in
                       [("health", 3000), ("action", 3000), ("mind", 3000), ("ham_min", 3000), ("ham_max", 3000), ("is_aggressive", 0), ("is_roaming", 0),
                        ("respawn_delay", 0), ("xp", 0)]]

    print("""-- The marks' strength, five of a level for five kinds of weapons, and the two droids. A mark's looks and name are its bounty's.
INSERT IGNORE INTO non_persistent_npcs (id, family, species_id, loot_group_id, type, stf_variable_id, stf_file_id, level, faction, posture, moodID, state, scale) VALUES""")
    print(rows([[str(n), "8", "1", "1", text("object/mobile/shared_dressed_criminal_thug_human_male_01.iff"), text("criminal"), text("mob/creature_names"), str(level),
                 "1", "0", "0", "0", "1"] for n, level in marks]
               + [[str(PROBE), "8", "1", "1", text("object/mobile/shared_probot.iff"), text("imperial_probot_base"), text("droid_name"), "1", "1", "0", "0", "0", "1"],
                  [str(SEEKER), "8", "1", "1", text("object/mobile/shared_darth_maul_probe_droid.iff"), text("probe_droid"), text("droid_name"), "1", "1", "0", "0", "0", "1"]]))

    print("INSERT IGNORE INTO non_persistent_npc_attributes (npc_id, attribute_id, value, `order`)\n  SELECT v.npc_id, a.id, v.value, 0 FROM (")
    print("    SELECT %d AS npc_id, '%s' AS name, '%s' AS value" % attributes[0])
    print("\n".join("    UNION ALL SELECT %d, '%s', '%s'" % one for one in attributes[1:]))
    print("  ) v JOIN attributes a ON a.name = CONVERT(v.name USING utf8) COLLATE utf8_general_ci;\n")

    print("""CREATE TABLE IF NOT EXISTS bounty_marks (
  npc_id BIGINT UNSIGNED NOT NULL PRIMARY KEY
) ENGINE=InnoDB DEFAULT CHARSET=utf8;
INSERT IGNORE INTO bounty_marks (npc_id) VALUES""")
    print(rows([str(n)] for n, _ in marks))

    print("""-- What is known about the mark of whoever has a bounty; the mission itself is in character_missions. All times are seconds since 1970.
CREATE TABLE IF NOT EXISTS character_bounties (
  character_id BIGINT UNSIGNED NOT NULL PRIMARY KEY,
  tier TINYINT UNSIGNED NOT NULL,
  moves TINYINT(1) NOT NULL DEFAULT 0,
  model VARCHAR(255) NOT NULL,
  npc_id BIGINT UNSIGNED NOT NULL,
  target_player BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT 'not used yet: a player as the mark',
  signature TINYINT(1) NOT NULL DEFAULT 0 COMMENT 'has been to an informant',
  planet_id TINYINT UNSIGNED NOT NULL,
  from_x DOUBLE NOT NULL DEFAULT 0, from_z DOUBLE NOT NULL DEFAULT 0,
  leaves BIGINT NOT NULL DEFAULT 0 COMMENT 'when it runs; 0: it stays, or nobody has found it yet',
  turn_x DOUBLE NOT NULL DEFAULT 0, turn_z DOUBLE NOT NULL DEFAULT 0,
  goal_x DOUBLE NOT NULL DEFAULT 0, goal_z DOUBLE NOT NULL DEFAULT 0,
  gone BIGINT NOT NULL DEFAULT 0 COMMENT 'when it leaves the planet',
  found TINYINT(1) NOT NULL DEFAULT 0,
  hides TINYINT(1) NOT NULL DEFAULT 0 COMMENT 'it stays at place_x, place_z',
  place_x DOUBLE NOT NULL DEFAULT 0, place_z DOUBLE NOT NULL DEFAULT 0,
  probe_due BIGINT NOT NULL DEFAULT 0, probe_lost TINYINT(1) NOT NULL DEFAULT 0,
  seeker_due BIGINT NOT NULL DEFAULT 0, seeker_lost TINYINT(1) NOT NULL DEFAULT 0,
  seeker_stays TINYINT(1) NOT NULL DEFAULT 0, seeker_first TINYINT(1) NOT NULL DEFAULT 1, seeker_left SMALLINT NOT NULL DEFAULT 0
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

-- The informants ("spynet operatives"), where a hunter of October 2004 listed them.
INSERT IGNORE INTO attributes (name, internal, attribute_internal_description) VALUES
  ('informant', 1, 'Tells bounty hunters about their marks: 1 for novices, 2 for Investigation I and II, 3 for the others');
INSERT IGNORE INTO persistent_npcs (id, parentId, family, type, firstName, lastName, posture, moodId, state, cl, faction, oX, oY, oZ, oW, x, y, z, planet_id, stf_variable_id, stf_file_id, scale) VALUES""")
    people = table("bounty_informants.csv")
    lines, tiers = [], []
    for i, one in enumerate(people):
        half = math.radians(float(one["heading"])) / 2
        number = FIRST_INFORMANT + 2 * i
        lines.append([str(number), one["cell"], "2", text("object/mobile/" + one["model"]), text(one["name"]) if one["name"] else "NULL", "NULL", "0", "0", "0", "1", "1", "0",
                      "%.4f" % math.sin(half), "0", "%.4f" % math.cos(half), one["x"], one["y"], one["z"], str(PLANETS.index(one["planet"])),
                      text("spynet_operative"), text("mob/creature_names"), "1"])
        tiers.append((number, one["tier"]))
    print(rows(lines))
    print("INSERT IGNORE INTO persistent_npc_attributes (npc_id, attribute_id, value, `order`)\n  SELECT v.npc_id, a.id, v.tier, 0 FROM (")
    print("    SELECT %d AS npc_id, '%s' AS tier" % tiers[0])
    print("\n".join("    UNION ALL SELECT %d, '%s'" % one for one in tiers[1:]))
    print("  ) v JOIN attributes a ON a.name = 'informant';")


if __name__ == "__main__":
    main()
