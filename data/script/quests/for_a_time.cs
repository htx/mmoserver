namespace Scripts.Quests;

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
