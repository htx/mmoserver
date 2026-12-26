using System.Numerics;

namespace Scripts.Quests.Hero;

/// <summary>
/// The wild bladeback boar around the old race track north of Bestine. The mark lies on its corpse for one
/// of those who may loot it. It comes back three more times at the same place.
/// </summary>
internal sealed class BoarVisit(Vector3 place) : Visit(place)
{
    private const int Boars = 4;
    private const float Near = 64;
    // Until the next one is there; how long the last corpse is waited for. Our own choice.
    private static readonly TimeSpan mNext = TimeSpan.FromSeconds(40), mLast = TimeSpan.FromMinutes(3);

    private Npc? mBoar;
    private int mKilled;

    // Once somebody has found it, he and his friends wait for the next ones.
    public override bool IsBusy => mBoar is { IsDead: false, InCombat: true } || (mKilled > 0 && World.Players.Any(p => Vector3.Distance(p.WorldPosition, Place) < Near));

    protected override async Task Happen()
    {
        while (mKilled < Boars)
        {
            mBoar = await Appear(People.Boar, Place, calm: false);
            if (mBoar == null)
            {
                break;
            }
            await WaitEvent("creature_died", mBoar.Id);
            mKilled++;
            Glitter(mBoar);
            await Delay(mNext);
        }
        await Delay(mLast);
        IsOver = true;
    }

    private void Glitter(Npc boar)
    {
        Item mark = boar.Carry(Things.Courage);
        OnTake(mark, player => Take(player));
        foreach (Player near in World.Players.Where(p => Vector3.Distance(p.WorldPosition, boar.WorldPosition) < Near))
        {
            near.Tell(Mark.Say("courage_notice_object"));
        }
    }

    // One of those who may loot the corpse. What he gets is his own mark and the badge.
    private bool Take(Player player)
    {
        if (Mark.Courage.IsEarned(player) || !QuestBook.IsReady(player))
        {
            player.Tell(Mark.Say("courage_already_have_mark"));
            return false;
        }
        if (!player.HasRoomFor(1))
        {
            player.Tell(Mark.Say("inventory"));
            return false;
        }
        _ = Mark.Courage.Earn(player);
        return true;
    }
}
