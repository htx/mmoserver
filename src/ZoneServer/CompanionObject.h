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

#ifndef ANH_ZONESERVER_COMPANIONOBJECT_H
#define ANH_ZONESERVER_COMPANIONOBJECT_H

#include "AttackableCreature.h"

#include <glm/glm.hpp>

#include <vector>

class IntangibleObject;

// What it is busy with, besides fighting.
enum CompanionTask
{
    CompanionTask_Follow,
    CompanionTask_Stay,
    CompanionTask_Patrol
};

struct CompanionPlace
{
    uint64		room;
    glm::vec3	position;		// in it
    glm::vec3	world;
};

// Somebody's droid or pet that has been called from its device in the datapad (docs/DROIDS.md, docs/PETS.md). It walks
// and fights as other creatures do, but never dies: whoever brings it down has it lying there until its master sees to
// it. What it is told is done by Companions, what only one kind of them does by the DroidManager and the PetManager.
class CompanionObject : public AttackableCreature
{
public:
    virtual ~CompanionObject();

    uint64			owner() const { return mOwner; }
    uint64			device() const { return mDevice; }
    virtual uint64	masterId() const { return mOwner; }

    virtual void	incap();
    // Up again; what is empty has a point.
    void			getUp();
    // "Will absolutely not recapacitate for at least 2 minutes" (notes of publish 5): so long yet, in ms.
    uint64			waitsToWake() const;
    // Healed: then it is up by itself.
    virtual bool	wakeUp();
    // An aggressive creature that sees it goes for it.
    virtual bool	isPrey() const { return false; }
    // How it follows (Followers::follow): how fast at most, and from where on it is put beside him; 0: as usual.
    virtual float	fastest() const { return 0.0f; }
    virtual float	beside() const { return 0.0f; }
    virtual bool	attackableFor(PlayerObject* attacker);

    // It fights this one; false if it can't.
    bool			attack(CreatureObject* target);
    void			breakOff();

    virtual void	handleEvents(void);

    // Health, action and mind and their wounds, from its line in the database and back. -1: all it has.
    void			putBack(const int (&pools)[3], const int (&wounds)[3]);
    void			remember(int (&pools)[3], int (&wounds)[3]);

    // --- what is kept about it while it is out
    CompanionTask	task = CompanionTask_Follow;
    uint64			leader = 0;				// whom it follows
    float			behind = 0.0f;
    std::vector<CompanionPlace>	patrol;
    size_t			patrolNext = 0;
    uint64			guards = 0;				// 0: nobody
    uint64			friendId = 0;			// may give it orders, too

    int				learns = -1;			// the command whose word it waits for
    int				special = -1;			// 0 or 1: with this one of its special attacks next
    bool			fought = false;
    bool			heldBack = false;		// it was told to stop: it doesn't defend itself in this fight
    uint64			foughtAt = 0;			// the last time
    uint64			disabledAt = 0;
    uint64			masterLeftAt = 0;

protected:
    CompanionObject(IntangibleObject* device, uint64 owner);

    void			_setRanged(bool ranged, float range);
    // It lies there.
    virtual void	_down(uint64 by) = 0;
    // The client's type options while it has nothing to fight.
    virtual uint32	_idleOptions() const { return 0; }

    bool	mFights = false;

private:
    uint64	mOwner;
    uint64	mDevice;
};

#endif
