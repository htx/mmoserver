using System.Numerics;

namespace Scripts.Quests.Zicx;

/// <summary>
/// The Zicx bug bomb (docs/LONG_QUESTS.md): Goru Rainstealer in Narmle makes it of a jar of Zicx bugs, which his friend in Wayfar has (a job like others, jobs.cs), and of bile
/// that one takes from the Sarlacc in the Great Pit of Carkoon.
/// </summary>
[Script]
internal sealed class BugBomb : Script, IConversation
{
    private const int GorusTalk = 3161, Family = 9, Coverall = 934;
    private const int Collecting = 1, Ready = 2;
    // What he has been given already.
    private const ulong GaveBugs = 1, GaveBile = 2;
    private const uint Tatooine = 8;

    // The client's world has the Sarlacc; with its number it can be used.
    private const ulong TheSarlacc = 5225903;
    private static readonly Vector3 mPit = new(-6174.3f, 15, -3361);

    // Our own choice: how near one has to be, how often there is enough bile, how long it takes to gather again, and what the poison does to those who don't wear the suit.
    private const float Reach = 24;
    private const double Enough = .5;
    private const int Poison = 120;
    private static readonly TimeSpan mGathers = TimeSpan.FromSeconds(20), mBreath = TimeSpan.FromSeconds(3), mLasts = TimeSpan.FromSeconds(30), mMinute = TimeSpan.FromSeconds(60);

    private readonly Quest mQuest = new("zicx_bomb");
    private readonly Dictionary<ulong, TimeSpan> mTried = [], mMixed = [];
    private readonly HashSet<ulong> mSick = [];

    private static string Text(string key) => "@mob/sarlacc:" + key;

    protected override Task Run()
    {
        Converse(GorusTalk, this);
        if (World.PlanetId == Tatooine)
        {
            WorldObject sarlacc = Put("object/tangible/npc/tatooine_special/shared_sarlacc.iff", ("frn_n", "sarlacc"), new Place(0, mPit), Text("extract_bile"), known: TheSarlacc);
            OnUse(sarlacc, player => _ = Extract(player, sarlacc));
        }
        return Task.CompletedTask;
    }

    //=========================
    // the bile
    //=========================

    private async Task Extract(Player player, WorldObject sarlacc)
    {
        if (player.DistanceTo(sarlacc) > Reach || player.IsDead || player.IsIncapacitated)
        {
            player.Tell("@system_msg:out_of_range");
            return;
        }
        if (player.Has(Family, Things.Bile) || mQuest.Of(player)?.Counted(GaveBile) > 0)
        {
            player.Tell(Text("bile_already"));
            return;
        }
        _ = Sicken(player);
        bool tooSoon = World.Time < mTried.GetValueOrDefault(player.Id);
        mTried[player.Id] = World.Time + mGathers;
        if (tooSoon || mQuest.StepOf(player) != Collecting || Random.Shared.NextDouble() >= Enough || !player.HasRoomFor(1))
        {
            player.Tell(Text("bile_fail"));
            return;
        }
        if (await player.Receive(Family, Things.Bile) != null)
        {
            player.Tell(Text("bile_success"));
        }
    }

    private async Task Sicken(Player player)
    {
        player.Tell(Text("sarlacc_erupt"));
        player.Tell(Text("sarlacc_poison"));
        if (player.Wears(Coverall) || !mSick.Add(player.Id))
        {
            return;
        }
        player.Tell(Text("sarlacc_dot"));
        player.Effect("clienteffect/dot_apply_disease.cef", player);
        for (TimeSpan end = World.Time + mLasts; World.Time < end && player.Exists && !player.IsDead && !player.IsIncapacitated;)
        {
            await Delay(mBreath);
            player.Harm(Poison, 0, 0);
        }
        mSick.Remove(player.Id);
    }

    //=========================
    // Goru
    //=========================

    public int Greeting(Player player, Npc npc)
    {
        if (!QuestBook.IsReady(player))
        {
            return 0;
        }
        switch (mQuest.StepOf(player))
        {
            case Collecting:
                break;
            case Ready:
                return World.Time < mMixed.GetValueOrDefault(player.Id) ? 40 : 41;
            default:
                return mQuest.Of(player) switch { { State: QuestState.Done } => 43, { State: QuestState.Abandoned } => 11, _ => 1 };
        }
        QuestProgress quest = mQuest.Of(player)!;
        bool bugs = quest.Counted(GaveBugs) > 0, bile = quest.Counted(GaveBile) > 0;
        bool bringsBugs = !bugs && player.Has(Family, Things.Bugs), bringsBile = !bile && player.Has(Family, Things.Bile);
        if (bringsBugs || bringsBile)
        {
            _ = Takes(player, bringsBugs, bringsBile);
        }
        return (bugs || bringsBugs, bile || bringsBile) switch
        {
            (true, true) => 40,
            (true, false) => bringsBugs ? 30 : 32,
            (false, true) => bringsBile ? 31 : 33,
            _ => 20
        };
    }

    private async Task Takes(Player player, bool bugs, bool bile)
    {
        foreach ((bool brought, ulong what, int thing) in ((bool, ulong, int)[])[(bugs, GaveBugs, Things.Bugs), (bile, GaveBile, Things.Bile)])
        {
            if (brought && mQuest.CountOnce(player, what))
            {
                await Carried.TakeOne(player, thing);
            }
        }
        if (mQuest.Of(player) is { Step: Collecting } quest && quest.Counted(GaveBugs) > 0 && quest.Counted(GaveBile) > 0)
        {
            mMixed[player.Id] = World.Time + mMinute;
            await mQuest.Advance(player, Ready);
        }
    }

    public int Answered(Player player, Npc npc, int answer, int page)
    {
        switch (answer)
        {
            case Say.Takes when !player.HasRoomFor(1):
                player.Tell("@error_message:inv_full");
                return 0;
            case Say.Takes:
                _ = Begin(player);
                break;
            case Say.Quits:
                _ = Carried.TakeOne(player, Things.CallingCard);
                _ = mQuest.Abandon(player);
                break;
            case Say.Weapon:
                _ = mQuest.Finish(player);
                break;
        }
        return page;
    }

    private async Task Begin(Player player)
    {
        if (await mQuest.Start(player) && !player.Has(Family, Things.CallingCard))
        {
            await player.Receive(Family, Things.CallingCard);
        }
    }
}
