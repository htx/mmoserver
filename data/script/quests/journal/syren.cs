using System.Numerics;

namespace Scripts.Quests.Journal;

/// <summary>
/// "Secrets of the Syren", the first two parts: a pilot is missing, and both sides and a friend of his look for him. Each has a giver of its own (Veega Madish in Tyrena, Jevan
/// Monsul in Bestine, Tyla Jinn in Theed, who take nobody of another side); the way is the same.
/// </summary>
internal sealed class Syren : Script, IStory
{
    private const int Things = 9;
    private const ulong TyrenasCantina = 2625352, BestinesCantina = 1028644, NarmlesHall = 4635487, Hospital = 9655494, Outpost = 3566196;

    // How long a day of Rori is (its terrain).
    private static readonly TimeSpan mDay = TimeSpan.FromSeconds(4380);
    private static readonly (ulong Kind, int Number, float Nearest, float Furthest)[] mWaves = [(BlackSun.Initiate, 6, 3, 8), (BlackSun.Smuggler, 5, 5, 8), (BlackSun.Minion, 3, 3, 8)];

    /// <summary>One of the three who look for him: the pages of what he says, in the file of his side.</summary>
    private sealed record Seeker(string Key, string Side, int Talk, Spot Home, int Offer, int On, int Found, int AtDoctor, int More, int FromOthers, int Between, int Rebel, int Imperial, int Neutral);

    private static readonly Seeker[] mSeekers =
    [
        new("neu", "neutral", Talks.Tyla, new("naboo", -5182, 4258), 382, 404, 2404, 438, 440, 464, 466, 376, 378, 0),
        new("reb", "rebel", Talks.Veega, new("corellia", -5232, -2566), 161, 193, 2193, 245, 249, 297, 301, 0, 159, 157),
        new("imp", "imperial", Talks.Jevan, new("tatooine", -1404, -3669), 228, 250, 2250, 284, 286, 308, 312, 226, 0, 224)
    ];

    private readonly Attackers mAttackers;
    private readonly HashSet<ulong> mBusy = [];
    private readonly Dictionary<string, (JournalQuest First, JournalQuest Second)> mParts;

    public JournalQuest[] Quests { get; }

    public Syren(Attackers attackers)
    {
        mAttackers = attackers;
        mParts = mSeekers.ToDictionary(s => s.Key, s => (First(s), Second(s)));
        Quests = [.. mParts.Values.SelectMany(p => (JournalQuest[])[p.First, p.Second])];
    }

    private JournalQuest First(Seeker seeker)
    {
        JournalQuest? quest = null;
        return quest = new("c_story1_1_" + seeker.Key,
            new Step([0], []) { Way = new("rori", 0, 2012), Goes = true },
            new Step([1], [0]) { Way = new("rori", -6, 1999, 4), Goes = true },
            new Step([3], [0, 1, 2, 8]) { Way = seeker.Home },
            new Step([4], [0, 1, 2, 3, 8]) { Way = new("tatooine", 3529, -4753) },
            new Step([5], [0, 1, 2, 3, 4, 8]) { Way = new("tatooine", 3292, -4542, 5), Goes = true },
            new Step([7], [0, 1, 2, 3, 4, 5, 6, 8]) { Way = seeker.Home })
        {
            Reached = (player, step) => step switch
            {
                2 => Alone(player, () => Find(player, quest!, 3, "sound/item_electronics_open.snd", Journal.Things.LockedDatapad, Journal.Things.SpiceSample)),
                5 => Alone(player, () => Find(player, quest!, 6, "", Journal.Things.Warning)),
                _ => false
            }
        };
    }

    private JournalQuest Second(Seeker seeker)
    {
        JournalQuest? quest = null;
        return quest = new("c_story1_2_" + seeker.Key,
            new Step([0], []) { Way = new("rori", -5130, -2371) },
            new Step([1], [0]) { Way = new("rori", -2970, 947, 10), Goes = true },
            new Step([6], [0, 1, 2, 3, 4, 5]) { Way = new("rori", 4846, -1084, 10), Goes = true },
            new Step([7], [0, 1, 2, 3, 4, 5, 6]))
        {
            Ends = [8, 9],
            Reached = (player, step) => step == 2 && (mAttackers.Has(player) || Alone(player, () => Ambush(player, quest!))),
            More = (player, progress) => progress.Step == 2 && mAttackers.Has(player) ? JournalQuest.Bits(1) : 0
        };
    }

    // One thing at a time for each.
    private bool Alone(Player player, Func<Task> does)
    {
        _ = Once();
        return true;

        async Task Once()
        {
            if (!mBusy.Add(player.Id))
            {
                return;
            }
            try
            {
                await does();
            }
            finally
            {
                mBusy.Remove(player.Id);
            }
        }
    }

    private async Task Find(Player player, JournalQuest quest, int next, string sound, params int[] things)
    {
        int missing = 0;
        foreach (int thing in things)
        {
            missing += player.Has(Things, thing) ? 0 : 1;
        }
        if (!player.HasRoomFor(missing))
        {
            // he stands there and makes room
            player.Tell("@error_message:inv_full");
            await Delay(TimeSpan.FromSeconds(10));
            return;
        }
        if (!await quest.Quest.Advance(player, next))
        {
            return;
        }
        foreach (int thing in things.Where(t => !player.Has(Things, t)))
        {
            player.Give(Things, thing);
        }
        if (sound != "")
        {
            player.Play(sound);
        }
    }

    // Three waves. Who dies there or runs away has lost the trail, and is told of it again where he was told first.
    private async Task Ambush(Player player, JournalQuest quest)
    {
        foreach ((ulong kind, int number, float nearest, float furthest) in mWaves)
        {
            Task<bool> fight = mAttackers.Attack(player, kind, number, nearest, furthest);
            quest.Quest.ShowTasks(player);
            if (!await fight)
            {
                if (player.Exists && player.IsConnected)
                {
                    await quest.Quest.Fail(player);
                }
                return;
            }
        }
        await Find(player, quest, 3, "", Journal.Things.BlackSunDatapad);
    }

    //=========================
    // who speaks
    //=========================

    protected override async Task Run()
    {
        foreach (Seeker seeker in mSeekers)
        {
            Converse(seeker.Talk, new SeekersTalk(this, seeker));
        }
        Converse(Talks.Vang, new DoctorsTalk(this));
        Converse(Talks.Kaila, new KailasTalk(this));
        Converse(Talks.Tovar, new ChemistsTalk(this));
        switch (World.Planet)
        {
            case "corellia":
                await Stands(TyrenasCantina, 9);
                await Put(People.Veega, TyrenasCantina + 6, new(5.2f, -.89f, -16.5f), "Veega Madish", 0, true);
                break;
            case "tatooine":
                await Stands(BestinesCantina, 9);
                await Put(People.Jevan, BestinesCantina + 7, new(4.6f, -.89f, 17.3f), "Jevan Monsul", MathF.PI, true);
                await Stands(Hospital, 3);
                await Put(People.Vang, Hospital + 2, new(-9.2f, .2f, 2.8f), "Doctor Edvar Vang", MathF.PI / 2);
                break;
            case "rori":
                await Stands(Outpost, 15);
                await Put(People.Tovar, Outpost + 15, new(1.5f, -12, 117.5f), "Tovar Blackmoor", MathF.PI);
                await Stands(NarmlesHall, 6);
                await Nights();
                break;
        }
    }

    private async Task<Npc?> Put(int who, ulong room, Vector3 at, string name, float facing = 0, bool sign = false)
    {
        Npc? npc = await Spawn((ulong)who, new Place(room, at) { Calm = true, Name = name, Facing = facing });
        if (npc != null && sign)
        {
            npc.HasQuest = true;
        }
        return npc;
    }

    // "between dusk and dawn"
    private async Task Nights()
    {
        Npc? kaila = null;
        while (true)
        {
            bool dark = World.IsNight(mDay);
            if (dark && kaila is not { Exists: true })
            {
                kaila = await Put(People.Kaila, NarmlesHall + 4, new(4.2f, 1, -13), "Kaila Min");
            }
            else if (!dark && kaila != null)
            {
                kaila.Destroy();
                kaila = null;
            }
            await Delay(TimeSpan.FromSeconds(15));
        }
    }

    private JournalQuest? On(Player player, int step, bool second) =>
        mParts.Values.Select(p => second ? p.Second : p.First).FirstOrDefault(q => q.Quest.StepOf(player) == step);

    private sealed class SeekersTalk(Syren syren, Seeker seeker) : IConversation
    {
        private JournalQuest First => syren.mParts[seeker.Key].First;
        private JournalQuest Second => syren.mParts[seeker.Key].Second;

        // He has changed sides since: what he knows from another seeker counts here.
        private bool KnowsFromOthers(Player player) =>
            syren.mParts.Any(p => p.Key != seeker.Key && (p.Value.First.Quest.StepOf(player) == 6 || p.Value.First.Quest.Of(player) is { State: QuestState.Done })) && First.Quest.Of(player) == null;

        public int Greeting(Player player, Npc npc)
        {
            if (player.Side != seeker.Side)
            {
                return player.Side switch { "rebel" => seeker.Rebel, "imperial" => seeker.Imperial, _ => seeker.Neutral };
            }
            return First.Quest.StepOf(player) switch
            {
                1 or 2 => seeker.On,
                3 => seeker.Found,
                4 or 5 => seeker.AtDoctor,
                6 => seeker.More,
                _ when Second.Quest.StepOf(player) > 0 || Second.Quest.Of(player) is { State: QuestState.Done } => seeker.Between,
                _ when First.Quest.Of(player) is { State: QuestState.Done } && Second.Quest.CanStart(player) => seeker.More,
                _ when KnowsFromOthers(player) => seeker.FromOthers,
                _ => First.Quest.CanStart(player) ? seeker.Offer : seeker.Between
            };
        }

        public int Answered(Player player, Npc npc, int answer, int page)
        {
            switch (answer)
            {
                case Say.Takes:
                    _ = First.Quest.Start(player);
                    break;
                case Say.Way:
                    Keeper.ShowWays(player, First);
                    break;
                case Say.Decoded:
                    _ = Carried.TakeOne(player, Journal.Things.LockedDatapad);
                    _ = First.Quest.Advance(player, 4);
                    break;
                case Say.Next:
                    _ = Next(player);
                    break;
            }
            return page;
        }

        private async Task Next(Player player)
        {
            foreach (JournalQuest first in syren.mParts.Values.Select(p => p.First).Where(q => q.Quest.StepOf(player) == 6))
            {
                await first.Quest.Finish(player);
            }
            await Carried.TakeOne(player, Journal.Things.Warning);
            await Second.Quest.Start(player);
        }
    }

    private sealed class DoctorsTalk(Syren syren) : IConversation
    {
        public int Greeting(Player player, Npc npc) => syren.On(player, 4, false) != null ? 718 : syren.On(player, 5, false) != null ? 740 : 742;

        public int Answered(Player player, Npc npc, int answer, int page)
        {
            if (answer == Say.Doctor && syren.On(player, 4, false) is { } quest)
            {
                _ = Carried.TakeOne(player, Journal.Things.SpiceSample);
                _ = quest.Quest.Advance(player, 5);
            }
            return page;
        }
    }

    private sealed class KailasTalk(Syren syren) : IConversation
    {
        public int Greeting(Player player, Npc npc) => syren.On(player, 1, true) != null ? 2025 : 25;

        public int Answered(Player player, Npc npc, int answer, int page)
        {
            if (answer == Say.Kaila && syren.On(player, 1, true) is { } quest)
            {
                _ = quest.Quest.Advance(player, 2);
            }
            return page;
        }
    }

    private sealed class ChemistsTalk(Syren syren) : IConversation
    {
        public int Greeting(Player player, Npc npc) => (syren.On(player, 4, true) ?? syren.On(player, 3, true)) != null ? 4 : 0;

        public int Answered(Player player, Npc npc, int answer, int page)
        {
            if (answer == Say.Schematic)
            {
                _ = Give(player);
            }
            return page;
        }

        private async Task Give(Player player)
        {
            // who came another way than by the door
            if (syren.On(player, 3, true) is { } early && !await early.Quest.Advance(player, 4))
            {
                return;
            }
            if (syren.On(player, 4, true) is { } quest && await quest.Quest.Finish(player))
            {
                await Carried.TakeOne(player, Journal.Things.BlackSunDatapad);
            }
        }
    }
}

/// <summary>Kinds of the Black Sun's people (non_persistent_npcs).</summary>
internal static class BlackSun
{
    public const ulong Initiate = 19504, Smuggler = 19505, Minion = People.BlackSunMinion;
}
