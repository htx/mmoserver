using System.Globalization;
using System.Numerics;

namespace Scripts.Quests.LifeDay;

/// <summary>A camp: its hut, the couch at the far end of it, and the oven before the door, as they stand in the client's world.</summary>
internal sealed record Camp(string Planet, Vector2 Hut, Vector2 Couch, Vector2 Oven);

/// <summary>
/// The Wookiees' Life Day (docs/LIFE_DAY.md): from the middle of December to early January three of them send everybody who asks to a family that celebrates; whoever has listened to all of them gets a gift.
/// </summary>
[Script]
internal sealed class LifeDay : Script
{
    public static readonly Quest Quest = new("life_day");

    /// <summary>The steps: on the way to the family, listening to them, a gift, a robe for a man, for a woman.</summary>
    public const int OnTheWay = 1, Listens = 2, Gift = 4, RobeMale = 5, RobeFemale = 6;

    public static readonly Camp[] Camps =
    [
        new("dathomir", new(-2578.3f, -5519.7f), new(-2576.8f, -5524.8f), new(-2578.3f, -5503.8f)), new("endor", new(-1089.1f, -996.1f), new(-1083.9f, -994.7f), new(-1103.6f, -996.5f)),
        new("yavin4", new(-14.3f, -3919f), new(-19.6f, -3918.8f), new(1, -3923.5f))
    ];

    // Where the three in red are: the towns are known, the places in them are our own choice.
    private static readonly Dictionary<string, Vector2> mSenders = new() { ["corellia"] = new(-5509, -6122), ["naboo"] = new(-5543, -68), ["tatooine"] = new(76, -5332) };

    private static readonly TimeSpan mLooks = TimeSpan.FromMinutes(10);
    private readonly Dictionary<ulong, double> mDays = [];
    private Script? mParty;
    private int mAccountDays = 30;

    protected override async Task Run()
    {
        On("quests_loaded", e => _ = Age(new Player(e.Subject)));
        On("player_left_zone", e => mDays.Remove(e.Subject));
        foreach (Player player in World.Players)
        {
            _ = Age(player);
        }
        while (true)
        {
            Dictionary<string, string> settings = (await Db.Query($"SELECT name, value FROM {Db.Table("life_day_settings")}")).ToDictionary(r => r.Text(0), r => r.Text(1));
            mAccountDays = int.TryParse(settings.GetValueOrDefault("account_days"), out int days) ? days : 30;
            bool now = settings.Count > 0 && IsSeason(settings.GetValueOrDefault("from", ""), settings.GetValueOrDefault("until", ""), DateTime.Now);
            if (now && mParty == null)
            {
                Start(mParty = Array.Find(Camps, c => c.Planet == World.Planet) is { } camp ? new Family(this, camp) : new Sender(mSenders[World.Planet]));
            }
            else if (!now && mParty != null)
            {
                End(mParty);
                mParty = null;
            }
            await Delay(mLooks);
        }
    }

    // "12-15" to "01-07": over the turn of the year. The same day twice: always.
    private static bool IsSeason(string from, string until, DateTime day)
    {
        string now = day.ToString("MM-dd", CultureInfo.InvariantCulture);
        int first = string.CompareOrdinal(now, from), last = string.CompareOrdinal(now, until);
        return from == until || (string.CompareOrdinal(from, until) < 0 ? first >= 0 && last <= 0 : first >= 0 || last <= 0);
    }

    private async Task Age(Player player)
    {
        if (await Db.Query($"SELECT TIMESTAMPDIFF(HOUR, a.account_joindate, NOW()) / 24 FROM {Db.Table("account")} a INNER JOIN {Db.Table("characters")} c ON (c.account_id = a.account_id) WHERE c.id = {player.Id}") is [Row row, ..])
        {
            mDays[player.Id] = row.Number(0);
        }
    }

    /// <summary>"A part of our community for at least thirty cycles."</summary>
    public bool IsOldEnough(Player player) => mDays.GetValueOrDefault(player.Id) >= mAccountDays;

    /// <summary>Who doesn't understand Shyriiwook reads the translation.</summary>
    public static int Translated(Player player) => IsWookiee(player) || player.SkillMod("language_wookiee_comprehend") > 0 ? 0 : 100;

    public static bool IsWookiee(Player player) => player.Species == Species.Wookiee;

    /// <summary>He has had his gift this time.</summary>
    public static bool HasCelebrated(Player player) => Quest.Of(player) is { State: QuestState.Done, Waiting: true };

    public static Place At(Vector2 place, Vector2 looksAt) =>
        new(0, new Vector3(place.X, World.GroundHeight(place.X, place.Y), place.Y)) { Calm = true, Facing = MathF.Atan2(looksAt.X - place.X, looksAt.Y - place.Y) };
}

/// <summary>The one in red, who sends people to his family.</summary>
internal sealed class Sender(Vector2 place) : Script, IConversation
{
    private const int Hello = 1, Cousin = 2, Lost = 7, Back = 9;
    private const string Celebration = "Life Day celebration";

    protected override async Task Run()
    {
        Converse(Talks.Red, this);
        if (await Spawn(People.Red, LifeDay.At(place, place + new Vector2(0, 5)) with { Name = "Kkatamik" }) is { } he)
        {
            he.HasQuest = true;
        }
    }

    public int Greeting(Player player, Npc npc) => !QuestBook.IsReady(player) ? 0
        : (LifeDay.HasCelebrated(player) ? Back : LifeDay.Quest.StepOf(player) > 0 ? Lost : LifeDay.IsWookiee(player) ? Cousin : Hello) + LifeDay.Translated(player);

    public int Answered(Player player, Npc npc, int answer, int page)
    {
        switch (answer)
        {
            case Say.Goes when LifeDay.Quest.CanStart(player):
                _ = Send(player);
                break;
            case Say.WayAgain:
                Show(player);
                break;
        }
        return page;
    }

    private static async Task Send(Player player)
    {
        if (await LifeDay.Quest.Start(player, LifeDay.OnTheWay))
        {
            Show(player);
        }
    }

    // "Sometimes we have to move around": another time it can be another camp.
    private static void Show(Player player)
    {
        Camp camp = LifeDay.Camps[Random.Shared.Next(LifeDay.Camps.Length)];
        player.AddWaypoint(Celebration, new Vector3(camp.Oven.X, 0, camp.Oven.Y), camp.Planet);
    }
}

/// <summary>The family in one of the camps.</summary>
internal sealed class Family(LifeDay day, Camp camp) : Script
{
    protected override async Task Run()
    {
        Vector2 out_ = Vector2.Normalize(camp.Oven - camp.Hut), side = new(-out_.Y, out_.X);
        Vector2 elder = Vector2.Lerp(camp.Couch, camp.Hut, .35f), origins = camp.Hut + out_ * 2 + side * 1.5f, renewal = camp.Hut + out_ * 9 + side * 2, remembrance = camp.Hut + out_ * 12 - side * 2;
        Converse(Talks.Elder, new Elder(day));
        Converse(Talks.Renewal, new Teller(1, 8, 10));
        Converse(Talks.Remembrance, new Teller(2, 7, 2));
        Converse(Talks.Origins, new Teller(3, 7, 2));
        if (await Spawn(People.Elder, LifeDay.At(elder, camp.Hut) with { Name = "Oraalarri the Elder" }) is { } he)
        {
            he.HasQuest = true;
        }
        await Spawn(People.Origins, LifeDay.At(origins, camp.Hut) with { Name = "a Wookiee" });
        await Spawn(People.Renewal, LifeDay.At(renewal, remembrance) with { Name = "a Wookiee" });
        await Spawn(People.Remembrance, LifeDay.At(remembrance, renewal) with { Name = "a Wookiee" });
    }

    /// <summary>What is counted: whom he has listened to.</summary>
    public const ulong Told = 10;

    public static bool HasHeardAll(Player player) => LifeDay.Quest.Of(player) is { } on && Enumerable.Range(1, 3).All(n => on.Counted(Told + (ulong)n) > 0);
}

/// <summary>Oraalarri: he tells everybody to listen to the others, and then has a gift.</summary>
internal sealed class Elder(LifeDay day) : IConversation
{
    private const int Private = 1, Welcome = 2, Listen = 3, Learned = 4, Later = 5, TooYoung = 7, OurOwn = 9, Again = 11;

    public int Greeting(Player player, Npc npc) => !QuestBook.IsReady(player) ? 0
        : LifeDay.Quest.StepOf(player) switch
        {
            0 => LifeDay.HasCelebrated(player) ? Again : Private,
            LifeDay.OnTheWay => Welcome,
            _ => Family.HasHeardAll(player) || LifeDay.Quest.StepOf(player) >= LifeDay.Gift ? Learned : Listen
        };

    public int Answered(Player player, Npc npc, int answer, int page)
    {
        switch (answer)
        {
            case Say.ToldByElder when LifeDay.Quest.StepOf(player) == LifeDay.OnTheWay:
                _ = LifeDay.Quest.Advance(player, LifeDay.Listens);
                break;
            case Say.Heard when !day.IsOldEnough(player):
                return TooYoung;
            case Say.WhatGifts when LifeDay.IsWookiee(player):
                return OurOwn;
            case Say.WhatGifts or Say.Gift or Say.Robe:
                if (LifeDay.Quest.StepOf(player) < LifeDay.Listens || !day.IsOldEnough(player))
                {
                    return 0;
                }
                if (!player.HasRoomFor(1))
                {
                    player.Tell("@error_message:inv_full");
                    return Later;
                }
                _ = Give(player, answer != Say.Robe ? LifeDay.Gift : player.IsFemale ? LifeDay.RobeFemale : LifeDay.RobeMale);
                break;
        }
        return page;
    }

    private static async Task Give(Player player, int gift)
    {
        if (LifeDay.Quest.StepOf(player) == gift || await LifeDay.Quest.Advance(player, gift))
        {
            await LifeDay.Quest.Finish(player);
        }
    }
}

/// <summary>One of the three who tell what Life Day is about.</summary>
internal sealed class Teller(ulong number, int again, int forImperials) : IConversation
{
    private const int ElderFirst = 1, Tells = 2;

    public int Greeting(Player player, Npc npc)
    {
        if (!QuestBook.IsReady(player))
        {
            return 0;
        }
        bool listens = LifeDay.Quest.StepOf(player) >= LifeDay.Listens;
        int page = LifeDay.HasCelebrated(player) || (listens && LifeDay.Quest.Of(player)!.Counted(Family.Told + number) > 0) ? again : !listens ? ElderFirst : player.Side == "imperial" ? forImperials : Tells;
        return page + LifeDay.Translated(player);
    }

    public int Answered(Player player, Npc npc, int answer, int page)
    {
        if (answer == Say.Heard && LifeDay.Quest.StepOf(player) == LifeDay.Listens)
        {
            LifeDay.Quest.CountOnce(player, Family.Told + number);
        }
        return page;
    }
}
