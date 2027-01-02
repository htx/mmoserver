# The longer stories

Borvo the Hutt's jobs and Huff Darklighter's after them, at whose end the skull of a Krayt dragon stands, and the Zicx bug bomb. Both were in the game from 2003 on.

The jobs are done by the same script as everybody else's (`data/script/quests/jobs.cs`, `docs/GIVERS.md`), the bomb and the Sarlacc by `data/script/quests/zicx/bomb.cs`; migration 404, written by
`tools/reference/long_quests_sql.py` (edit that, not the migration), has who they are, what they say, want and pay.

## Sources

- The client (Publish 14): every line (`epic_quest/krayt_skull`, `epic_quest/zicx_bug_bomb`, `spawning/static_npc/tato_zicx_*`), the things (`item_n`), the Sarlacc of the world and its words (`mob/sarlacc`).
- The game's wiki: "Borvo the Hutt quest" and the same before the Combat Upgrade, "Darklighter's Estate quest", "Zicx Bug Bomb quest": the order, the places, whom one meets, the pay.
- The swganh wiki's listing of quest rewards.

## Borvo and Huff

| Who | Where | Job | Pay |
|---|---|---|---|
| Borvo's guard | Moenia's cantina, before Borvo's room | bring wounded Dagorel home; kill Frangee, who was an undercover policeman | 100 credits; Frangee's CorSec badge |
| Thale Dustrunner, CorSec's captain, who wants to see the badge | the capitol of Coronet (-210 -4580) | "meet" the witness Aldalad; take the evidence from Detective Maerzen | Borvo's money |
| Borvo the Hutt, who wants his money | Moenia's cantina (4875 -4591) | the Imperials who are after one; his old partner, and the keepsakes that he gave him | 100 credits; an old Tusken rifle |
| Huff's guard, who wants to see the rifle | the Darklighters' estate on Tatooine (-693 -6732) | documents for a friend: a test | |
| Huff Darklighter, who gets the rifle | in the house (-698 -6749) | his niece; the slaver | 500 credits; the polished skull of a Krayt dragon |

Each is talked to after all before him are through. It can be done once.

## The Zicx bug bomb

1. **Goru Rainstealer** in Narmle (Rori -5431 -2242) can make it. He gives his calling card.
2. **Jowir Ar'Lensa** in Wayfar (Tatooine -5249 -6551) takes the card and wants his spice back from Valarian's thieves: a jar of Zicx bugs, 100 credits.
3. **Palu Zerk** on the other side of Wayfar wants her sister back: a suit that keeps the Sarlacc's poison off, 100 credits. One can do without.
4. **The Sarlacc** in the Great Pit of Carkoon: "Extract Bile". Not every try brings enough; without the suit one is sick for half a minute.
5. Back to Goru: he takes what one has with him. A minute later the bomb is ready.

## How it works

- `quest_giver_wants`: what one has to have with him before a giver talks about his first job, and whether he keeps it. Until then he says what he says to everybody who comes too early.
- A series whose givers are on several planets: `quest_givers.planet_id`, `building_id`, `x`, `y`, `z`, `home_name` of each.

## Reconstructed, or our own choice

How strong those are whom one meets; how many there are with them, except at Jowir's and Palu's; what the guard pays for Dagorel; where exactly Huff and the guards stand; how long the poison lasts and that every second try brings enough.
Borvo's rifle has the values of every other Tusken rifle: nobody wrote down others.

## Not there

- **The other two guards** (`borvo_guard2` wants an antique bowl from CorSec's stores, `dl_guard` and `dl_guard2` only want the rifle): another, shorter way to Borvo and to Huff. The client has no bowl, and no report of the time tells of it.
- **Kwi'n**, who wants to resign as a mercenary and has a broken disruptor cannon (`epic_quest/disruptor/kwin`): nobody wrote down where he stands, nor who his love is.
