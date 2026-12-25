# Junk dealers and loot kits

Buyers of loot in most NPC cities, and the kits they hand out. All of it is
data, written by `tools/reference/junk_dealers_sql.py` as migration 127;
`JunkManager` (the goods, the sale, the kits) and `JunkDealer` (the NPC,
family 12) run it.

## What the sources say

- The 2004 guide lists a "Junk Dealer", level 4, "anywhere" (p. 196).
- The client (Publish 14) has their conversations
  (`string/en/conversation/junk_*`), the sale window's texts
  (`loot_dealer`), the kits (`object/tangible/loot/collectible/kits`,
  `loot_kit`) and a map category.
- The swganh wiki's "Junk Dealers (Game Mechanics)", its page for each planet
  and "Loot Kits (Game Mechanics)" with a page for each kit give the places,
  what each kind buys, and the kits' parts.

## The dealers

109 of them (`junk_dealers`, `persistent_npcs`), at the wiki's places. The
base data had eight of the named ones there as bystanders; they became
dealers. 21 of the others stand indoors: the wiki gives places in the world,
and the client's floors say which room each is in (most in the same corner of
a combat guild hall):

| Kind | Buys |
|---|---|
| general | odds and ends, kit parts, what the kits make, looted stims; hands out the loot kits |
| arms | looted weapons |
| finery | looted clothes, jewellery and armour |
| the named ones | Nado (Watto's): odds and ends. Sneg (Lucky Despot): weapons, odds and ends. Ollobo (Jabba's palace): weapons, finery. Reggi (Nym's), Lila (Moenia): weapons. Sheani (Lake Retreat): finery. Nathan (Mos Taike): Jawa things. Quich (Dantooine): Jedi artifacts. Malik (Bela Vistal): CorSec things. Dender (Theed, Narmle): Gungan relics |

They buy only what was looted: made and issued weapons and clothes are not
offered (a looted item has the internal attribute `looted`, set when it is
taken from a corpse). Only the inventory itself counts, not its bags, and
nothing that is worn; the wiki says so of the original too. The selling
answer shows only to somebody who has something for that dealer.
They pay by the kind of a thing, however good it is (docs/LOOT.md, "How good a
thing is"): "Sell All" keeps whatever is better than ordinary, one by one it
can be sold. Nobody takes attachments.

## The loot kits

The general dealer gives one of five (orange rug, blue rug, sculpture,
table, gong), one at a time. Each takes ten parts, dragged onto it in the
inventory; examining it shows which are in. The last one turns it into what
it makes. The smaller looted kits (datapad housing, empty datapad, datadisk
repair kit, viewscreen and picture printers, fireworks packager) work the
same way with one to five parts. `loot_kit_parts`, `loot_kit_results`.

## Reconstructed, to tune

- Every price (`junk_items.price`): the wiki has none and suggests about 175
  credits for the best weapon. Only what the five dealers' kits make is known: 1,000 (patch notes of
  Publish 9, June 2004; 500 until migration 196).
- Which ordinary dealer is of which kind: no longer known (the wiki). They
  take turns in each city.
- The drops (`docs/LOOT.md`): kit parts, weapons, clothes and armour by the level of the humanoid, junk by
  his group, CorSec things from CorSec, Jedi artifacts from Dantooine's Force cultists and Dantari.
- The order of the lines in the conversations, the Theed Dender's
  exact spot, and the ordinary dealers' looks and facing.

## Not yet

- The four Jawa traders (north-west of Mos Espa), who need the Smuggler's
  language comprehension.
- Gardo Valdell: the wiki names him, but not where he stood, and the client
  has no conversation for him.
- The kits should not be tradeable.
