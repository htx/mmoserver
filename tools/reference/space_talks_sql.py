#!/usr/bin/env python3
"""Write what space stations and pilots' first trainers say (migration 282_space_talks.sql).

    python3 -I tools/reference/space_talks_sql.py [folder with the client's string/en/conversation] > mmoserverdb/migrations/282_space_talks.sql

The words are the client's own: string/en/conversation/station_<planet>.stf and <planet>_<side>_trainer_1.stf. Here is only which
line is said when, read out of the files' order and meaning: that part is reconstructed. With the folder, every key is looked up and
the lines are printed to stderr, to read them through.

Who does what with the answers: data/script/space/stations.cs and trainers.cs.
"""

import os
import sys

# What a station can say. A share is of the damage: a quarter, half, three quarters, all; None: it can't do that.
STATIONS = {
    1: dict(file="station_corellia", far="s_bf5b2480", greet="s_87bb06cf", land="s_7e77cbe2", where="s_108cc9eb", ok="s_2dc4697a",
            cancel="s_383d79b3", cancelled="s_a98368fb", repair="s_c358d041", much="s_13071055",
            shares=["s_d8f24b5b", "s_37b5c504", "s_82701bb4", "s_61071474"], prices=["s_99824a76", "s_28d56475", "s_c3f09c65", "s_ef7f535a"],
            done=["s_2f8c6a62", "s_9be6fb53", "s_26f0c6f6", "s_4a546bbb"], yes="s_370822d1", no="s_457a7010", declined="s_71a60205",
            bye="s_af84143a", farewell="s_7f59cc25",
            ports=[("Coronet Starport", "s_c3399297", "s_d00437d0"), ("Tyrena Starport", "s_63ccb695", "s_f0f7d52d"),
                   ("Kor Vella Starport", "s_ccc6f3ed", "s_eec4dc6e"), ("Doaba Guerfel Starport", "s_19bf16ff", "s_b596ece0")]),
    2: dict(file="station_talus", far="s_90ab9704", greet="s_8633b901", land="s_f34bcf78", where="s_ff85dbce", ok="s_67820697",
            cancel="s_13cd465", cancelled="s_ec207c14", repair="s_c358d041", much="s_808845f3",
            shares=["s_d082abf0", "s_38572429", "s_5cf3921", "s_ba2af981"], prices=["s_afed720c", "s_69e2af52", "s_b2f28d35", "s_5e5b02dc"],
            done=["s_460e892f"] * 4, yes="s_d70dba34", no="s_4c695dbd", declined="s_494f7626", bye="s_b1f89988", farewell="s_c8613339",
            ports=[("Dearic Starport", "s_9b8f2142", "s_103ebe2f"), ("Nashal Starport", "s_16015565", "s_16dacacf"),
                   ("Talus Imperial Outpost", "s_2902ab38", "s_22f23540")]),
    3: dict(file="station_dantooine", far="s_1b90bd5", greet="s_73a08149", land="s_75f22c97", where="s_688c4b5e", ok="s_bceb6c8c",
            cancel="s_169df3bb", cancelled="s_7e303ed8", repair="s_54c04765", much="s_b22f6cee",
            shares=["s_90ee7f5d", "s_245c7c6d", "s_70876928", None], prices=["s_6b2d605a", "s_2fc5fe5d", "s_89c649f8", None],
            done=["s_5600fd38", "s_4daeb488", "s_26c53da2", None], yes="s_d70dba34", no="s_4c695dbd", declined="s_d3dfb66a",
            bye="s_aec16b0a", farewell="s_9e962746",
            ports=[("a Mining Outpost", "s_9fa6755e", "s_28876db2"), ("a Pirate Outpost", "s_9977dcd9", "s_3ca4bcbc"),
                   ("a Imperial Outpost", "s_6c9d2543", "s_1c95bcfd")]),
    4: dict(file="station_dathomir", far=None, greet="s_767", land="s_769", where="s_771", ok="s_777", cancel="s_781", cancelled="s_783",
            repair="s_797", much="s_839", shares=["s_841", "s_859", None, "s_869"], prices=["s_843", "s_861", None, "s_871"],
            done=["s_847", "s_865", None, "s_875"], yes="s_845", no="s_849", declined="s_857", bye="s_855", farewell="s_857",
            ports=[("Trade Outpost", "s_773", "s_775"), ("Science Outpost", "s_785", "s_787")]),
    5: dict(file="station_endor", far="s_e1c14e1d", greet="s_de3168cf", land="s_25759913", where="s_143e876a", ok="s_895d093", cancel="s_169df3bb",
            cancelled="s_9445899b", repair="s_5f4952b7", much="s_2a121119", shares=["s_8ae30058", "s_c98e000", "s_14897567", "s_70876928"],
            prices=["s_c0d7347d", "s_edc85a49", "s_460bcfda", "s_b68693bb"], done=["s_a22bada4", "s_549ada4b", "s_549ada4b", "s_7bc8f950"],
            yes="s_d70dba34", no="s_4c695dbd", declined="s_3b68a624", bye="s_31e68e8b", farewell="s_eb2adf47",
            ports=[("Research Outpost", "s_695e2019", "s_35417d09"), ("Smuggler's Outpost", "s_c6f610d3", "s_9e0cc5c")]),
    6: dict(file="station_lok", far="s_5d8ae855", greet="s_bc62d0fb", land="s_305434ff", where="s_35f718b7", ok="s_d70dba34", cancel="s_169df3bb",
            cancelled="s_5e3dd46f", repair="s_6c8ffad8", much="s_3538339", shares=["s_bf151ca2", "s_c80840ca", "s_2d1962b", "s_445607d0"],
            prices=["s_d38dd40", "s_360058b6", "s_d47aa2c4", "s_3e88ac8b"], done=["s_60460c5", "s_a6054d56", "s_a6054d56", "s_ce3f3ff6"],
            yes="s_d70dba34", no="s_4c695dbd", declined="s_8a98e9e7", bye="s_169df3bb", farewell="s_96576ff4",
            ports=[("Nym's Stronghold", "s_eb2cfdac", "s_94d99aa4")]),
    7: dict(file="station_naboo", far="s_1951f1c1", greet="s_decdd151", land="s_cebd107d", where="s_4bb1f207", ok="s_2dc4697a",
            cancel="s_f148786f", cancelled="s_be07ed49", repair="s_c358d041", much="s_4b9c311",
            shares=["s_90ee7f5d", "s_4468336c", "s_14897567", "s_70876928"], prices=["s_cb44587c", "s_7f991ab5", "s_a0434258", "s_67f72920"],
            done=["s_f478139", "s_3b9f150e", "s_ca5ee405", "s_5cc333f9"], yes="s_d70dba34", no="s_4c695dbd", declined="s_f918e086",
            bye="s_169df3bb", farewell="s_43af1e95",
            ports=[("Theed Spaceport", "s_c42b6203", "s_8e61aac7"), ("Keren Starport", "s_a716a9c7", "s_cfbc1584"),
                   ("Kaadara Starport", "s_8845528b", "s_14ed557a"), ("Moenia Starport", "s_2f99890c", "s_7cffc9b4")]),
    8: dict(file="station_rori", far=None, greet="s_331", land="s_333", where="s_335", ok="s_341", cancel="s_345", cancelled="s_347",
            repair="s_373", much="s_375", shares=["s_377", "s_389", "s_401", "s_413"], prices=["s_379", "s_391", "s_403", "s_415"],
            done=["s_383", "s_395", "s_407", "s_419"], yes="s_381", no="s_397", declined="s_399", bye="s_385", farewell="s_387",
            ports=[("Narmle Starport", "s_337", "s_339"), ("Restuss Starport", "s_349", "s_351"), ("Rebel Outpost", "s_361", "s_363")]),
    9: dict(file="station_tatooine", far="s_a9ce7ad3", greet="s_a9152d31", land="s_5984746e", where="s_83bace61", ok="s_5e2a2bb1",
            cancel="s_e1ef9209", cancelled="s_1dbd74da", repair="s_6c8ffad8", much="s_35221afe",
            shares=["s_696719e4", "s_6aea6f34", "s_5cf3921", "s_d1076b9d"], prices=["s_eecfecc1", "s_c130a6b8", "s_42648804", "s_7a45c683"],
            done=["s_4d9fae53", "s_b6e0e78d", "s_c5b42136", "s_27445295"], yes="s_d70dba34", no="s_4c695dbd", declined="s_b086bdca",
            bye="s_da196589", farewell="s_333ffc01",
            ports=[("Mos Eisley Starport", "s_ccbc6cf4", "s_ea06a410"), ("Mos Espa Starport", "s_75ba8830", "s_ea06a410"),
                   ("Mos Entha Starport", "s_69ffeefe", "s_ea06a410"), ("Bestine Starport", "s_43d2bcbe", "s_ea06a410")]),
    10: dict(file="station_yavin4", far="s_c3e92bf9", greet="s_a8657d8a", land="s_305434ff", where="s_2b867034", ok="s_2dc4697a",
             cancel="s_b989d1b3", cancelled="s_3aac2f84", repair="s_6c8ffad8", much="s_ac4d2f7b",
             shares=["s_7de495e9", "s_32c93882", "s_e233265e", "s_a3a3ddb5"], prices=["s_4bb8df07"] * 4,
             done=["s_b239081a", "s_7c3eca7b", "s_e5cc8ab2", "s_f3c91859"], yes="s_fdfb1283", no="s_169df3bb", declined="s_ac93ee89",
             bye="s_169df3bb", farewell="s_914cece8",
             ports=[("Mining Outpost", "s_826b822", "s_e6e072e0"), ("Labor Outpost", "s_f4af242d", "s_b942e498"),
                    ("an Imperial Outpost", "s_7afe2900", "s_238a5da3")]),
}

# events of the answers: data/script/space
LAND, REPAIR, SHARE, PAY, PORT, CLEARED = 140, 141, 142, 146, 150, 160
JOIN, SIGN, SHIP = 170, 171, 172
FIRST_CONVERSATION, FIRST_OPTION = 2700, 270000


# The first trainers of the three sides, who stood in the world already without a word to say: persistent_npcs.id, and what each says.
TRAINERS = [
    dict(npc=47244641577, side="rebel", file="tatooine_rebel_trainer_1", greet="s_1622e456", ask="s_7ed5fec3", offer="s_790724e4", yes="s_4101ebdd", joined="s_7d2cd92d", where="s_5bfac9f1", way="s_59dceadb", other="s_57c3f83e", no=None, bye=None),  # Da'la Socuna
    dict(npc=47244641207, side="rebel", file="naboo_rebel_trainer_1", greet="s_2e4fedc2", ask="s_1a0322d9", offer="s_48d7182e", yes="s_616cd1dd", joined="s_65a3e672", where="s_4358efe9", way="s_26bc1385", other="s_8c6a4b66", no=None, bye=None),  # V3-FX
    dict(npc=47244640465, side="rebel", file="corellia_rebel_trainer_1", greet="s_3d8dd8ba", ask="s_866deb6e", offer="s_a2fa88c1", yes="s_c6891c87", joined="s_be7e31b9", where="s_a42932d7", way="s_942f0b27", other="s_150b3020", no=None, bye="s_431ae604"),  # Captain Kreezo
    dict(npc=47513076059, side="imperial", file="tatooine_imperial_trainer_1", greet="s_b7c14c03", ask="s_11fcdd9f", offer="s_6942663f", yes="s_68c831e7", joined="s_1d0e7364", where="s_860c425d", way="s_c19ed115", other="s_966ca13e", no="s_37eb1d12", bye="s_378987b0"),  # Lt. Akal Colzet
    dict(npc=47244640491, side="imperial", file="naboo_imperial_trainer_1", greet="s_5797c779", ask="s_388cfea9", offer="s_550165e", yes="s_b00e89d5", joined="s_1d0e7364", where="s_4358efe9", way="s_b29a803f", other="s_5eba6ff3", no="s_37eb1d12", bye="s_a8755a48"),  # Lt. Barn Sinkko
    dict(npc=47244640731, side="imperial", file="corellia_imperial_trainer_1", greet="s_7dad1c0c", ask="s_62027e5", offer="s_a8d68602", yes="s_55f35dd9", joined="s_e99f26f3", where="s_4358efe9", way="s_4bb6ea28", other="s_67b99efb", no="s_7f96a397", bye="s_28d99e75"),  # Hakasha Sireen
    dict(npc=47244640855, side="neutral", file="tatooine_privateer_trainer_1", greet="s_9fdd7cf3", ask="s_681e480d", offer="s_62f16f7a", yes="s_429872ac", joined="s_ce52ddaa", where="s_4358efe9", way="s_7425c603", other="s_35047e82", no="s_2883b989", bye="s_541c2f70"),  # Dravis
    dict(npc=47244640631, side="neutral", file="naboo_privateer_trainer_1", greet="s_465e6eeb", ask="s_36a4e374", offer="s_c19e20c9", yes="s_9817b9bb", joined="s_b24af40a", where="s_4358efe9", way="s_a49a3700", other="s_7217d77", no="s_4c695dbd", bye="s_8853a92c"),  # Captain Dinge
    dict(npc=47244640315, side="neutral", file="corellia_privateer_trainer", greet="s_f518ba4f", ask="s_e107077e", offer="s_63a61222", yes="s_e258dc9b", joined="s_4e95069b", where="s_5e4ebfca", way="s_198b5a97", other="s_15502961", no="s_deaabd84", bye="s_746a1bed"),  # Sergeant Rhea
]


def text(value):
    return "'" + value.replace("'", "''") + "'"


class Talk:
    """Collects the pages and answers of the conversations."""

    def __init__(self, folder):
        self.pages, self.options, self.batches, self.names = [], [], [], []
        self.folder, self.strings = folder, {}

    def look(self, file, key):
        if not self.folder:
            return ""
        if file not in self.strings:
            sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "client"))
            import stf
            self.strings[file] = dict(stf.read(os.path.join(self.folder, file + ".stf")))
        if key not in self.strings[file]:
            sys.exit("%s has no %s" % (file, key))
        return self.strings[file][key]

    def begin(self, number, name, file):
        self.number, self.file = number, file
        self.names.append("(%d, %s)" % (number, text(name)))
        print("\n== %d %s" % (number, name), file=sys.stderr)

    # the numbers of a conversation's answers begin after this one
    def first_option(self, number):
        return FIRST_OPTION + (number - FIRST_CONVERSATION) * 1000

    # 'answers': (key, event, next page)
    def page(self, page, key, answers=(), custom=""):
        batch = 0
        print("  %d: %s" % (page, custom or self.look(self.file, key).replace("\n", " ")[:150]), file=sys.stderr)
        if answers:
            batch = FIRST_OPTION + (self.number - FIRST_CONVERSATION) * 100 + page
            for i, (answer, event, then) in enumerate(answers):
                option = self.first_option(self.number) + page * 10 + i
                words, file, name = ("", "conversation/" + self.file, answer) if not answer.startswith("=") else (answer[1:], "", "")
                self.options.append("(%d, %s, %s, %s, %d, %d)" % (option, text(words), text(file), text(name), event, then))
                self.batches.append("(%d, %d)" % (batch, option))
                print("       [%d -> %d] %s" % (event, then, words or self.look(self.file, answer)[:110]), file=sys.stderr)
        self.pages.append("(%d, %d, %s, %s, %s, %d, 0)" % (
            self.number, page, text(custom), text("" if custom else "conversation/" + self.file), text("" if custom else key), batch))


def main():
    talk = Talk(sys.argv[1] if len(sys.argv) > 1 else None)

    for number, s in sorted(STATIONS.items()):
        talk.begin(FIRST_CONVERSATION + number, "Space station: " + s["file"][8:], s["file"])
        # the pages stations.cs names: 1 near, 2 too far, 3 where to, 4 how much, 5-8 the prices, 9-12 done, 13 to 17 the ends, 18.. the ports. The server
        # counts them: none may be left out
        talk.page(1, s["greet"], [(s["land"], LAND, 3), (s["repair"], REPAIR, 4), (s["bye"], 0, 14)])
        if s["far"]:
            talk.page(2, s["far"])
        else:
            talk.page(2, "", custom="You are too far away. Fly closer.")
        talk.page(3, s["where"], [(port[1], PORT + i, 18 + i) for i, port in enumerate(s["ports"])] + [(s["cancel"], 0, 15)])
        talk.page(4, s["much"], [(key, SHARE + i, 5 + i) for i, key in enumerate(s["shares"]) if key] + [(s["bye"], 0, 14)])
        for i in range(4):
            if s["shares"][i]:
                talk.page(5 + i, s["prices"][i], [(s["yes"], PAY + i, 9 + i), (s["no"], 0, 13)])
                talk.page(9 + i, s["done"][i])
            else:
                talk.page(5 + i, "", custom="-")
                talk.page(9 + i, "", custom="-")
        talk.page(13, s["declined"])
        talk.page(14, s["farewell"])
        talk.page(15, s["cancelled"])
        talk.page(16, "", custom="You do not have enough credits.")
        talk.page(17, "", custom="There is no damage on your ship.")
        for i, port in enumerate(s["ports"]):
            talk.page(18 + i, port[2], [(s["ok"], CLEARED + i, 0), (s["cancel"], 0, 15)])

    for i, t in enumerate(TRAINERS):
        talk.begin(FIRST_CONVERSATION + 20 + i, "Pilots' trainer: " + t["file"], t["file"])
        no = t["no"] or "=Not now."
        # the pages trainers.cs names: 1 to somebody new, 2 the offer, 3 he is in, 4 where the ship is, 5 no, 6 to somebody else's pilot,
        # 7 to one of his own
        talk.page(1, t["greet"], [(t["ask"], JOIN, 2), (no, 0, 5)])
        talk.page(2, t["offer"], [(t["yes"], SIGN, 3), (no, 0, 5)])
        talk.page(3, t["joined"], [(t["where"], SHIP, 4)])
        talk.page(4, t["way"])
        talk.page(5, t["bye"] or "", custom="" if t["bye"] else "Come back when you have made up your mind.")
        talk.page(6, t["other"])
        talk.page(7, t["other"], [(t["where"], SHIP, 4)])

    first, last = FIRST_CONVERSATION, FIRST_CONVERSATION + 99
    print("""-- What space stations and the pilots' first trainers say (docs/SPACE.md). Written by tools/reference/space_talks_sql.py: edit that, not
-- this. The words are the client's (string/en/conversation), who says which when is reconstructed.
--
-- Needs migration 281. Safe to run twice.
USE swganh;

DELETE FROM conversation_pages WHERE conversation_id BETWEEN %d AND %d;
DELETE FROM conversation_option_batches WHERE id BETWEEN %d AND %d;
DELETE FROM conversation_options WHERE id BETWEEN %d AND %d;
""" % (first, last, FIRST_OPTION, FIRST_OPTION + 9999, FIRST_OPTION, FIRST_OPTION + 99999))
    print("INSERT IGNORE INTO conversation_event_types (id, description) VALUES")
    events = [(LAND, "space station: land"), (REPAIR, "space station: repair")] + [(SHARE + i, "space station: repair %d %%" % (25 * i + 25)) for i in range(4)]
    events += [(PAY + i, "space station: pay for %d %%" % (25 * i + 25)) for i in range(4)] + [(PORT + i, "space station: starport %d" % i) for i in range(8)]
    events += [(CLEARED + i, "space station: land at starport %d" % i) for i in range(8)]
    events += [(JOIN, "pilots' trainer: asks"), (SIGN, "pilots' trainer: joins"), (SHIP, "pilots' trainer: where is the ship")]
    print(",\n".join("  (%d, %s)" % (n, text(d)) for n, d in events) + ";")
    for table, columns, rows in (("conversations", "id, description", talk.names),
                                 ("conversation_pages", "conversation_id, page, customText, stfFile, stfVariable, option_batch, animation", talk.pages),
                                 ("conversation_options", "id, customText, stf_file, stf_variable, event, pageLink", talk.options),
                                 ("conversation_option_batches", "id, option_id", talk.batches)):
        print("\nREPLACE INTO %s (%s) VALUES\n  %s;" % (table, columns, ",\n  ".join(rows)))

    print("""
-- the starports in the order of the answers
CREATE TABLE IF NOT EXISTS space_station_ports (
  station INT UNSIGNED NOT NULL,
  answer TINYINT UNSIGNED NOT NULL,
  port VARCHAR(64) NOT NULL COMMENT 'terminals.dataStr',
  PRIMARY KEY (station, answer)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;
DELETE FROM space_station_ports;
INSERT INTO space_station_ports (station, answer, port) VALUES
  %s;

CREATE TABLE IF NOT EXISTS pilot_trainers (
  npc BIGINT(20) UNSIGNED NOT NULL COMMENT 'persistent_npcs.id',
  conversation INT UNSIGNED NOT NULL,
  side VARCHAR(16) NOT NULL COMMENT 'rebel, imperial or neutral',
  skill VARCHAR(64) NOT NULL COMMENT 'what he teaches first',
  kit VARCHAR(40) NOT NULL COMMENT 'ship_kits.kit: the ship he gives',
  PRIMARY KEY (npc)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;
REPLACE INTO pilot_trainers (npc, conversation, side, skill, kit) VALUES
  %s;

-- They speak by script now, and people can talk to them.
UPDATE persistent_npcs n JOIN pilot_trainers t ON t.npc = n.id SET n.family = 13;
INSERT INTO persistent_npc_attributes (npc_id, attribute_id, value, `order`)
  SELECT t.npc, a.id, t.conversation, 0 FROM pilot_trainers t JOIN attributes a ON a.name = 'base_conversation'
  ON DUPLICATE KEY UPDATE value = VALUES(value);

INSERT INTO config_zone_scripts (planet_id, file, priority)
  SELECT p.planet_id, s.file, 0 FROM planet p
    JOIN (SELECT 'script/space/trainers.cs' AS file, 0 AS above UNION SELECT 'script/space/stations.cs', 1) s ON s.above = (p.name LIKE 'space\\_%%')
   WHERE (p.planet_id < 10 OR p.planet_id IN (SELECT zone FROM space_stations))
     AND NOT EXISTS (SELECT 1 FROM config_zone_scripts c WHERE c.planet_id = p.planet_id AND c.file = s.file);""" % (
        ",\n  ".join("(%d, %d, %s)" % (n, i, text(p[0])) for n, s in sorted(STATIONS.items()) for i, p in enumerate(s["ports"])),
        ",\n  ".join("(%d, %d, %s, %s, %s)" % (t["npc"], FIRST_CONVERSATION + 20 + i, text(t["side"]),
                                               text({"rebel": "pilot_rebel_navy_novice", "imperial": "pilot_imperial_navy_novice", "neutral": "pilot_neutral_novice"}[t["side"]]),
                                               text({"rebel": "basic_z95", "imperial": "basic_tiefighter", "neutral": "basic_hutt_light"}[t["side"]]))
                     for i, t in enumerate(TRAINERS))))


if __name__ == "__main__":
    main()
