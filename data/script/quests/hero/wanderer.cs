using System.Numerics;

namespace Scripts.Quests.Hero;

/// <summary>
/// Somebody who is at one place of the planet at a time, for a while, then at another (tables
/// quest_wanderers, quest_wanderer_places). A visit that is over, or goes wrong, is followed by the next.
/// </summary>
internal sealed class Wanderer(string name, IReadOnlyList<Vector3> places, TimeSpan stays, TimeSpan from, TimeSpan to, Func<Vector3, Visit> visit) : Script
{
    // Players who are busy with them can't keep them for longer.
    private static readonly TimeSpan Longest = TimeSpan.FromMinutes(20);

    protected override async Task Run()
    {
        // the first soon after the zone's start
        await Delay(Between(TimeSpan.FromSeconds(10), from < TimeSpan.FromSeconds(60) ? from : TimeSpan.FromSeconds(60)));
        for (Vector3? last = null; ;)
        {
            Vector3[] others = [.. places.Where(p => p != last)];
            Vector3 place = others.Length > 0 ? others[Random.Shared.Next(others.Length)] : places[0];
            last = place;
            place = Even(place);
            Visit now = visit(place);
            Start(now);
            Log($"{name} at {place.X:0} {place.Z:0}");
            for (TimeSpan until = World.Time + stays; !now.IsOver && World.Time < until + (now.IsBusy ? Longest : TimeSpan.Zero);)
            {
                await Delay(TimeSpan.FromSeconds(1));
            }
            End(now);
            await Delay(Between(from, to));
        }
    }

    // Players told where they stood themselves: on the hill beside, or at the edge of a rock. The most
    // even spot around, rather a near one.
    private static Vector3 Even(Vector3 place)
    {
        (Vector3 Spot, float Bad) best = (place, Slope(place));
        for (int i = 0; i < 48; i++)
        {
            float angle = MathF.Tau * i / 8, away = 5 * (1 + i / 8);
            float x = place.X + MathF.Sin(angle) * away, z = place.Z + MathF.Cos(angle) * away;
            Vector3 spot = new(x, World.GroundHeight(x, z), z);
            if (Slope(spot) + away / 100 is var bad && bad < best.Bad)
            {
                best = (spot, bad);
            }
        }
        return best.Spot;
    }

    private static float Slope(Vector3 spot)
    {
        float most = 0;
        for (int i = 0; i < 8; i++)
        {
            float angle = MathF.Tau * i / 8;
            most = MathF.Max(most, MathF.Abs(World.GroundHeight(spot.X + MathF.Sin(angle) * 4, spot.Z + MathF.Cos(angle) * 4) - spot.Y) / 4);
        }
        return most;
    }

    private static TimeSpan Between(TimeSpan least, TimeSpan most) => least + (most - least) * Random.Shared.NextDouble();
}

/// <summary>Who is there, and what they do, for one visit. What it has made goes when it is over.</summary>
internal abstract class Visit(Vector3 place) : Script
{
    private readonly HashSet<ulong> mTalking = [];

    protected Vector3 Place => place;
    public bool IsOver { get; protected set; }

    /// <summary>Somebody is speaking to one of them, or fighting: they don't leave now.</summary>
    public virtual bool IsBusy => mTalking.Count > 0;

    protected abstract Task Happen();

    protected override async Task Run()
    {
        try
        {
            await Happen();
        }
        catch when (!Stopping.IsCancellationRequested)
        {
            IsOver = true;
            throw;
        }
    }

    /// <summary>One of those who are there; null if the zone couldn't make him.</summary>
    protected async Task<Npc?> Appear(int template, Vector3 at, bool calm = true, string name = "", float? facing = null)
    {
        Npc? npc = await Spawn((ulong)template, new Place(0, at with { Y = World.GroundHeight(at.X, at.Z) })
        {
            Calm = calm, Name = name, Facing = facing ?? Random.Shared.NextSingle() * MathF.Tau
        });
        if (npc != null)
        {
            On("conversation_started", e => { mTalking.Add(e.Source); npc.PartWays(); }, npc.Id);
            On("conversation_ended", e => mTalking.Remove(e.Source), npc.Id);
        }
        return npc;
    }

    /// <summary>Until nobody speaks to them any more, but not longer than this.</summary>
    protected async Task TalkIsOver(TimeSpan atMost)
    {
        TimeSpan until = World.Time + atMost;
        do
        {
            await Delay(TimeSpan.FromSeconds(1));
        }
        while (mTalking.Count > 0 && World.Time < until);
    }

    /// <summary>A place this far away, or nearer, that one can walk to; where he stands if there is none.</summary>
    protected static Vector3 Nearby(Vector3 from, float nearest, float furthest)
    {
        for (int i = 0; i < 12; i++)
        {
            float angle = Random.Shared.NextSingle() * MathF.Tau, distance = nearest + Random.Shared.NextSingle() * (furthest - nearest);
            Vector3 to = from + new Vector3(MathF.Sin(angle) * distance, 0, MathF.Cos(angle) * distance);
            if (World.FreeWay(from, to))
            {
                return to with { Y = World.GroundHeight(to.X, to.Z) };
            }
        }
        return from;
    }
}
