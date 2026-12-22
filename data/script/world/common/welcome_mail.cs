namespace Scripts.Common;

/// <summary>
/// Tells who comes from the tutorial about the mail waiting for them, the
/// welcome and what their profession's teacher writes. When the original said
/// it isn't known; here a few seconds after an arrival within the first hour,
/// unless the mail has been read.
/// </summary>
[Script]
public sealed class WelcomeMail : Script
{
    protected override Task Run()
    {
        On("player_entered_zone", e => _ = Remind(new Player(e.Subject)));
        return Task.CompletedTask;
    }

    private async Task Remind(Player player)
    {
        await Delay(TimeSpan.FromSeconds(15));
        var unread = await Db.Query($"""
            SELECT id FROM chat_mail WHERE `To` = {player.Id} AND status = 0 AND subject LIKE '@newbie_tutorial/newbie_mail:%'
               AND `time` > UNIX_TIMESTAMP() - 3600 LIMIT 1
            """);
        if (unread.Count > 0 && player.Exists)
        {
            player.Tell("@newbie_tutorial/system_messages:newbie_mail");
        }
    }
}
