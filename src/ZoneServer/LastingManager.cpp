/*
---------------------------------------------------------------------------------------
This source file is part of SWG:ANH (Star Wars Galaxies - A New Hope - Server Emulator)

For more information, visit http://www.swganh.com

Copyright (c) 2006 - 2010 The SWG:ANH Team
---------------------------------------------------------------------------------------
Use of this source code is governed by the GPL v3 license that can be found
in the COPYING file or at http://www.gnu.org/licenses/gpl-3.0.html
---------------------------------------------------------------------------------------
*/

#include "LastingManager.h"

#include <algorithm>
#include <cmath>
#include <sstream>

#include <cppconn/resultset.h>

#include "CombatManager.h"
#include "Heightmap.h"
#include "MedicManager.h"
#include "NPCObject.h"
#include "PlayerObject.h"
#include "SkillManager.h"
#include "WorldManager.h"
#include "DatabaseManager/Database.h"
#include "DatabaseManager/DatabaseResult.h"
#include "MessageLib/MessageLib.h"
#include "Utils/clock.h"
#include "Utils/logger.h"
#include "Utils/rand.h"

using ::common::Lasting;
using ::common::LastingKind;
using ::common::LastingList;
using ::common::LastingMeeting;
using ::common::OutOfBand;

LastingManager*	LastingManager::mSingleton = nullptr;

namespace
{

// In the order of LastingKind: the state it shows as, the client's texts (dot_message), its effect,
// the end of the names of what helps against it ("resistance_poison") and the food that does.
const struct Kind { const char* name; CreatureState state; const char* start; const char* increase; const char* decrease; const char* stop; const char* effect; const char* against; const char* food; } kKinds[] = {
    { "Bleeding", CreatureState_Bleeding, "start_bleeding", "increase_bleeding", "decrease_bleeding", "stop_bleeding", "clienteffect/dot_bleeding.cef", "bleeding", "bleed_resist_eff" },
    { "Fire",     CreatureState_OnFire,   "start_fire",     "increase_fire",     "decrease_fire",     "stop_fire",     "clienteffect/dot_fire.cef",     "fire",     "" },
    { "Poison",   CreatureState_Poisoned, "start_poisoned", "increase_poisoned", "decrease_poisoned", "stop_poisoned", "clienteffect/dot_poisoned.cef", "poison",   "poison_disease_resist_eff" },
    { "Disease",  CreatureState_Diseased, "start_diseased", "increase_diseased", "decrease_diseased", "stop_diseased", "clienteffect/dot_diseased.cef", "disease",  "poison_disease_resist_eff" },
};

// The client's skill mods "resistance_poison" and "absorption_poison" (stat_n). No skill gives them;
// the first four are on clothes, armor, weapons and attachments (loot_mods), the others nowhere yet.
int32 skillAgainst(CreatureObject* creature, const char* what, LastingKind kind)
{
    const uint32 mod = gSkillManager->getSkillModId(std::string(what) + kKinds[static_cast<int>(kind)].against);
    return mod ? creature->getSkillModValue(mod) : 0;
}

const Kind& kindOf(LastingKind kind)
{
    return kKinds[static_cast<int>(kind)];
}

void tell(CreatureObject* creature, const char* text, uint64 about = 0)
{
    if (PlayerObject* player = dynamic_cast<PlayerObject*>(creature); player && text)
    {
        gMessageLib->SendSystemMessage(OutOfBand("dot_message", text, 0, about, 0), player);
    }
}

// A CSR in god mode (/setGodMode) takes no harm.
bool isGod(CreatureObject* creature)
{
    PlayerObject* player = dynamic_cast<PlayerObject*>(creature);
    return player && player->isGod();
}

// "submerse a player avatar in a static body of water" (notes, 17 March 2004). A bridge counts too:
// the zone knows where water is, not how high.
bool isInWater(CreatureObject* creature)
{
    return !creature->getParentId() && gHeightmap && gHeightmap->isWater(creature->mPosition.x, creature->mPosition.z);
}

uint64 clockNow()
{
    return Anh_Utils::Clock::getSingleton()->getLocalTime();
}

} // namespace

//=============================================================================

LastingManager::LastingManager(Database* database)
    : mDatabase(database), mLastProcess(clockNow())
{
    gWorldManager->getPlayerScheduler()->addTask(fastdelegate::MakeDelegate(this, &LastingManager::_process), 7, 1000, NULL);
}

LastingManager* LastingManager::Init(Database* database)
{
    if (!mSingleton)
    {
        mSingleton = new LastingManager(database);
    }
    return mSingleton;
}

//=============================================================================
//
// "Made droids, vehicles and turrets immune to poison and disease", "Droids will no longer be
// susceptible to poisons, bleeds" (notes, 17 March 2004). Of fire they say nothing.
//

bool LastingManager::canSuffer(CreatureObject* target, LastingKind kind)
{
    return target->getCreoGroup() != CreoGroup_AttackableObject && !target->isIncapacitated() && !target->isDead() && !isGod(target)
        && (kind == LastingKind::Fire || !target->getMachine());
}

//=============================================================================

bool LastingManager::inflict(CreatureObject* attacker, CreatureObject* target, const LastingCause& cause)
{
    // Only a disease goes at the six other stats: what would is on the pool they belong to.
    const uint8 bar = cause.kind == LastingKind::Disease ? cause.bar : static_cast<uint8>(cause.bar - cause.bar % 3);
    MedicineRules& rules = gMedicManager->rules();
    LastingTicks ticks;
    // Trimpian: "a reduction in the damage caused by fire dots" (wiki, Food and Skill Buff Effects)
    const int32 strength = cause.kind != LastingKind::Fire || !target ? cause.strength
        : static_cast<int32>(std::lround(::common::PercentLess(cause.strength, target->getBuffAmount("fire_resist_eff"))));
    if (!attacker || !target || bar > HamBar_Willpower || strength <= 0 || !canSuffer(target, cause.kind)
            || !rules.lasting(cause.kind, strength, cause.seconds, cause.interval, ticks))
    {
        return false;
    }
    const double chance = _chance(target, cause);
    if (gRandom->getRand() / (RAND_MAX + 1.0) * 100 >= chance)
    {
        LOG(INFO) << kindOf(cause.kind).name << " on " << target->getId() << " by " << attacker->getId() << " resisted, its chance was " << chance;
        tell(attacker, "dot_resisted", target->getId());
        if (PlayerObject* player = dynamic_cast<PlayerObject*>(target))
        {
            gMessageLib->SendSystemMessage(OutOfBand("healing", "dot_resist_other"), player);
        }
        return false;
    }

    Lasting lasting;
    lasting.kind = cause.kind;
    lasting.bar = bar;
    lasting.damage = strength;
    lasting.addsUp = cause.addsUp;
    lasting.interval = static_cast<uint64>(ticks.interval * 1000);
    lasting.ticks = ticks.count;
    lasting.source = cause.source;
    lasting.wound = static_cast<float>(ticks.wound);
    lasting.fatigue = static_cast<float>(ticks.fatigue);
    lasting.damageGrows = static_cast<float>(ticks.damageGrows);
    lasting.woundsGrow = static_cast<float>(ticks.woundsGrow);
    bool began = false;
    tell(target, start(attacker, target, lasting, cause.xpType, &began));
    return began;
}

//=============================================================================
//
// Skills and clothes, a doctor's pack and food are three sources, each with a roll of its own (the
// medicine rules, LastingChance).
//

double LastingManager::_chance(CreatureObject* target, const LastingCause& cause)
{
    const Kind& kind = kindOf(cause.kind);
    Resistance against;
    against.skill = skillAgainst(target, "resistance_", cause.kind);
    against.medicine = target->getBuffAmount(std::string("medical_resist_") + kind.against);
    against.food = target->getBuffAmount(kind.food);
    return gMedicManager->rules().lastingChance(cause.potency, against);
}

double LastingManager::_absorbed(CreatureObject* creature, LastingKind kind)
{
    const double skill = std::min(skillAgainst(creature, "absorption_", kind), 100);
    const double medicine = std::min(creature->getBuffAmount(std::string("medical_absorb_") + kindOf(kind).against), 100);
    return 100 - (100 - skill) * (100 - medicine) / 100;
}

//=============================================================================

const char* LastingManager::start(CreatureObject* attacker, CreatureObject* target, Lasting lasting, uint32 xpType, bool* began)
{
    if (!canSuffer(target, lasting.kind))
    {
        return nullptr;
    }
    const Kind& kind = kindOf(lasting.kind);
    lasting.next = clockNow() + lasting.interval;
    lasting.attacker = attacker->getId();
    lasting.player = attacker->getType() == ObjType_Player ? attacker->getId() : 0;
    lasting.xpType = xpType;

    const LastingMeeting meeting = ::common::AddLasting(target->getLasting(), lasting);
    if (meeting == LastingMeeting::TooWeak)
    {
        return nullptr;
    }
    if (began)
    {
        *began = true;
    }
    mSuffering.insert(target->getId());
    LOG(INFO) << kind.name << " " << lasting.damage << " every " << lasting.interval / 1000.0 << " s, " << lasting.ticks << " times, bar "
              << static_cast<uint32>(lasting.bar) << " on " << target->getId() << " by " << lasting.attacker
              << (lasting.source.empty() ? "" : ", ") << lasting.source;
    _showStates(target);
    if (meeting == LastingMeeting::Renewed)
    {
        return nullptr;
    }
    gMessageLib->sendPlayClientEffectObjectMessage(kind.effect, "", target);
    return meeting == LastingMeeting::Started ? kind.start : kind.increase;
}

//=============================================================================

bool LastingManager::_process(uint64 callTime, void* ref)
{
    const uint64 now = clockNow();
    const uint64 passed = now - mLastProcess;
    mLastProcess = now;

    for (auto it = mSuffering.begin(); it != mSuffering.end(); )
    {
        CreatureObject* creature = dynamic_cast<CreatureObject*>(gWorldManager->getObjectById(*it));
        if (!creature || creature->getLasting().empty())
        {
            it = mSuffering.erase(it);
            continue;
        }
        ++it;

        LastingList& list = creature->getLasting();
        PlayerObject* player = dynamic_cast<PlayerObject*>(creature);
        // whoever has lost his connection stands there for a while: his time stands still, as it does
        // once he is gone
        if (player && !player->isConnected())
        {
            for (Lasting& lasting : list)
            {
                lasting.next += passed;
            }
            continue;
        }

        bool ticked[::common::kLastingKinds] = {};
        bool ended[::common::kLastingKinds] = {};
        const bool wet = isInWater(creature);
        const bool god = isGod(creature);
        for (Lasting& lasting : list)
        {
            const int kind = static_cast<int>(lasting.kind);
            if (god || (wet && lasting.kind == LastingKind::Fire))
            {
                lasting.ticks = 0;
            }
            else if (lasting.ticks > 0 && lasting.next <= now)
            {
                _tick(creature, lasting);
                ticked[kind] = true;
            }
            ended[kind] = ended[kind] || lasting.ticks <= 0;
        }
        list.erase(std::remove_if(list.begin(), list.end(), [] (const Lasting& lasting) { return lasting.ticks <= 0; }), list.end());

        for (int i = 0; i < ::common::kLastingKinds; ++i)
        {
            if (ticked[i])
            {
                gMessageLib->sendPlayClientEffectObjectMessage(kKinds[i].effect, "", creature);
            }
            if (ended[i] && !::common::Suffers(list, static_cast<LastingKind>(i)))
            {
                _lessened(creature, static_cast<LastingKind>(i));
            }
        }
    }
    return true;
}

//=============================================================================
//
// It goes on while its bearer lies there incapacitated ("DOTs will stay until your character dies or
// until it wears off": Timzai's guide to the Doctor profession). A pool that has run out has no points to lose,
// but it is wounded all the same: "a ham pool that is 501/1500 with 999 wounds" (wiki, Fire Dots and Diseases).
//

void LastingManager::_tick(CreatureObject* creature, Lasting& lasting)
{
    Ham* ham = creature->getHam();
    const double absorbed = _absorbed(creature, lasting.kind);
    const ::common::LastingTick tick = ::common::TakeTick(lasting, ham->getPropertyValue(lasting.bar, HamProperty_CurrentHitpoints),
        ham->getBattleFatigue(), absorbed);
    if (tick.damage > 0)
    {
        gCombatManager->endDelay(creature->getId());
        // "XP rewards in combat now correctly reflect amount of damage that was
        // done by dots" (notes, 11 February 2004).
        if (NPCObject* npc = dynamic_cast<NPCObject*>(creature))
        {
            MainPools drained = {};
            drained[lasting.bar / 3] = tick.damage;
            // Without a kind of experience it only counts for the loot: "Combat XP grants were removed from combat healing,
            // poisons and diseases" (the same notes).
            npc->creditDamage(lasting.player && !lasting.xpType ? ::common::DamageShares::kCompanions : lasting.player, lasting.xpType, drained);
            npc->updateLootDamage(lasting.player, tick.damage);
        }
        ham->updatePropertyValue(lasting.bar, HamProperty_CurrentHitpoints, -tick.damage, true);
    }

    // Bleeding wounds one of the two stats that follow its pool, everything else where it is.
    const uint8 bar = lasting.kind == LastingKind::Bleeding ? static_cast<uint8>(lasting.bar + 1 + gRandom->getRand() % 2) : lasting.bar;
    const int32 wounds = ham->addWounds(bar, ::common::WoundsWithRoom(tick.wounds, ham->getPropertyValue(bar, HamProperty_BaseHitpoints),
        ham->getPropertyValue(bar, HamProperty_Wounds)));
    gCombatManager->addFatigue(creature, static_cast<float>(lasting.fatigue * (100 - absorbed) / 100));
    LOG(INFO) << kindOf(lasting.kind).name << " tick " << tick.damage << " and wounds " << wounds << ", bar " << static_cast<uint32>(lasting.bar)
              << " on " << creature->getId() << ", " << lasting.ticks << " to come";
}

//=============================================================================

int32 LastingManager::weaken(CreatureObject* creature, LastingKind kind, int32 amount)
{
    const int32 taken = ::common::WeakenLasting(creature->getLasting(), kind, ::common::CureBehindAbsorption(amount, _absorbed(creature, kind)));
    if (taken > 0)
    {
        LOG(INFO) << kindOf(kind).name << " on " << creature->getId() << " less by " << taken;
        _lessened(creature, kind);
    }
    return taken;
}

//=============================================================================

bool LastingManager::shorten(CreatureObject* creature, int percent)
{
    // what has no tick left ends in a moment (_process)
    return ::common::ShortenLasting(creature->getLasting(), clockNow(), percent);
}

//=============================================================================

void LastingManager::clear(CreatureObject* creature)
{
    creature->getLasting().clear();
    markStates(creature);
}

//=============================================================================

void LastingManager::_lessened(CreatureObject* creature, LastingKind kind)
{
    if (::common::Suffers(creature->getLasting(), kind))
    {
        tell(creature, kindOf(kind).decrease);
        return;
    }
    LOG(INFO) << kindOf(kind).name << " on " << creature->getId() << " ended";
    _showStates(creature);
    tell(creature, kindOf(kind).stop);
}

//=============================================================================
//
// Not by the StateManager, which refuses every change while somebody is incapacitated.
//

void LastingManager::markStates(CreatureObject* creature)
{
    for (int i = 0; i < ::common::kLastingKinds; ++i)
    {
        if (::common::Suffers(creature->getLasting(), static_cast<LastingKind>(i)))
        {
            creature->states.toggleActionOn(kKinds[i].state);
        }
        else
        {
            creature->states.toggleActionOff(kKinds[i].state);
        }
    }
}

void LastingManager::_showStates(CreatureObject* creature)
{
    const uint64 before = creature->states.getAction();
    markStates(creature);
    if (creature->states.getAction() != before)
    {
        gMessageLib->sendStateUpdate(creature);
    }
}

//=============================================================================

std::string LastingManager::saveStatement(PlayerObject* player) const
{
    std::ostringstream sql;
    const LastingList& list = player->getLasting();
    if (list.empty())
    {
        sql << "DELETE FROM " << mDatabase->galaxy() << ".character_lasting WHERE character_id=" << player->getId();
    }
    else
    {
        sql << "REPLACE INTO " << mDatabase->galaxy() << ".character_lasting (character_id, lasting) VALUES (" << player->getId() << ",'"
            << mDatabase->escapeString(::common::WriteLasting(list, clockNow())) << "')";
    }
    return sql.str();
}

std::string LastingManager::loadStatement(uint64 playerId) const
{
    std::ostringstream sql;
    sql << "SELECT lasting FROM " << mDatabase->galaxy() << ".character_lasting WHERE character_id=" << playerId;
    return sql.str();
}

// No result: the table isn't there yet (migration 184).
void LastingManager::load(PlayerObject* player, DatabaseResult* result)
{
    if (result && result->getResultSet() && result->getResultSet()->next())
    {
        player->getLasting() = ::common::ReadLasting(result->getResultSet()->getString(1).c_str(), clockNow());
        LOG(INFO) << "Player " << player->getId() << " comes back with " << player->getLasting().size() << " that hurt over time";
    }
}

void LastingManager::resume(PlayerObject* player)
{
    markStates(player);
    if (!player->getLasting().empty())
    {
        mSuffering.insert(player->getId());
    }
}
