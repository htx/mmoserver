# Bounty hunters

Bounties on NPCs: the terminals, the informants, the droids that search, and the marks. Since Dec 2026 (KNOWN_ISSUES #297 to #299). The moves are in docs/COMBAT.md ("The bounty hunter's
moves"). Jedi as marks: "Players as marks" below, and `docs/JEDI.md`, "Hunted".

Numbers are in the tables `bounty_settings` and `bounty_levels` (migration 358), each with its source; *reconstructed* ones are ours. Zones read them when they start.

## How a bounty goes

1. **The terminal** ("Bounty Hunter Mission Terminal", 36 of them stand in towns and outposts). Others read "You are not authorized to use this terminal." One bounty at a time; other missions besides are no problem.
2. **The informant**, a SpyNet operative of the mission's tier. He says aloud what he has, in the client's words. For an easy one he gives the waypoint, for the others the "biological signature", without which no droid searches.
3. **The droids**, from Investigation I on: a probe droid says on which planet the mark is, seekers where it is now.
4. **The mark** hides when the hunter comes within 500 m, and can be seen from 108 m. Killing it brings the pay to the bank and 2% of it as experience.

| Boxes of Investigation | Tier, texts | The mark | Level | Pay |
|---|---|---|---|---|
| none | 1, `mission_bounty_neutral_easy` | on this planet, doesn't move | 8-16 | 3,000-8,000 |
| I | 2, `..._medium` | on any planet, doesn't move | 11-20 | 5,000-11,000 |
| II | 2 | on any planet, moves | 11-20 | 5,000-11,000 |
| III | 3, `..._hard` | the same | 20-30 | 9,000-17,000 |
| IV, Master | 3 | the same | 22-35 | 12,000-23,000 |

**Where between least and most** is said by the weapon in the hand and the pets that are out: with nothing in the hand they are the easiest, with the light lightning cannon or as a master of the weapon the
hardest. It is the client's combat level (5 to 25, `PlayerObject::updateCombatLevel`), and each pet's level more.

The offers have no place (the list says "Unknown"), as in the original.

## Informants

168 of them stand where a hunter's list of 15 October 2004 has them (115 for novices, 36 for Investigation I and II, 17 for the others), most outdoors, some in cantinas, the "Lucky Despot" and a cellar in Mos Taike.
Each is a townsperson (`persistent_npcs`) with the attribute `informant` = 1, 2 or 3; anybody else can be made one with that row.

- Whoever is no bounty hunter: "You're not a member of the Bounty Hunter guild. Go talk to someone who cares."
- Of another tier: "Go find a neophyte handler", "Go find a more experienced handler." What counts is the mission's tier, not the hunter's boxes, so whoever learns more while on an easy one can still finish it.
- He can be asked again.

## Droids

Droid engineers make both (`bounty_seeker_transmitter`, Intermediate Droid Blueprints; `bounty_probot_transmitter`, Expert). They are used from the inventory with the menu "Probe Droid Command".

**The Arakyd probe droid** ("Find Bounty Target"): only outdoors and outside of towns ("You must move to a different area to call down a probe droid from orbit"). It lands after 20 seconds, 10 to 64 m away, and waits 5 minutes for "Transmit
Biological Signature". Then it searches all planets and reports once: the planet, and a waypoint there. One at a time.

**The seeker** searches the planet one is on: "Find Bounty Target" gives one report, "Find and Track Target" (Investigation III) goes on.

| Mod | Boxes | Does |
|---|---|---|
| `droid_find_speed` 10, 50, 80, 80, 90 | I-IV, Master | the time until the first report of both: 7:00, 4:00, 2:00, 2:00, 1:30 |
| `droid_find_chance` 70, 120, 120, 120, 130 | I, II, Master | the risk that a mynock or a meteorite gets the droid: 53%, 20%, 20%, 20%, 13%; a well-made droid up to a fifth less |
| `droid_tracks` 4, 8, 12 | III, IV, Master | reports more by one seeker that goes on, 32 at most |
| `droid_track_chance` 50, 90, 100 | III, IV, Master | that it still has the mark at the next one. And how near to its waypoint the mark hides: within 275 m without the mod, 25 m with 100 |
| `droid_track_speed` 40, 70, 80 | III, IV, Master | the time between: 120, 70, 22 s |

Attachments and clothes with these mods count. What is under way goes on while the hunter travels or is logged off: the report comes when he is back in a zone. A seeker has "lost track" if he has left the planet.
What one sees is the client's: the capsule's landing (`probot_delivery`) and both droids' take off (their animations `sp_11` and `sp_03`).

## The mark

- **Its way** is a function of the time (`Common/BountyRules.h`), known to every zone, so nobody walks there: 5 to 12 minutes after the first report it is 2 km away at once, and goes on at 182 m a minute straight to one of the
  three nearest towns; on Lok, and mostly on Endor, into the wilderness. There it waits 5 to 10 minutes, then it is on another planet and has to be looked for anew.
- **When the hunter comes within 500 m** it stops for good, on clear ground near where it was (never in a lake, a house or on somebody's land). A seeker sent up then shows exactly where.
- **It appears** when he is within 108 m, as strong as said below, with one of five kinds of weapons, a name and looks of its own. It doesn't attack first. When it is attacked it says what the client has for it.
- **Only the hunter can attack it**, and his pets and droids. Who is in his group can as soon as it fights, as a FAQ of 2003 has it. For everybody else it is an ordinary person.
- **Whoever dies** can come back: the bounty goes on. If he leaves it alone for 10 minutes, logs out or leaves the planet, it stands there again when he is back, unhurt.
- **It is dead** however it dies (bleeding while he is at the cloning facility counts too): the pay goes to the bank, shared with the group members within 128 m as for every mission. The experience is his alone.
- **Giving up** (the datapad's menu) ends it. There is no time limit, and no other way to fail.

Tables: `character_bounties` (what is known about the mark), `bounty_places` (where marks are found and where they run to), `bounty_marks` (the templates, 24001 and on), `bounty_bodies` (who they look like). `tools/reference/bounty_sql.py`
writes the migration from its two lists.

## How strong they are

The mission's difficulty isn't the mark's level. Two hunters with Investigation I wrote down whom they met (Bounty Hunter 21 (Source)): one of "difficulty 17" had 9,064 health, 10,353 action and 8,698 mind, hit for about 300 and
gave 3,968 weapon experience; the other had 8,935, 9,920 and 9,767. Armed people of level 29 and 30 have that on the wiki, and level 29 gives 3,926. So a medium or hard mark is 12 levels above the number on the mission
(`mark_harder`; 0: the same). Nobody measured an easy one; "a little easier" is all that is said of them, and they are of the mission's level (reconstructed). The figures by level are the middle of the wiki's armed people
(`tools/reference/bounty_marks_sql.py`, migration 362).

## Players as marks

Jedi who have shown themselves too often stand on the same lists (migration 374; the rules and their sources: `docs/JEDI.md`, "Hunted"). `character_bounties.target_player` says whom the mission is on. What
differs from an NPC:

- **On the list** with his name, and the client's texts for Jedi (`mission_bounty_jedi`), for hunters with Investigation III, at most `jedi_offers` at once and `jedi_hunters` after each.
- **Where he is** the zones write down every ten seconds (`jedi_visibility`); the droids tell that place. No way of his own is reckoned, and he hides nowhere.
- **Only the two can fight each other.** In a group nobody else gets the right to it.
- **It is over** when one of the two dies by the other, or somebody else has had him.

## Not there

- The "Bounty Hunter Droid Vendor" terminal (probe droids for 1,000, seekers for 200 credits): the client has its texts and looks, but every guide says that droids came from droid engineers and the bazaar.
- What an informant for tier 3 has besides ("last tracked entering Corellian space"): in the client, but no player tells of it.
- Bounties by the Empire (`mission_bounty_imperial_*`): in the client; the wiki names the neutral ones for the terminals.
- "Some bounties do indeed give you gains or losses in faction ... it's totally random" (FAQ): no standing here.
- The uplink terminals of faction bases, 1,000 experience: there are no such bases to take.

## Where it is from

The swganh wiki: Bounty Hunter Missions, Bounty Mission Type I to III, Bounty Hunter Informants, Spynet Operative, Using Arakyd Probe Droids, Using Seeker Droids, the pages of the five skill modifiers, Bounty Hunter 1 to 25
(Source). A FAQ of 24 September 2003. The client: `mission/mission_generic`, `mission/mission_bounty_*`, its menu table and command table.

**The sources disagree:**

- Experience: 1% of the pay (2003) or 2% (2004). The later one is taken.
- "Find and Track" didn't use up a seeker until 2005; hunters and testers called that a bug. Here it does (`track_uses_up`).
- How near the mark is to the waypoint: by Droid Precision or by Tracking Effectiveness. The wiki's formula has the second.
- Droids that got slower with more skill: a bug of 2003, measured by many, repaired in 2004.
