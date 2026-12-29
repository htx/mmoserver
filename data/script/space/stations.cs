using System.Numerics;

namespace Scripts.Space;

/// <summary>
/// The space stations (docs/SPACE.md): who hails one can land on its planet, at the starport of his choice, or have his ship mended for
/// credits. Most have work, too, for some pilots or for all (table station_duties). What they say is the database's, a conversation for each
/// (tools/reference/space_talks_sql.py and station_duties_sql.py, which have the numbers of the pages and answers). Three others let pilots of their side through to the Kessel system (tools/reference/kessel_sql.py).
/// </summary>
[Script]
public sealed class Stations : Script, IConversation
{
    private const int FirstConversation = 2700, Last = 10;
    private const int Near = 1, Far = 2, HowMuch = 4, NoCredits = 16, NoDamage = 17;
    private const int Repair = 141, LetThrough = 188, Share = 142, Pay = 146, Cleared = 160;

    // Duties (duties.cs): what a pilot asks, and which one he takes
    private const int Ask = 210, MostAsks = 3, Take = 214, MostDuties = 6, Busy = 30;

    private sealed record Duty(string Mission, int Ask, string[] Pilots, int Tier);
    private readonly Dictionary<(int Station, int Number), Duty> mDuties = [];
    private MissionBook mBook = new();

    // The first trainers of the three freelance squadrons, and who comes after whom
    private static readonly Dictionary<ulong, string> mSquadrons = new() { [47244640855] = "smuggler", [47244640631] = "rsf", [47244640315] = "corsec" };
    private readonly Dictionary<ulong, ulong> mAfter = [];
    private static readonly string[] mBranches = ["starships", "weapons", "procedures", "droid"];

    // The pages of those who let pilots through, and where these come out there: our own choice.
    private const int Imperial = 3, Rebel = 4, Neutral = 5, NoPilot = 6, Civilian = 7, GoodLuck = 8;
    private const string Kessel = "space_light1";

    private sealed record Gate(string Side, Vector3 Exit);
    private static readonly Dictionary<int, Gate> mGates = new()
    {
        [11] = new("rebel", new(-5200, 1800, -5600)), [12] = new("imperial", new(5600, -2400, -5200)), [13] = new("neutral", new(400, -5400, -300))
    };
    private static readonly (string Side, string Skill, int Page)[] mPilots =
        [("imperial", "pilot_imperial_navy_novice", Imperial), ("rebel", "pilot_rebel_navy_novice", Rebel), ("neutral", "pilot_neutral_novice", Neutral)];

    // Metres from its middle: it is 600 wide itself. Measured on the later game, which answers at 1,050 and refuses at 1,260.
    private const double Reach = 1100;
    // Credits for a point of damage: our own choice.
    private const double Price = 0.4;

    private readonly Dictionary<int, Dictionary<int, string>> mPorts = [];

    protected override async Task Run()
    {
        foreach (Row row in await Db.Query($"SELECT station, answer, port FROM {Db.Table("space_station_ports")}"))
        {
            mPorts.TryAdd(row.Int(0), []);
            mPorts[row.Int(0)][row.Int(1)] = row.Text(2);
        }
        mBook = await MissionBook.Read();
        foreach (Row row in await Db.Query($"SELECT station, number, mission, ask, pilots, tier FROM {Db.Table("station_duties")}"))
        {
            mDuties[(row.Int(0), row.Int(1))] = new(row.Text(2), row.Int(3), row.Text(4).Split(' ', StringSplitOptions.RemoveEmptyEntries), row.Int(5));
        }
        foreach (Row row in await Db.Query($"SELECT npc, after FROM {Db.Table("pilot_trainers")}"))
        {
            mAfter[row.Id(0)] = row.Id(1);
        }
        foreach (int number in Enumerable.Range(1, Last).Concat(mGates.Keys))
        {
            Converse(FirstConversation + number, this);
        }
    }

    public int Greeting(Player player, Npc npc)
    {
        player.FillTalk(you: player.Name);
        return player.Ships.DistanceTo(npc.Id) > Reach ? Far : mGates.TryGetValue(new Station(npc.Id).Number, out Gate? gate) ? Welcome(player, gate) : Near;
    }

    // The page for who may not go through; Near: he may.
    private static int Welcome(Player player, Gate gate) => mPilots.FirstOrDefault(p => player.HasSkill(p.Skill)) switch
    {
        (null, _, _) => NoPilot,
        var pilot when pilot.Side != gate.Side => pilot.Page,
        _ => player.Ships.ForMissions ? Near : Civilian
    };

    public bool Offers(Player player, Npc npc, int answer) => answer switch
    {
        >= Ask and < Ask + MostAsks => mDuties.Any(d => d.Key.Station == new Station(npc.Id).Number && d.Value.Ask == answer - Ask + 1 && IsFor(player, d.Value)),
        >= Take and < Take + MostDuties => mDuties.TryGetValue((new Station(npc.Id).Number, answer - Take + 1), out Duty? duty) && IsFor(player, duty),
        _ => true
    };

    // A station has work for who is far enough and flies for the right side, in a ship that is for missions.
    private bool IsFor(Player player, Duty duty)
    {
        var pilot = mPilots.FirstOrDefault(p => player.HasSkill(p.Skill));
        if (pilot.Skill == null || !player.Ships.ForMissions || RankOf(player, pilot.Skill) < duty.Tier)
        {
            return false;
        }
        return duty.Pilots.Length == 0 || duty.Pilots.Contains(pilot.Side) || (pilot.Side == "neutral" && SquadronOf(player) is { } squadron && duty.Pilots.Contains(squadron));
    }

    // 2 with all four of the first skills, and so on: he is with the trainers of that rank.
    private static int RankOf(Player player, string novice)
    {
        int rank = 1;
        while (rank < 5 && mBranches.All(b => player.HasSkill($"{novice[..^"novice".Length]}{b}_0{rank}")))
        {
            rank++;
        }
        return rank;
    }

    // Whose missions he has begun says for whom a freelance pilot flies. Null: he hasn't yet.
    private string? SquadronOf(Player player)
    {
        foreach (Assignment assignment in mBook.Assignments.Where(a => a.Quest.Of(player) is { State: not QuestState.Abandoned }))
        {
            ulong trainer = assignment.Trainer;
            while (mAfter.TryGetValue(trainer, out ulong before) && before != 0)
            {
                trainer = before;
            }
            if (mSquadrons.TryGetValue(trainer, out string? squadron))
            {
                return squadron;
            }
        }
        return null;
    }

    public int Answered(Player player, Npc npc, int answer, int page)
    {
        Station station = new(npc.Id);
        if (player.Ships.DistanceTo(npc.Id) > Reach)
        {
            return Far;
        }
        switch (answer)
        {
            case LetThrough when mGates.TryGetValue(station.Number, out Gate? gate):
                return Welcome(player, gate) is not Near and int refused ? refused : player.Ships.Jump(Kessel, gate.Exit) ? GoodLuck : 0;

            case >= Ask and < Ask + MostAsks:
                player.FillTalk(you: player.Name);
                return mBook.IsBusy(player) ? Busy : page;

            case >= Take and < Take + MostDuties:
                player.FillTalk(you: player.Name);
                return !mDuties.TryGetValue((station.Number, answer - Take + 1), out Duty? duty) || !IsFor(player, duty) ? 0 : mBook.TakeDuty(player, duty.Mission) ? page : Busy;

            case Repair:
                return player.Ships.Damage >= 1 ? HowMuch : NoDamage;

            case >= Share and < Share + 4:
                player.FillTalk(PriceOf(player, answer - Share));
                return page;

            case >= Pay and < Pay + 4:
            {
                int price = PriceOf(player, answer - Pay);
                if (price == 0)
                {
                    return NoDamage;
                }
                if (!player.Pay(-price))
                {
                    return NoCredits;
                }
                player.Ships.Mend(Part(answer - Pay));
                return page;
            }

            case >= Cleared and < Cleared + 8 when mPorts.TryGetValue(station.Number, out Dictionary<int, string>? ports) && ports.TryGetValue(answer - Cleared, out string? port):
                player.Ships.Land(station.Planet, port);
                return 0;

            default:
                return page;
        }
    }

    private static double Part(int share) => (share + 1) / 4.0;

    private static int PriceOf(Player player, int share) => player.Ships.Damage is >= 1 and double damage ? Math.Max(10, (int)Math.Ceiling(damage * Part(share) * Price)) : 0;
}
