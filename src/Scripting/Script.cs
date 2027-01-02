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
    protected void OnTalk(Npc npc, Action<Player> spokenTo) => OnTalk(npc, player => { spokenTo(player); return true; });

    /// <summary>The same for an NPC that isn't the script's own, a trainer: false, and it says what it always says.</summary>
    protected void OnTalk(Npc npc, Func<Player, bool> spokenTo) => ScriptHost.InCharge(this, (Question.TalkTo, npc.Id), spokenTo);

    /// <summary>Called when a player uses this thing (a terminal), instead of what it does.</summary>
    protected void OnUse(WorldObject thing, Action<Player> used) => ScriptHost.InCharge(this, (Question.UseThing, thing.Id), used);

    /// <summary>Called when a player uses an item of this type. Items made before this keep their own use.</summary>
    protected void OnUse(int itemType, Action<Player, Item> used) => ScriptHost.InCharge(this, (Question.UseItem, (ulong)itemType), used);

    /// <summary>
    /// The same with an entry of its own in the item's menu, "@file:key", instead of Use; also for clothes and jewelry,
    /// worn or not, and for a player who is dead.
    /// </summary>
    protected void OnUse(int itemType, string menu, Action<Player, Item> used)
    {
        Zone.Call("item_menu", itemType, menu);
        OnUse(itemType, used);
    }

    /// <summary>
    /// The same with several entries: those that begin with ">" are under the one before that doesn't (and does nothing by itself).
    /// <see cref="Item.Entry"/> says which one it is.
    /// </summary>
    protected void OnUse(int itemType, IEnumerable<string> menu, Action<Player, Item> used) => OnUse(itemType, string.Join('\n', menu), used);

    /// <summary>A container of this script's (<see cref="Put(string, ValueTuple{string, string}, Place, string, int, int)"/>): whether it opens for this player.</summary>
    protected void OnOpen(WorldObject thing, Func<Player, bool> opens) => ScriptHost.InCharge(this, (Question.OpenThing, thing.Id), opens);

    /// <summary>
    /// A player puts something of his into it, or drops it on it if it is an NPC of the script's. It is still in his inventory: the script takes it, or says why not.
    /// </summary>
    protected void OnPut(WorldObject thing, Action<Player, Item> put) => ScriptHost.InCharge(this, (Question.PutInto, thing.Id), put);

    /// <summary>A player drops something of his (the second) onto an item of this type (the first), both in his inventory: nothing happens but what the script does.</summary>
    protected void OnPut(int itemType, Action<Player, Item, Item> put) => ScriptHost.InCharge(this, (Question.PutInto, (ulong)itemType), put);

    /// <summary>
    /// A player takes this thing: out of a container of the script's, or off a corpse (<see cref="Npc.Carry"/>). Off a corpse: true, and it
    /// is gone from there, the script gives him what he gets; false, and it stays, the script says why. Out of a container the script does all.
    /// </summary>
    protected void OnTake(WorldObject thing, Func<Player, bool> takes) => ScriptHost.InCharge(this, (Question.TakeThing, thing.Id), takes);

    /// <summary>
    /// A window with a list, from which the player chooses a line: its number from 0, or null if he doesn't. The texts can be "@file:key".
    /// <paramref name="chooseOne"/>: what he is told ("@file:key") if he says yes without having chosen a line; then the list comes again.
    /// </summary>
    protected async Task<int?> Choose(Player player, string title, string prompt, IEnumerable<string> lines, string ok = "@ok", string cancel = "@cancel", string chooseOne = "")
    {
        lines = [.. lines];
        ulong window = Zone.Call("player_list", player.Id, title, prompt, string.Join('\n', lines), ok, cancel).Integer;
        TimeSpan until = World.Time + TimeSpan.FromMinutes(10);
        while (window != 0 && player.Exists && World.Time < until)
        {
            if (await WaitEvent("list_answered", player.Id, TimeSpan.FromSeconds(30)) is { } answer && (ulong)answer.Number("window") == window)
            {
                if (chooseOne != "" && answer.Number("line") < 0 && answer.Number("ok") != 0)
                {
                    string[] text = chooseOne.TrimStart('@').Split(':');
                    player.Tell(new Message(text[0], text[1]));
                    return await Choose(player, title, prompt, lines, ok, cancel, chooseOne);
                }
                return answer.Number("line") is >= 0 and double line ? (int)line : null;
            }
        }
        return null;
    }

    /// <summary>
    /// One of the client's scripted windows ("Script.calibration.game1") until something in it is pressed, or it is closed. Null if he has left, or
    /// didn't answer in ten minutes.
    /// </summary>
    protected async Task<WindowAnswer?> Show(Player player, Window window)
    {
        ulong id = Zone.Call("player_window", player.Id, window.Page, window.Commands).Integer;
        window.Shown = id;
        TimeSpan until = World.Time + TimeSpan.FromMinutes(10);
        while (id != 0 && player.Exists && World.Time < until)
        {
            if (await WaitEvent("window_answered", player.Id, TimeSpan.FromSeconds(30)) is { } answer && (ulong)answer.Number("window") == id)
            {
                return answer.Number("event") < 0 ? null : new WindowAnswer((int)answer.Number("event"), answer.Text("values").Split('\x1f'));
            }
        }
        if (id != 0 && player.Exists)
        {
            Zone.Call("player_window_close", player.Id, id);
        }
        return null;
    }

    /// <summary>Takes a window of <see cref="Show"/> away again, if it is still there: its answer is null.</summary>
    protected void Close(Player player, Window window)
    {
        if (window.Shown is not 0 and ulong id)
        {
            window.Shown = 0;
            Zone.Call("player_window_close", player.Id, id);
            Raise(new ScriptEvent("window_answered", player.Id).With("window", id).With("event", -1));
        }
    }

    /// <summary>
    /// Goes on when the zone has put up this building of the world's, with so many rooms: after its start that takes a while, and
    /// nothing can be put or spawned into a room that isn't there yet.
    /// </summary>
    protected async Task Stands(ulong building, int rooms)
    {
        while (Enumerable.Range(0, rooms + 1).Any(room => !new WorldObject(building + (ulong)room).Exists))
        {
            await Delay(TimeSpan.FromSeconds(2));
        }
    }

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
    /// with a name from its string files. It goes when the script stops. <paramref name="menu"/> is what its menu calls the use ("@file:key").
    /// One that <paramref name="holds"/> something is opened instead (<see cref="OnOpen"/>, <see cref="OnPut"/>). What
    /// is static ("object/static/...") is only to be seen, and in the way. To one with a <paramref name="conversation"/>
    /// a player can speak as to an NPC (<see cref="Converse"/>): an intercom. What the client's own world has there already has a
    /// number for the client: with that as <paramref name="known"/> it can be used.
    /// </summary>
    protected WorldObject Put(string template, (string File, string Key) name, Place place, string menu = "", int holds = 0, int conversation = 0, ulong known = 0)
    {
        WorldObject thing = new(Zone.Call("thing_create", template, name.File, name.Key, place.Cell, place.Position.X, place.Position.Y, place.Position.Z,
            place.Facing, menu, holds, conversation, known).Integer);
        ScriptHost.Own(this, thing).Ready = true;
        return thing;
    }

    /// <summary>A thing in one of the script's containers (<see cref="OnTake"/>).</summary>
    protected WorldObject Put(string template, (string File, string Key) name, WorldObject inside) => Put(template, name, new Place(inside.Id, default));

    /// <summary>
    /// In space: a ship of a kit (table space_npcs) for something that this player has to do. It goes when the script stops. It looks towards
    /// <paramref name="to"/>. A <paramref name="ward"/> flies with the player: it doesn't fight, no player hits it, and only what the script sends attacks it.
    /// Of the others at most <paramref name="attackers"/> attack him at a time (0: all). Without a player it is there for everybody: it flies as
    /// the script says, and attacks whom its kind attacks. Null: there is no such kit.
    /// </summary>
    protected SpaceShip? CallShip(Player? player, string kit, Vector3 place, Vector3 to, bool ward = false, int attackers = 0)
    {
        SpaceShip ship = new(Zone.Call("ship_call", player?.Id ?? 0, kit, place.X, place.Y, place.Z, to.X, to.Y, to.Z, ward, attackers).Integer);
        if (ship.Id == 0)
        {
            return null;
        }
        ScriptHost.Own(this, ship).Ready = true;
        return ship;
    }

    /// <summary>Raises an event for every script; delivered with the next tick.</summary>
    protected static void Raise(ScriptEvent e) => ScriptHost.Raise(e);

    /// <summary>Writes to the zone's log.</summary>
    protected void Log(string text) => ScriptHost.Log(LogLevel.Info, $"{Name}: {text}");

    protected void LogError(string text) => ScriptHost.Log(LogLevel.Error, $"{Name}: {text}");

    internal bool Stopped => mStop.IsCancellationRequested;
    internal void Stop() => mStop.Cancel();
}

/// <summary>
/// One of the client's scripted windows: what its parts look like, and what of it the script hears. The answer has the number of the
/// event, in the order they were given, and what was asked for with it.
/// </summary>
public sealed class Window(string page)
{
    public const int Pressed = 1, Ok = 9, Cancelled = 10;

    private readonly List<string> mCommands = [];

    public string Page { get; } = page;
    internal ulong Shown { get; set; }
    internal string Commands => string.Join('\x1e', mCommands);

    public Window Set(string part, string property, string value)
    {
        mCommands.Add(string.Join('\x1f', "set", part, property, value));
        return this;
    }

    public Window Set(string part, string property, int value) => Set(part, property, value.ToString(System.Globalization.CultureInfo.InvariantCulture));

    /// <summary>When this happens to a part, "" the window itself; with it come these properties of these parts.</summary>
    public Window On(string part, int what, params (string Part, string Property)[] with)
    {
        mCommands.Add(string.Join('\x1f', [part == "" ? "" : part, .. new[] { what.ToString(System.Globalization.CultureInfo.InvariantCulture) }, .. with.SelectMany(w => new[] { w.Part, w.Property })]).Insert(0, "on\x1f"));
        return this;
    }
}

public sealed record WindowAnswer(int Event, IReadOnlyList<string> Values)
{
    public int Int(int value) => value < Values.Count && double.TryParse(Values[value], System.Globalization.NumberStyles.Float, System.Globalization.CultureInfo.InvariantCulture, out double number) ? (int)number : 0;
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
