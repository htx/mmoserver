# The theme parks of the two sides

The Rebels' hideout on Corellia and the Emperor's Retreat on Naboo: 48 and 38 jobs, one giver after the other, as in
Jabba's palace (`docs/JABBA.md`), but only for members of the side. This is how they were in early 2005: with the pay and the
things they had since Publish 6 (11 February 2004); before that it was junk and a few credits, which many guides still list.

`data/script/quests/jobs.cs` does the work, migration 250 has what it needs besides Jabba's tables; 251 the things, 252 the
Rebels, 253 the Imperials, 255 the pilots' and the ruins' doors, written by `tools/reference/faction_parks_sql.py` (edit that, not the migrations).

## What the sources say

- The client (Publish 14) has every line of all givers and those they send to (`theme_park_rebel/`, `theme_park_imperial/`), what each job is
  (`quest_details`: 48 and 38), names for most of the waypoints, the warnings at the doors, both record keepers' talk, the models and the things.
- A quest database of the time, its pages last changed between February and December 2004, with players' dated reports up to January 2005: the pay, the
  things and their values, how strong the enemies are, how far away, the way through the retreat.
- The swganh wiki: which thing stands for what in the Rebels' and Imperials' jobs, places, patch notes. The game's other wiki: the Rebels' jobs on Corellia and Lok in May 2005 (its
  pay is partly the old one).

## Who gets work

Members of the side, covert or overt, whatever their standing or rank: players did it with little more than the 200 points that a member needs. Who is on leave gets
nothing. To the others the givers say the client's `no_faction` (Rebels) or `not_imperial`.

The givers have the client's sign for people with a quest. The record keepers, Falton Molard upstairs in the hideout and Wurson Harro in the hall behind the
retreat's entrance, let a player begin anew: all is paid again, standing and badge stay.

## The Rebels

| Giver | Where | Jobs | Credits | At the last job |
|---|---|---|---|---|
| C-3PO | Corellia, hideout (-6507 5986) | 1-4 | 50, 100, 150, 150 | 50 standing, also at the third; five parts for pistols |
| Qual'do Herm | there | 5-8 | 200, 250, 300, - | 75; five parts for blades or medicine |
| Wedge Antilles | there | 9-13 | 350, 400, 450, 500, - | 100; Rebel Signet Ring |
| Leia Organa | there, upstairs | 14-18 | 550, 600, 650, 700, - | 125; Insulated Ubese Armor: helmet, jacket or pants |
| Nien Nunb | Lok, the stronghold's cantina | 19-22 | 750, 800, 850, - | 150; Rebel Banner |
| Han Solo | there, the back room | 23-27 | 900, 950, 1000, 1050, - | 175; Padded Tantel Armor: boots, helmet or chest plate |
| Captain Ackbar | Dantooine, abandoned Rebel base (-6813 5559) | 28-32 | 1100, 1150, 1200, 1250, - | 200; B-Wing Pilot Survival Suit |
| Mon Mothma | there, upstairs | 33-38 | 1300 ... 1500, - | 225; schematic of the Spec-Ops Field Agent Pack or the Weaponsmith's Tool Set |
| Jan Dodonna | Yavin IV, Temple of Exar Kun | 39-43 | 1550 ... 1700, - | 250; Grooved Two-handed Sword or Jagged Vibroblade |
| Luke Skywalker | there, below | 44-48 | 1750 ... 1950 | 300; schematic of the Modified Republic Blaster; the badge |

The jobs are done on their giver's planet, and the way back leads there. The zones Lok, Dantooine and Yavin IV have to run.

**Doors:** the hideout and the ruins on Dantooine let in Rebels only, combatants or Special Forces. In the temple the room of Dodonna opens after Mon Mothma's jobs, the lower floor after Dodonna's.

## The Imperials

| Giver | Where in the retreat | Jobs | Credits | At the last job | Opens |
|---|---|---|---|---|---|
| Kaja Or'Zee | by the entrance | 1-5 | 75, 150, 225, 300, - | 75 standing; four scopes, stocks or rifle barrels | the main hall |
| Loam Redge | the hall's left hidden door | 6-9 | 375, 450, 525, - | 125; Reinforced Stormtrooper Armor: helmet, chest plate or leggings | the library |
| Lord Hethrir | the library, behind the right one | 10-14 | 600 ... 825, - | 175; Imperial Medallion of Service | the corridors, the balcony |
| Captain Thrawn | the balcony at the back | 15-20 | 900 ... 1200, - | 225; the AT-AT pilot's helmet and suit, or the TIE pilot's | - |
| Colonel Veers | beside him | 21-25 | 1275 ... 1500, - | 275; schematic of the Droidsmith's Tool Set or the Lightweight Military Pack | the lift to the throne room |
| The Emperor | the throne room | 26-32 | 1575 ... 1950, - | 325; Grooved Two-handed Sword | Vader's room |
| Darth Vader | the round wall at the corridors' end | 33-38 | 2025 ... 2400 | 425; schematic of the Enhanced E11 Carbine; the badge | - |

The retreat itself lets in Imperials only.

**Imperial pilots** (members with `pilot_imperial_navy_novice`) get to the two trainers of the Inquisition squadron, whatever jobs they have done: into the main hall, with one of them in the room beside it, and
through the corridors to Vader's room, where the other one is. The library and the lift stay shut. In the game a job in space did it, from 29 November 2004 on (patch notes); which doors it opened isn't said. There are no pilots on
this server yet, and the trainers have nothing to teach: until then this lets nobody in.

## How it goes

As in Jabba's palace: a place 850 to 1250 m from the giver's door, whoever has to be there appears when the player is within 120 m, back to the giver for the pay; who fails
can take it again, and members of the group with the same job who are near have done it too. Besides:

- **Prisoners** (Deasie A'Fresel, the Advocate, the Imperial commander, the engineer, Han's friend): their guards attack the player; the one to be brought along can be spoken to at any time.
- **Who doesn't strike first** (`waits`): Hethrir's counterfeiter and the Alderaanian, the Emperor's security officer, Vader's broker.
- **The same man twice:** the ringleader and the broker are harmless first, and an enemy later.
- **Two kinds of enemies** in a job (`other`): General Graise's guards, Veers' thugs.
- **Helmet and suit** come together (`quest_rewards.bundle`, `docs/QUESTS.md`).
- **A word on arrival** (`npc_dropoff`) from those whom the client gives one.

People of both sides who fight can be attacked and attack by the rules of `docs/FACTIONS.md`; killing them brings standing as elsewhere.

## The things

What players examined in 2004, unless it says otherwise:

| | |
|---|---|
| High Capacity Blaster Power Handler | damage 25, 30; -0.3 s |
| Precision Tuned Weapon Scope | wounds 20, middle range 25, costs 25, 25, 20 |
| High Caliber Projectile Rifle Barrel, Reinforced Sword Core, Modified Dispersal Mechanism | Reconstructed: as the pistol barrel (20, 25; -0.7; 15; 20), as the vibro blade unit without its costs (25, 30; -0.5; 10), a little better than the best crafted one |
| Enhanced Liquid Suspension | power 250 |
| Rebel Signet Ring; Imperial Medallion of Service | camouflage 3; intimidation 3 |
| Insulated Ubese Armor | condition 20,000, fire resistance 5, and 5 against blindness (helmet), stun (jacket), dizziness (pants). The pants' burden: Reconstructed |
| Reinforced Stormtrooper Armor | condition 45,000, melee defense 3, and 5 against blindness (helmet), stun (chest plate), dizziness (leggings). The burden of helmet and chest plate: Reconstructed |
| Padded Tantel Armor | no armor: melee defense 3, poison resistance 3 |
| B-Wing Pilot Survival Suit | rifle accuracy while moving 5, terrain negotiation 5. The two Imperial suits, of which nobody wrote it down: Reconstructed, the same |
| Grooved Two-handed Sword | 17-184, 3.5 s, medium piercing, wounds 24, intimidation 5; bleeding 125 for 60 s, 50 %, 9999 times. Two-handed II of the brawler |
| Jagged Vibroblade | 15-90, 3.2 s, light piercing, wounds 8, berserk 5; bleeding 75 for 80 s, 60 %, 9999 times |

The reinforced stormtrooper armor and the three suits are for the Special Forces of their side only: `docs/FACTIONS.md`, "What only members may wear".

The schematics are in `docs/SCHEMATICS.md`. What the jobs are about has another thing's look, as it had: the holocron is Holocron Splinters, the bacta a Dermal Analyzer,
the jar of blood a Decorative Shisha.

## Who is there

Outside the hideout, the ruins and the retreat stand guards who fight, like the towns' garrisons: they come 5 to 10 minutes after the zone's start, and again 5 minutes after their death. Inside: R2-D2, Rebel soldiers and
officers; royal guards by the lift and before the throne, stormtroopers, an RA-7, a mouse droid; two AT-STs in the yard, which only stand there.

## Reconstructed, or our own choice

- Reconstructed: the levels; who has no reported health (Borvo the Twi'lek 300 to 350, the troopers of Dodonna's jobs); the damage of all, which is that of the server's own creatures of
  their strength; the mawgax' 190 to 220; the number of parts (four to six are reported: five, and four at Kaja's).
- Our own: what the people one meets look like; where exactly in the rooms people stand; guards and other inhabitants; the places of the hideout's own soldiers; 3000 points for whoever is
  spoken to or comes along, or what is reported if it's more; that the ruins on Dantooine are shut to others (no source says whether they were; the warning is the hideout's); that the lower part of the retreat opens with the corridors.
- Escorts have to arrive alive, as in Jabba's palace. In the original it was enough to have spoken to them.

**The sources disagree:**

- C-3PO's third and fourth job: 150 credits and 50 standing each in two reports of 2004 and in the wiki, though every other giver has standing only at the end.
- Pages headed with 300 credits for Wedge's jobs, 400 for Leia's fourth, 500 for Vader's, 40 standing for Qual'do's: from 2003. 1250, 1325 and 2375 for three of the
  Imperials' break a series that is right everywhere else: 1275, 1425, 2325.
- What the waypoint says and what the giver says: Graise is to be brought alive "if you can", but there is no way to; the "generators" (Wedge's fourth, Dodonna's third, the Emperor's third) are people;
  Borvo the Twi'lek is to be killed, though until spring 2004 one arrested him; Dodonna's last goes to a pilot, not to Luke. The talk wins.
- Wedge's last line promises a flight suit, which he gave before Publish 6. It is the client's, and stays.

## Not here

- Lieutenant Lance: the client has three jobs of his (`theme_park_rebel/lt_lance`), but no numbers among the 48 and no waypoints; players looked for him in vain.
- The original's rule that a contact whom others kill is lost (`rebel_quest_npc_killed`): nobody but the player's enemies can hurt him here.

## Open

- The bleeding of the two schematics' weapons is missing, as `docs/SCHEMATICS.md` says.
- Jeremes Kelton's attackers go for the player, not for him.
