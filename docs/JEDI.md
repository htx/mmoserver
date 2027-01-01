# Jedi

After the Village (`docs/VILLAGE.md`): the trials of a padawan, the disciplines, the Force and the lightsabers, as they were between Publish 10 and 14
(late 2004 to spring 2005); and after them who sees and hunts them, the trials of a knight, the enclaves and their ranks.

## Sources

| What | Used for |
|---|---|
| The client of Publish 14 | all texts (`jedi_trials`, `jedi_spam`, `conversation/padawan_*`), the 48 shrines with their places, the skills with their costs, experience, commands and modifiers, names and models, the drafts' slots |
| "Jedi Revamp FAQ" v5.3, SonGouki, 15 January 2005 | powers, times, ranges, costs, specials, regeneration, experience lost, places of the shrines |
| "Jedi Path Revamp Guide" v1.3, SonGouki, 2 December 2004 | the sixteen trials and which answer is right |
| The game's wiki, "Padawan Trials" | the same once more, and the thief's trial |
| "Guide to Jedi Crafting", Ataho, February 2005 | lightsabers: parts, experimenting, crystals, examples |
| swganh wiki | each power and special move, crystals, the trials' windows, update notes |
| Update notes, 29 June 2004 to 2 October 2004 | what Publishes 9 and 10 and the days after them changed |
| Reports of players, December 2004 to March 2005 | experience for a kill |
| Client: `force_rank`, `pvp_rating`, `mission/mission_bounty_jedi`, the enclaves' rooms and furniture | votes, challenges, seats, texts |
| swganh wiki, "Player Bounties", "Knight trials"; the game's help on visibility, April 2005 | hunters, windows, what makes visible |
| "Fixing the FRS", February 2005 | rank experience, what the ranks' modifiers were taken for |

Where they disagree or are silent it says so below: **reconstructed** means put together from hints, **ours** that nothing was found.

## The trials of a padawan

Whoever has brought Mellichae down (`Force.MayBeginTrials`) and holds six complete branches gets the message, and a waypoint to the nearest shrine. At any of the
48 he kneels and chooses Meditate. Sixteen trials follow, each told at a shrine, in an order of his own; the eighth is always the lightsaber. After the last he
is a padawan: the title, the robe, a mail, the disciplines and a second character ("The other character").

- **Three failures** and he is out of the trials: he can begin anew, with another order. A refusal is a failure too. (Guide; the texts count to three over all trials.)
- **At a shrine** he hears again what he has to do, can begin the trial again or give all of them up.
- **Fewer than six branches:** he is warned, and out when he completes a trial like that.
- Out of the trials, for whatever reason, he is no initiate any more (the client says so for lost branches; for the other two ways it is ours).
- To everybody else a shrine says one of its fifteen pieces of wisdom.

| Trial | Who, where | What | Right |
|---|---|---|---|
| architect | Kant Graf, Moenia | a Gungan lives on his land | to hear the Gungan, and tell him whose land it is |
| artist | Sathme Forr, Theed | her assistant hasn't come back | to bring what she needs and say that he won't come |
| bad cat | Yvana Bailer, Coronet | her cat | to kill it |
| chef | Seevi Nyed, Tyrena | a pie is gone | no revenge, whether he says so at once or after he has found the thief |
| baz nitches | Menchi, Trade Outpost | 20 baz nitches of Dathomir | |
| falumpasets | Braganta, Keren | 20 falumpasets of Naboo | |
| sludge panthers | Luha Kellaro, Dearic | 20 sludge panthers of Talus, of any kind | |
| musician | Grizzlo, Kor Vella | Marco Vahn in Mos Eisley, then Vixur Webb on Lok | to give him the ring |
| Pannaqa | Aurilia | the science outpost, then Shendo at the trade outpost | to take the part himself |
| soldier | Torin Gundo, Narmle | thugs with a disk | to bring it, whatever is on it |
| politician | Kaul Dysen, Restuss | a bloodseeker mite | |
| the sister | Erim Thelcar, Nashal | her brother's blaster | to bring it, whatever she says |
| the mother | Sola Nosconda, Mos Espa | Evif Sulp in Mos Entha | to ask what the spice is for before he gives it to her |
| surveyor | Par Doiae, Doaba Guerfel | a sharnaff bull | |
| the ring | Keicho, Bestine | whoever has taken his ring | to fight for it |
| lightsaber | | to craft one, then to tune a crystal with a colour | in this order |

**Ours:** the towns, but for Aurilia, Mos Eisley and Lok, which the texts name; the places out in the wild (500 to 1,100 m from whoever sends him, further where there is
no ground); how strong the enemies are (as our creatures of level 20 to 32); that a lie about the artist's assistant passes. Dathomir had no baz nitches here: migration
369 gives it two kinds, as strong as a purbole youth of the same planet.

**In the server:** `data/script/jedi/trials.cs` and `trial_rules.cs`. How far he is is one quest, `padawan_trials`: its step is number x 100 + failures x 10 + part
(0 has to meditate, 1 has been told, 2 at work, 3 knows, 4 has it, 5 has killed whom he shouldn't). The order isn't kept: it comes from the character's number and how
often he has begun. The robe is the reward of step 9000, so it is given once. What he finds in the wild is his own scene: it goes when he leaves, and is there again
when he is back. The conversations: `tools/reference/trial_talks.py`, the migration: `trials_sql.py`.

## The disciplines

Five trees of the client's skills: `force_discipline_light_saber`, `_powers`, `_healing`, `_enhancements` and `_defender`. A novice box costs 8 skill points and 20,000 of
the experience `jedi_general`, the four levels of each branch 8, 6, 4 and 2 points and 200,000, 400,000, 800,000 and 1,600,000, the master 1 point and 3,200,000. How
much he can have at once rises with them, from 300,000 to 4,000,000. All of it is the client's; so are the commands and modifiers of each box.

- **Points** are the 250 everybody has. The six branches stay (24 points), other professions have to go when the points are needed: the client's mail says so.
- **Titles** can't be given up, and as long as somebody is a Jedi neither can the last six complete branches of the Force (client: `revoke_force_title`,
  `revoke_force_sensitive`). A Jedi teaches nobody.
- **What others stand on** can't be given up either: not a box while he has the one after it, not a novice box while he has anything of its tree.
- **Trainers.** Every Jedi has one of his own somewhere in the galaxy, whom `/findMyTrainer` finds with a waypoint (client: `jedi_spam`, `trainer_*`; guides). He is one of
  the 146 trainers of the six basic professions who stand outdoors, drawn from the character's number (which trainers: ours); to everybody else he teaches his profession.
  He speaks the client's `conversation/jedi_trainer` and has a list of what can be learned.
- **Experience** comes only from kills with a lightsaber: 21% of what the creature gives (reconstructed from eight reports of December 2004 to March 2005, 20 to 23%), and
  never beyond what he can have. The powers earn none, and the lightsabers' three weapon experiences of 2003 are no longer given.

| Death, when he is cloned (guides) | |
|---|---|
| an initiate | 4,500 |
| a padawan without a discipline | 5,000 |
| with a novice box | 15,000 |
| of level 1, 2, 3, 4 | 30,000, 50,000, 100,000, 200,000 |

Not when a doctor or a friend revives him, nor in space, after a duel or a death that costs nothing else (the last two: ours). The debt can go to 10,000,000 under zero.
Skills aren't lost. In the server: `data/script/jedi/masters.cs`, `SkillManager`, `common::CloneLoss`.

## The Force

**The pool** is as large as `jedi_force_power_max` and comes back by `jedi_force_power_regen` points in ten seconds, in ticks of five: a novice's every few seconds, a
master's more often. A robe of the Jedi adds ten while he wears a lightsaber as well. Nothing comes back while he is incapacitated or dead. It is kept when he leaves.

- **Meditation of the Force** (`/forceMeditate`): three times as fast, not in a fight; whatever he does ends it.
- **A holocron** fills it once in 23 hours (`holocron_seconds` in `jedi_settings`), and is gone.
- **Channel Force** turns 200 to 300 points of each pool into as many of the Force, **Transfer Force** gives 200 to another Jedi, **Drain Force** takes 100.
- **Armor:** whoever wears a piece of it can use neither powers nor the special moves of a lightsaber (client: `not_with_armor`).

**Attacks** reach 32 m and are met only by `force_defense`, not by dodging or blocking, toughness or armor. Ours, after a proposal on the wiki: the chance is 75% + a
quarter of the power's accuracy - half of the target's `force_defense`, at least 5%. Against players they do a quarter (ours), but for Force Choke.

| Power | Damage | Besides |
|---|---|---|
| Force Lightning 1, 2 | 1,200-2,400 (reconstructed), 2,400-4,800 | single or cone; 2 stuns, its cone dizzies: half the time, 30 s (ours) |
| Mind Blast 1, 2 | 600-1,200 to the mind | stun and dizzy, 30 s; 2 is a cone |
| Force Throw 1, 2 | 600-1,200 (reconstructed) | stun, 30 s; 2 is a cone |
| Force Choke | five times 200-390 to the health, every 5 s | always lands; 1.25 times kneeling, 1.5 lying; shields help |
| Force Knockdown 1, 2, 3 | | single, cone, 32 m around; nobody twice within 30 s |
| Force Intimidate 1, 2 | | 60 s in a cone, 90 s within 16 m |
| Force Weaken 1, 2 | | up to 500 and 600 less of all nine for 90 s and two minutes, in six steps; then it comes back |

**On himself**

| Power | What | How long |
|---|---|---|
| Force Armor 1, 2 | 25, 45% less of blows, shots and lightsabers; half and three tenths of what it holds off cost Force | 15, 30 min |
| Force Shield 1, 2 | the same against powers | 15, 30 min |
| Force Feedback 1, 2 | 65, 95% of a power's damage goes back | 30, 60 s |
| Force Absorb 1, 2 | 15, 25% of what an attack has cost comes to him | 30, 60 s |
| Force Speed 1, 2 | attacks 15, 25% faster, multiplied with the skill's | 3, 6 min |
| Force Run 1, 2, 3 | half, once, one and a half times faster (ours); with 2 and 3 his own lightsaber and powers do 95% less | 2 min |
| Resist Bleeding, Disease, Poison, States | 25 | 15 min |
| Avoid Incapacitation | pools don't fall under 1 | 30 s |
| Regain Consciousness | he stands up where he died, groggy for a minute; for half an hour the Force comes back half as fast; 50,000 experience | |

**Healing** costs as much of its price as it heals of its full amount: a pool 500 and 1,500 on himself, all pools of others 250 and 750, wounds 250 and 500 (others 100
and 200), battle fatigue 150 and 300 (60 and 120), each state, poison, disease and bleeding by 200 points (ours), and Total Heal: all of his own, of others 1,000 of each
pool, 250 wounds, 200 fatigue and the states.

**Animals and those who are led by others:** Animal Calm ends a creature's anger, Animal Scare lets it run for 20 s, Animal Attack sets it on whom the Jedi is
fighting. The Jedi Mind Trick sends a pet back into its device, and a wild one of its kind stands there. It works 95 - half the level times in a hundred, between 10 and 90 (ours).

The costs are the client's base data's. Four seconds pass after an attack or a healing (wiki), one and a half after what he does to himself (base data).

**In the server:** table `force_powers` (migration 370, `tools/reference/force_sql.py`), `ForceManager`, `OCForceHandlers`, the rules in `src/Common/ForceRules.h` and
`src/Scripting/Combat`; the event `force_used` for whoever wants to know. `characters.jedistate` (0, 1 with the trials, 2 as a padawan) goes to the client in the player's
object: without a 2 it knows none of the Jedi's commands.

## Lightsabers

**Made** by an initiate at a Jedi's own toolkit from the client's drafts: the training saber, then one-handed, two-handed and double-bladed ones of four generations. The
Village's best crafters have such a toolkit as their prize, and it remembers how often it can still bring about an amazing success; an artisan can craft one.

**Crystals.** Room is for one in the training saber and for 2, 3, 4 and 5 in the generations 1 to 4 (client). The saber's menu opens it, while it is not worn. Only its
maker can, only crystals tuned to him go in, and only one with a colour: without that the saber can't be used. Its colour is the blade's.

- **Tuning:** the crystal's own menu, once; then nobody else can use it. A power crystal turns out what it is, and costs 75 of the Force (ours).
- **Power crystals and krayt dragon pearls** have seven qualities. A flawless one has up to 50 damage, 0.6 s speed, 4 wounds, 9 less of each attack's cost and of the
  Force (guides). Ours: each quality has a seventh of that, half of the values are there, at least two, and a condition of 700 to 1,400.
- **Where from:** Force sensitives, Nightsisters, the Singing Mountain Clan, the tribes of Dathomir, Endor and Tatooine, and rarer ones of the guide's list; pearls from
  krayt dragons. How often is ours: 3, 15 and 15 in a hundred. The coloured crystals of the Village are the other nineteen colours, 12 to 30.

**Used:** `lightsaber` damage meets only the resistance against it, and Force Armor. A saber's Force cost is taken at each blow. `saber_block` holds off whole shots, at
most 90 in a hundred, half of that when intimidated or stunned (ours). `lightsaber_toughness` and `jedi_toughness` count as in `docs/COMBAT.md`.

**38 moves** (guide: damage, Force, pool and states): only with the right kind of saber, throws within 32 m. States 60 times in a hundred for 30 s, areas of 10 m,
bleeding of a fifth for a minute: ours; so is the Force of Flurry, Dervish, Frenzy and Phantom, which the guide has with a question mark.

| | Damage | Force x | Besides |
|---|---|---|---|
| Hit 1, 2, 3 (each saber) | 1.5, 2, 2.5 | 1, 2, 3 | one-handed blinds, double-bladed stuns from 2 on |
| Head, Body, Leg Hit 1, 2, 3 | 1.25, 1.75, 2.25 | 1.5, 2, 2.5 | mind, health, action |
| Combo Hit, Sweep, Spin Attack 1, 2, 3 | 1.5 (Sweep 1.25), 2.5, 3 | 1.5, 2.5, 3.5 | three parts of the body; down; the spin all around |
| Flurry, Frenzy, Dervish; Flurry 2, Phantom, Dervish 2 | 3.5; 4.5 | 3 | stun, blind, dizzy; around, Phantom and Dervish 2 in a cone |
| Saber Slash 1, 2 | 1, 2.5 | 1, 2 | down, bleeding |
| Saber Throw 1, 2, 3 | 1.5, 2, 2 | 1.5, 2.5, 3 | from 2 on they fall; 3 is a cone |

**In the server:** `src/ZoneServer/Lightsaber.cpp`, `data/script/jedi/sabers.cs`, migration 371 (`tools/reference/sabers_sql.py`). In the database a crystal's parent is
the saber; for the client it lies in an inventory object inside the saber (the saber's id with bit 61 set, link 4), which is only made while somebody looks into it.

## The other character

A Jedi's account may have one more character in the same galaxy (guides: "the second slot is tied to the Jedi"). `sf_CharactersAllowed` (migration 372) says how many: the
account's own number, and one more while one of its characters there is a padawan. Login, the character list and the creation all ask it. The creation does so with the
account's row locked, so that two requests at once don't make two; before, nothing on the server counted. Whoever deletes his Jedi keeps his characters but can't make
another. 0 in the account means as many as he wants. The client of Publish 14 needs nothing: it gets the number at login and offers "create" while there is room.

## Seen as a Jedi

Whoever shows that he is a Jedi becomes visible, and from a certain point on he stands at the bounty hunters' terminals.

- **What does it** (update notes, 2 October 2004; the game's help of April 2005): to equip a lightsaber, to begin a fight with one, to use a power that costs Force. Not a robe,
  and not a lightsaber that is only held: nobody of the time knew, and the help names these three.
- **Who counts:** every player and every NPC that isn't an animal, within 32 m, also those of his own group. Whoever is of the other side of the civil war counts fully, his own side
  a quarter, everybody else half; to a Jedi of no side all are the latter.
- **It fades** to nothing within three weeks (notes, 21 September 2004), and at once when a bounty hunter with a mission on him kills him; no other death does it.

**Ours:** nobody has written numbers down, only "a little at a time in front of a few", "in front of a lot of people (like in a starport) and you will almost immediately appear".
Here it goes up to 1,000; a lightsaber equipped or a fight begun is 10, a power 2, each times whoever sees it, and from 250 on he is at the terminals. They are settings.

In the server: `VisibilityManager`, `common/VisibilityRules.h`, table `jedi_visibility`; the event `jedi_seen` tells scripts of each.

## Hunted

A Jedi is a mark like the others of a "hard" bounty (`docs/BOUNTY_HUNTER.md`), with an informant of the third tier and the same droids. The difference is who he is.

- **At the terminals** he stands with his name, as often as he is visible ("proportional to visibility", a player's guess), while he is in the game (ours). Only hunters who have
  Investigation III see him (a player's list of February 2005; `jedi_boxes`, 5 would be masters only), and never himself, nor those of his account.
- **Five hunters** can be after him at once.
- **The pay** is 1,000 for each skill point he has in the disciplines and the branches of the Force, 25,000 at least and 250,000 at most (Publish 10.3). A Jedi of the ranks is worth 50,000
  at least; that each rank adds 50,000 is reconstructed from "the cap payout appears to be over 750,000". For three days after a hunter has killed him he is worth the least.
- **The droids** know his place to within 20 seconds ("less than 30 seconds out of date", 14 July 2004). When he isn't in the game: "Your target is not online."
- **Who may attack whom:** the hunter him, from the mission on. He the hunter as soon as the hunter has attacked, and then for five minutes after the last blow (ours). **Nobody else:** no
  group, no guild, no side is drawn into it. The sources tell of groups that were, as of a bug.
- **While they fight** nobody else can heal either of them or help in another way (wiki).
- **He dies by the hunter's hand:** the hunter has his pay and the experience; the Jedi loses twice the pay as experience, 50,000 to 500,000, besides what cloning costs him; his visibility
  is gone, and the missions of the others have failed.
- **The hunter dies by his:** the hunter's mission has failed; all others go on (wiki; a guide of January 2005 has it that all fail). To bring somebody down isn't enough; a death counts, by a death blow or a third fall.
- Neither counts in a duel. If somebody else kills one of the two, nothing changes.
- **Logging off** ends nothing: the mission waits, for as long as he is known. When he isn't at the terminals any more, it still goes on.

In the server: `BountyManager`, with `character_bounties.target_player`; `Feuds` says which two players may fight besides duel, civil war and guilds.

## The trials of a knight

Who has two complete branches in the disciplines, and at least 230 skill points in them and the branches of the Force (guide, January 2005; the 20 left are for whatever he wants),
hears of the councils: a window with the planet of a shrine. There, at one certain shrine, he kneels, meditates and says that he wants to. Thirteen trials follow, in this order; for each
next one he has to go to a shrine on another planet. At any shrine he hears what to do, and how many he has.

| | Whom | Where they are here |
|---|---|---|
| 1 | 19 Tusken Raiders | Tatooine: Fort Tusken and their camps; only those called "Tusken Raider" |
| 2 | 8 ancient bull rancors | Dathomir, lairs |
| 3 | 8 stintaril prowlers | Yavin IV, lairs (new) |
| 4 | 3 blurrg raptors | Endor, lairs (new) |
| 5 | 3 enraged kimogilas | Lok, lairs |
| 6 | 2 peko peko albatrosses | Naboo, lairs (new) |
| 7 | 2 graul marauders | Dantooine, lairs (new) |
| | **the choice:** light or dark | at the shrine; not by a member of the other side of the civil war. Who belongs to none joins at the end (ours; the guide has him join here) |
| 8 | 47 Stormtrooper Commandos, or Rebel Commandos | the hilltop bunker of Bestine and the hills of the Emperor's Retreat; the mining outpost of Yavin IV and the abandoned base of Dantooine |
| 9 | 22 generals, high generals and surface marshals of the other side | the base near Bela Vistal and the Lake Retreat; the Rebel hideout in the west of Corellia (ours) |
| 10 | 4 elite novatrooper commanders, or Rebel rear admirals | the Corellian Corvette that the Empire has taken, or the Rebels' own (`docs/CORVETTE.md`): two on each ship, in the second cabin of the upper deck and in the port side quarters. Only members of the other side get there |
| | a Death Watch overlord, super battle droids | the client has texts for them, the guide doesn't name them |
| 11 | an acklay | Yavin IV, the Geonosian laboratory |
| 12 | a Nightsister elder | Dathomir, their stronghold |
| 13 | Kiin'Dray | Dathomir, the Nightspider cave |
| 14 | a giant canyon krayt dragon | Tatooine, always the last |

Those who stand somewhere are in the table `knight_foes`, with their number and how soon there are others (commandos 5 minutes, officers 15, the elder an hour: ours; the two in the caves two
hours). Whoever has hurt one when it dies has part in the kill (reconstructed). Who no longer meets the conditions is warned, and out when he completes a trial like that.

**At the end** he is a Knight: the title (`force_title_jedi_rank_03`), the lowest rank of his council, its robe, and a waypoint to the enclave. From then on he belongs to the Special
Forces of the Rebellion or the Empire, for as long as he is in the council: he can't become covert, go on leave or resign, and a cloning facility doesn't change it.

## The enclaves

Both are on Yavin IV and in the client's world: the light one at -5514 4912, the dark one at 5070 310.

- **Who gets in:** its own members. "A strange force repels you and keeps you from entering", and pets go back into the datapad.
- **The rooms:** in the light enclave there is one for each of the five tiers, and the client's furniture says so: 40, 27, 16, 11 seats and a throne, as many as there are places in the
  ranks of each. Members of the tier and of higher ones may enter. In the dark one the chamber with its eleven chairs is the Council's; the four other rooms are everybody's (ours).
- **Two terminals** stand in the lobby and in the foyer: for the votes, and for the challenges. A trainer of the council teaches the disciplines to every member (client:
  `jedi_trainer_light`, `jedi_trainer_dark`). Two sentinels guard each door, as strong as the wiki has them (over a million points): nobody of the other side gets by.

## The ranks

Eleven above the lowest, with places for a few: ranks 1 to 4 ten each, 5 to 7 nine, 8 and 9 eight, the Council eleven, its Leader one (client). Tiers: 1-4, 5-7, 8 and 9, the Council, its
Leader.

| Rank | Light, dark | Costs | A day | Robe, title |
|---|---|---|---|---|
| 0 | Rank Member | | 0 | the first |
| 1-4 | Sentinel, Enforcer | 10,000 20,000 30,000 40,000 | 100 x rank | the second |
| 5-7 | Consular, Templar | 60,000 80,000 100,000 | | the third |
| 8, 9 | Arbiter, Oppressor | 150,000 200,000 | | the fourth |
| 10 | The Council | 300,000 | | the fifth |
| 11 | Council Leader | 500,000 | | |

- **Rank experience** comes from killing members of the other council, and bounty hunters who have a mission on him. Not in a duel, and the same one counts again only when three days have passed
  without another kill, or twenty others came after him. About 750 for two of the lowest rank, never more than 5,000 (February 2005); **ours:** 250 more for each rank of the dead, a tenth more or
  less for each rank between the two, shared by damage. The dead one loses as much, also when somebody else has killed him.
- **What a rank costs is gone** when he takes it (its costs all together were called what one needs for the top).
- **Duty:** 100 x rank each day (after November 2004). Who falls below zero is demoted and stands at zero.
- **Jedi Guardian and Jedi Master** are titles for the fifth and the eighth rank (the latter: guide; the former: ours). They stay, like the Knight's, whatever becomes of the rank.
- **Leaving:** who gives up the lowest rank leaves the council, after a warning, and has to go through the trials again. While he is in it he can't give up what he needed for the trials.

**What the ranks do** (skills: `force_control_*`, `_manipulation_*`, `_power_*`): "increases the strength of any healing or enhancement", "the efficiency of any Force ability", "the strength of
any offensive Force attack". Players of 2005 took them for percent, and tested that little of it worked. **Ours:** power is that many percent more damage, control that many percent more healing
and a longer life of what he does to himself, manipulation makes everything cheaper: cost / (1 + manipulation / 100).

### Votes

1. **A place is free:** it can be petitioned for at the voting terminal by who has the rank below and the experience. From the first petition on (ours) it is open for a day.
2. **Voting,** a day: everybody in the tier that the place belongs to, but not who petitions. The votes of the rank itself count double. For the Leader the Council votes. Who has a vote and doesn't
   use it loses 100 x rank experience (client: "you have missed a vote"; how much is ours).
3. **Acceptance,** a day: whoever has the most votes, as many as there are places; ties are drawn. He accepts at the terminal. Without a free place he waits for the next one.

In the dark council those who petition for the same rank can attack each other while it is voted on. Who is killed by a rival is out, and his votes go to the killer.

**Demoting:** who is two tiers higher, and the Leader everybody, once a day, for 1,000 x the rank of the demoted (ours: how often, how much).

### Challenges

**Light: no confidence.** At least of the first rank one can call for a vote against somebody of the next rank, for 1,000 x that rank, once a week. All up to that rank vote for a day; with two thirds for
it he is demoted by one.

**Dark: the arena.** Everybody from the first rank on can challenge the next rank, if it has no free place and he has the experience. Each of its members can accept within the hour, at the terminal. Both are
then taken into the arena, and it is to the death. Who dies, leaves, or isn't there when it is accepted has lost: the challenger takes the place and the other goes down one, or the challenger loses experience.
Every 30 hours it is counted whether a rank has met half of its challenges; if not it loses a point, and at -8 all of the rank are demoted to the lowest. For the last six of the thirty hours the arena is closed (ours).

In the server: `data/script/jedi/knights.cs`, `knight_rules.cs`, `councils.cs`, `enclaves.cs`, `rank_rules.cs`; migrations 375 (`tools/reference/knights_sql.py`) and 376 (`councils_sql.py`); all times
and amounts are in `jedi_settings` (`council_*`, `knight_*`). All that has a term is done by the zone of Yavin IV, where the enclaves are; what somebody elsewhere, or offline,
gains or loses lies in `force_rank_dues` until he is there ("this loss may not take effect until your next login").

## For tests

- `UPDATE jedi_settings SET value = 60 WHERE name = 'holocron_seconds';`: another holocron after a minute.
- Hunted: `UPDATE jedi_visibility SET value = 1000, value_at = UNIX_TIMESTAMP() WHERE character_id = ...` while he is logged off. The hunter needs another account.
- Votes within minutes: `UPDATE jedi_settings SET value = 60 WHERE name IN ('council_petition_seconds', 'council_vote_seconds');` (read once a minute).
- A knight without the trials: a row in `council_members` (side 1 or 2, `rank`), the skill `force_title_jedi_rank_03`, logged off; the ranks' skills, side and robe's terminal follow.
- A Jedi without the Village: the skills `force_title_jedi_novice` and `_rank_01`, `_rank_02`, `jedistate` = 2 and `padawan_trials` as done, logged off. The mail, the robe
  and the message come only with the real end of the trials.
- The next trial of the order: step (number x 100) of `padawan_trials` in `character_quests`, logged off.
- `force_rules_unittest.cc`, `visibility_rules_unittest.cc`, `combat_rules_unittest.cc` and `village_unittest.cc` test the rules, `mmoserverdb/tests/jedi_test.py` and `council_test.py` the database.

## Not here

- The shrines that the enclaves may have had, and what else the client has texts for but no source tells of: vendettas, banishing, the purge of the council.
- `/showPvPRating`: the rating of players who fight each other has nothing to do with Jedi alone, and isn't there.
- Rank experience for what a Force power has done while the target was somebody else's: it is shared by damage, whoever did it with what.
- Crystals don't wear out in use, and a smuggler's slicing hasn't been tried on a lightsaber.
- Experience of the group's bonus doesn't count for the Jedi's.
- Lightsabers of the fifth generation (Publish 15 and later); their drafts stay closed.
- The red crystal is what every power crystal looks like: the client has no other model for them.
