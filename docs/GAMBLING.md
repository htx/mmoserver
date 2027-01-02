# Gambling

The Lugjack machines and Jubilee Wheels that stand in the hotels and casinos of Corellia, Lok, Naboo, Rori, Talus and Tatooine: 181 and 99 of them, in 53 rooms. They belong to the client's own worlds and couldn't be used.

`data/script/games/gambling.cs` is the games. Migration 406, written by `tools/reference/gambling_sql.py` from `gambling_places.csv` (edit those, not the migration), says where the machines stand, gives the client's commands
`/joinGame`, `/leaveGame` and `/bet` to the script, and brings `sf_PlayerCharge`: a player pays from his cash and the rest from his bank, at once or not at all (`Player.Charge`).

"Join Station" in a machine's menu (or a double click, or `/joinGame` near one) begins, "Leave Station", `/leaveGame`, "Quit" in the window or going further away than 15 m ends it. What was bet is lost then. What is won goes into the bank.

Sources: the swganh wiki's "Lugjack Machine Gambling (Game Mechanics)", "Jubilee Wheel (Game Mechanics)" and the pages "(Game Messages)" that belong to them, written down by people who played against the live servers of Publish 13 and
14; the client's texts (`gambling/default_interface`, `gambling/game_n`).

## Lugjack

One to three credits, one each time "Bet One" is pressed, all with "Bet Max", or `/bet 1` to `/bet 3`. With three, or with "Spin", three reels stop one after the other, each after four seconds, on a number from 0 to 7. Three equal ones pay:

| | 1 credit | 2 | 3 |
|---|---|---|---|
| 0 0 0 | 4 | 8 | 12 |
| 1 1 1 | 50 | 100 | 150 |
| 2 2 2 | 75 | 150 | 225 |
| 3 3 3 | 100 | 200 | 300 |
| 4 4 4 | 250 | 500 | 750 |
| 5 5 5 | 500 | 1,000 | 1,500 |
| 6 6 6 | 1,000 | 2,000 | 3,000 |
| 7 7 7 | 1,500 | 3,000 | 5,000 |

With numbers that are all equally likely, as the source has it, a game for 3 credits brings 21 on average: some 5,000 credits an hour for somebody who does nothing else.

## Jubilee Wheel

A wheel with 0, 00 and 1 to 36, and everybody who has joined it plays the same game. It begins 120 seconds after the first has joined (the wheel tells the time at 120, 89, 58, 27, 21, 15, 9 and 3); then no more bets are taken, the wheel
turns, and some 27 seconds later it stops. Ten seconds after that the next game begins. Who hasn't bet in a round is no longer one of the players.

`/bet 100 red`, `/bet 50 17`: up to 10,000 credits on each of the 38 numbers (37 times the bet) and of red, black, even, odd, low (1 to 18) and high (19 to 36) (twice the bet). With 0 or 00 none of these six wins.

## Our own choices

- The order of the numbers on the wheel, and which are red, are those of an American roulette wheel, which the source compares it with. Before the end the selector seems to stop on a number at most two places away.
- What the windows say (they were the server's, and no picture of them is left), and that the bets have the client's message box and the payout sheet its list. A wheel's window has "Refresh" instead of a new one each second.
- The source has "Spin", "Bet One", "Bet Max" and "Quit" for the Lugjack; the client's window has room for three: "Spin" is where "Bet Max" was as soon as something is bet.
- One player at a Lugjack at a time.
- `/bet red 100` is understood as well.

The Publish 14 client doesn't send `/joinGame` when it is typed (it says it aloud); the menu is the way there.

Not there: Sabacc and the Saarlac Pit. The client has a name or texts for them, but there is no sign that they ever ran.
