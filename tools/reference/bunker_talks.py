"""What the people in the Death Watch bunker say, and those who send one there: pages of the client's own files (string/en/conversation/death_watch_*, boba_fett), for bunker_sql.py.

The form is that of village_talks.py. The events are data/script/quests/bunker/people.cs's, class Say. The files have no order: which answer follows
on what is reconstructed from what they say.
"""

F = "conversation/death_watch_"
ACCEPT, TO_CLEAN, BATTERY, PUMPS, REWARD, MORE, RAGE, PROMISE, CURE, MEDICINE, WASH, VENT, TAKE, DELIVER, QUIT, NEW_DROID = range(1, 17)

# Japer Witter, in the mines: a battery, then water for the drill.
FOREMAN = (F + "foreman", {
    1: ("s_8dc6968d", [("s_637e6c80", 0, 2), ("s_7d2eea07", 0, 3)]),
    2: ("s_81b8b95b", [("s_57097d43", 0, 3), ("s_7d2eea07", 0, 3)]),
    3: ("s_dd6f26cc", [("s_1c4d0bbb", 0, 4), ("s_7d65b570", 0, 5)]),
    4: ("s_e83ca277", [("s_7d65b570", 0, 5)]),
    5: ("s_7a654750", [("s_2de77a24", 0, 6), ("s_968923c1", 0, 8)]),
    6: ("s_1fe41c46", [("s_687ef712", 0, 7), ("s_54ee97f2", 0, 13)]),
    7: ("s_c2d12633", [("s_19ecd0cd", 0, 9), ("s_2236f9d7", 0, 10), ("s_8bbe4b84", 0, 11)]),
    8: ("s_b75a73ed", [("s_82599d96", 0, 6), ("s_4e099c6a", 0, 7)]),
    9: ("s_645da2b5", [("s_8bbe4b84", 0, 11), ("s_2236f9d7", 0, 10), ("s_f501c596", 0, 13)]),
    10: ("s_45d9624a", [("s_6c1f32dd", 0, 12), ("s_8bbe4b84", 0, 11), ("s_71ad5afa", 0, 13)]),
    11: ("s_471cd71d", [("s_26fa42a7", ACCEPT, 14), ("s_1265571c", 0, 15), ("s_f501c596", 0, 13)]),
    12: ("s_d1b18b50", [("s_ce027a15", ACCEPT, 14), ("s_71ad5afa", 0, 13)]),
    13: ("s_d8f6c63f", []),
    14: ("s_de774e37", []),
    15: ("s_c7f1e2ee", [("s_f73c5ae7", 0, 12), ("s_26fa42a7", ACCEPT, 14), ("s_baac9005", 0, 13)]),
    # he has said no before
    16: ("s_1511575f", [("s_26fa42a7", ACCEPT, 14), ("s_f2b532b6", 0, 7), ("s_54ee97f2", 0, 17)]),
    17: ("s_8f36c784", []),
    # it went wrong a short time ago
    18: ("s_d9db9b00", []),
    # looking for Haldo
    20: ("s_4f17ac67", [("s_c825f420", 0, 21), ("s_f73c5ae7", 0, 22)]),
    21: ("s_fb5cf4cd", []),
    22: ("s_44557f4a", [("s_c825f420", 0, 21)]),
    # the battery, from Haldo or off his corpse
    30: ("s_27b9acbc", [("s_5dbddef", 0, 33), ("s_bdb717fb", 0, 34)]),
    31: ("s_3310d1b6", [("s_d62e85a9", 0, 32)]),
    32: ("s_9b4dd6c7", [("s_5dbddef", 0, 33), ("s_bdb717fb", 0, 34)]),
    33: ("s_d1eff807", [("s_b5a845f9", TO_CLEAN, 36), ("s_728cbacc", 0, 35), ("s_a618b93a", 0, 38)]),
    34: ("s_9cf7119e", [("s_b5a845f9", TO_CLEAN, 36), ("s_7fe1c6d7", 0, 35), ("s_a618b93a", 0, 38)]),
    35: ("s_51b7892e", [("s_6204ccac", TO_CLEAN, 36), ("s_4d8102d5", TO_CLEAN, 36), ("s_a618b93a", 0, 38)]),
    36: ("s_bc5213a", [("s_dd657c44", 0, 37), ("s_9bea7011", 0, 37)]),
    37: ("s_787e689e", []),
    38: ("s_579c9bc5", []),
    40: ("s_7b9dc7c7", [("s_145fd34", 0, 41), ("s_5dbddef", 0, 36)]),
    41: ("s_3b67f1eb", []),
    # clean
    50: ("s_dd7c0dd3", [("s_44bb7cbc", BATTERY, 51)]),
    51: ("s_286d283f", [("s_83d1549d", 0, 52), ("s_b491aba5", 0, 53)]),
    52: ("s_e5e9e886", [("s_d4b1da9f", PUMPS, 56), ("s_5597accd", 0, 55), ("s_3055077f", 0, 58)]),
    53: ("s_8deeb761", [("s_83d1549d", 0, 52)]),
    55: ("s_b4feb773", [("s_d4b1da9f", PUMPS, 56), ("s_c04f0d0d", 0, 57), ("s_3055077f", 0, 58)]),
    56: ("s_262e7b86", []),
    57: ("s_95879f15", [("s_d4b1da9f", PUMPS, 56), ("s_3055077f", 0, 58)]),
    58: ("s_23cbff5d", []),
    59: ("s_286d283f", [("s_83d1549d", 0, 52), ("s_b491aba5", 0, 53)]),
    60: ("s_4af1601a", [("s_e55f453d", 0, 61), ("s_b99aaac2", 0, 58)]),
    61: ("s_6b8a415c", []),
    # water
    70: ("s_1b208070", [("s_dbf0d0f9", REWARD, 73), ("s_ed0d4e5a", 0, 72)]),
    72: ("s_95879f15", [("s_dbf0d0f9", REWARD, 73)]),
    73: ("s_18426338", []),
    74: ("s_52f3e83e", []),
    # later: every few days a little more
    80: ("s_e1dd8e6e", [("s_dbf0d0f9", MORE, 81)]),
    81: ("s_63fae5b4", []),
    82: ("s_5af847c7", []),
    83: ("s_1d1d45a9", []),
})

HALDO = (F + "insane_miner", {
    1: ("s_21632dd", [("s_3fb7180e", 0, 2), ("s_7c3e9069", RAGE, 3), ("s_4fe1bc67", RAGE, 3)]),
    2: ("s_87bb258b", [("s_16968d33", PROMISE, 4), ("s_7c3e9069", RAGE, 3)]),
    3: ("s_99f3d3be", []),
    4: ("s_2ff0df5", []),
    5: ("s_ce67a12e", [("s_42a2316b", CURE, 6), ("s_7c83bd45", 0, 7), ("s_7c3e9069", RAGE, 3)]),
    6: ("s_e810685f", []),
    7: ("s_2efed805", []),
    8: ("s_c2b7bf76", []),
})

MEDICAL_DROID = (F + "medical_droid", {
    1: ("s_22f2cc9b", [("s_ab36bcfc", MEDICINE, 2), ("s_82d3782a", 0, 3)]),
    2: ("s_6a6a070d", []),
    3: ("s_52a263b9", []),
    4: ("s_46d286cc", []),
})

TREADWELL = (F + "treadwell", {
    1: ("s_9208410d", [("s_4fcd015f", WASH, 2), ("s_8e9e4ef9", 0, 2)]),
    2: ("s_9208410d", []),
})

# The mines' ventilation.
TECHNICIAN = (F + "technician", {
    1: ("s_8b67f49d", [("s_bb1676fc", 0, 2), ("s_1cc2ceff", 0, 3), ("s_cbf95857", 0, 9)]),
    2: ("s_f7d4b8be", [("s_a0c1a32f", 0, 4), ("s_406a4ae2", 0, 5), ("s_d7a232dc", 0, 3)]),
    3: ("s_25e933d3", [("s_c4446dd7", 0, 6), ("s_a0c1a32f", 0, 4)]),
    4: ("s_a8fb8b64", [("s_bd5476c4", 0, 7), ("s_72f8ec3a", 0, 8)]),
    5: ("s_bb18b90f", [("s_bd5476c4", 0, 7), ("s_72f8ec3a", 0, 8)]),
    6: ("s_45ae332c", [("s_a0c1a32f", 0, 4)]),
    7: ("s_c74f6e65", [("s_17aa7854", VENT, 10), ("s_1a05844b", 0, 9)]),
    8: ("s_fc578c95", []),
    9: ("s_aad4d52", []),
    10: ("s_fe84832a", []),
    11: ("s_1fb416ce", []),
    12: ("s_cba682eb", []),
    13: ("s_bd52a08a", [("s_7d875e15", NEW_DROID, 15), ("s_3bc0260c", 0, 9)]),
    14: ("s_32b29b58", []),
    15: ("s_9a8c12bc", []),
    16: ("s_3cab69e3", [("s_373533eb", VENT, 15), ("s_1a05844b", 0, 9)]),
    17: ("s_33381eda", []),
})

# He knows what the armor is made of.
SCIENTIST = (F + "scientist", {
    1: ("s_66da3f03", [("s_5c9a6921", 0, 2), ("s_499c388b", 0, 3)]),
    2: ("s_6a31dcdf", [("s_504b2f50", 0, 4), ("s_e7b6a48e", 0, 5)]),
    3: ("s_aabf00d1", [("s_63e494d6", 0, 5)]),
    4: ("s_8ea92d7b", [("s_2313ac9e", 0, 6), ("s_e7b6a48e", 0, 5)]),
    5: ("s_ac332e1a", [("s_6462ee3d", 0, 7)]),
    6: ("s_e45dce3", [("s_e7b6a48e", 0, 5), ("s_6462ee3d", 0, 7)]),
    7: ("s_8a0630b2", [("s_be3bfbe9", 0, 10), ("s_378814dd", 0, 20), ("s_1a745122", 0, 30)]),
    10: ("s_e32f0a5b", [("s_6789e90e", 0, 11)]),
    11: ("s_c8dd74ed", [("s_58a0e26", 0, 12)]),
    12: ("s_a7d1b9b8", [("s_e11df8ba", 0, 13)]),
    13: ("s_76196af", [("s_8d3d9470", 0, 14)]),
    14: ("s_2f08b49c", []),
    20: ("s_25d8aa7d", [("s_6789e90e", 0, 21)]),
    21: ("s_c8dd74ed", [("s_58a0e26", 0, 22)]),
    22: ("s_ef0cca06", [("s_e11df8ba", 0, 23)]),
    23: ("s_14718ef0", [("s_8d3d9470", 0, 14)]),
    30: ("s_59959987", [("s_6789e90e", 0, 31)]),
    31: ("s_c8dd74ed", [("s_58a0e26", 0, 32)]),
    32: ("s_4b6c9d58", [("s_e11df8ba", 0, 13)]),
})

# Commander D'krn in Bestine.
IMPERIAL_HERALD = (F + "imperial_herald", {
    1: ("s_527f9e64", [("s_6decea2a", TAKE, 2), ("s_ecc5dd3c", 0, 3), ("s_43908466", 0, 4), ("s_8107be6d", 0, 5)]),
    2: ("s_126d6e08", [("s_e62fc90c", 0, 7)]),
    3: ("s_1b104a9f", [("s_210b4c5b", TAKE, 8), ("s_6405e2a0", 0, 5)]),
    4: ("s_622c3f31", [("s_210b4c5b", TAKE, 8), ("s_f61ed984", 0, 6)]),
    5: ("s_71f459c7", []),
    6: ("s_2979d13", []),
    7: ("s_732f795f", []),
    8: ("s_e478107c", [("s_b6b25f13", 0, 9)]),
    9: ("s_406804c7", []),
    10: ("s_1a897bb0", [("s_4f1e472e", DELIVER, 11), ("s_dc839e59", 0, 12), ("s_5bc39fc9", 0, 13), ("s_55aa1278", 0, 14), ("s_f70821a3", QUIT, 15)]),
    11: ("s_2c258e47", []),
    12: ("s_382404f", []),
    13: ("s_16f71658", [("s_aaed8520", 0, 9)]),
    14: ("s_4e028860", []),
    15: ("s_79b531ae", []),
    20: ("s_b2cb2cbf", []),
    30: ("s_d441c51a", []),
})

REBEL_HERALD = (F + "rebel_herald", {
    1: ("s_940cb841", [("s_62104343", 0, 2), ("s_a0822589", 0, 2), ("s_938e28a4", 0, 5)]),
    2: ("s_aa852a2c", [("s_823eed0c", TAKE, 3), ("s_6f2c6f44", 0, 4), ("s_4f240e90", 0, 5)]),
    3: ("s_f4474b2c", []),
    4: ("s_7089401b", [("s_5c3cdba4", TAKE, 3), ("s_4f240e90", 0, 5)]),
    5: ("s_afdd35a1", []),
    10: ("s_8361bfd1", [("s_9b06da0", DELIVER, 11), ("s_dc839e59", 0, 12), ("s_28f5f7c5", 0, 13), ("s_8d495981", 0, 14), ("s_f70821a3", QUIT, 15)]),
    11: ("s_37b46abd", []),
    12: ("s_e99ef1de", []),
    13: ("s_2d06d9f7", [("s_c1c188ab", 0, 16)]),
    14: ("s_37890704", [("s_c1c188ab", 0, 16)]),
    15: ("s_88a6fa7d", []),
    16: ("s_2d4bb338", []),
    20: ("s_f0d30da9", []),
    30: ("s_95369855", []),
})

# Whom the Rebels want back.
PRISONER = (F + "rescue_scientist", {
    1: ("s_d3b5ac87", []),
    2: ("s_b4b8c363", []),
    3: ("s_bbc873d5", []),
})

# In Jabba's throne room.
BOBA_FETT = ("conversation/boba_fett", {
    1: ("s_8e66f1ea", [("s_ab11aabd", 0, 5), ("s_515da73f", 0, 2), ("s_783590a2", 0, 3)]),
    2: ("s_6ad7d226", [("s_ab11aabd", 0, 5), ("s_783590a2", 0, 3)]),
    3: ("s_76956672", [("s_ab11aabd", 0, 5)]),
    4: ("s_262c1b3f", []),
    5: ("s_d586da5f", [("s_f215b084", 0, 4), ("s_4c801419", 0, 6)]),
    6: ("s_58de331a", []),
    20: ("s_3c8497c", [("s_1122d80a", 0, 21)]),
    21: ("s_8e66f1ea", [("s_ab11aabd", 0, 5)]),
    30: ("s_4386e081", []),
})

TALKS = {"FOREMAN": FOREMAN, "HALDO": HALDO, "MEDICAL_DROID": MEDICAL_DROID, "TREADWELL": TREADWELL, "TECHNICIAN": TECHNICIAN, "SCIENTIST": SCIENTIST, "IMPERIAL_HERALD": IMPERIAL_HERALD,
         "REBEL_HERALD": REBEL_HERALD, "PRISONER": PRISONER, "BOBA_FETT": BOBA_FETT}
