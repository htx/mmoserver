#!/usr/bin/env python3
"""Writes migration 196: what each group drops (docs/LOOT.md).

    mariadb swganh < npcs query > npcs.tsv
    mariadb swganh < items query > items.tsv
    python3 tools/reference/loot_groups_sql.py npcs.tsv items.tsv > mmoserverdb/migrations/196_loot_groups.sql

with the queries

    SELECT n.stf_variable_id name, n.level,
           MAX(IF(a.name='creature_social_group', v.value, NULL)) social_group,
           MAX(IF(a.name='creature_humanoid', v.value, NULL)) humanoid
      FROM non_persistent_npcs n
      JOIN non_persistent_npc_attributes v ON v.npc_id = n.id JOIN attributes a ON a.id = v.attribute_id
     WHERE n.family = 8 GROUP BY n.id;

    SELECT t.id, t.object_string, d.family_id
      FROM item_types t JOIN item_family_attribute_defaults d ON d.item_type_id = t.id AND d.attribute_id = 1;

loot_groups.csv has the rows:

- pool, items: a list and what is in it, by the names of the client's
  templates. "a*2" counts twice; "a/b" is one thing that looks two ways.
  Without items the list is an older one, or stands in a row further up.
- social_group, npc_match: whose it is, as in loot_rules.
- npcs: how many templates that are. If there are more or fewer, this stops:
  then somebody has to look who should drop what.
- chance: percent of the kills, besides the general roll (loot_rules).
- instead_of, share: percent of the things of a general pool that come from
  this list (loot_group_pools).

What a group drops is from players' lists and the swganh wiki, as every row
says. Nobody wrote down how often: the chances and the shares are our own
choice. 7 in 10 of a group's junk is from its own list, 3 in 10 if there are
fewer than three things in it.

The clothes everybody may have (pool finery, from migration 127) are compared
with the swganh wiki's page "Wearables List (Game Mechanics)", column "Method
Obtained": what it knows as a reward, as a perk or from one place that this
server doesn't have goes out (NOT_LOOTED below). Whoever adds clothes to that
pool looks there first.
"""

import csv
import os
import re
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
TYPES_FIRST, TYPES_LAST = 3450, 3469

# The client's things that had no type: template, its string id, family, price.
FURNITURE, GENERIC = 5, 9
NEW = [("object/tangible/loot/misc/shared_palm_frond.iff", "item", "palm_frond", GENERIC, 30, "Palm Frond")] + [
    ("object/tangible/painting/shared_painting_%s.iff" % template, "frn", key, FURNITURE, 60, name) for template, key, name in (
        ("bw_stormtrooper", "bw_stormtrooper", "No Division"),
        ("dance_party", "dance_party", "Party Poster"),
        ("teras_kasi", "teras_kasi", "Spitting Rawl"),
        ("teras_kasi_2", "teras_kasi_2", "Defensive Stance"),
        ("valley_view", "valley_view", "Valley View"),
        ("freedom", "freedom", "Freedom"),
        ("vader_victory", "vader_victory", "VICTORY"),
        ("trandoshan_wanted", "trandoshan_wanted", "Wanted Poster: Trandoshan"),
        ("cargoport", "cargoport", "Cargo Port Blueprint"),
        ("armor_blueprint", "armor", "RIS One-Sheet"))]

# Weapons the guides have no values for. Those with a picture on the swganh
# wiki have the picture's; it shows 750 as a looted weapon's whole condition.
# type speed damage wounds, at 0 m / ideal / most: modifier and metres, special costs, condition
KEYS = ["cat_wpn_damage.wpn_damage_type", "wpn_attack_speed", "cat_wpn_damage.wpn_damage_min", "cat_wpn_damage.wpn_damage_max",
        "cat_wpn_damage.wpn_wound_chance", "cat_wpn_rangemods.wpn_range_zero", "cat_wpn_rangemods.wpn_range_mid", "cat_wpn_rangemods.wpn_range_max",
        "combat_range_mid", "combat_range_max", "cat_wpn_attack_cost.wpn_attack_cost_health", "cat_wpn_attack_cost.wpn_attack_cost_action",
        "cat_wpn_attack_cost.wpn_attack_cost_mind", "wpn_armor_pierce_rating", "condition"]
WEAPONS = [
    ("lance_controllerfp_nightsister", "Kinetic 6.2 7 133 9 7 7 7 3 5 26 58 28 None 750/750",
     "two players' posts, 4 December 2003 and 24 May 2004; kind, metres and condition: pictures on the wiki"),
    ("sword_nyax", "Kinetic 4.5 25 70 9 7 7 7 3 4 28 28 28 None 750/750", "two pictures on the wiki, alike"),
    ("sword_curved_nyax", "Kinetic 4.0 17 78 12 3 3 3 3 4 23 52 32 None 750/750", "a picture on the wiki"),
    ("knife_janta", "Kinetic 4.0 18 40 4 3 3 3 3 4 6 15 6 None 750/750", "a picture on the wiki"),
    ("lance_staff_janta", "Kinetic 3.9 31 79 4.4 6 6 6 3 5 16 46 15 None 750/750", "a picture on the wiki, perhaps of a better one than most"),
    ("pistol_scout_blaster_corsec", "Energy 3.1 35 80 7 20 0 -90 19 64 10 20 10 None 1000/1000", "reconstructed: those of the scout blaster"),
]
# Whose certificate they need: the pictures of the lance, the swords and the knives say that they need one, not which. Reconstructed.
CERTIFICATES = [("lance_controllerfp_nightsister", "lance_controllerfp"), ("sword_nyax", "sword_01"), ("sword_curved_nyax", "sword_02"),
                ("knife_janta", "knife_dagger"), ("knife_donkuwah", "knife_dagger"), ("pistol_scout_blaster_corsec", "pistol_scout_blaster")]

# Clothes that dropped without a name: their type has a string id that the client's texts haven't got. These are the ones in the
# client's own templates (tools/client/loot_check.py finds them).
NAMES = {"wearables": [("bracelet_l", "bracelet_s02"), ("bracelet_r", "bracelet_s02")]
         + [("bracelet_s0%d_%s" % (n, side), "bracelet_s0%d" % n) for n in range(2, 7) for side in "lr"]
         + [("goggles_s04", "goggles_s01"), ("goggles_s05", "goggles_s01"), ("goggles_s06", "goggles_s01"),
            ("necklace_rosy_pearl", "necklace_rosy_pearl"), ("shirt_dera", "shirt_s42")],
         "item": [(name, name) for name in ("double_bandolier", "mercenary_bandolier", "multipocket_bandolier")]}

# Clothes in the pool finery that nobody looted from the like of a Meatlump: "Wearables List (Game Mechanics)", swganh wiki.
NOT_LOOTED = [
    ("the ace pilots' jackets, the pilot trainers' bandoliers, a B-wing pilot's suit, a coverall and a pendant: quest rewards",
     "jacket_ace_imperial jacket_ace_privateer jacket_ace_rebel double_bandolier mercenary_bandolier multipocket_bandolier"
     " bodysuit_bwing bodysuit_sarlacc_coverall necklace_ice_pendant"),
    ("Special Edition Goggles: they came with the collectors' edition", "goggles_s01 goggles_s02 goggles_s03 goggles_s04 goggles_s05 goggles_s06"),
    ("the Imperial Command Hat: from the Imperial recruiter", "hat_imp_s01"),
    ("a rebreather and a shirt: only from the Geonosian lab and the Corellian Corvette", "rebreather shirt_s03_rebel"),
    ("a prefect's and an inquisitor's robe and an AT-AT pilot's suit: the wiki knows nobody who had them from anywhere; leaving them out is our own choice",
     "robe_prefect_talmont robe_inquisitor bodysuit_atat")]

SMC_BICEP = 1102        # armor/bone/shared_armor_smc_s01_bicep_l: there are two templates of that name

# What never dropped has no price yet. Reconstructed, as all of them: as much as things of their kind.
PRICES = [("arms", 130, "Nightsister Lance", "lance_controllerfp_nightsister"), ("arms", 90, "Nyax Sword", "sword_nyax"),
          ("arms", 90, "Curved Nyax Sword", "sword_curved_nyax"), ("arms", 50, "Janta Knife", "knife_janta"),
          ("arms", 50, "Janta Staff", "lance_staff_janta"), ("arms", 50, "Donkuwah Knife", "knife_donkuwah"),
          ("finery", 55, "Tusken Raider Robe", "robe_tusken_raider_s01"), ("finery", 55, "Tusken Raider Robe", "robe_tusken_raider_s02"),
          ("finery", 35, "Tusken Raider Helmet", "helmet_tusken_raider_s01"), ("finery", 35, "Tusken Raider Helmet", "helmet_tusken_raider_s02"),
          ("finery", 35, "Tusken Raider Gloves", "gloves_tusken_raider"), ("finery", 35, "Tusken Raider Boots", "boots_tusken_raider"),
          ("finery", 35, "Tusken Raider Bandolier", "bandolier_tusken_raider_s01"), ("finery", 35, "Tusken Raider Bandolier", "bandolier_tusken_raider_s02"),
          ("finery", 35, "Tusken Raider Bandolier", "bandolier_tusken_raider_s03"), ("finery", 35, "Tusken Raider Belt", "utility_belt_tusken_raider"),
          ("finery", 60, "Aa'kuan Ring", "aakuan_ring"), ("finery", 35, "Aa'kuan Belt", "aakuan_belt"),
          ("finery", 35, "Aa'kuan Shirt", "aakuan_shirt"), ("finery", 55, "Aa'kuan Robe", "aakuan_robe")]


def q(text):
    return "'%s'" % text.replace("\\", "\\\\").replace("'", "''")


def like(pattern, text):
    parts = {"%": ".*", "_": "."}
    return re.fullmatch("".join(parts.get(c, re.escape(c)) for c in pattern), text) is not None


class Items:
    """The types that can drop, by the names of their templates."""

    def __init__(self, path):
        self.types = {}
        with open(path, newline="") as f:
            rows = [(int(r["id"]), r["object_string"], int(r["family_id"])) for r in csv.DictReader(f, delimiter="\t")]
        rows += [(TYPES_FIRST + i, new[0], new[3]) for i, new in enumerate(NEW) if not any(r[1] == new[0] for r in rows)]
        for type_, template, family in rows:
            if re.match("object/(weapon|tangible/(loot|wearables|painting))/", template):
                self.types.setdefault(re.sub(r".*/shared_|\.iff$", "", template), []).append((type_, family))

    def __getitem__(self, name):
        found = self.types.get(name, [])
        if len(found) != 1:
            sys.exit("%s: %d types with this template" % (name, len(found)))
        return found[0]

    def pool(self, text):
        """[(name, type, family, weight)] of "a b*2 c/d"."""
        things = [thing.split("*") for thing in text.split()]
        looks = max(len(thing[0].split("/")) for thing in things)
        pool = []
        for thing in things:
            names = thing[0].split("/")
            weight = int(thing[1]) if len(thing) > 1 else 1
            pool += [(name,) + self[name] + (weight * looks // len(names),) for name in names]
        return pool


def main():
    if len(sys.argv) != 3:
        sys.exit(__doc__)
    with open(sys.argv[1], newline="") as f:
        npcs = list(csv.DictReader(f, delimiter="\t"))
    items = Items(sys.argv[2])
    with open(os.path.join(HERE, "loot_groups.csv"), newline="") as f:
        rows = list(csv.DictReader(f))

    pools = {}
    for row in rows:
        matching = [npc for npc in npcs if npc["social_group"].lower() == row["social_group"].lower()
                    and (npc["humanoid"] not in ("0", "NULL") if row["npc_match"] == "humanoid" else like(row["npc_match"], npc["name"]))]
        if len(matching) != int(row["npcs"]):
            sys.exit("%s, %s: %d templates instead of %s" % (row["social_group"], row["npc_match"], len(matching), row["npcs"]))
        if row["items"]:
            if row["pool"] in pools:
                sys.exit("%s: twice" % row["pool"])
            pools[row["pool"]] = items.pool(row["items"])
        if len(row["source"]) > 255 or len(row["pool"]) > 32 or bool(row["chance"]) == bool(row["instead_of"]):
            sys.exit("a mistake in the row %s, %s" % (row["pool"], row["social_group"]))

    print("""-- What each group drops (KNOWN_ISSUES #163, docs/LOOT.md): rules and lists of their own, junk by group, eleven types that
-- were missing and values for six weapons.
--
-- Written by tools/reference/loot_groups_sql.py from loot_groups.csv; its notes say how. Who dropped what is from players'
-- lists and the swganh wiki, how often is our own choice; every row's `source` says it. A server tunes both here.
--
-- Needs migration 195. The lists instead of the general junk need this ZoneServer; an older one goes on with the general
-- junk. Safe to run twice.
USE swganh;

CREATE TABLE IF NOT EXISTS loot_group_pools (
  id INT(11) UNSIGNED NOT NULL AUTO_INCREMENT,
  npc_match VARCHAR(64) NOT NULL COMMENT 'as in loot_rules',
  social_group VARCHAR(64) NOT NULL DEFAULT '' COMMENT 'as in loot_rules',
  instead_of VARCHAR(32) NOT NULL COMMENT 'when the general roll (loot_bands) gives something of this pool',
  pool VARCHAR(32) NOT NULL COMMENT 'it comes from this one',
  share DOUBLE NOT NULL COMMENT 'so often, in percent; the last row that fits counts',
  source VARCHAR(255) NOT NULL,
  PRIMARY KEY (id),
  UNIQUE KEY one_row (npc_match, social_group, instead_of)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;

-- The client's posters, found by their names in its frn_n, and the palm frond (item_n).""")
    print("INSERT IGNORE INTO item_types (id, object_string, stf_name, stf_file, stf_detail_name, stf_detail_file, bazaar_category, equipSlots, equipRestrictions, complete, b_isSitable, container) VALUES")
    print(",\n".join("  (%d, %s, %s, '%s_n', %s, '%s_d', 8203, '0', 0, 'No', 0, 0)" % (TYPES_FIRST + i, q(new[0]), q(new[2]), new[1], q(new[2]), new[1])
                     for i, new in enumerate(NEW)) + ";")
    print("INSERT IGNORE INTO item_family_attribute_defaults (family_id, item_type_id, attribute_id, attribute_value, attribute_value_max, attribute_order, attribute_type) VALUES")
    print(",\n".join("  (%d, %d, 1, '1', '', 3, 0)" % (new[3], TYPES_FIRST + i) for i, new in enumerate(NEW)) + ";")

    print("""
-- Clothes in the pools without a name: a string id that the client's texts haven't got. These are its own templates'.
CREATE TEMPORARY TABLE tmp_loot_names (item_type INT NOT NULL PRIMARY KEY, file CHAR(32) NOT NULL, name CHAR(64) NOT NULL) DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;
INSERT INTO tmp_loot_names (item_type, file, name) VALUES""")
    names = ["(%d, '%s', '%s')" % (items[template][0], file, key) for file, all_ in NAMES.items() for template, key in all_]
    print(",\n".join("  " + ", ".join(names[i:i + 4]) for i in range(0, len(names), 4)) + ";")
    print("""UPDATE item_types t INNER JOIN tmp_loot_names n ON (n.item_type = t.id)
  SET t.stf_name = n.name, t.stf_detail_name = n.name,
    t.stf_file = IF(n.file = 'item', 'item_n', 'wearables_name'), t.stf_detail_file = IF(n.file = 'item', 'item_d', 'wearables_detail');
UPDATE item_family_attribute_defaults d
  INNER JOIN attributes a ON (a.id = d.attribute_id AND a.name = 'original_name')
  INNER JOIN item_types t ON (t.id = d.item_type_id)
  INNER JOIN tmp_loot_names n ON (n.item_type = t.id)
  SET d.attribute_value = CONCAT('@', t.stf_file, ':', t.stf_name);
DROP TEMPORARY TABLE tmp_loot_names;""")

    print("""
-- Weapons that had no values, so that they could hurt nobody. Whatever a server has given them stays.
CREATE TEMPORARY TABLE tmp_loot_weapons (item_type INT NOT NULL, name CHAR(64) NOT NULL, value CHAR(16) NOT NULL, PRIMARY KEY (item_type, name)) DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;
INSERT INTO tmp_loot_weapons (item_type, name, value) VALUES""")
    lines = []
    for name, values, source in WEAPONS:
        lines.append("  -- %s: %s" % (name, source))
        values = values.split()
        if len(values) != len(KEYS):
            sys.exit("%s: %d values" % (name, len(values)))
        pairs = ["(%d, '%s', '%s')" % (items[name][0], key, value) for key, value in zip(KEYS, values)]
        for i in range(0, len(pairs), 3):
            lines.append("  " + ", ".join(pairs[i:i + 3]) + ",")
    print("\n".join(lines)[:-1] + ";")
    print("""UPDATE item_family_attribute_defaults d
  INNER JOIN attributes a ON (a.id = d.attribute_id)
  INNER JOIN tmp_loot_weapons w ON (w.item_type = d.item_type_id AND w.name = a.name)
  SET d.attribute_value = w.value
  WHERE d.family_id = 10 AND (d.attribute_value IN ('', '-') OR (a.name = 'condition' AND d.attribute_value IN ('###/###', '1000/1000')));
INSERT IGNORE INTO item_family_attribute_defaults (family_id, item_type_id, attribute_id, attribute_value, attribute_value_max, attribute_order, attribute_type)
  SELECT 10, w.item_type, a.id, w.value, '', 0, 0 FROM tmp_loot_weapons w INNER JOIN attributes a ON (a.name = w.name)
    WHERE w.name IN ('combat_range_mid', 'combat_range_max');
-- Those that people have already: the CorSec scout blaster dropped before.
UPDATE item_attributes v
  INNER JOIN items i ON (i.id = v.item_id)
  INNER JOIN attributes a ON (a.id = v.attribute_id)
  INNER JOIN tmp_loot_weapons w ON (w.item_type = i.item_type AND w.name = a.name)
  SET v.value = w.value
  WHERE v.value IN ('', '-');
DROP TEMPORARY TABLE tmp_loot_weapons;

-- Pictures on the wiki say that the lance, the swords and the knives need a certificate, not which one. Reconstructed: that of the
-- weapon they are most like.
INSERT IGNORE INTO weapon_certificates (item_type, skill_id)""")
    print("\n  UNION ALL ".join(("  " if not i else "") + "SELECT %d, skill_id FROM weapon_certificates WHERE item_type = %d" % (items[one][0], items[like_][0])
                                for i, (one, like_) in enumerate(CERTIFICATES)) + ";")

    print("""
-- The lists.
INSERT IGNORE INTO loot_pool_items (pool, item_type_id, item_family, weight) VALUES""")
    print(",\n".join("  -- %s: %s\n  %s" % (pool, " ".join(thing[0] for thing in things),
                                            ", ".join("(%s, %d, %d, %d)" % (q(pool), type_, family, weight) for _, type_, family, weight in things))
                     for pool, things in pools.items()) + ";")

    print("""
-- Two that everybody could have but shouldn't: the Singing Mountain clan's bicep and the necklace that Lord Nyax himself wore.
-- And the badges are the rogues' (swganh wiki).
DELETE FROM loot_pool_items WHERE pool = 'armor' AND item_type_id = %d;
DELETE FROM loot_pool_items WHERE pool = 'finery' AND item_type_id = %d;
DELETE FROM loot_pool_items WHERE pool = 'corsec' AND item_type_id = %d;
-- A bodysuit without a model and a datapad without a name in the client.
DELETE FROM loot_pool_items WHERE pool = 'finery' AND item_type_id = %d;
DELETE FROM loot_pool_items WHERE pool = 'junk' AND item_type_id = %d;

-- Jawas and CorSec by their group, as everybody else.
UPDATE loot_rules SET npc_match = 'humanoid', social_group = 'Jawa', source = 'what: Loot List, February 2004, and swganh wiki; the chance: our own choice'
  WHERE pool = 'jawa' AND npc_match = 'jawa%%';
UPDATE loot_rules SET npc_match = 'humanoid', social_group = 'CorSec', source = 'what: Loot List, February 2004, and swganh wiki; the chance: our own choice'
  WHERE pool = 'corsec' AND npc_match = 'corsec%%';
""" % (SMC_BICEP, items["necklace_nyax"][0], items["corsec_id_badge"][0], items["bodysuit_s07"][0], items["damaged_datapad"][0]))
    print("""-- Clothes that were rewards or came from one place only, by the swganh wiki's "Wearables List (Game Mechanics)". Who has some keeps them,
-- and the dealers still take them.""")
    for why, names in NOT_LOOTED:
        print("-- %s\nDELETE FROM loot_pool_items WHERE pool = 'finery' AND item_type_id IN (%s);" % (
            why[0].upper() + why[1:], ", ".join(map(str, sorted(items[name][0] for name in names.split())))))
    print("""
-- Their own things, besides what everybody may have.
INSERT INTO loot_rules (pool, npc_match, chance_first, chance_more, max_items, social_group, source)
  SELECT n.pool, n.npc_match, n.chance, 0, 1, n.social_group, n.source FROM (""")
    rules = [row for row in rows if row["chance"]]
    print("\n    UNION ALL ".join(("    " if not i else "") + "SELECT %d%s, %s%s, %s%s, %s%s, %s%s" % (
        i + 1, " AS place" if not i else "", q(row["pool"]), " AS pool" if not i else "", q(row["npc_match"]), " AS npc_match" if not i else "",
        "%g" % (float(row["chance"]) / 100), " AS chance" if not i else "",
        q(row["social_group"]) + ("" if i else " AS social_group") + ", " + q(row["source"]), " AS source" if not i else "") for i, row in enumerate(rules)) + ") n")
    print("""  WHERE NOT EXISTS (SELECT 1 FROM loot_rules r WHERE r.pool = n.pool AND r.npc_match = n.npc_match AND r.social_group = n.social_group)
  ORDER BY n.place;

-- Their own junk. Everybody else has the general one.
INSERT IGNORE INTO loot_group_pools (npc_match, social_group, instead_of, pool, share, source) VALUES""")
    print(",\n".join("  (%s, %s, %s, %s, %s, %s)" % (q(row["npc_match"]), q(row["social_group"]), q(row["instead_of"]), q(row["pool"]), row["share"], q(row["source"]))
                     for row in rows if row["instead_of"]) + ";")

    print("""
-- What the dealers pay for what is new; reconstructed, as much as for things of its kind.
INSERT IGNORE INTO junk_items (item_type_id, buyer, price, only_looted, name) VALUES""")
    print(",\n".join(["  (%d, 'misc', %d, 0, %s)" % (TYPES_FIRST + i, new[4], q(new[5])) for i, new in enumerate(NEW)]
                     + ["  (%d, '%s', %d, 1, %s)" % (items[name][0], buyer, price, q(shown)) for buyer, price, shown, name in PRICES]) + ";")
    rewards = [items[name][0] for name in ("blue_rug", "collectible_sculpture_s01", "collectible_table", "gong", "orange_rug")]
    print("""-- "Completed loot kit items" sell for 1,000 (patch notes of Publish 9, June 2004). We had guessed 500.
UPDATE junk_items SET price = 1000 WHERE item_type_id IN (%s) AND price = 500;""" % ", ".join(map(str, sorted(rewards))))


if __name__ == "__main__":
    main()
