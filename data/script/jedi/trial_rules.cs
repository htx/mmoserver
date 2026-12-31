namespace Scripts.Jedi;

/// <summary>Where somebody is in the trials of a padawan: which of the sixteen, how often he has failed, how far he is with this one.</summary>
internal readonly record struct Standing(int Number, int Failed, int Part)
{
    /// <summary>The parts of every trial: he has to look for a shrine; he knows whom to look for; he has taken the task on; he has learnt what he had to; he has what it takes; he has killed whom he shouldn't.</summary>
    public const int Shrine = 0, Told = 1, Works = 2, Knows = 3, Ready = 4, Killed = 5;

    /// <summary>The quest's step before the first trial, when he only knows that he may begin; and after the last.</summary>
    public const int Invited = 1, Rewards = 9000;

    public int Step => Number * 100 + Failed * 10 + Part;
    public static Standing Of(int step) => step is <= Invited or >= Rewards ? default : new(step / 100, step / 10 % 10, step % 10);
    public bool IsOn => Number > 0;
}

/// <summary>What of the trials can be reckoned without a world (docs/JEDI.md).</summary>
internal static class TrialRules
{
    /// <summary>"16 trials in a random order", and the eighth is always the lightsaber (players' guide, 2 December 2004). Whoever fails three times begins anew.</summary>
    public const int All = 16, Saber = 8, Failures = 3;

    /// <summary>
    /// The order of the fifteen others: the same whenever it is asked, and another one each time he begins anew. So nothing has to be kept.
    /// </summary>
    public static int[] Order(ulong player, int time)
    {
        ulong state = player * 31 + (ulong)time;
        int[] order = [.. Enumerable.Range(0, All - 1)];
        for (int i = order.Length - 1; i > 0; i--)
        {
            int other = (int)(Next(ref state) % (ulong)(i + 1));
            (order[i], order[other]) = (order[other], order[i]);
        }
        return order;
    }

    /// <summary>Which of the fifteen the trial with this number is; -1: the lightsaber, or none.</summary>
    public static int At(ulong player, int time, int number) =>
        number is < 1 or > All or Saber ? -1 : Order(player, time)[number < Saber ? number - 1 : number - 2];

    /// <summary>One of so many, always the same for him: his own trainer.</summary>
    public static int Pick(ulong player, int count)
    {
        ulong state = player;
        return (int)(Next(ref state) % (ulong)count);
    }

    // Numbers that look like chance and are the same on every machine.
    private static ulong Next(ref ulong state)
    {
        state += 0x9E3779B97F4A7C15;
        ulong z = (state ^ state >> 30) * 0xBF58476D1CE4E5B9;
        z = (z ^ z >> 27) * 0x94D049BB133111EB;
        return z ^ z >> 31;
    }
}
