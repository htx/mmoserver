"""Creatures in the rooms of caves and bunkers, for the generators of theme parks: a CSV of who stands where (place, room, cell, who, spots, and if
wanted seconds and enemies) becomes lairs that nobody sees, one for each group, each with its own spots (docs/SPAWNS.md, "Caves, bunkers and fixed heights")."""
import csv
import os

from village_sql import attributes, insert, q

SEEN = "object/tangible/lair/base/shared_objective_banner_generic_1.iff"          # never shown


def spots(name):
    with open(os.path.join(os.path.dirname(os.path.abspath(__file__)), name), newline="") as f:
        return list(csv.DictReader(f))


def like(first, kinds):
    """New kinds of creatures, each as one that is there already except for what is said: key: (that one's name, its level, model, name, level, {attribute: value})."""
    print("-- as those that are there already, except for what is said here")
    print("CREATE TEMPORARY TABLE new_kinds (id INT UNSIGNED NOT NULL PRIMARY KEY, like_name VARCHAR(80) NOT NULL, like_level INT NOT NULL, model VARCHAR(160) NOT NULL, name VARCHAR(80) NOT NULL, level INT NOT NULL)\n"
          "  DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;")
    print("CREATE TEMPORARY TABLE new_values (id INT UNSIGNED NOT NULL, name VARCHAR(80) NOT NULL, value VARCHAR(255) NOT NULL, PRIMARY KEY (id, name)) DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;")
    ids = {key: first + n for n, key in enumerate(kinds)}
    print("INSERT INTO new_kinds VALUES\n" + ",\n".join(f"  ({ids[k]}, {q(old)}, {old_level}, {q(model)}, {q(name)}, {level})" for k, (old, old_level, model, name, level, _) in kinds.items()) + ";")
    rows = [(ids[k], a, v) for k, (*_, more) in kinds.items() for a, v in more.items()]
    print("INSERT INTO new_values VALUES\n" + ",\n".join(f"  ({i}, {q(a)}, {q(v)})" for i, a, v in rows) + ";")
    print("""INSERT IGNORE INTO non_persistent_npcs (id, family, species_id, loot_group_id, type, stf_variable_id, stf_file_id, level, faction, posture, moodID, state, scale)
  SELECT k.id, n.family, n.species_id, n.loot_group_id, k.model, k.name, 'mob/creature_names', k.level, n.faction, n.posture, n.moodID, n.state, n.scale
    FROM new_kinds k INNER JOIN non_persistent_npcs n ON (n.id = (SELECT MIN(o.id) FROM non_persistent_npcs o WHERE o.stf_variable_id = k.like_name AND o.level = k.like_level));
INSERT IGNORE INTO non_persistent_npc_attributes (npc_id, attribute_id, value, `order`)
  SELECT v.id, a.id, v.value, 0 FROM new_values v INNER JOIN attributes a ON (a.name = v.name);
INSERT IGNORE INTO non_persistent_npc_attributes (npc_id, attribute_id, value, `order`)
  SELECT k.id, o.attribute_id, o.value, o.`order` FROM new_kinds k INNER JOIN non_persistent_npc_attributes o
      ON (o.npc_id = (SELECT MIN(n.id) FROM non_persistent_npcs n WHERE n.stf_variable_id = k.like_name AND n.level = k.like_level))
   WHERE NOT EXISTS (SELECT 1 FROM non_persistent_npc_attributes h WHERE h.npc_id = k.id AND h.attribute_id = o.attribute_id);
DROP TEMPORARY TABLE new_values;
DROP TEMPORARY TABLE new_kinds;
""")
    return ids


def lairs(rows, npc, kinds, region, first, first_attribute, seconds=300, each=0):
    """`kinds`: what the CSV calls them, each the keys of `npc` that it can be. In the world (cell 0) the height is the ground's. `each`: seconds until one of them
    is back, and the first is there, if that isn't the time of the whole group. Gives the next free `first_attribute`."""
    print("-- who stands where: reconstructed")
    groups, templates, there, members, values = {}, [], [], [], []
    for n, row in enumerate(rows):
        lair, who = first + n, row["who"].split()
        key = " ".join(sorted(who))
        if key not in groups:
            groups[key] = first + len(groups)
            members += [(first + len(members) + i, groups[key], npc[one]) for i, one in enumerate(dict.fromkeys(m for w in dict.fromkeys(who) for m in kinds[w].split()))]
        places = [tuple(float(c) for c in spot.split()) for spot in row["spots"].split(";")]
        assert len(places) == len(who), row
        x, y, z = places[0]
        time = int(row.get("seconds") or seconds) * 1000
        templates.append((lair, q(SEEN), q("global_outlaw_neutral_none"), q("lair_n"), "''", "''"))
        there.append((lair, region, 9, 1, lair, groups[key], 1, x, y, z, 1, 0))
        inside = [("lair_cell", row["cell"]), ("lair_slot_positions", ";".join("%.1f,%.1f,%.1f" % p for p in places)), ("lair_creatures_max_spawn_distance", 0)] if int(row["cell"]) else \
            [("lair_creatures_max_spawn_distance", 5)]
        enemies = [("lair_enemies", row["enemies"].replace("+", ","))] if row.get("enemies") else []
        sight = [("lair_sight", row["sight"])] if row.get("sight") else []
        values += [(lair, name, value) for name, value in [
            *inside, ("lair_fix_position", 1), ("lair_invisible", 1), ("lair_wave_size", len(who)), ("lair_passive_waves", 3), ("lair_respawn_delay", time),
            ("lair_creatures_respawn_delay", each * 1000 or time), *enemies, *sight, ("creature_xp", 0), ("creature_health", 1000), ("creature_strength", 1000), ("creature_constitution", 1000)]]
    print("-- the old keys of these tables point to tables that nothing fills any more (docs/SPAWNS.md)")
    print("SET @park_checks = @@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS = 0;\n")
    insert("creature_groups", "id, creature_group_id, creature_id", members)
    insert("lair_templates", "id, lair_object_string, stf_name, stf_file, stf_detail_name, stf_detail_file", templates)
    insert("lairs", "id, creature_spawn_region, family, faction, lair_template, creature_group, count, spawn_x, spawn_y, spawn_z, spawn_dir_Y, spawn_dir_W", there)
    print("INSERT IGNORE INTO lair_attributes (id, lair_id, attribute_id, value, `order`)\n  SELECT v.line, v.lair, a.id, v.value, 0 FROM (")
    print("    " + "\n    UNION ALL ".join(f"SELECT {first_attribute + i} AS line, {l} AS lair, {q(a)} AS name, {q(v)} AS value" if i == 0 else f"SELECT {first_attribute + i}, {l}, {q(a)}, {q(v)}"
                                          for i, (l, a, v) in enumerate(values)))
    print("  ) v INNER JOIN attributes a ON (a.name = v.name);\n")
    print("SET FOREIGN_KEY_CHECKS = @park_checks;\n")
    return first_attribute + len(values)


def item_types(items, first, category=8205, described="warren_item_d"):
    """key: (template, name, its text file, the description's name in that file's _d, and if wanted {attribute: value}); all of family 9. They can be given away."""
    ids = {key: first + n for n, key in enumerate(items)}
    # a file without descriptions: `described` has them
    details = {k: file[:-2] + "_d" if file.endswith("_n") else described for k, (_, _, file, *_) in items.items()}
    insert("item_types", "id, object_string, stf_name, stf_file, stf_detail_name, stf_detail_file, bazaar_category, equipSlots, equipRestrictions, complete, b_isSitable, container",
           [(ids[k], q(f"object/{path}.iff"), q(name), q(file), q(detail), q(details[k]), category, "'0'", 0, "'No'", 0, 0) for k, (path, name, file, detail, *_) in items.items()], "things")
    attributes("item_family_attribute_defaults", "item_type_id", [(ids[k], a, v) for k, (_, name, file, _, *more) in items.items() for a, v in (("volume", 1), ("original_name", f"@{file}:{name}"), *(more[0].items() if more else ()))],
               "family_id, attribute_value, attribute_value_max, attribute_order, attribute_type", "9, v.value, '', IF(a.name = 'volume', 3, 5), 0")
    return ids


def zone_script(file, *planets):
    for planet in planets:
        print(f"INSERT INTO config_zone_scripts (planet_id, file, priority)\n  SELECT {planet}, {q('script/' + file)}, 0 FROM DUAL"
              f" WHERE NOT EXISTS (SELECT 1 FROM config_zone_scripts WHERE planet_id = {planet} AND file = {q('script/' + file)});\n")
