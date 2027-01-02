using System.Numerics;

namespace Scripts.Quests.Journal;

/// <summary>
/// A defector of each side, who doesn't come along but has a phrase to be taken to the other one's base within twenty minutes. On the way hirelings attack three times, where the
/// courier is when the time has come.
/// </summary>
internal sealed class Defectors : Script, IStory
{
    private const int Time = 12, Happened = 90;
    private static readonly TimeSpan mLimit = TimeSpan.FromMinutes(20), mLook = TimeSpan.FromSeconds(2);

    // After how many seconds (at least, at most), how many, how near; and the task of the journal that says so.
    private static readonly (int From, int To, int Number, float Nearest, float Furthest, int Task)[] mAmbushes = [(100, 150, 5, 3, 5, 11), (340, 380, 4, 3, 8, 5), (790, 850, 8, 2, 8, 3)];

    private sealed record Defector(JournalQuest Quest, string Side, string Against, ulong Hirelings, int Giver, int Himself, int Goal)
    {
        // what the three say
        public required int Mine { get; init; }
        public required int Enemy { get; init; }
        public required int Neutral { get; init; }
        public required int OnHisWay { get; init; }
        public required int Again { get; init; }
        public required int Nothing { get; init; }
        public required (int Meets, int Told, int Other) Says { get; init; }
        public required (int Arrives, int Other) Hears { get; init; }
    }

    private readonly Attackers mAttackers;
    private readonly Defector[] mDefectors;
    public JournalQuest[] Quests => [.. mDefectors.Select(d => d.Quest)];

    public Defectors(Attackers attackers)
    {
        mAttackers = attackers;
        mDefectors =
        [
            new(Make("c_impdefector", new("corellia", -4296, 3801, 8), new("corellia", -6530, 5980)), "rebel", "imperial", People.HirelingOfTheEmpire, Talks.Jom, Talks.ImperialDefector, Talks.Teslo)
            {
                Mine = 550, Enemy = 572, Neutral = 574, OnHisWay = 588, Again = 590, Nothing = 600, Says = (58, 72, 74), Hears = (53, 79)
            },
            new(Make("c_rebdefector", new("naboo", 4653, -4412, 10), new("naboo", 2447, -3895)), "imperial", "rebel", People.HirelingOfTheRebels, Talks.Jaek, Talks.RebelDefector, Talks.Allard)
            {
                Mine = 496, Enemy = 518, Neutral = 520, OnHisWay = 534, Again = 536, Nothing = 546, Says = (800, 814, 816), Hears = (850, 876)
            }
        ];
    }

    private static JournalQuest Make(string name, Spot hiding, Spot goal) => new(name,
        new Step([0], []) { Way = hiding, Goes = true },
        new Step([1], [0]) { Way = hiding },
        new Step([6, Time], [0, 1]) { Way = goal })
    {
        Ends = [7, 8, 9],
        At = (player, step) =>
        {
            if (step == 3 && new Quest(name).Of(player) is { Waiting: true } quest)
            {
                quest.Quest.ShowTime(player, Time, "@quest/groundquests:timer_timertext", quest.WaitUntil - DateTimeOffset.UtcNow);
            }
        },
        More = (_, quest) => quest.Step == 3 ? mAmbushes.Take(quest.Counted(Happened)).Aggregate(0, (all, a) => all | JournalQuest.Bits(a.Task)) : 0
    };

    protected override async Task Run()
    {
        foreach (Defector one in mDefectors)
        {
            Converse(one.Giver, new GiversTalk(one));
            Converse(one.Himself, new HisTalk(one));
            Converse(one.Goal, new GoalsTalk(one));
        }
        On("quest_wait_over", e =>
        {
            if (mDefectors.FirstOrDefault(d => d.Quest.Name == e.Text("quest")) is { } late && late.Quest.Quest.StepOf(new Player(e.Subject)) == 3)
            {
                _ = late.Quest.Quest.Fail(new Player(e.Subject));
            }
        });
        _ = Arrive();
        while (true)
        {
            await Delay(mLook);
            foreach (Player player in World.Players.Where(p => p.IsReady && QuestBook.IsReady(p) && !p.IsDead && !p.IsIncapacitated && p.Parent == 0 && !mAttackers.Has(p)))
            {
                foreach (Defector one in mDefectors)
                {
                    Pursue(player, one);
                }
            }
        }
    }

    private async Task Arrive()
    {
        const ulong hideout = 8555470, retreat = 1418871, hotel = 1717465;
        switch (World.Planet)
        {
            case "corellia":
                await Spawn(People.ImperialDefector, new Place(0, OnGround(-4296, 3801)) { Calm = true });
                await Stands(hideout, 4);
                await Spawn(People.Teslo, new Place(hideout + 1, new Vector3(6, 1, 17)) { Calm = true, Name = "Teslo Ten'doora", Facing = MathF.PI });
                break;
            case "naboo":
                await Spawn(People.RebelDefector, new Place(0, OnGround(4653, -4412)) { Calm = true });
                await Stands(retreat, 4);
                await Spawn(People.Allard, new Place(retreat + 1, new Vector3(6, .2f, -13.2f)) { Calm = true, Name = "Lt. Allard Lissara" });
                await Stands(hotel, 8);
                if (await Spawn(People.Jaek, new Place(hotel + 8, new Vector3(-6.4f, 1.6f, -16)) { Calm = true, Name = "Jaek Vercet" }) is { } jaek)
                {
                    jaek.HasQuest = true;
                }
                break;
        }
    }

    private static Vector3 OnGround(float x, float z) => new(x, World.GroundHeight(x, z), z);

    // The moment within its span is one's own, the same after a planet's change.
    private void Pursue(Player player, Defector one)
    {
        if (one.Quest.Quest.Of(player) is not { State: QuestState.Active, Step: 3, Waiting: true } quest || quest.Counted(Happened) is var number && number >= mAmbushes.Length)
        {
            return;
        }
        var ambush = mAmbushes[number];
        TimeSpan gone = mLimit - (quest.WaitUntil - DateTimeOffset.UtcNow);
        if (gone.TotalSeconds < ambush.From + (int)((player.Id + (ulong)quest.TimesTaken * 17 + (ulong)number * 31) % (ulong)(ambush.To - ambush.From)))
        {
            return;
        }
        one.Quest.Quest.Count(player, Happened);
        one.Quest.Quest.ShowTasks(player);
        player.Tell(one.Quest.Says("quest_task_completed", ambush.Task));
        _ = mAttackers.Attack(player, one.Hirelings, ambush.Number, ambush.Nearest, ambush.Furthest);
    }

    private sealed class GiversTalk(Defector one) : IConversation
    {
        public int Greeting(Player player, Npc npc)
        {
            Quest quest = one.Quest.Quest;
            return player.Side == one.Against ? one.Enemy
                : quest.StepOf(player) > 0 ? one.OnHisWay
                : !quest.CanStart(player) ? one.Nothing
                : quest.Of(player) is { TimesDone: > 0 } ? one.Again
                : player.Side == one.Side ? one.Mine : one.Neutral;
        }

        public int Answered(Player player, Npc npc, int answer, int page)
        {
            if (answer == Say.Takes)
            {
                _ = one.Quest.Quest.Start(player);
            }
            return page;
        }
    }

    private sealed class HisTalk(Defector one) : IConversation
    {
        public int Greeting(Player player, Npc npc) => one.Quest.Quest.StepOf(player) switch { 1 or 2 => one.Says.Meets, 3 => one.Says.Told, _ => one.Says.Other };

        public int Answered(Player player, Npc npc, int answer, int page)
        {
            if (answer == Say.Code)
            {
                _ = Hurry(player);
            }
            return page;
        }

        private async Task Hurry(Player player)
        {
            if (one.Quest.Quest.StepOf(player) is 1 or 2 && await one.Quest.Quest.Advance(player, 3))
            {
                one.Quest.Quest.Wait(player, mLimit);
                one.Quest.Quest.ShowTime(player, Time, "@quest/groundquests:timer_timertext", mLimit);
            }
        }
    }

    private sealed class GoalsTalk(Defector one) : IConversation
    {
        public int Greeting(Player player, Npc npc) => one.Quest.Quest.StepOf(player) == 3 ? one.Hears.Arrives : one.Hears.Other;

        public int Answered(Player player, Npc npc, int answer, int page)
        {
            if (answer == Say.Right)
            {
                _ = one.Quest.Quest.Finish(player);
            }
            return page;
        }
    }
}
