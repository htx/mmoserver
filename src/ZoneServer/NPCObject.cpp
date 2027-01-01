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

#include "FactionManager.h"
#include "NPCObject.h"

#include "Heightmap.h"
#include "CellObject.h"
#include "Common/ForceRules.h"
#include "GroupManager.h"
#include "LootManager.h"
#include "PlayerObject.h"
#include "SquadLeader.h"
#include "SkillManager.h"
#include "WorldManager.h"

#include "MessageLib/MessageLib.h"
#include "ScriptEngine/ScriptEngine.h"

#include "Utils/rand.h"

#include <algorithm>
#include <cassert>
#include <map>
#include <cfloat>

class DamageDealer
{
public:
    DamageDealer() {}
    ~DamageDealer() {}

    // private:
    uint64	mPlayerId = 0;
    uint64	mGroupId = 0;
    int32	mDamage = 0;
    float	mAggroPoints = 0;
};

//=============================================================================

NPCObject::NPCObject()
    : CreatureObject()
    , mLastConversationRequest(0)
    , mLastConversationTarget(0)
    , mSpeciesId(0)
    , mAiState(NpcIsDormant)
    , mAttackRange(64)
    , mBaseAggro(0)
    , mCellIdForSpawn(0)
    , mLootAllowedById(0)
    , mLootBestFighter(0)
    , mLootGroupId(0)
    , mNpcTemplateId(0)
    , mRespawnDelay(0)
    , mWeaponXp(0)
{
    mType = ObjType_NPC;
    mCreoGroup = CreoGroup_PersistentNpc;
}

//=============================================================================

NPCObject::~NPCObject()
{
    mDamageDealers.clear();
}

//=============================================================================
//
//	Returns a new random position given the rectangle of +- offsetX and +- offsetY.
//

glm::vec3 NPCObject::getRandomPosition(const glm::vec3& currentPos, int32 offsetX, int32 offsetZ) const
{
    glm::vec3 v(currentPos);

    // TODO: Validate map bounderies.
    v.x = (float)(v.x - (offsetX/2)) + gRandom->getRand() % (int)(offsetX+1);
    v.z = (float)(v.z - (offsetZ/2)) + gRandom->getRand() % (int)(offsetZ+1);

    v.y = this->getHeightAt2DPosition(v.x, v.z);

    /*
    if (Heightmap::isHeightmapCacheAvaliable())
    {
    	v.y = Heightmap::Instance()->getCachedHeightAt2DPosition(v.x, v.z);
    }
    else
    {
    	v.y = Heightmap::Instance()->getHeight(v.x, v.z );
    }
    if (v.y == FLT_MIN)
    {
    	assert(false);
    }
    */
    return v;
}

//=============================================================================
//
//	Retrieve the height for a given 2D x,z position.
//

float NPCObject::getHeightAt2DPosition(float xPos, float zPos, bool bestOffer) const
{
    if (!gHeightmap)
    {
        return mPosition.y;    // nothing but rooms here: whoever is outside of them stays as high as he is
    }
    float yPos = FLT_MIN;

    if (Heightmap::isHeightmapCacheAvaliable() && (gHeightmap->isHighResCache() || !bestOffer))
    {
        yPos = gHeightmap->getCachedHeight(xPos, zPos);
    }
    else
    {
        yPos = gHeightmap->getHeight(xPos, zPos);
    }
    if (yPos == FLT_MIN)
    {
        assert(false && "NPCObject::getCachedHeight unable to get height");
    }
    return yPos;
}


//=============================================================================
//
//	Set the direction of the npc.
//

void NPCObject::setDirection(float deltaX, float deltaZ)
{
    // Let's turn to the direction we are heading.
    float x = deltaX;
    float z = deltaZ;
    float h = sqrt(x*x + z*z);

    // if ((z/h) < 0.0)
    if ((z) < 0.0)
    {
        // if (x/h < 0.0)
        if (x < 0.0)
        {
            this->mDirection.w = static_cast<float>(cos((3.14159354 * 0.5) + 0.5f*acos(-z/h)));
            this->mDirection.y = static_cast<float>(sin((3.14159354 * 0.5) + 0.5f*acos(-z/h)));
        }
        else
        {
            this->mDirection.y = static_cast<float>(sin(0.5f*acos(z/h)));
            this->mDirection.w = static_cast<float>(cos(0.5f*acos(z/h)));
        }
    }
    else
    {
        this->mDirection.y = static_cast<float>(sin(0.5f*asin(x/h)));
        this->mDirection.w = static_cast<float>(cos(0.5f*acos(z/h)));
    }

    
	// send out position updates to known players
	if (this->getRegisteredWatchers()->empty())
	{
		return;
	}

	this->setInMoveCount(this->getInMoveCount() + 1);

	if (this->getParentId())
	{
		// We are inside a cell.
		gMessageLib->sendDataTransformWithParent053(this);
		gMessageLib->sendUpdateTransformMessageWithParent(this);
	}
	else
	{
		gMessageLib->sendDataTransform053(this);
		gMessageLib->sendUpdateTransformMessage(this);
	}
}

//=============================================================================
//
//	Move npc and update position in game world.
//

void NPCObject::moveAndUpdatePosition(void)
{
    glm::vec3 position(this->mPosition);

    if (!Heightmap::isHeightmapCacheAvaliable())
    {
        position += this->getPositionOffset();
    }
    else
    {
        // Testing to actually use a somewhat real height value.
        position.x += this->getPositionOffset().x;
        position.z += this->getPositionOffset().z;
        position.y = gHeightmap->getCachedHeight(position.x, position.z);
    }
    // send out position updates to known players
    this->updatePosition(this->getParentId(),position);

}


//=============================================================================
//
//	Set AI state.
//
void NPCObject::setAiState(NPCObject::Npc_AI_State state)
{
    mAiState = state;
}

//=============================================================================
//
//	Get AI state.
//
NPCObject::Npc_AI_State NPCObject::getAiState(void) const
{
    return mAiState;
}


//=============================================================================
//
//	Set a random direction.
//

void NPCObject::setRandomDirection(void)
{

    int64 ux = (int64)(gRandom->getRand() % (int32)201);	// 0 <= ux <= 200
    int64 uz = (int64)(gRandom->getRand() % (int32)201);	// 0 <= uz <= 200

    // Let's turn to the direction we are heading.
    float x = (float)(ux - 100);	// -100.0 <= x <= 100.0
    float z = (float)(uz - 100);	// -100.0 <= z <= 100.0

    float h = sqrt(x*x + z*z);

    // if ((z/h) < 0.0) h always positive.
    if (z < 0.0)
    {
        // if (x/h < 0.0) h always positive.
        if (x < 0.0)
        {
            this->mDirection.w = static_cast<float>(cos((3.14159354 * 0.5) + 0.5f*acos(-z/h)));
            this->mDirection.y = static_cast<float>(sin((3.14159354 * 0.5) + 0.5f*acos(-z/h)));
        }
        else
        {
            this->mDirection.y = sin(0.5f*acos(z/h));
            this->mDirection.w = cos(0.5f*acos(z/h));
        }
    }
    else
    {
        this->mDirection.y = sin(0.5f*asin(x/h));
        this->mDirection.w = cos(0.5f*acos(z/h));
    }
}

//=============================================================================
//
//	Track all that do damage to me.
//

void NPCObject::updateDamage(uint64 playerId, uint64 groupId, int32 damage, uint8 attackerPosture, float attackerDistance)
{

    // Players alone, player in group A, same player in group B, another player in group A...
    DamageDealer* damageDealer = NULL;
    DamageDealers::iterator it = mDamageDealers.begin();
    while (it != mDamageDealers.end())
    {
        if (((*it)->mPlayerId == playerId) && ((*it)->mGroupId == groupId))
        {
            // Already have this attacker in list. Let's update damage.
            (*it)->mDamage += damage;
            damageDealer = (*it);
            break;
        }
        it++;
    }

    if (it == mDamageDealers.end())
    {
        // Add this attacker.
        damageDealer = new DamageDealer();
        damageDealer->mPlayerId = playerId;
        damageDealer->mGroupId = groupId;
        damageDealer->mDamage = damage;
        damageDealer->mAggroPoints = 0;
        mDamageDealers.push_back(damageDealer);
    }

    // If attacker are within creature aggro range, give max aggro whatever attacker posture.
    if (damageDealer->mAggroPoints < 100.1)
    {
        // float aggroPoints = 4;		// This is max aggro you can get at one single occation when doing damage and be in range of the creature aggro.
        float aggroPoints = mBaseAggro;

        if (attackerDistance > this->getAttackRange())
        {
            // Attacker is outside attacking range.
            if (attackerPosture == CreaturePosture_Prone)
            {
                // aggroPoints = 2.5;
                aggroPoints *= 0.5625; // 0.75 * 0.75
            }
            else
            {
                aggroPoints *= 0.75;
            }

            if (attackerDistance <= 64.0)
            {
                if (attackerDistance < 32.0)
                {
                    aggroPoints /= 0.75;
                }
                else
                {
                    aggroPoints *= static_cast<float>(64.0 / attackerDistance);
                }
            }
        }
        damageDealer->mAggroPoints += aggroPoints;
    }
}

//=============================================================================
//
//	Track aggro made.
//

void NPCObject::updateAggro(uint64 playerId, uint64 groupId, uint8 attackerPosture)
{

    DamageDealer* damageDealer = NULL;
    DamageDealers::iterator it = mDamageDealers.begin();
    while (it != mDamageDealers.end())
    {
        if (((*it)->mPlayerId == playerId) && ((*it)->mGroupId == groupId))
        {
            // Already have this attacker in list. Let's update damage and weapon usage.
            damageDealer = (*it);
            break;
        }
        it++;
    }

    if (it == mDamageDealers.end())
    {
        // Add aggro for this attacker.
        damageDealer = new DamageDealer();
        damageDealer->mPlayerId = playerId;
        damageDealer->mGroupId = groupId;
        damageDealer->mDamage = 0;
        damageDealer->mAggroPoints = 0;
        mDamageDealers.push_back(damageDealer);
    }

    if ((attackerPosture == CreaturePosture_Incapacitated) || (attackerPosture == CreaturePosture_Dead))
    {
        damageDealer->mAggroPoints = 0;

        // Let's this player rebuild is aggro before we attack him again.
        /*
        if (this->mLairNeedAsssistanceWithId == playerId)
        {
        	this->mAsssistanceNeededWithId = 0;
        	this->mLairNeedAsssistanceWithId = 0;
        	this->mIsAssistingLair = false;
        }
        */
    }
    else
    {
        if (damageDealer->mAggroPoints < 100.1)
        {
            // This is max aggro you can get at one single occation by just be in range of the creature aggro.
            // Attacker have not yet attacked this creature.
            float aggroPoints;
            if (attackerPosture == CreaturePosture_Prone)
            {
                // aggroPoints = 1.5;
                aggroPoints = static_cast<float>(mBaseAggro * 0.5625);
            }
            else
            {
                aggroPoints = static_cast<float>(mBaseAggro * 0.75);
            }
            damageDealer->mAggroPoints += aggroPoints;
        }
    }
}

//=============================================================================
//
//	Attacker got aggro?
//

bool NPCObject::attackerHaveAggro(uint64 attackerId)
{
    bool aggro = false;
    float aggroPoints = 0;

    // Check all occurnaces, since switching between groups does not matter here.
    DamageDealers::iterator it = mDamageDealers.begin();
    while (it != mDamageDealers.end())
    {
        if (attackerId == (*it)->mPlayerId)
        {
            aggroPoints += (*it)->mAggroPoints;
        }
        if (aggroPoints > 100.0)
        {
            aggro = true;
            break;
        }
        it++;
    }
    return aggro;
}



//=============================================================================
//
//	It died: faction standing and experience for those who did the damage,
//	loot rights for the player or the group that did the most.
//

void NPCObject::updateAttackersXp(uint64 opponent)
{

    // The civil war: each player who damaged a side's NPC earns faction
    // standing in proportion to their share of the damage, if still around
    // (docs/FACTIONS.md).
    if (gFactionManager)
    {
        std::map<uint64, int32> damageByPlayer;
        int64 totalDamage = 0;
        for (DamageDealer* dealer : mDamageDealers)
        {
            if (dealer->mDamage > 0)
            {
                damageByPlayer[dealer->mPlayerId] += dealer->mDamage;
                totalDamage += dealer->mDamage;
            }
        }
        for (const auto& each : damageByPlayer)
        {
            PlayerObject* player = dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(each.first));
            if (player && totalDamage > 0 && this->checkRegisteredWatchers(player))
            {
                gFactionManager->awardKill(player, this, static_cast<float>(each.second) / static_cast<float>(totalDamage));
            }
        }
    }

    // Before the experience takes the shares.
    const bool byPlayers = mDamageShares.playersPart() * 100 >= (gLootManager ? gLootManager->playersShare() : 50)
        && mDamageShares.playersPart() > 0;
    const bool byNobody = mDamageShares.empty();
    _grantExperience();

    // Those whom other NPCs brought down carry nothing: at the battle sites they fall all the time while somebody
    // is near (KNOWN_ISSUES #162).
    if (!byPlayers)
    {
        // Killed by a script: the tutorial's pirate and his grenade, before anybody has hit him.
        if (byNobody)
        {
            mLootAllowedById = opponent;
        }
        return;
    }

    // The loot rights. If a player has made damage before or after he was a group member, that damage will not count
    // into the group damage. It will be added to his damage as an individual player.

    // Start with the easy part, get the individual players that have done the most damage.
    int32 topDamageByPlayer = 0;
    uint64 topPlayerId = 0;

    DamageDealers::iterator it = mDamageDealers.begin();
    while (it != mDamageDealers.end())
    {
        if ((*it)->mGroupId == 0)
        {
            if ((*it)->mDamage >= topDamageByPlayer)
            {
                topDamageByPlayer = (*it)->mDamage;
                topPlayerId = (*it)->mPlayerId;
            }
        }
        else
        {
            // This was damage dealt with someone grouped.
            updateGroupDamage(*it);
        }
        it++;
    }

    int32 topDamageByGroup = 0;
    uint64 groupTopId = 0;

    // We have to go through the group list now, and find out the group doing the most damage.
    DamageDealers::iterator groupIt = mDamageByGroups.begin();
    while (groupIt != mDamageByGroups.end())
    {
        if ((*groupIt)->mDamage >= topDamageByGroup)
        {
            topDamageByGroup = (*groupIt)->mDamage;
            groupTopId = (*groupIt)->mGroupId;
        }
        groupIt++;
    }

    // An individual player did the most damage, or a group.
    this->mLootAllowedById = topDamageByPlayer >= topDamageByGroup ? topPlayerId : groupTopId;

    int32 best = -1;
    for (const DamageDealer* dealer : mDamageDealers)
    {
        if (dealer->mGroupId && dealer->mGroupId == mLootAllowedById && dealer->mDamage > best)
        {
            best = dealer->mDamage;
            mLootBestFighter = dealer->mPlayerId;
        }
    }
}

std::string NPCObject::whoHitIt() const
{
    std::string ids;
    for (const DamageDealer* dealer : mDamageDealers)
    {
        if (dealer->mPlayerId && dealer->mDamage > 0)
        {
            ids += std::to_string(dealer->mPlayerId) + ' ';
        }
    }
    return ids;
}

//=============================================================================
//
//	Track all that do damage to me.
//

void NPCObject::updateGroupDamage(DamageDealer* damageDealer)
{
    DamageDealers::iterator it = mDamageByGroups.begin();
    while (it != mDamageByGroups.end())
    {
        if ((*it)->mGroupId == damageDealer->mGroupId)
        {
            // Already have this group as an attacker in list. Let's update damage.
            (*it)->mDamage += damageDealer->mDamage;
            break;
        }
        it++;
    }

    if (it == mDamageByGroups.end())
    {
        // Add this attacker.
        DamageDealer* groupDamageDealer = new DamageDealer();
        groupDamageDealer->mGroupId = damageDealer->mGroupId;
        groupDamageDealer->mDamage = damageDealer->mDamage;
        mDamageByGroups.push_back(groupDamageDealer);
    }
}


//=============================================================================
//
//	What bleeding and fire did, for the loot ("DoT damage is now tracked for loot
//	permissions", notes of 11 February 2004): for the group he hit it with last.
//

void NPCObject::updateLootDamage(uint64 playerId, int32 damage)
{
    for (auto it = mDamageDealers.rbegin(); it != mDamageDealers.rend(); ++it)
    {
        if ((*it)->mPlayerId == playerId)
        {
            (*it)->mDamage += damage;
            return;
        }
    }
    // It only got out of the way of his hit so far.
    if (playerId)
    {
        DamageDealer* dealer = new DamageDealer();
        dealer->mPlayerId = playerId;
        dealer->mDamage = damage;
        mDamageDealers.push_back(dealer);
    }
}

//=============================================================================
//
//	Damage just before it is applied, for the experience: only what the pool
//	still has to lose counts, and not what has healed since.
//

void NPCObject::creditDamage(uint64 playerId, uint32 xpType, const MainPools& damage)
{
    if (this->isDead())
    {
        return;
    }
    Ham* ham = this->getHam();
    int64 missing = 0;
    int32 taken = 0;
    // Lairs and other objects have only the one pool that can be hit.
    const size_t pools = getCreoGroup() == CreoGroup_AttackableObject ? 1 : damage.size();
    for (size_t i = 0; i < pools; ++i)
    {
        const int32 current = ham->getPropertyValue(kMainPoolBars[i], HamProperty_CurrentHitpoints);
        missing += std::max(ham->getPropertyValue(kMainPoolBars[i], HamProperty_MaxHitpoints) - current, 0);
        taken += std::min(damage[i], current);
    }
    mDamageShares.add(playerId, xpType, taken, missing);
}

//=============================================================================
//
//	Everybody who did damage gets that share of the experience, for the weapons
//	they did it with, in a group or not (docs/COMBAT.md, "Experience"). The
//	share of those who are gone, dead or too far away is lost.
//

void NPCObject::_grantExperience(void)
{
    // "Upped combat xp grant range to 80m" (Publish 3 notes, 8 October 2003).
    const float kGrantRange = 80.0f;

    // By their groups: a squad leader learns by what his people learn.
    std::map<uint64, int32> squads;
    for (uint64 playerId : mDamageShares.players())
    {
        PlayerObject* player = dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(playerId));
        if (!player || !player->isConnected() || player->isDead()
                || glm::distance(this->getWorldPosition(), player->getWorldPosition()) > kGrantRange)
        {
            continue;
        }

        const int32 percent = common::DamageShares::groupPercent(gGroupManager->getZoneMembers(player->getGroupId()).size());
        int32 total = 0;
        int32 combat = 0;
        int32 saber = 0;
        std::pair<uint32, int32> most(0, 0);
        for (const auto& earned : mDamageShares.experience(playerId, mWeaponXp, percent))
        {
            total += earned.second;
            most = earned.second > most.second ? std::pair<uint32, int32>(earned.first, earned.second) : most;
            if (earned.first == XpType_combat_general)
            {
                combat += earned.second;
                continue;
            }
            // No skill asks for what the lightsabers' own types get: a Jedi learns as a Jedi.
            if (earned.first >= XpType_combat_meleespecialize_onehandlightsaber && earned.first <= XpType_combat_meleespecialize_polearmlightsaber)
            {
                saber += earned.second;
                continue;
            }
            gSkillManager->addExperience(earned.first, earned.second, player);
        }
        // A tenth of what the weapons' types got is combat experience, besides
        // all of what weapons without a type did, and about a fifth of what a
        // lightsaber earned Jedi experience (docs/JEDI.md).
        gSkillManager->addExperience(XpType_combat_general, combat + (total - combat) / 10, player);
        if (player->getGroupId())
        {
            squads[player->getGroupId()] += combat + (total - combat) / 10;
        }
        gSkillManager->addExperience(XpType_jedi_general, static_cast<int32>(saber * common::kSaberExperience), player);
        LOG(INFO) << "Experience for " << playerId << " from " << this->getId() << ": " << total << " of " << mWeaponXp
                  << " at " << percent << "%";
        // for each who has earned something; `experience`: the kind most of it was
        if (total > 0)
        {
            gScriptEngine->raiseEvent(ScriptEvent("creature_killed", playerId, this->getId())
                .set("experience", std::string(most.first ? gSkillManager->getXPTypeById(most.first).getAnsi() : "")));
        }
    }
    for (const auto& squad : squads)
    {
        gSquadLeader->learn(squad.first, squad.second, this, kGrantRange);
    }
    mDamageShares.clear();
}

//=============================================================================
//
//	Returns true if target is allowed to loot.
//

bool NPCObject::allowedToLoot(uint64 targetId, uint64 groupId)
{
    if (!mLootAllowedById)
    {
        return false;
    }
    if (targetId == mLootAllowedById || groupId == mLootAllowedById)
    {
        return true;
    }
    // The group has broken up: the corpse would be nobody's.
    return targetId == mLootBestFighter && gGroupManager->getZoneMembers(mLootAllowedById).empty();
}

//=============================================================================

namespace {
// the client's "interesting" among an object's options
const uint32 kQuestSign = 0x800;
}

bool NPCObject::hasQuestSign() const
{
    return (getTypeOptions() & kQuestSign) != 0;
}

void NPCObject::setQuestSign(bool shown)
{
    if (shown == hasQuestSign())
    {
        return;
    }
    setTypeOptions(getTypeOptions() ^ kQuestSign);
    for (PlayerObject* player : *getRegisteredWatchers())
    {
        gMessageLib->sendUpdateTypeOption(this, player);
    }
}
