# Known issues

Problems found while running the servers with a real client (pre-CU SWGANH
client; servers on an Ubuntu 26.04 VM with MariaDB 11.8, and on Windows 11
built with Visual Studio 2022). Kept here
because Issues are disabled on this fork; move them to GitHub Issues when
they are enabled.

Status: **open**, **fix needs testing** (fixed in code, not yet confirmed
with a client), or **fixed**.

---

## Connection and stability

### 235. With more than eight servers the next zones didn't start: "Too many connections" — fixed

Every server opened a connection to the database for each core of the machine (16 at most) and one more, whether it needed them or not:
17 each. MariaDB allows 151 unless told otherwise, so the ninth server died at its start; `DBMinThreads` did nothing.

Now a server opens `DBMinThreads` (4) and one, more only while queries wait (up to `DBMaxThreads`, 8), and gives them back after ten quiet seconds.
If the database has none left at a server's start, it tries again for two minutes and says so in its log; later it goes on with those it has.
All fifteen servers of a galaxy need about 75. Settings that exist already (`config/general.cfg`) keep their values: 8 and 16 there are fine, but 4 and 8 leave more room.

Tested with five servers and a database that allows 22 connections: the fifth waited and came up when there was room; it used nine while it loaded and five afterwards.

### 69. Two saves close together can land in the wrong order — fixed for scripts and the tutorial, open elsewhere

Seen Dec 2026: the tutorial went from step 7 to 8 at once, and the database
said 7 afterwards. The database has several worker threads, and a later job
can overtake an earlier one. Scripts' queries now run one after the other
(`src/Scripting/Db.cs`), and the tutorial's step only goes up. Other C++ code
that saves the same row twice in a moment (`executeAsyncSql`,
`executeSqlAsync`) can still be hit.

### 68. The tutorial's drum looked empty after the zone was restarted — fixed

Seen Dec 2026: a character created before the tutorial zone started opened the
drum with their first items and saw nothing in it, though the items were in the
database. What a zone loads with its containers at the start was never shown to
the player it belongs to: opening a container now shows what is already loaded
too. The drum also showed everybody's first items to everybody, who could take
each other's: things with a private owner are now only sent to their owner.
Checked live with two characters created before the start: each sees their own
three items.

### 70. Mail with umlauts was refused, and nobody heard of undeliverable mail — fixed

Seen Dec 2026: a mail's subject and text were cut down to single bytes and
handed to the database as such, which refuses anything but UTF-8: one "ö" and
the mail was gone. They are stored as UTF-8 now and read back the same way
(`BString::getUtf8`, `fromUtf8`). The notice for a mail that couldn't be
delivered (`ChatOnSendPersistentMessage`) was addressed to the ChatServer
itself instead of the sender's client. Characters outside Unicode's first
65536 (emoji) become "?", the tables are utf8mb3.

### 66. NPCs attack through walls (no line of sight) — fixed, indoors too; players the same since #94

Seen Dec 2026 at Bestine: a garrison dark trooper shot a player through a
building. The server knows no walls: a creature attacks whoever is within
its weapon's reach. Line of sight needs the buildings' collision meshes
(the client's .pob/.flr files, `data/navigation`), the same data as
pathfinding; it comes with that.

Stage 1, the terrain (Dec 2026, to test): a creature or NPC outdoors now
attacks only what the ground doesn't hide (`common::TerrainHides`, from the
heightmap: a sight line from 1.5 m above it to 1 m above the target,
sampled every metre, hidden where the ground rises 0.5 m above the line).
A hidden target is chased until it is seen, as near as 1.5 m. Inside
buildings, and against buildings, it still sees everything. To test: a
creature on the far side of a ridge or dune doesn't hit a player until it
comes over it.

Stage 2, the buildings' outer walls (Dec 2026, to test): a building's
object template names its portal layout (.pob), and a layout's first cell
(r0) is the outside, with a collision mesh of its walls and roof (210 of the
269 layouts in a Publish 14 client have one; the rest are caves, dungeons
and ships). `tools/client/building_layouts.py` writes which layout each
template uses to `data/navigation/building_layouts.txt`; the zone reads it
at start (`BuildingCollision`), loads a layout's walls the first time a
building of it is near a sight line, and a line through them is blocked.
`common::ReadPortalLayout` reads the layouts (tested on all 269). A
building's walls are put in the world as the server puts things in its
cells (the inverse of `Object::getWorldPosition`), so if a building's walls
turn out turned or mirrored in game, its cells' positions are wrong in the
same way and want the same fix. To test: a creature with a building between
it and the player doesn't attack until it comes round it. Still open: sight
inside and into buildings (the cells' walls), and creatures walking round
buildings, not through them (pathfinding).

Tested on the VM (Dec 2026): the list loads (336 templates) and the walls
of the buildings round a fight load (33 near Bestine), but a dark trooper
still shot through a wall by the capitol. Not settled which: the wall may
be the client's own scenery (its world snapshot's statics: Bestine's arches
and city walls aren't in the server's buildings), which nothing here knows
of, or a building whose walls are turned (the rotation above). Parked for
testers: target the wall (its Template), and the player's and the NPC's
positions.

Pathfinding, stage 1: walking round buildings (Dec 2026, to test; branch
`pathfinding`). A chasing creature whose straight way to its target crosses
a building's footprint goes round it instead of through it. A footprint is
the convex outline of the building's outer walls near the ground (their
lowest 3 m), from the same layouts, widened by 0.6 m; the creature walks to
the next corner of the shortest way round (the outline widened by another
0.6 m), worked out again at every step (`common::WayAround`,
`BuildingCollision::wayRound`). Not yet: a target standing within 0.6 m
of a wall (it is in the footprint, so the creature comes straight on),
courtyards (a convex outline fills them), and creatures going into
buildings. To test: run round a building with a creature after you; it
follows round the corners.

Tested on the VM: a creature followed round a guild hall, but an NPC still
shot through walls, and one stood inside a building the player couldn't
target: the client's own scenery. Most of a city's walls, pillars, archways
and the like come from the client's world snapshot (`snapshot/<planet>.ws`),
not the server's objects. `tools/client/scenery.py` reads each planet's
snapshot, the objects' templates (`appearanceFilename`) and their
appearances' collision shape (the second shape in a `.lod`'s or `.msh`'s
`APPR`: boxes, meshes, cylinders, groups; a `.cmp`'s parts), and writes
`data/navigation/scenery_<planet>.txt`; the zone reads its planet's at start.
Its pieces now block sight and, those 1 m tall or more, the way, as a
building does (4364 pieces on Tatooine from its city structures alone). The
snapshot's rotation is w, x, y, z: with it, the walls' ends meet pillars (a
median 1.1 m off, against 5 m turned the other ways). To test: no shots
through Bestine's walls; creatures go round them. A row of walls and
pillars is gone round one piece at a time, which may look hesitant.

Tested on the VM: the sight log shows Bestine's city walls and the capitol's
walls blocking shots, and archways letting them through their opening. But a
dark trooper whose post is in a recess of the capitol (-1131, -3612) ran
through the wall to the player: a convex footprint takes in the ground of a
building's recesses, and a walker inside a footprint went straight on. The
footprints are no longer used for the way: when a straight step would go
through the walls (at knee or chest height), the walls near it are drawn
onto a grid of half-metre cells from their own triangles (the upright ones,
in a walker's height), widened by a walker's clearance, and the walker goes
to the furthest point in sight along the shortest way over it (A*,
`common::GridPath`, `BuildingCollision::nextStep`). The grid takes in
whatever the straight way runs into, with 8 m round it (at most 256 cells a
side, coarser for a big building). Checked on the capitol's walls: from the
trooper's post, ways out to the far side and round it, none of whose legs
crosses a wall. Footprints still serve the sight log.
Confirmed on the VM (Dec 2026): the same trooper now finds its way out of
its recess and round the capitol to the player.

Pathfinding, indoors (Dec 2026, to test). A building's layout lists its
cells' doorways (each cell's PRTL links: the portal, the cell beyond,
whether passable; PRTS the portals' outlines), and its cells are its
CellObjects in id order, as the snapshot numbers them (checked on the
Tatooine cantina: cells 1-15 are 1028645-1028659). `common::FirstDoor`
finds the first doorway on the shortest way from a point in one cell to a
point in another (outdoors is cell 0); in every Tatooine layout tried, each
room is reached from outdoors. A creature now chases into, through and out
of buildings by their doorways: outdoors to the door (round walls), through
it into the cell beyond, door to door, out again. It sees a target in the
same cell, or through the doorway between their two cells (indoors and
out), so it comes in rather than shooting through a wall. One indoors that
gives up steps out by its doors before walking home, and the leash is
measured in the world. Not yet: rooms' own walls and furniture (within a
cell it walks straight), floors' heights between doorways (it goes from a
doorway's floor to the next in a straight line), and buildings without a
layout (as before).

Tested on the VM: storm commandos by the Bestine bank shot through walls
the sight log didn't know. Of the 415 buildings in Tatooine's snapshot,
255 aren't in the server's `buildings` table (filler blocks, guard towers,
parking garages, shuttleports, the bank), and `scenery.py` had left out
all of `object/building/` as the server's. It now takes them in, their
outer walls from their portal layout's first cell (else their appearance),
and the zone leaves out the ones it has itself (their walls come from their
layouts). Re-run `scenery.py` to have them.

Confirmed on the VM (Dec 2026): an elite sand trooper followed the player
into the Bestine cantina, by its door (the client didn't open the door for
it: doors are the client's, opening for what it takes for a walker; the
trooper went through all the same). With `scenery.py` re-run (Tatooine:
6233 pieces, 5826 before), NPCs follow the player round the bank area
rather than shooting through it.

Ambient life (Dec 2026, to test): city droids wander. R2 to R5 astromechs,
power, repair, bug and mouse droids among the filler NPCs (persistent_npcs,
family 2, never moved before) stroll about within 8 m of their post, a walk
at a time with a pause of 4-12 s, at 1 m/s, round the walls in the way, while
a player is near (`WanderManager`; RECONSTRUCTED choices). Outdoors only for
now: one indoors waits for the rooms' own walls. Tatooine has 16 R4s, 20 R3s,
28 R2s, 30 R5s and 20 power droids among them.

Furniture and rooms' walls (Dec 2026, to test). A room's walls and fixtures
are its floor's edges: each cell names its floor (a .flr, after its
appearance in the cell's DATA), whose triangles are the ground that can be
walked (cut round the bar, the booths and the like). `common::ReadFloor`
reads all four versions (0003-0005 without counts; all 4696 floors in the
Publish 14 client); `common::FloorMap` draws a floor onto a half-metre grid
once (open where a triangle lies under a cell's middle, with its height:
the Bestine cantina's main room is 93 x 67 cells, 3979 open) and finds the
next point over it. A creature in a room now walks over its floor to the
next doorway or to its target, round the walls and fixtures, at the floor's
height, and droids in rooms wander over theirs (4 m from their post; 6 on
Tatooine, 4 on Naboo). Furniture the snapshot puts in rooms, and the
server's own, aren't in yet.

Tested on the VM: an Imperial scout trooper (a garrison post at -1485.6,
-3639.6) followed the player into the cantina and then stood still while
the player hid in the alcoves: its leash (64 m) held it at the edge, and the
player, within its leash and rifle range, still counted as in the fight, so
it neither came on nor gave up. A creature held at its leash that can't see
its target now gives up after 8 s and goes home (out by the doors).
Confirmed on the VM (Dec 2026): the trooper gave up and went home.

Since then (#94) creatures and players have one check, `Sight::canSee`, with
the rooms' own walls and any number of doorways in a row; footprints and the
sight log of the creatures are gone.

### 65. The mission browser's X doesn't close it — open, client side

Seen Dec 2026: the window's Exit button closes it, its title-bar X does
not. The X sends the server nothing (the zone's only unhandled opcodes
then were ClientInactivityMessage, 0x0F5D5325, the away flag, and the
zone-in 0x6B9E5323 of #7), so the client handles it alone and there is
nothing for the server to answer; it may be the Publish 14 client's own
behaviour. Exit closes the browser.

### 67. A destroyed lair comes straight back — fixed, to test

Seen Dec 2026 at the womp rat lairs: a destroyed lair's replacement was
made at once and waited only the first-spawn delay of a zone start, at
most `Lair_First_Spawn_Max_Minutes` (0 on a test server), so it came
straight back. The replacement now waits the lair's own respawn delay
(Tatooine's: 5 minutes) and up to as much again.

### 64. Tatooine crashed after a posture change (MessageFactory) — fixed, to test

Seen Dec 2026: right after a radial use (`object_used menu_id=20`), the
zone crashed in `MessageFactory::_processGarbageCollection` (a session
pointer that was text), called from `PlayerObject::handlePostureUpdate` on
the event dispatcher's thread. `ZoneServer::Process` started each tick of
`gEventDispatcher` without waiting, so the tick's handlers (posture,
locomotion, surveying, sampling, the peace delay) sent messages on the
dispatcher's thread while the main loop did the same, and the
MessageFactory is not thread-safe. Fixed: the main loop waits for the tick
(and for a command's post-command event), so the handlers run while it is
paused. To test: sit, stand, kneel and lie down often, survey and sample;
no crash.

A second cause, seen Dec 2026 (`MessageLib::sendHeartBeat` called from
`handlePostureUpdate`): the posture, locomotion and state handlers were
connected once, bound to the first player of the zone. After that player had
left, every posture change used the freed object, and until then its heartbeat
went to the wrong player. The handlers belong to no player now.

### 1. Client disconnects 20-30 seconds after entering the tutorial — not seen since #10 was fixed

After loading into the tutorial and standing idle, the client is
disconnected. The zone keeps running with the player link-dead.

- In one run the ConnectionServer dropped the tutorial zone's link after 60
  seconds without packets (`Session disconnect last received packet > 60`,
  then `Removing Session(127.0.0.1, 5010)`), taking the client with it.
- In a later run only the client session was removed and re-added; no
  timeout was logged.
- An idle zone with no players stays connected (tested for over 3 minutes),
  so the server-to-server keep-alive works without players.

Next step: capture `logs/connection.out` and `logs/tutorial.out` right after
the disconnect, and compare with the client's own log if it has one.

### 2. Zone crashes when a player reconnects — fixed

Confirmed with a client: disconnecting and reconnecting no longer crashes the
tutorial zone.

Reconnecting while the character is still link-dead crashed the zone in
`SpatialIndexManager::InitializeObject`
(`CharacterLoginHandler::_processSelectCharacter`). On disconnect,
`WorldManager::addDisconnectedPlayer` deletes the player's private tutorial
NPCs with `destroyObject`, which left them behind in two places:

- the spatial grid kept a pointer to the freed NPC (fixed in ed5a637:
  `destroyObject` removes every non-player object from the grid);
- the cell kept the NPC's id, and `BuildingObject::getAllCellChilds`
  returned a null pointer for it (fixed: `destroyObject` removes creatures
  from their cell, and `getAllCellChilds` skips ids that no longer resolve).

### 2a. Text sent by the client was garbled on Linux — fix needs testing

`BString` stores the client's UTF-16 text as 16-bit units but converted and
measured it with `wcstombs`/`wcslen`/`wcsncpy`, which use `wchar_t`: 16 bits
on Windows, 32 bits on Linux. Every client string (names, chat, command
arguments, the starting city) came out garbled on Linux. Effects seen:
`getattributesbatch` "bad lexical cast", and skipping the tutorial sending the
player to a garbage planet, which crashed the tutorial zone (waypoint foreign
key error, then a null database result) and the ConnectionServer
(out-of-bounds zone id). Fixed in `BString` (with unit tests that fail on the
old code), plus guards in all three crash sites. May also explain other
client input that "did nothing", such as the debris (#4).

### 2b. A character that failed to load could never log in again — fixed

After an interrupted transfer, the character was left on the zone's
"login in progress" list (`CharacterLoginHandler::playerZoneList`), so every
later login for it was silently ignored until the zone restarted. Entries
now expire after 30 seconds, with a warning logged when a login is retried.

### 2c. Switching character while the previous one is link-dead hangs — fixed

Disconnect (without logging out), then enter a zone with a different
character from the same account while the first is still link-dead there
(up to `Zone_Player_Logout`, 300 seconds): the loading screen never ends.
The zone saves and removes the old character, then is meant to load the new
one, but the check for that step in
`WorldManager::storeCharacterAttributes_` was inverted (`!clContainer`), so
the new character was never requested. The callback also captured the
container by reference to a parameter that no longer existed when it ran.
#2b's entry for the new character was left behind as a side effect.
Confirmed with a client: disconnect, create a new character, transfer to
Tatooine.

Untested edge case: if the old character is still *connected* (not
link-dead) when the account selects another, both share one client object,
and removing the old character deletes it.

### 2e. Zone crashed with "free(): invalid pointer" after a player search — fixed

The player search (the client's character match request) added each
matching player in range through a pointer it never set, so with a second
player nearby it wrote into stray memory; the zone aborted soon after
(`free(): invalid pointer` in `_handleRequestCharacterMatch`, found with
`server.sh debug -g` on the test VM). It now adds them to its own list.
The two strings it reads from the request are bounded to their buffers,
and a player whose title is not plain text no longer crashes the match.
Confirmed on the test VM: a search with two characters nearby works.

### 2d. Servers crashed after a long idle period — fix needs testing

Left running for a day with no players, the ConnectionServer died with
`Lost connection to MySQL server during query` and a segfault. MariaDB
closes connections idle longer than `wait_timeout` (8 hours by default),
and the servers never checked theirs, so the next query failed. Any failed
asynchronous query then crashed the server: `Database::destroyResult` read
the null result. Connections idle for over 30 seconds are now checked
before use and replaced if closed, and failed queries no longer crash.
Reproduced and verified with `wait_timeout` set to 40 seconds.

### 2f. Friends shown offline; no message when a friend comes online — fixed

A friend who was already logged in showed as offline in the Community
window's Friends List: `ChatManager::checkOnlineFriends`, which tells a
player at login which friends are online, was commented out. It runs again
at scene ready. The "friend has come online" message did not appear either,
even with "System message of online status" ticked (the client shows it
when the status update matches a name on the list). The update sent the
friend's name as written ("Brawler") while the list holds it in lower case
("brawler"): it now sends the lower-case name. At login the friends
online are sent (only those: the client announces every status it gets,
so sending the offline ones too printed "... has gone offline" for each
at every login). Adding or removing a friend sends the list before the
statuses (the list, sent last, reset them to offline). Left: a client that
relogs without restarting keeps the statuses it had, so a friend who logged
out meanwhile shows online until they next log in or out. The
notification box is kept by the client (it survives a restart).
Confirmed on the test VM: a friend logging in shows online with
"... is online at ...", and one already online shows online at login.

### 2h. ChatServer read past the end of the first connect message — fixed

The connect the ConnectionServer sends before a character is chosen holds
only a character id of 0; the ChatServer read a planet id after it before
checking, which the bounds checks (#3b) logged as
`Message read past its end: 4 bytes at 12 of 12` at every login. It reads
the planet id only for a real character.

### 2g. Chat rooms created with no name, listed again on every refresh — fixed

The ChatServer cut a new room's name out of the client's path
(`SWG.<galaxy>.<name>`) at 5 + the length of its own galaxy name. With the
client using a different galaxy name, the name came out empty, and the
Channel Browser added the nameless room again on every refresh. The name is
now taken after the galaxy segment whatever it is called; an empty name is
refused and logged; each create logs `Create chat room: path '...'`.
Migration 015 removes rooms already created without a name.

The likely cause: the ChatServer loaded the galaxy name and the channels
with two queries at once, and when the channels came first their paths had
an empty galaxy (`SWG..corellia`): the planet channels then showed outside
the galaxy folder, and a room created under one got a path the old code
could not cut. The channels now load after the galaxy name. Confirmed on the test VM:
the planet channels sit inside the galaxy, and a new room keeps its name.

### 2i. Bazaar handlers worked from a stale copy of the logged-in players — fixed

The ChatServer's bazaar and structure handlers copied the list of logged-in
players once, at startup (empty), and refreshed it only in some handlers.
Any other bazaar reply for a player who logged in after the last refresh was
dropped (`Error getting player from account map`): item details never
loaded ("Waiting for details download"), and a new listing's category, set
after it is created, stayed 0 ("Unknown Object Type"). They use the live
list now; migration 016 fills in the category, region and planet of
listings already made (seen on the test VM: a house deed listed with
category, region and planet 0). The details, retrieve and cancel handlers also returned when they
did find the player (#3d); those checks are the right way round.

Confirmed on the VM (Nov 2026): listing, details, bidding, buying,
retrieving and cancelling all work, with `'` and `"` in descriptions.

With the handlers working, retrieve and cancel took any listing id a client
sent: another player could take or cancel someone else's listing (found by
review of obi-two/mmoserver#23). Both are now for the listing's owner only
(the seller, or the winner of an ended auction), and a cancel mails only
that auction's bidders, not every bid its bidder ever made.

### 2j. Listing an item on the bazaar deleted it — fixed

After a listing was created, the ZoneServer moved the item to the bazaar and
then removed it from the zone with `ContainerManager::deleteObject`, which
also deletes its database row: the listing named an item that no longer
existed, so it could never be shown in detail, sold or retrieved (seen on the
test VM: a house deed listed, then no row in `items`). The item is now
removed from the zone only. Migration 017 removes the listings already left
without their item, with their bids; those items cannot be recovered.

### 2k. Zone crashed when a bazaar purchase reached the buyer — fixed

`ObjectFactory::requestTanoNewParent`, which moves a bought item into the
buyer's inventory (and a manufacturing schematic from a factory into the
datapad), read a row from the result of an `UPDATE`, which has none: a null
result set, and the zone crashed (found on the test VM with
`server.sh debug -g`; the item was already in the buyer's inventory in the
database). It now loads the object by its id once the parent is set. The
handler that calls it looked up the buyer's inventory before checking the
buyer was still there. Confirmed on the test VM: a melon listed by one
character and bought by another reached the buyer's inventory, and a house
deed bought before the fix was in the buyer's inventory at the next login.

### 3a. Unknown usernames create accounts — fixed

`sp_ReturnUserAccount` created an account for any username it didn't know,
with the password typed. Convenient on a test server; on a public server
anyone could take any name. Now it only does so when the LoginServer's
`AutoCreateAccounts` setting is on (`config/loginserver.cfg`, off by
default); otherwise an unknown username is refused like a wrong password,
and accounts are made with `sudo ./mmoserverdb/setup.sh add-account NAME`.
The LoginServer logs which at startup. Existing accounts are unaffected.
Confirmed on the test VM: refused when off, created with `AutoCreateAccounts=1`.
After pulling, `sudo ./mmoserverdb/setup.sh update` reloads the procedure
(its new third argument): without it, every login fails.

### 3. Servers listen on all interfaces — fixed

`Service.cpp` bound every UDP socket to `INADDR_ANY`, whatever
`BindAddress` said, so the internal cluster ports (ConnectionServer 5000,
zones 50xx, chat 5200) were reachable from the network. Each socket now
binds to its configured address:

- the services game clients use (LoginServer 44990, ConnectionServer
  44991, PingServer 44992) to `PublicBindAddress`, `0.0.0.0` (every
  interface) by default, as before;
- the ConnectionServer's cluster port to `ClusterBindAddress`
  (`127.0.0.1`), zones and chat to `BindAddress` (`127.0.0.1`).

Each service logs `Service listening on <address>:<port>`. Checked locally
with `ss -ulnp`: 44990-44992 on 0.0.0.0, 5000 on 127.0.0.1. Servers split
across machines set `BindAddress`/`ClusterBindAddress` to a LAN address
(and the `config_process_list` addresses to match). A firewall on the
internal ports is still good practice. Confirmed on the test VM.

### 3b. Malformed packets could read past the end of a message — fixed

`Message` reads (`getUint32`, `getStringAnsi`, ...) trusted the packet:
a number read near the end, or a string whose length said more than the
message carried, read whatever memory followed. A Unicode string length
near 65535 also overflowed `BString`'s 16-bit allocation size, writing
past the end of a heap buffer. Every read is now checked against the
message size: a read past the end returns 0 or an empty string, the
message is marked (`isOverrun()`), and the server logs
`Message read past its end: ...` once per message. `Packet` reads are
checked against the packet buffer the same way. Unit tests in
`src/NetworkManager/message_unittest.cc`. Watch the logs for that warning
in normal play: a well-formed client should never cause it.

### 3c. Player text was built into SQL — fixed, needs testing

Names, mail, biographies, chat channels, bazaar listings and the like
were escaped into fixed-size stack buffers (a long enough name or mail
overflowed them), and some were not escaped at all: the launcher login
put the username and password into the SQL as sent (any account could
be logged into), and the planet map, channel path, character-creation
models, permission lists and image-design hair were unescaped. Player
text is now bound as values of prepared statements
(`Database::executePreparedAsync`/`executePrepared`): it cannot change a
statement and has no length limit in the server. A database refusal (a
name too long for its column, say) fails that one request and logs
`Prepared statement failed`, instead of stopping the server.
Transactions bind their queries too (a `%` in a bazaar description was
read as a format directive). Checked against MariaDB: injection text in
either login gets no account, a 70,000-character username is refused
cleanly, binary mail attachments and transaction text round-trip
exactly. Text the server itself holds (zone names, resource names,
serial numbers) still goes into SQL as before.

Along the way: player mail stored the sender's name twice, the bazaar's
Offers window was a syntax error for every name, a debug line logged the
launcher password, and every finished database job leaked its query
string.

## Tutorial and gameplay

### 3d. Two SQL statements had the wrong arguments — fix needs testing

Found by the compiler's format checks:

- Storing clone data at a cloning terminal passed the `Database` object
  where the schema name belongs, so the `CALL` was invalid SQL, and an SQL
  error stops the server. It now names the schema.
- Retrieving a bazaar item passed the galaxy name twice, so the auction id
  was never used. Fixed; that handler (and the bazaar's cancel and
  item-info handlers) also returned when the player *was* found, which was
  corrected with #2i.

### 3e. Passwords were stored as unsalted SHA-1 — fixed

`account_password` held `SHA1(password)`, compared in the database: no
salt, and fast to guess, so a leaked account table gave away most
passwords. Passwords are now Argon2id hashes (libsodium, its interactive
limits: about 64 MB and a few tens of milliseconds per check), checked
by the LoginServer. The new `sp_AccountForLogin` returns the account
whatever the password, with whether it matches an old SHA-1 one; that is
accepted once and replaced by an Argon2id hash at that login (the log
says `password now stored as an Argon2id hash`). A login to an unknown
username spends the same time, so the reply time does not tell which
usernames exist. `setup.sh add-account` stores Argon2id (from
`LoginServer --hash-password`), or SHA-1 if no LoginServer is built yet.
Migration 014 widens the column. Needs `libsodium-dev`. Confirmed on the
test VM.

Not done: login attempts are not rate-limited, and the check runs on the
LoginServer's main thread. `sp_ReturnUserAccount` is no longer used (an
older LoginServer still works with it until its account is re-hashed).

While there: the launcher's session-key login read the session key as the
account's CSR flag, and a `DFT_string` data binding copies the whole
column whatever the field's size (the password field was sized for the
hash; the other bindings are unchanged).

### 4. Debris blocking the tutorial path has no Attack option — fixed

Not a bug of its own: the script makes the debris attackable only after you
talk to the Covard officer (`makeCreatureAttackable` at sub-state 17), and
the officer was invisible (#5).

### 5. Tutorial NPCs did not appear — fixed

The tutorial's 17 characters (officers, the nervous guy, the trainer's
officer, ...) are persistent NPCs in the tutorial building. NPCs loaded with
a building's cells were added to the cell but never to the spatial grid,
and only the grid sends creatures to players; cell registration only sends
tangible items. So no player ever saw an NPC inside a building that came
from the database, on any planet. The debris and bandit were visible
because the script spawns them later through the normal path. Fixed:
once a building is in the world, its cells' creatures are added to the grid.
Confirmed with a client for the first rooms; see 5b-2.

Talking to any NPC inside a building failed with "You are out of range":
the check compared the NPC's building with the player's cell. Fixed.

### 5b-2. Some NPCs inside buildings were invisible — fixed

In the tutorial's item room the officer (47513079097) was invisible while
the supply drums next to him showed, yet the client knew him (his barks
appeared in chat). The grid returns creatures before buildings, so on login
an NPC in a cell could be sent before the client had the building and that
cell, leaving the NPC outside the building. Creates around a player now
send buildings and other objects first. Confirmed with a client: a new
tutorial character sees the item room officer and the other NPCs; a trace
showed all 63 NPCs of the building sent at login and nothing destroyed.

Also seen: `zmap::GetCellContents` tests the type mask with `&&` instead of
`&`, so it returns every type whatever is asked; one stormtrooper's bark is
just "[]:". The first hall's 36 stormtroopers ("Joe...") are not in the
original tutorial, but the script does use some NPCs from the same block
(the item room and bank room officers).

### 5c. Object positions inside buildings are mirrored — right for half the buildings; fixed (migration 120)

`Object::getWorldPosition` computes a building's contents at (-x, -z) of
where they should be (for an unrotated building, world = (-x, y, -z)
instead of (x, y, z)). Everything inside uses the same formula, so players
and NPCs in a building see each other, but distances between indoor and
outdoor objects are off by up to twice the indoor offset.

Measured on the VM (Dec 2026): the two Imperial mission terminals in
Bestine's building 926472 (rotated 51 degrees), with the player standing at
each: the client's radar read -1151, -3616 and -1159, -3625; the formula
gives -1151, -3615 and -1161, -3626 (the server's examine says the same),
while a plain rotation of the cell position gives -1134, -3588 or
-1169, -3566. The formula looks mirrored but matches SWG's conventions for
a building's cells: it is right, nothing to change.

Revisited (Dec 2026), from the client's world snapshot (`snapshot/tatooine.ws`):
the formula was right only for buildings whose `oY` is positive. The
snapshot places each static building with the same four rotation numbers as
the `buildings` table, under the same object ids, but the table has the
snapshot's first and third as its `oY` and `oW`: swapped. The formula undid
the swap when `oY` was positive (as for building 926472) and turned the
other 115 buildings the wrong way. Tested against the snapshot's own walls,
lamps and terminals round each Tatooine building: the fewest stand inside a
building's footprint with the swap undone (185, against 203 before and
217-285 turned round or mirrored). Migration 120 swaps the static buildings'
`oY` and `oW` back, and `getWorldPosition` is now a plain rotation, as for
any other object (player houses, made by the server, already were; their
signs (#30) use it). Building 926472's terminals come out where the radar
read them, as before: -1151.4, -3615.1 and -1160.7, -3626.4.

### 5d. Sampling often yields nothing at low concentration — open

Works, but needs a high concentration to return resources reliably; the
formula in `ArtisanManager::sampleEvent` may need tuning.

How it works (Dec 2026): a try succeeds with 45% plus a quarter of the
surveying skill mod (a novice about 50%, a master about 70%); below a
concentration of 88 - 1.12 x that chance nothing can be sampled
(`density_below_threshold`): about 34% for a novice, 10% for a master; a
success yields about a twentieth to a tenth of the concentration, by
skill. The formula is the old SWGANH team's, with no source noted; players
remember low concentrations failing often. Left as it is until a guide's
sampling pages give the rule.

### 5f. Resources lay nearly evenly over a planet — fixed

A resource's map was a patch of noise smaller than one of its waves, so a
320 m survey differed by about 1 point; a scale and a bias drawn at random
put a third of the planets' best places below 50% and others above 100%
everywhere (one copper was at 129% all over Mos Eisley: shown as 100%,
sampled by the higher number). All maps were also cuts of the same noise.

Now a resource lies in fields, a few on each planet with the most in their
middle and nothing between them, never above 100%
(`src/Common/ResourceSpread.h`, `docs/SPAWNS.md` "Resources"). Migration 134
gives the spawned ones new maps. Tested on Tatooine.

### 5g. Splitting a resource stack could make resources — fixed

`resourceContainerSplit` took any amount: more than the stack held left the
rest below zero, which is about 4 billion units, and gave the asked amount
on top. Now a split has to leave something and take something. Tested: 50
of 2 is refused, 1 of 3 leaves 2 and 1.

Pouring one stack into another made resources too, if they stood in a room of a
house: the emptied stack was not deleted (Dec 2026: 500 and 70 became 570 and
70). It is now. Open: splitting a stack in a room does nothing (the room isn't
a container to `_handleResourceContainerSplit`); in the inventory it works.

### 5h. Crafting sessions — fixed, second part to test

Fixed and tested:

- Experiment points went to the wrong attribute, or none: attribute and
  points were read as two arguments of one call, in whatever order the
  compiler chose.
- An attribute could be experimented below 0; now it stays between 0 and
  what the resources allow.
- A schematic, slot or attribute number the session doesn't have could stop
  the zone. More points than the player has were taken.
- A slot took any resource, from anywhere. Now it has to be of the class the
  slot asks for, and in the player's inventory (components too). Migration
  135 gives the resource classes the names the client has: apply it with
  the new server, or slots asking for a renamed class refuse everything.

Fixed after a review of the code (23 Dec 2026), built but not tried in the
game yet:

- **A session that ends early.** Queries and new objects still on their way
  reached the freed session and could stop the zone. They now go to a small
  object that outlives it (`CraftingSessionAnswers`): it deletes a schematic
  or item nobody waits for, and puts ingredients in the inventory, or leaves
  them for the next login.
- Ingredients come back whenever a session ends before the assembly, also
  when the player is already gone, or starts a second session. After it the
  components are used up like the resources (they came back at a later
  login). A second schematic can't be chosen in the same session.
- **Travel.** A trip to another planet is refused while crafting ("You cannot
  travel while you are crafting."): the ingredients might not be back in the
  database when the other zone loads the inventory. A move on the same planet
  ends the session, and so does the choice of a city after the tutorial.
- Destroying the tool ends its session. A tool that was destroyed or given
  away meanwhile is no longer used. The tool has to be the player's own, in
  the inventory or in a container he has with him; from a backpack it used to
  stay "working" and never delivered.
- Assembly needs every slot full that isn't optional (errors 22 and 23 of the
  client). Naming, prototype and factory schematic need an assembled item,
  and a session makes one thing: not a schematic and an item, and one
  practice run.
- Huge numbers of experiment points passed as few; the same attribute listed
  several times got more for the same risk. Entries without points are
  skipped.
- Experimenting on a property that a schematic has several times (armour's
  durability: integrity and the encumbrances) improved only the first of its
  item attributes. Now all of them.
- What is in a worn backpack can be used (the first part refused it); what is
  worn itself, or in the bank, can't.
- Refused as ingredients: factory crates, crafting tools, and what is in the
  trade window (or in something that is). Resources that come back don't go
  into a stack in the trade window either: the partner would have got them.
- A component that was used up stayed on the player's list of known objects
  by its freed address; an object created there later could stop the zone.
- A component in a slot can't be destroyed from the client. If it goes some
  other way, the session notices (the slots keep ids, not the objects).
- A lost connection closes the trade window, the partner's too. It stayed open
  on the server and kept what was in it from being used after a reconnect.
- A full datapad stopped the zone when a factory schematic was made. Now the
  player is told and can try again.
- An optional resource slot left empty stopped the zone when a factory
  schematic was made.
- Returning several slots to one stack writes what is added, not the new
  amount, so the order of the updates no longer matters.
- Identical components are compared by their serial number, and the factory
  schematic keeps it. (No schematic has such a slot at the moment.)
- The production limit is kept between 1 and 1000, what the client's window
  offers; a colour beyond the player's skill becomes the default.
- A resource stack from another planet whose resource this zone doesn't know
  yet stopped it on arrival. It is left out until it is sent again after the
  zone has looked for new resources (every 10 minutes): after the next login.
- Migration 136: ten slots nothing fitted into (a component's template in a
  resource slot, or no class).
- A factory made items without end from one schematic. Each item now counts
  down the limit its crafter gave it (1 to 1,000; "Manufacture Limit" on the
  schematic), and with none left the factory stops and mails its owner. The
  used-up schematic stays in the factory (migration 140).
- A factory's hoppers looked empty to a player who had been out of its sight or
  logged off: the zone took him for still knowing what was in them.
- "Use schematic" at a factory stopped the zone when the schematic had left the
  datapad since the window was opened.
- A schematic taken out of a factory was twice in the datapad until the next
  login: it took two places, and deleted it could still be put into a factory.
- Any factory took any schematic. Each only takes its own kinds now
  (`structure_type_data.schematicMask` against the schematic's
  `craft_tool_typemask`): the window lists those that fit, others are refused,
  and one put in earlier doesn't start again; a factory already running goes on
  until it stops. Clothing was in no factory's kinds (migration 141). No factory
  makes the bio-engineers' creatures (256) or lightsabers (2048).
- The name a crafter gives the items of a factory schematic wasn't saved: it was
  gone after the next login, and the factory's items never had it.

Open:

- A component's kind isn't checked, only the client sorts them out.
- Factory crates can't be used as ingredients. The code for stacks of
  components is there but untried: no item has the attribute it needs.
- Still nothing fits: slot 7167 (`analysis_tool`, "chemical_compound", a
  class without resources) and component slots that ask for a resource or
  for nothing: 213, 487, 6688-6695 (`awing`), 8788.
- The first slot message of a session announces 11 fields and has 9; the
  client reads on until the message ends, so it does no harm.
- Fixed: critical failures of an assembly were far too frequent (a third of a
  novice's tries). They come with 5%, less with skill (notes of 17 March 2004;
  `CriticalFailureChance`). The materials stay, as they did since 1 March 2005.

### 73. Power for nothing: deposits, and switching on without any — fixed, to test

Found 23 Dec 2026 by reading; not tried in the game. Needs migration 138 and
the new ZoneServer and ChatServer together: without the migration the zone
refuses every deposit ("Your power deposit failed for an unknown reason...")
and takes nothing, and hoppers still give out what they don't hold.

- **Deposits took too little.** The server stopped at the first energy crate
  it used up and still gave the structure the full amount. It also believed
  the amount the client sent: more than the player had, or a negative one.
  Now it is checked when the window is answered, and taken from as many crates
  as it needs. What is in the trade window doesn't count and isn't touched.
- **Good energy is worth more now.** A unit gives its potential energy / 500,
  and never less than 1 (swganh wiki, "Harvester Add Power (Game Mechanics)",
  oldid 54912). The window counted 1 for all of them, and the deduction rounded
  in whole steps. Both use `src/Common/StructurePower.h` now. Only whole units
  can be taken: what the last one gives beyond the amount goes into the pool
  too, but for a fraction of one power.
- **The database adds a deposit to its own value** (`sf_StructureDepositPower`).
  The zone wrote its copy back, so an hourly charge in between was undone. The
  charge itself locks the pool now, and `structure_attributes` has an index:
  every charge used to read the rows of all structures.
- **Switching on takes power for an hour**, by the database's value; else "No
  power available. Shutting down." (harvesters, `shared:harvester_no_power`)
  or "Your manufacturing station ... has run out of power."
  (`system_msg:manf_no_power`). Generators need none. A harvester without a
  resource, or with one that has run out, is refused with "Please select a
  resource before activating the machine."
- **Who may:** choosing the resource, on and off were open to everybody within
  10 m. They take the hopper or the admin list now, as taking things out does.
- The harvester commands crashed the zone when they were sent for any other
  structure. They are ignored for those now.
- **The hopper gave out what it didn't hold.** Taking out a resource that had no
  row in it worked, in any amount: with a modified client, or when two players
  had the window open and one had taken everything. Two at the same moment got
  it twice. `sf_DiscardResource` refuses that now and locks what it reads, and
  the refused player's window shows what is really there.
- **Answers that come too late** crashed the zone: the player had left it, or
  the harvester was gone, while the database was asked for the hopper. Who
  leaves before he gets what he took out finds it in the hopper again. A window
  (deposit, status, name...) of a structure that has been destroyed meanwhile
  does nothing.
- **The owner gets a mail** when a harvester stops for want of power, once, as
  for factories; both say which one and where. The zone finds out within 30
  seconds (`Zone_structureCheckIntervall`) and tells the players around.

Open:

- The hour is paid at the full hour of the ChatServer, not from the moment of
  switching on: who is off at that moment pays nothing.
- A factory that has stopped by itself still looks as if it worked until
  somebody opens its menu, and that menu can still offer Stop.
- **A new factory has no power** and can't be started before the first deposit;
  it used to run until the next full hour. The default is 2,000, as for
  harvesters, but placing overwrites it with the deed's value, and the four
  factory deeds (item types 1590-1593) say 0. Harvester deeds say 2,000, that of
  the medium mineral harvester (1615) since migration 139: it said nothing, its
  structure got 3,000, and redeeding lost what was left.
- The wiki has the server take the energy that gives the most, and only of one
  kind at a time. Here it goes through the inventory in its order, across
  kinds.
- Someone only on the hopper list opens the window, but gets no list of
  resources: that asks for the admin list, as before.
- `/addPower` does nothing.

### 72. The server didn't check where a structure was placed — fixed, to test

Found 23 Dec 2026 by reading: only the client knew whether a structure fits.
The server looked at the no-build regions and the free lots, so a modified
client could build into another house, into a lake, on a cliff or on the other
side of the planet, with a rotation that left the direction unset. Built, not
tried in the game yet; needs migration 137.

- **The ground a structure takes** is known now: `structure_footprints`, from
  the client's own templates and footprint files (written by
  `tools/client/footprints_sql.py`), for 82 of the 88 structure types; the
  other six are the scouts' camps. The arithmetic is the client's
  (`src/Common/StructureLots.h`).
- **Refused with "There is no room to place the structure here."** (`no_room`):
  a lot, built on or kept free, that another structure has, finished or not;
  water; ground steeper than the footprint allows; a lot whose middle is in the
  no-build circle of a rock, a flagpole, a lair or a camp; off the map. The
  client has no other text for any of these. The towns' and ruins' buildings
  only have the lots of their own footprint, and nearly all have none: beside
  a guard tower outside every no-build region a structure may stand, as in the
  client.
- Also refused, each with the client's text: inside a building, a deed for
  another planet, a city hall without the skill (all of them were only checked
  when the deed was used), no-build regions as before. More than 256 m from
  the player, or another rotation than the four quarters: "Building is not
  permitted here." No client shows either.
- Nothing is taken before all of this is checked: the deed, the lots and the
  money stay as they are, and the deed can be used again at once.
- **In the player's favour:** 1 m more slope than the client allows (it may
  see distant ground coarser than the server does), and water that only
  touches a lot's edge.
- Structures that already stand wrongly are loaded and work as before; only
  new ones are checked against them.
- Lairs, camps and missions keep clear of structures: docs/SPAWNS.md, "Player
  structures".

Fixed along the way: a destroy mission's place is kept without its height, and
the distance to it was measured with the height. On ground above 128 m its lair
never appeared. The same for a recon mission whose spot was more than 20 m
higher or lower than where it was taken.

Destroying a structure, also built and not tried yet:
- One whose deed doesn't come back (damaged, or too little maintenance) was
  freed, and its owner read from the freed memory afterwards, to give him his
  lots back.
- A player who left the zone in the second, or up to ten, between the code and
  the destruction stopped the zone. Now the structure is destroyed if its deed
  wouldn't have come back anyway; otherwise it stays, as there is no inventory
  to put the deed in.
- It also stays when the inventory is full, as before, but can be destroyed
  afterwards. It was marked as being destroyed until the next restart.

Open:
- When the database finds too little maintenance for the deed at the last
  moment, or a structure decays, the owner's lots come back at his next login
  only.
- A lair or camp the player hasn't been sent yet (further off than about
  120 m) doesn't count: the client can't have shown it either.
- `player_structure:cant_place_mounted` exists; nobody checks it.
- A house placed from more than 10 m higher or lower still gets the player's
  height (`Heightmap::compensateForInvalidHeightmap`), from the time when the
  height maps were wrong.

### 71. Trading between players — fixed, to test

Seen 23 Dec 2026: Tavo gave Mira a pistol. The database was right, but the
zone logged "already exists added several times" for everything that changed
hands, and Mira could not wear it ("no access to its container", Tavo's
inventory): the received things were loaded anew from the database while the
giver's objects stayed in the zone, and the old ones won. Fixed, built but not
tried in the game yet:

- **Received things work at once.** The zone's object itself changes hands,
  with what is in it. It is taken out of the giver's inventory and from
  everybody who knew it, before the receiver sees it.
- **What is offered is kept by its id**, with what the partner agrees to: the
  amount of a stack, the uses left, what is in a bag. If at the end something
  is gone, worn, somewhere else or not the same any more, the trade is
  cancelled for both, and the giver is told. Before, the zone read freed memory
  when an offered thing had been split or destroyed.
- **Only one's own things**, from the inventory, from containers in it or from a
  worn backpack, and worn things, which now go to the inventory properly (they
  stayed on the player for the server, so a cancelled trade left them neither
  worn nor in the inventory; it needs a free place there). Each once, also not
  together with the bag it is in. Refused: what is in a crafting slot, in the
  bank or in a house, a crafting tool at work (its item belongs to its maker in
  the database) or in an open crafting session, a survey tool while sampling,
  a resource this zone doesn't know, the item inside a factory crate by itself,
  a deed whose structure is just being placed. The container has to list the
  thing too: a deed that had been placed still named the inventory as its
  parent and could be traded, the structure and a working deed for one. The
  client takes it out of the window again ("You cannot trade ...",
  AddItemFailedMessage, which the pre-CU client knows).
- **A changed offer has to be accepted anew.** A new item or another amount
  takes back both acceptances and both OKs on the server, and both clients are
  told. An OK only counts while both have accepted; withdrawing the acceptance
  takes back both OKs. Before, someone could lower the money and complete the
  trade on the partner's older acceptance.
- Messages outside an open trade are ignored; an acceptance or an amount sent
  before used to count in the next trade. Every trade starts empty. A
  TradeCompleteMessage from a client counts as its OK (it completed the trade
  without one).
- A negative amount, or more than the cash at hand, counts as no money.
- The free places are counted for the one who receives, with what he gives
  away taken off; whoever has none is told that his inventory is full. It was
  counted for the giver.
- Asking for an item back (no client does) cancels the trade. It was confirmed
  to both while the item stayed in the trade.
- **While the database is at work** (after both OKs) the credits are off the
  cash, and what is handed over can't be moved, used, split or destroyed: it is
  in nobody's inventory for that moment, so a junk dealer's window, a loot kit,
  a stimpack search or a ticket collector doesn't find it either. If the
  database refuses, both get an aborted trade and their credits back; that
  used to leave both busy when the statement failed.
- A trade ends with incapacitation, death, a move on the same planet (shuttle,
  cloning), a trip to another planet, a change of character, and whenever the
  player leaves the zone. The partner's window closes too. The server used to
  keep them as "already trading".
- One trade at a time, also for the one who asks, and not with oneself. A
  request is kept by the id for 30 seconds, counted from the last one; its timer
  could run after either player had left, into freed memory.
- What is in the trade window can't be listed on the bazaar, and what is just
  being listed can't be put into it (#89).
- **Deeds:** placing a structure takes only a deed the player has with him, that
  isn't in the trade window and isn't being placed already (two requests in a row
  could make two structures). The deed's object leaves the zone when the
  structure is there; it stayed, and was in the way when the structure was packed
  up. If the database can't make the structure, the lots go back. The one who
  places it may leave the zone meanwhile, which used to use freed memory, or
  crash the zone when the building time was over.
- Food and drink leave the inventory with the last use, not 100 ms later. In
  that time they could be traded, and eaten again.
- The item inside a factory crate can't be moved out of it by hand; that left a
  crate that stopped the zone when it was looked at. An empty crate no longer
  does.
- Cash is written to the database as a change, not as the new amount (the bank
  too since #87): tips, bank
  transfers, maintenance. During a trade they overwrote what the trade had
  written, and somebody lost the credits at the next login. A tip or a withdrawal
  that would go beyond what a player can carry is refused.

Open:

- The server doesn't check the distance, only the client does (12 m).
- An acceptance and an OK that are already on their way when the partner
  changes his offer count for the new one, if both arrive after it. That takes
  a change at the right fraction of a second; the messages don't say which
  offer they mean.
- If the database refuses a trade and the giver has moved on the same planet
  (shuttle, cloning) in that instant, his client shows the things again only
  after the next login.
- Loot kits should not be tradeable (docs/JUNK_DEALERS.md); there is no such
  mark on items yet.
- The commands of the client are not checked for being about one's own things
  everywhere: destroying one goes by the id alone.

### 5a. No harvestable resources on a fresh install — fix needs testing

The Windows installer spawns resources only with the optional
`setup.bat /generateresources` flag, and `setup.sh` didn't do it at all, so
the `resources` table was empty. `setup.sh install` now calls
`sp_ResourceInitialSpawn`; existing databases can run
`setup.sh spawn-resources` (then restart the zones).

The spawn procedures also computed each resource's end date as
`RAND() * (time_min - time_max) + time_min` (min and max swapped), which put
about 60% of new resources' `spawn_end` in the past. Fixed in both
procedures.

### 5b. Resources never rotated — fixed

Zones loaded the active resources at startup and kept them until restart;
nothing checked `spawn_end`. Now `sp_ResourceRotate` retires each expired
resource and spawns a replacement of the same type on the same planets. Each
zone calls it at startup and every 10 minutes
(`Zone_Resource_Rotation_Interval` in `config_server`, in seconds), then
loads the new resources and retires the expired ones, which drop out of
survey lists. Harvesters on an expired resource stop (`sf_HarvestResource`
already did this), and a sample in progress ends. Tested on Naboo with
expired resources. Confirmed on the VM: a resource expired by hand was
replaced within one interval while the servers ran (`Replaced 1 expired
resources`, and Tatooine loaded the new Lok resource).

Existing databases need the new procedure: `setup.sh update-procedures`.

Replaced resources were always of the same type, so what had not spawned at
install never came. Now what follows depends on the resource's place
(`docs/SPAWNS.md`, "Resources"), and places that are empty are filled at the
next check (`sp_ResourceFill`). Tested with a running zone.

Resources don't run out: players found that harvesting much did not end one
sooner. The count of units left that sampling lowered had no effect and is
gone from the zone; its columns stay, unused.

### 5e. Tutorial prompts lag behind the player — open

The script plays each voice-over and waits for it, and some prompts wait
for the player to reach a spot, but the debris is made attackable at the
start of its step (the later call in `tutorial/part1.lua` is commented
out). A quick player is ahead of the prompts. Pacing, not an engine delay.

### 5f. Combat creatures never appeared (tutorial bandit) — fix needs testing

Combat creatures (`AttackableCreature`: the tutorial bandit, creatures from
lairs) are created unspawned and queued as dormant; the AI manager calls
their `handleEvents`, which was empty, and nothing else called `spawn()`.
So none ever appeared. They now spawn on the first handling.

The rest of their AI is mostly missing too: nothing moves them out of the
idle state, so expect creatures that can be attacked and killed but barely
react. Tatooine's 4 lairs will now put creatures in the world for the
first time.

Confirmed with a client: the tutorial bandit appears, fights, and the
script continues after his grenade.

### 5i. Still in combat after the opponent dies — fix needs testing

After killing the tutorial bandit the player stays in combat, which blocks
leaving the tutorial. When a creature dies, `die()` makes peace with its
defenders (clears the defender lists, sets the Peace state) but, unlike the
`/peace` command (`ObjectController::_handlePeace`), does not switch off the
attacker's auto-attack, clear the combat target or resend the player's
state. `/peace` or the Peace button gets the player out of combat.

Seen again in the tutorial after the debris and the bandit (combat music
until it timed out). Fixed: when a creature dies, each player who fought
it and has nobody else to fight leaves combat as with `/peace` (combat
target cleared, auto-attack off, Peace state, state resent).

Not enough: on the VM the combat music still started as the bandit died
(to his own grenade) and the player had to press Peace. The music starting
*at* the death suggests something puts the player back into combat after
`die()` (auto-attack firing again, the bandit's AI, or the grenade path,
where `npcStopFight` does nothing), or the player was not in the bandit's
defender list.

Found: a creature's AI never left combat, not even dead. `State_Dead`
was never set, so the corpse's AI kept attacking every tick, and
`NpcManager::_verifyCombatState` checked whether the target was dead but
not the attacker: each attack put the player back into combat and back on
the corpse's defender list, undoing the peace, until the corpse was
removed minutes later. Now a dead or incapacitated creature's AI moves to
`State_Dead` and stops, and `_verifyCombatState` refuses attacks from a
dead or incapacitated NPC.

### 5j. Lairs never spawn — fix needs testing

Tatooine has lairs in the database (two with a count of 25, spawning
anywhere in the region from about -2200,-4700 to -1500,-3950), and they are
loaded and queued, but none ever appeared: `LairObject::handleState` only
counted down the initial spawn delay in `State_LairUnspawned`, and nothing
then called `spawn()` or moved the lair on. Now, when the countdown runs
out (3 to 6 minutes after the zone starts), the lair and its first wave of
creatures go in the world (`Lair ... spawned` in the log). Locally 34 lairs
had spawned after 7 minutes, without errors.

The creature AI was the other half (5f): nothing ever moved a creature out
of idle, so creatures never fought back, roamed or attacked. Now
(`AttackableCreature::_think`, each tick):

- attacked, a creature fights back: it runs at its target (its
  `creature_stalking_speed`) and attacks in its weapon range;
- an aggressive creature (`creature_is_aggressive`) attacks a player who
  comes within `creature_attack_range`;
- it gives up when its target dies, is incapacitated or is further from
  its home than `creature_stalking_max_distance` (64 m without one) plus
  its reach, then walks home and leaves the players alone on the way;
- with players within 64 m it wakes up and roams (`creature_is_roaming`),
  and dozes off again when they leave.

The tutorial's bandit is left to its script. Log lines: `Creature ...
fights ...`, `Creature ... gives up and goes home`.

### 5k. Travel tickets to points with an apostrophe were never created — fixed

Buying a ticket from Tatooine to Lok's "Nym's Stronghold" took the credits
but no ticket appeared: `ObjectFactory::requestNewTravelTicket` put the
travel point names into the SQL unescaped, and the apostrophe broke the
query (Tatooine logged the syntax error). Point names are escaped now.

Still open: the ticket is paid for before it is created, so any failure
keeps the credits. Charge on success instead.

### 5l. Travel to another planet by ticket never happened — fixed

At the ticket collector the destination window opened, but OK did nothing.
The ConnectionServer approved the transfer, then the zone saved the
character and stopped: `WorldManager::savePlayer` (rewritten in an earlier
refactor) no longer called back for a zone transfer, so the player was never
handed to the destination zone, and it stored `planet_id=0` instead of the
destination planet. The transfer now stores the position (destination
planet, outside any building), then the attributes, then hands over. The
ticket window's failure paths (surveying or sampling, no matching ticket,
unknown travel point) now log the reason and tell the player instead of
doing nothing. The tutorial's travel uses a different, synchronous path and
was not affected.

### 5h. "Too many commands queued. A command was dropped." — expected

Seen repeatedly while fighting the tutorial bandit and a rill on Tatooine.
The command queue (30 entries) was strictly first in, first out: a combat
command waiting for its cooldown at the front held up every command
behind it, including the non-combat ones the client sends all the time in
a fight, which should run at once. In a long fight they piled up past 30
and were dropped. Now, while the front combat command cools down, the
first non-combat command behind it runs; combat commands keep their order
and cooldowns.

Still seen on the VM with that change, with several Attacks in the
client's queue: non-combat commands were already put ahead of combat ones
when queued, so it is the attacks themselves. The zone now logs what fills
the queue when it overflows (`Command queue full for ...`: how many are
combat commands, the front one, the time to the next combat command, and
whether the queue is scheduled). `docs/COMBAT.md` has the combat review.

Not seen since the combat rework (Nov 2026). When it was seen, the attack
queue was being spammed on purpose: past 30 queued commands the client is
told one was dropped, which is the queue's limit working, not a bug. The
log line stays for diagnosis.

### 5g. No explosion when the tutorial debris is destroyed — fix needs testing

The script now plays `clienteffect/combat_explosion_lair_large.cef` on the
debris when it is destroyed (`docs/TUTORIAL.md`).

## Login

### 6. "Not allowed to create any more characters" — fix needs testing

The client shows this when the ConnectionServer (which character creation
connects to) refuses the account or reports no free slot. Causes found and
fixed:

- The LoginServer cleared `account_authenticated` after every character
  delete, so the account counted as logged out until the next login.
- The ConnectionServer refused any account still marked logged in
  (`account_loggedin`), which it clears only when it notices the previous
  client has gone (up to the 60 s session timeout). Seen on the VM:
  refused after logging out and in and after restarting the client, fine
  a little later. A reconnecting account now takes over its stale session,
  and every refusal is logged with its reason in `connection.out`.
- Characters were counted differently from the character list (which
  needs a `character_appearance` row), so half-created characters could
  use slots invisibly; an account with no characters got a NULL limit.
  The count now matches the list.
- The login check ran two async queries and handled them in arrival
  order; they could be swapped. One query now.
- The LoginServer had the same stale-flag problem one step earlier: it only
  accepted a login while the account was marked logged out
  (`account_authenticated = 0` and `account_loggedin = 0`), so after killing
  the client the client said "The Login Server is currently not available"
  until the old session timed out (seen on the VM: three failed logins,
  then success). A correct password now logs in; the ConnectionServer
  replaces the stale session. An old LoginServer session timing out no
  longer clears the authentication of a newer login of the same account.

## Protocol

### 7. Unhandled client messages — open

| Server | Opcode | Notes |
|---|---|---|
| ZoneServer | 0x6B9E5323 (1805538083) | at zone-in and on reconnect; not from the client but the ConnectionServer's `ClusterClientConnect`, which the zone handles before it looks for a handler; harmless |
| ZoneServer | 0x0F5D5325 (257774373) | at zone-in; not defined anywhere in the source |
| ChatServer | 0x48F493C5 (1223988165) | `CommoditiesItemTypeListRequest`, the bazaar's list of item types (it was taken for `CmdSceneReady`, 0x43FD1C22); its handler is not registered. The original client's type filter is complete without an answer (Dec 2026) |

The logs print opcodes in decimal; printing them in hex would make them
easier to match against protocol documentation.

## Data

### 8. Startup data warnings — open

- Tatooine: `Unable to load spawn regions with id: 8` (another path then
  loads `8 Creature Spawn Regions`) and `Unknown group [5]` (an object with a
  category the zone doesn't recognise is skipped).
- `SpawnRegionFactory::requestObject` reads `spawn_regions.mission` with
  `getUInt(9)`, but column 9 of its SELECT is `parent_id` (`mission` is
  column 10). Looks like an off-by-one.

## Memory

### 63. Eleven zones ran the VM out of memory — fixed (config, not a leak)

Seen on the VM (Nov 2026, 7.3 GB RAM, 4 GB swap): with all eleven zones up
the kernel killed a zone every few hours ("Out of memory: Killed process
... (ZoneServer)"). Each planet zone held 650-700 MB with no players on.
The VM's `config/general.cfg` had `heightMapResolution = 1`: every zone
keeps its planet's height map in memory, 15361 x 15361 heights, about
450 MB at 1 m against 113 MB at 2 m and 50 MB at 3 m (the default). At 2
the zones start at 315-370 MB and stay flat when idle; a test zone at 3
settled at 260 MB. `build_server.sh` keeps existing configs, so an old
setting stays until changed by hand. The VM now has 16 GB and setting 2.

Confirmed on the VM (Nov 2026): logged in and warped between planets, the
zones stayed flat (within 1 MB over the hour).

### 10. A tutorial ZoneServer grew to 6.2 GB — fix needs testing

Looting all from a corpse (the tutorial bandit) put the zone in an endless
loop: `ObjectController::lootAll` advanced its iterator only for objects
that were not items, and nothing removed the item from the corpse's
inventory, so it requested a new copy of the first item for the player
again and again. Every request queued a database job: the zone grew by
about 400 MB a minute, stopped answering the player (still in combat, no
chat, loot window gone, back to character selection), the VM swapped,
links timed out after 60 s (issue #1 may be the same) and the kernel
killed the zone. Caught with heaptrack on the VM: 1.74 GB from
`Database::executeAsyncSql` via `requestNewDefaultItem` from `lootAll`.

Fixed: loot all loops over a copy of the corpse's items, takes each one out
of the corpse's inventory and frees it, and stops when the player's
inventory is full. Taking a single item by dragging it now frees the
temporary item too.

Keep the memory log running during testing to catch anything else:

```bash
nohup bash -c 'while true; do echo "$(date +%T) $(ps -o rss=,args= -C ZoneServer | tr "\n" " ")"; sleep 60; done' >> ~/zone-mem.log 2>&1 &
```

## Cosmetic

### 9. `MessageFactory Heap at <garbage>` log lines — open

Every server prints this with a meaningless number (e.g. `7.27059e+31`);
the value being printed is not initialised or not a heap figure.

---

## Windows

### 11. Zones crashed on Windows as soon as an NPC moved at negative coordinates — fixed

`zmap::_getCellId` converted a negative float position straight to an
unsigned integer, which C++ leaves undefined. GCC happened to wrap it, and
adding half the map size wrapped it back to the right grid cell, so Linux
worked; MSVC did not, the index left the lookup table and the Tatooine zone
died with an access violation right after startup. It now converts through a
signed integer and clamps to the grid (the same cells as before for every
position on the map). `zmap::addRegion` stored region positions in unsigned
integers too, which put regions starting at negative coordinates in the
wrong cells on Linux as well.

### 12. Bugs found by MSVC warnings — open

The first Windows build warns about code that is wrong on every platform
(GCC does not warn at the project's warning level):

- `CloningTerminal.cpp:183` passes the `Database` object where the SQL
  expects the schema name (`%s`), so choosing a cloning facility runs broken
  SQL.
- Fixed: `TradeManagerChat.cpp` passed the galaxy name twice, so the auction id
  in the query was the wrong argument (bazaar auction lookup; #3d).
- `StateManager.cpp:47-49`, `GroupObject.cpp:263` call `empty()` (a test)
  where `clear()` was meant.
- `AttackableCreature.cpp:999`, `MissionManager.cpp:1189-1446` use
  uninitialised variables (`destination`, `mission_start`, `mission_dest`).
- Fixed: `OCAdminHandlers.cpp`, `OCCharacterSheethandlers.cpp` read narrow
  strings with wide formats; the planet's name of the admin warp was not
  bounded to its buffer either.
- Fixed: `HashString.cc`, `anh/hash_string.cc` store a 32-bit hash in a
  pointer (harmless, now said explicitly).

To fix with the warning cleanup in phase 3, or sooner for cloning when that is
tested.

### 13. `build_server.ps1 -Solution` with a side-by-side older MSVC — open

A generated Visual Studio solution builds with Visual Studio's default MSVC,
which can be an older one installed side by side, while vcpkg's libraries
use the newest; linking then fails. The Ninja build is not affected.
Workaround in `docs/WINDOWS.md`.

## Zones and scripts

### 14. Tatooine crashed once while a character loaded in — fix needs testing

Seen once on the Linux VM; the log ended without a reason and it did not
happen again under `./server.sh debug -g`. One candidate, found while adding
script events: when an object left the world, `zmap::RemoveObject` erased a
region that no longer existed from the object's region list and then called
`onObjectLeave` on it anyway, through a null pointer. It now skips that
region. If a zone crashes again, run it under `debug -g` and keep the log.

### 15. Scripts' `print` output never reached the logs — fixed

Lua's `print` wrote to stdout, which the servers buffer into the log file;
the buffer was never written before the server stopped, so script messages
(`WeatherController v.0.2` and the like) were lost. `print` now goes through
the server's logger and appears in the zone log as `[script] ...`.

### 16. Server-side regions never matched (cities, badges) — fixed

Found when `region_entered` did not fire in Bestine. The region map
(`zmap`) treated every region as a rectangle with its corner at
`planet_regions.x/z`, with width and height swapped, so nobody was ever
inside a city and badge squares were shifted by half their size. It also
stepped grid rows by 410 cells where a row has 411, and `RemoveRegion`
(camps) never removed anything.

Fixed: regions follow the convention the no-build check already used:
x/z is the centre, `width` 0 makes a circle with `height` as its diameter,
otherwise a width x height rectangle around the centre
(`IsPointInRegion`, `GetRegionBounds` in `Utils/MathFunctions`, unit
tested).

City areas: the cities' rows were the larger no-build areas (Bestine 750 m
radius), not the areas the client names. Migration 003 gives Tatooine's
cities the client's own circles from `datatables/clientregion/tatooine.iff`
(Bestine 375 m), generated with `tools/client/city_regions_sql.py`; the
no-build rows are unchanged. Confirmed on the VM: Bestine's entry and exit
match the client's messages, and the Lars homestead badge is awarded.
Still to do: the other planets (their client files are needed), and the second circle the client draws for Mos Eisley
and Mos Entha (the server has one area per city).

### 17. Corpse loot can't be moved from the opened container — fixed

Seen on the tutorial bandit. Loot all works; opening the corpse's
container shows the items, but they can't be moved to the inventory. The
single-item path changed with #10 (dragging an item frees the temporary
copy); check that path first, with `tutorial.out` from a drag attempt.

The events confirm it is the server: picking up items from the opened
bandit corpse (`object_used menu_id=10`, three tries on two items) raised no
`item_transferred`, so the transfer never completed.

Cause: the transfer first asks whether the player may take things out of
the item's container (`ObjectController::checkContainingContainer`). A
creature's inventory is not in the world's object map, and that branch
only accepted the player's own inventory, so every pick-up from a corpse
was refused (loot all takes another path). It now also accepts a dead
creature's inventory when the player has loot rights, the same check as
the corpse's loot radial.

Loot all then put the items in the inventory but left them showing on the
corpse: the corpse's loot window sends its items to the player without
registering the player as watching the corpse's inventory, and taking an
item only told registered watchers. The looter is now told directly,
for loot all and for single items. Others who had the corpse open (a
group) still see the old contents until they reopen it. Confirmed on the VM:
single items drag out of the bandit's corpse, and loot all empties it.

Creature corpses (womp rats and the like) hold credits only: the server
never puts items in them, and neither guide lists item loot for creatures
(the 2003 tables have no loot column, the 2004 ones meat, hide and bone,
which come from harvesting). `loot_groups` and `loot_templates` exist in
the database but nothing reads them, and their rows are placeholders
(group 1, used by the womp rats, holds Tusken boots). Credits are
10-34 at random for every creature (`NonPersistentNpcFactory`), not from
any source. Creatures did drop small amounts of credits pre-CU (as
remembered by a player of the time), so the credits stay; the amounts are
still to be sourced.

### 18. Combat is slow (debris, bandit, Tatooine creatures) — partly fixed

Destroying the debris and killing the bandit take much longer than in the
original. Probably their HAM against a new character's damage with the
limited combat we have; check the debris and bandit stats in the data
against the client and recordings before changing them.

Tatooine: the database had copied the womp rat's stats (1000 HAM, 90-110
damage) onto its smaller relatives, so a novice fighting a lesser desert
womp rat (Prima 2004 p. 180: level 5, 140-170 HAM, 45-50 damage) faced a
creature six times too tough; the rill had 500 health (p. 182: 180-220).
Migration 006 sets the womp rat (p. 184: level 10, 810-990 HAM, 90-110
damage, 356 XP), the lesser desert womp rat and the rill from the guide.
The womp rat itself was nearly right: it is a level 10 creature, a hard
fight for a novice. Still to do: the other creatures as their pages come
(greater desert and variegated womp rats are not in the pages at hand),
and the tutorial's debris and bandit.

The combat rules (`data/script/combat/rules.lua`, `docs/COMBAT.md`) replace
the fixed 67% hit, the random pool and the 2 s attack: hit chance from the
weapon's range modifiers, skill mods and postures; damage on one pool,
mostly health; the weapon's own attack speed. Migration 007 gives the
weapons their ranges in metres and new characters the noob CDEF (50-80,
p. 392). Next test: a novice with the noob CDEF against a lesser desert womp
rat and a womp rat, and the bandit.

### 19. The bandit survives his own grenade — fixed

The pirate's lines (`newbie_convo` `pirate_taunt3`, "A GRENADE!", then
`pirate_taunt4`, "This grenade is defective! Oh no!") set up his death by
his own grenade; here he keeps fighting. The script throws it when either
side runs low (200 HAM) or after five minutes of fighting: the lines, the
explosion, then `die()`, which is also how he dies in normal combat. Next
test: does the grenade go off, and does he fall? Confirmed on the VM: the
lines, the explosion, and his corpse.

### 20. A line of stormtroopers in the tutorial's first room — to check

The database places 36 stormtroopers in the first cell of the tutorial
station (`persistent_npcs`, parentId 2203318222960). The original
project's data put them there, not the script. Check against recordings
of the live tutorial and remove or thin them with a migration.

### 21. Racing ahead in the tutorial got it stuck — fixed in parts 1-2, parts 3-9 need testing

The script armed each check (container open, chat, food, client reports)
only when it reached that step, so anything the player did earlier was
missed and the script waited for it forever: the drum in room 2, after
which the officer handing over the weapon would not talk. Parts 1 and 2 now
run on events and check what the player has already done
(`docs/TUTORIAL.md`); confirmed on the VM, racing through rooms 1-2 to the
end of the tutorial. Parts 3-9 now run on events too, setting the
sub-states C++ checks (the weapon, the release documents, the
Quartermaster) as soon as the player arrives. A first run on the VM went
through, but the mission officer refused the first time: the gate waited
for the trainer room's narration. Gates are now set on every tick from the
room the player is in, whatever the script is doing, and a step the player
has gone past stops waiting (`docs/TUTORIAL.md`).

### 22. No welcome mail after the tutorial (and no mail from zones) — fixed

The original sent new players a welcome letter and a letter for their
starting profession (`newbie_tutorial/newbie_mail`). None arrived here.
`Tutorial::sendStartingMails` sends them when the player picks a
destination, to the ChatServer (`opIsmSendSystemMailMessage`), whose
`_processSystemMailMessage` looked up the recipient's name with a query
whose result nothing handled (`ChatQuery_QueryFirstName` had no case), so
the mail was dropped. Every mail a zone sends went the same way: bank wire
transfers (`sendBanktipMail`) and bazaar instant sales too. It now goes
through `ChatManager::sendSystemMailMessage`, the path the ChatServer's
own structure and auction mails use, which stores the mail and tells the
player if online. Also fixed: the mail leaked when the recipient was not
found, and `sendStartingMails` leaked its message object.

Then the mails arrived with an empty body. A system mail's body is a
reference into the client's string files, sent as binary out-of-band
data in the mail's attachments, and those were stored in a `utf8mb3`
`TEXT` column through a `TEXT` parameter of `sf_MailCreate`: bytes that
are not valid UTF-8 (`FF FF` in the header) are refused or mangled.
Attachments are now a `BLOB` (migration 005, the function, the schema),
and the ChatServer sends them as `_binary` literals. Player mail with
attachments (waypoints) went through the same column.

Still empty after that. The newbie mails and the bank wire mails now use
`common::OutOfBand`, the builder system messages use. `atMacroString`,
which they used before, was thought to be wrong too (it writes 0 where the
other writes the number of packages). It isn't: the original client shows the
bazaar's mails in full, two texts and a waypoint in one (#90, Dec 2026).
What had emptied them were probably only the two faults below.

And reading them back: the database layer copied raw fields (`DFT_raw`,
the mail's attachments) with `strncpy`, which stops at the first zero
byte, and UTF-16 has one in nearly every other byte. No attachment ever
came back: not the system mails' bodies, not a waypoint a player attached
(seen on the VM: plain player mail worked, the reply's attachment was
missing). Raw fields are now copied whole, up to the field's size.

And storing them: `escapeString` ignored its length and passed the bytes
to the connector as a C string, so an attachment was stored as its first
byte. Shown with the database layer and MariaDB: the welcome mail's body
(124 bytes) came back as `01` and zeros; it now comes back identical. Only
the mail attachments pass bytes with zeros; for every other caller (names,
text) the result is the same as before. Mails stored before this fix stay
empty; new ones open whole.

Confirmed on the VM: a new character's welcome and profession mails show
their full text, and a player's mail with a waypoint attached arrives with
it. Still open: the `newbie_mail` prompt on arrival.

Still to add: the client's prompt for it, `system_messages:newbie_mail`
("You've received a message.  Press the letter-icon..."), on arrival.

## Fixed while getting the servers running

For reference; details are in the commit messages on `phase2-db-installer`.

- Collation errors on MariaDB 11.5+ (`Illegal mix of collations`).
- Server config and Lua script file names that only matched on Windows
  (case-insensitive file systems).
- Stack overflow loading Naboo's spawn regions.
- Servers started in the background were stopped by the shell (SIGTTOU).
- ChatServer start-up race that left the galaxy "Loading...".
- A malformed client command (`getattributesbatch`, emotes, mood) crashed
  the zone; commands now fail individually.
- LoginServer crashed after a character was deleted (missing `break`).
- Characters with a surname could not be deleted: the character list sent
  "First " (the surname was commented out, the space was not), so the
  client's "delete <name>" check could never match what was typed.
- NPC and creature posture changes never reached clients (only players'
  did), so killed creatures stayed standing.
- Killed creatures never disappeared from clients: since the 2015
  "Backports" commit, `WorldManager::destroyObject` no longer removed
  creatures from the world, so no destroy was sent. The tutorial debris
  died on the server but stayed on screen.
- Targets brought to exactly 0 health were neither incapacitated nor
  killed (only going below 0 counted), so the tutorial debris stayed at 0
  and the script waited forever.
- Tutorial zone crashed in the item room when the script showed "open me"
  over the drum: fly text cast its source to a creature (null for a
  container). Fly text in instances also only reached grouped players.
- Missing `sp_DeleteMail`; SQL procedures broken by earlier bulk edits.

### 23. Harvesting a creature corpse does nothing — fix needs testing

A Novice Scout (skill 31, `outdoors_scout_novice`) with loot rights gets
"harvest corpse" and harvest meat, hide or bone on a creature's corpse
(`AttackableCreature` radial), but `ScoutManager::handleHarvestCorpse` is
empty: nothing is harvested. The creature data names the resources (the
womp rat: `res_meat` Carnivore Meat, `res_hide` Bristley Hide) with
`harvest_qty` 0. The 2004 guide's creature tables give each creature's
meat, hide, bone and milk type and quantity; harvesting belongs with the
scout's review, and the quantities with the creature transcription.

Now (`ScoutManager::handleHarvestCorpse`): a Novice Scout with loot rights,
within 10 m, harvests the corpse once. Harvest meat, hide or bone takes
that part; Harvest corpse takes one the creature has, at random. The
amount is the creature table's quantity (migration 011:
`creature_meat_qty`, `creature_hide_qty`, `creature_bone_qty`) plus 1% per
point of the `creature_harvesting` skill mod, and earns as much scout XP
(`rules.harvest`, reconstructed). It goes into the inventory as the
planet's current spawn of that type (wild meat on Tatooine:
`meat_wild_tatooine`), topping up a container of the same resource first.
The radial's harvest meat/hide/bone entries now hang under Harvest corpse
(their parent index pointed at a missing entry). The greater desert and
variegated womp rats have no quantities yet (the 2003 table lists no
resources), so they yield nothing. Milking: #290.

### 26. Sampling into a full resource container records the wrong amount — fixed, to test

`ArtisanManager` (sampling): when a sample overflows a container of the
same resource, the container is filled to its maximum and the rest goes in
a new one, but the database update writes the overflowing total, not the
maximum, so the container holds more than it can after a reload. Found
while writing the scout harvest, which does not share the bug.

Fixed (Dec 2026): the update writes the maximum. To test: sample into a
container near full (the frog's resources), relog: the full one shows its
maximum and the rest is in a new container.

### 27. Items can't be put in the bank — fixed

Found in the step 2 test pass (T40, Nov 2026). Joining a bank, depositing
and withdrawing credits work, but the bank terminal's item box (the safety
deposit container) does nothing: `TreasuryManager::bankOpenSafetyDepositContainer`
is empty. Pre-CU banks stored items as well as credits.

Fix (Nov 2026): the bank object (id = character + 4) is already created
for its owner at login with the other equipped objects, so **Bank Items**
now loads what is stored in it (items, resource containers and containers
whose parent is the bank) the first time, then opens it. Items move in and
out by dragging, through the ordinary transfer, which saves the new parent.
Moving into or out of the box needs the box opened this session, a bank
terminal within 16 m, and membership of this planet's bank ("You are not a
member of this bank." otherwise). Quitting a bank is refused while the box
holds anything. The box holds 100 items: reconstructed, not from the client
(the client's bank template may say otherwise); `Player_Bank_Capacity` in
the zone config changes it.

First test: after joining, the terminal still offered Join Bank and no
Bank Items. The bank terminal kept the first menu it built, from before
the join, for every player (`Object::ResetRadialMenu` does nothing); it
is built for each request now. Confirmed on the VM (Nov 2026): the bank
menu and the safe deposit box work.

### 28. Missions were switched off — back on, needs testing

Found in the step 2 test pass (T33-T35, Nov 2026): the terminals answered
"Missions are currently disabled, do not report this as a bug". The
original team had made every mission handler (`OCMissionHandlers.cpp`)
send that message and return before the mission code, with no reason
recorded. They run again, with checks added where the code assumed a
terminal, mission bag, datapad or bank existed. Setting `Missions_Enabled`
to `0` in `config_server` switches them off again.

The first test crashed the zone at the first mission list: the mission
manager itself was never created, its `Init` commented out in
`WorldManager.cpp`. It is created again on every zone but the tutorial,
and the survey check that calls it is guarded. Mission names
(`mission_names`) exist for Tatooine only; the mission givers are still
the original placeholder list in `MissionManager.cpp`.

With the manager back, missions listed, showed their details and were
accepted to the datapad with a waypoint, but every distance was thousands
of kilometres. The random offset divided `rand()` by 32767, MSVC's
`RAND_MAX`; glibc's is 2147483647, so on Linux "50 to 500 m" reached about
29,000 km. It uses `RAND_MAX` now. The same search found the NPC choice of
deliver, entertainer and survey missions always rolling 1 and testing it
with `=` (so always the first NPC), loops that never ended when fewer than
two suitable NPCs were near the terminal, a division by zero for a
terminal without destroy missions, and shuttles' start-up timing always
0. All fixed.

Two more switched-off pieces:
- Looting with a destroy mission in the datapad hung the zone: what was
  left of the old "loot near the target completes the mission" code looped
  over the missions without ever moving past a destroy mission. Removed.
- Talking to a deliver or crafting mission's NPC did nothing: the check
  was commented out of the conversation handler. It runs again.

Destroy missions spawned nothing at their waypoint, so they could not be
completed. They now work as remembered from pre-CU: the waypoint is 20-60 m
from the target; within 128 m of it, the mission's lair spawns and the
waypoint moves to the exact location; destroying the lair completes the
mission and pays its owner. The lair does not respawn. The lairs were two
fixed-position templates in `lairs` (1, womp rat rocks; 2, rill nest), on
Tatooine only; since Dec 2026 every planet's missions use its own lairs and
camps, by level (docs/SPAWNS.md, "Near the players").
Missions also clear their scheduled check when deleted: an aborted recon
mission left the scheduler calling a deleted mission.

Confirmed on the VM (Nov 2026): a destroy mission's waypoint moved to the
lair as the player came close, the rill nest was there, destroying it
completed the mission and paid 3,546 credits. The test showed two lair
bugs, for every lair, not just missions' (fixed, to retest):
- Attacking a lair never called its creatures: `requestLairAssistance`
  and the creatures' lair-assist code were never called. An attacked lair
  now calls its living creatures that aren't fighting, as a pack does.
- Lairs took combat states (knockdown, stun, blind, intimidate, posture
  changes). Attackable objects (lairs, debris) take none now.
Retested on the VM (Nov 2026): the lair's creatures came to defend it, and
the combat music stopped once they were dead.

The next test (Nov 2026) found every terminal listing the same kind of
mission, and no deliver missions. Two causes (fixed, to retest):
- Crafting missions were given no title, description or creator. The
  mission delta sends only the fields that are set, so the client kept the
  previous list's text: crafting missions showed as destroy missions. They
  now take theirs from `mission_npc_crafting_neutral_easy` (50 missions).
- Deliver missions looked for two NPCs within 30 m of the player, which a
  terminal rarely has, and gave up. They now look within 1,500 m, as
  crafting missions do. The spatial index's range search turned out to
  stop at about 150 m (three grid cells) whatever range it is given, so
  deliver, crafting and entertainer missions now go through the zone's
  NPCs instead, taking outdoor townsfolk only. The log then showed 127
  candidates and still no mission: the loop that picks the two NPCs tests
  whether a position is still (0,0,0), and the position started
  uninitialised (glm does not zero a vec3), so it never picked one. It
  worked at the first terminal by luck. Crafting and entertainer missions
  had the same fault.
Confirmed on the VM (Nov 2026): a deliver mission listed in Bestine, picked
up and delivered. For later: its NPCs are any outdoor townsfolk, so they
don't fit the mission's text (an Imperial officer's cake went to a Jabba
thug); pre-CU deliver missions spawned their own NPCs for the mission.

The other kinds, tested in the step 2 pass (T43, Nov 2026):
- **Recon** (scout terminal): accepted, waypoint 50-500 m from where it was
  taken (inside the city, here); completed within 20 m of it (confirmed).
- **Crafting** (artisan terminal): works like a deliver mission, talk to
  the first NPC and then the second; nothing gives a schematic or checks
  that anything was crafted. Pre-CU, the first NPC gave a mission
  schematic and parts, and the crafted item was handed to the second.
  Built and confirmed in game (Nov 2026): accepting lends the part's schematic (it
  shows in the crafting tool's list); the first NPC hands over its three
  components; the second takes the finished part from the inventory (not
  from a bag inside it) and completes the mission. Aborting or failing
  takes the schematic back. From the client: the five schematics
  (`draft_schematic/item/quest_item`: attunement grid, current
  alternator, feedback controller, output governor, power regulator),
  their slot names and parts. Reconstructed (migration 021): one part per
  slot, complexity 5, no experimentation or XP, a schematic group no
  skill grants. Assembly uses the player's general assembly mod, and a
  schematic with no resource slots no longer divides by zero when
  averaging malleability (it would have crashed the zone). The
  `fs_craft_puzzle` schematics are later (patch_10) and left out.
- **Survey** (artisan terminal): `checkSurveyMission` completes it when a
  survey of the named resource reads at least the mission's efficiency
  more than 1,024 m from the terminal. The first test asked for Class 1
  Radioactive, which wasn't spawned: the mission picked any mineral type.
  It now picks a mineral spawned on the planet (fixed, to retest). The
  efficiency asked for (30-70%) still ignores how rich the spawn is.
- **Entertainer** (entertainer terminal): accepted, performed at the
  waypoint, never completed. Switched off since the original import: the
  calls that start the mission's timer when a performance starts
  (`checkMusicianMission`, `checkDancerMission`) and the one that
  completes it when the timer buff ends (`missionCompleteEntertainer` in
  `Buff.cpp`) were commented out. Back on (fixed, to retest): performing
  within 20 m of the waypoint starts a 10-minute timer (music had 1
  minute), and when it ends the mission completes if the player is still
  performing there; otherwise it says so, and performing there again
  starts a new timer. The timer buff has no icon, so a system message now says when it
  starts. Missions in the datapad don't survive a server restart. The
  first retest ran 15 minutes without completing: the timer has icon 0,
  like other internal buffs, and `AddBuff` deletes a buff whose icon the
  player already has unless it is stackable, so the timer was thrown away
  at once. It is added as stackable now (fixed, to retest). The next retest
  started the timer, but the musician ran out of action ("You are too
  tired to continue playing music") in the same second the 10 minutes
  ended, and the mission, which required the player to be performing at
  that moment, didn't complete. Now stopping early cancels the timer at
  once (with a message), and at the end the mission completes if the
  player is still at the spot; a stop in the last two seconds still counts. The
  retest after that ran 11 minutes without completing: the buff scheduler
  runs a copy of each buff (`addBuffToProcess`), so the buff that ends is
  never the mission's own and the pointer check never matched (probably
  why the original authors commented it out). Asking the timer whether its
  time was up didn't work either: the global tick it measures against
  counts a once-a-second task and falls behind real time, so at the real
  10 minutes it still had time left, and an abort later completed the
  mission and then crashed (the abort's buff removal ran the completion,
  which deleted the mission the abort was still using, and the buff was
  deleted twice). Now the ending copy is matched to the mission's timer by
  its start tick and length, the early-stop grace uses real time, and an
  abort detaches the mission from its timer before removing the buff and
  no longer deletes it itself. Confirmed on the VM (build 2fcf713): the timer started at
  23:02:24 and the mission completed at 23:12:24, paying 1,458 credits.
- Entertainer missions put their spot on a random outdoor townsfolk NPC
  (the generator borrows an NPC's position), so every one lands on or
  next to someone. Pre-CU sent the entertainer to a venue or a spot in
  town ("the patrons at this establishment"). With the deliver missions'
  NPCs, for later.
- Survey missions showed "Unknown Planet" in the mission list's Start
  column: they set a start but no destination, which the list shows. The
  destination is now the spot where the mission was taken; the list shows
  "0m to the N" now. Confirmed on the VM: a survey mission completed. For
  a later pass: give each survey mission its own distance from the start
  (the 1,024 m now fixed in code), and show it in that column.
- Aborting an entertainer mission part-way no longer crashes (confirmed).
The accepted mission's datapad entry (description, creator, payment,
difficulty) was filled in; the empty one seen earlier was from a mission
generated by the faulty code.
A mission that can't be generated is now left out of the list (an old
refresh count) instead of showing stale text.

### 31. Harvesters extracted per hour, not per minute — fixed, to test

Found in the step 2 test pass (T29, Nov 2026): after about 20 minutes, a
harvester with a rate of 1.87 held 0.65 units, so its hopper still looked
empty. `sf_HarvestResource` added `rate / 60` every minute, which made the
rate units per hour, 60 times too slow.

The rate is per minute: the swganh wiki's "Harvester Operation (Game
Mechanics)" (oldid 54941) has output per minute = extraction rate * density,
and players' FAQs of the time on the official forums say the same (rate 4 on
25% gives 1 unit a minute). Those were only read in a web search's excerpts,
their pages didn't open; the printed guides were not at hand.

Changed 23 Dec 2026 (migration 138): the whole rate every
minute. The last minute only fills up what is left, so a hopper stops exactly
at its size (it could go over by a minute's harvest). Fractions add up as
before, and harvesters that were running go on with what they hold. Less than
one unit of a resource that is no longer dug for is thrown away; that was
always meant, but the statement compared the wrong thing and did nothing.

The window shows the size of the structure's own hopper now, the one it stops
at, not a fixed 3,000.

**Rates and hoppers by size** (23 Dec 2026, migration 139 with the new
ZoneServer; not tried in the game). Every harvester dug at 3 and held 3,000,
small or heavy: all deeds said so, the zone didn't even read the rate, and what
was crafted went into two other attributes (`extractrate`, `hoppersize`) that
were shown on the deed beside the 3 and 3,000 and never used. Now crafting and
experimenting set the deed's own `examine_extractionrate` and
`examine_hoppersize` ("Base Extraction Rate", "Storage Capacity"), placing copies
them to the structure, and redeeding back. The rate of the part it is made with
(mining unit, pumping unit, harvesting mechanism) is added, as the swganh wiki
says ("Heavy Harvester Crafting (Game Mechanics)", oldid 53309); two parts in
one slot count once.

| | Base rate, crafted | Hopper, crafted | Not crafted |
|---|---|---|---|
| Small harvester | 1-5 | 25,000-50,000 | 1 / 25,000 |
| Medium | 2-6, part 1-5: to 11 | 50,000-75,000 | 3 / 50,000 |
| Heavy | 3-7, part 2-7: to 14 | 100,000-150,000 | 5 / 100,000 |
| Wind generator | 4-10 | 25,000-50,000 | 4 / 25,000 |
| Solar generator | 6-15 | 50,000-75,000 | 6 / 50,000 |
| Fusion generator | 6-12, part 2-7: to 19 | 100,000-150,000 | 8 / 100,000 |

The ranges were in the crafting data all along. Their upper ends are the highest
rates in SWGCraft's guides (5, 11, 14, 10, 15, 19; read only in a web search's
excerpts). The archived architects' FAQ of the official forums has lower ones
(4, 10, 13, wind 9, solar 8, fusion 14), as what is usually reached or from an
earlier publish. "Not crafted" (character builder, tests) is our choice: the
lowest value of the range, the part's included.

- **Harvesters and deeds from before** go up, never down: to the "not crafted"
  value of their size, or to what was crafted plus the part's lowest rate (what
  the part really had isn't stored). Small ones keep their 3, though a new one
  has 1. Only values of exactly 3 and 3,000 are touched, and what is running goes
  on at the new rate.
- The deeds of the **heavy and medium gas and chemical harvesters placed each
  other's building**, so the heavy ones took the power, maintenance and lots of
  a medium one. The two deeds of a kind changed rows in `structure_deed_data`:
  the zone places the building whose type is the row's `id`, and shows and
  charges the one in `StructureType`, so the two columns have to stay the same
  for harvesters. Corrected for what is placed from now on; a structure that
  stands keeps its building, and gets the better values of the two.
- Two typing errors in the crafting data: the small gas harvester's hopper began
  at 2,500 and the medium vaporator's ended at 70,000; the others of their size
  have 25,000 and 75,000.
- A value the deed lacks comes from the structure type now. Before, the structure
  got the value read before it and lost those after it.
- Two more in what experimenting on Storage depends on: the heavy mineral
  harvester counted malleability twice and shock resistance once, the small
  flora harvester malleability and unit toughness alike. Now it is one part
  malleability and two parts unit toughness, as for all the others, on the wiki
  and in what the client is told for these two.
- `harvester_resources.quantity` is a DOUBLE: a FLOAT has steps of 1/64 at
  131,072 units, too coarse for a slow harvester in a full hopper.
- Heat resistance and flavor were mixed up in all crafting: the zone's
  `ResourceAttribute` had 4 as flavor and 5 as heat resistance, the crafting
  data (`draft_lists_datatypes`) and the client have them the other way round. A
  quality a resource doesn't have is left out, so harvesters, weapons and ship
  parts didn't count heat resistance, and food and the bio-engineers' tissues
  didn't count flavor. Checked with a light ore mining unit and travel biscuits:
  the best reachable values are now what the weights give.
- Four schematics (the advanced chitin segment, the Ithorian guardian gloves,
  the C12 grenade, a Hutt light chassis) also weigh 11, bulk, which resources
  don't have: the zone read past the end of the resource's qualities. It is left
  out now (not tried in the game).

Open:

- The crafting tool doesn't check a component's kind (#5h): with a modified
  client a mining unit fits into any component slot, and each one adds its rate.
- The client is told the wrong qualities for Storage in two schematics
  (`draft_experiment_lists`): cold resistance for the small chemical harvester,
  cold resistance and unit toughness for the heavy flora one. What counts is
  right.
- A factory's hopper size (1,500-4,000 when crafted) is shown on its deed and
  used for nothing: its output hopper takes 100 things, whatever they are.
- All harvester deeds say 30 an hour for maintenance. Medium ones are charged 60
  and heavy ones 90 (`structure_type_data`), which the status window shows.
- The server takes any current resource for a harvester, also of another kind
  than it can dig for; only the client's list keeps to its kind.

### 29. Houses could not be renamed from their terminal — fixed

Found in the step 2 test pass (T31, Nov 2026). The house terminal's
Structure Management menu had no way to name the house (harvesters and
factories have Set Name on their own radial), and `/nameStructure` only
took the building itself as target, which can't be targeted from inside.
The terminal now offers Name Structure, and `/nameStructure` also works
with the terminal targeted from the same room. The command also read the
typed name with `sscanf` into an unsized buffer; it now only checks its
length (the name is entered in the rename window).

Confirmed on the VM (Nov 2026): a house renamed from its terminal.

### 30. No sign outside a placed house — fixed for the Tatooine houses and the guild halls; other types to check

Found in the step 2 test pass (T31, Nov 2026). Pre-CU houses had a sign by
the door showing the house's name. The code that made one is commented out
in `StructureManager::_handleStructureObjectTimers`: it put a street sign
at a fixed offset from the house whatever its rotation, and the sign was
not saved, so it would be gone after a restart. A proper sign needs each
house type's sign position and model, saved with the house.

Built (Nov 2026): the ZoneServer puts a sign up whenever a house enters the
world (zone start, and when construction finishes), and takes it down with
the house; renaming the house puts it up again with the new name. It is
not saved. The models are the client's (`object/tangible/sign/player/
shared_house_address.iff` and its `_corellia`, `_naboo`, `_tatooine`
versions, by the house's style). Where it stands is per house type in
`house_sign_placement` (migration 022: offset in the house's frame and a
heading, turned with the house); the client's house templates mark no
place for it, so every offset is a first guess (3 m right, 8 m ahead; 12 m
for large houses), to correct from screenshots. `HouseObject::mSign` was
never initialised; it starts empty now.

First test (Nov 2026): the sign came up beside the door of a Tatooine
small house, on the ground and edge-on. Mounted on the wall with
migration 023: 2.5 m up, turned 135 degrees, for every house type (chosen
on the Tatooine small house). Then turned 180 degrees (migration 024) so
its wall post is against the wall and the board stands out, matching
screenshots of pre-CU Tatooine houses: confirmed on the VM for the
Tatooine small house, with the Tatooine sign (`thm_sign_tato_hanging`).
Other types' offsets still to check.
Next test: houses built before this (a large Tatooine house) and guild
halls had no sign. Guild halls weren't in the table: added (migration
025, first-guess offset). The large house is, so the zone log now says
for each house whether it got a sign and, if not, its template
("House signs: ..."), to find out why.
It had one, inside the walls: the log gave each sign's position. Renaming
a house now re-reads its type's placement before putting the sign up
again, so a position can be tried without a restart. Tuned that way and
confirmed on the VM (migration 026): the Tatooine large house, the
Tatooine guild hall and the generic guild hall. Still the first guess:
the Naboo, Corellia and generic houses and the other Tatooine styles.
Reading the sign (the client's Read) did nothing; it now shows the
house's name in a window (to test). The menu item's number is logged
("House sign ...: menu item") to record what the client sends.

### 32. Zone and chat servers crashed after "Lost connection to MySQL server" — fixed, to retest

The chat server crashed overnight (Nov 2026), and a ZoneServer crashed
when a manufacturing schematic was made for a factory (T30). Both
backtraces end in `Database::process` freeing a query's result, the zone's
inside `mysql_stmt_close` in libssl after "Lost connection to MySQL server
during query".

The cause was ours, from the change to prepared statements (#24): each
database worker thread has its own connection, but results are freed on
the main thread after the worker has moved on to its next query. Freeing
a prepared statement's result sends the server a close over that
connection, so two threads used one connection at once, which garbled it
and crashed. Plain queries' results don't talk to the server when freed.
A prepared statement's result now keeps its worker, and its connection,
until it is freed, as multi-result (stored procedure) results already did.

Retested on the VM (Nov 2026): all the servers ran through a day of
testing and an idle afternoon without a crash.

### 33. Chat server crashed when a harvester's maintenance ran out — fixed, to retest

Found on the VM (Nov 2026): the chat server crashed in
`StructureManagerChatHandler::handleDatabaseJobComplete` after logging
"Out of range value for column 'condition'". A harvester had run out of
maintenance and its owner's bank couldn't cover it, so
`sf_HarvesterUseMaintenance` lowered the structure's `condition` below
zero. The column is unsigned, so the update failed, the query returned no
result, and the handler read the row count of a result it didn't have.

- `sf_HarvesterUseMaintenance` stops `condition` at 0 (run
  `mmoserverdb/setup.sh update-procedures`).
- The chat server's structure handler skips a failed query, as the
  zone's handlers that use prepared statements already do. Other handlers
  that don't check for a failed query remain; each would crash the same way
  if its query failed.

The log also showed "Record has changed since last read in table
'structure_attributes'": MariaDB 11.8's snapshot isolation refusing an
update to a row another server changed in the same moment. That query
fails and runs again at the next maintenance interval.

### 34. Factories count condition the other way — moot

Found while fixing #33. `sf_FactoryUseMaintenance` treats a structure's
`condition` as damage, rising to the maximum ("condition is actually
damage"), while the C++ (`PlayerStructure`), the chat server's mails and
`sf_HarvesterUseMaintenance` treat it as health falling to 0. A factory
left without maintenance would show as healthier as it decays, and be
condemned at full condition. Moot since #39: factories are charged by
`sf_HarvesterUseMaintenance` like every structure, which treats condition
as health; `sf_FactoryUseMaintenance` was never called and still isn't.
Correction (Dec 2026): the zone does read `condition` as damage, and a new
structure starts with 0. See #88, "No structure decays".

### 35. Character select shows a galaxy as online while its zones load — open

Raised in the step 2 test pass (Nov 2026): the character select screen's
server status reads online as soon as the login server is up, even while
the zones are still loading and a login would fail or wait. It should say
the galaxy is loading until the zones are ready. For later.

### 37. OK on a list window with nothing selected crashed the zone — fixed

Found in the step 2 test pass (Nov 2026), teaching another character: OK on
the teaching window with no skill picked sent row -1, and
`PlayerObject::handleUIEvent` looked it up unchecked (`std::out_of_range`,
the ZoneServer aborted). About fifteen list windows index their rows the
same way (teaching, travel and ticket collectors, insurance, dances and
music, the character builder, the factory's schematic list). `UIListBox`
now treats OK with no valid row as Cancel, before any handler sees it,
except for the factory's Remove Schematic (a third button that needs no
row) and the structure status window (its OK is Refresh).
Confirmed on the VM (Nov 2026): OK on the teaching window with nothing
picked just closes it.

### 38. Image design session crashed the zone on a new hairstyle — fixed, to retest

Found in the step 2 test pass (T38, Nov 2026): the changes went through,
then the ZoneServer aborted on `assert(false)` in
`ContainerManager::registerPlayerToContainer`, from
`EntertainerManager::applyHair`. The old hair was removed with
`destroyObjectToRegisteredPlayers`, which looks the object up in the
world's object map; hair isn't there, so no watcher was unregistered from
it. The old hair was then deleted, leaving the watching players with a
dangling pointer, and the new hair, often at the same address, was
"already known". `applyHair` now unregisters the old hair from every
watcher (which also destroys it on their clients) before deleting it.

The retest showed the fee never worked: with a fee set, the designer's
Commit stayed greyed out, because the customer's offer never reached the
designer (their window showed Offered Credits 0, and the client only
enables Commit once the offer covers the fee). The server sent every
update to the customer, the customer's own included, and built it from the
receiver's change list, which is kept on the customer. Updates now go to
the other side of the session, built from the customer's changes (fixed,
to retest). Without a fee, the session completed and the credits offered
were paid.

Retested on the VM (Nov 2026): a new hairstyle with a 50-credit fee; the
offer showed on both sides, the designer committed, the customer accepted,
the hair changed, no crash, and the designer got 50 Image Designer
experience. Still open, minor: opening a second session on the same
customer straight away shows them bald in the designer's preview, with
"You are already in the process of an Image Design action". The new hair
reuses the old hair's object ID (customer + 8), which the designer's
client may still hold as destroyed; to look at if it matters.

### 39. Structures were barely charged maintenance, and factories no power — fixed

Found in the step 2 test pass (T30, Nov 2026): a factory ran for hours,
filling four crates of small glasses, and its maintenance pool stayed at
the 50 credits put in ("50/hr" on the status window).

`structure_type_data.maint_cost_wk` is per week: the status window divides
it by 168 for the hourly rate (a factory's 8,400 is 50/hr). The chat
server charges every structure hourly with `sf_HarvesterUseMaintenance`,
which took a 336th, half the hour's charge, which rounded to nothing,
and compared the pool with the weekly rate. Rewritten: each hour it takes
the hourly rate from the maintenance pool; when the pool runs out the
owner's bank pays the rest (as before); with nothing left, harvesters and
factories stop and the structure loses condition, `decay_rate` percent of
its maximum per unpaid hour (a factory lasts about 17 hours, a small
house about 33; reconstructed, not from a source). Tested on a copy: 120
credits in the pool paid two hours, the bank's 30 the third, and in the
fourth the factory stopped and fell from 1,000 to 940.

Factories now use power: the hourly power check charges running
factories their `power_used` with `sf_FactoryUsePower` (it existed but
was never called), and mails the owner when one stops for want of power.

The structure mails (out of maintenance, damaged, condition zero) never
went out: their 24-hour throttle read `lastMail < now + 24h`, always true.
It reads the right way now.

Since 23 Dec 2026 the owner of a harvester gets a mail too, and the mails say
which structure it is and where (#73).

Confirmed on the VM (build 3162f7e): a running factory's maintenance pool
went from 18,665 to 18,615 and its power from 19,008 to 18,958 in the
hour.

To check against the guides: whether the bank paid for maintenance
pre-CU, and how fast an unpaid structure decayed. The fall from 1,000 to 940
was tried with a condition of 1,000 set by hand; a new structure has 0 and
loses nothing (#88).

### 40. Idle servers use a lot of CPU — fixed

Found on the VM (Nov 2026, `sar` over a night with no players): about 25%
of four cores went to kernel time and 9-10% to user time, flat, with the
servers running under `debug -g` and nobody logged in. Most likely the
servers' main loops poll their sockets with very short sleeps instead of
waiting for packets. To measure per server (`pidstat -u -p <pid> 60`) and
fix after the step 2 pass. Not the cause of the VM freeze on 18 November:
memory, swap and CPU were flat up to the last sample at 04:00, so it is
put down to the host PC (the VM runs in VirtualBox on it). A long run on a
rented cloud VM would rule the host out (ROADMAP, Parked).

Running all eleven zones at once (Nov 2026, testing lairs on every planet)
froze the 4-core VM: each zone spent half its time waiting for a CPU, with
about 13% system time against 4% user. The socket read thread's `select`
waited 250 microseconds, under a comment saying 250 ms, then slept 10
microseconds: about 4,000 wake-ups a second per socket with nothing to read.
It waits up to 10 ms now (select returns as soon as a packet arrives).
Measured on an idle ConnectionServer: 24% of a core before, 8.5% after,
system time down from 12% to 3.5%. What is left is each server's 1 ms loops
(the main loop and the socket write threads, about 5,000 futex wake-ups a
second): the write threads could wait for work instead; to do if the
retest still shows the zones crowding the VM.
The retest did (four zones at about 14% of a core each, 10% of it system
time). A zone's main loop and each socket write thread now wait 5 ms
between passes instead of 1 ms (the schedulers keep their own time;
packets wait at most that much longer). Measured on an idle tutorial zone:
11% of a core before, 3.5% after; the ConnectionServer 8.5% to 5% (its
own main loop still runs every 1 ms, as does the chat server's).
Retested on the VM (Nov 2026): four zones idle at 5-13% each (the rest is
their creatures' AI), and all eleven zones run together at 4.5-7.5% each
once loaded, about 65% of one of the four cores in all. Memory is the next
limit: about 0.5-0.65 GB per planet zone, 5 GB for all eleven.

### 41. Crafted values didn't become the item's stats — fixed for weapons and armour

Found in the step 2 test pass (T27, Nov 2026): two CDEF carbines, one
assembled only and one after a failed experiment. Each tooltip shows the
template's stats (Damage 25-50, Attack Speed 3.5, Condition 100/100),
identical on both, and below them the crafted results as extra attributes
(Minimum and Maximum Damage, Attack Speed, Wound Chance, Condition
1000/1000, the special move costs), which differ. So crafting and
experimenting compute values but don't apply them to the item's real
attributes; combat most likely uses the template's. The crafted values
also look unscaled (Attack Speed 35.78 for 3.578 s). To fix: map each
crafted attribute onto the item's own (damage, speed, range, wound chance,
condition, costs) with its scale, and drop the duplicates. To check from
the guides: a plain experiment failure lowered the values here; pre-CU, as
far as we remember, only a critical failure did.

Experimenting itself works: with Engineering I and the matching station,
the experimentation step came up after assembly.

Fixed for weapons: when a prototype is made, and when a manufacturing
schematic's template item is stored (factories copy it), `applyCraftedStats`
copies each crafted value onto the weapon's own attribute, the one
`CombatManager` reads, in its units (attack speed in tenths of a second
becomes seconds), and removes the crafted duplicate (new
`Object::removeAttributeIncDB`, which also drops it from the display order
and the item's row): minimum and maximum damage, wound chance, attack
speed, the range modifiers, the three attack costs, and unit integrity as
the condition. Attack speed and the attack costs are lower-is-better:
experimenting now moves them down their range (`modifyAttributeValue`).
Harvesters and generators write to their own attributes since migration 139
(#31). Armour since migration 150, which also converts the pieces there are (#83).
Other kinds of crafted item (food, clothing...) keep their crafted
attributes as before; their mapping is still to do, kind by kind. Weapons
crafted before this keep both sets.
Confirmed on the VM (build b0ff0c5): an experimented CDEF carbine shows
one set of stats (damage 22-45, speed 4.14, wound 4.33, ideal range 43,
costs 9/20/9, condition 1005/1005). Still shown twice: the item's
condition (the 100/100 at the top comes from the object itself, the
1005/1005 below from the attribute). Since #97 one follows the other, and
it is shown once.
A third carbine, after a great success, confirms it: its crafted values
rose (Maximum Damage 46.71, Minimum 22.85, Unit Integrity 1012.68 against
43.11, 21.05 and 952.68 without experimenting) while the template block
stayed at Damage 25-50, speed 3.5. Its crafted Attack Speed also rose
(37.46 against 35.78); if that is the time between attacks, a success
should lower it, so the attribute may be the wrong way round too.

### 42. ConnectionServer crashed overnight on a missing message — fixed, to retest

Found on the VM (Nov 2026), after a night idle with a client that had
connected and reconnected: SIGSEGV in `Message::ResetIndex` (this=0x0)
from `Service::Process`. The loop asks the session how many messages are
waiting and then takes that many; the count read the queue's size with no
lock while the socket thread was adding to it, and `getIncomingQueueMessage`
checked the size before taking the lock, so the loop could take a message
that wasn't there. Both now hold the session's lock, and the loop stops at
an empty queue. The same code runs in every server.
Not retested: overnight runs on the test VM have had mixed results that
look like the host (#40), so long runs wait for a separate machine
(ROADMAP, Parked).
On the VM (Nov 2026), all the servers then ran about 19 hours, idle and
with a client connecting, without a crash.

### 43. Camps have no terminal, and their layout and chair look wrong — basic and improved camps done; the larger camps parked for players' input

Found in the step 2 test pass (T39, Nov 2026): a basic camp placed with
its tent, torches, decorative campfire and chair, but no camp terminal,
so it can't be checked or disbanded. The code is there (`CampTerminal`,
with Status and Disband, spawned by `ScoutManager::createCamp` from the
camp's rows in `structure_item_template` marked as a terminal); the data
isn't: no camp has a terminal row, and `terminal_types` has no camp
terminal. To fix with a migration: the camp terminal's template (its name
from the client: `tools/client/tre.py list <client>
'object/tangible/terminal/*camp*'`) in `terminal_types`, and a terminal
row in each of the six camps' layouts. The layout itself looked off (a
basic camp lists only the campfire and the chair; the furniture positions
were server data pre-CU, so a screenshot of each camp type is the best
source), and the character sat on the chair oddly (it may be placed as a
decoration rather than as a seat).

A look through the client found no template named for a camp terminal.
To settle before building: what pre-CU camps offered for status and
disbanding (a terminal under another name, or the camp's own menu).

Settled (Nov 2026): the client has it under the camp objects, not the
terminals: `object/tangible/camp/shared_camp_control_panel.iff`.
Migration 019 adds it to `terminal_types` and gives each of the six camps a
terminal row, so the camp spawns its control panel with Status and Disband
(owner only). Its spot, 2 m right of and 3 m ahead of where the camp is
placed, and its −45° turn (migration 020, chosen in a test placement)
are reconstructed. Status and the panel were confirmed in game, and a
guest gets Status but not Disband. The terminal kept the first menu it
built, for everyone (`ResetRadialMenu` does nothing by default), so which
one a player saw depended on who opened it first; it is built per
request now; confirmed on the VM: the owner gets Disband, a guest doesn't. Layout: each camp's model is a client POI
(`object/building/poi/shared_scout_camp_s0`–`s5`) that brings its own tent
and furniture; the server adds only the basic camp's campfire and chair
(item rows), which may double what the POI already has. Still open.

Placed on the VM (Dec 2026): the client's pieces (tent, two torches, cot,
pots) were together, but the campfire and chair stood well apart from
them. The POI has no appearance of its own: its
`clientdata/poi/shared_scout_camp_s0.cdf` places the cot, two kitchen pots,
a portable stove, the tent and two camp lights at offsets from the camp
(listed in migration 111), so the fire and chair don't double anything.
Two faults put ours elsewhere: the camp was sent turned by (0, 1, 0, 1),
not a unit quaternion, which turns the client's pieces while our rows are
plain world offsets; and each item took the player's facing. The camp is
now unturned, items keep their row's facing, and migration 111 puts the
basic camp's fire, chair and control panel among the client's pieces,
matching a 2003 screenshot of a basic camp (the swganh wiki's Camping
(Skill Modifier) page; RECONSTRUCTED spots). To test: a basic camp has its
fire in front of the tent by the pots, the chair facing it. The other
camps' control panels (2, 0, 3) are offsets in the same frame now and may
need moving once each camp is seen.
Placed on the VM: the frame was right (each piece at its offset), but the
cot's far end ran into the fire; the .cdf's yaw turns the other way from
the one assumed. Migration 112 moves the fire to (0.8, 1.5), between the
pots and the back light, and the chair behind it facing it.
Placed again: the cot is longer than allowed for and still touched the
fire. Migration 113 puts the fire at the camp's front (-0.3, -0.5), the
chair to its right facing it and the control panel further out (-2.5, -1.0).
Placed again: the fire and chair looked right; the panel stood too far out
(in a 2005 screenshot it is just in front of the tent). Migration 114 puts
it at (2.3, 0.3), before the tent's door.
It stood against the tent's wall; migration 115 puts it where the tester
stood in game, (2.1, 1.3), turned toward the fire.
Confirmed on the VM: the basic camp looks right. Sitting in its chair put
the player on the ground at the chair, facing as before: `/sitServer` with a
chair moved the player there but never set the chair state
(`CreatureState_SittingOnChair`, by which the client seats a player in a
chair) nor turned the player. It now sets the state and gives the player
the chair's facing (the chair found at the position the client sends). To
test: sitting in a camp chair seats the player in it, facing the fire.

The other camps (Dec 2026): the improved camp's own pieces were right, but
it had no fire (only the basic camp had a campfire row). From the five
camps' .cdf files (listed in migration 116), migration 116 gives the
Elite, Improved, Luxury and multi camps a campfire at the clear ground
nearest each camp's centre (the improved camp's where its four chairs face)
and moves every camp's control panel clear of the furniture, facing the
fire. The Quality camp has its own cooking fire (a roasting spit) and gets
none. The chairs settle the .cdf's yaw: facing (sin h, cos h). To test:
each camp has its fire among its pieces and its panel clear of them.
Placed on the VM: the improved camp looked right, but its chairs couldn't
be selected or sat on: they are the .cdf's, drawn by the client with no
server object. Migration 117 puts a server chair (camp_chair_s2) on each of
the four, at the .cdf's position and yaw. No other camp's .cdf has chairs.
The Elite camp's fire was off; migration 118 puts it where the tester stood
in game, (3.0, -0.2), and its control panel beside it.

The camp deeds and the camps' names didn't match (structure_deed_data
against structure_type_data). Ordered by the skill each kit needs, the kits
place the layouts in order (Basic s0, Multi s1, Improved s2, Quality s3,
Elite s4, Luxury s5), and the wiki's High Quality, Field Base and High Tech
Field Base screenshots match s3, s4 and s5: the deeds were right, four
names (shown on the control panel) were not. Migration 119 fixes the names
and adds what the screenshots show and the .cdf files lack: six folding
chairs round the High Quality camp's fire, and four white chairs round each
of the High Tech camp's two tables with a campfire near them (its roasting
spit stands well away). The Field Base screenshot shows no fire; migration
116 gave its camp one, kept unless it looks wrong.

Parked (Dec 2026). Confirmed on the VM: the basic camp (fire, chair,
control panel at spots chosen in game) and the improved camp. The larger
camps' own pieces come from the client and are right, but where the server's
fire, chairs and panel go in them rests on a few period screenshots, and the
tester has no memory of those camps. To revisit with players who camped
pre-CU: for each camp, stand where a piece belongs and read the client's
debug window (Player World), as was done for the basic camp. Also seen: the
multi camp's panel is named "Multipersonal Camp Kit" (`item_n:camp_multi`,
the kit's name; `camp.stf` may have no name for the camp itself).

The Tatooine guild hall (T32) placed with no guild terminal; the generic
one (after #48) has a Guild Management Terminal. It was outside of the
Tatooine hall's rooms; since migration 350 it stands in the lobby, and
guilds are built (#282).

### 44. A vehicle wouldn't move after mounting again — fixed

Seen twice in the step 2 pass (Nov 2026), the second time after sitting
in a camp: the player mounted the speeder and it stayed put, with the
HUD's posture icon not standing. `VehicleController::MountPlayer` set the
riding state but left the posture as it was, and the client doesn't drive
a seated or kneeling rider. Mounting now stands the player up first.

### 45. Placing an instrument crashed the zone — fixed, to retest

Found in the step 2 test pass (entertainer missions, Nov 2026): using a
Nalargon from the inventory (it places a temporary copy) logged "You have
an error in your SQL syntax ... near 'swganh.JOIN attributes'" and the
ZoneServer crashed in `FactoryBase::_buildAttributeMap`. The
non-persistent item factory's query read `INNER %s.JOIN attributes`
instead of `INNER JOIN %s.attributes`, so it always failed, and the
attribute map read the missing result. The query is fixed, and
`_buildAttributeMap` (shared by every item factory) loads the object
without its defaults if a query fails, instead of crashing.

The instrument's default attributes in the database are placeholders:
condition "###/###" and an owner of "Players Name here (Needs code)". Small
data to fix with a migration.

### 47. A musician doesn't hear their own music — fixed

Found in the step 2 test pass (Nov 2026): playing the Nalargon, the
musician's own client plays no music; another character listening hears
it. Pre-CU, the performer heard their own performance. Most likely the
performer's own client isn't sent what the listeners get (the performance
id, or listening to themselves). To look at.

Fixed (Dec 2026): the client plays a performance's music only for those
listening to the performer; starting a dance set the dancer listening to
themselves, starting music didn't. It does now. To test: play an
instrument; you hear it, and so does a listener. Confirmed on the VM (Dec 2026).

### 48. A generic guild hall wasn't placed, and its lots were lost — fixed

Found in the step 2 test pass (Nov 2026): placing a generic guild hall
with 5 lots free built nothing and left the character with 0 lots.
- `StructureManager::HandlePlaceStructure` listed the Corellian, Naboo and
  Tatooine guild hall deeds but not the generic one, so its placement
  fell through and nothing was built.
- The deed took the lots when placement mode began, before anything was
  placed (the client doesn't say when the player presses Escape), so any
  placement that didn't finish, or was refused, or was on the wrong
  planet, lost them.
The generic guild hall is placed like the others now; the deed only checks
the lots, and they are taken when the structure is placed and given back
if placement fails there (the database can't make the structure, a deed with
no placement, a city hall without the skill; without a height map none are
taken); pressing Escape out of a
placement now keeps them (confirmed). Lots are counted from the
structures owned at login, so relogging gave back the lost ones anyway.
The first retest crashed the zone on placement: the command map binds
`HandlePlaceStructure` to `gStructureManager` before the manager exists,
so the handler runs with a null `this`; the new lots check called
`getDeedData` on it. It goes through `gStructureManager`, as the rest of
the handler does.
Confirmed on the VM (build b0ff0c5): the generic guild hall placed, with a
Guild Management Terminal inside.

### 46. /tip bank refused with "bank" first — fixed, to retest

Found in the step 2 test pass (Nov 2026): `/tip bank Obitwo 100`, and
`/tip bank 100` with the player targeted, both answered "You may only /tip
or /tip bank to other players". The handler only recognised "bank" as the
last word (`/tip Obitwo 100 bank`, pre-CU's own order). It now accepts it
anywhere.
Confirmed on the VM: `/tip Obitwo 100 bank` sent the credits to the other
character's bank.
Storing the speeder and calling it again freed it (the player was
standing by then), which fits.
The retest disproved that part: the client (the server's command check)
refuses to mount while kneeling or sitting, correctly, but after standing
up and mounting, the speeder still didn't move; storing and calling it
again frees it. Still open. A refused state change (such as becoming a
rider) sent its "You cannot transition from this ... state" message to no
one; it now goes to the player and is logged with the states, to find
what blocks it.
A cleaner reproduction followed: call the speeder, mount and drive,
dismount, mount again, and it won't move; nothing was refused. Mounting
sets the vehicle's MountedCreature flag directly and sends it; dismounting
cleared it through `removeActionState`, which leaves it set if the
removal is refused (that was only a debug log line, a different one from
the search). With the flag still set, the second mount changed nothing the
client could see. Dismounting now clears the flag directly and sends it,
mounting clears a stale one first so the change is always seen, and a
refused removal is logged and told to the player. Confirmed on the VM:
mount, dismount and mount again, and the speeder drives each time.

Also seen, to check against the guides before changing:
- `/imagedesign` opens the window with no prompt to the other player.
- Changes can only be committed inside an image designer's tent. That is
  the client's rule; the server doesn't check it.
- "Time until committable" reads Ready at once: the session timer isn't
  sent.

### 36. Factories never got their schematic on Linux — fixed, to retest

Found in the step 2 test pass (T30, Nov 2026): a factory said "Schematic
%TT has been inserted into the station", started, and made nothing; in the
database both factories had `ManSchematicID = 0` and were switched off.

The factory commands built their SQL with `%I64u`, Microsoft's printf
notation for a 64-bit number. glibc reads it as a 32-bit `%u` 64 characters
wide, so only the low half of each ID reached the database: inserting a
schematic updated no factory, and starting or stopping one changed nothing.
Sixteen uses, all now `PRIu64`: the factory commands (start, stop, insert
and remove a schematic, the schematic's details, discarding a hopper),
making a house private or public, and saving where a moved item or
resource container was put (`OCCommonHandlers.cpp`), so items moved in
the world may not have kept their place across a restart on Linux.

Also fixed: the message now names the schematic (`%TT` was never filled).

Confirmed on the VM (Nov 2026): the schematic linked, the factory ran and
its output hopper held a crate of 4 small glasses a few minutes later.

Opening the schematic slot of a factory that holds a schematic then
crashed the client, with no crash log. That window adds a third button
(Remove Schematic), and the buttons' PackSize and PackLocation properties
were declared with one value but written with one per button number (two
for Use, three for Remove), so the client read the rest of the window out
of step. Never seen before because no factory had held a schematic on
Linux. Each property now has its one value. Confirmed on the VM: the
window opens, and Remove Schematic returns the schematic to the datapad.

Removing the schematic didn't stop the factory: the zone kept it running
(the database switched it off at its next step, silently, for want of a
schematic). Removing it now stops the factory as Stop Manufacturing does
(fixed, to retest).

Still open:
- **Factories don't use ingredients** — built, to retest. A manufacturing
  schematic's ingredients are now stored when it is made (migration 018,
  `manufactureschematic_ingredients`: per slot, the resource or the
  component's item type and, for an identical component, its serial, and
  the amount one item takes). `sf_FactoryIngredients` checks the input
  hopper before each item and takes the ingredients after the item is
  made; without them the factory stops (return 4) and the owner gets a
  "Factory stopped" mail, as for a full output hopper (2). List
  ingredients on the factory's menu shows them. Limits: components are
  single items in the hopper (not crates), and schematics made before this
  have no ingredients recorded and keep producing for free. The zone
  learns that the database stopped a factory when its menu is next
  opened (below). First test (Nov 2026): a new schematic recorded its
  ingredient and List ingredients showed it ("100 units of Osheig"), but
  some resource stacks, all gemstones and every newly split stack, were
  refused by the input hopper. `Object::mCapacity` was never initialised,
  and resource containers never set it, so it held garbage; the transfer
  check refuses an item whose capacity isn't below the container's as
  "too bulky". It starts at 0 now. Inserting a schematic also printed
  debug text about schematic and factory masks (tested with `&&` for
  `&`); that is a log line now, and the match is enforced since migration 141 (#5h). The retest worked in the database: one large glass made, the
  100 Osheig taken (the container at 0), then the factory stopped and
  mailed its owner. The zone still showed 100 in the hopper:
  `ResourceContainer::upDateFactoryVolume` took a `BString` where
  `TangibleObject`'s takes a `std::string`, so it never overrode it and the
  amount read back on opening the hopper was dropped (taking the stale
  stack out could have written 100 back). It overrides it now. And the
  factory's menu re-reads its running state from the database each time
  it opens (the chat server stops it there), updating the work animation
  if it changed; the menu just opened can still be one step behind. Confirmed
  on the VM: the hopper showed 0, the menu offered Start, and two more
  glasses came out before it stopped and mailed again. An emptied resource
  container is now deleted by `sf_FactoryIngredients`, and opening a
  hopper removes any container or item the zone still holds there that
  the database no longer lists (run `setup.sh update-procedures`).
- The factory functions turn a factory off without a word when something
  they need is missing (return 3), and the chat server ignores the return
  code.

### 49. Examining a creature lists its internal stats — fixed

Seen while testing Tatooine's lairs (Nov 2026): examining an eopie lists
each HAM attribute (Health, Constitution, Action, ... 455), To Hit, Stalker
0, Deathblows 0, and its meat, hide and bone types. These are the server's
creature attributes, most of them not marked internal. As far as we
remember, pre-CU examine showed far less for a creature; to check against
the guides' screenshots, then mark the server-only ones internal.

A pre-CU screenshot of the live game (an ancient reptilian flier's examine
window, found Nov 2026 in the swganh wiki's image collection) shows what it
listed: Armor Rating; Special Protection (Kinetic, Energy, Heat, Cold,
Acid, as percentages); Effectiveness (Blast, Restraint); Vulnerability
(Stun, Electricity); Aggressive, Stalker, Tamable (Yes/No); Hide Type, Meat
Type; Deathblows (Yes/No); Ferocity; Difficulty Level; Special Attack 1 and
2. No HAM values, no To Hit. So: mark the HAM, to-hit and other server
values internal, show these fields, and send the yes/no ones as Yes/No
rather than 1/0. The armour and resistance values are in the guides'
tables where given.

Fixed: the zone sends a creature's examine as that list
(`AttackableCreature::sendAttributes`): Armor Rating, protections that are
not zero, Aggressive, Stalker, Tamable, hide and meat types when it has
them, Deathblows, Ferocity when it has one, Difficulty Level (its level)
and Special Attack 1 and 2 ("---" for none). Migration 052 adds Tamable and
the special attacks from the guides' tables to the lair creatures, named
as the guides name them ("Stun Attack"). The window shows the client's names for
them since Dec 2026 ("Blinding Strike", `AttackableCreature::specialAttackName`). The guides give no armour for
creatures, so they show "None". To test: examine a lair creature.

Confirmed on the VM (Nov 2026): a juvenile and a canyon krayt dragon examine
with exactly these fields and the client's labels.

### 50. A level 120 krayt dragon is "no match" for a master marksman — fixed

Seen at the Krayt Graveyard (Nov 2026): a juvenile canyon krayt dragon
(level 120 in An Empire Divided's table, sent as the creature's level)
examines as "Combat Difficulty: *** ... is no match for you", to a master
marksman. Pre-CU, a krayt dragon was far beyond any one player. Lead: the
server sends every player's level as 0 (`PlayerObjectFactory` sets
`setCL(0)`); pre-CU a player had a combat level from their combat skills,
and the client's difficulty rating compares the two. To find how the
client rates difficulty and what level a player should send, then fix.

Fixed: a player's combat level is now worked out as pre-CU (the swganh
wiki's "Combat Difficulty Rating" page): 500 plus the private combat
difficulty skill mod of the equipped weapon's kind, a level per 100, at
most 25 (`docs/COMBAT.md`). It is sent at login and travel and again on
equipping a weapon or gaining or dropping a skill. A master marksman with
a carbine, pistol or rifle is level 11, so a level 120 krayt is red. To
test: the krayt cons red and examines as beyond you; a womp rat green.

### 51. Killed far from a town: no clone window — fixed

Seen at the Krayt Graveyard (Nov 2026): killed by a giant canyon krayt
dragon, the player lay as a corpse and no clone window opened. The window
lists the cloning facilities found within 8,192 m of the player, and the
graveyard is further than that from all of them, so the list was empty and
nothing opened. Fixed: it lists the planet's cloning facilities wherever
the player is (`WorldManager::getCloningFacilities`); the same 8 km search
moved a player who logged out dead to a facility, and is fixed the same
way. To test: die far from any town; the window offers the closest
facility.

Confirmed on the VM (Nov 2026): killed at the graveyard, the window offered
the closest facility and the player cloned there.

### 52. A corpse stays in combat and cannot /peace — fixed

Seen with #51: the dead player still showed in combat, and Peace answered
"You cannot transition from this Action state". Incapacitation and death
lock state changes, and the combat state was cleared after the lock, so
the clear was refused. Fixed: the states are cleared, and the client told,
before the posture changes, at incapacitation and at death. To test: be
killed; the combat icon goes and no "cannot transition" message shows.

Confirmed on the VM (Nov 2026): no messages at death or cloning.

### 74. States and fights that never end on screen — fixed, to test

Found reading the code (Dec 2026), not seen in the game first:

- A state that ran out (stunned, blinded, dizzy, intimidated, bleeding,
  berserk) was switched off without telling any client, so its icon stayed.
  One that ran out while the player was crafting was refused and stayed for
  good. Now a state that is over always ends, and the player and everybody
  around get the state delta.
- All of them but Berserk were saved with the character and came back at the
  next login, without a timer. They are cleared now when the character is
  loaded. A player who reconnects while the character is still in the world
  (`Zone_Player_Logout` seconds) keeps them, with their timers running.
- A state given again keeps the later of the two ends (reconstructed).
  Incapacitation, death and loading the character also end its timer, the
  bleeding and Berserk's bonuses.
- `/endduel` left the opponent in combat, and so did a player who logged out
  in a fight, once the character was gone. The same after one of two
  duellists made peace and then left the zone or travelled: the end of a duel
  now takes both off each other's defender lists. An attack on an opponent
  who left the world takes them off the list too.
- A fight that ended while a player was berserk left them in combat, and so
  did the blow that felled the last opponent: the command queue put the
  attacker back into combat after it.
- `/peace` while berserk gave the fight up and then stayed in combat. It is
  refused at once now, as the command table says.
- Peace ends by the creature's id: the timer kept a pointer to a creature
  that could be gone.

`ActionState::CanTransition` also read the denied postures and locomotions as
if they were states, so a berserk player couldn't enter combat ("You cannot
transition from this Action state" with each attack), and nobody could be
stunned, blinded or made dizzy while crafting. Fixed with the states' effects
(docs/COMBAT.md, "States"), to test.

Still open: outside a
duel (Special Forces), an opponent who makes peace and travels on the same
planet stays on the other's defender list until that one uses `/peace`.

### 75. Specials without any wait, and one for everybody — fixed

Found while timing Strafe Shot 2 (Dec 2026). Whether a command waits for the
attack before it was read from the client's sequence number alone (bit
0x40000000, "normal priority"). A changed client that left the bit out fired
six queued specials at once. The original client sets it for every attack
(all 195 attack commands are "normal" in its command table), so now only
peace, stand, kneel, prone and three commands without a handler may run ahead
(`isNormalPriority`, ObjectController.cpp).

Multi Target Shot asked for no ability and fits every weapon: anybody could
use it at 2.5 times the damage. Migration 145 gives it an ability no skill
grants. Tested with two scripted players: refused for a novice; six Strafe
Shot 2 with a T-21 at 95 rifle speed come 1.5-1.65 s apart; kneeling still
happens at once.

### 76. Only one player got the experience for a kill — fixed, to test

Found reading the code (Dec 2026). The player or the group with the most
damage took all of it, evenly split over the weapon types used and the
group's members, whatever each had done; who helped without a group got
nothing. Heavy weapons, flamethrowers and lightsabers earned nothing, not
even combat experience. Now by share of the damage (docs/COMBAT.md,
"Experience"). Loot rights are as before.

### 77. A changed client could act as another player and delete anybody's items — fixed

Found while planning image design (Dec 2026) and reproduced with two scripted
players. Object controller messages (commands, movement, targets, crafting,
missions, image design) name the creature they are for, and the server took
its word: another player could be made to kneel, fight or give things away,
and an NPC named there could crash the zone. A message has to name the player
of the account it came from now (`ObjectControllerDispatch`). The original
client names somebody else once, in a second copy of a customer's image
design accept, which isn't needed.

`/serverDestroyObject` never asked whose the item was. Players may destroy
what is in their datapad, what they carry or have in the bank, and what stands
in a building they administer while they are in it (`_mayDestroy`).

Tested: both attempts dropped and logged, own items still go. To test with the
original client: deleting from the inventory, the datapad, the bank and a
house, riding, trading, image design.

### 78. Image design believed what the clients said — fixed

Found reading the code (Dec 2026). The zone kept only who was in a session
and took the rest from the last message: a customer could accept without the
designer's commit and with changes of his own, a negative offer took credits
out of the designer's bank, the fee was never compared with the offer, and
the changes were made even if the payment failed. Reverted changes, and those
of a cancelled session, came with the next one. The minute that runs after a
commit was never stopped: it ended a session started later, and pointed at
nothing once the designer had left.

The zone keeps the session itself now (`ImageDesign.h`,
`ImageDesignManager.cpp`). Changes, fee and commit are taken from the designer
only, offer and accept from the customer only, each naming the two who are in
it. The designer's changes replace those before, and what he lacks the skill
for is left out: skills, hair styles and palettes are the client's tables
(migration 146), at most 64 entries a list. On the accept there must be a
commit and an offer that covers the fee and that the customer can pay, both
alive, out of combat and within 16 m. A designer who commits again after a
commit makes the customer wait 2 s (reconstructed), so an accept on its way
cannot land on something not seen yet. The payment comes first, the changes
after it, and neither can change zones in between. A session ends with its
timer, also when one of the two logs out, changes the zone or is moved. Stat
migration needs a Novice Image Designer, both in the salon the session started
in, four minutes and no wounds.

The two need not be grouped any more, nor in the same group. The changes of a
slider with a single value could reach the database with rubbish behind them,
so they were gone after the next login, and a session with nothing but a new
hairstyle sent an empty update; both are right now.

Without migration 146 every change and all holo-emotes are refused. What the
changes do, their experience and the targets of a stat migration: #81.

### 79. Marksman commands did nothing, and a tumbling player could not change posture — fixed

Aim, Take Cover and the three tumbles were empty: the command ran for its
time and nothing happened. They work now (docs/COMBAT.md, "Aim, Take Cover
and the tumbles"), and Surprise Shot needs cover.

Found with them (Dec 2026): the posture and locomotion rules went through
their list of refused states and ran on into the refused locomotions, whose
numbers are other things: climbing is also the state Tumbling. Whoever was
tumbling could not stand, kneel or lie down, nor be knocked down. The
action states had the same fault before. The command numbers of Tumble to
Kneeling and the two-handed lightsaber's third hit were mistyped in
`ObjectControllerOpcodes.h`: the first never reached its code. Tumbling was also kept over a
logout; login clears it now with the other timed ones.

### 80. Every hit hurt one pool only, and nine specials always health — fixed

Scatter Shot, One-Hand Scatter Hit, Unarmed Combo, Double Tap and Full Auto
Single had a chance for each pool in `command_table`; the zone took them as on
or off and the rules the first of them, so they always hit health (found Dec
2026). Every other hit went to a single pool as well.

A hit hurts all three now, most the one of the body part it lands on, and the
scatter attacks hit two or three parts (docs/COMBAT.md, "Where a hit lands").
Fights take about 15% longer with plain attacks and 25% with aimed specials;
those nine specials take twice as long as before.

Run migration 147 together with the new ZoneServer: without its column the
zone has no commands.

### 81. Image design made something else than its windows showed — fixed, to test

Found reading the code against the client's data (Dec 2026); migration 149 with
the new ZoneServer:

- A slider with two sides (weight, muscle, most of the face) left both at half
  in its middle, where the clients have none of either. Sliders in steps could
  end one step too low. The maths is in `src/Common/ImageDesignRules.h` now, with
  unit tests, and gives the clients' numbers for every control of every species.
- Men and women had the same heights; they have the client's ranges.
- Ithorian females: hair style, eyebrows, trunk length and two colours changed
  other parts, wrongly or nothing. The colour of a zabrak's horns was saved as
  the one of the eyes: eyes changed that way before stay so until they are
  designed again.
- Going bald under a helmet was undone by the next login, and new hair under a
  helmet lost its colours. So did the second colour of new hair, with the next
  colour picked.
- Holo-emotes: Bullhorns was missing; `/holoemote delete` and `/holoemote kitty`,
  which the help names, did nothing; a deleted one was back after a login. 11 of
  the 16 were not saved when bought and gone after the next login.
- The designer's skills were told in the wrong order.

Experience is the wiki's ("Image Design Experience (Game Mechanics)", read
23 Dec 2026): hair styles, holo-emotes, freckles and a rodian's nose colour 100.
A session gives it once. The wiki has the first change count; the server can't
tell which that was and takes the one worth most. Reconstructed: nothing for a
change the customer had already, nor for a holo-emote he owns with all charges.
Designing yourself over and over gave half the experience each time. A session
costs the designer 66 mind; without that much it was free, now it is refused
(`image_designer:insufficient_mind` in the client).

The targets of a stat migration have to be nine numbers within the species'
limits (`race`) that add up to what the character has. A stat that starts outside
them, as with some ithorian and sullustan professions, may stay where it is.
Impossible targets stored before are not used: the window shows the present stats
instead. A customer without targets, or with those he has already, cannot accept
a migration; before, he paid and nothing happened.

`/imagedesign` without a target did nothing; it is for yourself now. (The refusal
seen with the original client was another thing: the character lay on the ground,
where the client's command table doesn't allow it either.)

### 82. A player who logged in again quickly stood still for everybody else — fixed

Positions told to the players around carried the number of the player's own
client, which starts from 0 at every login. Whoever came back while the
character was still in the world was "older" than what the others had, and they
dropped the positions until the count had caught up (found Dec 2026, two
scripted players). Positions going out have a count of their own now
(`MovingObject::nextOutMoveCount`), which only goes up. It also no longer runs
ahead of the client's count, which made the zone drop a move now and then.

### 83. Worn armour protected from nothing — fixed, to test

All armour had "-" for every damage type, and combat didn't look at what a
player wears. Now the piece on the part of the body that is hit counts
(`docs/COMBAT.md`, "Worn armour"). Migration 150 gives every suit its values, also
the pieces the players have; crafted ones get what they were crafted with.

- Creatures' special protections and vulnerabilities count too, not only their
  effectiveness.
- The combat log shows the damage before the armour now, the number over the head
  what is left. The wearer reads what each piece kept out.
- Found on the way: the padded helmet took the slot of the mission bag, so a
  player who put it on had no missions any more; Ubese pants had no armour values
  at all; the integrity of the Ithorian Sentinel chest plate was crafted as a mind
  encumbrance of up to 50000, that of Mabari boots didn't become their condition; clothes and armour showed their condition twice, once
  as "###/###"; experimenting on durability made armour heavier.

Not done: wear, shield generators (encumbrance is #124, slicing #125), and what segments and
layers add to a crafted suit. The left Ithorian Sentinel bicep is crafted without
encumbrances.

Chest plates had the slot of shirts (`item_types.equipSlots`, `chest1`), so the shirt
went into the inventory when a player put on a chest plate, and the other way round.
Migration 151 gives the armour the slots the client's object templates have
(`arrangementDescriptorFilename`; the TREs up to patch 14): of the 186 pieces 39 were
different.

| Pieces | Before | Now |
|---|---|---|
| 22 chest plates | chest1 | chest2, over a shirt |
| 3 Kashyyykian chest plates | chest1 | chest1 to chest3, hat, mouth, both biceps |
| Ubese jacket (2) | chest2 | with both biceps |
| chitin and R.I.S. bracers (4) | upper and lower bracer | upper bracer |
| chitin, R.I.S. and Mabari gloves (3) | gloves | with both lower bracers |
| chitin and bone helmet | without mouth; hat only | hat, eyes, mouth |
| Ithorian leggings (3) | pants1, pants2 | pants1 |

Vests and jackets had `chest2` already, so they and a chest plate can't both be worn now,
as in the client's data. 22 bodysuits and 3 bustiers go under the armour there and
have `chest1` now; they too had `chest2`. What a player wears that no longer
fits the piece goes into the inventory once, with the migration.

Other clothes still differ from the client's data: most trousers (`pants2` too much),
jackets and robes (which arms), Jedi robes, some dresses, bikinis, the Wookiee shoulder
pads, rings (on both hands at once) and cybernetics.

Tested in the game with two scripted players (Dec 2026): shirt and chest plate on, off and
through a relog, the armour keeping out damage; to test with the original client.

### 84. Nobody blocked, dodged or countered, and Center of Being worked against being hit — fixed, to test

The skills for it were there and nothing asked them. A hit rolls for them now
(docs/COMBAT.md, "Block, dodge and counterattack"), and the clients get the real result:
the code for it, which never ran, would have sent "hit" for all three and a second attack
back at the attacker.

Center of Being took its whole strength off the attackers' chance to hit: a Master
Brawler and Fencer with it (115) was hit 5 times in 100. It adds to the dodges, blocks and
counterattacks instead, and lasts a second for each point of its duration mod, not three.
Food for "dodge" makes attacks miss, as the notes of 17 March 2004 have it.

Default blows with melee weapons and bare hands always showed the same move; they
vary now.

Eight weapons had no weapon group or a wrong one, and so not the defence, the skill or
the specials of their kind. Without a group a weapon could do everybody's specials.
Migration 151 sets it by the client's data, for the ones there are too:

| Item type | Weapon | Before | Now |
|---|---|---|---|
| 2627 | Black Metal Gaderiffi Baton | none | one-handed |
| 2752 | poison grenade | none | thrown |
| 2649 | Blacksun Razor Knuckler | two-handed | unarmed, as the vibroknuckler |
| 2652, 2667 | Curved Nyax Sword, Nyax Sword | two-handed | one-handed |
| 2650 | Savage Blackmetal Mace | two-handed | one-handed (only its folder and base say so) |
| 2766 | Tenloss DXR-6 Disruptor Rifle | carbine | rifle |
| 2324 | Heavy Particle Beam | rifle | heavy weapon |

Thrown weapons (group 1024) counted as bare hands; they have the Commando's
`thrown_accuracy` and `thrown_speed` now, are ranged, and don't block, dodge or counter.

Not done: nothing throws a grenade (`throwGrenade` has no handler), and in the client's
data grenades, mines and the heavy weapons have no slot at all, while they can be held
here. Mines have no group and count as bare hands. All of the table but the
particle beam have no damage or speed values. The lightning rifle is a rifle by its
group, so its own specials (`fireLightningSingle1` and so on, group 512) refuse it (it is
a heavy weapon since #298).

Tested in the game with two scripted players (Dec 2026), the baton too; to test with
the original client.

### 85. A changed client could send the servers' own messages — fixed

Found reading the code for player vendors and reproduced with a scripted player
(Dec 2026). The servers send each other messages through the ConnectionServer
and believe them. A client's message with an unknown number went on to its
zone, and a routing header in its packets was believed too, so it could choose
any server. One message gave 1,000,000 credits, one moved another player's item
into one's own inventory, one sent a mail in the system's name.

The ConnectionServer takes off a client's routing header, sets the connection's
account and drops the messages only servers send, with a line in its log
(`ClientManager::handleSessionMessage`, `src/Common/ServerOnlyMessages.h`). The
original client has no name for any of them: a message's number is the checksum
of its name. **A new message between servers has to go into that list**; a unit
test compares it with the opcode headers.

A bazaar purchase, a bank tip or an answer to `/findfriend` for somebody who had
just left the zone no longer crashes it. The purchase isn't made then.

Tested with two scripted players: each on the list, in 12 ways of packing it
(plain, with a made-up header, grouped, in fragments, unreliable), changed
nothing in the database; login, chat, mail, friends, groups, bank tip, bazaar
and changing the planet by ticket and by command work as before. To test with
the original client. `config_message_routes` still has a row for the server's
register message (0xB88F5166), which now does nothing.

A connection could also change its account: a second `ClientIdMsg` naming another
player's threw him out and spoke for him, and when that connection closed, the
ConnectionServer crashed. It keeps the account it came with now. Tried on the
same two players.

The account of a new connection wasn't checked either: #91.

The lengths in packets: #92.

### 86. Bazaar trades were several separate writes — functions in the database, used since #89

A sale took the fee, moved the thing and completed the listing in three jobs, a
purchase never asked whether the thing was still for sale, still at that price or still
at the terminal, and fetching deleted the listing before the thing had moved. Two buyers
at once both paid; whatever stopped the zone in between lost the thing.

Migration 152 puts it into the database. Each function is one transaction that checks
everything again: credits, thing, listing and a line in the log change together or not
at all. The answer is the id of the line in `trade_log`, or a negative number that says
why not (listed in each function).

| Function | What |
|---|---|
| `sf_TradeList` | fee, thing to the terminal, listing with category, city and end |
| `sf_TradeBuy` | credits to the seller's bank; the thing waits for the buyer |
| `sf_TradeWithdraw` | the thing waits for its owner; once only |
| `sf_TradeFetch` | the thing into the inventory, the listing is gone |
| `sp_TradeExpire` | what ran out of time; returns it once, for the mails |

- **What was bought waits like everything else** (type 2, 30 days). It had a type of its
  own (5) that none of the player's lists showed, and after 30 days it was lost. The
  migration gives such things 30 days anew.
- If the thing isn't at its place (a late write put it back), nobody pays, and the listing
  is taken off.
- What nobody fetches is deleted 30 days after its time is over (reconstructed). It
  stayed in the database for good, out of everybody's reach.
- A listing no longer needs a row in `commerce_bazaar`: a deleted terminal took all
  listings with it and left their things behind.
- New: a full bag is refused at the bazaar, a sale lasts 1 hour to 30 days and an auction up
  to 7 (reconstructed). The numbers are in `trade_settings`; highest price and
  listings per player stay in `config_server`.

For the servers that call them (`callTrade` does the first two points):

- Each call is a statement of its own. If it fails with an error, all of it happened or
  nothing: call it once more. After a lost connection the answer can be "not for sale" or
  "no such listing" though the first call went through; `trade_log` tells.
- The functions lock in one order and seldom block each other for good, but it happens: a
  bank tip or the trade window locks credits in any order, and a thing listed again right
  after its last listing was deleted can collide with another one. The database then
  stops one of them, with nothing done: once more, then refuse.
- Whom a mail has to be written to is noted in `trade_mails` in the same step (#90).

Tested on a database of its own with `mmoserverdb/tests/trade_test.py` (50 connections;
Dec 2026): contests for one thing, connections killed between two changes, 10,000 random
actions; all credits and things accounted for each time. With the servers: #89.

A routine made by a migration compares texts by other rules than the tables on MariaDB
11.5 and later: a text column with a text variable fails with "Illegal mix of collations",
columns with columns works.

Bidding is one more function since #170. Open: deleting a character deletes his listings and
leaves the things at the terminal.

### 87. The bank lost credits that came from elsewhere — fixed, to test with the original client

Every zone wrote the bank as a total from its own memory. A tip or a sale for somebody
on another planet, or the hourly maintenance, was gone with his next deposit; until then
he didn't see it either. Reproduced with two scripted players on two planets (Dec 2026):
a tip of 1,000 was undone by a deposit of 1 credit.

- **Only changes are written.** `TreasuryManager::changeCredits` changes cash and bank
  in one statement, or neither, and refuses what goes below 0 or above 2,147,483,647.
  Everything that takes from or adds to one player's bank goes through it. A tip is one
  statement for both accounts.
- **Everybody sees it at once.** Whoever changes the bank of somebody elsewhere sends
  `opIsmBankChanged` (new, 0x1E33D16F) through the ChatServer to the zone he is in,
  which reads the bank again. It carries no amount and writes nothing.
- **Windows** (bank, maintenance) count from what they showed when they were opened.
  Credits that arrived meanwhile turned a deposit of 10 into a withdrawal of 490.
- **Maintenance:** what a changed client sent was believed. Paying 1 credit could put a
  million into the pool, and a negative amount took it out as cash. Refused now; the
  pool gets the change too, so an open window no longer undoes the hourly charge.
- **Insurance** with less cash than the fee paid the player his cash once more, instead
  of taking it.
- **Tips:** the 5% were taken in the database but not on the screen, and came back with
  the next bank business. To oneself, or to a name like `Tav%`, is refused. The 5% are
  booked on the galaxy's account 21; that never worked.
- **Two structures of one owner** that were paid from the bank in the same moment: the
  database (MariaDB 11.8) refused one of them, an hour for free. The bank is locked first.

Migration 153 is for the last two. ZoneServer, ChatServer and ConnectionServer belong
together (the ConnectionServer has to keep clients from sending the new message). With an
old ChatServer the credits are right, only not shown at once.

Tested on a server of its own with two scripted players: deposits, withdrawals, tips,
bazaar sales and fees, maintenance, insurance, cloning, image design and the hourly
charge, with the totals in the database and on the screen after each; 2,000 credits
written from elsewhere while he moved others.

Open: a notice that arrives while somebody is changing planets can be lost. The credits
are there; he sees them with his next bank business or login.

### 88. Destroying a house destroyed everything in it — fixed, to test with the original client

Only a factory was asked whether it is empty, and only for what the zone had loaded.
Tried with two scripted players (Dec 2026):

- **A house** went with all that was in it, also what others on the admin list had put
  there. What the zone hadn't loaded stayed in the database with a cell that no longer
  existed. The next house got the highest id + 1, so after the newest house was
  destroyed the next one had its ids, and such things lay in a stranger's house.
- **A harvester** went with what was in its hopper.
- **A factory** went with what was in its hoppers, unless somebody had opened them since
  the zone's start.
- **With a player inside who had logged in there, the zone crashed**, after the deed had
  been given back: the house was there again after the restart, and the deed too.

Now (`StructureManager::whatIsLeftIn`):

- The owner is told to empty it first, with the client's own texts: the interior, a
  factory's hoppers and schematic, a harvester's hopper; a harvester has to be switched
  off first. The database is asked as well as the zone.
- It is asked again when the structure goes. That is one step for the zone, so what is
  dropped at the last moment either keeps the house or stays with its owner.
- Less than one unit of a resource is no obstacle: nobody can take it out.
- **Ids of houses and cells never come back** (migration 154, `sf_DefaultHouseCreate`):
  the tables give them, as for harvesters and factories. Two houses built in the same
  moment no longer want the same ones either.
- Who logged out inside stands where the house was. He kept his position in the room
  as one on the planet, or stayed in a cell that was gone.
- **Buildings forget who logs out near them.** Somebody who had been inside and logged
  out outside was still told about everything moved in there, and the zone crashed. This
  concerned every building with things in it, not only when it was destroyed.

Migration 154 and the ZoneServer belong together, but each works without the other.

Things from earlier destroyed houses can still be in the database. This finds them; whose
they were isn't known, so an administrator has to decide:

    SELECT i.id, i.item_type, i.parent_id FROM items i
      LEFT JOIN structure_cells c ON (c.id = i.parent_id)
      WHERE i.parent_id BETWEEN 2210000000000 AND 2299999999999 AND c.id IS NULL;

Tested: things of both players, a resource crate, something only the database knows,
something dropped while the windows were open and up to 0.9 s after the code; with both
inside, with one logged out inside; with and without the deed; 800 houses made over 8
connections.

**Open: no structure decays.** An unpaid harvester or factory stops, and the owner gets a
mail a day; a house just stands. The hourly charge takes `structures.condition` as health that falls to 0; the zone
reads it as damage, and a new structure starts with 0. So nothing can be lost that way
today. The check that removes ruined harvesters every 30 seconds waits for a damage of
1,000, which nothing sets; it doesn't ask what is in the hopper, and it doesn't touch
houses. Whoever makes decay work has to decide what happens to the things inside.

### 89. The bazaar believed what the client said — fixed

The zone looked for the thing to sell by its id alone. Tried with two scripted players
(Dec 2026): somebody else's melon, out of his inventory, was for sale in the thief's name.
Shirts one wears and things standing in a house went the same way. Buying and fetching were
written by the ChatServer and the zone in several steps, with a player who could have left
in between.

Now the functions of #86 do it, and a player's zone asks them:

- **Selling:** only what the player has with him: not what he wears, what is in the trade
  window or in a factory crate, a tool at work or a deed being placed, nor a bag with
  something in it. Before the database is asked, the thing is out of his reach and the
  fee is off his cash; if it refuses, he gets both back.
- **Buying:** at the terminal he has opened and for the price he was shown, or not at all.
- **Fetching:** in the town the thing lies in, and with room in the inventory. If there is
  none, it goes on waiting. The listing used to be deleted before the thing had moved.
- **All three within 16 m of the terminal** (reconstructed) and one after the other. Nobody
  leaves for another planet in between.
- **Taking a listing back** works once. Each further time gave 30 days more.
- Every refusal has the number the client has a text for. A manufacturing schematic can't be
  sold yet; that got no answer at all.
- If a call fails or its answer is lost, it is made once more, and then `trade_log` tells
  what became of it (`callTrade`, `src/DatabaseManager/TradeCall.h`). A database connection
  that failed is looked at before it is used again.
- **Umlauts and the like** in the words made a sale impossible; they are kept as UTF-8 now, in
  the details, the list and the mails. Names are cut to 127 bytes, words to 1023.

The ChatServer passes on ids only: `opIsmTradeBuy`, `opIsmTradeFetch`; the zone answers with
`opIsmTradeDone` and the line in `trade_log`, from which the ChatServer writes the mails. The
old messages 0x10000000, 0x4E5468E8 and 0xAC2FD41D are gone. **ZoneServer, ChatServer,
ConnectionServer and migration 152 belong together:** with an older ChatServer or zone nothing
can be bought or fetched, without the migration nothing sold either, and an older
ConnectionServer lets a client send the new messages itself.

Tested on a server of its own with three scripted players; after each step all credits,
things and listings were added up in the database and compared with the players' screens:
42 refusals; selling, buying, fetching, taking back, with cash, bank, a resource, a crate, out
of a bag, 80 things in the inventory, 25 listings; two buyers at once, buying against taking
back, the same request twice; eating, moving, destroying and trading what is being sold;
leaving in the middle of it; the database busy, a connection killed, the answer lost; the zone
killed in the middle and started again.

Open:

- The original client sells, buys, fetches and takes back (#90). Its texts for the refusals
  were seen with a made-up server only.
- Several things fetched in a moment can end up as one or two more than the inventory holds.
- Auctions: #170.

### 90. The bazaar's lists, clock and mails — fixed

Tried on the state before, with 350 listings and three scripted players (Dec 2026):

- **Pages:** the first row of a page was also its length, so the second page had 200 rows and
  the third 300, and "more" could be missing. Pages have 100 rows now, in the order the
  things were listed, and row 101 tells whether there is another page.
- **The answer named a page number instead of the client's request.**
- **"Galaxy" together with an unknown search, or a search for a vendor's goods,** gave a
  statement the database refused: no answer. With a town it was a list of everything, also
  what others had waiting there. Searches only vendors have are an empty list now, and there
  is always an answer. "This planet" is the one of the terminal.
- **Words and prices** a client asks for were ignored. Most names are references into the
  client's texts, so words find custom names and the reference's key only. The original
  client's window has neither filter.
- **The highest bidder's limit** was sent to everybody who saw the auction. Everybody gets
  his own bid and limit now.
- **After 49.7 days of running time** the ChatServer's clock began again at 0 for the
  search and the mails: what had ended was still in the lists. All of it counts in 64 bits. The
  clock isn't saved before it has been read either.
- **Nobody ever got a mail about something that wasn't sold or not fetched in time:** the
  query asked for listings whose owner was their own bidder. `sp_TradeExpire` ends listings
  now, every 10 seconds.

**Mails, each once:** `sf_TradeLog` notes in `trade_mails` (migration 152) who has to be told of a
line of the log, in the same transaction. The ChatServer writes the mails when a zone tells it
of a sale, and every 10 seconds whatever is due. `sf_TradeMail` takes a note out and puts the
mail into the mailbox in one step. So nothing depends on an answer that may get lost, nor on
somebody being left in the zone.

| What | Mail |
|---|---|
| bought | to both, as before |
| taken back | "not purchased" to the owner, "canceled" to the highest bidder, now with the owner's name |
| time over | "not purchased" to the owner; the thing waits 30 days |
| not fetched in 30 days | "expired" to the owner; deleted 30 days later, without a mail |
| auction over with a bid | since #170: "sold" to the owner, "won" to the bidder |

**The names in these mails** were sent as a player's text, so that a client showed "@weapon_name:knife_survival" instead
of its own name for the thing. A reference goes into the fields for file and key now (`atMacroString::addTOname`),
also the city of the sale; a thing with a name of its own shows that. The waypoint for the buyer, whose name can only be
plain text, is called "Mos Eisley Bazaar" and so on (our own choice). Mails written before stay as they are. Tested
with a mail of every kind, for a thing with and without a name of its own; the seller's with the original client.

**The ChatServer crashed** when the database refused one step of any mail (the receiver's name,
his ignore list). Seen with connections that were cut; it goes on now, and a mail about a
trade is written 10 seconds later.

**A prepared UPDATE, INSERT or DELETE counted as failed** since #87, though it was carried out: the
database's connector can't tell the number of changed rows afterwards. Among others, raising
one's limit at an auction was never answered. Corrected in `DatabaseImplementationMySql`.

ChatServer, ZoneServer and migration 152 belong together.

Tested on a server of its own, the clock at 60 days: 48 checks of the searches; ending, expiring and
deleting with every mail; a sale after which nobody was left in the zone; 250 listings ending
at once while connections were cut, the ChatServer was killed (`kill -9`) or the database's
answer was lost: 250 mails each time. #89's tests once more. `trade_test.py` counts the mails.

**With the original client:** both pages of 126 listings, the filters by type, the five tabs,
details, buying (it fetches by itself), bidding, selling, withdrawing, retrieving; the mails for the
first four rows of the table with their full text, the buyer's with its waypoint. It shows the
highest bidder nowhere.

Open:

- Bidding: done with #170.

### 91. One could act for other players — fixed

Found going through #85 to #90 as somebody with a changed client would, and reproduced with
three scripted players (Dec 2026):

- **Without a password:** the ConnectionServer let in whoever named an account that had logged
  in. One made-up number was enough to be Mira and take 50,000 credits out of her bank. The
  LoginServer now makes a random key at every login and stores it (`account.account_login_key`,
  migration 155); it is the last part of what the client shows the ConnectionServer anyway, and
  without it nobody gets in. Before that nothing he sends is passed on.
- **Somebody else's character:** `SelectCharacter` with its id put it into the world under the
  wrong account. Its owner didn't get in, and the zone crashed when it left. Only characters of
  the account can be picked now.
- **Somebody else's windows:** an answer to a window (bank, tip, structure) counted whoever it came
  from, and was carried out with the credits of who had it open. Tavo moved 5,000 credits of
  Mira's cash into her bank and agreed to her tip. Only who has the window open answers it
  (`UIManager::_processEventNotification`).
- **Somebody else's resources:** pouring containers together, splitting them and taking something
  out of a factory crate asked for no owner. By its id alone Tavo poured Mira's 500 units into his
  own container. It takes what moving the thing would take now.
- **Credits twice:** with the database held up for longer than it takes to be logged out, a buyer
  was back in the zone with his cash from before the purchase. He gave all of it to a friend with
  `/tip`: the friend got it, taking it off his own failed, 9,950 credits too many. Whoever has
  left stays in the zone now until the database has decided, and a tip in cash is one statement
  for both sides.
- **The details of a listing that doesn't exist** were answered with whatever lay in the
  ChatServer's memory. They are empty now.

**LoginServer, ConnectionServer and migration 155 belong together:** without the migration nobody
can log in; an older LoginServer with this ConnectionServer lets nobody in either.

Tested: each of the above before and after; the original client logs in and enters the world; the
tests of #89 and #90 once more. `trade_test.py` on a database that got its functions from the
migrations, and migration 152 on one with listings of every type.

Open:

- A character picked twice in the same session leaves an entry in the ChatServer that is never
  removed. Seen without harm so far.
- Bidding: done with #170.

### 92. One wrong packet stopped a server, and names could be references — fixed

**Lengths in packets.** They are the sender's, and nothing compared them with what had arrived.
Anybody who reached a port could do this, without an account (Dec 2026, `raw.py`: packets
encrypted as they should be, but with wrong lengths):

- A packet of **one byte** crashed the ConnectionServer (the LoginServer and the zones read
  packets with the same code): its checksum was reckoned over 4 GB. So did an acknowledgement or
  a ping without its last bytes.
- A first fragment shorter than its header, or a message in a group that said it was longer than
  the packet, made the server copy up to 64 KB of what lay behind.
- A message in fragments that said it was 4 GB long was collected for as long as fragments came;
  one that was never finished stayed in memory after the connection was gone.
- Every packet that began like a compressed one but wasn't took 7 KB for good.

Such packets are dropped now, with a line in the log ("dropped a packet ..."); the connection goes
on with the next one. A message has at most 64 KB, as before (`Session.cpp`,
`SocketReadThread.cpp`; `session_unittest.cc`).

**Names.** A text that begins with `@` is a reference into the client's own texts. A changed client
could name a crafted thing `@weapon_name:...` and offer it as that weapon. In the names of
crafted things, structures and chat rooms (and the rooms' titles) `@` and control characters are
left out, the rest stays (`src/Common/PlayerNames.h`). A crafted thing's name is cut after 127
letters, as many as a listing at the bazaar holds. OK on the name that is shown already, which is a
reference, changes nothing. Characters' names were checked before; those of waypoints, which only their
owner sees, are left as they are.

Names given earlier stay. This finds them:

    SELECT id, customName FROM items WHERE customName LIKE '@%';
    SELECT ID, name FROM structures WHERE name LIKE '@%';

(The second also finds structures nobody has named, if their name is a reference to begin with.)

Tested on a throwaway server: ten kinds of wrong packets before (the one-byte packet and the
cut-off ones ended the ConnectionServer, 3,000 false compressed ones took 21 MB) and after (it
goes on, and so do new connections); seven names for a crafted thing, six for a house, two for a
chat room.
Not tried with the original client: what it sends when somebody crafts without typing a name.

Open: a packet far ahead of the others is taken as the next one, and packets that came too early
are kept until the missing one arrives, without a limit. Both only harm the one who sends them,
except for the memory.

### 93. A zone that lost its ConnectionServer never came back — fixed

Seen on a busy machine (Dec 2026): "Session disconnect last received packet > 60", then for ever
"ServerManager: failed routing message to server". When a zone or the ChatServer hears nothing
from the ConnectionServer for 60 seconds, it gives the connection up; it never opened another one.
It ran on, nobody could enter it, and its players stood in it until it was restarted. The same when
the ConnectionServer was started again alone. And a zone that was started more than a minute before
its ConnectionServer waited for ever.

Now they connect again by themselves, after 5 seconds and then every 5 seconds until they get an
answer ("Lost the connection to ...", "Connected again to ...", `Service::Connect`,
`Service::Process`):

- **Zones:** for all their players it is as if each had lost his connection. They are linkdead, are
  stored and leave after the usual time (`Zone_Player_Logout`). Whoever logs in again before that
  takes his character over (`MessageDispatch::handleSessionDisconnect`).
- **ChatServer:** it forgets its players, and the ConnectionServer tells it who is playing when it is
  back (`ClientManager::handleChatServerUp`). One can stop, build and start the ChatServer alone:
  whoever plays only misses tells and mail for that time.
- **ConnectionServer:** a server that asks for a connection while its last one is still there, or is
  just being closed, gets a new one. The old one could answer before.
- **Less lost connections:** the time of the last packet was the main loop's; while that waited for
  the database, everything that came in counted as nothing. It is the packet's own time now.
- **The galaxy's status:** servers that come back at once set it to "loading" and "online" within the
  same second. The LoginServer compared whole seconds and could stay at "loading", and then the
  original client lets nobody in ("That server is currently loading"). It compares the status too
  now, and the ConnectionServer writes the two in their order.

Also: who disconnected while his character was being loaded could stay in the world and not get in
again; he leaves like others now. After `/logout` a character was put twice on the list of those to remove, and
the second entry pointed at nothing later on.

Groups: the ChatServer has none after it was away. The members still show theirs until they
invite each other again.

Tested on a throwaway server (SIGSTOP and `kill -9`):

| What | Before | Now |
|---|---|---|
| ConnectionServer stands still for 70 s, players on two planets | nobody gets in again | both stored where they had walked to, everything there again after seconds; login, tells, mail |
| ConnectionServer killed or stopped and started alone, five times | not tried | all back 61 s later, the same |
| ChatServer 70 s still, or killed and started | not tried | players stay in the game; tells and mail work again |
| Zone 70 s still | not tried | back; the player on the other planet noticed nothing |
| ConnectionServer 40 s still | not tried | nobody loses his connection |
| Zones and ChatServer started 80 s before the ConnectionServer | not tried | connected once it was there |

The original client too: login, tells before and after the ChatServer was started again, "Connection
to SWG lost!" after the 70 seconds and logging in again. Travel to another planet by ticket, bank
tip, bazaar, mail, groups and friends work as before (scripted players). Not tried: many players at
once, a Windows build, and a machine that really is too busy.

### 94. Players shot through hills and walls — fixed, to test in play

Creatures only hit what they see (#66), players hit whatever was in range. Now both go by the same check
(`Sight::canSee`; what it does: `docs/COMBAT.md`, "Who sees whom"). A player reads "You cannot see your
target.", his fight goes on, and he shoots again as soon as the target is in view. Area and cone attacks,
Intimidate, Taunt, Warcry and the shot of a tumble leave out who is hidden.

**To switch it off:** `lineOfSight = 1` in `config/general.cfg` (creatures only, as before) or `0`
(nobody), and start the zones again.

**It needs `data/navigation`** (its README): without the client's files only hills hide anybody. Files made
before should be made again (`tools/client/scenery.py`): fences, bridges and tents are marked in them now.

A target in plain view that is refused is worse than a shot through a wall, so that was measured. The check
that creatures had was not good enough for it:

| Found | Now |
|---|---|
| The collision of fences, railings, bridges and the like is a closed box, or has walls nobody sees | 181 templates that stand in the way but hide nobody (`tools/client/see_through.txt`) |
| One line, to the middle of the target: hidden though half of it looked round the corner | up to six, one clear one is enough |
| The outer walls are closed where the doors are, in front of some doors by 3 m: from indoors to outdoors one saw next to nothing | they don't count near a front door |
| Two rooms with a third between them never saw each other, nor did a window count | the line is followed through any number of openings |
| Within a room there were no walls | the room's own collision |
| At caves and sunken bunkers the height map has ground where the client has a hole | the ground isn't asked there |
| Creatures that fought before the zone had loaded its buildings: walls of buildings the server has counted twice from then on, without the doors | looked up again when a building comes or goes |
| Range between somebody in a building and somebody outside was measured between two different systems of coordinates: always "out of range" | measured in the world |

**Measured** with the zone's own answers against the pictures of the Publish 14 client: pairs of people at
random places, "wrong" is refused although at least half of the target's body is in the picture. The old check's figures are
reckoned outside the zone, with the same positions.

| Tatooine, Naboo, Corellia and Talus | in view | refused wrongly |
|---|---|---|
| wilderness, up to 64 m | 62,459 | 6 (0.01%) |
| in towns, at NPCs where they stand | 12,409 | 71 (0.6%); with the old check 465 on the first three |
| on and beside bridges, stairs and platforms | 28,323 | 351 (1.2%); with the old check 2,931 on the first three |
| in one room (cantinas, caves, houses, bunkers...) | 28,720 | 32 (0.1%) |
| from room to room | 5,846 | 66 (1.1%) |
| in and out through a front door | 42,675 | 829 (1.9%), many of them rightly: what else stands between isn't in the pictures compared |
| three houses placed by players, turned three ways, in, out and through the door | 2,005 | 0 |
| targets like a bantha, a rancor and a krayt dragon, in the wilderness of Tatooine | 14,486 each | 0, 0 and 1 |

In fights with creatures and lairs on uneven ground, 28 minutes from 330 places, there were 112 refusals, all
rightly. The other way round it is generous: of the people nobody can see it lets 5 to 15 in 100 be hit, more on
bridges and near front doors (within a metre more than the depth of the porch).

**Costs** 0.01 ms for an attack, 0.05 ms at most in 99 of 100 (debug build). The first look into a part of the map
or at a building takes 2 to 9 ms once.

**60 fighters** on 32 m x 32 m, auto-attack and specials, many of them area attacks (debug build): in Mos Eisley, with many
walls between them, the zone used 11% of a core with the check and 17% without it (without it twice as many attacks
happened). In the open 20%, against 13% before #94 to #97. There, at about 100 attacks a second, answers took more than
10 s, before #94 too: the ConnectionServer can't take the zone's messages as fast as they come (up to 1.8 MB waiting, the
rest dropped and sent again). Open, and not a matter of the zone.

Tested with scripted players: at a ridge, a wall in Mos Eisley, out of and in the Bestine cantina, round its
bar, a circle attack with one of two behind a wall, and `lineOfSight = 1`. Creatures came out of a Tusken bunker
after a player and fought on from room to room. With the original client: the message, a fight that begins when
the target comes into view, and a target in the cantina's doorway standing where the check has it.

Known and left:

- **Doors** count as open; the client draws them closed until somebody comes near.
- **The Tusken fort**: from two of its upper rooms (16 and 19) one shot in ten or so out of the openings is
  refused though the way looks clear: their collision isn't what one sees.
- **Lying and kneeling** don't lower the eyes. The client's movement table has the figures for it
  (`canSeeHeightMod`: 0.5 kneeling, 0.25 prone); used, somebody lying behind a bump would neither see nor be seen.
- **Healing** goes by the same check since #108, with its own text (`healing:no_line_of_sight`).
- Harvesters, factories and lairs hide nobody.
- When somebody is refused with the target in plain view, the zone's log has the two places and what was in the
  way: `Sight: ... can't see ...`.

### 95. Weapons needed no certificate — fixed, to test in play

The skill boxes teach weapon certificates, and nothing asked for them: a new character fought with any weapon
as a master did. Now a player who hasn't learned a weapon does 1% of its damage and none of its specials, is told
so when taking it in hand, and reads "Certified: No" when examining it, in the bazaar too. The rules, the texts
and which weapon needs what: `docs/COMBAT.md`, "Weapon certificates".

- **Migration 156** has the weapons (`weapon_certificates`: 72 types and 136 lightsabers) and a function for the
  bazaar. Run it with the new ZoneServer and ChatServer; both need it.
- **To change a weapon**, change its rows and start the zones again; without rows it works for everybody.
- **Whoever fights with a weapon beyond his skills will notice.** Starter and tutorial weapons, quest rewards, what
  every species is born with, and weapons whose skill isn't known work for everybody, creatures and NPCs fight as before.
- "Certified" was in the data of the weapons already, but empty.

**Found on the way:** bare hands had no item type but whatever was in the memory before; now 0.

**Tested.** Which weapon needs which skill was worked out twice, by the migration from the server's tables and from
the client's templates and texts: the same. Then 116 weapons (all but the lightsabers, which only Jedi can hold;
those were not tried) were examined and taken in hand by scripted players twice: one half by a novice brawler, the
other by a novice marksman, and all with every box that teaches one. The text came with those that need a box they
hadn't, and with no other. In a duel:

| | without the certificate | with it |
|---|---|---|
| T21 Rifle, 12 to 20 m | 1-2 a hit | 59-140 |
| Power Hammer | 1 | 33-109 |
| four specials with each | all refused, told each time, the fight went on | none refused |

Giving up Novice Rifleman in the middle of a fight: from the next shot on 1-2. A Wookiee without his species'
skill is certified for the bowcaster, an Ithorian without one isn't, both for the wood staff, the survival knife and the
starter pistol. In Fort Tusken the Tuskens hit for 50-180 with their weapons, the player with a T21 for 3-5. In the
bazaar the same T21 reads "Yes" for a rifleman and "No" for a brawler. With the original client: the text on
equipping, "Certified: No" in the examine window, and a refused Overcharge Shot.

Known and left:

- The weapons whose certificate isn't known, and five quest rewards for which the client names a skill, are listed
  in `docs/COMBAT.md`: a row each would change them.
- Mind Blast, a Jedi power without a weapon, is refused with an uncertified weapon in hand like the specials.
- Weapons showed their condition twice when examined, the item's own and the data's: fixed with #97.
- Giving up the skill with the weapon in hand says nothing about the weapon; it counts at once.

### 96. Every wound bled, and the moves that should bleed or burn did nothing — fixed, to test in play

Health Shot, Bleeding Shot, Torso Shot, the flamethrower's specials and the others hit like any attack. Bleeding came from
every wound instead, wounds were a tenth of the damage, and every hit gave battle fatigue. The first time on the
ground took 30 s and the second 60 s, however hard the hit was. Now, with the sources and how sure each number is
in `docs/COMBAT.md` ("Bleeding and fire", "Wounds and battle fatigue", "Time on the ground"):

- **15 specials bleed and five burn** for a share of their hit, every 20 and every 10 s. No tick kills.
- **Ordinary hits** wound three times one point, 5% of them or as often as the weapon says, and seldom bleed 1 point.
- **Time on the ground** goes by what the last hit did too much: 3 to 50 s. A player gets up with 1 point, not 0.
- **First Aid** takes three times the injury treatment off the bleeding; strong bleeding takes several.
- **Migration 157** has the shares and times (`command_table`). The new ZoneServer has no commands without it.

**Found on the way:**

- **A zone hung for good** ten minutes after a player had died, left without choosing a place to clone, and come back: his
  time to clone ran out, he had no place to go, and the zone asked again and again. The same time cloned players who
  were alive again. Now it counts once, and only for the dead.
- **A healed wound of strength, constitution** and the other four stats that don't regenerate stayed lost: the wound
  went, the stat didn't come back up.
- A timer for getting up from the ground could make somebody stand who was up already.
- What bleeding and fire did counted for the loot of the player alone if he had fought the target before he joined his
  group, and for nobody if it had dodged his hits so far.
- Who was knocked out read nothing about it; now "You have become incapacitated." (`base_player:victim_incapacitated`).
- A command refused to somebody lying incapacitated said "You cannot Duel while Standing." Now it names what he does,
  for the dead and for riders as well.

**Tested** by scripted players:

| | |
|---|---|
| Torso Shot, a hit for 78 | 47 every 10 s, 6 times, health wounds 1 to 2 each, then "The flames around you subside." |
| Flame Single 2, a hit for 602, target with 100 battle fatigue | 60 every 10 s, 6 times, wounds 24 rising to 27, battle fatigue 27 |
| Health Shot 2, 38 / Mind Shot 1, 182 / Action Shot 2, 54 | 8 / 36 / 11 every 20 s; 9 times and 6 times (Action Shot 2 watched for 45 s) |
| Bleeding Shot, 46 and 51 | 3, 3 and 3 to the three pools; 7 and 3 to two |
| Health Shot 1 after Health Shot 2 by the same player | the weaker one changes nothing |
| Torso Shot on a target with 150 health | health stops at 1, he keeps standing; a bantha kept alive at 1 by the fire until somebody hit it |
| a burning player walks into a lake on Naboo | the fire goes out |
| First Aid (injury treatment 35) on 338 a tick | gone after 4; Tend Wound brings the strength back |
| 324 hits by creatures | 26 times three wounds of 1 (8%), and seldom bleeding. Before: 115 hits of about 100 left 68 wounds and 28 battle fatigue |
| Incapacitated by next to nothing, and by a hit for 300 with 20 health and hardly any regeneration | 3 s and 50 s, up after that with 1 point; the third time dead |
| Killed, left, back within the ten minutes | when the time to clone ran out he stayed where he was, and others still got in; before, the zone hung |

With the original client: the texts for catching fire and bleeding, the icons of both states, and the lines about
wounds and battle fatigue in the combat tab, the timer on the ground (from 50 s to 0, up at once after it), and the wounds
in the character sheet. Migration 157 ran twice.

Known and left:

- How much is a guess is in `docs/COMBAT.md`. The most doubtful: how strong the flamethrower's fire is (10 or 20%), the
  wounds of bleeding, and Torso Shot's 60 s against the wiki's 30.
- Now and then `/peace` right after a special doesn't stop the attacks; it did the same before. Pressing it again helps.
- The experience for what bleeding and fire do was given, but its exact share not checked.

### 97. Death cost nothing but the insurance — fixed, to test in play

Cloning took the insurance off insured things, which had protected them from nothing: no thing ever lost condition.
Three ways to be cloned had three prices. Now, with the sources in `docs/COMBAT.md`, "Death and cloning":

- **Clothes, armour, survey and crafting tools** lose 5% of their whole condition when their owner is cloned, insured
  ones 1%, also in bags. Nothing in a new player's three free deaths, nothing in a duel, and insured things
  nothing when the other side of the civil war did it. At least 1 point is always left. A window lists them.
- **The insurance terminal** offers only what wears out: no weapons any more, but what is in bags.
- **100 wounds and 100 battle fatigue** are the same whether one chooses a facility, waits for the ten minutes, or leaves
  the zone dead. The timer left the pool that was empty without wounds, and who left paid nothing at all.
- **At the facility with the stored clone data** the wounds stay as they are. They were replaced by those of the day the
  data was stored: a free cure.
- **A player's deathblow** needs him within 16 m (`command_table.maxrangetotarget`, which the zone didn't read).
- **An item's condition** is one value now, the object's and the attribute's the same (#41), and shown once.

No migration. The numbers are in `rules.cs`, "Cloning".

**Found on the way:**

- The insurance terminal kept one list for everybody: if somebody else opened his before the first had chosen, the
  first insured (and paid for) the other's things.
- The clone window still worked after the timer had cloned its player: it cloned him once more.
- Who had the window for picking a ticket open when he was killed or knocked out still left with the shuttle, and paid
  nothing for his death on another planet. In a fight it is refused now as well, like using a ticket by hand.
- The row picked in the insurance window was another thing if something had been destroyed, sold or insured since it
  opened. Now nothing is insured and he reads that the request can't be processed.
- A challenge to a duel nobody had answered counted as one: a deathblow by the one who was challenged, and no wear. And if
  the challenged player left, `/peace` hung the zone.

**Tested** by scripted players with twelve things each, worn, carried and in a bag, insured and not; every condition
compared in the database and in what the client is told on examining:

| | |
|---|---|
| killed by creatures (third time down) | 100 -> 95, insured 99, 950 of 1000 -> 900, insured 940, 3 of 100 -> 1; knives unchanged; insurance gone |
| by a player and by a stormtrooper of the other side | insured things unchanged and still insured, the others -5% |
| in a duel, by deathblow and the third time down | nothing |
| a free death | nothing, no wounds |
| choosing a facility / ten minutes / leaving the zone dead | 100 wounds on all three pools and 100 battle fatigue each time; the old window does nothing afterwards |
| stored clone, with 40 wounds everywhere | 40 as before, no battle fatigue; the things lose 5% |
| deathblow from 28 m, from 12 m | "Your target is out of range for this action.", dead |
| two players at one insurance terminal | each insures his own; Insure All takes 100 credits for each |

With the original client: the window with the names of the things and their conditions, the marks of the insured ones,
and one line for the condition of armour and weapon. A death by a Tusken, who finishes whom he knocks out: the uninsured
shirt 95/100, the insured trousers 99/100, each 100 wounds; after a duel nothing but the wounds.

Known and left:

- Starting items should never wear out, but nothing in the data says which they are.
- What a bad condition does to armour, wear by use and repairs are still to do.
- Who leaves the zone dead sees no window about it when he comes back.
- Who leaves while incapacitated still wakes up at a cloning facility without paying: he hasn't died.

### 98. Terrain negotiation and the Burst Run skills did nothing — fixed, to test in play

Everybody climbed as slowly as somebody without any skill, crawled at 1 m/s, and paid the full cost for Burst Run;
the squad leader's skills for his group did nothing either (`docs/COMBAT.md`, "Terrain negotiation and Burst Run").
Now they count, also right after the login, when a skill is learned or given up, and when the group or its leader
changes. All servers have to come from the same build: the ChatServer's message about a group says who leads it.

Found on the way: the ends of Burst Run and of its rest kept a pointer to the player, who may have left by then.

Tested with two scripted players: 20 points, with the leader's 25, another leader, both giving their skill up,
crawling with 60, 95 and over 100, the cost with 20 and 45. Not tested: a leader on another planet, the
original client.

### 99. Buffs left a part of themselves behind, and were lost at every login — fixed, to test in play

- One that ended while the pool was low lowered the maximum by less than it had raised it, so 1500 became 1301 instead of
  1000 until the next login. It could be piled up.
- One for a skill that wasn't learned did nothing, and one learned meanwhile was lowered for good at its end.
- They were saved only for a journey without a ticket: every login ended them. The pools were saved without what a buff gave, which
  the database refused for somebody with less than that left, together with his wounds and everything else in the row.
- Dying didn't end them, only being cloned.
- Constitution, stamina and willpower from a buff didn't count for regeneration until the next change of posture.
- The marks for a healer's waiting times shared bits with those for Burst Run's rest and for logging out.

The new engine: `docs/FOOD.md`, "Buffs". The zone ends buffs itself, not by copies in a scheduler (an entertainer's mission knows
its timer by its id). An entertainer's stronger buff takes the weaker one's place, one as strong only if it ends later. Radioactive
samples can no longer push health and action below 1. **Migration 159.**

Tested with scripted players: the end at 360 of 1600, while online and away; two portions of one food with different values and times,
with a login after each; death; an entertainer's buffs, weaker, equal and stronger, and a mission of ten minutes to its end.
Also one that ends while its player is loading, five debuffs of 300 on 1100 health with a hit under them, and "Clear all buffs" in the
middle of the mission.
Not tested: the original client, a journey to another planet.

### 100. Crafted food emptied the stomach, and a third of all food did nothing — fixed, to test in play

- What crafted food fills was a number below 0, and the best filled most. Its doses had fractions, which the server couldn't read: after
  the first bite 4294967295 were left.
- The dose went before anybody looked whether it fits; what filled the stomach exactly was refused.
- 25 foods did nothing, the containers and the additives neither.
- For what works a number of times that number was kept as seconds; examining showed it so.
- Wrong or missing in the data: Accarragm, Vagnerian Canape, Felbar, Pastebread, Dustcrepe and Travel Biscuits; Ormachek's slots
  were empty, so nobody could make it; the strongest nutrients did nothing; Vercupti had no icon.
- Digestion stopped for good after a lost connection.
- Refused food counted in the tutorial.
- Everybody but Trandoshans and Wookiees ate with a reptile's sound, and Trandoshans with that of the others.
- The melon every new character starts with, and all else that is only for the taste, filled nothing.

Now food does what it says, or says why not, and costs nothing then (`docs/FOOD.md`). **Migration 160**, together with the ZoneServer;
it puts right the food that is in the world already. **Migration 161** gives melons and the like, also those people have, 10 points a
bite (our own choice).

Tested with scripted players, every food once and a second bite of each, crafting with containers, additives, Pyollian Cake and
Bespin Port, what works a number of times in fights and healing, a stomach filled to exactly 100 and emptying, also while away, death,
an entertainer's buffs and mission, and the tutorial. Not tested: the original client, factories, barrels.

### 101. Open: what food can't do yet

Cho-Nor-Hoola works since #113. Pet food can't be fed. The client has no icon for Mandalorian Wine. Premade food shows "Crafter: 0".

### 120. Spice did nothing — works now, with its downer, to test in play

All seventeen (`docs/SPICE.md`): what the wiki's table says, one at a time, then a downer for a third of the time, in which the
player is sick now and then and nobody is incapacitated. Time goes on while he is away. Smuggler's Delight shortens the next downer.
It heals nobody: wounds and what the pools couldn't pay come back with it. Smugglers can craft their fifteen with a generic tool
too: the schematics were filed under chemicals. **Migration 180**, together with the ZoneServer; it puts right the spice that is in
the world already.

What a pool still owes (somebody with 10 health takes a radioactive sample) is kept over a logout too, not only for spice.

Tested with scripted players: every spice from its first words to its last, shortened, and a Thruster Head in full with somebody
watching; a second one meanwhile; with food and a doctor's buff; logging in again on it, at each part of the downer and after it; a
journey to another planet and, in the downer, back; death in both; with nearly empty pools and with wounds; without a connection;
all fifteen crafted. Not tested: the original client, being sick on a mount.

### 121. Open: what spice can't do yet

- Dec 2026: the Kliknik Fortitude Enhancement and the Kwi Adrenal Boost drop in the Geonosian laboratory (#317). No NPC sells or drops
  other spice.
- The wiki has complexity 13 for the Crash n' Burn schematic, ours has 12, as the others of its skill.

### 122. Standing, but on a chair: no mount any more — fixed, to test in play

The state "sitting on a chair" could stay on somebody who stands, through every login, and refused `/mount` until he sat down and got
up again. It came from bands: a member who sat on a chair as the leader began to play got up to play without losing the state, and
who logged out while playing was stood up at the next login with it. Now the state goes with the posture, whoever changes it
(`CreatureObject::states.setPosture`), also when sitting down is refused; a login takes it off everybody who isn't sitting, so those
saved with it are right again; and a transfer to another planet by position leaves the chair behind.

Tested with scripted players: from a chair up, down on the knees and flat, knocked down, killed and cloned, playing in a band and
logging out in it, logging in on the chair, to another planet, and up onto a speeder after each.

### 123. Nothing could be sliced — weapons can, to test in play

New (Dec 2026). With Slicing II a smuggler has "Slice" in the menu of a weapon in his inventory or in a bag. A window offers two
wires, a clamp and a node; the wrong wire spoils the weapon, the right one opens a second window, and the second cut finishes it.
The windows and messages are the client's own (`string/en/slicing/slicing.stf`).

- **Chance:** one of two wires is right. A Flow Analyzer Node names it in 75 of 100 cases, a Molecular Clamp always. Nothing else
  counts: no skill, no quality of the tools (Smuggler FAQ of the official forums, v1.47, 2 July 2004).
- **What it does:** more damage (minimum and maximum) or a shorter time between attacks, one as likely as the other:
  10-25% with Slicing II and III, 10-30% with IV, 15-35% as a master (the FAQ). The percentage is the lowest one and two rolls, a
  quarter of the range and the rest: so the diagram "Way'ev-Da Slicing Graphs" on the swganh wiki looks, with rare ends
  (reconstructed). 250 experience, with what a species gets on top.
- **What it takes:** a charge of a Precision Laser Knife for each cut, and a Weapon Upgrade Kit with the wrong first cut or the second one.
  A node or a clamp is used up when it is chosen. Tools count in the inventory and in bags, not in a factory crate.
- **Once:** a thing is sliced or spoilt once and for all, whoever has it. Both look altered by a smuggler when they are examined.
- **Closing a window** is no attempt, nor is leaving: "Slice" begins again with a new wire. What was used up is gone.
- **Not sliced:** lightsabers, weapons without damage or speed in the data (88 of the types have them, eight grenades among them), and
  what is worn, held, offered in a trade, in a house or packed in a crate (our own choice for worn and held things).

**Tools.** A knife has 10 charges; its icon shows them. Nodes and clamps are assembled with the skill mod `spice_assembly` like the
knife: until now a smuggler who was no artisan failed critically with about every second one. The Armor Upgrade Kit lies with the other
four at the bazaar. The character builder has all five under Items, Tools, Slicing Tools. In play only crafters make them, the two
kits a weaponsmith and an armorsmith; nobody sells them.

**Migration 181 belongs to this ZoneServer.** Without it nobody can slice and everything else goes on. Run it while the zones are down:
it gives charges to the knives that are in the world. The numbers are in `slicing_settings` and `slicing_results`; `slice_log`
has a line for every thing that was sliced or spoilt. What changes is done by one function in the database at once (`sf_SliceUse`,
`sf_SliceEnd`), which give the same answer when they are asked again. `sf_SliceCheck` comes before the first cut of a thing, the right
one or the wrong one: the first version refused only the wrong one when the database didn't find the kit (in a sixth bag in the
fifth, or just moved), and so it told which wire is right at no cost.

Tested on a server of its own with scripted players: both windows and every row; both outcomes, each forced with a clamp; 580 slices:
400 as a master (15-35%, 24.6 on average, 196 for damage and 204 for speed), 60 each with Slicing II, III and IV, every value
as the rule says, shown and in the database; after a login and after a restart; shots in a duel (31% speed: every 2.24 s instead of
3.25; 27% damage: 19 instead of 15 a hit); a grenade. Refused, at the menu or at the second window: held, offered in a
trade, in a crate, somebody else's, without skill, kit or knife. Twenty answers to one window, the connection cut at each window, a
kit and a knife out of factory crates. 30 of each tool assembled: none failed with the Spices boxes (100), 8 and 10 nodes and
clamps without them (20), none with an artisan's 60; a tailor's gloves still go by `general_assembly`. A database without the
migration. `mmoserverdb/tests/slicing_test.py`, on a database of its own: the same thing sliced 100 times at once on 16 connections,
one kit for two things, lost answers, connections killed in between.

Not tested: the original client.

Armor is #125, mission terminals are #126, locked containers #127, what slicing can't do yet #128. All of it: `docs/SLICING.md`.

### 124. Armor weighed nothing — it does now, to test in play

Crafted armor showed an encumbrance that did nothing. Now the health part of all pieces together is off Strength and Constitution, the
action part off Quickness and Stamina, the mind part off Focus and Willpower; health, action and mind themselves keep every point ("The
Complete Guide to Armor and Armorcrafting", JaatoWaals, 6 April 2004). **This changes the balance for everybody with crafted armor:** his
specials cost more and his pools fill up slower. Ready-made armor has none ("-") and weighs nothing.

- **Too much:** a piece that would bring one of the six below 1 can't be worn. What it takes the place of counts as taken off, buffs
  and wounds count too. The client has no text for it; the server says which stat it is.
- **When a buff ends** that made it possible, the armor stays on and the stat stays at 1 ("at best you have to keep the armor on").
  Taken off, it can't be put on again without the buff.
- **Wounds** stay what they are. Clients are told only of as many as fit under the armor; the rest shows when it comes off.
- **Regeneration** was cut to whole points a second, so a pool whose Constitution, Stamina or Willpower was below 100 never filled up again.
  What is less than a point adds up now: with 50 it is one every two seconds, with 1 one in a hundred.
- The sums are counted anew from what is worn, whenever that changes and at login. `character_attributes.health_encum`,
  `action_encum` and `mind_encum` aren't read any more: they were taken off health, action and mind, but were always 0.
- **Clients** get the three sums with creature message 4, at login and, new, whenever they change (a delta of its list 2).

No migration. Tested on a server of its own with scripted players: pieces on, off, swapped and in any order; refused by one point too many,
worn with exactly one left; a lost connection, logins; a buff that ends while its armor is on, and then a login; buffs, wounds
and armor in three orders, one of them all from the database, always with the same nine values, also for somebody who looks on;
regeneration; death, cloning and a login after it. Unit tests put buffs, debuffs, wounds and armor together 60,000 times at random.

Not tested: the original client, so whether it takes the new delta; a stat migration with armor on; travel to another planet with it (it is
the same loading as at a login).

### 125. Armor could not be sliced — new, to test in play

With Slicing III a smuggler has "Slice" in the menu of a piece of armor, with the two windows of #123 and an Armor Upgrade Kit.

- **Effectiveness or encumbrance**, one as often as the other: 5-20% or 5-30% with Slicing III, 5-30% or 15-40% with IV, 11-35% or 20-45% as a
  master. Effectiveness goes up to 90% at most; special protections and vulnerabilities stay.
- **Ready-made armor** has no encumbrance, and half of its slices change nothing: so it was with shield generators (Smuggler FAQ v1.47).
  `armor_no_encumbrance` in `slicing_settings` changes that.
- **Insurance** ends with a slice that worked, at once, not with a failed one (our own choice).
- **Not:** clothes, and the seven pieces with an armor rating of "None" (belts, bandoliers and the like).

The numbers are in migration 181, which was not in play yet and got one more setting.

Tested on a server of its own with scripted players: crafted gloves, chest plates given numbers in the database and ready-made pieces, both
effects on both; with the setting at 0 all of 20 ready-made ones got effectiveness; 140 slices (60 as a master:
11-35% and 20-45%; 40 each with Slicing III and IV), every value as the rule says, shown and in the database. A lighter piece takes less from its
wearer, also after a login. Refused: no kit or the weapons' kit, too little skill, a piece that is worn or put on while the second window
is open, belts, shirts, backpacks. Pieces with 80% go to
90 and not above, one with 95 stays there. Shots at the same chest plate: 58 of 83 points kept out with 40%, 63 after a slice of 28%.
Insured pieces and a death in the civil war: the sliced one wore like an uninsured one, the spoilt and the
untouched insured one didn't. `slicing_test.py` has the armor's part of the database.

Not tested: the original client.

### 126. Mission terminals could not be sliced — new, to test in play

With Slicing I a smuggler has "Slice" in the menu of a mission terminal, with the same two windows as for a weapon (#123), but no kit.
It is he who gets something out of it, nothing changes at the terminal.

- **Success:** the missions of the next list he opens pay 25-50% more (Smuggler FAQ v1.47: "about 25-50%"), at any terminal; one
  percentage for the whole list. A refreshed list is a normal one again. A faction's missions give as many percent more faction points
  too; the FAQ only says that they rise. An accepted mission keeps its pay, and a group shares it as ever. 100 experience.
- **It waits** 60 minutes for that list, over a logout, but not over his death. Several slices don't add up: the highest
  percentage counts, for one list (both our own choice). A list without missions, as the other side's terminal gives, doesn't use it up.
- **Two minutes** until he can slice again, whatever came of it and whichever terminal it is ("two minute delay per player", patch notes of
  July 2003). That goes on over logout, death and travel.
- **One at a time:** "Someone is already slicing that device" as long as the other one is there, able to act and has begun less than two
  minutes ago. He has to stay within 16 m. Picking "Slice" again doesn't make it longer: whoever hasn't cut can keep the terminal anew only
  two minutes after that (our own choice); until then he can slice it, but so can everybody else.
- **Since #297** the bounty hunters' terminals, too.

Until now the server answered with an empty menu at these terminals. Now everybody gets his client's own entries back.

The numbers are in `slicing_settings` (migration 181). The bonus and the wait are two buffs without an icon (`slicing.pay`,
`slicing.wait`).

Tested on a server of its own with scripted players: twelve slices, twelve lists that paid more (25-48%, every mission by the list's
percentage) and twelve refreshed ones that didn't; four slices in a row, one list with the highest of them; all six kinds of
terminals; a failure; the wait at another terminal, after a lost connection, a logout and a death, and on Corellia, where the bonus
still held; its loss at death. Two smugglers at one terminal: the first one closes the window, walks away, loses the connection,
does nothing for two minutes, is incapacitated. A recon mission raised by 43% paid both members of a group their share, a rebel
delivery 46% more credits and 73 faction points instead of 50. A database without migration 181: no "Slice", the lists as ever.

Not tested: the original client, whether its "List Missions" is back and whether another tab there asks for a new list: then that
one would be a normal one.

### 127. Locked containers — new, to test in play

Humanoid NPCs drop a Locked Container now and then. A Novice Smuggler has "Slice" in its menu, when it is in his inventory or in a bag;
he needs no kit. So he can earn his first slicing experience (250 for each one that opens; Slicing I costs 5000).

- **Success:** the container is replaced by an Unlocked Container with room for 20 things, in the inventory itself, which can be used
  like a bag. What is in it is rolled at that moment. It takes three free places in the inventory, four if the locked one is in a bag.
- **Failure:** it stays locked for good, "Lock Mechanism: Broken (Unslicable)".
- **"Open"** says that it is locked, or broken.
- **How often:** 5% of the humanoids (`loot_rules`). Reconstructed: a player wrote in August 2003 that all the containers for Slicing I took
  about 700 Meatlumps; others wrote of one in ten and of nine in ten.
- **What is in one:** one to three things, each number as likely, one in a hundred is empty: cheap weapons 150, clothes and jewelry
  80, broken gadgets 42, another locked container 16, components 8 (`slicing_crate_pools`). That is what a player found in 166 of
  them in February 2005 (swganh wiki, `Slicing 4 (Source)`). Skill attachments, encoded disks and plans, heavy duty clasps and leather
  were in them too; the server hasn't got those (encoded disks and plans since migration 412, `docs/DISKS.md`).

**Migration 182**, after 181, belongs to this ZoneServer. Without it there are no such containers and everything else goes on.
`sf_SliceCrate` does the opening at once, and gives the same answer when it is asked again; `slice_log` has the new container's id.

Tested on a server of its own with scripted players: Bestine's garrison dropped them (the chance set to 100% for it), they came into
the inventory and opened; both windows and both outcomes, after a login too; one in a bag, one in an opened container; three free
places and two; 300 opened: 97 with one thing, 110 with two, 90 with three, 3 empty, and the kinds as the weights say; the
connection cut while the last answer was on its way, eight times: each container was there once, locked or open. Offered in a trade
or put up for sale while the second window was open: refused. A spoilt one stays spoilt for the next owner; one bought at the bazaar
was opened by its buyer. A database without migration 182. `slicing_test.py`: one container opened and spoilt 100 times at once on
16 connections, 200 at once with each asked for twice.

Not tested: the original client.

### 128. Open: what slicing can't do yet

- Terminals in faction bases, keypads: there are no such places. The Corvette's computer: #332.
- Shield generators: they are only components here. Powerups, which a slice destroyed: they do nothing.
- Searches by the Empire for sliced goods and spices, and the smuggler's skills against them.
- A harder repair of what was sliced: the developers wrote of it, no source has a number.
- Skill attachments in locked containers.

### 129. `/feignDeath` did nothing — see #296

### 130. Open: 670 schematics without an assembly skill mod of their own

The skills that teach them bring no mod for assembling: 236 of the tailor's, 86 of the armorsmith's, 76 of the bio-engineer's, 69 of the
architect's, 64 of the weaponsmith's, 50 of the chef's, 47 of the droid engineer's, and others. They are assembled with `general_assembly`,
an artisan's mod (of the others only a master droid engineer has some). For the smuggler's node and clamp the table
`schematic_assembly_mods` has the right one (#123). Whether the others should have their profession's own is a question for all
crafters, so nothing was changed.

### 131. Camps heal nobody and never end by themselves — fixed with #174

Nothing calls `CampRegion::update`, since regions got their visitors from the grid. So a camp heals neither pools nor wounds, brings its scout no
experience for it, and stays until he disbands it: not after 55 minutes, not when he has left, not when he fights. Found while #124 was
tested, with and without armor. Two more things to know before it is switched on again:

- `onObjectEnter` never puts anybody on the list that wounds are healed by (`links`): its check is the wrong way round. "Total Visitors" at the
  camp's terminal stays 0 for the same reason.
- What it gives a pool is ready for heavy armor: with less than a point of regeneration a second it is as much less and adds up
  (`common::CampPoints`, unit test only). It was 0 before.

A camp is a place for treating wounds since #108 (docs/MEDICINE.md). For entertainers it isn't, though docs and code mean it to be:
`StructureManager::checkinCamp` looks for the camp's region among the things in the grid, where regions aren't. `SpatialIndexManager::findRegionAt`
finds it. `checkCityRadius` and `checkNoBuildRegion(PlayerObject*)` look in the same way.

### 132. Open: in a house a container goes into another one of its size

In the inventory only smaller ones go into bigger ones ("This item is too bulky..."). In a house where the player may put things down
`ObjectController::checkTargetContainer` asks only for room. Slicing counts bags up to nine deep, so it makes no difference there (#123).
At a login things in more than six containers in each other aren't loaded; they are still in the database.

### 133. The first menu asked of an enemy was always "Attack, Examine" — fixed, to test in play

Every creature was made with such a menu, and whoever asked first got it, on a corpse too: no "Loot" until the menu was
opened a second time. From the second time on a living one answered with an empty menu, without attack and examine.
Now a corpse's menu is made when it is asked for, and a living creature leaves the client its own entries. Tested with
mmoclient on a server of its own: four corpses and three living ones, each twice. Not tested: the original client.

### 160. Everybody carried the same — loot goes by strength now, to test in play

Credits were 10 to 34 for a Meatlump, a stormtrooper and a krayt dragon alike, and so were the chances of things. Now (`docs/LOOT.md`):

- **Credits** grow with the level: 25 on average at level 5, 125 for a stormtrooper, 480 at 60, 810 at 81, each body between 0.4 and 1.7
  times that. Reconstructed from a dozen sightings. Animals and probots have none.
- **Things:** one roll for each humanoid, 20% for the weakest to 35% for the strongest we have, where half of it is weapons, clothes and armor.
  It was five rolls, one after the other, that together gave something to about two in five of them.
- **The garrisons**, printed as level 1, have a level for the things by their strength, and the original's for the credits.
- **Rules by group:** the juvenile krayt dragon, seven of the ten bols, three of the seven in the Force groups and three Gungans dropped nothing of their own.
- CorSec's scout blaster no longer drops: it has no damage in our data and couldn't hurt anybody (until #163).
- Things are in the corpse at once; the error line for each weapon and piece of clothing is gone.

**Migration 195**, together with this ZoneServer; without it everything drops as before. `loot_odds` shows what a table gives.

Tested on a server of its own with a scripted CSR: twelve kinds beside each other, killed and looted for 20 minutes, about 75 of each (Meatlumps,
stormtroopers, dark troopers, corsairs, a Nightsister and a Force group, probots, krayt dragons, klikniks) and some 500 wild creatures,
Jawas and Tuskens: no body's credits outside their range, none from animals and probots, the things about as often as the
tables say; in a second run of 225 every credit and every thing arrived in the inventory. All 1260 templates 50,000 times with `loot_odds`: nothing off. The tutorial's pirate
still has his melon and blue milk, and 20 to 85 credits. Locked containers from corpses open. A database without migration 195: 10 to 34 credits for all, the old rules.

Not tested: the original client.

### 161. Shares of looted credits went wrong — fixed, to test in play

- After "Loot All" the looter read "You receive ... credits as your share" once for each other member, and they read nothing. The
  money itself arrived.
- Fewer credits than members: nobody got them. The looter keeps them now.
- "You split ... credits and receive ..." had the two numbers the wrong way round.
- Members up to a kilometre away and more got a share. Now those within 200 m do, our own choice (`sharing_range`).
- A group that broke up after the kill left a corpse that nobody could loot. It is its best fighter's now, our own choice.
- "Loot All" worked at any distance; now 16 m, as the client's command table says. So do opening a corpse and taking one thing.
- "Loot All" with one free place took everything. It counts what is on its way, and says how many things it left.
- Then the corpse stays its three to five minutes, for him to make room or for his group. After "Loot All" it was gone in half a minute, also with
  things still on it; now only an empty one is.

Tested with three scripted players: loot all, and opened by another member than the one who killed; 1 and 2 credits among three; the third 300 m away; the group
broken up before looting (not the second one's, the best fighter's), and the best fighter leaving a group that goes on (its
members', not his); /loot, the menu, opening and taking one thing from 60 m; one free place and a krayt dragon with four things, 50 seconds later the rest.

Not tested: the original client, more than three in a group.

Known: `PlayerObject::getInRangeGroupMembers` has everybody in the zone's view, which is over a kilometre on its grid of 410 m. Other users of it have no limit of
their own.

### 162. Corpses nobody fought for could be looted by anybody — fixed, to test in play

At the battle sites NPCs bring each other down for as long as somebody is near, and every corpse was free for whoever wasn't in a group: credits,
things, meat and hides without a shot. Now players must have done at least half of the damage (our own choice, `players_share` in `loot_settings`); otherwise
the corpse is empty and nobody's. Whom a script kills before anybody has hurt him, as the tutorial's pirate with his grenade, belongs to the player he fought.

Nobody dies twice any more: if the player brought the pirate down in the two seconds between his "A GRENADE!" and the bang, the script killed the corpse
again, and as no damage was known any more it was nobody's: no melon, no milk, no credits.

Tested: Nightsisters and Singing Mountain scouts fought for two and a half minutes beside a player who did nothing: nine died, none could be looted, nothing was rolled. Then he
finished off the other 13: 11 were mostly his and had loot, two weren't. The pirate's grenade after some hits; the pirate dead before it goes off.

Not tested: a whole hour of it; a kill by bleeding alone (bleeding can't kill, it leaves a point; what it did counts in the same sum); a script's
kill of somebody unhurt.

### 163. Every group carried the same — each drops its own things now, to test in play

- **Own things** for 17 more groups: Tuskens their rifles, gaderiffis and robes, Nightsisters lances, CorSec's rogues badges, Aa'kuans, Lord Nyax's
  followers, Imperials, Rebels, Nym's men, the tribes of Dantooine and Endor and others, seldom rancors and krayt dragons a weapon or a piece of armor. Who dropped what is from players' lists and the
  swganh wiki, how often is our own choice (`docs/LOOT.md` has the tables and the sources).
- **Junk by group** for 28 groups instead of one list for all, such as firework parts from Kobola and datapad parts and posters from Beldonna's League. Eleven kinds are new: ten posters and a palm frond.
- **Six weapons have values:** Nightsister Lance, both Nyax swords, Janta knife and staff, CorSec's scout blaster. All but the last from pictures and posts of the time. CorSec's
  blaster drops again, and those that people have already can hurt somebody.
- **Twenty kinds of clothes had no name** in the client (bracelets, goggles, bandoliers): their types named string ids that it hasn't got. They have those of its own templates now, also the ones in the world. Four things don't
  drop any more: a bodysuit without a model, a datapad without a name, the Singing Mountain clan's bicep and Nyax's necklace, which only they themselves had.
- **21 of the ordinary clothes were none:** the ace pilots' jackets, the pilot trainers' bandoliers and other quest rewards, the goggles of the collectors' edition, the Imperial Command
  Hat, two things from places that this server doesn't have, and a prefect's, an inquisitor's and an AT-AT pilot's clothes. By the swganh wiki's list of wearables; street thugs
  and locked containers have had them since migration 127.
- What the dealers' loot kits make sells for 1,000 (patch notes of Publish 9), it was 500.

**Migration 196**, after 195. Without it, or with an older ZoneServer, everybody has the general junk. A server sets its own in `loot_rules`, `loot_pool_items` and `loot_group_pools`.

Tested: all 1260 templates 100,000 times with `loot_odds`, and its table for each compared with a list of who should have what: nothing off, nobody with somebody else's things. On a
server of its own 1,175 corpses, 205 Tuskens, 145 Kobola and 108 Aa'kuans among them: about as often as the tables say, and all that was looted arrived. A run with twenty times
as many things (`items_factor`) brought 16 groups' own things into corpses.
One of each of the 61 new or group-only kinds in an inventory, with its name. The six weapons shown, held and used, with their certificate and without
(1% of the damage; the staff needs none). Posters, the palm frond, a gong for 1,000, lances and robes sold to dealers. Every kind that can drop has a name and a model in the client's files (`tools/client/loot_check.py`).
`mmoserverdb/tests/loot_rates_test.py` compares the bands, fourteen well-known enemies and the clothes with numbers typed in from `docs/LOOT.md`, and all templates' dice with
the tables; GitHub runs it on a fresh database.

Not tested: the original client; a poster on a wall.

The poison and disease of the lance, the Nyax swords and the Janta and Donkuwah knives: #165.

### 164. Every looted thing was like all others of its kind — they differ now, to test in play

`docs/LOOT.md`, "How good a thing is".

- **What lies in the corpse is what one gets.** A looted thing was made anew from its kind, so nothing could be rolled on it. Now it is shown in the corpse with its own values and has them ever after.
- **Weapons and armor** are worn and below the standard mostly; 5 to 40% of them are better, by the level of the dead one. From level 20 on very few are exceptional, from 40 on legendary: at most 2 and 4 times the standard damage
  per second, never faster than a second, armor up to 45 and 60%. Clothes have a condition.
- **Names:** yellow for all that is better, with "(Exceptional)" and "(Legendary)".
- **One step in the database** makes a looted thing with everything it has, or nothing. Two that waited for each other are tried again.
- **Junk dealers'** "Sell All" keeps what is better than ordinary; their list shows its name.
- Weapons in a corpse say whether one is certified for them, as in the inventory.

**Migration 197** and the function `sf_LootedItemCreate`; without either everything has the standard values, as before.

Tested: the rules' unit tests, a million rolls for each level band within three standard deviations, every weapon of the pools 3,000 times in each quality, never over its cap; all templates with `loot_odds`;
`mmoserverdb/tests/loot_rates_test.py`; `mmoserverdb/tests/loot_test.py` on a database of its own, 10,000 things by 16 connections at once, connections killed meanwhile: none half made.
On a server of its own with scripted players, the rare ones made frequent for it: 22 things of 15 corpses with the same values and name in the corpse and in the inventory, taken one by one or all at once; the same
after a login; three of them seen in the trade window, traded, sold on the bazaar and bought back, unchanged. Two members of a group take the same things at the same moment, 21 corpses: each thing once. Four times the damage hits four times as
hard (150 and 600), half of the seconds twice as often. Sliced: the damage of an exceptional axe 30% up, name and poison as before. Junk dealers. A zone without the migration: everything with the values of its kind.

Not tested: the original client. What to look at there: the yellow names in the inventory, in the corpse, on the bazaar and in the title of the examine window.

Known: a craftsman can give his weapon a yellow name with "(Legendary)" in it; the values tell the difference.

### 165. No weapon poisoned, infected or burned — looted ones can, a number of times, to test in play

`docs/LOOT.md`, "Damage over time on weapons", with the reasons for each number.

- **2 of 5** exceptional and legendary weapons, and by themselves the Nightsister Lance (disease), both Nyax swords and the Donkuwah Knife (poison), Janta Knife and Staff (poison on the mind).
- **Far weaker than the original's:** at most 120 a tick for exceptional and 240 for legendary weapons, 700 and 1,000 in all, on the mind half; those had up to 1,474 a tick, which here leaves nobody more than a point.
- **1,000 to 8,000 uses,** one for each hit of somebody who is certified. They are counted in the zone and saved every ten seconds, when the weapon is put away, at a logout, a journey and when the zone shuts down. Nothing gives any back.
- It is resisted and cured like any other, and counts for loot and experience.
- The examine window shows it under "Damage Over Time", the client's own texts.

**Migration 197** and the function `sf_WeaponLastingUsed`. Weapons that people have already get none.

Tested: unit tests; `loot_test.py`: 4,000 times something off twenty weapons by 16 connections at once, every use counted once.
Live: an axe with poison and disease against a dark trooper: both take hold and tick, a use for each hit. Put away, after a while and after a logout in the middle of the fight the database has the same number, and so has the
weapon after the login. Three uses of a fire, then it is gone, from the window and the database. Without the certificate nothing takes hold and no use is lost. In a duel: 240 of health each 10 s, anew with each hit; cured by the
doctor's own pack; a potency of 27 against a resistance of 320 resisted 6 times of 7, both read it, the uses are lost.

Not tested: the original client; a journey to another planet with a poisoned weapon in hand; an attack on several at once; droids.

Known: if the zone dies or is killed (`server.sh stop` does that), the uses of the last ten seconds are back.

### 166. Nothing that is worn or held added to a skill — skill mods count, looted things have some, to test in play

`docs/LOOT.md`, "Skill mods", has the 80 mods and where each counts; `docs/COMBAT.md`, "What clothes add", what the best set does.

- **Everything worn and held together** adds at most 25 to each skill mod, food comes on top. Counted anew with every change and at the login, so nothing stays when a thing is taken off, traded or destroyed.
- **Every place that asks for a skill mod** counts them: combat, defences, healing, crafting, entertaining, surveying, foraging, terrain negotiation, a group leader's for his group, image design. They are within the combat
  rules' limits, as what is learned.
- **Looted things:** one of four better ones has a skill mod, exceptional ones one to three, legendary ones two or three; now also clothes and jewelry. How high: by the level of who had it, 2 to 25.
- **CorSec's and the Aa'kuans' things** always have theirs, also those that people have already. The clothes of Nightsisters and the Singing Mountain clan have at least one.
- **Bleeding and fire of combat moves** ask for the resistance that clothes give now; nobody had any before.

**Migration 198.** Without it nothing has skill mods, as before.

Tested: unit tests (sums in any order, the limit, negative ones, food on top, a million values by level); `loot_rates_test.py`.
On a server of its own with scripted players: a ring on and off, a ring and a belt together 25, a negative one off the sum, food on top; six times on and off without a pause; after a login; dead and cloned; at 0 condition; offered in a
trade it is off, the other one puts it on and has it; destroyed while it is worn, gone. In a fight an axe of 6 seconds comes every 4.6 with 25 of polearm speed learned (4.5 by the rules), every 3.0 with 25 more from a jacket, and every 4.5 without it
again. A tailor with 100 and 25 from his clothes assembles with 125.
With the chances raised for it: what was rolled is the same in the corpse, in the inventory, after a login, traded, sold on the bazaar and bought back. A group leader with 25 of group terrain negotiation: both walk uphill faster while she
wears it, he no longer when he leaves. A zone without the migrations drops things as before; with the same dice the rules give exactly what the last version gave.

Not tested: the original client; travelling to another planet; a group leader on another planet, whose clothes are asked from the database (only the query itself was tried).

Known: here one ring takes the places of both hands, so two of the Aa'kuans' rings can't be worn at once.

### 167. No attachments and no sockets — both are there, to test in play

`docs/LOOT.md`, "Attachments".

- **Armor and Clothing Attachments** on humanoids, 1 of 1,000 at the bottom to 1 of 50 for the strongest here, twice as many on marauders and the two Force groups. No dealer takes them.
- **Dragged onto a crafted piece,** also a worn one, an attachment fills a socket and leaves its best skill mod that is better than what is there. If nothing would get better, nothing is lost.
- **Sockets:** up to four on crafted clothes and armor, by the craftsman's assembly skill; a master has 2.2 on average. A factory copies them. None on skirts, jewelry, backpacks, looted things, and on what was crafted before.
- **One step in the database** takes the attachment, writes the skill mod and fills the socket, or does nothing.

**Migration 199** and the function `sf_AttachmentInsert`; without either there are none, as before.

Tested: unit tests (the five tapes of the guide of 2004, a seventh mod, sockets at 60 to 125 skill); `mmoserverdb/tests/attachment_test.py` on a database of its own with 16 connections: one attachment onto two pieces, two onto the last socket,
eight times the same, four onto four; 4,000 tries while everything changes hands; connections killed in between: never two, never half.
On a server of its own with scripted players: onto a jacket in the inventory, onto the worn one (20 instead of 12, at once), out of a bag; a helmet; refused with nothing changed: nothing better, no socket, a skirt, a ring, a looted jacket, a helmet for clothing's and
a jacket for armor's, a pistol, what somebody else wears or carries, somebody else's attachment, in a trade window (either of the two), on the bazaar (either), the pattern in a factory crate. 30 attachments each sent onto two pieces, twice onto one of them, in the same
moment, every third into a bag meanwhile: each went in once. Mods and sockets are the same in the trade window, after the trade, in the bazaar's window, after buying, after a login. 20 jackets of a master: 2.45 sockets on average, 1 to 4; a skirt none; two copies out of a
factory's crate the same number, and an attachment on the one changes nothing on the other.

**The last thing in a factory crate was lost:** the crate and its pattern were deleted before the copy was made. They go after it now. Known: crafting takes components out of crates the same way, so the last one there may still be missing.

Not tested: the original client; armor made by an armorsmith (only the rules, and an attachment on a helmet given sockets by hand); a factory running by itself. What to look at in the client: the skill mods under their heading in the examine window, "Sockets available", dragging onto a piece in the inventory and onto one that is worn.

### 168. No stims — humanoids have some, to test in play

`docs/FOOD.md`, "Stims"; who drops which: `docs/LOOT.md`, "Stims".

- **The seventeen** that were looted from Publish 11.3 on: accuracy and speed for pistol, carbine, rifle, one-hand, two-hand, polearm, unarmed and thrown weapons, and Mask Scent.
- **10 to that skill mod for 5 minutes,** five uses, each half of the drink bar. Not with the same again nor with food for the same skill mod; then nothing is used.
- **3% of the humanoids** have one (our own choice), ten groups only certain ones. The general dealers pay 35 (our own choice).
- They are food to the server: the same rules, icons, saving and stomach. `loot_group_pools` can stand in for the pool of a row in `loot_rules` now, not only for those of the general roll.

**Migration 200.** Without it nobody has any, as before.

Tested: unit tests (the rules of a stim, a group's own list for a row of `loot_rules`); `loot_rates_test.py`: the rate for every template, the ten groups' lists, what is written on each. Without the migration `loot_odds` gives
exactly what the last version gave with the same dice.
On a server of its own with scripted players: each of the seventeen once: 10 more, its icon for 300 s, one use less. The same again, another of the kind, and with Jawa Beer in the way or in the way of it: refused, nothing used; so is a third
with a full bar. With 25 from a jacket 35 more. After a login and on Corellia it goes on; over when its time is up. Twenty clicks in one moment are one use; the last use takes the thing away. Not from the bank, somebody else's inventory
or a trade window. In a fight a weapon of 6 seconds comes every 4.8 instead of every 5.4. With the chance raised, 33 humanoids of twelve groups had one each, of their group's kind, the same in the corpse and in the inventory. The dealer pays.

Not tested: the original client; dying with one at work (it ends like food); in play whether 3% is right.

Known: `/maskscent` wasn't written yet, so the Mask Scent stim only showed in the list of skill mods; it counts since #172.

### 169. Open: what loot can't do yet

- **Schematics** can be learned and drop (#214, `docs/SCHEMATICS.md`). Open: what comes from places that aren't on the server.
- **Components of creatures and enhancements** (krayt tissue, scales, the Nightsisters' layers, the Jantas' blood, energy capacitors, vibro motors): the slots are there, and what goes into a weapon's counts now (#215); nobody drops them.
- **Crystals, pearls, lightsabers:** with the Jedi (holocrons: #303). Treasure maps: #355.
- **Loot types for groups** (master looter, lottery; 24 February 2005): the server offers the list but ignores the answer.
- **Lairs** have nothing, and how much the Force sensitives' luck brings is our own figure (#303).
- **Clothes of the Nightsisters and the Singing Mountain clan, stormtrooper, marauder and Mandalorian armor:** no source of the time says that they dropped (docs/LOOT.md, "Whose own things").

### 170. Auctions cost nothing and nobody won them — bids are paid for and the highest one gets the thing, to test in play

`docs/BAZAAR.md` has the rules and what each rests on.

- **Bids were free,** no auction was ever awarded, a bid after the end was taken, and whoever bid less than the highest bidder's limit became the
  highest bidder with that limit. Every bid was answered with "The bid was posted successfully."
- **Now the highest limit leads,** at a credit more than the second one or what he offered. His limit is taken from his credits when he bids and goes
  to his bank when somebody else leads. At the end the seller has the price and the winner the thing; what he didn't need comes back.
- **Each step is one transaction,** and settled once: outbid, taken back, over, over while the server was down, two bids at the same moment, the
  bidder offline, a full bank, a server or a connection that stops in between.
- An auction can last 7 days, 24 hours and 60 minutes, as the client's sliders go. More than 7 days was refused.
- "Instant Sale Item Purchased" is what a mail about something bought is called now; it was "Auction Won".
- A listing that can't be ended for some reason no longer keeps the others waiting: `sp_TradeExpire` does each in a transaction of its own.

**Migration 201, ZoneServer and ChatServer belong together.** With the older ones bidding doesn't work, all else does; with the new ones but
without the migration every bid is refused ("The bid was invalid") and nothing is taken. `sf_BidAuction`, `sf_BidUpdate` and `sf_CancelLiveAuction` are gone.

**Auctions that run when it is installed** go on until their time is over. The bids so far were free, so they don't count: their highest bidder gets the
mail that he was outbid, the auction stays under his bids, and the price is what the seller asked again. For auctions from before migration 152 that isn't
known, and the last bid stays the price to begin with.

Tested: `auction_test.py` on a database of its own with 50 connections: every refusal; 300 auctions with bids in any order against the rules
written down a second time; 38 bids at once, 50 times the same one, bids against the end and against taking it back, 2280 crosswise; 300 connections
killed; a full bank; bidder and seller deleted. After each part all credits and things accounted for. `trade_test.py` and `vendor_test.py` once more. Migration
201 twice on a database with old bids.
On a server of its own with three scripted players: every refusal with its number; what each sees of a bid in the four lists; every mail with its text; the
seller away when it ends; the bidder gone before the slow database answers; 15 times two bids in the same moment, and a bid against taking the auction back;
eight auctions ending while 624 bids come in; a double click; 130 of the zone's database connections cut while they waited with a bid; ZoneServer and
ChatServer killed (`kill -9`) in the middle of bids; three auctions ending while everything was down. Each time no credit was missing, each screen showed what
the database had, and each mail came once. With the new servers on a database without the migration: selling, buying, taking back and fetching as before.

Not tested: the original client; auctions of resources in play.

### 171. Armor couldn't be coloured when it was crafted — it can, to test in play

- **No armor had rows in `draft_schematic_customization`,** which clothes have, so the last step of crafting offered only a name. All pieces an armorsmith
  can make have them now (91; the client's files have no colours for the padded belt, the Ubese bandolier and the Ubese gloves), with one to four parts each.
- **Parts, palettes and the colour a piece has by itself** are the client's: `tools/client/crafting_colors_sql.py` reads them out of its templates and
  `customization/`. The same tool finds 523 of the 537 colours that clothes have here.
- **How many he can choose from:** one more for each point of Armor Customization, at most the whole palette of that part. "The Armor Customization skill mod
  determines how many colors the armorsmith can pick from (note, some items may not have all colors available for selection. The available colors depends on
  the palettes used for that item)" (patch notes, Publish 4, 13 November 2003). A master has 255 points, which is all of the 256 colours of cloth.
  Chitin has 10, metal 144, leather 96, the Ithorian armors 13.
- **Up to four colours:** only the first two were kept. The third and fourth are now, also on seven clothes that have them.
- **The first colour of a palette** showed as the one the thing has by itself, on clothes too.
- **What a factory makes and what comes out of a crate** had no colours, clothes neither. It has its pattern's now.
- **The bazaar's window** is told a thing's colours (the last field of its details, empty until now).
- **Whoever bought or fetched something crafted didn't see it** until his next login: it had the crafting tool as its private owner, and such things are only
  sent to him. It has none now, and the migration takes it off everything that is there.

**Migration 202 and the ZoneServer belong together:** the older one can't keep the colours of what is crafted with it. Without the migration
everything is as before. Pieces that are there keep their looks.

Tested: unit tests (the colours as the client gets them, how many a skill allows); the migration twice. On a server of its own with scripted players: a chest
piece of Zam's armor with three colours, among them the first and the last of a palette, a bracer of the Kashyyykian hunting armor with four, a Tantel
chest piece by a smith with 120 points (a colour beyond them becomes the piece's own): each offers the parts of the table; the colours are the same on the finished
piece, worn and seen by somebody else (not the bracer, it is for Wookiees), after a login, in a factory's copy, out of a crate, in the trade window, after the trade, in the bazaar's
details and after buying. Gloves of a tailor as before. The new ZoneServer without the migration: clothes as before.

Not tested: the original client; how the colours look; a factory running by itself.

Known: owners could change the colours of composite armor themselves from its radial menu (Armorsmith FAQ, official forums); that is missing. Crafted clothes may
be offered more numbers than the palette of a part has colours, as before.

### 172. `/maskscent`, `/conceal`, `/areatrack` and `/rescue` did nothing — they work, to test in play

`docs/SCOUT.md` has the rules, the numbers and what each rests on.

- **All four were empty:** a scout's musk and a ranger's camouflage, tracking and rescue were learned and had no effect.
- **Creatures look once** for a player who hides when he comes within 64 m, and then leave him alone or attack. Camouflage kits have uses now ("Quantity");
  crafted ones had them already, the others get 5.
- **`/areatrack`** has the client's two windows; the names in it are the client's (`creature_names`, migration 204).
- **`/rescue`** never draws anybody into a fight between players.

Migrations 203 and 204; without 203 the commands do nothing, as before.

Tested: unit tests (chances, times, experience); the migrations twice. On a server of its own with scripted players: past six aggressive animals of level 7 at 95%; the
same without a mask, five attack; noticed at 60 m and not attacked, near and attacked; a krayt; a concealed friend beside raiders; every refusal; the tracking
windows of a novice, with Tracking II and of a master; moving while tracking; four raiders that turn on the ranger; the zone without the tables.

Not tested: the original client; two rangers, hiding from the other side of the civil war, mounts; other planets than Tatooine and their kits.

### 173. Traps couldn't be thrown — they can, to test in play

`docs/SCOUT.md`, "Traps". Eleven kinds, by `/throwTrap` or by using the trap, through the combat queue and with its states. Migration 205 (`trap_types`)
gives those that are there already their uses too; without it a trap does nothing, as before.

New in the combat rules: a defence against states can be below 0 (the Stink Bomb), and then they land more often.

Tested: unit tests; the migration twice. On a server of its own: each of the eleven kinds on an animal with its state, its effect, text and experience; 5 s between two
throws, the last use takes it away; half speed with the dart, none in the net; too far, too little skill, on people; the two bombs on two creatures at once.

Not tested: the original client; creatures above level 20.

### 174. Camps healed nobody and never ended — they do, to test in play

`docs/SCOUT.md`, "Camps"; what was wrong is in #131. Migration 206 (`camp_types`); without it a camp stands until its owner takes it down, as before.

- **A second camp** could be set up: he was told that he has one already, and got another.
- **In and beside towns** the zone looked for the town where none is ever found; so a camp could stand in one, and foraging there was as good as anywhere. The
  same way it looked for other camps (they could stand in each other), and for the camp that an entertainer is in: he can heal mind wounds there now.
- **How good a kit he can use** goes by the `camping` skill mod, one box below the kit's schematic, no longer by one skill.
- **The ratings** of the better camps are 0.65, 0.75, 0.85, 0.95 and 1 (they were 0.70 to 0.90, a guess), also for medics (`docs/MEDICINE.md`).
- The control panel's window says the camp's own numbers and counts the visitors.
- **Field bases** have crafting stations now, the high tech one two.
- **The fires, chairs and panels of four camps** (all but the basic and the improved one) were each other's: the zone took the number of the deed's line for the
  structure's. The high tech field base has its eight white chairs now, the high quality camp its six folding ones; the field base's fire stays where the tester put it (#43).
- **Every 40 m,** where the zone's grid has its lines, a player who walked left all regions he was in and entered them again. Not any more.

Tested: unit tests; the migration twice. On a server of its own: a basic camp with a visitor from beginning to end, its panel, a second one, one beside it; its owner
walks away, somebody else takes it over; he fights in it; it ends by itself (with a shorter time); hurt and wounded in it for five minutes with a medic; its experience; where
none can be, a town too; what stands in both field bases; the zone without the tables.

Not tested: the original client; how the bigger camps look now; crafting at their stations; whole 55 minutes; the healing of the better camps; entertainers in one.

### 175. Foraging never found anything, harvesting gave a point for each unit, everybody saw everything of a creature — fixed, to test in play

`docs/SCOUT.md`, "Harvesting", "Foraging", "What a scout sees". Migration 207; without it harvesting and examining are as before.

- **`/forage` and `/medicalforage`** always ended with "There is nothing in this area to forage.": the test for the place he searched could never be true.
  Once it found something, two things at the same moment could end the zone: the procedure that makes them left its connection to the database unusable.
- **Scouting experience** was the number of units: 900 for one harvest of a pudgy nudfuh, level 9. It is what players measured for each level now (69).
- **How many units** goes by the creature's level, his skill and the place now, as players measured it, or by the guide's quantity where that is more, as for the
  large herbivores; many predators give more than before. `harvest_by_level` = 0 in `scout_settings` goes back to the guide alone.
- **Every scout of a group** harvests a corpse once, with the group's bonus.
- **`/harvestCorpse`** couldn't read what comes after it and only ever said that there is no such thing; the radial menu worked.
- **Without `creature_knowledge`** an examined creature shows its armour only.

Tested: unit tests; the migration twice. On a server of its own: four finds in one place, then none, and again 25 m on; the same corpse harvested by one scout alone and by
two of a group; examining with three amounts of knowledge.

Not tested: the original client; bait; `/medicalforage` since the change; harvesting in caves.

### 176. Open: what scouts and rangers can't do yet

- **"It seems that you are being stalked by %TO."** (a novice ranger's sense): creatures here have the stalker trait but don't stalk.
- **Field bases** of Special Forces aren't on the planet map, and they can't requisition goods there.
- **Bigger camps' pieces** are still where we guess (#43).
- **How often traps work:** the wiki proposes (level / trapping + 0.05) x 70% for failing, its players say that a master ranger traps what is below 120 "with almost no
  problem" and nothing above. We follow the players.
- **Milking** is there since #290, baby creatures since #284.
- **Droids** that throw traps and harvest are there (#238); resources, traps and hiding for pets wait for creature handlers.
- **Experience for foraging:** the client's help says there is some, players of 2003 said there wasn't. None here.
- **Leaving a planet** ends hiding, and a camp whose owner logs out is abandoned after a while: he gets no experience for it.

### 177. The garrisons in the towns all looked south — fixed

Migration 107 made guard posts of the towns' soldiers (`docs/FACTIONS.md`) and gave all of them the same direction. Migration 208 takes the one each had
in the base data.

### 178. On Windows the servers' clock started over after 49.7 days — fixed, Windows not tested

- The clock was the milliseconds since Windows started, in 32 bits. When it started over, everything that waits for a time (cooldowns, buffs, logging out)
  would have waited for up to 49.7 days. It's now the milliseconds since 1970 in 64 bits, as on Linux.
- Three servers kept the time of their last heartbeat in 32 bits, so it was always due. Only a line in the debug log hung on it.
- 19 January 2038, when seconds since 1970 leave signed 32 bits: servers and MariaDB 11.8 were run over that moment with a shifted clock on Linux.
  No mail was stored from then on: `sf_MailCreate` and `sf_TradeMail` took the time as a signed 32-bit number. Migration 209 changes that.
  MariaDB before 11.5 can't store such dates in its TIMESTAMP columns.
- The original client crashes when its mail window or its list of support tickets shows a time after that moment. Both are sent 28 years earlier:
  weekday, date and time of day are right, the year isn't. The database has the real time.
- The original client also crashes at the login if its own computer's date is after that moment. The server can't help that.

### 179. Open: the list of support tickets stays empty

`sp_CSRTicketActivityGet`, which tells the client at the login that there are tickets, looks for `bugreport = 0`, `sp_CSRTicketGet`, which lists them, for
`bugreport = 1`. A player with one ticket never sees it. Which of the two is meant has to be found out first.

### 200. Every quest had to keep its own state — the quest manager does it now, to test in play

New (Dec 2026), `docs/QUESTS.md`. A quest is a row in `quest_definitions` with its rewards in `quest_rewards`; the scripts take it, bring it on, count and
finish it. No new quest comes with it.

- **What is kept:** the step, counters, a time to wait for, when it was taken and finished, how often it was done. Loaded when a player comes into a zone, saved with each change.
- **Rewards** (credits, things, experience, standing, a badge, a command) are paid with the step in one transaction, once.
- **New for scripts:** experience, standing with any faction, badges, waypoints for a player.
- **The client's quest journal** (player object, package 8) was always empty, and its fields had a wrong length and 22 bytes too many. It shows the
  quests now that the client's own files describe. Which field is which was tried with the original client: 4 the completed rows, 5 the active ones, 6 the
  quests of `datatables/questlist`.
- **The theater managers' quest** uses it. Its pay is in `quest_rewards` now, `crowd_pleaser_shows.payment` isn't read any more; migration 230 takes a server's own
  values and everybody's progress over.
- **Standing** was written as the new amount; it is the change now, as with experience, so that two that change it at once don't undo each other.

**Migration 230 and the ZoneServer with its scripts belong together.** Without the migration there are no quests: the theater managers have no time for anybody, nothing else
changes. With the migration the ZoneServer from before works as it did, with the old tables, which stay; what is done with one isn't known to the other.

Tested: unit tests (the manager with the database's answers late, missing and refusing; 11), and `mmoserverdb/tests/quest_test.py` on a database of its own: every refusal, 16 connections
with the same call, 16 characters at once whose credits, experience and standing are changed by others meanwhile, connections cut in the middle of 80 series of steps. The migration twice, with progress
in every step of the old quest, and again after the new one had gone on.
On a server of its own with scripted players:

- One step with credits, two things, experience (one of them over the limit), standing, a badge and a command: once each, in the client and in the database, also after the next login.
- A full inventory, more credits than can be carried, a reward that doesn't exist, a wait, one that ends while he is away, giving up and starting again, failing, a repeated quest.
- Quests taken and finished as fast as they can be asked for while the zone was killed (`kill -9`) five times and its connections to the database were cut, 54 of them
  while they waited in the middle of a payment: always one credit for each quest done, and he sees them all.
- Begun on Tatooine, finished on Naboo, known on Tatooine again. New scripts taken over by the running zone.
- The theater managers: twenty situations with the script from before and with this one: the same pages, pay, scrolls and steps. A whole series as a dancer and one as a musician, from the
  offer to the scroll and what it teaches (with one person to entertain and shorter shows).
- The original client (April 2005): its journal at login, after a reconnect and while quests change: taken, next task, done, gone.
- Without the migration: the managers have no time, login and everything else as before.

Not tested: a real 24 hours' wait, two performers at one theater, our own wait times under a full server.

### 210. Nobody could be brought along — NPCs follow a player, to test in play

New (Dec 2026), `docs/SCRIPTING.md`, "Followers": for those a player escorts, later for pets and droids. The follower walks where the player has
walked, 3 to 6 m behind, through doors and over the floors of rooms.

Measured on a server of its own with scripted players, four positions a second, distance to the player at each step of the follower:

| | steps | median | 95 % | furthest | brought nearer | lost |
|---|---|---|---|---|---|---|
| to Jabba's palace from 1300 m north, up the rocks and into the hall | 936 | 4.4 m | 4.5 m | 5.4 m | 0 | 0 |
| from the east | 934 | 4.4 m | 4.6 m | 5.3 m | 0 | 0 |
| from the south | 915 | 4.4 m | 6.1 m | 8.8 m | 0 | 0 |
| from the west | 927 | 4.4 m | 4.5 m | 5.0 m | 0 | 0 |
| ten places in the streets of Mos Eisley | 948 | 4.4 m | 4.5 m | 5.2 m | 0 | 0 |
| its cantina: four rooms, out, the same backwards | 340 | 4.4 m | 4.6 m | 4.9 m | 0 | 0 |
| three escorts of Jabba's, about 1 km each, after a fight | 1944 | 4.4 m | 5.3 m | 13.3 m | 0 | 0 |
| running in circles | 98 | 4.2 m | 4.5 m | 4.6 m | 0 | 0 |

- **A speeder** at 15 m/s: lost at 57 m, it stands there; found again when he comes back on foot.
- **A fight** with three armed thugs, twice: 10 to 12 m behind him; 9 of their 84 blows hit it, it lost 82 of its 1062 health (a second time 3 of 84). Then on as before.
- **A connection lost** for 75 seconds: it stood where it was, and followed from there after the login. After more than
  ten minutes it followed nobody any more.
- **Put into another room** without a way: beside him after 20 seconds.

Steps through a wall by the follower alone, and steps under the ground: none. (The scripted player of Mos Eisley cut some 35 corners of walls himself,
and the follower went there after him.)

Two crashes of the zone fixed with it. A player who was taken far away out of a building (a shuttle, a script) stayed known to its rooms, and once he had logged
out, whoever went from such a room crashed the zone. A script that put a player out of a room left him on the room's list, and the zone crashed when he went in again.

Not tested: how it looks in the original client, a real elevator, pets and droids (there are none yet), many followers at once.

### 211. A step of a quest gave all its rewards — one of several, by chance or by choice, to test in play

New (Dec 2026), `docs/QUESTS.md`, "One of several", migration 240. Without the migration every reward is given, as before.

Rewards of a step can be a group, of which chance or the player picks one. What chance picks is the same however often it is asked for: a full inventory, a zone that goes
down or a lost answer gives no second draw. The payment itself is as before, in one transaction with the step.

Tested: unit tests; with a scripted player on a server of its own: twelve quests with a drawn pay, a full inventory first, choosing, choosing nothing; the zone killed
three times and its connections cut while quests were done as fast as they can be asked for: always exactly what was drawn, once for each.

### 212. No theme park — the 27 jobs in Jabba's palace, to test in play

New (Dec 2026), `docs/JABBA.md`, migrations 241 and 242. Reelo Baruk, Barada, G-5PO and 8-LOM are new; Ree-Yees, Ephant Mon, Porcellus and Bib Fortuna stood
there and had nothing to say.

With it: a conversation that was sent to a page it doesn't have crashed the zone; it ends now.

Without the migrations the palace is as it was.

Played through on a server of its own by scripted players, from the offer to the reward, all 27: the pay, the standing, the things and the badge, the waypoints, the givers'
order. Their way to the places and back was a jump, but for the three escorts, which were walked. The four Jawas of the fifth job were fought, the other enemies
killed by a word. Besides: too little standing; declining, giving up, taking it again; an escorted man who dies;
a job's thing hidden in the bank; closed rooms after 0, 6, 12, 15 and 27 jobs, the warning, and who walks in all the same; 8-LOM; two of a group near and far; the warehouse
with somebody inside; the zone killed while somebody comes along: he is where he was fetched, and the waypoint too. The migrations twice, and a server without them.

Not tested: with the original client; the strong enemies in a real fight; a whole series by one person at a player's speed.

### 213. Open: what the jobs in Jabba's palace can't do yet

- **The original client's behaviour** at a closed door of the palace is only known from its messages: it should stop there.
- **The journal** doesn't show the jobs: the client's own has no place for them.

### 236. Nobody in the towns had work — 159 people with 463 jobs on nine planets, to test in play

New (Dec 2026), `docs/GIVERS.md`, migrations 256 to 265. Those whom the client has its own texts for (`static_npc/`) stood around or weren't there; now they have the quest sign, talk, and hand out one to six jobs
each, one after the other: Tatooine 106, Naboo 58, Corellia 103, Talus 40, Rori 39, Dantooine 23, Dathomir 50, Endor 17, Yavin IV 27. Two record keepers, for Tatooine and Dantooine.

**ZoneServer, scripts and migration 256 belong together;** 257 to 265 are a planet each. Without 256 the theme parks work as before.

With it, for all scripts: `World.ClearGround` can also look in the open ground that belongs to a town (`besideTowns`).

Tested on a server of its own with scripted players:

- **All 463 jobs from the offer to the pay:** talk, waypoint, who is there and his words, the thing, credits, standing and things exactly as listed and once, no waypoint left, "no more work" at the end. The ways out were jumps; the
  123 escorts were walked, 400 to 1100 m each. Most enemies died by a word; those of 17 jobs were weakened and beaten in a fight.
- **Whoever works for another:** stays with him or leaves him (thing, job and waypoint are gone), also from another planet. Declining, giving up, again at another place; the thing thrown away; a contact and an escort who die;
  neutral and the other side; who comes after another; a group of two, both are paid; both record keepers: anew, left as it is, only once, also after the next login.
- **The zone killed** (`kill -9`) while somebody comes along: the people and the waypoint are where they were. Right after the pay: paid once. Within the same second the thing that was handed over could stay in the inventory; it is good for nothing.
- **Every giver** has a place for jobs around them (asked of the zone for all 159).
- The migrations twice, from a database at 255 and on a fresh one, MariaDB 11.8 and 10.11 (`mmoserverdb/tests/quest_givers_test.py`); one employer at a time and the record keepers in the unit tests.
- Jabba's palace, both factions' theme parks and the hermit of Hero of Tatooine as before.

Not tested: the original client; the stronger enemies in a real fight at full strength; travelling to another planet and back in the middle of a job.

### 237. Open: what the people with jobs can't do yet

- **Three schematics given as pay** can't be learned: the shellfish harvesting tool (Rakir Banai, Vardias Tyne), the medic's stimpack A (Melios Purl) and the personal shield generator of the imperial test (Xaan Talmaron). What they make isn't known here yet.
- **"This task is beneath your capabilities"** (`static_npc/default_dialog`): somebody heard it in January 2005 from Tolan Nokkar, but nobody wrote down from which level on. Here nobody is refused.
- **Pay without a source of the time:** 145 jobs, most of them on Corellia, Dathomir and Yavin IV (`tools/reference/quest_giver_jobs.csv`, certainty low). Whoever knows better corrects the table.
- **Slow to strike:** four enemies in some three hundred (on Dathomir and Endor) spoke or stood there for more than 15 s before they struck. The reason isn't known; steep ground is a guess.
- **Surlin Rolei's seven jobs** for the Royal Security Forces.

### 238. Nobody could have a droid — all of them with their modules, to test in play

New (Dec 2026), `docs/DROIDS.md`, migrations 266 to 268. A droid's deed did nothing. Now it makes a control device in the datapad; the droid is called and stored, follows, stays, patrols, guards and fights,
is taught its words and named, needs batteries, is repaired and painted, and all of its modules work but what belongs to the space expansion. Two players can trade the devices.

**ZoneServer and migrations belong together:** without 267 nobody can have a droid (the log says so), without 268 those with a personality can't be taught. An older ZoneServer runs with all three.

Tested with scripted players on a server of its own:

- **Making one:** three modules, then an advanced R3 of them with two clusters and armour, in colours; what fits which slot; the deed used, and used three times at once; the droid as a crafting station for the next.
- **Life:** calling, too early, a second one, in a fight, in one's own and in somebody else's house, following through a cantina's rooms and out again; stored by menu and word, after a lost connection, after the master's death; the next login.
- **Commands** by voice, `/tellpet`, name and brackets, also a friend's and a stranger's; new words, a name; patrol, guard, attack on creatures, on another player and his droid in a duel, and the end of it.
- **Out of action:** up after two minutes, stored after four, two points of vitality for a creature that kills.
- **Power** down to nothing, batteries, a power droid; kits, packs, paint that fades, a repair droid, auto-repair alone and in a group.
- **Every module**, with a second player where there is one to see or hear it. A droid with a personality taught in a talk.
- **Things in it:** full, too far, somebody else, put in and stored at once, the zone killed (`kill -9`) right after something was taken out: each thing was there once. A manufacturing schematic in and out.
- **Trading** the device with what is in it, called or stored meanwhile, a sixth one, two deeds at once for the last places.
- **Database:** deeds and droids with eight connections at once and with connections killed in between (`mmoserverdb/tests/droid_test.py`); the migrations twice, from the state before and on a new database, MariaDB 11.8 and 10.11.

With it: whether a creature is in the world already began with a chance value for what is made without a template; a droid that had been called was now and then seen by nobody.

Not tested: the original client; travelling with one out; a song and the effects as they look and sound; a maintenance run's real time (100 minutes); many droids at once.

### 239. Schematics of droids asked for the wrong parts — fixed

New (Dec 2026), migration 266, `docs/DROIDS.md`, "Making them". Five advanced models needed the finished deed of the same droid instead of a chassis, 22 slots for modules and armour a part of a ship, and the
scout's trap module came out as a drink container. Now the slots take what the client's data says, what is built in ends up in the droid, and its colours can be chosen.

### 240. Open: what droids can't do yet

- **In the group list** they don't appear: the group object knows players only. The command for it shows that the droid doesn't understand.
- **In a ship:** astromechs and droid programs are there now (#264); the interplanetary survey droid isn't. (A bounty hunter's droids don't work in space: "You are unable to track your opponent while out in space".)
- **`/consent`:** a stranger's droid can be painted by somebody of the same group; in the game its master had to consent.
- **Where one may be called:** everywhere outside a fight. The wiki knows limits outside of towns (`docs/DROIDS.md`, "Questions").

### 241. Open: a container takes one thing more than it holds

Found with the droids' storage: `checkCapacity` is asked for the room that the *contents* of a thing need, which is 0 for a single thing. So a full bag, chest or inventory takes one more. The droids' storage counts it.

### 242. NPCs said nothing when their words weren't one of the client's texts — fixed

Found with the droids' barker. Whatever an NPC says is looked at for a text of the client's (`@file:key`). On Linux the search that found nothing looked like one that had found something, and an empty line went out.

### 226. No Rebel and no Imperial theme park — 48 and 38 jobs, to test in play

New (Dec 2026), `docs/FACTION_PARKS.md`, migrations 250 to 253. The Rebels' hideout on Corellia was empty, the Emperor's Retreat had three pilots' trainers in it; Han Solo and Nien Nunb sat in
the cantina on Lok and had nothing to say. Now 17 givers have work for the members of their side, and there are guards, doors that open one after the other, and two record keepers.

**ZoneServer, scripts and migration 250 belong together:** without it no theme park has any jobs, Jabba's neither (the log says that a column is missing). Without the other three all is as it was.
The Rebels' jobs need the zones Lok, Dantooine and Yavin IV after the first eighteen.

With it: who had been brought to the palace and was left standing at once added his waypoint to the datapad again, where it stayed.

Tested on a server of its own with scripted players:

- **All 48 and all 38 jobs from the offer to the pay:** talk, waypoint, who is there, his words, the thing, credits, standing, things and badge exactly as listed and once, no waypoint left. The ways out were jumps; the
  23 escorts were walked, 850 to 1250 m each, on all five planets. Most enemies died by a word; an Imperial sergeant and his stormtrooper, three bandits, Borvo, his thugs and his mercenary
  were weakened and then beaten in a fight.
- **Who gets in:** neutral, the other side, on leave, covert, overt; all doors of the retreat at each of its stages, the temple's two; the warning, and who walks in all the same is put out.
- Declining, giving up (the thing is taken back), again at another place; the second giver too early; a contact and escorts who die, the thing thrown away; a group of two; the record keepers in every state, and all from
  the start again.
- The zone killed (`kill -9`) while a prisoner comes along: he, his guards and the waypoint are where they were.
- What is worn is worn, and its skill mods count.
- The migrations twice, on a fresh database too, and that each of their rows is there (`mmoserverdb/tests/faction_parks_test.py`); pairs of rewards, members and givers on other planets in the unit tests.
- Jabba's palace as before: jobs, two escorts, failing, giving up, 8-LOM, rooms.

Not tested: the original client; the stormtroopers and other strong enemies in a real fight; a whole park by one person at a player's speed.

### 227. Open: what the two sides' theme parks can't do yet

- **Imperial pilots** get to their two trainers in the retreat (#228), but there are no pilots yet.
- **Jeremes Kelton** (the Rebels' 31st) should be attacked himself; here the stormtroopers go for the player.
- **Skill mods of the AT-AT and TIE pilots' suits** and the values of the rifle barrel, sword core and dispersal mechanism are guesses: no source has them.

### 228. Anybody could wear the two sides' armor and uniforms — fixed, to test in play

New (Dec 2026), migration 254, `docs/FACTIONS.md`, "What only members may wear". 25 kinds of things have a rule (`wear_rules`): Stormtrooper and Marine armor for combatants and Special Forces, the
reinforced stormtrooper armor, the pilots' survival suits and the Imperial Command Hat for Special Forces alone. When the status is over they go into the inventory, even into a full one; backpacks stay on.
Until now the server read the side of a thing from the wrong place in the base data, so everybody could wear all of them. Whoever wears something now that he may not finds it in his inventory after his next login.

With it: a crate could put a thing into a container that held more than fits in.

**Doors** (migration 255, `docs/FACTION_PARKS.md`): the ruins on Dantooine let in Rebels who take part in the war, as the hideout does. Imperial pilots get as far as their two trainers in the Emperor's Retreat.
Nobody else needs to get into the ruins: there are Captain Ackbar and Mon Mothma with their people and two trainers of Rebel pilots; the badge for finding them is given outside; no terminal, no mission.

**The ZoneServer and the scripts belong together;** without the two migrations everybody wears what he likes and the doors are as before.

Tested on a server of its own with scripted players: eight things tried on as neutral, Imperial (on leave, combatant, Special Forces) and Rebel (combatant, Special Forces); Special Forces to combatant while a suit is worn: off, its skill mods gone, the
combatant's armor stays; resigning with 80 things in the inventory: the 81st lies there, and at the next login too; worn from before the rule; a Rebel's backpack with something in it; the zone killed (`kill -9`) six times around the
moment: every piece there once, and in the inventory after the next login. The retreat with and without the pilots' skill, on leave, neutral and as a Rebel; the ruins as neutral, Imperial and Rebel in all three states, and
Captain Ackbar's first three jobs. The migrations on a fresh database, twice, and on one that had 250 to 253 already. Not tested: the original client.

### 225. Any language could be spoken, and most species didn't understand Basic — fixed, to test in play

Fixed (Dec 2026, migration 247). The zone took whatever language the client named (a text that is no number even ended the command with an
error); now it has to be one the player speaks, else he is told he isn't fluent in it. Which species starts with what follows the client's skill
table and the language notes of the swganh wiki: everyone understands Basic (only humans had the skill for it), Wookiees understand Basic but
speak Shyriiwook alone, Twi'leks also have Lekku. The migration gives the characters there are the same. A character whose language is one he
can't speak speaks the first one he can.

**Learning a language:** another player teaches it (`/teach`, or Teach in the menu of a group member). Speaking and understanding are two skills,
cost no skill points and can be passed on by whoever learned them. Wookiees can't learn to speak another language, nobody else Shyriiwook, and
Lekku stays with the Twi'leks.

**Teaching in general** was tidied up with it (rules: swganh wiki, "Skill Teaching"): both have to be in the same group and at most 10 m apart,
also when the pupil accepts; the teacher can close his window; both get the messages the client has for it. A pupil whose teacher left or closed
the window badly stayed "already being taught" until the next restart: now for a minute at most (our own choice). The open windows kept a pointer
to the other player, who may be gone when they are answered. Teachers get no apprenticeship experience: it was as good as gone by publish 14.1.

What is said goes out as it was typed, with the speaker's language: the client garbles it for those who don't understand it.

On the way: messages with names from the client's texts carried random numbers as object ids (`ProsePackage` left them unset); they are 0 now.

Tested with two characters, a Wookiee and a human: speaking, refusing and learning Shyriiwook, learning a brawler's skill. Not tested: the
original client.

### 214. Looted and given schematics couldn't be learned — done, to test in play

New (Dec 2026), `docs/SCHEMATICS.md`, migration 243. A thing with "Learn Schematic" teaches a draft schematic that no skill brings, mostly for a few uses:
the four of Jabba's palace, and 53 others that are looted or belong to quests. 30 kinds drop, and the looted parts the tailors' ones need.

- **ZoneServer and migration 243 with its functions belong together.** Without them nothing teaches anything, as before.
- **A use goes when something is assembled,** not on a critical failure. If the zone goes down before the thing is made, he has the use back at the next login; the resources are lost.
- **Apart from this:** a crafting tool can be a part (the aprons need one); a factory takes looted parts without a serial number for "identical" ones.

Found on the way: old rows gave these schematics empty slots; nobody had them, so nobody saw it. The DE-10 pistol took 38 seconds for an attack.

Tested on a server of its own with scripted players: learned with the skill, without it, known already, the same thing five times at once, five aprons at once; somebody else's thing, one offered in a trade, one just traded;
in the list at once, after a login, without the skill and with it again; the belt until its uses are gone, with one given up; two apron makers and the pistol at a private station; all 57 assembled once; a factory's schematic of the belt and three belts from a factory (by the
database's function, not by a standing factory); one use and no factory's schematic; three givers of Jabba's from the job to the finished thing; looted from a Tusken.
The zone killed (`kill -9`) five times while three players learn and craft as fast as they can: every thing that was gone had taught one, uses and finished things always added up, four times a use was given back.
`mmoserverdb/tests/schematic_test.py`: 16 connections at once, connections killed in between.

Not tested: the original client; a running factory in a house or outdoors; another planet.

### 215. No part of a weapon did anything — parts add what they are, to test in play

New (Dec 2026), `docs/SCHEMATICS.md`, "What a weapon's parts add". A barrel, scope, stock, core, power handler, feed mechanism or vibro unit adds its damage, speed, wounds, range, costs and unit integrity to the weapon, as the client's
schematics and weaponsmiths' lists of 2004 have it. Until now the best barrel made the same weapon as the worst one. Reelo Baruk's five parts have the values of those lists.

**Crafted weapons get stronger by it:** a pistol with an average projectile barrel by about 6 and 11 points of damage and a quarter of a second, with the best advanced one by 20 and 20 and a second. Weapons that are there already don't change.

**33 weapons could hardly be made with the original client** (migration 244): their slots for a power handler, a scope or a pistol barrel named templates of the client that nobody makes, and the client only lets the kind a slot asks for into it.

Tested with scripted players: the same pistol with an ordinary barrel and with Reelo's. Not tested: every weapon; the original client.

### 216. Nobody had the sign over people with a quest — the client shows it, to test in play

New (Dec 2026), `docs/QUESTS.md`, "The sign over people with a quest", migration 245. The client shows a blue sign over an NPC with the bit 0x800 among its options; the server
never set it. The theater managers and seven people in Jabba's palace have it with the attribute `quest_sign`; scripts set it with `HasQuest`. A change goes to all who see him.

Tested with scripted players: at login, set and taken away while they look. Not tested: the original client.

### 217. An NPC that went away in the middle of a talk — fixed

The conversation kept pointing to him, and to a player who had logged out: the next step or answer read freed memory. Until now hardly any NPC that one can speak to went away; those of
scripts do. The talk ends now when one of the two is destroyed.
The same when a script takes the NPC away in its answer: the talk ends there, and nothing of it is used any more.

### 250. Nobody could fly — ships, the space above eight planets, stations and pirates, to test in play

New (Dec 2026), `docs/SPACE.md`, migrations 280 to 283. The client has had all of it since Jump to Lightspeed; the server had a terminal without a use.

**ZoneServer, ConnectionServer, scripts and migrations belong together.** The space above a planet is a zone of its own (`./server.sh start ... space_tatooine`). Without one nothing changes on the ground, and
who wants to launch is told that the space is closed.

- **A first ship** for nothing from the nine first trainers of the three pilot professions, with their first skill.
- **Starship Terminal:** where the ships stand, launching, landing at the station's word, mending for credits.
- **Flying and fighting** as the client does it, checked by the zone: speed, weapon, energy, pause between shots, whether a bolt meets something. Shields, armour, parts and hull by the rules that players wrote down.
- **Pirates, Imperials and Rebels** near the asteroid fields, five strengths, with credits and Starship Combat experience.
- Destroyed, logged out, thrown out by a lost connection or a stopped zone: back at the station, in the ship, or at the starport he came from, and the ship with him.

Tested on a server of its own with scripted players: the first trainer to the landing in another town; too far from the station, nothing to mend, a quarter and all of the damage mended, not enough credits; a jump of
3 km put back; a pirate destroyed, his shots, experience, credits, the wreck gone; destroyed oneself and back at the station; the escape pod; back in the ship at once after a lost connection, at the starport later;
no certificate, wrong starport, no hyperdrive, the zone not running, the zone killed (`kill -9`) while somebody flew; the ship thrown away. In all eight zones: arriving, the
station's answers up to the choice of the starport, and its refusal when the ground zone isn't running. `ship_rules_unittest.cc`, `ship_flight_unittest.cc`, `mmoserverdb/tests/space_test.py`.

Tested with the Publish 14 client, unchanged: the terminal's window and the ship's, launching, flying, targets, firing, being hit, a ship destroyed, being destroyed, hailing the station and landing, and
another player's ship flying by.

Not tested: fights and landings anywhere but above Tatooine, two players fighting side by side, many players in one zone, hours of flying, the Windows start script.

### 251. Open: what ships can't do yet

- No stories of the stations' own, no Deep Space.
- **The numbers are our own:** how strong ships, parts and pirates are, what they pay and what repairs cost. They want playing, and then changing in `ship_kits`, `ship_kit_parts` and the tables of migration 283. What parts are worth is from the shipwrights' schematics (#252).
- **After a crash of a space zone** it takes a minute until the ConnectionServer notices; whoever logs in before that waits for a zone that doesn't answer, as with every other zone.
- **The window for the ship says "Systems 0%"** and the station's shields "N/A" in the original client.

### 252. Parts of ships could not be changed, and the first ships were the wrong ones — fixed, to test in play

New (Dec 2026), `docs/SPACE.md`, "Parts", migrations 286 to 288. **ZoneServer and migrations belong together. Stop the zones before the update:** a space zone that still runs would write its old numbers over the new ones.

- **New pilots get the upgradeable prototypes** that replaced the first "basic" ships on 7 December 2004. Who has a basic one has the prototype after the update, with name, starport and share of damage.
- **Manage at the starship terminal** takes parts out and puts others in, with certificates, mass and energy.
- **All ships in the measure of the shipwrights' schematics:** hull and damage are five to eight times as high as before on both sides; a fight takes about as long.

Tested with scripted players: every refusal but the inventory's; a ship filled from empty, part by part; what it weighs, needs and how it flies; out and in again with its damage; login; launch; the three prototypes; a pirate
destroyed, being destroyed, mended. With the Publish 14 client, unchanged: the window with what one owns, loaded and not certified, unloading, loading, the engine gone from the picture.
`ship_rules_unittest.cc`, `mmoserverdb/tests/space_test.py`.

Not tested: parts in factory crates, launchers (they go in, but don't fire).

### 331. Every group can have a dungeon of its own — new, to test in play

`docs/DUNGEONS.md`. Migration 392, **and a new zone to start, `dungeon1`** (`./server.sh start dungeon1`): the client's world with 48 corvettes. Without it nobody gets there; everything else goes on. **ZoneServer, ConnectionServer and migration belong
together:** the connection server asks a new function of the database where somebody begins who logs in.

- A copy is taken for a time, guests come from any planet and go back to where they were; who dies wakes up in there; who logs out may come back as long as the time isn't over; when the zone is restarted all are at home.
- **New for scripts:** `Dungeon`, `Player.Send`, the events `dungeon_begins`, `dungeon_ends` and `player_stays`.
- A zone without ground has no heightmap now, as the tutorial. Nothing else changes for the other zones.

Tested: unit tests, the database test (`dungeon_test.py`: twenty who ask at once for sixteen copies), scripted players: two groups in neighbouring copies who don't hear of each other, all copies taken, death, logout and return, leaving the
group, the time running out, a restart. Not tested: more than three people at once.

### 332. The Corellian Corvette — new, to test in play

`docs/CORVETTE.md`. Migration 393. Nine jobs, three for each side, with the papers to look for in 27 places of ten planets, the pilots, a ship of 66 rooms with the Empire's, the Rebels' or CorSec's people on it, codes, disks, machines, prisoners, four
cupboards, the escape pods, nine badges, and as the reward the landspeeder AV-21, which an artisan can make now.

Tested: unit tests, the database test, scripted players: all 27 places, a giver's talk from no to the reward, six of the nine jobs from the pilot to the reward, two people in one ship, each door, code and machine, a smuggler at the computer, the
cupboards. With the Publish 14 client, unchanged: the talk with a pilot, the flight, the rooms with their people, keypad, a machine's list, the two droids, the prisoners, a pod, home again. A master artisan has learned the AV-21's schematic, made
one at a weapon station and turned the deed into a speeder. Not tested: a group that fights its way through; the R4 and the module with that client (giving works there, see #318); riding the AV-21.

Open: what the cupboards' "bantha doll" and the Rebel shirt were; how often anything but the power plant was found; who stood where.

### 333. The way to the Village asks for five content badges — new

Migration 394: with the Corvette's nine there is enough for the number of the guides (`docs/VILLAGE.md`). Who had all that was asked for before keeps it: the migration makes the old man come to him, as 379 did (#316). `/checkForceStatus` counts to 16.

### 334. The knights' tenth trial: four officers of a corvette — new, to test in play

Migration 395, `docs/JEDI.md`. It was left out as long as nobody could board one. Who is at the tenth or a later trial keeps that one with what he has done of it; it is the next one now. He hears of it at another shrine than before.

### 335. Newcomers have a helper droid and its profession quests — new, to test in play

`docs/HELPER_DROID.md`, migration 396. A green R2 for every new character and for who learns another starting profession; 34 small tasks in six professions, 100 credits and some experience each, fireworks, a free cloning, a free
ticket and a rented speederbike. Who was there before gets one only with the next starting profession.

Tested: unit tests; the database test with sixteen connections at once; scripted players: all six professions from the first window to the last, with real fights, a harvest, a camp, samples, crafting, music, a diagnosis and a new haircut; a newcomer from the
station; a full inventory, two professions finished with one blow, a surrendered and relearned one, a droid destroyed early and late, cloning, another planet, a cut connection, a task counted but not yet paid. With the Publish 14 client, unchanged: the
greeting, the lists and windows, the droid's menu, its device in the datapad, a task's messages, the voucher's window, the rented bike. Not tested: a real shuttle with the droid out (a zone change and a cloning were), many players at once.

Open: the client's "Starship Pilot Help"; which page of the Holocron its help opens; the last tasks of entertainers and medics ask for 3 listeners and 2 patients instead of the text's 7 and 5 (ours, for small servers: `helper_settings`).

### 336. The release for a cloning and the voucher for a ticket were never asked for — fixed

With one in the inventory the cloning terminal and the ticket terminal ask whether to use it. The order for a ticket also read a fifth word that the client needn't send.

### 337. Scripts hear more of what players do — new

`skill_learned`, `skill_dropped`, `creature_killed` (for everybody who has earned experience), `special_used`, `resource_sampled`, `resource_harvested`, `camp_placed`, `item_practiced`, `player_diagnosed`, `wound_healed`,
`image_designed`; quests can pay into the bank and give resources (`docs/SCRIPTING.md`, `docs/QUESTS.md`).

### 338. The generic crafting tool made no medicine — fixed

Migration 397. A novice medic couldn't make a stimpack with the only tool he has; the swganh wiki's schematic of the small stimpack A names that tool.

### 339. The basic professions' trainers in the open were silent — fixed

Since the disciplines of the Jedi (31 Dec 2026) the trainers of artisan, brawler, entertainer, marksman, medic and scout that stand in the open answered nobody but a Jedi.
`data/script/jedi/masters.cs` is asked first when one of them is spoken to and says no for everybody else; the zone took that answer for "done". Trainers in buildings were never silent.

### 340. The museum of Bestine has its curator, its contests and its schematics — new, to test in play

`docs/BESTINE.md`. Migration 398. The artists stood in their towns without a word; the curator and Klepa Laeel weren't there.

Tested with a scripted player on a server of its own: a whole contest in a minute, a picture that changes while somebody looks on, the schematic bought, learned and used up. Not tested: the original client, a real month.

### 341. Fireworks never went — fixed

- One without a number of uses on it (the helper droid's gift) could be lit for ever; now it is gone after one use. Of crafted ones each use counts, also after the next login, and the icon shows how many are left.
- The one on the ground stayed there for good when whoever had lit it got up within two seconds, and otherwise went without the clients being told. It is gone after 25 seconds.

### 344. Berserk, Aim, Take Cover and three states showed nothing — fixed

The client has an effect for each (`combat_special_attacker_berserk`, `_aim`, `_cover`, `combat_special_defender_stun`, `_dizzy`, `_blind`), and nobody sent them. It has none for Center of Being, and no animation for Berserk.

### 345. 37 caves and bunkers stood empty — changed, to test in play

`docs/SPAWNS.md`, "The caves and bunkers of the planets". Migration 401. **ZoneServer and migration belong together**: without the new server they notice players from 32 m, through the rock.

Tested: a scripted player went to every group's place on all ten planets and found everybody there, at the right height. Not tested: how hard the places are for a group.

### 346. The Nightsisters' rancor cave and Axkva Min — new, to test in play

`docs/NIGHTSISTER_CAVE.md`. Migration 402.

Tested with a scripted player: who is there, the crystals, Axkva Min's call and her sisters, what is found on her. Not tested: whether a group can beat her.

### 347. The twelve quests of the client's own journal — new, to test in play

`docs/JOURNAL_QUESTS.md`. Migration 403. **ZoneServer, scripts and migration belong together.** Eight of their people stood at their places without a word.

Tested with a scripted player, each from beginning to end, for every side; the ambushes, the time that runs out, running away. Not tested: the missions in space with a pilot, how strong a player has to be for the Black Sun.

### 348. Borvo, Huff Darklighter and the Zicx bug bomb — new, to test in play

`docs/LONG_QUESTS.md`. Migration 404. Givers can want to see a thing before they talk about work (`quest_giver_wants`).

Tested with a scripted player, from beginning to end. Not tested: bringing Dagorel and Huff's niece home on foot all the way.

### 349. The six swoop races — new, to test in play

`docs/RACES.md`. Migration 405.

Tested with a scripted player who jumps from checkpoint to checkpoint. Not tested: riding a track; whether each checkpoint of Mos Espa and Agrilat can be reached well.

### 350. Gambling: Lugjack machines and Jubilee Wheels — new, to test in play

`docs/GAMBLING.md`. Migration 406.

Tested with two scripted players: joining, betting by window and command, paying from cash and bank, a full round with a bet on everything, leaving in the middle; `content_test.py` for what is paid. In the original client: the menu, both windows, `/bet`, the reels.

### 351. Businessmen, nobles, criminals and scientists have jobs — new, to test in play

`docs/STREET_JOBS.md`. Migration 407.

Tested with a scripted player in Bestine: all 36 jobs, four of them with somebody brought back on foot over 600 to 800 m. Not tested: every one of the 319 places; a group.

### 352. Orders for crafters — new, to test in play

`docs/CONTRACTS.md`. Migration 408.

Tested with a scripted player in Bestine's guild hall: what he is offered and what not, filling the crate, wrong things, the payment, giving up; `content_test.py` for what the database does. In the original client: the talk, the crate and what it says, a wrong thing refused. What is paid is our own choice.

### 353. The Twi'lek with the disk — new, to test in play

`docs/CHANCE.md`. Migration 409. The client's other chance meetings never ran in the live game and stay out.

Tested with a scripted player, who took the disk and who didn't.

### 354. Zones that saved the uses of weapons at the same time stopped each other — fixed

`sf_WeaponLastingUsed` (#165) locked the names of the weapon's attributes along with its own lines. All weapons share the names, so two zones could wait for each other: the database ended one of them ("Deadlock found", 1213), and the uses were
saved later, or not at all for somebody who was just leaving. Migration 411: only the weapon's own lines are locked. `loot_test.py`, which has many connections do it at once, failed before and is right now.

### 355. Encoded disks, message fragments and treasure maps — new, to test in play

`docs/DISKS.md`. Migration 412.

Tested with a scripted player: twelve disks decoded, a message assembled and sold to a recruiter, two treasures from reading the map to emptying the drum; `content_test.py` for each exchange. Read, stored, pinpointed and the guards met in the original client too. Not tested: a group at a treasure, how hard the guards are, a
map for another planet followed there.

### 356. Recyclers — new, to test in play

`docs/RECYCLERS.md`. Migration 413.

Tested with a scripted player: a schematic learned and the machine made from it, resources recycled and refused; `content_test.py` for thirteen kinds of resources. Set, used and refused in the original client too.

### 357. Life Day — new, to test in play

`docs/LIFE_DAY.md`. Migration 414. From 15 December to 7 January; `life_day_settings` has the days.

Tested with a scripted player: the way from Anchorhead to the camp, the four talks in any order, the gift, "next year", and an account that is too young; `content_test.py` for the gift. The one in Anchorhead also in the original client.

### 358. Containers of carbonate ores had no name — fixed

The inventory showed `kb/kb_resources_n:carbonate`: the client's table spells it "carbinate". Migration 415.

### 342. The troops searched members of their own side — changed

Until now only from the fifth rank on, and never on leave, were they let pass; whoever hadn't noticed the soldier and walked on lost 50 points with his own side. Migration 399. Who belongs to no side is searched as before.

### 343. The governor of Bestine lets people vote — new, to test in play

`docs/BESTINE.md`, "The elections". Migration 400. Sean Trenwell and the two secretaries weren't there; the governor, Visalis and twenty-two others stood in town without a word, two terminals and two desks without a use.

Tested with three scripted players on a server of its own, in elections of a minute: joining, going over to the other one, every piece of evidence, votes for both, both winners and their thanks, no room in the inventory. Not tested: the original client, a real week.

What the winner brings with him: the hunt for the Tuskens' Executioner, the wreck of the Red-Sin Valon with both endings, the merchant for stones, a dozen more troopers. Tested with the same players: the hunt in a group, a head and a
rifle for each, both endings, both stones, the merchant's coming and going, no room for the rewards. The Executioner was made weak for it: whether a group can beat him as he is, play has to show.

Three things of the base data were wrong: the Lithitanium Rifle bore the name of another one, the breastplate one that the client hasn't got, and the gaderiffi and the rifle had no values.

### 330. Vehicles can be painted — new, to test in play

`docs/VEHICLES.md`, "Paint". Migration 390. Before, the vehicle customization kit could be made but did nothing. The droids' kit has the client's colour window now, too, instead of a number to type.

Tested: unit tests (what the client gets of an unpainted vehicle is byte for byte what it was). See T90 for what to look at.

### 318. The Death Watch bunker on Endor — new, to test in play

`docs/DEATH_WATCH.md`. Migration 381. 65 rooms, four doors with alarms and men who have the keys, the foreman's battery and pumps, the air of the mines and what helps against it, a droid that listens, three forges for Mandalorian armor and the
jetpack, two errands, some 140 inhabitants of level 76 to 228; ten bands of Black Sun in the open on Endor, Yavin IV and Dathomir.

- **The jetpack** is a vehicle like the others: the deed of every vehicle whose name is in `vehicle_types` works now, not only three.
- **Things can be dropped on an NPC** of a script's (`OnPut`): the droids of the forges, the one that cleans the battery. The Publish 14 client sends a command of its own for it (`giveItem`), which nobody answered before; it now also gives something
  to a pet or a droid.
- A deed is only gone when its vehicle is there. Before, a vehicle that the database refused took the deed with it and stopped the zone.
- Boba Fett and the general in Bestine, who stood there without a word, have something to say; the general is Commander D'krn.
- `Player.HasBadge`; `Visits` and `Searches` came out of the laboratory's rules, for both.
- Mandalorian armor can only be put on by master bounty hunters, commandos, squad leaders and rangers. Who isn't one any more keeps on what he wears.

Tested: unit tests (valves, orders, the forges' parts), the database test (`caves_test.py`), scripted players through every door, alarm, talk and forge. Not tested: a group fighting its way through; it was made for twenty strong players of 2004, and whether
it can be done here nobody knows.

### 317. The Geonosian laboratory on Yavin IV — new, to test in play

`docs/GEONOSIAN_LAB.md`. Migration 380. 44 rooms, nine doors with keypads, gas, electricity, shelves, some 95 inhabitants, those who tell of it and a miner who buys what comes from there; with it what crafters wanted: power cubes, cores, the
sonic blaster, the DXR-6, the parts of its animals.

- **Each opens the doors for himself**, by code, passkey or slicing: so the original had it ("doesn't work for his groupmates").
- The acklay (#309) has loot now. The Kliknik Fortitude Enhancement and the Kwi Adrenal Boost drop.
- `Player.Wears`, `Npc.Buys` (a script's NPC with the sale of the junk dealers), `Barrier` and `ForATime` for the scripts of other places.

Tested: unit tests (codes, visits, finds), the database test (`caves_test.py`), scripted players through every door, switch, shelf and talk. Not tested: a group fighting its way through without help; whether the loot comes often enough.

### 316. The way to the Village asks for four content badges — new

Migration 379: with Nym's badge and the Warren's two everybody can earn five (`docs/VILLAGE.md`), so `badges_content` is 4 instead of 2, unless somebody has set another number. Who had all that was asked for before keeps it: the
migration makes the old man come to him. `/checkForceStatus` counts to 15 now instead of 13, so its text can be one lower than before for somebody who is on the way.

### 315. The Warren on Dantooine — new, to test in play

`docs/WARREN.md`. Migration 378. 87 rooms, six lifts, terminals, codes, the reactor, some 200 inhabitants who fight each other, two badges.

- **Everybody finds his own** keys, letter, rods and disks: in the original each was there once, and players waited for it.
- Its evidence is in the inventory, not in the datapad.
- **Found on the way:** a script that puts something into a room before the zone has put up the building stopped the zone. It gets nothing now, and a line in the log; `Stands` waits for the building.
- And: the Publish 14 client has an "Open" of its own for everything with the shape of a container, beside the script's, and it did nothing. Now there is one, and it (and a double click) searches the container.
- `Player.Has` also looks into the bags.

Tested: unit tests (codes, how long something is open), the database test (`caves_test.py`), scripted players through every door, lift, terminal and talk. Not tested: a group fighting its way through without help, whether Teraud is as hard as
he should be.

### 314. Nym's theme park on Lok — new, to test in play

`docs/NYM.md`. Migration 377. Jinkins, Kole and Nym have work; the pirates' cave, the mine and the research facility have their inhabitants.

- In the original one could give Nym his two things without having spoken to anybody else; here Jinkins and Kole come first, as they say.
- The names of the waypoints, and where the informant is, aren't known from the client.

Tested: unit test (the cards), the database test, scripted players from the first word to the carbine, through the cave's door with right and wrong answers, all containers. Not tested: the fights in play.

### 313. The councils of the Jedi and their ranks — new, to test in play

`docs/JEDI.md`, "The ranks". Migration 376: `council_*`, 23 settings. All that has a term is done by the zone of Yavin IV; **without that zone nothing goes on**, but nothing is lost either.

- **Eleven ranks** with the client's places, costs, robes and titles; petitions, votes, demoting; no confidence in the light council, the arena in the dark one; a daily duty.
- **Rank experience** for kills of the other council and of hunters, once in three days for the same one.
- **The ranks' modifiers** count: power, healing, what it costs.

Tested: unit tests, the database test (`council_test.py`), scripted players for each of the above; the voting terminal and `/showCouncilRank` in the original client. Not tested: the ranks above the third, more than three at once.

### 312. The enclaves on Yavin IV — new, to test in play

`docs/JEDI.md`, "The enclaves". The houses were there already. Doors and rooms by council and tier, terminals, trainers, sentinels.

- **Found on the way:** the Publish 14 client never asked for the menu of what a script puts up (terminals of missions, boxes, shrines), unless it was of the client's own world: such things have the options of a terminal now.
- A robe's "Required Skill" is shown and asked for; before, whoever had the attribute from the base data could wear a padawan's robe without the skill.

### 311. The trials of a knight — new, to test in play

`docs/JEDI.md`, "The trials of a knight". Migration 375: four wild creatures, an acklay, Kiin'Dray, a Nightsister elder and officers of both sides, with the wiki's figures; the table `knight_foes`.

- **At the end** a knight belongs to his council's side of the civil war for good: he can't be covert or resign until he gives up his rank.

Tested: scripted players for the shrines, the choice and the end, each kind of foe at its place; not all thirteen in a row.

### 310. Nobody could hunt Jedi — new, to test in play

`docs/JEDI.md`, "Seen as a Jedi" and "Hunted"; `docs/BOUNTY_HUNTER.md`, "Players as marks". Migration 374: `jedi_visibility`, `character_bounties.taken_at`.

- **Visible** by equipping a lightsaber, beginning a fight with it and using powers before others; it fades within three weeks.
- **At the terminals** for hunters with Investigation III; the fight is between the two alone, and nobody can heal them meanwhile.

Tested: unit tests, scripted players: two hunters, both ways to die, droids, logging off, a duel. Not tested: such a mission in the original client.

### 309. What dying costs a Jedi, and his other character — new, to test in play

`docs/JEDI.md`, "The disciplines" and "The other character". Migration 372; **LoginServer and ConnectionServer have to be replaced too.**

- **A cloned Jedi loses experience** by how far he has come, 4,500 to 200,000, down to 10,000,000 under zero; not when somebody revives him.
- **One more character** for the account of a padawan. **Changed for everybody:** the server now holds everyone to `account_characters_allowed`, which only the client did before (0 = as many as he likes).

Tested: the database test (two requests at once, a deleted Jedi, no limit), scripted players. Not tested: the client's list with a padawan's account.

### 308. Lightsabers couldn't be used — new, to test in play

`docs/JEDI.md`, "Lightsabers". Migration 371: room for crystals in 12 kinds of sabers and the training ones, 26 crystals and who has them, 38 moves.

- **Crafting** at a Jedi's own toolkit; the Village's prize is a real one now.
- **Crystals:** tuning, colour, seven qualities, krayt dragon pearls; the saber's own inventory.
- **`saber_block`** holds off shots; the moves only with their kind of saber.

Tested: unit tests, scripted players (craft, tune, put in, wear, fight, dismantle), the original client (menu, inventory, blue blade, a move). Not tested: a fourth-generation saber made in play, slicing.

### 307. The Force and the disciplines — new, to test in play

`docs/JEDI.md`, "The disciplines" and "The Force". Migration 370, table `force_powers`; 373 gives what the Force lends for a while the names of the
client's modifiers (`datatables/modifiers/modifiers.iff`): without it the modifier window shows empty squares.

- **The pool** and what fills it, 76 powers, trainers of one's own (`/findMyTrainer`), experience from kills with a lightsaber, what can't be surrendered.
- **Found on the way:** the client knows none of the Jedi's commands until its own player says that he is one (`jedistate`); it was never sent. Two commands with the same script started it twice.

Tested: unit tests, scripted players (all kinds of powers, a duel, the trainer), Force Lightning in the original client. Not tested: every power's picture in the original client, balance between players.

### 306. The trials of a padawan — new, to test in play

`docs/JEDI.md`, "The trials of a padawan". Migration 369; `Force.MayBeginTrials` leads there. Zones, scripts and migrations belong together.

- **Sixteen trials** at 48 shrines, in an order of one's own; three failures end them.
- **At the end** the same character is a padawan.

Tested: all of them by scripted players, the windows in the original client. Not tested: choosing Meditate with the mouse at a shrine in the original client.

### 305. Open: what the Village doesn't have yet

`docs/VILLAGE.md`, "Not here", has the list: gates, walls and turrets that fight, the Village's own fighters, powerups,
repairing items, what factions' people do for whoever has persuasion. The padawan trials and what follows them: #306 to #309.

### 304. A script's creature that was sent into a fight at once was never in the world — fixed

It fought, and was hurt, but nobody saw it: it enters the world on its first turn, and a fight before that skipped it. Now it is there as soon as the script has it. Found on the way:

- A conversation's pages were counted, not looked up by their number: one with a gap ended at once. No conversation before the Village's had any.
- The drafts of the array's components, the healing pack and the parts of the Village's projects had slots in the base data that want nothing of no resource; with them nobody could fill one. Migration 368 takes them out.
- `res_*` attributes of looted ores counted for nothing in what was crafted of them.

### 303. There was no way to the Force — the Village of Aurilia, to test in play

`docs/VILLAGE.md` has the rules, where the numbers are from and which are ours. Migrations 367 and 368: new tables `jedi_settings`, `village_phase`, `character_force_path`, `character_force_professions`, `force_experience`, `village_contributions`,
`village_prizes`, `quest_journal_rows`; the command `/checkForceStatus`. **Zones, scripts and migrations belong together;** ConnectionServer, ChatServer and LoginServer are the old ones. Without the migrations the zones run as before, without a Village.

- **Two ways to be asked,** by a setting: badges, as from Publish 10 on, or the hologrind with a secret list of professions and holocrons that name all but the last.
- **The old man, the crystal, the Shadows, the way to Dathomir;** the mist around the Village for everybody else.
- **Four phases of three weeks** with their people and quests for all 16 branches, one quest a phase; the clock goes on without a zone.
- **Experience of professions turned into that of the Force;** the four professions, and all of their 26 modifiers do something.
- **The end:** six complete branches, the old man again, Mellichae's camp.
- **Holocrons** and the looted ores of the Shadows; the satellite tracking device's kit.
- **Scripts** can show any window of the client's, give things menus with several entries and quests a row of the journal for each step (`docs/SCRIPTING.md`).

Tested with scripted players, with short waits and the phases changed by hand: both ways to be asked, holocrons, a refusal, being killed by the Shadows, a hospital, logging out; the whole way to the Village; the mist; Paemos (also the same answer twice, and more than
there is); Noldan; a whole patrol of eight points and the tenth of ten; a prisoner brought home over 900 m, one lost by logging out, the end of a phase in the middle of it; a patient cured and the ends of all three rounds; the array with all four games solved; four of eight camps with the sensor; surveying for the first
and the last resource; ten parts given and the prizes of the phase; the raids, alone and with a healer; the whole core with its kit, ticket droid, satellite and wires, and losing the device or the core; Mellichae, lost and won; every modifier with its value, a trainer who takes 80 credits instead of 100.
Five crates from Endor's wrecks (the first and the last), a base's commander brought 3 km through Dathomir by the leader's partner. Healing packs, refined ores and a turret were crafted out of what quests and corpses bring. With the Publish 14 client, unchanged: the Village and its people, the journal, the crystal's menu, Paemos' window, all four games of the calibrator.
`village_unittest.cc`, `mmoserverdb/tests/village_test.py`; the migrations as an update, twice, and in a fresh database on MariaDB 10.11 and 11.8.

Not tested: three real weeks; the new zones without the migrations; more than two players, and raids with many; all patrols, camps, resources and rescues one after another (the first ones and the ends were); the plant over days, the banner and the bacta tank; the scouts' modifiers for
somebody without a scout's skills; what the vehicle's modifiers do in the original client; what luck and the smuggler's scan make of them; crystals and holocrons as loot of the creatures that have them.

### 302. Merchants had terminals and droids only, and no experience — people, advertising, offers, access fees and the rest, to test in play

`docs/MERCHANT.md` has the rules, where the numbers are from and which are ours. Migration 366: new tables `vendor_barks`, `vendor_map_categories`, `merchant_visits`, `structure_fees`, `structure_access`, `structure_signs`, `structure_rebates`; 31
designs of people. **ZoneServer, ChatServer and migration belong together:** the old servers run with it, the new ones can't without it (it needs 365 as well).

- **People as vendors,** with looks by chance, clothes by gift and what they call out.
- **The planetary map and the galaxy-wide search** of 24 March 2005; what is found there can be bought there.
- **Offers to a vendor's owner.**
- **Experience:** nobody ever got any as a merchant, so nobody could become one without staff.
- **Access fees, shop signs, public tents, 20 % less upkeep** with Efficiency IV.
- **Efficiency III** did nothing: who has it has Efficiency I, too, and only that was looked at. Listing costs 12 now, 60 as a premium sale.

Tested with scripted players: hiring as a novice and with every box; put down, seen by others and by who comes later; barking by phrase and own words, only for who comes near; on and off the map, once a day, a new name; clothes that fit and that don't; hours and visitors
as experience; offers bought, rejected and taken back; found and bought at a terminal; an access fee from setting it to being put out; signs; the lower upkeep. `vendor_rules_unittest.cc`, `mmoserverdb/tests/merchant_test.py`; `vendor_test.py` and `trade_test.py` once more; the
migration as an update, twice, and in a fresh database on MariaDB 10.11 and 11.8. With the Publish 14 client, unchanged: a hired Rodian in his clothes, "Use Vendor" by a double click, his list, offering something to him.

Not tested: what barking looks like in the original client, clothes dragged onto a vendor there, its lists of offers for the owner; a merchant tent placed in play; vendors of the ten peoples that aren't players'.

### 301. There were no player cities, and politicians had nothing to do — both, to test in play

`docs/CITIES.md` has the rules, where the numbers are from and which are ours. Migration 365: new tables `city_*`, `player_cities`, `character_residences`, `character_experience_due`, `map_manned`; changed functions for buying, the upkeep of
harvesters and houses, new houses and the planetary map. **ConnectionServer, ChatServer and ZoneServers belong together.** Without the migration the new servers say so in their logs and nobody can place what needs a city.

- **Founding, citizens, ranks, upkeep, decay and the end**, with the client's mails.
- **The mayor's terminal:** name, map, zoning, militia, taxes, withdrawal, specializations and what they do; deposits by everybody.
- **Elections**, experience for votes and terms.
- **Civic structures:** banks, garages (they repair vehicles, those of the towns, too), cloning facilities, shuttleports with their own shuttle, gardens; mission terminals, trainers, streetlamps, statues, fountains. Hospitals, cantinas and theaters.
- **`/find`, `/registerWithLocation`, `/declareresidence`, `/cityban`, `/citypardon`, `/grantZoningRights`.** The character sheet shows the residence.
- The names of two theaters' deeds were each other's.

Found on the way: whoever took a shuttle on the same planet while his pools were still regenerating brought the zone down half a minute after he had left the game: his regeneration went on after he was gone. A damaged vehicle's whole condition was read wrong (150 of 1500).
Nothing damages vehicles yet, so the garages have little to do.

Tested with scripted players, the city update and elections called by staff instead of waiting for weeks: every refusal when founding; ten citizens and ranks up to 5; each window of the terminal; each tax; withdrawing within the limits; every kind of civic structure,
terminals, a trainer and a lamp, also after a restart; a journey from the city with its fee; `/find`, `/registerWithLocation`, a ban by the militia, a repair in the garage; an election that the mayor loses; the way down to the end without
credits; a city that nobody comes to; one its mayor destroys with two players inside. `city_rules_unittest.cc`, `mmoserverdb/tests/city_test.py` (with four who pay in while the city spends); the migration as an update, twice, and in a fresh database on
MariaDB 10.11 and 11.8. With the Publish 14 client, unchanged: founding with the name's window, a name on the planet's travel map, the management terminal (taxes, deposit), the voting terminal (running, voting), a shuttleport placed from its deed with ticket and collector,
bank, garage and garden from outside, the mails.

Not tested: real weeks and elections; more than four players in a city; sampling, crafting, healing, entertaining and cloning with a specialization (missions were); the militia's defense in a Stronghold; gardens other than the small and medium one; cities of Naboo and
Corellia in the original client.

### 300. Wild creatures above level 11 were those of the launch — the strength of December 2003, to test in play

`docs/SPAWNS.md`, "How strong they are". Migrations 360 to 362 together with the new ZoneServer.

- **Health, action, mind and damage** of 373 kinds are those that players wrote down in 2004: from level 16 to 30 about three times the health and twice the damage of before, a rancor 10,000 to 12,000 in each pool, a canyon krayt
  dragon 321,000 to 392,000. Up to level 11 nothing changes, nor for the creatures of quests and theme parks.
- **Levels:** most stay or go up by a few; leaders go up a lot (a kliknik warrior from 12 to 24), about thirty go down (a quenker from 40 to 23). Experience, and the lairs' distance from towns, number and hit points go with them.
- **Medium and Strong Disease:** 19 kinds have one of them, none had before.
- **Clones and DNA** follow: a clone is still as strong as a creature of its level here. A clone that somebody has already keeps its figures; a tamed pet gets the new ones.
- **Armour, resistances and what they are vulnerable to** (migration 361): 553 kinds, small ones too; nearly none had any. No armour up to level 45, light from 46, medium from 94, heavy for the largest krayt dragons and the gorax,
  so a weapon without a rating does half or less to them. The examine window shows vulnerabilities as well now.
- **Poisons** (the same): 35 more or stronger poisons and mild diseases where the wiki has them.
- **DNA** has the resistances and attacks of the creature itself; before, they were made up from averages.
- **Marks of bounty hunters** (migration 362): the number on the mission isn't the mark's level. Two that hunters measured were like others of 12 levels more, so medium and hard marks are now (`bounty_settings.mark_harder`):
  "difficulty 17" is level 29 or so with about 9,000 in each pool and hits of 280. Easy ones, which nobody measured, stay.

Not changed: how fast creatures recover (nobody knows it), and lightsaber as a kind of damage of its own (docs/COMBAT.md). Seventeen kinds that the wiki doesn't have are without resistances.

**The band in Mos Eisley's cantina** was missing (docs/PROFESSIONS.md, "Bands that are always there"; migration 363 with the new ZoneServer, an older one shows them without instruments).
Max Rebo's in Jabba's palace stood there without playing (migration 364, a script).

**About the towns** there was hardly an animal: the lairs keep out of the towns' circles, which are far larger than the towns. Now packs of two to four weak ones
roam near the last houses (docs/SPAWNS.md, "About the towns"; `366_town_packs.sql` together with the new ZoneServer: an older one takes them for camps). Seen in Mos Eisley
with our client; the other planets have their kinds, not looked at in play. How many feel right is to be tried: `Packs_Near_Towns`.

**Standing with everybody but the Empire and the Rebellion** meant nothing: kills didn't change it, and nobody looked at it. Now both, for 56 factions
(docs/FACTIONS.md, "Everybody else"; `366_wild_standing.sql` with the new ZoneServer), and Jabba's thugs west of Mos Eisley can be fought. Tried in Mos Eisley: left alone
with no standing; a kill's four changes; attacked on sight at -3,100. Not tried in play: being spared at 3,000.

### 299. Open: what bounty hunters don't have yet

- **Players as marks:** wait for the Jedi. Where they fit in: `docs/BOUNTY_HUNTER.md`, "Players as marks".
- **Uplink terminals** of faction bases (1,000 experience), standing for some kills, the droid vendor's terminal: `docs/BOUNTY_HUNTER.md`, "Not there".

### 298. The light lightning cannon's moves never worked — fixed, to test in play

`docs/COMBAT.md`, "The bounty hunter's moves". Migration 359, data only.

- **The cannon** was in the rifles' weapon group, so its four moves refused it (seen in #84), while the rifle's took it. It is a heavy weapon now, also those that somebody has already.
- **Its moves reach 16 m**, as players measured; they reached 64.
- **Fast Blast and Lightning Cone 2** take 2.5 times the weapon's time (3 before); the twelve moves cost what the wiki has for them, with the halves and quarters that the base data had rounded.

Tested with a scripted master on a creature of level 28: all twelve moves with the light lightning cannon, the scatter pistol and a carbine, both cones on two targets, not at 30 m; blinded by Eye Shot, burning by Torso Shot, dizzy
by Fire Knockdown, dizzy and stunned by Confusion Shot.

### 297. The bounty hunters' terminals were empty, there were no informants, and nothing used their droids — bounties on NPCs, to test in play

`docs/BOUNTY_HUNTER.md` has the rules, where the numbers are from and which are ours. Migration 358: new tables `bounty_settings`, `bounty_levels`, `bounty_places`, `bounty_bodies`, `bounty_marks`, `character_bounties`, 168 informants
and 72 templates.

- **Terminals** offer bounties by the boxes of Investigation and the weapon in the hand. One at a time.
- **Informants** speak to those with a mission of their tier.
- **Probe droids and seekers**, which droid engineers could make but nobody use.
- **Marks** flee, hide, and are only the hunter's (and his group's, once they fight).
- **Every mod of the four boxes** does something now: `bounty_mission_level` had no use at all.

A new ZoneServer without the migration says so in its log and has no bounties. An older one with it: the informants chat like other townspeople.

Tested with scripted players: a novice's bounty from the terminal to the pay (3,407 credits, 68 experience), every refusal; a probe droid with countdown, landing, signature and report; a seeker with 13 reports of a mark that stays, jumps and walks;
hiding within 150 m, a group of two and a stranger, leaving the zone in the middle of the fight, the pay shared, giving up; a report that comes on another planet, a mark that flees from it, most of it with quicker times than usual; a master's
seeker with the usual ones (91 s, then 23); a hunter whom the mark kills; both droids made by a droid engineer. `bounty_rules_unittest.cc`,
`mmoserverdb/tests/bounty_test.py`; both migrations as an update, twice, and in a fresh database on MariaDB 10.11 and 11.8.
With the Publish 14 client, unchanged: a novice's bounty from the terminal (list, details with the mark's picture, "Unknown Planet") over the informant, the waypoint and what the mark says to pay and experience; as a master the probe
droid from the menu over countdown, landing, "Transmit Biological Signature" and take off to the report, a seeker, the twelve moves, the pay.

Not tested: a whole hunt over planets with the usual times, slicing these terminals, a pet or droid as the one who kills the mark, towns other than Mos Eisley with their informants (they were placed by calculation).

### 296. Smugglers could only slice and make spice — feigning death, dealing with recruiters, searches, to test in play

`docs/SMUGGLER.md` has the rules, where the numbers are from and which are ours. Migration 357, new table `smuggler_settings`.

- **`/feignDeath`** (#129): the next hit brings him down, enemies turn away, `/stand` after 5 s.
- **Underworld:** 10% off at the recruiters (25% for a master), selling secrets, buying standing. Fast Talker still does nothing: nobody gets or loses standing by a death among players here.
- **The troops in the towns** stop people and search them for spice, sliced goods and the other side's equipment, with fines, and find out who is on leave from the other side. Smugglers and who is grouped with them get through.

An older ZoneServer runs with the migration, but its recruiters offer smugglers two things that lead nowhere.

Tested with scripted players: feigning in a fight with creatures, getting up too early and in time; selling, buying 200 and 1000 points, every refusal; a search with spice (750 credits), with a sliced weapon and the other
side's armor (1000, asked and refused), running away, a master in the group, a Rebel on leave found out. With the Publish 14 client, unchanged: feigning, falling and getting up, the recruiter's two offers, a secret sold.
`smuggler_rules_unittest.cc`, `mmoserverdb/tests/professions_test.py`.

Not tested: the troops of the Rebels, several searches at once.

### 295. Commandos couldn't throw grenades, nor fire heavy weapons — both, to test in play

`docs/COMBAT.md`, "Grenades and heavy weapons". Migration 356, new tables `thrown_weapons`, `thrown_settings`.

- **`/throwGrenade`** did nothing. **`/fireHeavyWeapon`** attacked with whatever was in the hand. Both use up what lies in the inventory now, and hit everybody around the target.
- **Grenades and disposable heavy weapons in the hand** shot for ever, without a use; they can't be held any more.
- **The acid rifle's specials** worked with any weapon; those of the flamethrower and the acid rifle reached 64 m, now 16.
- **Crafted heavy weapons** have the uses that the craftsman gave them; those that are given 30, grenades 5.
- The launcher pistol brings heavy weapon experience.

An older ZoneServer with this migration doesn't fire heavy weapons at all.

Tested with scripted players: each kind of refusal, the blast around the target and on the thrower, bystanders, the last use, the eight specials of the flamethrower and the acid rifle one by one. With the Publish 14 client,
unchanged: a thermal detonator and the rocket launcher, by command and from the inventory's menu.

Not tested: every kind of grenade for itself.

### 294. The squad leader's orders did nothing — new, to test in play

`docs/SQUAD_LEADER.md`. Migration 355, new tables `squad_settings`, `character_calls`. The seven commands and the four that set what he calls out, `group_melee_defense` and `group_ranged_defense` for the
members, and squad leading experience, which nobody could earn. What his mods do for slopes and Burst Run was there (docs/COMBAT.md).

An older ZoneServer with this migration is as before, but that the empty commands cost nothing.

Tested with three scripted players: all orders, their end and their refusals, the volley, experience near, far and alone. With the Publish 14 client, unchanged: steady aim, form up with words of one's own, rally, boost morale,
retreat, the message to the group. `squad_rules_unittest.cc`.

Not tested: groups of more than three.

### 293. Combat medics couldn't throw poison and disease — new, to test in play

`docs/MEDICINE.md`, "What combat medics throw". `/applyPoison`, `/applyDisease`, "Use" on their packs and an entry in the menu of enemies. No migration is needed: the packs had their values since #110.

Tested with scripted players: creatures, a duel, a bystander in the area, resisting, resistance packs. With the Publish 14 client, unchanged: the command and the menu's entries.

### 292. Doctors couldn't enhance, take states away or revive — all that, with dragging and consent, to test in play

`docs/MEDICINE.md`, "Enhancements" and "Reviving and dragging". Migration 354 (`character_consent`); without it consent lasts until one leaves the zone.

- **Enhancements** of the six stats with the packs that could be made already; what is stronger replaces what is there.
- **`/healState`**, **`/revivePlayer`**, **`/dragIncapacitatedPlayer`**, **`/consent`**, **`/unconsent`**, **`/haveconsent`**.
- **Menus:** Heal Damage, Heal Wound, Heal State, Enhance Attribute and Resuscitate join First Aid and the cures.

Open: a city's bonus of a tenth and `/registerWithLocation` (player cities), droid and vehicle packs aside.

The entries 87 to 111 of the menus had no names in the Publish 14 client ("UNNAMED"), First Aid and the cures of before neither: the server sends them now.

Tested with scripted players: the packs, what replaces what, the end after a logout, states, consent, dragging, reviving, grogginess. With the Publish 14 client, unchanged: enhancing oneself and another by command and menu, the icon
that is still there after a relog, refusing and accepting a revival.

Not tested: a journey to another planet with enhancements.

### 291. Beside a crafting station a thing without experimentation couldn't be finished — fixed

Found with the unmodified client: where a schematic has nothing to experiment on (creatures' deeds are such), the client goes from the assembly to the name and the colours by itself. The server had gone to the experimentation stage because of the station,
and there "Create Object" did nothing ("Can't finish from here" in the client's own log). The server goes on as well now. Without a station it always worked. Also: the first request for a lair's menu got an empty answer.

### 290. Nobody could get milk or eggs — fixed, to test in play

`docs/BIO_ENGINEER.md`, "Milk and eggs". Migrations 352 and 353. Resources of both kinds were there from the start, but nothing gave any; fifteen schematics ask for them.

- **"Collect Milk"** in the menu of creatures that have some, for everybody they don't notice; four messages, 7 seconds apart; once from each.
- **"Search Lair"** on three of four animals' lairs: eggs, once from each. No animal samples yet.

### 289. There were no bio-engineers — samples, templates, clones, tissues, to test in play

`docs/BIO_ENGINEER.md` has the rules, where the numbers are from and which are ours. Migrations 352 and 353, new tables `dna_settings`, `dna_levels`, `dna_experience`, `dna_creatures`, `dna_skins`, `schematic_experiment_mods`.

- **Samples** of 628 kinds of animals, by command or menu, and of clones' deeds.
- **Templates** of five samples, with the experimentation of the time, resistances and up to two special attacks, chosen by which sample goes where.
- **69 clones** with colours; "Tame" in the deed's menu for whoever may have such a pet. As strong as the creatures here of their level.
- **Tissues** give clothing its skill mods, which were lost before; slots take only what belongs in them.
- **Schematics:** 36 deeds asked for a sample or a template that doesn't exist instead of a generic one; synthetic cloth took no casual tissue; vitapacks A and C, stimpack C, the visual camouflage tissue and others had wrong parts
  or figures; templates pay DNA sampling experience.

### 288. After the next update no guild was on the lists of houses — fixed

`setup.sh update` loads the functions of `mmoserverdb/swganh/functions` again. Migration 349 (#282) had new ones for the entry and ban lists, but the folder kept the old ones: the first update after that migration took `guild:ABC` away again.
The folder has the new ones now; `setup.sh update` repairs a database where it happened. A migration that changes a function has to change its file, too.

### 287. A vehicle's menu could stop the zone — fixed

A client that sent any other entry of the menu than "Call" or "Store" for a vehicle's control device ran into an `assert` in `VehicleController`: a debug build of the zone ended. Anything else is ignored now.

### 286. Vehicles were there at once, also in a fight, and stayed behind — fixed

A vehicle came without any wait, could be stored in a fight, couldn't be stored by somebody who was dead, and stood where it was after a shuttle on the same planet. Vehicles, droids and pets are called the same way now (`docs/PETS.md`, "Who can have what"): 15 seconds, none in towns, one
call at a time, not in a fight nor for 30 seconds after one. The control device says whether its vehicle is out (ITNO 3, field 4), and the menu offers "Store" then. Who comes near somebody who rides sees them on the vehicle: the containment had no slot. Droids come at once in towns and camps, too.

### 285. Nobody could ride an animal — creature mounts, to test in play

`docs/PETS.md`, "Mounts": bantha, bol, brackaset, carrion spat, cu pa, dewback, falumpaset and kaadu; training them, riding, `/gallop`, `/gallopStop`, plain attacks from the saddle, those that grow too large.

### 284. There were no creature handlers — babies, taming, training, pets that fight, to test in play

New (Dec 2026), `docs/PETS.md`, migration 351. **The ZoneServers of all planets, the scripts and the migration belong together**: which zone somebody is in doesn't matter for growing, so an old one would let the pets of those who are there stay small.

Tested with scripted players on a server of its own:

- Taming: three lines, too far, somebody else at it, no room, too high, a failure after which it attacks; the pet, its device, the experience. Every word, a word twice, names, `/tellpet` with a name, a friend's words.
- Limits: how many and which levels are out, others than creature handlers, a kind that the server doesn't know any more, releasing one.
- Growing with short cycles: online, away, only for a moment, on another planet than where it was tamed.
- Fights: attack, guard, special attacks, down, two minutes, back up, the master is next; who may loot; experience; a lair.
- Care: food, food that is used once an hour, tricks, stimpacks, vitality packs, `/emboldenpets`, `/enragepets`, gestures.
- Riding: getting on and off, gallop, winded, the fight from the saddle, a mount that grows too large, a killed zone while somebody rides.
- Giving one away by its word and in the trade window: without the word, too high, no room.
- Vehicles and droids as before (#286).
- `pet_rules_unittest.cc`, `mmoserverdb/tests/pet_test.py`; the migration on MariaDB 10.11 and 11.8, as an update, twice, and as a new installation.

With the Publish 14 client, unchanged: taming with its speech bubbles, the device with picture, name and lines, all menus, the 15 seconds, "?" and "!", training, the saddle, double click, riding, gallop, winded, coming back with a pet out, `/attack` from the saddle (too far away).

Not tested: a real twelve hours; the trade window, tricks, gestures and the question about its size with that client; most of the 423 kinds; many pets in fights at once.

### 283. The original client doesn't take the group's chat room for the group's — open, to test

Seen while the guild's room was made (#282): the Publish 14 client knows such a room only if it gets it in a `ChatRoomList` of its own before it enters, not by the `ChatOnCreateRoom` that `GroupObject` sends. The group's room is announced
the old way, so its chat probably isn't shown there. Not tried.

### 282. Guild halls had no guilds — player associations, to test in play

New (Dec 2026), `docs/GUILDS.md`, migrations 348 to 350. **ConnectionServer, ChatServer, ZoneServers and migrations belong together.** Everything the terminal has words for: founding, sponsoring, members, titles, permissions, enemies, other names, leaders and their elections, disbanding; the room, the mails, the
abbreviation over the head, `guild:ABC` on the lists of houses. **On a server with few players set `Guild_Min_Members` to 1**, or guilds with fewer than five members are disbanded after a week. The Tatooine hall had its
terminal outside of its rooms (#43): it stands in the lobby now.

Tested with scripted players on a server of its own:

- Founding with wrong, taken and refused names; by somebody else than the owner. Sponsoring: nobody there, no, yes, two guilds. Every option with and without the permission; two who remove or accept the same one at the same moment.
- One declaration, both, taken back: who can hit whom, on two sides of a fight, also after somebody leaves in the middle of it.
- Another leader: not near, no, no lots, yes; the leader leaves; elections with votes, abstaining, closing, beginning anew, the same leader again, a new one who takes the hall; the hall of an owner away for 29 days; another name.
- The weekly check with too few members and with a leader who is away; a deleted character; a hall that is gone. The two weeks and seven days were brought forward in the database.
- The room: nobody else gets in or puts a member out; leaving it and coming back.
- Two planets: names, chat, removing and leaving, a guild founded on the other one, a guild changed by hand.
- Answers to windows of others, from outside, menus from outside, messages between servers sent by a client.
- In space: the ship's guild, and leaving it there.
- The migrations on MariaDB 10.11 and 11.8, as an update, twice, and as a new installation.

With the Publish 14 client, unchanged: the menus, founding, sponsoring, accepting, permissions, information, enemies, the abbreviation over the head, the sheet, `/who`, `/guildstatus`, `/guild`, its GuildChat tab, the mails with their names, a mail to `guild`, `/guildremove`.

Not tested: enemies in a fight, elections and the change of leaders with that client; `/transferStructure` of a hall to somebody outside of the guild; droids in a guild war; a real week; hundreds of members; the terminal's new place on foot.

### 281. The yacht's booster never went out — fixed

It used no energy. It takes 12 a second now, as the basic ones do, also in the yachts there are: migration 347. Tested in the database, not in flight.

### 280. Nobody could be invited into a group in space — fixed

`/invite` needs a player as its target, and one sees only ships there; the distance was looked at as on the ground, too. The ship one aims at stands for its owner now, and who can be seen can be invited. `error_invite_range` was sent with a letter missing, everywhere.

Tested with scripted players 200 m apart.

### 279. Players couldn't fight each other in space — declared pilots and duels, to test in play

New (Dec 2026), `docs/SPACE.md`, "Players against players", migration 346. **ZoneServer, scripts and migration belong together.** Only who has agreed to it can be attacked: by declaring at one of 16 stations, or by a duel; the owner of a ship decides for it.
The three stations that lead to the Kessel system stand where the client's map has them now; they had been guessed.

Tested with scripted players: no hits between a declared and an undeclared one, two of a side, a freelance pilot, a civilian, two of one group; hits between declared ones and in a duel; every answer to a challenge; guns, a turret, missiles (refused, hit, lost with the duel's end), the energy pulse, the nebula blast,
ramming; a conduit that bursts; a guest who can neither duel nor bring the ship into one; the destroyed one at the station; the ten seconds; the logout that is called off; a login, a lost connection, a jump from Yavin to Tatooine; a landing and the next launch. The talks at both stations of Lok, with pilots of all sides. `space_war_unittest.cc`,
`mmoserverdb/tests/space_test.py`. With the Publish 14 client, unchanged: the enemy's red name with the emblem of his side, the hits, `/duel` and `/endduel` with the names.

Not tested: the other 14 stations, more than two ships, declaring with the original client.

### 278. Stations had no work for pilots — their 23 duties, to test in play

New (Dec 2026), `docs/SPACE.md`, "Duties", migration 345. **Scripts and migration belong together.** Nine of the ten stations offer pilots of the right side and rank what the client has for them; the pay, how far one has to be and who comes are our own choice.

Tested with scripted players: every station with pilots of all sides and squadrons, far enough and not: who is asked, who isn't, each duty taken, busy pilots. Flown for some minutes each: to destroy above Lok and Yavin, an escort above Yavin, a capture above Tatooine, each paid; it ends
with the escape pod. With the Publish 14 client, unchanged: the talk at Tatooine and a duty taken.

Not tested: the other 19 in flight (they are of the same three kinds), one that is flown in another system after a jump, a whole destroy duty to its end.

### 277. Nobody said a word in space — taunts, to test in play

New (Dec 2026), `docs/SPACE.md`, "Taunts", migration 344. **ZoneServer, scripts and migration belong together.** NPCs call out when they attack, hit, are hit and are destroyed; `/taunt` does it for players, `/toggleCombatTaunts` switches it all off. In space `/taunt` is no longer the
brawlers' command. `/follow` was open, too: it works, the client does it alone.

Tested with scripted players: every occasion, names, the pause, empty and too long words, nobody aimed at, a station, too soon; switched off, still so after a login, on again; from player to player. With the Publish 14 client, unchanged: the window with face and words, the chat, both commands,
`/follow` behind a pirate.

The ships of missions and duties speak, too (a script had to wait until they are there).

Not tested: the gunners' and passengers' view.

### 276. Chests that stood in a room had no "Open" — fixed

The server's own menu for furniture had only "Examine", and took the client's "Open" away: the ships' loot box and chests in other people's houses could only be opened with a double click. In one's own house an empty chest had none, either.
Who may open it is still asked when he does.

### 275. The terminal's "Repair" did nothing, and repair kits had no use of their own — they do, to test in play

"Repair" and "Repair Chassis" in the terminal's window for the parts mend with a kit from the inventory. "Use" on a kit mends what one looks at aboard a ship with rooms: a panel or a conduit.

Tested with scripted players: part, hull, no kit, nothing broken, no terminal near, kept in the database; a kit used on the ground, on nothing, on a hatch, too far away, of the wrong kind, on its panel, on a whole conduit. The original client's buttons were not tried.

### 274. A fight changed nothing inside a ship with rooms — conduits burst, hulls are breached, to test in play

New (Dec 2026), `docs/SPACE.md`, "Damage inside a ship", migration 343. **ZoneServer and migration belong together.** Conduits burst when a part is hit, scorch who stands beside them and wear their part down; a breached hull has no air. A plasma conduit repair kit
mends the one, a kit for the hull at its panel the other; a station's repair and a rescue mend both. How often and how much is our own choice, as is where the conduits of the YKL-37R and the VT-49 are.

Tested with scripted players in all three ships: conduits seen by both aboard, burst with the words, scorching and an end to it further away, the part worn; patched by the pilot and by nobody else, without a kit, with nothing to mend; the breach, no air
for pilot and guest, the hull's panel, air again; a station's repair; a rescue. `ship_rooms_unittest.cc`, `mmoserverdb/tests/space_test.py`.

With the Publish 14 client, unchanged: the burst conduit's plume, and all words of leak and breach. Its menu was not looked at there.

Not tested: a whole fight with nobody at the panels.

### 273. Commands from the operations station went for the pilot's target — for one's own, to test in play

New (Dec 2026), `docs/SPACE.md`, "Ships with rooms". ZoneServer only.

Tested with scripted players in a VT-49: pilot and operator aim at two pirates, the operator's bombers go for his. With the Publish 14 client as the operator of a VT-49: it finds its own targets, and the pirate it aims at is destroyed by the bombers it calls.

### 272. Ships with rooms had no loot box — there, to test in play

New (Dec 2026), `docs/SPACE.md`, "Ships with rooms", migration 342. **ZoneServer and migration belong together.** Every ship gets its box when it is entered for the first time. After migration 300 is run again, 342 has to be too.

Tested with scripted players: in all three ships reached, opened and emptied by the owner, refused to a guest; in the YT-1300 a gunner's find in it, put back, not to be picked up or moved, the same one after a new launch, full (both aboard are told, nothing comes in). A fighter's pilot
gets his finds as before. As with every chest aboard, a guest's client is told what is in it, although he can't open it. The Publish 14 client shows the box in a VT-49 and its name.

Not tested: opening it with that client.

### 271. Nobody aboard was told who shoots at him — new, to test in play

New (Dec 2026), `docs/SPACE.md`, "The messages", controller `0x3F5`: to everybody aboard, with each hit by another ship. ZoneServer only.

Tested with scripted players: a pilot alone and one with a guest, shot at by pirates; not for lightning. With the Publish 14 client: the whole picture flashes red with each hit and fades. Whether the game sent it for hits that only cost shields, too, no source says; the zone does.

Not looked at: the mark on the radar, the music.

### 270. Flying into something cost nothing — collisions, to test in play

New (Dec 2026), `docs/SPACE.md`, "Collisions", migration 340. **ZoneServer and migration belong together.**

Tested with the Publish 14 client: into Tatooine's station and into an asteroid at Yavin; it bounces off by itself, and the zone sees both (56 and 33 m/s). With scripted players: station, asteroid, a gunboat, a pirate's fighter that fights then, the same way in empty space (nothing), a turn beside
the station (nothing), twice in a second and a half (once).

Not tested: ships with rooms, a slow connection (movements that come late count for less, never for more). A changed client that doesn't bounce flies through things as before.

### 269. Nebulas were only pictures — lightning in them, and `/nblast`, to test in play

New (Dec 2026), `docs/SPACE.md`, "Nebulas", migration 339. **ZoneServer and migration belong together.**

Tested with scripted players: lightnings and hits counted for 8 minutes in the worst places of Dantooine and Yavin, a ship lost to it, the command with three pirates near, its rest, outside of a nebula. With the Publish 14 client in Yavin's: its lightnings are seen where the zone has them.

Not tested: a ship with rooms and guests in it; several players at one place.

### 268. Hits on ships weren't seen — fixed

The Publish 14 client never showed a hit: the message had a later client's number (`0x433`) and three floats too many. It is `0x432` now, `docs/SPACE.md`, "The messages". ZoneServer only. **Clients that know only `0x433` show no hits any more** until they learn the other one.

Tested with the Publish 14 client from outside its ship, shot at by the same three pirates: 200 pictures with the old zone, not one flash; with the new one shields and hull flash with the shots.

### 267. A pilot without the experience for his next skill had nothing to do — duties, to test in play

New (Dec 2026), `docs/SPACE.md`, "Duties", migration 338. **ZoneServer as before; scripts and migration belong together.** 28 trainers, 88 duties: destroy, escort, recovery, rescue. Taken at the trainer, flown as long as one likes, paid in space.

- On most databases the leaders in Sergeant Rhea's destroy duty were missing (`hidden_daggers_enforcer_tier1`): the zone called nobody. Migration 341 brings them.
- Migrations 321 and 332 can be run again after later ones now: they took the newer kinds of missions out of `space_missions.kind` and stopped there.

Tested with scripted players: asking and choosing with trainers of all three tiers, another one instead, the same one twice, an assignment instead; all four kinds flown for 20 to 45 minutes, the ships' numbers growing, a destroy duty to its end, paid each time; the
pilot's ship lost, the freighter lost; a duty of another system waits and begins after the jump; a logout, a jump away, a landing, the escape pod.

Tested with the Publish 14 client: the talk with Dravis, the duty taken, its title, text and waypoint in space.

Not tested: a duty flown with the original client; a group; most of the 88 one by one (20 were flown, the others have the same rows and pass `space_test.py`).

### 266. The turrets of Y-Wing, TIE Aggressor and Krayt were nobody's — a gunner comes along, to test in play

New (Dec 2026), `docs/SPACE.md`, "Fighters with a gunner". ZoneServer only. One member of the pilot's group is asked in the launch window, sits at place 8 and fires slot 13.

Tested with scripted players in all three: a third one stays down, who sees whom, who can fire what, a pirate destroyed by the gunner with his credits and experience, jumps within the system and to Naboo, the escape pod, landing, logouts of both, a lost connection; a YT-1300 with a guest, as before.
Tested with the Publish 14 client, unchanged, as the gunner of a TIE Aggressor: the question, the view from the turret, turning it, its shots.

Not tested: the original client as the pilot of such a ship; a missile launcher in the turret's place; the way its angles feel.

### 265. After the second trainers a pilot had nothing to do — everything up to the master, to test in play

New (Dec 2026), `docs/SPACE.md`, "The third and fourth trainers", "Masters", "Joining and retiring", migrations 331 to 336. **ZoneServer, scripts and migrations belong together:** without migration 335 the space zones know no way to Kessel.
There is a **new zone to start, `space_light1`**; without it nobody can become a master, everything else goes on.

- **18 trainers with 72 assignments** and four new kinds of missions: deliveries, fetching somebody whose ship can't fly, battles beside ships of one's side. Parts can be in different systems.
- **Two admirals, the Kessel system and its two corvettes;** then the master's skill, title and ships.
- **Recruiters** of the three sides show the way to the first trainers and take a pilot's papers back.
- **A capital ship** breaks part by part. **A part without energy** can be aimed at now; until now shots at one went somewhere else, for example at an engine whose reactor was gone.
- **Ships that no player can hit,** to dock with, to escort, beside one in a battle, or called for repairs, were marked as ones to shoot at: clients showed them red and among the enemies. They aren't any more; the Publish 14 client finds them
  with "closest friend" and docks with them.
- **A ship without any parts** that is in space all the same was not written down (broken statement). Launching one was refused already: "This ship requires a working engine and reactor to be flyable."
- **An NPC of a faction that doesn't exist** stopped the zone while it loaded; he is left out now, with a line in the log.
- Inquisitor Vrke had the name of a hacker in Tyrena.

- **The first trainers' aces are stronger** (migration 337): their fourth assignment was won every time, now about two times of three.

Tested with scripted players on a server of its own: all 72 assignments flown to the end in space, with a ship much stronger and faster than a pilot has at that time, six of them (Dulios, Yiaso) from the trainer's word to his reward; what four of the trainers teach, for how much,
and that they send on; both admirals' missions, by a Rebel and by a freelancer for Declann, up to the master's skill for 7,500,000 experience; whom the two send away, in 14 cases; a Rebel shot down after 21 of the 30 is at Dantooine's station; the three stations to Kessel, for each side, in a yacht, from afar, back by
the galaxy map; retiring in the middle of a mission and joining again. `ship_rules_unittest.cc`, `mmoserverdb/tests/space_test.py`, on MariaDB 10.11 and 11.8, as an update and new.

Tested with the Publish 14 client, unchanged: the Kessel system, a corvette with its guards, targeting it and its parts.

Not tested: the new kinds of missions, the admirals' and the recruiters' talks with the original client; several pilots at one corvette; two pilots with the same mission in one system.

### 264. Astromechs, flight computers and most of the pilots' commands did nothing — they do, to test in play

New (Dec 2026), `docs/SPACE_DROIDS.md`, migration 330. **ZoneServer and migration belong together:** without the migration no ship is loaded.

- **Flight computers** out of what droid engineers make, **command chips** that a pilot writes a program on, and the client's window for loading and unloading ("Flight Commands"), for astromechs with a data storage module as well.
- **At the starship terminal** the computer or astromech goes into a ship; X-wings, Y-wings and Z-95s take only an astromech, all others only a flight computer.
- **52 programs** in space for reactor, engine, weapons, capacitor and shields; each keeps the droid busy for a time that goes by the droid interface.
- **22 commands of the three professions:** scrambling the IFF, emergency shields, weapons and thrust, pumping the reactor, vampiric repair, jump starts, energy pulses, bombers, pirates, a repair and an ammunition ship. The nebula blast says that there is no nebula.
- **In ships with rooms** whoever sits at the operations station does all this, not the pilot.

Tested with scripted players on a server of its own: a flight computer and a chip made by a droid engineer, the computer set up, only one for each, the chip written on and used up, too little room, the same program twice, one that no skill gives, after the next login, destroyed with its programs;
into a ship, out, without a droid interface, the wrong kind of droid, no certificate; an astromech in a Z-95; in space 13 programs with their numbers, busy, muted, after a lost connection; the emergencies, the reactor and what they leave behind, repairs on oneself and a friend, a jump start,
a pulse, the scrambler, bombers, pirates, the repair ship and a launcher filled by it; pilot, owner and guest in a YT-1300; who has called ships logs out, jumps to another system or, as a guest, loses his connection: they are gone with him. `droid_programs_unittest.cc`, `mmoserverdb/tests/space_test.py`, on MariaDB 10.11 and 11.8, as an update and new.

Tested with the Publish 14 client, unchanged: the device and what is in it, its own window with a program loaded and one taken out, the terminal's list, two programs and emergency thrust in space, and both in the command browser under "astromech" and "space".

Not tested: the higher ones of the commands with three steps but the second jump start, two groups of helpers at once.

Open: programs and pulses do nothing to other players yet; the pause after a command and what the droid is busy with are forgotten with a logout. **Many of the numbers are reconstructed;** the page says which.

### 263. After the first trainers a pilot had nothing to do — the second trainers, inspecting and docking, to test in play

New (Dec 2026), `docs/SPACE.md`, "The second trainers" and "Inspecting and docking", migrations 320 to 322. **ZoneServer, scripts and migrations belong together.**

- **Eleven trainers, 41 assignments,** the second one of each of the nine lines (two lines have two people): the next four skills for 60,000 experience each, by turns with the missions; credits, faction points, experience and ship parts of
  level 4. After the last one the pilot is sent to the third trainer, who has nothing for him yet.
- **New kinds of missions:** inspect a ship (and dock with it), capture one and bring it away, hold a place for some minutes. No trainer up to here has one that delivers or rescues, so those kinds don't exist.
- **An errand on the ground** before a mission: Lady Viopa sends one to Vrak in Tyrena, twice, with a waypoint.
- **`/inspect`, `/dock`,** ships that are disabled (engine or reactor destroyed), and NPCs' turrets, which shoot by themselves.

Tested with scripted players: with each of the eleven the whole talk, from somebody whom nobody has sent to the next trainer: skills before the missions, experience taken, too little of it, what he says meanwhile. **All 41 assignments taken at the
trainer, flown to the end in space, reported and paid,** in a ship with six times the damage of a first ship, 80 times its hull and three times its speed; only the ways between ground and space were set in the database. With the Publish 14 client: a
ship inspected, disabled by shooting at its reactor, docked with and its cargo fetched to the end of the mission; another one captured, up to the escort. `mmoserverdb/tests/space_test.py`, on MariaDB 10.11 and 11.8, as an update and new.

**How hard they are wants playing.** Two pilots who miss by up to 10 m and never dodge, in a prototype with half as much again of damage and hull: one brought Major Eker's freighter home and docked with the shuttle, and was destroyed by two or three of
the interceptors of the third assignment's ambush; the other fetched Inquisitor Fa'Zoll's cargo and lasted 140 of the 300 seconds of the second. A pilot of this level can have a better ship than that. The numbers: `SECOND`, `THIRD` and `TRAINERS` in
`tools/reference/pilot_second_sql.py`.

Not tested: a place to hold and an errand with the original client; a group; two pilots on the same mission in one space (any player can shoot down another one's target).

Open: the third and fourth trainers, duty missions, the talk of the beggar in Coronet and of the spy whom Commander Oberhaur names (the client has no words for him). **Places, strengths, how many come, experience and who says which line when are
reconstructed:** `tools/reference/pilot_second_sql.py`.

### 262. Parts from wrecks could not be reverse engineered — they can, to test in play

New (Dec 2026), `docs/SPACE.md`, "Reverse engineering", migration 306. **ZoneServer and migration belong together:** without the migration no part has a level and the tool holds nothing.

Tested with a scripted player: an engine of level 1, two plates of level 2, the window cancelled, a name with an `@`; refused: too little skill, a shipwright's own part, one part too few and one too many, a part that came out of the tool before. The new engine in a ship.
Not tested: the original client, making the tool, another kind of part beside the first, high levels, weapons.

### 261. No luxury yacht — there, from the character builder terminal, to test in play

New (Dec 2026), `docs/SPACE.md`, "Ships with rooms", migration 305. **ZoneServer and migration belong together.**

Tested with our own client: launching, flying, all rooms, both lifts up and down, the pilot's chair, the terminal's and the hatch's menus, something put down that is there after the next login, the terminal that gives it.
Not tested: guests aboard, a jump, a landing and repairs with it, the original client. Open: no veterans' rewards, so no deed; it takes no lot. Pilots' missions don't go on in it (#260).

### 260. Pilots had nothing to do for their trainers — the first trainers' missions, to test in play

New (Dec 2026), `docs/SPACE.md`, "Missions", migrations 310 to 312. **ZoneServer, scripts and migrations belong together,** the ZoneServer needs the new column of 310.

- **Four assignments from each of the nine first trainers:** a patrol that ends in an ambush, a hunt, a freighter to bring through waves of attackers, an ace. The client's own journal entries, messages, waypoints and voices of
  freighters and trainers; credits, faction points, experience, clothes and a ship part.
- **The first skills of a pilot:** one for the four missions, the others for 7,500 experience each.
- **What fails begins again by itself,** what is left in the middle begins anew.
- **NPCs' ships that do as a script tells them:** attack somebody, also each other, fly a way, go. New missions are rows.

Tested with scripted players: all 36 assignments flown to the end in space, with a ship much stronger and faster than a new pilot's. The three trainers on Tatooine from the first offer to "go to the next trainer": reports, credits,
experience, faction points, things, skills, experience taken, somebody else's pilot; the other six: the first assignment, the third as a Wookiee or an Ithorian, the first skill. A lost ambush and the patrol after it, a freighter left alone, an ace
that is hit, left alone, met again and gets away; a logout in the middle, the escape pod; the yacht, and a fighter after it. With the Publish 14 client, unchanged: a patrol up to its ambush, a hunt, a freighter and an ace to the end (a
second ship helped to shoot), the waypoints, messages and the journal, the talk with a trainer. `mmoserverdb/tests/space_test.py`, on MariaDB 10.11 and 11.8, as an update and new.

**Easier since (28 December):** each wave around a freighter is one or two of the weakest ships with 35 seconds between them, the ace has one guard, the way is 4 to 5 minutes, one may be 2,000 m away from the freighter for 40 seconds, and the
weakest pirates of the space leave a pilot alone while ships of a mission of his are about. A scripted pilot in the first prototype who misses by up to 14 m and never dodges won the third and the fourth assignment in all of 24 tries, eight for each side
(`docs/SPACE.md`). An earlier measurement here, in which he lost both, was wrong: his ship had 250 points of hull instead of 1,300 to 1,500. How the assignments of before go with the right hull wasn't measured, so they may be easier now than they
have to be: `CADET_SHIP`, `LEADER` and `waves` in `tools/reference/pilot_missions_sql.py`.

**The client marks the ships of a mission** for its pilot (`CREO` 4, field 13; seen in the Publish 14 client).

Not tested: a group on one mission, an inventory that is full, a real new pilot's whole way, the ambush to its end with the original client.

Open: duty missions; missions for a whole group (its members' hits count, but each has his own journal). **Where everything is and how strong
is reconstructed:** `tools/reference/pilot_missions_sql.py`.

### 259. Nobody could build or walk about in the ships with rooms, and nobody could take somebody along — both there, to test in play

New (Dec 2026), `docs/SPACE.md`, "Ships with rooms", migrations 300 and 301. **ZoneServer and migrations belong together.**

- **YT-1300, YKL-37R and VT-49 Decimator** from the chassis dealers, for who has finished his side's last skill.
- **Up from the pilot's chair and back,** through all rooms; the ship stops when nobody flies it. The operations station, two turrets with their own guns.
- **Group launches:** members of the group come along, and land, jump and are towed to the station with the ship. Nobody is left in space without one.
- **Repair kits** mend parts and hull at the panels aboard, the escape pod's hatch brings one home, and the terminal has the lists of who may do what.
- **A player could stay in a zone for good:** whose connection was closed while he was being saved for his logout was put on the list of those who leave once more, after he was gone. The next one whose data came to the same place
  in memory was never taken out when his connection was lost. This was so on the ground, too.

Tested with scripted players, one to three at a time: each of the three ships bought from the dealer, launched, flown; every chair and every refusal; walking, chat and sitting down seen by the other; asked, answered yes and no; a landing, a jump within
the system and to another one, a rescue and logouts with a guest; a guest who flies, also when the owner's connection is lost; a gunner who destroys a pirate and gets the credits; the lists; the kits. `ship_rooms_unittest.cc`, `mmoserverdb/tests/space_test.py`.

With the Publish 14 client, unchanged: the YT-1300 as its owner and as a guest; "Leave Ship Station" and back; walking through four rooms; the group's launch window and the question to the guest; both turrets, from the ladder's menu to the shots; the guest's way
home when the owner is gone; somebody else's YT-1300 from outside. YKL-37R and VT-49: launched, up from the chair and a few steps. It fell over at three things: a room without a rotation, rooms that come after the ship is complete, and a ship seen from outside without its rooms.
Two of the client's own models are missing or misnamed in Publish 14: the alarm lamps, which are left out here, and the booster's panel, which has another one's.

Things can be put down in them (migration 303), by the owner and his administrators, 75 at most: tested with two players, with a chest, over a relaunch and a restart of the zone. With it, "Move Forward" and "Back" go 10 cm at a time, in houses too: it was 1 cm, against the comment beside it and the game's later version.

Open: no loot box; the operations station does nothing; conduits don't burst and the hull doesn't leak; the entry list says nothing. Where things stand in the YKL-37R and the VT-49 is reconstructed: if one is in a wall, it is a line of
`tools/reference/ship_rooms_sql.py`.

### 258. After a logout in space no skill worked on the ground, and one was back at the starport — fixed, one stays in space now

Fixed (Dec 2026), `docs/SPACE.md`, "What it does", migration 299. **ZoneServer, ConnectionServer and migration belong together.**

- **"You are piloting a ship" on the ground:** the state was saved with the character and never taken away. No character has it any more when he is loaded; space gives it to him again.
- **Who logs out in space comes back in space,** in his ship, where it was. Until now he was at the starport he came from after 20 seconds.
- **`/logout` was refused** from the pilot's seat, so nobody could leave space properly.
- **A zone that was killed** counted as running for another minute: a login, a landing or a jump to it hung. It is asked now.
- **NPCs go on shooting** at a ship whose pilot has lost his connection.

Tested with scripted players: logout and login at once, after a minute, with another ship at the place, after a restart of the zone, after it was killed; with the zone stopped; the connection lost in a fight, back while the
ship was still there and after it was gone; after a jump, and lost in hyperspace; destroyed and gone; an escape pod that was under way; home by pod; landed; the state of before; no ship any more. Each time back on the
ground a skill was used. With the Publish 14 client, unchanged: `/logout` and back three times, the client killed and back, and with the zone stopped back in Mos Eisley, where Burst Run worked.

Not tested: several players coming back to the same place at the same moment. Open: who logs in to a planet whose zone was killed still waits, as before; only space zones are asked.

### 257. Launchers didn't fire, boosters did nothing, wings stayed shut — all three there, to test in play

New (Dec 2026), `docs/SPACE.md`, "Missiles", "Boosters", "Wings", migrations 297 and 298. **ZoneServer and migrations belong together** (without them no ship is loaded).

- **Missiles and countermeasures:** 14 kinds of packs with their launchers, five of countermeasures. Loaded at the starship terminal, made by shipwrights.
- **Pirates and others from the second strength on** launch missiles and throw countermeasures.
- **Boosters** burn about ten seconds, **wings** of X-wing and B-wing open.
- **The Mark I Image-Rec launcher** came out of the crafting tool without values: its schematic had none.
- The owner's ship says what its booster and its droid interface can do: the terminal's window shows it.

Tested with scripted players: packs for no launcher, for another one, for a full one; a loaded launcher out and in again; no target, too far, too early; missiles until a ship is destroyed; missiles and countermeasures on both
sides; launchers and packs made with the tool and loaded; the booster until it goes out; X-wing. With the Publish 14 client, unchanged: loading in its window, the lock, a missile's flight and hit, "Incoming Missile",
countermeasures, a missile thrown off by them in both directions, the booster and its energy, the wings, the values of booster and droid interface.

Not tested: spacebombs and the other kinds in a fight; missiles at one part of a ship; several players; what the numbers feel like.

### 256. New pilots had three pirates at once on them, and stations answered from too far away — changed, to test in play

New (Dec 2026), `docs/SPACE.md`, "NPCs' ships", migration 296, `data/script/space/stations.cs`. **ZoneServer and migration belong together** (the space zones don't load the NPCs' ships without it).

- **The weakest ships** (above Tatooine, Naboo and Corellia) attack one at a time, miss more, and leave a pilot alone for 20 seconds after he has destroyed one. The other strengths are as they were. The numbers are in `space_npcs`.
- **Stations answer up to 1,100 m from their middle** instead of 1,500 m.

Tested with scripted players: against one of the weakest 3 fights of 3 won with the whole hull left, against two 4 of 5 (the fifth not over after 150 seconds), against three at once as it was before none of 2. A station at 1,200 m (too far), at 1,050 m with the first talk still open (it answers), and flown away in the middle of the talk (too far).

Not tested: a person at the controls; several players among the same pirates.

### 255. No way from one system to another — hyperspace, and travel by one's own ship, to test in play

New (Dec 2026), `docs/SPACE.md`, "Hyperspace", migration 295. **ZoneServer and migration belong together** (the space zones don't load a ship without it).

- The client's galaxy map works: 32 points in eight systems, also from one to another within a system.
- The Travel button at the starship terminal works for ships with a hyperdrive.
- A zone that isn't running is refused before the calculation begins.

Tested with scripted players: each refusal; begun, aborted, 40 seconds, begun again; Tatooine to Naboo with a damaged ship; within Naboo's system; on to the station and down to Theed; aborted when the client had taken the
controls; the connection lost while it calculates (he stays) and in hyperspace (he is on the other side); travel to Keren. With the Publish 14 client, unchanged: the galaxy map, the jump with its picture, arriving,
too early for another, a jump within the system, flying on; the Travel button, with its map of the starports, to Bestine.

The Travel window waited for ever at first: the zone answered with places only who had used a ticket terminal before. Fixed.

Not tested: somebody shot down while it calculates; travel to another planet in the original client; systems beyond Tatooine and Naboo.

### 254. Nobody could learn shipwright, and there was no ship but the first — trainers, chassis dealers, parts from wrecks, to test in play

New (Dec 2026), `docs/SPACE.md`, "Shipwrights, dealers and wrecks", migrations 290 to 293. **ZoneServer, scripts and migrations belong together.**

- **The shipwrights' trainers teach.** They stood in the starports without a word; Dearic's was missing. All schematics were there already, and work.
- **Upgrades do something:** what a shipwright puts into the optional place of a part adds its lines. Until now it was lost.
- **Chassis dealers** build 33 ships from blueprints and buy parts from wrecks.
- **NPCs' ships leave parts,** in 15 of 100.

Tested with scripted players: learning at Coronet; an overdriver, engines with and without it, blueprints, made at a public station; the engine in a ship; the dealer with no blueprints, too little money, a ship one may not
fly, a ship built, three parts sold; a part from a wreck. `mmoserverdb/tests/space_test.py`.

Not tested: the original client at the dealer's; the higher schematics, factories with parts; two who shoot at the same ship.

### 253. Ships turned as well standing as at any speed — fixed

New (Dec 2026), `docs/SPACE.md`, migration 289. **ZoneServer and migration belong together.** The zone has to tell a client how fast its ship can turn at the speed it has: a tenth of its best while it stands, all of it at a
third of its top speed, half at full speed. It told the best once and for all. Pitch and yaw were the wrong way round, too, which nobody could see: they were the same.

Measured with the Publish 14 client, unchanged: 65 degrees/s at half speed where it was told 67, 37 at full speed, 7 standing; which of the numbers is pitch, which yaw. `ship_flight_unittest.cc`.

### 218. No Hero of Tatooine — the hermit, the four marks and the ring, to test in play

New (Dec 2026), `docs/HERO_OF_TATOOINE.md`, migration 246. The Squill Cave and the Sennex' cave were empty; they are full now.

**ZoneServer, scripts and migration 246 belong together.** Without the migration there is no hermit, and nothing else changes.

With it, for all scripts: NPCs that walk, that have a conversation with gaps filled in, that give up in a fight; containers, an intercom, things on a corpse that a script gives; a list window; an entry of its
own in the menu of worn things (`docs/SCRIPTING.md`). **Things that can't be given away** (`no_trade`: skull, explosives, marks, ring) can't be traded or sold.
Their owner puts them where he likes, into a bag or a house, but nobody else can take them from there, nor a bag with one in it: `no_trade_owner` has his id from the first time he moves them (migration 249).
Tested with two players in a house: its other administrator gets neither a mark, nor the one in a backpack, nor the backpack; the owner gets all three back, also after a login.

Tested on a server of its own with scripted players (their ways between the places were jumps, but for the way out of the cave):

- The whole of it: every answer of the hermit's that matters, the skull (full inventory, twice at once, a second time, thrown away), each mark, the marks owed for want of room, the ring.
- Two players at every place: one farmer for two; two at one group of smugglers, one wrong, and right at the next group; a group at the boar, four times; two who both take the pirate leader's side,
  after one has refused; one who disturbs in the cave (crate, rock, family); one who waits at the rancher's house while the other lets the prisoners go, logs out or uses up the seven minutes.
- **The way out of the cave on foot,** 289 m at a player's speed: wife and daughter never more than 9 m behind. At twice the speed they are lost.
- Logged out with the family for 50 seconds (they wait) and for three minutes (all is new); dead and brought back beside them (on they go).
- **The zone killed (`kill -9`)** with the skull in the inventory, with the explosives, on the way out, while the prisoners are led away. And 11 times right while the hermit pays out: every mark, the ring and
  all badges were there once.
- **The ring:** alive, in the inventory, worn, twice at once (one use), too early, after a login, the last use and none left. It can't be traded.
- 2000 puzzles with every thief and every pair of liars tried (`hero_of_tatooine_unittest.cc`). The migration twice on a fresh database, and that each of its 2269 rows is there (`mmoserverdb/tests/hero_test.py`).

Not tested: the original client and our own. The caves' inhabitants in a real fight: they strike who comes near and are back in time, but nobody fought his way through. The boar was beaten with a fraction of its
health. The Mark of Courage with two groups at the same boar.

### 219. Open: what Hero of Tatooine can't do yet

- **With the original client** nothing was tried: whether its menu lets a dead player use a worn ring, whether the rock opens like other containers, and whether the intercom can be spoken to. The
  messages are those of other menus, containers and talks.
- **The puzzle** can be looked up: the thief is always the one who calls two others liars. It was so in the game; the client has no other texts.
- **Creatures know through how much rock they see somebody only by the distance** (16 m in these caves): one on the floor below can notice a player.

### 102. Nobody could have a vendor — terminals and droids can be made, to test in play

New (Dec 2026). Whoever has Artisan Business III makes one at the terminal in his house: Structure Management, Create
Vendor, then kind, design and name. It lands in his inventory, is dropped in a house, turned or picked up again, and
initialized. From then on it stays where it is; Vendor Control has Status, Rename and Remove. Windows and messages
are the client's own texts.

- **How many and which:** the skill mods `manage_vendor` and `hiring`. How much hiring each design takes is in
  `vendor_designs` (merchant guide, official forums, 16 September 2004; swganh wiki). The next one can be made when the
  last is initialized. NPCs aren't offered yet.
- **Where:** in a player's house that is public, by its owner or somebody on its admin or vendor list. For the vendor's
  menu he has to be in the same house and at most 16 m away (the distance is the client's, the house reconstructed).
- **A vendor is no ordinary thing.** It can't be sold, traded, worn, put into a bag or the bank or pushed about, and once
  it stands it can't be destroyed with `/serverDestroyObject`. Nobody but its owner moves it, whatever rights he has in the house.
- **Names:** at most 40 letters (our own choice), no colours, no references into the client's texts, and none of the
  words in `name_profane`. Letters beyond ASCII are refused: the names of things go to the clients as single bytes.
- **What Status shows is reconstructed.** The upkeep in it is #106.

Migration 162 has the tables and the functions. Each `sf_Vendor` function is one transaction that looks at everything again
and changes the thing and its line in `vendors` together; the zone waits for the answer before it moves anything. The
line stays when the vendor is gone (state 3). **ZoneServer and migration 162 belong together:** without it nobody can
make a vendor, and no house, harvester or factory can be destroyed. The rules that need no server are in `src/Common/VendorRules.h`.

Found on the way:

- **Turning furniture by 90 degrees turned it by 117** (`Object::rotate` took degrees for radians). A vehicle that is called
  stands across its owner's way now, as was meant.
- The terminal of a house showed everybody the menu it had made for the first one who looked at it.

Tested on a server of its own with three scripted players: every step in and out of order; answers to windows that are no
longer open, from 40 m away, or after giving up the skill; private houses, a stranger's, a cantina, outdoors; two requests
at once (40 times over two connections); a full inventory; leaving in the middle of it; an answer that was lost; 1, 2, 3
and 12 vendors by skill; restarts. After each round every vendor's line and thing agreed, and no credits had moved.

**With the original client:** all of it from the terminal's menu to Remove Vendor: the windows, a refused name, the vendor in the
inventory, dropping, turning, picking up, initializing, Status, renaming (seen at once), removing.

Selling is #105, upkeep #106. Open: NPCs and the planet map.

### 103. A house and the vendors in it — new, to test in play

- **Vendor list:** Permissions, Vendor List at the house's terminal. Who is on it may place vendors in this house, and
  nothing else. Taking somebody off keeps him from placing new ones; the ones he has go on (reconstructed).
- **A house with a vendor in it can't be made private** (the client's text) **nor destroyed**, whoever the vendor
  belongs to, initialized or not. The database is asked too.
- **The house's owner can remove somebody else's vendor** at once, without notice (our own choice): Remove Vendor in
  its menu. What lies there waits for its owner at the nearest bazaar (#105).
- **When a house changes hands,** its vendors stay, and stay their owners' (patch notes, 16 November 2004). The admin list
  the zone keeps in memory follows now. Until the next restart the old owner could still put things into the house. And
  a new owner who had been an admin before was on the list twice: every entry of the terminal's menu did
  nothing then.
- **Nobody takes what is put into his hands.** Dropping something on a creature outdoors crashed the zone, and by its id a
  thing could be put into another player's inventory without asking him. Both are refused; players trade.
- **Handing over a house looks at the receiver's free lots.** It looked at the giver's, so whoever had used all of his
  couldn't give a house away, and somebody without a free lot could be given one. Both are told when it doesn't work.
  They are counted in the statement that hands it over, one hand-over after the other: two at the same moment can't
  give anybody more than he may have, and of one house to two receivers the first gets it.
  What he is placing at that moment counts too, and nothing can be placed while a hand-over to him is under way ("Please
  try again in a moment"). A structure whose destruction is confirmed isn't handed over any more.

Initialized vendors don't count to what a house can hold (patch notes, 14 August 2003).

This finds houses with an admin who is on the list twice; delete one line of each:

    SELECT StructureID, PlayerID, COUNT(*) FROM structure_admin_data WHERE AdminType = 'ADMIN' GROUP BY StructureID, PlayerID HAVING COUNT(*) > 1;

Tested with the same three players: the lists as owner, admin, on the vendor list and as a stranger; a new vendor while the
window with the destruction code is open; the deed back and nothing left behind; handing over a house with a vendor in
it; things given to creatures, an NPC, players, a terminal and a vendor. With the original client: the vendor list with
somebody added, and the house's owner removing another player's vendor.

### 105. Selling at vendors — new, to test in play

- **The owner** opens his vendor with Use Vendor, puts things from his inventory up for sale or from the stockroom, takes them
  back into the stockroom, and fetches from there. Everybody else sees what is for sale and what he has bought and not
  fetched yet. Fetching works only at the vendor itself. The owner's lists also cover all of his vendors in the
  city, on the planet or in the galaxy; a customer sees this vendor only.
- **Price:** 1 to 99,999,999 credits (our own choice; `vendor_price_max` in `trade_settings`). No fee. After 30 days something
  that isn't sold goes to the stockroom and is kept there for 30 more.
- **How much:** the skill mod `vendor_item_limit`, for all of one's vendors together, counting what is for sale and not the
  stockroom. A full bag can be sold and counts what is in it (patch notes, 31 August and 2 September 2004). Whoever has
  more for sale, or more vendors, than his skills allow can't put anything new up; what is there goes on selling.
- **Paying:** cash first, then the bank. The seller has the credits in his bank at once, wherever he is and offline too.
  Both get a mail with the vendor's place, the buyer a waypoint too. No mail is sent when something goes back
  to the stockroom after 30 days.
- **When a vendor goes, no goods are left behind.** Removed by its owner, his own goods go with it (the client asks him, and says
  so). Removed by the house's owner, they wait for him for 30 days at the nearest bazaar, and he gets a mail. What
  others had bought there and not fetched always goes to that bazaar, with a mail. Credits in its pool go to the owner's bank.
- **Vendors, under Structure Management at every house's terminal** (our own): all of a player's own vendors, to remove one he can't
  get at, for instance because he is banned from the house. If he is banned, or was when he was asked, his goods go to the
  bazaar as if he had been evicted. Until now such a vendor counted for ever, and an uninitialized one kept him from making another.
- Banned from a house nobody sells, buys or fetches at its vendors, even if his client stays inside.

Goods at a vendor are listings like the bazaar's (`commerce_auction`, `place_kind` 1) and only the database has them; the zone
never loads them. `trade_log` has every step. **Migration 163 belongs to this ZoneServer and ChatServer:** the older ones
run with it but can't sell at vendors nor remove one, and the new ones can't without it.

While somebody else is busy with the same vendor the zone waits 2 seconds, twice at most, and then says that there was no
answer: what was asked for may have been done or not. For a payment (#106) it looks whether it was, and says so. A sale, a
purchase or a fetch waits in the background instead.

Found on the way:

- Letters of the client's texts in the variable %TU of a mail were converted twice, and %TU's own never.
- **Whoever left the zone while a full bag he had fetched was still being loaded** couldn't come back, and the zone crashed: it
  used the bag after it had been deleted, and went on waiting for it.

Tested on a server of its own with three scripted players: every refusal; the 100th and the 101st thing; 237 things over three
pages; bags, resources, a full inventory; the seller offline and on another planet; two buyers at once, and buying against taking
back, 20 times each; the same thing sold twice, thrown away, eaten, bagged or dropped while it is being sold; the vendor removed
while somebody buys and its owner sells; the vendor's line locked for 26 seconds; the ban lifted, or laid on, between question
and answer; the buyer gone and back while his bag of eight is being loaded. After each round every thing had one place, every
listing its thing, and no credit was missing.

**With the original client:** a double click opens the vendor. As its owner: the lists For Sale and Stockroom, selling from the
inventory and from the stockroom, taking back, fetching. As a customer: the list, Details, buying; it fetches by itself, and
the mail has the vendor's waypoint. The list Vendors at the house's terminal, and removing one there.

Open then: offers to a vendor, NPCs, the planet map; all of it is in #302.

### 106. Vendors cost upkeep — new, to test in play

- **15 credits an hour** for each initialized vendor ("DocSavag's Guide to the Merchant Profession", official forums, 16 September
  2004); 12 with Efficiency II, 9 for a Master Merchant (the client's texts of the two skills). Whole hours are
  charged, by the skills the owner has when they are, whether he is online or not. The hours are the galaxy's clock's: while
  the ChatServer is down nobody pays.
- **Pay Maintenance and Withdraw Maintenance** in the vendor's menu, 1 to 100,000 credits at a time (the client's text). Paying
  takes cash first, then the bank; what is withdrawn comes in cash. Status shows the rate, the pool and how long it lasts,
  and the condition with the price of its repair.
- **An empty pool** takes 1% off the condition every hour. A payment repairs that first, a credit for a point, 15,000 for all of
  it; the rest goes into the pool. At 0 the vendor is deactivated: nothing new can be put up, from the stockroom neither.
  What is for sale goes on selling, and nothing is lost (our own choice). Any payment starts it again.
- **A vendor with nothing for sale** brings its owner a mail after 7 days and is removed 7 days after that, with what is
  still in its stockroom; the mail says so. What others had bought there goes to the nearest bazaar, and the
  credits in the pool to the owner's bank. The same for one that was placed and never initialized. Nobody loses one
  without the mail and the 7 days after it.

The numbers are in `trade_settings`. What was charged goes to the galaxy's account 22 (`galaxy_account`); `trade_log` has every
payment, warning and removal.

**Migration 164, ZoneServer and ChatServer belong together.** The ChatServer charges: without the ZoneServer nobody could
pay. For vendors that are there already the time begins when the migration runs, once; running it again doesn't
give hours away. Their first hour begins up to an hour later, spread over it, so that they aren't all due in the same minute.

All vendors pay into one line of `galaxy_account`. Every function that needs it locks it before anything else, and the ChatServer
charges one vendor after the other, at most 500 a minute: MariaDB 11.6 and later end a transaction that changes a line somebody
else has changed since it began to read (`innodb_snapshot_isolation`).

Tested on a server of its own with two scripted players: the three rates; payments of 0, -5, 100,001 and other nonsense, more than
one has, more than there is; one window answered twice, the same payment twice, 20 payments, withdrawals and hours at
once; 1, 100 and 101 hours; down to 0 and up again; the days before and after the mails; the ChatServer doing both by
itself within a minute; 140 vendors due in the same second while two players and eight more connections paid and withdrew;
answers to payments lost on the way, once, twice and altogether. No credit was missing. The clock wasn't waited for: the
vendors' times were set back. `mmoserverdb/tests/vendor_test.py` does the same with 300 vendors on 16 connections, on a
database of its own: every hour, vendors that end while somebody trades there, and where the goods go.

**With the original client:** Status, Pay Maintenance and Withdraw Maintenance.

Open: an hour that costs more once a vendor is on the planet map.

### 53. A krayt dragon gives up the chase quickly — fixed, to test

Seen with #51: every creature stopped following 64 m from its home. Pre-CU
stalkers followed further. No source gives a distance: a stalker without
its own distance (`creature_stalking_max_distance`) now follows to 128 m,
others still 64 m. To test: run from a krayt (a stalker) and from a
non-stalker; to tune if either feels wrong.

### 55. An aggressive krayt dragon ignored a player 20 m away — fixed

Seen at the Krayt Graveyard (Nov 2026): a juvenile canyon krayt dragon
(Aggressive: Yes) stood idle with a player about 20 m off, and attacked
("fights" in the zone log) only when the player came closer. An aggressive
creature attacks a player within its attack range, which without a
`creature_attack_range` of its own was 15 m. No source gives the pre-CU
distance: it is now 32 m (reconstructed, half the 64 m at which a creature
notices players). To test: approach an aggressive creature; it attacks at
about 30 m.

Confirmed on the VM (Nov 2026): the range seemed right.


Later (Nov 2026): krayts still took a while to notice a player, at 32 m. An
aggressive creature's attack range now grows with its level above 40, half
a metre a level, to 64 m: the krayts (levels 120-300) and the 5 other
aggressive creatures above level 103 attack at 64 m, the 76 between levels
41 and 103 at 32-63 m, the 375 up to level 40 at 32 m as before.
Reconstructed; `creature_attack_range` still overrides it.
### 56. A level 275 krayt dragon hit for 1 — fixed

Seen at the Krayt Graveyard (Nov 2026): six minutes of combat with a canyon
krayt dragon and the player barely hurt. Its damage in An Empire Divided's
table is 1,433.25-1,501.5; the zone read damage as a whole number, the read
of "1433.25" failed, the damage became 0 and every hit did the least, 1.
103 of the book's creatures have damage with decimals. Fixed: damage is read
as a decimal and rounded. To test: a krayt kills a player in a few hits.

Confirmed on the VM (Nov 2026): a juvenile canyon krayt killed the player.

### 62. A looted corpse stays its full 3-5 minutes — loot added, confirmed

Seen at Fort Tusken (Nov 2026): a creature's corpse lies 3-5 minutes after
its death however it was looted (CreatureObject::die,
`timeBeforeDeletion`), and a lair heard of a death only when the corpse
went, so the fort's next wave came minutes late. The waves are fixed: a
lair in waves counts a death when it happens. Left for the looting work:
pre-CU, a corpse looted empty went soon after; ours should too, so the
area clears and lairs that replace their creatures do so sooner.

Checked (Dec 2026): a corpse looted empty already goes 30 seconds later
(the loot radial, loot all, the last item taken from its window); only an
unlooted one stays 3-5 minutes. The kills at Fort Tusken were probably
CSR /kills, never looted.

Loot added (Dec 2026, migration 110, `tools/reference/loot_sql.py`, the
`LootManager`): on death a creature's rules roll items from their pools
into its corpse as temporary items (the unused `NonPersistentItemFactory`,
its query fixed); looting one makes the real item. The items are the
client's loot templates (`object/tangible/loot`, read by
`tools/client/loot_templates.py`): humanoid NPCs drop junk (broken tools,
odds and ends) and loot-kit parts (Publish 11.3); krayt dragons their
bones and skulls; voritors, thunes and bols their skulls; Gungans their
lances and signets; Jawas their beads. The sources name what dropped, not
how often: the pools and chances are RECONSTRUCTED (`loot_pool_items`,
`loot_rules`). Weapons, clothes, armour and the
dealers' kit parts since migration 127 (docs/JUNK_DEALERS.md). Credits stay 10-34 (until #160). To test: kill humanoid NPCs (the
Bestine troopers, bandits) and look in their corpses; loot an item.

Confirmed on the VM (Dec 2026, Bestine troopers): items in the corpse with
the client's names and descriptions, dragged into the inventory. Getting
there fixed three faults of the never-used `NonPersistentItemFactory`
path: the item came without a parent, was handed to the wrong
`handleObjectReady` overload (dropped), and was placed in the world
through the corpse's unregistered inventory (a crash).

### 61. The vesp lair shows the default appearance box — fixed, to test

Seen on Lok (Nov 2026): "a vesp lair" drew as the client's red question
mark box ("DEFAULT APPEARANCE"): the Publish 14 client has the template
`object/tangible/lair/vesp/shared_lair_vesp.iff` but no model for it. The
vesps' lairs now use the generic nest (migration 072). Also fixed there:
the mountain vesp's name key was a wrong match (`mission_mountain_villager`);
it takes the vesp's. Other lair templates with no model would show the same
box: report any. (Dec 2026: 26 more
did; migration 126 gives them generic models.)

### 60. 23 high-level creatures had another creature's to-hit, XP and flags — fixed

Found while transcribing An Empire Divided's NPC rows (Nov 2026): the book's
tables run over two facing pages, and on the three pages where a planet's
table starts partway down (pp. 424, 428, 468) the transcription paired each
row below the heading with the facing row above or below it. A level 95
ancient bull rancor had 35% to-hit and 564 XP (the alpha bolma's), a bantha
the Alkhara lieutenant's. The rows were read again from the page images,
paired by position (the book's XP by level confirms it), and corrected in
`mmoserverdb/reference/prima_ed/creatures.csv`; migration 061 updates the
23 creatures (Dathomir 15, Endor 6, Tatooine 2) and their lairs' XP. The
other pages have one table each and were not affected.

### 59. Lairs are placed in water — fixed

Seen on Corellia (Nov 2026): a vynock lair and its vynocks in a lake. A
random lair's spot is tested against the city bands and the no-build
areas, not water: the heightmap gives the ground's height, and the lakes
and rivers are in the client's terrain files (.trn water layers). To do:
read the planets' water from the terrain files (or their water heights)
and reject spots under water.


Fixed (Nov 2026): the heightmaps carry a water bit (0x8000 of each
height, which the height reads strip); `Heightmap::isWater` reads it, and
a lair placed at random (lairs, camps, points of interest, battles) tries
another spot when it lands in water. The cache's own water test checked
0x80000, which a 16-bit height never has; it now counts the water points
and logs "Heightmap: N cached points under water" at start. If N is 0 the
heightmap files have no water bit and lairs can still land in water. To
test: no lair or camp in Corellia's lakes.

Seen again on Naboo (Dec 2026, about 5050, -6040): gnorts and large chubas
in a pond (the chubas, small, out of sight under the water), with the
heightmap's water in (17 million points). Their wander and home spots were
on land, but a creature walks in a straight line, through the pond between
them. Fixed: the walk itself is tested too (`walkCrossesWater`, every 2 m);
a creature already in water may walk straight out. To test: no creature
wading into that pond on its own (one chasing a player still follows them).

The real cause (Dec 2026): the server read the heightmaps wrong. Checked
on Naboo's and Tatooine's files (`tools/heightmaps/water_map.py`): each
point is a signed 16-bit height in tenths of a metre; one of 0 or more keeps
its low 14 bits and marks water (lakes, rivers, swamps) with 0x4000; a
negative one is below sea level (Naboo's seas; Tatooine's few dry
hollows). The old water test took 0x8000, so only below-sea-level ground
counted as water (the 17 million points) and no lake or swamp did; the
height cache read a 0x4000 point as -1,636 m, so creatures in Naboo's
swamps sank out of sight; the one-off height reads turned below-sea-level
ground into +1,638 m. Fixed: `Heightmap::decodeHeight` and `decodeWater`
(the sea counts as water on every planet but Tatooine). The old survey
code (`ArtisanManager`, water resources) already took 0x4000 as water.

Replaced (Dec 2026): the zones no longer read the `.hmpw` files. Their
heightmaps (`heightmaps/<planet>.swhf`) are baked from the client's own
terrain files by a port of the original terrain generator. Each pole's water
bit comes from the planet's water tables: the sea, lakes and water ribbons,
like the client's `getWaterHeight`. That replaces the "sea on every planet but
Tatooine" guess and the files' smeared patches, and the maps now reach the
planets' edges (±8192 m, the `.hmpw` stopped at ±7680 m). Baking:
`tools/heightmaps/README.md`. To test: the Naboo pond above still reads as
water (`tools/heightmaps/water_map.py data/heightmaps/naboo.swhf 5050 -6040`).
### 58. NPC camps crashed the zone at start — fixed

Seen on the first start with migration 053 (Nov 2026): the Tatooine zone
asserted in `LairObject::setCreatureTemplate` while loading the lairs. A
lair held at most 5 kinds of creature, and the Jawa warband camp calls 7
(the Dim-U chapel 6). Fixed: a lair holds up to 8, and a lair template with
more kinds logs a warning and uses the first 8 instead of asserting.

### 57. A krayt dragon stays level on a slope — open, low

Seen at the Krayt Graveyard (Nov 2026): a krayt climbing a hill stayed
level, its legs in the hillside. The server sends only a creature's
position and heading; how the model sits on the ground is the client's. To
look at later, if anything the server sends can change it.

### 54. A creature's special attack shows its animation without sound — fixed for most creatures; krayt open

Seen with #51: the krayt's roar animation played without its sound. The
roar is its attack: the server sends a combat action with the animation
`creature_attack_light` (`NpcManager`, as for every creature), and the
client plays the animation but no sound. To
look at how the server sends a special attack (the combat action message
and its animation) against what the client needs to play the sound.

The client has the sounds (Publish 14, `sound/`): for each krayt
`cr_<creature>_attack_hvy`, `_attack_lgt`, `_hit_hvy`, `_hit_lgt` and
`_vocalize` (canyon krayt dragon, juvenile canyon krayt; the older
`cr_kraytdragon_*` set too), and the graveyard's ambient
`amb_tatooine_krayt_graveyard_lp` and `_os`. The client picks them from the
creature's appearance and the action it is told about, so the server's
message is the likely gap, not the data.

The combat text is not the gap: the Publish 14 client's `cbt_spam` has
the keys the server sends for a creature's attack (`creature_hit`,
`creature_miss`, `creature_evade`, `creature_block`, `creature_counter`),
and since onlookers get their own copy of the spam (Nov 2026) a creature's
hits show in the log. What is left is the attack itself: one generic
`creature_attack_light` for every creature, which plays an animation but
not the creature's own attack sound.

Tried on the VM (Nov 2026): creatures fought with the player's bare hands
(`unarmed_default_player`); they now have the client's creature weapon
(`object/weapon/creature/shared_creature_default_weapon.iff`, on the base
creature weapon with its `weaponEffect` and `attackType`), closer to the
original game, but the creature is still silent: the sounds heard were the
player's own (`afflicted_rodian_m_hit`, `_hurt`, as a Rodian is hit).
Sending hard hits as `creature_attack_medium` changed nothing either, and
was reverted.

Found from the client's files (Dec 2026, to retest). The client plays a
creature's attack sound from an event in its attack animation, mapped by
the creature's `.cdf` (`attacklight` to `cr_<creature>_attack_lgt`). The
chain, for a combat action from the server:
- `combat/combat_manager.iff` has `creature_attack_light`: the attacker
  plays the action `attack_light` (`playback/play_2_face.pst`).
- `appearance/ash/creature_base.ash`, in its combat state, maps
  `attack_light` to `cbt_stand_combat_attack_light` (standing) or
  `add_cbt_attack_add` (moving), and `attack_ranged` to `cbt_attack_ranged`.
- The creature's `.lat` names the files: the rat's light attack
  (`rat_cbt_stand_combat_attack_light.ans`) has `event_attacklight`, its
  ranged attack (`rat_cbt_attack_ranged.ans`) only `fire1`.
On the VM every creature played its ranged attack (a rat played
`rat_cbt_attack_ranged`), so it made no attack sound. Both weapons tried
were the reason: the player's bare hands derive from the creature default
weapon, which derives from `object/weapon/base/shared_base_weapon.iff`
(game object type 0x20000, weapon; effect `bolt`). Neither sets a melee
type. The melee templates do: `object/weapon/melee/base/shared_base_melee.iff`
is 0x20001 (melee), and a knife base 0x20007 (melee 1h); all of them inherit
attack type 1 from the base, so that field is not what decides it.
Creatures now fight with the melee base (no appearance, as the base).
To test: a rat or a krayt plays its light attack and its attack sound.
Retested on the VM (Dec 2026): rats attack with their light attack and are
heard. The krayt needs more looking at. Its light attack
(`lizard_giant_cbt_stand_combat_attack_light.ans`) and its moving attack
(`lizard_giant_cbt_attack_add.ans`) both carry `event_attacklight`, and the
canyon krayt's `.cdf` maps it to `cr_canyon_krayt_dragon_attack_lgt.snd`;
it may be a client fault.

Hard hits and special attacks have moves of their own since Dec 2026
(docs/COMBAT.md, "Creatures' special attacks"). Most bodies' files carry
`event_attackheavy` or another sound for them; the krayt's, the rancor's, the
veermok's and others' (listed there) carry none, so those stay silent in any client.

### 24. A cloned player stays a corpse — fixed

Killed by womp rats near Bestine (three incaps inside the reset time, the
`Player_Incapacitation` rule), the player cloned in Bestine but lay there as
"corpse of ...", with empty HAM; `/stand` and `/kneel` answered "You cannot
... while Standing". The Dead posture refuses every transition out of it
(its deny list holds Dead itself) and locks the state layers, and
`PlayerObject::clone` never left it, so `resetProperties` could not stand
the player up and the client kept getting posture Dead. HAM was never
refilled either. The clone now unlocks the layers, sets posture Upright and
locomotion Standing, and fills health, action and mind to their maximum less
wounds (`Ham::restoreMainPools`). Tested on the VM: the clone stands with
full HAM. The clone also stayed in combat: death's clearing of the action
states is refused by the same lock (`ActionState::CanTransition` checks
`blockAction`), so the clone now clears them too (needs testing). The clone's 100 health
wound was lost: a wound can't exceed the pool's current points and death
leaves health at 0, so the pools are now filled before the clone's wounds.

### 25. Entertainers never heal; medics' healing skill does nothing — fixed

Found while adding bleeding:

- `EntertainerManager::heal` returned when the entertainer was not in a
  cantina, *or* not in a camp, *or* not in a player structure: always.
  Nobody watching a dance or listening to music had a mind wound or battle
  fatigue healed, nor did the entertainer. It now heals in a cantina, camp
  or player structure; battle fatigue still only in a cantina.
- `PlayerObject::getPlayerLocation` called a player outside a building a
  camp when they were *not* in a camp region; now when they are.
- The heal's audience loop only advanced past players: a non-player in the
  list would have looped forever.
- Heal amounts used integer division, `base * ((100 + mod) / 100)`, so any
  skill mod under +100 did nothing: the entertainers' wound and shock
  healing mods and the medics' `healing_wound_treatment` (Tend Wound and
  Heal Wound). The stimpack heals had the same bug, fixed with #108.
- `MedicManager::CalculateBF` tested battle fatigue over 500 before over
  750, so the "high" message never showed.

Tested on the VM (Nov 2026): an entertainer dancing in a Bestine cantina
healed a watching brawler's mind wounds and battle fatigue, and a medic's
`/tendwound health` and `/tendwound action` healed wounds.

Still open: the entertainer group-buff code (`EntertainerManager.cpp`, the
two `loc != ... || loc != ...` checks next to `dance_watch_stop_self` and
the music equivalent) has the same always-true location test and drops
buffs; buffs are their own pass.

Found in the review and fixed: an owner who handed his house over could still destroy or rename it with a window he had open
from before, and two handovers sent together gave the house to the first, then to the second.

Open: somebody banned from a house can't get at the vendor he has there; until the house's owner removes it, it takes up one of
his places.

### 104. People sat with their backs to the table, and terminals wanted to be talked to — fixed, to test in play

- The rotation of the world's own things (about 7,200 rows of `items` with ids below 4294967296) was imported one column off.
  It is only read for sitting down: whoever sat in a chair faced the wrong way. **Migration 158** puts it right; 112 things that
  lean a little lost one number and lean a little less. `static_objects` and `terminals` have the same fault, which nothing reads.
- Chairs standing outdoors aren't known to the zone. Whoever sat down on one was turned the way he had come from; he keeps the
  way he looked now, and the client turns him first.
- Every terminal was marked as somebody to talk to (options 0x108, now 0x100), so that a client offered "Converse" before "Use".

Tested on a server of its own: sitting down outdoors. Not tested: chairs in buildings, the original client.

### 107. The food and chemical tool made slitherhorns — fixed, to test in play

And every other general item: instruments, camps, traps, camouflage kits. Its kinds had 4096 among them. The notes
of Publish 9 (29 June 2004) leave what no other tool is for to the weapon, droid and general item tool, and a medic's
guide of the time (Tale's) says of this one: "can only produce medicines and food". **Migration 165**, for new tools and those in the world. The food
factory never had it.

### 108. Medics' skill healed nothing more, a corpse could be healed, wounds were treated anywhere — fixed, to test in play

`docs/MEDICINE.md` has the rules now, `data/script/medicine/rules.cs` the numbers.

- **Skill below 100 added nothing** to stimpacks, Tend Damage and Quick Heal (the rest of #25). Every point counts: a stimpack of 150
  heals 158, 225 and 300 with 5, 50 and 100 injury treatment. Quick Heal isn't lowered by battle fatigue any more.
- **The pack one clicks** is the one that is used; the command takes the strongest one the healer can use, where it took the first
  and gave up if that was too difficult. Wound packs ask for Medicine Use, they compared it with wound treatment. A pack without a
  number of uses never ran out.
- **`/tendWound` and `/healWound`** take the worst wound if none is named. `self` and first names work with all commands.
- **A corpse** could be healed, and a stimpack be used by who lay there incapacitated or dead.
- **Nothing is paid for nothing:** Tend Wound and Heal Wound took the wound away before they looked whether there was mind for it.
- **Wounds** are treated in hospitals, camps and players' buildings only, with a rating for each.
- **The wait after a wound** was 1 s for a master doctor instead of 6. First Aid had no wait. The combat queue was held up for 5 or 7 s
  even when the healer was ready sooner, and after a heal that was refused.
- **In a fight nobody was ever ready again:** as long as commands were waiting or somebody shot by himself, nothing that his controller had to do
  later was done (`ObjectController::process`).
- **Who is incapacitated** gets up at once when medicine has filled all three pools. The timer of that time doesn't end the next one too soon.
- **Sight:** nobody is healed through walls and hills, or from inside a building to outside.
- **A heal that waits in the queue** is for whom it was given, not for whoever is targeted when its turn comes.
- **A challenge without an answer** kept the challenger from healing the one he had challenged. Now it takes a duel both agreed to.
- Two texts never showed (great battle fatigue, a strength wound healed by somebody else), and the effect of a heal in a building
  was played somewhere else, for the patient only.

Tested with scripted players on a server of its own: the same stimpack with 5, 50 and 100 injury treatment; two different stimpacks, the second
one clicked, its last use, one too difficult; `self`, a name, nobody targeted, too far away; a corpse, by target and by name; battle fatigue 800;
not enough mind; wounds in a hospital, a house, a cantina, in the wild, and in three kinds of camps and just outside of them; the waits, with and without
Havla; four heals in the queue, and healing in a fight; first aid; an incapacitated player woken and felled again before the first time was over, who
then lay there for all of the second (34 s); from a house to outside and from room to room; a rebel and an imperial; two heals for one player in the queue
and then one for another; a challenge, before and after the answer. Not tested: the original client,
medicine in a trade window, the other three camps.

### 109. What healers couldn't do — see #292 and #293

Still open: weapons don't poison, infect or burn by themselves unless they were looted so, and player cities add nothing to a healer's place.

### 110. Crafted medicine had the values of its kind — it has its own now, to test in play

Whatever a medic put into a stimpack, everyone was the same: crafting wrote `power`, `charges` and `skillmodmin`, healing read
`examine_heal_damage_health` and so on, which kept the template's values. `docs/MEDICINE.md`, "Crafting", has what is called what.

- **Quality, experiments and components count**, and the examine window shows it already while one works on it. A component's
  power, charges, range, area, potency and duration are added once for each slot.
- **Better work asks for less skill**, not for more.
- **Thrown medicine** asks for Combat Medicine Use, had none of its values, and says now what it does; so do cures, enhancements, poisons and diseases.
- **Migration 183**, together with the ZoneServer:
  - Six schematics without slots or values can be made, and are taught (client's `skills.iff`): Cure Disease A and its area pack, Enhance
    Health and Action B, Wound Health and Action C. They take the values of their sisters.
  - Ranged Stimpack D healed nothing. Cure Disease is as strong as Cure Poison. The area poisons A have an area, an area disease its
    time, Enhance Quickness D no longer lasts two minutes.
  - Eighteen schematics asked for a grenade's part, a second liquid suspension or a dispersal mechanism where a Chemical Release Duration Mechanism belongs.
  - Medicine and components that are given have values. Constitution wound pack B asked for 35 Medicine Use, its sisters for 5.
  - Crafted medicine in the world keeps its values; where a kind had none (thrown, cures, enhancements), what it was crafted with is moved over.

An older ZoneServer runs with the migration, this one without it: crafted medicine is right then, too, only the gaps in the data stay.

Tested with scripted players on a server of its own: stimpacks A, B and C out of poor and better resources with components, nine experiments each,
the same numbers while working on them, when made and in the database (a B with 60 from its components: 170 before the experiments, 190 after; a C
asks for 31, then for 28); a B from a factory, out of its crate; twenty more kinds assembled, among them the six new ones. What they ask for agrees with what
players had noted (Enhance Health B 66 and D 92, Ranged Stimpack D 74, resuscitation kit 52). The migration twice, with crafted, given and old medicine in the
world, and the ZoneServer without it. Not tested: the original client; the Fire Blanket and the packs against poison C (no ingredients at hand).

### 111. Ranged and area stimpacks did nothing, nor did Heal Mind — new, to test in play

`docs/MEDICINE.md`, "Thrown medicine"; the numbers in `data/script/medicine/rules.cs`.

- **`/healDamage`** takes a ranged stimpack for who is further away than 6 m, up to 64 m with a combat medic's healing range. "Use" throws the one that is
  clicked. Combat medic effectiveness makes it more, the ranged injury treatment speed the wait shorter.
- **An area stimpack** heals everybody around the patient whom the healer could heal one by one, for one use.
- **`/healMind`** heals somebody else's mind: 1200 for a master, for 430 mind, 9 battle fatigue and 40 wounds each of mind, focus and willpower, more with battle
  fatigue. It also gets up who was brought down by a hit to the head. Never oneself. Who has just the 430 mind pays the wounds, too: at first they
  found no room in the pool the price had just emptied.

Tested with scripted players: a novice at 20 m (105 of a pack of 100, ready after 9.7 s, up from her knees), 22.5 m refused, the small one near by,
one too difficult; a master's area stimpack on two, 8 and 13.5 m from the patient, with the healer in it, one use each time, less for whoever has
500 battle fatigue, nothing for her opponent in a duel nor for an imperial from a rebel; not out of a house, nor by an area one in it; who was shot down 25 m away
is up again. Heal Mind: nobody targeted, herself by target, `self` and name, 9 m, 1200 for 430 mind, 80 wounds each and 9 fatigue with 100 battle fatigue,
4 s, nothing to heal, too little mind, not learned; 40 wounds with 445 mind; who was brought down by his mind is up again. Not tested: the original client (the throw is its
animation `throw`), a dizzy healer on his knees.

### 112. Only bleeding and fire hurt over time, and every logout cured them — one system for all four now, to test in play

`docs/MEDICINE.md`, "Damage over time", has the rules and what each rests on.

- **Bleeding, fire, poison and disease** are one thing with four kinds, on players and creatures, on whichever pool the cause names (a disease on any of
  the nine stats). `gLastingManager->inflict` is for whoever causes one: a weapon, a pack, a creature's attack (#113).
- **Bleeding and fire from combat moves** have the numbers they had. New: incapacitation doesn't end them any more, only treatment, time and
  death do (and water a fire), and the wounds they leave stop one point short of what the pool has without buffs. They go in however little the tick has
  left: at first the strongest fire or disease, which empties the pool, left none.
- **Logging out cures nothing:** migration 184 (`character_lasting`), together with the ZoneServer. Time stands still for it meanwhile.
- **`/extinguishFire`**, and "Use" on a fire blanket: 200 mind, a use, the blanket's power and the doctor's wound treatment off the fire; on oneself, a target,
  or by name. It did nothing.
- **First Aid** on somebody else says what the client's half sentences were made for, "You apply first aid to Mira."; the patient reads who treats him.
- **The client's effects** for all four play when it starts and with every tick.

An older ZoneServer runs with the migration, this one without it: then a logout cures, as before.

Tested with scripted players on a server of its own; what causes poison, disease and a weapon's fire was a command made for the test, which isn't in the code:

- Poison of 50 from two sources: 100 every 10 s, three times, then over; a weaker one of the same source does nothing. Diseases on strength, willpower
  and health at once: 90, 60 and 120 wounds in three ticks, a little more as their 20 battle fatigue grew. A second, stronger fire of the same attacker takes the
  place of the first. A tick of 5000 leaves a point, and he stands. States, texts and effects for him and for others.
- A disease of 900 a tick on 1100 health: 900 wounds at the first, 1099 after the second. A fire of 1474 on 600 mind: 29, 58, 88 wounds, and he stands.
- Fire blankets: 900 a tick, 300 left, then out; oneself, too difficult, too far, nobody burning, the wait. A lake.
- Out for a minute with poison, disease and fire: they go on at the same tick. A lost connection for 12 s. Dustcrepe on two at once.
- Knocked out: it ticks on, First Aid helps, up again still ill; dead: all gone, also after the next login.
- Two players' Health Shots bleed the same target side by side; after the duel it goes on, and only then his opponent may treat him.
- Torso Shot by a combat move: numbers as before.
- Creatures: poison, disease and fire on their three pools, one point left. A poison that did three quarters of a captain's health brought 3908 of 4006
  experience and the loot to who had poisoned him, not to who shot him.
- The migration twice; the ZoneServer without it.

Not tested: the original client, travelling to another planet with it, a real hour of disease, droids.

### 113. No creature poisoned or infected anybody, and nothing helped against it — new, to test in play

`docs/MEDICINE.md`, "Against poison and disease", and `docs/COMBAT.md`, "Creatures' special attacks".

- **31 kinds of creature** poison (20) or infect (11), which was in their data and never happened. 60 to 110 of health every 20 s for two minutes, or a
  point of damage and a wound every 40 s for an hour. Poisons of several creatures add up, one from each. No migration is needed.
- **Resisting:** a doctor's pack, Cho-Nor-Hoola and the client's skill mods for it (which nothing gave until #166), each by itself. Who resists and who is resisted read it.
  Pack C also absorbs a part of each tick. Cho-Nor-Hoola was refused until now.
- **`/curePoison`, `/cureDisease`** and "Use" on the packs: 140 mind, a use; the single ones with the doctor's wound treatment, the area ones for everybody around him.
- **`/healEnhance`** with the packs against poison and disease, in a hospital, a house or a camp: first what is missing, then what is better. The six stats
  are still to come (#109).
- **Menus:** "Use on Self" and "Use on Other" on medicine; First Aid, Cure Poison and Cure Disease on whoever needs them. The entries that the server adds to a player's
  menu (Teach, Watch...) had the number of the client's last one.

Tested with scripted players on a server of its own:

- Six creatures of level 18 around a player: six poisons of 110 at once, renewed when they poison again; mixed with others 110 and 60 side by side. Six with a
  disease: one on each pool, a wound and a point every 40 s.
- What takes hold, 200 to 300 tries each: 97% without anything, 52% with a pack as strong as the potency (50 expected), 94% of a disease with a pack against poison, 82% with
  Cho-Nor-Hoola of 20.
- A quarter of 400 absorbed: 300. A cure of 460 ends a poison of 613 then. A weapon's fire of 100 with Trimpian of 30: 70.
- Cures by command, by the patient's menu, "on self", "on other", nobody targeted; the wait, 140 mind, experience; not poisoned, too difficult, too far; an area cure with somebody
  too far, an opponent in a duel, nobody ill.
- Packs: not in the street; poison, disease, then renewed; after the next login; a weaker one refused, a stronger one in its place; oneself.

Not tested: the original client, camps and houses for the packs (the place is asked as for wounds), pets, a real hour.
