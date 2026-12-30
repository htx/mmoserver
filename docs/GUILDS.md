# Guilds

Player associations ("PAs", "guilds"): founded, led and dissolved at the Guild Management Terminal of a guild hall. Since Dec 2026 (KNOWN_ISSUES #282). The words, and with
them most of the rules, are the client's (`string/en/guild.stf`, `guildmail.stf`, `base_player.stf`); the succession of leaders is from the update notes of 24 March and
8 April 2005 on the swganh wiki, guild wars from the SWG wiki's page "Guild Wars". *Reconstructed* means it follows from sources that don't say it outright, *ours* that none says
anything.

## What players can do

- **Found one:** in a guild hall of one's own, by its terminal ("PA hall ownership is a requirement to be guild leader"). A name of 1 to 25 characters and an abbreviation of 1 to 5, neither
  taken, in upper or lower case. Letters, digits and the signs that guilds had (`- K -`, `'Sydi`); no word of `name_profane`; not just a name of `name_reserved` or a side of the war
  (which words exactly: ours).
- **Sponsor somebody** who stands within 16 m in the same building (reconstructed) and in no guild. He is asked; a yes cancels an older sponsorship. Then somebody with the right for it accepts or declines him.
  500 members at most (ours: the client only says "full"; the list shows 250).
- **Members:** the list with titles; by right set a title (25 characters, empty takes it away), remove somebody, and for the leader the permissions. The leader can't be removed. `/guildremove` is leaving,
  `/guildstatus` tells about oneself or whom one has targeted.
- **Permissions:** mail, sponsor, title, accept, kick, war, change name, disband. The leader has all of them and alone gives them (reconstructed). New members have none (ours).
- **Another name** takes effect seven days later, unless somebody else has it by then.
- **Chat:** the room `SWG.<galaxy>.guild.<id>.GuildChat`, on every planet, also by `/guild` and `/guildsay`. Nobody else can enter it, speak in it or be put out of it by others.
- **Mails** in the guild's name about who is sponsored, accepted, declined, removed, has left, about names, leaders, elections and the end. Those about sponsorships go to who can accept (reconstructed),
  the others to all. A mail to **`guild`** goes to every member, for who has the permission "Mail" (reconstructed: the client says that only for `group`).
- **Lists of houses:** `guild:ABC` on the Entry or Ban list means everybody in that guild (update notes of 29 March 2005). Not on the others.

### Halls

A hall is that of its owner's guild; if they leave it, the guild goes on using the hall until its owner is in another one (reconstructed). Any number of halls. A guild without a hall
lives on; its owner places a new one. Handing a hall over with `/transferStructure` counts at once.

### Leaders

- **Handing over:** "Transfer PA Leadership", by name, to a member by the terminal who agrees. The hall goes along if it was the leader's: five lots have to be free. The old leader becomes a member without permissions.
- **Elections:** opened, closed and begun anew by the leader; by themselves when he hasn't logged in for 28 days ("one month", seen at the weekly check) or has left (reconstructed). Every member can register, vote and change
  the vote, or abstain. After exactly two weeks the most votes win. The leader stays if nobody has more; among others who has been a member longest wins (reconstructed). Without a leader and without a candidate it begins anew.
- **The hall of a leader who was voted out:** until the new leader takes it over, with five free lots, the terminal is closed for everybody (reconstructed from "need_accept_hall" and "terminal_locked").
- **The hall of an owner who hasn't logged in for 28 days** can be taken over by the leader.

### The weekly check

Seven days after it was founded, and every seven days: a guild with fewer than five members is disbanded, and the leader's last login is looked at. **Five is reconstructed; a server with few players sets it to 1:** `Guild_Min_Members` in
`config_server` (read at every check). Characters that are deleted leave their guild within a minute.

## Wars

"Guild Enemies" lists them: `=` both have declared war, `>` only we, `<` only they. Who has the permission declares war by name or abbreviation, or ends it. While both have declared, their members can attack each other on every planet, without a
duel or sides, and see each other's names in red; also their droids. It ends as soon as one takes it back or somebody leaves the guild. In space it changes nothing: no source says that it did (SPACE.md, "Players against players").

## How it works

- **The ChatServer decides** (`ChatServer/GuildManager`): one thing after the other, whichever planet the players are on. It writes the database, reads the guild again, puts who belongs there into the room and tells the zones. Rules without a server around
  them: `Common/GuildRules.h`. Every minute it looks for names, elections and checks that are due, deleted characters, destroyed halls and guilds changed by hand in the database (**add one to `version`**).
- **The zones** (`ZoneServer/GuildManager`) keep a copy: for the names, the sheet, the community search, who may attack whom, and the terminal's menus and windows. They know who stands where and ask; the ChatServer looks at the rights again. A zone that has missed a change sees it by the
  version within a minute.
- **Tables** (migration 348): `guilds`, `guild_members` (one guild a character), `guild_sponsored`, `guild_enemies`, `guild_halls`. Times are seconds since 1970.

| Between servers | |
|---|---|
| `0x2A9E81B2` zone to chat, for the player who acts | uint8 what (`GuildRequest`), uint64 who, uint32 number, two ascii texts |
| `0x7A0FE237` chat to every zone | uint32 guild: read it again |
| `0xF731BE0B` zone to chat | unicode text for the guild's room |

The ConnectionServer drops all three when they come from a client.

### What clients get

| | |
|---|---|
| Guild object | `object/guild/shared_guild_object.iff` (`0x7D40E2E6`), before the character in every new scene. `GILD` 3 field 4: a set of texts `id:ABC`; its changes with each guild. `GILD` 6: a number |
| `CREO` 6 field 8 | int32 the guild, 0 none |
| `SHIP` 6 field 22 | int32 the pilot's guild |
| `0x81EB4EF7`, answered by `0x32263F20` | uint64 character; uint64 character, ascii the guild's name, ascii his title in it |
| Community search (`0x1E7`) | the abbreviation |
| The room | a `ChatRoomList` with that room alone, then `ChatOnEnteredRoom`. The Publish 14 client takes it for the guild's only so, not after a `ChatOnCreateRoom` |

`/guild` comes as the command `0x79DEB176` with the text; what is typed in the client's GuildChat tab as a message to the room.

The terminal's menu: 185 found, 193 guild (186 information, 189 enemies, 192 name, 191 disband, 68 another leader, 75 take the hall), 194 members (187 list, 188 sponsored, 190 sponsor), 69 elections (70 open or close, 72 register or not, 73 vote,
74 standings, 71 anew). 68 to 75 are the client's free numbers; it has none for these.

## Left out

- The Pre-Publish 14 "allegiance" (its words are still in the client): the elections took its place (update notes of 24 March 2005).
- `/listGuilds`, for staff.
- Trial accounts, which couldn't lead a guild: this server has none.
- Player cities, which had their own chat and mails.

Tests: `guild_rules_unittest.cc`, `mmoserverdb/tests/guild_test.py` (on a database of its own); KNOWN_ISSUES #282 says what was tried with players.
