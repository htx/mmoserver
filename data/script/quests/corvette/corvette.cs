using System.Numerics;

namespace Scripts.Quests.Corvette;

/// <summary>
/// The Corellian Corvette (docs/CORVETTE.md): nine jobs, three for each side, aboard a ship that every group has for itself (docs/DUNGEONS.md). givers.cs has those who
/// give them and where their papers are, pilots.cs the way there, ship.cs what happens aboard.
/// </summary>
[Script]
internal sealed class TheCorvette : Script
{
    public const string Texts = "dungeon/corvette", Travel = "dungeon/space_dungeon";
    public const uint ShipsWorld = 31;
    /// <summary>"room for 10 or less"; "Be sure to finish and escape in less than an hour" (the pilots).</summary>
    public const int MostGuests = 10;
    public static readonly TimeSpan Time = TimeSpan.FromHours(1);

    private readonly Dictionary<ulong, Ship> mShips = [];

    public static string Text(string key) => $"@{Texts}:{key}";

    public static bool IsAt(Player player, WorldObject thing, float reach = 6) =>
        !player.IsDead && !player.IsIncapacitated && player.Parent == thing.Parent && player.DistanceTo(thing) <= reach;

    protected override Task Run()
    {
        if (World.PlanetId != ShipsWorld)
        {
            Start(new Searching());
            Start(new Givers());
            Start(new Pilots());
            return Task.CompletedTask;
        }
        // Who is a prisoner speaks on every ship with the same talk: here it is found out on which.
        foreach (int talk in Prisoners.Talks)
        {
            Converse(talk, new Prisoners(npc => mShips.GetValueOrDefault(npc.Building)));
        }
        On("dungeon_begins", e =>
        {
            if (Mission.Find($"corvette_{e.Text("purpose")}") is { } mission && e.Text("dungeon") == mission.Dungeon && !mShips.ContainsKey(e.Subject))
            {
                Ship ship = new(new DungeonVisit((uint)e.Number("run"), mission.Dungeon, e.Subject, e.Text("purpose"), ulong.Parse(e.Text("leader"))), mission, TimeSpan.FromSeconds(e.Number("seconds")));
                mShips[e.Subject] = ship;
                Start(ship);
            }
        });
        On("dungeon_ends", e =>
        {
            if (mShips.Remove(e.Subject, out Ship? ship))
            {
                End(ship);
            }
        });
        return Task.CompletedTask;
    }
}
