namespace Scripts.Quests.Journal;

/// <summary>
/// The protocol droid C-3TC in Moenia, whose master Valance Serth hasn't arrived; and what the master wants then: the Black Sun's camp, their transport (from a pilot), and a
/// droid that forgets.
/// </summary>
internal sealed class LostMaster : Script, IStory
{
    private const int Bribe = 1000, Frown = -50;

    private static readonly Spot mWreck = new("talus", -2380, 2031, 25), mDroidsPlace = new("naboo", 4723, -4935);
    private readonly Quest mSpace = new("spacequest/assassinate/c_darndroidspace");

    private readonly JournalQuest mCrash = new("c_darndroid1",
        new Step([1], [0]) { Way = new("naboo", 4796, -4698), Goes = true },
        new Step([2], [0, 1]) { Way = new("naboo", 4765, -4694) },
        new Step([3, 8, 10], [0, 1, 2]) { Way = new("corellia", -5025, -2259) },
        new Step([4], [0, 1, 2, 3]) { Way = mWreck, Goes = true },
        new Step([5], [0, 1, 2, 3, 4]) { Way = mWreck }) { Ends = [6, 7] };

    private readonly JournalQuest mPlot = new("c_darndroid2",
        new Step([0], []) { Way = new("talus", 5353, 5632), Goes = true },
        new Step([4], [0])
        {
            Hunts = [new(1, 1, "black_sun_minion", Paid: "c_darndroid2_minion"), new(2, 5, "black_sun_smuggler", Paid: "c_darndroid2_smugglers"), new(3, 8, "black_sun_initiate", Paid: "c_darndroid2_initiates")]
        },
        new Step([4], [0, 1, 2, 3]) { Way = mWreck },
        new Step([5], [0, 1, 2, 3, 4]) { Way = mWreck },
        new Step([6], [0, 1, 2, 3, 4, 5]) { Way = mDroidsPlace }) { Ends = [7, 8] };

    public JournalQuest[] Quests => [mCrash, mPlot];

    protected override async Task Run()
    {
        Converse(Talks.Droid, new DroidsTalk(this));
        Converse(Talks.Selan, new SelansTalk(this));
        Converse(Talks.Amarent, new ClerksTalk(this));
        Converse(Talks.Valance, new ValancesTalk(this));
        if (World.Planet == "talus")
        {
            await Spawn(People.Valance, new Place(0, new System.Numerics.Vector3(-2391, World.GroundHeight(-2391, 2028), 2028)) { Calm = true, Name = "Valance Serth" });
        }
    }

    private int OnCrash(Player player) => mCrash.Quest.StepOf(player);
    private int OnPlot(Player player) => mPlot.Quest.StepOf(player);

    private sealed class DroidsTalk(LostMaster story) : IConversation
    {
        public int Greeting(Player player, Npc npc) =>
            story.OnPlot(player) == 5 ? 2106 : story.mPlot.Quest.Of(player) is { State: QuestState.Done } ? 144 : story.mCrash.Quest.CanStart(player) ? 52 : 106;

        public int Answered(Player player, Npc npc, int answer, int page)
        {
            if (answer == Say.Takes)
            {
                _ = story.mCrash.Quest.Start(player);
            }
            else if (answer == Say.Wipe)
            {
                _ = story.mPlot.Quest.Finish(player);
            }
            return page;
        }
    }

    private sealed class SelansTalk(LostMaster story) : IConversation
    {
        public int Greeting(Player player, Npc npc) => story.OnCrash(player) is 1 or 2 ? 211 : 239;

        public int Answered(Player player, Npc npc, int answer, int page)
        {
            if (answer == Say.Selan)
            {
                _ = story.mCrash.Quest.Advance(player, 3);
            }
            return page;
        }
    }

    private sealed class ClerksTalk(LostMaster story) : IConversation
    {
        // "someone of my influence": an Imperial
        public int Greeting(Player player, Npc npc) => story.OnCrash(player) switch
        {
            3 => player.Side == "imperial" ? 2279 : 279,
            4 or 5 => 315,
            _ => story.mCrash.Quest.Of(player) is { State: QuestState.Done } && story.mPlot.Quest.CanStart(player) ? 24 : 313
        };

        public int Answered(Player player, Npc npc, int answer, int page)
        {
            switch (answer)
            {
                case Say.Way:
                    Keeper.ShowWays(player, story.mCrash);
                    return page;
                case Say.Bribe when !player.Pay(-Bribe):
                    player.Tell("@error_message:nsf_cash");
                    return 0;
                case Say.Threat:
                    player.AddStanding("imperial", Frown);
                    break;
            }
            _ = story.mCrash.Quest.Advance(player, 4);
            return page;
        }
    }

    private sealed class ValancesTalk(LostMaster story) : IConversation
    {
        public int Greeting(Player player, Npc npc)
        {
            if (story.OnCrash(player) is 4 or 5)
            {
                return 1170;
            }
            switch (story.OnPlot(player))
            {
                case 1:
                    return 1252;
                case 2:
                    return 1214;
                case 3:
                    return Journals.Flies(player) ? 3214 : 2214;
                case 4:
                    return story.mSpace.Of(player) switch
                    {
                        { State: QuestState.Done } => 1234,
                        { State: QuestState.Failed or QuestState.Abandoned } => 1254,
                        { State: QuestState.Active } => 1220,
                        _ => Journals.Flies(player) ? 1220 : 1234
                    };
            }
            return story.mPlot.Quest.Of(player) is { State: QuestState.Done } ? 1264
                : story.mCrash.Quest.Of(player) is { State: QuestState.Done } && story.mPlot.Quest.CanStart(player) ? 1180 : 1269;
        }

        public int Answered(Player player, Npc npc, int answer, int page)
        {
            switch (answer)
            {
                case Say.Thanks:
                    _ = Thanks(player);
                    break;
                case Say.Takes:
                    _ = story.mPlot.Quest.Start(player);
                    break;
                case Say.Camp:
                    _ = story.mPlot.Quest.Advance(player, 4);
                    break;
                case Say.Space:
                    _ = Journals.Fly(player, story.mSpace);
                    break;
                case Say.Program:
                    _ = story.mPlot.Quest.Advance(player, 5);
                    break;
            }
            return page;
        }

        private async Task Thanks(Player player)
        {
            if (story.OnCrash(player) == 4 && !await story.mCrash.Quest.Advance(player, 5))
            {
                return;
            }
            await story.mCrash.Quest.Finish(player);
        }
    }
}
