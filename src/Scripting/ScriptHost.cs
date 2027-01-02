using System.Collections.Concurrent;
using System.Reflection;
using System.Runtime.Loader;

namespace Mmo.Scripting;

// ScriptQuestion in src/ScriptEngine/DotNetScripts.h.
internal enum Question
{
    Greeting = 1,
    Offers = 2,
    Answered = 3,
    TalkTo = 4,
    UsesItem = 5,
    UseItem = 6,
    UseThing = 7,
    OpenThing = 8,
    PutInto = 9,
    TakeThing = 10
}

internal enum LogLevel
{
    Info = 0,
    Warning = 1,
    Error = 2
}

/// <summary>
/// Runs the scripts: loads Scripts.dll, and again when it changes, starts
/// them, and lets them go on when what they wait for has come. All of it
/// happens in the zone's calls (Exports), on its thread.
/// </summary>
internal static class ScriptHost
{
    // How often a changed Scripts.dll is looked for. It is loaded when it
    // hasn't changed since the last look: whoever writes it is done then.
    private const ulong LookEvery = 1000;

    private sealed class Timer(Script script, TaskCompletionSource done)
    {
        public readonly Script Script = script;
        public readonly TaskCompletionSource Done = done;
    }

    private sealed class Waiter(Script script, string name, ulong subject, ulong until)
    {
        public readonly Script Script = script;
        public readonly string Name = name;
        public readonly ulong Subject = subject;
        public readonly ulong Until = until;            // 0: no limit
        public readonly TaskCompletionSource<ScriptEvent?> Done = new();
    }

    private sealed class Listener(Script script, string name, ulong subject, Func<ScriptEvent, Task> handler) : IDisposable
    {
        public readonly Script Script = script;
        public readonly string Name = name;
        public readonly ulong Subject = subject;
        public readonly Func<ScriptEvent, Task> Handler = handler;
        public bool Removed;

        public void Dispose()
        {
            Removed = true;
            mListeners.Remove(this);
        }
    }

    // What a script has put into the world.
    internal sealed class Owned(Script script, WorldObject what)
    {
        public readonly Script Script = script;
        public readonly WorldObject Object = what;
        public bool Ready;                              // it is there: once it isn't, it is gone
    }

    // One version of Scripts.dll. Loaded from memory: the file can be
    // replaced while the zone runs.
    private sealed class Version(string name) : AssemblyLoadContext(name, isCollectible: true)
    {
        public readonly Dictionary<string, Type> Types = [];
        public CombatRules? Rules;
        public MedicineRules? Medicine;

        protected override Assembly? Load(AssemblyName wanted) =>
            wanted.Name == typeof(ScriptHost).Assembly.GetName().Name ? typeof(ScriptHost).Assembly : null;
    }

    private sealed class ZoneThread : SynchronizationContext
    {
        private readonly ConcurrentQueue<(SendOrPostCallback, object?)> mWork = new();

        public override void Post(SendOrPostCallback call, object? state) => mWork.Enqueue((call, state));

        public override void Send(SendOrPostCallback call, object? state)
        {
            CheckThread();
            call(state);
        }

        public void Drain()
        {
            // what is posted meanwhile waits for the next tick
            for (int left = mWork.Count; left > 0 && mWork.TryDequeue(out var work); left--)
            {
                try
                {
                    work.Item1(work.Item2);
                }
                catch (Exception e)
                {
                    Log(LogLevel.Error, $"A script failed: {e}");
                }
            }
        }
    }

    private static readonly ZoneThread mContext = new();
    private static readonly PriorityQueue<Timer, (ulong, ulong)> mTimers = new();
    private static readonly List<Waiter> mWaiters = [];
    private static readonly List<Listener> mListeners = [];
    private static readonly List<Script> mScripts = [];
    private static readonly Dictionary<Script, Script> mParents = [];
    private static readonly List<Owned> mOwned = [];
    private static readonly Dictionary<(Question, ulong), (Script Script, object Handler)> mInCharge = [];
    private static readonly List<string> mWanted = [];      // what the zone has started, by name

    private static int mThread;
    private static ulong mNow, mOrder, mLookAt;
    private static string mFile = "";
    private static (DateTime, long) mLoaded, mSeen;
    private static Version? mVersion;

    internal static NativeApi Zone;
    internal static ulong Now => mNow;

    internal static void Start(string directory)
    {
        mThread = Environment.CurrentManagedThreadId;
        mFile = Path.Combine(directory, "scripts", "Scripts.dll");
        TaskScheduler.UnobservedTaskException += (_, e) =>
        {
            Log(LogLevel.Error, $"A script failed: {e.Exception}");
            e.SetObserved();
        };
        mLoaded = mSeen = Stamp();
        mVersion = Load();
        UseRules();
    }

    internal static void CheckThread()
    {
        if (Environment.CurrentManagedThreadId != mThread)
        {
            throw new InvalidOperationException("Only the zone's thread can do this. After an await with "
                + "ConfigureAwait(false), and in Task.Run, a script is on another one.");
        }
    }

    // Runs a script's code: what it awaits goes on here too.
    internal static void Enter(Action action)
    {
        SynchronizationContext? before = SynchronizationContext.Current;
        SynchronizationContext.SetSynchronizationContext(mContext);
        try
        {
            action();
        }
        catch (Exception e)
        {
            Log(LogLevel.Error, $"The scripts failed: {e}");
        }
        finally
        {
            SynchronizationContext.SetSynchronizationContext(before);
        }
    }

    //=========================
    // the zone's calls
    //=========================

    /// <summary>Starts a script by the database's path; false if there is no such C# script.</summary>
    internal static bool Run(string path)
    {
        string name = ScriptName.Of(path);
        if (mVersion == null || !mVersion.Types.TryGetValue(name, out Type? type))
        {
            return false;
        }
        mWanted.Add(name);
        Start(name, type);
        return true;
    }

    internal static void Event(ScriptEvent e)
    {
        // the scripts hear quests_loaded
        if (e.Name == "player_entered_zone")
        {
            _ = QuestBook.Load(e.Subject);
        }
        Deliver(e);
        if (e.Name == "player_left_zone")
        {
            // after the scripts have heard of it themselves
            foreach (Script script in mScripts.Where(s => s is PlayerScript p && p.Player.Id == e.Subject).ToArray())
            {
                Stop(script);
            }
            QuestBook.Left(e.Subject);
        }
    }

    internal static long? Ask(Question question, ulong[] values)
    {
        switch (question)
        {
            case Question.Greeting or Question.Offers or Question.Answered:
                if (!mInCharge.TryGetValue((Question.Greeting, values[2]), out var talk))
                {
                    return null;
                }
                (IConversation conversation, Npc npc, Player player) = ((IConversation)talk.Handler, new Npc(values[0]), new Player(values[1]));
                return question switch
                {
                    Question.Greeting => conversation.Greeting(player, npc),
                    Question.Offers => conversation.Offers(player, npc, (int)values[3]) ? 1 : 0,
                    _ => conversation.Answered(player, npc, (int)values[3], (int)values[4])
                };
            case Question.TalkTo when mInCharge.TryGetValue((question, values[0]), out var spokenTo):
                return ((Func<Player, bool>)spokenTo.Handler)(new Player(values[1])) ? 1 : 0;
            case Question.UseThing when mInCharge.TryGetValue((question, values[0]), out var usedThing):
                ((Action<Player>)usedThing.Handler)(new Player(values[1]));
                return 1;
            case Question.OpenThing or Question.TakeThing when mInCharge.TryGetValue((question, values[0]), out var may):
                return ((Func<Player, bool>)may.Handler)(new Player(values[1])) ? 1 : 0;
            case Question.PutInto when mInCharge.TryGetValue((question, values[0]), out var putInto):
                if (putInto.Handler is Action<Player, Item, Item> onto)
                {
                    onto(new Player(values[1]), new Item(values[3]), new Item(values[2]));
                }
                else
                {
                    ((Action<Player, Item>)putInto.Handler)(new Player(values[1]), new Item(values[2]));
                }
                return 1;
            case Question.UsesItem:
                return mInCharge.ContainsKey((Question.UseItem, values[0])) ? 1 : null;
            case Question.UseItem when mInCharge.TryGetValue((question, values[2]), out var used):
                ((Action<Player, Item>)used.Handler)(new Player(values[1]), new Item(values[0]));
                return 1;
            default:
                return null;
        }
    }

    private static void Deliver(ScriptEvent e)
    {
        // A copy of each: whoever goes on may wait for the same event again,
        // and doesn't mean this one.
        foreach (Waiter waiter in mWaiters.ToArray())
        {
            if (waiter.Name == e.Name && (waiter.Subject == 0 || waiter.Subject == e.Subject) && mWaiters.Remove(waiter))
            {
                waiter.Done.TrySetResult(e);
            }
        }
        foreach (Listener listener in mListeners.ToArray())
        {
            if (!listener.Removed && (listener.Name == e.Name || listener.Name == "*") && (listener.Subject == 0 || listener.Subject == e.Subject))
            {
                _ = Watch(listener.Script, () => listener.Handler(e), $"failed at {e.Name}");
            }
        }
    }

    internal static void Tick(ulong now)
    {
        mNow = now;
        mContext.Drain();
        // timers set by these are for the next tick at the earliest
        ulong last = mOrder;
        while (mTimers.TryPeek(out Timer? timer, out (ulong At, ulong Order) due) && due.At <= now && due.Order <= last)
        {
            mTimers.Dequeue();
            timer.Done.TrySetResult();
        }
        foreach (Waiter waiter in mWaiters.Where(w => w.Until != 0 && w.Until <= now).ToArray())
        {
            if (mWaiters.Remove(waiter))
            {
                waiter.Done.TrySetResult(null);
            }
        }
        QuestBook.Tick(now);
        if (now >= mLookAt)
        {
            mLookAt = now + LookEvery;
            Look();
        }
    }

    internal static void Stop()
    {
        foreach (Script script in mScripts.ToArray())
        {
            Stop(script);
        }
    }

    // It hears of nothing more, and what it waits for ends: its code runs to
    // its end now (finally blocks). What it put into the world goes.
    internal static void Stop(Script script)
    {
        if (script.Stopped)
        {
            return;
        }
        foreach (Script child in mParents.Where(p => p.Value == script).Select(p => p.Key).ToArray())
        {
            Stop(child);
        }
        script.Stop();
        mScripts.Remove(script);
        mParents.Remove(script);
        mListeners.RemoveAll(listener => listener.Script == script && (listener.Removed = true));
        foreach (var key in mInCharge.Where(c => c.Value.Script == script).Select(c => c.Key).ToArray())
        {
            mInCharge.Remove(key);
        }

        var timers = mTimers.UnorderedItems.Where(t => t.Element.Script != script).ToArray();
        Timer[] ended = [.. mTimers.UnorderedItems.Select(t => t.Element).Where(t => t.Script == script)];
        mTimers.Clear();
        mTimers.EnqueueRange(timers);
        Waiter[] waiters = [.. mWaiters.Where(w => w.Script == script)];
        mWaiters.RemoveAll(w => w.Script == script);
        foreach (Timer timer in ended)
        {
            timer.Done.TrySetCanceled();
        }
        foreach (Waiter waiter in waiters)
        {
            waiter.Done.TrySetCanceled();
        }

        foreach (Owned owned in mOwned.Where(o => o.Script == script).ToArray())
        {
            try
            {
                owned.Object.Destroy();
            }
            catch (Exception e)
            {
                Log(LogLevel.Error, $"{script.Name} could not take {owned.Object} away: {e}");
            }
        }
        mOwned.RemoveAll(o => o.Script == script);
    }

    //=========================
    // the scripts' calls
    //=========================

    internal static Task Delay(Script script, TimeSpan time)
    {
        CheckThread();
        if (script.Stopped)
        {
            return Task.FromCanceled(new CancellationToken(true));
        }
        TaskCompletionSource done = new();
        mTimers.Enqueue(new Timer(script, done), (mNow + (ulong)Math.Max(0, time.TotalMilliseconds), ++mOrder));
        return done.Task;
    }

    internal static Task<ScriptEvent?> WaitEvent(Script script, string name, ulong subject, TimeSpan? timeout)
    {
        CheckThread();
        if (script.Stopped)
        {
            return Task.FromCanceled<ScriptEvent?>(new CancellationToken(true));
        }
        ulong until = timeout.HasValue ? Math.Max(1, mNow + (ulong)Math.Max(0, timeout.Value.TotalMilliseconds)) : 0;
        Waiter waiter = new(script, name, subject, until);
        mWaiters.Add(waiter);
        return waiter.Done.Task;
    }

    internal static IDisposable On(Script script, string name, Func<ScriptEvent, Task> handler, ulong subject)
    {
        CheckThread();
        Listener listener = new(script, name, subject, handler);
        if (!script.Stopped)
        {
            mListeners.Add(listener);
        }
        return listener;
    }

    internal static void InCharge(Script script, (Question, ulong) of, object handler)
    {
        CheckThread();
        if (script.Stopped)
        {
            return;
        }
        if (mInCharge.TryGetValue(of, out var other) && other.Script != script)
        {
            Log(LogLevel.Warning, $"{script.Name} takes over from {other.Script.Name}: {of}");
        }
        mInCharge[of] = (script, handler);
    }

    internal static Owned Own(Script script, WorldObject what)
    {
        mOwned.RemoveAll(o => o.Script == script && o.Ready && !o.Object.Exists);
        Owned owned = new(script, what);
        mOwned.Add(owned);
        return owned;
    }

    internal static void Start(Script parent, Script script)
    {
        CheckThread();
        if (parent.Stopped)
        {
            return;
        }
        script.Name = script is PlayerScript forPlayer ? $"{parent.Name} of {forPlayer.Player.Id}" : $"{parent.Name}/{script.GetType().Name}";
        mParents[script] = parent;
        mScripts.Add(script);
        _ = Watch(script, script.Run, "stopped");
    }

    internal static void Raise(ScriptEvent e) => Exports.Raise(e);

    internal static void Log(LogLevel level, string text) => Exports.Log(level, text);

    //=========================

    private static void Start(string name, Type type)
    {
        try
        {
            Script script = (Script)Activator.CreateInstance(type)!;
            script.Name = name;
            mScripts.Add(script);
            _ = Watch(script, script.Run, "stopped");
        }
        catch (Exception e)
        {
            Log(LogLevel.Error, $"{name} could not start: {(e as TargetInvocationException)?.InnerException ?? e}");
        }
    }

    // A script's failure is its own: it is logged, everything else goes on.
    private static async Task Watch(Script script, Func<Task> run, string what)
    {
        try
        {
            await run();
        }
        catch (OperationCanceledException) when (script.Stopped)
        {
        }
        catch (Exception e)
        {
            Log(LogLevel.Error, $"{script.Name} {what}: {e}");
        }
    }

    private static void UseRules()
    {
        CombatHost.Rules = mVersion?.Rules;
        Log(LogLevel.Info, CombatHost.Rules is { } rules ? $"Combat rules: {rules.GetType()}" : "No combat rules: attacks use the old fixed ones");
        MedicineHost.Rules = mVersion?.Medicine;
        if (MedicineHost.Rules == null)
        {
            Log(LogLevel.Warning, "No medicine rules: nobody can eat or heal");
        }
    }

    private static (DateTime, long) Stamp()
    {
        FileInfo file = new(mFile);
        return file.Exists ? (file.LastWriteTimeUtc, file.Length) : default;
    }

    private static Version? Load()
    {
        if (!File.Exists(mFile))
        {
            Log(LogLevel.Warning, $"No C# scripts: {mFile} is not there");
            return null;
        }
        Version version = new($"scripts {mLoaded.Item1:HH:mm:ss}");
        try
        {
            string symbols = Path.ChangeExtension(mFile, ".pdb");
            using MemoryStream code = new(File.ReadAllBytes(mFile));
            using MemoryStream? lines = File.Exists(symbols) ? new(File.ReadAllBytes(symbols)) : null;
            foreach (Type type in version.LoadFromStream(code, lines).GetTypes())
            {
                // the combat rules aren't started, but asked
                if (type.IsSubclassOf(typeof(CombatRules)) && !type.IsAbstract)
                {
                    if (version.Rules != null)
                    {
                        throw new InvalidDataException($"{type} and {version.Rules.GetType()} are both combat rules");
                    }
                    version.Rules = (CombatRules)Activator.CreateInstance(type)!;
                    continue;
                }
                // the medicine rules as well
                if (type.IsSubclassOf(typeof(MedicineRules)) && !type.IsAbstract)
                {
                    if (version.Medicine != null)
                    {
                        throw new InvalidDataException($"{type} and {version.Medicine.GetType()} are both medicine rules");
                    }
                    version.Medicine = (MedicineRules)Activator.CreateInstance(type)!;
                    continue;
                }
                if (type.GetCustomAttribute<ScriptAttribute>() is not { } script)
                {
                    continue;
                }
                if (type.IsAbstract || !type.IsSubclassOf(typeof(Script)))
                {
                    throw new InvalidDataException($"{type} has [Script] but is no Script");
                }
                if (!version.Types.TryAdd(script.Name, type))
                {
                    throw new InvalidDataException($"{type} and {version.Types[script.Name]} are both {script.Name}");
                }
            }
            return version;
        }
        catch (Exception e)
        {
            version.Unload();
            Log(LogLevel.Error, $"The C# scripts could not be loaded: "
                + ((e as ReflectionTypeLoadException)?.LoaderExceptions.FirstOrDefault() ?? e));
            return null;
        }
    }

    private static void Look()
    {
        (DateTime, long) stamp = Stamp();
        bool still = stamp == mSeen;
        mSeen = stamp;
        if (!still || stamp == mLoaded || stamp == default)
        {
            return;
        }
        mLoaded = stamp;
        // one that doesn't load leaves the old scripts running
        if (Load() is not { } version)
        {
            return;
        }
        Stop();
        mVersion?.Unload();
        mVersion = version;
        UseRules();
        QuestBook.Reload();
        foreach (string name in mWanted)
        {
            if (version.Types.TryGetValue(name, out Type? type))
            {
                Start(name, type);
            }
            else
            {
                Log(LogLevel.Warning, $"{name} is gone from the C# scripts");
            }
        }
        Log(LogLevel.Info, $"New C# scripts loaded, {mWanted.Count} started again");
    }
}
