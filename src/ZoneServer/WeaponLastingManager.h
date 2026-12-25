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

#ifndef ANH_ZONESERVER_WEAPONLASTINGMANAGER_H
#define ANH_ZONESERVER_WEAPONLASTINGMANAGER_H

#include <functional>
#include <map>
#include <string>
#include <utility>

#include "Utils/typedefs.h"

#define gWeaponLastingManager WeaponLastingManager::getSingletonPtr()

class CreatureObject;
class Database;
class PlayerObject;
class Weapon;

// Weapons that poison, infect or burn whom they hit, a number of times (docs/LOOT.md, "Damage over time on weapons";
// KNOWN_ISSUES #165). What it does to somebody is LastingManager's; this counts the uses. The weapon in memory knows what is
// left; the database is told every ten seconds, and when the weapon is put away, its owner is saved or the zone shuts down.
class WeaponLastingManager
{
public:
    static WeaponLastingManager*	Init(Database* database);
    static WeaponLastingManager*	getSingletonPtr() {
        return mSingleton;
    }

    // He has hit somebody with it, whom he may fight, and has learned to use it. Each of its poisons and the like is tried
    // on the target and loses a use, whether it takes hold or not; none on what can't suffer from it.
    void	hit(PlayerObject* player, Weapon* weapon, CreatureObject* target, uint32 xpType);

    // Tells the database of the uses since the last time, then calls `then`, at once if there were none.
    void	save(std::function<void ()> then = {});
    // The same, and waits for it.
    void	saveAndWait();

private:
    explicit WeaponLastingManager(Database* database);

    // Scheduler callback, every ten seconds.
    bool	_process(uint64 callTime, void* ref);
    // Of what is in mUsed; empty if there is nothing.
    std::string	_statement() const;

    static WeaponLastingManager*	mSingleton;
    Database*						mDatabase;
    // How many uses the database doesn't know of, by weapon and which of its three.
    std::map<std::pair<uint64, int>, uint32>	mUsed;
};

#endif
