using System.Numerics;

namespace Scripts.Quests.Bestine;

/// <summary>
/// What the winner of an election brings with him (docs/BESTINE.md, "What the winner changes"). Visalis: more troopers, and the hunt for the Tuskens' Executioner. Trenwell: a merchant
/// for the stones that the Tuskens' leaders carry, and the wreck of the Red-Sin Valon with a disk that he would rather not have found.
/// </summary>
internal sealed class Office(Elections elections) : Script
{
    /// <summary>Trenwell's only words to somebody who has sold him to the Hutts.</summary>
    internal const int GetOut = 80;

    private const string Wreck = "The wreck near Bestine", Friend = "Sean Trenwell's contact", Full = "@error_message:inv_full";
    private const ulong Fort = 1189173, Pool = 1189178, BrokenTerminal = 3195507;

    private static readonly Vector3 mWreck = new(-787.9f, 11, -3942), mFriend = new(-1448.2f, 10, -3765.6f), mHistorian = new(-791, 0, -3938.5f);
    private readonly HashSet<ulong> mWaiting = [], mKnown = [], mTrading = [];       // for a reward without room for it; to the historian; to the merchant, right now
    private readonly HashSet<ulong> mCustomers = [];
    private readonly Dictionary<ulong, Errand> mErrands = [];
    private Side mThere;
    private Script? mCompany;

    protected override async Task Run()
    {
        foreach (Row row in await Db.Query($"SELECT character_id, hunt, search, sold_in FROM {Db.Table("bestine_errands")}"))
        {
            mErrands[row.Id(0)] = new Errand((Hunt)row.Int(1), (Search)row.Int(2), row.Int(3));
        }
        Converse(Voices.Historian, new HistorianTalk(this));
        Converse(Voices.Contact, new ContactTalk(this));
        Converse(Voices.Informant, new InformantTalk(this));
        Converse(Voices.Merchant, new MerchantTalk(this));
        WorldObject terminal = Put("object/tangible/terminal/shared_terminal_bestine_quests_03.iff", ("terminal_name", "terminal_bestine_03"), new Place(0, new Vector3(-787.94f, 10.95f, -3941.98f)),
            "@city/bestine/terminal_items:download", known: BrokenTerminal);
        OnUse(terminal, SearchWreck);
        Vector3 pod = mWreck - mHistorian;
        Start(new Post(Folk.Historian, new Place(0, mHistorian with { Y = World.GroundHeight(mHistorian.X, mHistorian.Z) }) { Calm = true, Name = "a historian", Facing = MathF.Atan2(pod.X, pod.Z) }, TimeSpan.FromMinutes(1)));
        Tuskens();
        while (true)
        {
            Settle();
            await Delay(TimeSpan.FromSeconds(2));
        }
    }

    // The far end of the pool below Fort Tusken: "around the pool in the cave" (players' guide). Which of them stands where is our own choice.
    private void Tuskens()
    {
        TimeSpan again = elections.Seconds("tusken_seconds", 6 * 3600);
        Start(new Post(Folk.Executioner, new Place(Pool, new Vector3(10.5f, 8.3f, -43)), again, Head));
        Start(new Post(Folk.WitchDoctor, new Place(Pool, new Vector3(4.5f, 8.2f, -40.5f)), again));
        Start(new Post(Folk.Observer, new Place(Pool, new Vector3(10, 8.3f, -38)), again));
        Start(new Post(Folk.Observer, new Place(Pool, new Vector3(2.5f, 8.4f, -24)), again));
    }

    // Whoever comes into office brings his own.
    private void Settle()
    {
        if (elections.InOffice == mThere)
        {
            return;
        }
        if (mCompany != null)
        {
            End(mCompany);
        }
        mThere = elections.InOffice;
        mCompany = mThere switch
        {
            Side.Visalis => new Garrison(elections.Seconds("trooper_seconds", 300)),
            Side.Trenwell => new Stall(elections.Seconds("merchant_here_seconds", 1800), elections.Seconds("merchant_gone_seconds", 1800)),
            _ => null
        };
        if (mCompany != null)
        {
            Start(mCompany);
        }
    }

    //=========================
    // how far everybody is
    //=========================

    private Errand Of(Player player) => mErrands.GetValueOrDefault(player.Id) ?? new Errand();

    private void Keep(Player player, Errand errand)
    {
        mErrands[player.Id] = errand;
        Db.Execute($"""
            INSERT INTO {Db.Table("bestine_errands")} (character_id, hunt, search, sold_in) VALUES ({player.Id}, {(int)errand.Hunt}, {(int)errand.Search}, {errand.SoldIn})
              ON DUPLICATE KEY UPDATE hunt = {(int)errand.Hunt}, search = {(int)errand.Search}, sold_in = {errand.SoldIn}
            """);
    }

    private static bool Has(Player player, int thing) => player.Has(9, thing);

    private static bool HasDisk(Player player) => Has(player, Find.HistoryDisk);

    /// <summary>Whether he doesn't want to see him any more, until the next election is over.</summary>
    internal bool IsShutTo(Player player, Side side) => side == Side.Trenwell && elections.InOffice == side && Of(player) is { Search: Search.Sold } errand && errand.SoldIn == elections.LastOver;

    //=========================
    // the one in office
    //=========================

    internal bool Offers(Player player, int answer)
    {
        Errand errand = Of(player);
        return answer switch
        {
            Ask.Hunting or Ask.Quits => errand.Hunt == Hunt.On,
            Ask.Killed => errand.Hunt != Hunt.None && Has(player, Find.TuskenHead),
            Ask.Stones => Has(player, Find.SmoothStone) || Has(player, Find.CarvedStone),
            Ask.Searches => errand.Search is Search.On or Search.Screened,
            Ask.Found => HasDisk(player),
            Ask.Disposes => errand.Search == Search.Shown,
            Ask.Destroyed => errand.Search == Search.Destroyed && !mWaiting.Contains(player.Id),
            Ask.Returns => errand.Search == Search.Destroyed && mWaiting.Contains(player.Id),
            _ => true
        };
    }

    internal int Answered(Player player, int answer, int page)
    {
        Errand errand = Of(player);
        switch (answer)
        {
            case Ask.Work:
                return ErrandRules.HowItGoes(errand.Hunt);
            case Ask.Hunts when errand.Hunt == Hunt.None:
                Keep(player, errand with { Hunt = Hunt.On });
                return page;
            case Ask.Hunting or Ask.Destroyed:
                return page;
            case Ask.Quits when errand.Hunt == Hunt.On:
                Keep(player, errand with { Hunt = Hunt.None });
                return page;
            case Ask.Killed when Has(player, Find.TuskenHead):
                return Reward(player, errand, page);
            case Ask.Stones:
                return page + Random.Shared.Next(2);
            case Ask.Plans:
                return errand.Search == Search.None ? page : 12;
            case Ask.Digs when errand.Search == Search.None:
                Keep(player, errand with { Search = Search.On });
                ShowWreck(player);
                return page;
            case Ask.Searches:
                ShowWreck(player);
                return page;
            case Ask.Found:
                return errand.Search == Search.Screened ? page : 69;
            case Ask.Hands when errand.Search == Search.Screened && HasDisk(player):
                Keep(player, errand with { Search = Search.Shown });
                player.RemoveWaypoint(Wreck);
                ShowFriend(player);
                return page;
            case Ask.Disposes:
                ShowFriend(player);
                return page;
            case Ask.Paid or Ask.Returns when errand.Search == Search.Destroyed:
                return Thank(player, errand, page);
            default:
                return 0;
        }
    }

    private static void ShowWreck(Player player) => player.AddWaypoint(Wreck, mWreck, World.Planet);
    private static void ShowFriend(Player player) => player.AddWaypoint(Friend, mFriend, World.Planet);

    private int Reward(Player player, Errand errand, int page)
    {
        if (errand.Hunt == Hunt.Rewarded)
        {
            return 69;
        }
        if (errand.Hunt != Hunt.On)
        {
            return 0;
        }
        if (!player.HasRoomFor(1))
        {
            return 67;
        }
        Keep(player, errand with { Hunt = Hunt.Rewarded });
        _ = Carried.TakeOne(player, Find.TuskenHead);
        player.Give(10, Gift.Rifle);
        return page;
    }

    private int Thank(Player player, Errand errand, int page)
    {
        if (!player.HasRoomFor(1))
        {
            mWaiting.Add(player.Id);
            return page + 1;
        }
        mWaiting.Remove(player.Id);
        Keep(player, errand with { Search = Search.Rewarded });
        player.Give(5, Gift.StarPainting);
        return page;
    }

    //=========================
    // the Executioner's head
    //=========================

    // He always has it. Whoever takes it takes one for everybody of his group who hunts him and is in the cave, healers as well: our own choice.
    private void Head(Npc executioner, ScriptEvent died) => OnTake(executioner.Carry(Find.TuskenHead), player =>
    {
        if (!player.HasRoomFor(1))
        {
            player.Tell(Full);
            return false;
        }
        player.Give(9, Find.TuskenHead);
        foreach (Player friend in player.Group.Where(p => !p.Equals(player) && p.Building == Fort && Of(p).Hunt == Hunt.On && !Has(p, Find.TuskenHead) && p.HasRoomFor(1)))
        {
            friend.Give(9, Find.TuskenHead);
            friend.Tell(new Message("loot_n", "solo_looted") { OtherKey = ("item_n", "tusken_head") });
        }
        return true;
    });

    //=========================
    // the wreck
    //=========================

    private void SearchWreck(Player player)
    {
        if (!ErrandRules.MayFind(Of(player).Search) || HasDisk(player))
        {
            player.Tell("@city/bestine/terminal_items:history_disk_found_already");
        }
        else if (!player.HasRoomFor(1))
        {
            player.Tell(Full);
        }
        else
        {
            player.Give(9, Find.HistoryDisk);
            player.Tell("@city/bestine/terminal_items:history_disk_found");
        }
    }

    private int Term => elections.LastOver;
    private bool TrenwellRules => elections.InOffice == Side.Trenwell;

    private sealed class HistorianTalk(Office office) : IConversation
    {
        public int Greeting(Player player, Npc npc)
        {
            Errand errand = office.Of(player);
            int page = ErrandRules.Historian(office.TrenwellRules, errand.Search, HasDisk(player), office.mKnown.Contains(player.Id));
            if (page == 3)
            {
                office.mKnown.Add(player.Id);
            }
            return page;
        }

        public bool Offers(Player player, Npc npc, int answer) => answer != Ask.Found || HasDisk(player);

        public int Answered(Player player, Npc npc, int answer, int page)
        {
            if (answer == Ask.Found && office.Of(player) is { Search: Search.On } errand && HasDisk(player))
            {
                office.Keep(player, errand with { Search = Search.Screened });
            }
            return page;
        }
    }

    private sealed class ContactTalk(Office office) : IConversation
    {
        public int Greeting(Player player, Npc npc) => ErrandRules.Contact(office.TrenwellRules, office.Of(player).Search, HasDisk(player));

        public int Answered(Player player, Npc npc, int answer, int page)
        {
            if (office.Of(player) is not { Search: Search.Shown } errand || !HasDisk(player))
            {
                return 0;
            }
            office.Keep(player, errand with { Search = Search.Destroyed });
            _ = Carried.TakeOne(player, Find.HistoryDisk);
            player.RemoveWaypoint(Friend);
            return page;
        }
    }

    private sealed class InformantTalk(Office office) : IConversation
    {
        public int Greeting(Player player, Npc npc) => ErrandRules.Informant(office.Of(player).Search, HasDisk(player));

        public int Answered(Player player, Npc npc, int answer, int page)
        {
            if (answer != Ask.Sells)
            {
                return page;
            }
            if (office.Of(player) is not { Search: Search.Shown } errand || !HasDisk(player))
            {
                return 0;
            }
            if (!player.HasRoomFor(1))
            {
                player.Tell(Full);
                return 0;
            }
            office.Keep(player, errand with { Search = Search.Sold, SoldIn = office.Term });
            _ = Carried.TakeOne(player, Find.HistoryDisk);
            player.RemoveWaypoint(Friend);
            player.Give(10, Gift.Grenade);
            return page;
        }
    }

    //=========================
    // the stones
    //=========================

    private sealed class MerchantTalk(Office office) : IConversation
    {
        public int Greeting(Player player, Npc npc) => office.mCustomers.Contains(player.Id) ? 7 : 1;

        public bool Offers(Player player, Npc npc, int answer) => answer switch
        {
            Ask.AnyStone => Has(player, Find.SmoothStone) || Has(player, Find.CarvedStone),
            Ask.Smooth or Ask.GivesSmooth => Has(player, Find.SmoothStone),
            Ask.Carved or Ask.GivesCarved => Has(player, Find.CarvedStone),
            _ => true
        };

        public int Answered(Player player, Npc npc, int answer, int page)
        {
            (int stone, int family, int gift) = answer switch
            {
                Ask.GivesSmooth => (Find.SmoothStone, 10, Gift.Carbine),
                Ask.GivesCarved => (Find.CarvedStone, 7, Gift.ChestPlate),
                _ => default
            };
            if (stone == 0)
            {
                return page;
            }
            if (!Has(player, stone) || !office.mTrading.Add(player.Id))
            {
                return 0;
            }
            if (!player.HasRoomFor(1))
            {
                office.mTrading.Remove(player.Id);
                player.Tell(Full);
                return 0;
            }
            office.mCustomers.Add(player.Id);
            player.Give(family, gift);
            _ = office.Take(player, stone);
            return page;
        }
    }

    // Until the stone is gone he sells nothing else: it would count twice.
    private async Task Take(Player player, int stone)
    {
        try
        {
            await Carried.TakeOne(player, stone);
            await Delay(TimeSpan.FromSeconds(1));
        }
        finally
        {
            mTrading.Remove(player.Id);
        }
    }
}

/// <summary>Somebody who stands there, and comes back after <paramref name="again"/> when he has been killed.</summary>
internal sealed class Post(int who, Place place, TimeSpan again, Action<Npc, ScriptEvent>? died = null) : Script
{
    protected override async Task Run()
    {
        while (true)
        {
            if (await Spawn((ulong)who, place) is not { } npc)
            {
                LogError($"nobody of kind {who} (migration 400)");
                return;
            }
            ScriptEvent? end = null;
            using (On("creature_died", e =>
            {
                end = e;
                died?.Invoke(npc, e);
            }, npc.Id))
            {
                while (end == null && npc.Exists)
                {
                    await WaitEvent("creature_died", npc.Id, TimeSpan.FromMinutes(1));
                }
            }
            await Delay(again);
        }
    }
}

/// <summary>Visalis' troopers: one more beside a dozen of the garrison's posts. How many, and where, is our own choice.</summary>
internal sealed class Garrison(TimeSpan again) : Script
{
    // where one of the garrison stands (migration 107), and which way he looks
    private static readonly (float X, float Z, float Facing)[] mPosts =
    [
        (-1133.2f, -3614.6f, -1.52f), (-1292.8f, -3585.5f, 1.26f), (-1181.3f, -3537.9f, 3.46f), (-1278.5f, -3643.1f, 2.88f), (-1153.4f, -3527.7f, 3.12f), (-1083.6f, -3594.2f, MathF.PI),
        (-1089.8f, -3704.2f, 2.69f), (-1097, -3525.3f, 2.12f), (-1169.8f, -3692.1f, 3.61f), (-1256.3f, -3543.2f, 2.12f), (-1370.4f, -3725.9f, -1.65f), (-1428, -3730.8f, 1.3f)
    ];

    private static readonly int[] mKinds = [Folk.Trooper, Folk.Rifleman, Folk.Trooper, Folk.Leader];

    protected override async Task Run()
    {
        for (int i = 0; i < mPosts.Length; i++)
        {
            (float x, float z, float facing) = mPosts[i];
            (Vector3 ahead, Vector3 aside) = (new(MathF.Sin(facing), 0, MathF.Cos(facing)), new(MathF.Cos(facing), 0, -MathF.Sin(facing)));
            Vector3 guard = new(x, 0, z);
            Vector3[] beside = [.. ((float[])[1, -1]).Select(side => guard + ahead * 1.2f + aside * 1.6f * side).Where(p => World.FreeWay(guard, p))];
            if (beside.Length == 0)
            {
                Log($"no room beside the post at {x}, {z}");
                continue;
            }
            Start(new Post(mKinds[i % mKinds.Length], new Place(0, beside[0] with { Y = World.GroundHeight(beside[0].X, beside[0].Z) }) { Facing = facing }, again));
        }
        while (true)
        {
            await Delay(TimeSpan.FromHours(1));                         // they go with this script
        }
    }
}

/// <summary>The merchant who comes to the market place behind the museum with his rugs, and goes again.</summary>
internal sealed class Stall(TimeSpan here, TimeSpan gone) : Script
{
    private static readonly Vector3[] mPlaces = [new(-1112.5f, 12, -3705), new(-1098.5f, 12, -3700.5f), new(-1111.5f, 12, -3696)];

    protected override async Task Run()
    {
        while (true)
        {
            Vector3 place = mPlaces[Random.Shared.Next(mPlaces.Length)];
            Script visit = new Post(Folk.Merchant, new Place(0, place with { Y = World.GroundHeight(place.X, place.Z) })
            {
                Calm = true, Name = "Jorrin Vask (a merchant)", Facing = MathF.Atan2(-1105 - place.X, -3698 - place.Z)
            }, TimeSpan.FromMinutes(1));
            Start(visit);
            await Delay(here);
            End(visit);
            await Delay(gone);
        }
    }
}
