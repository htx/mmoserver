# Spice

What the seventeen spices do, and what comes after. Since Dec 2026 (KNOWN_ISSUES #120, #121). The engine is that of food and
buffs: `docs/FOOD.md`.

## Taking one

A spice is used like food (`Food::_eat`). What it gives and for how long are attributes of the item (migration 180); the
medicine rules (`data/script/medicine/rules.cs`, `Spice`) make of it a buff of the family `spice` with a **downer**.

- **One at a time**, and the downer is part of it: any other is refused until that is over (`spice/spice:sys_already_spiced`), and
  nothing of it is lost.
- It doesn't fill the stomach and adds up with food, doctors' and entertainers' buffs (wiki, Using Spice).
- Instead of "You consume ..." one reads the spice's own words, `spice/spice:<name>_consume`.
- Death ends spice and downer, as every buff: our own choice, no source says anything. So does "Clear all buffs" of the
  character builder.

| Spice | Gives | For | Downer |
|---|---|---|---|
| Grey Gabaki | +500 focus | 500 s | 166 s |
| Scramjet | +300 strength | 700 s | 233 s |
| Shadowpaw | -100 strength, +250 action, +250 quickness | 600 s | 200 s |
| Giggledust | +300 action, +300 quickness, -100 focus | 600 s | 200 s |
| Sweetblossom | +100 health, +600 constitution, -100 action, -100 quickness, -200 focus | 600 s | 200 s |
| Yarrock | +200 mind, +100 focus, +100 willpower | 600 s | 200 s |
| Pyrepenol | +300 strength, -100 quickness, -50 focus | 600 s | 200 s |
| Sedative H4b | +400 health, +300 constitution, -100 mind, -100 focus | 600 s | 200 s |
| Zypolene Droid Lubricant | +250 health, +250 strength, +250 constitution | 600 s | 200 s |
| Crash n' Burn | -200 action, -200 quickness, +400 mind, +200 focus | 600 s | 200 s |
| Gunjack | +500 strength, -200 quickness, -100 focus | 600 s | 200 s |
| Thruster Head | +600 mind, +200 focus | 400 s | 133 s |
| Booster Blue | +400 action, +400 quickness | 600 s | 200 s |
| Muon Gold | +500 mind, +500 focus, +500 willpower | 600 s | 200 s |
| Neutron Pixie | +1000 health, +200 strength, +200 constitution, +500 action, +50 quickness, +50 stamina | 800 s | 266 s |
| Kliknik Fortitude Enhancement (looted) | +500 strength, +100 action, +700 quickness, +100 stamina, +500 focus | 240 s | 240 s |
| Kwi Adrenal Boost (looted) | +100 health, +900 constitution, +100 action, +900 stamina, +100 mind, +900 willpower | 60 s | 180 s |

All of it from the wiki's Using Spice; the downers of the two looted ones are "Unconfirmed" there. The quality of the resources
changes nothing, and there is no line to experiment on: spices "have no experimentation available to them" (wiki, Spice Crafting).

## The downer

"The effect of this is to reduce the stat that was buffed by the same amount that it was increased." It lasts a third of the time the
spice did, counted from the first words (`<name>_downer`) to the last (`<name>_done`): the wiki's log of a Thruster Head has 133 s.

- **Down** for 50 s, but at most a third of the downer: from all it gave to the same below nothing. In that log the first "You
  puke" comes after 43 s, with Muon Gold after 51.
- **Back up** for the rest, evenly, to nothing at the end. What a spice took away comes on top in the downer instead.
- In steps of five seconds (our own choice): `common::AmountInDowner`, `CreatureObject::_moveDowner`.
- **Being sick:** at the lowest point, and then with a chance of 75% another time after 40 to 50 s, and so on ("perhaps 1-4 over a
  random interval"; 42 and 45 s in the log; the chance is reconstructed). It is the social `puke`: the client shows its
  animation and its words, "You puke." and for those around "... pukes.". Nothing is interrupted: no source says so. Who is
  incapacitated or mounted doesn't move.
- **Nobody is incapacitated by it.** The original tried that and "never succeeded to fully remove all instances" (wiki). The
  maxima and what is in the pools never fall below 1 (`common::ChangeMaximum`), and come back whole.
- **Nobody is healed by it** either. Wounds stay, also those a maximum that small has no room for; clients are told only as many
  as fit. What health, action and mind couldn't pay because that last point stays is kept back when they rise again
  (`PoolValues::owed`, saved with the downer): who starts with 60 of 1100 health has 60 afterwards, and what regenerated. Damage
  taken while the spice gave more health is forgiven down to that point, as at the end of any other buff.
- **Time goes on** while the player is away, or on another planet; he comes back to where the downer is by then. The words for what
  happened meanwhile are not said.
- **Smuggler's Delight** makes the downer of the next spice shorter, fall and return alike, by so many percent
  (`reduce_spice_downtime_eff`, 90 at most). It is used up when the spice is taken.

## What the client is told

`spice.<name>.up` with the seconds until the downer (object controller 0x229), then 0x22A for it and `spice.<name>.down` with the
seconds until the end, and 0x22A for that. After a login the one that runs, with its time. In the client's table Yarrock's icon has
Booster Blue's name, and the Kwi's downer is spelled `spice.kwo_boost.down`. Every step of the downer: the new maxima and what is in
them (creature baseline 6), each list in one delta.

## Where it comes from

Smugglers craft fifteen of them, with a generic or a food tool, in the food tab:

| Skill | Spices |
|---|---|
| Novice Smuggler | Grey Gabaki, Scramjet, Shadowpaw |
| Spices I: Naturals | Giggledust, Sweetblossom, Yarrock |
| Spices II: Meds | Pyrepenol, Sedative H4b, Zypolene Droid Lubricant |
| Spices III: Stims | Crash n' Burn, Gunjack, Thruster Head |
| Spices IV: Chems | Booster Blue, Muon Gold, Neutron Pixie |

Gunjack needs a carbosyrup, which an artisan makes (`crafting_artisan_domestic_01`). The two extracts were loot of the Geonosian
lab's kliknik and kwi, which don't exist yet; nothing drops them.

## Sources

The swganh wiki: Using Spice (Game Mechanics), Spice Crafting, Crafting Spice, Thruster Head, Crash n' Burn, Kliknik Fortitude
Enhancement, Kwi Adrenal Boost. The client: `string/en/spice/spice.stf`, `datatables/modifiers/modifiers.iff`, `obj_attr_n`,
`socials.stf` with `datatables/chat/social_types.iff`, the draft schematics.
