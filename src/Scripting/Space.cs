using System.Threading.Tasks;

namespace Mmo.Scripting;

/// <summary>A space station (docs/SPACE.md), by the id of what is hailed.</summary>
public sealed class Station(ulong id)
{
    public ulong Id { get; } = id;

    /// <summary>Its number in the table space_stations; 0: that is no station.</summary>
    public int Number => Zone.Call("station_number", Id).Int;

    /// <summary>The planet it clears ships for.</summary>
    public int Planet => Zone.Call("station_planet", Id).Int;
}

/// <summary>The ships of a player.</summary>
public sealed class Ships(Player owner)
{
    /// <summary>Whether there is one in the datapad.</summary>
    public bool Any => Zone.Call("ship_has", owner.Id).Yes;

    /// <summary>A new one (table ship_kits), at the starport nearest to the player.</summary>
    public void Give(string kit) => Zone.Call("ship_give", owner.Id, kit);

    /// <summary>In space: from his ship to something else, in metres.</summary>
    public double DistanceTo(ulong thing) => Zone.Call("ship_distance", owner.Id, thing).Number;

    /// <summary>In space: the points of damage to hull, armour and parts of the one he flies.</summary>
    public double Damage => Zone.Call("ship_damage", owner.Id).Number;

    /// <summary>Takes a share of the damage away: 1 is all of it.</summary>
    public void Mend(double share) => Zone.Call("ship_mend", owner.Id, share);

    /// <summary>Down to a starport of a planet.</summary>
    public void Land(int planet, string port) => Zone.Call("ship_land", owner.Id, planet, port);
}
