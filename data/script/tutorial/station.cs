namespace Scripts.Tutorial;

/// <summary>The station's things and people, by the database's ids.</summary>
internal static class Station
{
    public static readonly Npc ItemOfficer = new(47513079097), BankOfficer = new(47513079099), Droid = new(47513085659),
        Panicked = new(47513085661), Nervous = new(47513085663), Soldier = new(47513085665), TrainingOfficer = new(47513085681),
        MissionOfficer = new(47513085683), MissionCommoner = new(47513079101), Quartermaster = new(47513085685);
    public static readonly Npc[] Insured = [new(47513085649), new(47513085651), new(47513085653)];
    public static readonly Npc[] Celebrities = [new(47513085677), new(47513085675)];
    public static readonly Npc[] Refugees = [new(47513085679), new(47513085671), new(47513085673)];
    public static readonly WorldObject Drum = new(2533274790395904), Bank = new(4294968324), Bazaar = new(4294968325),
        Cloning = new(4294968326), Insurance = new(4294968327), Missions = new(4294968328), Travel = new(4294968329),
        TravelForSkippers = new(4294968331);

    public static void Says(this Npc npc, string key, Player to) => npc.Say($"@newbie_tutorial/newbie_convo:{key}", to);
    public static void Shouts(this Npc npc, string key, Player to) => npc.Shout($"@newbie_tutorial/newbie_convo:{key}", to);
}

/// <summary>
/// The steps other people in the station look at (TutorialState.Step). The
/// player gets to the first of each pair by walking there, to the second by
/// what they do.
/// </summary>
internal static class Steps
{
    public const int WeaponOffered = 16, Armed = 17, BanditDefeated = 19, DocumentsOffered = 22, HasDocuments = 23,
        AtQuartermaster = 25, Delivered = 26, Sworn = 27;
}

/// <summary>The soldier who is afraid of the pirate, and hands over his pistol.</summary>
internal sealed class SoldierTalk : IConversation
{
    public const int Conversation = 37;

    // The noob CDEF pistol (An Empire Divided p. 392), as new characters have it.
    private const int WeaponFamily = 10, WeaponType = 2755;
    private const int Scared = 30, TipsHat = 41;        // conversation animations

    int IConversation.Greeting(Player player, Npc npc)
    {
        int step = new TutorialState(player).Step;
        if (step < Steps.WeaponOffered)
        {
            npc.Says("trooper_move_along", player);
            return 0;
        }
        if (step >= Steps.BanditDefeated)
        {
            npc.Says("good_job", player);
            npc.Gesture(TipsHat, player);
            return 0;
        }
        // Who has lost the pistol gets another.
        if (step >= Steps.Armed && player.Has(WeaponFamily, WeaponType))
        {
            npc.Says("convo_4_repeat", player);
            npc.Gesture(Scared, player);
            return 0;
        }
        return 1;
    }

    // Every answer with an event leads to the weapon.
    int IConversation.Answered(Player player, Npc npc, int answer, int page)
    {
        TutorialState tutorial = new(player);
        if (tutorial.Step == Steps.WeaponOffered)
        {
            tutorial.Step = Steps.Armed;
        }
        player.Give(WeaponFamily, WeaponType);
        player.Tell("@newbie_tutorial/system_messages:receive_weapon");
        return page;
    }
}

/// <summary>The officer by the mission terminal: the release documents.</summary>
internal sealed class MissionOfficerTalk : IConversation
{
    public const int Conversation = 39;

    int IConversation.Greeting(Player player, Npc npc)
    {
        if (new TutorialState(player).Step < Steps.HasDocuments)
        {
            return 1;
        }
        npc.Says("mission_1_waypoint", player);
        return 0;
    }

    int IConversation.Answered(Player player, Npc npc, int answer, int page)
    {
        TutorialState tutorial = new(player);
        if (tutorial.Step == Steps.DocumentsOffered)
        {
            tutorial.Step = Steps.HasDocuments;
        }
        return page;
    }
}

/// <summary>The Quartermaster takes the documents.</summary>
internal sealed class QuartermasterTalk : IConversation
{
    public const int Conversation = 40;
    private const int Documents = 1, OnYourWay = 2, NoDocuments = 3;

    int IConversation.Greeting(Player player, Npc npc) => new TutorialState(player).Step switch
    {
        < Steps.HasDocuments => NoDocuments,
        >= Steps.Delivered => OnYourWay,
        _ => Documents
    };

    int IConversation.Answered(Player player, Npc npc, int answer, int page)
    {
        TutorialState tutorial = new(player);
        if (tutorial.Step == Steps.AtQuartermaster)
        {
            tutorial.Step = Steps.Delivered;
        }
        return page;
    }
}
