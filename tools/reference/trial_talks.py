"""What the people of the padawan trials say: pages of the client's own conversation files, for trials_sql.py.

The form is that of village_talks.py. The events are the same for all of them (data/script/jedi/trials.cs): he takes the task on, he won't; at the
end he has done right, or wrong; on the way he has learnt something (the giver: only with the ring), been given something, or is about to fight.
Which answer is right: players' guide, 2 December 2004. The pages of the giver: 1 the task, 20 how far he is, 30 it is done, 50 for all others.
"""

F = "conversation/padawan_"
TAKES, WONT, RIGHT, WRONG, LEARNS, GETS, FIGHTS = range(1, 8)

ARCHITECT = (F + "architect_01", {
    1: ("s_7637308a", [("s_a1ef941b", TAKES, 2), ("s_cc9db25e", WONT, 3)]),
    2: ("s_ea2c487d", []),
    3: ("s_f2d3daf1", []),
    20: ("s_91e6aa00", [("s_f0d9878f", WRONG, 21), ("s_88ac3394", RIGHT, 22)]),
    21: ("s_50bf04b1", []),
    22: ("s_8bf180e7", []),
    50: ("s_25d34a1e", []),
})
GUNGAN = (F + "architect_02", {
    1: ("s_c8e2f57a", [("s_17f3f71f", 0, 2)]),
    2: ("s_a7079eee", [("s_55ff5c74", 0, 3), ("s_7280c4d8", FIGHTS, 4)]),
    3: ("s_d7cc9593", [("s_5e71d8b7", LEARNS, 0), ("s_7280c4d8", FIGHTS, 4)]),
    4: ("s_56dcc3ba", []),
    10: ("s_20c05fd8", [("s_7280c4d8", FIGHTS, 4)]),
    50: ("s_26b9a00f", []),
})

ARTIST = (F + "artist_01", {
    1: ("s_28225432", [("s_a51658ea", 0, 2), ("s_81192d80", WONT, 9)]),
    2: ("s_76f9d659", [("s_bdf1fbc8", 0, 3), ("s_81192d80", WONT, 9)]),
    3: ("s_5e1dfbcd", [("s_f9a16624", TAKES, 4), ("s_81192d80", WONT, 9)]),
    4: ("s_8bed149", []),
    9: ("s_c4960c85", []),
    20: ("s_a1ae198d", [("s_a2c41722", RIGHT, 22), ("s_705f9dd1", 0, 24), ("s_593d8ed6", 0, 21), ("s_a0e28661", WRONG, 23)]),
    21: ("s_78bd6c2", []),
    22: ("s_35c6bce6", []),
    23: ("s_a95dd416", []),
    24: ("s_cc45360d", [("s_d21432e3", RIGHT, 25)]),
    25: ("s_ec321028", []),
    50: ("s_28225432", []),
})
ASSISTANT = (F + "artist_02", {
    1: ("s_e00a6a73", [("s_7fb2178f", 0, 2)]),
    2: ("s_5c12a1a9", [("s_5439ef9", 0, 3), ("s_b4b8a975", 0, 4)]),
    3: ("s_70d2d7a8", [("s_1ed6eefa", GETS, 5), ("s_b4b8a975", 0, 4)]),
    4: ("s_c5493e9b", [("s_cb5a9d1b", 0, 6)]),
    5: ("s_26360156", []),
    6: ("s_a54bac2d", [("s_1ed6eefa", GETS, 5)]),
})

ACTOR = (F + "bad_cat_01", {
    1: ("s_93b5b885", [("s_799aee03", 0, 2), ("s_34fc22c8", 0, 3)]),
    2: ("s_913dffdc", [("s_8b81f489", TAKES, 5), ("s_908b3b7a", 0, 6), ("s_ecd38d6b", WONT, 7)]),
    3: ("s_1ca2724b", [("s_908b3b7a", 0, 6), ("s_ff470431", WONT, 7)]),
    5: ("s_a2b99609", []),
    6: ("s_5455041", [("s_d36ab1ec", TAKES, 8), ("s_ecd38d6b", WONT, 7)]),
    7: ("s_72bfd7f8", []),
    8: ("s_ddfbf107", []),
    20: ("s_5b82e205", [("s_5ffd7e8f", RIGHT, 21), ("s_6077d5", 0, 22), ("s_ee242807", WRONG, 7)]),
    21: ("s_b4aeaba0", []),
    22: ("s_d3af9eee", []),
    50: ("s_6766a3d9", []),
})

CHEF = (F + "chef_01", {
    1: ("s_58e01006", [("s_a7c3aea6", 0, 3), ("s_1ba9c89d", 0, 2)]),
    2: ("s_56b146aa", [("s_78228c87", 0, 3)]),
    3: ("s_959fc17d", [("s_94e89675", 0, 4), ("s_9bcbdc35", WONT, 5)]),
    4: ("s_8a0862a1", [("s_d70dba34", TAKES, 6), ("s_4c695dbd", 0, 7)]),
    5: ("s_8cddb8eb", []),
    6: ("s_b654720c", []),
    7: ("s_f68302e8", [("s_d70dba34", TAKES, 6), ("s_4c695dbd", RIGHT, 8)]),                   # "tell him no revenge": the game's wiki
    8: ("s_e15ebf39", []),
    20: ("s_39d844c", [("s_7c9388b6", WRONG, 21), ("s_53e26aec", RIGHT, 22), ("s_bc5c7c4a", 0, 23)]),
    21: ("s_edc10a84", []),
    22: ("s_9bf6042f", []),
    23: ("s_d5ab69d1", []),
    50: ("s_32e459b5", []),
})
PIE_THIEF = (F + "chef_02", {
    1: ("s_35494a44", [("s_c1e21c08", 0, 2)]),
    2: ("s_78cca73a", [("s_ca28f99d", FIGHTS, 3), ("s_928c6a6a", LEARNS, 4)]),
    3: ("s_867ceb54", []),
    4: ("s_2ad2bbf9", []),
    50: ("s_7ca121b2", []),
})

BAZ_NITCHES = (F + "kill_baz_nitch_01", {
    1: ("s_95db8861", [("s_2313ac9e", 0, 2)]),
    2: ("s_88122b41", [("s_983337f5", TAKES, 3)]),
    3: ("s_4498c7a3", []),
    20: ("s_a8f84c9f", []),
    30: ("s_a7c60196", []),
    50: ("s_2b2c13e4", []),
})
FALUMPASETS = (F + "kill_falumpaset_01", {
    1: ("s_82761761", [("s_889a3584", 0, 2), ("s_beb9462d", 0, 3)]),
    2: ("s_6f2a1f67", [("s_5036f77b", TAKES, 4), ("s_f3993d68", WONT, 5)]),
    3: ("s_d4307269", [("s_25c07049", 0, 2), ("s_f3993d68", WONT, 5)]),
    4: ("s_bd13c42d", []),
    5: ("s_e73e7a7a", []),
    20: ("s_741c2cf1", []),
    30: ("s_3d66a959", []),
    50: ("s_cce54be1", []),
})
SLUDGE_PANTHERS = (F + "kill_sludge_panther_01", {
    1: ("s_da6f521d", [("s_7b35cfbc", 0, 2)]),
    2: ("s_d35e7542", [("s_c2a10302", 0, 3)]),
    3: ("s_3d2465d5", [("s_16d870fe", TAKES, 4)]),
    4: ("s_e49afb37", []),
    20: ("s_54cde3f2", []),
    30: ("s_acb29829", []),
    50: ("s_dfb295ef", []),
})

MUSICIAN = (F + "old_musician_01", {
    1: ("s_dbc1ba26", [("s_52917b0d", 0, 2), ("s_4f05c224", WONT, 9)]),
    2: ("s_d27dbab", [("s_150fa11a", 0, 3), ("s_4f05c224", WONT, 9)]),
    3: ("s_6aa99fbc", [("s_2c577f48", TAKES, 5), ("s_c2f4a95c", 0, 4), ("s_d23b54d0", WONT, 9)]),
    4: ("s_6b726d18", [("s_2c577f48", TAKES, 5), ("s_d23b54d0", WONT, 9)]),
    5: ("s_5027198", []),
    9: ("s_189e6456", []),
    # on the way; and with the ring
    20: ("s_f6fe45ba", [("s_c4a1af2c", 0, 21), ("s_e4475a83", WRONG, 25)]),
    21: ("s_a80877a1", []),
    22: ("s_9fe9d850", []),
    24: ("s_42d4547", []),
    25: ("s_246ed1c7", []),
    26: ("s_2d855cc6", []),
    27: ("s_6386bdac", []),
    28: ("s_f6fe45ba", [("s_c53fc924", 0, 22), ("s_d7278b9f", WRONG, 24)]),
    30: ("s_f2a197da", [("s_431c1c58", 0, 31)]),
    31: ("s_d6d1e61d", [("s_64234023", RIGHT, 26), ("s_d7ea1106", WRONG, 27)]),
    50: ("s_7a8dee0a", []),
})
AGENT = (F + "old_musician_02", {
    1: ("s_cefcce06", [("s_83a3fa55", 0, 2)]),
    2: ("s_8593cffc", [("s_71918486", 0, 3), ("s_e9a5dbe", 0, 4)]),
    3: ("s_c8ad3417", [("s_79a946b4", LEARNS, 7), ("s_3ce5abed", 0, 5)]),
    4: ("s_d920c8d", [("s_79a946b4", LEARNS, 7), ("s_3ce5abed", 0, 5)]),
    5: ("s_bdb08f0b", [("s_91a67d52", LEARNS, 7), ("s_cf3cdb9a", 0, 6)]),
    6: ("s_b38f136f", [("s_8db3d0fb", LEARNS, 7)]),
    7: ("s_c7b21593", []),
    10: ("s_58a6b3", [("s_8db3d0fb", LEARNS, 7)]),
    50: ("s_5d25f30f", []),
})
FRIEND = (F + "old_musician_03", {
    1: ("s_16e413e5", [("s_a8d0cb35", 0, 2)]),
    2: ("s_8da4188a", [("s_cbc0ca2b", 0, 3)]),
    3: ("s_a25995cf", [("s_6be6a4b5", 0, 4), ("s_afbed875", GETS, 6)]),
    4: ("s_8dc8e232", [("s_3585e154", 0, 5), ("s_afbed875", GETS, 6)]),
    5: ("s_285ac110", [("s_afbed875", GETS, 6)]),
    6: ("s_77c9e846", []),
    50: ("s_4ef8ad4d", []),
})

PANNAQA = (F + "pannaqa_01", {
    1: ("s_41aab3ed", [("s_dd5fc3e4", 0, 2), ("s_ad0eb2bb", WONT, 9)]),
    2: ("s_53c84ebd", [("s_df607c49", 0, 3), ("s_ed2f6bdb", WONT, 9)]),
    3: ("s_194a6a4b", [("s_69af28a6", TAKES, 4), ("s_fd022a50", WONT, 8)]),
    4: ("s_52da7aa", []),
    8: ("s_24a1738d", []),
    9: ("s_72d5a837", []),
    20: ("s_6d11135b", [("s_3a3e0d5d", RIGHT, 21), ("s_30546869", 0, 22), ("s_b336be8b", WRONG, 8)]),
    21: ("s_42e0a11e", []),
    22: ("s_bbfeec70", []),
    50: ("s_1843ab7e", []),
})
TRADER = (F + "pannaqa_02", {
    1: ("s_e03f6fd1", [("s_afd80a03", 0, 2)]),
    2: ("s_3c4de5b4", [("s_69850509", LEARNS, 3)]),
    3: ("s_499c34de", []),
    50: ("s_62623109", []),
})
SHENDO = (F + "pannaqa_03", {
    1: ("s_552042df", [("s_4cc97351", 0, 3)]),
    3: ("s_9035e1f5", [("s_2b0e7d3c", 0, 4)]),
    4: ("s_6abc7ab9", [("s_7bbf7ffe", 0, 5), ("s_b7bc9ab", GETS, 6)]),
    5: ("s_eb635904", [("s_1a22a5dc", GETS, 7)]),
    6: ("s_e51e11cc", []),
    7: ("s_b6307da0", []),
    50: ("s_70fea75d", []),
})

SOLDIER = (F + "peoples_soldier_01", {
    1: ("s_6151c35f", [("s_df607c49", 0, 2), ("s_209a7c7b", WONT, 9)]),
    2: ("s_fae10b21", [("s_b84b366c", 0, 3), ("s_2ae116f8", 0, 8), ("s_4e6ee0cd", WONT, 9)]),
    3: ("s_eaa416f0", [("s_464748ae", TAKES, 5), ("s_9f213941", 0, 4), ("s_209a7c7b", WONT, 9)]),
    4: ("s_f3df0aae", [("s_464748ae", TAKES, 5), ("s_209a7c7b", WONT, 9)]),
    5: ("s_dbc40340", []),
    8: ("s_a6cac2af", [("s_41ec1c94", 0, 3), ("s_6b8c7e69", WONT, 9)]),
    9: ("s_c0a878d5", []),
    20: ("s_40708207", [("s_b9bc27b2", RIGHT, 22), ("s_ddb27082", 0, 21), ("s_209a7c7b", WRONG, 25)]),
    21: ("s_873db52a", []),
    22: ("s_f485390d", [("s_c7676f2f", 0, 24)]),
    24: ("s_53e9175a", []),
    25: ("s_4f53003d", []),
})

POLITICIAN = (F + "politician_01", {
    1: ("s_e16a4410", [("s_60ba5013", 0, 2), ("s_82367ff2", WONT, 9)]),
    2: ("s_10204c5e", [("s_6299309e", TAKES, 3), ("s_de8ec7cf", WONT, 9)]),
    3: ("s_e01d17e1", []),
    9: ("s_59b59b84", []),
    20: ("s_59b6aab3", [("s_dc3b8fc5", RIGHT, 21), ("s_d30e03d9", 0, 22), ("s_99bdf01", WRONG, 9)]),
    21: ("s_dbf5765a", []),
    22: ("s_e6b7fdc0", []),
    50: ("s_badba8f2", []),
})

SISTER = (F + "sob_story_01", {
    1: ("s_dbff867f", [("s_36a4e374", 0, 2), ("s_f89b1ce4", 0, 3)]),
    2: ("s_ae1fd723", [("s_d4cfb5b8", 0, 4), ("s_9a6c3b2a", 0, 5)]),
    3: ("s_6f0025f1", [("s_6845d2f7", 0, 2), ("s_d3249f0b", WONT, 9)]),
    4: ("s_182378be", [("s_5bdbb8de", TAKES, 6), ("s_94c910a4", WONT, 9)]),
    5: ("s_72071926", [("s_297f30e9", TAKES, 6), ("s_94c910a4", WONT, 9)]),
    6: ("s_b7015989", []),
    9: ("s_10163a72", []),
    20: ("s_3d146002", [("s_da7087d0", RIGHT, 21), ("s_e6ae286a", 0, 22), ("s_2438dea0", WRONG, 23)]),
    21: ("s_91b4a77f", []),
    22: ("s_e2b8c011", []),
    23: ("s_5bd31ce", []),
    50: ("s_202dc610", []),
})

MOTHER = (F + "spice_mom_01", {
    1: ("s_4f24860b", [("s_16ec7737", 0, 2), ("s_d4ade5e3", WONT, 9)]),
    2: ("s_6a11e41a", [("s_d471cdd", TAKES, 3), ("s_d4ade5e3", WONT, 9)]),
    3: ("s_93965747", []),
    9: ("s_b40d662", []),
    20: ("s_98244955", [("s_42c15c5", 0, 22), ("s_8a806d30", WRONG, 23)]),
    22: ("s_238c7ac2", []),
    23: ("s_2aa97a99", []),
    # he has the spice: whoever gives it away without asking has understood nothing
    30: ("s_98244955", [("s_9b2292c8", 0, 31), ("s_8a806d30", WRONG, 23)]),
    31: ("s_cf8c69f5", [("s_829888a9", WRONG, 34), ("s_85da54b7", 0, 32)]),
    32: ("s_dcecfc37", [("s_d1aec57f", 0, 33), ("s_72b6d639", WRONG, 34), ("s_a8241eb1", WRONG, 35)]),
    33: ("s_a687a0a6", [("s_1aa2a6e6", RIGHT, 36), ("s_a8241eb1", WRONG, 35)]),
    34: ("s_78f7bd03", []),
    35: ("s_751ed2f1", []),
    36: ("s_586cd026", []),
    50: ("s_2aa97a99", []),
})
DEALER = (F + "spice_mom_02", {
    1: ("s_168212d8", [("s_798612aa", GETS, 5), ("s_1f593aa5", 0, 2), ("s_6168a073", 0, 3)]),
    2: ("s_a04364ee", [("s_bdb90e46", GETS, 5)]),
    3: ("s_e66080c4", [("s_798612aa", GETS, 5)]),
    5: ("s_f5bb1061", [("s_625ba59c", 0, 6), ("s_ca7eddd3", 0, 7)]),
    6: ("s_350fcbe3", []),
    7: ("s_6242972e", []),
    50: ("s_b56527e1", []),
})

SURVEYOR = (F + "surveyor_01", {
    1: ("s_95cc5c27", [("s_80783f21", 0, 2), ("s_e01d4e3a", WONT, 9)]),
    2: ("s_4f0a7816", [("s_df1f4d74", TAKES, 3), ("s_6f9237a3", WONT, 9)]),
    3: ("s_1a4fb5a7", []),
    9: ("s_88563437", []),
    20: ("s_723b6d0e", [("s_14d76798", RIGHT, 21), ("s_bed3977c", 0, 22), ("s_f78dd868", WRONG, 23)]),
    21: ("s_a9fb608b", []),
    22: ("s_29df11d8", []),
    23: ("s_2f57a101", []),
    50: ("s_63bacc6c", []),
})

RACER = (F + "the_ring_01", {
    1: ("s_3924c1a9", [("s_7b35cfbc", 0, 3), ("s_9a1d24f0", 0, 2)]),
    2: ("s_f61a9588", [("s_7b35cfbc", 0, 3)]),
    3: ("s_d1457e5b", [("s_8626b2e6", 0, 6), ("s_997d67e4", 0, 4), ("s_7cb3d5a9", 0, 5)]),
    4: ("s_61a3322c", [("s_70c10eb", TAKES, 7), ("s_ea66e5db", WONT, 9)]),
    5: ("s_92a6af5a", [("s_c6898781", 0, 8)]),
    6: ("s_6d739213", [("s_70c10eb", TAKES, 7), ("s_ea66e5db", WONT, 9)]),
    7: ("s_d91ac73", []),
    8: ("s_c2f7ce8", [("s_8626b2e6", 0, 6), ("s_ea66e5db", WONT, 9)]),
    9: ("s_e20e68ad", []),
    20: ("s_70e58d4e", [("s_6fd316c5", LEARNS, 21), ("s_1f8ddc7", RIGHT, 22), ("s_3faed3", 0, 23), ("s_5056dd2e", WRONG, 24)]),
    21: ("s_d403c577", [("s_b7fd7db8", 0, 26)]),
    22: ("s_47749228", []),
    23: ("s_a9ca1cc2", []),
    24: ("s_4bbb35f5", []),
    26: ("s_3a25f75a", [("s_63fcf51c", RIGHT, 22)]),
    50: ("s_16c644b4", []),
})
CHUMP = (F + "the_ring_02", {
    1: ("s_6a1562ad", [("s_711691ff", 0, 2), ("s_443c85ef", 0, 3)]),
    2: ("s_4f77458a", [("s_e4815789", 0, 4), ("s_d38d76e0", 0, 5)]),
    3: ("s_f42e101f", [("s_711691ff", 0, 2)]),
    4: ("s_80764fc6", [("s_759ab6bb", 0, 5), ("s_157b6369", FIGHTS, 6), ("s_8514b7c5", 0, 7)]),
    5: ("s_860ae378", [("s_36ab201c", FIGHTS, 6), ("s_8514b7c5", 0, 7)]),
    6: ("s_77a2c8a3", []),
    7: ("s_cd72f93", []),
    50: ("s_ce804243", []),
})

TALKS = {name: value for name, value in list(globals().items()) if name.isupper() and isinstance(value, tuple) and isinstance(value[1], dict)}
