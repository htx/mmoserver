namespace Scripts.Games;

/// <summary>
/// Recyclers (docs/RECYCLERS.md): machines that an artisan makes from looted parts. Set to a kind of resource, they turn whatever of it is dropped onto them into the recycled one.
/// </summary>
[Script]
internal sealed class Recyclers : Script
{
    private const string Texts = "recycler_messages";

    private sealed record Setting(string Name, string Refusal);

    private readonly HashSet<ulong> mBusy = [];

    protected override async Task Run()
    {
        foreach (IGrouping<int, Row> machine in (await Db.Query($"SELECT DISTINCT machine, place, setting, refusal FROM {Db.Table("recycler_kinds")} ORDER BY machine, place")).GroupBy(r => r.Int(0)))
        {
            Setting[] settings = [.. machine.Select(r => new Setting(r.Text(2), r.Text(3)))];
            OnUse(machine.Key, settings.Select(s => $">@{Texts}:{s.Name}").Prepend($"@{Texts}:choose_type"), (player, recycler) => Choose(player, recycler, settings));
            OnPut(machine.Key, (player, recycler, thing) => _ = Recycle(player, recycler, thing, settings));
        }
    }

    // The first entry is above the others and does nothing.
    private static void Choose(Player player, Item recycler, Setting[] settings)
    {
        if (Item.Entry is > 0 and int entry && entry <= settings.Length)
        {
            string setting = settings[entry - 1].Name;
            Db.Execute($"INSERT INTO {Db.Table("recycler_settings")} (item_id, setting) VALUES ({recycler.Id}, {setting}) ON DUPLICATE KEY UPDATE setting = {setting}");
            player.Tell($"@{Texts}:{setting}");
        }
    }

    private async Task Recycle(Player player, Item recycler, Item thing, Setting[] settings)
    {
        if (!mBusy.Add(player.Id))
        {
            return;
        }
        try
        {
            long answer = await Db.Query($"SELECT {Db.Table("sf_Recycle")}({player.Id}, {recycler.Id}, {thing.Id})") is [Row row, ..] ? (long)row.Number(0) : -1;
            if (answer > 0)
            {
                thing.Vanish();
                player.ResourceReady((ulong)answer);
                player.Tell($"@{Texts}:success");
                return;
            }
            string setting = await Db.Query($"SELECT setting FROM {Db.Table("recycler_settings")} WHERE item_id = {recycler.Id}") is [Row set, ..] ? set.Text(0) : "";
            player.Tell($"@{Texts}:" + answer switch { -2 => "already_recycled", -4 => "no_type", -3 => settings.FirstOrDefault(s => s.Name == setting)?.Refusal ?? "choose_type", _ => "no_resource" });
        }
        finally
        {
            mBusy.Remove(player.Id);
        }
    }
}
