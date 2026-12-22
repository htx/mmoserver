namespace Mmo.Scripting;

/// <summary>
/// How far a player is in the new-player tutorial. The zone keeps it, saves it,
/// and its NPCs and terminals look at it too.
/// </summary>
public sealed class TutorialState(Player player)
{
    /// <summary>False in every other zone, and once the player has left.</summary>
    public bool Exists => Zone.Call("tutorial_state", player.Id).Int != 0;

    /// <summary>The step, from 1; saved.</summary>
    public int Step
    {
        get => Zone.Call("tutorial_step", player.Id).Int;
        set => Zone.Call("tutorial_set_step", player.Id, value);
    }

    /// <summary>The station's room the player is in, from 1.</summary>
    public int Room => Zone.Call("tutorial_room", player.Id).Int;

    /// <summary>Shows the planets and cities to leave for; choosing one ends the tutorial.</summary>
    public void ShowDestinations() => Zone.Call("tutorial_destinations", player.Id);

    /// <summary>The profession chosen at the creation: "combat_brawler".</summary>
    public string Profession => Zone.Call("tutorial_profession", player.Id).Text;
}
