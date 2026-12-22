namespace Mmo.Scripting;

/// <summary>
/// Something that happened in the zone (docs/SCRIPTING.md, "Events").
/// </summary>
public sealed class ScriptEvent(string name, ulong subject, ulong source = 0)
{
    private readonly Dictionary<string, object> mFields = [];

    public string Name { get; } = name;

    /// <summary>What it is about: the creature, region, NPC or object.</summary>
    public ulong Subject { get; } = subject;

    /// <summary>Who caused it, usually the player; 0 when unknown.</summary>
    public ulong Source { get; } = source;

    /// <summary>The event's other fields: a double or a string each.</summary>
    public IReadOnlyDictionary<string, object> Fields => mFields;

    /// <summary>A number the event has, 0 if it hasn't.</summary>
    public double Number(string key) => mFields.GetValueOrDefault(key) is double number ? number : 0;

    /// <summary>A text the event has, "" if it hasn't.</summary>
    public string Text(string key) => mFields.GetValueOrDefault(key) as string ?? "";

    public ScriptEvent With(string key, double number)
    {
        mFields[key] = number;
        return this;
    }

    public ScriptEvent With(string key, string text)
    {
        mFields[key] = text;
        return this;
    }
}
