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

#include "SquadLeader.h"

#include <algorithm>

#include "CombatManager.h"
#include "CreatureEnums.h"
#include "GroupManager.h"
#include "GroupObject.h"
#include "Ham.h"
#include "ObjectController.h"
#include "ObjectControllerCommandMap.h"
#include "ObjectControllerOpcodes.h"
#include "PetManager.h"
#include "PetObject.h"
#include "PlayerObject.h"
#include "SkillManager.h"
#include "SocialChatTypes.h"
#include "Weapon.h"
#include "WorldManager.h"
#include "Common/OutOfBand.h"
#include "Common/SquadRules.h"
#include "DatabaseManager/EachRow.h"
#include "MessageLib/MessageLib.h"
#include "Utils/clock.h"
#include "Utils/rand.h"

SquadLeader* SquadLeader::mSingleton = NULL;

bool burstForRetreat(PlayerObject* player, uint32 seconds);     // OCCommonHandlers.cpp

namespace
{
const size_t kLongestCall = 200;

// What is called out where nobody has set anything else. "The default message for squad leaders is 'Stay on target..'" and "I'll hold
// them off, you get out of here!" (swganh wiki, Steady Aim and Retreat); of the other two none is known.
const struct { const char* order; const wchar_t* text; } kCalls[] = {
    { "steadyaim", L"Stay on target..." },
    { "formup", L"" },
    { "boostmorale", L"" },
    { "retreat", L"I'll hold them off, you get out of here!" },
};

uint64 now()
{
    return Anh_Utils::Clock::getSingleton()->getLocalTime();
}

void say(PlayerObject* player, const char* table, const char* text)
{
    gMessageLib->SendSystemMessage(::common::OutOfBand(table, text), player);
}

bool canHear(PlayerObject* member)
{
    return member->isConnected() && !member->isDead();
}

} // namespace

//=============================================================================

void SquadLeader::Init(Database* database)
{
    if (!mSingleton)
    {
        mSingleton = new SquadLeader(database);
    }
}

SquadLeader::SquadLeader(Database* database) : mDatabase(database)
{
    eachRow(database, std::string("SELECT name, value FROM ") + database->galaxy() + ".squad_settings", [this] (const sql::ResultSet& row) {
        mRules.set(row.getString(1).c_str(), row.getDouble(2));
    });
    if (mRules.empty())
    {
        LOG(ERR) << "SquadLeader: no squad_settings (migration 355): the orders do nothing";
    }
}

//=============================================================================
//
// "The Squad Leader must be the leader of the group for this to work." "Ham costs of the ability are multiplied by the number of members in the
// group"; how much more for each nobody knew (swganh wiki). It works "as long as you are on the same planet as the Squad Leader".
//

std::vector<PlayerObject*> SquadLeader::_order(PlayerObject* leader, const ObjectControllerCmdProperties* command, const char* costs)
{
    std::vector<PlayerObject*> members;
    GroupObject* group = leader->getGroupId() ? gGroupManager->getGroupObject(leader->getGroupId()) : NULL;
    if (!leader->verifyAbility(command->mAbilityCrc) || mRules.empty())
    {
        say(leader, "cbt_spam", "no_ability");
        return members;
    }
    if (!group || group->getLeader() != leader->getId())
    {
        say(leader, "error_message", "not_group_leader");
        return members;
    }
    if (leader->isDead() || leader->isIncapacitated())
    {
        return members;
    }
    members.push_back(leader);
    for (PlayerObject* member : gGroupManager->getZoneMembers(group->getId()))
    {
        if (member != leader && canHear(member))
        {
            members.push_back(member);
        }
    }
    const std::string name = costs;
    const int size = static_cast<int>(members.size());
    const double more = mRules["cost_member"];
    if (!gCombatManager->payOrder(leader, common::SquadCost(mRules[(name + "_health").c_str()], more, size),
            common::SquadCost(mRules[(name + "_action").c_str()], more, size), common::SquadCost(mRules[(name + "_mind").c_str()], more, size)))
    {
        members.clear();
    }
    else
    {
        LOG(INFO) << "Squad leader " << leader->getId() << ": " << name << " for " << members.size();
    }
    return members;
}

//=============================================================================
//
// "any commands that /shout something can be used as often as you want, but the /shout will only happen every 30 seconds" (a squad leader,
// 2004).
//

void SquadLeader::_call(PlayerObject* leader, const std::string& order)
{
    const auto own = mCalls.find(std::make_pair(leader->getId(), order));
    std::wstring text = own != mCalls.end() ? own->second : L"";
    for (const auto& usual : kCalls)
    {
        text = own == mCalls.end() && order == usual.order ? usual.text : text;
    }
    uint64& last = mCalledAt[leader->getId()];
    if (text.empty() || (last && now() - last < static_cast<uint64>(mRules["call_seconds"] * 1000)))
    {
        return;
    }
    last = now();
    gMessageLib->SendSpatialChat(leader, text, NULL, 0, 0x32, kSocialChatShout);
}

void SquadLeader::setCall(PlayerObject* leader, const std::string& order, const std::wstring& typed)
{
    const std::wstring text = typed.substr(0, kLongestCall);
    mCalls[std::make_pair(leader->getId(), order)] = text;
    const std::string sql = std::string("REPLACE INTO ") + mDatabase->galaxy() + ".character_calls (character_id, command, call_text) VALUES (?, ?, ?)";
    std::string utf8;
    for (wchar_t letter : text)
    {
        const uint32 c = static_cast<uint32>(letter);
        if (c < 0x80)
        {
            utf8 += static_cast<char>(c);
        }
        else if (c < 0x800)
        {
            utf8 += static_cast<char>(0xC0 | (c >> 6));
            utf8 += static_cast<char>(0x80 | (c & 0x3F));
        }
        else
        {
            utf8 += static_cast<char>(0xE0 | ((c >> 12) & 0xF));
            utf8 += static_cast<char>(0x80 | ((c >> 6) & 0x3F));
            utf8 += static_cast<char>(0x80 | (c & 0x3F));
        }
    }
    mDatabase->executePreparedAsync(sql, {std::to_string(leader->getId()), order, utf8}, [] (DatabaseResult*) {});
    gMessageLib->SendSystemMessage(text.empty() ? std::wstring(L"You will give that order without a word.") : L"With that order you will shout: " + text, leader);
}

void SquadLeader::load(PlayerObject* player)
{
    const uint64 id = player->getId();
    mDatabase->executePreparedAsync(std::string("SELECT command, call_text FROM ") + mDatabase->galaxy() + ".character_calls WHERE character_id = ?",
        {std::to_string(id)}, [this, id] (DatabaseResult* result)
    {
        while (result && result->getResultSet() && result->getResultSet()->next() && gWorldManager->getObjectById(id))
        {
            const std::string utf8(result->getResultSet()->getString(2).c_str());
            std::wstring text;
            for (size_t i = 0; i < utf8.size(); )
            {
                const uint8 first = static_cast<uint8>(utf8[i]);
                const size_t more = first < 0x80 ? 0 : first < 0xE0 ? 1 : first < 0xF0 ? 2 : 3;
                uint32 letter = more == 0 ? first : first & (0x3F >> more);
                for (size_t k = 1; k <= more && i + k < utf8.size(); ++k)
                {
                    letter = (letter << 6) | (static_cast<uint8>(utf8[i + k]) & 0x3F);
                }
                text += more < 3 ? static_cast<wchar_t>(letter) : L'?';
                i += more + 1;
            }
            mCalls[std::make_pair(id, std::string(result->getResultSet()->getString(1).c_str()))] = text;
        }
    });
}

void SquadLeader::forget(uint64 playerId)
{
    mCalls.erase(mCalls.lower_bound(std::make_pair(playerId, std::string())), mCalls.lower_bound(std::make_pair(playerId + 1, std::string())));
    mCalledAt.erase(playerId);
}

//=============================================================================
//
// "Squad Leader %TT: %TO.", which "only works for your members in space, while you are in space, and your members on the ground, while you are on the
// ground". "%TT is a variable which will add the name of your current target" is the client's own work.
//

void SquadLeader::message(PlayerObject* leader, const std::wstring& text)
{
    const ObjectControllerCmdProperties* command = gObjControllerCmdPropertyMap[opOCserversysgroup];
    GroupObject* group = leader->getGroupId() ? gGroupManager->getGroupObject(leader->getGroupId()) : NULL;
    if (command && !leader->verifyAbility(command->mAbilityCrc))
    {
        say(leader, "cbt_spam", "no_ability");
        return;
    }
    if (!group || group->getLeader() != leader->getId())
    {
        say(leader, "error_message", "not_group_leader");
        return;
    }
    if (text.empty())
    {
        return;
    }
    const std::string name = leader->getFirstName().getAnsi();
    for (PlayerObject* member : gGroupManager->getZoneMembers(group->getId()))
    {
        if (member->isConnected())
        {
            gMessageLib->SendSystemMessage(::common::OutOfBand("squad_leader", "squad_leader_command", L"", std::wstring(name.begin(), name.end()), text), member);
        }
    }
}

//=============================================================================
//
// /steadyaim: "the members of the group will receive a To-Hit bonus on their next attack", "works for melee and ranged weapon uses (including heavy
// weapons)".
//

void SquadLeader::steadyAim(PlayerObject* leader, const ObjectControllerCmdProperties* command)
{
    const std::vector<PlayerObject*> members = _order(leader, command, "steady");
    if (members.empty())
    {
        return;
    }
    _call(leader, "steadyaim");
    const float bonus = static_cast<float>(mRules["steady_accuracy"] + leader->getSkillModValue(SMod_steadyaim));
    for (PlayerObject* member : members)
    {
        if (!member->isIncapacitated())
        {
            gCombatManager->steady(member, bonus, static_cast<float>(mRules["steady_seconds"]));
            say(member, "cbt_spam", "steadyaim_buff");
        }
    }
}

//=============================================================================
//
// /formup: "Does indeed clear dizzy and stunned; does not work on pets ... You cannot use this skill while dizzy, you can use it while stunned."
//

void SquadLeader::formUp(PlayerObject* leader, const ObjectControllerCmdProperties* command)
{
    if (leader->states.checkState(CreatureState_Dizzy))
    {
        say(leader, "error_message", "wrong_state");
        return;
    }
    const std::vector<PlayerObject*> members = _order(leader, command, "formup");
    if (members.empty())
    {
        return;
    }
    _call(leader, "formup");
    for (PlayerObject* member : members)
    {
        gCombatManager->endState(member, CreatureState_Dizzy);
        gCombatManager->endState(member, CreatureState_Stunned);
        say(member, "cbt_spam", "formup_buff");
    }
}

//=============================================================================
//
// /boostmorale: "balance out the primary ham pool wounds of themself and their team ... only the players, and it only affects primary stat pool wounds".
// Not of who is dead: his are paid for when he is cloned.
//

void SquadLeader::boostMorale(PlayerObject* leader, const ObjectControllerCmdProperties* command)
{
    const std::vector<PlayerObject*> members = _order(leader, command, "boost");
    if (members.empty())
    {
        return;
    }
    _call(leader, "boostmorale");
    for (uint8 bar : kMainPoolBars)
    {
        std::vector<int32> wounds, room;
        for (PlayerObject* member : members)
        {
            Ham* ham = member->getHam();
            wounds.push_back(ham->getPropertyValue(bar, HamProperty_Wounds));
            room.push_back(std::max(std::min(ham->getPropertyValue(bar, HamProperty_BaseHitpoints), ham->getPropertyValue(bar, HamProperty_MaxHitpoints)) - 1, 0));
        }
        const std::vector<int32> shares = common::ShareWounds(wounds, room);
        for (size_t i = 0; i < members.size(); ++i)
        {
            Ham* ham = members[i]->getHam();
            if (shares[i] > wounds[i])
            {
                ham->addWounds(bar, shares[i] - wounds[i]);
            }
            else if (shares[i] < wounds[i])
            {
                ham->updatePropertyValue(bar, HamProperty_Wounds, shares[i] - wounds[i]);
            }
        }
    }
    for (PlayerObject* member : members)
    {
        say(member, "cbt_spam", "boostmorale_buff");
    }
}

//=============================================================================
//
// /rally: "increases the state, ranged and melee defenses and accuracy to-hit bonus for the squad leader, pets, and players in their group ... for a total
// of 1 minute", "within 65 meters". It can fail (cbt_spam:rally_fail); how often nobody knew.
//

void SquadLeader::rally(PlayerObject* leader, const ObjectControllerCmdProperties* command)
{
    const std::vector<PlayerObject*> members = _order(leader, command, "rally");
    if (members.empty())
    {
        return;
    }
    if (gRandom->getRand() % 10000 >= common::SquadChance(mRules["rally_chance"], 0, mRules["chance_member"], static_cast<int>(members.size())) * 100)
    {
        say(leader, "cbt_spam", "rally_fail_single");
        gMessageLib->sendCombatSpam(leader, leader, 0, "cbt_spam", "rally_fail", NULL, 0, L"", false);
        return;
    }
    say(leader, "cbt_spam", "rally_success_single");
    gMessageLib->sendCombatSpam(leader, leader, 0, "cbt_spam", "rally_success", NULL, 0, L"", false);
    for (PlayerObject* member : members)
    {
        if (glm::distance(leader->getWorldPosition(), member->getWorldPosition()) > mRules["rally_range"] || member->isIncapacitated())
        {
            continue;
        }
        gCombatManager->rally(member, mRules);
        if (member != leader)
        {
            say(member, "cbt_spam", "rally_success_group_msg");
        }
        for (PetObject* pet : gPetManager->calledBy(member->getId()))
        {
            if (!pet->isDead() && !pet->isIncapacitated() && glm::distance(leader->getWorldPosition(), pet->getWorldPosition()) <= mRules["rally_range"])
            {
                gCombatManager->rally(pet, mRules);
            }
        }
    }
}

//=============================================================================
//
// /retreat: "a 20 second duration burst run given to all members of the group except for the squad leader and pets. This burst run does not count against
// their actual burst run timer". Who runs already doesn't run faster: the wiki calls that a bug.
//

void SquadLeader::retreat(PlayerObject* leader, const ObjectControllerCmdProperties* command)
{
    uint64& again = mRetreatAgain[leader->getId()];
    if (now() < again)
    {
        say(leader, "healing_response", "healing_must_wait");
        return;
    }
    const std::vector<PlayerObject*> members = _order(leader, command, "retreat");
    if (members.empty())
    {
        return;
    }
    again = now() + static_cast<uint64>(mRules["retreat_again"] * 1000);
    _call(leader, "retreat");
    for (PlayerObject* member : members)
    {
        if (member != leader && !member->isIncapacitated())
        {
            say(member, "cbt_spam", "retreat_buff");
            burstForRetreat(member, static_cast<uint32>(mRules["retreat_seconds"]));
        }
    }
}

//=============================================================================
//
// /volleyfire: "all group members with the exception of pets, heavy weapon users, and melee weapon users within attack range (64 meters) will substitute their
// next combat round to take a default shot at the target the Squad Leader has selected. They will then return to their previous targets." "All players,
// including the squad leader must be in combat".
//

void SquadLeader::volley(PlayerObject* leader, uint64 targetId, const ObjectControllerCmdProperties* command)
{
    CreatureObject* target = dynamic_cast<CreatureObject*>(gWorldManager->getObjectById(targetId ? targetId : leader->getCombatTargetId()));
    if (!target || !gCombatManager->canFight(leader, target) || !leader->states.checkState(CreatureState_Combat))
    {
        say(leader, "error_message", target ? "target_not_attackable" : "target_type_prohibited");
        return;
    }
    const std::vector<PlayerObject*> members = _order(leader, command, "volley");
    if (members.empty())
    {
        return;
    }
    if (gRandom->getRand() % 10000 >= common::SquadChance(mRules["volley_chance"], leader->getSkillModValue(SMod_volley), mRules["chance_member"],
            static_cast<int>(members.size())) * 100)
    {
        say(leader, "cbt_spam", "volley_fail_single");
        return;
    }
    say(leader, "cbt_spam", "volley_success_single");
    for (PlayerObject* member : members)
    {
        Weapon* weapon = dynamic_cast<Weapon*>(member->getEquipManager()->getEquippedObject(CreatureEquipSlot_Hold_Left));
        const uint32 group = weapon ? weapon->getGroup() : 0;
        if (!member->isIncapacitated() && member->states.checkState(CreatureState_Combat) && (group & (WeaponGroup_Rifle | WeaponGroup_Pistol | WeaponGroup_Carbine))
                && gCombatManager->canFight(member, target) && CombatManager::betweenBodies(member, target) <= mRules["volley_range"])
        {
            member->getController()->enqueueOwnCommand(opOCvolleyfireattack, target->getId(), "");
        }
    }
}

//=============================================================================
//
// "SL xp= (collective combat xp of group) x 2", "must be grouped and must also be the leader of the group" (swganh wiki, Squad Leader). He has to be there,
// as near as everybody who learns by it: our own choice.
//

void SquadLeader::learn(uint64 groupId, int32 combat, CreatureObject* at, float range)
{
    GroupObject* group = groupId && combat > 0 ? gGroupManager->getGroupObject(groupId) : NULL;
    PlayerObject* leader = group ? dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(group->getLeader())) : NULL;
    const ObjectControllerCmdProperties* command = gObjControllerCmdPropertyMap[opOCserversysgroup];
    if (!leader || !command || !leader->verifyAbility(command->mAbilityCrc) || !canHear(leader) || gGroupManager->getZoneMembers(groupId).size() < 2
            || glm::distance(leader->getWorldPosition(), at->getWorldPosition()) > range)
    {
        return;
    }
    gSkillManager->addExperience(XpType_squadleader, static_cast<int32>(combat * mRules["experience"]), leader);
}
