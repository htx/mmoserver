namespace Scripts.Space;

/// <summary>
/// The stations of the Rebels and the Empire where a pilot declares for his side (docs/SPACE.md, "Players against players"): from half a minute later until he lands
/// declared pilots of the other side can attack him, and he them. What they say is the database's (tools/reference/declarations_sql.py, which has the numbers of the pages).
/// </summary>
[Script]
public sealed class Declarations : Script, IConversation
{
    private const int Welcome = 1, Declared = 2, TooFar = 7, OtherSide = 8, NotOurs = 9, Civilian = 10, Busy = 11, Already = 13, NotHisShip = 14;
    private const int Declare = 220;
    private const double Reach = 1100;     // as the other stations

    private static readonly Dictionary<int, (string Skill, string Other)> mSides = new()
    {
        [2714] = ("pilot_imperial_navy_novice", "pilot_rebel_navy_novice"), [2715] = ("pilot_rebel_navy_novice", "pilot_imperial_navy_novice")
    };
    private readonly Dictionary<int, int> mTalks = [];
    private MissionBook mBook = new();

    protected override async Task Run()
    {
        mBook = await MissionBook.Read();
        foreach (Row row in await Db.Query($"SELECT id, conversation FROM {Db.Table("space_stations")} WHERE conversation <> 0"))
        {
            mTalks[row.Int(0)] = row.Int(1);
        }
        foreach (int talk in mSides.Keys)
        {
            Converse(talk, this);
        }
    }

    public int Greeting(Player player, Npc npc)
    {
        player.FillTalk(you: player.Name);
        return Refused(player, npc) is not 0 and int page ? page : Welcome;
    }

    public int Answered(Player player, Npc npc, int answer, int page)
    {
        player.FillTalk(you: player.Name);
        if (answer != Declare)
        {
            return page;
        }
        return Refused(player, npc) is not 0 and int refused ? refused : player.Ships.Declare() ? Declared : 0;
    }

    // The page that says why not; 0: he may.
    private int Refused(Player player, Npc npc)
    {
        if (player.Ships.DistanceTo(npc.Id) > Reach)
        {
            return TooFar;
        }
        if (!mTalks.TryGetValue(new Station(npc.Id).Number, out int talk) || !mSides.TryGetValue(talk, out var side))
        {
            return NotOurs;
        }
        return player.HasSkill(side.Other) ? OtherSide
            : !player.HasSkill(side.Skill) ? NotOurs
            : !player.Ships.ForMissions ? Civilian
            : player.Ships.HasDeclared switch
            {
                null => NotHisShip,
                true => Already,
                _ => mBook.IsBusy(player) || mBook.Duties(player).Any() ? Busy : 0
            };
    }
}
