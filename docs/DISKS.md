# Encoded disks, messages in pieces, and treasure maps

NPCs carry data disks that are good for something. `data/script/games/disks.cs` and `treasure.cs` do the work; migration 412, written by `tools/reference/disks_sql.py` (edit that, not the migration), has the things, who carries them, and the tables.

Sources: the swganh wiki's "Message fragments (Game Mechanics)" and "Treasure map (Game Mechanics)", written down from the live game; a player's count of what was in 166 locked containers ("Slicing 4 (Source)", February 2005); every text is the
client's (`encoded_disk/message_fragment`, `treasure_map/treasure_map`).

## Encoded disks and fragments

- **An encoded disk** is decoded from its menu and turns into a treasure map or a fragment of a message, one as likely as the other (of four that the player decoded two were maps).
- **Fragments:** Rebel Transmission and Imperial Plans in four parts, Rebel Orders in three. "Assemble" in the menu of any of them shows what it says; with all parts in the inventory, or in a bag in it, they become one whole message.
- **A whole message** is dropped on a recruiter, of whichever side: both have an answer to each, and pay 300 to 1,000 credits.
- Junk dealers give 25 for a fragment.
- Each part is marked with its number: `item_type_names` has the names of kinds for which the client's own isn't enough. Whatever makes a thing (`sf_DefaultItemCreate`) looks there.

Not there: the encoded transmissions of both sides ("Project Dead Eye"). They belong to Cries of Alderaan.

## Treasure maps

1. **Read** it: one of three texts, two of pirates and one of a bounty hunter. "Store Waypoint" puts the place into the datapad. It can be on any planet.
2. On that planet, within 60 m of the waypoint, **Search Area** finds the exact place after five seconds, 20 to 50 m further, and moves the waypoint there. A drum is there to be dug out.
3. Whoever comes within 30 m of it, the finder or somebody of his group, wakes its **guards:** the first mate of some pirates or their captain with three of his men, or a bounty hunter and a friend.
4. When they are dead, **"Extract Treasure"** takes six seconds. The map is used up. Those of the group within 80 m share 500 to 1,500 credits, and the drum is open for five minutes: four to six things, as humanoids of level 20, 25 or 30 have
   them (docs/LOOT.md), for the finder and his group only.

What a map says is decided when it is first read, and stays with it (`treasure_maps`), whoever has it then. Each zone looks for 150 places on its planet where nothing stands and where it is even and dry (`treasure_places`), and a map has one of those
of any planet. Planets whose zone has never run have none.

Our own choice: all numbers above but the 300 to 1,000 credits; who the guards are and how strong (level 12 to 25); what is in the drum. That there are guards, that they have to be dead first, and the drum itself are from the wiki.

## Who has them

| What | Who | |
|---|---|---|
| encoded disk | every humanoid | 1% |
| fragment | every humanoid | 0.5% |
| treasure map | every humanoid | 0.2% |
| treasure map | Nightsister elders, dragoons of the Singing Mountain clan, moisture thieves (wiki) | 5% |
| disks and fragments | locked containers | 7 of 303: as many as the player found |

How often NPCs have them nobody wrote down: our own choice, in `loot_rules`.
