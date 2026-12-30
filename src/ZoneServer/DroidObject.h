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

#include "CompanionObject.h"
#include "DroidData.h"

class DroidDevice;

enum DroidErrand
{
    DroidErrand_None,
    DroidErrand_Harvest,
    DroidErrand_Trap,
    DroidErrand_Repair,
    DroidErrand_Recharge,
    DroidErrand_Stimpack
};

// A droid that has been called (docs/DROIDS.md). The DroidManager thinks for it.
class DroidObject : public CompanionObject
{
public:
    DroidObject(DroidDevice* device, uint64 owner);
    virtual ~DroidObject();

    // Its health, action and mind, weapon, damage and armour, by what the device says.
    void			fitOut(const DroidType& type, const DroidData& data);
    void			setRanged(bool ranged);
    void			wear(int frame, int trim);

    virtual void	prepareCustomRadialMenu(CreatureObject* creature, uint8 itemCount);
    virtual void	handleObjectMenuSelect(uint8 messageType, Object* source);
    virtual void	sendAttributes(PlayerObject* player);
    // The talk with one that has a personality: he teaches it that way.
    virtual void	filterConversationOptions(ConversationPage* page, std::vector<ConversationOption*>* filteredOptions, PlayerObject* player);
    virtual uint32	handleConversationEvent(ActiveConversation* av, ConversationPage* page, ConversationOption* option, PlayerObject* player);
    virtual bool	preProcessfilterConversation(ActiveConversation* av, Conversation* conversation, PlayerObject* player);

    // --- what the manager keeps about it while it is out
    DroidErrand		errand = DroidErrand_None;
    uint64			errandFor = 0;
    uint64			errandUntil = 0;
    uint64			askedBy = 0;
    std::vector<uint64>	corpses;			// to harvest by itself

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

protected:
    virtual void	_down(uint64 by);
    // Only one with a personality is spoken to (8 for the client).
    virtual uint32	_idleOptions() const { return mTalks ? 0x8 : 0; }

private:
    bool	mTalks = false;
    uint32	mTalkGroup = 0;
};

#endif
