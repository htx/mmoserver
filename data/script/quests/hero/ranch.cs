using System.Numerics;

namespace Scripts.Quests.Hero;

/// <summary>
/// The rancher's house: his wife upstairs, the pirates she has locked up downstairs, and an intercom at their
/// door. One player at a time looks after them for her, and helps either her or them.
/// </summary>
internal sealed class RanchHouse : Script, IConversation
{
    /// <summary>The step of the honor quest at which he has told her: the pirates are being taken away.</summary>
    internal const int Told = 2;

    private const ulong House = 4005938, Stairs = 4005942, Cellar = 4005944, Bedroom = 4005945;
    private const string Waypoint = "The rancher's house";
    private static readonly Vector3 mDoor = new(4978.2f, 180.7f, -4683.8f), mWifesPlace = new(5.7f, 4.6f, -6.2f), mIntercomsPlace = new(-5.4f, -4, -7.7f),
        mBeforeCellar = new(-7.4f, -4, -8.6f);

    // "The seven minute time limit has been reached."
    private static readonly TimeSpan mLimit = TimeSpan.FromMinutes(7), mAway = TimeSpan.FromMinutes(1);

    private enum Stage
    {
        Nobody,
        Watching,
        Refused,                                                // the prisoners' plan
        Helped,
        Over
    }

    private Stage mStage;
    private Player? mOwner;
    private TimeSpan mUntil, mAwaySince;
    private bool mHeard;                                        // the prisoners know him
    private Npc? mWife;
    private Script? mGuests;                                    // the prisoners, and who comes for them
    private readonly HashSet<ulong> mSentAway = [];

    internal static void Show(Player player) => player.AddWaypoint(Waypoint, mDoor, World.Planet);

    protected override async Task Run()
    {
        Converse(Talks.Wife, this);
        Converse(Talks.Intercom, new Prisoners(this));
        Put("object/tangible/speaker/shared_speaker.iff", ("item_n", "speaker"), new Place(Stairs, mIntercomsPlace), conversation: Talks.Intercom);
        On("cell_entered", e => Entered(new Player(e.Source), e.Subject, (ulong)e.Number("building"), (ulong)e.Number("previous_cell")));
        foreach (string over in (string[])["quest_failed", "quest_finished", "quest_abandoned"])
        {
            On(over, e =>
            {
                if (e.Text("quest") == Mark.Honor.Quest.Name)
                {
                    new Player(e.Subject).RemoveWaypoint(Waypoint);
                }
            });
        }
        foreach (Player player in World.Players.Where(p => p.Building == House))
        {
            player.OpenRoom(Cellar, false);
        }
        while (true)
        {
            if (mWife is not { Exists: true })
            {
                mWife = await Spawn(People.RanchersWife, new Place(Bedroom, mWifesPlace) { Calm = true, Facing = MathF.PI });
                if (mWife != null)
                {
                    mWife.HasQuest = true;
                }
            }
            await Delay(TimeSpan.FromSeconds(1));
            LookAfter();
        }
    }

    // The prisoners' room is locked, for everybody.
    private void Entered(Player player, ulong cell, ulong building, ulong from)
    {
        if (building != House)
        {
            return;
        }
        if (from == 0)
        {
            player.OpenRoom(Cellar, false);
            player.Tell(Mark.Say("enter"));
        }
        if (cell == Cellar)
        {
            player.Move(Stairs, mBeforeCellar);
        }
    }

    //=========================
    // whose turn it is
    //=========================

    private static bool IsAtWork(Player player) => Mark.Honor.IsAtWork(player);

    private void Begin(Player player)
    {
        (mOwner, mStage, mHeard, mUntil, mAwaySince) = (player, Stage.Watching, false, World.Time + mLimit, World.Time);
        mWife!.HasQuest = false;
        Start(mGuests = new RanchGuests(mWife));
    }

    private void LookAfter()
    {
        if (mOwner is not { } owner || mStage == Stage.Over)
        {
            return;
        }
        if (owner.Exists && owner.IsConnected && !owner.IsDead && IsAtWork(owner) && Vector3.Distance(owner.WorldPosition, mDoor) < 200)
        {
            mAwaySince = World.Time;
        }
        if (World.Time >= mUntil || World.Time - mAwaySince > mAway)
        {
            owner.Tell(Mark.Say("restart"));
            Free();
        }
    }

    // The next one can begin.
    private void Free()
    {
        if (mGuests != null)
        {
            End(mGuests);
        }
        (mOwner, mStage, mGuests) = (null, Stage.Nobody, null);
        if (mWife != null)
        {
            mWife.HasQuest = true;
        }
    }

    // She knows of their plan: her husband comes, and with him men who take them away.
    private async Task TakeAway(Player player)
    {
        mStage = Stage.Over;
        try
        {
            if (await Mark.Honor.Quest.Advance(player, Told))
            {
                await ((RanchGuests)mGuests!).TakeAway();
                player.Tell(Mark.Say("success"));
                await Mark.Honor.Earn(player);
            }
        }
        finally
        {
            Free();
        }
    }

    private async Task Escape(Player player)
    {
        mStage = Stage.Over;
        try
        {
            await ((RanchGuests)mGuests!).Escape();
            player.Tell(Mark.Say("failed"));
            await Mark.Honor.Quest.Fail(player);
            await Delay(TimeSpan.FromSeconds(5));
        }
        finally
        {
            Free();
        }
    }

    //=========================
    // the wife
    //=========================

    private static class Page
    {
        public const int NiceMeetingYou = 1, ComeBackLater = 2, WhoAreYou = 3, YouAgain = 9, PleaseGoDown = 11, HowAreThey = 12;
    }

    public int Greeting(Player player, Npc npc)
    {
        if (!QuestBook.IsReady(player))
        {
            return 0;
        }
        if (player.Equals(mOwner))
        {
            return mStage switch
            {
                Stage.Watching => Page.PleaseGoDown,
                Stage.Refused or Stage.Helped => Page.HowAreThey,
                _ => 0
            };
        }
        return !IsAtWork(player) ? Page.NiceMeetingYou : mOwner != null ? Page.ComeBackLater : mSentAway.Contains(player.Id) ? Page.YouAgain : FirstWords(player);
    }

    private int FirstWords(Player player)
    {
        mSentAway.Add(player.Id);                               // the next time she knows him
        return Page.WhoAreYou;
    }

    public int Answered(Player player, Npc npc, int answer, int page)
    {
        bool owner = player.Equals(mOwner) && mStage is Stage.Refused or Stage.Helped;
        switch ((Choice)answer)
        {
            case Choice.Watch when IsAtWork(player):
                if (mOwner != null)
                {
                    return Page.ComeBackLater;
                }
                Begin(player);
                return page;
            case Choice.Tell when owner:
                _ = TakeAway(player);
                return page;
            // two answers: the praise, and that she will win
            case Choice.Distract when owner && page == 14:
                return page;
            case Choice.Distract when owner:
                _ = Escape(player);
                return page;
            default:
                return 0;
        }
    }

    public bool Offers(Player player, Npc npc, int answer) => (Choice)answer != Choice.Distract || mStage == Stage.Helped;

    //=========================
    // the prisoners, through the intercom
    //=========================

    private sealed class Prisoners(RanchHouse house) : IConversation
    {
        private const int WhosThere = 1, Silence = 3, YouAgain = 6;

        public int Greeting(Player player, Npc npc)
        {
            if (!player.Equals(house.mOwner) || house.mStage is Stage.Nobody or Stage.Over)
            {
                return Silence;
            }
            bool heard = house.mHeard;
            house.mHeard = true;
            return heard ? YouAgain : WhosThere;
        }

        public int Answered(Player player, Npc npc, int answer, int page)
        {
            if (!player.Equals(house.mOwner) || house.mStage is Stage.Nobody or Stage.Over)
            {
                return Silence;
            }
            house.mStage = (Choice)answer == Choice.PrisonersYes ? Stage.Helped : Stage.Refused;
            return page;
        }
    }
}

/// <summary>Who is in the rancher's house for one player's try: the prisoners, later the husband and the men of the law.</summary>
internal sealed class RanchGuests(Npc wife) : Script
{
    private const string Husband = "@quest/hero_of_tatooine/rancher:", Law = "@quest/hero_of_tatooine/auth_chat:";
    private const ulong Hall = 4005939, Stairs = 4005942, Cellar = 4005944, Bedroom = 4005945;
    private const int Prisoners = 2;
    private static readonly Place mDoor = new(Hall, new(-5.4f, .7f, 10.3f)), mBeforeCellar = new(Stairs, new(-7.4f, -4, -8.6f));

    private readonly List<Npc> mPrisoners = [];

    protected override async Task Run()
    {
        for (int i = 0; i < Prisoners; i++)
        {
            if (await Spawn(People.Prisoner, new Place(Cellar, new(-7.8f + 3 * i, -4.1f, -2)) { Calm = true, Facing = MathF.PI }) is { } prisoner)
            {
                mPrisoners.Add(prisoner);
            }
        }
    }

    // There, or after this time as if.
    private async Task Go(Npc npc, Place to, double speed, int seconds)
    {
        npc.WalkTo(to, speed);
        await WaitEvent("npc_arrived", npc.Id, TimeSpan.FromSeconds(seconds));
    }

    /// <summary>The husband comes with two troopers, who lead the prisoners out of the house.</summary>
    public async Task TakeAway()
    {
        await Delay(TimeSpan.FromSeconds(4));
        Npc? husband = await Spawn(People.Rancher, mDoor with { Calm = true });
        List<Npc> troopers = [];
        for (int i = 0; i < 2; i++)
        {
            if (await Spawn(People.Trooper, mDoor with { Position = mDoor.Position + new Vector3(1.2f * (i + 1), 0, 0), Calm = true }) is { } trooper)
            {
                troopers.Add(trooper);
            }
        }
        await Task.WhenAll(Reassure(husband), Arrest(troopers));
    }

    private async Task Reassure(Npc? husband)
    {
        if (husband == null)
        {
            return;
        }
        await Go(husband, new Place(Bedroom, new(5.2f, 4.6f, -7.8f)), 4, 25);
        husband.Face(wife);
        husband.Say(Husband + "you_okay");
        await Delay(TimeSpan.FromSeconds(2));
        wife.Face(husband);
        wife.Say(Husband + "glad_here");
    }

    private async Task Arrest(List<Npc> troopers)
    {
        await Task.WhenAll(troopers.Select((t, i) => Go(t, mBeforeCellar with { Position = mBeforeCellar.Position + new Vector3(1.4f * i, 0, -.3f) }, 4, 25)));
        for (int i = 0; i < troopers.Count; i++)
        {
            troopers[i].Say($"{Law}auth_0{i + 1}");
            await Delay(TimeSpan.FromSeconds(2));
        }
        // the prisoners first, their guards behind them
        List<Task> leaving = [];
        foreach (Npc npc in mPrisoners.Concat(troopers))
        {
            leaving.Add(Go(npc, mDoor, 3, 25));
            await Delay(TimeSpan.FromSeconds(1));
        }
        await Task.WhenAll(leaving);
        foreach (Npc npc in mPrisoners.Concat(troopers))
        {
            npc.Destroy();
        }
    }

    /// <summary>A bang, and they are gone.</summary>
    public async Task Escape()
    {
        await Delay(TimeSpan.FromSeconds(3));
        foreach (Npc prisoner in mPrisoners)
        {
            prisoner.ShowEffect("clienteffect/combat_explosion_lair_large.cef");
        }
        await Delay(TimeSpan.FromSeconds(1));
        foreach (Npc prisoner in mPrisoners)
        {
            prisoner.Destroy();
        }
        mPrisoners.Clear();
    }
}
