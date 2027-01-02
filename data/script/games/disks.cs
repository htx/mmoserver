namespace Scripts.Games;

/// <summary>What one can read in a fragment and in the whole message, and how many parts there are (tools/reference/disks_sql.py).</summary>
internal sealed record Transmission(string Key, int First, int Parts, int Whole);

/// <summary>
/// Encoded disks, the fragments of messages that they turn into, and what the recruiters of both sides give for a whole one (docs/DISKS.md). The treasure maps are in treasure.cs.
/// </summary>
[Script]
internal sealed class Disks : Script
{
    private const string Texts = "encoded_disk/message_fragment", Maps = "treasure_map/treasure_map";
    // Two of four that a player decoded were treasure maps.
    private const double IsMap = .5;
    // "roughly 300-1000 credits for each complete file you turn in"
    private const int Least = 300, Most = 1000;

    private static readonly Transmission[] mMessages =
    [
        new("rebel1", DiskTypes.RebelTransmission, 4, DiskTypes.WholeRebelTransmission), new("rebel2", DiskTypes.ImperialPlans, 4, DiskTypes.WholeImperialPlans),
        new("imperial1", DiskTypes.RebelOrders, 3, DiskTypes.WholeRebelOrders)
    ];

    private readonly HashSet<ulong> mBusy = [];     // one exchange at a time for each player

    protected override async Task Run()
    {
        OnUse(DiskTypes.Encoded, $"@{Maps}:decode", (player, disk) => _ = Once(player, () => Decode(player, disk)));
        foreach (Transmission message in mMessages)
        {
            for (int part = 0; part < message.Parts; ++part)
            {
                OnUse(message.First + part, $"@{Texts}:combine", (player, clicked) => _ = Assemble(player, message));
            }
            OnUse(message.Whole, $"@{Maps}:use", (player, clicked) => _ = Show(player, Page(message, $"@{Texts}:complete_{message.Key}").Set("btnCancel", "Visible", "false").On("", Window.Ok)));
        }
        foreach (Row row in await Db.Query($"SELECT id, stf_variable_id FROM {Db.Table("persistent_npcs")} WHERE planet_id = {World.PlanetId} AND stf_variable_id IN ('rebel_recruiter', 'imperial_recruiter')"))
        {
            Npc recruiter = new(row.Id(0));
            string side = row.Text(1).Split('_')[0];
            OnPut(recruiter, (player, thing) => TurnIn(player, recruiter, side, thing));
        }
    }

    private static Window Page(Transmission message, string text) => new Window("Script.messageBox").Set("bg.caption.lblTitle", "Text", $"@{Texts}:name_{message.Key}").Set("Prompt.lblPrompt", "Text", text)
        .Set("btnRevert", "Visible", "false");

    private async Task Once(Player player, Func<Task> what)
    {
        if (!mBusy.Add(player.Id))
        {
            return;
        }
        try
        {
            await what();
        }
        finally
        {
            mBusy.Remove(player.Id);
        }
    }

    private static async Task Decode(Player player, Item disk)
    {
        int into = Random.Shared.NextDouble() < IsMap ? DiskTypes.TreasureMap : DiskTypes.RebelTransmission + Random.Shared.Next(mMessages.Sum(m => m.Parts));
        if (await player.Exchange([disk], 9, into))
        {
            player.Tell($"@{Maps}:sys_decode_success");
        }
    }

    private async Task Assemble(Player player, Transmission message)
    {
        if (await Show(player, Page(message, $"@{Texts}:text_{message.Key}").Set("btnOk", "Text", $"@{Texts}:combine").Set("btnCancel", "Text", $"@{Maps}:close").On("", Window.Ok).On("", Window.Cancelled)) is not { Event: 0 })
        {
            return;
        }
        await Once(player, async () =>
        {
            List<Item> parts = [];
            for (int part = 0; part < message.Parts; ++part)
            {
                if ((await Quests.Carried.Find(player, message.First + part)).FirstOrDefault() is { } one)
                {
                    parts.Add(one);
                }
            }
            bool all = parts.Count == message.Parts && await player.Exchange(parts, 9, message.Whole);
            player.Tell(all ? $"@{Texts}:sys_message_assembled" : $"@{Texts}:sys_not_all_parts");
        });
    }

    private void TurnIn(Player player, Npc recruiter, string side, Item thing)
    {
        if (mMessages.FirstOrDefault(m => m.Whole == thing.Type) is not { } message)
        {
            player.Tell("@container_error_message:container28");
            return;
        }
        _ = Once(player, async () =>
        {
            if (await player.Exchange([thing], 0, 0, Random.Shared.Next(Least, Most + 1)))
            {
                recruiter.Say($"@{Texts}:response_{message.Key}_{side}", player);
            }
        });
    }
}
