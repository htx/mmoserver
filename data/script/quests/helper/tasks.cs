using Counts = System.Collections.Generic.IReadOnlyDictionary<ulong, int>;

namespace Scripts.Quests.Helper;

/// <summary>What a task of the helper droid wants to see (docs/HELPER_DROID.md).</summary>
internal enum Wants
{
    Advice,                 // nothing but that he has read it
    Choice,                 // one of three weapons
    Kill,
    Harvest,
    HideAndBone,
    Hides,
    Camp,
    Craft,
    Survey,
    Sample,
    Dance,
    Music,
    Restyle,
    Flourish,
    Place,
    Entertain,
    Diagnose,
    Tend,
    TendMany
}

/// <summary>One of them. <paramref name="Goal"/>: a number of helper_settings, "" for once; <paramref name="Said"/>: the one the client's text names.</summary>
internal sealed record HelperTask(Wants Wants, string Goal = "", int Said = 1)
{
    /// <summary>The second button explains how, with this text.</summary>
    public string Help { get; init; } = "";

    /// <summary>A kill counts only with one of these, in small letters.</summary>
    public string[] Specials { get; init; } = [];

    /// <summary>They are done to oneself, not to who is killed.</summary>
    public bool ToHimself { get; init; }

    /// <summary>What is crafted (item_types).</summary>
    public int[] Items { get; init; } = [];

    /// <summary>Crafting for practice is good enough.</summary>
    public bool Practice { get; init; }

    /// <summary>What is sampled or surveyed (resource_categories.typename), or where he has to go (<see cref="Player.Place"/>).</summary>
    public string[] What { get; init; } = [];

    /// <summary>Advice and a choice bring nothing, and aren't counted for the gifts.</summary>
    public bool IsPaid => Wants is not (Wants.Advice or Wants.Choice);
}

/// <summary>A profession that one can begin with, and its tasks: their numbers are the quest's steps and the client's texts (new_player.stf).</summary>
internal sealed record Profession(string Name, string Novice, params HelperTask[] Tasks)
{
    public Quest Quest { get; } = new("helper_" + Name);
    public string Title => char.ToUpperInvariant(Name[0]) + Name[1..];

    public HelperTask? At(int step) => step >= 1 && step <= Tasks.Length ? Tasks[step - 1] : null;
    public int Last => Tasks.Length;

    /// <summary>What he has done of it that counts for the gifts.</summary>
    public int Paid(int step, bool isDone) => (isDone ? Tasks : Tasks.Take(step - 1)).Count(t => t.IsPaid);
}

/// <summary>The rules of the tasks: what is counted how, and when it is enough.</summary>
internal static class HelperRules
{
    private static readonly int[] Stimpacks = [1768, 1769, 1770, 1771, 1772];
    private const int Dart = 1976, ChemicalSurvey = 5, CdefRifle = 2344;

    public static readonly Profession[] Professions =
    [
        new("brawler", "combat_brawler_novice",
            new(Wants.Choice),
            new(Wants.Kill),
            new(Wants.Kill) { Specials = ["berserk1", "berserk2"], ToHimself = true, Help = "brawler_berserk" },
            new(Wants.Kill) { Specials = ["unarmedlunge1", "melee1hlunge1", "melee2hlunge1", "polearmlunge1"], Help = "brawler_lunge" },
            new(Wants.Kill) { Specials = ["centerofbeing"], ToHimself = true, Help = "brawler_center_of_being" },
            new(Wants.Kill, "kills", 10)),
        new("marksman", "combat_marksman_novice",
            new(Wants.Choice),
            new(Wants.Kill),
            new(Wants.Kill) { Specials = ["pointblanksingle1"], Help = "marksman_point_blank_single" },
            new(Wants.Kill) { Specials = ["overchargeshot1"], Help = "marksman_overcharge_shot" },
            new(Wants.Kill, "kills", 10)),
        new("scout", "outdoors_scout_novice",
            new(Wants.Advice),
            new(Wants.Harvest),
            new(Wants.HideAndBone, "first_hides", 3),
            new(Wants.Craft) { Items = [Dart] },
            new(Wants.Camp),
            new(Wants.Hides, "hides", 90)),
        new("artisan", "crafting_artisan_novice",
            new(Wants.Survey) { What = ["mineral"] },
            new(Wants.Sample, "minerals", 8) { What = ["mineral"] },
            new(Wants.Sample, "metals", 19) { What = ["metal"] },
            new(Wants.Craft) { Items = [ChemicalSurvey] },
            new(Wants.Craft, "rifles", 5) { Items = [CdefRifle], Practice = true }),
        new("entertainer", "social_entertainer_novice",
            new(Wants.Dance),
            new(Wants.Music),
            new(Wants.Restyle) { Help = "entertainer_image_design" },
            new(Wants.Flourish),
            new(Wants.Place) { What = ["cantina", "theater"] },
            new(Wants.Entertain, "listeners", 7)),
        new("medic", "science_medic_novice",
            new(Wants.Advice),
            new(Wants.Place) { What = ["hospital"] },
            new(Wants.Diagnose) { Help = "medic_diagnose" },
            new(Wants.Tend) { What = ["hospital"], Help = "medic_tend_wounds" },
            new(Wants.Craft) { Items = Stimpacks },
            new(Wants.TendMany, "patients", 5))
    ];

    public static Profession? Of(string name) => Professions.FirstOrDefault(p => p.Name == name);
    public static Profession? ByNovice(string skill) => Professions.FirstOrDefault(p => p.Novice == skill);

    /// <summary>Nothing of theirs can be given another shape: the client has a text for each of them that says so.</summary>
    public static bool CantBeStyled(Species species) => species is Species.MonCalamari or Species.Wookiee or Species.Sullustan or Species.Ithorian;

    //=========================
    // counting: character_quest_counts.what
    //=========================

    public const ulong Done = 1, Hide = 2, Bone = 3;

    /// <summary>What kind of experience the kills were, and for an entertainer which art it was.</summary>
    private const ulong Kind = 100;

    public static readonly string[] Kinds =
    [
        "combat_meleespecialize_unarmed", "combat_meleespecialize_onehand", "combat_meleespecialize_twohand", "combat_meleespecialize_polearm",
        "combat_rangedspecialize_pistol", "combat_rangedspecialize_carbine", "combat_rangedspecialize_rifle", "combat_general", "dance", "music"
    ];

    public static ulong KindOf(string experience) => Kind + (ulong)(Array.IndexOf(Kinds, experience) is >= 0 and int kind ? kind : Array.IndexOf(Kinds, "combat_general"));

    /// <summary>The kind he has shown most of.</summary>
    public static string Shown(Counts counts) => counts.Where(c => c.Key >= Kind && c.Key < Kind + (ulong)Kinds.Length)
        .OrderByDescending(c => c.Value).ThenBy(c => c.Key).Select(c => Kinds[(int)(c.Key - Kind)]).FirstOrDefault("");

    /// <summary>Somebody who has listened or watched: once for each art.</summary>
    public static ulong Guest(ulong player, bool music) => player * 2 + (music ? 1UL : 0);

    /// <summary>A resource by its name; far from all other numbers.</summary>
    public static ulong Resource(string name) => name.Aggregate(14695981039346656037UL, (hash, c) => (hash ^ c) * 1099511628211UL) | 1UL << 62;

    private static bool IsSomebody(ulong what) => what >= 1UL << 32;

    /// <summary>How much of the task is done, for the window.</summary>
    public static int Counted(HelperTask task, Counts counts) => task.Wants switch
    {
        Wants.HideAndBone => Math.Min(counts.GetValueOrDefault(Hide), counts.GetValueOrDefault(Bone)),
        Wants.Hides => counts.GetValueOrDefault(Hide),
        Wants.Sample => counts.Where(c => IsSomebody(c.Key)).Select(c => c.Value).DefaultIfEmpty(0).Max(),
        Wants.Entertain => Math.Max(GuestsOf(counts, false), GuestsOf(counts, true)),
        Wants.TendMany => counts.Keys.Count(IsSomebody),
        _ => counts.GetValueOrDefault(Done)
    };

    private static int GuestsOf(Counts counts, bool music) => counts.Keys.Count(k => IsSomebody(k) && k % 2 == (music ? 1UL : 0));

    /// <summary>The experience for the last of them: that of the art that had the guests.</summary>
    public static string ArtOf(Counts counts) => GuestsOf(counts, true) > GuestsOf(counts, false) ? "music" : "dance";

    /// <summary>Whether a special that he has used then makes this kill count: one that is aimed at somebody has to have been aimed at the one who is dead.</summary>
    public static bool Helps(HelperTask task, Dictionary<string, (ulong Target, TimeSpan At)> used, ulong creature, TimeSpan now, TimeSpan lasts) =>
        task.Specials.Length == 0 || task.Specials.Any(s => used.TryGetValue(s, out var one) && now - one.At <= lasts && (task.ToHimself || one.Target == creature));
}
