using System.Globalization;

namespace Scripts.Dev;

/// <summary>
/// Ships by chat, for tests: "ship give" ("ship give prototype_tiefighter": a kit of the table ship_kits), and in space "ship state",
/// "ship mend", "ship land 8 Mos Eisley Starport". Whoever says it gets it, so not for live servers.
/// </summary>
[Script]
public sealed class ShipTool : Script
{
    protected override Task Run()
    {
        On("player_chat", e =>
        {
            if (e.Text("text").Split(' ', StringSplitOptions.RemoveEmptyEntries) is ["ship", .. string[] words])
            {
                Do(new Player(e.Subject), words);
            }
            return Task.CompletedTask;
        });
        return Task.CompletedTask;
    }

    private static void Do(Player player, string[] words)
    {
        Ships ships = new(player);
        switch (words)
        {
            case ["give", ..] when ships.Any:
                player.Tell("There is a ship in the datapad already.");
                break;
            case ["give", .. string[] kit]:
                ships.Give(kit.FirstOrDefault() ?? "prototype_z95");
                player.Tell("A ship, at the nearest starport. It takes the certificate of its pilots to fly it.");
                break;
            case ["mend"]:
                ships.Mend(1);
                break;
            case ["state"]:
                player.Tell(string.Create(CultureInfo.InvariantCulture, $"Damage: {ships.Damage:F0} points."));
                break;
            case ["land", string planet, .. string[] port] when int.TryParse(planet, out int number):
                ships.Land(number, string.Join(' ', port));
                break;
        }
    }
}
