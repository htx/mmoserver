namespace Scripts.Commands;

/// <summary>/burstrun: an example of a script for a command (command_table.scripthook).</summary>
[Script]
public sealed class BurstRun : Script
{
    protected override Task Run()
    {
        On("command_used", e =>
        {
            if (e.Text("command") == "burstrun")
            {
                Log($"player {e.Subject} runs");
            }
        });
        return Task.CompletedTask;
    }
}
