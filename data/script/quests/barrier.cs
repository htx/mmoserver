namespace Scripts.Quests;

/// <summary>
/// Something in the way that has to be shot to pieces (an NPC template of family 7). Then the way is clear for all, for a time; after that it lies there
/// again, as soon as nobody is <paramref name="passing"/>.
/// </summary>
internal sealed class Barrier(int what, Place place, ForATime clear, Func<bool> passing) : Script
{
    protected override async Task Run()
    {
        while (true)
        {
            if (!clear.IsOn(World.Time) && !passing() && await Spawn((ulong)what, place) is { } debris)
            {
                debris.CanBeHit();
                while (!debris.IsDead && debris.Exists)
                {
                    await WaitEvent("creature_died", debris.Id, TimeSpan.FromSeconds(1));
                }
                foreach (Player player in World.Players.Where(p => p.Parent == place.Cell))
                {
                    debris.Effect("clienteffect/combat_explosion_lair_large.cef", player);
                }
                clear.Begin(World.Time);
            }
            await Delay(TimeSpan.FromSeconds(5));
        }
    }
}
