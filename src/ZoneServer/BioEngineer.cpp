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


#include "BioEngineer.h"

#include "AttackableCreature.h"
#include "CombatManager.h"
#include "CompanionObject.h"
#include "CompanionMenu.h"
#include "ContainerManager.h"
#include "Inventory.h"
#include "Item.h"
#include "ObjectControllerCommandMap.h"
#include "ObjectControllerOpcodes.h"
#include "ObjectFactory.h"
#include "PetManager.h"
#include "PlayerObject.h"
#include "ScoutManager.h"
#include "SkillManager.h"
#include "Trade.h"
#include "WorldManager.h"

#include "Common/LootRules.h"
#include "DatabaseManager/DatabaseResult.h"
#include "DatabaseManager/EachRow.h"
#include "MessageLib/MessageLib.h"
#include "Utils/logger.h"
#include "Utils/rand.h"
#include "Utils/Scheduler.h"

#include <cppconn/resultset.h>

#include <algorithm>
#include <ctime>

using pets::apart;
using pets::canAct;
using pets::happens;
using pets::now;

namespace {
const uint32 kNoviceEngineer = 357;
const uint32 kFamilyComponent = 13;
const uint64 kPeriod = 500;
const RadialIdentifier kMenu_Sample = radId_serverMenu1;		// the client has none of its own for it

double dice()
{
    return (gRandom->getRand() % 1000000) / 1000000.0;
}

void tell(const PlayerObject* player, const char* key)
{
    gMessageLib->SendSystemMessage(::common::OutOfBand("bio_engineer", key), player);
}

bool isEngineer(PlayerObject* player)
{
    return player && player->checkSkill(kNoviceEngineer);
}

// What the database makes a thing of: [{"name": ..., "value": ...}]. Names and values are the server's own.
std::string asJson(const common::DnaLines& lines)
{
    std::string text = "[";
    for (const auto& line : lines)
    {
        text += (text.size() > 1 ? ",{\"name\":\"" : "{\"name\":\"") + line.first + "\",\"value\":\"" + line.second + "\"}";
    }
    return text + "]";
}

common::DnaLines linesOfSample(const common::Dna& dna)
{
    common::DnaLines lines = common::LinesOf(dna);
    int specials = 0;
    for (int i = 0; i < common::kDnaResists; ++i)
    {
        specials |= dna.special[i] ? 1 << i : 0;
    }
    lines.push_back({"dna_special", std::to_string(specials)});		// unseen: "the system will not track effective or special resist for you"
    return lines;
}

int64 numberOf(DatabaseResult* result)
{
    return result && result->getResultSet() && result->getResultSet()->next() ? result->getResultSet()->getInt64(1) : 0;
}
}

BioEngineer* BioEngineer::mSingleton = NULL;

//=============================================================================

void BioEngineer::Init(Database* database)
{
    if (!mSingleton)
    {
        mSingleton = new BioEngineer(database);
    }
}

BioEngineer::BioEngineer(Database* database) : mDatabase(database)
{
    const std::string galaxy = std::string(database->galaxy()) + ".";
    eachRow(database, "SELECT name, value FROM " + galaxy + "dna_settings", [this] (const sql::ResultSet& row) {
        mRules.set(row.getString(1).c_str(), row.getDouble(2));
    });
    eachRow(database, "SELECT level, pools, damage, pool, hit FROM " + galaxy + "dna_levels", [this] (const sql::ResultSet& row) {
        common::DnaSettings::Level level;
        level.pools = row.getDouble(2);
        level.damage = row.getDouble(3);
        level.pool = row.getDouble(4);
        level.hit = row.getDouble(5);
        mRules.setLevel(row.getInt(1), level);
    });
    eachRow(database, "SELECT level, points FROM " + galaxy + "dna_experience", [this] (const sql::ResultSet& row) {
        mExperience[row.getInt(1)] = row.getInt(2);
    });
    eachRow(database, "SELECT deed, kind, least_level, aggressive, ranged FROM " + galaxy + "dna_skins", [this] (const sql::ResultSet& row) {
        Skin skin;
        skin.kind = row.getUInt64(2);
        skin.leastLevel = row.getInt(3);
        skin.aggressive = row.getInt(4) != 0;
        skin.ranged = row.getInt(5) != 0;
        if (!gPetManager->kind(skin.kind))
        {
            LOG(WARNING) << "BioEngineer: deed " << row.getUInt(1) << " is for " << skin.kind << ", which is no kind of pet";
            return;
        }
        mSkins[row.getUInt(1)] = skin;
    });
    eachRow(database, "SELECT c.*, n.stf_variable_id FROM " + galaxy + "dna_creatures c INNER JOIN " + galaxy + "non_persistent_npcs n ON n.id = c.kind", [this] (const sql::ResultSet& row) {
        common::Dna dna;
        for (int i = 0; i < common::kDnaStats; ++i)
        {
            dna.stats[i] = row.getDouble(common::DnaStatName(i));
        }
        const int specials = row.getInt("specials");
        for (int i = 0; i < common::kDnaResists; ++i)
        {
            dna.resists[i] = row.getInt(common::DnaResistName(i));
            dna.special[i] = (specials >> i & 1) != 0;
        }
        dna.armored = row.getInt("armored") != 0;
        dna.ranged = row.getInt("ranged") != 0;
        dna.attacks[0] = row.getString("attack_1").c_str();
        dna.attacks[1] = row.getString("attack_2").c_str();
        dna.source = row.getString("stf_variable_id").c_str();
        mCreatures[row.getUInt64("kind")] = dna;
    });
    if (mCreatures.empty() || mRules.empty())
    {
        LOG(ERR) << "BioEngineer: nothing can be sampled (has migration 352 run?)";
    }
    gWorldManager->getPlayerScheduler()->addTask(fastdelegate::MakeDelegate(this, &BioEngineer::_process), 7, kPeriod, NULL);
    LOG(INFO) << "BioEngineer: DNA of " << mCreatures.size() << " creatures, " << mSkins.size() << " clones";
}

const BioEngineer::Skin* BioEngineer::skinOf(uint32 deedType) const
{
    const auto found = mSkins.find(deedType);
    return found != mSkins.end() ? &found->second : NULL;
}

//=============================================================================
//
// Samples.

RadialMenuPtr BioEngineer::creatureMenu(PlayerObject* player, AttackableCreature* creature) const
{
    const bool sample = isEngineer(player) && ScoutManager::isAnimal(creature) && hasDna(creature->getTemplateId()) && !creature->masterId();
    const bool milk = player && WildGoods::givesMilk(creature);
    if (!sample && !milk)
    {
        return NULL;
    }
    CompanionMenu menu;
    menu.add(radId_combatAttack);
    menu.add(radId_examine);
    if (sample)
    {
        menu.add(kMenu_Sample, "@sui:harvest_dna");
    }
    if (milk)
    {
        menu.add(radId_serverMenu2, "@pet/pet_menu:milk_me");
    }
    return menu.take();
}

// A text of bio_engineer; NULL if it can go on.
const char* BioEngineer::_whyNot(PlayerObject* player, uint64 targetId) const
{
    if (!isEngineer(player))
    {
        return "harvest_dna_skill_too_low";
    }
    Object* target = gWorldManager->getObjectById(targetId);
    if (!target)
    {
        return "harvest_dna_need_target";
    }
    if (Item* deed = dynamic_cast<Item*>(target))
    {
        const bool his = skinOf(deed->getItemType()) && player->getInventory() && deed->getParentId() == player->getInventory()->getId() && !player->getTrade()->isOffered(deed);
        return his && deed->hasInternalAttribute("dna_profile") ? NULL : "harvest_dna_invalid_target";
    }
    if (dynamic_cast<CompanionObject*>(target))
    {
        return dynamic_cast<PetObject*>(target) ? "harvest_dna_target_pet" : "harvest_dna_invalid_target";
    }
    AttackableCreature* creature = dynamic_cast<AttackableCreature*>(target);
    if (!creature || !ScoutManager::isAnimal(creature) || !mCreatures.count(creature->getTemplateId()) || creature->masterId())
    {
        return "harvest_dna_invalid_target";
    }
    if (creature->isDead() || creature->isIncapacitated())
    {
        return "harvest_dna_target_corpse";
    }
    if (creature->mIsBaby)
    {
        return "harvest_dna_target_baby";
    }
    if (creature->isFighting() || creature->states.checkState(CreatureState_Combat))
    {
        return "harvest_dna_creature_in_combat";
    }
    if (CombatManager::betweenBodies(player, creature) > mRules["sample_reach"] || creature->getRootParent() != (creature->getParentId() ? player->getRootParent() : creature))
    {
        return "harvest_dna_out_of_range";
    }
    return NULL;
}

void BioEngineer::sample(PlayerObject* player, uint64 targetId)
{
    if (!canAct(player) || player->checkIfMounted() || player->states.checkState(CreatureState_Combat))
    {
        return;
    }
    for (const auto& sampling : mSamplings)
    {
        if (sampling.second.player == player->getId())
        {
            tell(player, "harvest_dna_already_harvesting");
            return;
        }
    }
    if (const char* why = mRules.empty() ? "harvest_dna_cant_harvest" : _whyNot(player, targetId))
    {
        tell(player, why);
        return;
    }
    // somebody else is at it
    if (mSamplings.count(targetId))
    {
        tell(player, "harvest_dna_cant_harvest");
        return;
    }
    const auto command = gObjControllerCmdPropertyMap.find(opOCsampledna);
    int32 health = 0, action = 0, mind = 0;
    if (command != gObjControllerCmdPropertyMap.end())
    {
        gCombatManager->flatCosts(player, command->second, health, action, mind);
    }
    if (!player->getHam()->checkMainPools(health, action, mind))
    {
        tell(player, "harvest_dna_attrib_too_low");
        return;
    }
    player->getHam()->updatePropertyValue(HamBar_Action, HamProperty_CurrentHitpoints, -action);
    player->getHam()->updatePropertyValue(HamBar_Mind, HamProperty_CurrentHitpoints, -mind);

    AttackableCreature* creature = dynamic_cast<AttackableCreature*>(gWorldManager->getObjectById(targetId));
    if (creature)
    {
        // "Made creatures that are being sampled from not attackable while sampling occurs" (notes of publish 3)
        creature->setCalm(true);
        creature->setTypeOptions(0);
        for (PlayerObject* watcher : *creature->getRegisteredWatchers())
        {
            gMessageLib->sendUpdateTypeOption(creature, watcher);
        }
    }
    gMessageLib->sendCreatureAnimation(player, BString("heal_other"));
    tell(player, "harvest_dna_begin_harvest");
    LOG(INFO) << player->getId() << " begins to sample " << targetId;
    mSamplings[targetId] = Sampling{player->getId(), now() + static_cast<uint64>(mRules["sample_seconds"] * 1000.0), creature == NULL, false};
}

void BioEngineer::_release(uint64 creatureId)
{
    AttackableCreature* creature = dynamic_cast<AttackableCreature*>(gWorldManager->getObjectById(creatureId));
    if (creature && !creature->isDead())
    {
        creature->setCalm(false);
    }
}

bool BioEngineer::_process(uint64 callTime, void* ref)
{
    const uint64 time = now();
    for (auto it = mSamplings.begin(); it != mSamplings.end();)
    {
        const uint64 targetId = it->first;
        const Sampling sampling = it->second;
        PlayerObject* player = dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(sampling.player));
        const bool gone = !canAct(player) || !gWorldManager->getObjectById(targetId);
        if (sampling.waits || (!gone && time < sampling.ends))
        {
            ++it;
            continue;
        }
        it = mSamplings.erase(it);
        if (!sampling.isDeed)
        {
            _release(targetId);
        }
        if (gone)
        {
            continue;
        }
        if (const char* why = _whyNot(player, targetId))
        {
            tell(player, why);
            continue;
        }
        if (Item* deed = dynamic_cast<Item*>(gWorldManager->getObjectById(targetId)))
        {
            _takeOfDeed(player, deed);
            it = mSamplings.begin();		// it waits in the list again
        }
        else
        {
            _take(player, dynamic_cast<AttackableCreature*>(gWorldManager->getObjectById(targetId)));
        }
    }
    for (auto it = mTaken.begin(); it != mTaken.end();)
    {
        AttackableCreature* creature = dynamic_cast<AttackableCreature*>(gWorldManager->getObjectById(it->first));
        it = creature && !creature->isDead() ? std::next(it) : mTaken.erase(it);
    }
    return true;
}

int BioEngineer::_experience(int level) const
{
    const auto above = mExperience.lower_bound(level);
    return above != mExperience.end() ? above->second : mExperience.empty() ? 0 : std::prev(above)->second;
}

// First whether he gets one, then whether the creature survives that, then whether it is angry ("DNA Sampling Events", swganh wiki).
void BioEngineer::_take(PlayerObject* player, AttackableCreature* creature)
{
    const int skill = player->getSkillModValue(SMod_dna_harvesting), level = creature->getCL();
    int& before = mTaken[creature->getId()];
    // "If a player's inventory is full when attempting to sample, the sample event will always fail."
    const bool success = player->getInventory()->checkCapacity(1, player, false) && happens(common::DnaSampleChance(mRules, skill, level));
    const bool dies = success && happens(common::DnaDeathChance(mRules, skill, before));
    const bool angry = !dies && happens(common::DnaAngerChance(mRules, skill, before));
    LOG(INFO) << player->getId() << (success ? " samples " : " fails to sample ") << creature->getId() << " (level " << level << ", " << before << " before)" << (dies ? ", it dies" : angry ? ", it attacks" : "");
    ++before;
    if (success)
    {
        const common::Dna sample = common::DnaSampleOf(mRules, mCreatures[creature->getTemplateId()], common::RollDnaQuality(skill, dice), dice);
        const uint64 playerId = player->getId();
        const int points = _experience(level);
        mDatabase->executePreparedAsync(std::string("SELECT ") + mDatabase->galaxy() + ".sf_ThingWithLines(?, ?, ?, ?)",
            {std::to_string(kFamilyComponent), std::to_string(static_cast<int>(mRules["sample_item"]) + sample.quality), std::to_string(player->getInventory()->getId()), asJson(linesOfSample(sample))},
            [this, playerId, points] (DatabaseResult* result) { _deliver(playerId, numberOf(result), points); });
    }
    else
    {
        tell(player, "harvest_dna_failed");
    }
    if (dies)
    {
        _die(creature, player);
    }
    else if (angry)
    {
        gMessageLib->sendFlyText(creature, "npc_reaction/flytext", "threaten", 204, 0, 0, 0);
        creature->taunt(player->getId());
    }
}

// Nobody has killed it: no experience, and "players cannot extract resources from it".
void BioEngineer::_die(AttackableCreature* creature, PlayerObject* player)
{
    gMessageLib->SendSystemMessage(::common::OutOfBand("bio_engineer", "harvest_dna_creature_killed", 0, creature->getId(), 0), player);
    creature->setHarvestedBy(0);
    gCombatManager->applyDamage(creature, "health", creature->getHam()->getPropertyValue(HamBar_Health, HamProperty_MaxHitpoints) * 2, 0, 0);
}

void BioEngineer::_deliver(uint64 playerId, int64 made, int experience)
{
    PlayerObject* player = dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(playerId));
    if (made <= 0)
    {
        LOG(ERR) << "Sample for " << playerId << " wasn't made (" << made << ")";
        if (player)
        {
            tell(player, "harvest_dna_failed");
        }
        return;
    }
    // Who has left finds it in his inventory next time.
    if (player && player->getInventory())
    {
        gObjectFactory->createIteminInventory(player->getInventory(), static_cast<uint64>(made), TanGroup_Item);
        tell(player, "harvest_dna_succeed");
        gSkillManager->addExperience(XpType_bio_engineer_dna_harvesting, experience, player);
    }
}

// "When a player samples a pet deed and fails to collect a sample, the pet deed will instantly be destroyed", "a master can usually get
// 3 to 6 samples from a clone before it dies". The database makes the one and takes the other in one step.
void BioEngineer::_takeOfDeed(PlayerObject* player, Item* deed)
{
    common::Dna clone;
    std::map<std::string, std::string> lines;
    for (const auto& line : *deed->getAttributeMap())
    {
        lines[gWorldManager->getAttributeKey(line.first).getAnsi()] = line.second;
    }
    common::UnpackDna(deed->getInternalAttribute<std::string>("dna_profile"), &clone);
    for (int i = 0; i < common::kDnaResists; ++i)
    {
        const std::string kind = std::string(".armor_eff_") + common::DnaResistName(i);
        const auto special = lines.find("cat_armor_special_protection" + kind), plain = lines.find("cat_armor_effectiveness" + kind);
        clone.resists[i] = lines.count("cat_armor_vulnerability" + kind) ? -99 : atoi((special != lines.end() ? special->second : plain != lines.end() ? plain->second : "0").c_str());
    }
    clone.armored = lines["armor_rating"] == "Light";
    clone.ranged = lines["dna_comp_ranged_attack"] == "Yes";
    for (int i = 0; i < 2; ++i)
    {
        const std::string attack = lines[i ? "spec_atk_2" : "spec_atk_1"];
        clone.attacks[i] = attack == "---" ? "" : attack;
    }
    clone.source = "";
    for (double& stat : clone.stats)
    {
        stat *= mRules["clone_quality"];
    }

    const int skill = player->getSkillModValue(SMod_dna_harvesting);
    const bool success = player->getInventory()->checkCapacity(1, player, false) && happens(common::DnaSampleChance(mRules, skill, atoi(lines["challenge_level"].c_str())));
    const bool dies = !success || happens(common::DnaDeathChance(mRules, skill, 0));
    const common::Dna sample = common::DnaSampleOf(mRules, clone, common::RollDnaQuality(skill, dice), dice);
    const uint64 playerId = player->getId(), deedId = deed->getId();
    const PetKind* kind = gPetManager->kind(skinOf(deed->getItemType())->kind);
    std::string name = kind ? kind->name : "";
    name.erase(0, name.compare(0, 2, "a ") == 0 ? 2 : name.compare(0, 3, "an ") == 0 ? 3 : 0);		// the text says "the %TT"
    LOG(INFO) << playerId << (success ? " samples deed " : " fails to sample deed ") << deedId << (dies ? ", it is gone" : "");
    mSamplings[deedId] = Sampling{playerId, now(), true, true};
    if (dies)
    {
        gContainerManager->removeObject(deed, player->getInventory());		// out of his hands meanwhile
    }
    mDatabase->executePreparedAsync(std::string("SELECT ") + mDatabase->galaxy() + ".sf_DnaOfDeed(?, ?, ?, ?, ?)",
        {std::to_string(deedId), std::to_string(playerId), std::to_string(success ? static_cast<int>(mRules["sample_item"]) + sample.quality : 0), success ? asJson(linesOfSample(sample)) : "[]", std::to_string(dies)},
        [this, playerId, deedId, success, dies, name] (DatabaseResult* result)
    {
        mSamplings.erase(deedId);
        const int64 made = numberOf(result);
        if (Object* deed = dies ? gWorldManager->getObjectById(deedId) : NULL)
        {
            gWorldManager->destroyObject(deed);
        }
        PlayerObject* player = dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(playerId));
        if (success)
        {
            _deliver(playerId, made, static_cast<int>(mRules["sample_deed_points"]));
        }
        else if (player)
        {
            tell(player, "harvest_dna_failed");
        }
        if (dies && player)
        {
            gMessageLib->SendSystemMessage(::common::OutOfBand("bio_engineer", "harvest_dna_creature_killed", L"", std::wstring(name.begin(), name.end()), L""), player);
        }
    });
}

//=============================================================================
//
// Deeds of clones: "essentially deeds for creatures that can be tamed by anyone with the proper skills, much like droid deeds".

RadialMenuPtr BioEngineer::deedMenu(PlayerObject* player, Item* deed) const
{
    CompanionMenu menu;
    menu.add(radId_petTame, "@pet/pet_menu:menu_tame");
    if (isEngineer(player))
    {
        menu.add(kMenu_Sample, "@sui:harvest_dna");
    }
    menu.add(radId_examine);
    menu.add(radId_itemDestroy);
    return menu.take();
}

void BioEngineer::deedChosen(PlayerObject* player, Item* deed, uint32 item)
{
    if (!canAct(player))
    {
        return;
    }
    if (item == kMenu_Sample)
    {
        sample(player, deed->getId());
    }
    else if ((item == radId_petTame || item == radId_itemUse) && !mSamplings.count(deed->getId()))
    {
        _tame(player, deed);
    }
}

void BioEngineer::_tame(PlayerObject* player, Item* deed)
{
    const Skin* skin = skinOf(deed->getItemType());
    if (skin)
    {
        gPetManager->tameClone(player, deed, skin->kind, skin->aggressive);
    }
}
