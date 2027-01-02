using System.Numerics;

namespace Scripts.Games;

/// <summary>One of the client's maps: what it says, who guards the treasure, and the level of what is in it (docs/DISKS.md).</summary>
internal sealed record TreasureKind(string Key, ulong Leader, ulong Others, int Number, int Level);

/// <summary>A map that somebody has read: where its treasure is, more or less, and where exactly once that is known.</summary>
internal sealed record TreasureMap(ulong Item, TreasureKind Kind, uint Planet, Vector2 About, bool Stored, Vector2? Exact);

/// <summary>
/// Treasure maps: read, the place stored, searched there, and dug out under the eyes of those who think it is theirs (docs/DISKS.md).
/// </summary>
[Script]
internal sealed class TreasureMaps : Script
{
    public const string Texts = "treasure_map/treasure_map";

    private static readonly TreasureKind[] mKinds = [new("pirate1", 11022, 14024, 3, 20), new("pirate2", 11023, 20905, 3, 25), new("bountyhunter1", 14023, 19509, 1, 30)];

    // So many places of each planet are known to all zones: somebody can read a map of a planet whose ground his own zone hasn't got.
    private const int Places = 150;
    private const float World_ = 6500;
    // How near one has to be to search, and how far off the treasure is then.
    private const float Searches = 60, Nearest = 20, Furthest = 50;
    private static readonly TimeSpan mScan = TimeSpan.FromSeconds(5);

    private readonly Dictionary<ulong, Dig> mDigs = [];     // by the map
    private readonly HashSet<ulong> mBusy = [];

    protected override async Task Run()
    {
        OnUse(DiskTypes.TreasureMap, $"@{Texts}:use", (player, map) => _ = Read(player, map));
        int known = await Db.Query($"SELECT COUNT(*) FROM {Db.Table("treasure_places")} WHERE planet_id = {World.PlanetId}") is [Row row, ..] ? row.Int(0) : Places;
        for (int tries = 0; known < Places && tries < 20 * Places; ++tries)
        {
            await Delay(TimeSpan.FromMilliseconds(200));
            Vector3 around = new((Random.Shared.NextSingle() * 2 - 1) * World_, 0, (Random.Shared.NextSingle() * 2 - 1) * World_);
            if (World.ClearGround(around, 0, 200) is { } place)
            {
                Db.Execute($"INSERT INTO {Db.Table("treasure_places")} (planet_id, x, z) VALUES ({World.PlanetId}, {(int)place.X}, {(int)place.Z})");
                ++known;
            }
        }
    }

    private async Task<TreasureMap?> Find(Player player, Item map)
    {
        for (int tries = 0; tries < 2; ++tries)
        {
            if (await Db.Query($"SELECT kind, planet_id, x, z, stored, exact_x, exact_z FROM {Db.Table("treasure_maps")} WHERE item_id = {map.Id}") is [Row row, ..] && mKinds.FirstOrDefault(k => k.Key == row.Text(0)) is { } kind)
            {
                return new TreasureMap(map.Id, kind, (uint)row.Id(1), new((float)row.Number(2), (float)row.Number(3)), row.Int(4) != 0, row.IsNull(5) ? null : new((float)row.Number(5), (float)row.Number(6)));
            }
            // Nobody has read it yet: what it says is decided now.
            string one = mKinds[Random.Shared.Next(mKinds.Length)].Key;
            await Db.Query($"""
                INSERT IGNORE INTO {Db.Table("treasure_maps")} (item_id, kind, planet_id, x, z)
                  SELECT {map.Id}, {one}, p.planet_id, p.x, p.z FROM {Db.Table("treasure_places")} p
                   INNER JOIN (SELECT planet_id FROM (SELECT DISTINCT planet_id FROM {Db.Table("treasure_places")}) a ORDER BY RAND() LIMIT 1) c ON (c.planet_id = p.planet_id) ORDER BY RAND() LIMIT 1
                """);
        }
        return null;
    }

    private async Task Read(Player player, Item item)
    {
        if (await Find(player, item) is not { } map)
        {
            player.Tell($"@{Texts}:map_fail");
            return;
        }
        if (await Show(player, new Window("Script.messageBox").Set("bg.caption.lblTitle", "Text", $"@{Texts}:title_{map.Kind.Key}").Set("Prompt.lblPrompt", "Text", $"@{Texts}:text_{map.Kind.Key}")
                .Set("btnRevert", "Visible", "false").Set("btnOk", "Text", map.Stored ? $"@{Texts}:search_area" : $"@{Texts}:store_waypoint").Set("btnCancel", "Text", $"@{Texts}:close")
                .On("", Window.Ok).On("", Window.Cancelled)) is not { Event: 0 } || !mBusy.Add(player.Id))
        {
            return;
        }
        try
        {
            if (item.Parent != player.Inventory.Id)
            {
                player.Tell($"@{Texts}:sys_not_in_inv");
            }
            else if (!map.Stored)
            {
                await Db.Query($"UPDATE {Db.Table("treasure_maps")} SET stored = 1 WHERE item_id = {map.Item}");
                await ShowWays(player);
                player.Tell($"@{Texts}:sys_store_waypoint");
            }
            else
            {
                await Search(player, map);
            }
        }
        finally
        {
            mBusy.Remove(player.Id);
        }
    }

    // All of his maps have a waypoint of the same name: taken away together, they come back together.
    internal async Task ShowWays(Player player)
    {
        string name = $"@{Texts}:waypoint_name";
        player.RemoveWaypoint(name);
        foreach (Row row in await Db.Query($"""
            SELECT m.planet_id, IFNULL(m.exact_x, m.x), IFNULL(m.exact_z, m.z), p.name FROM {Db.Table("treasure_maps")} m INNER JOIN {Db.Table("items")} i ON (i.id = m.item_id) INNER JOIN {Db.Table("planet")} p ON (p.planet_id = m.planet_id)
             WHERE m.stored = 1 AND i.parent_id = {player.Inventory.Id}
            """))
        {
            float x = (float)row.Number(1), z = (float)row.Number(2);
            player.AddWaypoint(name, new Vector3(x, (uint)row.Id(0) == World.PlanetId ? World.GroundHeight(x, z) : 0, z), row.Text(3), another: true);
        }
    }

    private async Task Search(Player player, TreasureMap map)
    {
        if (map.Planet != World.PlanetId)
        {
            player.Tell($"@{Texts}:wrong_planet");
            return;
        }
        Vector2 Here() => new(player.WorldPosition.X, player.WorldPosition.Z);
        Vector2 about = map.Exact ?? map.About;
        if (player.Parent != 0 || Vector2.Distance(Here(), about) > Searches)
        {
            player.Tell($"@{Texts}:sys_cant_pinpoint");
            return;
        }
        player.Tell($"@{Texts}:sys_start_pinpoint");
        await Delay(mScan);
        if (player.IsDead || player.Parent != 0 || Vector2.Distance(Here(), about) > Searches)
        {
            player.Tell($"@{Texts}:sys_cant_pinpoint");
            return;
        }
        Vector2 exact = map.Exact ?? Beside(map.About);
        if (map.Exact == null)
        {
            await Db.Query($"UPDATE {Db.Table("treasure_maps")} SET exact_x = {exact.X}, exact_z = {exact.Y} WHERE item_id = {map.Item}");
            await ShowWays(player);
        }
        player.Tell($"@{Texts}:sys_pinpoint");
        if (!mDigs.TryGetValue(map.Item, out Dig? dig) || dig.IsOver)
        {
            Start(mDigs[map.Item] = new Dig(this, player, map, new Vector3(exact.X, World.GroundHeight(exact.X, exact.Y), exact.Y)));
        }
    }

    private static Vector2 Beside(Vector2 about)
    {
        Vector3 from = new(about.X, 0, about.Y);
        for (int tries = 0; tries < 40; ++tries)
        {
            float way = Random.Shared.NextSingle() * MathF.Tau, far = Nearest + Random.Shared.NextSingle() * (Furthest - Nearest);
            Vector3 place = from + new Vector3(MathF.Sin(way) * far, 0, MathF.Cos(way) * far);
            if (World.FreeWay(from, place))
            {
                return new(place.X, place.Z);
            }
        }
        return about;
    }
}

/// <summary>A treasure whose place is known: the drum, its guards, and what is in it.</summary>
internal sealed class Dig(TreasureMaps maps, Player finder, TreasureMap map, Vector3 place) : Script
{
    private const string Texts = TreasureMaps.Texts, Drum = "object/tangible/container/drum/shared_treasure_drum.iff";
    // Whoever comes so near wakes them; how near one has to be to dig; those of the group so near have a share.
    private const float Wakes = 30, Digs = 6, WithHim = 80, Away = 200;
    private const int LeastThings = 4, MostThings = 6, LeastCredits = 500, MostCredits = 1500;
    private static readonly TimeSpan mDigging = TimeSpan.FromSeconds(6), mStays = TimeSpan.FromMinutes(10), mOpen = TimeSpan.FromMinutes(5);

    private readonly List<Npc> mGuards = [];
    private bool mAwake, mExtracting, mOpened;

    public bool IsOver { get; private set; }

    protected override async Task Run()
    {
        try
        {
            WorldObject drum = Put(Drum, ("container_name", "treasure_drum"), new Place(0, place), $"@{Texts}:extract_treasure");
            OnUse(drum, player => _ = Extract(player, drum));
            TimeSpan until = World.Time + mStays;
            while (World.Time < until && !mOpened)
            {
                await Delay(TimeSpan.FromSeconds(1));
                if (finder.Exists && Vector3.Distance(finder.WorldPosition, place) < Away)
                {
                    until = World.Time + mStays;
                }
                if (!mAwake && Mine().FirstOrDefault(p => Vector3.Distance(p.WorldPosition, place) < Wakes) is { } near)
                {
                    mAwake = true;
                    await Wake(near);
                }
            }
            if (mOpened)
            {
                await Delay(mOpen);
            }
        }
        finally
        {
            IsOver = true;
        }
    }

    private IEnumerable<Player> Mine() => finder.Exists ? finder.Group.Append(finder).Distinct().Where(p => p.IsReady && !p.IsDead) : [];

    private bool IsMine(Player player)
    {
        if (player.Equals(finder) || (finder.Exists && finder.Group.Contains(player)))
        {
            return true;
        }
        player.Tell($"@{Texts}:sys_not_yours");
        return false;
    }

    private async Task Wake(Player near)
    {
        float from = Random.Shared.NextSingle() * MathF.Tau;
        for (int i = 0; i <= map.Kind.Number; ++i)
        {
            float way = from + i * .5f;
            Vector3 at = place + new Vector3(MathF.Sin(way) * 15, 0, MathF.Cos(way) * 15);
            if (await Spawn(i == 0 ? map.Kind.Leader : map.Kind.Others, new Place(0, at with { Y = World.GroundHeight(at.X, at.Z) })) is { } guard)
            {
                mGuards.Add(guard);
            }
        }
        mGuards.FirstOrDefault()?.Shout($"@{Texts}:bark_{map.Kind.Key}");
        foreach (Npc guard in mGuards)
        {
            guard.Attack(near);
        }
    }

    private async Task Extract(Player player, WorldObject drum)
    {
        if (!IsMine(player))
        {
            return;
        }
        if (Vector3.Distance(player.WorldPosition, place) > Digs)
        {
            player.Tell($"@{Texts}:sys_dist_far");
            return;
        }
        if (mExtracting)
        {
            player.Tell($"@{Texts}:sys_extracting");
            return;
        }
        if (!mAwake || mGuards.Any(g => !g.IsDead))
        {
            player.Tell("You can't dig while they are after you.");
            return;
        }
        mExtracting = true;
        player.Tell($"@{Texts}:sys_dist_here");
        await Delay(mDigging);
        if (player.IsDead || Vector3.Distance(player.WorldPosition, place) > Digs)
        {
            player.Tell($"@{Texts}:sys_dist_near");
            mExtracting = false;
            return;
        }
        // The map is used up with it, whoever has it by now: once, and with the credits.
        Player[] shares = [.. Mine().Where(p => Vector3.Distance(p.WorldPosition, place) < WithHim)];
        int credits = Random.Shared.Next(LeastCredits, MostCredits + 1) / Math.Max(1, shares.Length);
        if (shares.Length == 0 || await Db.Query($"SELECT {Db.Table("sf_TreasureDug")}({map.Item}, {"[" + string.Join(',', shares.Select(p => p.Id)) + "]"}, {credits})") is not [Row row, ..] || row.Int(0) != 1)
        {
            player.Tell($"@{Texts}:map_fail");
            mExtracting = false;
            return;
        }
        new Item(map.Item).Vanish();
        foreach (Player one in shares)
        {
            one.Paid(credits);
            one.Tell(new Message(Texts, shares.Length > 1 ? "prose_loot_cash_split" : "prose_loot_cash") { Number = credits });
        }
        player.Tell($"@{Texts}:sys_found");
        mOpened = true;
        drum.Destroy();
        WorldObject chest = Put(Drum, ("container_name", "treasure_drum"), new Place(0, place), holds: 20);
        OnOpen(chest, IsMine);
        foreach (WorldObject thing in chest.Fill(map.Kind.Level, Random.Shared.Next(LeastThings, MostThings + 1)))
        {
            OnTake(thing, taker =>
            {
                if (!IsMine(taker))
                {
                    return false;
                }
                if (!thing.TakeOut(taker))
                {
                    taker.Tell($"@{Texts}:sys_inventory_full");
                    return false;
                }
                thing.Destroy();
                return true;
            });
        }
        await maps.ShowWays(finder);
    }
}
