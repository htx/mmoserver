using System.Globalization;

namespace Scripts.Quests.Hero;

/// <summary>The Mark of the Hero: who wears it when he dies can come back to life where he lies.</summary>
internal sealed class Ring : Script
{
    private const int Type = 1135;
    private const string Uses = "counter_uses_remaining", Ready = "restore_ready";
    // "A small amount of life", says the client. Our own choice.
    private const double Life = .1;
    private static readonly TimeSpan mWait = TimeSpan.FromHours(23);

    private readonly HashSet<ulong> mAtIt = [];

    protected override Task Run()
    {
        OnUse(Type, Mark.Text("menu_restore"), (player, ring) => _ = Restore(player, ring));
        return Task.CompletedTask;
    }

    private async Task Restore(Player player, Item ring)
    {
        DateTimeOffset now = DateTimeOffset.UtcNow;
        DateTimeOffset ready = DateTimeOffset.FromUnixTimeSeconds(Number(ring, Ready));
        long uses = Number(ring, Uses);
        if (!player.IsDead)
        {
            player.Tell(Mark.Say("restore_not_dead"));
        }
        else if (ring.Parent != player.Id)
        {
            player.Tell(Mark.Say("restore_not_equipped"));
        }
        else if (ready > now)
        {
            player.Tell(Mark.Say("restore_not_yet") with { Other = Time(ready - now) });
        }
        else if (uses <= 0)
        {
            // the client has no text for it
            player.Tell("The ring has lost its power.");
        }
        else if (mAtIt.Add(ring.Id))
        {
            try
            {
                // Paid for first: a zone that goes down now gives no life for nothing.
                await ring.SetValues((Uses, $"{uses - 1}"), (Ready, $"{(now + mWait).ToUnixTimeSeconds()}"));
                if (player.Revive(Life))
                {
                    player.ShowEffect("clienteffect/healing_healdamage.cef");
                    player.Tell(Mark.Say("restore_msg"));
                }
            }
            finally
            {
                mAtIt.Remove(ring.Id);
            }
        }
    }

    private static long Number(Item ring, string attribute) => long.TryParse(ring.Value(attribute), CultureInfo.InvariantCulture, out long number) ? number : 0;

    // "You cannot use this special ability for ..."
    internal static string Time(TimeSpan left)
    {
        int minutes = Math.Max(1, (int)Math.Ceiling(left.TotalMinutes)), hours = minutes / 60;
        minutes %= 60;
        string text = hours > 0 ? $"{hours} hour{(hours > 1 ? "s" : "")}" : "";
        return minutes == 0 ? text : $"{text}{(text != "" ? " and " : "")}{minutes} minute{(minutes > 1 ? "s" : "")}";
    }
}
