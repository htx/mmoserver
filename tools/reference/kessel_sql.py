#!/usr/bin/env python3
"""Write the Kessel system (docs/SPACE.md, "Masters"): the stations that let pilots into it, and the ships there.

    python3 -I tools/reference/kessel_sql.py <extracted folder> > mmoserverdb/migrations/335_kessel.sql

The folder is the one pilot_missions_sql.py wants. Names, models and words are the client's; who lets whom in, near which points of the galaxy map, whom one meets, how the
corvettes fly and what they and the gunboats bring is as the SWG wiki has it ("Kessel system", "Corellian Corvette (space)", "Assault Gunboat"). Places and strengths are reconstructed.
"""

import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [HERE, os.path.join(HERE, "..", "client")]
import pilot_later_sql as later  # noqa: E402
import pilot_missions_sql as first  # noqa: E402
from space_pirates_sql import PART_COLUMNS, part, text  # noqa: E402
from space_talks_sql import Talk  # noqa: E402

ZONE = 18

# Migration 346 (declarations_sql.py) has put them where the client's map has them.
# number, zone, name, model, place, side. The first is 7200 m from Dantooine's Wrath, the third 6200 m from Dathomir's Vitality, the second near the Durillium Sea.
STATIONS = [(11, 12, "spacestation_rebel", "rebel", (4200, 3100, 1900), "rebel"), (12, 14, "spacestation_imperial", "imperial", (6200, -1900, 5600), "imperial"),
            (13, 13, "spacestation_neutral", "neutral", (-6600, 3900, 3900), "neutral")]
LET_THROUGH = 188

# the pages stations.cs names; None: that can't be
TALKS = {
    11: dict(file="battlefield_entry_station_rebel", greet="6aebdf84", far="3b257674", imperial="514ace33", rebel=None, neutral="33f71018", nobody="17456755", civilian="2103c96f",
             luck="a80d9308", ask="359fde4", bye="1bd14e67"),
    12: dict(file="battlefield_entry_station_imperial", greet="a136b7d3", far="48f82131", imperial=None, rebel="33077605", neutral="33f71018", nobody="2e491159", civilian="358253b2",
             luck="a80d9308", ask="597d7f95", bye="1bd14e67"),
    13: dict(file="battlefield_entry_station_neutral", greet="729b53ce", far="3b257674", imperial="993453d7", rebel="45e440c8", neutral=None, nobody="3693fe50", civilian="3693fe50",
             luck="f61543c9", ask="c4588d4d", bye="5755f403"),
}

# as in pilot_later_sql.py: the kit and the client's name, whom it attacks at sight
FIGHTERS = {
    "kessel_tie_interceptor": ("imp_tie_interceptor", "rebel"), "kessel_tie_advanced": ("imp_tie_advanced", "rebel"), "kessel_tie_aggressor": ("imp_tie_aggressor", "rebel"),
    "kessel_tie_oppressor": ("imp_tie_oppressor", "rebel"), "kessel_imperial_gunboat": ("imp_imperial_gunboat", "rebel"),
    "kessel_xwing": ("reb_xwing", "imperial"), "kessel_ywing": ("reb_ywing", "imperial"), "kessel_awing": ("reb_awing", "imperial"), "kessel_bwing": ("reb_bwing", "imperial"),
    "kessel_rebel_gunboat": ("reb_gunboat", "imperial"),
    "kessel_blacksun_fighter": ("blacksun_fighter_s01", "all"), "kessel_blacksun_bomber": ("blacksun_bomber_s01", "all"),
}
IMPERIALS = ("kessel_tie_interceptor", "kessel_tie_advanced", "kessel_tie_aggressor", "kessel_tie_oppressor", "kessel_imperial_gunboat")
REBELS = ("kessel_xwing", "kessel_ywing", "kessel_awing", "kessel_bwing", "kessel_rebel_gunboat")
# where they patrol, and how many
PATROLS = [
    ("kessel_tie_interceptor", (-5400, 2200, -1500), 4), ("kessel_tie_advanced", (-2600, -2100, -4600), 3), ("kessel_tie_aggressor", (-900, 4300, -5200), 3),
    ("kessel_tie_oppressor", (3900, -300, -4500), 3), ("kessel_tie_interceptor", (5600, 3100, -900), 4), ("kessel_imperial_gunboat", (-6100, -3300, 1200), 2),
    ("kessel_xwing", (5200, -3900, 1300), 4), ("kessel_awing", (1500, 4900, 5000), 4), ("kessel_ywing", (-3300, 900, 4300), 3),
    ("kessel_bwing", (2900, -1500, 5700), 3), ("kessel_xwing", (-5800, 4600, 3600), 4), ("kessel_rebel_gunboat", (600, -5600, 2500), 2),
    ("kessel_blacksun_fighter", (300, 900, 800), 3), ("kessel_blacksun_bomber", (6300, 700, 3300), 2)]
GUNBOAT_BRINGS = 26000

# the corvettes: kit, name, side
CORVETTES = [("kessel_corvette_imperial", "imp_corellian_corvette_tier5", "imperial", "rebel"), ("kessel_corvette_rebel", "corellian_corvette", "rebel", "imperial")]
# A bolt of a good gun of the eighth level does about 2,300, so a turret takes 9 of them, the big parts 18, once the shields are down.
CORVETTE = dict(hull=60000, shield=60000, recharge=800, part=(12000, 30000), turret=(5000, 15000), small=(240, 360), large=(340, 520), speed=15, radius=75, brings=43000)


def talks(folder):
    talk = Talk(os.path.join(folder, "string/en/conversation"))
    for number, s in sorted(TALKS.items()):
        talk.begin(2700 + number, "Space station: to Kessel, " + STATIONS[number - 11][5], s["file"])
        for page, what in enumerate(("greet", "far", "imperial", "rebel", "neutral", "nobody", "civilian", "luck"), 1):
            answers = [("s_" + s["ask"], LET_THROUGH, 8), ("s_" + s["bye"], 0, 0)] if what == "greet" else []
            talk.page(page, "s_" + s[what] if s[what] else "", answers, custom="" if s[what] else "-")
    return talk


def corvettes(folder):
    c = CORVETTE
    small, turret = dict(zip(("armor", "hits"), c["part"])), dict(zip(("armor", "hits"), c["turret"]))
    kits, parts, npcs = [], [], []
    for kit, name, side, enemy in CORVETTES:
        kits.append("(%s, 'corvette', 'object/ship/shared_corvette.iff', '', '', 'space/ship_names', %s, %d, %d, '', 0)" % (text(kit), text(name), c["hull"], c["radius"]))
        parts += [
            part(kit, 0, "rct_generic", mass=30000, output=90000, **small),
            part(kit, 1, "eng_generic", energy=18000, mass=35000, speed=c["speed"], acceleration=2, braking=2, yaw=0.12, pitch=0.12, roll=0.05, yaw_acceleration=0.1,
                 pitch_acceleration=0.1, roll_acceleration=0.05, **small),
            part(kit, 2, "shd_generic", energy=15000, mass=20000, front=c["shield"], back=c["shield"], recharge=c["recharge"], **small),
            part(kit, 9, "bdg_generic", mass=10000, **small)]
        for slot in range(12, 20):
            low, high = c["small" if slot < 16 else "large"]
            parts.append(part(kit, slot, "wpn_corvette_turret_sm_s01", energy=2000, mass=5000, min_damage=low, max_damage=high, on_shields=0.5, on_armor=0.5, shot_seconds=1.1, **turret))
        npcs.append("(%s, %s, %s, %s, 1500, %d, 5000, 10000, 5, 100, 0, 0.026, 0)" % (text(kit), text("corellian_corvette"), text(side), text(enemy), c["brings"]))
    print("""
-- The corvettes: too big to break as a whole, only part by part.
REPLACE INTO ship_kits (kit, chassis, model, device_model, device_name, name_file, name_key, hull, radius, certificate, starter) VALUES
  %s;
DELETE FROM ship_kit_parts WHERE kit IN (%s);
INSERT INTO ship_kit_parts (%s) VALUES
  %s;
REPLACE INTO space_npcs (kit, type, side, enemy, sight, experience, min_credits, max_credits, part_level, part_percent, attackers, spread, pause_seconds) VALUES
  %s;
-- The fifth gun is below it, those on its sides reach a bit up and down.
UPDATE ship_turrets SET min_pitch = 0, max_pitch = 90 WHERE chassis = 'corvette' AND slot = 17;
UPDATE ship_turrets SET min_pitch = -35, max_pitch = 35 WHERE chassis = 'corvette' AND slot IN (18, 19);""" % (
        ",\n  ".join(kits), ", ".join(text(k[0]) for k in CORVETTES), ", ".join(PART_COLUMNS), ",\n  ".join(parts), ",\n  ".join(npcs)))


def main(folder):
    talk = talks(folder)
    print("""-- The Kessel system (docs/SPACE.md, "Masters"): three stations that let pilots of their side in, the ships there and the two corvettes that cross it.
-- Written by tools/reference/kessel_sql.py: edit that, not this. The scripts are data/script/space/stations.cs and corvettes.cs, the zone is data/config/space_light1.cfg.
--
-- Needs migrations 296 and 331. Safe to run twice; after 282 or 283 is run again this one has to be too.
USE swganh;

ALTER TABLE space_stations ADD COLUMN IF NOT EXISTS side VARCHAR(16) NOT NULL DEFAULT '' COMMENT 'it doesn''t land anybody, but lets pilots of this side into the system lands_on';
REPLACE INTO space_stations (id, zone, lands_on, name_key, model, x, y, z, arrive_x, arrive_y, arrive_z, radius, side) VALUES
  %s;
""" % ",\n  ".join("(%d, %d, %d, %s, 'object/ship/shared_spacestation_%s.iff', %d, %d, %d, %d, %d, %d, 600, %s)" % (
        n, zone, ZONE, text(name), model, *place, *(p * 0.85 for p in place), text(side)) for n, zone, name, model, place, side in STATIONS))
    print("INSERT IGNORE INTO conversation_event_types (id, description) VALUES (%d, 'space station: to the Kessel system');" % LET_THROUGH)
    print("""DELETE FROM conversation_pages WHERE conversation_id BETWEEN 2711 AND 2713;
DELETE FROM conversation_option_batches WHERE id BETWEEN 271100 AND 271399;
DELETE FROM conversation_options WHERE id BETWEEN 281000 AND 283999;""")
    for table, columns, rows in (("conversation_pages", "conversation_id, page, customText, stfFile, stfVariable, option_batch, animation", talk.pages),
                                 ("conversation_options", "id, customText, stf_file, stf_variable, event, pageLink", talk.options),
                                 ("conversation_option_batches", "id, option_id", talk.batches), ("conversations", "id, description", talk.names)):
        print("REPLACE INTO %s (%s) VALUES\n  %s;" % (table, columns, ",\n  ".join(rows)))

    those = {}
    for kit, (name, _) in FIGHTERS.items():
        chassis, model, side, weight, radius, *what = later.BASES[name]
        strength = later.turreted(*later.GUNSHIPS[5], chassis, 28) if what else later.FIGHTERS[5]
        known = "%s_tier5" % name
        those[kit] = ("%s_tier5" % chassis, model, side, weight, radius, strength, known)
    print("\n-- Who patrols there: of the fifth level.")
    first.write_ships(folder, those)
    for enemy in ("rebel", "imperial"):
        print("UPDATE space_npcs SET enemy = %s WHERE kit IN (%s);" % (text(enemy), ", ".join(text(k) for k, (_, e) in FIGHTERS.items() if e == enemy)))
    print("UPDATE space_npcs SET experience = %d WHERE kit IN ('kessel_imperial_gunboat', 'kessel_rebel_gunboat');" % GUNBOAT_BRINGS)
    print("DELETE FROM space_spawns WHERE zone = %d;\nINSERT INTO space_spawns (zone, kit, x, y, z, radius, ships, respawn_seconds) VALUES\n  %s;" % (
        ZONE, ",\n  ".join("(%d, %s, %d, %d, %d, 700, %d, 240)" % (ZONE, text(kit), *place, count) for kit, place, count in PATROLS)))
    corvettes(folder)
    print("""
INSERT INTO config_zone_scripts (planet_id, file, priority)
  SELECT %d, s.file, 0 FROM (SELECT 'script/space/cargo.cs' AS file UNION ALL SELECT 'script/space/missions.cs' UNION ALL SELECT 'script/space/corvettes.cs') s
   WHERE NOT EXISTS (SELECT 1 FROM config_zone_scripts c WHERE c.planet_id = %d AND c.file = s.file);""" % (ZONE, ZONE))


if __name__ == "__main__":
    if len(sys.argv) != 2:
        sys.exit(__doc__)
    main(sys.argv[1])
