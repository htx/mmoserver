using System.Numerics;

namespace Scripts.Quests.Warren;

/// <summary>What the answers do (tools/reference/warren_talks.py).</summary>
internal static class Say
{
    public const int Key = 301, Letter = 302, Password = 303, Evidence = 304;
}

/// <summary>He got out, wanders about near the entrance and hands the pass key to everybody who asks where that place is.</summary>
internal sealed class Escapee : Script, IConversation
{
    // "generally within 300 meters of the entrance"
    private const float Nearest = 80, Furthest = 250;
    private static readonly TimeSpan mStays = TimeSpan.FromHours(1);

    protected override async Task Run()
    {
        Converse(Talks.Escapee, this);
        while (true)
        {
            if (World.ClearGround(TheWarren.Entrance, Nearest, Furthest) is not { } place
                || await Spawn(People.Escapee, new Place(0, place) { Calm = true, Name = TheWarren.Text("name_ovitt") }) is not { } he)
            {
                await Delay(TimeSpan.FromSeconds(30));
                continue;
            }
            World.KeepClear(place);
            await WaitEvent("creature_died", he.Id, mStays);
            World.KeepClear(place, false);
            he.Destroy();
        }
    }

    public int Greeting(Player player, Npc npc) => player.Has(TheWarren.Family, Things.Passkey) ? 9 : 1;

    public int Answered(Player player, Npc npc, int answer, int page)
    {
        if (answer != Say.Key || player.Has(TheWarren.Family, Things.Passkey))
        {
            return 0;
        }
        if (!player.HasRoomFor(1))
        {
            player.Tell("@error_message:inv_full");
            return 0;
        }
        player.Give(TheWarren.Family, Things.Passkey);
        player.AddWaypoint(TheWarren.Text("waypoint_name"), TheWarren.Entrance, World.Planet);
        return page;
    }
}

/// <summary>Those in the Warren with something to say: Mirla, the worker, the researcher, the dying loyalist, the guard, Doctor Knag; and Teraud.</summary>
internal sealed class Inmates(Machines machines) : Script
{
    private static readonly TimeSpan mAgain = TimeSpan.FromMinutes(10), mSilence = TimeSpan.FromMinutes(1);

    // "There's another one of Teraud's people... kill him!"; another line has "her"
    private const string Greeting = "trooper_greeting_m";

    private readonly Dictionary<ulong, TimeSpan> mSpoke = [];
    private Npc? mGuard;

    protected override async Task Run()
    {
        Converse(Talks.Mirla, new Mirla(machines));
        Converse(Talks.Worker, new Plain(_ => 1));
        Converse(Talks.Loyalist, new Plain(_ => 1));
        Converse(Talks.Researcher, new Plain(player => machines.IsReactorOff ? 4 : player.Has(TheWarren.Family, Things.Rod1) && player.Has(TheWarren.Family, Things.Rod2) ? 3 : 1));

        await Person(People.Mirla, 54, new(-54.5f, -76, -39), "name_mirla", 0);
        await Person(People.Worker, 7, new(-28, -20, -47), "name_phy", 1.5f);
        await Person(People.Loyalist, 12, new(-45, -18.6f, -78), "name_dirk", 2);
        await Person(People.Researcher, 43, new(20, -54, -118), "name_manx", -1.5f);
        // Workers who tell what has happened when somebody comes in.
        await Barks(People.Talker1, 11, new(-36, -20, -63), "worker_bark2");
        await Barks(People.Talker2, 29, new(-58, -28, -101), "worker_bark1");
        await Barks(People.Talker1, 41, new(-45, -52, -92), "worker_bark4");
        await Barks(People.Talker2, 55, new(-56, -52, 23.5f), "worker_bark3");

        machines.CellOpened = player => mGuard?.Attack(player);
        _ = Guards();
        _ = Comes(People.Knag, 67, new(86, -68, 70), "name_knag", "knag_greeting", "knag_attacks", "knag_wins");
        _ = Comes(People.Sentry, 69, new(-9, -52, -80), "", "", Greeting, "");
        await Comes(People.Teraud, 87, new(120, -52, 40), "", "", "", "");
    }

    private Task<Npc?> Person(int who, int room, Vector3 at, string name, float facing) =>
        Spawn((ulong)who, new Place(TheWarren.Room(room), at) { Calm = true, Name = TheWarren.Text(name), Facing = facing });

    private async Task Barks(int who, int room, Vector3 at, string line)
    {
        if (await Spawn((ulong)who, new Place(TheWarren.Room(room), at) { Calm = true }) is { } worker)
        {
            On("cell_entered", e => Speak(worker, line, new Player(e.Source)), TheWarren.Room(room));
        }
    }

    private void Speak(Npc npc, string line, Player? to = null)
    {
        if (line == "" || npc.IsDead || World.Time < mSpoke.GetValueOrDefault(npc.Id))
        {
            return;
        }
        mSpoke[npc.Id] = World.Time + mSilence;
        npc.Say("@theme_park/warren/warren:" + line, to);
    }

    // He warns whoever comes, and shoots when the cell is opened or he is shot at.
    private async Task Guards()
    {
        ulong room = TheWarren.Room(46);
        On("cell_entered", e =>
        {
            if (mGuard is { InCombat: false } guard && !machines.IsCellOpen)
            {
                Speak(guard, "guard_warning");
            }
        }, room);
        while (true)
        {
            mGuard = await Spawn(People.Jerrd, new Place(room, new Vector3(26, -50, -151.5f)) { Name = TheWarren.Text("name_jerrd"), Facing = -MathF.PI / 2 });
            await Dies(mGuard);
        }
    }

    // One of a kind, who fights: what he says when somebody comes in, when he begins and when he has won.
    private async Task Comes(int who, int room, Vector3 at, string name, string greets, string fights, string wins)
    {
        Npc? now = null;
        On("cell_entered", e =>
        {
            if (now is { InCombat: false } npc)
            {
                Speak(npc, greets);
            }
        }, TheWarren.Room(room));
        On("creature_died", e =>
        {
            if (now != null && wins != "" && e.Number("is_player") != 0 && e.Source == now.Id)
            {
                now.Say("@theme_park/warren/warren:" + wins);
            }
        });
        while (true)
        {
            now = await Spawn((ulong)who, new Place(TheWarren.Room(room), at) { Name = name != "" ? TheWarren.Text(name) : "" });
            bool fought = false;
            while (now is { IsDead: false, Exists: true })
            {
                await WaitEvent("creature_died", now.Id, TimeSpan.FromSeconds(2));
                if (!fought && fights != "" && now.InCombat)
                {
                    now.Say("@theme_park/warren/warren:" + (fights == Greeting && new Player(now.Target).IsFemale ? "trooper_greeting_f" : fights));
                }
                fought = now.InCombat;
            }
            now = null;
            await Delay(mAgain);
        }
    }

    private async Task Dies(Npc? npc)
    {
        while (npc is { IsDead: false, Exists: true })
        {
            await WaitEvent("creature_died", npc.Id, TimeSpan.FromSeconds(30));
        }
        await Delay(mAgain);
    }

    /// <summary>Somebody whose answers do nothing.</summary>
    private sealed class Plain(Func<Player, int> begins) : IConversation
    {
        public int Greeting(Player player, Npc npc) => begins(player);
    }
}

/// <summary>The widow: she gets the letter, and knows the word that opens the Inquisitor's cell.</summary>
internal sealed class Mirla(Machines machines) : IConversation
{
    private static bool HasDelivered(Player player) => TheWarren.Compassion.Of(player) is { TimesDone: > 0 };

    public int Greeting(Player player, Npc npc) => !QuestBook.IsReady(player) ? 0
        : !HasDelivered(player) ? 1
        : TheWarren.Hero.Of(player) is { TimesDone: > 0 } ? 8
        : player.Has(TheWarren.Family, Things.InquisitorsDisk) ? 7 : 5;

    public bool Offers(Player player, Npc npc, int answer) => answer != Say.Letter || player.Has(TheWarren.Family, Things.Letter);

    public int Answered(Player player, Npc npc, int answer, int page)
    {
        switch (answer)
        {
            case Say.Letter when !HasDelivered(player):
                _ = Deliver(player);
                return page;
            case Say.Password:
                player.FillTalk(other: machines.CellCode);
                player.Tell(new Message(TheWarren.Messages, "mirla_password") { Other = machines.CellCode });
                return page;
            default:
                return 0;
        }
    }

    private static async Task Deliver(Player player)
    {
        if ((TheWarren.Compassion.StepOf(player) == 1 || await TheWarren.Compassion.Start(player)) && await TheWarren.Compassion.Finish(player))
        {
            await Carried.TakeOne(player, Things.Letter);
        }
    }
}

/// <summary>Captain Heff in Theed's palace: he wants all four disks, and takes them from whoever has them, wherever they come from.</summary>
internal sealed class Captain : Script, IConversation
{
    private const ulong Palace = 1688849, Hall = 1688852;
    private static readonly Vector3 mPlace = new(8, 12, 82);
    private static readonly int[] mProof = [Things.Evidence1, Things.Evidence2, Things.Evidence3, Things.Evidence4];

    protected override async Task Run()
    {
        Converse(Talks.Heff, this);
        await Stands(Palace, 3);
        await Spawn(People.Heff, new Place(Hall, mPlace) { Calm = true, Name = TheWarren.Text("name_heff"), Facing = MathF.PI });
    }

    private static bool Has(Player player, int disk) => player.Has(TheWarren.Family, disk);

    public int Greeting(Player player, Npc npc) => !QuestBook.IsReady(player) ? 0 : TheWarren.Hero.Of(player) is { TimesDone: > 0 } ? 4 : mProof.Any(d => Has(player, d)) ? 1 : 3;

    public int Answered(Player player, Npc npc, int answer, int page)
    {
        if (answer != Say.Evidence || !mProof.All(d => Has(player, d)))
        {
            return 3;                                                   // a part of it isn't enough
        }
        _ = Report(player);
        return page;
    }

    private static async Task Report(Player player)
    {
        if ((TheWarren.Hero.StepOf(player) == 1 || await TheWarren.Hero.Start(player)) && await TheWarren.Hero.Finish(player))
        {
            await Carried.TakeOne(player, [.. mProof, Things.InquisitorsDisk, Things.EncryptionKey]);
        }
    }
}
