using System.Numerics;

namespace Scripts.Common;

/// <summary>
/// The zone with the copies of dungeons that every group has for itself (docs/DUNGEONS.md): says when one is taken ("dungeon_begins", about the building, with the run, the
/// dungeon, what for and the seconds) and when the time is over ("dungeon_ends"), and keeps everybody out of it who doesn't belong there. What happens in there is the
/// dungeon's own script's.
/// </summary>
[Script]
internal sealed class Dungeons : Script
{
    private sealed class Visit(ulong building, TimeSpan begun)
    {
        public ulong Building { get; } = building;
        public TimeSpan Begun { get; } = begun;
        public TimeSpan Ends { get; set; }
        public bool Visited { get; set; }
        public TimeSpan? Over { get; set; }
    }

    private static readonly TimeSpan mLook = TimeSpan.FromSeconds(2),
        // that long a client may take to get there, and somebody to be gone before another has the copy
        mArrival = TimeSpan.FromMinutes(5), mEmpties = TimeSpan.FromSeconds(60),
        mAgain = TimeSpan.FromSeconds(20);

    private readonly Dictionary<uint, Visit> mRuns = [];
    private readonly Dictionary<ulong, TimeSpan> mSent = [];
    private readonly HashSet<ulong> mStrangers = [];

    protected override async Task Run()
    {
        if ((await Db.Query($"SELECT COUNT(*) FROM {Db.Table("dungeon_copies")} WHERE planet_id = {World.PlanetId}")) is not [var copies] || copies.Int(0) == 0)
        {
            return;
        }
        // Whatever was going on is over: nothing of it is left. Who was in there comes home.
        await Db.Query($"CALL {Db.Table("sp_DungeonWorldStarts")}({World.PlanetId})");
        while (true)
        {
            await Delay(mLook);
            await Look();
        }
    }

    private async Task Look()
    {
        TimeSpan now = World.Time;
        IReadOnlyList<Row> runs = await Db.Query($"""
            SELECT r.id, r.building, r.dungeon, r.purpose, r.leader, CAST(r.ends_at AS SIGNED) - UNIX_TIMESTAMP(), (SELECT COUNT(*) FROM {Db.Table("dungeon_guests")} g WHERE g.run_id = r.id),
                   (SELECT COUNT(*) FROM {Db.Table("dungeon_guests")} g WHERE g.run_id = r.id AND g.gone = 0)
              FROM {Db.Table("dungeon_runs")} r INNER JOIN {Db.Table("dungeon_copies")} c ON (c.building = r.holds) WHERE c.planet_id = {World.PlanetId}
            """);
        Dictionary<ulong, uint> guests = (await Db.Query($"""
            SELECT g.character_id, g.run_id FROM {Db.Table("dungeon_guests")} g INNER JOIN {Db.Table("dungeon_runs")} r ON (r.id = g.run_id) INNER JOIN {Db.Table("dungeon_copies")} c ON (c.building = r.holds)
             WHERE g.gone = 0 AND c.planet_id = {World.PlanetId} ORDER BY g.run_id
            """)).GroupBy(row => row.Id(0)).ToDictionary(g => g.Key, g => (uint)g.Last().Id(1));
        Player[] here = [.. World.Players.Where(p => p.IsReady)];

        foreach (Row row in runs)
        {
            uint id = (uint)row.Id(0);
            if (!mRuns.TryGetValue(id, out Visit? run))
            {
                mRuns[id] = run = new Visit(row.Id(1), now);
                Raise(new ScriptEvent("dungeon_begins", run.Building).With("run", id).With("dungeon", row.Text(2)).With("purpose", row.Text(3)).With("leader", row.Text(4)).With("seconds", Math.Max(0, row.Int(5))));
                Log($"run {id}: {row.Text(2)} {row.Text(3)}, building {run.Building}, for {row.Int(5)} s");
            }
            run.Ends = now + TimeSpan.FromSeconds(row.Int(5));
            run.Visited |= here.Any(p => p.Building == run.Building);
            if (run.Over == null && (now >= run.Ends || (row.Int(6) > 0 && row.Int(7) == 0) || (!run.Visited && now >= run.Begun + mArrival)))
            {
                run.Over = now;
                Raise(new ScriptEvent("dungeon_ends", run.Building).With("run", id).With("in_time", now < run.Ends ? 1 : 0));
                await Db.Query($"UPDATE {Db.Table("dungeon_guests")} SET gone = 1 WHERE run_id = {id}");
            }
            if (run.Over is { } over && (!here.Any(p => p.Building == run.Building) || now >= over + mEmpties))
            {
                await Db.Query($"CALL {Db.Table("sp_DungeonOver")}({id})");
                mRuns.Remove(id);
                Log($"run {id} is over");
            }
        }
        // given back before they came
        foreach (uint gone in mRuns.Keys.Except(runs.Select(r => (uint)r.Id(0))).ToArray())
        {
            Raise(new ScriptEvent("dungeon_ends", mRuns[gone].Building).With("run", gone).With("in_time", 1));
            mRuns.Remove(gone);
        }
        foreach (Player player in here)
        {
            bool belongs = guests.TryGetValue(player.Id, out uint his) && mRuns.TryGetValue(his, out Visit? run) && run.Over == null && run.Building == player.Building;
            // twice, as he may have come since it was asked who belongs here
            if (belongs)
            {
                mStrangers.Remove(player.Id);
            }
            else if (!mStrangers.Add(player.Id))
            {
                await Home(player);
            }
        }
        mStrangers.IntersectWith(here.Select(p => p.Id));
        foreach (ulong home in mSent.Keys.Except(here.Select(p => p.Id)).ToArray())
        {
            mSent.Remove(home);
        }
    }

    // Where he had come from. Without that, or if that planet's zone isn't running, there is Mos Eisley.
    private async Task Home(Player player)
    {
        TimeSpan now = World.Time;
        if (mSent.TryGetValue(player.Id, out TimeSpan last) && now - last < mAgain)
        {
            return;
        }
        bool again = mSent.ContainsKey(player.Id);
        mSent[player.Id] = now;
        IReadOnlyList<Row> from = await Db.Query($"SELECT planet_id, parent_id, x, y, z FROM {Db.Table("dungeon_guests")} WHERE character_id = {player.Id} ORDER BY run_id DESC LIMIT 1");
        if (!player.Exists)
        {
            return;
        }
        if (player.IsDead)
        {
            player.Revive(0.1);
        }
        player.Send(from.Count > 0 && !again ? (uint)from[0].Int(0) : 8, from.Count > 0 && !again ? new Place(from[0].Id(1), new Vector3((float)from[0].Number(2), (float)from[0].Number(3), (float)from[0].Number(4)))
            : new Place(0, new Vector3(3528, 5, -4804)));
    }
}
