#!/usr/bin/env python3
"""Generate the rows of migration 352_bio_engineer.sql that come from the client: the 69 creatures that bio-engineers can make.

    python3 -I tools/client/tre.py extract <client folder> 'object/tangible/deed/pet_deed/*' <out folder>
    python3 -I tools/client/tre.py extract <client folder> 'object/intangible/pet/*' <out folder>
    python3 -I tools/client/tre.py extract <client folder> 'string/en/mob/creature_names.stf' <out folder>
    mariadb -N swganh -e "SELECT id, object_string FROM item_types WHERE object_string LIKE '%/pet_deed/%'" > deeds.tsv
    mariadb -N swganh -e "SELECT device, MAX(speed) FROM pet_kinds WHERE device <> '' GROUP BY device" > speeds.tsv
    python3 -I tools/reference/bio_engineer_sql.py <out folder> deeds.tsv speeds.tsv

A clone is a creature of its own ("bio_engineered_..." in the client's names), with the body that has colours and can carry a saddle.
Which body and which name belong to a deed is told by its picture. Least levels, aggression and who can attack from afar are
players' lists of 21 February 2005 (docs/BIO_ENGINEER.md).
"""
import os
import re
import sys

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "client"))
import stf  # noqa: E402

FIRST = 23001
LEAST = {
    2: "angler bearded_jax boar_wolf bocatt choku durni eopie gnort hermit_spider huurton kima krahbu kusak langlatch mott roba shear_mite slice_hound squall swirl_prong vir_vur",
    5: "bageraset bantha blurrg bol bolle_bol bolma bordok brackaset carrion_spat cu_pa dalyrake dewback dune_lizard falumpaset gualama guf_drolg gurnaset gurrcat gurreck ikopi kaadu"
       " kahmurra kwi mawgax narglatch pugoriss verne zucca_boar",
    10: "huf_dun sand_panther veermok woolamander",
    15: "gronda kliknik ronto snorbal thune tybis vesp",
    20: "malkloc torton",
    25: "graul merek piket sharnaff",
    30: "fambaa",
    35: "rancor",
    40: "kimogila",
}
AGGRESSIVE = ("angler boar_wolf bocatt choku huurton kusak langlatch shear_mite bordok dune_lizard narglatch woolamander kliknik vesp graul rancor kimogila").split()
RANGED = ("angler bageraset blurrg bocatt cu_pa dune_lizard kliknik shear_mite squall vesp hermit_spider bolle_bol dalyrake kwi merek kimogila").split()
CATS = "gurrcat narglatch bocatt langlatch slice_hound sand_panther kusak boar_wolf".split()


def picture(path):
    data = open(path, "rb").read()
    found = re.search(rb"appearanceFilename\0\x01([\w/]+)\.\w+\0", data)
    return found.group(1).decode() if found else None


def main():
    if len(sys.argv) != 4:
        sys.exit(__doc__)
    root = sys.argv[1]
    folder = os.path.join(root, "object/intangible/pet")
    bodies = {picture(os.path.join(folder, name)): name[len("shared_"):-len(".iff")] for name in sorted(os.listdir(folder)) if name.endswith("_hue.iff")}
    names = dict(stf.read(os.path.join(root, "string/en/mob/creature_names.stf")))
    speeds = dict(line.split() for line in open(sys.argv[3]))
    least = {skin: level for level, skins in LEAST.items() for skin in skins.split()}

    npcs, kinds, skins = [], [], []
    for line in open(sys.argv[2]):
        deed, path = line.split()
        skin = re.search(r"shared_(\w+)_deed\.iff$", path)
        if not skin or skin.group(1) not in least:
            continue
        skin = skin.group(1)
        body = bodies[picture(os.path.join(root, path))]
        key = next(k for k in ("bio_engineered_" + skin, "bio_engineered_" + body[:-len("_hue")]) if k in names)
        kind = FIRST + len(skins)
        speed = float(speeds.get(body, 12.8 if skin in CATS else 7.4))
        name = names[key].replace("'", "''")
        npcs.append("  (%d, 8, 1, 1, 'object/mobile/shared_%s.iff', '%s', 'mob/creature_names', %d, 1, 0, 0, 0, 1)" % (kind, body, key, least[skin]))
        kinds.append("  (%d, '%s', '%s', 0, %g, 1)" % (kind, name, body, speed))
        skins.append("  (%s, %d, %d, %d, %d)" % (deed, kind, least[skin], skin in AGGRESSIVE, skin in RANGED))
        least.pop(skin)
    if least:
        sys.exit("no deed: " + " ".join(sorted(least)))
    print("INSERT IGNORE INTO non_persistent_npcs (id, family, species_id, loot_group_id, type, stf_variable_id, stf_file_id, level, faction, posture, moodID, state, scale) VALUES")
    print(",\n".join(npcs) + ";\n")
    print("INSERT IGNORE INTO pet_kinds (kind, name, device, babies, speed, size) VALUES")
    print(",\n".join(kinds) + ";\n")
    print("INSERT IGNORE INTO dna_skins (deed, kind, least_level, aggressive, ranged) VALUES")
    print(",\n".join(skins) + ";")


if __name__ == "__main__":
    main()
