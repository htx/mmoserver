namespace Mmo.Scripting;

public enum Weather
{
    Clear = 0,
    Light = 1,
    Medium = 2,
    Heavy = 3,
    Severe = 4,
    Extreme = 5
}

/// <summary>The zone the script runs in.</summary>
public static class World
{
    /// <summary>The planet's name, as in the server's settings: "tatooine".</summary>
    public static string Planet { get; internal set; } = "";

    public static uint PlanetId { get; internal set; }

    /// <summary>The time scripts wait by. It only goes on with the zone's ticks.</summary>
    public static TimeSpan Time => TimeSpan.FromMilliseconds(ScriptHost.Now);

    /// <summary>Who is in the zone.</summary>
    public static IReadOnlyList<Player> Players =>
        [.. Zone.Call("players").Text.Split(' ', StringSplitOptions.RemoveEmptyEntries).Select(id => new Player(ulong.Parse(id)))];

    /// <summary>The weather everywhere on the planet, and the way the clouds go.</summary>
    public static void SetWeather(Weather weather, float cloudX, float cloudY, float cloudZ) =>
        Zone.Call("weather", (int)weather, cloudX, cloudY, cloudZ);

    /// <summary>A system message to every player in the zone.</summary>
    public static void SystemMessage(string text) => Zone.Call("tell_all", text);
}
