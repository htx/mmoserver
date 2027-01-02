namespace Scripts.Tests;

// What dotnet_scripts_unittest.cc starts. They tell it by events what they do.

[Script("test/delay")]
public sealed class DelayTest : Script
{
    protected override async Task Run()
    {
        Raise(new ScriptEvent("started", 1));
        await Delay(TimeSpan.FromMilliseconds(500));
        Raise(new ScriptEvent("first", 1));
        await Delay(TimeSpan.FromMilliseconds(500));
        Raise(new ScriptEvent("second", 1));
    }
}

[Script("test/wait")]
public sealed class WaitTest : Script
{
    protected override async Task Run()
    {
        ScriptEvent? died = await WaitEvent("creature_died", 0xFEDCBA9876543210);
        ScriptEvent? again = await WaitEvent("creature_died", 0xFEDCBA9876543210, TimeSpan.FromSeconds(10));
        Raise(new ScriptEvent("waited", died!.Subject, died.Source)
            .With("again", again == null ? "never" : "came")
            .With("double", died.Number("weight") * 2)
            .With("name", died.Text("name")));
    }
}

[Script("test/listen")]
public sealed class ListenTest : Script
{
    protected override Task Run()
    {
        On("bang", _ => throw new InvalidOperationException("on purpose"));
        On("bang", e => Raise(new ScriptEvent("heard", e.Subject)));
        On("bang", async e =>
        {
            await Delay(TimeSpan.FromMilliseconds(100));
            Raise(new ScriptEvent("heard_late", e.Subject));
        });
        IDisposable once = null!;
        once = On("bang", e =>
        {
            once.Dispose();
            Raise(new ScriptEvent("heard_once", e.Subject));
        });
        return Task.CompletedTask;
    }
}

[Script("test/thread")]
public sealed class ThreadTest : Script
{
    protected override async Task Run()
    {
        int sum = await Task.Run(() => Enumerable.Range(1, 100).Sum());
        World.SystemMessage($"{World.Planet} {World.PlanetId}: {sum} ä");       // back on the zone's thread
        try
        {
            await Task.Run(() => World.SystemMessage("from another thread"));
        }
        catch (InvalidOperationException)
        {
            Raise(new ScriptEvent("refused", 1));
        }
    }
}

[Script("test/stop")]
public sealed class StopTest : Script
{
    protected override async Task Run()
    {
        Raise(new ScriptEvent("up", 1));
        try
        {
            await WaitEvent("never");
        }
        finally
        {
            Raise(new ScriptEvent("down", 1));
        }
    }
}

// quests_unittest.cc: does what it is told to, for its subject, and tells how that ended.
[Script("test/quest")]
public sealed class QuestTest : Script
{
    private readonly Quest mQuest = new("hunt"), mTasks = new("gangs");

    // two hunts at a time, the first task is behind him: the second is done when the quest has counted something
    private Task<bool> ShowTasks(Player player)
    {
        mTasks.Tasks((_, quest) => quest.Counted(1) > 0 ? (0b100, 0b011) : (0b110, 0b001));
        mTasks.ShowTasks(player);
        mTasks.ShowCount(player, 1, "@quest/groundquests:destroy_counter", mTasks.Count(player, 1), 15);
        mTasks.ShowTasks(player);
        return Task.FromResult(true);
    }

    protected override Task Run()
    {
        On("do", async e =>
        {
            Player player = new(e.Subject);
            int number = (int)e.Number("number");
            string what = e.Text("what");
            bool done = await (what switch
            {
                "start" => mQuest.Start(player),
                "advance" => mQuest.Advance(player, number),
                "finish" => mQuest.Finish(player),
                "choose" => mQuest.Finish(player, mQuest.Rewards(mQuest.StepOf(player)).Where(r => r.Chosen && r.Amount == number).ToArray()),
                "fail" => mQuest.Fail(player, TimeSpan.FromSeconds(number)),
                "count" => Task.FromResult(mQuest.Count(player, (ulong)number) > 0),
                "once" => Task.FromResult(mQuest.CountOnce(player, (ulong)number)),
                "tasks" => ShowTasks(player),
                _ => Task.FromResult(QuestBook.IsReady(player))
            });
            Raise(new ScriptEvent("did", player.Id).With("what", what).With("done", done ? 1 : 0));
        });
        On("ask", e =>
        {
            QuestProgress? now = mQuest.Of(new Player(e.Subject));
            Raise(new ScriptEvent("told", e.Subject).With("state", $"{now?.State}").With("step", mQuest.StepOf(new Player(e.Subject)))
                .With("counted", now?.Counts.Values.Sum() ?? 0).With("different", now?.Counts.Count ?? 0).With("waiting", now?.Waiting == true ? 1 : 0)
                .With("can_start", mQuest.CanStart(new Player(e.Subject)) ? 1 : 0));
        });
        return Task.CompletedTask;
    }
}
