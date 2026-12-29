#!/usr/bin/env python3
"""Write the stations where pilots declare for their side (docs/SPACE.md, "Players against players").

    python3 -I tools/reference/declarations_sql.py <extracted folder> > mmoserverdb/migrations/346_declarations.sql

The folder has datatables/clientpoi/clientpoi.iff and string/en/conversation of the client. Which stations there are and where is in the first, what they say in
pvp_station_imperial.stf and pvp_station_rebel.stf; which line is said when follows from their meaning. The same table has the places of the three stations of kessel_sql.py,
which had been guessed.
"""

import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [HERE, os.path.join(HERE, "..", "client")]
import datatable  # noqa: E402
from space_talks_sql import Talk, text  # noqa: E402

ZONES = {"space_corellia": 10, "space_dantooine": 12, "space_dathomir": 13, "space_endor": 14, "space_lok": 19, "space_naboo": 20, "space_yavin4": 24}
# the client's name of the place, and whose it is
IMPERIAL, REBEL = 2714, 2715
STATIONS = [("corellia_a", REBEL), ("corellia_b", REBEL), ("dant_a", REBEL), ("dant_b", REBEL), ("dant_c", IMPERIAL), ("dant_d", IMPERIAL), ("dath_a", IMPERIAL), ("dath_b", IMPERIAL),
            ("endor_a", IMPERIAL), ("endor_b", IMPERIAL), ("lok_a", REBEL), ("lok_b", IMPERIAL), ("naboo_d", IMPERIAL), ("yavin4_a", IMPERIAL), ("yavin4_b", IMPERIAL), ("yavin4_c", IMPERIAL)]
FIRST_STATION = 14
KESSEL = {11: "battlefield_rebel", 12: "battlefield_imperial", 13: "battlefield_neutral"}
RADIUS, COMES_OUT = 600, 1000
# patrols of 283 that were beside one of these: zone, kit, where they were and where they are now
AWAY = [(10, "blacksun_fighter_s01_tier1", (-536, -400, -898), (268, -1023, -799)), (24, "imp_tie_fighter_tier4", (-984, -400, -174), (-2098, -460, -296))]

DECLARE = 220
YES, NO, MEANS, LONG = "370822d1", "457a7010", "dd67013", "626fe576"
TALKS = {
    IMPERIAL: dict(name="Space station: declares Imperial pilots", file="pvp_station_imperial", welcome="afe52489", done="7b492de4", means="25329880", no="1e8d6243", all="3a7768e6", notall="ef2a0e9c",
                   long="41ebf230", other="f48e8567", nobody="2e491159", busy="e8cb2563"),
    REBEL: dict(name="Space station: declares Rebel pilots", file="pvp_station_rebel", welcome="e7fb4e63", done="62e7ee", means="d2cd41a5", no="b780e818", all="dc5b544f", notall="e4046084", long="392e22",
                other="514ace33", nobody="17456755", busy="223d8c5f"),
}


def number(x):
    return "%g" % round(x, 1)


def main(folder):
    columns, rows = datatable.read(os.path.join(folder, "datatables/clientpoi/clientpoi.iff"))
    places = {r[0].split(":")[1]: (ZONES.get(r[2]), r[4:7]) for r in rows}

    def comes_out(place):
        far = sum(p * p for p in place) ** 0.5
        # towards the middle of the system; from one that is there, away from it
        return [p * (1 - COMES_OUT / far) for p in place] if far > 2 * COMES_OUT else [place[0], place[1], place[2] + COMES_OUT]

    stations = []
    for i, (name, talk) in enumerate(STATIONS):
        zone, place = places[name]
        side = "rebel" if talk == REBEL else "imperial"
        stations.append("(%d, %d, %d, 'spacestation_%s', 'object/ship/shared_spacestation_%s.iff', %s, %s, %d, %d)" % (
            FIRST_STATION + i, zone, zone, side, side, ", ".join(map(number, place)), ", ".join(map(number, comes_out(place))), RADIUS, talk))

    talk = Talk(os.path.join(folder, "string/en/conversation"))
    for conversation, s in sorted(TALKS.items()):
        talk.begin(conversation, s["name"], s["file"])
        # the pages that data/script/space/declarations.cs names
        yes, no, long = ("s_" + YES, DECLARE, 2), ("s_" + NO, 0, 4), ("s_" + LONG, 0, 6)
        talk.page(1, "s_" + s["welcome"], [yes, ("s_" + MEANS, 0, 3), no])
        talk.page(2, "s_" + s["done"])
        talk.page(3, "s_" + s["means"], [("s_" + s["all"], 0, 5), long, yes, no])
        talk.page(4, "s_" + s["no"])
        talk.page(5, "s_" + s["notall"], [yes, long, no])
        talk.page(6, "s_" + s["long"], [yes, ("s_" + s["all"], 0, 5), no])
        talk.page(7, "s_48f82131")
        talk.page(8, "s_" + s["other"])
        talk.page(9, "s_" + s["nobody"])
        talk.page(10, "s_358253b2")
        talk.page(11, "s_" + s["busy"], [("s_32da2cf3", 0, 12)] if conversation == REBEL else [])
        talk.page(12, "s_1ef0f7f" if conversation == REBEL else "", custom="" if conversation == REBEL else "-")
        talk.page(13, "", custom="You have declared already, pilot.")
        talk.page(14, "", custom="This isn't your ship. We only take its owner's word for it.")

    print("""-- The stations where pilots of the Rebels and the Empire declare for their side (docs/SPACE.md, "Players against players"), and those that let pilots into the Kessel system where the
-- client's map has them. Written by tools/reference/declarations_sql.py: edit that, not this. Where they are and what they say is the client's.
--
-- Needs migrations 311 and 335. Safe to run twice; after 335 is run again this one has to be too.
USE swganh;

ALTER TABLE space_stations ADD COLUMN IF NOT EXISTS conversation INT UNSIGNED NOT NULL DEFAULT 0 COMMENT '0: 2700 and its id';
ALTER TABLE ships ADD COLUMN IF NOT EXISTS declared TINYINT UNSIGNED NOT NULL DEFAULT 0 COMMENT 'while it flies: its owner has declared for his side as a pilot, until he lands';
REPLACE INTO space_stations (id, zone, lands_on, name_key, model, x, y, z, arrive_x, arrive_y, arrive_z, radius, conversation) VALUES
  %s;""" % ",\n  ".join(stations))
    for station, name in sorted(KESSEL.items()):
        place = places[name][1]
        print("UPDATE space_stations SET x = %s, y = %s, z = %s, arrive_x = %s, arrive_y = %s, arrive_z = %s WHERE id = %d;" % (*map(number, place), *map(number, comes_out(place)), station))
    for zone, kit, was, now in AWAY:
        print("UPDATE space_spawns SET x = %d, y = %d, z = %d WHERE zone = %d AND kit = %s AND x = %d AND y = %d AND z = %d;" % (*now, zone, text(kit), *was))
    first, last = IMPERIAL, REBEL
    print("""
INSERT IGNORE INTO conversation_event_types (id, description) VALUES (%d, 'space station: declares for his side');
DELETE FROM conversation_pages WHERE conversation_id BETWEEN %d AND %d;
DELETE FROM conversation_option_batches WHERE id BETWEEN %d AND %d;
DELETE FROM conversation_options WHERE id BETWEEN %d AND %d;""" % (DECLARE, first, last, talk_first(first, 100), talk_first(last + 1, 100) - 1, talk_first(first, 1000), talk_first(last + 1, 1000) - 1))
    for table, names, lines in (("conversations", "id, description", talk.names), ("conversation_pages", "conversation_id, page, customText, stfFile, stfVariable, option_batch, animation", talk.pages),
                                ("conversation_options", "id, customText, stf_file, stf_variable, event, pageLink", talk.options), ("conversation_option_batches", "id, option_id", talk.batches)):
        print("REPLACE INTO %s (%s) VALUES\n  %s;" % (table, names, ",\n  ".join(lines)))
    print("""
INSERT INTO config_zone_scripts (planet_id, file, priority)
  SELECT DISTINCT s.zone, 'script/space/declarations.cs', 0 FROM space_stations s
   WHERE s.conversation <> 0 AND NOT EXISTS (SELECT 1 FROM config_zone_scripts c WHERE c.planet_id = s.zone AND c.file = 'script/space/declarations.cs');""")


def talk_first(conversation, each):
    return 270000 + (conversation - 2700) * each


if __name__ == "__main__":
    if len(sys.argv) != 2:
        sys.exit(__doc__)
    main(sys.argv[1])
