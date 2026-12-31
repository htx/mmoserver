"""What the survivors of the Geonosian laboratory say, and those who tell of it: pages of the client's own files (string/en/conversation/biogenic_*), for laboratory_sql.py.

The form is that of village_talks.py. The events are data/script/quests/laboratory/people.cs's, class Say. The files have no order: which answer follows
on what is reconstructed from what they say.
"""

F = "conversation/biogenic_"
MAP, SELL, BEEN, CODES, KEY, HAS_CODES, PLANS, DATA = range(1, 9)

# At the entrance; he has the first code in his head.
MADMAN = (F + "crazyguy", {
    1: ("s_80c190c3", [("s_f6dd63d", 0, 2), ("s_5d16248c", 0, 3), ("s_e5f4a149", 0, 4)]),
    2: ("s_1c4a552c", [("s_e34d6272", 0, 5), ("s_564ba87", 0, 6), ("s_c182d8fb", 0, 7)]),
    3: ("s_74fbbad2", [("s_9c653067", 0, 6), ("s_a8cf80a2", 0, 7)]),
    4: ("s_a9f69fb7", [("s_d87072f3", 0, 8), ("s_be321a24", 0, 7)]),
    5: ("s_3e250a", [("s_64bc92a0", 0, 8), ("s_70a572af", 0, 7)]),
    6: ("s_14b63e24", [("s_1c8bddbb", 0, 10), ("s_64bc92a0", 0, 8), ("s_a8cf80a2", 0, 7)]),
    7: ("s_23bcaf58", []),
    8: ("s_469eaf3a", [("s_e1fbb5ed", 0, 9), ("s_daa5a74d", 0, 7)]),
    9: ("s_d166b780", [("s_1c8bddbb", 0, 10), ("s_20413fbf", 0, 7)]),
    10: ("s_3a0e3163", [("s_fd7a670e", 0, 11), ("s_d5e04dc5", 0, 12), ("s_3157939", 0, 7)]),
    11: ("s_68d073fe", [("s_6b830d", 0, 13)]),
    12: ("s_91c86ae2", [("s_fd7a670e", 0, 11), ("s_f0a82cfa", 0, 7)]),
    13: ("s_1300ed43", []),
    20: ("s_4e52ced2", [("s_a64c5d9e", 0, 21), ("s_9499432", 0, 7)]),
    21: ("s_91c86ae2", [("s_cc90aebb", 0, 7)]),
})

SECURITY = (F + "securitytech", {
    1: ("s_7df9e17e", [("s_a35c0e94", 0, 2), ("s_d7b11a2", 0, 2), ("s_55b3a778", 0, 3), ("s_367aaeab", 0, 4)]),
    2: ("s_5b2ec95c", [("s_2ba5e1a3", 0, 3), ("s_c9c438be", 0, 9), ("s_e8b00610", 0, 4)]),
    3: ("s_f6349bd9", [("s_bdace841", 0, 5), ("s_77c97efc", 0, 6), ("s_28594fa2", 0, 7), ("s_db64ccb5", 0, 4)]),
    4: ("s_3605064", []),
    5: ("s_164b2134", [("s_c9c438be", 0, 9), ("s_77c97efc", 0, 6), ("s_28594fa2", 0, 7)]),
    6: ("s_2066c897", [("s_83dc19a", 0, 8), ("s_2ea369ee", 0, 12)]),
    7: ("s_b49b50a8", [("s_83dc19a", 0, 8), ("s_3f226fbc", 0, 13)]),
    8: ("s_914ffdda", [("s_8cd04dbf", 0, 10), ("s_1ea74b0a", 0, 9), ("s_4a0eda9c", 0, 13)]),
    9: ("s_6738bb52", [("s_8cd04dbf", 0, 10), ("s_77c97efc", 0, 6), ("s_28594fa2", 0, 7), ("s_1ea74b0a", 0, 11)]),
    10: ("s_8913cdec", [("s_1ea74b0a", 0, 11), ("s_e32d6faf", 0, 14), ("s_4a0eda9c", 0, 13)]),
    11: ("s_54c04cd6", [("s_8cd04dbf", 0, 10), ("s_e32d6faf", 0, 14), ("s_4a0eda9c", 0, 13)]),
    12: ("s_802edca9", []),
    13: ("s_d8be16a3", []),
    14: ("s_19aa7018", [("s_2ea369ee", 0, 12)]),
    20: ("s_71d4af18", [("s_a57fff7e", 0, 21), ("s_4bf538ac", 0, 10), ("s_4e67874f", 0, 11), ("s_5147321f", 0, 13)]),
    21: ("s_6dcc098c", []),
})

# He was digging when the spiders came.
DIGGER = (F + "construction", {
    1: ("s_1df6adfc", [("s_e4b06f76", 0, 2), ("s_355bc632", 0, 3), ("s_5fe23666", 0, 4)]),
    2: ("s_eb771a95", [("s_355bc632", 0, 3), ("s_c30b797d", 0, 5)]),
    3: ("s_75118515", [("s_c30b797d", 0, 5), ("s_e4b06f76", 0, 5)]),
    4: ("s_23041b9a", [("s_add15db6", 0, 6)]),
    5: ("s_1d440dae", [("s_82e89d37", 0, 6), ("s_add15db6", 0, 6)]),
    6: ("s_c1d58076", []),
    20: ("s_dc2d689c", []),
})

ENGINEER = (F + "engineertech", {
    1: ("s_3d90816", [("s_428087e9", 0, 2), ("s_56fde3ca", 0, 3), ("s_99c2fa91", 0, 2), ("s_9d6ccb86", 0, 9)]),
    2: ("s_5fe76a83", [("s_30c757f6", 0, 4), ("s_a767cb3c", 0, 7), ("s_926a3bb3", 0, 9)]),
    3: ("s_6569e789", [("s_30c757f6", 0, 4), ("s_dc2e08dd", 0, 7), ("s_bf0dd8c0", 0, 9)]),
    4: ("s_347a730", [("s_dd67013", 0, 5), ("s_a767cb3c", 0, 7)]),
    5: ("s_1615f465", [("s_eb038dde", 0, 6), ("s_a767cb3c", 0, 7), ("s_c1eda1a3", 0, 9)]),
    6: ("s_5933b1d0", [("s_d2de343f", 0, 8), ("s_bf0dd8c0", 0, 10)]),
    7: ("s_9541ca42", [("s_d2de343f", 0, 8), ("s_d7f1b726", 0, 11), ("s_bf0dd8c0", 0, 10)]),
    8: ("s_aa71d09d", [("s_df0aaba0", 0, 12), ("s_b3d8b98a", 0, 11)]),
    9: ("s_69a2ad00", []),
    10: ("s_94350653", []),
    11: ("s_e61f6f04", []),
    12: ("s_f8f36834", [("s_b3d8b98a", 0, 11)]),
    # he has the datapad
    20: ("s_2c2921ad", [("s_a7b6a9c7", KEY, 21), ("s_da5959ed", KEY, 22)]),
    21: ("s_c8edf6a4", [("s_cd2b08bc", 0, 23)]),
    22: ("s_a3101911", [("s_df0aaba0", 0, 24), ("s_cd2b08bc", 0, 23)]),
    23: ("s_b8cdda4", []),
    24: ("s_f8f36834", [("s_cd2b08bc", 0, 23)]),
    # he hasn't yet
    30: ("s_2c2921ad", [("s_27707b65", 0, 31)]),
    31: ("s_76e305ae", []),
    40: ("s_8c024a43", []),
})

# He has the codes, and can't get back.
ASSISTANT = (F + "assistant", {
    1: ("s_7dfa7256", [("s_ea2d9bb0", 0, 2), ("s_82bc35bf", 0, 3), ("s_89ca9e86", CODES, 6), ("s_81b17df9", 0, 9)]),
    2: ("s_c3bd7233", [("s_82bc35bf", 0, 3), ("s_761ee240", CODES, 5), ("s_eeaf9e0b", 0, 9)]),
    3: ("s_255de7f7", [("s_ea2d9bb0", 0, 2), ("s_950188fd", 0, 4), ("s_81b17df9", 0, 9)]),
    4: ("s_be849f7b", [("s_33eb85b5", CODES, 7), ("s_eeaf9e0b", 0, 9)]),
    5: ("s_c251c56d", [("s_457410bd", 0, 10)]),
    6: ("s_d8a95d57", [("s_457410bd", 0, 10), ("s_114e560", 0, 10)]),
    7: ("s_b856cb2e", [("s_457410bd", 0, 10)]),
    9: ("s_aa495893", []),
    10: ("s_4b2c2992", []),
    20: ("s_b5c70166", []),
    30: ("s_25e7c7e7", []),
})

# In the office; his colleagues are in the first of the genetics laboratories.
SCIENTIST = (F + "scientist_human", {
    1: ("s_ba27cb12", [("s_dc4694a0", 0, 2), ("s_3c5b4784", 0, 3), ("s_e79d7d15", 0, 2)]),
    2: ("s_d080da0e", [("s_1c8bddbb", PLANS, 4), ("s_7516dec7", 0, 5)]),
    3: ("s_7e89fa19", [("s_1c8bddbb", PLANS, 4), ("s_46b9a9b7", 0, 6)]),
    4: ("s_ce30b8e3", [("s_f891f03f", 0, 7), ("s_4136c2df", 0, 7)]),
    5: ("s_e2c55073", [("s_e79d7d15", PLANS, 7), ("s_c28dc6ef", 0, 6)]),
    6: ("s_b076c975", [("s_259e4732", 0, 8), ("s_a2a14f83", 0, 9)]),
    7: ("s_5044c295", [("s_259e4732", 0, 8), ("s_a2a14f83", 0, 9)]),
    8: ("s_976331da", []),
    9: ("s_37a3f14d", []),
    20: ("s_6fc909ee", []),
})

LAB_ONE = (F + "scientist_generic_01", {
    1: ("s_9acbce38", [("s_e2ab2c6d", 0, 2), ("s_cc366e42", 0, 3), ("s_4f78511c", 0, 7)]),
    2: ("s_4d2b85dc", [("s_431dec6f", 0, 5), ("s_a5b3f77", 0, 4), ("s_4d153d91", 0, 7)]),
    3: ("s_28b15c94", [("s_e2ab2c6d", 0, 2)]),
    4: ("s_c6a7e0ad", [("s_1e9bb201", 0, 5), ("s_432d5b3d", 0, 6)]),
    5: ("s_6cabcaaf", []),
    6: ("s_295ff7c4", []),
    7: ("s_a1480651", []),
    20: ("s_7c08824f", []),
})

LAB_TWO = (F + "scientist_generic_02", {
    1: ("s_25dab86a", [("s_138d31dc", 0, 2), ("s_f2a471b5", 0, 3), ("s_8da0f5e3", 0, 4)]),
    2: ("s_ab3423ac", [("s_f89f44ba", 0, 5), ("s_787513b2", 0, 6)]),
    3: ("s_c0da7db8", [("s_3cfc62f2", 0, 2), ("s_8da0f5e3", 0, 4)]),
    4: ("s_4a7c5f71", [("s_ff058355", 0, 2), ("s_a31ce3f3", 0, 7)]),
    5: ("s_729e1a36", []),
    6: ("s_fe7a5e25", []),
    7: ("s_7394ff2a", []),
    20: ("s_1efc7a3c", []),
})

GUILTY = (F + "scientist_generic_03", {
    1: ("s_fda0157f", [("s_87bb58ec", 0, 2), ("s_e82d7c74", 0, 3), ("s_95fa4e8", 0, 6)]),
    2: ("s_611a9cf7", [("s_5b104c75", 0, 4), ("s_b4e9b11d", 0, 5)]),
    3: ("s_64f42fb0", [("s_5b104c75", 0, 4), ("s_b4e9b11d", 0, 5)]),
    4: ("s_aed85251", []),
    5: ("s_a55d1241", [("s_5b104c75", 0, 4)]),
    6: ("s_5a0551a4", []),
    20: ("s_b5665d3a", []),
})

# Above the cages. He dies there.
DYING = (F + "scientist_geonosian", {
    1: ("s_a59fc522", [("s_f612da3", 0, 2), ("s_720b306c", 0, 3)]),
    2: ("s_3b597458", [("s_4c6bb27a", DATA, 5), ("s_52a88e99", DATA, 5)]),
    3: ("s_7ddd5bf5", [("s_4c6bb27a", DATA, 5), ("s_52a88e99", DATA, 5)]),
    5: ("s_30d18e8f", [("s_ab9b9023", 0, 0)]),
    20: ("s_5d99d708", []),
})

IMPERIAL_HERALD = (F + "herald_02", {
    1: ("s_9c1f1aa9", [("s_d029dd34", 0, 2), ("s_66a4dded", 0, 6)]),
    2: ("s_16124dd5", [("s_8d4bd762", 0, 3), ("s_657f5904", 0, 7)]),
    3: ("s_86248d8c", [("s_d736fda3", 0, 4), ("s_edb238bc", 0, 4)]),
    4: ("s_c6f4650", [("s_373c8ad", 0, 5)]),
    5: ("s_978ff349", [("s_678d7eec", 0, 8)]),
    6: ("s_40cc2c96", []),
    7: ("s_87f743f", []),
    8: ("s_ee774a3d", [("s_9326b612", 0, 9), ("s_9288900f", 0, 9)]),
    9: ("s_8f9bb5cc", []),
    20: ("s_41db0c1b", []),
})

REBEL_HERALD = (F + "herald_03", {
    1: ("s_569d6129", [("s_c2f063ae", 0, 2), ("s_e35ee05f", 0, 7)]),
    2: ("s_7fd67d96", [("s_9e41444d", 0, 3), ("s_f8365ece", 0, 4), ("s_b3ba542c", 0, 7)]),
    3: ("s_2991cadd", [("s_f8365ece", 0, 4)]),
    4: ("s_1711fd92", [("s_2b10b66c", 0, 5)]),
    5: ("s_d6d8b3ab", [("s_1b751405", 0, 6)]),
    6: ("s_5ea784e0", []),
    7: ("s_8ae9c189", []),
    20: ("s_ededde72", []),
})

# A miner of the outpost on Yavin IV: he has seen the cave, and nobody believes him.
MINER = (F + "herald_dealer", {
    1: ("s_ca3bfa0f", [("s_321d898b", 0, 2), ("s_e13e9abc", 0, 7), ("s_e4e38e80", 0, 20)]),
    2: ("s_3dc0cd9d", [("s_b1be0157", 0, 3), ("s_7828a8aa", 0, 5), ("s_1f5ef4a0", 0, 4), ("s_aa4a4ec4", 0, 6)]),
    3: ("s_bbf0856c", [("s_7828a8aa", 0, 5), ("s_aa4a4ec4", 0, 6), ("s_e13e9abc", 0, 7)]),
    4: ("s_e998f1ae", [("s_7828a8aa", 0, 5), ("s_5c031163", 0, 20)]),
    5: ("s_827f01ce", [("s_c0036582", 0, 8), ("s_674fdb0a", 0, 9), ("s_d78255c2", 0, 20)]),
    6: ("s_ac44ebc8", [("s_7828a8aa", 0, 5), ("s_d78255c2", 0, 20)]),
    7: ("s_2688b2a3", [("s_61f5ac3", 0, 10), ("s_2608508b", 0, 20)]),
    8: ("s_12f0f46", [("s_6ecc5ef7", 0, 11), ("s_53fdb2c3", 0, 20)]),
    9: ("s_a70cda4", [("s_6ecc5ef7", 0, 11), ("s_53fdb2c3", 0, 20)]),
    10: ("s_5b67bd", [("s_8d32acbf", 0, 11), ("s_53fdb2c3", 0, 20)]),
    11: ("s_86db3ca8", [("s_e00ac98e", 0, 12)]),
    12: ("s_83b0842f", [("s_72308e43", 0, 13), ("s_1fc825af", MAP, 15), ("s_490e56dd", 0, 20)]),
    13: ("s_1945c2e", [("s_113ae28f", MAP, 14), ("s_894992c6", BEEN, 16), ("s_9c48be16", 0, 19)]),
    14: ("s_b9c59c4a", []),
    15: ("s_ec4e1fe", []),
    16: ("s_8a046130", [("s_52beeae8", SELL, 0), ("s_2b7c5c5a", 0, 17)]),
    17: ("s_ce4b0ac8", []),
    18: ("s_46aee9", [("s_520ae1e7", BEEN, 16), ("s_93f3969d", 0, 19)]),
    19: ("s_f2d5ae08", [("s_113ae28f", MAP, 14)]),
    20: ("s_188c477d", []),
})

TALKS = {"MADMAN": MADMAN, "SECURITY": SECURITY, "DIGGER": DIGGER, "ENGINEER": ENGINEER, "ASSISTANT": ASSISTANT, "SCIENTIST": SCIENTIST, "LAB_ONE": LAB_ONE, "LAB_TWO": LAB_TWO, "GUILTY": GUILTY,
         "DYING": DYING, "IMPERIAL_HERALD": IMPERIAL_HERALD, "REBEL_HERALD": REBEL_HERALD, "MINER": MINER}
