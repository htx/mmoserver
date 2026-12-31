using System.Numerics;

namespace Scripts.Quests;

/// <summary>
/// A room of a building that isn't open to everybody. <paramref name="Door"/>: where one stands in front of it, by the building's own measure, or in the world
/// if one comes in from <paramref name="Outside"/>. <paramref name="Back"/>: where one is put who has got in all the same. <paramref name="Beyond"/>: the rooms
/// to which there is no other way.
/// </summary>
internal sealed record ClosedRoom(ulong Cell, ulong Building, Vector3 Door, bool Outside, Place Back, string Warning, Func<Player, bool> Opens, params ulong[] Beyond)
{
    /// <summary>Who is in there can always leave.</summary>
    public bool IsOpen(Player player) => Opens(player) || (player.Parent is var room && (room == Cell || Beyond.Contains(room)));
}

/// <summary>
/// Doors that let only some in. The client stops a player at them without a word, so somebody has to tell it which are open to him, and him why they aren't.
/// </summary>
internal sealed class ClosedRooms(params ClosedRoom[] rooms) : Script
{
    // How near a door into the open is when his client hears of it, and how far when it has forgotten it.
    private const float InSight = 100, Forgotten = 150, AtDoorOutside = 5, AtDoor = 3;
    private static readonly TimeSpan mSilence = TimeSpan.FromSeconds(15);

    private readonly Dictionary<(ulong Player, ulong Cell), bool> mShown = [];
    private readonly Dictionary<ulong, TimeSpan> mWarned = [];

    protected override async Task Run()
    {
        On("cell_entered", e => Entered(new Player(e.Source), e.Subject, (ulong)e.Number("building"), (ulong)e.Number("previous_cell")));
        On("player_left_zone", e => Forget(e.Subject));
        On("player_entered_zone", e => Forget(e.Subject));
        while (true)
        {
            await Delay(TimeSpan.FromSeconds(1));
            foreach (Player player in World.Players.Where(p => p.IsReady))
            {
                Show(player);
                Warn(player);
            }
        }
    }

    private void Forget(ulong player)
    {
        mWarned.Remove(player);
        foreach ((ulong, ulong) door in mShown.Keys.Where(k => k.Player == player).ToArray())
        {
            mShown.Remove(door);
        }
    }

    /// <summary>Tells his client what has changed for him.</summary>
    public void Show(Player player)
    {
        ulong building = player.Building;
        Vector3 here = player.WorldPosition;
        foreach (ClosedRoom room in rooms)
        {
            float away = room.Building == building ? 0 : room.Outside && building == 0 ? Vector3.Distance(room.Door, here) : float.MaxValue;
            if (away > InSight)
            {
                if (away > Forgotten)
                {
                    mShown.Remove((player.Id, room.Cell));
                }
                continue;
            }
            bool open = room.IsOpen(player);
            if (!mShown.TryGetValue((player.Id, room.Cell), out bool shown) || shown != open)
            {
                mShown[(player.Id, room.Cell)] = open;
                player.OpenRoom(room.Cell, open);
            }
        }
    }

    private void Entered(Player player, ulong cell, ulong building, ulong from)
    {
        if (rooms.FirstOrDefault(r => r.Building == building && r.Cell == cell) is { } room && !room.Opens(player) && !room.Beyond.Contains(from))
        {
            player.Move(room.Back.Cell, room.Back.Position);
            player.Tell(room.Warning);
        }
        Show(player);
    }

    private void Warn(Player player)
    {
        if (mWarned.TryGetValue(player.Id, out TimeSpan last) && World.Time - last < mSilence)
        {
            return;
        }
        ulong parent = player.Parent, building = player.Building;
        Vector3 here = player.Position;
        if (rooms.FirstOrDefault(r => (r.Outside ? parent == 0 : r.Building == building && parent != r.Cell) && Vector3.Distance(r.Door, here) < (r.Outside ? AtDoorOutside : AtDoor)
            && !r.IsOpen(player)) is { } room)
        {
            mWarned[player.Id] = World.Time;
            player.Tell(room.Warning);
        }
    }
}
