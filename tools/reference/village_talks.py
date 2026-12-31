"""What the people of the Village say: pages of the client's own conversation files, for village_sql.py.

A conversation: its string file, then pages by number: (text, [(answer, event, page), ...]). An event is a number of the
conversation's own, for the script in charge of it (data/script/jedi); 0 is none. A page of 0 ends the talk.
"""

F = "conversation/"

OLD_MAN = (F + "fs_intro_oldman_initial", {
    1: ("s_de9da426", [("s_501448da", 0, 2), ("s_fb9e0b93", 2, 6)]),
    2: ("s_7f8604a5", [("s_a3291a29", 0, 3), ("s_6b88daf2", 0, 4)]),
    3: ("s_cf55fe01", [("s_b81ceeb4", 1, 5), ("s_c6f70929", 2, 7)]),
    4: ("s_eb24a286", [("s_b81ceeb4", 1, 5), ("s_c6f70929", 2, 7)]),
    5: ("s_3aab754", []),
    6: ("s_419f8694", []),
    7: ("s_83e20fb8", []),
    8: ("s_c7146ea8", []),
    # when he comes again
    10: ("s_958f442", [("s_fbd984c8", 0, 11), ("s_9641e6e", 3, 12), ("s_477068d1", 4, 13)]),
    11: ("s_31a054f9", [("s_9641e6e", 3, 12), ("s_477068d1", 4, 13)]),
    12: ("s_f5c5ace0", []),
    13: ("s_383079e", [("s_fbd984c8", 0, 11), ("s_e0a90395", 4, 14)]),
    14: ("s_ac22e1a3", []),
})

WOMAN = (F + "fs_woman", {
    1: ("s_b46f1e5e", [("s_827a56fe", 1, 2)]),
    2: ("s_c76aeb53", []),
    3: ("s_e87eb378", []),
})

LOST, HAS, HERE = "s_9dc8bf5d", "s_199fe2af", "s_bdd3bae5"


def elder(name, pages, first=1, lost=LOST):
    """Every one of them gives a crystal again: page 90 has one already, 91 here you are."""
    text, answers = pages[first]
    pages[first] = (text, answers + [(lost, 1, 91)])
    return (F + name, {**pages, 90: (HAS, []), 91: (HERE, [])})


ELDER = elder("village_elder", {
    1: ("s_688b65", [("s_fb95fc83", 0, 2)]),
    2: ("s_4dfe3937", [("s_a9e1f5c2", 0, 3), ("s_d931cb17", 0, 4), ("s_efefc64f", 0, 5)]),
    3: ("s_7d804cc7", []), 4: ("s_ba08eb80", []), 5: ("s_7f56b89c", []),
}, lost="s_85e90557")
ELDER_1 = elder("village_elder_1", {
    1: ("s_72752682", [("s_e477ab86", 0, 2), ("s_5357267d", 0, 3), ("s_55273aaf", 0, 4)]),
    2: ("s_9ce75ab2", [("s_f8ff425b", 0, 6), ("s_5357267d", 0, 3)]),
    3: ("s_455d6edc", [("s_f0e7a84", 0, 5), ("s_a43672b0", 0, 5)]),
    4: ("s_b6101821", [("s_5357267d", 0, 3), ("s_a43672b0", 0, 5)]),
    5: ("s_f0d5416", [("s_83ac5888", 0, 7), ("s_854985e0", 0, 8), ("s_2eaf06cc", 0, 9), ("s_858f16f4", 0, 10)]),
    6: ("s_ded598ce", [("s_22163d24", 0, 8), ("s_2eaf06cc", 0, 9), ("s_858f16f4", 0, 10)]),
    7: ("s_ab969608", []), 8: ("s_47f6c42", []), 9: ("s_7587a16a", []),
    10: ("s_959b429b", [("s_3c6f20b4", 0, 11)]),
    11: ("s_43fe619a", []),
})
ELDER_2 = elder("village_elder_2", {
    1: ("s_5d7558d4", [("s_8caad960", 0, 2), ("s_5e0af20b", 0, 3)]),
    2: ("s_96bf47c1", [("s_cc6522f9", 0, 4)]),
    3: ("s_bd4cef4a", [("s_c7c2a3b0", 0, 5), ("s_70509760", 0, 9), ("s_4ecdf473", 0, 10)]),
    4: ("s_c3add11e", [("s_9940e942", 0, 10), ("s_5bdbe99a", 0, 8), ("s_c7c2a3b0", 0, 5)]),
    5: ("s_c8f614a1", [("s_1607b22e", 0, 7)]),
    6: ("s_1414eb3a", [("s_5bdbe99a", 0, 8), ("s_c7c2a3b0", 0, 5)]),
    7: ("s_70a99316", []), 8: ("s_57c6f33", []), 9: ("s_a601e626", []), 10: ("s_7471e00a", []),
})
ELDER_3 = elder("village_elder_3", {
    1: ("s_b77f095d", [("s_32705167", 0, 2), ("s_78eeb91e", 0, 3), ("s_afcc98d2", 0, 4)]),
    2: ("s_cc50daed", [("s_afcc98d2", 0, 4), ("s_6857cea2", 0, 6)]),
    3: ("s_4d973713", [("s_afcc98d2", 0, 4), ("s_6857cea2", 0, 6)]),
    4: ("s_893aaeea", [("s_5d8d739e", 0, 5), ("s_cf4025df", 0, 8), ("s_e1b39e83", 0, 9)]),
    5: ("s_f5d9b5d4", [("s_6aefa2ce", 0, 7), ("s_6857cea2", 0, 6)]),
    6: ("s_6acff81", []), 7: ("s_ac2de13b", []), 8: ("s_abd57d77", []), 9: ("s_efa47d4e", []),
})
ELDER_4 = elder("village_elder_4", {
    1: ("s_8aa931e3", [("s_a098d669", 0, 2), ("s_e5a75b57", 0, 3), ("s_aba5c1a8", 0, 4)]),
    2: ("s_d1431da3", [("s_de1f69ee", 0, 4), ("s_17446822", 0, 7)]),
    3: ("s_448b67d0", [("s_de1f69ee", 0, 4)]),
    4: ("s_12b92ec4", [("s_4d4da25b", 0, 5), ("s_97092ac2", 0, 6), ("s_f24ae96", 0, 7), ("s_17446822", 0, 8)]),
    5: ("s_8c109ae0", []), 6: ("s_48fd623", []), 7: ("s_ae755ac3", []), 8: ("s_e0741a0c", []),
})

# events 1 to 4: combat, reflexes, crafting, senses
PAEMOS = (F + "fs_experience_converter", {
    1: ("s_962f82a6", [("s_69a7c6ca", 6, 3), ("s_76fa10e4", 1, 4), ("s_2734c210", 2, 4), ("s_73ab6ff4", 3, 4), ("s_968c3ff6", 4, 4), ("s_e4c01185", 5, 5)]),
    2: ("s_37fbfae6", []),
    3: ("s_433c2a58", []),
    4: ("s_7542cfea", []),
    5: ("s_7abe0196", []),
})

NOLDAN = ("skill_teacher", {
    1: ("trainer_fs", [("opt1_1", 1, 2), ("opt1_2", 2, 3)]),
    2: ("msg2_1", []),
    3: ("msg2_2", []),
    4: ("error_empty_category", [("back", 0, 1)]),
    5: ("no_qualify", []),
})

# ---- the first phase

PATROL = (F + "fs_patrol_quest_start", {
    1: ("s_b76cc5ed", [("s_240c8c9d", 0, 2), ("s_60a74f25", 0, 5)]),
    2: ("s_2248d7ad", [("s_ec2d9d88", 1, 3), ("s_764478e7", 0, 4)]),
    3: ("s_9ec72704", []),
    4: ("s_e0c9cc07", []),
    5: ("s_1485495", []),
    6: ("s_9e38953b", [("s_d33566f3", 0, 7), ("s_4c695dbd", 0, 8)]),
    7: ("s_cbbe47bb", [("s_d70dba34", 2, 9), ("s_4c695dbd", 0, 8)]),
    8: ("s_649f5207", []),
    9: ("s_61dc9e2d", []),
    10: ("s_4b5df4f5", [("s_6d3ed33b", 3, 11)]),
    11: ("s_1b5216d5", []),
    12: ("s_2872b835", []),
    13: ("s_1f1e059", []),
    14: ("s_491ce1ad", [("s_d70dba34", 2, 9)]),
    15: ("s_fb116507", [("s_199a175c", 4, 12), ("s_d6695e83", 0, 16)]),
    16: ("s_fa12949a", []),
    17: ("s_13f339fe", []),
    18: ("s_7d744b43", []),
    19: ("s_37871f01", []),
    20: ("s_5f2a0dac", []),
    21: ("s_ebd8c749", []),
})

# the same for both of his: rescuing people (from 1), fetching crates (from 40)
WHIP = (F + "village_whip", {
    1: ("s_74140308", [("s_7b35cfbc", 0, 2), ("s_a1ba7ed2", 0, 2)]),
    2: ("s_40681425", [("s_edb238bc", 0, 3), ("s_551d5a8f", 0, 4), ("s_dc446bf8", 0, 3)]),
    3: ("s_e9a9130f", [("s_a767cb3c", 0, 5), ("s_8dace66", 0, 10)]),
    4: ("s_9359f893", [("s_edb238bc", 0, 3), ("s_1dac49d2", 0, 10)]),
    5: ("s_dc8490a", [("s_91bf5d37", 0, 6), ("s_bf15feab", 0, 7), ("s_9129fd1b", 0, 9)]),
    6: ("s_8ccc4e47", [("s_22d4c864", 0, 8), ("s_54d57caf", 0, 9)]),
    7: ("s_7e76f08e", [("s_d18b8c00", 0, 6), ("s_d7ce4a0d", 0, 9)]),
    8: ("s_eefb2830", [("s_d38b8e62", 1, 11), ("s_2fdb8fbd", 0, 9)]),
    9: ("s_6bd93e78", []),
    10: ("s_c2db6878", []),
    11: ("s_3e543459", []),
    12: ("s_ea9470bd", [("s_24aab8ee", 0, 0)]),
    13: ("s_6862142d", []),
    14: ("s_4d0a11ef", []),
    15: ("s_ab0312ab", []),
    16: ("s_ccc7b5db", []),
    17: ("s_bfdaca25", []),
    18: ("s_de007d6", []),
    19: ("s_455e077f", []),
    20: ("s_3c9eddca", []),
    21: ("s_e46c2ff7", []),
    22: ("s_32360540", []),
    40: ("s_35ee8c91", [("s_7b35cfbc", 0, 41), ("s_77e48d5b", 0, 41)]),
    41: ("s_550396aa", [("s_a1ba7ed2", 0, 42), ("s_5d0073c6", 0, 10)]),
    42: ("s_5d4ac8af", [("s_a767cb3c", 0, 43), ("s_33b9135e", 0, 10)]),
    43: ("s_6fb14c74", [("s_22d4c864", 0, 44), ("s_d29a29d0", 0, 47)]),
    44: ("s_e591b8a3", [("s_d9ea288b", 0, 45), ("s_54d57caf", 0, 47)]),
    45: ("s_eefb2830", [("s_34ea67b6", 1, 46), ("s_2fdb8fbd", 0, 47)]),
    46: ("s_edfab808", []),
    47: ("s_321d7941", []),
    48: ("s_ed25aceb", [("s_24aab8ee", 0, 0), ("s_dcf4498e", 2, 50)]),
    49: ("s_cc5225b7", []),
    50: ("s_e780d201", []),
    51: ("s_af518049", []),
    52: ("s_a984d976", []),
    53: ("s_bfc5a85d", []),
})

SIVARRA = (F + "fs_medic_puzzle_head_medic", {
    1: ("s_d46bb0c5", [("s_1024d197", 0, 2), ("s_3228a43d", 0, 3)]),
    2: ("s_1718c6ed", [("s_cc64464a", 0, 4), ("s_69ab9125", 0, 7)]),
    3: ("s_db216f5", []),
    4: ("s_728f65ee", [("s_7857c2a9", 1, 5), ("s_2e7eb20b", 0, 7)]),
    5: ("s_94d417d1", [("s_d17142db", 0, 6), ("s_c4682ea6", 0, 8)]),
    6: ("s_17db6d3c", [("s_3c93827f", 0, 8)]),
    7: ("s_41e66cca", []),
    8: ("s_d08f8eb6", []),
    9: ("s_2fee0236", []),
    10: ("s_fc604056", []),                                                  # the first five
    11: ("s_ddb49891", [("s_86129116", 2, 12), ("s_69ab9125", 0, 13)]),
    12: ("s_464f7bf4", []),
    13: ("s_bef6939f", []),
    14: ("s_a7afcfea", []),
    15: ("s_e15eb34d", [("s_86129116", 2, 12), ("s_69ab9125", 0, 13)]),
    16: ("s_cc506105", []),
    17: ("s_3496f642", []),
    18: ("s_47a32bb0", []),
    19: ("s_8a54510d", []),
    20: ("s_3b984995", []),
    21: ("s_36b08dde", []),
})

# the medical droids: of the first phase and (page 5) of the last
DROID = (F + "fs_medic_puzzle_sick01", {
    1: ("s_95bc25f3", [("s_12ec68a8", 1, 2), ("s_a4d284b1", 0, 3)]),
    2: ("s_3904c58", [("s_67e6df55", 0, 0)]),
    3: ("s_1d567ce1", []),
    4: ("s_bf4eec78", [("s_67e6df55", 0, 6)]),
    5: ("s_fa8f35d7", [("s_b9b27823", 0, 3)]),
    6: ("s_95a8553f", []),
})

QUHAREK = (F + "village_quharek", {
    1: ("s_ebabb0f8", [("s_4beb938f", 0, 2), ("s_f474ed78", 0, 3)]),
    2: ("s_b2dd509a", [("s_8abf86da", 0, 4), ("s_c9f1dbdc", 0, 5)]),
    3: ("s_5ec4a1e", []),
    4: ("s_9cdcc110", [("s_9ae334e4", 0, 6), ("s_75cdc0ad", 0, 7)]),
    5: ("s_8d878ba7", []),
    6: ("s_27808b0b", [("s_ac061a6f", 0, 8), ("s_a4a9c8e0", 0, 7)]),
    7: ("s_52acc0", []),
    8: ("s_e26f0607", [("s_8459377a", 1, 9), ("s_a4a9c8e0", 0, 7)]),
    9: ("s_1b7f8e6d", []),
    10: ("s_16cc0ae1", []),
    11: ("s_be3bc184", []),
    12: ("s_faf1fbe4", []),
    13: ("s_f1a421d", []),
    14: ("s_6a934b47", []),
    15: ("s_e05cc4d4", []),
    16: ("s_fae10418", []),
})

# ---- the second and third

SARGUILLO_2 = (F + "village_sarguillo_2", {
    1: ("s_ffe08b69", [("s_55d76f7", 0, 2)]),
    2: ("s_1cf74704", [("s_c96d6885", 0, 3)]),
    3: ("s_7c5b4636", [("s_59b666a8", 0, 4)]),
    4: ("s_ee7d6b1f", []),
})


def raider(name, offer, warning, start, next_ones, again, done, more):
    """Dageerin, in both phases: 20 + n is what he says before the n-th camp."""
    pages = {
        1: (offer, [("s_b84b366c", 0, 2), ("s_45d6d31e", 0, 3)]),
        2: (more, [("s_4ae25b38" if name == "fs_quests_sad2_conv" else "s_52917b0d", 0, 4), ("s_45d6d31e", 0, 3)]),
        3: ("s_253d75eb", []),
        4: (warning, [("s_faedbf19", 1, 5), ("s_8909d6f9", 0, 3)]),
        5: (start, []),
        6: (again, []),
        7: ("s_86aa30ad", []),
        8: ("s_45e3060a", []),
        9: (done, []),
        10: ("s_be2a8162", []),
        11: ("s_ce50d249", []),
        12: ("s_e874c8c5", []),
        13: ("s_23720024", []),
        14: ("s_ad5c1b56", []),
        15: ("s_e188a139" if name == "fs_quests_sad2_conv" else "s_a4ab4cd7", []),
    }
    for n, text in enumerate(next_ones, 2):
        pages[20 + n] = (text, [("s_1adbadc4", 2, 16), ("s_e1175f92", 0, 3)])
    pages[16] = ("s_1bb0236f" if name == "fs_quests_sad2_conv" else "s_8903f2e3", [])
    return (F + name, pages)


DAGEERIN = raider("fs_quests_sad_conv", "s_b3f0b662", "s_14c652fd", "s_f163f1df",
                  ["s_511b214d", "s_ceb13feb", "s_e549bc85", "s_ae82a454", "s_b1cf9ec4", "s_ace5dd74", "s_744e165e"], "s_71c49afd", "s_21cb22af", "s_bc39cbe0")
DAGEERIN_2 = raider("fs_quests_sad2_conv", "s_ec95030", "s_b39e716", "s_eabbdaa6",
                    ["s_6649d643", "s_f1ccb161", "s_f62934bc", "s_b1cf9ec4", "s_f88c54a", "s_873e5003", "s_f4afc95c"], "s_5a1fb6b3", "s_47d40828", "s_1d03bd79")

EOZLIN = ("quest/force_sensitive/fs_survey", {
    1: ("want_task", [("explain", 0, 2), ("no_task", 0, 3)]),
    2: ("explanation", [("sure", 0, 4), ("no_task", 0, 3)]),
    3: ("too_bad", []),
    4: ("last_piece", [("special_question", 0, 5), ("no_task", 0, 3)]),
    5: ("special_answer_2", [("yes_task", 1, 7), ("no_task", 0, 3)]),
    6: ("special_answer_3", [("yes_task", 1, 7), ("no_task", 0, 3)]),
    7: ("sample_for_aluminum", []),
    8: ("sample_for_iron", []),
    9: ("sample_for_gemstone", []), 10: ("sample_for_energy", []), 11: ("sample_for_ore", []), 12: ("sample_for_copper", []),
    13: ("sample_for_steel", []), 14: ("sample_for_gas", []),
    15: ("thanks", []),
    16: ("wrong_phase", []),
    17: ("youre_busy", []),
    18: ("no_skill", []),
})


def project(name, status, offer, thanks, more, parts, thing=""):
    """Quharek and his droid tell the same of the project: 30 what about, 31 and 32 which part (events 10 + n quality, 20 + n amount)."""
    choose = [(key, 0, 0) for key in parts]
    return {
        30: ("s_261bbc0d", [("s_ff02a401", 5, 0), ("s_39019ea3", 0, 31), ("s_c57c793", 0, 32)]),
        31: ("s_4ccd023a", [("s_a489b2f6", 10, 0)] + [(key, 11 + n, 0) for n, (key, _, _) in enumerate(choose)]),
        32: ("s_4ccd023a", [("s_a489b2f6", 20, 0)] + [(key, 21 + n, 0) for n, (key, _, _) in enumerate(choose)]),
        33: ("s_bc2ccc0e", []),
    }


DEFENSES = ["s_2a94bc85", "s_ca02afa6", "s_87a5e151", "s_36cd5966", "s_574683dc"]
SHIELDS = ["s_f580c83d", "s_b200fa3f", "s_c61bebb1", "s_75024256", "s_10aecfa1", "s_1ccf69c4", "s_e9fef768"]


def foreman(name, status, offer, thanks, more, parts):
    return (F + name, {
        1: ("s_c1dac897", [("s_955b2ddb", 1, 2), (status, 0, 30)]),
        2: (offer, [("s_99347a8f", 0, 3), ("s_e25e215d", 0, 5)]),
        3: ("s_a9474f4a", [("s_4f68f375", 2, 4), ("s_f9d5461c", 0, 5)]),
        4: ("s_e0c642e", []),
        5: ("s_6f1f7b10", []),
        6: ("s_a1a54741", []),
        7: ("s_ef01f5ee", []),
        8: (thanks, [(status, 0, 30)]),
        9: (more, [(status, 0, 30)]),
        **project(name, status, offer, thanks, more, parts),
    })


def lifter(name, schematics, given, add, status, resources, named, parts):
    return (F + name, {
        1: ("s_67afc98f", [(schematics, 1, 2), (add, 2, 3), (status, 0, 30), ("s_2ce1f012", 3, 4), ("s_adcf90d8", 0, 8)]),
        2: (given, []),
        3: ("s_739cd87c", []),
        4: ("s_bf623b9", []), 5: ("s_9750fd54", []), 6: ("s_74be10c7", []), 7: ("s_31b4836a", []),
        8: (named, [("s_20141151", 0, 9)]), 9: (resources, []),
        **project(name, status, "", "", "", parts),
    })


FOREMAN_2 = foreman("quharek_phase_2", "s_baf57f52", "s_cf89ace1", "s_15c7f70f", "s_da07ca0e", DEFENSES)
FOREMAN_3 = foreman("quharek_phase_3", "s_c266e38f", "s_6c81c99f", "s_ed69bd0c", "s_be53a473", SHIELDS)
LIFTER_2 = lifter("qtqc_phase_2", "s_3a6af75d", "s_6ef148af", "s_ebcb651f", "s_baf57f52", "s_cdaf165d", "s_4f3fd2ab", DEFENSES)
LIFTER_3 = lifter("qtqc_phase_3", "s_cbc4b5f7", "s_f273532d", "s_5f230d28", "s_c266e38f", "s_eb275f76", "s_27509fa0", SHIELDS)

COMMANDERS = (F + "combat_quest_p3", {
    1: ("s_822aed71", [("s_43c7c81c", 0, 2), ("s_ab0e6060", 0, 13)]),
    2: ("s_1b62f30b", [("s_a48b66a0", 0, 3), ("s_5604a3fb", 0, 12)]),
    3: ("s_b8a984d3", [("s_52917b0d", 1, 4), ("s_6c565018", 0, 12)]),
    4: ("s_e4a148f5", [("s_527934ce", 0, 5), ("s_8767a129", 0, 7)]),
    5: ("s_7481097c", [("s_dd3cd5d7", 0, 6), ("s_8767a129", 0, 7)]),
    6: ("s_ae1194d7", [("s_8767a129", 0, 7), ("s_206a4b9b", 0, 13)]),
    7: ("s_2a5da4e9", [("s_de9f3fb3", 0, 8), ("s_9bd673a6", 0, 9)]),
    8: ("s_3804b036", [("s_9bd673a6", 0, 9), ("s_206a4b9b", 0, 13)]),
    9: ("s_97bc1b9", [("s_de9f3fb3", 0, 8), ("s_206a4b9b", 0, 13)]),
    # on it: what he has brought
    10: ("s_822aed71", [("s_d403b674", 2, 11), ("s_5d6c3f37", 3, 14), ("s_f3864fa4", 0, 4), ("s_206a4b9b", 0, 13)]),
    11: ("s_c012ae2b", []),
    12: ("s_50cdfefd", []),
    13: ("s_54db1a8e", []),
    14: ("s_51775d2e", []),
    15: ("s_5ee8eee8", []),
    16: ("s_476f5295", []),
    17: ("s_2c9f72e9", []),
})

# ---- the fourth

ASSAULT = (F + "defend_the_village", {
    1: ("s_d2fe23af", [("s_6e8bed18", 1, 2), ("s_95fe56b2", 2, 2), ("s_64cad97c", 0, 9)]),
    2: ("s_cb3652f", [("s_c382b2d0", 0, 3), ("s_a30c1a53", 3, 6)]),
    3: ("s_ee72ef65", [("s_f9a0517", 3, 6), ("s_ed6ed8a4", 0, 4)]),
    4: ("s_2647addd", [("s_a30c1a53", 3, 6), ("s_2b2d70cd", 0, 5)]),
    5: ("s_982a066f", []),
    6: ("s_db99c818", []),
    7: ("s_c9be571d", []),
    8: ("s_1a9b1371", []),
    9: ("s_918a48b8", []),
    10: ("s_41ea5583", []),
    11: ("s_a2665c7f", []),
})

SUPPORT = (F + "fs_combat_healing_quest", {
    1: ("s_7ed32afc", [("s_8fddaea0", 0, 2), ("s_d4d1a11f", 0, 3)]),
    2: ("s_ad2d5f2b", [("s_25b83816", 1, 4), ("s_5d4f7fdb", 0, 5)]),
    3: ("s_df4917e", []),
    4: ("s_1f0513d3", []),
    5: ("s_8c663fab", []),
    6: ("s_e6d3592a", [("s_67e6df55", 0, 7)]),
    7: ("s_e734fdf3", []),
    8: ("s_8d7b6d3", []),
    9: ("s_6a7931f2", [("s_aa2e6c00", 2, 10), ("s_2e7fd1c", 0, 11)]),
    10: ("s_3fd56843", []),
    11: ("s_671a071f", []),
    12: ("s_5b948c11", []),
    13: ("s_7263868e", []),
    14: ("s_14e60463", []),
    15: ("s_5b2d3e0f", []),
    16: ("s_48b1807b", []),
    17: ("s_a7b82bb9", []),
})

ENGINEER = (F + "fs_phase4_chief_engineer", {
    1: ("s_cbc96768", [("s_59f5cee6", 0, 2), ("s_eac5593c", 0, 12)]),
    2: ("s_1a960799", [("s_61fa9d29", 0, 3), ("s_94925b50", 0, 12)]),
    3: ("s_bf01c6a4", [("s_7f1492c", 0, 4), ("s_a69082f1", 0, 12)]),
    4: ("s_e0f6c467", [("s_8e1d9e8a", 1, 5), ("s_85cf8e18", 0, 13)]),
    5: ("s_b69a10cf", [("s_f75c2f80", 2, 6), ("s_7f1e8a0c", 3, 6), ("s_59f634d7", 4, 6), ("s_69b44245", 0, 7)]),
    6: ("s_dd8b435", []),
    7: ("s_d38355d4", []),
    8: ("s_6c741657", [("s_a2e520b8", 0, 9), ("s_c7baf80c", 0, 14), ("s_bab2829b", 0, 15), ("s_7496bddd", 0, 16), ("s_e3e36f42", 5, 10), ("s_5542b04b", 0, 7)]),
    9: ("s_29622c26", [("s_f75c2f80", 2, 6), ("s_7f1e8a0c", 3, 6), ("s_59f634d7", 4, 6)]),
    10: ("s_64391455", [("s_121666b3", 6, 17), ("s_4294034a", 0, 18)]),
    11: ("s_50191de0", []),
    12: ("s_dc34bd9c", []),
    13: ("s_3196d2e0", []),
    14: ("s_4bcdc402", []), 15: ("s_65f76975", []), 16: ("s_f9732f00", []),
    17: ("s_860baf7e", [("s_4136c2df", 7, 19)]),
    18: ("s_742ff942", []),
    19: ("s_8b482724", []),
    20: ("s_bce29099", []),
    21: ("s_ec479e11", [("s_6516bd5a", 7, 19)]),
    22: ("s_199cece6", []),
    23: ("s_9caa26f9", []),
    24: ("s_5062e892", [("s_ff872480", 1, 5), ("s_174ddced", 0, 12)]),
    25: ("s_e77051e7", []),
})

GADGETS = (F + "fs_gadget_specialist", {
    1: ("s_5a562246", [("s_79fe19ed", 0, 2), ("s_5542b04b", 0, 12)]),
    2: ("s_b49f7181", [("s_85bd3ae2", 0, 3), ("s_55082d0b", 0, 11)]),
    3: ("s_4389624e", [("s_a1dd9b9e", 0, 4)]),
    4: ("s_be68030a", [("s_be1b8c5a", 0, 5), ("s_4d7434d2", 0, 10)]),
    5: ("s_e5c058a8", [("s_fff0f4f2", 0, 6), ("s_46bdeee4", 0, 10)]),
    6: ("s_e79d337", [("s_b9f237f", 0, 7)]),
    7: ("s_bdedc5e2", [("s_a8749106", 1, 8), ("s_8fe6a678", 0, 9)]),
    8: ("s_bdcd33ef", []),
    9: ("s_6d9d310", []),
    10: ("s_533919fc", []),
    11: ("s_3d8991fc", []),
    12: ("s_1283cb1c", []),
    13: ("s_7045a2d7", [("s_a8749106", 1, 8), ("s_8fe6a678", 0, 9)]),
    14: ("s_b518079a", []),
    15: ("s_faaeb65f", []),
    16: ("s_5a562246", [("s_c7baf80c", 0, 17), ("s_bab2829b", 0, 18), ("s_7f396fce", 0, 19), ("s_b867b2e4", 0, 20), ("s_fe739220", 0, 21), ("s_5542b04b", 0, 12)]),
    17: ("s_4bcdc402", []), 18: ("s_65f76975", []), 19: ("s_f9732f00", []), 20: ("s_70253663", []), 21: ("s_d8a8c77e", []),
})

# ---- those with nothing to give

PRISONER = (F + "fs_reflex1_prisoner", {
    1: ("s_2a6f5720", []), 2: ("s_e9ddb716", []), 3: ("s_f77ac89f", []), 4: ("s_e4480cdc", []), 5: ("s_1150de7c", []), 6: ("s_780bc309", []),
})
QUHAREK_4 = (F + "quharek_phase_4", {
    1: ("s_c3af3465", [("s_30920b89", 0, 2), ("s_c9211a00", 0, 3)]),
    2: ("s_1fcf4289", [("s_8a61b230", 0, 4), ("s_46847c8d", 0, 5), ("s_c9211a00", 0, 3)]),
    3: ("s_55ff471a", [("s_f3f4fde4", 0, 6)]),
    4: ("s_4909db59", []), 5: ("s_3a5501aa", []), 6: ("s_cae55dfb", []),
})
FATHER = (F + "fs_village_convo3_m", {
    1: ("s_a6600b37", [("s_ce4f7c2b", 0, 2), ("s_351f9414", 0, 3), ("s_29e5bb06", 0, 12)]),
    2: ("s_9cabeaee", [("s_f7ae6df2", 0, 11), ("s_351f9414", 0, 3)]),
    3: ("s_c2be1811", [("s_30d6ee6", 0, 4), ("s_76a2d8f9", 0, 5)]),
    4: ("s_93ec538d", [("s_2b466883", 0, 6), ("s_da63f16c", 0, 7)]),
    5: ("s_3d31f978", [("s_d3683f06", 0, 8), ("s_cf2480fb", 0, 9)]),
    6: ("s_4ac0f748", [("s_d652c1bf", 0, 10), ("s_538ba7a9", 0, 11)]),
    7: ("s_671177b7", [("s_e14b17f4", 0, 8), ("s_21fd07e3", 0, 10)]),
    8: ("s_bf567533", []),
    9: ("s_60c9d96a", [("s_e1ee18d4", 0, 12)]),
    10: ("s_69bb013d", []), 11: ("s_a9268707", []), 12: ("s_5cca5b41", []),
})
PLANTER = (F + "fs_village_convo4_f", {
    1: ("s_21bb400d", [("s_34b7d87e", 0, 2), ("s_3f5944d5", 0, 3)]), 2: ("s_c3a7b9e4", []), 3: ("s_62809d8c", []),
})
CHILD = (F + "fs_village_convo5_f", {
    1: ("s_55a1b0c", [("s_f8f7c983", 0, 2), ("s_f4998e85", 0, 3), ("s_e6772f13", 0, 4), ("s_5f65644b", 0, 5)]),
    2: ("s_f02cea2", []), 3: ("s_38f5722b", []), 4: ("s_ef3f73aa", [("s_409c13d6", 0, 9), ("s_66242968", 0, 10)]),
    5: ("s_afe7471", [("s_1aebf838", 0, 11), ("s_5f65644b", 0, 6)]),
    6: ("s_fb77af66", [("s_6bbd64da", 0, 7), ("s_71d67ffc", 0, 8)]),
    7: ("s_de00afa9", [("s_c4ca664e", 0, 12), ("s_71d67ffc", 0, 8)]),
    8: ("s_42584442", []),
    9: ("s_38602b56", [("s_126e325b", 0, 13), ("s_f04bc948", 0, 14)]),
    10: ("s_97efc39d", [("s_98eb2667", 0, 15), ("s_63df3a78", 0, 16)]),
    11: ("s_900f01d1", []), 12: ("s_1c688d82", []), 13: ("s_eca871b0", []), 14: ("s_6d6ef87a", []),
    15: ("s_df5087e7", [("s_3b00b466", 0, 17)]),
    16: ("s_a78b5781", []), 17: ("s_cb9faa", []),
})
TRADER = (F + "fs_village_convo6_m", {
    1: ("s_98f1d36", [("s_564850b4", 0, 2), ("s_8ce975f3", 0, 3), ("s_f39a113e", 0, 4)]),
    2: ("s_af4a93c0", [("s_223add4d", 0, 5), ("s_bf977dc7", 0, 6)]),
    3: ("s_d59bf8d6", [("s_60109f4d", 0, 7), ("s_9cb8cd84", 0, 8)]),
    4: ("s_6e0cc829", []),
    5: ("s_2370af8f", [("s_a3809553", 0, 9), ("s_abaeae10", 0, 10)]),
    6: ("s_2d2307c4", [("s_cd1f47c5", 0, 11)]),
    7: ("s_b86c2d97", []),
    8: ("s_b1b21b87", [("s_cd1f47c5", 0, 11)]),
    9: ("s_fd4a5d92", [("s_34f24948", 0, 12), ("s_9d65b97c", 0, 12)]),
    10: ("s_51724d30", []), 11: ("s_c743096f", []), 12: ("s_7e6f0d3e", []),
})
FARMER = (F + "fs_village_convo7", {
    1: ("s_6cf0908b", [("s_2c9520b6", 0, 2), ("s_c7fdb62e", 0, 3), ("s_52cf32e2", 0, 4)]),
    2: ("s_a9fdde5e", [("s_52cf32e2", 0, 4), ("s_c7fdb62e", 0, 3)]),
    3: ("s_76ef710f", [("s_a232b8a1", 0, 5), ("s_ecdfe4b4", 0, 6)]),
    4: ("s_20f19cdd", [("s_c031923", 0, 7), ("s_af8eece8", 0, 7)]),
    5: ("s_50b2b480", [("s_ecdfe4b4", 0, 6)]),
    6: ("s_d948941a", []),
    7: ("s_bc23678f", [("s_e00ac98e", 0, 8)]),
    8: ("s_c24ab601", [("s_9f2c88cd", 0, 9), ("s_76887815", 0, 11)]),
    9: ("s_5d7bd117", [("s_77e48d5b", 0, 10), ("s_1bb44cf9", 0, 10)]),
    10: ("s_bf08330a", []), 11: ("s_fb0e2a0", []),
})

TALKS = {name: value for name, value in list(globals().items()) if name.isupper() and isinstance(value, tuple) and isinstance(value[1], dict)}
