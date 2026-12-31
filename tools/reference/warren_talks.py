"""What the people of the Warren say: pages of the client's own file (string/en/theme_park/warren/warren), for warren_sql.py.

The form is that of village_talks.py. The events are data/script/quests/warren/people.cs's, class Say. Which answer leads where follows from the names of the lines.
"""

F = "theme_park/warren/warren"
KEY, LETTER, PASSWORD, EVIDENCE = range(1, 5)

# He got out, and hands over the pass key: 9 for those who have one already.
ESCAPEE = (F, {
    1: ("escapee_start", [("escapee_reply_1", 0, 2)]),
    2: ("escapee_1", [("escapee_1_reply_1", KEY, 3), ("escapee_1_reply_2", 0, 4)]),
    3: ("escapee_2", [("escapee_1_reply_2", 0, 5)]),
    4: ("escapee_3", [("escapee_1_reply_1", KEY, 3)]),
    5: ("escapee_3", []),
    9: ("escapee_haskey", []),
})

WORKER = (F, {
    1: ("worker_start", [("worker_reply_1", 0, 2), ("worker_reply_2", 0, 3)]),
    2: ("worker_1", [("worker_1_reply_1", 0, 4), ("worker_reply_2", 0, 3)]),
    3: ("worker_2", [("worker_2_reply_2", 0, 7), ("worker_reply_1", 0, 2)]),
    4: ("worker_3", [("worker_3_reply_1", 0, 5)]),
    5: ("worker_4", [("worker_4_reply_1", 0, 6)]),
    6: ("worker_5", []),
    7: ("worker_6", [("worker_1_reply_1", 0, 4)]),
})

LOYALIST = (F, {1: ("loyalist_start", [])})

# 2: he has no rods yet; 3: he has them; 4: it is shut down.
RESEARCHER = (F, {
    1: ("researcher_start", [("researcher_reply_1", 0, 2)]),
    2: ("researcher_1", []),
    3: ("researcher_3", []),
    4: ("researcher_2", []),
})

# 5: she has the letter; 6: she has told the password; 7: he can get at the evidence; 8: the captain has it.
MIRLA = (F, {
    1: ("mirla_start", [("mirla_reply_1", 0, 2)]),
    2: ("mirla_1", [("mirla_1_reply_1", LETTER, 3), ("mirla_1_reply_2", 0, 4)]),
    3: ("mirla_2", [("mirla_2_reply_1", 0, 5)]),
    4: ("mirla_3", []),
    5: ("mirla_4", [("mirla_4_reply_1", PASSWORD, 6)]),
    6: ("mirla_password", []),
    7: ("mirla_get_teraud", [("mirla_4_reply_1", PASSWORD, 6)]),
    8: ("mirla_done", []),
})

HEFF = (F, {
    1: ("heff_start", [("heff_reply_1", EVIDENCE, 2)]),
    2: ("heff_1", []),
    3: ("heff_bye", []),
    4: ("heff_done", []),
})

TALKS = {"ESCAPEE": ESCAPEE, "WORKER": WORKER, "LOYALIST": LOYALIST, "RESEARCHER": RESEARCHER, "MIRLA": MIRLA, "HEFF": HEFF}
