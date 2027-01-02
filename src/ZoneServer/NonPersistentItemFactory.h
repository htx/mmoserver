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

#ifndef ANH_ZONESERVER_NON_PERSISTENT_ITEM_FACTORY_H
#define ANH_ZONESERVER_NON_PERSISTENT_ITEM_FACTORY_H

#include "FactoryBase.h"
#include "NpcTemplates.h"

#include <set>
#include <unordered_map>

#define	 gNonPersistentItemFactory	NonPersistentItemFactory::Instance()

//=============================================================================


//=============================================================================

class NonPersistentItemFactory : public FactoryBase
{
public:
    static NonPersistentItemFactory* Instance(void);
    /*
    static inline NonPersistentItemFactory*	Instance(void)
    {
    	if (!mSingleton)
    	{
    		mSingleton = new NonPersistentItemFactory(WorldManager::getSingletonPtr()->getDatabase());
    	}
    	return mSingleton;
    }
    */

    static inline void deleteFactory(void)
    {
        if (mSingleton)
        {
            delete mSingleton;
            mSingleton = 0;
        }
    }

    void			handleDatabaseJobComplete(void* ref,DatabaseResult* result);
    void			requestObject(ObjectFactoryCallback* ofCallback,uint64 id,uint16 subGroup,uint16 subType,DispatchClient* client);
    void			requestObject(ObjectFactoryCallback* ofCallback,uint64 id, uint64 newId);

    // Reads these item types with their standard values, once at the zone's start. Waits for the database.
    void			loadTypes(const std::set<uint32>& types);
    // A temporary item of a type that was loaded, at once; NULL if it wasn't.
    Item*			createItem(uint32 type, uint64 newId) const;

protected:
    NonPersistentItemFactory(Database* database);
    ~NonPersistentItemFactory();

private:
    // This constructor prevents the default constructor to be used, since it is private.
    NonPersistentItemFactory();

    void			_setupDatabindings();
    void			_destroyDatabindings();

    struct Type
    {
        uint32						family;
        BString						model, name, nameFile, detailFile;
        NpcTemplates::Attributes	attributes;
        BString						ownName;		// item_type_names: where the client's name isn't enough
    };

    Item* _createItem(DatabaseResult* result, uint64 newId);
    static Item* _newItem(uint32 family);

    std::unordered_map<uint32, NpcTemplates::AttributeKey>	mKeys;
    std::unordered_map<uint32, Type>						mTypes;

    static NonPersistentItemFactory*	mSingleton;
    DataBinding*	mItemIdentifierBinding;
    DataBinding*	mItemBinding;
};

//=============================================================================



#endif

