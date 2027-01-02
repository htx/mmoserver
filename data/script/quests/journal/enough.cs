namespace Scripts.Quests.Journal;

/// <summary>
/// "Enough!!": an officer's friend has crashed, a gang has killed him, and the officer wants two gangs taught a lesson, and with a pilot's help the third one in space. One
/// officer of each side: Ceth Laike at the Imperial outpost of Talus, Acun Solari in Tyrena's cantina.
/// </summary>
internal sealed class Enough : Script, IStory
{
    private static readonly TimeSpan mUntilAttacked = TimeSpan.FromSeconds(10);
    private static readonly Spot mBinayreCamp = new("talus", -1622, 618), mFlailCamp = new("corellia", -4737, -1519);

    private sealed record Officer(JournalQuest Quest, Quest Space, string Side, int Talk, ulong Gang, int Number)
    {
        public required int Enemy { get; init; }
        public required int Neutral { get; init; }
        public required int Offer { get; init; }
        public required int Back { get; init; }
        public required int Waits { get; init; }
        public required int Hunting { get; init; }
        public required int InSpace { get; init; }
        public required int Later { get; init; }
    }

    private readonly Attackers mAttackers;
    private readonly Officer[] mOfficers;
    public JournalQuest[] Quests => [.. mOfficers.Select(o => o.Quest)];

    public Enough(Attackers attackers)
    {
        mAttackers = attackers;
        const ulong scalawag = 7803, cutthroat = 10231;
        mOfficers =
        [
            new(Make("c_sink_imp", new("talus", -2449, 3843, 10), new("talus", -2178, 2273), new Hunt(5, 15, "#Binayre"), mBinayreCamp, new Hunt(6, 10, "#flail", .75, true), mFlailCamp),
                new("spacequest/assassinate/c_sink_imp_space"), "imperial", Talks.Ceth, scalawag, 5)
            {
                Enemy = 1332, Neutral = 1334, Offer = 1336, Back = 1350, Waits = 1380, Hunting = 1386, InSpace = 1408, Later = 1430
            },
            new(Make("c_sink_reb", new("corellia", -5463, -930, 10), new("corellia", -5232, -2566), new Hunt(5, 15, "#flail"), mFlailCamp, new Hunt(6, 10, "#Binayre", .75, true), mBinayreCamp),
                new("spacequest/assassinate/c_sink_reb_space"), "rebel", Talks.Acun, cutthroat, 4)
            {
                Enemy = 1112, Neutral = 1114, Offer = 1116, Back = 1130, Waits = 1164, Hunting = 1170, InSpace = 1192, Later = 1214
            }
        ];
    }

    private JournalQuest Make(string name, Spot crash, Spot home, Hunt kill, Spot killThere, Hunt find, Spot findThere) => new(name,
        new Step([0], []) { Way = crash, Goes = true },
        new Step([3], [0]) { Way = home },
        new Step([7], [0, 3, 4]) { Hunts = [kill, find], Ways = [(kill.Task, killThere), (find.Task, findThere)] },
        new Step([7], [0, 3, 4, 5, 6]) { Way = home },
        new Step([8], [0, 3, 4, 5, 6, 7]) { Way = home })
    {
        Ends = [9, 10],
        Reached = (player, step) =>
        {
            _ = Attacked(player, name);
            return false;
        }
    };

    private async Task Attacked(Player player, string name)
    {
        Officer officer = mOfficers.First(o => o.Quest.Name == name);
        await Delay(mUntilAttacked);
        if (player.Exists && !player.IsDead)
        {
            await mAttackers.Attack(player, officer.Gang, officer.Number, 3, 8);
        }
    }

    protected override Task Run()
    {
        foreach (Officer officer in mOfficers)
        {
            Converse(officer.Talk, new OfficersTalk(officer));
        }
        return Task.CompletedTask;
    }

    private sealed class OfficersTalk(Officer officer) : IConversation
    {
        // Another page with the same words: what he can answer when he has done it, and when he can fly besides.
        private const int Done = 1000, Flies = 2000;

        private Quest Quest => officer.Quest.Quest;

        public int Greeting(Player player, Npc npc)
        {
            if (player.Side != officer.Side)
            {
                return player.Side is "rebel" or "imperial" ? officer.Enemy : officer.Neutral;
            }
            return Quest.StepOf(player) switch
            {
                1 => officer.Waits,
                2 => officer.Back,
                3 => officer.Hunting,
                4 => officer.Hunting + Done + (Journals.Flies(player) ? Done : 0),
                5 => officer.InSpace + (officer.Space.Of(player) is { State: QuestState.Done } ? Done : 0),
                _ => Quest.CanStart(player) ? officer.Offer : officer.Later
            };
        }

        public int Answered(Player player, Npc npc, int answer, int page)
        {
            switch (answer)
            {
                case Say.Takes:
                    _ = Quest.Start(player);
                    break;
                case Say.Way:
                    Keeper.ShowWays(player, officer.Quest);
                    break;
                case Say.Camps:
                    _ = Quest.Advance(player, 3);
                    break;
                case Say.Space:
                    _ = IntoSpace(player);
                    break;
                case Say.Reward:
                    _ = Reward(player);
                    break;
            }
            return page;
        }

        private async Task IntoSpace(Player player)
        {
            if (Quest.StepOf(player) == 5 || Quest.StepOf(player) == 4 && await Quest.Advance(player, 5))
            {
                await Journals.Fly(player, officer.Space);
            }
        }

        // Who doesn't fly gets the same.
        private async Task Reward(Player player)
        {
            if (Quest.StepOf(player) == 4 && !await Quest.Advance(player, 5))
            {
                return;
            }
            await Quest.Finish(player);
        }
    }
}
