using System.Numerics;

namespace Scripts.Quests.Chance;

/// <summary>
/// Now and then somebody who travels alone meets a Twi'lek who is being hunted for a disk (docs/CHANCE.md). She presses it into his hand; the troopers who are after her are not far.
/// </summary>
[Script]
internal sealed class Meetings : Script
{
    // Nobody meets her twice in a day, as long as the zone runs.
    private static readonly TimeSpan mAgain = TimeSpan.FromDays(1);
    // How far off a town is.
    private const float OutOfTown = 150;
    private const float Nearest = 50, Furthest = 100;

    private readonly Dictionary<ulong, TimeSpan> mMet = [];
    private Hunted? mNow;

    protected override async Task Run()
    {
        if (await Db.Query($"SELECT minutes FROM {Db.Table("chance_meetings")} WHERE name = 'disk' AND planet_id = {World.PlanetId} AND minutes > 0") is not [Row row, ..])
        {
            return;
        }
        while (true)
        {
            // half to one and a half times as long
            await Delay(TimeSpan.FromMinutes(row.Number(0) * (.5 + Random.Shared.NextDouble())));
            Player[] travellers = [.. World.Players.Where(p => p.IsReady && !p.IsDead && !p.InCombat && p.Parent == 0 && !(mMet.TryGetValue(p.Id, out TimeSpan met) && World.Time - met < mAgain) && !p.IsInTown(OutOfTown))];
            if (travellers.Length == 0 || mNow is { IsOver: false })
            {
                continue;
            }
            Player traveller = travellers[Random.Shared.Next(travellers.Length)];
            if (Beside(traveller.WorldPosition) is { } place)
            {
                mMet[traveller.Id] = World.Time;
                Start(mNow = new Hunted(traveller, place));
            }
        }
    }

    // Where one can walk to from him; there may well be a lair next to it.
    private static Vector3? Beside(Vector3 from)
    {
        for (int tries = 0; tries < 30; ++tries)
        {
            float way = Random.Shared.NextSingle() * MathF.Tau, far = Nearest + Random.Shared.NextSingle() * (Furthest - Nearest);
            Vector3 place = from + new Vector3(MathF.Sin(way) * far, 0, MathF.Cos(way) * far);
            if (World.FreeWay(from, place))
            {
                return place with { Y = World.GroundHeight(place.X, place.Z) };
            }
        }
        return null;
    }
}

/// <summary>The Twi'lek, and those who are after her.</summary>
internal sealed class Hunted(Player traveller, Vector3 place) : Script, IConversation
{
    private const string Texts = "@poi/mysteriousdisk/basic:";
    private const int Greets = 1, Give = 301, TheyCome = 2;
    private const float Near = 25, Around = 80;
    private const int Troopers = 3;
    private static readonly TimeSpan mCalls = TimeSpan.FromSeconds(10), mWaits = TimeSpan.FromMinutes(3), mLooks = TimeSpan.FromSeconds(4), mStays = TimeSpan.FromMinutes(2);

    private Player? mHolder;
    private bool mGiven;

    public bool IsOver { get; private set; }

    protected override async Task Run()
    {
        try
        {
            await Hunt();
        }
        finally
        {
            IsOver = true;
        }
    }

    private async Task Hunt()
    {
        if (await Spawn(People.Twilek, new Place(0, place) { Calm = true, Facing = Towards(place, traveller.WorldPosition) }) is not { } twilek)
        {
            return;
        }
        Converse(People.Talk, this);
        On("conversation_ended", _ => mGiven |= mHolder != null, twilek.Id);
        string[] calls = ["m_helpme", "m_pleasehelpme", "m_desperatehelpme"];
        TimeSpan until = World.Time + mWaits;
        for (int call = 0; World.Time < until && !mGiven; ++call)
        {
            twilek.Shout(Texts + calls[call % calls.Length]);
            for (TimeSpan next = World.Time + mCalls; World.Time < next && !mGiven;)
            {
                await Delay(TimeSpan.FromSeconds(1));
            }
        }
        // Too late for her, whether anybody has listened or not.
        await Delay(TimeSpan.FromSeconds(2));
        List<Npc> troopers = [];
        float from = Random.Shared.NextSingle() * MathF.Tau;
        for (int i = 0; i < Troopers; ++i)
        {
            Vector3 at = place + new Vector3(MathF.Sin(from + i * .15f) * Near, 0, MathF.Cos(from + i * .15f) * Near);
            if (await Spawn(People.Trooper, new Place(0, at with { Y = World.GroundHeight(at.X, at.Z) }) { Facing = Towards(at, place) }) is { } trooper)
            {
                troopers.Add(trooper);
            }
        }
        if (troopers.Count == 0)
        {
            return;
        }
        troopers[0].Shout(Texts + "a_theresheis");
        twilek.BeCalm(false);
        foreach (Npc trooper in troopers)
        {
            trooper.Attack(twilek);
        }
        await Delay(mLooks);
        twilek.Kill();
        await Delay(mLooks);
        if (troopers.FirstOrDefault(t => !t.IsDead) is { } one)
        {
            one.Shout(Texts + "a_lookingfordisk");
            await Delay(mLooks);
            bool has = mHolder is { } holder && holder.IsReady && !holder.IsDead && Vector3.Distance(holder.WorldPosition, place) < Around && holder.Has(9, People.Disk);
            one.Shout(Texts + (has ? "a_hasdisk" : "a_nodisk"));
            foreach (Npc trooper in troopers.Where(t => has && !t.IsDead))
            {
                trooper.Attack(mHolder!);
            }
        }
        // They go when nobody fights them any more.
        for (TimeSpan end = World.Time + mStays; World.Time < end;)
        {
            await Delay(TimeSpan.FromSeconds(5));
            if (troopers.Any(t => !t.IsDead && t.InCombat))
            {
                end = World.Time + mStays;
            }
        }
    }

    private static float Towards(Vector3 from, Vector3 to) => MathF.Atan2(to.X - from.X, to.Z - from.Z);

    public int Greeting(Player player, Npc npc) => mHolder == null ? Greets : 0;

    public int Answered(Player player, Npc npc, int answer, int page)
    {
        if (answer != Give || mHolder != null)
        {
            return 0;
        }
        mHolder = player;
        _ = Hand(player);
        return TheyCome;
    }

    private async Task Hand(Player player)
    {
        if (!player.HasRoomFor(1))
        {
            player.Tell("@error_message:inv_full");
        }
        else if (await player.Receive(9, People.Disk) != null)
        {
            player.Tell(Texts + "systemmessage");
        }
        await Delay(TimeSpan.FromSeconds(4));
        mGiven = true;
    }
}
