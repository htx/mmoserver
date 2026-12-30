using System.Numerics;

namespace Scripts.Tatooine;

/// <summary>
/// Max Rebo at his organ in Jabba's throne room. The client has him play it once ("sp_02", 117 pictures at 30 a second), so he is told again and
/// again. Droopy McCool and Sy Snootles do without a script (docs/PROFESSIONS.md, "Bands that are always there").
/// </summary>
[Script]
public sealed class JabbasBand : Script
{
    private static readonly Npc Max = new(47513078665);
    private static readonly TimeSpan OnceThrough = TimeSpan.FromSeconds(3.9);

    protected override async Task Run()
    {
        // before him, where he stands in the database
        while (!Max.Exists)
        {
            await Delay(TimeSpan.FromSeconds(5));
        }
        Put("object/tangible/instrument/shared_organ_max_rebo.iff", ("obj_n", "obj_nalargon"), new Place(Max.Parent, Max.Position));
        while (true)
        {
            Max.Animate("sp_02");
            await Delay(OnceThrough);
        }
    }
}
