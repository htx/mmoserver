#!/usr/bin/env python3
"""Writes migration 242, the jobs in Jabba's palace (docs/JABBA.md): python3 tools/reference/jabba_sql.py > mmoserverdb/migrations/242_jabba.sql"""

STF = "theme_park_jabba/"
PALACE, SCRIPTED = 1177465, 13
FIRST_QUEST, FIRST_NPC, FIRST_ITEM, FIRST_CONVERSATION, FIRST_OPTION, FIRST_BATCH = 101, 12600, 3500, 140, 3400, 3400
TAKE, GIVE_UP, RESET = 47, 48, 49

# The givers in their order: number, name, string file, his NPC (an old one, or model and place), jobs.
GIVERS = [
    (1, "Reelo Baruk", "reelo_baruk", (47513091001, 1, "reelo_baruk", "reelo_baruk", "mob/creature_names", (-4.6, 0.3, 117.0), 0), 3),
    (2, "Ree-Yees", "ree_yees", 47513078777, 3),
    (3, "Ephant Mon", "ephant_mon", 47513078769, 3),
    (4, "Porcellus", "porcellus", 47513078741, 3),
    (5, "Barada", "barada", (47513091003, 34, "barada", "barada", "mob/creature_names", (36.0, 0.2, 3.0), -1.57), 3),
    (6, "Bib Fortuna", "bib_fortuna", 47513078679, 4),
    (7, "G-5PO", "g5po", (47513091005, 22, "3po_protocol_droid_silver", "protocol_droid_3po_silver", "mob/creature_names", (-13.8, 2.0, 47.0), 1.57), 8),
]
KEEPER = (47513091007, 0, "theme_park_record_keeper_jabba", "", "", (-5864.7, 90.0, -6207.6), 0.87)

# Who is there besides those the server has already: key, template to go by, model, name (string file key or his own),
# level, health, action and mind each. Reported in the period (docs/JABBA.md); None: as the template's.
NPCS = {
    "raid_leader": (10022, None, "tusken_raid_leader", None, (5200, 5400)),
    "raider": (10020, None, "tusken_raider", None, (4400, 4500)),
    "assassin": (10029, None, None, None, (3400, 3500)),
    "thug_strong": (7046, None, None, None, (3000, 3150)),
    "guard_weak": (10028, None, None, None, (300, 330)),
    "courier": (7043, None, None, None, (3250, 3350)),
    "kaadu": (3618, None, None, None, (1900, 2000)),
    "kaadu_guard": (11024, None, None, 10, (580, 620)),
    "veterinarian": (7039, "dressed_commoner_tatooine_bith_male_01", None, None, (120, 124)),
    "meatbeast": (5005, "dewback_hue", None, 21, (5900, 6500)),
    "mercenary": (11025, None, None, None, (10000, 10400)),
    "hizram": (7612, "dressed_bountyhunter_trainer_01", "bounty_hunter", 18, (6400, 6500)),
    "slaver": (7039, None, None, None, (190, 200)),
    "interrogator": (7046, "dressed_criminal_assassin_human_male_01", None, None, (880, 900)),
    "bounty_hunter": (7612, "dressed_bountyhunter_trainer_02", "bounty_hunter", 14, (2900, 2950)),
    # People to be brought or spoken to: health enough for a stray shot.
    "visitor": (7046, "dressed_commoner_tatooine_devaronian_male_01", None, None, (3000, 3000)),
    "sirad_far": (7046, "sirad_far", None, None, (3000, 3000)),
    "scientist": (7046, "dressed_commoner_tatooine_sullustan_male_01", None, None, (3000, 3000)),
    "romo_vax": (7046, "dressed_commoner_tatooine_nikto_male_01", None, None, (3000, 3000)),
    "accountant": (7046, "dressed_commoner_tatooine_bith_male_02", None, None, (3000, 3000)),
    "smuggler": (7046, "dressed_criminal_smuggler_human_male_01", None, None, (3000, 3000)),
}
THIEF, THUG, JAWA = 7045, 7046, 7029

# Things: key: (family, item type), or a new type (family, template, name, name file, bazaar category).
WEAPON_N, CLOTHES_N = "craft_weapon_ingredients_n", "craft_clothing_ingredients_n"
COMPONENT, QUEST = "object/tangible/component/weapon/shared_%s.iff", "object/tangible/loot/quest/shared_%s.iff"
ITEMS = {
    "calibrator": (9, 3003), "ledger": (9, 3030), "datapad": (9, 3005), "datadisk": (9, 3019), "briefcase": (9, 3015), "key": (9, 3029),
    "egg": (9, "object/tangible/loot/misc/shared_petrified_avian_egg.iff", "petrified_egg", "item_n", 8205),
    # as things, not as a meal and a weapon
    "meat": (9, 60), "rantok": (9, 2668),
    "projectile_barrel": (13, COMPONENT % "projectile_pistol_barrel_quest", "projectile_pistol_barrel_quest", WEAPON_N, 262153),
    "rancor_tooth": (13, COMPONENT % "rancor_tooth_quest", "rancor_tooth_quest", WEAPON_N, 262152),
    "stock": (13, COMPONENT % "stock_advanced_quest", "stock_unit_advanced_quest", WEAPON_N, 262153),
    "blaster_barrel": (13, COMPONENT % "blaster_pistol_barrel_quest", "blaster_pistol_barrel_quest", WEAPON_N, 262153),
    "vibro_unit": (13, COMPONENT % "vibro_unit_quest", "blade_vibro_unit_quest", WEAPON_N, 262152),
    "mabari_helmet": (7, 917), "mabari_chest": (7, 964), "mabari_pants": (7, 1104),
    "portrait_small_1": (5, "object/tangible/painting/shared_painting_twilek_f_sm_s01.iff", "painting_twilek_f", "frn_n", 8203),
    "portrait_small_2": (5, "object/tangible/painting/shared_painting_twilek_f_sm_s02.iff", "painting_twilek_f", "frn_n", 8203),
    "portrait_large_1": (5, "object/tangible/painting/shared_painting_twilek_f_lg_s01.iff", "painting_twilek_f", "frn_n", 8203),
    "portrait_large_2": (5, "object/tangible/painting/shared_painting_twilek_f_lg_s02.iff", "painting_twilek_f", "frn_n", 8203),
    "advertisement": (5, "object/tangible/painting/shared_painting_rodian_f_ad_01.iff", "painting_rodian_f_ad_01", "frn_n", 8203),
    "apron": (9, QUEST % "schematic_apron_s01_quest", "schematic_apron_s01_quest", CLOTHES_N, 8205),
    "leotard": (9, QUEST % "schematic_dress_s08_quest", "schematic_dress_s08_quest", CLOTHES_N, 8205),
    "belt": (9, QUEST % "schematic_belt_s05_quest", "schematic_belt_s05_quest", CLOTHES_N, 8205),
    "fwg5": (9, QUEST % "schematic_pistol_fwg5_quest", "schematic_pistol_fwg5_quest", WEAPON_N, 8205),
    "battleaxe": (10, 2558),
}

# The jobs: kind, target, his own name, helper, how many, all have to die, he speaks first, what he says to strangers, brings,
# carries, waypoint, seconds.
JOBS = [
    ("kill", "raid_leader", "", "raider", 1, 0, 0, "", "", "", "Tusken raid leader", 0),
    ("kill", THIEF, "", THIEF, 4, 1, 1, "", "", "", "Valarian's thieves", 0),
    ("escort", "visitor", "Jabba's visitor", THIEF, 4, 0, 1, "dontknowyou", "", "", "Jabba's visitor", 0),
    ("kill", THUG, "", THIEF, 3, 1, 1, "", "", "", "Sirad's rivals", 0),
    ("take", JAWA, "", JAWA, 3, 0, 1, "", "calibrator", "", "Crashed starship", 0),
    ("deliver", "sirad_far", "Sirad Far", 0, 0, 0, 1, "dontknowyou", "", "calibrator", "Sirad Far", 0),
    ("kill", "thug_strong", "", THIEF, 1, 1, 1, "", "", "", "Valarian's thugs", 0),
    ("take", "courier", "a courier", THIEF, 2, 0, 1, "", "ledger", "", "Valarian's courier", 0),
    ("deliver", "sirad_far", "Sirad Far", "assassin", 1, 0, 1, "dontknowyou", "", "ledger", "Sirad Far", 0),
    ("take", "kaadu", "", "kaadu_guard", 2, 0, 0, "", "egg", "", "The Prefect's kaadu", 0),
    ("take", "veterinarian", "a veterinarian", "guard_weak", 2, 0, 1, "", "datapad", "", "The veterinarian", 0),
    ("take", "meatbeast", "Meat Beast", 0, 0, 0, 0, "", "meat", "", "The Meat Beast", 0),
    ("take", "mercenary", "", "thug_strong", 1, 0, 1, "", "datadisk", "", "Valarian's thug", 0),
    ("deliver", "scientist", "Tiem Rutnar", 0, 0, 0, 1, "gotowork", "", "datadisk", "Tiem Rutnar", 0),
    ("destroy", 0, "", "guard_weak", 4, 0, 1, "", "", "", "Valarian's warehouse", 30),
    ("escort", "romo_vax", "Romo Vax", 0, 0, 0, 1, "ohterescort", "", "", "Romo Vax", 0),
    ("kill", "hizram", "Hizram Riean", "guard_weak", 2, 0, 1, "", "", "", "Romo Vax' bounty hunter", 0),
    ("deliver", "smuggler", "Naeton Baykurr", 0, 0, 0, 1, "ohterescort", "briefcase", "", "Naeton Baykurr", 0),
    ("kill", "slaver", "", 7039, 3, 1, 1, "", "", "", "The slavers", 0),
    ("escort", "accountant", "Scrib Leras", THUG, 2, 0, 1, "gotowork", "", "", "Scrib Leras", 0),
    ("kill", "interrogator", "an interrogator", THUG, 3, 0, 1, "", "", "", "The interrogator", 0),
    ("take", "courier", "a courier", THUG, 2, 0, 1, "", "ledger", "", "The traitor's courier", 0),
    ("kill", "thug_strong", "", THUG, 2, 1, 1, "", "", "", "Valarian's strike team", 0),
    ("deliver", "smuggler", "Belshu Dadar", 0, 0, 0, 1, "gotowork", "", "briefcase", "Belshu Dadar", 0),
    ("kill", "bounty_hunter", "", THUG, 2, 1, 1, "", "", "", "Dadar's bounty hunters", 0),
    ("deliver", "smuggler", "Sliv Jurek", 0, 0, 0, 1, "gotowork", "key", "briefcase", "Sliv Jurek", 0),
    ("steal", 0, "", THUG, 4, 0, 1, "", "rantok", "", "Valarian's warehouse", 0),
]
CREDITS = [50, 150, 0, 250, 350, 0, 450, 550, 0, 650, 750, 0, 850, 950, 0, 1050, 1150, 1250, 0, 1350, 1450, 1550, 1650, 1750, 1850, 1950, 2000]
# At each giver's last job: standing with Jabba, and one of these things.
LAST = {
    3: (25, [("projectile_barrel", 6), ("rancor_tooth", 4), ("stock", 5), ("blaster_barrel", 5), ("vibro_unit", 5)]),
    6: (50, [("mabari_helmet", 1), ("mabari_chest", 1), ("mabari_pants", 1)]),
    9: (75, [("portrait_small_1", 1), ("portrait_small_2", 1), ("portrait_large_1", 1), ("portrait_large_2", 1), ("advertisement", 1)]),
    12: (100, [("apron", 1)]),
    15: (125, [("battleaxe", 1)]),
    19: (150, [("leotard", 1), ("belt", 1)]),
    27: (200, [("fwg5", 1)]),
}
BADGE = "bdg_thm_park_jabba_badge"

# Closed rooms of the palace, by their number in the client's layout, with each door that leads in from an open one.
ROOMS = [
    (2, 2, "ree_yees", (0, 0.2, 109.2)),
    (19, 4, "porcellus", (24.5, 0.2, 0)), (19, 4, "porcellus", (8, 0.2, -3)),
    (22, 5, "barada", (-2, 2, 54)), (22, 5, "barada", (-6, 3, 21)),
    (21, 0, "jabba", (-50.5, 3, 40)), (37, 0, "jabba", (26, -11, 45)),
]

HEAD = """-- The jobs in Jabba's palace (docs/JABBA.md), written by tools/reference/jabba_sql.py: edit that, not
-- this. What the givers say and the course of the jobs are the client's (keys only). Pay, standing,
-- things and how strong the enemies are: Reconstructed, from guides and player reports of 2004 and
-- April 2005. Places are chosen anew for each job.
--
-- Needs migrations 230, 240 and 241. Safe to run twice; without it the palace is as it was.
USE swganh;
"""

BASE_STATS = ("creature_health", "creature_action", "creature_mind", "creature_constitution", "creature_focus", "creature_quickness",
              "creature_stamina", "creature_strength", "creature_willpower")


def q(text):
    return "'" + str(text).replace("'", "''") + "'"


def insert(table, columns, rows, how="INSERT IGNORE INTO"):
    print(f"{how} {table} ({columns}) VALUES")
    print(",\n".join("  (" + ", ".join(str(v) for v in row) + ")" for row in rows) + ";\n")


def npcs():
    print("-- who is there; the rest of what they are is that of the kind they go by")
    ids = {}
    for i, (key, (base, model, name, level, ham)) in enumerate(NPCS.items()):
        ids[key] = npc = FIRST_NPC + i
        print(f"INSERT IGNORE INTO non_persistent_npcs (id, family, species_id, loot_group_id, type, stf_variable_id, stf_file_id, level, faction, posture, moodID, state, scale)\n"
              f"  SELECT {npc}, family, species_id, loot_group_id, {q(f'object/mobile/shared_{model}.iff') if model else 'type'}, {q(name) if name else 'stf_variable_id'}, stf_file_id, "
              f"{level or 'level'}, faction, posture, moodID, state, scale FROM non_persistent_npcs WHERE id = {base};")
        print(f"INSERT INTO non_persistent_npc_attributes (npc_id, attribute_id, value, `order`)\n"
              f"  SELECT {npc}, a.attribute_id, CASE t.name WHEN 'creature_ham_min' THEN {ham[0]} WHEN 'creature_ham_max' THEN {ham[1]}"
              f" WHEN 'creature_is_aggressive' THEN 0 WHEN 'creature_is_roaming' THEN 0 WHEN 'stalking' THEN 0"
              f" ELSE IF(t.name IN ({', '.join(map(q, BASE_STATS))}), {(ham[0] + ham[1]) // 2}, a.value) END, a.`order`\n"
              f"    FROM non_persistent_npc_attributes a INNER JOIN attributes t ON (t.id = a.attribute_id)\n"
              f"   WHERE a.npc_id = {base} AND NOT EXISTS (SELECT 1 FROM non_persistent_npc_attributes b WHERE b.npc_id = {npc});")
    print()
    return lambda who: who if isinstance(who, int) else ids[who]


def items():
    types, defaults, new = {"": (0, 0)}, [], []
    for key, item in ITEMS.items():
        family, kind = item[0], item[1]
        if isinstance(kind, str):
            number = FIRST_ITEM + len(new)
            new.append((number, q(kind), q(item[2]), q(item[3]), q(item[2]), q(item[3][:-1] + "d"), item[4], "'0'", 0, "'No'", 0, 0))
            kind = number
        if isinstance(item[1], str) or key in ("meat", "rantok"):
            defaults.append((family, kind))
        types[key] = (family, kind)
    print("-- things")
    insert("item_types", "id, object_string, stf_name, stf_file, stf_detail_name, stf_detail_file, bazaar_category, equipSlots, equipRestrictions, complete, b_isSitable, container", new)
    print("INSERT IGNORE INTO item_family_attribute_defaults (family_id, item_type_id, attribute_id, attribute_value, attribute_value_max, attribute_order, attribute_type)")
    print("  SELECT f.family, f.type, a.id, '1', '', 3, 0 FROM (" + " UNION ALL ".join(
        f"SELECT {f} AS family, {t} AS type" for f, t in defaults) + ") f INNER JOIN attributes a ON (a.name = 'volume');\n")
    print("UPDATE item_types SET stf_name = 'sword_blade_rantok', stf_file = 'weapon_name', stf_detail_name = 'sword_blade_rantok', stf_detail_file = 'weapon_detail' WHERE id = 2668;\n")
    print("-- the battleaxe is as good as one can be made; the Mabari armor adds to two skills (player reports of 2004)")
    print("UPDATE item_family_attribute_defaults q INNER JOIN item_family_attribute_defaults n ON (n.family_id = q.family_id AND n.item_type_id = 2272 AND n.attribute_id = q.attribute_id)\n"
          "  INNER JOIN attributes a ON (a.id = q.attribute_id) SET q.attribute_value = IF(n.attribute_value_max = '' OR a.name LIKE '%cost%' OR a.name LIKE '%speed', n.attribute_value, n.attribute_value_max)\n"
          " WHERE q.family_id = 10 AND q.item_type_id = 2558 AND q.attribute_value = '' AND (a.name LIKE '%wpn\\_%');")
    print("INSERT IGNORE INTO item_family_attribute_defaults (family_id, item_type_id, attribute_id, attribute_value, attribute_value_max, attribute_order, attribute_type)\n"
          "  SELECT 7, t.type, a.id, IF(a.name LIKE '%stun%', '5', '3'), '', 40, 0 FROM (SELECT 917 AS type UNION ALL SELECT 964 UNION ALL SELECT 1104) t\n"
          "    INNER JOIN attributes a ON (a.name IN ('cat_skill_mod_bonus.@stat_n:ranged_defense', 'cat_skill_mod_bonus.@stat_n:stun_defense'));\n")
    return types


def talk():
    print("-- what the givers say: seven pages for each job, and what they say besides")
    options, batches, pages, batch = [], [], [], [FIRST_BATCH]

    def answers(file, *given):
        for key, event, page in given:
            options.append((FIRST_OPTION + len(options), "NULL", q(file), q(key), event, page))
            batches.append((batch[0], options[-1][0]))
        batch[0] += 1
        return batch[0] - 1

    def page(conversation, number, file, key, answer=0):
        pages.append((conversation, number, "''", q(file), q(key), answer, 0))

    # The server finds a page by its place: no number may be missing.
    for number, name, file, _, jobs in GIVERS:
        c, f, last = FIRST_CONVERSATION + number, STF + file, jobs * 7
        sorry = ("player_sorry", 0, last + 4), ("player_reset", GIVE_UP, last + 5)
        for n in range(1, jobs + 1):
            p = (n - 1) * 7
            yes, no = (f"player_1_{n}", TAKE, p + 2), (f"player_2_{n}", 0, p + 3)
            page(c, p + 1, f, f"npc_1_{n}", answers(f, yes, no, (f"player_3_{n}", 0, p + 4)))
            page(c, p + 2, f, f"npc_2_{n}")
            page(c, p + 3, f, f"npc_3_{n}")
            page(c, p + 4, f, f"npc_4_{n}", answers(f, yes, no))
            page(c, p + 5, f, f"npc_work_{n}", answers(f, *sorry))
            page(c, p + 6, f, f"npc_failure_{n}")
            page(c, p + 7, f, f"npc_reward_{n}")
        page(c, last + 1, f, "notyet")
        page(c, last + 2, f, "next")
        page(c, last + 3, "theme_park/messages", "no_faction")
        page(c, last + 4, f, "npc_backtowork")
        page(c, last + 5, f, "npc_reset")
        page(c, last + 6, f, "notit" if file not in ("reelo_baruk", "bib_fortuna") else "npc_backtowork", answers(f, *sorry))
    c, f = FIRST_CONVERSATION, "conversation/theme_park_record_keeper_jabba"
    page(c, 1, f, "s_3ae9c534")
    page(c, 2, f, "s_5cc1a230", answers(f, ("s_ff20b1f1", 0, 3), ("s_6e88ecc1", 0, 5)))
    page(c, 3, f, "s_b193a14c", answers(f, ("s_4fd35e09", RESET, 4), ("s_93e226b7", 0, 5)))
    page(c, 4, f, "s_630c8b2")
    page(c, 5, f, "s_6d63d30d")
    insert("conversations", "id, description", [(FIRST_CONVERSATION, "'Jabba''s record keeper'")] + [(FIRST_CONVERSATION + g[0], q("Jabba's palace: " + g[1])) for g in GIVERS])
    insert("conversation_options", "id, customText, stf_file, stf_variable, event, pageLink", options)
    insert("conversation_option_batches", "id, option_id", batches)
    insert("conversation_pages", "conversation_id, page, customText, stfFile, stfVariable, option_batch, animation", pages)


def stand():
    print("-- the givers: those who stood there already, and the others")
    import math
    new, talks = [], []
    for conversation, npc in [(FIRST_CONVERSATION, KEEPER)] + [(FIRST_CONVERSATION + g[0], g[3]) for g in GIVERS]:
        if isinstance(npc, int):
            talks.append((npc, conversation))
            continue
        i, room, model, name, file, (x, y, z), facing = npc
        new.append((i, PALACE + room if room else 0, SCRIPTED, q(f"object/mobile/shared_{model}.iff"), q({7: "G-5PO", 0: "8-LOM"}[conversation - FIRST_CONVERSATION]) if not name or conversation == FIRST_CONVERSATION + 7 else "NULL", "NULL", 0, 0, 0, 1, 1,
                    0, round(math.sin(facing / 2), 4), 0, round(math.cos(facing / 2), 4), x, y, z, 8, q(name), q(file), 1))
        talks.append((i, conversation))
    insert("persistent_npcs", "id, parentId, family, type, firstName, lastName, posture, moodId, state, cl, faction, oX, oY, oZ, oW, x, y, z, planet_id, stf_variable_id, stf_file_id, scale", new)
    print(f"UPDATE persistent_npcs SET family = {SCRIPTED} WHERE id IN ({', '.join(str(t[0]) for t in talks)});")
    print("INSERT INTO persistent_npc_attributes (npc_id, attribute_id, value, `order`)\n  SELECT n.npc, a.id, n.conversation, 0 FROM ("
          + " UNION ALL ".join(f"SELECT {n} AS npc, '{c}' AS conversation" for n, c in talks) + ") n\n"
          "    INNER JOIN attributes a ON (a.name = 'base_conversation')\n"
          "   WHERE NOT EXISTS (SELECT 1 FROM persistent_npc_attributes p WHERE p.npc_id = n.npc AND p.attribute_id = a.id);\n")


def main():
    print(HEAD)
    who = npcs()
    thing = items()
    talk()
    stand()

    print("-- the jobs. The guides of April 2005 let anybody begin whose standing isn't below -1000; players of 2004 needed\n-- more than about 0: a server sets it here.")
    insert("quest_series", "series, planet_id, faction, standing, building_id, x, y, z, home_name, keeper_conversation, done_message",
           [("'jabba'", 8, "'jabba'", -1000, PALACE, -5868, 90, -6202, q("Jabba's palace"), FIRST_CONVERSATION, "'jabba_completion_message'")])
    insert("quest_givers", "giver_id, series, place, conversation_id, text_file", [(n, "'jabba'", n, FIRST_CONVERSATION + n, q(STF + f)) for n, _, f, _, _ in GIVERS])
    insert("quest_definitions", "quest_id, name", [(FIRST_QUEST + i, q(f"jabbas_palace_{i + 1}")) for i in range(len(JOBS))])
    order = [(g[0], n) for g in GIVERS for n in range(1, g[4] + 1)]
    insert("quest_jobs", "quest_id, giver_id, number, kind, target, target_name, helper, helpers, all_die, speaks, stranger, brings_family, brings_type, carries_family, carries_type, waypoint, seconds",
           [(FIRST_QUEST + i, *order[i], q(j[0]), who(j[1]), q(j[2]), who(j[3]), j[4], j[5], j[6], q(j[7]), *thing[j[8]], *thing[j[9]], q(j[10]), j[11]) for i, j in enumerate(JOBS)])
    rewards = []
    for i, credits in enumerate(CREDITS, 1):
        quest = FIRST_QUEST + i - 1
        if credits:
            rewards.append((quest, 2, 0, "'credits'", "''", 0, 0, credits, 0))
        if i in LAST:
            standing, things = LAST[i]
            rewards.append((quest, 2, 1, "'faction'", "'jabba'", 0, 0, standing, 0))
            rewards += [(quest, 2, 10 + k, "'item'", "''", *thing[t], n, 1 if len(things) > 1 else 0) for k, (t, n) in enumerate(things)]
    rewards.append((FIRST_QUEST + len(JOBS) - 1, 2, 2, "'badge'", q(BADGE), 0, 0, 1, 0))
    insert("quest_rewards", "quest_id, step, place, kind, what, item_family, item_type, amount, one_of", rewards)
    insert("quest_series_rooms", "series, cell_id, giver_id, warning, door_x, door_y, door_z", [("'jabba'", PALACE + r, g, q(f"@{STF}warning:{w}"), *d) for r, g, w, d in ROOMS])


if __name__ == "__main__":
    assert len(JOBS) == len(CREDITS) == sum(g[4] for g in GIVERS) == 27
    main()
