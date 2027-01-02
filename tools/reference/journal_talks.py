"""What the people of the journal's quests say: lines of the client's own conversation files (string/en/conversation/c_* and lf_*), for journal_sql.py.

A line of a talk: what the NPC says, a colon, and what one can answer: answer > what he then says ! what happens (the events of data/script/quests/journal, class Say).
The numbers are those of the file's lines ("s_550") and of the pages. "2386=1386" is another page with the words of 1386 and answers of its own. The files have no order
of their own: which answer leads where follows from what they say and from the order in which their lines stand.
"""

EVENTS = ("Takes", "Code", "Right", "Done", "Way", "Science", "Hunting", "Selan", "Told", "Bribe", "Threat", "Thanks", "Space", "Camp", "Wipe", "Program", "Camps", "Reward", "Doctor", "Decoded", "Next", "Kaila", "Schematic")
NUMBER = {name: n for n, name in enumerate(EVENTS, 1)}

TEXTS = {
    # the Imperial defector
    "JOM": ("c_impdefector_jom", """
        550: 552>554 564>566!Takes 568>570
        554: 556>558!Takes 560>562
        572:
        574: 576>578
        578: 580>582!Takes 584>586
        588:
        590: 592>594!Takes 596>598
        600:"""),
    "IMPERIAL_DEFECTOR": ("c_impdefector_def", """
        58: 60>62
        62: 64>66
        66: 68>70!Code
        72:
        74:"""),
    "TESLO": ("c_impdefector_teslo", """
        53: 55>57 67>69
        57: 59>61!Right 63>65
        69: 71>73!Right 75>77
        79:"""),
    # the Rebel one
    "JAEK": ("c_rebdefector_jaek", """
        496: 498>500 510>512!Takes 514>516
        500: 502>504!Takes 506>508
        518:
        520: 522>524
        524: 526>528!Takes 530>532
        534:
        536: 538>540!Takes 542>544
        546:"""),
    "REBEL_DEFECTOR": ("c_rebdefector_def", """
        800: 802>804
        804: 806>808
        808: 810>812!Code
        814:
        816:"""),
    "ALLARD": ("c_rebdefector_allard", """
        850: 852>854 864>866
        854: 856>858!Right 860>862
        866: 868>870!Right 872>874
        876:"""),
    # the bark mites
    "RISHA": ("lf_killmite", """
        159: 161>164 183>185 177>180
        164: 167>169!Takes 172>175!Takes
        185: 161>164 177>180
        188: 207>209 212>215!Way
        2188=188: 191>193 212>215!Way
        193: 196>199!Science 201>204!Hunting
        217:"""),
    # Bestine's surroundings
    "GERAK": ("lf_safetyquestgiver", """
        109: 111>113 123>125 138>142
        113: 115>117!Takes 119>121
        125: 127>129!Takes 131>134
        142: 146>150!Takes 154>158
        162: 174>178
        2162=162: 166>170!Done 174>178
        182: 186>190!Takes 194>198
        202: 206>210
        2202=202: 214>218!Done 206>210
        222: 226>230 249>252 265>230
        230: 233>236 249>252
        236: 238>241!Takes 244>246
        252: 254>257!Takes 260>262
        268: 270>273 284>288!Way
        2268=268: 276>280!Done 270>273
        292: 296>300 320>324
        300: 304>308!Takes 312>316
        324: 328>332!Takes 336>340
        342: 344>346 352>354!Way
        2342=342: 348>350!Done 344>346
        356: 358>360!Takes 362>364!Takes
        366: 388>390 392>394!Way
        2366=366: 368>370!Done 372>374 376>378 388>390
        374: 384>386!Done
        378: 380>382!Done 384>386!Done
        396:"""),
    # the darn droid
    "DROID": ("c_ddroid_droid", """
        52: 54>56 94>96!Takes 98>100 102>104
        56: 58>60 74>76 90>92
        60: 62>64
        64: 66>68!Takes 70>72
        76: 78>80 86>88
        80: 82>84!Takes
        100: 54>56 94>96!Takes
        106: 136>138 140>142
        2106=106: 108>110
        110: 112>114
        114: 116>118
        118: 120>122!Wipe 124>126!Wipe 128>130
        130: 132>134!Wipe
        144:"""),
    "SELAN": ("c_ddroid_selan", """
        211: 215>219
        219: 223>227
        227: 231>235!Selan
        239:"""),
    "AMARENT": ("c_ddroid_amarent", """
        279: 281>283 301>303
        2279=279: 281>2283 301>303
        283: 301>303
        2283=283: 285>287 301>303
        287: 289>291!Told 293>295
        295: 297>299!Told
        303: 305>307!Bribe 309>311!Threat
        315: 316>317!Way
        24:
        313:"""),
    "VALANCE": ("c_ddroid_valance", """
        1170: 1172>1174!Thanks 1176>1178!Thanks
        1174: 1182>1184
        1178: 1182>1184
        1180: 1182>1184
        1184: 1186>1188
        1188: 1190>1192
        1192: 1194>1196 1206>1208!Takes 1210>1212
        1196: 1198>1200!Takes 1202>1204
        1252:
        1214: 1230>1232
        2214=1214: 1216>1218!Camp 1230>1232
        3214=1214: 1216>1220!Camp 1230>1232
        1220: 1222>1224!Space 1226>1228
        1254: 1256>1258!Space 1260>1262
        1234: 1236>1238 1248>1250
        1238: 1240>1242!Program 1244>1246
        1264: 1266>1268
        1269:"""),
    # Enough!!
    "CETH": ("c_sink_imp", """
        1332:
        1334:
        1336: 1338>1340 1346>1348
        1340: 1342>1344!Takes 1346>1348
        1350: 1352>1354
        1354: 1356>1358 1372>1374!Camps 1376>1378
        1358: 1360>1362 1376>1378
        1362: 1364>1366!Camps 1368>1370
        1380: 1382>1384!Way
        1386: 1388>1390 1392>1394
        2386=1386: 1396>1398 1392>1394
        3386=1386: 1396>3398 1392>1394
        1398: 1404>1406!Reward
        3398=1398: 1400>1402!Space 1404>1406!Reward
        1408: 1410>1412 1414>1416!Space
        2408=1408: 1418>1420 1410>1412
        1420: 1422>1424!Reward 1426>1428!Reward
        1430: 1432>1434"""),
    "ACUN": ("c_sink_reb", """
        1112:
        1114:
        1116: 1118>1120 1126>1128
        1120: 1122>1124!Takes 1126>1128
        1130: 1132>1134
        1134: 1136>1138 1156>1158!Camps
        1138: 1140>1142
        1142: 1144>1146
        1146: 1148>1150
        1150: 1156>1158!Camps 1152>1154
        1164: 1166>1168!Way
        1170: 1172>1174 1176>1178
        2170=1170: 1180>1182 1176>1178
        3170=1170: 1180>3182 1176>1178
        1182: 1188>1190!Reward
        3182=1182: 1184>1186!Space 1188>1190!Reward
        1192: 1194>1196 1198>1200!Space
        2192=1192: 1202>1204 1194>1196
        1204: 1206>1208!Reward 1210>1212!Reward
        1214: 1216>1218"""),
    # Secrets of the Syren
    "TYLA": ("c_story1_1_neu_quest", """
        374:
        376:
        378:
        380:
        382: 384>386 396>398!Takes 400>402
        386: 388>390!Takes 392>394
        404: 406>408 430>432 434>436!Way
        2404=404: 410>412 434>436!Way
        412: 414>416
        416: 418>420
        420: 422>424!Decoded 426>428
        438:
        440: 442>444 454>456!Next 458>460
        444: 446>448!Next 450>452
        462: 454>456!Next 458>460
        464: 454>456!Next 458>460
        466:"""),
    "VEEGA": ("c_story1_1_reb_quest", """
        153:
        155:
        157:
        159:
        161: 163>165 185>187!Takes 189>191
        165: 167>169!Takes 171>183
        193: 195>197 229>233 237>241!Way
        2193=193: 199>201 237>241!Way
        201: 203>205 216>218!Decoded
        205: 207>209 216>218!Decoded
        209: 211>213!Decoded 221>225
        245:
        249: 253>257 277>281!Next 285>289
        257: 261>265!Next 269>273
        293: 277>281!Next 285>289
        297: 277>281!Next 285>289
        301:"""),
    "JEVAN": ("c_story1_1_imp_quest", """
        219:
        222:
        224:
        226:
        228: 230>232 242>244!Takes 246>248
        232: 234>236!Takes 238>240
        250: 252>254 276>278 280>282!Way
        2250=250: 256>258 280>282!Way
        258: 260>262
        262: 264>266
        266: 268>270!Decoded 272>274
        284:
        286: 288>290 300>302!Next 304>306
        290: 292>294!Next 296>298
        308: 300>302!Next 304>306
        310: 300>302!Next 304>306
        312:"""),
    "VANG": ("c_story1_1_doc", """
        718: 720>722
        722: 724>726 732>734
        726: 728>730!Doctor
        734: 736>738!Doctor
        740:
        742:"""),
    "KAILA": ("c_story1_2_mole", """
        25: 31>33 41>43
        2025=25: 27>29!Kaila 31>33 41>43"""),
    "TOVAR": ("c_story1_2_chemist", """
        4: 40>42 38>39
        42: 96>100
        39: 98>102
        100: 104>106
        102: 108>106
        106: 110>116!Schematic 112>118!Schematic 114>120!Schematic"""),
}


def parse(text):
    """{page: (the words' key, [(the answer's key, event, the next page)])}; what he says last has no answers."""
    pages, ends = {}, set()
    for line in filter(None, map(str.strip, text.splitlines())):
        head, answers = line.split(":", 1)
        page, _, words = head.partition("=")
        ways = []
        for way in answers.split():
            way, _, event = way.partition("!")
            answer, to = way.split(">")
            ways.append((f"s_{answer}", NUMBER[event] if event else 0, int(to)))
            ends.add(int(to))
        assert int(page) not in pages, line
        pages[int(page)] = (f"s_{words or page}", ways)
    for page in sorted(ends - set(pages)):
        pages[page] = (f"s_{page}", [])
    return pages


TALKS = {name: (f"conversation/{file}", parse(text)) for name, (file, text) in TEXTS.items()}
