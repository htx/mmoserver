#!/usr/bin/env python3
"""Write the duties that the pilots' trainers have (docs/SPACE.md, "Duties").

    python3 -I tools/reference/pilot_duties_sql.py <extracted folder> duties  > mmoserverdb/migrations/338_pilot_duties.sql
    python3 -I tools/reference/pilot_duties_sql.py <extracted folder> leaders > mmoserverdb/migrations/341_duty_leaders.sql

The same folder as for pilot_missions_sql.py. From the client: the duties with their texts, the system each of them is in, whom one meets, and everything that is
said. From the SWG wiki: how a destroy duty goes, and what those of the fourth trainers pay. Reconstructed, our own choice: which line is said when (a few answers
the client doesn't have, they are marked with "=" below), the places, how strong the ships are, what the duties of the first two trainers pay, and that all
ships to be brought home come with more and more others.
"""

import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [HERE, os.path.join(HERE, "..", "client")]
import pilot_later_sql as later  # noqa: E402
from pilot_later_sql import first, second  # noqa: E402
from space_pirates_sql import text  # noqa: E402
from space_talks_sql import FIRST_CONVERSATION, Talk  # noqa: E402
from space_talks_sql import TRAINERS as FIRST_TRAINERS  # noqa: E402

FIRST_QUEST = 12600     # quest_definitions.quest_id
LEVELS = 5              # the client has five commanders for each
# By the trainer's tier: credits for each ship, and waves at a place; credits for each that is brought home, waves on its way, ships in the first of them and at most;
# how many attack at a time
DESTROY = {1: (15, 2), 2: (100, 2), 4: (300, 5)}
BRING = {1: (250, 3, 1, 3), 2: (2000, 3, 2, 4), 4: (5000, 4, 2, 5)}
AT_A_TIME = {1: 1, 2: 2, 4: 2}

later.BASES.update({
    "nym_freighterlight": ("freighterlight", "freighterlight", "nym", 0.8, 22, "unarmed"), "deathstar_debris_freighter": ("freighterlight", "freighterlight", "pirate", 0.8, 22, "unarmed"),
    "deathstar_debris_scavenger": (later.LIGHT, "blacksun_light_s02", "pirate", 0.9, 8), "deathstar_debris_fanatic": (later.MEDIUM, "blacksun_medium_s02", "pirate", 1.0, 13),
    "deathstar_debris_priest": (later.HEAVY, "blacksun_heavy_s02", "pirate", 1.1, 12), "freighterlight": ("freighterlight", "freighterlight", "neutral", 0.8, 22, "unarmed"),
    "freightermedium": ("freightermedium", "freightermedium", "neutral", 0.8, 28, "unarmed"), "corsair_sloop": (later.DAGGER, "hutt_medium_s02", "pirate", 1.2, 12),
    "corsair_manowar": (later.DAGGER, "hutt_medium_s02", "pirate", 1.0, 12), "corsair_raider": (later.SCYK, "hutt_light_s02", "pirate", 0.9, 8),
    "aynat_yacht": ("blacksun_transport", "blacksun_transport", "pirate", 0.8, 26, "unarmed"), "imp_transport": ("transport_science", "transport_science", "imperial", 0.8, 22, "unarmed"),
    "red_skull_freighter": ("freightermedium", "freightermedium", "pirate", 0.8, 28, "unarmed"), "red_skull_pirate_light": (later.SCYK, "hutt_light_s02", "pirate", 0.9, 8),
    "red_skull_pirate_medium": (later.DAGGER, "hutt_medium_s02", "pirate", 1.0, 12), "red_skull_pirate_heavy": (later.KIMOGILA, "hutt_heavy_s02", "pirate", 1.2, 16),
    "rogue_imperial_shuttle": ("lambdashuttle", "lambdashuttle", "pirate", 0.8, 20, "shuttle"), "hutt_pirate_s01": (later.DAGGER, "hutt_medium_s01", "hutt", 1.0, 12),
    "huttgunship": (later.KIMOGILA, "hutt_heavy_s01", "hutt", 1.3, 16), "borvo_fighter": (later.SCYK, "hutt_light_s01", "hutt", 0.9, 8), "borvo_bomber": (later.DAGGER, "hutt_medium_s01", "hutt", 1.1, 12),
})
later.MET.update({
    "reb_freightermedium_tier2": ("freightermedium", "freightermedium", "rebel", 28), "smuggler_yt1300_tier2": ("yt1300", "yt1300", "smuggler", 18), "imp_freighterheavy_tier2": ("freighterheavy", "freighterheavy", "imperial", 34),
    "imp_freightermedium_tier2": ("freightermedium", "freightermedium", "imperial", 28), "freightermedium_tier2": ("freightermedium", "freightermedium", "neutral", 28),
    "rsf_royal_kylantha_freighter_tier2": ("freighterheavy", "freighterheavy", "rsf", 34), "smuggler_freighterlight_tier2": ("freighterlight", "freighterlight", "smuggler", 22),
    "reb_fugitive_transport_yt1300_tier4": ("yt1300", "yt1300", "rebel", 18),
})
# the client has no commanders of the fifth tier for these
later.CALLED.update({"l_tie_ace_tier5": "tie_ace_tier4", "l_tieadvanced_inquisitor_tier5": "tieadvanced_inquisitor_tier4", "l_imp_tie_experimental_fighter_tier5": "imp_tie_experimental_fighter_tier3"})
# the first trainers' own: as their missions have them, and the transport of the Valarians
OWN = {"duty_valarian_freighter_tier1": ("freighterlight_tier1", "freighterlight", "valarian", 1.0, 22, dict(first.FREIGHTER, points=3000, speed=25, experience=150, credits=(0, 0), spread=0.03, turret=None),
                                               "valarian_freighterlight_mining_tier1"),
             "duty_valarian_fighter_tier1": ("hutt_light_tier1", "hutt_light_s02", "valarian", 0.9, 8, first.CADET_SHIP, "valarian_fighter_tier1")}

# forgotten in 338: only servers that had tried missions before had them
LEADERS = {"hidden_daggers_enforcer_tier1": ("blacksun_light_tier1", "blacksun_light_s03", "pirate", 1.0, 8, first.WEAK)}

TIE, TIEBOMBER, XWING, Z95 = "cadet_tie_fighter_tier1", "cadet_tie_bomber_tier1", "cadet_xwing_tier1", "cadet_z95_tier1"
RAIDER, SUN, SUNBOMBER, DAGGER = "cadet_raider_tier1", "cadet_blacksun_fighter_tier1", "cadet_blacksun_bomber_tier1", "cadet_hidden_dagger_tier1"
TF, TI, TB, TA, TG, TO, X, Y, Z, A, B = (getattr(later, n) for n in ("TF", "TI", "TB", "TA", "TG", "TO", "X", "Y", "Z", "A", "B"))
BLACK, BLACKBOMBER, ACE = later.SUN, later.SUNBOMBER, later.ACE

# For each trainer 'ask' and 'offer', and the duties: kind, the client's name, system; destroy: who comes, and the commander; escort and rescue: whom one helps, who attacks (and
# who is there already); recovery: whom one captures, who is with them, who attacks. Then the pilot's choice, and what he hears (None: what he hears after a mission is taken).
# The first trainers' ships are kits, those of the others the client's names without their tier.
IN = "=I am interested in a duty mission."
DUTIES = {
    # the first trainers
    47244641577: dict(ask="4ffd4b9d", offer="c5ac7e76", duties=[
        ("destroy", "tatooine_rebel_6", "tatooine", [TIE, TIEBOMBER], "imp_tie_fighter_tier1", "6a0aba27", "66dc0f99"),
        ("escort", "tatooine_rebel_7", "tatooine", "reb_freightermedium_tier1", [TIE, TIEBOMBER], "2cb7683a", "d6e44b20")]),
    47244641207: dict(ask="4ffd4b9d", offer="614176fe", duties=[
        ("destroy", "naboo_rebel_6", "naboo", [TIE, TIEBOMBER], "imp_tie_fighter_tier1", "cf63ee80", "284dc5d3"),
        ("escort", "naboo_rebel_7", "naboo", "reb_freightermedium_tier1", [TIE, TIEBOMBER], "a66ff602", "6c399378")]),
    47244640465: dict(ask=IN, offer="64977077", duties=[
        ("destroy", "corellia_rebel_6", "corellia", [TIE, TIEBOMBER], "imp_tie_fighter_tier1", "46fa0a69", "779b8c40"),
        ("escort", "corellia_rebel_7", "corellia", "reb_freightermedium_tier1", [TIE, TIEBOMBER], "5c625403", "d47c0f9c")]),
    47513076059: dict(ask="2d5d4bf0", offer="518959d2", duties=[
        ("destroy", "tatooine_imperial_6", "tatooine", [RAIDER], "bestine_pirate_tier1", "259013cd", "abffcfd7"),
        ("escort", "tatooine_imperial_7", "tatooine", "imp_freighterheavy_tatooine_tier1", [RAIDER], "79ab4bbe", "37910d75")]),
    47244640491: dict(ask="2d5d4bf0", offer="45b14b72", duties=[
        ("destroy", "naboo_imperial_6", "naboo", [Z95, XWING], "reb_xwing_tier1", "87bb7015", "c80f115e"),
        ("escort", "naboo_imperial_7", "naboo", "imp_freighterheavy_e62_tier1", [Z95, XWING], "79ab4bbe", "98c44634")]),
    47244640731: dict(ask="2d5d4bf0", offer="c1024ba1", duties=[
        ("destroy", "corellia_imperial_6", "corellia", [XWING, Z95], "second_bwing_tier1", "13e807c3", "e3bb98c5"),
        ("escort", "corellia_imperial_7", "corellia", "imp_freightermedium_explosives_tier1", [Z95, XWING], "79ab4bbe", "fb5547eb")]),
    47244640855: dict(ask=IN, offer="f04d5e44", duties=[
        ("destroy", "tatooine_privateer_8", "tatooine", [SUN], "blacksun_fighter_s01_tier1", "695b8483", None),
        ("destroy", "tatooine_privateer_6", "tatooine", [SUN, SUNBOMBER], "blacksun_fighter_s01_tier1", "87f48e61", None),
        ("escort", "tatooine_privateer_7", "tatooine", "smuggler_freightermedium_tier1", [SUN], "96294214", "7436b5b6"),
        ("recovery", "tatooine_privateer_5", "tatooine", "duty_valarian_freighter_tier1", ["duty_valarian_fighter_tier1"], ["duty_valarian_fighter_tier1"], "=The Valarian cargo.", "c8bcb663")]),
    47244640631: dict(ask="e814cf37", offer="e38f886b", duties=[
        ("destroy", "naboo_privateer_6", "naboo", [SUN, SUNBOMBER], "blacksun_fighter_s01_tier1", "40759c25", "6575e5d0"),
        ("escort", "naboo_privateer_7", "naboo", "freightermedium_tier1", [SUN, SUNBOMBER], "629c7d23", "90b16aa7")]),
    47244640315: dict(ask="1a7f1a1b", offer="d6a6a9fc", duties=[
        ("destroy", "corellia_privateer_6", "corellia", [DAGGER], "hidden_daggers_enforcer_tier1", "9e417b37", "cebaf0db"),
        ("escort", "corellia_privateer_7", "corellia", "freighterheavy_tier1", [SUN, DAGGER], "221daf73", "3f62bf0")]),
    # the second
    47244641589: dict(ask="11e0bfe9", offer="e641a3d8", duties=[
        ("destroy", "yavin_rebel_9", "yavin4", ["hutt_fighter_s01", "hutt_fighter_s02"], "huttgunship", "ec5b15d1", None),
        ("escort", "yavin_rebel_10", "yavin4", "reb_freightermedium", [TF, TI], "954c43bb", None),
        ("recovery", "yavin_rebel_12", "yavin4", "imp_lambda_shuttle", [TF], [TF, TI], "91156160", None)]),
    47244640377: dict(ask="9d33db7", offer="62726774", duties=[
        ("destroy", "vortex_mission_6", "dantooine", [TF, TI], TI, "544003d6", None),
        ("escort", "vortex_mission_5", "dantooine", "smuggler_yt1300", [TF, TI], "2c008858", "b21d8dfe"),
        ("recovery", "vortex_mission_7", "dantooine", "imp_lambda_shuttle", [TF], [TF, TI], "7a128ed0", "360d72eb")]),
    47244641579: dict(ask="e565e3d3", offer="7577882", duties=[
        ("destroy", "viopa_rebel_6", "lok", [TF, TI], TI, "ec5b15d1", None),
        ("escort", "viopa_rebel_5", "lok", "smuggler_yt1300", [TF, TI], "cd3e2b38", "c0422a2"),
        ("recovery", "viopa_rebel_7", "lok", "corsair_sloop", ["corsair_raider"], ["corsair_raider", "corsair_manowar"], "e02126d9", "a0ee0d37")]),
    47244640825: dict(ask=IN, offer="df611704", duties=[
        ("destroy", "lok_imperial_ss_1a", "lok", ["nym_fighter", "nym_enforcer"], "nym_enforcer", "45f4f7db", "5c222b7"),
        ("escort", "lok_imperial_ss_1c", "lok", "imp_freightermedium", ["nym_fighter", "nym_enforcer"], "721e2818", "28a8e342"),
        ("recovery", "lok_imperial_ss_1b", "lok", "nym_freighterlight", ["nym_fighter"], ["nym_fighter", "nym_enforcer"], "a6363375", "7d4535c0")]),
    47244640419: dict(ask=IN, offer="3d7cbb44", duties=[
        ("destroy", "lok_imperial_ss_2a", "yavin4", ["deathstar_debris_scavenger", "deathstar_debris_fanatic"], "deathstar_debris_priest", "8a202d7b", "8e9a6b0f"),
        ("escort", "lok_imperial_ss_2c", "yavin4", "imp_freighterheavy", ["deathstar_debris_scavenger", "deathstar_debris_fanatic"], "d5ee9adc", "5d5a0c89"),
        ("recovery", "lok_imperial_ss_2b", "yavin4", "deathstar_debris_freighter", ["deathstar_debris_scavenger"], ["deathstar_debris_scavenger", "deathstar_debris_fanatic"], "5950b85e", "17ce8fe5")]),
    47244641099: dict(ask=IN, offer="3ead1387", duties=[
        ("destroy", "naboo_imperial_tier2_destroyduty", "dantooine", [X, Z], X, "f0a7a4ef", "79d26fde"),
        ("escort", "naboo_imperial_tier2_escortduty", "naboo", "imp_freighterheavy", [Z, X], "e6765c30", "dfdec194"),
        ("recovery", "naboo_imperial_tier2_recoveryduty", "naboo", "freighterlight", [Z], [Z, X], "e84f3a62", "4a2282c8")]),
    47244641575: dict(ask=IN, offer="60a52374", duties=[
        ("destroy", "corellia_imperial_10", "corellia", [X, Z, A], X, "1a0f022", None),
        ("destroy", "corellia_imperial_8", "corellia", ["hidden_daggers_killer", "hidden_daggers_slayer"], "hidden_daggers_enforcer", "bd5df827", "dc33e486"),
        ("escort", "corellia_imperial_9", "corellia", "freightermedium", ["hidden_daggers_killer", "hidden_daggers_slayer"], "3e38e6a0", None),
        ("escort", "corellia_imperial_11", "corellia", "imp_freighterheavy", [Z, X], "798fbe2", None)]),
    47244640857: dict(ask=IN, offer="9839c24f", duties=[
        ("destroy", "tatooine_privateer_tier2_1", "yavin4", [BLACK], ACE, "93ba78e7", "9fa5f777"),
        ("escort", "tatooine_privateer_tier2_1", "lok", "smuggler_freighterlight", ["corsair_raider", "corsair_manowar"], "c631f8da", "5423b2d0"),
        ("recovery", "tatooine_privateer_tier2_1", "dantooine", "freightermedium", [], [TF], "6ff30da7", "9eb35e93")]),
    47244640633: dict(ask="6114e8b7", offer="8a84109d", duties=[
        ("destroy", "naboo_privateer_11", "naboo", ["aynat_ghost", "aynat_outlaw"], "aynat_enforcer", "c892e540", "a91b70fb"),
        ("escort", "naboo_privateer_9", "naboo", "rsf_royal_kylantha_freighter", ["aynat_ghost", "aynat_outlaw"], "=Escort the Royal freighters.", "b104c183"),
        ("recovery", "naboo_privateer_10", "naboo", "aynat_yacht", ["aynat_ghost"], ["aynat_ghost", "aynat_outlaw"], "30297e22", None)]),
    47244640317: dict(ask="9b99e4ac", offer="285c3698", duties=[
        ("destroy", "corellia_privateer_9", "corellia", [TF, TI], TI, "fa5c5669", None),
        ("escort", "corellia_privateer_10", "lok", "freightermedium", [TF, X], "56e162f2", "13b10809"),
        ("recovery", "corellia_privateer_12", "yavin4", "nym_freighterlight", ["nym_fighter"], ["nym_fighter", "nym_enforcer"], "28ea80d", None),
        ("destroy", "corellia_privateer_11", "corellia", ["hidden_daggers_killer", "hidden_daggers_slayer"], "hidden_daggers_enforcer", "=Destroy Duty: the Hidden Daggers.", None)]),
    # the fourth
    47244641585: dict(ask=IN, offer="f0743f82", duties=[
        ("destroy", "corellia_rebel_tier4_1", "dantooine", [BLACK, later.MARAUDER, BLACKBOMBER], ACE, "647ad2bc", None),
        ("escort", "corellia_rebel_tier4_1", "dathomir", "nym_smuggle_vessel", [TF, TI, TB], "d9116b4d", None),
        ("recovery", "corellia_rebel_tier4_1", "endor", "imp_transport", [TI, TI], [TF, TI, TA], "8450d7db", None),
        ("rescue", "corellia_rebel_tier4_1", "dantooine", "reb_transport", [TF, TI, TA], "9943289", None)]),
    47244640647: dict(ask=IN, offer="1338e704", duties=[
        ("destroy", "tatooine_rebel_tier4_1", "yavin4", [TF, TI, TB], "tie_ace", "89951606", None),
        ("escort", "tatooine_rebel_tier4_1", "endor", "reb_spy_yt1300", [TI, TA], "91502216", None),
        ("recovery", "tatooine_rebel_tier4_1", "dathomir", "imp_freighterheavy", [TF, TF], [TF, TI, TA], "67ee2a0", None),
        ("rescue", "tatooine_rebel_tier4_1", "dantooine", "reb_fugitive_transport_yt1300", [TF, TI], "c1c9b365", None)]),
    47513085639: dict(ask=IN, offer="127c7ddc", duties=[
        ("destroy", "naboo_rebel_tier4_1", "dantooine", [TI, TF, TA], "tieadvanced_inquisitor", "1b9c5097", None),
        ("escort", "naboo_rebel_tier4_1", "yavin4", "reb_freightermedium", [TI, TB], "e01d95b6", "c28b3318"),
        ("recovery", "naboo_rebel_tier4_1", "endor", "imp_lambda_inquisitor_shuttle", [TI, TI], [TI, TA], "=I will capture those shuttles.", None),
        ("rescue", "naboo_rebel_tier4_1", "dantooine", "freighterlight", [TF, TI], "2477938c", None)]),
    47244640375: dict(ask="6b9c2fb8", offer="beb66be", duties=[
        ("destroy", "corellia_imperial_tier4_1", "dantooine", [later.LANCER, later.RAPIER, later.BROADAXE], "velocity_merc_captain", "99bb69ca", None),
        ("escort", "corellia_imperial_tier4_2", "dantooine", "imp_freighterheavy", [later.LANCER, later.RAPIER, later.BROADAXE], "4349156c", None),
        ("recovery", "corellia_imperial_tier4_3", "dantooine", "velocity_smuggler", [later.LANCER, later.LANCER], [later.LANCER, later.RAPIER], "b881db2e", None),
        ("rescue", "corellia_imperial_tier4_4", "dantooine", "imp_freightermedium", [later.LANCER, later.RAPIER], "98338b18", None)]),
    47244640489: dict(ask=IN, offer="1832fe3c", duties=[
        ("destroy", "naboo_imperial_tier4_1", "dathomir", [later.PULSAR, later.QUASAR], "coynite_merc_neutron", "851406fb", None),
        ("escort", "naboo_imperial_tier4_2", "dathomir", "dathomir_prison_shuttle", [later.PULSAR, later.QUASAR], "82095b20", None),
        ("recovery", "naboo_imperial_tier4_3", "dathomir", "rogue_imperial_shuttle", [later.PULSAR], [later.PULSAR, later.QUASAR], "60a8bfcb", None),
        ("rescue", "naboo_imperial_tier4_4", "dathomir", "imp_transport", [later.PULSAR, later.QUASAR], "be7e95c", None)]),
    47244640387: dict(ask=IN, offer="7247f243", duties=[
        ("destroy", "tatooine_imperial_tier4_destroyduty_1", "endor", ["red_skull_pirate_light", "red_skull_pirate_medium"], "red_skull_pirate_heavy", "cec1f447", None),
        ("escort", "tatooine_imperial_tier4_escortduty_1", "endor", "imp_transport", ["red_skull_pirate_light", "red_skull_pirate_medium"], "7b2d0234", None),
        ("recovery", "tatooine_imperial_tier4_recoveryduty_1", "endor", "red_skull_freighter", ["red_skull_pirate_light"] * 2, ["red_skull_pirate_light", "red_skull_pirate_medium"], "=I will bring back what they have stolen.", None),
        ("rescue", "tatooine_imperial_tier4_rescueduty_1", "endor", "imp_transport", ["red_skull_pirate_light", "red_skull_pirate_medium"], "5208f382", None)]),
    47244641591: dict(ask=IN, offer="3d991214", duties=[
        ("destroy", "corellia_privateer_tier4_1", "dathomir", ["hidden_daggers_killer", "hidden_daggers_slayer", "hidden_daggers_enforcer"], "hidden_daggers_eliminator", "5c48dd80", None),
        ("escort", "corellia_privateer_tier4_1", "dathomir", "freighterlight", ["hidden_daggers_killer", "hidden_daggers_slayer"], "5d4c8449", None),
        ("recovery", "corellia_privateer_tier4_1", "dantooine", "blacksun_transport", [BLACK, BLACK], [BLACK, later.MARAUDER], "=I will bring in that Black Sun ship.", None),
        ("rescue", "corellia_privateer_tier4_1", "dantooine", "freighterlight", [BLACK, later.MARAUDER], "7aa801dc", None)]),
    47244640385: dict(ask=IN, offer="e9cabb66", duties=[
        ("destroy", "tatooine_privateer_tier4_1", "dantooine", [TF, TI, TB], "imp_tie_experimental_fighter", "fcb2db97", None),
        ("escort", "tatooine_privateer_tier4_1", "lok", "nym_freighterlight", [TF, TI], "4bb3bd9d", None),
        ("recovery", "tatooine_privateer_tier4_1", "dantooine", "imp_freighterheavy", [TF, TF], [TF, TI], "aa6112c9", None),
        ("rescue", "tatooine_privateer_tier4_1", "lok", "nym_freighterlight", ["corsec_fighter", "rsf_stinger"], "=I will save that Nym transport.", None)]),
    47244640637: dict(ask=IN, offer="24231574", duties=[
        ("destroy", "naboo_privateer_tier4_1", "endor", [BLACK, later.VEHEMENT], ACE, "62c8be58", None),
        ("escort", "naboo_privateer_tier4_1", "endor", "freighterlight", ["borvo_fighter", "borvo_bomber"], "619658af", None),
        ("recovery", "naboo_privateer_tier4_1", "yavin4", "aynat_viggo", ["aynat_ghost"], ["aynat_ghost", "aynat_outlaw"], "=I will capture that Ay'Nat vessel.", None),
        ("rescue", "naboo_privateer_tier4_1", "yavin4", "freighterlight", ["aynat_ghost", "aynat_outlaw"], "413ac49a", None)]),
}
DUTY_WORDS = ["duty_update", "level_boss", "level_boss_dead", "level_increase", "targets_behind", "targets_detected"]
DUTY_WORDS += ["%s_%d" % (w, i) for w in ("dd_boss_taunt", "capture_phase_1", "capture_phase_2", "rescue_phase_1", "rescue_phase_2") for i in range(1, 6)]
first.KIND_NAMES.update({k + "_duty": k + "duty" for k in ("destroy", "escort", "recovery", "rescue")})

# pages and answers that data/script/space/trainers.cs names
WELCOME, CHOICE, MOST = 2, 76, 4
ASK, TAKE = 189, 190


class SecondTalk(second.LaterTalk):
    pass


def trainers(folder):
    """Every trainer of DUTIES: its tier, conversation, the class that knows the numbers of its answers, and its lines."""
    for n, (t, s) in enumerate(zip(FIRST_TRAINERS, first.TALKS)):
        yield t["npc"], 1, FIRST_CONVERSATION + 20 + n, Talk, t["file"], s, (t["no"] or "=Not now.")
    for n, (t, s) in enumerate(zip(second.TRAINERS, second.TALKS)):
        yield t["npc"], 2, second.FIRST_TALK + n, SecondTalk, t["file"], s, s["no"] and "s_" + s["no"]
    for n, t in enumerate(later.TRAINERS):
        s = later.TALKS[t["line"], t["tier"]]
        yield t["npc"], t["tier"], later.FIRST_TALK + n, later.LaterTalk, "%s_tier%d" % (t["line"], t["tier"]), s, s["no"] and "s_" + s["no"]


def key(line):
    return line if line[0] == "=" else "s_" + line


def leaders(folder):
    print("""-- The leaders of the Hidden Daggers in Sergeant Rhea's destroy duty (docs/SPACE.md, "Duties"), whom migration 338 names and doesn't bring. Written by
-- tools/reference/pilot_duties_sql.py: edit that, not this.
--
-- Needs migration 338. Safe to run twice; changes nothing where they are already.
USE swganh;
""")
    first.write_ships(folder, LEADERS)


def duties(folder):
    fleet, book, talks, taken = later.Fleet(), first.Missions(folder), [], []
    fleet.ships.update(OWN)
    first.WORDS += DUTY_WORDS
    left = dict(DUTIES)
    for npc, tier, number, kind_of_talk, file, s, no in trainers(folder):
        if npc not in left:
            continue
        his = left.pop(npc)

        def foe(name, better=0):
            return name if tier == 1 else fleet.foe("%s_tier%d" % (name, tier + better))

        def friend(name):
            return name if tier == 1 else fleet.friend("%s_tier%d" % (name, tier))

        talk = kind_of_talk(os.path.join(folder, "string/en/conversation"))
        talk.begin(number, "", file)
        choices = []
        for i, (kind, name, space, *what, chooses, hears) in enumerate(his["duties"]):
            at = first.Places(folder, space)
            side = 1 if (number + i) % 2 else -1
            points = [at(a, b * side, c + 250 * (i - 1)) for a, b, c in ((1500, -2600, 200), (3000, -3300, -100), (4300, -1800, 100), (4500, 300, 300), (4000, 2200, -200), (2500, 3200, 0), (1000, 2600, 300), (700, -900, -300))]
            pay, waves, begins, most = DESTROY[tier] + (0, LEVELS) if kind == "destroy" else BRING[tier]
            if kind == "destroy":
                comes, commander = what
                there = [(1, "attacker", foe(c), 1) for c in comes] + [(1, "target", foe(commander, 1), 1)]
            else:
                ship, *guards, comes = what
                there = [(1, "attacker", foe(c), begins) for c in dict.fromkeys(comes)]
                there.append((0, "target", foe(ship), 1) if kind == "recovery" else (0, "ward", friend(ship), 1))
                there += [(0, "guard", foe(g), guards[0].count(g)) for g in dict.fromkeys(guards[0] if guards else ())]
            path = "%s_duty/%s" % (kind, name)
            quest = book.mission(first.ZONES[space][1], kind + "_duty", name, "", path, most, AT_A_TIME[tier], 45, (), points, there, ("", 25 if kind == "recovery" else 0, "", pay, waves))
            taken.append("(%d, %d, %s)" % (npc, i + 1, text(quest)))
            choices.append((key(chooses), TAKE + i, CHOICE + 1 + i))
        if no:
            choices.append((no, 0, 5))

        # his words may be the same as those with which he tells what there is
        def answers(line):
            return choices if line == his["offer"] else [(key(his["ask"]), ASK, CHOICE)]

        where = s["move"][1]
        # where he has nothing else to do: with a new trainer, without experience for the next skill, and when he is to go on to another one
        if tier > 1:
            talk.page(WELCOME, "s_" + s["welcome"], answers(s["welcome"]))
        talk.page(first.IDLE, "s_" + s["idle"], answers(s["idle"]))
        talk.page(first.TRANSFER, "s_" + s["move"][0], ([("s_" + where[0], 0, first.WHERE_TO)] if where else []) + answers(s["move"][0]))
        # the server counts the pages: none may be left out
        have = first.LAST if tier != 2 or not s.get("errands") else first.ERRAND + 11
        have = max(have, first.FIFTH + 6 * (len(s["missions"]) - 4) - 1 if len(s["missions"]) > 4 else 0)
        for page in range(have + 1, CHOICE):
            talk.page(page, "", custom="-")
        talk.page(CHOICE, "s_" + his["offer"], choices)
        for i, (*_, hears) in enumerate(his["duties"]):
            talk.page(CHOICE + 1 + i, "s_" + (hears or s["given"]))
        talks.append(talk)
    if left:
        sys.exit("no such trainer: %s" % list(left))

    print("""-- The duties of the pilots' trainers (docs/SPACE.md, "Duties"): what a pilot can do as often as he likes. Written by tools/reference/pilot_duties_sql.py: edit that, not this. The
-- duties, their texts and their systems are the client's; how a destroy duty goes, and what the fourth trainers pay, is as the SWG wiki has it; places, strengths, the pay
-- of the first two trainers and who says which line when are reconstructed.
--
-- Needs migrations 312, 322, 331, 332 and 333. Safe to run twice; after one of those is run again this one has to be too.
USE swganh;
""")
    first.write_ships(folder, fleet.ships)
    print("""
ALTER TABLE space_missions
  MODIFY COLUMN kind ENUM('patrol','ambush','destroy','escort','assassinate','inspect','recovery','survival','delivery','bring','rescue','battle','destroyduty','escortduty','recoveryduty','rescueduty') NOT NULL,
  ADD COLUMN IF NOT EXISTS pay INT NOT NULL DEFAULT 0 COMMENT 'a duty: credits for each ship destroyed, or for each brought home',
  ADD COLUMN IF NOT EXISTS waves INT NOT NULL DEFAULT 0 COMMENT 'a duty: so many waves at each place, or on the way';

CREATE TABLE IF NOT EXISTS pilot_duties (
  trainer BIGINT(20) UNSIGNED NOT NULL COMMENT 'pilot_trainers.npc',
  number TINYINT UNSIGNED NOT NULL COMMENT 'in the order of his answers',
  mission VARCHAR(64) NOT NULL COMMENT 'space_missions.mission',
  PRIMARY KEY (trainer, number)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;
""")
    book.write(FIRST_QUEST, ("cargo", "seconds", "to_zone", "pay", "waves"))
    print("DELETE FROM pilot_duties;\nINSERT INTO pilot_duties (trainer, number, mission) VALUES\n  %s;\n" % ",\n  ".join(taken))
    events = [(ASK, "pilots'' trainer: asks for a duty")] + [(TAKE + i, "pilots'' trainer: takes duty %d" % (i + 1)) for i in range(MOST)]
    print("INSERT IGNORE INTO conversation_event_types (id, description) VALUES\n%s;" % ",\n".join("  (%d, '%s')" % e for e in events))
    for table, columns, rows in (("conversation_pages", "conversation_id, page, customText, stfFile, stfVariable, option_batch, animation", "pages"),
                                 ("conversation_options", "id, customText, stf_file, stf_variable, event, pageLink", "options"), ("conversation_option_batches", "id, option_id", "batches")):
        print("\nREPLACE INTO %s (%s) VALUES\n  %s;" % (table, columns, ",\n  ".join(r for t in talks for r in getattr(t, rows))))


if __name__ == "__main__":
    if len(sys.argv) != 3 or sys.argv[2] not in ("duties", "leaders"):
        sys.exit(__doc__)
    globals()[sys.argv[2]](sys.argv[1])
