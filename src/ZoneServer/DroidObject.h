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

#ifndef ANH_ZONESERVER_DROIDOBJECT_H
#define ANH_ZONESERVER_DROIDOBJECT_H

#include "AttackableCreature.h"
#include "DroidData.h"

class DroidDevice;

// What it is busy with, besides fighting.
enum DroidTask
{
    DroidTask_Follow,
    DroidTask_Stay,
    DroidTask_Patrol
};

enum DroidErrand
{
    DroidErrand_None,
    DroidErrand_Harvest,
    DroidErrand_Trap,
    DroidErrand_Repair,
    DroidErrand_Recharge,
    DroidErrand_Stimpack
};

struct DroidPlace
{
    uint64		room;
    glm::vec3	position;		// in it
    glm::vec3	world;
};

// A droid that has been called (docs/DROIDS.md). It walks and fights as other creatures do, but never dies: whoever brings
// it down has it lying there, disabled, until its master sees to it. The DroidManager thinks for it.
class DroidObject : public AttackableCreature
{
public:
    DroidObject(DroidDevice* device, uint64 owner);
    virtual ~DroidObject();

    uint64			owner() const { return mOwner; }
    uint64			device() const { return mDevice; }
    virtual uint64	masterId() const { return mOwner; }

    // Its health, action and mind, weapon, damage and armour, by what the device says.
    void			fitOut(const DroidType& type, const DroidData& data);
    void			setRanged(bool ranged);
    // As the device remembers it.
    void			putBack(const DroidData& data);
    void			remember(DroidData& data);
    void			wear(int frame, int trim);

    virtual void	incap();
    // Up again; what is empty has a point.
    void			getUp();
    virtual bool	attackableFor(PlayerObject* attacker);

    // It fights this one; false if it can't.
    bool			attack(CreatureObject* target);
    void			breakOff();

    virtual void	handleEvents(void);
    virtual void	prepareCustomRadialMenu(CreatureObject* creature, uint8 itemCount);
    virtual void	handleObjectMenuSelect(uint8 messageType, Object* source);
    virtual void	sendAttributes(PlayerObject* player);
    // The talk with one that has a personality: he teaches it that way.
    virtual void	filterConversationOptions(ConversationPage* page, std::vector<ConversationOption*>* filteredOptions, PlayerObject* player);
    virtual uint32	handleConversationEvent(ActiveConversation* av, ConversationPage* page, ConversationOption* option, PlayerObject* player);
    virtual bool	preProcessfilterConversation(ActiveConversation* av, Conversation* conversation, PlayerObject* player);

    // --- what the manager keeps about it while it is out
    DroidTask		task = DroidTask_Follow;
    uint64			leader = 0;				// whom it follows
    float			behind = 0.0f;
    std::vector<DroidPlace>	patrol;
    size_t			patrolNext = 0;
    uint64			guards = 0;				// 0: nobody
    uint64			friendId = 0;			// may give it orders, too

    DroidErrand		errand = DroidErrand_None;
    uint64			errandFor = 0;
    uint64			errandUntil = 0;
    uint64			askedBy = 0;
    std::vector<uint64>	corpses;			// to harvest by itself

    int				learns = common::DroidCommand_None;	// the word it waits for
    bool			fought = false;
    uint64			foughtAt = 0;			// the last time
    uint64			disabledAt = 0;
    uint64			masterLeftAt = 0;
    uint64			lowPowerAt = 0;
    uint64			repairsAt = 0;			// itself and others
    uint64			trapAt = 0;				// the next one, not before
    uint64			stimpackAt = 0;
    uint64			chatterAt = 0;

    bool			effectsOn = false;
    size_t			effectNext = 0;
    uint64			effectAt = 0;
    uint64			barkAt = 0;
    std::map<uint64, bool>	near;			// who has been in the barker's reach

    int				bombLeft = -1;			// counts down; -1: doesn't
    uint64			bombAt = 0;
    uint64			bombBy = 0;

    int				track = -1;				// that it plays or records
    bool			records = false;
    uint64			trackUntil = 0;
    uint32			recorded = 0;			// the song

private:
    uint64	mOwner;
    uint64	mDevice;
    bool	mFights = false;
    bool	mTalks = false;
    uint32	mTalkGroup = 0;
};

#endif
