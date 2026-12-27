#!/usr/bin/env python3
"""Write NPCs' ships and where they are (migration 283_space_pirates.sql), and what is seen on them (285_ship_looks.sql).

    python3 -I tools/reference/space_pirates_sql.py <extracted folder> > mmoserverdb/migrations/283_space_pirates.sql
    python3 -I tools/reference/space_pirates_sql.py <extracted folder> looks > mmoserverdb/migrations/285_ship_looks.sql
    python3 -I tools/reference/space_pirates_sql.py <extracted folder> numbers > mmoserverdb/migrations/288_pirates_worth.sql

<extracted folder> has the client's datatables/space (`tools/client/tre.py extract`). From the client: which ships there are, in five
strengths ("tier1" to "tier5"), their names, and the asteroid fields they hide at. Reconstructed, our own choice: what the ships are
worth, who is where, how many, and what they bring.
"""

import math
import os
import sys

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "client"))
import datatable  # noqa: E402

# name (string/en/space/ship_names without the tier): chassis (without the tier), model, side (string/en/space/space_faction), whom it
# attacks at sight, how heavy it is (1: a light fighter), how far away a bolt still hits it
KINDS = {
    "blacksun_fighter_s01": ("blacksun_light", "blacksun_light_s01", "blacksun", "all", 1.0, 8),
    "blacksun_bomber_s01": ("blacksun_medium", "blacksun_medium_s01", "blacksun", "all", 1.6, 13),
    "hutt_fighter_s01": ("hutt_light", "hutt_light_s01", "hutt", "all", 0.9, 7),
    "hutt_pirate_s01": ("hutt_medium", "hutt_medium_s01", "hutt", "all", 1.5, 12),
    "borvo_fighter": ("hutt_light", "hutt_light_s02", "pirate", "all", 0.9, 7),
    "borvo_bomber": ("hutt_medium", "hutt_medium_s02", "pirate", "all", 1.5, 12),
    "hidden_daggers_killer": ("blacksun_light", "blacksun_light_s03", "pirate", "all", 1.0, 8),
    "hidden_daggers_slayer": ("blacksun_medium", "blacksun_medium_s03", "pirate", "all", 1.6, 13),
    "nym_fighter": ("z95", "z95", "nym", "imperial", 1.1, 9),
    "nym_bomber": ("ywing", "ywing", "nym", "imperial", 1.6, 11),
    "dantooine_scavenger_fighter": ("z95", "z95", "pirate", "all", 1.1, 9),
    "dantooine_scavenger_bomber": ("hutt_medium", "hutt_medium_s01", "pirate", "all", 1.5, 12),
    "endor_contraband_fighter": ("hutt_light", "hutt_light_s02", "pirate", "all", 0.9, 7),
    "dath_witchblood_clan_soldier": ("blacksun_light", "blacksun_light_s04", "pirate", "all", 1.0, 8),
    "dath_witchblood_clan_punisher": ("blacksun_medium", "blacksun_medium_s04", "pirate", "all", 1.6, 13),
    "imp_tie_fighter": ("tiefighter", "tiefighter", "imperial", "rebel", 0.8, 7),
    "imp_tie_bomber": ("tiebomber", "tiebomber", "imperial", "rebel", 1.5, 10),
    "reb_z95": ("z95", "z95", "rebel", "imperial", 1.1, 9),
    "reb_xwing": ("xwing", "xwing", "rebel", "imperial", 1.3, 9),
}

# planet_id of the space: its station(s), and who hides at how many of its asteroid fields, with how many ships
SPACES = {
    22: ("space_tatooine", [("blacksun_fighter_s01", 1, 3, 3), ("blacksun_bomber_s01", 1, 1, 2), ("hutt_fighter_s01", 1, 2, 3), ("hutt_pirate_s01", 1, 1, 2),
                            ("imp_tie_fighter", 1, 1, 3), ("reb_z95", 1, 1, 3)]),
    20: ("space_naboo", [("borvo_fighter", 1, 3, 3), ("borvo_bomber", 1, 1, 2), ("blacksun_fighter_s01", 1, 1, 3), ("imp_tie_fighter", 1, 2, 3),
                         ("reb_z95", 1, 1, 3)]),
    10: ("space_corellia", [("hidden_daggers_killer", 1, 3, 3), ("hidden_daggers_slayer", 1, 1, 2), ("blacksun_fighter_s01", 1, 1, 3),
                            ("imp_tie_fighter", 1, 1, 3), ("reb_z95", 1, 1, 3)]),
    12: ("space_dantooine", [("dantooine_scavenger_fighter", 2, 3, 3), ("dantooine_scavenger_bomber", 2, 1, 2), ("reb_xwing", 2, 1, 2), ("imp_tie_fighter", 2, 1, 3)]),
    19: ("space_lok", [("nym_fighter", 2, 2, 3), ("nym_bomber", 2, 1, 2), ("blacksun_fighter_s01", 2, 2, 3), ("imp_tie_bomber", 2, 1, 2)]),
    14: ("space_endor", [("endor_contraband_fighter", 3, 3, 3), ("imp_tie_fighter", 3, 2, 3), ("imp_tie_bomber", 3, 1, 2)]),
    13: ("space_dathomir", [("dath_witchblood_clan_soldier", 4, 3, 3), ("dath_witchblood_clan_punisher", 4, 2, 2)]),
    24: ("space_yavin4", [("blacksun_fighter_s01", 4, 2, 3), ("blacksun_bomber_s01", 4, 1, 2), ("imp_tie_fighter", 4, 2, 3), ("reb_xwing", 4, 1, 2)]),
}

# what a strength is: points, damage, speed in m/s, turn in rad/s, experience, credits. So strong that somebody with parts of the level that belongs to it
# (2 for each) needs about ten hits.
TIERS = {
    1: (750, (55, 90), 36, 0.75, 60, (15, 45)),
    2: (1800, (120, 190), 41, 0.85, 200, (40, 110)),
    3: (3300, (200, 330), 46, 0.95, 700, (90, 240)),
    4: (5200, (320, 520), 52, 1.05, 2200, (180, 480)),
    5: (7500, (450, 720), 58, 1.15, 6000, (350, 900)),
}
# as migration 283 had it, when parts had no measure yet
FIRST_TIERS = {
    1: (90, (16, 28), 36, 0.75, 60, (15, 45)),
    2: (170, (26, 44), 41, 0.85, 200, (40, 110)),
    3: (300, (42, 70), 46, 0.95, 700, (90, 240)),
    4: (520, (68, 112), 52, 1.05, 2200, (180, 480)),
    5: (900, (110, 180), 58, 1.15, 6000, (350, 900)),
}

PART_COLUMNS = ("kit, slot, component, armor, hits, energy, mass, min_damage, max_damage, on_shields, on_armor, shot_energy, shot_seconds, front, back, store, "
                "recharge, output, speed, acceleration, braking, yaw, pitch, roll, yaw_acceleration, pitch_acceleration, roll_acceleration").split(", ")


def text(value):
    return "'" + value.replace("'", "''") + "'"


def part(kit, slot, component, **values):
    return "(" + ", ".join(text(kit) if c == "kit" else str(slot) if c == "slot" else text(component) if c == "component" else "%g" % values.get(c, 0)
                           for c in PART_COLUMNS) + ")"


def fields(folder, space):
    """The space's asteroid fields, those near each other as one: place and size."""
    columns, rows = datatable.read(os.path.join(folder, "datatables/space/asteroidfield/%s.iff" % space))
    found = []
    for row in (dict(zip(columns, r)) for r in rows):
        place = [float(row["CenterLocation" + a]) for a in "XYZ"]
        size = abs(float(row["Radius"]))
        if max(abs(v) for v in place) < 6800 and size < 1600 and all(math.dist(place, f[0]) > 1800 for f in found):
            found.append((place, size))
    return found


# What is seen of a ship besides its hull, the best first of those its kind has a model for: our own choice.
ENGINES = {1: ("eng_incom_fusialthrust",), 3: ("eng_novaldex_eventhorizon",)}
BOOSTERS = {1: ("bst_mk1",), 3: ("bst_mk3",)}
WEAPONS = {1: ("wpn_light_blaster", "wpn_incom_blaster"), 2: ("wpn_medium_blaster", "wpn_incom_blaster"), 3: ("wpn_heavy_blaster", "wpn_incom_quad_blaster"),
           4: ("wpn_advanced_blaster", "wpn_incom_quad_blaster")}
SLOTS = {1: ("engine", ENGINES), 7: ("booster", BOOSTERS), 12: ("weapon_0", WEAPONS), 13: ("weapon_1", WEAPONS)}


def looks(folder):
    """A part gets the name of one that the client has a model for on this hull; some get a booster and a second gun, which nothing else depends on."""
    chassis = {}
    columns, rows = datatable.read(os.path.join(folder, "datatables/space/ship_chassis.iff"))
    for row in rows:
        chassis[str(row[0])] = dict(zip(columns, row))
    fits = {str(row[0]): set(str(row[4]).replace(" ", "").split(",")) for row in datatable.read(os.path.join(folder, "datatables/space/ship_components.iff"))[1]}
    names, more = [], []
    for kind, tier in sorted({(kind, tier) for _, there in SPACES.values() for kind, tier, _, _ in there}):
        hull = "%s_tier%d" % (KINDS[kind][0], tier)
        columns, rows = datatable.read(os.path.join(folder, "datatables/space/ship_chassis_%s.iff" % hull))
        models = {str(row[0]): dict(zip(columns, row)) for row in rows}
        kit = "%s_tier%d" % (kind, tier)
        for slot, (name, choice) in SLOTS.items():
            room = str(chassis[hull][name])
            seen = [p for p in models if models[p][name] and room in fits.get(p, ())] if room else []
            wanted = [p for t in sorted(choice, reverse=True) if t <= tier for p in choice[t]]
            part = next((p for p in wanted + seen if p in seen), None)
            if slot == 12 and not part:                                     # a TIE's guns are part of its hull: what colour they shoot
                part = choice[min(tier, 4)][0] + "_green"
            if part and slot in (1, 12):
                names.append("(%s, %d, %s)" % (text(kit), slot, text(part)))
            elif part:
                more.append("(%s, %d, %s, %d)" % (text(kit), slot, text(part), 12 if "wpn_0" in fits[part] else 1))
    print("""-- What is seen of a ship besides its hull: the client has a model for a part only on the hulls that it knows it on
-- (datatables/space/ship_chassis_<hull>.iff). The first ship of the freelance pilots had the names of a TIE fighter's parts and flew
-- without engine, booster and gun; NPCs' ships had names for "any" part, which most hulls don't know either. Written by
-- tools/reference/space_pirates_sql.py: edit that, not this. Which part of those that are known is our own choice.
--
-- Needs migration 283. Safe to run twice; players' ships are mended too. What parts are worth stays as it is.
USE swganh;

UPDATE ship_kit_parts SET component = REPLACE(component, '_tiefighter_basic', '_z95_basic') WHERE kit = 'basic_hutt_light';
UPDATE ship_parts p INNER JOIN ships s ON (s.id = p.ship_id) SET p.component = REPLACE(p.component, '_tiefighter_basic', '_z95_basic') WHERE s.kit = 'basic_hutt_light';

DROP TEMPORARY TABLE IF EXISTS seen;
CREATE TEMPORARY TABLE seen (kit VARCHAR(40) NOT NULL, slot TINYINT UNSIGNED NOT NULL, component VARCHAR(64) NOT NULL, PRIMARY KEY (kit, slot)) DEFAULT CHARSET=utf8;
INSERT INTO seen (kit, slot, component) VALUES
  %s;
UPDATE ship_kit_parts p INNER JOIN seen n ON (n.kit = p.kit AND n.slot = p.slot) SET p.component = n.component;
DROP TEMPORARY TABLE seen;

-- Boosters, and second guns or launchers where the hull has a place for them: as strong as the engine and the first gun. NPCs shoot with the second gun
-- when the first doesn't work any more; they use neither boosters nor launchers.
DROP TEMPORARY TABLE IF EXISTS more;
CREATE TEMPORARY TABLE more (kit VARCHAR(40) NOT NULL, slot TINYINT UNSIGNED NOT NULL, component VARCHAR(64) NOT NULL, as_slot TINYINT UNSIGNED NOT NULL, PRIMARY KEY (kit, slot)) DEFAULT CHARSET=utf8;
INSERT INTO more (kit, slot, component, as_slot) VALUES
  %s;
REPLACE INTO ship_kit_parts (kit, slot, component, armor, hits, energy, mass, min_damage, max_damage, on_shields, on_armor, shot_energy, shot_seconds)
  SELECT m.kit, m.slot, m.component, p.armor, p.hits, 0, 900, p.min_damage, p.max_damage, p.on_shields, p.on_armor, p.shot_energy, p.shot_seconds
    FROM more m INNER JOIN ship_kit_parts p ON (p.kit = m.kit AND p.slot = m.as_slot);
DROP TEMPORARY TABLE more;""" % (",\n  ".join(names), ",\n  ".join(more)))


def numbers(parts):
    print("""-- What NPCs' ships are worth, in the measure of the parts that shipwrights make and that are found (docs/SPACE.md, "Fighting"). Written by
-- tools/reference/space_pirates_sql.py: edit that, not this. Reconstructed, our own choice.
--
-- Needs migrations 283, 285 and 287. Safe to run twice.
USE swganh;

DROP TEMPORARY TABLE IF EXISTS worth;
CREATE TEMPORARY TABLE worth LIKE ship_kit_parts;
INSERT INTO worth (%s) VALUES\n  %s;
UPDATE ship_kits k INNER JOIN worth w ON (w.kit = k.kit AND w.slot = 4) SET k.hull = ROUND(w.armor / 0.3);
UPDATE ship_kit_parts p INNER JOIN worth w ON (w.kit = p.kit AND w.slot = p.slot) SET p.armor = w.armor, p.hits = w.hits, p.front = w.front, p.back = w.back,
  p.recharge = w.recharge, p.min_damage = w.min_damage, p.max_damage = w.max_damage;
-- boosters and second guns as the engine and the first gun
UPDATE ship_kit_parts p INNER JOIN worth w ON (w.kit = p.kit AND w.slot = IF(p.slot = 13, 12, 1)) SET p.armor = w.armor, p.hits = w.hits,
  p.min_damage = IF(p.max_damage > 0, w.min_damage, 0), p.max_damage = IF(p.max_damage > 0, w.max_damage, 0) WHERE p.slot IN (7, 13);
DROP TEMPORARY TABLE worth;""" % (", ".join(PART_COLUMNS), ",\n  ".join(parts)))


def main():
    if len(sys.argv) not in (2, 3):
        print(__doc__)
        sys.exit(1)
    folder = sys.argv[1]
    if sys.argv[2:] == ["looks"]:
        looks(folder)
        return
    tiers = TIERS if sys.argv[2:] == ["numbers"] else FIRST_TIERS
    stations = {}
    for space, _ in SPACES.values():
        columns, rows = datatable.read(os.path.join(folder, "datatables/space/spacestation/%s.iff" % space))
        stations[space] = [[float(v) for v in row[1:4]] for row in rows]
    known = {str(r[0]) for r in datatable.read(os.path.join(folder, "datatables/space/ship_chassis.iff"))[1]}

    kits, parts, npcs, spawns = [], [], [], []
    done = set()
    for zone, (space, there) in sorted(SPACES.items()):
        places = [f for f in fields(folder, space) if all(math.dist(f[0], s) > 2600 for s in stations[space])]
        places.sort(key=lambda f: min(math.dist(f[0], s) for s in stations[space]))
        # the weak ones nearest to the station
        wanted = [(kind, tier, ships) for kind, tier, count, ships in there for _ in range(count)]
        for i, (kind, tier, ships) in enumerate(wanted):
            chassis, model, side, enemy, weight, radius = KINDS[kind]
            kit = "%s_tier%d" % (kind, tier)
            if places:
                (x, y, z), size = places[i % len(places)]
                turn = i * 2.4
            else:
                x, y, z, size, turn = 0, 0, 0, 300, i * 2.4
            # beside the rocks, not among them
            x, z = x + math.cos(turn) * (size + 500), z + math.sin(turn) * (size + 500)
            spawns.append("(%d, %s, %d, %d, %d, 600, %d, 240)" % (zone, text(kit), x, y, z, ships))
            if kit in done:
                continue
            done.add(kit)
            if "%s_tier%d" % (chassis, tier) not in known:
                sys.exit("no chassis %s_tier%d" % (chassis, tier))
            points, damage, speed, turning, experience, credits = tiers[tier]
            p = points * weight
            speed, turning = speed / weight ** 0.25, turning / weight ** 0.4
            kits.append("(%s, %s, %s, '', '', 'space/ship_names', %s, %d, %d, '', 0)" % (
                text(kit), text("%s_tier%d" % (chassis, tier)), text("object/ship/shared_%s.iff" % model), text(kit), p, radius))
            small = dict(armor=p * 0.1, hits=p * 0.16)
            parts += [
                part(kit, 0, "rct_generic", mass=3000, output=9000, **small),
                part(kit, 1, "eng_generic", energy=1800, mass=3500, speed=speed, acceleration=10 + tier, braking=14 + tier, yaw=turning, pitch=turning,
                     roll=turning * 0.9, yaw_acceleration=turning * 1.6, pitch_acceleration=turning * 1.6, roll_acceleration=turning, **small),
                part(kit, 2, "shd_generic", energy=1500, mass=2000, front=p * 0.42, back=p * 0.42, recharge=p * 0.011, **small),
                part(kit, 4, "arm_generic", armor=p * 0.3, hits=p * 0.15, mass=1500),
                part(kit, 5, "arm_generic", armor=p * 0.3, hits=p * 0.15, mass=1500),
                part(kit, 6, "cap_generic", energy=1200, mass=1200, store=200, recharge=14 + tier, **small),
                part(kit, 12, "wpn_generic", energy=900, mass=1500, min_damage=damage[0] * weight ** 0.5, max_damage=damage[1] * weight ** 0.5, on_shields=0.5, on_armor=0.5,
                     shot_energy=12, shot_seconds=0.9 - tier * 0.05, **small)]
            npcs.append("(%s, %s, %s, %s, 1100, %d, %d, %d)" % (text(kit), text("%s_tier%d" % (model, tier)), text(side), text(enemy), experience * weight, credits[0] * weight, credits[1] * weight))

    if tiers is TIERS:
        numbers(parts)
        return
    print("""-- NPCs' ships, and where in space they are (docs/SPACE.md). Written by tools/reference/space_pirates_sql.py: edit that, not this.
-- The kinds, their names and the asteroid fields are the client's; what they are worth and who is where is reconstructed.
--
-- Needs migration 281. Safe to run twice.
USE swganh;

CREATE TABLE IF NOT EXISTS space_npcs (
  kit VARCHAR(40) NOT NULL COMMENT 'ship_kits.kit',
  type VARCHAR(40) NOT NULL COMMENT 'space/space_mobile_type: what it is besides its name',
  side VARCHAR(20) NOT NULL COMMENT 'space/space_faction',
  enemy VARCHAR(16) NOT NULL DEFAULT '' COMMENT 'whom it attacks at sight: all, rebel or imperial pilots; empty: nobody',
  sight FLOAT NOT NULL COMMENT 'metres',
  experience INT NOT NULL,
  min_credits INT NOT NULL,
  max_credits INT NOT NULL,
  PRIMARY KEY (kit)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

CREATE TABLE IF NOT EXISTS space_spawns (
  id INT UNSIGNED NOT NULL AUTO_INCREMENT,
  zone INT NOT NULL COMMENT 'planet.planet_id',
  kit VARCHAR(40) NOT NULL,
  x FLOAT NOT NULL, y FLOAT NOT NULL, z FLOAT NOT NULL,
  radius FLOAT NOT NULL,
  ships TINYINT UNSIGNED NOT NULL,
  respawn_seconds INT UNSIGNED NOT NULL,
  PRIMARY KEY (id),
  KEY zone (zone)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;
""")
    print("REPLACE INTO ship_kits (kit, chassis, model, device_model, device_name, name_file, name_key, hull, radius, certificate, hyperdrive) VALUES\n  %s;\n" % ",\n  ".join(kits))
    print("REPLACE INTO ship_kit_parts (%s) VALUES\n  %s;\n" % (", ".join(PART_COLUMNS), ",\n  ".join(parts)))
    print("REPLACE INTO space_npcs (kit, type, side, enemy, sight, experience, min_credits, max_credits) VALUES\n  %s;\n" % ",\n  ".join(npcs))
    print("DELETE FROM space_spawns;\nINSERT INTO space_spawns (zone, kit, x, y, z, radius, ships, respawn_seconds) VALUES\n  %s;" % ",\n  ".join(spawns))


if __name__ == "__main__":
    main()
