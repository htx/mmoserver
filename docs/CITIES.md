# Player cities and politicians

A city begins with a city hall that a politician places, and lives as long as enough people have their residence around it and its upkeep is paid. Since Dec 2026
(KNOWN_ISSUES #301). Rules and words are the client's (`string/en/city/city.stf`, `player_structure.stf`); numbers it doesn't have are from the Advanced Guide ("Player Cities"), the
guides on the official forums of 25 and 26 February 2005, the update notes of publishes 5, 6 and 7 and of 16 November 2004, and the swganh wiki. *Reconstructed* means it follows from sources that
don't say it outright, *ours* that none says anything.

## Founding

- A **city hall deed** (architects), placed by a Novice Politician, who is asked for the city's name: 2 to 40 characters (the length is ours), letters, digits, blanks and the signs guilds may have, no word of
  `name_profane`, and neither another city's nor a town's or port's of that planet. No lots.
- **Where:** 1000 m from other halls and from the middle of a town, and so far from a town's edge that the city never reaches into it (450 m). Corellia, Naboo and Tatooine have room for 20 cities, Dantooine, Lok,
  Rori and Talus for 50; the other planets for none.
- Who places it is its mayor and first citizen, and the hall his residence. Nobody is mayor of two cities.
- **24 hours for ten citizens**, or the city ends with its treasury. While the server is down nobody loses time: there is at least an hour after a start.

## Ranks

| | | Citizens | Radius | Upkeep of the hall, a week | Allows |
|---|---|---|---|---|---|
| 1 | Outpost | 10 | 150 m | 35,000 | small garden |
| 2 | Village | 20 | 200 m | 60,000 | bank, garage, cantina, medium garden; taxes |
| 3 | Township | 35 | 300 m | 85,000 | cloning facility, hospital, large garden; specialization, planetary map |
| 4 | City | 55 | 400 m | 110,000 | shuttleport, theater |
| 5 | Metropolis | 85 | 450 m | 135,000 | |

**The city update, every seven days**, in this order: an election that is over; citizens who weren't there for six weeks; the rank, one up or down at a time; structures the rank doesn't support; income tax; upkeep. A planet has
room for 15 cities of rank 3 and 10 of rank 4 (Corellia, Naboo, Tatooine) or 30 and 20; a city that would be one more stays as it is, and its mayor gets a mail.

- **Fewer than ten citizens** at an update: rank 1 at once, and three days (the client's text; a guide says 24 hours) until the city ends.
- **Structures the rank doesn't support any more** have a week; what lies outside the new radius goes at once.
- **Civic structures:** one and six for each rank, the hall counts. Each more costs 75,000 a week.

**Upkeep not paid:** the hall comes first, then the structures, the dearest ones first (ours), then the rest. What isn't paid takes a quarter of the condition, or a part of it if a part was paid: four weeks until it is gone. Terminals, trainers and
decorations go at once. When everything is paid what is damaged is repaired from the treasury (reconstructed: the client has only the mail). The end of the hall is the end of the city: everything of its own goes with it; houses stay.

## Citizens

**Declare Residence** at the terminal of a house of one's own, or `/declareresidence` in it; once in 24 hours, unless the house is gone. Whose residence lies in a city is its citizen, wherever the city grew over it: then when he
next enters the house or declares it again. Nobody is a citizen of two. The mayor's residence is the hall. Whoever hands his house over, moves out, revokes his citizenship at the terminal or is deleted is none any more. Character sheets show the residence.

## The city management terminal

For everybody: status, citizens, structures, rank, maintenance report, treasury, and a deposit (cash first). Citizens can revoke their citizenship. For the mayor:

- **Another name.** The citizens get a mail.
- **Map registration** from rank 3, with Fiscal Policy I, 5,000 a week: the city and its bank, garage, cloning facility, shuttleport, cantina, hospital, theater and trainers are on the planetary map. Mission terminals
  outdoors are there anyway.
- **Zoning rights:** then only the mayor, the militia and who has been granted rights may build. `/grantZoningRights` by the mayor or the militia gives them for 24 hours, or takes them back.
- **Militia,** with Martial Policy I: citizens within 10 m of the terminal, by name. They can `/cityban` and `/citypardon`. A banned player can't enter the city's buildings, use its bank, cloning facility, garage and shuttleport, travel there, build or
  become a citizen. No citizen can be banned.
- **Taxes** from rank 2: income 0 to 2,000 credits a week from each citizen's bank, property 0 to 50 % on the upkeep of houses, harvesters and factories, sales 0 to 20 % on what is bought at vendors, 0 to 500 credits a ticket at the shuttleport,
  0 to 30 % on repairs in the garage. Each change is mailed to all.
- **Withdrawal,** once a day, 10,000 to 50,000 credits, with a reason that all citizens are told.
- **Specialization,** from rank 3, once a week, one that the mayor has learned:

| | A week | |
|---|---|---|
| Sample Rich | 70,000 | samples 20 % larger, chance 10 points better |
| Manufacturing Center | 50,000 | 10 points for assembling |
| Research Center | 125,000 | 15 points for experimenting |
| Clone Lab | 80,000 | clone data and insurance cost 20 % less |
| Improved Job Market | 80,000 | missions pay 20 % more (the guides; the client's text says 15) |
| Entertainment District | 80,000 | entertainers heal 10 % more |
| Medical Center | 80,000 | healing and enhancing 10 % more |
| Stronghold | 150,000 | 50 points of melee and ranged defense for the militia against players |

Mails to **`citizens`** go from the mayor to all.

## Elections

At the voting terminal in the hall, for three weeks each. In the first two every citizen with Novice Politician can run, also the mayor, who has to register like the others; once in 24 hours he can change his mind. Every citizen has a vote, can change
it or abstain. The most votes win; the mayor stays if nobody has more than he, and among others with the same number who has been a citizen longest wins (both reconstructed). The new mayor gets the hall and all civic structures; the old
one stays a citizen and may declare another residence at once.

**Experience** ("political"): 300 for each vote at the end, 750 a week for the mayor. It comes with the next login if he isn't there.

## Structures

The mayor places the city's own from deeds, if he has learned it: bank, garage (200 m from the next one), cloning facility and shuttleport (one each: reconstructed), gardens. Players place cantinas (Master Dancer, Musician or Chef),
hospitals (Master Doctor or Combat Medic) and theaters (Master Dancer or Musician), which need a city, too, and are their own.

| A week | | | |
|---|---|---|---|
| bank | 1,500 | small garden | 10,000 |
| garage | 20,000 | medium garden | 20,000 |
| cloning facility | 20,000 | large garden | 30,000 |
| shuttleport | 25,000 | terminal, trainer, decoration | 1,500 |

- **Bank:** four terminals. **Garage:** repairs vehicles within 64 m, as the towns' garages do; a credit for each point of the condition (ours).
- **Cloning facility:** clone data and insurance; nobody wakes up there who hasn't stored his data there (publish 6).
- **Shuttleport:** a shuttle and its place on the planet's list, with the city's name. It isn't there while the name changes.
- **Hospital, cantina, theater:** wounds are treated and enhancements given in all players' buildings; whoever is on duty there shows as manned with `/registerWithLocation`.
- **At the structure's terminal** the mayor can destroy a civic structure; the deed comes back if it is undamaged. It can't be handed over or closed to the public.
- **Mission terminals** (`/installMissionTerminal`, eight kinds, those of the factions with Martial Policy IV) and **trainers** (`/recruitSkillTrainer`, 33 kinds), where the mayor stands and as he faces, outdoors or in civic buildings: 1,000
  credits from the treasury. Five terminals and three trainers for each rank (ours).
- **Streetlamps, statues and fountains:** from the mayor's inventory, "Place Decoration", ten for each rank, 8 m from structures (ours). He can turn them by quarters and take them back.

`/find` with a kind of place (or alone, for a list) sets a waypoint to the nearest one on the planetary map. In player cities nobody can pitch a camp.

## How it works

- **The ChatServer decides** (`ChatServer/CityManager`), one thing after the other, whichever planet the players are on; it writes the database, reads the city again and tells the zones. Rules without a server around them: `Common/CityRules.h`.
  Every 20 seconds, and soon after a zone has said so, it looks at what stands on the ground: a hall without a city founds one, structures in a radius belong to it, citizens without a residence there are none any more. So it doesn't
  matter who destroyed or handed over a house, or whether a server stopped in between. A change by hand in the database: **add one to `player_cities.version`**.
- **The zones** (`ZoneServer/PlayerCityManager`, `CityWindows`, `CityServices`) keep a copy: for who may build where, menus, windows, bonuses, and what stands in the cities of their planet. They know who stands where and what he has learned, and ask.
- **The treasury** is `player_cities.treasury` and the lines of `city_ledger` that aren't counted yet. Everybody who pays only adds a line; only the ChatServer counts and spends. `city_ledger` keeps what came from where.
- **What stands at a structure** (bank terminals, shuttle, structure terminal) is made when the structure enters the world, from `city_fixtures`: the places were read from the client's models.
- **Numbers** are in `city_settings`, `city_ranks`, `city_planets`, `city_specializations`, `city_structure_kinds` and `city_things`, each with its source; read at a start. `update_seconds`, `election_seconds` and others let a test run in minutes.

| Between servers | |
|---|---|
| `0x1B7E40C6` zone to chat, for the player who acts | uint8 what (`CityRequest`), uint32 city, uint64 who, uint32 number, two ascii texts |
| `0x5C30A98D` chat to every zone | uint32 city: read it again |

**Staff:** `/cityinfo` in a city shows its status; `/cityinfo update`, `election`, `up` and `down` do these things at once.

## What a client needs

Menus (`ObjectMenuResponse`) and windows (SUI list, input, transfer and message boxes) come from the server, with the client's texts; a client only has to show them. Entries of the management terminal: 224 (information: 212 status, 213 citizens, 214 structures, 223 rank, 225 maintenance, 215 treasury,
220 deposit, 226 revoke), 216 (management: 217 name, 222 register, 227 zoning, 218 militia, 219 taxes, 221 withdraw, 228 specialization). Voting terminal: 68, 69 standings, 70 vote, 71 run. On what the mayor has placed: 72 remove, 73 align (74 to 77);
229 on a decoration in the inventory; 127 residence on a house's terminal. The deposit's window answers with the values of both text boxes.

Commands (`CommandQueueEnqueue`): `cityban`, `citypardon`, `grantzoningrights`, `installmissionterminal`, `recruitskilltrainer`, `registerwithlocation`, `find`, `declareresidence`, `cityinfo`, `placestructure` with "deed x z quarter".

## Not there

- Gardens other than the first of each kind: the deed of a garden offers its other shapes in crafting, which the tables don't have.
- "Farming Community", which was never made, and the two specializations of master politicians: no skill of publish 14 gives them.
- `/citywarn` was taken out in publish 5.
