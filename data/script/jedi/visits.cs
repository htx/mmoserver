using System.Numerics;

namespace Scripts.Jedi;

/// <summary>Somebody comes for a player, wherever he is, and goes again. What he has made goes with him, and with the player.</summary>
internal abstract class Visit(Player player) : PlayerScript(player)
{
    public bool IsOver { get; protected set; }

    /// <summary>The next one comes sooner than after a refusal.</summary>
    public bool WasSoon { get; protected set; }

    protected abstract Task Happen();

    protected override async Task Run()
    {
        try
        {
            await Happen();
        }
        finally
        {
            IsOver = true;
        }
    }

    /// <summary>Beside him in the open, where one can walk to him; null: there is no such place.</summary>
    protected Vector3? Nearby(float nearest, float furthest)
    {
        for (int i = 0; i < 24; i++)
        {
            float angle = Random.Shared.NextSingle() * MathF.Tau, away = nearest + Random.Shared.NextSingle() * (furthest - nearest);
            Vector3 at = Player.WorldPosition + new Vector3(MathF.Sin(angle) * away, 0, MathF.Cos(angle) * away);
            if (World.FreeWay(at, Player.WorldPosition))
            {
                return at with { Y = World.GroundHeight(at.X, at.Z) };
            }
        }
        return null;
    }
}

/// <summary>What the old man says, to whomever he is with.</summary>
internal sealed class OldManTalk : IConversation
{
    public Dictionary<ulong, OldMansVisit> Visits { get; } = [];

    public int Greeting(Player player, Npc npc) => Visits.TryGetValue(npc.Id, out OldMansVisit? visit) && visit.Player.Equals(player) ? visit.IsLast ? 10 : 1 : 8;

    public int Answered(Player player, Npc npc, int answer, int page)
    {
        if (Visits.TryGetValue(npc.Id, out OldMansVisit? visit) && visit.Player.Equals(player) && answer > 300)
        {
            visit.Answer(answer - 300);
        }
        return page;
    }
}

/// <summary>The old man: he asks whether somebody would keep a crystal for him, and at the end whether he would look for Mellichae.</summary>
internal sealed class OldMansVisit(Player player, OldManTalk talk, bool last) : Visit(player)
{
    private const int Accepts = 1, Refuses = 2, Hunts = 3, NotNow = 4;

    private int mAnswer;
    private bool mTalking;

    public bool IsLast => last;
    public void Answer(int answer) => mAnswer = answer;

    protected override async Task Happen()
    {
        if (Nearby(22, 40) is not { } place || await Spawn(People.OldMan, new Place(0, place) { Calm = true, For = Player }) is not { } man)
        {
            WasSoon = true;
            return;
        }
        talk.Visits[man.Id] = this;
        try
        {
            On("conversation_started", _ => { mTalking = true; man.WalkTo(new Place(0, man.WorldPosition)); man.Face(Player); }, man.Id);
            On("conversation_ended", _ => mTalking = false, man.Id);
            for (int i = 0; i < 25 && !mTalking && Vector3.Distance(man.WorldPosition, Player.WorldPosition) > 5; i++)
            {
                Vector3 back = Vector3.Normalize(man.WorldPosition - Player.WorldPosition), at = Player.WorldPosition + back * 3;
                if (i % 3 == 0)
                {
                    man.WalkTo(new Place(0, at with { Y = World.GroundHeight(at.X, at.Z) }), 2.5);
                }
                await Delay(TimeSpan.FromSeconds(1));
            }

            man.Say(new Message(last ? Force.Exit : Force.Intro, last ? "old_man_greeting" : "oldman_greeting") { Target = Player.Name }, Player);

            TimeSpan until = World.Time + Force.Time("visit_stays_seconds", 180);
            while (mAnswer == 0 && (mTalking || World.Time < until) && !Player.IsDead)
            {
                await Delay(TimeSpan.FromSeconds(1));
            }
            for (int i = 0; i < 30 && mTalking; i++)
            {
                await Delay(TimeSpan.FromSeconds(1));               // he reads the last page
            }
            switch (mAnswer)
            {
                case Accepts:
                    await GiveCrystal();
                    break;
                case Hunts:
                    await SendToMellichae();
                    break;
                case NotNow:
                    man.Say(new Message(Force.Exit, "old_man_exit") { Target = Player.Name }, Player);
                    break;
                case Refuses:
                    break;
                default:
                    man.Say(new Message(Force.Exit, "leave"), Player);
                    break;
            }
            await Delay(TimeSpan.FromSeconds(2));
            man.WalkTo(new Place(0, place), 5);
            await Delay(TimeSpan.FromSeconds(4));
            Player.Tell(Force.Say(Force.Intro, "leave"));
        }
        finally
        {
            talk.Visits.Remove(man.Id);
        }
        man.Destroy();
    }

    private async Task GiveCrystal()
    {
        if (!Player.HasRoomFor(1))
        {
            Player.Tell(Force.Say("error_message", "inv_full"));
            WasSoon = true;
            return;
        }
        if (await Force.Way.Start(Player, Force.Hunted))
        {
            await Player.Receive(Force.Family, Things.Crystal);
            Player.Tell(Force.Say(Force.Intro, "force_sensitive"));
            Player.Tell(Force.Say(Force.Intro, "crystal_message"));
        }
    }

    private async Task SendToMellichae()
    {
        if (World.ClearGround(Player.WorldPosition, 500, 1024, true) is { } place && await Force.Last.Advance(Player, Force.Hunts))
        {
            Spot.Keep(Force.Last, Player, place);
            Player.AddWaypoint(Mellichae.Waypoint, place);
        }
        else
        {
            WasSoon = true;
        }
    }
}

/// <summary>The two Sith Shadows who want the crystal. If they kill him they have it, and the old man begins again.</summary>
internal sealed class Ambush(Player player) : Visit(player)
{
    protected override async Task Happen()
    {
        WasSoon = true;                                             // whatever becomes of it, the next ones aren't far
        if (Nearby(30, 45) is not { } place)
        {
            return;
        }
        List<Npc> alive = [];
        bool lost = false;
        On("creature_died", _ => lost = true, Player.Id);
        On("creature_died", e => alive.RemoveAll(n => n.Id == e.Subject));
        for (int i = 0; i < 2; i++)
        {
            Vector3 at = place + new Vector3(i * 3, 0, 0);
            if (await Spawn((ulong)Shadows.Punks[Random.Shared.Next(Shadows.Punks.Length)], new Place(0, at with { Y = World.GroundHeight(at.X, at.Z) })) is { } npc)
            {
                Item disk = npc.Carry(Things.WaypointDisk, Player);
                OnTake(disk, taker => Take(taker));
                alive.Add(npc);
            }
        }
        if (alive.Count == 0)
        {
            return;
        }
        alive[0].Say(new Message(Force.Intro, "military_threaten") { Target = Player.Name });
        foreach (Npc npc in alive)
        {
            npc.Attack(Player);
        }
        TimeSpan until = World.Time + TimeSpan.FromMinutes(10);
        while (alive.Count > 0 && !lost && World.Time < until)
        {
            await Delay(TimeSpan.FromSeconds(1));
            // whoever has run away from them is looked for again another time
            if (alive.Count > 0 && alive.All(n => !n.InCombat && Vector3.Distance(n.WorldPosition, Player.WorldPosition) > 150))
            {
                return;
            }
        }
        if (lost)
        {
            alive.FirstOrDefault()?.Say($"@{Force.Intro}:military_take_crystal");
            await Force.Take(Player, Things.Crystal);
            await Force.Way.Fail(Player);
            WasSoon = false;
            await Delay(TimeSpan.FromSeconds(8));
            return;
        }
        if (alive.Count > 0 || !await Force.Way.Advance(Player, Force.Ambush))
        {
            return;
        }
        // their corpses, and what they have
        for (int i = 0; i < 300 && !mTaken; i++)
        {
            await Delay(TimeSpan.FromSeconds(1));
        }
        await Delay(TimeSpan.FromSeconds(20));                      // for whatever else they have
    }

    private bool mTaken;

    private bool Take(Player taker)
    {
        if (!taker.Equals(Player))
        {
            return false;
        }
        if (!Player.HasRoomFor(1))
        {
            Player.Tell(Force.Say("error_message", "inv_full"));
            return false;
        }
        if (!mTaken)
        {
            mTaken = true;
            _ = Player.Receive(Force.Family, Things.WaypointDisk);
        }
        return true;
    }
}
