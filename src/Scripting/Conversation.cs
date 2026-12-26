namespace Mmo.Scripting;

/// <summary>
/// The talk of the NPCs with this conversation. Its pages and answers are the
/// database's (conversation_pages, conversation_options); this says where it
/// begins and what its answers do. An NPC that is to go because of an answer goes later, not
/// while it is asked here.
/// </summary>
public interface IConversation
{
    /// <summary>The page it begins with; 0: the NPC doesn't talk.</summary>
    int Greeting(Player player, Npc npc);

    /// <summary>Whether an answer with this event is shown.</summary>
    bool Offers(Player player, Npc npc, int answer) => true;

    /// <summary>
    /// An answer with an event was chosen: the page that follows, 0 to end.
    /// <paramref name="page"/> is the one the database has for it.
    /// </summary>
    int Answered(Player player, Npc npc, int answer, int page) => page;
}
