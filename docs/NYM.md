# Nym's theme park

Nym, captain of the Lok Revenants, his engineer Jinkins and his first mate Kole want four things that others on Lok have. One gets them from three places, one after the other, and Nym pays with his carbine.
It came with Publish 3 (8 October 2003) in place of four small jobs of Nym's.

`data/script/quests/nym/` does the work; migration 377, written by `tools/reference/nym_sql.py` (edit that, not the migration), has the rest: what they say (`nym_talks.py`), who lives in the three places
(`nym_places.csv`), the things, the quest `nym_theme_park` that keeps how far one is.

## Sources

- The client (Publish 14): every line of all seven people (`string/en/celebrity`: `nym`, `jinkins`, `kole`, `lok_engineer`, `lok_hacker`, `imperial_bribe`, `lok_gambler`), what is told when something is found, is full or is
  shut (`theme_park_nym/messages`), the things (`item_n`), the containers and the door's terminal, the four buildings with their rooms.
- Players' guides: "Nym Missions guide" (16 December 2003), "Get Your Own Nyms Slugger" (7 January 2004), "Nym's Themepark Guide Simplified" (2 September 2004), a badge guide (28 October 2004): the order, the places, the ways
  inside, how strong they are, the answers, the reward.
- The swganh wiki: the things and the reward, the two dungeons, publish notes. The game's wiki (later): where people and things are, to the metre; the hermit's looks.

## How it goes

| | Who | Where | What |
|---|---|---|---|
| 1 | Jinkins | beside Nym's table | The memory chip of an Imperial droid that the Sulfur Lake Pirates have: their cave, -3027 -681, always left, down to the last hall |
| 2 | Kole | in front of it | Gas out of the filter of the Imperial mine, 6467 3885: at the very bottom |
| 3 | Nym | behind it | The research and a grenade casing from the Imperial research facility, 902 -4193: a computer in the large laboratory to the left, a crate in the store below to the right |

- Each sends one off with a waypoint, and with a second one to somebody in the stronghold's cantina who knows more, for those who ask. The names of the waypoints are those of the guides; the client has none.
- **Choster**, the retired engineer, has built the pirates' door and tells what it asks about: the colour wheel, numbers, jokes.
- **Sergeant Moore** wants 50 credits, and 100 for each further answer; or 100 at once for the long version.
- **Cedric Foxx**, the informant, wants to play Desert Draw first, for 5, 10 or 50 credits a hand. After five wins he tells where to look in the laboratory. All cards are equally likely, so nobody gets rich.
- **Faulk**, a slicer, stands at the door to the pirates' last hall. Whoever knows the answers (orange, 720, "Sir!") opens it, for himself and for those of his group who are in the cave, until he leaves it. The client stops the others
  at the door; they are told why.
- The four containers give one thing each to everybody who hasn't one and hasn't delivered it yet, whether he has been sent or not. The things can be given away, as they could.
- Kole has nothing for anybody before Jinkins has his chip, and Nym nothing before Kole has his gas. What one has found before counts when one is asked for it. Nym takes his two things one after the other too.
- For both together there is **Nym's Slug-thrower Carbine** and the badge (`bdg_thm_park_nym_badge`), once for each character. Who has no room comes back for it. Nobody had credits or standing for it, though Nym promises to pay well.

Nobody's standing matters: players did it with -5000 with Nym. Killing the mercenaries counts as elsewhere (`docs/FACTIONS.md`).

## Who is there

| Place | Who | Health, action, mind |
|---|---|---|
| Pirates' cave | Sulfur Lake Pirates, armsmen, cutthroats, a lieutenant here and there; three veermok ("bridge trolls"); three prisoners at the end of the wrong way | 990-1,300; lieutenants to 2,200; veermok to 5,000 |
| Mine | enraged miners; four droidekas | 680-830; 3,500-4,300 |
| Laboratory | mercenaries of all ranks; a droideka right behind the door, three weaker ones; scientists, who do nothing; beasts in the room with the tanks; one who watches the crate and shoots at whoever opens it | the server's mercenaries; 9,500-10,500; 110-140 |

They come five to ten minutes after the zone's start, and again five minutes after their death.

## Reconstructed, or our own choice

- From the guides: 1,200 points and good resistances for the pirates, best against heat; 700 and 5 of a hundred for the miners; 10,000 for the droideka at the door; the watchman, dead with one hit. **Reconstructed** from it: their
  levels, damage and experience (those of the 2004 guide's people with as many points), the numbers of the resistances (25, heat 60), the weaker droidekas, who stands where and how many.
- Which answer follows on what: the client has the lines without their order.
- **Ours:** the order is asked for. In the original one could give Nym his two things without having spoken to the others, and get everything; his own lines say that Jinkins and Kole have to vouch first. The reward is once: the
  second carbine of the guides came from a mistake with the containers.
- Ours: that the door opens for the group; the beasts ("other, illegal experiments"); Cedric Foxx's place and looks (a player of 2003 names him and doesn't remember where he was; the third waypoint led to the cantina).

## Not here

- The four jobs that Nym had before October 2003 (`static_npc/lok/nym`: Blood Razors, Canyon Corsairs, a hijacked AT-AT).
- `need_passkey`: a pass key for the laboratory. The client has the line, but no such thing, and nobody wrote of it.
- The pilots' errand with the three fuel technicians (`conversation/nym_technician_1` to `_3`): it belongs to an Imperial pilot's quest.
