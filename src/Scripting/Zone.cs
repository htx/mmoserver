namespace Mmo.Scripting;

internal enum ValueKind
{
    None = 0,
    Integer = 1,
    Number = 2,
    Text = 3
}

/// <summary>What the zone's functions take and give.</summary>
public readonly struct Value
{
    internal ValueKind Kind { get; private init; }

    /// <summary>An id or another whole number.</summary>
    public ulong Integer { get; private init; }
    public double Number { get; private init; }
    public string Text { get => field ?? ""; private init; }

    public bool Yes => Integer != 0;
    public int Int => (int)(long)Integer;

    public static implicit operator Value(ulong value) => new() { Kind = ValueKind.Integer, Integer = value, Number = value };
    public static implicit operator Value(int value) => new() { Kind = ValueKind.Integer, Integer = (ulong)(long)value, Number = value };
    public static implicit operator Value(bool value) => value ? 1 : 0;
    public static implicit operator Value(double value) => new() { Kind = ValueKind.Number, Integer = (ulong)(long)value, Number = value };
    public static implicit operator Value(string value) => new() { Kind = ValueKind.Text, Text = value };

    public override string ToString() => Kind switch
    {
        ValueKind.Integer => ((long)Integer).ToString(),
        ValueKind.Number => Number.ToString(),
        _ => Text
    };
}

/// <summary>
/// The zone's functions, by name (src/ZoneServer/ScriptFunctions.cpp).
/// Scripts have World, Player, Npc... for them.
/// </summary>
public static class Zone
{
    private static readonly Dictionary<string, int> mNumbers = [];

    /// <summary>
    /// For testing scripts without a zone: gets every call instead of it.
    /// What it doesn't know it answers with nothing (default).
    /// </summary>
    public static Func<string, Value[], Value>? Stand { get; set; }

    internal static Value Call(string function, params ReadOnlySpan<Value> values)
    {
        if (Stand is { } stand)
        {
            return stand(function, values.ToArray());
        }
        ScriptHost.CheckThread();
        if (!mNumbers.TryGetValue(function, out int number))
        {
            mNumbers[function] = number = Exports.Find(function);
        }
        return number >= 0 ? Exports.Call(number, values) : throw new NotSupportedException($"The zone has no function {function}");
    }
}
