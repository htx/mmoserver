using System.Numerics;

namespace Scripts.Quests.Hero;

/// <summary>
/// Which of the five has stolen it? The client's texts are six statements: the captain says that two of the
/// five lie, and each of the five accuses, excuses or calls others liars. Filled in as here, only one
/// answer fits. Who says which, and what they are called, is another each time.
/// </summary>
internal sealed class Liars
{
    /// <summary>What a smuggler says of the others, by the number of the client's text (others_1 to others_5; 0: the captain).</summary>
    public sealed record Statement(int Text, string Target = "", string You = "", string Other = "");

    private const int Thief = 3;

    // By the numbers of their texts, from 1.
    private readonly string[] mNames;
    private readonly bool mTurned;                              // the two of "either ... or" the other way round

    /// <summary>The five, in the order they stand and are listed.</summary>
    public IReadOnlyList<string> Names { get; }

    public Liars(IReadOnlyList<string> names, Random dice)
    {
        mNames = [.. names.Take(5)];
        dice.Shuffle(mNames);
        string[] listed = [.. mNames];
        dice.Shuffle(listed);
        Names = listed;
        mTurned = dice.Next(2) == 0;
    }

    public bool IsThief(string name) => name == mNames[Thief - 1];

    public Statement Of(string name)
    {
        string Who(int number) => mNames[number - 1];
        (string one, string two) = mTurned ? (Who(2), Who(1)) : (Who(1), Who(2));
        int text = Array.IndexOf(mNames, name) + 1;
        return text switch
        {
            1 => new(1, Other: Who(5)),                         // neither he nor I
            2 => mTurned ? new(2, Who(1), Other: Who(3)) : new(2, Who(3), Other: Who(1)),       // it is one of them
            3 => new(3, one, Other: two),                       // both of them lie
            4 => new(4, Who(3), two, one),                      // he lies, and one of the other two
            5 => new(5, Other: Who(4)),                         // whatever he says is a lie
            _ => new(0)
        };
    }

    /// <summary>Everybody who can be the thief if exactly two of the five lie, and only those: for the tests.</summary>
    public IReadOnlyList<string> Suspects()
    {
        List<string> suspects = [];
        foreach (string thief in Names)
        {
            foreach (string first in Names)
            {
                foreach (string second in Names.SkipWhile(n => n != first).Skip(1))
                {
                    bool Lies(string who) => who == first || who == second;
                    bool IsTrue(string who) => Of(who) switch
                    {
                        { Text: 1 } s => thief != who && thief != s.Other,
                        { Text: 2 } s => thief == s.Target || thief == s.Other,
                        { Text: 3 } s => Lies(s.Target) && Lies(s.Other),
                        { Text: 4 } s => Lies(s.Target) && Lies(s.Other) != Lies(s.You),
                        { Text: 5 } s => Lies(s.Other),
                        _ => true
                    };
                    if (Names.All(n => IsTrue(n) != Lies(n)))
                    {
                        suspects.Add(thief);
                    }
                }
            }
        }
        return [.. suspects.Distinct()];
    }

    // Names as players of the time met them ("Kretrenav").
    private static readonly string[] mFirst = ["Kret", "Bor", "Dan", "Gar", "Hul", "Jex", "Lor", "Mar", "Nek", "Ol", "Pren", "Rask", "Sul", "Tav", "Ur", "Vor", "Wes", "Yar", "Zek", "Tren"],
        mMiddle = ["", "", "a", "e", "i", "o", "re", "ra", "ni", "lo"], mLast = ["nav", "dar", "kin", "vos", "ren", "tol", "mak", "sen", "bek", "ris", "nus", "gan"];

    /// <summary>So many names, none of them twice, and none that begins like another.</summary>
    public static string[] NewNames(int count, Random dice)
    {
        string[] first = [.. mFirst];
        dice.Shuffle(first);
        return [.. first.Take(count).Select(f => f + mMiddle[dice.Next(mMiddle.Length)] + mLast[dice.Next(mLast.Length)])];
    }
}

/// <summary>The bounty hunter in one of the towns, with a captain and the five smugglers of whom one is her mark.</summary>
internal sealed class SmugglersVisit(Vector3 place) : Visit(place), IConversation
{
    private const string Texts = "quest/hero_of_tatooine/intellect_liar";

    private sealed class Smuggler(string name, bool captain)
    {
        public readonly string Name = name;
        public readonly bool Captain = captain;
        public readonly int Greeting = Random.Shared.Next(12);
        public readonly int Wording = Random.Shared.Next(3);
    }

    private readonly Liars mLiars = new(Liars.NewNames(5, Random.Shared), Random.Shared);
    private readonly Dictionary<ulong, Smuggler> mSmugglers = [];
    private readonly HashSet<ulong> mHelping = [], mHadTheirShot = [], mChoosing = [];
    private Npc? mHunter;
    private bool mSolved;

    // Whoever helps her walks about among them and thinks, too. (Once it is solved they go by themselves.)
    private const float Near = 64;
    public override bool IsBusy => base.IsBusy || mSolved || mChoosing.Count > 0
        || World.Players.Any(p => mHelping.Contains(p.Id) && Vector3.Distance(p.WorldPosition, Place) < Near);

    protected override async Task Happen()
    {
        Converse(Talks.BountyHunter, this);
        Converse(Talks.Smugglers, new Suspects(this));
        mHunter = await Appear(People.BountyHunter, Place);
        if (mHunter == null)
        {
            IsOver = true;
            return;
        }
        mHunter.HasQuest = true;
        string captain = Liars.NewNames(20, Random.Shared).First(n => !mLiars.Names.Contains(n));
        for (int i = 0; i <= mLiars.Names.Count; i++)
        {
            Smuggler smuggler = i == 0 ? new(captain, true) : new(mLiars.Names[i - 1], false);
            // around her, looking at her
            Vector3 at = Around(MathF.Tau * i / 6);
            Npc? npc = await Appear(smuggler.Captain ? People.Captain : i % 2 == 0 ? People.Smuggler : People.OtherSmuggler, at,
                name: smuggler.Captain ? $"{smuggler.Name} (a smuggler captain)" : $"{smuggler.Name} (a smuggler)",
                facing: MathF.Atan2(Place.X - at.X, Place.Z - at.Z));
            if (npc != null)
            {
                mSmugglers[npc.Id] = smuggler;
            }
        }
        while (!mSolved)
        {
            await Delay(TimeSpan.FromSeconds(1));
        }
        await Delay(TimeSpan.FromSeconds(8));
        IsOver = true;
    }

    // Where there is no wall between her and them.
    private Vector3 Around(float angle)
    {
        foreach (float distance in (float[])[4.5f, 3.5f, 5.5f, 2.5f])
        {
            foreach (float turn in (float[])[0, .25f, -.25f, .45f, -.45f])
            {
                Vector3 at = Place + new Vector3(MathF.Sin(angle + turn) * distance, 0, MathF.Cos(angle + turn) * distance);
                if (World.FreeWay(Place, at))
                {
                    return at;
                }
            }
        }
        return Place + new Vector3(MathF.Sin(angle) * 2, 0, MathF.Cos(angle) * 2);
    }

    //=========================
    // the bounty hunter
    //=========================

    private static class Page
    {
        public const int ThanksAgain = 1, HadYourShot = 2, DidYouFindOut = 3, NoTime = 7, DoYouKnowThem = 8;
    }

    public int Greeting(Player player, Npc npc)
    {
        if (!QuestBook.IsReady(player))
        {
            return 0;
        }
        return Mark.Intellect.Quest.Of(player) != null ? Page.ThanksAgain
            : mHadTheirShot.Contains(player.Id) ? Page.HadYourShot
            : mSolved || mChoosing.Contains(player.Id) ? Page.NoTime
            : mHelping.Contains(player.Id) ? Page.DidYouFindOut : Page.DoYouKnowThem;
    }

    public int Answered(Player player, Npc npc, int answer, int page)
    {
        switch ((Choice)answer)
        {
            case Choice.Help:
                mHelping.Add(player.Id);
                return page;
            case Choice.NoHelp:
                mHelping.Remove(player.Id);
                return page;
            case Choice.KnowsIt when !mSolved && mHelping.Contains(player.Id):
                _ = Ask(player);
                return page;
            default:
                return 0;
        }
    }

    private async Task Ask(Player player)
    {
        if (!mChoosing.Add(player.Id))
        {
            return;
        }
        int? choice;
        try
        {
            choice = await Choose(player, $"@{Texts}:sui_title", $"@{Texts}:sui_prompt", mLiars.Names, $"@{Texts}:sui_btn_ok", $"@{Texts}:sui_btn_cancel");
        }
        finally
        {
            mChoosing.Remove(player.Id);
        }
        if (choice is not { } line || line >= mLiars.Names.Count || mHadTheirShot.Contains(player.Id) || !player.Exists || mHunter == null)
        {
            return;
        }
        bool right = mLiars.IsThief(mLiars.Names[line]);
        mHunter.Say($"@{Texts}:{(right ? "bh_win" : "bh_lose")}", player);
        if (!right)
        {
            mHelping.Remove(player.Id);
            mHadTheirShot.Add(player.Id);                       // the next group is somewhere else
            return;
        }
        mSolved = true;
        mHunter.HasQuest = false;
        await Mark.Intellect.Earn(player);
    }

    //=========================
    // the smugglers
    //=========================

    private sealed class Suspects(SmugglersVisit visit) : IConversation
    {
        // Twelve ways of greeting, twelve answers about the equipment, three of each statement, twelve farewells.
        private const int Greetings = 1, Equipment = 13, Others = 25, Farewells = 43;

        public int Greeting(Player player, Npc npc) => visit.mSmugglers.TryGetValue(npc.Id, out Smuggler? smuggler) ? Greetings + smuggler.Greeting : 0;

        public int Answered(Player player, Npc npc, int answer, int page)
        {
            if (!visit.mSmugglers.TryGetValue(npc.Id, out Smuggler? smuggler))
            {
                return 0;
            }
            switch ((Choice)answer)
            {
                case Choice.Equipment:
                    return Equipment + Random.Shared.Next(12);
                case Choice.Others:
                    Liars.Statement says = smuggler.Captain ? new(0) : visit.mLiars.Of(smuggler.Name);
                    player.FillTalk(says.Target, says.You, says.Other);
                    return Others + says.Text * 3 + smuggler.Wording;
                case Choice.Bye:
                    return Farewells + Random.Shared.Next(12);
                default:
                    return 0;
            }
        }
    }
}
