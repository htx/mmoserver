using System.Numerics;

namespace Scripts.Quests.Bestine;

/// <summary>
/// The museum of Bestine (docs/BESTINE.md): for half a month the curator has players visit three artists and choose one; then a picture of whoever has most votes
/// hangs beside his office for a month, and he sells the schematic for it.
/// </summary>
[Script]
public sealed class Museum : Script
{
    private const ulong Building = 1028167, Hall = 1028169;
    private const int Rooms = 10;

    // The bare wall before the curator's office, between the two lamps that the client has there.
    private static readonly Vector3 mWall = new(10.65f, .99f, 10.05f);
    private const float IntoTheHall = -MathF.PI / 2;

    /// <summary>What a player has done in this contest. The artists he has visited: a bit each.</summary>
    private sealed record Visitor(int Seen = 0, int Vote = 0, bool Asked = false)
    {
        public bool HasSeen(int artist) => (Seen >> artist & 1) != 0;
    }

    private readonly Dictionary<ulong, Visitor> mVisitors = [];
    private readonly Dictionary<string, double> mSettings = [];
    private Dictionary<string, Painting> mPaintings = [];
    private List<string> mShown = [];
    private Contest? mContest;
    private WorldObject? mPicture;
    private string mHanging = "";

    protected override async Task Run()
    {
        foreach (Row row in await Db.Query($"SELECT name, value FROM {Db.Table("museum_settings")}"))
        {
            mSettings[row.Text(0)] = row.Number(1);
        }
        mPaintings = (await Db.Query($"SELECT painting, artist, schematic_item FROM {Db.Table("museum_paintings")}"))
            .Select(r => new Painting(r.Text(0), r.Int(1), r.Int(2))).ToDictionary(p => p.Name);
        if (mSettings.Count == 0 || mPaintings.Count == 0)
        {
            LogError("There are no museum_settings or museum_paintings (migration 398): no contest");
            return;
        }
        await Remember();
        await Stands(Building, Rooms);
        Converse(Talks.Curator, new Curator(this));
        int[] artists = [Talks.Vanvi, Talks.Kolka, Talks.Giaal, Talks.Kahfr, Talks.Klepa, Talks.Boulo];
        for (int i = 0; i < artists.Length; i++)
        {
            Converse(artists[i], new Artist(this, i + 1));
        }
        while (true)
        {
            await Turn();
            Hang();
            await Delay(TimeSpan.FromSeconds(Math.Clamp(Runs.TotalSeconds / 20, 2, 60)));
        }
    }

    private TimeSpan Runs => TimeSpan.FromSeconds(mSettings.GetValueOrDefault("contest_seconds", 15 * 86400));
    private TimeSpan Pause => TimeSpan.FromSeconds(mSettings.GetValueOrDefault("pause_seconds", 15 * 86400));
    private int Price => (int)mSettings.GetValueOrDefault("schematic_price", 48000);
    private DateTimeOffset NextBegins => mContest is { } last ? ContestRules.Next(last.Begins, Runs, Pause, DateTimeOffset.UtcNow) : DateTimeOffset.UtcNow;

    /// <summary>Whether players choose just now.</summary>
    private bool IsOpen => mContest is { Winner: 0 } now && DateTimeOffset.UtcNow < now.Begins + Runs;

    private bool TakesPart(int artist) => IsOpen && mContest!.Artists.Contains(artist);
    private Painting? Featured => mPaintings.GetValueOrDefault(mHanging);
    private Visitor Of(Player player) => mVisitors.GetValueOrDefault(player.Id) ?? new Visitor();

    //=========================
    // the contests
    //=========================

    private async Task Remember()
    {
        List<Contest> all = [.. (await Db.Query($"SELECT id, begins, artists, winner, painting FROM {Db.Table("museum_contests")} ORDER BY id"))
            .Select(r => new Contest(r.Int(0), DateTimeOffset.FromUnixTimeSeconds((long)r.Number(1)), [.. r.Text(2).Split(' ', StringSplitOptions.RemoveEmptyEntries).Select(int.Parse)], r.Int(3), r.Text(4)))];
        mShown = [.. all.Where(c => c.Winner != 0).Select(c => c.Painting)];
        mContest = all.LastOrDefault();
        foreach (Row row in mContest == null ? [] : await Db.Query($"SELECT character_id, seen, artist FROM {Db.Table("museum_visitors")} WHERE contest = {mContest.Id}"))
        {
            mVisitors[row.Id(0)] = new Visitor(row.Int(1), row.Int(2), true);
        }
    }

    // Closes the contest whose time is over, and opens the next one when it is due.
    private async Task Turn()
    {
        DateTimeOffset now = DateTimeOffset.UtcNow;
        if (mContest == null)
        {
            // A new server: something hangs there from the first day, and the first contest begins at once.
            int[] first = ContestRules.Draw(Random.Shared);
            await Begin(new Contest(1, now - Runs - Pause, first));
        }
        if (mContest is { Winner: 0 } over && now >= over.Begins + Runs)
        {
            int winner = ContestRules.Winner(over.Artists, mVisitors.Values.Select(v => v.Vote).Where(v => v != 0), Random.Shared);
            string painting = ContestRules.Picture(mPaintings.Values.Where(p => p.Artist == winner), mShown, Random.Shared);
            mContest = over with { Winner = winner, Painting = painting };
            mShown.Add(painting);
            await Db.Query($"UPDATE {Db.Table("museum_contests")} SET winner = {winner}, painting = {painting} WHERE id = {over.Id}");
            Log($"contest {over.Id} is over: artist {winner} with {painting}, {mVisitors.Values.Count(v => v.Vote != 0)} votes");
        }
        if (mContest is { Winner: not 0 } last && ContestRules.Next(last.Begins, Runs, Pause, now) is var begins && begins <= now)
        {
            await Begin(new Contest(last.Id + 1, begins, ContestRules.Draw(Random.Shared)));
        }
    }

    private async Task Begin(Contest contest)
    {
        mVisitors.Clear();
        mContest = contest;
        await Db.Query($"INSERT INTO {Db.Table("museum_contests")} (id, begins, artists) VALUES ({contest.Id}, {contest.Begins.ToUnixTimeSeconds()}, {string.Join(' ', contest.Artists)})");
        Log($"contest {contest.Id} with the artists {string.Join(", ", contest.Artists)} until {contest.Begins + Runs:u}");
    }

    private void Hang()
    {
        if (mShown.Count == 0 || mShown[^1] == mHanging && mPicture?.Exists == true)
        {
            return;
        }
        mPicture?.Destroy();
        mHanging = mShown[^1];
        mPicture = Put($"object/tangible/painting/shared_painting_bestine_{mHanging}.iff", ("frn_n", $"painting_{mHanging}"),
            new Place(Hall, mWall with { Y = mWall.Y + mPictures.GetValueOrDefault(mHanging, 1.4f) }) { Facing = IntoTheHall });
    }

    // How high above the floor they hang: their middle at eye level, the tall ones lower.
    private static readonly Dictionary<string, float> mPictures = new()
    {
        ["boffa"] = .35f, ["golden_flower_01"] = .75f, ["golden_flower_02"] = .75f, ["golden_flower_03"] = .75f, ["krayt_skeleton"] = .9f, ["lucky_despot"] = 1.15f,
        ["moncal_eye_01"] = .55f, ["moncal_eye_02"] = .55f, ["blueleaf_temple"] = 1.3f, ["house"] = 1.3f
    };

    private void Keep(Player player, Visitor visitor)
    {
        mVisitors[player.Id] = visitor;
        Db.Execute($"""
            INSERT INTO {Db.Table("museum_visitors")} (contest, character_id, seen, artist) VALUES ({mContest!.Id}, {player.Id}, {visitor.Seen}, {visitor.Vote})
              ON DUPLICATE KEY UPDATE seen = {visitor.Seen}, artist = {visitor.Vote}
            """);
    }

    //=========================
    // the curator
    //=========================

    private sealed class Curator(Museum museum) : IConversation
    {
        public int Greeting(Player player, Npc npc) => museum.IsOpen ? 1 : 2;

        public bool Offers(Player player, Npc npc, int answer)
        {
            Visitor visitor = museum.Of(player);
            return answer switch
            {
                Say.Helps or Say.Joins => visitor.Vote == 0,
                Say.Voted => visitor.Vote != 0,
                // he wants to hear of it from somebody who has seen all three
                Ask.CuratorAsked or Ask.CuratorReturns => Elections.Running is { } election && election.Wants(player, Evidence.CuratorsTestimony)
                    && election.IsWaiting(player, Evidence.CuratorsTestimony) == (answer == Ask.CuratorReturns),
                Say.Chooses => visitor.Vote == 0 && museum.IsOpen && museum.mContest!.Artists.All(visitor.HasSeen),
                > Say.Where and <= Say.Where + ContestRules.Artists => museum.TakesPart(answer - Say.Where),
                > Say.Chose and <= Say.Chose + ContestRules.Artists => museum.TakesPart(answer - Say.Chose),
                _ => true
            };
        }

        public int Answered(Player player, Npc npc, int answer, int page)
        {
            Visitor visitor = museum.Of(player);
            switch (answer)
            {
                case Say.Joins when museum.IsOpen && !visitor.Asked:
                    museum.Keep(player, visitor with { Asked = true });
                    return page;
                case > Say.Chose and <= Say.Chose + ContestRules.Artists:
                    // the contest may have ended while he was thinking
                    if (!museum.TakesPart(answer - Say.Chose) || visitor.Vote != 0)
                    {
                        return 0;
                    }
                    museum.Keep(player, visitor with { Vote = answer - Say.Chose });
                    return page;
                case Ask.CuratorGives or Ask.CuratorReturns:
                    return Elections.Running?.Give(player, Evidence.CuratorsTestimony, page) ?? 0;
                case Say.AsksTime:
                    return ContestRules.TimePage(museum.NextBegins - DateTimeOffset.UtcNow);
                case Say.Buys:
                    return Buy(player, page);
                default:
                    return page;
            }
        }

        private int Buy(Player player, int page)
        {
            if (museum.Featured is not { } painting)
            {
                return 0;
            }
            if (!player.HasRoomFor(1))
            {
                return 33;
            }
            if (player.Cash < museum.Price || !player.Pay(-museum.Price))
            {
                return 34;
            }
            player.Give(9, painting.Schematic);
            museum.Log($"{player.Id} has bought the schematic of {painting.Name}");
            return page;
        }
    }

    //=========================
    // the artists
    //=========================

    private sealed class Artist(Museum museum, int artist) : IConversation
    {
        private bool IsProud => museum.Featured?.Artist == artist;

        // Whoever hasn't been to the curator has nothing to ask him.
        private bool Expects(Player player) => museum.TakesPart(artist) && museum.Of(player).Asked;

        public int Greeting(Player player, Npc npc) => (Expects(player) ? 1 : 5) + (IsProud ? 10 : 0);

        public bool Offers(Player player, Npc npc, int answer) => answer != Say.AsksArtist || Expects(player);

        public int Answered(Player player, Npc npc, int answer, int page)
        {
            if (answer != Say.AsksArtist || !Expects(player))
            {
                return answer == Say.AsksArtist ? 0 : page;
            }
            Visitor visitor = museum.Of(player);
            if (visitor.HasSeen(artist))
            {
                return page + 1;
            }
            museum.Keep(player, visitor with { Seen = visitor.Seen | 1 << artist });
            return page;
        }
    }
}
