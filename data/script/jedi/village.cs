using System.Numerics;

namespace Scripts.Jedi;

/// <summary>
/// The Village of Aurilia on Dathomir (docs/VILLAGE.md): the mist around it, who lives in it in which phase, what they say when they have no work, Paemos and Noldan,
/// and the elder. The work of each phase is in phase1.cs to phase4.cs.
/// </summary>
[Script]
public sealed class Village : Script
{
    private static readonly Vector3 mMiddle = new(5300, 78.5f, -4130);
    private const float Mist = 290;
    // The scenery of a phase hangs on a fire pit: its huts, walls, cots and smoke are where this one is (the client's fs_village_phase1 and 2).
    private static readonly Vector3 mFirePit = new(5300.6f, 78.5f, -4157.2f);
    // Jamilla Tabadi, in the science outpost.
    private static readonly Vector3 mOutpost = new(-93, 0, -1615);

    private readonly HashSet<ulong> mInside = [];
    private readonly HashSet<ulong> mWelcomed = [];
    private PhaseStage? mStage;

    protected override async Task Run()
    {
        while (!Force.IsReady)
        {
            await Delay(TimeSpan.FromSeconds(1));
        }
        World.KeepClear(mMiddle);
        Elder elder = new();
        foreach (int talk in (int[])[Talks.Elder, Talks.Elder1, Talks.Elder2, Talks.Elder3, Talks.Elder4])
        {
            Converse(talk, elder);
        }
        Paemos paemos = new();
        Start(paemos);
        Converse(Talks.Paemos, paemos);
        Noldan noldan = new();
        Start(noldan);
        Converse(Talks.Noldan, noldan);
        foreach (int talk in (int[])[Talks.Sarguillo2, Talks.Quharek4, Talks.Father, Talks.Planter, Talks.Child, Talks.Trader, Talks.Farmer])
        {
            Converse(talk, new Chat());
        }
        Woman woman = new();
        Converse(Talks.Woman, woman);
        foreach (Script work in (Script[])[new Patrols(), new Rescue(), new Medicine(), new SensorArray(), new Raids(), new Surveys(), new Project(), new Commanders(), new Assault()])
        {
            Start(work);
        }

        On("village_phase", _ => Begin());
        On("player_left_zone", e => { mInside.Remove(e.Subject); mWelcomed.Remove(e.Subject); });
        Begin();
        while (true)
        {
            await Delay(TimeSpan.FromSeconds(1));
            foreach (Player player in World.Players.Where(p => p.IsReady && QuestBook.IsReady(p)))
            {
                LookAtMist(player);
                if (Force.Way.StepOf(player) == Force.Travels && !mWelcomed.Contains(player.Id) && player.Parent == 0 && Vector3.Distance(player.WorldPosition with { Y = 0 }, mOutpost) < 45)
                {
                    mWelcomed.Add(player.Id);
                    _ = Welcome(player, woman);
                }
            }
        }
    }

    private void Begin()
    {
        if (mStage != null)
        {
            End(mStage);
        }
        mStage = new PhaseStage(Force.Phase, mFirePit);
        Start(mStage);
        Log($"the Village is in phase {Force.Phase}");
    }

    // "A wall of mist blocks your path", for whom nobody has sent; and nobody brings a fight along.
    private void LookAtMist(Player player)
    {
        Vector3 at = player.WorldPosition;
        Vector2 off = new(at.X - mMiddle.X, at.Z - mMiddle.Z);
        if (off.Length() > Mist)
        {
            mInside.Remove(player.Id);
            return;
        }
        if (mInside.Contains(player.Id))
        {
            return;
        }
        bool welcome = Force.IsWelcome(player);
        if (welcome && !player.InCombat)
        {
            mInside.Add(player.Id);
            return;
        }
        Vector2 back = (off.Length() < 1 ? Vector2.UnitX : Vector2.Normalize(off)) * (Mist + 15);
        float x = mMiddle.X + back.X, z = mMiddle.Z + back.Y;
        player.Move(0, new Vector3(x, World.GroundHeight(x, z), z));
        player.Tell(Force.Say("base_player", welcome ? "fs_village_no_combat" : "fs_village_unavailable"));
    }

    // "I was told you would be looking for me"
    private async Task Welcome(Player player, Woman talk)
    {
        Vector3 at = player.WorldPosition + new Vector3(6, 0, 2);
        if (await Spawn(People.Woman, new Place(player.Parent, at with { Y = World.GroundHeight(at.X, at.Z) }) { Calm = true, For = player }) is not { } woman)
        {
            return;
        }
        talk.Mine[woman.Id] = player.Id;
        woman.Face(player);
        woman.Say(new Message(Force.Intro, "woman_greeting") { Target = player.Name }, player);
        await WaitEvent("conversation_ended", woman.Id, TimeSpan.FromMinutes(3));
        await Delay(TimeSpan.FromSeconds(3));
        player.Tell(Force.Say(Force.Intro, "woman_leave"));
        talk.Mine.Remove(woman.Id);
        woman.Destroy();
    }

    private sealed class Woman : IConversation
    {
        public Dictionary<ulong, ulong> Mine { get; } = [];
        public int Greeting(Player player, Npc npc) => Mine.GetValueOrDefault(npc.Id) == player.Id ? 1 : 3;

        public int Answered(Player player, Npc npc, int answer, int page)
        {
            player.AddWaypoint(Force.VillageWaypoint, Force.Village, World.Planet);
            return page;
        }
    }

    /// <summary>People who only talk.</summary>
    private sealed class Chat : IConversation
    {
        public int Greeting(Player player, Npc npc) => 1;
    }

    /// <summary>Whoever comes to him has arrived. He has another crystal for those who have lost theirs.</summary>
    private sealed class Elder : IConversation
    {
        private const int HasOne = 90, Here = 91;
        private const int Lost = 301;

        public int Greeting(Player player, Npc npc)
        {
            if (Force.Way.StepOf(player) == Force.Travels)
            {
                _ = Arrive(player);
            }
            return 1;
        }

        private static async Task Arrive(Player player)
        {
            if (await Force.Way.Finish(player))
            {
                player.RemoveWaypoint(Force.VillageWaypoint);
            }
        }

        public int Answered(Player player, Npc npc, int answer, int page)
        {
            if (answer != Lost)
            {
                return page;
            }
            if (player.Has(Force.Family, Things.Crystal))
            {
                return HasOne;
            }
            if (!player.HasRoomFor(1))
            {
                player.Tell(Force.Say("error_message", "inv_full"));
                return 0;
            }
            _ = player.Receive(Force.Family, Things.Crystal);
            return Here;
        }
    }
}

/// <summary>Who and what is in the Village as long as a phase lasts.</summary>
internal sealed class PhaseStage(int phase, Vector3 firePit) : Script
{
    private sealed record Spot(int Who, float X, float Z, float Facing = 0);

    // Players' guides, September to December 2004, for all who give work; the others are ours. The first two are the client's own places for the droids' tent and the array.
    private static readonly Dictionary<int, Spot[]> mPeople = new()
    {
        [0] =
        [
            new(People.Paemos, 5304, -4151, 1), new(People.Noldan, 5311, -4139, 3.6f)
        ],
        [1] =
        [
            new(People.Elder1, 5306, -4145, 3), new(People.Captain1, 5313, -4161, 0.5f), new(People.Whip, 5283, -4226), new(People.Medic1, 5391, -4075, 3), new(People.Quharek1, 5373, -4181, 5),
            new(People.Droid, 5386, -4080, 3), new(People.Droid, 5394, -4082, 3), new(People.Droid, 5380, -4085, 3),
            new(People.Farmer, 5265, -4160), new(People.Villager1, 5290, -4135, 2), new(People.Villager2, 5272, -4172, 4), new(People.Villager4, 5330, -4180, 1), new(People.Villager5, 5340, -4130, 3),
            new(People.Villager6, 5300, -4200, 2), new(People.Wounded1, 5389, -4078, 3), new(People.Wounded2, 5384, -4083, 3), new(People.Wounded1, 5383, -4078, 3)
        ],
        [2] =
        [
            new(People.Elder2, 5306, -4145, 3), new(People.Captain2, 5313, -4161, 0.5f), new(People.Whip, 5283, -4226), new(People.Dageerin2, 5238, -4189, 1), new(People.Eozlin, 5200, -4141, 1),
            new(People.Quharek2, 5247, -4032, 3), new(People.Lifter2, 5193, -4196, 1),
            new(People.Farmer, 5265, -4160), new(People.Villager1, 5290, -4135, 2), new(People.Villager2, 5272, -4172, 4), new(People.Villager3, 5298, -4182, 1), new(People.Villager4, 5330, -4180, 1),
            new(People.Villager5, 5243, -4030, 3), new(People.Villager6, 5253, -4029, 3)
        ],
        [3] =
        [
            new(People.Elder3, 5306, -4145, 3), new(People.Captain3, 5313, -4161, 0.5f), new(People.Dageerin3, 5238, -4189, 1), new(People.Eozlin, 5200, -4141, 1), new(People.Whip, 5283, -4226),
            new(People.Quharek3, 5292, -4108, 3), new(People.Lifter3, 5193, -4196, 1),
            new(People.Farmer, 5265, -4160), new(People.Villager1, 5290, -4135, 2), new(People.Villager2, 5272, -4172, 4), new(People.Villager3, 5298, -4182, 1), new(People.Villager4, 5330, -4180, 1),
            new(People.Villager5, 5286, -4102, 3), new(People.Villager6, 5298, -4101, 4)
        ],
        [4] =
        [
            new(People.Elder4, 5306, -4145, 3), new(People.Captain4, 5313, -4161, 0.5f), new(People.Medic4, 5159, -4113, 1.5f), new(People.Engineer, 5389, -4122, 5), new(People.Quharek4, 5292, -4108, 3),
            new(People.Whip, 5283, -4226), new(People.Droid, 5163, -4117, 1.5f), new(People.Droid, 5163, -4108, 1.5f),
            new(People.Farmer, 5265, -4160), new(People.Villager1, 5290, -4135, 2), new(People.Villager4, 5330, -4180, 1), new(People.Wounded2, 5157, -4119, 1.5f)
        ]
    };

    // What is shouted, sighed and said about: a text file of quest/force_sensitive, how many it has, and who says it.
    private static readonly Dictionary<int, (string File, int Texts, int[] Who)[]> mWords = new()
    {
        [1] = [("fs_panicked", 20, [People.Villager5, People.Villager6]), ("fs_lamentations", 10, [People.Wounded1]), ("fs_sick", 7, [People.Wounded2])],
        [2] = [("fs_wall_repair", 8, [People.Villager5, People.Villager6])],
        [3] = [("fs_shield_repair", 12, [People.Villager5, People.Villager6])],
        [4] = [("fs_panicked", 20, [People.Villager4]), ("fs_lamentations", 10, [People.Wounded2])]
    };

    protected override async Task Run()
    {
        Put($"object/static/structure/general/shared_fs_village_fire_pit_p{(phase == 1 ? 1 : 2)}.iff", ("", ""), new Place(0, firePit));
        if (phase >= 3)
        {
            // what the crafters of the third phase build, half done and then whole; where: our own choice, beside Quharek
            float x = 5282, z = -4096;
            Put($"object/static/structure/general/shared_ins_shield_generator{(phase == 3 ? "_stage2" : "")}.iff", ("", ""), new Place(0, new Vector3(x, World.GroundHeight(x, z), z)));
        }
        List<(int Who, Npc Npc)> here = [];
        foreach (Spot spot in mPeople[0].Concat(mPeople[phase]))
        {
            if (await Spawn((ulong)spot.Who, new Place(0, new Vector3(spot.X, World.GroundHeight(spot.X, spot.Z), spot.Z)) { Calm = true, Facing = spot.Facing }) is { } npc)
            {
                here.Add((spot.Who, npc));
            }
        }
        while (true)
        {
            await Delay(TimeSpan.FromSeconds(15 + Random.Shared.Next(20)));
            (string file, int texts, int[] who) = mWords[phase][Random.Shared.Next(mWords[phase].Length)];
            if (World.Players.Any(p => Vector3.Distance(p.WorldPosition, firePit) < 250) && here.Where(h => who.Contains(h.Who)).ToArray() is { Length: > 0 } speakers)
            {
                speakers[Random.Shared.Next(speakers.Length)].Npc.Say($"@quest/force_sensitive/{file}:fs_response{Random.Shared.Next(texts) + 1:00}");
            }
        }
    }
}

/// <summary>Paemos: "Allow me to help you understand your experiences", which turns those of professions into those of the Force.</summary>
internal sealed class Paemos : Script, IConversation
{
    private static readonly string[] mTypes = ["fs_combat", "fs_reflex", "fs_crafting", "fs_senses"];

    private const int Welcome = 1, TooCloudy = 2, Ready = 5;
    private const int LastType = 304, AskReady = 305, Free = 306;

    private Dictionary<string, List<(string Type, int Id, int Ratio)>> mRatios = [];
    private Dictionary<string, int> mIds = [];

    protected override async Task Run()
    {
        foreach (Row row in await Db.Query($"SELECT f.force_type, f.xp_type, x.id, f.ratio FROM {Db.Table("force_experience")} f INNER JOIN {Db.Table("xp_types")} x ON (x.xp_type = f.xp_type) ORDER BY f.force_type, f.ratio, f.xp_type"))
        {
            mRatios.TryAdd(row.Text(0), []);
            mRatios[row.Text(0)].Add((row.Text(1), row.Int(2), row.Int(3)));
        }
    }

    public int Greeting(Player player, Npc npc) => Force.IsWelcome(player) && QuestBook.IsReady(player) ? Welcome : TooCloudy;

    // Branches for nothing were for those who had mastered professions before Publish 9: nobody here.
    public bool Offers(Player player, Npc npc, int answer) => answer != Free;

    public int Answered(Player player, Npc npc, int answer, int page)
    {
        if (answer == AskReady)
        {
            string[] ready = [.. Box.All.Where(b => Noldan.MayLearn(player, b)).Select(b => $"@skl_n:{b.Skill}")];
            if (ready.Length == 0)
            {
                player.Tell(Force.Say(Force.Utils, "no_available_branches"));
                return 0;
            }
            _ = Choose(player, $"@{Force.Utils}:branch_select_title", "@skill_teacher:msg2_2", ready);
            return 0;
        }
        if (answer is > 300 and <= LastType)
        {
            _ = Convert(player, mTypes[answer - 301]);
        }
        return page;
    }

    // First from what, then how much: the client's window for moving something from one side to the other has the ratio built in.
    private async Task Convert(Player player, string into)
    {
        (string Type, int Id, int Ratio)[] from = [.. mRatios.GetValueOrDefault(into, []).Where(r => player.Experience(r.Type) >= r.Ratio)];
        if (from.Length == 0)
        {
            player.Tell(Force.Say(Force.Utils, "convert_not_enough_for_conversion"));
            return;
        }
        if (await Choose(player, $"@{Force.Utils}:xp_transfer_prompt", $"@exp_n:{into}", from.Select(r => $"@exp_n:{r.Type}")) is not { } chosen)
        {
            return;
        }
        (string type, int id, int ratio) = from[chosen];
        int has = player.Experience(type), had = player.Experience(into);
        Window window = new Window("Script.transfer")
            .On("", Window.Ok, ("transaction.txtInputFrom", "Text"), ("transaction.txtInputTo", "Text")).On("", Window.Cancelled)
            .Set("bg.caption.lblTitle", "Text", $"@{Force.Utils}:xp_transfer_prompt").Set("Prompt.lblPrompt", "Text", $"@exp_n:{type}")
            .Set("transaction.lblFrom", "Text", $"@exp_n:{type}").Set("transaction.lblTo", "Text", $"@exp_n:{into}")
            .Set("transaction.lblStartingFrom", "Text", has).Set("transaction.lblStartingTo", "Text", had)
            .Set("transaction.txtInputFrom", "Text", has).Set("transaction.txtInputTo", "Text", had)
            .Set("transaction", "ConversionRatioFrom", ratio).Set("transaction", "ConversionRatioTo", 1);
        if (await Show(player, window) is not { Event: 0 } answer)
        {
            return;
        }
        int gives = has - answer.Int(0);
        if (gives <= 0)
        {
            return;
        }
        if (gives < ratio)
        {
            player.Tell(Force.Say(Force.Utils, "convert_allocate_more_xp"));
            return;
        }
        // What he has earned just now may not be in the database yet: it is asked a few times.
        for (int i = 0; i < 4; i++)
        {
            if (await Db.Query($"SELECT {Db.Table("sf_ForceConvert")}({player.Id}, {type}, {gives}, {into})") is [Row row, ..] && row.Text(0).Split(' ') is [var taken, var given] && given != "0")
            {
                player.ExperienceTaken(id, int.Parse(taken));
                player.ExperienceGiven(into, int.Parse(given));
                player.Tell(new Message(Force.Utils, "xp_convert_lose") { Number = int.Parse(taken), OtherKey = ("exp_n", type) });
                Log($"player {player.Id} turns {taken} {type} into {given} {into}");
                return;
            }
            await Delay(TimeSpan.FromSeconds(1));
        }
        player.Tell(Force.Say(Force.Utils, player.Experience(into) >= 5100000 ? "convert_at_fs_skill_cap" : "convert_not_enough_xp"));
    }
}

/// <summary>Noldan trains whoever has unlocked a branch and turned enough of his experience.</summary>
internal sealed class Noldan : Script, IConversation
{
    private const int Hello = 1, NothingNow = 4, Stranger = 5;
    private const int LearnNow = 301;

    protected override Task Run() => Task.CompletedTask;

    /// <summary>All but the experience and the points.</summary>
    public static bool MayLearn(Player player, Box box)
    {
        if (player.HasSkill(box.Skill) || !box.Needs.All(player.HasSkill))
        {
            return false;
        }
        Branch[] branches = [.. Branch.All.Where(b => box.Skill.StartsWith($"force_sensitive_{b.Tree}_"))];
        return branches.Any(b => (box.Skill == b.Novice || box.Skill == b.Master || box.Skill.StartsWith(b.Skill)) && Force.IsUnlocked(player, b));
    }

    public int Greeting(Player player, Npc npc) => Force.IsWelcome(player) && QuestBook.IsReady(player) ? Hello : Stranger;

    public int Answered(Player player, Npc npc, int answer, int page)
    {
        if (answer == 0)
        {
            return page;                                            // back
        }
        Box[] boxes = [.. Box.All.Where(b => MayLearn(player, b) && (answer != LearnNow || player.Experience(b.Experience) >= b.Cost))];
        if (boxes.Length == 0)
        {
            return NothingNow;
        }
        _ = Teach(player, boxes, answer == LearnNow);
        return page;
    }

    private async Task Teach(Player player, Box[] boxes, bool now)
    {
        int? chosen = await Choose(player, "@skill_teacher:skill_terminal_title", now ? "@skill_teacher:msg2_1" : "@skill_teacher:msg2_2", boxes.Select(b => $"@skl_n:{b.Skill}"));
        if (chosen is not { } number || !now)
        {
            return;
        }
        Box box = boxes[number];
        if (!MayLearn(player, box) || player.Experience(box.Experience) < box.Cost)
        {
            return;
        }
        if (player.SkillPointsLeft < box.Points)
        {
            player.Tell(new Message("skill_teacher", "nsf_skill_pts") { Number = box.Points, OtherKey = ("skl_n", box.Skill) });
            return;
        }
        if (!player.Teach(box.Skill, true))
        {
            player.Tell(new Message("skill_teacher", "prose_train_failed") { OtherKey = ("skl_n", box.Skill) });
        }
    }
}
