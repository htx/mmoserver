using System.Globalization;

namespace Scripts.Jedi;

/// <summary>What of a crystal can be reckoned without a world (docs/JEDI.md).</summary>
internal static class CrystalRules
{
    public const int Qualities = 7;

    // The best there is of each, and how many digits: players' guide of January 2005 and the swganh wiki.
    private static readonly (string Name, double Best, int Digits)[] mValues =
    [
        ("mindamage", 50, 0), ("maxdamage", 50, 0), ("attackspeed", -0.6, 2), ("woundchance", 4, 2), ("attackhealthcost", -9, 0), ("attackactioncost", -9, 0), ("attackmindcost", -9, 0), ("forcecost", -9, 0)
    ];

    // Half of its values are more than nothing, at least two.
    private const double Has = 0.5;
    private const int Least = 2;

    /// <summary>
    /// What a crystal of this quality (0 poor to 6 flawless) turns out to be when it is tuned: each quality has a seventh of what is possible, from there on up. How much belongs to which
    /// quality, and that not all values are there, is our own choice.
    /// </summary>
    public static IReadOnlyList<(string Name, string Value)> Roll(int quality, Func<double> die)
    {
        List<(string, string)> rolled = [];
        List<(string Name, double Best, int Digits)> left = [.. mValues];
        while (left.Count > 0)
        {
            var value = left[(int)(die() * left.Count)];
            left.Remove(value);
            if (rolled.Count >= Least && die() >= Has)
            {
                continue;
            }
            double part = (Math.Clamp(quality, 0, Qualities - 1) + die()) / Qualities, amount = Math.Round(value.Best * part, value.Digits, MidpointRounding.AwayFromZero);
            if (amount != 0)
            {
                rolled.Add((value.Name, amount.ToString($"F{value.Digits}", CultureInfo.InvariantCulture)));
            }
        }
        int condition = 700 + (int)(die() * 701);
        rolled.Add(("condition", $"{condition}/{condition}"));
        return rolled;
    }

    /// <summary>"@jedi_spam:saber_color_7": 7; -1: another text.</summary>
    public static int NumberOf(string text) => text.Length > 0 && int.TryParse(text[(text.LastIndexOf('_') + 1)..], out int number) ? number : -1;
}

/// <summary>The crystals of the lightsabers (docs/JEDI.md): tuning them. What they do in a saber is the server's (Lightsaber.cpp).</summary>
internal sealed class Sabers : Script
{
    private const string Texts = "jedi_spam";

    /// <summary>The training lightsaber (item_types).</summary>
    public const int Training = 2300;

    /// <summary>What tuning one that isn't only a colour costs: that it does is in the players' guide, how much is ours.</summary>
    private const int TuningCosts = 75;

    private readonly HashSet<ulong> mBusy = [];

    protected override async Task Run()
    {
        foreach (int crystal in Enumerable.Range(Things.ColorCrystal12, Things.ColorCrystal30 - Things.ColorCrystal12 + 1).Concat(Enumerable.Range(Crystals.ColorRed, Crystals.PearlFlawless - Crystals.ColorRed + 1)))
        {
            OnUse(crystal, $"@{Texts}:tune_crystal", (player, item) => _ = Tune(player, item));
        }
        await Task.CompletedTask;
    }

    private static bool IsUntuned(Player player, Item crystal) => crystal.Parent == player.Inventory.Id && crystal.Value("crystal_owner_id") is "0" or "";

    /// <summary>"Once this crystal has been tuned you will be the only Jedi that can use it."</summary>
    private async Task Tune(Player player, Item crystal)
    {
        if (!player.HasSkill(Trials.Initiate) || !IsUntuned(player, crystal) || !mBusy.Add(player.Id))
        {
            return;
        }
        try
        {
            Window ask = new Window("Script.messageBox").Set("bg.caption.lblTitle", "Text", $"@{Texts}:confirm_tune_title").Set("Prompt.lblPrompt", "Text", $"@{Texts}:confirm_tune_prompt")
                .Set("btnRevert", "Visible", "false").On("", Window.Ok).On("", Window.Cancelled);
            if (await Show(player, ask) is not { Event: 0 } || !IsUntuned(player, crystal))
            {
                return;
            }
            int color = CrystalRules.NumberOf(crystal.Value("color")), quality = CrystalRules.NumberOf(crystal.Value("crystal_quality"));
            if (quality >= 0 && !player.PayForce(TuningCosts))
            {
                return;
            }
            IReadOnlyList<(string Name, string Value)> values = quality >= 0 ? CrystalRules.Roll(quality, Random.Shared.NextDouble) : [];
            string text = string.Join(' ', values.Select(v => $"{v.Name} {v.Value}"));
            if (await Db.Query($"SELECT {Db.Table("sf_CrystalTune")}({crystal.Id}, {player.Id}, {player.Name}, {text})") is not [Row row, ..] || row.Int(0) != 1)
            {
                return;
            }
            foreach ((string name, string value) in values.Prepend(("crystal_owner_id", player.Id.ToString())).Prepend(("crystal_owner", player.Name)))
            {
                crystal.Show(name, value);
            }
            player.Tell(Force.Say(Texts, "crystal_tune_success"));
            Raise(new ScriptEvent("crystal_tuned", player.Id, crystal.Id).With("color", color));
        }
        finally
        {
            mBusy.Remove(player.Id);
        }
    }
}
