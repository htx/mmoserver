namespace Scripts.Dev;

/// <summary>
/// Writes every script event to the zone's log, to see what the server knows
/// players are doing: grep 'event:' in the zone's log.
/// </summary>
[Script]
public sealed class EventLogger : Script
{
    protected override Task Run()
    {
        On(AnyEvent, e => Log($"event: {e.Name} subject={e.Subject} source={e.Source} "
            + string.Join(' ', e.Fields.OrderBy(f => f.Key).Select(f => $"{f.Key}={f.Value}"))));
        return Task.CompletedTask;
    }
}
