using System.Globalization;
using System.Numerics;

namespace Scripts.Races;

/// <summary>What the answers do (tools/reference/races_sql.py).</summary>
internal static class Say
{
    public const int Go = 301, Abort = 302, Mine = 303, Record = 304, Erase = 305;
}

/// <summary>A track: its checkpoints in their order, the last one the finish line, where the droid stands.</summary>
internal sealed record Track(string Name, int Conversation, ulong Droid, string Badge, string Words)
{
    /// <summary>Who has a time here; the droid greets him as one it knows.</summary>
    public HashSet<ulong> Known { get; } = [];

    public List<(Vector2 Place, float Near)> Checkpoints { get; } = [];
    public Vector2 Start => Checkpoints[^1].Place;

    /// <summary>"Waldo Flats" and so on, in the client's file.</summary>
    public string NameOf(int checkpoint) => $"@{Races.Texts}:{Words}waypoint_name_checkpoint{checkpoint}";
}

/// <summary>
/// The swoop races (docs/RACES.md): whoever says "GO!!!" to the droid of a track has to be at one checkpoint after the other, by whatever he rides or on foot, and back at the
/// droid, who keeps his best time and the record of the day. Who has the record gets the badge of the track.
/// </summary>
[Script]
internal sealed class Races : Script
{
    public const string Texts = "theme_park/racing/racing";
    private static readonly TimeSpan mLook = TimeSpan.FromMilliseconds(250);
    // Nobody is on his way for longer: our own choice.
    private static readonly TimeSpan mAtMost = TimeSpan.FromHours(2);

    /// <summary>Somebody's race: to which checkpoint he is on his way, since when he is racing, and his time when he is back.</summary>
    internal sealed class Race(Track track, TimeSpan started)
    {
        public Track Track => track;
        public TimeSpan Started => started;
        public int Next { get; set; }
        public double? Time { get; set; }
    }

    private readonly Dictionary<ulong, Race> mRaces = [];

    private static Message Text(string key) => new(Texts, key);
    private static string Seconds(double time) => time.ToString("F2", CultureInfo.InvariantCulture);

    protected override async Task Run()
    {
        List<Track> tracks = [];
        foreach (Row row in await Db.Query($"SELECT track, conversation_id, droid, badge, words FROM {Db.Table("race_tracks")} WHERE planet_id = {World.PlanetId}"))
        {
            Track track = new(row.Text(0), row.Int(1), row.Id(2), row.Text(3), row.Text(4));
            foreach (Row at in await Db.Query($"SELECT x, z, radius FROM {Db.Table("race_checkpoints")} WHERE track = {track.Name} ORDER BY number"))
            {
                track.Checkpoints.Add((new((float)at.Number(0), (float)at.Number(1)), (float)at.Number(2)));
            }
            foreach (Row who in await Db.Query($"SELECT character_id FROM {Db.Table("race_times")} WHERE track = {track.Name}"))
            {
                track.Known.Add(who.Id(0));
            }
            if (track.Checkpoints.Count > 1)
            {
                tracks.Add(track);
                Converse(track.Conversation, new DroidsTalk(this, track));
                _ = Stand(track);
            }
        }
        // Who leaves the planet or the game has given up.
        On("player_left_zone", e => mRaces.Remove(e.Subject));
        while (tracks.Count > 0)
        {
            await Delay(mLook);
            foreach ((ulong id, Race race) in mRaces.Where(r => r.Value.Time == null).ToArray())
            {
                Player player = new(id);
                if (World.Time - race.Started > mAtMost)
                {
                    GiveUp(player);
                }
                else if (player.Exists && !player.IsDead && !player.IsIncapacitated)
                {
                    Ride(player, race);
                }
            }
        }
    }

    private async Task Stand(Track track)
    {
        Vector3 place = new(track.Start.X, World.GroundHeight(track.Start.X, track.Start.Y), track.Start.Y);
        await Spawn(track.Droid, new Place(0, place) { Calm = true, Name = "@event_perk:name_race_droid" });
    }

    private static void Ride(Player player, Race race)
    {
        (Vector2 place, float near) = race.Track.Checkpoints[race.Next];
        if (Vector2.Distance(new(player.WorldPosition.X, player.WorldPosition.Z), place) > near)
        {
            return;
        }
        int reached = race.Next++, last = race.Track.Checkpoints.Count - 1;
        player.RemoveWaypoint(race.Track.NameOf(reached));
        if (reached == last)
        {
            race.Time = (World.Time - race.Started).TotalSeconds;
            player.Tell(Text("finish_message"));
            player.Tell($"{Seconds(race.Time.Value)} s");
            return;
        }
        // "Leg 1 of 10 Completed! Proceed to Pedestrian Bridge Egress!" is said at the first checkpoint
        player.Tell(Text(reached + 1 == last && race.Track.Words == "" ? "laptime_returndest" : $"{race.Track.Words}laptime_checkpoint{reached + 1}"));
        player.Tell($"{Seconds((World.Time - race.Started).TotalSeconds)} s");
        string fly = reached + 1 == last ? "final_lap_fly" : reached + 3 == last ? "waypoint_3_to_go_fly" : reached + 1 == (last + 1) / 2 ? "waypoint_half_fly" : "";
        if (fly != "")
        {
            player.FlyText(player, Texts, fly);
        }
        Show(player, race);
    }

    private static void Show(Player player, Race race)
    {
        Vector2 place = race.Track.Checkpoints[race.Next].Place;
        player.AddWaypoint(race.Track.NameOf(race.Next), new(place.X, World.GroundHeight(place.X, place.Y), place.Y), World.Planet, WaypointColor.Yellow);
    }

    private void Go(Player player, Track track)
    {
        GiveUp(player);
        Race race = mRaces[player.Id] = new Race(track, World.Time);
        player.FlyText(player, Texts, "go_fly", 0, 255, 0);
        Show(player, race);
    }

    private void GiveUp(Player player)
    {
        if (mRaces.Remove(player.Id, out Race? race) && race.Next < race.Track.Checkpoints.Count)
        {
            player.RemoveWaypoint(race.Track.NameOf(race.Next));
        }
    }

    //=========================
    // times
    //=========================

    // He is back at the droid, who writes down his time.
    private async Task Register(Player player, Track track, double time)
    {
        player.Tell(Text("last_time") with { Other = $"{player.Name} {Seconds(time)}" });
        double? best = (await Db.Query($"SELECT seconds FROM {Db.Table("race_times")} WHERE track = {track.Name} AND character_id = {player.Id}")).FirstOrDefault()?.Number(0);
        if (best == null || time < best)
        {
            await Db.Query($"INSERT INTO {Db.Table("race_times")} (track, character_id, seconds) VALUES ({track.Name}, {player.Id}, {time}) ON DUPLICATE KEY UPDATE seconds = LEAST(seconds, VALUES(seconds))");
            if (best != null)
            {
                player.FlyText(player, Texts, "new_record", 0, 255, 0);
            }
            player.Tell(Text("new_record"));
        }
        // the record of today; who is a moment later with the same time hasn't beaten it
        (ulong holder, double record) = await RecordOf(track) is { } now ? (now.Id(0), now.Number(2)) : (0, double.MaxValue);
        if (time < record)
        {
            await Db.Query($"""
                INSERT INTO {Db.Table("race_records")} (track, day, character_id, name, seconds) VALUES ({track.Name}, CURDATE(), {player.Id}, {player.Name}, {time})
                    ON DUPLICATE KEY UPDATE character_id = IF(VALUES(seconds) < seconds, VALUES(character_id), character_id), name = IF(VALUES(seconds) < seconds, VALUES(name), name), seconds = LEAST(seconds, VALUES(seconds))
                """);
            player.Tell(Text("beat_the_record"));
            player.FlyText(player, Texts, "beat_record_fly", 255, 255, 0);
            player.GiveBadge(track.Badge);
        }
        else
        {
            player.Tell(Text(time == record ? "tied_the_record" : holder == player.Id ? "still_hold_record" : "not_good_enough"));
        }
    }

    private static async Task<Row?> RecordOf(Track track) =>
        (await Db.Query($"SELECT character_id, name, seconds FROM {Db.Table("race_records")} WHERE track = {track.Name} AND day = CURDATE()")).FirstOrDefault();

    private static async Task TellMine(Player player, Track track)
    {
        if ((await Db.Query($"SELECT seconds FROM {Db.Table("race_times")} WHERE track = {track.Name} AND character_id = {player.Id}")).FirstOrDefault() is { } mine)
        {
            player.Tell(Text("whats_my_time"));
            player.Tell($"{Seconds(mine.Number(0))} s");
        }
    }

    private static async Task TellRecord(Player player, Track track)
    {
        if (await RecordOf(track) is { } record)
        {
            player.Tell(Text("current_record_holder"));
            player.Tell($"{record.Text(1)}, {Seconds(record.Number(2))} s");
        }
        else
        {
            player.Tell("No one yet today.");
        }
    }

    //=========================
    // the droids
    //=========================

    private sealed class DroidsTalk(Races races, Track track) : IConversation
    {
        public int Greeting(Player player, Npc npc)
        {
            if (races.mRaces.TryGetValue(player.Id, out Race? race) && race.Track == track)
            {
                if (race.Time is not { } time)
                {
                    return 30;
                }
                races.mRaces.Remove(player.Id);
                track.Known.Add(player.Id);
                _ = races.Register(player, track, time);
                return 32;
            }
            return track.Known.Contains(player.Id) ? 10 : 1;
        }

        public int Answered(Player player, Npc npc, int answer, int page)
        {
            switch (answer)
            {
                case Say.Go:
                    races.Go(player, track);
                    break;
                case Say.Abort:
                    races.GiveUp(player);
                    break;
                case Say.Mine:
                    _ = TellMine(player, track);
                    break;
                case Say.Record:
                    _ = TellRecord(player, track);
                    break;
                case Say.Erase:
                    track.Known.Remove(player.Id);
                    Db.Execute($"DELETE FROM {Db.Table("race_times")} WHERE track = {track.Name} AND character_id = {player.Id}");
                    break;
            }
            return page;
        }
    }
}
