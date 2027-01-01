/*
---------------------------------------------------------------------------------------
This source file is part of SWG:ANH (Star Wars Galaxies - A New Hope - Server Emulator)

For more information, visit http://www.swganh.com

Copyright (c) 2006 - 2010 The SWG:ANH Team
---------------------------------------------------------------------------------------
Use of this source code is governed by the GPL v3 license that can be found
in the COPYING file or at http://www.gnu.org/licenses/gpl-3.0.html

This library is free software; you can redistribute it and/or
modify it under the terms of the GNU Lesser General Public
License as published by the Free Software Foundation; either
version 2.1 of the License, or (at your option) any later version.

This library is distributed in the hope that it will be useful,
but WITHOUT ANY WARRANTY; without even the implied warranty of
MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the GNU
Lesser General Public License for more details.

You should have received a copy of the GNU Lesser General Public
License along with this library; if not, write to the Free Software
Foundation, Inc., 51 Franklin Street, Fifth Floor, Boston, MA  02110-1301  USA
---------------------------------------------------------------------------------------
*/

#include "CreatureObject.h"
#include "BountyManager.h"
#include "Faction.h"
#include "MedicManager.h"
#include "DroidManager.h"
#include "Utils/logger.h"
#include "AttackableCreature.h"
#include "AttackableStaticNpc.h"
#include "BuffManager.h"
#include "BuildingObject.h"
#include "EntertainerManager.h"
#include "GroupManager.h"
#include "IncapRecoveryEvent.h"
#include "CombatManager.h"
#include "DungeonManager.h"
#include "HouseObject.h"
#include "PlayerCityManager.h"
#include "PlayerObject.h"
#include "StateManager.h"
#include "SpawnPoint.h"
#include "TradeManager.h"
#include "UIManager.h"
#include "PetManager.h"
#include "WorldManager.h"
#include "SpatialIndexManager.h"
#include "WorldConfig.h"
#include "ZoneServer/Tutorial.h"
#include "MessageLib/MessageLib.h"
// events
#include "PostureEvent.h"
#include "ActionStateEvent.h"
#include "LocomotionStateEvent.h"
#include "Common/FoodRules.h"
#include "Common/EventDispatcher.h"

#include "Utils/clock.h"
#include "ScriptEngine/ScriptEngine.h"

#include "Utils/rand.h"
#include <algorithm>
#include <cfloat>
#include <cstring>
#include <map>
#include <set>
#include "NpcManager.h"
#include "LairObject.h"
#include "LastingManager.h"
#include "LootManager.h"

using ::common::IEventPtr;
using ::common::EventDispatcher;
using ::common::EventType;
using ::common::EventListener;
using ::common::EventListenerType;

//=============================================================================

CreatureObject::CreatureObject()
: MovingObject()
,	mTargetId(0)
, mDefenderUpdateCounter(0)
, mSkillModUpdateCounter(0)
, mCurrentAnimation("")
, mCustomizationStr("")
, mFaction("")
, mSpecies("")
, mSpeciesGroup("")
, mHair(NULL)
, mPerformance(NULL)
, mPvPStatus(CreaturePvPStatus_None)
, mPendingPerform(PlayerPerformance_None)
, mCurrentIncapTime(0)
, mEntertainerListenToId(0)
, mFirstIncapTime(0)
, mGroupId(0)
, mLastEntertainerXP(0)
, mScale(1.0)
, mLanguage(1)
, mLastMoveTick(0)
, mPerformanceCounter(0)
, mPerformanceId(0)
, mRaceGenderMask(0)
, mSkillUpdateCounter(0)
, mCL(1)
, mFactionRank(0)
, mIncapCount(0)
, mMoodId(0)
, mReady(false)
{
    mType = ObjType_Creature;

    mSkillMods.reserve(50);
    mSkillCommands.reserve(50);
    mFactionList.reserve(50);
    // mDefenders.reserve(10); // It's a std::list now, for faster insertion at front.

    mHam.setParent(this);
    mEquipManager.setParent(this);

    for(uint16 i = 1;i<256;i++)
        mCustomization[i]=0;
    
    // initialize state struct
    states.action          = 0;
    states.posture         = 0;
    states.locomotion      = 0;
    
    states.blockAction     = false;
    states.blockLocomotion = false;
    states.blockPosture    = false;

    // register event functions
    registerEventFunction(this,&CreatureObject::onIncapRecovery);

    // register new event listeners
}

//=============================================================================

void CreatureObject::fitScale()
{
    if (std::abs(mScale - 1.0f) < 0.001f && mScaleMin > 0.0f)
    {
        mScale = mScaleMin + (mScaleMax - mScaleMin) * static_cast<float>(getId() * 2654435761u % 1000) / 999.0f;
    }
}

//=============================================================================

CreatureObject::~CreatureObject()
{
}

//=============================================================================

void CreatureObject::prepareSkillMods()
{
    mSkillMods.clear();

    SkillList::iterator skillIt = mSkills.begin();

    while(skillIt != mSkills.end())
    {
        SkillModsList::iterator smIt = (*skillIt)->mSkillMods.begin();
        SkillModsList::iterator localSmIt;

        while(smIt != (*skillIt)->mSkillMods.end())
        {
            localSmIt = findSkillMod((*smIt).first);

            if(localSmIt != mSkillMods.end())
                (*localSmIt).second += (*smIt).second;
            else
                mSkillMods.push_back((*smIt));

            ++smIt;
        }
        ++skillIt;
    }

    for (const auto* added : {&mSkillBonuses, &mWornMods})
    {
        for (const auto& bonus : *added)
        {
            SkillModsList::iterator known = findSkillMod(bonus.first);
            if (known != mSkillMods.end())
                known->second += bonus.second;
            else
                mSkillMods.push_back(bonus);
        }
    }
}

//=============================================================================

int32 CreatureObject::getAddedSkillMod(uint32 modId) const
{
    int32 all = 0;
    for (const auto* added : {&mSkillBonuses, &mWornMods})
    {
        const auto bonus = added->find(modId);
        all += bonus != added->end() ? bonus->second : 0;
    }
    return all;
}

void CreatureObject::setWornMods(const std::map<uint32, int32>& mods, bool sendUpdate)
{
    if (mods != mWornMods)
    {
        mWornMods = mods;
        _skillModsChanged(sendUpdate);
    }
}

// What a skill mod counts for is asked when it is needed; only how fast he moves is kept, and what a group has of its leader.
void CreatureObject::_skillModsChanged(bool sendUpdate)
{
    prepareSkillMods();
    if (PlayerObject* player = dynamic_cast<PlayerObject*>(this))
    {
        if (!sendUpdate)
        {
            player->updateMovementProperties();
            return;
        }
        gMessageLib->sendBaselinesCREO_4(player);
        gGroupManager->skillsChanged(player);
    }
}

//=============================================================================

void CreatureObject::prepareSkillCommands()
{
    mSkillCommands.clear();
    mSkillCommandMap.clear();

    SkillList::iterator skillIt = mSkills.begin();

    while(skillIt != mSkills.end())
    {
        // we dont want race specific skills here
        if((*skillIt)->mSpeciesRequired.size())
        {
            ++skillIt;
            continue;
        }

        SkillCommandList::iterator scIt = (*skillIt)->mCommands.begin();
        SkillCommandList::iterator localScIt;

        while(scIt != (*skillIt)->mCommands.end())
        {
            localScIt = std::find(mSkillCommands.begin(),mSkillCommands.end(),(*scIt));

            if(localScIt == mSkillCommands.end())
            {
                mSkillCommands.push_back((*scIt));
                mSkillCommandMap.insert(std::make_pair((gSkillManager->getSkillCmdById(*scIt)).getCrc(),(void*)0));
            }

            ++scIt;
        }
        ++skillIt;
    }

    if (PlayerObject* player = dynamic_cast<PlayerObject*>(this))
    {
        // What the player has learned beside the skills (a dance from a scroll).
        for (const std::string& name : player->mLearnedCommands)
        {
            const int32 learned = gSkillManager->getSkillCmdIdByName(name.c_str());
            if (learned > 0 && std::find(mSkillCommands.begin(), mSkillCommands.end(), static_cast<uint32>(learned)) == mSkillCommands.end())
            {
                mSkillCommands.push_back(static_cast<uint32>(learned));
                mSkillCommandMap.insert(std::make_pair(BString(name.c_str()).getCrc(), (void*)0));
            }
        }

        // A CSR account's characters have the admin command, which the client
        // needs to send the admin commands (/kill).
        if (player->getCsrTag())
        {
            int32 adminId = gSkillManager->getSkillCmdIdByName("admin");
            if (adminId > 0 && std::find(mSkillCommands.begin(), mSkillCommands.end(), static_cast<uint32>(adminId)) == mSkillCommands.end())
            {
                mSkillCommands.push_back(static_cast<uint32>(adminId));
                mSkillCommandMap.insert(std::make_pair(BString("admin").getCrc(), (void*)0));
            }
            LOG(INFO) << "CSR " << getId() << ": admin commands " << (adminId > 0 ? "granted" : "not found (no 'admin' skill command)")
                      << ", god level " << static_cast<int>(player->getGodLevel());
        }
    }
}

//=============================================================================

bool CreatureObject::verifyAbility(uint32 abilityCRC)
{
    SkillCommandMap::iterator it = mSkillCommandMap.find(abilityCRC);

    if(it != mSkillCommandMap.end())
        return(true);

    return(false);
}

//=============================================================================

SkillModsList::iterator CreatureObject::findSkillMod(uint32 modId)
{
    SkillModsList::iterator it = mSkillMods.begin();

    while(it != mSkillMods.end())
    {
        if(modId == (*it).first)
            return(it);

        ++it;
    }
    return(mSkillMods.end());
}

//=============================================================================

// a skill mod's value; 0 for one the creature hasn't got (this was -1000, which callers
// storing the value unsigned turned into ~4.29e9)
int32 CreatureObject::getSkillModValue(uint32 modId)
{
    SkillModsList::iterator it = mSkillMods.begin();

    while(it != mSkillMods.end())
    {
        if(modId == (*it).first)
            return((*it).second);

        ++it;
    }

    return(0);
}

//=============================================================================

int32 CreatureObject::getFactionPointsByFactionId(uint32 id)
{
    FactionList::iterator it = mFactionList.begin();

    while(it != mFactionList.end())
    {
        if((*it).first == id)
            return((*it).second);

        ++it;
    }

    return(-10000);
}

//=============================================================================

bool CreatureObject::updateFactionPoints(uint32 factionId,int32 value)
{
    FactionList::iterator it = mFactionList.begin();

    while(it != mFactionList.end())
    {
        if((*it).first == factionId)
        {
            (*it).second += value;
            return(true);
        }

        ++it;
    }

    return(false);
}

//=============================================================================

bool CreatureObject::checkSkill(uint32 skillId)
{
    SkillList::iterator skillIt = mSkills.begin();

    while(skillIt != mSkills.end())
    {
        if((*skillIt)->mId == skillId)
            return(true);
        ++skillIt;
    }

    return(false);
}

//=============================================================================

bool CreatureObject::removeSkill(Skill* skill)
{
    SkillList::iterator skillIt = mSkills.begin();

    while(skillIt != mSkills.end())
    {
        if((*skillIt) == skill)
        {
            mSkills.erase(skillIt);
            return(true);
        }
        ++skillIt;
    }

    return(false);
}

//=============================================================================

uint32 CreatureObject::getSkillPointsLeft()
{
    SkillList::iterator skillIt		= mSkills.begin();
    uint32 skillPointsLeft			= 250;

    while(skillIt != mSkills.end())
    {
        skillPointsLeft -= (*skillIt)->mSkillPointsRequired;
        ++skillIt;
    }

    return(skillPointsLeft);
}

//=============================================================================

bool CreatureObject::handlePerformanceTick(uint64 time,void* ref)
{
    return(gEntertainerManager->handlePerformanceTick(this));
}

bool CreatureObject::handleImagedesignerTimeOut(uint64 time,void* ref)
{
    return(gEntertainerManager->handleImagedesignTimeOut(this));
}

//=============================================================================
//
// update current movement properties
//

void CreatureObject::updateMovementProperties()
{
    switch(states.posture)
    {
        case CreaturePosture_KnockedDown:
        case CreaturePosture_Incapacitated:
        case CreaturePosture_Dead:
        case CreaturePosture_Sitting:
        {
            mCurrentRunSpeedLimit		= 0.0f;
            mCurrentAcceleration		= 0.0f;
            mCurrentTurnRate			= 0.0f;
            mCurrentTerrainNegotiation	= 0.0f;
        }
        break;

        case CreaturePosture_Upright:
        {
            mCurrentRunSpeedLimit		= mBaseRunSpeedLimit;
            mCurrentAcceleration		= mBaseAcceleration;
            mCurrentTurnRate			= mBaseTurnRate;
            mCurrentTerrainNegotiation	= mBaseTerrainNegotiation;
        }
        break;

        case CreaturePosture_Prone:
        {
            // In cover only those with the Sneak skill can crawl.
            const bool held = states.checkState(CreatureState_Cover) && !verifyAbility(BString("sneak").getCrc());
            mCurrentRunSpeedLimit		= held ? 0.0f : 1.0f;
            mCurrentAcceleration		= held ? 0.0f : 0.25f;
            mCurrentTurnRate			= mBaseTurnRate;
            mCurrentTerrainNegotiation	= mBaseTerrainNegotiation;
        }
        break;

        case CreaturePosture_Crouched:
        {
            mCurrentRunSpeedLimit		= 0.0f;
            mCurrentAcceleration		= 0.0f;
            mCurrentTurnRate			= mBaseTurnRate;
            mCurrentTerrainNegotiation	= mBaseTerrainNegotiation;
        }
        break;

        default:
        {
            mCurrentRunSpeedLimit		= mBaseRunSpeedLimit;
            mCurrentAcceleration		= mBaseAcceleration;
            mCurrentTurnRate			= mBaseTurnRate;
            mCurrentTerrainNegotiation	= mBaseTerrainNegotiation;
        }
        break;
    }
}

//=============================================================================
//
// Buffs
//

namespace {

const std::map<std::string, BarIndex> kBuffedStats = {
    { "attr_health", HamBar_Health }, { "attr_strength", HamBar_Strength }, { "attr_constitution", HamBar_Constitution },
    { "attr_action", HamBar_Action }, { "attr_quickness", HamBar_Quickness }, { "attr_stamina", HamBar_Stamina },
    { "attr_mind", HamBar_Mind }, { "attr_focus", HamBar_Focus }, { "attr_willpower", HamBar_Willpower },
};

// What becomes of `fresh` if it begins now.
common::BuffMeeting meet(const Buff& running, const Buff& fresh)
{
    return running.family != fresh.family ? common::BuffMeeting::Beside : common::MeetBuff(fresh.same, running.strength, fresh.strength,
        Anh_Utils::Clock::getSingleton()->getLocalTime() + fresh.lasts > running.ends);
}

} // namespace

bool CreatureObject::takesBuff(const Buff& buff) const
{
    return std::none_of(mBuffList.begin(), mBuffList.end(), [&buff] (const Buff& running) {
        return meet(running, buff) == common::BuffMeeting::Refused;
    });
}

uint64 CreatureObject::addBuff(Buff buff)
{
    if (!takesBuff(buff))
    {
        return 0;
    }
    // Only the difference to what it replaces: else the pool would fill up, and wounds that
    // the smaller maximum has no room for would be healed.
    AmountChanges changes;
    for (const auto& amount : buff.amounts)
    {
        changes[amount.first].Add(0, amount.second);
    }
    std::vector<Buff> replaced;
    for (BuffList::iterator it = mBuffList.begin(); it != mBuffList.end(); )
    {
        if (meet(*it, buff) != common::BuffMeeting::Replaces)
        {
            ++it;
            continue;
        }
        for (const auto& amount : it->amounts)
        {
            changes[amount.first].Add(amount.second, 0);
        }
        replaced.push_back(*it);
        it = mBuffList.erase(it);
    }

    buff.id = gBuffManager->nextId();
    buff.ends = Anh_Utils::Clock::getSingleton()->getLocalTime() + buff.lasts;
    mBuffList.push_back(buff);
    gBuffManager->schedule(this, mBuffList.back());
    _changeAmounts(changes);
    for (const Buff& old : replaced)
    {
        _buffEnded(old, BuffEnd::Replaced);
    }
    _showBuff(buff.icon);
    LOG(INFO) << "Buff " << buff.family << " " << buff.strength << " on " << getId() << " for " << buff.lasts / 1000 << " s"
              << (buff.uses ? ", " + std::to_string(buff.uses) + " times" : "");
    return buff.id;
}

void CreatureObject::endBuff(uint64 id, BuffEnd why)
{
    const BuffList::iterator it = std::find_if(mBuffList.begin(), mBuffList.end(), [id] (const Buff& buff) { return buff.id == id; });
    if (it == mBuffList.end())
    {
        return;
    }
    const Buff buff = *it;
    mBuffList.erase(it);
    AmountChanges changes;
    for (const auto& amount : buff.amounts)
    {
        changes[amount.first].Add(amount.second, 0);
    }
    _changeAmounts(changes);
    _buffEnded(buff, why);
}

void CreatureObject::endBuffsOf(const std::string& family)
{
    std::vector<uint64> ending;
    for (const Buff& buff : mBuffList)
    {
        if (buff.family == family)
        {
            ending.push_back(buff.id);
        }
    }
    for (uint64 id : ending)
    {
        endBuff(id, BuffEnd::Removed);
    }
}

void CreatureObject::_buffEnded(const Buff& buff, BuffEnd why)
{
    // The icon goes with the last of them. It has the time of the longest already.
    PlayerObject* player = dynamic_cast<PlayerObject*>(this);
    if (buff.icon && player && player->isConnected()
            && std::none_of(mBuffList.begin(), mBuffList.end(), [&buff] (const Buff& other) { return other.icon == buff.icon; }))
    {
        gMessageLib->sendPlayerRemoveBuff(player, buff.icon);
    }
    if (why == BuffEnd::Time && buff.downer.lasts && player)
    {
        gMessageLib->SendSystemMessage(::common::OutOfBand("spice/spice", buff.downer.name + "_done"), player);
    }
    LOG(INFO) << "Buff " << buff.family << " " << buff.strength << " on " << getId() << " ended (" << static_cast<int>(why) << ")";
    gBuffManager->ended(this, buff, why);
}

void CreatureObject::buffIsDue(uint64 id, uint64 due)
{
    const BuffList::iterator it = std::find_if(mBuffList.begin(), mBuffList.end(), [id] (const Buff& buff) { return buff.id == id; });
    if (it == mBuffList.end() || it->due != due)
    {
        return;
    }
    const uint64 now = Anh_Utils::Clock::getSingleton()->getLocalTime();
    if (now >= it->ends)
    {
        endBuff(id, BuffEnd::Time);
        return;
    }
    _moveDowner(*it, now);
    gBuffManager->schedule(this, *it);
}

void CreatureObject::scheduleBuffs()
{
    for (Buff& buff : mBuffList)
    {
        gBuffManager->schedule(this, buff);
    }
}

// "The downer is not an instantaneous drop in the stat" (swganh wiki, Using Spice). It takes
// from the maxima and what is in them, but never the last point: nobody is incapacitated.
void CreatureObject::_moveDowner(Buff& buff, uint64 now)
{
    const int64 left = static_cast<int64>(buff.ends - now);
    if (!buff.downer.HasBegun(left))
    {
        return;
    }
    if (buff.icon != buff.downer.icon)
    {
        PlayerObject* player = dynamic_cast<PlayerObject*>(this);
        if (player && player->isConnected())
        {
            gMessageLib->SendSystemMessage(::common::OutOfBand("spice/spice", buff.downer.name + "_downer"), player);
            gMessageLib->sendPlayerRemoveBuff(player, buff.icon);
        }
        buff.icon = buff.downer.icon;
        buff.sick = buff.ends - buff.downer.lasts + buff.downer.falls;
        _showBuff(buff.icon);
        LOG(INFO) << "Buff " << buff.family << " of " << buff.downer.name << " on " << getId() << ": a downer of " << left / 1000 << " s";
    }

    AmountChanges changes;
    for (const auto& best : buff.downer.best)
    {
        const int32 amount = common::AmountInDowner(best.second, left, buff.downer);
        changes[best.first].Add(buff.amounts[best.first], amount);
        buff.amounts[best.first] = amount;
    }
    _changeAmounts(changes);

    if (buff.sick && buff.sick <= now)
    {
        _beSick();
        const uint64 again = gBuffManager->sickAgain();
        buff.sick = again && now + again < buff.ends ? now + again : 0;
    }
}

// The social "puke": the client has the animation, and its words for everyone who sees it.
void CreatureObject::_beSick()
{
    const uint32 kPuke = 253;   // its row in datatables/chat/social_types.iff, from 1 on
    PlayerObject* player = dynamic_cast<PlayerObject*>(this);
    if (isDead() || isIncapacitated() || (player && !player->isConnected()))
    {
        return;
    }
    // mounted only the words, as when he does it himself
    gMessageLib->SendSpatialEmote(this, kPuke, 0, player && player->checkIfMounted() ? 2 : 3);
}

void CreatureObject::endAllBuffs(BuffEnd why)
{
    std::vector<uint64> ending;
    for (const Buff& buff : mBuffList)
    {
        // Not the timer of an entertainer's mission: that ends with the performance.
        if (buff.family != kPerformanceTimer && (why != BuffEnd::Death || !buff.outlivesDeath))
        {
            ending.push_back(buff.id);
        }
    }
    for (uint64 id : ending)
    {
        endBuff(id, why);
    }
}

int32 CreatureObject::getBuffAmount(const std::string& name) const
{
    int32 amount = 0;
    for (const Buff& buff : mBuffList)
    {
        const auto it = buff.amounts.find(name);
        amount += it != buff.amounts.end() ? it->second : 0;
    }
    return amount;
}

int32 CreatureObject::useBuffs(const std::string& name)
{
    const int32 amount = getBuffAmount(name);
    std::vector<uint64> used;
    for (Buff& buff : mBuffList)
    {
        if (buff.uses && buff.amounts.count(name) && !--buff.uses)
        {
            used.push_back(buff.id);
        }
    }
    for (uint64 id : used)
    {
        endBuff(id, BuffEnd::Used);
    }
    return amount;
}

void CreatureObject::showBuffs()
{
    std::set<uint32> icons;
    for (const Buff& buff : mBuffList)
    {
        icons.insert(buff.icon);
    }
    for (uint32 icon : icons)
    {
        _showBuff(icon);
    }
}

// The client has one icon for all buffs of a kind: it shows the time of the one that lasts
// longest.
void CreatureObject::_showBuff(uint32 icon)
{
    PlayerObject* player = dynamic_cast<PlayerObject*>(this);
    if (!icon || !player || !player->isConnected())
    {
        return;
    }
    uint64 ends = 0;
    for (const Buff& buff : mBuffList)
    {
        ends = buff.icon == icon ? std::max(ends, buff.iconEnds()) : ends;
    }
    const uint64 now = Anh_Utils::Clock::getSingleton()->getLocalTime();
    gMessageLib->sendPlayerAddBuff(player, icon, (ends > now ? ends - now : 0) / 1000.0f);
}

void CreatureObject::_changeMaxima(const AmountChanges& changes, bool sendUpdate)
{
    std::map<uint8, common::MaximumChange> maxima;
    for (const auto& change : changes)
    {
        const auto stat = kBuffedStats.find(change.first);
        if (stat != kBuffedStats.end() && (change.second.given || change.second.taken))
        {
            maxima[stat->second] = change.second;
        }
    }
    if (!maxima.empty())
    {
        mHam.changeMaxima(maxima, sendUpdate);
    }
}

void CreatureObject::_changeAmounts(const AmountChanges& changes)
{
    _changeMaxima(changes, true);

    const std::map<uint32, int32> before = mSkillBonuses;
    _countSkillBonuses();
    if (before == mSkillBonuses)
    {
        return;
    }
    _skillModsChanged(true);
}

void CreatureObject::_countSkillBonuses()
{
    mSkillBonuses.clear();
    for (const Buff& buff : mBuffList)
    {
        for (const auto& amount : buff.amounts)
        {
            if (const uint32 mod = gSkillManager->getSkillModId(amount.first))
            {
                mSkillBonuses[mod] += amount.second;
            }
        }
    }
}

void CreatureObject::restoreBuff(const Buff& buff)
{
    mBuffList.push_back(buff);  // ends when its player is in the world (scheduleBuffs)
    for (const auto& amount : buff.amounts)
    {
        const auto stat = kBuffedStats.find(amount.first);
        if (stat != kBuffedStats.end())
        {
            mHam.restoreMaximum(stat->second, amount.second);
        }
    }
}

std::map<std::string, int32> CreatureObject::getOwed() const
{
    std::map<std::string, int32> owed;
    for (const auto& stat : kBuffedStats)
    {
        if (const int32 amount = mHam.getOwed(stat.second))
        {
            owed[stat.first] = amount;
        }
    }
    return owed;
}

void CreatureObject::setOwed(const std::map<std::string, int32>& owed)
{
    for (const auto& amount : owed)
    {
        const auto stat = kBuffedStats.find(amount.first);
        if (stat != kBuffedStats.end())
        {
            mHam.setOwed(stat->second, std::max(amount.second, 0));
        }
    }
}

void CreatureObject::buffsRestored(const std::vector<uint64>& over)
{
    AmountChanges ended;
    for (uint64 id : over)
    {
        const BuffList::iterator it = std::find_if(mBuffList.begin(), mBuffList.end(), [id] (const Buff& buff) { return buff.id == id; });
        for (const auto& amount : it->amounts)
        {
            ended[amount.first].Add(amount.second, 0);
        }
        mBuffList.erase(it);
    }
    _changeMaxima(ended, false);
    // the downers went on without him
    const uint64 now = Anh_Utils::Clock::getSingleton()->getLocalTime();
    for (Buff& buff : mBuffList)
    {
        const int64 left = static_cast<int64>(buff.ends) - static_cast<int64>(now);
        if (!buff.downer.HasBegun(left))
        {
            continue;
        }
        buff.icon = buff.downer.icon;
        AmountChanges changes;
        for (const auto& best : buff.downer.best)
        {
            const int32 amount = common::AmountInDowner(best.second, left, buff.downer);
            changes[best.first].Add(buff.amounts[best.first], amount);
            buff.amounts[best.first] = amount;
        }
        _changeMaxima(changes, false);
        const uint64 lowest = buff.ends - buff.downer.lasts + buff.downer.falls;
        const uint64 again = lowest > now ? lowest - now : gBuffManager->sickAgain();
        buff.sick = again && now + again < buff.ends ? now + again : 0;
    }
    _countSkillBonuses();
    prepareSkillMods();
    // whatever was saved, no pool holds more than it can
    mHam.capPools();
}

//=============================================================================

void CreatureObject::updateRaceGenderMask(bool female)
{
    // set race flag
    switch(mRaceId)
    {
    case 0:
        mRaceGenderMask |= 0x4;
        break;
    case 1:
        mRaceGenderMask |= 0x8;
        break;
    case 2:
        mRaceGenderMask |= 0x10;
        break;
    case 3:
        mRaceGenderMask |= 0x20;
        break;
    case 4:
        mRaceGenderMask |= 0x40;
        break;
    case 5:
        mRaceGenderMask |= 0x80;
        break;
    case 6:
        mRaceGenderMask |= 0x100;
        break;
    case 7:
        mRaceGenderMask |= 0x200;
        break;
    case 33:
        mRaceGenderMask |= 0x400;
        break;
    case 49:
        mRaceGenderMask |= 0x800;
        break;

    default:
        break;
    }

    // set gender flag
    if(female)
    {
        mRaceGenderMask |= 0x1;
    }
    else
    {
        mRaceGenderMask |= 0x2;
    }

    // set jedi flag
    if(PlayerObject* player = dynamic_cast<PlayerObject*>(this))
    {
        if(player->getJediState())
        {
            mRaceGenderMask |= 0x1000;
        }
    }
}
//gets called by the active Object of the statemanager
void CreatureObject::creatureActionStateUpdate()
{
	//gMessageLib->sendPostureAndStateUpdate(this);   
}
void CreatureObject::creaturePostureUpdate()
{
    this->getHam()->updateRegenRates();
    this->updateMovementProperties();
}

void CreatureObject::creatureLocomotionUpdate()
{
    this->getHam()->updateRegenRates();
    this->updateMovementProperties();
}

//=============================================================================
//
// incap
//
void CreatureObject::incap()
{
    // sanity check
    if (isIncapacitated() || isDead())
    {
        return;
    }

    if (this->getType() == ObjType_Player)
    {
        // first incap, update the initial time
        uint64 localTime = Anh_Utils::Clock::getSingleton()->getLocalTime();
        if(!mIncapCount)
        {
            mFirstIncapTime = localTime;
        }
        // reset the counter if the reset time has passed
        // (the combat rules' incap window, else the server's setting)
        int incapWindow = 0;
        if (!gCombatManager || !gCombatManager->rules().incapWindow(incapWindow) || incapWindow <= 0)
        {
            incapWindow = gWorldConfig->getIncapResetTime();
        }
        if(mIncapCount && (localTime - mFirstIncapTime) >= static_cast<uint64>(incapWindow) * 1000)
        {
            mIncapCount = 0;
            mFirstIncapTime = localTime;
        }
        /*
        if (mIncapCount != 0)
        {
        }
        */

        PlayerObject* player = dynamic_cast<PlayerObject*>(this);
        if (player)
        {
            player->disableAutoAttack();
            player->setCombatTargetId(0);
            player->getController()->clearCombatQueue();
            gTradeManager->abortTrade(player);
        }
        player->getOff();

        // advance incaps counter; the combat rules say whether this incap
        // kills and how long it lasts, else the server's settings do
        ++mIncapCount;
        bool incapKills = false;
        int incapSeconds = 0;
        if (!gCombatManager || !gCombatManager->rules().incap(mIncapCount, mHam.secondsToRecover(), incapKills, incapSeconds))
        {
            incapKills = mIncapCount >= (uint8)gWorldConfig->getConfiguration<uint32>("Player_Incapacitation",3);
            incapSeconds = gWorldConfig->getBaseIncapTime();
        }
        if(!incapKills)
        {
            // Cavaellin Creams, Starshine Surprise
            if (const int32 less = useBuffs("incap_recovery_eff"))
            {
                incapSeconds = std::max(1, static_cast<int>(common::PercentLess(incapSeconds, less) + 0.5));
                if (player)
                {
                    gMessageLib->SendSystemMessage(::common::OutOfBand("combat_effects", "incap_recovery", 0, 0, 0, less), player);
                }
            }

            // update the posture and locomotion
            // Clear the states before the posture blocks changes (as at death).
            states.unblock();
            states.clearAllStates();
            if (gCombatManager)
            {
                gCombatManager->statesCleared(getId());
            }
            LastingManager::markStates(this);
            gMessageLib->sendStateUpdate(this);
            gStateManager.setCurrentPostureState(this, CreaturePosture_Incapacitated);
            // out of the fight: off its attackers' lists, its own emptied (the
            // creatures that fought it stop; it was left in theirs before)
            leaveCombat(false);

            // send timer updates
            mCurrentIncapTime = static_cast<uint64>(incapSeconds) * 1000;
            gScriptEngine->raiseEvent(ScriptEvent("player_incapacitated", getId(), mLastHitBy));
            LOG(INFO) << "Player " << getId() << " incapacitated (" << static_cast<int>(mIncapCount) << " in the window) for " << incapSeconds << " s";
            gMessageLib->sendIncapTimerUpdate(this);
            if (player)
            {
                gMessageLib->SendSystemMessage(::common::OutOfBand("base_player", "victim_incapacitated"), player);
            }

            // schedule recovery event
            mIncapEnds = localTime + mCurrentIncapTime;
            mObjectController.addEvent(new IncapRecoveryEvent(),mCurrentIncapTime);

            // reset states
            mState = 0;

            // reset ham regeneration
            mHam.updateRegenRates();
            gWorldManager->removeCreatureHamToProcess(mHam.getTaskId());
            mHam.setTaskId(0);

            //updateMovementProperties();

            //gMessageLib->sendPostureAndStateUpdate(this);

            //if(PlayerObject* player = dynamic_cast<PlayerObject*>(this))
            //{
            //    gMessageLib->sendUpdateMovementProperties(player);
            //    gMessageLib->sendSelfPostureUpdate(player);
            //}
        }
        // we hit the max -> death
        else
        {
            die();
        }
    }
    else if (this->getType() == ObjType_Creature)	// A Creature.
    {
        die();
    }
    else
    {
        LOG(INFO) << "CreatureObject::incap Incapped unsupported type " <<  this->getType();
    }

}

//=============================================================================

void CreatureObject::die(uint64 killerId)
{
    // Only once: a script may kill somebody a player has just brought down (the tutorial's pirate and his grenade).
    // The damage is settled by then, and whose loot it is would be forgotten.
    if (isDead())
    {
        return;
    }

    const NPCObject* npc = dynamic_cast<NPCObject*>(this);
    PlayerObject* victim = dynamic_cast<PlayerObject*>(this);
    PlayerObject* last = victim ? dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(killerId ? killerId : mLastHitBy)) : NULL;
    gScriptEngine->raiseEvent(ScriptEvent("creature_died", getId(), killerId)
        .set("is_player", victim ? 1.0 : 0.0)
        .set("shares", victim ? victim->whoHurtHim() : std::string())
        .set("duel", last && areDueling(victim, last) ? 1.0 : 0.0)
        .set("last", static_cast<double>(last ? last->getId() : 0))
        .set("by", npc ? npc->whoHitIt() : std::string())
        .set("template", npc ? static_cast<double>(npc->getTemplateId()) : 0.0));

    mIncapCount			= 0;
    mCurrentIncapTime	= 0;
    mFirstIncapTime		= 0;

    gMessageLib->sendIncapTimerUpdate(this);

    if(PlayerObject* player = dynamic_cast<PlayerObject*>(this))
    {
        gMessageLib->SendSystemMessage(::common::OutOfBand("base_player", "victim_dead"), player);
        player->disableAutoAttack();
        player->getController()->clearCombatQueue();
        gTradeManager->abortTrade(player);
        // before the duel is over
        player->killedBy(dynamic_cast<CreatureObject*>(gWorldManager->getObjectById(killerId ? killerId : mLastHitBy)));
    }

    endAllBuffs(BuffEnd::Death);

    // reset ham regeneration
    mHam.updateRegenRates();
    gWorldManager->removeCreatureHamToProcess(mHam.getTaskId());
    mHam.setTaskId(0);

    updateMovementProperties();

    // Clear the states (combat and the rest) directly: incapacitation and
    // the Dead posture block every state change, so asking the state
    // manager was refused ("You cannot transition from this Action state")
    // and the corpse stayed in combat, unable to /peace.
    states.unblock();
    states.clearAllStates();
    if (gCombatManager)
    {
        gCombatManager->statesCleared(getId());
    }
    gLastingManager->clear(this);
    gMessageLib->sendStateUpdate(this);
    gStateManager.setCurrentPostureState(this, CreaturePosture_Dead);

    //gMessageLib->sendPostureAndStateUpdate(this);

    if(PlayerObject* player = dynamic_cast<PlayerObject*>(this))
    {
        /*gMessageLib->sendUpdateMovementProperties(player);
        gMessageLib->sendSelfPostureUpdate(player);*/

        // update duel lists
        player->clearDuelList();

        // update defender lists (we are dead: nobody fights us, we fight nobody)
        leaveCombat(true);

        // bring up the clone selection window: the player's stored clone
        // (bind) first, then every cloning facility on the planet, nearest
        // first, each named by its town and distance (as pre-CU: the
        // player chose where to clone, the stored clone at the top).
        ObjectSet facilities;
        BStringVector buildingNames;
        std::vector<BuildingObject*> buildings;

        // All of the planet's, as a player can die further than any search
        // range from one.
        if (BuildingObject* copy = gDungeonManager->copyAround(player))
        {
            facilities.insert(copy);    // the others are other people's
        }
        else
        {
            gWorldManager->getCloningFacilities(&facilities, player->getPreDesignatedCloningFacilityId());
        }

        const glm::vec3 position = player->getWorldPosition();
        std::vector<std::pair<float, BuildingObject*> > byDistance;
        BuildingObject* preDesignatedBuilding = NULL;
        for (Object* object : facilities)
        {
            BuildingObject* building = dynamic_cast<BuildingObject*>(object);
            if (!building || !building->getSpawnPoints()->size())
            {
                continue;
            }
            if (building->getId() == player->getPreDesignatedCloningFacilityId())
            {
                preDesignatedBuilding = building;
            }
            // one in a player city is only there for who has his clone stored in it, and isn't banned from it
            if (dynamic_cast<HouseObject*>(building))
            {
                if (gPlayerCities->isBannedAt(player->getId(), building->mPosition))
                {
                    preDesignatedBuilding = NULL;
                }
                continue;
            }
            byDistance.push_back(std::make_pair(glm::distance(position, building->mPosition), building));
        }
        std::sort(byDistance.begin(), byDistance.end(),
                  [] (const std::pair<float, BuildingObject*>& a, const std::pair<float, BuildingObject*>& b) { return a.first < b.first; });

        if (preDesignatedBuilding)
        {
            buildingNames.push_back("@base_player:revive_bind");
            buildings.push_back(preDesignatedBuilding);
        }

        for (const std::pair<float, BuildingObject*>& entry : byDistance)
        {
            std::string town = NpcManager::Instance()->nearestCityName(entry.second->mPosition, 500.0f);
            if (town.empty())
            {
                town = "Cloning Facility";
            }
            char label[160];
            if (entry.first < 1000.0f)
            {
                snprintf(label, sizeof(label), "%s (%d m)", town.c_str(), static_cast<int>(entry.first));
            }
            else
            {
                snprintf(label, sizeof(label), "%s (%.1f km)", town.c_str(), entry.first / 1000.0f);
            }
            if (entry.second == preDesignatedBuilding)
            {
                snprintf(label + strlen(label), sizeof(label) - strlen(label), " - stored clone");
            }
            buildingNames.push_back(label);
            buildings.push_back(entry.second);
        }

        if (byDistance.size())
        {
            // Save nearest building in case we need to clone when revive times out.
            player->saveNearestCloningFacility(byDistance.front().second);
        }

        if (buildings.size())
        {
            // Set up revive timer in case of user don't clone.
            const double minutes = gMedicManager->rules().figure("revive_minutes");
            gWorldManager->addPlayerObjectForTimedCloning(player->getId(), static_cast<uint64>((minutes > 0 ? minutes : 10) * 60000));
            gUIManager->createNewCloneSelectListBox(player,"cloneSelect","Select Clone Destination","Select clone destination",buildingNames,buildings,player);
        }
        else
        {
            DLOG(INFO) << "No cloning facility available ";
        }
    }
    else // if(CreatureObject* creature = dynamic_cast<CreatureObject*>(this))
    {
        // gMessageLib->sendUpdateMovementProperties(player);
        // gMessageLib->sendSelfPostureUpdate(player);

        // Who killed me
        // this->prepareCustomRadialMenu(this,0);

        //
        // The players who fought me.
        std::vector<uint64> opponents;
        for (uint64 defenderId : mDefenders)
        {
            if (dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(defenderId)))
            {
                opponents.push_back(defenderId);
            }
        }

        // update defender lists
        ObjectIDList::iterator defenderIt = mDefenders.begin();

        while(defenderIt != mDefenders.end())
        {
            // This may be optimized, but rigth now THIS code does the job.
            size_t before = mDefenders.size();
            this->makePeaceWithDefender(*defenderIt);
            if (mDefenders.size() == before)
            {
                // It stayed on the list: take it off here, or this loops for ever.
                mDefenders.erase(mDefenders.begin());
            }
            defenderIt = mDefenders.begin();
        }

        // A player with nobody left to fight leaves combat as with /peace:
        // without this, auto-attack and the combat target stayed and the
        // client stayed in combat mode (KNOWN_ISSUES #5i).
        for (uint64 opponentId : opponents)
        {
            PlayerObject* opponent = dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(opponentId));
            if (opponent && opponent->getDefenders()->empty())
            {
                opponent->setCombatTargetId(0);
                opponent->disableAutoAttack();
                gStateManager.endCombat(opponent);
                if (opponent->isConnected())
                {
                    gMessageLib->sendBaselinesCREO_6(opponent, opponent);
                    gMessageLib->sendEndBaselines(opponent->getPlayerObjId(), opponent);
                }
            }
        }

        // I'm dead. De-spawn after "loot-timer" has expired, if any.
        // 3-5 min.
        uint64 timeBeforeDeletion = (180 + (gRandom->getRand() % (int32)120)) * 1000;
        if (this->getCreoGroup() == CreoGroup_AttackableObject)
        {
            // timeBeforeDeletion = 2 * 1000;
            // Almost NOW!
            timeBeforeDeletion = 500;

            // Play the death-animation, if any.
            if (AttackableStaticNpc* staticNpc = dynamic_cast<AttackableStaticNpc*>(this))
            {
                staticNpc->playDeathAnimation();
            }
        }
        else if (this->getCreoGroup() == CreoGroup_Creature)
        {
            if (AttackableCreature* creature = dynamic_cast<AttackableCreature*>(this))
            {
                creature->unequipWeapon();

                // Give XP to the one(s) attacking me.
                // creature->updateAttackersXp();
            }
        }

        if (NPCObject* npc = dynamic_cast<NPCObject*>(this))
        {
            // Give XP to the one(s) attacking me.
            npc->updateAttackersXp(opponents.empty() ? 0 : opponents.front());
            gPetManager->killed(npc);

            // A lair in waves hears of the death now, not when the corpse goes.
            if (AttackableCreature* creature = dynamic_cast<AttackableCreature*>(npc))
            {
                // Its loot, into the corpse (LootManager).
                if (gLootManager && creature->hasLooter())
                {
                    gLootManager->dropLoot(creature);
                }
                if (gDroidManager)
                {
                    gDroidManager->killed(creature);
                }
                gBountyManager->died(creature);
                if (LairObject* lair = dynamic_cast<LairObject*>(gWorldManager->getObjectById(creature->getLairId())))
                {
                    lair->creatureDied(getId());
                }
            }
        }

        // Put this creature in the pool of delayed destruction.
        gWorldManager->addCreatureObjectForTimedDeletion(this->getId(), timeBeforeDeletion);
        // this->killEvent();
    }
}

//=============================================================================

void CreatureObject::addDefender(uint64 defenderId)
{
    ObjectIDList::iterator it = mDefenders.begin();

    while(it != mDefenders.end())
    {
        if((*it) == defenderId)
        {
            return;
        }

        ++it;
    }

    mDefenders.push_back(defenderId);
}


//=============================================================================

void CreatureObject::clearDefenders()
{
    if (mDefenders.size())
    {
        mDefenders.clear();
    }
}

//=============================================================================

// A player out of the fight (incapacitated, dead): it goes off its
// defenders' lists, they off its own (one clear-all delta); a defender with
// nobody left makes peace (a player: no target, no auto-attack). At death
// the pvp status is also sent anew (no longer hostile); an incapacitated
// player stays hostile (a duel goes on).
void CreatureObject::leaveCombat(bool updatePvp)
{
    PlayerObject* self = dynamic_cast<PlayerObject*>(this);
    bool hadDefenders = false;
    ObjectIDList::iterator defenderIt = mDefenders.begin();
    while (defenderIt != mDefenders.end())
    {
        if (CreatureObject* defenderCreature = dynamic_cast<CreatureObject*>(gWorldManager->getObjectById((*defenderIt))))
        {
            defenderCreature->removeDefenderAndUpdateList(this->getId());

            PlayerObject* defenderPlayer = dynamic_cast<PlayerObject*>(defenderCreature);
            if (updatePvp && self)
            {
                if (defenderPlayer)
                {
                    gMessageLib->sendUpdatePvpStatus(this, defenderPlayer);
                }
                // Defender not hostile to me any more.
                gMessageLib->sendUpdatePvpStatus(defenderCreature, self);
            }

            // if no more defenders, clear combat state
            if (!defenderCreature->getDefenders()->size())
            {
                if (defenderPlayer)
                {
                    defenderPlayer->setCombatTargetId(0);
                    defenderPlayer->disableAutoAttack();
                }
                gStateManager.endCombat(defenderCreature);
            }
        }
        defenderIt = mDefenders.erase(defenderIt);
        hadDefenders = true;
    }
    // and the clients hear it (the list went without a word before)
    if (hadDefenders)
    {
        gMessageLib->sendDefenderUpdate(this,4,0,0);
    }
}

//=============================================================================

void CreatureObject::removeAllDefender(void)
{
    // One clear-all: removing at 0, 1, 2... while the list shrinks took the
    // wrong entries out of the clients' lists.
    if (mDefenders.empty())
    {
        return;
    }
    mDefenders.clear();
    gMessageLib->sendDefenderUpdate(this,4,0,0);
}

//=============================================================================

void CreatureObject::removeDefenderAndUpdateList(uint64 defenderId)
{
    // Eruptor

    ObjectIDList::iterator it = mDefenders.begin();
    uint16 index = 0;
    while(it != mDefenders.end())
    {
        if ((*it) == defenderId)
        {
            gMessageLib->sendDefenderUpdate(this,0,index,defenderId);
            (void)mDefenders.erase(it);
            break;
        }
        index++;
        ++it;
    }
}

//=============================================================================
bool CreatureObject::setAsActiveDefenderAndUpdateList(uint64 defenderId)
{
    ObjectIDList::iterator it = mDefenders.begin();
    uint16 index = 0;
    bool valid = false;

    while(it != mDefenders.end())
    {
        if ((*it) == defenderId)
        {
            valid = true;
            break;
        }
        index++;
        ++it;
    }

    if (valid)
    {
        if (index != 0)
        {
            // Move the defender to top of list (the current target is the
            // first): out where it was, in at 0, as deltas to everyone who
            // sees us (the whole baseline went to the player alone before).
            (void)mDefenders.erase(it);
            mDefenders.push_front(defenderId);
            gMessageLib->sendDefenderUpdate(this,0,index,defenderId);
            gMessageLib->sendDefenderUpdate(this,1,0,defenderId);
        }
    }
    else
    {
        
    }
    return valid;
}


//=============================================================================

bool CreatureObject::checkDefenderList(uint64 defenderId)
{
    ObjectIDList::iterator it = mDefenders.begin();

    while(it != mDefenders.end())
    {
        if((*it) == defenderId)
        {
            return(true);
        }

        ++it;
    }

    return(false);
}

//=============================================================================

uint64 CreatureObject::getNearestDefender(void)
{
    uint64 defenederId = 0;
    float minLenght = FLT_MAX;

    ObjectIDList::iterator it = mDefenders.begin();

    while(it != mDefenders.end())
    {
        if((*it) != 0)
        {
            CreatureObject* defender = dynamic_cast<CreatureObject*>(gWorldManager->getObjectById((*it)));
            if (defender && !defender->isDead() && !defender->isIncapacitated())
            {
                float len = glm::distance(this->mPosition, defender->mPosition);
                if (len < minLenght)
                {
                    minLenght = len;
                    defenederId = (*it);
                }
            }
        }
        ++it;
    }

    return defenederId;
}

//=============================================================================
//
//	Get nearest defender, but sorting out the kind of objects that can't attack you, like lairs and swoops.
//
//

uint64 CreatureObject::getNearestAttackingDefender(void)
{
    uint64 defenederId = 0;
    float minLenght = FLT_MAX;

    ObjectIDList::iterator it = mDefenders.begin();

    while(it != mDefenders.end())
    {
        if((*it) != 0)
        {
            CreatureObject* defender = dynamic_cast<CreatureObject*>(gWorldManager->getObjectById((*it)));
            if (defender && !defender->isDead() && !defender->isIncapacitated())
            {
                if ((defender->getCreoGroup() == CreoGroup_Player) || (defender->getCreoGroup() == CreoGroup_Creature))
                {
                    float len = glm::distance(this->mPosition, defender->mPosition);
                    if (len < minLenght)
                    {
                        minLenght = len;
                        defenederId = (*it);
                    }
                }
            }
        }
        ++it;
    }

    return defenederId;
}


//=============================================================================

void CreatureObject::buildCustomization(uint16 customization[])
{
    uint8 len = 0x73;

    uint8* playerCustomization = new uint8[512];

    uint16 byteCount = 4; // 2 byte header + footer
    uint8 elementCount = 0;

    // get absolute bytecount(1 byte index + value)
    for(uint8 i = 1; i < len; i++)
    {
        if((customization[i] != 0))
        {
            if(customization[i] < 255)
                byteCount += 2;
            else
                byteCount += 3;

            elementCount++;
        }
    }
    //get additional bytes for female chest
    bool			female = false;
    PlayerObject*	player = dynamic_cast<PlayerObject*>(this);

    if(player)
        female = player->getGender();

    if(female)
    {
        //please note its 1 index with 2 attribute values!!!!
        byteCount += 1;
        elementCount++;

        for(uint8 i = 171; i < 173; i++)
        {
            if(customization[i] == 0)
                customization[i] = 511;

            if(customization[i] == 255)
                customization[i] = 767;

            if((customization[i] < 255)&&(customization[i] > 0))
                byteCount += 1;
            else
                byteCount += 2;
        }
    }

    // elements count
    playerCustomization[0] = 0x01;
    playerCustomization[1] = elementCount;

    uint16 j = 2;
    //get additional bytes for female chest
    if(female)
    {
        playerCustomization[j] = 171;
        j += 1;

        for(uint8 i = 171; i < 173; i++)
        {
            if((customization[i] < 255)&(customization[i] > 0))
            {
                playerCustomization[j] = (uint8)(customization[i] & 0xff);
                j += 1;
            }
            else
            {
                playerCustomization[j] = (uint8)(customization[i] & 0xff);
                playerCustomization[j+1] = (uint8)((customization[i] >> 8) & 0xff);
                j += 2;
            }

        }
    }



    // fill our string
    for(uint8 i = 1; i < len; i++)
    {
        if((customization[i] != 0))
        {
            playerCustomization[j] = i;

            if(customization[i] < 255)
            {
                playerCustomization[j+1] = (uint8)(customization[i] & 0xff);
                j += 2;
            }
            else
            {
                playerCustomization[j+1] = (uint8)(customization[i] & 0xff);
                playerCustomization[j+2] = (uint8)((customization[i] >> 8) & 0xff);
                j += 3;
            }
        }
    }

    // footer
    playerCustomization[j] = 0xff;
    playerCustomization[j+1] = 0x03;
    playerCustomization[j+2] = '\0';

    setCustomizationStr((int8*)playerCustomization);
}


//=============================================================================
//
//	Make peace with a creature or player.
//
//	This is the prefered method for creatures to handle peace.
//	Remove both themself and defender from each others defender list and eventually clear combat state and pvp status.
//

void CreatureObject::makePeaceWithDefender(uint64 defenderId)
{
    // Atempting a forced peace is no good.

    PlayerObject* attackerPlayer = dynamic_cast<PlayerObject*>(this);

    CreatureObject* defenderCreature = dynamic_cast<CreatureObject*>(gWorldManager->getObjectById(defenderId));
    // assert(defenderCreature)
    PlayerObject* defenderPlayer = NULL;
    if (defenderCreature)
    {
        defenderPlayer = dynamic_cast<PlayerObject*>(defenderCreature);
    }

    if (defenderPlayer)
    {
        if (attackerPlayer)
        {
            // Players do not make peace with other players.
            return;
        }
    }
    else if (!defenderCreature)
    {
        // Gone: just take it off my list. (Returning with an entry still
        // listed left die()'s "until the list is empty" loop going for ever.)
        this->removeDefenderAndUpdateList(defenderId);
        return;
    }
    // An npc (a battle: npcs fighting npcs) goes the common way below: each
    // off the other's list, and peace for whichever has no one left. It used
    // to return here with the npc still listed, and the zone hung at the
    // first battle death.

    // Remove defender from my list.
    if (defenderCreature)
    {
        this->removeDefenderAndUpdateList(defenderCreature->getId());
    }

    if (defenderPlayer)
    {
        // Update defender about attacker pvp status.
        gMessageLib->sendUpdatePvpStatus(this, defenderPlayer);
    }

    if (this->getDefenders()->size() == 0)
    {
        // I have no more defenders.
        if (attackerPlayer)
        {
            // Update player (my self) with the new status.
            gMessageLib->sendUpdatePvpStatus(this,attackerPlayer);
            // Nobody left to fight: the fight is over for the player too, its
            // auto-attack and queued attacks with it (else coming back in range
            // started it all again).
            attackerPlayer->disableAutoAttack();
            attackerPlayer->setCombatTargetId(0);
            attackerPlayer->getController()->clearCombatQueue();
        }
        else
        {
            // We are a npc, and we have no more defenders (for whatever reason).
            // Inform npc about this event.
            this->inPeace();
        }
        gStateManager.endCombat(this);
    }
    else
    {
        // gMessageLib->sendNewDefenderList(this);
    }
    // gMessageLib->sendNewDefenderList(this);


    if (defenderCreature)
    {
        // Remove us from defenders list.
        defenderCreature->removeDefenderAndUpdateList(this->getId());

        if (attackerPlayer)
        {
            // Update attacker about defender pvp status.
            gMessageLib->sendUpdatePvpStatus(defenderCreature, attackerPlayer);
        }

        if (defenderCreature->getDefenders()->size() == 0)
        {
            // He have no more defenders.

            if (defenderPlayer)
            {
                gMessageLib->sendUpdatePvpStatus(defenderCreature,defenderPlayer);
                defenderPlayer->disableAutoAttack();
                defenderPlayer->setCombatTargetId(0);
                defenderPlayer->getController()->clearCombatQueue();
            }
            else
            {
                // We are a npc, and we have no more defenders (for whatever reason).
                // Inform npc about this event.
                defenderCreature->inPeace();
            }
            gStateManager.endCombat(defenderCreature);
        }
        else
        {
            //gMessageLib->sendNewDefenderList(defenderCreature);
        }
        // gMessageLib->sendNewDefenderList(defenderCreature);
    }
}




uint32	CreatureObject::UpdatePerformanceCounter()
{
    return (uint32) gWorldManager->GetCurrentGlobalTick();
}

Object* CreatureObject::getTarget() const
{
    return gWorldManager->getObjectById(mTargetId);
}


//=============================================================================
//handles building custom radials
void CreatureObject::prepareCustomRadialMenu(CreatureObject* creatureObject, uint8 itemCount)
{

    return;
}

//=============================================================================
//handles the radial selection

void CreatureObject::handleObjectMenuSelect(uint8 messageType,Object* srcObject)
{

    if(PlayerObject* player = dynamic_cast<PlayerObject*>(srcObject))
    {
            
    }
}
//=============================================================================
// maps the incoming posture
//void CreatureObject::setLocomotionByPosture(uint32 posture)
//{
//    switch (posture)
//    {
//        case CreaturePosture_Upright: mLocomotion = CreatureLocomotion_Standing; break;
//        // not even sure if this is used.
//        case CreaturePosture_Crouched:
//        {
//            if(this->getCurrentSpeed() < this->getBaseAcceleration())
//                mLocomotion = CreatureLocomotion_CrouchWalking;
//            else
//                mLocomotion = CreatureLocomotion_CrouchSneaking;
//            break;
//        }
//        case CreaturePosture_Prone: mLocomotion = CreatureLocomotion_Prone; break;
//        case CreaturePosture_Sneaking: mLocomotion = CreatureLocomotion_Sneaking; break;
//        // is this used?
//        case CreaturePosture_Blocking: mLocomotion = CreatureLocomotion_Blocking; break;
//        // is this used?
//        case CreaturePosture_Climbing:
//        {
//                if(this->getCurrentSpeed() >0)
//                    mLocomotion = CreatureLocomotion_Climbing;
//                else
//                    mLocomotion = CreatureLocomotion_ClimbingStationary;
//                break;
//        }
//        case CreaturePosture_Flying: mLocomotion = CreatureLocomotion_Flying; break;
//        case CreaturePosture_LyingDown:	mLocomotion = CreatureLocomotion_LyingDown; break;
//        case CreaturePosture_Sitting: mLocomotion = CreatureLocomotion_Sitting; break;
//        case CreaturePosture_SkillAnimating: mLocomotion = CreatureLocomotion_SkillAnimating; break;
//        case CreaturePosture_DrivingVehicle: mLocomotion = CreatureLocomotion_DrivingVehicle; break;
//        case CreaturePosture_RidingCreature: mLocomotion = CreatureLocomotion_RidingCreature; break;
//        case CreaturePosture_KnockedDown: mLocomotion = CreatureLocomotion_KnockedDown; break;
//        case CreaturePosture_Incapacitated: mLocomotion = CreatureLocomotion_Incapacitated; break;
//        case CreaturePosture_Dead: mLocomotion = CreatureLocomotion_Dead; break;
//    }
//}
