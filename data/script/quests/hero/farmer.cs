using System.Numerics;

namespace Scripts.Quests.Hero;

/// <summary>
/// The moisture farmer in the desert, whose wife and daughter the Sennex have. One player can help
/// him: with 10,000 credits, which brings nothing, or by going to their cave (<see cref="SennexCave"/>).
/// </summary>
internal sealed class FarmerVisit(Vector3 place) : Visit(place), IConversation
{
    private const int Ransom = 10000;
    private const string Waypoint = "Sennex cave";
    // Before the cave's mouth.
    private static readonly Vector3 mCave = new(6555.8f, 115, -1307.5f);

    private Npc? mFarmer;
    private Player? mHelper;                // goes to the cave
    private Player? mPaid;

    protected override async Task Happen()
    {
        Converse(Talks.Farmer, this);
        mFarmer = await Appear(People.Farmer, Place);
        if (mFarmer == null)
        {
            IsOver = true;
            return;
        }
        mFarmer.HasQuest = true;
        while (true)
        {
            await Delay(TimeSpan.FromSeconds(5 + Random.Shared.Next(10)));
            if (mHelper != null || mPaid != null)
            {
                await TalkIsOver(TimeSpan.FromMinutes(1));
                if (mHelper == null && mPaid == null)
                {
                    continue;                                   // he has thought better of it
                }
                // a few steps, and he is gone
                mFarmer.WalkTo(new Place(0, Nearby(mFarmer.Position, 8, 14)));
                await Delay(TimeSpan.FromSeconds(6));
                IsOver = true;
                return;
            }
            if (!IsBusy)
            {
                Vector3 here = mFarmer.Position;
                Vector3 to = Nearby(here, 8, 25);
                mFarmer.WalkTo(new Place(0, Vector3.Distance(to, Place) < 60 ? to : World.FreeWay(here, Place) ? Place : here));
            }
        }
    }

    public static void ShowCave(Player player) => player.AddWaypoint(Waypoint, mCave, World.Planet);
    public static void HideCave(Player player) => player.RemoveWaypoint(Waypoint);

    private static class Page
    {
        public const int SomebodyElse = 1, StillAtIt = 2, ThanksForPaying = 7, ThanksForFamily = 8, HelpMe = 9;
    }

    private void Taken(bool taken) => mFarmer!.HasQuest = !taken;

    public int Greeting(Player player, Npc npc)
    {
        if (!QuestBook.IsReady(player))
        {
            return 0;
        }
        if (Mark.Altruism.IsEarned(player))
        {
            return Page.ThanksForFamily;
        }
        if (Mark.Altruism.IsAtWork(player))
        {
            return Page.StillAtIt;
        }
        return player.Equals(mPaid) ? Page.ThanksForPaying : mHelper != null || mPaid != null ? Page.SomebodyElse : Page.HelpMe;
    }

    public bool Offers(Player player, Npc npc, int answer) => (Choice)answer switch
    {
        Choice.Pay => player.Cash >= Ransom,
        Choice.TooPoor => player.Cash < Ransom,
        _ => true
    };

    public int Answered(Player player, Npc npc, int answer, int page)
    {
        Choice choice = (Choice)answer;
        if (choice is Choice.Pay or Choice.Rescue && (mHelper != null || mPaid != null))
        {
            return Page.SomebodyElse;
        }
        switch (choice)
        {
            case Choice.Pay when player.Pay(-Ransom):
                mPaid = player;
                Taken(true);
                return page;
            case Choice.Rescue when Mark.Altruism.Quest.CanStart(player):
                mHelper = player;
                Taken(true);
                _ = Rescue(player);
                return page;
            case Choice.CaveAgain:
                ShowCave(player);
                return page;
            case Choice.GiveUp:
                if (player.Equals(mHelper))
                {
                    mHelper = null;
                    Taken(false);
                }
                SennexCave.GiveUp(player);
                return page;
            case Choice.TooPoor:
                return page;
            default:
                return 0;
        }
    }

    private async Task Rescue(Player player)
    {
        if (await Mark.Altruism.Quest.Start(player))
        {
            ShowCave(player);
        }
        else if (player.Equals(mHelper))
        {
            mHelper = null;
            Taken(false);
        }
    }
}
