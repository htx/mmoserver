using System.Numerics;

namespace Mmo.Scripting;

/// <summary>
/// A text of the client's string files, with what it leaves open: %TT, %TU and
/// %TO as given, %DI a number. Or a plain text.
/// </summary>
public sealed record Message(string File, string Key)
{
    public string Target { get; init; } = "";
    public string You { get; init; } = "";
    public string Other { get; init; } = "";
    /// <summary>%TO from a string file itself.</summary>
    public (string File, string Key) OtherKey { get; init; } = ("", "");
    /// <summary>%TT from a string file itself.</summary>
    public (string File, string Key) TargetKey { get; init; } = ("", "");
    public int Number { get; init; }

    internal Value[] Values => [File, Key, You, Target, Other, OtherKey.File, OtherKey.Key, Number, TargetKey.File, TargetKey.Key];
}

/// <summary>
/// Something in the zone, by its id. It may be gone by the next tick: asking
/// it then gives nothing, telling it does nothing.
/// </summary>
public class WorldObject(ulong id)
{
    public ulong Id { get; } = id;

    public virtual bool Exists => Zone.Call("object_exists", Id).Yes;

    /// <summary>The cell (room) it is in, or whatever else holds it; 0 in the open.</summary>
    public ulong Parent => Zone.Call("object_parent", Id).Integer;

    /// <summary>The building it is in; 0 in the open.</summary>
    public ulong Building => Parent is var cell and not 0 ? Zone.Call("object_parent", cell).Integer : 0;

    /// <summary>In its room, or in the world.</summary>
    public Vector3 Position => new((float)Zone.Call("object_place", Id, 0).Number, (float)Zone.Call("object_place", Id, 1).Number,
        (float)Zone.Call("object_place", Id, 2).Number);

    /// <summary>In the world, also when it is in a room.</summary>
    public Vector3 WorldPosition => new((float)Zone.Call("object_world", Id, 0).Number, (float)Zone.Call("object_world", Id, 1).Number,
        (float)Zone.Call("object_world", Id, 2).Number);

    /// <summary>By the positions of both: they have to be in the same room, or in none.</summary>
    public float DistanceTo(WorldObject other) => Vector3.Distance(Position, other.Position);

    public virtual void Destroy() => Zone.Call("object_destroy", Id);

    /// <summary>
    /// Puts so many things into it, a container of a script's: what somebody of that level would have with him (docs/LOOT.md). Each stands for what it is until <see cref="TakeOut"/>.
    /// </summary>
    public IReadOnlyList<WorldObject> Fill(int level, int things) =>
        [.. Zone.Call("chest_fill", Id, level, things).Text.Split(' ', StringSplitOptions.RemoveEmptyEntries).Select(id => new WorldObject(ulong.Parse(id)))];

    /// <summary>What this stands for (<see cref="Fill"/>) goes into his inventory; false: he has no room, or it is gone.</summary>
    public bool TakeOut(Player player) => Zone.Call("chest_take", Id, player.Id).Yes;

    /// <summary>What the menu of a thing that a script has put there calls its use for this player ("@file:key"); "": what it is for all.</summary>
    public void SetMenu(Player player, string text) => Zone.Call("thing_menu", Id, player.Id, text);

    /// <summary>A text of the client's string files that rises from it, for one player.</summary>
    public void FlyText(Player player, string file, string key, byte red = 255, byte green = 255, byte blue = 255, int display = 0) =>
        Zone.Call("object_fly_text", Id, player.Id, file, key, (int)red, (int)green, (int)blue, display);

    /// <summary>One of the client's effects at it, for all who see it ("clienteffect/...").</summary>
    public void ShowEffect(string effect) => Zone.Call("object_effect", Id, 0, effect);

    /// <summary>How many things of this player are in it (the tutorial's shared containers).</summary>
    public int CountOf(Player player) => Zone.Call("container_count", Id, player.Id).Int;

    public override bool Equals(object? other) => other is WorldObject same && same.Id == Id;
    public override int GetHashCode() => Id.GetHashCode();
    public override string ToString() => $"{GetType().Name} {Id}";
}

public class Creature(ulong id) : WorldObject(id)
{
    /// <summary>Also when it is no more.</summary>
    public bool IsDead => Zone.Call("creature_dead", Id).Yes;
    public bool InCombat => Zone.Call("creature_combat", Id).Yes;

    /// <summary>What it looks at; 0: nothing.</summary>
    public ulong Target => Zone.Call("creature_target", Id).Integer;

    public int PointsOf(Pool pool) => Zone.Call("creature_points", Id, (int)pool).Int;

    /// <summary>What it lacks in all three of its pools, from damage or anything else.</summary>
    public int PointsLost => ((Pool[])[Pool.Health, Pool.Action, Pool.Mind]).Sum(p => Math.Max(0, Zone.Call("creature_points", Id, (int)p, true).Int - PointsOf(p)));

    /// <summary>Takes this much from each of its pools; it can die of that.</summary>
    public void Harm(int health, int action, int mind) => Zone.Call("creature_harm", Id, health, action, mind);

    /// <summary>Says a text, or "@file:key", for all around or only for one player.</summary>
    public void Say(string text, Player? to = null) => Zone.Call("creature_say", Id, to?.Id ?? 0, text, false);
    public void Shout(string text, Player? to = null) => Zone.Call("creature_say", Id, to?.Id ?? 0, text, true);
    public void Say(Message text, Player? to = null) => Zone.Call("creature_say_message", [Id, to?.Id ?? 0, .. text.Values]);

    /// <summary>An animation by the client's name for it ("applause_polite").</summary>
    public void Animate(string animation, Player? to = null) => Zone.Call("creature_animate", Id, to?.Id ?? 0, animation);

    /// <summary>One of the conversation animations, for one player; and somebody to look at.</summary>
    public void Gesture(int animation, Player to, WorldObject? at = null) => Zone.Call("creature_gesture", Id, to.Id, animation, at?.Id ?? 0);

    /// <summary>One of the client's effects at it, for one player ("clienteffect/...").</summary>
    public void Effect(string effect, Player to) => Zone.Call("creature_effect", Id, to.Id, effect);

    public void Kill() => Zone.Call("creature_kill", Id);

    /// <summary>Fights somebody, and with it those of its kind around.</summary>
    public void Attack(Creature target) => Zone.Call("creature_fight", Id, target.Id);
    public void MakeAttackable(Player by) => Zone.Call("creature_attackable", Id, by.Id);
}

public enum WaypointColor
{
    Blue = 1,
    Green = 2,
    Orange = 3,
    Yellow = 4,
    Purple = 5,
    White = 6
}

public enum Species
{
    Human = 0,
    Rodian = 1,
    Trandoshan = 2,
    MonCalamari = 3,
    Wookiee = 4,
    Bothan = 5,
    Twilek = 6,
    Zabrak = 7,
    Ithorian = 33,
    Sullustan = 49
}

/// <summary>How somebody with a voucher pays for a ticket.</summary>
public enum TicketFor
{
    Nothing,
    Voucher,
    Credits
}

/// <summary>What a player performs: a dance or a song, by its name.</summary>
public readonly record struct Performance(bool Music, string Name);

public sealed class Player(ulong id) : Creature(id)
{
    public string Name => Zone.Call("player_name", Id).Text;

    /// <summary>False from the moment the connection is lost; the character stays a minute.</summary>
    public bool IsConnected => Zone.Call("player_connected", Id).Yes;

    /// <summary>Connected, and its client shows the world.</summary>
    public bool IsReady => Zone.Call("player_ready", Id).Yes;

    /// <summary>A system message: a text, or "@file:key".</summary>
    public void Tell(string text) => Zone.Call("player_tell", Id, text);
    public void Tell(Message text) => Zone.Call("player_tell_message", [Id, .. text.Values]);

    /// <summary>One of the client's sounds, by its number.</summary>
    public void Play(int sound) => Zone.Call("player_sound", Id, sound);

    /// <summary>One of the client's sounds or pieces of music by its name ("sound/...").</summary>
    public void Play(string sound) => Zone.Call("player_music", Id, sound);

    /// <summary>The commands of its skills and those it has learned: "startdance+basic".</summary>
    public string[] Commands => Zone.Call("player_commands", Id).Text.Split('\n', StringSplitOptions.RemoveEmptyEntries);

    /// <summary>Teaches a command for good; false if it knows it, or there is none.</summary>
    public bool Learn(string command) => Zone.Call("player_learn", Id, command).Yes;

    /// <summary>Teaches one of the draft schematics that no skill brings (table learnable_schematics,
    /// "clothing/clothing_belt_field_05_quest") for good or for its number of uses, whatever skills the player has;
    /// false if it has it already, or there is none.</summary>
    public bool LearnSchematic(string draft) => Zone.Call("player_learn_schematic", Id, draft).Yes;

    /// <summary>How often it can still use one it has learned: 0 if it hasn't got it, -1 without a limit.</summary>
    public int SchematicUses(string draft) => Zone.Call("player_schematic_uses", Id, draft).Int;

    public int SkillMod(string name) => Zone.Call("player_skill_mod", Id, name).Int;
    /// <summary>Whether the player has learned a skill ("pilot_imperial_navy_novice").</summary>
    public bool HasSkill(string name) => Zone.Call("player_has_skill", Id, name).Yes;
    /// <summary>Teaches a skill for nothing; false if the player has it, or lacks what it needs.</summary>
    /// <param name="paid">For the experience that the skill costs; the script sees to it that there is so much.</param>
    public bool Teach(string skill, bool paid = false) => Zone.Call("player_teach", Id, skill, paid).Yes;

    /// <summary>Takes all skills away whose names begin so; how many they were.</summary>
    public int DropSkills(string beginning) => Zone.Call("player_drop_skills", Id, beginning).Int;
    public int SkillPointsLeft => Zone.Call("player_skill_points", Id).Int;

    /// <summary>The skill points he has in skills whose names begin with one of these.</summary>
    public int SkillPointsIn(params string[] beginnings) => Zone.Call("player_points_in", Id, string.Join(' ', beginnings), "").Int;

    /// <summary>How many of the skills whose names begin so he has that end so.</summary>
    public int SkillsIn(string beginning, string end) => Zone.Call("player_points_in", Id, beginning, end).Int;

    public Performance? Performing => Zone.Call("player_performing", Id).Text is { Length: > 0 } what
        ? new Performance(what.StartsWith("music:"), what[(what.IndexOf(':') + 1)..])
        : null;

    /// <summary>
    /// He pays so much, out of his cash and the rest out of his bank; false, and nothing happens, if he hasn't so much. It is saved when this comes back.
    /// </summary>
    public async Task<bool> Charge(int credits)
    {
        if (await Db.Query($"SELECT {Db.Table("sf_PlayerCharge")}({Id}, {credits}, {Cash})") is not [Row row, ..] || row.Int(0) < 0)
        {
            return false;
        }
        Zone.Call("player_pay", Id, -row.Int(0), true);
        if (row.Int(0) < credits)
        {
            Zone.Call("player_bank_changed", Id);
        }
        return true;
    }

    /// <summary>
    /// Things out of his inventory, or a bag in it, for a new one (type 0: for none) and for credits: all of it or nothing. False: one of them isn't with him, or he can't carry the credits.
    /// </summary>
    public async Task<bool> Exchange(IReadOnlyCollection<Item> things, int family, int type, int credits = 0)
    {
        if (await Db.Query($"SELECT {Db.Table("sf_Exchange")}({Id}, {"[" + string.Join(',', things.Select(t => t.Id)) + "]"}, {family}, {type}, {credits})") is not [Row row, ..] || row.Number(0) < 0)
        {
            return false;
        }
        foreach (Item thing in things)
        {
            thing.Vanish();
        }
        if (row.Id(0) > 1)
        {
            Zone.Call("player_item_ready", Id, row.Id(0));
        }
        if (credits != 0)
        {
            Paid(credits);
        }
        return true;
    }

    /// <summary>So much into his bank; what doesn't fit in there is kept for him.</summary>
    public async Task PayIntoBank(int credits)
    {
        await Db.Query($"SELECT {Db.Table("sf_TradePay")}({Id}, {credits})");
        Zone.Call("player_bank_changed", Id);
    }

    /// <summary>The credits in the inventory.</summary>
    public int Cash => Zone.Call("player_cash", Id).Int;

    /// <summary>Credits into the inventory (less than 0: out of it); false if that cannot be.</summary>
    public bool Pay(int credits) => Zone.Call("player_pay", Id, credits).Yes;

    /// <summary>So many credits that the database has given him already: the zone and his client follow.</summary>
    public void Paid(int credits) => Zone.Call("player_pay", Id, credits, true);

    /// <summary>Brings a dead player back where he lies, with this part of his health, action and mind; false if he isn't dead.</summary>
    public bool Revive(double part) => Zone.Call("player_revive", Id, part).Yes;

    /// <summary>
    /// What the text of the NPC the player is speaking to leaves open: %TT, %TU and %TO of a page
    /// of <see cref="IConversation"/>. It stays until something else is filled in, or the talk ends.
    /// </summary>
    public void FillTalk(string target = "", string you = "", string other = "") => Zone.Call("conversation_fill", Id, target, you, other);

    /// <summary>The same for %TO, from a string file of the client's.</summary>
    public void FillTalk((string File, string Key) other) => Zone.Call("conversation_fill", Id, "", "", "", other.File, other.Key);

    /// <summary>The number a page has for %DI: credits.</summary>
    public void FillTalk(int number) => Zone.Call("conversation_number", Id, number);

    public Ships Ships => new(this);

    public bool IsFemale => Zone.Call("player_female", Id).Yes;

    public Species Species => (Species)Zone.Call("player_race", Id).Int;

    /// <summary>Experience of a type ("combat_general"), as far as the player's limit for it allows.</summary>
    public int Experience(string type) => Zone.Call("player_experience_points", Id, type).Int;
    /// <summary>So much more or less of it, silently: up to what he can have, and not to under that.</summary>
    public void ChangeExperience(string type, int by, int least = 0) => Zone.Call("player_experience_change", Id, type, by, least);
    /// <summary>How much of so much he has room for.</summary>
    public int ExperienceRoom(string type, int amount) => Zone.Call("player_experience_room", Id, type, amount).Int;
    public void AddExperience(string type, int amount) => Zone.Call("player_experience", Id, type, amount);

    /// <summary>The standing with a faction ("jabba"), 0 if there is none.</summary>
    public int Standing(string faction) => Zone.Call("player_standing", Id, faction).Int;
    public void AddStanding(string faction, int points) => Zone.Call("player_standing_add", Id, faction, points);

    /// <summary>The side the player has joined, "rebel" or "imperial", or "neutral" (docs/FACTIONS.md).</summary>
    public string Side => Zone.Call("player_side", Id).Text;

    /// <summary>A member of a side who takes no part: neither side minds.</summary>
    /// <summary>He and that one can attack each other for so long, and nobody else has part in it; TimeSpan.Zero: no more.</summary>
    public void Feud(Player other, TimeSpan time) => Zone.Call("players_feud", Id, other.Id, (int)time.TotalSeconds);

    /// <summary>What he has called goes back where it came from. False: there was nothing.</summary>
    public bool SendCompanionsAway() => Zone.Call("player_companions_away", Id).Yes;

    public bool OnLeave => Zone.Call("player_on_leave", Id).Yes;

    /// <summary>For good on this side ("rebel", "imperial") and of its Special Forces, whatever he was before; as a member of a council he can't leave it.</summary>
    public void Bind(string side) => Zone.Call("player_bind", Id, side);

    /// <summary>A badge by its name in the client's texts; false if the player has it, or there is none.</summary>
    public bool GiveBadge(string badge) => Zone.Call("player_badge", Id, badge).Yes;
    public bool HasBadge(string badge) => Zone.Call("player_has_badge", Id, badge).Yes;

    /// <summary>
    /// A waypoint in the datapad, for this planet or another one. The name is also
    /// what it is taken away by; those of that name are replaced, unless this is <paramref name="another"/> one.
    /// </summary>
    public void AddWaypoint(string name, Vector3 place, string planet = "", WaypointColor color = WaypointColor.Blue, bool another = false) =>
        Zone.Call("player_waypoint", Id, name, planet, place.X, place.Y, place.Z, (int)color, another);
    public void RemoveWaypoint(string name) => Zone.Call("player_waypoint_remove", Id, name);

    /// <summary>One of the client's effects somewhere in the world, for this player ("clienteffect/...").</summary>
    public void EffectAt(string effect, Vector3 place) => Zone.Call("player_effect_at", Id, effect, place.X, place.Y, place.Z);

    /// <summary>The players of the group who are on this planet; without a group the player alone.</summary>
    public IReadOnlyList<Player> Group => Zone.Call("player_group", Id).Text.Split(' ', StringSplitOptions.RemoveEmptyEntries) is { Length: > 0 } members
        ? [.. members.Select(id => new Player(ulong.Parse(id)))] : [this];

    /// <summary>Whether the client lets the player into a room. All are open to begin with.</summary>
    public void OpenRoom(ulong cell, bool open) => Zone.Call("player_room_open", Id, cell, open);

    /// <summary>An entry in the menu of every ticket droid, for this player (<see cref="Npc.OwnMenu"/>); "" takes it away.</summary>
    public void AskTicketDroids(string text) => Zone.Call("ticket_entry", Id, text);

    public WorldObject Inventory => new(Id + 1);

    /// <summary>
    /// A new item into the inventory; null if the database refused. It is there with the
    /// next ticks.
    /// </summary>
    public async Task<Item?> Receive(int family, int type, params (string Attribute, string Value)[] with)
    {
        if (await Db.Query($"SELECT {Db.Table("sf_DefaultItemCreate")}({family}, {type}, {Inventory.Id}, 0, 99, 0, 0, 0, '')") is not [Row row, ..] || row.Id(0) == 0)
        {
            return null;
        }
        // what it has of its own instead of its kind's
        foreach ((string attribute, string value) in with)
        {
            await Db.Query($"UPDATE {Db.Table("item_attributes")} v INNER JOIN {Db.Table("attributes")} a ON (a.id = v.attribute_id) SET v.value = {value} WHERE v.item_id = {row.Id(0)} AND a.name = {attribute}");
        }
        Zone.Call("player_item_ready", Id, row.Id(0));
        return new Item(row.Id(0));
    }

    /// <summary>A container of a resource that the database has put into his inventory: the zone and his client hear of it.</summary>
    public void ResourceReady(ulong container) => Zone.Call("player_item_ready", Id, container, true);

    public bool HasRoomFor(int items) => Zone.Call("player_room", Id, items).Yes;

    /// <summary>Whether an item of this family and type is in the inventory.</summary>
    public bool Has(int family, int type) => Zone.Call("player_has", Id, family, type).Yes;

    /// <summary>The kind of building he is in: "cantina", "theater", "hospital", whoever owns it; "" for all others and the open.</summary>
    public string Place => Zone.Call("player_place", Id).Text;

    /// <summary>The player whom he listens to, or whom he watches; 0: nobody.</summary>
    public ulong Attends(bool music) => Zone.Call("player_attends", Id, music).Integer;

    /// <summary>Who performs together with him, without himself.</summary>
    public IReadOnlyList<Player> Band => [.. Zone.Call("player_band", Id).Text.Split(' ', StringSplitOptions.RemoveEmptyEntries).Select(id => new Player(ulong.Parse(id, System.Globalization.CultureInfo.InvariantCulture)))];

    /// <summary>One of the server's windows is open.</summary>
    public bool HasWindow => Zone.Call("player_has_window", Id).Yes;

    /// <summary>The newcomer's droid of a name, in his datapad; false: there is no room.</summary>
    public bool GiveHelper(string name) => Zone.Call("helper_give", Id, name).Yes;
    public void TakeHelper() => Zone.Call("helper_take", Id);

    /// <summary>It comes to him by itself; false if it can't just now.</summary>
    public bool CallHelper() => Zone.Call("helper_come", Id).Yes;

    /// <summary>It, if it is out.</summary>
    public Npc? Helper => Zone.Call("helper_body", Id).Integer is var droid and not 0 ? new Npc(droid) : null;

    /// <summary>A rented vehicle for this paper, called at once; he keeps the paper, and is told why, where none can be called.</summary>
    public void Rent(Item paper) => Zone.Call("vehicle_rent", Id, paper.Id);

    /// <summary>His answer to the event ticket_voucher.</summary>
    public void BuyTicket(TicketFor what) => Zone.Call("ticket_answer", Id, (int)what);

    /// <summary>One of this type is on him: worn, or in his hand.</summary>
    public bool Wears(int type) => Zone.Call("player_wears", Id, type).Yes;

    /// <summary>A new item into the inventory, by the item tables' family and type.</summary>
    public void Give(int family, int type) => Zone.Call("player_give", Id, family, type);

    public void Move(ulong cell, Vector3 to) => Zone.Call("player_move", Id, cell, to.X, to.Y, to.Z);

    /// <summary>To a place on another planet, with what he has on him. If nobody runs that zone he stays, and the event "player_stays" tells it.</summary>
    public void Send(uint planet, Place to) => Zone.Call("player_send", Id, planet, to.Cell, to.Position.X, to.Position.Y, to.Position.Z, to.Facing);

    /// <summary>On a mount or a vehicle.</summary>
    public bool IsMounted => Zone.Call("player_mounted", Id).Yes;
    public bool IsIncapacitated => Zone.Call("player_incapacitated", Id).Yes;

    /// <summary>All of the Force he can have; false: he has it already, or none at all.</summary>
    public bool FillForce() => Zone.Call("player_force_fill", Id).Yes;

    /// <summary>Costs him so much of the Force; false, and he is told, if he hasn't got it.</summary>
    public bool PayForce(int points) => Zone.Call("player_force_pay", Id, points).Yes;

    public bool IsKneeling => Zone.Call("player_kneeling", Id).Yes;

    /// <summary>A mail from the game itself: both are texts of the client's.</summary>
    public void Mail(Message subject, Message text) => Zone.Call("player_mail", [Id, $"@{subject.File}:{subject.Key}", .. text.Values]);

    /// <summary>In a town of the planet's own, not the players', or as near to one as this.</summary>
    public bool IsInTown(float near = 0) => Zone.Call("player_in_town", Id, near).Yes;

    /// <summary>The number of the group, the same for its members on other planets; 0: none.</summary>
    public ulong GroupId => Zone.Call("player_group_id", Id).Integer;

    /// <summary>
    /// For a while more of a stat ("attr_health") or a skill mod ("ranged_defense"), with one of the client's icons. False if he has a buff of
    /// this family, which stays where <paramref name="refused"/>, or is as strong or stronger. A doctor's are "medic.attr_health" and so on.
    /// </summary>
    public bool Buff(string family, string what, int amount, TimeSpan time, string icon = "", bool refused = true) =>
        Zone.Call("player_buff", Id, family, what, amount, time.TotalSeconds, icon, refused).Yes;
    public bool HasBuff(string family) => Zone.Call("player_has_buff", Id, family).Yes;

    /// <summary>Fills his stomach by so much, of 100; false if that doesn't fit any more.</summary>
    public bool Eat(double food) => Zone.Call("player_eat", Id, food).Yes;
    public void Heal(int health, int action, int mind) => Zone.Call("player_heal", Id, health, action, mind);

    /// <summary>
    /// Takes so much of a kind of resource ("organic", "water": a category or one under it, resource_categories.typename) out of his inventory; false if no container there has it.
    /// </summary>
    public async Task<bool> TakeResource(string category, int amount)
    {
        foreach (Row row in await Db.Query($"""
            WITH RECURSIVE under (id) AS (SELECT id FROM {Db.Table("resource_categories")} WHERE typename = {category}
              UNION SELECT c.id FROM {Db.Table("resource_categories")} c INNER JOIN under u ON (c.parent_id = u.id))
            SELECT k.id FROM {Db.Table("resource_containers")} k INNER JOIN {Db.Table("resources")} r ON (r.id = k.resource_id) INNER JOIN {Db.Table("resource_template")} t ON (t.id = r.type_id)
             WHERE k.parent_id = {Inventory.Id} AND k.amount >= {amount} AND t.category_id IN (SELECT id FROM under) ORDER BY k.amount LIMIT 5
            """))
        {
            if (Zone.Call("resource_take", Id, row.Id(0), amount).Yes)
            {
                return true;
            }
        }
        return false;
    }

    /// <summary>What he would type into the client's console: "/ui action questJournal".</summary>
    public void Console(string command) => Zone.Call("player_console", Id, command);

    /// <summary>Experience that the database has taken from him already (sf_ForceConvert): the zone and his client follow.</summary>
    public void ExperienceTaken(int type, int amount) => Zone.Call("player_experience_take", Id, type, amount);
    public void ExperienceGiven(string type, int amount) => Zone.Call("player_experience", Id, type, amount, true);

    /// <summary>Shows or hides a part of the client's screen ("radar", "all").</summary>
    public void Hud(string element, bool shown = true) => Zone.Call("player_hud", Id, element, shown);
    public void OpenHolocron() => Zone.Call("player_holocron", Id);

    /// <summary>Asks the client to report an action once (event client_report).</summary>
    public void AskFor(string report) => Zone.Call("player_ask_report", Id, report);
}

public sealed class Npc(ulong id) : Creature(id)
{
    /// <summary>
    /// A melon for the corpse: a new item of this type into what the NPC carries. It is there with
    /// the next ticks. With <see cref="Script.OnTake"/> a script gives the looter the thing itself.
    /// </summary>
    public Item Carry(int itemType, Player? owner = null) => new(Zone.Call("npc_carry", Id, itemType, owner?.Id ?? 0).Integer);

    /// <summary>
    /// The sign the client shows over people with a quest. All players see the same. NPCs of the
    /// database have it with the attribute quest_sign (docs/QUESTS.md).
    /// </summary>
    public bool HasQuest
    {
        get => Zone.Call("npc_has_quest", Id).Yes;
        set => Zone.Call("npc_set_quest", Id, value);
    }

    /// <summary>
    /// Calm: it fights nobody, can't be attacked and can be spoken to (<see cref="Place.Calm"/>). In the
    /// middle of a fight it gives up: the fight is over for all, it stands, and what was done to it doesn't go on.
    /// </summary>
    public void BeCalm(bool calm = true) => Zone.Call("npc_calm", Id, calm);

    /// <summary>Walks there by itself, round walls and through doors; the event npc_arrived comes when it is there.
    /// Metres a second: 1.5 is a walk, 5 a run.</summary>
    public void WalkTo(Place place, double speed = 1.5) =>
        Zone.Call("npc_walk", Id, place.Cell, place.Position.X, place.Position.Y, place.Position.Z, speed);

    /// <summary>
    /// He buys what junk dealers of a kind do (junk_items.buyer): whether the player has any of it; with <paramref name="opens"/> the window in which
    /// he sells it, one after the other or all of it.
    /// </summary>
    public bool Buys(Player player, string kind, bool opens = false) => Zone.Call("npc_buys", Id, player.Id, kind, opens).Yes;

    /// <summary>What <see cref="SetMenu"/> adds has this number in the event object_used (menu_id).</summary>
    public const int OwnMenu = 77;

    /// <summary>An entry at the end of its menu, "@file:key"; "" takes it away.</summary>
    public void SetMenu(string text) => Zone.Call("object_entry", Id, text);

    /// <summary>Gives it so much of each of its three pools back.</summary>
    public void Mend(int points) => Zone.Call("npc_mend", Id, points);

    /// <summary>What doesn't move (a crystal, a generator) can be shot at from now on; by itself it can't.</summary>
    public void CanBeHit(bool can = true) => Zone.Call("npc_can_be_hit", Id, can);

    /// <summary>Turns to somebody.</summary>
    public void Face(WorldObject other) => Zone.Call("npc_face", Id, other.Id);

    /// <summary>
    /// Follows a player from here on, a few metres behind on the way the player walks (docs/SCRIPTING.md,
    /// "Followers"). The event follower_arrived comes when it is near <paramref name="until"/>, or in it
    /// if that is a building. Several who follow the same player walk at different distances <paramref name="behind"/> him (metres, 0: 3.5).
    /// False if one of them is gone.
    /// </summary>
    public bool Follow(Player player, WorldObject? until = null, double behind = 0) => Zone.Call("npc_follow", Id, player.Id, until?.Id ?? 0, behind).Yes;

    /// <summary>Waits here until <see cref="ComeAlong"/>.</summary>
    public void Stay() => Zone.Call("npc_stay", Id, true);
    public void ComeAlong() => Zone.Call("npc_stay", Id, false);

    /// <summary>Follows nobody any more.</summary>
    public void PartWays() => Zone.Call("npc_follow_no_more", Id);

    /// <summary>Whom it follows, or null.</summary>
    public Player? Leader => Zone.Call("npc_leader", Id).Integer is var player and not 0 ? new Player(player) : null;
}

public sealed class Item(ulong id) : WorldObject(id)
{
    public int Type => Zone.Call("item_type", Id).Int;

    /// <summary>Its menu has several entries of the script's (Script.OnUse): which one is being used, from 0.</summary>
    public static int Entry => Zone.Call("item_menu_entry").Int;

    /// <summary>Takes it out of the inventory it is in, for good.</summary>
    public void Use() => Zone.Call("item_remove", Id);

    /// <summary>One of its attributes ("counter_uses_remaining"), "" if it has none of that name.</summary>
    public string Value(string attribute) => Zone.Call("item_value", Id, attribute).Text;

    /// <summary>Changes two attributes it has, both or none; the task ends when they are saved.</summary>
    public async Task SetValues((string Attribute, string Value) one, (string Attribute, string Value) other)
    {
        await Db.Query($"""
            UPDATE {Db.Table("item_attributes")} v INNER JOIN {Db.Table("attributes")} a ON (a.id = v.attribute_id)
               SET v.value = IF(a.name = {one.Attribute}, {one.Value}, {other.Value}) WHERE v.item_id = {Id} AND a.name IN ({one.Attribute}, {other.Attribute})
            """);
        Zone.Call("item_set_value", Id, one.Attribute, one.Value);
        Zone.Call("item_set_value", Id, other.Attribute, other.Value);
    }

    /// <summary>One of its attributes as the database has it by now (a function of its own has written it); a new one is for everybody to see.</summary>
    public void Show(string attribute, string value) => Zone.Call("item_set_value", Id, attribute, value, true);

    /// <summary>The same wherever it is: a bank, a house, another planet.</summary>
    public void Vanish() => Zone.Call("item_vanish", Id);
}

/// <summary>A building that a script has put up (<see cref="Script.Build"/>).</summary>
public sealed class Building(ulong id) : WorldObject(id)
{
    /// <summary>The id of a room by its number in the client's layout of the building, from 1.</summary>
    public ulong Room(int number) => Id + (ulong)number;
}

/// <summary>Where and how an NPC appears.</summary>
public sealed record Place(ulong Cell, Vector3 Position)
{
    /// <summary>Which way it looks, in radians.</summary>
    public float Facing { get; init; }

    /// <summary>In a chair there.</summary>
    public bool Seated { get; init; }

    /// <summary>It fights nobody, nobody can attack it, and it can be spoken to.</summary>
    public bool Calm { get; init; }

    /// <summary>A name of its own, instead of its kind's.</summary>
    public string Name { get; init; } = "";

    /// <summary>Only this player sees it, and it goes with them.</summary>
    public Player? For { get; init; }
}
