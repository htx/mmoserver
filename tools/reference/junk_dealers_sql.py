#!/usr/bin/env python3
"""Writes migration 127: the junk dealers, what they buy, and the loot kits.

    python3 tools/reference/junk_dealers_sql.py > mmoserverdb/migrations/127_junk_dealers.sql

Sources:
- Conversations: the client's string/en/conversation/junk_*.stf (Publish 14;
  its keys only). The files have the lines, not their order, which is
  reconstructed from what they say.
- Where the dealers stand, what each kind buys, how the kits work and their
  parts: the swganh wiki's "Junk Dealers (Game Mechanics)", its page for each
  planet, "Loot Kits (Game Mechanics)" and the page of each kit. It gives the
  named dealers' places except Nado's (the Mos Espa dealer who stands in
  Watto's shop) and the Theed Dender's (one of the Theed dealers), and says that
  which of the others bought what is no longer known: they take turns here.
- junk_dealers.csv: those places, and for the ones indoors the building's
  cell, their place in it and the way they face (its middle), worked out from
  the client's world snapshots and floors. junk_items.csv: what can be sold (the
  client's templates and their names), to which kind of buyer.
RECONSTRUCTED, data to tune: every price (the wiki: "very little information
exists"; it suggests about 175 credits for the best weapon), which NPCs drop
what and how often, and the NPCs' models and facing.
"""

import csv
import math
import os

HERE = os.path.dirname(os.path.abspath(__file__))
PLANETS = {"Corellia": 0, "Dantooine": 1, "Dathomir": 2, "Endor": 3, "Lok": 4, "Naboo": 5, "Rori": 6, "Talus": 7,
           "Tatooine": 8, "Yavin 4": 9}
ITEM_TYPE_FIRST = 3201
NPC_FIRST = 47513086001
CONVERSATION_FIRST = 110
OPTION_FIRST = 3001
BATCH_FIRST = 3001
FAMILY_NPC = 12         # NpcFamily_JunkDealer
SELL, KIT = 30, 31      # conversation events: the sale window; 31-35 a kit
LOOT = "object/tangible/loot/"
KITS = ["orange_rug", "blue_rug", "sculpture", "light_table", "gong"]    # events 31, 32, ...

# What each dealer buys (junk_items.csv, buyer).
BUYS = {
    "generic": "misc", "arms": "arms", "finery": "finery",
    "nado": "misc", "sneg": "arms,misc", "ollobo": "arms,finery", "nathan": "jawa", "quich": "jedi", "reggi": "arms",
    "sheani": "finery", "lila": "arms", "malik": "corsec", "dender_theed": "gungan", "dender_rori": "gungan",
}
MODELS = {k: "object/mobile/shared_junk_%s.iff" % k.split("_")[0] for k in BUYS if k not in ("generic", "arms", "finery")}
# The named dealers the base data already has, as bystanders with no trade, at
# the wiki's places (some of them indoors): they become dealers.
STANDING = {"sneg": 47513076479, "nathan": 47513078573, "ollobo": 47513078781, "quich": 47513079323, "sheani": 47513081407,
            "lila": 47513082029, "reggi": 47513083191, "malik": 47513084397}
TOWNSFOLK = ["object/mobile/shared_dressed_commoner_%s.iff" % n for n in (
    "old_zabrak_female_02", "fat_human_male_02", "naboo_bothan_male_02", "old_twilek_male_02", "naboo_human_female_03",
    "tatooine_devaronian_male_03", "old_human_female_01", "tatooine_sullustan_male_03", "naboo_zabrak_male_02",
    "old_twilek_female_01", "tatooine_aqualish_male_04")]

# kind: (string file, pages). A page: what the dealer says, then the answers:
# (key, page it leads to (0: the end), event). "sell" answers show only when
# the player has something the dealer buys.
CONVERSATIONS = {
    "generic": ("junk_dealer_generic", [
        ("s_bef51e38", [("s_54fab04f", 2, SELL), ("s_3aa18b2d", 0, 0), ("s_cd7a3f41", 3, 0)]),
        ("s_84a67771", []),
        ("s_4bd9d15e", []),
        ("s_d9e6b751", [("s_6d53d062", 5, 0), ("s_e1a103e5", 7, 0), ("s_b60b73f8", 12, 0)]),
        ("s_e29f48dc", [("s_324b9b0f", 6, 0), ("s_e1a103e5", 7, 0), ("s_b60b73f8", 12, 0)]),
        ("s_12fe83a6", [("s_e1a103e5", 7, 0), ("s_b60b73f8", 12, 0)]),
        ("s_4d65752", [("s_d347bee3", 8, 0), ("s_b60b73f8", 12, 0)]),
        ("s_3fc7eb45", [("s_ee977dee", 9, KIT), ("s_8f39769", 9, KIT + 1), ("s_87c5851b", 9, KIT + 2),
                        ("s_9ede4b84", 9, KIT + 3), ("s_fe657cdd", 9, KIT + 4), ("s_b60b73f8", 12, 0)]),
        ("s_14efaaa2", []),             # 9: here you go
        ("s_5b10c0b9", []),             # 10: no space (JunkDealer.cpp)
        ("s_3df21ea0", []),             # 11: has one already (JunkDealer.cpp)
        ("s_3633b5a5", []),
    ]),
    "arms": ("junk_dealer_arms", [
        ("s_3c06418f", [("s_c86eba88", 2, SELL), ("s_370a03c", 3, 0)]),
        ("s_24f30320", []),
        ("s_df5bd64e", []),
    ]),
    "finery": ("junk_dealer_finery", [
        ("s_9666d79a", [("s_c86eba88", 2, SELL), ("s_370a03c", 3, 0)]),
        ("s_e8ceb290", []),
        ("s_1eb9feb7", []),
    ]),
    "nado": ("junk_nado_wattos", [
        ("s_fa615166", [("s_a5d02a3c", 2, SELL), ("s_d94d5d64", 3, 0), ("s_50c8b3e1", 4, 0)]),
        ("s_8441c2ce", []),
        ("s_17e67aee", [("s_a5d02a3c", 2, SELL), ("s_90b63763", 5, 0)]),
        ("s_294d7f51", []),
        ("s_6afe640d", []),
    ]),
    "sneg": ("junk_sneg_valarian", [
        ("s_6dbdfc7", [("s_f0f3bea2", 2, 0), ("s_50c8b3e1", 6, 0)]),
        ("s_4717ab1e", [("s_94fa366f", 5, SELL), ("s_14b517b1", 3, 0), ("s_b4cc3fb7", 7, 0)]),
        ("s_7debe28e", [("s_94fa366f", 5, SELL), ("s_50b9f32f", 4, 0), ("s_b4cc3fb7", 7, 0)]),
        ("s_e27c50ad", [("s_94fa366f", 5, SELL), ("s_b4cc3fb7", 7, 0)]),
        ("s_63a817cf", []),
        ("s_f7c66216", []),
        ("s_a3ad61f1", []),
    ]),
    "ollobo": ("junk_ollobo_jabbas", [
        ("s_6d35d0e1", [("s_6ee477c3", 2, 0), ("s_aadc214b", 4, 0)]),
        ("s_472f3294", [("s_e2ee167d", 3, SELL), ("s_b85badf5", 5, 0)]),
        ("s_73b59dd6", []),
        ("s_935bfcd0", []),
        ("s_b950c3eb", []),
    ]),
    "nathan": ("junk_nathan_taike", [
        ("s_5ceff11f", [("s_c20cb2b0", 2, 0), ("s_5b767310", 6, 0)]),
        ("s_47a68e94", [("s_e022ccee", 3, 0), ("s_b47d6575", 7, 0)]),
        ("s_aaac386c", [("s_34475b33", 4, 0), ("s_e613f19", 8, 0)]),
        ("s_3b924e4a", [("s_ecf19442", 5, SELL), ("s_69567be7", 9, 0)]),
        ("s_33db8b80", []),
        ("s_808503a8", []),
        ("s_735e3c59", []),
        ("s_eadc8d6e", []),
        ("s_2d363db3", []),
    ]),
    "quich": ("junk_quich_dantooine", [
        ("s_87c4b1c3", [("s_2313ac9e", 2, 0), ("s_953d967f", 5, 0)]),
        ("s_86df00aa", [("s_f2e88b32", 3, 0), ("s_fbe44b83", 6, 0)]),
        ("s_5bc0c939", [("s_463bc6c4", 4, SELL), ("s_6e11f342", 7, 0)]),
        ("s_ba5cc7c", []),
        ("s_35b56f0a", []),
        ("s_f5349262", []),
        ("s_413bfd08", []),
    ]),
    "reggi": ("junk_reggi_nym", [
        ("s_60d2f507", [("s_ef8c7236", 2, 0), ("s_53d778d8", 4, 0)]),
        ("s_14e5bdc0", [("s_b8e27f3c", 3, SELL), ("s_2e005077", 5, 0)]),
        ("s_5c453a2f", []),
        ("s_f25d9c2", []),
        ("s_233f3214", []),
    ]),
    "sheani": ("junk_sheani_lake", [
        ("s_d3c4bb84", [("s_45632ab8", 2, 0), ("s_f6c161d", 4, 0)]),
        ("s_38c64dea", [("s_370197a6", 3, SELL), ("s_d264cf44", 5, 0)]),
        ("s_82f469f5", []),
        ("s_57feadd0", []),
        ("s_d4565283", []),
    ]),
    "lila": ("junk_lila_borvo", [
        ("s_ea90afa0", [("s_a16cfd3b", 2, 0), ("s_210d33b4", 4, 0)]),
        ("s_113dbce8", [("s_1875d09c", 3, SELL), ("s_e8b03c7c", 5, 0)]),
        ("s_7edb783c", []),
        ("s_98d18f02", []),
        ("s_a83a2e6b", []),
    ]),
    "malik": ("junk_malik_vistal", [
        ("s_769000a5", [("s_f836463", 2, 0), ("s_f66e6241", 5, 0)]),
        ("s_9251cdb4", [("s_b44309e2", 3, 0), ("s_91196436", 6, 0)]),
        ("s_18123132", [("s_fc51be40", 4, SELL), ("s_d36db42d", 7, 0)]),
        ("s_9334c0a0", []),
        ("s_420b90b8", []),
        ("s_af6451b5", []),
        ("s_9c1435e4", []),
    ]),
    "dender_theed": ("junk_dender_theed", [
        ("s_4df1acdf", [("s_12400728", 2, 0), ("s_13d756ae", 6, 0)]),
        ("s_86e582ac", [("s_c9aa99a2", 3, 0), ("s_19e6693b", 7, 0)]),
        ("s_7c981db", [("s_6925372f", 4, 0), ("s_e2f6a3b8", 8, 0)]),
        ("s_874980ff", [("s_673b632f", 5, SELL), ("s_a753e4d6", 9, 0)]),
        ("s_1e6ae8ff", []),
        ("s_ea02ab47", []),
        ("s_feb97f59", []),
        ("s_159f2a9b", []),
        ("s_5e3116dd", []),
    ]),
    "dender_rori": ("junk_dender_rori", [
        ("s_e88820", [("s_12400728", 2, 0), ("s_13d756ae", 6, 0)]),
        ("s_fd11d689", [("s_c9aa99a2", 3, 0), ("s_19e6693b", 7, 0)]),
        ("s_42c6dbd2", [("s_6925372f", 4, 0), ("s_e2f6a3b8", 8, 0)]),
        ("s_7d842aa5", [("s_673b632f", 5, SELL), ("s_a753e4d6", 9, 0)]),
        ("s_9aa94773", []),
        ("s_1ea1fb0f", []),
        ("s_cfe66406", []),
        ("s_ef66cf46", []),
        ("s_b0d63c3a", []),
    ]),
}
# "What sort of items ... are you looking to get rid of?" leads to the kits.
CONVERSATIONS["generic"][1][0][1][1] = ("s_3aa18b2d", 4, 0)

PARTS = "collectible/collectible_parts/"
REWARDS = "collectible/collectible_rewards/"
SIMPLE = "simple_kit/"
SEVEN = ["%02d" % n for n in range(1, 8)]
# kit: (slots, results). A slot: (attribute, templates it takes). The dealers'
# kits show each part by the client's name for it (obj_attr_n); the looted
# ones only how many are in ("contents").
LOOT_KITS = {}
for rug in ("orange_rug", "blue_rug"):
    LOOT_KITS["collectible/kits/%s_kit" % rug] = (
        [(rug + "_adhesive", [PARTS + rug + "_adhesive"]), (rug + "_dye", [PARTS + rug + "_dye"]),
         (rug + "_cloth_patches", [PARTS + rug + "_patches"])]
        + [("%s_thread_%s" % (rug, n), ["%s%s_thread_%s" % (PARTS, rug, n)]) for n in SEVEN], [REWARDS + rug])
LOOT_KITS["collectible/kits/sculpture_kit"] = (
    [(k, [PARTS + k]) for k in ["sculpture_adhesive", "sculpture_goldinlay_01", "sculpture_goldinlay_02"]
     + ["sculpture_structure_" + n for n in SEVEN]], [REWARDS + "collectible_sculpture_s01"])
LOOT_KITS["collectible/kits/light_table_kit"] = (
    [(k, [PARTS + k]) for k in ["light_table_adhesive", "light_table_glasstop_01", "light_table_glasstop_02"]
     + ["light_table_structure_" + n for n in SEVEN]], [REWARDS + "collectible_table"])
LOOT_KITS["collectible/kits/gong_kit"] = (
    [(k, [PARTS + k]) for k in ["gong_adhesive", "gong_skin_back", "gong_skin_front"]
     + ["gong_structure_" + n for n in SEVEN]], [REWARDS + "gong"])
PICTURES = ["../painting/painting_%s" % n for n in ("droid_bright", "bioengineer_orange", "double_helix", "skyscraper")]
for kit, parts, results in (
        ("datapad_casing", [["simple_kit/datapad_backlight"], ["simple_kit/datapad_battery"], ["simple_kit/datapad_connectors"],
                            ["tool/datapad_broken"]], ["simple_kit/empty_datapad"]),
        ("empty_datapad", [["simple_kit/datadisk"]], ["tool/usable_datapad"]),
        ("datadisk_repair_kit", [["misc/datadisk_corrupt"], ["simple_kit/magnetic_burner"], ["simple_kit/magnetic_reader"],
                                 ["simple_kit/recovery_software"], ["simple_kit/wiring"]], ["simple_kit/datadisk"]),
        ("viewscreen_printer", [["simple_kit/paint_cartridge"], ["simple_kit/paint_disperser"], ["simple_kit/flat_canvas"],
                                ["tool/viewscreen_broken_s1"], ["simple_kit/viewscreen_reader"]], PICTURES),
        ("picture_printer", [["simple_kit/paint_cartridge"], ["simple_kit/paint_disperser"], ["simple_kit/flat_canvas"],
                             ["tool/viewscreen_broken_s2"]], PICTURES),
        ("firework_fixer", [["simple_kit/firework_casing"], ["simple_kit/powder_pack"],
                            ["misc/firework_dud_s1", "misc/firework_dud_s2"]], ["../firework/firework_one"])):
    LOOT_KITS[SIMPLE + kit] = ([("kit_slot_%d" % (n + 1), p) for n, p in enumerate(parts)], results)

# pool: (who drops it: humanoid or a LIKE pattern, chance, [template or
# buyer kind], weight). At most one of each from a corpse. RECONSTRUCTED.
WEAPON_DROPS = ("knife_survival", "knife_dagger", "knife_vibroblade", "sword_01", "sword_02", "axe_heavy_duty", "lance_staff_wood_s1",
                "lance_staff_metal", "vibroknuckler", "pistol_cdef", "pistol_d18", "pistol_dl44", "pistol_dh17", "carbine_cdef",
                "carbine_dh17", "carbine_e11", "rifle_cdef", "rifle_dlt20", "rifle_e11")


def quote(text):
    return "'%s'" % text.replace("\\", "\\\\").replace("'", "''")


def path(short):
    folder, name = os.path.split(os.path.normpath(LOOT + short))
    return "%s/shared_%s.iff" % (folder, name)


def type_of(template):
    return "(SELECT MIN(id) FROM swganh.item_types WHERE object_string = %s)" % quote(template)


def main():
    with open(os.path.join(HERE, "junk_items.csv"), newline="") as f:
        items = list(csv.DictReader(f))
    with open(os.path.join(HERE, "junk_dealers.csv"), newline="") as f:
        dealers = list(csv.DictReader(f))
    by_template = {i["template"]: i for i in items}

    print("""-- Junk dealers and loot kits (docs/JUNK_DEALERS.md). Written by
-- tools/reference/junk_dealers_sql.py; edit that, not this. The dealers' lines
-- are the client's (string/en/conversation/junk_*, keys only); where they
-- stand, what they buy and the kits' parts are the swganh wiki's. The prices
-- and the drops are RECONSTRUCTED: a server tunes them here.

SET FOREIGN_KEY_CHECKS = 0;
""")

    # The items the base data has no type for.
    print("-- The client's loot items that had no type yet, with the volume every item needs.")
    print("INSERT IGNORE INTO swganh.item_types (id, object_string, stf_name, stf_file, stf_detail_name, stf_detail_file,"
          " bazaar_category, equipSlots, equipRestrictions, complete, b_isSitable, container) SELECT * FROM (")
    new = [i for i in items if i["template"].startswith((LOOT, "object/tangible/painting/"))]
    rows = []
    for n, i in enumerate(new):
        rows.append("%d%s, %s%s, %s%s, %s%s, %s%s, %s%s, 8203, '0', 0, 'No', 0, 0" % (
            ITEM_TYPE_FIRST + n, " AS id" if n == 0 else "", quote(i["template"]), " AS object_string" if n == 0 else "",
            quote(i["name_key"]), " AS a" if n == 0 else "", quote(i["name_file"]), " AS b" if n == 0 else "",
            quote(i["detail_key"] or i["name_key"]), " AS c" if n == 0 else "",
            quote(i["detail_file"] or i["name_file"].replace("_n", "_d")), " AS d" if n == 0 else ""))
    rows[0] = rows[0].replace("8203, '0', 0, 'No', 0, 0", "8203 AS e, '0' AS f, 0 AS g, 'No' AS h, 0 AS i, 0 AS j")
    print("  SELECT " + "\n  UNION ALL SELECT ".join(rows))
    print(") v WHERE NOT EXISTS (SELECT 1 FROM swganh.item_types t WHERE t.object_string = v.object_string);\n")
    last = ITEM_TYPE_FIRST + len(new) - 1
    print("INSERT IGNORE INTO swganh.item_family_attribute_defaults"
          " (family_id, item_type_id, attribute_id, attribute_value, attribute_value_max, attribute_order, attribute_type)\n"
          "  SELECT IF(object_string LIKE 'object/tangible/painting/%%', 5, 9), id, 1, '1', '', 3, 0 FROM swganh.item_types"
          " WHERE id BETWEEN %d AND %d;\n" % (ITEM_TYPE_FIRST, last))

    # What can be sold.
    print("""-- What the dealers buy: the kind of buyer, the price, the name in the sale
-- window; only_looted: weapons and clothes that were looted, not made or
-- issued (the item's 'looted' attribute).
CREATE TABLE IF NOT EXISTS swganh.junk_items (
  item_type_id int(11) unsigned NOT NULL,
  buyer varchar(16) NOT NULL,
  price int(10) unsigned NOT NULL,
  only_looted tinyint(1) unsigned NOT NULL DEFAULT 0,
  name varchar(96) NOT NULL,
  PRIMARY KEY (item_type_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;
""")
    print("INSERT IGNORE INTO swganh.junk_items (item_type_id, buyer, price, only_looted, name)\n"
          "  SELECT t.id, v.buyer, v.price, v.looted, v.name FROM (")
    rows = []
    for i in items:
        if i["buyer"] == "kit":
            continue
        row = (quote(i["template"]), quote(i["buyer"]), i["price"], "1" if i["only"] else "0", quote(i["name"]))
        rows.append("%s, %s, %s, %s, %s" % row if rows else
                    "%s AS template, %s AS buyer, %s AS price, %s AS looted, %s AS name" % row)
    print("    SELECT " + "\n    UNION ALL SELECT ".join(rows))
    print("  ) v INNER JOIN swganh.item_types t ON (t.object_string = v.template);\n")

    print("INSERT IGNORE INTO swganh.attributes (name, internal, attribute_internal_description) VALUES\n"
          "  ('looted', 1, 'Came from a corpse: the junk dealers buy it'),\n"
          "  ('contents', 0, 'A loot kit: how many of its parts are in'),\n"
          + ",\n".join("  ('kit_slot_%d', 1, 'A looted kit: this part is in')" % n for n in range(1, 6)) + ",\n"
          + ",\n".join("  (%s, 0, 'A loot kit: this part is in')" % quote(a)
                       for k, (slots, _) in LOOT_KITS.items() if "collectible" in k for a, _ in slots) + ";\n")

    # Kits.
    print("""-- The loot kits: which part fills which slot (an attribute of the kit), and
-- what a full kit makes (one of its results).
CREATE TABLE IF NOT EXISTS swganh.loot_kit_parts (
  kit_type int(11) unsigned NOT NULL,
  slot varchar(64) NOT NULL,
  part_type int(11) unsigned NOT NULL,
  PRIMARY KEY (kit_type, slot, part_type)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;

CREATE TABLE IF NOT EXISTS swganh.loot_kit_results (
  kit_type int(11) unsigned NOT NULL,
  result_type int(11) unsigned NOT NULL,
  PRIMARY KEY (kit_type, result_type)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;
""")
    for kit, (slots, results) in LOOT_KITS.items():
        k = type_of(path(kit))
        for slot, parts in slots:
            for part in parts:
                print("INSERT IGNORE INTO swganh.loot_kit_parts SELECT %s, %s, %s;" % (k, quote(slot), type_of(path(part))))
        for result in results:
            print("INSERT IGNORE INTO swganh.loot_kit_results SELECT %s, %s;" % (k, type_of(path(result))))
    print("""
-- An empty kit: every slot, and the count.
INSERT IGNORE INTO swganh.item_family_attribute_defaults
  (family_id, item_type_id, attribute_id, attribute_value, attribute_value_max, attribute_order, attribute_type)
  SELECT 9, p.kit_type, a.id, IF(a.internal, '0', 'No'), '', 10, 0
    FROM (SELECT DISTINCT kit_type, slot FROM swganh.loot_kit_parts) p INNER JOIN swganh.attributes a ON (a.name = p.slot);
INSERT IGNORE INTO swganh.item_family_attribute_defaults
  (family_id, item_type_id, attribute_id, attribute_value, attribute_value_max, attribute_order, attribute_type)
  SELECT 9, p.kit_type, a.id, CONCAT('0/', COUNT(DISTINCT p.slot)), '', 9, 0
    FROM swganh.loot_kit_parts p INNER JOIN swganh.attributes a ON (a.name = 'contents') GROUP BY p.kit_type, a.id;
""")

    # Drops.
    print("-- What NPCs drop for them, beside migration 110's junk.")
    pools = {
        "kit_parts": [i["template"] for i in items if "/collectible_parts/" in i["template"]],
        "arms": [i["template"] for i in items if i["buyer"] == "arms"
                 and i["template"].split("/shared_")[1][:-4] in WEAPON_DROPS],
        "finery": [i["template"] for i in items if i["buyer"] == "finery" and "/armor/" not in i["template"]],
        "armor": [i["template"] for i in items if i["buyer"] == "finery" and "/armor/" in i["template"]
                  and ("/bone/" in i["template"] or "/padded/" in i["template"])],
        "corsec": [i["template"] for i in items if i["buyer"] == "corsec"],
        "jedi": [i["template"] for i in items if i["buyer"] == "jedi"],
        "jawa": ["object/weapon/ranged/rifle/shared_rifle_jawa_ion.iff"],
    }
    for pool, templates in pools.items():
        print("INSERT IGNORE INTO swganh.loot_pool_items (pool, item_type_id, item_family, weight)\n"
              "  SELECT %s, t.id, (SELECT d.family_id FROM swganh.item_family_attribute_defaults d WHERE d.item_type_id = t.id LIMIT 1), 1\n"
              "    FROM swganh.item_types t WHERE t.object_string IN (\n    %s)\n"
              "    AND EXISTS (SELECT 1 FROM swganh.item_family_attribute_defaults d WHERE d.item_type_id = t.id);"
              % (quote(pool), ",\n    ".join(quote(t) for t in templates)))
    rules = [("kit_parts", "humanoid", 0.05), ("arms", "humanoid", 0.05), ("finery", "humanoid", 0.05), ("armor", "humanoid", 0.02),
             ("corsec", "corsec%", 0.20), ("jedi", "force\\_%", 0.15), ("jedi", "dark\\_side%", 0.20), ("jedi", "dantari%", 0.05)]
    print("DELETE FROM swganh.loot_rules WHERE pool IN ('kit_parts', 'arms', 'finery', 'armor', 'corsec', 'jedi');")
    print("INSERT INTO swganh.loot_rules (pool, npc_match, chance_first, chance_more, max_items) VALUES\n"
          + ",\n".join("  (%s, '%s', %.2f, 0, 1)" % (quote(p), m.replace("\\_", "_"), c) for p, m, c in rules) + ";\n")

    # Conversations.
    print("INSERT IGNORE INTO swganh.conversation_event_types (id, description) VALUES\n  (%d, 'junk dealer: sell'),\n" % SELL
          + ",\n".join("  (%d, 'junk dealer: the %s kit')" % (KIT + n, k.replace("_", " ")) for n, k in enumerate(KITS)) + ";\n")
    options, batches, pages, conversations = [], [], [], []
    ids = {}
    for n, (kind, (stf, texts)) in enumerate(CONVERSATIONS.items()):
        ids[kind] = CONVERSATION_FIRST + n
        conversations.append("  (%d, 'junk dealer: %s')" % (ids[kind], kind))
        for number, (says, answers) in enumerate(texts, 1):
            batch = "0"
            if answers:
                batch = BATCH_FIRST + len(set(b for b, _ in batches))
            for key, target, event in answers:
                option = OPTION_FIRST + len(options)
                options.append("  (%d, NULL, 'conversation/%s', '%s', %d, %d)" % (option, stf, key, event, target))
                batches.append((batch, option))
            pages.append("  (%d, %d, '', 'conversation/%s', '%s', %s, 0)" % (ids[kind], number, stf, says, batch))
    print("INSERT IGNORE INTO swganh.conversations (id, description) VALUES\n" + ",\n".join(conversations) + ";\n")
    print("INSERT IGNORE INTO swganh.conversation_options (id, customText, stf_file, stf_variable, event, pageLink) VALUES\n"
          + ",\n".join(options) + ";\n")
    print("INSERT IGNORE INTO swganh.conversation_option_batches (id, option_id) VALUES\n"
          + ",\n".join("  (%d, %d)" % b for b in batches) + ";\n")
    print("INSERT IGNORE INTO swganh.conversation_pages (conversation_id, page, customText, stfFile, stfVariable, option_batch, animation) VALUES\n"
          + ",\n".join(pages) + ";\n")

    # The dealers.
    print("""-- The dealers, and what each buys (junk_items.buyer).
CREATE TABLE IF NOT EXISTS swganh.junk_dealers (
  npc_id bigint(20) unsigned NOT NULL,
  buys varchar(64) NOT NULL,
  PRIMARY KEY (npc_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;
""")
    npcs, buys, talks, places = [], [], [], []
    turn = {}
    for n, d in enumerate(dealers):
        city = [o for o in dealers if (o["planet"], o["city"]) == (d["planet"], d["city"])]
        kind = d["kind"]
        if not kind:
            t = turn.get((d["planet"], d["city"]), 0)
            turn[(d["planet"], d["city"])] = t + 1
            kind = ("generic", "arms", "finery")[t % 3]
        x, z = float(d["x"]), float(d["z"])
        # Facing the middle of the town's dealers.
        cx = sum(float(o["x"]) for o in city) / len(city)
        cz = sum(float(o["z"]) for o in city) / len(city)
        yaw = math.atan2(cx - x, cz - z) if len(city) > 1 else 0.0
        where = (0, d["x"], d["y"], d["z"])
        if d["cell"]:
            where = (int(d["cell"]), d["cell_x"], d["cell_y"], d["cell_z"])
            yaw = float(d["cell_facing"])
        npc = STANDING.get(kind, NPC_FIRST + 2 * n)
        first, _, rest = d["name"].partition(" ")
        if kind not in STANDING:
            npcs.append("  (%d, %d, %d, %s, %s, %s, 0, 0, 0, 4, 1, 0, %.4f, 0, %.4f, %s, %s, %s, %d, 'junk_dealer', 'mob/creature_names', 1)" % (
                npc, where[0], FAMILY_NPC, quote(MODELS.get(kind) or TOWNSFOLK[n % len(TOWNSFOLK)]), quote(first), quote(rest),
                math.sin(yaw / 2), math.cos(yaw / 2), where[1], where[2], where[3], PLANETS[d["planet"]]))
        buys.append("  (%d, '%s')" % (npc, BUYS[kind]))
        talks.append((npc, ids[kind]))
        if not d["kind"]:
            places.append("  (45, %d, %s, 0, %s, 0, 'Junk Dealer')" % (PLANETS[d["planet"]], d["x"], d["z"]))
    print("INSERT IGNORE INTO swganh.persistent_npcs (id, parentId, family, type, firstName, lastName, posture, moodId, state, cl, faction,"
          " oX, oY, oZ, oW, x, y, z, planet_id, stf_variable_id, stf_file_id, scale) VALUES\n" + ",\n".join(npcs) + ";\n")
    print("-- The ones the base data has as bystanders.\nUPDATE swganh.persistent_npcs SET family = %d WHERE id IN (%s);\n"
          % (FAMILY_NPC, ", ".join(str(i) for i in STANDING.values())))
    print("INSERT IGNORE INTO swganh.junk_dealers (npc_id, buys) VALUES\n" + ",\n".join(buys) + ";\n")
    print("INSERT INTO swganh.persistent_npc_attributes (npc_id, attribute_id, value, `order`)\n  SELECT v.npc_id, a.id, v.talk, 0 FROM (\n    SELECT "
          + "\n    UNION ALL SELECT ".join(("%d AS npc_id, '%d' AS talk" if n == 0 else "%d, '%d'") % t for n, t in enumerate(talks))
          + "\n  ) v INNER JOIN swganh.attributes a ON (a.name = 'base_conversation')\n  ON DUPLICATE KEY UPDATE value = VALUES(value);\n")
    print("-- The planet map lists all but the named ones (the wiki); the base data's list\n"
          "-- had some of them twice or misplaced.\nDELETE FROM swganh.planetmap WHERE category_id = 45;\n"
          "INSERT INTO swganh.planetmap (category_id, planet_id, x, y, z, icon, name) VALUES\n" + ",\n".join(places) + ";\n")
    print("SET FOREIGN_KEY_CHECKS = 1;")


if __name__ == "__main__":
    main()
