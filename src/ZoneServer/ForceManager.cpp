/*
---------------------------------------------------------------------------------------
This source file is part of SWG:ANH (Star Wars Galaxies - A New Hope - Server Emulator)

For more information, visit http://www.swganh.com

Copyright (c) 2006 - 2026 The SWG:ANH Team
---------------------------------------------------------------------------------------
Use of this source code is governed by the GPL v3 license that can be found
in the COPYING file or at http://www.gnu.org/licenses/gpl-3.0.html
---------------------------------------------------------------------------------------
*/

#include "ForceManager.h"

#include <algorithm>
#include <sstream>

#include "AttackableCreature.h"
#include "Buff.h"
#include "CombatManager.h"
#include "CreatureEnums.h"
#include "EquipManager.h"
#include "Followers.h"
#include "Ham.h"
#include "Item.h"
#include "LastingManager.h"
#include "MedicManager.h"
#include "NPCObject.h"
#include "ObjectControllerCommandMap.h"
#include "PetManager.h"
#include "PetObject.h"
#include "PlayerObject.h"
#include "ScriptFunctions.h"
#include "Sight.h"
#include "SkillManager.h"
#include "SpatialIndexManager.h"
#include "StateManager.h"
#include "VisibilityManager.h"
#include "Weapon.h"
#include "WorldManager.h"

#include "Common/ForceRules.h"
#include "Common/OutOfBand.h"
#include "DatabaseManager/EachRow.h"
#include "MessageLib/MessageLib.h"
#include "ScriptEngine/ScriptEngine.h"
#include "Utils/clock.h"
#include "Utils/logger.h"
#include "Utils/rand.h"

using ::common::OutOfBand;

ForceManager* ForceManager::mSingleton = nullptr;

namespace
{

const char* const kText = "jedi_spam";
const char* const kExhausted = "force.exhausted";		// the half hour after Regain Consciousness

uint64 clockNow()
{
    return Anh_Utils::Clock::getSingleton()->getLocalTime();
}

int32 between(int32 low, int32 high)
{
    return low + static_cast<int32>(gRandom->getRand() % static_cast<uint32>(std::max(high - low, 0) + 1));
}

double die()
{
    return (gRandom->getRand() % 10000) / 10000.0;
}

void tell(PlayerObject* player, const char* key)
{
    gMessageLib->SendSystemMessage(OutOfBand(kText, key), player);
}

uint8 barOf(char pool)
{
    return pool == 'H' ? HamBar_Health : pool == 'A' ? HamBar_Action : HamBar_Mind;
}

const char* poolName(char pool)
{
    return pool == 'H' ? "health" : pool == 'A' ? "action" : "mind";
}

uint32 crcOf(const std::string& text)
{
    return text.empty() ? 0 : BString(text.c_str()).getCrc();
}

template<typename Take>
void words(const std::string& text, char between, Take take)
{
    std::istringstream all(text);
    for (std::string word; std::getline(all, word, between);)
    {
        if (!word.empty())
        {
            take(word);
        }
    }
}

// How he stands or kneels: the client has a way of its own for whoever meditates.
void showMood(CreatureObject* creature, const char* mood)
{
    creature->setAnimationMood(mood);
    gMessageLib->sendMoodString(creature, BString(mood));
}

bool isJedi(PlayerObject* player)
{
    return player && player->getSkillModValue(SMod_jedi_force_power_max) > 0;
}

// The nine by the names of the client's texts, "strength_wounds".
const char* const kStatNames[] = { "health", "strength", "constitution", "action", "quickness", "stamina", "mind", "focus", "willpower" };

} // namespace

//=============================================================================

ForceManager::ForceManager(Database* database)
    : mDatabase(database)
{
    eachRow(database, std::string("SELECT command, kind, target, shape, reach, width, accuracy, low, high, pools, effects, seconds, gives, family, strength, icon, animation, effect, delay FROM ")
            + database->galaxy() + ".force_powers", [this](sql::ResultSet& row)
    {
        ForcePower power;
        const auto text = [&row](int column) { return std::string(row.getString(column).c_str()); };
        power.command = text(1);
        std::transform(power.command.begin(), power.command.end(), power.command.begin(), ::tolower);
        power.kind = text(2);
        power.target = text(3);
        power.shape = text(4);
        power.reach = static_cast<float>(row.getDouble(5));
        power.width = static_cast<float>(row.getDouble(6));
        power.accuracy = text(7);
        power.low = row.getInt(8);
        power.high = std::max(row.getInt(9), power.low);
        power.pools = text(10);
        words(text(11), ' ', [&power](const std::string& word)
        {
            std::vector<std::string> parts;
            words(word, ':', [&parts](const std::string& part) { parts.push_back(part); });
            if (parts.size() == 3)
            {
                power.effects.push_back({ parts[0], atoi(parts[1].c_str()), static_cast<float>(atof(parts[2].c_str())) });
            }
        });
        power.seconds = row.getUInt(12);
        words(text(13), ' ', [&power](const std::string& word)
        {
            const size_t is = word.find('=');
            if (is != std::string::npos)
            {
                power.gives[word.substr(0, is)] = atoi(word.c_str() + is + 1);
            }
        });
        power.family = text(14);
        power.strength = row.getInt(15);
        power.icon = crcOf(text(16));
        power.animation = text(17);
        power.effect = text(18);
        power.delay = row.getUInt(19);
        mPowers[power.command] = power;
    });
    LOG(INFO) << "Loaded " << mPowers.size() << " powers of the Force";
    gWorldManager->getPlayerScheduler()->addTask(fastdelegate::MakeDelegate(this, &ForceManager::_process), 7, 1000, NULL);
}

void ForceManager::Init(Database* database)
{
    if (!mSingleton)
    {
        mSingleton = new ForceManager(database);
    }
}

//=============================================================================
// the pool
//=============================================================================

void ForceManager::refresh(PlayerObject* player)
{
    // What the client goes by: without it "/forceThrow1" is no command for it (skills_jedi_states).
    uint32 state = 0;
    for (Skill* skill : *player->getSkills())
    {
        const std::string name = skill->mName.getAnsi();
        // 4 for the light council, 8 for the dark one: what their skills ask for (client, skills)
        state = std::max<uint32>(state, name.rfind("force_rank_light", 0) == 0 ? 4 : name.rfind("force_rank_dark", 0) == 0 ? 8 : name == "force_title_jedi_rank_02" ? 2
            : name.rfind("force_", 0) == 0 ? 1 : 0);
    }
    if (player->getJediState() != state)
    {
        player->setJediState(state);
        mDatabase->executeSqlAsync(NULL, NULL, "UPDATE %s.characters SET jedistate=%u WHERE id=%" PRIu64 "", mDatabase->galaxy(), state, player->getId());
        if (player->isConnected())
        {
            gMessageLib->sendUpdateJediState(player);
        }
    }

    gVisibilityManager->arrives(player);

    Ham* ham = player->getHam();
    const int32 most = std::max(player->getSkillModValue(SMod_jedi_force_power_max), 0);
    if (ham->getMaxForce() == most && ham->getCurrentForce() <= most)
    {
        return;
    }
    ham->setMaxForce(most);
    ham->setCurrentForce(std::min(ham->getCurrentForce(), most));
    if (player->isConnected())
    {
        gMessageLib->sendUpdateMaxForce(player);
        gMessageLib->sendUpdateCurrentForce(player);
    }
    ham->checkForRegen();
}

int32 ForceManager::regained(PlayerObject* player)
{
    Self& self = mSelves[player->getId()];
    ::common::ForceFlow flow;
    flow.skill = player->getSkillModValue(SMod_jedi_force_power_regen);
    EquipManager* worn = player->getEquipManager();
    Weapon* held = dynamic_cast<Weapon*>(worn->getEquippedObject(CreatureEquipSlot_Hold_Left));
    if (held && held->getGroup() == WeaponGroup_Saber)
    {
        Item* robe = dynamic_cast<Item*>(worn->getEquippedObject(CreatureEquipSlot_Chest1));
        flow.robe = robe && robe->hasAttribute("jedi_robe_regen") ? static_cast<int32>(robe->getAttribute<float>("jedi_robe_regen")) : 0;
    }
    flow.meditates = self.meditates;
    flow.exhausted = player->getBuffAmount("force_exhausted") > 0;
    flow.down = player->isDead() || player->isIncapacitated();
    return ::common::ForceRegained(self.carry, ::common::ForceRegenRate(flow), 1.0);
}

bool ForceManager::pay(PlayerObject* jedi, int32 cost)
{
    if (cost > jedi->getHam()->getCurrentForce())
    {
        tell(jedi, "no_force_power");
        return false;
    }
    if (cost > 0)
    {
        jedi->getHam()->updateCurrentForce(-cost);
        jedi->getHam()->checkForRegen();
    }
    return true;
}

bool ForceManager::payMove(PlayerObject* jedi, int32 cost)
{
    if (CombatManager::wearsArmor(jedi))
    {
        tell(jedi, "not_with_armor");
        return false;
    }
    return pay(jedi, cost);
}

bool ForceManager::fill(PlayerObject* player)
{
    Ham* ham = player->getHam();
    if (ham->getCurrentForce() >= ham->getMaxForce())
    {
        return false;
    }
    ham->updateCurrentForce(ham->getMaxForce() - ham->getCurrentForce());
    return true;
}

void ForceManager::disturb(CreatureObject* creature)
{
    const auto self = mSelves.find(creature->getId());
    if (self == mSelves.end() || !self->second.meditates)
    {
        return;
    }
    self->second.meditates = false;
    showMood(creature, "neutral");
}

bool ForceManager::staysUp(CreatureObject* creature)
{
    return creature && creature->getBuffAmount("avoid_incapacitation") > 0;
}

bool ForceManager::isGroggy(const PlayerObject* player) const
{
    const auto self = mSelves.find(player->getId());
    return self != mSelves.end() && self->second.groggy > clockNow();
}

void ForceManager::leaves(uint64 playerId)
{
    mSelves.erase(playerId);
    mChokes.erase(std::remove_if(mChokes.begin(), mChokes.end(), [playerId](const Choke& choke) { return choke.target == playerId || choke.attacker == playerId; }), mChokes.end());
}

// "Force Armor 1 Force Cost = 0.5 x damage absorbed": what has gone through says how much that was.
void ForceManager::wasHit(PlayerObject* player, int32 damage)
{
    disturb(player);
    const int32 part = player->getBuffAmount("force_armor");
    if (part <= 0 || part >= 100 || damage <= 0)
    {
        return;
    }
    const int32 cost = static_cast<int32>(static_cast<int64>(damage) * part / (100 - part) * player->getBuffAmount("force_armor_cost") / 100);
    gMessageLib->sendPlayClientEffectObjectMessage("clienteffect/pl_force_armor_hit.cef", "", player);
    if (cost >= player->getHam()->getCurrentForce())
    {
        player->getHam()->updateCurrentForce(-player->getHam()->getCurrentForce());
        _endBuffsOf(player, "force.armor");
        return;
    }
    player->getHam()->updateCurrentForce(-cost);
}

void ForceManager::_endBuffsOf(PlayerObject* player, const std::string& family)
{
    player->endBuffsOf(family);
}

//=============================================================================
// the powers
//=============================================================================

// What a rank in one of the councils gives: "increases the strength of any offensive Force attack", "of any healing or enhancement effects", "the efficiency of any Force
// ability" (client; docs/JEDI.md, "What the ranks do"). Gives what it costs him.
int32 ForceManager::_ranked(PlayerObject* jedi, ForcePower& power, int32 cost) const
{
    ::common::RankMods mods;
    mods.power = std::max(jedi->getSkillModValue(SMod_force_power_light), jedi->getSkillModValue(SMod_force_power_dark));
    mods.control = std::max(jedi->getSkillModValue(SMod_force_control_light), jedi->getSkillModValue(SMod_force_control_dark));
    mods.manipulation = std::max(jedi->getSkillModValue(SMod_force_manipulation_light), jedi->getSkillModValue(SMod_force_manipulation_dark));
    if (power.kind == "attack" || power.kind == "choke" || power.kind == "weaken")
    {
        power.low = ::common::RankMore(power.low, mods.power);
        power.high = ::common::RankMore(power.high, mods.power);
    }
    else if (power.kind == "heal" || power.kind == "wounds" || power.kind == "fatigue" || power.kind == "cure")
    {
        power.low = ::common::RankMore(power.low, mods.control);
    }
    else if (power.kind == "buff")
    {
        power.seconds = static_cast<uint32>(::common::RankMore(static_cast<int32>(power.seconds), mods.control));
    }
    return ::common::RankCost(cost, mods.manipulation);
}

void ForceManager::use(PlayerObject* jedi, uint64 targetId, const ObjectControllerCmdProperties* command, uint64* delay)
{
    const auto found = mPowers.find(command->mCommandStr.getAnsi());
    if (found == mPowers.end())
    {
        LOG(WARNING) << "The power " << command->mCommandStr.getAnsi() << " isn't in force_powers";
        return;
    }
    ForcePower power = found->second;
    const int32 cost = _ranked(jedi, power, command->mForceCost);
    *delay = 1;									// nothing has happened, nothing to wait for
    Ham* ham = jedi->getHam();
    if (power.kind == "regain")
    {
        *delay = _regain(jedi, power) ? power.delay : 1;
        return;
    }
    if (jedi->isDead() || jedi->isIncapacitated() || isGroggy(jedi))
    {
        return;
    }
    if (CombatManager::wearsArmor(jedi))
    {
        tell(jedi, "not_with_armor");
        return;
    }
    const bool share = power.kind == "heal" || power.kind == "wounds" || power.kind == "fatigue" || power.kind == "states" || power.kind == "total";
    if (cost > ham->getCurrentForce() && !share)
    {
        tell(jedi, "no_force_power");
        return;
    }

    bool done = false;
    int32 costs = cost;
    if (power.kind == "meditate")
    {
        Self& self = mSelves[jedi->getId()];
        if (self.meditates)
        {
            tell(jedi, "already_in_meditative_state");
            return;
        }
        if (jedi->states.checkState(CreatureState_Combat))
        {
            return;
        }
        self.meditates = true;
        showMood(jedi, "meditating");
        done = true;
    }
    else
    {
        disturb(jedi);
    }

    if (power.target == "enemy" || power.target == "animal")
    {
        CreatureObject* target = dynamic_cast<CreatureObject*>(gWorldManager->getObjectById(targetId));
        const bool everybody = power.shape == "area";
        if (!everybody && (!target || (power.kind != "trick" && power.kind != "calm" && power.kind != "scare" && power.kind != "enrage" && !gCombatManager->canFight(jedi, target))))
        {
            gMessageLib->SendSystemMessage(OutOfBand("error_message", target && target->isDead() ? "target_already_dead" : "target_not_attackable"), jedi);
            return;
        }
        if (!everybody && CombatManager::betweenBodies(jedi, target) > power.reach)
        {
            gMessageLib->SendSystemMessage(OutOfBand("error_message", "target_out_of_range"), jedi);
            return;
        }
        if (!everybody && !Sight::canSee(jedi, target))
        {
            gMessageLib->SendSystemMessage(OutOfBand("cbt_spam", "los_fail"), jedi);
            return;
        }
        if (power.kind == "drain")
        {
            PlayerObject* other = dynamic_cast<PlayerObject*>(target);
            if (!isJedi(other))
            {
                gMessageLib->SendSystemMessage(OutOfBand("error_message", "target_not_attackable"), jedi);
                return;
            }
            if (!gCombatManager->beginFight(jedi, other))
            {
                return;
            }
            const int32 taken = std::min(power.low, other->getHam()->getCurrentForce());
            other->getHam()->updateCurrentForce(-taken);
            other->getHam()->checkForRegen();
            ham->updateCurrentForce(taken);
            gMessageLib->sendCombatAction(jedi, other, crcOf(power.animation));
            gMessageLib->sendCombatSpam(jedi, other, taken, "cbt_spam", "forcedrain_hit");
            done = true;
        }
        else if (power.target == "animal" || power.kind == "trick")
        {
            done = _animal(jedi, target, power);
        }
        else
        {
            if (everybody)
            {
                target = nullptr;
            }
            const std::vector<CreatureObject*> others = everybody ? _others(jedi, nullptr, power) : std::vector<CreatureObject*>();
            if (everybody && others.empty())
            {
                gMessageLib->SendSystemMessage(OutOfBand("combat_effects", "effect_not_hold"), jedi);
                return;
            }
            _attack(jedi, everybody ? others.front() : target, power, command);
            done = true;
        }
    }
    else if (power.kind == "buff")
    {
        done = _buff(jedi, power);
    }
    else if (power.kind == "channel")
    {
        // "Reduces your HAM bars by a random range between 200-300 points each and gives 200-300 Force Power."
        int32 taken[3];
        for (int32& each : taken)
        {
            each = between(power.low, power.high);
        }
        if (!ham->checkMainPools(taken[0], taken[1], taken[2]))
        {
            tell(jedi, "channel_ham_too_low");
            return;
        }
        ham->updatePropertyValue(HamBar_Health, HamProperty_CurrentHitpoints, -taken[0]);
        ham->updatePropertyValue(HamBar_Action, HamProperty_CurrentHitpoints, -taken[1]);
        ham->updatePropertyValue(HamBar_Mind, HamProperty_CurrentHitpoints, -taken[2]);
        ham->updateCurrentForce(between(power.low, power.high));
        done = true;
    }
    else if (power.target == "self" || power.target == "other")
    {
        PlayerObject* patient = power.target == "self" ? jedi : dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(targetId));
        if (power.kind == "cure" && !patient)
        {
            patient = jedi;						// "/stopbleeding" without anybody else is for himself
        }
        if (!patient || (patient == jedi && power.target == "other" && power.kind != "cure"))
        {
            gMessageLib->SendSystemMessage(OutOfBand("healing", "no_target"), jedi);
            return;
        }
        if (patient != jedi)
        {
            if (CombatManager::betweenBodies(jedi, patient) > power.reach || !Sight::canSee(jedi, patient))
            {
                gMessageLib->SendSystemMessage(OutOfBand("error_message", "target_out_of_range"), jedi);
                return;
            }
            if (!gMedicManager->mayHelp(jedi, patient))
            {
                return;
            }
        }
        if (power.kind == "transfer")
        {
            Ham* theirs = patient->getHam();
            if (!isJedi(patient) || theirs->getCurrentForce() >= theirs->getMaxForce() || ham->getCurrentForce() < power.low)
            {
                tell(jedi, ham->getCurrentForce() < power.low ? "no_force_power" : "holocron_force_max");
                return;
            }
            theirs->updateCurrentForce(power.low);
            costs = power.low;
            gMessageLib->sendCombatSpam(jedi, patient, power.low, "cbt_spam", "forcetransfer_hit");
            done = true;
        }
        else if (power.kind != "meditate")
        {
            costs = _heal(jedi, patient, power, cost);
            done = costs >= 0;
        }
        if (done && patient != jedi && !power.animation.empty())
        {
            gMessageLib->sendCombatAction(jedi, patient, crcOf(power.animation), 0, 0, CombatManager::Defense_Hit);
        }
    }
    if (!done)
    {
        return;
    }
    if (costs > 0)
    {
        ham->updateCurrentForce(-costs);
    }
    ham->checkForRegen();
    if (!power.effect.empty())
    {
        gMessageLib->sendPlayClientEffectObjectMessage(power.effect, "", jedi);
    }
    *delay = power.delay;
    // What costs nothing isn't seen ("any Jedi-related skills that consume Force power").
    if (costs > 0)
    {
        gVisibilityManager->seen(jedi, VisibilityManager::Power);
    }
    // For whoever has something to do with it.
    gScriptEngine->raiseEvent(ScriptEvent("force_used", jedi->getId(), targetId).set("power", power.command));
}

//=============================================================================
// attacks
//=============================================================================

std::vector<CreatureObject*> ForceManager::_others(PlayerObject* jedi, CreatureObject* target, const ForcePower& power)
{
    std::vector<CreatureObject*> others;
    const glm::vec3 from = jedi->getWorldPosition();
    glm::vec3 forward(0);
    if (target)
    {
        forward = target->getWorldPosition() - from;
        forward.y = 0;
        forward = glm::length(forward) > 0.001f ? glm::normalize(forward) : glm::vec3(0);
    }
    ObjectSet around;
    gSpatialIndexManager->getObjectsInRange(jedi, &around, ObjType_Creature | ObjType_NPC | ObjType_Player, power.reach, true);
    for (Object* object : around)
    {
        CreatureObject* other = dynamic_cast<CreatureObject*>(object);
        if (!other || other == target || !gCombatManager->canFight(jedi, other))
        {
            continue;
        }
        glm::vec3 offset = other->getWorldPosition() - from;
        offset.y = 0;
        if (glm::length(offset) > power.reach)
        {
            continue;
        }
        if (power.shape == "cone")
        {
            const float along = glm::dot(offset, forward);
            if (along <= 0 || glm::length(offset - forward * along) > power.width * 0.5f * along / power.reach)
            {
                continue;
            }
        }
        if (Sight::canSee(jedi, other))
        {
            others.push_back(other);
        }
    }
    return others;
}

void ForceManager::_attack(PlayerObject* jedi, CreatureObject* target, const ForcePower& power, const ObjectControllerCmdProperties* command)
{
    std::vector<CreatureObject*> targets(1, target);
    if (power.shape != "single")
    {
        const std::vector<CreatureObject*> others = _others(jedi, target, power);
        targets.insert(targets.end(), others.begin(), others.end());
    }
    std::vector<std::pair<CreatureObject*, uint8> > shown;
    for (CreatureObject* each : targets)
    {
        if (gCombatManager->beginFight(jedi, each))
        {
            shown.push_back(std::make_pair(each, _strike(jedi, each, power, command->mForceCost)));
        }
    }
    if (!shown.empty())
    {
        gMessageLib->sendCombatAction(jedi, shown, crcOf(power.animation));
    }
}

uint8 ForceManager::_strike(PlayerObject* jedi, CreatureObject* target, const ForcePower& power, int32 cost)
{
    const int32 accuracy = power.accuracy.empty() ? 0 : jedi->getSkillModValue(gSkillManager->getSkillModId(power.accuracy));
    const double chance = power.accuracy.empty() ? 100.0 : ::common::ForceHitChance(accuracy, target->getSkillModValue(SMod_force_defense));
    const bool hit = die() * 100 < chance;
    LOG(INFO) << "Force " << power.command << " by " << jedi->getId() << " on " << target->getId() << ": " << chance << "% " << (hit ? "hit" : "missed");
    CombatOutcome outcome;
    outcome.ok = true;
    outcome.hit = hit;
    outcome.chance = static_cast<float>(chance);
    if (hit)
    {
        // "if the attack hits then the state is automatically applied"; those that come only now and then have their chance here.
        for (const ForcePower::Effect& effect : power.effects)
        {
            if (die() * 100 < effect.chance)
            {
                outcome.effects.push_back(std::make_pair(effect.name, effect.seconds));
            }
        }
        gCombatManager->applyEffects(jedi, target, outcome);
        if (power.kind == "weaken")
        {
            _weaken(jedi, target, power);
        }
        else if (power.kind == "choke")
        {
            const uint32 posture = static_cast<uint32>(target->states.getPosture());
            const double more = posture == CreaturePosture_Prone || posture == CreaturePosture_KnockedDown ? 1.5 : posture == CreaturePosture_Crouched ? 1.25 : 1.0;
            Choke choke;
            choke.attacker = jedi->getId();
            choke.target = target->getId();
            choke.damage = static_cast<int32>(between(power.low, power.high) * more);
            choke.ticks = 5;
            choke.next = clockNow();
            // the same Jedi has only one hand at his throat
            mChokes.erase(std::remove_if(mChokes.begin(), mChokes.end(), [&choke](const Choke& each) { return each.target == choke.target && each.attacker == choke.attacker; }), mChokes.end());
            mChokes.push_back(choke);
            if (PlayerObject* player = dynamic_cast<PlayerObject*>(target))
            {
                gMessageLib->SendSystemMessage(OutOfBand("combat_effects", "choke_single"), player);
            }
        }
        else if (power.high > 0)
        {
            outcome.damage = _damage(jedi, target, power.pools, between(power.low, power.high), cost);
        }
    }
    else
    {
        gMessageLib->sendFlyText(target, "combat_effects", "miss", 255, 255, 255, 0);
    }
    gMessageLib->sendCombatSpam(jedi, target, outcome.damage, "cbt_spam", BString((power.command + (hit ? "_hit" : "_miss")).c_str()));
    return hit ? CombatManager::Defense_Hit : CombatManager::Defense_Miss;
}

int32 ForceManager::_damage(PlayerObject* jedi, CreatureObject* target, const std::string& pools, int32 damage, int32 cost)
{
    PlayerObject* player = dynamic_cast<PlayerObject*>(target);
    if (player)
    {
        disturb(player);
        // "currently 75%" less between players, as with weapons (docs/COMBAT.md). What a choke does was measured on players.
        damage = cost ? damage / 4 : damage;
        if (const int32 shield = std::clamp(player->getBuffAmount("force_shield"), 0, 99))
        {
            const int32 off = damage * shield / 100;
            const int32 costs = off * player->getBuffAmount("force_shield_cost") / 100;
            damage -= off;
            gMessageLib->sendPlayClientEffectObjectMessage("clienteffect/pl_force_shield_hit.cef", "", player);
            gMessageLib->sendCombatSpam(jedi, player, off, "cbt_spam", "forceshield_hit");
            if (costs >= player->getHam()->getCurrentForce())
            {
                _endBuffsOf(player, "force.shield");
            }
            player->getHam()->updateCurrentForce(-std::min(costs, player->getHam()->getCurrentForce()));
        }
        if (const int32 absorbs = std::max(player->getBuffAmount("force_absorb"), 0))
        {
            const int32 gains = cost * absorbs / 100;
            player->getHam()->updateCurrentForce(gains);
            gMessageLib->sendPlayClientEffectObjectMessage("clienteffect/pl_force_absorb_hit.cef", "", player);
            gMessageLib->SendSystemMessage(OutOfBand(kText, "force_absorb_hit", 0, 0, 0, gains), player);
        }
        if (const int32 back = std::max(player->getBuffAmount("force_feedback"), 0))
        {
            // "The reflected damage will evenly hit all three pools"
            const int32 each = std::max(damage * back / 300, 1);
            gMessageLib->sendPlayClientEffectObjectMessage("clienteffect/pl_force_feedback_hit.cef", "", jedi);
            gMessageLib->sendCombatSpam(player, jedi, each * 3, "cbt_spam", "forcefeedback_hit");
            for (const char* pool : { "health", "action", "mind" })
            {
                gCombatManager->applyDamage(jedi, pool, each, player->getId(), 0);
            }
        }
    }
    if (jedi->getBuffAmount("force_run_loss") > 0)
    {
        damage = damage * (100 - std::min(jedi->getBuffAmount("force_run_loss"), 100)) / 100;
    }
    if (damage <= 0 || target->isDead())
    {
        return 0;
    }
    // Who has done it, for the loot; the Force teaches a Jedi nothing.
    if (NPCObject* npc = dynamic_cast<NPCObject*>(target))
    {
        npc->updateDamage(jedi->getId(), jedi->getGroupId(), damage, jedi->states.getPosture(), glm::distance(target->getWorldPosition(), jedi->getWorldPosition()));
    }
    const char pool = pools.empty() ? "HAM"[gRandom->getRand() % 3] : pools[gRandom->getRand() % pools.size()];
    gCombatManager->applyDamage(target, poolName(pool), damage, jedi->getId(), 0);
    if (target->isDead())
    {
        gMessageLib->SendSystemMessage(OutOfBand("base_player", "killer_target_dead"), jedi, true);
    }
    else if (target->isIncapacitated())
    {
        gMessageLib->SendSystemMessage(OutOfBand("base_player", "prose_target_incap", 0, target->getId(), 0), jedi);
    }
    return damage;
}

// "The first 30 seconds of the attack are spent shrinking down the target's ham over a series of random sized ticks. The last 30 seconds
// are spent raising it back up": six steps, each a debuff that ends in the same order.
void ForceManager::_weaken(PlayerObject* jedi, CreatureObject* target, const ForcePower& power)
{
    const auto itsOwn = [target](const Weaken& each) { return each.target == target->getId(); };
    bool weak = std::any_of(mWeakens.begin(), mWeakens.end(), itsOwn);
    for (const Buff& buff : target->getBuffs())
    {
        weak = weak || buff.family == power.family;
    }
    if (weak)
    {
        gMessageLib->SendSystemMessage(OutOfBand("combat_effects", "effect_not_hold"), jedi);
        return;									// "This does not stack with weaken 1"
    }
    const uint32 posture = static_cast<uint32>(target->states.getPosture());
    const int32 most = posture == CreaturePosture_Prone || posture == CreaturePosture_KnockedDown ? power.high * 3 / 2 : power.high;
    std::vector<double> dice;
    for (int i = 0; i < 6; ++i)
    {
        dice.push_back(die());
    }
    const std::vector<int32> steps = ::common::WeakenSteps(most, dice);
    for (size_t i = 0; i < steps.size(); ++i)
    {
        Buff buff;
        buff.family = power.family;
        buff.same = ::common::SameBuff::Stacks;
        buff.lasts = (power.seconds - 5 * (steps.size() - i)) * 1000ull;
        buff.saved = false;
        for (const char* stat : kStatNames)
        {
            buff.amounts[std::string("attr_") + stat] = -steps[i];
        }
        mWeakens.push_back({ target->getId(), clockNow() + 5000 * i, buff });
    }
    gMessageLib->sendPlayClientEffectObjectMessage("clienteffect/pl_force_weaken_hit.cef", "", target);
}

//=============================================================================
// on himself
//=============================================================================

bool ForceManager::_buff(PlayerObject* jedi, const ForcePower& power)
{
    Buff buff;
    buff.family = power.family;
    buff.same = ::common::SameBuff::StrongerWins;
    buff.strength = power.strength;
    buff.icon = power.icon;
    buff.lasts = power.seconds * 1000ull;
    buff.amounts = power.gives;
    if (!jedi->addBuff(buff))
    {
        return false;
    }
    tell(jedi, ("apply_" + power.command).c_str());
    if (power.gives.count("force_run"))
    {
        jedi->refreshMovement();
    }
    return true;
}

void ForceManager::buffEnded(CreatureObject* creature, const Buff& buff, BuffEnd why)
{
    PlayerObject* player = dynamic_cast<PlayerObject*>(creature);
    if (!player || buff.family.rfind("force.", 0) != 0)
    {
        return;
    }
    if (buff.amounts.count("force_run"))
    {
        player->refreshMovement();
    }
    for (const auto& power : mPowers)
    {
        if (why != BuffEnd::Replaced && power.second.kind == "buff" && power.second.family == buff.family && power.second.strength == buff.strength && player->isConnected())
        {
            tell(player, ("remove_" + power.first).c_str());
        }
    }
}

bool ForceManager::_regain(PlayerObject* jedi, const ForcePower& power)
{
    if (!jedi->isDead() || !jedi->revive(0.25f))
    {
        return false;
    }
    mSelves[jedi->getId()].groggy = clockNow() + power.seconds * 1000ull;
    jedi->getHam()->updateCurrentForce(-jedi->getHam()->getCurrentForce());
    Buff tired;
    tired.family = kExhausted;
    tired.same = ::common::SameBuff::StrongerWins;
    tired.lasts = 30 * 60 * 1000ull;
    tired.amounts["force_exhausted"] = 1;
    tired.outlivesDeath = true;
    jedi->addBuff(tired);
    gSkillManager->loseExperience(jedi, XpType_jedi_general, 50000, ::common::kDeepestDebt);
    gMessageLib->sendPlayClientEffectObjectMessage(power.effect, "", jedi);
    return true;
}

//=============================================================================
// healing
//=============================================================================

int32 ForceManager::_heal(PlayerObject* jedi, PlayerObject* patient, const ForcePower& power, int32 cost)
{
    Ham* ham = patient->getHam();
    Ham* mine = jedi->getHam();
    int64 healed = 0, full = 0;
    if (patient->isDead() || patient->isIncapacitated())
    {
        return -1;
    }
    // What he can pay for is what he heals: with half of the price half of it.
    const double affords = cost > 0 ? std::min(1.0, mine->getCurrentForce() / static_cast<double>(cost)) : 1.0;
    const auto report = [&](int32 points, const std::string& what)
    {
        if (points <= 0)
        {
            return;
        }
        const auto prose = [&](const char* key, uint64 whom) { return OutOfBand(kText, key, 0, "", "", L"", whom, "", "", L"", 0, kText, what, L"", points); };
        if (patient == jedi)
        {
            gMessageLib->SendSystemMessage(prose("heal_self", 0), jedi);
        }
        else
        {
            gMessageLib->SendSystemMessage(prose("heal_other_self", patient->getId()), jedi);
            gMessageLib->SendSystemMessage(prose("heal_other_other", jedi->getId()), patient);
        }
    };
    const auto damageOf = [&](char pool, int32 most)
    {
        const uint8 bar = barOf(pool);
        const int32 lacks = std::max(ham->getPropertyValue(bar, HamProperty_ModifiedHitpoints) - ham->getPropertyValue(bar, HamProperty_CurrentHitpoints), 0);
        const int32 points = std::min(lacks, static_cast<int32>(most * affords));
        if (points > 0)
        {
            ham->updatePropertyValue(bar, HamProperty_CurrentHitpoints, points);
            report(points, std::string(poolName(pool)) + "_damage");
        }
        healed += points;
        full += most;
    };
    // A pool and the two that belong to it, one after the other.
    const auto woundsOf = [&](char pool, int32 most)
    {
        int32 left = static_cast<int32>(most * affords);
        for (uint8 bar = barOf(pool); bar < barOf(pool) + 3 && left > 0; ++bar)
        {
            const int32 points = std::min(left, ham->getPropertyValue(bar, HamProperty_Wounds));
            if (points > 0)
            {
                ham->updatePropertyValue(bar, HamProperty_Wounds, -points);
                report(points, std::string(kStatNames[bar]) + "_wounds");
                left -= points;
                healed += points;
            }
        }
        full += most;
    };
    const auto fatigueOf = [&](int32 most)
    {
        const int32 points = std::min(ham->getBattleFatigue(), static_cast<int32>(most * affords));
        if (points > 0)
        {
            ham->updateBattleFatigue(-points, true);
            report(points, "battle_fatigue");
        }
        healed += points;
        full += most;
    };
    const auto statesOf = [&](int32 most)
    {
        int32 ended = 0;
        for (const CreatureState state : { CreatureState_Stunned, CreatureState_Dizzy, CreatureState_Blinded, CreatureState_Intimidated })
        {
            if (ended < most && patient->states.checkState(state))
            {
                gCombatManager->endState(patient, state);
                ++ended;
            }
        }
        return ended;
    };

    int32 costs = -1;
    if (power.kind == "heal")
    {
        for (char pool : power.pools)
        {
            damageOf(pool, power.low);
        }
    }
    else if (power.kind == "wounds")
    {
        woundsOf(power.pools[0], power.low);
    }
    else if (power.kind == "fatigue")
    {
        fatigueOf(power.low);
    }
    else if (power.kind == "states")
    {
        // "Base force cost of the ability is multiplied by the number of states that are healed"
        const int32 ended = statesOf(cost > 0 ? mine->getCurrentForce() / cost : 4);
        costs = ended ? ended * cost : -1;
    }
    else if (power.kind == "cure")
    {
        static const std::pair<const char*, ::common::LastingKind> kKinds[] = {
            { "poison", ::common::LastingKind::Poison }, { "disease", ::common::LastingKind::Disease }, { "bleeding", ::common::LastingKind::Bleeding } };
        for (const auto& kind : kKinds)
        {
            if (power.gives.count(kind.first) && gLastingManager->weaken(patient, kind.second, power.low) > 0)
            {
                costs = cost;
            }
        }
    }
    else if (power.kind == "total")
    {
        // Its price is the whole price: it can't be had for less.
        if (mine->getCurrentForce() < cost)
        {
            tell(jedi, "no_force_power");
            return -1;
        }
        const bool all = patient == jedi;
        for (char pool : { 'H', 'A', 'M' })
        {
            damageOf(pool, power.low);
        }
        for (char pool : { 'H', 'A', 'M' })
        {
            woundsOf(pool, all ? power.low : power.gives.at("wounds"));
        }
        fatigueOf(all ? power.low : power.gives.at("fatigue"));
        healed += statesOf(4);
        if (all)
        {
            for (const auto kind : { ::common::LastingKind::Bleeding, ::common::LastingKind::Poison, ::common::LastingKind::Disease, ::common::LastingKind::Fire })
            {
                healed += gLastingManager->weaken(patient, kind, power.low) > 0;
            }
        }
        costs = healed > 0 ? cost : -1;
    }
    if (power.kind == "heal" || power.kind == "wounds" || power.kind == "fatigue")
    {
        costs = healed > 0 ? std::min(::common::ForceShare(cost, healed, full), mine->getCurrentForce()) : -1;
        if (affords <= 0)
        {
            tell(jedi, "no_force_power");
            return -1;
        }
    }
    if (costs < 0)
    {
        tell(jedi, patient == jedi ? "no_damage_heal_self" : "no_damage_heal_other");
    }
    return costs;
}

//=============================================================================
// animals and pets
//=============================================================================

bool ForceManager::_animal(PlayerObject* jedi, CreatureObject* target, const ForcePower& power)
{
    const std::string text = power.kind == "trick" ? "mind_trick" : power.kind == "scare" ? "animal_scare" : power.kind == "enrage" ? "animal_attack" : "";
    const auto fail = [&](bool paid)
    {
        if (!text.empty())
        {
            tell(jedi, (text + "_fail").c_str());
        }
        return paid;
    };
    AttackableCreature* animal = dynamic_cast<AttackableCreature*>(target);
    PetObject* pet = dynamic_cast<PetObject*>(target);
    const bool humanoid = animal && animal->hasInternalAttribute("creature_humanoid") && animal->getInternalAttribute<std::string>("creature_humanoid") != "0";
    if (!animal || humanoid || animal->getMachine() || animal->isDead() || animal->getCreoGroup() == CreoGroup_AttackableObject || (pet != nullptr) != (power.kind == "trick"))
    {
        return fail(false);
    }
    gMessageLib->sendCombatAction(jedi, target, crcOf(power.animation), 0, 0, CombatManager::Defense_Hit);
    // The stronger it is the harder: nine of ten at level 10, one of two at level 90, one of ten far above.
    if (die() * 100 >= std::clamp(95 - animal->getCL() / 2, 10, 90))
    {
        return fail(true);
    }
    if (power.kind == "enrage")
    {
        CreatureObject* enemy = dynamic_cast<CreatureObject*>(gWorldManager->getObjectById(jedi->getCombatTargetId()));
        if (!enemy || enemy == animal || enemy->isDead())
        {
            return fail(true);
        }
        animal->fight(enemy->getId());
    }
    else if (power.kind == "trick")
    {
        // "it just causes the targeted 'pet' to turn back into its 'wild version'": the pet goes back into its owner's datapad.
        PlayerObject* owner = dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(pet->masterId()));
        const PetDevice* device = gPetManager->deviceOf(pet);
        if (!device || !owner || (owner != jedi && !gCombatManager->canFight(jedi, owner)))
        {
            return fail(false);
        }
        ScriptFunctions::Spawn wild = {};
        wild.cell = pet->getParentId();
        wild.position = pet->mPosition;
        const uint64 kind = device->kind().id;
        gPetManager->store(pet);
        ScriptFunctions::Instance().createNpc(kind, wild);
    }
    else
    {
        // It gives up its fight. Whoever is scared runs, and nothing gets it to fight until it is over that.
        animal->setCalm(true);
        const uint64 until = clockNow() + power.seconds * 1000ull;
        mScared.push_back(std::make_pair(animal->getId(), until + 500));
        if (power.kind == "scare" && !animal->getParentId())
        {
            glm::vec3 away = animal->mPosition - jedi->getWorldPosition();
            away.y = 0;
            away = glm::length(away) > 0.1f ? glm::normalize(away) : glm::vec3(1, 0, 0);
            gFollowers.walk(animal, 0, animal->mPosition + away * 60.0f, 6.0f);
        }
    }
    if (!text.empty())
    {
        tell(jedi, (text + "_success").c_str());
    }
    return true;
}

//=============================================================================

bool ForceManager::_process(uint64 callTime, void* ref)
{
    const uint64 now = clockNow();
    std::vector<Choke> chokes;
    chokes.swap(mChokes);
    for (Choke choke : chokes)
    {
        CreatureObject* target = dynamic_cast<CreatureObject*>(gWorldManager->getObjectById(choke.target));
        PlayerObject* jedi = dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(choke.attacker));
        if (!target || !jedi || target->isDead() || target->isIncapacitated())
        {
            continue;
        }
        if (now >= choke.next)
        {
            _damage(jedi, target, "H", choke.damage, 0);
            gMessageLib->sendFlyText(target, "combat_effects", "choke", 255, 0, 0, 0);
            gMessageLib->sendPlayClientEffectObjectMessage("clienteffect/pl_force_choke.cef", "", target);
            choke.next += 5000;
            --choke.ticks;
        }
        if (choke.ticks > 0)
        {
            mChokes.push_back(choke);
        }
    }
    for (size_t i = 0; i < mWeakens.size();)
    {
        if (now < mWeakens[i].when)
        {
            ++i;
            continue;
        }
        const Weaken weaken = mWeakens[i];
        mWeakens.erase(mWeakens.begin() + i);
        CreatureObject* creature = dynamic_cast<CreatureObject*>(gWorldManager->getObjectById(weaken.target));
        if (creature && !creature->isDead())
        {
            creature->addBuff(weaken.step);
        }
    }
    for (size_t i = 0; i < mScared.size();)
    {
        if (now < mScared[i].second)
        {
            ++i;
            continue;
        }
        if (AttackableCreature* animal = dynamic_cast<AttackableCreature*>(gWorldManager->getObjectById(mScared[i].first)))
        {
            animal->setCalm(false);
        }
        mScared.erase(mScared.begin() + i);
    }
    return true;
}
