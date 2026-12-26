using System.Numerics;

namespace Scripts.Quests.Hero;

/// <summary>
/// The hermit at the bottom of the Squill Cave: he wants the skull from the squills' lair, tells of the
/// four marks, and has the ring for who bears them all. He also hands out what somebody had no room for.
/// </summary>
internal sealed class Hermit : Script, IConversation
{
    // The steps of his quest: the skull, the marks; then the ring is owed (Mark.Hero).
    private const int Skull = 1, Marks = 2;

    private const ulong LairsRoom = 7125588;
    private static readonly Vector3 mLairsPlace = new(-57.3f, -65.6f, -229.9f);

    private readonly HashSet<ulong> mSearching = [];

    private static Quest Quest => Mark.Hero.Quest;

    protected override Task Run()
    {
        Converse(Talks.Hermit, this);
        WorldObject lair = Put("object/tangible/furniture/modern/shared_searchable_squill_lair_01.iff", ("frn_n", "squill_lair"),
            new Place(LairsRoom, mLairsPlace), Mark.Text("menu_search"));
        OnUse(lair, player => _ = Search(player, lair));
        return Task.CompletedTask;
    }

    //=========================
    // the skull
    //=========================

    private async Task Search(Player player, WorldObject lair)
    {
        if (player.IsDead || player.Building != lair.Building || player.DistanceTo(lair) > 8 || !mSearching.Add(player.Id))
        {
            return;
        }
        try
        {
            // Once, unless he has thrown it away.
            if (Quest.StepOf(player) != Skull || await SkullOf(player) != null)
            {
                player.Tell(Mark.Say("already_search"));
            }
            else if (!player.HasRoomFor(1))
            {
                player.Tell(Mark.Say("inventory"));
            }
            else if (await Things.Give(player, Quest, Things.Skull) != null)
            {
                player.Tell(Mark.Say("receive"));
            }
        }
        finally
        {
            mSearching.Remove(player.Id);
        }
    }

    // Wherever he keeps it.
    private static async Task<Item?> SkullOf(Player player)
    {
        foreach (Item skull in Things.Of(player, Quest).ToArray())
        {
            if ((await Db.Query($"SELECT id FROM {Db.Table("items")} WHERE id = {skull.Id}")).Count > 0)
            {
                return skull;
            }
        }
        return null;
    }

    private static bool HasSkull(Player player) => Things.Of(player, Quest).Any(s => s.Parent == player.Inventory.Id);

    private static async Task TakeSkull(Player player)
    {
        Item[] skulls = [.. Things.Of(player, Quest)];
        if (await Quest.Advance(player, Marks))
        {
            foreach (Item skull in skulls)
            {
                skull.Vanish();
            }
        }
    }

    //=========================
    // the talk
    //=========================

    private static class Page
    {
        public const int WellMet = 1, WhatDoYouSeek = 14, Hints = 16, YesMyFriend = 24, CanItBe = 25, NoRoomForRing = 27, SomethingIsMissing = 28,
            AllIsThere = 29, NoRoom = 30, HeroReturns = 31;
    }

    // The things of marks he has earned, and the ring.
    private static Mark[] Owed(Player player) => [.. Mark.Four.Append(Mark.Hero).Where(m => m.IsOwed(player))];

    public int Greeting(Player player, Npc npc)
    {
        if (!QuestBook.IsReady(player))
        {
            return 0;
        }
        if (Owed(player).Length > 0)
        {
            return Page.SomethingIsMissing;
        }
        if (Mark.Hero.IsEarned(player))
        {
            return Page.HeroReturns;
        }
        return Quest.StepOf(player) switch
        {
            Skull => Page.WhatDoYouSeek,
            Marks => Mark.Four.All(m => m.IsEarned(player)) ? Page.CanItBe : Page.YesMyFriend,
            _ => Page.WellMet
        };
    }

    public bool Offers(Player player, Npc npc, int answer) => (Choice)answer != Choice.Skull || HasSkull(player);

    public int Answered(Player player, Npc npc, int answer, int page)
    {
        switch ((Choice)answer)
        {
            case Choice.Task when Quest.CanStart(player):
                _ = Quest.Start(player);
                return page;
            case Choice.Skull when Quest.StepOf(player) == Skull && HasSkull(player):
                _ = TakeSkull(player);
                return page;
            case Choice.Hero when Quest.StepOf(player) == Marks && Mark.Four.All(m => m.IsEarned(player)):
                if (!player.HasRoomFor(1))
                {
                    return Page.NoRoomForRing;
                }
                _ = Mark.Hero.Earn(player);
                return page;
            case Choice.Owed:
                Mark[] owed = Owed(player);
                if (!player.HasRoomFor(owed.Length))
                {
                    return Page.NoRoom;
                }
                _ = Hand(player, owed);
                return page;
            default:
                return 0;
        }
    }

    private static async Task Hand(Player player, Mark[] owed)
    {
        foreach (Mark mark in owed)
        {
            await mark.Hand(player);
        }
    }
}
