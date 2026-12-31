namespace Scripts.Jedi;

/// <summary>
/// Sivarra's patients (persuasion): each has seven of twelve symptoms, and what a counteragent cures depends on how it was made. The medical droids say what a patient has and give him
/// the medicine. Five patients unlock the branch, five more bring a pendant, and another five a plant.
/// </summary>
internal sealed class Medicine : Script, IConversation
{
    private const string Texts = "quest/force_sensitive/fs_medic", Draft = "item/quest_item/fs_medic_puzzle_heal_pack";
    private const int Accept = 301, Continue = 302;
    private const int Patients = 5, Sick = 7, Kinds = 12;
    private static readonly Quest[] mQuests = [new("fs_medicine"), new("fs_medicine_2"), new("fs_medicine_3")];

    // Counted: the patients that are well, and for the one now what he has: the symptom at each place, and whether it is gone.
    private const ulong Cured = 1;

    protected override Task Run()
    {
        Converse(Talks.Sivarra, this);
        Converse(Talks.Droid, new Droid(this));
        return Task.CompletedTask;
    }

    private static Quest? On(Player player) => mQuests.FirstOrDefault(q => q.StepOf(player) > 0);

    /// <summary>
    /// The symptom that so much of an agent is for: twelfths of what experimentation can reach, from fever to internal bleeding (players' table, September 2004).
    /// </summary>
    public static int SymptomOf(double part) => Math.Clamp((int)(part * Kinds), 0, Kinds - 1);

    // What this patient has: seven different ones, drawn by the player, the quest and how many he has cured. A bit each of what has been cured or added since.
    private static List<int> SymptomsOf(Player player, Quest quest)
    {
        QuestProgress on = quest.Of(player)!;
        int[] all = [.. Enumerable.Range(0, Kinds)];
        new Random((int)(uint)(player.Id * 31 + (ulong)(quest.Name.Length * 1009 + on.TimesTaken * 101 + on.Counted(Cured)))).Shuffle(all);
        List<int> has = [.. all.Take(Sick)];
        ulong patient = 1000 + (ulong)on.Counted(Cured) * 100;
        for (int number = 0; on.Counted(patient + (ulong)number) is > 0 and var what; number++)
        {
            if (what > Kinds)
            {
                has.Remove(what - Kinds - 1);
            }
            else if (!has.Contains(what - 1))
            {
                has.Add(what - 1);
            }
        }
        return has;
    }

    private static void Change(Player player, Quest quest, int symptom, bool gone)
    {
        QuestProgress on = quest.Of(player)!;
        ulong at = 1000 + (ulong)on.Counted(Cured) * 100;
        while (on.Counted(at) > 0)
        {
            at++;
        }
        quest.Count(player, at, symptom + 1 + (gone ? Kinds : 0));
    }

    // "Please give the treatment to me so I can administer them"
    private async Task Treat(Player player, Quest quest, Npc droid)
    {
        List<(Item Item, int First, int Second, int Leaves)> packs = [];
        foreach (Row row in await Db.Query($"""
            SELECT i.id, MAX(IF(a.name = 'curesymptomone', v.value, NULL)), MAX(IF(a.name = 'curesymptomtwo', v.value, NULL)), MAX(IF(a.name = 'givesymptomone', v.value, NULL))
              FROM {Db.Table("items")} i INNER JOIN {Db.Table("item_attributes")} v ON (v.item_id = i.id) INNER JOIN {Db.Table("attributes")} a ON (a.id = v.attribute_id)
             WHERE i.parent_id = {player.Inventory.Id} AND i.item_type = {Things.HealPack} GROUP BY i.id ORDER BY i.id LIMIT 40
            """))
        {
            // a line that did not come out of the crafting has nothing: none
            static int Of(Row row, int column) => row.IsNull(column) || row.Number(column) <= 0 ? -1 : SymptomOf(row.Number(column) / 1000);
            // "Experimenting on the residual removes the added problem": from six tenths on there is none (reconstructed)
            packs.Add((new Item(row.Id(0)), Of(row, 1), Of(row, 2), row.Number(3) >= 600 ? -1 : Of(row, 3)));
        }
        if (packs.Count == 0)
        {
            return;
        }
        if (await Choose(player, "@medicine_name:fs_medic_puzzle_heal_pack", $"@{Texts}:healing_puzzle_d",
            packs.Select(p => $"{English(p.First)}{(p.Second >= 0 ? ", " + English(p.Second) : "")}{(p.Leaves >= 0 ? " (+ " + English(p.Leaves) + ")" : "")}")) is not { } chosen || quest.StepOf(player) == 0)
        {
            return;
        }
        (Item pack, int first, int second, int leaves) = packs[chosen];
        if (!pack.Exists || pack.Parent != player.Inventory.Id)
        {
            return;
        }
        pack.Use();
        droid.Say($"@{Texts}:admin_meds", player);
        List<int> has = SymptomsOf(player, quest);
        foreach (int cured in new[] { first, second }.Where(has.Contains).Distinct())
        {
            Change(player, quest, cured, true);
        }
        if (leaves >= 0 && leaves != first && leaves != second && !SymptomsOf(player, quest).Contains(leaves))
        {
            Change(player, quest, leaves, false);
        }
        if (SymptomsOf(player, quest).Count == 0)
        {
            quest.Count(player, Cured);
            droid.Say($"@{Texts}:npc_cured", player);
        }
    }

    // The list's lines can have one text of the client each: here three names stand in one.
    private static readonly string[] mEnglish =
    [
        "fever", "vomiting", "open sores", "pus-filled lesions", "erratic heart rate", "respiratory failure", "lost vision", "partial paralysis", "violent spasms", "bloody cough", "swelling",
        "internal bleeding"
    ];

    private static string English(int symptom) => symptom < 0 ? "-" : mEnglish[symptom];

    private sealed class Droid(Medicine medicine) : IConversation
    {
        private const int Asks = 301;

        public int Greeting(Player player, Npc npc)
        {
            if (Force.Phase == 4)
            {
                if (!Force.IsOn(player, "fs_support") && !Force.IsOn(player, "fs_support_2"))
                {
                    return 4;
                }
                player.FillTalk(other: Assault.HelpedBy(player).ToString());
                return 5;
            }
            return On(player) is { } quest && quest.Of(player)!.Counted(Cured) < Patients ? 1 : 4;
        }

        public int Answered(Player player, Npc npc, int answer, int page)
        {
            if (answer != Asks || On(player) is not { } quest)
            {
                return page;
            }
            player.FillTalk(other: string.Join(", ", SymptomsOf(player, quest).Select(English)));
            _ = medicine.Treat(player, quest, npc);
            return page;
        }
    }

    //=========================
    // Sivarra
    //=========================

    public int Greeting(Player player, Npc npc)
    {
        if (!Force.IsWelcome(player) || !QuestBook.IsReady(player))
        {
            return 20;
        }
        if (On(player) is { } quest)
        {
            int cured = quest.Of(player)!.Counted(Cured);
            if (cured < Patients)
            {
                player.FillTalk(other: (Patients - cured).ToString());
                return 9;
            }
            if (!player.HasRoomFor(1))
            {
                return 21;
            }
            _ = quest.Finish(player);
            return quest == mQuests[0] ? 10 : quest == mQuests[1] ? 14 : 16;
        }
        bool mine = Force.TakenNow(player)?.Name.StartsWith("fs_medicine") == true;
        if (Force.IsDone(player, "fs_medicine_3") || (Force.IsDone(player, "fs_medicine") && !mine))
        {
            return 17;
        }
        if (Force.IsDone(player, "fs_medicine_2"))
        {
            return 15;
        }
        if (Force.IsDone(player, "fs_medicine"))
        {
            return 11;
        }
        return Work.IsBusy(player) ? 19 : !player.HasSkill("science_medic_master") ? 18 : 1;
    }

    public int Answered(Player player, Npc npc, int answer, int page)
    {
        if (answer == Accept && Work.IsFree(player, "fs_medicine"))
        {
            _ = Take(player, "fs_medicine", 1);
        }
        else if (answer == Continue && mQuests.Skip(1).FirstOrDefault(q => q.CanStart(player)) is { } next)
        {
            _ = Take(player, next.Name, 2);
        }
        return page;
    }

    private static async Task Take(Player player, string quest, int step)
    {
        if (await Work.Take(player, quest, step))
        {
            player.LearnSchematic(Draft);
        }
    }
}
