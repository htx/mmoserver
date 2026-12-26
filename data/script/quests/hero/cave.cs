using System.Numerics;

namespace Scripts.Quests.Hero;

/// <summary>
/// The Sennex' cave. What the farmer's helper needs is there as long as he is: a crate with explosives,
/// a rock with a crevice beside the wall that shuts the last room, and the farmer's family behind it.
/// </summary>
internal sealed class SennexCave : Script
{
    internal const ulong Building = 5995564, FirstRoom = 5995565;
    private static readonly TimeSpan mEmptyFor = TimeSpan.FromSeconds(10), mNobodysFor = TimeSpan.FromSeconds(60), mPause = TimeSpan.FromSeconds(15);

    private CaveScene? mScene;
    private TimeSpan mEmptySince, mNobodysSince, mNext;

    internal static IEnumerable<Player> Inside => World.Players.Where(p => p.IsConnected && p.Building == Building);
    private static bool IsHelper(Player player) => Mark.Altruism.IsAtWork(player);

    protected override async Task Run()
    {
        On("quest_abandoned", e => Forget(e));
        On("quest_failed", e => Forget(e));
        while (true)
        {
            await Delay(TimeSpan.FromSeconds(1));
            if (mScene == null)
            {
                // One who has the farmer's word goes further in than the first room.
                if (World.Time >= mNext && Inside.Any(p => p.Parent != FirstRoom && IsHelper(p)))
                {
                    mEmptySince = mNobodysSince = World.Time;
                    Start(mScene = new CaveScene());
                }
                continue;
            }
            Player[] inside = [.. Inside];
            if (inside.Length > 0 || mScene.IsOnTheWay)
            {
                mEmptySince = World.Time;
            }
            if (inside.Any(IsHelper) || mScene.IsOnTheWay)
            {
                mNobodysSince = World.Time;
            }
            if (mScene.IsOver || World.Time - mEmptySince > mEmptyFor || World.Time - mNobodysSince > mNobodysFor)
            {
                End(mScene);
                mScene = null;
                mNext = World.Time + mPause;                    // for the next helper all is new
            }
        }
    }

    /// <summary>He won't go there any more.</summary>
    internal static void GiveUp(Player player)
    {
        if (Mark.Altruism.IsAtWork(player))
        {
            Clear(player);
            _ = Mark.Altruism.Quest.Abandon(player);
        }
    }

    internal static void Clear(Player player)
    {
        foreach (Item thing in Things.Of(player, Mark.Altruism.Quest))
        {
            thing.Vanish();
        }
        FarmerVisit.HideCave(player);
    }

    private static void Forget(ScriptEvent e)
    {
        if (e.Text("quest") == Mark.Altruism.Quest.Name)
        {
            FarmerVisit.HideCave(new Player(e.Subject));
        }
    }
}

/// <summary>One time that the crate, the wall and the family are there.</summary>
internal sealed class CaveScene : Script, IConversation
{
    // By the client's layout of the cave. Which room the wall shuts, and where things are, is reconstructed:
    // the crate at the end of the beetles' cave, the family in the last room, at the bottom.
    private const ulong CratesRoom = 5995575, FamilysRoom = 5995573;
    private static readonly Vector3 mCratesPlace = new(78, -46.3f, -143), mWallsPlace = new(170, -62, -97.5f), mRocksPlace = new(163.8f, -66.2f, -100.5f),
        mMothersPlace = new(187, -66.1f, -100), mChildsPlace = new(188.5f, -66.2f, -102);

    // The timer; how far the bang hurts, and how much at most (our own choice).
    private const int Seconds = 10;
    private const float Hurts = 12;
    private const int Most = 400;
    // Whoever is further ahead of them has lost them: a burst run does it.
    private const float Lost = 32;
    private static readonly TimeSpan mWaits = TimeSpan.FromMinutes(2), mNewCrate = TimeSpan.FromSeconds(60);

    private static Quest Quest => Mark.Altruism.Quest;

    private Npc? mMother, mChild;
    private WorldObject? mCrate, mRock, mWall, mCharge;
    private Player? mAtRock, mBomber, mLeader;
    private int mFuse;                                          // counts the times it was lit
    private bool mStays, mLeaderDied, mSaved;
    private TimeSpan? mLeaderGone;

    public bool IsOver { get; private set; }

    /// <summary>The family is with somebody: they may be out of the cave already.</summary>
    public bool IsOnTheWay => mLeader != null || mSaved;

    protected override async Task Run()
    {
        try
        {
            await Prepare();
            while (!IsOver)
            {
                await Delay(TimeSpan.FromMilliseconds(500));
                LookAtRock();
                LookAtEscort();
            }
        }
        catch when (!Stopping.IsCancellationRequested)
        {
            IsOver = true;
            throw;
        }
    }

    private async Task Prepare()
    {
        PutCrate();
        mWall = Put("object/static/structure/general/shared_cave_wall_damprock_style_01.iff", ("", ""), new Place(FamilysRoom, mWallsPlace) { Facing = MathF.PI / 2 });
        mRock = Put("object/tangible/container/quest/hero_of_tatooine/shared_rock_crevice.iff", ("quest_item_n", "hero_of_tatooine_rock_crevice"),
            new Place(FamilysRoom, mRocksPlace), holds: 1);
        OnOpen(mRock, Open);
        OnPut(mRock, PutInto);
        On("container_closed", e => mAtRock = e.Source == mAtRock?.Id ? null : mAtRock, mRock.Id);

        Converse(Talks.Mother, this);
        mMother = await Family(People.FarmersWife, mMothersPlace);
        mChild = await Family(People.FarmersChild, mChildsPlace);
        if (mMother == null || mChild == null)
        {
            IsOver = true;
            return;
        }
        mMother.HasQuest = true;
    }

    private async Task<Npc?> Family(int template, Vector3 at)
    {
        Npc? npc = await Spawn((ulong)template, new Place(FamilysRoom, at) { Calm = true, Facing = -MathF.PI / 2 });
        if (npc != null)
        {
            On("creature_died", e => Fail(), npc.Id);
            On("follower_gone", e => IsOver = true, npc.Id);
        }
        return npc;
    }

    //=========================
    // the crate
    //=========================

    private void PutCrate()
    {
        mCrate = Put("object/tangible/item/quest/hero_of_tatooine/shared_explosives_crate.iff", ("quest_item_n", "hero_of_tatooine_explosives_crate"),
            new Place(CratesRoom, mCratesPlace), Mark.Text("menu_search"));
        OnUse(mCrate, player => _ = Search(player));
    }

    private static bool HasExplosives(Player player) => Things.Of(player, Quest).Any(t => t.Parent == player.Inventory.Id);

    private async Task Search(Player player)
    {
        if (mCrate is not { } crate || player.IsDead || player.Parent != CratesRoom || player.DistanceTo(crate) > 8)
        {
            return;
        }
        if (!Mark.Altruism.IsAtWork(player) || HasExplosives(player))
        {
            player.Tell("@error_message:cmd_bad_target");       // nothing in it for him
            return;
        }
        if (!player.HasRoomFor(1))
        {
            player.Tell(Mark.Say("altruism_inventory_full"));
            return;
        }
        mCrate = null;
        if (await Things.Give(player, Quest, Things.Explosives) == null)
        {
            mCrate = crate;
            player.Tell(Mark.Say("altruism_null_object"));
            return;
        }
        player.Tell(Mark.Say("altruism_got_object"));
        crate.Destroy();
        await Delay(mNewCrate);
        if (mWall != null && mCrate == null)
        {
            PutCrate();                                         // for another helper, or if they are lost
        }
    }

    //=========================
    // the rock
    //=========================

    // Whoever is at it goes away without closing it.
    private void LookAtRock()
    {
        if (mAtRock is { } player && (!player.IsConnected || player.IsDead || mRock == null || player.Parent != mRock.Parent || player.DistanceTo(mRock) > 10))
        {
            mAtRock = null;
        }
    }

    private bool Open(Player player)
    {
        if (mCharge != null && !player.Equals(mBomber))
        {
            player.Tell(Mark.Say("altruism_not_wise_examine"));
            return false;
        }
        if (mAtRock != null && !player.Equals(mAtRock))
        {
            player.Tell(Mark.Say("altruism_already_open"));
            return false;
        }
        mAtRock = player;
        return true;
    }

    private void PutInto(Player player, Item item)
    {
        if (mCharge != null)
        {
            player.Tell(Mark.Say("altruism_not_wise_examine"));
        }
        else if (item.Type != Things.Explosives || !Mark.Altruism.IsAtWork(player) || mRock == null)
        {
            player.Tell(Mark.Say("altruism_no_reason"));
        }
        else
        {
            item.Vanish();
            mCharge = Put("object/tangible/item/quest/hero_of_tatooine/shared_explosives.iff", ("quest_item_n", "hero_of_tatooine_explosives"), mRock);
            OnTake(mCharge, TakeOut);
            mBomber = player;
            player.Tell(Mark.Say("altruism_explosive_set"));
            _ = Burn(++mFuse);
        }
    }

    private bool TakeOut(Player player)
    {
        if (mCharge == null || !player.Equals(mBomber))
        {
            player.Tell(Mark.Say("altruism_not_wise_examine"));
        }
        else if (!player.HasRoomFor(1))
        {
            player.Tell(Mark.Say("inventory"));
        }
        else
        {
            mCharge.Destroy();
            mCharge = null;
            _ = Things.Give(player, Quest, Things.Explosives);
            player.Tell(Mark.Say("altruism_explosive_removed"));
        }
        return false;
    }

    private async Task Burn(int fuse)
    {
        await Delay(TimeSpan.FromSeconds(Seconds));
        if (mCharge == null || fuse != mFuse || mRock == null)
        {
            return;
        }
        mRock.ShowEffect("clienteffect/combat_explosion_lair_large.cef");
        foreach (Player near in SennexCave.Inside.Where(p => p.Parent == FamilysRoom || p.Parent == FamilysRoom - 1))
        {
            float distance = Vector3.Distance(near.WorldPosition, mRock.WorldPosition);
            if (distance < Hurts && !near.IsDead)
            {
                // it hurts, but kills nobody
                int harm = (int)(Most * (1 - distance / Hurts)) + 1;
                near.Harm(Math.Min(harm, near.PointsOf(Pool.Health) - 1), Math.Min(harm, near.PointsOf(Pool.Action) - 1), 0);
                near.Tell(Mark.Say("altruism_explosion_damage"));
            }
        }
        await Delay(TimeSpan.FromMilliseconds(500));
        (mAtRock, mBomber) = (null, null);
        mCharge?.Destroy();
        mRock.Destroy();
        mWall?.Destroy();
        mCrate?.Destroy();
        (mCharge, mRock, mWall, mCrate) = (null, null, null, null);
    }

    //=========================
    // the way out
    //=========================

    private static class Page
    {
        public const int WhoAreYou = 1, WhatNow = 7, GoAway = 8;
    }

    public int Greeting(Player player, Npc npc) => IsOver || mWall != null ? 0
        : mLeader != null ? player.Equals(mLeader) ? Page.WhatNow : Page.GoAway
        : Mark.Altruism.IsAtWork(player) ? Page.WhoAreYou : Page.GoAway;

    public int Answered(Player player, Npc npc, int answer, int page)
    {
        if (IsOver || !Mark.Altruism.IsAtWork(player) || (mLeader != null && !player.Equals(mLeader)))
        {
            return Page.GoAway;
        }
        if (mLeader == null)
        {
            mLeader = player;
            mMother!.HasQuest = false;
            mMother.Follow(player);
            mChild!.Follow(player, null, 5);
        }
        mStays = (Choice)answer == Choice.Wait;
        foreach (Npc one in (Npc[])[mMother!, mChild!])
        {
            if (mStays)
            {
                one.Stay();
            }
            else
            {
                one.ComeAlong();
            }
        }
        return page;
    }

    private void LookAtEscort()
    {
        if (mLeader is not { } leader || mMother == null || IsOver)
        {
            return;
        }
        if (!leader.Exists || !leader.IsConnected)
        {
            // He may come back; if not, they are where they were, for him or somebody else.
            mLeaderGone ??= World.Time;
            IsOver = World.Time - mLeaderGone > mWaits;
            return;
        }
        mLeaderGone = null;
        if (leader.IsDead)
        {
            mLeaderDied = true;
            return;
        }
        float distance = Vector3.Distance(leader.WorldPosition, mMother.WorldPosition);
        if (mLeaderDied)
        {
            // Cloned: it wasn't his fault. Alive again beside them: on they go.
            mLeaderDied = false;
            IsOver = distance > Lost;
        }
        else if (!mStays && distance > Lost)
        {
            Fail();
        }
        else if (mMother.Building == 0 && mChild!.Building == 0 && leader.Building == 0)
        {
            _ = Saved(leader);
        }
    }

    private void Fail()
    {
        if (IsOver)
        {
            return;
        }
        IsOver = true;
        if (mLeader is { } leader)
        {
            leader.Tell(Mark.Say("altruism_quest_fail"));
            SennexCave.Clear(leader);
            _ = Quest.Fail(leader);
        }
    }

    private async Task Saved(Player leader)
    {
        (mLeader, mSaved) = (null, true);                       // nothing can go wrong any more
        mMother!.PartWays();
        mChild!.PartWays();
        SennexCave.Clear(leader);
        Task earned = Mark.Altruism.Earn(leader);
        leader.Tell(Mark.Say("altruism_quest_success"));
        mMother.Face(leader);
        mMother.Say(Mark.Text("altruism_npc_farewell"), leader);
        await earned;
        await Delay(TimeSpan.FromSeconds(6));
        Vector3 away = mMother.Position + Vector3.Normalize(mMother.Position - leader.WorldPosition with { Y = mMother.Position.Y } + new Vector3(.1f, 0, 0)) * 12;
        mMother.WalkTo(new Place(0, away with { Y = World.GroundHeight(away.X, away.Z) }), 3);
        mChild.WalkTo(new Place(0, away with { Y = World.GroundHeight(away.X, away.Z) }), 3);
        await Delay(TimeSpan.FromSeconds(5));
        IsOver = true;
    }
}
