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

#include "SkillManager.h"
#include "ForceManager.h"
#include "VisibilityManager.h"
#include "GroupManager.h"
#include "Trade.h"
#include "WorldManager.h"


#include "Utils/logger.h"

#include "CreatureObject.h"
#include "PlayerObject.h"
#include "UIManager.h"
#include "MessageLib/MessageLib.h"
#include "ScriptEngine/ScriptEngine.h"
#include "DatabaseManager/Database.h"
#include "DatabaseManager/DatabaseResult.h"
#include "DatabaseManager/DataBinding.h"

//======================================================================================================================

bool			SkillManager::mInsFlag = false;
SkillManager*	SkillManager::mSingleton = NULL;

namespace
{
// "To be eligible for the Jedi Padawan trials, you must have six complete Force Sensitive branches" (client, jedi_trials), and
// "the Jedi requirement of six complete skill branches" (jedi_spam).
const int kBranches = 6;
}

//======================================================================================================================

SkillManager::SkillManager(Database* database)
    : mDBAsyncPool(sizeof(SMAsyncContainer))
    , mDatabase(database)
    , mLoadCounter(0)
    , mTotalLoadCount(4)
{
    /*mSkillList.reserve(mDatabase->GetCount("skills"));
    mSkillModList.reserve(mDatabase->GetCount("skillmods"));
    mSkillCommandList.reserve(mDatabase->GetCount("skillcommands"));
    mXpTypeList.reserve(mDatabase->GetCount("xp_types"));
    mSkillInfoList.reserve(mDatabase->GetCount("skills_description"));*/

    // load skillmods
    //gLogger->log(LogManager::DEBUG,"Start Loading Skill Mods.");
    mDatabase->executeSqlAsync(this,new(mDBAsyncPool.ordered_malloc()) SMAsyncContainer(SMQuery_SkillMods),"SELECT * FROM %s.skillmods ORDER BY skillmod_id",mDatabase->galaxy());
    

    // load skillcommands
    //gLogger->log(LogManager::DEBUG,"Start Loading Skill Commands.");
    mDatabase->executeSqlAsync(this,new(mDBAsyncPool.ordered_malloc()) SMAsyncContainer(SMQuery_SkillCommands),"SELECT * FROM %s.skillcommands ORDER BY id",mDatabase->galaxy());
    

    // load xp types
    //gLogger->log(LogManager::DEBUG,"Start Loading Skill XP Types.");
    mDatabase->executeSqlAsync(this,new(mDBAsyncPool.ordered_malloc()) SMAsyncContainer(SMQuery_XpTypes),"SELECT * FROM %s.xp_types ORDER BY id",mDatabase->galaxy());
    

    // load skills
    //gLogger->log(LogManager::DEBUG,"Start Loading Skills.");
    mDatabase->executeSqlAsync(this,new(mDBAsyncPool.ordered_malloc()) SMAsyncContainer(SMQuery_Skills),"SELECT * FROM %s.skills ORDER BY skill_id",mDatabase->galaxy());
    

    // load extended skill information (tex)
    DLOG(INFO) << "Start Loading Skill Descriptions.";
    mDatabase->executeSqlAsync(this,new(mDBAsyncPool.ordered_malloc()) SMAsyncContainer(SMQuery_SkillDescriptions),"SELECT * FROM %s.skills_description ORDER BY skill_id",mDatabase->galaxy());
    
}

//======================================================================================================================

SkillManager* SkillManager::Init(Database* database)
{
    if(mInsFlag == false)
    {
        mSingleton = new SkillManager(database);
        mInsFlag = true;
        return mSingleton;
    }
    else
        return mSingleton;
}

//======================================================================================================================

SkillManager::~SkillManager()
{
    SkillList::iterator it = mSkillList.begin();
    while(it != mSkillList.end())
    {
        delete(*it);
        it = mSkillList.erase(it);
    }

    mInsFlag = false;
    mSingleton = NULL;
}

//======================================================================================================================

void SkillManager::handleDatabaseJobComplete(void* ref,DatabaseResult* result)
{

    SMAsyncContainer* asyncContainer = reinterpret_cast<SMAsyncContainer*>(ref);

    switch(asyncContainer->mQueryType)
    {
    case SMQuery_SkillMods:
    {
        SMQueryContainer skillMod;
        DataBinding* binding = mDatabase->createDataBinding(2);
        binding->addField(DFT_uint32,offsetof(SMQueryContainer,mInt),4,0);
        binding->addField(DFT_string,offsetof(SMQueryContainer,mName),64,1);

        uint64 count = result->getRowCount();
        mSkillModList.reserve((uint32)count);
        for(uint64 i = 0; i < count; i++)
        {
            result->getNextRow(binding,&skillMod);
            mSkillModList.push_back(skillMod.mName);
        }

        mDatabase->destroyDataBinding(binding);
        LOG(INFO) << "Loaded "<< count << " skill mods";
    }
    break;

    case SMQuery_SkillCommands:
    {
        SMQueryContainer skillCommand;
        DataBinding* binding = mDatabase->createDataBinding(2);
        binding->addField(DFT_uint32,offsetof(SMQueryContainer,mInt),4,0);
        binding->addField(DFT_string,offsetof(SMQueryContainer,mName),64,1);

        uint64 count = result->getRowCount();
        mSkillCommandList.reserve((uint32)count);
        for(uint64 i = 0; i < count; i++)
        {
            result->getNextRow(binding,&skillCommand);
            mSkillCommandList.push_back(skillCommand.mName);
        }

        mDatabase->destroyDataBinding(binding);
        LOG(INFO) << "Loaded "<< count << " skill commands";
        //gLogger->log(LogManager::DEBUG,"Finished Loading Skill Commands.");
    }
    break;

    case SMQuery_XpTypes:
    {
        // Build lists for xp_type default cap, xp_type string and the "reader friendly" version of the xp_type string.
        SMQueryContainer xpType;
        DataBinding* binding = mDatabase->createDataBinding(4);
        binding->addField(DFT_uint32,offsetof(SMQueryContainer,mInt),4,0);
        binding->addField(DFT_uint32,offsetof(SMQueryContainer,mInt2),4,1);
        binding->addField(DFT_string,offsetof(SMQueryContainer,mName),64,2);
        binding->addField(DFT_string,offsetof(SMQueryContainer,mName2),64,3);

        uint64 count = result->getRowCount();
        mDefaultXpCapList.reserve((uint32)count);
        mXpTypeList.reserve((uint32)count);
        mXpTypeListEx.reserve((uint32)count);
        for(uint64 i = 0; i < count; i++)
        {
            result->getNextRow(binding,&xpType);
            mDefaultXpCapList.push_back(xpType.mInt2);
            mXpTypeList.push_back(xpType.mName);
            mXpTypeListEx.push_back(xpType.mName2);
        }

        mDatabase->destroyDataBinding(binding);
        LOG(INFO) << "Loaded "<< count << " skill xp types";
        //gLogger->log(LogManager::DEBUG,"Finish Loading Skill XP Types.");
    }
    break;

    case SMQuery_Skills:
    {
        Skill* skill;
        DataBinding* binding = mDatabase->createDataBinding(13);
        binding->addField(DFT_uint32,offsetof(Skill,mId),4,0);
        binding->addField(DFT_bstring,offsetof(Skill,mName),64,1);
        binding->addField(DFT_uint8,offsetof(Skill,mGodOnly),1,2);
        binding->addField(DFT_uint8,offsetof(Skill,mIsTitle),1,3);
        binding->addField(DFT_uint8,offsetof(Skill,mIsProfession),1,4);
        binding->addField(DFT_int32,offsetof(Skill,mMoneyRequired),4,5);
        binding->addField(DFT_uint8,offsetof(Skill,mSkillPointsRequired),1,6);
        binding->addField(DFT_uint8,offsetof(Skill,mXpType),1,7);
        binding->addField(DFT_int32,offsetof(Skill,mXpCost),4,8);
        binding->addField(DFT_int32,offsetof(Skill,mXpCap),4,9);
        binding->addField(DFT_uint8,offsetof(Skill,mJediStateRequired),1,10);
        binding->addField(DFT_uint8,offsetof(Skill,mIsSearchable),1,11);
        binding->addField(DFT_int32,offsetof(Skill,mBadgeId),4,12);

        uint64 count = result->getRowCount();
        mTotalLoadCount += static_cast<uint32>(count * 6);

        mSkillList.reserve(mTotalLoadCount);

        for(uint64 i = 0; i < count; i++)
        {
            skill = new Skill();
            result->getNextRow(binding,skill);
            mSkillList.push_back(skill);

            if(skill->mBadgeId > 0
                    ||(strstr(skill->mName.getAnsi(),"discipline") && strstr(skill->mName.getAnsi(),"master")))
            {
                mMasterProfessionList.push_back(skill);
            }

        }

        // query required species
        //gLogger->log(LogManager::DEBUG,"Start Loading Skill Species Requirements.");
        mDatabase->executeSqlAsync(this,new(mDBAsyncPool.ordered_malloc()) SMAsyncContainer(SMQuery_SkillSpecies),"SELECT * FROM %s.skills_species_required ORDER BY skill_id",mDatabase->galaxy());
        

        // query skill preclusions
        //gLogger->log(LogManager::DEBUG,"Start Loading Skill Preclusions");
        mDatabase->executeSqlAsync(this,new(mDBAsyncPool.ordered_malloc()) SMAsyncContainer(SMQuery_SkillPreclusions),"SELECT * FROM %s.skills_preclusions ORDER BY skill_id",mDatabase->galaxy());
        

        // query required skills
        //gLogger->log(LogManager::DEBUG,"Start Loading Skill Requirements.");
        mDatabase->executeSqlAsync(this,new(mDBAsyncPool.ordered_malloc()) SMAsyncContainer(SMQuery_SkillRequiredSkills),"SELECT * FROM %s.skills_skill_skillsrequired ORDER BY skill_id",mDatabase->galaxy());
        

        // query skill commands
        //gLogger->log(LogManager::DEBUG,"Start Loading Skill Commands Granted.");
        mDatabase->executeSqlAsync(this,new(mDBAsyncPool.ordered_malloc()) SMAsyncContainer(SMQuery_SkillSkillCommands),"SELECT * FROM %s.skills_skillcommands ORDER BY skill_id",mDatabase->galaxy());
        

        // query skill mods
        //gLogger->log(LogManager::DEBUG,"Start Loading Skill Mods Granted");
        mDatabase->executeSqlAsync(this,new(mDBAsyncPool.ordered_malloc()) SMAsyncContainer(SMQuery_SkillSkillMods),"SELECT * FROM %s.skills_skillmods ORDER BY skill_id",mDatabase->galaxy());
        

        // query skill schematic groups
        //gLogger->log(LogManager::DEBUG,"Start Loading Skill Schematics Granted");
        mDatabase->executeSqlAsync(this,new(mDBAsyncPool.ordered_malloc()) SMAsyncContainer(SMQuery_SkillSkillSchematicGroups),"SELECT * FROM %s.skills_schematicsgranted ORDER BY skill_id",mDatabase->galaxy());
        

        // query skill xp types
        //gLogger->log(LogManager::DEBUG,"Start Loading Skill XP Types");
        mDatabase->executeSqlAsync(this,new(mDBAsyncPool.ordered_malloc()) SMAsyncContainer(SMQuery_SkillSkillXpTypes),"SELECT * FROM %s.skills_base_xp_groups ORDER BY skill_id",mDatabase->galaxy());
        

        mDatabase->destroyDataBinding(binding);

        //gLogger->log(LogManager::DEBUG,"Finished Loading %u Skills.",result->getRowCount());
    }
    break;

    case SMQuery_SkillSpecies:
    {
        SMQueryContainer iCont;

        DataBinding* binding = mDatabase->createDataBinding(2);
        binding->addField(DFT_uint32,offsetof(SMQueryContainer,mInt),4,0);
        binding->addField(DFT_uint32,offsetof(SMQueryContainer,mInt2),4,1);

        uint64 count = result->getRowCount();

        for(uint64 i = 0; i < count; i++)
        {
            result->getNextRow(binding,&iCont);
            SkillList::iterator it = mSkillList.begin()+(iCont.mInt-1);
            (*it)->mSpeciesRequired.push_back(iCont.mInt2);
        }

        mDatabase->destroyDataBinding(binding);
        LOG(INFO) << "Loaded "<< count << " skill species requirements";
        //gLogger->log(LogManager::DEBUG,"Finish Loading Skill Species Requirements.");
    }
    break;

    case SMQuery_SkillPreclusions:
    {
        SMQueryContainer iCont;

        DataBinding* binding = mDatabase->createDataBinding(2);
        binding->addField(DFT_uint32,offsetof(SMQueryContainer,mInt),4,0);
        binding->addField(DFT_uint32,offsetof(SMQueryContainer,mInt2),4,1);

        uint64 count = result->getRowCount();

        for(uint64 i = 0; i < count; i++)
        {
            result->getNextRow(binding,&iCont);
            SkillList::iterator it = mSkillList.begin()+(iCont.mInt-1);
            (*it)->mSkillPrecusions.push_back(iCont.mInt2);
        }

        mDatabase->destroyDataBinding(binding);
        LOG(INFO) << "Loaded "<< count << " skill precisions";
        //gLogger->log(LogManager::DEBUG,"Finish Loading Skill Preclusions.");
    }
    break;

    case SMQuery_SkillRequiredSkills:
    {
        SMQueryContainer iCont;

        DataBinding* binding = mDatabase->createDataBinding(2);
        binding->addField(DFT_uint32,offsetof(SMQueryContainer,mInt),4,0);
        binding->addField(DFT_uint32,offsetof(SMQueryContainer,mInt2),4,1);

        uint64 count = result->getRowCount();

        for(uint64 i = 0; i < count; i++)
        {
            result->getNextRow(binding,&iCont);
            SkillList::iterator it = mSkillList.begin()+(iCont.mInt-1);
            (*it)->mSkillsRequired.push_back(iCont.mInt2);
        }

        mDatabase->destroyDataBinding(binding);
        LOG(INFO) << "Loaded "<< count << " skill requirements";
        //gLogger->log(LogManager::DEBUG,"Finished Loading Skill Requirements.");
    }
    break;

    case SMQuery_SkillSkillXpTypes:
    {
        SMQueryContainer iCont;

        DataBinding* binding = mDatabase->createDataBinding(2);
        binding->addField(DFT_uint32,offsetof(SMQueryContainer,mInt),4,0);
        binding->addField(DFT_uint32,offsetof(SMQueryContainer,mInt2),4,1);

        uint64 count = result->getRowCount();

        for(uint64 i = 0; i < count; i++)
        {
            result->getNextRow(binding,&iCont);
            SkillList::iterator it = mSkillList.begin()+(iCont.mInt-1);
            (*it)->mSkillXpTypesList.push_back(iCont.mInt2);
        }

        mDatabase->destroyDataBinding(binding);
        LOG(INFO) << "Loaded "<< count << " skill xp types";
        //gLogger->log(LogManager::DEBUG,"Finish Loading Skill XP Types.");
    }
    break;

    case SMQuery_SkillSkillCommands:
    {
        SMQueryContainer iCont;

        DataBinding* binding = mDatabase->createDataBinding(2);
        binding->addField(DFT_uint32,offsetof(SMQueryContainer,mInt),4,0);
        binding->addField(DFT_uint32,offsetof(SMQueryContainer,mInt2),4,1);

        uint64 count = result->getRowCount();

        for(uint64 i = 0; i < count; i++)
        {
            result->getNextRow(binding,&iCont);
            SkillList::iterator it = mSkillList.begin()+(iCont.mInt-1);
            (*it)->mCommands.push_back(iCont.mInt2);
        }

        mDatabase->destroyDataBinding(binding);
        LOG(INFO) << "Loaded "<< count << " granted skill commands";
        //gLogger->log(LogManager::DEBUG,"Finish Loading Skill Commands Granted.");
    }
    break;

    case SMQuery_SkillSkillSchematicGroups:
    {
        SMQueryContainer iCont;

        DataBinding* binding = mDatabase->createDataBinding(2);
        binding->addField(DFT_uint32,offsetof(SMQueryContainer,mInt),4,0);
        binding->addField(DFT_uint32,offsetof(SMQueryContainer,mInt2),4,1);

        uint64 count = result->getRowCount();

        for(uint64 i = 0; i < count; i++)
        {
            result->getNextRow(binding,&iCont);
            SkillList::iterator it = mSkillList.begin()+(iCont.mInt-1);
            (*it)->mSchematics.push_back(iCont.mInt2);
        }

        mDatabase->destroyDataBinding(binding);
        LOG(INFO) << "Loaded "<< count << " granted skill schematics";
        //gLogger->log(LogManager::DEBUG,"Finish Loading Skill Schematics Granted.");
    }
    break;

    case SMQuery_SkillSkillMods:
    {
        SMQueryContainer iCont;

        DataBinding* binding = mDatabase->createDataBinding(3);
        binding->addField(DFT_uint32,offsetof(SMQueryContainer,mInt),4,0);
        binding->addField(DFT_uint32,offsetof(SMQueryContainer,mInt2),4,1);
        binding->addField(DFT_int32,offsetof(SMQueryContainer,mInt3),4,2);

        uint64 count = result->getRowCount();

        for(uint64 i = 0; i < count; i++)
        {
            result->getNextRow(binding,&iCont);
            SkillList::iterator it = mSkillList.begin()+(iCont.mInt-1);
            (*it)->mSkillMods.push_back(std::make_pair(iCont.mInt2,iCont.mInt3));
        }

        mDatabase->destroyDataBinding(binding);
        LOG(INFO) << "Loaded "<< count << " granted skill mods";
        //gLogger->log(LogManager::DEBUG,"Finish Loading Skill Mods Granted.");
    }
    break;

    case SMQuery_SkillDescriptions:
    {
        struct SkillDescriptions
        {
            uint32 skillId;
            BString skillInfo;
        };

        DataBinding* binding = mDatabase->createDataBinding(2);
        binding->addField(DFT_uint32,offsetof(SkillDescriptions,skillId),4,0);
        binding->addField(DFT_bstring,offsetof(SkillDescriptions,skillInfo),512,1);

        uint64 rowCount = result->getRowCount();
        mSkillInfoList.reserve((uint32)rowCount);
        for (uint64 i = 0; i < rowCount; i++)
        {
            SkillDescriptions *skillDescription = new SkillDescriptions;
            result->getNextRow(binding,skillDescription);

            // Store data...
            mSkillInfoList.push_back(std::make_pair(skillDescription->skillId, skillDescription->skillInfo));
        }
        mDatabase->destroyDataBinding(binding);
        LOG(INFO) << "Loaded "<< rowCount << " skill descriptions";
        //gLogger->log(LogManager::DEBUG,"Finish Loading Skill Descriptions.");
    }
    break;

    default:
        break;
    }

    if(++mLoadCounter == mTotalLoadCount)
    {
        LOG(INFO) << "Loaded all skill mod data";
    }

    mDBAsyncPool.ordered_free(asyncContainer);
}

//======================================================================================================================
//
// TODO: figure deltas for updating
// using baselines for now
//

bool SkillManager::learnSkill(uint32 skillId,CreatureObject* creatureObject,bool subXp)
{
    Skill* skill = getSkillById(skillId);

    if (skill == NULL)
    {
        LOG(ERR) << "Could not find skill [" << skillId << "]";
        return false;
    }

    if (creatureObject->checkSkill(skillId))
    {
        LOG(ERR) << "Object [" << creatureObject->getId() << "] already has skill [" << skillId << "]";
        return false;
    }

    //Check SkillPoints
    if (creatureObject->getType() == ObjType_Player)
    {
        PlayerObject* player = dynamic_cast<PlayerObject*>(creatureObject);

        // I'm not sure IF we should bother checking the skill points here?
        if (player->getSkillPointsLeft() < skill->mSkillPointsRequired)
        {
            return false;
        }

        // Continue with basic stuff, like adding the skill
        creatureObject->addSkill(skill);

        //finding all the new schems for the skill!
        //player->addSchematicIds(skill);

        mDatabase->executeSqlAsync(NULL,NULL,"INSERT INTO %s.character_skills VALUES (%" PRIu64 ",%u)",mDatabase->galaxy(),player->getId(),skillId);
        

        creatureObject->prepareSkillMods();
        creatureObject->prepareSkillCommands();
        player->prepareSchematicIds();

        // Check if we already have the badge
        if((skill->mBadgeId > 0) && (!(player->checkBadges(skill->mBadgeId))))
        {
            player->addBadge(skill->mBadgeId);
        }

        // The order we do this is important for the client side messages.
        gMessageLib->sendSkillDeltasCreo1(skill,SMSkillAdd,player);

        gMessageLib->sendSkillModUpdateCreo4(player);
        gGroupManager->skillsChanged(player);
        gForceManager->refresh(player);
        player->updateCombatLevel();
        //gMessageLib->sendBaselinesCREO_4(player);
        gMessageLib->sendSkillCmdDeltasPLAY_9(player);
        gMessageLib->sendSchematicDeltasPLAY_9(player);
        //gMessageLib->sendSchematicDeltasAddPLAY_9(player);

        gMessageLib->SendSystemMessage(::common::OutOfBand("skill_teacher", "prose_skill_learned", "", "", "", "", "skl_n", skill->mName.getAnsi()), player);

        // Update cap for this type of xp as long as it isn't of type none.
        if (skill->mXpType != XpType_none) {
            int32 newXpCap = getXpCap(player, skill->mXpType);
            (void)player->UpdateXpCap(skill->mXpType, newXpCap);

            int32 xpCost = skill->mXpCost;
            if (!subXp)
            {
                // When training skillines...
                xpCost = 0;
            }

            // gLogger->log(LogManager::DEBUG,"SkillManager::learnSkill: Trained a skill");

            // handle XP cap and system messages.
            int32 newXpCost = handleExperienceCap(skill->mXpType, -xpCost, player);

            // We don't wanna miss any "You now qualify for the skill: ..."
            (void)player->UpdateXp(skill->mXpType, newXpCost);

            // gLogger->log(LogManager::DEBUG,"SkillManager::learnSkill: Removing %i xp of type %u", -newXpCost, skill->mXpType);
            mDatabase->executeSqlAsync(NULL,NULL,"UPDATE %s.character_xp SET value=value+%i WHERE xp_id=%u AND character_id=%" PRIu64 "",mDatabase->galaxy(),newXpCost, skill->mXpType, player->getId());
            
            gMessageLib->sendXpUpdate(skill->mXpType,player);
        }
        gScriptEngine->raiseEvent(ScriptEvent("skill_learned", player->getId()).set("skill", std::string(skill->mName.getAnsi())));
    }
    else
    {
        creatureObject->addSkill(skill);	// Don't know if non-player have skillpoints to check before we learn skills?
        creatureObject->prepareSkillMods();
        creatureObject->prepareSkillCommands();
    }
    return true;
}

//************************************************************************************
//Checks whether its a teachable skill
//************************************************************************************
bool SkillManager::checkLearnSkill(uint32 skillId,PlayerObject* pupilObject)
{
    SkillsRequiredList::iterator reqSkillIt = getSkillById(skillId)->mSkillsRequired.begin();
    //bool requirementsMet = true;

    while(reqSkillIt != getSkillById(skillId)->mSkillsRequired.end())
    {
        // we don't have the requirements
        if(!pupilObject->checkSkill(*reqSkillIt))
        {
            return false;
        }

        ++reqSkillIt;
    }
    return true;
}

//************************************************************************************
//returns either the name of the profession if its not already on the skillist or the language string
//************************************************************************************
BString SkillManager::getSkillProfession(uint32 skillId,BString leaveAsIs)
{
    Skill* theSkill= getSkillById(skillId);
    BString skillString = theSkill->mName.getAnsi();
    int8 str[128];

    //just return languages
    if(strstr(skillString.getAnsi(),"language"))
    {
        sprintf(str,"@skl_n:%s",theSkill->mName.getAnsi());
        return BString(str);
    }
    //if its the profession we selected to view just return the proper skill entry
    if(leaveAsIs.getLength()>1)
    {
        if(strstr(skillString.getAnsi(),leaveAsIs.getAnsi()))
        {
            sprintf(str,"@skl_n:%s",theSkill->mName.getAnsi());
            return BString(str);
        }
    }
    //otherwise just return the profession

    BStringVector		splitSkill;
    if(theSkill->mName.split(splitSkill,'_') >= 2)
    {
        sprintf(str,"@skl_n:%s_%s",splitSkill[0].getAnsi(),splitSkill[1].getAnsi());

        return BString(str);
    }
    return BString("");
}

//======================================================================================================================

bool SkillManager::learnSkillLine(uint32 skillId, CreatureObject* creatureObject, bool subXP)
{
    //Get list of pre-req skills
    SkillsRequiredList::iterator reqSkillIt = getSkillById(skillId)->mSkillsRequired.begin();

    //iterate through list of pre-requisites
    while(reqSkillIt != getSkillById(skillId)->mSkillsRequired.end())
    {
        // if we don't have the requirements
        if(!creatureObject->checkSkill(*reqSkillIt))
        {
            //train the skill by recursively learning skill line
            if(!learnSkillLine(*reqSkillIt, creatureObject, subXP))
            {
                return false;
            }
        }
        ++reqSkillIt;
    }

    //if we have all pre-reqs
    //learn skill
    return learnSkill(skillId, creatureObject, subXP);
}

//======================================================================================================================

namespace {

const float kTeachRange = 10.0f;            // m, swganh wiki
const uint64 kTeachTime = 60 * 1000;        // ms: a teacher who does nothing for so long lets others teach (reconstructed)

// a message of the teaching texts naming the other player, some the skill too
void tell(PlayerObject* player, const char* entry, PlayerObject* other, Skill* skill = nullptr)
{
    BString name = other->getFirstName().getAnsi();
    name.convert(BSTRType_Unicode16);

    ::common::ProsePackage prose("teaching", entry);
    prose.tt_custom_string = name.getUnicode16();
    if (skill)
    {
        prose.to_stf_file = "skl_n";
        prose.to_stf_label = skill->mName.getAnsi();
    }
    gMessageLib->SendSystemMessage(::common::OutOfBand(prose), player);
}

}

// says why not
bool SkillManager::mayTeach(PlayerObject* teacher, PlayerObject* pupil)
{
    if (teacher->isDead() || teacher->isIncapacitated())
    {
        return false;
    }
    if (pupil->isDead() || pupil->isIncapacitated())
    {
        tell(teacher, "student_dead", pupil);
        return false;
    }
    if (teacher->getGroupId() == 0 || teacher->getGroupId() != pupil->getGroupId())
    {
        tell(teacher, "not_in_same_group", pupil);
        return false;
    }
    if (glm::distance(teacher->getWorldPosition(), pupil->getWorldPosition()) > kTeachRange)
    {
        tell(teacher, "student_too_far_target", pupil);
        return false;
    }
    return true;
}

void SkillManager::offerTeaching(PlayerObject* teacher, PlayerObject* pupil)
{
    if (teacher == pupil || !mayTeach(teacher, pupil))
    {
        return;
    }
    const uint64 now = gWorldManager->GetCurrentGlobalTick();
    Trade* learning = pupil->getTrade();
    if (learning->getTeacherId() != 0 && learning->getTeacherId() != teacher->getId() && now - learning->getTaughtSince() < kTeachTime)
    {
        tell(teacher, "student_has_offer_to_learn", pupil);
        return;
    }
    learning->setTeacher(teacher->getId(), now);
    showTeachable(teacher, pupil, "");
}

// null: the teacher closed the window
void SkillManager::teachingChosen(PlayerObject* teacher, PlayerObject* pupil, Skill* skill)
{
    if (pupil->getTrade()->getTeacherId() != teacher->getId())
    {
        return;         // took too long, somebody else teaches him
    }
    if (!skill || !mayTeach(teacher, pupil))
    {
        pupil->getTrade()->setTeacher(0, 0);
        return;
    }
    pupil->getTrade()->setTeacher(teacher->getId(), gWorldManager->GetCurrentGlobalTick());

    // a profession: its skills are listed next
    BStringVector parts;
    if (skill->mName.split(parts, '_') == 2)
    {
        showTeachable(teacher, pupil, skill->mName);
        return;
    }

    std::string text = std::string("@skl_n:") + skill->mName.getAnsi();
    std::string caption = std::string(teacher->getFirstName().getAnsi()) + " offers to teach you";
    gUIManager->createNewSkillTeachMessageBox(pupil, "askteach", caption.c_str(), text.c_str(), pupil, SUI_MB_OKCANCEL, teacher->getId(), skill);
    tell(teacher, "offer_given", pupil, skill);
}

void SkillManager::teachingAnswered(PlayerObject* pupil, uint64 teacherId, Skill* skill, bool accepted)
{
    if (pupil->getTrade()->getTeacherId() != teacherId)
    {
        return;
    }
    pupil->getTrade()->setTeacher(0, 0);

    PlayerObject* teacher = dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(teacherId));
    if (!teacher)
    {
        if (accepted)
        {
            gMessageLib->SendSystemMessage(::common::OutOfBand("teaching", "teacher_too_far"), pupil);
        }
        return;
    }
    if (!accepted)
    {
        tell(teacher, "offer_refused", pupil);
        return;
    }

    if (pupil->getSkillPointsLeft() < skill->mSkillPointsRequired)
    {
        gMessageLib->SendSystemMessage(::common::OutOfBand("base_player", "prose_nsf_skill_pts", "", "", "", "", "skl_n", skill->mName.getAnsi()), pupil);
    }
    // much may have changed since the offer
    if (!mayTeach(teacher, pupil) || !teacher->checkSkill(skill->mId) || pupil->checkSkill(skill->mId) || !checkLearnSkill(skill->mId, pupil)
            || !checkTeachSkill(skill->mId, pupil) || !learnSkill(skill->mId, pupil, true))
    {
        gMessageLib->SendSystemMessage(::common::OutOfBand("teaching", "learning_failed"), pupil);
        gMessageLib->SendSystemMessage(::common::OutOfBand("teaching", "teaching_failed"), teacher);
        return;
    }
    tell(pupil, "student_skill_learned", teacher, skill);
    tell(teacher, "teacher_skill_learned", pupil, skill);
}

//======================================================================================================================

void SkillManager::showTeachable(PlayerObject* teacherObject, PlayerObject* pupilObject, BString show)
{
    // pupil and teacher bozh exist and are grouped
    // we will now compare the teachers skill list to the pupils skill list
    // and assemble a list with the skills the pupil does not have but were she/he has the prerequesits

    BStringVector availableSkills;
    SkillList*	teacherSkills = teacherObject->getSkills();
    SkillList::iterator teacherIt = teacherSkills->begin();
    BStringVector::iterator bStringIt = availableSkills.begin();

    //SkillTeachContainer* teachContainer = new SkillTeachContainer();

    uint32 nr = 0;
    while(teacherIt != teacherSkills->end())
    {
        //does the pupil have this skill?
        if (!pupilObject->checkSkill((*teacherIt)->mId))
        {
            //since the pupil doesnt have it ... are the requirements met?
            if(checkLearnSkill((*teacherIt)->mId,pupilObject))
            {
                //is it teachable???
                if (checkTeachSkill((*teacherIt)->mId,pupilObject))
                {
                    BString str;

                    //now get the corresponding profession
                    //languages or the profession provided are just returned as is
                    str = getSkillProfession((*teacherIt)->mId,show);

                    //now check whether we have double entries
                    bStringIt = availableSkills.begin();
                    bool found = false;
                    while (bStringIt != availableSkills.end())
                    {
                        if(bStringIt->getCrc()==str.getCrc())
                            found = true;
                        bStringIt++;
                    }
                    if(!found)
                    {
                        availableSkills.push_back(str.getAnsi());
                        nr++;
                    }
                }
            }
        }
        teacherIt++;
    }

    if(nr > 0)
    {
        gUIManager->createNewSkillSelectListBox(teacherObject,"handleSkillteach","Teach","Select a skill to teach",availableSkills,teacherObject,SUI_LB_OKCANCEL,pupilObject->getId());
    }
    else
    {
        tell(teacherObject, "no_skills_for_student", pupilObject);
        pupilObject->getTrade()->setTeacher(0, 0);
    }
}

//************************************************************************************
//Checks whether its a teachable skill
//************************************************************************************
bool SkillManager::checkTeachSkill(uint32 skillId,PlayerObject* pupilObject)
{
    Skill* theSkill= getSkillById(skillId);
    BString skillString = theSkill->mName.getAnsi();

    //make sure its no novice profession
    if(strstr(skillString.getAnsi(),"novice"))
    {
        return false;
    }

    // "Players are now disallowed from teaching Force sensitive skills" (notes, 31 August 2004)
    if(strncmp(skillString.getAnsi(),"force_",6) == 0)
    {
        return false;
    }

    //1) dont add the basic skill nodes for languages - only speak and comprehend
    if(strstr(skillString.getAnsi(),"language"))
    {
        //is it the language  base_node???
        if((!strstr(skillString.getAnsi(),"comprehend"))^!(!strstr(skillString.getAnsi(),"speak")))
        {
            return false;
        }

        //still have to make sure not to teach shyriiwook and  lekku
        if (!checkRaceLearnSkill(skillId,pupilObject))
        {
            return false;
        }

        return true;
    }

    //1) dont add the basic skill nodes for other skills - like basic_species_human
    if(strstr(skillString.getAnsi(),"species"))
    {
        return false;
    }

    if ((pupilObject->getXpAmount(theSkill->mXpType) < theSkill->mXpCost))
    {
        return false;
    }

    return true;

}

//************************************************************************************
//Checks the race prerequisits to learn a language
//************************************************************************************
bool SkillManager::checkRaceLearnSkill(uint32 skillId,CreatureObject* creatureObject)
{
    //check if Shyriiwook speak 655
    //check if lekku speak -> 667
    //check if lekku understand -> 668
    //the other languages' speaking: anyone but a wookiee (4), who understands but can't pronounce them
    switch (skillId) {
    case 643: case 646: case 649: case 652: case 658: case 661: case 664: case 670: case 673:
        return creatureObject->getRaceId() != 4;

    case 655: {
        //wookiee = 5
        if (creatureObject->getRaceId() == 4) {
            return true;
        } else
            return false;
    }
    break;

    case 667: {
        if (creatureObject->getRaceId() == 6)
        {
            return true;
        }
        else
            return false;
    }
    break;

    case 668: {
        if (creatureObject->getRaceId() == 6) {
            return true;
        } else
            return false;
    }
    break;

    }

    return true;

}

//======================================================================================================================
// TODO: figure creo4 deltas for updating
// using baselines for now
void SkillManager::dropSkill(uint32 skillId,CreatureObject* creatureObject, bool showMessage)
{
    Skill* skill = getSkillById(skillId);

    if(skill == NULL)
    {
    	LOG(ERR) << "Could not find skill [" << skillId << "]";
        return;
    }

    if(!(creatureObject->checkSkill(skillId)))
    {
    	LOG(ERR) << "Object [" << creatureObject->getId() << "] does not have skill [" << skillId << "]";
        return;
    }

    if(!(creatureObject->removeSkill(skill)))
    	LOG(ERR) << "Failed removing skill [" << skillId << "] from object [" << creatureObject->getId() << "]";

    creatureObject->prepareSkillMods();
    creatureObject->prepareSkillCommands();

    if(creatureObject->getType() == ObjType_Player)
    {
        PlayerObject* player = dynamic_cast<PlayerObject*>(creatureObject);

        player->prepareSchematicIds();

        mDatabase->executeSqlAsync(NULL,NULL,"DELETE FROM %s.character_skills WHERE character_id=%" PRIu64 " AND skill_id=%u",mDatabase->galaxy(),player->getId(),skillId);
        

        gMessageLib->sendSkillDeltasCreo1(skill,SMSkillRemove,player);

        gMessageLib->sendBaselinesCREO_4(player);
        gGroupManager->skillsChanged(player);
        gForceManager->refresh(player);
        gMessageLib->sendSkillCmdDeltasPLAY_9(player);
        gMessageLib->sendSchematicDeltasPLAY_9(player);
        player->updateCombatLevel();

        if(showMessage)
            gMessageLib->SendSystemMessage(L"Skill surrendered.", player);

        // Update the cap for this type of xp, but do NOT adjust the xp down below cap.
        int32 newXpCap = getXpCap(player, skill->mXpType);
        (void)player->UpdateXpCap(skill->mXpType, newXpCap);
        gScriptEngine->raiseEvent(ScriptEvent("skill_dropped", player->getId()).set("skill", std::string(skill->mName.getAnsi())));

        //gMessageLib->sendSkillDeltasCreo4(player);
    }
}

//======================================================================================================================

Skill* SkillManager::getSkillByName(BString skillName)
{
    SkillList::iterator it = mSkillList.begin();

    while(it != mSkillList.end())
    {
        if(strcmp((*it)->mName.getAnsi(),skillName.getAnsi()) == 0)
            return(*it);
        ++it;
    }

    return(NULL);
}

//======================================================================================================================
BString SkillManager::getSkillInfoById(uint32 skillId)
{
    static BString empty("");
    SkillInfoList::iterator it = mSkillInfoList.begin();	// find(skillId);
    while (it != mSkillInfoList.end())
    {
        if ((*it).first == skillId)
        {
            return((*it).second);
        }
        it++;
    }
    return empty;
}

//======================================================================================================================

int32 SkillManager::getXpCap(PlayerObject* playerObject, uint8 xpType)
{
    int32 cap = getDefaultXPCapById(xpType);

    // Get current cap value for this xp type.
    SkillList::iterator skillIt = playerObject->getSkills()->begin();
    while (skillIt != playerObject->getSkills()->end())
    {
        if ((*skillIt)->mXpType == xpType)
        {
            if ((*skillIt)->mXpCap > cap)
            {
                cap = (*skillIt)->mXpCap;
            }
        }
        ++skillIt;
    }
    return cap;
}

//======================================================================================================================
int32 SkillManager::getMaxXpCap(uint8 xpType)
{
    int32 cap = getDefaultXPCapById(xpType);

    SkillList::iterator skillIt = mSkillList.begin();	// Iterate all skills.
    while (skillIt != mSkillList.end())
    {
        Skill* skill = (*skillIt);
        if (skill->mXpType == xpType)
        {
            // Get the cap for it.
            if (skill->mXpCap > cap)
            {
                cap = skill->mXpCap;
            }
        }
        ++skillIt;
    }
    return cap;
}

//======================================================================================================================

void SkillManager::initExperience(PlayerObject* playerObject)
{
    for (int xpType = 1; xpType < 49; xpType++)
    {
        if (!playerObject->checkXpType(xpType))
        {
            // gLogger->log(LogManager::DEBUG,"SkillManager::initExperience: Did not have xpType %u", xpType);
            // Check if xpType is valid, in regards to JTL, Jedi and Pre-Pub14.
            if (!playerObject->restrictedXpType(xpType))
            {
                // gLogger->log(LogManager::DEBUG,"SkillManager::initExperience: Updating xpType %u", xpType);

                // Add this type of xp.
                playerObject->addXpType(xpType);

                // Create entry in DB.
                mDatabase->executeSqlAsync(NULL,NULL,"INSERT INTO %s.character_xp VALUES (%" PRIu64 ",%u,0)",mDatabase->galaxy(),playerObject->getId(),xpType);
                

                // Add this type of xp cap.
                int32 newXpCap = getXpCap(playerObject, xpType);
                playerObject->addXpCapType(xpType, newXpCap);
            }
        }
        else
        {
            // We did have this type already, update the cap.

            // Add this type of xp cap.
            int32 newXpCap = getXpCap(playerObject, xpType);
            playerObject->addXpCapType(xpType, newXpCap);
            // gLogger->log(LogManager::DEBUG,"SkillManager::addExperience: New Cap for %u = %u", xpType, newXpCap);
        }
    }
}

//======================================================================================================================

uint32 SkillManager::getSkillModId(const std::string& name)
{
    const auto it = std::find_if(mSkillModList.begin(), mSkillModList.end(), [&name] (BString& mod) { return name == mod.getAnsi(); });
    return it != mSkillModList.end() ? static_cast<uint32>(it - mSkillModList.begin()) + 1 : 0;
}

//======================================================================================================================

int32 SkillManager::handleExperienceCap(uint32 xpType,int32 valueDiff, PlayerObject* playerObject)
{
    int32 delta = 0;

    int32 xpAmount = playerObject->getXpAmount(xpType);
    int32 xpCap = playerObject->getXpCapAmount(xpType);

    if (valueDiff > 0)
    {
        // gLogger->log(LogManager::DEBUG,"SkillManager::handleExperienceCap: Request Add of %d xp, amount = %d, Cap = %u",  valueDiff, xpAmount, xpCap);
        if (xpAmount + valueDiff >= xpCap)
        {
            // We are or will become capped at xp.
            if (xpAmount == xpCap)
            {
                // We already have been through the process of advertisingat cap etc....
                // gLogger->log(LogManager::DEBUG,"SkillManager::handleExperienceCap: At Cap, pxp amount %u = Cap %u", xpAmount, xpCap);
            }
            else if (xpAmount > xpCap)
            {
                // gLogger->log(LogManager::DEBUG,"SkillManager::handleExperienceCap: xp amount %u > Cap %u", xpAmount, xpCap);
                // We where already capped and above, and will lose xp.
                delta = xpCap - xpAmount;	// add negative number to subtract overflow of xp so we reach xp cap.
                if (delta == -1)
                {
                    // You lose 1 point of %TO experience
                    gMessageLib->SendSystemMessage(::common::OutOfBand("base_player", "prose_revoke_xp1", "", "", "", "", "exp_n", getXPTypeById(xpType).getAnsi(), -delta), playerObject);
                }
                else
                {
                    // You lose %DI points of %TO experience.
                    gMessageLib->SendSystemMessage(::common::OutOfBand("base_player", "prose_revoke_xp", "", "", "", "", "exp_n", getXPTypeById(xpType).getAnsi(), -delta), playerObject);
                }

                // You have achieved your current limit for %TO experience.
                gMessageLib->SendSystemMessage(::common::OutOfBand("base_player", "prose_hit_xp_cap", "", "", "", "", "exp_n", getXPTypeById(xpType).getAnsi()), playerObject);

                // gLogger->log(LogManager::DEBUG,"SkillManager::handleExperienceCap: Sub %u XP", -delta);
            }
            else // (xpAmount < xpCap)
            {
                // We become capped now.
                // gLogger->log(LogManager::DEBUG,"SkillManager::handleExperienceCap: We become capped now. xp amount %u, Cap %u", xpAmount, xpCap);

                delta = xpCap - xpAmount;	// Add a positive number to reach the cap level.
                if (delta == 1)
                {
                    // You receive 1 point of %TO experience.
                    gMessageLib->SendSystemMessage(::common::OutOfBand("base_player", "prose_grant_xp1", "", "", "", "", "exp_n", getXPTypeById(xpType).getAnsi(), delta), playerObject);
                }
                else
                {
                    // You receive %DI points of %TO experience.
                    gMessageLib->SendSystemMessage(::common::OutOfBand("base_player", "prose_grant_xp", "", "", "", "", "exp_n", getXPTypeById(xpType).getAnsi(), delta), playerObject);
                }
                // Do we have the max cap?
                if (xpCap == getMaxXpCap(static_cast<uint8>(xpType)))
                {
                    // Yes.
                    // You have achieved your limit of %DIpts for experience type '%TO'.
                    gMessageLib->SendSystemMessage(::common::OutOfBand("error_message", "prose_hit_xp_limit", "", "", "", "", "exp_n", getXPTypeById(xpType).getAnsi(), xpCap), playerObject);
                }
                else
                {
                    // You have achieved your current limit for %TO experience.
                    gMessageLib->SendSystemMessage(::common::OutOfBand("base_player", "prose_hit_xp_cap", "", "", "", "", "exp_n", getXPTypeById(xpType).getAnsi()), playerObject);
                }
                // gLogger->log(LogManager::DEBUG,"SkillManager::handleExperienceCap: Adding %u XP", delta);
            }
        }
        else
        {
            // We will not be capped after this xp addition.
            // gLogger->log(LogManager::DEBUG,"SkillManager::handleExperienceCap: Adding all xp %u", valueDiff);
            delta = valueDiff;	// Return amount of xp to add.
            if (delta == 1)
            {
                // You receive 1 point of %TO experience.
                gMessageLib->SendSystemMessage(::common::OutOfBand("base_player", "prose_grant_xp1", "", "", "", "", "exp_n", getXPTypeById(xpType).getAnsi(), delta), playerObject);
            }
            else
            {
                // You receive %DI points of %TO experience.

                gMessageLib->SendSystemMessage(::common::OutOfBand("base_player", "prose_grant_xp", "", "", "", "", "exp_n", getXPTypeById(xpType).getAnsi(), delta), playerObject);
            }
        }
    }
    else if (valueDiff < 0)
    {
        // gLogger->log(LogManager::DEBUG,"SkillManager::handleExperienceCap: Request Sub of %d xp, amount = %d, Cap = %u",  -valueDiff, xpAmount, xpCap);

        delta = valueDiff;	// Amount of xp to sub.
        if (xpAmount >= xpCap)	// We where already capped.
        {
            // gLogger->log(LogManager::DEBUG,"SkillManager::handleExperienceCap: We where already capped. xp amount %d, Cap %u", xpAmount, xpCap);
            if (xpAmount + valueDiff > xpCap)	// Reduce xp?
            {
                // Still capped after reducution of XP. Inform user about theXP loss.
                // This is the value we show the client (Only the reduction due to the cap overflow).
                delta = xpCap - (xpAmount + valueDiff);
                // gLogger->log(LogManager::DEBUG,"SkillManager::handleExperienceCap: Show XP reduction of %d, Cap %u", -delta);
                if (delta == -1)
                {
                    // You lose 1 point of %TO experience
                    gMessageLib->SendSystemMessage(::common::OutOfBand("base_player", "prose_revoke_xp1", "", "", "", "", "exp_n", getXPTypeById(xpType).getAnsi(), -delta), playerObject);
                }
                else
                {
                    // You lose %DI points of %TO experience.
                    gMessageLib->SendSystemMessage(::common::OutOfBand("base_player", "prose_revoke_xp", "", "", "", "", "exp_n", getXPTypeById(xpType).getAnsi(), -delta), playerObject);
                }

                // You have achieved your current limit for %TO experience.
                gMessageLib->SendSystemMessage(::common::OutOfBand("base_player", "prose_hit_xp_cap", "", "", "", "", "exp_n", getXPTypeById(xpType).getAnsi()), playerObject);

                // This is the value we should sub from DB (Everything down to the cap level.
                delta = xpCap - xpAmount;
                // gLogger->log(LogManager::DEBUG,"SkillManager::handleExperienceCap: Reduce XP with %d", -delta);
            }
            else if (xpAmount + valueDiff == xpCap)
            {
                // We landed at the cap level.
                // You have achieved your current limit for %TO experience.
                gMessageLib->SendSystemMessage(::common::OutOfBand("base_player", "prose_hit_xp_cap", "", "", "", "", "exp_n", getXPTypeById(xpType).getAnsi()), playerObject);
                // gLogger->log(LogManager::DEBUG,"SkillManager::handleExperienceCap: At XP Cap limit, reduce XP with %d", -delta);
            }
            else
            {
                // We will not be capped after this xp reduction.
                // gLogger->log(LogManager::DEBUG,"SkillManager::handleExperienceCap: Subtracted all the XP %d", -delta);
            }
        }
        else
        {
            // We will not be capped after this xp reduction.
            // gLogger->log(LogManager::DEBUG,"SkillManager::handleExperienceCap: Subtracted all the XP %d", -delta);
        }
    }
    return delta;
}

//======================================================================================================================

static bool isCraftingXp(uint32 xpType)
{
    return xpType == XpType_crafting_bio_engineer_creature || (xpType >= XpType_crafting_clothing_armor && xpType <= XpType_crafting_weapons_general)
        || xpType == XpType_fs_crafting || xpType == XpType_shipwright;
}

// A species' bonus on what it earns, in percent, from the client's
// datatables/xp/species.iff.
static int32 speciesBonus(uint8 raceId, uint32 xpType)
{
    static const struct { uint8 raceId; uint32 xpType; int32 percent; } kBonuses[] = {
        { 1, XpType_scout, 5 }, { 1, XpType_bountyhunter, 5 },						// Rodian
        { 3, XpType_crafting_structure_general, 3 }, { 3, XpType_crafting_clothing_armor, 3 },
        { 3, XpType_squadleader, 7 },												// Mon Calamari
        { 5, XpType_scout, 10 },													// Bothan
        { 6, XpType_dance, 7 }, { 6, XpType_music, 3 },								// Twi'lek
    };
    if (raceId == 0)	// Human: everything
    {
        return 5;
    }
    for (const auto& bonus : kBonuses)
    {
        if (bonus.raceId == raceId && bonus.xpType == xpType)
        {
            return bonus.percent;
        }
    }
    return 0;
}

//======================================================================================================================

int32 SkillManager::experienceRoom(uint32 xpType,int32 amount,PlayerObject* playerObject)
{
    const bool known = playerObject->checkXpType(xpType);
    const int32 cap = known ? playerObject->getXpCapAmount(xpType) : getXpCap(playerObject, static_cast<uint8>(xpType));
    return std::max(0, std::min(amount, cap - (known ? playerObject->getXpAmount(xpType) : 0)));
}

//======================================================================================================================

void SkillManager::addExperience(uint32 xpType,int32 valueDiff,PlayerObject* playerObject,bool earned,bool saved)
{
    if (valueDiff > 0)	// Negative xp not accepted.
    {
        if (earned)
        {
            valueDiff += static_cast<int32>(static_cast<int64>(valueDiff) * speciesBonus(playerObject->getRaceId(), xpType) / 100);
            // Ormachek: "does not affect crafting" (the client, obj_attr_n:xp_increase_d).
            if (!isCraftingXp(xpType) && playerObject->getXpAmount(xpType) < playerObject->getXpCapAmount(xpType))
            {
                valueDiff += static_cast<int32>(valueDiff * playerObject->useBuffs("xp_increase_eff") / 100.0 + 0.5);
            }
        }

        // Nobody has the lightsaber and Jedi types from the start (restrictedXpType): the first kill brings them.
        // It is the same with a pilot's.
        // The Force-sensitive ones begin with the first that is turned into them.
        const bool newType = ((xpType >= XpType_combat_meleespecialize_onehandlightsaber && xpType <= XpType_jedi_general)
                              || xpType == XpType_space_combat_general || (xpType >= XpType_fs_combat && xpType <= XpType_fs_reflex))
                             && !playerObject->checkXpType(xpType);
        if (newType)
        {
            playerObject->addXpType(xpType);
            playerObject->addXpCapType(xpType, getXpCap(playerObject, static_cast<uint8>(xpType)));
            gMessageLib->sendUpdateXpTypes(SkillXpTypesList(1, xpType), 0, playerObject);
        }

        // Handle XP cap and system messages.
        // Note: newXpBoost can be negative if we where above cap.
        int32 newXpBoost = handleExperienceCap(xpType, valueDiff, playerObject);

        if (!(playerObject->UpdateXp(xpType, newXpBoost)))
        {
        	LOG(WARNING) << "Could not find xp type [" << xpType << "] for object [" << playerObject->getId() << "]";
            return;
        }
        // gLogger->log(LogManager::DEBUG,"SkillManager::addExperience: XP cap = %u", xpCap);
        // gLogger->log(LogManager::DEBUG,"SkillManager::addExperience: Adding %u xp of type %u to database", newXpBoost, xpType);

        if (!saved && newType)
        {
            mDatabase->executeSqlAsync(NULL,NULL,"INSERT INTO %s.character_xp VALUES (%" PRIu64 ",%u,%i) ON DUPLICATE KEY UPDATE value=value+%i",mDatabase->galaxy(), playerObject->getId(), xpType, newXpBoost, newXpBoost);
        }
        else if (!saved)
        {
            mDatabase->executeSqlAsync(NULL,NULL,"UPDATE %s.character_xp SET value=value+%i WHERE character_id=%" PRIu64 " AND xp_id=%u",mDatabase->galaxy(), newXpBoost, playerObject->getId(), xpType);
        }

        // ...THEN we get any messages of new skills qualifications.
        gMessageLib->sendXpUpdate(xpType,playerObject);
    }
}

//======================================================================================================================

// "Lowers cost of skill training" (players' guide, December 2004): a hundredth for each point of force_persuade, which is our own figure.
int32 SkillManager::trainingPrice(PlayerObject* player, const Skill* skill) const
{
    const int32 less = std::max(0, std::min(player->getSkillModValue(SMod_force_persuade), 100));
    return static_cast<int32>(static_cast<int64>(skill->mMoneyRequired) * (100 - less) / 100);
}

const char* SkillManager::mayNotSurrender(PlayerObject* player, const Skill* skill)
{
    const std::string name = skill->mName.getAnsi();
    if (name.rfind("force_title_", 0) == 0)
    {
        return "revoke_force_title";
    }
    // Out of a council, whichever of its ranks he gives up: he is asked first (data/script/jedi/ranks.cs).
    if (name.rfind("force_rank_", 0) == 0)
    {
        gScriptEngine->raiseEvent(ScriptEvent("rank_given_up", player->getId()));
        return "";
    }
    // Not the box that another one stands on: the client doesn't offer it either.
    const bool ofTheForce = name.rfind("force_sensitive_", 0) == 0;
    for (Skill* each : *player->getSkills())
    {
        if ((ofTheForce || name.rfind("force_discipline_", 0) == 0) && std::find(each->mSkillsRequired.begin(), each->mSkillsRequired.end(), skill->mId) != each->mSkillsRequired.end())
        {
            return "revoke_force_progression";
        }
    }
    // In a council he needs what he needed for the trials of a knight: "You cannot revoke the skill until you have removed yourself from the Force Ranks."
    const auto ofJedi = [] (const std::string& other) { return other.rfind("force_sensitive_", 0) == 0 || other.rfind("force_discipline_", 0) == 0; };
    int points = 0, complete = 0;
    bool ranked = false;
    for (Skill* each : *player->getSkills())
    {
        const std::string other = each->mName.getAnsi();
        ranked |= other.rfind("force_rank_", 0) == 0;
        if (each != skill && ofJedi(other))
        {
            points += each->mSkillPointsRequired;
            complete += other.rfind("force_discipline_", 0) == 0 && other.size() > 3 && other.compare(other.size() - 3, 3, "_04") == 0;
        }
    }
    if (ranked && ofJedi(name) && (points < gVisibilityManager->setting("knight_points", 230) || complete < gVisibilityManager->setting("knight_branches", 2)))
    {
        return "cant_revoke_prompt";
    }
    const Skill* padawan = getSkillByName("force_title_jedi_rank_02");
    if (!ofTheForce || !padawan || !player->checkSkill(padawan->mId))
    {
        return nullptr;
    }
    // Which branches there would be without it: a complete one has its fourth box.
    int branches = 0;
    for (Skill* each : *player->getSkills())
    {
        const std::string other = each->mName.getAnsi();
        const bool same = name.size() > 3 && name.compare(name.size() - 3, 2, "_0") == 0 && other.compare(0, name.size() - 3, name, 0, name.size() - 3) == 0;
        branches += other.rfind("force_sensitive_", 0) == 0 && other.size() > 3 && other.compare(other.size() - 3, 3, "_04") == 0 && !same;
    }
    const bool box = name.size() > 3 && name.compare(name.size() - 3, 2, "_0") == 0;
    return box && branches < kBranches ? "revoke_force_sensitive" : nullptr;
}

void SkillManager::loseExperience(PlayerObject* player, uint32 xpType, int32 amount, int32 deepest)
{
    if (!amount)
    {
        return;
    }
    if (!player->checkXpType(xpType))
    {
        player->addXpType(xpType);
        player->addXpCapType(xpType, getXpCap(player, static_cast<uint8>(xpType)));
        gMessageLib->sendUpdateXpTypes(SkillXpTypesList(1, xpType), 0, player);
    }
    // Less than nothing: he gets it, without a word and up to what he can have.
    const int32 has = player->getXpAmount(xpType);
    const int32 lost = amount > 0 ? std::max(std::min(amount, has - deepest), 0) : -std::max(std::min(-amount, player->getXpCapAmount(xpType) - has), 0);
    if (!lost)
    {
        return;
    }
    player->UpdateXp(xpType, -lost);
    mDatabase->executeSqlAsync(NULL, NULL, "INSERT INTO %s.character_xp (character_id, xp_id, value) VALUES (%" PRIu64 ", %u, GREATEST(-%i, %i)) ON DUPLICATE KEY UPDATE value = GREATEST(value - %i, %i)",
                               mDatabase->galaxy(), player->getId(), xpType, lost, deepest, lost, deepest);
    gMessageLib->sendXpUpdate(xpType, player);
}

// Here and at the client only: whoever takes it has it in the database already (sf_ForceConvert).
bool SkillManager::removeExperience(uint32 xpType,int32 amount,PlayerObject* playerObject)
{
    if (amount <= 0 || !playerObject->UpdateXp(xpType,-amount))
    {
        return false;
    }
    gMessageLib->sendXpUpdate(xpType,playerObject);
    return true;
}
//======================================================================================================================


