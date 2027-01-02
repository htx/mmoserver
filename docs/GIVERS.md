# People who hand out jobs

159 people with names in towns, outposts and strongholds of nine planets, each with one to six jobs of their own: 463 in all. They
were in the game from the start; this is how they were in early 2005. Those on Tatooine and Dantooine pay since Publish 6 (11 February 2004) what they pay here.

`data/script/quests/jobs.cs` does the work, as for the theme parks (`docs/JABBA.md`, `docs/FACTION_PARKS.md`). Migration 256 has what is new for it, the
things and the helpers, 257 to 265 the people, a planet each. `tools/reference/quest_givers_sql.py` writes them from four tables beside it: edit those, not the migrations.

- `quest_givers.csv`: who, where, which side, who comes first; also the 45 who have texts in the client and **aren't** here, with the reason.
- `quest_giver_jobs.csv`: every job. The last two columns of both say where it is from and how sure that is.
- `quest_giver_kinds.csv`, `quest_giver_things.csv`: those who come along with others; the things of the jobs and what is paid with.

| | Givers | Jobs | |
|---|---|---|---|
| Tatooine | 30 | 106 | Anchorhead, Bestine, Mos Eisley, Mos Entha, Mos Espa, Mos Taike, Wayfar; Tolan Nokkar near Wayfar |
| Naboo | 20 | 58 | Dee'ja Peak, Kaadara, Keren, Moenia, the Lake Retreat, the Gungans' sacred place |
| Corellia | 38 | 103 | Coronet, Tyrena, Kor Vella, Doaba Guerfel, Bela Vistal, Vreni Island, Agrilat Swamp |
| Talus | 16 | 40 | Dearic, Nashal, the Imperial outpost |
| Rori | 15 | 39 | Restuss, Narmle, the Rebel outpost |
| Lok | - | - | the client has only Nym's file, and he has a theme park of his own (`docs/NYM.md`) |
| Dantooine | 8 | 23 | the Imperial outpost, the mining outpost, two in the wilderness |
| Dathomir | 18 | 50 | the prison, the two outposts, the two clans' strongholds |
| Endor | 5 | 17 | the marauders' stronghold |
| Yavin IV | 9 | 27 | the fortress, the outposts, the camps |

## How it goes

As in a theme park: the offer, a place, a waypoint, whoever has to be there when the player is within 120 m, back to the giver for the pay. Members of the group with the same job who are near have done it too. Besides:

- **400 to 1100 m** from the giver (players of 2004 report 400 to 1200). Clear ground is looked for first. Around a big town there is often
  none so near: then the open land that belongs to the town will do, and only then up to 800 m further.
- **One employer at a time.** Whoever works for somebody and asks another one for work hears the client's question whether he wants to leave the other: then that job is given up,
  wherever it was. The theme parks don't count.
- **Once each.** Then the giver has nothing more. On Tatooine and Dantooine the planet's record keeper (Lt. Ogo in Mos Eisley, Lt. Nilsson in the mining outpost) lets a player do all of the planet
  again, once ever, as since Publish 6; whoever decides to leave the records as they are has decided for good, too.
- **Some come after others:** Prefect Talmont after Wilhalm Skrim, Lady Valarian after Ind and he after Kavas Urdano, Garm Bel Iblis after Irenez, and so on (`quest_series.needs`): the givers say so in the client.
- **Many who have the same jobs**, each time one of them by chance (`quest_series.street`): the people in the towns, `docs/STREET_JOBS.md`.
- **Sides:** 16 speak to members of the Rebellion only, 23 to those of the Empire (covert or overt); to others they say what the client gives them for that.
- **Whoever comes along** has arrived in his giver's building, or beside a giver who stands in the open.
- **Failed** (whoever should have been brought or spoken to is dead): it can be taken again at once.
- Who is spoken to again after his job says more, where the client has it (`npc_more_1_...`).
- Seven jobs are a building to blow up: the pirates' warehouse with its terminal, as at Jabba's.
- Tolan Nokkar's Tusken King is always in the village at -5320 -4442.

## Where it is from

- **What is said** is the client's, every word (Publish 14): `static_npc/`, `spawning/static_npc/`. So are the things and the looks of most givers.
- **Pay:** a quest database of 2003 to 2005 with players' comments has 218 of the jobs with the same pay (high); 100 more are on the game's wiki, whose pages are later, or can't be checked because the pay is given in words only (medium).
  For the other 145 (low), most of them on Corellia, Dathomir and Yavin IV, the pay is that of another server project's data, which was read for facts; no source of the time was found.
- **Who stands where:** the swganh wiki's lists, the game's wiki, the quest database; for the exact spot in 108 cases the other project's data, too. Whoever stood in our database already stays where they were.
- **Who is there with the target**, and how many: that project's data, and where players wrote it down, what they wrote.
- **How strong:** where players of 2004 wrote it down (38 jobs), that; otherwise ranks of our own that fit those: a thug 300, a pirate 2,000, a stormtrooper 8,000, a dark trooper 9,750, a Nightsister up to 15,000.
- **How the people one meets look:** by what the talk says of them (a Rodian, she, a farmer), chosen by a rule of our own.

**The sources disagree:**

- LX-466's last job pays 725 (2004) or 745; Garm Bel Iblis' last 1,000 or 1,500; Stoos Olko's last 10,000 or 5,000, Kavas Urdano's third 1,000 or 4,000. The report of 2004 wins.
- Before Publish 6 Tatooine paid 30 credits for nearly everything; some guides still list that.
- Who comes first among the marauders: the database lists Charal, Jorak, Szingo, Terak. Only that Terak comes after Szingo is also elsewhere, and only that is so here.
- The database has three jobs of Rovim Minnoni (July 2003); in the client of 2005 two of them have no end any more. He has one here. The same with Dilvin Lormurojo.

## Not here

- **Windom Starkiller, Binna Jode, Tour Aryon, Lilas Dinhint:** gone or replaced with Publish 6. **Talon Karrde:** Ghent has his jobs since October 2004.
- **BoShek, the Tonnika sisters, Figrin D'an, Wald, Queen Kylantha** and 22 more: texts in the client, but nobody ever wrote that they had a job.
- **Borvo the Hutt:** in 2004 he only spoke to those on the quest for the Krayt dragon's skull, which isn't here yet.
- **Surlin Rolei** (Royal Security Forces): seven jobs, but no source says where or for what.
- **Seven on Naboo** who stand there and have only a goodbye.
- **Heralds**, who tell of a place: only the old man in Mos Eisley (Fort Tusken) is here (below). The client has the talk of 49 more (`spawning/static_npc/herald_*`), each a row of `heralds` and somebody who stands there. The townspeople with random names (`random_quest/`), Huff Darklighter and the others of longer stories: other kinds of quests.

## Heralds

They ask somebody to look at a place and give a waypoint; within 80 m of it the errand is over and the waypoint gone. It pays nothing and can be had again (swganh wiki, "Herald NPC").
`data/script/quests/heralds.cs`, table `heralds` (migration 284). In the game one could be on one such errand at a time; here on several.

The first is in Mos Eisley, where Lorne Prestar stood until migration 284: the wiki's list has him in both towns, but his own talk ("Welcome to Mos Taike!") and the
game's wiki (3827 2368) say Mos Taike. The other 158 were compared the same way (towns in their talk, the lists of both wikis): nobody else is in the wrong town. Not settled: Joz Jodhul,
whom the swganh wiki lists under Tyrena, stands in the hills at 764 5866, where a quest database of 2004 has him.

## Reconstructed, or our own choice

- Our own: one employer at a time also for a job that is done but not paid; 1,100 m; ranks and looks as above; the names of waypoints where the client has none; Arven Wendik's last pay (200: he gave 25, 50 and 100 before);
  armor given as pay (15,000 condition and its burden).
- Kirkin Liawoon's last two jobs, Singular Nak's, Charal's, Luthik Uwyr's first two and Baritha's last bring nothing but words, as players complained.

## Open

- The schematics of the shellfish harvesting tool, the medic's stimpack and the personal shield generator are given, but can't be learned yet (KNOWN_ISSUES #237).
- "This task is beneath your capabilities": the client has it, and a player of January 2005 heard it from Tolan Nokkar, but nobody wrote down from when on.

Tests: `mmoserverdb/tests/quest_givers_test.py` (every row, who stands where, places, pay).
