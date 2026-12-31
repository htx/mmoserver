using System.Numerics;

namespace Scripts.Quests.Warren;

/// <summary>
/// The lockers and crates that nobody has emptied yet: some credits and one thing each, for whoever opens them first. After a time there is something in them
/// again (docs/WARREN.md, "What comes back").
/// </summary>
internal sealed class Stores : Script
{
    private const string Loot = "object/tangible/container/loot/shared_placable_loot_crate";
    private const int LeastCredits = 40, MostCredits = 160;
    private static readonly TimeSpan mFillsAgain = TimeSpan.FromMinutes(30);

    // Pools of the server's loot (loot_pool_items); one of them is drawn, so what stands there twice comes twice as often.
    private static readonly string[] mLocker = ["junk", "junk", "stims", "imperial_arms"], mCrate = ["crate_components", "crate_gadgets"], mDrum = ["junk", "crate_components"];

    protected override Task Run()
    {
        // The guards' room before the lift.
        Store(Loot + "_tech_armoire.iff", "tech_armoire", 26, new(-36.2f, -28, -98), MathF.PI / 2, 6525465, mLocker);
        Store(Loot + "_tech_armoire.iff", "tech_armoire", 26, new(-35.1f, -28, -87.3f), 0, 6525466, mLocker);
        Store(Loot + "_tech_armoire.iff", "tech_armoire", 26, new(-20.8f, -28, -90.2f), -MathF.PI / 2, 6525468, mLocker);
        Store(Loot + "_tech_chest.iff", "tech_chest", 26, new(-28.5f, -28, -87.2f), 0, 6525467, mLocker);
        // Two crates and a drum.
        Store(Loot + ".iff", "placable_loot_crate", 32, new(-70.7f, -20, -1), -MathF.PI / 2, 8465571, mCrate);
        Store(Loot + ".iff", "placable_loot_crate", 32, new(-86.3f, -20, -2.5f), MathF.PI / 2, 8465572, mCrate);
        Store("object/tangible/container/drum/shared_warren_drum_loot.iff", "treasure_drum", 63, new(17.3f, -59, 1.2f), MathF.PI / 2, 8465587, mDrum);
        return Task.CompletedTask;
    }

    private void Store(string template, string name, int room, Vector3 at, float facing, ulong known, string[] pools)
    {
        WorldObject container = Put(template, ("container_name", name), new Place(TheWarren.Room(room), at) { Facing = facing }, "@ui_radial:item_open", known: known);
        ForATime emptied = new(mFillsAgain);
        OnUse(container, player => _ = Open(player, container, emptied, pools));
    }

    private static async Task Open(Player player, WorldObject container, ForATime emptied, string[] pools)
    {
        if (!TheWarren.IsAt(player, container))
        {
            player.Tell(TheWarren.Text("elev_range"));
            return;
        }
        if (!emptied.IsOn(World.Time) && !player.HasRoomFor(1))
        {
            player.Tell("@error_message:inv_full");
            return;
        }
        // Before anything has to be waited for, so two who open it at once don't both get something.
        if (!emptied.Begin(World.Time))
        {
            player.Tell("There is nothing of value in here.");                  // the client has no words for it
            return;
        }
        int credits = Random.Shared.Next(LeastCredits, MostCredits + 1);
        if (player.Pay(credits))
        {
            player.Tell(new Message("base_player", "prose_coin_loot_no_target") { Number = credits });
        }
        // One of the pool, by its weight.
        string pool = pools[Random.Shared.Next(pools.Length)];
        if (await Db.Query($"""
                SELECT i.item_family, i.item_type_id, t.stf_file, t.stf_name FROM {Db.Table("loot_pool_items")} i INNER JOIN {Db.Table("item_types")} t ON (t.id = i.item_type_id)
                 WHERE i.pool = {pool} AND i.weight > 0 ORDER BY -LN(1 - RAND()) / i.weight LIMIT 1
                """) is [Row row, ..] && await player.Receive(row.Int(0), row.Int(1)) != null)
        {
            player.Tell(new Message("space/space_loot", "looted_item_you") { OtherKey = (row.Text(2), row.Text(3)) });
        }
    }
}
