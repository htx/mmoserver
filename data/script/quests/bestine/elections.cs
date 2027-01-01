using System.Numerics;

namespace Scripts.Quests.Bestine;

/// <summary>
/// The elections of Bestine (docs/BESTINE.md): Victor Visalis and Sean Trenwell both want to work with the governor. Whoever has joined a campaign and brings her evidence of a good deed
/// votes; the winner is in office until the end of the next election, and thanks those who have voted for him.
/// </summary>
[Script]
public sealed class Elections : Script
{
    private const ulong Capitol = 926472, VisalisOffice = 926480, TrenwellOffice = 926483;
    private const int Rooms = 11, ForHisPaper = 200;
    private const string Texts = "@city/bestine/terminal_items:";

    /// <summary>What speaks for or against whom.</summary>
    private sealed record Proof(Side Of, bool IsGood);

    private static readonly Dictionary<int, Proof> mProofs = new()
    {
        [Evidence.Testimony] = new(Side.Visalis, true), [Evidence.Receipt] = new(Side.Visalis, true), [Evidence.JobRegistry] = new(Side.Visalis, true),
        [Evidence.SealedDocument] = new(Side.Visalis, false), [Evidence.HitList] = new(Side.Visalis, false), [Evidence.Journal] = new(Side.Visalis, false),
        [Evidence.CuratorsTestimony] = new(Side.Trenwell, true), [Evidence.HousemaidsTestimony] = new(Side.Trenwell, true), [Evidence.MerchantsDisk] = new(Side.Trenwell, true),
        [Evidence.GradedPapers] = new(Side.Trenwell, false), [Evidence.AccountantsLog] = new(Side.Trenwell, false), [Evidence.TerminalDisk] = new(Side.Trenwell, false)
    };

    // The game's wiki: common, rare, "unimaginably rare".
    private static readonly Dictionary<Side, ((int Family, int Type), int)[]> mRewards = new()
    {
        [Side.Visalis] = [((7, Reward.Necklace), 75), ((5, Reward.Banner), 24), ((5, Reward.Painting), 1)],
        [Side.Trenwell] = [((5, Reward.Statue), 75), ((5, Reward.Rug), 24), ((10, Reward.Sword), 1)]
    };

    private readonly Dictionary<string, double> mSettings = [];
    private readonly HashSet<(ulong Player, int Thing)> mWaiting = [];      // who had no room for it; the disks of the campaigns as well
    private Dictionary<ulong, Voter> mVoters = [];                          // in the election that is on, or the last one
    private Dictionary<ulong, Voter> mBefore = [];                          // in the last one that is over
    private Election? mNow;
    private Office? mOffice;

    /// <summary>For the curator, who belongs to the museum.</summary>
    internal static Elections? Running { get; private set; }

    internal Side InOffice { get; private set; }

    protected override async Task Run()
    {
        foreach (Row row in await Db.Query($"SELECT name, value FROM {Db.Table("election_settings")}"))
        {
            mSettings[row.Text(0)] = row.Number(1);
        }
        if (mSettings.Count == 0)
        {
            LogError("There are no election_settings (migration 400): no election");
            return;
        }
        await Remember();
        await Turn();
        People();
        Running = this;
        On("player_left_zone", e => mWaiting.RemoveWhere(w => w.Player == e.Subject));
        await Stands(Capitol, Rooms);
        Offices();
        Start(mOffice = new Office(this));
        while (true)
        {
            await Delay(TimeSpan.FromSeconds(Math.Clamp(Runs.TotalSeconds / 20, 2, 60)));
            await Turn();
        }
    }

    internal TimeSpan Seconds(string setting, double otherwise) => TimeSpan.FromSeconds(mSettings.GetValueOrDefault(setting, otherwise));
    private TimeSpan Runs => TimeSpan.FromSeconds(mSettings.GetValueOrDefault("election_seconds", 7 * 86400));
    private TimeSpan Pause => TimeSpan.FromSeconds(mSettings.GetValueOrDefault("pause_seconds", 17 * 86400));
    private TimeSpan UntilNext => (mNow is { } last ? ContestRules.Next(last.Begins, Runs, Pause, DateTimeOffset.UtcNow) : DateTimeOffset.UtcNow) - DateTimeOffset.UtcNow;
    internal bool IsOpen => mNow is { Winner: Side.None } now && DateTimeOffset.UtcNow < now.Begins + Runs;

    /// <summary>What he has done in the election that is on.</summary>
    private Voter Of(Player player) => mVoters.GetValueOrDefault(player.Id) ?? new Voter();

    private Voter? BeforeOf(Player player) => mBefore.GetValueOrDefault(player.Id);

    //=========================
    // the elections
    //=========================

    private async Task Remember()
    {
        Election[] all = [.. (await Db.Query($"SELECT id, begins, winner FROM {Db.Table("bestine_elections")} ORDER BY id DESC LIMIT 2"))
            .Select(r => new Election(r.Int(0), DateTimeOffset.FromUnixTimeSeconds((long)r.Number(1)), (Side)r.Int(2)))];
        mNow = all.FirstOrDefault();
        mVoters = mNow != null ? await VotersOf(mNow) : [];
        if (all.FirstOrDefault(e => e.Winner != Side.None) is { } over)
        {
            InOffice = over.Winner;
            mBefore = over == mNow ? mVoters : await VotersOf(over);
        }
    }

    private static async Task<Dictionary<ulong, Voter>> VotersOf(Election election) =>
        (await Db.Query($"SELECT character_id, joined, seeks, vote, rewarded FROM {Db.Table("bestine_voters")} WHERE election = {election.Id}"))
            .ToDictionary(r => r.Id(0), r => new Voter((Side)r.Int(1), (Side)r.Int(2), (Side)r.Int(3), r.Int(4) != 0));

    // Counts when the time is over, and begins the next one when it is due.
    private async Task Turn()
    {
        DateTimeOffset now = DateTimeOffset.UtcNow;
        if (mNow == null)
        {
            // A new server: one of them is in office from the first day, and the first election begins at once.
            await Begin(new Election(1, now - Runs - Pause));
        }
        if (mNow is { Winner: Side.None } over && now >= over.Begins + Runs)
        {
            InOffice = ElectionRules.Winner(mVoters.Values.Select(v => v.Vote), Random.Shared);
            mBefore = mVoters;
            mNow = over with { Winner = InOffice };
            await Db.Query($"UPDATE {Db.Table("bestine_elections")} SET winner = {(int)InOffice} WHERE id = {over.Id}");
            Log($"election {over.Id} is over: {InOffice}, {mVoters.Values.Count(v => v.Vote != Side.None)} votes");
        }
        if (mNow is { Winner: not Side.None } last && ContestRules.Next(last.Begins, Runs, Pause, now) is var begins && begins <= now)
        {
            await Begin(new Election(last.Id + 1, begins));
        }
    }

    private async Task Begin(Election election)
    {
        mVoters = [];
        mWaiting.Clear();
        mNow = election;
        await Db.Query($"INSERT INTO {Db.Table("bestine_elections")} (id, begins) VALUES ({election.Id}, {election.Begins.ToUnixTimeSeconds()})");
        Log($"election {election.Id} until {election.Begins + Runs:u}");
    }

    private void Keep(Player player, Voter voter)
    {
        mVoters[player.Id] = voter;
        Write(mNow!.Id, player, voter);
    }

    private static void Write(int election, Player player, Voter voter) => Db.Execute($"""
        INSERT INTO {Db.Table("bestine_voters")} (election, character_id, joined, seeks, vote, rewarded)
          VALUES ({election}, {player.Id}, {(int)voter.Joined}, {(int)voter.Seeks}, {(int)voter.Vote}, {(voter.Rewarded ? 1 : 0)})
          ON DUPLICATE KEY UPDATE joined = {(int)voter.Joined}, seeks = {(int)voter.Seeks}, vote = {(int)voter.Vote}, rewarded = {(voter.Rewarded ? 1 : 0)}
        """);

    //=========================
    // evidence
    //=========================

    private static bool Has(Player player, int thing) => player.Has(9, thing);

    /// <summary>Something he has on him that speaks for, or against, somebody; 0: nothing.</summary>
    private static int ProofOn(Player player, Side of, bool good) => mProofs.FirstOrDefault(p => p.Value.Of == of && p.Value.IsGood == good && Has(player, p.Key)).Key;

    /// <summary>Whether he is after this: what speaks for the one whose campaign he has joined, or against the one he wants to leave.</summary>
    internal bool Wants(Player player, int evidence)
    {
        Voter voter = Of(player);
        Proof proof = mProofs[evidence];
        return IsOpen && voter.Vote == Side.None && !Has(player, evidence)
            && (proof.IsGood ? voter.Joined == proof.Of : voter.Seeks != Side.None && voter.Seeks == ElectionRules.Other(proof.Of));
    }

    internal bool IsWaiting(Player player, int thing) => mWaiting.Contains((player.Id, thing));

    /// <summary>Gives it to him if he is after it: <paramref name="page"/>, or the one behind it when he has no room.</summary>
    internal int Give(Player player, int evidence, int page)
    {
        if (!Wants(player, evidence))
        {
            return 0;
        }
        return Hand(player, evidence) ? page : page + 1;
    }

    private bool Hand(Player player, int thing)
    {
        if (!player.HasRoomFor(1))
        {
            mWaiting.Add((player.Id, thing));
            return false;
        }
        mWaiting.Remove((player.Id, thing));
        player.Give(9, thing);
        return true;
    }

    // The terminal and the desk in each of the two offices: the client has them there.
    private void Offices()
    {
        Search("object/tangible/terminal/shared_terminal_bestine_quests_02.iff", ("terminal_name", "terminal_bestine_02"), new Place(VisalisOffice, new Vector3(-19.66f, 3.22f, 13.53f)), 5565564, Evidence.JobRegistry, "download_complete", true);
        Search("object/tangible/furniture/modern/shared_searchable_desk_01.iff", ("frn_n", "frn_searchable_desk_01"), new Place(VisalisOffice, new Vector3(-21.66f, 3.22f, 25.56f)), 5565565, Evidence.Journal, "receivemsg", false);
        Search("object/tangible/terminal/shared_terminal_bestine_quests_01.iff", ("terminal_name", "terminal_bestine_01"), new Place(TrenwellOffice, new Vector3(28.25f, 3.19f, -28.48f)) { Facing = -MathF.PI / 2 }, 5565563, Evidence.TerminalDisk, "download_complete", true);
        Search("object/tangible/furniture/modern/shared_searchable_desk_02.iff", ("frn_n", "frn_searchable_desk_02"), new Place(TrenwellOffice, new Vector3(19.55f, 3.22f, -23.82f)) { Facing = -MathF.PI / 2 }, 5565562, Evidence.AccountantsLog, "receive1", false);
    }

    private void Search(string template, (string, string) name, Place place, ulong known, int evidence, string found, bool terminal)
    {
        WorldObject thing = Put(template, name, place, terminal ? Texts + "download" : "@ui_radial:item_open", known: known);
        OnUse(thing, player =>
        {
            if (Has(player, evidence))
            {
                player.Tell(Texts + (terminal ? "searched" : "fail"));
            }
            else if (!Wants(player, evidence))
            {
                player.Tell(terminal ? "@dungeon/diant_bunker:keypad_lock" : Texts + "fail");
            }
            else
            {
                player.Tell(Texts + (Hand(player, evidence) ? found : "inv_full"));
            }
        });
    }

    //=========================
    // the people
    //=========================

    private void People()
    {
        Converse(Voices.Visalis, new Candidate(this, Side.Visalis, Evidence.VisalisDisk));
        Converse(Voices.Trenwell, new Candidate(this, Side.Trenwell, Evidence.TrenwellDisk));
        Converse(Voices.Keanna, new Secretary(this, Side.Visalis));
        Converse(Voices.Indigo, new Secretary(this, Side.Trenwell));
        Converse(Voices.Aryon, new Governor(this));
        foreach ((int talk, int evidence) in ((int, int)[])[(Voices.Slums, Evidence.Testimony), (Voices.Hospital, Evidence.Receipt), (Voices.Cantina, Evidence.SealedDocument), (Voices.Soldier, Evidence.HitList),
            (Voices.Housemaid, Evidence.HousemaidsTestimony), (Voices.Market, Evidence.MerchantsDisk), (Voices.Teacher, Evidence.GradedPapers)])
        {
            Converse(talk, new Witness(this, evidence));
        }
        foreach (int talk in (int[])[Voices.Rumor04, Voices.Rumor05, Voices.Rumor06, Voices.Rumor07, Voices.Rumor08, Voices.Rumor09, Voices.Rumor10, Voices.Rumor11, Voices.Rumor12,
            Voices.Capitol01, Voices.Capitol02, Voices.Capitol03, Voices.Capitol04])
        {
            Converse(talk, new Gossip(this, Side.None));
        }
        // these two speak of somebody who is in office
        Converse(Voices.Rumor02, new Gossip(this, Side.Trenwell));
        Converse(Voices.Rumor03, new Gossip(this, Side.Visalis));
    }

    private sealed class Candidate(Elections elections, Side side, int disk) : IConversation
    {
        public int Greeting(Player player, Npc npc) => elections.mOffice?.IsShutTo(player, side) == true ? Office.GetOut
            : ElectionRules.Greeting(side, elections.IsOpen, elections.InOffice, elections.Of(player), elections.IsWaiting(player, disk));

        public bool Offers(Player player, Npc npc, int answer) => answer switch
        {
            Ask.InOffice => elections.InOffice == side,
            Ask.Reward => elections.InOffice == side && elections.BeforeOf(player)?.Vote == side,
            >= Ask.Work => elections.InOffice == side && elections.mOffice?.Offers(player, answer) == true,
            _ => true
        };

        public int Answered(Player player, Npc npc, int answer, int page)
        {
            Voter voter = elections.Of(player);
            switch (answer)
            {
                case Ask.Seeks when elections.IsOpen && voter.Vote == Side.None && voter.Joined == ElectionRules.Other(side):
                    elections.Keep(player, voter with { Seeks = side });
                    return page;
                case Ask.Shows:
                    return ProofOn(player, ElectionRules.Other(side), false) != 0 ? page : 31;
                case Ask.Joins:
                    return Join(player, voter, page);
                case Ask.Reward:
                    return Thank(player);
                case Ask.Seeks:
                    return 0;
                case >= Ask.Work:
                    return elections.InOffice == side && elections.mOffice is { } office ? office.Answered(player, answer, page) : 0;
                default:
                    return page;
            }
        }

        // Whoever belongs to the other one has to bring something against him.
        private int Join(Player player, Voter voter, int page)
        {
            int proof = ProofOn(player, ElectionRules.Other(side), false);
            if (!elections.IsOpen || voter.Vote != Side.None || voter.Joined == side || voter.Joined != Side.None && (voter.Seeks != side || proof == 0))
            {
                return 0;
            }
            if (!elections.Hand(player, disk))
            {
                return page + 1;
            }
            if (voter.Joined != Side.None)
            {
                _ = Carried.TakeOne(player, proof);
            }
            elections.Keep(player, new Voter(side));
            return page;
        }

        private int Thank(Player player)
        {
            if (elections.BeforeOf(player) is not { } before || before.Vote != side || elections.InOffice != side)
            {
                return 0;
            }
            if (before.Rewarded)
            {
                return 41;
            }
            if (!player.HasRoomFor(1))
            {
                return 42;
            }
            (int family, int type) = ElectionRules.Pick(mRewards[side], Random.Shared);
            player.Give(family, type);
            elections.mBefore[player.Id] = before with { Rewarded = true };
            Write(elections.LastOver, player, elections.mBefore[player.Id]);
            elections.Log($"{player.Id} has {type} from {side}");
            return 40;
        }
    }

    // The last one that is over: the one that is on has the next number.
    internal int LastOver => mNow is { Winner: Side.None } now ? now.Id - 1 : mNow?.Id ?? 0;

    private sealed class Secretary(Elections elections, Side side) : IConversation
    {
        public int Greeting(Player player, Npc npc) => elections.Of(player) switch
        {
            _ when !elections.IsOpen => 1,
            { Vote: not Side.None } => 1,
            { Seeks: var seeks } when seeks == side => 5,
            { Joined: var joined } when joined == side => 3,
            _ => 2
        };
    }

    private sealed class Governor(Elections elections) : IConversation
    {
        public int Greeting(Player player, Npc npc) => elections.IsOpen
            ? elections.Of(player).Vote == Side.None ? 1 : 2
            : elections.BeforeOf(player) is { Vote: not Side.None } ? 4 : 3;

        public int Answered(Player player, Npc npc, int answer, int page)
        {
            switch (answer)
            {
                case Ask.Votes when elections.IsOpen:
                    return VoteOf(player) switch { Side.Visalis => 20, Side.Trenwell => 21, _ => 22 };
                case Ask.Confirms when elections.IsOpen && elections.Of(player) is { Vote: Side.None } voter && VoteOf(player) is var side and not Side.None:
                    _ = Carried.TakeOne(player, ProofOn(player, side, true));
                    elections.Keep(player, voter with { Vote = side });
                    return page;
                case Ask.Winner:
                    return elections.InOffice switch { Side.Visalis => 40, Side.Trenwell => 41, _ => 42 };
                case Ask.When:
                    return ElectionRules.TimePage(elections.UntilNext);
                default:
                    return answer is Ask.Votes or Ask.Confirms ? 0 : page;
            }
        }

        // She looks for what speaks for Visalis first (the game's wiki).
        private Side VoteOf(Player player) => elections.Of(player).Joined == Side.None ? Side.None
            : ProofOn(player, Side.Visalis, true) != 0 ? Side.Visalis : ProofOn(player, Side.Trenwell, true) != 0 ? Side.Trenwell : Side.None;
    }

    private sealed class Witness(Elections elections, int evidence) : IConversation
    {
        public int Greeting(Player player, Npc npc) => (elections.IsOpen, elections.Wants(player, evidence)) switch
        {
            (false, _) => 1,
            (_, true) => elections.IsWaiting(player, evidence) ? 12 : 3,
            _ => Has(player, evidence) && elections.Of(player).Vote == Side.None ? 16 : 2
        };

        public int Answered(Player player, Npc npc, int answer, int page)
        {
            switch (answer)
            {
                case Ask.Pays when elections.Wants(player, evidence):
                    return player.Cash >= ForHisPaper && player.Pay(-ForHisPaper) ? elections.Give(player, evidence, page) : 8;
                case Ask.Gives or Ask.Pays:
                    return elections.Give(player, evidence, page);
                default:
                    return page;
            }
        }
    }

    private sealed class Gossip(Elections elections, Side of) : IConversation
    {
        public int Greeting(Player player, Npc npc) => elections.IsOpen ? 1 : of == Side.None || elections.InOffice == of ? 2 : 0;
    }
}
