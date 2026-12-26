using System.Numerics;

namespace Scripts.Quests;

/// <summary>What there is to do (quest_jobs.kind).</summary>
public enum JobKind
{
    /// <summary>Somebody has to die, or all who are with him too.</summary>
    Kill,

    /// <summary>Kill him and bring what he has.</summary>
    Take,

    /// <summary>Speak to somebody: he gets what the player has with him, or gives something, or both.</summary>
    Deliver,

    /// <summary>He comes along, and has to arrive alive.</summary>
    Escort,

    /// <summary>A building, blown up from a terminal in it.</summary>
    Destroy,

    /// <summary>Something out of a building.</summary>
    Steal
}

/// <summary>
/// Jobs that one giver after the other hands out, as in a theme park (docs/JABBA.md): each job is
/// a quest, the tables quest_series, quest_givers and quest_jobs say what is to be done, and
/// the givers and those they send to speak from the client's own texts.
/// </summary>
[Script]
public sealed class Jobs : Script
{
    private const string Messages = "theme_park/messages";

    /// <summary>A job's quest: at work, back to the giver, back to him with bad news.</summary>
    internal const int AtWork = 1, Return = 2, Lost = 3;

    // What is counted at a job's first step: where it is. Things given for it are counted by their id.
    private const ulong PlaceX = 1, PlaceZ = 2;
    private const int Offset = 10000;

    // How far off a job is, from where its givers are, and how near one comes before anybody is there.
    private const float Nearest = 850, Furthest = 1250, InSight = 120, BuildingInSight = 350;
    // Those of the group who are so near count too.
    private const float WithHim = 80;
    private static readonly TimeSpan Look = TimeSpan.FromSeconds(2);

    /// <summary>What the players' answers do (conversation_event_types).</summary>
    private enum Choice
    {
        Take = 47,
        GiveUp = 48,
        Reset = 49
    }

    internal sealed record Series(string Name, string Faction, int Standing, ulong Building, Vector3 Home, string HomeName, string Done)
    {
        public List<Job> Jobs { get; } = [];                // in their order
        public List<Room> Rooms { get; } = [];
    }

    /// <summary>Closed until a giver's jobs are done, or all (giver 0).</summary>
    internal sealed record Room(ulong Cell, int Giver, string Warning, Vector3 Door);

    internal sealed record Job(Quest Quest, Giver Giver, int Number, JobKind Kind)
    {
        public ulong Target { get; init; }                  // templates
        public string TargetName { get; init; } = "";
        public ulong Helper { get; init; }
        public int Helpers { get; init; }
        public bool All { get; init; }                      // the helpers have to die too
        public bool Speaks { get; init; }
        public string Stranger { get; init; } = "";         // what the target says to others
        public (int Family, int Type) Brings { get; init; } // back to the giver
        public (int Family, int Type) Carries { get; init; }// to the target
        public string Waypoint { get; init; } = "";
        public int Seconds { get; init; }

        /// <summary>One of the giver's texts for this job: "npc_breech".</summary>
        public string Text(string key) => Giver.Text($"{key}_{Number}");
        public bool HasBuilding => Kind is JobKind.Destroy or JobKind.Steal;
    }

    private readonly Dictionary<string, Series> mSeries = [];
    private readonly Dictionary<(ulong Player, Job Job), JobSite> mSites = [];
    private readonly Dictionary<(ulong Player, Job Job), Vector3> mPlaces = [];     // kept clear of lairs
    private readonly Dictionary<ulong, DateTime> mWarned = [];

    protected override async Task Run()
    {
        foreach (Row row in await Db.Query($"SELECT series, faction, standing, building_id, x, y, z, home_name, keeper_conversation, done_message FROM {Db.Table("quest_series")} WHERE planet_id = {World.PlanetId}"))
        {
            Series series = mSeries[row.Text(0)] = new Series(row.Text(0), row.Text(1), row.Int(2), row.Id(3), Vector(row, 4), row.Text(7), row.Text(9));
            Converse(row.Int(8), new Keeper(this, series));
        }
        if (mSeries.Count == 0)
        {
            return;
        }
        Dictionary<int, Giver> givers = [];
        foreach (Row row in await Db.Query($"SELECT giver_id, series, place, conversation_id, text_file FROM {Db.Table("quest_givers")} ORDER BY series, place"))
        {
            if (mSeries.TryGetValue(row.Text(1), out Series? series))
            {
                Converse(row.Int(3), givers[row.Int(0)] = new Giver(this, series, row.Int(0), row.Int(2), row.Text(4)));
            }
        }
        foreach (Row row in await Db.Query($"""
            SELECT q.name, j.giver_id, j.number, j.kind, j.target, j.target_name, j.helper, j.helpers, j.all_die, j.speaks, j.stranger,
                   j.brings_family, j.brings_type, j.carries_family, j.carries_type, j.waypoint, j.seconds
              FROM {Db.Table("quest_jobs")} j INNER JOIN {Db.Table("quest_definitions")} q ON (q.quest_id = j.quest_id)
              INNER JOIN {Db.Table("quest_givers")} g ON (g.giver_id = j.giver_id) ORDER BY g.series, g.place, j.number
            """))
        {
            if (givers.TryGetValue(row.Int(1), out Giver? giver) && Enum.TryParse(row.Text(3), true, out JobKind kind))
            {
                giver.Series.Jobs.Add(new Job(new Quest(row.Text(0)), giver, row.Int(2), kind)
                {
                    Target = row.Id(4), TargetName = row.Text(5), Helper = row.Id(6), Helpers = row.Int(7), All = row.Int(8) != 0, Speaks = row.Int(9) != 0,
                    Stranger = row.Text(10), Brings = (row.Int(11), row.Int(12)), Carries = (row.Int(13), row.Int(14)), Waypoint = row.Text(15), Seconds = row.Int(16)
                });
            }
        }
        foreach (Row row in await Db.Query($"SELECT series, cell_id, giver_id, warning, door_x, door_y, door_z FROM {Db.Table("quest_series_rooms")}"))
        {
            mSeries.GetValueOrDefault(row.Text(0))?.Rooms.Add(new Room(row.Id(1), row.Int(2), row.Text(3), Vector(row, 4)));
        }

        On("cell_entered", e => Entered(new Player(e.Source), e.Subject, (ulong)e.Number("building"), (ulong)e.Number("previous_cell")));
        On("quests_loaded", e => Back(new Player(e.Subject)));
        foreach (Player player in World.Players.Where(QuestBook.IsReady))
        {
            Back(player);
        }
        while (true)
        {
            await Delay(Look);
            foreach (Player player in World.Players.Where(QuestBook.IsReady))
            {
                LookAfter(player);
            }
            foreach (((ulong Player, Job Job) job, Vector3 place) in mPlaces.Where(p => !IsAtWork(new Player(p.Key.Player), p.Key.Job)).ToArray())
            {
                World.KeepClear(place, false);
                mPlaces.Remove(job);
            }
            foreach (((ulong id, _), JobSite site) in mSites)
            {
                Player player = new(id);
                site.Look(player.Exists ? Vector3.Distance(player.WorldPosition, site.Place) : float.MaxValue);
            }
            foreach ((ulong Player, Job Job) over in mSites.Where(s => s.Value.IsOver).Select(s => s.Key).ToArray())
            {
                Leave(over.Player, over.Job);
            }
        }
    }

    private static Vector3 Vector(Row row, int column) => new((float)row.Number(column), (float)row.Number(column + 1), (float)row.Number(column + 2));

    //=========================
    // how far somebody is
    //=========================

    /// <summary>The first job that isn't done yet; null: all are.</summary>
    internal static Job? Next(Player player, Series series) => series.Jobs.FirstOrDefault(j => j.Quest.Of(player) is not { TimesDone: > 0, State: QuestState.Done });

    internal static bool IsAtWork(Player player, Job job) => job.Quest.StepOf(player) == AtWork;

    // Whom a giver talks work with.
    private static bool IsWelcome(Player player, Series series) => series.Faction == "" || player.Standing(series.Faction) >= series.Standing;

    // The things he has been given for the job.
    private static IEnumerable<Item> Things(Player player, Job job) =>
        job.Quest.Of(player)?.Counts.Keys.Where(k => k > uint.MaxValue).Select(k => new Item(k)) ?? [];

    // Whether he has it with him, if there is something to be had.
    internal static bool HasThing(Player player, Job job, (int Family, int Type) what) => what.Type == 0 || Things(player, job).Any(t => t.Parent == player.Inventory.Id);

    // Where it is, once that is known.
    private static Vector3? PlaceOf(Player player, Job job) => job.Quest.Of(player) is { } on && on.Counted(PlaceX) is > 0 and int x && on.Counted(PlaceZ) is > 0 and int z
        ? new Vector3(x - Offset, World.GroundHeight(x - Offset, z - Offset), z - Offset) : null;

    //=========================
    // taking, giving up, coming back
    //=========================

    internal async Task Take(Player player, Job job)
    {
        if (!await job.Quest.Start(player, AtWork))
        {
            return;
        }
        Leave(player.Id, job);                              // where he has done it before
        if (job.Carries.Type != 0)
        {
            await Hand(player, job, job.Carries);
        }
        Find(player, job);
    }

    private static async Task Hand(Player player, Job job, (int Family, int Type) what)
    {
        if (await player.Receive(what.Family, what.Type) is { } thing)
        {
            job.Quest.Count(player, thing.Id);
        }
    }

    // Where the job is: chosen once, and kept with it.
    private Vector3? Find(Player player, Job job)
    {
        if (PlaceOf(player, job) is { } known)
        {
            return known;
        }
        if (World.ClearGround(job.Giver.Series.Home, Nearest, Furthest) is not { } place)
        {
            LogError($"no place for {job.Quest}");
            return null;
        }
        // whole metres, as they are kept
        job.Quest.Count(player, PlaceX, (int)place.X + Offset);
        job.Quest.Count(player, PlaceZ, (int)place.Z + Offset);
        if (PlaceOf(player, job) is { } there)
        {
            player.AddWaypoint(job.Waypoint, there, World.Planet);
        }
        return PlaceOf(player, job);
    }

    internal void GiveUp(Player player, Job job)
    {
        Clear(player, job);
        _ = job.Quest.Abandon(player);
    }

    // Nothing of it stays: not what he has hidden somewhere either, to do the job again for another.
    private void Clear(Player player, Job job)
    {
        foreach (Item thing in Things(player, job))
        {
            thing.Vanish();
        }
        player.RemoveWaypoint(job.Waypoint);
        player.RemoveWaypoint(job.Giver.Series.HomeName);
        Leave(player.Id, job);
    }

    /// <summary>The work is done, or has gone wrong: back to the giver.</summary>
    internal async Task Over(Player player, Job job, bool well)
    {
        if (!IsAtWork(player, job))
        {
            return;
        }
        Item[] before = [.. Things(player, job)];
        if (!await job.Quest.Advance(player, well ? Return : Lost))
        {
            return;
        }
        foreach (Item thing in before)
        {
            thing.Vanish();
        }
        if (well && job.Brings.Type != 0)
        {
            await Hand(player, job, job.Brings);
        }
        player.RemoveWaypoint(job.Waypoint);
        player.AddWaypoint(job.Giver.Series.HomeName, job.Giver.Series.Home, World.Planet, WaypointColor.Green);
        player.Tell(new Message(Messages, well ? job.Giver.Series.Done : "generic_fail_message"));
    }

    /// <summary>All who have done it together: whose job it is, and those of the group who are near and at the same.</summary>
    internal async Task OverFor(Player owner, Job job, Vector3 where, bool well)
    {
        foreach (Player player in owner.Group.Append(owner).Distinct())
        {
            if (player.Id == owner.Id || Vector3.Distance(player.WorldPosition, where) < WithHim)
            {
                await Over(player, job, well);
            }
        }
    }

    // The giver sees that it is done. The page of his that follows.
    private int Reward(Player player, Job job)
    {
        Item[] things = [.. Things(player, job)];
        if (!HasThing(player, job, job.Brings))
        {
            return Giver.Page.Of(job.Giver, Giver.Page.NotIt);
        }
        IReadOnlyList<Reward> rewards = job.Quest.Rewards(Return);
        bool item = rewards.Any(r => r.Kind == RewardKind.Item);
        if (item && !player.HasRoomFor(rewards.Where(r => r.Kind == RewardKind.Item).Max(r => r.Amount)))
        {
            player.Tell(new Message(Messages, "item_create_fail"));
            return 0;
        }
        _ = Pay();
        return Giver.Page.Of(job, Giver.Page.Reward);

        async Task Pay()
        {
            if (!await job.Quest.Finish(player))
            {
                return;
            }
            foreach (Item thing in things)
            {
                thing.Vanish();
            }
            player.RemoveWaypoint(job.Giver.Series.HomeName);
            if (rewards.Where(r => r.Kind == RewardKind.Credits).Sum(r => r.Amount) is > 0 and int credits)
            {
                player.Tell(new Message(Messages, "theme_park_credits_pp") { Number = credits });
            }
            if (item)
            {
                player.Tell(new Message(Messages, "theme_park_reward"));
            }
            ShowRooms(player);
        }
    }

    //=========================
    // where the work is
    //=========================

    private void LookAfter(Player player)
    {
        Warn(player);
        foreach (Job job in mSeries.Values.SelectMany(s => s.Jobs).Where(j => IsAtWork(player, j)))
        {
            LookAfter(player, job);
        }
    }

    private void LookAfter(Player player, Job job)
    {
        if (Find(player, job) is not { } place)
        {
            return;
        }
        if (mPlaces.TryAdd((player.Id, job), place))
        {
            World.KeepClear(place);
        }
        float near = job.HasBuilding ? BuildingInSight : InSight;
        float distance = Vector3.Distance(player.WorldPosition with { Y = place.Y }, place);
        if (distance < near && player.IsReady && !mSites.ContainsKey((player.Id, job)))
        {
            JobSite site = mSites[(player.Id, job)] = new JobSite(this, player, job, place);
            Start(site);
        }
    }

    // Somebody comes into the zone, or these scripts do. Who was on the way with him and isn't
    // any more is where he was fetched.
    private void Back(Player player)
    {
        ShowRooms(player);
        foreach (Job job in mSeries.Values.SelectMany(s => s.Jobs).Where(j => j.Kind == JobKind.Escort && IsAtWork(player, j)))
        {
            if (!mSites.ContainsKey((player.Id, job)) && PlaceOf(player, job) is { } place)
            {
                player.RemoveWaypoint(job.Giver.Series.HomeName);
                player.AddWaypoint(job.Waypoint, place, World.Planet);
            }
        }
    }

    private void Leave(ulong player, Job job)
    {
        if (mSites.Remove((player, job), out JobSite? site))
        {
            End(site);
        }
    }

    //=========================
    // rooms
    //=========================

    private static bool IsOpen(Player player, Series series, Room room) => room.Giver == 0
        ? series.Jobs.All(j => Next(player, series) == null)
        : series.Jobs.Where(j => j.Giver.Id == room.Giver).All(j => j.Quest.Of(player) is { State: QuestState.Done });

    private void ShowRooms(Player player)
    {
        ulong building = player.Building;
        foreach (Series series in mSeries.Values.Where(s => s.Building == building && building != 0))
        {
            foreach (Room room in series.Rooms)
            {
                player.OpenRoom(room.Cell, IsOpen(player, series, room));
            }
        }
    }

    private void Entered(Player player, ulong cell, ulong building, ulong from)
    {
        if (mSeries.Values.FirstOrDefault(s => s.Building == building) is not { } series || !QuestBook.IsReady(player))
        {
            return;
        }
        if (from == 0)
        {
            ShowRooms(player);
        }
        // a client that has gone in all the same
        if (series.Rooms.FirstOrDefault(r => r.Cell == cell && !IsOpen(player, series, r)) is { } room)
        {
            player.Move(0, series.Home);
            player.Tell(room.Warning);
        }
    }

    // The client stops him at the door, without a word.
    private void Warn(Player player)
    {
        ulong building = player.Building;
        if (building == 0 || mSeries.Values.FirstOrDefault(s => s.Building == building) is not { } series
            || (mWarned.TryGetValue(player.Id, out DateTime last) && DateTime.UtcNow - last < TimeSpan.FromSeconds(15)))
        {
            return;
        }
        Vector3 here = player.Position;
        if (series.Rooms.FirstOrDefault(r => Vector3.Distance(r.Door, here) < 2.5f && !IsOpen(player, series, r)) is { } room)
        {
            mWarned[player.Id] = DateTime.UtcNow;
            player.Tell(room.Warning);
        }
    }

    //=========================
    // the talk
    //=========================

    /// <summary>Who hands out jobs. His pages: seven for each job, by its number with him, and six more.</summary>
    internal sealed class Giver(Jobs jobs, Series series, int id, int place, string file) : IConversation
    {
        public Series Series => series;
        public int Id => id;

        public static class Page
        {
            public const int Offer = 1, Accepted = 2, Declined = 3, More = 4, StillAtIt = 5, Failed = 6, Reward = 7;
            private const int EachJob = 7;
            public static int Of(Job job, int page) => (job.Number - 1) * EachJob + page;

            // after those of all his jobs
            public const int NotYet = 1, Next = 2, NoStanding = 3, NotIt = 6;
            public static int Of(Giver giver, int page) => giver.Series.Jobs.Count(j => j.Giver == giver) * EachJob + page;
        }

        public string Text(string key) => $"@{file}:{key}";

        public int Greeting(Player player, Npc npc)
        {
            if (!QuestBook.IsReady(player) || series.Jobs.Count == 0)
            {
                return 0;
            }
            if (!IsWelcome(player, series))
            {
                return Page.Of(this, Page.NoStanding);
            }
            if (Jobs.Next(player, series) is not { } job || job.Giver.Place > place)
            {
                return Page.Of(this, Page.Next);
            }
            if (job.Giver.Place < place)
            {
                return Page.Of(this, Page.NotYet);
            }
            switch (job.Quest.StepOf(player))
            {
                case AtWork:
                    return Page.Of(job, Page.StillAtIt);
                case Return:
                    return jobs.Reward(player, job);
                case Lost:
                    jobs.Clear(player, job);
                    _ = job.Quest.Fail(player);
                    return Page.Of(job, Page.Failed);
                default:
                    return Page.Of(job, Page.Offer);
            }
        }

        public int Answered(Player player, Npc npc, int answer, int page)
        {
            if (Jobs.Next(player, series) is not { } job || job.Giver.Place != place)
            {
                return 0;
            }
            switch ((Choice)answer)
            {
                case Choice.Take when job.Carries.Type != 0 && !player.HasRoomFor(1):
                    player.Tell(new Message(Messages, "item_create_fail"));
                    return 0;
                case Choice.Take:
                    _ = jobs.Take(player, job);
                    break;
                case Choice.GiveUp when job.Quest.StepOf(player) > 0:
                    jobs.GiveUp(player, job);
                    break;
            }
            return page;
        }

        internal int Place => place;
    }

    /// <summary>Who keeps the records: he lets somebody begin anew.</summary>
    private sealed class Keeper(Jobs jobs, Series series) : IConversation
    {
        private const int Nothing = 1, Ask = 2;

        public int Greeting(Player player, Npc npc) => !QuestBook.IsReady(player) ? 0
            : series.Jobs.Any(j => j.Quest.Of(player) is { } q && (q.State == QuestState.Active || q.TimesDone > 0)) ? Ask : Nothing;

        public int Answered(Player player, Npc npc, int answer, int page)
        {
            if ((Choice)answer == Choice.Reset)
            {
                _ = Reset(player);
            }
            return page;
        }

        private async Task Reset(Player player)
        {
            foreach (Job job in series.Jobs)
            {
                if (job.Quest.StepOf(player) > 0)
                {
                    jobs.Clear(player, job);
                    await job.Quest.Abandon(player);
                }
                await job.Quest.Forget(player);
            }
            jobs.ShowRooms(player);
        }
    }
}

/// <summary>Where a job is done, and who is there; as long as somebody is near who has it.</summary>
internal sealed class JobSite(Jobs jobs, Player owner, Jobs.Job job, Vector3 place) : Script
{
    // Those who wait for him speak and strike at this distance.
    private const float Met = 22;
    // Nobody is there any more when he has been so far away for so long.
    private const float Away = 200;
    private static readonly TimeSpan AwayFor = TimeSpan.FromMinutes(1), Lingers = TimeSpan.FromMinutes(4);
    // The building of the warehouse jobs, and what is in it, by the client's layout of it.
    private const string Warehouse = "object/building/military/shared_pirate_warehouse.iff";
    private const int Hall = 3, RearRoom = 6;

    private readonly List<Npc> mEnemies = [];
    private Npc? mTarget;
    private Building? mBuilding;
    private DateTime? mLeft, mDone;
    private bool mMet, mFuse;

    public Vector3 Place => place;
    public bool IsOver { get; private set; }

    // Its waypoint while the one who comes along waits somewhere for him.
    private string WaitsHere => job.Waypoint;

    protected override async Task Run()
    {
        float facing = MathF.Atan2(owner.WorldPosition.X - place.X, owner.WorldPosition.Z - place.Z);
        if (job.HasBuilding)
        {
            mBuilding = Build(Warehouse, place, facing);
            WorldObject thing = job.Kind == JobKind.Destroy
                ? Put("object/tangible/terminal/shared_terminal_command_console.iff", ("terminal_name", "keypad"), new Place(mBuilding.Room(Hall), new Vector3(0, .1f, -5.8f)))
                : Put("object/tangible/container/drum/shared_large_plain_crate_s01.iff", ("container_name", "large_plain_crate"), new Place(mBuilding.Room(RearRoom), new Vector3(-4.6f, .1f, -4.8f)) { Facing = .8f });
            OnUse(thing, job.Kind == JobKind.Destroy ? LightFuse : Search);
        }
        else
        {
            bool calm = job.Kind is JobKind.Deliver or JobKind.Escort;
            mTarget = await Spawn(job.Target, new Place(0, place) { Facing = facing, Calm = calm, Name = job.TargetName });
            if (mTarget == null)
            {
                IsOver = true;
                return;
            }
            if (calm)
            {
                OnTalk(mTarget, SpokenTo);
            }
            else
            {
                mEnemies.Add(mTarget);
            }
        }
        for (int i = 0; i < job.Helpers; i++)
        {
            if (await Spawn(job.Helper, HelperPlace(i, facing)) is { } helper)
            {
                mEnemies.Add(helper);
            }
        }
        foreach (Npc npc in mEnemies.Append(mTarget).OfType<Npc>().Distinct())
        {
            On("creature_died", _ => Died(npc), npc.Id);
        }
        if (job.Kind == JobKind.Escort)
        {
            On("follower_arrived", _ => Arrived(), mTarget!.Id);
            On("follower_lost", _ => Waits(), mTarget.Id);
            On("follower_found", _ => owner.RemoveWaypoint(WaitsHere), mTarget.Id);
            On("follower_gone", _ => IsOver = true, mTarget.Id);
        }
        while (!IsOver)
        {
            await Delay(TimeSpan.FromSeconds(1));
            Meet();
        }
    }

    // Around the target; at the warehouse two before the door and the others inside.
    private Place HelperPlace(int i, float facing)
    {
        if (mBuilding != null && i >= 2)
        {
            return new Place(mBuilding.Room(Hall), new Vector3(i % 2 == 0 ? -1 : 1, .1f, -1.5f * (i - 1)));
        }
        float angle = mBuilding != null ? facing + (i == 0 ? .35f : -.35f) : facing + 1 + i * 1.6f;
        float distance = mBuilding != null ? 14 : 4;
        return new Place(0, place + new Vector3(MathF.Sin(angle) * distance, 0, MathF.Cos(angle) * distance)) { Facing = facing };
    }

    /// <summary>How far away the owner is now; whoever comes along with him doesn't mind.</summary>
    public void Look(float distance)
    {
        if (mDone is { } done)
        {
            IsOver |= DateTime.UtcNow - done > Lingers;
            return;
        }
        bool with = distance < (job.HasBuilding ? 2 : 1) * Away || mTarget?.Leader != null;
        mLeft = with ? null : mLeft ?? DateTime.UtcNow;
        IsOver |= DateTime.UtcNow - mLeft > AwayFor;
    }

    private void Meet()
    {
        if (mDone != null || !owner.IsReady || owner.IsDead || owner.WorldPosition is var here && Vector3.Distance(here, place) > Met + (mBuilding != null ? 10 : 0))
        {
            return;
        }
        if (!mMet)
        {
            mMet = true;
            if (job.Speaks)
            {
                (mTarget ?? mEnemies.FirstOrDefault())?.Say(job.Text("npc_breech"));
            }
        }
        foreach (Npc enemy in mEnemies.Where(e => !e.IsDead && !e.InCombat))
        {
            enemy.Attack(owner);
        }
    }

    private async Task Over(bool well)
    {
        if (mDone != null)
        {
            return;
        }
        mDone = DateTime.UtcNow;
        await jobs.OverFor(owner, job, mTarget?.WorldPosition ?? place, well);
    }

    private Task Died(Npc npc)
    {
        if (npc == mTarget && job.Kind is JobKind.Deliver or JobKind.Escort)
        {
            return npc == mTarget ? Over(false) : Task.CompletedTask;
        }
        bool done = job.Kind is JobKind.Kill or JobKind.Take && (npc == mTarget || job.All) && (job.All ? mEnemies.All(e => e.IsDead) : mTarget!.IsDead);
        return done ? Over(true) : Task.CompletedTask;
    }

    // Whoever has the same job may do it here: the group stands around him.
    private void SpokenTo(Player who)
    {
        if (!Jobs.IsAtWork(who, job) || (job.Kind == JobKind.Escort && who.Id != owner.Id))
        {
            if (job.Stranger != "")
            {
                mTarget!.Say(job.Giver.Text(job.Stranger), who);
            }
        }
        else if (job.Kind == JobKind.Deliver && !Jobs.HasThing(who, job, job.Carries))
        {
            mTarget!.Say(job.Giver.Text("notit"), who);
        }
        else if (job.Kind == JobKind.Deliver)
        {
            if (who.Id == owner.Id)
            {
                mDone = DateTime.UtcNow;
            }
            mTarget!.Say(job.Text("npc_smuggle"), who);
            _ = jobs.Over(who, job, true);
        }
        else if (mTarget!.Leader == null && mDone == null)
        {
            mTarget.Say(job.Text("npc_takeme"));
            owner.RemoveWaypoint(job.Waypoint);
            owner.AddWaypoint(job.Giver.Series.HomeName, job.Giver.Series.Home, World.Planet, WaypointColor.Green);
            mTarget.Follow(owner, new WorldObject(job.Giver.Series.Building));
        }
    }

    // He can't keep up: he stands there until he is fetched.
    private void Waits()
    {
        mTarget!.Shout("Wait! Not so fast!");
        owner.AddWaypoint(WaitsHere, mTarget.WorldPosition, World.Planet);
    }

    private async Task Arrived()
    {
        Task over = Over(true);
        await Delay(TimeSpan.FromSeconds(10));
        mTarget!.PartWays();
        mTarget.Destroy();
        await over;
        IsOver = true;
    }

    //=========================
    // the warehouse
    //=========================

    private void Search(Player who)
    {
        if (Jobs.IsAtWork(who, job))
        {
            if (who.Id == owner.Id)
            {
                mDone = DateTime.UtcNow;
            }
            _ = jobs.Over(who, job, true);
        }
    }

    private void LightFuse(Player who)
    {
        if (Jobs.IsAtWork(who, job) && !mFuse && mDone == null)
        {
            mFuse = true;
            _ = Fuse();
        }
    }

    // It goes off only when everybody is out.
    private async Task Fuse()
    {
        for (int left = job.Seconds; left > 0; left--)
        {
            if (left == job.Seconds || left is 15 or 10 or <= 5)
            {
                foreach (Player near in Near())
                {
                    near.Tell($"{left}...");
                }
            }
            await Delay(TimeSpan.FromSeconds(1));
        }
        mFuse = false;
        if (Near().Any(p => p.Building == mBuilding!.Id))
        {
            foreach (Player near in Near())
            {
                near.Tell("@theme_park_jabba/bldg_destroy:bldg_destroy");
            }
            return;
        }
        foreach (Player near in Near())
        {
            near.EffectAt("clienteffect/combat_explosion_lair_large.cef", place);
        }
        mBuilding!.Destroy();
        await Over(true);
    }

    private IEnumerable<Player> Near() => World.Players.Where(p => p.IsReady && Vector3.Distance(p.WorldPosition, place) < 100);
}
