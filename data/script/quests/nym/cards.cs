namespace Scripts.Quests.Nym;

internal enum Card
{
    ThermalDetonator,
    Sarlacc,
    BountyHunter
}

/// <summary>Desert Draw, the informant's game: each picks one of three cards.</summary>
internal static class DesertDraw
{
    /// <summary>"Bounty Hunter beats a Thermal Detonator. Thermal Detonator beats a Sarlacc, and Sarlacc beats the Bounty Hunter."</summary>
    public static Card Beaten(Card by) => by switch
    {
        Card.BountyHunter => Card.ThermalDetonator,
        Card.ThermalDetonator => Card.Sarlacc,
        _ => Card.BountyHunter
    };

    /// <summary>1: mine wins, -1: his does, 0: the same card.</summary>
    public static int Result(Card mine, Card his) => mine == his ? 0 : Beaten(mine) == his ? 1 : -1;
}
