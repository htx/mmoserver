namespace Scripts.Common;

/// <summary>Tells the zone who comes and goes.</summary>
[Script]
public sealed class LoginReporter : Script
{
    protected override Task Run()
    {
        On("player_entered_zone", e => Tell(e, "arrived"));
        On("player_left_zone", e => Tell(e, "left"));
        return Task.CompletedTask;
    }

    private static void Tell(ScriptEvent e, string what) =>
        World.SystemMessage($"Zone[{e.Text("planet")}]: {e.Text("player_name")} has {what} (total players : {e.Number("players")})");
}
