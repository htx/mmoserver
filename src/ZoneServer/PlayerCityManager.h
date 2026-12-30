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

#ifndef ANH_ZONESERVER_PLAYER_CITY_MANAGER_H
#define ANH_ZONESERVER_PLAYER_CITY_MANAGER_H

#include "ObjectFactoryCallback.h"
#include "UICallback.h"

#include "Common/CityRules.h"
#include "Utils/bstring.h"
#include "Utils/typedefs.h"

#include <glm/glm.hpp>

#include <functional>
#include <map>
#include <set>
#include <string>
#include <vector>

class BuildingObject;
class CreatureObject;
class Database;
class DispatchClient;
class HouseObject;
class Message;
class MessageDispatch;
class MountObject;
class Object;
class PlayerObject;
class RadialMenu;
class TicketCollector;
class TravelPoint;
class TravelTerminal;
struct StructureDeedLink;

#define gPlayerCities PlayerCityManager::Instance()

//=============================================================================
//
// Player cities as a zone knows them (docs/CITIES.md): a copy of all of them, and what stands in those on its own planet. The ChatServer changes them: a zone looks at
// what only it knows (who stands where, what he has learned, whether there is room), asks (_ask), and reads a city again when it is told that something has changed.

class PlayerCityManager : public UICallback, public ObjectFactoryCallback
{
public:
    static PlayerCityManager* Instance() { return mSingleton; }
    static void Init(Database* database, MessageDispatch* dispatch);

    // CityWindows.cpp and CityServices.cpp have the rest of it

    // the city there, on this planet; NULL: none
    const common::City*	cityAt(const glm::vec3& place) const;
    const common::City*	cityOf(const PlayerObject* player) const;
    const common::City*	cityOfCitizen(uint64 character) const;
    // whether he is banned from the city he is in, or the one there
    bool			isBannedAt(uint64 character, const glm::vec3& place) const;
    // in percent, or points: what a specialization ("doctor") adds where he is, 0 elsewhere. setting: bonus_<...>
    int				bonus(const PlayerObject* player, const char* specialization, const char* setting) const;
    int				militiaDefense(const PlayerObject* player) const;

    const common::CityStructureKind*	kindOf(uint32 structureType) const { return mBook.structure(structureType); }
    // one of the city's own; an object's
    const common::CityStructureKind*	civicKind(const Object* structure) const;
    bool			isKind(const Object* building, const char* kind) const;

    // Deeds. False, and he is told why, if he can't use it at all, or not there. named: of a city hall, the city's name.
    bool			mayUseDeed(PlayerObject* player, const StructureDeedLink* data);
    bool			mayPlace(PlayerObject* player, const StructureDeedLink* data, const glm::vec3& place, int32 quarters);
    void			askName(PlayerObject* player, uint64 deed, const glm::vec3& place, float direction);
    // the ground has changed: the ChatServer looks what that means for the cities
    void			look() const;

    // a structure is in the world, and before it leaves it
    void			raise(HouseObject* house);
    void			lower(HouseObject* house);

    // the house's terminal
    void			declareResidence(PlayerObject* player, HouseObject* house);
    void			destroyCivic(PlayerObject* player, HouseObject* house);
    // he has entered a building
    void			entered(PlayerObject* player, BuildingObject* building);
    // for the character sheet, which is sent when it is known
    void			readResidence(PlayerObject* player, std::function<void (PlayerObject*)> then);
    void			leaves(uint64 player);

    // the terminals in a city hall
    RadialMenu*		menuFor(PlayerObject* player, Object* terminal);
    void			menuChosen(PlayerObject* player, Object* terminal, uint32 item);
    // "Remove" and "Align" for the mayor at what he has placed, "Place Decoration" in his inventory, "Repair" at a vehicle near a garage
    void			addToMenu(PlayerObject* player, Object* object);
    bool			extraChosen(PlayerObject* player, Object* object, uint32 item);
    virtual void	handleUIEvent(uint32 action, int32 element, BString inputStr = "", UIWindow* window = nullptr);
    virtual void	handleUIEvent(BString inventoryCash, BString bankCash, UIWindow* window);
    virtual void	handleObjectReady(Object* object, DispatchClient* client);

    // commands
    void			ban(PlayerObject* player, Object* target, const std::string& name, bool on);
    void			grantRights(PlayerObject* player, Object* target, const std::string& name);
    void			install(PlayerObject* player, common::CityThingKind kind);
    void			registerHere(PlayerObject* player);
    void			find(PlayerObject* player, const std::string& typed);
    void			staff(PlayerObject* player, const std::string& typed);

    // travel: the fee of the city that somebody leaves from there, and whether he may at all
    int32			travelFee(const std::string& port) const;
    void			feePaid(const std::string& port, int32 credits, const PlayerObject* player) const;
    bool			isBannedAtPort(uint64 character, uint32 planet, const std::string& port) const;

    // Banned from the city whose terminal it is: he is told so.
    bool			refuses(PlayerObject* player, const Object* terminal) const;

private:
    PlayerCityManager(Database* database, MessageDispatch* dispatch);

    enum class Window
    {
        None, Name, NewName, Status, Citizens, Structures, Rank, Upkeep, Treasury, Deposit, Withdraw, Reason, Taxes, Tax, Register, Zoning, Militia, MilitiaNew, MilitiaRemove, Specializations,
        SpecializationConfirm, Revoke, Vote, Standings, Install, Find, Repair, DestroyCivic
    };
    struct Talk
    {
        Window					window = Window::None;
        uint64					terminal = 0;
        uint32					city = 0;
        uint64					about = 0;
        int64					amount = 0;
        glm::vec3				place;
        float					direction = 0;
        std::string				text;
        std::vector<uint64>		rows;			// whom or what each line of a list means
        std::vector<std::string>	keys;
    };

    // what stands at a structure
    struct Fixture
    {
        std::string	what;
        int			cell;
        glm::vec3	place;
        float		heading;
    };
    struct Port
    {
        std::string	name;
        uint64		terminal = 0, collector = 0, shuttle = 0;
        glm::vec3	arrival;
    };

    void			_processChanged(Message* message, DispatchClient* client);
    void			_reload(uint32 id);
    void			_replace(uint32 id, const common::City* now);
    bool			_lookForMissed(uint64 callTime, void* ref);
    bool			_watch(uint64 callTime, void* ref);
    void			_giveExperience(PlayerObject* player);
    void			_bringBack(uint64 item, uint64 who);

    void			_ask(PlayerObject* player, common::CityRequest what, uint32 city, uint64 who = 0, uint32 number = 0, const std::string& first = "", const std::string& second = "") const;
    void			_say(PlayerObject* player, const std::string& key, const std::string& tt = "", const std::string& to = "", int32 di = 0) const;
    bool			_knows(PlayerObject* player, const std::string& ability) const;

    const common::City*		_city(uint32 id) const;
    const common::City*		_cityOfMayor(uint64 character) const;
    // the city whose hall the terminal stands in
    const common::City*		_cityOfHall(const Object* terminal) const;
    bool			_inReach(const PlayerObject* player, const Object* thing) const;
    std::string		_typeName(const common::CityStructure& structure) const;
    int				_comingHalls() const;
    std::string		_nameFault(const std::string& name, uint32 own) const;

    // the things of a city in the world
    void			_showObject(const common::City& city, const common::CityObject& object);
    void			_hideObject(uint64 object);
    void			_takeDown(uint64 structure);
    void			_showPort(HouseObject* house);
    void			_hidePort(uint64 structure);
    void			_updateBans(const std::set<uint64>& changed);

    Talk&			_open(PlayerObject* player, Window window, uint64 terminal, uint32 city);
    void			_list(PlayerObject* player, const std::string& title, const std::string& prompt, const std::vector<std::string>& rows, bool choose);
    void			_input(PlayerObject* player, const std::string& title, const std::string& prompt, size_t longest);
    void			_question(PlayerObject* player, const std::string& title, const std::string& prompt);
    void			_answer(PlayerObject* player, const Talk& talk, int32 element, const std::string& text);

    void			_showStatus(PlayerObject* player, uint64 terminal, const common::City& city);
    void			_showCitizens(PlayerObject* player, uint64 terminal, const common::City& city);
    void			_showStructures(PlayerObject* player, uint64 terminal, const common::City& city);
    void			_showRank(PlayerObject* player, uint64 terminal, const common::City& city);
    void			_showUpkeep(PlayerObject* player, uint64 terminal, const common::City& city);
    void			_showTreasury(PlayerObject* player, uint64 terminal, const common::City& city);
    void			_showTaxes(PlayerObject* player, uint64 terminal, const common::City& city);
    void			_showMilitia(PlayerObject* player, uint64 terminal, const common::City& city);
    void			_showSpecializations(PlayerObject* player, uint64 terminal, const common::City& city);
    void			_showVotes(PlayerObject* player, uint64 terminal, const common::City& city, bool vote);
    void			_earn(uint32 city, const std::string& kind, int64 amount, uint64 who, int tries = 3) const;
    void			_deposit(PlayerObject* player, const common::City& city, int64 amount);
    void			_placeThing(PlayerObject* player, uint32 thing, uint64 item);

    // garages
    bool			_garageNear(const glm::vec3& place, const common::City** owner = nullptr) const;
    void			_askRepair(PlayerObject* player, MountObject* vehicle);
    void			_repair(PlayerObject* player, MountObject* vehicle, int64 price);

    void			_findPlace(PlayerObject* player, const std::string& category);

    static PlayerCityManager*		mSingleton;
    Database*						mDatabase;
    common::CityBook				mBook;
    common::Cities					mCities;
    bool							mLoaded;
    std::set<std::string>			mRefusedWords;
    std::set<std::string>			mTownNames;		// of this planet, in lower case
    struct Town
    {
        std::string	name, file, key;
        glm::vec2	middle;
        float		radius;
    };
    std::vector<Town>				mTowns;
    std::vector<glm::vec2>			mTownGarages;
    std::map<std::string, std::vector<Fixture> >	mFixtures;		// by kind
    std::map<uint32, uint32>		mReloads;		// by city: the answer to an older question than the last one doesn't count
    std::map<uint64, Talk>			mTalks;			// by player
    std::map<uint64, std::vector<uint64> >	mRaised;	// by structure: what has been put up at it
    std::map<uint64, Port>			mPorts;			// by structure
    std::map<uint64, uint64>		mShown;			// by city_objects.id: the object in the world, 0 on its way
    std::map<uint64, common::CityObject>	mAwaited;	// by the id of the terminal or npc that is being loaded
    std::map<uint64, uint64>		mComingBack;	// things that go into the mayor's inventory when the city hasn't got them any more: item, player
    std::map<uint64, std::pair<uint64, int64> >	mGoing;	// decorations on their way out of the mayor's inventory: item, player and since when
    std::map<uint64, uint32>		mWhere;			// by player: the city he is in
    std::map<uint64, uint64>		mResidences;	// by player: the structure
    std::map<std::string, int64>	mComingNames;	// of halls that are being placed, in lower case, and until when they count
    uint32							mWatches;
};

#endif
