using System.Numerics;

namespace Scripts.Quests.Nym;

/// <summary>
/// The three in the stronghold's cantina who know something: the hermit who built the pirates' doors, the sergeant who wants money for every word, and the
/// informant who first wants to play cards. Nobody has to ask them.
/// </summary>
internal sealed class Cantina : Script, IConversation
{
    private const ulong Building = 8145375, FoxxsRoom = 8145378;
    private static readonly Vector3 mFoxxsPlace = new(19.5f, -0.89f, -6);

    // "you can ask me some questions" is said after so many wins: the client's begin_game_five_wins.
    private const int WinsAreEnough = 5;

    private readonly Dictionary<ulong, int> mWins = [], mBets = [];
    private readonly HashSet<ulong> mKnowsChoster = [];

    protected override async Task Run()
    {
        Converse(Talks.Choster, new ChostersTalk(mKnowsChoster));
        Converse(Talks.Moore, new MooresTalk());
        Converse(Talks.Foxx, this);
        On("player_left_zone", e =>
        {
            mWins.Remove(e.Subject);
            mBets.Remove(e.Subject);
            mKnowsChoster.Remove(e.Subject);
        });
        while (!new WorldObject(Building).Exists)
        {
            await Delay(TimeSpan.FromSeconds(2));                       // the zone is still building its towns
        }
        await Spawn(People.Foxx, new Place(FoxxsRoom, mFoxxsPlace) { Calm = true, Name = NymsPark.Informant, Facing = MathF.PI });
    }

    //=========================
    // the hermit
    //=========================

    private sealed class ChostersTalk(HashSet<ulong> known) : IConversation
    {
        public int Greeting(Player player, Npc npc) => known.Add(player.Id) ? 1 : 12;
    }

    //=========================
    // the sergeant
    //=========================

    private sealed class MooresTalk : IConversation
    {
        public int Greeting(Player player, Npc npc) => 1;

        public int Answered(Player player, Npc npc, int answer, int page) =>
            player.Pay(answer == Say.Bribe50 ? -50 : -100) ? page : 17;                 // "You don't have any money!"
    }

    //=========================
    // the informant
    //=========================

    private static readonly int[] mBetsBy = [5, 10, 50];

    public int Greeting(Player player, Npc npc) => mWins.GetValueOrDefault(player.Id) >= WinsAreEnough ? 19 : 1;

    public int Answered(Player player, Npc npc, int answer, int page)
    {
        if (answer is Say.Bet5 or Say.Bet10 or Say.Bet50)
        {
            int bet = mBetsBy[answer - Say.Bet5];
            if (player.Cash < bet)
            {
                return 7;                                               // "Can't play without credits you know."
            }
            mBets[player.Id] = bet;
            return page;
        }
        if (answer is not (Say.Detonator or Say.Sarlacc or Say.Hunter) || !mBets.Remove(player.Id, out int stake))
        {
            return 0;
        }
        Card mine = answer switch { Say.Detonator => Card.ThermalDetonator, Say.Sarlacc => Card.Sarlacc, _ => Card.BountyHunter };
        int result = DesertDraw.Result(mine, (Card)Random.Shared.Next(3));
        // Nothing has changed hands so far: who has spent it in the meantime hasn't played.
        if (result != 0 && !player.Pay(result * stake))
        {
            return 0;
        }
        player.Tell("@theme_park_nym/messages:" + (result > 0 ? "card_winner" : result < 0 ? "card_loser" : "card_tie"));
        if (result == 0)
        {
            return 9;
        }
        if (result > 0 && (mWins[player.Id] = mWins.GetValueOrDefault(player.Id) + 1) == WinsAreEnough)
        {
            return 16;
        }
        return (result > 0 ? 10 : 13) + mine switch { Card.ThermalDetonator => 0, Card.Sarlacc => 1, _ => 2 };
    }
}
