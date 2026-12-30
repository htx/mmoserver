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
#include <tuple>
#include <vector>

#include <glm/glm.hpp>
#include <glm/gtc/quaternion.hpp>

#include "Common/DroidPrograms.h"
#include "Common/PilotCommands.h"
#include "Common/ShipOrdnance.h"
#include "Common/ShipRooms.h"
#include "Common/ShipRules.h"
#include "Common/SpaceHazards.h"
#include "Common/SpaceWar.h"
#include "Utils/typedefs.h"

#include "MessageLib/MessageLib.h"

#include "ObjectFactoryCallback.h"

class CellObject;
class Database;
class DispatchClient;
class Message;
class MessageDispatch;
class Object;
class ObjectControllerCmdProperties;
class PlayerObject;
class ShipDevice;
class RepairKit;
class ShipFixture;
class ShipObject;
class SpaceTerminal;
class TangibleObject;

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
class SpaceManager : public ObjectFactoryCallback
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
    // A new one, at the starport nearest to him. 'done' says whether he got it. 'ready': with parts in every place, for tests.
    void					giveShip(PlayerObject* player, const std::string& kit, std::function<void (bool)> done = nullptr, bool ready = false);
    // For tests (CharacterBuilderTerminal): a found part of a level, one of sf_ShipThingMake's things.
    void					givePart(PlayerObject* player, int level);
    void					giveThing(PlayerObject* player, const std::string& name);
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
    bool					handleMend(Object* object, Object* target, Message* message);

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

    // The one he flies: whose owner he is, or one with rooms at whose controls he sits.
    ShipObject*				shipOf(const PlayerObject* player);
    // he is in another guild now, or in none: his ship has it too
    void					guildChanged(PlayerObject* player);
    // What the client says in the name of the ship. False: that isn't his.
    bool					handleShipController(PlayerObject* player, uint64 shipId, uint32 opcode, Message* message);
    // back to a starport of the planet: what a station does
    void					land(PlayerObject* player, uint32 planet, const std::string& port);
    // a share of the damage to his ship
    void					mend(PlayerObject* player, float share);

    // Ships with rooms (SpaceRooms.cpp)
    //=========================================================================

    // Somebody aboard the same ship, whom he is near: chat, postures and his way go to those. Null: he is alone.
    PlayerObject*			mateOf(const PlayerObject* player);
    // Which of its places he has in what he is in: the client's number, see common::ShipSeat.
    uint32					placeOf(const PlayerObject* player);
    bool					isGuest(const PlayerObject* player) const;
    // Whether he may go on in this room.
    bool					mayWalk(PlayerObject* player, uint64 cellId);
    // Things that lie about in the rooms of a ship (docs/SPACE.md). The ship a thing is in, also one in a chest, or that a room belongs to; 0: none out here.
    uint64					shipAround(Object* thing);
    // He is up and about in it, and it is his, or he is on its list of administrators.
    bool					mayArrange(PlayerObject* player, uint64 shipId);
    // That thing there; what belongs to the ship stays where it is. If not, he is told why.
    bool					mayMove(PlayerObject* player, Object* thing);
    // Whether it can be put into a room or a chest there. If not, he is told why.
    bool					mayPutInto(PlayerObject* player, Object* container, TangibleObject* thing);
    void					handleObjectReady(Object* object, DispatchClient* client) override;
    void					fixtureMenu(ShipFixture* fixture, PlayerObject* player);
    void					useFixture(ShipFixture* fixture, PlayerObject* player, uint8 what);
    void					useKit(RepairKit* kit, PlayerObject* player);
    // What pilots call out to each other (SpaceTaunts.cpp): one that a script says, and a player's commands
    void					taunt(uint64 ship, PlayerObject* player, const std::string& file, const std::string& key);
    bool					handleTaunt(Object* object, Object* target, Message* message);
    bool					handleToggleTaunts(Object* object);
    // Players against players (SpaceWar.cpp)
    void					handleDuel(PlayerObject* player, uint64 target, bool begins);
    int						declaration(PlayerObject* player);
    bool					declare(PlayerObject* player);
    bool					isFighting(PlayerObject* player);
    PlayerObject*			ownerOf(uint64 ship);
    // Whether the one has the other's ship in sight, or is in it with him.
    bool					canSee(PlayerObject* player, PlayerObject* other);
    // To the pilot's chair of the room he is in; up from where he sits.
    bool					handlePilot(Object* object);
    bool					handleLeaveStation(Object* object);
    // One of the lists of the ship he is aboard: "ADMIN", "ENTRY", "BAN".
    void					modifyList(PlayerObject* player, const std::string& name, const std::string& list, const std::string& action);
    // Whether a member of his group comes along: he asks, the member answers. False: that is another message.
    bool					handleInvitation(PlayerObject* player, uint32 opcode, Message* message);
    // Whom the zone can't take after all: to where the database has him.
    void					turnAway(PlayerObject* player);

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

    // Ships that a script calls for a player's mission (SpaceNpcs.cpp, docs/SPACE.md, "Missions")
    //=========================================================================

    // One of a kit, looking towards 'to'. It is there a moment later, and takes orders at once. 0: there is no such kit.
    // 'ward': one that flies with the player. It doesn't fight, and no player hits it. 'attackers': so many of those who are called for
    // him attack him at a time at most; 0: all.
    // Without a player it is the system's own.
    uint64					callShip(PlayerObject* player, const std::string& kit, const glm::vec3& place, const glm::vec3& to, bool ward, int attackers);
    void					orderAttack(uint64 ship, uint64 target);	// a player, or a ship
    // Along these places, with a share of what it can do; then ship_arrived is raised, and it keeps to the last one.
    void					orderRoute(uint64 ship, float share, const std::vector<glm::vec3>& route);
    void					dismissShip(uint64 ship);
    // Through hyperspace to a system that isn't on the galaxy map, also without a drive. False: his ship can't, or he flies none.
    bool					openJump(PlayerObject* player, const std::string& scene, const glm::vec3& place);
    bool					isCalled(uint64 ship) const;		// on its way, or here and not destroyed
    // Shares of what it had: hull and shields; 0 if there is no such ship.
    glm::vec2				conditionOf(uint64 ship) const;
    // Whether it can't fly any more, with its engine or its reactor broken.
    bool					isCrippled(uint64 ship) const;
    // From now on it flies with the player (a ward), or it doesn't; and a share of its damage is mended.
    void					tendShip(uint64 ship, bool ward, float share);
    // /inspect, /dock, /undock: scripts say what comes of it (event ship_command, with the command's name).
    bool					handleShipCommand(Object* object, uint64 target, const std::string& command);

    // Flight computers, astromechs and pilots' commands (SpacePilots.cpp, docs/SPACE_DROIDS.md)
    //=========================================================================

    // "<ship> <device>" at a terminal; 0 takes out what is in it.
    bool					handleAssociate(Object* object, Object* target, Message* message);
    // The device is no longer there, or no longer his.
    void					droidGone(PlayerObject* player, uint64 device);
    // What the devices of a ship's owner hold is here.
    void					programsReady(PlayerObject* player);
    bool					handleDroid(Object* object, Message* message);
    bool					handlePilotCommand(Object* object, Object* target, const common::PilotCommand& command);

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
        bool				isRescue = false;	// his ship is a wreck, and this system has no station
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
    struct Entrance { uint32 zone; std::string side; };	// a station in another system that lets pilots of a side into this one

    // Ships that a pilot's command has called (SpacePilots.cpp).
    struct Help
    {
        enum State { None, Comes, Works, Waits, Leaves };
        State				state = None;
        std::vector<uint64>	ships;
        std::set<uint64>	bombers;
        uint64				target = 0;		// a ship
        uint64				until = 0;		// of this state
        uint64				looksAt = 0;
        size_t				lost = 0;
        bool				mends = false, reloads = false;
        int					price = 0;
    };

    // Somebody out here: with a ship of his own, or as a guest.
    struct Viewer
    {
        PlayerObject*		player = nullptr;
        bool				ready = false;	// the client has loaded the scene
        std::set<uint64>	knows;			// which ships his client has
        uint32				counter = 0;	// of the places he and his ship were put to
        uint64				ejectAt = 0;	// the escape pod
        int					ejectSaid = 0;
        uint64				stepsOffUntil = 0;	// from the ladder to the turrets (_stepOff)

        // Whoever runs a ship's programs and his own commands has waiting times of his own, whatever ship he is in (SpacePilots.cpp).
        uint64				droidBusyUntil = 0;
        bool				droidMuted = false;
        uint64				restsUntil = 0, strainAgainAt = 0, scrambleAgainAt = 0;
        Help				strike, raid, service;
        bool				noTaunts = false;	// doesn't want to hear them (SpaceTaunts.cpp)
        uint64				tauntAgainAt = 0;
        std::map<uint64, uint32>	statuses;	// what his client was told of players' ships
    };

    // What is inside of a chassis one can walk about in (tables ship_rooms, ship_fixtures).
    struct Plan
    {
        struct Fixture
        {
            int				room = 0, kind = 0, slot = 0;
            std::string		model, nameFile, nameKey;
            glm::vec3		place = glm::vec3(0), stand = glm::vec3(0);
            glm::quat		rotation = glm::quat(1, 0, 0, 0);
        };
        std::vector<std::string>	rooms;		// their numbers begin with 1
        std::vector<Fixture>		fixtures;
        const Fixture*		find(int kind) const;
    };
    struct Rooms
    {
        const Plan*					plan = nullptr;
        std::vector<CellObject*>	cells;		// the world's object map has them
        std::vector<ShipFixture*>	things;
        std::map<uint32, uint64>	seats;		// who sits where: common::ShipSeat
        uint64				lootBox = 0;	// 0: it has none
        bool				breached = false;	// the air leaks out
        std::set<uint64>	scorched;		// who is beside a burst conduit
        uint64				leaksAt = 0, chokesAt = 0, wearsAt = 0;
    };

    // A player's ship out here.
    struct Flyer : Viewer
    {
        ShipObject*			ship = nullptr;	// the world's object map has it
        std::unique_ptr<Rooms>	rooms;		// null: only its pilot is in it
        uint32				planet = 0;		// where it stands otherwise
        std::string			port, certificate;
        bool				waits = true;	// for the client's acknowledgement of one
        bool				arrives = true;	// nothing heard of it yet
        bool				behind = false;	// his client begins kBehind behind the place it is told
        bool				loads = true;	// his client for the first time: nobody can hit him so long
        bool				saved = false;	// all of it is in the database, and nothing may come after that
        uint64				told = 0;		// when it was heard of last
        uint64				rescueAt = 0;	// his ship is destroyed; when he is at the station again
        std::map<int, uint64>	fired;		// by slot
        Jump				jump;
        uint64				driveReadyAt = 0;
        uint64				leftAloneUntil = 0;	// Kind::pause
        uint64				targetSince = 0;	// how long he has had his target
        uint64				boosterOffAt = 0;	// it can't be lit again at once, and the ship is still fast for a while
        uint64				strainUntil = 0;	// what a pilot's command does to the ship; then it is as before
        common::PilotCommand::What	strain = common::PilotCommand::Reactor;
        bool				isDown = false;		// it has shut itself down
        uint64				scrambledUntil = 0;	// NPCs take it for one of their own
        uint64				pulseAt = 0;
        int					pulse = 0;
        uint64				pulseBy = 0;
        uint64				blastAt = 0;	// in a nebula
        float				blast = 0;		// how well it goes
        uint64				blastBy = 0;
        uint64				tauntedAt = 0;	// somebody has called out to him
        // Players against players (SpaceWar.cpp)
        bool				declared = false;
        uint64				declaresAt = 0, safeUntil = 0, foughtAt = 0;

        // Nobody can do anything to him, nor he to anybody.
        bool				isAway() const { return rescueAt || jump.gone; }
        bool				canBeHit() const { return !isAway() && !loads; }
    };
    struct Guest : Viewer
    {
        uint64				host = 0;		// whose ship it is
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
    // How those of a side talk, and what they look like (space_taunts).
    struct Voice
    {
        std::string			texts;
        uint32				looks = 0;
    };
    enum class Occasion { Attacks, IsHit, Hits, Dies };
    // What a ship is told that a script has called: such a one has no haunt.
    struct Orders
    {
        uint64				player = 0;		// for whom it is here; 0: it is the system's, and does what others of its kind do on their way
        bool				ward = false;
        bool				isMissions = true;	// not one that a pilot's command has called
        int					attackers = 0;
        uint64				hunts = 0;		// a player
        uint64				prey = 0;		// a ship
        uint64				callsTo = 0, callsAt = 0;	// what its script lets it call out (SpaceTaunts.cpp)
        std::string			callsFile, callsKey;
        std::vector<glm::vec3>	route;
        float				share = 0.5f;	// of its speed
        glm::vec3			place = glm::vec3(0), to = glm::vec3(0);	// where it keeps to; where it looks at first
    };
    struct Npc
    {
        enum State { Roams, Attacks, Breaks, Returns };

        ShipObject*			ship = nullptr;
        Haunt*				haunt = nullptr;	// null: a script has called it
        std::unique_ptr<Orders>	orders;
        std::string			kit;
        const Kind*			kind = nullptr;
        State				state = Roams;
        uint64				enemy = 0;		// a player; 0 while it attacks what its orders name
        uint64				foe = 0;		// an NPC's ship that has shot at it
        glm::vec3			way = glm::vec3(0);		// where it is going
        uint64				until = 0, told = 0, fired = 0, goneAt = 0;
        float				speed = 0;
        std::map<uint64, float>	hurtBy;		// players, points
        uint64				lockedSince = 0;	// its enemy is before its launcher
        std::map<int, uint64>	turretFired;	// by slot
        uint64				launched = 0, thrown = 0, throwsAt = 0;
        bool				called = false;		// out to its enemy
    };
    // A bolt on its way.
    struct Shot
    {
        glm::vec3			place, velocity;
        float				left = 0;		// seconds
        uint64				shooter = 0;	// the ship
        uint64				player = 0;		// 0: an NPC
        uint64				only = 0;		// the one ship it can hit; 0: any enemy
        common::ShipPart	weapon;
        int					aimedAt = 0;
        int					lightning = -1;	// it is none, but a lightning of this number
    };
    // One in a nebula.
    struct Lightning
    {
        uint16				number = 0;
        const common::Nebula*	nebula = nullptr;
        glm::vec3			from = glm::vec3(0), to = glm::vec3(0);
        uint64				begins = 0, ends = 0;
        std::set<uint64>	hit;			// ships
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
    void					_loadKit(const std::string& kit, int count, const std::function<void (const std::vector<ShipObject*>&)>& done);
    Npc&					_addNpc(ShipObject* ship, const std::string& kit, const Kind& kind, const glm::vec3& place, const glm::vec3& way);
    ShipObject*				_enemyOf(const Npc& npc);
    void					_obey(Npc& npc, uint64 now, float seconds);
    Orders*					_ordersOf(uint64 ship);
    void					_think(Npc& npc, uint64 now, float seconds);
    void					_flyTo(Npc& npc, const glm::vec3& where, float share, float seconds);
    Flyer*					_findEnemy(const Npc& npc);
    // Whether one more of this kind attacks him who isn't shot at himself.
    bool					_mayJoin(const Npc& npc, const Flyer& flyer) const;
    void					_npcs(uint64 now, float seconds);
    void					_clearNpcs(uint64 now);
    void					_shots(float seconds);
    void					_shoot(ShipObject* ship, uint64 player, int slot, const glm::vec3& from, const glm::vec3& way, int aimedAt, float late);
    void					_hit(ShipObject* ship, const Shot& shot);
    void					_destroyed(Npc& npc);
    // Damage inside a ship with rooms (SpaceInside.cpp)
    void					_hitInside(Flyer& flyer, const std::vector<common::ShipHitEffect>& effects);
    void					_burst(Flyer& flyer, ShipFixture* conduit, bool burst);
    void					_inside(Flyer& flyer, uint64 now);
    void					_mendInside(Flyer& flyer);
    // SpaceWar.cpp
    Flyer*					_flyerWith(uint64 ship);
    bool					_areDueling(uint64 one, uint64 other) const;
    common::SpaceFighter	_fighter(const Flyer& flyer) const;
    bool					_mayFight(const Flyer& one, const Flyer& other) const;
    bool					_canBeHitBy(const Flyer& flyer, uint64 shooter);
    void					_showStatus(ShipObject* ship, Viewer& viewer, bool anew);
    void					_war(uint64 time);
    void					_setDeclared(const Flyer& flyer, bool declared);
    void					_endWar(Flyer& flyer);
    void					_endDuels(uint64 player);
    void					_fought(Flyer& flyer, uint64 shooter);
    void					_comesIn(Flyer& flyer);
    void					_beaten(Flyer& flyer, uint64 shooter);
    // SpaceTaunts.cpp
    void					_loadVoices();
    const Voice*			_voiceOf(const Npc& npc) const;
    void					_callOut(const Flyer& to, uint64 ship, uint32 looks, const std::function<common::OutOfBand (PlayerObject*)>& what);
    void					_taunt(const Npc& npc, Flyer* to, Occasion occasion);
    void					_say(const Npc& npc, Flyer& to, const std::string& file, const std::string& key);
    void					_wantsTaunts(PlayerObject* player, const std::function<void (PlayerObject*, bool)>& then);
    void					_patchConduit(Flyer& flyer, ShipFixture* conduit, PlayerObject* player, TangibleObject* with = nullptr);
    bool					_patchHull(Flyer& flyer, PlayerObject* player, TangibleObject* with = nullptr);
    bool					_knowsShips(PlayerObject* player) const;	// a pilot of any side; the others are told so
    // His kits for a slot, those made for it first, and of those the one that is nearly used up: whether it is for all, its charges, it.
    std::vector<std::tuple<bool, float, TangibleObject*>>	_kitsFor(PlayerObject* player, int slot, const std::string& only = "", const TangibleObject* with = nullptr) const;
    void					_loadNebulas();
    bool					_isInNebula(const glm::vec3& place) const;
    void					_lightning(uint64 now, float seconds);
    void					_nebulaBlast(Flyer& flyer);
    void					_loadAsteroids();
    bool					_crashAgain(uint64 ship, uint64 other);	// not again already
    void					_crash(ShipObject* ship, const glm::vec3& way, float damage, uint64 player, uint64 other);
    void					_checkBounce(Flyer& flyer, const common::ShipMovement& before, float seconds);
    void					_touches(uint64 now, float seconds);
    void					_loadOrdnance();
    ShipObject*				_shipById(uint64 id);		// one that can be hit
    void					_fireMissile(Flyer& flyer, PlayerObject* player, int slot, int aimedAt, uint64 now);
    void					_launch(ShipObject* ship, uint64 player, ShipObject* target, int slot, int aimedAt);
    void					_throw(ShipObject* ship, int slot);
    void					_missiles(uint64 now);
    void					_ordnance(Npc& npc, ShipObject* enemy, uint64 now);
    void					_turrets(Npc& npc, ShipObject* enemy, uint64 now);
    void					_markForPilot(const Npc& npc, bool isThere);
    static uint32			_statusOf(const Npc& npc);
    // Who runs its programs: whoever flies it, or sits at its operations station. Null: nobody.
    PlayerObject*			_operatorOf(const Flyer& flyer);
    // Some things anybody aboard can do but the pilot of a ship with rooms, others only its operator.
    bool					_mayOperate(const Flyer& flyer, const PlayerObject* player, bool anywhere);
    void					_givePrograms(const Flyer& flyer);
    void					_setPrograms(PlayerObject* player, const Flyer* flyer);	// null: none any more
    void					_showTuning(ShipObject* ship);
    void					_strain(Flyer& flyer, common::PilotCommand::What what, uint64 until);
    void					_shutDown(Flyer& flyer, bool badly);
    void					_pilots(uint64 now);
    void					_pulse(Flyer& flyer);
    uint64					_callHelp(PlayerObject* player, const std::string& kit, const glm::vec3& place, const glm::vec3& to, bool ward);
    void					_strike(Viewer& viewer, uint64 now);
    void					_raid(Viewer& viewer, Flyer& flyer, uint64 now);
    void					_service(Viewer& viewer, Flyer& flyer, uint64 now);
    bool					_callService(Viewer& viewer, Flyer& flyer, bool mends, bool reloads);
    void					_sendAway(Help& help, uint64 now);
    void					_dismissHelp(Viewer& viewer);
    bool					_isAttacked(const Flyer& flyer) const;
    bool					_isShip(uint64 id) const;
    uint64					_aimOf(const Flyer& flyer, const PlayerObject* player);
    int						_foreGun(const ShipObject* ship) const;	// its slot; -1: it has none that works
    void					_missileEnds(const Missile& missile, uint64 thrower, int countermeasure, ShipMissileEnd what);
    void					_setBooster(Flyer& flyer, bool on);
    void					_setWings(ShipObject* ship, bool open);
    void					_findPart(PlayerObject* player, int level);
    void					_handOver(PlayerObject* player, const std::string& function, const std::string& what, bool found = false);
    static bool				_isLootBox(Object* thing);
    void					_recharge(float seconds);
    void					_rescue(Flyer& flyer);
    void					_toStation(Flyer& flyer);
    void					_stand(Flyer& flyer, const glm::vec3& place, const glm::vec3& way);
    void					_hide(Flyer& flyer, bool hyperspace = false);
    void					_beginScene(Flyer& flyer);
    void					_loadPoints();
    void					_jumps(uint64 now);
    void					_beginJump(Flyer& flyer, const Point& point);
    void					_abortJump(Flyer& flyer);
    void					_toEntrance(Flyer& flyer);
    bool					_jumpAnswered(PlayerObject* player, uint32 zone, bool runs, std::string* exitSql);
    void					_comeOut(Flyer& flyer, const Exit& exit);
    glm::vec3				_freePlace(const ShipObject* ship, glm::vec3 place);
    std::string				_restStatement(const Flyer& flyer) const;
    void					_removeShip(ShipObject* ship, bool hyperspace = false);
    static std::string		_sideOf(PlayerObject* player);
    Flyer*					_flyer(const PlayerObject* player);
    // Whose ship he is in, whether it is his own or not; the one he has the controls of; who has them.
    Flyer*					_hostOf(const PlayerObject* player);
    Flyer*					_flownBy(const PlayerObject* player);
    PlayerObject*			_pilotOf(const Flyer& flyer);
    uint32					_seatOf(const PlayerObject* player);
    Viewer*					_viewer(const PlayerObject* player);
    PlayerObject*			_player(uint64 id);
    void					_forEachViewer(const std::function<void (Viewer&)>& what);
    void					_forEachAboard(const Flyer& flyer, const std::function<void (Viewer&)>& what);
    void					_tellCrew(ShipObject* ship, ShipChange what);
    void					_tellCrew(const Flyer& flyer, const common::OutOfBand& what);
    void					_tellMovement(const Flyer& flyer);
    void					_loadPlans();
    const Plan*				_planOf(const ShipObject* ship) const;
    size_t					_guestRoom(const ShipObject* ship) const;	// so many come along: as many as like in rooms, a gunner in a fighter with a turret, or nobody
    static void				_setSeatState(PlayerObject* player, uint32 seat);
    void					_makeRooms(Flyer& flyer);
    void					_removeRooms(Flyer& flyer);
    void					_sit(Flyer& flyer, PlayerObject* player, uint32 seat);
    bool					_leaveSeat(Flyer& flyer, PlayerObject* player);
    void					_freeSeat(Flyer& flyer, PlayerObject* player);
    void					_standIn(Flyer& flyer, PlayerObject* player, int room, const glm::vec3& place, const glm::quat& rotation);
    ShipFixture*			_fixture(const Flyer& flyer, int kind) const;
    bool					_takeSeat(PlayerObject* player, uint32 seat);
    void					_waiting(uint64 now);
    void					_stepOff(Viewer& viewer, uint64 now);
    bool					_isBusy(PlayerObject* player) const;
    std::vector<uint64>		_whoComes(PlayerObject* player, Object* terminal, const ShipObject* itsShip, const std::vector<uint64>& named);
    bool					_eject(PlayerObject* player);
    void					_takeAlong(PlayerObject* guest, uint32 zone, uint32 planet, const std::string& port, uint64 shipId);
    std::vector<PlayerObject*>	_guestsOf(uint64 host);
    void					_mendAboard(Flyer& flyer, ShipFixture* panel, PlayerObject* player, bool all, TangibleObject* with = nullptr);
    bool					_mendWithKits(PlayerObject* player, common::ShipBody& body, const std::vector<int>& slots, bool all, TangibleObject* with = nullptr);
    void					_loadThings(Flyer& flyer);
    // His client is told what lies about in the rooms, and of every change from then on; or it isn't any more.
    void					_showThings(Flyer& flyer, PlayerObject* player);
    void					_forgetThings(Flyer& flyer, PlayerObject* player);
    Flyer*					_flyerWithRooms(uint64 shipId);
    bool					_isListed(uint64 shipId, const char* list, uint64 player) const;
    void					_showList(ShipObject* ship, const std::string& list, PlayerObject* player);
    uint16					_newNumber();
    void					_forEachShip(const std::function<void (ShipObject*)>& what);
    void					_look(Viewer& viewer, ShipObject* own);
    void					_put(Flyer& flyer, const glm::vec3& place, const glm::quat& rotation);
    void					_saveShip(const ShipObject* ship, bool waits = false);
    void					_saveShip(const Flyer& flyer, bool waits = false) { _saveShip(flyer.ship, waits); }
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
    // How far one turns, in degrees; up is negative. 'back': it looks astern.
    struct Turret { float minYaw, maxYaw, minPitch, maxPitch; bool back; };
    std::map<std::pair<std::string, int>, Turret>	mTurrets;		// chassis, slot
    std::map<uint64, Guest>	mGuests;							// by player
    std::map<std::string, Plan>	mPlans;							// by chassis
    // Who has asked whom to come along: whether he has said yes.
    std::map<std::pair<uint64, uint64>, bool>	mInvitations;
    // Guests who have come before their host.
    struct Waiting { uint64 ship; uint64 until; std::function<void (bool)> done; };
    std::map<uint64, Waiting>	mWaiting;						// by player
    std::map<uint64, uint64>	mBoarding;						// player, host: loaded, not in yet
    std::set<uint64>		mGiving;							// players a new ship is made for
    struct Start { uint64 ship; std::vector<uint64> guests; };
    std::map<uint64, Start>	mLaunching;							// by player
    struct Landing { uint32 planet; std::string port; };
    std::map<uint64, Landing>	mLanding;						// by player
    struct Journey { uint64 ship; uint32 planet; std::string port; };
    std::map<uint64, Journey>	mTravelling;					// from the ground to another starport, by player
    struct Arrival { std::unique_ptr<ShipObject> ship; uint32 planet = 0; bool declared = false; std::string port, certificate; Exit exit; };
    std::map<uint64, Arrival>	mArriving;						// loaded, their players are not in yet
    std::map<std::string, Point>	mPoints;					// of the galaxy map, by name
    std::map<std::string, uint32>	mSystems;					// all there are: zones by name
    std::vector<Entrance>	mEntrances;
    std::map<std::string, Kind>	mKinds;
    std::map<std::string, std::vector<Voice>>	mVoices;	// by side
    std::set<std::pair<uint64, uint64>>	mChallenges;	// players: who has challenged whom; both ways it is a duel
    std::vector<std::unique_ptr<Haunt>>	mHaunts;
    std::map<uint64, Npc>	mNpcs;								// by ship
    std::map<uint64, std::unique_ptr<Orders>>	mCalled;			// by ship: they are being loaded
    std::vector<Shot>		mShots;
    std::vector<common::Nebula>	mNebulas;						// they stay where they are: a lightning points to its own
    std::vector<common::AsteroidField>	mAsteroids;
    std::vector<Lightning>	mLightning;
    uint16					mLastLightning = 0;
    std::map<std::pair<uint64, uint64>, uint64>	mCrashes;		// ship, what it has met (0: an asteroid), when
    std::map<std::string, Ammunition>	mAmmunition;			// packs, by model
    std::map<int, common::MissileKind>	mMissileKinds;
    std::vector<Missile>	mMissiles;
    uint32					mLastMissile = 0;
    uint64					mLastRecharge = 0;
    uint16					mLastNumber = 0;
    uint64					mLastLook = 0, mLastProcess = 0, mLastSave = 0;
};

#endif
