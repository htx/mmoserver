#!/usr/bin/env python3
"""Generate the rows of pet_kinds (migration 351_pets.sql): which creatures have babies that can be tamed, and what they are as pets.

    mariadb -N swganh -e "SELECT n.id, n.stf_variable_id, n.level, n.type, a.value FROM non_persistent_npcs n
        JOIN non_persistent_npc_attributes t ON t.npc_id = n.id AND t.attribute_id = 771 AND (t.value + 0 > 0 OR n.id IN (3621, 3630, 5202, 5204))
        JOIN non_persistent_npc_attributes a ON a.npc_id = n.id AND a.attribute_id = 2056 ORDER BY n.id" > tamable.tsv
    python3 -I tools/client/tre.py extract <client folder> 'object/mobile/*' <out folder>
    python3 -I tools/client/tre.py extract <client folder> 'object/intangible/pet/*' <out folder>
    python3 -I tools/client/tre.py extract <client folder> 'string/en/mob/creature_names.stf' <out folder>
    python3 -I tools/reference/pet_kinds_sql.py <out folder> tamable.tsv

The control device and the body that can carry a saddle are those of the client whose picture is made from the same model as
the creature's, or from that of the creature its template is made from. Which are common, uncommon or rare, how fast
they are and how large a giant one is are our own choice, see docs/PETS.md. The four numbers are bols, the motley kaadu and the plodding
falumpaset: the guides don't call them tamable, the notes of publishes 4 to 6 do.
"""
import os
import re
import struct
import sys

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "client"))
import stf  # noqa: E402

# "almost any fighting pet keeps up with a mount, cats with a landspeeder, lantern birds are faster than swoops": players
CATS = "panther|tusk_cat|narglatch|bocatt|langlatch|dire_cat|gurrcat|slice_hound|canoid|kusak"
BIRDS = "lantern_bird|condor|gulginaw|kai_tok|perlek|mynock|fynock|vynock|peko_peko|flit|flewt|gackle_bat|butterfly|reptilian_flier|mantigrue|spined_puc"
SIZES = {"giant_carrion_spat": 2.8}
# whose pictures are of their own
ALIKE = {"narglatch_female": "narglatch_hue", "crystal_snake": "crystal_snake", "giant_crystal_snake": "crystal_snake", "dragonet": "dune_lizard_hue"}


def template(root, path):
    """What a template is made from, and its picture."""
    try:
        data = open(os.path.join(root, path), "rb").read()
    except OSError:
        return None, None
    base = re.search(rb"DERVXXXX....([\w/]+\.iff)\0", data, re.S)
    picture = re.search(rb"appearanceFilename\0\x01([\w/]+)\.\w+\0", data)
    return base and base.group(1).decode(), picture and picture.group(1).decode()


def species(picture):
    return re.sub(r"_hue$", "", os.path.basename(picture))


def main():
    if len(sys.argv) != 3:
        sys.exit(__doc__)
    root = sys.argv[1]
    folder = os.path.join(root, "object/intangible/pet")
    devices = {}
    for name in sorted(os.listdir(folder)):
        picture = template(root, "object/intangible/pet/" + name)[1]
        if name.endswith("_hue.iff") and picture:
            devices[species(picture)] = name[len("shared_"):-len(".iff")]
    names = dict(line for line in stf.read(os.path.join(root, "string/en/mob/creature_names.stf")))

    rows, without = [], []
    for line in open(sys.argv[2]):
        kind, key, level, model, aggressive = line.rstrip("\n").split("\t")
        level = int(level)
        body = os.path.basename(model)[len("shared_"):-len(".iff")]
        path, device = model, ALIKE.get(body, "")
        while path and not device:
            base, picture = template(root, path)
            for word in ([species(picture)] if picture else []) + [re.sub(r"_hue$", "", os.path.basename(path)[len("shared_"):-len(".iff")])]:
                device = device or devices.get(word, "")
            path = base
        if not device:
            without.append(body)
        chance = 7 if level <= 20 else 3 if level <= 45 else 0.5
        speed = 17 if re.search(BIRDS, body) else 12.8 if re.search(CATS, body) else 7.4
        rows.append("  (%s, '%s', '%s', %g, %g, %g)" % (kind, " ".join(names.get(key, body.replace("_", " ")).split()).replace("'", "''"), device, chance, speed, SIZES.get(key, 1)))
    print("INSERT IGNORE INTO pet_kinds (kind, name, device, babies, speed, size) VALUES")
    print(",\n".join(rows) + ";")
    print("no device: " + " ".join(sorted(set(without))), file=sys.stderr)


if __name__ == "__main__":
    main()
