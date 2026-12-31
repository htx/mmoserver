using System.Numerics;

namespace Scripts.Jedi;

/// <summary>One of the two houses on Yavin IV: its number in the client's world, where its things stand, and which rooms are for whom.</summary>
internal sealed record Enclave(int Side, ulong Building, Vector3 Door, int First, (int Room, Vector3 At, float Facing) Voting, (int Room, Vector3 At, float Facing) Challenge, (int Room, Vector3 At) Trainer,
    (int Room, int Least)[] Rooms)
{
    public string Name => RankRules.SideName(Side);
    public ulong Cell(int room) => Building + (ulong)room;
}

/// <summary>
/// The enclaves of the councils (docs/JEDI.md, "The enclaves", "Votes", "Challenges"): who gets in, their terminals and trainers, and the clock of all votes, challenges and duties.
/// Runs on Yavin IV only, so nothing of it happens twice.
/// </summary>
internal sealed class Enclaves(Councils councils, Masters masters) : Script
{
    private const string Ranks = Council.Texts, Fights = Council.Fights;
    private const int Petitioning = 1, Voting = 2, Accepting = 3, ArenaHall = 17;
    private const float DoorInSight = 60, Forgotten = 200;

    // The seats of the light rooms say for which tier each is (40, 27, 16, 11 and a throne); of the dark ones only the chamber with its eleven does.
    private static readonly Enclave[] mHouses =
    [
        new(RankRules.Light, 8525417, Councils.Enclaves[0].Door, 27, (22, new(-6, -18.97f, 33), MathF.PI), (22, new(6, -18.97f, 33), MathF.PI), (1, new(0, -23.6f, 12)), [(3, 1), (6, 2), (15, 3), (12, 4), (9, 5)]),
        new(RankRules.Dark, 3435626, Councils.Enclaves[1].Door, 1, (7, new(-9, -43.42f, -23), 0), (7, new(9, -43.42f, -23), 0), (8, new(0, -43.61f, -35)), [(16, 4)])
    ];

    private readonly Dictionary<ulong, bool> mDoors = [];
    private readonly HashSet<ulong> mBusy = [];
    private Match? mMatch;
    private bool mTicks;

    private sealed record Match(int Challenge, int Rank, Player Challenger, Player Defender, TimeSpan Until);

    protected override async Task Run()
    {
        foreach (Enclave house in mHouses)
        {
            while (!new WorldObject(house.Building).Exists)
            {
                await Delay(TimeSpan.FromSeconds(2));                   // the zone is still building
            }
            Terminal(house, "voting", house.Voting, player => VotingMenu(player, house));
            Terminal(house, "challenge", house.Challenge, player => house.Side == RankRules.Light ? ConfidenceMenu(player, house) : ArenaMenu(player, house));
            if (await Spawn((ulong)(house.Side == RankRules.Light ? CouncilPeople.LightTrainer : CouncilPeople.DarkTrainer), new Place(house.Cell(house.Trainer.Room), house.Trainer.At) { Calm = true }) is { } trainer)
            {
                OnTalk(trainer, player =>
                {
                    if (Council.Of(player) != house.Side)
                    {
                        return false;
                    }
                    _ = masters.Teach(player, trainer, $"jedi_trainer_{house.Name}");
                    return true;
                });
            }
            for (int i = -1; i <= 1; i += 2)
            {
                Vector3 at = house.Door + new Vector3(house.Side == RankRules.Light ? -4 : 4, 0, 5 * i);
                await Spawn((ulong)(house.Side == RankRules.Light ? CouncilPeople.LightSentinel : CouncilPeople.DarkSentinel), new Place(0, at with { Y = World.GroundHeight(at.X, at.Z) })
                    { Facing = house.Side == RankRules.Light ? -MathF.PI / 2 : MathF.PI / 2 });
            }
        }
        On("cell_entered", e => Entered(new Player(e.Source), e.Subject, (ulong)e.Number("building"), (ulong)e.Number("previous_cell")));
        On("creature_died", e => { if (mMatch is { } match && (e.Subject == match.Challenger.Id || e.Subject == match.Defender.Id)) { _ = Decide(match, e.Subject == match.Challenger.Id); } });
        On("player_left_zone", e => mDoors.Remove(e.Subject));
        for (int second = 0; ; second++)
        {
            await Delay(TimeSpan.FromSeconds(1));
            foreach (Player player in World.Players.Where(p => p.IsReady))
            {
                ShowDoor(player);
            }
            Watch();
            if (second % 10 == 0 && !mTicks)
            {
                _ = Tick();
            }
        }
    }

    private void Terminal(Enclave house, string kind, (int Room, Vector3 At, float Facing) where, Func<Player, Task> used)
    {
        WorldObject terminal = Put($"object/tangible/terminal/shared_terminal_{house.Name}_enclave_{kind}.iff", ("terminal_name", $"terminal_{house.Name}_enclave_{kind}"),
            new Place(house.Cell(where.Room), where.At) { Facing = where.Facing }, "@ui_radial:item_use");
        OnUse(terminal, player => _ = Once(player, async () =>
        {
            if (Council.Of(player) != house.Side || !Here(player, house, where))
            {
                player.Tell(new Message(Fights, "ch_terminal_too_far"));
                return;
            }
            await used(player);
        }));
    }

    private static bool Here(Player player, Enclave house, (int Room, Vector3 At, float Facing) where) => player.Parent == house.Cell(where.Room) && Vector3.Distance(player.Position, where.At) < 10;

    private async Task Once(Player player, Func<Task> what)
    {
        if (!mBusy.Add(player.Id))
        {
            return;
        }
        try
        {
            await what();
        }
        finally
        {
            mBusy.Remove(player.Id);
        }
    }

    //=========================
    // doors
    //=========================

    private static bool MayEnter(Player player, Enclave house, int least) => Council.Of(player) == house.Side && RankRules.Tier(Council.RankOf(player, house.Side)) >= least;

    // The client has to know before he is at the door that it is locked, and again when he comes back from far away.
    private void ShowDoor(Player player)
    {
        if (player.Parent != 0)
        {
            return;
        }
        Vector3 here = player.Position;
        foreach (Enclave house in mHouses)
        {
            float away = Vector3.Distance(here, house.Door);
            if (away > Forgotten && away < Forgotten * 2)
            {
                mDoors.Remove(player.Id);
            }
            else if (away < DoorInSight && (Council.Of(player) == house.Side) is var open && (!mDoors.TryGetValue(player.Id, out bool shown) || shown != open))
            {
                mDoors[player.Id] = open;
                player.OpenRoom(house.Cell(house.First), open);
            }
        }
    }

    private void Entered(Player player, ulong cell, ulong building, ulong from)
    {
        if (mHouses.FirstOrDefault(h => h.Building == building) is not { } house)
        {
            return;
        }
        if (Council.Of(player) != house.Side)
        {
            player.Move(0, house.Door);
            player.Tell(new Message(Fights, "enclave_deny_entry"));
            return;
        }
        if (from == 0)
        {
            if (player.SendCompanionsAway())
            {
                player.Tell(new Message(Fights, "enclave_deny_pet_entry"));
            }
            foreach ((int room, int least) in house.Rooms)
            {
                player.OpenRoom(house.Cell(room), MayEnter(player, house, least));
            }
        }
        // a client that has gone in all the same
        if (house.Rooms.Any(r => house.Cell(r.Room) == cell && !MayEnter(player, house, r.Least)))
        {
            player.Move(house.Cell(house.Voting.Room), house.Voting.At + new Vector3(0, 0, 2));
            player.Tell(new Message(Fights, "enclave_deny_entry"));
        }
    }

    //=========================
    // what is known
    //=========================

    private sealed record Member(ulong Id, int Side, int Rank, string Name, long DutyAt, long DemotedAt, long ChallengedAt);

    private static async Task<List<Member>> Members(int side) => [.. (await Db.Query($"""
        SELECT m.character_id, m.side, m.`rank`, c.firstname, m.duty_at, m.demoted_at, m.challenged_at FROM {Db.Table("council_members")} m
          INNER JOIN {Db.Table("characters")} c ON (c.id = m.character_id AND c.archived = 0) WHERE m.side = {side} ORDER BY c.firstname
        """)).Select(r => new Member(r.Id(0), r.Int(1), r.Int(2), r.Text(3), (long)r.Number(4), (long)r.Number(5), (long)r.Number(6)))];

    private sealed record Vote(int Rank, int Phase, long EndsAt);

    private static async Task<List<Vote>> Votes(int side) =>
        [.. (await Db.Query($"SELECT `rank`, phase, ends_at FROM {Db.Table("council_votes")} WHERE side = {side} ORDER BY `rank`")).Select(r => new Vote(r.Int(0), r.Int(1), (long)r.Number(2)))];

    private sealed record Petition(ulong Id, int Rank, int Votes, int Won);

    private static async Task<List<Petition>> Petitions(int side) =>
        [.. (await Db.Query($"SELECT character_id, `rank`, votes, won FROM {Db.Table("council_petitions")} WHERE side = {side} ORDER BY character_id")).Select(r => new Petition(r.Id(0), r.Int(1), r.Int(2), r.Int(3)))];

    private static int Free(IReadOnlyList<Member> members, int rank) => rank == 0 ? int.MaxValue : RankRules.Seats(rank) - members.Count(m => m.Rank == rank);
    private static string Left(long until) => RankRules.Clock(TimeSpan.FromSeconds(until - Council.Now));
    private static async Task<bool> Yes(FormattableString question) => await Db.Query(question) is [Row row, ..] && row.Int(0) == 1;
    private static Task SetPhase(int side, int rank, int phase, int seconds) => Db.Query($"""
        INSERT INTO {Db.Table("council_votes")} (side, `rank`, phase, ends_at) VALUES ({side}, {rank}, {phase}, {Council.Now + seconds}) ON DUPLICATE KEY UPDATE phase = VALUES(phase), ends_at = VALUES(ends_at)
        """);

    private static void Tell(Player player, string key, (string, string) other = default, string name = "", int number = 0, string file = Ranks) =>
        player.Tell(new Message(file, key) { Other = name, OtherKey = other.Item1 == null ? ("", "") : other, Number = number });

    private Task<int?> Ask(Player player, string title, string prompt, IEnumerable<string> lines) =>
        Choose(player, title.StartsWith('@') ? title : $"@{Ranks}:{title}", prompt.StartsWith('@') ? prompt : $"@{Ranks}:{prompt}", lines);

    private async Task<int?> AskRank(Player player, int side, string prompt, IReadOnlyList<int> ranks) =>
        await Ask(player, "rank_selection", prompt, ranks.Select(r => $"@skl_n:{RankRules.Skill(side, r)}")) is { } line ? ranks[line] : null;

    private static string TitleOf(Enclave house, string kind) => $"@terminal_name:terminal_{house.Name}_enclave_{kind}";

    //=========================
    // the voting terminal
    //=========================

    private async Task VotingMenu(Player player, Enclave house)
    {
        string[] entries = ["vote_status", "petition", "record_vote", "accept_promotion", "demote_member", "recover_jedi_items"];
        if (await Ask(player, TitleOf(house, "voting"), "@terminal_detail:terminal_" + house.Name + "_enclave_voting", entries.Select(e => $"@{Ranks}:{e}")) is not { } chosen || !Here(player, house, house.Voting))
        {
            return;
        }
        int side = house.Side, rank = Council.RankOf(player, side);
        switch (entries[chosen])
        {
            case "vote_status": await ShowVotes(player, side); break;
            case "petition": await Petitions(player, side, rank); break;
            case "record_vote": await CastVote(player, side, rank); break;
            case "accept_promotion": await Accept(player, side, rank); break;
            case "demote_member": await Demote(player, side, rank); break;
            default:
                if (await councils.GiveRobes(player, side, rank))
                {
                    Tell(player, "items_recovered");
                }
                break;
        }
    }

    private async Task ShowVotes(Player player, int side)
    {
        if (await AskRank(player, side, "vote_status_select", [.. Enumerable.Range(1, RankRules.Leader)]) is not { } rank)
        {
            return;
        }
        List<Member> members = await Members(side);
        Vote? vote = (await Votes(side)).Find(v => v.Rank == rank);
        List<string> lines = [vote == null ? Free(members, rank) > 0 ? $"@{Ranks}:petition_open" : $"@{Ranks}:voting_closed"
            : $"@{Ranks}:{vote.Phase switch { Petitioning => "petition_open", Voting => "voting_open", _ => "acceptance_open" }} {Left(vote.EndsAt)}"];
        lines.AddRange((await Petitions(side)).Where(p => p.Rank == rank).Select(p => $"{members.Find(m => m.Id == p.Id)?.Name}: {p.Votes}"));
        await Ask(player, $"@skl_n:{RankRules.Skill(side, rank)}", "vote_status", lines);
    }

    private async Task Petitions(Player player, int side, int rank)
    {
        if (await AskRank(player, side, "vote_petition_select", [.. Enumerable.Range(1, RankRules.Leader)]) is not { } wanted)
        {
            return;
        }
        List<Member> members = await Members(side);
        List<Petition> petitions = await Petitions(side);
        Vote? vote = (await Votes(side)).Find(v => v.Rank == wanted);
        string? no = wanted <= rank ? "petition_already_have_rank" : petitions.Exists(p => p.Id == player.Id) ? "already_petitioning"
            : wanted != rank + 1 || player.Experience(Council.Experience) < RankRules.Cost(wanted) ? "petitioning_not_eligible"
            : vote is { Phase: not Petitioning } || Free(members, wanted) <= 0 || petitions.Exists(p => p.Rank == wanted && p.Won > 0) ? "petition_not_open"
            : petitions.Count(p => p.Rank == wanted) >= Council.Setting("council_petitions", 20) ? "petitioning_no_room" : null;
        if (no != null)
        {
            Tell(player, no);
            return;
        }
        await Db.Query($"INSERT IGNORE INTO {Db.Table("council_petitions")} (character_id, side, `rank`) VALUES ({player.Id}, {side}, {wanted})");
        if (vote == null)
        {
            await SetPhase(side, wanted, Petitioning, Council.Setting("council_petition_seconds", 86400));
        }
        Tell(player, "petitioning_complete");
    }

    private async Task CastVote(Player player, int side, int rank)
    {
        if (rank < 1)
        {
            Tell(player, "insufficient_rank_vote");
            return;
        }
        int[] open = [.. (await Votes(side)).Where(v => v.Phase == Voting).Select(v => v.Rank)];
        if (open.Length == 0)
        {
            Tell(player, "voting_not_open");
            return;
        }
        if (await AskRank(player, side, "vote_record_select", open) is not { } wanted)
        {
            return;
        }
        List<Petition> petitions = [.. (await Petitions(side)).Where(p => p.Rank == wanted)];
        if (!RankRules.MayVote(rank, wanted) || petitions.Exists(p => p.Id == player.Id))
        {
            Tell(player, "cant_vote_for_rank");
            return;
        }
        if (petitions.Count == 0)
        {
            Tell(player, "noone_to_vote_for");
            return;
        }
        List<Member> members = await Members(side);
        string[] names = [.. petitions.Select(p => members.Find(m => m.Id == p.Id)?.Name ?? "")];
        if (await Ask(player, "vote_player_selection", "vote_record_select_player", names) is not { } chosen)
        {
            return;
        }
        if (!(await Votes(side)).Exists(v => v.Rank == wanted && v.Phase == Voting))
        {
            Tell(player, "vote_time_expired");
        }
        else if (!await Yes($"SELECT {Db.Table("sf_CouncilVote")}({side * 100 + wanted}, {player.Id})"))
        {
            Tell(player, "already_voted");
        }
        else
        {
            await Db.Query($"UPDATE {Db.Table("council_petitions")} SET votes = votes + {RankRules.Weight(rank, wanted)} WHERE character_id = {petitions[chosen].Id} AND side = {side} AND `rank` = {wanted}");
            Tell(player, "vote_cast", name: names[chosen]);
        }
    }

    private async Task Accept(Player player, int side, int rank)
    {
        int wanted = rank + 1;
        if (!(await Petitions(side)).Exists(p => p.Id == player.Id && p.Won > 0))
        {
            Tell(player, (await Votes(side)).Exists(v => v.Rank == wanted && v.Phase == Accepting) ? "not_a_winner" : "acceptance_not_open");
            return;
        }
        if (player.Experience(Council.Experience) < RankRules.Cost(wanted))
        {
            Tell(player, "not_eligible_for_promotion");
            return;
        }
        if (!await Yes($"SELECT {Db.Table("sf_CouncilTake")}({player.Id}, {wanted}, {RankRules.Seats(wanted)})"))
        {
            Tell(player, "vote_last_seat_taken_body", Council.NameOf(side, wanted));
            return;
        }
        player.ChangeExperience(Council.Experience, -RankRules.Cost(wanted));
        Tell(player, "promotion_accepted");
        Council.OweAll((await Members(side)).Where(m => m.Id != player.Id && RankRules.Tier(m.Rank) == RankRules.Tier(wanted)).Select(m => m.Id), "force_rank:promotion_accepted_sub", "force_rank:promotion_accepted_body",
            target: player.Name, other: Council.NameOf(side, wanted));
        await councils.GiveRobes(player, side, wanted);
    }

    private async Task Demote(Player player, int side, int rank)
    {
        if (await AskRank(player, side, "demote_select_rank", [.. Enumerable.Range(1, RankRules.Leader)]) is not { } other)
        {
            return;
        }
        List<Member> members = await Members(side);
        Member? self = members.Find(m => m.Id == player.Id);
        Member[] who = [.. members.Where(m => m.Rank == other && m.Id != player.Id)];
        if (rank != RankRules.Leader && RankRules.Tier(rank) < RankRules.Tier(other) + 2)
        {
            Tell(player, "demote_too_low_rank");
            return;
        }
        if (self == null || self.DemotedAt + Council.Setting("council_demote_seconds", 86400) is var again && again > Council.Now)
        {
            Tell(player, "demote_too_soon", name: Left(self == null ? 0 : self.DemotedAt + Council.Setting("council_demote_seconds", 86400)));
            return;
        }
        if (who.Length == 0)
        {
            Tell(player, "no_players_in_rank");
            return;
        }
        if (await Ask(player, "demote_selection", "demote_select_player", who.Select(m => m.Name)) is not { } chosen)
        {
            return;
        }
        int cost = Council.Setting("council_demote_cost", 1000) * other;
        if (player.Experience(Council.Experience) < cost)
        {
            Tell(player, "insufficient_experience", number: cost);
            return;
        }
        if (!await Yes($"SELECT {Db.Table("sf_CouncilFall")}({who[chosen].Id}, {other}, {other - 1})"))
        {
            Tell(player, "demote_player_changed_rank");
            return;
        }
        await Db.Query($"UPDATE {Db.Table("council_members")} SET demoted_at = {Council.Now} WHERE character_id = {player.Id}");
        await councils.Change(player, side, -cost);
        Tell(player, "demote_player_complete", name: who[chosen].Name);
        Council.Owe(who[chosen].Id, 0, "force_rank:demote_request_sub", "force_rank:demote_request_body", name: player.Name);
        Council.OweAll(members.Where(m => m.Rank == other && m.Id != who[chosen].Id && m.Id != player.Id).Select(m => m.Id), "force_rank:demote_request_sub_rank", "force_rank:demote_request_body_rank",
            target: who[chosen].Name, you: player.Name);
    }

    //=========================
    // no confidence: the light council
    //=========================

    private sealed record Challenge(int Id, int Rank, ulong Challenger, ulong Target, long EndsAt, int For, int Against);

    private static async Task<List<Challenge>> Challenges(int side) => [.. (await Db.Query($"""
        SELECT id, `rank`, challenger_id, target_id, ends_at, votes_for, votes_against FROM {Db.Table("council_challenges")} WHERE side = {side} ORDER BY id
        """)).Select(r => new Challenge(r.Int(0), r.Int(1), r.Id(2), r.Id(3), (long)r.Number(4), r.Int(5), r.Int(6)))];

    private async Task ConfidenceMenu(Player player, Enclave house)
    {
        string[] entries = ["challenge_vote_status", "record_challenge_vote", "issue_challenge_vote"];
        if (await Ask(player, TitleOf(house, "challenge"), "@terminal_detail:terminal_light_enclave_challenge", entries.Select(e => $"@{Ranks}:{e}")) is not { } chosen || !Here(player, house, house.Challenge))
        {
            return;
        }
        int rank = Council.RankOf(player, house.Side);
        List<Member> members = await Members(house.Side);
        List<Challenge> open = await Challenges(house.Side);
        string NameOf(ulong id) => members.Find(m => m.Id == id)?.Name ?? "";
        if (chosen == 2)
        {
            await CallVote(player, rank, members, open);
            return;
        }
        if (chosen == 1)
        {
            open.RemoveAll(c => rank > c.Rank || c.Target == player.Id);     // "Everyone at the challenged rank and lower can vote"
        }
        if (open.Count == 0)
        {
            Tell(player, "no_challenge_votes");
            return;
        }
        if (await Ask(player, chosen == 0 ? "challenge_vote_status_title" : "challenge_vote_record_vote_title", chosen == 0 ? "challenge_vote_status_select" : "challenge_vote_record_vote",
            open.Select(c => $"{NameOf(c.Target)} {Left(c.EndsAt)}")) is not { } line)
        {
            return;
        }
        Challenge about = open[line];
        if (chosen == 0)
        {
            await Ask(player, "challenge_vote_status_title", $"@skl_n:{RankRules.Skill(house.Side, about.Rank)}", [NameOf(about.Target), $"@{Ranks}:vote_for {about.For}", $"@{Ranks}:vote_against {about.Against}", Left(about.EndsAt)]);
            return;
        }
        if (await Ask(player, "challenge_vote_record_vote_title", "challenge_vote_record_vote", [$"@{Ranks}:vote_for", $"@{Ranks}:vote_against"]) is not { } how)
        {
            return;
        }
        if (!(await Challenges(house.Side)).Exists(c => c.Id == about.Id && c.EndsAt > Council.Now))
        {
            Tell(player, "vote_time_expired");
        }
        else if (!await Yes($"SELECT {Db.Table("sf_CouncilVote")}({1000 + about.Id}, {player.Id})"))
        {
            Tell(player, "already_voted");
        }
        else
        {
            await Db.Query($"UPDATE {Db.Table("council_challenges")} SET votes_for = votes_for + {(how == 0 ? 1 : 0)}, votes_against = votes_against + {how} WHERE id = {about.Id}");
            Tell(player, "challenge_vote_success");
        }
    }

    private async Task CallVote(Player player, int rank, List<Member> members, List<Challenge> open)
    {
        int above = rank + 1, cost = Council.Setting("council_confidence_cost", 1000) * above;
        Member? self = members.Find(m => m.Id == player.Id);
        if (rank < 1 || rank == RankRules.Leader || self == null)
        {
            Tell(player, rank < 1 ? "no_challenge_vote_low_rank" : "no_challenge_vote_leader");
            return;
        }
        long again = self.ChallengedAt + Council.Setting("council_confidence_again_seconds", 604800);
        if (again > Council.Now)
        {
            Tell(player, "challenge_too_soon", name: Left(again));
            return;
        }
        if (open.Count >= Council.Setting("council_confidence_most", 10))
        {
            Tell(player, "vote_challenge_too_many");
            return;
        }
        Member[] who = [.. members.Where(m => m.Rank == above)];
        if (who.Length == 0)
        {
            Tell(player, "no_players_in_rank");
            return;
        }
        if (await Ask(player, "challenge_vote_select_name_title", "challenge_vote_select_name", who.Select(m => m.Name)) is not { } chosen)
        {
            return;
        }
        if (player.Experience(Council.Experience) < cost)
        {
            Tell(player, "vote_challenge_not_enough_xp");
            return;
        }
        if ((await Challenges(RankRules.Light)).Exists(c => c.Target == who[chosen].Id))
        {
            Tell(player, "vote_challenge_already_challenged", name: who[chosen].Name);
            return;
        }
        await Db.Query($"UPDATE {Db.Table("council_members")} SET challenged_at = {Council.Now} WHERE character_id = {player.Id}");
        await Db.Query($"""
            INSERT INTO {Db.Table("council_challenges")} (side, `rank`, challenger_id, target_id, ends_at, votes_for)
              VALUES ({RankRules.Light}, {above}, {player.Id}, {who[chosen].Id}, {Council.Now + Council.Setting("council_confidence_seconds", 86400)}, 0)
            """);
        await councils.Change(player, RankRules.Light, -cost);
        Tell(player, "vote_challenge_initiated", name: who[chosen].Name);
        Council.OweAll(members.Where(m => m.Rank <= above && m.Id != player.Id).Select(m => m.Id), "force_rank:challenge_vote_begun_sub", "force_rank:challenge_vote_begun_body", target: player.Name, name: who[chosen].Name);
    }

    private static async Task CountConfidence(Challenge vote, List<Member> members)
    {
        Member? target = members.Find(m => m.Id == vote.Target);
        IEnumerable<ulong> all = members.Where(m => m.Rank <= vote.Rank).Select(m => m.Id);
        await Db.Query($"DELETE FROM {Db.Table("council_challenges")} WHERE id = {vote.Id}");
        await Db.Query($"DELETE FROM {Db.Table("council_ballots")} WHERE vote = {1000 + vote.Id}");
        if (target == null || target.Rank != vote.Rank)
        {
            Council.OweAll(all, "force_rank:challenge_vote_cancelled_sub", "force_rank:challenge_vote_cancelled_body", name: target?.Name ?? "");
        }
        else if (vote.EndsAt <= Council.Now)
        {
            bool passes = RankRules.Passes(vote.For, vote.Against) && await Yes($"SELECT {Db.Table("sf_CouncilFall")}({vote.Target}, {vote.Rank}, {vote.Rank - 1})");
            Council.OweAll(all.Append(vote.Target).Distinct(), passes ? "force_rank:challenge_vote_success_sub" : "force_rank:challenge_vote_fail_sub",
                passes ? "force_rank:challenge_vote_success_body" : "force_rank:challenge_vote_fail_body", target: target.Name, name: vote.For.ToString(), number: vote.Against);
        }
    }

    //=========================
    // the arena: the dark council
    //=========================

    private static (long Number, long ClosesAt, long EndsAt) Period()
    {
        long length = Council.Setting("council_period_seconds", 108000), number = Council.Now / length, end = (number + 1) * length;
        return (number, end - Council.Setting("council_closed_seconds", 21600), end);
    }

    private async Task ArenaMenu(Player player, Enclave house)
    {
        string[] entries = ["ch_terminal_view_scores", "ch_terminal_view_challenges", "ch_terminal_accept_challenge", "ch_terminal_issue_challenge", "ch_terminal_arena_status"];
        if (await Ask(player, TitleOf(house, "challenge"), "@terminal_detail:terminal_dark_enclave_challenge", entries.Select(e => $"@{Fights}:{e}")) is not { } chosen || !Here(player, house, house.Challenge))
        {
            return;
        }
        int side = house.Side, rank = Council.RankOf(player, side);
        List<Challenge> open = await Challenges(side);
        switch (chosen)
        {
            case 0:
                Dictionary<int, int> scores = (await Db.Query($"SELECT `rank`, score FROM {Db.Table("council_scores")} WHERE `rank` > 0")).ToDictionary(r => r.Int(0), r => r.Int(1));
                await Ask(player, $"@{Fights}:ch_terminal_view_scores", $"@{Fights}:ch_rank_scores", Enumerable.Range(1, RankRules.Leader).Select(r => $"@skl_n:{RankRules.Skill(side, r)}: {scores.GetValueOrDefault(r)}"));
                break;
            case 1:
                int[] ranks = [.. open.Select(c => c.Rank).Distinct().Order()];
                if (ranks.Length == 0)
                {
                    Tell(player, "ch_no_challenges_to_view", file: Fights);
                }
                else if (await AskRank(player, side, $"@{Fights}:ch_select_active_challenges", ranks) is { } shown)
                {
                    List<Member> all = await Members(side);
                    await Ask(player, $"@{Fights}:ch_terminal_view_challenges", $"@{Fights}:ch_terminal_pending", open.Where(c => c.Rank == shown).Select(c => $"{all.Find(m => m.Id == c.Challenger)?.Name} {Left(c.EndsAt)}"));
                }
                break;
            case 2: await AcceptChallenge(player, house, rank, [.. open.Where(c => c.Rank == rank && c.Target == 0)]); break;
            case 3: await IssueChallenge(player, side, rank, open); break;
            default:
                (_, long closes, long ends) = Period();
                bool isOpen = Council.Now < closes;
                long left = (isOpen ? closes : ends) - Council.Now;
                if (left < 60)
                {
                    Tell(player, isOpen ? "ch_terminal_arena_close_imminent" : "ch_terminal_arena_open_imminent", file: Fights);
                }
                else
                {
                    Tell(player, isOpen ? "ch_terminal_arena_close_in" : "ch_terminal_arena_open_in", name: RankRules.Clock(TimeSpan.FromSeconds(left)), file: Fights);
                }
                break;
        }
    }

    private async Task<bool> Sure(Player player, string key) => await Show(player, new Window("Script.messageBox").Set("bg.caption.lblTitle", "Text", $"@{Fights}:ch_terminal_{(key.Contains("accept") ? "accept" : "issue")}_challenge")
        .Set("Prompt.lblPrompt", "Text", $"@{Fights}:{key}").Set("btnRevert", "Visible", "false").Set("", "Size", "480,320").Set("btnOk", "Text", "@yes").Set("btnCancel", "Text", "@no").On("", Window.Ok).On("", Window.Cancelled)) is { Event: 0 };

    private async Task IssueChallenge(Player player, int side, int rank, List<Challenge> open)
    {
        int above = rank + 1;
        List<Member> members = await Members(side);
        string? no = rank < 1 ? "ch_terminal_cant_challenge_rank" : rank == RankRules.Leader ? "ch_terminal_cant_challenge_rank_bounds" : Council.Now >= Period().ClosesAt ? "ch_terminal_arena_closed"
            : Free(members, above) > 0 ? "ch_terminal_no_need_challenge" : player.Experience(Council.Experience) < RankRules.Cost(above) ? "ch_terminal_notenoughexp" : null;
        if (no != null)
        {
            Tell(player, no, file: Fights);
            return;
        }
        if (open.Exists(c => c.Challenger == player.Id) || !await Sure(player, "ch_terminal_verify_challenge") || (await Challenges(side)).Exists(c => c.Challenger == player.Id))
        {
            return;
        }
        await Db.Query($"INSERT INTO {Db.Table("council_challenges")} (side, `rank`, challenger_id, ends_at) VALUES ({side}, {above}, {player.Id}, {Council.Now + Council.Setting("council_answer_seconds", 3600)})");
        await Db.Query($"INSERT INTO {Db.Table("council_scores")} (`rank`, issued) VALUES ({above}, 1) ON DUPLICATE KEY UPDATE issued = issued + 1");
        Tell(player, "challenge_issued_challenger", number: above, file: Fights);
        Council.OweAll(members.Where(m => m.Rank == above).Select(m => m.Id), "pvp_rating:challenge_issued_subject_header", "pvp_rating:challenge_issued_rank", target: player.Name, number: above);
    }

    private async Task AcceptChallenge(Player player, Enclave house, int rank, Challenge[] mine)
    {
        if (mine.Length == 0)
        {
            Tell(player, "ch_terminal_no_challenges_for_rank", file: Fights);
            return;
        }
        List<Member> members = await Members(house.Side);
        string NameOf(ulong id) => members.Find(m => m.Id == id)?.Name ?? "";
        if (await Ask(player, $"@{Fights}:ch_terminal_accept_challenge", $"@{Fights}:ch_terminal_choose_challenge", mine.Select(c => $"{NameOf(c.Challenger)} {Left(c.EndsAt)}")) is not { } chosen
            || !await Sure(player, "ch_terminal_verify_accept_challenge") || !Here(player, house, house.Challenge) || player.IsDead)
        {
            return;
        }
        Challenge challenge = mine[chosen];
        if (mMatch is { } on)
        {
            player.Tell(new Message(Fights, "arena_duelist_already_engaged") { Target = on.Challenger.Name });
            return;
        }
        if (Council.RankOf(player, house.Side) != challenge.Rank)
        {
            Tell(player, "ch_terminal_challenge_wrong_rank", file: Fights);
            return;
        }
        // Nobody else can have it from here on.
        await Db.Query($"UPDATE {Db.Table("council_challenges")} SET target_id = {player.Id} WHERE id = {challenge.Id} AND target_id = 0");
        if (!(await Challenges(house.Side)).Exists(c => c.Id == challenge.Id && c.Target == player.Id) || mMatch != null)
        {
            Tell(player, "ch_terminal_challenge_no_more", file: Fights);
            return;
        }
        await Db.Query($"UPDATE {Db.Table("council_scores")} SET answered = answered + 1 WHERE `rank` = {rank}");
        Player challenger = new(challenge.Challenger);
        Match match = mMatch = new(challenge.Id, rank, challenger, player, World.Time + TimeSpan.FromMinutes(20));
        Council.OweAll(members.Where(m => m.Rank == rank || m.Rank == rank - 1).Select(m => m.Id), "pvp_rating:challenge_accepted_subject_header", "pvp_rating:challenge_accepted", target: NameOf(challenge.Challenger),
            you: player.Name, number: rank);
        if (!challenger.Exists || !challenger.IsConnected || challenger.Building != house.Building || challenger.IsDead || challenger.IsIncapacitated)
        {
            Tell(player, "ch_terminal_challenger_forfeit", file: Fights);
            if (challenger.Exists)
            {
                Tell(challenger, "ch_terminal_challenger_forfeit_ch", file: Fights);
            }
            await Decide(match, true);
            return;
        }
        challenger.Move(house.Cell(ArenaHall), new(-7, -47.42f, -80));
        player.Move(house.Cell(ArenaHall), new(7, -47.42f, -80));
        Council.Duels.Add((challenger.Id, player.Id));
        Council.Duels.Add((player.Id, challenger.Id));
        challenger.Feud(player, TimeSpan.FromMinutes(20));
    }

    // Who leaves the arena, or the game, has lost; and so has the challenger when it takes too long (our own choice).
    private void Watch()
    {
        if (mMatch is not { } match || Council.Duels.Count == 0)
        {
            return;
        }
        ulong arena = mHouses[1].Cell(ArenaHall);
        bool In(Player player) => player.Exists && player.IsConnected && player.Parent == arena;
        // They are on their way for a moment.
        if (World.Time > match.Until - TimeSpan.FromMinutes(20) + TimeSpan.FromSeconds(6) && (!In(match.Challenger) || !In(match.Defender) || World.Time > match.Until))
        {
            _ = Decide(match, !In(match.Challenger) || In(match.Defender));
        }
    }

    private async Task Decide(Match match, bool challengerLoses)
    {
        if (mMatch != match)
        {
            return;
        }
        mMatch = null;
        Council.Duels.Clear();
        match.Challenger.Feud(match.Defender, TimeSpan.Zero);
        int side = RankRules.Dark, rank = match.Rank;
        List<Member> members = await Members(side);
        await Db.Query($"DELETE FROM {Db.Table("council_challenges")} WHERE id = {match.Challenge}");
        string challenger = members.Find(m => m.Id == match.Challenger.Id)?.Name ?? "", defender = members.Find(m => m.Id == match.Defender.Id)?.Name ?? "";
        if (challengerLoses)
        {
            Council.Owe(match.Challenger.Id, -Council.Setting("council_lost_challenge", 1000) * rank);
        }
        else if (await Yes($"SELECT {Db.Table("sf_CouncilFall")}({match.Defender.Id}, {rank}, {rank - 1})") && await Yes($"SELECT {Db.Table("sf_CouncilFall")}({match.Challenger.Id}, {rank - 1}, {rank})"))
        {
            Council.Owe(match.Challenger.Id, -RankRules.Cost(rank));
            await councils.GiveRobes(match.Challenger, side, rank);
        }
        Council.OweAll(members.Where(m => m.Rank == rank || m.Rank == rank - 1).Select(m => m.Id), "pvp_rating:challenge_concluded_subject_header",
            challengerLoses ? "pvp_rating:challenge_concluded_defender_win" : "pvp_rating:challenge_concluded_challenger_won", target: challenger, you: defender, number: rank);
    }

    //=========================
    // the clock
    //=========================

    private async Task Tick()
    {
        mTicks = true;
        try
        {
            // Those whose character has been deleted leave their place.
            await Db.Query($"DELETE m FROM {Db.Table("council_members")} m LEFT JOIN {Db.Table("characters")} c ON (c.id = m.character_id AND c.archived = 0) WHERE c.id IS NULL");
            await Db.Query($"DELETE p FROM {Db.Table("council_petitions")} p LEFT JOIN {Db.Table("council_members")} m ON (m.character_id = p.character_id AND m.side = p.side AND m.`rank` = p.`rank` - 1) WHERE m.character_id IS NULL");
            foreach (Enclave house in mHouses)
            {
                List<Member> members = await Members(house.Side);
                await Duties(house.Side, members);
                foreach (Vote vote in await Votes(house.Side))
                {
                    if (vote.EndsAt <= Council.Now)
                    {
                        await Next(house.Side, vote, members);
                    }
                }
                await Offer(house.Side, members);
                foreach (Challenge challenge in await Challenges(house.Side))
                {
                    if (house.Side == RankRules.Light)
                    {
                        if (challenge.EndsAt <= Council.Now || members.Find(m => m.Id == challenge.Target)?.Rank != challenge.Rank)
                        {
                            await CountConfidence(challenge, members);
                        }
                    }
                    else if (challenge.EndsAt <= Council.Now && mMatch?.Challenge != challenge.Id)
                    {
                        await Db.Query($"DELETE FROM {Db.Table("council_challenges")} WHERE id = {challenge.Id}");
                        Council.OweAll(members.Where(m => m.Rank == challenge.Rank || m.Id == challenge.Challenger).Select(m => m.Id), "pvp_rating:challenge_timout_subject_header", "pvp_rating:challenge_concluded_timeout",
                            target: members.Find(m => m.Id == challenge.Challenger)?.Name ?? "", number: challenge.Rank);
                    }
                }
            }
            await CountPeriod();
        }
        finally
        {
            mTicks = false;
        }
    }

    // "All members of Rank 1 or higher must pay experience each day to remain in their current positions."
    private static async Task Duties(int side, List<Member> members)
    {
        int every = Council.Setting("council_duty_seconds", 86400), cost = Council.Setting("council_duty", 100);
        foreach (Member member in members.Where(m => m.Rank > 0 && m.DutyAt <= Council.Now))
        {
            // Without a time yet he has just come to his rank; and a server that was away for a week doesn't ask for all of it at once.
            await Db.Query($"UPDATE {Db.Table("council_members")} SET duty_at = {Council.Now + every} WHERE character_id = {member.Id}");
            if (member.DutyAt > 0)
            {
                Council.Owe(member.Id, -cost * member.Rank, "force_rank:xp_maintenace_sub", "force_rank:xp_maintenance_body", number: cost * member.Rank);
            }
        }
        // Whoever stays away can't keep a place for ever: once he owes more than he has he is demoted, and owes nothing more.
        foreach (Row row in await Db.Query($"""
            SELECT m.character_id, m.`rank`, IFNULL(MAX(x.value), 0) + SUM(d.experience) FROM {Db.Table("council_members")} m
              INNER JOIN {Db.Table("council_dues")} d ON (d.character_id = m.character_id) LEFT JOIN {Db.Table("character_xp")} x ON (x.character_id = m.character_id AND x.xp_id = (SELECT id FROM {Db.Table("xp_types")} WHERE xp_type = 'force_rank_xp'))
             WHERE m.side = {side} AND m.`rank` > 0 GROUP BY m.character_id, m.`rank` HAVING IFNULL(MAX(x.value), 0) + SUM(d.experience) < 0 AND MIN(d.created_at) < {Council.Now - 600}
            """))
        {
            if (await Yes($"SELECT {Db.Table("sf_CouncilFall")}({row.Id(0)}, {row.Int(1)}, {row.Int(1) - 1})"))
            {
                Council.Owe(row.Id(0), -row.Int(2), "force_rank:demote_xp_debt_sub", "force_rank:demote_xp_debt_body");
            }
        }
    }

    // The term of a vote is over: what comes after it.
    private static async Task Next(int side, Vote vote, List<Member> members)
    {
        List<Petition> petitions = [.. (await Petitions(side)).Where(p => p.Rank == vote.Rank)];
        (string, string) name = Council.NameOf(side, vote.Rank);
        if (vote.Phase == Petitioning && petitions.Count > 0)
        {
            int seconds = Council.Setting("council_vote_seconds", 86400);
            await SetPhase(side, vote.Rank, Voting, seconds);
            Council.OweAll(members.Where(m => RankRules.MayVote(m.Rank, vote.Rank) && !petitions.Exists(p => p.Id == m.Id)).Select(m => m.Id), "force_rank:vote_cycle_begun_sub", "force_rank:vote_cycle_begun_body",
                target: RankRules.Clock(TimeSpan.FromSeconds(seconds)), other: name);
            if (side == RankRules.Dark && petitions.Count > 1)
            {
                Council.OweAll(petitions.Select(p => p.Id), "pvp_rating:pvp_action_message", "pvp_rating:suddendeath_target");
            }
            return;
        }
        if (vote.Phase == Voting && petitions.Count > 0)
        {
            await CountVotes(side, vote, petitions, members, name);
            return;
        }
        foreach (Petition late in petitions.Where(p => p.Won == 1))
        {
            Council.Owe(late.Id, 0, "force_rank:acceptance_expired_sub", "force_rank:acceptance_expired_body", other: name);
        }
        await Db.Query($"DELETE FROM {Db.Table("council_petitions")} WHERE side = {side} AND `rank` = {vote.Rank} AND won < 2");
        await Db.Query($"DELETE FROM {Db.Table("council_votes")} WHERE side = {side} AND `rank` = {vote.Rank}");
    }

    private static async Task CountVotes(int side, Vote vote, List<Petition> petitions, List<Member> members, (string, string) name)
    {
        int places = Free(members, vote.Rank), ballot = side * 100 + vote.Rank;
        IReadOnlyList<ulong> winners = RankRules.Winners(petitions.Select(p => (p.Id, p.Votes)), places, Random.Shared.NextDouble);
        foreach (ulong winner in winners)
        {
            await Db.Query($"UPDATE {Db.Table("council_petitions")} SET won = {(places > 0 ? 1 : 2)} WHERE character_id = {winner} AND side = {side} AND `rank` = {vote.Rank}");
            Council.Owe(winner, 0, "force_rank:vote_win_sub", places > 0 ? "force_rank:vote_win_body" : "force_rank:vote_win_no_slot_body");
        }
        await Db.Query($"DELETE FROM {Db.Table("council_petitions")} WHERE side = {side} AND `rank` = {vote.Rank} AND won = 0");
        HashSet<ulong> voted = [.. (await Db.Query($"SELECT voter_id FROM {Db.Table("council_ballots")} WHERE vote = {ballot}")).Select(r => r.Id(0))];
        await Db.Query($"DELETE FROM {Db.Table("council_ballots")} WHERE vote = {ballot}");
        int cost = Council.Setting("council_missed_vote", 100) * vote.Rank;
        foreach (Member member in members.Where(m => RankRules.MayVote(m.Rank, vote.Rank) && !voted.Contains(m.Id) && !petitions.Exists(p => p.Id == m.Id)))
        {
            Council.Owe(member.Id, -cost, "force_rank:vote_missed_sub", "force_rank:vote_missed_body", other: name, number: cost);
        }
        if (places > 0)
        {
            await SetPhase(side, vote.Rank, Accepting, Council.Setting("council_accept_seconds", 86400));
        }
        else
        {
            await Db.Query($"DELETE FROM {Db.Table("council_votes")} WHERE side = {side} AND `rank` = {vote.Rank}");
        }
    }

    // Who has won without a place gets the next one that becomes free.
    private static async Task Offer(int side, List<Member> members)
    {
        foreach (Petition waits in (await Petitions(side)).Where(p => p.Won == 2 && Free(members, p.Rank) > 0))
        {
            await Db.Query($"UPDATE {Db.Table("council_petitions")} SET won = 1 WHERE character_id = {waits.Id}");
            await SetPhase(side, waits.Rank, Accepting, Council.Setting("council_accept_seconds", 86400));
            Council.Owe(waits.Id, 0, "force_rank:vote_seat_available_sub", "force_rank:vote_seat_available_body", other: Council.NameOf(side, waits.Rank));
        }
    }

    // The arena's period is over: how the ranks have met their challenges. Which one was counted last stands with the rank 0, which nobody challenges.
    private static async Task CountPeriod()
    {
        long number = Period().Number;
        var rows = await Db.Query($"SELECT `rank`, score, issued, answered FROM {Db.Table("council_scores")}");
        long counted = rows.FirstOrDefault(r => r.Int(0) == 0) is { } last ? (long)last.Number(1) : -1;
        if (counted == number)
        {
            return;
        }
        await Db.Query($"INSERT INTO {Db.Table("council_scores")} (`rank`, score) VALUES (0, {number}) ON DUPLICATE KEY UPDATE score = VALUES(score)");
        if (counted < 0)
        {
            return;
        }
        foreach (Row row in rows.Where(r => r.Int(0) > 0))
        {
            int rank = row.Int(0), score = RankRules.Score(row.Int(1), row.Int(2), row.Int(3));
            if (score <= -Council.Setting("council_score", 8))
            {
                List<Member> members = await Members(RankRules.Dark);
                foreach (Member weak in members.Where(m => m.Rank == rank))
                {
                    await Yes($"SELECT {Db.Table("sf_CouncilFall")}({weak.Id}, {rank}, 0)");
                }
                Council.OweAll(members.Select(m => m.Id), "pvp_rating:ch_terminal_demote_subject", "pvp_rating:ch_terminal_demote_rank_penalty", number: rank);
                score = 0;
            }
            await Db.Query($"UPDATE {Db.Table("council_scores")} SET score = {score}, issued = 0, answered = 0 WHERE `rank` = {rank}");
        }
    }
}
