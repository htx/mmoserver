using System.Globalization;
using System.Numerics;

namespace Scripts.Jedi;

/// <summary>To which council somebody belongs, and with which rank: by his skills, which jedi/councils.cs keeps as the database has them.</summary>
internal static class Council
{
    public const string Texts = "force_rank", Fights = "pvp_rating", Experience = "force_rank_xp";

    /// <summary>0: to none.</summary>
    public static int Of(Player player) => player.HasSkill(RankRules.Skill(RankRules.Light, 0)) ? RankRules.Light : player.HasSkill(RankRules.Skill(RankRules.Dark, 0)) ? RankRules.Dark : 0;

    /// <summary>-1: he belongs to none.</summary>
    public static int RankOf(Player player, int side) => side == 0 ? -1 : Enumerable.Range(0, RankRules.Leader + 1).LastOrDefault(r => player.HasSkill(RankRules.Skill(side, r)), -1);

    public static string FactionOf(int side) => side == RankRules.Light ? "rebel" : "imperial";
    public static string EnemyOf(int side) => side == RankRules.Light ? "imperial" : "rebel";

    /// <summary>The client's name of a rank for %TO.</summary>
    public static (string, string) NameOf(int side, int rank) => ("skl_n", RankRules.Skill(side, rank));

    public static long Now => DateTimeOffset.UtcNow.ToUnixTimeSeconds();
    public static int Setting(string name, long otherwise) => (int)Force.Setting(name, otherwise);

    /// <summary>
    /// Something for somebody who may be on another planet, or not in the game: experience of the ranks, a mail, or both. "This loss may not take effect until your next login" (client).
    /// </summary>
    public static void Owe(ulong who, int experience, string subject = "", string body = "", string target = "", string you = "", (string File, string Key) other = default, string name = "", int number = 0) =>
        Db.Execute($"""
            INSERT INTO {Db.Table("council_dues")} (character_id, experience, subject, body, target, you, other, number, created_at)
              VALUES ({who}, {experience}, {subject}, {body}, {target}, {you}, {(other.File is null or "" ? name : $"@{other.File}:{other.Key}")}, {number}, {Now})
            """);

    /// <summary>The same mail to all of these.</summary>
    public static void OweAll(IEnumerable<ulong> who, string subject, string body, string target = "", string you = "", (string File, string Key) other = default, string name = "", int number = 0)
    {
        foreach (ulong one in who)
        {
            Owe(one, 0, subject, body, target, you, other, name, number);
        }
    }

    /// <summary>Those who fight in the arena now, both ways: what they do to each other counts though they are of the same side.</summary>
    public static readonly HashSet<(ulong, ulong)> Duels = [];
}

/// <summary>
/// The members of the two councils, wherever they are (docs/JEDI.md, "The ranks"): the skills follow the rank that the database has, what is due is given, kills count, and whoever
/// gives up a rank leaves. Runs in every zone; votes and challenges are jedi/enclaves.cs.
/// </summary>
internal sealed class Councils : Script
{
    public static readonly (ulong Building, Vector3 Door)[] Enclaves = [(8525417, new(-5583, 87.7f, 4912)), (3435626, new(5078, 79, 310))];

    private readonly HashSet<ulong> mAsked = [];
    private Dictionary<string, int> mRobes = [];

    protected override async Task Run()
    {
        mRobes = (await Db.Query($"SELECT object_string, id FROM {Db.Table("item_types")} WHERE object_string LIKE 'object/tangible/wearables/robe/shared\\_robe\\_jedi\\_%\\_s0_.iff'"))
            .ToDictionary(r => r.Text(0)[(r.Text(0).IndexOf("jedi_") + 5)..^4], r => r.Int(1));
        On("creature_died", Died);
        On("hunter_beaten", e => { if (e.Number("master") != 0) { _ = Gain(new Player(e.Source), e.Subject, Council.Setting("council_kill", 750)); } });
        On("rank_given_up", e => _ = Leaves(new Player(e.Subject)));
        On("command_used", e => { if (e.Text("command").Equals("showcouncilrank", StringComparison.OrdinalIgnoreCase)) { _ = ShowRanks(new Player(e.Subject)); } });
        while (true)
        {
            await Delay(TimeSpan.FromSeconds(5));
            await LookAfter([.. World.Players.Where(p => p.IsReady && p.HasSkill(Knights.Knight))]);
        }
    }

    //=========================
    // becoming a member, and leaving
    //=========================

    /// <summary>He has passed the trials of a knight.</summary>
    public async Task Welcome(Player player, int side)
    {
        await Db.Query($"""
            INSERT INTO {Db.Table("council_members")} (character_id, side, `rank`, joined_at) VALUES ({player.Id}, {side}, 0, {Council.Now})
              ON DUPLICATE KEY UPDATE side = VALUES(side), `rank` = 0, joined_at = VALUES(joined_at), duty_at = 0
            """);
        Follow(player, side, 0);
        player.Bind(Council.FactionOf(side));
        player.Tell(new Message(Council.Texts, "council_joined") { OtherKey = ("skl_n", $"force_rank_{RankRules.SideName(side)}") });
        player.AddWaypoint("Jedi Enclave", Enclaves[side - 1].Door, "yavin4");
        await GiveRobes(player, side, 0);
    }

    /// <summary>"Revoking this skill will remove you completely from the Force Rank System."</summary>
    private async Task Leaves(Player player)
    {
        if (Council.Of(player) is not (> 0 and var side) || !mAsked.Add(player.Id))
        {
            return;
        }
        try
        {
            Window ask = new Window("Script.messageBox").Set("bg.caption.lblTitle", "Text", "@jedi_spam:confirm_revoke_title").Set("Prompt.lblPrompt", "Text", "@jedi_spam:confirm_revoke_prompt")
                .Set("btnRevert", "Visible", "false").Set("btnOk", "Text", "@yes").Set("btnCancel", "Text", "@no").On("", Window.Ok).On("", Window.Cancelled);
            if (await Show(player, ask) is not { Event: 0 } || Council.Of(player) != side)
            {
                return;
            }
            await Db.Query($"DELETE FROM {Db.Table("council_petitions")} WHERE character_id = {player.Id}");
            await Db.Query($"DELETE FROM {Db.Table("council_members")} WHERE character_id = {player.Id}");
            player.DropSkills("force_rank_");
            player.Tell(new Message(Council.Texts, "council_left") { OtherKey = ("skl_n", $"force_rank_{RankRules.SideName(side)}") });
        }
        finally
        {
            mAsked.Remove(player.Id);
        }
    }

    /// <summary>The robes of his rank and those below it that he hasn't got. False: there was none to give.</summary>
    public async Task<bool> GiveRobes(Player player, int side, int rank)
    {
        bool given = false;
        foreach (int robe in Enumerable.Range(0, rank + 1).Select(RankRules.Robe).Where(r => r > 0))
        {
            if (!mRobes.TryGetValue($"{RankRules.SideName(side)}_s0{robe}", out int type) || player.Has(7, type))
            {
                continue;
            }
            if (!player.HasRoomFor(1))
            {
                player.Tell(new Message("jedi_spam", "inventory_full_jedi_robe"));
                break;
            }
            given |= await player.Receive(7, type) != null;
        }
        return given;
    }

    //=========================
    // what the database has for them
    //=========================

    // His skills as his rank wants them.
    private static void Follow(Player player, int side, int rank)
    {
        int had = Council.RankOf(player, side);
        if (had == rank)
        {
            return;
        }
        for (int one = Math.Max(had, 0); one <= rank; one++)
        {
            if (!player.HasSkill(RankRules.Skill(side, one)))
            {
                player.Teach(RankRules.Skill(side, one));
            }
        }
        for (int one = had; one > rank; one--)
        {
            player.DropSkills(RankRules.Skill(side, one));
        }
        if (had >= 0)
        {
            player.Tell(new Message(Council.Texts, had < rank ? "rank_gained" : "rank_lost") { OtherKey = Council.NameOf(side, rank) });
        }
        // Titles that stay whatever becomes of him: the last is his "by reaching rank 8" (players' guide), the other one's rank is our own choice.
        foreach ((int from, string title) in ((int, string)[])[(RankRules.Guardian, "force_title_jedi_rank_04"), (RankRules.Master, "force_title_jedi_master")])
        {
            if (rank >= from && !player.HasSkill(title))
            {
                player.Teach(title);
            }
        }
    }

    private async Task LookAfter(IReadOnlyList<Player> knights)
    {
        if (knights.Count == 0)
        {
            return;
        }
        Dictionary<ulong, (int Side, int Rank)> members = [];
        string ids = string.Join(',', knights.Select(k => k.Id));
        foreach (Row row in await Db.Query($"SELECT character_id, side, `rank` FROM {Db.Table("council_members")} WHERE FIND_IN_SET(character_id, {ids})"))
        {
            members[row.Id(0)] = (row.Int(1), row.Int(2));
        }
        foreach (Player player in knights.Where(k => k.IsConnected))
        {
            if (!members.TryGetValue(player.Id, out var member))
            {
                if (Council.Of(player) != 0)
                {
                    player.DropSkills("force_rank_");
                }
                continue;
            }
            Follow(player, member.Side, member.Rank);
            player.Bind(Council.FactionOf(member.Side));
        }
        if (members.Count == 0)
        {
            return;
        }
        foreach (Row due in await Db.Query($"SELECT id, character_id, experience, subject, body, target, you, other, number FROM {Db.Table("council_dues")} WHERE FIND_IN_SET(character_id, {ids}) ORDER BY id"))
        {
            Player player = new(due.Id(1));
            if (!player.IsConnected || await Db.Query($"SELECT {Db.Table("sf_CouncilDue")}({due.Id(0)})") is not [Row taken, ..] || taken.Int(0) != 1)
            {
                continue;
            }
            if (due.Text(3) != "" && Key(due.Text(3)) is var subject && Key(due.Text(4)) is var body)
            {
                string other = due.Text(7);
                player.Mail(new Message(subject.File, subject.Key), new Message(body.File, body.Key)
                {
                    Target = due.Text(5), You = due.Text(6), Other = other.StartsWith('@') ? "" : other, OtherKey = other.StartsWith('@') ? Key(other[1..]) : ("", ""), Number = due.Int(8)
                });
            }
            if (due.Int(2) != 0 && members.TryGetValue(player.Id, out var member))
            {
                await Change(player, member.Side, due.Int(2));
            }
        }
        await SetRivals(members);
    }

    private static (string File, string Key) Key(string text) => text.Split(':') is [var file, var key] ? (file, key) : ("", "");

    /// <summary>More or less experience of the ranks; who hasn't got it any more to lose is demoted, and begins there at nothing.</summary>
    public async Task Change(Player player, int side, int experience)
    {
        if (experience > 0)
        {
            player.ChangeExperience(Council.Experience, experience);
            player.Tell(new Message(Council.Texts, "experience_granted") { Number = experience });
            return;
        }
        int rank = Council.RankOf(player, side);
        player.ChangeExperience(Council.Experience, experience, rank > 0 ? int.MinValue / 2 : 0);
        player.Tell(new Message(Council.Texts, "experience_lost") { Number = -experience });
        if (player.Experience(Council.Experience) >= 0 || rank <= 0)
        {
            return;
        }
        if (await Db.Query($"SELECT {Db.Table("sf_CouncilFall")}({player.Id}, {rank}, {rank - 1})") is [Row fallen, ..] && fallen.Int(0) == 1)
        {
            Follow(player, side, rank - 1);
            Council.Owe(player.Id, 0, "force_rank:demote_xp_debt_sub", "force_rank:demote_xp_debt_body");
        }
        // Meanwhile something else may have been taken or given.
        player.ChangeExperience(Council.Experience, Math.Max(-player.Experience(Council.Experience), 0));
    }

    //=========================
    // kills
    //=========================

    // "All votes that the loser has accumulated will be distributed amongst all of the fellow petitioners who were involved."
    private readonly HashSet<(ulong, ulong)> mRivals = [];

    // While it is voted on, those of the dark council who want the same place are at war with one another.
    private async Task SetRivals(Dictionary<ulong, (int Side, int Rank)> members)
    {
        mRivals.Clear();
        ulong[] dark = [.. members.Where(m => m.Value.Side == RankRules.Dark).Select(m => m.Key)];
        if (dark.Length < 2)
        {
            return;
        }
        string ids = string.Join(',', dark);
        var wants = (await Db.Query($"""
            SELECT p.character_id, p.`rank` FROM {Db.Table("council_petitions")} p INNER JOIN {Db.Table("council_votes")} v ON (v.side = p.side AND v.`rank` = p.`rank` AND v.phase = 2)
             WHERE p.side = {RankRules.Dark} AND FIND_IN_SET(p.character_id, {ids})
            """)).Select(r => (Who: r.Id(0), Rank: r.Int(1))).ToArray();
        foreach (var one in wants)
        {
            foreach (var other in wants.Where(o => o.Rank == one.Rank && o.Who != one.Who))
            {
                mRivals.Add((one.Who, other.Who));
                if (one.Who < other.Who)
                {
                    new Player(one.Who).Feud(new Player(other.Who), TimeSpan.FromSeconds(15));
                }
            }
        }
    }

    private void Died(ScriptEvent e)
    {
        if (e.Number("is_player") == 0 || e.Number("duel") != 0)
        {
            return;                                                     // "FRS Jedi XP will no longer be granted for dueling" (notes, 13 October 2004)
        }
        Player victim = new(e.Subject);
        int side = Council.Of(victim), rank = Council.RankOf(victim, side);
        (ulong Who, double Damage)[] by = [.. e.Text("shares").Split(' ', StringSplitOptions.RemoveEmptyEntries).Select(s => s.Split(':'))
            .Select(s => (ulong.Parse(s[0]), double.Parse(s[1], CultureInfo.InvariantCulture)))];
        ulong last = (ulong)e.Number("last");
        if (side == 0 || last == 0)
        {
            return;                                                     // not of a council, or some animal has done it
        }
        if (by.Length == 0)
        {
            by = [(last, 1)];
        }
        int among = Council.Setting("council_kill", 750), each = Council.Setting("council_kill_rank", 250), most = Council.Setting("council_kill_most", 5000);
        double all = by.Sum(b => b.Damage), gains = 0;
        List<ulong> rivals = [];
        foreach ((ulong who, double damage) in by)
        {
            Player killer = new(who);
            int other = Council.Of(killer);
            bool rival = mRivals.Contains((who, victim.Id));
            if (other == 0 || (other == side && !rival && !Council.Duels.Contains((who, victim.Id))))
            {
                continue;
            }
            if (rival)
            {
                rivals.Add(who);
            }
            int worth = (int)(RankRules.KillWorth(Council.RankOf(killer, other), rank, among, each, most) * damage / all);
            gains += worth;
            _ = Gain(killer, victim.Id, worth);
        }
        // Whoever has killed him, he loses it: "you still lose FR XP if killed by" others.
        _ = Change(victim, side, -(int)Math.Max(gains, RankRules.KillWorth(-1, rank, among, each, most)));
        if (rivals.Count > 0)
        {
            _ = Yields(victim, rivals);
        }
    }

    // The same one counts again when nobody has been killed for three days, or many others were since.
    private async Task Gain(Player killer, ulong victim, int worth)
    {
        int side = Council.Of(killer);
        if (side == 0 || worth <= 0)
        {
            return;
        }
        var kills = await Db.Query($"SELECT victim_id, killed_at FROM {Db.Table("council_kills")} WHERE killer_id = {killer.Id} ORDER BY killed_at DESC");
        bool old = kills.Count > 0 && (long)kills[0].Number(1) < Council.Now - Council.Setting("council_kill_again_seconds", 259200);
        if (old)
        {
            await Db.Query($"DELETE FROM {Db.Table("council_kills")} WHERE killer_id = {killer.Id}");
        }
        else if (kills.Take(Council.Setting("council_kill_list", 20)).Any(k => k.Id(0) == victim))
        {
            return;
        }
        await Db.Query($"INSERT INTO {Db.Table("council_kills")} (killer_id, victim_id, killed_at) VALUES ({killer.Id}, {victim}, {Council.Now}) ON DUPLICATE KEY UPDATE killed_at = VALUES(killed_at)");
        await Change(killer, side, worth);
    }

    private async Task Yields(Player victim, List<ulong> rivals)
    {
        if (await Db.Query($"SELECT votes FROM {Db.Table("council_petitions")} WHERE character_id = {victim.Id}") is not [Row petition, ..])
        {
            return;
        }
        int votes = petition.Int(0);
        await Db.Query($"DELETE FROM {Db.Table("council_petitions")} WHERE character_id = {victim.Id}");
        victim.Tell(new Message(Council.Fights, "dark_jedi_kill_lost_votes") { Target = new Player(rivals[0]).Name });
        foreach ((ulong who, int i) in rivals.Select((r, i) => (r, i)))
        {
            int won = votes / rivals.Count + (i < votes % rivals.Count ? 1 : 0);
            await Db.Query($"UPDATE {Db.Table("council_petitions")} SET votes = votes + {won} WHERE character_id = {who}");
            new Player(who).Tell(new Message(Council.Fights, "dark_jedi_kill_won_votes") { Target = victim.Name, Number = won });
        }
    }

    //=========================
    // "You can use /showCouncilRank to see the hierarchy."
    //=========================

    private async Task ShowRanks(Player player)
    {
        int side = Council.Of(player);
        if (side == 0 || !mAsked.Add(player.Id))
        {
            return;
        }
        try
        {
            while (true)
            {
                var members = (await Db.Query($"""
                    SELECT m.`rank`, c.firstname, c.lastname FROM {Db.Table("council_members")} m INNER JOIN {Db.Table("characters")} c ON (c.id = m.character_id AND c.archived = 0)
                     WHERE m.side = {side} ORDER BY m.`rank` DESC, c.firstname
                    """)).Select(r => (Rank: r.Int(0), Name: $"{r.Text(1)} {r.Text(2)}".Trim())).ToArray();
                int[] ranks = [.. Enumerable.Range(0, RankRules.Leader + 1).Reverse()];
                int? chosen = await Choose(player, $"@skl_n:force_rank_{RankRules.SideName(side)}", $"@{Council.Texts}:vote_status_select",
                    ranks.Select(r => $"@skl_n:{RankRules.Skill(side, r)} ({members.Count(m => m.Rank == r)})"));
                if (chosen is not { } line)
                {
                    return;
                }
                string[] names = [.. members.Where(m => m.Rank == ranks[line]).Select(m => m.Name)];
                if (await Choose(player, $"@skl_n:{RankRules.Skill(side, ranks[line])}", names.Length > 0 ? $"@skl_n:{RankRules.Skill(side, ranks[line])}" : $"@{Council.Texts}:no_players_in_rank",
                    names.Length > 0 ? names : [" "]) == null)
                {
                    return;
                }
            }
        }
        finally
        {
            mAsked.Remove(player.Id);
        }
    }
}
