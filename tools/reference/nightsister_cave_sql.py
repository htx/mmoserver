#!/usr/bin/env python3
"""Writes migration 402, the Nightsisters' rancor cave on Dathomir (docs/NIGHTSISTER_CAVE.md), and the numbers that its script knows its people by:

    python3 tools/reference/nightsister_cave_sql.py > mmoserverdb/migrations/402_nightsister_cave.sql
    python3 tools/reference/nightsister_cave_sql.py --names > data/script/quests/nightsisters/names.cs

Who is in the cave, how strong Axkva Min and Grovo are and what they resist: the game's wiki, "Nightsister Energy Lance" (two spell weavers, two initiates, three rancor tamers, five protectors, some
fourteen rancors with an ancient bull among them, and the two at the bottom). Who of them stands in which room (nightsister_cave_places.csv) is reconstructed.
"""
import sys

from rooms_sql import lairs, like, spots, zone_script
from village_sql import insert, names, q

FIRST_LIKE, FIRST_LAIR, FIRST_LAIR_ATTRIBUTE, FIRST_RULE = 25761, 31951, 230001, 3881
DATHOMIR = 804
SIGHT = 20

HEAD = """-- The Nightsisters' rancor cave on Dathomir (docs/NIGHTSISTER_CAVE.md), written by tools/reference/nightsister_cave_sql.py: edit that, not this. Who is
-- in its rooms, Axkva Min and Grovo, and what they carry. data/script/quests/nightsisters does the rest.
--
-- Needs migrations 243 and 381. Safe to run twice; without it the cave is empty.
USE swganh;
"""


def points(least, most):
    middle = (least + most) // 2
    return {"creature_ham_min": least, "creature_ham_max": most, "creature_health": middle, "creature_action": middle, "creature_mind": middle}


def sister(old, level, model, **values):
    return (old, level, f"object/mobile/shared_dressed_dathomir_nightsister_{model}.iff", old, level, {"creature_is_aggressive": 1, "creature_is_roaming": 0, **values})


def armor(special, effective, **more):
    """Resistances in hundredths: {kind: value} of those it is good against, and of the others."""
    return {**{f"cat_armor_special_protection.armor_eff_{kind}": value for kind, value in special.items()}, **{f"cat_armor_effectiveness.armor_eff_{kind}": value for kind, value in effective.items()}, **more}


ELEMENTS = {"elemental_heat": 100, "elemental_cold": 100, "elemental_electrical": 100, "elemental_acid": 100, "stun": 100}
LIKE = {
    "Axkva": ("nightsister_elder", 278, "object/mobile/shared_dressed_dathomir_nightsister_axkva.iff", "axkva_min", 278,
              {**points(425000, 500000), **armor({**ELEMENTS, "kinetic": 100}, {"energy": 35, "blast": 35}), "creature_attack_range": 24, "creature_is_roaming": 0}),
    "Protector": sister("nightsister_protector", 120, "protector", **points(40000, 50000), **armor({**ELEMENTS, "energy": 100}, {"kinetic": 15, "blast": 15}, armor_rating="Medium"), creature_attack_range=20),
    "Weaver": sister("nightsister_spell_weaver", 100, "spellweaver", **points(25000, 28000), **armor({**ELEMENTS, "energy": 100}, {"kinetic": 5, "blast": 5}, armor_rating="Medium")),
    "Grovo": ("enraged_rancor", 80, "object/mobile/shared_nsister_rancor_grovo.iff", "grovo", 80,
              {**points(12000, 13000), **armor({"elemental_heat": 100, "elemental_cold": 100, "elemental_electrical": 100, "energy": 60}, {"kinetic": 25, "blast": 25, "stun": 25, "elemental_acid": 25}, armor_rating="Light"),
               "creature_social_group": "Nightsister", "creature_is_roaming": 0}),
    "Enraged": ("enraged_rancor", 80, "object/mobile/shared_rancor.iff", "nightsister_enraged_rancor", 80, {"creature_social_group": "Nightsister", "creature_is_roaming": 0}),
    "Bull": ("bull_rancor", 65, "object/mobile/shared_bull_rancor.iff", "nightsister_bull_rancor", 65, {"creature_social_group": "Nightsister", "creature_is_roaming": 0}),
    "Ancient": ("ancient_bull_rancor", 98, "object/mobile/shared_bull_rancor.iff", "ancient_bull_rancor", 98, {"creature_social_group": "Nightsister", "creature_is_roaming": 0}),
}
NPC = {**{key: FIRST_LIKE + n for n, key in enumerate(LIKE)}, "Initiate": 10602, "Tamer": 10605, "Rancor": 10603}
KINDS = {"initiate": "Initiate", "tamer": "Tamer", "weaver": "Weaver", "protector": "Protector", "rancor": "Rancor", "rancor_enraged": "Enraged", "rancor_bull": "Bull", "rancor_ancient": "Ancient", "grovo": "Grovo"}

SCHEMATIC, UNIT = (f"(SELECT MIN(id) FROM item_types WHERE object_string = 'object/tangible/{path}.iff')" for path in ("loot/quest/shared_lance_nightsister_schematic", "component/weapon/shared_vibro_unit_nightsister"))
WHO = "who: swganh wiki, Looted Schematic Listing and Looted Melee Weapon Component Listing; rarely: the game''s wiki; the chance: our own choice"
RULES = [("axkva_schematic", "axkva_min", 0.25, WHO), ("axkva_unit", "axkva_min", 0.4, WHO)]


def main():
    if "--names" in sys.argv:
        names("nightsister_cave_sql.py", (("People", "Whom the script calls (non_persistent_npcs).", {key: NPC[key] for key in ("Axkva", "Protector")}),), "Scripts.Quests.Nightsisters")
        return
    print(HEAD)
    like(FIRST_LIKE, LIKE)
    print(f"UPDATE non_persistent_npcs SET stf_file_id = 'monster_name' WHERE id = {NPC['Grovo']};\n")
    insert("loot_pool_items", "pool, item_type_id, item_family, weight", [("'axkva_schematic'", SCHEMATIC, 9, 1), ("'axkva_unit'", UNIT, 13, 1)], "what Axkva Min carries")
    insert("loot_rules", "id, pool, npc_match, chance_first, chance_more, max_items, exceptional, legendary, mods, social_group, level_from, level_to, source",
           [(FIRST_RULE + n, q(pool), q(who), chance, 0, 1, "NULL", "NULL", 0, "''", 0, 65535, f"'{source}'") for n, (pool, who, chance, source) in enumerate(RULES)])
    lairs([{**row, "sight": SIGHT} for row in spots("nightsister_cave_places.csv")], NPC, KINDS, DATHOMIR, FIRST_LAIR, FIRST_LAIR_ATTRIBUTE, each=180)
    zone_script("quests/nightsisters/cave.cs", 2)


if __name__ == "__main__":
    main()
