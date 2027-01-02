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
/// Jobs that one giver after the other hands out, as in a theme park (docs/JABBA.md, docs/FACTION_PARKS.md), or that
/// somebody in a town has all by himself, a series of his own (docs/GIVERS.md): each job is a quest, the tables quest_series, quest_givers and quest_jobs say what is to be done, and
/// the givers and those they send to speak from the client's own texts. Givers of one series can stand on several
/// planets; a job is done on its giver's.
/// </summary>
[Script]
public sealed class Jobs : Script
{
    private const string Messages = "theme_park/messages";

    /// <summary>A job's quest: at work, back to the giver, back to him with bad news.</summary>
    internal const int AtWork = 1, Return = 2, Lost = 3;

    // What is counted at a job's first step: where it is. Things given for it are counted by their id.
    private const ulong PlaceX = 1, PlaceZ = 2;
    // And, where many have the same jobs, whose it is: his number in persistent_npcs, less what all have.
    private const ulong Whose = 3, PersistentNpcs = 47513000000;
    private const int Offset = 10000;

    // How near one comes to a job before anybody is there.
    private const float InSight = 120, BuildingInSight = 350;
    // Where there is no such place, not even in the open ground that belongs to a town: as much further.
    private const float Further = 800;
    // Those of the group who are so near count too.
    private const float WithHim = 80;
    // How near he is when his client hears of a door into the open, and how far when it has forgotten it.
    private const float DoorInSight = 100, Forgotten = 150;
    private static readonly TimeSpan Look = TimeSpan.FromSeconds(2);

    /// <summary>What the players' answers do (conversation_event_types).</summary>
    private enum Choice
    {
        Take = 47,
        GiveUp = 48,
        Reset = 49,
        LeaveOther = 50,
        KeepFile = 51
    }

    internal sealed record Series(string Name, string Faction, int Standing, bool Members, House Home, string Done)
    {
        /// <summary>Whoever works for one of these works for no other of them at the same time.</summary>
        public bool Single { get; init; }

        /// <summary>Many people have these jobs, each one of them chosen by chance, again and again; nobody works for two of them, in any such series.</summary>
        public bool Street { get; init; }

        /// <summary>The series that has to be done before; "" if none.</summary>
        public string After { get; init; } = "";

        /// <summary>How far off its jobs are, from where its givers are.</summary>
        public float Nearest { get; init; }
        public float Furthest { get; init; }
        public List<Job> Jobs { get; } = [];                // in their order
        public List<Room> Rooms { get; } = [];              // those here
    }

    /// <summary>Where givers are: jobs are around it, whoever is brought along has arrived in the building.</summary>
    internal sealed record House(uint Planet, ulong Building, Vector3 Position, string Name)
    {
        public bool IsHere => Planet == World.PlanetId;

        /// <summary>To whom somebody is brought who comes along.</summary>
        public WorldObject Goal { get; init; } = new(Building);
    }

    /// <summary>
    /// Closed until a giver's jobs are done, or all (giver 0); where only members of a side get work, to all others,
    /// too, and some only to them. Members with the skill get in whatever they have done. Its door by the building's own measure, or in the world if one comes through it from outside.
    /// </summary>
    internal sealed record Room(ulong Cell, ulong Building, int Giver, bool MembersOnly, string Warning, Vector3 Door, bool Outside, string Skill);

    internal sealed record Job(Quest Quest, Giver Giver, int Number, JobKind Kind)
    {
        public ulong Target { get; init; }                  // templates
        public string TargetName { get; init; } = "";
        public ulong Helper { get; init; }
        public int Helpers { get; init; }
        public ulong Other { get; init; }                   // helpers of another kind
        public int Others { get; init; }
        public bool Waits { get; init; }                    // the target doesn't strike first
        public bool All { get; init; }                      // the helpers have to die too
        public bool Speaks { get; init; }
        public string Stranger { get; init; } = "";         // what the target says to others
        public string NotIt { get; init; } = "";            // and when he doesn't get his thing
        public int NotItPage { get; init; }                 // what the giver says then; 0: what he always says
        public bool SaysArrived { get; init; }              // npc_dropoff
        public (int Family, int Type) Brings { get; init; } // back to the giver
        public (int Family, int Type) Carries { get; init; }// to the target
        public string Waypoint { get; init; } = "";
        public string Back { get; init; } = "";             // the waypoint to the giver
        public int More { get; init; }                      // what the target says when he is asked again
        public Vector2? At { get; init; }                   // where it is, if that is always the same place
        public int Seconds { get; init; }

        /// <summary>One of the giver's texts for this job: "npc_breech".</summary>
        public string Text(string key) => Giver.Text($"{key}_{Number}");
        public bool HasBuilding => Kind is JobKind.Destroy or JobKind.Steal;
    }

    private readonly Dictionary<string, Series> mSeries = [];
    private readonly Dictionary<(ulong Player, Job Job), JobSite> mSites = [];
    private readonly Dictionary<(ulong Player, Job Job), Vector3> mPlaces = [];     // kept clear of lairs
    private readonly Dictionary<ulong, DateTime> mWarned = [];
    private readonly Dictionary<(ulong Player, ulong Cell), bool> mShown = [];      // doors into the open, as his client has them

    protected override async Task Run()
    {
        Db.Name series = Db.Table("quest_series"), givers = Db.Table("quest_givers"), jobs = Db.Table("quest_jobs"), rooms = Db.Table("quest_series_rooms");
        // Those of other planets too where nobody works for two at once. Without migration 256 the last ones are those of `without`.
        List<(int Conversation, Keeper Keeper, Series Series)> keepers = [];
        foreach (Row row in await Db.Query($"""
            SELECT s.series, s.faction, s.standing, s.building_id, s.x, s.y, s.z, s.home_name, s.keeper_conversation, s.done_message, s.planet_id, s.members, s.keeper_partly, s.keeper_stranger,
                   (SELECT single FROM {series} k WHERE k.series = s.series), (SELECT needs FROM {series} k WHERE k.series = s.series),
                   (SELECT nearest FROM {series} k WHERE k.series = s.series), (SELECT furthest FROM {series} k WHERE k.series = s.series),
                   (SELECT keeper_quest FROM {series} k WHERE k.series = s.series), (SELECT keeper_over FROM {series} k WHERE k.series = s.series), (SELECT street FROM {series} k WHERE k.series = s.series)
              FROM (SELECT 0 AS single, '' AS needs, 850 AS nearest, 1250 AS furthest, '' AS keeper_quest, 0 AS keeper_over, 0 AS street) without INNER JOIN {series} s
            """))
        {
            Series read = new(row.Text(0), row.Text(1), row.Int(2), row.Int(11) != 0, new House((uint)row.Id(10), row.Id(3), Vector(row, 4), row.Text(7)), row.Text(9))
            {
                Single = row.Int(14) != 0, After = row.Text(15), Nearest = (float)row.Number(16), Furthest = (float)row.Number(17), Street = row.Int(20) != 0
            };
            mSeries[read.Name] = read;
            if (read.Home.IsHere && row.Int(8) != 0)
            {
                keepers.Add((row.Int(8), new Keeper(this) { Partly = row.Int(12), Stranger = row.Int(13), Once = row.Text(18) is { Length: > 0 } once ? new Quest(once) : null, Over = row.Int(19) }, read));
            }
        }
        // One keeper can have the records of several series.
        foreach (IGrouping<int, (int Conversation, Keeper Keeper, Series Series)> one in keepers.GroupBy(k => k.Conversation))
        {
            one.First().Keeper.Series.AddRange(one.Select(k => k.Series));
            Converse(one.Key, one.First().Keeper);
        }
        if (mSeries.Count == 0)
        {
            return;
        }
        Dictionary<int, Giver> byId = [];
        foreach (Row row in await Db.Query($"SELECT giver_id, series, place, conversation_id, text_file, planet_id, building_id, x, y, z, home_name FROM {givers} ORDER BY series, place"))
        {
            if (mSeries.TryGetValue(row.Text(1), out Series? of))
            {
                // on another planet than the series: a place of his own
                House home = row.Id(6) == 0 ? of.Home : new House((uint)row.Id(5), row.Id(6), Vector(row, 7), row.Text(10));
                Giver giver = byId[row.Int(0)] = new Giver(this, of, row.Int(0), row.Int(2), row.Text(4), home);
                if (of.Street)
                {
                    Converse(row.Int(3), new Passer(this, giver));
                }
                else if (home.IsHere)
                {
                    Converse(row.Int(3), giver);
                }
            }
        }
        // Without migration 404 nobody wants to see anything.
        if (await Db.Query($"SELECT 1 FROM information_schema.tables WHERE table_schema = DATABASE() AND table_name = 'quest_giver_wants'") is [_, ..])
        {
            foreach (Row row in await Db.Query($"SELECT giver_id, item_family, item_type, takes FROM {Db.Table("quest_giver_wants")}"))
            {
                if (byId.TryGetValue(row.Int(0), out Giver? giver))
                {
                    giver.Wants = (row.Int(1), row.Int(2));
                    giver.Takes = row.Int(3) != 0;
                }
            }
        }
        foreach (Row row in await Db.Query($"""
            SELECT q.name, j.giver_id, j.number, j.kind, j.target, j.target_name, j.helper, j.helpers, j.all_die, j.speaks, j.stranger,
                   j.brings_family, j.brings_type, j.carries_family, j.carries_type, j.waypoint, j.seconds, j.other, j.others, j.waits, j.not_it, j.not_it_page, j.says_arrived, j.back,
                   (SELECT more FROM {jobs} k WHERE k.quest_id = j.quest_id), (SELECT at_x FROM {jobs} k WHERE k.quest_id = j.quest_id), (SELECT at_z FROM {jobs} k WHERE k.quest_id = j.quest_id)
              FROM (SELECT 0 AS more, NULL AS at_x, NULL AS at_z) without INNER JOIN {jobs} j INNER JOIN {Db.Table("quest_definitions")} q ON (q.quest_id = j.quest_id)
              INNER JOIN {givers} g ON (g.giver_id = j.giver_id) ORDER BY g.series, g.place, j.number
            """))
        {
            if (byId.TryGetValue(row.Int(1), out Giver? giver) && Enum.TryParse(row.Text(3), true, out JobKind kind))
            {
                giver.Series.Jobs.Add(new Job(new Quest(row.Text(0)), giver, row.Int(2), kind)
                {
                    Target = row.Id(4), TargetName = row.Text(5), Helper = row.Id(6), Helpers = row.Int(7), All = row.Int(8) != 0, Speaks = row.Int(9) != 0,
                    Stranger = row.Text(10), Brings = (row.Int(11), row.Int(12)), Carries = (row.Int(13), row.Int(14)), Waypoint = row.Text(15), Seconds = row.Int(16),
                    Other = row.Id(17), Others = row.Int(18), Waits = row.Int(19) != 0, NotIt = row.Text(20), NotItPage = row.Int(21), SaysArrived = row.Int(22) != 0,
                    Back = row.Text(23) is { Length: > 0 } back ? back : giver.Home.Name, More = row.Int(24),
                    At = row.IsNull(25) ? null : new Vector2((float)row.Number(25), (float)row.Number(26))
                });
            }
        }
        // Without migration 255 the last one is that of `without`: nobody's.
        foreach (Row row in await Db.Query($"""
            SELECT r.series, r.cell_id, r.giver_id, r.warning, r.door_x, r.door_y, r.door_z, c.parent_id, r.members_only, r.outside,
                   (SELECT skill FROM {rooms} k WHERE k.series = r.series AND k.cell_id = r.cell_id AND k.door_x = r.door_x AND k.door_z = r.door_z)
              FROM (SELECT '' AS skill) without INNER JOIN {rooms} r INNER JOIN {Db.Table("cells")} c ON (c.id = r.cell_id) INNER JOIN {Db.Table("buildings")} b ON (b.id = c.parent_id) WHERE b.planet_id = {World.PlanetId}
            """))
        {
            mSeries.GetValueOrDefault(row.Text(0))?.Rooms.Add(new Room(row.Id(1), row.Id(7), row.Int(2), row.Int(8) != 0, row.Text(3), Vector(row, 4), row.Int(9) != 0, row.Text(10)));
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

    // Where only members of a side get work: he has to take part in the war, whether openly or not.
    private static bool IsMember(Player player, Series series) => !series.Members || (player.Side == series.Faction && !player.OnLeave);

    // Whom a giver talks work with.
    private static bool IsWelcome(Player player, Series series) => series.Faction == "" || player.Standing(series.Faction) >= series.Standing;

    // Whether he has done what comes before.
    private bool IsReadyFor(Player player, Series series) => series.After == "" || (mSeries.GetValueOrDefault(series.After) is { } before && Next(player, before) == null);

    // Whom else he works for, wherever that is.
    private IEnumerable<Job> ForOthers(Player player, Series series) => !series.Single ? []
        : mSeries.Values.Where(s => s.Single && s != series).SelectMany(s => s.Jobs).Where(j => j.Quest.StepOf(player) > 0);

    // The jobs that he is at here.
    private IEnumerable<Job> At(Player player) => mSeries.Values.SelectMany(s => s.Jobs).Where(j => IsAtWork(player, j) && HomeOf(player, j).IsHere);

    private static readonly House mNowhere = new(uint.MaxValue, 0, default, "");

    /// <summary>Where his job's giver is. One of many: he may be on another planet.</summary>
    internal static House HomeOf(Player player, Job job)
    {
        if (!job.Giver.Series.Street)
        {
            return job.Giver.Home;
        }
        Npc giver = new(PersistentNpcs + (ulong)(job.Quest.Of(player)?.Counted(Whose) ?? 0));
        return giver.Exists ? new House(World.PlanetId, giver.Building, giver.WorldPosition, "") { Goal = giver } : mNowhere;
    }

    // The job from one of many that he has, wherever.
    private Job? FromStreet(Player player) => mSeries.Values.Where(s => s.Street).SelectMany(s => s.Jobs).FirstOrDefault(j => j.Quest.StepOf(player) > 0);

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

    internal async Task Take(Player player, Job job, Npc? giver = null, Vector3? place = null)
    {
        if (!await job.Quest.Start(player, AtWork))
        {
            return;
        }
        if (giver != null)
        {
            job.Quest.Count(player, Whose, (int)(giver.Id - PersistentNpcs));
        }
        Leave(player.Id, job);                              // where he has done it before
        if (job.Carries.Type != 0)
        {
            await Hand(player, job, job.Carries);
        }
        Find(player, job, place);
    }

    private static async Task Hand(Player player, Job job, (int Family, int Type) what)
    {
        if (await player.Receive(what.Family, what.Type) is { } thing)
        {
            job.Quest.Count(player, thing.Id);
        }
    }

    // Where the job is: chosen once, and kept with it.
    private Vector3? Find(Player player, Job job, Vector3? chosen = null)
    {
        if (PlaceOf(player, job) is { } known)
        {
            return known;
        }
        Vector3? found = chosen ?? (job.At is { } at ? new Vector3(at.X, 0, at.Y) : PlaceNear(HomeOf(player, job).Position, job.Giver.Series));
        if (found is not { } place)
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

    private static Vector3? PlaceNear(Vector3 from, Series series) => World.ClearGround(from, series.Nearest, series.Furthest)
        ?? (series.Single || series.Street ? World.ClearGround(from, series.Nearest, series.Furthest, true) ?? World.ClearGround(from, series.Furthest, series.Furthest + Further) : null);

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
        player.RemoveWaypoint(job.Back);
        Leave(player.Id, job);
    }

    /// <summary>The work is done, or has gone wrong: back to the giver.</summary>
    internal async Task Over(Player player, Job job, bool well)
    {
        if (!IsAtWork(player, job))
        {
            return;
        }
        Series series = job.Giver.Series;
        if (series.Street && !well)
        {
            // None of them has a word for it: it is over.
            Clear(player, job);
            if (await job.Quest.Fail(player))
            {
                player.Tell(new Message(Messages, "generic_fail_message"));
            }
            return;
        }
        Item[] before = [.. Things(player, job)];
        House home = HomeOf(player, job);
        if (!await job.Quest.Advance(player, well ? Return : Lost))
        {
            return;
        }
        // What was counted is forgotten with the step.
        if (series.Street && home.IsHere)
        {
            job.Quest.Count(player, Whose, (int)(home.Goal.Id - PersistentNpcs));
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
        player.AddWaypoint(job.Back, home.Position, World.Planet, WaypointColor.Green);
        string[] done = (well ? series.Done : "generic_fail_message").Split(':');
        player.Tell(new Message(done.Length > 1 ? done[0] : Messages, done[^1]));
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
            return job.NotItPage > 0 ? job.NotItPage : Giver.Page.Of(job.Giver, Giver.Page.NotIt);
        }
        IReadOnlyList<Reward> rewards = job.Quest.Rewards(Return);
        bool item = rewards.Any(r => r.Kind == RewardKind.Item);
        if (item && !player.HasRoomFor(job.Quest.MostThings(Return)))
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
            player.RemoveWaypoint(job.Back);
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
        ShowDoors(player);
        Warn(player);
        foreach (Job job in At(player))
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
            JobSite site = mSites[(player.Id, job)] = new JobSite(this, player, job, HomeOf(player, job), place);
            Start(site);
        }
    }

    // Somebody comes into the zone, or these scripts do. Who was on the way with him and isn't
    // any more is where he was fetched.
    private void Back(Player player)
    {
        foreach ((ulong, ulong) door in mShown.Keys.Where(k => k.Player == player.Id).ToArray())
        {
            mShown.Remove(door);
        }
        ShowRooms(player);
        foreach (Job job in At(player).Where(j => j.Kind == JobKind.Escort))
        {
            if (!mSites.ContainsKey((player.Id, job)) && PlaceOf(player, job) is { } place)
            {
                player.RemoveWaypoint(job.Back);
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

    private static bool IsOpen(Player player, Series series, Room room) => IsMember(player, series)
        && (room.MembersOnly || (room.Skill != "" && player.HasSkill(room.Skill)) || (room.Giver == 0 ? Next(player, series) == null
            : series.Jobs.Where(j => j.Giver.Id == room.Giver).All(j => j.Quest.Of(player) is { State: QuestState.Done })));

    private void ShowRooms(Player player)
    {
        ulong building = player.Building;
        foreach ((Series series, Room room) in RoomsWhere(r => r.Building == building && building != 0))
        {
            player.OpenRoom(room.Cell, IsOpen(player, series, room));
        }
    }

    private IEnumerable<(Series, Room)> RoomsWhere(Func<Room, bool> wanted) => mSeries.Values.SelectMany(s => s.Rooms.Where(wanted).Select(r => (s, r)));

    // Doors into the open: the client has to know of them before he is at them, and again when he comes back
    // from so far away that it has forgotten the building.
    private void ShowDoors(Player player)
    {
        if (player.Parent != 0 || !player.IsReady)
        {
            return;
        }
        Vector3 here = player.Position;
        foreach ((Series series, Room room) in RoomsWhere(r => r.Outside))
        {
            float distance = Vector3.Distance(room.Door, here);
            if (distance > Forgotten)
            {
                mShown.Remove((player.Id, room.Cell));
            }
            else if (distance < DoorInSight && IsOpen(player, series, room) is var open && (!mShown.TryGetValue((player.Id, room.Cell), out bool shown) || shown != open))
            {
                mShown[(player.Id, room.Cell)] = open;
                player.OpenRoom(room.Cell, open);
            }
        }
    }

    private void Entered(Player player, ulong cell, ulong building, ulong from)
    {
        if (!RoomsWhere(r => r.Building == building).Any() || !QuestBook.IsReady(player))
        {
            return;
        }
        if (from == 0)
        {
            ShowRooms(player);
        }
        // a client that has gone in all the same
        if (RoomsWhere(r => r.Cell == cell).FirstOrDefault(r => !IsOpen(player, r.Item1, r.Item2)) is ({ } series, { } room))
        {
            player.Move(0, (series.Jobs.Select(j => j.Giver.Home).FirstOrDefault(h => h.Building == building) ?? series.Home).Position);
            player.Tell(room.Warning);
        }
    }

    // The client stops him at the door, without a word.
    private void Warn(Player player)
    {
        if (mWarned.TryGetValue(player.Id, out DateTime last) && DateTime.UtcNow - last < TimeSpan.FromSeconds(15))
        {
            return;
        }
        ulong building = player.Building;
        bool outside = player.Parent == 0;
        Vector3 here = player.Position;
        if (RoomsWhere(r => r.Outside == outside && (outside || r.Building == building) && Vector3.Distance(r.Door, here) < (outside ? 5 : 2.5f))
            .FirstOrDefault(r => !IsOpen(player, r.Item1, r.Item2)) is ({ }, { } room))
        {
            mWarned[player.Id] = DateTime.UtcNow;
            player.Tell(room.Warning);
        }
    }

    //=========================
    // the talk
    //=========================

    /// <summary>Who hands out jobs. His pages: seven for each job, by its number with him, and six more; seven where only members get work.</summary>
    internal sealed class Giver(Jobs jobs, Series series, int id, int place, string file, House home) : IConversation
    {
        public Series Series => series;
        public int Id => id;
        public House Home => home;

        public static class Page
        {
            public const int Offer = 1, Accepted = 2, Declined = 3, More = 4, StillAtIt = 5, Failed = 6, Reward = 7;
            private const int EachJob = 7;
            public static int Of(Job job, int page) => (job.Number - 1) * EachJob + page;

            // after those of all his jobs
            public const int NotYet = 1, Next = 2, NoStanding = 3, Busy = 4, NotIt = 6, Stranger = 7;
            public static int Of(Giver giver, int page) => giver.Series.Jobs.Count(j => j.Giver == giver) * EachJob + page;
        }

        public string Text(string key) => $"@{file}:{key}";

        /// <summary>What one has to show before the first job; (0, 0): nothing. Some keep it (quest_giver_wants).</summary>
        public (int Family, int Type) Wants { get; set; }
        public bool Takes { get; set; }

        private bool IsFirst(Job job) => series.Jobs.First(j => j.Giver == this) == job;

        // once he has had the job he has shown it
        private bool HasSeen(Player player, Job job) => Wants.Type == 0 || !IsFirst(job) || job.Quest.Of(player) != null || player.Has(Wants.Family, Wants.Type);

        public int Greeting(Player player, Npc npc)
        {
            if (!QuestBook.IsReady(player) || series.Jobs.Count == 0)
            {
                return 0;
            }
            if (!IsMember(player, series))
            {
                return Page.Of(this, Page.Stranger);
            }
            if (!IsWelcome(player, series))
            {
                return Page.Of(this, Page.NoStanding);
            }
            if (Jobs.Next(player, series) is not { } job || job.Giver.Place > place)
            {
                return Page.Of(this, Page.Next);
            }
            if (job.Giver.Place < place || !jobs.IsReadyFor(player, series))
            {
                return Page.Of(this, Page.NotYet);
            }
            if (!HasSeen(player, job))
            {
                return Page.Of(this, Page.NotYet);
            }
            if (job.Quest.StepOf(player) == 0 && jobs.ForOthers(player, series).Any())
            {
                return Page.Of(this, Page.Busy);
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
                case Choice.Take when !HasSeen(player, job):
                    return 0;
                case Choice.Take:
                    if (Takes && IsFirst(job) && job.Quest.Of(player) == null)
                    {
                        _ = Carried.TakeOne(player, Wants.Type);
                    }
                    _ = jobs.Take(player, job);
                    break;
                case Choice.GiveUp when job.Quest.StepOf(player) > 0:
                    jobs.GiveUp(player, job);
                    break;
                case Choice.LeaveOther:
                    foreach (Job other in jobs.ForOthers(player, series).ToArray())
                    {
                        jobs.GiveUp(player, other);
                    }
                    break;
            }
            return page;
        }

        internal int Place => place;
    }

    /// <summary>
    /// One of many who have the same jobs (Series.Street): each time one of them by chance. His pages: seven for each job, the sixth when he doesn't know where it
    /// is, and then somebody else's, get to it, let off.
    /// </summary>
    private sealed class Passer(Jobs jobs, Giver giver) : IConversation
    {
        private const int NoPlace = 6, Busy = 1;
        private readonly Dictionary<ulong, (ulong Npc, Job Job)> mOffers = [];

        private Series Series => giver.Series;

        private static bool IsHis(Player player, Npc npc, Job job) => HomeOf(player, job).Goal.Id == npc.Id;

        public int Greeting(Player player, Npc npc)
        {
            if (!QuestBook.IsReady(player) || Series.Jobs.Count == 0)
            {
                return 0;
            }
            if (jobs.FromStreet(player) is { } has)
            {
                return has.Giver != giver || !(IsHis(player, npc, has) || (has.Quest.Of(player)?.Counted(Whose) ?? 0) == 0) ? Giver.Page.Of(giver, Busy)
                    : has.Quest.StepOf(player) == Return ? jobs.Reward(player, has) : Giver.Page.Of(has, Giver.Page.StillAtIt);
            }
            // not the one he has just turned down
            Job[] others = [.. Series.Jobs.Where(j => mOffers.GetValueOrDefault(player.Id).Job != j)];
            Job job = others.Length > 0 ? others[Random.Shared.Next(others.Length)] : Series.Jobs[0];
            mOffers[player.Id] = (npc.Id, job);
            return Giver.Page.Of(job, Giver.Page.Offer);
        }

        public int Answered(Player player, Npc npc, int answer, int page)
        {
            switch ((Choice)answer)
            {
                case Choice.Take:
                    if (jobs.FromStreet(player) != null || mOffers.GetValueOrDefault(player.Id) is not { Job: { } job } offer || offer.Npc != npc.Id)
                    {
                        return 0;
                    }
                    if (job.Carries.Type != 0 && !player.HasRoomFor(1))
                    {
                        player.Tell(new Message(Messages, "item_create_fail"));
                        return 0;
                    }
                    if (PlaceNear(npc.WorldPosition, Series) is not { } place)
                    {
                        return Giver.Page.Of(job, NoPlace);
                    }
                    _ = jobs.Take(player, job, npc, place);
                    break;
                case Choice.GiveUp when jobs.FromStreet(player) is { } has && has.Giver == giver:
                    jobs.GiveUp(player, has);
                    break;
            }
            return page;
        }
    }

    /// <summary>Who keeps the records of one or more series: he lets somebody begin anew.</summary>
    private sealed class Keeper(Jobs jobs) : IConversation
    {
        private const int Nothing = 1, Ask = 2;

        public List<Series> Series { get; } = [];

        /// <summary>What he says to who isn't through yet, and to who gets no work here; 0: the same as to others.</summary>
        public int Partly { get; init; }
        public int Stranger { get; init; }

        /// <summary>Where one can decide only once: the quest that remembers it, and what he says from then on.</summary>
        public Quest? Once { get; init; }
        public int Over { get; init; }

        public int Greeting(Player player, Npc npc) => !QuestBook.IsReady(player) ? 0
            : Stranger > 0 && !Series.Any(s => IsMember(player, s)) ? Stranger
            : Once?.Of(player) is { State: QuestState.Done } ? Over
            : !Series.SelectMany(s => s.Jobs).Any(j => j.Quest.Of(player) is { } q && (q.State == QuestState.Active || q.TimesDone > 0)) ? Nothing
            : Partly > 0 && Series.Any(s => Jobs.Next(player, s) != null) ? Partly : Ask;

        public int Answered(Player player, Npc npc, int answer, int page)
        {
            if ((Choice)answer is Choice.Reset or Choice.KeepFile)
            {
                _ = Decided(player, (Choice)answer == Choice.Reset);
            }
            return page;
        }

        private async Task Decided(Player player, bool anew)
        {
            if (Once != null && !(await Once.Start(player) && await Once.Finish(player)))
            {
                return;
            }
            foreach (Job job in anew ? Series.SelectMany(s => s.Jobs) : [])
            {
                if (job.Quest.StepOf(player) > 0)
                {
                    jobs.Clear(player, job);
                    await job.Quest.Abandon(player);
                }
                if (job.Quest.Of(player) != null)
                {
                    await job.Quest.Forget(player);
                }
            }
            jobs.ShowRooms(player);
        }
    }
}

/// <summary>Where a job is done, and who is there; as long as somebody is near who has it.</summary>
internal sealed class JobSite(Jobs jobs, Player owner, Jobs.Job job, Jobs.House house, Vector3 place) : Script
{
    // Those who wait for him speak and strike at this distance.
    private const float Met = 22;
    // Whoever comes along to somebody in a town has arrived so near to him, in his house or before it.
    private const float There = 10;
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
    private int mMore;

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
        for (int i = 0; i < job.Helpers + job.Others; i++)
        {
            if (await Spawn(i < job.Helpers ? job.Helper : job.Other, HelperPlace(i, facing)) is { } helper)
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
            Vector3 home = house.Position;
            if ((job.Giver.Series.Single || job.Giver.Series.Street) && mDone == null && mTarget?.Leader?.Id == owner.Id && Vector3.Distance(owner.WorldPosition, home) < There && Vector3.Distance(mTarget.WorldPosition, home) < There)
            {
                _ = Arrived();
            }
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
        foreach (Npc enemy in mEnemies.Where(e => !e.IsDead && !e.InCombat && (!job.Waits || e != mTarget)))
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
        if (who.Id == owner.Id && mMore < job.More && (mDone != null || mTarget!.Leader != null))
        {
            mTarget!.Say(job.Text($"npc_more_{++mMore}"), who);
        }
        else if (!Jobs.IsAtWork(who, job) || (job.Kind == JobKind.Escort && who.Id != owner.Id))
        {
            if (job.Stranger != "")
            {
                mTarget!.Say(job.Giver.Text(job.Stranger), who);
            }
        }
        else if (job.Kind == JobKind.Deliver && !Jobs.HasThing(who, job, job.Carries))
        {
            mTarget!.Say(job.Giver.Text(job.NotIt == "" ? "notit" : job.NotIt), who);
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
            if (job.Speaks)
            {
                mTarget.Say(job.Text("npc_takeme"));    // an animal just comes along
            }
            owner.RemoveWaypoint(job.Waypoint);
            owner.AddWaypoint(job.Back, house.Position, World.Planet, WaypointColor.Green);
            mTarget.Follow(owner, house.Goal);
        }
    }

    // He can't keep up: he stands there until he is fetched.
    private void Waits()
    {
        if (mDone != null)
        {
            return;                             // he has arrived already
        }
        mTarget!.Shout("Wait! Not so fast!");
        owner.AddWaypoint(WaitsHere, mTarget.WorldPosition, World.Planet);
    }

    private async Task Arrived()
    {
        if (mDone != null)
        {
            return;
        }
        Task over = Over(true);
        if (job.SaysArrived)
        {
            mTarget!.Say(job.Text("npc_dropoff"));
        }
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
