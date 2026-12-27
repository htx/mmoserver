namespace Scripts.Space;

/// <summary>
/// Chassis dealers in the starports (docs/SPACE.md, "Dealers"): they build a ship from a shipwright's blueprints for a fee, and buy parts from ships that were
/// destroyed. Their words and windows are the client's (conversation/chassis_npc, chassis_npc, space/space_loot).
/// </summary>
[Script]
public sealed class Dealers : Script, IConversation
{
    private const int Conversation = 2740;
    private const int Buy = 180, Sell = 181;                                // conversation_event_types
    private const int Greets = 1, Blueprints = 2, Buys = 3, NothingToSell = 4;

    // How many ships somebody can have: our own choice, the client only says that there is an end to it.
    private const int MostShips = 8;
    private const string Texts = "chassis_npc", Loot = "space/space_loot";

    private readonly HashSet<ulong> mBusy = [];                             // players with a window

    protected override Task Run()
    {
        Converse(Conversation, this);
        return Task.CompletedTask;
    }

    public int Greeting(Player player, Npc npc) => Greets;

    public int Answered(Player player, Npc npc, int answer, int page)
    {
        switch (answer)
        {
            case Buy:
                _ = Once(player, Build(player));
                return Blueprints;

            case Sell when player.Ships.FoundParts.Count == 0:
                return NothingToSell;

            case Sell:
                _ = Once(player, Purchase(player));
                return Buys;

            default:
                return page;
        }
    }

    private async Task Once(Player player, Func<Task> deal)
    {
        if (!mBusy.Add(player.Id))
        {
            return;
        }
        try
        {
            await deal();
        }
        finally
        {
            mBusy.Remove(player.Id);
        }
    }

    private Func<Task> Build(Player player) => async () =>
    {
        IReadOnlyList<ShipGoods> blueprints = player.Ships.Blueprints;
        if (blueprints.Count == 0)
        {
            player.Tell(new Message(Texts, "no_deeds"));
            return;
        }
        if (player.Ships.Count >= MostShips)
        {
            player.Tell(new Message(Texts, "already_have"));
            return;
        }
        if (await Choose(player, $"@{Texts}:buy_ship_title", $"@{Texts}:buy_ship_prompt", blueprints.Select(b => b.Name), $"@{Texts}:btn_buy") is not { } line)
        {
            return;
        }
        ShipGoods chosen = blueprints[line];
        // the client's question has no place for the fee
        if (await Choose(player, $"@{Texts}:confirm_transaction", $"@{Texts}:{(chosen.CanUse ? "can_use" : "cannot_use")}", [$"Yes, for {chosen.Price} credits", "No"]) != 0)
        {
            return;
        }
        if (player.Ships.Blueprints.All(b => b.Thing.Id != chosen.Thing.Id))
        {
            player.Tell(new Message(Texts, "not_in_inv"));
            return;
        }
        if (player.Ships.Count >= MostShips)
        {
            player.Tell(new Message(Texts, "already_have"));
            return;
        }
        if (!player.Pay(-chosen.Price))
        {
            player.Tell(new Message(Texts, "no_money"));
            return;
        }
        if (!player.Ships.Build(chosen))
        {
            player.Pay(chosen.Price);
            player.Tell(new Message(Texts, "failed"));
            return;
        }
        player.Tell(new Message(Texts, "succeed"));
        player.Tell(new Message(Texts, "bought_chassis"));
    };

    // One after the other, until he has had enough.
    private Func<Task> Purchase(Player player) => async () =>
    {
        while (player.Ships.FoundParts is { Count: > 0 } parts)
        {
            if (await Choose(player, $"@{Loot}:sell_loot_title", $"@{Loot}:sell_loot_prompt", parts.Select(p => p.Name), $"@{Loot}:sell_loot_button") is not { } line)
            {
                return;
            }
            ShipGoods sold = parts[line];
            if (player.Ships.FoundParts.All(p => p.Thing.Id != sold.Thing.Id) || !player.Pay(sold.Price))
            {
                continue;
            }
            sold.Thing.Vanish();
            string[] name = sold.Name.TrimStart('@').Split(':');
            player.Tell(new Message(Loot, "sold_item") { OtherKey = name.Length == 2 ? (name[0], name[1]) : ("", ""), Other = name.Length == 2 ? "" : sold.Name, Number = sold.Price });
        }
    };
}
