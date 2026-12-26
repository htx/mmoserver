using System.Numerics;
using System.Runtime.CompilerServices;

namespace Mmo.Scripting;

/// <summary>
/// Marks a script. Its name is its path under data/script without the ending
/// ("world/common/weather"): what the database names (config_zone_scripts).
/// </summary>
[AttributeUsage(AttributeTargets.Class, Inherited = false)]
public sealed class ScriptAttribute(string? name = null, [CallerFilePath] string file = "") : Attribute
{
    public string Name { get; } = name ?? ScriptName.Of(file);
}

/// <summary>
/// A script of the zone. Everything in it runs on the zone's own thread, one
/// piece at a time: waiting (await) lets the zone go on, a long calculation
/// holds it up.
/// </summary>
public abstract class Script
{
    private readonly CancellationTokenSource mStop = new();

    /// <summary>
    /// Starts the script. What it listens to with <see cref="On(string, Action{ScriptEvent}, ulong)"/>
    /// goes on after this returns.
    /// </summary>
    protected internal abstract Task Run();

    /// <summary>The script's name, for the log.</summary>
    public string Name { get; internal set; } = "";

    /// <summary>Cancelled when the script is stopped: a new version is loaded, or the zone shuts down.</summary>
    protected CancellationToken Stopping => mStop.Token;

    /// <summary>Goes on after a time, at the zone's next tick.</summary>
    protected Task Delay(TimeSpan time) => ScriptHost.Delay(this, time);

    /// <summary>
    /// Waits for an event about <paramref name="subject"/> (0: about anything).
    /// Null if it didn't come within <paramref name="timeout"/>.
    /// </summary>
    protected Task<ScriptEvent?> WaitEvent(string name, ulong subject = 0, TimeSpan? timeout = null) =>
        ScriptHost.WaitEvent(this, name, subject, timeout);

    /// <summary>For <see cref="On(string, Action{ScriptEvent}, ulong)"/>: whatever happens.</summary>
    protected const string AnyEvent = "*";

    /// <summary>
    /// Calls <paramref name="handler"/> for every such event until the script
    /// stops or the result is disposed.
    /// </summary>
    protected IDisposable On(string name, Action<ScriptEvent> handler, ulong subject = 0) =>
        ScriptHost.On(this, name, e => { handler(e); return Task.CompletedTask; }, subject);

    /// <summary>The same for a handler that waits; the next event doesn't wait for it.</summary>
    protected IDisposable On(string name, Func<ScriptEvent, Task> handler, ulong subject = 0) =>
        ScriptHost.On(this, name, handler, subject);

    /// <summary>
    /// Starts another script. It stops with this one; a <see cref="PlayerScript"/>
    /// also when its player leaves the zone.
    /// </summary>
    protected void Start(Script script) => ScriptHost.Start(this, script);

    /// <summary>Stops a script started with <see cref="Start"/>.</summary>
    protected static void End(Script script) => ScriptHost.Stop(script);

    /// <summary>In charge of the talk of every NPC with this conversation.</summary>
    protected void Converse(int conversation, IConversation talk) => ScriptHost.InCharge(this, (Question.Greeting, (ulong)conversation), talk);

    /// <summary>Called when a player speaks to this NPC, instead of what NPCs do then.</summary>
    protected void OnTalk(Npc npc, Action<Player> spokenTo) => ScriptHost.InCharge(this, (Question.TalkTo, npc.Id), spokenTo);

    /// <summary>Called when a player uses this thing (a terminal), instead of what it does.</summary>
    protected void OnUse(WorldObject thing, Action<Player> used) => ScriptHost.InCharge(this, (Question.UseThing, thing.Id), used);

    /// <summary>Called when a player uses an item of this type. Items made before this keep their own use.</summary>
    protected void OnUse(int itemType, Action<Player, Item> used) => ScriptHost.InCharge(this, (Question.UseItem, (ulong)itemType), used);

    /// <summary>
    /// A new NPC, from the templates (non_persistent_npcs). It goes when the
    /// script stops. Null if the zone couldn't make it.
    /// </summary>
    protected async Task<Npc?> Spawn(ulong template, Place place)
    {
        Npc npc = new(Zone.Call("npc_create", template, place.Cell, place.Position.X, place.Position.Y, place.Position.Z,
            place.Facing, place.Seated, place.For?.Id ?? 0, place.Calm, place.Name).Integer);
        if (npc.Id == 0)
        {
            return null;
        }
        var owned = ScriptHost.Own(this, npc);
        owned.Ready = await WaitEvent("npc_ready", npc.Id, TimeSpan.FromSeconds(10)) != null;
        return owned.Ready ? npc : null;
    }

    /// <summary>
    /// A building of the client's ("object/building/..."), rooms and all. It goes when the script
    /// stops; who is inside then stands in the open.
    /// </summary>
    protected Building Build(string template, Vector3 position, float facing = 0)
    {
        Building building = new(Zone.Call("building_create", template, position.X, position.Y, position.Z, facing).Integer);
        ScriptHost.Own(this, building).Ready = true;
        return building;
    }

    /// <summary>
    /// A thing of the client's ("object/tangible/...") that can be used (<see cref="OnUse(WorldObject, Action{Player})"/>),
    /// with a name from its string files. It goes when the script stops.
    /// </summary>
    protected WorldObject Put(string template, (string File, string Key) name, Place place)
    {
        WorldObject thing = new(Zone.Call("thing_create", template, name.File, name.Key, place.Cell, place.Position.X, place.Position.Y, place.Position.Z, place.Facing).Integer);
        ScriptHost.Own(this, thing).Ready = true;
        return thing;
    }

    /// <summary>Raises an event for every script; delivered with the next tick.</summary>
    protected static void Raise(ScriptEvent e) => ScriptHost.Raise(e);

    /// <summary>Writes to the zone's log.</summary>
    protected void Log(string text) => ScriptHost.Log(LogLevel.Info, $"{Name}: {text}");

    protected void LogError(string text) => ScriptHost.Log(LogLevel.Error, $"{Name}: {text}");

    internal bool Stopped => mStop.IsCancellationRequested;
    internal void Stop() => mStop.Cancel();
}

/// <summary>A script for one player: it stops when the player leaves the zone.</summary>
public abstract class PlayerScript(Player player) : Script
{
    public Player Player { get; } = player;
}

internal static class ScriptName
{
    // "/any/where/data/script/world/common/weather.cs", or the database's
    // "script/world/common/weather.cs": "world/common/weather".
    internal static string Of(string path)
    {
        path = "/" + path.Replace('\\', '/');
        const string folder = "/script/";
        int at = path.LastIndexOf(folder, StringComparison.Ordinal);
        path = at >= 0 ? path[(at + folder.Length)..] : path[1..];
        int dot = path.LastIndexOf('.');
        return dot > path.LastIndexOf('/') ? path[..dot] : path;
    }
}
