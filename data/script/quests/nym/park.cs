using System.Numerics;

namespace Scripts.Quests.Nym;

/// <summary>
/// Nym's theme park on Lok (docs/NYM.md): what Jinkins, Kole and Nym want, one after the other, where it is, and what he gets for it. How far he is keeps
/// the quest "nym_theme_park"; what they say is in tools/reference/nym_talks.py.
/// </summary>
[Script]
internal sealed class NymsPark : Script
{
    public const uint Lok = 4;
    public static readonly Quest Way = new("nym_theme_park");

    // The steps. Nym takes what he wants together or one after the other.
    public const int ForJinkins = 1, JinkinsPleased = 2, ForKole = 3, KolePleased = 4, ForNym = 5, NeedsCasing = 6, NeedsDrive = 7, NymPleased = 8;

    // What the names of places are called in the players' guides and the game's wiki.
    public const string DroidCave = "Droid Cave", Mine = "Imperial Mine", Laboratory = "Imperial Research Facility", Hermit = "Choster", Sergeant = "Sergeant Moore", Informant = "Cedric Foxx";
    public static readonly Vector3 DroidCaveAt = new(-3027, 12, -681), MineAt = new(6467, 73, 3885), LaboratoryAt = new(902, 13, -4193), CantinaAt = new(499.7f, 12, 5064.9f);
    private static readonly string[] mPlaces = [DroidCave, Mine, Laboratory, Hermit, Sergeant, Informant];

    /// <summary>What he has seen of them since he came to Lok; it changes how he is greeted, and no more.</summary>
    [Flags]
    private enum Met
    {
        Jinkins = 1,
        Kole = 2,
        Nym = 4
    }

    private readonly Dictionary<ulong, Met> mMet = [];

    protected override Task Run()
    {
        if (World.PlanetId != Lok)
        {
            return Task.CompletedTask;
        }
        Converse(Talks.Jinkins, new JinkinsTalk(this));
        Converse(Talks.Kole, new KoleTalk(this));
        Converse(Talks.Nym, new NymTalk(this));
        On("player_left_zone", e => mMet.Remove(e.Subject));
        Start(new Cantina());
        Start(new PiratesCave());
        Start(new Containers());
        return Task.CompletedTask;
    }

    //=========================
    // how far he is
    //=========================

    /// <summary>9 when it is all done, 0 before it has begun.</summary>
    public static int StepOf(Player player) => Way.Of(player) is { TimesDone: > 0 } ? NymPleased + 1 : Way.StepOf(player);

    public static bool IsDone(Player player, int thing) => StepOf(player) is var step && thing switch
    {
        Things.MemoryChip => step >= JinkinsPleased,
        Things.FilteredGas => step >= KolePleased,
        Things.HardDrive => step is NeedsCasing or >= NymPleased,
        _ => step >= NeedsDrive
    };

    public static bool Has(Player player, int thing) => player.Has(ItemFamily, thing);
    private const int ItemFamily = 9;

    private static bool Before(Met met, Met who) => (met & who) != 0;
    private Met Meets(Player player, Met who)
    {
        Met before = mMet.GetValueOrDefault(player.Id);
        mMet[player.Id] = before | who;
        return before;
    }

    // What he brings is gone once it is written down that he has brought it.
    private static async Task Bring(Player player, int step, params int[] things)
    {
        if (await Way.Advance(player, step))
        {
            await Carried.TakeOne(player, things);
        }
    }

    private static void Show(Player player, string place, Vector3 at) => player.AddWaypoint(place, at, World.Planet);

    //=========================
    // Jinkins
    //=========================

    private sealed class JinkinsTalk(NymsPark park) : IConversation
    {
        public int Greeting(Player player, Npc npc)
        {
            if (!QuestBook.IsReady(player))
            {
                return 0;
            }
            Met met = park.Meets(player, Met.Jinkins);
            return StepOf(player) switch
            {
                ForJinkins => 20,
                JinkinsPleased or ForKole => 30,
                > ForKole => 31,
                _ when !Before(met, Met.Jinkins) => 1,
                _ => (Before(met, Met.Kole), Before(met, Met.Nym)) switch { (true, true) => 16, (true, false) => 14, (false, true) => 15, _ => 13 }
            };
        }

        public bool Offers(Player player, Npc npc, int answer) => answer != Say.Takes || StepOf(player) == 0;

        public int Answered(Player player, Npc npc, int answer, int page)
        {
            switch (answer)
            {
                case Say.Takes when StepOf(player) == 0:
                    _ = Way.Start(player, ForJinkins);
                    Show(player, DroidCave, DroidCaveAt);
                    return page;
                case Say.Hideout:
                    Show(player, Hermit, CantinaAt);
                    return page;
                case Say.Gives when StepOf(player) == ForJinkins:
                    if (!Has(player, Things.MemoryChip))
                    {
                        return 22;
                    }
                    npc.Say("@celebrity/jinkins:hand_it_over", player);
                    _ = Brought(player);
                    return page;
                default:
                    return answer == Say.Asks ? page : 0;
            }
        }

        private static async Task Brought(Player player)
        {
            await Bring(player, JinkinsPleased, Things.MemoryChip);
            player.RemoveWaypoint(DroidCave);
            player.RemoveWaypoint(Hermit);
        }
    }

    //=========================
    // Kole
    //=========================

    private sealed class KoleTalk(NymsPark park) : IConversation
    {
        public int Greeting(Player player, Npc npc)
        {
            if (!QuestBook.IsReady(player))
            {
                return 0;
            }
            bool again = Before(park.Meets(player, Met.Kole), Met.Kole);
            return StepOf(player) switch
            {
                ForKole => 20,
                >= KolePleased => 30,
                _ => again ? 16 : 1
            };
        }

        public bool Offers(Player player, Npc npc, int answer) => answer != Say.Takes || StepOf(player) == JinkinsPleased;

        public int Answered(Player player, Npc npc, int answer, int page)
        {
            switch (answer)
            {
                case Say.Asks:
                    return StepOf(player) >= JinkinsPleased ? page : 14;                // Jinkins first
                case Say.Takes when StepOf(player) == JinkinsPleased:
                    _ = Way.Advance(player, ForKole);
                    Show(player, Mine, MineAt);
                    return page;
                case Say.Hideout:
                    Show(player, Sergeant, CantinaAt);
                    return page;
                case Say.Gives when StepOf(player) == ForKole:
                    if (!Has(player, Things.FilteredGas))
                    {
                        return 22;
                    }
                    npc.Say("@celebrity/kole:hand_it_over", player);
                    _ = Brought(player);
                    return page;
                default:
                    return 0;
            }
        }

        private static async Task Brought(Player player)
        {
            await Bring(player, KolePleased, Things.FilteredGas);
            player.RemoveWaypoint(Mine);
            player.RemoveWaypoint(Sergeant);
        }
    }

    //=========================
    // Nym
    //=========================

    private sealed class NymTalk(NymsPark park) : IConversation
    {
        private readonly HashSet<ulong> mPaying = [];

        public int Greeting(Player player, Npc npc)
        {
            if (!QuestBook.IsReady(player) || mPaying.Contains(player.Id))
            {
                return 0;
            }
            bool again = Before(park.Meets(player, Met.Nym), Met.Nym);
            int step = StepOf(player);
            bool drive = Has(player, Things.HardDrive), casing = Has(player, Things.GrenadeCasing);
            switch (step)
            {
                case ForNym when drive && casing:
                case NeedsCasing when casing:
                case NeedsDrive when drive:
                case NymPleased:
                    _ = Pay(player, step);
                    return 27;
                case ForNym when drive:
                    _ = Bring(player, NeedsCasing, Things.HardDrive);
                    return 26;
                case ForNym when casing:
                    _ = Bring(player, NeedsDrive, Things.GrenadeCasing);
                    return 25;
                case NeedsCasing:
                    return 21;
                case ForNym or NeedsDrive:
                    return 20;
                case > NymPleased:
                    return 30;
                case KolePleased:
                    return 3;
                default:
                    return drive || casing ? 14 : again ? 15 : 1;
            }
        }

        public bool Offers(Player player, Npc npc, int answer) => answer switch
        {
            Say.OfJinkins => StepOf(player) < JinkinsPleased,
            Say.OfKole => StepOf(player) < KolePleased,
            Say.Takes => StepOf(player) == KolePleased,
            _ => true
        };

        public int Answered(Player player, Npc npc, int answer, int page)
        {
            switch (answer)
            {
                case Say.OfJinkins or Say.OfKole:
                    return page;
                case Say.Asks:
                    return StepOf(player) >= KolePleased ? page : 14;                   // the others have to vouch for him
                case Say.Hideout:
                    Show(player, Informant, CantinaAt);
                    return page;
                case Say.Takes when StepOf(player) == KolePleased:
                    _ = Way.Advance(player, ForNym);
                    Show(player, Laboratory, LaboratoryAt);
                    return page;
                default:
                    return 0;
            }
        }

        private async Task Pay(Player player, int step)
        {
            if (!mPaying.Add(player.Id))
            {
                return;
            }
            try
            {
                if (step != NymPleased)
                {
                    await Bring(player, NymPleased, [.. new[] { Things.HardDrive, Things.GrenadeCasing }.Where(t => !IsDone(player, t))]);
                }
                if (!player.HasRoomFor(Way.MostThings(NymPleased)))
                {
                    player.Tell("@error_message:inv_full");                             // he can come back for it
                    return;
                }
                if (await Way.Finish(player))
                {
                    foreach (string place in mPlaces)
                    {
                        player.RemoveWaypoint(place);
                    }
                }
            }
            finally
            {
                mPaying.Remove(player.Id);
            }
        }
    }
}

/// <summary>What the answers do (tools/reference/nym_talks.py).</summary>
internal static class Say
{
    public const int Takes = 301, Hideout = 302, Gives = 303, Asks = 304, Bribe50 = 305, Bribe100 = 306, BribeMore = 307, Bet5 = 308, Bet10 = 309, Bet50 = 310, Detonator = 311,
        Sarlacc = 312, Hunter = 313, Network = 314, Access = 315, Chip = 316, Right = 317, Wrong = 318, OfJinkins = 319, OfKole = 320;
}
