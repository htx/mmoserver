using System.Numerics;

namespace Scripts.Quests.Laboratory;

/// <summary>What the answers do (tools/reference/laboratory_talks.py).</summary>
internal static class Say
{
    public const int Map = 301, Sell = 302, Been = 303, Codes = 304, Key = 305, HasCodes = 306, Plans = 307, Data = 308;
}

/// <summary>
/// Who is still himself in the laboratory. Each knows the code of the next door; three have something to give. The files of what they say don't tell where they are:
/// that is from the players' guides and reconstructed.
/// </summary>
internal sealed class Survivors(Visits visits) : Script
{
    // What somebody gets once for each visit (Visits.Give).
    private const int CodesGiven = 1, KeyGiven = 2, DataGiven = 3;
    private static readonly TimeSpan mSilence = TimeSpan.FromMinutes(2);

    private readonly Dictionary<ulong, TimeSpan> mSpoke = [];

    protected override async Task Run()
    {
        Converse(Talks.Madman, new Plain(1, 20));
        Converse(Talks.Security, new Plain(1, 20));
        Converse(Talks.Digger, new Plain(1, 20));
        Converse(Talks.LabOne, new Plain(1, 20));
        Converse(Talks.LabTwo, new Plain(1, 20));
        Converse(Talks.Guilty, new Plain(1, 20));
        Converse(Talks.Engineer, new Engineer(visits));
        Converse(Talks.Assistant, new Assistant(visits));
        Converse(Talks.Scientist, new Scientist());
        Converse(Talks.Dying, new Dying(visits));

        await Person(People.Madman, 2, new(33, 9.8f, -13), 3);
        await Person(People.Security, 5, new(-50, -18, -40), 0);
        await Person(People.Digger, 8, new(-75, -18.5f, -45), 3);
        await Person(People.Engineer, 10, new(-113.2f, -20, -48), 0);
        await Person(People.Assistant, 14, new(-132, -22.1f, -79), 3);
        await Person(People.Guilty, 23, new(-30.4f, -21.8f, -157.4f), -1.5f);
        await Person(People.Scientist, 25, new(-77, -22, -150), 0);
        await Person(People.LabOne, 32, new(-70, -34, -268), 0);
        await Person(People.LabTwo, 35, new(-134, -34, -190), 3);
        await Person(People.Dying, 42, new(10, -24, -341), 0);
        // Others who only stand there and mutter.
        foreach ((int who, int room, Vector3 at) in new[]
        {
            (People.Survivor2, 5, new Vector3(-55, -18, -45)), (People.Survivor1, 10, new(-118, -18, -45)), (People.Survivor2, 22, new(-14, -22, -120)), (People.Survivor2, 32, new(-64, -34, -275)),
            (People.Survivor1, 35, new(-138, -34, -186))
        })
        {
            await Mutters(who, room, at);
        }
    }

    private Task<Npc?> Person(int who, int room, Vector3 at, float facing) => Spawn((ulong)who, new Place(TheLaboratory.Room(room), at) { Calm = true, Facing = facing });

    private async Task Mutters(int who, int room, Vector3 at)
    {
        if (await Person(who, room, at, 0) is not { } npc)
        {
            return;
        }
        On("cell_entered", e =>
        {
            if (npc.IsDead || World.Time < mSpoke.GetValueOrDefault(npc.Id))
            {
                return;
            }
            mSpoke[npc.Id] = World.Time + mSilence;
            npc.Say($"@conversation/biogenic_random:phrase_{Random.Shared.Next(21)}", new Player(e.Source));
        }, TheLaboratory.Room(room));
    }

    /// <summary>Somebody whose answers do nothing; who comes again gets the short version.</summary>
    private sealed class Plain(int first, int again) : IConversation
    {
        private readonly HashSet<ulong> mKnown = [];

        public int Greeting(Player player, Npc npc) => mKnown.Add(player.Id) ? first : again;
    }

    /// <summary>He has the engineer's datapad, one for each visit.</summary>
    private sealed class Assistant(Visits visits) : IConversation
    {
        public int Greeting(Player player, Npc npc) => visits.HasGot(player.Id, KeyGiven) ? 30 : visits.HasGot(player.Id, CodesGiven) || player.Has(TheLaboratory.Family, Things.Datapad) ? 20 : 1;

        public int Answered(Player player, Npc npc, int answer, int page)
        {
            if (answer != Say.Codes || visits.HasGot(player.Id, CodesGiven))
            {
                return 0;
            }
            if (!player.HasRoomFor(1))
            {
                player.Tell("@error_message:inv_full");
                return 0;
            }
            _ = Hand(player, visits, CodesGiven, Things.Datapad);
            return page;
        }
    }

    /// <summary>For the datapad he makes a key for the door to the inner rooms.</summary>
    private sealed class Engineer(Visits visits) : IConversation
    {
        private readonly HashSet<ulong> mAsked = [], mBusy = [];

        public int Greeting(Player player, Npc npc) => player.Has(TheLaboratory.Family, Things.Datapad) ? 20 : visits.HasGot(player.Id, KeyGiven) ? 40 : mAsked.Add(player.Id) ? 1 : 30;

        public int Answered(Player player, Npc npc, int answer, int page)
        {
            if (answer != Say.Key || !player.Has(TheLaboratory.Family, Things.Datapad) || !mBusy.Add(player.Id))
            {
                return 0;
            }
            _ = Swap(player);
            return page;
        }

        // The key takes the datapad's place.
        private async Task Swap(Player player)
        {
            try
            {
                await Carried.TakeOne(player, Things.Datapad);
                visits.Give(player.Id, KeyGiven);
                if (await player.Receive(TheLaboratory.Family, Things.EngineersKey) == null)
                {
                    await player.Receive(TheLaboratory.Family, Things.Datapad);
                    visits.TakeBack(player.Id, KeyGiven);
                }
            }
            finally
            {
                mBusy.Remove(player.Id);
            }
        }
    }

    /// <summary>He gives everybody the plans of a rifle once, and the code of the first laboratory.</summary>
    private sealed class Scientist : IConversation
    {
        public int Greeting(Player player, Npc npc) => !QuestBook.IsReady(player) ? 0 : TheLaboratory.Plans.Of(player) is { TimesDone: > 0 } ? 20 : 1;

        public int Answered(Player player, Npc npc, int answer, int page)
        {
            if (answer != Say.Plans)
            {
                return 0;
            }
            if (!player.HasRoomFor(1))
            {
                player.Tell("@error_message:inv_full");
                return 0;
            }
            _ = Give(player);
            return page;
        }

        private static async Task Give(Player player)
        {
            if (TheLaboratory.Plans.StepOf(player) == 1 || await TheLaboratory.Plans.Start(player))
            {
                await TheLaboratory.Plans.Finish(player);
            }
        }
    }

    /// <summary>What he could save of the data, and the last code. He doesn't get up again.</summary>
    private sealed class Dying(Visits visits) : IConversation
    {
        public int Greeting(Player player, Npc npc) => visits.HasGot(player.Id, DataGiven) ? 20 : 1;

        public int Answered(Player player, Npc npc, int answer, int page)
        {
            if (answer == Say.Data && player.HasRoomFor(1) && !visits.HasGot(player.Id, DataGiven))
            {
                _ = Hand(player, visits, DataGiven, Things.DataDevice);
            }
            return page;
        }
    }

    private static async Task Hand(Player player, Visits visits, int what, int thing)
    {
        if (!visits.Give(player.Id, what))
        {
            return;
        }
        if (await player.Receive(TheLaboratory.Family, thing) == null)
        {
            visits.TakeBack(player.Id, what);
            return;
        }
        player.Tell(new Message("space/space_loot", "looted_item_you") { OtherKey = TheLaboratory.Named(thing) });
    }
}

/// <summary>
/// A miner of the outpost on Yavin IV who has seen the opening in the mountain. He says where it is, and buys what comes from there. What he pays is our own choice.
/// </summary>
internal sealed class OutpostMiner : Script, IConversation
{
    private const string Buys = "geonosian";
    private static readonly Vector3 mPlace = new(-325, 0, 4862);

    protected override async Task Run()
    {
        Converse(Talks.Miner, this);
        await Delay(TimeSpan.FromSeconds(5));
        await Spawn(People.Miner, new Place(0, mPlace with { Y = World.GroundHeight(mPlace.X, mPlace.Z) }) { Calm = true, Facing = 2 });
    }

    private static bool Knows(Player player) => TheLaboratory.Cave.Of(player) is { State: QuestState.Active } or { TimesDone: > 0 };

    public int Greeting(Player player, Npc npc) => !QuestBook.IsReady(player) ? 0 : Knows(player) || npc.Buys(player, Buys) ? 18 : 1;

    public bool Offers(Player player, Npc npc, int answer) => answer != Say.Sell || npc.Buys(player, Buys);

    public int Answered(Player player, Npc npc, int answer, int page)
    {
        switch (answer)
        {
            case Say.Map:
                player.AddWaypoint("A cave in the mountains", TheLaboratory.Entrance with { Y = World.GroundHeight(TheLaboratory.Entrance.X, TheLaboratory.Entrance.Z) }, World.Planet);
                _ = Remember(player);
                break;
            case Say.Sell:
                npc.Buys(player, Buys, opens: true);
                break;
        }
        return page;
    }

    private static async Task Remember(Player player)
    {
        if (TheLaboratory.Cave.StepOf(player) == 1 || await TheLaboratory.Cave.Start(player))
        {
            await TheLaboratory.Cave.Finish(player);
        }
    }
}

/// <summary>Who has heard of the laboratory: a lieutenant in Kaadara for the Empire's people, a woman in Tyrena's hotel for the Rebels'. They only send one to the outpost.</summary>
internal sealed class Herald : Script
{
    private const uint Naboo = 5;
    private const ulong Hotel = 1935818, Bar = Hotel + 5;

    private sealed class Tells(string side) : IConversation
    {
        public int Greeting(Player player, Npc npc) => player.Standing(side) > 0 || player.Side == side ? 1 : 20;
    }

    protected override async Task Run()
    {
        if (World.PlanetId == Naboo)
        {
            Converse(Talks.ImperialHerald, new Tells("imperial"));
            await Delay(TimeSpan.FromSeconds(5));
            Vector3 at = new(5093, 0, 6753);
            await Spawn(People.ImperialHerald, new Place(0, at with { Y = World.GroundHeight(at.X, at.Z) }) { Calm = true, Name = "Lt. Harmon Vintollo" });
            return;
        }
        Converse(Talks.RebelHerald, new Tells("rebel"));
        await Stands(Hotel, 10);
        await Spawn(People.RebelHerald, new Place(Bar, new Vector3(21, 1.3f, 9)) { Calm = true, Name = "Teraeza Furloti", Facing = -MathF.PI / 2 });
    }
}
