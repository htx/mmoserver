using System.Numerics;

namespace Scripts.Quests.Journal;

/// <summary>A place on a planet, and how near one has to come.</summary>
internal sealed record Spot(string Planet, float X, float Z, float Radius = 20)
{
    public bool IsHere => World.Planet == Planet;
    public Vector3 Ground => new(X, IsHere ? World.GroundHeight(X, Z) : 0, Z);

    public bool IsReachedBy(Player player) =>
        IsHere && Vector2.Distance(new(player.WorldPosition.X, player.WorldPosition.Z), new(X, Z)) <= Radius;
}

/// <summary>
/// Something to kill, or to be found on those killed: one task of the client's journal (the first is 0). <paramref name="Kinds"/> are names of NPCs, or with # before it a
/// social group. With <paramref name="Chance"/> below 1 not everybody has it. <paramref name="Paid"/>: a quest of its own, without a journal entry, that pays for it at once.
/// </summary>
internal sealed record Hunt(int Task, int Count, string Kinds, double Chance = 1, bool Found = false, string Paid = "")
{
    public Quest? Pays { get; } = Paid == "" ? null : new Quest(Paid);
    public string Shown => Found ? "@quest/groundquests:destroy_and_loot_counter" : "@quest/groundquests:destroy_counter";
}

/// <summary>A step of a quest: the client's tasks that are on then, those done before it, where one is to go, and what is to be killed.</summary>
internal sealed record Step(int[] On, int[] Done)
{
    /// <summary>Where the waypoint points; its name is that of the first task that is on, or of <see cref="Named"/>.</summary>
    public Spot? Way { get; init; }
    public int? Named { get; init; }

    /// <summary>Whoever comes there is at the next step (<see cref="Keeper.Reached"/> may do something else).</summary>
    public bool Goes { get; init; }
    public Hunt[] Hunts { get; init; } = [];

    /// <summary>More ways than one, each with the task that names it.</summary>
    public (int Task, Spot Spot)[] Ways { get; init; } = [];
    public IEnumerable<(int Task, Spot Spot)> AllWays => Way == null ? Ways : Ways.Prepend((Named ?? On[0], Way));
}

/// <summary>A quest of the client's journal ("quest/c_sink_imp") with its steps, from 1.</summary>
internal sealed class JournalQuest(string name, params Step[] steps)
{
    public Quest Quest { get; } = new(name);
    public string Name => name;
    public Step[] Steps => steps;

    /// <summary>What happens when somebody comes to the place of a step that <see cref="Step.Goes"/>; true: no more than that.</summary>
    public Func<Player, int, bool>? Reached { get; init; }

    /// <summary>What else happens at a step, for somebody who has just come to it or has just logged in.</summary>
    public Action<Player, int>? At { get; init; }

    /// <summary>Tasks that only its end does: rewards.</summary>
    public int[] Ends { get; init; } = [];

    /// <summary>Tasks that are done besides, e.g. an ambush that has happened.</summary>
    public Func<Player, QuestProgress, int>? More { get; init; }

    public Step? StepOf(Player player) => Quest.StepOf(player) is > 0 and int step && step <= steps.Length ? steps[step - 1] : null;
    public (string File, string Key) Key(string key) => ($"quest/ground/{name}", key);
    public (string File, string Key) TaskKey(int task) => Key($"task{task:00}_journal_entry_title");
    public string TaskName(int task) => $"@quest/ground/{name}:{TaskKey(task).Key}";
    public Message Says(string key, int task) => new("quest/ground/system_message", key) { TargetKey = Key("journal_entry_title"), OtherKey = TaskKey(task) };
    public static int Bits(params int[] tasks) => tasks.Aggregate(0, (all, task) => all | 1 << task);

    public bool IsDone(Player player, Hunt hunt) =>
        hunt.Pays != null ? hunt.Pays.Of(player) is { State: QuestState.Done } : (Quest.Of(player)?.Counted((ulong)hunt.Task + 1) ?? 0) >= hunt.Count;

    public int CountOf(Player player, Hunt hunt) => (hunt.Pays ?? Quest).Of(player)?.Counted(hunt.Pays != null ? 1 : (ulong)hunt.Task + 1) ?? 0;

    /// <summary>What the client's journal shows.</summary>
    public (int On, int Done) Tasks(Player player, QuestProgress quest)
    {
        if (quest.State != QuestState.Active || quest.Step > steps.Length)
        {
            return (0, steps.Aggregate(Bits(Ends), (all, s) => all | Bits(s.On) | Bits(s.Done) | Bits([.. s.Hunts.Select(h => h.Task)])));
        }
        Step step = steps[quest.Step - 1];
        int on = Bits(step.On), done = Bits(step.Done) | (More?.Invoke(player, quest) ?? 0);
        foreach (Hunt hunt in step.Hunts)
        {
            (on, done) = IsDone(player, hunt) ? (on & ~(1 << hunt.Task), done | 1 << hunt.Task) : (on | 1 << hunt.Task, done);
        }
        return (on & ~done, done);
    }
}

/// <summary>
/// Keeps the journal's quests going on a planet: who comes to a place, what is killed, the waypoints, the counters. The stories (syren.cs, defectors.cs and the rest) only say
/// what there is to do, and who speaks.
/// </summary>
internal sealed class Keeper(params JournalQuest[] quests) : Script
{
    private static readonly TimeSpan mLook = TimeSpan.FromSeconds(2);

    // The kinds of NPC (non_persistent_npcs) that a hunt is for.
    private readonly Dictionary<string, HashSet<ulong>> mKinds = [];
    private readonly HashSet<ulong> mGreeted = [];

    protected override async Task Run()
    {
        foreach (JournalQuest quest in quests)
        {
            quest.Quest.Tasks(quest.Tasks);
        }
        foreach (string kinds in quests.SelectMany(q => q.Steps).SelectMany(s => s.Hunts).Select(h => h.Kinds).Distinct())
        {
            mKinds[kinds] = await Find(kinds);
        }
        On("creature_died", e => Died(e));
        On("player_left_zone", e => mGreeted.Remove(e.Subject));
        foreach (string name in (string[])["quest_started", "quest_advanced"])
        {
            On(name, e => Came(new Player(e.Subject), e));
        }
        foreach (string name in (string[])["quest_finished", "quest_failed", "quest_abandoned"])
        {
            On(name, e => Over(new Player(e.Subject), e));
        }
        while (true)
        {
            await Delay(mLook);
            foreach (Player player in World.Players.Where(p => p.IsReady && QuestBook.IsReady(p) && !p.IsDead && !p.IsIncapacitated))
            {
                // A client that is still loading forgets the counters.
                if (mGreeted.Add(player.Id))
                {
                    All(player);
                }
                foreach (JournalQuest quest in quests)
                {
                    Look(player, quest);
                }
            }
        }
    }

    private static async Task<HashSet<ulong>> Find(string kinds) => kinds[0] == '#'
        ? [.. (await Db.Query($"""
            SELECT v.npc_id FROM {Db.Table("non_persistent_npc_attributes")} v INNER JOIN {Db.Table("attributes")} a ON (a.id = v.attribute_id AND a.name = 'creature_social_group') WHERE v.value = {kinds[1..]}
            """)).Select(row => row.Id(0))]
        : [.. (await Db.Query($"SELECT id FROM {Db.Table("non_persistent_npcs")} WHERE stf_variable_id = {kinds}")).Select(row => row.Id(0))];

    private JournalQuest? Of(ScriptEvent e) => quests.FirstOrDefault(q => q.Name == e.Text("quest"));

    //=========================
    // places
    //=========================

    private static void Look(Player player, JournalQuest quest)
    {
        int step = quest.Quest.StepOf(player);
        if (quest.StepOf(player) is not { Goes: true, Way: { } place } || !place.IsReachedBy(player) || quest.Reached?.Invoke(player, step) == true)
        {
            return;
        }
        player.Tell(quest.Says("quest_task_completed", quest.Steps[step - 1].On[0]));
        _ = quest.Quest.Advance(player, step + 1);
    }

    //=========================
    // hunts
    //=========================

    private void Died(ScriptEvent e)
    {
        ulong kind = (ulong)e.Number("template");
        if (kind == 0 || e.Number("is_player") != 0)
        {
            return;
        }
        foreach (Player player in e.Text("by").Split(' ', StringSplitOptions.RemoveEmptyEntries).Select(id => new Player(ulong.Parse(id))).Where(QuestBook.IsReady))
        {
            foreach (JournalQuest quest in quests)
            {
                foreach (Hunt hunt in quest.StepOf(player)?.Hunts.Where(h => mKinds[h.Kinds].Contains(kind) && !quest.IsDone(player, h)) ?? [])
                {
                    if (Random.Shared.NextDouble() < hunt.Chance)
                    {
                        _ = Counted(player, quest, hunt);
                    }
                }
            }
        }
    }

    private static async Task Counted(Player player, JournalQuest quest, Hunt hunt)
    {
        int now = hunt.Pays == null ? quest.Quest.Count(player, (ulong)hunt.Task + 1) : hunt.Pays.Count(player, 1);
        player.Tell(new Message("quest/quests", "kill_credit") { OtherKey = quest.TaskKey(hunt.Task), Number = Math.Max(0, hunt.Count - now) });
        quest.Quest.ShowCount(player, hunt.Task, hunt.Shown, Math.Min(now, hunt.Count), hunt.Count);
        if (now != hunt.Count || hunt.Pays != null && !await hunt.Pays.Finish(player))
        {
            return;
        }
        player.Tell(quest.Says("quest_task_completed", hunt.Task));
        int step = quest.Quest.StepOf(player);
        if (quest.StepOf(player)!.Hunts.All(h => quest.IsDone(player, h)))
        {
            await quest.Quest.Advance(player, step + 1);
        }
        else
        {
            quest.Quest.ShowTasks(player);
        }
    }

    //=========================
    // what he is told and shown
    //=========================

    private void All(Player player)
    {
        foreach (JournalQuest quest in quests.Where(q => q.StepOf(player) != null))
        {
            Begin(player, quest);
        }
    }

    private static void Begin(Player player, JournalQuest quest)
    {
        Step step = quest.StepOf(player)!;
        foreach (Hunt hunt in step.Hunts)
        {
            if (hunt.Pays is { } own && own.Of(player) == null)
            {
                _ = own.Start(player);
            }
            quest.Quest.ShowCount(player, hunt.Task, hunt.Shown, Math.Min(hunt.Count, quest.IsDone(player, hunt) ? hunt.Count : quest.CountOf(player, hunt)), hunt.Count);
        }
        // one that lost its hunts' last answer (the zone went down) goes on
        if (step.Hunts.Length > 0 && step.Hunts.All(h => quest.IsDone(player, h)))
        {
            _ = quest.Quest.Advance(player, quest.Quest.StepOf(player) + 1);
        }
        quest.At?.Invoke(player, quest.Quest.StepOf(player));
    }

    private void Came(Player player, ScriptEvent e)
    {
        if (Of(e) is not { } quest || quest.StepOf(player) is not { } step)
        {
            return;
        }
        if (e.Name == "quest_started")
        {
            player.Tell(new Message("quest/ground/system_message", "quest_received") { TargetKey = quest.Key("category"), OtherKey = quest.Key("journal_entry_title") });
        }
        WaysAway(player, quest);
        ShowWays(player, quest, step);
        Begin(player, quest);
    }

    private void Over(Player player, ScriptEvent e)
    {
        if (Of(e) is { } quest)
        {
            WaysAway(player, quest);
            bool failed = e.Name == "quest_failed";
            player.Tell(new Message("quest/ground/system_message", failed ? "quest_task_failed" : "quest_task_completed") { TargetKey = quest.Key("category"), OtherKey = quest.Key("journal_entry_title") });
        }
    }

    public static void ShowWays(Player player, JournalQuest quest, Step? step = null)
    {
        foreach ((int task, Spot spot) in (step ?? quest.StepOf(player))?.AllWays ?? [])
        {
            player.AddWaypoint(quest.TaskName(task), spot.Ground, spot.Planet);
        }
    }

    private static void WaysAway(Player player, JournalQuest quest)
    {
        foreach ((int task, _) in quest.Steps.SelectMany(s => s.AllWays).DistinctBy(w => w.Task))
        {
            player.RemoveWaypoint(quest.TaskName(task));
        }
    }
}
