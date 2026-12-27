namespace Scripts.Space;

/// <summary>
/// The first trainers of the pilots, three for each side (table pilot_trainers, docs/SPACE.md): they take somebody in, teach the first
/// skill and give a ship to start with. Whoever has lost his ship gets another one. What they say is the database's
/// (tools/reference/space_talks_sql.py).
/// </summary>
[Script]
public sealed class Trainers : Script, IConversation
{
    private const int New = 1, Joined = 3, Refused = 6, Own = 7;
    private const int Sign = 171, WhereIsTheShip = 172;

    private static readonly string[] mFirstSkills = ["pilot_rebel_navy_novice", "pilot_imperial_navy_novice", "pilot_neutral_novice"];

    private sealed record Trainer(string Side, string Skill, string Kit);

    private readonly Dictionary<ulong, Trainer> mTrainers = [];

    protected override async Task Run()
    {
        foreach (Row row in await Db.Query($"SELECT npc, conversation, side, skill, kit FROM {Db.Table("pilot_trainers")}"))
        {
            mTrainers[row.Id(0)] = new Trainer(row.Text(2), row.Text(3), row.Text(4));
            Converse(row.Int(1), this);
        }
    }

    public int Greeting(Player player, Npc npc)
    {
        if (!mTrainers.TryGetValue(npc.Id, out Trainer? trainer))
        {
            return 0;
        }
        if (player.HasSkill(trainer.Skill))
        {
            return Own;
        }
        return MayJoin(player, trainer) ? New : Refused;
    }

    public int Answered(Player player, Npc npc, int answer, int page)
    {
        if (!mTrainers.TryGetValue(npc.Id, out Trainer? trainer))
        {
            return 0;
        }
        switch (answer)
        {
            case Sign:
                if (!MayJoin(player, trainer) || !player.Teach(trainer.Skill))
                {
                    return Refused;
                }
                GiveShip(player, trainer);
                return Joined;

            case WhereIsTheShip:
                GiveShip(player, trainer);
                return page;

            default:
                return page;
        }
    }

    // A pilot flies for one side; a soldier of the other side isn't wanted.
    private static bool MayJoin(Player player, Trainer trainer) =>
        !mFirstSkills.Any(player.HasSkill) && (trainer.Side == "neutral" || player.Side == "neutral" || player.Side == trainer.Side);

    // One to begin with: another only when there is none left.
    private static void GiveShip(Player player, Trainer trainer)
    {
        if (player.HasSkill(trainer.Skill) && !player.Ships.Any)
        {
            player.Ships.Give(trainer.Kit);
        }
    }
}
