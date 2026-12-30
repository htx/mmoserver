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

#ifndef ANH_ZONESERVER_NON_PERSISTENT_NPC_FACTORY_H
#define ANH_ZONESERVER_NON_PERSISTENT_NPC_FACTORY_H

#include "DatabaseManager/DatabaseCallback.h"
#include "FactoryBase.h"
#include "NpcTemplates.h"

#include <glm/glm.hpp>
#include <glm/gtx/quaternion.hpp>

#include <deque>

class NPCObject;
class Object;
class DatabaseResult;

#define	 gNonPersistentNpcFactory	NonPersistentNpcFactory::Instance()

//=============================================================================
// class WorldManager;

// class Database;
// class DataBinding;
// class DispatchClient;
// class ObjectFactoryCallback;
// class NPCObject;

// class SpawnData;
// class LairData;

//=============================================================================

// Makes creatures and lairs from their templates (NpcTemplates).

class NonPersistentNpcFactory : public FactoryBase
{
public:
    static NonPersistentNpcFactory* Instance(void);
    /*
    static inline NonPersistentNpcFactory* Instance(void)
    {
    	if (!mSingleton)
    	{
    		// mSingleton = new NonPersistentNpcFactory(WorldManager::getSingletonPtr()->getDatabase());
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

    void	handleDatabaseJobComplete(void* ref,DatabaseResult* result);
    void	requestObject(ObjectFactoryCallback* ofCallback,uint64 id,uint16 subGroup,uint16 subType,DispatchClient* client);
    // void	requestObject(ObjectFactoryCallback* ofCallback,uint64 id, uint64 npcNewId);
    // void	requestObject(ObjectFactoryCallback* ofCallback,uint64 templateId, uint64 npcNewId, const SpawnData spawn);
    // void	requestObject(ObjectFactoryCallback* ofCallback,uint64 templateId, uint64 npcNewId, const LairData lairData);

    // Makes what was requested, a number in each pass of the main loop.
    void			process(void);

    // Upgraded versions
    void			requestLairObject(ObjectFactoryCallback* ofCallback, uint64 templateId, uint64 npcNewId);
    // void			requestNpcObject(ObjectFactoryCallback* ofCallback, uint64 creatureTemplateId, uint64 npcNewId, uint64 parentLairId);
    void			requestNpcObject(ObjectFactoryCallback* ofCallback,
                                     uint64 creatureTemplateId,
                                     uint64 npcNewId,
                                     uint64 spawnCellId,
                                     const glm::vec3& spawnPosition,
                                     const glm::quat&	spawnDirection,
                                     uint64 respawnDelay,
                                     uint64 parentLairId = 0,
                                     bool baby = false);

    // NULL: there is none.
    const NpcTemplates::Npc*	templateOf(uint64 id) const { return mTemplates.npc(id); }


protected:
    NonPersistentNpcFactory(Database* database);
    ~NonPersistentNpcFactory();

private:
    struct Request
    {
        ObjectFactoryCallback*	callback;
        bool					lair;
        uint64					templateId;
        uint64					id;
        // Creatures only:
        uint64					spawnCellId;
        glm::vec3				spawnPosition;
        glm::quat				spawnDirection;
        uint64					respawnDelay;
        uint64					parentLairId;
        bool					baby;
    };

    // NULL: it can't be made.
    Object*				_createLair(const Request& request);
    Object*				_createNpc(const Request& request);
    NPCObject*			createNonPersistentNpc(const NpcTemplates::Npc& npcTemplate, uint64 templateId, uint64 npcNewId, uint64 controllingObject);

    static NonPersistentNpcFactory*	mSingleton;
    static bool						mInsFlag;

    const NpcTemplates				mTemplates;
    std::deque<Request>				mRequests;
};

//=============================================================================

#endif

