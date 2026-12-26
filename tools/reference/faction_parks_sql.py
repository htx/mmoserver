#!/usr/bin/env python3
"""Writes the migrations of the two sides' theme parks (docs/FACTION_PARKS.md):

    python3 tools/reference/faction_parks_sql.py things    > mmoserverdb/migrations/251_faction_park_things.sql
    python3 tools/reference/faction_parks_sql.py rebels    > mmoserverdb/migrations/252_rebel_hideout.sql
    python3 tools/reference/faction_parks_sql.py imperials > mmoserverdb/migrations/253_emperors_retreat.sql
    python3 tools/reference/faction_parks_sql.py wear      > mmoserverdb/migrations/254_wear_rules.sql
    python3 tools/reference/faction_parks_sql.py doors     > mmoserverdb/migrations/255_pilots_and_ruins.sql

What people say is the client's (keys only), and so are the waypoints' names. Pay, standing, things and how strong the
enemies are: players' reports of February 2004 to January 2005, in databases of the time.
"""

import math
import sys

SCRIPTED, TOWNSFOLK = 13, 2
TAKE, GIVE_UP, RESET = 47, 48, 49           # conversation_event_types
FIRST_ITEM, FIRST_LAIR_ATTRIBUTE, GUARD_POST = 6001, 130001, 7000

# What was written, for mmoserverdb/tests/faction_parks_test.py: (table, columns, rows), and (table, its id's column, (id, attribute, value)...).
WRITTEN, ATTRIBUTES = [], []


def q(text):
    return "'" + str(text).replace("\\", "\\\\").replace("'", "''") + "'"


def insert(table, columns, rows):
    WRITTEN.append((table, columns, rows))
    print(f"INSERT IGNORE INTO {table} ({columns}) VALUES")
    print(",\n".join("  (" + ", ".join(str(v) for v in row) + ")" for row in rows) + ";\n")


def attributes(table, key, rows, first=0):
    """Rows of (owner, attribute's name, value); nothing twice. first: the first number, where the table doesn't give them."""
    ATTRIBUTES.append((table, key, rows))
    if first:
        print(f"INSERT IGNORE INTO {table} (id, {key}, attribute_id, value, `order`)\n  SELECT v.id, v.owner, a.id, v.value, 0 FROM (\n    "
              + "\n    UNION ALL ".join(f"SELECT {first + i}{' AS id' if i == 0 else ''}, {o}{' AS owner' if i == 0 else ''}, {q(n)}{' AS name' if i == 0 else ''}, {q(v)}{' AS value' if i == 0 else ''}"
                                         for i, (o, n, v) in enumerate(rows)) + "\n  ) v INNER JOIN attributes a ON (a.name = v.name);\n")
        return
    print(f"INSERT INTO {table} ({key}, attribute_id, value, `order`)\n  SELECT v.owner, a.id, v.value, 0 FROM (\n    "
          + "\n    UNION ALL ".join(f"SELECT {o}{' AS owner' if i == 0 else ''}, {q(n)}{' AS name' if i == 0 else ''}, {q(v)}{' AS value' if i == 0 else ''}"
                                     for i, (o, n, v) in enumerate(rows))
          + f"\n  ) v INNER JOIN attributes a ON (a.name = v.name)\n  WHERE NOT EXISTS (SELECT 1 FROM {table} t WHERE t.{key} = v.owner AND t.attribute_id = a.id);\n")


# =========================
# things
# =========================

WEAPON_N, CHEMISTRY_N = "craft_weapon_ingredients_n", "craft_chemical_ingredients_n"
COMPONENT = "object/tangible/component/%s_quest.iff"
STATS = ("mindamage", "maxdamage", "attackspeed", "woundchance", "midrangemod", "attackhealthcost", "attackactioncost", "attackmindcost")
# New ones: template, name, its text file, bazaar category, what it adds to what is made with it (speed in tenths of a second).
PARTS = {
    "power_handler": ("weapon/shared_blaster_power_handler", "blaster_power_handler_quest", WEAPON_N, 262153, dict(zip(STATS, (25, 30, -3)))),
    "rifle_barrel": ("weapon/shared_projectile_rifle_barrel_advanced", "projectile_rifle_barrel_advanced_quest", WEAPON_N, 262153, dict(zip(STATS, (20, 25, -7, 15, 20)))),
    "scope": ("weapon/shared_scope_weapon_advanced", "scope_weapon_advanced_quest", WEAPON_N, 262153, dict(woundchance=20, midrangemod=25, attackhealthcost=25, attackactioncost=25, attackmindcost=20)),
    "sword_core": ("weapon/shared_sword_core", "sword_core_quest", WEAPON_N, 262152, dict(zip(STATS, (25, 30, -5, 10)))),
    "dispersal": ("chemistry/shared_dispersal_mechanism", "dispersal_mechanism_quest", CHEMISTRY_N, 262146, dict(area=15, charges=20, range=20)),
    "suspension": ("chemistry/shared_liquid_delivery_suspension", "liquid_suspension_quest", CHEMISTRY_N, 262146, dict(power=250)),
}
# Those there already: family, type.
THINGS = {
    "": (0, 0), "basket": (9, 307), "compensator": (9, 2791),
    "viewscreen": (9, 3012), "recording_rod": (9, 3009), "briefcase": (9, 3015), "cage": (9, 3016), "datadisk": (9, 3019), "analyzer": (9, 3021), "firework": (9, 3022),
    "hyperdrive": (9, 3025), "key": (9, 3029), "ledger": (9, 3030), "shisa": (9, 3037), "holocron": (9, 3276),
    "pistol_barrel": (13, 3501), "stock": (13, 3503), "blaster_barrel": (13, 3504), "vibro_unit": (13, 3505),
    "ring": (7, 1305), "medallion": (7, 1299), "banner": (5, 272), "sword": (10, 2560), "vibroblade": (10, 2632),
    "ubese_helmet": (7, 827), "ubese_jacket": (7, 1143), "ubese_pants": (7, 675),
    "tantel_boots": (7, 544), "tantel_helmet": (7, 673), "tantel_chest": (7, 801),
    "storm_helmet": (7, 632), "storm_chest": (7, 691), "storm_leggings": (7, 1062),
    "bwing_suit": (7, 988), "atat_suit": (7, 1032), "atat_helmet": (7, 1284), "tie_suit": (7, 1046), "tie_helmet": (7, 611),
    "backpack_s03": (9, 3566), "backpack_s06": (9, 3567), "bandolier_s02": (9, 3568), "bandolier_s04": (9, 3569), "e11": (9, 3564), "republic_blaster": (9, 3565),
}
THINGS.update({key: (13, FIRST_ITEM + i) for i, key in enumerate(PARTS)})
MOD = "cat_skill_mod_bonus.@stat_n:"
COSTS = "cat_armor_encumbrance.armor_%s_encumbrance"
DOT = "cat_wpn_dot_00.wpn_dot_"
NEW = {"condition": "1000/1000"}
SUIT = {**NEW, MOD + "rifle_hit_while_moving": 5, MOD + "slope_move": 5}


def burden(health, action, mind):
    return {COSTS % "health": health, COSTS % "action": action, COSTS % "mind": mind}


def bleeding(strength, seconds, potency):
    return {DOT + "type": "Bleeding", DOT + "attrib": "Health", DOT + "strength": strength, DOT + "duration": f"{seconds}s", DOT + "potency": f"{potency}%", DOT + "uses": 9999}


def weapon(pierces, speed, damage, wounds, ranges, costs):
    return {"wpn_armor_pierce_rating": pierces, "wpn_attack_speed": speed, "cat_wpn_damage.wpn_damage_type": "Kinetic", "cat_wpn_damage.wpn_damage_min": damage[0],
            "cat_wpn_damage.wpn_damage_max": damage[1], "cat_wpn_damage.wpn_wound_chance": wounds, "cat_wpn_rangemods.wpn_range_zero": ranges, "cat_wpn_rangemods.wpn_range_mid": ranges,
            "cat_wpn_rangemods.wpn_range_max": ranges, **{f"cat_wpn_attack_cost.wpn_attack_cost_{pool}": c for pool, c in zip(("health", "action", "mind"), costs)}}


# What the rewards are, as players of 2004 examined them; the marked ones are reconstructed.
VALUES = {
    "ring": {**NEW, MOD + "camouflage": 3},
    "medallion": {**NEW, MOD + "intimidate": 3},
    "ubese_helmet": {"condition": "20000/20000", MOD + "resistance_fire": 5, MOD + "blind_defense": 5, **burden(9, 11, 180)},
    "ubese_jacket": {"condition": "20000/20000", MOD + "resistance_fire": 5, MOD + "stun_defense": 5, **burden(106, 56, 45)},
    "ubese_pants": {"condition": "20000/20000", MOD + "resistance_fire": 5, MOD + "dizzy_defense": 5, **burden(56, 106, 45)},              # burden: reconstructed
    **{f"tantel_{piece}": {**NEW, MOD + "melee_defense": 3, MOD + "resistance_poison": 3} for piece in ("boots", "helmet", "chest")},
    "storm_leggings": {"condition": "45000/45000", MOD + "melee_defense": 3, MOD + "dizzy_defense": 5, **burden(45, 130, 19)},
    "storm_chest": {"condition": "45000/45000", MOD + "melee_defense": 3, MOD + "stun_defense": 5, **burden(130, 45, 19)},                  # burden: reconstructed
    "storm_helmet": {"condition": "45000/45000", MOD + "melee_defense": 3, MOD + "blind_defense": 5, **burden(19, 45, 130)},                # burden: reconstructed
    "bwing_suit": SUIT, "atat_suit": SUIT, "tie_suit": SUIT, "atat_helmet": NEW, "tie_helmet": NEW,                                        # the two Imperial suits: reconstructed
    "sword": {**NEW, MOD + "intimidate": 5, **weapon("Medium", 3.5, (17, 184), 24, 3, (18, 43, 22)), **bleeding(125, 60, 50)},
    "vibroblade": {**NEW, MOD + "berserk": 5, **weapon("Light", 3.2, (15, 90), 8, 5, (5, 15, 5)), **bleeding(75, 80, 60)},
}
CERTIFICATES = {"sword": "combat_brawler_2handmelee_02", "vibroblade": "combat_brawler_1handmelee_02"}

THINGS_HEAD = """-- What the theme parks of the two sides give (docs/FACTION_PARKS.md), written by tools/reference/faction_parks_sql.py: edit
-- that, not this. Names and texts are the client's; the values are those that players examined in 2004, others are Reconstructed
-- (the list is in the docs). Migration 243 has the schematics.
--
-- Needs migrations 242 and 243. Safe to run twice.
USE swganh;
"""


def defaults(rows, how):
    """Rows of (family, type, attribute, value)."""
    print("INSERT IGNORE INTO item_family_attribute_defaults (family_id, item_type_id, attribute_id, attribute_value, attribute_value_max, attribute_order, attribute_type)\n"
          "  SELECT v.family, v.type, a.id, v.value, '', 40, 0 FROM (\n    "
          + "\n    UNION ALL ".join(f"SELECT {f}{' AS family' if i == 0 else ''}, {t}{' AS type' if i == 0 else ''}, {q(n)}{' AS name' if i == 0 else ''}, {q(v)}{' AS value' if i == 0 else ''}"
                                     for i, (f, t, n, v) in enumerate(rows))
          + "\n  ) v INNER JOIN attributes a ON (a.name = v.name)" + how + ";\n")


def things():
    print(THINGS_HEAD)
    insert("item_types", "id, object_string, stf_name, stf_file, stf_detail_name, stf_detail_file, bazaar_category, equipSlots, equipRestrictions, complete, b_isSitable, container",
           [(THINGS[k][1], q(COMPONENT % t), q(n), q(f), q(n), q(f[:-1] + "d"), c, "'0'", 0, "'No'", 0, 0) for k, (t, n, f, c, _) in PARTS.items()])
    new = [(*THINGS[k], a, v) for k, part in PARTS.items() for a, v in {"volume": 1, "original_name": f"@{part[2]}:{part[1]}", **part[4]}.items()]
    defaults(new + [(*THINGS[k], "volume", 1) for k in ("basket", "compensator")], "")
    print("-- The Tantel armor of the quest is padding, no armor: only its two skills")
    pieces = ", ".join(str(THINGS[f"tantel_{p}"][1]) for p in ("boots", "helmet", "chest"))
    print(f"DELETE d FROM item_family_attribute_defaults d INNER JOIN attributes a ON (a.id = d.attribute_id)\n WHERE d.family_id = 7 AND d.item_type_id IN ({pieces}) AND a.name LIKE '%armor\\_%';\n")
    values = [(*THINGS[k], a, v) for k, those in VALUES.items() for a, v in those.items()]
    defaults(values, "\n  ON DUPLICATE KEY UPDATE attribute_value = VALUES(attribute_value), attribute_value_max = ''")
    ATTRIBUTES.append(("item_family_attribute_defaults", "item_type_id", [(t, a, v) for _, t, a, v in new + values]))
    print("INSERT IGNORE INTO weapon_certificates (item_type, skill_id)\n  " + "\n  UNION ALL ".join(
        f"SELECT {THINGS[k][1]}, skill_id FROM skills WHERE skill_name = {q(s)}" for k, s in CERTIFICATES.items()) + ";\n")
    print("-- the jobs of the two sides on their planets\nINSERT INTO config_zone_scripts (planet_id, file, priority)\n"
          "  SELECT p.id, 'script/quests/jobs.cs', 0 FROM (SELECT 0 AS id UNION ALL SELECT 1 UNION ALL SELECT 4 UNION ALL SELECT 5 UNION ALL SELECT 9) p\n"
          "   WHERE NOT EXISTS (SELECT 1 FROM config_zone_scripts c WHERE c.planet_id = p.id AND c.file = 'script/quests/jobs.cs');")


# =========================
# people
# =========================

BASE_STATS = ("creature_health", "creature_action", "creature_mind", "creature_constitution", "creature_focus", "creature_quickness",
              "creature_stamina", "creature_strength", "creature_willpower")
# The kinds that others go by: what they aren't said to be otherwise (weapon, damage, side, experience) is theirs.
TROOPER, SQUAD_LEADER, FIRST_LIEUTENANT, SHARPSHOOTER, NONCOM, SERGEANT, CAPTAIN = 12238, 12234, 12267, 12244, 12240, 12242, 12257         # imperials
REBEL, REBEL_GUARD, REBEL_SERGEANT, REBEL_MASTER = 12247, 12249, 12255, 12265
CIVILIAN, SLAVER, BRAWLER, THIEF, THUG, PIRATE, PIRATE_MATE, MERCENARY = 12109, 7039, 7612, 7043, 7046, 11020, 11022, 11025               # nobody's side
CORSEC, MAWGAX, FAMBAA = 12105, 5929, 5608


class Person:
    """Somebody whom a job is about, or who fights the player there: kind to go by, model (the kind's own: None), name (a key of the
    client's creature_names, None: the kind's own), level, health, action and mind each; damage if it isn't the kind's."""

    def __init__(self, base, model, name, level, ham, damage=None):
        self.base, self.model, self.name, self.level, self.damage = base, model, name, level, damage
        self.ham = ham if isinstance(ham, tuple) else (ham, ham)


def calm(model, health=3000):
    """Somebody to be brought or spoken to: health for a stray shot."""
    return Person(CIVILIAN, model, None, 1, max(health, 3000))


# =========================
# places
# =========================

class Building:
    def __init__(self, number, planet, position, turn):
        self.id, self.planet, self.position, self.turn = number, planet, position, 2 * math.atan2(*turn)

    def world(self, x, y, z):
        c, s = math.cos(self.turn), math.sin(self.turn)
        return (round(self.position[0] + x * c + z * s, 1), round(self.position[1] + y, 1), round(self.position[2] - x * s + z * c, 1))

    def room(self, number):
        return self.id + number if number else 0


CORELLIA, DANTOOINE, LOK, NABOO, YAVIN = 0, 1, 4, 5, 9
HIDEOUT = Building(8555470, CORELLIA, (-6506.41, 398, 5990.09), (0.924606, -0.380925))
CANTINA = Building(8145375, LOK, (499.718, 11.88, 5064.89), (-0.324796, 0.945784))
RUIN = Building(6555558, DANTOOINE, (-6827, 46, 5539), (1, 0))
TEMPLE = Building(3465379, YAVIN, (5056.66, 73.6701, 5537.79), (0.707106, 0.707107))
RETREAT = Building(1418871, NABOO, (2420.63, 291.909, -3941.25), (0.648034, 0.761612))


class Npc:
    """Room 0: in the open, but by the building's own measure all the same."""

    def __init__(self, model, name, building, room, spot, facing=0.0, side=1, own="", seated=False):
        self.model, self.name, self.building, self.room, self.spot, self.facing = model, name, building, room, spot, facing
        self.side, self.own, self.seated = side, own, seated

    def row(self, number, family):
        b, facing = self.building, self.facing + (0 if self.room else self.building.turn)
        x, y, z = self.spot if self.room else b.world(*self.spot)
        first, _, last = self.own.partition(" ")
        # The spaces of a name of more than two words stay in its second part.
        return (number, b.room(self.room), family, q(self.model if self.model.startswith("object/") else f"object/mobile/shared_{self.model}.iff"), q(first) if first else "NULL",
                q(last) if last else "NULL", 8 if self.seated else 0, 0, 524288 if self.seated else 0, 1, self.side, 0, round(math.sin(facing / 2), 4), 0, round(math.cos(facing / 2), 4),
                x, y, z, b.planet, q(self.name), "'mob/creature_names'", 1)


class Giver:
    """house: where his jobs are (None: as the series). per_job: his file has what is said on giving up and going back to work for each job."""

    def __init__(self, name, file, npc, jobs, credits, standing, rewards, house=None, per_job=True, not_it="gotowork"):
        self.name, self.file, self.npc, self.jobs, self.credits = name, file, npc, jobs, credits
        self.standing, self.rewards, self.house, self.per_job, self.not_it = standing, rewards, house, per_job, not_it


def job(kind, target, name="", helper="", helpers=0, other="", others=0, brings="", carries="", all_die=0, waits=0, silent=0, stranger=None, arrives=0, not_it=None):
    """not_it: the giver's own key for "that's not it", instead of the one of his other jobs."""
    return dict(kind=kind, target=target, name=name, helper=helper, helpers=helpers, other=other, others=others, brings=brings, carries=carries, all_die=all_die,
                waits=waits, speaks=0 if silent else 1, stranger=stranger, arrives=arrives, not_it=not_it)


class Park:
    def __init__(self, series, title, head, side, first_quest, first_giver, first_conversation, first_option, first_npc, first_persistent, first_lair, first_group, building, home,
                 people, givers, keeper, keeper_talk, stranger, around, guards, rooms, waypoint, back, done, badge):
        self.__dict__.update({k: v for k, v in locals().items() if k != "self"})


R, I = "theme_park_rebel/", "theme_park_imperial/"
SIDE = {"rebel": 2, "imperial": 3}

# =========================
# the Rebels: Corellia, Lok, Dantooine, Yavin IV
# =========================

STORM = "dressed_stormtrooper_m"
TROOPERS = {
    "trooper": Person(TROOPER, None, "stormtrooper", 25, (7200, 8800)),
    "leader": Person(SQUAD_LEADER, None, "stormtrooper_squad_leader", 25, (7900, 7900)),
}
REBEL_PEOPLE = {
    **TROOPERS,
    "selonian": calm("dressed_selonian_f_01"), "montrasword": calm("dressed_rebel_army_captain_human_male_01"), "taergle": calm("dressed_commoner_old_human_male_01"),
    "drexsler": calm("dressed_noble_human_male_02"), "ithorian": calm("ithorian_male"),
    "montage": Person(SERGEANT, None, None, 12, (2900, 3100)), "sargon": Person(CAPTAIN, None, None, 20, (5900, 6100)),
    "devlin": calm("dressed_corellia_cec_officer"), "iris": Person(THIEF, "dressed_commoner_naboo_human_female_03", None, 9, (700, 750)),
    "graise": Person(NONCOM, "dressed_imperial_general_m", None, 10, (1950, 2050)), "graise_guard": Person(FIRST_LIEUTENANT, None, None, 18, (4900, 5100)),
    "graise_aide": Person(SHARPSHOOTER, None, None, 14, (3500, 3700)), "boize": Person(NONCOM, "dressed_imperial_general_m", None, 10, (2250, 2350)),
    "emil": Person(NONCOM, "dressed_imperial_officer_m_3", None, 10, (1950, 2050)),
    "deasie": calm("dressed_commoner_old_human_female_01"), "tennelt": calm("dressed_imperial_officer_m_4"), "advocate": calm("dressed_selonian_f_07"),
    "fnast": calm("dressed_criminal_thug_bothan_male_01"), "commander": calm("dressed_imperial_officer_f"),
    "engineer": calm("dressed_droidengineer_trainer_human_male_01"), "bounty_hunter": Person(MERCENARY, "dressed_bountyhunter_trainer_01", "bounty_hunter", 25, (6800, 7600)),
    "pirate": Person(PIRATE, None, "pirate", 12, (1250, 1350)), "trader": calm("dressed_criminal_smuggler_human_male_01"),
    "edycu": calm("dressed_criminal_pirate_human_male_01"), "bandit": Person(BRAWLER, "dressed_criminal_thug_human_male_02", "bandit", 5, (285, 408)),
    "bandit_leader": Person(PIRATE, None, None, 12, (1250, 1350)), "crew": Person(THIEF, "dressed_marooned_pirate_hum_m", "pirate", 9, (680, 830)),
    "friend": calm("dressed_criminal_smuggler_human_male_01"), "kerr": calm("dressed_mercenary_strong_hum_m"),
    "citizen": Person(MERCENARY, "dressed_commoner_old_human_male_02", None, 25, (7100, 7300)), "teria": calm("dressed_imperial_officer_f"),
    "kelton": calm("dressed_rebel_major_human_male_01", 5900), "bothan": calm("dressed_eisley_officer_bothan_female_01"),
    "tmman": calm("dressed_rebel_specforce_captain_human_female_01", 5400), "senior_engineer": calm("dressed_artisan_trainer_01"),
    "general": Person(SQUAD_LEADER, "dressed_imperial_general_m", None, 25, (8100, 8300)), "infiltrator": calm("dressed_imperial_officer_m_5"),
    "kurr": calm("dressed_rebel_pilot_human_male_01"), "pilot": calm("dressed_rebel_pilot_human_male_02"),
    "supervisor": calm("dressed_mand_miner_hum_01"), "team_member": calm("dressed_mand_miner_hum_03"),
    "creature": Person(MAWGAX, None, None, 25, (8200, 8400), (190, 220)), "mawgax": Person(MAWGAX, None, None, 26, (8400, 8600), (190, 220)),
    "tribesman": calm("dressed_commoner_tatooine_nikto_male_04"),
}
PISTOL_PARTS = [("blaster_barrel", 5), ("power_handler", 5), ("pistol_barrel", 5)]
CRAFT_PARTS = [("sword_core", 5), ("vibro_unit", 5), ("dispersal", 5), ("suspension", 5)]
REBEL_GIVERS = [
    Giver("C-3PO", R + "c3po", Npc("c_3po", "c_3po", HIDEOUT, 2, (-2.3, 2, 4), 2.6, 2), [
        job("deliver", "selonian", "a Selonian contact", carries="basket"),
        job("deliver", "montrasword", "Captain Montrasword", carries="analyzer"),
        job("escort", "taergle", "Captain Taergle"),
        job("deliver", "drexsler", "Captain Drexsler", carries="ledger"),
    ], [50, 100, 150, 150], {3: 50, 4: 50}, PISTOL_PARTS),
    Giver("Qual'do Herm", R + "qualdo_herm", Npc("dressed_qualdo_herm", "qualdo_herm", HIDEOUT, 5, (15, 1, -5.5), 0, 2, "Qual'do Herm"), [
        job("deliver", "ithorian", "I'klee'trao", carries="viewscreen", not_it="target:notit"),
        job("take", "montage", "Sergeant Montage", "trooper", 1, brings="compensator"),
        job("take", "sargon", "Captain Sargon", "trooper", 2, brings="datadisk"),
        job("escort", "ithorian", "I'klee'trao", "trooper", 2),
    ], [200, 250, 300, 0], {4: 75}, CRAFT_PARTS),
    Giver("Wedge Antilles", R + "wedge_antilles", Npc("wedge_antilles", "wedge_antilles", HIDEOUT, 7, (0, 1, -20.5), 0, 2), [
        job("deliver", "devlin", "Officer Devlin", carries="datadisk", not_it="target:notit"),
        job("kill", "iris", "Iris"),
        job("take", "graise", "General Graise", "graise_guard", 1, "graise_aide", 1, brings="ledger"),
        job("kill", "boize", "General Boize", "trooper", 4),
        job("take", "emil", "Officer Emil", "trooper", 2, brings="key"),
    ], [350, 400, 450, 500, 0], {5: 100}, [("ring", 1)]),
    Giver("Leia Organa", R + "princess_leia", Npc("leia_organa", "leia_organa", HIDEOUT, 11, (-10, 7, 10.5), 3.05, 2), [
        job("escort", "deasie", "Deasie A'Fresel", "trooper", 2),
        job("escort", "tennelt", "Officer Tennelt"),
        job("escort", "advocate", "the Advocate", "trooper", 2),
        job("deliver", "fnast", "Fnast", carries="datadisk"),
        job("escort", "commander", "an Imperial commander", "trooper", 2),
    ], [550, 600, 650, 700, 0], {5: 125}, [("ubese_helmet", 1), ("ubese_jacket", 1), ("ubese_pants", 1)]),
    Giver("Nien Nunb", R + "nien_nunb", 47513083261, [
        job("escort", "engineer", "an engineer"),
        job("kill", "bounty_hunter"),
        job("kill", "pirate"),
        job("deliver", "trader", "a trader", brings="hyperdrive", not_it="notit_4"),
    ], [750, 800, 850, 0], {4: 150}, [("banner", 1)], CANTINA),
    Giver("Han Solo", R + "han_solo", 47513083253, [
        job("escort", "edycu", "E'Dycu"),
        job("take", "bandit", "", "bandit", 2, brings="holocron", not_it="notit_2"),
        job("kill", "bandit_leader", "the bandit leader", "crew", 4),
        job("escort", "friend", "Han's friend", "trooper", 2),
        job("deliver", "kerr", "Nateba Kerr", carries="briefcase"),
    ], [900, 950, 1000, 1050, 0], {5: 175}, [("tantel_boots", 1), ("tantel_helmet", 1), ("tantel_chest", 1)], CANTINA),
    Giver("Captain Ackbar", R + "captain_ackbar", Npc("ackbar", "ackbar", RUIN, 8, (-14, 1, -20), 0, 2, "Captain Ackbar"), [
        job("kill", "trooper", "", "trooper", 2),
        job("take", "citizen", "a disgruntled citizen", brings="datadisk"),
        job("deliver", "teria", "Teria Alessie", carries="datadisk"),
        job("deliver", "kelton", "Jeremes Kelton", "trooper", 2, carries="datadisk"),
        job("kill", "trooper", "", "trooper", 2),
    ], [1100, 1150, 1200, 1250, 0], {5: 200}, [("bwing_suit", 1)], RUIN),
    Giver("Mon Mothma", R + "mon_mothma", Npc("mon_mothma", "mon_mothma", RUIN, 10, (-3.4, 7, -12.2), -0.6, 2), [
        job("deliver", "bothan", "a Bothan spy", carries="datadisk", not_it="target:notit"),
        job("kill", "leader", "Strike Team Leader", "trooper", 2),
        job("escort", "tmman", "Captain Altapi T'mman"),
        job("kill", "trooper", "", "trooper", 2),
        job("escort", "senior_engineer", "an engineer", "trooper", 2),
        job("take", "general", "an Imperial General", "trooper", 2, brings="datadisk"),
    ], [1300, 1350, 1400, 1450, 1500, 0], {6: 225}, [("backpack_s06", 1), ("bandolier_s04", 1)], RUIN),
    Giver("Jan Dodonna", R + "jan_dodonna", Npc("dressed_jan_dodonna", "jan_dodonna", TEMPLE, 9, (0, 0, -40), 0, 2), [
        job("kill", "trooper", "", "trooper", 2),
        job("escort", "infiltrator", "a Rebel spy", stranger="otherescort"),
        job("kill", "trooper", "", "trooper", 2, stranger=""),
        job("deliver", "kurr", "Nateba Kurr", carries="datadisk"),
        job("deliver", "pilot", "a pilot", carries="datadisk"),
    ], [1550, 1600, 1650, 1700, 0], {5: 250}, [("sword", 1), ("vibroblade", 1)], TEMPLE),
    Giver("Luke Skywalker", R + "luke_skywalker", Npc("luke_skywalker", "luke_skywalker", TEMPLE, 11, (1.2, -6, -26.8), 3.14, 2), [
        job("escort", "supervisor", "Supervisor"),
        job("take", "creature", "a big creature", brings="recording_rod", silent=1, not_it="notit_2"),
        job("escort", "team_member", "Expedition Team Member"),
        job("take", "mawgax", brings="cage", silent=1, not_it="notit_4"),
        job("deliver", "tribesman", "Tribe Member", carries="cage"),
    ], [1750, 1800, 1850, 1900, 1950], {5: 300}, [("republic_blaster", 1)], TEMPLE),
]
KEEPER_TALK = {     # who has done nothing, who is through, confirm, done, who isn't through, not now, what it means, no member, goes on, what if he does, what if he goes on
    "rebel": dict(none="s_3547d92c", ask="s_3315cf03", sure="s_11f0619b", done="s_7666799", partly="s_2eadaa06", no="s_ea196d60", means="s_48d3face", stranger="s_b1f9a8ac",
                  goes_on="s_45b87508", if_reset="s_deeb1462", if_on="s_3d89228f", yes="s_9bc93d72", certain="s_dc1c8663"),
    "imperial": dict(none="s_8886fdb", ask="s_5c8a1b58", sure="s_b193a14c", done="s_f1105bbd", partly="s_ac97bdc2", no="s_ea196d60", means="s_37160714", stranger="s_cc3c10d2",
                     goes_on="s_f2538a47", if_reset="s_ce56f943", if_on="s_2380d732", yes="s_ff20b1f1", certain="s_4fd35e09"),
}

REBEL_HEAD = """-- The Rebels' theme park (docs/FACTION_PARKS.md), written by tools/reference/faction_parks_sql.py: edit that, not
-- this. 48 jobs from C-3PO in the hideout on Corellia over Lok and Dantooine to Luke Skywalker on Yavin IV; who is
-- there, what they say (keys of the client's texts) and what they pay, the doors, the hideout's guards.
--
-- Needs migrations 245, 250 and 251. Safe to run twice; without it the hideout is empty.
USE swganh;
"""
REBELS = Park(
    series="rebel_hideout", title="the Rebels", head=REBEL_HEAD, side="rebel", first_quest=301, first_giver=101, first_conversation=301, first_option=10001, first_npc=14001,
    first_persistent=47513092001, first_lair=9001, first_group=9001, building=HIDEOUT, home=(0, 0, 27), people=REBEL_PEOPLE, givers=REBEL_GIVERS,
    keeper=Npc("theme_park_record_keeper_rebel", "", HIDEOUT, 10, (6, 7, -5.2), 0, 2, "Falton Molard"), keeper_talk=KEEPER_TALK["rebel"], stranger=("theme_park/messages", "no_faction"),
    around=[
        Npc("r2d2", "r2", HIDEOUT, 2, (-4, 1, -0.7), 1, 2, "R2-D2"),
        Npc("dressed_rebel_trooper_human_male_01", "rebel_corporal", HIDEOUT, 1, (-3, 1, 17.5), 0, 2), Npc("dressed_rebel_trooper_twk_female_01", "rebel_corporal", HIDEOUT, 1, (3, 1, 17.5), 0, 2),
        Npc("dressed_rebel_crewman_human_male_02", "rebel_lance_corporal", HIDEOUT, 10, (-10, 7, -12), 2.4, 2),
        Npc("dressed_rebel_first_lieutenant_moncal_female_01", "rebel_first_lieutenant", HIDEOUT, 10, (-8.5, 7, -13.2), -0.8, 2),
        Npc("dressed_rebel_pilot_sullustan_male_01", "rebel_staff_corporal", HIDEOUT, 7, (3.5, 1, -19), -1.7, 2),
        Npc("dressed_rebel_trooper_human_male_01", "rebel_corporal", RUIN, 1, (-3, 1, 17.5), 0, 2), Npc("dressed_rebel_trooper_bith_m_01", "rebel_corporal", RUIN, 1, (3, 1, 17.5), 0, 2),
        Npc("dressed_rebel_brigadier_general_moncal_female", "rebel_brigadier_general", RUIN, 10, (-1.6, 7, -9.5), -2.5, 2),
        Npc("dressed_rebel_army_captain_bothan_male", "rebel_army_captain", RUIN, 10, (1.5, 7, -11), -1.6, 2),
        Npc("dressed_rebel_trooper_human_female_01", "rebel_corporal", TEMPLE, 9, (-4.5, 0, -24.5), -1.57, 2), Npc("dressed_rebel_trooper_twk_male_01", "rebel_corporal", TEMPLE, 9, (3.5, 0, -41.5), -0.6, 2),
    ],
    # who fights: kind, name, building, where before it
    guards=[(REBEL, HIDEOUT, (-4.5, 0, 26.5)), (REBEL, HIDEOUT, (4.5, 0, 26.5)), (REBEL_GUARD, HIDEOUT, (-12, 0, 40)), (REBEL_GUARD, HIDEOUT, (12, 0, 40)),
            (REBEL_GUARD, RUIN, (-5, 0, 27)), (REBEL_GUARD, RUIN, (5, 0, 27))],
    # building, room, whose jobs have to be done ("": open to all members), warning, door, into the open
    rooms=[(HIDEOUT, 1, "", R + "warning:foyer1", (0, .9, 20.5), 1), (HIDEOUT, 12, "", R + "warning:foyer1", (10.6, 6.9, 16), 1),
           (TEMPLE, 9, "Mon Mothma", R + "warning:dodonna", (-8.3, 0, -23), 0), (TEMPLE, 11, "Jan Dodonna", R + "warning:luke", (-5.4, -6, -35.5), 0)],
    # 35 is misspelt in the client's file
    waypoint=lambda giver, n, whole: f"@{R}quest_details:rebel_{'hidout' if whole == 35 else 'hideout'}_{whole}", back=lambda giver, n: f"@{R}quest_details:rebel_hideout_return",
    done="rebel_completion_message", badge="bdg_thm_park_rebel_badge")

# =========================
# the Imperials: Naboo
# =========================

IMPERIAL_PEOPLE = {
    "moff": calm("dressed_imperial_moff_m"), "sympathizer": Person(REBEL_SERGEANT, "dressed_commoner_naboo_human_male_04", None, 12, (2800, 2900)),
    "rebel": Person(REBEL_GUARD, "dressed_rebel_corporal_moncal_male_01", "rebel_corporal", 12, (2530, 3030)),
    "assassin": Person(MERCENARY, "dressed_criminal_assassin_human_male_01", "assassin", 16, (4300, 4480)),
    "programmer": Person(REBEL_MASTER, "dressed_droidengineer_trainer_rodian_male_01", None, 16, (4150, 4500)), "ra7": calm("ra7_bug_droid"),
    "suspect": calm("dressed_noble_human_male_03"), "rebel_leader": calm("dressed_diplomat_zabrak_male_01"),
    "courier": Person(BRAWLER, "dressed_commoner_naboo_human_male_07", None, 5, (280, 320)), "slicer": calm("dressed_criminal_slicer_human_male_01"),
    "counterfeiter": Person(SLAVER, "dressed_criminal_smuggler_human_male_01", None, 4, (185, 195)), "owner": Person(SLAVER, "dressed_noble_human_female_02", None, 4, (175, 185)),
    "father": Person(SLAVER, "dressed_noble_old_human_male_02", None, 4, (195, 205)), "journalist": calm("dressed_commoner_naboo_human_female_06"),
    "propagandist": calm("dressed_noble_human_male_01"), "dolman": calm("dressed_imperial_captain_m"),
    "scavenger": Person(BRAWLER, "dressed_criminal_thug_human_male_01", "thug", 5, (270, 280)), "winthazen": calm("dressed_imperial_officer_m_2"),
    "fambaa": Person(FAMBAA, None, None, 34, (9000, 10000)), "keeloo": Person(BRAWLER, "dressed_criminal_thug_human_female_01", None, 5, (295, 305)),
    "commando": Person(REBEL, "dressed_rebel_commando_human_male_01", "rebel_commando", 28, (8400, 8600)), "soldier": Person(REBEL_GUARD, "dressed_rebel_trooper_human_male_01", "rebel_corporal", 12, (2450, 2600)),
    "strong_thug": Person(MERCENARY, "dressed_criminal_thug_rodian_male_01", "thug", 16, (4200, 4500)), "thug": Person(BRAWLER, "dressed_criminal_thug_human_male_02", "thug", 5, (250, 350)),
    "fighter": Person(THUG, "dressed_criminal_thug_rodian_male_01", "thug", 12, (1450, 1550)), "smuggler": Person(BRAWLER, "dressed_borvos_thug", "borvos_thug", 5, (270, 350)),
    "borvo": Person(BRAWLER, "dressed_noble_fat_twilek_male_02", None, 5, (300, 350)), "mercenary": Person(THUG, "dressed_borvos_mercenary", "borvos_mercenary", 11, (1050, 1150)),
    "ringleader": calm("dressed_criminal_thug_human_male_01"), "security": Person(CORSEC, "dressed_rsf_security_officer", "rsf_security_officer", 12, (1100, 1250)),
    "altah": calm("dressed_noble_naboo_twilek_female_01"), "false_ringleader": Person(BRAWLER, "dressed_criminal_thug_human_male_01", None, 6, (325, 335)),
    "council": calm("dressed_diplomat_human_male_02"), "rebel_general": Person(REBEL_GUARD, "dressed_rebel_general_human_female_01", "rebel_general", 14, (2550, 2650)),
    "whitesun": Person(THUG, "dressed_commoner_tatooine_bith_male_03", None, 11, (1150, 1190)), "mara_jade": calm("mara_jade"),
    "davin_lars": Person(THUG, "dressed_commoner_naboo_human_female_02", None, 11, (1210, 1250)), "broker": calm("dressed_criminal_smuggler_human_male_01"),
    "angry_broker": Person(MERCENARY, "dressed_criminal_smuggler_human_male_01", None, 16, (4400, 4600)), "bodyguard": Person(MERCENARY, "dressed_criminal_assassin_human_male_01", "assassin", 16, (4000, 4700)),
    "kayderr": Person(THUG, "dressed_commoner_old_human_male_02", None, 12, (1380, 1420)),
}
NOT_IT = "notit_%d"
IMPERIAL_GIVERS = [
    Giver("Kaja Or'Zee", I + "kaja_orzee", Npc("kaja_orzee", "kaja_orzee", RETREAT, 1, (3, .2, -14), 0, 3, "Kaja Or'Zee"), [
        job("escort", "moff", "the Moff", arrives=1),
        job("take", "sympathizer", "a Rebel sympathizer", "rebel", 3, brings="datadisk"),
        job("kill", "assassin"),
        job("kill", "programmer", "a droid programmer", "rebel", 3),
        job("escort", "ra7", "RA-7", arrives=1),
    ], [75, 150, 225, 300, 0], {5: 75}, [("scope", 4), ("stock", 4), ("rifle_barrel", 4)], per_job=False, not_it=NOT_IT),
    Giver("Loam Redge", I + "loam_redge", Npc("loam_redge", "loam_redge", RETREAT, 4, (19.8, .2, -42), 0.9, 3), [
        job("escort", "suspect", "a noble", arrives=1),
        job("escort", "rebel_leader", "a Rebel leader", arrives=1),
        job("take", "courier", "a Rebel courier", brings="datadisk"),
        job("escort", "slicer", "a slicer", arrives=1),
    ], [375, 450, 525, 0], {4: 125}, [("storm_helmet", 1), ("storm_chest", 1), ("storm_leggings", 1)], per_job=False, not_it=NOT_IT),
    Giver("Lord Hethrir", I + "lord_hethrir", Npc("lord_hethrir", "lord_hethrir", RETREAT, 5, (5.1, .2, -41.4), -0.5, 3), [
        job("take", "counterfeiter", "a counterfeiter", brings="datadisk", waits=1),
        job("take", "owner", "an Alderaanian", brings="datadisk", waits=1),
        job("kill", "father", "an old man"),
        job("deliver", "journalist", "a HoloNet journalist", carries="datadisk"),
        job("escort", "propagandist", "a propagandist", arrives=1),
    ], [600, 675, 750, 825, 0], {5: 175}, [("medallion", 1)], per_job=False, not_it=NOT_IT),
    Giver("Captain Thrawn", I + "thrawn", Npc("object/mobile/naboo_npc/shared_thrawn.iff", "", RETREAT, 0, (-24, 0, -47), 0.7, 3, "Captain Thrawn"), [
        job("escort", "dolman", "Commander Dolman"),
        job("take", "scavenger", brings="hyperdrive", not_it="notit_2"),
        job("deliver", "winthazen", "Geg Winthazen", carries="datadisk"),
        job("take", "fambaa", brings="shisa", not_it="notit_4"),
        job("take", "keeloo", "Seldair Keeloo", brings="firework", not_it="notit_5"),
        job("kill", "commando", "", "soldier", 2),
    ], [900, 975, 1050, 1125, 1200, 0], {6: 225}, [("atat_helmet", 1, 1), ("atat_suit", 1, 1), ("tie_helmet", 1, 2), ("tie_suit", 1, 2)]),
    Giver("Colonel Veers", I + "veers", Npc("object/mobile/naboo_npc/shared_veers.iff", "", RETREAT, 0, (-22.4, 0, -45.6), 3.9, 3, "Colonel Veers"), [
        job("take", "soldier", "", "strong_thug", 1, "thug", 1, brings="datadisk"),
        job("kill", "soldier", "", "fighter", 1, "thug", 1),
        job("take", "smuggler", "", "strong_thug", 1, brings="datadisk"),
        job("kill", "borvo", "Borvo the Twi'lek", "thug", 3),
        job("kill", "mercenary", "", "thug", 3, all_die=1),
    ], [1275, 1350, 1425, 1500, 0], {5: 275}, [("bandolier_s02", 1), ("backpack_s03", 1)], not_it="notit"),
    Giver("the Emperor", I + "emperor", Npc("palpatine", "palpatine", RETREAT, 15, (13, 21, -25.5), 3.14, 3), [
        job("escort", "ringleader", "a ringleader", arrives=1),
        job("deliver", "ringleader", "a ringleader", carries="ledger"),
        job("kill", "security", "", "thug", 4, waits=1),
        job("escort", "altah", "Altah", arrives=1),
        job("take", "false_ringleader", "a ringleader", "thug", 4, brings="ledger"),
        job("deliver", "council", "a messenger of the Council", carries="datadisk"),
        job("kill", "rebel_general", "", "soldier", 4),
    ], [1575, 1650, 1725, 1800, 1875, 1950, 0], {7: 325}, [("sword", 1)], not_it=NOT_IT),
    Giver("Darth Vader", I + "darth_vader", Npc("darth_vader", "darth_vader", RETREAT, 13, (-56.8, .2, -24.1), 1.57, 3), [
        job("take", "whitesun", "Haro Whitesun", brings="datadisk"),
        job("deliver", "mara_jade", "Mara Jade", brings="ledger"),
        job("take", "davin_lars", "Mellag Davin-Lars", brings="ledger"),
        job("deliver", "broker", "Mattias", brings="ledger"),
        job("kill", "angry_broker", "Mattias", "bodyguard", 2, waits=1),
        job("take", "kayderr", "Kayderr", brings="datadisk"),
    ], [2025, 2100, 2175, 2250, 2325, 2400], {6: 425}, [("e11", 1)], per_job=False, not_it=NOT_IT),
]


def imperial_waypoint(giver, n, whole):
    # Thrawn's and Veers' files have no names for them
    return f"@{I}quest_details:imperial_retreat_{whole}" if giver.name in ("Captain Thrawn", "Colonel Veers") else f"@{giver.file}:waypoint_name_{n}"


IMPERIAL_HEAD = """-- The Imperials' theme park (docs/FACTION_PARKS.md), written by tools/reference/faction_parks_sql.py: edit that,
-- not this. 38 jobs in the Emperor's Retreat on Naboo, from Kaja Or'Zee by the door to Darth Vader; who is there,
-- what they say (keys of the client's texts) and what they pay, the doors, the guards.
--
-- Needs migrations 245, 250 and 251. Safe to run twice; without it the retreat is as it was.
USE swganh;
"""
IMPERIALS = Park(
    series="emperors_retreat", title="the Emperor's Retreat", head=IMPERIAL_HEAD, side="imperial", first_quest=351, first_giver=121, first_conversation=321, first_option=12001, first_npc=14101,
    first_persistent=47513093001, first_lair=9101, first_group=9101, building=RETREAT, home=(1, 0, -4), people=IMPERIAL_PEOPLE, givers=IMPERIAL_GIVERS,
    keeper=Npc("theme_park_record_keeper_imperial", "", RETREAT, 2, (32.7, .2, -36.5), 0, 3, "Wurson Harro"), keeper_talk=KEEPER_TALK["imperial"], stranger=(I + "warning", "not_imperial"),
    around=[
        Npc("emperor_royal_guard", "emperor_royal_guard", RETREAT, 3, (11, .2, -30.8), 0, 3), Npc("emperor_royal_guard", "emperor_royal_guard", RETREAT, 3, (15, .2, -30.8), 0, 3),
        Npc("emperor_royal_guard", "emperor_royal_guard", RETREAT, 15, (10.8, 20, -27.4), 3.14, 3), Npc("emperor_royal_guard", "emperor_royal_guard", RETREAT, 15, (15.2, 20, -27.4), 3.14, 3),
        Npc("ra7_bug_droid", "ra7_bug_droid", RETREAT, 5, (2.5, .2, -43), 0.8, 3),
        Npc(STORM, "stormtrooper", RETREAT, 13, (-42.5, .2, -20.5), 1.2, 3), Npc(STORM, "stormtrooper", RETREAT, 13, (-42.5, .2, -27.5), 1.9, 3),
        Npc(STORM, "stormtrooper", RETREAT, 3, (4, .2, -24), 1.3, 3), Npc(STORM, "stormtrooper", RETREAT, 3, (5.4, .2, -23.8), -1.8, 3),
        Npc("mouse_droid", "mouse_droid", RETREAT, 8, (-30, .2, -12.5), 1.57, 3),
        Npc("atst", "at_st", RETREAT, 0, (-16, 0, 24), 0.2, 3), Npc("atst", "at_st", RETREAT, 0, (18, 0, 24), -0.2, 3),
    ],
    guards=[(TROOPER, RETREAT, (-4, 0, -4)), (TROOPER, RETREAT, (6, 0, -4)), (12237, RETREAT, (-9, 0, 14)), (12237, RETREAT, (11, 0, 14)), (TROOPER, RETREAT, (-30, 0, 6)), (TROOPER, RETREAT, (32, 0, 6))],
    rooms=[(RETREAT, 1, "", I + "warning:not_imperial", (1, .2, -10), 1), (RETREAT, 3, "Kaja Or'Zee", I + "warning:kaja_orzee", (31.6, .2, -31.5), 0),
           (RETREAT, 5, "Loam Redge", I + "warning:loam_redge", (2.5, .2, -36.7), 0), (RETREAT, 7, "Lord Hethrir", I + "warning:lord_hethrir", (-5.6, .2, -31.5), 0),
           (RETREAT, 9, "Lord Hethrir", I + "warning:lord_hethrir", (-23, 0, -33.6), 1), (RETREAT, 6, "Colonel Veers", I + "warning:veers", (13, .6, -31.8), 0),
           (RETREAT, 13, "the Emperor", I + "warning:vader", (-39.2, .2, -24), 0)],
    waypoint=imperial_waypoint, done="imperial_completion_message", badge="bdg_thm_park_imperial_badge",
    back=lambda giver, n: f"@{I}quest_details:imperial_retreat_return" if giver.name in ("Captain Thrawn", "Colonel Veers") else f"@{giver.file}:return_waypoint_name_{n}")

# =========================
# writing it
# =========================


def people(park):
    print("-- who is there; the rest of what they are is that of the kind they go by")
    ids = {"": 0}
    for i, (key, p) in enumerate(park.people.items()):
        ids[key] = npc = park.first_npc + i
        print(f"INSERT IGNORE INTO non_persistent_npcs (id, family, species_id, loot_group_id, type, stf_variable_id, stf_file_id, level, faction, posture, moodID, state, scale)\n"
              f"  SELECT {npc}, family, species_id, loot_group_id, {q(f'object/mobile/shared_{p.model}.iff') if p.model else 'type'}, {q(p.name) if p.name else 'stf_variable_id'}, stf_file_id, "
              f"{p.level}, faction, posture, moodID, state, scale FROM non_persistent_npcs WHERE id = {p.base};")
        cases = {"creature_ham_min": p.ham[0], "creature_ham_max": p.ham[1], "creature_is_aggressive": 0, "creature_is_roaming": 0, "stalking": 0, "creature_faction_points": max(1, p.ham[1] // 100)}
        if p.damage:
            cases.update(creature_damage_min=p.damage[0], creature_damage_max=p.damage[1])
        print(f"INSERT INTO non_persistent_npc_attributes (npc_id, attribute_id, value, `order`)\n"
              f"  SELECT {npc}, a.attribute_id, CASE t.name " + " ".join(f"WHEN '{n}' THEN {v}" for n, v in cases.items())
              + f" ELSE IF(t.name IN ({', '.join(map(q, BASE_STATS))}), {sum(p.ham) // 2}, a.value) END, a.`order`\n"
              f"    FROM non_persistent_npc_attributes a INNER JOIN attributes t ON (t.id = a.attribute_id)\n"
              f"   WHERE a.npc_id = {p.base} AND NOT EXISTS (SELECT 1 FROM non_persistent_npc_attributes b WHERE b.npc_id = {npc});")
        ATTRIBUTES.append(("non_persistent_npc_attributes", "npc_id", [(npc, "creature_ham_max", p.ham[1])]))
    print()
    return ids


def talk(park):
    print("-- what the givers say: seven pages for each job, seven besides, then what is said for each job on going back to work, giving up and bringing the wrong thing")
    options, batches, pages, not_it = [], [], [], {}

    def answers(file, *given):
        batch = park.first_option + (batches[-1][0] - park.first_option + 1 if batches else 0)
        for key, event, page in given:
            options.append((park.first_option + len(options), "NULL", q(file), q(key), event, page))
            batches.append((batch, options[-1][0]))
        return batch

    def page(conversation, number, file, key, answer=0):
        pages.append((conversation, number, "''", q(file), q(key), answer, 0))

    # The server finds a page by its place: no number may be missing.
    for i, giver in enumerate(park.givers, 1):
        c, f, jobs = park.first_conversation + i, giver.file, len(giver.jobs)
        last, wrong = jobs * 7, [n for n, j in enumerate(giver.jobs, 1) if j["brings"]]
        back, reset = last + 7, last + 7 + jobs                                         # their pages, + n
        sorry = {n: ((f"player_sorry_{n}" if giver.per_job else "player_sorry", 0, back + n), (f"player_reset_{n}" if giver.per_job else "player_reset", GIVE_UP, reset + n))
                 for n in range(1, jobs + 1)}
        for n in range(1, jobs + 1):
            p = (n - 1) * 7
            yes, no = (f"player_1_{n}", TAKE, p + 2), (f"player_2_{n}", 0, p + 3)
            page(c, p + 1, f, f"npc_1_{n}", answers(f, yes, no, (f"player_3_{n}", 0, p + 4)))
            page(c, p + 2, f, f"npc_2_{n}")
            page(c, p + 3, f, f"npc_3_{n}")
            page(c, p + 4, f, f"npc_4_{n}", answers(f, yes, no))
            page(c, p + 5, f, f"npc_work_{n}", answers(f, *sorry[n]))
            page(c, p + 6, f, f"npc_failure_{n}")
            page(c, p + 7, f, f"npc_reward_{n}")
        page(c, last + 1, f, "notyet")
        page(c, last + 2, f, "next")
        page(c, last + 3, "theme_park/messages", "no_faction")
        for k, key in ((4, "npc_backtowork_1"), (5, "npc_reset_1" if giver.per_job else "npc_reset"), (6, "npc_work_1")):   # not used here
            page(c, last + k, f, key)
        page(c, last + 7, *park.stranger)
        for n in range(1, jobs + 1):
            page(c, back + n, f, f"npc_backtowork_{n}")
        for n in range(1, jobs + 1):
            page(c, reset + n, f, f"npc_reset_{n}" if giver.per_job else "npc_reset")
        for k, n in enumerate(wrong, 1):
            own = giver.jobs[n - 1]["not_it"]
            key = own or (giver.not_it % n if "%" in giver.not_it else giver.not_it)
            page(c, reset + jobs + k, f, key, answers(f, *sorry[n]))
            not_it[(giver.name, n)] = reset + jobs + k
    k, c, f = park.keeper_talk, park.first_conversation, f"conversation/theme_park_record_keeper_{park.side}"
    yes, not_now, entails = (k["yes"], 0, 3), ("s_6e88ecc1", 0, 6), ("s_3cf75f2d", 0, 7)
    on, if_reset, if_on = ("s_e3c4a3d5", 0, 9), ("s_a76f22bf", 0, 10), ("s_14693cf1", 0, 11)
    page(c, 1, f, k["none"])
    page(c, 2, f, k["ask"], answers(f, yes, not_now, entails))
    page(c, 3, f, k["sure"], answers(f, (k["certain"], RESET, 4), ("s_93e226b7", 0, 6)))
    page(c, 4, f, k["done"])
    page(c, 5, f, k["partly"], answers(f, yes, on, if_reset, if_on))
    page(c, 6, f, k["no"])
    page(c, 7, f, k["means"], answers(f, yes, not_now))
    page(c, 8, f, k["stranger"])
    page(c, 9, f, k["goes_on"])
    page(c, 10, f, k["if_reset"], answers(f, yes, on))
    page(c, 11, f, k["if_on"], answers(f, yes, on))
    insert("conversations", "id, description", [(c, q(f"{park.title}: the record keeper"))] + [(c + i, q(f"{park.title}: {g.name}")) for i, g in enumerate(park.givers, 1)])
    insert("conversation_options", "id, customText, stf_file, stf_variable, event, pageLink", options)
    insert("conversation_option_batches", "id, option_id", batches)
    insert("conversation_pages", "conversation_id, page, customText, stfFile, stfVariable, option_batch, animation", pages)
    return not_it


def stand(park):
    print("-- the givers, the record keeper and who else is there")
    new, talks, there = [], [], []
    for conversation, npc in enumerate([park.keeper] + [g.npc for g in park.givers], park.first_conversation):
        number = npc if isinstance(npc, int) else park.first_persistent + 2 * len(new)
        if isinstance(npc, int):
            there.append(npc)
        else:
            new.append(npc.row(number, SCRIPTED))
        talks.append((number, conversation))
    new += [npc.row(park.first_persistent + 2 * (len(new) + i), TOWNSFOLK) for i, npc in enumerate(park.around)]
    insert("persistent_npcs", "id, parentId, family, type, firstName, lastName, posture, moodId, state, cl, faction, oX, oY, oZ, oW, x, y, z, planet_id, stf_variable_id, stf_file_id, scale", new)
    if there:
        print(f"UPDATE persistent_npcs SET family = {SCRIPTED} WHERE id IN ({', '.join(map(str, there))});\n")
    attributes("persistent_npc_attributes", "npc_id", [(n, "base_conversation", c) for n, c in talks] + [(n, "quest_sign", 1) for n, c in talks if c != park.first_conversation])


def guards(park):
    print("-- the guards outside: a post each, as the towns' garrisons (migration 107)")
    kinds = sorted({k for k, _, _ in park.guards})
    region = {CORELLIA: 939, DANTOOINE: 940, NABOO: 938}
    insert("spawns", "id, spawn_x, spawn_z, spawn_width, spawn_length, spawn_planet, spawn_density", sorted({(region[b.planet], 0, 0, 1, 1, b.planet, 1) for _, b, _ in park.guards}))
    # its foreign keys lead to a table that isn't there
    print("SET @parks_checks = @@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS = 0;\n")
    insert("creature_groups", "id, creature_group_id, creature_id", [(park.first_group + i, park.first_group + i, k) for i, k in enumerate(kinds)])
    lairs, values = [], []
    for i, (kind, building, spot) in enumerate(park.guards):
        lair = park.first_lair + i
        x, y, z = building.world(*spot)
        turn = building.turn
        lairs.append((lair, region[building.planet], 9, 1, GUARD_POST, park.first_group + kinds.index(kind), 1, x, y, z, round(math.sin(turn / 2), 4), round(math.cos(turn / 2), 4)))
        values += [(lair, a, v) for a, v in (("lair_fix_position", 1), ("lair_at_poi", 1), ("lair_invisible", 1), ("lair_wave_size", 1), ("lair_passive_waves", 1), ("lair_respawn_delay", 300000),
                                             ("lair_creatures_max_spawn_distance", 0), ("lair_creatures_respawn_delay", 300000), ("creature_xp", 0), ("creature_health", 1000),
                                             ("creature_strength", 1000), ("creature_constitution", 1000))]
    insert("lairs", "id, creature_spawn_region, family, faction, lair_template, creature_group, count, spawn_x, spawn_y, spawn_z, spawn_dir_Y, spawn_dir_W", lairs)
    attributes("lair_attributes", "lair_id", values, FIRST_LAIR_ATTRIBUTE + 100 * (park.first_lair - 9001))
    print("SET FOREIGN_KEY_CHECKS = @parks_checks;\n")


def quests(park, ids, not_it):
    print("-- the jobs: anybody of that side begins, whatever the standing (players of 2004 did so with little over the 200 that a member has)")
    x, y, z = park.building.world(*park.home)
    insert("quest_series", "series, planet_id, faction, standing, building_id, x, y, z, home_name, keeper_conversation, done_message, members, keeper_partly, keeper_stranger",
           [(q(park.series), park.building.planet, q(park.side), 0, park.building.id, x, y, z, q(park.back(park.givers[0], 1)), park.first_conversation, q(park.done), 1, 5, 8)])
    outside = {CANTINA: (53, 0, -3.6), RUIN: (0, 0, 27), TEMPLE: (15.9, 0, 24)}
    numbers = {g.name: park.first_giver + i for i, g in enumerate(park.givers)}
    insert("quest_givers", "giver_id, series, place, conversation_id, text_file, planet_id, building_id, x, y, z, home_name",
           [(numbers[g.name], q(park.series), i, park.first_conversation + i, q(g.file), *((g.house.planet, g.house.id, *g.house.world(*outside[g.house]), q(park.back(g, 1))) if g.house else ["NULL"] * 6))
            for i, g in enumerate(park.givers, 1)])
    rows, definitions, rewards = [], [], []
    for g in park.givers:
        assert len(g.jobs) == len(g.credits)
        for n, j in enumerate(g.jobs, 1):
            whole = len(rows) + 1
            quest = park.first_quest + whole - 1
            definitions.append((quest, q(f"{park.series}_{whole}")))
            calm_one = j["kind"] in ("escort", "deliver")
            stranger = j["stranger"] if j["stranger"] is not None else f"dontknowyou_{n}" if calm_one else ""
            at_target = "" if not j["carries"] or j["not_it"] == "target:notit" else f"notit_{n}"
            rows.append((quest, numbers[g.name], n, q(j["kind"]), ids[j["target"]], q(j["name"]), ids[j["helper"]], j["helpers"], j["all_die"], j["speaks"], q(stranger), *THINGS[j["brings"]],
                         *THINGS[j["carries"]], q(park.waypoint(g, n, whole)), 0, ids[j["other"]], j["others"], j["waits"], q(at_target), not_it.get((g.name, n), 0), j["arrives"], q(park.back(g, n))))
            if g.credits[n - 1]:
                rewards.append((quest, 2, 0, "'credits'", "''", 0, 0, g.credits[n - 1], 0, 0))
            if n in g.standing:
                rewards.append((quest, 2, 1, "'faction'", q(park.side), 0, 0, g.standing[n], 0, 0))
        rewards += [(quest, 2, 10 + k, "'item'", "''", *THINGS[t[0]], t[1], 1 if len(g.rewards) > 1 else 0, t[2] if len(t) > 2 else 0) for k, t in enumerate(g.rewards)]
    rewards.append((quest, 2, 2, "'badge'", q(park.badge), 0, 0, 1, 0, 0))
    insert("quest_definitions", "quest_id, name", definitions)
    insert("quest_jobs", "quest_id, giver_id, number, kind, target, target_name, helper, helpers, all_die, speaks, stranger, brings_family, brings_type, carries_family, carries_type, waypoint, "
           "seconds, other, others, waits, not_it, not_it_page, says_arrived, back", rows)
    insert("quest_rewards", "quest_id, step, place, kind, what, item_family, item_type, amount, one_of, bundle", rewards)
    insert("quest_series_rooms", "series, cell_id, giver_id, warning, door_x, door_y, door_z, members_only, outside",
           [(q(park.series), b.room(room), numbers.get(who, 0), q("@" + warning), *(b.world(*door) if out else door), 0 if who else 1, out) for b, room, who, warning, door, out in park.rooms])


def write(park):
    print(park.head)
    ids = people(park)
    not_it = talk(park)
    stand(park)
    guards(park)
    quests(park, ids, not_it)


# =========================
# since migration 254: what only members may wear, and doors
# =========================

CLIENT, PUBLISH_14 = "the client: a declared member; a player's report of 2004", "Publish 14 (9 March 2005): coverts can wear armor"
# item type: side, least status, stays on when that is over, source
WEAR = {
    **{THINGS[k][1]: ("imperial", "special_forces", 0, CLIENT) for k in ("storm_helmet", "storm_chest", "storm_leggings", "atat_suit", "tie_suit")},
    THINGS["bwing_suit"][1]: ("rebel", "special_forces", 0, CLIENT),
    786: ("imperial", "special_forces", 0, "2004 guide p. 167: uniforms only while Special Forces"),                                  # Imperial Command Hat
    **{i: ("imperial", "combatant", 0, PUBLISH_14) for i in (531, 658, 714, 717, 829, 853, 963, 1117, 1228, 1266)},                 # Stormtrooper armor
    **{i: ("rebel", "combatant", 0, PUBLISH_14) for i in (525, 532, 795, 969, 995, 1148, 1273)},                                    # Marine armor
    774: ("rebel", "combatant", 1, "swganh wiki: Combatant or Special Forces; Publish 12: backpacks stay on"),                      # Marine Armor Backpack
}
WEAR_HEAD = """-- Things that only members of a side may put on (docs/FACTIONS.md, "What only members may wear"), written by
-- tools/reference/faction_parks_sql.py: edit that, not this. A zone reads them when it starts.
-- Safe to run twice; without it everybody may wear everything.
USE swganh;

CREATE TABLE IF NOT EXISTS wear_rules (
  item_type INT(10) UNSIGNED NOT NULL PRIMARY KEY COMMENT 'item_types',
  side ENUM('rebel', 'imperial') NOT NULL,
  status ENUM('combatant', 'special_forces') NOT NULL COMMENT 'combatant: Special Forces too',
  stays_on TINYINT(1) UNSIGNED NOT NULL DEFAULT 0 COMMENT '0: comes off when the status is over; 1: only can''t be put on again',
  source VARCHAR(128) NOT NULL DEFAULT ''
) ENGINE=InnoDB DEFAULT CHARSET=utf8;
"""
DOORS_HEAD = """-- Doors of the two sides' theme parks (docs/FACTION_PARKS.md), written by tools/reference/faction_parks_sql.py: edit
-- that, not this. Imperial pilots get to the two trainers behind the doors of the Emperor's Retreat, whatever jobs
-- they have done there; the ruins on Dantooine let in Rebels only, as the hideout does.
--
-- Needs migration 252 and 253. Safe to run twice; without it the doors are as they were.
USE swganh;

ALTER TABLE quest_series_rooms
  ADD COLUMN IF NOT EXISTS skill VARCHAR(64) NOT NULL DEFAULT '' COMMENT 'members with this skill get in, whatever they have done';
"""
PILOT = "pilot_imperial_navy_novice"
PILOTS_ROOMS = (3, 7, 9, 13)        # the hall with the first trainer beside it, the corridors, the balcony's door, the second trainer
MORE_ROOMS = [(RUIN, 1, "", R + "warning:foyer1", (0, .9, 20.5), 1), (RUIN, 12, "", R + "warning:foyer1", (10.6, 6.9, 16), 1)]


def wear():
    print(WEAR_HEAD)
    insert("wear_rules", "item_type, side, status, stays_on, source", [(i, q(side), q(status), stays, q(source)) for i, (side, status, stays, source) in sorted(WEAR.items())])


def doors():
    print(DOORS_HEAD)
    print(f"UPDATE quest_series_rooms SET skill = {q(PILOT)} WHERE series = {q(IMPERIALS.series)} AND cell_id IN ({', '.join(str(RETREAT.room(n)) for n in PILOTS_ROOMS)});\n")
    insert("quest_series_rooms", "series, cell_id, giver_id, warning, door_x, door_y, door_z, members_only, outside",
           [(q(REBELS.series), b.room(room), 0, q("@" + warning), *b.world(*door), 1, out) for b, room, _, warning, door, out in MORE_ROOMS])


if __name__ == "__main__":
    {"things": things, "rebels": lambda: write(REBELS), "imperials": lambda: write(IMPERIALS), "wear": wear, "doors": doors}[sys.argv[1]]()
