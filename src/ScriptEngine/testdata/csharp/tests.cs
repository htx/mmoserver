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
