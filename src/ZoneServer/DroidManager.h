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

#ifndef ANH_ZONESERVER_DROIDMANAGER_H
#define ANH_ZONESERVER_DROIDMANAGER_H

#include "DroidDevice.h"
#include "DroidObject.h"
#include "ObjectFactoryCallback.h"
#include "RadialMenu.h"
#include "UICallback.h"

#include "Common/OutOfBand.h"
#include "DatabaseManager/Database.h"

#include <deque>
#include <functional>
#include <map>
#include <memory>
#include <set>
#include <string>

class AttackableCreature;
class CraftingStation;
class Item;
class ManufacturingSchematic;
class Medicine;
class PlayerStructure;
class Resource;
class ResourceContainer;
class Scout;

#define gDroidManager DroidManager::Instance()

//=============================================================================
//
// Players' droids (docs/DROIDS.md): their devices in the datapads, calling and storing them, what they are told, their
// power and what their modules do. A client only says what it would like: rights, places and states are looked at again.
//
// DroidManager.cpp has their life, DroidCommands.cpp the menus and what they are told, DroidModules.cpp and
// DroidPerformance.cpp the modules, DroidMaintenance.cpp the runs to structures, DroidRepair.cpp what mends them.

class DroidManager : public UICallback, public ObjectFactoryCallback
{
public:
    static DroidManager* Instance() { return mSingleton; }
    static void Init(Database* database);

    // How many somebody can have ("Droid Transfer", swganh wiki).
    static const int kMostDroids = 5;

    // --- their life

    // His, from the database, once he is in the zone.
    void			load(PlayerObject* player);
    // He leaves the zone, or is put somewhere else in it: what he has called is stored.
    void			leaves(PlayerObject* player);
    bool			isDroidDeed(uint32 itemType) const { return mTypes.count(itemType) != 0; }
    void			useDeed(PlayerObject* player, Item* deed);
    // The device goes, and all there is in it.
    // `exploded`: whatever it is doing, and its line in the database is gone already.
    void			destroy(PlayerObject* player, DroidDevice* device, bool exploded = false);
    // The one he has called, or NULL.
    DroidObject*	calledBy(uint64 playerId) const;
    DroidDevice*	deviceOf(DroidObject* droid) const;
    void			disabled(DroidObject* droid, uint64 by);
    int				poolOf(const DroidType& type, const DroidData& data) const;
    bool			canFight(const DroidType& type, const DroidData& data) const;
    const DroidType*	typeOf(uint32 deed) const;
    // Whether a schematic makes a droid's deed.
    static bool		makesDroid(const char* schematic);

    // --- menus and texts
    RadialMenuPtr	deviceMenu(PlayerObject* player, DroidDevice* device);
    void			deviceChosen(PlayerObject* player, DroidDevice* device, uint32 item);
    RadialMenuPtr	bodyMenu(PlayerObject* player, DroidObject* droid);
    void			bodyChosen(PlayerObject* player, DroidObject* droid, uint32 item);
    void			sendDeviceAttributes(PlayerObject* player, DroidDevice* device);
    void			sendBodyAttributes(PlayerObject* player, DroidObject* droid);

    // --- commands
    std::vector<int>	programs(PlayerObject* player, DroidObject* droid) const;
    void			teach(PlayerObject* player, DroidObject* droid, int command);
    // Its master, and it has power.
    bool			listens(PlayerObject* player, DroidObject* droid);
    void			heard(PlayerObject* speaker, const std::wstring& said);
    void			tellPet(PlayerObject* player, uint64 targetId, const std::string& said);

    // --- what others ask
    // The droid with its storage or memory, if this is one of those.
    DroidObject*	holderOf(Object* container) const;
    // Something is dropped on it: where it goes, or 0 if that is dealt with and told.
    uint64			dropOn(PlayerObject* player, DroidObject* droid, Object* thing);
    // Harvested by it: into its storage, or false if it has none or no room.
    bool			storeResource(DroidObject* droid, Resource* resource, uint32 amount);
    // Whether he has a droid with this station by him (15 m).
    DroidObject*	stationFor(PlayerObject* player, uint32 toolType) const;
    // How well one heals beside his droid, 1: as in a hospital; 0: no such droid.
    double			medicalPlace(PlayerObject* player) const;
    // Something has died: droids may harvest it by themselves.
    void			killed(AttackableCreature* creature);
    void			detonate(PlayerObject* player, uint64 targetId, const std::string& name);
    void			requestStimpack(PlayerObject* player, uint64 targetId, const std::string& name);
    bool			stimpackFor(PlayerObject* player, Medicine* pack);
    bool			equipTrap(PlayerObject* player, Scout* trap);
    bool			takesTraps(PlayerObject* player) const;
    // Kits, packs and paint, used on a droid; true: it was one of those.
    bool			useKit(PlayerObject* player, Item* kit, uint64 targetId);
    bool			isKit(Item* item) const;
    // A manufacturing schematic between his datapad and his droid's memory; false: it isn't about that.
    bool			moveSchematic(PlayerObject* player, uint64 schematicId, uint64 containerId);
    // The first kit he has; false: he has none.
    bool			useFirstKit(PlayerObject* player, uint64 targetId, bool wounds);

    // at a structure's terminal
    void			assignTo(PlayerObject* player, PlayerStructure* structure);

    // He begins or ends a song.
    void			plays(PlayerObject* player, bool begins);

    // A device in the trade window: he is told why he can't offer it.
    bool			offer(PlayerObject* player, PlayerObject* other, DroidDevice* device);
    // It is his, and stored.
    bool			mayGive(PlayerObject* player, DroidDevice* device) const;
    bool			hasRoom(PlayerObject* player, int droids) const;
    // The database has done it. Either of them may have left the zone (NULL).
    void			handOver(PlayerObject* giver, PlayerObject* receiver, uint64 deviceId);

    virtual void	handleUIEvent(uint32 action, int32 element, BString inputStr = "", UIWindow* window = nullptr);
    virtual void	handleObjectReady(Object* object, DispatchClient* client);

private:
    explicit DroidManager(Database* database);

    struct Question
    {
        std::string		what;
        uint64			device = 0;
        uint64			number = 0;
        std::vector<uint64>	list;
        std::map<uint64, int32>	amounts;	// for each structure
        std::map<uint64, float>	places;		// how far each of them is; -1: on another planet
    };

    struct Calling
    {
        uint64	device;
        uint64	at;
    };

    // --- life
    DroidDevice*	_deviceById(PlayerObject* player, uint64 id) const;
    std::vector<DroidDevice*>	_devicesOf(PlayerObject* player) const;
    void			_loaded(uint64 playerId, DatabaseResult* result);
    bool			_read(DatabaseResult* result, DroidData& data) const;
    DroidDevice*	_add(PlayerObject* player, const DroidData& data, bool isNew);
    void			_call(PlayerObject* player, DroidDevice* device);
    std::string		_whyNotCall(PlayerObject* player, DroidDevice* device, int& seconds) const;
    void			_callNow(PlayerObject* player, DroidDevice* device);
    void			_askThings(DroidDevice* device);
    void			_askItem(ManufacturingSchematic* schematic, DispatchClient* client);
    bool			_mayStore(PlayerObject* player, DroidObject* droid);
    void			_store(DroidObject* droid);
    void			_putThingsBack(DroidDevice* device, bool forGood);
    void			_save(DroidDevice* device);
    void			_write(DroidDevice* device);
    void			_drawAnew(DroidDevice* device);

    bool			_process(uint64 callTime, void* ref);
    void			_processCalls(uint64 now);
    void			_processDroid(DroidObject* droid, uint64 now);
    bool			_usePower(DroidDevice* device, double percent);
    void			_lowPower(DroidObject* droid);

    // --- commands
    bool			_masters(PlayerObject* player, DroidObject* droid) const;
    void			_learn(DroidObject* droid, PlayerObject* player, const std::string& word);
    void			_obey(DroidObject* droid, PlayerObject* player, common::DroidCommand command, uint64 targetId);
    void			_program(PlayerObject* player, DroidObject* droid, common::DroidCommand command);
    std::vector<int>	_programs(PlayerObject* player, DroidDevice* device) const;
    void			_listCommands(PlayerObject* player, DroidDevice* device);
    void			_follow(DroidObject* droid, uint64 leader);
    void			_carryOn(DroidObject* droid);
    bool			_goFor(DroidObject* droid, DroidErrand errand, uint64 target, uint64 askedBy);
    void			_processErrand(DroidObject* droid, uint64 now);
    void			_processPatrol(DroidObject* droid);
    void			_processGuard(DroidObject* droid);
    void			_attack(DroidObject* droid, PlayerObject* player, uint64 targetId);
    void			_showConfused(DroidObject* droid);
    // One with a personality says something of this kind (npc_reaction/droid_*.stf), now and then.
    void			_chatter(DroidObject* droid, const char* what, int kinds, int oneIn = 1);

    // --- modules
    void			_openThings(PlayerObject* player, DroidObject* droid, uint64 container);
    void			_autoRepair(DroidObject* droid, uint64 now);
    void			_harvest(DroidObject* droid);
    void			_fireTrap(DroidObject* droid);
    void			_repairOther(DroidObject* droid);
    void			_rechargeOther(DroidObject* droid);
    void			_recharge(PlayerObject* player, DroidObject* droid);
    void			_giveStimpack(DroidObject* droid);
    void			_loadStimpack(PlayerObject* player, DroidObject* droid, Medicine* pack);
    void			_loadTrap(PlayerObject* player, DroidObject* droid, Scout* trap);
    // What the thing has left and what the droid has then, in the database first.
    bool			_fill(PlayerObject* player, DroidDevice* device, Item* thing, const char* line, int32 left, const DroidData& after);
    DroidObject*	_dispenserFor(PlayerObject* player, uint64 targetId, const std::string& name) const;
    void			_askStimpack(PlayerObject* player, DroidObject* droid);
    bool			_processBomb(DroidObject* droid, uint64 now);
    bool			_explode(DroidObject* droid);
    void			_processBarker(DroidObject* droid, uint64 now);
    void			_askWaypoint(PlayerObject* player, DroidObject* droid);
    void			_giveWaypoint(PlayerObject* player, DroidObject* droid);

    void			_toggleEffects(PlayerObject* player, DroidObject* droid);
    void			_configureEffects(PlayerObject* player, DroidDevice* device);
    void			_effectAnswered(PlayerObject* player, DroidDevice* device, const Question& question, int32 element, const std::string& typed);
    void			_processEffects(DroidObject* droid, uint64 now);
    void			_showTracks(PlayerObject* player, DroidDevice* device);
    void			_useTrack(PlayerObject* player, DroidObject* droid, size_t track, bool erase);
    void			_startTrack(DroidObject* droid, size_t track);
    void			_stopTrack(DroidObject* droid);
    void			_processTrack(DroidObject* droid, uint64 now);

    void			_showMaintenance(PlayerObject* player, DroidDevice* device, bool edit);
    void			_maintenanceAnswered(PlayerObject* player, DroidDevice* device, Question question, int32 element, const std::string& typed, bool other);
    void			_sendOff(PlayerObject* player, DroidDevice* device, const Question& question);
    void			_assign(PlayerObject* player, DroidDevice* device, uint64 structureId);

    void			_paint(PlayerObject* player, Item* kit, DroidObject* droid);
    void			_painted(PlayerObject* player, const Question& question, int32 element, const std::string& typed);
    void			_vitalityPack(PlayerObject* player, DroidDevice* device, Item* pack);
    void			_repairKit(PlayerObject* player, Item* kit, DroidObject* droid, bool wounds);

    Question&		_ask(PlayerObject* player, const std::string& what, DroidDevice* device);

    static DroidManager*			mSingleton;
    Database*						mDatabase;
    std::map<uint32, DroidType>		mTypes;
    std::map<uint64, uint64>		mCalled;		// player, droid
    std::map<uint64, Calling>		mCalling;		// by player
    std::map<uint64, uint64>		mFoughtAt;		// players with droids: when they last were in a fight
    std::map<uint64, uint64>		mKitAt;			// when somebody may use the next kit
    std::map<uint64, Question>		mQuestions;		// an open window, by player
    std::set<std::string>			mRefusedNames;	// from name_profane and name_reserved
    uint64							mProcessed = 0;
    uint64							mSaved = 0;
};

#endif
