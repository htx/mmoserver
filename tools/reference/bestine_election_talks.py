"""What people say about the election of Bestine: pages of the client's own conversation files (string/en/conversation), for bestine_election_sql.py.

The form is that of village_talks.py: page: (text, [(answer, event, page)]). The events are data/script/quests/bestine's, class Ask.
The files have no order of their own: which answer leads where follows from what they say. People of a kind (the two candidates, the witnesses) have their
pages under the same numbers, so that one class does for all of them.
"""

JOINS, SEEKS, SHOWS, GIVES, PAYS, VOTES, CONFIRMS, WINNER, WHEN, REWARD, IN_OFFICE = range(1, 12)
# what there is to do for the one in office: the hunt for Visalis, the wreck for Trenwell, and who else has to do with it
ASKS_WORK, HUNTS, HUNTING, KILLED, QUITS, STONES, PLANS, DIGS, SEARCHES, FOUND, HANDS, DISPOSES, DESTROYED, PAID, RETURNS, HANDS_OVER, SELLS, ANY_STONE, SMOOTH = range(12, 31)
CURATOR_ASKED, CURATOR_GIVES, CURATOR_RETURNS = range(31, 34)                # beside those of bestine_talks.py
CARVED, GIVES_SMOOTH, GIVES_CARVED = range(34, 37)

# =========================
# the candidates
# =========================
# 1 he isn't in office and there is no election, 2 he is; while there is one: 3 to somebody new, 4 he belongs to the other one, 5 he has been sent for something against the
# other one, 6 one of his own, 7 who has voted for him, 8 for the other one, 9 whom he owes the disk. 20 the disk, 21 no room for it. 30 something against the other one: there it is,
# 31 no such thing. 40 a reward, 41 there has been one, 42 no room. From 60 on what there is to do for him while he is in office; on all of 2 to 8 one can speak of it.

REWARDS = [("s_82af0027", REWARD, 40)]
VISALIS_WORK = [("s_edafb11b", ASKS_WORK, 60), ("s_cbb4f307", HUNTING, 72), ("s_42c394e0", HUNTING, 64), ("s_6641e79e", KILLED, 65), ("s_f70821a3", QUITS, 66), ("s_380817dd", STONES, 70)]
VISALIS = ("conversation/victor_visalis", {
    1: ("s_57218e96", []),
    2: ("s_a19e3981", VISALIS_WORK + REWARDS + [("s_30e8118", 0, 51)]),
    3: ("s_aa1a9de6", VISALIS_WORK + [("s_b826b85a", 0, 10), ("s_bae6b22d", 0, 13), ("s_1a50f0d3", 0, 14), ("s_de1eacb3", IN_OFFICE, 15), ("s_435f07d4", REWARD, 40), ("s_dea56128", 0, 50)]),
    4: ("s_26e91e91", VISALIS_WORK + [("s_5492e753", SEEKS, 16), ("s_67dbab18", 0, 52)]),
    5: ("s_4e29a0ab", VISALIS_WORK + [("s_6ac98e49", SHOWS, 30), ("s_700330a5", 0, 53), ("s_9201d81b", 0, 52)]),
    6: ("s_c2b746c2", VISALIS_WORK + [("s_a76ad142", 0, 17), ("s_da9a29e9", 0, 53), ("s_435f07d4", REWARD, 40), ("s_87b97dc", 0, 54)]),
    7: ("s_82dcbdca", VISALIS_WORK),
    8: ("s_66e44ee", VISALIS_WORK),
    9: ("s_ca4e3819", [("s_c82e9a2f", JOINS, 22), ("s_ee26e33e", 0, 54)]),
    10: ("s_c34a7f30", [("s_540ac7e9", 0, 11)]),
    11: ("s_6c1a2811", [("s_9e0196ed", JOINS, 20), ("s_5c46daeb", 0, 55)]),
    13: ("s_486664dd", [("s_b826b85a", 0, 10), ("s_390b2857", 0, 10), ("s_dea56128", 0, 50)]),
    14: ("s_dcd4d8d5", [("s_540ac7e9", 0, 18)]),
    15: ("s_e8aff3cd", [("s_b826b85a", 0, 10), ("s_9201d81b", 0, 50)]),
    16: ("s_e6a20ca5", []),
    17: ("s_73f65b89", []),
    18: ("s_70973a58", [("s_bae6b22d", 0, 13), ("s_6cf7afee", 0, 50)]),
    20: ("s_572eae57", []),
    21: ("s_eafac099", []),
    22: ("s_1b6edbfe", []),
    23: ("s_a58217e0", []),
    30: ("s_7c4e7b68", [("s_9e0196ed", JOINS, 24), ("s_23e4ded2", 0, 55)]),
    31: ("s_52a836a3", []),
    24: ("s_b0c249bb", []),
    25: ("s_eafac099", []),
    40: ("s_cc9cab18", []),
    41: ("s_24f8534b", []),
    42: ("s_adc1f0dc", []),
    50: ("s_26684a50", []),
    51: ("s_e52ed44", []),
    52: ("s_d987b9fe", []),
    53: ("s_41012fd2", []),
    54: ("s_28586fd5", []),
    55: ("s_cf6147b3", []),
    # his soldiers haven't come back from Fort Tusken: 62 the hunt is on, 65 it is done, 67 no room, 68 he waits, 69 once only, 74 when it is over. 70, 71 the stones
    60: ("s_6775ddea", [("s_390b2857", 0, 61), ("s_e9a49e3", 0, 73)]),
    61: ("s_113169f8", [("s_177e9cb7", HUNTS, 62), ("s_23e4ded2", 0, 63)]),
    62: ("s_72a766a9", []),
    63: ("s_3516c87", []),
    64: ("s_e955e18", []),
    65: ("s_df711673", []),
    66: ("s_7ce36b97", []),
    67: ("s_a58217e0", []),
    68: ("s_f594d753", []),
    69: ("s_81eb46c0", []),
    70: ("s_8d1a9cd2", []),
    71: ("s_1c1db559", []),
    72: ("s_269510f1", []),
    73: ("s_c135d871", []),
    74: ("s_ce06af62", []),
})

TRENWELL_WORK = [("s_6a0bba8c", PLANS, 60), ("s_35bc21ba", SEARCHES, 71), ("s_a068d8f2", SEARCHES, 69), ("s_238ef4f6", SEARCHES, 65), ("s_49368633", DISPOSES, 72), ("s_a3734170", DESTROYED, 73),
                 ("s_9fa98668", RETURNS, 78)]
TRENWELL = ("conversation/sean_trenwell", {
    1: ("s_6718926b", []),
    2: ("s_52a14d49", TRENWELL_WORK + [("s_7eabd120", REWARD, 40), ("s_f2b0fbc2", 0, 14), ("s_81f9db80", 0, 51)]),
    3: ("s_52a14d49", TRENWELL_WORK + [("s_b826b85a", 0, 10), ("s_6ba0df1d", 0, 13), ("s_f2b0fbc2", 0, 14), ("s_3ab76f84", IN_OFFICE, 15), ("s_7eabd120", REWARD, 40), ("s_82e87c1c", 0, 50)]),
    4: ("s_68788cf5", TRENWELL_WORK + [("s_ef067f71", 0, 19), ("s_bab1f93a", 0, 52)]),
    5: ("s_181e49f6", TRENWELL_WORK + [("s_338ea1e3", SHOWS, 30), ("s_8b63bfe1", 0, 53), ("s_e7ffff2", 0, 54)]),
    6: ("s_47a2ec4d", TRENWELL_WORK + [("s_d6a9a15d", 0, 17), ("s_8b63bfe1", 0, 53), ("s_7eabd120", REWARD, 40), ("s_e7ffff2", 0, 54)]),
    7: ("s_64c62370", TRENWELL_WORK),
    8: ("s_4c2afce6", TRENWELL_WORK),
    9: ("s_17a8ddce", [("s_ff7aeed7", JOINS, 22), ("s_9a679e7f", 0, 55)]),
    10: ("s_d15b93e5", [("s_540ac7e9", 0, 11)]),
    11: ("s_30eb7833", [("s_1059c36e", JOINS, 20), ("s_fe8dd35a", 0, 55)]),
    12: ("s_7f70fe38", []),
    13: ("s_928992d9", [("s_540ac7e9", 0, 18)]),
    14: ("s_df1ac18d", []),
    15: ("s_c6d1b21", [("s_ef067f71", 0, 10), ("s_82e87c1c", 0, 50)]),
    16: ("s_2bc6a2f8", []),
    17: ("s_7fa991c4", []),
    18: ("s_91135631", [("s_ef067f71", 0, 10), ("s_82e87c1c", 0, 50)]),
    19: ("s_67295aa1", [("s_1059c36e", SEEKS, 16), ("s_3ba540c", 0, 55)]),
    20: ("s_51c418fd", []),
    21: ("s_9adf6cf2", []),
    22: ("s_51c418fd", []),
    23: ("s_8784f1db", []),
    30: ("s_a0d033e3", [("s_641d98d5", JOINS, 24), ("s_1e5ba263", 0, 55)]),
    31: ("s_aa0406b", []),
    24: ("s_51c418fd", []),
    25: ("s_9adf6cf2", []),
    40: ("s_f81b7edd", []),
    41: ("s_c27445f0", []),
    42: ("s_88b2f5bd", []),
    50: ("s_bad1d1bb", []),
    51: ("s_c1c018c3", []),
    52: ("s_91cc7d0", []),
    53: ("s_bb6b1f4b", []),
    54: ("s_a17fdb9a", []),
    55: ("s_a4a25b0f", []),
    # the wreck of the Red-Sin Valon: 63 go there, 65 what was there, 66 he wants to see it, 67 it speaks of his ancestor, 68 who can destroy it, 73 is it done, 74 his thanks, 75 no room
    # for them, 78 and 79 the same for whoever comes back, 80 to whoever has sold it to the Hutts
    60: ("s_dab387e8", [("s_540ac7e9", 0, 61)]),
    61: ("s_d485fca4", [("s_1e35bbba", 0, 62), ("s_2ac8d04c", 0, 64)]),
    62: ("s_a5cd533e", [("s_b45b3794", DIGS, 63), ("s_fe8dd35a", 0, 77)]),
    63: ("s_78b31931", []),
    64: ("s_61503fc8", []),
    65: ("s_2e38174d", [("s_b30bd73c", FOUND, 66), ("s_c8a36ac7", 0, 70)]),
    66: ("s_9d0c2f9e", [("s_81a382e3", HANDS, 67), ("s_fe8dd35a", 0, 76)]),
    67: ("s_8dc34668", [("s_fcf4d778", 0, 68)]),
    68: ("s_5caf6cfd", []),
    69: ("s_ca646df4", []),
    70: ("s_2d1057e6", []),
    71: ("s_d349c913", []),
    72: ("s_5ae436c2", []),
    73: ("s_7fc36aab", [("s_a907268e", PAID, 74)]),
    74: ("s_bc42a527", []),
    75: ("s_2e05a27f", []),
    76: ("s_82b273a8", []),
    77: ("s_dc13d9c7", []),
    78: ("s_b893398e", []),
    79: ("s_64f4dd40", []),
    80: ("s_2810bcdc", []),
})

# 1 no election, 2 one that is new to him, 3 one of theirs, 5 one who looks for something against them
KEANNA = ("conversation/keanna_likyna", {
    1: ("s_36d62208", []),
    2: ("s_b1103974", []),
    3: ("s_398a575d", [("s_e547fd1e", 0, 4), ("s_be0e4a12", 0, 6)]),
    4: ("s_c14a1c83", [("s_d0cb487a", 0, 6)]),
    5: ("s_8080f094", [("s_d6ecfaf4", 0, 7)]),
    6: ("s_a80d9308", []),
    7: ("s_b4ecef81", []),
})
INDIGO = ("conversation/indigo_siyan", {
    1: ("s_88b121e8", []),
    2: ("s_f10cc45e", []),
    3: ("s_bdba42ab", [("s_540ac7e9", 0, 4)]),
    4: ("s_7fe92f9e", [("s_81fdc59e", 0, 6)]),
    5: ("s_e095f053", [("s_b9b27823", 0, 7)]),
    6: ("s_abf4a6a9", []),
    7: ("s_83beea8a", []),
})

# =========================
# the governor
# =========================
# 1 she takes votes, 2 he has voted, 3 no election, 4 no election and he has voted in the last one. 10 what she wants, 20 and 21 evidence for Visalis and for Trenwell, 22 none, 23 done
ARYON = ("conversation/tour_aryon", {
    1: ("s_b1c70765", [("s_65a4282", VOTES, 20), ("s_23b3506c", 0, 10), ("s_3001dad0", 0, 30)]),
    2: ("s_2230b5b1", []),
    3: ("s_3b657772", [("s_5d2e1112", WINNER, 40), ("s_68d96c4a", WHEN, 50), ("s_3829680a", 0, 30)]),
    4: ("s_57d5a9c4", [("s_5d2e1112", WINNER, 40), ("s_68d96c4a", WHEN, 50), ("s_3829680a", 0, 30)]),
    10: ("s_16d541d2", [("s_540ac7e9", 0, 11), ("s_fb124268", 0, 31)]),
    11: ("s_3c509be9", [("s_a44272b4", 0, 12), ("s_47117f94", VOTES, 20), ("s_eea34749", 0, 32)]),
    12: ("s_6ff89ddc", [("s_47117f94", VOTES, 20), ("s_eea34749", 0, 32)]),
    20: ("s_bf3641cd", [("s_b51737ff", CONFIRMS, 23), ("s_91852029", 0, 33)]),
    21: ("s_f3d3efe5", [("s_b51737ff", CONFIRMS, 23), ("s_91852029", 0, 33)]),
    22: ("s_7603d7cd", []),
    23: ("s_b1e3db3e", []),
    30: ("s_6beb48d3", []),
    31: ("s_dfebee34", []),
    32: ("s_ab50056b", []),
    33: ("s_de483def", []),
    40: ("s_7420991b", []),
    41: ("s_1797f2fb", []),
    42: ("s_f9c0d87f", []),
    # more than two weeks, more than a week, less than one, a few days, more than a day, less than a day, a few hours, within the hour
    50: ("s_45511d66", []),
    51: ("s_3dcd5980", []),
    52: ("s_9b704e1e", []),
    53: ("s_9e562b00", []),
    54: ("s_9fadb4cd", []),
    55: ("s_bc2f5e3d", []),
    56: ("s_ae946995", []),
    57: ("s_a87968a2", []),
})


# =========================
# the witnesses
# =========================

def witness(file, idle, other, tells, more, gives, full, back, room, gives_then, still_full, later, done):
    """1 no election, 2 to somebody who wants nothing of him, 3 to whom he can help: his story, 10 the thing, 11 no room for it, 12 whoever comes back for it: 13, 14 the same, 15 he
    hasn't got room yet; 16 he has it already."""
    return ("conversation/" + file, {1: (idle, []), 2: (other, []), 3: tells, **more, 10: gives if isinstance(gives, tuple) else (gives, []), 11: (full, []),
                                     12: (back, [(room[0], GIVES, 13), (room[1], 0, 15)]), 13: (gives_then, []), 14: (still_full, []), 15: (later, []), 16: (done, [])})


SLUMS = witness("victor_questp_slums", "s_f8cdce4", "s_dcb207ac", ("s_f25283c7", [("s_8611417a", 0, 4), ("s_aa91e763", 0, 8)]), {
    4: ("s_222d159b", [("s_540ac7e9", 0, 5)]),
    5: ("s_41e66644", [("s_d5f19466", 0, 6), ("s_a9ac4d51", 0, 7)]),
    6: ("s_41330c9c", [("s_67e6df55", GIVES, 10)]),
    7: ("s_76f08368", []),
    8: ("s_5a5e0913", []),
}, "s_22977a6d", "s_4f9d0087", "s_b6d2944c", ("s_ee6997ba", "s_76cc19da"), "s_b8dac377", "s_585b9214", "s_6ec1e03e", "s_4117e563")

HOSPITAL = witness("victor_questp_hospital", "s_23306eeb", "s_4c7aa64d", ("s_f2a042d2", [("s_67a10ef6", 0, 4), ("s_58411386", 0, 8)]), {
    4: ("s_23ac5f59", [("s_ad2e138", 0, 5), ("s_dafadce6", 0, 7)]),
    5: ("s_e0a4222c", [("s_67e6df55", GIVES, 10)]),
    7: ("s_705d8e7c", []),
    8: ("s_2dc62c40", []),
}, "s_34c66631", "s_b06dcd05", "s_e4d6a9f4", ("s_90ec63e0", "s_da9a29e9"), "s_90c73952", "s_46462c3d", "s_abdf450b", "s_7651d151")

CANTINA = witness("victor_questn_cantina", "s_6307f85c", "s_3665cc86", ("s_dcb68f7c", [("s_51ac4991", PAYS, 10), ("s_19d90991", 0, 8)]), {
    8: ("s_ff29a83c", []),
}, "s_ac84b134", "s_8a0cf969", "s_89278f85", ("s_90ec63e0", "s_62bf3631"), "s_ac84b134", "s_f7347f40", "s_36fef8c1", "s_c70282a3")

SOLDIER = witness("victor_questn_capitol", "s_c1bf1629", "s_7dcdb445", ("s_4d313a", [("s_496168b6", GIVES, 10), ("s_e50dbfc0", 0, 8)]), {
    7: ("s_11cdd7b1", []),
    8: ("s_d638d2ec", []),
}, ("s_ce8d51fb", [("s_b9b27823", 0, 7)]), "s_d2df4599", "s_f62e5a7d", ("s_90ec63e0", "s_da9a29e9"), "s_6ddb06b2", "s_99ef56dc", "s_42deb08e", "s_f688af52")

HOUSEMAID = witness("sean_questp_house", "s_2267c63c", "s_d066eb10", ("s_f6effab8", [("s_34f710c5", 0, 4), ("s_51c40792", 0, 8)]), {
    4: ("s_8a9c6889", [("s_ab4c4ff8", 0, 5)]),
    5: ("s_43e36f6f", [("s_67e6df55", GIVES, 10)]),
    8: ("s_d5702a3b", []),
}, "s_47e61b76", "s_198905a5", "s_20b8d563", ("s_e69937da", "s_48b343d3"), "s_9e4a0794", "s_bd542a54", "s_d6d23166", "s_41f6594d")

MARKET = witness("sean_questp_market", "s_f319b246", "s_7ffa475", ("s_faf0f6d6", [("s_cb056ffb", 0, 4), ("s_de2e386f", 0, 8)]), {
    4: ("s_e61c91fe", [("s_67e6df55", 0, 5)]),
    5: ("s_9e71b2ab", [("s_a4149441", GIVES, 10)]),
    7: ("s_60613aaf", []),
    8: ("s_ce0e0612", []),
}, ("s_b4164d7b", [("s_fc27931b", 0, 7)]), "s_a1a4c8c9", "s_40977666", ("s_c82e9a2f", "s_6cd9792d"), "s_14d1042b", "s_1b885620", "s_c1035c83", "s_c8e9e99a")

TEACHER = witness("sean_questn_university", "s_9c880546", "s_3c4a2f4", ("s_5788afea", [("s_36904010", 0, 4)]), {
    4: ("s_7c259594", [("s_5ec23736", GIVES, 10)]),
    7: ("s_e656ba0c", []),
}, ("s_799ad811", [("s_b9b27823", 0, 7)]), "s_dac635d2", "s_656e8f97", ("s_7e78bf8f", "s_7291fe2e"), "s_dcf7aa7a", "s_99711fbf", "s_b8a92f09", "s_70145cf1")


# =========================
# talk of the town
# =========================

def gossip(number, election, otherwise, kind="rumor"):
    """1 while there is an election, 2 when there is none."""
    return (f"conversation/bestine_{kind}{number:02}", {1: (election, []), 2: (otherwise, [])})


GOSSIP = {
    "RUMOR02": gossip(2, "s_f9db7bbe", "s_f74566b1"),                        # the second only with Trenwell in office
    "RUMOR03": gossip(3, "s_cd086fbf", "s_848f500b"),                        # with Visalis
    "RUMOR04": gossip(4, "s_e4577019", "s_156c9c13"),
    "RUMOR05": gossip(5, "s_a65f8ef3", "s_a3f92c54"),
    "RUMOR06": gossip(6, "s_c3f5586a", "s_e63228d2"),
    "RUMOR07": gossip(7, "s_3626560c", "s_49709fbf"),
    "RUMOR08": gossip(8, "s_71b4d773", "s_ba912d0c"),
    "RUMOR09": gossip(9, "s_44776715", "s_3415564"),
    "RUMOR10": gossip(10, "s_9a864cde", "s_3fb4ad13"),
    "RUMOR11": gossip(11, "s_7f471bf9", "s_e2e56485"),
    "RUMOR12": gossip(12, "s_9a4ad400", "s_5028a3e0"),
    "CAPITOL01": ("conversation/bestine_capitol01", {
        1: ("s_f9dda042", [("s_c82e9a2f", 0, 3), ("s_90ce1297", 0, 4)]),
        2: ("s_da5842cb", []),
        3: ("s_8819f19f", []),
        4: ("s_edaf838a", []),
    }),
    "CAPITOL02": gossip(2, "s_bdbf995f", "s_d18211cb", "capitol"),
    "CAPITOL03": gossip(3, "s_a65103f5", "s_4fc77052", "capitol"),
    "CAPITOL04": gossip(4, "s_754d87ee", "s_2fcca84c", "capitol"),
}

# =========================
# the wreck, and the stones
# =========================
# 1 Trenwell isn't in office, 2 one who doesn't search for him, 3 one who does and is new to her, 8 the next time
HISTORIAN = ("conversation/seans_historian", {
    1: ("s_3d3d4bab", []),
    2: ("s_79636e28", []),
    3: ("s_65275fb4", [("s_647601e7", 0, 4), ("s_5ec0adb6", 0, 7)]),
    4: ("s_1f6355d4", [("s_e547fd1e", 0, 5)]),
    5: ("s_4d42d7da", [("s_67e6df55", 0, 6)]),
    6: ("s_2fceb7e3", []),
    7: ("s_fcdb7174", []),
    8: ("s_8d32acbf", [("s_b30bd73c", FOUND, 9), ("s_9c1a8dd7", 0, 10)]),
    9: ("s_27540308", []),
    10: ("s_ed53cd9c", []),
})
# 1 Trenwell isn't in office, 2 he is, 3 one who brings the disk
CONTACT = ("conversation/sean_contact", {
    1: ("s_f1baf7f", []),
    2: ("s_c17cd032", []),
    3: ("s_1e325cde", [("s_829888a9", HANDS_OVER, 4)]),
    4: ("s_3e134731", []),
})
# 1 to everybody, 2 to one who carries the disk
INFORMANT = ("conversation/hutt_informant", {
    1: ("s_7b45b993", []),
    2: ("s_fb7697b2", [("s_f660c800", 0, 3)]),
    3: ("s_dfffcfb", [("s_139f41b9", 0, 4), ("s_54b54bd0", SELLS, 5), ("s_4ddc07ed", 0, 6)]),
    4: ("s_70142360", [("s_54b54bd0", SELLS, 5), ("s_4ddc07ed", 0, 6)]),
    5: ("s_53f349b7", []),
    6: ("s_eed9dce1", []),
})
# 1 to everybody, 7 to one who has given him a stone already
MERCHANT = ("conversation/bestine_stone_merchant", {
    1: ("s_8762f9f", [("s_98e55c89", ANY_STONE, 2), ("s_2b5e768f", 0, 4), ("s_eaee4954", 0, 8)]),
    2: ("s_e21cea57", [("s_af35650e", SMOOTH, 3), ("s_b6f71f8a", CARVED, 3)]),
    3: ("s_cc49587f", [("s_38d8cf30", GIVES_SMOOTH, 5), ("s_211ab5b4", GIVES_CARVED, 5), ("s_8c741032", 0, 6)]),
    4: ("s_9e6e06eb", [("s_4242e25b", 0, 8)]),
    5: ("s_bb2c2468", []),
    6: ("s_d7a9bace", []),
    7: ("s_f56c7c9f", [("s_af25c425", SMOOTH, 3), ("s_b6e7bea1", CARVED, 3), ("s_1cb401b5", 0, 8)]),
    8: ("s_b04b4ef5", []),
})

TALKS = {"VISALIS": VISALIS, "TRENWELL": TRENWELL, "KEANNA": KEANNA, "INDIGO": INDIGO, "ARYON": ARYON, "SLUMS": SLUMS, "HOSPITAL": HOSPITAL, "CANTINA": CANTINA, "SOLDIER": SOLDIER,
         "HOUSEMAID": HOUSEMAID, "MARKET": MARKET, "TEACHER": TEACHER, **GOSSIP,
         "HISTORIAN": HISTORIAN, "CONTACT": CONTACT, "INFORMANT": INFORMANT, "MERCHANT": MERCHANT}

# What the museum's curator has to say for Trenwell, besides bestine_talks.py: pages, and answers on his first two.
CURATOR_FILE = "conversation/lilas_dinhint"
CURATOR_PAGES = {
    70: ("s_7c297430", [("s_6d1148d8", CURATOR_GIVES, 71)]),
    71: ("s_7b488371", [("s_b9b27823", 0, 40)]),
    72: ("s_4f010def", []),
    73: ("s_71561c79", [("s_b67247f1", 0, 40)]),
    74: ("s_4f010def", []),
}
CURATOR_ANSWERS = [("s_8b3d6e46", CURATOR_ASKED, 70), ("s_26c02ad3", CURATOR_RETURNS, 73)]
