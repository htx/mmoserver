using System.Numerics;

namespace Scripts.Quests.Bunker;

/// <summary>
/// The droid with the bomb: somebody at the terminal above the hall tells it where to go, until it is in front of the debris that shuts the way to the
/// overlord. Behind it a terminal keeps the way clear for longer.
/// </summary>
internal sealed class VoiceDroid(TheBunker bunker) : Script
{
    private const int Hall = 34, Passage = 36, Overlords = 37;
    private static readonly TimeSpan mTurn = TimeSpan.FromMinutes(5), mReload = TimeSpan.FromMinutes(2), mNewDroid = TimeSpan.FromSeconds(10);

    private readonly ForATime mClear = new(TimeSpan.FromMinutes(10)), mKept = new(TimeSpan.FromHours(1));
    private readonly Dictionary<ulong, TimeSpan> mReloads = [];
    private WorldObject? mTerminal, mDebris;
    private Npc? mDroid;
    private Vector2 mGoal;
    private ulong mOperator;
    private TimeSpan mSince;
    private bool mComing;

    private bool IsClear => mClear.IsOn(World.Time) || mKept.IsOn(World.Time);

    public ClosedRoom Door => new(TheBunker.Room(Passage), TheBunker.Building, new(114, -64, -154), false, new Place(TheBunker.Room(Hall), new(110, -64, -147)), "@container_name:newbie_tutorial_debris", _ => IsClear, TheBunker.Room(Overlords));

    protected override async Task Run()
    {
        mTerminal = Put("object/tangible/dungeon/shared_terminal_free_s1.iff", ("terminal_name", "terminal_free_s1"), new Place(TheBunker.Room(Hall), new Vector3(70, -52, -141.5f)));
        OnUse(mTerminal, Operate);
        WorldObject keep = Put("object/tangible/dungeon/shared_wall_terminal_s3.iff", ("terminal_name", "terminal_general_switch"), new Place(TheBunker.Room(Overlords), new Vector3(110, -68, -172)));
        OnUse(keep, player => Keep(player, keep));
        On("player_chat", e => Said(new Player(e.Subject), e.Text("text")));
        await New();
        while (true)
        {
            await Delay(TimeSpan.FromSeconds(1));
            if (IsClear)
            {
                mDebris?.Destroy();
                mDebris = null;
            }
            else if (mDebris == null && !TheBunker.Inside.Any(p => TheBunker.RoomOf(p) is Passage or Overlords))
            {
                mDebris = Put("object/tangible/dungeon/death_watch_bunker/shared_invulnerable_debris.iff", ("container_name", "newbie_tutorial_debris"), new Place(TheBunker.Room(Hall), new Vector3(DroidFloor.Debris.X, DroidFloor.Height, DroidFloor.Debris.Y)));
                TheBunker.Inside.ToList().ForEach(bunker.ShowDoors);
            }
            if (mOperator != 0 && (World.Time - mSince > mTurn || !TheBunker.IsAt(new Player(mOperator), mTerminal, 12)))
            {
                mOperator = 0;
            }
        }
    }

    private async Task New()
    {
        if (mComing)
        {
            return;
        }
        mComing = true;
        mDroid?.Destroy();
        mGoal = DroidFloor.Start;
        mDroid = await Spawn(People.MouseDroid, new Place(TheBunker.Room(Hall), new Vector3(mGoal.X, DroidFloor.Height, mGoal.Y)) { Calm = true });
        mComing = false;
    }

    private void Operate(Player player)
    {
        if (!TheBunker.IsAt(player, mTerminal!))
        {
            player.Tell(TheBunker.Text("too_far_from_terminal"));
        }
        else if (mOperator != 0 && mOperator != player.Id)
        {
            player.Tell(TheBunker.Text("terminal_in_use"));
        }
        else if (World.Time < mReloads.GetValueOrDefault(player.Id))
        {
            player.Tell(TheBunker.Text("reload_voice_pattern"));
        }
        else
        {
            mOperator = player.Id;
            mSince = World.Time;
            _ = Show(player, new Window("Script.messageBox").Set("bg.caption.lblTitle", "Text", "@terminal_name:terminal_free_s1").Set("Prompt.lblPrompt", "Text", TheBunker.Text("rc_mouse_instructions")).Set("btnCancel", "Visible", "false").On("", Window.Ok));
        }
    }

    private void Said(Player player, string text)
    {
        if (player.Id != mOperator || DroidOrder.Hear(text) is not { } order)
        {
            return;
        }
        if (!TheBunker.IsAt(player, mTerminal!, 8))
        {
            player.Tell(TheBunker.Text("too_far_from_terminal"));
            return;
        }
        mSince = World.Time;
        switch (order.What)
        {
            case Order.Reset:
                _ = New();
                break;
            case Order.Detonate when mDroid is { Exists: true } droid:
                _ = Blow(player, droid);
                break;
            case Order.Go when mDroid is { Exists: true } droid:
                mGoal = DroidFloor.Drive(mGoal, order.Way);
                droid.WalkTo(new Place(TheBunker.Room(Hall), new Vector3(mGoal.X, DroidFloor.Height, mGoal.Y)), 3);
                break;
        }
    }

    private async Task Blow(Player player, Npc droid)
    {
        Vector2 at = new(droid.Position.X, droid.Position.Z);
        droid.ShowEffect("clienteffect/combat_explosion_lair_large.cef");
        mDroid = null;
        mOperator = 0;
        mReloads[player.Id] = World.Time + mReload;
        if (Vector2.Distance(at, DroidFloor.Debris) <= DroidFloor.Blast && mClear.Begin(World.Time))
        {
            mDebris?.Destroy();
            mDebris = null;
            TheBunker.Inside.ToList().ForEach(bunker.ShowDoors);
        }
        await Delay(TimeSpan.FromSeconds(1));
        droid.Destroy();
        await Delay(mNewDroid);
        if (mDroid == null)
        {
            await New();
        }
    }

    // "Inside that room is a clearance terminal to prevent the debris from re-spawning."
    private void Keep(Player player, WorldObject terminal)
    {
        if (!TheBunker.IsAt(player, terminal))
        {
            player.Tell("@system_msg:out_of_range");
            return;
        }
        mKept.Begin(World.Time);
        player.Tell(TheBunker.Text("access_granted"));
    }
}
