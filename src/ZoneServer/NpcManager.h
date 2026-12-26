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

#ifndef ANH_ZONESERVER_NPC_MANAGER_H
#define ANH_ZONESERVER_NPC_MANAGER_H


#include "NPCObject.h"
#include "DatabaseManager/DatabaseCallback.h"
#include "Utils/typedefs.h"
#include "ObjectFactoryCallback.h"
#include "WildLairs.h"

#include <string>
#include <vector>
#include <glm/glm.hpp>

//=============================================================================

class AttackableCreature;
class CreatureObject;
class Database;
class NPCObject;
class SpawnData;
class Weapon;
struct CombatAttack;
struct CreatureSpecial;

//======================================================================================================================
//
// Container for asyncronous database queries
//
enum NpcQuery
{
    NpcQuery_Lairs = 0
};

class NpcAsyncContainer
{
public:
    NpcAsyncContainer(NpcQuery query) {
        mQuery = query;
    }
    NpcQuery mQuery;
};


//=============================================================================


class NpcManager  : public ObjectFactoryCallback, public DatabaseCallback
{
public:
    // A creature starts a fight: both sides go on each other's defender
    // lists and into combat now, not at the creature's first hit.
    bool	engage(CreatureObject* attacker, uint64 defenderId) {
        return _verifyCombatState(attacker, defenderId);
    }

    static NpcManager* Instance(void);

    static inline void deleteManager(void)
    {
        if (mInstance)
        {
            delete mInstance;
            mInstance = 0;
        }
    }

    // Inherited  interface that we have to provide.
    virtual void	handleObjectReady(Object* object);
    virtual void    handleDatabaseJobComplete(void* ref, DatabaseResult* result);

    // void	addCreature(uint64 creatureId, const SpawnData *spawn);
    void	handleExpiredCreature(uint64 creatureId);
    // void	removeNpc(uint64 npcId);
    bool	handleAttack(CreatureObject *attacker, uint64 targetId);
    // A shot that was meant for somebody else: no fight begins with it.
    void	hitBy(CreatureObject* attacker, CreatureObject* bystander);

    uint64	handleNpc(NPCObject* npc, uint64 timeOverdue, NPCObject::Npc_AI_State queue);	// queue: the one it is in

    void	loadLairs(void);
    WildLairs&	wildLairs(void) {
        return mWildLairs;
    }

    // Distance from a point to the nearest city's edge on this planet (the
    // cities' circles), or a very large number if the planet has none.
    // Random lairs use it to keep to their distance band (docs/SPAWNS.md).
    float	distanceToNearestCity(const glm::vec3& position) const;
    // The name of the city whose area is nearest to a position, if that
    // area's edge is within the given distance; empty otherwise.
    std::string	nearestCityName(const glm::vec3& position, float within) const;


protected:
    NpcManager(Database* database);
    ~NpcManager();

private:
    // This constructor prevents the default constructor to be used, since it is private.
    NpcManager();

    // Simulated Combat Manager
    bool	_verifyCombatState(CreatureObject* attacker, uint64 defenderId);

    uint8	_executeAttack(CreatureObject* attacker,CreatureObject* defender,Weapon* weapon);
    // Whether this attack is one of the creature's special attacks: 0 or 1 for
    // the first or the second, and then its effect is added to the attack; -1 for
    // a plain one.
    // poison: its strength is 0 if the attack leaves neither poison nor disease; its pool is empty for the
    // one the attack hits.
    int		_chooseSpecial(AttackableCreature* attacker, CreatureObject* defender, CombatAttack& attack, CreatureSpecial& poison);
    void	_poison(AttackableCreature* attacker, CreatureObject* defender, const CreatureSpecial& poison, const std::string& hit, const std::string& name);
    void	setTargetDirection(AttackableCreature* npc);
    // void			_setupDatabindings();
    // void			_destroyDatabindings();

    struct CityCircle
    {
        float x;
        float z;
        float radius;
        std::string name;
    };
    std::vector<CityCircle>	mCities;
    void	_loadLairRows(void);
    WildLairs	mWildLairs;

    static NpcManager* mInstance;
    Database* mDatabase;
    // DataBinding*	mItemIdentifierBinding;
    // DataBinding*	mItemBinding;
};

//=============================================================================



#endif

