using System.Numerics;

namespace Scripts.Quests.Journal;

/// <summary>Those who attack one player somewhere on his way. They go when they have lost him.</summary>
internal sealed class Attackers : Script
{
    // They give up when he is so far away, or after so long: our own choice.
    private const float Lost = 120;
    private static readonly TimeSpan mGiveUp = TimeSpan.FromMinutes(5), mLook = TimeSpan.FromSeconds(1);

    private readonly HashSet<ulong> mBusy = [];

    public bool Has(Player player) => mBusy.Contains(player.Id);

    protected override Task Run() => Task.CompletedTask;

    /// <summary>So many of a kind, near him. True: he has killed them all. One fight at a time.</summary>
    public async Task<bool> Attack(Player player, ulong kind, int number, float nearest, float furthest)
    {
        if (!mBusy.Add(player.Id))
        {
            return false;
        }
        List<Npc> there = [];
        try
        {
            Vector3 at = player.WorldPosition;
            double first = Random.Shared.NextDouble() * Math.Tau;
            List<Task<Npc?>> coming = [];
            for (int i = 0; i < number; i++)
            {
                double angle = first + Math.Tau * i / number, away = nearest + Random.Shared.NextDouble() * (furthest - nearest);
                float x = at.X + (float)(Math.Cos(angle) * away), z = at.Z + (float)(Math.Sin(angle) * away);
                coming.Add(Spawn(kind, new Place(0, new Vector3(x, World.GroundHeight(x, z), z))));
            }
            // all at once, not one after the other
            foreach (Task<Npc?> one in coming)
            {
                if (await one is { } npc)
                {
                    there.Add(npc);
                    npc.Attack(player);
                }
            }
            TimeSpan end = World.Time + mGiveUp;
            while (true)
            {
                Npc[] left = [.. there.Where(n => n.Exists && !n.IsDead)];
                if (left.Length == 0)
                {
                    break;
                }
                if (World.Time > end || !player.Exists || !player.IsConnected || player.IsDead || left.All(n => n.DistanceTo(player) > Lost))
                {
                    return false;
                }
                await Delay(mLook);
            }
            return there.Count > 0;
        }
        finally
        {
            foreach (Npc one in there.Where(n => n.Exists && !n.IsDead))
            {
                one.Destroy();
            }
            mBusy.Remove(player.Id);
        }
    }
}
