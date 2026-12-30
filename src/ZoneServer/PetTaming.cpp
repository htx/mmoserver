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

#include "PetManager.h"

#include "AttackableCreature.h"
#include "Companions.h"
#include "CompanionMenu.h"
#include "Datapad.h"
#include "Trade.h"
#include "Item.h"
#include "Inventory.h"
#include "ContainerManager.h"
#include "PlayerObject.h"
#include "ScoutManager.h"
#include "SkillManager.h"
#include "WorldManager.h"

#include "DatabaseManager/DatabaseResult.h"
#include "Utils/logger.h"
#include "Utils/rand.h"

#include <cppconn/resultset.h>

#include <ctime>

using pets::apart;
using pets::canAct;
using pets::happens;
using pets::now;
using pets::say;

namespace {
// "One of three things is going to happen after the player says 3 of these quotes" (swganh wiki, "Taming Process").
const int kLines = 3;
const uint32 kLineKinds = 5;		// hireling/hireling:taming_1 to taming_5
}

//=============================================================================
//
// Babies come out of lairs, and have a tenth of what the adults have.

bool PetManager::isBaby(uint64 kindId) const
{
    const PetKind* found = kind(kindId);
    return found && happens(found->babies * mRules["babies"]);
}

void PetManager::fitBaby(AttackableCreature* creature) const
{
    const PetKind* found = kind(creature->getTemplateId());
    if (!found)
    {
        creature->mIsBaby = false;
        return;
    }
    creature->setCL(static_cast<uint16>(common::PetLevel(found->level, 0)));
    creature->setScale(static_cast<float>(common::PetSize(found->size, mRules["baby_size"], 0)));
    creature->setFirstName((found->name + " (baby)").c_str());
    creature->mMinDamage = std::max(1, static_cast<int>(common::PetGrown(creature->mMinDamage, 0) + 0.5));
    creature->mMaxDamage = std::max(1, static_cast<int>(common::PetGrown(creature->mMaxDamage, 0) + 0.5));
    for (int bar = HamBar_Health; bar <= HamBar_Willpower; ++bar)
    {
        const int32 value = std::max(1, static_cast<int>(common::PetGrown(creature->getHam()->getPropertyValue(static_cast<uint8>(bar), HamProperty_BaseHitpoints), 0) + 0.5));
        creature->getHam()->setPropertyValue(static_cast<uint8>(bar), HamProperty_BaseHitpoints, value);
        creature->getHam()->setPropertyValue(static_cast<uint8>(bar), HamProperty_MaxHitpoints, value);
        creature->getHam()->setPropertyValue(static_cast<uint8>(bar), HamProperty_CurrentHitpoints, value);
    }
}

RadialMenuPtr PetManager::babyMenu(PlayerObject* player, AttackableCreature* baby) const
{
    if (!baby->mIsBaby || !player->verifyAbility(BString("tame").getCrc()) || apart(player, baby) > mRules["tame_range"] + 2.0)
    {
        return NULL;
    }
    // "You must have at least a 15% chance of taming a creature to get the taming menu option"
    const PetKind* found = kind(baby->getTemplateId());
    if (!found || mTamings.count(baby->getId()) || !common::CanTame(mRules, _keeperOf(player), baby->isAgressive(), baby->getCL(), found->level))
    {
        return NULL;
    }
    CompanionMenu menu;
    menu.add(radId_combatAttack);
    menu.add(radId_examine);
    menu.add(radId_petTame, "@pet/pet_menu:menu_tame");
    if (WildGoods::givesMilk(baby))
    {
        menu.add(radId_serverMenu2, "@pet/pet_menu:milk_me");
    }
    return menu.take();
}

//=============================================================================
//
// Taming.

const char* PetManager::_whyNotTame(PlayerObject* player, AttackableCreature* baby) const
{
    const PetKind* found = baby ? kind(baby->getTemplateId()) : NULL;
    if (!found || !baby->mIsBaby || baby->isDead() || baby->isIncapacitated())
    {
        return "sys_cant_tame";
    }
    const common::PetKeeper keeper = _keeperOf(player);
    if (!common::CanTame(mRules, keeper, baby->isAgressive(), baby->getCL(), found->level))
    {
        return "sys_lack_skill";
    }
    // "The tamed creature will in essence count as an active pet during the taming process"
    int out = 0, levels = baby->getCL();
    for (PetObject* pet : calledBy(player->getId()))
    {
        ++out;
        levels += pet->getCL();
    }
    if (out >= common::PetsCalled(keeper) || levels > keeper.level)
    {
        return "too_many_pets";
    }
    if (static_cast<int>(_devicesOf(player).size()) >= common::PetsStored(mRules, keeper) || !player->getDataPad() || !player->getDataPad()->getCapacity())
    {
        return "sys_too_many_stored";
    }
    return NULL;
}

void PetManager::tame(PlayerObject* player, uint64 targetId)
{
    AttackableCreature* baby = dynamic_cast<AttackableCreature*>(gWorldManager->getObjectById(targetId));
    if (!canAct(player) || player->checkIfMounted())
    {
        return;
    }
    if (!baby)
    {
        say(player, "target_not_creature", 0, "error_message");
        return;
    }
    // One at a time, and nobody else's.
    for (const auto& taming : mTamings)
    {
        if (taming.first == targetId || taming.second.player == player->getId())
        {
            say(player, "sys_cant_tame");
            return;
        }
    }
    if (const char* refusal = player->verifyAbility(BString("tame").getCrc()) ? _whyNotTame(player, baby) : "sys_lack_skill")
    {
        say(player, refusal, 0, strcmp(refusal, "too_many_pets") == 0 ? "error_message" : "pet/pet_menu");
        return;
    }
    if (apart(player, baby) > mRules["tame_range"])
    {
        say(player, "toofar", 0, "npc_reaction/flytext");
        return;
    }
    if (baby->isFighting() || baby->states.checkState(CreatureState_Combat))
    {
        say(player, "sys_cant_tame");
        return;
    }
    // "The creature's name will turn white, indicating that it is no longer attackable", and it stands still.
    baby->setCalm(true);
    baby->setTypeOptions(0);
    for (PlayerObject* watcher : *baby->getRegisteredWatchers())
    {
        gMessageLib->sendUpdateTypeOption(baby, watcher);
    }
    baby->faceTo(player);
    LOG(INFO) << player->getId() << " begins to tame " << targetId;
    mTamings[targetId] = Taming{player->getId(), now(), 0, false};
}

// It goes its way again, or for him.
void PetManager::_release(AttackableCreature* baby, PlayerObject* player, bool angry)
{
    if (!baby || baby->isDead())
    {
        return;
    }
    baby->setCalm(false);
    if (angry && player)
    {
        baby->taunt(player->getId());
    }
}

void PetManager::_processTaming(uint64 time)
{
    for (auto it = mTamings.begin(); it != mTamings.end();)
    {
        Taming& taming = it->second;
        PlayerObject* player = dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(taming.player));
        AttackableCreature* baby = dynamic_cast<AttackableCreature*>(gWorldManager->getObjectById(it->first));
        if (taming.waits && baby)
        {
            ++it;
            continue;
        }
        if (!player || !baby || !canAct(player) || baby->isDead())
        {
            _release(baby, NULL, false);
            it = mTamings.erase(it);
            continue;
        }
        if (apart(player, baby) > mRules["tame_reach"] && taming.said)
        {
            say(player, "taming_toofar", 0, "hireling/hireling");
            _release(baby, NULL, false);
            it = mTamings.erase(it);
            continue;
        }
        if (time < taming.at)
        {
            ++it;
            continue;
        }
        if (taming.said < kLines)
        {
            ++taming.said;
            taming.at = time + static_cast<uint64>(mRules["tame_line_seconds"] * 1000.0);
            gMessageLib->SendSpatialChat(player, ::common::OutOfBand("hireling/hireling", "taming_" + std::to_string(1 + gRandom->getRand() % kLineKinds)));
            ++it;
            continue;
        }

        const char* refusal = _whyNotTame(player, baby);
        const PetKind* found = kind(baby->getTemplateId());
        const common::PetKeeper keeper = _keeperOf(player);
        const bool vicious = baby->isAgressive();
        if (!refusal && happens(common::TameChance(mRules, vicious, vicious ? keeper.aggressive : keeper.peaceful, found->level)))
        {
            taming.waits = true;
            _tamed(player, baby);
            ++it;
            continue;
        }
        if (refusal)
        {
            say(player, refusal, 0, strcmp(refusal, "too_many_pets") == 0 ? "error_message" : "pet/pet_menu");
        }
        say(player, "taming_fail", 0, "hireling/hireling");
        gMessageLib->sendFlyText(baby, player, "npc_reaction/flytext", "fail", 204, 0, 0, 0);
        const bool angry = happens(mRules[vicious ? "tame_turns_aggressive" : "tame_turns_peaceful"]);
        LOG(INFO) << player->getId() << " fails to tame " << it->first << (angry ? ", it attacks" : "");
        it = mTamings.erase(it);
        _release(baby, player, angry);
    }
}

void PetManager::_tamed(PlayerObject* player, AttackableCreature* baby)
{
    const uint64 playerId = player->getId(), creatureId = baby->getId(), kindId = baby->getTemplateId();
    const PetKind* found = kind(kindId);
    mDatabase->executePreparedAsync(std::string("SELECT ") + mDatabase->galaxy() + ".sf_PetCreate(?, ?, ?, ?, ?)",
        {std::to_string(playerId), std::to_string(kindId), "", std::to_string(::time(NULL)), std::to_string(common::PetsStored(mRules, _keeperOf(player)))},
        [this, playerId, creatureId, found] (DatabaseResult* result)
    {
        const int64 made = result && result->getResultSet() && result->getResultSet()->next() ? result->getResultSet()->getInt64(1) : 0;
        LOG(INFO) << playerId << " has tamed " << creatureId << ": pet " << made;
        PlayerObject* player = dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(playerId));
        AttackableCreature* baby = dynamic_cast<AttackableCreature*>(gWorldManager->getObjectById(creatureId));
        mTamings.erase(creatureId);
        if (made <= 0)
        {
            if (player)
            {
                say(player, "sys_too_many_stored");
            }
            _release(baby, NULL, false);
            return;
        }
        if (player)
        {
            say(player, "taming_success", 0, "hireling/hireling");
            if (baby)
            {
                gMessageLib->sendFlyText(baby, player, "npc_reaction/flytext", "success", 0, 204, 0, 0);
            }
            gSkillManager->addExperience(XpType_creaturehandler, common::PetTeachingExperience(found->level), player);
        }
        _ask(playerId, "nr = ?", std::to_string(made), creatureId);
    });
}

//=============================================================================
//
// Clones. "Creature clones within non-CH limits, CL 10 are tamable by anyone"; "Fixed CHs being able to tame a BE pet higher level than they
// can control" (players' guide of February 2005; notes of publish 6).

void PetManager::tameClone(PlayerObject* player, Item* deed, uint64 kindId, bool aggressive)
{
    Inventory* inventory = player->getInventory();
    const PetKind* found = kind(kindId);
    if (!found || !player->getDataPad() || !inventory || deed->getParentId() != inventory->getId() || player->getTrade()->isOffered(deed) || !deed->hasAttribute("challenge_level"))
    {
        say(player, "sys_cant_tame");
        return;
    }
    const auto line = [deed] (const char* name) { return deed->hasAttribute(name) ? deed->getAttribute<std::string>(name) : std::string(); };
    const int level = atoi(line("challenge_level").c_str());
    const common::PetKeeper keeper = _keeperOf(player);
    if (!common::CanControl(mRules, keeper, aggressive, level, level))
    {
        say(player, "sys_lack_skill");
        return;
    }
    if (!hasRoom(player, 1))
    {
        say(player, "sys_too_many_stored");
        return;
    }

    // What differs from its kind: all of it. What one sees on the deed is what one gets; the figures are the server's own, so nothing in
    // them can be a separator.
    const std::string health = line("creature_health"), action = line("creature_action"), mind = line("creature_mind"), damage = line("creature_damage");
    const int most = atoi(health.c_str()), middle = (most + atoi(action.c_str()) + atoi(mind.c_str())) / 3;
    const size_t dash = damage.find('-');
    std::string own = "level=" + std::to_string(level) + ";creature_is_aggressive=" + std::to_string(aggressive) + ";pool_health=" + health + ";pool_action=" + action + ";pool_mind=" + mind
        + ";creature_ham_min=" + std::to_string(middle) + ";creature_ham_max=" + std::to_string(middle)
        + ";creature_strength=" + health + ";creature_constitution=" + health + ";creature_quickness=" + action + ";creature_stamina=" + action + ";creature_focus=" + mind + ";creature_willpower=" + mind
        + ";creature_damage_min=" + std::to_string(atoi(damage.c_str())) + ";creature_damage_max=" + std::to_string(dash != std::string::npos ? atoi(damage.c_str() + dash + 1) : atoi(damage.c_str()))
        + ";creature_attack=" + line("creature_attack") + ";creature_tohit=" + std::to_string(static_cast<int>(atof(line("creature_tohit").c_str()) * 100 + 0.5))
        + ";creature_damage_max_range=" + (line("dna_comp_ranged_attack") == "Yes" ? "64" : "4") + ";dependability=" + line("dna_comp_dependability") + ";armor_rating=" + line("armor_rating");
    for (const char* attack : {"spec_atk_1", "spec_atk_2"})
    {
        // the names of the creatures' own lines, or none
        own += std::string(";") + attack + "=" + AttackableCreature::specialAttackData(line(attack));
    }
    for (const auto& each : *deed->getAttributeMap())
    {
        const std::string name = gWorldManager->getAttributeKey(each.first).getAnsi();
        if (name.compare(0, 10, "cat_armor_") == 0)
        {
            own += ";" + name + "=" + each.second;
        }
    }

    const uint64 playerId = player->getId(), deedId = deed->getId();
    gContainerManager->removeObject(deed, inventory);		// out of his hands meanwhile
    mDatabase->executePreparedAsync(std::string("SELECT ") + mDatabase->galaxy() + ".sf_PetOfDeed(?, ?, ?, ?, ?, ?)",
        {std::to_string(deedId), std::to_string(playerId), std::to_string(kindId), own, std::to_string(::time(NULL)), std::to_string(common::PetsStored(mRules, keeper))},
        [this, playerId, deedId] (DatabaseResult* result)
    {
        const int64 made = result && result->getResultSet() && result->getResultSet()->next() ? result->getResultSet()->getInt64(1) : 0;
        LOG(INFO) << "Pet " << made << " of deed " << deedId << " for " << playerId;
        PlayerObject* player = dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(playerId));
        Object* deed = gWorldManager->getObjectById(deedId);
        if (made <= 0)
        {
            if (player && deed && player->getInventory())
            {
                player->getInventory()->addObjectSecure(deed);
                gContainerManager->createObjectToRegisteredPlayers(player->getInventory(), deed);
                say(player, made == -2 ? "sys_too_many_stored" : "sys_cant_tame");
            }
            else if (deed)
            {
                gWorldManager->destroyObject(deed);
            }
            return;
        }
        if (deed)
        {
            gWorldManager->destroyObject(deed);
        }
        _ask(playerId, "nr = ?", std::to_string(made), 0, true);
    });
}
