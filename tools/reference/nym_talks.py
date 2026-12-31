"""What the people of Nym's theme park say: pages of the client's own conversation files (string/en/celebrity), for nym_sql.py.

The form is that of village_talks.py: page: (text, [(answer, event, page)]). The events are data/script/quests/nym/park.cs's, class Say.
The files have no order of their own: which answer leads where follows from what they say.
"""

TAKES, HIDEOUT, GIVES, ASKS, BRIBE_50, BRIBE_100, BRIBE_MORE, BET_5, BET_10, BET_50, DETONATOR, SARLACC, HUNTER, NETWORK, ACCESS, CHIP, RIGHT, WRONG, \
    OF_JINKINS, OF_KOLE, OF_CODE = range(1, 22)

JINKINS = ("celebrity/jinkins", {
    1: ("first_time_hello", [("who_are_you", 0, 2), ("tell_me_quest", ASKS, 3), ("who_is_nym", 0, 4), ("who_is_kole", 0, 5)]),
    2: ("i_am_jinkins", [("tell_me_quest", ASKS, 3), ("who_is_nym", 0, 4), ("who_is_kole", 0, 5)]),
    3: ("quest_info", [("distress_call", 0, 6)]),
    4: ("nym_is_boss", [("who_is_kole", 0, 5), ("tell_me_quest", ASKS, 3)]),
    5: ("kole_is_friend", [("who_is_nym", 0, 4), ("tell_me_quest", ASKS, 3)]),
    6: ("crashed_ship", [("droid_memory", 0, 7)]),
    7: ("imperial_info", [("ill_get_memory", TAKES, 8), ("sulfur_lake_pirates", 0, 9)]),
    8: ("heres_droid_memory", [("sulfur_lake_pirates", 0, 9), ("anything_else", 0, 12)]),
    9: ("pirate_info", [("whos_the_guy", 0, 10), ("ill_get_memory", TAKES, 8)]),
    10: ("deals_with_pirates", [("ill_see_the_guy", HIDEOUT, 11), ("ill_get_memory", TAKES, 8)]),
    11: ("heres_the_guy", [("ill_get_memory", TAKES, 8), ("anything_else", 0, 12)]),
    12: ("you_know_all", []),
    # he has been here before: with nobody else, with Kole, with Nym, with both
    13: ("hello_again", [("tell_me_quest", ASKS, 3), ("who_is_nym", 0, 4), ("who_is_kole", 0, 5)]),
    14: ("hello_kole", [("tell_me_quest", ASKS, 3), ("who_is_nym", 0, 4)]),
    15: ("hello_nym", [("tell_me_quest", ASKS, 3), ("who_is_kole", 0, 5)]),
    16: ("hello_all", [("tell_me_quest", ASKS, 3)]),
    # he is on the way for him
    20: ("you_got_memory", [("yes", GIVES, 21), ("no", 0, 23), ("tell_me_again", 0, 24)]),
    21: ("gave_brain", [("what_now", 0, 25), ("see_ya", 0, 26)]),
    22: ("whats_this", []),
    23: ("get_back_to_work", []),
    24: ("quest_info_again", [("sulfur_lake_pirates", 0, 9), ("anything_else", 0, 12)]),
    25: ("talk_to_kole", []),
    26: ("good_bye", []),
    # it is done
    30: ("good_work", [("what_now", 0, 25), ("see_ya", 0, 26)]),
    31: ("good_work", [("what_now", 0, 32), ("see_ya", 0, 26)]),
    32: ("talk_to_nym", []),
})

KOLE = ("celebrity/kole", {
    1: ("first_time_hello", [("who_are_you", 0, 2), ("tell_me_quest", ASKS, 3)]),
    2: ("im_kole", [("tell_me_quest", ASKS, 3), ("who_is_nym", 0, 4), ("who_is_jinkins", 0, 5)]),
    3: ("quest_info", [("dangerous_gas", 0, 6), ("probe_droid", 0, 8), ("ill_get_gas", TAKES, 13)]),
    4: ("nym_is_chief", [("who_is_jinkins", 0, 5), ("tell_me_quest", ASKS, 3)]),
    5: ("jinkins_is_friend", [("who_is_nym", 0, 4), ("tell_me_quest", ASKS, 3)]),
    6: ("miners", [("mining_facility", 0, 7), ("probe_droid", 0, 8), ("ill_get_gas", TAKES, 13)]),
    7: ("gas_info", [("probe_droid", 0, 8), ("ill_get_gas", TAKES, 13)]),
    8: ("droid_info", [("imperial_involvement", 0, 9), ("ill_get_gas", TAKES, 13)]),
    9: ("imperial_stuff", [("resigned_officer", 0, 10), ("ill_see_imperial", HIDEOUT, 11), ("ill_get_gas", TAKES, 13)]),
    10: ("officer_info", [("ill_see_imperial", HIDEOUT, 11), ("ill_get_gas", TAKES, 13)]),
    11: ("here_is_imperial", [("ill_get_gas", TAKES, 13), ("anything_else", 0, 12)]),
    12: ("not_really", []),
    13: ("here_is_gas", [("dangerous_gas", 0, 6), ("probe_droid", 0, 8), ("anything_else", 0, 12)]),
    14: ("quest_tease", [("who_is_jinkins", 0, 5), ("what_now", 0, 15)]),
    15: ("talk_to_jinkins", []),
    16: ("hello_again", [("tell_me_quest", ASKS, 3), ("who_is_nym", 0, 4), ("who_is_jinkins", 0, 5)]),
    20: ("bring_gas", [("yes", GIVES, 21), ("no", 0, 23), ("tell_me_again", 0, 24)]),
    21: ("gave_gas", [("what_now", 0, 25), ("see_ya", 0, 26)]),
    22: ("whats_this", []),
    23: ("get_back_to_work", []),
    24: ("quest_info_again", [("dangerous_gas", 0, 6), ("probe_droid", 0, 8), ("anything_else", 0, 12)]),
    25: ("talk_to_nym", []),
    26: ("good_bye", []),
    30: ("good_work", [("what_now", 0, 31), ("see_ya", 0, 26)]),
    31: ("youre_done", []),
})

NYM = ("celebrity/nym", {
    1: ("first_time_hello", [("quienne_esta", 0, 2), ("tell_me_quest", 0, 3)]),
    2: ("yo_es_nym", [("tell_me_quest", 0, 3), ("who_is_kole", 0, 4), ("who_is_jinkins", 0, 5)]),
    3: ("quest_info", [("jinkins_story", OF_JINKINS, 6), ("koles_story", OF_KOLE, 7), ("imggcu", ASKS, 10)]),
    4: ("kole_is", [("who_is_jinkins", 0, 5), ("tell_me_quest", 0, 3)]),
    5: ("jinkins_is", [("who_is_kole", 0, 4), ("tell_me_quest", 0, 3)]),
    6: ("jinkins_quest_info", [("ill_see_jinkins", 0, 8), ("koles_story", OF_KOLE, 7)]),
    7: ("kole_quest_info", [("ill_see_kole", 0, 9), ("jinkins_story", OF_JINKINS, 6)]),
    8: ("something_funny_jinkins", []),
    9: ("something_funny_kole", []),
    10: ("lab_info", [("ill_go_lab", TAKES, 13), ("imperial_bribe", 0, 11)]),
    11: ("retired_officer", [("ill_see_officer", HIDEOUT, 12), ("ill_go_lab", TAKES, 13)]),
    12: ("go_to_officer", [("ill_go_lab", TAKES, 13)]),
    13: ("go_lab", []),
    14: ("help_others", [("ill_see_jinkins", OF_JINKINS, 8), ("ill_see_kole", OF_KOLE, 9)]),
    15: ("hello_again", [("tell_me_quest", 0, 3), ("who_is_kole", 0, 4), ("who_is_jinkins", 0, 5)]),
    20: ("wheres_drive", [("working_on_it", 0, 22), ("tell_me_again", 0, 23)]),
    21: ("wheres_imggcu", [("working_on_it", 0, 22), ("tell_me_again", 0, 23)]),
    22: ("get_to_it_chief", []),
    23: ("quest_info_again", [("imggcu", 0, 24)]),
    24: ("lab_info", [("imperial_bribe", 0, 11), ("working_on_it", 0, 22)]),
    25: ("now_drive", []),
    26: ("now_imggcu", []),
    27: ("your_the_best", []),
    30: ("youre_done", [("who_is_kole", 0, 31), ("who_is_jinkins", 0, 32)]),
    31: ("kole_is", []),
    32: ("jinkins_is", []),
})

# The hermit who built the pirates' doors. He knows the three fields that the questions come from.
CHOSTER = ("celebrity/lok_engineer", {
    1: ("hello", [("jinkins_sent_me", 0, 3), ("who_are_you", 0, 2)]),
    2: ("just_a_guy", [("jinkins_sent_me", 0, 3)]),
    3: ("i_know_jinkins", [("talk_pirates", 0, 4), ("talk_engineer", 0, 6)]),
    4: ("sulfur_lake_pirates", [("hate_pirates", 0, 5), ("talk_engineer", 0, 6)]),
    5: ("pirates_fired", [("talk_engineer", 0, 6), ("i_will_help", 0, 11)]),
    6: ("security_system", [("defenses", 0, 7), ("i_will_help", 0, 11)]),
    7: ("which_defense", [("color_defense", 0, 8), ("math_defense", 0, 9), ("other_defense", 0, 10)]),
    8: ("pirate_artist", [("math_defense", 0, 9), ("other_defense", 0, 10), ("i_will_help", 0, 11)]),
    9: ("sequential_numbers", [("color_defense", 0, 8), ("other_defense", 0, 10), ("i_will_help", 0, 11)]),
    10: ("pirate_joker", [("color_defense", 0, 8), ("math_defense", 0, 9), ("i_will_help", 0, 11)]),
    11: ("good_luck", []),
    12: ("more_questions", [("ask_about_defenses", 0, 13), ("who_are_you_2", 0, 14)]),
    13: ("which_defense_2", [("color_defense", 0, 8), ("math_defense", 0, 9), ("other_defense", 0, 10)]),
    14: ("go_away_dude", []),
})

MOORE = ("celebrity/imperial_bribe", {
    1: ("leave_me_alone", [("who_are_you", 0, 2), ("perhaps_bribe", 0, 3)]),
    2: ("nunya", [("perhaps_bribe", 0, 3), ("end_convo", 0, 15)]),
    3: ("what_you_got", [("give_50", BRIBE_50, 4), ("give_100", BRIBE_100, 12), ("end_convo", 0, 15)]),
    4: ("medium_info", [("short_base_info", 0, 5), ("short_droideka_info", 0, 6), ("end_convo", 0, 15)]),
    5: ("short_base_story", [("tell_me_more_base", 0, 7), ("short_droideka_info", 0, 6), ("end_convo", 0, 15)]),
    6: ("short_droideka_story", [("tell_me_more_droideka", 0, 8), ("short_base_info", 0, 5), ("end_convo", 0, 15)]),
    7: ("need_more_money", [("add_100_bribe", BRIBE_MORE, 9), ("end_convo", 0, 15)]),
    8: ("need_more_cash", [("add_100_bribe", BRIBE_MORE, 10), ("end_convo", 0, 15)]),
    9: ("end_base_info", [("anymore_base", 0, 11), ("short_droideka_info", 0, 6), ("end_convo", 0, 15)]),
    10: ("end_droideka_info", [("anymore_droideka", 0, 16), ("short_base_info", 0, 5), ("end_convo", 0, 15)]),
    11: ("no_more_base", [("short_droideka_info", 0, 6), ("end_convo", 0, 15)]),
    12: ("the_good_stuff", [("tell_me_base", 0, 13), ("tell_me_droideka", 0, 14), ("end_convo", 0, 15)]),
    13: ("base_story_long", [("tell_me_droideka", 0, 14), ("end_convo", 0, 15)]),
    14: ("droideka_story_long", [("tell_me_base", 0, 13), ("end_convo", 0, 15)]),
    15: ("thats_all", []),
    16: ("no_more_droideka", [("short_base_info", 0, 5), ("end_convo", 0, 15)]),
    17: ("you_got_nothing", []),
})

CARDS = [("thermal_detonator", DETONATOR, 8), ("sarlacc", SARLACC, 8), ("bounty_hunter", HUNTER, 8)]
AGAIN = [("play_again", 0, 7), ("leaving", 0, 23)]
LAB = [("hard_drive_where", 0, 20), ("imggcu_where", 0, 21)]
FOXX = ("celebrity/lok_gambler", {
    1: ("nym_sent_you", [("play_a_game", 0, 4), ("tell_me_something", 0, 2), ("talk_nym", 0, 3)]),
    2: ("games_first", [("sure", 0, 4), ("no_games", 0, 6)]),
    3: ("nym_rules", [("play_a_game", 0, 4), ("tell_me_something", 0, 2)]),
    4: ("play_game", [("what_game", 0, 5), ("sure_lets_play", 0, 7), ("no_thanks", 0, 6)]),
    5: ("explain_game", [("game_rules", 0, 22), ("sure_lets_play", 0, 7), ("no_games", 0, 6)]),
    6: ("too_bad", []),
    7: ("bet_how_much", [("bet_made_5", BET_5, 8), ("bet_made_10", BET_10, 8), ("bet_made_50", BET_50, 8), ("no_thanks", 0, 6)]),
    8: ("begin_game", CARDS),
    9: ("tie", AGAIN),
    10: ("you_win_td", AGAIN),
    11: ("you_win_s", AGAIN),
    12: ("you_win_bh", AGAIN),
    13: ("you_lose_td", AGAIN),
    14: ("you_lose_s", AGAIN),
    15: ("you_lose_bh", AGAIN),
    16: ("begin_game_five_wins", [("sure_lets_play", 0, 7), ("tell_me_more", 0, 17), *LAB, ("leaving", 0, 23)]),
    17: ("lab_stuff", [("other_dangers", 0, 18), *LAB, ("leaving", 0, 23)]),
    18: ("other_dangers_info", [*LAB, ("leaving", 0, 23)]),
    19: ("lab_info", [("other_dangers", 0, 18), *LAB, ("leaving", 0, 23)]),
    20: ("hard_drive_loc", [LAB[1], ("other_dangers", 0, 18), ("leaving", 0, 23)]),
    21: ("imggcu_loc", [LAB[0], ("other_dangers", 0, 18), ("leaving", 0, 23)]),
    22: ("explain_rules", [("sure", 0, 7), ("no_games", 0, 6)]),
    23: ("good_luck", []),
})

TASKS = [("codec_2", NETWORK, 11), ("rewire_2", ACCESS, 12), ("defender_2", CHIP, 13)]
FAULK = ("celebrity/lok_hacker", {
    1: ("help_me_hack", [("helpful", 0, 6), ("what_are_you_doing", 0, 2), ("who_are_you", 0, 3), ("going_away", 0, 5)]),
    2: ("hacking", [("what_do_you_need", 0, 4), ("who_are_you", 0, 3), ("going_away", 0, 5)]),
    3: ("faulk", [("what_do_you_need", 0, 4), ("going_away", 0, 5)]),
    4: ("cant_solve", [("helpful", 0, 6), ("going_away", 0, 5)]),
    5: ("jerk", []),
    6: ("explain", [("codec", NETWORK, 11), ("rewire", ACCESS, 12), ("defender", CHIP, 13)]),
    11: ("color_codes", [("purple", WRONG, 17), ("brown", WRONG, 17), ("orange", RIGHT, 14)]),
    12: ("math_problem", [("two_twenty", WRONG, 18), ("seven_twenty", RIGHT, 15), ("nine", WRONG, 18)]),
    13: ("joke", [("bad_joke", WRONG, 19), ("wrong_joke", WRONG, 19), ("punchline", RIGHT, 16)]),
    14: ("right_color", TASKS),
    15: ("right_answer", TASKS),
    16: ("right_joke", TASKS),
    17: ("wrong_color", TASKS),
    18: ("wrong_answer", TASKS),
    19: ("not_funny", TASKS),
    20: ("success", []),
    21: ("doors_open", [("right", 0, 22)]),
    22: ("go_man_go", []),
})

TALKS = {"JINKINS": JINKINS, "KOLE": KOLE, "NYM": NYM, "CHOSTER": CHOSTER, "MOORE": MOORE, "FOXX": FOXX, "FAULK": FAULK}
