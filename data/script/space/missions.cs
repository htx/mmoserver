using System.Numerics;

namespace Scripts.Space;

/// <summary>What there is to do (space_missions.kind).</summary>
internal enum MissionKind
{
    /// <summary>From one point to the next.</summary>
    Patrol,

    /// <summary>Some attack the player where he is; he destroys them all.</summary>
    Ambush,

    /// <summary>So many of a kind, wherever they are in this space.</summary>
    Destroy,

    /// <summary>A ship is met, and flown with to the end of its way.</summary>
    Escort,

    /// <summary>One ship among its guards, before it gets away.</summary>
    Assassinate,

    /// <summary>A ship is found, disabled and looked into; perhaps one docks with it, too, and takes what it has (cargo.cs).</summary>
    Inspect,

    /// <summary>A ship is disabled and captured, and flown with to the end of its way.</summary>
    Recovery,

    /// <summary>The pilot holds a place for a while.</summary>
    Survival,

    /// <summary>He docks with a ship and then with another one, which gets what the first gave him (flights.cs).</summary>
    Delivery,

    /// <summary>The same without the first: he has it already.</summary>
    Bring,

    /// <summary>A ship that can't fly any more: he docks with it, and flies with it to the end of its way.</summary>
    Rescue,

    /// <summary>Ships of his side and of the other meet, and he helps his.</summary>
    Battle,

    /// <summary>
    /// Duties (duties.cs), which go on until the pilot has had enough: wave after wave, one ship after the other to be brought home, to be captured, to be
    /// rescued. Each time it gets a bit harder.
    /// </summary>
    DestroyDuty,
    EscortDuty,
    RecoveryDuty,
    RescueDuty
}

/// <summary>A ship of a mission (space_mission_ships); the wave of an escort's attackers, or the place of those to destroy.</summary>
internal sealed record MissionShip(int Wave, string Role, string Kit, int Count);

/// <summary>One mission in space: a quest of the client's, "spacequest/...", with its texts and what the tables say about it.</summary>
internal sealed class Mission(Row row)
{
    public string Name { get; } = row.Text(0);
    public MissionKind Kind { get; } = Enum.Parse<MissionKind>(row.Text(1), true);
    public string Zone { get; } = row.Text(2);
    public string Next { get; } = row.Text(3);
    public string Again { get; } = row.Text(4);
    public int Goal { get; } = row.Int(5);
    public int Attackers { get; } = row.Int(6);
    public TimeSpan Pause { get; } = TimeSpan.FromSeconds(row.Number(7));
    public string Cargo { get; } = row.Text(10);
    public TimeSpan Lasts { get; } = TimeSpan.FromSeconds(row.Number(11));

    /// <summary>A delivery that ends in another system: from this step of the journal on it goes on there.</summary>
    public string ToZone { get; } = row.Text(12);
    public const int Delivers = 4;

    /// <summary>A duty: credits for each ship destroyed, or for each that is brought home; and how many waves there are at a place, or on the way.</summary>
    public int Pay { get; } = row.Int(13);
    public int Waves { get; } = row.Int(14);
    public bool IsDuty => Kind >= MissionKind.DestroyDuty;

    public string ZoneAt(int step) => ToZone != "" && step >= Delivers ? ToZone : Zone;
    public string[] Prey { get; } = row.Text(8).Split(' ', StringSplitOptions.RemoveEmptyEntries);
    private readonly HashSet<string> mWords = [.. row.Text(9).Split(' ', StringSplitOptions.RemoveEmptyEntries)];

    public List<Vector3> Points { get; } = [];
    public List<MissionShip> Ships { get; } = [];
    public Quest Quest { get; } = new(row.Text(0));

    /// <summary>The task of the client's journal that is done in space: the first says where to fly.</summary>
    public int Work => Kind switch { MissionKind.Ambush => 1, MissionKind.Patrol => 3, _ => 2 };

    public bool Has(string key) => mWords.Contains(key) || mWords.Contains(key + "*");

    /// <summary>Some of the client's texts don't say who speaks: another text of the file does it for them.</summary>
    public string Speaker { get; } = row.Text(9).Split(' ').Contains("quest_update") ? "quest_update" : "duty_update";
    public bool NeedsSpeaker(string key) => mWords.Contains(key + "*") && Has(Speaker);
}

/// <summary>
/// How far a pilot is with an assignment: he goes to somebody on the ground (<see cref="Errand"/>, errands.cs), has heard him out and goes back to his
/// trainer; he flies; he goes back to report. The first two only if there is an errand.
/// </summary>
internal enum Stage { None, ToSomebody, Told, AtWork, Back }

/// <summary>A pilot's assignment: what his trainer gives, one mission in space or more after each other, and how many of the trainer's skills he has before (pilot_missions).</summary>
internal sealed record Assignment(ulong Trainer, int Number, Quest Quest, string First, string Report, int Skills)
{
    /// <summary>To whom the pilot goes before he flies.</summary>
    public Errand? Errand { get; init; }

    // Most begin in space, and have two steps; with an errand there are two before. A quest pays only for steps after those it has paid for.
    private int Before => Errand == null ? 2 : 0;

    public Stage StageOf(Player player) => Quest.StepOf(player) is > 0 and int step ? (Stage)(step + Before) : Stage.None;
    public int StepOf(Stage stage) => (int)stage - Before;
}

/// <summary>Somebody whom a pilot speaks to for his trainer (pilot_errands): the page of his conversation it begins with, and where he is.</summary>
internal sealed record Errand(ulong Npc, int Conversation, int Page, string Name, string Planet, Vector3 Place);

internal sealed class MissionBook
{
    public Dictionary<string, Mission> Missions { get; } = [];
    public List<Assignment> Assignments { get; } = [];

    public static async Task<MissionBook> Read()
    {
        MissionBook book = new();
        foreach (Row row in await Db.Query($"SELECT mission, kind, zone, next, again, goal, attackers, pause_seconds, prey, words, cargo, seconds, to_zone, pay, waves FROM {Db.Table("space_missions")}"))
        {
            book.Missions[row.Text(0)] = new Mission(row);
        }
        foreach (Row row in await Db.Query($"SELECT mission, x, y, z FROM {Db.Table("space_mission_points")} ORDER BY mission, number"))
        {
            book.Missions.GetValueOrDefault(row.Text(0))?.Points.Add(new((float)row.Number(1), (float)row.Number(2), (float)row.Number(3)));
        }
        foreach (Row row in await Db.Query($"SELECT mission, wave, role, kit, ships FROM {Db.Table("space_mission_ships")} ORDER BY mission, wave, role, kit"))
        {
            book.Missions.GetValueOrDefault(row.Text(0))?.Ships.Add(new(row.Int(1), row.Text(2), row.Text(3), row.Int(4)));
        }
        Dictionary<string, Errand> errands = [];
        foreach (Row row in await Db.Query($"SELECT quest, npc, conversation, page, name, planet, x, y, z FROM {Db.Table("pilot_errands")}"))
        {
            errands[row.Text(0)] = new(row.Id(1), row.Int(2), row.Int(3), row.Text(4), row.Text(5), new((float)row.Number(6), (float)row.Number(7), (float)row.Number(8)));
        }
        foreach (Row row in await Db.Query($"SELECT trainer, number, quest, first, report, skills FROM {Db.Table("pilot_missions")} ORDER BY trainer, number"))
        {
            book.Assignments.Add(new(row.Id(0), row.Int(1), new Quest(row.Text(2)), row.Text(3), row.Text(4), row.Int(5)) { Errand = errands.GetValueOrDefault(row.Text(2)) });
        }
        return book;
    }

    /// <summary>The missions of an assignment: those after each other, and those that come in their place when one is lost.</summary>
    public IReadOnlyList<Mission> Of(Assignment assignment)
    {
        List<Mission> all = [];
        void Add(string name)
        {
            for (; Missions.TryGetValue(name, out Mission? mission) && !all.Contains(mission); name = mission.Next)
            {
                all.Add(mission);
                if (mission.Again != mission.Name)
                {
                    Add(mission.Again);
                }
            }
        }
        Add(assignment.First);
        return all;
    }

    /// <summary>The one whose turn it is, by what he has done since he took the assignment. Null: he has done all.</summary>
    public Mission? NextOf(Assignment assignment, Player player)
    {
        DateTimeOffset since = assignment.Quest.Of(player)!.TakenAt;
        HashSet<Mission> been = [];
        for (string name = assignment.First; Missions.TryGetValue(name, out Mission? mission);)
        {
            been.Add(mission);
            QuestState state = mission.Quest.Of(player) is { } log && log.FinishedAt >= since ? log.State : QuestState.None;
            if (state == QuestState.Failed && Missions.TryGetValue(mission.Again, out Mission? other) && !been.Contains(other))
            {
                name = mission.Again;
            }
            else if (state == QuestState.Done)
            {
                name = mission.Next;
            }
            else
            {
                return mission;
            }
        }
        return null;
    }

    /// <summary>The duties a pilot has taken.</summary>
    public IEnumerable<Mission> Duties(Player player) => Missions.Values.Where(m => m.IsDuty && m.Quest.StepOf(player) > 0);

    /// <summary>A duty ends where the pilot leaves the system: by landing, a jump or the escape pod ("You can return to the ground at any time").</summary>
    public void EndDuties(Player player, bool all = false)
    {
        foreach (Mission duty in Duties(player).Where(d => all || (d.Quest.StepOf(player) >= d.Work && d.Zone != World.Planet)).ToArray())
        {
            _ = duty.Quest.Abandon(player);
            Flight.Wipe(player, duty);
            player.Tell(new Message("space/quest", "duty_aborted") { OtherKey = (duty.Name, "title") });
        }
    }

    /// <summary>He has an assignment: no duty beside it.</summary>
    public bool IsBusy(Player player) => Assignments.Any(a => a.StageOf(player) != Stage.None);

    /// <summary>One duty at a time; the one he has ends with it.</summary>
    public bool TakeDuty(Player player, string name)
    {
        if (!Missions.TryGetValue(name, out Mission? duty) || IsBusy(player))
        {
            return false;
        }
        if (duty.Quest.StepOf(player) > 0)
        {
            player.Tell(new Message("space/quest", "duty_already"));
            return true;
        }
        EndDuties(player, true);
        _ = Start(player, duty);
        return true;
    }

    private static async Task Start(Player player, Mission duty)
    {
        if (await duty.Quest.Start(player))
        {
            player.Tell(new Message("space/quest", "duty_received") { OtherKey = (duty.Name, "title") });
            player.Play("sound/music_mission_accepted.snd");
        }
    }

    public Assignment? OfPlayer(Player player, Mission mission) =>
        Assignments.FirstOrDefault(a => a.StageOf(player) == Stage.AtWork && Of(a).Contains(mission));
}

/// <summary>
/// The pilots' missions in this space (docs/SPACE.md, "Missions"). Each is a quest of the client's journal; when it is done the next of the
/// assignment begins, and after the last the pilot reports to his trainer (trainers.cs). Who fails gets another try. What is begun in space and not
/// finished begins anew when the pilot is back.
/// </summary>
[Script]
public sealed class Missions : Script
{
    private static readonly TimeSpan mAgainAfter = TimeSpan.FromSeconds(15);

    private readonly Dictionary<ulong, List<Flight>> mFlights = [];
    private MissionBook mBook = new();

    protected override async Task Run()
    {
        mBook = await MissionBook.Read();
        On("quests_loaded", e => Begin(new Player(e.Subject)));
        On("quest_started", e => Begin(new Player(e.Subject), true));
        On("player_left_zone", e => { mFlights.Remove(e.Subject); });
        On("ship_destroyed", e =>
        {
            foreach (Flight flight in mFlights.Values.SelectMany(f => f).ToArray())
            {
                flight.Destroyed(e);
            }
        });
        On("ship_lost", e => Lost(e.Subject));
        On("ship_ejected", e => Lost(e.Subject, true));
        foreach (Player player in World.Players.Where(QuestBook.IsReady))
        {
            Begin(player);
        }
        Log($"{mBook.Missions.Values.Count(m => m.Zone == World.Planet)} missions");
    }

    private void Begin(Player player, bool here = false)
    {
        mBook.EndDuties(player);
        // The next one couldn't be given: the pilot had left, or the zone was stopped.
        foreach (Assignment assignment in mBook.Assignments.Where(a => a.StageOf(player) == Stage.AtWork))
        {
            IReadOnlyList<Mission> missions = mBook.Of(assignment);
            if (missions.Count > 0 && missions[0].Zone == World.Planet && missions.All(m => m.Quest.StepOf(player) == 0))
            {
                Mission? next = mBook.NextOf(assignment, player);
                _ = next != null ? next.Quest.Start(player) : assignment.Quest.Advance(player, assignment.StepOf(Stage.Back));
            }
        }

        foreach (Mission mission in mBook.Missions.Values.Where(m => m.Quest.StepOf(player) is > 0 and int step && m.ZoneAt(step) == World.Planet))
        {
            if (!mFlights.TryGetValue(player.Id, out List<Flight>? flights))
            {
                mFlights[player.Id] = flights = [];
            }
            if (flights.All(f => f.Mission != mission))
            {
                Flight flight = Flight.For(player, mission, this);
                flight.TakenHere = here;
                flights.Add(flight);
                Start(flight);
            }
        }
    }

    // His ship is gone, and he is brought to the station or home.
    private void Lost(ulong player, bool leaves = false)
    {
        foreach (Flight flight in mFlights.GetValueOrDefault(player)?.ToArray() ?? [])
        {
            if (flight.Begun)
            {
                _ = Over(flight, false, leaves);
            }
        }
    }

    // Whoever leaves gets it again at once: it is in his journal then.
    internal async Task Over(Flight flight, bool won, bool leaves = false)
    {
        Player player = flight.Player;
        Mission mission = flight.Mission;
        if (!(mFlights.GetValueOrDefault(player.Id)?.Contains(flight) ?? false) || flight.IsOver)
        {
            return;
        }
        flight.IsOver = true;
        End(flight);
        flight.Clear();

        if (won)
        {
            Assignment? assignment = mBook.OfPlayer(player, mission);
            if (!await mission.Quest.Finish(player))
            {
                mFlights.GetValueOrDefault(player.Id)?.Remove(flight);
                return;
            }
            flight.Tell("quest_won", "title");
            mFlights.GetValueOrDefault(player.Id)?.Remove(flight);
            if (mBook.Missions.TryGetValue(mission.Next, out Mission? next))
            {
                flight.Say("split_quest_alert");
                await next.Quest.Start(player);
            }
            else if (assignment != null)
            {
                player.Play("sound/music_mission_complete.snd");
                await assignment.Quest.Advance(player, assignment.StepOf(Stage.Back));
            }
            return;
        }

        await mission.Quest.Fail(player);
        flight.Tell("quest_failed", "title");
        mFlights.GetValueOrDefault(player.Id)?.Remove(flight);
        if (!leaves)
        {
            await Delay(mAgainAfter);
        }
        else if (mission.IsDuty)
        {
            return;     // he has had enough of it
        }
        if ((mission.IsDuty || mBook.OfPlayer(player, mission) != null) && mBook.Missions.TryGetValue(mission.Again, out Mission? again))
        {
            if (again != mission && mission.Has("split_quest_alert_fail"))
            {
                flight.Say("split_quest_alert_fail");
            }
            else if (mission.Next == "")     // else it is what is said before the next one
            {
                flight.Say("split_quest_alert");
            }
            await again.Quest.Start(player);
        }
    }
}

/// <summary>One pilot on one mission.</summary>
internal abstract class Flight(Player player, Mission mission, Missions missions) : PlayerScript(player)
{
    protected const string Frames = "space/quest";
    protected static readonly TimeSpan Second = TimeSpan.FromSeconds(1);

    public Mission Mission { get; } = mission;
    public bool Begun { get; private set; }
    public bool IsOver { get; set; }

    /// <summary>In space, not at the trainer's.</summary>
    public bool TakenHere { get; set; }

    protected string File { get; } = mission.Name;
    private readonly HashSet<string> mWaypoints = [];
    private Vector3 mHere;

    public static Flight For(Player player, Mission mission, Missions missions) => mission.Kind switch
    {
        MissionKind.Patrol => new PatrolFlight(player, mission, missions),
        MissionKind.Ambush => new AmbushFlight(player, mission, missions),
        MissionKind.Destroy => new DestroyFlight(player, mission, missions),
        MissionKind.Escort => new EscortFlight(player, mission, missions),
        MissionKind.Inspect => new InspectFlight(player, mission, missions),
        MissionKind.Recovery => new RecoveryFlight(player, mission, missions),
        MissionKind.Survival => new SurvivalFlight(player, mission, missions),
        MissionKind.Delivery or MissionKind.Bring => new DeliveryFlight(player, mission, missions),
        MissionKind.Rescue => new RescueFlight(player, mission, missions),
        MissionKind.Battle => new BattleFlight(player, mission, missions),
        MissionKind.DestroyDuty => new DestroyDuty(player, mission, missions),
        MissionKind.EscortDuty => new EscortDuty(player, mission, missions),
        MissionKind.RecoveryDuty => new RecoveryDuty(player, mission, missions),
        MissionKind.RescueDuty => new RescueDuty(player, mission, missions),
        _ => new AssassinationFlight(player, mission, missions)
    };

    protected override async Task Run()
    {
        // he may be a guest aboard somebody else's ship, at the station with a wreck, or in a ship that isn't for missions
        for (bool told = false; !Player.IsReady || !Player.Ships.ForMissions;)
        {
            await Delay(Second);
            if (!told && Player.IsReady && Player.Ships.Flown != null && !Player.Ships.ForMissions)
            {
                told = true;
                Player.Tell("Your mission doesn't go on while you fly this ship.");  // the client has no words for it
            }
        }
        await Delay(TimeSpan.FromSeconds(Mission.Kind == MissionKind.Ambush ? 3 : 6));
        Begun = true;
        if (Mission.Quest.StepOf(Player) < Mission.Work)
        {
            await Mission.Quest.Advance(Player, Mission.Work);
        }
        Tell(TakenHere ? "quest_received" : Mission.IsDuty ? "duty_received" : "quest_in_progress", "title");
        if (TakenHere)
        {
            Player.Play("sound/music_mission_accepted.snd");
        }
        Wipe(Player, Mission);
        bool won = await Fly();
        await missions.Over(this, won);
    }

    /// <summary>True: done.</summary>
    protected abstract Task<bool> Fly();

    public virtual void Destroyed(ScriptEvent ship) { }

    public void Clear()
    {
        foreach (string name in mWaypoints)
        {
            Player.RemoveWaypoint(name);
        }
        mWaypoints.Clear();
    }

    // Those of a time before, when the pilot left in the middle.
    public static void Wipe(Player player, Mission mission)
    {
        string[] names = mission.Kind switch
        {
            MissionKind.Patrol => [.. Enumerable.Range(0, mission.Points.Count).Select(i => PatrolFlight.NameOf(mission, i))],
            MissionKind.Destroy or MissionKind.DestroyDuty => ["quest_destroy_t"],
            MissionKind.Escort or MissionKind.EscortDuty => ["quest_rendezvous_t"],
            MissionKind.Assassinate => ["quest_target_t"],
            MissionKind.Inspect => ["quest_inspect_t"],
            MissionKind.Recovery or MissionKind.RecoveryDuty => ["quest_disable_t"],
            MissionKind.Survival => ["quest_reachpoint_t"],
            MissionKind.Delivery or MissionKind.Bring => ["quest_rendezvous1_t", "quest_rendezvous2_t"],
            MissionKind.Rescue or MissionKind.RescueDuty => ["quest_dock_t"],
            MissionKind.Battle => ["quest_findbattle_t"],
            _ => []
        };
        foreach (string name in names)
        {
            player.RemoveWaypoint($"@{mission.Name}:{name}");
        }
    }

    //=========================

    // where he was last while he has let go of somebody else's ship
    protected Vector3 Here => mHere = Player.Ships.Flown?.Position ?? mHere;
    protected float To(Vector3 place) => Vector3.Distance(Here, place);

    protected async Task Reach(Vector3 place, float near)
    {
        while (To(place) > near)
        {
            await Delay(Second);
        }
    }

    // A point of the client's texts has a name there.
    protected void Mark(string key, Vector3 place, bool another = false)
    {
        string name = $"@{File}:{key}";
        mWaypoints.Add(name);
        Player.AddWaypoint(name, place, World.Planet, WaypointColor.Yellow, another);
    }

    protected void Unmark(string key)
    {
        string name = $"@{File}:{key}";
        if (mWaypoints.Remove(name))
        {
            Player.RemoveWaypoint(name);
        }
    }

    /// <summary>One of the client's own frames ("Mission Update: ...") around a text of the mission.</summary>
    public void Tell(string frame, string key, int number = 0) =>
        Player.Tell(new Message(Frames, frame) { OtherKey = (File, key), Number = number });

    /// <summary>The same around a text that all missions have.</summary>
    protected void Update(string key, int? number = null) =>
        Player.Tell(new Message(Frames, number == null ? "quest_update_s" : "quest_update_is") { OtherKey = (Frames, key), Number = number ?? 0 });

    /// <summary>A text of the mission as it is, if there is one.</summary>
    public void Say(string key, int number = 0)
    {
        if (Mission.NeedsSpeaker(key))
        {
            Player.Tell(new Message(File, Mission.Speaker) { OtherKey = (File, key), Number = number });
        }
        else if (Mission.Has(key))
        {
            Player.Tell(new Message(File, key) { Number = number });
        }
    }

    /// <summary>The first of them that is there calls out to him, if the client has words for it.</summary>
    protected void Threaten(IEnumerable<SpaceShip> ships, string key = "taunt")
    {
        key = OneOf(key);
        if (Mission.Has(key))
        {
            ships.FirstOrDefault(s => s.Exists)?.Taunt(Player, File, key);
        }
    }

    /// <summary>One of five.</summary>
    protected string OneOf(string key) => $"{key}_{Random.Shared.Next(1, 6)}";

    protected static Vector3 Somewhere()
    {
        while (true)
        {
            Vector3 v = new(Random.Shared.NextSingle() * 2 - 1, Random.Shared.NextSingle() * 2 - 1, Random.Shared.NextSingle() * 2 - 1);
            if (v.Length() is > 0.1f and <= 1)
            {
                return Vector3.Normalize(v);
            }
        }
    }

    /// <summary>Those of a wave, around a place and beside each other.</summary>
    protected List<SpaceShip> Call(IEnumerable<MissionShip> ships, Vector3 place, Vector3 to, bool ward = false)
    {
        List<SpaceShip> called = [];
        foreach (MissionShip kind in ships)
        {
            for (int i = 0; i < kind.Count; i++)
            {
                if (CallShip(Player, kind.Kit, place + Somewhere() * (ward ? 0 : 120), to, ward, Mission.Attackers) is { } ship)
                {
                    called.Add(ship);
                }
            }
        }
        mCalled.RemoveAll(s => !s.Exists);
        mCalled.AddRange(called);
        return called;
    }

    /// <summary>All who are there because of this mission.</summary>
    protected void SendAway()
    {
        mCalled.ForEach(s => s.Destroy());
        mCalled.Clear();
        Clear();
    }

    private readonly List<SpaceShip> mCalled = [];

    /// <summary>Whether he has had a hand in it: he himself, or somebody of his group.</summary>
    protected bool IsHis(ScriptEvent ship)
    {
        string[] by = ship.Text("by").Split(' ', StringSplitOptions.RemoveEmptyEntries);
        return Player.Group.Append(Player).Any(p => by.Contains(p.Id.ToString()));
    }
}

internal sealed class PatrolFlight(Player player, Mission mission, Missions missions) : Flight(player, mission, missions)
{
    private const float Near = 250;

    // Not all have names for their points.
    internal static string NameOf(Mission mission, int point) => $"quest_patrol{point + 1}_t" is var name && mission.Has(name) ? name : "quest_patrol_t";

    protected override async Task<bool> Fly()
    {
        for (int i = 0; i < Mission.Points.Count; i++)
        {
            string name = NameOf(Mission, i);
            Mark(name, Mission.Points[i]);
            Update("patrol_new_waypoint");
            await Reach(Mission.Points[i], Near);
            Unmark(name);
            Update("patrol_waypoint_arrived");
        }
        return true;
    }
}

internal sealed class AmbushFlight(Player player, Mission mission, Missions missions) : Flight(player, mission, missions)
{
    private const float From = 900, Away = 3500;

    protected override async Task<bool> Fly()
    {
        List<SpaceShip> ships = Call(Mission.Ships, Here + Somewhere() * From, Here);
        Update("destroy_surprise_attack", ships.Count);
        ships.ForEach(s => s.Attack(Player));
        for (int left = ships.Count, away = 0; left > 0;)
        {
            await Delay(Second);
            ships.RemoveAll(s => !s.Exists);
            if (ships.Count > 0 && ships.Count < left)
            {
                Update("destroy_remainder_update", ships.Count);
            }
            left = ships.Count;
            away = left > 0 && ships.All(s => To(s.Position) > Away) ? away + 1 : 0;
            if (away >= 15)
            {
                Update("destroy_surprise_abandoned");
                return false;
            }
        }
        Say("complete");
        return true;
    }
}

internal sealed class DestroyFlight(Player player, Mission mission, Missions missions) : Flight(player, mission, missions)
{
    // Some are there when he comes near; they attack when he is nearer.
    private const float InSight = 2600, Attacked = 900;


    protected override async Task<bool> Fly()
    {
        List<SpaceShip>[] there = [.. Mission.Points.Select(_ => new List<SpaceShip>())];
        TimeSpan[] again = new TimeSpan[there.Length];
        HashSet<ulong> attack = [];
        for (int i = 0; i < there.Length; i++)
        {
            Mark("quest_destroy_t", Mission.Points[i], i > 0);
        }
        Update("destroy_target_waypoints", there.Length);
        while (Mission.Quest.Of(Player)?.Counted() < Mission.Goal)
        {
            await Delay(Second);
            for (int i = 0; i < there.Length; i++)
            {
                there[i].RemoveAll(s => !s.Exists);
                float far = To(Mission.Points[i]);
                if (there[i].Count == 0 && far < InSight && again[i] <= World.Time)
                {
                    there[i] = Call(Mission.Ships.Where(s => s.Wave == i + 1), Mission.Points[i], Here);
                    again[i] = World.Time + Mission.Pause;
                }
                foreach (SpaceShip ship in there[i].Where(s => !attack.Contains(s.Id) && To(s.Position) < Attacked).ToArray())
                {
                    attack.Add(ship.Id);
                    ship.Attack(Player);
                }
                if (far > InSight * 1.5f && there[i].All(s => To(s.Position) > InSight * 1.5f))
                {
                    there[i].ForEach(s => s.Destroy());
                }
            }
        }
        return true;
    }

    public override void Destroyed(ScriptEvent ship)
    {
        if (!IsOver && Mission.Prey.Contains(ship.Text("kit")) && IsHis(ship) && Mission.Quest.StepOf(Player) == Mission.Work)
        {
            int left = Mission.Goal - Mission.Quest.Count(Player);
            if (left > 0)
            {
                Update("destroy_remainder_update", left);
            }
        }
    }
}

/// <summary>A flight with a ship that has to arrive.</summary>
internal abstract class WardFlight(Player player, Mission mission, Missions missions) : Flight(player, mission, missions)
{
    private const float From = 1000, TooFar = 2000;

    /// <summary>What a mission's waves are, the first one first.</summary>
    protected IReadOnlyList<MissionShip[]> MissionWaves =>
        [.. Enumerable.Range(1, Mission.Ships.Max(s => s.Wave)).Select(n => Mission.Ships.Where(s => s.Wave == n).ToArray())];

    /// <summary>To the end of the way; the waves come one after the other, the next a while after one is defeated.</summary>
    protected async Task<bool> Accompany(SpaceShip ward, IEnumerable<Vector3> way, IReadOnlyList<MissionShip[]> comes)
    {
        bool arrived = false;
        using IDisposable arrives = On("ship_arrived", _ => { arrived = true; }, ward.Id);
        ward.Fly(1, way.Skip(1));

        List<SpaceShip> wave = [];
        int waves = 0, last = comes.Count, away = 0;
        TimeSpan next = World.Time + Mission.Pause;
        bool shields = false, hull = false, attacked = false;
        while (!arrived)
        {
            await Delay(Second);
            if (!ward.Exists)
            {
                Say(Mission.Has("failed_destroy") ? "failed_destroy" : "failed_protect");
                Update("escort_failed_destroy");
                return false;
            }
            if (!shields && ward.Shields < 0.05)
            {
                shields = true;
                Speak("shields_depleted");
            }
            if (!hull && ward.Hull < 0.5)
            {
                hull = true;
                Speak("hull_half");
            }

            wave.RemoveAll(s => !s.Exists);
            if (wave.Count == 0 && attacked)
            {
                attacked = false;
                next = World.Time + Mission.Pause;
                Player.Tell(new Message(Frames, "wave_defeated"));
                Player.Play("sound/ui_quest_destroyed_wave.snd");
                Speak(OneOf("thanks"));
            }
            if (!attacked && waves < last && next <= World.Time)
            {
                waves++;
                attacked = true;
                wave = Call(comes[waves - 1], ward.Position + Somewhere() * From, ward.Position);
                wave.ForEach(s => s.Attack(ward));
                Say("attack_notify");
                Threaten(wave);
                Speak(OneOf("panic"));
            }

            away = To(ward.Position) > TooFar ? away + 1 : 0;
            if (away is 1 or 20 or 40)
            {
                Speak($"escort_too_far{1 + away / 20}", Frames);
            }
            if (away >= 40)
            {
                Update("escort_abandoned");
                wave.ForEach(s => s.Destroy());
                return false;
            }
        }
        wave.ForEach(s => s.Destroy());
        return true;
    }

    /// <summary>What the ship says.</summary>
    protected void Speak(string key, string? file = null)
    {
        if (file != null || Mission.Has(key))
        {
            Player.Tell(new Message(Frames, "escort_update") { OtherKey = (file ?? File, key) });
        }
    }
}

internal class EscortFlight(Player player, Mission mission, Missions missions) : WardFlight(player, mission, missions)
{
    private const int Escorting = 3;
    private const float Near = 400;

    protected override Task<bool> Fly() => Escort(Mission.Points, MissionWaves);

    protected async Task<bool> Escort(IReadOnlyList<Vector3> way, IReadOnlyList<MissionShip[]> comes)
    {
        Say("found_loc");
        Mark("quest_rendezvous_t", way[0]);
        Update("escort_new_waypoint");
        await Reach(way[0], Near);
        Unmark("quest_rendezvous_t");
        Update("escort_waypoint_arrived");
        Say("arrived_at_loc");
        await Delay(TimeSpan.FromSeconds(4));

        Vector3 meets = way[0], first = way[1];
        if (Call(Mission.Ships.Where(s => s.Role == "ward"), meets - Vector3.Normalize(first - meets) * 500, first, true) is not [SpaceShip ward, ..])
        {
            LogError($"{Mission.Name} has nobody to escort");
            return false;
        }
        Player.Play("sound/mus_quest_escort_arrival.snd");
        await Delay(TimeSpan.FromSeconds(4));
        Speak(Mission.Has("hello") ? "hello" : OneOf("reason"));
        await Mission.Quest.Advance(Player, Escorting);
        if (!await Accompany(ward, way, comes))
        {
            ward.Destroy();
            return false;
        }
        Speak(OneOf("goodbye"));
        await Delay(TimeSpan.FromSeconds(4));
        Say("complete");
        return true;
    }
}

internal class RecoveryFlight(Player player, Mission mission, Missions missions) : WardFlight(player, mission, missions)
{
    private const int Capturing = 3, Escorting = 4;
    private const float Attacked = 1100, Near = 350;

    protected override Task<bool> Fly() => Capture(Mission.Points, Mission.Ships.Where(s => s.Role == "guard"), MissionWaves);

    protected async Task<bool> Capture(IReadOnlyList<Vector3> way, IEnumerable<MissionShip> guard, IReadOnlyList<MissionShip[]> comes)
    {
        Say("arrival_phase_1");
        await Delay(TimeSpan.FromSeconds(8));
        // they go round and round between the points until somebody comes
        Vector3[] round = [.. way];
        if (Call(Mission.Ships.Where(s => s.Role == "target"), round[0], round[1]) is not [SpaceShip target, ..])
        {
            LogError($"{Mission.Name} has nobody to capture");
            return false;
        }
        List<SpaceShip> guards = Call(guard, round[0] + new Vector3(0, 150, 0), round[1]);
        int at = 1, left = guards.Count, minutes = 0;
        bool turns = false, attacks = false, complained = false;
        using IDisposable arrives = On("ship_arrived", _ => { turns = true; }, target.Id);
        void Onward()
        {
            target.Fly(0.5, [round[at % round.Length]]);
            guards.ForEach(g => g.Fly(0.5, [round[at % round.Length] + new Vector3(0, 150, 0)]));
        }
        Onward();
        Say("arrival_phase_2");
        for (int seconds = 0; !target.IsCrippled; seconds++)
        {
            if (!target.Exists)
            {
                Say("failed_destroy");
                Update("capture_failed_destroy");
                return false;
            }
            if (turns)
            {
                turns = false;
                at++;
                Onward();
            }
            if (seconds % 20 == 2)      // before it isn't there yet
            {
                Mark("quest_disable_t", target.Position);
                if (++minutes > 90)         // half an hour
                {
                    Say("failed_escape");
                    Update("capture_failed_escape");
                    return false;
                }
            }
            left = Remaining(guards, left);
            if (!attacks && (To(target.Position) < Attacked || target.Hull < 1))
            {
                attacks = true;
                guards.ForEach(g => g.Attack(Player));
            }
            if (!complained && target.Hull < 1)
            {
                complained = true;
                Speak("angry_disable");
            }
            await Delay(Second);
        }

        Unmark("quest_disable_t");
        Say("target_disabled");
        Update("target_disabled");
        await Mission.Quest.Advance(Player, Capturing);
        bool started = false;
        for (double done = 0, most = Mission.Lasts.TotalSeconds; done < most;)
        {
            await Delay(Second);
            if (!target.Exists)
            {
                Say("failed_destroy");
                Update("capture_failed_destroy");
                return false;
            }
            left = Remaining(guards, left);
            if (To(target.Position) > Near)
            {
                continue;                   // it goes on when he is near again
            }
            if (!started)
            {
                started = true;
                Say("capture_started");
                Update("capture_started");
            }
            done++;
            foreach (int phase in (int[])[1, 2, 3])
            {
                if (done == Math.Floor(most * phase / 4))
                {
                    Speak(Mission.Has($"capture_phase_{phase}_1") ? OneOf($"capture_phase_{phase}") : $"capture_phase_{phase}");
                }
            }
        }
        target.Tend(true, 0.75);
        Say("capture_complete");
        Update("capture_complete");
        await Mission.Quest.Advance(Player, Escorting);
        guards.ForEach(g => g.Destroy());
        if (!await Accompany(target, way, comes))
        {
            target.Destroy();
            return false;
        }
        Say("complete");
        await Delay(TimeSpan.FromSeconds(3));
        Say("recovery_success");
        return true;
    }

    private int Remaining(List<SpaceShip> guards, int before)
    {
        guards.RemoveAll(g => !g.Exists);
        if (guards.Count < before)
        {
            Say(guards.Count > 0 ? "escort_remaining" : "escort_wiped_out", guards.Count);
        }
        return guards.Count;
    }
}

internal sealed class InspectFlight(Player player, Mission mission, Missions missions) : Flight(player, mission, missions)
{
    private const int Docking = 3;
    private const float InSight = 2600, Attacked = 1000;

    protected override async Task<bool> Fly()
    {
        // it is at one of the places, nobody knows at which
        int where = Random.Shared.Next(Mission.Points.Count);
        for (int i = 0; i < Mission.Points.Count; i++)
        {
            Mark("quest_inspect_t", Mission.Points[i], i > 0);
        }
        Update("inspect_target_waypoints", Mission.Points.Count);
        await Reach(Mission.Points[where], InSight);

        Vector3 place = Mission.Points[where];
        if (Call(Mission.Ships.Where(s => s.Role == "target"), place, Here) is not [SpaceShip target, ..])
        {
            LogError($"{Mission.Name} has nobody to inspect");
            return false;
        }
        List<SpaceShip> guards = Call(Mission.Ships.Where(s => s.Role == "guard"), place + new Vector3(0, 150, 0), Here);
        using Hold hold = Cargo.Load(target, Mission.Cargo, Mission.Goal == 1);
        bool attacks = false, inspected = false;
        while (true)
        {
            await Delay(Second);
            if (Mission.Goal == 1 ? hold.IsTaken : hold.WasInspected)
            {
                break;
            }
            if (!target.Exists)
            {
                Update("inspect_abandoned");
                return false;
            }
            if (!attacks && (To(target.Position) < Attacked || target.Hull < 1))
            {
                attacks = true;
                target.Attack(Player);      // if it has a gun to do so
                guards.ForEach(g => g.Attack(Player));
            }
            if (!inspected && hold.WasInspected)
            {
                inspected = true;
                Clear();
                await Mission.Quest.Advance(Player, Docking);
                Update("inspect_found_cargo");
            }
        }
        if (Mission.Goal == 1)
        {
            Update("inspect_recovered_cargo");
        }
        return true;
    }
}

internal sealed class SurvivalFlight(Player player, Mission mission, Missions missions) : Flight(player, mission, missions)
{
    private const int Holding = 3;
    private const float Near = 300, Range = 1500, From = 1000;

    protected override async Task<bool> Fly()
    {
        Vector3 place = Mission.Points[0];
        Say("found_loc");
        Mark("quest_reachpoint_t", place);
        await Reach(place, Near);
        Say("arrived_at_loc");
        await Delay(TimeSpan.FromSeconds(6));
        Say("transmission_start");
        await Mission.Quest.Advance(Player, Holding);

        List<SpaceShip> wave = [];
        int waves = 0, last = Mission.Ships.Max(s => s.Wave), away = 0, said = 0;
        TimeSpan next = World.Time + TimeSpan.FromSeconds(10);
        bool attacked = false;
        for (double done = 0, most = Mission.Lasts.TotalSeconds; done < most;)
        {
            await Delay(Second);
            wave.RemoveAll(s => !s.Exists);
            if (wave.Count == 0 && attacked)
            {
                attacked = false;
                next = World.Time + Mission.Pause;
                Say("attack_stopped");
            }
            if (!attacked && waves < last && next <= World.Time)
            {
                waves++;
                attacked = true;
                wave = Call(Mission.Ships.Where(s => s.Wave == waves), Here + Somewhere() * From, Here);
                wave.ForEach(s => s.Attack(Player));
                Say(waves == 1 && Mission.Has("first_attack") ? "first_attack" : "attack_notify");
            }
            if (To(place) > Range)
            {
                if (away++ % 10 == 0)
                {
                    Say("outofrange");
                }
                if (away > 30)
                {
                    Say("outofrange_failed");
                    return false;
                }
                continue;                   // nothing is received so far away
            }
            away = 0;
            done++;
            if ((int)(done / most * 4) is var quarter && quarter > said && quarter < 4)
            {
                said = quarter;
                Say("trans_update", 25 * quarter);
            }
        }
        Say("transmission_received");
        wave.ForEach(s => s.Destroy());
        await Delay(TimeSpan.FromSeconds(3));
        Say("mission_complete");
        return true;
    }
}

internal sealed class AssassinationFlight(Player player, Mission mission, Missions missions) : Flight(player, mission, missions)
{
    private const float Attacked = 1100, Away = 4000;

    protected override async Task<bool> Fly()
    {
        Say("arrival_phase_1");
        await Delay(TimeSpan.FromSeconds(8));
        Vector3 comes = Mission.Points[0];
        if (Call(Mission.Ships.Where(s => s.Role == "target"), comes, Mission.Points[1]) is not [SpaceShip target, ..])
        {
            LogError($"{Mission.Name} has no target");
            return false;
        }
        List<SpaceShip> guards = Call(Mission.Ships.Where(s => s.Role == "guard"), comes + new Vector3(0, 150, 0), Mission.Points[1]);
        bool escaped = false, attacks = false, told = false;
        using IDisposable arrives = On("ship_arrived", _ => { escaped = true; }, target.Id);
        // from the point after the one they are at
        void OnTheirWay(int at)
        {
            Vector3[] way = [.. Mission.Points.Skip(Math.Min(at + 1, Mission.Points.Count - 1))];
            target.Fly(0.6, way);
            guards.ForEach(g => g.Fly(0.6, way.Select(p => p + new Vector3(0, 150, 0))));
        }
        OnTheirWay(0);
        await Delay(TimeSpan.FromSeconds(2));
        Say("arrival_phase_2");

        double hull = 1, shields = 1;       // a second ago: shields recharge, so only less than that is new damage
        for (int seconds = 0, away = 0, left = guards.Count; ; seconds++)
        {
            guards.RemoveAll(g => !g.Exists);
            if (guards.Count < left)
            {
                left = guards.Count;
                Say(left > 0 ? "escort_remaining" : "escort_wiped_out", left);
            }
            if (!target.Exists)
            {
                Unmark("quest_target_t");
                if (Mission.Goal == 1 && guards.Count > 0)
                {
                    if (!told)
                    {
                        told = true;
                        Say("destroy_escort");
                        await Mission.Quest.Advance(Player, 3);
                        guards.ForEach(g => g.Attack(Player));
                    }
                    await Delay(Second);
                    continue;
                }
                Say("assassinate_success");
                return true;
            }
            if (escaped)
            {
                Say("failed_escape");
                return false;
            }
            float far = To(target.Position);
            if (seconds % 20 == 0 && !attacks)
            {
                Mark("quest_target_t", target.Position);
            }
            bool hit = target.Hull < hull - 0.001 || target.Shields < shields - 0.01;
            (hull, shields) = (target.Hull, target.Shields);
            if (!attacks && (hit || far < Attacked || guards.Any(g => To(g.Position) < Attacked)))
            {
                attacks = true;
                away = 0;
                Log($"{Mission.Name}: the target attacks");
                Threaten([target]);
                target.Attack(Player);
                guards.ForEach(g => g.Attack(Player));
            }
            away = attacks && far > Away ? away + 1 : 0;
            if (away >= 20)
            {
                attacks = false;
                away = 0;
                Log($"{Mission.Name}: the target breaks off, hull {hull:P0}, shields {shields:P0}");
                target.Attack(null);
                guards.ForEach(g => g.Attack(null));
                OnTheirWay(Enumerable.Range(0, Mission.Points.Count).MinBy(i => Vector3.Distance(Mission.Points[i], target.Position)));
            }
            await Delay(Second);
        }
    }
}
