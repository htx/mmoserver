# The bazaar

Selling to other players at the terminals in the towns: for a price, or by auction. Since Dec 2026 (KNOWN_ISSUES #86, #89, #90; auctions #170).
Players' vendors use the same listings, but there everything has a price: the client offers no auctions at a vendor (#105). The terminals find what is for sale at vendors, too (#302, `MERCHANT.md`).
Numbers marked *reconstructed* follow from sources that don't say it outright, *ours* is our own choice because none says anything.

## Selling

| | For a price | Auction |
|---|---|---|
| Fee | 20 credits, 100 as a premium sale; less with Efficiency I (16 and 80) and III (12 and 60) | the same |
| Price | up to 20,000 | up to 20,000, for bids too (the client's text) |
| Time | an hour (ours) to 30 days | an hour (ours) to 7 days, 24 hours and 60 minutes: the client's window has a slider for each (swganh wiki) |
| Paid | as he buys | when the time is over |

25 listings a player, with what waits to be fetched. What was sold, won, taken back or not sold waits 30 days at the terminals of that town.

## Auctions

**A bid** has two numbers in the client's window: what he offers now, and the proxy bid, "the limit to which the Auction system will automatically
raise your bid" (the client's help). Without the second one, or with a lower one, the first is the limit.

- **Who would go highest leads.** Of two who would go equally high it is the earlier one (ours).
- **The price** is what he offers, or as much more as it takes to beat the other's limit: one credit (swganh wiki). It never goes above his limit.
- **Who offers less than the other's limit** raises that one's bid and hears "The bid failed. You have been outbid." (the patch notes of 29 June
  2004 brought that notice). His bid stays under My Bids.
- **The first bid** has to be what the seller asks at least, each one after that a credit more than the price.
- **Raising one's own limit** leaves the price as it is and tells nobody.

**Credits** (reconstructed): what he would pay at most is taken when he bids, cash first, then the bank, as for buying. When somebody else leads,
all of it goes to his bank at once, wherever he is; when he wins for less, the rest does. So whoever wins has paid. That a bid took credits right away
is in the patch notes of 29 June 2004 ("invalid bids take money from your account" was fixed); whether the limit or only the offer was taken no source
says. Who raises his limit pays only the difference. For a bid that doesn't lead nothing is taken, but he must have the credits.

**The end:** the seller has the price in his bank, without any further fee, and the winner finds the thing under Available Items. Without a bid it waits
for the seller. What ended while the server was down is settled when it is up again; the time of an auction stands still meanwhile.

**Taking it back** is possible until the end, also with bids. The highest bidder has his credits back.

**Mails**, all with the client's texts; what is said about credits held is ours, in words of its own before them:

| | |
|---|---|
| outbid | "Auction Outbid" to who led |
| won | "Auction Won" to the winner, with a waypoint; "Auction Complete" to the seller |
| no bid | "Auction Unsuccessful" to the seller |
| taken back | "Auction Cancelled" to who led; "Auction Unsuccessful" to the seller |

**Answers to a bid** (the client's numbers): 0 he leads, 9 not enough credits, 10 invalid (too low, too late, not here), 11 his own auction, 14 more than
20,000, 23 outbid.

## In the database

Each step is one function and one transaction, which locks the listing first: bids at the same moment come one after the other, and a server that stops in
between leaves nothing half done.

| | |
|---|---|
| `sf_TradeBid` | who leads, at what price; takes his credits, gives the other one his back |
| `sf_TradeAward` | the end: price to the seller, the rest and the thing to the winner; called by `sp_TradeExpire`, which the ChatServer calls every 10 seconds |
| `sf_TradeRelease` | the end without a winner: credits back, bids gone |
| `sf_TradePay` | into a bank. What doesn't fit (2,147,483,647 is the most) stays in `trade_owed` until there is room |

`commerce_bidhistory` has everybody's bid, his limit and what is held; `trade_log` every step that moved credits. `trade_settings`: `bid_step` (1),
`auction_days_max` (7, the hours and minutes come on top), `held_days` (30).

## Open

- **Accept Bid**, ending an auction early for the highest bid: the client has texts and a button for it, but which message it sends isn't known.
- **Characters taken out of the database by hand:** a bidder gets his credits back when his auction is gone; what was held for somebody who is gone himself
  stays in `trade_owed`.
