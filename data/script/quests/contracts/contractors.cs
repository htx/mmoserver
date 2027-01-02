using System.Globalization;
using System.Text;

namespace Scripts.Quests.Contracts;

/// <summary>What the answers do (tools/reference/contracts_sql.py).</summary>
internal static class Say
{
    public const int Crafts = 301, Levels = 311, Take = 321, GiveUp = 322;
}

/// <summary>What one can be asked to make: by which craft, at which level (0 to 2), with which skill.</summary>
internal sealed record Goods(int Craft, int Level, string Skill, int Type, string File, string Key, int Experience);

/// <summary>Somebody's order.</summary>
internal sealed record Contract(ulong Crate, int Wanted, int Credits, string ExperienceType, int Experience)
{
    public int Done { get; set; }
}

/// <summary>
/// The contractors in the halls of the Commerce Guild (docs/CONTRACTS.md): they want so many of something that the crafter knows how to make, and pay for a crate full of it.
/// </summary>
[Script]
internal sealed class Contractors : Script, IConversation
{
    private const string Texts = "quest/crafting_contract/system_messages";

    // The pages (tools/reference/contracts_sql.py).
    private const int Hello = 1, Level = 3, Offer = 4, CrateGiven = 5, NoRoom = 6, NoJobs = 7, NotYet = 8, Paid = 11, Stranger = 12;

    // By their numbers in the talk: the skills, what is theirs of all that these skills can make, the experience and the crate.
    private static readonly (string Skills, string[] Makes, string Experience, int Crate)[] mCrafts =
    [
        ("crafting_artisan_", [""], "crafting_general", 0),
        ("crafting_architect_", ["object/tangible/furniture/"], "crafting_structure_general", 1),
        ("crafting_armorsmith_", ["object/tangible/wearables/"], "crafting_clothing_armor", 2),
        ("crafting_chef_", ["object/tangible/food/"], "crafting_food_general", 3),
        ("crafting_droidengineer_", ["object/tangible/deed/pet_deed/", "object/tangible/droid/", "object/tangible/medicine/"], "crafting_droid_general", 4),
        ("crafting_tailor_", ["object/tangible/wearables/"], "crafting_clothing_general", 5),
        ("crafting_weaponsmith_", ["object/weapon/"], "crafting_weapons_general", 6)
    ];

    // Nobody wants these in a crate: parts, buildings, vehicles.
    private static readonly string[] mNever = ["/component/", "/deed/generator", "/deed/harvester", "/deed/vehicle", "/crafting/station", "/ship/"];
    private const int Dearest = 1500;

    // Our own choice, for lack of a source: how many, and what is paid for each point of the thing's experience ("The pay is not great").
    private static readonly int[] mWanted = [5, 4, 3];
    private static readonly double[] mCredits = [1, 1.25, 1.5];
    private const double Bonus = .2;

    private readonly List<Goods> mGoods = [];
    private readonly Dictionary<ulong, Contract> mContracts = [];
    private readonly Dictionary<ulong, (int Craft, Goods? What, int Level)> mTalks = [];
    private readonly HashSet<ulong> mBusy = [];
    private int mFirstCrate;

    protected override async Task Run()
    {
        if (await Db.Query($"SELECT conversation_id, first_crate FROM {Db.Table("contract_settings")} WHERE EXISTS (SELECT 1 FROM {Db.Table("persistent_npcs")} WHERE stf_variable_id = 'crafting_contractor' AND planet_id = {World.PlanetId})") is not [Row settings, ..])
        {
            return;
        }
        mFirstCrate = settings.Int(1);
        On("quests_loaded", e => _ = Load(new Player(e.Subject)));
        On("player_left_zone", e =>
        {
            mContracts.Remove(e.Subject);
            mTalks.Remove(e.Subject);
        });
        foreach (Player player in World.Players)
        {
            _ = Load(player);
        }
        for (int crate = 0; crate < mCrafts.Length; ++crate)
        {
            OnPut(mFirstCrate + crate, (player, box, thing) => _ = Put(player, box, thing));
        }
        await ReadGoods();
        Converse(settings.Int(0), this);
    }

    // What every skill of theirs can make. A schematic knows the thing it makes by the number of the client's own file for it.
    private async Task ReadGoods()
    {
        Dictionary<uint, (int Type, string Model, string File, string Key)> things = [];
        foreach (Row row in await Db.Query($"SELECT l.schematic_id, t.id, t.object_string, t.stf_file, t.stf_name FROM {Db.Table("draft_schematic_item_link")} l INNER JOIN {Db.Table("item_types")} t ON (t.id = l.item_type)"))
        {
            things[(uint)row.Id(0)] = (row.Int(1), row.Text(2), row.Text(3), row.Text(4));
        }
        for (int craft = 0; craft < mCrafts.Length; ++craft)
        {
            foreach (Row row in await Db.Query($"""
                SELECT s.skill_name, d.object_string, d.experience FROM {Db.Table("skills")} s INNER JOIN {Db.Table("skills_schematicsgranted")} g ON (g.skill_id = s.skill_id)
                  INNER JOIN {Db.Table("draft_schematics")} d ON (d.group_id = g.schem_group_id) WHERE d.craftEnabled = 1 AND d.experience <= {Dearest} AND s.skill_name LIKE {mCrafts[craft].Skills + "%"}
                """))
            {
                string path = row.Text(1), skill = row.Text(0);
                int name = path.LastIndexOf('/') + 1;
                if (things.TryGetValue(Number(path[..name] + "shared_" + path[name..]), out var made) && made.Key != "" && mCrafts[craft].Makes.Any(m => made.Model.StartsWith(m)) && !mNever.Any(made.Model.Contains))
                {
                    int level = skill.EndsWith("_novice") || skill.EndsWith("_01") ? 0 : skill.EndsWith("_02") || skill.EndsWith("_03") ? 1 : 2;
                    mGoods.Add(new Goods(craft, level, skill, made.Type, made.File, made.Key, row.Int(2)));
                }
            }
        }
    }

    // The client's number for a name.
    private static uint Number(string name)
    {
        uint number = uint.MaxValue;
        foreach (byte letter in Encoding.ASCII.GetBytes(name))
        {
            uint one = (letter ^ (number >> 24)) << 24;
            for (int bit = 0; bit < 8; ++bit)
            {
                one = (one & 0x80000000) != 0 ? (one << 1) ^ 0x04C11DB7 : one << 1;
            }
            number = one ^ (number << 8);
        }
        return ~number;
    }

    private async Task Load(Player player)
    {
        mContracts.Remove(player.Id);
        if (await Db.Query($"SELECT crate_id, wanted, done, credits, xp_type, experience FROM {Db.Table("character_contracts")} WHERE character_id = {player.Id}") is [Row row, ..])
        {
            mContracts[player.Id] = new Contract(row.Id(0), row.Int(1), row.Int(3), row.Text(4), row.Int(5)) { Done = row.Int(2) };
        }
    }

    private IEnumerable<Goods> Known(Player player, int craft, int level = -1) => mGoods.Where(g => g.Craft == craft && (level < 0 || g.Level == level) && player.HasSkill(g.Skill));

    private static bool HasCrate(Player player, Contract contract) => new Item(contract.Crate).Parent == player.Inventory.Id;

    //=========================
    // the talk
    //=========================

    public int Greeting(Player player, Npc npc)
    {
        mTalks.Remove(player.Id);
        if (mContracts.TryGetValue(player.Id, out Contract? contract))
        {
            if (contract.Done < contract.Wanted || !HasCrate(player, contract))
            {
                return NotYet;
            }
            if (mBusy.Add(player.Id))
            {
                _ = Pay(player, contract);
            }
            return Paid;
        }
        return player.HasSkill("crafting_artisan_novice") ? Hello : Stranger;
    }

    public bool Offers(Player player, Npc npc, int answer) => answer switch
    {
        >= Say.Crafts and < Say.Levels => Known(player, answer - Say.Crafts).Any(),
        >= Say.Levels and < Say.Take => mTalks.TryGetValue(player.Id, out var talk) && Known(player, talk.Craft, answer - Say.Levels).Any(),
        _ => true
    };

    public int Answered(Player player, Npc npc, int answer, int page)
    {
        switch (answer)
        {
            case >= Say.Crafts and < Say.Levels:
                mTalks[player.Id] = (answer - Say.Crafts, null, 0);
                return Level;
            case >= Say.Levels and < Say.Take:
                if (!mTalks.TryGetValue(player.Id, out var talk) || Known(player, talk.Craft, answer - Say.Levels).ToArray() is not { Length: > 0 } known)
                {
                    return NoJobs;
                }
                Goods goods = known[Random.Shared.Next(known.Length)];
                mTalks[player.Id] = (talk.Craft, goods, goods.Level);
                player.FillTalk(mWanted[goods.Level]);
                player.FillTalk((goods.File, goods.Key));
                return Offer;
            case Say.Take:
                if (!mTalks.Remove(player.Id, out var agreed) || agreed.What == null || mContracts.ContainsKey(player.Id) || !mBusy.Add(player.Id))
                {
                    return 0;
                }
                if (!player.HasRoomFor(1))
                {
                    mBusy.Remove(player.Id);
                    return NoRoom;
                }
                _ = Take(player, agreed.What);
                return CrateGiven;
            case Say.GiveUp when mContracts.Remove(player.Id, out Contract? left):
                Db.Execute($"DELETE FROM {Db.Table("character_contracts")} WHERE character_id = {player.Id}");
                new Item(left.Crate).Vanish();
                break;
        }
        return page;
    }

    private async Task Take(Player player, Goods goods)
    {
        try
        {
            int wanted = mWanted[goods.Level], worth = wanted * goods.Experience, credits = (int)(worth * mCredits[goods.Level]), experience = Math.Max(1, (int)(worth * Bonus));
            string type = mCrafts[goods.Craft].Experience;
            if (await player.Receive(9, mFirstCrate + mCrafts[goods.Craft].Crate, ("contents", $"@{goods.File}:{goods.Key}"), ("quantity", $"0 of {wanted}")) is not { } crate)
            {
                return;
            }
            await Db.Query($"INSERT IGNORE INTO {Db.Table("character_contracts")} (character_id, crate_id, item_type, wanted, credits, xp_type, experience) VALUES ({player.Id}, {crate.Id}, {goods.Type}, {wanted}, {credits}, {type}, {experience})");
            await Load(player);
            if (mContracts.GetValueOrDefault(player.Id)?.Crate != crate.Id)
            {
                crate.Vanish();
            }
        }
        finally
        {
            mBusy.Remove(player.Id);
        }
    }

    //=========================
    // the crate
    //=========================

    private async Task Put(Player player, Item crate, Item thing)
    {
        if (!mContracts.TryGetValue(player.Id, out Contract? contract) || contract.Crate != crate.Id || !mBusy.Add(player.Id))
        {
            return;
        }
        try
        {
            int answer = await Db.Query($"SELECT {Db.Table("sf_ContractPut")}({player.Id}, {crate.Id}, {thing.Id}, {player.Name.Split(' ')[0]})") is [Row row, ..] ? row.Int(0) : -1;
            if (answer <= 0)
            {
                player.Tell(new Message(Texts, answer switch { -2 => "already_complete", -4 => "not_crafted", -5 => "not_crafter", _ => "wrong_item" }));
                return;
            }
            thing.Vanish();
            contract.Done = answer;
            crate.Show("quantity", string.Create(CultureInfo.InvariantCulture, $"{answer} of {contract.Wanted}"));
            player.Tell(answer < contract.Wanted ? new Message(Texts, "items_remaining") { Number = contract.Wanted - answer } : new Message(Texts, "job_complete"));
        }
        finally
        {
            mBusy.Remove(player.Id);
        }
    }

    private async Task Pay(Player player, Contract contract)
    {
        try
        {
            int experience = player.ExperienceRoom(contract.ExperienceType, contract.Experience);
            if (await Db.Query($"SELECT {Db.Table("sf_ContractPay")}({player.Id}, {experience})") is not [Row row, ..] || row.Int(0) != 1)
            {
                return;
            }
            mContracts.Remove(player.Id);
            new Item(contract.Crate).Vanish();
            player.Paid(contract.Credits);
            if (experience > 0)
            {
                player.ExperienceGiven(contract.ExperienceType, experience);
            }
            player.Tell(new Message(Texts, "pay_msg") { Number = contract.Credits });
        }
        finally
        {
            mBusy.Remove(player.Id);
        }
    }
}
