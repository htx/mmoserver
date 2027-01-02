using System.Globalization;
using System.Text.Json;

namespace Mmo.Scripting;

public enum QuestState
{
    /// <summary>Never taken.</summary>
    None = 0,
    Active,
    Done,
    Failed,
    Abandoned
}

public enum RewardKind
{
    Credits,
    Item,
    Experience,
    Faction,
    Badge,
    Command,

    /// <summary>Credits straight to the bank.</summary>
    Bank,

    /// <summary>So much of something that is to be found on this planet now, of a category ("organic", resource_categories.typename).</summary>
    Resource
}

/// <summary>What a step brings (quest_rewards): <paramref name="What"/> is the experience's, faction's or badge's name, or a command.</summary>
public sealed record Reward(RewardKind Kind, string What, int Family, int Type, int Amount)
{
    internal ulong Id { get; init; }                // in its own table, of an item its type

    /// <summary>Of the rewards of a step with the same number only one is given; 0: always given.</summary>
    public int OneOf { get; init; }

    /// <summary>The player says which one; otherwise chance does.</summary>
    public bool Chosen { get; init; }

    /// <summary>Of those of which one is given, the ones with the same number come together, as one; 0: alone.</summary>
    public int Bundle { get; init; }

    /// <summary>So many places in the inventory it takes.</summary>
    internal int Things => Kind == RewardKind.Item ? Amount : Kind == RewardKind.Resource ? 1 : 0;

    /// <summary>What of rewards with the same <see cref="OneOf"/> can be given: one of them, or one bundle.</summary>
    internal static IReadOnlyList<Reward[]> Parts(IEnumerable<Reward> group) =>
        [.. group.Select((r, i) => (Reward: r, Part: r.Bundle != 0 ? r.Bundle : -1 - i)).GroupBy(r => r.Part, r => r.Reward).Select(p => p.ToArray())];
}

/// <summary>How far a character is with a quest.</summary>
public sealed class QuestProgress
{
    private readonly Dictionary<ulong, int> mCounts = [];
    internal int Paid;                              // the rewards up to this step are paid
    internal bool WaitTold;

    public Quest Quest { get; internal init; } = null!;
    public QuestState State { get; internal set; }

    /// <summary>The step they are at, or were at the end.</summary>
    public int Step { get; internal set; }

    /// <summary>Before that they have to wait; UnixEpoch: nothing to wait for.</summary>
    public DateTimeOffset WaitUntil { get; internal set; } = DateTimeOffset.UnixEpoch;
    public bool Waiting => WaitUntil > DateTimeOffset.UtcNow;

    public DateTimeOffset TakenAt { get; internal set; } = DateTimeOffset.UnixEpoch;
    public DateTimeOffset FinishedAt { get; internal set; } = DateTimeOffset.UnixEpoch;
    public int TimesTaken { get; internal set; }
    public int TimesDone { get; internal set; }

    /// <summary>What was counted since this step began, by the script's own number for it.</summary>
    public int Counted(ulong what = 0) => mCounts.GetValueOrDefault(what);

    public IReadOnlyDictionary<ulong, int> Counts => mCounts;
    internal void Set(ulong what, int count) => mCounts[what] = count;
}

/// <summary>
/// A quest, by its name in quest_definitions (docs/QUESTS.md). What a player has
/// done is kept in the database; a step's reward is paid when the step is left,
/// in the same transaction, so never twice and never only a part of it.
/// </summary>
/// <remarks>
/// What changes is seen at once. The task ends when it is in the database: false
/// if it could not be, and then all is as it was.
/// </remarks>
public sealed class Quest(string name)
{
    public string Name { get; } = name;

    /// <summary>What leaving this step can bring (<see cref="Reward.OneOf"/>).</summary>
    public IReadOnlyList<Reward> Rewards(int step) =>
        QuestBook.Find(Name)?.Rewards.GetValueOrDefault(step) ?? (IReadOnlyList<Reward>)[];

    /// <summary>The most things that leaving this step can bring: so much room it takes.</summary>
    public int MostThings(int step) => Rewards(step).Where(r => r.Things > 0).GroupBy(r => r.OneOf)
        .Sum(g => g.Key == 0 ? g.Sum(r => r.Things) : Reward.Parts(g).Max(p => p.Sum(r => r.Things)));

    /// <summary>Null if the player never took it, or isn't loaded yet (<see cref="QuestBook.IsReady"/>).</summary>
    public QuestProgress? Of(Player player) => QuestBook.Of(player, Name);

    /// <summary>The step they are at; 0 if they aren't on it.</summary>
    public int StepOf(Player player) => Of(player) is { State: QuestState.Active } on ? on.Step : 0;

    /// <summary>Not on it already, not done for good, and nothing to wait for.</summary>
    public bool CanStart(Player player) => QuestBook.IsReady(player) && QuestBook.Find(Name) is { } quest
        && (Of(player) is not { } before || (before.State != QuestState.Active && !before.Waiting && (quest.Repeatable || before.TimesDone == 0)));

    public Task<bool> Start(Player player, int step = 1) => QuestBook.Start(player, this, step);

    /// <summary>
    /// On to another step, with nothing counted. A later one pays for the step that is left.
    /// Where the player chooses between rewards, <paramref name="chosen"/> has them, one of each
    /// group: without it he stays at his step.
    /// </summary>
    public Task<bool> Advance(Player player, int step, params Reward[] chosen) => QuestBook.Change(player, this, QuestState.Active, step, default, chosen);

    /// <summary>Done: pays for the last step.</summary>
    public Task<bool> Finish(Player player, params Reward[] chosen) => QuestBook.Change(player, this, QuestState.Done, StepOf(player), default, chosen);

    /// <summary>Failed; it can be taken again after a time.</summary>
    public Task<bool> Fail(Player player, TimeSpan wait = default) => QuestBook.Change(player, this, QuestState.Failed, StepOf(player), wait, []);
    public Task<bool> Abandon(Player player) => QuestBook.Change(player, this, QuestState.Abandoned, StepOf(player), default, []);

    /// <summary>As if they had never done it: it can be taken, and pays, once more. Not while they are on it.</summary>
    public Task<bool> Forget(Player player) => QuestBook.Forget(player, this);

    /// <summary>
    /// The step they are at waits for a time (<see cref="QuestProgress.Waiting"/>);
    /// then the event quest_wait_over is raised, or when they are back.
    /// </summary>
    public void Wait(Player player, TimeSpan time) => QuestBook.Wait(player, this, time);

    /// <summary>
    /// Counts something for the step they are at; gives how many there are now, 0 if they aren't on it.
    /// </summary>
    public int Count(Player player, ulong what = 0, int by = 1) => QuestBook.Count(player, this, what, by);

    /// <summary>Counts it if it wasn't yet; false if it was.</summary>
    public bool CountOnce(Player player, ulong what) =>
        Of(player) is { State: QuestState.Active } on && on.Counted(what) == 0 && Count(player, what) > 0;

    /// <summary>
    /// For a quest of the client's lists (quest_definitions.journal_list) in which more than one task is on at a time, or whose steps aren't the client's tasks: which tasks
    /// its journal shows, a bit each, those that are on and those that are done. Asked whenever the quest changes, and with <see cref="ShowTasks(Player)"/>.
    /// </summary>
    public void Tasks(Func<Player, QuestProgress, (int On, int Done)> which) => QuestBook.Shown[Name] = which;
    public void ShowTasks(Player player) => QuestBook.ShowJournal(player);

    /// <summary>What the journal shows at a task (the first is 0) of such a quest: "@file:key: count/of", or how much time is left.</summary>
    public void ShowCount(Player player, int task, string what, int count, int of) => QuestBook.ShowTask(player, this, task, what, count, Math.Max(1, of));
    public void ShowTime(Player player, int task, string what, TimeSpan left) => QuestBook.ShowTask(player, this, task, what, (int)left.TotalSeconds, 0);

    public override string ToString() => Name;
}

/// <summary>Keeps every player's quests: loads them when a player comes into the zone, and saves each change.</summary>
public static class QuestBook
{
    internal sealed class Definition(uint id, Row row)
    {
        public readonly uint Id = id;
        public readonly Quest Quest = new(row.Text(1));
        public readonly bool Repeatable = row.Int(2) != 0;
        public readonly TimeSpan Wait = TimeSpan.FromSeconds(row.Number(3));
        public readonly string Row = row.Text(4);               // in the client's journal, "" for none
        public readonly string List = row.Text(5);
        public readonly Dictionary<int, List<Reward>> Rewards = [];
        // Rows of the client's journal that are there at a step, by step; at 0: all the time. (quest_journal_rows)
        public readonly Dictionary<int, List<string>> Rows = [];
    }

    private const int Tries = 3;                                // two that wait for each other: a deadlock

    private static Dictionary<string, Definition> mQuests = [];
    internal static readonly Dictionary<string, Func<Player, QuestProgress, (int On, int Done)>> Shown = [];
    private static Task? mDefining;
    private static readonly Dictionary<ulong, Dictionary<string, QuestProgress>> mPlayers = [];
    private static readonly Dictionary<ulong, Task> mTurns = [];
    private static ulong mLookAt;

    /// <summary>Whether the player's quests are here; the event quests_loaded tells it.</summary>
    public static bool IsReady(Player player) => mPlayers.ContainsKey(player.Id);

    /// <summary>All the player has ever taken.</summary>
    public static IReadOnlyCollection<QuestProgress> Of(Player player) => mPlayers.GetValueOrDefault(player.Id)?.Values ?? (IReadOnlyCollection<QuestProgress>)[];

    internal static QuestProgress? Of(Player player, string quest) => mPlayers.GetValueOrDefault(player.Id)?.GetValueOrDefault(quest);

    internal static Definition? Find(string quest) => mQuests.GetValueOrDefault(quest);

    //=========================
    // what is in the database
    //=========================

    /// <summary>New scripts may come with new quests and rewards.</summary>
    internal static void Reload()
    {
        if (mQuests.Count > 0)
        {
            _ = Define();
        }
    }

    private static async Task Define()
    {
        Dictionary<string, Definition> quests = [];
        foreach (Row row in await Db.Query($"SELECT quest_id, name, repeatable, wait_seconds, journal_row, journal_list FROM {Db.Table("quest_definitions")}"))
        {
            quests[row.Text(1)] = new Definition((uint)row.Id(0), row);
        }
        if (quests.Count == 0)
        {
            Error("There are no quests (quest_definitions, migration 230)");
            mDefining = null;
            return;
        }
        // Without the migrations 240 and 250 the last three are those of `without`: 0.
        foreach (Row row in await Db.Query($"""
            SELECT d.name, r.step, r.kind, r.what, r.item_family, r.item_type, r.amount,
                   CASE r.kind WHEN 'credits' THEN 0 WHEN 'bank' THEN 0 WHEN 'resource' THEN g.id WHEN 'item' THEN i.item_type_id WHEN 'experience' THEN x.id WHEN 'faction' THEN f.id WHEN 'badge' THEN b.Id ELSE c.id END,
                   (SELECT one_of FROM {Db.Table("quest_rewards")} g WHERE g.quest_id = r.quest_id AND g.step = r.step AND g.place = r.place),
                   (SELECT chosen FROM {Db.Table("quest_rewards")} g WHERE g.quest_id = r.quest_id AND g.step = r.step AND g.place = r.place),
                   (SELECT bundle FROM {Db.Table("quest_rewards")} g WHERE g.quest_id = r.quest_id AND g.step = r.step AND g.place = r.place)
              FROM (SELECT 0 AS one_of, 0 AS chosen, 0 AS bundle) without INNER JOIN {Db.Table("quest_rewards")} r INNER JOIN {Db.Table("quest_definitions")} d ON (d.quest_id = r.quest_id)
              LEFT JOIN {Db.Table("item_family_attribute_defaults")} i ON (r.kind = 'item' AND i.family_id = r.item_family AND i.item_type_id = r.item_type)
              LEFT JOIN {Db.Table("xp_types")} x ON (r.kind = 'experience' AND x.xp_type = r.what)
              LEFT JOIN {Db.Table("faction")} f ON (r.kind = 'faction' AND f.name = r.what)
              LEFT JOIN {Db.Table("badges")} b ON (r.kind = 'badge' AND b.name = r.what)
              LEFT JOIN {Db.Table("resource_categories")} g ON (r.kind = 'resource' AND g.typename = r.what)
              LEFT JOIN {Db.Table("skillcommands")} c ON (r.kind = 'command' AND c.name = r.what)
             GROUP BY r.quest_id, r.step, r.place ORDER BY r.quest_id, r.step, r.place
            """))
        {
            if (!quests.TryGetValue(row.Text(0), out Definition? quest))
            {
                continue;
            }
            if (row.IsNull(7) || !Enum.TryParse(row.Text(2), true, out RewardKind kind))
            {
                Error($"The quest {quest.Quest} can't be taken: nobody knows its reward for step {row.Int(1)}, {row.Text(2)} {row.Text(3)} {row.Text(4)} {row.Text(5)}");
                quests.Remove(row.Text(0));
                continue;
            }
            if (!quest.Rewards.TryGetValue(row.Int(1), out List<Reward>? rewards))
            {
                quest.Rewards[row.Int(1)] = rewards = [];
            }
            rewards.Add(new Reward(kind, row.Text(3), row.Int(4), row.Int(5), row.Int(6)) { Id = row.Id(7), OneOf = row.Int(8), Chosen = row.Int(9) != 0, Bundle = row.Int(10) });
        }
        // Without migration 367 there are none.
        if (await Db.Query($"SELECT 1 FROM information_schema.tables WHERE table_schema = DATABASE() AND table_name = 'quest_journal_rows'") is [_, ..])
        {
            foreach (Row row in await Db.Query($"SELECT d.name, r.step, r.journal_row FROM {Db.Table("quest_journal_rows")} r INNER JOIN {Db.Table("quest_definitions")} d ON (d.quest_id = r.quest_id) ORDER BY r.quest_id, r.step, r.journal_row"))
            {
                if (quests.TryGetValue(row.Text(0), out Definition? quest))
                {
                    if (!quest.Rows.TryGetValue(row.Int(1), out List<string>? rows))
                    {
                        quest.Rows[row.Int(1)] = rows = [];
                    }
                    rows.Add(row.Text(2));
                }
            }
        }
        mQuests = quests;
    }

    internal static async Task Load(ulong player)
    {
        Dictionary<string, QuestProgress> mine = [];
        mPlayers.Remove(player);
        await (mDefining ??= Define());
        if (mQuests.Count == 0)
        {
            return;
        }
        await InTurn(player, () => Read(new Player(player), mine, mQuests, null));
        if (!new Player(player).Exists)
        {
            return;                                             // gone again
        }
        mPlayers[player] = mine;
        ShowJournal(new Player(player));
        ScriptHost.Raise(new ScriptEvent("quests_loaded", player).With("active", mine.Values.Count(q => q.State == QuestState.Active)));
    }

    internal static void Left(ulong player) => mPlayers.Remove(player);

    // All of a player's quests, or one. False if the database has no such.
    private static async Task<bool> Read(Player player, Dictionary<string, QuestProgress> into, Dictionary<string, Definition> quests, Definition? only)
    {
        Db.Name one = new(only != null ? $" AND quest_id = {only.Id}" : "");
        Dictionary<uint, Definition> byId = quests.Values.ToDictionary(q => q.Id);
        Dictionary<uint, QuestProgress> read = [];
        foreach (Row row in await Db.Query($"SELECT quest_id, state, step, wait_until, taken_at, finished_at, times_taken, times_done, paid_step FROM {Db.Table("character_quests")} WHERE character_id = {player.Id}{one}"))
        {
            if (byId.TryGetValue((uint)row.Id(0), out Definition? quest) && Enum.TryParse(row.Text(1), true, out QuestState state))
            {
                read[quest.Id] = new QuestProgress
                {
                    Quest = quest.Quest, State = state, Step = row.Int(2), WaitUntil = Time(row.Id(3)), TakenAt = Time(row.Id(4)), FinishedAt = Time(row.Id(5)),
                    TimesTaken = row.Int(6), TimesDone = row.Int(7), Paid = row.Int(8)
                };
            }
        }
        foreach (Row row in await Db.Query($"SELECT quest_id, what, count FROM {Db.Table("character_quest_counts")} WHERE character_id = {player.Id}{one}"))
        {
            if (read.TryGetValue((uint)row.Id(0), out QuestProgress? quest))
            {
                quest.Set(row.Id(1), row.Int(2));
            }
        }
        foreach (QuestProgress quest in read.Values)
        {
            into[quest.Quest.Name] = quest;
        }
        return read.Count > 0;
    }

    private static DateTimeOffset Time(ulong seconds) => DateTimeOffset.FromUnixTimeSeconds((long)seconds);

    //=========================
    // what happens
    //=========================

    internal static async Task<bool> Start(Player player, Quest quest, int step)
    {
        if (Find(quest.Name) is not { } definition || !mPlayers.TryGetValue(player.Id, out var mine) || !quest.CanStart(player) || step < 1)
        {
            return false;
        }
        QuestProgress? before = mine.GetValueOrDefault(quest.Name);
        mine[quest.Name] = new QuestProgress
        {
            Quest = quest, State = QuestState.Active, Step = step, TakenAt = DateTimeOffset.UtcNow,
            TimesTaken = (before?.TimesTaken ?? 0) + 1, TimesDone = before?.TimesDone ?? 0, Paid = before?.Paid ?? 0
        };
        int times = (before?.TimesTaken ?? 0) + 1;
        if (await Ask(player, definition, before, "start", $"SELECT {Db.Table("sf_QuestStart")}({player.Id}, {definition.Id}, {step})",
            now => now is { State: QuestState.Active } && now.Step == step && now.TimesTaken == times) == null)
        {
            return false;
        }
        Tell(player, quest, "quest_started", 0, step);
        return true;
    }

    internal static async Task<bool> Change(Player player, Quest quest, QuestState state, int step, TimeSpan wait, Reward[] chosen)
    {
        if (Find(quest.Name) is not { } definition || !mPlayers.TryGetValue(player.Id, out var mine)
            || mine.GetValueOrDefault(quest.Name) is not { State: QuestState.Active } before || step < 1)
        {
            return false;
        }

        int from = before.Step;
        bool onward = state == QuestState.Done || (state == QuestState.Active && step > from);
        List<Reward> rewards = [];
        if (onward && from > before.Paid)
        {
            foreach (IGrouping<int, Reward> group in quest.Rewards(from).GroupBy(r => r.OneOf))
            {
                IReadOnlyList<Reward[]> parts = group.Key == 0 ? [[.. group]] : Reward.Parts(group);
                Reward[] given = group.Key == 0 ? parts[0] : group.First().Chosen ? parts.FirstOrDefault(p => p.Intersect(chosen).Any()) ?? []
                    : parts[(int)(Draw(player, definition, before, group.Key) % (uint)parts.Count)];
                if (given.Length == 0)
                {
                    Error($"Quest {quest}: player {player.Id} has chosen none of the rewards {group.Key} for step {from}");
                    return false;
                }
                rewards.AddRange(given.Select(r => Fitting(player, r)).Where(r => r.Amount != 0));
            }
        }
        if (rewards.Sum(r => r.Things) is > 0 and int things && !player.HasRoomFor(things))
        {
            player.Tell(new Message("error_message", "inv_full"));
            return false;
        }

        DateTimeOffset until = wait > TimeSpan.Zero ? DateTimeOffset.UtcNow + wait
            : state == QuestState.Done && definition.Repeatable && definition.Wait > TimeSpan.Zero ? DateTimeOffset.UtcNow + definition.Wait : DateTimeOffset.UnixEpoch;
        mine[quest.Name] = new QuestProgress
        {
            Quest = quest, State = state, Step = step, WaitUntil = until, TakenAt = before.TakenAt,
            FinishedAt = state == QuestState.Active ? DateTimeOffset.UnixEpoch : DateTimeOffset.UtcNow, TimesTaken = before.TimesTaken,
            TimesDone = before.TimesDone + (state == QuestState.Done ? 1 : 0),
            Paid = state == QuestState.Done ? 0 : onward ? Math.Max(before.Paid, from) : before.Paid
        };

        string? answer = await Ask(player, definition, before, $"step {from} to {step}, {state}", $"""
            SELECT {Db.Table("sf_QuestStep")}({player.Id}, {definition.Id}, {before.TimesTaken}, {from}, {state.ToString().ToLowerInvariant()}, {step}, {until.ToUnixTimeSeconds()}, {Written(rewards)})
            """, now => now.State == state && now.Step == step && now.TimesTaken == before.TimesTaken);
        if (answer == null)
        {
            return false;
        }

        if (answer.Split(' ') is ["1", .. string[] made])
        {
            HandOut(player, rewards, made);
            if (rewards.Count > 0)
            {
                ScriptHost.Log(LogLevel.Info, $"Quest {quest}: player {player.Id} is paid for step {from}: {string.Join(", ", rewards.Select(r => $"{r.Kind} {r.What} {r.Amount}".Replace("  ", " ")))}");
            }
        }
        Tell(player, quest, state switch
        {
            QuestState.Active => "quest_advanced",
            QuestState.Done => "quest_finished",
            QuestState.Failed => "quest_failed",
            _ => "quest_abandoned"
        }, from, step);
        return true;
    }

    internal static async Task<bool> Forget(Player player, Quest quest)
    {
        if (Find(quest.Name) is not { } definition || quest.Of(player) is not { State: not QuestState.Active } before)
        {
            return false;
        }
        mPlayers[player.Id][quest.Name] = new QuestProgress { Quest = quest, State = QuestState.Abandoned, Step = before.Step, TimesTaken = before.TimesTaken };
        // how often it was taken stays: chance draws anew by it
        await InTurn(player.Id, () => Db.Query($"""
            UPDATE {Db.Table("character_quests")} SET state = 'abandoned', wait_until = 0, times_done = 0, paid_step = 0
             WHERE character_id = {player.Id} AND quest_id = {definition.Id} AND state != 'active'
            """));
        ShowJournal(player);
        return true;
    }

    internal static void Wait(Player player, Quest quest, TimeSpan time)
    {
        if (Find(quest.Name) is { } definition && quest.Of(player) is { State: QuestState.Active } on)
        {
            on.WaitUntil = DateTimeOffset.UtcNow + time;
            on.WaitTold = false;
            _ = InTurn(player.Id, () => Db.Query($"UPDATE {Db.Table("character_quests")} SET wait_until = {on.WaitUntil.ToUnixTimeSeconds()} WHERE {At(player, definition, on)}"));
        }
    }

    internal static int Count(Player player, Quest quest, ulong what, int by)
    {
        if (Find(quest.Name) is not { } definition || quest.Of(player) is not { State: QuestState.Active } on || by < 1)
        {
            return 0;
        }
        _ = InTurn(player.Id, () => Db.Query($"""
            INSERT INTO {Db.Table("character_quest_counts")} (character_id, quest_id, what, count)
              SELECT character_id, quest_id, {what}, {by} FROM {Db.Table("character_quests")} WHERE {At(player, definition, on)}
              ON DUPLICATE KEY UPDATE count = count + {by}
            """));
        on.Set(what, on.Counted(what) + by);
        return on.Counted(what);
    }

    // Only while they are where the zone thinks: a planet's zone that they have left may be late.
    private static Db.Name At(Player player, Definition quest, QuestProgress on) =>
        new($"character_id = {player.Id} AND quest_id = {quest.Id} AND state = 'active' AND step = {on.Step} AND times_taken = {on.TimesTaken}");

    // A player's changes go to the database one after the other, each when it is known what
    // became of the one before.
    private static async Task<T> InTurn<T>(ulong player, Func<Task<T>> what)
    {
        Task before = mTurns.GetValueOrDefault(player, Task.CompletedTask);
        TaskCompletionSource over = new();
        mTurns[player] = over.Task;
        await before;
        try
        {
            return await what();
        }
        finally
        {
            if (mTurns[player] == over.Task)
            {
                mTurns.Remove(player);
            }
            over.SetResult();
        }
    }

    // What a function of the database says; null if nothing has changed. Then what is kept there
    // counts. "saved" if only the answer was lost: `wanted` is how it has to look then.
    private static Task<string?> Ask(Player player, Definition quest, QuestProgress? before, string what, FormattableString sql, Func<QuestProgress, bool> wanted) =>
        InTurn(player.Id, async () =>
        {
            string answer = "";
            for (int i = 0; i < Tries && answer == ""; i++)
            {
                answer = await Db.Query(sql) is [Row row, ..] ? row.Text(0) : "";
            }
            if (answer != "" && !answer.StartsWith('-'))
            {
                return answer;
            }

            Dictionary<string, QuestProgress> read = [];
            bool known = await Read(player, read, new() { [quest.Quest.Name] = quest }, quest);
            QuestProgress? now = known ? read[quest.Quest.Name] : before;
            if (known && wanted(now!))
            {
                Error($"Quest {quest.Quest}: player {player.Id}, {what} was saved, but the answer was lost: a reward is there at the next login");
                return "saved";
            }
            Error($"Quest {quest.Quest}: player {player.Id}, {what} was refused ({answer})");
            if (mPlayers.TryGetValue(player.Id, out var mine))
            {
                if (now != null)
                {
                    mine[quest.Quest.Name] = now;
                }
                else
                {
                    mine.Remove(quest.Quest.Name);
                }
                ShowJournal(player);
            }
            return null;
        });

    private static void Tell(Player player, Quest quest, string what, int from, int step)
    {
        ShowJournal(player);
        ScriptHost.Raise(new ScriptEvent(what, player.Id).With("quest", quest.Name).With("from_step", from).With("step", step));
    }

    /// <summary>Tells of waits that are over.</summary>
    internal static void Tick(ulong now)
    {
        if (now < mLookAt)
        {
            return;
        }
        mLookAt = now + 1000;
        DateTimeOffset time = DateTimeOffset.UtcNow;
        foreach ((ulong player, Dictionary<string, QuestProgress> quests) in mPlayers)
        {
            foreach (QuestProgress quest in quests.Values)
            {
                if (!quest.WaitTold && quest.WaitUntil > DateTimeOffset.UnixEpoch && quest.WaitUntil <= time)
                {
                    quest.WaitTold = true;
                    ScriptHost.Raise(new ScriptEvent("quest_wait_over", player).With("quest", quest.Quest.Name).With("step", quest.Step));
                }
            }
        }
    }

    //=========================
    // rewards
    //=========================

    // What chance gives. The same each time it is asked for the same step: who had no room, or
    // whose zone went down meanwhile, doesn't get another one.
    private static uint Draw(Player player, Definition quest, QuestProgress at, int group)
    {
        ulong mixed = 0;
        foreach (ulong part in (ulong[])[player.Id, quest.Id, (ulong)at.TimesTaken, (ulong)at.Step, (ulong)group])
        {
            mixed = (mixed ^ part) + 0x9E3779B97F4A7C15;
            mixed = (mixed ^ (mixed >> 30)) * 0xBF58476D1CE4E5B9;
            mixed = (mixed ^ (mixed >> 27)) * 0x94D049BB133111EB;
            mixed ^= mixed >> 31;
        }
        return (uint)(mixed >> 32);
    }

    // Experience and standing have a limit.
    private static Reward Fitting(Player player, Reward reward) => reward.Kind switch
    {
        RewardKind.Experience => reward with { Amount = Zone.Call("player_experience_room", player.Id, reward.What, reward.Amount).Int },
        RewardKind.Faction => reward with { Amount = Zone.Call("player_standing_room", player.Id, reward.What, reward.Amount).Int },
        _ => reward
    };

    // As sf_QuestStep reads them.
    private static string Written(List<Reward> rewards) => JsonSerializer.Serialize(rewards.OrderBy(r => r.Things > 0).Select(r =>
        new Dictionary<string, object> { ["kind"] = r.Kind.ToString().ToLowerInvariant(), ["id"] = r.Id, ["name"] = r.What, ["family"] = r.Kind == RewardKind.Resource ? (int)World.PlanetId : r.Family, ["amount"] = r.Amount }));

    // The database has it all; now the zone and the client. Whoever has left meanwhile
    // finds it at the next login.
    private static void HandOut(Player player, List<Reward> rewards, string[] made)
    {
        foreach (Reward reward in rewards)
        {
            switch (reward.Kind)
            {
                case RewardKind.Credits:
                    Zone.Call("player_pay", player.Id, reward.Amount, true);
                    break;
                case RewardKind.Bank:
                    Zone.Call("player_bank_changed", player.Id);
                    break;
                case RewardKind.Experience:
                    Zone.Call("player_experience", player.Id, reward.What, reward.Amount, true);
                    break;
                case RewardKind.Faction:
                    Zone.Call("player_standing_add", player.Id, reward.What, reward.Amount, true);
                    break;
                case RewardKind.Badge:
                    Zone.Call("player_badge", player.Id, reward.What, true);
                    break;
                case RewardKind.Command:
                    Zone.Call("player_learn", player.Id, reward.What, true);
                    break;
            }
        }
        foreach (string thing in made)
        {
            // r1234: a container of a resource
            ulong id = ulong.Parse(thing.AsSpan(thing[0] == 'r' ? 1 : 0), CultureInfo.InvariantCulture);
            Zone.Call("player_item_ready", thing[0] == 'r' ? [player.Id, id, true] : [player.Id, id]);
        }
    }

    //=========================

    // The client's quest journal has only the quests its own tables describe.
    internal static void ShowTask(Player player, Quest quest, int task, string what, int number, int of)
    {
        if (Find(quest.Name) is { List: not "" } definition)
        {
            Zone.Call("player_journal_task", player.Id, definition.List, task, what, number, of);
        }
    }

    internal static void ShowJournal(Player player)
    {
        List<string> active = [], completed = [], lists = [];
        foreach (QuestProgress quest in Of(player).OrderBy(q => q.TakenAt))
        {
            bool on = quest.State == QuestState.Active;
            if (Find(quest.Quest.Name) is not { } definition || !(on || quest.TimesDone > 0))
            {
                continue;
            }
            if (definition.Row != "")
            {
                (on ? active : completed).Add(definition.Row);
            }
            foreach ((int step, List<string> rows) in definition.Rows)
            {
                if (!on || step < quest.Step && step != 0)
                {
                    completed.AddRange(rows);
                }
                else if (step == 0 || step == quest.Step)
                {
                    active.AddRange(rows);
                }
            }
            if (definition.List != "")
            {
                if (Shown.TryGetValue(definition.Quest.Name, out Func<Player, QuestProgress, (int On, int Done)>? which))
                {
                    (int onNow, int done) = which(player, quest);
                    lists.Add($"{definition.List} {(on ? onNow : 0)} {(on ? done : done | onNow)} {(on ? 0 : 1)} {lists.Count + 1}");
                    continue;
                }
                // its tasks are the steps; the ones before the current are done
                int task = Math.Clamp(quest.Step - 1, 0, 15), before = (1 << task) - 1;
                lists.Add($"{definition.List} {(on ? 1 << task : 0)} {(on ? before : before | 1 << task)} {(on ? 0 : 1)} {lists.Count + 1}");
            }
        }
        // what is done again and again (a row for each time) is on, not completed
        Zone.Call("player_journal", player.Id, string.Join(' ', active.Distinct()), string.Join(' ', completed.Except(active)), string.Join(' ', lists));
    }

    private static void Error(string text) => ScriptHost.Log(LogLevel.Error, text);
}
