namespace Scripts.Quests;

/// <summary>What a player has with him.</summary>
internal static class Carried
{
    /// <summary>Those of this type in his inventory, bags and all; as the database has it.</summary>
    public static async Task<IReadOnlyList<Item>> Find(Player player, int type) =>
        [.. (await Db.Query($"""
            SELECT i.id FROM {Db.Table("items")} i LEFT JOIN {Db.Table("items")} b ON (b.id = i.parent_id)
             WHERE i.item_type = {type} AND (i.parent_id = {player.Inventory.Id} OR b.parent_id = {player.Inventory.Id}) ORDER BY i.id
            """)).Select(row => new Item(row.Id(0)))];

    /// <summary>One of each of these is gone.</summary>
    public static async Task TakeOne(Player player, params int[] types)
    {
        foreach (int type in types)
        {
            (await Find(player, type)).FirstOrDefault()?.Vanish();
        }
    }
}
