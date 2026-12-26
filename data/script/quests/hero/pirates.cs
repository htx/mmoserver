using System.Numerics;

namespace Scripts.Quests.Hero;

/// <summary>
/// A pirate leader with two of his men. When he has lost enough he gives up and asks for help: the
/// rancher holds some of his people (<see cref="RanchHouse"/>). Whoever refuses has to fight on.
/// </summary>
internal sealed class PiratesVisit(Vector3 place) : Visit(place), IConversation
{
    // "He can only take 3k of damage" (players of 2004).
    private const int GivesUpAt = 3000;
    private static readonly TimeSpan mFades = TimeSpan.FromMinutes(1), mWaits = TimeSpan.FromMinutes(5), mCorpses = TimeSpan.FromMinutes(1);

    private readonly List<Npc> mMen = [];
    private Npc? mLeader;
    private int mLimit = GivesUpAt;
    private TimeSpan mGoes;                                     // when he has given up
    private bool mGaveUp;

    public override bool IsBusy => base.IsBusy || mGaveUp || mMen.Any(m => !m.IsDead && m.InCombat);

    protected override async Task Happen()
    {
        Converse(Talks.PirateLeader, this);
        mLeader = await Appear(People.PirateLeader, Place, calm: false);
        if (mLeader == null)
        {
            IsOver = true;
            return;
        }
        mMen.Add(mLeader);
        for (int i = 0; i < 2; i++)
        {
            if (await Appear(People.Pirate, Nearby(Place, 3, 5), calm: false) is { } pirate)
            {
                mMen.Add(pirate);
            }
        }
        while (!mLeader.IsDead)
        {
            await Delay(TimeSpan.FromMilliseconds(250));
            if (!mGaveUp && !mLeader.IsDead && mLeader.PointsLost >= mLimit)
            {
                GiveUp();
            }
            else if (mGaveUp && !base.IsBusy && World.Time > mGoes)
            {
                IsOver = true;
                return;
            }
        }
        await Delay(mCorpses);
        IsOver = true;
    }

    private void GiveUp()
    {
        mGaveUp = true;
        mGoes = World.Time + mWaits;
        foreach (Npc man in mMen.Where(m => !m.IsDead))
        {
            man.BeCalm();
        }
        mLeader!.HasQuest = true;
    }

    private void FightOn(Player player)
    {
        if (!mGaveUp || mLeader!.IsDead)
        {
            return;
        }
        mGaveUp = false;
        mLimit = mLeader.PointsLost + GivesUpAt;                // he gives up again, for the next one
        mLeader.HasQuest = false;
        foreach (Npc man in mMen.Where(m => !m.IsDead))
        {
            man.BeCalm(false);
            man.Attack(player);
        }
    }

    private static class Page
    {
        public const int IGiveUp = 1, HouseIsHere = 5;
    }

    public int Greeting(Player player, Npc npc) => !QuestBook.IsReady(player) || !mGaveUp || Mark.Honor.IsEarned(player) ? 0
        : Mark.Honor.Quest.StepOf(player) > 0 ? Page.HouseIsHere : Page.IGiveUp;

    public int Answered(Player player, Npc npc, int answer, int page)
    {
        switch ((Choice)answer)
        {
            case Choice.Pirates when mGaveUp:
                _ = Help(player);
                return page;
            case Choice.Fight when mGaveUp:
                _ = Refuse(player);
                return page;
            default:
                return 0;
        }
    }

    private async Task Help(Player player)
    {
        if (Mark.Honor.Quest.StepOf(player) > 0 || await Mark.Honor.Quest.Start(player))
        {
            RanchHouse.Show(player);
            // "Don't come looking for us": others who have beaten him can still speak to him for a while
            mGoes = World.Time + mFades;
        }
    }

    private async Task Refuse(Player player)
    {
        await Delay(TimeSpan.FromSeconds(2));
        FightOn(player);
    }
}
