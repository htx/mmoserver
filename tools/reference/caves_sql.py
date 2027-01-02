#!/usr/bin/env python3
"""Writes migration 401, the people and animals of the caves, bunkers and temples that stood empty (docs/SPAWNS.md, "The caves and bunkers of the planets"):

    python3 tools/reference/caves_sql.py > mmoserverdb/migrations/401_caves.sql

Who lives where: the swganh wiki's "Static Dungeon Spawns" and the game wiki's pages of the places; who stands in which room, the weaker ones by the door and the strongest in the last
room, is reconstructed (cave_places.csv). Kinds that weren't there have the level of the players' guide of May 2005 (of the 2004 one where that has it) and the figures of the others of that level.
"""
import bisect

from rooms_sql import lairs, like, spots
from village_sql import CARBINE, PISTOL, RIFLE, SWORD

FIRST_LIKE, FIRST_LAIR, FIRST_LAIR_ATTRIBUTE = 25701, 31201, 220001
# Who notices from where: in a cave only who comes near, not somebody behind the rock.
SIGHT = 16
# Seconds until somebody is back after his corpse has gone (three to five minutes), and until the first is there.
AGAIN = 120

HEAD = """-- The caves, bunkers and temples of the planets that stood empty have their people and animals (docs/SPAWNS.md, "The caves and bunkers of the
-- planets"), written by tools/reference/caves_sql.py: edit that, not this. No scripts: lairs that nobody sees, one for each group.
--
-- Needs migration 360. Safe to run twice; without it the places are empty.
USE swganh;
"""

# What those of a level have: least and most health, damage, chance to hit, experience. Up to 11 the 2004 guide's, above what the server's others of the level have (wild_creatures.csv).
FIGURES = {1: (45, 55, 30, 40, 20, 40), 2: (68, 83, 35, 40, 21, 40), 5: (140, 170, 45, 50, 25, 85), 7: (270, 330, 55, 65, 26, 187), 8: (410, 500, 70, 75, 27, 235), 9: (680, 830, 80, 90, 27, 292),
           10: (810, 990, 90, 110, 28, 356), 11: (990, 1200, 120, 130, 29, 430), 12: (1200, 1400, 130, 140, 30, 747), 13: (1500, 1900, 140, 150, 30, 965), 14: (2000, 2400, 150, 160, 30, 1061),
           15: (2400, 3000, 160, 170, 31, 1215), 16: (2900, 3500, 170, 180, 31, 1325), 17: (3500, 4300, 170, 180, 32, 1502), 18: (4100, 5000, 170, 180, 32, 1612), 20: (5000, 6100, 190, 200, 33, 1997),
           22: (5900, 7200, 200, 210, 35, 2370), 24: (6300, 7700, 220, 230, 35, 2779), 26: (7200, 8800, 240, 250, 36, 3223), 30: (8400, 10200, 290, 300, 39, 4169), 33: (8800, 10700, 310, 320, 40, 4924),
           40: (9300, 11300, 340, 400, 42, 6748), 42: (9100, 11100, 355, 420, 43, 7440), 45: (9700, 11900, 370, 450, 45, 8341), 50: (10000, 12000, 395, 500, 46, 9955), 66: (12000, 14500, 470, 650, 52, 15917)}


def figures(level, more=1.0):
    """Creature values for a level; `more`: so many times the health, for a leader."""
    least, most, hit, hits, chance, xp = FIGURES[sorted(FIGURES)[bisect.bisect_right(sorted(FIGURES), level) - 1]]
    least, most = int(least * more), int(most * more)
    middle = (least + most) // 2
    return {"creature_ham_min": least, "creature_ham_max": most, "creature_health": middle, "creature_action": middle, "creature_mind": middle, "creature_damage_min": hit, "creature_damage_max": hits,
            "creature_tohit": chance, "creature_xp": int(xp * more)}


def animal(old, old_level, model, name, level, group, aggressive, killer=0, stalking=0, more=1.0, **values):
    return (old, old_level, f"object/mobile/shared_{model}.iff", name, level, {**figures(level, more), "creature_social_group": group, "creature_is_aggressive": aggressive, "killer": killer,
                                                                               "stalking": stalking, "creature_group_assist": 1, "Pack": 1, "tamable": 0, **values})


def sister(old, old_level, model, name, **values):
    """The Spider Clan: as strong as the Nightsisters of the same rank."""
    return (old, old_level, f"object/mobile/shared_dressed_dathomir_spider_nightsister_{model}.iff", f"spider_nightsister_{name}", old_level,
            {"creature_social_group": "Spider Nightsister", "creature_is_aggressive": 1, "killer": 1, **values})


def person(old, old_level, model, name, level, group, aggressive, weapon=CARBINE, more=1.0, killer=0):
    return (old, old_level, f"object/mobile/shared_{model}.iff", name, level,
            {**figures(level, more), "creature_social_group": group, "creature_is_aggressive": aggressive, "creature_weapon": weapon, "creature_damage_max_range": {RIFLE: 64, SWORD: 5}.get(weapon, 50),
             "creature_humanoid": 1, "creature_group_assist": 1, "Pack": 1, "killer": killer})


SPIDER, DECAY, TORTON, MUTANT = "Spider Nightsister", "Decay Mite", "torton", "Mutant Bark Mite"
LIKE = {
    "CavernSpider": animal("gaping_spider_hunter", 44, "gaping_spider", "cave_gaping_spider", 26, SPIDER, 1, 1, 1),
    "CavernHunter": animal("gaping_spider_hunter", 44, "gaping_spider", "cave_gaping_spider_hunter", 45, SPIDER, 1, 1, 1),
    "CavernRecluse": animal("gaping_spider_recluse", 44, "gaping_spider_recluse", "cave_gaping_spider_recluse", 45, SPIDER, 1, 1, 1),
    "CavernQueen": animal("gaping_spider_queen", 47, "gaping_spider_queen", "cave_gaping_spider_queen", 42, SPIDER, 1, 1, 1),
    "CavernRecluseQueen": animal("gaping_spider_recluse", 44, "gaping_spider_recluse", "cave_gaping_spider_recluse_queen", 66, SPIDER, 1, 1, 1, more=2.0),
    "SpiderAcolyte": sister("nightsister_initiate", 50, "initiate", "initiate"),
    "SpiderSentry": sister("nightsister_sentry", 20, "guardian", "sentry"),
    "SpiderCrawler": sister("nightsister_ranger", 75, "crawler", "crawler"),
    "SpiderDancer": sister("nightsister_rancor_tamer", 75, "web_dancer", "web_dancer"),
    "SpiderStalker": sister("nightsister_stalker", 85, "stalker", "stalker"),
    "SpiderSentinel": sister("nightsister_stalker", 85, "sentinel", "sentinel", stalking=0),
    "SpiderAuspex": sister("nightsister_spell_weaver", 100, "spellweaver", "spell_weaver"),
    "SpiderProtector": sister("nightsister_protector", 120, "protector", "protector"),
    # twice a protector's points: our own choice
    "SpiderElder": sister("nightsister_protector", 120, "elder", "elder", creature_ham_min=37000, creature_ham_max=45000, creature_health=41000, creature_action=41000, creature_mind=41000),
    "DecayHarvester": animal("giant_decay_mite_hatchling", 7, "decay_mite", "giant_decay_mite_harvester", 9, DECAY, 0),
    "DecayProtector": animal("giant_decay_mite_hatchling", 7, "decay_mite", "giant_decay_mite_protector", 11, DECAY, 0),
    "DecaySoldier": animal("giant_decay_mite_hatchling", 7, "decay_mite", "giant_decay_mite_soldier", 14, DECAY, 1),
    "DecaySentry": animal("giant_decay_mite_hatchling", 7, "decay_mite", "giant_decay_mite_sentry", 16, DECAY, 1),
    "DecayGuardian": animal("giant_decay_mite_hatchling", 7, "decay_mite", "giant_decay_mite_royal_guardian", 20, DECAY, 1),
    "DecayQueen": animal("giant_decay_mite_hatchling", 7, "decay_mite", "giant_decay_mite_queen", 22, DECAY, 1, more=1.5),
    "GiantFynock": animal("fynock", 12, "fynock", "giant_fynock", 42, "fynock", 1, 1),
    "PygmyJuvenile": animal("torton", 24, "shallow_torton", "torton_pygmy_juvenile", 9, TORTON, 0),
    "PygmyAdolescent": animal("torton", 24, "shallow_torton", "torton_pygmy_adolescent", 14, TORTON, 1),
    "PygmyAdult": animal("torton", 24, "shallow_torton", "torton_pygmy_adult", 17, TORTON, 1),
    "PygmyProtector": animal("torton", 24, "shallow_torton", "torton_pygmy_protector", 20, TORTON, 1, 1),
    "PygmyMature": animal("torton", 24, "shallow_torton", "torton_pygmy_mature", 23, TORTON, 1, 1),
    "PygmyMatriarch": animal("torton", 24, "shallow_torton", "torton_pygmy_matriarch", 26, TORTON, 1, 1),
    "BorgleHarvester": animal("great_borgle", 14, "borgle", "borgle_harvester", 10, "Borgle", 0),
    "BorgleProtector": animal("great_borgle", 14, "borgle", "borgle_protector", 12, "Borgle", 1),
    "BorgleMatriarch": animal("great_borgle", 14, "great_borgle", "borgle_matriarch", 13, "Borgle", 1, 1, more=2.0),
    "MutantWorker": animal("mutant_bark_mite_hatchling", 10, "bark_mite", "mutant_bark_mite_worker", 9, MUTANT, 1, 1),
    "MutantGiant": animal("mutant_bark_mite_hatchling", 10, "bark_mite", "mutant_bark_mite_giant", 17, MUTANT, 1, 1),
    "MutantSoldier": animal("mutant_bark_mite_hatchling", 10, "bark_mite", "mutant_bark_mite_soldier", 22, MUTANT, 1, 1),
    "MutantQueen": animal("mutant_bark_mite_hatchling", 10, "gnarled_bark_mite_queen", "mutant_bark_mite_queen", 32, MUTANT, 1, 1),
    "KahmurraEnhanced": animal("mutated_kahmurra", 26, "mutated_kahmurra", "genetically_enhanced_kahmurra", 30, "kahmurra", 1, 1),
    "KahmurraFrenzied": animal("mutated_kahmurra", 26, "mutated_kahmurra", "frenzied_kahmurra", 33, "kahmurra", 1, 1),
    "KahmurraRabid": animal("mutated_kahmurra", 26, "mutated_kahmurra", "rabid_mutant_kahmurra", 40, "kahmurra", 1, 1),
    "BioEngineer": person("scientist", 4, "dressed_bioengineer_trainer_01", "kahmurra_bio_engineer", 5, "kahmurra", 0, PISTOL),
    "WoolamanderStunted": animal("narglatch", 22, "woolamander", "stunted_woolamander", 18, "woolamander", 1),
    "Woolamander": animal("narglatch", 22, "woolamander", "woolamander", 24, "woolamander", 1),
    "WoolamanderHarvester": animal("narglatch", 22, "woolamander", "woolamander_harvester", 33, "woolamander", 1),
    "WoolamanderReaper": animal("narglatch", 22, "woolamander", "woolamander_reaper", 45, "woolamander", 1, 1),
    "WoolamanderHarrower": animal("narglatch", 22, "woolamander", "woolamander_harrower", 50, "woolamander", 1, 1),
    "LordNyax": person("lord_nyax_visionary", 29, "dressed_lord_nyax", "lord_nyax", 32, "followers of Lord Nyax", 1, RIFLE, more=3.0, killer=1),
    "Gamorrean": person("jabba_enforcer", 10, "gamorrean", "gamorrean_guard", 10, "Jabba", 0, SWORD),
    "PirateArmsman": person("naboo_pirate", 10, "dressed_criminal_pirate_human_male_01", "naboo_pirate_armsman", 11, "Naboo Pirates", 1, RIFLE, killer=1),
    "PirateLieutenant": person("naboo_pirate", 10, "dressed_criminal_pirate_human_female_01", "naboo_pirate_lieutenant", 14, "Naboo Pirates", 1, killer=1),
    "DreadPirate": person("naboo_pirate", 10, "dressed_criminal_pirate_human_male_01", "naboo_dread_pirate", 20, "Naboo Pirates", 1, more=1.5, killer=1),
    "NarglatchHunter": animal("narglatch", 22, "narglatch", "narglatch_hunter", 24, "langlatch", 1, 1, 1),
    "NarglatchGuardian": animal("narglatch", 22, "narglatch", "narglatch_guardian", 26, "langlatch", 1, 1, 1),
    "NarglatchMatriarch": animal("narglatch_female", 23, "narglatch_female", "narglatch_matriarch", 26, "langlatch", 1, 1, 1, more=1.5),
    "SunMinion": person("black_sun_smuggler", 18, "dressed_black_sun_guard", "black_sun_minion", 20, "Mummer Gang", 1, killer=1),
    "Noncom": person("imperial_trooper", 12, "dressed_imperial_officer_m_3", "imperial_noncom", 13, "Imperial", 0),
    "Corporal": person("imperial_trooper", 12, "dressed_imperial_soldier_m", "imperial_corporal", 13, "Imperial", 0),
}

# Those that are there already, by their numbers.
STANDING = {
    "rogue": 10209, "deserter": 7105, "renegade": 10210, "traitor": 10211,
    "follower": 7102, "ruffian": 7103, "savage": 7104, "brute": 7101, "hellion": 10204,
    "footsoldier": 10214, "sentry": 7109, "patriot": 7108, "legionnaire": 10216, "conqueror": 10218, "chieftain": 10219,
    "servant": 7139, "minion": 10239, "disciple": 10240, "fanatic": 10241, "zealot": 10242, "fiend": 10243, "visionary": 10244,
    "wielder": 10405, "savage_dark": 10406, "crystal_hunter": 21503,
    "janta_tribesman": 10412, "janta_herbalist": 10413, "janta_harvester": 10414, "janta_hunter": 10415, "janta_primalist": 10416, "janta_loreweaver": 10417, "janta_scout": 10418, "janta_rockshaper": 10419,
    "janta_shaman": 10420, "janta_soothsayer": 10421, "janta_warrior": 10422, "janta_leader": 10423,
    "kunga_tribesman": 10424, "kunga_herbalist": 10425, "kunga_harvester": 10426, "kunga_soothsayer": 10427, "kunga_primalist": 10428, "kunga_hunter": 10429, "kunga_loreweaver": 10430, "kunga_scout": 10431,
    "kunga_shaman": 10432, "kunga_rockshaper": 10433, "kunga_warrior": 10434,
    "rancor_young": 5328, "rancor_gnarled": 5312, "rancor_bull": 5304, "rancor_enraged": 5306, "rancor_enraged_bull": 5305,
    "sister_sentry": 10601, "sister_initiate": 10602, "sister_outcast": 10604, "sister_ranger": 10606, "sister_stalker": 10607, "sister_protector": 19556, "slave": 19560,
    "cavern_broodling": 3301,
    "jinda_cub": 7410, "jinda_workling": 7411, "jinda_outcast": 10806, "jinda_elder": 10803, "jinda_loremaster": 10805, "jinda_shaman": 10807, "jinda_ritualist": 10802, "jinda_tribesman": 10812,
    "jinda_veteran": 10813, "jinda_warrior": 10817, "jinda_matriarch": 10816, "jinda_worker": 10821, "jinda_archaic": 10823, "jinda_chief": 10822,
    "korga_cub": 7413, "korga_adept": 7412, "korga_youth": 10871, "korga_scavenger": 10875, "korga_elder": 10874, "korga_ancient": 10877, "korga_grungy": 10876, "korga_enraged": 10882, "korga_frenzied": 10883,
    "korga_laborer": 10886, "korga_scout": 10887, "korga_battlelord": 10884, "korga_shaman": 10885, "korga_spooky": 10889, "korga_chief": 10890,
    "feral": 10936, "marauder": 10937, "frenzied": 10938, "wandering": 10939, "blood_plains": 10940, "blood_grass": 10941,
    "droideka": 25213, "destroyer": 25214, "ig_droid": 19538,
    "pirate": 7617, "cutthroat": 7618,
    "narglatch_cub": 3625, "narglatch": 5621, "narglatch_female": 5622,
    "veermok_sentry": 3639, "veermok_hunter": 5630, "veermok_cannibal": 5629, "veermok_alpha": 5601, "veermok_giant": 5612,
    "trooper": 19542, "sergeant": 19539, "warrant": 19543, "storm": 14001, "storm_leader": 14002, "imp_lieutenant": 14013, "imp_captain": 20628, "imp_colonel": 22425, "dark_trooper": 19525, "scientist": "25215 25216",
    "kobola_miner": 7714, "kobola_thief": 7716, "kobola_smuggler": 7715, "kobola_guard": 11422, "kobola_assassin": 11423, "kobola_pitboss": 11424, "kobola_underboss": 11425,
    "cobral_thug": 11406, "cobral_thief": 11407, "cobral_runner": 11408, "cobral_bandit": 11409, "cobral_hitman": 11410, "cobral_assassin": 11411, "cobral_boss": 11412, "cobral_overlord": 11413,
    "garyn_thief": 11414, "garyn_mugger": 11415, "garyn_pirate": 11416, "garyn_raider": 11417, "garyn_prowler": 7706, "garyn_marauder": 11418, "garyn_dragoon": 11419, "garyn_lieutenant": 11420, "garyn_vigo": 11421,
    "bark_mite": 3701, "bark_hatchling": 3702, "bark_grizzled": 5713, "bark_queen": 5711, "mutant_hatchling": 3713,
    "borgle_young": 3722, "borgle_gruntling": 3723, "borgle_frightened": 3709, "borgle_great": 5712, "borgle_blood": 19506,
    "sun_initiate": 19504, "sun_smuggler": 19505,
    "aakuan_follower": 7801, "aakuan_keeper": 11601, "aakuan_steward": 11602, "aakuan_sentinel": 11603, "aakuan_defender": 11604, "aakuan_guardian": 11605, "aakuan_warder": 11606, "aakuan_champion": 11607,
    "aqualish_scout": 7817, "aqualish_lookout": 7816, "aqualish_soldier": 7818, "aqualish_outrider": 11620, "aqualish_warrior": 11621, "aqualish_commando": 11622, "aqualish_bomber": 11623, "aqualish_marksman": 11624,
    "aqualish_infiltrator": 11625, "aqualish_captain": 11626, "aqualish_marshal": 11627, "aqualish_warchief": 11628,
    "chunker_nitwit": 7811, "chunker_pest": 7812, "chunker_punk": 7813, "chunker_mooch": 7810, "chunker_goon": 7809, "chunker_swindler": 7808, "chunker_braggart": 7804, "chunker_creep": 7807, "chunker_bully": 7806,
    "chunker_bruiser": 7805,
    "binayre_hooligan": 7802, "binayre_scalawag": 7803, "binayre_ruffian": 11608, "binayre_pirate": 11609, "binayre_smuggler": 11610, "binayre_swindler": 11611, "binayre_chief": 11612,
    "kahmurra_mutated": 5823,
    "fynock_guardian": 5810, "fynock_queen": 5812,
    "decay_hatchling": 3809,
    "reb_trooper": 19577, "reb_sergeant": 20907, "reb_medic": 19572, "reb_scout": 19573, "reb_commando": 22404, "reb_spec": 19574, "reb_major": 19592, "reb_colonel": 22423,
    "hutt_thug": 7025, "hutt_scout": 7023, "hutt_thief": 7026, "hutt_henchman": 7024, "hutt_enforcer": 19545, "hutt_assassin": 20044,
    "klik_worker": 5910, "klik_warrior": 5909, "klik_scout": 5908, "klik_hunter": 5905, "klik_harvester": 5907, "klik_defender": 5904, "klik_queen": 5906,
}
NPC = {**{str(number): number for kind in STANDING.values() for number in str(kind).split()}, **{key: FIRST_LIKE + n for n, key in enumerate(LIKE)}}
KINDS = {**{key: str(kind) for key, kind in STANDING.items()}, **{
    "cavern_spider": "CavernSpider", "cavern_hunter": "CavernHunter", "cavern_recluse": "CavernRecluse", "cavern_queen": "CavernQueen", "cavern_recluse_queen": "CavernRecluseQueen",
    "spider_acolyte": "SpiderAcolyte", "spider_sentry": "SpiderSentry", "spider_crawler": "SpiderCrawler", "spider_dancer": "SpiderDancer", "spider_stalker": "SpiderStalker", "spider_sentinel": "SpiderSentinel",
    "spider_auspex": "SpiderAuspex", "spider_protector": "SpiderProtector", "spider_elder": "SpiderElder",
    "decay_harvester": "DecayHarvester", "decay_protector": "DecayProtector", "decay_soldier": "DecaySoldier", "decay_sentry": "DecaySentry", "decay_guardian": "DecayGuardian", "decay_queen": "DecayQueen",
    "giant_fynock": "GiantFynock", "pygmy_young": "PygmyJuvenile", "pygmy_half": "PygmyAdolescent", "pygmy_adult": "PygmyAdult", "pygmy_protector": "PygmyProtector", "pygmy_mature": "PygmyMature",
    "pygmy_matriarch": "PygmyMatriarch", "borgle_harvester": "BorgleHarvester", "borgle_protector": "BorgleProtector", "borgle_matriarch": "BorgleMatriarch",
    "mutant_worker": "MutantWorker", "mutant_giant": "MutantGiant", "mutant_soldier": "MutantSoldier", "mutant_queen": "MutantQueen",
    "kahmurra_enhanced": "KahmurraEnhanced", "kahmurra_frenzied": "KahmurraFrenzied", "kahmurra_rabid": "KahmurraRabid", "bio_engineer": "BioEngineer",
    "woolamander_stunted": "WoolamanderStunted", "woolamander": "Woolamander", "woolamander_harvester": "WoolamanderHarvester", "woolamander_reaper": "WoolamanderReaper", "woolamander_harrower": "WoolamanderHarrower",
    "nyax": "LordNyax", "hutt_gamorrean": "Gamorrean", "pirate_armsman": "PirateArmsman", "pirate_lieutenant": "PirateLieutenant", "pirate_dread": "DreadPirate",
    "narglatch_hunter": "NarglatchHunter", "narglatch_guardian": "NarglatchGuardian", "narglatch_matriarch": "NarglatchMatriarch", "sun_minion": "SunMinion", "noncom": "Noncom", "corporal": "Corporal",
}}

# the planet's own region of spawns (table spawns)
REGIONS = {"corellia": 802, "dantooine": 803, "dathomir": 804, "endor": 805, "lok": 806, "naboo": 807, "rori": 808, "talus": 809, "tatooine": 801, "yavin4": 810}


def main():
    print(HEAD)
    like(FIRST_LIKE, LIKE)
    rows = spots("cave_places.csv")
    print("INSERT IGNORE INTO attributes (name, internal, attribute_internal_description) VALUES\n  ('lair_sight', 1, 'how near somebody has to come to be noticed by its creatures, in metres; without it their own');\n")
    lair, line = FIRST_LAIR, FIRST_LAIR_ATTRIBUTE
    for planet in dict.fromkeys(row["planet"] for row in rows):
        of = [{**row, "sight": SIGHT} for row in rows if row["planet"] == planet]
        print(f"-- {planet}: {', '.join(dict.fromkeys(row['place'] for row in of))}")
        line = lairs(of, NPC, KINDS, REGIONS[planet], lair, line, each=AGAIN)
        lair += len(of)


if __name__ == "__main__":
    main()
