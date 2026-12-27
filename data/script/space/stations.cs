namespace Scripts.Space;

/// <summary>
/// The space stations (docs/SPACE.md): who hails one can land on its planet, at the starport of his choice, or have his ship mended for
/// credits. What they say is the database's, a conversation for each (tools/reference/space_talks_sql.py, which has the numbers of
/// the pages and answers).
/// </summary>
[Script]
public sealed class Stations : Script, IConversation
{
    private const int FirstConversation = 2700, Last = 10;
    private const int Near = 1, Far = 2, HowMuch = 4, NoCredits = 16, NoDamage = 17;
    private const int Repair = 141, Share = 142, Pay = 146, Cleared = 160;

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
        for (int number = 1; number <= Last; number++)
        {
            Converse(FirstConversation + number, this);
        }
    }

    public int Greeting(Player player, Npc npc) => player.Ships.DistanceTo(npc.Id) > Reach ? Far : Near;

    public int Answered(Player player, Npc npc, int answer, int page)
    {
        Station station = new(npc.Id);
        if (player.Ships.DistanceTo(npc.Id) > Reach)
        {
            return Far;
        }
        switch (answer)
        {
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
