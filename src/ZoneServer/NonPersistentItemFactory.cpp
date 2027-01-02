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

#include "NonPersistentItemFactory.h"


#include "Utils/logger.h"

#include "Food.h"
#include "ItemFactory.h"
#include "ObjectFactoryCallback.h"
#include "Weapon.h"
#include "WorldManager.h"
#include "DatabaseManager/Database.h"
#include "DatabaseManager/DatabaseResult.h"
#include "DatabaseManager/DataBinding.h"
#include "DatabaseManager/EachRow.h"
#include "Utils/utils.h"

#include <string>

//=============================================================================

NonPersistentItemFactory* NonPersistentItemFactory::mSingleton  = NULL;

//======================================================================================================================

NonPersistentItemFactory* NonPersistentItemFactory::Instance(void)
{
    if (!mSingleton)
    {
        mSingleton = new NonPersistentItemFactory(WorldManager::getSingletonPtr()->getDatabase());
    }
    return mSingleton;
}


// This constructor prevents the default constructor to be used, as long as the constructor is kept private.

NonPersistentItemFactory::NonPersistentItemFactory() : FactoryBase(NULL)
{
}

//=============================================================================


NonPersistentItemFactory::NonPersistentItemFactory(Database* database) : FactoryBase(database)
{
    _setupDatabindings();
}


//=============================================================================

NonPersistentItemFactory::~NonPersistentItemFactory()
{
    _destroyDatabindings();
    mSingleton = NULL;
}

//=============================================================================

void NonPersistentItemFactory::handleDatabaseJobComplete(void* ref,DatabaseResult* result)
{
    QueryNonPersistentItemFactory* asyncContainer = reinterpret_cast<QueryNonPersistentItemFactory*>(ref);

    switch(asyncContainer->mQueryType)
    {
    case NPQuery_MainData:
    {
        Item* item = _createItem(result, asyncContainer->mId);
        if (!item)
        {
            LOG(WARNING) << "NonPersistentItemFactory: no such item type, for item " << asyncContainer->mId;
            break;
        }

        // To be used when doing item factories.
        if (item->getLoadState() == LoadState_Attributes)
        {
            QueryNonPersistentItemFactory* asContainer = new(mQueryContainerPool.ordered_malloc()) QueryNonPersistentItemFactory(asyncContainer->mOfCallback,NPQuery_Attributes,asyncContainer->mId);
            asContainer->mObject = item;

            mDatabase->executeSqlAsync(this,asContainer,"SELECT attributes.name,item_family_attribute_defaults.attribute_value,attributes.internal"
                                       " FROM %s.item_family_attribute_defaults"
                                       " INNER JOIN %s.attributes ON (item_family_attribute_defaults.attribute_id = attributes.id)"
                                       " WHERE item_family_attribute_defaults.item_type_id = %u ORDER BY item_family_attribute_defaults.attribute_order",
                                       mDatabase->galaxy(),mDatabase->galaxy(),item->getItemType());
           
        }
        else if (item->getLoadState() == LoadState_Loaded && asyncContainer->mOfCallback)
        {
            asyncContainer->mOfCallback->handleObjectReady(item, NULL);
        }
    }
    break;

    case NPQuery_Attributes:
    {
        _buildAttributeMap(asyncContainer->mObject,result);
        if ((asyncContainer->mObject->getLoadState() == LoadState_Loaded) && (asyncContainer->mOfCallback))
        {
            asyncContainer->mOfCallback->handleObjectReady(asyncContainer->mObject, NULL);
        }
    }
    break;

    default:
        break;
    }
    mQueryContainerPool.free(asyncContainer);
}

//=============================================================================
void NonPersistentItemFactory::requestObject(ObjectFactoryCallback* ofCallback,uint64 id,uint16 subGroup,uint16 subType,DispatchClient* client)
{
    requestObject(ofCallback,id, 0);
}

//=============================================================================

void NonPersistentItemFactory::requestObject(ObjectFactoryCallback* ofCallback,uint64 id, uint64 newId)
{
    mDatabase->executeSqlAsync(this,new(mQueryContainerPool.ordered_malloc()) QueryNonPersistentItemFactory(ofCallback,NPQuery_MainData,newId),
                               "SELECT item_family_attribute_defaults.family_id, item_family_attribute_defaults.item_type_id, item_types.object_string, item_types.stf_name, item_types.stf_file, item_types.stf_detail_file"
                               " FROM %s.item_types"
                               " INNER JOIN %s.item_family_attribute_defaults ON (item_types.id = item_family_attribute_defaults.item_type_id AND item_family_attribute_defaults.attribute_id = 1)"
                               " WHERE (item_types.id = %" PRIu64 ")",mDatabase->galaxy(),mDatabase->galaxy(),id);
   
}

//=============================================================================

// What it is made of the player gets; until then nothing but food and weapons, which show whether one has learned them,
// differs from a plain item.
Item* NonPersistentItemFactory::_newItem(uint32 family)
{
    return family == ItemFamily_Foods ? new Food() : family == ItemFamily_Weapon ? new Weapon() : new Item();
}

//=============================================================================

void NonPersistentItemFactory::loadTypes(const std::set<uint32>& types)
{
    if (types.empty())
    {
        return;
    }
    std::string ids;
    for (uint32 type : types)
    {
        ids += (ids.empty() ? "" : ",") + std::to_string(type);
    }
    const std::string db = std::string(mDatabase->galaxy()) + ".";
    eachRow(mDatabase, "SELECT t.id, d.family_id, t.object_string, t.stf_name, t.stf_file, t.stf_detail_file FROM " + db + "item_types t"
        " INNER JOIN " + db + "item_family_attribute_defaults d ON (d.item_type_id = t.id AND d.attribute_id = 1)"
        " WHERE t.id IN (" + ids + ")", [this] (sql::ResultSet& row) {
            mTypes[row.getUInt(1)] = Type{row.getUInt(2), row.getString(3).c_str(), row.getString(4).c_str(), row.getString(5).c_str(),
                                          row.getString(6).c_str(), NpcTemplates::Attributes(), BString()};
        });
    eachRow(mDatabase, "SELECT d.item_type_id, a.id, a.name, a.internal, d.attribute_value FROM " + db + "item_family_attribute_defaults d"
        " INNER JOIN " + db + "attributes a ON (a.id = d.attribute_id)"
        " WHERE d.item_type_id IN (" + ids + ") ORDER BY d.item_type_id, d.attribute_order", [this] (sql::ResultSet& row) {
            const auto type = mTypes.find(row.getUInt(1));
            if (type != mTypes.end())
            {
                const auto key = mKeys.emplace(row.getUInt(2), NpcTemplates::AttributeKey{row.getString(3).c_str(), row.getUInt(4) != 0});
                type->second.attributes.push_back(NpcTemplates::Attribute{&key.first->second, row.getString(5).c_str()});
            }
        });
    // Without migration 412 nothing has a name of its own.
    bool names = false;
    eachRow(mDatabase, std::string("SELECT 1 FROM information_schema.tables WHERE table_schema = '") + mDatabase->galaxy() + "' AND table_name = 'item_type_names'", [&names] (sql::ResultSet&) { names = true; });
    if (names)
    {
        eachRow(mDatabase, "SELECT item_type_id, name FROM " + db + "item_type_names", [this] (sql::ResultSet& row) {
            const auto type = mTypes.find(row.getUInt(1));
            if (type != mTypes.end())
            {
                type->second.ownName = row.getString(2).c_str();
            }
        });
    }
}

Item* NonPersistentItemFactory::createItem(uint32 type, uint64 newId) const
{
    const auto known = mTypes.find(type);
    if (known == mTypes.end())
    {
        LOG(WARNING) << "NonPersistentItemFactory: item type " << type << " wasn't loaded";
        return NULL;
    }
    Item* item = _newItem(known->second.family);
    item->mModel		= known->second.model;
    item->mName			= known->second.name;
    item->mNameFile		= known->second.nameFile;
    item->mDetailFile	= known->second.detailFile;
    item->setId(newId);
    item->setItemFamily(known->second.family);
    item->setItemType(type);
    NpcTemplates::addAttributes(item, known->second.attributes);
    if (known->second.ownName.getLength())
    {
        item->setCustomName(known->second.ownName.getAnsi());
    }
    return item;
}

//=============================================================================

Item* NonPersistentItemFactory::_createItem(DatabaseResult* result, uint64 newId)
{
    if (!result->getRowCount()) {
    	return nullptr;
    }

    ItemIdentifier	itemIdentifier;

    result->getNextRow(mItemIdentifierBinding,(void*)&itemIdentifier);
    result->resetRowIndex();

    Item* item = _newItem(itemIdentifier.mFamilyId);
    result->getNextRow(mItemBinding,item);

    item->setId(newId);
    item->setItemFamily(itemIdentifier.mFamilyId);
    item->setItemType(itemIdentifier.mTypeId);
    item->setLoadState(LoadState_Attributes);
    return item;
}

//=============================================================================

void NonPersistentItemFactory::_setupDatabindings()
{
    mItemBinding = mDatabase->createDataBinding(4);
    mItemBinding->addField(DFT_bstring,offsetof(Item,mModel),256,2);
    mItemBinding->addField(DFT_bstring,offsetof(Item,mName),64,3);
    mItemBinding->addField(DFT_bstring,offsetof(Item,mNameFile),64,4);
    mItemBinding->addField(DFT_bstring,offsetof(Item,mDetailFile),64,5);

    mItemIdentifierBinding = mDatabase->createDataBinding(2);
    mItemIdentifierBinding->addField(DFT_uint32,offsetof(ItemIdentifier,mFamilyId),4,0);
    mItemIdentifierBinding->addField(DFT_uint32,offsetof(ItemIdentifier,mTypeId),4,1);

}

//=============================================================================

void NonPersistentItemFactory::_destroyDatabindings()
{
    mDatabase->destroyDataBinding(mItemBinding);
    mDatabase->destroyDataBinding(mItemIdentifierBinding);
}

//=============================================================================

