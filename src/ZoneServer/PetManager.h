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

#ifndef ANH_ZONESERVER_PETMANAGER_H
#define ANH_ZONESERVER_PETMANAGER_H

#include "PetDevice.h"
#include "PetObject.h"
#include "PlayerObject.h"
#include "RadialMenu.h"
#include "UICallback.h"

#include "Common/OutOfBand.h"
#include "DatabaseManager/Database.h"
#include "MessageLib/MessageLib.h"
#include "Utils/clock.h"
#include "Utils/rand.h"

#include <map>
#include <string>
#include <vector>

class AttackableCreature;
class Food;
class Item;
class NPCObject;

#define gPetManager PetManager::Instance()

//=============================================================================
//
// Creature pets (docs/PETS.md): babies and taming them, their devices in the datapads, calling and storing them, growing,
// what they learn and do. A client only says what it would like: rights, places and states are looked at again.
//
// PetManager.cpp has their life, PetTaming.cpp the babies, PetCommands.cpp the menus and what they learn and are told,
// PetRiding.cpp the mounts, PetCare.cpp food, medicine, tricks, courage and what one learns by their fights.

class PetManager : public UICallback
{
public:
    static PetManager* Instance() { return mSingleton; }
    static void Init(Database* database);

    const common::PetSettings&	rules() const { return mRules; }
    const PetKind*	kind(uint64 id) const;

    // --- their life

    // His, from the database, once he is in the zone.
    void			load(PlayerObject* player);
    // He leaves the zone, or is put somewhere else in it: what he has called is stored.
    void			leaves(PlayerObject* player);
    void			destroy(PlayerObject* player, PetDevice* device);
    void			store(PetObject* pet);
    // Those he has called.
    std::vector<PetObject*>	calledBy(uint64 playerId) const;
    PetDevice*		deviceOf(PetObject* pet) const;
    void			down(PetObject* pet, uint64 by);
    // What it is called; empty: as the client calls its kind.
    std::string		nameOf(const PetKind& kind, const PetData& data) const;
    PetFigures		figuresOf(const PetKind& kind, const PetData& data) const;

    // --- babies
    // Whether the next one of this kind out of a lair is a baby.
    bool			isBaby(uint64 kindId) const;
    // It has what a baby has.
    void			fitBaby(AttackableCreature* creature) const;
    // Its menu for somebody who could tame it; NULL: the client's own.
    RadialMenuPtr	babyMenu(PlayerObject* player, AttackableCreature* baby) const;
    void			tame(PlayerObject* player, uint64 targetId);
    // The deed of a clone (BioEngineer.h): anybody can who could call it when it is grown. The deed is gone then.
    void			tameClone(PlayerObject* player, Item* deed, uint64 kindId, bool aggressive);

    // --- menus and texts
    RadialMenuPtr	deviceMenu(PlayerObject* player, PetDevice* device);
    void			deviceChosen(PlayerObject* player, PetDevice* device, uint32 item);
    RadialMenuPtr	bodyMenu(PlayerObject* player, PetObject* pet);
    void			bodyChosen(PlayerObject* player, PetObject* pet, uint32 item);
    void			sendDeviceAttributes(PlayerObject* player, PetDevice* device);
    void			sendBodyAttributes(PlayerObject* player, PetObject* pet);

    // --- words
    void			heard(PlayerObject* speaker, const std::string& said);
    // `name`: the one that is meant, `targetId`: chosen by its number, else all of them.
    void			tellPet(PlayerObject* player, uint64 targetId, const std::string& said);

    // --- riding
    void			ride(PlayerObject* player, PetObject* pet);
    void			riderGotOff(PlayerObject* player, PetObject* pet);
    // He has one out that is trained for it, whether he sits on it or not.
    bool			hasMountOut(uint64 playerId) const;
    void			gallop(PlayerObject* player);
    void			stopGallop(PlayerObject* player);
    // Whether he can fight from where he sits: only plain attacks, from a creature that doesn't gallop. He is told if not.
    bool			mayFight(PlayerObject* player, bool plain);

    // --- care
    // Something is dropped on it.
    void			dropOn(PlayerObject* player, PetObject* pet, Item* thing);
    bool			isPetMedicine(Item* item) const;
    // Medicine for pets; true: it was some, and that is dealt with.
    bool			useMedicine(PlayerObject* player, Item* pack, uint64 targetId);
    // /emboldenpets and /enragepets, with what they cost for one pet. 0: it hasn't happened.
    uint64			rally(PlayerObject* player, bool enrages, int32 health, int32 action, int32 mind);
    void			gesture(PlayerObject* player, uint64 targetId, uint32 emote);
    // Somebody has died: a pet may have helped.
    void			killed(NPCObject* target);

    // --- giving one away
    // A device in the trade window: he is told why he can't offer it.
    bool			offer(PlayerObject* player, PlayerObject* other, PetDevice* device);
    // It is his, and stored.
    bool			mayGive(PlayerObject* player, PetDevice* device) const;
    bool			hasRoom(PlayerObject* player, int pets) const;
    // The database has done it. Either of them may have left the zone (NULL).
    void			handOver(PlayerObject* giver, PlayerObject* receiver, uint64 deviceId);

    virtual void	handleUIEvent(uint32 action, int32 element, BString inputStr = "", UIWindow* window = nullptr);

private:
    explicit PetManager(Database* database);

    struct Taming
    {
        uint64	player;
        uint64	at;			// the next look
        int		said;
        bool	waits;		// for the database: it is his
    };

    struct Spot
    {
        glm::vec3	position;
        glm::quat	direction;
        uint64		room;
    };

    // --- life
    common::PetKeeper	_keeperOf(PlayerObject* player) const;
    PetDevice*		_deviceById(PlayerObject* player, uint64 id) const;
    std::vector<PetDevice*>	_devicesOf(PlayerObject* player) const;
    PetObject*		_bodyOf(PetDevice* device) const;
    // `fresh`: just tamed, he sees it at once if he may.
    void			_ask(uint64 playerId, const std::string& condition, const std::string& value, uint64 instead, bool fresh = false);
    bool			_read(DatabaseResult* result, PetData& data) const;
    PetDevice*		_add(PlayerObject* player, const PetData& data);
    void			_call(PlayerObject* player, PetDevice* device);
    std::string		_whyNotCall(PlayerObject* player, PetDevice* device) const;
    // `spot`: there and not beside him.
    PetObject*		_callNow(PlayerObject* player, PetDevice* device, const Spot* spot = NULL);
    void			_store(PetObject* pet);
    void			_save(PetDevice* device);
    void			_write(PetDevice* device);
    void			_drawAnew(PetDevice* device);
    bool			_process(uint64 callTime, void* ref);
    void			_processPet(PetObject* pet, uint64 now);
    bool			_swims(PetObject* pet) const;

    // --- growing
    int				_steps(const PetData& data) const;
    // Up to which step it can carry somebody; -1: it never can.
    int				_lastRideable(const PetKind& kind, const PetData& data) const;
    void			_attend(PetDevice* device);
    void			_grow(PlayerObject* player, PetDevice* device);
    void			_askGrowth(PlayerObject* player, PetDevice* device);
    void			_refit(PetDevice* device, PetObject* pet);
    void			_moreExperience(PlayerObject* player, PetDevice* device, uint32 bit);

    // --- babies
    // A text of npc_reaction/flytext, pet/pet_menu or error_message with its file; NULL if he can.
    const char*		_whyNotTame(PlayerObject* player, AttackableCreature* baby) const;
    void			_processTaming(uint64 now);
    void			_release(AttackableCreature* baby, PlayerObject* player, bool angry);
    void			_tamed(PlayerObject* player, AttackableCreature* baby);

    // --- commands
    bool			_canTeach(PlayerObject* player, PetDevice* device, int command) const;
    void			_program(PlayerObject* player, PetObject* pet, int command);
    void			_learn(PetObject* pet, PlayerObject* player, const std::string& word);
    void			_tell(PetObject* pet, PlayerObject* player, const std::string& said, uint64 targetId);
    void			_obey(PetObject* pet, PlayerObject* player, int command, uint64 targetId);
    void			_listCommands(PlayerObject* player, PetDevice* device);
    void			_awaken(PlayerObject* player, PetObject* pet);

    // --- riding
    const PetMount*	_mountOf(const PetKind& kind) const;
    bool			_fitsSaddle(const PetKind& kind, const PetData& data) const;
    void			_trainMount(PlayerObject* player, PetObject* pet);
    void			_loseSaddle(PlayerObject* player, PetDevice* device);
    void			_changeBody(PlayerObject* player, PetDevice* device);
    // How fast it is with its rider now.
    void			_pace(PetObject* pet, uint64 now);
    void			_windDown(uint64 device);

    // --- care
    bool			_isHungry(PetObject* pet) const;
    int				_eats(PetObject* pet) const;
    void			_ate(PlayerObject* player, PetObject* pet, Food* food);
    void			_feed(PlayerObject* player, PetObject* pet);
    void			_feedWith(PlayerObject* player, PetObject* pet, Food* food);
    void			_vitalityPack(PlayerObject* player, PetDevice* device, Item* pack);
    void			_complain(PetObject* pet, uint64 now);
    void			_trick(PetObject* pet, PlayerObject* player, int number);

    // --- giving one away
    // A text of pet/pet_menu; NULL if he can.
    const char*		_whyNotGive(PlayerObject* giver, PlayerObject* receiver, PetDevice* device) const;
    void			_transfer(PetObject* pet, PlayerObject* player, uint64 targetId);

    static PetManager*				mSingleton;
    Database*						mDatabase;
    common::PetSettings				mRules;
    std::map<uint64, PetKind>		mKinds;
    std::map<std::string, PetMount>	mMounts;		// by the body
    std::map<uint64, std::vector<uint64> >	mCalled;	// player, pets
    std::map<uint64, Taming>		mTamings;		// by the creature
    // When it has had enough of galloping, and until when it is winded after that, by the device.
    struct Gallop
    {
        uint64	ends = 0;		// 0: it doesn't
        uint64	winded = 0;
    };
    std::map<uint64, Gallop>		mGallops;
    std::map<uint64, uint64>		mStimpackAt;	// when somebody can use the next one made for pets
    std::map<uint64, uint64>		mToldAt;		// that he can't fight from up there
    std::map<uint64, uint64>		mGrowthAsked;	// player, the device it is about
    uint64							mLooked = 0;	// at the growing
    uint64							mSaved = 0;
};

//=============================================================================

namespace pets {

inline uint64 now()
{
    return Anh_Utils::Clock::getSingleton()->getLocalTime();
}

inline void say(const PlayerObject* player, const char* key, int number = 0, const char* file = "pet/pet_menu")
{
    gMessageLib->SendSystemMessage(::common::OutOfBand(file, key, 0, 0, 0, number), player);
}

inline float apart(const Object* a, const Object* b)
{
    return glm::distance(a->getWorldPosition(), b->getWorldPosition());
}

inline bool canAct(PlayerObject* player)
{
    return player && player->isConnected() && !player->isIncapacitated() && !player->isDead();
}

inline bool happens(double percent)
{
    return gRandom->getRand() % 10000 < percent * 100.0;
}

}

#endif
