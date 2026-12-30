# Merchants and their vendors

Vendors, terminals and droids first, have been there since KNOWN_ISSUES #102 to #106; people, advertising, offers, experience, access fees, shop signs and lower upkeep since Dec 2026 (#302). Sources: "DocSavag's Guide to
the Merchant Profession", official forums, 16 September 2004 (*the guide* below), the swganh wiki ("Ad Barking (Game Mechanics)", "Access Fees (Ability)"), the update notes of 24 March 2005 (vendor search) and the client's texts.
*Reconstructed* means it follows from sources that don't say it outright, *ours* that none says anything. The bazaar terminals are in `BAZAAR.md`.

## The profession, box by box

| | |
|---|---|
| Business I (Artisan) | access fees |
| Business II | premium sales at the bazaar |
| Business III, IV | the first vendors: bulky terminal, bartender droid |
| Novice Merchant | the standard terminal; somebody of the players' races, whoever comes |
| Management I to IV | 1, 1, 2 and 2 more vendors, 500 more things each; shop sign 1 to 4 |
| Hiring I | small terminal, power droid; a person of a race and sex one chooses: Bothan, Human, Mon Calamari, Rodian, Trandoshan, Twi'lek, Wookiee, Zabrak |
| Hiring II | Treadwell droid; Aqualish, Bith, Devaronian, Gran, Ishi Tib, Ithorian, Nikto, Quarren, Sullustan, Weequay |
| Hiring III | fancy terminal |
| Hiring IV | slim terminal, surgical droid; clothes for the people |
| Efficiency I, III | 20 % and 40 % less for listing at the bazaar |
| Efficiency II | 20 % less upkeep for vendors |
| Efficiency IV | 20 % less upkeep for structures; merchant tents |
| Advertising I, II | the people call out phrases, or words of one's own |
| Advertising III, IV | the planetary map; 20 % less for it, barker droids |
| Master Merchant | protocol droid, 40 % less upkeep for vendors, 2 more vendors, 1,000 more things |

## Vendors that are people

- **Looks:** size, colours and hair as a new character could have them, shirt, trousers (or a skirt for a woman) and shoes, all by chance ("The race, gender and appearance of the vendor will be random"). Peoples that aren't
  players' keep the client's colours. Which clothes: ours.
- **Clothes** (Hiring IV): dragged onto the vendor, or by "Customize Uniform" in his menu, which lists what of the inventory he could wear. He puts it on, what was in the same place is gone, and nothing can be had back. Wookiees and Ithorians
  wear only what was made for them.
- **For the clients they are creatures,** in the inventory, too. For the server each is an item like the other vendors (`Vendor::shownAs`), so everything about placing, selling and removing is the same.
- **Calling out** ("ad barking"): animation, mood and phrase in three windows, a fourth for own words (128 letters, no word of `name_profane`). When somebody comes within 8 m, not who is there already, the vendor turns to him, moves and speaks; then not
  again for 75 seconds. The owner sees it at once when he has chosen. 13 phrases, all the client's; there were 11 animations and 18 moods, which ones is ours (`vendor_barks`).

## Advertising

- **The planetary map:** twelve categories below "Vendor". 6 credits an hour more, 4 with Advertising IV. Once a day at most; off it at any time. Another name takes it off the map. A vendor with nothing for sale isn't shown and still pays.
- **The search:** every bazaar terminal lists what is for sale at vendors, in the city, on the planet or everywhere, unless the owner turns "Vendor Search" off; on for new vendors. With the sales tax of its city and the entrance fee of its house. It can be
  bought there and waits at the vendor (reconstructed: the update notes only speak of listing; the buyer's mail has the vendor's waypoint. `vendor_buy_far` = 0 turns it off).

## Offers

Whoever isn't its owner can put something up at a vendor for the owner to buy. It waits there for 7 days. The owner, if he is on, gets a message; under "Offers" he buys it, and it goes into his stockroom, or rejects it. What was rejected, taken back or not bought waits
at the vendor for 7 days for who offered it, who gets a mail unless he took it back himself. No sales tax (ours). They count to the 25 listings a player has at the bazaar.

## Experience

150 an hour for each vendor that stands, whether its owner is there or not; 50 when somebody looks at its goods, 50 when somebody pays an access fee, each player at most once in ten minutes. It comes within half a minute, or with the next login.

## Access fees

With Business I, for public houses one owns or administers: 1 to 50,000 credits for 15 minutes to 2 days. Whoever enters stands outside again and is asked; who pays can go in and out until his time is over, then he is put out. Free for the owner and who is on
the admin, vendor or entry list. The owner has the credits in his bank. The next fee can only be set when the time of those who paid last could be over (reconstructed). A house that becomes private or changes hands has none.

## Shop signs, tents, upkeep

- **"Change Sign"** at the terminal of a house with a sign: the house's own or one of the client's four.
- **Merchant tents** need Efficiency IV, are always public and have room as `structure_type_data` says. Only the first of the client's three colours has data.
- **Efficiency IV:** who pays last into a structure decides what it costs: a merchant with it 20 % less an hour, anybody else the whole. City taxes are taken from the lower price.

## In the database

Migration 366: `vendor_designs` (people from id 100 on), `vendor_barks`, `vendor_map_categories`, `merchant_visits`, `structure_fees`, `structure_access`, `structure_signs`, `structure_rebates`; the columns of `vendors` for all this were there. Numbers are in
`trade_settings`, each with its source, read at a start. `sf_VendorFee` is what a vendor costs, `sf_VendorOffer` an offer (a listing of type 4), `sf_VendorMap`, `sf_VendorWear`, `sf_AccessPay`, `sf_MerchantVisit`.

## What a client needs

- **Vendors that are people** come as creatures (`object/mobile/vendor/shared_<race>_<sex>.iff`) with CREO baselines 3 and 6, also in the inventory; what they wear is in the equipment list. "Use Vendor" as at the others.
- **Menu of one's vendor,** below 69 "Vendor Control": 70 status, 73 pay, 74 withdraw, 71 rename, 75 map, 76 barking, 77 search, 224 uniform, 72 remove. At the house's terminal: 75 access fee, 74 change sign.
- **Searches** (`AuctionQueryHeadersMessage`): 6 offers (the owner's), 9 offers to the vendor (one's own). Offering is the same message as selling. Buying an offer is a bid on it, rejecting it is withdrawing it.

## Open

- Gardens' and tents' other shapes, "vendor_status_unaccessed" and other mails about a vendor that nobody visits.
- `%TT` in own advertisements: it never worked in the game either.
