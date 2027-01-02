using System.Globalization;
using System.Numerics;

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

    /// <summary>
    /// Whether it is dark outside. The client shows day and night by the zone's clock and by how long a day of the planet is (in its terrain); night is the last part of it.
    /// </summary>
    public static bool IsNight(TimeSpan day) => (double)Zone.Call("server_time").Integer % day.TotalSeconds >= day.TotalSeconds * Sunset;

    private const double Sunset = .7;

    /// <summary>Who is in the zone.</summary>
    public static IReadOnlyList<Player> Players =>
        [.. Zone.Call("players").Text.Split(' ', StringSplitOptions.RemoveEmptyEntries).Select(id => new Player(ulong.Parse(id)))];

    /// <summary>The weather everywhere on the planet, and the way the clouds go.</summary>
    public static void SetWeather(Weather weather, float cloudX, float cloudY, float cloudZ) =>
        Zone.Call("weather", (int)weather, cloudX, cloudY, cloudZ);

    /// <summary>
    /// A place in the open some way off where nothing stands and nobody lives, on dry and even
    /// ground; null if there is none. Beside towns: also where nobody may build because of a town.
    /// </summary>
    public static Vector3? ClearGround(Vector3 around, float nearest, float furthest, bool besideTowns = false) =>
        Zone.Call("clear_ground", around.X, around.Z, nearest, furthest, besideTowns).Text.Split(' ') is [var x, var y, var z]
            ? new Vector3(Number(x), Number(y), Number(z)) : null;

    /// <summary>No creatures' lairs come near this place, until it is said that they may again.</summary>
    public static void KeepClear(Vector3 place, bool clear = true) => Zone.Call("keep_clear", place.X, place.Z, clear);

    /// <summary>Whether one can walk straight from here to there in the open: no wall, no water, not steep.</summary>
    public static bool FreeWay(Vector3 from, Vector3 to) => Zone.Call("free_way", from.X, from.Z, to.X, to.Z).Yes;

    public static float GroundHeight(float x, float z) => (float)Zone.Call("ground_height", x, z).Number;

    private static float Number(string text) => float.Parse(text, CultureInfo.InvariantCulture);

    /// <summary>A system message to every player in the zone.</summary>
    public static void SystemMessage(string text) => Zone.Call("tell_all", text);
}
