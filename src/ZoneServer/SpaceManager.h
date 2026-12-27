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

#ifndef ANH_ZONESERVER_SPACE_MANAGER_H
#define ANH_ZONESERVER_SPACE_MANAGER_H

#include <functional>
#include <map>
#include <memory>
#include <set>
#include <string>
#include <vector>

#include <glm/glm.hpp>
#include <glm/gtc/quaternion.hpp>

#include "Common/ShipOrdnance.h"
#include "Common/ShipRules.h"
#include "Utils/typedefs.h"

#include "MessageLib/MessageLib.h"

class Database;
class DispatchClient;
class Message;
class MessageDispatch;
class Object;
class ObjectControllerCmdProperties;
class PlayerObject;
class ShipDevice;
class ShipObject;
class SpaceTerminal;

#define gSpaceManager SpaceManager::Instance()

//=============================================================================
//
// Ships (docs/SPACE.md). On a planet: whose they are, where they stand, the
// starship terminals. In a space zone: who is there, who sees whom, how
// everything flies.
//
// In space the client flies the ship itself and tells the zone where it is.
// The spatial grid of the planets isn't used: a player is in a bucket of his
// own there (SpatialIndexManager), and this manager tells everybody what is
// around his ship, in all three directions.
//
class SpaceManager
{
public:
    static SpaceManager*	Instance() { return mSingleton; }
    static void				Init(Database* database, MessageDispatch* dispatch, uint32 zoneId, const std::string& zoneName);
    static bool				isSpaceZone(const std::string& zoneName);
    // Clients of the time begin so many metres behind the place their ship is created at, and don't let anybody tell them otherwise.
    static constexpr float	kBehind = 1200.0f;

    bool					inSpace() const { return mInSpace; }
    void					process(uint64 now);

    // On a planet
    //=========================================================================

    // His ships into his datapad, and to his client.
    void					loadShips(PlayerObject* player, bool comesBack = false);
    // A new one, at the starport nearest to him. 'done' says whether he got it.
    void					giveShip(PlayerObject* player, const std::string& kit, std::function<void (bool)> done = nullptr);
    bool					hasShips(PlayerObject* player) const;
    int						countShips(PlayerObject* player) const;
    // The window of a starship terminal wants to know where his ships stand.
    void					tellPlaces(PlayerObject* player, Object* terminal);
    bool					handleLaunch(Object* object, Object* target, Message* message, ObjectControllerCmdProperties* properties);
    void					showDevice(PlayerObject* player, ShipDevice* device);

    // One of the parts that can be carried (docs/SPACE.md, "Parts").
    struct Component
    {
        std::string		name, fits;
        int				level = 0;		// the certificate it needs
        int				ordnance = 0;	// common::ShipPart::Ordnance
    };
    const Component*		componentOf(Object* thing) const;	// null: that is none
    bool					handleInstall(Object* object, Object* target, Message* message, ObjectControllerCmdProperties* properties);
    bool					handleUninstall(Object* object, Object* target, Message* message, ObjectControllerCmdProperties* properties);

    // A pack of missiles or countermeasures into its launcher (docs/SPACE.md, "Missiles").
    struct Ammunition
    {
        std::string		launcher;		// ship_components.name
        float			onShields, onArmor;
    };
    const Ammunition*		ammunitionOf(Object* thing) const;	// null: that is none
    bool					handleLoad(Object* object, Object* target, Message* message, ObjectControllerCmdProperties* properties);

    // What a chassis dealer deals with, out of an inventory (docs/SPACE.md, "Dealers").
    struct Goods
    {
        uint64			id;
        std::string		name;			// "@file:key", or its own
        int				price;			// what he takes to build it, what he pays
        bool			canUse;			// may fly it
    };
    std::vector<Goods>		blueprintsOf(PlayerObject* player) const;
    std::vector<Goods>		foundPartsOf(PlayerObject* player) const;
    // A ship from a set of blueprints, at the starport nearest to him. The blueprints are gone then.
    bool					buildShip(PlayerObject* player, uint64 blueprint);

    // The connection server knows whether the other zone runs. False: it wasn't a ship's journey.
    bool					transferApproved(PlayerObject* player, uint32 planet);
    bool					transferDenied(PlayerObject* player);

    // In space
    //=========================================================================

    // Before he is put into the zone: the ship he comes with. False: he has none, and has to go home.
    void					prepareArrival(PlayerObject* player, std::function<void (bool)> done);
    bool					isExpected(const PlayerObject* player) const;	// it is loaded
    void					goHome(PlayerObject* player);
    // The ship is there for him before he is himself; then what is around it.
    void					enter(PlayerObject* player);
    void					showShip(PlayerObject* player);
    void					showSurroundings(PlayerObject* player);
    void					sceneReady(PlayerObject* player);
    void					leave(PlayerObject* player);
    // Nobody sits in his ship any more, but it stays for a while.
    void					connectionLost(PlayerObject* player);
    // He logs out: where his ship is and how it is, for when he comes back. Waits for the database.
    void					rest(PlayerObject* player);

    ShipObject*				shipOf(const PlayerObject* player) const;
    // What the client says in the name of the ship. False: that isn't his.
    bool					handleShipController(PlayerObject* player, uint64 shipId, uint32 opcode, Message* message);
    // back to a starport of the planet: what a station does
    void					land(PlayerObject* player, uint32 planet, const std::string& port);
    // a share of the damage to his ship
    void					mend(PlayerObject* player, float share);

    // 30 seconds, then he is home.
    bool					handleEscapePod(Object* object, Object* target, Message* message, ObjectControllerCmdProperties* properties);

    // To a point of the client's galaxy map.
    bool					handleHyperspace(Object* object, Object* target, Message* message, ObjectControllerCmdProperties* properties);
    bool					handleAbortHyperspace(Object* object, Object* target, Message* message, ObjectControllerCmdProperties* properties);

    bool					handleBooster(Object* object, bool on);
    bool					handleWings(Object* object, bool open);

    struct Station
    {
        uint32		id;
        uint32		planet;		// it lands on
        std::string	name, model;
        glm::vec3	place, arrival;
        float		radius;
        ShipObject*	ship = nullptr;
    };
    Station*				stationById(uint64 objectId);

private:
    explicit SpaceManager(Database* database);
    ~SpaceManager();

    // On the way into hyperspace (SpaceJumps.cpp).
    struct Jump
    {
        uint32				zone = 0;		// 0: he isn't
        std::string			scene;			// its name, as the client knows it
        glm::vec3			point = glm::vec3(0), exit = glm::vec3(0);
        uint64				begunAt = 0;
        int					said = -1;		// common::HyperspaceStep
        bool				asks = false;	// whether the other zone runs
        bool				gone = false;	// nobody sees or hits him
    };
    // Where a ship is that has jumped here from another zone, or whose pilot comes back after a logout.
    struct Exit
    {
        bool				is = false, jumped = false;
        glm::vec3			place = glm::vec3(0);
        glm::quat			rotation = glm::quat(1, 0, 0, 0);
        float				front = 0, back = 0, capacitor = 0, booster = 0;
        bool				wings = false, behind = false;
    };
    struct Point { uint32 zone; std::string scene; glm::vec3 place; };

    // A player's ship out here.
    struct Flyer
    {
        PlayerObject*		player = nullptr;
        ShipObject*			ship = nullptr;	// the world's object map has it
        uint32				planet = 0;		// where it stands otherwise
        std::string			port;
        uint32				counter = 0;	// of the places it was put to
        bool				waits = true;	// for the client's acknowledgement of one
        bool				ready = false;	// the client has loaded the scene
        bool				arrives = true;	// nothing heard of it yet
        bool				behind = false;	// his client begins kBehind behind the place it is told
        bool				loads = true;	// his client for the first time: nobody can hit him so long
        bool				saved = false;	// all of it is in the database, and nothing may come after that
        uint64				told = 0;		// when it was heard of last
        std::set<uint64>	knows;			// what his client has
        uint64				rescueAt = 0;	// his ship is destroyed; when he is at the station again
        uint64				ejectAt = 0;	// the escape pod
        int					ejectSaid = 0;
        std::map<int, uint64>	fired;		// by slot
        Jump				jump;
        uint64				driveReadyAt = 0;
        uint64				leftAloneUntil = 0;	// Kind::pause
        uint64				targetSince = 0;	// how long he has had his target
        uint64				boosterOffAt = 0;	// it can't be lit again at once, and the ship is still fast for a while

        // Nobody can do anything to him, nor he to anybody.
        bool				isAway() const { return rescueAt || jump.gone; }
        bool				canBeHit() const { return !isAway() && !loads; }
    };

    // NPCs' ships (SpaceNpcs.cpp)
    //=========================================================================

    // Where some of a kind keep to (table space_spawns).
    struct Haunt
    {
        std::string			kit;
        glm::vec3			place;
        float				radius = 0;
        int					count = 0;
        uint32				respawnSeconds = 0;
        std::vector<uint64>	due;			// when those that are gone come back
    };
    // What a kind is like besides its ship (space_npcs).
    struct Kind
    {
        std::string			type;			// space/space_mobile_type
        std::string			side;			// space/space_faction
        std::string			enemy;			// whom it attacks at sight: "all", "rebel", "imperial" or nobody
        float				sight = 0;
        int					experience = 0, minCredits = 0, maxCredits = 0;
        int					partLevel = 1;	// what is found in its wreck: this one or the next
        float				partPercent = 0;
        int					attackers = 0;	// so many of them at most attack a player at a time; 0: all who see him
        float				spread = 0;		// how much they miss by (radians)
        uint64				pause = 0;		// ms: so long they leave him alone who has destroyed one of them
        float				counterPercent = 0;	// how often it throws countermeasures at a missile
    };
    struct Npc
    {
        enum State { Roams, Attacks, Breaks, Returns };

        ShipObject*			ship = nullptr;
        Haunt*				haunt = nullptr;
        const Kind*			kind = nullptr;
        State				state = Roams;
        uint64				enemy = 0;		// a player
        glm::vec3			way = glm::vec3(0);		// where it is going
        uint64				until = 0, told = 0, fired = 0, goneAt = 0;
        float				speed = 0;
        std::map<uint64, float>	hurtBy;		// players, points
        uint64				lockedSince = 0;	// its enemy is before its launcher
        uint64				launched = 0, thrown = 0, throwsAt = 0;
    };
    // A bolt on its way.
    struct Shot
    {
        glm::vec3			place, velocity;
        float				left = 0;		// seconds
        uint64				shooter = 0;	// the ship
        uint64				player = 0;		// 0: an NPC
        common::ShipPart	weapon;
        int					aimedAt = 0;
    };

    // A missile on its way (SpaceOrdnance.cpp). It is with its target when its time is up, wherever that is then.
    struct Missile
    {
        uint32				id;
        uint64				shooter, target;	// ships
        uint64				player = 0;			// who has launched it; 0: an NPC
        common::ShipPart	weapon;
        common::MissileKind	kind;
        glm::vec3			from = glm::vec3(0);
        uint64				arrives = 0;
        int					aimedAt = 0;
    };

    bool					_canUse(PlayerObject* player, SpaceTerminal* terminal) const;
    ShipDevice*				_shipToChange(PlayerObject* player, Object* target, uint64 shipId) const;
    bool					_travel(PlayerObject* player, ShipDevice* device, const std::string& planetName, std::string place);
    uint64					_askParts(const std::string& call) const;
    void					_partChanged(PlayerObject* player, ShipObject* ship, int slot);

    void					_loadStations();
    void					_loadComponents();
    void					_processMovement(Message* message, DispatchClient* client);
    void					_processBolt(Message* message, DispatchClient* client);
    void					_loadHaunts();
    void					_spawn(Haunt& haunt);
    void					_think(Npc& npc, uint64 now, float seconds);
    void					_flyTo(Npc& npc, const glm::vec3& where, float share, float seconds);
    Flyer*					_findEnemy(const Npc& npc);
    // Whether one more of this kind attacks him who isn't shot at himself.
    bool					_mayJoin(const Npc& npc, const Flyer& flyer) const;
    void					_npcs(uint64 now, float seconds);
    void					_shots(float seconds);
    void					_shoot(ShipObject* ship, uint64 player, int slot, const glm::vec3& from, const glm::vec3& way, int aimedAt, float late);
    void					_hit(ShipObject* ship, const Shot& shot);
    void					_destroyed(Npc& npc);
    void					_loadOrdnance();
    ShipObject*				_shipById(uint64 id);		// one that can be hit
    void					_fireMissile(Flyer& flyer, int slot, int aimedAt, uint64 now);
    void					_launch(ShipObject* ship, uint64 player, ShipObject* target, int slot, int aimedAt);
    void					_throw(ShipObject* ship, int slot);
    void					_missiles(uint64 now);
    void					_ordnance(Npc& npc, ShipObject* enemy, uint64 now);
    void					_missileEnds(const Missile& missile, uint64 thrower, int countermeasure, ShipMissileEnd what);
    void					_setBooster(Flyer& flyer, bool on);
    void					_setWings(ShipObject* ship, bool open);
    void					_findPart(PlayerObject* player, int level);
    void					_recharge(float seconds);
    void					_rescue(Flyer& flyer);
    void					_toStation(Flyer& flyer);
    void					_stand(Flyer& flyer, const glm::vec3& place, const glm::vec3& way);
    void					_hide(Flyer& flyer);
    void					_beginScene(Flyer& flyer);
    void					_loadPoints();
    void					_jumps(uint64 now);
    void					_abortJump(Flyer& flyer);
    bool					_jumpAnswered(PlayerObject* player, uint32 zone, bool runs, std::string* exitSql);
    void					_comeOut(Flyer& flyer, const Exit& exit);
    glm::vec3				_freePlace(const ShipObject* ship, glm::vec3 place);
    std::string				_restStatement(const Flyer& flyer) const;
    void					_removeShip(ShipObject* ship);
    static std::string		_sideOf(PlayerObject* player);
    Flyer*					_flyer(const PlayerObject* player);
    uint16					_newNumber();
    void					_forEachShip(const std::function<void (ShipObject*)>& what);
    void					_look(Flyer& flyer);
    void					_put(Flyer& flyer, const glm::vec3& place, const glm::quat& rotation);
    void					_saveShip(const Flyer& flyer, bool waits = false);
    void					_changed(ShipObject* ship, ShipChange what);
    void					_show(ShipObject* ship, PlayerObject* player, bool owner);
    void					_broadcast(uint64 shipId, const std::function<void (PlayerObject*)>& what);
    std::string				_shipQuery(const std::string& where) const;

    static SpaceManager*	mSingleton;

    Database*				mDatabase;
    bool					mInSpace = false;
    uint32					mZoneId = 0;
    std::vector<std::unique_ptr<Station>>	mStations;			// here; on a planet those that land on it
    std::map<std::string, Component>	mComponents;			// by model
    struct Blueprint { std::string certificate; int fee = 0; };
    std::map<std::string, Blueprint>	mBlueprints;			// by model
    std::map<std::pair<std::string, int>, std::string>	mPlaces;	// what fits, by chassis and slot
    std::map<uint64, Flyer>	mFlyers;							// by player
    std::set<uint64>		mGiving;							// players a new ship is made for
    std::map<uint64, uint64>	mLaunching;						// player, ship
    struct Landing { uint32 planet; std::string port; };
    std::map<uint64, Landing>	mLanding;						// by player
    struct Journey { uint64 ship; uint32 planet; std::string port; };
    std::map<uint64, Journey>	mTravelling;					// from the ground to another starport, by player
    struct Arrival { std::unique_ptr<ShipObject> ship; uint32 planet = 0; std::string port; Exit exit; };
    std::map<uint64, Arrival>	mArriving;						// loaded, their players are not in yet
    std::map<std::string, Point>	mPoints;					// of the galaxy map, by name
    std::map<std::string, Kind>	mKinds;
    std::vector<std::unique_ptr<Haunt>>	mHaunts;
    std::map<uint64, Npc>	mNpcs;								// by ship
    std::vector<Shot>		mShots;
    std::map<std::string, Ammunition>	mAmmunition;			// packs, by model
    std::map<int, common::MissileKind>	mMissileKinds;
    std::vector<Missile>	mMissiles;
    uint32					mLastMissile = 0;
    uint64					mLastRecharge = 0;
    uint16					mLastNumber = 0;
    uint64					mLastLook = 0, mLastProcess = 0, mLastSave = 0;
};

#endif
