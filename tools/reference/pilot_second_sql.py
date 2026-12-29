#!/usr/bin/env python3
"""Write the missions of the pilots' second trainers (docs/SPACE.md, "Missions").

    python3 -I tools/reference/pilot_second_sql.py <extracted folder> ships    > mmoserverdb/migrations/320_second_ships.sql
    python3 -I tools/reference/pilot_second_sql.py <extracted folder> missions > mmoserverdb/migrations/321_second_missions.sql
    python3 -I tools/reference/pilot_second_sql.py <extracted folder> talks    > mmoserverdb/migrations/322_second_talks.sql

The same folder and the same sources as pilot_missions_sql.py: missions, texts and names are the client's; who has which missions, whom one meets
and what they bring is as the swganh wiki has it; places, strengths, times, experience and which line is said when are reconstructed.
"""

import os
import re
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [HERE, os.path.join(HERE, "..", "client")]
import pilot_missions_sql as first  # noqa: E402
from space_pirates_sql import text  # noqa: E402
from space_talks_sql import Talk  # noqa: E402

#=========================
# ships
#=========================

# strengths as in pilot_missions_sql.py: points, damage, speed, turn, experience, credits, spread
SMALL = (900, (60, 95), 37, 0.78, 100, (20, 60), 0.032)
SECOND = (1400, (85, 135), 41, 0.82, 200, (40, 110), 0.028)
THIRD = (2400, (120, 180), 44, 0.88, 500, (90, 240), 0.026)


def shuttle(points, damage, experience):
    return dict(points=points, speed=22, turning=0.4, experience=experience, credits=(0, 0), spread=0.03, turret=(13, damage))


def gunship(points, damage, experience, slot=13, speed=30):
    """A bigger ship with a gun that turns, or one in front (slot 12)."""
    return dict(points=points, speed=speed, turning=0.5, experience=experience, credits=(40, 110), spread=0.03, turret=(slot, damage))


FREIGHTER = dict(points=14000, speed=28, turning=0.35, experience=0, credits=(0, 0), spread=0.03, turret=None)

SHIPS = {
    "second_tie_fighter_tier2": ("tiefighter_tier2", "tiefighter", "imperial", 0.9, 7, SECOND, "imp_tie_fighter_tier2"),
    "second_tie_interceptor_tier2": ("tieinterceptor_tier2", "tieinterceptor", "imperial", 1.0, 7, SECOND, "imp_tie_interceptor_tier2"),
    "yavin_mission_2_shuttle": ("lambdashuttle_tier2", "lambdashuttle", "imperial", 1.0, 20, shuttle(5000, (70, 110), 400)),
    "yavin_mission_3_shuttle": ("lambdashuttle_tier2", "lambdashuttle", "imperial", 1.0, 20, shuttle(5000, (70, 110), 400)),
    "yavin_mission_1_freighter": ("freighterlight_tier2", "freighterlight", "rebel", 0, 22, dict(FREIGHTER)),
    "nym_smuggle_vessel": ("freighterlight_tier2", "freighterlight", "nym", 0, 22, dict(FREIGHTER)),
    "mercenary_courier_tier2": ("hutt_light_tier2", "hutt_light_s02", "pirate", 1.5, 8, SECOND),
    "second_xwing_tier2": ("xwing_tier2", "xwing", "rebel", 1.1, 9, SECOND, "reb_xwing_tier2"),
    "second_z95_tier2": ("z95_tier2", "z95", "rebel", 0.9, 9, SECOND, "reb_z95_tier2"),
    "second_ywing_tier2": ("ywing_tier2", "ywing", "rebel", 1.3, 11, SECOND, "reb_ywing_tier2"),
    "second_xwing_tier3": ("xwing_tier3", "xwing", "rebel", 1.0, 9, THIRD, "reb_xwing_tier3"),
    "colonel_hend_shuttle_tier3": ("lambdashuttle_tier3", "lambdashuttle", "imperial", 1.0, 20, shuttle(4500, (90, 140), 700)),
    "aynat_ghost_tier1": ("hutt_medium_tier1", "hutt_medium_s01", "pirate", 1.0, 12, SMALL),
    "aynat_ghost_tier2": ("hutt_medium_tier2", "hutt_medium_s01", "pirate", 1.0, 12, SECOND),
    "aynat_outlaw_tier2": ("blacksun_medium_tier2", "blacksun_medium_s01", "pirate", 1.1, 13, SECOND),
    "aynat_enforcer_tier2": ("xwing_tier2", "xwing", "pirate", 1.1, 9, SECOND),
    "aynat_enforcer_tier3": ("xwing_tier3", "xwing", "pirate", 1.0, 9, THIRD),
    "aynat_yacht_tier3": ("blacksun_transport_tier3", "blacksun_transport", "pirate", 1.0, 26, dict(FREIGHTER, points=6000, speed=26, experience=600)),
    "rsf_prison_ship_tier2_naboo": ("freighterheavy_tier2", "freighterheavy", "rsf", 0, 34, dict(FREIGHTER)),
    "vortex_mission_1_finn_darktrin": ("yt1300_tier2", "yt1300", "rebel", 0, 18, dict(FREIGHTER, points=9000)),
    "vortex_mission_1_shuttle": ("lambdashuttle_tier2", "lambdashuttle", "imperial", 1.0, 20, shuttle(5000, (70, 110), 400)),
    "vortex_mission_2_scientist": ("z95_tier2", "z95", "rebel", 0, 9, dict(FREIGHTER, points=8000)),
    "prison_transport_imperial": ("freightermedium_tier2", "freightermedium", "imperial", 1.0, 28, dict(FREIGHTER, points=6000, experience=400)),
    "vortex_mission_4_shuttle": ("lambdashuttle_tier2", "lambdashuttle", "imperial", 1.0, 20, shuttle(5000, (70, 110), 400)),
    "vortex_mission_4_guard": ("tieinterceptor_tier2", "tieinterceptor", "imperial", 1.0, 7, SECOND),
    "viopa_mission_1_shuttle": ("lambdashuttle_tier2", "lambdashuttle", "imperial", 1.0, 20, shuttle(5000, (70, 110), 400)),
    "viopa_mission_2_smuggler": ("yt1300_tier2", "yt1300", "smuggler", 0, 18, dict(FREIGHTER, points=10000)),
    "viopa_mission_3_shuttle": ("lambdashuttle_tier2", "lambdashuttle", "imperial", 1.0, 20, shuttle(5000, (70, 110), 400)),
    "viopa_mission_4_freighter": ("freighterheavy_tier2", "freighterheavy", "imperial", 1.0, 34, dict(FREIGHTER, points=5000, speed=24, experience=600)),
    "nym_lieutenant_tier2": ("xwing_tier2", "xwing", "nym", 1.3, 9, SECOND),
    "nym_prison_ship_tier2": ("freighterheavy_tier2", "freighterheavy", "nym", 1.0, 34, dict(FREIGHTER, points=6000, experience=400)),
    "nym_capo_ship_tier2": ("rebel_gunboat_tier2", "rebel_gunboat", "nym", 1.0, 30, gunship(4500, (70, 110), 700)),
    "second_nym_fighter_tier2": ("z95_tier2", "z95", "nym", 0.9, 9, SECOND, "nym_fighter_tier2"),
    "second_nym_bomber_tier2": ("ywing_tier2", "ywing", "nym", 1.3, 11, SECOND, "nym_bomber_tier2"),
    "nym_cannon_ship_tier2": ("hutt_heavy_tier2", "hutt_heavy_s01", "nym", 1.0, 16, gunship(4500, (70, 110), 400, 12)),
    "rebel_agent_tier3": ("xwing_tier3", "xwing", "rebel", 1.1, 9, THIRD),
    "imperial_scan_freighter_tier2": ("transport_science_tier2", "transport_science", "imperial", 0, 22, dict(FREIGHTER)),
    "twilight_sun_tier1": ("rebel_gunboat_tier2", "rebel_gunboat", "rebel", 1.0, 30, gunship(6000, (60, 95), 600)),
    "freighterheavy_black_epsilon_tier2": ("freighterheavy_tier2", "freighterheavy", "pirate", 1.0, 34, dict(FREIGHTER, points=6000, experience=400)),
    "second_dunelizard_tier2": ("blacksun_light_tier2", "blacksun_light_s03", "pirate", 1.0, 8, SECOND, "hidden_daggers_killer_tier2"),
    "reb_diplomat_tier2": ("yt1300_tier2", "yt1300", "rebel", 1.0, 18, gunship(3800, (70, 110), 500)),
    "reb_bomber_leader_tier3": ("ywing_tier3", "ywing", "rebel", 1.2, 11, THIRD),
    "reb_smuggler_yt1300_tier2": ("yt1300_tier2", "yt1300", "rebel", 1.0, 18, gunship(5000, (70, 110), 400)),
    "reb_unmaned_xwing_tier2": ("xwing_tier2", "xwing", "rebel", 1.1, 9, SECOND),
    "second_awing_tier1": ("awing_tier1", "awing", "rebel", 0.9, 7, SMALL, "reb_awing_tier1"),
    "second_bwing_tier1": ("bwing_tier1", "bwing", "rebel", 1.2, 10, SMALL, "reb_bwing_tier1"),
    "second_xwing_tier1": ("xwing_tier1", "xwing", "rebel", 1.1, 9, SMALL, "reb_xwing_tier1"),
    "second_ywing_tier1": ("ywing_tier1", "ywing", "rebel", 1.2, 11, SMALL, "reb_ywing_tier1"),
    "second_hutt_transport_tier3": ("hutt_transport_tier3", "hutt_transport", "hutt", 1.0, 26, dict(FREIGHTER, points=5000, speed=24, experience=700), "hutt_transport_tier3"),
    "second_hutt_fighter_tier2": ("hutt_light_tier2", "hutt_light_s01", "hutt", 1.0, 8, SECOND, "hutt_fighter_s01_tier2"),
    "second_hutt_bomber_tier2": ("hutt_medium_tier2", "hutt_medium_s01", "hutt", 1.1, 12, SECOND, "hutt_fighter_s02_tier2"),
    "second_freighter_tier2": ("freightermedium_tier2", "freightermedium", "neutral", 0, 28, dict(FREIGHTER), "freightermedium_tier2"),
    "second_ywing_tier3": ("ywing_tier3", "ywing", "rebel", 1.1, 11, THIRD, "reb_ywing_tier3"),
    "corsair_behemoth_tier2": ("hutt_heavy_tier2", "hutt_heavy_s02", "pirate", 1.0, 16, gunship(3500, (70, 110), 500, 12)),
    "corsair_behemoth_tier3": ("hutt_heavy_tier3", "hutt_heavy_s02", "pirate", 1.0, 16, gunship(4500, (90, 140), 700, 12)),
    "corsair_manowar_tier1": ("hutt_medium_tier1", "hutt_medium_s02", "pirate", 1.0, 12, SMALL),
    "corsair_manowar_tier2": ("hutt_medium_tier2", "hutt_medium_s02", "pirate", 1.0, 12, SECOND),
    "second_tie_interceptor_tier3": ("tieinterceptor_tier3", "tieinterceptor", "imperial", 1.0, 7, THIRD, "imp_tie_interceptor_tier3"),
    "blacksun_ace_s04_tier3": ("blacksun_light_tier3", "blacksun_light_s04", "blacksun", 1.0, 8, THIRD),
    "second_blacksun_fighter_tier2": ("blacksun_light_tier2", "blacksun_light_s01", "blacksun", 1.0, 8, SECOND, "blacksun_fighter_s01_tier2"),
}
# the places for guns that look astern
ASTERN = "lambdashuttle%"
COMMANDS = ((2161, "inspect"), (2162, "dock"), (2163, "undock"))
COMMAND_COLUMNS = ("id, commandname, characterability, deny_in_states, scripthook, failscripthook, commandgroup, maxrangetotarget, addtocombatqueue, healthcost, actioncost, mindcost, accuracy_bonus, "
                   "forcecost, forcecost_multiplier, cbt_spam, deny_in_locomotion, attacker_end_posture")


def ships(folder):
    print("""-- The ships of the second trainers' missions (docs/SPACE.md, "Missions"), and what one does with ships besides shooting at them: /inspect and /dock. The client has their names, what
-- they are worth is reconstructed. Written by tools/reference/pilot_second_sql.py: edit that, not this.
--
-- Needs migrations 301 and 310. Safe to run twice.
USE swganh;

ALTER TABLE ship_turrets ADD COLUMN IF NOT EXISTS looks_back TINYINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '1: it looks astern, and its degrees are counted from there';
UPDATE ship_turrets SET looks_back = 1 WHERE chassis LIKE '%s';

DELETE FROM command_table WHERE id BETWEEN 2161 AND 2163;
INSERT INTO command_table (%s) VALUES
  %s;
""" % (ASTERN, COMMAND_COLUMNS, ",\n  ".join("(%d, %s, '', 0, '', '', 0, 0, 0, 0, 0, 0, 0, 0, 0, '', 0, '')" % (i, text(name)) for i, name in COMMANDS)))
    first.write_ships(folder, SHIPS)


#=========================
# missions
#=========================

first.ZONES.update(yavin4=(24, "space_yavin4", 10), lok=(19, "space_lok", 6), dantooine=(12, "space_dantooine", 3))
first.STATIONS.update({10: ((-5570, -5167, -5234), (-4966, -4606, -4666)), 6: ((-6235, -5341, 113), (-5475, -4690, 99)), 3: ((1359, -742, -5902), (1136, -620, -4934))})
first.OTHERS.update(yavin4=[], lok=[], dantooine=[])
first.WORDS += ["capture_started", "capture_phase_1", "capture_phase_2", "capture_phase_3", "capture_complete", "recovery_success", "target_disabled", "angry_disable", "first_attack",
                "outofrange", "outofrange_failed", "mission_complete", "trans_update", "transmission_received", "transmission_start", "destroy_escort", "abort"]

# A mission: what, name, space, and
#   escort: the ship, the waves;   ambush: who;   inspect: the ship, its guards, its cargo, whether one docks;   survival: the waves, seconds
#   recovery: the ship, its guards, the waves on its way;   assassinate: the ship, its guards, whether all of them have to go
#   destroy: who, how many, at how many places
# One begins after the other; an ambush that is lost begins again with what was before it.
TIE, INTERCEPTOR = "second_tie_fighter_tier2", "second_tie_interceptor_tier2"
XWING, Z95, YWING = "second_xwing_tier2", "second_z95_tier2", "second_ywing_tier2"
GHOST, OUTLAW, ENFORCER = "aynat_ghost_tier2", "aynat_outlaw_tier2", "aynat_enforcer_tier2"

NYM, NYMBOMBER = "second_nym_fighter_tier2", "second_nym_bomber_tier2"
DAGGER, HUTT, HUTTBOMBER = "second_dunelizard_tier2", "second_hutt_fighter_tier2", "second_hutt_bomber_tier2"
SUN = "second_blacksun_fighter_tier2"
SPEARHEAD, BWING, CADET, OLDYWING = "second_awing_tier1", "second_bwing_tier1", "second_xwing_tier1", "second_ywing_tier1"

# trainer, whom he follows, side, name of the quests, file of his talk; the assignments: missions, the part that one gets, and if there is anything special:
# 'skills', how many of this tier's he has before (or else as many as it is the how manieth), 'nothing': neither money nor faction points.
# 'teaches': how many of the tier's skills one has when one is through with him, 4 if not said; 'named': the first number of the quests
TRAINERS = [
    dict(npc=47244641589, after=47244641577, side="rebel", key="tatooine_rebel", file="yavin_rebel_trainer_2", name="Major Eker", assignments=[
        ([("escort", "yavin_rebel_13", "yavin4", "yavin_mission_1_freighter", [[(TIE, 2)], [(TIE, 2)], [(TIE, 3)], [(TIE, 2)]])], "shd_mission_reward_rebel_incom_k77"),
        ([("inspect", "yavin_rebel_14", "yavin4", "yavin_mission_2_shuttle", [(TIE, 2)], "patrol_routes", True)], "ddi_mission_reward_rebel_moncal_d22"),
        ([("inspect", "yavin_rebel_15", "lok", "yavin_mission_3_shuttle", [(TIE, 2)], "bomb_trigger", False), ("destroy_surpriseattack", "yavin_rebel_15", "lok", [(INTERCEPTOR, 3)])],
         "bst_mission_reward_rebel_novaldex_hypernova"),
        ([("escort", "yavin_rebel_16", "lok", "nym_smuggle_vessel", [[(INTERCEPTOR, 2)], [(INTERCEPTOR, 1)], [(INTERCEPTOR, 3)], [(INTERCEPTOR, 2)]])], "wpn_mission_reward_rebel_taim_ion_driver")]),
    dict(npc=47244641099, after=47244640491, side="imperial", key="naboo_imperial", file="naboo_imperial_trainer_2", name="Inquisitor Fa'Zoll", assignments=[
        ([("inspect", "naboo_imperial_tier2_1", "naboo", "mercenary_courier_tier2", [], "encrypted_documents", True)], "wpn_mission_reward_imperial_cygnus_starblaster"),
        ([("survival", "naboo_imperial_tier2_2", "dantooine", [[(XWING, 1)], [(Z95, 2)], [(YWING, 1)], [(XWING, 2)], [(Z95, 2)], [(YWING, 2)]], 300)], "arm_mission_reward_imperial_sfs_light_military"),
        ([("recovery", "naboo_imperial_tier2_3", "naboo", "colonel_hend_shuttle_tier3", [(Z95, 3)], [[(XWING, 1)], [(XWING, 2)]])], "bst_mission_reward_imperial_rss_ion_booster"),
        ([("assassinate", "naboo_imperial_tier2_4", "dantooine", "colonel_hend_shuttle_tier3", [("second_xwing_tier3", 1), (XWING, 2)], True)], "shd_mission_reward_imperial_rendili_dual_projector")]),
    dict(npc=47244640633, after=47244640631, side="privateer", key="naboo_privateer", file="naboo_privateer_trainer_2", name="Captain Kaydine", assignments=[
        ([("destroy", "naboo_privateer_13", "naboo", "aynat_ghost_tier1", 8, 2)], "wpn_mission_reward_neutral_hk_military_blaster"),
        ([("assassinate", "naboo_privateer_tier2_1a", "naboo", "aynat_enforcer_tier3", [(GHOST, 1)], False), ("assassinate", "naboo_privateer_tier2_1b", "naboo", "aynat_enforcer_tier3", [(GHOST, 2)], False),
          ("assassinate", "naboo_privateer_tier2_1c", "naboo", "aynat_enforcer_tier3", [(OUTLAW, 2)], True)], "bst_mission_reward_neutral_mandal_m_series"),
        ([("recovery", "naboo_privateer_14", "naboo", "aynat_yacht_tier3", [(ENFORCER, 1)], [[(ENFORCER, 1)]])], "shd_mission_reward_neutral_koensayr_ds23"),
        ([("escort", "naboo_privateer_15", "naboo", "rsf_prison_ship_tier2_naboo", [[(OUTLAW, 2)], [(ENFORCER, 2)]])], "ddi_mission_reward_neutral_sorosuub_w19")]),
    dict(npc=47244640377, after=47244641207, side="rebel", key="naboo_rebel", file="dantooine_rebel_trainer_2", name="Brother Vrovel", assignments=[
        ([("escort", "vortex_mission_1", "lok", "vortex_mission_1_finn_darktrin", [[(TIE, 1)], [(TIE, 2)]]), ("inspect", "vortex_mission_1", "lok", "vortex_mission_1_shuttle", [], "imperial_scientist", False),
          ("destroy_surpriseattack", "vortex_mission_1", "lok", [(INTERCEPTOR, 2)])], "shd_mission_reward_rebel_incom_k77"),
        ([("escort", "vortex_mission_2", "yavin4", "vortex_mission_2_scientist", [[(TIE, 2)], [(TIE, 2)], [(INTERCEPTOR, 2)]])], "ddi_mission_reward_rebel_moncal_d22"),
        ([("recovery", "vortex_mission_3", "yavin4", "prison_transport_imperial", [(INTERCEPTOR, 1)], [[(INTERCEPTOR, 1)], [(TIE, 2)]])], "bst_mission_reward_rebel_novaldex_hypernova"),
        ([("inspect", "vortex_mission_4", "dantooine", "vortex_mission_4_shuttle", [("vortex_mission_4_guard", 2)], "ship_starting_coordinates", True)], "wpn_mission_reward_rebel_taim_ion_driver")]),
    dict(npc=47244641579, after=47244640465, side="rebel", key="corellia_rebel", file="lok_rebel_trainer_2", name="Lady Viopa", assignments=[
        ([("inspect", "viopa_rebel_1", "lok", "viopa_mission_1_shuttle", [], "imperial_data", True), ("destroy_surpriseattack", "viopa_rebel_1", "lok", [(TIE, 3)])], "shd_mission_reward_rebel_incom_k77"),
        ([("escort", "viopa_rebel_2", "dantooine", "viopa_mission_2_smuggler", [[(TIE, 2)], [(INTERCEPTOR, 1)], [(TIE, 2)], [(INTERCEPTOR, 2)]])], "ddi_mission_reward_rebel_moncal_d22"),
        ([("recovery", "viopa_rebel_3", "lok", "viopa_mission_3_shuttle", [(TIE, 2)], [[(TIE, 2)], [(INTERCEPTOR, 2)]])], "bst_mission_reward_rebel_novaldex_hypernova"),
        ([("assassinate", "viopa_rebel_4", "lok", "viopa_mission_4_freighter", [(TIE, 4)], False)], "wpn_mission_reward_rebel_taim_ion_driver")]),
    dict(npc=47244640825, after=47513076059, side="imperial", key="tatooine_imperial", file="tatooine_imperial_trainer_2", name="Commander Oberhaur", teaches=3, assignments=[
        ([("inspect", "imperial_ss_1", "lok", "nym_lieutenant_tier2", [], "hostage_orders", True)], None),
        ([("recovery", "imperial_ss_2", "lok", "nym_prison_ship_tier2", [(NYM, 2)], [[(NYM, 2)], [(NYMBOMBER, 2)]])], "bst_mission_reward_imperial_rss_ion_booster"),
        ([("assassinate", "imperial_ss_3", "lok", "nym_capo_ship_tier2", [(NYM, 3)], True)], "arm_mission_reward_imperial_rss_special_durasteel")]),
    dict(npc=47244640419, after=47244640825, side="imperial", key="tatooine_imperial", named=4, file="tatooine_imperial_trainer_2b", name="Field Commander Alozen", assignments=[
        ([("inspect", "imperial_ss_4", "yavin4", "rebel_agent_tier3", [], "yavin_activity_log", True)], None, dict(skills=4)),
        ([("escort", "imperial_ss_5", "yavin4", "imperial_scan_freighter_tier2", [[(XWING, 2)], [(YWING, 2)], [(XWING, 2)]])], "wpn_mission_reward_imperial_cygnus_starblaster", dict(skills=4)),
        ([("recovery", "imperial_ss_6", "yavin4", "twilight_sun_tier1", [(XWING, 2)], [[(XWING, 2)], [(YWING, 2)]])], "shd_mission_reward_imperial_rendili_dual_projector", dict(skills=4))]),
    dict(npc=47244641575, after=47244640731, side="imperial", key="corellia_imperial", file="corellia_imperial_trainer_2", name="Prisk Kith'Vys", assignments=[
        ([("recovery", "corellia_imperial_16", "corellia", "freighterheavy_black_epsilon_tier2", [(DAGGER, 1)], [[(DAGGER, 1)]])], None, dict(skills=0, nothing=True)),
        ([("assassinate", "corellia_imperial_12", "corellia", "reb_diplomat_tier2", [(XWING, 3)], True)], "wpn_mission_reward_imperial_cygnus_starblaster", dict(skills=1)),
        ([("assassinate", "corellia_imperial_14", "corellia", "reb_bomber_leader_tier3", [(YWING, 3)], True)], "bst_mission_reward_imperial_rss_ion_booster", dict(skills=2)),
        ([("patrol", "corellia_imperial_15", "corellia"), ("destroy_surpriseattack", "corellia_imperial_15_split", "corellia", [(XWING, 2)])], "shd_mission_reward_imperial_rendili_dual_projector", dict(skills=3)),
        ([("inspect", "corellia_imperial_13", "corellia", "reb_smuggler_yt1300_tier2", [], "personnel_dossier", True)], None, dict(skills=4, nothing=True)),
        ([("assassinate", "corellia_imperial_17", "corellia", "reb_unmaned_xwing_tier2", [], False),
          ("survival", "corellia_tier2_final", "corellia", [[(SPEARHEAD, 1), (CADET, 1)], [(SPEARHEAD, 1), (OLDYWING, 1)], [(BWING, 1), (OLDYWING, 1)], [(SPEARHEAD, 1), (BWING, 1), (CADET, 1)]], 300)],
         "arm_mission_reward_imperial_rss_special_durasteel", dict(skills=4))]),
    dict(npc=47244640317, after=47244640315, side="privateer", key="corellia_privateer", file="corellia_privateer_trainer_2", name="Captain Rikkh", assignments=[
        ([("destroy", "corellia_privateer_13a", "lok", NYM, 2, 2)], "bst_mission_reward_neutral_mandal_m_series"),
        ([("inspect", "corellia_privateer_15", "lok", "nym_cannon_ship_tier2", [], "shipment_orders", True)], "shd_mission_reward_neutral_koensayr_ds23"),
        ([("assassinate", "corellia_privateer_tier2_4a", "dantooine", "second_hutt_transport_tier3", [(HUTT, 2), (HUTTBOMBER, 1)], False)], "ddi_mission_reward_neutral_sorosuub_w19"),
        ([("escort", "corellia_privateer_14", "yavin4", "second_freighter_tier2", [[(XWING, 2)], [("second_ywing_tier3", 2)]])], "wpn_mission_reward_neutral_hk_military_blaster")]),
    dict(npc=47513076701, after=47244640855, side="privateer", key="tatooine_privateer", file="tatooine_privateer_trainer_2", name="Talon Karrde", teaches=0, assignments=[
        ([("patrol", "tat_priv_quest_trans", "lok"), ("assassinate", "tat_priv_quest_trans", "lok", "corsair_behemoth_tier2", [("corsair_manowar_tier1", 3)], True)], None, dict(skills=0))]),
    dict(npc=47244640857, after=47513076701, side="privateer", key="tatooine_privateer", named=2, file="tatooine_privateer_trainer_shamdon", name="Shamdon Kree", assignments=[
        ([("assassinate", "tatooine_privateer_tier2_1a", "lok", "corsair_behemoth_tier3", [("corsair_manowar_tier2", 2)], False)], "wpn_mission_reward_neutral_hk_military_blaster"),
        ([("assassinate", "tatooine_privateer_tier2_2a", "dantooine", "second_tie_interceptor_tier3", [(TIE, 2)], True)], "bst_mission_reward_neutral_mandal_m_series"),
        ([("assassinate", "tatooine_privateer_tier2_3a", "yavin4", "blacksun_ace_s04_tier3", [(SUN, 2)], False)], "shd_mission_reward_neutral_koensayr_ds23"),
        ([("escort", "tatooine_privateer_tier2_4a", "tatooine", "second_freighter_tier2", [[(HUTT, 2)], [(HUTTBOMBER, 1)], [(HUTT, 2)]])], "ddi_mission_reward_neutral_sorosuub_w19")]),
]
# whom one is sent to on the ground, before a mission: quest, person, his conversation, the page it begins with; name, planet and place for the waypoint
ERRANDS = [("pilot/corellia_rebel_second_%d" % n, 47513085089, 2741, page, "Vrak", "corellia", -5237, 21, -2539) for n, page in ((2, 2), (4, 6))]
CREDITS, FACTION, EXPERIENCE = 5000, 75, 5000
FIRST_QUEST = 12100     # quest_definitions.quest_id
# what a part of a kind is worth: ship_found_values.kind
KINDS = {"shd": "shield", "ddi": "droid_interface", "bst": "booster", "arm": "armor", "wpn": "blaster"}
OTHER_KINDS = {"wpn_mission_reward_imperial_cygnus_starblaster": "disruptor", "wpn_mission_reward_rebel_taim_ion_driver": "ioncannon"}


def types():
    """The number of each part as a thing (item_types.id)."""
    with open(os.path.join(HERE, "../../mmoserverdb/migrations/286_ship_parts.sql")) as file:
        return {name: int(number) for number, name in re.findall(r"\((\d+), 'object/tangible/ship/components/\w+/shared_(\w+)\.iff'", file.read())}


def missions(folder):
    book, items, parts = first.Missions(folder), types(), []
    for n, t in enumerate(TRAINERS):
        for i, (chain, part, *special) in enumerate(t["assignments"]):
            special = special[0] if special else {}
            names = [m[0] + "/" + m[1] for m in chain]
            for j, (kind, name, space, *what) in enumerate(chain):
                at = first.Places(folder, space)
                turn, lift = 1 if (n + i + j) % 2 else -1, 350 * (i - 1)

                def place(a, b, c):
                    return at(a, b * turn, c + lift)

                then, again = names[j + 1] if j + 1 < len(chain) else "", names[j]
                goal, attackers, pause, prey, points, there, cargo, seconds = 0, 2, 30, (), (), [], "", 0
                if kind == "escort":
                    ship, waves = what
                    points = [place(2200, -2600, 200), place(3700, -900, 0), place(3700, 1500, -300), place(1900, 2900, 100)]
                    there = [(0, "ward", ship, 1)] + [(w + 1, "attacker", *k) for w, wave in enumerate(waves) for k in wave]
                elif kind == "patrol":
                    points = [place(1800, -900, 300), place(3000, 900, -200), place(2200, 2900, 300), place(700, 2200, -300)]
                elif kind == "destroy_surpriseattack":
                    again, there = names[j - 1], [(1, "attacker", *k) for k in what[0]]
                elif kind == "inspect":
                    ship, guards, cargo, docks = what
                    goal, points = int(docks), [place(2800, 1800, 300), place(4200, 200, 0), place(3600, -2200, -200)]
                    there = [(1, "target", ship, 1)] + [(1, "guard", *k) for k in guards]
                elif kind == "survival":
                    waves, seconds = what
                    pause, points = 20, [place(3000, 1200, 200)]
                    there = [(w + 1, "attacker", *k) for w, wave in enumerate(waves) for k in wave]
                elif kind == "recovery":
                    ship, guards, waves = what
                    seconds, points = 25, [place(3200, 2000, 400), place(4500, -200, 0), place(3800, -2600, 300), place(1700, -3600, -200)]
                    there = [(0, "target", ship, 1)] + [(0, "guard", *k) for k in guards] + [(w + 1, "attacker", *k) for w, wave in enumerate(waves) for k in wave]
                elif kind == "assassinate":
                    ship, guards, whole = what
                    goal, points = int(whole), [place(3300, 1800 - 400 * j, 500), place(4600, -300, 0), place(4000, -2800, 400), place(1800, -4200, -200), place(3600, -5600, 0)]
                    there = [(1, "target", ship, 1)] + [(1, "guard", *k) for k in guards]
                elif kind == "destroy":
                    ship, goal, places = what
                    pause, prey, points = 60, (ship, *SHIPS[ship][6:]), [place(2400, 1800, 0), place(2600, -2200, 300)][:places]
                    there = [(w + 1, "attacker", ship, 2) for w in range(places)]
                begins = book.mission(first.ZONES[space][1], kind, name, then, again, goal, attackers, pause, prey, points, there, (cargo, seconds))
                if j == 0:
                    beginning = begins
            brings = [("experience", "space_combat_general", 0, 0, EXPERIENCE, 0, 0)]
            if not special.get("nothing"):
                brings.insert(0, ("credits", "", 0, 0, CREDITS, 0, 0))
                if t["side"] != "privateer":
                    brings.append(("faction", t["side"], 0, 0, FACTION, 0, 0))
            if part:
                brings.append(("item", "", 26, items[part], 1, 0, 0))
                parts.append((items[part], OTHER_KINDS.get(part, KINDS[part[:3]])))
            how = "asks" if TALKS[n]["missions"][i][5] else "tells"
            book.assignment(t["npc"], i + 1, "pilot/%s_second_%d" % (t["key"], i + t.get("named", 1)), beginning, how, brings, (special.get("skills", i + 1),),
                            4 if i + 1 in TALKS[n].get("errands", {}) else 2)

    print("""-- The missions of the pilots' second trainers (docs/SPACE.md, "Missions"). Written by tools/reference/pilot_second_sql.py: edit that, not this. The missions and their texts are the
-- client's; who has them, whom one meets and what they bring is as the swganh wiki has it, with fewer ships; places, times and experience are reconstructed.
--
-- Needs migrations 311 and 320. Safe to run twice.
USE swganh;

ALTER TABLE space_missions
  MODIFY COLUMN kind ENUM('patrol','ambush','destroy','escort','assassinate','inspect','recovery','survival','delivery','bring','rescue','battle','destroyduty','escortduty','recoveryduty','rescueduty') NOT NULL,
  MODIFY COLUMN goal INT NOT NULL DEFAULT 0 COMMENT 'destroy: so many; assassinate: 1, the escort too; inspect: 1, one docks and fetches the cargo',
  ADD COLUMN IF NOT EXISTS cargo VARCHAR(40) NOT NULL DEFAULT '' COMMENT 'inspect: what the ship has, a key of string/en/space/cargo',
  ADD COLUMN IF NOT EXISTS seconds INT NOT NULL DEFAULT 0 COMMENT 'survival: so long; recovery: how long the capture takes';

-- 'after': the second trainers take on whom one of the first has sent.
ALTER TABLE pilot_trainers
  ADD COLUMN IF NOT EXISTS tier TINYINT UNSIGNED NOT NULL DEFAULT 1 COMMENT 'which of the skills he teaches: 1 are those after the novice',
  ADD COLUMN IF NOT EXISTS after BIGINT(20) UNSIGNED NOT NULL DEFAULT 0 COMMENT 'pilot_trainers.npc of the trainer before; 0: he is the first',
  ADD COLUMN IF NOT EXISTS teaches TINYINT UNSIGNED NOT NULL DEFAULT 4 COMMENT 'so many skills of the tier one has when one is through with him';
ALTER TABLE pilot_missions
  ADD COLUMN IF NOT EXISTS skills TINYINT UNSIGNED NOT NULL DEFAULT 0 COMMENT 'so many skills of the tier one has before it is offered';

CREATE TABLE IF NOT EXISTS pilot_errands (
  quest VARCHAR(64) NOT NULL COMMENT 'pilot_missions.quest: before it one speaks to somebody. Its steps: 1 to him, 2 back to the trainer, 3 in space, 4 to report',
  npc BIGINT(20) UNSIGNED NOT NULL COMMENT 'persistent_npcs.id',
  conversation INT NOT NULL COMMENT 'conversations.id',
  page INT NOT NULL COMMENT 'what he begins with; to others he says page 1',
  name VARCHAR(64) NOT NULL COMMENT 'of the waypoint',
  planet VARCHAR(32) NOT NULL COMMENT 'planet.name',
  x FLOAT NOT NULL,
  y FLOAT NOT NULL,
  z FLOAT NOT NULL,
  PRIMARY KEY (quest)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;
""")
    book.write(FIRST_QUEST, ("cargo", "seconds"), ("skills",))
    print("REPLACE INTO pilot_errands (quest, npc, conversation, page, name, planet, x, y, z) VALUES\n  %s;\n" % ",\n  ".join(
        "(%s, %d, %d, %d, %s, %s, %g, %g, %g)" % (text(q), npc, talk, page, text(name), text(planet), *at) for q, npc, talk, page, name, planet, *at in ERRANDS))
    print("""-- The ship parts are as good as the best of their level that are found.
INSERT INTO item_family_attribute_defaults (family_id, item_type_id, attribute_id, attribute_value, attribute_order, attribute_type)
  SELECT 26, p.item, a.id, CAST(ROUND(v.most, 2) AS CHAR), 10, 0
    FROM (SELECT 0 AS item, '' AS kind UNION ALL SELECT %s) p
    JOIN ship_found_values v ON (v.level = 4 AND v.kind = p.kind) JOIN attributes a ON (a.name = v.attribute)
  ON DUPLICATE KEY UPDATE attribute_value = VALUES(attribute_value);

INSERT INTO config_zone_scripts (planet_id, file, priority)
  SELECT p.planet_id, 'script/space/cargo.cs', 0 FROM planet p
   WHERE p.planet_id IN (SELECT zone FROM space_stations)
     AND NOT EXISTS (SELECT 1 FROM config_zone_scripts c WHERE c.planet_id = p.planet_id AND c.file = 'script/space/cargo.cs');
INSERT INTO config_zone_scripts (planet_id, file, priority)
  SELECT p.planet_id, 'script/space/errands.cs', 0 FROM planet p
   WHERE p.name IN (SELECT planet FROM pilot_errands)
     AND NOT EXISTS (SELECT 1 FROM config_zone_scripts c WHERE c.planet_id = p.planet_id AND c.file = 'script/space/errands.cs');""" % " UNION ALL SELECT ".join("%d, %s" % (n, text(k)) for n, k in parts))


#=========================
# what the trainers say
#=========================

# As TALKS in pilot_missions_sql.py, and besides: 'greet', the pilot's answer, 'welcome' for whom has not enough experience yet; 'no', 'bye'; 'other' for somebody else's pilot.
# The first of the four skills is learned before the first mission, and so on.
FIRST_TALK = 2729
MEET = 170      # event of the answer: asks
TALKS = [
    dict(  # Major Eker
        greet="928a5ee3", ask="f685a04e", welcome="97073639", no="2f9e3b7b", bye="d270ae31", other="5242f9d0", busy="f7f3ab80", given="c56973bf", thing=None, missions=[
            ("d8ffe780", "8e571bd6", "5fdfb6c3", "80d8485c", None, "b685e199", "837615b6", "35783339"),
            ("a760a737", "9b43a7ee", "cec991df", "80d8485c", ("8bdbd90b", "f9855bf1"), "9777c464", "c48841", "c9846d38"),
            ("c928423d", "47003e68", "a1f998fd", "cd0a60d4", ("2588496a", "b0753766"), "3c9ecbe9", "71bb443b", "865fdc7d"),
            ("18ac5f05", "3d419bc4", "1c128099", "d24a2285", ("b2e9d505", "81fb32f3"), "a86a8807", "813ee7df", "25670467")],
        learn=("434cf40e", "434cf40e", [("c6c91897", None, "895e16f4"), ("98d991e7", None, "895e16f4"), ("73ccefde", None, "895e16f4"), ("3c4ff185", None, "895e16f4")]),
        idle="82844140", move=("71f6ca11", ("214de988", "308630ef"), "9ec42807")),
    dict(  # Inquisitor Fa'Zoll
        greet="7c0ff63d", ask="696a6a00", welcome="131def5c", no="ae26c22", bye="49f3270b", other="a2cfa58e", busy="a59c7bd7", given="4682fc3c", thing=None, missions=[
            ("199bd27f", "51fe08f5", "d2fa677d", "4df61c15", ("483fa8ea", "5bb1e2"), "6e9c09c4", "1d5aba18", "5f0459fc"),
            ("6ca30e9d", "de5b2183", "3252d1a", "c602907a", None, "681fb295", "95dcb85a", "32701355"),
            ("de870f1", "3c9b80ee", "1d63bf5d", "4df61c15", ("6e39f51b", "b257ddf8"), "2ccef947", "96db4fc7", "196d2fe6"),
            ("e1b07878", "1f033c46", "d1fa21c", "c602907a", ("20b3aa70", "e17af774"), "a08c6dc4", "97d51490", "78c7dc33")],
        learn=("883a28d9", "883a28d9", [("594a07fa", None, "486da900"), ("be30f309", None, "241a34a1"), ("e73e5d21", None, "c4880407"), ("c76594d7", None, "31804e15")]),
        idle="d2f8399b", move=("49be19d2", ("f2cf68b3", "69ea2753"), "69ea2753")),
    dict(  # Captain Kaydine
        greet="464cfc61", ask="9560d48e", welcome="24d86e89", no="1c2b565d", bye="943f6352", other="7458c693", busy="e95a95a5", given="ff45f1fd", thing=None, missions=[
            ("168f5655", "86358e09", "3cef63a0", "dc649bb3", None, "afe7700f", "aa77ffde", "da8818c5"),
            ("4a743aa7", "a6c7fa2b", "c4ef0e93", "dc649bb3", None, "43148596", "b45e2166", "70287826"),
            (None, None, "130b925b", "4a1d2431", None, "a0c23472", "aa77ffde", "ef08027f"),
            ("ec671b3f", "1b428a9f", "2e7b17f3", "e42b260e", None, "afe7700f", "588f56b2", "287eca83")],
        learn=("76e6f264", "76e6f264", [("45b71b4d", None, "4aa3066e"), ("197f4f94", None, "8ad6a62e"), ("8f5942fa", None, "f32117e"), ("eff66f4d", None, "fd75abb")]),
        idle="eac39719", move=("aae78dca", ("32c46e00", "aa83c988"), "2d86b58b")),
    dict(  # Brother Vrovel
        greet="e14c4a10", ask="e788dfef", welcome="6ad1ad62", no="65c36194", bye="7c61dac0", other="87a97a09", busy="d0f52630", given="4c86e37b", thing=None, missions=[
            ("5b12c8f8", "9805ba81", "1e45ad6c", "92aee067", ("77213dae", "dad7c05e"), "f204572b", "b17504ae", "561c250a"),
            ("df11a579", "f2a21231", "ed422a6f", "9b43a7ee", None, "5a928bc", "900f01d1", "f11d138d"),
            ("4d4bd15c", "f520dc9f", "7dc6a3c6", "9b43a7ee", None, "e6de2bcb", "4d99132b", "74e55e9e"),
            ("ee59d5b1", "b74318f4", "49003628", "2c4789b", None, "d6450824", "235bfb27", "7088f02a")],
        learn=("c5b76777", "c5b76777", [("c6c91897", None, "820a0ee7"), ("98d991e7", None, "820a0ee7"), ("73ccefde", None, "820a0ee7"), ("3c4ff185", None, "820a0ee7")]),
        idle="b2e20726", move=("319cfac4", None, "319cfac4")),
    dict(  # Lady Viopa
        greet="15250124", ask="6bb0cb94", welcome="e58d7043", no="c1c28382", bye="163272c2", other="990019e5", busy="d356f8d", given="507b9d02", thing=None, missions=[
            ("258ff649", "95a207fe", "c91bccf0", "359d1c6c", ("d08d9709", "b9f9d416"), None, None, "61e761a4"),
            ("b2335add", "97f6ca14", "cafeab9", "16d870fe", None, None, None, "a3c6ae82"),
            ("3ae0bba3", "3a42c050", "3e303b17", "16d870fe", ("56285e36", "723b4288"), None, None, "9417b6d9"),
            ("106f742d", "5be79320", "2d07d661", "dce7fb", None, "662d6c41", "dcec6e65", "44170670")],
        errands={2: dict(sent=None, still="ccd0caab", back="64370a0d", tells="41ee99fd", then="a4ab00c9", flies=None),
                 4: dict(sent="386d56a1", still="ccd0caab", back="506ee957", tells="54179ba5", then="75e5035c", flies="9b2edf50")},
        learn=("53e43cdb", "53e43cdb", [("c6c91897", None, "5a954a3f"), ("98d991e7", None, "5a954a3f"), ("73ccefde", None, "5a954a3f"), ("3c4ff185", None, "5a954a3f")]),
        idle="9d922723", move=("5884fe0d", ("668e43a2", "a043fbc6"), "a043fbc6")),
    dict(  # Commander Oberhaur
        greet="eac44789", ask="a787fa2e", welcome="88311d58", no="ae26c22", bye="49f3270b", other="a784219e", busy="a59c7bd7", given="d4648675", thing=None, missions=[
            ("eda80412", "94999d7b", "7936c7db", "c64c7c75", ("712ea0b5", "f7876bb3"), "706c2e4c", "f432c46f", "263bc84b"),
            ("22461041", "d1be90a9", "5ea454fa", "91223b5c", ("1940763a", "cf8e92fc"), "23ca92a1", "ae061ee", "e27dc0f8"),
            ("350d8ffa", "6abf6436", "2f3095bd", "c64c7c75", None, "f91e446d", "e44ffcd2", "94a3f917")],
        learn=("883a28d9", "883a28d9", [("594a07fa", None, "486da900"), ("dbb5bf46", None, "8bd72bb5"), ("e73e5d21", None, "c4880407"), ("c76594d7", None, "31804e15")]),
        idle="311f2b4", move=("ed65d4cb", None, "1e3ab8f3")),
    dict(  # Field Commander Alozen
        greet="55289b72", ask="2eaae5bc", welcome="34b41ecc", no="ae26c22", bye="128d62a", other="ad3ca2e6", busy="4b074298", given="e6647df0", thing=None, missions=[
            ("957a3e29", "b84b366c", "e617e5c8", "38c83a93", None, "42e9d63a", "4d81d507", "847e12c5"),
            (None, None, "bf7cf7b8", "b6b25f13", None, "7e1391b7", "5365b13d", "7e1ae5f8"),
            ("395c2680", "16de6424", "9506a2bd", "1ff4247a", None, "b2d005b0", "9315388f", "54c421ec")],
        learn=("9893fb0", "9893fb0", [("594a07fa", None, "486da900"), ("dbb5bf46", None, "8bd72bb5"), ("e73e5d21", None, "c4880407"), ("c76594d7", None, "31804e15")]),
        idle="1d253370", move=("54c421ec", ("bf7bc308", "2f3bf1d8"), "10ee338d")),
    dict(  # Prisk Kith'Vys
        greet="74f9775d", ask="ceafaf0b", welcome="ee11d13c", no="25c6e073", bye="395e48e8", other="42aa1748", busy="ae8492d2", given="96e86218", thing=None, missions=[
            ("2ee19e18", "6ed7de92", "52841755", "8bf01045", ("e7f16de3", "683cbf70"), "cfb9fb6e", "88523765", "4ea4b48d"),
            ("8db61bfa", "69d014bc", "3dc996d2", "8bf01045", ("62b8eb46", "b0ab6617"), "e67a0734", "59894e66", "c4179a5d"),
            ("c52a69c1", "f37f3d1a", "b5a3714a", "8bf01045", None, "cfb9fb6e", "16439d46", "a70cef5"),
            ("1946850", "908955bc", "eb835e9e", "8bf01045", None, "9d96ae32", "8e613fca", "345e676a"),
            (None, None, "79813bfb", "8bf01045", None, "cfb9fb6e", "d4374209", "9f952cc3"),
            ("d9391d4a", "7ca4fcb8", "25edc644", "1d1f03a8", ("83bf02e8", "2fa7f312"), "b69b5bf4", "16439d46", "c4179a5d")],
        learn=("584a90f8", "584a90f8", [("be505897", None, "3f764ef1"), ("82fd8660", None, "cc4d7ea"), ("a872e9f9", None, "cc4d7ea"), ("9b4e084a", None, "c914798f")]),
        idle="ee11d13c", move=("be3a7e31", None, "be3a7e31")),
    dict(  # Captain Rikkh
        greet="5d262b71", ask="65c6992e", welcome="285c3698", no="80ccf8a6", bye="95667986", other="87bedbc6", busy="225d3518", given="f7394720", thing=None, missions=[
            (None, None, "81b96b70", "52467dab", None, "5e86fa24", "6f9a9967", "c16a57f5"),
            (None, None, "32103432", "3b2fdc7f", None, "1c0972b6", "aeca6ebc", "8416980e"),
            (None, None, "d8652774", "52467dab", None, "8e80e129", "6f9a9967", "e6e4f8fe"),
            (None, None, "b60183cf", "3b2fdc7f", None, "6adcde65", "501489d2", "3a126327")],
        learn=("584a90f8", "584a90f8", [("bf7ea071", None, "f43089c2"), ("737b617c", None, "f43089c2"), ("c6673868", None, "f43089c2"), ("aa58928c", None, "f43089c2")]),
        idle="285c3698", move=("a87fc3e8", None, "447b4291")),
    dict(  # Talon Karrde
        greet="89b061e3", ask="3f10da9d", welcome="810a7e7", no=None, bye=None, other="b50f6fd1", busy="e002e01a", given="bb6309e6", thing=None, missions=[
            (None, None, "810a7e7", "365a729a", ("e70a45c9", "4312ff91"), None, None, "9571c1b4")],
        learn=None, idle=None, move=("1169dea4", None, "1169dea4")),
    dict(  # Shamdon Kree
        greet="36bdb4df", ask="d14c381d", welcome="9839c24f", no="f3d46f0b", bye="66b1a06f", other="b4790825", busy="98adf66d", given="66b1a06f", thing=None, missions=[
            (None, None, "89555084", "c261cfae", None, "1b1dd9b4", "766563c7", "d9b1bd09"),
            (None, None, "666ebdc8", "c261cfae", None, "7cb248ee", "4362ba26", "2b2c40c1"),
            (None, None, "d70e2c34", "c261cfae", None, "f520ab35", "766563c7", "57adb96"),
            (None, None, "a07f4bc4", "c261cfae", None, "7cb248ee", "eca7c053", "dffe951a")],
        learn=("383435", "383435", [("45b71b4d", None, "d5a42663"), ("197f4f94", None, "d5a42663"), ("8f5942fa", None, "d5a42663"), ("eff66f4d", None, "d5a42663")]),
        idle="5ad49b89", move=("75d43a2b", None, "52e7e5e")),
]
HEARD_OUT = 179     # event: errands.cs


class LaterTalk(Talk):
    """What others say has the numbers after those of the first trainers."""

    def first_option(self, number):
        return 400000 + (number - FIRST_TALK) * 1000


def smuggler(talk):
    """Vrak, whom Lady Viopa sends one to twice (ERRANDS)."""
    talk.begin(ERRANDS[0][2], "Pilots' errand: lok_rebel_trainer_2_smuggler", "lok_rebel_trainer_2_smuggler")
    talk.page(1, "s_b02a22c2")
    for number, says, answer, event in ((2, "c5fc3d7a", "fca23d59", 0), (3, "a3c154e6", "d5132e66", 0), (4, "53a57295", "6541ff8b", HEARD_OUT), (5, "1106d288", None, 0),
                                        (6, "9b75f1f", "88fb9bcb", 0), (7, "bf37655b", "2387d3d7", 0), (8, "9da8a554", "edb238bc", 0), (9, "f7deed3b", "6789e90e", HEARD_OUT), (10, "cf66be5a", None, 0)):
        talk.page(number, "s_" + says, [("s_" + answer, event, number + 1)] if answer else [])


def talks(folder):
    talk = LaterTalk(os.path.join(folder, "string/en/conversation"))
    numbers = [FIRST_TALK + n for n in range(len(TRAINERS))]
    for number, t, s in zip(numbers, TRAINERS, TALKS):
        talk.begin(number, "Pilots' trainer: " + t["file"], t["file"])
        # the pages trainers.cs names: 1 to a new one, 2 when he has presented himself, 5 no, 6 to somebody else's pilot, 7 to one without a ship
        talk.page(1, "s_" + s["greet"], [("s_" + s["ask"], MEET, 2)])
        talk.page(2, "s_" + s["welcome"])
        talk.page(3, "", custom="-")
        talk.page(4, "", custom="-")
        talk.page(5, "s_" + s["bye"] if s["bye"] else "", custom="" if s["bye"] else "-")
        talk.page(6, "s_" + s["other"])
        talk.page(7, "", custom="Come back when you have a ship.")
        first.mission_pages(talk, s, s["no"] and "s_" + s["no"])
    print("""-- What the pilots' second trainers say (docs/SPACE.md, "Missions"). Written by tools/reference/pilot_second_sql.py: edit that, not this. The words are the client's
-- (string/en/conversation), who says which when is reconstructed.
--
-- Needs migrations 312 and 321. Safe to run twice; after 282 is run again this one has to be too.
USE swganh;
""")
    print("INSERT IGNORE INTO conversation_event_types (id, description) VALUES\n  (%d, 'pilots'' errand: has heard him out'),\n  (%d, 'pilots'' trainer: flies after his errand');" % (HEARD_OUT, first.FLY))
    first.write_talk(talk, numbers, 1)
    other = LaterTalk(talk.folder)
    smuggler(other)
    first.write_talk(other, [other.number], 1)
    print("\nREPLACE INTO conversations (id, description) VALUES\n  %s;" % ",\n  ".join(talk.names + other.names))
    skills = {"rebel": "pilot_rebel_navy_novice", "imperial": "pilot_imperial_navy_novice", "privateer": "pilot_neutral_novice"}
    kits = {"rebel": "prototype_z95", "imperial": "prototype_tiefighter", "privateer": "prototype_hutt_light"}
    print("\nREPLACE INTO pilot_trainers (npc, conversation, side, skill, kit, tier, after, teaches) VALUES\n  %s;" % ",\n  ".join(
        "(%d, %d, %s, %s, %s, 2, %d, %d)" % (t["npc"], n, text({"privateer": "neutral"}.get(t["side"], t["side"])), text(skills[t["side"]]), text(kits[t["side"]]), t["after"], t.get("teaches", 4)) for n, t in zip(numbers, TRAINERS)))
    print("""
-- They speak by script now, and people can talk to them.
UPDATE persistent_npcs SET family = 13 WHERE id IN (SELECT npc FROM pilot_trainers UNION SELECT npc FROM pilot_errands);
INSERT INTO persistent_npc_attributes (npc_id, attribute_id, value, `order`)
  SELECT t.npc, a.id, t.conversation, 0 FROM (SELECT npc, conversation FROM pilot_trainers UNION SELECT npc, conversation FROM pilot_errands) t JOIN attributes a ON a.name = 'base_conversation'
  ON DUPLICATE KEY UPDATE value = VALUES(value);""")


if __name__ == "__main__":
    if len(sys.argv) != 3 or sys.argv[2] not in ("ships", "missions", "talks"):
        sys.exit(__doc__)
    globals()[sys.argv[2]](sys.argv[1])
