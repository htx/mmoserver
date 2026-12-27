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

/// <summary>Something that chassis dealers deal with: its name ("@file:key", or its own), and whether the player may use it.</summary>
public sealed record ShipGoods(Item Thing, int Price, bool CanUse, string Name);

/// <summary>The ships of a player.</summary>
public sealed class Ships(Player owner)
{
    /// <summary>Whether there is one in the datapad.</summary>
    public bool Any => Zone.Call("ship_has", owner.Id).Yes;

    /// <summary>A new one (table ship_kits), at the starport nearest to the player.</summary>
    public void Give(string kit) => Zone.Call("ship_give", owner.Id, kit);

    public int Count => Zone.Call("ship_count", owner.Id).Int;

    /// <summary>The sets of blueprints in his inventory that a dealer builds a ship from; the price is what the dealer takes.</summary>
    public IReadOnlyList<ShipGoods> Blueprints => Goods(true);

    /// <summary>The parts from destroyed ships in his inventory; the price is what a dealer pays.</summary>
    public IReadOnlyList<ShipGoods> FoundParts => Goods(false);

    /// <summary>A ship from one of the <see cref="Blueprints"/>, at the starport nearest to the player; they are gone then. False: nothing has happened.</summary>
    public bool Build(ShipGoods blueprint) => Zone.Call("ship_build", owner.Id, blueprint.Thing.Id).Yes;

    private IReadOnlyList<ShipGoods> Goods(bool blueprints) =>
        [.. Zone.Call("ship_goods", owner.Id, blueprints).Text.Split('\n', StringSplitOptions.RemoveEmptyEntries).Select(line => line.Split('\t'))
            .Select(f => new ShipGoods(new Item(ulong.Parse(f[0])), int.Parse(f[1]), f[2] == "1", f[3]))];

    /// <summary>In space: from his ship to something else, in metres.</summary>
    public double DistanceTo(ulong thing) => Zone.Call("ship_distance", owner.Id, thing).Number;

    /// <summary>In space: the points of damage to hull, armour and parts of the one he flies.</summary>
    public double Damage => Zone.Call("ship_damage", owner.Id).Number;

    /// <summary>Takes a share of the damage away: 1 is all of it.</summary>
    public void Mend(double share) => Zone.Call("ship_mend", owner.Id, share);

    /// <summary>Down to a starport of a planet.</summary>
    public void Land(int planet, string port) => Zone.Call("ship_land", owner.Id, planet, port);
}
