# Public testing

Thank you for helping test. This server recreates Star Wars Galaxies as it
was at Publish 14.1 (March 2005), the last publish before the Combat
Upgrade. It is a work in progress: things will be missing or wrong, and
finding them is the point. Official news and the bug threads are on the
forum; this page says what to try and how to report it.

## Connecting

You need a Publish 14 client (the last pre-CU client). Point its
`login.cfg` at the test server:

```
[ClientGame]
loginServerAddress0=<server address, from the forum>
loginServerPort0=44990
```

Accounts are given out on the forum (or made on the portal, when it is
open). The test server may be wiped or restarted at any time; nothing you
build or earn is kept for the real launch.

## The frog

Every test character can use the character builder terminal (the "frog")
to skip the grind: experience, professions, credits, items, buffs,
resources. Its first menu, **Currently testing**, holds what the current
test pass needs, including Rebel and Imperial faction standing.

**Manage Ships** makes a master pilot of any side (one flies for one side: the
others' pilots' skills go), and has all their ships, up to eight. They come with
parts in every place, loaded launchers and enough power, and stand at the
nearest starport; the starship terminal there launches them. Parts of ten
levels, missiles, chaff, repair kits, a flight computer and empty memory chips
are in the same menu.

Please use it: a report about a Master Rifleman's special attack is worth
more than a fortnight's grinding to get there.

## For staff (CSR accounts)

A CSR account's characters show GOD MODE: `/setGodMode 0` turns it off
(you then take damage and NPCs attack you as anyone else), `/setGodMode 1`
on again, and `/setGodMode` alone says the current level. In god mode you
take no damage and NPCs leave you alone unless you attack them. The admin
commands (`/kill` ...) need the account's in-game CSR flag (the portal's
CSR setting, not its staff permissions), a fresh login, and the client's
admin switch in its `.cfg` (`[ClientGame] 0fd345d9=true`, which also shows
object IDs in names): without it the client answers "No such mood or chat
type" to every admin command.

## What to test

The headline items for this pass. Each comes with what should happen; if
something else happens, that is a report.

### The civil war

The full rules are in `docs/FACTIONS.md`.

- **Joining:** you need 200 standing with a side (the frog gives it), then
  talk to one of its recruiters. Below 200 they turn you away.
- **Declaring:** at your recruiter, declare. Type YES in the box. You
  become Special Forces after 5 minutes. Going back to covert is the same,
  with 30 seconds.
- **Who attacks whom:**
  - The other side's NPCs attack a covert or overt member on sight.
  - Two players can fight only if both are Special Forces on opposing
    sides, or in a duel.
  - A medic can't heal a member of the other side.
- **Standing:** killing the other side's NPCs gives you standing with
  your side, shared by damage done. It also takes half as much again from
  the side you killed. Your standing has a cap that rises with your rank.
- **Promotions:** for Special Forces only, bought from your recruiter with
  standing.
- **Cloning** puts a member on leave. **Resigning** at a recruiter makes
  you neutral again.
- `/gcwStatus` tells you where to find the war's status.
- **A battle to visit:** the Imperial vs Gungan battle on Naboo, at
  4825, -3820.

### Creatures and the world

- **Lairs:** they should never sit in water. Creatures shouldn't wade into
  lakes or swamps on their own; one chasing you may follow. A destroyed
  lair comes back after a few minutes, not straight away.
- **Behaviour:** creatures wander, pack animals help each other, and
  aggressive ones attack on sight.
- **Attack sounds:** a creature plays its own attack and you hear it
  (a womp rat's bite). Tell us any creature that attacks in silence (the
  krayt dragon is known).
- **Line of sight:** a creature or NPC can't hit you while a hill, a dune,
  a building or a city's walls, pillars and archways are between you; it
  comes on until it can see you. Archways and doorways can be shot through.
  The same for you: "You cannot see your target." If you get that with the
  target in plain view, tell us where you both stood (`/loc`) and what it was.
- **Weapon certificates (new):** with a weapon you haven't learned to use you do next to no
  damage and have no specials; examining it says "Certified: No". Tell us any weapon that says so
  although your skills should cover it, or that nobody can learn.
- **Death costs something (new):** after your three free deaths, clothes, armour and tools lose 5% of their
  condition when you are cloned, and only 1% if you insured them at a cloning facility (100 credits each, new after
  every death). Killed by the other side of the civil war, insured things lose nothing; in a duel nothing does. A window
  lists what it was. Store your clone data at a terminal to be spared the 100 wounds. Tell us
  anything that loses condition and shouldn't.
- **Pathfinding (new):** a creature or NPC chasing you goes round buildings
  and walls, out of recesses and courtyards, rather than through them. It
  follows you into a building by its door, room to room over the floor
  (round the bar, the booths and the walls) and out again. One that loses
  you beyond its leash gives up after a few seconds and walks home, out by
  the door if it is indoors. Report one that walks through a wall, gets
  stuck, or shoots you through one: where you both were (`/loc`), the
  building or wall, and what it did.
- **City life (new):** astromech, power and repair droids wander about near
  their spots, indoors and out. The old marching troopers round Bestine are
  gone.

### Corpses and loot

- **Looting:** killed NPCs carry credits, more the stronger they were, and
  sometimes items, each group its own (Tuskens rifles and robes, Kobola
  firework parts); animals carry no credits, but krayt dragons rarer things.
  What other NPCs have killed has nothing. Open the corpse
  and drag an item into your inventory, or use Loot All.
- **Skill mods:** some looted weapons, armor, clothes and jewelry raise a
  skill while you wear or hold them, at most 25 for each skill in all.
  Examine shows them, your skill window counts them.
- **Attachments:** rare finds. Drag one onto a crafted piece of clothing or
  armor with a free socket ("Sockets available" when you examine it): its best
  skill mod stays on the piece, the attachment is gone. Tailors and
  armorsmiths with 70 or more in their assembly skill make pieces with sockets.
- **Stims:** injections that some NPCs carry, for a weapon or for Mask Scent.
  Use one: 10 more in that skill for 5 minutes, five uses. Each fills half
  of your drink bar, and only one for the same skill works at a time.
- **Harvesting:** only a creature with meat, hide or bone offers Harvest,
  and each scout who may loot it does it once. With another scout nearby in
  your group there is more, with a ranger more still. How much goes by the
  creature's level, your skill and the place.
- **A looted corpse** goes away soon after it's empty.

### Scouts and rangers (new)

- **Mask your scent** (`/maskscent`, from Exploration II): aggressive animals
  leave you alone, or notice you and attack. Lying down and slow is better
  than running, and higher levels notice more. Each one you pass brings
  experience. Tell us an animal's level and your skill if they never or always
  notice you.
- **Conceal** (`/conceal`, rangers): the same against people too, with a
  camouflage kit for the planet; on somebody you have targeted as well.
- **Track** (`/areatrack`, rangers): what is around you, with direction and
  distance as you learn more. Stand still for it.
- **Rescue** (`/rescue`, rangers): target a friend whom creatures fight and
  who isn't attacking them; they turn on you, if it works.
- **Traps:** target an animal and use the trap, up to 50 m. Watch what is over
  its head: a net holds it, a dart slows it down, a noise maker stuns it.
  Not for people. Ones above your skill's reach never fall for it.
- **Foraging** (`/forage`) finds something again: four times in one place, then
  go on 20 metres.
- **Examining a creature** tells a scout more with each box, others only its
  armour.

### Camps

- **What they do (new):** in a camp you recover faster, and after every five
  minutes some wounds are gone; medics and entertainers can treat you there. It
  brings its owner experience when it ends: for each visitor and all that is
  healed. It ends when he fights, stays away too long, takes it down or after 55
  minutes; "Abandoned Camp" can be taken over at its panel.
- **The basic and improved camps** should look as they did: a fire among
  the camp's pieces, chairs you can sit in (you sit in the chair, facing
  the fire), and a control panel by the tent with Status (and Disband for
  its owner).
- **The larger camps** (the Ranger kits) have their tents and furniture,
  but where their fire, chairs and panel stood is our best guess. If you
  remember them, stand where a piece should be, `/loc`, and post it with a
  screenshot: that is how the basic camp was put right.

### The bazaar

- **Auctions (new).** Put something up with "Auction" and let others bid. Your
  limit (the proxy bid) leaves your credits at once and comes back to your
  bank when somebody outbids you. When the time is over the winner finds the
  thing under Available Items and the seller has the price; both get a mail.
  Bids made before this update don't count any more: bid again.
- **Count your credits** before and after, cash and bank together. Any
  difference that a bid, a win or a mail doesn't explain is worth a report.
- **Armor in colours (new).** An armorsmith chooses them in the last step of
  crafting, more of them with more skill. Tell us if a piece looks different
  on you, after a login or out of a factory's crate, or if a part has the
  wrong colours to choose from.

### Entertainers and gatherers

- **A musician hears their own music** while playing, as do listeners.
- **Sampling** at low concentration sometimes gives nothing; tell us if it
  feels wrong against how live was. Sampling into a full container fills
  it to the brim.

### Combat

- **Incapacitation (new):** how long you lie depends on how much the last hit
  did too much, 3 to 50 s. The third time in 10 minutes kills.
- **Bleeding and fire (new):** Health, Action and Mind Shot, Bleeding Shot and a few
  melee and saber moves bleed every 20 s, Torso Shot and the flamethrower's
  specials burn every 10 s. Neither kills. Swimming and a doctor's fire blanket put a fire out, First Aid treats
  bleeding. Being knocked out or logging out doesn't end them, only death does.
  Tell us if one feels far too strong or too weak.
- **Area and cone specials** hit everything in their reach.
- **Combat ends** when your last opponent dies; you shouldn't need
  `/peace`.

### The theater managers

- **The dancers' and musicians' quest in the guild theaters** (`docs/CROWD_PLEASER.md`) keeps its progress in
  another way since December 2026. Nothing should be different: where you were, whom you have entertained, how long
  you have to wait. Tell us if a manager has forgotten something, or if a pay or a scroll is missing or came twice.

### Jabba's palace

- **27 jobs in Jabba's palace** on Tatooine (`docs/JABBA.md`), one giver after the other. Begin with Reelo Baruk in the entrance hall. It takes a
  few hours and a fighter who can beat a single enemy with 10,000 health.
- **Three of them are escorts.** Whoever you fetch walks where you walked. Go round rocks and through buildings, stop, run, fight, get on a
  speeder and come back for him, log out on the way. Tell us where he stood still, went through a wall, sank into the ground or got in your way.
- **In a group** those who have the same job and are near have done it, too.
- **The schematics** that Porcellus, Bib Fortuna and G-5PO give can be learned now: see below.
- **8-LOM**, outside by the door, lets you begin anew.
- Tell us if a pay or a thing is missing or came twice, if somebody isn't where the waypoint is, and what you remember differently.

### The Rebels' hideout and the Emperor's Retreat

- **48 jobs for Rebels, 38 for Imperials** (`docs/FACTION_PARKS.md`). You have to be a member of the side and not on leave: talk to a recruiter first. Rebels begin with C-3PO in the
  hideout on Corellia (-6508 5985) and go on to Lok, Dantooine and Yavin IV, Imperials with Kaja Or'Zee on Naboo (2407 -3945).
- The enemies are soldiers, most of them stormtroopers with 8000 health for the Rebels: bring somebody.
- **Doors** open as you go. Tell us where you could go too early, or not when it was time.
- **What you get** should be useful: put it on, use it, learn it, and tell us what doesn't do what it says, or what you remember differently.
- **Prisoners** come along when you talk to them, best after their guards are dead.
- Falton Molard and Wurson Harro let you begin anew.
- **Faction armor and uniforms** (`docs/FACTIONS.md`, "What only members may wear") can only be put on by members of that side, the pilots' suits and the reinforced armor only by Special Forces. When you
  are that no more, they go into your inventory. Tell us if anything is missing then.

### Hero of Tatooine

- **The hermit in the Squill Cave** (10 -218 on Tatooine) and the four marks (`docs/HERO_OF_TATOOINE.md`). Bring friends: the caves are full. The marks can be earned in any
  order, and before you have seen him.
- **Farmer, bounty hunter, boar and pirates** are at one place at a time and somewhere else after an hour or so. Tell us how long you had to look, and where you found them:
  should they come more often?
- **The Sennex' cave:** did the wall stand in the way before the bang, and was the way free afterwards? Did the farmer's wife and daughter come along to the
  exit, or did you lose them without having run?
- **In the rancher's house** help the pirates once and the wife once. Did you see the husband and the troopers?
- **The ring:** die with it on your finger and choose Restore Life in its menu. Can you do it in your client while you are dead?
- **The blue sign** over people with a quest: do you see it, and is it missing over somebody?
- Tell us if a mark, a badge or the ring is missing or came twice.

### Schematics and weapon parts

- **Learn Schematic** (`docs/SCHEMATICS.md`): schematics are found on many groups, about one in a hundred, and given by Jabba's people. Examined, each says which skill it takes
  and how many uses it has. A use goes when you assemble, not on a critical failure. Tell us if a count is wrong, if one disappeared or came back, or if it isn't in your tool.
- **Tailors need looted parts** for the aprons, the belt and the leotard: heavy duty leather, heavy duty clasps, crystalline clothing treatment. Are there too few of them, or too many?
- **A weapon's parts count now:** a better barrel, scope, stock, core or power handler makes a better weapon. Compare, and tell us if a weapon comes out far too strong.
- **Weaponsmiths:** do your power handlers, scopes and pistol barrels go into every blaster that asks for one?

### Anything else

Play your profession and report what's wrong: crafting, entertaining,
scouting, medicine, missions, travel. `docs/KNOWN_ISSUES.md` lists what is
already known, so check there first.

## Reporting a bug

Post on the forum's bug board, one report per problem, with:

1. **What happened**, and **what you expected** (the guide's word, or how
   you remember live, is welcome).
2. **Where:** the planet and your position. Type `/loc`, or read it under
   the radar.
3. **When:** the time, so the server's logs can be matched.
4. **The build:** the "Running build ..." line in your chat window when you
   log in.
5. A screenshot if it shows the problem. A short video helps for movement
   or combat.
6. Whether it happens again: what you did, step by step.

A crash or a disconnect is always worth reporting, even with nothing else
to go on: the time is enough to find it in the logs.
