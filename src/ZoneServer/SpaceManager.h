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

    bool					inSpace() const { return mInSpace; }
    void					process(uint64 now);

    // On a planet
    //=========================================================================

    // His ships into his datapad, and to his client.
    void					loadShips(PlayerObject* player, bool comesBack = false);
    // A new one, at the starport nearest to him. 'done' says whether he got it.
    void					giveShip(PlayerObject* player, const std::string& kit, std::function<void (bool)> done = nullptr);
    bool					hasShips(PlayerObject* player) const;
    // The window of a starship terminal wants to know where his ships stand.
    void					tellPlaces(PlayerObject* player, Object* terminal);
    bool					handleLaunch(Object* object, Object* target, Message* message, ObjectControllerCmdProperties* properties);
    void					showDevice(PlayerObject* player, ShipDevice* device);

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
    // Where he is to wake up when he logs out here: at the starport he came from.
    std::string				homeStatement(PlayerObject* player) const;

    ShipObject*				shipOf(const PlayerObject* player) const;
    // What the client says in the name of the ship. False: that isn't his.
    bool					handleShipController(PlayerObject* player, uint64 shipId, uint32 opcode, Message* message);
    // back to a starport of the planet: what a station does
    void					land(PlayerObject* player, uint32 planet, const std::string& port);
    // a share of the damage to his ship
    void					mend(PlayerObject* player, float share);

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
        uint64				told = 0;		// when it was heard of last
        std::set<uint64>	knows;			// what his client has
        uint64				landingSince = 0;
    };

    void					_loadStations();
    void					_processMovement(Message* message, DispatchClient* client);
    Flyer*					_flyer(const PlayerObject* player);
    uint16					_newNumber();
    void					_forEachShip(const std::function<void (ShipObject*)>& what);
    void					_look(Flyer& flyer);
    void					_put(Flyer& flyer, const glm::vec3& place, const glm::quat& rotation);
    void					_saveShip(const Flyer& flyer);
    void					_changed(ShipObject* ship, ShipChange what);
    void					_show(ShipObject* ship, PlayerObject* player, bool owner);
    void					_broadcast(uint64 shipId, const std::function<void (PlayerObject*)>& what);
    std::string				_shipQuery(const std::string& where) const;

    static SpaceManager*	mSingleton;

    Database*				mDatabase;
    bool					mInSpace = false;
    uint32					mZoneId = 0;
    std::vector<std::unique_ptr<Station>>	mStations;			// here; on a planet those that land on it
    std::map<uint64, Flyer>	mFlyers;							// by player
    std::set<uint64>		mGiving;							// players a new ship is made for
    std::map<uint64, uint64>	mLaunching;						// player, ship
    struct Landing { uint32 planet; std::string port; };
    std::map<uint64, Landing>	mLanding;						// by player
    struct Arrival { std::unique_ptr<ShipObject> ship; uint32 planet = 0; std::string port; };
    std::map<uint64, Arrival>	mArriving;						// loaded, their players are not in yet
    uint16					mLastNumber = 0;
    uint64					mLastLook = 0, mLastProcess = 0;
};

#endif
