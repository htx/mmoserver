"""What the people of Bestine's museum contest say: pages of the client's own conversation files (string/en/conversation), for bestine_sql.py.

The form is that of village_talks.py: page: (text, [(answer, event, page)]). The events are data/script/quests/bestine/museum.cs's, class Say.
The files have no order of their own: which answer leads where follows from what they say.
"""

JOINS, CHOOSES, VOTED, HELPS, ASKS_TIME, BUYS, ASKS_ARTIST = range(1, 8)
WHERE, CHOSE = 10, 20                       # + the artist's number
ARTISTS = range(1, 7)

# The curator's answers about the artists: where is he, there he is; I choose him.
PLACES = {1: ("s_82761006", "s_400d075"), 2: ("s_c1f9104", "s_67026fa8"), 3: ("s_bea3d11", "s_23b5bcf"), 4: ("s_2ecc437c", "s_1057c81b"), 5: ("s_55e840b3", "s_68c6c699"), 6: ("s_39a4e8fa", "s_36cff745")}
CHOICES = {1: "s_e09f0f8", 2: "s_b824fcc0", 3: "s_ce4aa2ab", 4: "s_84e3c8d2", 5: "s_55773f3", 6: "s_4443365b"}
ASK_WHERE = [(PLACES[a][0], WHERE + a, 50 + a) for a in ARTISTS] + [("s_b9059b2b", 0, 6)]

CURATOR = ("conversation/lilas_dinhint", {
    # while players choose
    1: ("s_605d9185", [("s_26152411", HELPS, 3), ("s_911a27f8", CHOOSES, 20), ("s_537ad9f6", VOTED, 12), ("s_e649bf0a", 0, 30), ("s_6b5b28b2", 0, 40)]),
    # between two contests
    2: ("s_5d4aadf9", [("s_47df8332", 0, 30), ("s_9558d37a", ASKS_TIME, 60), ("s_d543ced9", 0, 41)]),
    3: ("s_7312fa13", [("s_5bd69df6", JOINS, 4), ("s_463a0bda", 0, 42)]),
    4: ("s_147d9a5b", ASK_WHERE),
    6: ("s_8338587c", []),
    12: ("s_5492284e", []),
    20: ("s_3960dc15", [(CHOICES[a], CHOSE + a, 21) for a in ARTISTS] + [("s_463a0bda", 0, 42)]),
    21: ("s_375a5dc0", []),
    30: ("s_486f6", [("s_90b0871f", BUYS, 31), ("s_3f115c47", 0, 32)]),
    31: ("s_7882a978", []),
    32: ("s_8ed85f40", []),
    33: ("s_c845a58c", []),                 # no room
    34: ("s_c8e54945", []),                 # no money
    40: ("s_9c595e48", []),
    41: ("s_fb2eead4", []),
    42: ("s_eb35002", []),
    **{50 + a: (PLACES[a][1], ASK_WHERE) for a in ARTISTS},
    # how long until the next one: more than a week, less than a week, a few days, more than a day, less than a day, a few hours, within the hour
    60: ("s_a9f1e0f9", []),
    61: ("s_35487421", []),
    62: ("s_d9e04161", []),
    63: ("s_519f72a3", []),
    64: ("s_5bc37444", []),
    65: ("s_4f049f4e", []),
    66: ("s_6dbeccc3", []),
})


def artist(number, idle, asked, tells, again, other, proud, more, tells_more, again_more, other_more, idle_proud):
    """`idle`: what he says when nobody looks for pictures; `asked`: (greeting, "the museum looks for one") while somebody does; `tells`, `again`: of his work, the first time
    and later; `other`: (something else one can say, his answer). The same when a picture of his hangs in the museum: proud, more and so on."""
    return (f"conversation/bestine_artist0{number}", {
        1: (asked[0], [(asked[1], ASKS_ARTIST, 2), (other[0], 0, 4)]),
        2: (tells, []),
        3: (again, []),
        4: (other[1], []),
        5: (idle, []),
        11: (proud, [(more, ASKS_ARTIST, 12), (other_more[0], 0, 14)]),
        12: (tells_more, []),
        13: (again_more, []),
        14: (other_more[1], []),
        # the third says the same either way; then only the other answer is left
        15: (idle_proud, [] if idle_proud != proud else [(other_more[0], 0, 14)]),
    })


TALKS = {
    "CURATOR": CURATOR,
    "VANVI": artist(1, "s_7afc26f5", ("s_506f2192", "s_c061a6db"), "s_f58736af", "s_22e081ab", ("s_4a276e66", "s_e60617b5"),
                    "s_b7a88f36", "s_40f54223", "s_908359f7", "s_378506ca", ("s_e7133472", "s_62dd13f8"), "s_21666bd5"),
    "KOLKA": artist(2, "s_4823f472", ("s_5722b971", "s_96628254"), "s_3a6247ed", "s_1fa7f38", ("s_f0611875", "s_707098b5"),
                    "s_5b1aeaab", "s_59b34fc5", "s_5b1a751", "s_9467cd8b", ("s_2d2a7797", "s_8f58f4f9"), "s_c062519"),
    "GIAAL": artist(3, "s_77b94789", ("s_1054ba24", "s_9700d1c6"), "s_46c7e15a", "s_77eb5b90", ("s_3e426694", "s_14cd5816"),
                    "s_a9fe5eb6", "s_ead5e0b4", "s_b53cc4bf", "s_1eebe4c5", ("s_c53bdfa0", "s_ae2d8845"), "s_a9fe5eb6"),
    "KAHFR": artist(4, "s_d4ede5f2", ("s_71aaaca6", "s_28823813"), "s_cf179f96", "s_bf1648b1", ("s_3b52499e", "s_7766385"),
                    "s_8d0668a2", "s_8bc4905a", "s_df8872ca", "s_40f271aa", ("s_6589745", "s_179635e7"), "s_17cd5bb6"),
    "KLEPA": artist(5, "s_b31048ea", ("s_c8bc2cfd", "s_9fc7f9c5"), "s_4af78c89", "s_f4165153", ("s_eaf3bb47", "s_b5220a73"),
                    "s_d29b30b8", "s_c93140c8", "s_55a9443f", "s_991f684c", ("s_2e785872", "s_74b54572"), "s_3671ce2c"),
    "BOULO": artist(6, "s_54e93392", ("s_8a659170", "s_32722caf"), "s_29026317", "s_66605741", ("s_3a301702", "s_7154d52c"),
                    "s_bf3a373", "s_a13d05db", "s_23697fe2", "s_582eefe3", ("s_1433b9d4", "s_30df2fe8"), "s_21352168"),
}
