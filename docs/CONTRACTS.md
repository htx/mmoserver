# Orders for crafters

In the halls of the Commerce Guild in nine towns (two on Corellia, two on Naboo, one on Rori, one on Talus, three on Tatooine) stands a contractor who wants something made (Publish 9.2, July 2004): so many of one thing that the
crafter knows how to make. He gives him a crate for them, and pays when it is full.

`data/script/quests/contracts/contractors.cs` does the work; migration 408, written by `tools/reference/contracts_sql.py` (edit that, not the migration), has what is said, the crates and the table `character_contracts`.

- He has work for artisans, and for the six crafts for those who have learned one: easy, challenging and difficult. What he asks for is always something the crafter has a schematic of from his skills.
- Things are dropped onto the crate in the inventory. They have to be the right ones, crafted, and by himself; they are gone then and can't be taken out again. The crate shows what it is for and how many are in it.
- Any contractor takes a full crate. Who changes his mind gives it back, with what is in it.
- He pays credits and some experience of the craft. Putting in and being paid are one step each in the database (`sf_ContractPut`, `sf_ContractPay`).

Sources: what is said and told, and the crates, which say which crafts there are and that architects are asked for furniture: the client. Where they stand: the halls. Three levels "depending upon the Artisan-related skill boxes a player
possesses", "credits and a small experience point bonus associated with crafting the item": the update notes of 27 July 2004. What was paid, and how many were wanted, nobody has written down.

Our own choice: 5, 4 or 3 pieces. 1, 1.25 or 1.5 credits for each point of experience that making them brings, and a fifth of that experience once more ("The pay is not great, but it's good practice"). Easy is what comes with the
novice's box and the first of each column, challenging the second and third, difficult the fourth and the master's. No parts, buildings, harvesters, generators or vehicles, and nothing that brings more than 1,500 points.
