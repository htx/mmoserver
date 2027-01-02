namespace Scripts.Quests.LifeDay;

// Written by tools/reference/life_day_sql.py --names: edit that, not this.

/// <summary>Who celebrates (non_persistent_npcs).</summary>
internal static class People
{
    public const int Red = 25881,
        Elder = 25882,
        Renewal = 25883,
        Remembrance = 25884,
        Origins = 25885;
}

/// <summary>What they say (conversations); a hundred pages further on it is translated.</summary>
internal static class Talks
{
    public const int Red = 3191,
        Elder = 3192,
        Renewal = 3193,
        Remembrance = 3194,
        Origins = 3195;
}

/// <summary>What the answers do.</summary>
internal static class Say
{
    public const int Goes = 301,
        WayAgain = 302,
        ToldByElder = 303,
        Heard = 304,
        Robe = 305,
        Gift = 306,
        WhatGifts = 307;
}

/// <summary>What they give (item_types).</summary>
internal static class Gifts
{
    public const int Orb = 10201,
        Kashyyyk = 10202,
        Matriarch = 10203,
        Patriarch = 10204,
        Robe = 725,
        RobeMale = 510,
        RobeFemale = 914;
}

