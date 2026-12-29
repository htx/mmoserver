#!/usr/bin/env python3
"""Write the missions of the pilots' first trainers (docs/SPACE.md, "Missions").

    python3 -I tools/reference/pilot_missions_sql.py <extracted folder> ships    > mmoserverdb/migrations/310_mission_ships.sql
    python3 -I tools/reference/pilot_missions_sql.py <extracted folder> missions > mmoserverdb/migrations/311_pilot_missions.sql
    python3 -I tools/reference/pilot_missions_sql.py <extracted folder> talks    > mmoserverdb/migrations/312_pilot_mission_talks.sql
    python3 -I tools/reference/pilot_missions_sql.py <extracted folder> aces     > mmoserverdb/migrations/337_first_aces.sql

<extracted folder> has the client's datatables/space, string/en/spacequest and string/en/conversation (`tools/client/tre.py extract`).

From the client: the missions with their texts, how many points a patrol has, the names of the ships, everything that is said. From the
swganh wiki: which missions a trainer has in which order, whom one meets, credits, faction points and things for them. Reconstructed, our own
choice: where everything is, what the ships are worth, how the waves follow each other, the experience, and which line is said when.
"""

import math
import os
import re
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [HERE, os.path.join(HERE, "..", "client")]
import datatable  # noqa: E402
import stf  # noqa: E402
from space_pirates_sql import PART_COLUMNS, fields, part, text  # noqa: E402
from space_talks_sql import FIRST_CONVERSATION, FIRST_OPTION, TRAINERS, Talk  # noqa: E402

#=========================
# ships
#=========================

# kit, which is also its name in string/en/space/ship_names if there is no other at the end: chassis, model, side, how heavy, how far away a bolt hits it, strength
WEAK = (750, (55, 90), 36, 0.75, 60, (15, 45), 0.035)
# The aces of the fourth missions: a pilot of modest skill in the first ship wins about two times of three (docs/SPACE.md, "Missions").
LEADER = (2000, (110, 170), 40, 0.8, 250, (60, 150), 0.03)
# Whom a new pilot meets around a freighter or an ace, in a ship that has only what his trainer gave him.
CADET_SHIP = (420, (32, 52), 34, 0.7, 45, (10, 30), 0.045)
SHIPS = {
    "imp_tie_fighter_veteran_tier2": ("tiefighter_tier2", "tiefighter", "imperial", 1.0, 7, LEADER),
    "bestine_pirate_tier1": ("z95_tier1", "z95", "pirate", 1.0, 9, WEAK),
    "bestine_pirate_leader_tier2": ("z95_tier2", "z95", "pirate", 1.1, 9, LEADER),
    "reb_xwing_tier1": ("xwing_tier1", "xwing", "rebel", 1.2, 9, WEAK),
    "reb_xwing_cadet_tier1": ("xwing_tier1", "xwing", "rebel", 1.0, 9, WEAK),
    "reb_xwing_leader_tier2": ("xwing_tier2", "xwing", "rebel", 1.1, 9, LEADER),
    "reb_bwing_prototype_tier2": ("bwing_tier2", "bwing", "rebel", 1.3, 10, LEADER),
    "blacksun_ace_s04_tier2": ("blacksun_light_tier2", "blacksun_light_s04", "blacksun", 1.0, 8, LEADER),
    "hidden_daggers_eliminator_tier2": ("blacksun_light_tier2", "blacksun_light_s03", "pirate", 1.0, 8, LEADER),
    "cadet_tie_fighter_tier1": ("tiefighter_tier1", "tiefighter", "imperial", 1.0, 7, CADET_SHIP, "imp_tie_fighter_tier1"),
    "cadet_tie_bomber_tier1": ("tiebomber_tier1", "tiebomber", "imperial", 1.2, 10, CADET_SHIP, "imp_tie_bomber_tier1"),
    "cadet_raider_tier1": ("z95_tier1", "z95", "pirate", 1.0, 9, CADET_SHIP, "bestine_pirate_tier1"),
    "cadet_xwing_tier1": ("xwing_tier1", "xwing", "rebel", 1.1, 9, CADET_SHIP, "reb_xwing_tier1"),
    "cadet_z95_tier1": ("z95_tier1", "z95", "rebel", 1.0, 9, CADET_SHIP, "reb_z95_tier1"),
    "cadet_blacksun_fighter_tier1": ("blacksun_light_tier1", "blacksun_light_s01", "blacksun", 1.0, 8, CADET_SHIP, "blacksun_fighter_s01_tier1"),
    "cadet_blacksun_bomber_tier1": ("blacksun_medium_tier1", "blacksun_medium_s01", "blacksun", 1.2, 13, CADET_SHIP, "blacksun_bomber_s01_tier1"),
    "cadet_hidden_dagger_tier1": ("blacksun_light_tier1", "blacksun_light_s03", "pirate", 1.0, 8, CADET_SHIP, "hidden_daggers_enforcer_tier1"),
    # those that are flown with: they don't shoot
    "reb_freightermedium_tier1": ("freightermedium_tier1", "freightermedium", "rebel", 0, 28, None),
    "imp_freighterheavy_tatooine_tier1": ("freighterheavy_tier1", "freighterheavy", "imperial", 0, 34, None),
    "imp_freighterheavy_e62_tier1": ("freighterheavy_tier1", "freighterheavy", "imperial", 0, 34, None),
    "imp_freightermedium_explosives_tier1": ("freightermedium_tier1", "freightermedium", "imperial", 0, 28, None),
    "smuggler_freightermedium_tier1": ("freightermedium_tier1", "freightermedium", "smuggler", 0, 28, None),
    "freightermedium_tier1": ("freightermedium_tier1", "freightermedium", "neutral", 0, 28, None),
    "freighterheavy_tier1": ("freighterheavy_tier1", "freighterheavy", "neutral", 0, 34, None),
}
FREIGHTER = dict(points=9000, speed=28, turning=0.35)


def write_ships(folder, those):
    """The kits, their parts, and what they are like besides (space_npcs)."""
    names = dict(stf.read(os.path.join(folder, "string/en/space/ship_names.stf")))
    kits, parts, npcs = [], [], []
    for kit, (chassis, model, side, weight, radius, strength, *called) in those.items():
        name = called[0] if called else kit
        if name not in names:
            sys.exit("the client has no name for " + name)
        known = {str(r[0]) for r in datatable.read(os.path.join(folder, "datatables/space/ship_chassis_%s.iff" % chassis))[1]}
        turret = None
        if isinstance(strength, dict):      # no fighter: a gun in a turret, if it has any
            p, speed, turning, experience, credits, spread, turret = (strength[k] for k in ("points", "speed", "turning", "experience", "credits", "spread", "turret"))
        elif strength:
            points, damage, speed, turning, experience, credits, spread = strength
            p = points * weight
            speed, turning = speed / weight ** 0.25, turning / weight ** 0.4
        else:
            p, speed, turning, experience, credits, spread = FREIGHTER["points"], FREIGHTER["speed"], FREIGHTER["turning"], 0, (0, 0), 0.035
        gun = next((g for g in ("wpn_light_blaster", "wpn_incom_blaster") if g in known), None if strength is None else "wpn_light_blaster_green")
        small = dict(armor=p * 0.1, hits=p * 0.16)
        tier = int(chassis[-1])
        kits.append("(%s, %s, %s, '', '', 'space/ship_names', %s, %d, %d, '', 0)" % (text(kit), text(chassis), text("object/ship/shared_%s.iff" % model), text(name), p, radius))
        parts += [
            part(kit, 0, "rct_generic", mass=3000, output=9000, **small),
            part(kit, 1, "eng_incom_fusialthrust" if "eng_incom_fusialthrust" in known else "eng_generic", energy=1800, mass=3500, speed=speed, acceleration=10 + tier,
                 braking=14 + tier, yaw=turning, pitch=turning, roll=turning * 0.9, yaw_acceleration=turning * 1.6, pitch_acceleration=turning * 1.6,
                 roll_acceleration=turning, **small),
            part(kit, 2, "shd_generic", energy=1500, mass=2000, front=p * 0.42, back=p * 0.42, recharge=p * (0.011 if isinstance(strength, tuple) else 0.006), **small),
            part(kit, 4, "arm_generic", armor=p * 0.3, hits=p * 0.15, mass=1500),
            part(kit, 5, "arm_generic", armor=p * 0.3, hits=p * 0.15, mass=1500),
            part(kit, 6, "cap_generic", energy=1200, mass=1200, store=200, recharge=14 + tier, **small)]
        if strength and (turret or not isinstance(strength, dict)):
            slot, damage = turret or (12, damage)
            parts.append(part(kit, slot, gun, energy=900, mass=1500, min_damage=damage[0] * weight ** 0.5, max_damage=damage[1] * weight ** 0.5, on_shields=0.5, on_armor=0.5,
                              shot_energy=12, shot_seconds=0.9 - tier * 0.05, **small))
        npcs.append("(%s, %s, %s, %s, 1100, %d, %d, %d, %d, %d, %d, %g, %d)" % (
            text(kit), text(model if model[:4] == "frei" else "%s_tier%d" % (model, tier)), text(side), text("all" if strength else ""), experience * max(weight, 1), credits[0] * weight, credits[1] * weight,
            tier, 15 if strength else 0, tier == 1, spread, 20 if tier == 1 else 0))
    print("""REPLACE INTO ship_kits (kit, chassis, model, device_model, device_name, name_file, name_key, hull, radius, certificate, starter) VALUES
  %s;

DELETE FROM ship_kit_parts WHERE kit IN (%s);
INSERT INTO ship_kit_parts (%s) VALUES
  %s;

REPLACE INTO space_npcs (kit, type, side, enemy, sight, experience, min_credits, max_credits, part_level, part_percent, attackers, spread, pause_seconds) VALUES
  %s;""" % (",\n  ".join(kits), ", ".join(text(k) for k in those), ", ".join(PART_COLUMNS), ",\n  ".join(parts), ",\n  ".join(npcs)))


def ships(folder):
    print("""-- The ships of the pilots' missions (docs/SPACE.md, "Missions"): the client has their names, what they are worth is reconstructed. They are only where a
-- mission calls them. Written by tools/reference/pilot_missions_sql.py: edit that, not this.
--
-- Needs migration 296, and 305 for the yacht. Safe to run twice; after 305 is run again this one has to be too.
USE swganh;

-- A yacht is not for missions (update notes of 16 November 2004: "Your missions will no longer activate while you are flying in a SoroSuub Yacht").
ALTER TABLE ship_kits ADD COLUMN IF NOT EXISTS missions TINYINT UNSIGNED NOT NULL DEFAULT 1 COMMENT 'whether pilots'' missions begin and go on in it';
UPDATE ship_kits SET missions = 0 WHERE kit = 'sorosuub_space_yacht';
""")
    write_ships(folder, SHIPS)


#=========================
# missions
#=========================

ZONES = {"tatooine": (22, "space_tatooine", 9), "naboo": (20, "space_naboo", 7), "corellia": (10, "space_corellia", 1)}
STATIONS = {9: ((2311, -5872, 1865), (1959, -4979, 1581)), 7: ((-2491, 905, -6460), (-2134, 775, -5534)), 1: ((6519, -5373, -2600), (5781, -4765, -2305))}
OTHERS = {"tatooine": [], "naboo": [(6226, -4450, 484)], "corellia": [(-6348, -5274, -3956)]}

TIE, VETERAN = "imp_tie_fighter_tier1", "imp_tie_fighter_veteran_tier2"
SUN, SUNBOMBER = "blacksun_fighter_s01_tier1", "blacksun_bomber_s01_tier1"
RAIDER, XWING, CADET = "bestine_pirate_tier1", "reb_xwing_tier1", "reb_xwing_cadet_tier1"


def series(zone, side, patrol, hunt, second, escort, kill, ambush, prey, freighter, waves, target, guards):
    name = "%s_%s_" % (zone, side)
    return dict(zone=zone, side=side, patrol=name + patrol, ambushed=name + "1", hunt=name + hunt, second=second and name + second, escort=name + escort,
                kill=name + kill, ambush=ambush, prey=prey, freighter=freighter, waves=waves, target=target, guards=guards)


# in the order of the trainers in space_talks_sql.py. 'waves': who comes in each; 'prey': what is hunted, the first is what is met. The wiki has two or
# three of the ordinary ships in each wave and one to three guards: too many for the ship that a trainer gives.

def waves(one, other=None):
    return [[(one, 1)], [(one, 2)], [(other or one, 1)], [(one, 2)]]


SERIES = [
    series("tatooine", "rebel", "1", "3", "2", "2", "4", [(TIE, 3)], [TIE, "imp_tie_fighter_tier2", VETERAN, "cadet_tie_fighter_tier1"], "reb_freightermedium_tier1",
           waves("cadet_tie_fighter_tier1", "cadet_tie_bomber_tier1"), VETERAN, [("cadet_tie_fighter_tier1", 2)]),
    series("naboo", "rebel", "1", "2", "3", "3", "4", [(TIE, 3)], [TIE, "imp_tie_fighter_tier2", VETERAN, "cadet_tie_fighter_tier1"], "reb_freightermedium_tier1",
           waves("cadet_tie_fighter_tier1", "cadet_tie_bomber_tier1"), VETERAN, [("cadet_tie_fighter_tier1", 2)]),
    series("corellia", "rebel", "1", "2", "3", "3", "4", [(TIE, 3)], [TIE, "imp_tie_fighter_tier2", VETERAN, "cadet_tie_fighter_tier1"], "reb_freightermedium_tier1",
           waves("cadet_tie_fighter_tier1", "cadet_tie_bomber_tier1"), VETERAN, [("cadet_tie_fighter_tier1", 2)]),
    series("tatooine", "imperial", "1", "2", "3", "3", "4", [(RAIDER, 3)], [RAIDER, "bestine_pirate_leader_tier2", "cadet_raider_tier1"], "imp_freighterheavy_tatooine_tier1",
           waves("cadet_raider_tier1"), "bestine_pirate_leader_tier2", [("cadet_raider_tier1", 2)]),
    series("naboo", "imperial", "1", "2", "3", "3", "4", [(XWING, 2)], [CADET, XWING, "reb_xwing_tier2", "reb_xwing_leader_tier2", "cadet_xwing_tier1"], "imp_freighterheavy_e62_tier1",
           waves("cadet_z95_tier1", "cadet_xwing_tier1"), "reb_xwing_leader_tier2", [("cadet_xwing_tier1", 2)]),
    series("corellia", "imperial", "1", "2", None, "3", "4", [(XWING, 2)], [CADET, XWING, "reb_xwing_tier2", "reb_xwing_leader_tier2", "cadet_xwing_tier1"], "imp_freightermedium_explosives_tier1",
           waves("cadet_z95_tier1"), "reb_bwing_prototype_tier2", [("cadet_xwing_tier1", 2)]),
    series("tatooine", "privateer", "1", "2", "3", "3", "tier1_4a", [(SUN, 3)], [SUN, SUNBOMBER, "blacksun_ace_s04_tier2", "cadet_blacksun_fighter_tier1"], "smuggler_freightermedium_tier1",
           waves("cadet_blacksun_fighter_tier1"), "blacksun_ace_s04_tier2", [("cadet_blacksun_fighter_tier1", 2)]),
    series("naboo", "privateer", "1", "2", "3", "3", "tier1_4a", [(SUN, 3)], [SUN, SUNBOMBER, "blacksun_ace_s04_tier2", "cadet_blacksun_fighter_tier1"], "freightermedium_tier1",
           waves("cadet_blacksun_fighter_tier1", "cadet_blacksun_bomber_tier1"), "blacksun_ace_s04_tier2", [("cadet_blacksun_fighter_tier1", 2)]),
    series("corellia", "privateer", "1", "2", "3", "3", "tier1_4a", [(SUN, 3)], [SUN, SUNBOMBER, "blacksun_ace_s04_tier2", "cadet_blacksun_fighter_tier1"], "freighterheavy_tier1",
           waves("cadet_blacksun_fighter_tier1"), "hidden_daggers_eliminator_tier2", [("cadet_hidden_dagger_tier1", 2)]),
]

CREDITS, FACTION, EXPERIENCE = (100, 200, 500, 1000), (25, 50, 50, 75), (250, 500, 1000, 1500)
# item type for the third mission: for most, Wookiees, Ithorians; for the fourth
THINGS = {
    "rebel": ((1008, 803, 595), (26, 9063)),        # fighter flightsuit or multi-pocket bandolier; Incom ultralight plating
    "imperial": ((517, 724, 677), (7, 611)),        # TIE pilot bodysuit or double bandolier; TIE pilot helmet
    "privateer": ((1057, 1057, 1179), (26, 9095)),  # mercenary bandolier; MandalMotors light blaster
}
FIRST_QUEST = 12000     # quest_definitions.quest_id

# What the engine (data/script/space/missions.cs) can say, if the client has it.
WORDS = ["quest_update", "split_quest_alert", "complete", "arrived_at_loc", "found_loc", "attack_notify", "attack_stopped", "hello", "shields_depleted", "hull_half", "failed_destroy",
         "failed_protect", "failed_escape", "arrival_phase_1", "arrival_phase_2", "assassinate_success", "escort_remaining", "escort_wiped_out"]
WORDS += ["%s_%d" % (w, i) for w in ("reason", "panic", "goodbye", "taunt", "thanks") for i in range(1, 6)] + ["quest_patrol%d_t" % i for i in range(1, 10)]


FREIGHTER_WORDS = ("hello", "shields_depleted", "hull_half")
# the later trainers add to these: lines that name who speaks before a colon; kinds that have another name in the client's files
NAME_THEMSELVES = set()
KIND_NAMES = {"destroy_surpriseattack": "ambush"}


class Places:
    """Places near a station: so far away from the planet, to the side and up. Not in the rocks, nor near another station, nor where pirates see one."""

    def __init__(self, folder, zone):
        station, arrival = (STATIONS[ZONES[zone][2]])
        away = [a - s for a, s in zip(arrival, station)]
        size = math.hypot(*away)
        self.away = [a / size for a in away]
        side = [self.away[2], 0, -self.away[0]]
        size = math.hypot(*side)
        self.side = [a / size for a in side]
        self.up = [self.away[1] * self.side[2] - self.away[2] * self.side[1], self.away[2] * self.side[0] - self.away[0] * self.side[2],
                   self.away[0] * self.side[1] - self.away[1] * self.side[0]]
        self.arrival = arrival
        with open(os.path.join(HERE, "../../mmoserverdb/migrations/283_space_pirates.sql")) as file:
            pirates = re.findall(r"\((\d+), '\w+', (-?\d+), (-?\d+), (-?\d+), 600, ", file.read())
        self.rocks = fields(folder, "space_" + zone) + [((*station,), 900)] + [(o, 1200) for o in OTHERS[zone]]
        self.rocks += [([float(v) for v in p[1:]], 1500) for p in pirates if int(p[0]) == ZONES[zone][0]]

    def __call__(self, away, side, up):
        place = [a + away * self.away[i] + side * self.side[i] + up * self.up[i] for i, a in enumerate(self.arrival)]
        for _ in range(60):
            near = next(((r, size) for r, size in self.rocks if math.dist(place, r) < size + 400), None)
            if not near:
                break
            (middle, size), far = near, max(1, math.dist(place, near[0]))
            place = [m + (p - m) / far * (size + 420) for p, m in zip(place, middle)]
        if max(abs(p) for p in place) > 7600:
            sys.exit("outside: %s" % place)
        if any(math.dist(place, r) < size + 300 for r, size in self.rocks):
            print("too near to something: %s" % place, file=sys.stderr)
        return [round(p / 10) * 10 for p in place]


class Missions:
    """Collects the rows of missions and of the assignments they belong to."""

    def __init__(self, folder):
        self.folder = folder
        self.rows, self.points, self.called, self.quests, self.rewards, self.given = [], [], [], [], [], []
        self.missions, self.trainers = [], []

    def mission(self, zone, kind, name, then, again, goal, attackers, pause, prey, where, there, more=()):
        """'more': the values of further columns of space_missions."""
        path = "%s/%s" % (kind, name)
        words = dict(stf.read(os.path.join(self.folder, "string/en/spacequest", path + ".stf")))
        # a duty can have both, then the first of them speaks
        speaker = next((w for w in ("quest_update", "duty_update") if "%TO" in words.get(w, "")), None) if kind.endswith("_duty") else "quest_update"
        speaks = "%TO" in words.get(speaker, "")
        has = []
        for w in WORDS:
            line = words.get(w, "").strip()
            if line and (w not in ("quest_update", "duty_update") or (speaks and w == speaker)):
                # one that doesn't say who speaks
                named = "<" in line or w[:6] == "quest_" or w[:-1] in ("reason_", "panic_", "goodbye_", "thanks_", "capture_phase_1_", "capture_phase_2_", "rescue_phase_1_", "rescue_phase_2_") or w in FREIGHTER_WORDS or (
                    w in NAME_THEMSELVES and re.match(r"[^:<]{3,40}: ", line) is not None)
                has.append(w if named or not speaks or w[:-1] in ("taunt_", "dd_boss_taunt_") or w == speaker else w + "*")
        if kind == "patrol":
            wanted = sum(1 for w in has if w[:12] == "quest_patrol") or len(where)
            where = where[:wanted]
        quest = "spacequest/" + path
        self.rows.append("(%s)" % ", ".join([text(quest), text(KIND_NAMES.get(kind, kind)), text(zone), text(then and "spacequest/" + then), text("spacequest/" + again), str(goal), str(attackers),
                                             str(pause), text(" ".join(prey)), text(" ".join(has)), *(str(m) if isinstance(m, int) else text(m) for m in more)]))
        self.points.extend("(%s, %d, %d, %d, %d)" % (text(quest), i + 1, *p) for i, p in enumerate(where))
        self.called.extend("(%s, %d, %s, %s, %d)" % (text(quest), wave, text(role), text(kit), count) for wave, role, kit, count in there)
        self.quests.append((quest, True))
        self.missions.append(quest)
        return quest

    def assignment(self, trainer, number, quest, first, how, brings, more=(), step=2):
        """'brings', for 'step': kind, what, item family, item type, amount, one of, chosen. 'more': the values of further columns of pilot_missions."""
        self.quests.append((quest, False))
        self.given.append("(%s)" % ", ".join([str(trainer), str(number), text(quest), text(first), text(how), *map(str, more)]))
        self.rewards.append((quest, step, brings))
        if trainer not in self.trainers:
            self.trainers.append(trainer)

    def write(self, number, columns=(), given=()):
        """'number': of the first quest. 'columns', 'given': the further ones of space_missions and pilot_missions."""
        quests = self.quests
        print("DELETE FROM quest_rewards WHERE quest_id BETWEEN %d AND %d;" % (number, number + len(quests) - 1))
        print("REPLACE INTO quest_definitions (quest_id, name, repeatable, wait_seconds, journal_row, journal_list) VALUES\n  %s;" % ",\n  ".join(
            "(%d, %s, %d, 0, NULL, %s)" % (number + i, text(q), again, text(q) if again else "NULL") for i, (q, again) in enumerate(quests)))
        ids = {q: number + i for i, (q, _) in enumerate(quests)}
        # who chooses is the trainer: the first is for most, the second for Wookiees, the third for Ithorians. Bundles tell the same thing twice apart
        lines = []
        for q, step, brings in self.rewards:
            bundle = 0
            for n, (kind, what, family, item, amount, group, chosen) in enumerate(brings):
                bundle += chosen
                lines.append("(%d, %d, %d, %s, %s, %d, %d, %d, %d, %d, %d)" % (ids[q], step, n, text(kind), text(what), family, item, amount, group, chosen, bundle if chosen else 0))
        if lines:
            print("INSERT INTO quest_rewards (quest_id, step, place, kind, what, item_family, item_type, amount, one_of, chosen, bundle) VALUES\n  %s;\n" % ",\n  ".join(lines))
        mine = "mission IN (%s)" % ", ".join(text(m) for m in self.missions)
        for table, names, rows, which in (("space_missions", ", ".join(("mission, kind, zone, next, again, goal, attackers, pause_seconds, prey, words", *columns)), self.rows, mine),
                                          ("space_mission_points", "mission, number, x, y, z", self.points, mine), ("space_mission_ships", "mission, wave, role, kit, ships", self.called, mine),
                                          ("pilot_missions", ", ".join(("trainer, number, quest, first, report", *given)), self.given, "trainer IN (%s)" % ", ".join(map(str, self.trainers)))):
            if rows or self.trainers:
                print("DELETE FROM %s WHERE %s;" % (table, which))
            if rows:
                print("INSERT INTO %s (%s) VALUES\n  %s;\n" % (table, names, ",\n  ".join(rows)))


def missions(folder):
    book = Missions(folder)
    for s, trainer in zip(SERIES, TRAINERS):
        zone = ZONES[s["zone"]][1]
        at = Places(folder, s["zone"])
        # each side flies its own way
        side = {"rebel": 1, "imperial": -1, "privateer": 1}[s["side"]]
        lift = {"rebel": 0, "imperial": 0, "privateer": 1400}[s["side"]]

        def place(a, b, c):
            return at(a, b * side, c + lift)

        def mission(*what):
            return book.mission(zone, *what)

        firsts = []
        patrol, ambush = "patrol/" + s["patrol"], "destroy_surpriseattack/" + s["ambushed"]
        firsts.append(mission("patrol", s["patrol"], ambush, patrol, 0, 0, 0, (),
                              [place(1500, 300, 200), place(2900, 1500, -300), place(2300, 3300, 400), place(700, 2400, -200)], ()))
        mission("destroy_surpriseattack", s["ambushed"], "", patrol, 0, 1, 0, (), (), [(1, "attacker", *k) for k in s["ambush"]])
        hunting = [place(1800, -600, 0), place(3500, 400, 500), place(3000, 2600, -500), place(1000, 3300, 500), place(400, -2700, -300)]
        firsts.append(mission("destroy", s["hunt"], "", "destroy/" + s["hunt"], 4, 1, 90, s["prey"], hunting[:4 if s["side"] == "imperial" and s["zone"] == "tatooine" else 5],
                              [(i + 1, "attacker", s["prey"][0], 1 + i % 2) for i in range(5)]))
        escort = "escort/" + s["escort"]
        if s["second"]:
            firsts.append(mission("patrol", s["second"], escort, "patrol/" + s["second"], 0, 0, 0, (),
                                  [place(1300, -900, -300), place(2500, -2300, 200), place(1300, -3700, 400), place(300, -2600, -200)], ()))
        way = [place(2600, -3400, 300), place(3900, -1400, 0), place(3800, 1200, -300), place(2000, 2600, 100)]
        first = mission("escort", s["escort"], "", escort, 0, 1, 35, (), way,
                        [(0, "ward", s["freighter"], 1)] + [(i + 1, "attacker", *k) for i, wave in enumerate(s["waves"]) for k in wave])
        if not s["second"]:
            firsts.append(first)
        firsts.append(mission("assassinate", s["kill"], "", "assassinate/" + s["kill"], 0, 1, 0, (),
                              [place(3300, 1800, 500), place(4600, -300, 0), place(4000, -2800, 400), place(1800, -4200, -200), place(3600, -5600, 0)],
                              [(1, "target", s["target"], 1)] + [(1, "guard", *k) for k in s["guards"]]))

        for i, first in enumerate(firsts):
            # its last step is the way back to the trainer
            quest = "pilot/%s_%s_%d" % (s["zone"], s["side"], i + 1)
            brings = [("credits", "", 0, 0, CREDITS[i], 0, 0), ("experience", "space_combat_general", 0, 0, EXPERIENCE[i], 0, 0)]
            if s["side"] != "privateer":
                brings.append(("faction", s["side"], 0, 0, FACTION[i] if (s["zone"], s["side"], i) != ("corellia", "imperial", 1) else 25, 0, 0))
            clothes, last = THINGS[s["side"]]
            if i == 2:
                brings += [("item", "", 7, t, 1, 1, 1) for t in clothes]
            elif i == 3:
                brings.append(("item", "", *last, 1, 0, 0))
            book.assignment(trainer["npc"], i + 1, quest, first, report(TRAINERS.index(trainer), i), brings)

    print("""-- The missions of the pilots' first trainers (docs/SPACE.md, "Missions"). Written by tools/reference/pilot_missions_sql.py: edit that, not this. The missions, their
-- texts and the number of a patrol's points are the client's; who is met and what they bring is as the swganh wiki has it; where everything is, the
-- experience and the times are reconstructed.
--
-- Needs migrations 250 and 310. Safe to run twice.
USE swganh;

CREATE TABLE IF NOT EXISTS space_missions (
  mission VARCHAR(64) NOT NULL COMMENT 'quest_definitions.name, and the quest of the client''s journal',
  kind ENUM('patrol','ambush','destroy','escort','assassinate') NOT NULL,
  zone VARCHAR(32) NOT NULL COMMENT 'planet.name',
  next VARCHAR(64) NOT NULL DEFAULT '' COMMENT 'begins when this one is done',
  again VARCHAR(64) NOT NULL DEFAULT '' COMMENT 'begins when this one has failed',
  goal INT NOT NULL DEFAULT 0 COMMENT 'destroy: so many',
  attackers INT NOT NULL DEFAULT 0 COMMENT 'so many attack the pilot at a time at most; 0: all',
  pause_seconds INT NOT NULL DEFAULT 0 COMMENT 'escort: before the next wave; destroy: before there are others at the same place',
  prey VARCHAR(255) NOT NULL DEFAULT '' COMMENT 'destroy: what counts, ship_kits.kit',
  words VARCHAR(1200) NOT NULL DEFAULT '' COMMENT 'which of the texts the client has; with a star: it doesn''t say who speaks',
  PRIMARY KEY (mission)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

CREATE TABLE IF NOT EXISTS space_mission_points (
  mission VARCHAR(64) NOT NULL,
  number TINYINT UNSIGNED NOT NULL COMMENT 'patrol: in this order; destroy: where they are; escort and assassinate: where the ship is met, then its way',
  x FLOAT NOT NULL,
  y FLOAT NOT NULL,
  z FLOAT NOT NULL,
  PRIMARY KEY (mission, number)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

CREATE TABLE IF NOT EXISTS space_mission_ships (
  mission VARCHAR(64) NOT NULL,
  wave TINYINT UNSIGNED NOT NULL COMMENT 'escort: which wave; destroy: at which point',
  role ENUM('attacker','ward','target','guard') NOT NULL,
  kit VARCHAR(40) NOT NULL COMMENT 'space_npcs.kit',
  ships TINYINT UNSIGNED NOT NULL DEFAULT 1,
  PRIMARY KEY (mission, wave, role, kit)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

CREATE TABLE IF NOT EXISTS pilot_missions (
  trainer BIGINT(20) UNSIGNED NOT NULL COMMENT 'pilot_trainers.npc',
  number TINYINT UNSIGNED NOT NULL COMMENT 'one after the other',
  quest VARCHAR(64) NOT NULL COMMENT 'quest_definitions.name: step 1 in space, step 2 back to the trainer',
  first VARCHAR(64) NOT NULL COMMENT 'space_missions.mission: what it begins with',
  report ENUM('asks','tells','goes_on') NOT NULL DEFAULT 'asks' COMMENT 'back at the trainer: he asks for the report; he knows; he knows and has the next one',
  PRIMARY KEY (trainer, number)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;
""")
    book.write(FIRST_QUEST)
    print("""-- The ship parts among the rewards are as good as the best of their level that are found; clothes are whole.
INSERT INTO item_family_attribute_defaults (family_id, item_type_id, attribute_id, attribute_value, attribute_order, attribute_type)
  SELECT 26, t.id, a.id, CAST(ROUND(v.most, 2) AS CHAR), 10, 0 FROM item_types t
    JOIN ship_components c ON (c.model = t.object_string) JOIN ship_found_values v ON (v.level = 1 AND v.kind = IF(c.type = 'armor', 'armor', 'blaster')) JOIN attributes a ON (a.name = v.attribute)
   WHERE t.id IN (9063, 9095)
  ON DUPLICATE KEY UPDATE attribute_value = VALUES(attribute_value);
UPDATE item_family_attribute_defaults d JOIN attributes a ON (a.id = d.attribute_id) SET d.attribute_value = '1000/1000'
 WHERE a.name = 'condition' AND d.attribute_value = '###/###' AND d.family_id = 7 AND d.item_type_id IN (1008, 803, 595, 517, 724, 677, 1057, 1179);

INSERT INTO config_zone_scripts (planet_id, file, priority)
  SELECT p.planet_id, 'script/space/missions.cs', 0 FROM planet p
   WHERE p.planet_id IN (SELECT zone FROM space_stations)
     AND NOT EXISTS (SELECT 1 FROM config_zone_scripts c WHERE c.planet_id = p.planet_id AND c.file = 'script/space/missions.cs');""")


#=========================
# what the trainers say
#=========================

# events of the answers: data/script/space/trainers.cs
ACCEPT, REPORT, TRAIN, FLY = 173, 174, 175, 183
# the pages trainers.cs names; 1 to 7 are in space_talks_sql.py. The missions' begin at 10, six for each: offer, briefing, an answer, report, thanks,
# and thanks for those whom the clothes don't fit
BUSY, ASSIGNED, MISSION, FIRST_SKILL, NEXT_SKILL, ABOUT, LEARNED, IDLE, TRANSFER, WHERE_TO, AWAY, THING = 8, 9, 10, 34, 35, 36, 40, 44, 45, 46, 47, 48
LAST = 49
# those who have an errand before a mission: three each for the first four, what he says when one is back, still there?, and back; then the fifth mission and so on
ERRAND, FIFTH = 50, 62

# For each trainer: 'no' to say no, 'busy' while a mission is on, 'given' after one is taken. 'missions': offer (None: he comes to the point at once),
# the pilot's yes, briefing, the pilot's word when he takes it, [question, answer], then back: what he asks (None: he knows already), the pilot's report,
# thanks (None: he goes on with the next; two: for whom the clothes don't fit). 'thing': what is it?, the clothes, the bandolier. 'learn': first, later, and for
# starships, weapons, procedures and droid: the pilot's wish, what he is told about it (or None), what he hears when he has learned it.
# 'idle': not enough experience. 'move': he is to go to another trainer, [where?, there], and what he hears when he is still about.
EXPLAINED = [("5e3cf461", "438b2349", "7c8aca1b"), ("577aca95", "a4c65e0b", "7c8aca1b"), ("40f3848e", "2e48b5f1", "7c8aca1b"), ("a57e647c", "df76b2e8", "7c8aca1b")]
TALKS = [
    dict(  # Da'la Socuna
        busy="e31d65b7", given="c19ed115", thing=("8be95ab4", "5b4a6885", "f4642ca3"), missions=[
            ("b3408be1", "6bb935f1", "8720792f", "ffb79794", ("658f174d", "6360ad02"), "2c052357", "11327023", "e03d1a04"),
            ("406f8d3e", "7d15be50", "8001a590", "ffb79794", ("57a53dcf", "f1147d11"), "2c052357", "6d7d5f1b", "463f3bbc"),
            ("bda1eb17", "b3e9c738", "ab640430", "ffb79794", None, "2c052357", "9109c202", "4c1acfbf"),
            ("ae1edd02", "7d15be50", "2f0da72f", "ffb79794", ("87a8cca7", "8916a30"), "2c052357", "67104689", "16949037")],
        learn=("6221bd32", "2c8ee9d", [("26970ef", None, "c7afc225"), ("d912490", None, "d5bc59d9"), ("8c272224", None, "96e50d8"), ("9480f430", None, "c93f1cdc")]),
        idle="c5ac7e76", move=("63642f8", ("1809c6fc", "2b43e56e"), "2e56f341")),
    dict(  # V3-FX
        busy="e31d65b7", given="6b490480", thing=None, missions=[
            ("79a06a16", "b04f2893", "4d3c3acd", "90377ed4", ("658f174d", "1137ccd7"), "f14340ef", "85fcdc55", "7ad400bc"),
            ("36fa01ee", "6fb5a316", "314a123f", "90377ed4", ("8995f223", "576d5b2a"), "85e2e26d", "7d4a858e", "45e27f53"),
            ("b0047226", "b04f2893", "b5caf1b6", "90377ed4", None, "85e2e26d", "73edb45", ("1fb7129c", "9490adec")),
            ("999f2284", "6fb5a316", "47ce8fc2", "90377ed4", ("87a8cca7", "ee82c4c3"), "61836246", "a994ca63", "76fb5d49")],
        learn=("6f3e9d4b", "838cca30", [("26970ef", None, "83cb5e35"), ("3fa70900", None, "c5dca41d"), ("8c272224", None, "145a9b15"), ("9480f430", None, "98a1c60d")]),
        idle="400d7391", move=("2e5c9032", ("8334632", "ae8026b4"), "b7b55289")),
    dict(  # Kreezo
        busy="790cea65", given="c19ed115", thing=("1c8bddbb", "420fb842", "88620d24"), missions=[
            ("ae0c01b4", "b4bce31a", "53d2df67", "b897f5e1", ("8c2c48a7", "b975d6db"), "e2d918c4", "43a157c9", "4b1458bf"),
            ("282d2761", "c999ae60", "b20c776b", "b897f5e1", ("ad33f74a", "7c899d3e"), "9f5447cf", "c4e77d66", "42ab2360"),
            ("aa03098a", "af95b1e2", "51398083", "b897f5e1", ("bccfa654", "86cd4fa8"), "bb9e839f", "9df39ab2", "7bebfa97"),
            ("75a759b0", "c1b9a6e", "3de34560", "b897f5e1", ("87a8cca7", "6d453fbf"), "7fcd3228", "20ef9c42", "29f6dd14")],
        learn=("246d08d7", "a0f35e59", [("26970ef", None, "c903d01a"), ("3fa70900", None, "6929ad0f"), ("8c272224", None, "4cccd3f2"), ("9480f430", None, "7fd68073")]),
        idle="64977077", move=("b2b30e20", ("dda9e202", "d828284a"), "24d9c943")),
    dict(  # Lt. Akal Colzet
        busy="8c262163", given="c19ed115", thing=None, missions=[
            ("b3408be1", "8efde2ae", "6988fd93", "5c5b19e2", None, "36b3ba5a", "b3753189", "ffd5b6f7"),
            ("f7913cae", "9bcd2229", "5c8922d8", "c08929f2", None, "b9173bca", "d09c1ecb", "bb4e17d0"),
            (None, None, "853678d0", "6d8d3e00", None, "311a3b47", "52b712dc", ("13195064", "601e26c5")),
            ("5ce97ee2", "8efde2ae", "7279069a", "7e347138", None, "83fa9322", "e12b6418", ("b8f011dc", "247ae5a6"))],
        learn=("bb6caa54", "bb6caa54", EXPLAINED), detail=("c6d9f61", "786f3cf7"),
        idle="8e66d267", move=("9465e2c7", ("de76730a", "93b4f46e"), "2e935a2c")),
    dict(  # Lt. Barn Sinkko
        busy="8c262163", given="c19ed115", thing=None, missions=[
            ("b3408be1", "6047677", "859cd287", "4aa87431", None, "76892f68", "3a1ddc14", "916fe685"),
            ("c15ca8cc", "5bc07030", "e1147f5d", "2ddcdfff", None, "e106780b", "add5962c", "11dce039"),
            ("a6e045f3", "78d92576", "eb4bd86c", "6f12f083", None, "b6683056", "fe5a7681", ("1110cd35", "69a4d9f8")),
            (None, None, "368fd90b", "b6b25f13", None, "ec04a9b3", "e12b6418", ("b8f011dc", "247ae5a6"))],
        learn=("366e0c62", "366e0c62", [EXPLAINED[0], ("527c6359", "754edf1d", "7c8aca1b"), *EXPLAINED[2:]]), detail=("c6d9f61", "786f3cf7"),
        idle="8e66d267", move=("56dbc789", ("1e9a88a8", "1cfc4684"), "1fa7fe89")),
    dict(  # Hakasha Sireen
        busy="4b074298", given="c006779f", thing=None, missions=[
            ("5a48897a", "5bd69df6", "82040511", "34089768", None, "2559ccf6", "334f003c", "1345d43f"),
            ("27c9aa85", "4b5d9495", "11c38900", "7839f2d4", None, "95797708", "fa187bb6", "3599ff41"),
            ("a60c6c26", "7c1600a", "8dec57cb", "25042a7a", ("1ca122f0", "42a16c5f"), "885decf4", "659a2365", ("1d1dfdd3", "240aee17")),
            ("fbd7d1ba", "96682689", "540bd789", "ffba9145", ("801033a0", "3bcb2c4a"), "293e6269", "6372912d", ("83dc5be7", "23580c13"))],
        learn=("444df4b9", "444df4b9", [*EXPLAINED[:2], ("fb13007f", "2e48b5f1", "7c8aca1b"), EXPLAINED[3]]), detail=("c6d9f61", "786f3cf7"),
        idle="7bff5a7f", move=("f85e6621", ("32c46e00", "aac65592"), "62ce5e6e")),
    dict(  # Dravis
        busy="c30fda16", given="70421509", thing=None, missions=[
            (None, None, "95df6b05", "1adbadc4", None, None, None, None),
            (None, None, "25669048", "1adbadc4", None, None, None, "1f0c9843"),
            (None, None, "25cf6221", "1adbadc4", None, None, None, "b34a0dd2"),
            (None, None, "2a8b0366", "1adbadc4", None, None, None, "66ef1520")],
        learn=("605d90db", "ae220ebc", [("3818dc2a", None, "2b94498c"), ("3fa70900", None, "9690c2f9"), ("7d57477f", None, "4a441e77"), ("9480f430", None, "35a591ea")]),
        idle="e5c453e0", move=("be1beb37", ("111621e7", "d3d66c68"), "c30fda16")),
    dict(  # Captain Dinge
        busy="61036267", given="8853a92c", thing=("1c8bddbb", "d05d7112", "d05d7112"), missions=[
            (None, None, "904d71cf", "ea059f38", None, None, None, "5df0371b"),
            (None, None, "bcdb501b", "ea059f38", None, None, None, "3d6c25c7"),
            (None, None, "c29502", "ea059f38", None, None, None, "cd397d97"),
            (None, None, "966bc2b6", "ea059f38", None, None, None, "6ea4aa1e")],
        learn=("122b0165", "5e36283d", [("e94f494b", None, "cd72f93"), ("939b6844", None, "cd72f93"), ("ac00d21e", None, "cd72f93"), ("1726d8a5", None, "cd72f93")]),
        idle="f4245779", move=("7c4368e", ("60c4f974", "919029b"), "919029b")),
    dict(  # Sergeant Rhea
        busy="333f5da9", given="9e5f75be", thing=None, missions=[
            (None, None, "cc53ba8f", "4a1d2431", None, None, None, None),
            (None, None, "4801be96", "4a1d2431", None, None, None, "926359dd"),
            (None, None, "964fb39a", "4a1d2431", None, None, None, "f8026f5d"),
            (None, None, "8e1ed7f0", "4a1d2431", None, None, None, "dc993cdb")],
        learn=("46ea46ad", "5e6c7400", [("c06c7aa9", None, "db7653ed"), ("d1431f95", None, "db7653ed"), ("8523e1fc", None, "db7653ed"), ("b7fc5e5d", None, "db7653ed")]),
        idle="e5c453e0", move=("cd44e585", None, "333f5da9")),
]


def report(trainer, number):
    """How a trainer hears of a mission (pilot_missions.report)."""
    *_, asks, _, thanks = TALKS[trainer]["missions"][number]
    return "asks" if asks else "tells" if thanks else "goes_on"


def mission_pages(talk, s, no):
    """The pages of a trainer from BUSY on; 'no': the pilot's word when he doesn't want to."""
    pages = {}

    def page(number, key, answers=()):
        pages[number] = ("s_" + key, [(a if a[:2] in ("s_", "=N") else "s_" + a, event, then) for a, event, then in answers])

    page(BUSY, s["busy"])
    page(ASSIGNED, s["given"])
    for i, (offer, yes, brief, takes, question, asks, tells, thanks) in enumerate(s["missions"]):
        at = MISSION + 6 * i if i < 4 else FIFTH + 6 * (i - 4)
        errand = s.get("errands", {}).get(i + 1)
        refuses = [(no, 0, 5)] if no else []
        answers = [(takes, ACCEPT, at + 2 if errand and errand["sent"] else ASSIGNED)] + refuses
        page(at + 1, brief, ([(question[0], 0, at + 2)] if question else []) + answers)
        if offer:
            page(at, offer, [(yes, 0, at + 1)] + refuses)
        else:
            pages[at] = pages[at + 1]
        if question:
            page(at + 2, question[1], answers)
        if errand:
            if errand["sent"]:
                page(at + 2, errand["sent"])
            go = ERRAND + 3 * i
            page(go + 1, errand["still"])
            # he flies after the pilot's word, or after what the trainer has to say to it
            page(go + 2, errand["back"], [(errand["tells"], 0 if errand["flies"] else FLY, go)])
            page(go, errand["then"], [(errand["flies"], FLY, ASSIGNED)] if errand["flies"] else [])
        if asks:
            page(at + 3, asks, [(tells, REPORT, at + 4)])
        if thanks:
            for k, line in enumerate(thanks if isinstance(thanks, tuple) else (thanks, thanks)):
                page(at + 4 + k, line, [(s["thing"][0], 0, THING + k)] if s["thing"] and i == 2 else [])
    earliest, later, wishes = s["learn"] or (None, None, [])
    answers = [(wish, 0, ABOUT + i) if about else (wish, TRAIN + i, LEARNED + i) for i, (wish, about, _) in enumerate(wishes)]
    if wishes:
        page(FIRST_SKILL, earliest, answers)
        page(NEXT_SKILL, later, answers)
        page(IDLE, s["idle"])
    for i, (_, about, learned) in enumerate(wishes):
        if about:
            page(ABOUT + i, about, [(s["detail"][0], TRAIN + i, LEARNED + i), (s["detail"][1], 0, NEXT_SKILL)])
        page(LEARNED + i, learned)
    moves, where, away = s["move"]
    page(TRANSFER, moves, [(where[0], 0, WHERE_TO)] if where else [])
    if where:
        page(WHERE_TO, where[1])
    page(AWAY, away)
    if s["thing"]:
        page(THING, s["thing"][1])
        page(THING + 1, s["thing"][2])
    # the server counts the pages: none may be left out
    for number in range(BUSY, max(LAST, *pages) + 1):
        if number in pages:
            talk.page(number, *pages[number])
        else:
            talk.page(number, "", custom="-")


def write_talk(talk, numbers, least):
    """Of these conversations the pages from 'least' on."""
    at = [n - FIRST_CONVERSATION for n in numbers]
    print("""DELETE FROM conversation_pages WHERE conversation_id BETWEEN %d AND %d AND page >= %d;
DELETE FROM conversation_option_batches WHERE id BETWEEN %d AND %d AND id %% 100 >= %d;
DELETE FROM conversation_options WHERE %s;
""" % (numbers[0], numbers[-1], least, FIRST_OPTION + 100 * at[0], FIRST_OPTION + 100 * at[-1] + 99, least,
       " OR ".join("id BETWEEN %d AND %d" % (talk.first_option(n) + 10 * least, talk.first_option(n) + 999) for n in numbers)))
    events = [(ACCEPT, "pilots' trainer: takes the mission"), (REPORT, "pilots' trainer: reports")]
    events += [(TRAIN + i, "pilots' trainer: learns " + w) for i, w in enumerate(("starships", "weapons", "procedures", "droid"))]
    print("INSERT IGNORE INTO conversation_event_types (id, description) VALUES\n%s;" % ",\n".join("  (%d, %s)" % (n, text(d)) for n, d in events))
    for table, columns, rows in (("conversation_pages", "conversation_id, page, customText, stfFile, stfVariable, option_batch, animation", talk.pages),
                                 ("conversation_options", "id, customText, stf_file, stf_variable, event, pageLink", talk.options),
                                 ("conversation_option_batches", "id, option_id", talk.batches)):
        print("\nREPLACE INTO %s (%s) VALUES\n  %s;" % (table, columns, ",\n  ".join(rows)))


def talks(folder):
    talk = Talk(os.path.join(folder, "string/en/conversation"))
    numbers = [FIRST_CONVERSATION + 20 + n for n in range(len(TRAINERS))]
    for number, t, s in zip(numbers, TRAINERS, TALKS):
        talk.begin(number, "Pilots' trainer: " + t["file"], t["file"])
        mission_pages(talk, s, t["no"] or "=Not now.")
    print("""-- What the pilots' first trainers say about their missions (docs/SPACE.md, "Missions"). Written by tools/reference/pilot_missions_sql.py: edit that, not
-- this. The words are the client's (string/en/conversation), who says which when is reconstructed.
--
-- Needs migrations 282 and 311. Safe to run twice; after 282 is run again this one has to be too.
USE swganh;
""")
    write_talk(talk, numbers, BUSY)


def aces(folder):
    print("""-- The fourth missions of the first trainers were too easy: a scripted pilot of modest skill in the first ship won every one of them. Their aces are stronger, and have two
-- guards (docs/SPACE.md, "Missions"). 310 and 311 have the same for new databases. Written by tools/reference/pilot_missions_sql.py: edit that, not this.
--
-- Needs migration 311. Safe to run twice.
USE swganh;
""")
    write_ships(folder, {kit: ship for kit, ship in SHIPS.items() if ship[5] is LEADER})
    for s in SERIES:
        for kit, count in s["guards"]:
            print("UPDATE space_mission_ships SET ships = %d WHERE mission = %s AND role = 'guard' AND kit = %s;" % (count, text("spacequest/assassinate/" + s["kill"]), text(kit)))


if __name__ == "__main__":
    if len(sys.argv) != 3 or sys.argv[2] not in ("ships", "missions", "talks", "aces"):
        sys.exit(__doc__)
    globals()[sys.argv[2]](sys.argv[1])
