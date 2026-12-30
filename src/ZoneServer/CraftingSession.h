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

#ifndef ANH_ZONESERVER_CRAFTINGSESSION_H
#define ANH_ZONESERVER_CRAFTINGSESSION_H

#include "Utils/typedefs.h"
#include <map>
#include <memory>
#include <vector>
#include "math.h"
#include "DatabaseManager/DatabaseCallback.h"
#include "Common/DnaRules.h"
#include "Common/FoodRules.h"
#include "Utils/bstring.h"
#include "Utils/rand.h"
#include "ObjectFactoryCallback.h"
#include "CraftingEnums.h"

#include <boost/lexical_cast.hpp>
#include <list>

//=============================================================================

class ExperimentationProperty;
class CraftAttribute;
class CraftingSession;
class CraftingTool;
class CraftingStation;
struct DroidType;
class CraftSessionQueryContainer;
class CraftWeight;
class Database;
class DatbaseCallback;
class DispatchClient;
class DraftSchematic;
class FactoryCrate;
class Inventory;
class Item;
class ManufacturingSchematic;
class ManufactureSlot;
class ObjectFactoryCallback;
class PlayerObject;

namespace Anh_Utils
{
class Clock;
}

typedef std::vector<CraftWeight*>			CraftWeights;
typedef std::map<uint64,uint32>				CheckResources;

typedef std::list<uint64>					ObjectIDList;
//=============================================================================
//
// Takes the answers a session waits for: its queries, and the objects it asked
// for. A session can end while some are still on their way, and those who bring
// them only have a plain pointer to whom to tell. So they tell this one, which
// stays until the last one is in, and puts away what comes too late.
//

class CraftingSessionAnswers : public DatabaseCallback, public ObjectFactoryCallback
{
public:

    CraftingSessionAnswers(CraftingSession* session,PlayerObject* owner);

    // one more to come
    CraftingSessionAnswers*	expect() {
        ++mPending;
        return this;
    }
    // stackAmount: units taken off a stack for a slot, and not there yet
    void					sessionEnded(uint32 stackAmount);

    virtual void			handleObjectReady(Object* object,DispatchClient* client);
    virtual void			handleDatabaseJobComplete(void* ref,DatabaseResult* result);

private:

    void					_toInventory(Object* object);
    void					_answered();

    CraftingSession*		mSession;
    uint64					mPlayerId;
    uint64					mInventoryId;
    uint32					mPending;
    uint32					mStackAmount;
};

//=============================================================================

class CraftingSession
{
public:

    CraftingSession(Anh_Utils::Clock* clock,Database* database,PlayerObject* player,CraftingTool* tool,CraftingStation* station,uint32 expFlag,uint64 droid = 0);
    ~CraftingSession();

    void					handleObjectReady(Object* object,DispatchClient* client);
    void					handleDatabaseJobComplete(void* ref,DatabaseResult* result);

    void					handleFillSlot(uint64 resContainerId,uint32 slotId,uint32 unknown,uint8 counter);
    void					handleFillSlotResource(uint64 resContainerId,uint32 slotId,uint32 unknown,uint8 counter);
    void					handleFillSlotComponent(uint64 componentId,uint32 slotId,uint32 unknown,uint8 counter);
    void					handleFillSlotResourceRewrite(uint64 resContainerId,uint32 slotId,uint32 unknown,uint8 counter);

    bool					prepareComponent(Item* component, uint32 needed, ManufactureSlot* manSlot);
    uint32					getComponentOffer(Item* component, uint32 needed);
    BString					ComponentGetSerial(Item* component);

    bool					AdjustComponentStack(Item* item, uint32 uses);
    uint32					AdjustFactoryCrate(FactoryCrate* crate, uint32 uses);
    void					destroyComponents();

    void					handleEmptySlot(uint32 slotId,uint64 containerId,uint8 counter);
    void					emptySlot(uint32 slotId,ManufactureSlot* manSlot,uint64 containerId);
    void					bagResource(ManufactureSlot* manSlot,uint64 containerId);
    void					bagComponents(ManufactureSlot* manSlot,uint64 containerId);

    void					updateResourceContainer(uint64 containerID, uint32 newAmount);

    // NULL when it is gone: it can be destroyed or given away meanwhile
    CraftingTool*			getTool();

    // is it in the player's inventory, or in something he carries or wears?
    static bool				isCarried(PlayerObject* player,Object* object);

    // put together, and nothing made of it yet
    bool					isAssembled() {
        return mStage >= 3 && !mFinished && mItem && mManufacturingSchematic;
    }
    bool					isFinished() {
        return mFinished;
    }
    CraftingStation*		getStation() {
        return mStation;
    }
    uint32					getStage() {
        return mStage;
    }
    ManufacturingSchematic*	getManufacturingSchematic() {
        return mManufacturingSchematic;
    }
    Item*					getItem() {
        return mItem;
    }
    uint32					getOwnerExpSkillMod() {
        return mOwnerExpSkillMod;
    }
    uint32					getOwnerAssSkillMod() {
        return mOwnerAssSkillMod;
    }

    uint32					isExperimentationAllowed() {
        return mExpFlag;
    }

    void					setStage(uint32 stage) {
        mStage = stage;
    }
    void					setItem(Item* item) {
        mItem = item;
    }
    void					setManufactureSchematic(ManufacturingSchematic* manSchem) {
        mManufacturingSchematic = manSchem;
    }
    void					setOwnerExpSkillMod(uint32 skillMod) {
        mOwnerExpSkillMod = skillMod;
    }
    void					setOwnerAssSkillMod(uint32 skillMod) {
        mOwnerAssSkillMod = skillMod;
    }

    bool					selectDraftSchematic(uint32 schematicIndex);
    void					assemble(uint32 counter);

    void					experiment(uint8 counter,std::vector<std::pair<uint32,uint32> > properties);
    void					customizationStage(uint32 counter);
    void					creationStage(uint32 counter);
    void					experimentationStage(uint32 counter);
    void					customize(const int8* itemName);
    void					createPrototype(uint32 noPractice,uint32 counter);
    BString					getSerial();

    void					addComponentAttribute();

    //sets/retrieves the amounts a man schematic can produce
    void					setProductionAmount(uint32 amount) {
        mProductionAmount = amount;
    }
    uint32					getProductionAmount() {
        return mProductionAmount;
    }

    //sets/retrieves the customization value we have for the given schematic
    void					setCustomization(uint32 cust) {
        mCustomization = cust;
    }
    uint32					getCustomization() {
        return mCustomization;
    }

    void					createManufactureSchematic(uint32 counter);

    //collects a resourcelist for Manufacturing Schematics
    void					collectResources();
    void					collectComponents();

    //empties the slots of a manufacturing schematic when assembly failed
    void					emptySlots(uint32 counter);

    //an attributes value is updated depending on the attribute type (int/float)
    void					modifyAttributeValue(CraftAttribute* att, float attValue);
    // Copy the crafted results onto the attributes the item is used by (#41).
    void					applyCraftedStats();
    // What additives and a container do for food (docs/FOOD.md).
    void					_addFoodAdditives();
    // What the components in a medicine have adds to it (docs/MEDICINE.md, "Crafting").
    void					_addMedicineComponents();
    void					_addParts();
    void					_addDroidParts();
    // What five samples make of a DNA template, and what that makes of a clone (docs/BIO_ENGINEER.md). `roll`: the assembly's.
    void					_addDna(uint8 roll);
    // The templates' ten figures as the schematic has them: what they are, and how far experiments get.
    void					_showDna();
    // Skill mods: out of a tissue into cloth, out of cloth into clothes.
    void					_addTissues();
    void					_applyDna();
    void					_applyCraftedArmor();

    //the percentage modifying our attribute based on the roll
    float					getPercentage(uint8 roll);

    // gets the ExperimentationRoll and initializes the experimental properties
    // meaning an exp property which exists several times (with different resourceweights)
    // gets the same roll assigned
    uint8					getExperimentationRoll(ExperimentationProperty* expProperty, uint32 expPoints);

    uint32					getCounter() {
        return mCounter;
    }

private:


    float rndFloat(float x)
    {
        int32 i = (int32)floorf(x * 100 + 0.5f);
        //	(float)(i / 100.00);

        int8 str[32];
        sprintf(str,"%.2f",(float)(i / 100.00));
        return boost::lexical_cast<float>(str);
    }

    BString rndFloattoStr(float x)
    {
        int32 i = (int32)floorf(x * 100 + 0.5f);
        //	(float)(i / 100.00);

        int8 str[32];
        sprintf(str,"%.2f",(float)(i / 100.00));
        return BString(str);
    }

    float					_calcWeightedResourceValue(CraftWeights* weights);
    void					_cleanUp();
    //===========================
    //gets the type of success failur for experimentation
    uint8					_experimentRoll(uint32 expPoints);

    //===========================
    //gets the type of success failur assembly
    uint8					_assembleRoll();
    // is it, or what it is in, in the player's trade window?
    bool					_isTraded(Object* object);
    // what keeps the schematic from being assembled, CraftError_None if nothing
    CraftError				_assemblyError();

    //===========================
    //gets the average Malleability
    float					_calcAverageMalleability();

    Anh_Utils::Clock*				mClock;
    Database*						mDatabase;
    DraftSchematic*					mDraftSchematic;
    Item*							mItem;
    ManufacturingSchematic*			mManufacturingSchematic;
    PlayerObject*					mOwner;
    CraftingStation*				mStation;
    uint64							mToolId;
    CraftingSessionAnswers*			mAnswers;
    CheckResources					mCheckRes;
    float							mToolEffectivity;
    uint32							mAssSkillModId;
    uint32							mCriticalCount;

    common::FoodAdditives			mFoodAdditives;
    const DroidType*				mDroidDeed = nullptr;	// what droid it is the deed of
    std::unique_ptr<common::DnaTemplate>	mDna;		// the template that is being made
    std::unique_ptr<common::DnaCreature>	mClone;		// or the clone
    int32							mFoodBonus = 0;		// for the assembly, or the experiment
    std::map<std::string,double>	mMedicineAdds;		// power, charges, range...
    uint32							mCustomization;
    uint32							mExpFlag;
    uint32							mExpSkillModId;
    uint32							mOwnerAssSkillMod;
    uint32							mOwnerExpSkillMod;
    uint32							mProductionAmount;
    uint32							mStage;
    uint32							mSubCategory;
    uint32							mSchematicCRC;
    bool							mFirstFill;
    uint32							mCounter;

    // makes it that we know that the next item we load is a component to be attached to a slot
    bool							mItemLoaded;

    // the item or the factory schematic is made: once in a session
    bool							mFinished;
    // the item is becoming the player's in the database
    bool							mPrototypePending;

    //dirty and ugly but we can do it as the crafting process stalls until the item is added to the slot
    //fact is we dont have asynccontainers with Objectcreates :(
    // the amount still to come, 0 when nothing is on its way
    uint32							mAsyncComponentAmount;
    bool							mUseTaken;			// of a learned schematic, and nothing made yet
    uint32							mAsyncStackSize;
    ManufactureSlot*				mAsyncManSlot;
    uint32							mAsyncSlotId;
    uint8							mAsyncCounter;
    bool							mAsyncSmallUpdate;
};

//=============================================================================

class CraftSessionQueryContainer
{
public:

    CraftSessionQueryContainer(CraftSessionQuery qType,uint8 counter) : mQType(qType),mCounter(counter) {}
    ~CraftSessionQueryContainer() {}

    CraftSessionQuery	mQType;
    uint8				mCounter;
};

//=============================================================================

#endif

