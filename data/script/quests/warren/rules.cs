namespace Scripts.Quests.Warren;

/// <summary>Something that is changed for a time and then is again as it was. <paramref name="lasts"/>: how long; all by the zone's clock.</summary>
internal sealed class ForATime(TimeSpan lasts)
{
    private TimeSpan? mUntil;

    public bool IsOn(TimeSpan now) => mUntil > now;

    /// <summary>From now on, for the whole time. False if it was already: then nothing changes.</summary>
    public bool Begin(TimeSpan now)
    {
        if (IsOn(now))
        {
            return false;
        }
        mUntil = now + lasts;
        return true;
    }

    /// <summary>True once, when the time is over.</summary>
    public bool HasEnded(TimeSpan now)
    {
        if (mUntil is not { } until || until > now)
        {
            return false;
        }
        mUntil = null;
        return true;
    }
}

/// <summary>The words that open something in the Warren: "This data disk has some letters etched on the outside casing."</summary>
internal static class Codes
{
    // Letters of the galaxy's alphabet, short enough to be typed.
    private static readonly string[] mLetters = ["aurek", "besh", "cresh", "dorn", "esk", "forn", "grek", "herf", "isk", "jenth", "krill", "leth", "mern", "nern", "osk", "peth", "resh", "senth", "trill", "usk", "vev", "wesk", "xesh", "yirt", "zerek"];

    /// <summary>Three letters, none twice, not the ones it was before.</summary>
    public static string New(Random dice, string before = "")
    {
        string code;
        do
        {
            code = string.Join(' ', dice.GetItems(mLetters, 3).Distinct());
        }
        while (code == before || code.Split(' ').Length != 3);
        return code;
    }

    /// <summary>Whether somebody has said it, whatever else he says: capitals, commas and spaces don't matter.</summary>
    public static bool IsIn(string said, string code) => code != "" && Plain(said).Contains(Plain(code), StringComparison.Ordinal);

    private static string Plain(string text) => string.Concat(text.Where(char.IsLetterOrDigit)).ToLowerInvariant();
}
