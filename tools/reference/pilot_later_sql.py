#!/usr/bin/env python3
"""Write the missions of the pilots' third and fourth trainers (docs/SPACE.md, "Missions").

    python3 -I tools/reference/pilot_later_sql.py <extracted folder> ships    > mmoserverdb/migrations/331_later_ships.sql
    python3 -I tools/reference/pilot_later_sql.py <extracted folder> missions > mmoserverdb/migrations/332_later_missions.sql
    python3 -I tools/reference/pilot_later_sql.py <extracted folder> talks    > mmoserverdb/migrations/333_later_talks.sql

The same folder and the same sources as pilot_second_sql.py: missions, their order, texts, systems and the names of ships are the client's; who gives them, whom one meets
and what they bring is as the SWG wiki has it; places, strengths, times, experience and which line is said when are reconstructed.
"""

import os
import re
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [HERE, os.path.join(HERE, "..", "client")]
import pilot_missions_sql as first  # noqa: E402
import pilot_second_sql as second  # noqa: E402
import stf  # noqa: E402
from space_pirates_sql import text  # noqa: E402

#=========================
# ships
#=========================

# strengths as in pilot_missions_sql.py: points, damage, speed, turn, experience, credits, spread
FIGHTERS = {2: second.SECOND, 3: second.THIRD, 4: (4000, (170, 250), 47, 0.92, 1000, (150, 400), 0.024), 5: (6000, (220, 320), 50, 0.95, 2000, (300, 700), 0.022)}
# a shuttle or something bigger that has a gun which turns: points, its damage, experience
SHUTTLES = {2: (5000, (70, 110), 400), 3: (7000, (90, 140), 800), 4: (11000, (130, 200), 1600), 5: (15000, (170, 260), 3000)}
GUNSHIPS = {2: (4500, (70, 110), 700), 3: (7500, (110, 170), 1400), 4: (12000, (160, 240), 2800), 5: (17000, (210, 310), 5000)}
# who has to be brought somewhere, or is met: he lasts longer than anybody who is to be destroyed
FRIENDS = {1: 14000, 2: 16000, 3: 22000, 4: 32000, 5: 40000}

LIGHT, MEDIUM, HEAVY = "blacksun_light", "blacksun_medium", "blacksun_heavy"
SCYK, DAGGER, KIMOGILA = "hutt_light", "hutt_medium", "hutt_heavy"
# the client's names without their tier: chassis, model, side, how much it weighs against others of its tier, radius, and what it is if it is no fighter
BASES = {
    "imp_tie_fighter": ("tiefighter", "tiefighter", "imperial", 0.9, 7), "imp_tie_interceptor": ("tieinterceptor", "tieinterceptor", "imperial", 1.0, 7),
    "imp_tie_bomber": ("tiebomber", "tiebomber", "imperial", 1.2, 8), "imp_tie_advanced": ("tieadvanced", "tieadvanced", "imperial", 1.3, 7),
    "imp_tie_aggressor": ("tieaggressor", "tieaggressor", "imperial", 1.4, 8), "imp_tie_oppressor": ("tieoppressor", "tieoppressor", "imperial", 1.4, 8),
    "tieadvanced_ace": ("tieadvanced", "tieadvanced", "imperial", 1.5, 7), "tieadvanced_inquisitor": ("tieadvanced", "tieadvanced", "imperial", 1.5, 7),
    "tieinterceptor_inquisitor": ("tieinterceptor", "tieinterceptor", "imperial", 1.1, 7), "tie_ace": ("tieinterceptor", "tieinterceptor", "imperial", 1.4, 7),
    "imp_tie_experimental_fighter": ("tieinterceptor", "tieinterceptor", "imperial", 1.6, 7),
    "imp_decimator": ("decimator", "decimator", "imperial", 1, 22, "gunship"), "imp_imperial_gunboat": ("imperial_gunboat", "imperial_gunboat", "imperial", 1, 30, "gunship"),
    "imp_lambda_shuttle": ("lambdashuttle", "lambdashuttle", "imperial", 1, 20, "shuttle"), "imp_lambda_inquisitor_shuttle": ("lambdashuttle", "lambdashuttle", "imperial", 1, 20, "shuttle"),
    "imp_freighterheavy": ("freighterheavy", "freighterheavy", "imperial", 1, 34, "shuttle"),
    "reb_xwing": ("xwing", "xwing", "rebel", 1.1, 9), "reb_ywing": ("ywing", "ywing", "rebel", 1.3, 11), "reb_z95": ("z95", "z95", "rebel", 0.9, 9), "reb_awing": ("awing", "awing", "rebel", 0.95, 7),
    "reb_bwing": ("bwing", "bwing", "rebel", 1.3, 10), "reb_ykl37r": ("ykl37r", "ykl37r", "rebel", 0.7, 20, "gunship"), "reb_gunboat": ("rebel_gunboat", "rebel_gunboat", "rebel", 1, 30, "gunship"),
    "rebel_scout_fighter": ("awing", "awing", "rebel", 1.4, 7), "rebel_endscout": ("awing", "awing", "rebel", 1.4, 7), "reb_yavinspy": ("awing", "awing", "rebel", 1.4, 7),
    "rebel_scout_shuttle": ("freighterlight", "freighterlight", "rebel", 0.8, 22, "unarmed"), "rebel_controlled_shuttle": ("lambdashuttle", "lambdashuttle", "rebel", 1, 20, "unarmed"),
    "rebel_command_shuttle": ("ykl37r", "ykl37r", "rebel", 0.9, 20, "gunship"), "rebel_command_vessel": ("rebel_gunboat", "rebel_gunboat", "rebel", 1.1, 30, "gunship"),
    "rebel_spyfreighter": ("rebel_gunboat", "rebel_gunboat", "rebel", 0.8, 30, "gunship"), "reb_priceofliberty": ("rebel_gunboat", "rebel_gunboat", "rebel", 1.1, 30, "gunship"),
    "reb_emissary": ("ykl37r", "ykl37r", "rebel", 0.8, 20, "gunship"), "reb_ywingleader": ("ywing", "ywing", "rebel", 1.6, 11),
    "bothan_spynet_fighter": (MEDIUM, "blacksun_medium_s01", "rebel", 1.0, 13), "bothan_spynet_shuttle": ("lambdashuttle", "lambdashuttle", "rebel", 0.8, 20, "unarmed"),
    "blacksun_fighter_s01": (LIGHT, "blacksun_light_s01", "blacksun", 1.0, 8), "blacksun_bomber_s01": (HEAVY, "blacksun_heavy_s01", "blacksun", 1.3, 12), "blacksun_ace_s04": (LIGHT, "blacksun_light_s04", "blacksun", 1.5, 8),
    "blacksun_marauder": (MEDIUM, "blacksun_medium_s01", "blacksun", 1.0, 13), "blacksun_vehement": (MEDIUM, "blacksun_medium_s02", "blacksun", 1.15, 13),
    "blacksun_aggressor": (MEDIUM, "blacksun_medium_s03", "blacksun", 1.1, 13), "blacksun_gunship": ("rebel_gunboat", "rebel_gunboat", "blacksun", 1, 30, "gunship"),
    "blacksun_transport": ("blacksun_transport", "blacksun_transport", "blacksun", 1, 26, "unarmed"),
    "blacksun_beldini": (LIGHT, "blacksun_light_s04", "blacksun", 1.8, 8), "blacksun_crystal_snake": (LIGHT, "blacksun_light_s04", "blacksun", 2.0, 8), "blacksun_krayt_bane": (HEAVY, "blacksun_heavy_s04", "blacksun", 1.8, 12),
    "dru_mdar": (HEAVY, "blacksun_heavy_s02", "blacksun", 1.6, 12), "saysmond_varg": (HEAVY, "blacksun_heavy_s04", "blacksun", 1.8, 12),
    "blacklight_fighter": (SCYK, "hutt_light_s02", "pirate", 0.9, 8), "blacklight_leader": (KIMOGILA, "hutt_heavy_s02", "pirate", 1.6, 16),
    "hutt_fighter_s01": (SCYK, "hutt_light_s01", "hutt", 0.9, 8), "hutt_fighter_s02": (DAGGER, "hutt_medium_s02", "hutt", 1.0, 12), "huttsmuggler": (DAGGER, "hutt_medium_s02", "hutt", 1.4, 12),
    "nym_fighter": ("z95", "z95", "nym", 0.9, 9), "nym_interceptor": ("xwing", "xwing", "nym", 1.1, 9), "nym_enforcer": ("ywing", "ywing", "nym", 1.3, 11), "nym_patrol_craft": ("ywing", "ywing", "nym", 1.6, 11),
    "nym_karthakk_queen": ("rebel_gunboat", "rebel_gunboat", "nym", 1.0, 30, "gunship"), "nym_smuggle_transport_capture": ("freighterlight", "freighterlight", "nym", 0.8, 22, "unarmed"),
    "mercenary_spy_fighter": (DAGGER, "hutt_medium_s02", "pirate", 1.5, 12), "colonel_hend_yacht": ("lambdashuttle", "lambdashuttle", "pirate", 1, 20, "shuttle"),
    "shinss_yacht": ("lambdashuttle", "lambdashuttle", "pirate", 1, 20, "shuttle"), "shinss_escape_shuttle": ("freighterlight", "freighterlight", "pirate", 1, 22, "unarmed"),
    "shinss_escort_fighters": (DAGGER, "hutt_medium_s01", "pirate", 1.0, 12), "general_breckon_shuttle": ("lambdashuttle", "lambdashuttle", "imperial", 0.9, 20, "shuttle"),
    "breckon_escort_fighter": ("tieinterceptor", "tieinterceptor", "imperial", 1.0, 7),
    "scavenger_raider": (MEDIUM, "blacksun_medium_s02", "pirate", 1.0, 13), "scavenger_guardian": (KIMOGILA, "hutt_heavy_s01", "pirate", 1.2, 16),
    "evil_raider_tyrant": ("firespray", "firespray", "pirate", 1.8, 14), "evil_raider_fighter": (DAGGER, "hutt_medium_s01", "pirate", 1.0, 12), "evil_raider_cutthroat": (KIMOGILA, "hutt_heavy_s01", "pirate", 1.2, 16),
    "aynat_enforcer": ("xwing", "xwing", "pirate", 1.1, 9), "aynat_ghost": (DAGGER, "hutt_medium_s01", "pirate", 1.0, 12), "aynat_intimidator": (HEAVY, "blacksun_heavy_s01", "pirate", 1.2, 12),
    "aynat_outlaw": (MEDIUM, "blacksun_medium_s01", "pirate", 1.1, 13), "aynat_vaporizer": (KIMOGILA, "hutt_heavy_s01", "pirate", 1.2, 16), "aynat_viggo": ("yt1300", "yt1300", "pirate", 0.8, 18, "gunship"),
    "naboo_diplomatic_corps_bad": ("yt1300", "yt1300", "pirate", 0.7, 18, "gunship"),
    "valarian_replacement_1": (KIMOGILA, "hutt_heavy_s02", "valarian", 1.4, 16), "valarian_replacement_2": (MEDIUM, "blacksun_medium_s03", "valarian", 1.4, 13), "valarian_replacement_3": (SCYK, "hutt_light_s02", "valarian", 1.4, 8),
    "valarian_gunship": (KIMOGILA, "hutt_heavy_s02", "valarian", 1.2, 16), "valarian_bomber": (HEAVY, "blacksun_heavy_s02", "valarian", 1.2, 12), "valarian_gunship_inspect": (KIMOGILA, "hutt_heavy_s02", "valarian", 1.3, 16),
    "valarian_freighterlight_mining": ("freighterlight", "freighterlight", "valarian", 0.8, 22, "unarmed"),
    "dath_witchblood_clan_soldier": (SCYK, "hutt_light_s02", "pirate", 1.0, 8), "dath_witchblood_clan_punisher": (DAGGER, "hutt_medium_s02", "pirate", 1.2, 12), "dath_freelance_killer": (SCYK, "hutt_light_s01", "pirate", 1.0, 8),
    "death_watch_eradicator": (HEAVY, "blacksun_heavy_s03", "pirate", 1.2, 12), "rancor_clan_ace": (DAGGER, "hutt_medium_s01", "pirate", 1.1, 12), "rancor_clan_soldier": (SCYK, "hutt_light_s01", "pirate", 0.9, 8),
    "rancor_clan_gunship": (KIMOGILA, "hutt_heavy_s01", "pirate", 1.2, 16), "stolen_weapons_freighter": ("freightermedium", "freightermedium", "pirate", 1, 28, "unarmed"),
    "velocity_merc_light_fighter": (LIGHT, "blacksun_light_s02", "mercenary", 1.0, 8), "velocity_merc_med_fighter": (MEDIUM, "blacksun_medium_s02", "mercenary", 1.1, 13),
    "velocity_merc_heavy_fighter": (HEAVY, "blacksun_heavy_s02", "mercenary", 1.2, 12), "velocity_merc_captain": (MEDIUM, "blacksun_medium_s04", "mercenary", 1.6, 13),
    "velocity_merc_group_leader": (HEAVY, "blacksun_heavy_s04", "mercenary", 1.5, 12), "velocity_heartdagger": ("rebel_gunboat", "rebel_gunboat", "mercenary", 0.9, 30, "gunship"),
    "velocity_commander": ("yt1300", "yt1300", "mercenary", 0.8, 18, "gunship"), "velocity_smuggler": ("yt1300", "yt1300", "mercenary", 0.7, 18, "gunship"), "deserted_freighter": ("freightermedium", "freightermedium", "mercenary", 0.9, 28, "unarmed"),
    "naja_bertolo": ("awing", "awing", "mercenary", 1.6, 7), "tiberus_anderlock": (LIGHT, "blacksun_light_s04", "mercenary", 1.5, 8), "onli_shien": ("firespray", "firespray", "mercenary", 1.6, 14),
    "coynite_merc_pulsar": (DAGGER, "hutt_medium_s02", "coynite", 1.0, 12), "coynite_merc_quasar": (HEAVY, "blacksun_heavy_s03", "coynite", 1.2, 12), "coynite_merc_neutron": (KIMOGILA, "hutt_heavy_s02", "coynite", 1.4, 16),
    "coynite_mothership": ("rebel_gunboat", "rebel_gunboat", "coynite", 1.0, 30, "gunship"), "coynite_coynfury": ("rebel_gunboat", "rebel_gunboat", "coynite", 1.0, 30, "gunship"),
    "crystal_smuggler_yt1300": ("yt1300", "yt1300", "smuggler", 0.8, 18, "gunship"), "crystal_smuggler_heavy": ("freighterheavy", "freighterheavy", "smuggler", 0.8, 34, "unarmed"),
    "dathomir_prison_break_shuttle": ("lambdashuttle", "lambdashuttle", "coynite", 0.8, 20, "shuttle"),
    "hidden_daggers_eliminator": ("xwing", "xwing", "pirate", 1.5, 9), "hidden_daggers_executioner": ("ywing", "ywing", "pirate", 1.6, 11), "hidden_daggers_nebula_stalker": ("awing", "awing", "pirate", 1.6, 7),
    "hidden_daggers_killer": ("z95", "z95", "pirate", 1.0, 9), "hidden_daggers_slayer": ("xwing", "xwing", "pirate", 1.1, 9), "hidden_daggers_enforcer": ("ywing", "ywing", "pirate", 1.2, 11),
    "corsec_interdiction_craft": ("firespray", "firespray", "corsec", 1.3, 14), "corsec_fighter": ("z95", "z95", "corsec", 0.9, 9), "corsec_gunship": ("imperial_gunboat", "imperial_gunboat", "corsec", 0.9, 30, "gunship"),
    "rsf_ace": ("xwing", "xwing", "rsf", 1.5, 9), "rsf_stinger": ("z95", "z95", "rsf", 0.9, 9),
    "hutt_transport": ("hutt_transport", "hutt_transport", "hutt", 1, 22, "unarmed"), "dantooine_raider_med": (DAGGER, "hutt_medium_s01", "pirate", 1.0, 12),
}
# who is met, helped or brought somewhere: the client's name, tier and all; chassis, model, side, radius
MET = {
    "reb_spy_yt1300_tier4": ("yt1300", "yt1300", "rebel", 18), "reb_freighterheavy_tier3": ("freighterheavy", "freighterheavy", "rebel", 34), "reb_freightermedium_tier3": ("freightermedium", "freightermedium", "rebel", 28),
    "reb_freightermedium_tier4": ("freightermedium", "freightermedium", "rebel", 28), "rebel_smuggler_tier3": ("yt1300", "yt1300", "rebel", 18), "reb_diplomat_tier4": ("ykl37r", "ykl37r", "rebel", 20),
    "reb_transport_tier4": ("freighterlight", "freighterlight", "rebel", 22), "smuggler_yt1300_tier3": ("yt1300", "yt1300", "smuggler", 18), "smuggler_yt1300_tier4": ("yt1300", "yt1300", "smuggler", 18),
    "rebel_gunboat_tier3": ("rebel_gunboat", "rebel_gunboat", "rebel", 30), "nym_smuggle_vessel_tier4": ("freighterlight", "freighterlight", "nym", 22), "nym_freighterlight_tier4": ("freighterlight", "freighterlight", "nym", 22),
    "reb_ykl37r_tier3": ("ykl37r", "ykl37r", "rebel", 20), "imp_huttsmuggler_tier3": (DAGGER, "hutt_medium_s02", "imperial", 12), "imp_freighterlight_tier3": ("freighterlight", "freighterlight", "imperial", 22),
    "imp_freightermedium_tier3": ("freightermedium", "freightermedium", "imperial", 28), "imp_freightermedium_tier4": ("freightermedium", "freightermedium", "imperial", 28),
    "imp_freighterheavy_tier4": ("freighterheavy", "freighterheavy", "imperial", 34), "imp_lambda_shuttle_tier3": ("lambdashuttle", "lambdashuttle", "imperial", 20),
    "imp_lambda_shuttle_tier4": ("lambdashuttle", "lambdashuttle", "imperial", 20), "imp_lambda_decoy_shuttle_tier3": ("lambdashuttle", "lambdashuttle", "imperial", 20),
    "imp_engineer_shuttle_tier3": ("lambdashuttle", "lambdashuttle", "imperial", 20), "imp_lambda_inquisitor_shuttle_tier4": ("lambdashuttle", "lambdashuttle", "imperial", 20),
    "imp_lambda_recon_tier4": ("lambdashuttle", "lambdashuttle", "imperial", 20), "imp_transport_tier4": ("transport_science", "transport_science", "imperial", 22), "imperial_drop_ship_tier4": ("lambdashuttle", "lambdashuttle", "imperial", 20),
    "dathomir_prison_shuttle_tier4": ("lambdashuttle", "lambdashuttle", "imperial", 20), "imp_vip_shuttle_tier3": ("lambdashuttle", "lambdashuttle", "imperial", 20),
    "reb_corsec_fighter_tier3": ("z95", "z95", "corsec", 9), "reb_corsec_lancer_tier3": ("xwing", "xwing", "corsec", 9), "corsec_lancer_tier3": ("xwing", "xwing", "corsec", 9),
    "freighterheavy_tier3": ("freighterheavy", "freighterheavy", "neutral", 34), "freightermedium_tier3": ("freightermedium", "freightermedium", "neutral", 28), "freighterlight_tier4": ("freighterlight", "freighterlight", "neutral", 22),
    "cadamo_sun_tier3": ("yt1300", "yt1300", "rsf", 18), "madersim_tier3": ("freighterlight", "freighterlight", "rsf", 22), "rsf_scanner_tier4": ("transport_science", "transport_science", "rsf", 22),
    "rsf_prison_ship_tier4": ("freighterheavy", "freighterheavy", "rsf", 34), "hutt_vip_transport_tier3": ("hutt_transport", "hutt_transport", "hutt", 22), "hutt_transport_tier4": ("hutt_transport", "hutt_transport", "hutt", 22),
    "hutt_freightermedium_tier4": ("freightermedium", "freightermedium", "hutt", 28), "reb_awing_tier4": ("awing", "awing", "rebel", 7), "rsf_hunter_tier3": ("firespray", "firespray", "rsf", 14),
}
# who fights beside the pilot: as the fighters above, and as good as they are
ALLIES = {
    "reb_xwing": BASES["reb_xwing"], "reb_ywing": BASES["reb_ywing"], "reb_bwing": BASES["reb_bwing"], "reb_awing": BASES["reb_awing"], "spynet_fighter": (MEDIUM, "blacksun_medium_s01", "rebel", 1.1, 13),
    "imp_tie_interceptor": BASES["imp_tie_interceptor"], "imp_tie_oppressor": BASES["imp_tie_oppressor"], "imp_tie_fighter": BASES["imp_tie_fighter"], "imp_decimator": BASES["imp_decimator"],
    "imp_imperial_gunboat": BASES["imp_imperial_gunboat"], "hutt_fighter_s01": BASES["hutt_fighter_s01"], "hutt_fighter_s02": BASES["hutt_fighter_s02"], "corsec_fighter": BASES["corsec_fighter"],
    "corsec_interdiction_craft": BASES["corsec_interdiction_craft"], "corsec_lancer": ("xwing", "xwing", "corsec", 1.2, 9), "rsf_stinger": BASES["rsf_stinger"], "rsf_hunter": ("firespray", "firespray", "rsf", 1.3, 14),
    "rsf_rawl": (DAGGER, "hutt_medium_s01", "rsf", 1.0, 12), "rsf_ace": BASES["rsf_ace"], "nym_fighter": BASES["nym_fighter"], "nym_enforcer": BASES["nym_enforcer"],
}
BASES["spy_yt1300"] = ("yt1300", "yt1300", "imperial", 0.8, 18, "gunship")
BASES["mining_freighterheavy"] = ("freighterheavy", "freighterheavy", "neutral", 0.8, 34, "unarmed")
# the client has no name of its own for these
CALLED = {"l_stolen_weapons_freighter_tier3": "freightermedium_tier3", "l_spy_yt1300_tier3": "rebel_spy_tier3", "l_mining_freighterheavy_tier4": "freighterheavy_tier4",
          "l_imp_lambda_inquisitor_shuttle_tier3": "imp_lambda_inquisitor_shuttle_tier4", "l_imp_transport_tier3": "imp_transport_tier3", "l_nym_interceptor_tier3": "nym_interceptor_tier4",
          "l_nym_smuggle_transport_capture_tier3": "nym_smuggle_transport_capture_tier4", "l_nym_karthakk_queen_tier3": "nym_karthakk_queen_tier4", "l_reb_yavinspy_tier3": "reb_yavinspy_tier4",
          "l_reb_emissary_tier3": "reb_emissary_tier4", "l_general_breckon_shuttle_tier3": "general_breckon_shuttle_tier4", "l_rebel_command_shuttle_tier3": "rebel_command_shuttle_tier4",
          "m_imp_lambda_inquisitor_shuttle_tier3": "imp_lambda_inquisitor_shuttle_tier4", "l_velocity_merc_light_fighter_tier5": "velocity_merc_light_fighter_tier4", "a_nym_interceptor_tier3": "nym_interceptor_tier4"}


def freighter(points, speed=27):
    return dict(points=points, speed=speed, turning=0.35, experience=0, credits=(0, 0), spread=0.03, turret=None)


def turreted(points, damage, experience, chassis, speed):
    # where the chassis has its gun (ship_turrets, or in front)
    slot = {"decimator": 13, "lambdashuttle": 13, "imperial_gunboat": 13, "rebel_gunboat": 13}.get(chassis, 12)
    return dict(points=points, speed=speed, turning=0.5, experience=experience, credits=(80, 240), spread=0.03, turret=(slot, damage))


class Fleet:
    """The ships that the missions name, and only those: "m_..." are met, "a_..." fight beside one, "l_..." are against him."""

    def __init__(self):
        self.ships = {}

    def foe(self, name):
        kit = "l_" + name
        if kit not in self.ships:
            base, tier = re.match(r"(.*)_tier(\d)$", name).groups()
            tier = int(tier)
            chassis, model, side, weight, radius, *what = BASES[base]
            if not what:
                strength = FIGHTERS[tier]
            elif what[0] == "unarmed":
                strength = freighter(SHUTTLES[tier][0] * 1.4 * weight, 25)
                strength.update(experience=SHUTTLES[tier][2])
            else:
                points, damage, experience = (SHUTTLES if what[0] == "shuttle" else GUNSHIPS)[tier]
                strength = turreted(points * weight, damage, experience, chassis, 24 if what[0] == "shuttle" else 31)
            self.ships[kit] = ("%s_tier%d" % (chassis, tier), model, side, 1.0 if what else weight, radius, strength, CALLED.get(kit, name))
        return kit

    def friend(self, name):
        kit = "m_" + name
        if kit not in self.ships:
            chassis, model, side, radius = MET[name]
            tier = int(name[-1])
            self.ships[kit] = ("%s_tier%d" % (chassis, tier), model, side, 0, radius, freighter(FRIENDS[tier]), name)
        return kit

    def ally(self, name):
        kit = "a_" + name
        if kit not in self.ships:
            base, tier = re.match(r"(.*)_tier(\d)$", name).groups()
            tier = int(tier)
            chassis, model, side, weight, radius, *what = ALLIES[base]
            if what:
                points, damage, experience = GUNSHIPS[tier]
                strength = turreted(points * 1.5, damage, 0, chassis, 31)
            else:
                points, damage, *rest = FIGHTERS[tier]
                strength = (points * 1.5, damage, *rest)
            self.ships[kit] = ("%s_tier%d" % (chassis, tier), model, side, 1.0 if what else weight, radius, strength, name)
        return kit


#=========================
# missions
#=========================

first.ZONES.update(endor=(14, "space_endor", 5), dathomir=(13, "space_dathomir", 4))
first.STATIONS.update({5: ((-5268, -1500, 5209), (-4571, -1301, 4519)), 4: ((-6880, 2742, -3956), (-6060, 2415, -3484))})
first.OTHERS.update(endor=[], dathomir=[])
first.KIND_NAMES.update(delivery_no_pickup="bring", space_battle="battle")
LATER_WORDS = ["found_loc_p", "arrived_at_pickup", "hello_p", "docking_started_pickup", "docking_complete_pickup", "found_loc_d", "arrived_at_delivery", "hello_d", "docking_started_delivery",
               "docking_complete_delivery", "failed_destroyed", "docking_started", "docking_complete", "rescue_phase_1", "rescue_phase_2", "rescue_abandoned", "allies_arrived", "enemies_arrived",
               "battle_started", "enemies_remain", "allies_remain", "allies_win", "enemies_win", "battle_abandoned", "split_quest_alert_fail"]
first.WORDS += LATER_WORDS
first.NAME_THEMSELVES.update(LATER_WORDS)


def of(name, tier, one=1, *more):
    """Ships of a wave: of("imp_tie_fighter", 3, 2, "imp_tie_bomber", 3, 1)."""
    return [("%s_tier%d" % (name, tier), one)] + (of(*more) if more else [])


TF, TI, TB, TA, TG, TO = "imp_tie_fighter", "imp_tie_interceptor", "imp_tie_bomber", "imp_tie_advanced", "imp_tie_aggressor", "imp_tie_oppressor"
X, Y, Z, A, B, NOVA = "reb_xwing", "reb_ywing", "reb_z95", "reb_awing", "reb_bwing", "reb_ykl37r"
SUN, SUNBOMBER, ACE, MARAUDER, VEHEMENT, AGGRESSOR = "blacksun_fighter_s01", "blacksun_bomber_s01", "blacksun_ace_s04", "blacksun_marauder", "blacksun_vehement", "blacksun_aggressor"
LANCER, RAPIER, BROADAXE = "velocity_merc_light_fighter", "velocity_merc_med_fighter", "velocity_merc_heavy_fighter"
PULSAR, QUASAR = "coynite_merc_pulsar", "coynite_merc_quasar"
GHOST, OUTLAW, INTIMIDATOR, VAPORIZER, ENFORCER = "aynat_ghost", "aynat_outlaw", "aynat_intimidator", "aynat_vaporizer", "aynat_enforcer"

# A mission: what, the end of its name, space, and
#   escort: the ship, the waves;   recovery: the ship, its guards, the waves on its way;   rescue: the ship, who is still there, the waves on its way
#   inspect: the ship, its guards, its cargo;   survival: the waves, seconds;   assassinate: the ship, its guards, whether all of them have to go;   destroy: who, how many, at how many places
#   patrol;   ambush: who;   delivery: where from, where to, the waves;   bring: where to, the waves;   battle: friends, enemies
# Those of an assignment come after each other. Besides, in a dict: 'then', what comes after it ("": nothing), 'lost', what comes when it is lost; 'to', the system where a delivery ends.
# trainer, whom he follows, side, the client's line, file of his talk; the assignments, each with the part that one gets.

TRAINERS = [
    dict(npc=47244640415, after=47244641579, name="Lt. Colonel Aqzow", tier=3, side="rebel", line="corellia_rebel", assignments=[
        ("arm_mission_reward_rebel_corellian_triplate", [
            ("recovery", "1", "yavin4", "spy_yt1300_tier3", [], [of(TF, 3, 2), of(TI, 3, 2), of(TF, 3, 2)]), ("patrol", "1_a", "yavin4"), ("ambush", "1_b", "yavin4", of(TF, 3, 3)),
            ("assassinate", "1_c", "yavin4", "tie_ace_tier3", of(TF, 3, 2), True), ("battle", "1_d", "yavin4", of(X, 3, 3), of(TF, 3, 3, TI, 3, 2))]),
        ("cap_mission_reward_rebel_qualdex_battery_array", [
            ("inspect", "2", "endor", "huttsmuggler_tier3", of("hutt_fighter_s01", 3, 1), "military_plans"), ("delivery", "2_a", "lok", "reb_ykl37r_tier3", "reb_freightermedium_tier3", [of(TF, 3, 2), of(TI, 3, 2), of(TI, 3, 2)]),
            ("survival", "2_b", "endor", [of(TF, 3, 2), of(TI, 3, 2), of(TF, 3, 1, TB, 3, 1), of(TI, 3, 3)], 300), ("escort", "2_c", "endor", "reb_freightermedium_tier3", [of(TI, 3, 2), of(TI, 3, 2), of(TI, 3, 2)])]),
        ("eng_mission_reward_rebel_incom_military", [
            ("delivery", "3", "endor", "reb_ykl37r_tier3", "rebel_gunboat_tier3", [of(TI, 3, 2), of(TI, 3, 2)]), ("assassinate", "3_a", "endor", "imp_lambda_shuttle_tier3", of(TI, 3, 2), False),
            ("battle", "3_b", "endor", of(Y, 3, 3), of(TF, 3, 3, TI, 3, 3)), ("escort", "3_c", "endor", "smuggler_yt1300_tier3", [of(TF, 3, 2), of(TF, 3, 3), of(TF, 3, 2)])]),
        ("rct_mission_reward_rebel_slayn_hypervortex", [
            ("assassinate", "4", "dathomir", "tieadvanced_ace_tier3", of(TI, 3, 2), False), ("patrol", "4_a", "endor"), ("ambush", "4_b", "endor", of(TF, 3, 2, TI, 3, 2)),
            ("battle", "4_c", "endor", of(X, 3, 3), of(TF, 3, 3, TB, 3, 3)), ("survival", "4_d", "endor", [of(TF, 3, 2), of(TI, 3, 2), of(TB, 3, 2), of(TF, 3, 3)], 300)])]),
    dict(npc=47244640383, after=47244641589, name="Arnecio Ulvaw'op", tier=3, side="rebel", line="tatooine_rebel", assignments=[
        ("arm_mission_reward_rebel_corellian_triplate", [
            ("recovery", "1", "dathomir", "imp_lambda_shuttle_tier3", [], [of(TF, 3, 1), of(TF, 3, 2)]), ("delivery", "1_a", "dathomir", "imp_lambda_shuttle_tier3", "rebel_gunboat_tier3", [of(TF, 3, 2), of(TF, 3, 2)]),
            ("survival", "1_b", "dathomir", [of(TF, 3, 2), of(TI, 3, 2), of(TI, 3, 1, TB, 3, 1), of(TF, 3, 3)], 300), ("escort", "1_c", "dathomir", "imp_lambda_shuttle_tier3", [of(TI, 3, 2), of(TI, 3, 2)])]),
        ("cap_mission_reward_rebel_qualdex_battery_array", [
            ("inspect", "2", "dathomir", "reb_ywing_tier2", [], "thermal_bomb"), ("ambush", "2_a", "dathomir", of(TI, 3, 3)), ("assassinate", "2_b", "dantooine", "imp_lambda_inquisitor_shuttle_tier3", of(TI, 3, 3), True),
            ("battle", "2_c", "dantooine", of(B, 3, 3), of(TF, 3, 4, TI, 3, 2))]),
        ("eng_mission_reward_rebel_incom_military", [
            ("delivery", "3", "lok", "nym_smuggle_vessel_tier4", "smuggler_yt1300_tier3", [of(TF, 3, 2, TI, 3, 1), of(TF, 3, 2)], dict(to="dathomir")), ("battle", "3_a", "dathomir", of(X, 3, 3), of("imp_lambda_shuttle", 3, 1, TF, 3, 4)),
            ("escort", "3_b", "dathomir", "smuggler_yt1300_tier3", [of(TF, 3, 1, TB, 3, 1), of(TF, 3, 2, TB, 3, 1)]), ("survival", "3_c", "dathomir", [of(TF, 3, 2), of(TF, 3, 2, TI, 3, 1), of(TF, 3, 1, TB, 3, 1), of(TF, 3, 3)], 300)]),
        ("rct_mission_reward_rebel_slayn_hypervortex", [
            ("assassinate", "4", "endor", "tieadvanced_ace_tier4", of(TI, 3, 1, TF, 3, 2), False), ("patrol", "4_a", "endor"), ("ambush", "4_b", "endor", of(TA, 3, 2)), ("bring", "4_c", "endor", "rebel_smuggler_tier3", [of(TF, 3, 3)]),
            ("battle", "4_d", "endor", of(X, 3, 4), of(TF, 3, 4, TG, 3, 1))])]),
    dict(npc=47244640379, after=47244640377, name="Brother Ezkiel", tier=3, side="rebel", line="naboo_rebel", assignments=[
        ("arm_mission_reward_rebel_corellian_triplate", [
            ("assassinate", "1", "dantooine", "tieadvanced_inquisitor_tier3", of(TI, 3, 2), True), ("escort", "1_a", "dantooine", "smuggler_yt1300_tier3", [of(TF, 3, 2), of(TF, 3, 2), of(TI, 3, 2)]),
            ("survival", "1_b", "dantooine", [of(TF, 3, 2), of(TI, 3, 2), of(TI, 3, 3)], 360), ("inspect", "1_c", "dantooine", "spy_yt1300_tier3", [], "espionage_material"),
            ("bring", "1_d", "dantooine", "reb_freighterheavy_tier3", [of(TF, 3, 2), of(TI, 3, 3)])]),
        ("cap_mission_reward_rebel_qualdex_battery_array", [
            ("battle", "2", "dantooine", of("spynet_fighter", 3, 4), of("blacklight_fighter", 3, 6)), ("rescue", "2_a", "dantooine", "reb_ykl37r_tier3", [], [of("blacklight_fighter", 3, 2)]), ("patrol", "2_b", "dantooine"),
            ("ambush", "2_c", "dantooine", of("blacklight_fighter", 3, 3)), ("inspect", "2_d", "dantooine", "blacklight_fighter_tier3", of("blacklight_fighter", 3, 2), "pirate_data")]),
        ("eng_mission_reward_rebel_incom_military", [
            ("patrol", "3", "endor"), ("ambush", "3_a", "endor", of("blacklight_fighter", 3, 3)), ("survival", "3_b", "endor", [of("blacklight_fighter", 3, 2), of("blacklight_fighter", 3, 3), of("blacklight_fighter", 3, 3)], 300),
            ("patrol", "3_c", "endor"), ("assassinate", "3_d", "endor", "blacklight_leader_tier3", of("blacklight_fighter", 3, 3), True)]),
        ("rct_mission_reward_rebel_slayn_hypervortex", [
            ("battle", "4", "dathomir", of(X, 3, 4), of(TI, 3, 1, TB, 3, 3, TF, 3, 3)), ("patrol", "4_a", "dathomir"), ("survival", "4_b", "dathomir", [of(TF, 3, 2), of(TI, 3, 2), of(TA, 3, 2), of(TF, 3, 3)], 420),
            ("recovery", "4_c", "dathomir", "imp_tie_experimental_fighter_tier3", of(TI, 3, 2), [of(TI, 3, 2)]), ("delivery", "4_d", "dathomir", "reb_freighterheavy_tier3", "rebel_gunboat_tier3", [of(TF, 3, 2), of(TI, 3, 2)])])]),
    dict(npc=47244640423, after=47244641575, name="Haymir Rendundi", tier=3, side="imperial", line="corellia_imperial", assignments=[
        ("cap_mission_reward_imperial_rendili_k_class", [
            ("patrol", "1", "yavin4"), ("inspect", "1_a", "yavin4", "reb_yavinspy_tier3", [], "rebel_plans"), ("bring", "1_b", "yavin4", "imp_lambda_shuttle_tier3", [of(X, 3, 2), of(X, 3, 1, Y, 3, 1), of(X, 3, 3)]),
            ("recovery", "1_c", "yavin4", "reb_ywing_tier4", of(X, 3, 1), [of(X, 3, 1), of(Z, 3, 2)])]),
        ("ddi_mission_reward_imperial_sfs_military_grade", [
            ("recovery", "2", "yavin4", "huttsmuggler_tier3", of("hutt_fighter_s01", 3, 1), [of("hutt_fighter_s01", 3, 1)]), ("survival", "2_a", "yavin4", [of("nym_fighter", 3, 2), of("nym_fighter", 3, 3), of("nym_interceptor", 3, 2), of("nym_fighter", 3, 3)], 300),
            ("escort", "2_b", "yavin4", "imp_huttsmuggler_tier3", [of("nym_fighter", 3, 2), of("nym_fighter", 3, 2, "nym_enforcer", 3, 1)]),
            ("battle", "2_c", "yavin4", of("hutt_fighter_s02", 4, 4), of("nym_fighter", 3, 4, "nym_interceptor", 4, 2))]),
        ("rct_mission_reward_imperial_sds_high_output", [
            ("rescue", "3", "yavin4", "imp_freighterlight_tier3", [], [of(Y, 3, 1), of(X, 3, 2)]), ("assassinate", "3_a", "yavin4", "reb_emissary_tier3", of(X, 3, 2, Y, 3, 2), True)]),
        ("eng_mission_reward_imperial_cygnus_megadrive", [
            ("recovery", "4", "lok", "nym_smuggle_transport_capture_tier3", of("nym_fighter", 3, 1), [of("nym_fighter", 3, 1), of("nym_fighter", 3, 2)]), ("assassinate", "4_a", "lok", "nym_patrol_craft_tier4", of("nym_fighter", 3, 3), False),
            ("survival", "4_b", "lok", [of("nym_fighter", 3, 2), of("nym_fighter", 3, 3), of("nym_interceptor", 3, 2, "nym_fighter", 3, 1), of("nym_enforcer", 3, 1, "nym_fighter", 3, 2)], 360),
            ("assassinate", "4_c", "lok", "nym_karthakk_queen_tier3", of("nym_fighter", 3, 4), True)])]),
    dict(npc=47244641581, after=47244641099, name="Inquisitor Vrke", tier=3, side="imperial", line="naboo_imperial", assignments=[
        ("cap_mission_reward_imperial_rendili_k_class", [
            ("recovery", "1", "naboo", "colonel_hend_yacht_tier3", [], [of(Z, 3, 2), of(X, 3, 2)]), ("inspect", "1_a", "yavin4", "mercenary_spy_fighter_tier3", [], "encrypted_documents"),
            ("bring", "1_b", "yavin4", "imp_freightermedium_tier3", [of(X, 3, 2), of(X, 3, 2), of(X, 4, 1)])]),
        ("ddi_mission_reward_imperial_sfs_military_grade", [
            ("inspect", "2", "yavin4", "shinss_yacht_tier3", [], "shinss_personal_logs"), ("survival", "2_a", "yavin4", [of(A, 3, 2), of(X, 3, 2), of(Y, 3, 2), of(B, 3, 1, X, 3, 1)], 300),
            ("delivery", "2_b", "yavin4", "imp_lambda_shuttle_tier3", "imp_freightermedium_tier3", [of(X, 3, 2), of(A, 3, 3)]), ("recovery", "2_c", "dathomir", "shinss_escape_shuttle_tier3", of("shinss_escort_fighters", 3, 2), [of(X, 3, 2), of(X, 4, 1, X, 3, 1)])]),
        ("rct_mission_reward_imperial_sds_high_output", [
            ("delivery", "3", "dathomir", "imp_lambda_shuttle_tier3", "imp_lambda_shuttle_tier3", [of(X, 3, 2), of(X, 3, 1, X, 4, 1)]), ("ambush", "3_a", "dathomir", of(X, 3, 3)), ("rescue", "3_b", "dathomir", "imp_lambda_shuttle_tier3", [], [of(X, 3, 2), of(Y, 3, 2)]),
            ("inspect", "3_c", "dathomir", "rebel_spyfreighter_tier3", [], "rebel_battle_plans"), ("bring", "3_d", "naboo", "imp_lambda_shuttle_tier3", [of(X, 3, 2), of(A, 3, 3)])]),
        ("eng_mission_reward_imperial_cygnus_megadrive", [
            ("assassinate", "4", "dathomir", "general_breckon_shuttle_tier3", of("breckon_escort_fighter", 3, 3), True), ("escort", "4_a", "dathomir", "imp_lambda_shuttle_tier3", [of(X, 3, 2), of(X, 3, 2), of(A, 3, 2)]),
            ("battle", "4_b", "dathomir", of("imp_tie_interceptor", 3, 4), of(X, 3, 4, Y, 3, 2)), ("assassinate", "4_c", "dathomir", "reb_priceofliberty_tier3", of(X, 3, 2), False)])]),
    dict(npc=47244641587, after=47244640419, name="Captain Denner", tier=3, side="imperial", line="tatooine_imperial", assignments=[
        ("cap_mission_reward_imperial_rendili_k_class", [
            ("escort", "1", "endor", "imp_engineer_shuttle_tier3", [of(X, 3, 1, Y, 3, 1), of(Z, 3, 2)]), ("recovery", "1_a", "endor", "rebel_controlled_shuttle_tier3", of(A, 3, 1), [of(X, 3, 1), of(X, 3, 2)]),
            ("inspect", "1_b", "endor", "rebel_scout_fighter_tier3", [], "sector_recon_data"), ("rescue", "1_c", "endor", "imp_freightermedium_tier3", [], [of(B, 3, 1)]),
            ("bring", "1_d", "endor", "imp_lambda_shuttle_tier3", [of(A, 3, 2), of(A, 3, 3)])]),
        ("ddi_mission_reward_imperial_sfs_military_grade", [
            ("inspect", "2", "endor", "rebel_scout_fighter_tier3", of(X, 3, 2), "sector_recon_data"), ("ambush", "2_a", "endor", of(A, 3, 3)), ("inspect", "2_b", "endor", "rebel_scout_shuttle_tier3", of(Z, 3, 1, X, 3, 1, Y, 3, 1), "encrypted_rebel_data"),
            ("bring", "2_c", "endor", "imp_lambda_shuttle_tier3", [of(X, 3, 2), of(X, 4, 1)]), ("patrol", "2_d", "endor"), ("battle", "2_e", "endor", of("imp_tie_interceptor", 3, 5), of(A, 3, 3, X, 3, 3, Y, 3, 1))]),
        ("rct_mission_reward_imperial_sds_high_output", [
            ("delivery", "3", "endor", "imp_lambda_shuttle_tier3", "imp_lambda_shuttle_tier3", [of(X, 3, 2), of(X, 3, 1, X, 4, 1)]), ("escort", "3_a", "endor", "imp_lambda_decoy_shuttle_tier3", [of(X, 3, 1, B, 3, 1), of(X, 3, 2), of(X, 3, 2), of(X, 3, 1, B, 3, 1)]),
            ("destroy", "3_b", "endor", A + "_tier3", 6, 3), ("survival", "3_c", "endor", [of(X, 3, 2), of(Z, 3, 3), of(A, 3, 3), of(X, 3, 2, X, 4, 1), of(X, 3, 1, A, 3, 1)], 420)]),
        ("eng_mission_reward_imperial_cygnus_megadrive", [
            ("assassinate", "4", "endor", "reb_xwing_tier4", of(X, 3, 4), True), ("rescue", "4_a", "endor", "imp_lambda_shuttle_tier3", [], [of(X, 3, 1), of(X, 3, 2)]), ("inspect", "4_b", "endor", "rebel_command_shuttle_tier3", of(X, 3, 2), "rebel_battle_plans"),
            ("assassinate", "4_c", "endor", "rebel_command_shuttle_tier3", of(X, 3, 3), True)])]),
    dict(npc=47244640405, after=47244640317, name="Commander Ramna", tier=3, side="privateer", line="corellia_privateer", assignments=[
        ("rct_mission_reward_neutral_subpro_military", [
            ("recovery", "1", "lok", "nym_interceptor_tier3", [], [of("scavenger_raider", 3, 1), of("scavenger_raider", 3, 2)]), ("patrol", "1_a", "endor"), ("escort", "1_b", "endor", "freightermedium_tier3", [of("scavenger_guardian", 3, 2), of("scavenger_guardian", 3, 2)]),
            ("ambush", "1_c", "endor", of("scavenger_raider", 3, 3))]),
        ("eng_mission_reward_neutral_mandal_inferno", [
            ("inspect", "2", "dathomir", "blacksun_transport_tier3", [], "cor_priv_tier3_capture_pilot"), ("survival", "2_a", "dathomir", [of(MARAUDER, 3, 2), of(SUN, 3, 2), of(MARAUDER, 3, 1, SUN, 3, 2), of(SUN, 3, 3)], 300),
            ("delivery", "2_b", "dathomir", "reb_corsec_fighter_tier3", "reb_corsec_fighter_tier3", [of(SUN, 3, 2), of(SUN, 3, 2)]), ("ambush", "2_c", "dathomir", of(MARAUDER, 3, 3))]),
        ("cap_mission_reward_neutral_sorosuub_v1", [
            ("delivery", "3", "dantooine", "corsec_lancer_tier3", "corsec_lancer_tier3", [of(SUN, 3, 2)]), ("escort", "3_pre_a", "dantooine", "freighterheavy_tier3", [of(SUN, 3, 2), of(MARAUDER, 3, 2)]), ("patrol", "3_a", "dantooine"),
            ("assassinate", "3d", "dantooine", "blacksun_gunship_tier3", of(SUN, 3, 3), True)]),
        ("arm_mission_reward_neutral_kse_handcrafted", [
            ("assassinate", "4", "endor", "evil_raider_tyrant_tier3", of("evil_raider_fighter", 3, 3), False),
            ("survival", "4_a", "endor", [of("evil_raider_fighter", 3, 2), of("evil_raider_cutthroat", 3, 2), of("evil_raider_fighter", 3, 3), of("evil_raider_cutthroat", 3, 1, "evil_raider_fighter", 3, 2)], 300),
            ("inspect", "4_b", "endor", "evil_raider_tyrant_tier3", of("evil_raider_fighter", 3, 2), "stolen_data"), ("bring", "4_c", "endor", "reb_corsec_lancer_tier3", [of("evil_raider_fighter", 3, 2), of("evil_raider_fighter", 3, 3)])])]),
    dict(npc=47244640859, after=47244640857, name="Beissa", tier=3, side="privateer", line="tatooine_privateer", assignments=[
        ("rct_mission_reward_neutral_subpro_military", [
            ("recovery", "1", "yavin4", "stolen_weapons_freighter_tier3", of("valarian_bomber", 3, 2), [of("valarian_bomber", 3, 1), of("valarian_bomber", 3, 2)]), ("assassinate", "1_a", "yavin4", "valarian_replacement_1_tier3", of("valarian_gunship", 3, 2), True),
            ("assassinate", "1_b", "yavin4", "valarian_replacement_2_tier3", of("valarian_gunship", 3, 2), True), ("assassinate", "1_c", "yavin4", "valarian_replacement_3_tier3", of("valarian_gunship", 3, 2), True),
            ("ambush", "1_d", "yavin4", of(X, 3, 1))]),
        ("eng_mission_reward_neutral_mandal_inferno", [
            ("inspect", "2", "dathomir", "dath_witchblood_clan_soldier_tier3", of("dath_witchblood_clan_soldier", 3, 2), "rally_point_info"), ("inspect", "2_a", "dathomir", "dath_witchblood_clan_punisher_tier3", of("dath_witchblood_clan_punisher", 3, 2), "hidden_base_info"),
            ("survival", "2_b", "dathomir", [of("dath_witchblood_clan_soldier", 3, 2), of("dath_witchblood_clan_punisher", 3, 2), of("dath_witchblood_clan_soldier", 3, 3), of("dath_witchblood_clan_punisher", 4, 1, "dath_witchblood_clan_soldier", 3, 1)], 360)]),
        ("cap_mission_reward_neutral_sorosuub_v1", [
            ("bring", "3", "dathomir", "imp_lambda_shuttle_tier3", [of("death_watch_eradicator", 3, 2)]), ("bring", "3_a", "dathomir", "imp_lambda_shuttle_tier3", [of("death_watch_eradicator", 3, 2)]),
            ("bring", "3_b", "dathomir", "imp_lambda_shuttle_tier4", [of("death_watch_eradicator", 3, 3)]), ("escort", "3_c", "dathomir", "imp_vip_shuttle_tier3", [of("dath_freelance_killer", 3, 3), of("dath_freelance_killer", 3, 2)])]),
        ("arm_mission_reward_neutral_kse_handcrafted", [
            ("patrol", "4", "dathomir"), ("battle", "4_a", "dathomir", of("hutt_fighter_s01", 3, 4), of("rancor_clan_ace", 3, 3, "rancor_clan_gunship", 3, 2)), ("battle", "4_b", "dathomir", of("hutt_fighter_s02", 3, 4), of("rancor_clan_soldier", 3, 2, "rancor_clan_gunship", 4, 2, "rancor_clan_ace", 3, 1)),
            ("patrol", "4_c", "dathomir"), ("rescue", "4_d", "dathomir", "hutt_vip_transport_tier3", [], [of("rancor_clan_ace", 3, 2), of("rancor_clan_soldier", 3, 3)])])]),
    dict(npc=47244640635, after=47244640633, name="Commander Dulios", tier=3, side="privateer", line="naboo_privateer", assignments=[
        ("rct_mission_reward_neutral_subpro_military", [
            ("recovery", "1a", "dantooine", "dru_mdar_tier3", of(SUN, 2, 1), [of(SUN, 3, 1), of(SUN, 3, 2)]), ("patrol", "1b", "dantooine"), ("ambush", "1c", "dantooine", of(AGGRESSOR, 2, 4)), ("assassinate", "1d", "naboo", "saysmond_varg_tier3", of(SUN, 3, 2), True)]),
        ("eng_mission_reward_neutral_mandal_inferno", [
            ("escort", "2a", "naboo", "cadamo_sun_tier3", [of(ENFORCER, 3, 1, GHOST, 3, 1), of(INTIMIDATOR, 3, 1, GHOST, 3, 1)]), ("ambush", "2c", "naboo", of(INTIMIDATOR, 3, 3)),
            ("battle", "2d", "corellia", of("rsf_stinger", 3, 2, "rsf_hunter", 3, 1), of(INTIMIDATOR, 3, 1, OUTLAW, 3, 2, VAPORIZER, 3, 1, "aynat_viggo", 3, 1)), ("rescue", "2e", "corellia", "madersim_tier3", [], [of(VAPORIZER, 3, 1)])]),
        ("cap_mission_reward_neutral_sorosuub_v1", [
            ("inspect", "3a", "naboo", "naboo_diplomatic_corps_bad_tier3", of(SUN, 2, 2), "encrypted_documents"), ("bring", "3b", "lok", "rsf_hunter_tier3", [of(AGGRESSOR, 3, 2), of(SUN, 3, 2), of(SUN, 3, 2)]),
            ("survival", "3c", "lok", [of(SUNBOMBER, 3, 1, ACE, 3, 1), of(SUNBOMBER, 3, 1, SUN, 3, 1), of(SUN, 3, 3), of(SUN, 3, 2), of(MARAUDER, 3, 2)], 360), ("ambush", "3e", "naboo", of(MARAUDER, 3, 3))]),
        ("arm_mission_reward_neutral_kse_handcrafted", [
            ("assassinate", "4a", "dantooine", "blacksun_beldini_tier3", of(SUNBOMBER, 3, 1, VEHEMENT, 3, 2), True), ("battle", "4b", "lok", of("rsf_hunter", 3, 3), of(SUN, 3, 2, MARAUDER, 3, 1, "blacksun_crystal_snake", 3, 1)), ("ambush", "4c", "lok", of(MARAUDER, 3, 2)),
            ("ambush", "4d", "lok", of(VEHEMENT, 3, 3)), ("ambush", "4e", "lok", of("blacksun_gunship", 2, 1)), ("assassinate", "4f", "lok", "blacksun_krayt_bane_tier3", of(ACE, 3, 2), True)])]),

    dict(npc=47244641585, after=47244640415, name="Warvog Arkon", tier=4, side="rebel", line="corellia_rebel", assignments=[
        ("shd_mission_reward_rebel_taim_military_grade", [
            ("survival", "1", "dathomir", [of(VEHEMENT, 4, 1, SUN, 4, 1), of(VEHEMENT, 4, 1, SUN, 4, 2), of(VEHEMENT, 4, 1, SUN, 4, 2)], 300, dict(lost="1_b")), ("battle", "1_a", "dathomir", of("nym_fighter", 4, 3), of(VEHEMENT, 4, 1, SUN, 4, 4), dict(then="")),
            ("battle", "1_b", "dathomir", of("nym_enforcer", 4, 3), of("blacksun_gunship", 4, 1, VEHEMENT, 4, 1, SUN, 4, 3))]),
        ("ddi_mission_reward_rebel_novaldex_low_latency", [
            ("assassinate", "2", "dathomir", "tieadvanced_inquisitor_tier4", of("tieinterceptor_inquisitor", 4, 4), False, dict(lost="2_b")), ("bring", "2_a", "dathomir", "rebel_smuggler_tier3", [of(TI, 4, 2), of(TI, 4, 3)], dict(then="")),
            ("rescue", "2_b", "dathomir", "reb_diplomat_tier4", [], [of(TI, 4, 2), of(TI, 4, 2)])]),
        ("bst_mission_reward_rebel_qualdex_halcyon", [
            ("battle", "3", "dathomir", of(X, 4, 3, Y, 4, 2), of("imp_imperial_gunboat", 4, 1, TI, 4, 2, TF, 4, 4), dict(lost="3_b")), ("battle", "3_a", "dathomir", of(B, 4, 3), of(TG, 4, 1, TI, 4, 4), dict(then="")),
            ("survival", "3_b", "dathomir", [of(TF, 4, 2), of(TI, 4, 2), of(TI, 4, 3)], 300)]),
        ("wpn_mission_reward_rebel_incom_tricannon", [
            ("recovery", "4", "dantooine", "imp_lambda_shuttle_tier4", of(TF, 4, 3), [of(TF, 4, 2), of(TI, 4, 2), of(TG, 4, 1, TF, 4, 1)], dict(lost="4_b")), ("assassinate", "4_a", "endor", "imp_freighterheavy_tier4", of(TI, 4, 1, TA, 4, 1, TG, 4, 1), False, dict(then="4_c")),
            ("rescue", "4_b", "endor", "reb_spy_yt1300_tier4", [], [of(TI, 4, 2), of(TI, 4, 2)]), ("battle", "4_c", "endor", of(X, 4, 4), of("imp_decimator", 4, 1, TI, 4, 4, TA, 4, 1))])]),
    dict(npc=47244640647, after=47244640383, name="General Ufwol", tier=4, side="rebel", line="tatooine_rebel", assignments=[
        ("shd_mission_reward_rebel_taim_military_grade", [
            ("battle", "1", "dathomir", of(X, 4, 4), of(TI, 4, 4, TA, 4, 1, TG, 4, 1), dict(lost="1_b")), ("assassinate", "1_a", "dathomir", "imp_tie_aggressor_tier4", of(TI, 4, 1, TF, 4, 2), False, dict(then="")), ("patrol", "1_b", "dathomir"),
            ("ambush", "1_c", "dathomir", of(TI, 4, 4))]),
        ("ddi_mission_reward_rebel_novaldex_low_latency", [
            ("recovery", "2", "dathomir", "imp_tie_oppressor_tier4", of(TF, 4, 3, TI, 4, 1), [of(TA, 4, 1)], dict(lost="2_b")), ("delivery", "2_a", "dathomir", "reb_spy_yt1300_tier4", "reb_awing_tier4", [of(TF, 4, 3), of(TF, 4, 3)], dict(to="yavin4", then="")),
            ("survival", "2_b", "dathomir", [of(TF, 4, 3), of(TI, 4, 3)], 300)]),
        ("bst_mission_reward_rebel_qualdex_halcyon", [
            ("battle", "3", "endor", of(X, 4, 4), of(TF, 4, 2, TA, 4, 1, TI, 4, 4), dict(lost="3_b")), ("assassinate", "3_a", "endor", "imp_lambda_shuttle_tier4", of(TF, 4, 3, TA, 4, 1), False, dict(then="")),
            ("assassinate", "3_b", "endor", "imp_tie_oppressor_tier4", of(TB, 4, 3), False)]),
        ("wpn_mission_reward_rebel_incom_tricannon", [
            ("assassinate", "4", "endor", "imp_decimator_tier4", of(TF, 4, 4), False, dict(lost="4_b")), ("survival", "4_a", "endor", [of(TF, 4, 2), of(TO, 4, 1, TF, 4, 1), of(TB, 4, 2), of(TI, 4, 2), of(TI, 4, 3)], 420, dict(then="")),
            ("battle", "4_b", "dathomir", of(X, 4, 4), of("imp_decimator", 3, 1, TI, 4, 1, TF, 4, 3, TG, 4, 1))])]),
    dict(npc=47513085639, after=47244640379, name="Brother Extok Evin", tier=4, side="rebel", line="naboo_rebel", assignments=[
        ("shd_mission_reward_rebel_taim_military_grade", [
            ("survival", "1", "endor", [of(TF, 4, 2), of(TI, 4, 2), of(TB, 4, 2), of(TI, 4, 3)], 300, dict(lost="1_b")), ("assassinate", "1_a", "endor", "tieadvanced_inquisitor_tier4", of("tieinterceptor_inquisitor", 4, 3), False, dict(then="")),
            ("escort", "1_b", "endor", "reb_freightermedium_tier4", [of(TF, 4, 2), of(TI, 4, 2), of(TI, 4, 2)])]),
        ("ddi_mission_reward_rebel_novaldex_low_latency", [
            ("assassinate", "2", "yavin4", "tieadvanced_inquisitor_tier4", of("tieinterceptor_inquisitor", 4, 4), False, dict(lost="2_b")), ("battle", "2_a", "yavin4", of(X, 4, 4), of(TO, 4, 1, TI, 4, 4), dict(then="")),
            ("ambush", "2_b", "yavin4", of("tieinterceptor_inquisitor", 4, 4)), ("assassinate", "2_c", "dathomir", "tieadvanced_inquisitor_tier4", of("tieinterceptor_inquisitor", 4, 2), False)]),
        ("bst_mission_reward_rebel_qualdex_halcyon", [
            ("rescue", "3", "dathomir", "reb_ykl37r_tier3", [], [of(TI, 4, 2), of(TI, 4, 2)], dict(lost="3_b")), ("assassinate", "3_a", "dathomir", "tieadvanced_inquisitor_tier4", of("tieinterceptor_inquisitor", 4, 3), False, dict(then="")),
            ("bring", "3_b", "dathomir", "reb_transport_tier4", [of(TI, 4, 2), of(TI, 4, 3)])]),
        ("wpn_mission_reward_rebel_incom_tricannon", [
            ("battle", "4", "dathomir", of(X, 4, 4, B, 4, 1), of("imp_imperial_gunboat", 4, 1, "tieinterceptor_inquisitor", 4, 3, TF, 4, 3), dict(lost="4_b")), ("battle", "4_a", "dathomir", of(Y, 4, 3), of(TI, 4, 3, TA, 4, 1), dict(then="")),
            ("survival", "4_b", "dathomir", [of(TF, 4, 2), of(TI, 4, 2), of(TI, 4, 3)], 300)])]),
    dict(npc=47244640375, after=47244640423, name="Insurgent", tier=4, side="imperial", line="corellia_imperial", assignments=[
        ("wpn_mission_reward_imperial_sds_boltdriver", [
            ("patrol", "1", "dantooine"), ("inspect", "1_a", "dantooine", "velocity_merc_captain_tier4", [], "corellia_imperial_tier4_inspect1"),
            ("survival", "1_b", "dantooine", [of(LANCER, 4, 2), of("velocity_heartdagger", 4, 1), of(BROADAXE, 4, 3), of(RAPIER, 4, 1, BROADAXE, 4, 1, LANCER, 4, 1), of(RAPIER, 4, 2, BROADAXE, 4, 1)], 420)]),
        ("shd_mission_reward_imperial_cygnus_holoscreen", [
            ("recovery", "2", "dantooine", "deserted_freighter_tier4", [], [of(BROADAXE, 4, 1), of(BROADAXE, 4, 2)]), ("inspect", "2_a", "dantooine", "velocity_merc_group_leader_tier5", [], "corellia_imperial_tier4_inspect2"),
            ("bring", "2_b", "dantooine", "imp_lambda_shuttle_tier4", [of(BROADAXE, 4, 3), of(BROADAXE, 4, 2, LANCER, 4, 1)])]),
        ("arm_mission_reward_imperial_rss_special_durasteel", [
            ("escort", "3", "dathomir", "imperial_drop_ship_tier4", [of(BROADAXE, 4, 1, LANCER, 4, 1), of(BROADAXE, 4, 2, LANCER, 4, 1)]), ("rescue", "3_a", "dathomir", "imperial_drop_ship_tier4", [], [of(LANCER, 4, 1), of(LANCER, 4, 2)]), ("patrol", "3_b", "dathomir"),
            ("inspect", "3_c", "dathomir", "velocity_commander_tier4", [], "corellia_imperial_tier4_inspect3")]),
        ("rct_mission_reward_imperial_rss_advanced_military", [
            ("assassinate", "4", "dathomir", "naja_bertolo_tier5", of(BROADAXE, 4, 3, LANCER, 4, 2), True), ("recovery", "4_a", "dathomir", "velocity_smuggler_tier4", of(LANCER, 4, 2, RAPIER, 4, 1), [of(LANCER, 4, 2)]), ("ambush", "4_b", "dathomir", of(BROADAXE, 4, 4)),
            ("battle", "4_c", "dathomir", of("imp_tie_interceptor", 4, 5), of("tiberus_anderlock", 5, 1, BROADAXE, 4, 3, LANCER, 4, 3)), ("assassinate", "4_d", "dathomir", "onli_shien_tier5", of(BROADAXE, 4, 2, LANCER, 4, 1, RAPIER, 4, 1), True)])]),
    dict(npc=47244640489, after=47244641581, name="Grand Inquisitor Ja'ce Yiaso", tier=4, side="imperial", line="naboo_imperial", assignments=[
        ("wpn_mission_reward_imperial_sds_boltdriver", [
            ("patrol", "1", "dathomir"), ("inspect", "1_a", "dathomir", "crystal_smuggler_yt1300_tier4", [], "glowing_crystals"), ("ambush", "1_b", "dathomir", of(PULSAR, 4, 4)), ("bring", "1_c", "dathomir", "imp_lambda_shuttle_tier4", [of(PULSAR, 4, 2), of(QUASAR, 4, 2)])]),
        ("shd_mission_reward_imperial_cygnus_holoscreen", [
            ("recovery", "2", "dathomir", "crystal_smuggler_heavy_tier4", of(PULSAR, 4, 2), [of(PULSAR, 4, 2), of(QUASAR, 4, 2)]), ("rescue", "2_a", "dathomir", "imp_lambda_recon_tier4", [], [of(PULSAR, 4, 2), of(PULSAR, 4, 2)]), ("ambush", "2_b", "naboo", of(PULSAR, 4, 4)),
            ("recovery", "2_c", "dathomir", "coynite_merc_neutron_tier5", [], [of(PULSAR, 4, 2), of(QUASAR, 4, 2)])]),
        ("arm_mission_reward_imperial_rss_special_durasteel", [
            ("survival", "3", "dathomir", [of(PULSAR, 4, 2), of(QUASAR, 4, 2), of(PULSAR, 4, 3), of(QUASAR, 4, 2, PULSAR, 4, 1)], 360), ("bring", "3_a", "dathomir", "imp_lambda_shuttle_tier4", [of(PULSAR, 4, 2), of(QUASAR, 4, 2)]),
            ("assassinate", "3_b", "dathomir", "coynite_mothership_tier4", of(PULSAR, 4, 3, QUASAR, 4, 1), True)]),
        ("rct_mission_reward_imperial_rss_advanced_military", [
            ("escort", "4", "dathomir", "dathomir_prison_shuttle_tier4", [of(PULSAR, 4, 2), of(QUASAR, 4, 2), of(PULSAR, 4, 3)]), ("recovery", "4_a", "dathomir", "dathomir_prison_break_shuttle_tier4", of(PULSAR, 4, 1), [of(PULSAR, 4, 2), of(QUASAR, 4, 1)]),
            ("assassinate", "4_b", "dathomir", "dathomir_prison_break_shuttle_tier4", of(PULSAR, 4, 2), False), ("assassinate", "4_c", "dathomir", "dathomir_prison_break_shuttle_tier4", of(PULSAR, 4, 1, QUASAR, 4, 2), False),
            ("battle", "4_d", "dathomir", of("imp_tie_interceptor", 4, 5), of("coynite_coynfury", 4, 1, PULSAR, 4, 4, QUASAR, 4, 2))])]),
    dict(npc=47244640387, after=47244641587, name="Admiral Kilnstrider", tier=4, side="imperial", line="tatooine_imperial", assignments=[
        ("wpn_mission_reward_imperial_sds_boltdriver", [
            ("patrol", "1", "endor"), ("ambush", "1_a", "endor", of(A, 4, 3)), ("battle", "1_b", "endor", of("imp_tie_interceptor", 4, 3, "imp_tie_oppressor", 4, 1, "imp_decimator", 4, 1), of(Y, 4, 3, X, 4, 3, NOVA, 4, 1)),
            ("inspect", "1_c", "endor", "rebel_endscout_tier4", [], "sector_recon_data"), ("bring", "1_d", "endor", "imp_lambda_shuttle_tier4", [of(A, 4, 2), of(X, 4, 2)])]),
        ("shd_mission_reward_imperial_cygnus_holoscreen", [
            ("recovery", "2", "endor", "bothan_spynet_shuttle_tier4", of("bothan_spynet_fighter", 4, 3), [of(X, 4, 1), of(X, 4, 2)]), ("recovery", "2_a", "endor", "bothan_spynet_shuttle_tier4", of("bothan_spynet_fighter", 4, 3), [of(A, 4, 1), of(A, 4, 2)]),
            ("delivery", "2_b", "endor", "imp_freightermedium_tier4", "imp_transport_tier4", [of(X, 4, 2, Y, 4, 1), of(X, 4, 3)]), ("bring", "2_c", "endor", "imp_transport_tier4", [of(X, 4, 2, Y, 4, 1), of(X, 4, 1, B, 4, 1)])]),
        ("arm_mission_reward_imperial_rss_special_durasteel", [
            ("escort", "3", "endor", "imp_lambda_inquisitor_shuttle_tier4", [of(A, 4, 3), of(X, 4, 2), of(Y, 4, 1, X, 4, 1), of(A, 4, 2)]), ("rescue", "3_a", "endor", "imp_lambda_inquisitor_shuttle_tier4", [], [of(X, 4, 1), of(X, 4, 2)]),
            ("battle", "3_b", "endor", of("imp_tie_interceptor", 4, 5, "imp_imperial_gunboat", 4, 1), of(B, 4, 1, X, 4, 3, A, 4, 2, "reb_gunboat", 4, 1))]),
        ("rct_mission_reward_imperial_rss_advanced_military", [
            ("assassinate", "4", "dantooine", "bothan_spynet_shuttle_tier4", of("bothan_spynet_fighter", 4, 3), True), ("assassinate", "4_a", "dantooine", "bothan_spynet_shuttle_tier4", of("bothan_spynet_fighter", 4, 4), True),
            ("recovery", "4_b", "dantooine", "bothan_spynet_shuttle_tier4", of("bothan_spynet_fighter", 4, 3), [of(X, 4, 1), of(X, 4, 2)]), ("assassinate", "4_c", "dantooine", "rebel_command_vessel_tier4", of(NOVA, 3, 1, X, 4, 2, B, 3, 2), False)])]),
    dict(npc=47244641591, after=47244640405, name="Adwan Turoldine", tier=4, side="privateer", line="corellia_privateer", assignments=[
        ("bst_mission_reward_neutral_mandal_q_series", [
            ("patrol", "1a", "dantooine"), ("assassinate", "1b", "dantooine", "blacksun_transport_tier4", of(SUN, 4, 4), True), ("ambush", "1c", "dantooine", of(SUN, 4, 2, MARAUDER, 4, 2))]),
        ("wpn_mission_reward_neutral_borstel_disruptor", [
            ("assassinate", "2a", "dathomir", "hidden_daggers_executioner_tier4", of("hidden_daggers_killer", 4, 3), False), ("escort", "2b", "dathomir", "rsf_prison_ship_tier4", [of("hidden_daggers_killer", 4, 2), of("hidden_daggers_slayer", 4, 2), of("hidden_daggers_slayer", 4, 2)])]),
        ("shd_mission_reward_neutral_armek_plasma_web", [
            ("battle", "3a", "dantooine", of("corsec_interdiction_craft", 4, 2, "corsec_fighter", 4, 3), of(SUN, 4, 4, SUNBOMBER, 4, 2)), ("assassinate", "3b", "dantooine", "blacksun_vehement_tier5", of(SUN, 4, 3), False, dict(then="3c_win", lost="3c_lose")),
            ("battle", "3c_win", "dantooine", of("corsec_interdiction_craft", 4, 2, "corsec_fighter", 4, 3), of(SUN, 4, 3, VEHEMENT, 4, 2), dict(then="")), ("battle", "3c_lose", "dantooine", of("corsec_interdiction_craft", 4, 2, "corsec_fighter", 4, 3), of(SUN, 4, 3, VEHEMENT, 4, 3))]),
        ("eng_mission_reward_neutral_haor_chall_military", [
            ("assassinate", "4a", "dathomir", "hidden_daggers_nebula_stalker_tier4", of("hidden_daggers_slayer", 4, 3), False), ("assassinate", "4b", "dathomir", "hidden_daggers_executioner_tier4", of("hidden_daggers_enforcer", 4, 3), False),
            ("ambush", "4c", "dathomir", of("hidden_daggers_killer", 4, 2, "hidden_daggers_slayer", 4, 2)), ("assassinate", "4d", "dathomir", "hidden_daggers_eliminator_tier5", of("hidden_daggers_slayer", 4, 2, "hidden_daggers_enforcer", 4, 1), True)])]),
    dict(npc=47244640385, after=47244640859, name="Nirame Sakute", tier=4, side="privateer", line="tatooine_privateer", assignments=[
        ("bst_mission_reward_neutral_mandal_q_series", [
            ("delivery", "1a", "lok", "nym_freighterlight_tier4", "hutt_transport_tier4", [of("corsec_fighter", 4, 2), of("corsec_interdiction_craft", 4, 2)], dict(to="dantooine")),
            ("bring", "1b", "dantooine", "hutt_transport_tier4", [of("corsec_interdiction_craft", 4, 2), of("corsec_fighter", 4, 2), of("corsec_gunship", 4, 1)])]),
        ("wpn_mission_reward_neutral_borstel_disruptor", [
            ("recovery", "2a", "dantooine", "imp_freighterheavy_tier4", of(TF, 4, 3), [of(TF, 4, 2), of(TF, 4, 2)]), ("recovery", "2b", "dantooine", "imp_lambda_shuttle_tier4", [], [of(TF, 4, 2), of("imp_decimator", 4, 1)]),
            ("survival", "2c", "dantooine", [of(TF, 4, 2), of("imp_imperial_gunboat", 4, 1)], 180)]),
        ("shd_mission_reward_neutral_armek_plasma_web", [
            ("inspect", "3a", "dantooine", "valarian_gunship_inspect_tier4", of("valarian_gunship", 3, 2), "freight_plans"), ("assassinate", "3b", "tatooine", "valarian_gunship_tier5", of("valarian_gunship", 4, 3), True), ("ambush", "3c_sa", "tatooine", of("valarian_gunship", 5, 1)),
            ("recovery", "3c", "endor", "valarian_freighterlight_mining_tier4", of("valarian_bomber", 4, 1), [of("valarian_gunship", 4, 1), of("valarian_gunship", 4, 1), of("valarian_gunship", 4, 1)])]),
        ("eng_mission_reward_neutral_haor_chall_military", [
            ("assassinate", "4a", "lok", "imp_tie_oppressor_tier5", of(TA, 4, 3), True), ("assassinate", "4b", "lok", "corsec_gunship_tier4", of("corsec_interdiction_craft", 4, 2), True), ("assassinate", "4c", "dantooine", "rsf_ace_tier5", of("rsf_stinger", 4, 3), True)])]),
    dict(npc=47244640637, after=47244640635, name="Diness Imler", tier=4, side="privateer", line="naboo_privateer", assignments=[
        ("bst_mission_reward_neutral_mandal_q_series", [
            ("escort", "1a", "endor", "rsf_scanner_tier4", [of(AGGRESSOR, 4, 2), of(AGGRESSOR, 4, 2)]), ("escort", "1b", "endor", "imp_lambda_shuttle_tier4", [of(A, 4, 2), of(X, 4, 2), of(A, 4, 2)])]),
        ("wpn_mission_reward_neutral_borstel_disruptor", [
            ("inspect", "2a", "endor", "mining_freighterheavy_tier4", [], "industrial_cargo"), ("ambush", "2b", "endor", of(VEHEMENT, 4, 3)), ("patrol", "2c", "endor"), ("ambush", "2d", "endor", of(SUN, 4, 4))]),
        ("shd_mission_reward_neutral_armek_plasma_web", [
            ("delivery", "3a", "yavin4", "imp_freighterheavy_tier4", "imp_transport_tier4", [of(A, 4, 2), of(A, 4, 3)]), ("patrol", "3b", "yavin4"),
            ("survival", "3c", "yavin4", [of(MARAUDER, 4, 2), of(MARAUDER, 4, 2), of(SUN, 4, 3), of(VEHEMENT, 4, 2), of(SUN, 4, 1, SUN, 5, 1)], 420)]),
        ("eng_mission_reward_neutral_haor_chall_military", [
            ("battle", "4a", "yavin4", of("rsf_rawl", 4, 2, "rsf_hunter", 4, 2, "rsf_stinger", 4, 1), of(MARAUDER, 4, 3, VEHEMENT, 4, 2, AGGRESSOR, 4, 1)), ("escort", "4b", "yavin4", "rsf_scanner_tier4", [of(SUN, 4, 2), of(SUN, 5, 1), of(AGGRESSOR, 5, 1, VEHEMENT, 4, 1)], dict(then="4c_win", lost="4c_lose")),
            ("battle", "4c_win", "yavin4", of("rsf_rawl", 4, 1, "rsf_hunter", 4, 2, "rsf_stinger", 4, 2, "rsf_ace", 5, 2), of("blacksun_gunship", 4, 1, SUNBOMBER, 4, 1, AGGRESSOR, 4, 1, VEHEMENT, 4, 2, MARAUDER, 4, 2), dict(then="")),
            ("battle", "4c_lose", "yavin4", of("rsf_rawl", 4, 1, "rsf_hunter", 4, 2, "rsf_stinger", 4, 2, "rsf_ace", 5, 1), of("blacksun_gunship", 4, 1, SUNBOMBER, 4, 2, AGGRESSOR, 4, 1, VEHEMENT, 4, 2, MARAUDER, 4, 2))])]),
]

CREDITS, FACTION, EXPERIENCE = {3: 25000, 4: 10000}, {3: 100, 4: 150}, {3: 15000, 4: 40000}
FIRST_QUEST = 12200     # quest_definitions.quest_id
PART_LEVEL = {3: 6, 4: 8}
KINDS = dict(second.KINDS, rct="reactor", eng="engine", cap="capacitor")
OTHER_KINDS = {"wpn_mission_reward_neutral_borstel_disruptor": "disruptor"}


class Course:
    """Where the parts of an assignment are: each begins about where the one before has ended, and turns to another side of the station."""

    def __init__(self, folder, turn, lift):
        self.folder, self.turn, self.lift, self.places = folder, turn, lift, {}

    def __call__(self, space, part):
        at = self.places.setdefault(space, first.Places(self.folder, space))
        side = self.turn * (1 if part % 2 == 0 else -1)

        def place(a, b, c):
            return at(a, b * side, c + self.lift + 120 * part)

        return place


def collect(folder):
    fleet, book, items, parts = Fleet(), first.Missions(folder), second.types(), []
    named = {}
    for n, t in enumerate(TRAINERS):
        for i, (part, chain) in enumerate(t["assignments"]):
            course = Course(folder, 1 if (n + i) % 2 else -1, 320 * (i - 1))
            chain = [(m[:-1], m[-1]) if isinstance(m[-1], dict) else (m, {}) for m in chain]
            kinds = {"ambush": "destroy_surpriseattack", "bring": "delivery_no_pickup", "battle": "space_battle"}
            path = {m[1]: "%s/%s_tier%d_%s" % (kinds.get(m[0], m[0]), t["line"], t["tier"], m[1]) for m, _ in chain}
            beginning = None
            for j, ((kind, name, space, *what), more) in enumerate(chain):
                place = course(space, j)
                follows = more.get("then", chain[j + 1][0][1] if j + 1 < len(chain) else "")
                then, again = path[follows] if follows else "", path[more["lost"]] if "lost" in more else path[name]
                goal, attackers, pause, prey, points, there, cargo, seconds, to = 0, 2, 30, (), (), [], "", 0, ""
                foes = lambda waves: [(w + 1, "attacker", fleet.foe(k), c) for w, wave in enumerate(waves) for k, c in wave]
                guards = lambda wave, number: [(number, "guard", fleet.foe(k), c) for k, c in wave]
                if kind == "escort":
                    ship, waves = what
                    points = [place(2200, -2600, 200), place(3700, -900, 0), place(3700, 1500, -300), place(1900, 2900, 100)]
                    there = [(0, "ward", fleet.friend(ship), 1)] + foes(waves)
                elif kind == "rescue":
                    ship, others, waves = what
                    points = [place(2700, -1900, 0), place(3900, -200, 200), place(3300, 2100, -200), place(1700, 3300, 0)]
                    there = [(0, "ward", fleet.friend(ship), 1)] + guards(others, 0) + foes(waves)
                elif kind == "patrol":
                    points = [place(1800, -900, 300), place(3000, 900, -200), place(2200, 2900, 300), place(700, 2200, -300)]
                elif kind == "ambush":
                    there = foes([what[0]])
                elif kind == "inspect":
                    ship, others, cargo = what
                    goal, points = 1, [place(2800, 1800, 300), place(4200, 200, 0), place(3600, -2200, -200)]
                    there = [(1, "target", fleet.foe(ship), 1)] + guards(others, 1)
                elif kind == "survival":
                    waves, seconds = what
                    pause, points, there = 20, [place(3000, 1200, 200)], foes(waves)
                elif kind == "recovery":
                    ship, others, waves = what
                    seconds, points = 25, [place(3200, 2000, 400), place(4500, -200, 0), place(3800, -2600, 300), place(1700, -3600, -200)]
                    there = [(0, "target", fleet.foe(ship), 1)] + guards(others, 0) + foes(waves)
                elif kind == "assassinate":
                    ship, others, whole = what
                    goal, points = int(whole), [place(3300, 1800, 500), place(4600, -300, 0), place(4000, -2800, 400), place(1800, -4200, -200), place(3600, -5600, 0)]
                    there = [(1, "target", fleet.foe(ship), 1)] + guards(others, 1)
                elif kind == "destroy":
                    ship, goal, places = what
                    kit = fleet.foe(ship)
                    pause, prey, points = 60, (kit, ship), [place(2400, 1800, 0), place(2600, -2200, 300), place(3900, 300, -200)][:places]
                    there = [(w + 1, "attacker", kit, 2) for w in range(places)]
                elif kind == "delivery":
                    pick, brings, waves = what
                    to = first.ZONES[more["to"]][1] if "to" in more else ""
                    points = [place(2300, 1500, 200), (course(more["to"], j) if to else place)(3800, -1900, -200)]
                    there = [(1, "ward", fleet.friend(pick), 1), (2, "ward", fleet.friend(brings), 1)] + foes(waves)
                elif kind == "bring":
                    ship, waves = what
                    points, there = [place(3900, -1700, 200)], [(2, "ward", fleet.friend(ship), 1)] + foes(waves)
                elif kind == "battle":
                    friends, enemies = what
                    points = [place(3000, 1000, 100), place(4600, 1900, 100)]
                    there = [(1, "ward", fleet.ally(k), c) for k, c in friends] + foes([enemies])
                there = [(w, role, kit, sum(x[3] for x in there if x[:3] == (w, role, kit))) for w, role, kit in dict.fromkeys(x[:3] for x in there)]
                kind, name = path[name].split("/")
                begins = book.mission(first.ZONES[space][1], kind, name, then, again, goal, attackers, pause, prey, points, there, (cargo, seconds, to))
                beginning = beginning or begins
            tier = t["tier"]
            brings = [("credits", "", 0, 0, CREDITS[tier], 0, 0), ("experience", "space_combat_general", 0, 0, EXPERIENCE[tier], 0, 0)]
            if t["side"] != "privateer":
                brings.append(("faction", t["side"], 0, 0, FACTION[tier], 0, 0))
            brings.append(("item", "", 26, items[part], 1, 0, 0))
            named[items[part]] = (OTHER_KINDS.get(part, KINDS[part[:3]]), PART_LEVEL[tier])
            how, skills = "asks" if TALKS[t["line"], tier]["missions"][i][5] else "tells", i if tier == 3 else i + 1
            book.assignment(t["npc"], i + 1, "pilot/%s_%s_%d" % (t["line"], {3: "third", 4: "fourth"}[tier], i + 1), beginning, how, brings, (skills,))
    return fleet, book, named


def ships(folder):
    print("""-- The ships of the third and fourth trainers' missions (docs/SPACE.md, "Missions"): the client has their names, what they are worth is reconstructed. They are only where a mission
-- calls them. Written by tools/reference/pilot_later_sql.py: edit that, not this.
--
-- Needs migrations 301, 310 and 320. Safe to run twice.
USE swganh;
""")
    first.write_ships(folder, collect(folder)[0].ships)


def missions(folder):
    _, book, named = collect(folder)
    print("""-- The missions of the pilots' third and fourth trainers (docs/SPACE.md, "Missions"). Written by tools/reference/pilot_later_sql.py: edit that, not this. The missions, their order and their
-- texts are the client's; who gives them, whom one meets and what they bring is as the SWG wiki has it, with fewer ships; places, times and experience are reconstructed.
--
-- Needs migrations 321 and 331. Safe to run twice.
USE swganh;

ALTER TABLE space_missions
  MODIFY COLUMN kind ENUM('patrol','ambush','destroy','escort','assassinate','inspect','recovery','survival','delivery','bring','rescue','battle','destroyduty','escortduty','recoveryduty','rescueduty') NOT NULL,
  ADD COLUMN IF NOT EXISTS to_zone VARCHAR(32) NOT NULL DEFAULT '' COMMENT 'delivery: the system where it ends, if that is another one';
""")
    book.write(FIRST_QUEST, ("cargo", "seconds", "to_zone"), ("skills",))
    rows = " UNION ALL SELECT ".join("%d, %s, %d" % (n, text(k), level) for n, (k, level) in sorted(named.items()))
    print("""-- The ship parts are as good as the best of their level that are found.
INSERT INTO item_family_attribute_defaults (family_id, item_type_id, attribute_id, attribute_value, attribute_order, attribute_type)
  SELECT 26, p.item, a.id, CAST(ROUND(v.most, 2) AS CHAR), 10, 0
    FROM (SELECT 0 AS item, '' AS kind, 0 AS level UNION ALL SELECT %s) p
    JOIN ship_found_values v ON (v.level = p.level AND v.kind = p.kind) JOIN attributes a ON (a.name = v.attribute)
  ON DUPLICATE KEY UPDATE attribute_value = VALUES(attribute_value);""" % rows)



#=========================
# what the trainers say
#=========================

# As TALKS in pilot_second_sql.py, but 'learn' has one word for all four skills, and nobody gives things that don't fit. By line and tier.
TALKS = {
    ("corellia_rebel", 3): dict(greet="c75a413", ask="a114fef2", welcome="2168be5a", no="9d1fa2a2", bye="f01922ee", other="853538e8", busy="a54fd6b7", given="98dbd811", missions=[
        ("a2f4d2bd", "eaf68b63", "88dd0a6e", "c1d821eb", None, "2370b50f", "5d8e37f3", "d40f6011"),
        ("6e641199", "5a2f7b49", "6c04c8a5", "8bf9d94d", None, "2370b50f", "9ce7f436", "a20d4e92"),
        ("2cf76f20", "41072d99", "7e4588fd", "9b43a7ee", None, "2370b50f", "74ea771e", "85bda55d"),
        ("94dbd157", "31a0221f", "4a2c18a8", "8f422d5c", None, "2370b50f", "5d8e37f3", "6100696")],
        learn=("620547d7", "da836e9e", ["89f4d28f", "a70b470e", "2d6808ba", "c28a300f"], "da65a262"), idle="e07a3d4a", move=("11fa74eb", None, "346f07d4")),
    ("tatooine_rebel", 3): dict(greet="6f921f12", ask="783af10a", welcome="be9caae0", no="b40f340", bye="329414b2", other="337aea88", busy="5a66cd79", given="67c8f113", missions=[
        ("341568b3", "6a45ad00", "459dafe4", "9173548c", ("25e98647", "189648be"), "41a00423", "4ffa3018", "8bd6bf55"),
        ("315ecc88", "52d4385d", "a8e0243a", "87d7e908", ("658f174d", "e3d61563"), "8539c0c6", "89dfa4de", "ab085367"),
        ("d1ec36f0", "5bd69df6", "404b8a10", "90377ed4", ("f6cd86be", "4d74f4db"), "fa6e2383", "5f46c092", "e24417b"),
        ("d35a8803", "76340c2f", "7b3fb40b", "9173548c", ("4291c3cf", "23c7ed04"), "1061c440", "eba35f17", "db13b2d9")],
        learn=("f72b6d44", "f72b6d44", ["c43eb58", "9b989e16", "3a9f883c", "473d09d8"], "738d24fd"), idle="aa4f6738", move=("d72cbbfa", None, "9c91459e")),
    ("naboo_rebel", 3): dict(greet="a285e391", ask="ceaea132", welcome="aacbf366", no="cdcbf519", bye="3e7fb8a3", other="8a226979", busy="44fd681b", given="c9f02e02", missions=[
        ("3f107c3c", "7d043357", "a63013e4", "d561a496", ("cd53d6a8", "e2e9a78f"), None, "2f1094c2", "3f38ab04"),
        ("9a2a8f72", "119da2e0", "2600dae8", "d55f2579", ("e5e9b349", "f845f64a"), None, "55d6f6", "8287425f"),
        ("e5e9b349", "da08554e", "aa11d5d2", "6a273da9", ("6bdcb65c", "68355d90"), None, "2c1e1068", "b70082a7"),
        ("d41d97bf", "5bd69df6", "8cf5321", "fc9a12c0", ("93c9d623", "bc7aea36"), None, "841654d2", "cbc2d68c")],
        learn=("f8438ea7", "6dea91bd", ["879249ea", "a436613b", "e6be1367", "ccecab6a"], "5a7254ca"), idle="5beffaeb", move=("991a471c", ("9ac7f904", "ab272dee"), "21aa6c60")),
    ("corellia_imperial", 3): dict(greet="1c0f4063", ask="d547e29b", welcome="18509eaa", no=None, bye=None, other="9be798dc", busy="2e69b8ed", given="e3bbe83c", missions=[
        ("ecfe85ae", "7af5dab4", "daab08d3", "5eb7a1e3", None, None, "a6944d2", "799d2952"),
        ("fdda16c7", "12c769cf", "1bf62740", "cd445db2", ("7c05dd60", "22f895e3"), "dd4ea40c", "84bc2cb6", "3af86b40"),
        ("424f249d", "d0f9703", "85e02cc1", "5eb7a1e3", ("d1e44f54", "66ebf9d3"), "d3306841", "a5d90aff", "14060a1c"),
        ("27e5eff7", "c9015929", "36900273", "5eb7a1e3", ("cd445db2", "271e95b3"), "bd1d7bf2", "b779a3", "daaff7a")],
        learn=("1dab174a", "1dab174a", ["adc23ed9", "77f35957", "3f4fdcbd", "2dd8b42"], "84ce496b"), idle="9d2d47d4", move=("91cf92a7", ("9b5a6b23", "c18b617e"), "7bcc420b")),
    ("naboo_imperial", 3): dict(greet="5d47c3ad", ask="8367fc83", welcome="7e0ef42a", no=None, bye=None, other="f3a00a53", busy="5a9c71e2", given="b8302127", missions=[
        ("51edad38", "13b747b7", "1bf6b48e", "180340a", ("3c31fee3", "d3f5b32c"), "e90f4f67", "b6e7132e", "4b5066f2"),
        ("4c5e3fb9", "b981d334", "a0c5cad7", "180340a", ("7904d29b", "8fdf2b5d"), "89772a9c", "b6e7132e", "138af3f9"),
        ("39dfc6b4", "5188aced", "697ba4d3", "180340a", ("22515365", "68aa150c"), "a7addb41", "bd61dda4", "596a67f0"),
        ("98ee25e0", "33c41dc", "e1a23a44", "d8f69fec", ("a8d5c2b9", "b374861b"), "5df75ba2", "b6e7132e", "2fd0e3dd")],
        learn=("14c5b74e", "e331634e", ["40cda759", "a9aeb386", "ef7a2df5", "473d09d8"], "8fbd0301"), idle="c9911c0f", move=("f5039ccf", None, "b41ba13c")),
    ("tatooine_imperial", 3): dict(greet="5e3cc3ae", ask="386b16a5", welcome="aad92c11", no="8df560dd", bye="2e0a96f8", other="43b48713", busy="89af090b", given="6b9765c5", missions=[
        ("8ff025a4", "b16490f1", "5c298649", "a835651f", ("b3001b77", "b8fba9bb"), "cc9d8558", "2bdc8841", "cb3f07d5"),
        ("2800345f", "3898a3b8", "4ac29222", "d25510d5", ("bf67c417", "524d9247"), "c3a1b3b3", "51f13870", "a7d9a14d"),
        ("1efa28ce", "37f05ce8", "be28f7e0", "d760b1fe", ("3c1eecb4", "c3fac79d"), "463a0835", "7eeba249", "162e1268"),
        ("84affc75", "44bd3318", "1cbb3be8", "a835651f", None, "3e08af61", "2bdc8841", "299e29d5")],
        learn=("c4b21396", "c4b21396", ["40cda759", "a9aeb386", "ef7a2df5", "473d09d8"], "645af1cb"), idle="1bc2db0c", move=("a5f19408", None, "b5094e65")),
    ("corellia_privateer", 3): dict(greet="61e91afa", ask="8335bee5", welcome="9f123cf0", no=None, bye=None, other="b26e36ad", busy="aca5b8fe", given="dde9d959", missions=[
        ("73d80fb", "1cab7ef2", "3675602", "cd445db2", ("9143af03", "3dda8c36"), "9af2e537", "657871b9", "9c4357e6"),
        ("7c722941", "faab88c", "5991827d", "cd445db2", None, "c0786e56", "785dc9dc", "cc075a69"),
        ("71b6239a", "a6198527", "423a90e7", "cd445db2", None, "191d4365", "191e8e9e", "80c0a2c4"),
        ("9aac04b2", "2313ac9e", "66691f62", "cd445db2", ("d4c80032", "7aa63d3c"), "97c1c260", "89196a3b", "f9b4dab6")],
        learn=("36f54748", "36f54748", ["3b154409", "44a12a06", "25c1d490", "88451b48"], "fc33d4d3"), idle="c816ccac", move=("4d0823a4", None, "15be2c5c")),
    ("tatooine_privateer", 3): dict(greet="38d9a05a", ask="615d980b", welcome="f5f8f818", no="40a19463", bye="40d4f979", other="a2c78f81", busy="25ba96cd", given="f2593c16", missions=[
        ("98504882", "a042a4cf", "505c7932", "63684ac5", None, "be822621", "afa084aa", "ea4e584a"),
        ("7943df8d", "1b6a5a1c", "5ba23093", "63684ac5", ("edd73236", "221dc44d"), "bc7d4c35", "581da545", "ed7786ee"),
        ("3b45cd54", "651adfc1", "cb13d341", "63684ac5", ("72318c63", "3c1e7fc0"), "f390de3b", "e2b3bd3d", "2795978a"),
        ("99b1ec0", "dd19988e", "83c2b64", "63684ac5", ("272a2246", "65ef9330"), "82751e5b", "cc1cb635", "1360f736")],
        learn=("3f262d6b", "3f262d6b", ["c634ffcd", "a9aeb386", "523a54d5", "473d09d8"], "e413d452"), idle="999144d9", move=("4c6b6df2", None, "b3b64ad2")),
    ("naboo_privateer", 3): dict(greet="4ad40b9b", ask="a6f174c", welcome="7009d8d", no=None, bye=None, other="843db48d", busy="327eb2d6", given="3fa8b6f1", missions=[
        ("333a7093", "51ca1520", "96924c42", "981c060d", ("692788e8", "46eb0ec8"), "b61d6d4f", "f80d4276", "8de81731"),
        ("70b9cf4c", "3895c4ae", "42d73452", "2b6e8499", None, "41480145", "29a181c", "80a39a22"),
        ("5075e20b", "a41bb8c7", "c4095762", "7478d95d", None, "2b9a70e4", "acc52186", "666cac71"),
        ("47152ac5", "7339c95e", "5ed53186", "a5fe9928", None, "a09da7f1", "f2697794", "ae2d3229")],
        learn=("f765036a", "f765036a", ["aa766bd6", "a70b470e", "da0e8cd0", "c28a300f"], "9b1d2d87"), idle="3b32ba04", move=("4fc6a099", None, "406e1216")),
    ("corellia_rebel", 4): dict(greet="450d7208", ask="8fc8c755", welcome="28d914fc", no="9976a72", bye="9e3df78d", other="84c908b8", busy="4f755af2", given="16e3e795", missions=[
        ("d98a6441", "f35bbdbd", "9f50a13", "647ad2bc", ("f5cc7cf3", "c95dbd1"), "5d976742", "b20c71fe", "e3653d50"),
        ("8b4d636d", "eb1c3d4e", "f3603d67", "2c4789b", None, "7afc40b8", "b20c71fe", "85fbc617"),
        ("f13513cd", "d1be90a9", "ccac6a71", "f50be00f", None, "f87c573", "cb6eb294", "6fdab943"),
        ("e93fce3e", "d1be90a9", "127f2e23", "2c4789b", ("69a739e6", "d8209030"), "81e25d24", "197c8928", "b4e09e44")],
        learn=("8907c99", "8907c99", ["2a5db9a8", "77758001", "6065ab8b", "f819adf9"], "3bfd507c"), idle="a5958aac", move=("b6b4b241", ("bcc6b959", "d74e67f"), "cb25bcd4")),
    ("tatooine_rebel", 4): dict(greet="1ec8846c", ask="8c5f29f4", welcome="36085c51", no="86137261", bye="6d4fe1fb", other="4a4a0211", busy="a86d6540", given="a5b93c4d", missions=[
        ("5471712d", "c127c173", "579532ac", "6425e854", ("43fcfbca", "8574f09"), "1b9a0acd", "d059f8aa", "fb3d31a9"),
        ("2183d62a", "fa396956", "c946f118", "d82b46ba", ("790d22d6", "32b7bf59"), "7b03d343", "987445c9", "6c524e01"),
        ("62fa1f75", "15bf89c7", "d68a9f0a", "bb9e4a63", None, "2f190cf", "1131a10a", "5b998dc7"),
        ("1eed1024", "614d7ac4", "b659eebb", "49e55ca2", None, "bf1cdb65", "a58b9067", "528a2d25")],
        learn=("cb594529", "cb594529", ["efdacfde", "daa1d4f4", "270a2a57", "1e8289a2"], "7dae4367"), idle="a871501f", move=("30a32651", ("1d23eb6a", "e7488f0b"), "e7488f0b")),
    ("naboo_rebel", 4): dict(greet="52ea3d5c", ask="4265144c", welcome="a753d65f", no="290b6cd5", bye="96d9696a", other="8cd97e8b", busy="e59caef0", given="be8a1d81", missions=[
        ("ed0a67e", "61657d0f", "e9c05f6b", "2477938c", None, "41e4adff", "dcc126b1", "85e568"),
        ("a07914ba", "f4640a5b", "d082cea6", "89488f10", ("d1be90a9", "f8a134c0"), "682985ff", "d17adb67", "5d9fd0db"),
        ("ef2200e9", "25dc6fac", "a747531a", "23b92517", ("c8b9717d", "dd76100c"), "4a858e06", "5d4e24a2", "e9e695cf"),
        ("80ecabfc", "14ff5df8", "7294f771", "16d870fe", ("38f1d025", "14192a1b"), "2928468c", "cbb055c6", "cc6fef40")],
        learn=("5dbf1a94", "5dbf1a94", ["f4d84e3", "dbb3b0b0", "d0f87f24", "71d852f5"], "788df6ff"), idle="35065223", move=("75c90fe4", ("fcbee9cd", "de5265b4"), "c9014c96")),
    ("corellia_imperial", 4): dict(greet="6f6fe7c5", ask="4854758d", welcome="2934bbe1", no="b4712f35", bye="2fa1f209", other="83af3aa0", busy="520cdd79", given="d7e41231", missions=[
        ("b3155267", "929e4e42", "74052171", "c4a2f234", ("83a5b2ca", "cf2329c0"), "e705e25f", "dcc126b1", "d460a728"),
        ("707841db", "6af70645", "b2fb027c", "7ef4aae8", ("64a73278", "410ca3d8"), "ea47a197", "dcc126b1", "cbf9f5e7"),
        ("9f2ab4a0", "4349156c", "622b4f74", "c4a2f234", None, "f8880079", "5a23ab6f", "9c7a221c"),
        ("690701a5", "b2f1386a", "9bad275c", "c4a2f234", None, "d7fc6920", "dcc126b1", "94a6034a")],
        learn=("2afc3f27", "2afc3f27", ["c17d1a82", "6560cc1a", "bfe54df0", "588da3c3"], "8ba804b8"), idle="966e7d64", move=("c610ccb7", ("817cf33", "d2794755"), "c610ccb7")),
    ("naboo_imperial", 4): dict(greet="3a3805e3", ask="4854758d", welcome="c181ff30", no="90ce1297", bye="b12a7f6", other="1c3578bb", busy="fcbb92d0", given="c2c13cf7", missions=[
        ("47b7d709", "f7053b89", "c4f0640e", "d908cfb0", ("488aa777", "719f44a"), "9bc48781", "a4b30c88", "dc31882"),
        ("b0feed48", "98332c8e", "1e39a0ae", "bb9e4a63", ("b84f68ab", "81ccdc67"), "5a0327df", "64ce1b1d", "c25d28ef"),
        ("ad56bc53", "438b0dbc", "c13abf66", "e69b471b", None, "bcd45d4", "1cd21b47", "c4f74be1"),
        ("7d9ad22", "6c193c27", "55590e1c", "bb9e4a63", None, "fe2a11f4", "57a5120c", "6145c468")],
        learn=("5dce257f", "5dce257f", ["d8355c02", "96a0374a", "d8efd03b", "7e1308bc"], "cacb4480"), idle="d70698c1", move=("6fb4f06a", ("270e6f7b", "365243f7"), "c28f20f3")),
    ("tatooine_imperial", 4): dict(greet="7f465235", ask="9cc5ad7c", welcome="d1e73984", no=None, bye=None, other="50605b35", busy="a9fb7454", given="86c72612", missions=[
        ("2a973dfa", "adfa15d1", "8f48acff", "4621ec24", None, "783f1d49", "b474959c", "3ec8b347"),
        ("ae9853f8", "b2da1ce2", "83e62040", "96443422", None, "e91413e7", "b474959c", "5066022c"),
        ("66bd8046", "643d24c8", "1c3b8136", "9b43a7ee", ("21b67b7a", "bac59fd8"), "6c642831", "469b88eb", "a4dd5d0d"),
        ("484092bd", "535d53b3", "99e3a272", "5ec3bab9", None, "ebe5a831", "b474959c", "1e20c3ab")],
        learn=("d1e73984", "d1e73984", ["a50d5eb4", "2c2ce09e", "a5d7d28d", "97682588"], "a5182b84"), idle="2a35d2fe", move=("146bc0b9", ("7177c3f2", "dc219a69"), "b78b6139")),
    ("corellia_privateer", 4): dict(greet="be919187", ask="c1ff5062", welcome="3eecd6e9", no="4de5d7c6", bye="351090c2", other="784ca15", busy="d5f02c52", given="1aceb53", missions=[
        ("1faa7ff3", "d1be90a9", "b9f936b3", "80d8485c", ("f69ff117", "1e264713"), "cc4b75d1", "982697df", "6e4a17c"),
        ("e20b6ab5", "2dc3ccb7", "24c9bb66", "80d8485c", ("7bbc6fc1", "bc808f0b"), "c81aa963", "497bdf7a", "7e6d012f"),
        ("da33670a", "e807e589", "475b4478", "80d8485c", None, "8f8ce354", "9696df79", "483d677f"),
        ("ed52d8f6", "979d1baf", "bc0e2727", "80d8485c", None, "f0a6575a", "20ef9c42", "73c89b2b")],
        learn=("db8b8333", "db8b8333", ["2794eddd", "e16cb1fa", "291ab969", "bc944dc4"], "8fb8c9f2"), idle="e796f3ec", move=("631ae8ac", ("72be4afa", "9b4653d9"), "e53904e6")),
    ("tatooine_privateer", 4): dict(greet="717febcb", ask="55671c91", welcome="593a67cd", no="c8046dd", bye="30a9191e", other="324779f6", busy="aeab6bd1", given="9ee65601", missions=[
        ("29b1a1b4", "3f68df7d", "39d3e7a3", "fc7d0eed", ("53de9d8f", "30ea47ea"), "18b41c2f", "dcc126b1", "11eba9b0"),
        ("e2084aee", "877810f1", "a1c0645d", "35a6c533", ("85c8a240", "59fffde8"), "1371de7b", "5c05ecff", "88926265"),
        ("11ed6849", "658f174d", "472841f4", "a30c1a53", None, "1bfa482b", "dcc126b1", "15e60405"),
        ("70597637", "30860224", "6c6479e8", "e79eddec", ("741df7ed", "e9b39b51"), "62b0748", "dcc126b1", "96d69e86")],
        learn=("9a63e564", "9a63e564", ["842279cd", "dbb3b0b0", "ee28691a", "71d852f5"], "ae9a6733"), idle="1a5ce928", move=("303b5f14", ("1c8bddbb", "95b55346"), "b1d60b3e")),
    ("naboo_privateer", 4): dict(greet="9312a850", ask="68441a06", welcome="eaf3e39a", no="fc7e0e7a", bye="e7515ed5", other="aa1834ec", busy="67b2bdc1", given="42d6c3ee", missions=[
        ("44b1cd3c", "d7ffd6a9", "a224e8fe", "c17d2691", None, "bdc28bb4", "9121b74a", "3ff13caa"),
        ("9145ef83", "79387096", "4d02fd15", "c17d2691", ("89aa28bd", "aa07a17b"), "f453a7fa", "9d4ab52b", "ebcc7726"),
        ("b5ee61ed", "9252108e", "ff66ed8b", "5c429d49", None, "8180cd8a", "9121b74a", "4f4c63b2"),
        ("e4bbe441", "e9ea6fec", "76701ff2", "5c429d49", None, "191d50ad", "328cdc99", "9d566d78")],
        learn=("d91c04b2", "d91c04b2", ["ada4db16", "25506b23", "fd7e4ac8", "1813de4d"], "a479efa4"), idle="3f76a413", move=("92fa7352", ("7177c3f2", "cf0a01fd"), "cd140a4")),
}
FIRST_TALK = 2755
# Talon Karrde (pilot_second_sql.py) sends on whom Beissa has sent back to him: his further pages, and hers
GO_BETWEEN = (47513076701, 2738, 47244640859)
HAS_PAGES, SENDS_ON = 49, 62


class LaterTalk(second.LaterTalk):
    """Numbers after those of the second trainers, a thousand answers for each conversation."""

    def first_option(self, number):
        return 430000 + (number - FIRST_TALK) * 1000


def talks(folder):
    talk = LaterTalk(os.path.join(folder, "string/en/conversation"))
    numbers = []
    for n, t in enumerate(TRAINERS):
        s = dict(TALKS[t["line"], t["tier"]], thing=None)
        earliest, later, wishes, learned = s["learn"]
        s["learn"] = (earliest, later, [(wish, None, learned) for wish in wishes])
        number, file = FIRST_TALK + n, "%s_tier%d" % (t["line"], t["tier"])
        numbers.append(number)
        talk.begin(number, "Pilots' trainer: " + file, file)
        # the pages trainers.cs names: see pilot_second_sql.py
        talk.page(1, "s_" + s["greet"], [("s_" + s["ask"], second.MEET, 2)])
        talk.page(2, "s_" + s["welcome"])
        talk.page(3, "", custom="-")
        talk.page(4, "", custom="-")
        talk.page(5, "s_" + s["bye"] if s["bye"] else "", custom="" if s["bye"] else "-")
        talk.page(6, "s_" + s["other"])
        talk.page(7, "", custom="Come back when you have a ship.")
        first.mission_pages(talk, s, s["no"] and "s_" + s["no"])
    print("""-- What the pilots' third and fourth trainers say (docs/SPACE.md, "Missions"). Written by tools/reference/pilot_later_sql.py: edit that, not this. The words are the client's
-- (string/en/conversation), who says which when is reconstructed.
--
-- Needs migrations 322 and 332. Safe to run twice; after 322 is run again this one has to be too.
USE swganh;
""")
    first.write_talk(talk, numbers, 1)
    more = LaterTalk(talk.folder)
    npc, number, _ = GO_BETWEEN
    more.begin(number, "", "tatooine_privateer_trainer_2")
    for page in range(HAS_PAGES + 1, SENDS_ON):
        more.page(page, "", custom="-")     # pages have to follow each other
    more.page(SENDS_ON, "s_9fcfc09a", [("s_800d8ca1", 0, SENDS_ON + 1)])
    more.page(SENDS_ON + 1, "s_aa257bf2")
    first.write_talk(more, [number], HAS_PAGES + 1)
    print("\nREPLACE INTO conversations (id, description) VALUES\n  %s;" % ",\n  ".join(talk.names))
    print("""
ALTER TABLE pilot_trainers ADD COLUMN IF NOT EXISTS sends_on BIGINT(20) UNSIGNED NOT NULL DEFAULT 0 COMMENT 'pilot_trainers.npc of another one who sends his pilots back to him: he has page %d for them';
UPDATE pilot_trainers SET sends_on = %d WHERE npc = %d;""" % (SENDS_ON, GO_BETWEEN[2], GO_BETWEEN[0]))
    skills = {"rebel": "pilot_rebel_navy_novice", "imperial": "pilot_imperial_navy_novice", "privateer": "pilot_neutral_novice"}
    kits = {"rebel": "prototype_z95", "imperial": "prototype_tiefighter", "privateer": "prototype_hutt_light"}
    print("\nREPLACE INTO pilot_trainers (npc, conversation, side, skill, kit, tier, after, teaches) VALUES\n  %s;" % ",\n  ".join(
        "(%d, %d, %s, %s, %s, %d, %d, 4)" % (t["npc"], n, text({"privateer": "neutral"}.get(t["side"], t["side"])), text(skills[t["side"]]), text(kits[t["side"]]), t["tier"], t["after"]) for n, t in zip(numbers, TRAINERS)))
    print("""
-- They speak by script now, and people can talk to them.
UPDATE persistent_npcs SET family = 13 WHERE id IN (SELECT npc FROM pilot_trainers);
-- He had the name of a hacker in Tyrena; the client has one for him.
UPDATE persistent_npcs SET stf_variable_id = 'vyrke' WHERE id = 47244641581 AND stf_variable_id = 'vrak';
INSERT INTO persistent_npc_attributes (npc_id, attribute_id, value, `order`)
  SELECT t.npc, a.id, t.conversation, 0 FROM pilot_trainers t JOIN attributes a ON a.name = 'base_conversation' WHERE t.tier > 2
  ON DUPLICATE KEY UPDATE value = VALUES(value);""")

if __name__ == "__main__":
    if len(sys.argv) != 3 or sys.argv[2] not in ("ships", "missions", "talks"):
        sys.exit(__doc__)
    globals()[sys.argv[2]](sys.argv[1])
